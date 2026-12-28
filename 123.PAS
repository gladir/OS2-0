{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (Corail), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal (essais sous Linux))
  @description: 123 - Zero 1-2-3, tableur en mode texte a la maniere de
                Lotus 1-2-3 version DOS (2.x) : portage et achevement de
                123.PAS du depot Corail ; lit et ecrit les fichiers .WK1,
                .WKS, .WK3 et .WK4 de Lotus 1-2-3.
}

(* Compilation : OS2PC -Q 123.PAS 123.EXE   (programme OS/2 PE 32 bits)
                 fpc -Mtp -O1 123.PAS       (essais du coeur sous Linux)

  Origine : 123.PAS du depot Corail de l'auteur (prototype pour Turbo
  Pascal et Free Pascal avec l'unite Crt) : table de hachage des cellules,
  ecran de 20 lignes de 8 colonnes, menus francais (Feuille, Champ,
  Recopie, Deplace, Transfert, Impression, Graphe, Outils, Systeme,
  Quitte) et leurs sous-menus, debut de lecture et d'ecriture des
  fichiers de Lotus 1-2-3 (BOF, LABEL, NUMBER, EOF). Les menus et leurs
  legendes (ligne 3 du panneau de controle) sont gardes tels quels ; ce
  qui n'etait qu'esquisse est ecrit : toutes les commandes des menus, les
  formules, le recalcul, les fichiers et les graphiques. Le nom visible
  est Zero 1-2-3 ; "Lotus 1-2-3" ne designe ici que le format des
  fichiers lus et ecrits.

  Ecran (80 colonnes, 25 lignes ou plus : 43 et 50 lignes si la session
  est dans ce mode) :

    - lignes 1 a 3 : panneau de controle. Ligne 1 : adresse de la cellule,
      format entre parentheses, U (cellule deprotegee), largeur [Wn] et
      contenu (libelle avec son prefixe ' " ^ \ |, nombre, ou formule
      redigee de nouveau a partir de sa forme compilee, comme l'original) ;
      indicateur de mode en haut a droite (PRET, VALEUR, LIBELLE, EDIT,
      POINT, MENU, AIDE, ERREUR, ATTENTE, NOMS, FICHIERS, CHERCHE, STAT).
      Ligne 2 : menu, saisie ou question ; ligne 3 : legende de l'article
      de menu choisi (ou liste de son sous-menu), liste des fichiers, des
      noms ;
    - ligne 4 : bordure des colonnes (A a IV) ; a gauche, les numeros de
      lignes (1 a 8192) ; 20 lignes de cellules en 80 x 25 ;
    - derniere ligne : date et heure (ou nom du fichier) a gauche, a
      droite les indicateurs CALC (recalcul a faire), CIRC (reference
      circulaire), CMD (macro), FIN (touche Fin), MAJ (majuscules), NUM,
      DEF (arret du defilement), RFP (refrappe), PAS (macro pas a pas) ;
      les messages d'erreur s'y affichent (mode ERREUR : Echap ou Entree).

  Saisie : un chiffre ou + - . ( @ # $ commence une VALEUR (nombre ou
  formule), tout autre caractere un LIBELLE (prefixe ' a gauche,
  " a droite, ^ centre, \ repetition, | non imprime ; sans prefixe, celui
  de Feuille Global Aligne). Formules : + - * / ^ (puissance), = <> < >
  <= >=, #AND# #OR# #NOT#, & (concatenation), chaines "...", references
  relatives (A1) ou absolues ($A$1, A$1, $A1), plages A1..B5, noms de
  plages, fonctions @. Pendant la saisie d'une formule, une fleche apres
  un operateur passe en mode POINT (le pointeur montre la cellule ou la
  plage : . ancre, Echap libere) ; F4 rend la reference absolue ; F3
  liste les noms. Une formule erronee fait passer en mode EDIT, comme
  l'original. F2 corrige la cellule (Debut, Fin, fleches, Inser, Suppr).

  Touches : fleches, Pg.prec/Pg.suiv, Tab et Maj+Tab (ecran a droite ou
  a gauche), Ctrl+fleches, Debut (A1), Fin puis fleche (bout du bloc),
  F1 aide, F2 edition, F3 noms, F4 reference absolue, F5 aller a, F6
  autre fenetre, F7 refaire la derniere requete, F8 refaire la derniere
  table, F9 recalcul, F10 graphique (Maj+F10 aussi : dans une fenetre
  OS/2, F10 ouvre le menu de la fenetre), Alt+F2 macro pas a pas, Alt+F3
  executer une macro par son nom, Alt+lettre macro \lettre. La touche /
  (ou <) ouvre le menu principal : fleches ou premiere lettre, Entree
  choisit, Echap remonte d'un niveau, Ctrl+C (Ctrl+Pause) revient en mode
  PRET. Souris (plein ecran ou fenetre OS/2) : clic sur une cellule, sur
  un article du menu.

  Menus (ceux du prototype, completes) :

    Feuille      Global (Format, Aligne, Largeur, Recalcul, Protection,
                 Zero, Defaut), Insere, Detruit, Colonne (Largeur,
                 Standard, Masque, Affiche, Plage), RAZ, Titres, Fenetre,
                 Statut, Page
    Champ        Format (Fixe, Scientifique, Monetaire, Virgule, General,
                 +/-, Pourcent, Date et Heure, Texte, Cache, RAZ), Align,
                 Efface, Noms (Cree, Detruit, Etiquettes, RAZ, Table),
                 Justifie, Protege, Deprotege, Saisie, Valeurs, Transpose,
                 Cherche
    Recopie      copie relative ou absolue (une source repetee sur la cible)
    Deplace      deplace un champ et corrige toutes les formules
    Transfert    Charge, Sauve, Associe (Copie, Ajoute, Soustrait),
                 Extrait (Formules, Valeurs), Detruit, Liste, Importe
                 (Texte, Nombres), Repertoire
    Impression   Imprimante (spouleur, PRN) ou Fichier (.PRN) : Champ,
                 Ligne, Page, Options (En-tete, Pied, Marges, Bordures,
                 Setup, Longueur, Autres), RAZ, Aligne, Go, Quitte
    Graphe       Type (Ligne, Barres, XY, Empile, Secteur), X, A a F, RAZ,
                 Visualisation (F10), Sauve, Option (Legende, Format,
                 Titres, Grille, Echelle, Couleur, N&B, Intitules), Nom,
                 Quitte
    Outils       Ecrit-serie, Hypotheses (tables 1 et 2), Trie, Base
                 (Entree, Critere, Sortie, Cherche, Extrait, Unique,
                 Supprime), Frequence, Matrice (Inverse, Multiplie),
                 Regression, Analyse
    Systeme      session OS/2 (CMD.EXE) ; EXIT revient au tableur
    Quitte       Non / Oui

  Fonctions @ (celles de Lotus 1-2-3 2.x) : @SUM @AVG @COUNT @MIN @MAX
  @STD @VAR @ABS @INT @ROUND @MOD @SQRT @EXP @LN @LOG @SIN @COS @TAN
  @ASIN @ACOS @ATAN @ATAN2 @PI @RAND @IF @TRUE @FALSE @ISERR @ISNA
  @ISNUMBER @ISSTRING @ERR @NA @CHOOSE @VLOOKUP @HLOOKUP @INDEX @CELL
  @CELLPOINTER @COLS @ROWS @DATE @DATEVALUE @DAY @MONTH @YEAR @NOW
  @TODAY @TIME @TIMEVALUE @HOUR @MINUTE @SECOND @PMT @PV @FV @NPV @IRR
  @RATE @TERM @CTERM @SLN @SYD @DDB @LEFT @RIGHT @MID @LENGTH @FIND
  @REPLACE @UPPER @LOWER @PROPER @TRIM @REPEAT @STRING @VALUE @CHAR @CODE
  @EXACT @N @S @CLEAN @@ @DSUM @DAVG @DCOUNT @DMIN @DMAX @DSTD @DVAR.
  Comme l'original, @AVG, @MIN, @MAX, @STD et @VAR comptent un libelle
  d'une plage pour zero, @STD et @VAR sont ceux de la population, une
  reference a une seule cellule vide compte pour @COUNT. Une division
  par zero, un debordement ou un argument invalide donnent ERR (les
  exceptions du x87 sont masquees au demarrage, le resultat est verifie).

  Formules : la forme interne est celle des fichiers de Lotus 1-2-3 :
  notation polonaise inverse (constante 8 octets, entier 2 octets,
  variable, plage, parentheses, chaine, operateurs 08h a 18h, fonctions
  1Fh a 79h avec le nombre d'arguments pour les fonctions a nombre
  variable), references relatives exprimees en decalage (bit 15) :
  copier une formule est une simple copie de ses octets, et le texte
  montre est redige de nouveau a partir de ce code (une plage egale a
  une plage nommee est montree par son nom). Recalcul automatique ou
  manuel (CALC, F9), ordre naturel (les cellules dont depend une formule
  sont calculees d'abord), par colonne ou par ligne, iterations ;
  reference circulaire signalee par CIRC.

  Fichiers de Lotus 1-2-3 (format binaire : enregistrements type,
  longueur, donnees) :
    - lecture et ecriture des .WK1 (1-2-3 2.x, BOF 0406h) et des .WKS
      (1-2-3 1A, BOF 0404h) : BOF, EOF, RANGE, CALCMODE, CALCORDER,
      SPLIT, SYNC, WINDOW1, COLW1, HIDVEC1, NAME, BLANK, INTEGER, NUMBER,
      LABEL, FORMULA (code des formules relu et verifie), STRING (resultat
      texte d'une formule), PROTEC, FOOTER, HEADER, SETUP, MARGINS,
      LABELFMT, TITLES, PRANGE, SRANGE, KRANGE, KRANGE2, QRANGE, FRANGE,
      TABLE, HRANGE, CALCCOUNT, UNFORMATTED, CURSORW12, GRAPH et NGRAPH
      (graphiques nommes) ; octet de format des cellules (protection,
      type, decimales) ; texte en LICS (proche du Latin-1) converti
      depuis et vers la page de code 850 ;
    - .WKS : les formules qui utilisent des chaines ou des fonctions
      venues avec la version 2 sont ecrites par leur valeur ;
    - lecture des .WK3 et .WK4 (1-2-3 3.x et 4) : libelles, nombres et
      valeur des formules de la premiere feuille ;
    - ecriture des .WK3 et .WK4 (Sauve et Extrait avec l'extension .WK3
      ou .WK4 ; BOF de 26 octets, code 1000h ou 1002h, 0004h) : une
      feuille (A), cellules reperees par ligne, feuille et colonne ;
      LABEL (0016h), NUMBER (0017h, reel de 10 octets du x87, fabrique
      sans instruction du x87), petit nombre (0018h), FORMULA (0019h)
      avec le code des formules 3.x (operateurs renumerotes, references
      absolues avec bits de relativite, reel de 10 octets, DSUM a DSTD
      et INDEX avec leur nombre d'arguments), resultat texte (001Ah),
      ERR et NA (0014h, 0015h), noms de plages (0009h), largeurs (0006h,
      0007h), formats (0013h : global et ligne par ligne, repetitions
      groupees), position du pointeur (0005h) ; texte en LMBCS groupe 1
      (= page de code 850, sans conversion). Une formule dont une
      adresse sortirait de la feuille (Extrait) est ecrite par sa valeur,
      avec un avertissement ;
    - relecture des formules des .WK3 et .WK4 (et non plus de leur seule
      valeur) : le code 3.x est traduit dans la forme interne (references
      d'une autre feuille, fonctions de la version 3 sans equivalent :
      la valeur est gardee, avec un avertissement) ; noms, largeurs et
      formats relus ;
    - lecture robuste : un enregistrement inconnu est saute, une longueur
      incoherente, un fichier tronque ou une formule invalide ne font pas
      planter (la formule devient sa valeur, un avertissement compte les
      enregistrements ignores) ; un fichier chiffre par mot de passe
      (1-2-3 2.2) est refuse ;
    - Transfert Importe : fichiers texte .PRN (Texte : une ligne par
      libelle ; Nombres : nombres et "chaines" de chaque ligne) ;
    - .CSV en lecture (Charge) et en ecriture (Sauve avec l'extension
      .CSV) ; extension par defaut .WK1.

  Graphiques : en mode texte (caracteres semi-graphiques de la page de
  code 850 : barres pleines, tramees, symboles et traits), dans une
  session plein ecran comme dans une fenetre OS/2 : Ligne, Barres, XY,
  Empile, Secteur ; titres, legendes, grille, echelles automatiques ou
  manuelles, intitules des donnees, couleur ou noir et blanc, graphiques
  nommes (enregistres dans le .WK1). Graphe Sauve ecrit l'image texte du
  graphique dans un fichier (.TXT ; le format vectoriel .PIC d'origine
  n'est pas produit).

  Macros : \A a \Z et \0 (lancee a l'ouverture du fichier), Alt+lettre,
  Alt+F3 par le nom ; touches ~ {UP} {DOWN} {LEFT} {RIGHT} {PGUP} {PGDN}
  {HOME} {END} {ESC} {BS} {DEL} {EDIT} {NAME} {ABS} {GOTO} {WINDOW}
  {QUERY} {TABLE} {CALC} {GRAPH} {BIGLEFT} {BIGRIGHT} {?} (avec un
  nombre de repetitions), commandes /XI /XG /XC /XR /XQ /XM /XN /XL et
  {BRANCH} {QUIT} {RETURN} {IF} {LET} {GETNUMBER} {GETLABEL} {BEEP}
  {BLANK} {MENUBRANCH} {MENUCALL} {INDICATE} et {sous-programme}.

  Impression : vers l'imprimante (PRN, spouleur d'OS2-Zero) ou un
  fichier .PRN : champ, en-tete et pied (| separe gauche, centre et
  droite ; # numero de page, @ date), marges, longueur de page, bordures
  (colonnes et lignes repetees), chaine de setup, sauts de page |::,
  formules des cellules (Autres Formules) ou tel qu'affiche.

  Couche OS/2 (comme EDIT.PAS et TURBO.PAS) : ecran par VIOCALLS
  (VioWrtCellStr des seules cellules changees, VioSetCurPos,
  VioSetCurType), clavier par KBDCALLS (KbdCharIn) ou, dans une fenetre
  OS/2, par la file de la console de PMVIOP (WinConsoleOpenKbd,
  WinConsoleReadKeyEvent : Ctrl, Maj et Alt gardes), souris par MOUCALLS
  en plein ecran et par la console de PMVIOP dans une fenetre. Systeme
  lance CMD.EXE dans la meme session (DosExecPgm).

  Syntaxe :
    123 [fichier[.WK1]]
    123 /?                aide
    123 /TEST             essais automatiques (resultats sur COM1 ; sous
                          Linux, sur la sortie standard)
    123 /DUMP fichier     liste des cellules d'un fichier (sortie standard)
    123 /CONV source cible   conversion (.WK1, .WKS, .WK3, .WK4, .CSV)
    123 /EXEMPLES [rep]   ecrit les feuilles d'exemple (budget, pret,
                          base de donnees, graphique)
    123 /BENCH [rep [ex]] mesures (demande 335) : temps de chaque etape
                          et empreinte de son resultat sur COM1 (sous
                          Linux, sur la sortie standard) ; rep recoit les
                          fichiers BENCH.WK1/WK3/WK4, ex contient les
                          exemples (par defaut C:\123)
  Lance sans fichier, le tableur se place dans C:\123 (exemples).

  Optimisations d'OS2PC (demande 335) : directive OPTIMIZATION REGVAR,PEEPHOLE
  (sous IFDEF OS2PC) et routines courtes appelees sans cesse marquees
  Register (parametres dans EAX, EDX et ECX) : cellules (GetCell,
  PutCell, ColWidth...), formules (FnIndex, OpLen, CEmit, EncodeCol...),
  calcul (EnsureCalc, CellValue, ToNum, BinOp, DoFunc...), lecture et
  ecriture des .WK1 (RdB, WB, C3B...). Ce qui empechait l'optimiseur a ete
  retire : les tableaux dynamiques (Array Of) des commandes Donnees (tri,
  requetes, frequence, matrices, regression) sont devenus des tableaux
  sur le tas (ZAlloc, ZFree) : un seul type gere dans le programme et
  OS2PC efface toutes les variables locales de chaque routine (REP STOSB
  par EDI) ; Stats n'a plus de procedures imbriquees ; EvalCode laisse les
  constantes, plages et chaines a EvConst, EvRange et EvString ; DigitsOf
  pose ses chiffres dans un tableau ; FnIndex lit une table de 256 codes.
  Le banc /BENCH mesure le gain (WIKI, page Construction). *)

Program _123;

{$R-,S-,I-}
{$M 2097152}
{$IFDEF OS2PC}
{ demande 335 : variables locales en registres (ESI, EDI, EBX) et
  optimisations a lucarne d'OS2PC ; parametres des routines Register
  dans EAX, EDX et ECX }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{$IFDEF OS2PC}
Uses DOS;
{$ELSE}
Uses DOS, Math;
{$ENDIF}

Const
  Version = '1.0';
  ProgName = 'Zero 1-2-3';
  MaxC = 256;                 { colonnes A a IV }
  MaxR = 8192;                { lignes 1 a 8192 }
  ScrW = 80;
  MaxScrH = 60;
  MaxNames = 256;
  MaxCode = 1024;             { octets d'une formule compilee }
  MaxEval = 2048;             { pile d'evaluation }
  MaxDepth = 150;             { profondeur du calcul en ordre naturel }
  MaxGraphs = 16;
  MaxMenu = 700;
  MaxStored = 48;
  MaxMacroStack = 32;
  MaxHelpLines = 1400;
  MaxHelpTopics = 64;
  MaxFiles = 400;
  MaxKeyQ = 512;

  { genres des cellules }
  ckLabel = 1; ckNumber = 2; ckFormula = 3; ckBlank = 4;
  { genres des valeurs }
  vNum = 0; vStr = 1; vErr = 2; vNA = 3; vRange = 4; vBlank = 5;

  { octet de format : types }
  fmFixed = 0; fmSci = 1; fmCur = 2; fmPct = 3; fmComma = 4; fmSpecial = 7;
  { formats speciaux (bits 0 a 3) }
  fsPlusMinus = 0; fsGeneral = 1; fsD1 = 2; fsD2 = 3; fsD3 = 4; fsText = 5;
  fsHidden = 6; fsD6 = 7; fsD7 = 8; fsD4 = 9; fsD5 = 10; fsD8 = 11; fsD9 = 12;
  fsDefault = 15;
  FmtDefault = $FF;           { protege, format par defaut }

  { touches : caractere, ou code de balayage du BIOS * 256 }
  kBS = 8; kTab = 9; kEnter = 13; kEsc = 27; kBreak = 3;
  kF1 = $3B00; kF2 = $3C00; kF3 = $3D00; kF4 = $3E00; kF5 = $3F00;
  kF6 = $4000; kF7 = $4100; kF8 = $4200; kF9 = $4300; kF10 = $4400;
  kShF10 = $5D00; kCtF10 = $6700;
  kAltF1 = $6800; kAltF2 = $6900; kAltF3 = $6A00; kAltF4 = $6B00;
  kHome = $4700; kUp = $4800; kPgUp = $4900; kLeft = $4B00; kRight = $4D00;
  kEnd = $4F00; kDown = $5000; kPgDn = $5100; kIns = $5200; kDel = $5300;
  kCtLeft = $7300; kCtRight = $7400; kCtEnd = $7500; kCtPgDn = $7600;
  kCtHome = $7700; kCtPgUp = $8400; kShTab = $0F00;
  kMouse = $10000;            { clic du bouton gauche (MouX, MouY) }
  kMouseR = $20000;
  kNone = 0;

  { modes (indicateur en haut a droite) }
  mdReady = 0; mdValue = 1; mdLabel = 2; mdEdit = 3; mdPoint = 4; mdMenu = 5;
  mdHelp = 6; mdError = 7; mdWait = 8; mdNames = 9; mdFiles = 10; mdFind = 11;
  mdStat = 12;

  { attributs de l'ecran }
  atNorm = $07;
  atBorder = $30;
  atPtr = $70;
  atMenuSel = $70;
  atMode = $70;
  atInd = $70;
  atUnprot = $0A;
  atTitle = $0F;

  { plages gardees (corrigees par Insere, Detruit et Deplace) }
  srPrint = 0; srBordC = 1; srBordR = 2;
  srGrX = 3;                  { 3 a 9 : X, A a F }
  srGrLab = 10;               { 10 a 15 : intitules A a F }
  srFill = 16; srTable = 17; srTIn1 = 18; srTIn2 = 19;
  srSort = 20; srKey1 = 21; srKey2 = 22;
  srQIn = 23; srQCrit = 24; srQOut = 25;
  srDistV = 26; srDistB = 27;
  srRegX = 28; srRegY = 29; srRegOut = 30;
  srParseIn = 31; srParseOut = 32;
  srMatA = 33; srMatB = 34; srMatOut = 35;
  srSearch = 36; srInput = 37;
  NStored = 38;

Type
  PStr = ^String;
  TBytes = Array[0..1048575] Of Byte;
  PBytes = ^TBytes;
  TCell = Record
    Kind : Byte;              { ckLabel, ckNumber, ckFormula, ckBlank }
    Fmt : Byte;               { octet de format de Lotus }
    RK : Byte;                { resultat d'une formule : vNum, vStr, vErr, vNA }
    State : Byte;             { recalcul : 0 a faire, 1 en cours, 2 fait }
    Num : Double;             { nombre, ou resultat numerique }
    Txt : PBytes;             { libelle (avec prefixe) ou resultat texte }
    TxtCap : LongInt;
    Code : PBytes;            { formule compilee (forme des .WK1) }
    CodeLen : LongInt;
  End;
  PCell = ^TCell;
  TRowArr = Array[0..MaxC - 1] Of PCell;
  PRowArr = ^TRowArr;
  TVal = Record
    K : Byte;
    Lbl : Boolean;            { chaine venue d'une cellule (vaut 0 en calcul) }
    IsRef : Boolean;          { valeur lue d'une cellule (C1, R1) }
    N : Double;
    C1, R1, C2, R2 : LongInt; { plage }
    S : String;
  End;
  TValArr = Array[0..MaxEval - 1] Of TVal;
  PValArr = ^TValArr;
  TRng = Record
    C1, R1, C2, R2 : LongInt; { C1 < 0 : non defini }
  End;
  TGraph = Record
    GType : LongInt;          { 0 Ligne, 1 Barres, 2 XY, 3 Empile, 4 Secteur }
    R : Array[0..6] Of TRng;  { X, A a F }
    L : Array[1..6] Of TRng;  { intitules A a F }
    Title : Array[0..3] Of String[39];
    Legend : Array[1..6] Of String[19];
    Grid : LongInt;           { 0 aucune, 1 horizontale, 2 verticale, 3 les deux }
    Color : Boolean;
    LineFmt : Array[1..6] Of Byte;   { 0 lignes, 1 symboles, 2 les deux, 3 aucun }
    LabPos : Array[1..6] Of Byte;    { 0 centre, 1 droite, 2 dessous, 3 gauche, 4 dessus }
    YAuto, XAuto : Boolean;
    YLow, YHigh, XLow, XHigh : Double;
    YFmt, XFmt : Byte;
    Skip : LongInt;
  End;
  TByte8 = Array[0..7] Of Byte;
  TByte10 = Array[0..9] Of Byte;

Var
  { feuille }
  Rows : Array[0..MaxR - 1] Of PRowArr;
  ColW : Array[0..MaxC - 1] Of Byte;     { 0 : largeur par defaut }
  ColHide : Array[0..MaxC - 1] Of Boolean;
  DefColW : LongInt;
  GlobFmt : Byte;                        { format global (type special 1 : general) }
  GlobLabel : Char;
  GlobZero : Boolean;
  GlobProt : Boolean;
  RecalcAuto : Boolean;
  RecalcOrder : LongInt;                 { 0 naturel, 1 colonne, 2 ligne }
  IterCount : LongInt;
  NeedCalc : Boolean;
  CircFound : Boolean;
  CircC, CircR : LongInt;
  InRecalc : Boolean;
  CalcDepth : LongInt;
  Deferred : Boolean;
  { noms de plages }
  NmName : Array[0..MaxNames - 1] Of String[15];
  NmR : Array[0..MaxNames - 1] Of TRng;
  NNames : LongInt;
  { plages gardees }
  SR : Array[0..MaxStored - 1] Of TRng;
  { fichier }
  FileName : String;
  Modified : Boolean;
  WorkDir : String;
  ExeDir : String;
  LoadWarn : LongInt;
  LoadMsg : String;
  { pointeur, fenetres, titres }
  CurC, CurR : LongInt;
  PaneTop, PaneLeft : Array[0..1] Of LongInt;
  PaneCurC, PaneCurR : Array[0..1] Of LongInt;
  ActPane : LongInt;
  SplitKind : LongInt;                   { 0 aucune, 1 horizontale, 2 verticale }
  SplitPos : LongInt;                    { ligne ou colonne de l'ecran }
  SyncScroll : Boolean;
  TitleKind : LongInt;                   { 0 aucun, 1 horizontaux, 2 verticaux, 3 les deux }
  TitleR0, TitleRN, TitleC0, TitleCN : LongInt;
  EndMode : Boolean;
  InsMode : Boolean;
  StepMode : Boolean;
  { ecran }
  ScrH : LongInt;
  Scr, Old : Array[0..MaxScrH * ScrW - 1] Of Word;
  SaveScr : Array[0..MaxScrH * ScrW - 1] Of Word;
  CurOn : Boolean;
  CurX, CurY : LongInt;
  OldCurX, OldCurY, OldCurShape : LongInt;
  Mode : LongInt;
  ModeText : String[10];
  StatusMsg : String;
  { saisie }
  InBuf : String;
  InPos : LongInt;
  EntryC, EntryR : LongInt;
  { surlignage d'une plage (POINT) }
  HiOn : Boolean;
  HiC1, HiR1, HiC2, HiR2 : LongInt;
  { lignes 2 et 3 du panneau }
  PanelHiX, PanelHiW : LongInt;
  PanelLine2, PanelLine3 : String;
  PanelCurX : LongInt;                   { curseur sur la ligne 2 (-1 : aucun) }
  MenuDrawn : Boolean;
  MenuItemX : Array[0..31] Of LongInt;
  MenuItemW : Array[0..31] Of LongInt;
  MenuItemN : LongInt;
  MenuSelIdx : LongInt;
  { evenements }
  KI : Array[0..15] Of Byte;
  MouH, MySes, Hcon, HconT, ConMouAtt, ConKbd : LongInt;
  MouB1, MouLastX, MouLastY : LongInt;
  MouX, MouY : LongInt;
  KeyQ : Array[0..MaxKeyQ - 1] Of LongInt;
  KeyQH, KeyQT : LongInt;
  LastShift : LongInt;
  TestMode : Boolean;
  ConsoleOut : Boolean;
  Dummy : LongInt;
  { evaluation }
  ES : PValArr;
  ESP : LongInt;
  EvalOrgC, EvalOrgR : LongInt;
  { formules : compilation }
  CBuf : Array[0..MaxCode + 15] Of Byte;
  CLen : LongInt;
  CSrc : String;
  CPos : LongInt;
  CErr : LongInt;
  COrgC, COrgR : LongInt;
  CFirst : Boolean;
  CForWKS : Boolean;
  { formules : redaction }
  DStk : Array[0..63] Of String;
  DPrec : Array[0..63] Of LongInt;
  { menus }
  MName : Array[0..MaxMenu - 1] Of String[16];
  MDesc : Array[0..MaxMenu - 1] Of String[78];
  MFirst, MNext, MParent, MCmd : Array[0..MaxMenu - 1] Of LongInt;
  MCount : LongInt;
  MRoot : LongInt;
  { reglages internationaux et par defaut }
  DecPt, ThouSep : Char;
  CurSym : String[6];
  CurPrefix : Boolean;
  DateIntl : LongInt;                    { 0 MM/JJ/AA, 1 JJ/MM/AA, 2 JJ.MM.AA, 3 AA-MM-JJ }
  TimeIntl : LongInt;                    { 0 HH:MM:SS, 1 HH.MM.SS, 2 HH,MM,SS, 3 HHhMMmSSs }
  ClockKind : LongInt;                   { 0 date et heure, 1 internationale, 2 aucune, 3 fichier }
  PrnDevice : String;
  { impression }
  PrnHeader, PrnFooter : String;
  PrnSetup : String;
  PrnLeft, PrnRight, PrnTop, PrnBottom, PrnPageLen : LongInt;
  PrnFormulas : Boolean;                 { Autres : formules des cellules }
  PrnUnformatted : Boolean;
  PrnToFile : Boolean;
  PrnFile : String;
  PrnPage : LongInt;
  PrnLineOnPage : LongInt;
  PrnOut : Text;
  PrnOpen : Boolean;
  PrnErr : Boolean;
  { graphiques }
  Gr : TGraph;
  GrName : Array[0..MaxGraphs - 1] Of String[15];
  GrSaved : Array[0..MaxGraphs - 1] Of TGraph;
  NGraphs : LongInt;
  { outils }
  FillStart, FillStep, FillStop : Double;
  Key1Desc, Key2Desc : Boolean;
  RegZero : Boolean;
  ParseFmt : String;
  LastQuery : LongInt;                   { F7 : 0 aucune, 1 Cherche, 2 Extrait, 3 Unique, 4 Supprime }
  LastTable : LongInt;                   { F8 : 0 aucune, 1 table 1, 2 table 2 }
  { recherche (Champ Cherche) }
  SearchStr, ReplStr : String;
  { macros }
  MacRun : Boolean;
  MacC, MacR, MacP : LongInt;
  MacStkC, MacStkR, MacStkP : Array[0..MaxMacroStack - 1] Of LongInt;
  MacSP : LongInt;
  MacPause : Boolean;
  MacRepKey, MacRepN : LongInt;
  MacFromMacro : Boolean;
  MacIndicate : String[10];
  { aide }
  HelpLine : Array[0..MaxHelpLines - 1] Of PStr;
  NHelpLines : LongInt;
  HelpTopicName : Array[0..MaxHelpTopics - 1] Of String[40];
  HelpTopicLine : Array[0..MaxHelpTopics - 1] Of LongInt;
  NHelpTopics : LongInt;
  { fichiers (listes) }
  FList : Array[0..MaxFiles - 1] Of String[40];
  NFList : LongInt;
  { divers }
  RandSeed2 : LongInt;
  Quit : Boolean;
  TestOk, TestBad : LongInt;
  TestDir : String;
  ArgBuf, FailBuf, NameZ : Array[0..1023] Of Byte;

{ ==================================================================== }
{ Partie 1 - Appels au systeme (OS/2) et sortie des essais             }
{ ==================================================================== }

{$IFDEF OS2PC}
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetState(PState, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouDrawPtr(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouRemovePtr(PRect, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function ScreenGroupToFPConsole(Sg : LongInt) : LongInt; External 'PMVIOP' Name 'SCREENGROUPTOFPCONSOLE';
Function WinConsoleAttachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEATTACHMOUSEUSER';
Function WinConsoleDetachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEDETACHMOUSEUSER';
Function WinConsoleReadPointerEvent(Hc, PEv, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADPOINTEREVENT';
Function WinConsoleOpenKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEOPENKBD';
Function WinConsoleCloseKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLECLOSEKBD';
Function WinConsoleReadKeyEvent(Hc, PKey, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADKEYEVENT';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ecriture sur le port serie COM1 (mode /TEST) }
Procedure ComPut(C : LongInt);
Begin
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

{ exceptions du x87 masquees : un debordement ou une division par zero
  donne l'infini ou NaN, verifie ensuite (ERR), au lieu d'arreter }
Procedure FpuQuiet;
Var X : Word;
Begin
  X := $137F;
  asm
    fldcw X
  end;
End;

Procedure PutZ(Var B : Array Of Byte; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
End;
{$ELSE}
Procedure FpuQuiet;
Begin
  SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
End;

Function KTicks : LongInt;
Var H, M, S, S100 : Word;
Begin
  GetTime(H, M, S, S100);
  KTicks := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + S100 * 10;
End;
{$ENDIF}

Procedure Log(S : String);
Var I : LongInt;
Begin
{$IFDEF OS2PC}
  If ConsoleOut Then WriteLn(S)
  Else
  Begin
    For I := 1 To Length(S) Do ComPut(Ord(S[I]));
    ComPut(13);
    ComPut(10);
  End;
{$ELSE}
  I := 0;
  WriteLn(S);
{$ENDIF}
End;

Procedure Beep;
Begin
{$IFDEF OS2PC}
  If Not TestMode Then Dummy := DosBeep(880, 60);
{$ENDIF}
End;

Procedure Pause(Ms : LongInt);
Begin
{$IFDEF OS2PC}
  Dummy := DosSleep(Ms);
{$ENDIF}
End;

{ ==================================================================== }
{ Partie 2 - Utilitaires : chaines, nombres, dates, jeux de caracteres }
{ ==================================================================== }

Const
  { page de code 850 -> Latin-1 (LICS de Lotus pour les lettres
    accentuees) ; 0 : pas d'equivalent }
  CpLat : Array[128..255] Of Byte = (
    $C7,$FC,$E9,$E2,$E4,$E0,$E5,$E7,$EA,$EB,$E8,$EF,$EE,$EC,$C4,$C5,
    $C9,$E6,$C6,$F4,$F6,$F2,$FB,$F9,$FF,$D6,$DC,$F8,$A3,$D8,$D7,$00,
    $E1,$ED,$F3,$FA,$F1,$D1,$AA,$BA,$BF,$AE,$AC,$BD,$BC,$A1,$AB,$BB,
    $00,$00,$00,$00,$00,$C1,$C2,$C0,$A9,$00,$00,$00,$00,$A2,$A5,$00,
    $00,$00,$00,$00,$00,$00,$E3,$C3,$00,$00,$00,$00,$00,$00,$00,$A4,
    $F0,$D0,$CA,$CB,$C8,$00,$CD,$CE,$CF,$00,$00,$00,$00,$A6,$CC,$00,
    $D3,$DF,$D4,$D2,$F5,$D5,$B5,$FE,$DE,$DA,$DB,$D9,$FD,$DD,$AF,$B4,
    $AD,$B1,$00,$BE,$B6,$A7,$F7,$B8,$B0,$A8,$B7,$B9,$B3,$B2,$00,$A0);

  MonEn : Array[1..12] Of String[3] = ('JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC');
  MonFr : Array[1..12] Of String[3] = ('Jan','F'#130'v','Mar','Avr','Mai','Jun','Jul','Ao'#150,'Sep','Oct','Nov','D'#130'c');
  MonFrA : Array[1..12] Of String[3] = ('JAN','FEV','MAR','AVR','MAI','JUN','JUL','AOU','SEP','OCT','NOV','DEC');
  MonDays : Array[1..12] Of LongInt = (31,28,31,30,31,30,31,31,30,31,30,31);

Var
  LatCp : Array[0..255] Of Byte;

Procedure InitCharsets;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
    If K < 128 Then LatCp[K] := K Else LatCp[K] := Ord('?');
  For K := 128 To 255 Do
    If CpLat[K] <> 0 Then LatCp[CpLat[K]] := K;
End;

Function CpToLics(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C >= 128 Then
    Begin
      If CpLat[C] <> 0 Then S[K] := Chr(CpLat[C])
      Else If (C = $B3) Or (C = $BA) Then S[K] := '|'
      Else If (C = $C4) Or (C = $CD) Then S[K] := '-'
      Else S[K] := '+';
    End;
  End;
  CpToLics := S;
End;

Function LicsToCp(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := Chr(LatCp[Ord(S[K])]);
  LicsToCp := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpCh(C : Char) : Char; Register;
Begin
  Case C Of
    'a'..'z' : UpCh := Chr(Ord(C) - 32);
    #130 : UpCh := 'E'; #138 : UpCh := 'E'; #136 : UpCh := 'E'; #137 : UpCh := 'E';
    #133 : UpCh := 'A'; #131 : UpCh := 'A'; #132 : UpCh := 'A';
    #135 : UpCh := 'C'; #147 : UpCh := 'O'; #148 : UpCh := 'O';
    #150 : UpCh := 'U'; #151 : UpCh := 'U'; #129 : UpCh := 'U';
    #139 : UpCh := 'I'; #140 : UpCh := 'I';
    #144 : UpCh := 'E';
  Else
    UpCh := C;
  End;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCh(S[K]);
  UpStr := S;
End;

Function LoCh(C : Char) : Char; Register;
Begin
  If (C >= 'A') And (C <= 'Z') Then LoCh := Chr(Ord(C) + 32) Else LoCh := C;
End;

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := LoCh(S[K]);
  LoStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  S := '';
  For K := 1 To N Do S := S + C;
  Rep := S;
End;

Function Spaces(N : LongInt) : String;
Begin
  Spaces := Rep(' ', N);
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

Function StartsWith(S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

{ ---- nombres en virgule flottante ---- }

{ vrai si D est un nombre fini (ni infini, ni NaN) }
Function IsFinite(D : Double) : Boolean;
Var B : TByte8;
Begin
  Move(D, B, 8);
  IsFinite := ((B[7] And $7F) <> $7F) Or ((B[6] And $F0) <> $F0);
End;

Function NaNValue : Double;
Var B : TByte8; D : Double;
Begin
  B[0] := 0; B[1] := 0; B[2] := 0; B[3] := 0; B[4] := 0; B[5] := 0; B[6] := $F8; B[7] := $FF;
  Move(B, D, 8);
  NaNValue := D;
End;

Function Pow10(N : LongInt) : Double;
Var R : Double; K : LongInt;
Begin
  If N < 0 Then
  Begin
    If N < -330 Then Pow10 := 0.0
    Else Pow10 := 1.0 / Pow10(-N);
    Exit;
  End;
  If N > 330 Then N := 330;
  R := 1.0;
  If N >= 22 Then
  Begin
    R := 1.0E22;
    N := N - 22;
    While N >= 22 Do
    Begin
      R := R * 1.0E22;
      N := N - 22;
    End;
  End;
  For K := 1 To N Do R := R * 10.0;
  Pow10 := R;
End;

Function FloorD(D : Double) : Double;
Var I : Double;
Begin
  I := Int(D);
  If (D < 0) And (I <> D) Then I := I - 1.0;
  FloorD := I;
End;

Function Log10D(D : Double) : Double;
Begin
  Log10D := Ln(D) / Ln(10.0);
End;

{ chiffres d'un entier positif (valeur entiere d'un Double) }
{ demande 335 : les chiffres (des unites vers la gauche) sont poses dans
  T, la chaine est formee a la fin (plus de concatenation par chiffre) }
Function DigitsOf(X : Double) : String;
Var S : String; Q, D : Double; K, I : LongInt; T : Array[1..40] Of Char;
Begin
  If X < 1.0 Then
  Begin
    DigitsOf := '0';
    Exit;
  End;
  K := 0;
  While (X >= 1.0) And (K < 40) Do
  Begin
    Q := Int(X / 10.0);
    D := X - Q * 10.0;
    If D < 0 Then D := 0;
    If D > 9 Then D := 9;
    Inc(K);
    T[K] := Chr(48 + Trunc(D + 0.5));
    X := Q;
  End;
  S[0] := Chr(K);
  For I := 1 To K Do S[I] := T[K + 1 - I];
  DigitsOf := S;
End;

{ les 15 chiffres significatifs de D > 0 : D = 0,Dig x 10^(E+1) }
Procedure Digits15(D : Double; Var Dig : String; Var E : LongInt);
Var X : Double; Pass : LongInt;
Begin
  E := Trunc(FloorD(Log10D(D)));
  Pass := 0;
  Repeat
    { tres petits nombres : en deux fois (10^314 depasserait un Double) }
    If 14 - E > 290 Then X := (D * Pow10(290)) * Pow10(14 - E - 290)
    Else If 14 - E >= 0 Then X := D * Pow10(14 - E) Else X := D / Pow10(E - 14);
    X := Int(X + 0.5);
    Inc(Pass);
    If (X >= 1.0E15) And (Pass < 3) Then Inc(E)
    Else If (X < 1.0E14) And (Pass < 3) Then Dec(E)
    Else Pass := 9;
  Until Pass = 9;
  If X >= 1.0E15 Then X := 999999999999999.0;
  If X < 1.0E14 Then X := 100000000000000.0;
  Dig := DigitsOf(X);
End;

{ arrondit la chaine de chiffres a K chiffres ; rend Vrai si une retenue
  ajoute un chiffre en tete }
Function RoundDigits(Var Dig : String; K : LongInt) : Boolean;
Var Up : Boolean; I : LongInt;
Begin
  RoundDigits := False;
  If K >= Length(Dig) Then
  Begin
    While Length(Dig) < K Do Dig := Dig + '0';
    Exit;
  End;
  If K < 0 Then
  Begin
    Dig := '';
    Exit;
  End;
  Up := Dig[K + 1] >= '5';
  Dig := Copy(Dig, 1, K);
  If Not Up Then Exit;
  I := K;
  While (I >= 1) And (Dig[I] = '9') Do
  Begin
    Dig[I] := '0';
    Dec(I);
  End;
  If I >= 1 Then Dig[I] := Chr(Ord(Dig[I]) + 1)
  Else
  Begin
    Dig := '1' + Dig;
    RoundDigits := True;
  End;
End;

{ nombre en virgule fixe, Nd decimales (sans separateur de milliers) ;
  le nombre est d'abord ramene a 15 chiffres significatifs, comme 1-2-3 }
Function FixStr(D : Double; Nd : LongInt) : String;
Var Neg, NonZero : Boolean; S, Dig, IP, FP : String; E, K, IntLen : LongInt;
Begin
  If Not IsFinite(D) Then
  Begin
    FixStr := 'ERR';
    Exit;
  End;
  If Nd < 0 Then Nd := 0;
  If Nd > 15 Then Nd := 15;
  Neg := D < 0;
  If Neg Then D := -D;
  If D = 0 Then
  Begin
    Dig := '';
    E := -1;
  End
  Else Digits15(D, Dig, E);
  K := E + 1 + Nd;
  If K > 240 Then
  Begin
    FixStr := Rep('*', 250);
    Exit;
  End;
  If RoundDigits(Dig, K) Then Inc(E);
  IntLen := E + 1;
  If IntLen <= 0 Then
  Begin
    IP := '0';
    FP := Copy(Rep('0', -IntLen) + Dig, 1, Nd);
  End
  Else
  Begin
    IP := Copy(Dig, 1, IntLen);
    FP := Copy(Dig, IntLen + 1, Nd);
  End;
  While Length(FP) < Nd Do FP := FP + '0';
  NonZero := False;
  For K := 1 To Length(Dig) Do If Dig[K] <> '0' Then NonZero := True;
  S := IP;
  If Nd > 0 Then S := S + DecPt + FP;
  If Neg And NonZero Then S := '-' + S;
  FixStr := S;
End;

{ separateurs de milliers dans la partie entiere }
Function AddThou(S : String) : String;
Var P, K, N : LongInt; Neg : Boolean; IP, R : String;
Begin
  Neg := (Length(S) > 0) And (S[1] = '-');
  If Neg Then Delete(S, 1, 1);
  P := Pos(DecPt, S);
  If P = 0 Then
  Begin
    IP := S; R := '';
  End
  Else
  Begin
    IP := Copy(S, 1, P - 1); R := Copy(S, P, 255);
  End;
  S := '';
  N := 0;
  For K := Length(IP) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then S := ThouSep + S;
    S := IP[K] + S;
    Inc(N);
  End;
  S := S + R;
  If Neg Then S := '-' + S;
  AddThou := S;
End;

{ supprime les zeros inutiles apres la virgule }
Function TrimZeros(S : String) : String;
Var P : LongInt;
Begin
  P := Pos(DecPt, S);
  If P > 0 Then
  Begin
    While (Length(S) > P) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    If S[Length(S)] = DecPt Then Delete(S, Length(S), 1);
  End;
  TrimZeros := S;
End;

{ notation scientifique : 1.23E+02 }
Function SciStr(D : Double; Nd : LongInt; TrimMant : Boolean) : String;
Var Neg : Boolean; E : LongInt; S, ES, Dig : String;
Begin
  If Not IsFinite(D) Then
  Begin
    SciStr := 'ERR';
    Exit;
  End;
  If Nd < 0 Then Nd := 0;
  If Nd > 14 Then Nd := 14;
  Neg := D < 0;
  If Neg Then D := -D;
  If D = 0 Then
  Begin
    E := 0;
    Dig := Rep('0', Nd + 1);
  End
  Else
  Begin
    Digits15(D, Dig, E);
    If RoundDigits(Dig, Nd + 1) Then
    Begin
      Inc(E);
      Dig := Copy(Dig, 1, Nd + 1);
    End;
  End;
  S := Dig[1];
  If Nd > 0 Then S := S + DecPt + Copy(Dig, 2, Nd);
  If TrimMant Then S := TrimZeros(S);
  ES := IStr(Abs(E));
  If Length(ES) < 2 Then ES := '0' + ES;
  If E < 0 Then ES := '-' + ES Else ES := '+' + ES;
  S := S + 'E' + ES;
  If Neg Then S := '-' + S;
  SciStr := S;
End;

{ format general dans W caracteres }
Function GenStr(D : Double; W : LongInt) : String;
Var A : Double; S : String; IntD, MaxDec, Dd, Neg : LongInt;
Begin
  If Not IsFinite(D) Then
  Begin
    GenStr := 'ERR';
    Exit;
  End;
  If W < 1 Then W := 1;
  If D = 0 Then
  Begin
    GenStr := '0';
    Exit;
  End;
  A := Abs(D);
  If D < 0 Then Neg := 1 Else Neg := 0;
  If (Frac(A) = 0) And (A < 1.0E15) Then
  Begin
    S := FixStr(D, 0);
    If Length(S) <= W Then
    Begin
      GenStr := S;
      Exit;
    End;
  End;
  If (A < 1.0E15) And (A >= 1.0E-9) Then
  Begin
    If A >= 1.0 Then IntD := Length(DigitsOf(Int(A))) Else IntD := 1;
    MaxDec := W - IntD - 1 - Neg;
    If A >= 1.0 Then
    Begin
      If MaxDec > 15 - IntD Then MaxDec := 15 - IntD;
    End
    Else If MaxDec > 15 Then MaxDec := 15;
    If MaxDec >= 1 Then
    Begin
      S := TrimZeros(FixStr(D, MaxDec));
      If (S <> '0') And (S <> '-0') And (Length(S) <= W) Then
        If (A >= 1.0E-4) Or (Length(S) >= 8) Then
        Begin
          GenStr := S;
          Exit;
        End;
    End;
  End;
  Dd := W - 6 - Neg;
  If Dd > 14 Then Dd := 14;
  While Dd >= 0 Do
  Begin
    S := SciStr(D, Dd, True);
    If Length(S) <= W Then
    Begin
      GenStr := S;
      Exit;
    End;
    Dec(Dd);
  End;
  GenStr := Rep('*', W);
End;

{ forme la plus courte d'un nombre (panneau, formules) }
Function NumShort(D : Double) : String;
Var S : String; C : Char;
Begin
  C := DecPt;
  DecPt := '.';
  S := GenStr(D, 24);
  DecPt := C;
  NumShort := S;
End;

{ lecture d'un nombre : signe, chiffres, point, exposant (tout S) }
Function ParseNum(S : String; Var D : Double) : Boolean;
Var P, E, ESign, Digs, Adj : LongInt; M : Double; Neg, Any : Boolean;
Begin
  ParseNum := False;
  S := Trim(S);
  If S = '' Then Exit;
  P := 1; Neg := False;
  If (S[P] = '+') Or (S[P] = '-') Then
  Begin
    Neg := S[P] = '-';
    Inc(P);
  End;
  M := 0; Digs := 0; Adj := 0; Any := False;
  While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
  Begin
    If Digs < 17 Then
    Begin
      M := M * 10.0 + (Ord(S[P]) - 48);
      If M > 0 Then Inc(Digs);
    End
    Else Inc(Adj);
    Any := True;
    Inc(P);
  End;
  If (P <= Length(S)) And ((S[P] = '.') Or (S[P] = DecPt)) Then
  Begin
    Inc(P);
    While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
    Begin
      If Digs < 17 Then
      Begin
        M := M * 10.0 + (Ord(S[P]) - 48);
        If M > 0 Then Inc(Digs);
        Dec(Adj);
      End;
      Any := True;
      Inc(P);
    End;
  End;
  If Not Any Then Exit;
  If (P <= Length(S)) And ((S[P] = 'E') Or (S[P] = 'e')) Then
  Begin
    Inc(P);
    ESign := 1;
    If (P <= Length(S)) And ((S[P] = '+') Or (S[P] = '-')) Then
    Begin
      If S[P] = '-' Then ESign := -1;
      Inc(P);
    End;
    If (P > Length(S)) Or (S[P] < '0') Or (S[P] > '9') Then Exit;
    E := 0;
    While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
    Begin
      If E < 10000 Then E := E * 10 + Ord(S[P]) - 48;
      Inc(P);
    End;
    Adj := Adj + ESign * E;
  End;
  If P <= Length(S) Then Exit;
  If Adj >= 0 Then M := M * Pow10(Adj)
  Else If Adj > -300 Then M := M / Pow10(-Adj)
  Else M := (M / Pow10(300)) / Pow10(-Adj - 300);
  If Not IsFinite(M) Then Exit;
  If Neg Then M := -M;
  D := M;
  ParseNum := True;
End;

{ ---- dates de Lotus : 1 = 1er janvier 1900 (29 fevrier 1900 compris) ---- }

Function DaysFromCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Doy := (153 * (M - 3) + 2) Div 5 + D - 1 Else Doy := (153 * (M + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFromCivil := Era * 146097 + Doe - 730425;
End;

Procedure CivilFromDays(Z : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z := Z + 730425;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0) Or (Y = 1900);
End;

{ numero de serie de Lotus ; -1 si la date est invalide }
Function DateSerial(Y, M, D : LongInt) : LongInt;
Var N : LongInt;
Begin
  DateSerial := -1;
  If (M < 1) Or (M > 12) Or (D < 1) Or (Y < 1900) Or (Y > 2099) Then Exit;
  N := MonDays[M];
  If (M = 2) And IsLeap(Y) Then N := 29;
  If D > N Then Exit;
  If (Y = 1900) And (M = 2) And (D = 29) Then DateSerial := 60
  Else If (Y = 1900) And (M <= 2) Then DateSerial := DaysFromCivil(Y, M, D) - DaysFromCivil(1899, 12, 31)
  Else DateSerial := DaysFromCivil(Y, M, D) - DaysFromCivil(1899, 12, 30);
End;

Procedure SerialToDate(S : LongInt; Var Y, M, D : LongInt);
Begin
  If S = 60 Then
  Begin
    Y := 1900; M := 2; D := 29;
  End
  Else If S < 60 Then CivilFromDays(DaysFromCivil(1899, 12, 31) + S, Y, M, D)
  Else CivilFromDays(DaysFromCivil(1899, 12, 30) + S, Y, M, D);
End;

Function Two(N : LongInt) : String;
Var S : String;
Begin
  S := IStr(N Mod 100);
  If Length(S) < 2 Then S := '0' + S;
  Two := S;
End;

Function NowSerial : Double;
Var Y, M, D, Dw, H, Mi, S, S100 : Word; Sr : LongInt;
Begin
  GetDate(Y, M, D, Dw);
  GetTime(H, Mi, S, S100);
  Sr := DateSerial(Y, M, D);
  If Sr < 0 Then Sr := 0;
  NowSerial := Sr + (LongInt(H) * 3600 + LongInt(Mi) * 60 + S) / 86400.0;
End;

{ ---- adresses ---- }

Function ColName(C : LongInt) : String;
Begin
  If C < 26 Then ColName := Chr(65 + C)
  Else ColName := Chr(64 + C Div 26) + Chr(65 + C Mod 26);
End;

Function CellName(C, R : LongInt) : String;
Begin
  CellName := ColName(C) + IStr(R + 1);
End;

Function RngName(C1, R1, C2, R2 : LongInt) : String;
Begin
  RngName := CellName(C1, R1) + '..' + CellName(C2, R2);
End;

Function IsLetter(C : Char) : Boolean; Register;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z'));
End;

Function IsDigit(C : Char) : Boolean; Register;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

{ lit une adresse ($A$1) a partir de P ; avance P }
Function ParseAddr(Var S : String; Var P : LongInt; Var C, R : LongInt; Var AC, AR : Boolean) : Boolean;
Var Q, Cc, Rr, N : LongInt;
Begin
  ParseAddr := False;
  Q := P;
  AC := False; AR := False;
  If (Q <= Length(S)) And (S[Q] = '$') Then
  Begin
    AC := True; Inc(Q);
  End;
  N := 0; Cc := 0;
  While (Q <= Length(S)) And IsLetter(S[Q]) And (N < 3) Do
  Begin
    Cc := Cc * 26 + (Ord(UpCh(S[Q])) - 64);
    Inc(Q); Inc(N);
  End;
  If (N = 0) Or (N > 2) Then Exit;
  Dec(Cc);
  If Cc >= MaxC Then Exit;
  If (Q <= Length(S)) And (S[Q] = '$') Then
  Begin
    AR := True; Inc(Q);
  End;
  If (Q > Length(S)) Or Not IsDigit(S[Q]) Then Exit;
  Rr := 0; N := 0;
  While (Q <= Length(S)) And IsDigit(S[Q]) Do
  Begin
    If Rr < 100000 Then Rr := Rr * 10 + Ord(S[Q]) - 48;
    Inc(Q); Inc(N);
  End;
  If (Rr < 1) Or (Rr > MaxR) Then Exit;
  { une adresse n'est pas suivie d'une lettre ou d'un chiffre }
  If (Q <= Length(S)) And (IsLetter(S[Q]) Or (S[Q] = '_')) Then Exit;
  C := Cc; R := Rr - 1;
  P := Q;
  ParseAddr := True;
End;

Function WildMatch(Mask, S : String) : Boolean;
Var M, N, SM, SN : LongInt;
Begin
  Mask := UpStr(Mask); S := UpStr(S);
  M := 1; N := 1; SM := 0; SN := 0;
  While N <= Length(S) Do
  Begin
    If (M <= Length(Mask)) And ((Mask[M] = '?') Or (Mask[M] = S[N])) Then
    Begin
      Inc(M); Inc(N);
    End
    Else If (M <= Length(Mask)) And (Mask[M] = '*') Then
    Begin
      SM := M; SN := N; Inc(M);
    End
    Else If SM > 0 Then
    Begin
      M := SM + 1; Inc(SN); N := SN;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (M <= Length(Mask)) And (Mask[M] = '*') Do Inc(M);
  WildMatch := M > Length(Mask);
End;

{ ---- fichiers ---- }

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  R := IOResult;
  FileMode := 2;
  If R = 0 Then Close(F);
  FileExists := R = 0;
End;

Function DirExists(D : String) : Boolean;
Var SR : SearchRec;
Begin
  While (Length(D) > 3) And ((D[Length(D)] = '\') Or (D[Length(D)] = '/')) Do Delete(D, Length(D), 1);
  If (Length(D) = 2) And (D[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  FindFirst(D, Directory, SR);
  DirExists := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Function AddSlash(S : String) : String;
Begin
  If (S <> '') And (S[Length(S)] <> '\') And (S[Length(S)] <> '/') Then
  Begin
{$IFDEF OS2PC}
    S := S + '\';
{$ELSE}
    S := S + '/';
{$ENDIF}
  End;
  AddSlash := S;
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  S := NameOf(S);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, K, 255));
End;

Function ChangeExt(S, E : String) : String;
Var N : String; K : LongInt;
Begin
  N := NameOf(S);
  K := Length(N);
  While (K > 0) And (N[K] <> '.') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, Length(S) - (Length(N) - K + 1));
  ChangeExt := S + E;
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := S;
End;

{ ==================================================================== }
{ Partie 3 - Feuille : cellules, largeurs, noms, plages gardees        }
{ ==================================================================== }
{ La feuille est un tableau de 8192 lignes ; une ligne utilisee a un
  bloc de 256 adresses de cellules (alloue a la premiere cellule). Une
  cellule (TCell) garde son genre, son octet de format de Lotus, sa
  valeur, son texte (libelle avec prefixe, ou resultat texte d'une
  formule) et sa formule compilee (forme des .WK1). }

Function GetCell(C, R : LongInt) : PCell; Register;
Begin
  GetCell := Nil;
  If (C < 0) Or (C >= MaxC) Or (R < 0) Or (R >= MaxR) Then Exit;
  If Rows[R] = Nil Then Exit;
  GetCell := Rows[R]^[C];
End;

Function PutCell(C, R : LongInt) : PCell; Register;
Var P : PCell; K : LongInt;
Begin
  PutCell := Nil;
  If (C < 0) Or (C >= MaxC) Or (R < 0) Or (R >= MaxR) Then Exit;
  If Rows[R] = Nil Then
  Begin
    GetMem(Rows[R], SizeOf(TRowArr));
    For K := 0 To MaxC - 1 Do Rows[R]^[K] := Nil;
  End;
  P := Rows[R]^[C];
  If P = Nil Then
  Begin
    GetMem(P, SizeOf(TCell));
    FillChar(P^, SizeOf(TCell), 0);
    P^.Kind := ckBlank;
    P^.Fmt := FmtDefault;
    Rows[R]^[C] := P;
  End;
  PutCell := P;
End;

Procedure FreeTxt(P : PCell); Register;
Begin
  If P^.Txt <> Nil Then FreeMem(P^.Txt, P^.TxtCap);
  P^.Txt := Nil;
  P^.TxtCap := 0;
End;

Procedure FreeCode(P : PCell); Register;
Begin
  If P^.Code <> Nil Then FreeMem(P^.Code, P^.CodeLen);
  P^.Code := Nil;
  P^.CodeLen := 0;
End;

Procedure ClearCellData(P : PCell); Register;
Begin
  FreeTxt(P);
  FreeCode(P);
  P^.Kind := ckBlank;
  P^.RK := vNum;
  P^.Num := 0;
  P^.State := 0;
End;

Procedure DisposeCell(P : PCell);
Begin
  If P = Nil Then Exit;
  ClearCellData(P);
  FreeMem(P, SizeOf(TCell));
End;

{ retire la cellule (contenu et format) }
Procedure DelCell(C, R : LongInt);
Var P : PCell;
Begin
  P := GetCell(C, R);
  If P = Nil Then Exit;
  DisposeCell(P);
  Rows[R]^[C] := Nil;
End;

Function CellTxt(P : PCell) : String;
Var S : String;
Begin
  If (P = Nil) Or (P^.Txt = Nil) Then
  Begin
    CellTxt := '';
    Exit;
  End;
  Move(P^.Txt^[0], S, P^.Txt^[0] + 1);
  CellTxt := S;
End;

Procedure SetCellTxt(P : PCell; S : String);
Var N : LongInt;
Begin
  N := ((Length(S) + 1 + 15) Div 16) * 16;
  If (P^.Txt <> Nil) And (P^.TxtCap <> N) Then FreeTxt(P);
  If P^.Txt = Nil Then
  Begin
    GetMem(P^.Txt, N);
    P^.TxtCap := N;
  End;
  Move(S, P^.Txt^[0], Length(S) + 1);
End;

Procedure SetCellCode(P : PCell; Var B : Array Of Byte; N : LongInt);
Begin
  FreeCode(P);
  If N <= 0 Then Exit;
  GetMem(P^.Code, N);
  Move(B[0], P^.Code^[0], N);
  P^.CodeLen := N;
End;

{ libelle : S commence par son prefixe }
Procedure SetLabel(C, R : LongInt; S : String);
Var P : PCell;
Begin
  P := PutCell(C, R);
  If P = Nil Then Exit;
  ClearCellData(P);
  P^.Kind := ckLabel;
  SetCellTxt(P, S);
  Modified := True;
End;

Procedure SetNumber(C, R : LongInt; D : Double);
Var P : PCell;
Begin
  P := PutCell(C, R);
  If P = Nil Then Exit;
  ClearCellData(P);
  P^.Kind := ckNumber;
  P^.Num := D;
  Modified := True;
End;

Procedure SetFormula(C, R : LongInt; Var B : Array Of Byte; N : LongInt);
Var P : PCell;
Begin
  P := PutCell(C, R);
  If P = Nil Then Exit;
  ClearCellData(P);
  P^.Kind := ckFormula;
  SetCellCode(P, B, N);
  P^.RK := vNum;
  P^.Num := 0;
  Modified := True;
End;

{ efface le contenu ; garde le format et la protection }
Procedure EraseCell(C, R : LongInt);
Var P : PCell;
Begin
  P := GetCell(C, R);
  If P = Nil Then Exit;
  If P^.Fmt = FmtDefault Then DelCell(C, R)
  Else ClearCellData(P);
  Modified := True;
End;

{ copie profonde d'une cellule (Nil : cellule vide) }
Function CloneCell(P : PCell) : PCell;
Var Q : PCell;
Begin
  CloneCell := Nil;
  If P = Nil Then Exit;
  GetMem(Q, SizeOf(TCell));
  Q^ := P^;
  Q^.Txt := Nil; Q^.TxtCap := 0;
  Q^.Code := Nil; Q^.CodeLen := 0;
  If P^.Txt <> Nil Then
  Begin
    GetMem(Q^.Txt, P^.TxtCap);
    Q^.TxtCap := P^.TxtCap;
    Move(P^.Txt^[0], Q^.Txt^[0], P^.TxtCap);
  End;
  If P^.Code <> Nil Then
  Begin
    GetMem(Q^.Code, P^.CodeLen);
    Q^.CodeLen := P^.CodeLen;
    Move(P^.Code^[0], Q^.Code^[0], P^.CodeLen);
  End;
  CloneCell := Q;
End;

{ place la cellule P (deja allouee, ou Nil) en (C, R), en remplacant
  l'ancienne }
Procedure PlaceCell(C, R : LongInt; P : PCell);
Var K : LongInt;
Begin
  If (C < 0) Or (C >= MaxC) Or (R < 0) Or (R >= MaxR) Then
  Begin
    DisposeCell(P);
    Exit;
  End;
  If (P = Nil) And (Rows[R] = Nil) Then Exit;
  If Rows[R] = Nil Then
  Begin
    GetMem(Rows[R], SizeOf(TRowArr));
    For K := 0 To MaxC - 1 Do Rows[R]^[K] := Nil;
  End;
  If Rows[R]^[C] <> Nil Then DisposeCell(Rows[R]^[C]);
  Rows[R]^[C] := P;
End;

{ detache la cellule (sans la liberer) }
Function TakeCell(C, R : LongInt) : PCell;
Var P : PCell;
Begin
  P := GetCell(C, R);
  If P <> Nil Then Rows[R]^[C] := Nil;
  TakeCell := P;
End;

Function ColWidth(C : LongInt) : LongInt; Register;
Begin
  If (C < 0) Or (C >= MaxC) Then ColWidth := DefColW
  Else If ColW[C] = 0 Then ColWidth := DefColW
  Else ColWidth := ColW[C];
End;

{ dimension utilisee de la feuille (-1 si vide) }
Procedure UsedExtent(Var LC, LR : LongInt);
Var R, C : LongInt;
Begin
  LC := -1; LR := -1;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
        If Rows[R]^[C] <> Nil Then
        Begin
          If R > LR Then LR := R;
          If C > LC Then LC := C;
        End;
End;

Procedure ClearRows;
Var R, C : LongInt;
Begin
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
    Begin
      For C := 0 To MaxC - 1 Do
        If Rows[R]^[C] <> Nil Then DisposeCell(Rows[R]^[C]);
      FreeMem(Rows[R], SizeOf(TRowArr));
      Rows[R] := Nil;
    End;
End;

{ ---- plages ---- }

Procedure SetRng(Var X : TRng; C1, R1, C2, R2 : LongInt);
Var T : LongInt;
Begin
  If C1 > C2 Then
  Begin
    T := C1; C1 := C2; C2 := T;
  End;
  If R1 > R2 Then
  Begin
    T := R1; R1 := R2; R2 := T;
  End;
  X.C1 := C1; X.R1 := R1; X.C2 := C2; X.R2 := R2;
End;

Procedure NoRng(Var X : TRng);
Begin
  X.C1 := -1; X.R1 := 0; X.C2 := -1; X.R2 := 0;
End;

Function RngOk(Var X : TRng) : Boolean; Register;
Begin
  RngOk := (X.C1 >= 0) And (X.C1 < MaxC) And (X.C2 >= X.C1) And (X.C2 < MaxC) And
           (X.R1 >= 0) And (X.R2 >= X.R1) And (X.R2 < MaxR);
End;

Function RngText(Var X : TRng) : String;
Begin
  If RngOk(X) Then RngText := RngName(X.C1, X.R1, X.C2, X.R2) Else RngText := '';
End;

Function InRng(Var X : TRng; C, R : LongInt) : Boolean; Register;
Begin
  InRng := (C >= X.C1) And (C <= X.C2) And (R >= X.R1) And (R <= X.R2);
End;

{ ---- noms de plages ---- }

Function FindName(S : String) : LongInt;
Var K : LongInt;
Begin
  FindName := -1;
  S := UpStr(S);
  For K := 0 To NNames - 1 Do
    If NmName[K] = S Then
    Begin
      FindName := K;
      Exit;
    End;
End;

{ nom d'une plage exacte (pour la redaction des formules) }
Function NameOfRng(C1, R1, C2, R2 : LongInt) : LongInt;
Var K : LongInt;
Begin
  NameOfRng := -1;
  For K := 0 To NNames - 1 Do
    If (NmR[K].C1 = C1) And (NmR[K].R1 = R1) And (NmR[K].C2 = C2) And (NmR[K].R2 = R2) Then
    Begin
      NameOfRng := K;
      Exit;
    End;
End;

Procedure SortNames;
Var I, J : LongInt; T : String[15]; X : TRng;
Begin
  For I := 1 To NNames - 1 Do
  Begin
    T := NmName[I]; X := NmR[I];
    J := I - 1;
    While (J >= 0) And (NmName[J] > T) Do
    Begin
      NmName[J + 1] := NmName[J]; NmR[J + 1] := NmR[J];
      Dec(J);
    End;
    NmName[J + 1] := T; NmR[J + 1] := X;
  End;
End;

Function ValidName(S : String) : Boolean;
Var P, C, R : LongInt; AC, AR : Boolean; K : LongInt;
Begin
  ValidName := False;
  If (S = '') Or (Length(S) > 15) Then Exit;
  For K := 1 To Length(S) Do
    If S[K] In [' ', '+', '-', '*', '/', '^', '&', '(', ')', ',', ';', '.', '#', '"', '@', '=', '<', '>', '$', '{', '}', '~'] Then Exit;
  P := 1;
  If ParseAddr(S, P, C, R, AC, AR) And (P > Length(S)) Then Exit;
  ValidName := True;
End;

Function AddName(S : String; C1, R1, C2, R2 : LongInt) : Boolean;
Var K : LongInt;
Begin
  AddName := False;
  S := UpStr(S);
  If Not ValidName(S) Then Exit;
  K := FindName(S);
  If K < 0 Then
  Begin
    If NNames >= MaxNames Then Exit;
    K := NNames;
    Inc(NNames);
  End;
  NmName[K] := S;
  SetRng(NmR[K], C1, R1, C2, R2);
  SortNames;
  Modified := True;
  AddName := True;
End;

Procedure DelName(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NNames) Then Exit;
  For J := K To NNames - 2 Do
  Begin
    NmName[J] := NmName[J + 1];
    NmR[J] := NmR[J + 1];
  End;
  Dec(NNames);
  Modified := True;
End;

{ ==================================================================== }
{ Partie 4 - Formules : compilation, redaction, recriture des adresses }
{ ==================================================================== }
{ Forme compilee (celle des enregistrements FORMULA des .WK1) : notation
  polonaise inverse terminee par 03h.
    00h constante (8 octets IEEE)     01h variable (colonne, ligne : mots)
    02h plage (2 x 2 mots)            03h fin
    04h parentheses                   05h entier (2 octets)
    06h chaine (terminee par 0)       08h moins unaire
    09h + 0Ah - 0Bh * 0Ch / 0Dh ^     0Eh = 0Fh <> 10h <= 11h >= 12h < 13h >
    14h #AND# 15h #OR# 16h #NOT#      17h plus unaire   18h &
    1Fh a 79h : fonctions @ (les fonctions a nombre variable d'arguments
    sont suivies d'un octet : le nombre d'arguments).
  Adresse : bit 15 a 1 = relative, decalage en complement a deux sur 14
  bits par rapport a la cellule de la formule ; bit 15 a 0 = absolue. }

Const
  NFunc = 92;
  FnName : Array[0..NFunc - 1] Of String[11] = (
    'NA','ERR','ABS','INT','SQRT','LOG','LN','PI','SIN','COS',
    'TAN','ATAN2','ATAN','ASIN','ACOS','EXP','MOD','CHOOSE','ISNA','ISERR',
    'FALSE','TRUE','RAND','DATE','NOW','PMT','PV','FV','IF','DAY',
    'MONTH','YEAR','ROUND','TIME','HOUR','MINUTE','SECOND','ISNUMBER','ISSTRING','LENGTH',
    'VALUE','STRING','MID','CHAR','CODE','FIND','DATEVALUE','TIMEVALUE','CELLPOINTER','SUM',
    'AVG','COUNT','MIN','MAX','VLOOKUP','NPV','VAR','STD','IRR','HLOOKUP',
    'DSUM','DAVG','DCOUNT','DMIN','DMAX','DVAR','DSTD','INDEX','COLS','ROWS',
    'REPEAT','UPPER','LOWER','LEFT','RIGHT','REPLACE','PROPER','CELL','TRIM','CLEAN',
    'S','N','EXACT','@','RATE','TERM','CTERM','SLN','SYD','DDB',
    'TODAY','LEN');
  FnOp : Array[0..NFunc - 1] Of Byte = (
    $1F,$20,$21,$22,$23,$24,$25,$26,$27,$28,
    $29,$2A,$2B,$2C,$2D,$2E,$2F,$30,$31,$32,
    $33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,
    $3D,$3E,$3F,$40,$41,$42,$43,$44,$45,$46,
    $47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F,$50,
    $51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,
    $5B,$5C,$5D,$5E,$5F,$60,$61,$62,$63,$64,
    $65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,
    $6F,$70,$71,$73,$74,$75,$76,$77,$78,$79,
    $37,$46);
  FnArgs : Array[0..NFunc - 1] Of LongInt = (
    0,0,1,1,1,1,1,0,1,1,
    1,2,1,1,1,1,2,-1,1,1,
    0,0,0,3,0,3,3,3,3,1,
    1,1,2,3,1,1,1,1,1,1,
    1,2,3,1,1,3,1,1,1,-1,
    -1,-1,-1,-1,3,2,-1,-1,2,3,
    3,3,3,3,3,3,3,3,1,1,
    2,1,1,2,2,4,1,2,1,1,
    1,1,2,1,3,3,3,3,4,4,
    0,1);

{ indice de la fonction d'un code (redaction) ; -1 si inconnu ; demande
  335 : table des 256 codes remplie au premier appel (la recherche dans
  FnOp etait refaite pour chaque instruction de chaque formule) }
Var
  FnIdxTab : Array[0..255] Of LongInt;
  FnIdxOk : Boolean;

Procedure FnIdxInit;
Var K : LongInt;
Begin
  For K := 0 To 255 Do FnIdxTab[K] := -1;
  { la premiere fonction d'un code l'emporte, comme dans l'ancienne
    recherche (DATE et TODAY, LENGTH et LEN ont le meme code) }
  For K := NFunc - 3 DownTo 0 Do FnIdxTab[FnOp[K]] := K;
  FnIdxOk := True;
End;

Function FnIndex(Op : LongInt) : LongInt; Register;
Begin
  If Not FnIdxOk Then FnIdxInit;
  If (Op < 0) Or (Op > 255) Then FnIndex := -1
  Else FnIndex := FnIdxTab[Op];
End;

Function FnVariable(Op : LongInt) : Boolean; Register;
Begin
  FnVariable := (Op = $30) Or ((Op >= $50) And (Op <= $54)) Or (Op = $57) Or (Op = $58);
End;

{ longueur de l'instruction en P ; -1 si invalide }
Function OpLen(Var B : Array Of Byte; P, N : LongInt) : LongInt;
Var Op, Q : LongInt;
Begin
  OpLen := -1;
  If P >= N Then Exit;
  Op := B[P];
  Case Op Of
    $00 : If P + 9 <= N Then OpLen := 9;
    $01 : If P + 5 <= N Then OpLen := 5;
    $02 : If P + 9 <= N Then OpLen := 9;
    $03, $04 : OpLen := 1;
    $05 : If P + 3 <= N Then OpLen := 3;
    $06 :
      Begin
        Q := P + 1;
        While (Q < N) And (B[Q] <> 0) Do Inc(Q);
        If Q < N Then OpLen := Q - P + 1;
      End;
    $08..$18 : OpLen := 1;
    $1F..$79 :
      If FnIndex(Op) >= 0 Then
      Begin
        If FnVariable(Op) Then
        Begin
          If P + 2 <= N Then OpLen := 2;
        End
        Else OpLen := 1;
      End;
  End;
End;

Function RdW(Var B : Array Of Byte; P : LongInt) : LongInt;
Begin
  RdW := B[P] Or (B[P + 1] Shl 8);
End;

Function RdSW(Var B : Array Of Byte; P : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := B[P] Or (B[P + 1] Shl 8);
  If W >= 32768 Then W := W - 65536;
  RdSW := W;
End;

Procedure WrW(Var B : Array Of Byte; P, W : LongInt);
Begin
  B[P] := W And 255;
  B[P + 1] := (W Shr 8) And 255;
End;

{ adresse codee -> adresse absolue }
Procedure DecodeRef(WC, WR, OrgC, OrgR : LongInt; Var C, R : LongInt; Var AC, AR : Boolean);
Var Off : LongInt;
Begin
  If (WC And $8000) <> 0 Then
  Begin
    AC := False;
    Off := WC And $3FFF;
    If (Off And $2000) <> 0 Then Off := Off - $4000;
    C := (OrgC + Off) Mod MaxC;
    If C < 0 Then C := C + MaxC;
  End
  Else
  Begin
    AC := True;
    C := WC And $FF;
  End;
  If (WR And $8000) <> 0 Then
  Begin
    AR := False;
    Off := WR And $3FFF;
    If (Off And $2000) <> 0 Then Off := Off - $4000;
    R := (OrgR + Off) Mod MaxR;
    If R < 0 Then R := R + MaxR;
  End
  Else
  Begin
    AR := True;
    R := WR And $3FFF;
    If R >= MaxR Then R := MaxR - 1;
  End;
End;

Function EncodeCol(C, OrgC : LongInt; AC : Boolean) : LongInt; Register;
Var Off : LongInt;
Begin
  If AC Then EncodeCol := C
  Else
  Begin
    Off := C - OrgC;
    EncodeCol := $8000 Or (Off And $3FFF);
  End;
End;

Function EncodeRow(R, OrgR : LongInt; AR : Boolean) : LongInt; Register;
Var Off : LongInt;
Begin
  If AR Then EncodeRow := R
  Else
  Begin
    Off := R - OrgR;
    EncodeRow := $8000 Or (Off And $3FFF);
  End;
End;

Function RefText(C, R : LongInt; AC, AR : Boolean) : String;
Var S : String;
Begin
  S := '';
  If AC Then S := '$';
  S := S + ColName(C);
  If AR Then S := S + '$';
  RefText := S + IStr(R + 1);
End;

{ ---- compilation ---- }

Procedure CEmit(B : LongInt); Register;
Begin
  If CLen < MaxCode Then
  Begin
    CBuf[CLen] := B And 255;
    Inc(CLen);
  End
  Else If CErr = 0 Then CErr := CPos;
End;

Procedure CEmitW(W : LongInt); Register;
Begin
  CEmit(W And 255);
  CEmit((W Shr 8) And 255);
End;

Procedure CEmitD(D : Double);
Var B : TByte8; K : LongInt;
Begin
  Move(D, B, 8);
  For K := 0 To 7 Do CEmit(B[K]);
End;

Procedure CFail;
Begin
  If CErr = 0 Then CErr := CPos;
  If CErr = 0 Then CErr := 1;
End;

Procedure CSkip;
Begin
  While (CPos <= Length(CSrc)) And (CSrc[CPos] = ' ') Do Inc(CPos);
End;

Function CPeek : Char;
Begin
  CSkip;
  If CPos <= Length(CSrc) Then CPeek := CSrc[CPos] Else CPeek := #0;
End;

Function CMatch(S : String) : Boolean;
Begin
  CSkip;
  If UpStr(Copy(CSrc, CPos, Length(S))) = S Then
  Begin
    CMatch := True;
    CPos := CPos + Length(S);
  End
  Else CMatch := False;
End;

Procedure CEmitRef(C, R : LongInt; AC, AR : Boolean);
Begin
  CEmit($01);
  CEmitW(EncodeCol(C, COrgC, AC));
  CEmitW(EncodeRow(R, COrgR, AR));
End;

Procedure CEmitRange(C1, R1, C2, R2 : LongInt; AC1, AR1, AC2, AR2 : Boolean);
Var T : LongInt; TB : Boolean;
Begin
  If C1 > C2 Then
  Begin
    T := C1; C1 := C2; C2 := T; TB := AC1; AC1 := AC2; AC2 := TB;
  End;
  If R1 > R2 Then
  Begin
    T := R1; R1 := R2; R2 := T; TB := AR1; AR1 := AR2; AR2 := TB;
  End;
  CEmit($02);
  CEmitW(EncodeCol(C1, COrgC, AC1));
  CEmitW(EncodeRow(R1, COrgR, AR1));
  CEmitW(EncodeCol(C2, COrgC, AC2));
  CEmitW(EncodeRow(R2, COrgR, AR2));
End;

Procedure CExpr0; Forward;

Procedure CNumber;
Var Q : LongInt; D : Double; S : String;
Begin
  Q := CPos;
  While (CPos <= Length(CSrc)) And (IsDigit(CSrc[CPos]) Or (CSrc[CPos] = '.')) Do Inc(CPos);
  If (CPos <= Length(CSrc)) And ((CSrc[CPos] = 'E') Or (CSrc[CPos] = 'e')) Then
    If (CPos < Length(CSrc)) And (IsDigit(CSrc[CPos + 1]) Or
       (((CSrc[CPos + 1] = '+') Or (CSrc[CPos + 1] = '-')) And (CPos + 1 < Length(CSrc)) And IsDigit(CSrc[CPos + 2]))) Then
    Begin
      Inc(CPos);
      If (CSrc[CPos] = '+') Or (CSrc[CPos] = '-') Then Inc(CPos);
      While (CPos <= Length(CSrc)) And IsDigit(CSrc[CPos]) Do Inc(CPos);
    End;
  S := Copy(CSrc, Q, CPos - Q);
  If Not ParseNum(S, D) Then
  Begin
    CPos := Q;
    CFail;
    Exit;
  End;
  If (CPos <= Length(CSrc)) And (CSrc[CPos] = '%') Then
  Begin
    Inc(CPos);
    D := D / 100.0;
  End;
  If (Frac(D) = 0) And (D >= -32768.0) And (D <= 32767.0) Then
  Begin
    CEmit($05);
    CEmitW(Trunc(D) And $FFFF);
  End
  Else
  Begin
    CEmit($00);
    CEmitD(D);
  End;
End;

Procedure CFunction;
Var Q, K, N, Fi : LongInt; Nm : String;
Begin
  Inc(CPos);    { @ }
  Q := CPos;
  If (CPos <= Length(CSrc)) And (CSrc[CPos] = '@') Then Inc(CPos)
  Else
    While (CPos <= Length(CSrc)) And (IsLetter(CSrc[CPos]) Or IsDigit(CSrc[CPos])) Do Inc(CPos);
  Nm := UpStr(Copy(CSrc, Q, CPos - Q));
  Fi := -1;
  For K := 0 To NFunc - 1 Do
    If FnName[K] = Nm Then Fi := K;
  If Fi < 0 Then
  Begin
    CPos := Q;
    CFail;
    Exit;
  End;
  N := 0;
  If CPeek = '(' Then
  Begin
    Inc(CPos);
    If CPeek <> ')' Then
      Repeat
        CExpr0;
        If CErr <> 0 Then Exit;
        Inc(N);
        If (CPeek = ',') Or (CPeek = ';') Then Inc(CPos)
        Else Break;
      Until False;
    If CPeek <> ')' Then
    Begin
      CFail;
      Exit;
    End;
    Inc(CPos);
  End;
  If FnArgs[Fi] < 0 Then
  Begin
    If (N = 0) Or (N > 255) Then
    Begin
      CFail;
      Exit;
    End;
    CEmit(FnOp[Fi]);
    CEmit(N);
  End
  Else
  Begin
    If N <> FnArgs[Fi] Then
    Begin
      CFail;
      Exit;
    End;
    CEmit(FnOp[Fi]);
    If Nm = 'TODAY' Then CEmit($22);
  End;
End;

Procedure CPrimary;
Var C1, R1, C2, R2, Q, K : LongInt; AC1, AR1, AC2, AR2 : Boolean; Ch : Char; S : String; IsAddr, AbsN : Boolean;
Begin
  Ch := CPeek;
  CFirst := False;
  If Ch = '(' Then
  Begin
    Inc(CPos);
    CExpr0;
    If CErr <> 0 Then Exit;
    If CPeek <> ')' Then
    Begin
      CFail;
      Exit;
    End;
    Inc(CPos);
    CEmit($04);
  End
  Else If IsDigit(Ch) Or (Ch = '.') Then CNumber
  Else If Ch = '"' Then
  Begin
    Inc(CPos);
    Q := CPos;
    While (CPos <= Length(CSrc)) And (CSrc[CPos] <> '"') Do Inc(CPos);
    If CPos > Length(CSrc) Then
    Begin
      CFail;
      Exit;
    End;
    S := Copy(CSrc, Q, CPos - Q);
    Inc(CPos);
    CEmit($06);
    For K := 1 To Length(S) Do CEmit(Ord(S[K]));
    CEmit(0);
  End
  Else If Ch = '@' Then CFunction
  Else If (Ch = '$') Or IsLetter(Ch) Or (Ch = '_') Or (Ch = '\') Then
  Begin
    Q := CPos;
    IsAddr := ParseAddr(CSrc, CPos, C1, R1, AC1, AR1);
    { A1X ou TOTAL_1 : un nom qui commence comme une adresse }
    If IsAddr And (CPos <= Length(CSrc)) And (IsLetter(CSrc[CPos]) Or IsDigit(CSrc[CPos]) Or (CSrc[CPos] = '_')) Then
      IsAddr := False;
    If IsAddr Then
    Begin
      { plage : A1..B5 (un ou plusieurs points) }
      If (CPos <= Length(CSrc)) And (CSrc[CPos] = '.') Then
      Begin
        While (CPos <= Length(CSrc)) And (CSrc[CPos] = '.') Do Inc(CPos);
        If Not ParseAddr(CSrc, CPos, C2, R2, AC2, AR2) Then
        Begin
          CFail;
          Exit;
        End;
        CEmitRange(C1, R1, C2, R2, AC1, AR1, AC2, AR2);
      End
      Else CEmitRef(C1, R1, AC1, AR1);
    End
    Else
    Begin
      CPos := Q;
      AbsN := (CPos <= Length(CSrc)) And (CSrc[CPos] = '$');
      If AbsN Then Inc(CPos);
      Q := CPos;
      While (CPos <= Length(CSrc)) And Not (CSrc[CPos] In [' ', '+', '-', '*', '/', '^', '&', '(', ')', ',', ';', '.', '#', '"', '=', '<', '>']) Do Inc(CPos);
      S := Copy(CSrc, Q, CPos - Q);
      K := FindName(S);
      If K < 0 Then
      Begin
        CPos := Q;
        CFail;
        Exit;
      End;
      { comme 1-2-3 : un nom est une reference relative, $NOM absolue }
      If (NmR[K].C1 = NmR[K].C2) And (NmR[K].R1 = NmR[K].R2) Then CEmitRef(NmR[K].C1, NmR[K].R1, AbsN, AbsN)
      Else CEmitRange(NmR[K].C1, NmR[K].R1, NmR[K].C2, NmR[K].R2, AbsN, AbsN, AbsN, AbsN);
    End;
  End
  Else CFail;
End;

{ facteur de la puissance : signe puis primaire }
Procedure CPowArg;
Begin
  If CPeek = '-' Then
  Begin
    Inc(CPos);
    CPowArg;
    CEmit($08);
  End
  Else If CPeek = '+' Then
  Begin
    Inc(CPos);
    CPowArg;
    CEmit($17);
  End
  Else CPrimary;
End;

Procedure CExpr6;
Begin
  CPrimary;
  While (CErr = 0) And (CPeek = '^') Do
  Begin
    Inc(CPos);
    CPowArg;
    CEmit($0D);
  End;
End;

Procedure CExpr5;
Var First : Boolean;
Begin
  If CPeek = '-' Then
  Begin
    CFirst := False;
    Inc(CPos);
    CExpr5;
    CEmit($08);
  End
  Else If CPeek = '+' Then
  Begin
    First := CFirst;
    CFirst := False;
    Inc(CPos);
    CExpr5;
    If Not First Then CEmit($17);
  End
  Else CExpr6;
End;

Procedure CExpr4;
Var Op : Char;
Begin
  CExpr5;
  While CErr = 0 Do
  Begin
    Op := CPeek;
    If (Op = '*') Or (Op = '/') Then
    Begin
      Inc(CPos);
      CExpr5;
      If Op = '*' Then CEmit($0B) Else CEmit($0C);
    End
    Else Break;
  End;
End;

Procedure CExpr3;
Var Op : Char;
Begin
  CExpr4;
  While CErr = 0 Do
  Begin
    Op := CPeek;
    If (Op = '+') Or (Op = '-') Then
    Begin
      Inc(CPos);
      CExpr4;
      If Op = '+' Then CEmit($09) Else CEmit($0A);
    End
    Else Break;
  End;
End;

Procedure CExpr2;
Var Op : LongInt;
Begin
  CExpr3;
  While CErr = 0 Do
  Begin
    Op := 0;
    If CMatch('<>') Then Op := $0F
    Else If CMatch('<=') Then Op := $10
    Else If CMatch('>=') Then Op := $11
    Else If CMatch('<') Then Op := $12
    Else If CMatch('>') Then Op := $13
    Else If CMatch('=') Then Op := $0E;
    If Op = 0 Then Break;
    CExpr3;
    CEmit(Op);
  End;
End;

Procedure CExpr1;
Begin
  If CMatch('#NOT#') Then
  Begin
    CFirst := False;
    CExpr1;
    CEmit($16);
  End
  Else CExpr2;
End;

Procedure CExpr0;
Var Op : LongInt;
Begin
  CExpr1;
  While CErr = 0 Do
  Begin
    Op := 0;
    If CMatch('#AND#') Then Op := $14
    Else If CMatch('#OR#') Then Op := $15
    Else If CPeek = '&' Then
    Begin
      Inc(CPos);
      Op := $18;
    End;
    If Op = 0 Then Break;
    CExpr1;
    CEmit(Op);
  End;
End;

{ compile S (formule a la Lotus) pour la cellule (OC, ORo) ; le code est
  dans CBuf[0..CLen-1] ; rend 0 ou la position de l'erreur }
Function CompileFormula(S : String; OC, ORo : LongInt) : LongInt;
Begin
  CSrc := S; CPos := 1; CErr := 0; CLen := 0;
  COrgC := OC; COrgR := ORo; CFirst := True;
  If Trim(S) = '' Then
  Begin
    CompileFormula := 1;
    Exit;
  End;
  CExpr0;
  If (CErr = 0) And (CPeek <> #0) Then CFail;
  If CErr = 0 Then CEmit($03);
  CompileFormula := CErr;
End;

{ ---- redaction (code -> texte) ---- }

Function DecompileCode(Var B : Array Of Byte; N, OC, ORo : LongInt; Var Ok : Boolean) : String;
Var P, Op, L, SP, K, Fi, Na, Pr, C1, R1, C2, R2, Nm : LongInt;
    AC1, AR1, AC2, AR2 : Boolean; D : Double; Bt : TByte8; S, A1, A2, OpS : String;

  Procedure Push(T : String; Prc : LongInt);
  Begin
    If SP < 63 Then
    Begin
      Inc(SP);
      DStk[SP] := T;
      DPrec[SP] := Prc;
    End
    Else Ok := False;
  End;

Begin
  Ok := True;
  DecompileCode := '';
  SP := -1;
  P := 0;
  While Ok And (P < N) Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then
    Begin
      Ok := False;
      Break;
    End;
    Op := B[P];
    Case Op Of
      $00 :
        Begin
          For K := 0 To 7 Do Bt[K] := B[P + 1 + K];
          Move(Bt, D, 8);
          If IsFinite(D) Then Push(NumShort(D), 9) Else Push('@ERR', 9);
        End;
      $01 :
        Begin
          DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC1, AR1);
          Nm := NameOfRng(C1, R1, C1, R1);
          { nom : $NOM si la reference est absolue ; adresse si mixte }
          If (Nm >= 0) And (AC1 = AR1) Then
          Begin
            If AC1 Then Push('$' + NmName[Nm], 9) Else Push(NmName[Nm], 9);
          End
          Else Push(RefText(C1, R1, AC1, AR1), 9);
        End;
      $02 :
        Begin
          DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC1, AR1);
          DecodeRef(RdW(B, P + 5), RdW(B, P + 7), OC, ORo, C2, R2, AC2, AR2);
          Nm := NameOfRng(C1, R1, C2, R2);
          If (Nm >= 0) And (AC1 = AR1) And (AC2 = AR2) And (AC1 = AC2) Then
          Begin
            If AC1 Then Push('$' + NmName[Nm], 9) Else Push(NmName[Nm], 9);
          End
          Else Push(RefText(C1, R1, AC1, AR1) + '..' + RefText(C2, R2, AC2, AR2), 9);
        End;
      $03 : Break;
      $04 :
        If SP < 0 Then Ok := False
        Else
        Begin
          DStk[SP] := '(' + DStk[SP] + ')';
          DPrec[SP] := 9;
        End;
      $05 : Push(IStr(RdSW(B, P + 1)), 9);
      $06 :
        Begin
          S := '';
          For K := P + 1 To P + L - 2 Do
            If Length(S) < 240 Then S := S + Chr(B[K]);
          Push('"' + S + '"', 9);
        End;
      $08, $17, $16 :
        If SP < 0 Then Ok := False
        Else
        Begin
          If Op = $16 Then
          Begin
            OpS := '#NOT#'; Pr := 2;
          End
          Else
          Begin
            If Op = $08 Then OpS := '-' Else OpS := '+';
            Pr := 6;
          End;
          If DPrec[SP] < Pr Then DStk[SP] := '(' + DStk[SP] + ')';
          DStk[SP] := OpS + DStk[SP];
          DPrec[SP] := Pr;
        End;
      $09..$15, $18 :
        If SP < 1 Then Ok := False
        Else
        Begin
          Case Op Of
            $09 : Begin OpS := '+'; Pr := 4; End;
            $0A : Begin OpS := '-'; Pr := 4; End;
            $0B : Begin OpS := '*'; Pr := 5; End;
            $0C : Begin OpS := '/'; Pr := 5; End;
            $0D : Begin OpS := '^'; Pr := 7; End;
            $0E : Begin OpS := '='; Pr := 3; End;
            $0F : Begin OpS := '<>'; Pr := 3; End;
            $10 : Begin OpS := '<='; Pr := 3; End;
            $11 : Begin OpS := '>='; Pr := 3; End;
            $12 : Begin OpS := '<'; Pr := 3; End;
            $13 : Begin OpS := '>'; Pr := 3; End;
            $14 : Begin OpS := '#AND#'; Pr := 1; End;
            $15 : Begin OpS := '#OR#'; Pr := 1; End;
          Else
            Begin OpS := '&'; Pr := 1; End;
          End;
          A1 := DStk[SP - 1]; A2 := DStk[SP];
          If DPrec[SP - 1] < Pr Then A1 := '(' + A1 + ')';
          If (DPrec[SP] <= Pr) And (DPrec[SP] < 9) Then A2 := '(' + A2 + ')';
          Dec(SP);
          If Length(A1) + Length(OpS) + Length(A2) > 250 Then Ok := False;
          DStk[SP] := A1 + OpS + A2;
          DPrec[SP] := Pr;
        End;
    Else
      Begin
        Fi := FnIndex(Op);
        If Fi < 0 Then Ok := False
        Else
        Begin
          If FnVariable(Op) Then Na := B[P + 1] Else Na := FnArgs[Fi];
          If (SP + 1 < Na) Or ((Na = 0) And FnVariable(Op)) Then Ok := False
          Else
          Begin
            S := '@' + FnName[Fi];
            If Na > 0 Then
            Begin
              S := S + '(';
              For K := SP - Na + 1 To SP Do
              Begin
                If Length(S) + Length(DStk[K]) > 250 Then Ok := False
                Else S := S + DStk[K];
                If K < SP Then S := S + ',';
              End;
              S := S + ')';
            End;
            SP := SP - Na;
            Push(S, 9);
          End;
        End;
      End;
    End;
    P := P + L;
  End;
  If Ok And (SP = 0) Then
  Begin
    S := DStk[0];
    { une formule qui commence par une lettre, $, " ou # est precedee de + }
    If (S <> '') And (IsLetter(S[1]) Or (S[1] = '$') Or (S[1] = '"') Or (S[1] = '#') Or (S[1] = '\')) Then S := '+' + S;
    DecompileCode := S;
  End
  Else Ok := False;
End;

Function FormulaText(P : PCell; C, R : LongInt) : String;
Var Ok : Boolean; S : String;
Begin
  FormulaText := '';
  If (P = Nil) Or (P^.Kind <> ckFormula) Or (P^.Code = Nil) Then Exit;
  S := DecompileCode(P^.Code^, P^.CodeLen, C, R, Ok);
  If Not Ok Then S := '@ERR';
  FormulaText := S;
End;

{ ---- recriture des adresses (Insere, Detruit, Deplace) ---- }

Const
  tfInsRows = 1; tfDelRows = 2; tfInsCols = 3; tfDelCols = 4; tfMove = 5; tfNorm = 6;

Var
  TfKind, TfA, TfN, TfDC, TfDR : LongInt;
  TfSrc, TfDst : TRng;
  TfWks : Boolean;            { tfNorm : regles des .WKS (lignes sur 11 bits) }

{ transforme une adresse ; faux si la cellule disparait }
Function TfPoint(Var C, R : LongInt) : Boolean; Register;
Begin
  TfPoint := True;
  Case TfKind Of
    tfInsRows : If R >= TfA Then R := R + TfN;
    tfDelRows :
      If (R >= TfA) And (R < TfA + TfN) Then TfPoint := False
      Else If R >= TfA + TfN Then R := R - TfN;
    tfInsCols : If C >= TfA Then C := C + TfN;
    tfDelCols :
      If (C >= TfA) And (C < TfA + TfN) Then TfPoint := False
      Else If C >= TfA + TfN Then C := C - TfN;
    tfMove :
      If InRng(TfSrc, C, R) Then
      Begin
        C := C + TfDC; R := R + TfDR;
      End
      Else If InRng(TfDst, C, R) Then TfPoint := False;
  End;
  If (C < 0) Or (C >= MaxC) Or (R < 0) Or (R >= MaxR) Then TfPoint := False;
End;

{ recrit le code B (cellule en (OC, ORo), qui va en (NC, NR)) ; resultat
  dans CBuf / CLen }
Procedure TfCode(Var B : Array Of Byte; N, OC, ORo, NC, NR : LongInt);
Var P, L, K, C1, R1, C2, R2, Off : LongInt; AC1, AR1, AC2, AR2, Ok : Boolean;

  Procedure DecodeFile(WC, WR : LongInt; Var C, R : LongInt; Var AC, AR : Boolean);
  Begin
    { fichier : colonne sur 8 bits, ligne sur 13 bits (.WK1) ou 11 (.WKS) }
    If (WC And $8000) <> 0 Then
    Begin
      AC := False;
      Off := WC And $FF;
      If Off >= 128 Then Off := Off - 256;
      C := (OC + Off) Mod MaxC;
      If C < 0 Then C := C + MaxC;
    End
    Else
    Begin
      AC := True; C := WC And $FF;
    End;
    If (WR And $8000) <> 0 Then
    Begin
      AR := False;
      If TfWks Then
      Begin
        Off := WR And $7FF;
        If Off >= $400 Then Off := Off - $800;
        R := (ORo + Off) Mod 2048;
        If R < 0 Then R := R + 2048;
      End
      Else
      Begin
        Off := WR And $1FFF;
        If Off >= $1000 Then Off := Off - $2000;
        R := (ORo + Off) Mod MaxR;
        If R < 0 Then R := R + MaxR;
      End;
    End
    Else
    Begin
      AR := True; R := WR And $3FFF;
      If R >= MaxR Then R := MaxR - 1;
    End;
  End;

Begin
  CLen := 0; CErr := 0;
  P := 0;
  While P < N Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then Break;
    If B[P] = $01 Then
    Begin
      If TfKind = tfNorm Then DecodeFile(RdW(B, P + 1), RdW(B, P + 3), C1, R1, AC1, AR1)
      Else DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC1, AR1);
      If TfPoint(C1, R1) Then
      Begin
        CEmit($01);
        CEmitW(EncodeCol(C1, NC, AC1));
        CEmitW(EncodeRow(R1, NR, AR1));
      End
      Else CEmit($20);
    End
    Else If B[P] = $02 Then
    Begin
      If TfKind = tfNorm Then
      Begin
        DecodeFile(RdW(B, P + 1), RdW(B, P + 3), C1, R1, AC1, AR1);
        DecodeFile(RdW(B, P + 5), RdW(B, P + 7), C2, R2, AC2, AR2);
      End
      Else
      Begin
        DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC1, AR1);
        DecodeRef(RdW(B, P + 5), RdW(B, P + 7), OC, ORo, C2, R2, AC2, AR2);
      End;
      Ok := TfPoint(C1, R1) And TfPoint(C2, R2);
      If Ok And (TfKind <> tfMove) And (TfKind <> tfNorm) Then Ok := (C1 <= C2) And (R1 <= R2);
      If Ok Then
      Begin
        CEmit($02);
        CEmitW(EncodeCol(C1, NC, AC1));
        CEmitW(EncodeRow(R1, NR, AR1));
        CEmitW(EncodeCol(C2, NC, AC2));
        CEmitW(EncodeRow(R2, NR, AR2));
      End
      Else CEmit($20);
    End
    Else
      For K := P To P + L - 1 Do CEmit(B[K]);
    If B[P] = $03 Then Break;
    P := P + L;
  End;
End;

{ le code est-il complet et valide (une seule valeur, termine par 03h) ? }
Function CodeValid(Var B : Array Of Byte; N : LongInt) : Boolean;
Var Ok : Boolean; S : String; P, L : LongInt;
Begin
  CodeValid := False;
  P := 0;
  While P < N Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then Exit;
    If B[P] = $03 Then Break;
    P := P + L;
  End;
  If P >= N Then Exit;
  S := DecompileCode(B, N, 0, 0, Ok);
  CodeValid := Ok;
End;

{ ==================================================================== }
{ Partie 5 - Evaluation des formules et recalcul                       }
{ ==================================================================== }
{ Le code est execute sur une pile de valeurs (ES, allouee au
  demarrage) : nombre, chaine, ERR, NA, plage, vide. Une reference a une
  cellule qui contient une formule pas encore calculee la calcule
  d'abord (ordre naturel), jusqu'a MaxDepth niveaux (au-dela, un autre
  passage termine le travail). Une cellule rencontree pendant son propre
  calcul est une reference circulaire (CIRC). }

Procedure CalcCell(C, R : LongInt); Register; Forward;
Procedure EvalCode(Var B : Array Of Byte; N, OC, ORo : LongInt); Forward;

Procedure EnsureCalc(P : PCell; C, R : LongInt); Register;
Begin
  If (P = Nil) Or (P^.Kind <> ckFormula) Or Not InRecalc Or (RecalcOrder <> 0) Then Exit;
  If P^.State = 0 Then
  Begin
    If CalcDepth < MaxDepth Then CalcCell(C, R)
    Else Deferred := True;
  End
  Else If P^.State = 1 Then
  Begin
    If Not CircFound Then
    Begin
      CircC := C; CircR := R;
    End;
    CircFound := True;
  End;
End;

Procedure SetErrV(Var V : TVal); Register;
Begin
  V.K := vErr; V.Lbl := False; V.IsRef := False; V.N := 0; V.S := '';
End;

Procedure SetNAV(Var V : TVal); Register;
Begin
  V.K := vNA; V.Lbl := False; V.IsRef := False; V.N := 0; V.S := '';
End;

Procedure SetNumV(Var V : TVal; D : Double);
Begin
  V.Lbl := False; V.IsRef := False; V.S := '';
  If IsFinite(D) Then
  Begin
    V.K := vNum; V.N := D;
  End
  Else
  Begin
    V.K := vErr; V.N := 0;
  End;
End;

Procedure SetStrV(Var V : TVal; S : String);
Begin
  V.K := vStr; V.Lbl := False; V.IsRef := False; V.N := 0;
  If Length(S) > 240 Then S := Copy(S, 1, 240);
  V.S := S;
End;

{ valeur d'une cellule }
Procedure CellValue(C, R : LongInt; Var V : TVal); Register;
Var P : PCell; S : String;
Begin
  P := GetCell(C, R);
  EnsureCalc(P, C, R);
  V.Lbl := False; V.IsRef := True; V.C1 := C; V.R1 := R; V.C2 := C; V.R2 := R;
  V.N := 0; V.S := '';
  If (P = Nil) Or (P^.Kind = ckBlank) Then V.K := vBlank
  Else If P^.Kind = ckLabel Then
  Begin
    V.K := vStr; V.Lbl := True;
    S := CellTxt(P);
    V.S := Copy(S, 2, 255);
  End
  Else If P^.Kind = ckNumber Then
  Begin
    V.K := vNum; V.N := P^.Num;
  End
  Else
    Case P^.RK Of
      vNum : Begin V.K := vNum; V.N := P^.Num; End;
      vStr : Begin V.K := vStr; V.Lbl := True; V.S := CellTxt(P); End;
      vNA : V.K := vNA;
    Else
      V.K := vErr;
    End;
End;

{ valeur -> nombre ; rend 0 (bon), vErr ou vNA }
Function ToNum(Var V : TVal; Var D : Double) : LongInt; Register;
Var W : TVal;
Begin
  ToNum := 0; D := 0;
  Case V.K Of
    vNum : D := V.N;
    vBlank : D := 0;
    vStr : If Not V.Lbl Then ToNum := vErr;
    vErr : ToNum := vErr;
    vNA : ToNum := vNA;
    vRange :
      If (V.C1 = V.C2) And (V.R1 = V.R2) Then
      Begin
        CellValue(V.C1, V.R1, W);
        If W.K = vNum Then D := W.N
        Else If W.K = vErr Then ToNum := vErr
        Else If W.K = vNA Then ToNum := vNA;
      End
      Else ToNum := vErr;
  End;
End;

Function ToStr(Var V : TVal; Var S : String) : LongInt; Register;
Var W : TVal;
Begin
  ToStr := 0; S := '';
  Case V.K Of
    vStr : S := V.S;
    vBlank : S := '';
    vNum : ToStr := vErr;
    vErr : ToStr := vErr;
    vNA : ToStr := vNA;
    vRange :
      If (V.C1 = V.C2) And (V.R1 = V.R2) Then
      Begin
        CellValue(V.C1, V.R1, W);
        If W.K = vStr Then S := W.S
        Else If W.K = vBlank Then S := ''
        Else If W.K = vNA Then ToStr := vNA
        Else ToStr := vErr;
      End
      Else ToStr := vErr;
  End;
End;

{ plage d'un argument (plage, ou reference a une cellule) }
Function RangeOf(Var V : TVal; Var C1, R1, C2, R2 : LongInt) : Boolean;
Begin
  RangeOf := True;
  If V.K = vRange Then
  Begin
    C1 := V.C1; R1 := V.R1; C2 := V.C2; R2 := V.R2;
  End
  Else If V.IsRef Then
  Begin
    C1 := V.C1; R1 := V.R1; C2 := V.C1; R2 := V.R1;
  End
  Else RangeOf := False;
End;

{ valeur finale d'une formule (une plage d'une cellule donne sa valeur) }
Procedure Finalize(Var V : TVal); Register;
Begin
  If V.K = vRange Then
  Begin
    If (V.C1 = V.C2) And (V.R1 = V.R2) Then CellValue(V.C1, V.R1, V)
    Else SetErrV(V);
  End;
  If V.K = vBlank Then SetNumV(V, 0);
End;

Function PushOk : Boolean;
Begin
  If ESP >= MaxEval - 2 Then PushOk := False
  Else
  Begin
    Inc(ESP);
    PushOk := True;
  End;
End;

{ ---- fonctions de chaines ---- }

Function UpperKeep(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    Case S[K] Of
      'a'..'z' : S[K] := Chr(Ord(S[K]) - 32);
      #130 : S[K] := #144; #138 : S[K] := #212; #136 : S[K] := #210; #137 : S[K] := #211;
      #133 : S[K] := #183; #131 : S[K] := #182; #132 : S[K] := #142; #135 : S[K] := #128;
      #147 : S[K] := #226; #148 : S[K] := #153; #150 : S[K] := #234; #151 : S[K] := #235;
      #129 : S[K] := #154; #139 : S[K] := #216; #140 : S[K] := #215;
    End;
  UpperKeep := S;
End;

Function LowerKeep(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    Case S[K] Of
      'A'..'Z' : S[K] := Chr(Ord(S[K]) + 32);
      #144 : S[K] := #130; #212 : S[K] := #138; #210 : S[K] := #136; #211 : S[K] := #137;
      #183 : S[K] := #133; #182 : S[K] := #131; #142 : S[K] := #132; #128 : S[K] := #135;
      #226 : S[K] := #147; #153 : S[K] := #148; #234 : S[K] := #150; #235 : S[K] := #151;
      #154 : S[K] := #129; #216 : S[K] := #139; #215 : S[K] := #140;
    End;
  LowerKeep := S;
End;

Function IsWordCh(C : Char) : Boolean; Register;
Begin
  IsWordCh := IsLetter(C) Or IsDigit(C) Or (Ord(C) >= 128);
End;

{ ---- dates et heures en texte (@DATEVALUE, @TIMEVALUE) ---- }

Function MonthOf(S : String) : LongInt;
Var K : LongInt;
Begin
  MonthOf := 0;
  S := UpStr(Copy(S, 1, 3));
  For K := 1 To 12 Do
    If (S = MonEn[K]) Or (S = MonFrA[K]) Or (S = UpStr(MonFr[K])) Then
    Begin
      MonthOf := K;
      Exit;
    End;
  If S = 'JUI' Then MonthOf := 7;
End;

Function ParseDateText(S : String; Var Ser : Double) : Boolean;
Var Parts : Array[0..2] Of String; NP, K, A, B, C, Y, M, D, Cy, E : LongInt;
    Sep : Char; Yw, Mw, Dw, Dow : Word;
Begin
  ParseDateText := False;
  S := Trim(S);
  If S = '' Then Exit;
  NP := 0; Parts[0] := ''; Parts[1] := ''; Parts[2] := '';
  Sep := ' ';
  For K := 1 To Length(S) Do
    If S[K] In ['-', '/', '.', ' '] Then
    Begin
      If NP < 2 Then Inc(NP) Else Exit;
      Sep := S[K];
    End
    Else Parts[NP] := Parts[NP] + S[K];
  GetDate(Yw, Mw, Dw, Dow);
  Cy := Yw;
  Y := Cy; M := 0; D := 1;
  If (NP >= 1) And (MonthOf(Parts[1]) > 0) And Not IsDigit(Parts[1][1]) Then
  Begin
    { JJ-MMM-AA ou JJ-MMM }
    Val(Parts[0], D, E);
    If E <> 0 Then Exit;
    M := MonthOf(Parts[1]);
    If NP = 2 Then
    Begin
      Val(Parts[2], Y, E);
      If E <> 0 Then Exit;
    End;
  End
  Else If (NP = 1) And (MonthOf(Parts[0]) > 0) And Not IsDigit(Parts[0][1]) Then
  Begin
    { MMM-AA }
    M := MonthOf(Parts[0]);
    Val(Parts[1], Y, E);
    If E <> 0 Then Exit;
  End
  Else If NP >= 1 Then
  Begin
    Val(Parts[0], A, E); If E <> 0 Then Exit;
    Val(Parts[1], B, E); If E <> 0 Then Exit;
    C := -1;
    If NP = 2 Then
    Begin
      Val(Parts[2], C, E); If E <> 0 Then Exit;
    End;
    If (Sep = '-') And (A > 31) Then
    Begin
      Y := A; M := B; D := C;
    End
    Else If DateIntl = 0 Then
    Begin
      M := A; D := B; If C >= 0 Then Y := C;
    End
    Else
    Begin
      D := A; M := B; If C >= 0 Then Y := C;
    End;
  End
  Else Exit;
  If Y < 100 Then Y := Y + 1900;
  K := DateSerial(Y, M, D);
  If K < 0 Then Exit;
  Ser := K;
  ParseDateText := True;
End;

Function ParseTimeText(S : String; Var T : Double) : Boolean;
Var H, M, Sc, K, E, N : LongInt; Parts : Array[0..2] Of String; Pm, Am : Boolean;
Begin
  ParseTimeText := False;
  S := UpStr(Trim(S));
  Pm := False; Am := False;
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = 'PM') Then
  Begin
    Pm := True; S := Trim(Copy(S, 1, Length(S) - 2));
  End
  Else If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = 'AM') Then
  Begin
    Am := True; S := Trim(Copy(S, 1, Length(S) - 2));
  End;
  N := 0; Parts[0] := ''; Parts[1] := ''; Parts[2] := '0';
  For K := 1 To Length(S) Do
    If S[K] In [':', '.', ',', 'H'] Then
    Begin
      If N < 2 Then
      Begin
        Inc(N);
        Parts[N] := '';
      End
      Else Exit;
    End
    Else Parts[N] := Parts[N] + S[K];
  If N < 1 Then Exit;
  If Parts[2] = '' Then Parts[2] := '0';
  Val(Parts[0], H, E); If E <> 0 Then Exit;
  Val(Parts[1], M, E); If E <> 0 Then Exit;
  Val(Parts[2], Sc, E); If E <> 0 Then Exit;
  If Pm And (H < 12) Then H := H + 12;
  If Am And (H = 12) Then H := 0;
  If (H < 0) Or (H > 23) Or (M < 0) Or (M > 59) Or (Sc < 0) Or (Sc > 59) Then Exit;
  T := (H * 3600 + M * 60 + Sc) / 86400.0;
  ParseTimeText := True;
End;

{ ---- criteres (bases de donnees : @D..., Outils Base) ---- }

Function FieldCol(Var IR : TRng; H : String) : LongInt;
Var C : LongInt; P : PCell;
Begin
  FieldCol := -1;
  H := UpStr(Trim(H));
  If H = '' Then Exit;
  For C := IR.C1 To IR.C2 Do
  Begin
    P := GetCell(C, IR.R1);
    If (P <> Nil) And (P^.Kind = ckLabel) Then
      If UpStr(Trim(Copy(CellTxt(P), 2, 255))) = H Then
      Begin
        FieldCol := C;
        Exit;
      End;
  End;
End;

Function MatchRecord(Var IR, CR : TRng; Row : LongInt) : Boolean;
Var R, C, Ic : LongInt; P, Q : PCell; RowOk, Neg : Boolean; V : TVal; Pat : String;
    D : Double;
Begin
  MatchRecord := True;
  If CR.R2 <= CR.R1 Then Exit;
  For R := CR.R1 + 1 To CR.R2 Do
  Begin
    RowOk := True;
    For C := CR.C1 To CR.C2 Do
    Begin
      P := GetCell(C, R);
      If (P = Nil) Or (P^.Kind = ckBlank) Then Continue;
      If P^.Kind = ckFormula Then
      Begin
        If PushOk Then
        Begin
          Dec(ESP);
          EvalCode(P^.Code^, P^.CodeLen, C, R + (Row - (IR.R1 + 1)));
          Finalize(ES^[ESP]);
          If ToNum(ES^[ESP], D) <> 0 Then D := 0;
          Dec(ESP);
          If D = 0 Then RowOk := False;
        End;
      End
      Else
      Begin
        Q := GetCell(C, CR.R1);
        If (Q = Nil) Or (Q^.Kind <> ckLabel) Then
        Begin
          RowOk := False;
          Break;
        End;
        Ic := FieldCol(IR, Copy(CellTxt(Q), 2, 255));
        If Ic < 0 Then
        Begin
          RowOk := False;
          Break;
        End;
        CellValue(Ic, Row, V);
        If P^.Kind = ckLabel Then
        Begin
          Pat := Copy(CellTxt(P), 2, 255);
          Neg := (Pat <> '') And (Pat[1] = '~');
          If Neg Then Delete(Pat, 1, 1);
          If V.K = vStr Then
          Begin
            If WildMatch(Pat, V.S) = Neg Then RowOk := False;
          End
          Else If Not Neg Then RowOk := False;
        End
        Else
        Begin
          If (V.K <> vNum) Or (V.N <> P^.Num) Then RowOk := False;
        End;
      End;
      If Not RowOk Then Break;
    End;
    If RowOk Then Exit;
  End;
  MatchRecord := False;
End;

{ ---- fonctions @ ---- }

Function FinPow(X, Y : Double; Var Ok : Boolean) : Double;
Var R, B : Double; N : LongInt; Neg : Boolean;
Begin
  Ok := True;
  FinPow := 0;
  If (Frac(Y) = 0) And (Abs(Y) <= 4096) Then
  Begin
    N := Trunc(Abs(Y));
    Neg := Y < 0;
    R := 1.0; B := X;
    While N > 0 Do
    Begin
      If Odd(N) Then R := R * B;
      B := B * B;
      N := N Shr 1;
      If Not IsFinite(R) Then Break;
    End;
    If Neg Then
    Begin
      If R = 0 Then
      Begin
        Ok := False;
        Exit;
      End;
      R := 1.0 / R;
    End;
    FinPow := R;
    Exit;
  End;
  If X = 0 Then
  Begin
    If Y > 0 Then FinPow := 0 Else Ok := False;
    Exit;
  End;
  If X < 0 Then
  Begin
    Ok := False;
    Exit;
  End;
  If Y * Ln(X) > 709.0 Then
  Begin
    Ok := False;
    Exit;
  End;
  FinPow := Exp(Y * Ln(X));
End;

Function ArcSinD(X : Double) : Double;
Begin
  If X = 1 Then ArcSinD := Pi / 2
  Else If X = -1 Then ArcSinD := -Pi / 2
  Else ArcSinD := ArcTan(X / Sqrt(1 - X * X));
End;

Function ArcTan2D(Y, X : Double) : Double;
Begin
  If X > 0 Then ArcTan2D := ArcTan(Y / X)
  Else If X < 0 Then
  Begin
    If Y >= 0 Then ArcTan2D := ArcTan(Y / X) + Pi Else ArcTan2D := ArcTan(Y / X) - Pi;
  End
  Else If Y > 0 Then ArcTan2D := Pi / 2
  Else ArcTan2D := -Pi / 2;
End;

Function RoundD(X : Double; N : LongInt) : Double;
Var P, R : Double; Neg : Boolean;
Begin
  If N > 15 Then N := 15;
  If N < -15 Then N := -15;
  Neg := X < 0;
  X := Abs(X);
  If N >= 0 Then
  Begin
    P := Pow10(N);
    R := Int(X * P + 0.5 + X * P * 1.0E-14) / P;
  End
  Else
  Begin
    P := Pow10(-N);
    R := Int(X / P + 0.5 + (X / P) * 1.0E-14) * P;
  End;
  If Neg Then R := -R;
  RoundD := R;
End;

Function FormatCode(F : Byte) : String;
Var T, D : LongInt;
Begin
  If F = FmtDefault Then F := GlobFmt;
  T := (F Shr 4) And 7; D := F And 15;
  Case T Of
    fmFixed : FormatCode := 'F' + IStr(D);
    fmSci : FormatCode := 'S' + IStr(D);
    fmCur : FormatCode := 'C' + IStr(D);
    fmPct : FormatCode := 'P' + IStr(D);
    fmComma : FormatCode := ',' + IStr(D);
  Else
    Case D Of
      fsPlusMinus : FormatCode := '+';
      fsGeneral : FormatCode := 'G';
      fsD1 : FormatCode := 'D1';
      fsD2 : FormatCode := 'D2';
      fsD3 : FormatCode := 'D3';
      fsD4 : FormatCode := 'D4';
      fsD5 : FormatCode := 'D5';
      fsD6 : FormatCode := 'D6';
      fsD7 : FormatCode := 'D7';
      fsD8 : FormatCode := 'D8';
      fsD9 : FormatCode := 'D9';
      fsText : FormatCode := 'T';
      fsHidden : FormatCode := 'H';
    Else
      FormatCode := 'G';
    End;
  End;
End;

Procedure CellInfo(Attr : String; C, R : LongInt; Var V : TVal);
Var P : PCell; S : String;
Begin
  Attr := UpStr(Trim(Attr));
  P := GetCell(C, R);
  If Attr = 'ADDRESS' Then SetStrV(V, '$' + ColName(C) + '$' + IStr(R + 1))
  Else If Attr = 'ROW' Then SetNumV(V, R + 1)
  Else If Attr = 'COL' Then SetNumV(V, C + 1)
  Else If Attr = 'CONTENTS' Then
  Begin
    CellValue(C, R, V);
    V.IsRef := False;
    If V.K = vBlank Then SetNumV(V, 0);
  End
  Else If Attr = 'TYPE' Then
  Begin
    If (P = Nil) Or (P^.Kind = ckBlank) Then SetStrV(V, 'b')
    Else If P^.Kind = ckLabel Then SetStrV(V, 'l')
    Else SetStrV(V, 'v');
  End
  Else If Attr = 'PREFIX' Then
  Begin
    If (P <> Nil) And (P^.Kind = ckLabel) Then
    Begin
      S := CellTxt(P);
      SetStrV(V, Copy(S, 1, 1));
    End
    Else SetStrV(V, '');
  End
  Else If Attr = 'PROTECT' Then
  Begin
    If (P = Nil) Or ((P^.Fmt And $80) <> 0) Then SetNumV(V, 1) Else SetNumV(V, 0);
  End
  Else If Attr = 'WIDTH' Then SetNumV(V, ColWidth(C))
  Else If Attr = 'FORMAT' Then
  Begin
    If P = Nil Then SetStrV(V, FormatCode(FmtDefault)) Else SetStrV(V, FormatCode(P^.Fmt));
  End
  Else If Attr = 'FILENAME' Then SetStrV(V, FileName)
  Else SetErrV(V);
End;

{ statistiques d'arguments (SUM, AVG, COUNT, MIN, MAX, STD, VAR) }
{ demande 335 : les anciennes procedures imbriquees Add et Bad de Stats
  (un appel imbrique interdit les variables en registres) sont devenues
  StatsBad et une seule addition dans la boucle ; memes calculs, dans le
  meme ordre }
Procedure StatsBad(K : LongInt; Var St : LongInt); Register;
Begin
  If K = vErr Then St := vErr
  Else If St = 0 Then St := vNA;
End;

Procedure Stats(Base, Na : LongInt; Var Cnt : LongInt; Var Sum, SumSq, Mn, Mx : Double; Var St : LongInt);
Var I, R, C, R1x, R2x, C1x, C2x, Kx : LongInt; P : PCell; X : Double; Has : Boolean; Row : PRowArr;
Begin
  Cnt := 0; Sum := 0; SumSq := 0; Mn := 0; Mx := 0; St := 0;
  For I := 0 To Na - 1 Do
  Begin
    Kx := ES^[Base + I].K;
    Has := False; X := 0;
    If Kx = vRange Then
    Begin
      R1x := ES^[Base + I].R1; R2x := ES^[Base + I].R2;
      C1x := ES^[Base + I].C1; C2x := ES^[Base + I].C2;
      For R := R1x To R2x Do
      Begin
        Row := Rows[R];
        If Row <> Nil Then
          For C := C1x To C2x Do
          Begin
            P := Row^[C];
            If (P = Nil) Or (P^.Kind = ckBlank) Then Continue;
            EnsureCalc(P, C, R);
            Has := True; X := 0;
            If P^.Kind = ckNumber Then X := P^.Num
            Else If P^.Kind = ckFormula Then
              Case P^.RK Of
                vNum : X := P^.Num;
                vErr : Begin StatsBad(vErr, St); Has := False; Inc(Cnt); End;
                vNA : Begin StatsBad(vNA, St); Has := False; Inc(Cnt); End;
              End;
            If Has Then
            Begin
              Inc(Cnt);
              Sum := Sum + X;
              SumSq := SumSq + X * X;
              If (Cnt = 1) Or (X < Mn) Then Mn := X;
              If (Cnt = 1) Or (X > Mx) Then Mx := X;
            End;
          End;
      End;
      Has := False;
    End
    Else
      Case Kx Of
        vNum : Begin X := ES^[Base + I].N; Has := True; End;
        vBlank : Has := True;
        vStr : If ES^[Base + I].Lbl Then Has := True Else StatsBad(vErr, St);
        vErr : StatsBad(vErr, St);
        vNA : StatsBad(vNA, St);
      End;
    If Has Then
    Begin
      Inc(Cnt);
      Sum := Sum + X;
      SumSq := SumSq + X * X;
      If (Cnt = 1) Or (X < Mn) Then Mn := X;
      If (Cnt = 1) Or (X > Mx) Then Mx := X;
    End;
  End;
End;

{ fonctions des bases de donnees : DSUM DAVG DCOUNT DMIN DMAX DVAR DSTD }
Procedure DbFunc(Op, Base : LongInt); Register;
Var IR, CR : TRng; Off, R, Fc, Cnt, St : LongInt; Sum, SumSq, Mn, Mx, D : Double; V : TVal;
Begin
  If Not RangeOf(ES^[Base], IR.C1, IR.R1, IR.C2, IR.R2) Or
     Not RangeOf(ES^[Base + 2], CR.C1, CR.R1, CR.C2, CR.R2) Or
     (ToNum(ES^[Base + 1], D) <> 0) Then
  Begin
    SetErrV(ES^[Base]);
    Exit;
  End;
  Off := Trunc(D);
  Fc := IR.C1 + Off;
  If (Off < 0) Or (Fc > IR.C2) Then
  Begin
    SetErrV(ES^[Base]);
    Exit;
  End;
  Cnt := 0; Sum := 0; SumSq := 0; Mn := 0; Mx := 0; St := 0;
  For R := IR.R1 + 1 To IR.R2 Do
    If MatchRecord(IR, CR, R) Then
    Begin
      CellValue(Fc, R, V);
      If V.K = vBlank Then Continue;
      If V.K = vErr Then St := vErr
      Else If (V.K = vNA) And (St = 0) Then St := vNA;
      If V.K = vNum Then D := V.N Else D := 0;
      Inc(Cnt);
      Sum := Sum + D; SumSq := SumSq + D * D;
      If (Cnt = 1) Or (D < Mn) Then Mn := D;
      If (Cnt = 1) Or (D > Mx) Then Mx := D;
    End;
  If (St <> 0) And (Op <> $5D) Then
  Begin
    If St = vErr Then SetErrV(ES^[Base]) Else SetNAV(ES^[Base]);
    Exit;
  End;
  Case Op Of
    $5B : SetNumV(ES^[Base], Sum);
    $5C : If Cnt = 0 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], Sum / Cnt);
    $5D : SetNumV(ES^[Base], Cnt);
    $5E : SetNumV(ES^[Base], Mn);
    $5F : SetNumV(ES^[Base], Mx);
    $60, $61 :
      If Cnt = 0 Then SetErrV(ES^[Base])
      Else
      Begin
        D := SumSq / Cnt - (Sum / Cnt) * (Sum / Cnt);
        If D < 0 Then D := 0;
        If Op = $61 Then D := Sqrt(D);
        SetNumV(ES^[Base], D);
      End;
  End;
End;

Procedure Lookup(Op, Base : LongInt); Register;
Var C1, R1, C2, R2, Off, R, C, Hit : LongInt; X, D : Double; S : String; IsS : Boolean; V : TVal;
Begin
  If Not RangeOf(ES^[Base + 1], C1, R1, C2, R2) Or (ToNum(ES^[Base + 2], D) <> 0) Then
  Begin
    SetErrV(ES^[Base]);
    Exit;
  End;
  Off := Trunc(D);
  IsS := (ES^[Base].K = vStr);
  If IsS Then S := UpStr(ES^[Base].S)
  Else If ToNum(ES^[Base], X) <> 0 Then
  Begin
    SetErrV(ES^[Base]);
    Exit;
  End;
  Hit := -1;
  If Op = $55 Then
  Begin
    If (Off < 0) Or (C1 + Off > C2) Then
    Begin
      SetErrV(ES^[Base]);
      Exit;
    End;
    For R := R1 To R2 Do
    Begin
      CellValue(C1, R, V);
      If IsS Then
      Begin
        If (V.K = vStr) And (UpStr(V.S) = S) Then
        Begin
          Hit := R;
          Break;
        End;
      End
      Else If V.K = vNum Then
      Begin
        If V.N <= X Then Hit := R Else Break;
      End;
    End;
    If Hit < 0 Then SetErrV(ES^[Base]) Else CellValue(C1 + Off, Hit, ES^[Base]);
  End
  Else
  Begin
    If (Off < 0) Or (R1 + Off > R2) Then
    Begin
      SetErrV(ES^[Base]);
      Exit;
    End;
    For C := C1 To C2 Do
    Begin
      CellValue(C, R1, V);
      If IsS Then
      Begin
        If (V.K = vStr) And (UpStr(V.S) = S) Then
        Begin
          Hit := C;
          Break;
        End;
      End
      Else If V.K = vNum Then
      Begin
        If V.N <= X Then Hit := C Else Break;
      End;
    End;
    If Hit < 0 Then SetErrV(ES^[Base]) Else CellValue(Hit, R1 + Off, ES^[Base]);
  End;
  ES^[Base].IsRef := False;
  If ES^[Base].K = vBlank Then SetNumV(ES^[Base], 0);
End;

Function NumOf(Base, I : LongInt; Var D : Double; Var St : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := ToNum(ES^[Base + I], D);
  If K <> 0 Then
  Begin
    If (K = vErr) Or (St = 0) Then St := K;
  End;
  NumOf := K = 0;
End;

Function StrOf(Base, I : LongInt; Var S : String; Var St : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := ToStr(ES^[Base + I], S);
  If K <> 0 Then
  Begin
    If (K = vErr) Or (St = 0) Then St := K;
  End;
  StrOf := K = 0;
End;

Procedure DoFunc(Op, Na : LongInt); Register;
Var Base, St, Cnt, K, N1, N2, Y, M, D, C1, R1, C2, R2, I, R : LongInt;
    A, B, C, X, T, Sum, SumSq, Mn, Mx, Dv : Double; S1, S2 : String; Ok : Boolean; V : TVal;
Begin
  If Na = 0 Then
  Begin
    If Not PushOk Then Exit;
    Base := ESP;
  End
  Else Base := ESP - Na + 1;
  St := 0;
  Case Op Of
    $1F : SetNAV(ES^[Base]);
    $20 : SetErrV(ES^[Base]);
    $26 : SetNumV(ES^[Base], Pi);
    $33 : SetNumV(ES^[Base], 0);
    $34 : SetNumV(ES^[Base], 1);
    $35 :
      Begin
        RandSeed2 := RandSeed2 * 1103515245 + 12345;
        SetNumV(ES^[Base], ((RandSeed2 Shr 8) And $FFFFFF) / 16777216.0);
      End;
    $37 : SetNumV(ES^[Base], NowSerial);
    $21..$25, $27..$29, $2B..$2E :
      If NumOf(Base, 0, X, St) Then
      Begin
        Ok := True;
        Case Op Of
          $21 : A := Abs(X);
          $22 : A := Int(X);
          $23 : If X < 0 Then Ok := False Else A := Sqrt(X);
          $24 : If X <= 0 Then Ok := False Else A := Log10D(X);
          $25 : If X <= 0 Then Ok := False Else A := Ln(X);
          $27 : A := Sin(X);
          $28 : A := Cos(X);
          $29 : If Cos(X) = 0 Then Ok := False Else A := Sin(X) / Cos(X);
          $2B : A := ArcTan(X);
          $2C : If Abs(X) > 1 Then Ok := False Else A := ArcSinD(X);
          $2D : If Abs(X) > 1 Then Ok := False Else A := Pi / 2 - ArcSinD(X);
          $2E : If X > 709 Then Ok := False Else A := Exp(X);
        End;
        If Ok Then SetNumV(ES^[Base], A) Else SetErrV(ES^[Base]);
      End;
    $2A :
      If NumOf(Base, 0, X, St) And NumOf(Base, 1, A, St) Then
      Begin
        If (X = 0) And (A = 0) Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], ArcTan2D(A, X));
      End;
    $2F :
      If NumOf(Base, 0, X, St) And NumOf(Base, 1, A, St) Then
      Begin
        If A = 0 Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], X - A * Int(X / A));
      End;
    $3F :
      If NumOf(Base, 0, X, St) And NumOf(Base, 1, A, St) Then
        SetNumV(ES^[Base], RoundD(X, Trunc(A)));
    $30 :
      If NumOf(Base, 0, X, St) Then
      Begin
        K := Trunc(X);
        If (K < 0) Or (K >= Na - 1) Then SetErrV(ES^[Base])
        Else
        Begin
          V := ES^[Base + 1 + K];
          Finalize(V);
          ES^[Base] := V;
          ES^[Base].IsRef := False;
        End;
        St := 0;
      End;
    $3B :
      Begin
        If NumOf(Base, 0, X, St) Then
        Begin
          If X <> 0 Then V := ES^[Base + 1] Else V := ES^[Base + 2];
          Finalize(V);
          ES^[Base] := V;
          ES^[Base].IsRef := False;
        End;
      End;
    $31 :
      Begin
        V := ES^[Base]; Finalize(V);
        If V.K = vNA Then SetNumV(ES^[Base], 1) Else SetNumV(ES^[Base], 0);
      End;
    $32 :
      Begin
        V := ES^[Base]; Finalize(V);
        If V.K = vErr Then SetNumV(ES^[Base], 1) Else SetNumV(ES^[Base], 0);
      End;
    $44 :
      Begin
        V := ES^[Base]; Finalize(V);
        If (V.K = vNum) Or (V.K = vBlank) Or (V.K = vErr) Or (V.K = vNA) Then SetNumV(ES^[Base], 1)
        Else SetNumV(ES^[Base], 0);
      End;
    $45 :
      Begin
        V := ES^[Base]; Finalize(V);
        If V.K = vStr Then SetNumV(ES^[Base], 1) Else SetNumV(ES^[Base], 0);
      End;
    $36 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        Y := Trunc(A); M := Trunc(B); D := Trunc(C);
        If (Y < 0) Or (Y > 199) Then K := -1 Else K := DateSerial(1900 + Y, M, D);
        If K < 0 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], K);
      End;
    $3C, $3D, $3E :
      If NumOf(Base, 0, X, St) Then
      Begin
        If (X < 1) Or (X >= 73051) Then SetErrV(ES^[Base])
        Else
        Begin
          SerialToDate(Trunc(X), Y, M, D);
          Case Op Of
            $3C : SetNumV(ES^[Base], D);
            $3D : SetNumV(ES^[Base], M);
          Else
            SetNumV(ES^[Base], Y - 1900);
          End;
        End;
      End;
    $40 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        If (A < 0) Or (A >= 24) Or (B < 0) Or (B >= 60) Or (C < 0) Or (C >= 60) Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], (Trunc(A) * 3600.0 + Trunc(B) * 60.0 + Trunc(C)) / 86400.0);
      End;
    $41, $42, $43 :
      If NumOf(Base, 0, X, St) Then
      Begin
        If X < 0 Then SetErrV(ES^[Base])
        Else
        Begin
          K := Trunc(Frac(X) * 86400.0 + 0.5);
          If K >= 86400 Then K := 86399;
          Case Op Of
            $41 : SetNumV(ES^[Base], K Div 3600);
            $42 : SetNumV(ES^[Base], (K Div 60) Mod 60);
          Else
            SetNumV(ES^[Base], K Mod 60);
          End;
        End;
      End;
    $4D :
      If StrOf(Base, 0, S1, St) Then
      Begin
        If ParseDateText(S1, X) Then SetNumV(ES^[Base], X) Else SetErrV(ES^[Base]);
      End;
    $4E :
      If StrOf(Base, 0, S1, St) Then
      Begin
        If ParseTimeText(S1, X) Then SetNumV(ES^[Base], X) Else SetErrV(ES^[Base]);
      End;
    $38, $39, $3A :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        { A principal/paiement, B taux, C nombre de periodes }
        If (B <= -1) Or (B = 0) Then SetErrV(ES^[Base])
        Else
        Begin
          T := FinPow(1 + B, C, Ok);
          If Not Ok Or (T = 0) Then SetErrV(ES^[Base])
          Else
            Case Op Of
              $38 : If T = 1 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], A * B / (1 - 1 / T));
              $39 : SetNumV(ES^[Base], A * (1 - 1 / T) / B);
            Else
              SetNumV(ES^[Base], A * (T - 1) / B);
            End;
        End;
      End;
    $74 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        { @RATE(fv, pv, n) }
        If (B = 0) Or (C <= 0) Or (A / B <= 0) Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], Exp(Ln(A / B) / C) - 1);
      End;
    $75 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        { @TERM(pmt, taux, fv) }
        If (A = 0) Or (B <= -1) Or (B = 0) Or (1 + C * B / A <= 0) Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], Ln(1 + C * B / A) / Ln(1 + B));
      End;
    $76 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        { @CTERM(taux, fv, pv) }
        If (A <= -1) Or (A = 0) Or (C = 0) Or (B / C <= 0) Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], Ln(B / C) / Ln(1 + A));
      End;
    $77 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) Then
      Begin
        If C = 0 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], (A - B) / C);
      End;
    $78 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) And NumOf(Base, 3, X, St) Then
      Begin
        If (C <= 0) Or (X < 1) Or (X > C) Then SetErrV(ES^[Base])
        Else SetNumV(ES^[Base], (A - B) * (C - X + 1) / (C * (C + 1) / 2));
      End;
    $79 :
      If NumOf(Base, 0, A, St) And NumOf(Base, 1, B, St) And NumOf(Base, 2, C, St) And NumOf(Base, 3, X, St) Then
      Begin
        If (C <= 0) Or (X < 1) Or (X > C) Or (A < 0) Or (B < 0) Then SetErrV(ES^[Base])
        Else
        Begin
          T := A; Dv := 0;
          For K := 1 To Trunc(X) Do
          Begin
            Dv := T * 2 / C;
            If T - Dv < B Then Dv := T - B;
            If Dv < 0 Then Dv := 0;
            T := T - Dv;
          End;
          SetNumV(ES^[Base], Dv);
        End;
      End;
    $56 :
      If NumOf(Base, 0, A, St) Then
      Begin
        If Not RangeOf(ES^[Base + 1], C1, R1, C2, R2) Or (A <= -1) Then SetErrV(ES^[Base])
        Else
        Begin
          Sum := 0; T := 1; St := 0;
          For R := R1 To R2 Do
            For K := C1 To C2 Do
            Begin
              CellValue(K, R, V);
              T := T * (1 + A);
              If V.K = vNum Then Sum := Sum + V.N / T
              Else If V.K = vErr Then St := vErr;
            End;
          If St <> 0 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], Sum);
        End;
      End;
    $59 :
      If NumOf(Base, 0, A, St) Then
      Begin
        If Not RangeOf(ES^[Base + 1], C1, R1, C2, R2) Then SetErrV(ES^[Base])
        Else
        Begin
          X := A; Ok := False;
          For I := 1 To 50 Do
          Begin
            Sum := 0; Dv := 0; N1 := 0;
            If X <= -1 Then Break;
            For R := R1 To R2 Do
              For K := C1 To C2 Do
              Begin
                CellValue(K, R, V);
                If V.K = vNum Then
                Begin
                  T := FinPow(1 + X, N1, Ok);
                  Sum := Sum + V.N / T;
                  Dv := Dv - N1 * V.N / (T * (1 + X));
                End;
                Inc(N1);
              End;
            If Dv = 0 Then
            Begin
              Ok := False;
              Break;
            End;
            T := X - Sum / Dv;
            If Abs(T - X) < 1.0E-10 Then
            Begin
              X := T; Ok := True;
              Break;
            End;
            X := T;
            Ok := False;
          End;
          If Ok Then SetNumV(ES^[Base], X) Else SetErrV(ES^[Base]);
        End;
      End;
    $50..$54, $57, $58 :
      Begin
        Stats(Base, Na, Cnt, Sum, SumSq, Mn, Mx, St);
        If Op = $52 Then
        Begin
          St := 0;
          SetNumV(ES^[Base], Cnt);
        End
        Else If St = 0 Then
          Case Op Of
            $50 : SetNumV(ES^[Base], Sum);
            $51 : If Cnt = 0 Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], Sum / Cnt);
            $53 : SetNumV(ES^[Base], Mn);
            $54 : SetNumV(ES^[Base], Mx);
          Else
            If Cnt = 0 Then SetErrV(ES^[Base])
            Else
            Begin
              Dv := SumSq / Cnt - (Sum / Cnt) * (Sum / Cnt);
              If Dv < 0 Then Dv := 0;
              If Op = $58 Then Dv := Sqrt(Dv);
              SetNumV(ES^[Base], Dv);
            End;
          End;
      End;
    $55, $5A : Lookup(Op, Base);
    $5B..$61 : DbFunc(Op, Base);
    $62 :
      If RangeOf(ES^[Base], C1, R1, C2, R2) And NumOf(Base, 1, A, St) And NumOf(Base, 2, B, St) Then
      Begin
        If (A < 0) Or (B < 0) Or (C1 + Trunc(A) > C2) Or (R1 + Trunc(B) > R2) Then SetErrV(ES^[Base])
        Else
        Begin
          CellValue(C1 + Trunc(A), R1 + Trunc(B), ES^[Base]);
          ES^[Base].IsRef := False;
          If ES^[Base].K = vBlank Then SetNumV(ES^[Base], 0);
        End;
      End
      Else If St = 0 Then SetErrV(ES^[Base]);
    $63, $64 :
      If RangeOf(ES^[Base], C1, R1, C2, R2) Then
      Begin
        If Op = $63 Then SetNumV(ES^[Base], C2 - C1 + 1) Else SetNumV(ES^[Base], R2 - R1 + 1);
      End
      Else SetErrV(ES^[Base]);
    $6C :
      If StrOf(Base, 0, S1, St) Then
      Begin
        If RangeOf(ES^[Base + 1], C1, R1, C2, R2) Then CellInfo(S1, C1, R1, ES^[Base])
        Else SetErrV(ES^[Base]);
      End;
    $4F :
      If StrOf(Base, 0, S1, St) Then CellInfo(S1, CurC, CurR, ES^[Base]);
    $6F :
      Begin
        If RangeOf(ES^[Base], C1, R1, C2, R2) Then CellValue(C1, R1, V) Else V := ES^[Base];
        If V.K = vStr Then SetStrV(ES^[Base], V.S) Else SetStrV(ES^[Base], '');
      End;
    $70 :
      Begin
        If RangeOf(ES^[Base], C1, R1, C2, R2) Then CellValue(C1, R1, V) Else V := ES^[Base];
        If V.K = vNum Then SetNumV(ES^[Base], V.N)
        Else If V.K = vErr Then SetErrV(ES^[Base])
        Else If V.K = vNA Then SetNAV(ES^[Base])
        Else SetNumV(ES^[Base], 0);
      End;
    $73 :
      If StrOf(Base, 0, S1, St) Then
      Begin
        N1 := 1;
        S1 := Trim(S1);
        If ParseAddr(S1, N1, C1, R1, Ok, Ok) And (N1 > Length(S1)) Then
        Begin
          CellValue(C1, R1, ES^[Base]);
          ES^[Base].IsRef := False;
          If ES^[Base].K = vBlank Then SetNumV(ES^[Base], 0);
        End
        Else
        Begin
          K := FindName(S1);
          If K < 0 Then SetErrV(ES^[Base])
          Else
          Begin
            CellValue(NmR[K].C1, NmR[K].R1, ES^[Base]);
            ES^[Base].IsRef := False;
            If ES^[Base].K = vBlank Then SetNumV(ES^[Base], 0);
          End;
        End;
      End;
    $46 :
      If StrOf(Base, 0, S1, St) Then SetNumV(ES^[Base], Length(S1));
    $47 :
      If StrOf(Base, 0, S1, St) Then
      Begin
        S1 := Trim(S1);
        Ok := False;
        If (S1 <> '') And (S1[Length(S1)] = '%') Then
        Begin
          Ok := ParseNum(Copy(S1, 1, Length(S1) - 1), X);
          X := X / 100;
        End
        Else If S1 = '' Then
        Begin
          X := 0; Ok := True;
        End
        Else Ok := ParseNum(S1, X);
        If Ok Then SetNumV(ES^[Base], X) Else SetErrV(ES^[Base]);
      End;
    $48 :
      If NumOf(Base, 0, X, St) And NumOf(Base, 1, A, St) Then
      Begin
        If (A < 0) Or (A > 15) Then SetErrV(ES^[Base])
        Else SetStrV(ES^[Base], FixStr(X, Trunc(A)));
      End;
    $49 :
      If StrOf(Base, 0, S1, St) And NumOf(Base, 1, A, St) And NumOf(Base, 2, B, St) Then
      Begin
        If (A < 0) Or (B < 0) Then SetErrV(ES^[Base])
        Else If A > 254 Then SetStrV(ES^[Base], '')
        Else SetStrV(ES^[Base], Copy(S1, Trunc(A) + 1, MinI(Trunc(B), 255)));
      End;
    $4A :
      If NumOf(Base, 0, X, St) Then
      Begin
        K := Trunc(X);
        If (K < 1) Or (K > 255) Then SetErrV(ES^[Base])
        Else SetStrV(ES^[Base], Chr(LatCp[K]));
      End;
    $4B :
      If StrOf(Base, 0, S1, St) Then
      Begin
        If S1 = '' Then SetErrV(ES^[Base])
        Else
        Begin
          K := Ord(S1[1]);
          If (K >= 128) And (CpLat[K] <> 0) Then K := CpLat[K];
          SetNumV(ES^[Base], K);
        End;
      End;
    $4C :
      If StrOf(Base, 0, S1, St) And StrOf(Base, 1, S2, St) And NumOf(Base, 2, A, St) Then
      Begin
        K := Trunc(A);
        If (K < 0) Or (K >= Length(S2)) Then SetErrV(ES^[Base])
        Else
        Begin
          I := Pos(S1, Copy(S2, K + 1, 255));
          If (I = 0) Or (S1 = '') Then SetErrV(ES^[Base]) Else SetNumV(ES^[Base], K + I - 1);
        End;
      End;
    $6A :
      If StrOf(Base, 0, S1, St) And NumOf(Base, 1, A, St) And NumOf(Base, 2, B, St) And StrOf(Base, 3, S2, St) Then
      Begin
        If (A < 0) Or (B < 0) Then SetErrV(ES^[Base])
        Else
        Begin
          N1 := MinI(Trunc(A), 255); N2 := MinI(Trunc(B), 255);
          SetStrV(ES^[Base], Copy(S1, 1, N1) + S2 + Copy(S1, N1 + N2 + 1, 255));
        End;
      End;
    $65 :
      If StrOf(Base, 0, S1, St) And NumOf(Base, 1, A, St) Then
      Begin
        If A < 0 Then SetErrV(ES^[Base])
        Else
        Begin
          S2 := '';
          If S1 <> '' Then
            For K := 1 To MinI(Trunc(A), 240) Do
              If Length(S2) + Length(S1) <= 240 Then S2 := S2 + S1;
          SetStrV(ES^[Base], S2);
        End;
      End;
    $66 : If StrOf(Base, 0, S1, St) Then SetStrV(ES^[Base], UpperKeep(S1));
    $67 : If StrOf(Base, 0, S1, St) Then SetStrV(ES^[Base], LowerKeep(S1));
    $6B :
      If StrOf(Base, 0, S1, St) Then
      Begin
        S1 := LowerKeep(S1);
        For K := 1 To Length(S1) Do
          If (K = 1) Or Not IsWordCh(S1[K - 1]) Then S1[K] := UpperKeep(S1[K])[1];
        SetStrV(ES^[Base], S1);
      End;
    $68, $69 :
      If StrOf(Base, 0, S1, St) And NumOf(Base, 1, A, St) Then
      Begin
        If A < 0 Then SetErrV(ES^[Base])
        Else
        Begin
          K := MinI(Trunc(A), 255);
          If Op = $68 Then SetStrV(ES^[Base], Copy(S1, 1, K))
          Else If K >= Length(S1) Then SetStrV(ES^[Base], S1)
          Else SetStrV(ES^[Base], Copy(S1, Length(S1) - K + 1, K));
        End;
      End;
    $6D :
      If StrOf(Base, 0, S1, St) Then
      Begin
        S1 := Trim(S1);
        K := Pos('  ', S1);
        While K > 0 Do
        Begin
          Delete(S1, K, 1);
          K := Pos('  ', S1);
        End;
        SetStrV(ES^[Base], S1);
      End;
    $6E :
      If StrOf(Base, 0, S1, St) Then
      Begin
        S2 := '';
        For K := 1 To Length(S1) Do
          If Ord(S1[K]) >= 32 Then S2 := S2 + S1[K];
        SetStrV(ES^[Base], S2);
      End;
    $71 :
      If StrOf(Base, 0, S1, St) And StrOf(Base, 1, S2, St) Then
      Begin
        If S1 = S2 Then SetNumV(ES^[Base], 1) Else SetNumV(ES^[Base], 0);
      End;
  Else
    SetErrV(ES^[Base]);
  End;
  If St = vErr Then SetErrV(ES^[Base])
  Else If St = vNA Then SetNAV(ES^[Base]);
  ESP := Base;
End;

{ ---- operateurs ---- }

Procedure BinOp(Op : LongInt); Register;
Var A, B : Double; KA, KB, Cmp, K : LongInt; SA, SB : String; Ok, StrCmp : Boolean;
Begin
  If ESP < 1 Then Exit;
  Finalize(ES^[ESP - 1]);
  Finalize(ES^[ESP]);
  If (ES^[ESP - 1].K = vErr) Or (ES^[ESP].K = vErr) Then
  Begin
    Dec(ESP);
    SetErrV(ES^[ESP]);
    Exit;
  End;
  If (ES^[ESP - 1].K = vNA) Or (ES^[ESP].K = vNA) Then
  Begin
    Dec(ESP);
    SetNAV(ES^[ESP]);
    Exit;
  End;
  If Op = $18 Then
  Begin
    KA := ToStr(ES^[ESP - 1], SA);
    KB := ToStr(ES^[ESP], SB);
    Dec(ESP);
    If (KA <> 0) Or (KB <> 0) Or (Length(SA) + Length(SB) > 240) Then SetErrV(ES^[ESP])
    Else SetStrV(ES^[ESP], SA + SB);
    Exit;
  End;
  If (Op >= $0E) And (Op <= $13) Then
  Begin
    { comparaisons : chaines (sans tenir compte de la casse) ou nombres }
    StrCmp := ((ES^[ESP - 1].K = vStr) And Not ES^[ESP - 1].Lbl) Or ((ES^[ESP].K = vStr) And Not ES^[ESP].Lbl) Or
              ((ES^[ESP - 1].K = vStr) And (ES^[ESP].K = vStr));
    If StrCmp Then
    Begin
      KA := ToStr(ES^[ESP - 1], SA);
      KB := ToStr(ES^[ESP], SB);
      Dec(ESP);
      If (KA <> 0) Or (KB <> 0) Then
      Begin
        SetErrV(ES^[ESP]);
        Exit;
      End;
      SA := UpStr(SA); SB := UpStr(SB);
      If SA < SB Then Cmp := -1 Else If SA > SB Then Cmp := 1 Else Cmp := 0;
    End
    Else
    Begin
      KA := ToNum(ES^[ESP - 1], A);
      KB := ToNum(ES^[ESP], B);
      Dec(ESP);
      If (KA <> 0) Or (KB <> 0) Then
      Begin
        SetErrV(ES^[ESP]);
        Exit;
      End;
      If A < B Then Cmp := -1 Else If A > B Then Cmp := 1 Else Cmp := 0;
    End;
    Case Op Of
      $0E : Ok := Cmp = 0;
      $0F : Ok := Cmp <> 0;
      $10 : Ok := Cmp <= 0;
      $11 : Ok := Cmp >= 0;
      $12 : Ok := Cmp < 0;
    Else
      Ok := Cmp > 0;
    End;
    If Ok Then SetNumV(ES^[ESP], 1) Else SetNumV(ES^[ESP], 0);
    Exit;
  End;
  KA := ToNum(ES^[ESP - 1], A);
  KB := ToNum(ES^[ESP], B);
  Dec(ESP);
  If (KA <> 0) Or (KB <> 0) Then
  Begin
    SetErrV(ES^[ESP]);
    Exit;
  End;
  Ok := True;
  Case Op Of
    $09 : A := A + B;
    $0A : A := A - B;
    $0B : A := A * B;
    $0C : If B = 0 Then Ok := False Else A := A / B;
    $0D : A := FinPow(A, B, Ok);
    $14 : If (A <> 0) And (B <> 0) Then A := 1 Else A := 0;
    $15 : If (A <> 0) Or (B <> 0) Then A := 1 Else A := 0;
  End;
  K := 0;
  If Ok Then SetNumV(ES^[ESP], A) Else SetErrV(ES^[ESP]);
End;

{ demande 335 : instructions 00h (constante), 02h (plage) et 06h (chaine)
  de EvalCode, sorties de la boucle : leurs copies (Move, chaines)
  emploient ESI et EDI, que la boucle garde ainsi pour ses variables }
Procedure EvConst(Var B : Array Of Byte; P : LongInt);
Var K : LongInt; D : Double; Bt : TByte8;
Begin
  For K := 0 To 7 Do Bt[K] := B[P + 1 + K];
  Move(Bt, D, 8);
  SetNumV(ES^[ESP], D);
End;

Procedure EvRange(Var B : Array Of Byte; P, OC, ORo : LongInt);
Var C1, R1, C2, R2 : LongInt; AC, AR : Boolean;
Begin
  DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC, AR);
  DecodeRef(RdW(B, P + 5), RdW(B, P + 7), OC, ORo, C2, R2, AC, AR);
  With ES^[ESP] Do
  Begin
    K := vRange; Lbl := False; IsRef := False; N := 0; S := '';
  End;
  ES^[ESP].C1 := MinI(C1, C2); ES^[ESP].C2 := MaxI(C1, C2);
  ES^[ESP].R1 := MinI(R1, R2); ES^[ESP].R2 := MaxI(R1, R2);
End;

Procedure EvString(Var B : Array Of Byte; P, L : LongInt);
Var K : LongInt; S : String;
Begin
  S := '';
  For K := P + 1 To P + L - 2 Do
    If Length(S) < 240 Then S := S + Chr(B[K]);
  SetStrV(ES^[ESP], S);
End;

Procedure EvalCode(Var B : Array Of Byte; N, OC, ORo : LongInt);
Var P, L, Op, Base, K, C1, R1 : LongInt; AC, AR : Boolean; D : Double;
    Bad : Boolean; SaveC, SaveR : LongInt;
Begin
  Base := ESP;
  SaveC := EvalOrgC; SaveR := EvalOrgR;
  EvalOrgC := OC; EvalOrgR := ORo;
  P := 0; Bad := False;
  While P < N Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then
    Begin
      Bad := True;
      Break;
    End;
    Op := B[P];
    Case Op Of
      $00 :
        If PushOk Then EvConst(B, P)
        Else Bad := True;
      $01 :
        If PushOk Then
        Begin
          DecodeRef(RdW(B, P + 1), RdW(B, P + 3), OC, ORo, C1, R1, AC, AR);
          CellValue(C1, R1, ES^[ESP]);
        End
        Else Bad := True;
      $02 :
        If PushOk Then EvRange(B, P, OC, ORo)
        Else Bad := True;
      $03 : Break;
      $04 : ;
      $05 :
        If PushOk Then SetNumV(ES^[ESP], RdSW(B, P + 1)) Else Bad := True;
      $06 :
        If PushOk Then EvString(B, P, L)
        Else Bad := True;
      $08 :
        If ESP > Base Then
        Begin
          Finalize(ES^[ESP]);
          K := ToNum(ES^[ESP], D);
          If K = 0 Then SetNumV(ES^[ESP], -D)
          Else If K = vNA Then SetNAV(ES^[ESP])
          Else SetErrV(ES^[ESP]);
        End
        Else Bad := True;
      $17 :
        If ESP > Base Then
        Begin
          If ES^[ESP].K = vRange Then Finalize(ES^[ESP]);
        End
        Else Bad := True;
      $16 :
        If ESP > Base Then
        Begin
          Finalize(ES^[ESP]);
          K := ToNum(ES^[ESP], D);
          If K = 0 Then
          Begin
            If D = 0 Then SetNumV(ES^[ESP], 1) Else SetNumV(ES^[ESP], 0);
          End
          Else If K = vNA Then SetNAV(ES^[ESP])
          Else SetErrV(ES^[ESP]);
        End
        Else Bad := True;
      $09..$15, $18 :
        If ESP > Base + 1 Then BinOp(Op) Else Bad := True;
    Else
      Begin
        If FnVariable(Op) Then K := B[P + 1] Else K := FnArgs[FnIndex(Op)];
        If ESP - Base < K Then Bad := True
        Else DoFunc(Op, K);
      End;
    End;
    If Bad Then Break;
    P := P + L;
  End;
  If Bad Or (ESP <> Base + 1) Then
  Begin
    ESP := Base + 1;
    If ESP >= MaxEval Then ESP := MaxEval - 1;
    SetErrV(ES^[ESP]);
  End;
  Finalize(ES^[ESP]);
  EvalOrgC := SaveC; EvalOrgR := SaveR;
End;

Procedure StoreResult(P : PCell; Var V : TVal); Register;
Begin
  Case V.K Of
    vNum :
      Begin
        P^.RK := vNum; P^.Num := V.N;
        FreeTxt(P);
      End;
    vStr :
      Begin
        P^.RK := vStr; P^.Num := 0;
        SetCellTxt(P, V.S);
      End;
    vNA :
      Begin
        P^.RK := vNA; P^.Num := 0;
        FreeTxt(P);
      End;
  Else
    Begin
      P^.RK := vErr; P^.Num := 0;
      FreeTxt(P);
    End;
  End;
End;

Procedure CalcCell(C, R : LongInt);
Var P : PCell;
Begin
  P := GetCell(C, R);
  If (P = Nil) Or (P^.Kind <> ckFormula) Then Exit;
  P^.State := 1;
  Inc(CalcDepth);
  EvalCode(P^.Code^, P^.CodeLen, C, R);
  StoreResult(P, ES^[ESP]);
  Dec(ESP);
  P^.State := 2;
  Dec(CalcDepth);
End;

{ evalue un code a part (criteres, macros) ; resultat dans V }
Procedure EvalAt(Var B : Array Of Byte; N, OC, ORo : LongInt; Var V : TVal);
Begin
  If ESP >= MaxEval - 4 Then
  Begin
    SetErrV(V);
    Exit;
  End;
  EvalCode(B, N, OC, ORo);
  V := ES^[ESP];
  Dec(ESP);
End;

Function EvalText(S : String; OC, ORo : LongInt; Var V : TVal) : Boolean;
Var Buf : Array[0..MaxCode + 15] Of Byte; N : LongInt;
Begin
  EvalText := False;
  If (S <> '') And (S[1] = '=') Then Delete(S, 1, 1);
  If CompileFormula(S, OC, ORo) <> 0 Then
  Begin
    SetErrV(V);
    Exit;
  End;
  N := CLen;
  Move(CBuf, Buf, N);
  EvalAt(Buf, N, OC, ORo, V);
  EvalText := True;
End;

Procedure MarkAll;
Var R, C : LongInt; P : PCell;
Begin
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If (P <> Nil) And (P^.Kind = ckFormula) Then P^.State := 0;
      End;
End;

Procedure Recalc;
Var R, C, Pass, It, NIt : LongInt; P : PCell;
Begin
  InRecalc := True;
  CircFound := False;
  NIt := IterCount;
  If NIt < 1 Then NIt := 1;
  For It := 1 To NIt Do
  Begin
    Pass := 0;
    Repeat
      Deferred := False;
      MarkAll;
      CalcDepth := 0;
      If RecalcOrder = 1 Then
      Begin
        For C := 0 To MaxC - 1 Do
          For R := 0 To MaxR - 1 Do
            If Rows[R] <> Nil Then
            Begin
              P := Rows[R]^[C];
              If (P <> Nil) And (P^.Kind = ckFormula) Then CalcCell(C, R);
            End;
      End
      Else
        For R := 0 To MaxR - 1 Do
          If Rows[R] <> Nil Then
            For C := 0 To MaxC - 1 Do
            Begin
              P := Rows[R]^[C];
              If (P <> Nil) And (P^.Kind = ckFormula) And (P^.State = 0) Then
              Begin
                CalcDepth := 0;
                CalcCell(C, R);
              End;
            End;
      Inc(Pass);
    Until (Not Deferred) Or (Pass >= 40);
    If Not CircFound Then Break;
  End;
  InRecalc := False;
  NeedCalc := False;
End;

{ apres un changement : recalcul automatique, ou indicateur CALC }
Procedure Changed;
Begin
  Modified := True;
  If RecalcAuto Then Recalc Else NeedCalc := True;
End;

{ ==================================================================== }
{ Partie 6 - Ecran, clavier et souris (VIOCALLS, KBDCALLS, MOUCALLS,   }
{            console de PMVIOP dans une fenetre OS/2)                  }
{ ==================================================================== }

Procedure PutC(X, Y : LongInt; C : Char; A : LongInt);
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
    Scr[Y * ScrW + X] := Ord(C) Or ((A And 255) Shl 8);
End;

Procedure PutS(X, Y : LongInt; S : String; A : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PutC(X + K - 1, Y, S[K], A);
End;

Procedure FillR(X1, Y1, X2, Y2 : LongInt; C : Char; A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do PutC(X, Y, C, A);
End;

Function ScrText(Y : LongInt) : String;
Var S : String; X : LongInt;
Begin
  S := '';
  If (Y >= 0) And (Y < ScrH) Then
    For X := 0 To ScrW - 1 Do S := S + Chr(Scr[Y * ScrW + X] And 255);
  ScrText := S;
End;

Function ScrAttr(X, Y : LongInt) : LongInt;
Begin
  ScrAttr := (Scr[Y * ScrW + X] Shr 8) And 255;
End;

Procedure Invalidate;
Var K : LongInt;
Begin
  For K := 0 To MaxScrH * ScrW - 1 Do Old[K] := $FFFF;
  OldCurShape := -1; OldCurX := -1; OldCurY := -1;
End;

{$IFDEF OS2PC}
Procedure HideMouse;
Var R : Array[0..3] Of Word;
Begin
  If MouH = 0 Then Exit;
  R[0] := 0; R[1] := 0; R[2] := ScrH; R[3] := ScrW;
  Dummy := MouRemovePtr(LongInt(@R), MouH);
End;

Procedure ShowMouse;
Begin
  If MouH <> 0 Then Dummy := MouDrawPtr(MouH);
End;
{$ENDIF}

{ ecrit les cellules changees, puis le curseur }
Var
  ParkX, ParkY : LongInt;        { position du curseur cache }

Procedure Flush;
{$IFDEF OS2PC}
Var Y, X, X0, X1, I, Gap, Shape : LongInt; Ci : Array[0..3] Of Word; Hid : Boolean;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  If TestMode Or ConsoleOut Then Exit;
  Hid := False;
  For Y := 0 To ScrH - 1 Do
  Begin
    X := 0;
    While X < ScrW Do
    Begin
      I := Y * ScrW + X;
      If Scr[I] <> Old[I] Then
      Begin
        X0 := X; X1 := X; Gap := 0;
        Inc(X);
        While (X < ScrW) And (Gap < 6) Do
        Begin
          If Scr[Y * ScrW + X] <> Old[Y * ScrW + X] Then
          Begin
            X1 := X; Gap := 0;
          End
          Else Inc(Gap);
          Inc(X);
        End;
        If Not Hid Then
        Begin
          HideMouse;
          Hid := True;
        End;
        Dummy := VioWrtCellStr(LongInt(@Scr[Y * ScrW + X0]), (X1 - X0 + 1) * 2, Y, X0, 0);
        For I := Y * ScrW + X0 To Y * ScrW + X1 Do Old[I] := Scr[I];
        X := X1 + 1;
      End
      Else Inc(X);
    End;
  End;
  If Hid Then ShowMouse;
  If CurOn Then
  Begin
    If InsMode Then Shape := 2 Else Shape := 1;
  End
  Else Shape := 0;
  If Shape <> OldCurShape Then
  Begin
    Case Shape Of
      0 : Begin Ci[0] := 0; Ci[1] := 0; Ci[2] := 1; Ci[3] := $FFFF; End;
      1 : Begin Ci[0] := 8; Ci[1] := 15; Ci[2] := 1; Ci[3] := 0; End;
    Else
      Begin Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0; End;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    OldCurShape := Shape;
  End;
  If CurOn And ((CurX <> OldCurX) Or (CurY <> OldCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    OldCurX := CurX; OldCurY := CurY;
  End;
  { curseur cache : une fenetre OS/2 dessine quand meme le curseur ; il
    est alors place sous le pointeur de cellule }
  If (Not CurOn) And ((ParkX <> OldCurX) Or (ParkY <> OldCurY)) Then
  Begin
    Dummy := VioSetCurPos(ParkY, ParkX, 0);
    OldCurX := ParkX; OldCurY := ParkY;
  End;
{$ENDIF}
End;

Procedure QKey(K : LongInt);
Begin
  If ((KeyQT + 1) Mod MaxKeyQ) = KeyQH Then Exit;
  KeyQ[KeyQT] := K;
  KeyQT := (KeyQT + 1) Mod MaxKeyQ;
End;

Function QEmpty : Boolean;
Begin
  QEmpty := KeyQH = KeyQT;
End;

Function QPop : LongInt;
Begin
  QPop := KeyQ[KeyQH];
  KeyQH := (KeyQH + 1) Mod MaxKeyQ;
End;

{ frappe d'un texte (essais, macros) }
Procedure QText(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If S[K] = '~' Then QKey(kEnter) Else QKey(Ord(S[K]));
End;

{$IFDEF OS2PC}
{ touche : KbdCharIn sans attente ; dans une fenetre OS/2, file des
  touches de la console de PMVIOP (Ctrl, Maj et Alt gardes) }
Function PollKey(Var K : LongInt) : Boolean;
Var Ch, Sc, St : LongInt;
Begin
  PollKey := False;
  FillChar(KI, SizeOf(KI), 0);
  If (Hcon <> 0) And (ConKbd = 0) Then
    If WinConsoleOpenKbd(Hcon) = 0 Then ConKbd := 1;
  If (Hcon <> 0) And (ConKbd <> 0) Then
  Begin
    While KbdCharIn(LongInt(@KI), 1, 0) = 0 Do
    Begin
      If (KI[2] And $40) = 0 Then Break;
      FillChar(KI, SizeOf(KI), 0);
    End;
    FillChar(KI, SizeOf(KI), 0);
    If WinConsoleReadKeyEvent(Hcon, LongInt(@KI), 0) <> 0 Then Exit;
    St := (KI[4] Or (KI[5] Shl 8)) And $0E;
  End
  Else
  Begin
    If KbdCharIn(LongInt(@KI), 1, 0) <> 0 Then Exit;
    St := KI[4] Or (KI[5] Shl 8);
  End;
  LastShift := St;
  If (KI[2] And $40) = 0 Then Exit;
  Ch := KI[0]; Sc := KI[1];
  If ((KI[2] And 2) <> 0) Or (((Ch = 0) Or (Ch = $E0)) And (Sc <> 0) And (Sc <> $E0)) Then
  Begin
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
    If (Sc = $0F) And (Ch = 0) Then K := kShTab Else K := Sc Shl 8;
  End
  Else If (Ch = 9) And ((St And 3) <> 0) Then K := kShTab
  Else K := Ch;
  If K = 0 Then Exit;
  PollKey := True;
End;

Procedure MouseClick(X, Y, Btn : LongInt);
Begin
  MouX := X; MouY := Y;
  If Btn = 1 Then QKey(kMouse) Else QKey(kMouseR);
End;

Procedure PollMouse;
Var Ev : Array[0..11] Of Byte; Wt, Fs, R, C, B1, N : LongInt;
Begin
  If TestMode Or ConsoleOut Then Exit;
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
    Else If KSes(9, 0, 0) <> 0 Then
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
    N := 0;
    While (N < 16) And (WinConsoleReadPointerEvent(Hcon, LongInt(@Ev), 0) = 0) Do
    Begin
      Inc(N);
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      If (Fs And 4) <> 0 Then MouseClick(C, R, 1)
      Else If (Fs And 16) <> 0 Then MouseClick(C, R, 2);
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
      If (Fs And 6) <> 0 Then B1 := 1 Else B1 := 0;
      If (B1 = 1) And (MouB1 = 0) Then MouseClick(C, R, 1);
      If (Fs And $18) <> 0 Then MouseClick(C, R, 2);
      MouB1 := B1;
    Until N >= 32;
  End;
End;

Procedure ReleaseMouse;
Begin
  HideMouse;
  If MouH <> 0 Then
  Begin
    Dummy := MouClose(MouH);
    MouH := 0;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
  If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
  ConMouAtt := 0; ConKbd := 0;
  Hcon := 0; HconT := 0;
End;
{$ELSE}
Procedure ReleaseMouse;
Begin
End;
{$ENDIF}

Var
  EmptyReads : LongInt;

{ touche suivante (attente) : file des essais et de la souris, puis le
  clavier ; en mode /TEST, une file vide rend Echap (et met fin aux
  boucles) }
Function RawKey : LongInt;
Var K, N : LongInt;
Begin
  If Not QEmpty Then
  Begin
    RawKey := QPop;
    EmptyReads := 0;
    Exit;
  End;
  If TestMode Or ConsoleOut Then
  Begin
    Inc(EmptyReads);
    If EmptyReads > 200 Then Quit := True;
    RawKey := kEsc;
    Exit;
  End;
{$IFDEF OS2PC}
  N := 0;
  Repeat
    If PollKey(K) Then
    Begin
      RawKey := K;
      Exit;
    End;
    PollMouse;
    If Not QEmpty Then
    Begin
      RawKey := QPop;
      Exit;
    End;
    Inc(N);
    Dummy := DosSleep(10);
  Until False;
{$ELSE}
  K := 0; N := 0;
  RawKey := kEsc;
{$ENDIF}
End;

{ touche disponible sans attente (interruption d'une macro, Ctrl+C) }
Function KeyWaiting(Var K : LongInt) : Boolean;
Begin
  KeyWaiting := False;
  If TestMode Or ConsoleOut Then Exit;
{$IFDEF OS2PC}
  KeyWaiting := PollKey(K);
{$ENDIF}
End;

{ code Alt+lettre -> lettre }
Function AltLetter(K : LongInt) : Char;
Const Row1 : String[10] = 'QWERTYUIOP'; Row2 : String[9] = 'ASDFGHJKL'; Row3 : String[7] = 'ZXCVBNM';
Var Sc : LongInt;
Begin
  AltLetter := #0;
  If (K And 255) <> 0 Then Exit;
  If K >= $10000 Then Exit;
  Sc := K Shr 8;
  If (Sc >= $10) And (Sc <= $19) Then AltLetter := Row1[Sc - $10 + 1]
  Else If (Sc >= $1E) And (Sc <= $26) Then AltLetter := Row2[Sc - $1E + 1]
  Else If (Sc >= $2C) And (Sc <= $32) Then AltLetter := Row3[Sc - $2C + 1];
End;

{ ==================================================================== }
{ Partie 7 - Affichage : panneau de controle, feuille, ligne d'etat    }
{ ==================================================================== }

Const
  RowNumW = 5;
  ModeNames : Array[0..12] Of String[8] = ('PRET', 'VALEUR', 'LIBELLE', 'EDIT', 'POINT', 'MENU',
    'AIDE', 'ERREUR', 'ATTENTE', 'NOMS', 'FICHIERS', 'CHERCHE', 'STAT');

Var
  PColN : LongInt;
  PCol, PColX, PColW : Array[0..80] Of LongInt;
  PRowN : LongInt;
  PRow, PRowY : Array[0..MaxScrH] Of LongInt;

{ format effectif d'une cellule }
Function EffFmt(F : Byte) : Byte;
Begin
  If (F And $7F) = $7F Then EffFmt := GlobFmt And $7F Else EffFmt := F And $7F;
End;

Function MonthAbbr(M : LongInt) : String;
Begin
  If (M >= 1) And (M <= 12) Then MonthAbbr := MonFr[M] Else MonthAbbr := '???';
End;

Function DateIntlText(Y, M, D : LongInt; Long : Boolean) : String;
Begin
  Case DateIntl Of
    0 : If Long Then DateIntlText := Two(M) + '/' + Two(D) + '/' + Two(Y) Else DateIntlText := Two(M) + '/' + Two(D);
    1 : If Long Then DateIntlText := Two(D) + '/' + Two(M) + '/' + Two(Y) Else DateIntlText := Two(D) + '/' + Two(M);
    2 : If Long Then DateIntlText := Two(D) + '.' + Two(M) + '.' + Two(Y) Else DateIntlText := Two(D) + '.' + Two(M);
  Else
    If Long Then DateIntlText := Two(Y) + '-' + Two(M) + '-' + Two(D) Else DateIntlText := Two(M) + '-' + Two(D);
  End;
End;

Function TimeIntlText(H, M, S : LongInt; Long : Boolean) : String;
Var Sp : Char;
Begin
  Case TimeIntl Of
    0 : Sp := ':';
    1 : Sp := '.';
    2 : Sp := ',';
  Else
    Sp := 'h';
  End;
  If TimeIntl = 3 Then
  Begin
    If Long Then TimeIntlText := Two(H) + 'h' + Two(M) + 'm' + Two(S) + 's'
    Else TimeIntlText := Two(H) + 'h' + Two(M) + 'm';
  End
  Else If Long Then TimeIntlText := Two(H) + Sp + Two(M) + Sp + Two(S)
  Else TimeIntlText := Two(H) + Sp + Two(M);
End;

{ texte d'un nombre selon le format (sans largeur ; '' si impossible) }
Function NumText(D : Double; F : Byte; W : LongInt) : String;
Var T, Nd, Y, M, Dd, H, Mi, Sc, K : LongInt; S : String; Neg : Boolean;
Begin
  F := EffFmt(F);
  T := (F Shr 4) And 7; Nd := F And 15;
  If Not IsFinite(D) Then
  Begin
    NumText := 'ERR';
    Exit;
  End;
  If GlobZero And (D = 0) Then
  Begin
    NumText := '';
    Exit;
  End;
  Neg := D < 0;
  Case T Of
    fmFixed : S := FixStr(D, Nd);
    fmSci : S := SciStr(D, Nd, False);
    fmCur, fmComma :
      Begin
        S := AddThou(FixStr(Abs(D), Nd));
        If T = fmCur Then
        Begin
          If CurPrefix Then S := CurSym + S Else S := S + CurSym;
        End;
        If Neg And (FixStr(Abs(D), Nd) <> FixStr(0, Nd)) Then S := '(' + S + ')';
      End;
    fmPct : S := FixStr(D * 100.0, Nd) + '%';
  Else
    Case Nd Of
      fsPlusMinus :
        Begin
          K := Trunc(Abs(D));
          If K > 255 Then K := 255;
          If D > 0 Then S := Rep('+', K)
          Else If D < 0 Then S := Rep('-', K)
          Else S := '.';
          If (K = 0) And (D <> 0) Then S := '';
        End;
      fsD1, fsD2, fsD3, fsD4, fsD5 :
        If (D < 1) Or (D >= 73051) Then S := Rep('*', W)
        Else
        Begin
          SerialToDate(Trunc(D), Y, M, Dd);
          Case Nd Of
            fsD1 : S := Two(Dd) + '-' + MonthAbbr(M) + '-' + Two(Y);
            fsD2 : S := Two(Dd) + '-' + MonthAbbr(M);
            fsD3 : S := MonthAbbr(M) + '-' + Two(Y);
            fsD4 : S := DateIntlText(Y, M, Dd, True);
          Else
            S := DateIntlText(Y, M, Dd, False);
          End;
        End;
      fsD6, fsD7, fsD8, fsD9 :
        If D < 0 Then S := Rep('*', W)
        Else
        Begin
          K := Trunc(Frac(D) * 86400.0 + 0.5);
          If K >= 86400 Then K := 86399;
          H := K Div 3600; Mi := (K Div 60) Mod 60; Sc := K Mod 60;
          Case Nd Of
            fsD6, fsD7 :
              Begin
                Y := H Mod 12;
                If Y = 0 Then Y := 12;
                S := Two(Y) + ':' + Two(Mi);
                If Nd = fsD6 Then S := S + ':' + Two(Sc);
                If H < 12 Then S := S + ' AM' Else S := S + ' PM';
              End;
            fsD8 : S := TimeIntlText(H, Mi, Sc, True);
          Else
            S := TimeIntlText(H, Mi, Sc, False);
          End;
        End;
      fsHidden : S := '';
    Else
      S := GenStr(D, W);
    End;
  End;
  NumText := S;
End;

{ texte d'une valeur dans une colonne de largeur W (W caracteres) }
Function ValueCell(D : Double; F : Byte; W : LongInt) : String;
Var S : String; Ef : Byte;
Begin
  If W < 1 Then
  Begin
    ValueCell := '';
    Exit;
  End;
  Ef := EffFmt(F);
  If (Ef = $71) Or (Ef = $75) Then S := GenStr(D, W - 1)
  Else S := NumText(D, F, W - 1);
  If GlobZero And (D = 0) Then S := '';
  If Length(S) > W - 1 Then S := Rep('*', W - 1);
  ValueCell := PadL(S, W - 1) + ' ';
End;

{ texte a montrer pour une cellule ; Spill : peut deborder a droite }
Function CellShow(P : PCell; C, R, W : LongInt; Var Spill : Boolean) : String;
Var S : String; Pre : Char; K : LongInt; Ef : Byte;
Begin
  Spill := False;
  CellShow := Spaces(W);
  If (P = Nil) Or (P^.Kind = ckBlank) Then Exit;
  Ef := EffFmt(P^.Fmt);
  If Ef = $76 Then Exit;   { cache }
  Case P^.Kind Of
    ckLabel :
      Begin
        S := CellTxt(P);
        If S = '' Then Exit;
        Pre := S[1];
        Delete(S, 1, 1);
        Case Pre Of
          '"' : If Length(S) < W Then S := PadL(S, W - 1) + ' ';
          '^' : If Length(S) < W Then S := Spaces((W - Length(S)) Div 2) + S;
          '\' :
            If S <> '' Then
            Begin
              K := Length(S);
              While Length(S) < W Do
                If Length(S) + K <= 255 Then S := S + Copy(S, 1, K) Else Break;
              S := Copy(S, 1, W);
            End;
        End;
        If Length(S) > W Then Spill := True
        Else S := PadR(S, W);
        CellShow := S;
      End;
    ckNumber :
      If Ef = $75 Then CellShow := PadR(NumShort(P^.Num), W)
      Else CellShow := ValueCell(P^.Num, P^.Fmt, W);
    ckFormula :
      If Ef = $75 Then
      Begin
        S := FormulaText(P, C, R);
        If Length(S) > W Then S := Copy(S, 1, W);
        CellShow := PadR(S, W);
      End
      Else
        Case P^.RK Of
          vNum : CellShow := ValueCell(P^.Num, P^.Fmt, W);
          vStr :
            Begin
              S := CellTxt(P);
              If Length(S) > W Then Spill := True Else S := PadR(S, W);
              CellShow := S;
            End;
          vNA : CellShow := PadL('NA', W - 1) + ' ';
        Else
          CellShow := PadL('ERR', W - 1) + ' ';
        End;
  End;
End;

Procedure PaneRect(Pn : LongInt; Var X0, Y0, X1, Y1 : LongInt);
Begin
  X0 := 0; Y0 := 3; X1 := ScrW - 1; Y1 := ScrH - 2;
  If SplitKind = 1 Then
  Begin
    If Pn = 0 Then Y1 := SplitPos - 1 Else Y0 := SplitPos;
  End
  Else If SplitKind = 2 Then
  Begin
    If Pn = 0 Then X1 := SplitPos - 1 Else X0 := SplitPos;
  End;
End;

{ colonnes et lignes visibles d'une fenetre (PCol..., PRow...) }
Procedure Layout(Pn : LongInt);
Var X0, Y0, X1, Y1, X, Y, C, R, W : LongInt;
Begin
  PaneRect(Pn, X0, Y0, X1, Y1);
  PColN := 0;
  X := X0 + RowNumW;
  If (TitleKind And 2) <> 0 Then
    For C := TitleC0 To TitleC0 + TitleCN - 1 Do
      If Not ColHide[C] Then
      Begin
        W := ColWidth(C);
        If (X + W - 1 > X1) And (PColN > 0) Then Break;
        PCol[PColN] := C; PColX[PColN] := X; PColW[PColN] := W;
        Inc(PColN);
        X := X + W;
      End;
  C := PaneLeft[Pn];
  If (TitleKind And 2) <> 0 Then
    If C < TitleC0 + TitleCN Then C := TitleC0 + TitleCN;
  While (C < MaxC) And (PColN < 80) Do
  Begin
    If ColHide[C] And (C <> CurC) Then
    Begin
      Inc(C);
      Continue;
    End;
    W := ColWidth(C);
    If (X + W - 1 > X1) And (PColN > 0) Then Break;
    If X + W - 1 > X1 Then W := X1 - X + 1;
    PCol[PColN] := C; PColX[PColN] := X; PColW[PColN] := W;
    Inc(PColN);
    X := X + W;
    Inc(C);
  End;
  PRowN := 0;
  Y := Y0 + 1;
  If (TitleKind And 1) <> 0 Then
    For R := TitleR0 To TitleR0 + TitleRN - 1 Do
      If Y <= Y1 Then
      Begin
        PRow[PRowN] := R; PRowY[PRowN] := Y;
        Inc(PRowN); Inc(Y);
      End;
  R := PaneTop[Pn];
  If (TitleKind And 1) <> 0 Then
    If R < TitleR0 + TitleRN Then R := TitleR0 + TitleRN;
  While (Y <= Y1) And (R < MaxR) Do
  Begin
    PRow[PRowN] := R; PRowY[PRowN] := Y;
    Inc(PRowN); Inc(Y); Inc(R);
  End;
End;

Function DataRows(Pn : LongInt) : LongInt;
Var X0, Y0, X1, Y1, N : LongInt;
Begin
  PaneRect(Pn, X0, Y0, X1, Y1);
  N := Y1 - Y0;
  If (TitleKind And 1) <> 0 Then N := N - TitleRN;
  If N < 1 Then N := 1;
  DataRows := N;
End;

{ ramene le pointeur dans la fenetre active }
Procedure EnsureVisible;
Var Pn, K, TopMin, LeftMin, Guard : LongInt; Found : Boolean;
Begin
  Pn := ActPane;
  TopMin := 0; LeftMin := 0;
  If (TitleKind And 1) <> 0 Then TopMin := TitleR0 + TitleRN;
  If (TitleKind And 2) <> 0 Then LeftMin := TitleC0 + TitleCN;
  If CurR >= TopMin Then
  Begin
    If CurR < PaneTop[Pn] Then PaneTop[Pn] := CurR;
    If CurR >= PaneTop[Pn] + DataRows(Pn) Then PaneTop[Pn] := CurR - DataRows(Pn) + 1;
  End;
  If PaneTop[Pn] < TopMin Then PaneTop[Pn] := TopMin;
  If CurC >= LeftMin Then
  Begin
    If CurC < PaneLeft[Pn] Then PaneLeft[Pn] := CurC;
    Guard := 0;
    Repeat
      Layout(Pn);
      Found := False;
      For K := 0 To PColN - 1 Do
        If PCol[K] = CurC Then Found := True;
      If Not Found Then Inc(PaneLeft[Pn]);
      Inc(Guard);
    Until Found Or (Guard > MaxC) Or (PaneLeft[Pn] > CurC);
  End;
  If PaneLeft[Pn] < LeftMin Then PaneLeft[Pn] := LeftMin;
  If SyncScroll Then
  Begin
    If SplitKind = 1 Then PaneLeft[1 - Pn] := PaneLeft[Pn]
    Else If SplitKind = 2 Then PaneTop[1 - Pn] := PaneTop[Pn];
  End;
  PaneCurC[Pn] := CurC; PaneCurR[Pn] := CurR;
End;

Procedure DrawPane(Pn : LongInt);
Var X0, Y0, X1, Y1, I, J, K, X, W, C, R, A, Xe : LongInt; P : PCell; S, Hd : String;
    Spill, IsPtr : Boolean; Busy : Array[0..80] Of Boolean;
Begin
  PaneRect(Pn, X0, Y0, X1, Y1);
  Layout(Pn);
  { bordure des colonnes }
  FillR(X0, Y0, X1, Y0, ' ', atBorder);
  FillR(X0, Y0 + 1, X1, Y1, ' ', atNorm);
  For I := 0 To PColN - 1 Do
  Begin
    W := PColW[I];
    Hd := ColName(PCol[I]);
    S := Spaces((W - Length(Hd)) Div 2) + Hd;
    PutS(PColX[I], Y0, Copy(PadR(S, W), 1, W), atBorder);
  End;
  For J := 0 To PRowN - 1 Do
  Begin
    R := PRow[J];
    PutS(X0, PRowY[J], PadR(IStr(R + 1), RowNumW), atBorder);
    For K := 0 To 80 Do Busy[K] := False;
    For I := 0 To PColN - 1 Do
    Begin
      C := PCol[I];
      If Rows[R] <> Nil Then P := Rows[R]^[C] Else P := Nil;
      If ((P = Nil) Or (P^.Kind = ckBlank)) And Busy[I] Then Continue;
      W := PColW[I];
      S := CellShow(P, C, R, W, Spill);
      If Spill Then
      Begin
        { libelle trop long : deborde sur les cellules vides suivantes }
        Xe := W;
        K := I + 1;
        While (K < PColN) And (Xe < Length(S)) Do
        Begin
          If (Rows[R] <> Nil) And (Rows[R]^[PCol[K]] <> Nil) And (Rows[R]^[PCol[K]]^.Kind <> ckBlank) Then Break;
          Busy[K] := True;
          Xe := Xe + PColW[K];
          Inc(K);
        End;
        If Length(S) > Xe Then S := Copy(S, 1, Xe);
        While Length(S) < W Do S := S + ' ';
      End;
      A := atNorm;
      If (P <> Nil) And ((P^.Fmt And $80) = 0) Then A := atUnprot;
      For K := 1 To Length(S) Do
      Begin
        X := PColX[I] + K - 1;
        If X > X1 Then Break;
        PutC(X, PRowY[J], S[K], A);
      End;
    End;
    { pointeur et plage surlignee }
    For I := 0 To PColN - 1 Do
    Begin
      C := PCol[I];
      IsPtr := (Pn = ActPane) And (C = CurC) And (R = CurR);
      If HiOn And (C >= MinI(HiC1, HiC2)) And (C <= MaxI(HiC1, HiC2)) And
         (R >= MinI(HiR1, HiR2)) And (R <= MaxI(HiR1, HiR2)) And (Pn = ActPane) Then IsPtr := True;
      If (Pn = ActPane) And (C = CurC) And (R = CurR) Then
      Begin
        ParkX := PColX[I]; ParkY := PRowY[J];
      End;
      If IsPtr Then
        For K := 0 To PColW[I] - 1 Do
        Begin
          X := PColX[I] + K;
          If X <= X1 Then Scr[PRowY[J] * ScrW + X] := (Scr[PRowY[J] * ScrW + X] And 255) Or (atPtr Shl 8);
        End;
    End;
  End;
End;

Function ClockText : String;
Var Y, M, D, Dw, H, Mi, S, S100 : Word; T : String;
Begin
  GetDate(Y, M, D, Dw);
  GetTime(H, Mi, S, S100);
  Case ClockKind Of
    0 : T := Two(D) + '-' + MonthAbbr(M) + '-' + Two(Y) + '  ' + Two(H) + ':' + Two(Mi);
    1 : T := DateIntlText(Y, M, D, True) + '  ' + TimeIntlText(H, Mi, S, False);
    3 : If FileName <> '' Then T := NameOf(FileName) Else T := Two(D) + '-' + MonthAbbr(M) + '-' + Two(Y) + '  ' + Two(H) + ':' + Two(Mi);
  Else
    T := '';
  End;
  ClockText := T;
End;

Procedure DrawStatus;
Var Y, X : LongInt; Ind, S : String;
Begin
  Y := ScrH - 1;
  FillR(0, Y, ScrW - 1, Y, ' ', atNorm);
  If (Mode = mdError) And (StatusMsg <> '') Then PutS(0, Y, Copy(StatusMsg, 1, 60), atNorm)
  Else
  Begin
    S := ClockText;
    If StatusMsg <> '' Then S := StatusMsg;
    PutS(0, Y, Copy(S, 1, 50), atNorm);
  End;
  Ind := '';
  If StepMode Then Ind := Ind + ' PAS';
  If MacRun Then Ind := Ind + ' CMD';
  If CircFound Then Ind := Ind + ' CIRC';
  If NeedCalc Then Ind := Ind + ' CALC';
  If EndMode Then Ind := Ind + ' FIN';
  If (LastShift And $40) <> 0 Then Ind := Ind + ' MAJ';
  If (LastShift And $20) <> 0 Then Ind := Ind + ' NUM';
  If (LastShift And $10) <> 0 Then Ind := Ind + ' DEF';
  If ((Mode = mdEdit) Or (Mode = mdValue) Or (Mode = mdLabel)) And Not InsMode Then Ind := Ind + ' RFP';
  X := ScrW - Length(Ind) - 1;
  If X < 0 Then X := 0;
  PutS(X, Y, Ind, atInd);
  If Ind <> '' Then PutC(X, Y, ' ', atNorm);
End;

{ ligne 1 du panneau : adresse, format, largeur, contenu }
Function CellPanelText(C, R : LongInt) : String;
Var P : PCell; S : String; F : Byte;
Begin
  S := CellName(C, R) + ': ';
  P := GetCell(C, R);
  If P <> Nil Then
  Begin
    F := P^.Fmt;
    If (F And $7F) <> $7F Then S := S + '(' + FormatCode(F) + ') ';
    If GlobProt Then
    Begin
      If (F And $80) = 0 Then S := S + 'U ' Else S := S + 'PR ';
    End
    Else If (F And $80) = 0 Then S := S + 'U ';
  End
  Else If GlobProt Then S := S + 'PR ';
  If ColW[C] <> 0 Then S := S + '[W' + IStr(ColW[C]) + '] ';
  If P <> Nil Then
    Case P^.Kind Of
      ckLabel : S := S + CellTxt(P);
      ckNumber : S := S + NumShort(P^.Num);
      ckFormula : S := S + FormulaText(P, C, R);
    End;
  CellPanelText := S;
End;

Procedure DrawPanel;
Var S, M : String; K, X, K3 : LongInt;
Begin
  FillR(0, 0, ScrW - 1, 2, ' ', atNorm);
  If MacIndicate <> '' Then M := MacIndicate
  Else If (Mode >= 0) And (Mode <= 12) Then M := ModeNames[Mode] Else M := '';
  S := CellPanelText(CurC, CurR);
  PutS(0, 0, Copy(S, 1, ScrW - Length(M) - 3), atNorm);
  PutS(ScrW - Length(M) - 1, 0, M, atMode);
  If Length(PanelLine2) > ScrW Then
  Begin
    { saisie plus longue que la ligne : fenetre glissante autour du curseur }
    X := 0;
    If PanelCurX >= ScrW - 1 Then X := PanelCurX - ScrW + 2;
    PutS(0, 1, Copy(PanelLine2, X + 1, ScrW), atNorm);
    If PanelCurX >= 0 Then
    Begin
      CurX := PanelCurX - X; CurY := 1;
    End;
  End
  Else
  Begin
    PutS(0, 1, PanelLine2, atNorm);
    If PanelCurX >= 0 Then
    Begin
      CurX := PanelCurX; CurY := 1;
    End;
  End;
  If MenuDrawn And (MenuSelIdx >= 0) And (MenuSelIdx < MenuItemN) Then
    For K := 0 To MenuItemW[MenuSelIdx] - 1 Do
    Begin
      X := MenuItemX[MenuSelIdx] + K;
      If X < ScrW Then Scr[ScrW + X] := (Scr[ScrW + X] And 255) Or (atMenuSel Shl 8);
    End;
  PutS(0, 2, Copy(PanelLine3, 1, ScrW), atNorm);
  If (PanelLine3 <> '') And (PanelHiW > 0) And ((Mode = mdFiles) Or (Mode = mdNames)) Then
    For K3 := PanelHiX To MinI(PanelHiX + PanelHiW, ScrW) - 1 Do
      Scr[2 * ScrW + K3] := (Scr[2 * ScrW + K3] And 255) Or (atPtr Shl 8);
  CurOn := PanelCurX >= 0;
End;

Procedure DrawAll;
Begin
  If ScrH < 8 Then ScrH := 25;
  EnsureVisible;
  DrawPanel;
  If SplitKind = 0 Then DrawPane(0)
  Else
  Begin
    DrawPane(0);
    DrawPane(1);
  End;
  DrawStatus;
  Flush;
End;

{ cellule sous la souris (X, Y de l'ecran) ; rend la fenetre ou -1 }
Function MouseCell(X, Y : LongInt; Var C, R : LongInt) : LongInt;
Var Pn, Np, I, J, X0, Y0, X1, Y1 : LongInt;
Begin
  MouseCell := -1;
  If SplitKind = 0 Then Np := 1 Else Np := 2;
  For Pn := 0 To Np - 1 Do
  Begin
    PaneRect(Pn, X0, Y0, X1, Y1);
    If (X < X0) Or (X > X1) Or (Y <= Y0) Or (Y > Y1) Then Continue;
    Layout(Pn);
    For J := 0 To PRowN - 1 Do
      If PRowY[J] = Y Then
        For I := 0 To PColN - 1 Do
          If (X >= PColX[I]) And (X < PColX[I] + PColW[I]) Then
          Begin
            C := PCol[I]; R := PRow[J];
            MouseCell := Pn;
            Exit;
          End;
  End;
End;

{ ==================================================================== }
{ Partie 8 - Touches, deplacements, questions, mode POINT, menus,      }
{            saisie des cellules                                       }
{ ==================================================================== }

Const
  rReady = 0; rStay = 1; rUp = 2;
  MaxDyn = 40;

Var
  DynN : LongInt;
  DynName : Array[0..MaxDyn - 1] Of String[24];
  DynDesc : Array[0..MaxDyn - 1] Of String[78];
  MenuBreak : Boolean;        { Ctrl+Pause : retour au mode PRET }
  FreshClears : Boolean;      { la premiere touche remplace la proposition }
  MacKbd : Boolean;           { macro : question posee a l'utilisateur }

Function MacKey : LongInt; Forward;
Procedure ShowHelp(Topic : String); Forward;
Procedure ShowGraph; Forward;

{ touche suivante : macro en cours, sinon clavier (l'ecran est redessine
  avant d'attendre) }
Function GetKey : LongInt;
Var K : LongInt;
Begin
  Repeat
    If MacRun And Not MacPause And Not MacKbd Then
    Begin
      If KeyWaiting(K) Then
        If K = kBreak Then
        Begin
          MacRun := False;
          MacIndicate := '';
          Continue;
        End;
      K := MacKey;
      If K <> kNone Then
      Begin
        GetKey := K;
        Exit;
      End;
      If MacRun Then Continue;
    End;
    If QEmpty Then DrawAll;
    K := RawKey;
    If MacRun And MacPause And (K = kEnter) Then
    Begin
      { fin de (?) : Entree n'est pas transmise }
      MacPause := False;
      Continue;
    End;
    If (K = kF1) And (Mode <> mdHelp) Then
    Begin
      ShowHelp(ModeNames[Mode]);
      Continue;
    End;
    GetKey := K;
    Exit;
  Until False;
End;

Procedure ErrorMsg(S : String);
Var K : LongInt; SaveMode : LongInt;
Begin
  If TestMode Or ConsoleOut Then
  Begin
    Log('  [erreur] ' + S);
    If MacRun Then
    Begin
      MacRun := False;
      MacIndicate := '';
    End;
    Exit;
  End;
  If MacRun Then
  Begin
    MacRun := False;
    MacIndicate := '';
  End;
  Beep;
  SaveMode := Mode;
  Mode := mdError;
  StatusMsg := S;
  Repeat
    K := GetKey;
  Until (K = kEsc) Or (K = kEnter) Or (K = kMouse) Or (K = kMouseR) Or Quit;
  StatusMsg := '';
  Mode := SaveMode;
End;

{ message sur la ligne d'etat jusqu'a la prochaine touche }
Procedure InfoMsg(S : String);
Begin
  If TestMode Or ConsoleOut Then Log('  [info] ' + S);
  StatusMsg := S;
End;

{ ---- deplacements du pointeur ---- }

Function Filled(C, R : LongInt) : Boolean;
Var P : PCell;
Begin
  P := GetCell(C, R);
  Filled := (P <> Nil) And (P^.Kind <> ckBlank);
End;

Procedure EndMove(DC, DR : LongInt);
Var C, R : LongInt;
Begin
  C := CurC; R := CurR;
  If (C + DC < 0) Or (C + DC >= MaxC) Or (R + DR < 0) Or (R + DR >= MaxR) Then Exit;
  If Filled(C, R) And Filled(C + DC, R + DR) Then
  Begin
    While (C + DC >= 0) And (C + DC < MaxC) And (R + DR >= 0) And (R + DR < MaxR) And Filled(C + DC, R + DR) Do
    Begin
      C := C + DC; R := R + DR;
    End;
  End
  Else
  Begin
    C := C + DC; R := R + DR;
    While (C + DC >= 0) And (C + DC < MaxC) And (R + DR >= 0) And (R + DR < MaxR) And Not Filled(C, R) Do
    Begin
      C := C + DC; R := R + DR;
    End;
  End;
  CurC := C; CurR := R;
End;

Function VisibleCols : LongInt;
Begin
  Layout(ActPane);
  If PColN < 1 Then VisibleCols := 1 Else VisibleCols := PColN;
End;

{ touche de deplacement (PRET, POINT) ; faux si ce n'en est pas une }
Function MoveKey(K : LongInt) : Boolean;
Var N, LC, LR, Mc, Mr, Pn : LongInt;
Begin
  MoveKey := True;
  If EndMode And ((K = kUp) Or (K = kDown) Or (K = kLeft) Or (K = kRight) Or (K = kHome)) Then
  Begin
    EndMode := False;
    Case K Of
      kUp : EndMove(0, -1);
      kDown : EndMove(0, 1);
      kLeft : EndMove(-1, 0);
      kRight : EndMove(1, 0);
      kHome :
        Begin
          UsedExtent(LC, LR);
          If LC >= 0 Then
          Begin
            CurC := LC; CurR := LR;
          End;
        End;
    End;
    Exit;
  End;
  Case K Of
    kUp : If CurR > 0 Then Dec(CurR);
    kDown : If CurR < MaxR - 1 Then Inc(CurR);
    kLeft : If CurC > 0 Then Dec(CurC);
    kRight : If CurC < MaxC - 1 Then Inc(CurC);
    kPgUp :
      Begin
        N := DataRows(ActPane);
        CurR := MaxI(0, CurR - N);
        PaneTop[ActPane] := MaxI(0, PaneTop[ActPane] - N);
      End;
    kPgDn :
      Begin
        N := DataRows(ActPane);
        CurR := MinI(MaxR - 1, CurR + N);
        If PaneTop[ActPane] + 2 * N <= MaxR Then PaneTop[ActPane] := PaneTop[ActPane] + N;
      End;
    kTab, kCtRight :
      Begin
        N := VisibleCols;
        If (TitleKind And 2) <> 0 Then N := MaxI(1, N - TitleCN);
        CurC := MinI(MaxC - 1, CurC + N);
        PaneLeft[ActPane] := MinI(MaxC - 1, PaneLeft[ActPane] + N);
      End;
    kShTab, kCtLeft :
      Begin
        N := VisibleCols;
        If (TitleKind And 2) <> 0 Then N := MaxI(1, N - TitleCN);
        CurC := MaxI(0, CurC - N);
        PaneLeft[ActPane] := MaxI(0, PaneLeft[ActPane] - N);
      End;
    kHome :
      Begin
        CurC := 0; CurR := 0;
        If (TitleKind And 1) <> 0 Then CurR := TitleR0 + TitleRN;
        If (TitleKind And 2) <> 0 Then CurC := TitleC0 + TitleCN;
      End;
    kEnd : EndMode := Not EndMode;
    kMouse :
      Begin
        Pn := MouseCell(MouX, MouY, Mc, Mr);
        If Pn >= 0 Then
        Begin
          If (SplitKind <> 0) And (Pn <> ActPane) And (Mode = mdReady) Then
          Begin
            PaneCurC[ActPane] := CurC; PaneCurR[ActPane] := CurR;
            ActPane := Pn;
          End;
          CurC := Mc; CurR := Mr;
        End
        Else MoveKey := False;
      End;
  Else
    MoveKey := False;
  End;
End;

{ ---- lecture des plages tapees ---- }

Function ParseRangeText(S : String; Var X : TRng) : Boolean;
Var P, C1, R1, C2, R2, K : LongInt; AC, AR : Boolean;
Begin
  ParseRangeText := False;
  S := Trim(S);
  If S = '' Then Exit;
  K := FindName(S);
  If K >= 0 Then
  Begin
    X := NmR[K];
    ParseRangeText := True;
    Exit;
  End;
  P := 1;
  If Not ParseAddr(S, P, C1, R1, AC, AR) Then Exit;
  C2 := C1; R2 := R1;
  If (P <= Length(S)) And (S[P] = '.') Then
  Begin
    While (P <= Length(S)) And (S[P] = '.') Do Inc(P);
    If Not ParseAddr(S, P, C2, R2, AC, AR) Then Exit;
  End;
  If P <= Length(S) Then Exit;
  SetRng(X, C1, R1, C2, R2);
  ParseRangeText := True;
End;

{ ---- ligne de saisie (questions) ---- }

Function EditLine(Prompt : String; Var S : String; FirstKey : LongInt) : Boolean;
Var K, P : LongInt; Fresh : Boolean;
Begin
  EditLine := False;
  P := Length(S);
  Fresh := True;
  If FirstKey <> kNone Then
  Begin
    QKey(FirstKey);
  End;
  Repeat
    PanelLine2 := Prompt + S;
    PanelCurX := Length(Prompt) + P;
    MenuDrawn := False;
    K := GetKey;
    If Quit Then Exit;
    Case K Of
      kEnter :
        Begin
          PanelCurX := -1;
          EditLine := True;
          Exit;
        End;
      kEsc, kMouseR :
        If S <> '' Then
        Begin
          S := ''; P := 0;
        End
        Else
        Begin
          PanelCurX := -1;
          Exit;
        End;
      kBreak :
        Begin
          MenuBreak := True;
          PanelCurX := -1;
          Exit;
        End;
      kBS :
        If P > 0 Then
        Begin
          Delete(S, P, 1);
          Dec(P);
        End;
      kDel : If P < Length(S) Then Delete(S, P + 1, 1);
      kLeft : If P > 0 Then Dec(P);
      kRight : If P < Length(S) Then Inc(P);
      kHome : P := 0;
      kEnd : P := Length(S);
    Else
      If (K >= 32) And (K < 256) And (Length(S) < 240) Then
      Begin
        If Fresh And (P = Length(S)) And (FirstKey = kNone) And (S <> '') And (Prompt <> '') And FreshClears Then
        Begin
          S := ''; P := 0;
        End;
        Insert(Chr(K), S, P + 1);
        Inc(P);
      End;
    End;
    Fresh := False;
  Until False;
End;

Function AskText(Prompt : String; Var S : String) : Boolean;
Begin
  FreshClears := False;
  AskText := EditLine(Prompt, S, kNone);
End;

{ comme AskText, mais la premiere touche tapee remplace la proposition }
Function AskReplace(Prompt : String; Var S : String) : Boolean;
Begin
  FreshClears := True;
  AskReplace := EditLine(Prompt, S, kNone);
  FreshClears := False;
End;

Function AskNumber(Prompt : String; Var D : Double) : Boolean;
Var S : String; V : TVal;
Begin
  AskNumber := False;
  S := NumShort(D);
  Repeat
    If Not AskReplace(Prompt, S) Then Exit;
    If ParseNum(S, D) Then
    Begin
      AskNumber := True;
      Exit;
    End;
    { une formule est aussi acceptee (+A1*2, @PI...) }
    If EvalText(S, CurC, CurR, V) And (V.K = vNum) Then
    Begin
      D := V.N;
      AskNumber := True;
      Exit;
    End;
    ErrorMsg('Valeur incorrecte');
  Until Quit Or MenuBreak;
End;

Function AskInt(Prompt : String; Var N : LongInt; Lo, Hi : LongInt) : Boolean;
Var D : Double;
Begin
  AskInt := False;
  D := N;
  Repeat
    If Not AskNumber(Prompt, D) Then Exit;
    If (D >= Lo) And (D <= Hi) Then
    Begin
      N := Trunc(D);
      AskInt := True;
      Exit;
    End;
    ErrorMsg('Nombre hors limites (' + IStr(Lo) + ' ' + #133 + ' ' + IStr(Hi) + ')');
  Until Quit Or MenuBreak;
End;

{ liste en plein ecran (F3 : noms, fichiers) ; rend l'indice ou -1 }
Function FullList(Title : String; N : LongInt; Var Items : Array Of String) : LongInt;
Var Sel, K, Cols, Rows0, Y0, X, Y, Top, PerPage, SaveMode : LongInt;
Begin
  FullList := -1;
  If N <= 0 Then Exit;
  Sel := 0; Top := 0;
  Cols := 5;
  Y0 := 4;
  Rows0 := ScrH - 1 - Y0;
  PerPage := Cols * Rows0;
  SaveMode := Mode;
  Repeat
    If Sel < Top Then Top := (Sel Div Cols) * Cols;
    If Sel >= Top + PerPage Then Top := ((Sel - PerPage) Div Cols + 1) * Cols;
    DrawAll;
    FillR(0, 3, ScrW - 1, ScrH - 2, ' ', atNorm);
    PutS(0, 3, PadR(Title, ScrW), atBorder);
    For K := Top To MinI(N - 1, Top + PerPage - 1) Do
    Begin
      X := ((K - Top) Mod Cols) * 16;
      Y := Y0 + (K - Top) Div Cols;
      If K = Sel Then PutS(X, Y, PadR(Copy(Items[K], 1, 15), 15), atPtr)
      Else PutS(X, Y, Copy(Items[K], 1, 15), atNorm);
    End;
    Flush;
    If TestMode Or ConsoleOut Then K := RawKey Else K := RawKey;
    Case K Of
      kLeft : If Sel > 0 Then Dec(Sel);
      kRight : If Sel < N - 1 Then Inc(Sel);
      kUp : If Sel >= Cols Then Sel := Sel - Cols;
      kDown : If Sel + Cols < N Then Sel := Sel + Cols;
      kHome : Sel := 0;
      kEnd : Sel := N - 1;
      kPgDn : Sel := MinI(N - 1, Sel + PerPage);
      kPgUp : Sel := MaxI(0, Sel - PerPage);
      kEnter :
        Begin
          FullList := Sel;
          Mode := SaveMode;
          Exit;
        End;
      kMouse :
        If (MouY >= Y0) And (MouY < ScrH - 1) And (MouX Div 16 < Cols) Then
        Begin
          K := Top + (MouY - Y0) * Cols + MouX Div 16;
          If K < N Then
          Begin
            FullList := K;
            Mode := SaveMode;
            Exit;
          End;
        End;
      kEsc, kMouseR, kF3 :
        Begin
          Mode := SaveMode;
          Exit;
        End;
    End;
  Until Quit;
  Mode := SaveMode;
End;

{ question avec une liste sur la ligne 3 (fichiers, noms, graphiques) :
  fleches gauche et droite pour choisir, F3 la liste en plein ecran,
  ou taper le texte }
Function AskFromList(Prompt : String; Var S : String; N : LongInt; Var Items : Array Of String; ListMode : LongInt) : Boolean;
Var K, Sel, P, I, X : LongInt; L3 : String; Typed : Boolean;
Begin
  AskFromList := False;
  Sel := -1;
  For I := 0 To N - 1 Do
    If UpStr(Items[I]) = UpStr(S) Then Sel := I;
  If (Sel < 0) And (N > 0) And (S = '') Then
  Begin
    Sel := 0; S := Items[0];
  End;
  P := Length(S);
  Typed := False;
  Repeat
    L3 := '';
    I := 0;
    If Sel > 4 Then I := Sel - 4;
    PanelHiW := 0;
    While (I < N) And (Length(L3) + Length(Items[I]) + 2 < ScrW) Do
    Begin
      If (I = Sel) And Not Typed Then
      Begin
        PanelHiX := Length(L3); PanelHiW := Length(Items[I]);
      End;
      L3 := L3 + Items[I] + '  ';
      Inc(I);
    End;
    PanelLine3 := L3;
    PanelLine2 := Prompt + S;
    PanelCurX := Length(Prompt) + P;
    MenuDrawn := False;
    Mode := ListMode;
    K := GetKey;
    If Quit Then Exit;
    Case K Of
      kEnter :
        Begin
          PanelCurX := -1; PanelLine3 := '';
          AskFromList := True;
          Exit;
        End;
      kEsc, kMouseR :
        If (S <> '') And (Typed Or (ListMode = mdFiles)) Then
        Begin
          { comme 1-2-3 : Echap efface le nom et garde le repertoire }
          If (ListMode = mdFiles) And (DirOf(S) <> '') And (DirOf(S) <> S) Then S := DirOf(S)
          Else S := '';
          P := Length(S);
          Typed := True;
        End
        Else
        Begin
          PanelCurX := -1; PanelLine3 := '';
          Exit;
        End;
      kBreak :
        Begin
          MenuBreak := True;
          PanelCurX := -1; PanelLine3 := '';
          Exit;
        End;
      kRight, kDown :
        If N > 0 Then
        Begin
          Sel := (Sel + 1) Mod N;
          S := Items[Sel]; P := Length(S); Typed := False;
        End;
      kLeft, kUp :
        If N > 0 Then
        Begin
          If Sel <= 0 Then Sel := N - 1 Else Dec(Sel);
          S := Items[Sel]; P := Length(S); Typed := False;
        End;
      kF3 :
        Begin
          I := FullList(Prompt, N, Items);
          If I >= 0 Then
          Begin
            S := Items[I];
            PanelCurX := -1; PanelLine3 := '';
            AskFromList := True;
            Exit;
          End;
        End;
      kBS :
        Begin
          If Not Typed Then
          Begin
            S := ''; P := 0; Typed := True;
          End
          Else If P > 0 Then
          Begin
            Delete(S, P, 1);
            Dec(P);
          End;
        End;
      kMouse :
        If MouY = 2 Then
        Begin
          X := 0; I := 0;
          If Sel > 4 Then I := Sel - 4;
          While I < N Do
          Begin
            If (MouX >= X) And (MouX < X + Length(Items[I])) Then
            Begin
              S := Items[I];
              PanelCurX := -1; PanelLine3 := '';
              AskFromList := True;
              Exit;
            End;
            X := X + Length(Items[I]) + 2;
            Inc(I);
          End;
        End;
    Else
      If (K >= 32) And (K < 256) And (Length(S) < 240) Then
      Begin
        If Not Typed Then
        Begin
          S := ''; P := 0; Typed := True;
        End;
        Insert(Chr(K), S, P + 1);
        Inc(P);
      End;
    End;
  Until False;
End;

Var
  NameItems : Array[0..MaxNames - 1] Of String;

Procedure LoadNameItems;
Var K : LongInt;
Begin
  For K := 0 To NNames - 1 Do NameItems[K] := NmName[K];
End;

{ ---- mode POINT : choix d'une plage ---- }

Var
  AskUnanch : Boolean;         { destination : le pointeur n'est pas ancre }

Function AskRange(Prompt : String; Var X : TRng) : Boolean;
Var K, SaveC, SaveR, AncC, AncR, SaveMode, T : LongInt; Anch : Boolean; S : String; Y : TRng;
Begin
  AskRange := False;
  SaveC := CurC; SaveR := CurR;
  SaveMode := Mode;
  If RngOk(X) Then
  Begin
    AncC := X.C1; AncR := X.R1; CurC := X.C2; CurR := X.R2;
    Anch := True;
  End
  Else
  Begin
    AncC := CurC; AncR := CurR;
    Anch := Not AskUnanch;
  End;
  AskUnanch := False;
  Repeat
    Mode := mdPoint;
    HiOn := Anch;
    HiC1 := AncC; HiR1 := AncR; HiC2 := CurC; HiR2 := CurR;
    If Anch Then S := RngName(MinI(AncC, CurC), MinI(AncR, CurR), MaxI(AncC, CurC), MaxI(AncR, CurR))
    Else S := CellName(CurC, CurR);
    PanelLine2 := Prompt + S;
    PanelCurX := Length(PanelLine2);
    MenuDrawn := False;
    K := GetKey;
    If Quit Then Break;
    If MoveKey(K) Then Continue;
    Case K Of
      kEnter :
        Begin
          If Anch Then SetRng(X, AncC, AncR, CurC, CurR)
          Else SetRng(X, CurC, CurR, CurC, CurR);
          AskRange := True;
          Break;
        End;
      Ord('.') :
        If Not Anch Then
        Begin
          Anch := True; AncC := CurC; AncR := CurR;
        End
        Else
        Begin
          { coin libre suivant (sens des aiguilles d'une montre) }
          T := AncC; AncC := CurC; CurC := T;
          If ((AncC <= CurC) And (AncR <= CurR)) Or ((AncC >= CurC) And (AncR >= CurR)) Then
          Begin
            T := AncR; AncR := CurR; CurR := T;
          End;
        End;
      kEsc, kMouseR :
        If Anch Then
        Begin
          Anch := False;
          CurC := AncC; CurR := AncR;
        End
        Else Break;
      kBS :
        Begin
          Anch := False;
          CurC := SaveC; CurR := SaveR;
        End;
      kBreak :
        Begin
          MenuBreak := True;
          Break;
        End;
      kF3 :
        Begin
          LoadNameItems;
          T := FullList('Noms de champs', NNames, NameItems);
          If T >= 0 Then
          Begin
            X := NmR[T];
            AskRange := True;
            Break;
          End;
        End;
    Else
      If (K > 32) And (K < 256) Then
      Begin
        HiOn := False;
        S := '';
        FreshClears := False;
        If EditLine(Prompt, S, K) Then
        Begin
          If ParseRangeText(S, Y) Then
          Begin
            X := Y;
            AskRange := True;
            Break;
          End;
          ErrorMsg('Champ ou nom de champ incorrect');
        End;
        If MenuBreak Then Break;
      End;
    End;
  Until False;
  HiOn := False;
  PanelCurX := -1;
  CurC := SaveC; CurR := SaveR;
  Mode := SaveMode;
End;

{ plage qui commence a la cellule actuelle (proposition) }
Function AskRangeHere(Prompt : String; Var X : TRng) : Boolean;
Begin
  SetRng(X, CurC, CurR, CurC, CurR);
  AskRangeHere := AskRange(Prompt, X);
End;

{ une cellule (coin d'une cible) : POINT sans ancrage }
Function AskCell(Prompt : String; Var C, R : LongInt) : Boolean;
Var X : TRng;
Begin
  NoRng(X);
  AskCell := False;
  SetRng(X, C, R, C, R);
  If AskRange(Prompt, X) Then
  Begin
    C := X.C1; R := X.R1;
    AskCell := True;
  End;
End;

{ ---- menus ---- }

Procedure MenuLayout(Var Names : Array Of String; N, Sel : LongInt);
Var K, X, Gap, Total, Shift : LongInt; L : String;
Begin
  Gap := 2;
  Total := 0;
  For K := 0 To N - 1 Do Total := Total + Length(Names[K]) + Gap;
  If Total > ScrW Then
  Begin
    Gap := 1;
    Total := 0;
    For K := 0 To N - 1 Do Total := Total + Length(Names[K]) + Gap;
  End;
  X := 0;
  For K := 0 To N - 1 Do
  Begin
    MenuItemX[K] := X; MenuItemW[K] := Length(Names[K]);
    X := X + Length(Names[K]) + Gap;
  End;
  Shift := 0;
  If (Sel >= 0) And (Sel < N) Then
    If MenuItemX[Sel] + MenuItemW[Sel] > ScrW Then Shift := MenuItemX[Sel] + MenuItemW[Sel] - ScrW;
  L := '';
  For K := 0 To N - 1 Do
  Begin
    MenuItemX[K] := MenuItemX[K] - Shift;
    If MenuItemX[K] >= 0 Then
    Begin
      While Length(L) < MenuItemX[K] Do L := L + ' ';
      L := L + Names[K];
    End
    Else If MenuItemX[K] + MenuItemW[K] > 0 Then
    Begin
      L := Copy(Names[K], 1 - MenuItemX[K], 255);
      MenuItemW[K] := MenuItemW[K] + MenuItemX[K];
      MenuItemX[K] := 0;
    End
    Else MenuItemW[K] := 0;
  End;
  MenuItemN := N;
  PanelLine2 := Copy(L, 1, ScrW);
End;

{ menu choisi parmi N articles ; rend l'indice, -1 (Echap) }
Function ChooseMenu(Var Names, Descs : Array Of String; N, Sel : LongInt) : LongInt;
Var K, I, SaveMode : LongInt; Ch : Char;
Begin
  ChooseMenu := -1;
  If N <= 0 Then Exit;
  If (Sel < 0) Or (Sel >= N) Then Sel := 0;
  SaveMode := Mode;
  Repeat
    Mode := mdMenu;
    MenuLayout(Names, N, Sel);
    MenuSelIdx := Sel;
    MenuDrawn := True;
    PanelLine3 := Descs[Sel];
    PanelCurX := -1;
    K := GetKey;
    If Quit Then Break;
    Case K Of
      kRight, Ord(' ') : Sel := (Sel + 1) Mod N;
      kLeft, kBS : If Sel = 0 Then Sel := N - 1 Else Dec(Sel);
      kHome : Sel := 0;
      kEnd : Sel := N - 1;
      kEnter :
        Begin
          ChooseMenu := Sel;
          Break;
        End;
      kEsc, kMouseR : Break;
      kBreak :
        Begin
          MenuBreak := True;
          Break;
        End;
      kMouse :
        If MouY = 1 Then
        Begin
          For I := 0 To N - 1 Do
            If (MenuItemW[I] > 0) And (MouX >= MenuItemX[I]) And (MouX < MenuItemX[I] + MenuItemW[I]) Then
            Begin
              ChooseMenu := I;
              MenuDrawn := False;
              Mode := SaveMode;
              PanelLine3 := '';
              Exit;
            End;
        End
        Else If MouY > 2 Then
        Begin
          { clic hors du menu : comme Echap }
          Break;
        End;
    Else
      If (K > 32) And (K < 256) Then
      Begin
        Ch := UpCh(Chr(K));
        For I := 0 To N - 1 Do
          If (Names[I] <> '') And (UpCh(Names[I][1]) = Ch) Then
          Begin
            ChooseMenu := I;
            MenuDrawn := False;
            Mode := SaveMode;
            PanelLine3 := '';
            Exit;
          End;
        Beep;
      End;
    End;
  Until False;
  MenuDrawn := False;
  PanelLine3 := '';
  Mode := SaveMode;
End;

{ menu dynamique (DynName, DynDesc) }
Function DynMenu(Sel : LongInt) : LongInt;
Var Nm, Ds : Array[0..MaxDyn - 1] Of String; K : LongInt;
Begin
  For K := 0 To DynN - 1 Do
  Begin
    Nm[K] := DynName[K]; Ds[K] := DynDesc[K];
  End;
  DynMenu := ChooseMenu(Nm, Ds, DynN, Sel);
End;

Procedure DynClear;
Begin
  DynN := 0;
End;

Procedure DynAdd(N, D : String);
Begin
  If DynN >= MaxDyn Then Exit;
  DynName[DynN] := N; DynDesc[DynN] := D;
  Inc(DynN);
End;

Function NoYes(DescNo, DescYes : String) : Boolean;
Begin
  DynClear;
  DynAdd('Non', DescNo);
  DynAdd('Oui', DescYes);
  NoYes := DynMenu(0) = 1;
End;

{ articles d'un noeud de l'arbre des menus }
Function MenuChildren(N : LongInt; Var Idx : Array Of LongInt) : LongInt;
Var K, C : LongInt;
Begin
  C := 0;
  K := MFirst[N];
  While (K >= 0) And (C < 32) Do
  Begin
    Idx[C] := K;
    Inc(C);
    K := MNext[K];
  End;
  MenuChildren := C;
End;

Function DoCommand(Cmd : LongInt) : LongInt; Forward;

{ arbre des menus a partir du noeud Start }
Procedure RunMenu(Start : LongInt);
Var N, Cnt, K, I, Sel, Res, Sub : LongInt; Idx : Array[0..31] Of LongInt;
    Nm, Ds : Array[0..31] Of String; SubIdx : Array[0..31] Of LongInt; L3 : String;
    SelOf : Array[0..MaxMenu - 1] Of Byte;
Begin
  MenuBreak := False;
  N := Start;
  For K := 0 To MCount - 1 Do SelOf[K] := 0;
  Repeat
    If MenuBreak Or Quit Then Break;
    Cnt := MenuChildren(N, Idx);
    If Cnt = 0 Then Break;
    For K := 0 To Cnt - 1 Do
    Begin
      Nm[K] := MName[Idx[K]];
      { ligne 3 : la legende, ou la liste du sous-menu }
      If MDesc[Idx[K]] <> '' Then Ds[K] := MDesc[Idx[K]]
      Else
      Begin
        Sub := MenuChildren(Idx[K], SubIdx);
        L3 := '';
        For I := 0 To Sub - 1 Do
          If Length(L3) + Length(MName[SubIdx[I]]) + 1 < ScrW Then L3 := L3 + MName[SubIdx[I]] + ' ';
        Ds[K] := L3;
      End;
    End;
    Sel := ChooseMenu(Nm, Ds, Cnt, SelOf[N]);
    If MenuBreak Or Quit Then Break;
    If Sel < 0 Then
    Begin
      If N = Start Then Break;
      N := MParent[N];
      Continue;
    End;
    SelOf[N] := Sel;
    K := Idx[Sel];
    If MFirst[K] >= 0 Then
    Begin
      If MCmd[K] <> 0 Then
      Begin
        { action avant le sous-menu (ex. Imprimante : ouvre l'impression) }
        Res := DoCommand(MCmd[K]);
        If Res = rReady Then Break;
      End;
      N := K;
      Continue;
    End;
    Res := DoCommand(MCmd[K]);
    If MenuBreak Or Quit Then Break;
    Case Res Of
      rReady : Break;
      rUp :
        Begin
          If N = Start Then Break;
          N := MParent[N];
        End;
    End;
  Until False;
  MenuDrawn := False;
  PanelLine2 := ''; PanelLine3 := '';
  PanelCurX := -1;
  Mode := mdReady;
End;

{ ---- saisie d'une cellule ---- }

Function CanWrite(C, R : LongInt) : Boolean;
Var P : PCell;
Begin
  CanWrite := True;
  If Not GlobProt Then Exit;
  P := GetCell(C, R);
  If (P = Nil) Or ((P^.Fmt And $80) <> 0) Then CanWrite := False;
End;

{ range S dans la cellule (C, R) ; rend 0, ou la position d'une erreur
  dans une formule, ou -1 (cellule protegee) }
Function StoreEntry(C, R : LongInt; S : String; AsValue : Boolean) : LongInt;
Var D : Double; T : String; E : LongInt; P : PCell; Code : Array[0..MaxCode + 15] Of Byte; N : LongInt;
Begin
  StoreEntry := 0;
  If Not CanWrite(C, R) Then
  Begin
    StoreEntry := -1;
    Exit;
  End;
  If AsValue Then
  Begin
    T := Trim(S);
    If (T <> '') And (T[1] = '=') Then Delete(T, 1, 1);
    If ParseNum(T, D) Then
    Begin
      SetNumber(C, R, D);
      Changed;
      Exit;
    End;
    If (Length(T) > 1) And (T[Length(T)] = '%') And ParseNum(Copy(T, 1, Length(T) - 1), D) Then
    Begin
      SetNumber(C, R, D / 100.0);
      Changed;
      Exit;
    End;
    E := CompileFormula(T, C, R);
    If E <> 0 Then
    Begin
      StoreEntry := E;
      If (S <> '') And (Trim(S)[1] = '=') Then StoreEntry := E + 1;
      Exit;
    End;
    N := CLen;
    Move(CBuf, Code, N);
    SetFormula(C, R, Code, N);
    P := GetCell(C, R);
    If P <> Nil Then P^.State := 0;
    Changed;
    If Not RecalcAuto Then
    Begin
      { en recalcul manuel, la nouvelle formule est calculee tout de suite }
      InRecalc := True;
      If P <> Nil Then P^.State := 0;
      CalcCell(C, R);
      InRecalc := False;
    End;
  End
  Else
  Begin
    If (S = '') Or Not (S[1] In ['''', '"', '^', '\', '|']) Then S := GlobLabel + S;
    SetLabel(C, R, S);
    Changed;
  End;
End;

Function IsValueStart(Var S : String) : Boolean;
Begin
  IsValueStart := (S <> '') And (S[1] In ['0'..'9', '+', '-', '.', '(', '@', '#', '$']);
End;

Function IsPointPos(Var S : String; P : LongInt) : Boolean;
Begin
  IsPointPos := False;
  If P <> Length(S) Then Exit;
  If P = 0 Then Exit;
  IsPointPos := S[P] In ['+', '-', '*', '/', '^', '(', ',', ';', '=', '<', '>', '&', '#', '.'];
End;

{ bascule absolu / relatif de la reference avant la position P (F4) }
Procedure ToggleAbs(Var S : String; Var P : LongInt);
Var Q, E, C, R, Pq : LongInt; AC, AR : Boolean; T, N : String;
Begin
  Q := P;
  While (Q > 0) And (IsLetter(S[Q]) Or IsDigit(S[Q]) Or (S[Q] = '$')) Do Dec(Q);
  T := Copy(S, Q + 1, P - Q);
  Pq := 1;
  If Not ParseAddr(T, Pq, C, R, AC, AR) Or (Pq <= Length(T)) Then Exit;
  { relatif -> absolu -> ligne absolue -> colonne absolue -> relatif }
  If Not AC And Not AR Then N := RefText(C, R, True, True)
  Else If AC And AR Then N := RefText(C, R, False, True)
  Else If AR Then N := RefText(C, R, True, False)
  Else N := RefText(C, R, False, False);
  Delete(S, Q + 1, P - Q);
  Insert(N, S, Q + 1);
  P := Q + Length(N);
  E := 0;
End;

{ POINT pendant la saisie d'une formule ; rend la touche qui termine
  (kEnter : la formule est a ranger ; 0 : retour a la saisie) }
Function FormulaPoint(K : LongInt) : LongInt;
Var Base, T : String; Anch : Boolean; AncC, AncR, AbsK, SaveMode, Pn : LongInt;

  Function RefStr(C, R : LongInt) : String;
  Begin
    Case AbsK Of
      1 : RefStr := RefText(C, R, True, True);
      2 : RefStr := RefText(C, R, False, True);
      3 : RefStr := RefText(C, R, True, False);
    Else
      RefStr := RefText(C, R, False, False);
    End;
  End;

  Function Cur : String;
  Begin
    If Anch Then Cur := RefStr(AncC, AncR) + '..' + RefStr(CurC, CurR)
    Else Cur := RefStr(CurC, CurR);
  End;

Begin
  Base := InBuf;
  Anch := False; AbsK := 0;
  AncC := CurC; AncR := CurR;
  SaveMode := Mode;
  FormulaPoint := 0;
  If K <> kNone Then MoveKey(K);
  Repeat
    Mode := mdPoint;
    HiOn := Anch;
    HiC1 := AncC; HiR1 := AncR; HiC2 := CurC; HiR2 := CurR;
    InBuf := Base + Cur;
    PanelLine2 := InBuf; PanelCurX := Length(InBuf);
    K := GetKey;
    If Quit Then Break;
    If MoveKey(K) Then Continue;
    Case K Of
      Ord('.') :
        If Not Anch Then
        Begin
          Anch := True; AncC := CurC; AncR := CurR;
        End;
      kF4 : AbsK := (AbsK + 1) Mod 4;
      kEsc, kMouseR :
        If Anch Then Anch := False
        Else
        Begin
          InBuf := Base;
          Break;
        End;
      kBS :
        Begin
          InBuf := Base;
          Break;
        End;
      kEnter :
        Begin
          InBuf := Base + Cur;
          FormulaPoint := kEnter;
          Break;
        End;
      kF3 :
        Begin
          LoadNameItems;
          Pn := FullList('Noms de champs', NNames, NameItems);
          If Pn >= 0 Then
          Begin
            InBuf := Base + NmName[Pn];
            Break;
          End;
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        InBuf := Base + Cur + Chr(K);
        Break;
      End;
    End;
  Until False;
  HiOn := False;
  CurC := EntryC; CurR := EntryR;
  Mode := SaveMode;
End;

{ saisie dans la cellule actuelle ; Kind : mdValue, mdLabel ou mdEdit.
  Rend la touche de deplacement qui a termine la saisie (ou kNone) }
Function EntryLoop(Kind : LongInt; Init : String; IsValue : Boolean) : LongInt;
Var K, E, R2 : LongInt; Done : Boolean; V : TVal; P : PCell;
Begin
  EntryLoop := kNone;
  EntryC := CurC; EntryR := CurR;
  InBuf := Init; InPos := Length(InBuf);
  Mode := Kind;
  Done := False;
  Repeat
    PanelLine2 := InBuf;
    PanelCurX := InPos;
    MenuDrawn := False;
    K := GetKey;
    If Quit Then Break;
    Case K Of
      kEnter :
        Begin
          E := StoreEntry(EntryC, EntryR, InBuf, IsValueStart(InBuf));
          If E = 0 Then Done := True
          Else If E < 0 Then
          Begin
            ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
            Done := True;
          End
          Else
          Begin
            Beep;
            If TestMode Or ConsoleOut Then
            Begin
              Log('  [erreur de syntaxe] ' + InBuf);
              Done := True;
            End
            Else
            Begin
              Mode := mdEdit;
              InPos := MinI(Length(InBuf), MaxI(0, E - 1));
            End;
          End;
        End;
      kEsc, kMouseR :
        If (InBuf <> '') And (Mode = mdEdit) Then
        Begin
          InBuf := ''; InPos := 0;
        End
        Else Done := True;
      kBreak : Done := True;
      kBS :
        If InPos > 0 Then
        Begin
          Delete(InBuf, InPos, 1);
          Dec(InPos);
          If (InBuf = '') And (Mode <> mdEdit) Then Done := True;
        End;
      kDel : If (Mode = mdEdit) And (InPos < Length(InBuf)) Then Delete(InBuf, InPos + 1, 1);
      kIns : InsMode := Not InsMode;
      kF2 :
        If Mode <> mdEdit Then Mode := mdEdit
        Else If IsValueStart(InBuf) Then Mode := mdValue
        Else Mode := mdLabel;
      kF3 :
        If IsValueStart(InBuf) Then
        Begin
          LoadNameItems;
          E := FullList('Noms de champs', NNames, NameItems);
          If E >= 0 Then
          Begin
            Insert(NmName[E], InBuf, InPos + 1);
            InPos := InPos + Length(NmName[E]);
          End;
        End;
      kF4 : If IsValueStart(InBuf) Then ToggleAbs(InBuf, InPos);
      kF9 :
        If IsValueStart(InBuf) Then
        Begin
          { la formule est remplacee par sa valeur }
          If EvalText(InBuf, EntryC, EntryR, V) Then
          Begin
            If V.K = vNum Then InBuf := NumShort(V.N)
            Else If V.K = vStr Then InBuf := '+"' + V.S + '"';
            InPos := Length(InBuf);
          End;
        End;
      kLeft, kRight, kHome, kEnd :
        If Mode = mdEdit Then
          Case K Of
            kLeft : If InPos > 0 Then Dec(InPos);
            kRight : If InPos < Length(InBuf) Then Inc(InPos);
            kHome : InPos := 0;
            kEnd : InPos := Length(InBuf);
          End
        Else If IsValueStart(InBuf) And IsPointPos(InBuf, InPos) And (K <> kEnd) Then
        Begin
          E := FormulaPoint(K);
          InPos := Length(InBuf);
          If E = kEnter Then QKey(kEnter);
        End
        Else
        Begin
          E := StoreEntry(EntryC, EntryR, InBuf, IsValueStart(InBuf));
          If E = 0 Then
          Begin
            EntryLoop := K;
            Done := True;
          End
          Else If E < 0 Then
          Begin
            ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
            Done := True;
          End
          Else
          Begin
            Beep;
            Mode := mdEdit;
            InPos := MinI(Length(InBuf), MaxI(0, E - 1));
          End;
        End;
      kUp, kDown, kPgUp, kPgDn, kTab, kShTab, kCtLeft, kCtRight :
        If IsValueStart(InBuf) And IsPointPos(InBuf, InPos) And (Mode <> mdEdit) Then
        Begin
          E := FormulaPoint(K);
          InPos := Length(InBuf);
          If E = kEnter Then QKey(kEnter);
        End
        Else
        Begin
          E := StoreEntry(EntryC, EntryR, InBuf, IsValueStart(InBuf));
          If E = 0 Then
          Begin
            EntryLoop := K;
            Done := True;
          End
          Else If E < 0 Then
          Begin
            ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
            Done := True;
          End
          Else
          Begin
            Beep;
            If TestMode Or ConsoleOut Then Done := True;
            Mode := mdEdit;
            InPos := MinI(Length(InBuf), MaxI(0, E - 1));
          End;
        End;
      kMouse :
        If MouY = 1 Then InPos := MinI(Length(InBuf), MouX)
        Else If IsValueStart(InBuf) And IsPointPos(InBuf, InPos) And (MouseCell(MouX, MouY, R2, E) >= 0) Then
        Begin
          E := FormulaPoint(kMouse);
          InPos := Length(InBuf);
          If E = kEnter Then QKey(kEnter);
        End;
    Else
      If (K >= 32) And (K < 256) And (Length(InBuf) < 240) Then
      Begin
        If (Mode = mdEdit) And Not InsMode And (InPos < Length(InBuf)) Then
        Begin
          InBuf[InPos + 1] := Chr(K);
          Inc(InPos);
        End
        Else
        Begin
          Insert(Chr(K), InBuf, InPos + 1);
          Inc(InPos);
        End;
      End;
    End;
  Until Done;
  PanelLine2 := ''; PanelCurX := -1;
  CurC := EntryC; CurR := EntryR;
  Mode := mdReady;
  P := Nil;
  If P <> Nil Then Exit;
End;

{ F2 : modifier la cellule actuelle }
Function EditCell : LongInt;
Var P : PCell; S : String; IsV : Boolean;
Begin
  P := GetCell(CurC, CurR);
  S := '';
  IsV := False;
  If P <> Nil Then
    Case P^.Kind Of
      ckLabel : S := CellTxt(P);
      ckNumber :
        Begin
          S := NumShort(P^.Num); IsV := True;
        End;
      ckFormula :
        Begin
          S := FormulaText(P, CurC, CurR); IsV := True;
        End;
    End;
  If (S = '') And (P = Nil) Then IsV := False;
  EditCell := EntryLoop(mdEdit, S, IsV);
End;

{ ==================================================================== }
{ Partie 9 - Commandes de la feuille et des champs : Feuille, Champ,   }
{            Recopie, Deplace                                          }
{ ==================================================================== }

Type
  TPCellArr = Array[0..1048575] Of PCell;
  PPCellArr = ^TPCellArr;
  { demande 335 : tableaux de travail sur le tas (GetMem) plutot que des
    tableaux dynamiques ; sans type gere dans le programme, OS2PC n'efface
    plus les variables locales de chaque routine (REP STOSB par EDI) et
    peut garder des variables en registres (ESI, EDI, EBX) }
  TLongArr = Array[0..1048575] Of LongInt;
  PLongArr = ^TLongArr;
  TDblArr = Array[0..1048575] Of Double;
  PDblArr = ^TDblArr;

{ N octets mis a zero (comme SetLength) ; liberes par ZFree(P, N) }
Function ZAlloc(N : LongInt) : Pointer;
Var P : Pointer;
Begin
  If N < 8 Then N := 8;
  GetMem(P, N);
  FillChar(P^, N, 0);
  ZAlloc := P;
End;

Procedure ZFree(P : Pointer; N : LongInt);
Begin
  If N < 8 Then N := 8;
  FreeMem(P, N);
End;

Procedure ResetPrint;
Begin
  PrnHeader := ''; PrnFooter := ''; PrnSetup := '';
  PrnLeft := 4; PrnRight := 76; PrnTop := 2; PrnBottom := 2; PrnPageLen := 66;
  PrnFormulas := False; PrnUnformatted := False;
End;

Procedure ResetGraph(Var G : TGraph);
Var K : LongInt;
Begin
  FillChar(G, SizeOf(G), 0);
  G.GType := 0;
  For K := 0 To 6 Do NoRng(G.R[K]);
  For K := 1 To 6 Do
  Begin
    NoRng(G.L[K]);
    G.LineFmt[K] := 2;
    G.LabPos[K] := 0;
    G.Legend[K] := '';
  End;
  For K := 0 To 3 Do G.Title[K] := '';
  G.Grid := 0; G.Color := False;
  G.YAuto := True; G.XAuto := True;
  G.YLow := 0; G.YHigh := 0; G.XLow := 0; G.XHigh := 0;
  G.YFmt := $71; G.XFmt := $71;
  G.Skip := 1;
End;

{ efface la feuille et remet les reglages de la feuille par defaut }
Procedure ResetSheet;
Var K : LongInt;
Begin
  ClearRows;
  For K := 0 To MaxC - 1 Do
  Begin
    ColW[K] := 0;
    ColHide[K] := False;
  End;
  NNames := 0;
  For K := 0 To MaxStored - 1 Do NoRng(SR[K]);
  DefColW := 9;
  GlobFmt := $71;
  GlobLabel := '''';
  GlobZero := False;
  GlobProt := False;
  RecalcAuto := True;
  RecalcOrder := 0;
  IterCount := 1;
  NeedCalc := False;
  CircFound := False;
  CurC := 0; CurR := 0;
  For K := 0 To 1 Do
  Begin
    PaneTop[K] := 0; PaneLeft[K] := 0; PaneCurC[K] := 0; PaneCurR[K] := 0;
  End;
  ActPane := 0; SplitKind := 0; SplitPos := 0; SyncScroll := True;
  TitleKind := 0; TitleR0 := 0; TitleRN := 0; TitleC0 := 0; TitleCN := 0;
  ResetPrint;
  ResetGraph(Gr);
  NGraphs := 0;
  FillStart := 0; FillStep := 1; FillStop := 8191;
  Key1Desc := False; Key2Desc := False;
  LastQuery := 0; LastTable := 0;
  SearchStr := ''; ReplStr := '';
  FileName := '';
  Modified := False;
End;

{ ---- recriture des formules apres Insere, Detruit, Deplace ---- }

{ nouvelle place d'une cellule ; faux si elle disparait }
Function NewPlace(C, R : LongInt; Var NC, NR : LongInt) : Boolean;
Begin
  NC := C; NR := R;
  NewPlace := True;
  Case TfKind Of
    tfInsRows : If R >= TfA Then NR := R + TfN;
    tfDelRows :
      If (R >= TfA) And (R < TfA + TfN) Then NewPlace := False
      Else If R >= TfA + TfN Then NR := R - TfN;
    tfInsCols : If C >= TfA Then NC := C + TfN;
    tfDelCols :
      If (C >= TfA) And (C < TfA + TfN) Then NewPlace := False
      Else If C >= TfA + TfN Then NC := C - TfN;
    tfMove :
      If InRng(TfSrc, C, R) Then
      Begin
        NC := C + TfDC; NR := R + TfDR;
      End
      Else If InRng(TfDst, C, R) Then NewPlace := False;
  End;
  If (NC < 0) Or (NC >= MaxC) Or (NR < 0) Or (NR >= MaxR) Then NewPlace := False;
End;

Procedure RewriteFormulas;
Var R, C, NC, NR : LongInt; P : PCell;
Begin
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If (P <> Nil) And (P^.Kind = ckFormula) And (P^.Code <> Nil) Then
          If NewPlace(C, R, NC, NR) Then
          Begin
            TfCode(P^.Code^, P^.CodeLen, C, R, NC, NR);
            If CLen > 0 Then SetCellCode(P, CBuf, CLen);
          End;
      End;
End;

{ une plage gardee ou nommee apres Insere ou Detruit (retrecie) }
Procedure AdjustRng(Var X : TRng);
Var A, B, N : LongInt;
Begin
  If Not RngOk(X) Then Exit;
  N := TfN; A := TfA; B := TfA + TfN;
  Case TfKind Of
    tfInsRows :
      Begin
        If X.R1 >= A Then X.R1 := MinI(MaxR - 1, X.R1 + N);
        If X.R2 >= A Then X.R2 := MinI(MaxR - 1, X.R2 + N);
      End;
    tfInsCols :
      Begin
        If X.C1 >= A Then X.C1 := MinI(MaxC - 1, X.C1 + N);
        If X.C2 >= A Then X.C2 := MinI(MaxC - 1, X.C2 + N);
      End;
    tfDelRows :
      Begin
        If X.R1 >= B Then X.R1 := X.R1 - N Else If X.R1 >= A Then X.R1 := A;
        If X.R2 >= B Then X.R2 := X.R2 - N Else If X.R2 >= A Then X.R2 := A - 1;
        If X.R2 < X.R1 Then NoRng(X);
      End;
    tfDelCols :
      Begin
        If X.C1 >= B Then X.C1 := X.C1 - N Else If X.C1 >= A Then X.C1 := A;
        If X.C2 >= B Then X.C2 := X.C2 - N Else If X.C2 >= A Then X.C2 := A - 1;
        If X.C2 < X.C1 Then NoRng(X);
      End;
    tfMove :
      If InRng(TfSrc, X.C1, X.R1) And InRng(TfSrc, X.C2, X.R2) Then
      Begin
        X.C1 := X.C1 + TfDC; X.C2 := X.C2 + TfDC;
        X.R1 := X.R1 + TfDR; X.R2 := X.R2 + TfDR;
      End;
  End;
End;

Procedure AdjustAllRanges;
Var K, J : LongInt;
Begin
  For K := 0 To MaxStored - 1 Do AdjustRng(SR[K]);
  K := 0;
  While K < NNames Do
  Begin
    AdjustRng(NmR[K]);
    If Not RngOk(NmR[K]) Then DelName(K) Else Inc(K);
  End;
  For K := 0 To 6 Do AdjustRng(Gr.R[K]);
  For K := 1 To 6 Do AdjustRng(Gr.L[K]);
  For J := 0 To NGraphs - 1 Do
  Begin
    For K := 0 To 6 Do AdjustRng(GrSaved[J].R[K]);
    For K := 1 To 6 Do AdjustRng(GrSaved[J].L[K]);
  End;
End;

Procedure InsertRows(A, N : LongInt);
Var R, C : LongInt;
Begin
  If (N <= 0) Or (A < 0) Or (A >= MaxR) Then Exit;
  TfKind := tfInsRows; TfA := A; TfN := N;
  RewriteFormulas;
  AdjustAllRanges;
  For R := MaxR - N To MaxR - 1 Do
    If Rows[R] <> Nil Then
    Begin
      For C := 0 To MaxC - 1 Do DisposeCell(Rows[R]^[C]);
      FreeMem(Rows[R], SizeOf(TRowArr));
      Rows[R] := Nil;
    End;
  For R := MaxR - 1 DownTo A + N Do Rows[R] := Rows[R - N];
  For R := A To MinI(MaxR - 1, A + N - 1) Do Rows[R] := Nil;
  Changed;
End;

Procedure DeleteRows(A, N : LongInt);
Var R, C : LongInt;
Begin
  If (N <= 0) Or (A < 0) Or (A >= MaxR) Then Exit;
  If A + N > MaxR Then N := MaxR - A;
  TfKind := tfDelRows; TfA := A; TfN := N;
  RewriteFormulas;
  AdjustAllRanges;
  For R := A To A + N - 1 Do
    If Rows[R] <> Nil Then
    Begin
      For C := 0 To MaxC - 1 Do DisposeCell(Rows[R]^[C]);
      FreeMem(Rows[R], SizeOf(TRowArr));
      Rows[R] := Nil;
    End;
  For R := A To MaxR - 1 - N Do Rows[R] := Rows[R + N];
  For R := MaxR - N To MaxR - 1 Do Rows[R] := Nil;
  Changed;
End;

Procedure InsertCols(A, N : LongInt);
Var R, C : LongInt;
Begin
  If (N <= 0) Or (A < 0) Or (A >= MaxC) Then Exit;
  TfKind := tfInsCols; TfA := A; TfN := N;
  RewriteFormulas;
  AdjustAllRanges;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
    Begin
      For C := MaxC - N To MaxC - 1 Do DisposeCell(Rows[R]^[C]);
      For C := MaxC - 1 DownTo A + N Do Rows[R]^[C] := Rows[R]^[C - N];
      For C := A To MinI(MaxC - 1, A + N - 1) Do Rows[R]^[C] := Nil;
    End;
  For C := MaxC - 1 DownTo A + N Do
  Begin
    ColW[C] := ColW[C - N]; ColHide[C] := ColHide[C - N];
  End;
  For C := A To MinI(MaxC - 1, A + N - 1) Do
  Begin
    ColW[C] := 0; ColHide[C] := False;
  End;
  Changed;
End;

Procedure DeleteCols(A, N : LongInt);
Var R, C : LongInt;
Begin
  If (N <= 0) Or (A < 0) Or (A >= MaxC) Then Exit;
  If A + N > MaxC Then N := MaxC - A;
  TfKind := tfDelCols; TfA := A; TfN := N;
  RewriteFormulas;
  AdjustAllRanges;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
    Begin
      For C := A To A + N - 1 Do DisposeCell(Rows[R]^[C]);
      For C := A To MaxC - 1 - N Do Rows[R]^[C] := Rows[R]^[C + N];
      For C := MaxC - N To MaxC - 1 Do Rows[R]^[C] := Nil;
    End;
  For C := A To MaxC - 1 - N Do
  Begin
    ColW[C] := ColW[C + N]; ColHide[C] := ColHide[C + N];
  End;
  For C := MaxC - N To MaxC - 1 Do
  Begin
    ColW[C] := 0; ColHide[C] := False;
  End;
  Changed;
End;

{ ---- Recopie et Deplace ---- }

Function RangeProtected(Var X : TRng) : Boolean;
Var R, C : LongInt;
Begin
  RangeProtected := False;
  If Not GlobProt Then Exit;
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
      If Not CanWrite(C, R) Then
      Begin
        RangeProtected := True;
        Exit;
      End;
End;

{ recopie Src sur la cible T (coin, ou plage de repetition) }
Function CopyRange(Var Src, T : TRng) : Boolean;
Var SW, SH, RX, RY, I, J, X, Y, TC, TR, N : LongInt; Snap : PPCellArr; Chk : TRng; P : PCell;
Begin
  CopyRange := False;
  SW := Src.C2 - Src.C1 + 1; SH := Src.R2 - Src.R1 + 1;
  If SW = 1 Then RX := T.C2 - T.C1 + 1 Else RX := 1;
  If SH = 1 Then RY := T.R2 - T.R1 + 1 Else RY := 1;
  N := SW * SH;
  If N > 1048575 Then
  Begin
    ErrorMsg('Champ trop grand');
    Exit;
  End;
  SetRng(Chk, T.C1, T.R1, MinI(MaxC - 1, T.C1 + SW * RX - 1), MinI(MaxR - 1, T.R1 + SH * RY - 1));
  If RangeProtected(Chk) Then
  Begin
    ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
    Exit;
  End;
  GetMem(Snap, N * SizeOf(PCell));
  For J := 0 To SH - 1 Do
    For I := 0 To SW - 1 Do
      Snap^[J * SW + I] := CloneCell(GetCell(Src.C1 + I, Src.R1 + J));
  For Y := 0 To RY - 1 Do
    For X := 0 To RX - 1 Do
      For J := 0 To SH - 1 Do
        For I := 0 To SW - 1 Do
        Begin
          TC := T.C1 + X * SW + I; TR := T.R1 + Y * SH + J;
          If (TC >= MaxC) Or (TR >= MaxR) Then Continue;
          P := CloneCell(Snap^[J * SW + I]);
          If P <> Nil Then P^.State := 0;
          PlaceCell(TC, TR, P);
        End;
  For I := 0 To N - 1 Do DisposeCell(Snap^[I]);
  FreeMem(Snap, N * SizeOf(PCell));
  Changed;
  CopyRange := True;
End;

Function MoveRange(Var Src : TRng; TC, TR : LongInt) : Boolean;
Var SW, SH, I, J, N : LongInt; Snap : PPCellArr; Chk : TRng;
Begin
  MoveRange := False;
  SW := Src.C2 - Src.C1 + 1; SH := Src.R2 - Src.R1 + 1;
  If (TC + SW > MaxC) Or (TR + SH > MaxR) Then
  Begin
    ErrorMsg('La cible d' + #130 + 'passe les limites de la feuille');
    Exit;
  End;
  SetRng(Chk, TC, TR, TC + SW - 1, TR + SH - 1);
  If RangeProtected(Chk) Or RangeProtected(Src) Then
  Begin
    ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
    Exit;
  End;
  N := SW * SH;
  If N > 1048575 Then
  Begin
    ErrorMsg('Champ trop grand');
    Exit;
  End;
  TfKind := tfMove; TfSrc := Src; TfDst := Chk;
  TfDC := TC - Src.C1; TfDR := TR - Src.R1;
  RewriteFormulas;
  AdjustAllRanges;
  GetMem(Snap, N * SizeOf(PCell));
  For J := 0 To SH - 1 Do
    For I := 0 To SW - 1 Do
      Snap^[J * SW + I] := TakeCell(Src.C1 + I, Src.R1 + J);
  For J := 0 To SH - 1 Do
    For I := 0 To SW - 1 Do
      PlaceCell(TC + I, TR + J, Snap^[J * SW + I]);
  FreeMem(Snap, N * SizeOf(PCell));
  Changed;
  MoveRange := True;
End;

{ ---- formats ---- }

Function AskDecimals(Var D : LongInt) : Boolean;
Begin
  AskDecimals := AskInt('Entrez le nombre de d' + #130 + 'cimales (0..15) : ', D, 0, 15);
End;

{ choix d'un format (menu Format) ; AllowReset : article RAZ }
Function AskFormat(Var F : Byte; AllowReset : Boolean) : Boolean;
Var K, D : LongInt;
Begin
  AskFormat := False;
  DynClear;
  DynAdd('Fixe', 'Nombre fixe de d' + #130 + 'cimales (x.xx)');
  DynAdd('Scientifique', 'Notation exponentielle (x.xxE+xx)');
  DynAdd('Mon' + #130 + 'taire', 'Symbole mon' + #130 + 'taire, s' + #130 + 'parateurs, n' + #130 + 'gatifs entre parenth' + #138 + 'ses');
  DynAdd(',', 'S' + #130 + 'parateurs de milliers, n' + #130 + 'gatifs entre parenth' + #138 + 'ses (x,xxx.xx)');
  DynAdd('G' + #130 + 'n' + #130 + 'ral', 'Format standard (x.xx ou x.xxE+xx)');
  DynAdd('+/-', 'Histogramme horizontal (+++ ou ---)');
  DynAdd('Pourcent', 'Pourcentage (x.xx%)');
  DynAdd('Date', 'Format de date ou d''heure');
  DynAdd('Texte', 'Montre les formules et non leur valeur');
  DynAdd('Cach' + #130, 'Ne montre pas le contenu des cellules');
  If AllowReset Then DynAdd('RAZ', 'Format global de la feuille');
  K := DynMenu(0);
  If K < 0 Then Exit;
  D := 2;
  Case K Of
    0, 1, 2, 3, 6 :
      Begin
        If Not AskDecimals(D) Then Exit;
        Case K Of
          0 : F := (fmFixed Shl 4) Or D;
          1 : F := (fmSci Shl 4) Or D;
          2 : F := (fmCur Shl 4) Or D;
          3 : F := (fmComma Shl 4) Or D;
        Else
          F := (fmPct Shl 4) Or D;
        End;
      End;
    4 : F := $70 Or fsGeneral;
    5 : F := $70 Or fsPlusMinus;
    7 :
      Begin
        DynClear;
        DynAdd('1', '(JJ-MMM-AA)');
        DynAdd('2', '(JJ-MMM)');
        DynAdd('3', '(MMM-AA)');
        DynAdd('4', '(Date internationale longue)');
        DynAdd('5', '(Date internationale courte)');
        DynAdd('Heure', 'Format d''heure');
        K := DynMenu(0);
        Case K Of
          0 : F := $70 Or fsD1;
          1 : F := $70 Or fsD2;
          2 : F := $70 Or fsD3;
          3 : F := $70 Or fsD4;
          4 : F := $70 Or fsD5;
          5 :
            Begin
              DynClear;
              DynAdd('1', '(HH:MM:SS AM/PM)');
              DynAdd('2', '(HH:MM AM/PM)');
              DynAdd('3', '(Heure internationale longue)');
              DynAdd('4', '(Heure internationale courte)');
              K := DynMenu(0);
              Case K Of
                0 : F := $70 Or fsD6;
                1 : F := $70 Or fsD7;
                2 : F := $70 Or fsD8;
                3 : F := $70 Or fsD9;
              Else
                Exit;
              End;
            End;
        Else
          Exit;
        End;
      End;
    8 : F := $70 Or fsText;
    9 : F := $70 Or fsHidden;
    10 : F := $7F;
  End;
  AskFormat := True;
End;

Procedure FormatRange(Var X : TRng; F : Byte);
Var R, C : LongInt; P : PCell;
Begin
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
    Begin
      P := GetCell(C, R);
      If (P = Nil) And ((F And $7F) = $7F) Then Continue;
      P := PutCell(C, R);
      If P = Nil Then Continue;
      P^.Fmt := (P^.Fmt And $80) Or (F And $7F);
      If (P^.Kind = ckBlank) And (P^.Fmt = FmtDefault) Then DelCell(C, R);
    End;
  Modified := True;
End;

Procedure ProtectRange(Var X : TRng; Prot : Boolean);
Var R, C : LongInt; P : PCell;
Begin
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
    Begin
      P := GetCell(C, R);
      If (P = Nil) And Prot Then Continue;
      P := PutCell(C, R);
      If P = Nil Then Continue;
      If Prot Then P^.Fmt := P^.Fmt Or $80 Else P^.Fmt := P^.Fmt And $7F;
      If (P^.Kind = ckBlank) And (P^.Fmt = FmtDefault) Then DelCell(C, R);
    End;
  Modified := True;
End;

Procedure AlignRange(Var X : TRng; Pre : Char);
Var R, C : LongInt; P : PCell; S : String;
Begin
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
    Begin
      P := GetCell(C, R);
      If (P <> Nil) And (P^.Kind = ckLabel) Then
      Begin
        S := CellTxt(P);
        If (S <> '') And (S[1] In ['''', '"', '^']) Then
        Begin
          S[1] := Pre;
          SetCellTxt(P, S);
        End;
      End;
    End;
  Modified := True;
End;

Procedure EraseRange(Var X : TRng);
Var R, C : LongInt;
Begin
  For R := X.R1 To X.R2 Do
    If Rows[R] <> Nil Then
      For C := X.C1 To X.C2 Do EraseCell(C, R);
  Changed;
End;

{ valeur d'une cellule rangee comme constante (Valeurs, Transpose) }
Function ValueClone(P : PCell) : PCell;
Var Q : PCell;
Begin
  Q := CloneCell(P);
  If (Q <> Nil) And (Q^.Kind = ckFormula) Then
  Begin
    FreeCode(Q);
    Case Q^.RK Of
      vNum : Q^.Kind := ckNumber;
      vStr :
        Begin
          Q^.Kind := ckLabel;
          SetCellTxt(Q, '''' + CellTxt(Q));
        End;
    Else
      Begin
        { ERR et NA deviennent les formules @ERR et @NA }
        Q^.Kind := ckFormula;
        CBuf[0] := $20;
        If Q^.RK = vNA Then CBuf[0] := $1F;
        CBuf[1] := $03;
        SetCellCode(Q, CBuf, 2);
      End;
    End;
  End;
  ValueClone := Q;
End;

Function ValuesRange(Var Src : TRng; TC, TR : LongInt; Transp : Boolean) : Boolean;
Var SW, SH, I, J, N, X, Y : LongInt; Snap : PPCellArr; Chk : TRng;
Begin
  ValuesRange := False;
  SW := Src.C2 - Src.C1 + 1; SH := Src.R2 - Src.R1 + 1;
  N := SW * SH;
  If N > 1048575 Then Exit;
  If Transp Then SetRng(Chk, TC, TR, MinI(MaxC - 1, TC + SH - 1), MinI(MaxR - 1, TR + SW - 1))
  Else SetRng(Chk, TC, TR, MinI(MaxC - 1, TC + SW - 1), MinI(MaxR - 1, TR + SH - 1));
  If RangeProtected(Chk) Then
  Begin
    ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
    Exit;
  End;
  If NeedCalc Then Recalc;
  GetMem(Snap, N * SizeOf(PCell));
  For J := 0 To SH - 1 Do
    For I := 0 To SW - 1 Do
      Snap^[J * SW + I] := ValueClone(GetCell(Src.C1 + I, Src.R1 + J));
  For J := 0 To SH - 1 Do
    For I := 0 To SW - 1 Do
    Begin
      If Transp Then
      Begin
        X := TC + J; Y := TR + I;
      End
      Else
      Begin
        X := TC + I; Y := TR + J;
      End;
      If (X < MaxC) And (Y < MaxR) Then PlaceCell(X, Y, Snap^[J * SW + I])
      Else DisposeCell(Snap^[J * SW + I]);
    End;
  FreeMem(Snap, N * SizeOf(PCell));
  Changed;
  ValuesRange := True;
End;

{ Champ Justifie : redistribue les libelles d'une colonne en lignes }
Procedure JustifyRange(Var X : TRng; Whole : Boolean);
Var R, R2, C, W, K, Last : LongInt; P : PCell; Words, Line, S : String; Pre : Char; Buf : PStr;
    Lines : Array[0..511] Of String[240]; NL : LongInt; Text : Array[0..2047] Of Char; TL : LongInt;
Begin
  C := X.C1;
  W := 0;
  For K := X.C1 To X.C2 Do W := W + ColWidth(K);
  If W > 240 Then W := 240;
  TL := 0; Pre := '''';
  R := X.R1;
  Last := X.R2;
  If Not Whole Then Last := MaxR - 1;
  R2 := R;
  While R2 <= Last Do
  Begin
    P := GetCell(C, R2);
    If (P = Nil) Or (P^.Kind <> ckLabel) Then Break;
    S := CellTxt(P);
    If R2 = R Then Pre := S[1];
    Delete(S, 1, 1);
    For K := 1 To Length(S) Do
      If TL < 2047 Then
      Begin
        Text[TL] := S[K]; Inc(TL);
      End;
    If TL < 2047 Then
    Begin
      Text[TL] := ' '; Inc(TL);
    End;
    Inc(R2);
  End;
  If R2 = R Then Exit;
  { mots -> lignes }
  NL := 0; Line := ''; Words := '';
  K := 0;
  While K <= TL Do
  Begin
    If (K = TL) Or (Text[K] = ' ') Then
    Begin
      If Words <> '' Then
      Begin
        If Line = '' Then Line := Words
        Else If Length(Line) + 1 + Length(Words) <= W Then Line := Line + ' ' + Words
        Else
        Begin
          If NL < 512 Then
          Begin
            Lines[NL] := Line; Inc(NL);
          End;
          Line := Words;
        End;
        Words := '';
      End;
    End
    Else If Length(Words) < 240 Then Words := Words + Text[K];
    Inc(K);
  End;
  If (Line <> '') And (NL < 512) Then
  Begin
    Lines[NL] := Line; Inc(NL);
  End;
  If Whole And (NL > X.R2 - X.R1 + 1) Then
  Begin
    ErrorMsg('Le champ est trop petit pour le texte');
    Exit;
  End;
  If (Not Whole) And (NL > R2 - R) Then InsertRows(R2, NL - (R2 - R))
  Else If (Not Whole) And (NL < R2 - R) Then DeleteRows(R + NL, (R2 - R) - NL);
  For K := R To MaxI(R2 - 1, R + NL - 1) Do
    If K - R < NL Then SetLabel(C, K, Pre + Lines[K - R])
    Else EraseCell(C, K);
  Buf := Nil;
  If Buf <> Nil Then Exit;
  Changed;
End;

{ ---- Feuille Statut ---- }

Function FmtName(F : Byte) : String;
Var T, D : LongInt;
Begin
  F := F And $7F;
  T := (F Shr 4) And 7; D := F And 15;
  Case T Of
    fmFixed : FmtName := 'Fixe ' + IStr(D);
    fmSci : FmtName := 'Scientifique ' + IStr(D);
    fmCur : FmtName := 'Mon' + #130 + 'taire ' + IStr(D);
    fmPct : FmtName := 'Pourcent ' + IStr(D);
    fmComma : FmtName := ', ' + IStr(D);
  Else
    Case D Of
      fsPlusMinus : FmtName := '+/-';
      fsGeneral : FmtName := 'G' + #130 + 'n' + #130 + 'ral';
      fsText : FmtName := 'Texte';
      fsHidden : FmtName := 'Cach' + #130;
      fsD1..fsD3 : FmtName := 'Date ' + IStr(D - 1);
      fsD4 : FmtName := 'Date 4';
      fsD5 : FmtName := 'Date 5';
      fsD6 : FmtName := 'Heure 1';
      fsD7 : FmtName := 'Heure 2';
      fsD8 : FmtName := 'Heure 3';
      fsD9 : FmtName := 'Heure 4';
    Else
      FmtName := 'Par d' + #130 + 'faut';
    End;
  End;
End;

Function CountCells : LongInt;
Var R, C, N : LongInt;
Begin
  N := 0;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
        If Rows[R]^[C] <> Nil Then Inc(N);
  CountCells := N;
End;

Procedure ShowStatus;
Var Y, K, SaveMode : LongInt; S : String;

  Procedure L(T : String);
  Begin
    PutS(2, Y, Copy(T, 1, ScrW - 4), atNorm);
    If TestMode Or ConsoleOut Then Log('  ' + T);
    Inc(Y);
  End;

Begin
  SaveMode := Mode;
  Mode := mdStat;
  DrawAll;
  FillR(0, 3, ScrW - 1, ScrH - 2, ' ', atNorm);
  Y := 4;
  L('Statut de la feuille');
  L('');
  L('Cellules utilis' + #130 + 'es : ' + IStr(CountCells) + '      Noms de champs : ' + IStr(NNames));
  L('M' + #130 + 'moire : programme OS/2 32 bits (pas de limite de 640 Ko)');
  If RecalcAuto Then S := 'Automatique' Else S := 'Manuel';
  Case RecalcOrder Of
    0 : S := S + ', ordre naturel';
    1 : S := S + ', par colonne';
  Else
    S := S + ', par ligne';
  End;
  L('Recalcul : ' + S + ', it' + #130 + 'rations : ' + IStr(IterCount));
  L('Format global : ' + FmtName(GlobFmt));
  Case GlobLabel Of
    '"' : S := 'Droite';
    '^' : S := 'Centre';
  Else
    S := 'Gauche';
  End;
  L('Alignement des libell' + #130 + 's : ' + S);
  L('Largeur des colonnes : ' + IStr(DefColW));
  If GlobZero Then S := 'Oui' Else S := 'Non';
  L('Suppression des z' + #130 + 'ros : ' + S);
  If GlobProt Then S := 'Active' Else S := 'Inactive';
  L('Protection globale : ' + S);
  If CircFound Then L('R' + #130 + 'f' + #130 + 'rence circulaire : ' + CellName(CircC, CircR))
  Else L('R' + #130 + 'f' + #130 + 'rence circulaire : (aucune)');
  If FileName <> '' Then L('Fichier : ' + FileName);
  Flush;
  If Not (TestMode Or ConsoleOut) Then K := RawKey;
  Mode := SaveMode;
End;

{ ---- reglages par defaut (123.CNF) ---- }

Function CnfName : String;
Begin
  CnfName := AddSlash(ExeDir) + '123.CNF';
End;

Procedure SaveConfig;
Var F : Text;
Begin
  Assign(F, CnfName);
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    ErrorMsg('Impossible d''' + #130 + 'crire ' + CnfName);
    Exit;
  End;
  WriteLn(F, 'REPERTOIRE=', WorkDir);
  WriteLn(F, 'IMPRIMANTE=', PrnDevice);
  WriteLn(F, 'MARGES=', PrnLeft, ' ', PrnRight, ' ', PrnTop, ' ', PrnBottom);
  WriteLn(F, 'LONGUEUR=', PrnPageLen);
  WriteLn(F, 'SETUP=', PrnSetup);
  WriteLn(F, 'POINT=', DecPt);
  WriteLn(F, 'MILLIERS=', ThouSep);
  WriteLn(F, 'MONNAIE=', CurSym);
  If CurPrefix Then WriteLn(F, 'MONNAIEAVANT=1') Else WriteLn(F, 'MONNAIEAVANT=0');
  WriteLn(F, 'DATE=', DateIntl);
  WriteLn(F, 'HEURE=', TimeIntl);
  WriteLn(F, 'HORLOGE=', ClockKind);
  Close(F);
  Dummy := IOResult;
End;

Procedure LoadConfig;
Var F : Text; S, K, V : String; P, E, N : LongInt;
Begin
  Assign(F, CnfName);
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If P = 0 Then Continue;
    K := UpStr(Copy(S, 1, P - 1)); V := Copy(S, P + 1, 255);
    Val(V, N, E);
    If K = 'REPERTOIRE' Then WorkDir := V
    Else If K = 'IMPRIMANTE' Then PrnDevice := V
    Else If K = 'MARGES' Then
    Begin
      V := V + ' ';
      P := Pos(' ', V); Val(Copy(V, 1, P - 1), PrnLeft, E); Delete(V, 1, P);
      P := Pos(' ', V); Val(Copy(V, 1, P - 1), PrnRight, E); Delete(V, 1, P);
      P := Pos(' ', V); Val(Copy(V, 1, P - 1), PrnTop, E); Delete(V, 1, P);
      P := Pos(' ', V); Val(Copy(V, 1, P - 1), PrnBottom, E);
    End
    Else If (K = 'LONGUEUR') And (E = 0) Then PrnPageLen := N
    Else If K = 'SETUP' Then PrnSetup := V
    Else If (K = 'POINT') And (V <> '') Then DecPt := V[1]
    Else If (K = 'MILLIERS') And (V <> '') Then ThouSep := V[1]
    Else If K = 'MONNAIE' Then CurSym := Copy(V, 1, 6)
    Else If K = 'MONNAIEAVANT' Then CurPrefix := V = '1'
    Else If (K = 'DATE') And (E = 0) Then DateIntl := N
    Else If (K = 'HEURE') And (E = 0) Then TimeIntl := N
    Else If (K = 'HORLOGE') And (E = 0) Then ClockKind := N;
  End;
  Close(F);
  E := IOResult;
End;

{ ---- Champ Cherche ---- }

Function ReplaceIn(S, F, R : String; Var Hit : Boolean) : String;
Var P : LongInt; U, UF, O : String;
Begin
  Hit := False;
  O := '';
  UF := UpStr(F);
  Repeat
    U := UpStr(S);
    P := Pos(UF, U);
    If (P = 0) Or (F = '') Then Break;
    Hit := True;
    O := O + Copy(S, 1, P - 1) + R;
    Delete(S, 1, P + Length(F) - 1);
  Until Length(O) > 240;
  ReplaceIn := Copy(O + S, 1, 240);
End;

Procedure SearchRange(Var X : TRng);
Var Kind, Act, R, C, K, E : LongInt; P : PCell; S, T : String; Hit, All, Found : Boolean;
    SaveC, SaveR : LongInt;
Begin
  If Not AskReplace('Entrez la cha' + #140 + 'ne ' + #133 + ' chercher : ', SearchStr) Then Exit;
  If SearchStr = '' Then Exit;
  DynClear;
  DynAdd('Formules', 'Cherche dans les formules');
  DynAdd('Libell' + #130 + 's', 'Cherche dans les libell' + #130 + 's');
  DynAdd('Les deux', 'Cherche dans les formules et les libell' + #130 + 's');
  Kind := DynMenu(2);
  If Kind < 0 Then Exit;
  DynClear;
  DynAdd('Cherche', 'Trouve la cha' + #140 + 'ne');
  DynAdd('Remplace', 'Remplace la cha' + #140 + 'ne par une autre');
  Act := DynMenu(0);
  If Act < 0 Then Exit;
  If Act = 1 Then
    If Not AskText('Entrez la cha' + #140 + 'ne de remplacement : ', ReplStr) Then Exit;
  SaveC := CurC; SaveR := CurR;
  All := False; Found := False;
  For R := X.R1 To X.R2 Do
    If Rows[R] <> Nil Then
      For C := X.C1 To X.C2 Do
      Begin
        P := Rows[R]^[C];
        If P = Nil Then Continue;
        If (P^.Kind = ckLabel) And (Kind <> 0) Then S := Copy(CellTxt(P), 2, 255)
        Else If (P^.Kind = ckFormula) And (Kind <> 1) Then S := FormulaText(P, C, R)
        Else Continue;
        If Pos(UpStr(SearchStr), UpStr(S)) = 0 Then Continue;
        Found := True;
        CurC := C; CurR := R;
        If Act = 0 Then
        Begin
          DynClear;
          DynAdd('Suivant', 'Cherche la suivante');
          DynAdd('Quitte', 'Revient au mode PRET');
          If DynMenu(0) <> 0 Then Exit;
        End
        Else
        Begin
          If Not All Then
          Begin
            DynClear;
            DynAdd('Remplace', 'Remplace et cherche la suivante');
            DynAdd('Tout', 'Remplace toutes les autres');
            DynAdd('Suivant', 'Cherche la suivante sans remplacer');
            DynAdd('Quitte', 'Revient au mode PRET');
            K := DynMenu(0);
            If (K < 0) Or (K = 3) Then Exit;
            If K = 2 Then Continue;
            If K = 1 Then All := True;
          End;
          T := ReplaceIn(S, SearchStr, ReplStr, Hit);
          If P^.Kind = ckLabel Then SetLabel(C, R, Copy(CellTxt(P), 1, 1) + T)
          Else
          Begin
            E := StoreEntry(C, R, T, True);
            If E <> 0 Then ErrorMsg('La formule remplac' + #130 + 'e est incorrecte : ' + CellName(C, R));
          End;
        End;
      End;
  If Act = 1 Then Changed;
  If Not Found Then ErrorMsg('Cha' + #140 + 'ne introuvable');
  If Act = 1 Then
  Begin
    CurC := SaveC; CurR := SaveR;
  End;
End;

{ ---- Champ Saisie ---- }

Procedure InputRange(Var X : TRng);
Var K, C, R, SaveTK : LongInt; P : PCell;

  Function Ok(Cc, Rr : LongInt) : Boolean;
  Var Q : PCell;
  Begin
    Q := GetCell(Cc, Rr);
    Ok := (Q <> Nil) And ((Q^.Fmt And $80) = 0) And InRng(X, Cc, Rr);
  End;

  Function Seek(DC, DR : LongInt) : Boolean;
  Var Cc, Rr, N : LongInt;
  Begin
    Seek := False;
    Cc := CurC; Rr := CurR; N := 0;
    Repeat
      Cc := Cc + DC; Rr := Rr + DR;
      If Cc > X.C2 Then
      Begin
        Cc := X.C1; Inc(Rr);
      End;
      If Cc < X.C1 Then
      Begin
        Cc := X.C2; Dec(Rr);
      End;
      If Rr > X.R2 Then Rr := X.R1;
      If Rr < X.R1 Then Rr := X.R2;
      Inc(N);
      If Ok(Cc, Rr) Then
      Begin
        CurC := Cc; CurR := Rr;
        Seek := True;
        Exit;
      End;
    Until N > (X.C2 - X.C1 + 1) * (X.R2 - X.R1 + 1) + 1;
  End;

Begin
  CurC := X.C1; CurR := X.R1;
  If Not Ok(CurC, CurR) Then
    If Not Seek(1, 0) Then
    Begin
      ErrorMsg('Aucune cellule d' + #130 + 'prot' + #130 + 'g' + #130 + 'e dans le champ');
      Exit;
    End;
  SaveTK := 0;
  Repeat
    Mode := mdReady;
    PanelLine2 := ''; PanelCurX := -1;
    K := GetKey;
    If Quit Then Break;
    Case K Of
      kEsc, kBreak, kMouseR : Break;
      kRight, kTab : Seek(1, 0);
      kLeft, kShTab : Seek(-1, 0);
      kDown, kEnter : Seek(0, 1);
      kUp : Seek(0, -1);
      kHome :
        Begin
          CurC := X.C1; CurR := X.R1;
          If Not Ok(CurC, CurR) Then Seek(1, 0);
        End;
      kF2 :
        Begin
          K := EditCell;
          If K <> kNone Then QKey(K);
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        C := CurC; R := CurR;
        If K In [Ord('0')..Ord('9'), Ord('+'), Ord('-'), Ord('.'), Ord('('), Ord('@'), Ord('#'), Ord('$')] Then
          K := EntryLoop(mdValue, Chr(K), True)
        Else K := EntryLoop(mdLabel, Chr(K), False);
        CurC := C; CurR := R;
        If (K = kDown) Or (K = kUp) Or (K = kLeft) Or (K = kRight) Then QKey(K);
      End;
    End;
  Until False;
  P := Nil;
  If P <> Nil Then SaveTK := 1;
End;

{ ---- Champ Noms ---- }

Procedure NameLabels(Var X : TRng; Dir : LongInt);
Var R, C, TC, TR : LongInt; P : PCell; S : String;
Begin
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
    Begin
      P := GetCell(C, R);
      If (P = Nil) Or (P^.Kind <> ckLabel) Then Continue;
      S := UpStr(Trim(Copy(CellTxt(P), 2, 255)));
      If Length(S) > 15 Then S := Copy(S, 1, 15);
      TC := C; TR := R;
      Case Dir Of
        0 : Inc(TC);
        1 : Inc(TR);
        2 : Dec(TC);
      Else
        Dec(TR);
      End;
      If (TC < 0) Or (TR < 0) Or (TC >= MaxC) Or (TR >= MaxR) Then Continue;
      If Not AddName(S, TC, TR, TC, TR) Then ErrorMsg('Nom incorrect : ' + S);
    End;
End;

Procedure NameTable(C, R : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NNames - 1 Do
  Begin
    SetLabel(C, R + K, '''' + NmName[K]);
    If (NmR[K].C1 = NmR[K].C2) And (NmR[K].R1 = NmR[K].R2) Then SetLabel(C + 1, R + K, '''' + CellName(NmR[K].C1, NmR[K].R1))
    Else SetLabel(C + 1, R + K, '''' + RngText(NmR[K]));
  End;
  Changed;
End;

{ ---- titres et fenetres ---- }

Procedure SetTitles(Kind : LongInt);
Begin
  TitleKind := 0; TitleRN := 0; TitleCN := 0;
  If (Kind And 1) <> 0 Then
  Begin
    TitleR0 := PaneTop[ActPane]; TitleRN := CurR - TitleR0;
    If TitleRN > 0 Then TitleKind := TitleKind Or 1 Else TitleRN := 0;
  End;
  If (Kind And 2) <> 0 Then
  Begin
    TitleC0 := PaneLeft[ActPane]; TitleCN := CurC - TitleC0;
    If TitleCN > 0 Then TitleKind := TitleKind Or 2 Else TitleCN := 0;
  End;
  If (Kind <> 0) And (TitleKind = 0) Then ErrorMsg('Placez le pointeur sous ou ' + #133 + ' droite des titres');
End;

Procedure SplitWindow(Kind : LongInt);
Var Y, X, K : LongInt;
Begin
  If Kind = 0 Then
  Begin
    SplitKind := 0; ActPane := 0;
    Exit;
  End;
  Layout(ActPane);
  If Kind = 1 Then
  Begin
    Y := -1;
    For K := 0 To PRowN - 1 Do
      If PRow[K] = CurR Then Y := PRowY[K];
    If (Y < 5) Or (Y > ScrH - 4) Then
    Begin
      ErrorMsg('Placez le pointeur plus bas pour s' + #130 + 'parer l''' + #130 + 'cran');
      Exit;
    End;
    SplitKind := 1; SplitPos := Y;
    PaneTop[1] := CurR; PaneLeft[1] := PaneLeft[0];
    PaneTop[0] := PaneTop[ActPane];
  End
  Else
  Begin
    X := -1;
    For K := 0 To PColN - 1 Do
      If PCol[K] = CurC Then X := PColX[K];
    If (X < RowNumW + 4) Or (X > ScrW - 12) Then
    Begin
      ErrorMsg('Placez le pointeur plus ' + #133 + ' droite pour s' + #130 + 'parer l''' + #130 + 'cran');
      Exit;
    End;
    SplitKind := 2; SplitPos := X;
    PaneLeft[1] := CurC; PaneTop[1] := PaneTop[0];
  End;
  ActPane := 0;
  If CurR >= PaneTop[0] + DataRows(0) Then CurR := PaneTop[0];
  PaneCurC[1] := CurC; PaneCurR[1] := CurR;
End;

{ F6 : autre fenetre }
Procedure OtherWindow;
Begin
  If SplitKind = 0 Then Exit;
  PaneCurC[ActPane] := CurC; PaneCurR[ActPane] := CurR;
  ActPane := 1 - ActPane;
  CurC := PaneCurC[ActPane]; CurR := PaneCurR[ActPane];
End;

{ F5 : aller a une cellule ou un nom }
Procedure GotoCell;
Var S : String; X : TRng; T : LongInt;
Begin
  S := CellName(CurC, CurR);
  LoadNameItems;
  Mode := mdPoint;
  If AskFromList('Entrez l''adresse o' + #151 + ' aller : ', S, NNames, NameItems, mdPoint) Then
  Begin
    If ParseRangeText(S, X) Then
    Begin
      CurC := X.C1; CurR := X.R1;
      T := 0;
      PaneTop[ActPane] := CurR; PaneLeft[ActPane] := CurC;
    End
    Else ErrorMsg('Adresse incorrecte');
  End;
  Mode := mdReady;
End;

{ ==================================================================== }
{ Partie 10 - Fichiers : .WK1, .WKS, .WK3 et .WK4 (lecture et         }
{             ecriture), .CSV, importation des .PRN                    }
{ ==================================================================== }
{ Un fichier de Lotus 1-2-3 est une suite d'enregistrements : type
  (mot), longueur (mot), donnees. Le fichier est lu en entier en memoire
  puis parcouru ; chaque enregistrement est controle (longueur minimale,
  depassement de la fin du fichier) avant d'etre lu. }

Const
  ftWK1 = 1; ftWKS = 2; ftWK3 = 3; ftCSV = 4; ftWK4 = 5; ftUnknown = 0;
  MaxFileBytes = 16777216;

Var
  OutB : PBytes;
  OutCap, OutLen : LongInt;
  InB : PBytes;
  InLen : LongInt;
  { lecture : mode Associe }
  LoadMode : LongInt;          { 0 Charge, 1 Copie, 2 Ajoute, 3 Soustrait }
  LoadOffC, LoadOffR : LongInt;
  LoadFilter : TRng;
  LoadKind : LongInt;
  LoadCells, LoadSkipped, LoadBadFormulas : LongInt;
  FNames : Array[0..MaxNames - 1] Of String[15];
  FNameR : Array[0..MaxNames - 1] Of TRng;
  FNNames : LongInt;
  LoadCalcAuto : Boolean;

{ ---- tampon d'ecriture ---- }

Procedure OutReset;
Begin
  If OutB = Nil Then
  Begin
    OutCap := 65536;
    GetMem(OutB, OutCap);
  End;
  OutLen := 0;
End;

Procedure WB(B : LongInt); Register;
Var N : PBytes; NC : LongInt;
Begin
  If OutLen >= OutCap Then
  Begin
    NC := OutCap * 2;
    GetMem(N, NC);
    Move(OutB^[0], N^[0], OutLen);
    FreeMem(OutB, OutCap);
    OutB := N; OutCap := NC;
  End;
  OutB^[OutLen] := B And 255;
  Inc(OutLen);
End;

Procedure WW(W : LongInt); Register;
Begin
  WB(W And 255);
  WB((W Shr 8) And 255);
End;

Procedure WDbl(D : Double);
Var B : TByte8; K : LongInt;
Begin
  Move(D, B, 8);
  For K := 0 To 7 Do WB(B[K]);
End;

Procedure WRec(T, L : LongInt);
Begin
  WW(T); WW(L);
End;

{ chaine de longueur fixe terminee par 0 }
Procedure WFixStr(S : String; L : LongInt);
Var K : LongInt;
Begin
  S := CpToLics(S);
  If Length(S) > L - 1 Then S := Copy(S, 1, L - 1);
  For K := 1 To Length(S) Do WB(Ord(S[K]));
  For K := Length(S) + 1 To L Do WB(0);
End;

Procedure WRange(Var X : TRng);
Begin
  If RngOk(X) Then
  Begin
    WW(X.C1); WW(X.R1); WW(X.C2); WW(X.R2);
  End
  Else
  Begin
    WW($FFFF); WW(0); WW($FFFF); WW(0);
  End;
End;

Function OutSave(N : String) : Boolean;
Var F : File; Wr : LongInt;
Begin
  OutSave := False;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  BlockWrite(F, OutB^[0], OutLen, Wr);
  Close(F);
  If (IOResult <> 0) Or (Wr <> OutLen) Then Exit;
  OutSave := True;
End;

{ chaines des formules : page 850 <-> LICS }
Procedure ConvCode(Var B : Array Of Byte; N : LongInt; ToLics : Boolean);
Var P, L, K, C : LongInt;
Begin
  P := 0;
  While P < N Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then Exit;
    If B[P] = $06 Then
      For K := P + 1 To P + L - 2 Do
      Begin
        C := B[K];
        If C >= 128 Then
        Begin
          If ToLics Then
          Begin
            If CpLat[C] <> 0 Then B[K] := CpLat[C] Else B[K] := Ord('?');
          End
          Else B[K] := LatCp[C];
        End;
      End;
    If B[P] = $03 Then Exit;
    P := P + L;
  End;
End;

{ la formule n'utilise-t-elle que ce que connait 1-2-3 1A ? }
Function CodeForWKS(Var B : Array Of Byte; N : LongInt) : Boolean;
Var P, L, Op : LongInt;
Begin
  CodeForWKS := False;
  P := 0;
  While P < N Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then Exit;
    Op := B[P];
    If (Op = $06) Or (Op = $18) Or ((Op >= $40) And (Op <= $4F)) Or (Op >= $62) Then Exit;
    If Op = $03 Then Break;
    P := P + L;
  End;
  CodeForWKS := True;
End;

Function GraphTypeToFile(T : LongInt) : LongInt;
Begin
  Case T Of
    0 : GraphTypeToFile := 4;
    1 : GraphTypeToFile := 1;
    2 : GraphTypeToFile := 0;
    3 : GraphTypeToFile := 5;
  Else
    GraphTypeToFile := 2;
  End;
End;

Function GraphTypeFromFile(T : LongInt) : LongInt;
Begin
  Case T Of
    0 : GraphTypeFromFile := 2;
    1 : GraphTypeFromFile := 1;
    2 : GraphTypeFromFile := 4;
    5 : GraphTypeFromFile := 3;
  Else
    GraphTypeFromFile := 0;
  End;
End;

Procedure WGraphBody(Var G : TGraph);
Var K : LongInt;
Begin
  For K := 0 To 6 Do WRange(G.R[K]);
  For K := 1 To 6 Do WRange(G.L[K]);
  WB(GraphTypeToFile(G.GType));
  WB(G.Grid);
  If G.Color Then WB($FF) Else WB(0);
  For K := 1 To 6 Do WB(G.LineFmt[K]);
  For K := 1 To 6 Do WB(G.LabPos[K]);
  If G.XAuto Then WB(0) Else WB($FF);
  WDbl(G.XLow); WDbl(G.XHigh);
  If G.YAuto Then WB(0) Else WB($FF);
  WDbl(G.YLow); WDbl(G.YHigh);
  For K := 0 To 3 Do WFixStr(G.Title[K], 40);
  For K := 1 To 6 Do WFixStr(G.Legend[K], 20);
  WB(G.XFmt); WB(G.YFmt);
  WW(G.Skip);
End;

{ ecrit la feuille (ou la plage X, ramenee en A1 pour Extrait) }
Function WriteLotus(N : String; Kind : LongInt; X : TRng; Offset, Values : Boolean) : Boolean;
Var R, C, LC, LR, K, OC, OR2, L : LongInt; P : PCell; S : String; Code : Array[0..MaxCode + 15] Of Byte;
    Hid : Array[0..31] Of Byte; D : Double; AsVal : Boolean; Y : TRng; MaxRow : LongInt;
Begin
  WriteLotus := False;
  If NeedCalc And Values Then Recalc;
  OutReset;
  If Kind = ftWKS Then MaxRow := 2047 Else MaxRow := MaxR - 1;
  OC := 0; OR2 := 0;
  If Offset Then
  Begin
    OC := X.C1; OR2 := X.R1;
  End;
  WRec($00, 2);
  If Kind = ftWKS Then WW($0404) Else WW($0406);
  { dimension }
  LC := -1; LR := -1;
  For R := X.R1 To X.R2 Do
    If Rows[R] <> Nil Then
      For C := X.C1 To X.C2 Do
        If Rows[R]^[C] <> Nil Then
        Begin
          If R - OR2 > LR Then LR := R - OR2;
          If C - OC > LC Then LC := C - OC;
        End;
  If LR > MaxRow Then LR := MaxRow;
  WRec($06, 8);
  If LC < 0 Then
  Begin
    WW(0); WW(0); WW(0); WW(0);
  End
  Else
  Begin
    WW(0); WW(0); WW(LC); WW(LR);
  End;
  If Kind = ftWK1 Then
  Begin
    WRec($2F, 1); WB(IterCount);
  End;
  WRec($02, 1); If RecalcAuto Then WB($FF) Else WB(0);
  WRec($03, 1);
  Case RecalcOrder Of
    0 : WB(0);
    1 : WB(1);
  Else
    WB($FF);
  End;
  WRec($04, 1);
  Case SplitKind Of
    1 : WB($FF);
    2 : WB(1);
  Else
    WB(0);
  End;
  WRec($05, 1); If SyncScroll Then WB($FF) Else WB(0);
  { WINDOW1 }
  WRec($07, 32);
  WW(CurC); WW(CurR);
  WB(GlobFmt); WB(0);
  WW(DefColW);
  WW(8); WW(20);
  WW(PaneLeft[0]); WW(PaneTop[0]);
  If (TitleKind And 2) <> 0 Then WW(TitleCN) Else WW(0);
  If (TitleKind And 1) <> 0 Then WW(TitleRN) Else WW(0);
  WW(TitleC0); WW(TitleR0);
  WW(4); WW(4); WW(72);
  WW(0);
  { largeurs des colonnes }
  For C := 0 To MaxC - 1 Do
    If (ColW[C] <> 0) And (C >= OC) Then
    Begin
      WRec($08, 3);
      WW(C - OC); WB(ColW[C]);
    End;
  If Kind = ftWK1 Then
  Begin
    FillChar(Hid, SizeOf(Hid), 0);
    K := 0;
    For C := 0 To MaxC - 1 Do
      If ColHide[C] And (C >= OC) Then
      Begin
        Hid[(C - OC) Div 8] := Hid[(C - OC) Div 8] Or (1 Shl ((C - OC) Mod 8));
        K := 1;
      End;
    If K <> 0 Then
    Begin
      WRec($64, 32);
      For K := 0 To 31 Do WB(Hid[K]);
    End;
    WRec($31, 1); WB(1);
  End;
  { noms de plages }
  If Not Offset Then
    For K := 0 To NNames - 1 Do
    Begin
      WRec($0B, 24);
      WFixStr(NmName[K], 16);
      WW(NmR[K].C1); WW(NmR[K].R1); WW(NmR[K].C2); WW(NmR[K].R2);
    End;
  If Not Offset Then
  Begin
    { plages des commandes }
    WRec($18, 25); WB(LastTable); WRange(SR[srTable]); WRange(SR[srTIn1]); WRange(SR[srTIn2]);
    WRec($19, 25); WRange(SR[srQIn]); WRange(SR[srQOut]); WRange(SR[srQCrit]); WB(LastQuery);
    WRec($1A, 8); WRange(SR[srPrint]);
    If Kind = ftWK1 Then
    Begin
      WRec($30, 1); If PrnUnformatted Then WB(1) Else WB(0);
    End;
    WRec($1C, 8); WRange(SR[srFill]);
    WRec($1B, 8); WRange(SR[srSort]);
    WRec($1D, 9); WRange(SR[srKey1]); If Key1Desc Then WB($FF) Else WB(0);
    If Kind = ftWK1 Then
    Begin
      WRec($23, 9); WRange(SR[srKey2]); If Key2Desc Then WB($FF) Else WB(0);
    End;
    WRec($20, 16); WRange(SR[srDistV]); WRange(SR[srDistB]);
    WRec($29, 1); WB(Ord(GlobLabel));
    WRec($24, 1); If GlobProt Then WB(1) Else WB(0);
    WRec($25, 242); WFixStr(PrnFooter, 242);
    WRec($26, 242); WFixStr(PrnHeader, 242);
    WRec($27, 40); WFixStr(PrnSetup, 40);
    WRec($28, 10); WW(PrnLeft); WW(PrnRight); WW(PrnPageLen); WW(PrnTop); WW(PrnBottom);
    WRec($2A, 16);
    If (TitleKind And 1) <> 0 Then SetRng(Y, 0, TitleR0, MaxC - 1, TitleR0 + TitleRN - 1) Else NoRng(Y);
    WRange(Y);
    If (TitleKind And 2) <> 0 Then SetRng(Y, TitleC0, 0, TitleC0 + TitleCN - 1, MaxR - 1) Else NoRng(Y);
    WRange(Y);
    WRec($2D, 437); WGraphBody(Gr);
    If Kind = ftWK1 Then
      For K := 0 To NGraphs - 1 Do
      Begin
        WRec($2E, 453);
        WFixStr(GrName[K], 16);
        WGraphBody(GrSaved[K]);
      End;
  End;
  { cellules, colonne par colonne comme l'original }
  For C := X.C1 To X.C2 Do
    For R := X.R1 To MinI(X.R2, MaxRow + OR2) Do
    Begin
      If Rows[R] = Nil Then Continue;
      P := Rows[R]^[C];
      If P = Nil Then Continue;
      AsVal := Values;
      If (P^.Kind = ckFormula) And (Kind = ftWKS) Then
        If Not CodeForWKS(P^.Code^, P^.CodeLen) Then AsVal := True;
      Case P^.Kind Of
        ckBlank :
          Begin
            WRec($0C, 5); WB(P^.Fmt); WW(C - OC); WW(R - OR2);
          End;
        ckNumber :
          Begin
            D := P^.Num;
            If (Frac(D) = 0) And (D >= -32768.0) And (D <= 32767.0) Then
            Begin
              WRec($0D, 7); WB(P^.Fmt); WW(C - OC); WW(R - OR2); WW(Trunc(D) And $FFFF);
            End
            Else
            Begin
              WRec($0E, 13); WB(P^.Fmt); WW(C - OC); WW(R - OR2); WDbl(D);
            End;
          End;
        ckLabel :
          Begin
            S := CpToLics(CellTxt(P));
            If Length(S) > 240 Then S := Copy(S, 1, 240);
            WRec($0F, 5 + Length(S) + 1); WB(P^.Fmt); WW(C - OC); WW(R - OR2);
            For K := 1 To Length(S) Do WB(Ord(S[K]));
            WB(0);
          End;
        ckFormula :
          If AsVal Then
          Begin
            Case P^.RK Of
              vNum :
                Begin
                  WRec($0E, 13); WB(P^.Fmt); WW(C - OC); WW(R - OR2); WDbl(P^.Num);
                End;
              vStr :
                Begin
                  S := '''' + CpToLics(CellTxt(P));
                  If Length(S) > 240 Then S := Copy(S, 1, 240);
                  WRec($0F, 5 + Length(S) + 1); WB(P^.Fmt); WW(C - OC); WW(R - OR2);
                  For K := 1 To Length(S) Do WB(Ord(S[K]));
                  WB(0);
                End;
            Else
              Begin
                { ERR ou NA : la formule @ERR ou @NA }
                WRec($10, 15 + 2); WB(P^.Fmt); WW(C - OC); WW(R - OR2); WDbl(0); WW(2);
                If P^.RK = vNA Then WB($1F) Else WB($20);
                WB($03);
              End;
            End;
          End
          Else
          Begin
            L := P^.CodeLen;
            If L > MaxCode Then L := MaxCode;
            Move(P^.Code^[0], Code, L);
            ConvCode(Code, L, True);
            WRec($10, 15 + L); WB(P^.Fmt); WW(C - OC); WW(R - OR2);
            Case P^.RK Of
              vNum : WDbl(P^.Num);
              vStr : Begin WW(0); WW(0); WW(0); WW($FFFF); End;
              vNA : Begin WW(0); WW(0); WW(0); WW($FFF8); End;
            Else
              Begin WW(0); WW(0); WW(0); WW($FFF0); End;
            End;
            WW(L);
            For K := 0 To L - 1 Do WB(Code[K]);
            If (P^.RK = vStr) And (Kind = ftWK1) Then
            Begin
              S := CpToLics(CellTxt(P));
              If Length(S) > 240 Then S := Copy(S, 1, 240);
              WRec($33, 5 + Length(S) + 1); WB(P^.Fmt); WW(C - OC); WW(R - OR2);
              For K := 1 To Length(S) Do WB(Ord(S[K]));
              WB(0);
            End;
          End;
      End;
    End;
  WRec($01, 0);
  WriteLotus := OutSave(N);
End;

{ ---- .WK3 / .WK4 (1-2-3 version 3 et 4) : ecriture ---- }
{ Un .WK3 (ou .WK4) est aussi une suite d'enregistrements type, longueur,
  donnees, mais les cellules y sont reperees par ligne (mot), feuille
  (octet) et colonne (octet). Zero 1-2-3 n'a qu'une feuille : la feuille
  A (numero 0).
    0000h BOF        code 1000h (.WK3) ou 1002h (.WK4), 0004h, etendue
                     (ligne, feuille, colonne, deux fois), compteur,
                     identifiants, groupe LMBCS (1 = page de code 850),
                     drapeaux, 8 octets a zero : 26 octets
    0005h position du pointeur (16 octets)
    0006h largeur par defaut des colonnes (5 octets, la largeur en 4)
    0007h largeurs : feuille, 0, 0, 0 puis des paires colonne, largeur
    0009h nom de plage : type (0), nom sur 16 octets, plage (8 octets)
    0013h formats : sous-type 1 = format global ; sous-type 0 = une
          ligne : un mot de 32 bits par colonne (l'octet bas est le
          format des .WK1), bit 31 a 1 = suivi d'un octet de repetition
    0014h ERR, 0015h NA (adresse seule)
    0016h libelle : adresse, prefixe, texte termine par 0
    0017h nombre : adresse, reel de 10 octets (format du x87)
    0018h petit nombre : adresse, mot (entier x 2 s'il est pair)
    0019h formule : adresse, valeur (10 octets), code (sans longueur)
    001Ah resultat texte de la formule qui precede
    0001h EOF
  Le code des formules 3.x reprend celui des .WK1 avec d'autres numeros
  pour les operateurs (+6) et d'autres references :
    00h reel de 10 octets   01h cellule : bits, ligne, feuille, colonne
    02h plage (bits puis deux adresses)   05h petit nombre (mot)
    0Eh moins unaire, 0Fh a 1Bh + - * / ^ = <> <= >= < > #AND# #OR#,
    1Ch #NOT#, 1Dh plus unaire, 1Eh &, fonctions aux memes numeros
    (DSUM a DSTD et INDEX y prennent un nombre d'arguments).
  Les adresses sont absolues dans le fichier ; les bits disent ce qui
  est relatif (1 colonne, 2 ligne, 4 feuille ; 3 bits de plus pour la
  fin d'une plage). Les chaines sont en LMBCS : avec le groupe 1, les
  caracteres sont ceux de la page de code 850, sans conversion. }

Var
  C3 : Array[0..MaxCode * 2 + 63] Of Byte;
  C3Len : LongInt;
  C3Ok : Boolean;
  SaveMsg : String;

{ Double -> reel de 10 octets (x87), sans instruction du x87 }
Procedure ExtBytes(D : Double; Var X : TByte10);
Var B : TByte8; Q : Array[0..7] Of Byte; E, K, Cy, V : LongInt; Neg : Boolean;
Begin
  FillChar(X, SizeOf(X), 0);
  Move(D, B, 8);
  Neg := (B[7] And $80) <> 0;
  E := ((B[7] And $7F) Shl 4) Or (B[6] Shr 4);
  If E = 0 Then Exit;                    { zero (et les tres petits nombres) }
  If E = $7FF Then
  Begin
    X[7] := $C0; X[8] := $FF; X[9] := $7F;
    Exit;
  End;
  For K := 0 To 5 Do Q[K] := B[K];
  Q[6] := (B[6] And $0F) Or $10;         { bit entier explicite }
  Q[7] := 0;
  { mantisse de 53 bits decalee de 11 bits : un octet puis 3 bits }
  X[0] := 0;
  For K := 1 To 7 Do X[K] := Q[K - 1];
  Cy := 0;
  For K := 0 To 7 Do
  Begin
    V := (X[K] Shl 3) Or Cy;
    X[K] := V And 255;
    Cy := V Shr 8;
  End;
  E := E - 1023 + 16383;
  If Neg Then E := E Or $8000;
  X[8] := E And 255; X[9] := (E Shr 8) And 255;
End;

Procedure WExt(D : Double);
Var X : TByte10; K : LongInt;
Begin
  ExtBytes(D, X);
  For K := 0 To 9 Do WB(X[K]);
End;

{ valeur d'une formule sans resultat numerique : ERR (7FFFh) ou NA
  (FFFFh) dans l'exposant }
Procedure WExtSpecial(NA : Boolean);
Var K : LongInt;
Begin
  For K := 1 To 7 Do WB(0);
  WB($C0);
  If NA Then WW($FFFF) Else WW($7FFF);
End;

Procedure WAddr3(C, R : LongInt);
Begin
  WW(R); WB(0); WB(C);
End;

{ chaine LMBCS (groupe 1 = page 850) ; les codes de controle (prefixes
  de groupe du LMBCS) sont remplaces par ? }
Function Lmbcs(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) < 32 Then S[K] := '?';
  Lmbcs := S;
End;

Procedure WStr3(S : String);
Var K : LongInt;
Begin
  S := Lmbcs(S);
  For K := 1 To Length(S) Do WB(Ord(S[K]));
  WB(0);
End;

Procedure C3B(B : LongInt); Register;
Begin
  If C3Len <= High(C3) Then
  Begin
    C3[C3Len] := B And 255;
    Inc(C3Len);
  End
  Else C3Ok := False;
End;

Procedure C3W(W : LongInt); Register;
Begin
  C3B(W And 255);
  C3B((W Shr 8) And 255);
End;

Procedure C3Ext(D : Double);
Var X : TByte10; K : LongInt;
Begin
  ExtBytes(D, X);
  For K := 0 To 9 Do C3B(X[K]);
End;

{ code interne (.WK1) de la cellule (CC, CR) -> code 3.x dans C3 ; la
  cellule va en (CC - OC, CR - OR2) dans le fichier (Extrait) ; faux si
  une adresse sort de la feuille ou si le code est illisible }
Function Wk1ToWk3(Var B : Array Of Byte; N, CC, CR, OC, OR2 : LongInt) : Boolean;
Var P, L, Op, K, V, Bits, Bits2, C1, R1, C2, R2 : LongInt; AC1, AR1, AC2, AR2, Done : Boolean;
    Bt : TByte8; D : Double;

  Function Fix(Var C, R : LongInt; AC, AR : Boolean; Var Bt3 : LongInt) : Boolean;
  Begin
    Bt3 := 4;                            { feuille relative (la meme) }
    If Not AC Then
    Begin
      C := C - OC; Bt3 := Bt3 Or 1;
    End;
    If Not AR Then
    Begin
      R := R - OR2; Bt3 := Bt3 Or 2;
    End;
    Fix := (C >= 0) And (C < MaxC) And (R >= 0) And (R < MaxR);
  End;

Begin
  Wk1ToWk3 := False;
  C3Len := 0; C3Ok := True; Done := False;
  P := 0;
  While (P < N) And C3Ok And Not Done Do
  Begin
    L := OpLen(B, P, N);
    If L < 0 Then Exit;
    Op := B[P];
    Case Op Of
      $00 :
        Begin
          For K := 0 To 7 Do Bt[K] := B[P + 1 + K];
          Move(Bt, D, 8);
          If Not IsFinite(D) Then Exit;
          C3B($00); C3Ext(D);
        End;
      $01 :
        Begin
          DecodeRef(RdW(B, P + 1), RdW(B, P + 3), CC, CR, C1, R1, AC1, AR1);
          If Not Fix(C1, R1, AC1, AR1, Bits) Then Exit;
          C3B($01); C3B(Bits); C3W(R1); C3B(0); C3B(C1);
        End;
      $02 :
        Begin
          DecodeRef(RdW(B, P + 1), RdW(B, P + 3), CC, CR, C1, R1, AC1, AR1);
          DecodeRef(RdW(B, P + 5), RdW(B, P + 7), CC, CR, C2, R2, AC2, AR2);
          If Not Fix(C1, R1, AC1, AR1, Bits) Then Exit;
          If Not Fix(C2, R2, AC2, AR2, Bits2) Then Exit;
          C3B($02); C3B(Bits Or (Bits2 Shl 3));
          C3W(R1); C3B(0); C3B(C1);
          C3W(R2); C3B(0); C3B(C2);
        End;
      $03 :
        Begin
          C3B($03); Done := True;
        End;
      $04 : C3B($04);
      $05 :
        Begin
          V := RdSW(B, P + 1);
          If (V >= -16384) And (V <= 16383) Then
          Begin
            C3B($05); C3W((V * 2) And $FFFF);
          End
          Else
          Begin
            C3B($00); C3Ext(V);
          End;
        End;
      $06 :
        Begin
          C3B($06);
          For K := P + 1 To P + L - 2 Do
            If B[K] < 32 Then C3B(Ord('?')) Else C3B(B[K]);
          C3B(0);
        End;
      $08 : C3B($0E);
      $09..$15 : C3B(Op + 6);
      $16 : C3B($1C);
      $17 : C3B($1D);
      $18 : C3B($1E);
    Else
      If (Op >= $5B) And (Op <= $62) Then
      Begin
        { fonctions des bases de donnees et INDEX : nombre d'arguments }
        C3B(Op); C3B(3);
      End
      Else
        For K := P To P + L - 1 Do C3B(B[K]);
    End;
    P := P + L;
  End;
  Wk1ToWk3 := Done And C3Ok;
End;

{ ecrit la feuille (ou la plage X, ramenee en A1 pour Extrait) en .WK3
  (Kind = ftWK3) ou .WK4 (ftWK4) }
Function WriteLotus3(N : String; Kind : LongInt; X : TRng; Offset, Values : Boolean) : Boolean;
Var R, C, LC, LR, K, OC, OR2, L, F, Run, FMax, V, NW : LongInt; P : PCell; S : String;
    AsVal : Boolean; D : Double; Code : Array[0..MaxCode + 15] Of Byte;
    FmtRow : Array[0..MaxC - 1] Of Byte;

  Procedure WNum(C0, R0 : LongInt; D0 : Double);
  Begin
    If (Frac(D0) = 0) And (D0 >= -16384.0) And (D0 <= 16383.0) Then
    Begin
      WRec($18, 6); WAddr3(C0, R0); WW((Trunc(D0) * 2) And $FFFF);
    End
    Else
    Begin
      WRec($17, 14); WAddr3(C0, R0); WExt(D0);
    End;
  End;

  Procedure WLabel3(C0, R0 : LongInt; S0 : String);
  Begin
    If Length(S0) > 240 Then S0 := Copy(S0, 1, 240);
    WRec($16, 4 + Length(S0) + 1); WAddr3(C0, R0); WStr3(S0);
  End;

Begin
  WriteLotus3 := False;
  SaveMsg := '';
  V := 0;
  If NeedCalc And Values Then Recalc;
  OutReset;
  OC := 0; OR2 := 0;
  If Offset Then
  Begin
    OC := X.C1; OR2 := X.R1;
  End;
  LC := 0; LR := 0;
  For R := X.R1 To X.R2 Do
    If Rows[R] <> Nil Then
      For C := X.C1 To X.C2 Do
        If Rows[R]^[C] <> Nil Then
        Begin
          If R - OR2 > LR Then LR := R - OR2;
          If C - OC > LC Then LC := C - OC;
        End;
  { BOF : 26 octets }
  WRec($00, 26);
  If Kind = ftWK4 Then WW($1002) Else WW($1000);
  WW($0004);
  WAddr3(0, 0);
  WAddr3(LC, LR);
  WW(1);                       { compteur de sauvegardes }
  WB(0); WB(0);                { identifiants }
  WB(1);                       { groupe LMBCS 1 : page de code 850 }
  WB(0);                       { drapeaux }
  For K := 1 To 8 Do WB(0);
  { position du pointeur et coin de la fenetre }
  WRec($05, 16);
  WB(0); WB(0); WW(0);
  If Offset Then
  Begin
    WW(0); WB(0); WB(0); WW(0);
  End
  Else
  Begin
    WW(CurR); WB(CurC); WB(PaneLeft[0]); WW(PaneTop[0]);
  End;
  For K := 1 To 6 Do WB(0);
  { largeur par defaut }
  WRec($06, 5); WB(0); WB(0); WB(0); WB(0); WB(DefColW);
  { largeurs des colonnes }
  NW := 0;
  For C := OC To MaxC - 1 Do
    If ColW[C] <> 0 Then Inc(NW);
  If NW > 0 Then
  Begin
    WRec($07, 4 + 2 * NW); WB(0); WB(0); WW(0);
    For C := OC To MaxC - 1 Do
      If ColW[C] <> 0 Then
      Begin
        WB(C - OC); WB(ColW[C]);
      End;
  End;
  { format global }
  WRec($13, 12); WB(0); WB(1); WW(0); WB(GlobFmt); WB(0); WW(0); WW(0); WW(0);
  { noms de plages }
  If Not Offset Then
    For K := 0 To NNames - 1 Do
    Begin
      WRec($09, 26);
      WW(0);
      S := Lmbcs(NmName[K]);
      If Length(S) > 15 Then S := Copy(S, 1, 15);
      For C := 1 To 16 Do
        If C <= Length(S) Then WB(Ord(S[C])) Else WB(0);
      WAddr3(NmR[K].C1, NmR[K].R1);
      WAddr3(NmR[K].C2, NmR[K].R2);
    End;
  { formats des cellules, ligne par ligne (repetitions groupees) ; un
    mot par colonne du fichier, de la colonne 0 a la derniere formatee }
  For R := X.R1 To X.R2 Do
  Begin
    If Rows[R] = Nil Then Continue;
    FMax := -1;
    For K := 0 To MaxC - 1 - OC Do
    Begin
      C := K + OC;
      P := Nil;
      If (C >= X.C1) And (C <= X.C2) Then P := Rows[R]^[C];
      If P = Nil Then F := FmtDefault Else F := P^.Fmt;
      FmtRow[K] := F;
      If F <> FmtDefault Then FMax := K;
    End;
    If FMax < 0 Then Continue;
    L := 4;
    K := 0;
    While K <= FMax Do
    Begin
      Run := 1;
      While (K + Run <= FMax) And (FmtRow[K + Run] = FmtRow[K]) And (Run < 256) Do Inc(Run);
      If Run > 1 Then L := L + 5 Else L := L + 4;
      K := K + Run;
    End;
    WRec($13, L); WB(0); WB(0); WW(R - OR2);
    K := 0;
    While K <= FMax Do
    Begin
      Run := 1;
      While (K + Run <= FMax) And (FmtRow[K + Run] = FmtRow[K]) And (Run < 256) Do Inc(Run);
      WB(FmtRow[K]); WB(0); WB(0);
      If Run > 1 Then
      Begin
        WB($80); WB(Run - 1);
      End
      Else WB(0);
      K := K + Run;
    End;
  End;
  { cellules, ligne par ligne }
  For R := X.R1 To X.R2 Do
  Begin
    If Rows[R] = Nil Then Continue;
    For C := X.C1 To X.C2 Do
    Begin
      P := Rows[R]^[C];
      If P = Nil Then Continue;
      AsVal := Values;
      Case P^.Kind Of
        ckNumber : WNum(C - OC, R - OR2, P^.Num);
        ckLabel : WLabel3(C - OC, R - OR2, CellTxt(P));
        ckFormula :
          Begin
            If Not AsVal Then
            Begin
              L := P^.CodeLen;
              If L > MaxCode Then L := MaxCode;
              Move(P^.Code^[0], Code, L);
              If Wk1ToWk3(Code, L, C, R, OC, OR2) Then
              Begin
                WRec($19, 14 + C3Len); WAddr3(C - OC, R - OR2);
                Case P^.RK Of
                  vNum : WExt(P^.Num);
                  vStr : WExt(0);
                  vNA : WExtSpecial(True);
                Else
                  WExtSpecial(False);
                End;
                For K := 0 To C3Len - 1 Do WB(C3[K]);
                If P^.RK = vStr Then
                Begin
                  S := CellTxt(P);
                  If Length(S) > 240 Then S := Copy(S, 1, 240);
                  WRec($1A, 4 + Length(S) + 1); WAddr3(C - OC, R - OR2); WStr3(S);
                End;
              End
              Else
              Begin
                AsVal := True;
                Inc(V);
              End;
            End;
            If AsVal Then
              Case P^.RK Of
                vNum : WNum(C - OC, R - OR2, P^.Num);
                vStr : WLabel3(C - OC, R - OR2, '''' + CellTxt(P));
                vNA : Begin WRec($15, 4); WAddr3(C - OC, R - OR2); End;
              Else
                Begin WRec($14, 4); WAddr3(C - OC, R - OR2); End;
              End;
          End;
      End;
    End;
  End;
  WRec($01, 0);
  If V > 0 Then
    SaveMsg := IStr(V) + ' formule(s) ' + #130 + 'crite(s) comme valeur (adresse hors de la feuille)';
  WriteLotus3 := OutSave(N);
End;

{ ---- CSV ---- }

Function WriteCSV(N : String; X : TRng) : Boolean;
Var F : Text; R, C, LC, LR : LongInt; P : PCell; S, L : String; Sep : Char;
Begin
  WriteCSV := False;
  If NeedCalc Then Recalc;
  If DecPt = ',' Then Sep := ';' Else Sep := ',';
  LC := -1; LR := -1;
  For R := X.R1 To X.R2 Do
    If Rows[R] <> Nil Then
      For C := X.C1 To X.C2 Do
        If (Rows[R]^[C] <> Nil) And (Rows[R]^[C]^.Kind <> ckBlank) Then
        Begin
          If R > LR Then LR := R;
          If C > LC Then LC := C;
        End;
  Assign(F, N);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  For R := X.R1 To LR Do
  Begin
    L := '';
    For C := X.C1 To LC Do
    Begin
      P := GetCell(C, R);
      S := '';
      If P <> Nil Then
        Case P^.Kind Of
          ckLabel : S := '"' + Copy(CellTxt(P), 2, 255) + '"';
          ckNumber : S := NumShort(P^.Num);
          ckFormula :
            Case P^.RK Of
              vNum : S := NumShort(P^.Num);
              vStr : S := '"' + CellTxt(P) + '"';
              vNA : S := 'NA';
            Else
              S := 'ERR';
            End;
        End;
      If (DecPt = ',') And (P <> Nil) And (P^.Kind <> ckLabel) Then
        While Pos('.', S) > 0 Do S[Pos('.', S)] := ',';
      If C > X.C1 Then L := L + Sep;
      If Length(L) + Length(S) <= 255 Then L := L + S;
    End;
    WriteLn(F, L);
  End;
  Close(F);
  WriteCSV := IOResult = 0;
End;

{ une ligne de texte -> champs (nombres et chaines) a partir de (C, R) }
Procedure ParseTextLine(L : String; C, R : LongInt; Sep : Char; NumbersOnly : Boolean);
Var P, Q : LongInt; S : String; D : Double; Quoted : Boolean;
Begin
  P := 1;
  While P <= Length(L) Do
  Begin
    If NumbersOnly Then
    Begin
      While (P <= Length(L)) And (L[P] = ' ') Do Inc(P);
      If P > Length(L) Then Break;
    End;
    Quoted := False;
    S := '';
    If L[P] = '"' Then
    Begin
      Quoted := True;
      Inc(P);
      While (P <= Length(L)) Do
      Begin
        If L[P] = '"' Then
        Begin
          If (P < Length(L)) And (L[P + 1] = '"') Then
          Begin
            S := S + '"';
            P := P + 2;
            Continue;
          End;
          Inc(P);
          Break;
        End;
        S := S + L[P];
        Inc(P);
      End;
      While (P <= Length(L)) And (L[P] <> Sep) And Not (NumbersOnly And (L[P] = ' ')) Do Inc(P);
    End
    Else
    Begin
      Q := P;
      If NumbersOnly Then
        While (P <= Length(L)) And (L[P] <> ' ') And (L[P] <> ',') Do Inc(P)
      Else
        While (P <= Length(L)) And (L[P] <> Sep) Do Inc(P);
      S := Copy(L, Q, P - Q);
    End;
    If (P <= Length(L)) And ((L[P] = Sep) Or (NumbersOnly And ((L[P] = ',') Or (L[P] = ' ')))) Then Inc(P);
    If Quoted Then
    Begin
      If C < MaxC Then SetLabel(C, R, '''' + S);
      Inc(C);
    End
    Else
    Begin
      S := Trim(S);
      If (Sep = ';') Then
        While Pos(',', S) > 0 Do S[Pos(',', S)] := '.';
      If ParseNum(S, D) Then
      Begin
        If C < MaxC Then SetNumber(C, R, D);
        Inc(C);
      End
      Else If Not NumbersOnly Then
      Begin
        If (S <> '') And (C < MaxC) Then SetLabel(C, R, '''' + S);
        Inc(C);
      End;
    End;
  End;
End;

Function ReadCSV(N : String; C0, R0 : LongInt) : Boolean;
Var F : Text; L : String; R : LongInt; Sep : Char;
Begin
  ReadCSV := False;
  Assign(F, N);
  Reset(F);
  If IOResult <> 0 Then Exit;
  R := R0;
  Sep := ',';
  While Not Eof(F) And (R < MaxR) Do
  Begin
    ReadLn(F, L);
    If (R = R0) And (Pos(';', L) > 0) And (Pos(',', L) = 0) Then Sep := ';';
    If (R = R0) And (Pos(';', L) > Pos(',', L)) And (Pos(',', L) > 0) And (Pos('"', L) = 0) Then Sep := ';';
    ParseTextLine(L, C0, R, Sep, False);
    Inc(R);
  End;
  Close(F);
  ReadCSV := IOResult = 0;
End;

{ Transfert Importe : Texte (un libelle par ligne) ou Nombres }
Function ImportPRN(N : String; AsNumbers : Boolean) : Boolean;
Var F : Text; L : String; R : LongInt;
Begin
  ImportPRN := False;
  Assign(F, N);
  Reset(F);
  If IOResult <> 0 Then Exit;
  R := CurR;
  While Not Eof(F) And (R < MaxR) Do
  Begin
    ReadLn(F, L);
    If AsNumbers Then ParseTextLine(L, CurC, R, ',', True)
    Else If L <> '' Then SetLabel(CurC, R, '''' + Copy(L, 1, 240))
    Else EraseCell(CurC, R);
    Inc(R);
  End;
  Close(F);
  ImportPRN := True;
  Changed;
End;

{ ---- lecture des fichiers de Lotus ---- }

Function RdB(P : LongInt) : LongInt; Register;
Begin
  If (P >= 0) And (P < InLen) Then RdB := InB^[P] Else RdB := 0;
End;

Function RdInW(P : LongInt) : LongInt; Register;
Begin
  RdInW := RdB(P) Or (RdB(P + 1) Shl 8);
End;

Function RdInSW(P : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := RdInW(P);
  If W >= 32768 Then W := W - 65536;
  RdInSW := W;
End;

Function RdInD(P : LongInt) : Double;
Var B : TByte8; K : LongInt; D : Double;
Begin
  For K := 0 To 7 Do B[K] := RdB(P + K);
  Move(B, D, 8);
  RdInD := D;
End;

{ reel de 10 octets (x87) -> Double, sans instruction du x87 }
Function RdInExt(P : LongInt) : Double;
Var M, F : Double; K, E : LongInt; Neg : Boolean;
Begin
  M := 0;
  For K := 7 DownTo 0 Do M := M * 256.0 + RdB(P + K);
  E := RdInW(P + 8);
  Neg := (E And $8000) <> 0;
  E := (E And $7FFF);
  If (M = 0) Or (E = 0) Then
  Begin
    RdInExt := 0;
    Exit;
  End;
  If E = $7FFF Then
  Begin
    RdInExt := NaNValue;
    Exit;
  End;
  E := E - 16383 - 63;
  F := M;
  { sans depasser la capacite d'un Double (exceptions du x87 actives) }
  While E > 0 Do
  Begin
    If (E >= 30) And (F < 1.0E298) Then
    Begin
      F := F * 1073741824.0; E := E - 30;
    End
    Else If F < 8.0E307 Then
    Begin
      F := F * 2.0; Dec(E);
    End
    Else
    Begin
      RdInExt := NaNValue;
      Exit;
    End;
  End;
  While E < 0 Do
  Begin
    If E <= -30 Then
    Begin
      F := F / 1073741824.0; E := E + 30;
    End
    Else
    Begin
      F := F / 2.0; Inc(E);
    End;
    If F = 0 Then Break;
  End;
  If Neg Then F := -F;
  RdInExt := F;
End;

Function RdInStr(P, MaxL : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < MaxL) And (P + K < InLen) And (InB^[P + K] <> 0) And (Length(S) < 254) Do
  Begin
    S := S + Chr(InB^[P + K]);
    Inc(K);
  End;
  RdInStr := LicsToCp(S);
End;

Procedure RdInRange(P : LongInt; Var X : TRng);
Var C1, R1, C2, R2 : LongInt;
Begin
  C1 := RdInW(P); R1 := RdInW(P + 2); C2 := RdInW(P + 4); R2 := RdInW(P + 6);
  If (C1 >= MaxC) Or (C2 >= MaxC) Or (R1 >= MaxR) Or (R2 >= MaxR) Or (C1 > C2) Or (R1 > R2) Then NoRng(X)
  Else SetRng(X, C1, R1, C2, R2);
End;

Procedure RdGraph(P : LongInt; Var G : TGraph);
Var K : LongInt;
Begin
  ResetGraph(G);
  For K := 0 To 6 Do RdInRange(P + K * 8, G.R[K]);
  For K := 1 To 6 Do RdInRange(P + 56 + (K - 1) * 8, G.L[K]);
  G.GType := GraphTypeFromFile(RdB(P + 104));
  G.Grid := RdB(P + 105) And 3;
  G.Color := RdB(P + 106) <> 0;
  For K := 1 To 6 Do G.LineFmt[K] := RdB(P + 106 + K) And 3;
  For K := 1 To 6 Do G.LabPos[K] := RdB(P + 112 + K) Mod 5;
  G.XAuto := RdB(P + 119) = 0;
  G.XLow := RdInD(P + 120); G.XHigh := RdInD(P + 128);
  G.YAuto := RdB(P + 136) = 0;
  G.YLow := RdInD(P + 137); G.YHigh := RdInD(P + 145);
  If Not IsFinite(G.XLow) Then G.XLow := 0;
  If Not IsFinite(G.XHigh) Then G.XHigh := 0;
  If Not IsFinite(G.YLow) Then G.YLow := 0;
  If Not IsFinite(G.YHigh) Then G.YHigh := 0;
  For K := 0 To 3 Do G.Title[K] := Copy(RdInStr(P + 153 + K * 40, 40), 1, 39);
  For K := 1 To 6 Do G.Legend[K] := Copy(RdInStr(P + 313 + (K - 1) * 20, 20), 1, 19);
  G.XFmt := RdB(P + 433); G.YFmt := RdB(P + 434);
  G.Skip := RdInW(P + 435);
  If (G.Skip < 1) Or (G.Skip > 8192) Then G.Skip := 1;
End;

{ place une cellule lue (selon le mode Charge ou Associe) ; rend la
  cellule a remplir ou Nil }
Function LoadTarget(C, R : LongInt; IsNum : Boolean; D : Double) : PCell;
Var P : PCell; TC, TR : LongInt;
Begin
  LoadTarget := Nil;
  If LoadMode <> 0 Then
  Begin
    If RngOk(LoadFilter) Then
    Begin
      If Not InRng(LoadFilter, C, R) Then Exit;
      C := C - LoadFilter.C1; R := R - LoadFilter.R1;
    End;
    TC := C + LoadOffC; TR := R + LoadOffR;
    If (TC >= MaxC) Or (TR >= MaxR) Then Exit;
    If GlobProt And Not CanWrite(TC, TR) Then Exit;
    If LoadMode >= 2 Then
    Begin
      { Ajoute / Soustrait : seulement les valeurs, sur des cellules vides
        ou numeriques }
      If Not IsNum Then Exit;
      P := GetCell(TC, TR);
      If (P <> Nil) And (P^.Kind <> ckBlank) And (P^.Kind <> ckNumber) Then Exit;
      If (P = Nil) Or (P^.Kind = ckBlank) Then
      Begin
        If LoadMode = 2 Then SetNumber(TC, TR, D) Else SetNumber(TC, TR, -D);
      End
      Else If LoadMode = 2 Then P^.Num := P^.Num + D
      Else P^.Num := P^.Num - D;
      Exit;
    End;
    C := TC; R := TR;
  End;
  If (C < 0) Or (C >= MaxC) Or (R < 0) Or (R >= MaxR) Then Exit;
  P := PutCell(C, R);
  If P <> Nil Then ClearCellData(P);
  LoadTarget := P;
End;

{ place une formule lue (code de fichier .WK1 : adresses relatives a la
  cellule (C, R) du fichier) ; Fm < 0 : garde le format de la cellule }
Procedure PlaceFormula(C, R, Fm : LongInt; Var Code : Array Of Byte; N : LongInt; D : Double; IsNA : Boolean);
Var TC, TR : LongInt; Cell : PCell;
Begin
  { adresses du fichier -> forme interne ; Associe : nouvelle place }
  TC := C; TR := R;
  If LoadMode = 1 Then
  Begin
    If RngOk(LoadFilter) Then
    Begin
      TC := C - LoadFilter.C1; TR := R - LoadFilter.R1;
    End;
    TC := TC + LoadOffC; TR := TR + LoadOffR;
  End;
  TfKind := tfNorm; TfWks := LoadKind = ftWKS;
  TfCode(Code, N, C, R, TC, TR);
  N := CLen;
  Move(CBuf, Code[0], N);
  Cell := LoadTarget(C, R, IsFinite(D), D);
  If Cell <> Nil Then
  Begin
    Cell^.Kind := ckFormula;
    If Fm >= 0 Then Cell^.Fmt := Fm;
    SetCellCode(Cell, Code, N);
    If IsFinite(D) Then
    Begin
      Cell^.RK := vNum; Cell^.Num := D;
    End
    Else
    Begin
      Cell^.Num := 0;
      If IsNA Then Cell^.RK := vNA Else Cell^.RK := vErr;
    End;
  End;
End;

{ cellule deja lue en (C, R) du fichier (resultat texte d'une formule) }
Function LoadedCell(C, R : LongInt) : PCell;
Var TC, TR : LongInt;
Begin
  LoadedCell := Nil;
  If LoadMode = 0 Then LoadedCell := GetCell(C, R)
  Else If LoadMode = 1 Then
  Begin
    TC := C; TR := R;
    If RngOk(LoadFilter) Then
    Begin
      TC := C - LoadFilter.C1; TR := R - LoadFilter.R1;
    End;
    LoadedCell := GetCell(TC + LoadOffC, TR + LoadOffR);
  End;
End;

{ chaine LMBCS d'un .WK3/.WK4 : groupe 1 = page 850 (sans conversion) ;
  01h annonce un caractere du groupe 1 ; un autre prefixe de groupe
  donne ? }
Function RdInStr3(P, MaxL : LongInt) : String;
Var S : String; K, B : LongInt;
Begin
  S := '';
  K := 0;
  While (K < MaxL) And (P + K < InLen) And (InB^[P + K] <> 0) And (Length(S) < 254) Do
  Begin
    B := InB^[P + K];
    If B = 1 Then Inc(K)
    Else If B < 32 Then
    Begin
      S := S + '?';
      K := K + 2;
    End
    Else
    Begin
      S := S + Chr(B);
      Inc(K);
    End;
  End;
  RdInStr3 := S;
End;

Var
  LoadVer : LongInt;           { code du BOF (1000h .WK3, 1002h .WK4...) }

{ code d'une formule 3.x (InB, de P0, N octets ; cellule (FC, FR) du
  fichier) -> code de fichier .WK1 ; faux si une instruction n'a pas
  d'equivalent (autre feuille, fonction inconnue...) }
Function Wk3Code(P0, N, FC, FR : LongInt; Var Code : Array Of Byte; Var NOut : LongInt) : Boolean;
Var P, E, Op, K, V, Bits, R1, C1, R2, C2, S1, S2, Ix : LongInt; D : Double; Done, Bad : Boolean;
    S : String; Bt : TByte8;
Const Fct : Array[0..7] Of Double = (5000, 500, 0.05, 0.005, 0.0005, 0.00005, 0.0625, 0.015625);

  Procedure O(B : LongInt);
  Begin
    If NOut < MaxCode Then
    Begin
      Code[NOut] := B And 255;
      Inc(NOut);
    End
    Else Bad := True;
  End;

  Procedure OW(W : LongInt);
  Begin
    O(W And 255); O((W Shr 8) And 255);
  End;

  Procedure ONum(X : Double);
  Var J : LongInt;
  Begin
    If (Frac(X) = 0) And (X >= -32768.0) And (X <= 32767.0) Then
    Begin
      O($05); OW(Trunc(X) And $FFFF);
    End
    Else
    Begin
      O($00);
      Move(X, Bt, 8);
      For J := 0 To 7 Do O(Bt[J]);
    End;
  End;

  { adresse du fichier .WK1 : relative = decalage sur 8 bits (colonne)
    ou 13 bits (ligne), bit 15 a 1 }
  Procedure ORef(B3, R0, C0 : LongInt);
  Begin
    If (B3 And 1) <> 0 Then OW($8000 Or ((C0 - FC) And $FF)) Else OW(C0);
    If (B3 And 2) <> 0 Then OW($8000 Or ((R0 - FR) And $1FFF)) Else OW(R0);
  End;

  Function Need(K0 : LongInt) : Boolean;
  Begin
    Need := P + K0 <= E;
    If P + K0 > E Then Bad := True;
  End;

Begin
  Wk3Code := False;
  NOut := 0; Bad := False; Done := False;
  P := P0; E := P0 + N;
  If E > InLen Then E := InLen;
  While (P < E) And Not Done And Not Bad Do
  Begin
    Op := RdB(P);
    Inc(P);
    Case Op Of
      $00 :
        If Need(10) Then
        Begin
          D := RdInExt(P); P := P + 10;
          If IsFinite(D) Then ONum(D) Else Bad := True;
        End;
      $01 :
        If Need(5) Then
        Begin
          Bits := RdB(P); R1 := RdInW(P + 1); S1 := RdB(P + 3); C1 := RdB(P + 4);
          P := P + 5;
          If (S1 <> 0) Or (R1 >= MaxR) Then Bad := True
          Else
          Begin
            O($01); ORef(Bits, R1, C1);
          End;
        End;
      $02 :
        If Need(9) Then
        Begin
          Bits := RdB(P);
          R1 := RdInW(P + 1); S1 := RdB(P + 3); C1 := RdB(P + 4);
          R2 := RdInW(P + 5); S2 := RdB(P + 7); C2 := RdB(P + 8);
          P := P + 9;
          If (S1 <> 0) Or (S2 <> 0) Or (R1 >= MaxR) Or (R2 >= MaxR) Then Bad := True
          Else
          Begin
            O($02); ORef(Bits, R1, C1); ORef(Bits Shr 3, R2, C2);
          End;
        End;
      $03 :
        Begin
          O($03); Done := True;
        End;
      $04 : O($04);
      $05 :
        If LoadVer > $1002 Then Bad := True      { nombre sur 32 bits }
        Else If Need(2) Then
        Begin
          V := RdInW(P); P := P + 2;
          If (V And 1) = 0 Then
          Begin
            V := V Shr 1;
            If V >= 16384 Then V := V - 32768;
            D := V;
          End
          Else
          Begin
            Ix := (V Shr 1) And 7;
            V := V Shr 4;
            If V >= 2048 Then V := V - 4096;
            D := V * Fct[Ix];
          End;
          ONum(D);
        End;
      $06 :
        Begin
          K := P;
          While (K < E) And (RdB(K) <> 0) Do Inc(K);
          If K >= E Then Bad := True
          Else
          Begin
            S := RdInStr3(P, K - P);
            O($06);
            For V := 1 To Length(S) Do O(Ord(S[V]));
            O(0);
            P := K + 1;
          End;
        End;
      $07, $08 :
        Begin
          { nom de plage : cherche dans les noms du fichier }
          K := P;
          While (K < E) And (RdB(K) <> 0) Do Inc(K);
          If K >= E Then Bad := True
          Else
          Begin
            S := UpStr(Trim(RdInStr3(P, K - P)));
            If (S <> '') And (S[1] = '$') Then Delete(S, 1, 1);
            P := K + 1;
            Ix := -1;
            For K := 0 To FNNames - 1 Do
              If FNames[K] = S Then Ix := K;
            If Ix < 0 Then Bad := True
            Else
            Begin
              If Op = $07 Then Bits := 3 Or (3 Shl 3) Else Bits := 0;
              If (FNameR[Ix].C1 = FNameR[Ix].C2) And (FNameR[Ix].R1 = FNameR[Ix].R2) Then
              Begin
                O($01); ORef(Bits, FNameR[Ix].R1, FNameR[Ix].C1);
              End
              Else
              Begin
                O($02); ORef(Bits, FNameR[Ix].R1, FNameR[Ix].C1);
                ORef(Bits Shr 3, FNameR[Ix].R2, FNameR[Ix].C2);
              End;
            End;
          End;
        End;
      $09 : If Need(4) Then Begin P := P + 4; O($20); End;   { plage ERR }
      $0A : If Need(5) Then Begin P := P + 5; O($20); End;   { cellule ERR }
      $0E : O($08);
      $0F..$1B : O(Op - 6);
      $1C : O($16);
      $1D : O($17);
      $1E : O($18);
      $1F..$79 :
        If (Op >= $5B) And (Op <= $62) Then
        Begin
          { DSUM a DSTD, INDEX : 3 arguments seulement }
          If Need(1) Then
          Begin
            If RdB(P) <> 3 Then Bad := True Else O(Op);
            Inc(P);
          End;
        End
        Else If FnIndex(Op) < 0 Then Bad := True
        Else If FnVariable(Op) Then
        Begin
          If Need(1) Then
          Begin
            O(Op); O(RdB(P)); Inc(P);
          End;
        End
        Else O(Op);
      $83 :
        Begin
          { @TODAY : @INT(@NOW) }
          O($37); O($22);
        End;
    Else
      Bad := True;
    End;
  End;
  Wk3Code := Done And Not Bad;
End;

Procedure LoadCellRec(T, P, L : LongInt);
Var C, R, Fm, N, K, Ok2 : LongInt; Cell : PCell; D : Double; S : String; Code : Array[0..MaxCode + 15] Of Byte;
    TC, TR : LongInt; Valid : Boolean;
Begin
  Fm := RdB(P); C := RdInW(P + 1); R := RdInW(P + 3);
  If (C >= MaxC) Or (R >= MaxR) Then
  Begin
    Inc(LoadSkipped);
    Exit;
  End;
  Inc(LoadCells);
  Case T Of
    $0C :
      Begin
        Cell := LoadTarget(C, R, False, 0);
        If (Cell <> Nil) Then Cell^.Fmt := Fm;
      End;
    $0D :
      Begin
        D := RdInSW(P + 5);
        Cell := LoadTarget(C, R, True, D);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckNumber; Cell^.Num := D; Cell^.Fmt := Fm;
        End;
      End;
    $0E :
      Begin
        D := RdInD(P + 5);
        If Not IsFinite(D) Then D := 0;
        Cell := LoadTarget(C, R, True, D);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckNumber; Cell^.Num := D; Cell^.Fmt := Fm;
        End;
      End;
    $0F :
      Begin
        S := RdInStr(P + 5, L - 5);
        If (S = '') Or Not (S[1] In ['''', '"', '^', '\', '|']) Then S := '''' + S;
        Cell := LoadTarget(C, R, False, 0);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckLabel; Cell^.Fmt := Fm;
          SetCellTxt(Cell, S);
        End;
      End;
    $10 :
      Begin
        D := RdInD(P + 5);
        N := RdInW(P + 13);
        Valid := (N > 0) And (N <= MaxCode) And (15 + N <= L);
        If Valid Then
        Begin
          For K := 0 To N - 1 Do Code[K] := RdB(P + 15 + K);
          Valid := CodeValid(Code, N);
        End;
        If Valid Then
        Begin
          ConvCode(Code, N, False);
          PlaceFormula(C, R, Fm, Code, N, D, RdInW(P + 11) = $FFF8);
        End
        Else
        Begin
          { formule illisible : on garde sa valeur }
          Inc(LoadBadFormulas);
          If Not IsFinite(D) Then D := 0;
          Cell := LoadTarget(C, R, True, D);
          If Cell <> Nil Then
          Begin
            Cell^.Kind := ckNumber; Cell^.Num := D; Cell^.Fmt := Fm;
          End;
        End;
      End;
    $33 :
      Begin
        { resultat texte de la formule qui precede }
        Cell := GetCell(C, R);
        If LoadMode = 1 Then
        Begin
          TC := C; TR := R;
          If RngOk(LoadFilter) Then
          Begin
            TC := C - LoadFilter.C1; TR := R - LoadFilter.R1;
          End;
          Cell := GetCell(TC + LoadOffC, TR + LoadOffR);
        End
        Else If LoadMode <> 0 Then Cell := Nil;
        If (Cell <> Nil) And (Cell^.Kind = ckFormula) Then
        Begin
          Cell^.RK := vStr;
          SetCellTxt(Cell, RdInStr(P + 5, L - 5));
        End;
      End;
  End;
End;

{ enregistrements de cellules des .WK3/.WK4 : premiere feuille }
Procedure LoadWK3Rec(T, P, L : LongInt);
Var R, Sh, C, V, Ix, N : LongInt; D : Double; Cell : PCell; S : String; IsNA : Boolean;
    Code : Array[0..MaxCode + 15] Of Byte;
Const Fct : Array[0..7] Of Double = (5000, 500, 0.05, 0.005, 0.0005, 0.00005, 0.0625, 0.015625);
Begin
  R := RdInW(P); Sh := RdB(P + 2); C := RdB(P + 3);
  If (Sh <> 0) Or (R >= MaxR) Or (C >= MaxC) Then
  Begin
    Inc(LoadSkipped);
    Exit;
  End;
  Inc(LoadCells);
  Case T Of
    $14, $15 :
      Begin
        { cellule ERR ou NA : la formule @ERR ou @NA }
        Cell := LoadTarget(C, R, False, 0);
        If Cell <> Nil Then
        Begin
          If T = $15 Then Code[0] := $1F Else Code[0] := $20;
          Code[1] := $03;
          Cell^.Kind := ckFormula;
          SetCellCode(Cell, Code, 2);
          If T = $15 Then Cell^.RK := vNA Else Cell^.RK := vErr;
        End;
      End;
    $16 :
      Begin
        S := RdInStr3(P + 4, L - 4);
        If (S = '') Or Not (S[1] In ['''', '"', '^', '\', '|']) Then S := '''' + S;
        Cell := LoadTarget(C, R, False, 0);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckLabel; SetCellTxt(Cell, S);
        End;
      End;
    $17 :
      Begin
        D := RdInExt(P + 4);
        If Not IsFinite(D) Then D := 0;
        Cell := LoadTarget(C, R, True, D);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckNumber; Cell^.Num := D;
        End;
      End;
    $19 :
      Begin
        D := RdInExt(P + 4);
        IsNA := (RdInW(P + 12) And $8000) <> 0;
        If Wk3Code(P + 14, L - 14, C, R, Code, N) And CodeValid(Code, N) Then
          PlaceFormula(C, R, -1, Code, N, D, IsNA)
        Else
        Begin
          { formule sans equivalent : on garde sa valeur }
          Inc(LoadBadFormulas);
          If Not IsFinite(D) Then D := 0;
          Cell := LoadTarget(C, R, True, D);
          If Cell <> Nil Then
          Begin
            Cell^.Kind := ckNumber; Cell^.Num := D;
          End;
        End;
      End;
    $18 :
      Begin
        V := RdInW(P + 4);
        If (V And 1) = 0 Then
        Begin
          V := V Shr 1;
          If V >= 16384 Then V := V - 32768;
          D := V;
        End
        Else
        Begin
          Ix := (V Shr 1) And 7;
          V := V Shr 4;
          If V >= 2048 Then V := V - 4096;
          D := V * Fct[Ix];
        End;
        Cell := LoadTarget(C, R, True, D);
        If Cell <> Nil Then
        Begin
          Cell^.Kind := ckNumber; Cell^.Num := D;
        End;
      End;
    $1A :
      Begin
        { resultat texte de la formule qui precede ; sinon un libelle }
        S := RdInStr3(P + 4, L - 4);
        Cell := LoadedCell(C, R);
        If (Cell <> Nil) And (Cell^.Kind = ckFormula) Then
        Begin
          Cell^.RK := vStr;
          SetCellTxt(Cell, S);
        End
        Else
        Begin
          Cell := LoadTarget(C, R, False, 0);
          If Cell <> Nil Then
          Begin
            Cell^.Kind := ckLabel; SetCellTxt(Cell, '''' + S);
          End;
        End;
      End;
  End;
End;

{ format d'une cellule lue (enregistrement 0013h) : ne vide pas la
  cellule (l'ordre des enregistrements n'est pas fixe) }
Procedure FmtTarget(C, R, F : LongInt);
Var P : PCell; TC, TR : LongInt;
Begin
  If (LoadMode <> 0) And (LoadMode <> 1) Then Exit;
  TC := C; TR := R;
  If LoadMode = 1 Then
  Begin
    If RngOk(LoadFilter) Then
    Begin
      If Not InRng(LoadFilter, C, R) Then Exit;
      TC := C - LoadFilter.C1; TR := R - LoadFilter.R1;
    End;
    TC := TC + LoadOffC; TR := TR + LoadOffR;
    If GlobProt And Not CanWrite(TC, TR) Then Exit;
  End;
  If (TC < 0) Or (TC >= MaxC) Or (TR < 0) Or (TR >= MaxR) Then Exit;
  P := GetCell(TC, TR);
  If (P = Nil) And (F = FmtDefault) Then Exit;
  P := PutCell(TC, TR);
  If P <> Nil Then P^.Fmt := F;
End;

{ enregistrement 0013h : formats (sous-type 0 une ligne, 1 global,
  2 copie des formats d'une autre ligne) }
Procedure LoadWK3Fmt(P, L : LongInt);
Var Sub, R, C, O, E, F, N, K, R2 : LongInt; Rep : Boolean; Q : PCell;
Begin
  If RdB(P) <> 0 Then Exit;                 { autre feuille }
  Sub := RdB(P + 1);
  E := P + L;
  Case Sub Of
    0 :
      Begin
        R := RdInW(P + 2);
        If R >= MaxR Then Exit;
        C := 0;
        O := P + 4;
        While (O + 4 <= E) And (C < MaxC) Do
        Begin
          F := RdB(O);
          Rep := ((RdB(O + 3) And $80) <> 0) And (O + 4 < E);
          If Rep Then
          Begin
            N := 1 + RdB(O + 4);
            Inc(O);
          End
          Else N := 1;
          For K := 0 To N - 1 Do
            If C + K < MaxC Then FmtTarget(C + K, R, F);
          C := C + N;
          O := O + 4;
        End;
      End;
    1 :
      If (L >= 12) And (LoadMode = 0) Then
      Begin
        GlobFmt := RdB(P + 4);
        If (GlobFmt And $7F) = $7F Then GlobFmt := $71;
      End;
    2 :
      If (L >= 8) And (LoadMode = 0) And (RdInW(P + 4) = 0) Then
      Begin
        R := RdInW(P + 2); R2 := RdInW(P + 6);
        If (R < MaxR) And (R2 < MaxR) And (Rows[R2] <> Nil) Then
          For C := 0 To MaxC - 1 Do
          Begin
            Q := Rows[R2]^[C];
            If (Q <> Nil) And (Q^.Fmt <> FmtDefault) Then FmtTarget(C, R, Q^.Fmt);
          End;
      End;
  End;
End;

Function ReadFileBytes(N : String) : Boolean;
Var F : File; Sz, Got : LongInt;
Begin
  ReadFileBytes := False;
  If InB <> Nil Then
  Begin
    FreeMem(InB, InLen + 16);
    InB := Nil;
  End;
  InLen := 0;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  If (Sz < 0) Or (Sz > MaxFileBytes) Then
  Begin
    Close(F);
    Exit;
  End;
  GetMem(InB, Sz + 16);
  FillChar(InB^[0], Sz + 16, 0);
  Got := 0;
  If Sz > 0 Then BlockRead(F, InB^[0], Sz, Got);
  Close(F);
  If IOResult <> 0 Then Got := 0;
  InLen := Got;
  ReadFileBytes := True;
End;

{ genre d'un fichier d'apres son contenu }
Function DetectKind : LongInt;
Var V : LongInt;
Begin
  DetectKind := ftUnknown;
  If InLen < 6 Then Exit;
  If (RdInW(0) <> 0) Then Exit;
  V := RdInW(4);
  If V = $0404 Then DetectKind := ftWKS
  Else If (V = $0406) Or (V = $0405) Then DetectKind := ftWK1
  Else If (V >= $1000) And (V <= $1006) Then DetectKind := ftWK3;
End;

{ lit un fichier de Lotus (Charge ou Associe) ; rend un message ou '' }
Function LoadLotusFile(N : String) : String;
Var P, T, L, Kind, K, C, R, Cnt, C2, R2, Tmp : LongInt; Truncated, Pwd, GotEOF : Boolean; S : String; X : TRng;
    WinCC, WinCR, TCols, TRows, TC0, TR0 : LongInt;
Begin
  LoadLotusFile := '';
  If Not ReadFileBytes(N) Then
  Begin
    LoadLotusFile := 'Impossible de lire le fichier ' + N;
    Exit;
  End;
  Kind := DetectKind;
  If Kind = ftUnknown Then
  Begin
    LoadLotusFile := 'Ce n''est pas un fichier de Lotus 1-2-3 (.WK1, .WKS, .WK3, .WK4)';
    Exit;
  End;
  LoadKind := Kind;
  LoadVer := RdInW(4);
  LoadCells := 0; LoadSkipped := 0; LoadBadFormulas := 0;
  FNNames := 0;
  LoadCalcAuto := True;
  Truncated := False; Pwd := False; GotEOF := False;
  WinCC := -1; WinCR := -1; TCols := 0; TRows := 0; TC0 := 0; TR0 := 0;
  P := 0;
  Cnt := 0;
  While P + 4 <= InLen Do
  Begin
    T := RdInW(P); L := RdInW(P + 2);
    If P + 4 + L > InLen Then
    Begin
      Truncated := True;
      Break;
    End;
    P := P + 4;
    Inc(Cnt);
    If Kind = ftWK3 Then
    Begin
      Case T Of
        $01 : GotEOF := True;
        $02 : Pwd := True;
        $05 :
          If (L >= 10) And (LoadMode = 0) And (RdB(P) = 0) Then
          Begin
            WinCR := RdInW(P + 4); WinCC := RdB(P + 6);
            K := RdB(P + 7); If K < MaxC Then PaneLeft[0] := K;
            K := RdInW(P + 8); If K < MaxR Then PaneTop[0] := K;
          End;
        $06 :
          If (L >= 5) And (LoadMode = 0) And (RdB(P) = 0) Then
          Begin
            K := RdB(P + 4);
            If (K >= 1) And (K <= 240) Then DefColW := K;
          End;
        $07 :
          If (L >= 4) And (LoadMode = 0) And (RdB(P) = 0) And (RdB(P + 1) = 0) Then
            For K := 0 To (L - 4) Div 2 - 1 Do
            Begin
              C := RdB(P + 4 + 2 * K); R := RdB(P + 5 + 2 * K);
              If (R >= 1) And (R <= 240) Then ColW[C] := R;
            End;
        $09 :
          If (L >= 26) And (RdInW(P) = 0) And (RdB(P + 20) = 0) And (RdB(P + 24) = 0) Then
          Begin
            S := UpStr(Trim(RdInStr3(P + 2, 16)));
            C := RdB(P + 21); R := RdInW(P + 18);
            C2 := RdB(P + 25); R2 := RdInW(P + 22);
            If (S <> '') And (R < MaxR) And (R2 < MaxR) Then
            Begin
              If C > C2 Then Begin Tmp := C; C := C2; C2 := Tmp; End;
              If R > R2 Then Begin Tmp := R; R := R2; R2 := Tmp; End;
              SetRng(X, C, R, C2, R2);
              If FNNames < MaxNames Then
              Begin
                FNames[FNNames] := Copy(S, 1, 15); FNameR[FNNames] := X;
                Inc(FNNames);
              End;
              If LoadMode = 0 Then
                If Not AddName(S, X.C1, X.R1, X.C2, X.R2) Then Inc(LoadSkipped);
            End;
          End;
        $13 : If L >= 2 Then LoadWK3Fmt(P, L);
        $14, $15 : If L >= 4 Then LoadWK3Rec(T, P, L) Else Inc(LoadSkipped);
        $16, $1A : If L >= 5 Then LoadWK3Rec(T, P, L) Else Inc(LoadSkipped);
        $17, $19 : If L >= 14 Then LoadWK3Rec(T, P, L) Else Inc(LoadSkipped);
        $18 : If L >= 6 Then LoadWK3Rec(T, P, L) Else Inc(LoadSkipped);
      End;
    End
    Else
      Case T Of
        $01 : GotEOF := True;
        $02 : If L >= 1 Then LoadCalcAuto := RdB(P) <> 0;
        $03 :
          If (L >= 1) And (LoadMode = 0) Then
            Case RdB(P) Of
              0 : RecalcOrder := 0;
              1 : RecalcOrder := 1;
            Else
              RecalcOrder := 2;
            End;
        $05 : If (L >= 1) And (LoadMode = 0) Then SyncScroll := RdB(P) <> 0;
        $07 :
          If (L >= 24) And (LoadMode = 0) Then
          Begin
            WinCC := RdInW(P); WinCR := RdInW(P + 2);
            GlobFmt := RdB(P + 4);
            If (GlobFmt And $7F) = $7F Then GlobFmt := $71;
            K := RdInW(P + 6);
            If (K >= 1) And (K <= 240) Then DefColW := K;
            K := RdInW(P + 12); If K < MaxC Then PaneLeft[0] := K;
            K := RdInW(P + 14); If K < MaxR Then PaneTop[0] := K;
            TCols := RdInW(P + 16); TRows := RdInW(P + 18);
            TC0 := RdInW(P + 20); TR0 := RdInW(P + 22);
          End;
        $08 :
          If (L >= 3) And (LoadMode = 0) Then
          Begin
            C := RdInW(P);
            If (C < MaxC) And (RdB(P + 2) >= 1) And (RdB(P + 2) <= 240) Then ColW[C] := RdB(P + 2);
          End;
        $64 :
          If (L >= 32) And (LoadMode = 0) Then
            For C := 0 To MaxC - 1 Do
              ColHide[C] := (RdB(P + C Div 8) And (1 Shl (C Mod 8))) <> 0;
        $0B :
          If L >= 24 Then
          Begin
            S := UpStr(Trim(RdInStr(P, 16)));
            RdInRange(P + 16, X);
            If (S <> '') And RngOk(X) Then
            Begin
              If FNNames < MaxNames Then
              Begin
                FNames[FNNames] := Copy(S, 1, 15); FNameR[FNNames] := X;
                Inc(FNNames);
              End;
              If LoadMode = 0 Then
                If Not AddName(S, X.C1, X.R1, X.C2, X.R2) Then Inc(LoadSkipped);
            End;
          End;
        $0C : If L >= 5 Then LoadCellRec(T, P, L) Else Inc(LoadSkipped);
        $0D : If L >= 7 Then LoadCellRec(T, P, L) Else Inc(LoadSkipped);
        $0E : If L >= 13 Then LoadCellRec(T, P, L) Else Inc(LoadSkipped);
        $0F, $33 : If L >= 6 Then LoadCellRec(T, P, L) Else Inc(LoadSkipped);
        $10 : If L >= 15 Then LoadCellRec(T, P, L) Else Inc(LoadSkipped);
        $18 : If (L >= 25) And (LoadMode = 0) Then
              Begin
                LastTable := RdB(P);
                RdInRange(P + 1, SR[srTable]); RdInRange(P + 9, SR[srTIn1]); RdInRange(P + 17, SR[srTIn2]);
              End;
        $19 : If (L >= 25) And (LoadMode = 0) Then
              Begin
                RdInRange(P, SR[srQIn]); RdInRange(P + 8, SR[srQOut]); RdInRange(P + 16, SR[srQCrit]);
                LastQuery := RdB(P + 24);
                If LastQuery > 4 Then LastQuery := 0;
              End;
        $1A : If (L >= 8) And (LoadMode = 0) Then RdInRange(P, SR[srPrint]);
        $1B : If (L >= 8) And (LoadMode = 0) Then RdInRange(P, SR[srSort]);
        $1C : If (L >= 8) And (LoadMode = 0) Then RdInRange(P, SR[srFill]);
        $1D : If (L >= 9) And (LoadMode = 0) Then
              Begin
                RdInRange(P, SR[srKey1]); Key1Desc := RdB(P + 8) <> 0;
              End;
        $23 : If (L >= 9) And (LoadMode = 0) Then
              Begin
                RdInRange(P, SR[srKey2]); Key2Desc := RdB(P + 8) <> 0;
              End;
        $20 : If (L >= 16) And (LoadMode = 0) Then
              Begin
                RdInRange(P, SR[srDistV]); RdInRange(P + 8, SR[srDistB]);
              End;
        $24 : If (L >= 1) And (LoadMode = 0) Then GlobProt := RdB(P) <> 0;
        $25 : If LoadMode = 0 Then PrnFooter := RdInStr(P, L);
        $26 : If LoadMode = 0 Then PrnHeader := RdInStr(P, L);
        $27 : If LoadMode = 0 Then PrnSetup := RdInStr(P, L);
        $28 : If (L >= 10) And (LoadMode = 0) Then
              Begin
                PrnLeft := RdInW(P); PrnRight := RdInW(P + 2); PrnPageLen := RdInW(P + 4);
                PrnTop := RdInW(P + 6); PrnBottom := RdInW(P + 8);
                If (PrnLeft > 240) Or (PrnRight > 240) Or (PrnRight <= PrnLeft) Then
                Begin
                  PrnLeft := 4; PrnRight := 76;
                End;
                If (PrnPageLen < 10) Or (PrnPageLen > 100) Then PrnPageLen := 66;
                If PrnTop > 32 Then PrnTop := 2;
                If PrnBottom > 32 Then PrnBottom := 2;
              End;
        $29 : If (L >= 1) And (LoadMode = 0) Then
                If Chr(RdB(P)) In ['''', '"', '^'] Then GlobLabel := Chr(RdB(P));
        $2D : If (L >= 437) And (LoadMode = 0) Then RdGraph(P, Gr);
        $2E : If (L >= 453) And (LoadMode = 0) And (NGraphs < MaxGraphs) Then
              Begin
                GrName[NGraphs] := Copy(UpStr(Trim(RdInStr(P, 16))), 1, 15);
                RdGraph(P + 16, GrSaved[NGraphs]);
                If GrName[NGraphs] <> '' Then Inc(NGraphs);
              End;
        $2F : If (L >= 1) And (LoadMode = 0) Then
              Begin
                IterCount := RdB(P);
                If (IterCount < 1) Or (IterCount > 50) Then IterCount := 1;
              End;
        $30 : If (L >= 1) And (LoadMode = 0) Then PrnUnformatted := RdB(P) <> 0;
        $4B : Pwd := True;
      End;
    If Pwd Then Break;
    P := P + L;
    If GotEOF Then Break;
  End;
  If Pwd Then
  Begin
    LoadLotusFile := 'Fichier prot' + #130 + 'g' + #130 + ' par un mot de passe : non lu';
    Exit;
  End;
  If LoadMode = 0 Then
  Begin
    RecalcAuto := LoadCalcAuto;
    If (WinCC >= 0) And (WinCC < MaxC) And (WinCR >= 0) And (WinCR < MaxR) Then
    Begin
      CurC := WinCC; CurR := WinCR;
    End;
    If (TRows > 0) And (TRows < 200) And (TR0 + TRows < MaxR) Then
    Begin
      TitleKind := TitleKind Or 1; TitleR0 := TR0; TitleRN := TRows;
    End;
    If (TCols > 0) And (TCols < 100) And (TC0 + TCols < MaxC) Then
    Begin
      TitleKind := TitleKind Or 2; TitleC0 := TC0; TitleCN := TCols;
    End;
  End;
  S := '';
  If Truncated Or Not GotEOF Then S := 'Fichier tronqu' + #130;
  If LoadSkipped > 0 Then
  Begin
    If S <> '' Then S := S + ', ';
    S := S + IStr(LoadSkipped) + ' enregistrement(s) ignor' + #130 + '(s)';
  End;
  If LoadBadFormulas > 0 Then
  Begin
    If S <> '' Then S := S + ', ';
    S := S + IStr(LoadBadFormulas) + ' formule(s) remplac' + #130 + 'e(s) par leur valeur';
  End;
  LoadMsg := S;
  If S <> '' Then LoadWarn := 1 Else LoadWarn := 0;
End;

Function KindOfName(N : String) : LongInt;
Var E : String;
Begin
  E := ExtOf(N);
  If E = '.WKS' Then KindOfName := ftWKS
  Else If E = '.WK3' Then KindOfName := ftWK3
  Else If E = '.WK4' Then KindOfName := ftWK4
  Else If (E = '.CSV') Or (E = '.TXT') Or (E = '.PRN') Then KindOfName := ftCSV
  Else KindOfName := ftWK1;
End;

{ Transfert Charge ; rend '' ou un message d'erreur }
Function LoadSheet(N : String) : String;
Var M : String; K : LongInt;
Begin
  LoadSheet := '';
  If ExtOf(N) = '' Then
    If Not FileExists(N) Then
    Begin
      If FileExists(N + '.WK1') Then N := N + '.WK1'
      Else If FileExists(N + '.WKS') Then N := N + '.WKS'
      Else If FileExists(N + '.WK3') Then N := N + '.WK3'
      Else If FileExists(N + '.WK4') Then N := N + '.WK4'
      Else N := N + '.WK1';
    End;
  If Not FileExists(N) Then
  Begin
    LoadSheet := 'Fichier introuvable : ' + N;
    Exit;
  End;
  ResetSheet;
  LoadMode := 0;
  NoRng(LoadFilter);
  LoadMsg := ''; LoadWarn := 0;
  If KindOfName(N) = ftCSV Then
  Begin
    If Not ReadCSV(N, 0, 0) Then M := 'Impossible de lire ' + N Else M := '';
  End
  Else M := LoadLotusFile(N);
  If (M <> '') Then
  Begin
    ResetSheet;
    LoadSheet := M;
    Exit;
  End;
  FileName := N;
  If KindOfName(N) = ftCSV Then FileName := ChangeExt(N, '.WK1');
  Recalc;
  If Not LoadCalcAuto Then NeedCalc := False;
  Modified := False;
  K := FindName('\0');
  If K >= 0 Then K := K;
End;

{ Transfert Associe ; Mode 1 Copie, 2 Ajoute, 3 Soustrait ; Rng nom ou
  adresse d'un champ du fichier ('' : fichier entier) }
Function CombineFile(N : String; Mode0 : LongInt; RngText0 : String) : String;
Var M : String; K, P, C1, R1, C2, R2 : LongInt; AC, AR : Boolean; X : TRng;
Begin
  CombineFile := '';
  If (ExtOf(N) = '') And Not FileExists(N) Then N := N + '.WK1';
  If Not FileExists(N) Then
  Begin
    CombineFile := 'Fichier introuvable : ' + N;
    Exit;
  End;
  NoRng(LoadFilter);
  If RngText0 <> '' Then
  Begin
    { le nom est cherche dans les noms du fichier : premiere lecture }
    LoadMode := 9;
    LoadOffC := MaxC; LoadOffR := MaxR;
    SetRng(LoadFilter, 0, 0, 0, 0);
    M := LoadLotusFile(N);
    NoRng(LoadFilter);
    For K := 0 To FNNames - 1 Do
      If FNames[K] = UpStr(RngText0) Then LoadFilter := FNameR[K];
    If Not RngOk(LoadFilter) Then
    Begin
      P := 1;
      If ParseAddr(RngText0, P, C1, R1, AC, AR) Then
      Begin
        C2 := C1; R2 := R1;
        If (P <= Length(RngText0)) And (RngText0[P] = '.') Then
        Begin
          While (P <= Length(RngText0)) And (RngText0[P] = '.') Do Inc(P);
          If ParseAddr(RngText0, P, C2, R2, AC, AR) Then ;
        End;
        SetRng(X, C1, R1, C2, R2);
        LoadFilter := X;
      End;
    End;
    If Not RngOk(LoadFilter) Then
    Begin
      CombineFile := 'Champ introuvable dans le fichier : ' + RngText0;
      Exit;
    End;
  End;
  LoadMode := Mode0;
  LoadOffC := CurC; LoadOffR := CurR;
  If KindOfName(N) = ftCSV Then
  Begin
    If Not ReadCSV(N, CurC, CurR) Then M := 'Impossible de lire ' + N Else M := '';
  End
  Else M := LoadLotusFile(N);
  LoadMode := 0;
  NoRng(LoadFilter);
  Changed;
  CombineFile := M;
End;

{ Transfert Sauve / Extrait }
Function SaveSheetAs(N : String; X : TRng; Offset, Values : Boolean) : Boolean;
Var Kind : LongInt;
Begin
  Kind := KindOfName(N);
  SaveMsg := '';
  If Kind = ftCSV Then SaveSheetAs := WriteCSV(N, X)
  Else If (Kind = ftWK3) Or (Kind = ftWK4) Then SaveSheetAs := WriteLotus3(N, Kind, X, Offset, Values)
  Else SaveSheetAs := WriteLotus(N, Kind, X, Offset, Values);
End;

Function SaveSheet(N : String) : Boolean;
Var X : TRng;
Begin
  SetRng(X, 0, 0, MaxC - 1, MaxR - 1);
  SaveSheet := SaveSheetAs(N, X, False, False);
End;

{ ---- listes de fichiers ---- }

Procedure ListFiles(Mask : String);
Var SR : SearchRec; I, J : LongInt; T : String[40];
Begin
  NFList := 0;
  FindFirst(Mask, AnyFile, SR);
  While (DosError = 0) And (NFList < MaxFiles) Do
  Begin
    If (SR.Attr And (Directory Or VolumeID)) = 0 Then
    Begin
      FList[NFList] := SR.Name;
      Inc(NFList);
    End;
    FindNext(SR);
  End;
  For I := 1 To NFList - 1 Do
  Begin
    T := FList[I];
    J := I - 1;
    While (J >= 0) And (UpStr(FList[J]) > UpStr(T)) Do
    Begin
      FList[J + 1] := FList[J];
      Dec(J);
    End;
    FList[J + 1] := T;
  End;
End;

Var
  FileItems : Array[0..MaxFiles - 1] Of String;

Procedure ListSheetFiles;
Var K, N : LongInt; Masks : Array[0..3] Of String[8]; Save : Array[0..MaxFiles - 1] Of String[40];
    T : LongInt;
Begin
  Masks[0] := '*.WK1'; Masks[1] := '*.WKS'; Masks[2] := '*.WK3'; Masks[3] := '*.WK4';
  N := 0;
  For T := 0 To 3 Do
  Begin
    ListFiles(Masks[T]);
    For K := 0 To NFList - 1 Do
      If N < MaxFiles Then
      Begin
        Save[N] := FList[K];
        Inc(N);
      End;
  End;
  { sous Linux, les noms en minuscules }
{$IFNDEF OS2PC}
  ListFiles('*.wk1');
  For K := 0 To NFList - 1 Do
    If N < MaxFiles Then
    Begin
      Save[N] := FList[K];
      Inc(N);
    End;
{$ENDIF}
  NFList := N;
  For K := 0 To N - 1 Do
  Begin
    FList[K] := Save[K];
    FileItems[K] := Save[K];
  End;
End;

Procedure LoadFileItems;
Var K : LongInt;
Begin
  For K := 0 To NFList - 1 Do FileItems[K] := FList[K];
End;

{ ==================================================================== }
{ Partie 11 - Impression : imprimante (PRN, spouleur) ou fichier .PRN  }
{ ==================================================================== }
{ Comme l'original : le champ est decoupe en bandes de colonnes qui
  tiennent entre les marges, chaque page a sa marge du haut, son en-tete
  (et deux lignes vides), le corps, deux lignes vides et le pied, puis
  la marge du bas. Un libelle |:: dans la premiere colonne du champ force
  un saut de page ; une ligne dont la premiere cellule commence par | n'est
  pas imprimee. Les bordures (lignes repetees en haut, colonnes repetees
  a gauche) sont ajoutees a chaque page. }

Var
  PrnF : File;
  PrnBuf : Array[0..4095] Of Byte;
  PrnBufN : LongInt;
  PrnHeaderDone : Boolean;
  PrnLines : LongInt;          { lignes ecrites (essais) }

Procedure PrnFlush;
Var Wr : LongInt;
Begin
  If Not PrnOpen Then
  Begin
    PrnBufN := 0;
    Exit;
  End;
  If PrnBufN > 0 Then
  Begin
    BlockWrite(PrnF, PrnBuf, PrnBufN, Wr);
    If (IOResult <> 0) Or (Wr <> PrnBufN) Then PrnErr := True;
  End;
  PrnBufN := 0;
End;

Procedure PrnChar(C : Char);
Begin
  If PrnBufN >= SizeOf(PrnBuf) Then PrnFlush;
  PrnBuf[PrnBufN] := Ord(C);
  Inc(PrnBufN);
End;

Procedure PrnRaw(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PrnChar(S[K]);
End;

Procedure PrnLn(S : String);
Begin
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  PrnRaw(S);
  PrnChar(#13); PrnChar(#10);
  Inc(PrnLines);
End;

Function PrnStart : Boolean;
Begin
  PrnStart := False;
  PrnErr := False;
  PrnBufN := 0;
  If PrnToFile Then Assign(PrnF, PrnFile) Else Assign(PrnF, PrnDevice);
  Rewrite(PrnF, 1);
  If IOResult <> 0 Then
  Begin
    PrnOpen := False;
    Exit;
  End;
  PrnOpen := True;
  PrnPage := 1;
  PrnLineOnPage := 0;
  PrnHeaderDone := False;
  PrnLines := 0;
  PrnStart := True;
End;

Procedure PrnStop;
Begin
  If Not PrnOpen Then Exit;
  PrnFlush;
  Close(PrnF);
  If IOResult <> 0 Then PrnErr := True;
  PrnOpen := False;
End;

{ chaine de setup : \027 -> caractere 27 }
Function SetupBytes(S : String) : String;
Var K, V, E : LongInt; O : String;
Begin
  O := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K + 3 <= Length(S)) And IsDigit(S[K + 1]) And IsDigit(S[K + 2]) And IsDigit(S[K + 3]) Then
    Begin
      Val(Copy(S, K + 1, 3), V, E);
      O := O + Chr(V And 255);
      K := K + 4;
    End
    Else
    Begin
      O := O + S[K];
      Inc(K);
    End;
  End;
  SetupBytes := O;
End;

{ en-tete ou pied : gauche|centre|droite, # numero de page, @ date }
Function HeadText(S : String; W : LongInt) : String;
Var Parts : Array[0..2] Of String; N, K, C, R : LongInt; T, L : String; Y, M, D, Dw : Word;
    P : PCell; AC, AR : Boolean;
Begin
  If (S <> '') And (S[1] = '\') Then
  Begin
    { \A1 : contenu de la cellule }
    K := 2;
    T := Copy(S, 2, 255);
    K := 1;
    If ParseAddr(T, K, C, R, AC, AR) Then
    Begin
      P := GetCell(C, R);
      If (P <> Nil) And (P^.Kind = ckLabel) Then S := Copy(CellTxt(P), 2, 255)
      Else If (P <> Nil) And (P^.Kind = ckFormula) And (P^.RK = vStr) Then S := CellTxt(P)
      Else S := '';
    End;
  End;
  GetDate(Y, M, D, Dw);
  T := '';
  For K := 1 To Length(S) Do
    If S[K] = '#' Then T := T + IStr(PrnPage)
    Else If S[K] = '@' Then T := T + Two(D) + '-' + MonthAbbr(M) + '-' + Two(Y)
    Else T := T + S[K];
  N := 0; Parts[0] := ''; Parts[1] := ''; Parts[2] := '';
  For K := 1 To Length(T) Do
    If (T[K] = '|') And (N < 2) Then Inc(N)
    Else Parts[N] := Parts[N] + T[K];
  If W < 1 Then W := 1;
  L := Copy(Parts[0], 1, W);
  If Parts[1] <> '' Then
  Begin
    C := (W - Length(Parts[1])) Div 2;
    While Length(L) < C Do L := L + ' ';
    L := L + Parts[1];
  End;
  If Parts[2] <> '' Then
  Begin
    C := W - Length(Parts[2]);
    While Length(L) < C Do L := L + ' ';
    L := L + Parts[2];
  End;
  HeadText := Copy(L, 1, W);
End;

Function BodyLines : LongInt;
Var N : LongInt;
Begin
  N := PrnPageLen - PrnTop - PrnBottom;
  If PrnHeader <> '' Then N := N - 3 Else N := N - 3;
  N := N - 3;
  If N < 1 Then N := 1;
  BodyLines := N;
End;

Procedure PageTop;
Var K : LongInt;
Begin
  If PrnUnformatted Then Exit;
  For K := 1 To PrnTop Do PrnLn('');
  PrnLn(Spaces(PrnLeft) + HeadText(PrnHeader, PrnRight - PrnLeft));
  PrnLn('');
  PrnLn('');
  PrnLineOnPage := 0;
  PrnHeaderDone := True;
End;

{ fin de page : complete le corps, pied, marge du bas }
Procedure PageEnd;
Var K : LongInt;
Begin
  If PrnUnformatted Then
  Begin
    PrnHeaderDone := False;
    Exit;
  End;
  If Not PrnHeaderDone Then PageTop;
  While PrnLineOnPage < BodyLines Do
  Begin
    PrnLn('');
    Inc(PrnLineOnPage);
  End;
  PrnLn('');
  PrnLn('');
  PrnLn(Spaces(PrnLeft) + HeadText(PrnFooter, PrnRight - PrnLeft));
  For K := 1 To PrnBottom Do PrnLn('');
  Inc(PrnPage);
  PrnLineOnPage := 0;
  PrnHeaderDone := False;
End;

Procedure BodyLine(S : String);
Begin
  If Not PrnHeaderDone Then PageTop;
  PrnLn(Spaces(PrnLeft) + S);
  Inc(PrnLineOnPage);
  If Not PrnUnformatted And (PrnLineOnPage >= BodyLines) Then PageEnd;
End;

{ ligne imprimee des colonnes C1..C2 de la ligne R (comme l'ecran) }
Function PrintRowText(R, C1, C2 : LongInt) : String;
Var C, W, K, Xe : LongInt; P : PCell; S, L : String; Spill : Boolean; Busy : Array[0..MaxC - 1] Of Boolean;
Begin
  L := '';
  For C := C1 To C2 Do Busy[C] := False;
  For C := C1 To C2 Do
  Begin
    If ColHide[C] Then Continue;
    W := ColWidth(C);
    P := GetCell(C, R);
    If ((P = Nil) Or (P^.Kind = ckBlank)) And Busy[C] Then Continue;
    S := CellShow(P, C, R, W, Spill);
    If Spill Then
    Begin
      Xe := W; K := C + 1;
      While (K <= C2) And (Xe < Length(S)) Do
      Begin
        If Filled(K, R) Then Break;
        Busy[K] := True;
        If Not ColHide[K] Then Xe := Xe + ColWidth(K);
        Inc(K);
      End;
      S := Copy(S, 1, Xe);
    End;
    If Length(L) + Length(S) > 255 Then S := Copy(S, 1, 255 - Length(L));
    L := L + S;
  End;
  PrintRowText := L;
End;

Procedure PrintGo;
Var X, BC, BR : TRng; Width, C, C2, Wd, R, K, SC, BCW : LongInt; P : PCell; S, Lab : String;
    HasBC, HasBR : Boolean;
Begin
  X := SR[srPrint];
  If Not RngOk(X) Then
  Begin
    ErrorMsg('Aucun champ d''impression d' + #130 + 'fini');
    Exit;
  End;
  If Not PrnOpen Then
    If Not PrnStart Then
    Begin
      ErrorMsg('Impossible d''ouvrir ' + PrnDevice);
      Exit;
    End;
  If NeedCalc Then Recalc;
  If PrnSetup <> '' Then PrnRaw(SetupBytes(PrnSetup));
  BC := SR[srBordC]; BR := SR[srBordR];
  HasBC := RngOk(BC); HasBR := RngOk(BR);
  Width := PrnRight - PrnLeft;
  If Width < 1 Then Width := 1;
  If PrnFormulas Then
  Begin
    { Autres Formules : une ligne par cellule }
    For R := X.R1 To X.R2 Do
      For C := X.C1 To X.C2 Do
      Begin
        P := GetCell(C, R);
        If (P = Nil) Or (P^.Kind = ckBlank) Then Continue;
        S := CellPanelText(C, R);
        BodyLine(Copy(S, 1, Width));
      End;
    PrnFlush;
    Exit;
  End;
  BCW := 0;
  If HasBC Then
    For C := BC.C1 To BC.C2 Do
      If Not ColHide[C] Then BCW := BCW + ColWidth(C);
  SC := X.C1;
  While SC <= X.C2 Do
  Begin
    { bande de colonnes qui tient entre les marges }
    C2 := SC; Wd := BCW;
    While C2 <= X.C2 Do
    Begin
      If Not ColHide[C2] Then
      Begin
        If (Wd + ColWidth(C2) > Width) And (C2 > SC) Then Break;
        Wd := Wd + ColWidth(C2);
      End;
      Inc(C2);
    End;
    Dec(C2);
    For R := X.R1 To X.R2 Do
    Begin
      P := GetCell(X.C1, R);
      If (P <> Nil) And (P^.Kind = ckLabel) Then
      Begin
        Lab := CellTxt(P);
        If Copy(Lab, 1, 3) = '|::' Then
        Begin
          If Not PrnUnformatted Then PageEnd;
          Continue;
        End;
        If Copy(Lab, 1, 1) = '|' Then Continue;
      End;
      { bordures des lignes au debut de chaque page }
      If HasBR And (PrnLineOnPage = 0) Then
        For K := BR.R1 To BR.R2 Do
        Begin
          S := '';
          If HasBC Then S := PrintRowText(K, BC.C1, BC.C2);
          S := PadR(S, BCW) + PrintRowText(K, SC, C2);
          BodyLine(Copy(S, 1, Width));
        End;
      S := '';
      If HasBC Then S := PadR(PrintRowText(R, BC.C1, BC.C2), BCW);
      S := S + PrintRowText(R, SC, C2);
      BodyLine(Copy(S, 1, Width));
    End;
    SC := C2 + 1;
  End;
  PrnFlush;
  If PrnErr Then ErrorMsg('Erreur d''impression');
End;

{ Impression Page : saut de page (pied et marge) }
Procedure PrintPage;
Begin
  If Not PrnOpen Then
    If Not PrnStart Then Exit;
  If PrnUnformatted Then PrnChar(#12) Else PageEnd;
  PrnFlush;
End;

Procedure PrintLine;
Begin
  If Not PrnOpen Then
    If Not PrnStart Then Exit;
  BodyLine('');
  PrnFlush;
End;

Procedure PrintAlign;
Begin
  PrnPage := 1;
  PrnLineOnPage := 0;
  PrnHeaderDone := False;
End;

{ ==================================================================== }
{ Partie 12 - Graphiques en mode texte (Ligne, Barres, XY, Empile,     }
{             Secteur)                                                 }
{ ==================================================================== }
{ Le graphique est dessine sur tout l'ecran avec les caracteres de la
  page de code 850 (blocs pleins et trames, traits), ce qui marche aussi
  bien dans une session plein ecran que dans une fenetre OS/2. }

Const
  MaxPts = 400;
  SerChar : Array[1..6] Of Char = (#219, #178, #177, #176, #254, #240);
  SerSym : Array[1..6] Of Char = ('o', '+', '*', 'x', '#', '@');
  SerCol : Array[1..6] Of Byte = ($0C, $0A, $0B, $0E, $0D, $09);
  SerBW : Array[1..6] Of Byte = ($0F, $07, $0F, $07, $0F, $07);

Var
  GVal : Array[0..6, 0..MaxPts - 1] Of Double;
  GHas : Array[0..6, 0..MaxPts - 1] Of Boolean;
  GCnt : Array[0..6] Of LongInt;
  GLab : Array[0..MaxPts - 1] Of String[16];
  GN : LongInt;

{ texte d'un titre ou d'une legende ; \A1 : contenu de la cellule }
Function GraphText(S : String) : String;
Var K, C, R : LongInt; AC, AR : Boolean; P : PCell; T : String;
Begin
  If (Length(S) > 1) And (S[1] = '\') Then
  Begin
    T := Copy(S, 2, 255);
    K := 1;
    If ParseAddr(T, K, C, R, AC, AR) Then
    Begin
      P := GetCell(C, R);
      S := '';
      If P <> Nil Then
        Case P^.Kind Of
          ckLabel : S := Copy(CellTxt(P), 2, 255);
          ckNumber : S := NumShort(P^.Num);
          ckFormula : If P^.RK = vStr Then S := CellTxt(P) Else If P^.RK = vNum Then S := NumShort(P^.Num);
        End;
    End
    Else
    Begin
      K := FindName(T);
      If K >= 0 Then S := GraphText('\' + CellName(NmR[K].C1, NmR[K].R1));
    End;
  End;
  GraphText := S;
End;

{ valeurs d'une plage (ligne par ligne) }
Procedure GatherRange(Var X : TRng; S : LongInt);
Var R, C, N : LongInt; V : TVal;
Begin
  N := 0;
  If RngOk(X) Then
    For R := X.R1 To X.R2 Do
      For C := X.C1 To X.C2 Do
        If N < MaxPts Then
        Begin
          CellValue(C, R, V);
          GHas[S, N] := V.K = vNum;
          If V.K = vNum Then GVal[S, N] := V.N Else GVal[S, N] := 0;
          If S = 0 Then
          Begin
            If V.K = vStr Then GLab[N] := Copy(V.S, 1, 16)
            Else If V.K = vNum Then GLab[N] := Copy(NumShort(V.N), 1, 16)
            Else GLab[N] := '';
          End;
          Inc(N);
        End;
  GCnt[S] := N;
End;

Procedure GatherAll;
Var S : LongInt;
Begin
  If NeedCalc Then Recalc;
  For S := 0 To 6 Do GatherRange(Gr.R[S], S);
  GN := 0;
  For S := 1 To 6 Do
    If GCnt[S] > GN Then GN := GCnt[S];
  If GCnt[0] > GN Then
    If Gr.GType = 4 Then GN := GN Else GN := MaxI(GN, 0);
  For S := 0 To MaxPts - 1 Do
    If S >= GCnt[0] Then GLab[S] := '';
End;

{ graduation "ronde" }
Procedure NiceScale(Lo, Hi : Double; Var A, B, Stp : Double);
Var R, M, P : Double;
Begin
  If Hi < Lo Then
  Begin
    R := Hi; Hi := Lo; Lo := R;
  End;
  If Hi = Lo Then
  Begin
    If Hi = 0 Then Hi := 1 Else If Hi > 0 Then Lo := 0 Else Hi := 0;
  End;
  R := Hi - Lo;
  P := Pow10(Trunc(FloorD(Log10D(R / 5))));
  M := R / 5 / P;
  If M <= 1 Then Stp := P
  Else If M <= 2 Then Stp := 2 * P
  Else If M <= 5 Then Stp := 5 * P
  Else Stp := 10 * P;
  A := FloorD(Lo / Stp) * Stp;
  B := FloorD(Hi / Stp) * Stp;
  If B < Hi Then B := B + Stp;
  If B <= A Then B := A + Stp;
End;

Function GAttr(S : LongInt) : LongInt;
Begin
  If Gr.Color Then GAttr := SerCol[S] Else GAttr := SerBW[S];
End;

Procedure DrawGraphScreen;
Var X0, X1, Y0, Y1, W, H, S, I, J, K, Y, X, Yz, Yv, PX, PY, NS, Bw, Gw : LongInt;
    Lo, Hi, Stp, V, T, XLo, XHi, XStp, Sum, Ang, A0, A1, Dx, Dy : Double; Txt : String;
    LastX, LastY : Array[1..6] Of LongInt; Used : Array[1..6] Of Boolean; Ch : Char;
Begin
  FillR(0, 0, ScrW - 1, ScrH - 1, ' ', atNorm);
  GatherAll;
  Txt := GraphText(Gr.Title[0]);
  PutS((ScrW - Length(Txt)) Div 2, 0, Txt, atTitle);
  Txt := GraphText(Gr.Title[1]);
  PutS((ScrW - Length(Txt)) Div 2, 1, Txt, atNorm);
  For S := 1 To 6 Do Used[S] := GCnt[S] > 0;
  If GN = 0 Then
  Begin
    PutS(20, ScrH Div 2, 'Aucune donn' + #130 + 'e ' + #133 + ' repr' + #130 + 'senter (Graphe A..F)', atNorm);
    Exit;
  End;
  { legende }
  Txt := '';
  X := 1;
  For S := 1 To 6 Do
    If Used[S] And (Gr.Legend[S] <> '') And (Gr.GType <> 4) Then
    Begin
      If Gr.GType In [1, 3] Then PutC(X, ScrH - 1, SerChar[S], GAttr(S)) Else PutC(X, ScrH - 1, SerSym[S], GAttr(S));
      PutS(X + 2, ScrH - 1, GraphText(Gr.Legend[S]), atNorm);
      X := X + Length(GraphText(Gr.Legend[S])) + 5;
    End;
  If Gr.GType = 4 Then
  Begin
    { secteurs : serie A }
    Sum := 0;
    For I := 0 To GCnt[1] - 1 Do
      If GHas[1, I] And (GVal[1, I] > 0) Then Sum := Sum + GVal[1, I];
    If Sum <= 0 Then
    Begin
      PutS(20, ScrH Div 2, 'Les valeurs de A doivent ' + #136 + 'tre positives', atNorm);
      Exit;
    End;
    H := (ScrH - 6) Div 2;
    W := H * 2;
    Y0 := 3 + H; X0 := ScrW Div 2;
    For Y := Y0 - H To Y0 + H Do
      For X := X0 - W To X0 + W Do
      Begin
        Dx := (X - X0) / W; Dy := (Y - Y0) / H;
        If Dx * Dx + Dy * Dy > 1.0 Then Continue;
        Ang := ArcTan2D(-Dy, Dx);
        If Ang < 0 Then Ang := Ang + 2 * Pi;
        A0 := 0; K := 0;
        For I := 0 To GCnt[1] - 1 Do
          If GHas[1, I] And (GVal[1, I] > 0) Then
          Begin
            A1 := A0 + GVal[1, I] / Sum * 2 * Pi;
            If (Ang >= A0) And (Ang < A1) Then
            Begin
              K := I;
              Break;
            End;
            A0 := A1;
          End;
        PutC(X, Y, SerChar[(K Mod 4) + 1], GAttr((K Mod 6) + 1));
      End;
    A0 := 0;
    For I := 0 To GCnt[1] - 1 Do
      If GHas[1, I] And (GVal[1, I] > 0) Then
      Begin
        A1 := A0 + GVal[1, I] / Sum * 2 * Pi;
        Ang := (A0 + A1) / 2;
        X := X0 + Round(Cos(Ang) * (W + 2));
        Y := Y0 - Round(Sin(Ang) * (H + 1));
        Txt := GLab[I];
        If Txt <> '' Then Txt := Txt + ' ';
        Txt := Txt + FixStr(GVal[1, I] / Sum * 100, 1) + '%';
        If Cos(Ang) < 0 Then X := X - Length(Txt);
        If X < 0 Then X := 0;
        If X + Length(Txt) > ScrW Then X := ScrW - Length(Txt);
        If Y < 2 Then Y := 2;
        If Y > ScrH - 2 Then Y := ScrH - 2;
        PutS(X, Y, Txt, atNorm);
        A0 := A1;
      End;
    Exit;
  End;
  { echelle des Y }
  Lo := 0; Hi := 0;
  For S := 1 To 6 Do
    For I := 0 To GCnt[S] - 1 Do
      If GHas[S, I] Then
      Begin
        V := GVal[S, I];
        If Gr.GType = 3 Then
        Begin
          { empile : somme des series au point I }
          V := 0;
          For J := 1 To 6 Do
            If (I < GCnt[J]) And GHas[J, I] And (GVal[J, I] > 0) Then V := V + GVal[J, I];
          If V > Hi Then Hi := V;
          V := 0;
          For J := 1 To 6 Do
            If (I < GCnt[J]) And GHas[J, I] And (GVal[J, I] < 0) Then V := V + GVal[J, I];
        End;
        If V < Lo Then Lo := V;
        If V > Hi Then Hi := V;
      End;
  If Not Gr.YAuto And (Gr.YHigh > Gr.YLow) Then
  Begin
    Lo := Gr.YLow; Hi := Gr.YHigh;
    Stp := (Hi - Lo) / 5;
  End
  Else NiceScale(Lo, Hi, Lo, Hi, Stp);
  X0 := 10; X1 := ScrW - 2;
  Y0 := 3; Y1 := ScrH - 5;
  If GraphText(Gr.Title[3]) <> '' Then PutS(0, 2, Copy(GraphText(Gr.Title[3]), 1, 30), atNorm);
  H := Y1 - Y0;
  If H < 4 Then Exit;
  W := X1 - X0;
  { axes et graduations }
  V := Lo;
  While V <= Hi + Stp / 1000 Do
  Begin
    Y := Y1 - Round((V - Lo) / (Hi - Lo) * H);
    Txt := NumText(V, Gr.YFmt, 8);
    If Length(Txt) > 8 Then Txt := GenStr(V, 8);
    PutS(X0 - 1 - Length(Txt), Y, Txt, atNorm);
    PutC(X0, Y, #197, atNorm);
    If (Gr.Grid = 1) Or (Gr.Grid = 3) Then
      For X := X0 + 1 To X1 Do PutC(X, Y, #250, atNorm);
    V := V + Stp;
    If Stp <= 0 Then Break;
  End;
  For Y := Y0 To Y1 Do
    If Chr(Scr[Y * ScrW + X0] And 255) <> #197 Then PutC(X0, Y, #179, atNorm);
  Yz := Y1 - Round((0 - Lo) / (Hi - Lo) * H);
  If (Yz < Y0) Or (Yz > Y1) Then Yz := Y1;
  For X := X0 + 1 To X1 Do PutC(X, Y1, #196, atNorm);
  PutC(X0, Y1, #192, atNorm);
  Txt := GraphText(Gr.Title[2]);
  PutS((ScrW - Length(Txt)) Div 2, ScrH - 2, Txt, atNorm);
  If Gr.GType = 2 Then
  Begin
    { XY : X numerique }
    XLo := 0; XHi := 0; K := 0;
    For I := 0 To GCnt[0] - 1 Do
      If GHas[0, I] Then
      Begin
        If (K = 0) Or (GVal[0, I] < XLo) Then XLo := GVal[0, I];
        If (K = 0) Or (GVal[0, I] > XHi) Then XHi := GVal[0, I];
        Inc(K);
      End;
    If K = 0 Then
    Begin
      PutS(20, ScrH Div 2, 'Le champ X doit contenir des nombres', atNorm);
      Exit;
    End;
    If Not Gr.XAuto And (Gr.XHigh > Gr.XLow) Then
    Begin
      XLo := Gr.XLow; XHi := Gr.XHigh; XStp := (XHi - XLo) / 5;
    End
    Else NiceScale(XLo, XHi, XLo, XHi, XStp);
    V := XLo;
    While V <= XHi + XStp / 1000 Do
    Begin
      X := X0 + Round((V - XLo) / (XHi - XLo) * W);
      Txt := NumText(V, Gr.XFmt, 8);
      If Length(Txt) > 8 Then Txt := GenStr(V, 7);
      PutS(MaxI(0, X - Length(Txt) Div 2), Y1 + 1, Txt, atNorm);
      PutC(X, Y1, #193, atNorm);
      If (Gr.Grid = 2) Or (Gr.Grid = 3) Then
        For Y := Y0 To Y1 - 1 Do PutC(X, Y, #250, atNorm);
      V := V + XStp;
      If XStp <= 0 Then Break;
    End;
    For S := 1 To 6 Do
    Begin
      LastX[S] := -1;
      For I := 0 To MinI(GCnt[S], GCnt[0]) - 1 Do
        If GHas[S, I] And GHas[0, I] Then
        Begin
          PX := X0 + Round((GVal[0, I] - XLo) / (XHi - XLo) * W);
          PY := Y1 - Round((GVal[S, I] - Lo) / (Hi - Lo) * H);
          If (PX < X0) Or (PX > X1) Or (PY < Y0) Or (PY > Y1) Then Continue;
          If (Gr.LineFmt[S] = 0) Or (Gr.LineFmt[S] = 2) Then
            If LastX[S] >= 0 Then
              For K := 1 To 20 Do
              Begin
                X := LastX[S] + Round((PX - LastX[S]) * K / 21);
                Y := LastY[S] + Round((PY - LastY[S]) * K / 21);
                If (Chr(Scr[Y * ScrW + X] And 255) = ' ') Or (Chr(Scr[Y * ScrW + X] And 255) = #250) Then PutC(X, Y, #250, GAttr(S));
              End;
          If Gr.LineFmt[S] <> 3 Then PutC(PX, PY, SerSym[S], GAttr(S));
          LastX[S] := PX; LastY[S] := PY;
        End;
    End;
    Exit;
  End;
  { ligne, barres, empile : GN points regulierement espaces }
  Gw := W Div MaxI(1, GN);
  If Gw < 1 Then Gw := 1;
  Gr.Skip := MaxI(1, Gr.Skip);
  For I := 0 To GN - 1 Do
  Begin
    X := X0 + 1 + I * Gw + Gw Div 2;
    If X > X1 Then Break;
    If (Gr.Grid = 2) Or (Gr.Grid = 3) Then
      For Y := Y0 To Y1 - 1 Do PutC(X, Y, #250, atNorm);
    If (I Mod Gr.Skip = 0) And (GLab[I] <> '') Then
    Begin
      Txt := Copy(GLab[I], 1, MaxI(1, Gw * Gr.Skip - 1));
      PutS(MaxI(X0 + 1, X - Length(Txt) Div 2), Y1 + 1, Txt, atNorm);
    End;
  End;
  NS := 0;
  For S := 1 To 6 Do
    If Used[S] Then Inc(NS);
  If NS = 0 Then NS := 1;
  If Gr.GType = 1 Then
  Begin
    Bw := (Gw - 1) Div NS;
    If Bw < 1 Then Bw := 1;
    K := 0;
    For S := 1 To 6 Do
      If Used[S] Then
      Begin
        For I := 0 To GCnt[S] - 1 Do
          If GHas[S, I] Then
          Begin
            Yv := Y1 - Round((GVal[S, I] - Lo) / (Hi - Lo) * H);
            If Yv < Y0 Then Yv := Y0;
            If Yv > Y1 Then Yv := Y1;
            PX := X0 + 1 + I * Gw + (Gw - Bw * NS) Div 2 + K * Bw;
            For X := PX To PX + Bw - 1 Do
              If X <= X1 Then
                For Y := MinI(Yv, Yz) To MaxI(Yv, Yz) Do
                  If (Y < Y1) Or (Yv = Y1) Then PutC(X, Y, SerChar[S], GAttr(S));
          End;
        Inc(K);
      End;
  End
  Else If Gr.GType = 3 Then
  Begin
    Bw := MaxI(1, Gw - 1);
    For I := 0 To GN - 1 Do
    Begin
      T := 0;
      For S := 1 To 6 Do
        If (I < GCnt[S]) And GHas[S, I] And (GVal[S, I] > 0) Then
        Begin
          PY := Y1 - Round((T - Lo) / (Hi - Lo) * H);
          T := T + GVal[S, I];
          Yv := Y1 - Round((T - Lo) / (Hi - Lo) * H);
          If Yv < Y0 Then Yv := Y0;
          PX := X0 + 1 + I * Gw;
          For X := PX To PX + Bw - 1 Do
            If X <= X1 Then
              For Y := Yv To PY - 1 Do
                If Y < Y1 Then PutC(X, Y, SerChar[S], GAttr(S));
        End;
    End;
  End
  Else
  Begin
    For S := 1 To 6 Do
    Begin
      LastX[S] := -1;
      If Not Used[S] Then Continue;
      For I := 0 To GCnt[S] - 1 Do
        If GHas[S, I] Then
        Begin
          PX := X0 + 1 + I * Gw + Gw Div 2;
          PY := Y1 - Round((GVal[S, I] - Lo) / (Hi - Lo) * H);
          If (PX > X1) Or (PY < Y0) Or (PY > Y1) Then Continue;
          If ((Gr.LineFmt[S] = 0) Or (Gr.LineFmt[S] = 2)) And (LastX[S] >= 0) Then
            For K := 1 To 30 Do
            Begin
              X := LastX[S] + Round((PX - LastX[S]) * K / 31);
              Y := LastY[S] + Round((PY - LastY[S]) * K / 31);
              Ch := Chr(Scr[Y * ScrW + X] And 255);
              If (Ch = ' ') Or (Ch = #250) Then PutC(X, Y, #250, GAttr(S));
            End;
          If Gr.LineFmt[S] <> 3 Then PutC(PX, PY, SerSym[S], GAttr(S));
          LastX[S] := PX; LastY[S] := PY;
        End;
    End;
  End;
  { intitules des donnees }
  For S := 1 To 6 Do
    If Used[S] And RngOk(Gr.L[S]) And (Gr.GType <> 3) Then
    Begin
      J := 0;
      For Y := Gr.L[S].R1 To Gr.L[S].R2 Do
        For X := Gr.L[S].C1 To Gr.L[S].C2 Do
        Begin
          If (J < GCnt[S]) And GHas[S, J] Then
          Begin
            Txt := GraphText('\' + CellName(X, Y));
            PX := X0 + 1 + J * Gw + Gw Div 2;
            PY := Y1 - Round((GVal[S, J] - Lo) / (Hi - Lo) * H);
            Case Gr.LabPos[S] Of
              1 : PX := PX + 1;
              2 : PY := PY + 1;
              3 : PX := PX - Length(Txt);
              4 : PY := PY - 1;
            Else
              PX := PX - Length(Txt) Div 2;
            End;
            If (PY >= Y0) And (PY < Y1) And (Txt <> '') Then PutS(MaxI(X0 + 1, PX), PY, Txt, atNorm);
          End;
          Inc(J);
        End;
    End;
End;

{ F10, Graphe Visualisation }
Procedure ShowGraph;
Var K, SaveMode : LongInt;
Begin
  SaveMode := Mode;
  DrawGraphScreen;
  CurOn := False;
  ParkX := ScrW - 1; ParkY := ScrH - 1;
  Flush;
  If Not (TestMode Or ConsoleOut) Then K := RawKey;
  Invalidate;
  Mode := SaveMode;
End;

{ Graphe Sauve : image texte du graphique }
Function SaveGraphText(N : String) : Boolean;
Var F : Text; Y : LongInt; S : String;
Begin
  SaveGraphText := False;
  DrawGraphScreen;
  Assign(F, N);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  For Y := 0 To ScrH - 1 Do
  Begin
    S := ScrText(Y);
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    WriteLn(F, S);
  End;
  Close(F);
  SaveGraphText := IOResult = 0;
  Invalidate;
End;

Function FindGraph(S : String) : LongInt;
Var K : LongInt;
Begin
  FindGraph := -1;
  S := UpStr(S);
  For K := 0 To NGraphs - 1 Do
    If GrName[K] = S Then FindGraph := K;
End;

Procedure DelGraph(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NGraphs) Then Exit;
  For J := K To NGraphs - 2 Do
  Begin
    GrName[J] := GrName[J + 1]; GrSaved[J] := GrSaved[J + 1];
  End;
  Dec(NGraphs);
End;

{ ==================================================================== }
{ Partie 13 - Outils : Ecrit-serie, Hypotheses, Trie, Base, Frequence, }
{             Matrice, Regression, Analyse                             }
{ ==================================================================== }

Function RTrimS(S : String) : String;
Begin
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  RTrimS := S;
End;

{ Ecrit-serie : par colonnes, de Start par pas de Step jusqu'a Stop }
Procedure DataFill(Var X : TRng; Start, Step, Stop : Double);
Var R, C : LongInt; V : Double;
Begin
  V := Start;
  For C := X.C1 To X.C2 Do
    For R := X.R1 To X.R2 Do
    Begin
      If ((Step >= 0) And (V > Stop + Abs(Step) * 1.0E-9)) Or ((Step < 0) And (V < Stop - Abs(Step) * 1.0E-9)) Then
      Begin
        Changed;
        Exit;
      End;
      If CanWrite(C, R) Then SetNumber(C, R, V);
      V := V + Step;
    End;
  Changed;
End;

{ valeur actuelle d'une cellule (resultat d'une formule recalculee) }
Function CellNumOrErr(C, R : LongInt; Var D : Double) : LongInt;
Var V : TVal;
Begin
  CellValue(C, R, V);
  CellNumOrErr := V.K;
  If V.K = vNum Then D := V.N Else D := 0;
End;

Procedure PutResult(C, R : LongInt; Var V : TVal);
Var P : PCell;
Begin
  Case V.K Of
    vNum : SetNumber(C, R, V.N);
    vStr : SetLabel(C, R, '''' + V.S);
    vBlank : SetNumber(C, R, 0);
  Else
    Begin
      If V.K = vNA Then CBuf[0] := $1F Else CBuf[0] := $20;
      CBuf[1] := $03;
      SetFormula(C, R, CBuf, 2);
      P := GetCell(C, R);
      If P <> Nil Then
        If V.K = vNA Then P^.RK := vNA Else P^.RK := vErr;
    End;
  End;
End;

{ Hypotheses : table a une ou deux entrees }
Procedure DataTable(Kind : LongInt);
Var X : TRng; I1C, I1R, I2C, I2R, R, C : LongInt; Save1, Save2 : PCell; P, F : PCell; V : TVal;
    SaveAuto : Boolean; D : Double;
Begin
  X := SR[srTable];
  If Not RngOk(X) Or (X.R2 <= X.R1) Or (X.C2 <= X.C1) Then
  Begin
    ErrorMsg('Champ de la table incorrect');
    Exit;
  End;
  I1C := SR[srTIn1].C1; I1R := SR[srTIn1].R1;
  If I1C < 0 Then Exit;
  Save1 := CloneCell(GetCell(I1C, I1R));
  Save2 := Nil;
  If Kind = 2 Then
  Begin
    I2C := SR[srTIn2].C1; I2R := SR[srTIn2].R1;
    If I2C < 0 Then Exit;
    Save2 := CloneCell(GetCell(I2C, I2R));
  End;
  SaveAuto := RecalcAuto;
  RecalcAuto := False;
  Mode := mdWait;
  For R := X.R1 + 1 To X.R2 Do
  Begin
    CellValue(X.C1, R, V);
    If V.K <> vNum Then Continue;
    SetNumber(I1C, I1R, V.N);
    If Kind = 1 Then
    Begin
      Recalc;
      For C := X.C1 + 1 To X.C2 Do
      Begin
        F := GetCell(C, X.R1);
        If (F = Nil) Or (F^.Kind <> ckFormula) Then Continue;
        EvalAt(F^.Code^, F^.CodeLen, C, X.R1, V);
        PutResult(C, R, V);
      End;
    End
    Else
      For C := X.C1 + 1 To X.C2 Do
      Begin
        If CellNumOrErr(C, X.R1, D) <> vNum Then Continue;
        SetNumber(I2C, I2R, D);
        Recalc;
        F := GetCell(X.C1, X.R1);
        If (F = Nil) Or (F^.Kind <> ckFormula) Then Continue;
        EvalAt(F^.Code^, F^.CodeLen, X.C1, X.R1, V);
        PutResult(C, R, V);
      End;
  End;
  PlaceCell(I1C, I1R, Save1);
  If Kind = 2 Then PlaceCell(I2C, I2R, Save2);
  RecalcAuto := SaveAuto;
  LastTable := Kind;
  Mode := mdReady;
  Recalc;
  P := Nil;
  If P <> Nil Then Exit;
End;

{ ---- Trie ---- }

Var
  SortKey1C, SortKey2C : LongInt;
  SortRowsArr : PPCellArr;
  SortW : LongInt;

{ comparaison de deux cellules de cle : vides, libelles, nombres }
Function CmpCell(A, B : PCell) : LongInt;
Var KA, KB : LongInt; SA, SB : String; DA, DB : Double;

  Function Cls(P : PCell; Var S : String; Var D : Double) : LongInt;
  Begin
    S := ''; D := 0;
    If (P = Nil) Or (P^.Kind = ckBlank) Then Cls := 0
    Else If P^.Kind = ckLabel Then
    Begin
      Cls := 1;
      S := UpStr(Copy(CellTxt(P), 2, 255));
    End
    Else If (P^.Kind = ckFormula) And (P^.RK = vStr) Then
    Begin
      Cls := 1;
      S := UpStr(CellTxt(P));
    End
    Else If (P^.Kind = ckFormula) And (P^.RK <> vNum) Then Cls := 3
    Else
    Begin
      Cls := 2;
      D := P^.Num;
    End;
  End;

Begin
  KA := Cls(A, SA, DA); KB := Cls(B, SB, DB);
  If KA <> KB Then
  Begin
    If KA < KB Then CmpCell := -1 Else CmpCell := 1;
    Exit;
  End;
  CmpCell := 0;
  If KA = 1 Then
  Begin
    If SA < SB Then CmpCell := -1 Else If SA > SB Then CmpCell := 1;
  End
  Else If KA = 2 Then
  Begin
    If DA < DB Then CmpCell := -1 Else If DA > DB Then CmpCell := 1;
  End;
End;

Function CmpRows(I, J : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := CmpCell(SortRowsArr^[I * SortW + SortKey1C], SortRowsArr^[J * SortW + SortKey1C]);
  If Key1Desc Then K := -K;
  If (K = 0) And (SortKey2C >= 0) Then
  Begin
    K := CmpCell(SortRowsArr^[I * SortW + SortKey2C], SortRowsArr^[J * SortW + SortKey2C]);
    If Key2Desc Then K := -K;
  End;
  CmpRows := K;
End;

Procedure DataSort;
Var X : TRng; N, I, J, C, K : LongInt; Ord0 : PPCellArr; Idx : PLongArr; T : LongInt;
    Perm : PPCellArr;
Begin
  X := SR[srSort];
  If Not RngOk(X) Then
  Begin
    ErrorMsg('Champ des donn' + #130 + 'es non d' + #130 + 'fini');
    Exit;
  End;
  If Not RngOk(SR[srKey1]) Then
  Begin
    ErrorMsg('Cl' + #130 + ' 1 non d' + #130 + 'finie');
    Exit;
  End;
  If RangeProtected(X) Then
  Begin
    ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
    Exit;
  End;
  If NeedCalc Then Recalc;
  SortW := X.C2 - X.C1 + 1;
  N := X.R2 - X.R1 + 1;
  If N * SortW > 1048575 Then Exit;
  SortKey1C := SR[srKey1].C1 - X.C1;
  If (SortKey1C < 0) Or (SortKey1C >= SortW) Then
  Begin
    ErrorMsg('La cl' + #130 + ' 1 doit ' + #136 + 'tre dans le champ des donn' + #130 + 'es');
    Exit;
  End;
  SortKey2C := -1;
  If RngOk(SR[srKey2]) Then
  Begin
    SortKey2C := SR[srKey2].C1 - X.C1;
    If (SortKey2C < 0) Or (SortKey2C >= SortW) Then SortKey2C := -1;
  End;
  GetMem(SortRowsArr, N * SortW * SizeOf(PCell));
  For I := 0 To N - 1 Do
    For C := 0 To SortW - 1 Do
      SortRowsArr^[I * SortW + C] := TakeCell(X.C1 + C, X.R1 + I);
  { tri par insertion binaire stable sur un tableau d'indices }
  GetMem(Perm, N * SizeOf(PCell));
  Idx := ZAlloc(N * 4);
  For I := 0 To N - 1 Do Idx^[I] := I;
  For I := 1 To N - 1 Do
  Begin
    T := Idx^[I];
    J := I - 1;
    { recherche binaire de la place }
    K := 0;
    C := I;
    While K < C Do
    Begin
      J := (K + C) Div 2;
      If CmpRows(Idx^[J], T) <= 0 Then K := J + 1 Else C := J;
    End;
    For J := I - 1 DownTo K Do Idx^[J + 1] := Idx^[J];
    Idx^[K] := T;
  End;
  For I := 0 To N - 1 Do
    For C := 0 To SortW - 1 Do
      PlaceCell(X.C1 + C, X.R1 + I, SortRowsArr^[Idx^[I] * SortW + C]);
  FreeMem(SortRowsArr, N * SortW * SizeOf(PCell));
  FreeMem(Perm, N * SizeOf(PCell));
  ZFree(Idx, N * 4);
  Ord0 := Nil;
  If Ord0 <> Nil Then Exit;
  Changed;
End;

{ ---- Base (requetes) ---- }

Function QueryReady(Var IR, CR : TRng) : Boolean;
Begin
  QueryReady := False;
  IR := SR[srQIn]; CR := SR[srQCrit];
  If Not RngOk(IR) Or (IR.R2 <= IR.R1) Then
  Begin
    ErrorMsg('Champ d''entr' + #130 + 'e non d' + #130 + 'fini');
    Exit;
  End;
  If Not RngOk(CR) Or (CR.R2 <= CR.R1) Then
  Begin
    ErrorMsg('Champ des crit' + #138 + 'res non d' + #130 + 'fini');
    Exit;
  End;
  If NeedCalc Then Recalc;
  QueryReady := True;
End;

Procedure QueryFind;
Var IR, CR : TRng; R, K, SaveC, SaveR, N : LongInt; Rows0 : PLongArr; I, NR0 : LongInt;
Begin
  If Not QueryReady(IR, CR) Then Exit;
  N := 0;
  NR0 := IR.R2 - IR.R1 + 1;
  Rows0 := ZAlloc(NR0 * 4);
  For R := IR.R1 + 1 To IR.R2 Do
    If MatchRecord(IR, CR, R) Then
    Begin
      Rows0^[N] := R;
      Inc(N);
    End;
  LastQuery := 1;
  If N = 0 Then
  Begin
    ErrorMsg('Aucun enregistrement ne r' + #130 + 'pond aux crit' + #138 + 'res');
    ZFree(Rows0, NR0 * 4);
    Exit;
  End;
  If TestMode Or ConsoleOut Then
  Begin
    Log('  [cherche] ' + IStr(N) + ' enregistrement(s)');
    ZFree(Rows0, NR0 * 4);
    Exit;
  End;
  SaveC := CurC; SaveR := CurR;
  I := 0;
  CurC := IR.C1;
  Repeat
    CurR := Rows0^[I];
    HiOn := True;
    HiC1 := IR.C1; HiC2 := IR.C2; HiR1 := CurR; HiR2 := CurR;
    Mode := mdFind;
    PanelLine2 := ''; PanelCurX := -1;
    K := GetKey;
    Case K Of
      kDown : If I < N - 1 Then Inc(I) Else Beep;
      kUp : If I > 0 Then Dec(I) Else Beep;
      kHome : I := 0;
      kEnd : I := N - 1;
      kLeft : If CurC > IR.C1 Then Dec(CurC);
      kRight : If CurC < IR.C2 Then Inc(CurC);
      kEsc, kEnter, kBreak, kMouseR, kF7 : Break;
    End;
  Until Quit;
  HiOn := False;
  CurC := SaveC; CurR := SaveR;
  Mode := mdMenu;
  ZFree(Rows0, NR0 * 4);
End;

{ Extrait / Unique : copie les champs demandes (en-tetes de la sortie) }
Procedure QueryExtract(Unique : Boolean);
Var IR, CR, OR0 : TRng; R, C, N, K, Fc, Oc, J, MaxOut : LongInt; Map : Array[0..MaxC - 1] Of LongInt;
    P : PCell; Dup : Boolean; Q, Q2 : PCell;
Begin
  If Not QueryReady(IR, CR) Then Exit;
  OR0 := SR[srQOut];
  If Not RngOk(OR0) Then
  Begin
    ErrorMsg('Champ de sortie non d' + #130 + 'fini');
    Exit;
  End;
  For C := OR0.C1 To OR0.C2 Do
  Begin
    P := GetCell(C, OR0.R1);
    Map[C] := -1;
    If (P <> Nil) And (P^.Kind = ckLabel) Then Map[C] := FieldCol(IR, Copy(CellTxt(P), 2, 255));
  End;
  { une sortie d'une seule ligne s'etend jusqu'au bas de la feuille }
  If OR0.R2 = OR0.R1 Then MaxOut := MaxR - 1 Else MaxOut := OR0.R2;
  For R := OR0.R1 + 1 To MaxOut Do
    If Rows[R] <> Nil Then
      For C := OR0.C1 To OR0.C2 Do EraseCell(C, R);
  N := 0;
  For R := IR.R1 + 1 To IR.R2 Do
  Begin
    If Not MatchRecord(IR, CR, R) Then Continue;
    If OR0.R1 + 1 + N > MaxOut Then
    Begin
      ErrorMsg('Champ de sortie trop petit');
      Break;
    End;
    If Unique Then
    Begin
      Dup := False;
      For J := OR0.R1 + 1 To OR0.R1 + N Do
      Begin
        Dup := True;
        For C := OR0.C1 To OR0.C2 Do
          If Map[C] >= 0 Then
          Begin
            Q := GetCell(Map[C], R);
            If CmpCell(ValueClone(Q), GetCell(C, J)) <> 0 Then
            Begin
              Dup := False;
              Break;
            End;
          End;
        If Dup Then Break;
      End;
      If Dup Then Continue;
    End;
    For C := OR0.C1 To OR0.C2 Do
      If Map[C] >= 0 Then
      Begin
        Q2 := ValueClone(GetCell(Map[C], R));
        PlaceCell(C, OR0.R1 + 1 + N, Q2);
      End;
    Inc(N);
  End;
  If Unique Then LastQuery := 3 Else LastQuery := 2;
  Fc := 0; Oc := 0; K := 0;
  If TestMode Or ConsoleOut Then Log('  [extrait] ' + IStr(N) + ' enregistrement(s)');
  Changed;
End;

Procedure QueryDelete;
Var IR, CR : TRng; R, C, W, Dst, N : LongInt;
Begin
  If Not QueryReady(IR, CR) Then Exit;
  If Not (TestMode Or ConsoleOut) Then
    If Not NoYes('Ne supprime pas les enregistrements', 'Supprime les enregistrements trouv' + #130 + 's') Then Exit;
  W := IR.C2 - IR.C1 + 1;
  Dst := IR.R1 + 1;
  N := 0;
  For R := IR.R1 + 1 To IR.R2 Do
    If MatchRecord(IR, CR, R) Then
    Begin
      For C := IR.C1 To IR.C2 Do DelCell(C, R);
      Inc(N);
    End
    Else
    Begin
      If Dst <> R Then
        For C := IR.C1 To IR.C2 Do PlaceCell(C, Dst, TakeCell(C, R));
      Inc(Dst);
    End;
  SR[srQIn].R2 := MaxI(IR.R1 + 1, IR.R2 - N);
  LastQuery := 4;
  If TestMode Or ConsoleOut Then Log('  [supprime] ' + IStr(N) + ' enregistrement(s)');
  If W = 0 Then Exit;
  Changed;
End;

{ ---- Frequence ---- }

Procedure DataDistribution;
Var V, B : TRng; R, C, K, NB : LongInt; D, Bin : Double; Cnt : PLongArr; Vv : TVal;
Begin
  V := SR[srDistV]; B := SR[srDistB];
  If Not RngOk(V) Or Not RngOk(B) Then Exit;
  If NeedCalc Then Recalc;
  NB := B.R2 - B.R1 + 1;
  Cnt := ZAlloc((NB + 1) * 4);
  For K := 0 To NB Do Cnt^[K] := 0;
  For R := V.R1 To V.R2 Do
    For C := V.C1 To V.C2 Do
    Begin
      CellValue(C, R, Vv);
      If Vv.K <> vNum Then Continue;
      D := Vv.N;
      K := 0;
      While K < NB Do
      Begin
        If CellNumOrErr(B.C1, B.R1 + K, Bin) = vNum Then
          If D <= Bin Then Break;
        Inc(K);
      End;
      Inc(Cnt^[K]);
    End;
  For K := 0 To NB Do
    If B.C1 + 1 < MaxC Then SetNumber(B.C1 + 1, B.R1 + K, Cnt^[K]);
  ZFree(Cnt, (NB + 1) * 4);
  Changed;
End;

{ ---- Matrice ---- }

Function ReadMatrix(Var X : TRng; M : PDblArr; Var Ok : Boolean) : LongInt;
Var R, C, W : LongInt; V : TVal;
Begin
  W := X.C2 - X.C1 + 1;
  Ok := True;
  For R := X.R1 To X.R2 Do
    For C := X.C1 To X.C2 Do
    Begin
      CellValue(C, R, V);
      If V.K = vNum Then M^[(R - X.R1) * W + (C - X.C1)] := V.N
      Else If V.K = vBlank Then M^[(R - X.R1) * W + (C - X.C1)] := 0
      Else Ok := False;
    End;
  ReadMatrix := W;
End;

Procedure MatrixInvert;
Var X : TRng; N, I, J, K, P : LongInt; A, Inv : PDblArr; T, F : Double; Ok : Boolean;
Begin
  X := SR[srMatA];
  If Not RngOk(X) Then Exit;
  N := X.C2 - X.C1 + 1;
  If N <> X.R2 - X.R1 + 1 Then
  Begin
    ErrorMsg('La matrice doit ' + #136 + 'tre carr' + #130 + 'e');
    Exit;
  End;
  If N > 90 Then
  Begin
    ErrorMsg('Matrice trop grande (90 x 90 au plus)');
    Exit;
  End;
  If NeedCalc Then Recalc;
  A := ZAlloc(N * N * 8);
  Inv := ZAlloc(N * N * 8);
  ReadMatrix(X, A, Ok);
  If Not Ok Then
  Begin
    ErrorMsg('La matrice contient des valeurs non num' + #130 + 'riques');
    ZFree(A, N * N * 8); ZFree(Inv, N * N * 8);
    Exit;
  End;
  For I := 0 To N - 1 Do
    For J := 0 To N - 1 Do
      If I = J Then Inv^[I * N + J] := 1 Else Inv^[I * N + J] := 0;
  For I := 0 To N - 1 Do
  Begin
    P := I;
    For K := I + 1 To N - 1 Do
      If Abs(A^[K * N + I]) > Abs(A^[P * N + I]) Then P := K;
    If Abs(A^[P * N + I]) < 1.0E-12 Then
    Begin
      ErrorMsg('Matrice singuli' + #138 + 're (non inversible)');
      ZFree(A, N * N * 8); ZFree(Inv, N * N * 8);
      Exit;
    End;
    If P <> I Then
      For J := 0 To N - 1 Do
      Begin
        T := A^[I * N + J]; A^[I * N + J] := A^[P * N + J]; A^[P * N + J] := T;
        T := Inv^[I * N + J]; Inv^[I * N + J] := Inv^[P * N + J]; Inv^[P * N + J] := T;
      End;
    F := A^[I * N + I];
    For J := 0 To N - 1 Do
    Begin
      A^[I * N + J] := A^[I * N + J] / F;
      Inv^[I * N + J] := Inv^[I * N + J] / F;
    End;
    For K := 0 To N - 1 Do
      If K <> I Then
      Begin
        F := A^[K * N + I];
        If F <> 0 Then
          For J := 0 To N - 1 Do
          Begin
            A^[K * N + J] := A^[K * N + J] - F * A^[I * N + J];
            Inv^[K * N + J] := Inv^[K * N + J] - F * Inv^[I * N + J];
          End;
      End;
  End;
  For I := 0 To N - 1 Do
    For J := 0 To N - 1 Do
      SetNumber(SR[srMatOut].C1 + J, SR[srMatOut].R1 + I, Inv^[I * N + J]);
  ZFree(A, N * N * 8); ZFree(Inv, N * N * 8);
  Changed;
End;

Procedure MatrixMultiply;
Var XA, XB : TRng; RA, CA, RB, CB, I, J, K : LongInt; A, B : PDblArr; S : Double; Ok, Ok2 : Boolean;
Begin
  XA := SR[srMatA]; XB := SR[srMatB];
  If Not RngOk(XA) Or Not RngOk(XB) Then Exit;
  RA := XA.R2 - XA.R1 + 1; CA := XA.C2 - XA.C1 + 1;
  RB := XB.R2 - XB.R1 + 1; CB := XB.C2 - XB.C1 + 1;
  If CA <> RB Then
  Begin
    ErrorMsg('Dimensions incompatibles');
    Exit;
  End;
  If NeedCalc Then Recalc;
  A := ZAlloc(RA * CA * 8);
  B := ZAlloc(RB * CB * 8);
  ReadMatrix(XA, A, Ok);
  ReadMatrix(XB, B, Ok2);
  If Not (Ok And Ok2) Then
  Begin
    ErrorMsg('Les matrices contiennent des valeurs non num' + #130 + 'riques');
    ZFree(A, RA * CA * 8); ZFree(B, RB * CB * 8);
    Exit;
  End;
  For I := 0 To RA - 1 Do
    For J := 0 To CB - 1 Do
    Begin
      S := 0;
      For K := 0 To CA - 1 Do S := S + A^[I * CA + K] * B^[K * CB + J];
      SetNumber(SR[srMatOut].C1 + J, SR[srMatOut].R1 + I, S);
    End;
  ZFree(A, RA * CA * 8); ZFree(B, RB * CB * 8);
  Changed;
End;

{ ---- Regression ---- }

Procedure DataRegression;
Var XR, YR : TRng; N, K, I, J, L, M, OC, ORr, P : LongInt; X, Y, A, A0, Bv, Coef, SE, Rs, MX : PDblArr;
    V : TVal; Yhat, SSE, SST, Mean, F, T, S2, MY : Double; Ok : Boolean;
Begin
  XR := SR[srRegX]; YR := SR[srRegY];
  If Not RngOk(XR) Or Not RngOk(YR) Or Not RngOk(SR[srRegOut]) Then
  Begin
    ErrorMsg('Champs X, Y et de sortie ' + #133 + ' d' + #130 + 'finir');
    Exit;
  End;
  N := YR.R2 - YR.R1 + 1;
  K := XR.C2 - XR.C1 + 1;
  If (XR.R2 - XR.R1 + 1 <> N) Or (K > 16) Or (N <= K) Then
  Begin
    ErrorMsg('Champs X et Y incompatibles');
    Exit;
  End;
  If NeedCalc Then Recalc;
  M := K + 1;
  X := ZAlloc(N * M * 8);
  Y := ZAlloc(N * 8);
  For I := 0 To N - 1 Do
  Begin
    If RegZero Then X^[I * M] := 0 Else X^[I * M] := 1;
    For J := 0 To K - 1 Do
    Begin
      CellValue(XR.C1 + J, XR.R1 + I, V);
      If V.K = vNum Then X^[I * M + J + 1] := V.N Else X^[I * M + J + 1] := 0;
    End;
    CellValue(YR.C1, YR.R1 + I, V);
    If V.K = vNum Then Y^[I] := V.N Else Y^[I] := 0;
  End;
  { avec la constante : donnees centrees (moyennes retirees), plus exact ;
    la constante est retrouvee a la fin }
  MX := ZAlloc(M * 8);
  For J := 0 To M - 1 Do MX^[J] := 0;
  MY := 0;
  If Not RegZero Then
  Begin
    For I := 0 To N - 1 Do
    Begin
      For J := 1 To K Do MX^[J] := MX^[J] + X^[I * M + J];
      MY := MY + Y^[I];
    End;
    For J := 1 To K Do MX^[J] := MX^[J] / N;
    MY := MY / N;
    For I := 0 To N - 1 Do
    Begin
      For J := 1 To K Do X^[I * M + J] := X^[I * M + J] - MX^[J];
      Y^[I] := Y^[I] - MY;
    End;
  End;
  { equations normales (X'X) b = X'y ; avec la constante nulle, la
    premiere inconnue est forcee a 0 }
  A := ZAlloc(M * (M + 1) * 8);
  Coef := ZAlloc(M * 8);
  SE := ZAlloc(M * 8);
  For I := 0 To M - 1 Do
    For J := 0 To M - 1 Do
    Begin
      F := 0;
      For L := 0 To N - 1 Do F := F + X^[L * M + I] * X^[L * M + J];
      A^[I * (M + 1) + J] := F;
    End;
  For I := 0 To M - 1 Do
  Begin
    F := 0;
    For L := 0 To N - 1 Do F := F + X^[L * M + I] * Y^[L];
    A^[I * (M + 1) + M] := F;
  End;
  If RegZero Then
  Begin
    For J := 0 To M Do A^[J] := 0;
    A^[0] := 1;
  End;
  A0 := ZAlloc(M * (M + 1) * 8);
  For I := 0 To M * (M + 1) - 1 Do A0^[I] := A^[I];
  { Gauss-Jordan avec inverse pour les erreurs types }
  Bv := ZAlloc(M * M * 8);
  For I := 0 To M - 1 Do
    For J := 0 To M - 1 Do
      If I = J Then Bv^[I * M + J] := 1 Else Bv^[I * M + J] := 0;
  Ok := True;
  For I := 0 To M - 1 Do
  Begin
    P := I;
    For L := I + 1 To M - 1 Do
      If Abs(A^[L * (M + 1) + I]) > Abs(A^[P * (M + 1) + I]) Then P := L;
    If Abs(A^[P * (M + 1) + I]) < 1.0E-12 Then
    Begin
      Ok := False;
      Break;
    End;
    If P <> I Then
    Begin
      For J := 0 To M Do
      Begin
        T := A^[I * (M + 1) + J]; A^[I * (M + 1) + J] := A^[P * (M + 1) + J]; A^[P * (M + 1) + J] := T;
      End;
      For J := 0 To M - 1 Do
      Begin
        T := Bv^[I * M + J]; Bv^[I * M + J] := Bv^[P * M + J]; Bv^[P * M + J] := T;
      End;
    End;
    F := A^[I * (M + 1) + I];
    For J := 0 To M Do A^[I * (M + 1) + J] := A^[I * (M + 1) + J] / F;
    For J := 0 To M - 1 Do Bv^[I * M + J] := Bv^[I * M + J] / F;
    For L := 0 To M - 1 Do
      If L <> I Then
      Begin
        F := A^[L * (M + 1) + I];
        If F <> 0 Then
        Begin
          For J := 0 To M Do A^[L * (M + 1) + J] := A^[L * (M + 1) + J] - F * A^[I * (M + 1) + J];
          For J := 0 To M - 1 Do Bv^[L * M + J] := Bv^[L * M + J] - F * Bv^[I * M + J];
        End;
      End;
  End;
  If Not Ok Then
  Begin
    ErrorMsg('Impossible de calculer la r' + #130 + 'gression (colonnes d' + #130 + 'pendantes)');
    ZFree(X, N * M * 8); ZFree(Y, N * 8); ZFree(MX, M * 8);
    ZFree(A, M * (M + 1) * 8); ZFree(Coef, M * 8); ZFree(SE, M * 8);
    ZFree(A0, M * (M + 1) * 8); ZFree(Bv, M * M * 8);
    Exit;
  End;
  For I := 0 To M - 1 Do Coef^[I] := A^[I * (M + 1) + M];
  { deux passes de raffinement : b := b + inv(A) (c - A b) }
  Rs := ZAlloc(M * 8);
  For P := 1 To 2 Do
  Begin
    For I := 0 To M - 1 Do
    Begin
      F := A0^[I * (M + 1) + M];
      For J := 0 To M - 1 Do F := F - A0^[I * (M + 1) + J] * Coef^[J];
      Rs^[I] := F;
    End;
    For I := 0 To M - 1 Do
    Begin
      F := 0;
      For J := 0 To M - 1 Do F := F + Bv^[I * M + J] * Rs^[J];
      Coef^[I] := Coef^[I] + F;
    End;
  End;
  SSE := 0; Mean := 0;
  For L := 0 To N - 1 Do Mean := Mean + Y^[L];
  Mean := Mean / N;
  SST := 0;
  For L := 0 To N - 1 Do
  Begin
    Yhat := 0;
    For I := 0 To M - 1 Do Yhat := Yhat + Coef^[I] * X^[L * M + I];
    SSE := SSE + Sqr(Y^[L] - Yhat);
    If RegZero Then SST := SST + Sqr(Y^[L]) Else SST := SST + Sqr(Y^[L] - Mean);
  End;
  If RegZero Then L := N - K Else L := N - K - 1;
  If L < 1 Then L := 1;
  S2 := SSE / L;
  If Not RegZero Then
  Begin
    F := MY + Coef^[0];
    For J := 1 To K Do F := F - Coef^[J] * MX^[J];
    Coef^[0] := F;
  End;
  OC := SR[srRegOut].C1; ORr := SR[srRegOut].R1;
  SetLabel(OC + 1, ORr, '''R' + #130 + 'sultats de la r' + #130 + 'gression :');
  SetLabel(OC, ORr + 1, '''Constante');
  SetNumber(OC + 3, ORr + 1, Coef^[0]);
  SetLabel(OC, ORr + 2, '''Err. type de Y estim' + #130 + 'e');
  SetNumber(OC + 3, ORr + 2, Sqrt(S2));
  SetLabel(OC, ORr + 3, '''R au carr' + #130);
  If SST > 0 Then SetNumber(OC + 3, ORr + 3, 1 - SSE / SST) Else SetNumber(OC + 3, ORr + 3, 0);
  SetLabel(OC, ORr + 4, '''Nombre d''observations');
  SetNumber(OC + 3, ORr + 4, N);
  SetLabel(OC, ORr + 5, '''Degr' + #130 + 's de libert' + #130);
  SetNumber(OC + 3, ORr + 5, L);
  SetLabel(OC, ORr + 7, '''Coefficient(s) X');
  SetLabel(OC, ORr + 8, '''Err. type des coef.');
  For J := 1 To K Do
  Begin
    SetNumber(OC + 1 + J, ORr + 7, Coef^[J]);
    T := S2 * Bv^[J * M + J];
    If T < 0 Then T := 0;
    SetNumber(OC + 1 + J, ORr + 8, Sqrt(T));
  End;
  ZFree(X, N * M * 8); ZFree(Y, N * 8); ZFree(MX, M * 8);
  ZFree(A, M * (M + 1) * 8); ZFree(Coef, M * 8); ZFree(SE, M * 8);
  ZFree(A0, M * (M + 1) * 8); ZFree(Bv, M * M * 8); ZFree(Rs, M * 8);
  Changed;
End;

{ ---- Analyse (decoupe des libelles longs) ---- }

{ ligne de format a partir d'un libelle : L libelle, V valeur, > suite,
  * blanc }
Function MakeFormatLine(S : String) : String;
Var K, Q : LongInt; F, W : String; D : Double;
Begin
  F := '|';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = ' ' Then
    Begin
      F := F + '*';
      Inc(K);
      Continue;
    End;
    Q := K;
    While (K <= Length(S)) And (S[K] <> ' ') Do Inc(K);
    W := Copy(S, Q, K - Q);
    If ParseNum(W, D) Then F := F + 'V' Else F := F + 'L';
    F := F + Rep('>', Length(W) - 1);
  End;
  MakeFormatLine := Copy(F, 1, 240);
End;

Procedure DataParse;
Var IR, OR0 : TRng; R, OutR, K, Q, C : LongInt; P : PCell; Fmt, S, Fld : String; D : Double; Kind : Char;
Begin
  IR := SR[srParseIn]; OR0 := SR[srParseOut];
  If Not RngOk(IR) Or Not RngOk(OR0) Then
  Begin
    ErrorMsg('Champs d''entr' + #130 + 'e et de sortie ' + #133 + ' d' + #130 + 'finir');
    Exit;
  End;
  Fmt := '';
  OutR := OR0.R1;
  For R := IR.R1 To IR.R2 Do
  Begin
    P := GetCell(IR.C1, R);
    If (P = Nil) Or (P^.Kind <> ckLabel) Then Continue;
    S := CellTxt(P);
    If S[1] = '|' Then
    Begin
      Fmt := Copy(S, 2, 255);
      Continue;
    End;
    Delete(S, 1, 1);
    If Fmt = '' Then Fmt := Copy(MakeFormatLine(S), 2, 255);
    C := OR0.C1;
    K := 1;
    While K <= Length(Fmt) Do
    Begin
      Kind := UpCh(Fmt[K]);
      If (Kind = '*') Or (Kind = 'S') Or (Kind = '>') Then
      Begin
        Inc(K);
        Continue;
      End;
      Q := K;
      Inc(K);
      While (K <= Length(Fmt)) And ((Fmt[K] = '>') Or ((Fmt[K] = '*') And (K < Length(Fmt)) And (Fmt[K + 1] = '>'))) Do Inc(K);
      Fld := Trim(Copy(S, Q, K - Q));
      If (Fld <> '') And (C < MaxC) And (OutR < MaxR) Then
      Begin
        If (Kind = 'V') And ParseNum(Fld, D) Then SetNumber(C, OutR, D)
        Else If (Kind = 'D') And ParseDateText(Fld, D) Then SetNumber(C, OutR, D)
        Else If (Kind = 'T') And ParseTimeText(Fld, D) Then SetNumber(C, OutR, D)
        Else SetLabel(C, OutR, '''' + Fld);
      End;
      Inc(C);
    End;
    Inc(OutR);
    If (OR0.R2 > OR0.R1) And (OutR > OR0.R2) Then Break;
  End;
  Changed;
End;

{ ==================================================================== }
{ Partie 14 - Macros : touches, commandes (...) et /X                  }
{ ==================================================================== }
{ Une macro est une suite de libelles dans une colonne (\A a \Z, \0 a
  l'ouverture du fichier, ou n'importe quel nom par Alt+F3). Chaque
  caractere est une touche ; ~ est Entree ; (NOM n) une touche speciale
  repetee n fois ; les commandes de programmation (BRANCH, IF...)
  et les anciennes commandes /X sont executees directement. La macro
  s'arrete sur une cellule vide ou qui n'est pas un libelle (ou au
  retour du dernier sous-programme). }

Const
  MacForMax = 8;

Var
  MacForCell : Array[0..MacForMax - 1] Of TRng;
  MacForCur, MacForStop, MacForStep : Array[0..MacForMax - 1] Of Double;
  MacForLoc : Array[0..MacForMax - 1] Of TRng;
  MacForSP : Array[0..MacForMax - 1] Of LongInt;  { niveau de pile du sous-programme }
  MacForN : LongInt;

Procedure StartMacro(C, R : LongInt);
Begin
  MacRun := True;
  MacPause := False;
  MacC := C; MacR := R; MacP := 1;
  MacSP := 0;
  MacRepN := 0;
  MacForN := 0;
  MacIndicate := '';
End;

Procedure StopMacro;
Begin
  MacRun := False;
  MacPause := False;
  MacSP := 0;
  MacRepN := 0;
  MacForN := 0;
  MacIndicate := '';
End;

Function RunMacroName(S : String) : Boolean;
Var K : LongInt;
Begin
  RunMacroName := False;
  K := FindName(S);
  If K < 0 Then Exit;
  StartMacro(NmR[K].C1, NmR[K].R1);
  RunMacroName := True;
End;

Function MacCellText(C, R : LongInt; Var S : String) : Boolean;
Var P : PCell;
Begin
  MacCellText := False;
  S := '';
  P := GetCell(C, R);
  If P = Nil Then Exit;
  If P^.Kind = ckLabel Then
  Begin
    S := Copy(CellTxt(P), 2, 255);
    MacCellText := S <> '';
  End
  Else If (P^.Kind = ckFormula) And (P^.RK = vStr) Then
  Begin
    S := CellTxt(P);
    MacCellText := S <> '';
  End;
End;

Procedure MacJump(Var X : TRng);
Begin
  MacC := X.C1; MacR := X.R1; MacP := 1;
End;

Procedure MacCall(Var X : TRng);
Begin
  If MacSP >= MaxMacroStack Then
  Begin
    ErrorMsg('Trop de sous-programmes imbriqu' + #130 + 's');
    StopMacro;
    Exit;
  End;
  MacStkC[MacSP] := MacC; MacStkR[MacSP] := MacR; MacStkP[MacSP] := MacP;
  Inc(MacSP);
  MacJump(X);
End;

{ fin d'un sous-programme (ou de la macro) }
Procedure MacReturn;
Begin
  { boucle FOR en cours a ce niveau ? }
  If (MacForN > 0) And (MacForSP[MacForN - 1] = MacSP) Then
  Begin
    MacForCur[MacForN - 1] := MacForCur[MacForN - 1] + MacForStep[MacForN - 1];
    If ((MacForStep[MacForN - 1] >= 0) And (MacForCur[MacForN - 1] <= MacForStop[MacForN - 1])) Or
       ((MacForStep[MacForN - 1] < 0) And (MacForCur[MacForN - 1] >= MacForStop[MacForN - 1])) Then
    Begin
      SetNumber(MacForCell[MacForN - 1].C1, MacForCell[MacForN - 1].R1, MacForCur[MacForN - 1]);
      Changed;
      MacJump(MacForLoc[MacForN - 1]);
      Exit;
    End;
    Dec(MacForN);
  End;
  If MacSP > 0 Then
  Begin
    Dec(MacSP);
    MacC := MacStkC[MacSP]; MacR := MacStkR[MacSP]; MacP := MacStkP[MacSP];
  End
  Else StopMacro;
End;

{ argument : adresse ou nom }
Function MacLoc(S : String; Var X : TRng) : Boolean;
Begin
  MacLoc := ParseRangeText(Trim(S), X);
  If Not ParseRangeText(Trim(S), X) Then ErrorMsg('Adresse incorrecte dans la macro : ' + S);
End;

{ decoupe les arguments (virgules ou points-virgules, hors guillemets) }
Function SplitArgs(S : String; Var A : Array Of String) : LongInt;
Var K, N : LongInt; Q : Boolean;
Begin
  N := 0;
  A[0] := '';
  Q := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '"' Then Q := Not Q;
    If ((S[K] = ',') Or (S[K] = ';')) And Not Q And (N < High(A)) Then
    Begin
      Inc(N);
      A[N] := '';
    End
    Else A[N] := A[N] + S[K];
  End;
  If (N = 0) And (Trim(A[0]) = '') Then SplitArgs := 0 Else SplitArgs := N + 1;
End;

Function Unquote(S : String) : String;
Begin
  S := Trim(S);
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then S := Copy(S, 2, Length(S) - 2);
  Unquote := S;
End;

Procedure MacLet(Dst, Value : String);
Var X : TRng; V : TVal; Suf : String; K : LongInt; D : Double;
Begin
  If Not MacLoc(Dst, X) Then Exit;
  Suf := '';
  K := Pos(':', Value);
  If K > 0 Then
  Begin
    Suf := UpStr(Trim(Copy(Value, K + 1, 255)));
    If (Suf = 'STRING') Or (Suf = 'S') Or (Suf = 'VALUE') Or (Suf = 'V') Then Value := Copy(Value, 1, K - 1)
    Else Suf := '';
  End;
  Value := Trim(Value);
  If (Suf = 'STRING') Or (Suf = 'S') Then
  Begin
    SetLabel(X.C1, X.R1, '''' + Unquote(Value));
    Changed;
    Exit;
  End;
  If ParseNum(Value, D) Then SetNumber(X.C1, X.R1, D)
  Else If EvalText(Value, MacC, MacR, V) And (V.K = vNum) Then SetNumber(X.C1, X.R1, V.N)
  Else If V.K = vStr Then SetLabel(X.C1, X.R1, '''' + V.S)
  Else SetLabel(X.C1, X.R1, '''' + Unquote(Value));
  Changed;
End;

Procedure MacGet(Prompt, Dst : String; IsNum : Boolean);
Var X : TRng; S : String; V : TVal; D : Double;
Begin
  If Not MacLoc(Dst, X) Then Exit;
  S := '';
  MacKbd := True;
  If Not AskText(Unquote(Prompt), S) Then S := '';
  MacKbd := False;
  If IsNum Then
  Begin
    If ParseNum(S, D) Then SetNumber(X.C1, X.R1, D)
    Else If EvalText(S, X.C1, X.R1, V) And (V.K = vNum) Then SetNumber(X.C1, X.R1, V.N)
    Else
    Begin
      CBuf[0] := $20; CBuf[1] := $03;
      SetFormula(X.C1, X.R1, CBuf, 2);
    End;
  End
  Else SetLabel(X.C1, X.R1, '''' + S);
  Changed;
End;

{ menu d'une macro : noms sur une ligne, legendes en dessous, code deux
  lignes plus bas }
Procedure MacMenu(Loc : String; IsCall : Boolean);
Var X : TRng; K, N, Sel : LongInt; S : String; Nm, Ds : Array[0..7] Of String; Y : TRng;
Begin
  If Not MacLoc(Loc, X) Then Exit;
  N := 0;
  While (N < 8) And MacCellText(X.C1 + N, X.R1, S) Do
  Begin
    Nm[N] := S;
    If Not MacCellText(X.C1 + N, X.R1 + 1, Ds[N]) Then Ds[N] := '';
    Inc(N);
  End;
  If N = 0 Then
  Begin
    ErrorMsg('Menu de macro vide');
    StopMacro;
    Exit;
  End;
  MacKbd := True;
  Sel := ChooseMenu(Nm, Ds, N, 0);
  MacKbd := False;
  If Sel < 0 Then Exit;
  SetRng(Y, X.C1 + Sel, X.R1 + 2, X.C1 + Sel, X.R1 + 2);
  If IsCall Then MacCall(Y) Else MacJump(Y);
  K := 0;
  If K <> 0 Then Exit;
End;

Function KeyByName(S : String) : LongInt;
Begin
  S := UpStr(S);
  If (S = 'UP') Or (S = 'U') Then KeyByName := kUp
  Else If (S = 'DOWN') Or (S = 'D') Then KeyByName := kDown
  Else If (S = 'LEFT') Or (S = 'L') Then KeyByName := kLeft
  Else If (S = 'RIGHT') Or (S = 'R') Then KeyByName := kRight
  Else If S = 'PGUP' Then KeyByName := kPgUp
  Else If S = 'PGDN' Then KeyByName := kPgDn
  Else If S = 'HOME' Then KeyByName := kHome
  Else If S = 'END' Then KeyByName := kEnd
  Else If (S = 'ESC') Or (S = 'ESCAPE') Then KeyByName := kEsc
  Else If (S = 'BS') Or (S = 'BACKSPACE') Then KeyByName := kBS
  Else If (S = 'DEL') Or (S = 'DELETE') Then KeyByName := kDel
  Else If (S = 'INS') Or (S = 'INSERT') Then KeyByName := kIns
  Else If S = 'EDIT' Then KeyByName := kF2
  Else If S = 'NAME' Then KeyByName := kF3
  Else If S = 'ABS' Then KeyByName := kF4
  Else If S = 'GOTO' Then KeyByName := kF5
  Else If S = 'WINDOW' Then KeyByName := kF6
  Else If S = 'QUERY' Then KeyByName := kF7
  Else If S = 'TABLE' Then KeyByName := kF8
  Else If S = 'CALC' Then KeyByName := kF9
  Else If S = 'GRAPH' Then KeyByName := kF10
  Else If (S = 'BIGLEFT') Then KeyByName := kCtLeft
  Else If (S = 'BIGRIGHT') Then KeyByName := kCtRight
  Else If S = '~' Then KeyByName := Ord('~')
  Else If S = '{' Then KeyByName := Ord('{')
  Else If S = '}' Then KeyByName := Ord('}')
  Else If S = '/' Then KeyByName := Ord('/')
  Else KeyByName := 0;
End;

{ execute une commande (MOT arguments) ; rend une touche ou kNone }
Function MacCommand(Body : String) : LongInt;
Var Wd, Args : String; K, N, Cnt, E : LongInt; A : Array[0..7] Of String; X, Y : TRng; V : TVal;
    D, D2, D3 : Double; S : String;
Begin
  MacCommand := kNone;
  K := 1;
  While (K <= Length(Body)) And (Body[K] <> ' ') Do Inc(K);
  Wd := UpStr(Copy(Body, 1, K - 1));
  Args := Trim(Copy(Body, K + 1, 255));
  If Body = '?' Then
  Begin
    MacPause := True;
    Exit;
  End;
  N := KeyByName(Wd);
  If (N <> 0) Or (Wd = '~') Then
  Begin
    If Wd = '~' Then N := kEnter;
    Cnt := 1;
    If Args <> '' Then
    Begin
      If ParseNum(Args, D) Then Cnt := Trunc(D)
      Else If EvalText(Args, MacC, MacR, V) And (V.K = vNum) Then Cnt := Trunc(V.N);
    End;
    If Cnt < 1 Then Exit;
    If Cnt > 1 Then
    Begin
      MacRepKey := N; MacRepN := Cnt - 1;
    End;
    MacCommand := N;
    Exit;
  End;
  N := SplitArgs(Args, A);
  If Wd = 'BRANCH' Then
  Begin
    If MacLoc(A[0], X) Then MacJump(X);
  End
  Else If Wd = 'QUIT' Then StopMacro
  Else If Wd = 'RETURN' Then MacReturn
  Else If Wd = 'IF' Then
  Begin
    If Not EvalText(Args, MacC, MacR, V) Or (V.K <> vNum) Or (V.N = 0) Then
    Begin
      { condition fausse : la suite de la cellule est sautee }
      Inc(MacR); MacP := 1;
    End;
  End
  Else If Wd = 'LET' Then
  Begin
    If N >= 2 Then MacLet(A[0], Copy(Args, Length(A[0]) + 2, 255));
  End
  Else If Wd = 'PUT' Then
  Begin
    If (N >= 4) And MacLoc(A[0], X) Then
      If EvalText(A[1], MacC, MacR, V) And (V.K = vNum) Then
      Begin
        D := V.N;
        If EvalText(A[2], MacC, MacR, V) And (V.K = vNum) Then
        Begin
          D2 := V.N;
          If (X.C1 + Trunc(D) <= X.C2) And (X.R1 + Trunc(D2) <= X.R2) Then
          Begin
            S := CellName(X.C1 + Trunc(D), X.R1 + Trunc(D2));
            MacLet(S, A[3]);
          End;
        End;
      End;
  End
  Else If Wd = 'BLANK' Then
  Begin
    If MacLoc(A[0], X) Then EraseRange(X);
  End
  Else If (Wd = 'GETNUMBER') Or (Wd = 'GETLABEL') Then
  Begin
    If N >= 2 Then MacGet(A[0], A[1], Wd = 'GETNUMBER');
  End
  Else If Wd = 'BEEP' Then Beep
  Else If Wd = 'INDICATE' Then MacIndicate := Copy(Unquote(Args), 1, 10)
  Else If Wd = 'MENUBRANCH' Then MacMenu(A[0], False)
  Else If Wd = 'MENUCALL' Then MacMenu(A[0], True)
  Else If (Wd = 'RECALC') Or (Wd = 'RECALCCOL') Or (Wd = 'CALC') Then Recalc
  Else If (Wd = 'PANELOFF') Or (Wd = 'PANELON') Or (Wd = 'WINDOWSOFF') Or (Wd = 'WINDOWSON') Or (Wd = 'WAIT') Or (Wd = 'BREAKOFF') Or (Wd = 'BREAKON') Then
  Begin
  End
  Else If Wd = 'FOR' Then
  Begin
    If (N >= 5) And MacLoc(A[0], X) And MacLoc(A[4], Y) And (MacForN < MacForMax) Then
      If EvalText(A[1], MacC, MacR, V) And (V.K = vNum) Then
      Begin
        D := V.N;
        If EvalText(A[2], MacC, MacR, V) And (V.K = vNum) Then
        Begin
          D2 := V.N;
          If EvalText(A[3], MacC, MacR, V) And (V.K = vNum) Then
          Begin
            D3 := V.N;
            If ((D3 >= 0) And (D <= D2)) Or ((D3 < 0) And (D >= D2)) Then
            Begin
              MacForCell[MacForN] := X; MacForCur[MacForN] := D; MacForStop[MacForN] := D2;
              MacForStep[MacForN] := D3; MacForLoc[MacForN] := Y;
              SetNumber(X.C1, X.R1, D);
              Changed;
              MacCall(Y);
              MacForSP[MacForN] := MacSP;
              Inc(MacForN);
            End;
          End;
        End;
      End;
  End
  Else
  Begin
    { (nom) : sous-programme }
    E := FindName(Wd);
    If E >= 0 Then
    Begin
      X := NmR[E];
      MacCall(X);
    End
    Else
    Begin
      ErrorMsg('Commande de macro inconnue : {' + Wd + '}');
      StopMacro;
    End;
  End;
End;

{ commandes /X : argument termine par ~ }
Function MacArg(Var S : String) : String;
Var T : String; Q : Boolean;
Begin
  T := '';
  Q := False;
  While MacP <= Length(S) Do
  Begin
    If S[MacP] = '"' Then Q := Not Q;
    If (S[MacP] = '~') And Not Q Then
    Begin
      Inc(MacP);
      MacArg := T;
      Exit;
    End;
    T := T + S[MacP];
    Inc(MacP);
  End;
  MacArg := T;
End;

Function MacSlashX(Var S : String) : Boolean;
Var Ch : Char; A, B : String; X : TRng; V : TVal;
Begin
  MacSlashX := True;
  Ch := UpCh(S[MacP + 2]);
  MacP := MacP + 3;
  Case Ch Of
    'I' :
      Begin
        A := MacArg(S);
        If Not EvalText(A, MacC, MacR, V) Or (V.K <> vNum) Or (V.N = 0) Then
        Begin
          Inc(MacR); MacP := 1;
        End;
      End;
    'G' : If MacLoc(MacArg(S), X) Then MacJump(X);
    'C' : If MacLoc(MacArg(S), X) Then MacCall(X);
    'R' : MacReturn;
    'Q' : StopMacro;
    'M' : MacMenu(MacArg(S), False);
    'N', 'L' :
      Begin
        A := MacArg(S);
        B := MacArg(S);
        MacGet(A, B, Ch = 'N');
      End;
  Else
    MacSlashX := False;
  End;
End;

Function MacKey : LongInt;
Var S, Body : String; K, Q, Guard : LongInt; Ch : Char;
Begin
  MacKey := kNone;
  If MacRepN > 0 Then
  Begin
    Dec(MacRepN);
    MacKey := MacRepKey;
    Exit;
  End;
  Guard := 0;
  While MacRun And Not MacPause Do
  Begin
    Inc(Guard);
    If Guard > 64 Then Exit;
    If Not MacCellText(MacC, MacR, S) Then
    Begin
      MacReturn;
      If Not MacRun Then Exit;
      Continue;
    End;
    If MacP > Length(S) Then
    Begin
      Inc(MacR); MacP := 1;
      If MacR >= MaxR Then StopMacro;
      Continue;
    End;
    If StepMode And Not (TestMode Or ConsoleOut) Then
    Begin
      DrawAll;
      K := RawKey;
      If K = kBreak Then
      Begin
        StopMacro;
        Exit;
      End;
    End;
    Ch := S[MacP];
    If Ch = '~' Then
    Begin
      Inc(MacP);
      MacKey := kEnter;
      Exit;
    End;
    If Ch = '{' Then
    Begin
      Q := MacP + 1;
      While (Q <= Length(S)) And (S[Q] <> '}') Do Inc(Q);
      { accolades }
      If (Q = MacP + 1) And (Q < Length(S)) And (S[Q + 1] = '}') Then Inc(Q);
      Body := Copy(S, MacP + 1, Q - MacP - 1);
      MacP := Q + 1;
      K := MacCommand(Body);
      If K <> kNone Then
      Begin
        MacKey := K;
        Exit;
      End;
      Exit;
    End;
    If (Ch = '/') And (Mode = mdReady) And (MacP + 2 <= Length(S)) And (UpCh(S[MacP + 1]) = 'X') Then
      If MacSlashX(S) Then Exit;
    Inc(MacP);
    MacKey := Ord(Ch);
    Exit;
  End;
End;

{ ==================================================================== }
{ Partie 15 - Aide (F1)                                                }
{ ==================================================================== }
{ Le texte de l'aide est dans le programme : chaque sujet commence par
  une ligne @NOM Titre ; le sommaire est la liste des sujets. F1 ouvre
  le sujet du mode actuel (PRET, VALEUR, POINT, MENU...). }

Const
  NHelpSrc = 230;
  HelpSrc : Array[0..NHelpSrc - 1] Of String[78] = (
'@SOMMAIRE Sommaire de l''aide',
'Choisissez un sujet avec les fl'#138'ches puis Entr'#130'e ; Echap revient',
'au tableur. Dans un sujet : Pg.pr'#130'c, Pg.suiv, fl'#138'ches ; F1 ou Retour',
'arri'#138're revient au sommaire.',
'',
'@PRET Le mode PRET et les d'#130'placements',
'Le pointeur de cellule se d'#130'place avec les fl'#138'ches. Pg.pr'#130'c et Pg.suiv',
'font d'#130'filer d''un '#130'cran vers le haut ou le bas ; Tab et Maj+Tab (ou',
'Ctrl+fl'#138'ches) d''un '#130'cran vers la droite ou la gauche. D'#130'but va en A1',
'(ou au coin des titres). Fin puis une fl'#138'che va au bout du bloc de',
'cellules remplies (ou vides) ; Fin puis D'#130'but va '#133' la derni'#138're cellule',
'utilis'#130'e. F5 (Aller '#133') demande une adresse ou un nom de champ.',
'',
'Taper un chiffre ou + - . ( @ # $ commence une VALEUR ; tout autre',
'caract'#138're commence un LIBELLE. La barre oblique / (ou <) ouvre le menu.',
'Avec la souris : un clic sur une cellule y place le pointeur ; un clic',
'sur la ligne du menu choisit l''article ; le bouton droit vaut Echap.',
'',
'@VALEUR Saisie des valeurs et des formules',
'Une valeur est un nombre (123, -4.5, 1.2E3, 15%) ou une formule.',
'Une formule commence par un chiffre, + - . ( @ # ou $ : +A1*2, @SUM(B1..B5),',
'(A1+A2)/2. Une formule qui commence par une adresse doit commencer par +',
'(+A1), sinon ce serait un libell'#130'.',
'',
'Pendant la saisie, apr'#138's un op'#130'rateur ou une parenth'#138'se, une fl'#138'che passe',
'en mode POINT : le pointeur montre la cellule '#133' utiliser ; le point (.)',
'ancre une plage, F4 rend la r'#130'f'#130'rence absolue ($A$1), un op'#130'rateur ou',
'Entr'#130'e termine. F2 passe en mode EDIT ; F9 remplace la formule par sa',
'valeur ; F3 liste les noms de champs. Une formule erron'#130'e fait passer en',
'mode EDIT avec le curseur sur l''erreur.',
'',
'@LIBELLE Saisie des libell'#130's',
'Un libell'#130' est un texte. Son premier caract'#138're peut '#136'tre un pr'#130'fixe :',
'  ''  align'#130' '#133' gauche      "  align'#130' '#133' droite      ^  centr'#130,
'  \  r'#130'p'#130't'#130' sur toute la largeur de la colonne (\- donne un trait)',
'  |  ligne non imprim'#130'e (|:: : saut de page '#133' l''impression)',
'Sans pr'#130'fixe, celui de Feuille Global Aligne est ajout'#130'. Pour un libell'#130,
'qui commence par un chiffre (ex. une adresse "12 rue..."), tapez d''abord '' .',
'Un libell'#130' plus long que sa colonne d'#130'borde sur les cellules vides.',
'',
'@EDIT Le mode EDIT (F2)',
'F2 modifie le contenu de la cellule actuelle sur la ligne 2 du panneau :',
'fl'#138'ches gauche et droite, D'#130'but, Fin, Retour arri'#138're, Suppr ; Inser',
'bascule insertion / refrappe (RFP). Entr'#130'e ou une fl'#138'che haut / bas',
'range la cellule ; Echap efface la ligne (deux fois : abandon).',
'',
'@POINT Le mode POINT',
'Le mode POINT sert '#133' montrer une cellule ou une plage avec le pointeur,',
'pendant une formule ou quand une commande demande un champ. La plage',
'propos'#130'e est ancr'#130'e sur la cellule actuelle : les fl'#138'ches l''agrandissent.',
'Echap lib'#138're l''ancre (le pointeur se d'#130'place seul), le point (.) ancre de',
'nouveau (ou passe au coin suivant). Retour arri'#138're revient '#133' la cellule de',
'd'#130'part. On peut aussi taper une adresse (A1..C5) ou un nom ; F3 liste les',
'noms. Entr'#130'e valide.',
'',
'@MENU Les menus',
'La barre oblique / ouvre le menu principal sur la ligne 2 du panneau :',
'Feuille Champ Recopie D'#130'place Transfert Impression Graphe Outils Syst'#138'me',
'Quitte. Choisissez avec les fl'#138'ches et Entr'#130'e, ou tapez la premi'#138're lettre ;',
'la ligne 3 explique l''article (ou liste son sous-menu). Echap remonte',
'd''un niveau, Ctrl+Pause revient au mode PRET.',
'',
'Feuille   Global (Format, Aligne, Largeur, Recalcul, Protection, Z'#130'ro,',
'          D'#130'faut), Ins'#138're, D'#130'truit (colonnes, lignes), Colonne (Largeur,',
'          Standard, Masque, Affiche, Plage), RAZ, Titres, Fen'#136'tre, Statut,',
'          Page (saut de page).',
'Champ     Format, Aligne, Efface, Noms, Justifie, Prot'#138'ge, D'#130'prot'#138'ge,',
'          Saisie, Valeurs, Transpose, Cherche.',
'Recopie   copie un champ sur un autre (les adresses relatives suivent).',
'D'#130'place   d'#130'place un champ ; toutes les formules sont corrig'#130'es.',
'Transfert Charge, Sauve, Associe, Extrait, D'#130'truit, Liste, Importe,',
'          R'#130'pertoire.',
'Impression  Imprimante ou Fichier, puis Champ, Ligne, Page, Options, RAZ,',
'          Aligne, Go, Quitte.',
'Graphe    Type, X, A '#133' F, RAZ, Visualisation, Sauve, Option, Nom, Quitte.',
'Outils    Ecrit-s'#130'rie, Hypoth'#138'ses, Trie, Base, Fr'#130'quence, Matrice,',
'          R'#130'gression, Analyse.',
'Syst'#138'me   session OS/2 (CMD.EXE) ; tapez EXIT pour revenir.',
'Quitte    termine (Non / Oui).',
'',
'@TOUCHES Les touches de fonction',
'F1  Aide              F2  Edition de la cellule   F3  Noms de champs',
'F4  R'#130'f'#130'rence absolue  F5  Aller '#133'               F6  Autre fen'#136'tre',
'F7  Refaire la derni'#138're requ'#136'te (Outils Base)   F8  Refaire la table',
'F9  Recalcul          F10 Graphique (Maj+F10 aussi : dans une fen'#136'tre',
'    OS/2, F10 ouvre le menu de la fen'#136'tre)',
'Alt+F2  Macros pas '#133' pas (PAS)   Alt+F3  Ex'#130'cuter une macro par son nom',
'Alt+lettre  ex'#130'cute la macro \lettre       Ctrl+Pause  interrompt',
'Fin  pr'#130'fixe des d'#130'placements au bout des blocs (FIN)',
'',
'@FORMULES Les formules',
'Op'#130'rateurs (du plus fort au plus faible) :',
'  ^ puissance ; - + signes ; * / ; + - ; = <> < > <= >= ;',
'  #NOT# ; #AND# #OR# & (concat'#130'nation de cha'#140'nes).',
'Adresses : A1 relative ; $A$1 absolue ; $A1 et A$1 mixtes ; plage A1..C5',
'(ou A1.C5) ; nom de champ (Champ Noms Cr'#130'e). Une cha'#140'ne s'''#130'crit entre',
'guillemets : +"Total : "&A1. Une recopie garde les adresses relatives par',
'rapport '#133' la cellule ; les absolues ne changent pas.',
'Recalcul automatique ou manuel (CALC : F9), ordre naturel (les cellules',
'dont d'#130'pend une formule sont calcul'#130'es d''abord), par colonne ou par ligne.',
'CIRC signale une r'#130'f'#130'rence circulaire (Feuille Statut donne la cellule).',
'ERR : erreur (division par z'#130'ro, argument invalide...) ; NA : non',
'disponible (@NA). Elles se propagent aux formules qui en d'#130'pendent.',
'',
'@FONCTIONS Les fonctions @ (1)',
'Math'#130'matiques : @ABS(x) @INT(x) @ROUND(x;n) @MOD(x;y) @SQRT(x) @EXP(x)',
'  @LN(x) @LOG(x) @PI @RAND @SIN @COS @TAN @ASIN @ACOS @ATAN @ATAN2(x;y)',
'Logiques : @IF(cond;vrai;faux) @TRUE @FALSE @ISERR(x) @ISNA(x)',
'  @ISNUMBER(x) @ISSTRING(x)',
'Sp'#130'ciales : @ERR @NA @CHOOSE(n;v0;v1;...) @VLOOKUP(x;plage;colonne)',
'  @HLOOKUP(x;plage;ligne) @INDEX(plage;colonne;ligne) @COLS(plage)',
'  @ROWS(plage) @CELL("attribut";plage) @CELLPOINTER("attribut")',
'  @@("A1") (contenu de la cellule nomm'#130'e par la cha'#140'ne)',
'  Attributs : address row col contents type prefix protect width format',
'Statistiques : @SUM @AVG @COUNT @MIN @MAX @STD @VAR (liste de valeurs',
'  et de plages ; un libell'#130' compte pour z'#130'ro comme dans l''original)',
'Les arguments se s'#130'parent par des virgules (ou des points-virgules).',
'',
'@FONCTIONS2 Les fonctions @ (2)',
'Dates : @DATE(aa;mm;jj) (aa : ann'#130'es depuis 1900) @TODAY @NOW',
'  @DATEVALUE("15-Jan-90") @DAY @MONTH @YEAR @TIME(h;m;s) @TIMEVALUE',
'  @HOUR @MINUTE @SECOND. Le num'#130'ro de s'#130'rie 1 est le 1er janvier 1900.',
'Finances : @PMT(capital;taux;p'#130'riodes) @PV(paiement;taux;p'#130'riodes)',
'  @FV(paiement;taux;p'#130'riodes) @NPV(taux;plage) @IRR(estimation;plage)',
'  @RATE(vf;va;p'#130'riodes) @TERM(paiement;taux;vf) @CTERM(taux;vf;va)',
'  @SLN(co'#150't;r'#130'siduel;dur'#130'e) @SYD(co'#150't;r'#130'siduel;dur'#130'e;p'#130'riode)',
'  @DDB(co'#150't;r'#130'siduel;dur'#130'e;p'#130'riode)',
'Cha'#140'nes : @LEFT(s;n) @RIGHT(s;n) @MID(s;d'#130'but;n) @LENGTH(s) @FIND(c;s;d)',
'  @REPLACE(s;d'#130'but;n;nouvelle) @UPPER @LOWER @PROPER @TRIM @CLEAN',
'  @REPEAT(s;n) @STRING(x;d'#130'cimales) @VALUE(s) @CHAR(n) @CODE(s)',
'  @EXACT(s1;s2) @N(plage) @S(plage)',
'Bases de donn'#130'es : @DSUM @DAVG @DCOUNT @DMIN @DMAX @DSTD @DVAR',
'  (entr'#130'e;d'#130'calage de la colonne;crit'#138'res), comme Outils Base.',
'',
'@FICHIERS Les fichiers',
'Transfert Sauve '#130'crit un fichier .WK1 (Lotus 1-2-3 2.x) : cellules,',
'formules, formats, largeurs, noms de champs, r'#130'glages de l''impression',
'et des graphiques. Avec l''extension .WKS, le fichier est au format de',
'1-2-3 1A ; avec .CSV, un texte s'#130'par'#130' par des virgules. Avec .WK3 ou',
'.WK4, c''est un fichier de 1-2-3 version 3 ou 4 (une feuille, la A) :',
'valeurs, libell'#130's, formules (code des formules 3.x), formats, largeurs',
'et noms. Une formule qu''on ne peut pas '#130'crire (adresse hors de la',
'feuille dans un Extrait) est '#130'crite par sa valeur (avertissement).',
'Transfert Charge lit les .WK1, .WKS, .WK3/.WK4 (premi'#138're feuille :',
'valeurs, formules, formats, largeurs, noms) et .CSV. Une formule 3.x',
'sans '#130'quivalent (autre feuille, fonction de la version 3) est lue par',
'sa valeur. Un fichier ab'#140'm'#130' ou tronqu'#130' est lu autant que possible',
'(message sur la ligne d'''#130'tat). Associe ajoute un fichier (Copie, Ajoute,',
'Soustrait) '#133' partir du pointeur ; Extrait '#130'crit un champ (formules ou',
'valeurs) ; Importe lit un texte .PRN (Texte : une ligne par libell'#130' ;',
'Nombres : les nombres et les "cha'#140'nes" de chaque ligne).',
'',
'@IMPRESSION L''impression',
'Impression Imprimante envoie le document au spouleur d''OS2-Zero (PRN) ;',
'Impression Fichier l'#130'crit dans un fichier texte .PRN. Choisissez le',
'Champ, puis Go. Options : En-t'#136'te et Pied (| s'#130'pare gauche, centre et',
'droite ; # num'#130'ro de page ; @ date), Marges, Bordures (lignes ou colonnes',
'r'#130'p'#130't'#130'es sur chaque page), Setup (codes de l''imprimante, ex. \027E),',
'Longueur de page, Autres (Tel quel, Formules, Format'#130', Brut). Page fait',
'un saut de page, Ligne une ligne vide, Aligne remet le compteur de page.',
'Quitte termine l''impression (et ferme le fichier).',
'',
'@GRAPHE Les graphiques',
'Graphe Type choisit Ligne, Barres, XY, Empil'#130' ou Secteur ; X donne les',
'intitul'#130's de l''axe horizontal (ou les valeurs X d''un graphique XY), A '#133' F',
'les s'#130'ries de donn'#130'es. Visualisation (ou F10) montre le graphique en mode',
'texte sur tout l'''#130'cran ; une touche revient. Option : L'#130'gende, Format',
'(lignes, symboles), Titres, Grille, Echelle (automatique ou manuelle),',
'Couleur ou N&B, Intitul'#130's des donn'#130'es. Nom garde plusieurs graphiques',
'dans la feuille ; Sauve '#130'crit l''image texte du graphique (.TXT).',
'',
'@OUTILS Les outils',
'Ecrit-s'#130'rie remplit un champ de nombres (d'#130'but, pas, fin).',
'Hypoth'#138'ses : table '#133' une entr'#130'e (valeurs en colonne, formules en haut)',
'ou '#133' deux entr'#130'es (formule dans le coin). F8 refait la derni'#138're table.',
'Trie : champ des donn'#130'es (sans les en-t'#136'tes), cl'#130's 1 et 2 croissantes',
'ou d'#130'croissantes, Go.',
'Base : champ d''entr'#130'e (avec la ligne des noms de champs), crit'#138'res (noms',
'de champs et valeurs, * et ? dans les libell'#130's, ~ pour exclure, formules',
'comme +B2>1000), sortie ; Cherche, Extrait, Unique, Supprime. F7 refait.',
'Fr'#130'quence compte les valeurs par intervalle ; Matrice inverse ou multiplie;',
'R'#130'gression calcule une r'#130'gression lin'#130'aire (une ou plusieurs X) ;',
'Analyse d'#130'coupe des libell'#130's longs en colonnes (ligne de format |L>>*V>>).',
'',
'@MACROS Les macros',
'Une macro est une colonne de libell'#130's nomm'#130'e \A '#133' \Z (Champ Noms Cr'#130'e,',
'ou Etiquettes '#133' droite d''une colonne de noms). Alt+lettre l''ex'#130'cute ;',
'\0 s''ex'#130'cute '#133' l''ouverture du fichier ; Alt+F3 ex'#130'cute une macro par son',
'nom ; Alt+F2 passe en pas '#133' pas. Chaque caract'#138're est une touche : ~ est',
'Entr'#130'e, {UP} {DOWN} {LEFT} {RIGHT} {PGUP} {PGDN} {HOME} {END} {ESC} {BS}',
'{DEL} {EDIT} {NAME} {ABS} {GOTO} {WINDOW} {QUERY} {TABLE} {CALC} {GRAPH}',
'(suivies d''un nombre de r'#130'p'#130'titions : {DOWN 3}), {?} attend une saisie.',
'Commandes : {BRANCH c} {QUIT} {RETURN} {IF cond} {LET c;valeur}',
'{GETNUMBER "texte";c} {GETLABEL "texte";c} {BLANK c} {BEEP}',
'{MENUBRANCH c} {MENUCALL c} {INDICATE texte} {FOR c;d'#130'but;fin;pas;sp}',
'{PUT plage;col;lig;valeur} {RECALC} et {nom} (sous-programme), ainsi que',
'les anciennes /XI /XG /XC /XR /XQ /XM /XN /XL.',
'',
'@SYSTEME Le syst'#138'me',
'Syst'#138'me ouvre une invite CMD.EXE dans la m'#136'me session ; tapez EXIT pour',
'revenir au tableur, la feuille est intacte. Transfert R'#130'pertoire change le',
'r'#130'pertoire de travail ; Feuille Global D'#130'faut M'#133'j enregistre les r'#130'glages',
'(r'#130'pertoire, imprimante, marges, international, horloge) dans 123.CNF.',
'',
'@ERREUR Les messages d''erreur',
'En mode ERREUR, le message est sur la ligne d'''#130'tat : Echap ou Entr'#130'e',
'revient. Exemples : Cellule prot'#130'g'#130'e (Feuille Global Protection active),',
'Fichier introuvable, Champ ou nom de champ incorrect, Formule incorrecte',
'(le mode EDIT montre l''erreur).',
'',
'@NOMS Les noms de champs',
'Champ Noms Cr'#130'e donne un nom (15 caract'#138'res au plus) '#133' une cellule ou une',
'plage ; le nom s''utilise dans les formules (@SUM(VENTES)) et partout o'#151,
'un champ est demand'#130' (F3 liste les noms). Une formule dont la plage est',
'celle d''un nom est montr'#130'e avec ce nom. D'#130'truit, RAZ, Etiquettes (noms',
'tir'#130's de libell'#130's voisins) et Table (liste des noms dans la feuille).',
'',
'@FICHIERS2 Liste des fichiers',
'Quand une commande demande un nom de fichier, la ligne 3 liste les',
'fichiers du r'#130'pertoire : fl'#138'ches gauche et droite pour choisir, F3 pour',
'la liste sur tout l'''#130'cran, ou tapez un autre nom. L''extension .WK1 est',
'ajout'#130'e si vous n''en tapez pas.',
'',
'@APROPOS A propos',
'Zero 1-2-3 version 1.0 pour OS2-Zero.',
'(c) 2026 Sylvain Maltais - www.gladir.com',
'D''apr'#138's le prototype 123.PAS du d'#130'p'#147't Corail de l''auteur.',
'Lit et '#130'crit les fichiers de Lotus 1-2-3 (.WK1, .WKS, .WK3, .WK4) ;',
'Lotus 1-2-3 est',
'une marque de son propri'#130'taire, cit'#130'e ici pour d'#130'signer le format.');

Procedure InitHelp;
Var K : LongInt;
Begin
  NHelpTopics := 0;
  For K := 0 To NHelpSrc - 1 Do
    If (HelpSrc[K] <> '') And (HelpSrc[K][1] = '@') And (NHelpTopics < MaxHelpTopics) Then
    Begin
      HelpTopicName[NHelpTopics] := HelpSrc[K];
      HelpTopicLine[NHelpTopics] := K;
      Inc(NHelpTopics);
    End;
End;

Function HelpTopicOf(S : String) : LongInt;
Var K, P : LongInt; N : String;
Begin
  HelpTopicOf := 0;
  S := UpStr(S);
  If S = 'NOMS' Then S := 'NOMS'
  Else If S = 'FICHIERS' Then S := 'FICHIERS2'
  Else If (S = 'ERREUR') Then S := 'ERREUR'
  Else If (S = 'CHERCHE') Then S := 'OUTILS'
  Else If (S = 'STAT') Or (S = 'ATTENTE') Or (S = 'AIDE') Then S := 'SOMMAIRE';
  For K := 0 To NHelpTopics - 1 Do
  Begin
    N := HelpTopicName[K];
    P := Pos(' ', N);
    If UpStr(Copy(N, 2, P - 2)) = S Then
    Begin
      HelpTopicOf := K;
      Exit;
    End;
  End;
End;

Procedure ShowHelp(Topic : String);
Var T, Top, K, Y, N, Sel, First, Last, SaveMode, Key : LongInt; S : String; Index : Boolean;
Begin
  If NHelpTopics = 0 Then InitHelp;
  SaveMode := Mode;
  Mode := mdHelp;
  T := HelpTopicOf(Topic);
  Index := T = 0;
  Sel := 1;
  Top := 0;
  Repeat
    FillR(0, 0, ScrW - 1, ScrH - 1, ' ', atNorm);
    PutS(0, 0, PadR(' ' + ProgName + ' - Aide', ScrW - 6), atBorder);
    PutS(ScrW - 6, 0, ' AIDE ', atMode);
    First := HelpTopicLine[T];
    If T < NHelpTopics - 1 Then Last := HelpTopicLine[T + 1] - 1 Else Last := NHelpSrc - 1;
    S := HelpSrc[First];
    PutS(1, 1, Copy(S, Pos(' ', S) + 1, 78), atTitle);
    Y := 3;
    N := Last - First;
    If Index Then
    Begin
      For K := First + 1 To Last Do
      Begin
        PutS(1, Y, HelpSrc[K], atNorm);
        Inc(Y);
      End;
      Inc(Y);
      For K := 1 To NHelpTopics - 1 Do
      Begin
        S := HelpTopicName[K];
        S := Copy(S, Pos(' ', S) + 1, 60);
        If K = Sel Then PutS(4, Y, PadR(S, 50), atPtr) Else PutS(4, Y, S, atNorm);
        Inc(Y);
        If Y >= ScrH - 1 Then Break;
      End;
    End
    Else
    Begin
      For K := First + 1 + Top To Last Do
      Begin
        If Y >= ScrH - 1 Then Break;
        PutS(1, Y, HelpSrc[K], atNorm);
        Inc(Y);
      End;
    End;
    PutS(0, ScrH - 1, PadR(' F1 sommaire   Echap retour au tableur   Pg.pr'#130'c Pg.suiv', ScrW), atBorder);
    CurOn := False;
    Flush;
    If TestMode Or ConsoleOut Then
    Begin
      If QEmpty Then Break;
    End;
    Key := RawKey;
    Case Key Of
      kEsc, kMouseR : Break;
      kF1 :
        Begin
          T := 0; Index := True; Top := 0;
        End;
      kBS :
        If Not Index Then
        Begin
          T := 0; Index := True; Top := 0;
        End
        Else Break;
      kUp :
        If Index Then
        Begin
          If Sel > 1 Then Dec(Sel);
        End
        Else If Top > 0 Then Dec(Top);
      kDown :
        If Index Then
        Begin
          If Sel < NHelpTopics - 1 Then Inc(Sel);
        End
        Else If Top < N - 1 Then Inc(Top);
      kPgUp : If Not Index Then Top := MaxI(0, Top - (ScrH - 5));
      kPgDn : If Not Index Then
              Begin
                If Top + ScrH - 5 < N Then Top := Top + ScrH - 5;
              End;
      kEnter :
        If Index Then
        Begin
          T := Sel; Index := False; Top := 0;
        End;
      kMouse :
        If Index And (MouY >= 3 + (HelpTopicLine[1] - 1) + 1) Then
        Begin
          K := MouY - (3 + (HelpTopicLine[1] - 1) + 1) + 1;
          If (K >= 1) And (K < NHelpTopics) Then
          Begin
            T := K; Sel := K; Index := False; Top := 0;
          End;
        End;
    End;
    If Quit Then Break;
  Until False;
  Invalidate;
  Mode := SaveMode;
End;

{ ==================================================================== }
{ Partie 16 - Arbre des menus et commandes                             }
{ ==================================================================== }

Const
  cNone = 0; cUp = 1; cReady = 2;
  cWGFormat = 10; cWGLabL = 11; cWGLabR = 12; cWGLabC = 13; cWGWidth = 14;
  cWGRNat = 15; cWGRCol = 16; cWGRRow = 17; cWGRAuto = 18; cWGRMan = 19; cWGRIter = 20;
  cWGProtOn = 21; cWGProtOff = 22; cWGZeroNo = 23; cWGZeroYes = 24;
  cWGDPrn = 25; cWGDDir = 26; cWGDStat = 27; cWGDUpd = 28; cWGDIntl = 29; cWGDClock = 30;
  cWInsCol = 31; cWInsRow = 32; cWDelCol = 33; cWDelRow = 34;
  cWColW = 35; cWColStd = 36; cWColHide = 37; cWColShow = 38; cWColRW = 39; cWColRStd = 40;
  cWErase = 41; cWTBoth = 42; cWTH = 43; cWTV = 44; cWTNone = 45;
  cWWH = 46; cWWV = 47; cWWSync = 48; cWWUnsync = 49; cWWClear = 50;
  cWStatus = 51; cWPage = 52;
  cRFormat = 60; cRLabL = 61; cRLabR = 62; cRLabC = 63; cRErase = 64;
  cRNCreate = 65; cRNDelete = 66; cRNLabR = 67; cRNLabD = 68; cRNLabL = 69; cRNLabU = 70;
  cRNReset = 71; cRNTable = 72; cRJustify = 73; cRProt = 74; cRUnprot = 75; cRInput = 76;
  cRValue = 77; cRTrans = 78; cRSearch = 79;
  cCopy = 80; cMove = 81;
  cFRetrieve = 90; cFSave = 91; cFCombCopy = 92; cFCombAdd = 93; cFCombSub = 94;
  cFXFormulas = 95; cFXValues = 96; cFEraseW = 97; cFEraseP = 98; cFEraseG = 99; cFEraseO = 100;
  cFListW = 101; cFListP = 102; cFListG = 103; cFListO = 104; cFImpText = 105; cFImpNum = 106;
  cFDir = 107;
  cPPrinter = 110; cPFile = 111; cPRange = 112; cPLine = 113; cPPage = 114;
  cPOHead = 115; cPOFoot = 116; cPOML = 117; cPOMR = 118; cPOMT = 119; cPOMB = 120;
  cPOBC = 121; cPOBR = 122; cPOSetup = 123; cPOPgLen = 124;
  cPOOAsDisp = 125; cPOOForm = 126; cPOOFmt = 127; cPOOUnf = 128;
  cPCAll = 129; cPCRange = 130; cPCBord = 131; cPCFmt = 132; cPAlign = 133; cPGo = 134; cPQuit = 135;
  cPOQuit = 136;
  cGTLine = 140; cGTBar = 141; cGTXY = 142; cGTStack = 143; cGTPie = 144;
  cGX = 145; { 145 a 151 : X, A a F }
  cGRAll = 152; cGRX = 153; { 153 a 159 : RAZ X, A a F }
  cGView = 160; cGSave = 161;
  cGOLeg = 162; { 162 a 167 : legendes A a F }
  cGOFmt = 168; { 168 : graphique, 169 a 174 : A a F }
  cGOTitle = 175; { 175 a 178 }
  cGOGridH = 179; cGOGridV = 180; cGOGridB = 181; cGOGridN = 182;
  cGOScaleY = 183; cGOScaleX = 184; cGOSkip = 185; cGOColor = 186; cGOBW = 187;
  cGOLab = 188; { 188 a 193 : intitules A a F }
  cGOQuit = 194;
  cGNUse = 195; cGNCreate = 196; cGNDelete = 197; cGNReset = 198; cGNTable = 199;
  cGQuit = 200; cGRQuit = 201;
  cDFill = 210; cDT1 = 211; cDT2 = 212; cDTReset = 213;
  cDSRange = 214; cDSKey1 = 215; cDSKey2 = 216; cDSReset = 217; cDSGo = 218;
  cDQIn = 219; cDQCrit = 220; cDQOut = 221; cDQFind = 222; cDQExt = 223; cDQUniq = 224;
  cDQDel = 225; cDQReset = 226; cDDist = 227; cDMInv = 228; cDMMul = 229;
  cDRX = 230; cDRY = 231; cDROut = 232; cDRIntC = 233; cDRIntZ = 234; cDRGo = 235; cDRReset = 236;
  cDPFCreate = 237; cDPFEdit = 238; cDPIn = 239; cDPOut = 240; cDPReset = 241; cDPGo = 242;
  cSystem = 250; cQuitYes = 251;
  cDefQuit = 252;

Function MNew(Parent : LongInt; Name, Desc : String; Cmd : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := MCount;
  If N >= MaxMenu Then
  Begin
    MNew := 0;
    Exit;
  End;
  Inc(MCount);
  MName[N] := Name; MDesc[N] := Desc;
  MFirst[N] := -1; MNext[N] := -1; MParent[N] := Parent; MCmd[N] := Cmd;
  If Parent >= 0 Then
  Begin
    If MFirst[Parent] < 0 Then MFirst[Parent] := N
    Else
    Begin
      K := MFirst[Parent];
      While MNext[K] >= 0 Do K := MNext[K];
      MNext[K] := N;
    End;
  End;
  MNew := N;
End;

Const
  e_ = #130; a_ = #133; ee = #138; ec = #136; ci = #135; oc = #147;

Procedure AddLetters(P : LongInt; Base : LongInt; Verb : String);
Var K : LongInt;
Begin
  For K := 1 To 6 Do
    MNew(P, Chr(64 + K), Verb + ' ' + Chr(64 + K), Base + K - 1);
End;

Procedure PrintSub(P : LongInt);
Var O, M, B, A, Z : LongInt;
Begin
  MNew(P, 'Champ', 'D' + e_ + 'termine le champ ' + a_ + ' imprimer', cPRange);
  MNew(P, 'Ligne', 'Fait avancer le papier d''une ligne', cPLine);
  MNew(P, 'Page', 'Fait avancer le papier jusqu''en haut de la page suivante', cPPage);
  O := MNew(P, 'Options', '', 0);
  MNew(O, 'En-t' + ec + 'te', 'Cr' + e_ + 'e une ligne d''en-t' + ec + 'te (| s' + e_ + 'pare gauche, centre, droite ; # page ; @ date)', cPOHead);
  MNew(O, 'Pied', 'Cr' + e_ + 'e une ligne de pied de page', cPOFoot);
  M := MNew(O, 'Marges', '', 0);
  MNew(M, 'Gauche', 'Marge de gauche (0..240)', cPOML);
  MNew(M, 'Droite', 'Marge de droite (0..240)', cPOMR);
  MNew(M, 'Haut', 'Marge du haut (0..32)', cPOMT);
  MNew(M, 'Bas', 'Marge du bas (0..32)', cPOMB);
  B := MNew(O, 'Bordures', '', 0);
  MNew(B, 'Colonnes', 'Colonnes imprim' + e_ + 'es ' + a_ + ' gauche de chaque page', cPOBC);
  MNew(B, 'Lignes', 'Lignes imprim' + e_ + 'es en haut de chaque page', cPOBR);
  MNew(O, 'Setup', 'Cha' + #140 + 'ne de commande de l''imprimante (ex. \027E)', cPOSetup);
  MNew(O, 'Longueur', 'Nombre de lignes par page (10..100)', cPOPgLen);
  A := MNew(O, 'Autres', '', 0);
  MNew(A, 'Tel-quel', 'Imprime le champ tel qu''il est affich' + e_, cPOOAsDisp);
  MNew(A, 'Contenus', 'Imprime le contenu des cellules, une par ligne', cPOOForm);
  MNew(A, 'Format' + e_, 'Imprime avec en-t' + ec + 'tes, pieds et sauts de page', cPOOFmt);
  MNew(A, 'Brut', 'Imprime sans en-t' + ec + 'tes, pieds ni sauts de page', cPOOUnf);
  MNew(O, 'Quitte', 'Revient au menu d''impression', cPOQuit);
  Z := MNew(P, 'RAZ', '', 0);
  MNew(Z, 'Tout', 'Annule tous les param' + ee + 'tres d''impression', cPCAll);
  MNew(Z, 'Champ', 'Annule le champ d''impression', cPCRange);
  MNew(Z, 'Bordures', 'Annule les bordures', cPCBord);
  MNew(Z, 'Format', 'Remet les marges, la longueur et le setup par d' + e_ + 'faut', cPCFmt);
  MNew(P, 'Aligne', 'Indique que le papier est en haut de page', cPAlign);
  MNew(P, 'Go', 'Imprime le champ', cPGo);
  MNew(P, 'Quitte', 'Termine l''impression et revient au mode PRET', cPQuit);
End;

Procedure BuildMenus;
Var F, G, N, P, Q, R, T, U, D, X, Y, W : LongInt;
Begin
  MCount := 0;
  MRoot := MNew(-1, '', '', 0);
  { Feuille }
  F := MNew(MRoot, 'Feuille', 'Global, Ins' + ee + 're, D' + e_ + 'truit, Colonne, RAZ, Titres, Fen' + ec + 'tre, Statut, Page', 0);
  G := MNew(F, 'Global', 'D' + e_ + 'termine les param' + ee + 'tres de la feuille', 0);
  MNew(G, 'Format', 'D' + e_ + 'termine le format global des nombres', cWGFormat);
  N := MNew(G, 'Aligne', 'Alignement des nouveaux libell' + e_ + 's', 0);
  MNew(N, 'Gauche', 'Aligne les nouveaux libell' + e_ + 's ' + a_ + ' gauche', cWGLabL);
  MNew(N, 'Droite', 'Aligne les nouveaux libell' + e_ + 's ' + a_ + ' droite', cWGLabR);
  MNew(N, 'Centre', 'Centre les nouveaux libell' + e_ + 's', cWGLabC);
  MNew(G, 'Largeur', 'D' + e_ + 'termine la largeur standard des colonnes', cWGWidth);
  N := MNew(G, 'Recalcul', '', 0);
  MNew(N, 'Naturel', 'Calcule d''abord les cellules dont d' + e_ + 'pend une formule', cWGRNat);
  MNew(N, 'Colonne', 'Calcule colonne par colonne', cWGRCol);
  MNew(N, 'Ligne', 'Calcule ligne par ligne', cWGRRow);
  MNew(N, 'Automatique', 'Recalcule ' + a_ + ' chaque modification', cWGRAuto);
  MNew(N, 'Manuel', 'Recalcule seulement avec F9 (indicateur CALC)', cWGRMan);
  MNew(N, 'It' + e_ + 'ration', 'Nombre de passages du recalcul (1..50)', cWGRIter);
  N := MNew(G, 'Protection', '', 0);
  MNew(N, 'Active', 'Interdit de modifier les cellules prot' + e_ + 'g' + e_ + 'es', cWGProtOn);
  MNew(N, 'Inactive', 'Permet de modifier toutes les cellules', cWGProtOff);
  N := MNew(G, 'Z' + e_ + 'ro', '', 0);
  MNew(N, 'Non', 'Affiche les valeurs nulles', cWGZeroNo);
  MNew(N, 'Oui', 'N''affiche pas les valeurs nulles', cWGZeroYes);
  D := MNew(G, 'D' + e_ + 'faut', 'Imprimante, R' + e_ + 'pertoire, Statut, M' + a_ + 'j, Autres, Quitte', 0);
  MNew(D, 'Imprimante', 'Imprimante, marges, longueur et setup par d' + e_ + 'faut', cWGDPrn);
  MNew(D, 'R' + e_ + 'pertoire', 'R' + e_ + 'pertoire de travail par d' + e_ + 'faut', cWGDDir);
  MNew(D, 'Statut', 'Affiche les r' + e_ + 'glages par d' + e_ + 'faut', cWGDStat);
  MNew(D, 'M' + a_ + 'j', 'Enregistre les r' + e_ + 'glages par d' + e_ + 'faut dans 123.CNF', cWGDUpd);
  X := MNew(D, 'Autres', '', 0);
  MNew(X, 'International', 'Ponctuation, monnaie, date et heure', cWGDIntl);
  MNew(X, 'Horloge', 'Date et heure en bas de l''' + e_ + 'cran', cWGDClock);
  MNew(D, 'Quitte', 'Revient au mode PRET', cDefQuit);
  N := MNew(F, 'Ins' + ee + 're', 'Ins' + ee + 're une ou plusieurs colonne(s) ou ligne(s) vierge(s)', 0);
  MNew(N, 'Colonne', 'Ins' + ee + 're des colonnes ' + a_ + ' gauche du champ', cWInsCol);
  MNew(N, 'Ligne', 'Ins' + ee + 're des lignes au-dessus du champ', cWInsRow);
  N := MNew(F, 'D' + e_ + 'truit', 'D' + e_ + 'truit une ou plusieurs colonne(s) ou ligne(s)', 0);
  MNew(N, 'Colonne', 'D' + e_ + 'truit les colonnes du champ', cWDelCol);
  MNew(N, 'Ligne', 'D' + e_ + 'truit les lignes du champ', cWDelRow);
  N := MNew(F, 'Colonne', 'D' + e_ + 'termine les param' + ee + 'tres d''affichage de la colonne actuelle', 0);
  MNew(N, 'Largeur', 'D' + e_ + 'termine la largeur de la colonne actuelle', cWColW);
  MNew(N, 'Standard', 'Remet la largeur standard ' + a_ + ' la colonne actuelle', cWColStd);
  MNew(N, 'Masque', 'Masque des colonnes', cWColHide);
  MNew(N, 'Affiche', 'Affiche des colonnes masqu' + e_ + 'es', cWColShow);
  P := MNew(N, 'Plage', '', 0);
  MNew(P, 'Largeur', 'D' + e_ + 'termine la largeur de plusieurs colonnes', cWColRW);
  MNew(P, 'Standard', 'Remet la largeur standard ' + a_ + ' plusieurs colonnes', cWColRStd);
  N := MNew(F, 'RAZ', 'Efface l''int' + e_ + 'gralit' + e_ + ' de la feuille', 0);
  MNew(N, 'Non', 'N''efface pas la feuille', cUp);
  MNew(N, 'Oui', 'Efface la feuille et ses r' + e_ + 'glages', cWErase);
  N := MNew(F, 'Titres', 'D' + e_ + 'finit des titres horizontaux ou/et verticaux', 0);
  MNew(N, 'Les deux', 'Fige les lignes au-dessus et les colonnes ' + a_ + ' gauche du pointeur', cWTBoth);
  MNew(N, 'Horizontaux', 'Fige les lignes au-dessus du pointeur', cWTH);
  MNew(N, 'Verticaux', 'Fige les colonnes ' + a_ + ' gauche du pointeur', cWTV);
  MNew(N, 'Aucun', 'Supprime les titres', cWTNone);
  N := MNew(F, 'Fen' + ec + 'tre', 'D' + e_ + 'termine la s' + e_ + 'paration de l''' + e_ + 'cran et la synchronisation du d' + e_ + 'filement', 0);
  MNew(N, 'Horizontale', 'S' + e_ + 'pare l''' + e_ + 'cran au-dessus du pointeur', cWWH);
  MNew(N, 'Verticale', 'S' + e_ + 'pare l''' + e_ + 'cran ' + a_ + ' gauche du pointeur', cWWV);
  MNew(N, 'Synchro', 'Les deux fen' + ec + 'tres d' + e_ + 'filent ensemble', cWWSync);
  MNew(N, 'D' + e_ + 'synchro', 'Les deux fen' + ec + 'tres d' + e_ + 'filent s' + e_ + 'par' + e_ + 'ment', cWWUnsync);
  MNew(N, 'Unique', 'Revient ' + a_ + ' une seule fen' + ec + 'tre', cWWClear);
  MNew(F, 'Statut', 'Affiche les param' + ee + 'tres de la feuille', cWStatus);
  MNew(F, 'Page', 'Introduit un saut de page au-dessus du pointeur', cWPage);
  { Champ }
  R := MNew(MRoot, 'Champ', 'Format, Aligne, Efface, Noms, Justifie, Prot' + ee + 'ge, D' + e_ + 'prot' + ee + 'ge, Saisie, Valeurs, Transpose', 0);
  MNew(R, 'Format', 'D' + e_ + 'termine le format d''une cellule ou d''un champ de cellules', cRFormat);
  N := MNew(R, 'Aligne', 'Aligne un libell' + e_ + ' ou un champ de libell' + e_ + 's (Gauche, Droite, Centre)', 0);
  MNew(N, 'Gauche', 'Aligne les libell' + e_ + 's ' + a_ + ' gauche', cRLabL);
  MNew(N, 'Droite', 'Aligne les libell' + e_ + 's ' + a_ + ' droite', cRLabR);
  MNew(N, 'Centre', 'Centre les libell' + e_ + 's', cRLabC);
  MNew(R, 'Efface', 'Efface le contenu d''une cellule ou d''un champ de cellules', cRErase);
  N := MNew(R, 'Noms', 'Cr' + e_ + 'e, efface ou modifie des noms de champs', 0);
  MNew(N, 'Cr' + e_ + 'e', 'Cr' + e_ + 'e ou modifie un nom de champ', cRNCreate);
  MNew(N, 'D' + e_ + 'truit', 'D' + e_ + 'truit un nom de champ', cRNDelete);
  P := MNew(N, 'Etiquettes', 'Cr' + e_ + 'e des noms ' + a_ + ' partir de libell' + e_ + 's', 0);
  MNew(P, 'Droite', 'Nomme la cellule ' + a_ + ' droite de chaque libell' + e_, cRNLabR);
  MNew(P, 'Bas', 'Nomme la cellule sous chaque libell' + e_, cRNLabD);
  MNew(P, 'Gauche', 'Nomme la cellule ' + a_ + ' gauche de chaque libell' + e_, cRNLabL);
  MNew(P, 'Haut', 'Nomme la cellule au-dessus de chaque libell' + e_, cRNLabU);
  MNew(N, 'RAZ', 'D' + e_ + 'truit tous les noms de champs', cRNReset);
  MNew(N, 'Table', 'Ecrit la liste des noms et de leurs adresses', cRNTable);
  MNew(R, 'Justifie', 'Ajuste la largeur d''une colonne de libell' + e_ + 's', cRJustify);
  MNew(R, 'Prot' + ee + 'ge', 'Emp' + ec + 'che de modifier un champ si le verrouillage est activ' + e_, cRProt);
  MNew(R, 'D' + e_ + 'prot' + ee + 'ge', 'Permet de modifier un champ', cRUnprot);
  MNew(R, 'Saisie', 'Entre des donn' + e_ + 'es dans les cellules non prot' + e_ + 'g' + e_ + 'es d''un champ', cRInput);
  MNew(R, 'Valeurs', 'Copie un champ et convertit les formules en valeurs', cRValue);
  MNew(R, 'Transpose', 'Copie un champ en inversant les colonnes et les lignes', cRTrans);
  MNew(R, 'Cherche', 'Cherche ou remplace une cha' + #140 + 'ne dans un champ', cRSearch);
  MNew(MRoot, 'Recopie', 'Copie une cellule ou un champ de cellules', cCopy);
  MNew(MRoot, 'D' + e_ + 'place', 'D' + e_ + 'place une cellule ou un champ de cellules', cMove);
  { Transfert }
  T := MNew(MRoot, 'Transfert', 'Charge, Sauve, Associe, Extrait, D' + e_ + 'truit, Liste, Importe, R' + e_ + 'pertoire', 0);
  MNew(T, 'Charge', 'Efface la feuille actuelle et affiche la feuille choisie', cFRetrieve);
  MNew(T, 'Sauve', 'Enregistre l''int' + e_ + 'gralit' + e_ + ' de la feuille dans un fichier feuille', cFSave);
  N := MNew(T, 'Associe', 'Incorpore tout ou partie d''un fichier feuille dans la feuille actuelle', 0);
  MNew(N, 'Copie', 'Copie les cellules du fichier ' + a_ + ' partir du pointeur', cFCombCopy);
  MNew(N, 'Ajoute', 'Ajoute les valeurs du fichier aux cellules num' + e_ + 'riques ou vides', cFCombAdd);
  MNew(N, 'Soustrait', 'Soustrait les valeurs du fichier', cFCombSub);
  N := MNew(T, 'Extrait', 'Enregistre un champ de cellules dans un fichier feuille', 0);
  MNew(N, 'Formules', 'Garde les formules', cFXFormulas);
  MNew(N, 'Valeurs', 'Remplace les formules par leur valeur', cFXValues);
  N := MNew(T, 'D' + e_ + 'truit', 'Supprime un fichier feuille, impression ou graphique', 0);
  MNew(N, 'Feuille', 'Fichiers .WK1, .WKS, .WK3', cFEraseW);
  MNew(N, 'Impression', 'Fichiers .PRN', cFEraseP);
  MNew(N, 'Graphique', 'Fichiers .TXT des graphiques', cFEraseG);
  MNew(N, 'Autre', 'Tous les fichiers', cFEraseO);
  N := MNew(T, 'Liste', 'Affiche les noms des fichiers 1-2-3 dans le r' + e_ + 'pertoire actuel', 0);
  MNew(N, 'Feuille', 'Fichiers .WK1, .WKS, .WK3', cFListW);
  MNew(N, 'Impression', 'Fichiers .PRN', cFListP);
  MNew(N, 'Graphique', 'Fichiers .TXT des graphiques', cFListG);
  MNew(N, 'Autre', 'Tous les fichiers', cFListO);
  N := MNew(T, 'Importe', 'Incorpore le texte ou les nombres d''un fichier d''impression dans la feuille', 0);
  MNew(N, 'Texte', 'Chaque ligne devient un libell' + e_, cFImpText);
  MNew(N, 'Nombres', 'Lit les nombres et les "cha' + #140 + 'nes" de chaque ligne', cFImpNum);
  MNew(T, 'R' + e_ + 'pertoire', 'Affiche et/ou d' + e_ + 'termine le r' + e_ + 'pertoire actuel', cFDir);
  { Impression }
  P := MNew(MRoot, 'Impression', 'Envoie un champ ' + a_ + ' l''imprimante ou ' + a_ + ' un fichier d''impression', 0);
  Q := MNew(P, 'Imprimante', 'Envoie le document ' + a_ + ' l''imprimante', cPPrinter);
  PrintSub(Q);
  Q := MNew(P, 'Fichier', 'Envoie le document ' + a_ + ' un fichier', cPFile);
  PrintSub(Q);
  { Graphe }
  G := MNew(MRoot, 'Graphe', 'Cr' + e_ + 'e un graphique', 0);
  N := MNew(G, 'Type', 'D' + e_ + 'termine le type de graphique', 0);
  MNew(N, 'Ligne', 'Graphique en courbes', cGTLine);
  MNew(N, 'Barres', 'Histogramme', cGTBar);
  MNew(N, 'XY', 'Nuage de points (X num' + e_ + 'riques)', cGTXY);
  MNew(N, 'Empil' + e_, 'Barres empil' + e_ + 'es', cGTStack);
  MNew(N, 'Secteur', 'Camembert (s' + e_ + 'rie A)', cGTPie);
  MNew(G, 'X', 'D' + e_ + 'termine le champ X', cGX);
  For W := 1 To 6 Do
    MNew(G, Chr(64 + W), 'D' + e_ + 'termine le champ de donn' + e_ + 'es ' + Chr(64 + W), cGX + W);
  N := MNew(G, 'RAZ', 'Annule les param' + ee + 'tres du graphique', 0);
  MNew(N, 'Graphique', 'Annule tous les param' + ee + 'tres du graphique', cGRAll);
  MNew(N, 'X', 'Annule le champ X', cGRX);
  For W := 1 To 6 Do MNew(N, Chr(64 + W), 'Annule le champ ' + Chr(64 + W), cGRX + W);
  MNew(N, 'Quitte', 'Revient au menu Graphe', cGRQuit);
  MNew(G, 'Visualisation', 'Affiche le graphique actuel', cGView);
  MNew(G, 'Sauve', 'Sauve le graphique actuel pour impression ult' + e_ + 'rieure', cGSave);
  U := MNew(G, 'Option', 'L' + e_ + 'gende, Format, Titres, Grille, Echelle, Couleur, N&B, Intitul' + e_ + 's', 0);
  N := MNew(U, 'L' + e_ + 'gende', '', 0);
  For W := 1 To 6 Do MNew(N, Chr(64 + W), 'L' + e_ + 'gende de la s' + e_ + 'rie ' + Chr(64 + W), cGOLeg + W - 1);
  N := MNew(U, 'Format', '', 0);
  MNew(N, 'Graphique', 'Format de toutes les s' + e_ + 'ries', cGOFmt);
  For W := 1 To 6 Do MNew(N, Chr(64 + W), 'Format de la s' + e_ + 'rie ' + Chr(64 + W), cGOFmt + W);
  N := MNew(U, 'Titres', '', 0);
  MNew(N, 'Premier', 'Premi' + ee + 're ligne du titre', cGOTitle);
  MNew(N, 'Second', 'Seconde ligne du titre', cGOTitle + 1);
  MNew(N, 'X-axe', 'Titre de l''axe X', cGOTitle + 2);
  MNew(N, 'Y-axe', 'Titre de l''axe Y', cGOTitle + 3);
  N := MNew(U, 'Grille', '', 0);
  MNew(N, 'Horizontale', 'Lignes horizontales', cGOGridH);
  MNew(N, 'Verticale', 'Lignes verticales', cGOGridV);
  MNew(N, 'Les deux', 'Lignes horizontales et verticales', cGOGridB);
  MNew(N, 'Aucune', 'Pas de grille', cGOGridN);
  N := MNew(U, 'Echelle', '', 0);
  MNew(N, 'Y', 'Echelle de l''axe Y', cGOScaleY);
  MNew(N, 'X', 'Echelle de l''axe X (graphique XY)', cGOScaleX);
  MNew(N, 'Saut', 'N''affiche qu''un intitul' + e_ + ' X sur n', cGOSkip);
  MNew(U, 'Couleur', 'Affiche le graphique en couleurs', cGOColor);
  MNew(U, 'N&B', 'Affiche le graphique en noir et blanc', cGOBW);
  N := MNew(U, 'Intitul' + e_ + 's', '', 0);
  For W := 1 To 6 Do MNew(N, Chr(64 + W), 'Intitul' + e_ + 's des donn' + e_ + 'es de la s' + e_ + 'rie ' + Chr(64 + W), cGOLab + W - 1);
  MNew(U, 'Quitte', 'Revient au menu Graphe', cGOQuit);
  N := MNew(G, 'Nom', 'Utilise, cr' + e_ + 'e, efface, ou annule des graphiques nomm' + e_ + 's', 0);
  MNew(N, 'Utilise', 'Rend actuel un graphique nomm' + e_, cGNUse);
  MNew(N, 'Cr' + e_ + 'e', 'Donne un nom au graphique actuel', cGNCreate);
  MNew(N, 'Efface', 'D' + e_ + 'truit un graphique nomm' + e_, cGNDelete);
  MNew(N, 'RAZ', 'D' + e_ + 'truit tous les graphiques nomm' + e_ + 's', cGNReset);
  MNew(N, 'Table', 'Ecrit la liste des graphiques nomm' + e_ + 's', cGNTable);
  MNew(G, 'Quitte', 'Repasse en mode PRET', cGQuit);
  { Outils }
  D := MNew(MRoot, 'Outils', 'Ecrit-s' + e_ + 'rie, Hypoth' + ee + 'ses, Trie, Base, Fr' + e_ + 'quence, Matrice, R' + e_ + 'gression, Analyse', 0);
  MNew(D, 'Ecrit-s' + e_ + 'rie', 'Introduit une s' + e_ + 'rie de nombres dans un champ', cDFill);
  N := MNew(D, 'Hypoth' + ee + 'ses', 'Cr' + e_ + 'e un tableau permettant d''analyser des hypoth' + ee + 'ses', 0);
  MNew(N, '1', 'Table ' + a_ + ' une entr' + e_ + 'e', cDT1);
  MNew(N, '2', 'Table ' + a_ + ' deux entr' + e_ + 'es', cDT2);
  MNew(N, 'RAZ', 'Annule les champs des tables', cDTReset);
  N := MNew(D, 'Trie', 'Trie les enregistrements de donn' + e_ + 'es', 0);
  MNew(N, 'Donn' + e_ + 'es', 'Champ des enregistrements ' + a_ + ' trier', cDSRange);
  MNew(N, 'Primaire', 'Cl' + e_ + ' primaire du tri', cDSKey1);
  MNew(N, 'Secondaire', 'Cl' + e_ + ' secondaire du tri', cDSKey2);
  MNew(N, 'RAZ', 'Annule les param' + ee + 'tres du tri', cDSReset);
  MNew(N, 'Go', 'Trie les donn' + e_ + 'es', cDSGo);
  MNew(N, 'Quitte', 'Repasse en mode PRET', cReady);
  N := MNew(D, 'Base', 'Trouve les enregistrements r' + e_ + 'pondant ' + a_ + ' des crit' + ee + 'res donn' + e_ + 's', 0);
  MNew(N, 'Entr' + e_ + 'e', 'Champ de la base (avec la ligne des noms de champs)', cDQIn);
  MNew(N, 'Crit' + ee + 're', 'Champ des crit' + ee + 'res', cDQCrit);
  MNew(N, 'Sortie', 'Champ de sortie (noms des champs ' + a_ + ' recopier)', cDQOut);
  MNew(N, 'Trouve', 'Montre un ' + a_ + ' un les enregistrements trouv' + e_ + 's', cDQFind);
  MNew(N, 'Recopie', 'Recopie les enregistrements trouv' + e_ + 's dans la sortie', cDQExt);
  MNew(N, 'Unique', 'Recopie les enregistrements trouv' + e_ + 's sans doublons', cDQUniq);
  MNew(N, 'D' + e_ + 'truit', 'Supprime les enregistrements trouv' + e_ + 's de la base', cDQDel);
  MNew(N, 'Annule', 'Annule les champs de la requ' + ec + 'te', cDQReset);
  MNew(N, 'Quitte', 'Repasse en mode PRET', cReady);
  MNew(D, 'Fr' + e_ + 'quence', 'Calcule la distribution de fr' + e_ + 'quence d''un champ', cDDist);
  N := MNew(D, 'Matrice', 'Effectue des calculs de matrice', 0);
  MNew(N, 'Inverse', 'Inverse une matrice carr' + e_ + 'e', cDMInv);
  MNew(N, 'Multiplie', 'Multiplie deux matrices', cDMMul);
  N := MNew(D, 'R' + e_ + 'gression', 'Calcule des r' + e_ + 'gressions lin' + e_ + 'aires', 0);
  MNew(N, 'X', 'Champ des variables ind' + e_ + 'pendantes (16 colonnes au plus)', cDRX);
  MNew(N, 'Y', 'Champ de la variable d' + e_ + 'pendante', cDRY);
  MNew(N, 'Sortie', 'Coin du champ des r' + e_ + 'sultats', cDROut);
  Y := MNew(N, 'Constante', '', 0);
  MNew(Y, 'Calcule', 'Calcule la constante', cDRIntC);
  MNew(Y, 'Z' + e_ + 'ro', 'Force la constante ' + a_ + ' z' + e_ + 'ro', cDRIntZ);
  MNew(N, 'Go', 'Calcule la r' + e_ + 'gression', cDRGo);
  MNew(N, 'RAZ', 'Annule les param' + ee + 'tres de la r' + e_ + 'gression', cDRReset);
  MNew(N, 'Quitte', 'Repasse en mode PRET', cReady);
  N := MNew(D, 'Analyse', 'Analyse une colonne de libell' + e_ + 's dans un champ', 0);
  Y := MNew(N, 'Format-ligne', '', 0);
  MNew(Y, 'Cr' + e_ + 'e', 'Cr' + e_ + 'e une ligne de format au-dessus du pointeur', cDPFCreate);
  MNew(Y, 'Modifie', 'Modifie la ligne de format', cDPFEdit);
  MNew(N, 'Entr' + e_ + 'e', 'Colonne des libell' + e_ + 's ' + a_ + ' analyser (avec la ligne de format)', cDPIn);
  MNew(N, 'Sortie', 'Coin du champ de sortie', cDPOut);
  MNew(N, 'RAZ', 'Annule les champs de l''analyse', cDPReset);
  MNew(N, 'Go', 'D' + e_ + 'coupe les libell' + e_ + 's', cDPGo);
  MNew(N, 'Quitte', 'Repasse en mode PRET', cReady);
  MNew(MRoot, 'Syst' + ee + 'me', 'Sortir de 123, passer sous OS/2 puis revenir ' + a_ + ' 123 (EXIT)', cSystem);
  N := MNew(MRoot, 'Quitte', 'Met fin ' + a_ + ' la session 1-2-3 (avez-vous sauv' + e_ + ' votre travail?)', 0);
  MNew(N, 'Non', 'Ne quitte pas 1-2-3', cUp);
  MNew(N, 'Oui', 'Quitte 1-2-3', cQuitYes);
End;

{ ---- aides des commandes ---- }

Procedure DelFile(N : String);
Var F : File;
Begin
  Assign(F, N);
  Erase(F);
  If IOResult <> 0 Then ;
End;

Procedure RenFile(A, B : String);
Var F : File;
Begin
  Assign(F, A);
  Rename(F, B);
  If IOResult <> 0 Then ;
End;

Function AskSR(Prompt : String; Idx : LongInt) : Boolean;
Var X : TRng;
Begin
  X := SR[Idx];
  If Not RngOk(X) Then SetRng(X, CurC, CurR, CurC, CurR);
  AskSR := False;
  If AskRange(Prompt, X) Then
  Begin
    SR[Idx] := X;
    AskSR := True;
  End;
End;

Function AskFile(Prompt : String; Var N : String; Masks : String) : Boolean;
Var K : LongInt; M : String;
Begin
  If Masks = 'WK' Then ListSheetFiles
  Else
  Begin
    ListFiles(Masks);
    LoadFileItems;
  End;
  K := 0;
  M := N;
  AskFile := AskFromList(Prompt + ' ', M, NFList, FileItems, mdFiles);
  N := Trim(M);
  If N = '' Then AskFile := False;
End;

Procedure RunSystem;
{$IFDEF OS2PC}
Var Res : Array[0..1] Of LongInt; Rc, K : LongInt; Cmd : String; Blank : Word;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  If TestMode Or ConsoleOut Then Exit;
  Cmd := GetEnv('COMSPEC');
  If Cmd = '' Then Cmd := 'C:\CMD.EXE';
  ReleaseMouse;
  For K := 0 To ScrH * ScrW - 1 Do Scr[K] := $0720;
  PutS(0, 0, '(Tapez EXIT pour revenir ' + #133 + ' ' + ProgName + ')', $07);
  CurX := 0; CurY := 2; CurOn := True; InsMode := False;
  Invalidate;
  Flush;
  PutZ(ArgBuf, NameOf(Cmd));
  K := Length(NameOf(Cmd)) + 1;
  ArgBuf[K] := 0; ArgBuf[K + 1] := 0;
  PutZ(NameZ, Cmd);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ));
  If Rc <> 0 Then ErrorMsg('Impossible de lancer ' + Cmd);
  Blank := 0;
  InsMode := True;
  Invalidate;
{$ENDIF}
End;

Function GraphRangeCmd(K : LongInt) : LongInt;
Var X : TRng; S : String;
Begin
  If K = 0 Then S := 'X' Else S := Chr(64 + K);
  X := Gr.R[K];
  If Not RngOk(X) Then SetRng(X, CurC, CurR, CurC, CurR);
  If AskRange('Entrez le champ ' + S + ' : ', X) Then Gr.R[K] := X;
  GraphRangeCmd := rStay;
End;

Procedure ScaleMenu(IsY : Boolean);
Var K : LongInt; D : Double; F : Byte;
Begin
  Repeat
    DynClear;
    DynAdd('Automatique', 'Echelle calcul' + #130 + 'e d''apr' + #138 + 's les donn' + #130 + 'es');
    DynAdd('Manuel', 'Echelle fix' + #130 + 'e par Inf' + #130 + 'rieur et Sup' + #130 + 'rieur');
    DynAdd('Inf' + #130 + 'rieur', 'Valeur du bas de l''' + #130 + 'chelle');
    DynAdd('Sup' + #130 + 'rieur', 'Valeur du haut de l''' + #130 + 'chelle');
    DynAdd('Format', 'Format des graduations');
    DynAdd('Quitte', 'Revient au menu Option');
    K := DynMenu(0);
    Case K Of
      0 : If IsY Then Gr.YAuto := True Else Gr.XAuto := True;
      1 : If IsY Then Gr.YAuto := False Else Gr.XAuto := False;
      2 :
        Begin
          If IsY Then D := Gr.YLow Else D := Gr.XLow;
          If AskNumber('Entrez la valeur inf' + #130 + 'rieure : ', D) Then
            If IsY Then Gr.YLow := D Else Gr.XLow := D;
        End;
      3 :
        Begin
          If IsY Then D := Gr.YHigh Else D := Gr.XHigh;
          If AskNumber('Entrez la valeur sup' + #130 + 'rieure : ', D) Then
            If IsY Then Gr.YHigh := D Else Gr.XHigh := D;
        End;
      4 :
        Begin
          If IsY Then F := Gr.YFmt Else F := Gr.XFmt;
          If AskFormat(F, False) Then
            If IsY Then Gr.YFmt := F Else Gr.XFmt := F;
        End;
    Else
      Exit;
    End;
  Until Quit Or MenuBreak;
End;

Procedure IntlMenu;
Var K : LongInt; S : String;
Begin
  DynClear;
  DynAdd('Ponctuation', 'Point d' + #130 + 'cimal et s' + #130 + 'parateur des milliers');
  DynAdd('Monnaie', 'Symbole mon' + #130 + 'taire');
  DynAdd('Date', 'Formats de date internationaux (D4 et D5)');
  DynAdd('Heure', 'Formats d''heure internationaux (D8 et D9)');
  K := DynMenu(0);
  Case K Of
    0 :
      Begin
        DynClear;
        DynAdd('A', 'Point d' + #130 + 'cimal . et milliers ,');
        DynAdd('B', 'Virgule d' + #130 + 'cimale , et milliers .');
        DynAdd('C', 'Point d' + #130 + 'cimal . et milliers espace');
        DynAdd('D', 'Virgule d' + #130 + 'cimale , et milliers espace');
        Case DynMenu(0) Of
          0 : Begin DecPt := '.'; ThouSep := ','; End;
          1 : Begin DecPt := ','; ThouSep := '.'; End;
          2 : Begin DecPt := '.'; ThouSep := ' '; End;
          3 : Begin DecPt := ','; ThouSep := ' '; End;
        End;
      End;
    1 :
      Begin
        S := CurSym;
        If AskReplace('Entrez le symbole mon' + #130 + 'taire : ', S) Then CurSym := Copy(S, 1, 6);
        DynClear;
        DynAdd('Pr' + #130 + 'fixe', 'Le symbole est avant le nombre');
        DynAdd('Suffixe', 'Le symbole est apr' + #138 + 's le nombre');
        K := DynMenu(0);
        If K = 0 Then CurPrefix := True Else If K = 1 Then CurPrefix := False;
      End;
    2 :
      Begin
        DynClear;
        DynAdd('A', 'MM/JJ/AA');
        DynAdd('B', 'JJ/MM/AA');
        DynAdd('C', 'JJ.MM.AA');
        DynAdd('D', 'AA-MM-JJ');
        K := DynMenu(DateIntl);
        If K >= 0 Then DateIntl := K;
      End;
    3 :
      Begin
        DynClear;
        DynAdd('A', 'HH:MM:SS');
        DynAdd('B', 'HH.MM.SS');
        DynAdd('C', 'HH,MM,SS');
        DynAdd('D', 'HHhMMmSSs');
        K := DynMenu(TimeIntl);
        If K >= 0 Then TimeIntl := K;
      End;
  End;
End;

Procedure DefaultPrinter;
Var K : LongInt; S : String;
Begin
  DynClear;
  DynAdd('Nom', 'P' + #130 + 'riph' + #130 + 'rique de l''imprimante (PRN, LPT1...)');
  DynAdd('Marges', 'Marges par d' + #130 + 'faut');
  DynAdd('Longueur', 'Longueur de page par d' + #130 + 'faut');
  DynAdd('Setup', 'Cha' + #140 + 'ne de setup par d' + #130 + 'faut');
  K := DynMenu(0);
  Case K Of
    0 :
      Begin
        S := PrnDevice;
        If AskReplace('Entrez le nom de l''imprimante : ', S) And (S <> '') Then PrnDevice := S;
      End;
    1 :
      Begin
        If AskInt('Marge de gauche (0..240) : ', PrnLeft, 0, 240) Then ;
        If AskInt('Marge de droite (0..240) : ', PrnRight, 0, 240) Then ;
        If AskInt('Marge du haut (0..32) : ', PrnTop, 0, 32) Then ;
        If AskInt('Marge du bas (0..32) : ', PrnBottom, 0, 32) Then ;
      End;
    2 : If AskInt('Lignes par page (10..100) : ', PrnPageLen, 10, 100) Then ;
    3 :
      Begin
        S := PrnSetup;
        If AskText('Entrez la cha' + #140 + 'ne de setup : ', S) Then PrnSetup := Copy(S, 1, 39);
      End;
  End;
End;

Procedure ShowDefaults;
Var Y, K : LongInt;
  Procedure L(T : String);
  Begin
    PutS(2, Y, T, atNorm);
    If TestMode Or ConsoleOut Then Log('  ' + T);
    Inc(Y);
  End;
Begin
  DrawAll;
  FillR(0, 3, ScrW - 1, ScrH - 2, ' ', atNorm);
  Y := 4;
  L('R' + #130 + 'glages par d' + #130 + 'faut');
  L('');
  L('Imprimante : ' + PrnDevice);
  L('Marges : gauche ' + IStr(PrnLeft) + ', droite ' + IStr(PrnRight) + ', haut ' + IStr(PrnTop) + ', bas ' + IStr(PrnBottom));
  L('Longueur de page : ' + IStr(PrnPageLen) + '    Setup : ' + PrnSetup);
  L('R' + #130 + 'pertoire : ' + WorkDir);
  L('Point d' + #130 + 'cimal : ' + DecPt + '    Milliers : "' + ThouSep + '"    Monnaie : ' + CurSym);
  L('Date internationale : ' + IStr(DateIntl + 1) + '    Heure internationale : ' + IStr(TimeIntl + 1));
  L('Fichier des r' + #130 + 'glages : ' + CnfName);
  Flush;
  If Not (TestMode Or ConsoleOut) Then K := RawKey;
End;

Procedure NewFileName(Var S : String);
Begin
  If S = '' Then S := 'FILE0001.WK1';
  If ExtOf(S) = '' Then S := S + '.WK1';
End;

Function ConfirmLoseChanges : Boolean;
Begin
  ConfirmLoseChanges := True;
  If Not Modified Or TestMode Or ConsoleOut Then Exit;
  ConfirmLoseChanges := NoYes('Ne continue pas : la feuille n''est pas sauv' + #130 + 'e',
                               'Continue : les modifications non sauv' + #130 + 'es seront perdues');
End;

Function DoRetrieve : LongInt;
Var N, M : String; K : LongInt;
Begin
  DoRetrieve := rReady;
  If Not ConfirmLoseChanges Then Exit;
  N := '';
  If Not AskFile('Entrez le nom du fichier ' + #133 + ' charger :', N, 'WK') Then
  Begin
    DoRetrieve := rStay;
    Exit;
  End;
  Mode := mdWait;
  DrawAll;
  M := LoadSheet(N);
  Mode := mdReady;
  If M <> '' Then ErrorMsg(M)
  Else
  Begin
    If LoadMsg <> '' Then InfoMsg(LoadMsg);
    K := FindName('\0');
    If K >= 0 Then StartMacro(NmR[K].C1, NmR[K].R1);
  End;
End;

Function DoSave : LongInt;
Var N : String; K : LongInt;
Begin
  DoSave := rReady;
  N := FileName;
  If N = '' Then
  Begin
    N := 'FILE0001.WK1';
    ListSheetFiles;
  End;
  If Not AskFile('Entrez le nom du fichier ' + #133 + ' sauver :', N, 'WK') Then
  Begin
    DoSave := rStay;
    Exit;
  End;
  NewFileName(N);
  If FileExists(N) And Not (TestMode Or ConsoleOut) Then
  Begin
    DynClear;
    DynAdd('Annule', 'Ne remplace pas le fichier');
    DynAdd('Remplace', 'Remplace le fichier sur le disque');
    DynAdd('Sauvegarde', 'Renomme l''ancien fichier en .BAK puis sauve');
    K := DynMenu(0);
    If (K <= 0) Then Exit;
    If K = 2 Then
    Begin
      If FileExists(ChangeExt(N, '.BAK')) Then DelFile(ChangeExt(N, '.BAK'));
      RenFile(N, ChangeExt(N, '.BAK'));
    End;
  End;
  Mode := mdWait;
  DrawAll;
  If SaveSheet(N) Then
  Begin
    If KindOfName(N) <> ftCSV Then FileName := N;
    Modified := False;
    Mode := mdReady;
    If SaveMsg <> '' Then InfoMsg(SaveMsg);
  End
  Else ErrorMsg('Erreur d''' + #130 + 'criture : ' + N);
  Mode := mdReady;
End;

Function MaskOf(Cmd : LongInt) : String;
Begin
  Case Cmd Of
    0 : MaskOf := 'WK';
    1 : MaskOf := '*.PRN';
    2 : MaskOf := '*.TXT';
  Else
    MaskOf := '*.*';
  End;
End;

{ ---- les commandes ---- }

Function DoCommand(Cmd : LongInt) : LongInt;
Var X, Y : TRng; F : Byte; N, K, C, R : LongInt; S, M : String; D : Double; V : TVal;
Begin
  DoCommand := rReady;
  Case Cmd Of
    cUp, cGRQuit, cGOQuit, cPOQuit, cDefQuit : DoCommand := rUp;
    cReady : DoCommand := rReady;
    { Feuille Global }
    cWGFormat :
      Begin
        F := GlobFmt;
        If AskFormat(F, False) Then
        Begin
          GlobFmt := F And $7F;
          Modified := True;
        End;
      End;
    cWGLabL : GlobLabel := '''';
    cWGLabR : GlobLabel := '"';
    cWGLabC : GlobLabel := '^';
    cWGWidth :
      Begin
        N := DefColW;
        If AskInt('Entrez la largeur standard des colonnes (1..240) : ', N, 1, 240) Then
        Begin
          DefColW := N;
          Modified := True;
        End;
      End;
    cWGRNat : Begin RecalcOrder := 0; DoCommand := rUp; End;
    cWGRCol : Begin RecalcOrder := 1; DoCommand := rUp; End;
    cWGRRow : Begin RecalcOrder := 2; DoCommand := rUp; End;
    cWGRAuto :
      Begin
        RecalcAuto := True;
        If NeedCalc Then Recalc;
        DoCommand := rUp;
      End;
    cWGRMan : Begin RecalcAuto := False; DoCommand := rUp; End;
    cWGRIter :
      Begin
        N := IterCount;
        If AskInt('Entrez le nombre d''it' + #130 + 'rations (1..50) : ', N, 1, 50) Then IterCount := N;
        DoCommand := rUp;
      End;
    cWGProtOn : GlobProt := True;
    cWGProtOff : GlobProt := False;
    cWGZeroNo : GlobZero := False;
    cWGZeroYes : GlobZero := True;
    cWGDPrn : Begin DefaultPrinter; DoCommand := rStay; End;
    cWGDDir :
      Begin
        S := WorkDir;
        If AskReplace('Entrez le r' + #130 + 'pertoire par d' + #130 + 'faut : ', S) Then WorkDir := S;
        DoCommand := rStay;
      End;
    cWGDStat : Begin ShowDefaults; DoCommand := rStay; End;
    cWGDUpd : Begin SaveConfig; DoCommand := rStay; End;
    cWGDIntl : Begin IntlMenu; DoCommand := rStay; End;
    cWGDClock :
      Begin
        DynClear;
        DynAdd('Standard', 'Date JJ-MMM-AA et heure');
        DynAdd('International', 'Date et heure internationales');
        DynAdd('Aucune', 'Pas d''horloge');
        DynAdd('Fichier', 'Nom du fichier au lieu de l''horloge');
        K := DynMenu(ClockKind);
        If K >= 0 Then ClockKind := K;
        DoCommand := rStay;
      End;
    { Insere, Detruit }
    cWInsCol, cWInsRow, cWDelCol, cWDelRow :
      Begin
        If Cmd = cWInsCol Then S := 'Entrez le champ d''insertion des colonnes : '
        Else If Cmd = cWInsRow Then S := 'Entrez le champ d''insertion des lignes : '
        Else If Cmd = cWDelCol Then S := 'Entrez le champ des colonnes ' + #133 + ' d' + #130 + 'truire : '
        Else S := 'Entrez le champ des lignes ' + #133 + ' d' + #130 + 'truire : ';
        If AskRangeHere(S, X) Then
        Begin
          If GlobProt And ((Cmd = cWDelCol) Or (Cmd = cWDelRow)) Then
          Begin
            If Cmd = cWDelCol Then SetRng(Y, X.C1, 0, X.C2, MaxR - 1) Else SetRng(Y, 0, X.R1, MaxC - 1, X.R2);
          End;
          Case Cmd Of
            cWInsCol : InsertCols(X.C1, X.C2 - X.C1 + 1);
            cWInsRow : InsertRows(X.R1, X.R2 - X.R1 + 1);
            cWDelCol : DeleteCols(X.C1, X.C2 - X.C1 + 1);
          Else
            DeleteRows(X.R1, X.R2 - X.R1 + 1);
          End;
        End;
      End;
    cWColW :
      Begin
        N := ColWidth(CurC);
        If AskInt('Entrez la largeur de la colonne (1..240) : ', N, 1, 240) Then
        Begin
          ColW[CurC] := N;
          Modified := True;
        End;
      End;
    cWColStd : Begin ColW[CurC] := 0; Modified := True; End;
    cWColHide, cWColShow, cWColRW, cWColRStd :
      Begin
        If Cmd = cWColHide Then S := 'Entrez les colonnes ' + #133 + ' masquer : '
        Else If Cmd = cWColShow Then S := 'Entrez les colonnes ' + #133 + ' afficher : '
        Else S := 'Entrez le champ des colonnes : ';
        If AskRangeHere(S, X) Then
        Begin
          N := DefColW;
          If Cmd = cWColRW Then
            If Not AskInt('Entrez la largeur des colonnes (1..240) : ', N, 1, 240) Then Exit;
          For C := X.C1 To X.C2 Do
            Case Cmd Of
              cWColHide : ColHide[C] := True;
              cWColShow : ColHide[C] := False;
              cWColRW : ColW[C] := N;
            Else
              ColW[C] := 0;
            End;
          If (Cmd = cWColHide) And ColHide[CurC] Then
            While (CurC < MaxC - 1) And ColHide[CurC] Do Inc(CurC);
          Modified := True;
        End;
      End;
    cWErase :
      Begin
        ResetSheet;
        Invalidate;
      End;
    cWTBoth : SetTitles(3);
    cWTH : SetTitles(1);
    cWTV : SetTitles(2);
    cWTNone : SetTitles(0);
    cWWH : SplitWindow(1);
    cWWV : SplitWindow(2);
    cWWSync : SyncScroll := True;
    cWWUnsync : SyncScroll := False;
    cWWClear : SplitWindow(0);
    cWStatus : ShowStatus;
    cWPage :
      Begin
        InsertRows(CurR, 1);
        SetLabel(CurC, CurR, '|::');
        Changed;
      End;
    { Champ }
    cRFormat :
      Begin
        F := $7F;
        If AskFormat(F, True) Then
          If AskRangeHere('Entrez le champ ' + #133 + ' formater : ', X) Then FormatRange(X, F);
      End;
    cRLabL, cRLabR, cRLabC :
      If AskRangeHere('Entrez le champ des libell' + #130 + 's : ', X) Then
        Case Cmd Of
          cRLabL : AlignRange(X, '''');
          cRLabR : AlignRange(X, '"');
        Else
          AlignRange(X, '^');
        End;
    cRErase :
      If AskRangeHere('Entrez le champ ' + #133 + ' effacer : ', X) Then
      Begin
        If RangeProtected(X) Then ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e') Else EraseRange(X);
      End;
    cRNCreate :
      Begin
        S := '';
        LoadNameItems;
        If AskFromList('Entrez le nom : ', S, NNames, NameItems, mdNames) Then
        Begin
          S := UpStr(Trim(S));
          If Not ValidName(S) Then ErrorMsg('Nom incorrect')
          Else
          Begin
            K := FindName(S);
            If K >= 0 Then X := NmR[K] Else SetRng(X, CurC, CurR, CurC, CurR);
            If AskRange('Entrez le champ : ', X) Then
            Begin
              AddName(S, X.C1, X.R1, X.C2, X.R2);
              Changed;
            End;
          End;
        End;
      End;
    cRNDelete :
      Begin
        S := '';
        LoadNameItems;
        If AskFromList('Entrez le nom ' + #133 + ' d' + #130 + 'truire : ', S, NNames, NameItems, mdNames) Then
        Begin
          K := FindName(S);
          If K >= 0 Then
          Begin
            DelName(K);
            Changed;
          End
          Else ErrorMsg('Nom inconnu');
        End;
      End;
    cRNLabR, cRNLabD, cRNLabL, cRNLabU :
      If AskRangeHere('Entrez le champ des libell' + #130 + 's : ', X) Then
      Begin
        NameLabels(X, Cmd - cRNLabR);
        Changed;
      End;
    cRNReset :
      Begin
        NNames := 0;
        Changed;
      End;
    cRNTable :
      Begin
        C := CurC; R := CurR;
        If AskCell('Entrez le coin de la table des noms : ', C, R) Then NameTable(C, R);
      End;
    cRJustify :
      If AskRangeHere('Entrez le champ ' + #133 + ' justifier : ', X) Then JustifyRange(X, X.R2 > X.R1);
    cRProt, cRUnprot :
      If AskRangeHere('Entrez le champ : ', X) Then ProtectRange(X, Cmd = cRProt);
    cRInput :
      Begin
        X := SR[srInput];
        If Not RngOk(X) Then SetRng(X, CurC, CurR, CurC, CurR);
        If AskRange('Entrez le champ de saisie : ', X) Then
        Begin
          SR[srInput] := X;
          C := CurC; R := CurR;
          InputRange(X);
          CurC := C; CurR := R;
        End;
      End;
    cRValue, cRTrans, cCopy, cMove :
      Begin
        Case Cmd Of
          cRValue : S := 'Entrez le champ ' + #133 + ' convertir : ';
          cRTrans : S := 'Entrez le champ ' + #133 + ' transposer : ';
          cCopy : S := 'Entrez le champ ' + #133 + ' copier : ';
        Else
          S := 'Entrez le champ ' + #133 + ' d' + #130 + 'placer : ';
        End;
        If AskRangeHere(S, X) Then
        Begin
          { la cible : un coin (ou une plage pour Recopie) }
          If Cmd = cCopy Then S := 'Entrez le champ de destination : ' Else S := 'Entrez la destination : ';
          NoRng(Y);
          AskUnanch := True;
          If AskRange(S, Y) Then
            Case Cmd Of
              cCopy : CopyRange(X, Y);
              cMove : MoveRange(X, Y.C1, Y.R1);
              cRValue : ValuesRange(X, Y.C1, Y.R1, False);
            Else
              ValuesRange(X, Y.C1, Y.R1, True);
            End;
        End;
      End;
    cRSearch :
      If AskRangeHere('Entrez le champ de la recherche : ', X) Then SearchRange(X);
    { Transfert }
    cFRetrieve : DoCommand := DoRetrieve;
    cFSave : DoCommand := DoSave;
    cFCombCopy, cFCombAdd, cFCombSub :
      Begin
        DynClear;
        DynAdd('Tout', 'Incorpore tout le fichier');
        DynAdd('Champ', 'Incorpore un champ nomm' + #130 + ' ou une adresse du fichier');
        K := DynMenu(0);
        If K < 0 Then
        Begin
          DoCommand := rStay;
          Exit;
        End;
        S := '';
        If K = 1 Then
          If Not AskText('Entrez le nom ou l''adresse du champ : ', S) Then Exit;
        N := 0;
        M := '';
        If Not AskFile('Entrez le nom du fichier ' + #133 + ' associer :', M, 'WK') Then Exit;
        If (ExtOf(M) = '') And Not FileExists(M) Then M := M + '.WK1';
        Mode := mdWait;
        DrawAll;
        S := CombineFile(M, Cmd - cFCombCopy + 1, S);
        Mode := mdReady;
        If S <> '' Then ErrorMsg(S);
      End;
    cFXFormulas, cFXValues :
      Begin
        M := '';
        If Not AskFile('Entrez le nom du fichier ' + #133 + ' extraire :', M, 'WK') Then Exit;
        NewFileName(M);
        If AskRangeHere('Entrez le champ ' + #133 + ' extraire : ', X) Then
        Begin
          If FileExists(M) And Not (TestMode Or ConsoleOut) Then
            If Not NoYes('Ne remplace pas le fichier', 'Remplace le fichier sur le disque') Then Exit;
          If Not SaveSheetAs(M, X, True, Cmd = cFXValues) Then ErrorMsg('Erreur d''' + #130 + 'criture : ' + M)
          Else If SaveMsg <> '' Then InfoMsg(SaveMsg);
        End;
      End;
    cFEraseW, cFEraseP, cFEraseG, cFEraseO :
      Begin
        M := '';
        If AskFile('Entrez le nom du fichier ' + #133 + ' d' + #130 + 'truire :', M, MaskOf(Cmd - cFEraseW)) Then
        Begin
          If Not FileExists(M) Then ErrorMsg('Fichier introuvable : ' + M)
          Else If TestMode Or ConsoleOut Or NoYes('Ne d' + #130 + 'truit pas le fichier', 'D' + #130 + 'truit le fichier ' + M) Then
            DelFile(M);
        End;
      End;
    cFListW, cFListP, cFListG, cFListO :
      Begin
        If Cmd = cFListW Then ListSheetFiles Else
        Begin
          ListFiles(MaskOf(Cmd - cFListW));
          LoadFileItems;
        End;
        K := FullList('Fichiers de ' + CurDir, NFList, FileItems);
      End;
    cFImpText, cFImpNum :
      Begin
        M := '';
        If AskFile('Entrez le nom du fichier ' + #133 + ' importer :', M, '*.PRN') Then
        Begin
          If (ExtOf(M) = '') And Not FileExists(M) Then M := M + '.PRN';
          If Not ImportPRN(M, Cmd = cFImpNum) Then ErrorMsg('Impossible de lire ' + M);
        End;
      End;
    cFDir :
      Begin
        S := CurDir;
        If AskReplace('Entrez le r' + #130 + 'pertoire actuel : ', S) Then
        Begin
          ChDir(S);
          If IOResult <> 0 Then ErrorMsg('R' + #130 + 'pertoire introuvable : ' + S);
        End;
      End;
    { Impression }
    cPPrinter, cPFile :
      Begin
        PrnToFile := Cmd = cPFile;
        If PrnToFile Then
        Begin
          M := PrnFile;
          If M = '' Then M := ChangeExt(NameOf(FileName), '.PRN');
          If M = '.PRN' Then M := 'IMPRIM.PRN';
          ListFiles('*.PRN');
          LoadFileItems;
          If Not AskFromList('Entrez le nom du fichier d''impression : ', M, NFList, FileItems, mdFiles) Then
          Begin
            DoCommand := rReady;
            Exit;
          End;
          If ExtOf(M) = '' Then M := M + '.PRN';
          PrnFile := M;
        End;
        PrnStop;
        If Not PrnStart Then
        Begin
          If PrnToFile Then ErrorMsg('Impossible de cr' + #130 + 'er ' + PrnFile)
          Else ErrorMsg('Impossible d''ouvrir l''imprimante ' + PrnDevice);
          DoCommand := rReady;
          Exit;
        End;
        DoCommand := rStay;
      End;
    cPRange : Begin AskSR('Entrez le champ ' + #133 + ' imprimer : ', srPrint); DoCommand := rStay; End;
    cPLine : Begin PrintLine; DoCommand := rStay; End;
    cPPage : Begin PrintPage; DoCommand := rStay; End;
    cPOHead :
      Begin
        S := PrnHeader;
        If AskText('Entrez l''en-t' + #136 + 'te : ', S) Then PrnHeader := S;
        DoCommand := rStay;
      End;
    cPOFoot :
      Begin
        S := PrnFooter;
        If AskText('Entrez le pied de page : ', S) Then PrnFooter := S;
        DoCommand := rStay;
      End;
    cPOML : Begin If AskInt('Entrez la marge de gauche (0..240) : ', PrnLeft, 0, 240) Then ; DoCommand := rUp; End;
    cPOMR : Begin If AskInt('Entrez la marge de droite (0..240) : ', PrnRight, 0, 240) Then ; DoCommand := rUp; End;
    cPOMT : Begin If AskInt('Entrez la marge du haut (0..32) : ', PrnTop, 0, 32) Then ; DoCommand := rUp; End;
    cPOMB : Begin If AskInt('Entrez la marge du bas (0..32) : ', PrnBottom, 0, 32) Then ; DoCommand := rUp; End;
    cPOBC : Begin AskSR('Entrez le champ des colonnes de bordure : ', srBordC); DoCommand := rUp; End;
    cPOBR : Begin AskSR('Entrez le champ des lignes de bordure : ', srBordR); DoCommand := rUp; End;
    cPOSetup :
      Begin
        S := PrnSetup;
        If AskText('Entrez la cha' + #140 + 'ne de setup : ', S) Then PrnSetup := Copy(S, 1, 39);
        DoCommand := rStay;
      End;
    cPOPgLen : Begin If AskInt('Entrez la longueur de page (10..100) : ', PrnPageLen, 10, 100) Then ; DoCommand := rStay; End;
    cPOOAsDisp : Begin PrnFormulas := False; DoCommand := rUp; End;
    cPOOForm : Begin PrnFormulas := True; DoCommand := rUp; End;
    cPOOFmt : Begin PrnUnformatted := False; DoCommand := rUp; End;
    cPOOUnf : Begin PrnUnformatted := True; DoCommand := rUp; End;
    cPCAll :
      Begin
        NoRng(SR[srPrint]); NoRng(SR[srBordC]); NoRng(SR[srBordR]);
        ResetPrint;
        DoCommand := rUp;
      End;
    cPCRange : Begin NoRng(SR[srPrint]); DoCommand := rUp; End;
    cPCBord : Begin NoRng(SR[srBordC]); NoRng(SR[srBordR]); DoCommand := rUp; End;
    cPCFmt :
      Begin
        PrnLeft := 4; PrnRight := 76; PrnTop := 2; PrnBottom := 2; PrnPageLen := 66; PrnSetup := '';
        DoCommand := rUp;
      End;
    cPAlign : Begin PrintAlign; DoCommand := rStay; End;
    cPGo :
      Begin
        Mode := mdWait;
        DrawAll;
        PrintGo;
        Mode := mdMenu;
        DoCommand := rStay;
      End;
    cPQuit :
      Begin
        PrnStop;
        DoCommand := rReady;
      End;
    { Graphe }
    cGTLine..cGTPie :
      Begin
        Gr.GType := Cmd - cGTLine;
        DoCommand := rUp;
      End;
    cGX..cGX + 6 : DoCommand := GraphRangeCmd(Cmd - cGX);
    cGRAll :
      Begin
        ResetGraph(Gr);
        DoCommand := rUp;
      End;
    cGRX..cGRX + 6 :
      Begin
        NoRng(Gr.R[Cmd - cGRX]);
        DoCommand := rStay;
      End;
    cGView :
      Begin
        ShowGraph;
        DoCommand := rStay;
      End;
    cGSave :
      Begin
        M := ChangeExt(NameOf(FileName), '.TXT');
        If M = '.TXT' Then M := 'GRAPHE.TXT';
        ListFiles('*.TXT');
        LoadFileItems;
        If AskFromList('Entrez le nom du fichier du graphique : ', M, NFList, FileItems, mdFiles) Then
        Begin
          If ExtOf(M) = '' Then M := M + '.TXT';
          If Not SaveGraphText(M) Then ErrorMsg('Erreur d''' + #130 + 'criture : ' + M);
        End;
        DoCommand := rStay;
      End;
    cGOLeg..cGOLeg + 5 :
      Begin
        S := Gr.Legend[Cmd - cGOLeg + 1];
        If AskText('Entrez la l' + #130 + 'gende (\A1 : contenu d''une cellule) : ', S) Then Gr.Legend[Cmd - cGOLeg + 1] := Copy(S, 1, 19);
        DoCommand := rUp;
      End;
    cGOFmt..cGOFmt + 6 :
      Begin
        DynClear;
        DynAdd('Lignes', 'Relie les points par des lignes');
        DynAdd('Symboles', 'Marque les points par des symboles');
        DynAdd('Les deux', 'Lignes et symboles');
        DynAdd('Aucun', 'Ni lignes ni symboles (intitul' + #130 + 's seuls)');
        K := DynMenu(2);
        If K >= 0 Then
        Begin
          If Cmd = cGOFmt Then
            For N := 1 To 6 Do Gr.LineFmt[N] := K
          Else Gr.LineFmt[Cmd - cGOFmt] := K;
        End;
        DoCommand := rUp;
      End;
    cGOTitle..cGOTitle + 3 :
      Begin
        S := Gr.Title[Cmd - cGOTitle];
        If AskText('Entrez le titre (\A1 : contenu d''une cellule) : ', S) Then Gr.Title[Cmd - cGOTitle] := Copy(S, 1, 39);
        DoCommand := rUp;
      End;
    cGOGridH : Begin Gr.Grid := 1; DoCommand := rUp; End;
    cGOGridV : Begin Gr.Grid := 2; DoCommand := rUp; End;
    cGOGridB : Begin Gr.Grid := 3; DoCommand := rUp; End;
    cGOGridN : Begin Gr.Grid := 0; DoCommand := rUp; End;
    cGOScaleY : Begin ScaleMenu(True); DoCommand := rStay; End;
    cGOScaleX : Begin ScaleMenu(False); DoCommand := rStay; End;
    cGOSkip :
      Begin
        N := Gr.Skip;
        If AskInt('Entrez le facteur de saut (1..8192) : ', N, 1, 8192) Then Gr.Skip := N;
        DoCommand := rUp;
      End;
    cGOColor : Begin Gr.Color := True; DoCommand := rStay; End;
    cGOBW : Begin Gr.Color := False; DoCommand := rStay; End;
    cGOLab..cGOLab + 5 :
      Begin
        K := Cmd - cGOLab + 1;
        X := Gr.L[K];
        If Not RngOk(X) Then SetRng(X, CurC, CurR, CurC, CurR);
        If AskRange('Entrez le champ des intitul' + #130 + 's : ', X) Then
        Begin
          Gr.L[K] := X;
          DynClear;
          DynAdd('Centre', 'Intitul' + #130 + 's centr' + #130 + 's sur les points');
          DynAdd('Droite', 'Intitul' + #130 + 's ' + #133 + ' droite des points');
          DynAdd('Dessous', 'Intitul' + #130 + 's sous les points');
          DynAdd('Gauche', 'Intitul' + #130 + 's ' + #133 + ' gauche des points');
          DynAdd('Dessus', 'Intitul' + #130 + 's au-dessus des points');
          N := DynMenu(4);
          If N >= 0 Then Gr.LabPos[K] := N;
        End;
        DoCommand := rUp;
      End;
    cGNUse, cGNCreate, cGNDelete :
      Begin
        For K := 0 To NGraphs - 1 Do FileItems[K] := GrName[K];
        S := '';
        If AskFromList('Entrez le nom du graphique : ', S, NGraphs, FileItems, mdNames) Then
        Begin
          S := UpStr(Trim(S));
          K := FindGraph(S);
          Case Cmd Of
            cGNUse :
              If K < 0 Then ErrorMsg('Graphique inconnu : ' + S)
              Else
              Begin
                Gr := GrSaved[K];
                ShowGraph;
              End;
            cGNCreate :
              If (S = '') Or (Length(S) > 15) Then ErrorMsg('Nom incorrect')
              Else
              Begin
                If K < 0 Then
                  If NGraphs < MaxGraphs Then
                  Begin
                    K := NGraphs;
                    Inc(NGraphs);
                  End;
                If K >= 0 Then
                Begin
                  GrName[K] := S; GrSaved[K] := Gr;
                  Modified := True;
                End
                Else ErrorMsg('Trop de graphiques nomm' + #130 + 's');
              End;
          Else
            If K >= 0 Then
            Begin
              DelGraph(K);
              Modified := True;
            End;
          End;
        End;
        DoCommand := rUp;
      End;
    cGNReset : Begin NGraphs := 0; Modified := True; DoCommand := rUp; End;
    cGNTable :
      Begin
        C := CurC; R := CurR;
        If AskCell('Entrez le coin de la table : ', C, R) Then
        Begin
          For K := 0 To NGraphs - 1 Do
          Begin
            SetLabel(C, R + K, '''' + GrName[K]);
            Case GrSaved[K].GType Of
              0 : S := 'Ligne';
              1 : S := 'Barres';
              2 : S := 'XY';
              3 : S := 'Empil' + #130;
            Else
              S := 'Secteur';
            End;
            SetLabel(C + 1, R + K, '''' + S);
            SetLabel(C + 2, R + K, '''' + GrSaved[K].Title[0]);
          End;
          Changed;
        End;
        DoCommand := rStay;
      End;
    cGQuit : DoCommand := rReady;
    { Outils }
    cDFill :
      If AskSR('Entrez le champ ' + #133 + ' remplir : ', srFill) Then
        If AskNumber('Valeur de d' + #130 + 'but : ', FillStart) Then
          If AskNumber('Pas : ', FillStep) Then
            If AskNumber('Valeur de fin : ', FillStop) Then DataFill(SR[srFill], FillStart, FillStep, FillStop);
    cDT1 :
      If AskSR('Entrez le champ de la table : ', srTable) Then
        If AskSR('Entrez la cellule d''entr' + #130 + 'e 1 : ', srTIn1) Then DataTable(1);
    cDT2 :
      If AskSR('Entrez le champ de la table : ', srTable) Then
        If AskSR('Entrez la cellule d''entr' + #130 + 'e 1 : ', srTIn1) Then
          If AskSR('Entrez la cellule d''entr' + #130 + 'e 2 : ', srTIn2) Then DataTable(2);
    cDTReset : Begin NoRng(SR[srTable]); NoRng(SR[srTIn1]); NoRng(SR[srTIn2]); End;
    cDSRange : Begin AskSR('Entrez le champ des donn' + #130 + 'es : ', srSort); DoCommand := rStay; End;
    cDSKey1, cDSKey2 :
      Begin
        If Cmd = cDSKey1 Then K := srKey1 Else K := srKey2;
        If AskSR('Entrez la colonne de la cl' + #130 + ' : ', K) Then
        Begin
          DynClear;
          DynAdd('Croissant', 'Ordre croissant (A..Z, 0..9)');
          DynAdd('D' + #130 + 'croissant', 'Ordre d' + #130 + 'croissant (Z..A, 9..0)');
          If Cmd = cDSKey1 Then N := Ord(Key1Desc) Else N := Ord(Key2Desc);
          N := DynMenu(N);
          If N >= 0 Then
            If Cmd = cDSKey1 Then Key1Desc := N = 1 Else Key2Desc := N = 1;
        End;
        DoCommand := rStay;
      End;
    cDSReset :
      Begin
        NoRng(SR[srSort]); NoRng(SR[srKey1]); NoRng(SR[srKey2]);
        DoCommand := rStay;
      End;
    cDSGo : DataSort;
    cDQIn : Begin AskSR('Entrez le champ d''entr' + #130 + 'e : ', srQIn); DoCommand := rStay; End;
    cDQCrit : Begin AskSR('Entrez le champ des crit' + #138 + 'res : ', srQCrit); DoCommand := rStay; End;
    cDQOut : Begin AskSR('Entrez le champ de sortie : ', srQOut); DoCommand := rStay; End;
    cDQFind : Begin QueryFind; DoCommand := rStay; End;
    cDQExt : Begin QueryExtract(False); DoCommand := rStay; End;
    cDQUniq : Begin QueryExtract(True); DoCommand := rStay; End;
    cDQDel : Begin QueryDelete; DoCommand := rStay; End;
    cDQReset :
      Begin
        NoRng(SR[srQIn]); NoRng(SR[srQCrit]); NoRng(SR[srQOut]);
        DoCommand := rStay;
      End;
    cDDist :
      If AskSR('Entrez le champ des valeurs : ', srDistV) Then
        If AskSR('Entrez le champ des intervalles : ', srDistB) Then DataDistribution;
    cDMInv :
      If AskSR('Entrez le champ ' + #133 + ' inverser : ', srMatA) Then
        If AskSR('Entrez le champ de sortie : ', srMatOut) Then MatrixInvert;
    cDMMul :
      If AskSR('Entrez le premier champ ' + #133 + ' multiplier : ', srMatA) Then
        If AskSR('Entrez le second champ : ', srMatB) Then
          If AskSR('Entrez le champ de sortie : ', srMatOut) Then MatrixMultiply;
    cDRX : Begin AskSR('Entrez le champ X : ', srRegX); DoCommand := rStay; End;
    cDRY : Begin AskSR('Entrez le champ Y : ', srRegY); DoCommand := rStay; End;
    cDROut : Begin AskSR('Entrez le champ de sortie : ', srRegOut); DoCommand := rStay; End;
    cDRIntC : Begin RegZero := False; DoCommand := rUp; End;
    cDRIntZ : Begin RegZero := True; DoCommand := rUp; End;
    cDRGo : DataRegression;
    cDRReset :
      Begin
        NoRng(SR[srRegX]); NoRng(SR[srRegY]); NoRng(SR[srRegOut]); RegZero := False;
        DoCommand := rStay;
      End;
    cDPFCreate :
      Begin
        S := '';
        If GetCell(CurC, CurR) <> Nil Then
          If GetCell(CurC, CurR)^.Kind = ckLabel Then S := Copy(CellTxt(GetCell(CurC, CurR)), 2, 255);
        InsertRows(CurR, 1);
        SetLabel(CurC, CurR, MakeFormatLine(S));
        Changed;
        DoCommand := rStay;
      End;
    cDPFEdit :
      Begin
        If (GetCell(CurC, CurR) <> Nil) And (Copy(CellTxt(GetCell(CurC, CurR)), 1, 1) = '|') Then
        Begin
          S := CellTxt(GetCell(CurC, CurR));
          If AskText('Ligne de format : ', S) Then
          Begin
            If (S = '') Or (S[1] <> '|') Then S := '|' + S;
            SetLabel(CurC, CurR, S);
            Changed;
          End;
        End
        Else ErrorMsg('Placez le pointeur sur une ligne de format (|...)');
        DoCommand := rStay;
      End;
    cDPIn : Begin AskSR('Entrez le champ d''entr' + #130 + 'e : ', srParseIn); DoCommand := rStay; End;
    cDPOut : Begin AskSR('Entrez le champ de sortie : ', srParseOut); DoCommand := rStay; End;
    cDPReset : Begin NoRng(SR[srParseIn]); NoRng(SR[srParseOut]); DoCommand := rStay; End;
    cDPGo : DataParse;
    cSystem : RunSystem;
    cQuitYes :
      Begin
        If Modified And Not (TestMode Or ConsoleOut) Then
        Begin
          If NoYes('Ne quitte pas : la feuille n''est pas sauv' + #130 + 'e',
                   'Quitte sans sauver les modifications') Then Quit := True;
        End
        Else Quit := True;
      End;
  End;
  D := 0; V.K := 0;
End;

{ ==================================================================== }
{ Partie 17 - Mode PRET, essais (/TEST), programme principal           }
{ ==================================================================== }

Procedure RepeatQuery;
Begin
  Case LastQuery Of
    1 : QueryFind;
    2 : QueryExtract(False);
    3 : QueryExtract(True);
    4 : QueryDelete;
  End;
End;

Procedure MainLoop;
Var K, K2, Mc, Mr : LongInt; Ch : Char; S : String;
Begin
  Repeat
    If (TestMode Or ConsoleOut) And QEmpty And Not MacRun Then Exit;
    Mode := mdReady;
    MenuDrawn := False;
    PanelLine2 := ''; PanelLine3 := ''; PanelCurX := -1;
    K := GetKey;
    If Quit Then Break;
    If K <> kNone Then StatusMsg := '';
    If MoveKey(K) Then Continue;
    Ch := AltLetter(K);
    If Ch <> #0 Then
    Begin
      If Not RunMacroName('\' + Ch) Then Beep;
      Continue;
    End;
    Case K Of
      Ord('/'), Ord('<') : RunMenu(MRoot);
      kF2 :
        Begin
          K2 := EditCell;
          If K2 <> kNone Then MoveKey(K2);
        End;
      kF5 : GotoCell;
      kF6 : OtherWindow;
      kF7 : RepeatQuery;
      kF8 : If LastTable > 0 Then DataTable(LastTable);
      kF9 : Recalc;
      kF10, kShF10 : ShowGraph;
      kAltF2 : StepMode := Not StepMode;
      kAltF3 :
        Begin
          S := '';
          LoadNameItems;
          If AskFromList('Entrez le nom de la macro : ', S, NNames, NameItems, mdNames) Then
            If Not RunMacroName(S) Then ErrorMsg('Macro introuvable : ' + S);
        End;
      kDel :
        If CanWrite(CurC, CurR) Then
        Begin
          EraseCell(CurC, CurR);
          Changed;
        End
        Else ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
      kMouse :
        If MouY <= 2 Then RunMenu(MRoot);
      kEsc, kEnter, kBreak, kMouseR : ;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        If GlobProt And Not CanWrite(CurC, CurR) Then
        Begin
          ErrorMsg('Cellule prot' + #130 + 'g' + #130 + 'e');
          Continue;
        End;
        If K In [Ord('0')..Ord('9'), Ord('+'), Ord('-'), Ord('.'), Ord('('), Ord('@'), Ord('#'), Ord('$')] Then
          K2 := EntryLoop(mdValue, Chr(K), True)
        Else K2 := EntryLoop(mdLabel, Chr(K), False);
        If K2 <> kNone Then MoveKey(K2);
      End;
    End;
  Until Quit;
  Mc := 0; Mr := 0;
End;

{ ---- essais ---- }

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('ok     ' + Name);
  End
  Else
  Begin
    Inc(TestBad);
    Log('ECHEC  ' + Name + '  ' + Info);
  End;
End;

Function CellStr(C, R : LongInt) : String;
Var P : PCell;
Begin
  P := GetCell(C, R);
  CellStr := '';
  If P = Nil Then Exit;
  Case P^.Kind Of
    ckLabel : CellStr := CellTxt(P);
    ckNumber : CellStr := NumShort(P^.Num);
    ckFormula :
      Case P^.RK Of
        vNum : CellStr := NumShort(P^.Num);
        vStr : CellStr := '"' + CellTxt(P);
        vNA : CellStr := 'NA';
      Else
        CellStr := 'ERR';
      End;
  End;
End;

Function Addr(S : String; Var C, R : LongInt) : Boolean;
Var P : LongInt; AC, AR : Boolean;
Begin
  P := 1;
  Addr := ParseAddr(S, P, C, R, AC, AR);
End;

{ range S dans la cellule A (comme une saisie au clavier) }
Procedure TPut(A, S : String);
Var C, R, E : LongInt;
Begin
  If Not Addr(A, C, R) Then Exit;
  If (S <> '') And (S[1] In ['0'..'9', '+', '-', '.', '(', '@', '#', '$']) Then E := StoreEntry(C, R, S, True)
  Else E := StoreEntry(C, R, S, False);
  If E <> 0 Then Log('  [saisie refusee] ' + A + ' : ' + S);
End;

Procedure TExpect(A, Want : String);
Var C, R : LongInt; G : String;
Begin
  Addr(A, C, R);
  G := CellStr(C, R);
  Check(A + ' = ' + Want, G = Want, '(obtenu : ' + G + ')');
End;

Procedure TFormula(Src, Want : String);
Var V : TVal; G : String;
Begin
  If EvalText(Src, 25, 99, V) Then
  Begin
    Case V.K Of
      vNum : G := NumShort(V.N);
      vStr : G := '"' + V.S;
      vNA : G := 'NA';
      vBlank : G := '0';
    Else
      G := 'ERR';
    End;
  End
  Else G := 'SYNTAXE';
  Check(Src + ' -> ' + Want, G = Want, '(obtenu : ' + G + ')');
End;

Procedure TRoundTrip(Src, Want : String);
Var Ok : Boolean; G : String; Code : Array[0..MaxCode + 15] Of Byte; N : LongInt;
Begin
  If CompileFormula(Src, 3, 3) <> 0 Then G := 'SYNTAXE'
  Else
  Begin
    N := CLen;
    Move(CBuf, Code, N);
    G := DecompileCode(Code, N, 3, 3, Ok);
    If Not Ok Then G := 'ILLISIBLE';
  End;
  Check('redaction ' + Src, G = Want, '(obtenu : ' + G + ')');
End;

Procedure TKeys(S : String);
Var K : LongInt;
Begin
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '~' Then QKey(kEnter)
    Else If (S[K] = '{') And (Pos('}', Copy(S, K, 255)) > 0) Then
    Begin
      QKey(KeyByName(Copy(S, K + 1, Pos('}', Copy(S, K, 255)) - 2)));
      K := K + Pos('}', Copy(S, K, 255)) - 1;
    End
    Else QKey(Ord(S[K]));
    Inc(K);
  End;
  EmptyReads := 0;
  MainLoop;
  While Not QEmpty Do Dummy := QPop;
End;

{ compare la feuille a un instantane (texte de chaque cellule) }
Var
  SnapA, SnapT : Array[0..199] Of String[80];
  SnapN : LongInt;

Procedure TakeSnap;
Var R, C : LongInt; P : PCell; S : String;
Begin
  SnapN := 0;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If (P = Nil) Or (SnapN >= 200) Then Continue;
        S := CellStr(C, R);
        If P^.Kind = ckFormula Then S := S + ' ' + FormulaText(P, C, R);
        SnapA[SnapN] := CellName(C, R) + '/' + IStr(P^.Fmt);
        SnapT[SnapN] := Copy(S, 1, 80);
        Inc(SnapN);
      End;
End;

Function SameAsSnap(Var Info : String) : Boolean;
Var R, C, K : LongInt; P : PCell; S : String;
Begin
  SameAsSnap := False;
  K := 0;
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If P = Nil Then Continue;
        S := CellStr(C, R);
        If P^.Kind = ckFormula Then S := S + ' ' + FormulaText(P, C, R);
        If (K >= SnapN) Or (SnapA[K] <> CellName(C, R) + '/' + IStr(P^.Fmt)) Or (SnapT[K] <> Copy(S, 1, 80)) Then
        Begin
          If K < SnapN Then Info := SnapA[K] + ' ' + SnapT[K] + ' <> ' + CellName(C, R) + '/' + IStr(P^.Fmt) + ' ' + S
          Else Info := 'cellule en trop ' + CellName(C, R);
          Exit;
        End;
        Inc(K);
      End;
  If K <> SnapN Then
  Begin
    Info := IStr(SnapN - K) + ' cellule(s) manquante(s)';
    Exit;
  End;
  SameAsSnap := True;
End;

Function SetRngR(C1, R1, C2, R2 : LongInt) : TRng;
Var X : TRng;
Begin
  SetRng(X, C1, R1, C2, R2);
  SetRngR := X;
End;

Procedure BuildSample;
Var X : TRng;
Begin
  ResetSheet;
  TPut('A1', 'Article');
  TPut('B1', '"Prix');
  TPut('C1', '^Qt'#130);
  TPut('D1', '"Total');
  TPut('A2', 'Pommes');   TPut('B2', '1.25'); TPut('C2', '10'); TPut('D2', '+B2*C2');
  TPut('A3', 'Poires');   TPut('B3', '2.5');  TPut('C3', '4');  TPut('D3', '+B3*C3');
  TPut('A4', 'Caf'#130);  TPut('B4', '7.99'); TPut('C4', '2');  TPut('D4', '+B4*C4');
  TPut('A5', '\-');
  TPut('A6', 'Total');    TPut('D6', '@SUM(D2..D4)');
  TPut('A7', 'Moyenne');  TPut('D7', '@AVG(D2..D4)');
  TPut('A8', 'Texte');    TPut('D8', '+"Total : "&@STRING(D6;2)');
  TPut('A9', 'Remise');   TPut('B9', '0.1'); TPut('D9', '+D6*(1-$B$9)');
  AddName('TOTAL', 3, 5, 3, 5);
  AddName('LIGNES', 3, 1, 3, 3);
  TPut('D10', '@SUM(LIGNES)');
  TPut('E2', '@IF(D2>10;"cher";"bon")');
  TPut('F2', '@PMT(10000;0.08/12;36)');
  TPut('G2', '@DATE(90;1;15)');
  TPut('H2', '@ROUND(@PI;4)');
  ColW[0] := 12;
  ColW[4] := 6;
  X := SetRngR(1, 1, 1, 4);
  FormatRange(X, (fmCur Shl 4) Or 2);
  X := SetRngR(6, 1, 6, 1);
  FormatRange(X, $70 Or fsD1);
  Recalc;
End;

Function TestFile(N : String) : String;
Begin
  TestFile := AddSlash(TestDir) + N;
End;

{ fichier .WK1 construit octet par octet d'apres la description du
  format (et non par le code d'ecriture du programme) }
Procedure BuildByteFile(N : String);
Begin
  OutReset;
  { BOF 0406h }
  WW($00); WW(2); WW($0406);
  { RANGE }
  WW($06); WW(8); WW(0); WW(0); WW(2); WW(3);
  { COLW1 : colonne A de 15 }
  WW($08); WW(3); WW(0); WB(15);
  { NAME "TAUX" = B1 }
  WW($0B); WW(24);
  WB(Ord('T')); WB(Ord('A')); WB(Ord('U')); WB(Ord('X')); WW(0); WW(0); WW(0); WW(0); WW(0); WW(0);
  WW(1); WW(0); WW(1); WW(0);
  { LABEL A1 'Taux }
  WW($0F); WW(5 + 6); WB($FF); WW(0); WW(0);
  WB(Ord('''')); WB(Ord('T')); WB(Ord('a')); WB(Ord('u')); WB(Ord('x')); WB(0);
  { NUMBER B1 0.05 (format pourcent 1) }
  WW($0E); WW(13); WB($B1); WW(1); WW(0); WDbl(0.05);
  { INTEGER A2 200 }
  WW($0D); WW(7); WB($FF); WW(0); WW(1); WW(200);
  { FORMULA B2 = A2*(1+TAUX) : 01 A2 relatif (col -1, ligne 0), 05 1,
    01 B1 absolu, 09, 04, 0B, 03 }
  WW($10); WW(15 + 17); WB($FF); WW(1); WW(1); WDbl(0); WW(17);
  WB($01); WW($BFFF); WW($8000);
  WB($05); WW(1);
  WB($01); WW(1); WW(0);
  WB($09); WB($04); WB($0B); WB($03);
  { FORMULA C2 = @SUM(A2..B2) : 02 plage relative, 50 1 }
  WW($10); WW(15 + 12); WB($72); WW(2); WW(1); WDbl(0); WW(12);
  WB($02); WW($BFFE); WW($8000); WW($BFFF); WW($8000);
  WB($50); WB(1); WB($03);
  { FORMULA A3 = "AB"&"C" ; STRING }
  WW($10); WW(15 + 10); WB($FF); WW(0); WW(2); WDbl(0); WW(10);
  WB($06); WB(Ord('A')); WB(Ord('B')); WB(0); WB($06); WB(Ord('C')); WB(0); WB($18); WB($03);
  WB(0); { octet en trop dans le code : ignore (taille 10 = 9 + 1) }
  { enregistrement inconnu (saute) }
  WW($7777); WW(3); WB(1); WB(2); WB(3);
  { LABEL accentue en LICS : "Ete" avec e aigu (E9h) }
  WW($0F); WW(5 + 5); WB($FF); WW(1); WW(3); WB(Ord('''')); WB(Ord('E')); WB(Ord('t')); WB($E9); WB(0);
  { EOF }
  WW($01); WW(0);
  OutSave(N);
End;

{ fichier .WK3 (1-2-3 version 3) construit octet par octet d'apres la
  description du format (et non par le code d'ecriture du programme) :
  libelle, nombre en virgule flottante etendue (10 octets), petits
  nombres codes sur 16 bits, format, largeur, nom de plage, formules
  3.x (reference relative, petit nombre, nom, chaine) et une formule
  sans equivalent (seule sa valeur est lue) }
Procedure BuildWK3File(N : String);
Var K : LongInt;
Begin
  OutReset;
  { BOF : 1000h, 0004h, etendue A1..B8, compteur, ids, groupe LMBCS 1 }
  WW($00); WW(26); WW($1000); WW($0004);
  WW(0); WB(0); WB(0); WW(7); WB(0); WB(1);
  WW(1); WB(0); WB(0); WB(1); WB(0);
  For K := 1 To 8 Do WB(0);
  { largeur : colonne A de 15 }
  WW($07); WW(4 + 2); WB(0); WB(0); WW(0); WB(0); WB(15);
  { nom DEUX = A2..A3 }
  WW($09); WW(26); WW(0);
  WB(Ord('D')); WB(Ord('E')); WB(Ord('U')); WB(Ord('X'));
  For K := 1 To 12 Do WB(0);
  WW(1); WB(0); WB(0); WW(2); WB(0); WB(0);
  { format de la ligne 1 : A par defaut (FFh), B pourcent 1 (B1h) }
  WW($13); WW(4 + 8); WB(0); WB(0); WW(0);
  WB($FF); WB(0); WB(0); WB(0);
  WB($B1); WB(0); WB(0); WB(0);
  { LABEL A1 'Trois }
  WW($16); WW(4 + 7); WW(0); WB(0); WB(0);
  WB(Ord('''')); WB(Ord('T')); WB(Ord('r')); WB(Ord('o')); WB(Ord('i')); WB(Ord('s')); WB(0);
  { petit nombre B1 0.05 (1 x 0.05 : index 2) }
  WW($18); WW(6); WW(0); WB(0); WB(1); WW((1 Shl 4) Or (2 Shl 1) Or 1);
  { NUMBER A2 3.5 : mantisse E000000000000000h, exposant 4000h }
  WW($17); WW(4 + 10); WW(1); WB(0); WB(0);
  For K := 1 To 7 Do WB(0);
  WB($E0); WW($4000);
  { petit nombre A3 42 (entier : 42 Shl 1) }
  WW($18); WW(6); WW(2); WB(0); WB(0); WW(84);
  { petit nombre A4 0.35 (7 x 0.05 : index 2) }
  WW($18); WW(6); WW(3); WB(0); WB(0); WW((7 Shl 4) Or (2 Shl 1) Or 1);
  { FORMULA A5 = +A2*2 (valeur 7) : 01 bits 7 ligne 1 feuille 0
    colonne 0, 05 petit nombre 4 (= 2), 11h (*), 03 }
  WW($19); WW(4 + 10 + 11); WW(4); WB(0); WB(0);
  For K := 1 To 7 Do WB(0);
  WB($E0); WW($4001);
  WB($01); WB($07); WW(1); WB(0); WB(0);
  WB($05); WW(4); WB($11); WB($03);
  { FORMULA A6 = @SUMPRODUCT(A2) (7Dh : sans equivalent ; valeur 3.5) }
  WW($19); WW(4 + 10 + 9); WW(5); WB(0); WB(0);
  For K := 1 To 7 Do WB(0);
  WB($E0); WW($4000);
  WB($01); WB($07); WW(1); WB(0); WB(0);
  WB($7D); WB(1); WB($03);
  { FORMULA A7 = "ab"&"c" et son resultat texte (001Ah) }
  WW($19); WW(4 + 10 + 9); WW(6); WB(0); WB(0);
  For K := 1 To 10 Do WB(0);
  WB($06); WB(Ord('a')); WB(Ord('b')); WB(0); WB($06); WB(Ord('c')); WB(0); WB($1E); WB($03);
  WW($1A); WW(4 + 4); WW(6); WB(0); WB(0); WB(Ord('a')); WB(Ord('b')); WB(Ord('c')); WB(0);
  { FORMULA A8 = @SUM(DEUX) : 07 "DEUX", 50h 1 (valeur 45.5) }
  WW($19); WW(4 + 10 + 9); WW(7); WB(0); WB(0);
  For K := 1 To 10 Do WB(0);
  WB($07); WB(Ord('D')); WB(Ord('E')); WB(Ord('U')); WB(Ord('X')); WB(0); WB($50); WB(1); WB($03);
  { feuille B (ignoree) }
  WW($17); WW(4 + 10); WW(0); WB(1); WB(0);
  For K := 1 To 7 Do WB(0);
  WB($80); WW($3FFF);
  WW($01); WW(0);
  OutSave(N);
End;

Procedure RunTests;
Var Dv : Array[0..7] Of Double;
    S, Info, N : String; K, C, R, Len, Pos0 : LongInt; X, Y : TRng; F : File; B : Array[0..63] Of Byte;
    V : TVal; Ok : Boolean;
Begin
  TestOk := 0; TestBad := 0;
  Log('');
  Log('=== ' + ProgName + ' ' + Version + ' : essais automatiques ===');
  ResetSheet;
  { formules et fonctions }
  TFormula('1+2*3', '7');
  TFormula('(1+2)*3', '9');
  TFormula('2^3^2', '64');
  TFormula('-2^2', '-4');
  TFormula('10/4', '2.5');
  TFormula('7/0', 'ERR');
  TFormula('@SQRT(-1)', 'ERR');
  TFormula('10^400', 'ERR');
  TFormula('@SQRT(16)+@ABS(-3)', '7');
  TFormula('@INT(-3.7)', '-3');
  TFormula('@MOD(17;5)', '2');
  TFormula('@ROUND(2.345;2)', '2.35');
  TFormula('@ROUND(1234.5;-2)', '1200');
  TFormula('@IF(1>2;10;20)', '20');
  TFormula('3>2#AND#1=1', '1');
  TFormula('#NOT#(1=1)', '0');
  TFormula('@PMT(10000;0.01;12)', '888.487886783417');
  TFormula('@PV(100;0.1;3)', '248.685199098422');
  TFormula('@FV(100;0.1;3)', '331');
  TFormula('@DATE(90;1;15)', '32888');
  TFormula('@YEAR(32888)', '90');
  TFormula('@MONTH(32888)', '1');
  TFormula('@DAY(@DATE(100;2;29))', '29');
  TFormula('@DATE(99;2;29)', 'ERR');
  TFormula('@DATEVALUE("15-Jan-90")', '32888');
  TFormula('@TIME(12;0;0)', '0.5');
  TFormula('@HOUR(0.75)', '18');
  TFormula('@UPPER("abc")&@LOWER("DEF")', '"ABCdef');
  TFormula('@PROPER("le petit chat")', '"Le Petit Chat');
  TFormula('@LEFT("Bonjour";3)&@RIGHT("Bonjour";2)', '"Bonur');
  TFormula('@MID("Bonjour";3;2)', '"jo');
  TFormula('@LENGTH("Bonjour")', '7');
  TFormula('@FIND("j";"Bonjour";0)', '3');
  TFormula('@REPLACE("Bonjour";0;3;"Ab")', '"Abjour');
  TFormula('@TRIM("  a   b  ")', '"a b');
  TFormula('@REPEAT("ab";3)', '"ababab');
  TFormula('@STRING(3.14159;2)', '"3.14');
  TFormula('@VALUE("12.5")*2', '25');
  TFormula('@CHAR(65)&@CODE("A")', 'ERR');
  TFormula('@CODE("A")', '65');
  TFormula('@EXACT("a";"A")', '0');
  TFormula('@CHOOSE(2;10;20;30)', '30');
  TFormula('@ISERR(1/0)', '1');
  TFormula('@ISNA(@NA)', '1');
  TFormula('@NA+1', 'NA');
  TFormula('@ISNUMBER(5)+@ISSTRING("x")', '2');
  TFormula('@SLN(1000;100;9)', '100');
  TFormula('@SYD(1000;100;9;1)', '180');
  TFormula('@DDB(1000;100;5;1)', '400');
  TFormula('@ROUND(@CTERM(0.1;200;100);10)', '7.2725408973');
  TFormula('@TERM(100;0.1;331)', '3');
  TFormula('@RATE(200;100;7.27254089734172)', '0.1');
  TFormula('@ATAN2(1;1)*4', '3.14159265358979');
  TFormula('@COS(0)+@SIN(0)+@EXP(0)+@LN(1)+@LOG(100)', '4');
  { feuille d'exemple : recalcul, noms, references }
  BuildSample;
  TExpect('D2', '12.5');
  TExpect('D6', '38.48');
  TExpect('D7', '12.8266666666667');
  TExpect('D8', '"Total : 38.48');
  TExpect('D9', '34.632');
  TExpect('D10', '38.48');
  TExpect('E2', '"cher');
  TExpect('G2', '32888');
  TExpect('H2', '3.1416');
  TFormula('@SUM(D2..D4)', '38.48');
  TFormula('@COUNT(A1..D4)', '16');
  TFormula('@MAX(D2..D4)-@MIN(D2..D4)', '5.98');
  TFormula('@VLOOKUP("Poires";A2..D4;3)', '10');
  TFormula('@HLOOKUP("Total";A1..D4;2)', '10');
  TFormula('@INDEX(A1..D4;1;2)', '2.5');
  TFormula('@COLS(A1..D4)*@ROWS(A1..D4)', '16');
  TFormula('@CELL("address";D6)', '"$D$6');
  TFormula('@CELL("width";A1)', '12');
  TFormula('@@("D6")', '38.48');
  TFormula('@DSUM(A1..D4;3;A12..A13)', '38.48');
  TFormula('@STD(C2..C4)', '3.39934634239519');
  TFormula('@NPV(0.1;C2..C4)', '13.8993238166792');
  TRoundTrip('+A1+B2*C3', '+A1+B2*C3');
  TRoundTrip('(A1+B2)*C3', '(A1+B2)*C3');
  TRoundTrip('$A$1-A$2/$A3', '+$A$1-A$2/$A3');
  TRoundTrip('@SUM(D2..D4)', '@SUM(LIGNES)');
  TRoundTrip('@SUM($D$2..$D$4)', '@SUM($LIGNES)');
  TRoundTrip('@SUM($D2..$D4)', '@SUM($D2..$D4)');
  TRoundTrip('@IF(A1>=2#AND#B1<>3;"oui";"non")', '@IF(A1>=2#AND#B1<>3,"oui","non")');
  TRoundTrip('-(2^3)', '-(2^3)');
  TRoundTrip('2-(3-4)', '2-(3-4)');
  TRoundTrip('@TODAY', '@INT(@NOW)');
  { recalcul : ordre naturel, CIRC }
  TPut('J1', '+J2*2');
  TPut('J2', '+J3+1');
  TPut('J3', '5');
  TExpect('J1', '12');
  TPut('J3', '10');
  TExpect('J1', '22');
  TPut('K1', '+K2+1');
  TPut('K2', '+K1+1');
  Check('reference circulaire (CIRC)', CircFound, '');
  EraseCell(10, 0); EraseCell(10, 1);
  Recalc;
  Check('plus de CIRC apres effacement', Not CircFound, '');
  { recopie relative et absolue }
  SetRng(X, 3, 1, 3, 1); SetRng(Y, 3, 10, 3, 12);
  TPut('B11', '3'); TPut('C11', '4'); TPut('B12', '5'); TPut('C12', '6'); TPut('B13', '1'); TPut('C13', '1');
  CopyRange(X, Y);
  K := 0;
  Addr('D12', C, R);
  Check('recopie relative D2 -> D12', FormulaText(GetCell(C, R), C, R) = '+B12*C12', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  TExpect('D12', '30');
  SetRng(X, 3, 8, 3, 8); SetRng(Y, 4, 8, 4, 8);
  CopyRange(X, Y);
  Addr('E9', C, R);
  Check('recopie absolue D9 -> E9', FormulaText(GetCell(C, R), C, R) = '+E6*(1-$B$9)', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  { insertion et suppression de lignes et colonnes }
  InsertRows(2, 2);
  Addr('D8', C, R);
  Check('insertion de lignes : @SUM corrige', FormulaText(GetCell(C, R), C, R) = '@SUM(LIGNES)', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  TExpect('D8', '38.48');
  DeleteRows(2, 2);
  Addr('D6', C, R);
  Check('suppression de lignes : @SUM corrige', FormulaText(GetCell(C, R), C, R) = '@SUM(LIGNES)', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  InsertCols(1, 1);
  Addr('E2', C, R);
  Check('insertion de colonne', FormulaText(GetCell(C, R), C, R) = '+C2*D2', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  DeleteCols(1, 1);
  Addr('D2', C, R);
  Check('suppression de colonne', FormulaText(GetCell(C, R), C, R) = '+B2*C2', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  DeleteRows(2, 1);
  Addr('D3', C, R);
  Check('ligne supprimee : reference ERR', CellStr(3, 1) <> '', '');
  { deplacement }
  BuildSample;
  SetRng(X, 1, 1, 2, 3);
  MoveRange(X, 10, 20);
  Addr('D2', C, R);
  Check('deplacement : formule suivie', FormulaText(GetCell(C, R), C, R) = '+K21*L21', '(obtenu ' + FormulaText(GetCell(C, R), C, R) + ')');
  TExpect('D6', '38.48');
  { tri }
  BuildSample;
  SetRng(SR[srSort], 0, 1, 3, 3);
  SetRng(SR[srKey1], 3, 1, 3, 1);
  Key1Desc := True;
  DataSort;
  TExpect('A2', '''Caf'#130);
  TExpect('A3', '''Pommes');
  TExpect('A4', '''Poires');
  Key1Desc := False;
  SetRng(SR[srKey1], 0, 1, 0, 1);
  DataSort;
  TExpect('A2', '''Caf'#130);
  TExpect('A4', '''Pommes');
  { base de donnees }
  BuildSample;
  TPut('A12', 'Total');
  TPut('A13', '+D2>10');
  SetRng(SR[srQIn], 0, 0, 3, 3);
  SetRng(SR[srQCrit], 0, 11, 0, 12);
  TPut('F12', 'Article');
  SetRng(SR[srQOut], 5, 11, 5, 11);
  SetLabel(0, 11, '''Prix');
  SetLabel(0, 12, '''*');
  TPut('A13', '+B2>2');
  QueryExtract(False);
  TExpect('F13', '''Poires');
  TExpect('F14', '''Caf'#130);
  { Ecrit-serie, frequence, regression, matrice }
  ResetSheet;
  SetRng(X, 0, 0, 0, 4);
  DataFill(X, 1, 2, 100);
  TExpect('A5', '9');
  SetLabel(1, 0, '''x');
  TPut('B1', '1'); TPut('B2', '2'); TPut('B3', '3'); TPut('B4', '4'); TPut('B5', '5');
  TPut('C1', '3'); TPut('C2', '5'); TPut('C3', '7'); TPut('C4', '9'); TPut('C5', '11');
  SetRng(SR[srRegX], 1, 0, 1, 4); SetRng(SR[srRegY], 2, 0, 2, 4); SetRng(SR[srRegOut], 4, 0, 4, 0);
  DataRegression;
  TExpect('H2', '1');
  TExpect('G8', '2');
  TPut('A10', '4'); TPut('B10', '7'); TPut('A11', '2'); TPut('B11', '6');
  SetRng(SR[srMatA], 0, 9, 1, 10); SetRng(SR[srMatOut], 3, 9, 3, 9);
  MatrixInvert;
  TExpect('D10', '0.6');
  TExpect('E10', '-0.7');
  { demande 335 : produit de matrices et frequence (tableaux de travail
    sur le tas) }
  TPut('D13', '1'); TPut('E13', '0'); TPut('D14', '2'); TPut('E14', '1');
  SetRng(SR[srMatA], 0, 9, 1, 10); SetRng(SR[srMatB], 3, 12, 4, 13); SetRng(SR[srMatOut], 6, 12, 6, 12);
  MatrixMultiply;
  TExpect('G13', '18');
  TExpect('H13', '7');
  TExpect('G14', '14');
  TExpect('H14', '6');
  TPut('F1', '2'); TPut('F2', '4');
  SetRng(SR[srDistV], 1, 0, 1, 4); SetRng(SR[srDistB], 5, 0, 5, 1);
  DataDistribution;
  TExpect('G1', '2');
  TExpect('G2', '2');
  TExpect('G3', '1');
  { clavier : menus et saisie comme un utilisateur }
  ResetSheet;
  TKeys('123~{RIGHT}+A1*2~{RIGHT}''Libell'#130'~');
  TExpect('A1', '123');
  TExpect('B1', '246');
  TExpect('C1', '''Libell'#130);
  TKeys('{HOME}/CFF2~{RIGHT}~');
  DrawAll;
  Addr('A1', C, R);
  Check('Champ Format Fixe 2 par le menu', GetCell(0, 0)^.Fmt And $7F = $02, '(format ' + IStr(GetCell(0, 0)^.Fmt) + ')');
  Check('affichage du format Fixe 2', Pos('123.00', ScrText(4)) > 0, ScrText(4));
  TKeys('{HOME}/R{RIGHT}~{DOWN}~');
  TExpect('B2', '246');
  TKeys('{HOME}/R~{DOWN}.{DOWN}{DOWN}~');
  TExpect('A4', '123');
  TKeys('{HOME}{DOWN}{DOWN}{DOWN}{DOWN}@SUM({UP}{UP}{UP}{UP}.{DOWN}{DOWN}{DOWN})~');
  TExpect('A5', '492');
  Addr('A5', C, R);
  Check('mode POINT dans une formule', FormulaText(GetCell(C, R), C, R) = '@SUM(A1..A4)', FormulaText(GetCell(C, R), C, R));
  TKeys('/FIL~');
  TExpect('A6', '492');
  TKeys('/FCL5~');
  Check('Feuille Colonne Largeur', ColWidth(CurC) = 5, IStr(ColWidth(CurC)));
  TKeys('/FGRM');
  Check('recalcul manuel', Not RecalcAuto, '');
  TKeys('{HOME}5~');
  Check('indicateur CALC', NeedCalc, '');
  TKeys('{CALC}');
  TExpect('A6', '374');
  TKeys('/FGRA');
  { macro }
  SetLabel(7, 0, '''{GOTO}H10~Macro~{DOWN}{LET H12;6*7}');
  SetLabel(7, 1, '''@SUM(H12..H12)*2~');
  SetLabel(7, 2, '''{IF H11>80}{BRANCH H5}');
  SetLabel(7, 3, '''{QUIT}');
  SetLabel(7, 4, '''{DOWN 2}''branche~');
  AddName('\M', 7, 0, 7, 0);
  QKey($3200);   { Alt+M }
  TKeys('');
  TExpect('H10', '''Macro');
  TExpect('H12', '42');
  TExpect('H11', '84');
  TExpect('H13', '''branche');
  { fichiers }
  S := TestFile('T123A.WK1');
  BuildSample;
  TakeSnap;
  Ok := SaveSheet(S);
  Check('sauvegarde .WK1', Ok, S);
  If Ok Then
  Begin
    ResetSheet;
    Info := LoadSheet(S);
    Check('relecture .WK1', Info = '', Info);
    Check('.WK1 relu cellule par cellule', SameAsSnap(Info), Info);
    Check('.WK1 : largeur de A', ColWidth(0) = 12, IStr(ColWidth(0)));
    Check('.WK1 : noms de champs', (FindName('TOTAL') >= 0) And (FindName('LIGNES') >= 0), '');
    S := TestFile('T123B.WKS');
    Ok := SaveSheet(S);
    Check('sauvegarde .WKS', Ok, S);
    ResetSheet;
    Info := LoadSheet(S);
    Check('relecture .WKS', Info = '', Info);
    TExpect('D6', '38.48');
    TExpect('D8', '''Total : 38.48');
    S := TestFile('T123C.CSV');
    Check('sauvegarde .CSV', SaveSheet(S), S);
    ResetSheet;
    Info := LoadSheet(S);
    Check('relecture .CSV', Info = '', Info);
    TExpect('B2', '1.25');
  End;
  S := TestFile('T123D.WK1');
  BuildByteFile(S);
  ResetSheet;
  Info := LoadSheet(S);
  Check('fichier .WK1 construit octet par octet', Info = '', Info);
  TExpect('A1', '''Taux');
  TExpect('B2', '210');
  TExpect('C2', '410');
  TExpect('A3', '"ABC');
  TExpect('B4', '''Et'#130);
  Addr('B2', C, R);
  Check('formule lue : +A2*(1+$TAUX)', FormulaText(GetCell(C, R), C, R) = '+A2*(1+$TAUX)', FormulaText(GetCell(C, R), C, R));
  Check('format lu (Pourcent 1)', CellPanelText(1, 0) = 'B1: (P1) 0.05', CellPanelText(1, 0));
  Check('largeur lue (A = 15)', ColWidth(0) = 15, '');
  S := TestFile('T123G.WK3');
  BuildWK3File(S);
  ResetSheet;
  Info := LoadSheet(S);
  Check('fichier .WK3 construit octet par octet', Info = '', Info);
  TExpect('A1', '''Trois');
  TExpect('A2', '3.5');
  TExpect('A3', '42');
  TExpect('A4', '0.35');
  TExpect('A5', '7');
  TExpect('A6', '3.5');
  TExpect('A7', '"abc');
  TExpect('A8', '45.5');
  Addr('A5', C, R);
  Check('.WK3 : formule 3.x lue (+A2*2)', FormulaText(GetCell(C, R), C, R) = '+A2*2', FormulaText(GetCell(C, R), C, R));
  Addr('A8', C, R);
  Check('.WK3 : nom dans une formule 3.x', FormulaText(GetCell(C, R), C, R) = '@SUM(DEUX)', FormulaText(GetCell(C, R), C, R));
  Addr('A7', C, R);
  Check('.WK3 : formule texte', FormulaText(GetCell(C, R), C, R) = '+"ab"&"c"', FormulaText(GetCell(C, R), C, R));
  Check('.WK3 : format lu (Pourcent 1)', CellPanelText(1, 0) = 'B1: (P1) 0.05', CellPanelText(1, 0));
  Check('.WK3 : largeur lue (A = 15)', ColWidth(0) = 15, IStr(ColWidth(0)));
  Check('.WK3 : formule sans equivalent lue comme valeur (avertissement)', LoadMsg <> '', '');
  Check('.WK3 : autre feuille ignoree', CountCells = 9, IStr(CountCells));
  { .WK3 et .WK4 ecrits puis relus : valeurs, libelles, formules,
    formats, largeurs, noms }
  For K := 0 To 1 Do
  Begin
    If K = 0 Then N := '.WK3' Else N := '.WK4';
    S := TestFile('T123H' + N);
    BuildSample;
    TakeSnap;
    Ok := SaveSheet(S);
    Check('sauvegarde ' + N, Ok And (SaveMsg = ''), S + ' ' + SaveMsg);
    If Ok And ReadFileBytes(S) Then
      Check(N + ' : en-t' + #136 + 'te (BOF 0000h de 26 octets, ' + IStr(1000 + 2 * K) + 'h, 0004h) et EOF',
        (RdInW(0) = 0) And (RdInW(2) = 26) And (RdInW(4) = $1000 + 2 * K) And (RdInW(6) = 4) And
        (RdInW(InLen - 4) = 1) And (RdInW(InLen - 2) = 0), '');
    ResetSheet;
    Info := LoadSheet(S);
    Check('relecture ' + N, Info = '', Info);
    Check(N + ' relu cellule par cellule (valeurs, formules, formats)', SameAsSnap(Info), Info);
    Check(N + ' : largeurs (A = 12, E = 6)', (ColWidth(0) = 12) And (ColWidth(4) = 6), IStr(ColWidth(0)) + ' ' + IStr(ColWidth(4)));
    Check(N + ' : noms de champs', (FindName('TOTAL') >= 0) And (FindName('LIGNES') >= 0), '');
    Check(N + ' : le nom du fichier garde son extension', ExtOf(FileName) = N, FileName);
  End;
  { nombres en virgule flottante etendue (10 octets) : aller-retour exact
    (compares a des variables Double, pas a des constantes) }
  ResetSheet;
  Dv[0] := 1; Dv[0] := Dv[0] / 3;
  Dv[1] := -1.0E300; Dv[2] := 1.0E-300; Dv[3] := 123456.789;
  Dv[4] := -20000; Dv[5] := 16383; Dv[6] := -16384; Dv[7] := 1.5E308;
  For K := 0 To 7 Do SetNumber(0, K, Dv[K]);
  S := TestFile('T123K.WK3');
  Ok := SaveSheet(S);
  ResetSheet;
  Info := LoadSheet(S);
  Ok := Ok And (Info = '');
  For K := 0 To 7 Do
    If Ok Then
      Ok := (GetCell(0, K) <> Nil) And (GetCell(0, K)^.Num = Dv[K]);
  Check('.WK3 : reels de 10 octets et petits nombres relus exactement', Ok, Info);
  { Extrait en .WK3 : une formule dont une adresse sort de la feuille
    est ecrite comme valeur, avec un avertissement }
  BuildSample;
  S := TestFile('T123J.WK3');
  X := SetRngR(3, 1, 3, 9);
  Ok := SaveSheetAs(S, X, True, False);
  Check('Extrait .WK3 : avertissement (formules ' + #130 + 'crites comme valeur)', Ok And (SaveMsg <> ''), SaveMsg);
  ResetSheet;
  Info := LoadSheet(S);
  TExpect('A1', '12.5');
  Addr('A1', C, R);
  Check('Extrait .WK3 : +B2*C2 hors de l''extrait devient une valeur', GetCell(C, R)^.Kind = ckNumber, '');
  Addr('A5', C, R);
  Check('Extrait .WK3 : @SUM(D2..D4) devient @SUM(A1..A3)', FormulaText(GetCell(C, R), C, R) = '@SUM(A1..A3)', FormulaText(GetCell(C, R), C, R));
  { fichiers abimes : tronques ou alteres, sans planter }
  If ReadFileBytes(TestFile('T123A.WK1')) Then
  Begin
    Len := InLen;
    K := 0;
    While K < 40 Do
    Begin
      Pos0 := (Len * K) Div 40;
      Assign(F, TestFile('T123E.WK1'));
      Rewrite(F, 1);
      BlockWrite(F, InB^[0], Pos0);
      Close(F);
      Dummy := IOResult;
      ResetSheet;
      Info := LoadSheet(TestFile('T123E.WK1'));
      Inc(K);
    End;
    Check('40 fichiers tronques lus sans planter', True, '');
    RandSeed2 := 12345;
    If ReadFileBytes(TestFile('T123A.WK1')) Then
      For K := 1 To 40 Do
      Begin
        Len := InLen;
        For C := 1 To 8 Do
        Begin
          RandSeed2 := RandSeed2 * 1103515245 + 12345;
          R := ((RandSeed2 Shr 8) And $FFFFFF) Mod Len;
          RandSeed2 := RandSeed2 * 1103515245 + 12345;
          If R > 4 Then InB^[R] := (RandSeed2 Shr 16) And 255;
        End;
        Assign(F, TestFile('T123E.WK1'));
        Rewrite(F, 1);
        BlockWrite(F, InB^[0], Len);
        Close(F);
        Dummy := IOResult;
        ResetSheet;
        Info := LoadSheet(TestFile('T123E.WK1'));
        If ReadFileBytes(TestFile('T123A.WK1')) Then ;
      End;
    Check('40 fichiers alteres lus sans planter', True, '');
    FillChar(B, SizeOf(B), $FF);
    Assign(F, TestFile('T123E.WK1'));
    Rewrite(F, 1);
    BlockWrite(F, B, 64);
    Close(F);
    Dummy := IOResult;
    Info := LoadSheet(TestFile('T123E.WK1'));
    Check('fichier qui n''est pas du Lotus refuse', Info <> '', Info);
    DelFile(TestFile('T123E.WK1'));
  End;
  { .WK3 abimes : tronques ou alteres (codes des formules 3.x compris) }
  If ReadFileBytes(TestFile('T123H.WK3')) Then
  Begin
    Len := InLen;
    For K := 0 To 39 Do
    Begin
      Pos0 := (Len * K) Div 40;
      Assign(F, TestFile('T123E.WK3'));
      Rewrite(F, 1);
      BlockWrite(F, InB^[0], Pos0);
      Close(F);
      Dummy := IOResult;
      ResetSheet;
      Info := LoadSheet(TestFile('T123E.WK3'));
    End;
    Check('40 fichiers .WK3 tronques lus sans planter', True, '');
    RandSeed2 := 54321;
    If ReadFileBytes(TestFile('T123H.WK3')) Then
      For K := 1 To 100 Do
      Begin
        Len := InLen;
        For C := 1 To 6 Do
        Begin
          RandSeed2 := RandSeed2 * 1103515245 + 12345;
          R := ((RandSeed2 Shr 8) And $FFFFFF) Mod Len;
          RandSeed2 := RandSeed2 * 1103515245 + 12345;
          If R > 8 Then InB^[R] := (RandSeed2 Shr 16) And 255;
        End;
        Assign(F, TestFile('T123E.WK3'));
        Rewrite(F, 1);
        BlockWrite(F, InB^[0], Len);
        Close(F);
        Dummy := IOResult;
        ResetSheet;
        Info := LoadSheet(TestFile('T123E.WK3'));
        If ReadFileBytes(TestFile('T123H.WK3')) Then ;
      End;
    Check('100 fichiers .WK3 alteres lus sans planter', True, '');
    DelFile(TestFile('T123E.WK3'));
  End;
  { impression dans un fichier }
  BuildSample;
  PrnToFile := True; PrnFile := TestFile('T123F.PRN');
  SetRng(SR[srPrint], 0, 0, 7, 9);
  PrnHeader := 'Essai||Page #';
  If PrnStart Then
  Begin
    PrintGo;
    PrintPage;
    PrnStop;
    Check('impression dans un fichier', PrnLines >= 66, IStr(PrnLines) + ' lignes');
  End
  Else Check('impression dans un fichier', False, 'ouverture');
  { graphique }
  BuildSample;
  Gr.GType := 1;
  SetRng(Gr.R[0], 0, 1, 0, 3);
  SetRng(Gr.R[1], 3, 1, 3, 3);
  Gr.Title[0] := 'Ventes';
  DrawGraphScreen;
  Check('graphique : titre', Pos('Ventes', ScrText(0)) > 0, ScrText(0));
  Check('graphique : intitules X', Pos('Pommes', ScrText(ScrH - 4)) > 0, ScrText(ScrH - 4));
  Invalidate;
  Log('=== ' + IStr(TestOk) + ' essai(s) reussi(s), ' + IStr(TestBad) + ' echec(s) ===');
  N := '';
  If N <> '' Then Exit;
  V.K := 0;
  ResetSheet;
End;

{ ---- mesures (/BENCH, demande 335) ---- }
{ Le code du banc est compile sans l'optimiseur d'OS2PC : il coute le
  meme temps avant et apres les optimisations, et seules changent les
  routines du tableur qu'il appelle. Chaque etape ecrit sur COM1 son
  temps (GetTickCount) et une empreinte de son resultat (FNV-1a des
  valeurs, du texte des formules ou de l'ecran) : les empreintes doivent
  rester les memes d'une version du programme a l'autre. }
{$IFDEF OS2PC}
{$OPTIMIZATION OFF}
{$ENDIF}

Const
  BnRows = 1000;              { lignes de la grosse feuille }
  BnCols = 8;                 { colonnes A a H }

Var
  BnHash : LongInt;
  BnT0, BnT, BnTot : LongInt;

Procedure BnMix(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do BnHash := (BnHash Xor Ord(S[K])) * 16777619;
  BnHash := (BnHash Xor 10) * 16777619;
End;

Function BnHex(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  BnHex := S;
End;

{ empreinte des valeurs de toutes les cellules }
Function BnValues : LongInt;
Var R, C : LongInt;
Begin
  BnHash := LongInt($811C9DC5);
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
        If Rows[R]^[C] <> Nil Then BnMix(CellName(C, R) + '=' + CellStr(C, R));
  BnValues := BnHash;
End;

Procedure BnStart;
Begin
  BnT0 := KTicks;
End;

{ fin de la mesure (l'empreinte est calculee ensuite, hors du temps) }
Procedure BnStop;
Begin
  BnT := KTicks - BnT0;
  BnTot := BnTot + BnT;
End;

Procedure BnLog(Name : String; H : LongInt);
Begin
  Log('BENCH ' + PadR(Name, 30) + PadL(IStr(BnT), 7) + ' ms  empreinte ' + BnHex(H));
End;

{ grosse feuille : nombres, sommes cumulees, @IF, fonctions, chaines,
  recherches, statistiques d'une ligne }
Procedure BnFill;
Var R : LongInt; S : String;
Begin
  ResetSheet;
  RecalcAuto := False;
  For R := 1 To BnRows Do
  Begin
    S := IStr(R);
    TPut('A' + S, IStr((R * 37) Mod 101 + 1));
    If R = 1 Then TPut('B1', '+A1*1.5')
    Else TPut('B' + S, '+A' + S + '*1.5+B' + IStr(R - 1) + '/2');
    If R <= 10 Then TPut('C' + S, '@SUM($A$1..A' + S + ')')
    Else TPut('C' + S, '@SUM(A' + IStr(R - 9) + '..A' + S + ')');
    TPut('D' + S, '@IF(B' + S + '>C' + S + '/' + S + ';B' + S + '-C' + S + '/' + S + ';@ROUND(C' + S + '/3;2))');
    TPut('E' + S, '@SQRT(@ABS(D' + S + '))+@MOD(A' + S + ';7)*@INT(B' + S + '/10)');
    TPut('F' + S, '+"L"&@STRING(A' + S + ';0)&@IF(@MOD(A' + S + ';2)=0;"p";"i")');
    TPut('G' + S, '@VLOOKUP(@MOD(A' + S + ';50)+1;$A$1..$C$60;2)');
    TPut('H' + S, '@AVG(A' + S + '..E' + S + ')+@MAX(A' + S + '..E' + S + ')-@MIN(A' + S + '..E' + S + ')+@COUNT($A$1..$B$20)');
  End;
End;

{ empreinte du texte des formules (redaction depuis le code compile) }
Function BnFormulas : LongInt;
Var R, C : LongInt; P : PCell;
Begin
  BnHash := LongInt($811C9DC5);
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If (P <> Nil) And (P^.Kind = ckFormula) Then BnMix(FormulaText(P, C, R));
      End;
  BnFormulas := BnHash;
End;

{ empreinte de l'ecran (panneau sans la ligne d'etat, qui montre l'heure) }
Function BnScreen : LongInt;
Var Y : LongInt;
Begin
  For Y := 0 To ScrH - 2 Do BnMix(ScrText(Y));
  BnScreen := BnHash;
End;

Procedure BnErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  Erase(F);
  If IOResult <> 0 Then ;
End;

Procedure BnFile(Dir, Ext : String; Want : LongInt);
Var H : LongInt; M : String;
Begin
  BnStart;
  If Not SaveSheet(Dir + 'BENCH' + Ext) Then Log('BENCH ecriture impossible : ' + Dir + 'BENCH' + Ext);
  M := LoadSheet(Dir + 'BENCH' + Ext);
  BnStop;
  If M <> '' Then Log('BENCH lecture impossible : ' + M);
  H := BnValues;
  BnLog('ecriture et lecture ' + Ext, H);
  If H <> Want Then Log('BENCH ' + Ext + ' : valeurs relues differentes de la feuille');
  BnErase(Dir + 'BENCH' + Ext);
End;

Procedure RunBench(Dir, ExDir : String);
Var K, I, H, HV : LongInt; Ex : Array[0..3] Of String[12]; M : String;
Begin
  If Dir <> '' Then Dir := AddSlash(Dir);
  If ExDir = '' Then ExDir := AddSlash(ExeDir) + '123';
  ExDir := AddSlash(ExDir);
  BnTot := 0;
  Log('');
  Log('=== ' + ProgName + ' ' + Version + ' : mesures (/BENCH) ===');
  { saisie : analyse et compilation de 4800 formules }
  BnStart;
  BnFill;
  BnStop;
  BnLog('saisie (' + IStr(BnRows * BnCols) + ' cellules)', BnValues);
  { recalcul en ordre naturel }
  BnStart;
  For K := 1 To 10 Do Recalc;
  BnStop;
  HV := BnValues;
  BnLog('recalcul naturel x10', HV);
  { recalcul par colonne, puis par ligne }
  BnStart;
  For K := 1 To 2 Do
  Begin
    RecalcOrder := 1; Recalc;
    RecalcOrder := 2; Recalc;
  End;
  RecalcOrder := 0;
  BnStop;
  BnLog('recalcul colonne et ligne x2', BnValues);
  Recalc;
  { redaction des formules }
  BnStart;
  H := BnFormulas;
  BnStop;
  BnLog('redaction des formules', H);
  { affichage : 150 ecrans en descendant dans la feuille }
  BnStart;
  For K := 0 To 149 Do
  Begin
    CurR := (K * 6) Mod BnRows;
    CurC := K Mod BnCols;
    DrawAll;
  End;
  BnStop;
  BnHash := LongInt($811C9DC5);
  BnLog('affichage (150 ecrans)', BnScreen);
  CurR := 0; CurC := 0;
  { fichiers }
  BnFile(Dir, '.WK1', HV);
  BnFile(Dir, '.WK3', HV);
  BnFile(Dir, '.WK4', HV);
  { feuilles d'exemple : chargees, recalculees }
  Ex[0] := 'BUDGET.WK1'; Ex[1] := 'PRET.WK1'; Ex[2] := 'CLIENTS.WK1'; Ex[3] := 'VENTES.WK1';
  For K := 0 To 3 Do
  Begin
    M := ExDir + Ex[K];
    If Not FileExists(M) Then Continue;
    BnStart;
    M := LoadSheet(M);
    BnStop;
    If M <> '' Then Log('BENCH ' + Ex[K] + ' : ' + M);
    H := BnValues;
    BnT0 := KTicks - BnT;
    For I := 1 To 20 Do
    Begin
      MarkAll;
      Recalc;
    End;
    BnTot := BnTot - BnT;
    BnStop;
    HV := BnValues;
    BnLog(Ex[K] + ' lect.+recalc. x20', HV);
    If H <> HV Then Log('BENCH ' + Ex[K] + ' : valeurs recalculees differentes de celles du fichier');
    If H <> HV Then Log('BENCH ' + Ex[K] + ' : valeurs recalculees differentes de celles du fichier');
  End;
  ResetSheet;
  Log('BENCH total' + PadL(IStr(BnTot), 33) + ' ms');
End;

{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{ ---- feuilles d'exemple (/EXEMPLES) ---- }

Procedure Ex(A, S : String);
Begin
  TPut(A, S);
End;

Procedure WriteExamples(Dir : String);
Var K, R : LongInt; X : TRng; Ok : Boolean; Names : Array[0..11] Of String[12]; Cities : Array[0..11] Of String[14];
Begin
  Dir := AddSlash(Dir);
  Ok := True;
  { budget familial }
  ResetSheet;
  ColW[0] := 18; ColW[1] := 11; ColW[2] := 11; ColW[3] := 11; ColW[4] := 11;
  Ex('A1', 'Budget familial ' + IStr(2026));
  Ex('A3', 'Poste'); Ex('B3', '"Janvier'); Ex('C3', '"F'#130'vrier'); Ex('D3', '"Mars'); Ex('E3', '"Trimestre');
  Ex('A4', '\=');  Ex('B4', '\='); Ex('C4', '\='); Ex('D4', '\='); Ex('E4', '\=');
  Ex('A5', 'Salaires'); Ex('B5', '3200'); Ex('C5', '3200'); Ex('D5', '3350');
  Ex('A6', 'Loyer'); Ex('B6', '-1100'); Ex('C6', '-1100'); Ex('D6', '-1100');
  Ex('A7', 'Alimentation'); Ex('B7', '-620'); Ex('C7', '-580'); Ex('D7', '-655');
  Ex('A8', 'Transport'); Ex('B8', '-210'); Ex('C8', '-195'); Ex('D8', '-240');
  Ex('A9', 'Loisirs'); Ex('B9', '-150'); Ex('C9', '-90'); Ex('D9', '-175');
  Ex('A10', 'Divers'); Ex('B10', '-80'); Ex('C10', '-120'); Ex('D10', '-60');
  For R := 4 To 9 Do TPut('E' + IStr(R + 1), '@SUM(B' + IStr(R + 1) + '..D' + IStr(R + 1) + ')');
  Ex('A11', '\-'); Ex('B11', '\-'); Ex('C11', '\-'); Ex('D11', '\-'); Ex('E11', '\-');
  Ex('A12', 'Solde du mois');
  Ex('B12', '@SUM(B5..B10)'); Ex('C12', '@SUM(C5..C10)'); Ex('D12', '@SUM(D5..D10)'); Ex('E12', '@SUM(E5..E10)');
  Ex('A13', 'Epargne cumul'#130'e'); Ex('B13', '+B12'); Ex('C13', '+B13+C12'); Ex('D13', '+C13+D12');
  Ex('A15', 'Part du loyer'); Ex('B15', '-B6/B5'); Ex('C15', '-C6/C5'); Ex('D15', '-D6/D5');
  SetRng(X, 1, 4, 4, 12); FormatRange(X, (fmComma Shl 4) Or 2);
  SetRng(X, 1, 14, 3, 14); FormatRange(X, (fmPct Shl 4) Or 1);
  SetRng(SR[srPrint], 0, 0, 4, 14);
  PrnHeader := 'Budget familial||@';
  Gr.GType := 1; SetRng(Gr.R[0], 1, 2, 3, 2); SetRng(Gr.R[1], 1, 6, 3, 6); SetRng(Gr.R[2], 1, 7, 3, 7);
  Gr.Legend[1] := 'Alimentation'; Gr.Legend[2] := 'Transport'; Gr.Title[0] := 'D'#130'penses par mois';
  Gr.Color := True;
  Recalc;
  Ok := Ok And SaveSheet(Dir + 'BUDGET.WK1');
  { pret : tableau d'amortissement avec @PMT }
  ResetSheet;
  ColW[0] := 8; ColW[1] := 12; ColW[2] := 12; ColW[3] := 12; ColW[4] := 14;
  Ex('A1', 'Tableau d''amortissement d''un pr'#136't');
  Ex('A3', 'Capital'); Ex('C3', '150000');
  Ex('A4', 'Taux annuel'); Ex('C4', '0.054');
  Ex('A5', 'Dur'#130'e (ann'#130'es)'); Ex('C5', '20');
  Ex('A6', 'Mensualit'#130); Ex('C6', '@PMT(C3;C4/12;C5*12)');
  Ex('A7', 'Co'#150't total'); Ex('C7', '+C6*C5*12-C3');
  AddName('CAPITAL', 2, 2, 2, 2); AddName('TAUX', 2, 3, 2, 3); AddName('MENSUALITE', 2, 5, 2, 5);
  Ex('A9', '"Mois'); Ex('B9', '"Int'#130'r'#136't'); Ex('C9', '"Capital'); Ex('D9', '"Mensualit'#130); Ex('E9', '"Reste d'#150);
  Ex('A10', '0'); Ex('E10', '+CAPITAL');
  Ex('A11', '+A10+1');
  Ex('B11', '@ROUND(E10*$TAUX/12;2)');
  Ex('C11', '+D11-B11');
  Ex('D11', '@ROUND($MENSUALITE;2)');
  Ex('E11', '+E10-C11');
  SetRng(X, 0, 10, 4, 10); SetRng(SR[srInput], 0, 11, 4, 69);
  CopyRange(X, SR[srInput]);
  NoRng(SR[srInput]);
  SetRng(X, 2, 2, 2, 2); FormatRange(X, (fmCur Shl 4) Or 0);
  SetRng(X, 2, 3, 2, 3); FormatRange(X, (fmPct Shl 4) Or 2);
  SetRng(X, 2, 5, 2, 6); FormatRange(X, (fmCur Shl 4) Or 2);
  SetRng(X, 1, 9, 4, 69); FormatRange(X, (fmComma Shl 4) Or 2);
  TitleKind := 1; TitleR0 := 0; TitleRN := 9;
  CurR := 9;
  Gr.GType := 0; SetRng(Gr.R[0], 0, 10, 0, 69); SetRng(Gr.R[1], 4, 10, 4, 69);
  Gr.Title[0] := 'Capital restant d'#150; Gr.Skip := 12; Gr.LineFmt[1] := 0;
  SetRng(SR[srPrint], 0, 0, 4, 69);
  Recalc;
  Ok := Ok And SaveSheet(Dir + 'PRET.WK1');
  { base de donnees triable }
  ResetSheet;
  Names[0] := 'Tremblay'; Names[1] := 'Gagnon'; Names[2] := 'Roy'; Names[3] := 'C'#147't'#130;
  Names[4] := 'Bouchard'; Names[5] := 'Gauthier'; Names[6] := 'Morin'; Names[7] := 'Lavoie';
  Names[8] := 'Fortin'; Names[9] := 'Gagn'#130; Names[10] := 'Ouellet'; Names[11] := 'Pelletier';
  Cities[0] := 'Montr'#130'al'; Cities[1] := 'Qu'#130'bec'; Cities[2] := 'Laval'; Cities[3] := 'Gatineau';
  Cities[4] := 'Sherbrooke'; Cities[5] := 'Montr'#130'al'; Cities[6] := 'L'#130'vis'; Cities[7] := 'Qu'#130'bec';
  Cities[8] := 'Laval'; Cities[9] := 'Saguenay'; Cities[10] := 'Montr'#130'al'; Cities[11] := 'Trois-Rivi'#138'res';
  ColW[0] := 14; ColW[1] := 16; ColW[2] := 10; ColW[3] := 11;
  Ex('A1', 'NOM'); Ex('B1', 'VILLE'); Ex('C1', '"VENTES'); Ex('D1', '"DATE');
  For K := 0 To 11 Do
  Begin
    SetLabel(0, K + 1, '''' + Names[K]);
    SetLabel(1, K + 1, '''' + Cities[K]);
    SetNumber(2, K + 1, 1000 + ((K * 7919) Mod 9000));
    TPut('D' + IStr(K + 2), '@DATE(126;' + IStr(1 + K Mod 12) + ';' + IStr(1 + (K * 5) Mod 28) + ')');
  End;
  SetRng(X, 2, 1, 2, 12); FormatRange(X, (fmComma Shl 4) Or 0);
  SetRng(X, 3, 1, 3, 12); FormatRange(X, $70 Or fsD1);
  Ex('F1', 'Crit'#138'res :'); Ex('F2', 'VILLE'); Ex('F3', 'Montr'#130'al');
  Ex('H1', 'Sortie :'); Ex('H2', 'NOM'); Ex('I2', 'VENTES');
  Ex('F5', 'Total Montr'#130'al'); Ex('F6', '@DSUM(A1..D13;2;F2..F3)');
  Ex('F8', 'Total'); Ex('F9', '@SUM(C2..C13)');
  SetRng(SR[srSort], 0, 1, 3, 12); SetRng(SR[srKey1], 2, 1, 2, 1); Key1Desc := True;
  SetRng(SR[srQIn], 0, 0, 3, 12); SetRng(SR[srQCrit], 5, 1, 5, 2); SetRng(SR[srQOut], 7, 1, 8, 1);
  Recalc;
  Ok := Ok And SaveSheet(Dir + 'CLIENTS.WK1');
  { graphique des ventes }
  ResetSheet;
  ColW[0] := 12;
  Ex('A1', 'Ventes par trimestre');
  Ex('A3', 'R'#130'gion'); Ex('B3', '"T1'); Ex('C3', '"T2'); Ex('D3', '"T3'); Ex('E3', '"T4');
  Ex('A4', 'Est'); Ex('B4', '120'); Ex('C4', '135'); Ex('D4', '150'); Ex('E4', '170');
  Ex('A5', 'Ouest'); Ex('B5', '90'); Ex('C5', '110'); Ex('D5', '105'); Ex('E5', '125');
  Ex('A6', 'Nord'); Ex('B6', '60'); Ex('C6', '70'); Ex('D6', '85'); Ex('E6', '80');
  Ex('A7', 'Total'); Ex('B7', '@SUM(B4..B6)'); Ex('C7', '@SUM(C4..C6)'); Ex('D7', '@SUM(D4..D6)'); Ex('E7', '@SUM(E4..E6)');
  Gr.GType := 1;
  SetRng(Gr.R[0], 1, 2, 4, 2);
  SetRng(Gr.R[1], 1, 3, 4, 3); SetRng(Gr.R[2], 1, 4, 4, 4); SetRng(Gr.R[3], 1, 5, 4, 5);
  Gr.Legend[1] := 'Est'; Gr.Legend[2] := 'Ouest'; Gr.Legend[3] := 'Nord';
  Gr.Title[0] := 'Ventes par trimestre'; Gr.Title[1] := '(milliers de dollars)';
  Gr.Title[2] := 'Trimestre'; Gr.Title[3] := 'Ventes';
  Gr.Grid := 1; Gr.Color := True;
  GrName[0] := 'BARRES'; GrSaved[0] := Gr;
  Gr.GType := 0; GrName[1] := 'LIGNES'; GrSaved[1] := Gr;
  Gr.GType := 3; GrName[2] := 'EMPILE'; GrSaved[2] := Gr;
  Gr.GType := 4; SetRng(Gr.R[1], 4, 3, 4, 5); SetRng(Gr.R[0], 0, 3, 0, 5); Gr.Title[1] := 'Quatri'#138'me trimestre';
  GrName[3] := 'SECTEUR'; GrSaved[3] := Gr;
  NGraphs := 4;
  Gr := GrSaved[0];
  { macro \G : montre les graphiques nommes l'un apres l'autre }
  Ex('A10', 'Macro \G : montre les quatre graphiques (une touche entre chacun)');
  SetLabel(1, 10, '''/GNUBARRES~NULIGNES~NUEMPILE~NUSECTEUR~Q');
  AddName('\G', 1, 10, 1, 10);
  Recalc;
  Ok := Ok And SaveSheet(Dir + 'VENTES.WK1');
  If Ok Then Log('Exemples ecrits dans ' + Dir) Else Log('Erreur d''ecriture des exemples dans ' + Dir);
  ResetSheet;
End;

{ /DUMP : liste des cellules d'un fichier }
Procedure DumpFile(N : String);
Var M : String; R, C : LongInt; P : PCell; S : String;
Begin
  M := LoadSheet(N);
  If M <> '' Then
  Begin
    Log('Erreur : ' + M);
    Exit;
  End;
  If LoadMsg <> '' Then Log('Avertissement : ' + LoadMsg);
  Log('Fichier ' + N + ' : ' + IStr(CountCells) + ' cellule(s), ' + IStr(NNames) + ' nom(s)');
  For C := 0 To NNames - 1 Do Log('  nom ' + NmName[C] + ' = ' + RngText(NmR[C]));
  For R := 0 To MaxR - 1 Do
    If Rows[R] <> Nil Then
      For C := 0 To MaxC - 1 Do
      Begin
        P := Rows[R]^[C];
        If P = Nil Then Continue;
        S := CellPanelText(C, R);
        If P^.Kind = ckFormula Then S := S + '   = ' + CellStr(C, R);
        Log(S);
      End;
  { image de l'ecran (mode PRET) }
  Log('');
  DrawAll;
  For R := 0 To ScrH - 1 Do Log(ScrText(R));
End;

Procedure Usage;
Begin
  WriteLn('123 : ' + ProgName + ', tableur ' + #133 + ' la mani' + #138 + 're de Lotus 1-2-3 (fichiers .WK1, .WKS).');
  WriteLn;
  WriteLn('Syntaxe : 123 [fichier.WK1]');
  WriteLn;
  WriteLn('  fichier      feuille ' + #133 + ' ouvrir (.WK1, .WKS, .WK3, .WK4 ou .CSV)');
  WriteLn('  /TEST        essais automatiques (r' + #130 + 'sultats sur COM1)');
  WriteLn('  /DUMP f      liste des cellules du fichier f');
  WriteLn('  /CONV s c    convertit le fichier s en c (.WK1, .WKS, .CSV)');
  WriteLn('  /EXEMPLES [r]  ' + #130 + 'crit les feuilles d''exemple dans r');
  WriteLn('  /BENCH [r [e]] mesures (r' + #130 + 'sultats sur COM1) ; fichiers dans r, exemples de e');
  WriteLn;
  WriteLn('La barre oblique / ouvre le menu, F1 l''aide, /Quitte Oui termine.');
End;

{ ---- programme principal ---- }

Procedure InitScreen;
{$IFDEF OS2PC}
Var Mi : Array[0..15] Of Word;
{$ENDIF}
Begin
  ScrH := 25;
{$IFDEF OS2PC}
  FillChar(Mi, SizeOf(Mi), 0);
  Mi[0] := 12;
  If VioGetMode(LongInt(@Mi), 0) = 0 Then
    If (Mi[3] >= 25) And (Mi[3] <= MaxScrH) Then ScrH := Mi[3];
  MySes := KSes(1, 0, 0);
{$ENDIF}
  Invalidate;
End;

Procedure InitDefaults;
Begin
  DecPt := '.'; ThouSep := ','; CurSym := '$'; CurPrefix := True;
  DateIntl := 1; TimeIntl := 0; ClockKind := 0;
  PrnDevice := 'PRN';
  WorkDir := '';
  InsMode := True;
  Quit := False;
  RandSeed2 := 1;
End;

Var
  P1, P2, P3 : String;
  StartFile : String;
  K0 : LongInt;

Begin
  FpuQuiet;
  InitCharsets;
  GetMem(ES, (MaxEval + 4) * SizeOf(TVal));
  InitDefaults;
  ExeDir := DirOf(ParamStr(0));
  If ExeDir = '' Then ExeDir := CurDir;
  TestDir := CurDir;
  BuildMenus;
  ResetSheet;
  InitHelp;
  P1 := UpStr(ParamStr(1));
  P2 := ParamStr(2);
  P3 := ParamStr(3);
  If (P1 = '/?') Or (P1 = '-?') Or (P1 = '/H') Or (P1 = '--HELP') Then
  Begin
    Usage;
    Halt(0);
  End;
  If P1 = '/TEST' Then
  Begin
    TestMode := True;
{$IFNDEF OS2PC}
    ConsoleOut := True;
{$ENDIF}
    If P2 <> '' Then TestDir := P2;
    InitScreen;
    RunTests;
{$IFDEF OS2PC}
    WriteLn(ProgName, ' : ', TestOk, ' essai(s) r', #130, 'ussi(s), ', TestBad, ' ', #130, 'chec(s)');
{$ENDIF}
    If TestBad > 0 Then Halt(1) Else Halt(0);
  End;
  If P1 = '/BENCH' Then
  Begin
    { demande 335 : mesures, resultats sur COM1 (sous Linux, sur la sortie standard) }
    TestMode := True;
{$IFNDEF OS2PC}
    ConsoleOut := True;
{$ENDIF}
    InitScreen;
    RunBench(P2, P3);
    Halt(0);
  End;
  If (P1 = '/DUMP') Or (P1 = '/CONV') Or (P1 = '/EXEMPLES') Then
  Begin
    ConsoleOut := True;
    TestMode := True;
    If P1 = '/DUMP' Then DumpFile(P2)
    Else If P1 = '/CONV' Then
    Begin
      P1 := LoadSheet(P2);
      If P1 <> '' Then
      Begin
        WriteLn('Erreur : ', P1);
        Halt(1);
      End;
      If LoadMsg <> '' Then WriteLn('Avertissement : ', LoadMsg);
      If Not SaveSheet(P3) Then
      Begin
        WriteLn('Erreur d''', #130, 'criture : ', P3);
        Halt(1);
      End;
      WriteLn(P2, ' -> ', P3);
    End
    Else
    Begin
      If P2 = '' Then P2 := CurDir;
      WriteExamples(P2);
    End;
    Halt(0);
  End;
  LoadConfig;
  StartFile := ParamStr(1);
{$IFDEF OS2PC}
  If (StartFile = '') And DirExists('C:\123') Then
  Begin
    ChDir('C:\123');
    K0 := IOResult;
  End;
{$ENDIF}
  If WorkDir <> '' Then
    If StartFile = '' Then
    Begin
      ChDir(WorkDir);
      K0 := IOResult;
    End;
  InitScreen;
  If StartFile <> '' Then
  Begin
    If (ExtOf(StartFile) = '') And Not FileExists(StartFile) Then StartFile := StartFile + '.WK1';
{$IFDEF OS2PC}
    { un nom sans repertoire qui n'est pas ici : cherche dans C:\123 }
    If Not FileExists(StartFile) And (DirOf(StartFile) = '') And FileExists('C:\123\' + StartFile) Then
    Begin
      ChDir('C:\123');
      K0 := IOResult;
    End;
{$ENDIF}
    If FileExists(StartFile) Then
    Begin
      P1 := LoadSheet(StartFile);
      If P1 <> '' Then ErrorMsg(P1)
      Else
      Begin
        If LoadMsg <> '' Then InfoMsg(LoadMsg);
        K0 := FindName('\0');
        If K0 >= 0 Then StartMacro(NmR[K0].C1, NmR[K0].R1);
      End;
    End
    Else FileName := StartFile;
  End;
  DrawAll;
  MainLoop;
  PrnStop;
  ReleaseMouse;
{$IFDEF OS2PC}
  For K0 := 0 To ScrH * ScrW - 1 Do Scr[K0] := $0720;
  CurX := 0; CurY := 0; CurOn := True; InsMode := False;
  Invalidate;
  Flush;
{$ENDIF}
End.

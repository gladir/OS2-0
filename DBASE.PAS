{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (Corail), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal (essais sous Linux))
  @description: DBASE - Zero dBASE, gestionnaire de bases de donnees en
                mode texte a la maniere de dBASE III Plus : portage et
                achevement du prototype DBASE.PAS du depot Corail ; lit et
                ecrit les fichiers .DBF, .DBT, .NDX, .FRM, .LBL et .MEM de
                dBASE III.
}

(* Compilation : OS2PC -Q DBASE.PAS DBASE.EXE   (programme OS/2 PE 32 bits)
                 fpc -Mtp -O1 DBASE.PAS        (essais du coeur sous Linux)

  Origine : DBASE.PAS du depot Corail de l'auteur (prototype pour Turbo
  Pascal et Free Pascal avec l'unite Crt, 2022) : barre de menus de
  l'Assistant (Set Up, Create, Update, Position, Retrieve, Organize,
  Modify, Tools) et ses menus deroulants, en francais et en anglais
  (variable LANGUAGE), ligne d'etat et point d'invite a peine esquisses
  ("Cette fonctionnalite n'est pas implementee"). Les menus et les deux
  langues sont gardes tels quels ; tout le reste est ecrit : les
  fichiers, le langage de commandes, les programmes, les ecrans de
  saisie, les rapports et les etiquettes. Le nom visible est
  Zero dBASE ; "dBASE" ne designe ici que le langage et le format des
  fichiers lus et ecrits.

  Ecran (80 colonnes, 25 lignes ou plus) :

    - au point d'invite (.) : zone de defilement en haut, ligne d'etat
      en video inverse (Ligne de commande / ASSIST, unite, fichier en
      usage, Enr : n/total, Ins, Maj), ligne de navigation et ligne de
      message ("Entrez une commande de Zero dBASE.") en bas ;
    - dans l'Assistant (ASSIST ou F2) : barre des menus en haut avec
      l'heure, menus deroulants, ligne d'action "Commande : USE ..." qui
      montre la commande produite par les choix, ligne d'etat, ligne de
      navigation et message d'aide ; Echap revient au point d'invite.

  L'Assistant ne fait que composer des commandes, comme l'original : il
  les montre sur la ligne d'action puis les passe a l'interpreteur du
  point d'invite. Ses menus :

    Ajustement   Fichier de base de donnees (unite, fichier, index),
                 Format de l'ecran, Requete, Catalogue, Vue, Sortir
    Creer        Fichier de base de donnees (ecran de structure), Format
                 (peintre d'ecran), Vue, Requete (filtre), Rapport
                 (peintre de rapport), Etiquette
    Mise a jour  Ajoute, Edite, Affiche, Navigue, Remplace, Efface,
                 Rappel, Compacte
    Position     Positionne (SEEK), Emplacement (LOCATE), Continue, Saut,
                 Aller a l'enregistrement
    Demande      Liste, Affiche, Rapport, Etiquette, Somme, Moyenne,
                 Compte : executer, portee, liste de champs, condition de
                 recherche (champ, operateur, valeur, .AND./.OR.),
                 condition de portee (WHILE), sortie vers l'imprimante
    Organise     Index, Tri, Copie
    Modifie      Fichier de base de donnees, Format, Vue, Requete,
                 Rapport, Etiquette
    Outils       Unite de disque, Copie de fichier, Repertoire, Renomme,
                 Efface, Liste la structure, Importe, Exporte

  Le langage (celui de dBASE III Plus) : USE, SELECT (zones 1 a 10 ou A
  a J, alias), LIST et DISPLAY (STRUCTURE, STATUS, MEMORY, HISTORY),
  APPEND (BLANK, FROM ... SDF/DELIMITED), EDIT, CHANGE, BROWSE (FIELDS,
  FREEZE, LOCK), INSERT, REPLACE ... WITH ... FOR, DELETE, RECALL, PACK,
  ZAP, GO/GOTO (TOP, BOTTOM, n), SKIP, LOCATE/CONTINUE, SEEK, FIND, INDEX
  ON ... TO ... UNIQUE, SET INDEX TO, SET ORDER TO, REINDEX, SORT, COPY TO
  (STRUCTURE, STRUCTURE EXTENDED, SDF, DELIMITED), COPY FILE, CREATE (et
  CREATE ... FROM), MODIFY STRUCTURE (les donnees sont gardees), COUNT,
  SUM, AVERAGE, TOTAL, REPORT FORM, LABEL FORM, CREATE/MODIFY REPORT,
  LABEL, SCREEN, QUERY, VIEW et COMMAND, SET RELATION, SET FILTER, SET
  FIELDS, SET FORMAT, SET VIEW, SET CATALOG, SET (TALK, ECHO, DELETED,
  EXACT, CONFIRM, BELL, CENTURY, DATE, DECIMALS, DEFAULT, PATH, PRINT,
  PRINTER, ALTERNATE, COLOR, CONSOLE, DEVICE, ESCAPE, HEADING, MENU,
  SAFETY, STATUS, UNIQUE, INTENSITY, CARRY, FIXED, MARGIN, FUNCTION,
  HISTORY, MEMOWIDTH, PROCEDURE, SCOREBOARD, DELIMITERS, STEP, DEBUG,
  TYPEAHEAD), ?, ??, STORE, =, RELEASE (ALL LIKE/EXCEPT), SAVE TO,
  RESTORE FROM (ADDITIVE), PUBLIC, PRIVATE, PARAMETERS, DO prog WITH,
  RETURN (TO MASTER), IF/ELSE/ENDIF, DO WHILE/ENDDO, LOOP, EXIT, DO
  CASE/CASE/OTHERWISE/ENDCASE, PROCEDURE, SET PROCEDURE TO, @ SAY/GET
  (PICTURE, RANGE), @ CLEAR, @ TO (DOUBLE), READ, CLEAR GETS, ACCEPT,
  INPUT, WAIT, CLEAR (ALL, MEMORY), CLOSE (DATABASES, INDEX, FORMAT,
  PROCEDURE, ALTERNATE, ALL), QUIT, HELP, DIR, TYPE, RUN et !, ERASE,
  DELETE FILE, RENAME, EJECT, NOTE et *, TEXT/ENDTEXT, CANCEL, SUSPEND,
  RESUME, RETRY, ASSIST ; macros &nom.

  Fonctions : ABS ASC AT BOF CDOW CHR CMONTH COL CTOD DATE DAY DBF
  DELETED DISKSPACE DOW DTOC DTOS EOF ERROR EXP FIELD FILE FKLABEL FKMAX
  FOUND GETENV IIF INKEY INT ISALPHA ISCOLOR ISLOWER ISUPPER LEFT LEN LOG
  LOWER LTRIM LUPDATE MAX MESSAGE MIN MOD MONTH NDX OS PCOL PROW
  READKEY RECCOUNT RECNO RECSIZE REPLICATE RIGHT ROUND ROW RTRIM SPACE
  SQRT STR STUFF SUBSTR TIME TRANSFORM TRIM TYPE UPPER VAL VERSION YEAR.
  Operateurs : + - * / ** ^ ( ), concatenation + et -, $ (contenu dans),
  = <> # < > <= >=, .NOT. .AND. .OR. ; comparaison des chaines selon SET
  EXACT. Les messages d'erreur sont ceux de dBASE (en francais quand le
  programme est en francais), suivis de "Voulez-vous de l'aide ? (O/N)" ;
  dans un programme : "Annuler, Ignorer ou Suspendre ? (A, I ou S)".

  Fichiers (formats de dBASE III) :
    - .DBF : en-tete 03h (83h avec des memos), date de mise a jour,
      nombre d'enregistrements, longueurs ; descripteurs de 32 octets ;
      0Dh ; enregistrements marques effaces par "*" ; 1Ah final. Champs
      C (1 a 254), N (1 a 19, decimales), D (AAAAMMJJ), L, M ;
    - .DBT : memos en blocs de 512 octets (bloc 0 : prochain bloc libre),
      texte termine par 1Ah 1Ah ;
    - .NDX : index en B-arbre de dBASE III (pages de 512 octets ; en-tete :
      racine, nombre de pages, longueur de la cle, cles par page, type
      0 caractere / 1 numerique ou date, taille d'une entree, UNIQUE,
      expression de la cle ; pages : nombre de cles, puis pointeur de
      page gauche, numero d'enregistrement et cle). Les cles numeriques
      et les dates (jour julien) sont des reels de 8 octets. L'index est
      tenu en memoire (cles triees) et reecrit en entier a la fermeture ;
    - .FRM : rapports (1990 octets : longueurs et positions des
      expressions, zone des expressions, 24 colonnes, parametres de page,
      groupes et sous-groupes) ;
    - .LBL : etiquettes (1034 octets : remarque, hauteur, largeur, marge,
      lignes et espaces entre etiquettes, nombre de colonnes, 16 lignes
      de contenu) ;
    - .MEM : variables (en-tete de 32 octets par variable : nom, type
      C/N/D/L avec le bit 7, longueur, decimales ; donnees) ;
    - .CAT : catalogue (une base .DBF : PATH, FILE_NAME, ALIAS, TYPE,
      TITLE, CODE, TAG) ;
    - .FMT (ecran de saisie : commandes @ SAY/GET) et .PRG (programmes) :
      fichiers texte ;
    - .QRY (requete : SET FILTER TO ...) et .VUE (vue : fichiers, index,
      relations, champs, filtre et format) : ecrits ici comme des petits
      fichiers de commandes en texte (les formats binaires de l'original
      ne sont pas documentes).

  Ecrans pleins : EDIT/APPEND/CHANGE/INSERT (un champ par ligne, ou
  l'ecran du fichier .FMT en usage), BROWSE (tableau, defilement, F10
  menu Haut/Bas/Verrouille/Enregistrement/Fige), @ GET/READ avec les
  gabarits PICTURE (9 # A N X L Y ! $ * , . et fonctions @! @B @C @X @(
  @Z @D @E @R), ecran de structure (CREATE / MODIFY STRUCTURE : deux
  colonnes de 16 champs, octets restants), peintre d'ecran (CREATE
  SCREEN : place les champs et des textes, ecrit le .FMT), peintre de
  rapport (CREATE REPORT : Options, Groupes, Colonnes, Repere, Sortie),
  peintre d'etiquettes (CREATE LABEL : Options, Contenu, Sortie), requete
  (CREATE QUERY : champ, operateur, constante, liaison), vue (CREATE
  VIEW : ouvrir des fichiers dans les zones, relier deux zones, filtre,
  enregistrer ; SET VIEW TO la relit), editeur de texte (MODIFY
  COMMAND, memos : Ctrl+W ou Ctrl+Fin enregistre, Echap abandonne).
  Touches de fonction du point d'invite : F1 HELP, F2 ASSIST, F3 LIST,
  F4 DIR, F5 DISPLAY STRUCTURE, F6 DISPLAY STATUS, F7 DISPLAY MEMORY, F8
  DISPLAY, F9 APPEND, F10 EDIT (SET FUNCTION les change) ; fleche haut et
  bas : historique des commandes (SET HISTORY, LIST HISTORY).

  Imprimante : SET PRINT ON, TO PRINT (LIST, DISPLAY, REPORT, LABEL,
  TYPE), SET DEVICE TO PRINT (@ SAY), EJECT, PROW(), PCOL() ; SET PRINTER
  TO choisit le peripherique (PRN par defaut : le spouleur d'OS2-Zero)
  ou un fichier ; SET ALTERNATE TO fichier / ON recopie la sortie.

  Couche OS/2 (comme 123.PAS et EDIT.PAS) : ecran par VIOCALLS
  (VioWrtCellStr des seules cellules changees), clavier par KBDCALLS ou,
  dans une fenetre OS/2, par la console de PMVIOP, souris par MOUCALLS en
  plein ecran et par la console de PMVIOP dans une fenetre (clic dans les
  menus de l'Assistant). RUN et ! lancent CMD.EXE /C dans la meme session.

  Syntaxe :
    DBASE                 Assistant (place dans C:\DBASE, les exemples)
    DBASE prog[.PRG]      execute le programme, puis le point d'invite
    DBASE base.DBF        ouvre la base (USE), puis l'Assistant (c'est
                          ce que fait l'Explorateur pour un .DBF)
    DBASE /?              aide
    DBASE /FR  /EN        langue (sinon SET LANGUAGE d'OS2-Zero)
    DBASE /INVITE         point d'invite sans l'Assistant
    DBASE /TEST [rep]     essais automatiques (resultats sur COM1 ; sous
                          Linux, sur la sortie standard)
    DBASE /EXEMPLES [rep] ecrit les bases, index, rapport, etiquettes,
                          ecran et programmes d'exemple
    DBASE /LIGNE          (Linux, essais) point d'invite en mode ligne
                          sur l'entree et la sortie standard *)

Program ZeroDBase;

{$R-,S-,I-}
{$M 2097152}

{$IFDEF OS2PC}
Uses DOS;
{$ELSE}
Uses DOS, Math;
{$ENDIF}

Const
  Version = '1.0';
  ProgName = 'Zero dBASE';
  ScrW = 80;
  MaxScrH = 60;
  MaxAreas = 10;
  MaxFlds = 128;
  MaxAreaIdx = 7;
  MaxIdx = 48;
  MaxVars = 512;
  MaxPrg = 24;
  MaxPrgLines = 24000;
  MaxFrames = 32;
  MaxCtl = 64;
  MaxHist = 40;
  MaxGets = 128;
  MaxKeyQ = 1024;
  MaxList = 1000;

  { touches : caractere, ou code de balayage du BIOS * 256 }
  kBS = 8; kTab = 9; kEnter = 13; kEsc = 27;
  kCtA = 1; kCtB = 2; kCtC = 3; kCtD = 4; kCtE = 5; kCtF = 6; kCtG = 7;
  kCtK = 11; kCtN = 14; kCtQ = 17; kCtR = 18; kCtS = 19; kCtT = 20;
  kCtU = 21; kCtV = 22; kCtW = 23; kCtX = 24; kCtY = 25; kCtZ = 26;
  kF1 = $3B00; kF2 = $3C00; kF3 = $3D00; kF4 = $3E00; kF5 = $3F00;
  kF6 = $4000; kF7 = $4100; kF8 = $4200; kF9 = $4300; kF10 = $4400;
  kHome = $4700; kUp = $4800; kPgUp = $4900; kLeft = $4B00; kRight = $4D00;
  kEnd = $4F00; kDown = $5000; kPgDn = $5100; kIns = $5200; kDel = $5300;
  kCtLeft = $7300; kCtRight = $7400; kCtEnd = $7500; kCtPgDn = $7600;
  kCtHome = $7700; kCtPgUp = $8400; kShTab = $0F00;
  kMouse = $10000;
  kNone = 0;

Type
  TBytes = Array[0..1048575] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..262143] Of LongInt;
  PLongs = ^TLongs;
  PStr = ^String;
  TByte8 = Array[0..7] Of Byte;

  { valeur d'une expression : C caractere, N numerique, D date (jour
    julien, 0 = date vide), L logique, U indefinie }
  TVal = Record
    T : Char;
    S : String;
    N : Double;
    L : Boolean;
    W, D : LongInt;            { largeur et decimales d'un nombre }
  End;

  TField = Record
    Name : String[10];
    T : Char;
    Len, Dec : LongInt;
    Ofs : LongInt;             { position dans l'enregistrement (0 : marque) }
  End;

  { zone de travail : un fichier .DBF ouvert }
  TArea = Record
    Used : Boolean;
    FileName : String;
    Alias : String[10];
    NF : LongInt;
    Fld : Array[1..MaxFlds] Of TField;
    HdrLen, RecLen, RecCount : LongInt;
    Ver : Byte;
    Upd : Array[0..2] Of Byte;
    RecNo : LongInt;           { RecCount + 1 : fin de fichier }
    Buf : PBytes;
    Dirty : Boolean;           { enregistrement change, a ecrire }
    HdrDirty : Boolean;
    OldKeysOk : Boolean;
    EofF, BofF, Found : Boolean;
    HasMemo, MemoOpen : Boolean;
    MemoNext : LongInt;
    NIdx : LongInt;
    Idx : Array[1..MaxAreaIdx] Of LongInt;
    Order : LongInt;           { 0 : ordre naturel }
    IPos : LongInt;            { position dans l'index maitre }
    Filter : String;
    RelExpr : String;
    RelInto : LongInt;
    LocFor, LocWhile : String;
    LocActive : Boolean;
    LocScope, LocLeft : LongInt;
    FmtFile : String;
    ReadOnly : Boolean;
  End;

  { index .NDX tenu en memoire }
  TIndex = Record
    Used : Boolean;
    FileName : String;
    Expr : String;
    KeyLen : LongInt;          { octets de la cle }
    KeyType : LongInt;         { 0 caractere, 1 numerique ou date }
    Unique : Boolean;
    N, Cap : LongInt;
    Keys : PBytes;
    Recs : PLongs;
    Dirty : Boolean;
    Area : LongInt;
  End;

  TVar = Record
    Name : String[10];
    V : TVal;
    Level : LongInt;
    Pub : Boolean;
  End;

Var
  { langue }
  Fr : Boolean;
  { zones de travail et index }
  Area : Array[1..MaxAreas + 2] Of TArea;     { 11 et 12 : zones internes }
  AF : Array[1..MaxAreas + 2] Of File;
  MF : Array[1..MaxAreas + 2] Of File;
  Ix : Array[1..MaxIdx] Of TIndex;
  Cur : LongInt;               { zone choisie }
  { variables }
  Vars : Array[0..MaxVars - 1] Of TVar;
  NVars : LongInt;
  Level : LongInt;             { profondeur des programmes (0 : invite) }
  { erreurs }
  ErrNo : LongInt;
  ErrMsg : String;
  LastErr : LongInt;
  LastErrMsg : String;
  Interrupted : Boolean;
  { reglages (SET) }
  SetTalk, SetEcho, SetDeleted, SetExact, SetConfirm, SetBell, SetCentury : Boolean;
  SetPrint, SetAlternate, SetConsole, SetEscape, SetHeading, SetMenu : Boolean;
  SetSafety, SetStatus, SetUnique, SetIntensity, SetCarry, SetFixed : Boolean;
  SetScoreboard, SetDelimiters, SetStep, SetDebug, SetHelp, SetDevPrint : Boolean;
  SetDoHistory : Boolean;
  SetDate : LongInt;           { 0 AMERICAN 1 ANSI 2 BRITISH 3 FRENCH 4 GERMAN 5 ITALIAN }
  SetDecimals, SetMargin, SetHistory, SetMemoWidth, SetTypeahead : LongInt;
  SetDefault, SetPath, SetPrinter, SetAltFile, SetProcFile, SetCatalog : String;
  SetDelimChars : String[2];
  FKey : Array[1..10] Of String[30];
  { couleurs }
  AtNorm, AtEnh, AtBorder : LongInt;
  { repertoires }
  ExeDir, StartDir : String;
  { divers }
  TestMode, ConsoleOut, LineMode : Boolean;
  Quit : Boolean;
  InAssist : Boolean;
  ClockOn : Boolean;            { horloge de la barre de l'Assistant }
  Dummy : LongInt;
  TestOk, TestBad : LongInt;
  LastKeyCode : LongInt;
  MessageText : String;
  ArgBuf, FailBuf, NameZ : Array[0..1023] Of Byte;

{ ==================================================================== }
{ Partie 1 - Appels au systeme (OS/2) et sortie des essais             }
{ ==================================================================== }

{$IFDEF OS2PC}
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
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

{ exceptions du x87 masquees : un debordement donne l'infini, verifie
  ensuite (Numeric overflow), au lieu d'arreter le programme }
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

{ ligne de resultat des essais : COM1 (OS/2) ou sortie standard }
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
  If SetBell And Not TestMode Then Dummy := DosBeep(880, 60);
{$ENDIF}
End;

Procedure Pause(Ms : LongInt);
Begin
{$IFDEF OS2PC}
  Dummy := DosSleep(Ms);
{$ENDIF}
End;

{ texte selon la langue }
Function Tx(F, E : String) : String;
Begin
  If Fr Then Tx := F Else Tx := E;
End;

{ ==================================================================== }
{ Partie 2 - Utilitaires : chaines, nombres, dates, fichiers           }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

{ majuscule ASCII (mots clefs) }
Function UpA(C : Char) : Char;
Begin
  If (C >= 'a') And (C <= 'z') Then UpA := Chr(Ord(C) - 32) Else UpA := C;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpA(S[K]);
  UpStr := S;
End;

{ majuscule et minuscule de la page de code 850 (UPPER, LOWER, @!) }
Const
  Lo850Tab : String[22] = #130#133#131#132#135#138#136#137#140#139#147#148#151#150#129#160#161#162#163#164#145#134;
  Up850Tab : String[22] = #144#183#182#142#128#212#210#211#215#216#226#153#235#234#154#181#214#224#233#165#146#143;

Function Up850Ch(C : Char) : Char;
Var P : LongInt;
Begin
  If (C >= 'a') And (C <= 'z') Then Up850Ch := Chr(Ord(C) - 32)
  Else If Ord(C) >= 128 Then
  Begin
    P := Pos(C, Lo850Tab);
    If P > 0 Then Up850Ch := Up850Tab[P] Else Up850Ch := C;
  End
  Else Up850Ch := C;
End;

Function Lo850Ch(C : Char) : Char;
Var P : LongInt;
Begin
  If (C >= 'A') And (C <= 'Z') Then Lo850Ch := Chr(Ord(C) + 32)
  Else If Ord(C) >= 128 Then
  Begin
    P := Pos(C, Up850Tab);
    If P > 0 Then Lo850Ch := Lo850Tab[P] Else Lo850Ch := C;
  End
  Else Lo850Ch := C;
End;

Function Up850(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Up850Ch(S[K]);
  Up850 := S;
End;

Function Lo850(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Lo850Ch(S[K]);
  Lo850 := S;
End;

Function IsAlpha850(C : Char) : Boolean;
Begin
  IsAlpha850 := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
                (Pos(C, Lo850Tab) > 0) Or (Pos(C, Up850Tab) > 0);
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function RTrim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #0)) Do Delete(S, Length(S), 1);
  RTrim := S;
End;

Function LTrim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  LTrim := S;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  S[0] := Chr(N);
  If N > 0 Then FillChar(S[1], N, C);
  Rep := S;
End;

Function Spaces(N : LongInt) : String;
Begin
  Spaces := Rep(' ', N);
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function PadC(S : String; N : LongInt) : String;
Begin
  If Length(S) >= N Then
  Begin
    PadC := Copy(S, 1, N);
    Exit;
  End;
  PadC := PadR(Spaces((N - Length(S)) Div 2) + S, N);
End;

Function StartsWith(S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z'));
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := IsLetter(C) Or IsDigit(C) Or (C = '_');
End;

{ mot clef abrege : W (en majuscules) designe K s'il en est le debut et a
  au moins 4 lettres, ou s'il est K en entier }
Function KwIs(W, K : String) : Boolean;
Begin
  If W = K Then KwIs := True
  Else KwIs := (Length(W) >= 4) And (Length(W) < Length(K)) And (Copy(K, 1, Length(W)) = W);
End;

{ ---- nombres en virgule flottante (comme 123.PAS) ---- }

Function IsFinite(D : Double) : Boolean;
Var B : TByte8;
Begin
  Move(D, B, 8);
  IsFinite := ((B[7] And $7F) <> $7F) Or ((B[6] And $F0) <> $F0);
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

Function DigitsOf(X : Double) : String;
Var S : String; Q, D : Double; K : LongInt;
Begin
  S := '';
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
    S := Chr(48 + Trunc(D + 0.5)) + S;
    X := Q;
    Inc(K);
  End;
  DigitsOf := S;
End;

Procedure Digits15(D : Double; Var Dig : String; Var E : LongInt);
Var X : Double; Pass : LongInt;
Begin
  E := Trunc(FloorD(Log10D(D)));
  Pass := 0;
  Repeat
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

{ nombre en virgule fixe, Nd decimales }
Function FixStr(D : Double; Nd : LongInt) : String;
Var Neg, NonZero : Boolean; S, Dig, IP, FP : String; E, K, IntLen : LongInt;
Begin
  If Not IsFinite(D) Then
  Begin
    FixStr := '***';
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
  If K > 200 Then
  Begin
    FixStr := Rep('*', 30);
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
  If Nd > 0 Then S := S + '.' + FP;
  If Neg And NonZero Then S := '-' + S;
  FixStr := S;
End;

{ nombre dans un champ de W caracteres et Nd decimales (asterisques s'il
  deborde, comme dBASE) }
Function NumField(D : Double; W, Nd : LongInt) : String;
Var S : String;
Begin
  S := FixStr(D, Nd);
  If Length(S) > W Then
  Begin
    { essaie avec moins de decimales }
    If Nd > 0 Then
    Begin
      S := FixStr(D, 0);
      If Length(S) <= W Then
      Begin
        NumField := PadL(S, W);
        Exit;
      End;
    End;
    NumField := Rep('*', W);
  End
  Else NumField := PadL(S, W);
End;

Function TrimZeros(S : String) : String;
Var P : LongInt;
Begin
  P := Pos('.', S);
  If P > 0 Then
  Begin
    While (Length(S) > P) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    If S[Length(S)] = '.' Then Delete(S, Length(S), 1);
  End;
  TrimZeros := S;
End;

{ lecture d'un nombre (signe, chiffres, point, exposant) ; Nd : nombre
  de decimales ecrites }
Function ParseNumD(S : String; Var D : Double; Var Nd : LongInt) : Boolean;
Var P, E, ESign, Digs, Adj : LongInt; M : Double; Neg, Any : Boolean;
Begin
  ParseNumD := False;
  Nd := 0;
  S := Trim(S);
  If S = '' Then Exit;
  P := 1; Neg := False;
  If (S[P] = '+') Or (S[P] = '-') Then
  Begin
    Neg := S[P] = '-';
    Inc(P);
  End;
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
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
  If (P <= Length(S)) And ((S[P] = '.') Or (S[P] = ',')) Then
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
      Inc(Nd);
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
  ParseNumD := True;
End;

Function ParseNum(S : String; Var D : Double) : Boolean;
Var Nd : LongInt;
Begin
  ParseNum := ParseNumD(S, D, Nd);
End;

{ VAL() de dBASE : lit le debut numerique de la chaine (0 sinon) }
Function ValPrefix(S : String; Var Nd : LongInt) : Double;
Var P : LongInt; T : String; D : Double;
Begin
  S := LTrim(S);
  P := 1;
  T := '';
  If (P <= Length(S)) And ((S[P] = '-') Or (S[P] = '+')) Then
  Begin
    T := S[P];
    Inc(P);
  End;
  While (P <= Length(S)) And (IsDigit(S[P]) Or (S[P] = '.')) Do
  Begin
    T := T + S[P];
    Inc(P);
  End;
  Nd := 0;
  If ParseNumD(T, D, Nd) Then ValPrefix := D Else ValPrefix := 0;
End;

Function RoundTo(D : Double; Nd : LongInt) : Double;
Var F : Double;
Begin
  If Nd >= 0 Then
  Begin
    F := Pow10(Nd);
    If D >= 0 Then RoundTo := Int(D * F + 0.5) / F Else RoundTo := -Int(-D * F + 0.5) / F;
  End
  Else
  Begin
    F := Pow10(-Nd);
    If D >= 0 Then RoundTo := Int(D / F + 0.5) * F Else RoundTo := -Int(-D / F + 0.5) * F;
  End;
End;

{ ---- dates : jours juliens (comme les index .NDX de dBASE) ---- }

Function JulDay(Y, M, D : LongInt) : LongInt;
Var A, Y2, M2 : LongInt;
Begin
  A := (14 - M) Div 12;
  Y2 := Y + 4800 - A;
  M2 := M + 12 * A - 3;
  JulDay := D + (153 * M2 + 2) Div 5 + 365 * Y2 + Y2 Div 4 - Y2 Div 100 + Y2 Div 400 - 32045;
End;

Procedure JulToDate(J : LongInt; Var Y, M, D : LongInt);
Var A, B, C, Dd, E, Mm : LongInt;
Begin
  A := J + 32044;
  B := (4 * A + 3) Div 146097;
  C := A - (146097 * B) Div 4;
  Dd := (4 * C + 3) Div 1461;
  E := C - (1461 * Dd) Div 4;
  Mm := (5 * E + 2) Div 153;
  D := E - (153 * Mm + 2) Div 5 + 1;
  M := Mm + 3 - 12 * (Mm Div 10);
  Y := 100 * B + Dd - 4800 + Mm Div 10;
End;

Const
  MonDays : Array[1..12] Of LongInt = (31,28,31,30,31,30,31,31,30,31,30,31);
  MonEn : Array[1..12] Of String[9] = ('January','February','March','April','May','June','July',
    'August','September','October','November','December');
  MonFr : Array[1..12] Of String[9] = ('janvier','f'#130'vrier','mars','avril','mai','juin','juillet',
    'ao'#150't','septembre','octobre','novembre','d'#130'cembre');
  DayEn : Array[1..7] Of String[9] = ('Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday');
  DayFr : Array[1..7] Of String[9] = ('dimanche','lundi','mardi','mercredi','jeudi','vendredi','samedi');

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function ValidDate(Y, M, D : LongInt) : Boolean;
Var N : LongInt;
Begin
  ValidDate := False;
  If (M < 1) Or (M > 12) Or (D < 1) Or (Y < 100) Or (Y > 9999) Then Exit;
  N := MonDays[M];
  If (M = 2) And IsLeap(Y) Then N := 29;
  ValidDate := D <= N;
End;

Function Two(N : LongInt) : String;
Var S : String;
Begin
  S := IStr(N Mod 100);
  If Length(S) < 2 Then S := '0' + S;
  Two := S;
End;

Function Four(N : LongInt) : String;
Var S : String;
Begin
  S := IStr(N);
  While Length(S) < 4 Do S := '0' + S;
  Four := S;
End;

Function Today : LongInt;
Var Y, M, D, Dw : Word;
Begin
  GetDate(Y, M, D, Dw);
  Today := JulDay(Y, M, D);
End;

Function TimeStr : String;
Var H, M, S, S100 : Word;
Begin
  GetTime(H, M, S, S100);
  TimeStr := Two(H) + ':' + Two(M) + ':' + Two(S);
End;

{ date selon SET DATE et SET CENTURY }
Function DateText(J : LongInt) : String;
Var Y, M, D : LongInt; Ys, Sp : String;
Begin
  If J <= 0 Then
  Begin
    If SetCentury Then DateText := '  /  /    ' Else DateText := '  /  /  ';
    If SetDate In [1] Then
      If SetCentury Then DateText := '    .  .  ' Else DateText := '  .  .  ';
    If SetDate = 4 Then
      If SetCentury Then DateText := '  .  .    ' Else DateText := '  .  .  ';
    If SetDate = 5 Then
      If SetCentury Then DateText := '  -  -    ' Else DateText := '  -  -  ';
    Exit;
  End;
  JulToDate(J, Y, M, D);
  If SetCentury Then Ys := Four(Y) Else Ys := Two(Y);
  Case SetDate Of
    1 : DateText := Ys + '.' + Two(M) + '.' + Two(D);
    2, 3 : DateText := Two(D) + '/' + Two(M) + '/' + Ys;
    4 : DateText := Two(D) + '.' + Two(M) + '.' + Ys;
    5 : DateText := Two(D) + '-' + Two(M) + '-' + Ys;
  Else
    DateText := Two(M) + '/' + Two(D) + '/' + Ys;
  End;
  Sp := '';
End;

{ lecture d'une date selon SET DATE ; 0 : vide, -1 : invalide }
Function ParseDate(S : String) : LongInt;
Var N : Array[1..3] Of LongInt; K, P, C, Y, M, D : LongInt; Any : Boolean;
Begin
  ParseDate := -1;
  S := Trim(S);
  Any := False;
  For K := 1 To Length(S) Do If IsDigit(S[K]) Then Any := True;
  If Not Any Then
  Begin
    ParseDate := 0;
    Exit;
  End;
  N[1] := 0; N[2] := 0; N[3] := 0;
  C := 1; P := 1;
  Any := False;
  While P <= Length(S) Do
  Begin
    If IsDigit(S[P]) Then
    Begin
      If C <= 3 Then N[C] := N[C] * 10 + Ord(S[P]) - 48;
      Any := True;
    End
    Else If Any Then
    Begin
      Inc(C);
      Any := False;
    End;
    Inc(P);
  End;
  If (C < 3) Or ((C = 3) And Not Any) Then Exit;
  Case SetDate Of
    1 : Begin Y := N[1]; M := N[2]; D := N[3]; End;
    2, 3, 4, 5 : Begin D := N[1]; M := N[2]; Y := N[3]; End;
  Else
    Begin M := N[1]; D := N[2]; Y := N[3]; End;
  End;
  If Y < 100 Then Y := Y + 1900;
  If Not ValidDate(Y, M, D) Then Exit;
  ParseDate := JulDay(Y, M, D);
End;

{ date d'un .DBF : AAAAMMJJ }
Function DtoS(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If J <= 0 Then
  Begin
    DtoS := '        ';
    Exit;
  End;
  JulToDate(J, Y, M, D);
  DtoS := Four(Y) + Two(M) + Two(D);
End;

Function StoD(S : String) : LongInt;
Var Y, M, D, E : LongInt;
Begin
  StoD := 0;
  If Length(Trim(S)) < 8 Then Exit;
  Val(Copy(S, 1, 4), Y, E);
  If E <> 0 Then Exit;
  Val(Copy(S, 5, 2), M, E);
  If E <> 0 Then Exit;
  Val(Copy(S, 7, 2), D, E);
  If E <> 0 Then Exit;
  If ValidDate(Y, M, D) Then StoD := JulDay(Y, M, D);
End;

{ ---- fichiers ---- }

Function SlashCh : Char;
Begin
{$IFDEF OS2PC}
  SlashCh := '\';
{$ELSE}
  SlashCh := '/';
{$ENDIF}
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  If N = '' Then
  Begin
    FileExists := False;
    Exit;
  End;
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
  If (S <> '') And (S[Length(S)] <> '\') And (S[Length(S)] <> '/') And (S[Length(S)] <> ':') Then
    S := S + SlashCh;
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

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  S := NameOf(S);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K - 1);
  BaseName := S;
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

{ ajoute l'extension par defaut si le nom n'en a pas }
Function DefExt(S, E : String) : String;
Begin
  S := Trim(S);
  If (S <> '') And (ExtOf(S) = '') And (S[Length(S)] <> '.') Then S := S + E;
  If (S <> '') And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
  DefExt := S;
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := S;
End;

Function CurDrive : String;
Var S : String;
Begin
  S := CurDir;
  If (Length(S) >= 2) And (S[2] = ':') Then CurDrive := UpStr(Copy(S, 1, 2)) Else CurDrive := 'C:';
End;

{ repertoire de SET DEFAULT, avec sa barre finale ; une unite seule (C:)
  donne son repertoire courant (C:\DBASE\), car la recherche de fichiers
  ne comprend pas les noms relatifs a une unite }
Function DefDir : String;
Var S : String;
Begin
  S := SetDefault;
  If (Length(S) = 2) And (S[2] = ':') Then
  Begin
    { l'unite courante : son repertoire courant ; une autre : sa racine
      si son repertoire courant n'est pas connu }
    If UpStr(S) = CurDrive Then
    Begin
      { noms relatifs au repertoire courant }
      DefDir := '';
      Exit;
    End
    Else
    Begin
      GetDir(Ord(UpCase(S[1])) - 64, S);
      If (IOResult <> 0) Or (Length(S) < 3) Or (UpCase(S[1]) <> UpCase(SetDefault[1])) Then S := SetDefault + '\';
    End;
  End;
  DefDir := AddSlash(S);
End;

{ nom d'un fichier a creer : SET DEFAULT s'il n'a pas d'unite ni de
  repertoire }
Function DefPath(S : String) : String;
Begin
  S := Trim(S);
  If (SetDefault <> '') And (Pos(':', S) = 0) And (Pos('\', S) = 0) And (Pos('/', S) = 0) Then S := DefDir + S;
  DefPath := S;
End;

{ nom d'un fichier a lire : tel quel, puis SET DEFAULT, puis SET PATH }
Function FindPath(S : String) : String;
Var P, Q : String; K : LongInt;
Begin
  S := Trim(S);
  FindPath := S;
  If FileExists(S) Then Exit;
  If (Pos(':', S) > 0) Or (Pos('\', S) > 0) Or (Pos('/', S) > 0) Then Exit;
  If SetDefault <> '' Then
    If FileExists(DefDir + S) Then
    Begin
      FindPath := DefDir + S;
      Exit;
    End;
  P := SetPath;
  While P <> '' Do
  Begin
    K := Pos(';', P);
    If K = 0 Then K := Pos(',', P);
    If K = 0 Then
    Begin
      Q := P;
      P := '';
    End
    Else
    Begin
      Q := Copy(P, 1, K - 1);
      Delete(P, 1, K);
    End;
    Q := Trim(Q);
    If (Q <> '') And FileExists(AddSlash(Q) + S) Then
    Begin
      FindPath := AddSlash(Q) + S;
      Exit;
    End;
  End;
End;

{ nom montre par dBASE : C:CLIENTS.DBF }
Function ShowName(S : String) : String;
Var D : String;
Begin
  S := UpStr(S);
  D := '';
  If (Length(S) >= 2) And (S[2] = ':') Then D := Copy(S, 1, 2) Else D := CurDrive;
  ShowName := D + NameOf(S);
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

Function FileLen(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileLen := -1;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  R := IOResult;
  FileMode := 2;
  If R <> 0 Then Exit;
  FileLen := FileSize(F);
  Close(F);
End;

Function CopyFileTo(Src, Dst : String) : Boolean;
Var F, G : File; Buf : Array[0..8191] Of Byte; N, W : LongInt; Ok : Boolean;
Begin
  CopyFileTo := False;
  Assign(F, Src);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Assign(G, Dst);
  Rewrite(G, 1);
  If IOResult <> 0 Then
  Begin
    Close(F);
    Exit;
  End;
  Ok := True;
  Repeat
    BlockRead(F, Buf, SizeOf(Buf), N);
    If IOResult <> 0 Then
    Begin
      Ok := False;
      N := 0;
    End;
    If N > 0 Then
    Begin
      BlockWrite(G, Buf, N, W);
      If (IOResult <> 0) Or (W <> N) Then
      Begin
        Ok := False;
        N := 0;
      End;
    End;
  Until N = 0;
  Close(F);
  Close(G);
  CopyFileTo := Ok And (IOResult = 0);
End;

Function EraseFile(N : String) : Boolean;
Var F : File;
Begin
  Assign(F, N);
  Erase(F);
  EraseFile := IOResult = 0;
End;

Function RenameFile(A, B : String) : Boolean;
Var F : File;
Begin
  Assign(F, A);
  Rename(F, B);
  RenameFile := IOResult = 0;
End;

{ ---- fichiers texte en memoire (programmes, .FMT, editeur) ---- }

Var
  TL : Array[0..3999] Of PStr;   { lignes du texte en cours }
  NTL : LongInt;

Procedure TLClear;
Var K : LongInt;
Begin
  For K := 0 To NTL - 1 Do
    If TL[K] <> Nil Then
    Begin
      FreeMem(TL[K], Length(TL[K]^) + 1);
      TL[K] := Nil;
    End;
  NTL := 0;
End;

Function NewStr(S : String) : PStr;
Var P : PStr;
Begin
  GetMem(P, Length(S) + 1);
  Move(S, P^, Length(S) + 1);
  NewStr := P;
End;

Procedure DisposeStr(Var P : PStr);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 1);
  P := Nil;
End;

Procedure TLAdd(S : String);
Begin
  If NTL > High(TL) Then Exit;
  TL[NTL] := NewStr(S);
  Inc(NTL);
End;

Procedure TLSet(K : LongInt; S : String);
Begin
  If (K < 0) Or (K >= NTL) Then Exit;
  DisposeStr(TL[K]);
  TL[K] := NewStr(S);
End;

Function TLGet(K : LongInt) : String;
Begin
  If (K < 0) Or (K >= NTL) Or (TL[K] = Nil) Then TLGet := '' Else TLGet := TL[K]^;
End;

Procedure TLInsert(K : LongInt; S : String);
Var J : LongInt;
Begin
  If NTL > High(TL) Then Exit;
  If K > NTL Then K := NTL;
  For J := NTL DownTo K + 1 Do TL[J] := TL[J - 1];
  TL[K] := NewStr(S);
  Inc(NTL);
End;

Procedure TLDelete(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NTL) Then Exit;
  DisposeStr(TL[K]);
  For J := K To NTL - 2 Do TL[J] := TL[J + 1];
  TL[NTL - 1] := Nil;
  Dec(NTL);
End;

{ lit un fichier texte (lignes de 255 caracteres au plus ; tabulations
  remplacees par des espaces) }
Function TLLoad(N : String) : Boolean;
Var F : File; Buf : Array[0..4095] Of Byte; Got, K : LongInt; S : String; LastCR : Boolean;
Begin
  TLLoad := False;
  TLClear;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  S := '';
  LastCR := False;
  Repeat
    BlockRead(F, Buf, SizeOf(Buf), Got);
    If IOResult <> 0 Then Got := 0;
    For K := 0 To Got - 1 Do
    Begin
      Case Buf[K] Of
        13 :
          Begin
            TLAdd(S);
            S := '';
            LastCR := True;
          End;
        10 :
          Begin
            If Not LastCR Then
            Begin
              TLAdd(S);
              S := '';
            End;
            LastCR := False;
          End;
        26 : LastCR := False;
        9 :
          Begin
            Repeat
              If Length(S) < 255 Then S := S + ' ';
            Until (Length(S) Mod 8 = 0) Or (Length(S) >= 255);
            LastCR := False;
          End;
      Else
        Begin
          If Length(S) < 255 Then S := S + Chr(Buf[K]);
          LastCR := False;
        End;
      End;
    End;
  Until Got = 0;
  If S <> '' Then TLAdd(S);
  Close(F);
  TLLoad := True;
End;

Function TLSave(N : String) : Boolean;
Var F : File; K, W : LongInt; S : String; Ok : Boolean;
Begin
  TLSave := False;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  Ok := True;
  For K := 0 To NTL - 1 Do
  Begin
    S := TLGet(K) + #13#10;
    BlockWrite(F, S[1], Length(S), W);
    If (IOResult <> 0) Or (W <> Length(S)) Then Ok := False;
  End;
  S := #26;
  BlockWrite(F, S[1], 1, W);
  Close(F);
  TLSave := Ok And (IOResult = 0);
End;

{ ==================================================================== }
{ Partie 3 - Ecran, clavier et souris (VIOCALLS, KBDCALLS, MOUCALLS,   }
{            console de PMVIOP dans une fenetre OS/2)                  }
{ ==================================================================== }

Var
  ScrH : LongInt;
  Scr, Old : Array[0..MaxScrH * ScrW - 1] Of Word;
  CurOn, InsMode : Boolean;
  CurX, CurY : LongInt;
  OldCurX, OldCurY, OldCurShape : LongInt;
  ParkX, ParkY : LongInt;
  KI : Array[0..15] Of Byte;
  MouH, MySes, Hcon, HconT, ConMouAtt, ConKbd : LongInt;
  MouB1, MouX, MouY : LongInt;
  KeyQ : Array[0..MaxKeyQ - 1] Of LongInt;
  KeyQH, KeyQT : LongInt;
  LastShift : LongInt;
  EmptyReads : LongInt;
  { console (zone de defilement du point d'invite) }
  ConX, ConY, ConTop : LongInt;
  ConLines : LongInt;          { lignes ecrites depuis la derniere pause }
  ConPause : Boolean;          { DISPLAY ALL : pause a chaque ecran plein }
  { capture de la sortie (essais) }
  CapOn : Boolean;
  CapText : String;
  CapLines : Array[0..199] Of PStr;
  NCap : LongInt;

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

Function ScrCh(X, Y : LongInt) : Char;
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then ScrCh := Chr(Scr[Y * ScrW + X] And 255)
  Else ScrCh := ' ';
End;

Procedure Invalidate;
Var K : LongInt;
Begin
  For K := 0 To MaxScrH * ScrW - 1 Do Old[K] := $FFFF;
  OldCurShape := -1; OldCurX := -1; OldCurY := -1;
End;

{ cadre simple ou double }
Procedure Frame(X1, Y1, X2, Y2 : LongInt; Dbl : Boolean; A : LongInt);
Var X, Y : LongInt; H, V : Char;
Begin
  If Dbl Then
  Begin
    H := #205; V := #186;
    PutC(X1, Y1, #201, A); PutC(X2, Y1, #187, A); PutC(X1, Y2, #200, A); PutC(X2, Y2, #188, A);
  End
  Else
  Begin
    H := #196; V := #179;
    PutC(X1, Y1, #218, A); PutC(X2, Y1, #191, A); PutC(X1, Y2, #192, A); PutC(X2, Y2, #217, A);
  End;
  For X := X1 + 1 To X2 - 1 Do
  Begin
    PutC(X, Y1, H, A);
    PutC(X, Y2, H, A);
  End;
  For Y := Y1 + 1 To Y2 - 1 Do
  Begin
    PutC(X1, Y, V, A);
    PutC(X2, Y, V, A);
  End;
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
Procedure Flush;
{$IFDEF OS2PC}
Var Y, X, X0, X1, I, Gap, Shape : LongInt; Ci : Array[0..3] Of Word; Hid : Boolean;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  If TestMode Or ConsoleOut Or LineMode Then Exit;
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
      1 : Begin Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0; End;
    Else
      Begin Ci[0] := 8; Ci[1] := 15; Ci[2] := 1; Ci[3] := 0; End;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    OldCurShape := Shape;
  End;
  If CurOn And ((CurX <> OldCurX) Or (CurY <> OldCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    OldCurX := CurX; OldCurY := CurY;
  End;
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

Procedure QClear;
Begin
  KeyQH := 0; KeyQT := 0;
End;

{ frappe d'un texte (essais, touches de fonction) : ~ ou ; = Entree }
Procedure QText(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If S[K] = '~' Then QKey(kEnter) Else QKey(Ord(S[K]));
End;

{$IFDEF OS2PC}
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

Procedure MouseClick(X, Y : LongInt);
Begin
  MouX := X; MouY := Y;
  QKey(kMouse);
End;

Procedure PollMouse;
Var Ev : Array[0..11] Of Byte; Wt, Fs, R, C, B1, N : LongInt;
Begin
  If TestMode Or ConsoleOut Or LineMode Then Exit;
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
      If (Fs And 4) <> 0 Then MouseClick(C, R);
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
      If (B1 = 1) And (MouB1 = 0) Then MouseClick(C, R);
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

Procedure ClockTick; Forward;

{ touche suivante (attente) ; en mode essai, une file vide rend Echap }
Function RawKey : LongInt;
Var K, N : LongInt;
Begin
  If Not QEmpty Then
  Begin
    RawKey := QPop;
    EmptyReads := 0;
    Exit;
  End;
  If TestMode Or ConsoleOut Or LineMode Then
  Begin
    Inc(EmptyReads);
    If EmptyReads > 500 Then Quit := True;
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
    If N Mod 25 = 0 Then
    Begin
      ClockTick;
      Flush;
    End;
    Dummy := DosSleep(10);
  Until False;
{$ELSE}
  K := 0; N := 0;
  RawKey := kEsc;
{$ENDIF}
End;

{ touche disponible sans attente (INKEY(), Echap pendant LIST) }
Function KeyWaiting(Var K : LongInt) : Boolean;
Begin
  KeyWaiting := False;
  If Not QEmpty Then
  Begin
    K := QPop;
    KeyWaiting := True;
    Exit;
  End;
  If TestMode Or ConsoleOut Or LineMode Then Exit;
{$IFDEF OS2PC}
  KeyWaiting := PollKey(K);
{$ENDIF}
End;

Function GetKey : LongInt;
Var K : LongInt;
Begin
  Flush;
  K := RawKey;
  If K = kIns Then InsMode := Not InsMode;
  LastKeyCode := K;
  GetKey := K;
End;

{ code INKEY() de dBASE pour une touche }
Function InkeyCode(K : LongInt) : LongInt;
Begin
  If K < 256 Then InkeyCode := K
  Else Case K Of
    kUp : InkeyCode := 5; kDown : InkeyCode := 24; kLeft : InkeyCode := 19; kRight : InkeyCode := 4;
    kHome : InkeyCode := 1; kEnd : InkeyCode := 6; kPgUp : InkeyCode := 18; kPgDn : InkeyCode := 3;
    kIns : InkeyCode := 22; kDel : InkeyCode := 7; kCtLeft : InkeyCode := 26; kCtRight : InkeyCode := 2;
    kCtEnd : InkeyCode := 23; kCtHome : InkeyCode := 29; kCtPgUp : InkeyCode := 31; kCtPgDn : InkeyCode := 30;
    kF1 : InkeyCode := 28; kF2 : InkeyCode := -1; kF3 : InkeyCode := -2; kF4 : InkeyCode := -3;
    kF5 : InkeyCode := -4; kF6 : InkeyCode := -5; kF7 : InkeyCode := -6; kF8 : InkeyCode := -7;
    kF9 : InkeyCode := -8; kF10 : InkeyCode := -9;
  Else
    InkeyCode := 0;
  End;
End;

{ ---- couleurs (SET COLOR TO standard, enhanced, border) ---- }

Function ColorCode(S : String; Var A : LongInt) : Boolean;
Var P, Fg, Bg : LongInt; F, B : String; Bright, Blink : Boolean;
  Function One(T : String; Var C : LongInt) : Boolean;
  Begin
    One := True;
    T := UpStr(Trim(T));
    If T = '' Then C := 0
    Else If T = 'N' Then C := 0 Else If T = 'B' Then C := 1 Else If T = 'G' Then C := 2
    Else If T = 'BG' Then C := 3 Else If T = 'GB' Then C := 3 Else If T = 'R' Then C := 4
    Else If (T = 'RB') Or (T = 'BR') Then C := 5 Else If (T = 'GR') Or (T = 'RG') Then C := 6
    Else If T = 'W' Then C := 7 Else If T = 'X' Then C := 0 Else If T = 'U' Then C := 1
    Else If T = 'I' Then C := 7 Else One := False;
  End;
Begin
  ColorCode := False;
  S := UpStr(Trim(S));
  Bright := Pos('+', S) > 0;
  Blink := Pos('*', S) > 0;
  While Pos('+', S) > 0 Do Delete(S, Pos('+', S), 1);
  While Pos('*', S) > 0 Do Delete(S, Pos('*', S), 1);
  P := Pos('/', S);
  If P = 0 Then
  Begin
    F := S; B := 'N';
  End
  Else
  Begin
    F := Copy(S, 1, P - 1); B := Copy(S, P + 1, 255);
  End;
  If Not One(F, Fg) Then Exit;
  If Not One(B, Bg) Then Exit;
  If S = 'I' Then
  Begin
    Fg := 0; Bg := 7;
  End;
  If Bright Then Fg := Fg Or 8;
  If Blink Then Bg := Bg Or 8;
  A := (Bg Shl 4) Or Fg;
  ColorCode := True;
End;

{ ---- lignes du bas : etat, navigation, message ---- }

Function StatRow : LongInt;
Begin
  StatRow := ScrH - 3;
End;

Function NavRow : LongInt;
Begin
  NavRow := ScrH - 2;
End;

Function MsgRow : LongInt;
Begin
  MsgRow := ScrH - 1;
End;

{ derniere ligne de la zone de defilement }
Function ConBot : LongInt;
Begin
  If InAssist Then ConBot := ScrH - 5
  Else If SetStatus Then ConBot := ScrH - 4 Else ConBot := ScrH - 1;
End;

Var
  StatMode : String[16];       { Command Line, ASSIST, EDIT, BROWSE... }
  StatInfo : String[20];       { ex. Field: 1/3 }

Function CapsOn : Boolean;
Begin
  CapsOn := (LastShift And $40) <> 0;
End;

Procedure DrawStatus;
Var S, F, R : String; A : LongInt;
Begin
  If Not SetStatus Then Exit;
  A := $70;
  F := '';
  R := '';
  If Area[Cur].Used Then
  Begin
    F := UpStr(BaseName(Area[Cur].FileName));
    If Area[Cur].RecNo > Area[Cur].RecCount Then
    Begin
      If Area[Cur].RecCount = 0 Then R := Tx('Enr : Aucun', 'Rec: None')
      Else R := Tx('Enr : FDF/', 'Rec: EOF/') + IStr(Area[Cur].RecCount);
    End
    Else R := Tx('Enr : ', 'Rec: ') + IStr(Area[Cur].RecNo) + '/' + IStr(Area[Cur].RecCount);
  End;
  If StatInfo <> '' Then R := StatInfo;
  S := ' ' + PadR(StatMode, 13) + #186 + '<' + CurDrive + '>' + #186 + PadR(F, 16) + #186 + PadR(R, 20) + #186 + Spaces(10) + #186;
  If InsMode Then S := S + 'Ins ' Else S := S + '    ';
  If CapsOn Then S := S + Tx('Maj', 'Caps');
  FillR(0, StatRow, ScrW - 1, StatRow, ' ', A);
  PutS(0, StatRow, Copy(S, 1, 80), A);
End;

Procedure SetNav(S : String);
Begin
  FillR(0, NavRow, ScrW - 1, NavRow, ' ', AtNorm);
  PutS(0, NavRow, PadC(S, 80), AtNorm);
End;

Procedure SetMsg(S : String);
Begin
  FillR(0, MsgRow, ScrW - 1, MsgRow, ' ', AtNorm);
  PutS(0, MsgRow, PadC(S, 80), AtNorm);
End;

Procedure DrawBottom(Nav, Msg : String);
Begin
  If Not SetStatus Then Exit;
  DrawStatus;
  SetNav(Nav);
  SetMsg(Msg);
End;

{ ---- console : sortie defilante du point d'invite ---- }

Procedure ConScroll;
Var Y : LongInt;
Begin
  For Y := ConTop To ConBot - 1 Do
    Move(Scr[(Y + 1) * ScrW], Scr[Y * ScrW], ScrW * 2);
  FillR(0, ConBot, ScrW - 1, ConBot, ' ', AtNorm);
End;

Procedure ConClear;
Begin
  FillR(0, ConTop, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0;
  ConY := ConTop;
  ConLines := 0;
End;

Procedure ConPauseCheck; Forward;

Procedure ConNL;
Begin
  ConX := 0;
  If ConY < ConBot Then Inc(ConY) Else ConScroll;
  Inc(ConLines);
  If ConPause Then ConPauseCheck;
End;

Procedure ConPut(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    If ConX >= ScrW Then ConNL;
    PutC(ConX, ConY, S[K], AtNorm);
    Inc(ConX);
  End;
End;

Procedure ConPauseCheck;
Var K : LongInt;
Begin
  If ConLines < ConBot - ConTop Then Exit;
  ConLines := 0;
  If TestMode Or LineMode Then Exit;
  ConPut(Tx('Appuyez sur une touche pour continuer...', 'Press any key to continue...'));
  K := GetKey;
  If K = kEsc Then Interrupted := True;
  ConX := 0;
  FillR(0, ConY, ScrW - 1, ConY, ' ', AtNorm);
End;

{ ---- capture (essais) ---- }

Procedure CapPut(S : String);
Begin
  If Length(CapText) + Length(S) <= 255 Then CapText := CapText + S
  Else CapText := Copy(CapText + S, 1, 255);
End;

Procedure CapNL;
Begin
  If NCap <= High(CapLines) Then
  Begin
    CapLines[NCap] := NewStr(RTrim(CapText));
    Inc(NCap);
  End;
  CapText := '';
End;

Procedure CapReset;
Var K : LongInt;
Begin
  For K := 0 To NCap - 1 Do DisposeStr(CapLines[K]);
  NCap := 0;
  CapText := '';
End;

Function CapLine(K : LongInt) : String;
Begin
  If (K >= 0) And (K < NCap) Then CapLine := CapLines[K]^
  Else If K = NCap Then CapLine := RTrim(CapText)
  Else CapLine := '';
End;

{ ---- petites boites ---- }

Var
  BoxDepth : LongInt;
  BoxStack : Array[0..3] Of Array[0..MaxScrH * ScrW - 1] Of Word;

Procedure SaveScreen;
Begin
  If BoxDepth <= 3 Then Move(Scr, BoxStack[BoxDepth], SizeOf(Scr));
  Inc(BoxDepth);
End;

Procedure RestoreScreen;
Begin
  If BoxDepth > 0 Then Dec(BoxDepth);
  If BoxDepth <= 3 Then Move(BoxStack[BoxDepth], Scr, SizeOf(Scr));
End;

{ message dans une boite, attend une touche }
Procedure MsgBox(S : String);
Var W, X : LongInt;
Begin
  If TestMode Or LineMode Then
  Begin
    If LineMode Then WriteLn(S);
    Exit;
  End;
  SaveScreen;
  W := Length(S) + 4;
  If W < 30 Then W := 30;
  If W > 78 Then W := 78;
  X := (80 - W) Div 2;
  FillR(X, 10, X + W - 1, 13, ' ', $4F);
  Frame(X, 10, X + W - 1, 13, True, $4F);
  PutS(X + 2, 11, Copy(S, 1, W - 4), $4F);
  PutS(X + 2, 12, Copy(Tx('Appuyez sur une touche...', 'Press any key...'), 1, W - 4), $4E);
  CurOn := False;
  Dummy := GetKey;
  RestoreScreen;
End;

{ question Oui/Non a une ligne (Y/N ou O/N) }
Function AskYN(Y : LongInt; Q : String; Def : Boolean) : Boolean;
Var K : LongInt; C : Char; Save : Array[0..79] Of Word;
Begin
  AskYN := Def;
  If TestMode Or LineMode Then Exit;
  Move(Scr[Y * ScrW], Save, ScrW * 2);
  FillR(0, Y, ScrW - 1, Y, ' ', AtNorm);
  PutS(0, Y, Q, AtNorm);
  CurX := Length(Q); CurY := Y; CurOn := True;
  Repeat
    K := GetKey;
    C := UpA(Chr(K And 255));
    If K = kEsc Then
    Begin
      AskYN := False;
      Break;
    End;
    If (C = 'Y') Or (C = 'O') Then
    Begin
      AskYN := True;
      Break;
    End;
    If C = 'N' Then
    Begin
      AskYN := False;
      Break;
    End;
    If K = kEnter Then Break;
  Until False;
  CurOn := False;
  Move(Save, Scr[Y * ScrW], ScrW * 2);
End;

{ ---- liste a choisir (fichiers, champs, operateurs) ---- }

Var
  LItem : Array[0..MaxList - 1] Of String[60];
  NLItem : LongInt;

Procedure LClear;
Begin
  NLItem := 0;
End;

Procedure LAdd(S : String);
Begin
  If NLItem < MaxList Then
  Begin
    LItem[NLItem] := S;
    Inc(NLItem);
  End;
End;

{ boite de liste en X, Y (H lignes visibles) ; rend l'indice choisi ou -1 }
Function ListBox(X, Y, W, H : LongInt; Title : String; Sel : LongInt) : LongInt;
Var Top, K, R : LongInt; Done : Boolean; T : String;
Begin
  ListBox := -1;
  If NLItem = 0 Then Exit;
  If H > NLItem Then H := NLItem;
  If X + W + 1 > 79 Then X := 79 - W - 1;
  If X < 0 Then X := 0;
  If Y + H + 1 > ScrH - 4 Then Y := ScrH - 4 - H - 1;
  If Y < 1 Then Y := 1;
  If Sel < 0 Then Sel := 0;
  If Sel >= NLItem Then Sel := NLItem - 1;
  Top := 0;
  Done := False;
  SaveScreen;
  CurOn := False;
  Repeat
    If Sel < Top Then Top := Sel;
    If Sel >= Top + H Then Top := Sel - H + 1;
    FillR(X, Y, X + W + 1, Y + H + 1, ' ', AtNorm);
    Frame(X, Y, X + W + 1, Y + H + 1, True, AtNorm);
    If Title <> '' Then PutS(X + 2, Y, ' ' + Copy(Title, 1, W - 2) + ' ', AtNorm);
    For K := 0 To H - 1 Do
      If Top + K < NLItem Then
      Begin
        If Top + K = Sel Then PutS(X + 1, Y + 1 + K, PadR(LItem[Top + K], W), $70)
        Else PutS(X + 1, Y + 1 + K, PadR(LItem[Top + K], W), AtNorm);
      End;
    If NLItem > H Then
    Begin
      If Top > 0 Then PutC(X + W + 1, Y + 1, #24, AtNorm);
      If Top + H < NLItem Then PutC(X + W + 1, Y + H, #25, AtNorm);
    End;
    K := GetKey;
    Case K Of
      kUp : If Sel > 0 Then Dec(Sel) Else Sel := NLItem - 1;
      kDown : If Sel < NLItem - 1 Then Inc(Sel) Else Sel := 0;
      kPgUp : Sel := MaxI(0, Sel - H);
      kPgDn : Sel := MinI(NLItem - 1, Sel + H);
      kHome : Sel := 0;
      kEnd : Sel := NLItem - 1;
      kEnter :
        Begin
          ListBox := Sel;
          Done := True;
        End;
      kEsc, kLeft, kRight :
        Begin
          If K = kEsc Then ListBox := -1 Else ListBox := -2 - (K Shr 8);
          Done := True;
        End;
      kMouse :
        If (MouX > X) And (MouX <= X + W) And (MouY > Y) And (MouY <= Y + H) And (Top + MouY - Y - 1 < NLItem) Then
        Begin
          Sel := Top + MouY - Y - 1;
          ListBox := Sel;
          Done := True;
        End
        Else
        Begin
          ListBox := -1;
          Done := True;
        End;
    Else
      If (K > 32) And (K < 256) Then
      Begin
        R := Sel;
        For K := 1 To NLItem Do
        Begin
          R := (R + 1) Mod NLItem;
          T := Trim(LItem[R]);
          If (T <> '') And (UpA(T[1]) = UpA(Chr(LastKeyCode))) Then
          Begin
            Sel := R;
            Break;
          End;
        End;
      End;
    End;
  Until Done Or Quit;
  RestoreScreen;
End;

{ ==================================================================== }
{ Partie 4 - Saisie : ligne de texte, gabarits PICTURE, champ GET      }
{ ==================================================================== }

Const
  kAuto = $30000;              { champ rempli jusqu'au bout (SET CONFIRM OFF) }

{ ligne de texte de longueur variable (point d'invite, ACCEPT, questions) ;
  rend la touche de sortie }
Function LineEdit(X, Y, W : LongInt; Var S : String; MaxLen, Attr : LongInt) : LongInt;
Var P, Off, K, I : LongInt; Done : Boolean; Shown : String;
Begin
  P := Length(S) + 1;
  Off := 0;
  Done := False;
  LineEdit := kEnter;
  Repeat
    If P > MaxLen + 1 Then P := MaxLen + 1;
    If P - Off > W Then Off := P - W;
    If P - Off < 1 Then Off := P - 1;
    If Off < 0 Then Off := 0;
    Shown := PadR(Copy(S, Off + 1, W), W);
    PutS(X, Y, Shown, Attr);
    CurX := X + P - Off - 1; CurY := Y; CurOn := True;
    K := GetKey;
    Case K Of
      kLeft, kCtS : If P > 1 Then Dec(P);
      kRight, kCtD : If P <= Length(S) Then Inc(P);
      kHome, kCtA :
        If K = kHome Then P := 1
        Else
        Begin
          While (P > 1) And (S[P - 1] = ' ') Do Dec(P);
          While (P > 1) And (S[P - 1] <> ' ') Do Dec(P);
        End;
      kEnd, kCtF :
        If K = kEnd Then P := Length(S) + 1
        Else
        Begin
          While (P <= Length(S)) And (S[P] <> ' ') Do Inc(P);
          While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
        End;
      kCtLeft :
        Begin
          While (P > 1) And (S[P - 1] = ' ') Do Dec(P);
          While (P > 1) And (S[P - 1] <> ' ') Do Dec(P);
        End;
      kCtRight :
        Begin
          While (P <= Length(S)) And (S[P] <> ' ') Do Inc(P);
          While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
        End;
      kBS :
        If P > 1 Then
        Begin
          Delete(S, P - 1, 1);
          Dec(P);
        End;
      kDel, kCtG : If P <= Length(S) Then Delete(S, P, 1);
      kCtY : Begin S := ''; P := 1; End;
      kCtT :
        Begin
          I := P;
          While (I <= Length(S)) And (S[I] <> ' ') Do Inc(I);
          While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
          Delete(S, P, I - P);
        End;
      kIns, kCtV : ;
      kMouse : ;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        If InsMode Then
        Begin
          If Length(S) < MaxLen Then
          Begin
            Insert(Chr(K), S, P);
            Inc(P);
          End
          Else Beep;
        End
        Else
        Begin
          If P <= Length(S) Then S[P] := Chr(K)
          Else If Length(S) < MaxLen Then S := S + Chr(K);
          If P <= MaxLen Then Inc(P);
        End;
      End
      Else
      Begin
        LineEdit := K;
        Done := True;
      End;
    End;
  Until Done Or Quit;
  If Quit Then LineEdit := kEsc;
  CurOn := False;
End;

{ ---- gabarits PICTURE ---- }

{ separe '@fonctions gabarit' }
Procedure PicSplit(Pic : String; Var Fn, Tpl : String);
Var P : LongInt;
Begin
  Fn := '';
  Tpl := Pic;
  If (Pic <> '') And (Pic[1] = '@') Then
  Begin
    P := Pos(' ', Pic);
    If P = 0 Then
    Begin
      Fn := UpStr(Copy(Pic, 2, 255));
      Tpl := '';
    End
    Else
    Begin
      Fn := UpStr(Copy(Pic, 2, P - 2));
      Tpl := Copy(Pic, P + 1, 255);
    End;
  End;
End;

Function IsTplCh(C : Char) : Boolean;
Begin
  IsTplCh := C In ['9', '#', 'A', 'N', 'X', 'L', 'Y', '!', 'a', 'n', 'x', 'l', 'y'];
End;

{ gabarit de date selon SET DATE / @D / @E }
Function DateTpl(Fn : String) : String;
Var S : String;
Begin
  If SetCentury Then S := '99/99/9999' Else S := '99/99/99';
  If (Pos('E', Fn) = 0) And (Pos('D', Fn) = 0) Then
    Case SetDate Of
      1 : If SetCentury Then S := '9999.99.99' Else S := '99.99.99';
      4 : If SetCentury Then S := '99.99.9999' Else S := '99.99.99';
      5 : If SetCentury Then S := '99-99-9999' Else S := '99-99-99';
    End;
  DateTpl := S;
End;

{ gabarit par defaut d'un type }
Function DefTpl(T : Char; Len, Dec : LongInt; Fn : String) : String;
Begin
  Case T Of
    'N' :
      If Dec > 0 Then DefTpl := Rep('9', Len - Dec - 1) + '.' + Rep('9', Dec)
      Else DefTpl := Rep('9', Len);
    'D' : DefTpl := DateTpl(Fn);
    'L' : DefTpl := 'L';
    'M' : DefTpl := 'XXXX';
  Else
    DefTpl := Rep('X', Len);
  End;
End;

{ nombre mis en forme par un gabarit numerique (9 # , . $ *) }
Function NumByTpl(D : Double; Tpl, Fn : String) : String;
Var NI, ND, K, P, J : LongInt; S, IP, FP, R : String; Neg : Boolean; Fill : Char;
Begin
  NI := 0; ND := 0; P := Pos('.', Tpl);
  For K := 1 To Length(Tpl) Do
    If Tpl[K] In ['9', '#', '$', '*'] Then
    Begin
      If (P = 0) Or (K < P) Then Inc(NI) Else Inc(ND);
    End;
  Neg := D < 0;
  S := FixStr(Abs(D), ND);
  If Pos('.', S) > 0 Then
  Begin
    IP := Copy(S, 1, Pos('.', S) - 1);
    FP := Copy(S, Pos('.', S) + 1, 255);
  End
  Else
  Begin
    IP := S; FP := '';
  End;
  If Neg And (Pos('(', Fn) = 0) And (Pos('X', Fn) = 0) And (Pos('C', Fn) = 0) Then IP := '-' + IP;
  If (IP = '0') And (ND > 0) And (NI > 0) Then IP := '0';
  If Length(IP) > NI Then
  Begin
    NumByTpl := Rep('*', Length(Tpl));
    Exit;
  End;
  { remplit le gabarit de droite a gauche pour la partie entiere }
  R := Tpl;
  If P = 0 Then P := Length(Tpl) + 1;
  J := Length(IP);
  Fill := ' ';
  If Pos('*', Tpl) > 0 Then Fill := '*';
  If Pos('$', Tpl) > 0 Then Fill := '$';
  For K := P - 1 DownTo 1 Do
  Begin
    If Tpl[K] In ['9', '#', '$', '*'] Then
    Begin
      If J >= 1 Then
      Begin
        R[K] := IP[J];
        Dec(J);
      End
      Else R[K] := Fill;
    End
    Else If Tpl[K] = ',' Then
    Begin
      If J >= 1 Then R[K] := ',' Else R[K] := Fill;
    End;
  End;
  J := 1;
  For K := P + 1 To Length(Tpl) Do
    If Tpl[K] In ['9', '#'] Then
    Begin
      If J <= Length(FP) Then R[K] := FP[J] Else R[K] := '0';
      Inc(J);
    End;
  If Neg And (Pos('(', Fn) > 0) Then R := '(' + Copy(R, 2, 255) + ')';
  NumByTpl := R;
End;

{ valeur montree selon PICTURE (TRANSFORM, @ SAY, rapports) }
Function PicFormat(Var V : TVal; Pic : String) : String;
Var Fn, Tpl, S, R : String; K, J : LongInt; HasTpl : Boolean;
Begin
  PicSplit(Pic, Fn, Tpl);
  HasTpl := Tpl <> '';
  Case V.T Of
    'N' :
      Begin
        If HasTpl Then S := NumByTpl(V.N, Tpl, Fn)
        Else
        Begin
          S := NumField(V.N, V.W, V.D);
          If (V.N < 0) And (Pos('(', Fn) > 0) Then S := '(' + Trim(FixStr(-V.N, V.D)) + ')';
        End;
        If (Pos('Z', Fn) > 0) And (V.N = 0) Then S := Spaces(Length(S));
        If Pos('C', Fn) > 0 Then If V.N > 0 Then S := S + ' CR';
        If Pos('X', Fn) > 0 Then If V.N < 0 Then S := S + ' DB';
        If Pos('B', Fn) > 0 Then S := PadR(LTrim(S), Length(S));
        PicFormat := S;
      End;
    'D' :
      Begin
        J := SetDate;
        If Pos('E', Fn) > 0 Then SetDate := 2
        Else If Pos('D', Fn) > 0 Then SetDate := 0;
        PicFormat := DateText(Round(V.N));
        SetDate := J;
      End;
    'L' :
      Begin
        If (Pos('Y', UpStr(Tpl)) > 0) Then
        Begin
          If V.L Then PicFormat := 'Y' Else PicFormat := 'N';
        End
        Else If V.L Then PicFormat := '.T.' Else PicFormat := '.F.';
      End;
  Else
    Begin
      S := V.S;
      If Pos('!', Fn) > 0 Then S := Up850(S);
      If Not HasTpl Then
      Begin
        PicFormat := S;
        Exit;
      End;
      R := '';
      J := 1;
      For K := 1 To Length(Tpl) Do
      Begin
        If IsTplCh(Tpl[K]) Then
        Begin
          If J <= Length(S) Then
          Begin
            If UpA(Tpl[K]) = '!' Then R := R + Up850Ch(S[J]) Else R := R + S[J];
          End
          Else R := R + ' ';
          Inc(J);
        End
        Else
        Begin
          R := R + Tpl[K];
          If Pos('R', Fn) = 0 Then Inc(J);
        End;
      End;
      PicFormat := R;
    End;
  End;
End;

{ texte a editer pour une valeur (longueur du gabarit) }
Function EditText(Var V : TVal; Tpl, Fn : String) : String;
Var S : String;
Begin
  Case V.T Of
    'N' : S := NumByTpl(V.N, Tpl, '');
    'D' :
      Begin
        If V.N <= 0 Then S := Tpl Else S := DateText(Round(V.N));
        If V.N <= 0 Then
        Begin
          S := Tpl;
          While Pos('9', S) > 0 Do S[Pos('9', S)] := ' ';
        End;
      End;
    'L' :
      Begin
        If Pos('Y', UpStr(Tpl)) > 0 Then
        Begin
          If V.L Then S := 'Y' Else S := 'N';
        End
        Else If V.L Then S := 'T' Else S := 'F';
      End;
  Else
    S := PicFormat(V, '@' + Fn + ' ' + Tpl);
  End;
  EditText := PadR(S, Length(Tpl));
End;

{ relit le texte edite ; Faux si invalide (date, nombre) }
Function EditValue(S, Tpl, Fn : String; Var V : TVal) : Boolean;
Var D : Double; J, K : LongInt; T : String;
Begin
  EditValue := True;
  Case V.T Of
    'N' :
      Begin
        T := '';
        For K := 1 To Length(S) Do
          If S[K] In ['0'..'9', '-', '+', '.'] Then T := T + S[K];
        If T = '' Then V.N := 0
        Else If ParseNum(T, D) Then V.N := D
        Else EditValue := False;
      End;
    'D' :
      Begin
        J := SetDate;
        If Pos('E', Fn) > 0 Then SetDate := 2
        Else If Pos('D', Fn) > 0 Then SetDate := 0;
        K := ParseDate(S);
        SetDate := J;
        If K < 0 Then EditValue := False Else V.N := K;
      End;
    'L' :
      Begin
        T := Trim(S) + ' ';
        V.L := UpA(T[1]) In ['T', 'Y', 'O'];
      End;
  Else
    Begin
      If Pos('R', Fn) > 0 Then
      Begin
        T := '';
        For K := 1 To Length(S) Do
          If (K > Length(Tpl)) Or IsTplCh(Tpl[K]) Then T := T + S[K];
        S := T;
      End;
      V.S := PadR(S, Length(V.S));
    End;
  End;
End;

{ un caractere est-il accepte a cette position du gabarit ? }
Function TplAccept(T : Char; C : Char; Var R : Char) : Boolean;
Begin
  TplAccept := True;
  R := C;
  Case UpA(T) Of
    '9' : TplAccept := IsDigit(C) Or (C In ['-', '+', '.', ' ']);
    '#' : TplAccept := IsDigit(C) Or (C In ['-', '+', '.', ' ']);
    'A' : TplAccept := IsAlpha850(C);
    'N' : TplAccept := IsAlpha850(C) Or IsDigit(C);
    'L' :
      Begin
        R := UpA(C);
        TplAccept := R In ['T', 'F', 'Y', 'N', 'O'];
        If R = 'O' Then R := 'T';
        If R = 'Y' Then R := 'T';
        If R = 'N' Then R := 'F';
      End;
    'Y' :
      Begin
        R := UpA(C);
        TplAccept := R In ['Y', 'N', 'O'];
        If R = 'O' Then R := 'Y';
      End;
    '!' : R := Up850Ch(C);
  End;
End;

{ edite un champ GET : S a la longueur du gabarit ; rend la touche de
  sortie (kEnter, kUp, kDown, kPgUp, kPgDn, kEsc, kCtW, kCtEnd, kCtU,
  kF1, kF10, kCtHome, kAuto...) }
Function GetEdit(X, Y : LongInt; Var S : String; Tpl, Fn : String; VT : Char; Attr : LongInt) : LongInt;
Var P, K, J, Dp : LongInt; Done, First : Boolean; R : Char; W : LongInt;
  Function Editable(I : LongInt) : Boolean;
  Begin
    Editable := (I >= 1) And (I <= Length(Tpl)) And (IsTplCh(Tpl[I]) Or ((VT = 'N') And (Tpl[I] In ['$', '*'])));
  End;
  Procedure NextPos;
  Begin
    Repeat
      Inc(P);
    Until (P > W) Or Editable(P);
  End;
  Procedure PrevPos;
  Var Q : LongInt;
  Begin
    Q := P;
    Repeat
      Dec(Q);
    Until (Q < 1) Or Editable(Q);
    If Q >= 1 Then P := Q;
  End;
Begin
  W := Length(Tpl);
  If W = 0 Then
  Begin
    GetEdit := kEnter;
    Exit;
  End;
  S := PadR(S, W);
  P := 1;
  If Not Editable(P) Then NextPos;
  If P > W Then P := 1;
  First := True;
  Done := False;
  GetEdit := kEnter;
  Repeat
    If SetDelimiters Then
    Begin
      PutC(X - 1, Y, SetDelimChars[1], AtNorm);
      PutC(X + W, Y, SetDelimChars[2], AtNorm);
    End;
    PutS(X, Y, S, Attr);
    If P > W Then P := W;
    CurX := X + P - 1; CurY := Y; CurOn := True;
    K := GetKey;
    Case K Of
      kLeft, kCtS : Begin PrevPos; First := False; End;
      kRight, kCtD :
        Begin
          J := P;
          NextPos;
          If P > W Then P := J;
          First := False;
        End;
      kHome :
        Begin
          P := 1;
          If Not Editable(P) Then NextPos;
          First := False;
        End;
      kEnd :
        Begin
          P := W;
          While (P > 1) And (Not Editable(P) Or (S[P] = ' ')) Do Dec(P);
          If (P < W) And Editable(P) And (S[P] <> ' ') Then
          Begin
            J := P;
            NextPos;
            If P > W Then P := J;
          End;
          First := False;
        End;
      kBS :
        Begin
          J := P;
          PrevPos;
          If (P < J) And Editable(P) Then
          Begin
            If (VT = 'C') And (Pos('R', Fn) = 0) And (Pos('9', Tpl) = 0) Then
            Begin
              Delete(S, P, 1);
              Insert(' ', S, W);
              S := Copy(S, 1, W);
            End
            Else S[P] := ' ';
          End;
          First := False;
        End;
      kDel, kCtG :
        Begin
          If Editable(P) Then
          Begin
            If (VT = 'C') And (Pos('9', Tpl) = 0) And (Pos('R', Fn) = 0) Then
            Begin
              Delete(S, P, 1);
              S := PadR(S, W);
            End
            Else S[P] := ' ';
          End;
          First := False;
        End;
      kCtY :
        Begin
          For J := P To W Do If Editable(J) Then S[J] := ' ';
          First := False;
        End;
      kCtT :
        Begin
          J := P;
          While (J <= W) And (S[J] <> ' ') Do
          Begin
            If Editable(J) Then S[J] := ' ';
            Inc(J);
          End;
        End;
      kIns, kCtV : ;
      kEnter, kEsc, kUp, kDown, kPgUp, kPgDn, kCtW, kCtEnd, kCtU, kF1, kF10, kCtHome, kCtPgUp,
      kCtPgDn, kCtE, kCtX, kCtR, kCtC, kTab, kShTab, kMouse, kCtQ, kCtN :
        Begin
          GetEdit := K;
          Done := True;
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        If (VT = 'N') And First And (Chr(K) In ['0'..'9', '-', '+', '.']) Then
        Begin
          For J := 1 To W Do If Editable(J) Then S[J] := ' ';
          P := 1;
          If Not Editable(P) Then NextPos;
        End;
        First := False;
        If (VT = 'N') And (K = Ord('.')) And (Pos('.', Tpl) > 0) Then
        Begin
          { cadre la partie entiere a droite, va apres le point }
          Dp := Pos('.', Tpl);
          J := 0;
          For K := 1 To Dp - 1 Do If S[K] <> ' ' Then Inc(J);
          R := ' ';
          S := PadL(Trim(Copy(S, 1, Dp - 1)), Dp - 1) + Copy(S, Dp, 255);
          P := Dp;
          NextPos;
        End
        Else If Editable(P) And TplAccept(Tpl[P], Chr(K), R) Then
        Begin
          If (Pos('!', Fn) > 0) And (VT = 'C') Then R := Up850Ch(R);
          If InsMode And (VT = 'C') And (Pos('9', Tpl) = 0) And (Pos('R', Fn) = 0) And (Pos('X', UpStr(Tpl)) > 0) Then
          Begin
            Insert(R, S, P);
            S := Copy(S, 1, W);
          End
          Else S[P] := R;
          J := P;
          NextPos;
          If P > W Then
          Begin
            P := J;
            If Not SetConfirm Then
            Begin
              If SetBell Then Beep;
              GetEdit := kAuto;
              Done := True;
            End
            Else Beep;
          End;
        End
        Else Beep;
      End;
    End;
  Until Done Or Quit;
  If Quit Then GetEdit := kEsc;
  CurOn := False;
End;

{ ==================================================================== }
{ Partie 5 - Fichiers .DBF et memos .DBT (format de dBASE III)         }
{ ==================================================================== }
{ Un fichier .DBF ouvert est lu enregistrement par enregistrement : seul
  l'enregistrement en cours est en memoire (Buf). Un enregistrement
  change est ecrit avant tout deplacement (FlushRec) ; l'en-tete (date de
  mise a jour, nombre d'enregistrements) est reecrit a la fermeture. }

Var
  MemoBuf : PBytes;            { texte d'un memo (64 Ko au plus) }
  MemoLen : LongInt;

Const
  MemoMax = 65000;

Procedure IdxBeforeChange(A : LongInt); Forward;
Procedure IdxAfterChange(A : LongInt); Forward;
Procedure IdxAddRec(A : LongInt); Forward;
Procedure Fail(N : LongInt; S : String); Forward;

Function FindField(A : LongInt; N : String) : LongInt;
Var K : LongInt;
Begin
  FindField := 0;
  If (A < 1) Or (A > MaxAreas + 2) Or Not Area[A].Used Then Exit;
  N := UpStr(Trim(N));
  For K := 1 To Area[A].NF Do
    If Area[A].Fld[K].Name = N Then
    Begin
      FindField := K;
      Exit;
    End;
End;

Function WordAt(Var B : Array Of Byte; P : LongInt) : LongInt;
Begin
  WordAt := B[P] Or (B[P + 1] Shl 8);
End;

Function LongAt(Var B : Array Of Byte; P : LongInt) : LongInt;
Begin
  LongAt := B[P] Or (B[P + 1] Shl 8) Or (LongInt(B[P + 2]) Shl 16) Or (LongInt(B[P + 3]) Shl 24);
End;

Procedure SetWord(Var B : Array Of Byte; P, V : LongInt);
Begin
  B[P] := V And 255;
  B[P + 1] := (V Shr 8) And 255;
End;

Procedure SetLong(Var B : Array Of Byte; P, V : LongInt);
Begin
  B[P] := V And 255;
  B[P + 1] := (V Shr 8) And 255;
  B[P + 2] := (V Shr 16) And 255;
  B[P + 3] := (V Shr 24) And 255;
End;

{ texte brut d'un champ }
Function FieldRaw(A, F : LongInt) : String;
Var S : String; L, O : LongInt;
Begin
  L := Area[A].Fld[F].Len;
  If L > 255 Then L := 255;
  O := Area[A].Fld[F].Ofs;
  S[0] := Chr(L);
  Move(Area[A].Buf^[O], S[1], L);
  FieldRaw := S;
End;

Procedure SetFieldRaw(A, F : LongInt; S : String);
Var L : LongInt;
Begin
  L := Area[A].Fld[F].Len;
  S := PadR(S, L);
  If Not Area[A].Dirty Then IdxBeforeChange(A);
  Move(S[1], Area[A].Buf^[Area[A].Fld[F].Ofs], L);
  Area[A].Dirty := True;
End;

Procedure BlankBuf(A : LongInt);
Begin
  FillChar(Area[A].Buf^, Area[A].RecLen, ' ');
End;

{ lecture de l'enregistrement N (au-dela : enregistrement vide, fin de
  fichier) }
Procedure ReadRec(A, N : LongInt);
Var Got : LongInt;
Begin
  With Area[A] Do
  Begin
    RecNo := N;
    Dirty := False;
    OldKeysOk := False;
    If (N < 1) Or (N > RecCount) Then
    Begin
      BlankBuf(A);
      If N > RecCount Then RecNo := RecCount + 1;
      Exit;
    End;
    Seek(AF[A], HdrLen + (N - 1) * RecLen);
    BlockRead(AF[A], Buf^, RecLen, Got);
    If (IOResult <> 0) Or (Got <> RecLen) Then BlankBuf(A);
  End;
End;

Procedure WriteHeader(A : LongInt);
Var B : Array[0..31] Of Byte; Y, M, D : LongInt; W : LongInt;
Begin
  With Area[A] Do
  Begin
    JulToDate(Today, Y, M, D);
    B[0] := Ver;
    B[1] := (Y - 1900) And 255; B[2] := M; B[3] := D;
    Upd[0] := B[1]; Upd[1] := B[2]; Upd[2] := B[3];
    SetLong(B, 4, RecCount);
    Seek(AF[A], 0);
    BlockWrite(AF[A], B, 8, W);
    Dummy := IOResult;
    HdrDirty := False;
  End;
End;

Procedure WriteEofMark(A : LongInt);
Var B : Byte; W : LongInt;
Begin
  With Area[A] Do
  Begin
    Seek(AF[A], HdrLen + RecCount * RecLen);
    B := $1A;
    BlockWrite(AF[A], B, 1, W);
    Dummy := IOResult;
  End;
End;

Procedure WriteRecRaw(A : LongInt);
Var W : LongInt;
Begin
  With Area[A] Do
  Begin
    If (RecNo < 1) Or (RecNo > RecCount) Then Exit;
    Seek(AF[A], HdrLen + (RecNo - 1) * RecLen);
    BlockWrite(AF[A], Buf^, RecLen, W);
    If (IOResult <> 0) Or (W <> RecLen) Then Fail(56, Tx('Disque plein pendant l''', 'Disk full when writing file'));
    HdrDirty := True;
  End;
End;

{ ecrit l'enregistrement change et met les index a jour }
Procedure FlushRec(A : LongInt);
Begin
  If (A < 1) Or (A > MaxAreas + 2) Then Exit;
  If Not Area[A].Used Or Not Area[A].Dirty Then Exit;
  WriteRecRaw(A);
  IdxAfterChange(A);
  Area[A].Dirty := False;
  Area[A].OldKeysOk := False;
End;

{ ---- memos ---- }

Function MemoOpenFile(A : LongInt) : Boolean;
Var B : Array[0..3] Of Byte; Got : LongInt; N : String;
Begin
  MemoOpenFile := False;
  N := ChangeExt(Area[A].FileName, '.DBT');
  If Not FileExists(N) Then
  Begin
    N := ChangeExt(Area[A].FileName, '.dbt');
    If Not FileExists(N) Then Exit;
  End;
  Assign(MF[A], N);
  If Area[A].ReadOnly Then FileMode := 0;
  Reset(MF[A], 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  BlockRead(MF[A], B, 4, Got);
  If (IOResult <> 0) Or (Got < 4) Then Area[A].MemoNext := 1 Else Area[A].MemoNext := LongAt(B, 0);
  If Area[A].MemoNext < 1 Then Area[A].MemoNext := 1;
  Area[A].MemoOpen := True;
  MemoOpenFile := True;
End;

Function CreateDbt(N : String) : Boolean;
Var F : File; B : Array[0..511] Of Byte; W : LongInt;
Begin
  FillChar(B, SizeOf(B), 0);
  SetLong(B, 0, 1);
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    CreateDbt := False;
    Exit;
  End;
  BlockWrite(F, B, 512, W);
  Close(F);
  CreateDbt := IOResult = 0;
End;

{ numero de bloc du memo (champ F de l'enregistrement en cours) }
Function MemoBlock(A, F : LongInt) : LongInt;
Var S : String; N, E : LongInt;
Begin
  S := Trim(FieldRaw(A, F));
  MemoBlock := 0;
  If S = '' Then Exit;
  Val(S, N, E);
  If E = 0 Then MemoBlock := N;
End;

{ lit le memo dans MemoBuf / MemoLen }
Procedure MemoLoad(A, F : LongInt);
Var Blk, Got, K : LongInt; B : Array[0..511] Of Byte; Stop : Boolean;
Begin
  MemoLen := 0;
  If Not Area[A].MemoOpen Then Exit;
  Blk := MemoBlock(A, F);
  If Blk <= 0 Then Exit;
  Seek(MF[A], Blk * 512);
  If IOResult <> 0 Then Exit;
  Stop := False;
  Repeat
    BlockRead(MF[A], B, 512, Got);
    If IOResult <> 0 Then Got := 0;
    If Got = 0 Then Stop := True;
    K := 0;
    While (K < Got) And Not Stop Do
    Begin
      If B[K] = $1A Then Stop := True
      Else If MemoLen < MemoMax Then
      Begin
        MemoBuf^[MemoLen] := B[K];
        Inc(MemoLen);
      End
      Else Stop := True;
      Inc(K);
    End;
  Until Stop;
End;

{ ecrit MemoBuf a la fin du .DBT et le rattache au champ }
Procedure MemoStore(A, F : LongInt);
Var Blk, N, W, Tot : LongInt; B : Array[0..511] Of Byte;
Begin
  If Not Area[A].MemoOpen Then Exit;
  If MemoLen = 0 Then
  Begin
    SetFieldRaw(A, F, Spaces(10));
    Exit;
  End;
  Blk := Area[A].MemoNext;
  Seek(MF[A], Blk * 512);
  BlockWrite(MF[A], MemoBuf^, MemoLen, W);
  B[0] := $1A; B[1] := $1A;
  BlockWrite(MF[A], B, 2, W);
  Tot := MemoLen + 2;
  N := (Tot + 511) Div 512;
  If Tot Mod 512 <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    BlockWrite(MF[A], B, 512 - Tot Mod 512, W);
  End;
  Area[A].MemoNext := Blk + N;
  Seek(MF[A], 0);
  SetLong(B, 0, Area[A].MemoNext);
  BlockWrite(MF[A], B, 4, W);
  Dummy := IOResult;
  SetFieldRaw(A, F, PadL(IStr(Blk), 10));
End;

{ ligne K (0...) du memo coupe a W colonnes (MEMOWIDTH) ; Faux a la fin }
Procedure MemoToLines(W : LongInt);
Var K : LongInt; S : String; C : Byte;
Begin
  TLClear;
  S := '';
  K := 0;
  While K < MemoLen Do
  Begin
    C := MemoBuf^[K];
    If (C = 13) Or (C = $8D) Then
    Begin
      If (C = $8D) And (K + 1 < MemoLen) And (MemoBuf^[K + 1] = 10) Then
      Begin
        { retour doux : la ligne continue }
        If (S <> '') And (S[Length(S)] <> ' ') Then S := S + ' ';
        Inc(K);
      End
      Else
      Begin
        TLAdd(S);
        S := '';
        If (K + 1 < MemoLen) And (MemoBuf^[K + 1] = 10) Then Inc(K);
      End;
    End
    Else If C = 10 Then
    Begin
      TLAdd(S);
      S := '';
    End
    Else
    Begin
      If C = 9 Then S := S + '        ' Else S := S + Chr(C);
      If (W > 0) And (Length(S) > W) Then
      Begin
        { coupe au dernier espace }
        C := Length(S);
        While (C > 1) And (S[C] <> ' ') Do Dec(C);
        If C <= 1 Then C := W;
        TLAdd(RTrim(Copy(S, 1, C)));
        S := LTrim(Copy(S, C + 1, 255));
      End;
    End;
    Inc(K);
  End;
  If S <> '' Then TLAdd(S);
End;

Procedure LinesToMemo;
Var K, J : LongInt; S : String;
Begin
  MemoLen := 0;
  { lignes vides de la fin enlevees }
  While (NTL > 0) And (RTrim(TLGet(NTL - 1)) = '') Do TLDelete(NTL - 1);
  For K := 0 To NTL - 1 Do
  Begin
    S := RTrim(TLGet(K));
    For J := 1 To Length(S) Do
      If MemoLen < MemoMax Then
      Begin
        MemoBuf^[MemoLen] := Ord(S[J]);
        Inc(MemoLen);
      End;
    If MemoLen < MemoMax - 1 Then
    Begin
      MemoBuf^[MemoLen] := 13;
      MemoBuf^[MemoLen + 1] := 10;
      MemoLen := MemoLen + 2;
    End;
  End;
End;

{ ---- ouverture, creation, fermeture ---- }

Procedure CloseIndexes(A : LongInt); Forward;

Procedure CloseArea(A : LongInt);
Begin
  If (A < 1) Or (A > MaxAreas + 2) Then Exit;
  If Not Area[A].Used Then Exit;
  FlushRec(A);
  CloseIndexes(A);
  If (Area[A].HdrDirty) And Not Area[A].ReadOnly Then
  Begin
    WriteHeader(A);
    WriteEofMark(A);
  End;
  Close(AF[A]);
  Dummy := IOResult;
  If Area[A].MemoOpen Then
  Begin
    Close(MF[A]);
    Dummy := IOResult;
  End;
  If Area[A].Buf <> Nil Then FreeMem(Area[A].Buf, Area[A].RecLen + 8);
  Area[A].Buf := Nil;
  Area[A].Used := False;
  Area[A].MemoOpen := False;
  Area[A].NIdx := 0;
  Area[A].Order := 0;
  Area[A].Filter := '';
  Area[A].RelExpr := '';
  Area[A].RelInto := 0;
  Area[A].FmtFile := '';
  Area[A].Alias := '';
  Area[A].LocActive := False;
  Area[A].Found := False;
End;

{ ouvre un .DBF dans la zone A ; '' si tout va bien, sinon le message }
Function OpenDbf(A : LongInt; N : String; RO : Boolean) : String;
Var H : Array[0..31] Of Byte; Got, K, O, NF : LongInt; S : String;
Begin
  OpenDbf := '';
  CloseArea(A);
  Assign(AF[A], N);
  If RO Then FileMode := 0;
  Reset(AF[A], 1);
  FileMode := 2;
  If IOResult <> 0 Then
  Begin
    { lecture seule (CD-ROM) }
    Assign(AF[A], N);
    FileMode := 0;
    Reset(AF[A], 1);
    FileMode := 2;
    If IOResult <> 0 Then
    Begin
      OpenDbf := Tx('Fichier inexistant.', 'File does not exist.');
      Exit;
    End;
    RO := True;
  End;
  BlockRead(AF[A], H, 32, Got);
  If (IOResult <> 0) Or (Got <> 32) Or Not (H[0] In [$03, $83, $02, $F5, $8B, $30, $43, $63, $04, $05]) Then
  Begin
    Close(AF[A]);
    Dummy := IOResult;
    OpenDbf := Tx('Ce n''est pas une base de donn'#130'es dBASE.', 'Not a dBASE database.');
    Exit;
  End;
  With Area[A] Do
  Begin
    Ver := H[0];
    If Ver = $8B Then Ver := $83;
    Upd[0] := H[1]; Upd[1] := H[2]; Upd[2] := H[3];
    RecCount := LongAt(H, 4);
    HdrLen := WordAt(H, 8);
    RecLen := WordAt(H, 10);
    NF := 0;
    O := 1;
    Repeat
      BlockRead(AF[A], H, 32, Got);
      If (IOResult <> 0) Or (Got < 1) Or (H[0] = $0D) Then Break;
      If Got < 32 Then Break;
      Inc(NF);
      If NF > MaxFlds Then
      Begin
        NF := MaxFlds;
        Break;
      End;
      S := '';
      K := 0;
      While (K < 11) And (H[K] <> 0) Do
      Begin
        S := S + Chr(H[K]);
        Inc(K);
      End;
      Fld[NF].Name := UpStr(Trim(S));
      Fld[NF].T := UpA(Chr(H[11]));
      Fld[NF].Len := H[16];
      Fld[NF].Dec := H[17];
      If Fld[NF].T = 'C' Then Fld[NF].Len := H[16] + 256 * H[17];
      If Fld[NF].T = 'C' Then Fld[NF].Dec := 0;
      If Fld[NF].Len > 254 Then Fld[NF].Len := 254;
      Fld[NF].Ofs := O;
      O := O + Fld[NF].Len;
    Until False;
    Area[A].NF := NF;
    If (RecLen < O) Or (RecLen > 32767) Then RecLen := O;
    If HdrLen < 32 + 32 * NF + 1 Then HdrLen := 32 + 32 * NF + 1;
    { nombre d'enregistrements selon la taille du fichier, si l'en-tete ment }
    K := FileSize(AF[A]);
    If (RecLen > 0) And (HdrLen + RecCount * RecLen > K) Then RecCount := (K - HdrLen) Div RecLen;
    If RecCount < 0 Then RecCount := 0;
    GetMem(Buf, RecLen + 8);
    FileName := N;
    Alias := UpStr(Copy(BaseName(N), 1, 10));
    Used := True;
    ReadOnly := RO;
    HasMemo := False;
    For K := 1 To NF Do If Fld[K].T = 'M' Then HasMemo := True;
    MemoOpen := False;
    NIdx := 0;
    Order := 0;
    IPos := -1;
    Filter := '';
    RelExpr := '';
    RelInto := 0;
    FmtFile := '';
    Found := False;
    LocActive := False;
    HdrDirty := False;
    Dirty := False;
    EofF := RecCount = 0;
    BofF := RecCount = 0;
    ReadRec(A, 1);
  End;
  If Area[A].HasMemo Then
    If Not MemoOpenFile(A) Then OpenDbf := Tx('Le fichier .DBT ne peut pas '#136'tre ouvert.', '.DBT file cannot be opened.');
End;

{ descripteurs pour creer une base }
Var
  NewF : Array[1..MaxFlds] Of TField;
  NewNF : LongInt;

Function CreateDbfFile(N : String) : Boolean;
Var F : File; H : Array[0..31] Of Byte; K, W, RL, Y, M, D : LongInt; Memo : Boolean; B : Byte;
Begin
  CreateDbfFile := False;
  RL := 1;
  Memo := False;
  For K := 1 To NewNF Do
  Begin
    RL := RL + NewF[K].Len;
    If NewF[K].T = 'M' Then Memo := True;
  End;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  FillChar(H, SizeOf(H), 0);
  If Memo Then H[0] := $83 Else H[0] := $03;
  JulToDate(Today, Y, M, D);
  H[1] := (Y - 1900) And 255; H[2] := M; H[3] := D;
  SetLong(H, 4, 0);
  SetWord(H, 8, 32 + 32 * NewNF + 1);
  SetWord(H, 10, RL);
  BlockWrite(F, H, 32, W);
  For K := 1 To NewNF Do
  Begin
    FillChar(H, SizeOf(H), 0);
    For W := 1 To Length(NewF[K].Name) Do H[W - 1] := Ord(NewF[K].Name[W]);
    H[11] := Ord(NewF[K].T);
    If (NewF[K].T = 'C') And (NewF[K].Len > 255) Then
    Begin
      H[16] := NewF[K].Len And 255;
      H[17] := NewF[K].Len Shr 8;
    End
    Else
    Begin
      H[16] := NewF[K].Len;
      H[17] := NewF[K].Dec;
    End;
    BlockWrite(F, H, 32, W);
  End;
  B := $0D;
  BlockWrite(F, B, 1, W);
  B := $1A;
  BlockWrite(F, B, 1, W);
  Close(F);
  If IOResult <> 0 Then Exit;
  If Memo Then
    If Not CreateDbt(ChangeExt(N, '.DBT')) Then Exit;
  CreateDbfFile := True;
End;

{ copie la structure de la zone A dans NewF }
Procedure StructOf(A : LongInt);
Var K : LongInt;
Begin
  NewNF := Area[A].NF;
  For K := 1 To NewNF Do NewF[K] := Area[A].Fld[K];
End;

{ ajoute un enregistrement vide a la fin }
Procedure AppendBlankRec(A : LongInt);
Begin
  FlushRec(A);
  With Area[A] Do
  Begin
    Inc(RecCount);
    RecNo := RecCount;
    BlankBuf(A);
    Dirty := False;
    WriteRecRaw(A);
    WriteEofMark(A);
    WriteHeader(A);
    EofF := False;
    BofF := False;
  End;
  IdxAddRec(A);
End;

{ marque d'effacement }
Function RecDeleted(A : LongInt) : Boolean;
Begin
  RecDeleted := Area[A].Used And (Area[A].RecNo <= Area[A].RecCount) And (Area[A].Buf^[0] = Ord('*'));
End;

Procedure SetDeletedMark(A : LongInt; D : Boolean);
Begin
  If Area[A].RecNo > Area[A].RecCount Then Exit;
  If D Then Area[A].Buf^[0] := Ord('*') Else Area[A].Buf^[0] := Ord(' ');
  Area[A].Dirty := True;
End;

{ ==================================================================== }
{ Partie 6 - Valeurs, variables, expressions et fonctions              }
{ ==================================================================== }

Procedure Fail(N : LongInt; S : String);
Begin
  If ErrNo <> 0 Then Exit;
  ErrNo := N;
  ErrMsg := S;
End;

Procedure ErrSyntax;
Begin
  Fail(10, Tx('Erreur de syntaxe.', 'Syntax error.'));
End;

Procedure ErrType;
Begin
  Fail(9, Tx('Types de donn'#130'es incompatibles.', 'Data type mismatch.'));
End;

Procedure ErrNoDb;
Begin
  Fail(52, Tx('Aucune base de donn'#130'es en usage.', 'No database is in USE.'));
End;

Procedure ValC(Var V : TVal; S : String);
Begin
  V.T := 'C'; V.S := S; V.N := 0; V.L := False; V.W := 0; V.D := 0;
End;

Procedure ValN(Var V : TVal; N : Double; W, D : LongInt);
Begin
  V.T := 'N'; V.S := ''; V.N := N; V.L := False; V.W := W; V.D := D;
End;

Procedure ValL(Var V : TVal; B : Boolean);
Begin
  V.T := 'L'; V.S := ''; V.N := 0; V.L := B; V.W := 0; V.D := 0;
End;

Procedure ValD(Var V : TVal; J : LongInt);
Begin
  V.T := 'D'; V.S := ''; V.N := J; V.L := False; V.W := 8; V.D := 0;
End;

{ texte d'un nombre comme dBASE le montre (largeur 10 au moins) }
Function NumText(Var V : TVal) : String;
Var S : String; W : LongInt;
Begin
  S := FixStr(V.N, V.D);
  W := V.W;
  If W <= 0 Then W := 10;
  If (V.W <= 0) And (Length(S) > W) Then W := Length(S);
  If Length(S) > W Then S := Rep('*', W);
  NumText := PadL(S, W);
End;

{ texte d'une valeur pour ? et LIST }
Function ValText(Var V : TVal) : String;
Begin
  Case V.T Of
    'C' : ValText := V.S;
    'N' : ValText := NumText(V);
    'D' : ValText := DateText(Round(V.N));
    'L' : If V.L Then ValText := '.T.' Else ValText := '.F.';
    'M' : ValText := V.S;
  Else
    ValText := '';
  End;
End;

{ ---- champs ---- }

Procedure GetFieldVal(A, F : LongInt; Var V : TVal);
Var S : String; D : Double;
Begin
  S := FieldRaw(A, F);
  Case Area[A].Fld[F].T Of
    'N', 'F' :
      Begin
        If Not ParseNum(Trim(S), D) Then D := 0;
        ValN(V, D, Area[A].Fld[F].Len, Area[A].Fld[F].Dec);
      End;
    'D' : ValD(V, StoD(S));
    'L' : ValL(V, (S <> '') And (S[1] In ['T', 't', 'Y', 'y']));
    'M' :
      Begin
        ValC(V, '');
        V.T := 'M';
        If MemoBlock(A, F) > 0 Then V.S := 'Memo' Else V.S := 'memo';
      End;
  Else
    ValC(V, S);
  End;
End;

Procedure SetFieldVal(A, F : LongInt; Var V : TVal);
Var S : String; K : LongInt; T : Char;
Begin
  T := Area[A].Fld[F].T;
  If Area[A].RecNo > Area[A].RecCount Then Exit;
  If Area[A].ReadOnly Then
  Begin
    Fail(111, Tx('Ecriture impossible dans un fichier en lecture seule.', 'Cannot write to a read-only file.'));
    Exit;
  End;
  Case T Of
    'C' :
      If V.T <> 'C' Then ErrType
      Else SetFieldRaw(A, F, V.S);
    'N', 'F' :
      If V.T <> 'N' Then ErrType
      Else
      Begin
        S := NumField(V.N, Area[A].Fld[F].Len, Area[A].Fld[F].Dec);
        If Pos('*', S) > 0 Then Fail(39, Tx('D'#130'passement num'#130'rique (donn'#130'es perdues).', 'Numeric overflow (data was lost).'));
        SetFieldRaw(A, F, S);
      End;
    'D' :
      If V.T <> 'D' Then ErrType
      Else SetFieldRaw(A, F, DtoS(Round(V.N)));
    'L' :
      If V.T <> 'L' Then ErrType
      Else If V.L Then SetFieldRaw(A, F, 'T') Else SetFieldRaw(A, F, 'F');
    'M' :
      If V.T <> 'C' Then ErrType
      Else
      Begin
        MemoLen := 0;
        For K := 1 To Length(V.S) Do
        Begin
          MemoBuf^[MemoLen] := Ord(V.S[K]);
          Inc(MemoLen);
        End;
        MemoStore(A, F);
      End;
  End;
End;

{ ---- variables de memoire ---- }

Function FindVar(N : String) : LongInt;
Var K : LongInt;
Begin
  FindVar := -1;
  N := UpStr(Copy(Trim(N), 1, 10));
  For K := NVars - 1 DownTo 0 Do
    If Vars[K].Name = N Then
    Begin
      FindVar := K;
      Exit;
    End;
End;

Function ValidName(N : String) : Boolean;
Var K : LongInt;
Begin
  ValidName := False;
  If (N = '') Or Not (IsLetter(N[1]) Or (N[1] = '_')) Then Exit;
  For K := 2 To Length(N) Do If Not IsIdCh(N[K]) Then Exit;
  ValidName := True;
End;

Function NewVar(N : String) : LongInt;
Begin
  NewVar := -1;
  If NVars >= MaxVars Then
  Begin
    Fail(22, Tx('Plus de place pour les variables.', 'Out of memory variable slots.'));
    Exit;
  End;
  Vars[NVars].Name := UpStr(Copy(N, 1, 10));
  ValL(Vars[NVars].V, False);
  Vars[NVars].Level := Level;
  Vars[NVars].Pub := False;
  NewVar := NVars;
  Inc(NVars);
End;

Procedure StoreVar(N : String; Var V : TVal);
Var K : LongInt;
Begin
  N := UpStr(Trim(N));
  If (Length(N) > 3) And (Copy(N, 1, 3) = 'M->') Then Delete(N, 1, 3);
  If Not ValidName(N) Then
  Begin
    ErrSyntax;
    Exit;
  End;
  K := FindVar(N);
  If K < 0 Then K := NewVar(N);
  If K < 0 Then Exit;
  Vars[K].V := V;
  If V.T = 'M' Then Vars[K].V.T := 'C';
End;

Procedure DelVar(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NVars) Then Exit;
  For J := K To NVars - 2 Do Vars[J] := Vars[J + 1];
  Dec(NVars);
End;

{ fin d'un programme de niveau L : ses variables privees disparaissent }
Procedure ReleaseLevel(L : LongInt);
Var K : LongInt;
Begin
  K := NVars - 1;
  While K >= 0 Do
  Begin
    If (Vars[K].Level >= L) And Not Vars[K].Pub Then DelVar(K);
    Dec(K);
  End;
End;

{ ---- zones et alias ---- }

Function AreaByName(S : String) : LongInt;
Var K, E : LongInt;
Begin
  AreaByName := 0;
  S := UpStr(Trim(S));
  If S = '' Then Exit;
  If (Length(S) = 1) And (S[1] >= 'A') And (S[1] <= 'J') Then
  Begin
    AreaByName := Ord(S[1]) - 64;
    Exit;
  End;
  Val(S, K, E);
  If (E = 0) And (K >= 1) And (K <= MaxAreas) Then
  Begin
    AreaByName := K;
    Exit;
  End;
  For K := 1 To MaxAreas Do
    If Area[K].Used And (Area[K].Alias = S) Then
    Begin
      AreaByName := K;
      Exit;
    End;
End;

{ ---- analyse et evaluation des expressions ---- }

Var
  XS : String;                 { expression en cours }
  XP : LongInt;                { position }
  XDepth : LongInt;

Procedure EvalOr(Var V : TVal); Forward;
Procedure CallFunc(N : String; Var V : TVal); Forward;

Procedure XSkip;
Begin
  While (XP <= Length(XS)) And (XS[XP] = ' ') Do Inc(XP);
End;

Function XCh : Char;
Begin
  XSkip;
  If XP <= Length(XS) Then XCh := XS[XP] Else XCh := #0;
End;

{ operateur a points (.AND. .OR. .NOT.) a la position courante }
Function XDotOp(Op : String) : Boolean;
Begin
  XSkip;
  XDotOp := False;
  If UpStr(Copy(XS, XP, Length(Op))) = Op Then
  Begin
    XP := XP + Length(Op);
    XDotOp := True;
  End;
End;

Function XName : String;
Var S : String;
Begin
  XSkip;
  S := '';
  While (XP <= Length(XS)) And IsIdCh(XS[XP]) Do
  Begin
    S := S + XS[XP];
    Inc(XP);
  End;
  XName := UpStr(S);
End;

Function MemoTextOf(A, F : LongInt) : String;
Var S : String; K : LongInt;
Begin
  MemoLoad(A, F);
  S := '';
  For K := 0 To MemoLen - 1 Do
    If Length(S) < 254 Then
    Begin
      If MemoBuf^[K] = 13 Then S := S + ' '
      Else If MemoBuf^[K] <> 10 Then S := S + Chr(MemoBuf^[K]);
    End;
  MemoTextOf := S;
End;

{ nom simple : champ de la zone (prioritaire), puis variable }
Procedure NameValue(N : String; Var V : TVal);
Var F, K : LongInt;
Begin
  F := 0;
  If Area[Cur].Used Then F := FindField(Cur, N);
  If F > 0 Then
  Begin
    GetFieldVal(Cur, F, V);
    If V.T = 'M' Then V.S := MemoTextOf(Cur, F);
    Exit;
  End;
  K := FindVar(N);
  If K >= 0 Then
  Begin
    V := Vars[K].V;
    Exit;
  End;
  ValL(V, False);
  V.T := 'U';
  Fail(12, Tx('Variable inconnue.', 'Variable not found.'));
End;

Procedure EvalPrimary(Var V : TVal);
Var C, Q : Char; S, N : String; D : Double; Nd, A, F, P0 : LongInt;
Begin
  ValL(V, False);
  If ErrNo <> 0 Then Exit;
  C := XCh;
  Case C Of
    '(' :
      Begin
        Inc(XP);
        EvalOr(V);
        If XCh <> ')' Then ErrSyntax Else Inc(XP);
      End;
    '''', '"', '[' :
      Begin
        If C = '[' Then Q := ']' Else Q := C;
        Inc(XP);
        S := '';
        While (XP <= Length(XS)) And (XS[XP] <> Q) Do
        Begin
          S := S + XS[XP];
          Inc(XP);
        End;
        If XP > Length(XS) Then Fail(35, Tx('Cha'#140'ne non termin'#130'e.', 'Unterminated string.'))
        Else Inc(XP);
        ValC(V, S);
      End;
    '0'..'9', '.' :
      Begin
        If C = '.' Then
        Begin
          S := UpStr(Copy(XS, XP, 3));
          If (S = '.T.') Or (S = '.Y.') Then
          Begin
            XP := XP + 3;
            ValL(V, True);
            Exit;
          End;
          If (S = '.F.') Or (S = '.N.') Then
          Begin
            XP := XP + 3;
            ValL(V, False);
            Exit;
          End;
        End;
        S := '';
        While (XP <= Length(XS)) And (IsDigit(XS[XP]) Or (XS[XP] = '.')) Do
        Begin
          { un point suivi d'une lettre est un operateur (.AND.) }
          If (XS[XP] = '.') And (XP < Length(XS)) And IsLetter(XS[XP + 1]) Then Break;
          S := S + XS[XP];
          Inc(XP);
        End;
        If (XP <= Length(XS)) And (UpA(XS[XP]) = 'E') And (XP < Length(XS)) And
           (IsDigit(XS[XP + 1]) Or (((XS[XP + 1] = '-') Or (XS[XP + 1] = '+')) And (XP + 1 < Length(XS)) And IsDigit(XS[XP + 2]))) Then
        Begin
          S := S + 'E';
          Inc(XP);
          S := S + XS[XP];
          Inc(XP);
          While (XP <= Length(XS)) And IsDigit(XS[XP]) Do
          Begin
            S := S + XS[XP];
            Inc(XP);
          End;
        End;
        If Not ParseNumD(S, D, Nd) Then ErrSyntax
        Else ValN(V, D, 0, Nd);
      End;
    '&' :
      Begin
        { macro restee dans l'expression : variable caractere evaluee }
        Inc(XP);
        N := XName;
        F := FindVar(N);
        If (F < 0) Or (Vars[F].V.T <> 'C') Then
        Begin
          Fail(12, Tx('Variable inconnue.', 'Variable not found.'));
          Exit;
        End;
        If (XP <= Length(XS)) And (XS[XP] = '.') Then Inc(XP);
        S := XS; P0 := XP;
        XS := Vars[F].V.S; XP := 1;
        Inc(XDepth);
        If XDepth < 20 Then EvalOr(V) Else ErrSyntax;
        Dec(XDepth);
        XS := S; XP := P0;
      End;
  Else
    If IsLetter(C) Or (C = '_') Then
    Begin
      N := XName;
      XSkip;
      If (XP <= Length(XS)) And (XS[XP] = '(') Then
      Begin
        Inc(XP);
        CallFunc(N, V);
        Exit;
      End;
      If Copy(XS, XP, 2) = '->' Then
      Begin
        XP := XP + 2;
        S := XName;
        If N = 'M' Then
        Begin
          F := FindVar(S);
          If F < 0 Then Fail(12, Tx('Variable inconnue.', 'Variable not found.'))
          Else V := Vars[F].V;
          Exit;
        End;
        A := AreaByName(N);
        If (A = 0) Or Not Area[A].Used Then
        Begin
          Fail(13, Tx('ALIAS introuvable.', 'ALIAS not found.'));
          Exit;
        End;
        F := FindField(A, S);
        If F = 0 Then
        Begin
          Fail(12, Tx('Variable inconnue.', 'Variable not found.'));
          Exit;
        End;
        GetFieldVal(A, F, V);
        Exit;
      End;
      NameValue(N, V);
    End
    Else ErrSyntax;
  End;
End;

Procedure EvalUnary(Var V : TVal);
Var C : Char;
Begin
  C := XCh;
  If (C = '-') Or (C = '+') Then
  Begin
    Inc(XP);
    EvalUnary(V);
    If ErrNo <> 0 Then Exit;
    If V.T <> 'N' Then
    Begin
      ErrType;
      Exit;
    End;
    If C = '-' Then V.N := -V.N;
  End
  Else EvalPrimary(V);
End;

Procedure CheckNum(Var V : TVal);
Begin
  If (ErrNo = 0) And (V.T = 'N') And Not IsFinite(V.N) Then
  Begin
    Fail(39, Tx('D'#130'passement num'#130'rique.', 'Numeric overflow.'));
    V.N := 0;
  End;
End;

Procedure EvalPow(Var V : TVal);
Var W : TVal;
Begin
  EvalUnary(V);
  While ErrNo = 0 Do
  Begin
    XSkip;
    If Copy(XS, XP, 2) = '**' Then XP := XP + 2
    Else If (XP <= Length(XS)) And (XS[XP] = '^') Then Inc(XP)
    Else Break;
    EvalUnary(W);
    If ErrNo <> 0 Then Exit;
    If (V.T <> 'N') Or (W.T <> 'N') Then
    Begin
      ErrType;
      Exit;
    End;
    If V.N = 0 Then V.N := 0
    Else If V.N > 0 Then V.N := Exp(W.N * Ln(V.N))
    Else If Frac(W.N) = 0 Then
    Begin
      V.N := Exp(W.N * Ln(-V.N));
      If Odd(Round(W.N)) Then V.N := -V.N;
    End
    Else
    Begin
      Fail(11, Tx('Argument de fonction invalide.', 'Invalid function argument.'));
      Exit;
    End;
    V.D := SetDecimals;
    V.W := 0;
    CheckNum(V);
  End;
End;

Procedure EvalMul(Var V : TVal);
Var W : TVal; Op : Char;
Begin
  EvalPow(V);
  While ErrNo = 0 Do
  Begin
    Op := XCh;
    If (Op <> '*') And (Op <> '/') And (Op <> '%') Then Break;
    If Copy(XS, XP, 2) = '**' Then Break;
    Inc(XP);
    EvalPow(W);
    If ErrNo <> 0 Then Exit;
    If (V.T <> 'N') Or (W.T <> 'N') Then
    Begin
      ErrType;
      Exit;
    End;
    Case Op Of
      '*' :
        Begin
          V.N := V.N * W.N;
          V.D := V.D + W.D;
          If V.D > 15 Then V.D := 15;
        End;
      '/' :
        Begin
          If W.N = 0 Then
          Begin
            { comme dBASE : debordement, montre en asterisques }
            V.N := 0;
            Fail(39, Tx('D'#130'passement num'#130'rique (division par z'#130'ro).', 'Numeric overflow (division by zero).'));
            Exit;
          End;
          V.N := V.N / W.N;
          V.D := MaxI(SetDecimals, MaxI(V.D, W.D));
          If SetFixed Then V.D := SetDecimals;
        End;
      '%' :
        Begin
          If W.N = 0 Then V.N := 0 Else V.N := V.N - FloorD(V.N / W.N) * W.N;
          V.D := MaxI(V.D, W.D);
        End;
    End;
    V.W := MaxI(V.W, W.W);
    CheckNum(V);
  End;
End;

Procedure EvalAdd(Var V : TVal);
Var W : TVal; Op : Char; S : String; K : LongInt;
Begin
  EvalMul(V);
  While ErrNo = 0 Do
  Begin
    Op := XCh;
    If (Op <> '+') And (Op <> '-') Then Break;
    If Copy(XS, XP, 2) = '->' Then Break;
    Inc(XP);
    EvalMul(W);
    If ErrNo <> 0 Then Exit;
    If (V.T = 'C') And (W.T = 'C') Then
    Begin
      If Op = '+' Then V.S := Copy(V.S + W.S, 1, 254)
      Else
      Begin
        { - : les blancs de la fin du premier vont a la fin }
        S := RTrim(V.S);
        K := Length(V.S) - Length(S);
        V.S := Copy(S + W.S + Spaces(K), 1, 254);
      End;
    End
    Else If (V.T = 'N') And (W.T = 'N') Then
    Begin
      If Op = '+' Then V.N := V.N + W.N Else V.N := V.N - W.N;
      V.D := MaxI(V.D, W.D);
      V.W := MaxI(V.W, W.W);
      CheckNum(V);
    End
    Else If (V.T = 'D') And (W.T = 'N') Then
    Begin
      If Op = '+' Then V.N := V.N + Int(W.N) Else V.N := V.N - Int(W.N);
    End
    Else If (V.T = 'N') And (W.T = 'D') And (Op = '+') Then
    Begin
      ValD(V, Round(V.N + W.N));
    End
    Else If (V.T = 'D') And (W.T = 'D') And (Op = '-') Then
    Begin
      ValN(V, V.N - W.N, 0, 0);
    End
    Else
    Begin
      ErrType;
      Exit;
    End;
  End;
End;

{ comparaison de deux chaines selon SET EXACT : -1, 0, 1 }
Function CmpStr(A, B : String; ForEq : Boolean) : LongInt;
Begin
  If SetExact Then
  Begin
    A := RTrim(A);
    B := RTrim(B);
  End
  Else If ForEq Or True Then
  Begin
    { sans EXACT, A est coupe a la longueur de B }
    If Length(A) > Length(B) Then A := Copy(A, 1, Length(B));
  End;
  If A < B Then CmpStr := -1 Else If A > B Then CmpStr := 1 Else CmpStr := 0;
End;

Procedure EvalRel(Var V : TVal);
Var W : TVal; Op : String; C : LongInt; R : Boolean;
Begin
  EvalAdd(V);
  If ErrNo <> 0 Then Exit;
  XSkip;
  Op := '';
  If XP <= Length(XS) Then
  Begin
    Op := Copy(XS, XP, 2);
    If (Op = '<=') Or (Op = '>=') Or (Op = '<>') Or (Op = '!=') Or (Op = '==') Then XP := XP + 2
    Else
    Begin
      Op := XS[XP];
      If (Op = '<') Or (Op = '>') Or (Op = '=') Or (Op = '#') Or (Op = '$') Then Inc(XP)
      Else Op := '';
    End;
  End;
  If Op = '' Then Exit;
  EvalAdd(W);
  If ErrNo <> 0 Then Exit;
  If Op = '$' Then
  Begin
    If (V.T <> 'C') Or (W.T <> 'C') Then
    Begin
      ErrType;
      Exit;
    End;
    C := Pos(V.S, W.S);
    If V.S = '' Then C := 0;
    ValL(V, C > 0);
    Exit;
  End;
  If V.T <> W.T Then
  Begin
    ErrType;
    Exit;
  End;
  Case V.T Of
    'C' :
      If Op = '==' Then
      Begin
        If RTrim(V.S) = RTrim(W.S) Then C := 0 Else C := 1;
      End
      Else C := CmpStr(V.S, W.S, (Op = '=') Or (Op = '<>') Or (Op = '#') Or (Op = '!='));
    'N', 'D' : If V.N < W.N Then C := -1 Else If V.N > W.N Then C := 1 Else C := 0;
    'L' : If V.L = W.L Then C := 0 Else If V.L Then C := 1 Else C := -1;
  Else
    Begin
      Fail(34, Tx('Op'#130'ration invalide sur un champ m'#130'mo.', 'Operation with Memo field invalid.'));
      Exit;
    End;
  End;
  If (Op = '=') Or (Op = '==') Then R := C = 0
  Else If (Op = '<>') Or (Op = '#') Or (Op = '!=') Then R := C <> 0
  Else If Op = '<' Then R := C < 0
  Else If Op = '>' Then R := C > 0
  Else If Op = '<=' Then R := C <= 0
  Else R := C >= 0;
  ValL(V, R);
End;

Procedure EvalNot(Var V : TVal);
Begin
  If XDotOp('.NOT.') Then
  Begin
    EvalNot(V);
    If ErrNo <> 0 Then Exit;
    If V.T <> 'L' Then
    Begin
      Fail(37, Tx('Expression non logique.', 'Not a Logical expression.'));
      Exit;
    End;
    V.L := Not V.L;
  End
  Else EvalRel(V);
End;

Procedure EvalAnd(Var V : TVal);
Var W : TVal;
Begin
  EvalNot(V);
  While (ErrNo = 0) And XDotOp('.AND.') Do
  Begin
    EvalNot(W);
    If ErrNo <> 0 Then Exit;
    If (V.T <> 'L') Or (W.T <> 'L') Then
    Begin
      Fail(37, Tx('Expression non logique.', 'Not a Logical expression.'));
      Exit;
    End;
    V.L := V.L And W.L;
  End;
End;

Procedure EvalOr(Var V : TVal);
Var W : TVal;
Begin
  EvalAnd(V);
  While (ErrNo = 0) And XDotOp('.OR.') Do
  Begin
    EvalAnd(W);
    If ErrNo <> 0 Then Exit;
    If (V.T <> 'L') Or (W.T <> 'L') Then
    Begin
      Fail(37, Tx('Expression non logique.', 'Not a Logical expression.'));
      Exit;
    End;
    V.L := V.L Or W.L;
  End;
End;

{ evalue S en entier }
Procedure Eval(S : String; Var V : TVal);
Var SS : String; SP : LongInt;
Begin
  SS := XS; SP := XP;
  XS := S; XP := 1;
  If Trim(S) = '' Then
  Begin
    ErrSyntax;
    ValL(V, False);
  End
  Else
  Begin
    EvalOr(V);
    If ErrNo = 0 Then
    Begin
      XSkip;
      If XP <= Length(XS) Then ErrSyntax;
    End;
  End;
  XS := SS; XP := SP;
End;

Function EvalBool(S : String) : Boolean;
Var V : TVal;
Begin
  EvalBool := False;
  If Trim(S) = '' Then
  Begin
    EvalBool := True;
    Exit;
  End;
  Eval(S, V);
  If ErrNo <> 0 Then Exit;
  If V.T <> 'L' Then
  Begin
    Fail(37, Tx('Expression non logique.', 'Not a Logical expression.'));
    Exit;
  End;
  EvalBool := V.L;
End;

Function EvalNum(S : String; Var N : Double) : Boolean;
Var V : TVal;
Begin
  EvalNum := False;
  Eval(S, V);
  If ErrNo <> 0 Then Exit;
  If V.T <> 'N' Then
  Begin
    Fail(27, Tx('Expression non num'#130'rique.', 'Not a numeric expression.'));
    Exit;
  End;
  N := V.N;
  EvalNum := True;
End;

Function EvalStr(S : String) : String;
Var V : TVal;
Begin
  EvalStr := '';
  Eval(S, V);
  If ErrNo <> 0 Then Exit;
  If V.T <> 'C' Then
  Begin
    Fail(45, Tx('Expression non caract'#138're.', 'Not a Character expression.'));
    Exit;
  End;
  EvalStr := V.S;
End;

{ type d'une expression sans erreur (TYPE()) }
Function TypeOf(S : String) : Char;
Var V : TVal; E : LongInt; M : String;
Begin
  E := ErrNo; M := ErrMsg;
  ErrNo := 0;
  Eval(S, V);
  If ErrNo <> 0 Then TypeOf := 'U' Else TypeOf := V.T;
  ErrNo := E; ErrMsg := M;
End;

{ ---- fonctions ---- }

Var
  FArg : Array[1..8] Of TVal;
  NArgs : LongInt;
  SayRow, SayCol : LongInt;    { ROW(), COL() }
  PRow, PCol : LongInt;        { PROW(), PCOL() }
  ReadKeyCode : LongInt;

Function CurRecNo : LongInt;
Begin
  If Area[Cur].Used Then CurRecNo := Area[Cur].RecNo Else CurRecNo := 0;
End;

Function ArgN(K : LongInt; Var N : Double) : Boolean;
Begin
  ArgN := False;
  If (K > NArgs) Or (FArg[K].T <> 'N') Then
  Begin
    Fail(11, Tx('Argument de fonction invalide.', 'Invalid function argument.'));
    Exit;
  End;
  N := FArg[K].N;
  ArgN := True;
End;

Function ArgI(K : LongInt) : LongInt;
Var N : Double;
Begin
  ArgI := 0;
  If ArgN(K, N) Then
  Begin
    If N > 2000000000 Then N := 2000000000;
    If N < -2000000000 Then N := -2000000000;
    ArgI := Trunc(N);
  End;
End;

Function ArgS(K : LongInt) : String;
Begin
  ArgS := '';
  If (K > NArgs) Or (FArg[K].T <> 'C') Then
  Begin
    Fail(11, Tx('Argument de fonction invalide.', 'Invalid function argument.'));
    Exit;
  End;
  ArgS := FArg[K].S;
End;

Function ArgD(K : LongInt) : LongInt;
Begin
  ArgD := 0;
  If (K > NArgs) Or (FArg[K].T <> 'D') Then
  Begin
    Fail(11, Tx('Argument de fonction invalide.', 'Invalid function argument.'));
    Exit;
  End;
  ArgD := Round(FArg[K].N);
End;

Procedure IdxKeyText(I : LongInt; Var S : String); Forward;
Function IndexName(A, K : LongInt) : String; Forward;
{ premiere lettre en majuscule (CDOW, CMONTH) }
Function Cap1(S : String) : String;
Begin
  If S <> '' Then S[1] := Up850Ch(S[1]);
  Cap1 := S;
End;

Function KbdInkey : LongInt; Forward;

Procedure CallFunc(N : String; Var V : TVal);
Var K, I, J, Y, M, D, NA : LongInt; X : Double; S, T : String; SS : String; SP : LongInt;
  LA : Array[1..8] Of TVal;
  Function NeedArgs(Lo, Hi : LongInt) : Boolean;
  Begin
    NeedArgs := (NArgs >= Lo) And (NArgs <= Hi);
    If (NArgs < Lo) Or (NArgs > Hi) Then
      Fail(94, Tx('Nombre de param'#138'tres incorrect.', 'Wrong number of parameters.'));
  End;
Begin
  { arguments }
  NA := 0;
  ValL(V, False);
  If (N = 'TYPE') Then
  Begin
    { TYPE("expr") : evalue le texte }
    EvalOr(V);
    If ErrNo <> 0 Then Exit;
    If XCh <> ')' Then
    Begin
      ErrSyntax;
      Exit;
    End;
    Inc(XP);
    If V.T <> 'C' Then
    Begin
      Fail(11, Tx('Argument de fonction invalide.', 'Invalid function argument.'));
      Exit;
    End;
    SS := XS; SP := XP;
    T := TypeOf(V.S);
    XS := SS; XP := SP;
    ValC(V, T);
    Exit;
  End;
  If XCh <> ')' Then
  Begin
    Repeat
      Inc(NA);
      If NA > 8 Then
      Begin
        ErrSyntax;
        Exit;
      End;
      { les arguments sont gardes dans LA : une fonction imbriquee
        ecraserait FArg }
      EvalOr(V);
      If ErrNo <> 0 Then Exit;
      LA[NA] := V;
      If XCh = ',' Then Inc(XP) Else Break;
    Until False;
  End;
  If XCh <> ')' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  Inc(XP);
  ValL(V, False);
  NArgs := NA;
  For K := 1 To NA Do
  Begin
    FArg[K] := LA[K];
    If FArg[K].T = 'M' Then FArg[K].T := 'C';
  End;
  If N = 'ABS' Then
  Begin
    If NeedArgs(1, 1) And ArgN(1, X) Then ValN(V, Abs(X), FArg[1].W, FArg[1].D);
  End
  Else If N = 'ASC' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      S := ArgS(1);
      If S = '' Then ValN(V, 0, 0, 0) Else ValN(V, Ord(S[1]), 0, 0);
    End;
  End
  Else If N = 'AT' Then
  Begin
    If NeedArgs(2, 2) Then
    Begin
      S := ArgS(1); T := ArgS(2);
      If S = '' Then ValN(V, 0, 0, 0) Else ValN(V, Pos(S, T), 0, 0);
    End;
  End
  Else If N = 'BOF' Then ValL(V, Area[Cur].Used And Area[Cur].BofF)
  Else If N = 'EOF' Then ValL(V, Area[Cur].Used And Area[Cur].EofF)
  Else If (N = 'CDOW') Or (N = 'DOW') Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ArgD(1);
      If ErrNo <> 0 Then Exit;
      If K <= 0 Then
      Begin
        If N = 'DOW' Then ValN(V, 0, 0, 0) Else ValC(V, '');
      End
      Else
      Begin
        I := (K + 1) Mod 7 + 1;
        If N = 'DOW' Then ValN(V, I, 0, 0)
        Else If Fr Then ValC(V, Cap1(DayFr[I])) Else ValC(V, DayEn[I]);
      End;
    End;
  End
  Else If N = 'CHR' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, Chr(ArgI(1) And 255));
  End
  Else If (N = 'CMONTH') Or (N = 'MONTH') Or (N = 'DAY') Or (N = 'YEAR') Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ArgD(1);
      If ErrNo <> 0 Then Exit;
      If K <= 0 Then
      Begin
        Y := 0; M := 0; D := 0;
      End
      Else JulToDate(K, Y, M, D);
      If N = 'CMONTH' Then
      Begin
        If M = 0 Then ValC(V, '') Else If Fr Then ValC(V, Cap1(MonFr[M])) Else ValC(V, MonEn[M]);
      End
      Else If N = 'MONTH' Then ValN(V, M, 0, 0)
      Else If N = 'DAY' Then ValN(V, D, 0, 0)
      Else ValN(V, Y, 0, 0);
    End;
  End
  Else If N = 'COL' Then ValN(V, SayCol, 0, 0)
  Else If N = 'ROW' Then ValN(V, SayRow, 0, 0)
  Else If N = 'PCOL' Then ValN(V, PCol, 0, 0)
  Else If N = 'PROW' Then ValN(V, PRow, 0, 0)
  Else If N = 'CTOD' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ParseDate(ArgS(1));
      If K < 0 Then K := 0;
      ValD(V, K);
    End;
  End
  Else If N = 'DATE' Then ValD(V, Today)
  Else If N = 'TIME' Then ValC(V, TimeStr)
  Else If N = 'DBF' Then
  Begin
    If Area[Cur].Used Then ValC(V, ShowName(Area[Cur].FileName)) Else ValC(V, '');
  End
  Else If N = 'DELETED' Then ValL(V, RecDeleted(Cur))
  Else If N = 'DISKSPACE' Then
  Begin
{$IFDEF OS2PC}
    ValN(V, DiskFree(0), 0, 0);
{$ELSE}
    ValN(V, 1000000.0, 0, 0);
{$ENDIF}
  End
  Else If N = 'DTOC' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, DateText(ArgD(1)));
  End
  Else If N = 'DTOS' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, DtoS(ArgD(1)));
  End
  Else If N = 'ERROR' Then ValN(V, LastErr, 0, 0)
  Else If N = 'MESSAGE' Then ValC(V, LastErrMsg)
  Else If N = 'EXP' Then
  Begin
    If NeedArgs(1, 1) And ArgN(1, X) Then
    Begin
      If X > 700 Then Fail(39, Tx('D'#130'passement num'#130'rique.', 'Numeric overflow.'))
      Else ValN(V, Exp(X), 0, SetDecimals);
    End;
  End
  Else If N = 'LOG' Then
  Begin
    If NeedArgs(1, 1) And ArgN(1, X) Then
    Begin
      If X <= 0 Then Fail(58, Tx('***Erreur d''ex'#130'cution sur LOG() : z'#130'ro ou n'#130'gatif', '***Execution error on LOG() : Zero or negative'))
      Else ValN(V, Ln(X), 0, SetDecimals);
    End;
  End
  Else If N = 'SQRT' Then
  Begin
    If NeedArgs(1, 1) And ArgN(1, X) Then
    Begin
      If X < 0 Then Fail(59, Tx('***Erreur d''ex'#130'cution sur SQRT() : n'#130'gatif', '***Execution error on SQRT() : Negative'))
      Else ValN(V, Sqrt(X), 0, MaxI(SetDecimals, FArg[1].D));
    End;
  End
  Else If N = 'FIELD' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ArgI(1);
      If Area[Cur].Used And (K >= 1) And (K <= Area[Cur].NF) Then ValC(V, Area[Cur].Fld[K].Name)
      Else ValC(V, '');
    End;
  End
  Else If N = 'FILE' Then
  Begin
    If NeedArgs(1, 1) Then ValL(V, FileExists(FindPath(Trim(ArgS(1)))));
  End
  Else If N = 'FKLABEL' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ArgI(1);
      If (K >= 1) And (K <= 9) Then ValC(V, 'F' + IStr(K + 1)) Else ValC(V, '');
    End;
  End
  Else If N = 'FKMAX' Then ValN(V, 9, 0, 0)
  Else If N = 'FOUND' Then ValL(V, Area[Cur].Used And Area[Cur].Found)
  Else If N = 'GETENV' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, GetEnv(UpStr(ArgS(1))));
  End
  Else If (N = 'IIF') Or (N = 'IF') Then
  Begin
    If NeedArgs(3, 3) Then
    Begin
      If FArg[1].T <> 'L' Then Fail(37, Tx('Expression non logique.', 'Not a Logical expression.'))
      Else If FArg[1].L Then V := FArg[2] Else V := FArg[3];
    End;
  End
  Else If N = 'INKEY' Then ValN(V, KbdInkey, 0, 0)
  Else If N = 'READKEY' Then ValN(V, ReadKeyCode, 0, 0)
  Else If N = 'INT' Then
  Begin
    If NeedArgs(1, 1) And ArgN(1, X) Then ValN(V, Int(X), FArg[1].W, 0);
  End
  Else If (N = 'ISALPHA') Or (N = 'ISLOWER') Or (N = 'ISUPPER') Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      S := ArgS(1);
      If S = '' Then ValL(V, False)
      Else If N = 'ISALPHA' Then ValL(V, IsAlpha850(S[1]))
      Else If N = 'ISLOWER' Then ValL(V, IsAlpha850(S[1]) And (Up850Ch(S[1]) <> S[1]))
      Else ValL(V, IsAlpha850(S[1]) And (Lo850Ch(S[1]) <> S[1]));
    End;
  End
  Else If N = 'ISCOLOR' Then ValL(V, True)
  Else If N = 'LEFT' Then
  Begin
    If NeedArgs(2, 2) Then ValC(V, Copy(ArgS(1), 1, MaxI(0, ArgI(2))));
  End
  Else If N = 'RIGHT' Then
  Begin
    If NeedArgs(2, 2) Then
    Begin
      S := ArgS(1);
      K := ArgI(2);
      If K < 0 Then K := 0;
      If K > Length(S) Then K := Length(S);
      ValC(V, Copy(S, Length(S) - K + 1, K));
    End;
  End
  Else If N = 'LEN' Then
  Begin
    If NeedArgs(1, 1) Then ValN(V, Length(ArgS(1)), 0, 0);
  End
  Else If (N = 'LOWER') Or (N = 'UPPER') Then
  Begin
    If NeedArgs(1, 1) Then
      If N = 'LOWER' Then ValC(V, Lo850(ArgS(1))) Else ValC(V, Up850(ArgS(1)));
  End
  Else If N = 'LTRIM' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, LTrim(ArgS(1)));
  End
  Else If (N = 'RTRIM') Or (N = 'TRIM') Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, RTrim(ArgS(1)));
  End
  Else If N = 'LUPDATE' Then
  Begin
    If Area[Cur].Used Then ValD(V, JulDay(1900 + Area[Cur].Upd[0], Area[Cur].Upd[1], Area[Cur].Upd[2]))
    Else ValD(V, 0);
  End
  Else If (N = 'MAX') Or (N = 'MIN') Then
  Begin
    If NeedArgs(2, 2) Then
    Begin
      If (FArg[1].T <> FArg[2].T) Or Not (FArg[1].T In ['N', 'D']) Then ErrType
      Else
      Begin
        If ((N = 'MAX') And (FArg[1].N >= FArg[2].N)) Or ((N = 'MIN') And (FArg[1].N <= FArg[2].N)) Then V := FArg[1]
        Else V := FArg[2];
        If V.T = 'N' Then V.D := MaxI(FArg[1].D, FArg[2].D);
      End;
    End;
  End
  Else If N = 'MOD' Then
  Begin
    If NeedArgs(2, 2) And ArgN(1, X) Then
    Begin
      If FArg[2].T <> 'N' Then ErrType
      Else If FArg[2].N = 0 Then ValN(V, X, 0, FArg[1].D)
      Else ValN(V, X - FloorD(X / FArg[2].N) * FArg[2].N, 0, MaxI(FArg[1].D, FArg[2].D));
    End;
  End
  Else If N = 'NDX' Then
  Begin
    If NeedArgs(1, 1) Then ValC(V, IndexName(Cur, ArgI(1)));
  End
  Else If N = 'OS' Then ValC(V, 'OS/2')
  Else If N = 'VERSION' Then ValC(V, ProgName + ' ' + Version)
  Else If N = 'RECCOUNT' Then
  Begin
    If Area[Cur].Used Then ValN(V, Area[Cur].RecCount, 0, 0) Else ValN(V, 0, 0, 0);
  End
  Else If N = 'RECNO' Then ValN(V, CurRecNo, 0, 0)
  Else If N = 'RECSIZE' Then
  Begin
    If Area[Cur].Used Then ValN(V, Area[Cur].RecLen, 0, 0) Else ValN(V, 0, 0, 0);
  End
  Else If N = 'REPLICATE' Then
  Begin
    If NeedArgs(2, 2) Then
    Begin
      S := ArgS(1);
      K := ArgI(2);
      T := '';
      If Length(S) * K > 254 Then Fail(62, Tx('***Erreur d''ex'#130'cution sur REPLICATE() : cha'#140'ne trop longue', '***Execution error on REPLICATE() : String too large'))
      Else For I := 1 To K Do T := T + S;
      ValC(V, T);
    End;
  End
  Else If N = 'ROUND' Then
  Begin
    If NeedArgs(2, 2) And ArgN(1, X) Then
    Begin
      K := ArgI(2);
      ValN(V, RoundTo(X, K), FArg[1].W, MaxI(0, K));
    End;
  End
  Else If N = 'SPACE' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      K := ArgI(1);
      If K > 254 Then Fail(61, Tx('***Erreur d''ex'#130'cution sur SPACE() : trop grand', '***Execution error on SPACE() : Too large'))
      Else ValC(V, Spaces(K));
    End;
  End
  Else If N = 'STR' Then
  Begin
    If NeedArgs(1, 3) And ArgN(1, X) Then
    Begin
      J := 10; K := 0;
      If NArgs >= 2 Then J := ArgI(2);
      If NArgs >= 3 Then K := ArgI(3);
      If J < 1 Then J := 1;
      If J > 254 Then J := 254;
      If K < 0 Then K := 0;
      If K > J - 1 Then K := MaxI(0, J - 2);
      ValC(V, NumField(X, J, K));
    End;
  End
  Else If N = 'STUFF' Then
  Begin
    If NeedArgs(4, 4) Then
    Begin
      S := ArgS(1); I := ArgI(2); J := ArgI(3); T := ArgS(4);
      If I < 1 Then I := 1;
      If J < 0 Then J := 0;
      If I > Length(S) + 1 Then I := Length(S) + 1;
      Delete(S, I, J);
      Insert(T, S, I);
      ValC(V, Copy(S, 1, 254));
    End;
  End
  Else If N = 'SUBSTR' Then
  Begin
    If NeedArgs(2, 3) Then
    Begin
      S := ArgS(1); I := ArgI(2);
      If NArgs = 3 Then J := ArgI(3) Else J := 255;
      If I < 1 Then I := 1;
      If J < 0 Then J := 0;
      ValC(V, Copy(S, I, J));
    End;
  End
  Else If N = 'TRANSFORM' Then
  Begin
    If NeedArgs(2, 2) Then
    Begin
      V := FArg[1];
      ValC(V, PicFormat(FArg[1], ArgS(2)));
    End;
  End
  Else If N = 'VAL' Then
  Begin
    If NeedArgs(1, 1) Then
    Begin
      X := ValPrefix(ArgS(1), K);
      ValN(V, X, 0, MaxI(K, SetDecimals));
    End;
  End
  Else Fail(31, Tx('Nom de fonction invalide.', 'Invalid function name.'));
End;

{ ---- macros : &nom et &nom. remplaces par le contenu de la variable ---- }

Function MacroExpand(S : String) : String;
Var P, Q, K : LongInt; N, O : String;
Begin
  O := '';
  P := 1;
  While P <= Length(S) Do
  Begin
    If S[P] = '&' Then
    Begin
      { && : commentaire jusqu'a la fin de la ligne }
      If (P < Length(S)) And (S[P + 1] = '&') Then
      Begin
        O := O + Copy(S, P, 255);
        Break;
      End;
      Q := P + 1;
      N := '';
      While (Q <= Length(S)) And IsIdCh(S[Q]) Do
      Begin
        N := N + S[Q];
        Inc(Q);
      End;
      K := -1;
      If N <> '' Then K := FindVar(N);
      If (K >= 0) And (Vars[K].V.T = 'C') Then
      Begin
        If (Q <= Length(S)) And (S[Q] = '.') Then Inc(Q);
        O := O + RTrim(Vars[K].V.S);
        P := Q;
        Continue;
      End;
    End;
    O := O + S[P];
    Inc(P);
  End;
  MacroExpand := Copy(O, 1, 255);
End;

{ ==================================================================== }
{ Partie 7 - Index .NDX (B-arbre de dBASE III) et deplacements          }
{ ==================================================================== }
{ Un index ouvert est lu en entier en memoire : cles triees (puis
  numeros d'enregistrement) ; il est reecrit en entier (B-arbre construit
  de bas en haut, pages de 512 octets) a la fermeture s'il a change. }

Type
  TKey = Array[0..103] Of Byte;

Var
  OldKey : Array[1..MaxAreas + 2, 1..MaxAreaIdx] Of TKey;
  KB, KB2 : TKey;

Function IndexName(A, K : LongInt) : String;
Begin
  IndexName := '';
  If (A < 1) Or (A > MaxAreas) Or Not Area[A].Used Then Exit;
  If (K < 1) Or (K > Area[A].NIdx) Then Exit;
  IndexName := ShowName(Ix[Area[A].Idx[K]].FileName);
End;

{ cle de l'enregistrement en cours pour l'index I }
Procedure KeyOf(I : LongInt; Var K : TKey);
Var V : TVal; Sv, J : LongInt; D : Double;
Begin
  FillChar(K, SizeOf(K), 0);
  Sv := Cur;
  Cur := Ix[I].Area;
  Eval(Ix[I].Expr, V);
  Cur := Sv;
  If Ix[I].KeyType = 0 Then
  Begin
    If V.T = 'D' Then V.S := DtoS(Round(V.N))
    Else If V.T = 'N' Then V.S := FixStr(V.N, 0)
    Else If V.T <> 'C' Then V.S := '';
    For J := 0 To Ix[I].KeyLen - 1 Do
      If J < Length(V.S) Then K[J] := Ord(V.S[J + 1]) Else K[J] := 32;
  End
  Else
  Begin
    If (V.T = 'N') Or (V.T = 'D') Then D := V.N Else D := 0;
    Move(D, K, 8);
  End;
End;

Procedure IdxKeyText(I : LongInt; Var S : String);
Begin
  S := Ix[I].Expr;
End;

Function KeyAt(I, P : LongInt) : LongInt;
Begin
  KeyAt := P * Ix[I].KeyLen;
End;

{ compare la cle K (L octets au plus pour un caractere) a l'entree P }
Function KeyCmp(I : LongInt; Var K : TKey; P, L : LongInt) : LongInt;
Var J, O : LongInt; A, B : Double;
Begin
  O := P * Ix[I].KeyLen;
  If Ix[I].KeyType = 0 Then
  Begin
    If (L <= 0) Or (L > Ix[I].KeyLen) Then L := Ix[I].KeyLen;
    For J := 0 To L - 1 Do
      If K[J] <> Ix[I].Keys^[O + J] Then
      Begin
        If K[J] < Ix[I].Keys^[O + J] Then KeyCmp := -1 Else KeyCmp := 1;
        Exit;
      End;
    KeyCmp := 0;
  End
  Else
  Begin
    Move(K, A, 8);
    Move(Ix[I].Keys^[O], B, 8);
    If A < B Then KeyCmp := -1 Else If A > B Then KeyCmp := 1 Else KeyCmp := 0;
  End;
End;

{ premiere entree dont la cle est >= K }
Function IdxLower(I : LongInt; Var K : TKey; L : LongInt) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  Lo := 0; Hi := Ix[I].N;
  While Lo < Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If KeyCmp(I, K, M, L) > 0 Then Lo := M + 1 Else Hi := M;
  End;
  IdxLower := Lo;
End;

{ position de (cle, enregistrement), -1 si absente }
Function IdxFind(I : LongInt; Var K : TKey; R : LongInt) : LongInt;
Var P : LongInt;
Begin
  IdxFind := -1;
  P := IdxLower(I, K, 0);
  While (P < Ix[I].N) And (KeyCmp(I, K, P, 0) = 0) Do
  Begin
    If Ix[I].Recs^[P] = R Then
    Begin
      IdxFind := P;
      Exit;
    End;
    Inc(P);
  End;
End;

{ recherche par numero d'enregistrement seul (cle inconnue) }
Function IdxFindRec(I, R : LongInt) : LongInt;
Var P : LongInt;
Begin
  IdxFindRec := -1;
  For P := 0 To Ix[I].N - 1 Do
    If Ix[I].Recs^[P] = R Then
    Begin
      IdxFindRec := P;
      Exit;
    End;
End;

Procedure IdxGrow(I, Need : LongInt);
Var NK : PBytes; NR : PLongs; C : LongInt;
Begin
  If Need <= Ix[I].Cap Then Exit;
  C := Ix[I].Cap * 2;
  If C < 64 Then C := 64;
  If C < Need Then C := Need;
  GetMem(NK, C * Ix[I].KeyLen + 8);
  GetMem(NR, C * 4 + 8);
  If Ix[I].N > 0 Then
  Begin
    Move(Ix[I].Keys^, NK^, Ix[I].N * Ix[I].KeyLen);
    Move(Ix[I].Recs^, NR^, Ix[I].N * 4);
  End;
  If Ix[I].Cap > 0 Then
  Begin
    FreeMem(Ix[I].Keys, Ix[I].Cap * Ix[I].KeyLen + 8);
    FreeMem(Ix[I].Recs, Ix[I].Cap * 4 + 8);
  End;
  Ix[I].Keys := NK;
  Ix[I].Recs := NR;
  Ix[I].Cap := C;
End;

Procedure IdxInsert(I : LongInt; Var K : TKey; R : LongInt);
Var P, L : LongInt;
Begin
  L := Ix[I].KeyLen;
  P := IdxLower(I, K, 0);
  If Ix[I].Unique And (P < Ix[I].N) And (KeyCmp(I, K, P, 0) = 0) Then Exit;
  While (P < Ix[I].N) And (KeyCmp(I, K, P, 0) = 0) And (Ix[I].Recs^[P] < R) Do Inc(P);
  IdxGrow(I, Ix[I].N + 1);
  If P < Ix[I].N Then
  Begin
    Move(Ix[I].Keys^[P * L], Ix[I].Keys^[(P + 1) * L], (Ix[I].N - P) * L);
    Move(Ix[I].Recs^[P], Ix[I].Recs^[P + 1], (Ix[I].N - P) * 4);
  End;
  Move(K, Ix[I].Keys^[P * L], L);
  Ix[I].Recs^[P] := R;
  Inc(Ix[I].N);
  Ix[I].Dirty := True;
End;

Procedure IdxRemoveAt(I, P : LongInt);
Var L : LongInt;
Begin
  If (P < 0) Or (P >= Ix[I].N) Then Exit;
  L := Ix[I].KeyLen;
  If P < Ix[I].N - 1 Then
  Begin
    Move(Ix[I].Keys^[(P + 1) * L], Ix[I].Keys^[P * L], (Ix[I].N - P - 1) * L);
    Move(Ix[I].Recs^[P + 1], Ix[I].Recs^[P], (Ix[I].N - P - 1) * 4);
  End;
  Dec(Ix[I].N);
  Ix[I].Dirty := True;
End;

Procedure IdxFree(I : LongInt);
Begin
  If Ix[I].Cap > 0 Then
  Begin
    FreeMem(Ix[I].Keys, Ix[I].Cap * Ix[I].KeyLen + 8);
    FreeMem(Ix[I].Recs, Ix[I].Cap * 4 + 8);
  End;
  Ix[I].Cap := 0;
  Ix[I].N := 0;
  Ix[I].Used := False;
End;

{ ---- crochets appeles par les fichiers .DBF ---- }

Procedure IdxBeforeChange(A : LongInt);
Var K : LongInt;
Begin
  If Area[A].NIdx = 0 Then Exit;
  If (Area[A].RecNo < 1) Or (Area[A].RecNo > Area[A].RecCount) Then Exit;
  For K := 1 To Area[A].NIdx Do KeyOf(Area[A].Idx[K], OldKey[A, K]);
  Area[A].OldKeysOk := True;
End;

Procedure IdxAfterChange(A : LongInt);
Var K, I, P, E : LongInt; M : String;
Begin
  If (Area[A].NIdx = 0) Or Not Area[A].OldKeysOk Then Exit;
  E := ErrNo; M := ErrMsg;
  For K := 1 To Area[A].NIdx Do
  Begin
    I := Area[A].Idx[K];
    KeyOf(I, KB);
    If CompareByte(KB, OldKey[A, K], Ix[I].KeyLen) <> 0 Then
    Begin
      P := IdxFind(I, OldKey[A, K], Area[A].RecNo);
      If P < 0 Then P := IdxFindRec(I, Area[A].RecNo);
      If P >= 0 Then IdxRemoveAt(I, P);
      IdxInsert(I, KB, Area[A].RecNo);
    End;
  End;
  Area[A].IPos := -1;
  Area[A].OldKeysOk := False;
  If E <> 0 Then
  Begin
    ErrNo := E; ErrMsg := M;
  End;
End;

Procedure IdxAddRec(A : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Area[A].NIdx Do
  Begin
    KeyOf(Area[A].Idx[K], KB);
    IdxInsert(Area[A].Idx[K], KB, Area[A].RecNo);
  End;
  Area[A].IPos := -1;
End;

{ ---- lecture et ecriture des .NDX ---- }

Var
  NdxF : File;
  Page : Array[0..511] Of Byte;

Function ReadPage(N : LongInt) : Boolean;
Var Got : LongInt;
Begin
  FillChar(Page, SizeOf(Page), 0);
  Seek(NdxF, N * 512);
  BlockRead(NdxF, Page, 512, Got);
  ReadPage := (IOResult = 0) And (Got > 4);
End;

Var
  LoadDepth, LoadPages : LongInt;

{ parcours en ordre du B-arbre a partir de la page N }
Procedure LoadPageRec(I, N, KS : LongInt; Var Ok : Boolean);
Var Cnt, J, O, Child, R : LongInt; Buf : Array[0..511] Of Byte;
Begin
  If Not Ok Then Exit;
  Inc(LoadPages);
  If (LoadDepth > 30) Or (LoadPages > 200000) Then
  Begin
    Ok := False;
    Exit;
  End;
  If Not ReadPage(N) Then
  Begin
    Ok := False;
    Exit;
  End;
  Move(Page, Buf, 512);
  Cnt := LongAt(Buf, 0);
  If (Cnt < 0) Or (4 + Cnt * KS > 512) Then
  Begin
    Ok := False;
    Exit;
  End;
  If (Cnt > 0) And (LongAt(Buf, 4) = 0) Then
  Begin
    { feuille }
    For J := 0 To Cnt - 1 Do
    Begin
      O := 4 + J * KS;
      R := LongAt(Buf, O + 4);
      IdxGrow(I, Ix[I].N + 1);
      Move(Buf[O + 8], Ix[I].Keys^[Ix[I].N * Ix[I].KeyLen], Ix[I].KeyLen);
      Ix[I].Recs^[Ix[I].N] := R;
      Inc(Ix[I].N);
    End;
  End
  Else
  Begin
    { page interieure : Cnt cles et Cnt + 1 pointeurs }
    Inc(LoadDepth);
    For J := 0 To Cnt Do
    Begin
      O := 4 + J * KS;
      If O + 4 > 512 Then Break;
      Child := LongAt(Buf, O);
      If Child > 0 Then LoadPageRec(I, Child, KS, Ok);
      If Not Ok Then Break;
    End;
    Dec(LoadDepth);
  End;
End;

Function FreeIdxSlot : LongInt;
Var K : LongInt;
Begin
  FreeIdxSlot := 0;
  For K := 1 To MaxIdx Do
    If Not Ix[K].Used Then
    Begin
      FreeIdxSlot := K;
      Exit;
    End;
End;

{ ouvre un .NDX pour la zone A ; rend l'indice ou 0 (ErrNo) }
Function LoadNdx(A : LongInt; N : String) : LongInt;
Var I, K, KS : LongInt; Ok : Boolean; S : String;
Begin
  LoadNdx := 0;
  I := FreeIdxSlot;
  If I = 0 Then
  Begin
    Fail(28, Tx('Trop d''index.', 'Too many indices.'));
    Exit;
  End;
  Assign(NdxF, N);
  FileMode := 0;
  Reset(NdxF, 1);
  FileMode := 2;
  If IOResult <> 0 Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If Not ReadPage(0) Then
  Begin
    Close(NdxF);
    Fail(114, Tx('Index endommag'#130'.', 'Index damaged.'));
    Exit;
  End;
  FillChar(Ix[I], SizeOf(Ix[I]), 0);
  Ix[I].FileName := N;
  Ix[I].KeyLen := WordAt(Page, 12);
  Ix[I].KeyType := WordAt(Page, 16);
  KS := LongAt(Page, 18);
  Ix[I].Unique := Page[23] <> 0;
  S := '';
  K := 24;
  While (K < 512) And (Page[K] <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(Page[K]);
    Inc(K);
  End;
  Ix[I].Expr := Trim(S);
  Ix[I].Area := A;
  If (Ix[I].KeyLen < 1) Or (Ix[I].KeyLen > 100) Or (KS < Ix[I].KeyLen + 8) Or (KS > 504) Then
  Begin
    Close(NdxF);
    Fail(114, Tx('Index endommag'#130'.', 'Index damaged.'));
    Exit;
  End;
  If Ix[I].KeyType <> 0 Then Ix[I].KeyLen := 8;
  Ix[I].Used := True;
  Ok := True;
  LoadDepth := 0;
  LoadPages := 0;
  K := LongAt(Page, 0);
  If K > 0 Then LoadPageRec(I, K, KS, Ok);
  Close(NdxF);
  Dummy := IOResult;
  If Not Ok Then
  Begin
    IdxFree(I);
    Fail(114, Tx('Index endommag'#130'.', 'Index damaged.'));
    Exit;
  End;
  Ix[I].Dirty := False;
  LoadNdx := I;
End;

Var
  LvPage, LvNext : PLongs;     { pages d'un niveau et de celui du dessus }
  LvMaxK : PBytes;             { cle maximale de chaque page }
  LvMaxK2 : PBytes;

{ ecrit l'index I dans son fichier (B-arbre construit de bas en haut) }
Function SaveNdx(I : LongInt) : Boolean;
Var KS, KPN, NP, NPages, Cnt, J, K, O, W, L, NN, Grp, Rem, Root, M, G, NP0 : LongInt;
  Buf : Array[0..511] Of Byte; F : File; Ok : Boolean; P : PBytes;
Begin
  SaveNdx := False;
  L := Ix[I].KeyLen;
  KS := L + 8;
  While KS Mod 4 <> 0 Do Inc(KS);
  KPN := (512 - 8) Div KS;
  Assign(F, Ix[I].FileName);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  Ok := True;
  NPages := 1;
  Cnt := Ix[I].N;
  NP := (Cnt + KPN - 1) Div KPN;
  If NP = 0 Then NP := 1;
  NP0 := NP;
  GetMem(LvPage, (NP + 2) * 4);
  GetMem(LvNext, (NP + 2) * 4);
  GetMem(LvMaxK, (NP + 2) * L + 8);
  GetMem(LvMaxK2, (NP + 2) * L + 8);
  { feuilles : les cles reparties egalement }
  Seek(F, 512);
  J := 0;
  For K := 0 To NP - 1 Do
  Begin
    FillChar(Buf, SizeOf(Buf), 0);
    NN := Cnt Div NP;
    If K < Cnt Mod NP Then Inc(NN);
    SetLong(Buf, 0, NN);
    For M := 0 To NN - 1 Do
    Begin
      O := 4 + M * KS;
      SetLong(Buf, O, 0);
      SetLong(Buf, O + 4, Ix[I].Recs^[J]);
      Move(Ix[I].Keys^[J * L], Buf[O + 8], L);
      If M = NN - 1 Then Move(Ix[I].Keys^[J * L], LvMaxK^[K * L], L);
      Inc(J);
    End;
    BlockWrite(F, Buf, 512, W);
    If (IOResult <> 0) Or (W <> 512) Then Ok := False;
    LvPage^[K] := NPages;
    Inc(NPages);
  End;
  { niveaux interieurs : KPN + 1 enfants au plus par page }
  While Ok And (NP > 1) Do
  Begin
    Grp := (NP + KPN) Div (KPN + 1);
    If Grp < 1 Then Grp := 1;
    J := 0;
    For G := 0 To Grp - 1 Do
    Begin
      NN := NP Div Grp;
      If G < NP Mod Grp Then Inc(NN);
      FillChar(Buf, SizeOf(Buf), 0);
      SetLong(Buf, 0, NN - 1);
      For M := 0 To NN - 1 Do
      Begin
        O := 4 + M * KS;
        SetLong(Buf, O, LvPage^[J]);
        If M < NN - 1 Then
        Begin
          SetLong(Buf, O + 4, 0);
          Move(LvMaxK^[J * L], Buf[O + 8], L);
        End
        Else Move(LvMaxK^[J * L], LvMaxK2^[G * L], L);
        Inc(J);
      End;
      BlockWrite(F, Buf, 512, W);
      If (IOResult <> 0) Or (W <> 512) Then Ok := False;
      LvNext^[G] := NPages;
      Inc(NPages);
    End;
    For G := 0 To Grp - 1 Do LvPage^[G] := LvNext^[G];
    P := LvMaxK; LvMaxK := LvMaxK2; LvMaxK2 := P;
    NP := Grp;
  End;
  Root := LvPage^[0];
  Rem := 0;
  { en-tete }
  FillChar(Buf, SizeOf(Buf), 0);
  SetLong(Buf, 0, Root);
  SetLong(Buf, 4, NPages);
  SetLong(Buf, 8, 0);
  SetWord(Buf, 12, L);
  SetWord(Buf, 14, KPN);
  SetWord(Buf, 16, Ix[I].KeyType);
  SetLong(Buf, 18, KS);
  Buf[22] := 0;
  If Ix[I].Unique Then Buf[23] := 1;
  For K := 1 To Length(Ix[I].Expr) Do
    If K < 400 Then Buf[23 + K] := Ord(Ix[I].Expr[K]);
  Seek(F, 0);
  BlockWrite(F, Buf, 512, W);
  If (IOResult <> 0) Or (W <> 512) Then Ok := False;
  Close(F);
  If IOResult <> 0 Then Ok := False;
  FreeMem(LvPage, (NP0 + 2) * 4);
  LvPage := Nil;
  FreeMem(LvNext, (NP0 + 2) * 4);
  FreeMem(LvMaxK, (NP0 + 2) * L + 8);
  FreeMem(LvMaxK2, (NP0 + 2) * L + 8);
  Ix[I].Dirty := Not Ok;
  SaveNdx := Ok And (Rem = 0);
End;

Procedure CloseIndexes(A : LongInt);
Var K, I : LongInt;
Begin
  For K := 1 To Area[A].NIdx Do
  Begin
    I := Area[A].Idx[K];
    If Ix[I].Used Then
    Begin
      If Ix[I].Dirty And Not Area[A].ReadOnly Then Dummy := Ord(SaveNdx(I));
      IdxFree(I);
    End;
  End;
  Area[A].NIdx := 0;
  Area[A].Order := 0;
  Area[A].IPos := -1;
End;

{ ---- tri en memoire (INDEX ON, SORT) : tri par fusion d'indices ---- }

Var
  SortKeys : PBytes;           { cles a comparer (SortLen octets chacune) }
  SortLen : LongInt;
  SortNum : Boolean;           { cles numeriques (reels de 8 octets) }
  SortIdx, SortTmp : PLongs;

Function SortCmp(A, B : LongInt) : LongInt;
Var J : LongInt; X, Y : Double;
Begin
  If SortNum Then
  Begin
    Move(SortKeys^[A * SortLen], X, 8);
    Move(SortKeys^[B * SortLen], Y, 8);
    If X < Y Then SortCmp := -1 Else If X > Y Then SortCmp := 1 Else SortCmp := 0;
    If X = Y Then If A < B Then SortCmp := -1 Else If A > B Then SortCmp := 1;
    Exit;
  End;
  For J := 0 To SortLen - 1 Do
    If SortKeys^[A * SortLen + J] <> SortKeys^[B * SortLen + J] Then
    Begin
      If SortKeys^[A * SortLen + J] < SortKeys^[B * SortLen + J] Then SortCmp := -1 Else SortCmp := 1;
      Exit;
    End;
  If A < B Then SortCmp := -1 Else If A > B Then SortCmp := 1 Else SortCmp := 0;
End;

Procedure MergeSort(N : LongInt);
Var W, Lo, Mid, Hi, I, J, K : LongInt; T : PLongs;
Begin
  W := 1;
  While W < N Do
  Begin
    Lo := 0;
    While Lo < N Do
    Begin
      Mid := MinI(Lo + W, N);
      Hi := MinI(Lo + 2 * W, N);
      I := Lo; J := Mid; K := Lo;
      While (I < Mid) And (J < Hi) Do
      Begin
        If SortCmp(SortIdx^[I], SortIdx^[J]) <= 0 Then
        Begin
          SortTmp^[K] := SortIdx^[I];
          Inc(I);
        End
        Else
        Begin
          SortTmp^[K] := SortIdx^[J];
          Inc(J);
        End;
        Inc(K);
      End;
      While I < Mid Do
      Begin
        SortTmp^[K] := SortIdx^[I];
        Inc(I); Inc(K);
      End;
      While J < Hi Do
      Begin
        SortTmp^[K] := SortIdx^[J];
        Inc(J); Inc(K);
      End;
      Lo := Lo + 2 * W;
    End;
    T := SortIdx; SortIdx := SortTmp; SortTmp := T;
    W := W * 2;
  End;
End;

{ ---- deplacements (ordre de l'index maitre, filtre, SET DELETED) ---- }

Procedure UpdateRelations(A : LongInt); Forward;

Function MasterIdx(A : LongInt) : LongInt;
Begin
  If (Area[A].Order >= 1) And (Area[A].Order <= Area[A].NIdx) Then MasterIdx := Area[A].Idx[Area[A].Order]
  Else MasterIdx := 0;
End;

{ l'enregistrement en cours est-il visible (SET DELETED, SET FILTER) ? }
Function RecVisible(A : LongInt) : Boolean;
Var Sv : LongInt;
Begin
  RecVisible := True;
  If SetDeleted And RecDeleted(A) Then
  Begin
    RecVisible := False;
    Exit;
  End;
  If Area[A].Filter <> '' Then
  Begin
    Sv := Cur;
    Cur := A;
    RecVisible := EvalBool(Area[A].Filter);
    Cur := Sv;
  End;
End;

Procedure SetEof(A : LongInt);
Begin
  FlushRec(A);
  ReadRec(A, Area[A].RecCount + 1);
  Area[A].EofF := True;
  Area[A].IPos := -1;
End;

{ va a l'enregistrement N (GOTO) }
Procedure GoRecord(A, N : LongInt);
Begin
  FlushRec(A);
  If (N < 1) Or (N > Area[A].RecCount) Then
  Begin
    SetEof(A);
    Area[A].BofF := False;
  End
  Else
  Begin
    ReadRec(A, N);
    Area[A].EofF := False;
    Area[A].BofF := False;
    Area[A].IPos := -1;
  End;
  UpdateRelations(A);
End;

{ position de l'enregistrement en cours dans l'index maitre }
Function CurIPos(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := MasterIdx(A);
  CurIPos := -1;
  If I = 0 Then Exit;
  If Area[A].RecNo > Area[A].RecCount Then
  Begin
    CurIPos := Ix[I].N;
    Exit;
  End;
  If (Area[A].IPos >= 0) And (Area[A].IPos < Ix[I].N) And (Ix[I].Recs^[Area[A].IPos] = Area[A].RecNo) Then
  Begin
    CurIPos := Area[A].IPos;
    Exit;
  End;
  KeyOf(I, KB2);
  Area[A].IPos := IdxFind(I, KB2, Area[A].RecNo);
  If Area[A].IPos < 0 Then Area[A].IPos := IdxFindRec(I, Area[A].RecNo);
  CurIPos := Area[A].IPos;
End;

Procedure GoIPos(A, P : LongInt);
Var I : LongInt;
Begin
  I := MasterIdx(A);
  FlushRec(A);
  If (P < 0) Or (P >= Ix[I].N) Then
  Begin
    SetEof(A);
    Exit;
  End;
  ReadRec(A, Ix[I].Recs^[P]);
  Area[A].IPos := P;
  Area[A].EofF := False;
End;

Procedure GoTopA(A : LongInt);
Var I, P : LongInt;
Begin
  If Not Area[A].Used Then Exit;
  FlushRec(A);
  I := MasterIdx(A);
  Area[A].BofF := False;
  If I > 0 Then
  Begin
    P := 0;
    While P < Ix[I].N Do
    Begin
      GoIPos(A, P);
      If RecVisible(A) Then Break;
      Inc(P);
    End;
    If P >= Ix[I].N Then
    Begin
      SetEof(A);
      Area[A].BofF := True;
    End;
  End
  Else
  Begin
    P := 1;
    While P <= Area[A].RecCount Do
    Begin
      ReadRec(A, P);
      If RecVisible(A) Then Break;
      Inc(P);
    End;
    If P > Area[A].RecCount Then
    Begin
      SetEof(A);
      Area[A].BofF := True;
    End
    Else Area[A].EofF := False;
  End;
  UpdateRelations(A);
End;

Procedure GoBottomA(A : LongInt);
Var I, P : LongInt;
Begin
  If Not Area[A].Used Then Exit;
  FlushRec(A);
  I := MasterIdx(A);
  Area[A].BofF := False;
  If I > 0 Then
  Begin
    P := Ix[I].N - 1;
    While P >= 0 Do
    Begin
      GoIPos(A, P);
      If RecVisible(A) Then Break;
      Dec(P);
    End;
    If P < 0 Then
    Begin
      SetEof(A);
      Area[A].BofF := True;
    End;
  End
  Else
  Begin
    P := Area[A].RecCount;
    While P >= 1 Do
    Begin
      ReadRec(A, P);
      If RecVisible(A) Then Break;
      Dec(P);
    End;
    If P < 1 Then
    Begin
      SetEof(A);
      Area[A].BofF := True;
    End
    Else Area[A].EofF := False;
  End;
  UpdateRelations(A);
End;

{ SKIP N (N negatif : en arriere) }
Procedure SkipA(A, N : LongInt);
Var I, P, R, Last : LongInt; Dir : LongInt;
Begin
  If Not Area[A].Used Then Exit;
  FlushRec(A);
  I := MasterIdx(A);
  If N >= 0 Then Dir := 1 Else Dir := -1;
  Area[A].BofF := False;
  While (N <> 0) And (ErrNo = 0) Do
  Begin
    If Dir > 0 Then
    Begin
      If Area[A].RecNo > Area[A].RecCount Then
      Begin
        Area[A].EofF := True;
        Break;
      End;
      If I > 0 Then
      Begin
        P := CurIPos(A);
        Repeat
          Inc(P);
          If P >= Ix[I].N Then Break;
          GoIPos(A, P);
        Until RecVisible(A);
        If P >= Ix[I].N Then
        Begin
          SetEof(A);
          Break;
        End;
      End
      Else
      Begin
        R := Area[A].RecNo;
        Repeat
          Inc(R);
          If R > Area[A].RecCount Then Break;
          ReadRec(A, R);
        Until RecVisible(A);
        If R > Area[A].RecCount Then
        Begin
          SetEof(A);
          Break;
        End;
      End;
      Area[A].EofF := False;
      Dec(N);
    End
    Else
    Begin
      Last := Area[A].RecNo;
      If I > 0 Then
      Begin
        P := CurIPos(A);
        Repeat
          Dec(P);
          If P < 0 Then Break;
          GoIPos(A, P);
        Until RecVisible(A);
        If P < 0 Then
        Begin
          { debut du fichier : reste sur le premier enregistrement }
          GoTopA(A);
          Area[A].BofF := True;
          Break;
        End;
      End
      Else
      Begin
        R := Area[A].RecNo;
        Repeat
          Dec(R);
          If R < 1 Then Break;
          ReadRec(A, R);
        Until RecVisible(A);
        If R < 1 Then
        Begin
          GoTopA(A);
          Area[A].BofF := True;
          Break;
        End;
      End;
      Area[A].EofF := False;
      Inc(N);
    End;
  End;
  UpdateRelations(A);
End;

{ SEEK / FIND : cherche une cle dans l'index maitre }
Function SeekA(A : LongInt; Var V : TVal) : Boolean;
Var I, P, L : LongInt; D : Double;
Begin
  SeekA := False;
  I := MasterIdx(A);
  If I = 0 Then
  Begin
    Fail(26, Tx('La base de donn'#130'es n''est pas index'#130'e.', 'Database is not indexed.'));
    Exit;
  End;
  FlushRec(A);
  FillChar(KB, SizeOf(KB), 0);
  L := 0;
  If Ix[I].KeyType = 0 Then
  Begin
    If V.T = 'D' Then V.S := DtoS(Round(V.N))
    Else If V.T <> 'C' Then
    Begin
      ErrType;
      Exit;
    End;
    L := Length(V.S);
    If SetExact Then L := Ix[I].KeyLen;
    If L > Ix[I].KeyLen Then L := Ix[I].KeyLen;
    For P := 0 To Ix[I].KeyLen - 1 Do
      If P < Length(V.S) Then KB[P] := Ord(V.S[P + 1]) Else KB[P] := 32;
    If L = 0 Then L := Ix[I].KeyLen;
  End
  Else
  Begin
    If Not (V.T In ['N', 'D']) Then
    Begin
      ErrType;
      Exit;
    End;
    D := V.N;
    Move(D, KB, 8);
  End;
  P := IdxLower(I, KB, L);
  While (P < Ix[I].N) And (KeyCmp(I, KB, P, L) = 0) Do
  Begin
    GoIPos(A, P);
    If RecVisible(A) Then
    Begin
      Area[A].Found := True;
      Area[A].EofF := False;
      Area[A].BofF := False;
      SeekA := True;
      UpdateRelations(A);
      Exit;
    End;
    Inc(P);
  End;
  SetEof(A);
  Area[A].Found := False;
  UpdateRelations(A);
End;

Procedure UpdateRelations(A : LongInt);
Var C, Sv : LongInt; V : TVal; E : LongInt; M : String;
Begin
  C := Area[A].RelInto;
  If (C < 1) Or (C > MaxAreas + 2) Or (C = A) Or Not Area[C].Used Then Exit;
  If Area[A].RelExpr = '' Then Exit;
  E := ErrNo; M := ErrMsg;
  If Area[A].RecNo > Area[A].RecCount Then
  Begin
    SetEof(C);
    UpdateRelations(C);
    Exit;
  End;
  Sv := Cur;
  Cur := A;
  Eval(Area[A].RelExpr, V);
  Cur := Sv;
  If ErrNo <> 0 Then
  Begin
    ErrNo := E; ErrMsg := M;
    Exit;
  End;
  If MasterIdx(C) > 0 Then Dummy := Ord(SeekA(C, V))
  Else If V.T = 'N' Then GoRecord(C, Round(V.N))
  Else SetEof(C);
  If E <> 0 Then
  Begin
    ErrNo := E; ErrMsg := M;
  End
  Else If ErrNo <> 0 Then ErrNo := 0;
End;

{ ---- creation d'un index (INDEX ON ... TO ...) et REINDEX ---- }

{ remplit l'index I (deja decrit : Expr, KeyLen, KeyType, Unique) avec
  toutes les cles de la zone A }
Function BuildIndex(I, A : LongInt) : Boolean;
Var R, N, K, L : LongInt; Sv : LongInt;
Begin
  BuildIndex := False;
  FlushRec(A);
  N := Area[A].RecCount;
  L := Ix[I].KeyLen;
  Ix[I].N := 0;
  GetMem(SortKeys, (N + 1) * L + 8);
  GetMem(SortIdx, (N + 1) * 4 + 8);
  GetMem(SortTmp, (N + 1) * 4 + 8);
  SortLen := L;
  SortNum := Ix[I].KeyType <> 0;
  Sv := Cur;
  For R := 1 To N Do
  Begin
    ReadRec(A, R);
    KeyOf(I, KB);
    If ErrNo <> 0 Then Break;
    Move(KB, SortKeys^[(R - 1) * L], L);
    SortIdx^[R - 1] := R - 1;
  End;
  Cur := Sv;
  If ErrNo = 0 Then
  Begin
    MergeSort(N);
    IdxGrow(I, N + 1);
    For K := 0 To N - 1 Do
    Begin
      R := SortIdx^[K];
      If Ix[I].Unique And (Ix[I].N > 0) Then
        If CompareByte(SortKeys^[R * L], Ix[I].Keys^[(Ix[I].N - 1) * L], L) = 0 Then Continue;
      Move(SortKeys^[R * L], Ix[I].Keys^[Ix[I].N * L], L);
      Ix[I].Recs^[Ix[I].N] := R + 1;
      Inc(Ix[I].N);
    End;
    BuildIndex := True;
  End;
  FreeMem(SortKeys, (N + 1) * L + 8);
  FreeMem(SortIdx, (N + 1) * 4 + 8);
  FreeMem(SortTmp, (N + 1) * 4 + 8);
  Ix[I].Dirty := True;
  ReadRec(A, 1);
End;

{ ==================================================================== }
{ Partie 8 - Sortie (ecran, imprimante, ALTERNATE), clauses, portee,   }
{            LIST et DISPLAY                                           }
{ ==================================================================== }

Var
  PrnF : File;
  PrnOpen : Boolean;
  PrnBuf : Array[0..4095] Of Byte;
  PrnBufN : LongInt;
  ToPrint : Boolean;           { clause TO PRINT de la commande en cours }
  AltF : File;
  AltOpen : Boolean;
  ToFileF : File;
  ToFileOpen : Boolean;
  NoScreen : Boolean;          { SET DEVICE TO PRINT pour @ SAY }

Procedure PrnFlush;
Var W : LongInt;
Begin
  If PrnOpen And (PrnBufN > 0) Then
  Begin
    BlockWrite(PrnF, PrnBuf, PrnBufN, W);
    Dummy := IOResult;
  End;
  PrnBufN := 0;
End;

Function PrnEnsure : Boolean;
Var N : String;
Begin
  PrnEnsure := True;
  If PrnOpen Then Exit;
  N := SetPrinter;
  If N = '' Then N := 'PRN';
  Assign(PrnF, N);
  Rewrite(PrnF, 1);
  If IOResult <> 0 Then
  Begin
    PrnEnsure := False;
    Fail(126, Tx('L''imprimante n''est pas pr'#136'te.', 'Printer not ready.'));
    Exit;
  End;
  PrnOpen := True;
  PrnBufN := 0;
  PRow := 0; PCol := 0;
End;

Procedure PrnClose;
Begin
  If Not PrnOpen Then Exit;
  PrnFlush;
  Close(PrnF);
  Dummy := IOResult;
  PrnOpen := False;
End;

Procedure PrnByte(C : Byte);
Begin
  If PrnBufN >= SizeOf(PrnBuf) Then PrnFlush;
  PrnBuf[PrnBufN] := C;
  Inc(PrnBufN);
End;

Procedure PrnStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PrnByte(Ord(S[K]));
  PCol := PCol + Length(S);
End;

Procedure PrnNL;
Begin
  PrnByte(13); PrnByte(10);
  Inc(PRow);
  PCol := 0;
End;

Procedure PrnEject;
Begin
  PrnByte(12);
  PRow := 0; PCol := 0;
End;

Procedure FileWriteStr(Var F : File; S : String);
Var W : LongInt;
Begin
  If S <> '' Then BlockWrite(F, S[1], Length(S), W);
  Dummy := IOResult;
End;

Function PrinterActive : Boolean;
Begin
  PrinterActive := SetPrint Or ToPrint;
End;

Procedure OutS(S : String);
Begin
  If S = '' Then Exit;
  If SetConsole Then
  Begin
    If LineMode Then Write(S) Else ConPut(S);
  End;
  If PrinterActive Then If PrnEnsure Then PrnStr(S);
  If SetAlternate And AltOpen Then FileWriteStr(AltF, S);
  If ToFileOpen Then FileWriteStr(ToFileF, S);
  If CapOn Then CapPut(S);
End;

Procedure OutNL;
Begin
  If SetConsole Then
  Begin
    If LineMode Then WriteLn Else ConNL;
  End;
  If PrinterActive Then If PrnEnsure Then PrnNL;
  If SetAlternate And AltOpen Then FileWriteStr(AltF, #13#10);
  If ToFileOpen Then FileWriteStr(ToFileF, #13#10);
  If CapOn Then CapNL;
End;

Procedure OutLn(S : String);
Begin
  OutS(S);
  OutNL;
End;

{ message (TALK, erreurs) : seulement a l'ecran, l'ALTERNATE et la capture }
Procedure TalkLn(S : String);
Var P : Boolean;
Begin
  P := ToPrint;
  ToPrint := False;
  If SetPrint Then
  Begin
    SetPrint := False;
    OutLn(S);
    SetPrint := True;
  End
  Else OutLn(S);
  ToPrint := P;
End;

{ ---- decoupage des commandes ---- }

{ decoupe S en elements separes par Sep au niveau 0 (hors guillemets et
  parentheses) }
Var
  LstItem : Array[0..63] Of String;
  NLst : LongInt;

Procedure SplitList(S : String; Sep : Char);
Var K, Depth : LongInt; Q : Char; T : String;
Begin
  NLst := 0;
  T := '';
  Depth := 0;
  Q := #0;
  For K := 1 To Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      T := T + S[K];
      If S[K] = Q Then Q := #0;
    End
    Else If (S[K] = '''') Or (S[K] = '"') Then
    Begin
      Q := S[K];
      T := T + S[K];
    End
    Else If S[K] = '[' Then
    Begin
      Q := ']';
      T := T + S[K];
    End
    Else If S[K] = '(' Then
    Begin
      Inc(Depth);
      T := T + S[K];
    End
    Else If S[K] = ')' Then
    Begin
      Dec(Depth);
      T := T + S[K];
    End
    Else If (S[K] = Sep) And (Depth <= 0) Then
    Begin
      If NLst <= High(LstItem) Then
      Begin
        LstItem[NLst] := Trim(T);
        Inc(NLst);
      End;
      T := '';
    End
    Else T := T + S[K];
  End;
  If (Trim(T) <> '') Or (NLst > 0) Then
    If NLst <= High(LstItem) Then
    Begin
      LstItem[NLst] := Trim(T);
      Inc(NLst);
    End;
End;

{ clauses : mots clefs au niveau 0 }
Var
  ClK : Array[0..15] Of String[12];
  ClT : Array[0..15] Of String;
  NCl : LongInt;

{ Kws : liste ' FOR WHILE TO ... ' ; la premiere clause (ClK[0] = '')
  est le texte avant le premier mot clef }
Procedure SplitClauses(S, Kws : String);
Var K, Depth, J : LongInt; Q : Char; W, M : String; Found : Boolean;
Begin
  NCl := 1;
  ClK[0] := '';
  ClT[0] := '';
  Depth := 0;
  Q := #0;
  K := 1;
  While K <= Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      ClT[NCl - 1] := ClT[NCl - 1] + S[K];
      If S[K] = Q Then Q := #0;
      Inc(K);
      Continue;
    End;
    If (S[K] = '''') Or (S[K] = '"') Then Q := S[K]
    Else If S[K] = '[' Then Q := ']'
    Else If S[K] = '(' Then Inc(Depth)
    Else If S[K] = ')' Then Dec(Depth);
    If (Depth = 0) And IsLetter(S[K]) And ((K = 1) Or Not (IsIdCh(S[K - 1]) Or (S[K - 1] = '>') Or (S[K - 1] = '.'))) Then
    Begin
      J := K;
      W := '';
      While (J <= Length(S)) And IsIdCh(S[J]) Do
      Begin
        W := W + UpA(S[J]);
        Inc(J);
      End;
      { le mot suivi de -> est un alias, pas un mot clef }
      Found := False;
      If Copy(S, J, 2) <> '->' Then
      Begin
        M := Kws;
        While (M <> '') And Not Found Do
        Begin
          M := Trim(M);
          If Pos(' ', M) > 0 Then
          Begin
            If KwIs(W, Copy(M, 1, Pos(' ', M) - 1)) Then
            Begin
              W := Copy(M, 1, Pos(' ', M) - 1);
              Found := True;
            End;
            Delete(M, 1, Pos(' ', M));
          End
          Else
          Begin
            If KwIs(W, M) Then
            Begin
              W := M;
              Found := True;
            End;
            M := '';
          End;
        End;
      End;
      If Found And (NCl <= High(ClK)) Then
      Begin
        ClK[NCl] := W;
        ClT[NCl] := '';
        Inc(NCl);
        K := J;
        Continue;
      End;
      ClT[NCl - 1] := ClT[NCl - 1] + Copy(S, K, J - K);
      K := J;
      Continue;
    End;
    ClT[NCl - 1] := ClT[NCl - 1] + S[K];
    Inc(K);
  End;
  For K := 0 To NCl - 1 Do ClT[K] := Trim(ClT[K]);
  { la portee peut preceder la liste d'expressions (LIST NEXT 5 NOM, VILLE ;
    REPLACE ALL SOLDE WITH 0) : ALL, REST et OFF n'ont pas d'argument, NEXT
    et RECORD un seul ; le reste revient a la liste d'expressions }
  For K := 1 To NCl - 1 Do
  Begin
    M := '';
    If (ClK[K] = 'ALL') Or (ClK[K] = 'REST') Or (ClK[K] = 'OFF') Then
    Begin
      M := ClT[K];
      ClT[K] := '';
    End
    Else If (ClK[K] = 'NEXT') Or (ClK[K] = 'RECORD') Then
    Begin
      W := ClT[K];
      Depth := 0;
      J := 1;
      While (J <= Length(W)) And ((W[J] <> ' ') Or (Depth > 0)) Do
      Begin
        If W[J] = '(' Then Inc(Depth) Else If W[J] = ')' Then Dec(Depth);
        Inc(J);
      End;
      M := Trim(Copy(W, J + 1, 255));
      ClT[K] := Trim(Copy(W, 1, J - 1));
    End;
    If M <> '' Then
    Begin
      If ClT[0] = '' Then ClT[0] := M Else ClT[0] := ClT[0] + ' ' + M;
    End;
  End;
End;

Function ClHas(K : String) : Boolean;
Var J : LongInt;
Begin
  ClHas := False;
  For J := 1 To NCl - 1 Do
    If ClK[J] = K Then
    Begin
      ClHas := True;
      Exit;
    End;
End;

Function ClGet(K : String) : String;
Var J : LongInt;
Begin
  ClGet := '';
  For J := 1 To NCl - 1 Do
    If ClK[J] = K Then
    Begin
      ClGet := ClT[J];
      Exit;
    End;
End;

{ ---- portee : ALL, NEXT n, RECORD n, REST ; FOR et WHILE ---- }

Type
  TScope = Record
    Kind : LongInt;            { 0 defaut, 1 ALL, 2 NEXT, 3 RECORD, 4 REST }
    N : LongInt;
    ForE, WhileE : String;
    Count : LongInt;
    First : Boolean;
    Done : Boolean;
  End;

Function EscPressed : Boolean;
Var K : LongInt;
Begin
  EscPressed := False;
  If Not SetEscape Then Exit;
  If TestMode Or LineMode Then Exit;
  If KeyWaiting(K) Then
    If K = kEsc Then
    Begin
      EscPressed := True;
      Interrupted := True;
    End
    Else QKey(K);
End;

{ lit la portee dans les clauses deja decoupees }
Procedure ScopeFromClauses(Var Sc : TScope);
Var D : Double;
Begin
  Sc.Kind := 0; Sc.N := 0;
  Sc.ForE := ClGet('FOR');
  Sc.WhileE := ClGet('WHILE');
  If ClHas('ALL') Then Sc.Kind := 1;
  If ClHas('REST') Then Sc.Kind := 4;
  If ClHas('NEXT') Then
  Begin
    Sc.Kind := 2;
    If EvalNum(ClGet('NEXT'), D) Then Sc.N := Round(D);
  End;
  If ClHas('RECORD') Then
  Begin
    Sc.Kind := 3;
    If EvalNum(ClGet('RECORD'), D) Then Sc.N := Round(D);
  End;
End;

Procedure ScopeStart(Var Sc : TScope; DefAll : Boolean);
Begin
  If Sc.Kind = 0 Then
  Begin
    If DefAll Or (Sc.ForE <> '') Then Sc.Kind := 1
    Else If Sc.WhileE <> '' Then Sc.Kind := 4
    Else
    Begin
      Sc.Kind := 2;
      Sc.N := 1;
    End;
    If (Sc.Kind = 1) And (Sc.WhileE <> '') Then Sc.Kind := 4;
  End;
  Sc.Count := 0;
  Sc.First := True;
  Sc.Done := False;
  Interrupted := False;
  Case Sc.Kind Of
    1 : GoTopA(Cur);
    3 : GoRecord(Cur, Sc.N);
  End;
End;

Function ScopeNext(Var Sc : TScope) : Boolean;
Begin
  ScopeNext := False;
  If Sc.Done Or (ErrNo <> 0) Then Exit;
  Repeat
    If Not Sc.First Then
    Begin
      If (Sc.Kind = 3) Or ((Sc.Kind = 2) And (Sc.Count >= Sc.N)) Then
      Begin
        Sc.Done := True;
        Exit;
      End;
      SkipA(Cur, 1);
    End
    Else
    Begin
      If (Sc.Kind <> 1) And Not Area[Cur].EofF And Not RecVisible(Cur) Then
        If Sc.Kind <> 3 Then SkipA(Cur, 1);
    End;
    Sc.First := False;
    If ErrNo <> 0 Then Exit;
    If Area[Cur].EofF Or (Area[Cur].RecNo > Area[Cur].RecCount) Then
    Begin
      Sc.Done := True;
      Exit;
    End;
    If (Sc.Kind = 2) And (Sc.Count >= Sc.N) Then
    Begin
      Sc.Done := True;
      Exit;
    End;
    Inc(Sc.Count);
    If (Sc.Count Mod 32 = 0) And EscPressed Then
    Begin
      Sc.Done := True;
      Exit;
    End;
    If (Sc.Kind = 3) And Not RecVisible(Cur) Then
    Begin
      Sc.Done := True;
      Exit;
    End;
    If Sc.WhileE <> '' Then
      If Not EvalBool(Sc.WhileE) Then
      Begin
        Sc.Done := True;
        Exit;
      End;
    If ErrNo <> 0 Then Exit;
    If Sc.ForE <> '' Then
    Begin
      If EvalBool(Sc.ForE) Then
      Begin
        ScopeNext := True;
        Exit;
      End;
      If ErrNo <> 0 Then Exit;
    End
    Else
    Begin
      ScopeNext := True;
      Exit;
    End;
  Until False;
End;

{ ---- LIST / DISPLAY ---- }

Function NeedDb : Boolean;
Begin
  NeedDb := Area[Cur].Used;
  If Not Area[Cur].Used Then ErrNoDb;
End;

{ largeur d'affichage d'un champ }
Function FieldDispW(A, F : LongInt) : LongInt;
Var W : LongInt;
Begin
  Case Area[A].Fld[F].T Of
    'D' : If SetCentury Then W := 10 Else W := 8;
    'L' : W := 3;
    'M' : W := 4;
  Else
    W := Area[A].Fld[F].Len;
  End;
  FieldDispW := W;
End;

Function FieldDispText(A, F : LongInt) : String;
Var V : TVal;
Begin
  GetFieldVal(A, F, V);
  Case V.T Of
    'N' : FieldDispText := NumField(V.N, Area[A].Fld[F].Len, Area[A].Fld[F].Dec);
    'M' : FieldDispText := V.S;
  Else
    FieldDispText := ValText(V);
  End;
End;

{ ecrit un memo (MEMOWIDTH) a partir de la colonne Col }
Procedure OutMemo(A, F, Col : LongInt);
Var K : LongInt;
Begin
  MemoLoad(A, F);
  MemoToLines(SetMemoWidth);
  For K := 0 To NTL - 1 Do
  Begin
    If K > 0 Then
    Begin
      OutNL;
      OutS(Spaces(Col));
    End;
    OutS(TLGet(K));
  End;
  TLClear;
End;

Procedure ListRecords(Rest : String; IsDisplay : Boolean);
Var Sc : TScope; Off, Hdr, Expl : Boolean; K, W, F : LongInt; S, H : String;
  Ex : Array[0..31] Of String; Wd : Array[0..31] Of LongInt; NEx : LongInt; V : TVal;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD TO OFF FIELDS ');
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  Off := ClHas('OFF');
  ToPrint := ClHas('TO') And KwIs(UpStr(ClGet('TO')), 'PRINT');
  S := ClT[0];
  If ClHas('FIELDS') Then S := ClGet('FIELDS');
  Expl := Trim(S) <> '';
  NEx := 0;
  If Expl Then
  Begin
    SplitList(S, ',');
    For K := 0 To NLst - 1 Do
      If NEx <= 31 Then
      Begin
        Ex[NEx] := LstItem[K];
        Inc(NEx);
      End;
  End
  Else
    For K := 1 To Area[Cur].NF Do
      If NEx <= 31 Then
      Begin
        Ex[NEx] := Area[Cur].Fld[K].Name;
        Inc(NEx);
      End;
  { en-tete }
  H := '';
  If Not Off Then H := 'Record# ';
  For K := 0 To NEx - 1 Do
  Begin
    F := FindField(Cur, Ex[K]);
    If F > 0 Then W := FieldDispW(Cur, F)
    Else
    Begin
      Eval(Ex[K], V);
      If ErrNo <> 0 Then Exit;
      W := Length(ValText(V));
      If V.T = 'M' Then W := 4;
    End;
    If Length(Ex[K]) > W Then W := Length(Ex[K]);
    Wd[K] := W;
    If (F > 0) And (Area[Cur].Fld[F].T = 'N') Then H := H + PadL(UpStr(Ex[K]), W) + ' '
    Else H := H + PadR(UpStr(Ex[K]), W) + ' ';
  End;
  ConPause := IsDisplay And (Sc.Kind <> 2) And (Sc.Kind <> 3) And Not ToPrint;
  If Sc.Kind = 0 Then
    If Not IsDisplay Then Sc.Kind := 0;
  ScopeStart(Sc, Not IsDisplay);
  If ConPause Then ConLines := 0;
  If SetHeading Then OutLn(RTrim(H));
  While ScopeNext(Sc) Do
  Begin
    S := '';
    If Not Off Then
    Begin
      S := PadL(IStr(Area[Cur].RecNo), 6) + ' ';
      If RecDeleted(Cur) Then S := S + '*' Else S := S + ' ';
    End;
    OutS(S);
    For K := 0 To NEx - 1 Do
    Begin
      F := FindField(Cur, Ex[K]);
      If F > 0 Then
      Begin
        If (Area[Cur].Fld[F].T = 'M') And Expl Then
        Begin
          OutMemo(Cur, F, Length(S));
          OutS(' ');
          Continue;
        End;
        S := FieldDispText(Cur, F);
        If Area[Cur].Fld[F].T = 'N' Then S := PadL(S, Wd[K]) Else S := PadR(S, Wd[K]);
      End
      Else
      Begin
        Eval(Ex[K], V);
        If ErrNo <> 0 Then Break;
        S := ValText(V);
        If V.T = 'N' Then S := PadL(S, Wd[K]) Else S := PadR(S, Wd[K]);
      End;
      OutS(S + ' ');
    End;
    OutNL;
    If Interrupted Then Break;
  End;
  ConPause := False;
  If Interrupted Then TalkLn('*** ' + Tx('INTERROMPU', 'INTERRUPTED') + ' ***');
  If ToPrint Then PrnFlush;
  ToPrint := False;
End;

Function TypeName(T : Char) : String;
Begin
  Case T Of
    'C' : TypeName := Tx('Caract'#138're', 'Character');
    'N' : TypeName := Tx('Num'#130'rique', 'Numeric');
    'D' : TypeName := 'Date';
    'L' : TypeName := Tx('Logique', 'Logical');
    'M' : TypeName := Tx('M'#130'mo', 'Memo');
    'F' : TypeName := 'Float';
  Else
    TypeName := T;
  End;
End;

Procedure DisplayStructure(Rest : String);
Var K, Tot : LongInt; S : String;
Begin
  If Not NeedDb Then Exit;
  ToPrint := KwIs(UpStr(Trim(Rest)), 'TO PRINT') Or (Pos('PRIN', UpStr(Rest)) > 0);
  With Area[Cur] Do
  Begin
    OutLn(Tx('Structure de la base de donn'#130'es : ', 'Structure for database: ') + ShowName(FileName));
    OutLn(Tx('Nombre d''enregistrements      : ', 'Number of data records:  ') + PadL(IStr(RecCount), 7));
    OutLn(Tx('Date de la derni'#138're mise '#133' jour : ', 'Date of last update   :  ') +
      DateText(JulDay(1900 + Upd[0], MaxI(1, Upd[1]), MaxI(1, Upd[2]))));
    OutLn(Tx('Champ  Nom        Type       Larg.    D'#130'c', 'Field  Field Name  Type       Width    Dec'));
    Tot := 1;
    For K := 1 To NF Do
    Begin
      S := PadL(IStr(K), 5) + '  ' + PadR(Fld[K].Name, 11) + PadR(TypeName(Fld[K].T), 11) + PadL(IStr(Fld[K].Len), 5);
      If (Fld[K].T = 'N') Or (Fld[K].T = 'F') Then S := S + PadL(IStr(Fld[K].Dec), 8);
      OutLn(S);
      Tot := Tot + Fld[K].Len;
    End;
    OutLn('** Total **' + Spaces(22) + PadL(IStr(Tot), 6));
  End;
  If ToPrint Then PrnFlush;
  ToPrint := False;
End;

Function OnOff(B : Boolean) : String;
Begin
  If B Then OnOff := 'ON ' Else OnOff := 'OFF';
End;

Procedure DisplayStatus;
Var A, K : LongInt; S : String;
Begin
  For A := 1 To MaxAreas Do
    If Area[A].Used Then
    Begin
      S := '';
      If A = Cur Then S := Tx('Zone choisie - ', 'Currently Selected ');
      OutLn(S + Tx('Zone de travail ', 'Select area: ') + IStr(A) + ', ' + Tx('Base de donn'#130'es en usage : ', 'Database in Use: ') +
        ShowName(Area[A].FileName) + '   Alias: ' + Area[A].Alias);
      For K := 1 To Area[A].NIdx Do
      Begin
        S := '';
        If K = Area[A].Order Then S := Tx('Index ma'#140'tre : ', 'Master index file: ') Else S := Tx('Index : ', 'Index file: ');
        OutLn('            ' + S + ShowName(Ix[Area[A].Idx[K]].FileName) + ' Key: ' + Ix[Area[A].Idx[K]].Expr);
      End;
      If Area[A].HasMemo Then OutLn('            ' + Tx('Fichier m'#130'mo : ', 'Memo file: ') + ShowName(ChangeExt(Area[A].FileName, '.DBT')));
      If Area[A].Filter <> '' Then OutLn('            Filter: ' + Area[A].Filter);
      If Area[A].FmtFile <> '' Then OutLn('            Format file: ' + ShowName(Area[A].FmtFile));
      If (Area[A].RelInto > 0) And (Area[A].RelExpr <> '') Then
        OutLn('            Related into: ' + Area[Area[A].RelInto].Alias + '  Relation: ' + Area[A].RelExpr);
      OutNL;
    End;
  If SetAlternate And (SetAltFile <> '') Then OutLn(Tx('Fichier ALTERNATE : ', 'Alternate file: ') + ShowName(SetAltFile));
  If SetProcFile <> '' Then OutLn(Tx('Fichier de proc'#130'dures : ', 'Procedure file: ') + ShowName(SetProcFile));
  OutLn(Tx('Chemin de recherche : ', 'File search path: ') + SetPath);
  OutLn(Tx('Unit'#130' par d'#130'faut : ', 'Default disk drive: ') + SetDefault);
  OutLn(Tx('Imprimante : ', 'Print destination: ') + SetPrinter);
  OutLn(Tx('Marge gauche : ', 'Margin = ') + PadL(IStr(SetMargin), 4));
  OutLn(Tx('Zone choisie : ', 'Current work area = ') + PadL(IStr(Cur), 4));
  OutNL;
  OutLn('ALTERNATE - ' + OnOff(SetAlternate) + '   DELETED   - ' + OnOff(SetDeleted) + '   FIXED     - ' + OnOff(SetFixed) + '   SAFETY    - ' + OnOff(SetSafety));
  OutLn('BELL      - ' + OnOff(SetBell) + '   DELIMITERS- ' + OnOff(SetDelimiters) + '   HEADING   - ' + OnOff(SetHeading) + '   SCOREBOARD- ' + OnOff(SetScoreboard));
  OutLn('CARRY     - ' + OnOff(SetCarry) + '   DEVICE    - ' + Copy(Tx('IMPR', 'PRNT') + 'SCRN', 1 + 4 * Ord(Not SetDevPrint), 4) + '  HELP      - ' + OnOff(SetHelp) + '   STATUS    - ' + OnOff(SetStatus));
  OutLn('CENTURY   - ' + OnOff(SetCentury) + '   ECHO      - ' + OnOff(SetEcho) + '   HISTORY   - ' + OnOff(SetDoHistory) + '   STEP      - ' + OnOff(SetStep));
  OutLn('CONFIRM   - ' + OnOff(SetConfirm) + '   ESCAPE    - ' + OnOff(SetEscape) + '   INTENSITY - ' + OnOff(SetIntensity) + '   TALK      - ' + OnOff(SetTalk));
  OutLn('CONSOLE   - ' + OnOff(SetConsole) + '   EXACT     - ' + OnOff(SetExact) + '   MENU      - ' + OnOff(SetMenu) + '   UNIQUE    - ' + OnOff(SetUnique));
  OutLn('DEBUG     - ' + OnOff(SetDebug) + '   PRINT     - ' + OnOff(SetPrint));
  OutNL;
  OutLn(Tx('Touches de fonction programm'#130'es :', 'Programmable function keys:'));
  For K := 1 To 9 Do OutLn('F' + IStr(K + 1) + Spaces(6 - Length(IStr(K + 1))) + '- ' + FKey[K]);
End;

Procedure DisplayMemory;
Var K, Bytes : LongInt; S : String;
Begin
  Bytes := 0;
  For K := 0 To NVars - 1 Do
  Begin
    S := PadR(Vars[K].Name, 11);
    If Vars[K].Pub Then S := S + 'pub  ' Else S := S + 'priv ';
    S := S + Vars[K].V.T + '  ';
    Case Vars[K].V.T Of
      'C' :
        Begin
          S := S + '"' + Vars[K].V.S + '"';
          Bytes := Bytes + Length(Vars[K].V.S) + 2;
        End;
      'N' :
        Begin
          S := S + Spaces(MaxI(0, 12 - Length(Trim(NumText(Vars[K].V))))) + Trim(NumText(Vars[K].V)) + '  (' + PadL(FixStr(Vars[K].V.N, 9), 20) + ')';
          Bytes := Bytes + 9;
        End;
      'D' :
        Begin
          S := S + DateText(Round(Vars[K].V.N));
          Bytes := Bytes + 9;
        End;
      'L' :
        Begin
          If Vars[K].V.L Then S := S + '.T.' Else S := S + '.F.';
          Bytes := Bytes + 2;
        End;
    End;
    OutLn(Copy(S, 1, 79));
  End;
  OutLn(PadL(IStr(NVars), 5) + Tx(' variables d'#130'finies, ', ' variables defined, ') + PadL(IStr(Bytes), 6) + Tx(' octets utilis'#130's', ' bytes used'));
  OutLn(PadL(IStr(256 - NVars), 5) + Tx(' variables disponibles, ', ' variables available, ') + PadL(IStr(6000 - Bytes), 6) + Tx(' octets disponibles', ' bytes available'));
End;

{ ---- DIR ---- }

Procedure DirCmd(Mask : String);
Var SR : SearchRec; N, Tot, R : LongInt; F : File; H : Array[0..31] Of Byte; Got : LongInt; S, D : String; Dbf : Boolean;
Begin
  Mask := Trim(Mask);
  Dbf := Mask = '';
  If Dbf Then Mask := '*.DBF';
  D := DirOf(Mask);
  If (D = '') And (SetDefault <> '') Then
  Begin
    D := DefDir;
    Mask := D + Mask;
  End;
  N := 0; Tot := 0;
  If Dbf Then OutLn(Tx('Bases de donn'#130'es    Enr.   Derni'#138're mise '#133' jour  Taille', 'Database Files    # Records   Last Update     Size'));
  FindFirst(Mask, AnyFile - Directory - VolumeID, SR);
  While DosError = 0 Do
  Begin
    Inc(N);
    Tot := Tot + SR.Size;
    If Dbf Then
    Begin
      R := 0;
      S := '';
      Assign(F, D + SR.Name);
      FileMode := 0;
      Reset(F, 1);
      FileMode := 2;
      If IOResult = 0 Then
      Begin
        BlockRead(F, H, 32, Got);
        If (IOResult = 0) And (Got = 32) Then
        Begin
          R := LongAt(H, 4);
          S := DateText(JulDay(1900 + H[1], MaxI(1, H[2]), MaxI(1, H[3])));
        End;
        Close(F);
      End;
      OutLn(PadR(UpStr(SR.Name), 16) + PadL(IStr(R), 9) + '   ' + PadR(S, 14) + PadL(IStr(SR.Size), 8));
    End
    Else
    Begin
      If N Mod 4 = 1 Then
      Begin
        If N > 1 Then OutNL;
      End;
      OutS(PadR(UpStr(SR.Name), 16));
    End;
    FindNext(SR);
    If Interrupted Then Break;
  End;
  If Not Dbf And (N > 0) Then OutNL;
  OutNL;
  OutLn(PadL(IStr(Tot), 8) + Tx(' octets dans ', ' bytes in ') + PadL(IStr(N), 5) + Tx(' fichiers.', ' files.'));
{$IFDEF OS2PC}
  OutLn(PadL(IStr(DiskFree(0)), 8) + Tx(' octets libres sur le disque.', ' bytes remaining on drive.'));
{$ENDIF}
End;

{ TYPE fichier [TO PRINT] }
Procedure TypeCmd(Rest : String);
Var K : LongInt; N : String;
Begin
  SplitClauses(Rest, ' TO ');
  N := FindPath(ClT[0]);
  ToPrint := ClHas('TO') And KwIs(UpStr(ClGet('TO')), 'PRINT');
  If Not FileExists(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    ToPrint := False;
    Exit;
  End;
  If Not TLLoad(N) Then Exit;
  ConPause := Not ToPrint;
  ConLines := 0;
  Interrupted := False;
  For K := 0 To NTL - 1 Do
  Begin
    OutLn(TLGet(K));
    If Interrupted Then Break;
  End;
  ConPause := False;
  TLClear;
  If ToPrint Then PrnFlush;
  ToPrint := False;
End;

{ ==================================================================== }
{ Partie 9 - Operations sur les bases : index, PACK, ZAP, SORT, COPY,  }
{            APPEND FROM, COUNT, SUM, AVERAGE, TOTAL                   }
{ ==================================================================== }

Const
  TmpA = 11;                   { zone interne (source ou destination) }
  TmpB = 12;

{ ' enregistrement(s) <participe>' accorde au nombre ; E = 'Record|<suite>' }
Function RecMsg(N : LongInt; F, E : String) : String;
Var P : LongInt; W, T : String;
Begin
  If Fr Then
  Begin
    If N > 1 Then
    Begin
      W := ' enregistrements';
      If (F <> '') And (F <> ' en moyenne') Then F := F + 's';
    End
    Else W := ' enregistrement';
    RecMsg := W + F;
  End
  Else
  Begin
    P := Pos('|', E);
    W := ' ' + Copy(E, 1, P - 1);
    T := Copy(E, P + 1, 255);
    If N <> 1 Then W := W + 's';
    RecMsg := W + T;
  End;
End;

Procedure Talk(S : String);
Begin
  If SetTalk Then TalkLn(S);
End;

{ demande de confirmation avant d'ecraser un fichier (SET SAFETY ON) }
Function OkOverwrite(N : String) : Boolean;
Begin
  OkOverwrite := True;
  If Not SetSafety Or Not FileExists(N) Then Exit;
  If TestMode Or LineMode Then Exit;
  OkOverwrite := AskYN(MsgRow, ShowName(N) + Tx(' existe d'#130'j'#133', l'''#130'craser ? (O/N) ', ' already exists, overwrite it? (Y/N) '), False);
End;

{ SET INDEX TO liste (fichiers .NDX) pour la zone en cours }
Procedure SetIndexTo(L : String);
Var K, I, A : LongInt; N : String;
Begin
  A := Cur;
  If Not NeedDb Then Exit;
  FlushRec(A);
  CloseIndexes(A);
  L := Trim(L);
  If L = '' Then Exit;
  SplitList(L, ',');
  For K := 0 To NLst - 1 Do
  Begin
    If K >= MaxAreaIdx Then
    Begin
      Fail(28, Tx('Trop d''index.', 'Too many indices.'));
      Break;
    End;
    N := FindPath(DefExt(LstItem[K], '.NDX'));
    I := LoadNdx(A, N);
    If I = 0 Then Break;
    Inc(Area[A].NIdx);
    Area[A].Idx[Area[A].NIdx] := I;
    { la cle doit pouvoir etre calculee dans cette base }
    If TypeOf(Ix[I].Expr) = 'U' Then
    Begin
      Fail(19, Tx('Le fichier index ne correspond pas '#133' la base.', 'Index file does not match database.'));
      Break;
    End;
  End;
  If Area[A].NIdx > 0 Then Area[A].Order := 1;
  Area[A].IPos := -1;
  If ErrNo = 0 Then GoTopA(A);
End;

{ INDEX ON expr TO fichier [UNIQUE] }
Procedure IndexOn(Rest : String);
Var E, N : String; V : TVal; I, A, K : LongInt; Uniq : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' ON TO UNIQUE ');
  E := ClGet('ON');
  N := ClGet('TO');
  Uniq := ClHas('UNIQUE') Or SetUnique;
  If (E = '') Or (N = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  N := DefPath(DefExt(N, '.NDX'));
  If Not OkOverwrite(N) Then Exit;
  FlushRec(A);
  Eval(E, V);
  If ErrNo <> 0 Then Exit;
  If V.T = 'M' Then
  Begin
    Fail(34, Tx('Op'#130'ration invalide sur un champ m'#130'mo.', 'Operation with Memo field invalid.'));
    Exit;
  End;
  If (V.T = 'C') And (Length(V.S) > 100) Then
  Begin
    Fail(23, Tx('Cl'#130' trop longue (100 caract'#138'res au plus).', 'Index is too big (100 char maximum).'));
    Exit;
  End;
  { les index deja ouverts sont fermes (et ecrits) }
  CloseIndexes(A);
  I := FreeIdxSlot;
  If I = 0 Then
  Begin
    Fail(28, Tx('Trop d''index.', 'Too many indices.'));
    Exit;
  End;
  FillChar(Ix[I], SizeOf(Ix[I]), 0);
  Ix[I].Used := True;
  Ix[I].FileName := N;
  Ix[I].Expr := UpStr(E);
  Ix[I].Area := A;
  Ix[I].Unique := Uniq;
  If V.T = 'C' Then
  Begin
    Ix[I].KeyType := 0;
    Ix[I].KeyLen := Length(V.S);
    If Ix[I].KeyLen = 0 Then Ix[I].KeyLen := 1;
  End
  Else
  Begin
    Ix[I].KeyType := 1;
    Ix[I].KeyLen := 8;
  End;
  If Not BuildIndex(I, A) Then
  Begin
    IdxFree(I);
    Exit;
  End;
  If Not SaveNdx(I) Then
  Begin
    IdxFree(I);
    Fail(56, Tx('Ecriture de l''index impossible.', 'Cannot write index file.'));
    Exit;
  End;
  Area[A].NIdx := 1;
  Area[A].Idx[1] := I;
  Area[A].Order := 1;
  Area[A].IPos := -1;
  K := Area[A].RecCount;
  Talk('100% ' + Tx('index'#130'    ', 'indexed    ') + PadL(IStr(K), 8) + RecMsg(K, ' index'#130'', 'Record| indexed'));
  GoTopA(A);
End;

Procedure ReindexArea(A : LongInt);
Var K, I : LongInt;
Begin
  FlushRec(A);
  For K := 1 To Area[A].NIdx Do
  Begin
    I := Area[A].Idx[K];
    If BuildIndex(I, A) Then Dummy := Ord(SaveNdx(I));
    Talk(Tx('Reconstruction de l''index - ', 'Rebuilding index - ') + ShowName(Ix[I].FileName));
    Talk('100% ' + Tx('index'#130'    ', 'indexed    ') + PadL(IStr(Area[A].RecCount), 8) + RecMsg(Area[A].RecCount, ' index'#130'', 'Record| indexed'));
  End;
  Area[A].IPos := -1;
End;

{ PACK : retire les enregistrements effaces }
Procedure PackArea(A : LongInt);
Var R, W, Got, Wr : LongInt;
Begin
  If Area[A].ReadOnly Then
  Begin
    Fail(111, Tx('Ecriture impossible dans un fichier en lecture seule.', 'Cannot write to a read-only file.'));
    Exit;
  End;
  FlushRec(A);
  W := 0;
  With Area[A] Do
  Begin
    For R := 1 To RecCount Do
    Begin
      Seek(AF[A], HdrLen + (R - 1) * RecLen);
      BlockRead(AF[A], Buf^, RecLen, Got);
      If Got <> RecLen Then Break;
      If Buf^[0] <> Ord('*') Then
      Begin
        Inc(W);
        If W <> R Then
        Begin
          Seek(AF[A], HdrLen + (W - 1) * RecLen);
          BlockWrite(AF[A], Buf^, RecLen, Wr);
        End;
      End;
    End;
    RecCount := W;
    Seek(AF[A], HdrLen + RecCount * RecLen);
    Truncate(AF[A]);
    Dummy := IOResult;
    WriteEofMark(A);
    WriteHeader(A);
  End;
  Talk(PadL(IStr(W), 6) + RecMsg(W, ' copi'#130'', 'record| copied'));
  ReindexArea(A);
  GoTopA(A);
End;

Procedure ZapArea(A : LongInt);
Begin
  If Area[A].ReadOnly Then
  Begin
    Fail(111, Tx('Ecriture impossible dans un fichier en lecture seule.', 'Cannot write to a read-only file.'));
    Exit;
  End;
  FlushRec(A);
  Area[A].RecCount := 0;
  Seek(AF[A], Area[A].HdrLen);
  Truncate(AF[A]);
  Dummy := IOResult;
  WriteEofMark(A);
  WriteHeader(A);
  ReindexArea(A);
  GoTopA(A);
End;

{ copie les champs de meme nom de la zone S vers la zone D (deja placee
  sur un enregistrement) }
Procedure CopyFields(S, D : LongInt);
Var K, F : LongInt; V : TVal; T : String;
Begin
  For K := 1 To Area[D].NF Do
  Begin
    F := FindField(S, Area[D].Fld[K].Name);
    If F = 0 Then Continue;
    If Area[S].Fld[F].T = 'M' Then
    Begin
      If Area[D].Fld[K].T = 'M' Then
      Begin
        MemoLoad(S, F);
        If MemoLen > 0 Then MemoStore(D, K);
      End;
      Continue;
    End;
    GetFieldVal(S, F, V);
    If V.T = Area[D].Fld[K].T Then SetFieldVal(D, K, V)
    Else If Area[D].Fld[K].T = 'C' Then
    Begin
      T := Trim(ValText(V));
      If V.T = 'D' Then T := DateText(Round(V.N));
      ValC(V, T);
      SetFieldVal(D, K, V);
    End;
    ErrNo := 0;
  End;
End;

{ structure (NewF) d'apres une liste de champs de la zone A }
Function StructFields(A : LongInt; L : String) : Boolean;
Var K, F : LongInt;
Begin
  StructFields := True;
  If Trim(L) = '' Then
  Begin
    StructOf(A);
    Exit;
  End;
  SplitList(L, ',');
  NewNF := 0;
  For K := 0 To NLst - 1 Do
  Begin
    F := FindField(A, LstItem[K]);
    If F = 0 Then
    Begin
      Fail(12, Tx('Champ inconnu : ', 'Field not found: ') + LstItem[K]);
      StructFields := False;
      Exit;
    End;
    Inc(NewNF);
    NewF[NewNF] := Area[A].Fld[F];
  End;
End;

{ texte SDF ou DELIMITED d'un enregistrement }
Function RecText(A : LongInt; Sdf : Boolean; Dl : Char) : String;
Var K, F : LongInt; S, T : String; V : TVal;
Begin
  S := '';
  For K := 1 To NewNF Do
  Begin
    F := FindField(A, NewF[K].Name);
    If (F = 0) Or (Area[A].Fld[F].T = 'M') Then Continue;
    T := FieldRaw(A, F);
    If Not Sdf Then
    Begin
      GetFieldVal(A, F, V);
      Case Area[A].Fld[F].T Of
        'C' : If Dl = ',' Then T := '"' + RTrim(T) + '"' Else T := Dl + RTrim(T) + Dl;
        'N' : T := Trim(T);
        'D' : T := Trim(T);
        'L' : T := Trim(T);
      End;
      If S <> '' Then S := S + ',';
    End;
    S := S + T;
  End;
  RecText := S;
End;

{ COPY TO fichier [portee] [FIELDS] [FOR] [WHILE] [SDF|DELIMITED [WITH c]]
  [STRUCTURE [EXTENDED]] }
Procedure CopyTo(Rest : String);
Var Sc : TScope; N, Fl, T : String; Sdf, Del, Stru, Ext : Boolean; Dl : Char; Cnt, K, A : LongInt; F : File;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' TO FOR WHILE NEXT ALL REST RECORD FIELDS SDF DELIMITED WITH STRUCTURE EXTENDED TYPE ');
  N := ClGet('TO');
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  Sdf := ClHas('SDF');
  Del := ClHas('DELIMITED');
  If ClHas('TYPE') Then
  Begin
    T := UpStr(ClGet('TYPE'));
    If T = 'SDF' Then Sdf := True Else If KwIs(T, 'DELIMITED') Then Del := True;
  End;
  Stru := ClHas('STRUCTURE');
  Ext := ClHas('EXTENDED');
  Dl := ',';
  If ClHas('WITH') Then
  Begin
    T := Trim(ClGet('WITH'));
    If UpStr(T) = 'BLANK' Then Dl := ' ' Else If T <> '' Then Dl := T[1];
    If Dl = ' ' Then Dl := ',';
  End;
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  If Not StructFields(A, ClGet('FIELDS')) Then Exit;
  If Sdf Or Del Then N := DefExt(N, '.TXT') Else N := DefExt(N, '.DBF');
  N := DefPath(N);
  If Not OkOverwrite(N) Then Exit;
  FlushRec(A);
  If Stru And Ext Then
  Begin
    { structure etendue : une base qui decrit les champs }
    StructOf(A);
    K := NewNF;
    NewNF := 4;
    NewF[1].Name := 'FIELD_NAME'; NewF[1].T := 'C'; NewF[1].Len := 10; NewF[1].Dec := 0;
    NewF[2].Name := 'FIELD_TYPE'; NewF[2].T := 'C'; NewF[2].Len := 1; NewF[2].Dec := 0;
    NewF[3].Name := 'FIELD_LEN'; NewF[3].T := 'N'; NewF[3].Len := 3; NewF[3].Dec := 0;
    NewF[4].Name := 'FIELD_DEC'; NewF[4].T := 'N'; NewF[4].Len := 3; NewF[4].Dec := 0;
    If Not CreateDbfFile(N) Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    T := OpenDbf(TmpA, N, False);
    If T <> '' Then
    Begin
      Fail(29, T);
      Exit;
    End;
    For Cnt := 1 To K Do
    Begin
      AppendBlankRec(TmpA);
      SetFieldRaw(TmpA, 1, Area[A].Fld[Cnt].Name);
      SetFieldRaw(TmpA, 2, Area[A].Fld[Cnt].T);
      SetFieldRaw(TmpA, 3, PadL(IStr(Area[A].Fld[Cnt].Len), 3));
      SetFieldRaw(TmpA, 4, PadL(IStr(Area[A].Fld[Cnt].Dec), 3));
      FlushRec(TmpA);
    End;
    CloseArea(TmpA);
    Exit;
  End;
  If Stru Then
  Begin
    If Not CreateDbfFile(N) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  Cnt := 0;
  If Sdf Or Del Then
  Begin
    Assign(F, N);
    Rewrite(F, 1);
    If IOResult <> 0 Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    ScopeStart(Sc, True);
    While ScopeNext(Sc) Do
    Begin
      FileWriteStr(F, RecText(A, Sdf, Dl) + #13#10);
      Inc(Cnt);
    End;
    FileWriteStr(F, #26);
    Close(F);
    Dummy := IOResult;
  End
  Else
  Begin
    For K := 1 To NewNF Do ;
    If Not CreateDbfFile(N) Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    T := OpenDbf(TmpA, N, False);
    If T <> '' Then
    Begin
      Fail(29, T);
      Exit;
    End;
    ScopeStart(Sc, True);
    While ScopeNext(Sc) Do
    Begin
      AppendBlankRec(TmpA);
      CopyFields(A, TmpA);
      If RecDeleted(A) Then SetDeletedMark(TmpA, True);
      FlushRec(TmpA);
      Inc(Cnt);
    End;
    CloseArea(TmpA);
  End;
  Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' copi'#130'', 'record| copied'));
End;

{ lit une ligne d'un fichier texte ouvert (APPEND FROM SDF/DELIMITED) }
Var
  TxtBuf : Array[0..8191] Of Byte;
  TxtN, TxtP : LongInt;

Function ReadTextLine(Var F : File; Var S : String) : Boolean;
Var C : Byte; Got : LongInt;
Begin
  S := '';
  ReadTextLine := False;
  Repeat
    If TxtP >= TxtN Then
    Begin
      BlockRead(F, TxtBuf, SizeOf(TxtBuf), Got);
      If IOResult <> 0 Then Got := 0;
      TxtN := Got; TxtP := 0;
      If Got = 0 Then
      Begin
        ReadTextLine := S <> '';
        Exit;
      End;
    End;
    C := TxtBuf[TxtP];
    Inc(TxtP);
    If C = 10 Then
    Begin
      ReadTextLine := True;
      Exit;
    End;
    If C = 26 Then
    Begin
      TxtP := TxtN;
      ReadTextLine := S <> '';
      Exit;
    End;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

{ remplit l'enregistrement de la zone A d'apres une ligne SDF/DELIMITED }
Procedure FillFromText(A : LongInt; S : String; Sdf : Boolean; Dl : Char);
Var K, P, Q : LongInt; T : String; V : TVal; D : Double;
Begin
  P := 1;
  For K := 1 To Area[A].NF Do
  Begin
    If Area[A].Fld[K].T = 'M' Then Continue;
    If Sdf Then
    Begin
      T := Copy(S, P, Area[A].Fld[K].Len);
      P := P + Area[A].Fld[K].Len;
    End
    Else
    Begin
      While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
      T := '';
      If (P <= Length(S)) And ((S[P] = '"') Or (S[P] = Dl) And (Dl <> ',')) Then
      Begin
        Q := P + 1;
        While (Q <= Length(S)) And (S[Q] <> S[P]) Do Inc(Q);
        T := Copy(S, P + 1, Q - P - 1);
        P := Q + 1;
        While (P <= Length(S)) And (S[P] <> ',') Do Inc(P);
        Inc(P);
      End
      Else
      Begin
        Q := P;
        While (Q <= Length(S)) And (S[Q] <> ',') Do Inc(Q);
        T := Trim(Copy(S, P, Q - P));
        P := Q + 1;
      End;
    End;
    Case Area[A].Fld[K].T Of
      'N' :
        Begin
          If Not ParseNum(Trim(T), D) Then D := 0;
          ValN(V, D, 0, 0);
          SetFieldVal(A, K, V);
          ErrNo := 0;
        End;
      'D' :
        Begin
          If Length(Trim(T)) = 8 Then ValD(V, StoD(Trim(T))) Else ValD(V, MaxI(0, ParseDate(T)));
          SetFieldVal(A, K, V);
        End;
      'L' :
        Begin
          T := Trim(T) + ' ';
          ValL(V, UpA(T[1]) In ['T', 'Y', 'O']);
          SetFieldVal(A, K, V);
        End;
    Else
      SetFieldRaw(A, K, T);
    End;
  End;
End;

{ APPEND FROM fichier [FOR] [SDF|DELIMITED [WITH c]] }
Procedure AppendFrom(Rest : String);
Var N, T, E : String; Sdf, Del : Boolean; Dl : Char; Cnt, A : LongInt; F : File; Sv : LongInt; Ok : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' FROM FOR SDF DELIMITED WITH TYPE ');
  N := ClGet('FROM');
  Sdf := ClHas('SDF');
  Del := ClHas('DELIMITED');
  If ClHas('TYPE') Then
  Begin
    T := UpStr(ClGet('TYPE'));
    If T = 'SDF' Then Sdf := True Else If KwIs(T, 'DELIMITED') Then Del := True;
  End;
  Dl := ',';
  If ClHas('WITH') Then
  Begin
    T := Trim(ClGet('WITH'));
    If (T <> '') And (UpStr(T) <> 'BLANK') Then Dl := T[1];
  End;
  E := ClGet('FOR');
  If Sdf Or Del Then N := DefExt(N, '.TXT') Else N := DefExt(N, '.DBF');
  N := FindPath(N);
  If Not FileExists(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  FlushRec(A);
  Cnt := 0;
  If Sdf Or Del Then
  Begin
    Assign(F, N);
    FileMode := 0;
    Reset(F, 1);
    FileMode := 2;
    If IOResult <> 0 Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    TxtN := 0; TxtP := 0;
    While ReadTextLine(F, T) Do
    Begin
      If Trim(T) = '' Then Continue;
      AppendBlankRec(A);
      FillFromText(A, T, Sdf, Dl);
      If E <> '' Then
        If Not EvalBool(E) Then
        Begin
          { annule : enregistrement retire }
          FlushRec(A);
          Area[A].RecCount := Area[A].RecCount - 1;
          WriteEofMark(A);
          WriteHeader(A);
          ReindexArea(A);
          Continue;
        End;
      FlushRec(A);
      Inc(Cnt);
      If ErrNo <> 0 Then Break;
    End;
    Close(F);
  End
  Else
  Begin
    T := OpenDbf(TmpA, N, True);
    If T <> '' Then
    Begin
      Fail(29, T);
      Exit;
    End;
    Sv := Cur;
    ReadRec(TmpA, 1);
    While (Area[TmpA].RecNo <= Area[TmpA].RecCount) And (ErrNo = 0) Do
    Begin
      Ok := True;
      If SetDeleted And RecDeleted(TmpA) Then Ok := False;
      If Ok And (E <> '') Then
      Begin
        Cur := TmpA;
        Ok := EvalBool(E);
        Cur := Sv;
      End;
      If Ok Then
      Begin
        AppendBlankRec(A);
        CopyFields(TmpA, A);
        If RecDeleted(TmpA) Then SetDeletedMark(A, True);
        FlushRec(A);
        Inc(Cnt);
      End;
      ReadRec(TmpA, Area[TmpA].RecNo + 1);
    End;
    Cur := Sv;
    CloseArea(TmpA);
  End;
  Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' ajout'#130'', 'record| added'));
  GoBottomA(A);
End;

{ SORT TO fichier ON champ [/A] [/D] [/C] [, ...] [portee] [FOR] [WHILE] }
Procedure SortTo(Rest : String);
Var Sc : TScope; N, T, K1 : String; NK, K, J, F, Cnt, A, L, R : LongInt;
  KF : Array[1..16] Of LongInt; KD, KC : Array[1..16] Of Boolean; V : TVal; S, U : String;
  Recs : PLongs; Desc : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' TO ON FOR WHILE NEXT ALL REST RECORD ASCENDING DESCENDING ');
  N := ClGet('TO');
  T := ClGet('ON');
  Desc := ClHas('DESCENDING');
  If (N = '') Or (T = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  SplitList(T, ',');
  NK := 0;
  For K := 0 To NLst - 1 Do
  Begin
    K1 := UpStr(LstItem[K]);
    Inc(NK);
    If NK > 16 Then Break;
    KD[NK] := Desc; KC[NK] := False;
    While Pos('/', K1) > 0 Do
    Begin
      J := Pos('/', K1);
      U := Copy(K1, J + 1, 255);
      K1 := Copy(K1, 1, J - 1) + ' ';
      If Pos('D', U) > 0 Then KD[NK] := True;
      If Pos('A', U) > 0 Then KD[NK] := False;
      If Pos('C', U) > 0 Then KC[NK] := True;
    End;
    KF[NK] := FindField(A, Trim(K1));
    If (KF[NK] = 0) Or (Area[A].Fld[KF[NK]].T = 'M') Then
    Begin
      Fail(12, Tx('Champ inconnu : ', 'Field not found: ') + Trim(K1));
      Exit;
    End;
  End;
  N := DefPath(DefExt(N, '.DBF'));
  If UpStr(N) = UpStr(Area[A].FileName) Then
  Begin
    Fail(7, Tx('Le fichier existe d'#130'j'#133'.', 'File already exists.'));
    Exit;
  End;
  If Not OkOverwrite(N) Then Exit;
  FlushRec(A);
  { cles composees de chaque enregistrement retenu }
  L := 0;
  For K := 1 To NK Do
    Case Area[A].Fld[KF[K]].T Of
      'N' : L := L + 32;
      'D' : L := L + 8;
      'L' : L := L + 1;
    Else
      L := L + Area[A].Fld[KF[K]].Len;
    End;
  If L > 250 Then L := 250;
  SortLen := L;
  SortNum := False;
  R := Area[A].RecCount + 1;
  GetMem(SortKeys, R * L + 8);
  GetMem(SortIdx, R * 4 + 8);
  GetMem(SortTmp, R * 4 + 8);
  GetMem(Recs, R * 4 + 8);
  Cnt := 0;
  ScopeStart(Sc, True);
  While ScopeNext(Sc) Do
  Begin
    S := '';
    For K := 1 To NK Do
    Begin
      F := KF[K];
      GetFieldVal(A, F, V);
      Case V.T Of
        'N' :
          Begin
            U := PadL(FixStr(Abs(V.N), 6), 31);
            For J := 1 To Length(U) Do If U[J] = ' ' Then U[J] := '0';
            If V.N < 0 Then
            Begin
              For J := 1 To Length(U) Do If IsDigit(U[J]) Then U[J] := Chr(57 - Ord(U[J]) + 48);
              U := '0' + U;
            End
            Else U := '1' + U;
          End;
        'D' : U := DtoS(Round(V.N));
        'L' : If V.L Then U := 'T' Else U := 'F';
      Else
        Begin
          U := V.S;
          If KC[K] Then U := Up850(U);
        End;
      End;
      If KD[K] Then For J := 1 To Length(U) Do U[J] := Chr(255 - Ord(U[J]));
      S := S + U;
    End;
    S := PadR(S, L);
    Move(S[1], SortKeys^[Cnt * L], L);
    SortIdx^[Cnt] := Cnt;
    Recs^[Cnt] := Area[A].RecNo;
    Inc(Cnt);
  End;
  If ErrNo = 0 Then
  Begin
    MergeSort(Cnt);
    StructOf(A);
    If CreateDbfFile(N) Then
    Begin
      T := OpenDbf(TmpA, N, False);
      If T = '' Then
      Begin
        For K := 0 To Cnt - 1 Do
        Begin
          ReadRec(A, Recs^[SortIdx^[K]]);
          AppendBlankRec(TmpA);
          CopyFields(A, TmpA);
          If RecDeleted(A) Then SetDeletedMark(TmpA, True);
          FlushRec(TmpA);
        End;
        CloseArea(TmpA);
        Talk('100% ' + Tx('tri'#130'    ', 'sorted     ') + PadL(IStr(Cnt), 8) + RecMsg(Cnt, ' tri'#130'', 'Record| sorted'));
      End
      Else Fail(29, T);
    End
    Else Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
  End;
  FreeMem(SortKeys, R * L + 8);
  FreeMem(SortIdx, R * 4 + 8);
  FreeMem(SortTmp, R * 4 + 8);
  FreeMem(Recs, R * 4 + 8);
  GoTopA(A);
End;

{ COUNT, SUM, AVERAGE : Kind 0, 1, 2 }
Procedure Aggregate(Rest : String; Kind : LongInt);
Var Sc : TScope; Ex : Array[0..31] Of String; Tot : Array[0..31] Of Double; Dc : Array[0..31] Of LongInt;
  NEx, K, Cnt : LongInt; V : TVal; ToL, H, L : String;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' TO FOR WHILE NEXT ALL REST RECORD ');
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  ToL := ClGet('TO');
  NEx := 0;
  If Kind > 0 Then
  Begin
    If ClT[0] <> '' Then
    Begin
      SplitList(ClT[0], ',');
      For K := 0 To NLst - 1 Do
        If NEx <= 31 Then
        Begin
          Ex[NEx] := LstItem[K];
          Inc(NEx);
        End;
    End
    Else
      For K := 1 To Area[Cur].NF Do
        If (Area[Cur].Fld[K].T = 'N') And (NEx <= 31) Then
        Begin
          Ex[NEx] := Area[Cur].Fld[K].Name;
          Inc(NEx);
        End;
  End;
  For K := 0 To 31 Do
  Begin
    Tot[K] := 0;
    Dc[K] := 0;
  End;
  Cnt := 0;
  ScopeStart(Sc, True);
  While ScopeNext(Sc) Do
  Begin
    Inc(Cnt);
    For K := 0 To NEx - 1 Do
    Begin
      Eval(Ex[K], V);
      If ErrNo <> 0 Then Break;
      If V.T <> 'N' Then
      Begin
        Fail(27, Tx('Expression non num'#130'rique.', 'Not a numeric expression.'));
        Break;
      End;
      Tot[K] := Tot[K] + V.N;
      If V.D > Dc[K] Then Dc[K] := V.D;
    End;
    If ErrNo <> 0 Then Break;
  End;
  If ErrNo <> 0 Then Exit;
  If Kind = 0 Then
  Begin
    Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, '', 'record|'));
    If ToL <> '' Then
    Begin
      ValN(V, Cnt, 10, 0);
      StoreVar(ToL, V);
    End;
    Exit;
  End;
  If Kind = 1 Then Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' additionn'#130'', 'record| summed'))
  Else Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' en moyenne', 'record| averaged'));
  H := ''; L := '';
  For K := 0 To NEx - 1 Do
  Begin
    If Kind = 2 Then
    Begin
      If Cnt > 0 Then Tot[K] := Tot[K] / Cnt;
      Dc[K] := MaxI(Dc[K], SetDecimals);
    End;
    ValN(V, Tot[K], 10, Dc[K]);
    H := H + PadL(UpStr(Copy(Ex[K], 1, 10)), MaxI(10, Length(NumText(V)))) + ' ';
    L := L + PadL(Trim(NumText(V)), MaxI(10, Length(NumText(V)))) + ' ';
  End;
  If SetTalk Then
  Begin
    If SetHeading Then TalkLn(RTrim(H));
    TalkLn(RTrim(L));
  End;
  If ToL <> '' Then
  Begin
    SplitList(ToL, ',');
    For K := 0 To MinI(NLst, NEx) - 1 Do
    Begin
      ValN(V, Tot[K], 10, Dc[K]);
      StoreVar(LstItem[K], V);
    End;
  End;
End;

{ TOTAL ON cle TO fichier [FIELDS liste] [portee] [FOR] [WHILE] }
Procedure TotalOn(Rest : String);
Var Sc : TScope; N, E, Fl, T, LastK, KS : String; A, K, F, Cnt : LongInt; V, W : TVal;
  Sum : Array[1..MaxFlds] Of Boolean; Have : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' ON TO FIELDS FOR WHILE NEXT ALL REST RECORD ');
  E := ClGet('ON');
  N := ClGet('TO');
  Fl := ClGet('FIELDS');
  If (E = '') Or (N = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  N := DefPath(DefExt(N, '.DBF'));
  If Not OkOverwrite(N) Then Exit;
  StructOf(A);
  K := 0;
  For F := 1 To NewNF Do
    If NewF[F].T <> 'M' Then
    Begin
      Inc(K);
      NewF[K] := NewF[F];
    End;
  NewNF := K;
  For F := 1 To MaxFlds Do Sum[F] := False;
  If Fl <> '' Then
  Begin
    SplitList(Fl, ',');
    For K := 0 To NLst - 1 Do
    Begin
      F := FindField(A, LstItem[K]);
      If F > 0 Then Sum[F] := True;
    End;
  End
  Else
    For F := 1 To Area[A].NF Do Sum[F] := Area[A].Fld[F].T = 'N';
  If Not CreateDbfFile(N) Then
  Begin
    Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  T := OpenDbf(TmpA, N, False);
  If T <> '' Then
  Begin
    Fail(29, T);
    Exit;
  End;
  FlushRec(A);
  Have := False;
  LastK := '';
  Cnt := 0;
  ScopeStart(Sc, True);
  While ScopeNext(Sc) Do
  Begin
    Eval(E, V);
    If ErrNo <> 0 Then Break;
    KS := V.T + ValText(V);
    If Not Have Or (KS <> LastK) Then
    Begin
      If Have Then FlushRec(TmpA);
      AppendBlankRec(TmpA);
      CopyFields(A, TmpA);
      Have := True;
      LastK := KS;
      Inc(Cnt);
    End
    Else
    Begin
      For F := 1 To Area[A].NF Do
        If Sum[F] And (Area[A].Fld[F].T = 'N') Then
        Begin
          K := FindField(TmpA, Area[A].Fld[F].Name);
          If K = 0 Then Continue;
          GetFieldVal(A, F, V);
          GetFieldVal(TmpA, K, W);
          W.N := W.N + V.N;
          SetFieldVal(TmpA, K, W);
          If ErrNo = 39 Then ErrNo := 0;
        End;
    End;
  End;
  If Have Then FlushRec(TmpA);
  CloseArea(TmpA);
  Talk(PadL(IStr(Sc.Count), 6) + RecMsg(Sc.Count, ' additionn'#130'', 'record| summed'));
  Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' produit', 'record| generated'));
End;

{ ==================================================================== }
{ Partie 10 - Ecrans pleins : editeur de texte, @ SAY/GET et READ,     }
{             EDIT/APPEND, BROWSE, structure (CREATE, MODIFY STRUCTURE)}
{ ==================================================================== }

Procedure RefreshBottom(Mode, Nav, Msg : String);
Begin
  StatMode := Mode;
  If SetStatus Then DrawBottom(Nav, Msg);
End;

{ ---- editeur de texte (MODIFY COMMAND, memos) : lignes TL ---- }

{ rend Vrai si le texte doit etre enregistre }
Function TextEditor(Title : String; Top0 : LongInt) : Boolean;
Var Row, Col, Top, Left, H, K, Y, I : LongInt; S, T : String; Done, Changed : Boolean;
Begin
  TextEditor := False;
  If NTL = 0 Then TLAdd('');
  Row := 0; Col := 1; Top := 0; Left := 0;
  H := StatRow - Top0;
  If Not SetStatus Then H := ScrH - Top0;
  Done := False;
  Changed := False;
  FillR(0, 0, ScrW - 1, ScrH - 1, ' ', AtNorm);
  PutS(0, 0, PadR(Tx(' ^W : enregistrer   '#144'chap : abandonner   ^Y : effacer la ligne   ^N : ins'#130'rer',
    ' ^W: save   Esc: abandon   ^Y: delete line   ^N: insert line   ^T: delete word'), 80), $70);
  Repeat
    If Row < 0 Then Row := 0;
    If Row >= NTL Then Row := NTL - 1;
    If Col < 1 Then Col := 1;
    If Col > 255 Then Col := 255;
    If Row < Top Then Top := Row;
    If Row >= Top + H Then Top := Row - H + 1;
    If Col - 1 < Left Then Left := Col - 1;
    If Col - 1 >= Left + ScrW Then Left := Col - ScrW;
    For Y := 0 To H - 1 Do
    Begin
      If Top + Y < NTL Then S := Copy(TLGet(Top + Y), Left + 1, ScrW) Else S := '';
      PutS(0, Top0 + Y, PadR(S, ScrW), AtNorm);
    End;
    StatInfo := Tx('Ligne : ', 'Line: ') + IStr(Row + 1) + ' Col: ' + IStr(Col);
    RefreshBottom(Title, '', '');
    StatInfo := '';
    CurX := Col - 1 - Left; CurY := Top0 + Row - Top; CurOn := True;
    K := GetKey;
    S := TLGet(Row);
    Case K Of
      kUp, kCtE : Dec(Row);
      kDown, kCtX : Inc(Row);
      kLeft, kCtS :
        If Col > 1 Then Dec(Col)
        Else If Row > 0 Then
        Begin
          Dec(Row);
          Col := Length(TLGet(Row)) + 1;
        End;
      kRight, kCtD : Inc(Col);
      kHome : Col := 1;
      kEnd : Col := Length(S) + 1;
      kPgUp, kCtR : Row := Row - H;
      kPgDn, kCtC : Row := Row + H;
      kCtPgUp : Begin Row := 0; Col := 1; End;
      kCtPgDn : Begin Row := NTL - 1; Col := Length(TLGet(Row)) + 1; End;
      kCtLeft, kCtA :
        Begin
          While (Col > 1) And (Col - 1 <= Length(S)) And (S[Col - 1] = ' ') Do Dec(Col);
          While (Col > 1) And (Col - 1 <= Length(S)) And (S[Col - 1] <> ' ') Do Dec(Col);
        End;
      kCtRight, kCtF :
        Begin
          While (Col <= Length(S)) And (S[Col] <> ' ') Do Inc(Col);
          While (Col <= Length(S)) And (S[Col] = ' ') Do Inc(Col);
        End;
      kEnter :
        Begin
          If InsMode Then
          Begin
            T := Copy(S, Col, 255);
            S := Copy(S, 1, Col - 1);
            TLSet(Row, S);
            { garde l'indentation }
            I := 0;
            While (I < Length(S)) And (S[I + 1] = ' ') Do Inc(I);
            TLInsert(Row + 1, Spaces(I) + T);
            Inc(Row);
            Col := I + 1;
            Changed := True;
          End
          Else
          Begin
            If Row = NTL - 1 Then TLAdd('');
            Inc(Row);
            Col := 1;
          End;
        End;
      kBS :
        If Col > 1 Then
        Begin
          If Col - 1 <= Length(S) Then Delete(S, Col - 1, 1);
          TLSet(Row, S);
          Dec(Col);
          Changed := True;
        End
        Else If Row > 0 Then
        Begin
          T := TLGet(Row - 1);
          Col := Length(T) + 1;
          TLSet(Row - 1, Copy(T + S, 1, 255));
          TLDelete(Row);
          Dec(Row);
          Changed := True;
        End;
      kDel, kCtG :
        Begin
          If Col <= Length(S) Then
          Begin
            Delete(S, Col, 1);
            TLSet(Row, S);
          End
          Else If Row < NTL - 1 Then
          Begin
            TLSet(Row, Copy(PadR(S, Col - 1) + TLGet(Row + 1), 1, 255));
            TLDelete(Row + 1);
          End;
          Changed := True;
        End;
      kCtY :
        Begin
          If NTL > 1 Then TLDelete(Row) Else TLSet(0, '');
          Col := 1;
          Changed := True;
        End;
      kCtN :
        Begin
          TLInsert(Row, '');
          Col := 1;
          Changed := True;
        End;
      kCtT :
        Begin
          I := Col;
          While (I <= Length(S)) And (S[I] <> ' ') Do Inc(I);
          While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
          Delete(S, Col, I - Col);
          TLSet(Row, S);
          Changed := True;
        End;
      kCtW, kCtEnd :
        Begin
          TextEditor := True;
          Done := True;
        End;
      kEsc :
        Begin
          If Not Changed Then Done := True
          Else If AskYN(MsgRow, Tx('Abandonner les modifications ? (O/N) ', 'Are you sure you want to abandon operation? (Y/N) '), False) Then Done := True;
        End;
      kTab :
        Begin
          S := PadR(S, Col - 1);
          Repeat
            Insert(' ', S, Col);
            Inc(Col);
          Until (Col - 1) Mod 4 = 0;
          TLSet(Row, Copy(S, 1, 255));
          Changed := True;
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        S := PadR(S, Col - 1);
        If InsMode Or (Col > Length(S)) Then Insert(Chr(K), S, Col) Else S[Col] := Chr(K);
        TLSet(Row, Copy(S, 1, 255));
        Inc(Col);
        Changed := True;
      End;
    End;
  Until Done Or Quit;
  CurOn := False;
End;

{ MODIFY COMMAND fichier }
Procedure ModifyCommand(N : String);
Begin
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  If ExtOf(N) = '' Then N := N + '.PRG';
  If FileExists(FindPath(N)) Then N := FindPath(N) Else N := DefPath(N);
  If FileExists(N) Then Dummy := Ord(TLLoad(N)) Else TLClear;
  If TextEditor('MODIFY COMMAND', 1) Then
  Begin
    If FileExists(N) Then Dummy := Ord(CopyFileTo(N, ChangeExt(N, '.BAK')));
    If Not TLSave(N) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
  End;
  TLClear;
End;

{ edite le memo du champ F de la zone A }
Procedure EditMemo(A, F : LongInt);
Begin
  If Not Area[A].MemoOpen Then
  Begin
    Fail(41, Tx('Le fichier .DBT ne peut pas '#136'tre ouvert.', '.DBT file cannot be opened.'));
    Exit;
  End;
  SaveScreen;
  MemoLoad(A, F);
  MemoToLines(0);
  If TextEditor(Tx('Edite : ', 'Edit: ') + Area[A].Fld[F].Name, 1) Then
  Begin
    LinesToMemo;
    MemoStore(A, F);
  End;
  TLClear;
  RestoreScreen;
End;

{ ---- @ ... SAY ... GET, READ ---- }

Type
  TGet = Record
    Row, Col : LongInt;
    Name : String[24];
    Pic : String[60];
    RLo, RHi : String[60];
  End;

Var
  Gets : Array[0..MaxGets - 1] Of TGet;
  NGets : LongInt;
  ReadAborted : Boolean;

{ valeur de la cible d'un GET : champ (A, F) ou variable }
Function GetTarget(Var G : TGet; Var A, F, VI : LongInt) : Boolean;
Var N, Al : String; P : LongInt;
Begin
  GetTarget := False;
  A := Cur; F := 0; VI := -1;
  N := UpStr(Trim(G.Name));
  P := Pos('->', N);
  If P > 0 Then
  Begin
    Al := Copy(N, 1, P - 1);
    N := Copy(N, P + 2, 255);
    If Al = 'M' Then
    Begin
      VI := FindVar(N);
      GetTarget := VI >= 0;
      Exit;
    End;
    A := AreaByName(Al);
    If A = 0 Then Exit;
  End;
  If Area[A].Used Then F := FindField(A, N);
  If F > 0 Then
  Begin
    GetTarget := True;
    Exit;
  End;
  VI := FindVar(N);
  GetTarget := VI >= 0;
End;

Procedure GetValue(Var G : TGet; Var V : TVal);
Var A, F, VI : LongInt;
Begin
  ValL(V, False);
  V.T := 'U';
  If Not GetTarget(G, A, F, VI) Then Exit;
  If F > 0 Then GetFieldVal(A, F, V) Else V := Vars[VI].V;
End;

Procedure GetTplOf(Var G : TGet; Var V : TVal; Var Fn, Tpl : String);
Var A, F, VI, L : LongInt;
Begin
  PicSplit(G.Pic, Fn, Tpl);
  If Tpl = '' Then
  Begin
    Dummy := Ord(GetTarget(G, A, F, VI));
    If F > 0 Then Tpl := DefTpl(Area[A].Fld[F].T, Area[A].Fld[F].Len, Area[A].Fld[F].Dec, Fn)
    Else
    Begin
      Case V.T Of
        'C' : Begin L := Length(V.S); If L = 0 Then L := 1; Tpl := Rep('X', L); End;
        'N' :
          Begin
            L := Length(Trim(NumText(V)));
            If L < 10 Then L := 10;
            If V.D > 0 Then Tpl := Rep('9', L - V.D - 1) + '.' + Rep('9', V.D) Else Tpl := Rep('9', L);
          End;
      Else
        Tpl := DefTpl(V.T, 0, 0, Fn);
      End;
    End;
  End
  Else If (V.T = 'C') And (Pos('R', Fn) = 0) And (Length(Tpl) < Length(V.S)) And False Then ;
  If (V.T = 'C') And (Pos('R', Fn) = 0) And (Length(Tpl) < Length(V.S)) Then
    { gabarit plus court que la valeur : la fin garde le dernier caractere }
    Tpl := Tpl + Rep(Tpl[Length(Tpl)], 0);
End;

Procedure DrawGet(Var G : TGet; Attr : LongInt);
Var V : TVal; Fn, Tpl, S : String;
Begin
  GetValue(G, V);
  If V.T = 'U' Then Exit;
  GetTplOf(G, V, Fn, Tpl);
  If V.T = 'M' Then S := V.S Else S := EditText(V, Tpl, Fn);
  If SetDelimiters Then
  Begin
    PutC(G.Col - 1, G.Row, SetDelimChars[1], AtNorm);
    PutC(G.Col + Length(S), G.Row, SetDelimChars[2], AtNorm);
  End;
  PutS(G.Col, G.Row, S, Attr);
End;

Procedure DrawGets;
Var K : LongInt;
Begin
  For K := 0 To NGets - 1 Do DrawGet(Gets[K], AtEnh);
End;

{ edite le GET K ; rend la touche de sortie }
Function EditOneGet(K : LongInt) : LongInt;
Var G : TGet; V, W : TVal; Fn, Tpl, S : String; A, F, VI, Key : LongInt; Ok : Boolean; Lo, Hi : TVal;
Begin
  G := Gets[K];
  GetValue(G, V);
  If V.T = 'U' Then
  Begin
    Fail(12, Tx('Variable inconnue : ', 'Variable not found: ') + G.Name);
    EditOneGet := kEsc;
    Exit;
  End;
  Dummy := Ord(GetTarget(G, A, F, VI));
  If V.T = 'M' Then
  Begin
    PutS(G.Col, G.Row, V.S, $70);
    CurX := G.Col; CurY := G.Row; CurOn := True;
    Key := GetKey;
    If (Key = kCtHome) Or (Key = kCtPgDn) Then
    Begin
      EditMemo(A, F);
      Key := kNone;
    End;
    EditOneGet := Key;
    DrawGet(G, AtEnh);
    Exit;
  End;
  GetTplOf(G, V, Fn, Tpl);
  S := EditText(V, Tpl, Fn);
  Repeat
    Key := GetEdit(G.Col, G.Row, S, Tpl, Fn, V.T, $70);
    If Key = kEsc Then Break;
    W := V;
    Ok := EditValue(S, Tpl, Fn, W);
    If Not Ok Then
    Begin
      If V.T = 'D' Then SetMsg(Tx('Date invalide. (Appuyez sur Echap)', 'Invalid date. (press SPACE)'))
      Else SetMsg(Tx('Valeur invalide.', 'Invalid input.'));
      Beep;
      Continue;
    End;
    If (G.RLo <> '') Or (G.RHi <> '') Then
    Begin
      Eval(G.RLo, Lo);
      Eval(G.RHi, Hi);
      If (ErrNo = 0) And (Lo.T = W.T) And (Hi.T = W.T) And (W.T In ['N', 'D']) Then
        If (W.N < Lo.N) Or (W.N > Hi.N) Then
        Begin
          SetMsg('RANGE ' + Tx('de ', 'is ') + Trim(ValText(Lo)) + Tx(' '#133' ', ' to ') + Trim(ValText(Hi)) + Tx(' (appuyez sur une touche)', ' (press SPACE)'));
          Beep;
          Continue;
        End;
      ErrNo := 0;
    End;
    { garde la valeur }
    If F > 0 Then SetFieldVal(A, F, W) Else Vars[VI].V := W;
    If ErrNo = 39 Then ErrNo := 0;
    Break;
  Until Quit;
  EditOneGet := Key;
  DrawGet(G, AtEnh);
End;

{ READ : edite les GET en attente }
Procedure ReadGets;
Var K, Key : LongInt; Done : Boolean;
Begin
  ReadAborted := False;
  If NGets = 0 Then Exit;
  DrawGets;
  K := 0;
  Done := False;
  Repeat
    Key := EditOneGet(K);
    If ErrNo <> 0 Then Break;
    ReadKeyCode := InkeyCode(Key);
    Case Key Of
      kUp, kShTab, kCtE : If K > 0 Then Dec(K);
      kDown, kEnter, kAuto, kTab, kCtX, kNone :
        Begin
          Inc(K);
          If K >= NGets Then Done := True;
        End;
      kPgUp, kPgDn, kCtW, kCtEnd, kCtC, kCtR : Done := True;
      kEsc :
        Begin
          ReadAborted := True;
          Done := True;
        End;
    End;
  Until Done Or Quit;
  NGets := 0;
  CurOn := False;
End;

{ @ ligne, colonne [SAY expr [PICTURE p]] [GET var [PICTURE p] [RANGE a, b]]
  | CLEAR [TO l, c] | TO l, c [DOUBLE] }
Procedure AtCmd(Rest : String);
Var R, C, R2, C2 : Double; S, T : String; V : TVal; Pic : String; K, Y, X : LongInt;
Begin
  SplitClauses(Rest, ' SAY GET PICTURE RANGE CLEAR TO DOUBLE ');
  SplitList(ClT[0], ',');
  If NLst < 2 Then
  Begin
    ErrSyntax;
    Exit;
  End;
  T := LstItem[1];
  If Not EvalNum(LstItem[0], R) Then Exit;
  If Not EvalNum(T, C) Then Exit;
  Y := Round(R); X := Round(C);
  SayRow := Y; SayCol := X;
  If ClHas('CLEAR') Then
  Begin
    If ClHas('TO') Then
    Begin
      SplitList(ClGet('TO'), ',');
      If (NLst < 2) Or Not EvalNum(LstItem[0], R2) Or Not EvalNum(LstItem[1], C2) Then
      Begin
        If ErrNo = 0 Then ErrSyntax;
        Exit;
      End;
      FillR(X, Y, Round(C2), Round(R2), ' ', AtNorm);
    End
    Else FillR(X, Y, ScrW - 1, Y, ' ', AtNorm);
    Exit;
  End;
  If ClHas('TO') And Not ClHas('SAY') And Not ClHas('GET') Then
  Begin
    SplitList(ClGet('TO'), ',');
    If (NLst < 2) Or Not EvalNum(LstItem[0], R2) Or Not EvalNum(LstItem[1], C2) Then
    Begin
      If ErrNo = 0 Then ErrSyntax;
      Exit;
    End;
    If (Round(R2) = Y) Then
    Begin
      For K := X To Round(C2) Do
        If ClHas('DOUBLE') Then PutC(K, Y, #205, AtNorm) Else PutC(K, Y, #196, AtNorm);
    End
    Else If Round(C2) = X Then
    Begin
      For K := Y To Round(R2) Do
        If ClHas('DOUBLE') Then PutC(X, K, #186, AtNorm) Else PutC(X, K, #179, AtNorm);
    End
    Else Frame(X, Y, Round(C2), Round(R2), ClHas('DOUBLE'), AtNorm);
    Exit;
  End;
  { les PICTURE suivent SAY ou GET : on les attribue dans l'ordre }
  Pic := '';
  For K := 1 To NCl - 1 Do
  Begin
    If ClK[K] = 'SAY' Then
    Begin
      Eval(ClT[K], V);
      If ErrNo <> 0 Then Exit;
      Pic := '';
      If (K + 1 < NCl) And (ClK[K + 1] = 'PICTURE') Then Pic := EvalStr(ClT[K + 1]);
      If ErrNo <> 0 Then Exit;
      If Pic <> '' Then S := PicFormat(V, Pic)
      Else If V.T = 'M' Then S := ''
      Else If V.T = 'N' Then S := NumText(V)
      Else S := ValText(V);
      If SetDevPrint Then
      Begin
        If PrnEnsure Then
        Begin
          If Y < PRow Then PrnEject;
          While PRow < Y Do PrnNL;
          If X > PCol Then PrnStr(Spaces(X - PCol));
          PrnStr(S);
        End;
      End
      Else
      Begin
        PutS(X, Y, S, AtNorm);
        If CapOn Then
        Begin
          CapPut(S);
          CapNL;
        End;
      End;
      X := X + Length(S) + 1;
      SayCol := X - 1;
    End
    Else If ClK[K] = 'GET' Then
    Begin
      If NGets >= MaxGets Then Continue;
      FillChar(Gets[NGets], SizeOf(TGet), 0);
      Gets[NGets].Row := Y;
      Gets[NGets].Col := X;
      Gets[NGets].Name := Trim(ClT[K]);
      If (K + 1 < NCl) And (ClK[K + 1] = 'PICTURE') Then Gets[NGets].Pic := EvalStr(ClT[K + 1]);
      If ClHas('RANGE') Then
      Begin
        SplitList(ClGet('RANGE'), ',');
        If NLst >= 1 Then Gets[NGets].RLo := LstItem[0];
        If NLst >= 2 Then Gets[NGets].RHi := LstItem[1];
      End;
      GetValue(Gets[NGets], V);
      If V.T = 'U' Then
      Begin
        Fail(12, Tx('Variable inconnue.', 'Variable not found.'));
        Exit;
      End;
      If Not SetDevPrint Then DrawGet(Gets[NGets], AtEnh);
      Inc(NGets);
    End;
  End;
End;

{ ---- EDIT, APPEND, CHANGE ---- }

Var
  ShowMenuBox : Boolean;

{ une ligne d'une boite d'aide : quatre colonnes separees par des traits
  (largeurs W1, W2, W3 ; la derniere est coupee pour tenir dans la boite) }
Procedure HelpRow(Y, A : LongInt; S1, S2, S3, S4 : String; W1, W2, W3 : LongInt);
Var S : String;
Begin
  S := PadR(S1, W1) + #179 + PadR(S2, W2) + #179 + PadR(S3, W3) + #179 + S4;
  PutS(2, Y, Copy(S, 1, 76), A);
End;

Procedure DrawEditMenu(Browse : Boolean);
Var A : LongInt;
Begin
  A := AtNorm;
  FillR(0, 0, 79, 5, ' ', A);
  Frame(0, 0, 79, 5, True, A);
  If Fr Then
  Begin
    HelpRow(1, A, 'CURSEUR   <--  -->', '    HAUT    BAS', ' SUPPRIME', ' Insertion :  Ins', 20, 20, 16);
    HelpRow(2, A, 'Car. :     '#27'    '#26, ' Champ :  '#24'      '#25, ' Car. :  Suppr', ' Sortie :   ^Fin', 20, 20, 16);
    HelpRow(3, A, 'Mot :   D'#130'b.  Fin', ' Page : PgPr'#130'c/Suiv', ' Champ :   ^Y', ' Abandon : '#144'chap', 20, 20, 16);
    If Browse Then HelpRow(4, A, 'Panor. : ^'#27' ^'#26, ' Aide :   F1', ' Enreg. :  ^U', ' Menu :     F10', 20, 20, 16)
    Else HelpRow(4, A, '', ' Aide :   F1', ' Enreg. :  ^U', ' M'#130'mo :  ^D'#130'b.', 20, 20, 16);
  End
  Else
  Begin
    HelpRow(1, A, 'CURSOR    <--  -->', '    UP     DOWN', ' DELETE', ' Insert Mode: Ins', 20, 20, 16);
    HelpRow(2, A, 'Char:      '#27'    '#26, ' Field:   '#24'      '#25, ' Char:     Del', ' Exit:       ^End', 20, 20, 16);
    HelpRow(3, A, 'Word:    Home  End', ' Page:   PgUp  PgDn', ' Field:    ^Y', ' Abort:       Esc', 20, 20, 16);
    If Browse Then HelpRow(4, A, 'Pan:    ^'#27'   ^'#26, ' Help:   F1', ' Record:   ^U', ' Menu:        F10', 20, 20, 16)
    Else HelpRow(4, A, '', ' Help:   F1', ' Record:   ^U', ' Memo:      ^Home', 20, 20, 16);
  End;
End;

Procedure RemoveLastRec(A : LongInt);
Var K, I, P : LongInt;
Begin
  With Area[A] Do
  Begin
    If RecCount < 1 Then Exit;
    Dirty := False;
    For K := 1 To NIdx Do
    Begin
      I := Idx[K];
      P := IdxFindRec(I, RecCount);
      If P >= 0 Then IdxRemoveAt(I, P);
    End;
    Dec(RecCount);
    Seek(AF[A], HdrLen + RecCount * RecLen);
    Truncate(AF[A]);
    Dummy := IOResult;
    WriteEofMark(A);
    WriteHeader(A);
  End;
End;

Procedure RunFormat(A : LongInt); Forward;

{ ecran d'edition d'un enregistrement ; IsAppend : ajoute des
  enregistrements ; rend quand l'utilisateur quitte }
Procedure EditScreen(IsAppend : Boolean; FieldList : String; StartRec : LongInt);
Var A, K, F, Top0, Sel, NFl, Key, Y, Pg, PerPage, Base : LongInt; Done, Touched, NewRec : Boolean;
  Fl : Array[1..MaxFlds] Of LongInt; V : TVal; S : String; UseFmt : Boolean;
Begin
  A := Cur;
  If Not NeedDb Then Exit;
  If Area[A].ReadOnly Then
  Begin
    Fail(111, Tx('Ecriture impossible dans un fichier en lecture seule.', 'Cannot write to a read-only file.'));
    Exit;
  End;
  NFl := 0;
  If Trim(FieldList) <> '' Then
  Begin
    SplitList(FieldList, ',');
    For K := 0 To NLst - 1 Do
    Begin
      F := FindField(A, LstItem[K]);
      If F > 0 Then
      Begin
        Inc(NFl);
        Fl[NFl] := F;
      End;
    End;
  End
  Else
    For K := 1 To Area[A].NF Do
    Begin
      Inc(NFl);
      Fl[NFl] := K;
    End;
  If NFl = 0 Then Exit;
  UseFmt := Area[A].FmtFile <> '';
  If (StartRec > 0) And Not IsAppend Then GoRecord(A, StartRec);
  If Not IsAppend And (Area[A].RecNo > Area[A].RecCount) Then
  Begin
    If Area[A].RecCount = 0 Then Exit;
    GoTopA(A);
    If Area[A].EofF Then Exit;
  End;
  ShowMenuBox := SetMenu;
  Done := False;
  NewRec := False;
  If IsAppend Then
  Begin
    AppendBlankRec(A);
    NewRec := True;
  End;
  Touched := False;
  Sel := 0;
  Pg := 0;
  Repeat
    { dessin }
    FillR(0, 0, ScrW - 1, StatRow - 1, ' ', AtNorm);
    If ShowMenuBox And Not UseFmt Then
    Begin
      DrawEditMenu(False);
      Top0 := 7;
    End
    Else Top0 := 1;
    If UseFmt Then
    Begin
      NGets := 0;
      RunFormat(A);
      If NGets = 0 Then UseFmt := False;
    End;
    If Not UseFmt Then
    Begin
      PerPage := StatRow - Top0 - 1;
      If PerPage < 1 Then PerPage := 1;
      Pg := Sel Div PerPage;
      Base := Pg * PerPage;
      NGets := 0;
      For K := Base + 1 To MinI(NFl, Base + PerPage) Do
      Begin
        Y := Top0 + K - Base - 1;
        PutS(0, Y, PadR(Area[A].Fld[Fl[K]].Name, 11), AtNorm);
        Gets[NGets].Row := Y;
        Gets[NGets].Col := 11;
        Gets[NGets].Name := Area[A].Alias + '->' + Area[A].Fld[Fl[K]].Name;
        Gets[NGets].Pic := '';
        If (Area[A].Fld[Fl[K]].T = 'C') And (Area[A].Fld[Fl[K]].Len > 68) Then Gets[NGets].Pic := '@S68';
        Gets[NGets].RLo := ''; Gets[NGets].RHi := '';
        Inc(NGets);
      End;
    End
    Else Base := 0;
    If Sel - Base >= NGets Then Sel := Base + NGets - 1;
    If Sel < Base Then Sel := Base;
    DrawGets;
    If RecDeleted(A) Then StatInfo := Tx('Enr : ', 'Rec: ') + IStr(Area[A].RecNo) + '/' + IStr(Area[A].RecCount) + ' Del'
    Else StatInfo := '';
    If IsAppend Then RefreshBottom('APPEND', '', Tx('Entrez les donn'#130'es du champ.', 'Enter field data.'))
    Else RefreshBottom('EDIT', '', Tx('Modifiez les champs.  Ctrl+Fin : enregistrer et quitter.', 'Edit fields.  Ctrl+End: save and exit.'));
    StatInfo := '';
    If NGets = 0 Then Break;
    Key := EditOneGet(Sel - Base);
    If ErrNo <> 0 Then
    Begin
      ErrNo := 0;
    End;
    If Area[A].Dirty Then Touched := True;
    Case Key Of
      kUp, kCtE, kShTab :
        If Sel > 0 Then Dec(Sel)
        Else
        Begin
          { premier champ : enregistrement precedent }
          FlushRec(A);
          If Area[A].RecNo > 1 Then
          Begin
            SkipA(A, -1);
            If Area[A].BofF And IsAppend Then ;
          End;
        End;
      kDown, kEnter, kAuto, kTab, kCtX, kNone :
        Begin
          If IsAppend And NewRec And Not Touched And (Sel = 0) And (Key = kEnter) Then
          Begin
            { Entree sur le premier champ d'un enregistrement vide : fin }
            RemoveLastRec(A);
            Done := True;
          End
          Else If Sel < NFl - 1 Then
          Begin
            Inc(Sel);
            If UseFmt And (Sel >= NGets) Then Sel := NGets - 1;
          End
          Else
          Begin
            FlushRec(A);
            Sel := 0;
            If IsAppend Then
            Begin
              AppendBlankRec(A);
              NewRec := True;
              Touched := False;
            End
            Else
            Begin
              SkipA(A, 1);
              If Area[A].EofF Then Done := True;
            End;
          End;
        End;
      kPgDn, kCtC :
        Begin
          FlushRec(A);
          Sel := 0;
          If IsAppend Then
          Begin
            If Touched Or Not NewRec Then
            Begin
              AppendBlankRec(A);
              NewRec := True;
              Touched := False;
            End;
          End
          Else
          Begin
            SkipA(A, 1);
            If Area[A].EofF Then
            Begin
              GoBottomA(A);
              Done := True;
            End;
          End;
        End;
      kPgUp, kCtR :
        Begin
          If IsAppend And NewRec And Not Touched Then
          Begin
            RemoveLastRec(A);
            NewRec := False;
            GoRecord(A, Area[A].RecCount);
          End
          Else
          Begin
            FlushRec(A);
            SkipA(A, -1);
          End;
          Sel := 0;
        End;
      kCtU :
        Begin
          SetDeletedMark(A, Not RecDeleted(A));
          Touched := True;
        End;
      kF1 : ShowMenuBox := Not ShowMenuBox;
      kCtW, kCtEnd :
        Begin
          If IsAppend And NewRec And Not Touched Then RemoveLastRec(A)
          Else FlushRec(A);
          Done := True;
        End;
      kEsc :
        Begin
          { abandon : l'enregistrement en cours n'est pas ecrit }
          If IsAppend And NewRec And Not Touched Then RemoveLastRec(A)
          Else If Area[A].Dirty Then
          Begin
            Area[A].Dirty := False;
            Area[A].OldKeysOk := False;
            If IsAppend And NewRec Then RemoveLastRec(A) Else ReadRec(A, Area[A].RecNo);
          End;
          Done := True;
        End;
    End;
  Until Done Or Quit;
  NGets := 0;
  If IsAppend Then
  Begin
    If Area[A].RecCount > 0 Then GoRecord(A, Area[A].RecCount) Else GoTopA(A);
  End;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
  CurOn := False;
End;

{ ---- BROWSE ---- }

Procedure BrowseScreen(FieldList : String; Freeze : String; Lock0 : LongInt);
Var A, NFl, K, F, Top0, H, LeftF, Sel, Key, Y, X, W, Cnt, I, R, Lk : LongInt;
  Fl : Array[1..MaxFlds] Of LongInt; RecOf : Array[0..60] Of LongInt; Done, Ok : Boolean;
  S, Fn, Tpl : String; V, W2 : TVal; FrzF : LongInt;
  Procedure Cols;
  Begin
  End;
  Function FW(J : LongInt) : LongInt;
  Var Z : LongInt;
  Begin
    Z := FieldDispW(A, Fl[J]);
    If Length(Area[A].Fld[Fl[J]].Name) > Z Then Z := Length(Area[A].Fld[Fl[J]].Name);
    If Z > 76 Then Z := 76;
    FW := Z;
  End;
  { colonne d'ecran du champ J (-1 s'il n'est pas visible) }
  Function ColX(J : LongInt) : LongInt;
  Var Z, Q : LongInt;
  Begin
    Z := 0;
    ColX := -1;
    For Q := 1 To Lk Do
    Begin
      If Q = J Then
      Begin
        ColX := Z;
        Exit;
      End;
      Z := Z + FW(Q) + 1;
    End;
    For Q := MaxI(LeftF, Lk + 1) To NFl Do
    Begin
      If Z + FW(Q) > 80 Then Exit;
      If Q = J Then
      Begin
        ColX := Z;
        Exit;
      End;
      Z := Z + FW(Q) + 1;
    End;
  End;
Begin
  A := Cur;
  If Not NeedDb Then Exit;
  NFl := 0;
  If Trim(FieldList) <> '' Then
  Begin
    SplitList(FieldList, ',');
    For K := 0 To NLst - 1 Do
    Begin
      F := FindField(A, LstItem[K]);
      If F > 0 Then
      Begin
        Inc(NFl);
        Fl[NFl] := F;
      End;
    End;
  End
  Else
    For K := 1 To Area[A].NF Do
    Begin
      Inc(NFl);
      Fl[NFl] := K;
    End;
  If NFl = 0 Then Exit;
  FrzF := 0;
  If Freeze <> '' Then
    For K := 1 To NFl Do If Area[A].Fld[Fl[K]].Name = UpStr(Trim(Freeze)) Then FrzF := K;
  Lk := MaxI(0, MinI(Lock0, NFl - 1));
  If Area[A].RecNo > Area[A].RecCount Then GoTopA(A);
  If Area[A].RecCount = 0 Then
  Begin
    { base vide : propose d'ajouter }
    If Not AskYN(MsgRow, Tx('Ajouter des enregistrements ? (O/N) ', 'Add new records? (Y/N) '), True) Then Exit;
    AppendBlankRec(A);
  End;
  ShowMenuBox := SetMenu;
  LeftF := 1;
  If FrzF > 0 Then Sel := FrzF Else Sel := 1;
  Done := False;
  Repeat
    If ShowMenuBox Then Top0 := 7 Else Top0 := 1;
    H := StatRow - Top0 - 1;
    If H < 1 Then H := 1;
    If Sel < 1 Then Sel := 1;
    If Sel > NFl Then Sel := NFl;
    If FrzF > 0 Then Sel := FrzF;
    { le champ choisi doit etre visible }
    If (Sel > Lk) And (Sel < LeftF) Then LeftF := Sel;
    While (Sel > Lk) And (ColX(Sel) < 0) And (LeftF < NFl) Do Inc(LeftF);
    FillR(0, 0, ScrW - 1, StatRow - 1, ' ', AtNorm);
    If ShowMenuBox Then DrawEditMenu(True);
    { en-tete }
    For K := 1 To NFl Do
    Begin
      X := ColX(K);
      If X < 0 Then Continue;
      PutS(X, Top0, PadR(Area[A].Fld[Fl[K]].Name, FW(K)), AtNorm);
      If X + FW(K) < 80 Then PutC(X + FW(K), Top0, #179, AtNorm);
    End;
    { lignes : enregistrement en cours au milieu si possible }
    R := Area[A].RecNo;
    Cnt := 0;
    For K := 0 To 60 Do RecOf[K] := 0;
    { remonte de quelques enregistrements }
    I := 0;
    While (I < H Div 2) And Not Area[A].BofF Do
    Begin
      SkipA(A, -1);
      If Area[A].BofF Then Break;
      Inc(I);
    End;
    Area[A].BofF := False;
    Y := 0;
    Repeat
      If Area[A].EofF Or (Area[A].RecNo > Area[A].RecCount) Then Break;
      RecOf[Y] := Area[A].RecNo;
      For K := 1 To NFl Do
      Begin
        X := ColX(K);
        If X < 0 Then Continue;
        S := FieldDispText(A, Fl[K]);
        If Area[A].Fld[Fl[K]].T = 'N' Then S := PadL(S, FW(K)) Else S := PadR(S, FW(K));
        PutS(X, Top0 + 1 + Y, Copy(S, 1, FW(K)), AtNorm);
        If X + FW(K) < 80 Then PutC(X + FW(K), Top0 + 1 + Y, #179, AtNorm);
      End;
      Inc(Y);
      If Y >= H Then Break;
      SkipA(A, 1);
    Until False;
    Cnt := Y;
    GoRecord(A, R);
    { ligne du curseur }
    I := 0;
    For K := 0 To Cnt - 1 Do If RecOf[K] = R Then I := K;
    If RecDeleted(A) Then StatInfo := Tx('Enr : ', 'Rec: ') + IStr(Area[A].RecNo) + '/' + IStr(Area[A].RecCount) + ' Del'
    Else StatInfo := '';
    RefreshBottom('BROWSE', '', Tx('Parcourez et modifiez les enregistrements.  F10 : menu.', 'View and edit fields.  F10: menu.'));
    StatInfo := '';
    X := ColX(Sel);
    If X < 0 Then X := 0;
    F := Fl[Sel];
    GetFieldVal(A, F, V);
    If V.T = 'M' Then
    Begin
      PutS(X, Top0 + 1 + I, PadR(V.S, FW(Sel)), $70);
      CurX := X; CurY := Top0 + 1 + I; CurOn := True;
      Key := GetKey;
      If (Key = kCtHome) Or (Key = kCtPgDn) Then
      Begin
        EditMemo(A, F);
        Key := kNone;
      End;
    End
    Else
    Begin
      Fn := '';
      Tpl := DefTpl(Area[A].Fld[F].T, Area[A].Fld[F].Len, Area[A].Fld[F].Dec, '');
      If Length(Tpl) > 76 Then Tpl := Copy(Tpl, 1, 76);
      S := EditText(V, Tpl, Fn);
      Repeat
        Key := GetEdit(X, Top0 + 1 + I, S, Tpl, Fn, V.T, $70);
        If Key = kEsc Then Break;
        W2 := V;
        Ok := EditValue(S, Tpl, Fn, W2);
        If Not Ok Then
        Begin
          SetMsg(Tx('Valeur invalide.', 'Invalid input.'));
          Beep;
          Continue;
        End;
        If (V.T <> 'C') Or (Length(Tpl) >= Area[A].Fld[F].Len) Or (RTrim(W2.S) <> RTrim(Copy(V.S, 1, Length(Tpl)))) Then
          If (V.T <> W2.T) Or (ValText(V) <> ValText(W2)) Then SetFieldVal(A, F, W2);
        ErrNo := 0;
        Break;
      Until Quit;
    End;
    Case Key Of
      kUp, kCtE :
        Begin
          FlushRec(A);
          SkipA(A, -1);
          If Area[A].BofF Then Area[A].BofF := False;
        End;
      kDown, kCtX :
        Begin
          FlushRec(A);
          SkipA(A, 1);
          If Area[A].EofF Then
          Begin
            If AskYN(MsgRow, Tx('Ajouter des enregistrements ? (O/N) ', 'Add new records? (Y/N) '), False) Then
            Begin
              AppendBlankRec(A);
            End
            Else GoBottomA(A);
          End;
        End;
      kPgDn, kCtC :
        Begin
          FlushRec(A);
          SkipA(A, H);
          If Area[A].EofF Then GoBottomA(A);
        End;
      kPgUp, kCtR :
        Begin
          FlushRec(A);
          SkipA(A, -H);
          Area[A].BofF := False;
        End;
      kEnter, kAuto, kRight, kTab : If Sel < NFl Then Inc(Sel)
        Else
        Begin
          FlushRec(A);
          SkipA(A, 1);
          Sel := 1;
          If Area[A].EofF Then GoBottomA(A);
        End;
      kLeft, kShTab : If Sel > 1 Then Dec(Sel);
      kHome : Sel := 1;
      kEnd : Sel := NFl;
      kCtLeft : If LeftF > Lk + 1 Then Begin Dec(LeftF); Sel := LeftF; End;
      kCtRight :
        If ColX(NFl) < 0 Then
        Begin
          Inc(LeftF);
          If Sel < LeftF Then Sel := LeftF;
        End;
      kCtU : SetDeletedMark(A, Not RecDeleted(A));
      kF1 : ShowMenuBox := Not ShowMenuBox;
      kF10 :
        Begin
          LClear;
          LAdd(Tx('Bas', 'Bottom'));
          LAdd(Tx('Haut', 'Top'));
          LAdd(Tx('Verrouille', 'Lock'));
          LAdd(Tx('Enregistrement no', 'Record No.'));
          LAdd(Tx('Fige', 'Freeze'));
          K := ListBox(2, 2, 20, 5, '', 0);
          FlushRec(A);
          Case K Of
            0 : GoBottomA(A);
            1 : GoTopA(A);
            2 :
              Begin
                S := IStr(Lk);
                FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
                PutS(0, MsgRow, Tx('Nombre de champs '#133' verrouiller : ', 'Enter number of fields to lock: '), AtNorm);
                If LineEdit(36, MsgRow, 3, S, 3, $70) = kEnter Then
                Begin
                  Val(Trim(S), Lk, K);
                  If (Lk < 0) Or (Lk >= NFl) Then Lk := 0;
                End;
              End;
            3 :
              Begin
                S := '';
                FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
                PutS(0, MsgRow, Tx('Num'#130'ro de l''enregistrement : ', 'Enter record number: '), AtNorm);
                If LineEdit(34, MsgRow, 8, S, 8, $70) = kEnter Then
                Begin
                  Val(Trim(S), R, K);
                  If (K = 0) And (R >= 1) And (R <= Area[A].RecCount) Then GoRecord(A, R);
                End;
              End;
            4 :
              Begin
                S := '';
                FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
                PutS(0, MsgRow, Tx('Champ '#133' figer : ', 'Enter field name to freeze: '), AtNorm);
                If LineEdit(30, MsgRow, 10, S, 10, $70) = kEnter Then
                Begin
                  FrzF := 0;
                  For K := 1 To NFl Do If Area[A].Fld[Fl[K]].Name = UpStr(Trim(S)) Then FrzF := K;
                End;
              End;
          End;
        End;
      kCtW, kCtEnd :
        Begin
          FlushRec(A);
          Done := True;
        End;
      kEsc :
        Begin
          FlushRec(A);
          Done := True;
        End;
    End;
  Until Done Or Quit;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
  CurOn := False;
End;

{ ---- ecran de structure : CREATE et MODIFY STRUCTURE ---- }

Var
  StOrig : Array[1..MaxFlds] Of LongInt;   { champ d'origine (MODIFY) }

Function TypeWord(T : Char) : String;
Begin
  Case T Of
    'C' : TypeWord := Tx('Caract'#138're', 'Character');
    'N' : TypeWord := Tx('Num'#130'rique', 'Numeric');
    'D' : TypeWord := 'Date';
    'L' : TypeWord := Tx('Logique', 'Logical');
    'M' : TypeWord := Tx('M'#130'mo', 'Memo');
  Else
    TypeWord := T;
  End;
End;

{ edite la structure NewF / NewNF ; Vrai si l'utilisateur confirme }
Function StructEditor(Title, FName : String) : Boolean;
Var Sel, Col, K, Key, Y, X, Tot, Top0, PerCol, Base : LongInt; S, Tpl : String; Done : Boolean;
  Procedure DrawStruct;
  Var J, Yy, Xx, C2 : LongInt; T : String;
  Begin
    FillR(0, 0, ScrW - 1, StatRow - 1, ' ', AtNorm);
    If ShowMenuBox Then
    Begin
      FillR(0, 1, 79, 6, ' ', AtNorm);
      Frame(0, 1, 79, 6, True, AtNorm);
      If Fr Then
      Begin
        HelpRow(2, AtNorm, 'CURSEUR   <-- -->', ' INSERTION', ' SUPPRIME', ' Champ haut :  '#24, 19, 19, 19);
        HelpRow(3, AtNorm, 'Car. :      '#27' '#26, ' Car. :    Ins', ' Car. :   Suppr', ' Champ bas :   '#25, 19, 19, 19);
        HelpRow(4, AtNorm, 'Mot :  D'#130'b.  Fin', ' Champ :   ^N', ' Mot :    ^Y', ' Sortie :   ^Fin', 19, 19, 19);
        HelpRow(5, AtNorm, 'Aide :      F1', '', ' Champ :  ^U', ' Abandon : '#144'chap', 19, 19, 19);
      End
      Else
      Begin
        HelpRow(2, AtNorm, 'CURSOR    <-- -->', ' INSERT', ' DELETE', ' Up a field:   '#24, 19, 19, 19);
        HelpRow(3, AtNorm, 'Char:       '#27' '#26, ' Char:     Ins', ' Char:    Del', ' Down a field: '#25, 19, 19, 19);
        HelpRow(4, AtNorm, 'Word:  Home  End', ' Field:    ^N', ' Word:     ^Y', ' Exit/Save: ^End', 19, 19, 19);
        HelpRow(5, AtNorm, 'Help:        F1', '', ' Field:    ^U', ' Abort:      Esc', 19, 19, 19);
      End;
      Top0 := 8;
    End
    Else Top0 := 2;
    Tot := 1;
    For J := 1 To NewNF Do Tot := Tot + NewF[J].Len;
    PutS(55, 0, Tx('Octets restants : ', 'Bytes remaining: ') + PadL(IStr(4000 - Tot), 6), AtNorm);
    PerCol := StatRow - Top0 - 2;
    If PerCol > 16 Then PerCol := 16;
    If PerCol < 2 Then PerCol := 2;
    Base := (Sel Div (2 * PerCol)) * 2 * PerCol;
    T := Tx('    Nom        Type       Larg.  D'#130'c', '    Field Name Type       Width  Dec');
    PutS(0, Top0, T, AtNorm);
    PutS(40, Top0, T, AtNorm);
    For J := Base To MinI(NewNF, Base + 2 * PerCol - 1) Do
    Begin
      If J - Base < PerCol Then
      Begin
        Xx := 0; Yy := Top0 + 1 + J - Base;
      End
      Else
      Begin
        Xx := 40; Yy := Top0 + 1 + J - Base - PerCol;
      End;
      PutS(Xx, Yy, PadL(IStr(J + 1), 3), AtNorm);
      If J < NewNF Then
      Begin
        PutS(Xx + 4, Yy, PadR(NewF[J + 1].Name, 10), AtEnh);
        PutS(Xx + 15, Yy, PadR(TypeWord(NewF[J + 1].T), 10), AtEnh);
        PutS(Xx + 26, Yy, PadL(IStr(NewF[J + 1].Len), 3), AtEnh);
        If NewF[J + 1].T = 'N' Then PutS(Xx + 33, Yy, PadL(IStr(NewF[J + 1].Dec), 3), AtEnh);
      End
      Else
      Begin
        PutS(Xx + 4, Yy, Spaces(10), AtEnh);
      End;
    End;
    C2 := 0;
    StatInfo := Tx('Champ : ', 'Field: ') + IStr(Sel + 1) + '/' + IStr(MaxI(NewNF, Sel + 1));
    Case Col Of
      0 : T := Tx('Entrez le nom du champ.', 'Enter the field name.');
      1 : T := Tx('Type : Caract'#138're, Num'#130'rique, Date, Logique ou M'#130'mo (espace : suivant).', 'Field type: Character, Numeric, Date, Logical, Memo (space: next).');
      2 : T := Tx('Entrez la largeur du champ.', 'Enter the field width.');
    Else
      T := Tx('Entrez le nombre de d'#130'cimales.', 'Enter the number of decimal places.');
    End;
    RefreshBottom(Title, '', T);
    StatInfo := '';
  End;
  Function CellX : LongInt;
  Begin
    If Sel - Base < PerCol Then CellX := 0 Else CellX := 40;
  End;
  Function CellY : LongInt;
  Begin
    If Sel - Base < PerCol Then CellY := Top0 + 1 + Sel - Base Else CellY := Top0 + 1 + Sel - Base - PerCol;
  End;
Begin
  StructEditor := False;
  ShowMenuBox := SetMenu;
  Sel := 0; Col := 0;
  Done := False;
  Repeat
    If Sel > NewNF Then Sel := NewNF;
    If Sel >= MaxFlds Then Sel := MaxFlds - 1;
    If Sel < 0 Then Sel := 0;
    DrawStruct;
    X := CellX; Y := CellY;
    If (Sel = NewNF) And (Col > 0) Then Col := 0;
    If Sel = NewNF Then
    Begin
      { nouveau champ }
      S := Spaces(10);
      Key := GetEdit(X + 4, Y, S, '!!!!!!!!!!', '', 'C', $70);
      S := Trim(S);
      If (S <> '') And (Key <> kEsc) Then
      Begin
        If Not ValidName(S) Then
        Begin
          SetMsg(Tx('Nom de champ invalide.', 'Invalid field name.'));
          Beep;
          Continue;
        End;
        Inc(NewNF);
        NewF[NewNF].Name := UpStr(S);
        NewF[NewNF].T := 'C';
        NewF[NewNF].Len := 10;
        NewF[NewNF].Dec := 0;
        StOrig[NewNF] := 0;
        Col := 1;
        Continue;
      End;
    End
    Else
    Begin
      Case Col Of
        0 :
          Begin
            S := PadR(NewF[Sel + 1].Name, 10);
            Key := GetEdit(X + 4, Y, S, '!!!!!!!!!!', '', 'C', $70);
            If (Key <> kEsc) And ValidName(Trim(S)) Then NewF[Sel + 1].Name := UpStr(Trim(S));
          End;
        1 :
          Begin
            PutS(X + 15, Y, PadR(TypeWord(NewF[Sel + 1].T), 10), $70);
            CurX := X + 15; CurY := Y; CurOn := True;
            Key := GetKey;
            S := UpA(Chr(Key And 255));
            If (Key = 32) Then
            Begin
              K := Pos(NewF[Sel + 1].T, 'CNDLM');
              NewF[Sel + 1].T := 'CNDLMC'[K + 1];
              Key := kNone;
            End
            Else If (Key < 256) And (Pos(S, 'CNDLM') > 0) And (S <> '') Then
            Begin
              NewF[Sel + 1].T := S[1];
              Key := kEnter;
            End
            Else If (Key < 256) And Fr And (S = 'M') Then Key := kEnter;
            Case NewF[Sel + 1].T Of
              'D' : NewF[Sel + 1].Len := 8;
              'L' : NewF[Sel + 1].Len := 1;
              'M' : NewF[Sel + 1].Len := 10;
              'N' : If NewF[Sel + 1].Len > 19 Then NewF[Sel + 1].Len := 10;
            End;
            If NewF[Sel + 1].T <> 'N' Then NewF[Sel + 1].Dec := 0;
          End;
        2 :
          Begin
            If NewF[Sel + 1].T In ['D', 'L', 'M'] Then
            Begin
              Col := 0;
              Inc(Sel);
              Continue;
            End;
            S := PadL(IStr(NewF[Sel + 1].Len), 3);
            Key := GetEdit(X + 26, Y, S, '999', '', 'N', $70);
            Val(Trim(S), K, Tot);
            If (Tot = 0) And (K >= 1) And (K <= 254) Then
            Begin
              If (NewF[Sel + 1].T = 'N') And (K > 19) Then K := 19;
              NewF[Sel + 1].Len := K;
            End;
          End;
      Else
        Begin
          If NewF[Sel + 1].T <> 'N' Then
          Begin
            Col := 0;
            Inc(Sel);
            Continue;
          End;
          S := PadL(IStr(NewF[Sel + 1].Dec), 3);
          Key := GetEdit(X + 33, Y, S, '999', '', 'N', $70);
          Val(Trim(S), K, Tot);
          If (Tot = 0) And (K >= 0) And (K <= 15) And ((K = 0) Or (K <= NewF[Sel + 1].Len - 2)) Then NewF[Sel + 1].Dec := K;
        End;
      End;
    End;
    Case Key Of
      kEnter, kAuto, kTab, kRight, kNone :
        If (Key <> kNone) Or (Col <> 1) Then
        Begin
          Inc(Col);
          If (Col = 2) And (Sel < NewNF) And (NewF[Sel + 1].T In ['D', 'L', 'M']) Then Col := 4;
          If (Col = 3) And (Sel < NewNF) And (NewF[Sel + 1].T <> 'N') Then Col := 4;
          If Col > 3 Then
          Begin
            Col := 0;
            Inc(Sel);
          End;
        End;
      kShTab, kLeft : If Col > 0 Then Dec(Col);
      kUp, kCtE : If Sel > 0 Then Dec(Sel);
      kDown, kCtX : If Sel < NewNF Then Inc(Sel);
      kPgDn : Sel := MinI(NewNF, Sel + PerCol);
      kPgUp : Sel := MaxI(0, Sel - PerCol);
      kCtN :
        If (NewNF < MaxFlds) And (Sel < NewNF) Then
        Begin
          For K := NewNF DownTo Sel + 1 Do
          Begin
            NewF[K + 1] := NewF[K];
            StOrig[K + 1] := StOrig[K];
          End;
          Inc(NewNF);
          NewF[Sel + 1].Name := 'NOUVEAU';
          If Not Fr Then NewF[Sel + 1].Name := 'NEWFIELD';
          NewF[Sel + 1].T := 'C'; NewF[Sel + 1].Len := 10; NewF[Sel + 1].Dec := 0;
          StOrig[Sel + 1] := 0;
          Col := 0;
        End;
      kCtU :
        If Sel < NewNF Then
        Begin
          For K := Sel + 1 To NewNF - 1 Do
          Begin
            NewF[K] := NewF[K + 1];
            StOrig[K] := StOrig[K + 1];
          End;
          Dec(NewNF);
        End;
      kF1 : ShowMenuBox := Not ShowMenuBox;
      kCtW, kCtEnd :
        Begin
          If NewNF = 0 Then
          Begin
            SetMsg(Tx('Aucun champ d'#130'fini.', 'No fields defined.'));
            Beep;
            Continue;
          End;
          { noms uniques }
          Tot := 0;
          For K := 1 To NewNF Do
            For X := K + 1 To NewNF Do
              If NewF[K].Name = NewF[X].Name Then Tot := K;
          If Tot > 0 Then
          Begin
            SetMsg(Tx('Nom de champ en double : ', 'Field name is already in use: ') + NewF[Tot].Name);
            Beep;
            Sel := Tot - 1;
            Continue;
          End;
          If AskYN(MsgRow, Tx('Appuyez sur Entr'#130'e pour confirmer, une autre touche pour reprendre. ', 'Press ENTER to confirm. Any other key to resume. '), True) Then
          Begin
            StructEditor := True;
            Done := True;
          End;
        End;
      kEsc :
        If AskYN(MsgRow, Tx('Abandonner l''op'#130'ration ? (O/N) ', 'Are you sure you want to abandon operation? (Y/N) '), False) Then Done := True;
    End;
  Until Done Or Quit;
  CurOn := False;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
End;

{ ==================================================================== }
{ Partie 11 - Rapports (.FRM), etiquettes (.LBL), variables (.MEM),    }
{             catalogue (.CAT), requetes (.QRY), vues (.VUE), ecrans   }
{             (.FMT) et leurs editeurs                                 }
{ ==================================================================== }

Procedure ExecCommand(S : String); Forward;

{ fichier binaire entier en memoire }
Var
  FB : Array[0..4095] Of Byte;
  FBLen : LongInt;

Function LoadFB(N : String) : Boolean;
Var F : File; Got : LongInt;
Begin
  LoadFB := False;
  FBLen := 0;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  BlockRead(F, FB, SizeOf(FB), Got);
  Dummy := IOResult;
  Close(F);
  FBLen := Got;
  LoadFB := True;
End;

Function SaveFB(N : String; Len : LongInt) : Boolean;
Var F : File; W : LongInt;
Begin
  SaveFB := False;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  BlockWrite(F, FB, Len, W);
  Close(F);
  SaveFB := (IOResult = 0) And (W = Len);
End;

Function FBStr(P, MaxL : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < MaxL) And (P + K < FBLen) And (FB[P + K] <> 0) Do
  Begin
    If Length(S) < 255 Then S := S + Chr(FB[P + K]);
    Inc(K);
  End;
  FBStr := S;
End;

Procedure FBPut(P : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do FB[P + K - 1] := Ord(S[K]);
End;

{ ---- choix d'un fichier dans une liste ---- }

{ rend le nom choisi ('' : Echap) ; NewAllowed : ligne <nouveau fichier> }
Function PickFile(Mask, Title : String; NewAllowed : Boolean) : String;
Var SR : SearchRec; K : LongInt; D, S : String;
Begin
  PickFile := '';
  LClear;
  If NewAllowed Then LAdd(Tx('<nouveau fichier>', '<create new file>'));
  D := '';
  If SetDefault <> '' Then D := DefDir;
  FindFirst(D + Mask, AnyFile - Directory - VolumeID, SR);
  While (DosError = 0) And (NLItem < MaxList) Do
  Begin
    LAdd(UpStr(SR.Name));
    FindNext(SR);
  End;
  If NLItem = 0 Then
  Begin
    MsgBox(Tx('Aucun fichier ', 'No files ') + Mask);
    Exit;
  End;
  K := ListBox(30, 4, 22, MinI(NLItem, 14), Title, 0);
  If K < 0 Then Exit;
  If NewAllowed And (K = 0) Then
  Begin
    S := '';
    FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
    PutS(0, MsgRow, Tx('Nom du fichier : ', 'Enter the name of the file: '), AtNorm);
    If LineEdit(30, MsgRow, 40, S, 64, $70) <> kEnter Then Exit;
    PickFile := Trim(S);
    Exit;
  End;
  PickFile := D + LItem[K];
End;

{ ligne de saisie au bas de l'ecran ; Faux si Echap }
Function AskLine(Prompt : String; Var S : String; MaxLen : LongInt) : Boolean;
Var X : LongInt;
Begin
  FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
  PutS(0, MsgRow, Prompt, AtNorm);
  X := Length(Prompt);
  If X > 60 Then X := 60;
  AskLine := LineEdit(X, MsgRow, 79 - X, S, MaxLen, $70) = kEnter;
  FillR(0, MsgRow, 79, MsgRow, ' ', AtNorm);
End;

{ ---- rapports .FRM ---- }

Type
  TRepCol = Record
    Expr, Hdr : String;
    Width, Dec : LongInt;
    Tot : Boolean;
  End;

Var
  RpTitle, RpGrp, RpGrpHdr, RpSub, RpSubHdr : String;
  RpWidth, RpLines, RpLM, RpRM, RpNCol : LongInt;
  RpDbl, RpSummary, RpEjBefore, RpEjAfter, RpPlain, RpGrpEject : Boolean;
  RpCol : Array[1..24] Of TRepCol;

Procedure RpClear;
Var K : LongInt;
Begin
  RpTitle := ''; RpGrp := ''; RpGrpHdr := ''; RpSub := ''; RpSubHdr := '';
  RpWidth := 80; RpLines := 58; RpLM := 8; RpRM := 0; RpNCol := 0;
  RpDbl := False; RpSummary := False; RpEjBefore := True; RpEjAfter := False; RpPlain := False;
  RpGrpEject := False;
  For K := 1 To 24 Do
  Begin
    RpCol[K].Expr := ''; RpCol[K].Hdr := '';
    RpCol[K].Width := 10; RpCol[K].Dec := 0; RpCol[K].Tot := False;
  End;
End;

Function FrmExpr(K : LongInt) : String;
Var O, L : LongInt;
Begin
  FrmExpr := '';
  If (K < 0) Or (K > 54) Then Exit;
  O := WordAt(FB, 114 + K * 2);
  L := WordAt(FB, 4 + K * 2);
  If (L <= 0) Or (O + L > 1440) Then Exit;
  FrmExpr := FBStr(224 + O, L);
End;

Function LoadFrm(N : String) : Boolean;
Var K, B : LongInt;
Begin
  LoadFrm := False;
  RpClear;
  If Not LoadFB(N) Then Exit;
  If (FBLen < 1990) Or (WordAt(FB, 0) <> 2) Then Exit;
  RpTitle := FrmExpr(WordAt(FB, 1964));
  RpGrp := FrmExpr(WordAt(FB, 1966));
  RpSub := FrmExpr(WordAt(FB, 1968));
  RpGrpHdr := FrmExpr(WordAt(FB, 1970));
  RpSubHdr := FrmExpr(WordAt(FB, 1972));
  RpWidth := WordAt(FB, 1974);
  RpLines := WordAt(FB, 1976);
  RpLM := WordAt(FB, 1978);
  RpRM := WordAt(FB, 1980);
  RpNCol := WordAt(FB, 1982);
  If RpNCol > 24 Then RpNCol := 24;
  RpDbl := Chr(FB[1984]) = 'Y';
  RpSummary := Chr(FB[1985]) = 'Y';
  RpEjBefore := Chr(FB[1986]) <> 'N';
  RpEjAfter := (FB[1987] And 1) <> 0;
  RpPlain := (FB[1987] And 2) <> 0;
  RpGrpEject := (FB[1987] And 4) <> 0;
  If (RpWidth < 1) Or (RpWidth > 500) Then RpWidth := 80;
  If (RpLines < 1) Or (RpLines > 500) Then RpLines := 58;
  For K := 1 To RpNCol Do
  Begin
    B := 1664 + K * 12;
    RpCol[K].Width := WordAt(FB, B);
    RpCol[K].Tot := Chr(FB[B + 5]) = 'Y';
    RpCol[K].Dec := WordAt(FB, B + 6);
    RpCol[K].Expr := FrmExpr(WordAt(FB, B + 8));
    RpCol[K].Hdr := FrmExpr(WordAt(FB, B + 10));
    If (RpCol[K].Width < 1) Or (RpCol[K].Width > 250) Then RpCol[K].Width := 10;
    If RpCol[K].Dec > 15 Then RpCol[K].Dec := 0;
  End;
  LoadFrm := True;
End;

Var
  FrmNE, FrmUsed : LongInt;

Function FrmAdd(S : String) : LongInt;
Begin
  If (S = '') Or (FrmNE >= 55) Or (FrmUsed + Length(S) + 1 > 1440) Then
  Begin
    FrmAdd := 65535;
    Exit;
  End;
  SetWord(FB, 4 + FrmNE * 2, Length(S) + 1);
  SetWord(FB, 114 + FrmNE * 2, FrmUsed);
  FBPut(224 + FrmUsed, S);
  FB[224 + FrmUsed + Length(S)] := 0;
  FrmUsed := FrmUsed + Length(S) + 1;
  FrmAdd := FrmNE;
  Inc(FrmNE);
End;

Function YN(B : Boolean) : Byte;
Begin
  If B Then YN := Ord('Y') Else YN := Ord('N');
End;

Function SaveFrm(N : String) : Boolean;
Var K, B : LongInt;
Begin
  FillChar(FB, 1990, 0);
  SetWord(FB, 0, 2);
  FrmNE := 0;
  FrmUsed := 0;
  For K := 1 To RpNCol Do
  Begin
    B := 1664 + K * 12;
    SetWord(FB, B, RpCol[K].Width);
    FB[B + 5] := YN(RpCol[K].Tot);
    SetWord(FB, B + 6, RpCol[K].Dec);
    SetWord(FB, B + 8, FrmAdd(RpCol[K].Expr));
    SetWord(FB, B + 10, FrmAdd(RpCol[K].Hdr));
  End;
  SetWord(FB, 1964, FrmAdd(RpTitle));
  SetWord(FB, 1966, FrmAdd(RpGrp));
  SetWord(FB, 1968, FrmAdd(RpSub));
  SetWord(FB, 1970, FrmAdd(RpGrpHdr));
  SetWord(FB, 1972, FrmAdd(RpSubHdr));
  SetWord(FB, 1974, RpWidth);
  SetWord(FB, 1976, RpLines);
  SetWord(FB, 1978, RpLM);
  SetWord(FB, 1980, RpRM);
  SetWord(FB, 1982, RpNCol);
  FB[1984] := YN(RpDbl);
  FB[1985] := YN(RpSummary);
  FB[1986] := YN(RpEjBefore);
  FB[1987] := Ord(RpEjAfter) Or (Ord(RpPlain) * 2) Or (Ord(RpGrpEject) * 4);
  SetWord(FB, 2, FrmUsed);
  SetWord(FB, 1988, 2);
  SaveFrm := SaveFB(N, 1990);
End;

{ morceau K (0..) d'un texte separe par des ; }
Function SemiPart(S : String; K : LongInt) : String;
Var P : LongInt;
Begin
  While K > 0 Do
  Begin
    P := Pos(';', S);
    If P = 0 Then
    Begin
      SemiPart := '';
      Exit;
    End;
    Delete(S, 1, P);
    Dec(K);
  End;
  P := Pos(';', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  SemiPart := S;
End;

Function SemiCount(S : String) : LongInt;
Var K, N : LongInt;
Begin
  If S = '' Then
  Begin
    SemiCount := 0;
    Exit;
  End;
  N := 1;
  For K := 1 To Length(S) Do If S[K] = ';' Then Inc(N);
  SemiCount := N;
End;

{ ---- execution d'un rapport ---- }

Var
  RpPage, RpLine : LongInt;
  RpToDev : Boolean;           { imprimante ou fichier : pagination }
  RpHeading : String;
  RpTot, RpGTot, RpSTot : Array[1..24] Of Double;

Procedure RpOut(S : String);
Begin
  OutLn(Spaces(RpLM) + S);
  Inc(RpLine);
End;

Procedure RpPageHeader;
Var K, N, L, W : LongInt; S, H : String;
Begin
  Inc(RpPage);
  RpLine := 0;
  If RpPlain Then
  Begin
    If RpPage > 1 Then Exit;
  End
  Else
  Begin
    S := Tx('Page n'#248' ', 'Page No. ') + PadL(IStr(RpPage), 5);
    If RpHeading <> '' Then S := S + '    ' + RpHeading;
    RpOut(S);
    RpOut(DateText(Today));
    RpOut('');
  End;
  W := 0;
  For K := 1 To RpNCol Do W := W + RpCol[K].Width + 1;
  If W > RpWidth - RpLM - RpRM Then W := RpWidth - RpLM - RpRM;
  For K := 0 To SemiCount(RpTitle) - 1 Do RpOut(PadC(Trim(SemiPart(RpTitle, K)), W));
  If RpTitle <> '' Then RpOut('');
  N := 0;
  For K := 1 To RpNCol Do If SemiCount(RpCol[K].Hdr) > N Then N := SemiCount(RpCol[K].Hdr);
  For L := 0 To N - 1 Do
  Begin
    S := '';
    For K := 1 To RpNCol Do
    Begin
      H := SemiPart(RpCol[K].Hdr, L);
      If TypeOf(RpCol[K].Expr) = 'N' Then H := PadL(H, RpCol[K].Width) Else H := PadR(H, RpCol[K].Width);
      S := S + Copy(H, 1, RpCol[K].Width) + ' ';
    End;
    RpOut(RTrim(S));
  End;
  If N > 0 Then RpOut('');
End;

Procedure RpNeed(N : LongInt);
Begin
  If RpToDev And Not RpPlain And (RpLine + N > RpLines) Then
  Begin
    If PrinterActive Then PrnEject Else If ToFileOpen Then FileWriteStr(ToFileF, #12);
    RpPageHeader;
  End;
End;

Function RpCell(K : LongInt; Var V : TVal; Var More : String) : String;
Var S : String; W : LongInt;
Begin
  W := RpCol[K].Width;
  More := '';
  Case V.T Of
    'N' : S := NumField(V.N, W, RpCol[K].Dec);
    'D' : S := PadR(DateText(Round(V.N)), W);
    'L' : If V.L Then S := PadR('.T.', W) Else S := PadR('.F.', W);
  Else
    Begin
      S := V.S;
      If Length(S) > W Then
      Begin
        More := Copy(S, W + 1, 255);
        S := Copy(S, 1, W);
      End;
      S := PadR(S, W);
    End;
  End;
  RpCell := S;
End;

Procedure RpTotals(Title : String; Var T : Array Of Double);
Var K : LongInt; S : String; Any : Boolean;
Begin
  Any := False;
  For K := 1 To RpNCol Do If RpCol[K].Tot Then Any := True;
  If Not Any Then Exit;
  RpNeed(2);
  RpOut(Title);
  S := '';
  For K := 1 To RpNCol Do
  Begin
    If RpCol[K].Tot Then S := S + NumField(T[K - 1], RpCol[K].Width, RpCol[K].Dec) + ' '
    Else S := S + Spaces(RpCol[K].Width + 1);
  End;
  RpOut(RTrim(S));
End;

{ REPORT FORM fichier [portee] [FOR] [WHILE] [TO PRINT | TO FILE f] [PLAIN]
  [HEADING expr] [NOEJECT] [SUMMARY] }
Procedure RunReport(Rest : String);
Var Sc : TScope; N, T, GK, SK, LastG, LastS : String; K, L, NL : LongInt; V : TVal;
  Cells : Array[1..24] Of String; Mores : Array[1..24] Of String; First, NoEj, Any : Boolean;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD TO PLAIN HEADING NOEJECT SUMMARY ');
  N := FindPath(DefExt(ClT[0], '.FRM'));
  If Not LoadFrm(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant ou invalide : ', 'File does not exist: ') + ShowName(N));
    Exit;
  End;
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  ToPrint := False;
  ToFileOpen := False;
  T := ClGet('TO');
  If KwIs(UpStr(T), 'PRINT') Then ToPrint := True
  Else If KwIs(UpStr(Copy(T, 1, 4)), 'FILE') Then
  Begin
    T := DefPath(DefExt(Trim(Copy(T, 5, 255)), '.TXT'));
    Assign(ToFileF, T);
    Rewrite(ToFileF, 1);
    If IOResult <> 0 Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    ToFileOpen := True;
  End;
  If ClHas('PLAIN') Then RpPlain := True;
  If ClHas('SUMMARY') Then RpSummary := True;
  NoEj := ClHas('NOEJECT');
  RpHeading := '';
  If ClHas('HEADING') Then RpHeading := EvalStr(ClGet('HEADING'));
  If ErrNo <> 0 Then Exit;
  RpToDev := PrinterActive Or ToFileOpen;
  If PrinterActive And RpEjBefore And Not NoEj Then
    If PrnEnsure Then PrnEject;
  For K := 1 To 24 Do
  Begin
    RpTot[K] := 0; RpGTot[K] := 0; RpSTot[K] := 0;
  End;
  RpPage := 0;
  ConPause := Not RpToDev And Not TestMode;
  ConLines := 0;
  RpPageHeader;
  First := True;
  LastG := ''; LastS := '';
  Any := False;
  ScopeStart(Sc, True);
  While ScopeNext(Sc) Do
  Begin
    { groupes }
    If RpGrp <> '' Then
    Begin
      Eval(RpGrp, V);
      GK := ValText(V);
      If (V.T = 'D') Then GK := DateText(Round(V.N));
    End
    Else GK := '';
    If RpSub <> '' Then
    Begin
      Eval(RpSub, V);
      SK := ValText(V);
      If (V.T = 'D') Then SK := DateText(Round(V.N));
    End
    Else SK := '';
    If ErrNo <> 0 Then Break;
    If Not First And (RpSub <> '') And ((SK <> LastS) Or (GK <> LastG)) Then
    Begin
      RpTotals('* ' + Tx('Sous-sous-total', 'Subsubtotal') + ' *', RpSTot);
      For K := 1 To 24 Do RpSTot[K] := 0;
      RpOut('');
    End;
    If Not First And (RpGrp <> '') And (GK <> LastG) Then
    Begin
      RpTotals('** ' + Tx('Sous-total', 'Subtotal') + ' **', RpGTot);
      For K := 1 To 24 Do RpGTot[K] := 0;
      RpOut('');
      If RpGrpEject And RpToDev Then RpLine := RpLines;
    End;
    If (RpGrp <> '') And (First Or (GK <> LastG)) Then
    Begin
      RpNeed(2);
      RpOut('** ' + RpGrpHdr + ' ' + GK);
      LastS := #0;
    End;
    If (RpSub <> '') And (First Or (SK <> LastS)) Then
    Begin
      RpNeed(2);
      RpOut('* ' + RpSubHdr + ' ' + SK);
    End;
    LastG := GK; LastS := SK;
    First := False;
    Any := True;
    { ligne de detail }
    For K := 1 To RpNCol Do
    Begin
      Eval(RpCol[K].Expr, V);
      If ErrNo <> 0 Then Break;
      If V.T = 'M' Then
      Begin
        V.T := 'C';
        V.S := MemoTextOf(Cur, FindField(Cur, RpCol[K].Expr));
      End;
      Cells[K] := RpCell(K, V, Mores[K]);
      If RpCol[K].Tot And (V.T = 'N') Then
      Begin
        RpTot[K] := RpTot[K] + V.N;
        RpGTot[K] := RpGTot[K] + V.N;
        RpSTot[K] := RpSTot[K] + V.N;
      End;
    End;
    If ErrNo <> 0 Then Break;
    If Not RpSummary Then
    Begin
      RpNeed(1);
      T := '';
      For K := 1 To RpNCol Do T := T + Cells[K] + ' ';
      RpOut(RTrim(T));
      { suite des colonnes trop longues }
      NL := 0;
      Repeat
        T := '';
        L := 0;
        For K := 1 To RpNCol Do
        Begin
          If Mores[K] <> '' Then
          Begin
            T := T + PadR(Copy(Mores[K], 1, RpCol[K].Width), RpCol[K].Width) + ' ';
            Mores[K] := Copy(Mores[K], RpCol[K].Width + 1, 255);
            Inc(L);
          End
          Else T := T + Spaces(RpCol[K].Width + 1);
        End;
        If L > 0 Then RpOut(RTrim(T));
        Inc(NL);
      Until (L = 0) Or (NL > 20);
      If RpDbl Then RpOut('');
    End;
    If Interrupted Then Break;
  End;
  If Any And (RpSub <> '') Then RpTotals('* ' + Tx('Sous-sous-total', 'Subsubtotal') + ' *', RpSTot);
  If Any And (RpGrp <> '') Then
  Begin
    RpTotals('** ' + Tx('Sous-total', 'Subtotal') + ' **', RpGTot);
    RpOut('');
  End;
  RpTotals('*** Total ***', RpTot);
  If PrinterActive And RpEjAfter Then PrnEject;
  ConPause := False;
  If ToPrint Then PrnFlush;
  ToPrint := False;
  If ToFileOpen Then
  Begin
    Close(ToFileF);
    Dummy := IOResult;
    ToFileOpen := False;
  End;
End;

{ ---- etiquettes .LBL ---- }

Var
  LbRemark : String;
  LbH, LbW, LbLM, LbLines, LbSpaces, LbAcross : LongInt;
  LbLine : Array[1..16] Of String;

Procedure LbClear;
Var K : LongInt;
Begin
  LbRemark := '3 1/2 x 15/16 by 1';
  LbH := 5; LbW := 35; LbLM := 0; LbLines := 1; LbSpaces := 0; LbAcross := 1;
  For K := 1 To 16 Do LbLine[K] := '';
End;

Function LoadLbl(N : String) : Boolean;
Var K : LongInt;
Begin
  LoadLbl := False;
  LbClear;
  If Not LoadFB(N) Then Exit;
  If (FBLen < 1034) Or (FB[0] <> 2) Then Exit;
  LbRemark := RTrim(FBStr(1, 60));
  LbH := WordAt(FB, 61);
  LbW := WordAt(FB, 63);
  LbLM := WordAt(FB, 65);
  LbLines := WordAt(FB, 67);
  LbSpaces := WordAt(FB, 69);
  LbAcross := WordAt(FB, 71);
  If (LbH < 1) Or (LbH > 16) Then LbH := 5;
  If (LbW < 1) Or (LbW > 120) Then LbW := 35;
  If (LbAcross < 1) Or (LbAcross > 5) Then LbAcross := 1;
  If LbLM > 250 Then LbLM := 0;
  If LbLines > 16 Then LbLines := 1;
  If LbSpaces > 120 Then LbSpaces := 0;
  For K := 1 To 16 Do LbLine[K] := RTrim(FBStr(73 + (K - 1) * 60, 60));
  LoadLbl := True;
End;

Function SaveLbl(N : String) : Boolean;
Var K : LongInt;
Begin
  FillChar(FB, 1034, 32);
  FB[0] := 2;
  FBPut(1, Copy(LbRemark, 1, 60));
  SetWord(FB, 61, LbH);
  SetWord(FB, 63, LbW);
  SetWord(FB, 65, LbLM);
  SetWord(FB, 67, LbLines);
  SetWord(FB, 69, LbSpaces);
  SetWord(FB, 71, LbAcross);
  For K := 1 To 16 Do FBPut(73 + (K - 1) * 60, Copy(LbLine[K], 1, 60));
  FB[1033] := 2;
  SaveLbl := SaveFB(N, 1034);
End;

Var
  LbBuf : Array[1..5, 1..16] Of String;
  LbN : LongInt;

Procedure LbFlush;
Var L, K : LongInt; S : String;
Begin
  If LbN = 0 Then Exit;
  For L := 1 To LbH Do
  Begin
    S := Spaces(LbLM);
    For K := 1 To LbN Do
    Begin
      S := S + PadR(Copy(LbBuf[K, L], 1, LbW), LbW);
      If K < LbN Then S := S + Spaces(LbSpaces);
    End;
    OutLn(RTrim(S));
  End;
  For L := 1 To LbLines Do OutNL;
  LbN := 0;
End;

{ calcule les lignes d'une etiquette pour l'enregistrement en cours }
Procedure LbMake(Sample : Boolean);
Var L, K, J : LongInt; S, T : String; V : TVal;
Begin
  Inc(LbN);
  For L := 1 To 16 Do LbBuf[LbN, L] := '';
  J := 0;
  For L := 1 To LbH Do
  Begin
    If Sample Then S := Rep('X', LbW)
    Else
    Begin
      S := '';
      If Trim(LbLine[L]) <> '' Then
      Begin
        SplitList(LbLine[L], ',');
        For K := 0 To NLst - 1 Do
        Begin
          Eval(LstItem[K], V);
          If ErrNo <> 0 Then Exit;
          If V.T = 'N' Then T := Trim(NumText(V))
          Else If V.T = 'D' Then T := DateText(Round(V.N))
          Else T := Trim(ValText(V));
          If T <> '' Then
          Begin
            If S <> '' Then S := S + ' ';
            S := S + T;
          End;
        End;
      End;
    End;
    { les lignes vides sont retirees (le texte remonte) }
    If S <> '' Then
    Begin
      Inc(J);
      LbBuf[LbN, J] := S;
    End;
  End;
  If LbN >= LbAcross Then LbFlush;
End;

{ LABEL FORM fichier [portee] [FOR] [WHILE] [SAMPLE] [TO PRINT | TO FILE f] }
Procedure RunLabel(Rest : String);
Var Sc : TScope; N, T : String;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD TO SAMPLE ');
  N := FindPath(DefExt(ClT[0], '.LBL'));
  If Not LoadLbl(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant ou invalide : ', 'File does not exist: ') + ShowName(N));
    Exit;
  End;
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  ToPrint := False;
  ToFileOpen := False;
  T := ClGet('TO');
  If KwIs(UpStr(T), 'PRINT') Then ToPrint := True
  Else If KwIs(UpStr(Copy(T, 1, 4)), 'FILE') Then
  Begin
    T := DefPath(DefExt(Trim(Copy(T, 5, 255)), '.TXT'));
    Assign(ToFileF, T);
    Rewrite(ToFileF, 1);
    If IOResult <> 0 Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    ToFileOpen := True;
  End;
  LbN := 0;
  If ClHas('SAMPLE') Then
    Repeat
      LbMake(True);
      LbFlush;
    Until Not AskYN(MsgRow, Tx('Voulez-vous d''autres exemples ? (O/N) ', 'Do you want more samples? (Y/N) '), False);
  ConPause := Not ToPrint And Not ToFileOpen And Not TestMode;
  ConLines := 0;
  ScopeStart(Sc, True);
  While ScopeNext(Sc) Do
  Begin
    LbMake(False);
    If (ErrNo <> 0) Or Interrupted Then Break;
  End;
  LbFlush;
  ConPause := False;
  If ToPrint Then PrnFlush;
  ToPrint := False;
  If ToFileOpen Then
  Begin
    Close(ToFileF);
    Dummy := IOResult;
    ToFileOpen := False;
  End;
End;

{ ---- variables .MEM ---- }

Function LikeMatch(Skel, N : String) : Boolean;
Begin
  LikeMatch := WildMatch(UpStr(Skel), UpStr(N));
End;

{ SAVE TO fichier [ALL LIKE|EXCEPT squelette] }
Procedure SaveMem(Rest : String);
Var N, Skel : String; K, J, L : LongInt; Exc, Ok : Boolean; F : File; H : Array[0..31] Of Byte; B8 : TByte8;
  D : Double; Z : Array[0..255] Of Byte;
Begin
  SplitClauses(Rest, ' TO ALL LIKE EXCEPT ');
  N := DefPath(DefExt(ClGet('TO'), '.MEM'));
  Skel := '';
  Exc := False;
  If ClHas('LIKE') Then Skel := ClGet('LIKE');
  If ClHas('EXCEPT') Then
  Begin
    Skel := ClGet('EXCEPT');
    Exc := True;
  End;
  If Not OkOverwrite(N) Then Exit;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  For K := 0 To NVars - 1 Do
  Begin
    Ok := True;
    If Skel <> '' Then
    Begin
      Ok := LikeMatch(Skel, Vars[K].Name);
      If Exc Then Ok := Not Ok;
    End;
    { une seule fois chaque nom (la plus recente) }
    If Ok And (FindVar(Vars[K].Name) <> K) Then Ok := False;
    If Not Ok Then Continue;
    FillChar(H, 32, 0);
    For J := 1 To Length(Vars[K].Name) Do H[J - 1] := Ord(UpA(Vars[K].Name[J]));
    H[11] := Ord(Vars[K].V.T) Or $80;
    Case Vars[K].V.T Of
      'C' :
        Begin
          L := Length(Vars[K].V.S) + 1;
          H[16] := L And 255;
          H[17] := L Shr 8;
          BlockWrite(F, H, 32, J);
          For J := 1 To Length(Vars[K].V.S) Do Z[J - 1] := Ord(Vars[K].V.S[J]);
          Z[L - 1] := 0;
          BlockWrite(F, Z, L, J);
        End;
      'N', 'D' :
        Begin
          H[16] := 8;
          If Vars[K].V.T = 'N' Then
          Begin
            H[16] := Vars[K].V.W;
            If H[16] = 0 Then H[16] := 10;
            H[17] := Vars[K].V.D;
          End;
          BlockWrite(F, H, 32, J);
          D := Vars[K].V.N;
          Move(D, B8, 8);
          BlockWrite(F, B8, 8, J);
        End;
      'L' :
        Begin
          H[16] := 1;
          BlockWrite(F, H, 32, J);
          Z[0] := Ord(Vars[K].V.L);
          BlockWrite(F, Z, 1, J);
        End;
    End;
  End;
  Z[0] := 26;
  BlockWrite(F, Z, 1, J);
  Close(F);
  Dummy := IOResult;
End;

{ RESTORE FROM fichier [ADDITIVE] }
Procedure RestoreMem(Rest : String);
Var N, Nm : String; F : File; H : Array[0..31] Of Byte; Z : Array[0..255] Of Byte; Got, L, J : LongInt;
  V : TVal; D : Double; T : Char; K : LongInt;
Begin
  SplitClauses(Rest, ' FROM ADDITIVE ');
  N := FindPath(DefExt(ClGet('FROM'), '.MEM'));
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If Not ClHas('ADDITIVE') Then
  Begin
    { les variables privees du niveau courant sont retirees }
    K := NVars - 1;
    While K >= 0 Do
    Begin
      If (Vars[K].Level >= Level) And Not Vars[K].Pub Then DelVar(K);
      Dec(K);
    End;
  End;
  Repeat
    BlockRead(F, H, 1, Got);
    If (Got <> 1) Or (H[0] = 26) Then Break;
    BlockRead(F, H[1], 31, Got);
    If Got <> 31 Then Break;
    Nm := '';
    J := 0;
    While (J < 11) And (H[J] <> 0) Do
    Begin
      Nm := Nm + Chr(H[J]);
      Inc(J);
    End;
    T := Chr(H[11] And $7F);
    L := H[16];
    Case T Of
      'C' :
        Begin
          L := H[16] + H[17] * 256;
          If L > 256 Then L := 256;
          BlockRead(F, Z, L, Got);
          V.T := 'C';
          V.S := '';
          J := 0;
          While (J < L) And (Z[J] <> 0) And (J < 255) Do
          Begin
            V.S := V.S + Chr(Z[J]);
            Inc(J);
          End;
        End;
      'N', 'D' :
        Begin
          BlockRead(F, D, 8, Got);
          If T = 'N' Then ValN(V, D, H[16], H[17]) Else ValD(V, Round(D));
        End;
      'L' :
        Begin
          BlockRead(F, Z, 1, Got);
          ValL(V, Z[0] <> 0);
        End;
    Else
      Break;
    End;
    StoreVar(Nm, V);
  Until False;
  Close(F);
  Dummy := IOResult;
End;

{ ---- catalogue .CAT ---- }

Procedure CatAdd(N, Typ : String);
Var T : String; R : LongInt; Found : Boolean;
Begin
  If SetCatalog = '' Then Exit;
  T := OpenDbf(TmpB, SetCatalog, False);
  If T <> '' Then Exit;
  Found := False;
  For R := 1 To Area[TmpB].RecCount Do
  Begin
    ReadRec(TmpB, R);
    If UpStr(Trim(FieldRaw(TmpB, 2))) = UpStr(NameOf(N)) Then Found := True;
  End;
  If Not Found Then
  Begin
    AppendBlankRec(TmpB);
    SetFieldRaw(TmpB, 1, UpStr(N));
    SetFieldRaw(TmpB, 2, UpStr(NameOf(N)));
    SetFieldRaw(TmpB, 3, UpStr(Copy(BaseName(N), 1, 8)));
    SetFieldRaw(TmpB, 4, Typ);
    SetFieldRaw(TmpB, 5, Tx('Ajout'#130' le ', 'Added ') + DateText(Today));
    SetFieldRaw(TmpB, 6, '  0');
    FlushRec(TmpB);
  End;
  CloseArea(TmpB);
End;

Procedure SetCatalogTo(N : String);
Begin
  N := Trim(N);
  If N = '' Then
  Begin
    SetCatalog := '';
    Exit;
  End;
  N := DefPath(DefExt(N, '.CAT'));
  If Not FileExists(N) Then
  Begin
    NewNF := 7;
    NewF[1].Name := 'PATH'; NewF[1].T := 'C'; NewF[1].Len := 70; NewF[1].Dec := 0;
    NewF[2].Name := 'FILE_NAME'; NewF[2].T := 'C'; NewF[2].Len := 12; NewF[2].Dec := 0;
    NewF[3].Name := 'ALIAS'; NewF[3].T := 'C'; NewF[3].Len := 8; NewF[3].Dec := 0;
    NewF[4].Name := 'TYPE'; NewF[4].T := 'C'; NewF[4].Len := 3; NewF[4].Dec := 0;
    NewF[5].Name := 'TITLE'; NewF[5].T := 'C'; NewF[5].Len := 80; NewF[5].Dec := 0;
    NewF[6].Name := 'CODE'; NewF[6].T := 'N'; NewF[6].Len := 3; NewF[6].Dec := 0;
    NewF[7].Name := 'TAG'; NewF[7].T := 'C'; NewF[7].Len := 4; NewF[7].Dec := 0;
    If Not CreateDbfFile(N) Then
    Begin
      Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
      Exit;
    End;
    Talk(Tx('Nouveau catalogue : ', 'New catalog: ') + ShowName(N));
  End;
  SetCatalog := N;
End;

{ ---- construction d'une condition (requete, Assistant) ---- }

Function QuoteFor(F, C : String) : String;
Var A, K : LongInt; T : Char;
Begin
  QuoteFor := C;
  A := Cur;
  K := FindField(A, F);
  If K = 0 Then Exit;
  T := Area[A].Fld[K].T;
  C := Trim(C);
  Case T Of
    'C', 'M' :
      If (C = '') Or Not (C[1] In ['''', '"', '[']) Then
      Begin
        If Pos('"', C) = 0 Then QuoteFor := '"' + C + '"' Else QuoteFor := '''' + C + '''';
      End;
    'D' : If (C <> '') And IsDigit(C[1]) Then QuoteFor := 'CTOD("' + C + '")';
    'L' :
      If (C <> '') And (C[1] <> '.') Then
        If UpA(C[1]) In ['T', 'Y', 'O'] Then QuoteFor := '.T.' Else QuoteFor := '.F.';
  End;
End;

{ boite de dialogue : champ, operateur, valeur, liaison ; Cond recoit la
  condition ; Faux si Echap sans condition }
Function BuildCondition(Var Cond : String; Title : String) : Boolean;
Var K, Op, Cn : LongInt; F, C, E : String; Done : Boolean;
Const
  OpS : Array[0..6] Of String[3] = ('=', '<>', '>', '<', '>=', '<=', '$');
Begin
  BuildCondition := False;
  Cond := '';
  If Not Area[Cur].Used Then
  Begin
    ErrNoDb;
    Exit;
  End;
  Done := False;
  Repeat
    SaveScreen;
    FillR(0, 2, 79, 3, ' ', AtNorm);
    PutS(1, 2, Title, AtNorm);
    PutS(1, 3, Copy(Tx('Condition : ', 'Condition: ') + Cond, 1, 78), AtEnh);
    LClear;
    For K := 1 To Area[Cur].NF Do
      If Area[Cur].Fld[K].T <> 'M' Then LAdd(PadR(Area[Cur].Fld[K].Name, 11) + Area[Cur].Fld[K].T + PadL(IStr(Area[Cur].Fld[K].Len), 4));
    K := ListBox(2, 5, 22, MinI(NLItem, 14), Tx('Champ', 'Field'), 0);
    If K < 0 Then
    Begin
      RestoreScreen;
      Break;
    End;
    F := Trim(Copy(LItem[K], 1, 10));
    LClear;
    LAdd(Tx('=  Egal '#133, '=  Equal To'));
    LAdd(Tx('<> Diff'#130'rent de', '<> Not Equal To'));
    LAdd(Tx('>  Plus grand que', '>  Greater Than'));
    LAdd(Tx('<  Plus petit que', '<  Less Than'));
    LAdd(Tx('>= Plus grand ou '#130'gal '#133, '>= Greater Than or Equal'));
    LAdd(Tx('<= Plus petit ou '#130'gal '#133, '<= Less Than or Equal'));
    LAdd(Tx('$  Contient', '$  Contains'));
    Op := ListBox(26, 5, 28, 7, Tx('Op'#130'rateur', 'Operator'), 0);
    If Op < 0 Then
    Begin
      RestoreScreen;
      Break;
    End;
    C := '';
    If Not AskLine(Tx('Entrez une valeur : ', 'Enter a character string: '), C, 200) Then
    Begin
      RestoreScreen;
      Break;
    End;
    If Op = 6 Then E := QuoteFor(F, C) + ' $ ' + F
    Else E := F + ' ' + OpS[Op] + ' ' + QuoteFor(F, C);
    Cond := Cond + E;
    PutS(1, 3, Copy(Tx('Condition : ', 'Condition: ') + Cond, 1, 78), AtEnh);
    LClear;
    LAdd(Tx('Aucune autre condition', 'No more conditions'));
    LAdd(Tx('Combiner avec .AND.', 'Combine with .AND.'));
    LAdd(Tx('Combiner avec .OR.', 'Combine with .OR.'));
    Cn := ListBox(30, 9, 28, 3, Tx('Liaison', 'Connect'), 0);
    RestoreScreen;
    Case Cn Of
      1 : Cond := Cond + ' .AND. ';
      2 : Cond := Cond + ' .OR. ';
    Else
      Done := True;
    End;
  Until Done Or Quit;
  If (Cond <> '') And Not Done Then
  Begin
    { condition inachevee : on retire la liaison }
    Cond := RTrim(Cond);
    If Copy(Cond, Length(Cond) - 5, 6) = ' .AND.' Then Cond := RTrim(Copy(Cond, 1, Length(Cond) - 6));
    If Copy(Cond, Length(Cond) - 4, 5) = ' .OR.' Then Cond := RTrim(Copy(Cond, 1, Length(Cond) - 5));
  End;
  BuildCondition := Cond <> '';
End;

{ ---- requete .QRY : SET FILTER TO ... en texte ---- }

Procedure CreateQuery(N : String);
Var C : String;
Begin
  If Not NeedDb Then Exit;
  N := DefPath(DefExt(Trim(N), '.QRY'));
  If Not BuildCondition(C, Tx('Requ'#136'te : ', 'Query: ') + ShowName(N)) Then Exit;
  TLClear;
  TLAdd('* ' + ProgName + ' - ' + Tx('requ'#136'te sur ', 'query on ') + NameOf(Area[Cur].FileName));
  TLAdd('SET FILTER TO ' + C);
  If Not TLSave(N) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'))
  Else
  Begin
    Area[Cur].Filter := C;
    CatAdd(N, 'qry');
    GoTopA(Cur);
  End;
  TLClear;
End;

{ lit la condition d'un .QRY }
Function QueryCond(N : String) : String;
Var K : LongInt; S : String;
Begin
  QueryCond := '';
  N := FindPath(DefExt(Trim(N), '.QRY'));
  If Not TLLoad(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  For K := 0 To NTL - 1 Do
  Begin
    S := Trim(TLGet(K));
    If KwIs(UpStr(Copy(S, 1, 10)), 'SET FILTER') Or StartsWith(UpStr(S), 'SET FILT') Then
    Begin
      S := Trim(Copy(S, Pos(' TO ', UpStr(S)) + 4, 255));
      QueryCond := S;
    End;
  End;
  TLClear;
End;

{ ---- vue .VUE : l'environnement en commandes ---- }

Procedure WriteView(N : String);
Var A, K : LongInt; S : String;
Begin
  N := DefPath(DefExt(Trim(N), '.VUE'));
  TLClear;
  TLAdd('* ' + ProgName + ' - ' + Tx('vue', 'view'));
  TLAdd('CLOSE DATABASES');
  For A := 1 To MaxAreas Do
    If Area[A].Used Then
    Begin
      TLAdd('SELECT ' + IStr(A));
      S := 'USE ' + Area[A].FileName;
      If Area[A].NIdx > 0 Then
      Begin
        S := S + ' INDEX ';
        For K := 1 To Area[A].NIdx Do
        Begin
          If K > 1 Then S := S + ', ';
          S := S + Ix[Area[A].Idx[K]].FileName;
        End;
      End;
      S := S + ' ALIAS ' + Area[A].Alias;
      TLAdd(S);
      If Area[A].Filter <> '' Then TLAdd('SET FILTER TO ' + Area[A].Filter);
      If Area[A].FmtFile <> '' Then TLAdd('SET FORMAT TO ' + Area[A].FmtFile);
    End;
  For A := 1 To MaxAreas Do
    If Area[A].Used And (Area[A].RelInto > 0) And (Area[A].RelExpr <> '') Then
    Begin
      TLAdd('SELECT ' + IStr(A));
      TLAdd('SET RELATION TO ' + Area[A].RelExpr + ' INTO ' + Area[Area[A].RelInto].Alias);
    End;
  TLAdd('SELECT ' + IStr(Cur));
  If Not TLSave(N) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'))
  Else CatAdd(N, 'vue');
  TLClear;
End;

Procedure SetViewTo(N : String);
Var K, C : LongInt; L : Array[0..63] Of String;
Begin
  N := FindPath(DefExt(Trim(N), '.VUE'));
  If Not TLLoad(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  C := MinI(NTL, 64);
  For K := 0 To C - 1 Do L[K] := TLGet(K);
  TLClear;
  For K := 0 To C - 1 Do
  Begin
    If (Trim(L[K]) = '') Or (Trim(L[K])[1] = '*') Then Continue;
    ExecCommand(L[K]);
    If ErrNo <> 0 Then Break;
  End;
End;

{ CREATE VIEW : choisir les fichiers, leurs index, les relations }
Procedure CreateView(N : String);
Var K, A, B : LongInt; F, S : String; Done : Boolean;
Begin
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  Done := False;
  Repeat
    LClear;
    LAdd(Tx('Ouvrir un fichier dans une zone', 'Set Up: open a database file'));
    LAdd(Tx('Relier deux zones', 'Relate two work areas'));
    LAdd(Tx('Filtre de la zone choisie', 'Filter for the selected area'));
    LAdd(Tx('Enregistrer la vue et sortir', 'Save view and exit'));
    LAdd(Tx('Abandonner', 'Abandon'));
    K := ListBox(20, 4, 40, 5, Tx('Vue : ', 'View: ') + UpStr(N), 0);
    Case K Of
      0 :
        Begin
          F := PickFile('*.DBF', Tx('Fichier', 'File'), False);
          If F <> '' Then
          Begin
            A := 0;
            For B := MaxAreas DownTo 1 Do If Not Area[B].Used Then A := B;
            If A = 0 Then A := Cur;
            S := PickFile('*.NDX', 'Index', False);
            ExecCommand('SELECT ' + IStr(A));
            If S <> '' Then ExecCommand('USE ' + F + ' INDEX ' + S) Else ExecCommand('USE ' + F);
            If ErrNo <> 0 Then
            Begin
              MsgBox(ErrMsg);
              ErrNo := 0;
            End;
          End;
        End;
      1 :
        Begin
          LClear;
          For A := 1 To MaxAreas Do
            If Area[A].Used Then LAdd(IStr(A) + ' ' + Area[A].Alias);
          If NLItem < 2 Then
          Begin
            MsgBox(Tx('Il faut ouvrir au moins deux fichiers.', 'At least two files must be open.'));
            Continue;
          End;
          A := ListBox(20, 6, 20, NLItem, Tx('De la zone', 'From area'), 0);
          If A < 0 Then Continue;
          B := ListBox(42, 6, 20, NLItem, Tx('Vers la zone', 'Into area'), 0);
          If (B < 0) Or (B = A) Then Continue;
          S := LItem[A];
          A := 0;
          Val(Copy(S, 1, Pos(' ', S) - 1), A, K);
          S := '';
          If AskLine(Tx('Expression de la relation : ', 'Relation expression: '), S, 200) And (S <> '') Then
          Begin
            ExecCommand('SELECT ' + IStr(A));
            ExecCommand('SET RELATION TO ' + S + ' INTO ' + Trim(Copy(LItem[B], Pos(' ', LItem[B]) + 1, 20)));
            If ErrNo <> 0 Then
            Begin
              MsgBox(ErrMsg);
              ErrNo := 0;
            End;
          End;
        End;
      2 :
        If Area[Cur].Used Then
        Begin
          If BuildCondition(S, Tx('Filtre de ', 'Filter for ') + Area[Cur].Alias) Then Area[Cur].Filter := S;
        End;
      3 :
        Begin
          WriteView(N);
          Done := True;
        End;
    Else
      Done := True;
    End;
  Until Done Or Quit;
End;

{ ---- ecran de saisie .FMT ---- }

Var
  FmtL : Array[0..199] Of String[160];
  NFmtL : LongInt;
  FmtFor : LongInt;            { zone pour laquelle FmtL est charge }
  FmtName : String;

Function LoadFormat(N : String) : Boolean;
Var K : LongInt;
Begin
  LoadFormat := False;
  NFmtL := 0;
  If Not TLLoad(N) Then Exit;
  For K := 0 To MinI(NTL, 200) - 1 Do
  Begin
    FmtL[NFmtL] := Copy(TLGet(K), 1, 160);
    Inc(NFmtL);
  End;
  TLClear;
  FmtName := N;
  LoadFormat := True;
End;

Procedure RunFormat(A : LongInt);
Var K : LongInt; S : String; Sv : LongInt;
Begin
  If Area[A].FmtFile = '' Then Exit;
  If UpStr(FmtName) <> UpStr(Area[A].FmtFile) Then
    If Not LoadFormat(Area[A].FmtFile) Then Exit;
  Sv := Cur;
  Cur := A;
  For K := 0 To NFmtL - 1 Do
  Begin
    S := Trim(FmtL[K]);
    If (S <> '') And (S[1] = '@') Then
    Begin
      AtCmd(Copy(S, 2, 255));
      If ErrNo <> 0 Then
      Begin
        ErrNo := 0;
        Break;
      End;
    End;
  End;
  Cur := Sv;
End;

{ peintre d'ecran : textes et champs places sur une grille ; ecrit le .FMT }
Type
  TScrItem = Record
    Row, Col : LongInt;
    IsGet : Boolean;
    Txt : String[80];
  End;

Var
  SItem : Array[0..199] Of TScrItem;
  NSItem : LongInt;

Function SItemW(K : LongInt) : LongInt;
Var F : LongInt;
Begin
  SItemW := Length(SItem[K].Txt);
  If SItem[K].IsGet Then
  Begin
    F := FindField(Cur, SItem[K].Txt);
    If F > 0 Then SItemW := FieldDispW(Cur, F);
  End;
End;

Function SItemAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  SItemAt := -1;
  For K := 0 To NSItem - 1 Do
    If (SItem[K].Row = Y) And (X >= SItem[K].Col) And (X < SItem[K].Col + SItemW(K)) Then SItemAt := K;
End;

Procedure ScreenLoad(N : String);
Var K, P, R, C, Code : LongInt; S, U, T : String;
Begin
  NSItem := 0;
  If Not TLLoad(N) Then Exit;
  For K := 0 To NTL - 1 Do
  Begin
    S := Trim(TLGet(K));
    If (S = '') Or (S[1] <> '@') Then Continue;
    Delete(S, 1, 1);
    SplitClauses(S, ' SAY GET PICTURE ');
    P := Pos(',', ClT[0]);
    If P = 0 Then Continue;
    Val(Trim(Copy(ClT[0], 1, P - 1)), R, Code);
    Val(Trim(Copy(ClT[0], P + 1, 10)), C, Code);
    If ClHas('SAY') And (NSItem < 200) Then
    Begin
      U := ClGet('SAY');
      If (U <> '') And (U[1] In ['"', '''']) Then U := Copy(U, 2, Length(U) - 2);
      SItem[NSItem].Row := R; SItem[NSItem].Col := C; SItem[NSItem].IsGet := False;
      SItem[NSItem].Txt := U;
      Inc(NSItem);
      C := C + Length(U) + 1;
    End;
    If ClHas('GET') And (NSItem < 200) Then
    Begin
      T := ClGet('GET');
      SItem[NSItem].Row := R; SItem[NSItem].Col := C; SItem[NSItem].IsGet := True;
      SItem[NSItem].Txt := UpStr(T);
      Inc(NSItem);
    End;
  End;
  TLClear;
End;

Function ScreenSave(N : String) : Boolean;
Var K, J, M : LongInt; T : TScrItem;
Begin
  { tri par ligne puis colonne }
  For K := 0 To NSItem - 2 Do
  Begin
    M := K;
    For J := K + 1 To NSItem - 1 Do
      If (SItem[J].Row < SItem[M].Row) Or ((SItem[J].Row = SItem[M].Row) And (SItem[J].Col < SItem[M].Col)) Then M := J;
    T := SItem[K]; SItem[K] := SItem[M]; SItem[M] := T;
  End;
  TLClear;
  For K := 0 To NSItem - 1 Do
    If SItem[K].IsGet Then TLAdd('@ ' + IStr(SItem[K].Row) + ', ' + IStr(SItem[K].Col) + ' GET ' + SItem[K].Txt)
    Else If Pos('"', SItem[K].Txt) = 0 Then TLAdd('@ ' + IStr(SItem[K].Row) + ', ' + IStr(SItem[K].Col) + ' SAY "' + SItem[K].Txt + '"')
    Else TLAdd('@ ' + IStr(SItem[K].Row) + ', ' + IStr(SItem[K].Col) + ' SAY ''' + SItem[K].Txt + '''');
  ScreenSave := TLSave(N);
  TLClear;
End;

Procedure ScreenPainter(N : String);
Var X, Y, K, J, Key, Sel : LongInt; S : String; Done, Changed : Boolean;
Begin
  If Not NeedDb Then Exit;
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  N := DefExt(N, '.FMT');
  If FileExists(FindPath(N)) Then N := FindPath(N) Else N := DefPath(N);
  If FileExists(N) Then ScreenLoad(N)
  Else
  Begin
    { disposition de depart : tous les champs, un par ligne }
    NSItem := 0;
    For K := 1 To MinI(Area[Cur].NF, 18) Do
    Begin
      SItem[NSItem].Row := K + 1; SItem[NSItem].Col := 2; SItem[NSItem].IsGet := False;
      SItem[NSItem].Txt := Area[Cur].Fld[K].Name;
      Inc(NSItem);
      SItem[NSItem].Row := K + 1; SItem[NSItem].Col := 14; SItem[NSItem].IsGet := True;
      SItem[NSItem].Txt := Area[Cur].Fld[K].Name;
      Inc(NSItem);
    End;
  End;
  X := 0; Y := 1;
  Sel := -1;
  Done := False;
  Changed := False;
  Repeat
    FillR(0, 0, 79, StatRow - 1, ' ', AtNorm);
    PutS(0, 0, PadR(Tx(' F10 : champ   Entr'#130'e : prendre/poser   Suppr : retirer   Ctrl+W : enregistrer   Echap',
      ' F10: field   Enter: pick up/drop   Del: remove   ^W: save   Esc: abandon'), 80), $70);
    For K := 0 To NSItem - 1 Do
    Begin
      If SItem[K].IsGet Then
      Begin
        J := FindField(Cur, SItem[K].Txt);
        If J > 0 Then S := Rep(Area[Cur].Fld[J].T, FieldDispW(Cur, J)) Else S := Rep('X', 8);
        If K = Sel Then PutS(SItem[K].Col, SItem[K].Row, S, $1E) Else PutS(SItem[K].Col, SItem[K].Row, S, $70);
      End
      Else If K = Sel Then PutS(SItem[K].Col, SItem[K].Row, SItem[K].Txt, $1E)
      Else PutS(SItem[K].Col, SItem[K].Row, SItem[K].Txt, AtNorm);
    End;
    StatInfo := Tx('Lig:', 'Row:') + IStr(Y) + ' Col:' + IStr(X);
    RefreshBottom('MODIFY SCREEN', '', ShowName(N));
    StatInfo := '';
    CurX := X; CurY := Y; CurOn := True;
    Key := GetKey;
    Case Key Of
      kUp : If Y > 1 Then Dec(Y);
      kDown : If Y < StatRow - 1 Then Inc(Y);
      kLeft : If X > 0 Then Dec(X);
      kRight : If X < 79 Then Inc(X);
      kHome : X := 0;
      kEnd : X := 79;
      kEnter :
        If Sel >= 0 Then
        Begin
          SItem[Sel].Row := Y;
          SItem[Sel].Col := X;
          Sel := -1;
          Changed := True;
        End
        Else Sel := SItemAt(X, Y);
      kDel :
        Begin
          K := SItemAt(X, Y);
          If K >= 0 Then
          Begin
            For J := K To NSItem - 2 Do SItem[J] := SItem[J + 1];
            Dec(NSItem);
            Sel := -1;
            Changed := True;
          End;
        End;
      kF10 :
        If NSItem < 200 Then
        Begin
          LClear;
          For K := 1 To Area[Cur].NF Do LAdd(Area[Cur].Fld[K].Name);
          K := ListBox(50, 2, 14, MinI(NLItem, 14), Tx('Champ', 'Field'), 0);
          If K >= 0 Then
          Begin
            SItem[NSItem].Row := Y; SItem[NSItem].Col := X; SItem[NSItem].IsGet := True;
            SItem[NSItem].Txt := LItem[K];
            Inc(NSItem);
            Changed := True;
          End;
        End;
      kCtW, kCtEnd :
        Begin
          If Not ScreenSave(N) Then MsgBox(Tx('Ecriture impossible.', 'Cannot write file.'))
          Else
          Begin
            CatAdd(N, 'fmt');
            FmtName := '';
          End;
          Done := True;
        End;
      kEsc :
        If Not Changed Or AskYN(MsgRow, Tx('Abandonner les modifications ? (O/N) ', 'Are you sure you want to abandon operation? (Y/N) '), False) Then Done := True;
    Else
      If (Key >= 32) And (Key < 256) And (NSItem < 200) Then
      Begin
        { texte tape : ajoute a un texte qui finit ici, ou nouveau texte }
        K := SItemAt(X - 1, Y);
        If (K >= 0) And Not SItem[K].IsGet And (SItem[K].Col + Length(SItem[K].Txt) = X) Then
          SItem[K].Txt := SItem[K].Txt + Chr(Key)
        Else
        Begin
          SItem[NSItem].Row := Y; SItem[NSItem].Col := X; SItem[NSItem].IsGet := False;
          SItem[NSItem].Txt := Chr(Key);
          Inc(NSItem);
        End;
        If X < 79 Then Inc(X);
        Changed := True;
      End
      Else If Key = kBS Then
      Begin
        K := SItemAt(X - 1, Y);
        If (K >= 0) And Not SItem[K].IsGet Then
        Begin
          S := SItem[K].Txt;
          Delete(S, X - SItem[K].Col, 1);
          SItem[K].Txt := S;
          If S = '' Then
          Begin
            For J := K To NSItem - 2 Do SItem[J] := SItem[J + 1];
            Dec(NSItem);
          End;
          Dec(X);
          Changed := True;
        End;
      End;
    End;
  Until Done Or Quit;
  CurOn := False;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
End;

{ ---- peintre de rapport ---- }

Function NumEditVal(Prompt : String; V, Lo, Hi : LongInt) : LongInt;
Var S : String; N, C : LongInt;
Begin
  NumEditVal := V;
  S := IStr(V);
  If AskLine(Prompt, S, 5) Then
  Begin
    Val(Trim(S), N, C);
    If (C = 0) And (N >= Lo) And (N <= Hi) Then NumEditVal := N;
  End;
End;

Function YesNoText(B : Boolean) : String;
Begin
  If B Then YesNoText := Tx('Oui', 'Yes') Else YesNoText := Tx('Non', 'No');
End;

{ apercu du rapport en bas de l'ecran }
Procedure DrawReportFormat(Sel : LongInt);
Var K, X, W : LongInt; S, H : String;
Begin
  FillR(0, 15, 79, StatRow - 1, ' ', AtNorm);
  PutS(0, 15, PadC(Tx(' Format du rapport ', ' Report Format '), 80), $70);
  X := 0;
  S := '';
  H := '';
  For K := 1 To RpNCol Do
  Begin
    W := RpCol[K].Width;
    If K = Sel Then H := H + Rep(#219, W) + ' '
    Else H := H + Rep('>', W) + ' ';
    S := S + PadR(SemiPart(RpCol[K].Hdr, 0), W) + ' ';
  End;
  PutS(0, 17, Copy(S, 1, 80), AtNorm);
  If TypeOf(RpCol[MaxI(1, Sel)].Expr) = 'N' Then ;
  PutS(0, 18, Copy(H, 1, 80), AtEnh);
End;

Procedure ReportDesigner(N : String; IsNew : Boolean);
Var M, K, Sel, Key : LongInt; S : String; Done, Saved : Boolean;
Const
  MN : Array[0..4] Of String[12] = ('Options', 'Groups', 'Columns', 'Locate', 'Exit');
  MF : Array[0..4] Of String[12] = ('Options', 'Groupes', 'Colonnes', 'Situe', 'Sortie');
Begin
  If Not NeedDb Then Exit;
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  N := DefExt(N, '.FRM');
  If FileExists(FindPath(N)) Then N := FindPath(N) Else N := DefPath(N);
  If Not FileExists(N) Or Not LoadFrm(N) Then RpClear;
  M := 0;
  If RpNCol = 0 Then
  Begin
    RpNCol := 1;
    M := 2;
  End;
  Sel := 1;
  Done := False;
  Saved := False;
  Repeat
    FillR(0, 0, 79, StatRow - 1, ' ', AtNorm);
    FillR(0, 0, 79, 0, ' ', $70);
    For K := 0 To 4 Do
    Begin
      If Fr Then S := ' ' + MF[K] + ' ' Else S := ' ' + MN[K] + ' ';
      If K = M Then PutS(K * 13, 0, S, $07) Else PutS(K * 13, 0, S, $70);
    End;
    PutS(66, 0, TimeStr, $70);
    DrawReportFormat(Sel);
    LClear;
    Case M Of
      0 :
        Begin
          LAdd(PadR(Tx('Titre de la page', 'Page title'), 26) + Copy(RpTitle, 1, 30));
          LAdd(PadR(Tx('Largeur de la page', 'Page width (positions)'), 26) + IStr(RpWidth));
          LAdd(PadR(Tx('Marge gauche', 'Left margin'), 26) + IStr(RpLM));
          LAdd(PadR(Tx('Marge droite', 'Right margin'), 26) + IStr(RpRM));
          LAdd(PadR(Tx('Lignes par page', 'Lines per page'), 26) + IStr(RpLines));
          LAdd(PadR(Tx('Double interligne', 'Double space report'), 26) + YesNoText(RpDbl));
          LAdd(PadR(Tx('Saut de page avant', 'Page eject before printing'), 26) + YesNoText(RpEjBefore));
          LAdd(PadR(Tx('Saut de page apr'#138's', 'Page eject after printing'), 26) + YesNoText(RpEjAfter));
          LAdd(PadR(Tx('Page simple (PLAIN)', 'Plain page'), 26) + YesNoText(RpPlain));
        End;
      1 :
        Begin
          LAdd(PadR(Tx('Grouper sur l''expression', 'Group on expression'), 28) + Copy(RpGrp, 1, 28));
          LAdd(PadR(Tx('En-t'#136'te du groupe', 'Group heading'), 28) + Copy(RpGrpHdr, 1, 28));
          LAdd(PadR(Tx('Rapport de synth'#138'se seul', 'Summary report only'), 28) + YesNoText(RpSummary));
          LAdd(PadR(Tx('Saut de page apr'#138's groupe', 'Page eject after group'), 28) + YesNoText(RpGrpEject));
          LAdd(PadR(Tx('Sous-groupe sur', 'Sub-group on expression'), 28) + Copy(RpSub, 1, 28));
          LAdd(PadR(Tx('En-t'#136'te du sous-groupe', 'Sub-group heading'), 28) + Copy(RpSubHdr, 1, 28));
        End;
      2 :
        Begin
          LAdd(PadR(Tx('Contenu', 'Contents'), 18) + Copy(RpCol[Sel].Expr, 1, 36));
          LAdd(PadR(Tx('En-t'#136'te', 'Heading'), 18) + Copy(RpCol[Sel].Hdr, 1, 36));
          LAdd(PadR(Tx('Largeur', 'Width'), 18) + IStr(RpCol[Sel].Width));
          LAdd(PadR(Tx('D'#130'cimales', 'Decimal places'), 18) + IStr(RpCol[Sel].Dec));
          LAdd(PadR(Tx('Total de la colonne', 'Total this column'), 18) + YesNoText(RpCol[Sel].Tot));
          LAdd(Tx('Colonne suivante (PgSuiv)', 'Next column (PgDn)'));
          LAdd(Tx('Colonne pr'#130'c'#130'dente (PgPr'#130'c)', 'Previous column (PgUp)'));
          LAdd(Tx('Ins'#130'rer une colonne (^N)', 'Insert column (^N)'));
          LAdd(Tx('Retirer la colonne (^U)', 'Delete column (^U)'));
        End;
      3 :
        For K := 1 To RpNCol Do LAdd(IStr(K) + ' ' + Copy(RpCol[K].Expr, 1, 40));
      4 :
        Begin
          LAdd(Tx('Enregistrer', 'Save'));
          LAdd(Tx('Abandonner', 'Abandon'));
        End;
    End;
    If M = 2 Then
    Begin
      StatInfo := Tx('Colonne : ', 'Column: ') + IStr(Sel);
      RefreshBottom('CREATE REPORT', '', Tx('Entrez une expression pour la colonne.', 'Enter a field name or an expression to display in the column.'));
      StatInfo := '';
    End
    Else RefreshBottom('CREATE REPORT', '', ShowName(N));
    K := ListBox(M * 13, 2, 62 - M * 3, NLItem, '', 0);
    If K = -2 - (kLeft Shr 8) Then
    Begin
      M := (M + 4) Mod 5;
      Continue;
    End;
    If K = -2 - (kRight Shr 8) Then
    Begin
      M := (M + 1) Mod 5;
      Continue;
    End;
    If K < 0 Then
    Begin
      If AskYN(MsgRow, Tx('Enregistrer le rapport ? (O/N) ', 'Save report? (Y/N) '), True) Then
      Begin
        Saved := True;
      End;
      Done := True;
      Continue;
    End;
    Case M Of
      0 :
        Case K Of
          0 :
            Begin
              S := RpTitle;
              If AskLine(Tx('Titre (; s'#130'pare les lignes) : ', 'Title (; separates lines): '), S, 250) Then RpTitle := S;
            End;
          1 : RpWidth := NumEditVal(Tx('Largeur : ', 'Width: '), RpWidth, 1, 500);
          2 : RpLM := NumEditVal(Tx('Marge gauche : ', 'Left margin: '), RpLM, 0, 100);
          3 : RpRM := NumEditVal(Tx('Marge droite : ', 'Right margin: '), RpRM, 0, 100);
          4 : RpLines := NumEditVal(Tx('Lignes par page : ', 'Lines per page: '), RpLines, 1, 500);
          5 : RpDbl := Not RpDbl;
          6 : RpEjBefore := Not RpEjBefore;
          7 : RpEjAfter := Not RpEjAfter;
          8 : RpPlain := Not RpPlain;
        End;
      1 :
        Case K Of
          0 : Begin S := RpGrp; If AskLine(Tx('Grouper sur : ', 'Group on: '), S, 200) Then RpGrp := S; End;
          1 : Begin S := RpGrpHdr; If AskLine(Tx('En-t'#136'te : ', 'Heading: '), S, 200) Then RpGrpHdr := S; End;
          2 : RpSummary := Not RpSummary;
          3 : RpGrpEject := Not RpGrpEject;
          4 : Begin S := RpSub; If AskLine(Tx('Sous-groupe sur : ', 'Sub-group on: '), S, 200) Then RpSub := S; End;
          5 : Begin S := RpSubHdr; If AskLine(Tx('En-t'#136'te : ', 'Heading: '), S, 200) Then RpSubHdr := S; End;
        End;
      2 :
        Case K Of
          0 :
            Begin
              S := RpCol[Sel].Expr;
              If AskLine(Tx('Contenu : ', 'Contents: '), S, 200) Then
              Begin
                If (S <> '') And (TypeOf(S) = 'U') Then
                Begin
                  MsgBox(Tx('Expression invalide : ', 'Invalid expression: ') + S);
                  ErrNo := 0;
                End
                Else
                Begin
                  RpCol[Sel].Expr := S;
                  { largeur, en-tete et total proposes }
                  If S <> '' Then
                  Begin
                    K := FindField(Cur, S);
                    If K > 0 Then
                    Begin
                      RpCol[Sel].Width := MaxI(FieldDispW(Cur, K), Length(Area[Cur].Fld[K].Name));
                      If Area[Cur].Fld[K].T = 'M' Then RpCol[Sel].Width := 30;
                      RpCol[Sel].Dec := Area[Cur].Fld[K].Dec;
                      If RpCol[Sel].Hdr = '' Then RpCol[Sel].Hdr := Area[Cur].Fld[K].Name;
                      RpCol[Sel].Tot := Area[Cur].Fld[K].T = 'N';
                    End;
                  End;
                End;
              End;
            End;
          1 : Begin S := RpCol[Sel].Hdr; If AskLine(Tx('En-t'#136'te (; s'#130'pare les lignes) : ', 'Heading (; separates lines): '), S, 200) Then RpCol[Sel].Hdr := S; End;
          2 : RpCol[Sel].Width := NumEditVal(Tx('Largeur : ', 'Width: '), RpCol[Sel].Width, 1, 250);
          3 : RpCol[Sel].Dec := NumEditVal(Tx('D'#130'cimales : ', 'Decimal places: '), RpCol[Sel].Dec, 0, 15);
          4 : RpCol[Sel].Tot := Not RpCol[Sel].Tot;
          5 :
            If Sel < 24 Then
            Begin
              Inc(Sel);
              If Sel > RpNCol Then
              Begin
                RpNCol := Sel;
                RpCol[Sel].Expr := ''; RpCol[Sel].Hdr := ''; RpCol[Sel].Width := 10; RpCol[Sel].Dec := 0; RpCol[Sel].Tot := False;
              End;
            End;
          6 : If Sel > 1 Then Dec(Sel);
          7 :
            If RpNCol < 24 Then
            Begin
              For K := RpNCol DownTo Sel Do RpCol[K + 1] := RpCol[K];
              Inc(RpNCol);
              RpCol[Sel].Expr := ''; RpCol[Sel].Hdr := ''; RpCol[Sel].Width := 10; RpCol[Sel].Dec := 0; RpCol[Sel].Tot := False;
            End;
          8 :
            If RpNCol > 1 Then
            Begin
              For K := Sel To RpNCol - 1 Do RpCol[K] := RpCol[K + 1];
              Dec(RpNCol);
              If Sel > RpNCol Then Sel := RpNCol;
            End;
        End;
      3 :
        Begin
          Sel := K + 1;
          M := 2;
        End;
      4 :
        Begin
          Saved := K = 0;
          Done := True;
        End;
    End;
  Until Done Or Quit;
  If Saved Then
  Begin
    { colonnes vides retirees }
    Key := 0;
    For K := 1 To RpNCol Do
      If RpCol[K].Expr <> '' Then
      Begin
        Inc(Key);
        RpCol[Key] := RpCol[K];
      End;
    RpNCol := Key;
    If SaveFrm(N) Then CatAdd(N, 'frm') Else MsgBox(Tx('Ecriture impossible.', 'Cannot write file.'));
  End;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
End;

{ ---- peintre d'etiquettes ---- }

Procedure LabelDesigner(N : String);
Var M, K, Key : LongInt; S : String; Done, Saved : Boolean;
Begin
  If Not NeedDb Then Exit;
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  N := DefExt(N, '.LBL');
  If FileExists(FindPath(N)) Then N := FindPath(N) Else N := DefPath(N);
  If Not FileExists(N) Or Not LoadLbl(N) Then LbClear;
  M := 0;
  Done := False;
  Saved := False;
  Repeat
    FillR(0, 0, 79, StatRow - 1, ' ', AtNorm);
    FillR(0, 0, 79, 0, ' ', $70);
    If M = 0 Then PutS(0, 0, ' Options ', $07) Else PutS(0, 0, ' Options ', $70);
    If M = 1 Then PutS(13, 0, Tx(' Contenu ', ' Contents '), $07) Else PutS(13, 0, Tx(' Contenu ', ' Contents '), $70);
    If M = 2 Then PutS(26, 0, Tx(' Sortie ', ' Exit '), $07) Else PutS(26, 0, Tx(' Sortie ', ' Exit '), $70);
    PutS(66, 0, TimeStr, $70);
    { apercu de l'etiquette }
    PutS(2, 17, Tx('Apercu de l''etiquette :', 'Label preview:'), AtNorm);
    For K := 1 To MinI(LbH, 4) Do
      PutS(2 + LbLM Mod 20, 17 + K, Copy(PadR(Rep('X', LbW), LbW), 1, 60), AtEnh);
    LClear;
    Case M Of
      0 :
        Begin
          LAdd(PadR(Tx('Format pr'#130'd'#130'fini', 'Predefined size'), 26) + LbRemark);
          LAdd(PadR(Tx('Largeur de l'''#130'tiquette', 'Label width'), 26) + IStr(LbW));
          LAdd(PadR(Tx('Hauteur de l'''#130'tiquette', 'Label height'), 26) + IStr(LbH));
          LAdd(PadR(Tx('Marge gauche', 'Left margin'), 26) + IStr(LbLM));
          LAdd(PadR(Tx('Lignes entre les '#130'tiquettes', 'Lines between labels'), 26) + IStr(LbLines));
          LAdd(PadR(Tx('Espaces entre les '#130'tiquettes', 'Spaces between labels'), 26) + IStr(LbSpaces));
          LAdd(PadR(Tx(#144'tiquettes c'#147'te '#133' c'#147'te', 'Labels across page'), 26) + IStr(LbAcross));
        End;
      1 :
        For K := 1 To LbH Do LAdd(PadL(IStr(K), 2) + ' ' + Copy(LbLine[K], 1, 50));
      2 :
        Begin
          LAdd(Tx('Enregistrer', 'Save'));
          LAdd(Tx('Abandonner', 'Abandon'));
        End;
    End;
    RefreshBottom('CREATE LABEL', '', ShowName(N));
    K := ListBox(M * 13, 2, 56, NLItem, '', 0);
    If K = -2 - (kLeft Shr 8) Then
    Begin
      M := (M + 2) Mod 3;
      Continue;
    End;
    If K = -2 - (kRight Shr 8) Then
    Begin
      M := (M + 1) Mod 3;
      Continue;
    End;
    If K < 0 Then
    Begin
      Saved := AskYN(MsgRow, Tx('Enregistrer les '#130'tiquettes ? (O/N) ', 'Save labels? (Y/N) '), True);
      Done := True;
      Continue;
    End;
    Case M Of
      0 :
        Case K Of
          0 :
            Begin
              LClear;
              LAdd('15/16 x 3 1/2 by 1');
              LAdd('15/16 x 3 1/2 by 2');
              LAdd('15/16 x 3 1/2 by 3');
              LAdd('15/16 x 4 by 1');
              LAdd('1 7/16 x 5 by 1');
              LAdd('3 2/3 x 3 1/3 by 3 (Cheshire)');
              Key := ListBox(30, 4, 32, 6, '', 0);
              Case Key Of
                0 : Begin LbW := 35; LbH := 5; LbAcross := 1; LbSpaces := 0; LbLines := 1; End;
                1 : Begin LbW := 35; LbH := 5; LbAcross := 2; LbSpaces := 2; LbLines := 1; End;
                2 : Begin LbW := 35; LbH := 5; LbAcross := 3; LbSpaces := 2; LbLines := 1; End;
                3 : Begin LbW := 40; LbH := 5; LbAcross := 1; LbSpaces := 0; LbLines := 1; End;
                4 : Begin LbW := 65; LbH := 8; LbAcross := 1; LbSpaces := 0; LbLines := 1; End;
                5 : Begin LbW := 32; LbH := 5; LbAcross := 3; LbSpaces := 2; LbLines := 1; End;
              End;
              If Key >= 0 Then LbRemark := LItem[Key];
            End;
          1 : LbW := NumEditVal(Tx('Largeur : ', 'Width: '), LbW, 1, 120);
          2 : LbH := NumEditVal(Tx('Hauteur : ', 'Height: '), LbH, 1, 16);
          3 : LbLM := NumEditVal(Tx('Marge gauche : ', 'Left margin: '), LbLM, 0, 250);
          4 : LbLines := NumEditVal(Tx('Lignes entre : ', 'Lines between: '), LbLines, 0, 16);
          5 : LbSpaces := NumEditVal(Tx('Espaces entre : ', 'Spaces between: '), LbSpaces, 0, 120);
          6 : LbAcross := NumEditVal(Tx('Nombre c'#147'te '#133' c'#147'te : ', 'Labels across: '), LbAcross, 1, 5);
        End;
      1 :
        Begin
          S := LbLine[K + 1];
          If AskLine(Tx('Ligne ', 'Line ') + IStr(K + 1) + ' : ', S, 60) Then
          Begin
            If (Trim(S) <> '') And (TypeOf(S) = 'U') Then
            Begin
              MsgBox(Tx('Expression invalide : ', 'Invalid expression: ') + S);
              ErrNo := 0;
            End
            Else LbLine[K + 1] := S;
          End;
        End;
      2 :
        Begin
          Saved := K = 0;
          Done := True;
        End;
    End;
  Until Done Or Quit;
  If Saved Then
  Begin
    If SaveLbl(N) Then CatAdd(N, 'lbl') Else MsgBox(Tx('Ecriture impossible.', 'Cannot write file.'));
  End;
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0; ConY := ConTop;
End;

{ ==================================================================== }
{ Partie 12 - Programmes (.PRG) : chargement, procedures, appels       }
{ ==================================================================== }

Type
  TPrg = Record
    Name : String;
    First, Count, Body : LongInt;   { Body : fin du programme principal }
  End;

  TFrame = Record
    Prg, PC, EndPC, StartPC, WBase, Lvl : LongInt;
    NPar : LongInt;
    ParN, RefN : Array[1..9] Of String[10];
  End;

Var
  PrgLn : Array[0..MaxPrgLines - 1] Of PStr;
  NPrgLn : LongInt;
  Prg : Array[1..MaxPrg] Of TPrg;
  NPrg : LongInt;
  ProcName : Array[0..255] Of String[10];
  ProcPrg, ProcLine : Array[0..255] Of LongInt;
  NProc : LongInt;
  Frames : Array[1..MaxFrames] Of TFrame;
  NFrames : LongInt;
  WStack : Array[0..MaxCtl - 1] Of LongInt;
  NW : LongInt;
  PendV : Array[1..9] Of TVal;
  PendRef : Array[1..9] Of String[10];
  NPend : LongInt;
  CancelAll : Boolean;
  ResumeFlag : Boolean;
  SuspendDepth : LongInt;
  OnErrorCmd, OnEscapeCmd, OnKeyCmd : String;
  InOnError : Boolean;
  FreshLine : Boolean;
  FieldsList : String;         { SET FIELDS TO }
  FieldsOn : Boolean;
  Hist : Array[0..MaxHist - 1] Of String;
  NHist : LongInt;
  RetryFlag : Boolean;

Procedure ClearPrograms;
Var K : LongInt;
Begin
  For K := 0 To NPrgLn - 1 Do DisposeStr(PrgLn[K]);
  NPrgLn := 0;
  NPrg := 0;
  NProc := 0;
End;

{ premier mot (majuscules) d'une ligne et le reste }
Procedure FirstWord(S : String; Var W, Rest : String);
Var K : LongInt;
Begin
  S := Trim(S);
  K := 1;
  While (K <= Length(S)) And IsIdCh(S[K]) Do Inc(K);
  W := UpStr(Copy(S, 1, K - 1));
  Rest := Trim(Copy(S, K, 255));
End;

{ retire le commentaire && (hors des chaines) }
Function StripComment(S : String) : String;
Var K : LongInt; Q : Char;
Begin
  Q := #0;
  K := 1;
  While K < Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      If S[K] = Q Then Q := #0;
    End
    Else If (S[K] = '"') Or (S[K] = '''') Then Q := S[K]
    Else If S[K] = '[' Then Q := ']'
    Else If (S[K] = '&') And (S[K + 1] = '&') Then
    Begin
      StripComment := RTrim(Copy(S, 1, K - 1));
      Exit;
    End;
    Inc(K);
  End;
  StripComment := S;
End;

{ charge un programme ; rend son numero ou 0 }
Function LoadPrg(N : String) : LongInt;
Var K, J, P : LongInt; W, R, U : String;
Begin
  LoadPrg := 0;
  For K := 1 To NPrg Do
    If UpStr(Prg[K].Name) = UpStr(N) Then
    Begin
      LoadPrg := K;
      Exit;
    End;
  If NPrg >= MaxPrg Then
  Begin
    If NFrames > 0 Then
    Begin
      Fail(36, Tx('Trop de fichiers ouverts.', 'Too many files are open.'));
      Exit;
    End;
    ClearPrograms;
  End;
  If Not TLLoad(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If NPrgLn + NTL > MaxPrgLines Then
  Begin
    If NFrames = 0 Then ClearPrograms;
    If NPrgLn + NTL > MaxPrgLines Then
    Begin
      TLClear;
      Fail(43, Tx('M'#130'moire insuffisante.', 'Insufficient memory.'));
      Exit;
    End;
  End;
  Inc(NPrg);
  P := NPrg;
  Prg[P].Name := N;
  Prg[P].First := NPrgLn;
  Prg[P].Count := NTL;
  Prg[P].Body := NPrgLn + NTL;
  For K := 0 To NTL - 1 Do
  Begin
    PrgLn[NPrgLn] := TL[K];
    TL[K] := Nil;
    FirstWord(PrgLn[NPrgLn]^, W, R);
    If KwIs(W, 'PROCEDURE') And (R <> '') Then
    Begin
      If Prg[P].Body = Prg[P].First + Prg[P].Count Then Prg[P].Body := NPrgLn;
      FirstWord(R, U, R);
      J := 0;
      { une procedure de meme nom est remplacee }
      While (J < NProc) And (ProcName[J] <> Copy(U, 1, 10)) Do Inc(J);
      If (J = NProc) And (NProc < 256) Then Inc(NProc);
      If J < 256 Then
      Begin
        ProcName[J] := Copy(U, 1, 10);
        ProcPrg[J] := P;
        ProcLine[J] := NPrgLn;
      End;
    End;
    Inc(NPrgLn);
  End;
  NTL := 0;
  LoadPrg := P;
End;

Function FindProc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindProc := -1;
  N := UpStr(Copy(N, 1, 10));
  For K := NProc - 1 DownTo 0 Do
    If ProcName[K] = N Then
    Begin
      FindProc := K;
      Exit;
    End;
End;

{ fin d'une procedure : la ligne PROCEDURE suivante ou la fin du fichier }
Function ProcEnd(P, L : LongInt) : LongInt;
Var K : LongInt; W, R : String;
Begin
  K := L + 1;
  While K < Prg[P].First + Prg[P].Count Do
  Begin
    FirstWord(PrgLn[K]^, W, R);
    If KwIs(W, 'PROCEDURE') And (R <> '') Then
    Begin
      ProcEnd := K;
      Exit;
    End;
    Inc(K);
  End;
  ProcEnd := Prg[P].First + Prg[P].Count;
End;

{ DO nom [WITH liste] : prepare un cadre ; Faux si introuvable }
Function CallProgram(N, WithL : String) : Boolean;
Var K, P, L, S, E : LongInt; F : String; V : TVal;
Begin
  CallProgram := False;
  N := Trim(N);
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  If NFrames >= MaxFrames Then
  Begin
    Fail(30, Tx('Trop d''appels imbriqu'#130's (DO).', 'Too many nested DO commands.'));
    Exit;
  End;
  { arguments : les variables sont passees par reference }
  NPend := 0;
  If Trim(WithL) <> '' Then
  Begin
    SplitList(WithL, ',');
    For K := 0 To MinI(NLst, 9) - 1 Do
    Begin
      Inc(NPend);
      F := UpStr(Trim(LstItem[K]));
      PendRef[NPend] := '';
      If ValidName(F) And (FindVar(F) >= 0) And (FindField(Cur, F) = 0) Then PendRef[NPend] := Copy(F, 1, 10);
      Eval(LstItem[K], V);
      If ErrNo <> 0 Then Exit;
      If V.T = 'M' Then V.T := 'C';
      PendV[NPend] := V;
    End;
  End;
  K := -1;
  If (Pos('.', N) = 0) And (Pos('\', N) = 0) And (Pos(':', N) = 0) Then K := FindProc(N);
  If K >= 0 Then
  Begin
    P := ProcPrg[K];
    S := ProcLine[K] + 1;
    E := ProcEnd(P, ProcLine[K]);
  End
  Else
  Begin
    F := FindPath(DefExt(N, '.PRG'));
    If Not FileExists(F) Then
    Begin
      Fail(1, Tx('Fichier inexistant : ', 'File does not exist: ') + ShowName(F));
      Exit;
    End;
    P := LoadPrg(F);
    If P = 0 Then Exit;
    S := Prg[P].First;
    E := Prg[P].Body;
  End;
  Inc(NFrames);
  Inc(Level);
  With Frames[NFrames] Do
  Begin
    Prg := P;
    PC := S;
    EndPC := E;
    StartPC := S;
    WBase := NW;
    Lvl := Level;
    NPar := 0;
  End;
  CallProgram := True;
End;

{ RETURN : fin du cadre du haut }
Procedure DoReturn;
Var K, J : LongInt; V : Array[1..9] Of TVal; Has : Array[1..9] Of Boolean;
Begin
  If NFrames = 0 Then Exit;
  With Frames[NFrames] Do
  Begin
    For K := 1 To NPar Do
    Begin
      Has[K] := False;
      If RefN[K] <> '' Then
      Begin
        J := FindVar(ParN[K]);
        If J >= 0 Then
        Begin
          V[K] := Vars[J].V;
          Has[K] := True;
        End;
      End;
    End;
    ReleaseLevel(Lvl);
    NW := WBase;
  End;
  Dec(Level);
  For K := 1 To Frames[NFrames].NPar Do
    If Has[K] Then
    Begin
      J := FindVar(Frames[NFrames].RefN[K]);
      If J >= 0 Then Vars[J].V := V[K];
    End;
  Dec(NFrames);
  NGets := 0;
End;

{ PARAMETERS liste }
Procedure ParametersCmd(Rest : String);
Var K, J : LongInt; N : String;
Begin
  If NFrames = 0 Then Exit;
  SplitList(Rest, ',');
  For K := 0 To MinI(NLst, 9) - 1 Do
  Begin
    N := UpStr(Trim(LstItem[K]));
    If Not ValidName(N) Then
    Begin
      ErrSyntax;
      Exit;
    End;
    J := NewVar(N);
    If J < 0 Then Exit;
    If K < NPend Then
    Begin
      Vars[J].V := PendV[K + 1];
      Frames[NFrames].RefN[K + 1] := PendRef[K + 1];
    End
    Else
    Begin
      ValL(Vars[J].V, False);
      Frames[NFrames].RefN[K + 1] := '';
    End;
    Frames[NFrames].ParN[K + 1] := Copy(N, 1, 10);
    Frames[NFrames].NPar := K + 1;
  End;
  NPend := 0;
End;

{ ligne suivante du programme en cours (avec les suites par ;) }
Function FetchLine(Var S : String) : Boolean;
Var T : String;
Begin
  FetchLine := False;
  With Frames[NFrames] Do
  Begin
    If PC >= EndPC Then Exit;
    StartPC := PC;
    S := PrgLn[PC]^;
    Inc(PC);
    S := StripComment(S);
    S := RTrim(S);
    While (S <> '') And (S[Length(S)] = ';') And (PC < EndPC) Do
    Begin
      T := StripComment(PrgLn[PC]^);
      S := Copy(Copy(S, 1, Length(S) - 1) + ' ' + Trim(T), 1, 255);
      S := RTrim(S);
      Inc(PC);
    End;
  End;
  FetchLine := True;
End;

{ mot clef de controle d'une ligne }
Function CtlKw(S : String) : String;
Var W, R, W2, R2 : String;
Begin
  CtlKw := '';
  S := Trim(S);
  If (S = '') Or (S[1] = '*') Then Exit;
  FirstWord(S, W, R);
  If W = 'IF' Then CtlKw := 'IF'
  Else If W = 'ELSE' Then CtlKw := 'ELSE'
  Else If KwIs(W, 'ENDIF') Then CtlKw := 'ENDIF'
  Else If W = 'DO' Then
  Begin
    FirstWord(R, W2, R2);
    If KwIs(W2, 'WHILE') Then CtlKw := 'DOWHILE'
    Else If W2 = 'CASE' Then CtlKw := 'DOCASE';
  End
  Else If KwIs(W, 'ENDDO') Then CtlKw := 'ENDDO'
  Else If W = 'CASE' Then CtlKw := 'CASE'
  Else If KwIs(W, 'OTHERWISE') Then CtlKw := 'OTHERWISE'
  Else If KwIs(W, 'ENDCASE') Then CtlKw := 'ENDCASE'
  Else If W = 'LOOP' Then CtlKw := 'LOOP'
  Else If W = 'EXIT' Then CtlKw := 'EXIT'
  Else If W = 'TEXT' Then CtlKw := 'TEXT'
  Else If KwIs(W, 'ENDTEXT') Then CtlKw := 'ENDTEXT'
  Else If KwIs(W, 'RETURN') Then CtlKw := 'RETURN'
  Else If KwIs(W, 'PROCEDURE') Then CtlKw := 'PROCEDURE'
  Else If KwIs(W, 'PARAMETERS') Then CtlKw := 'PARAMETERS';
End;

{ avance jusqu'a un des mots Targets au niveau 0 ; Line recoit la ligne }
Function ScanTo(Targets : String; Var Line : String) : String;
Var Depth : LongInt; K, S : String;
Begin
  ScanTo := '';
  Depth := 0;
  While FetchLine(S) Do
  Begin
    K := CtlKw(S);
    If K = '' Then Continue;
    If K = 'TEXT' Then
    Begin
      While FetchLine(S) Do If CtlKw(S) = 'ENDTEXT' Then Break;
      Continue;
    End;
    If (Depth = 0) And (Pos(' ' + K + ' ', ' ' + Targets + ' ') > 0) Then
    Begin
      ScanTo := K;
      Line := S;
      Exit;
    End;
    If (K = 'IF') Or (K = 'DOWHILE') Or (K = 'DOCASE') Then Inc(Depth)
    Else If (K = 'ENDIF') Or (K = 'ENDDO') Or (K = 'ENDCASE') Then Dec(Depth);
    If Depth < 0 Then Depth := 0;
  End;
End;

{ condition d'une ligne IF / DO WHILE / CASE }
Function CtlCond(S : String) : String;
Var W, R : String;
Begin
  FirstWord(S, W, R);
  If W = 'DO' Then FirstWord(R, W, R);
  CtlCond := R;
End;

{ ==================================================================== }
{ Partie 13 - Commandes                                                }
{ ==================================================================== }

Procedure UseCmd(Rest : String);
Var A, K : LongInt; N, T : String;
Begin
  A := Cur;
  SplitClauses(Rest, ' INDEX ALIAS EXCLUSIVE ');
  N := ClT[0];
  CloseArea(A);
  If N = '' Then Exit;
  If N = '?' Then
  Begin
    N := PickFile('*.DBF', Tx('Base', 'Database'), False);
    If N = '' Then Exit;
  End;
  N := FindPath(DefExt(N, '.DBF'));
  For K := 1 To MaxAreas Do
    If Area[K].Used And (UpStr(Area[K].FileName) = UpStr(N)) Then
    Begin
      Fail(3, Tx('Le fichier est d'#130'j'#133' ouvert.', 'File is already open.'));
      Exit;
    End;
  If Not FileExists(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  T := OpenDbf(A, N, False);
  If T <> '' Then
  Begin
    If Area[A].Used Then TalkLn(T) Else
    Begin
      Fail(15, T);
      Exit;
    End;
  End;
  If ClHas('ALIAS') Then
  Begin
    T := UpStr(ClGet('ALIAS'));
    If ValidName(T) Then Area[A].Alias := Copy(T, 1, 10);
  End;
  CatAdd(N, 'dbf');
  If ClHas('INDEX') Then SetIndexTo(ClGet('INDEX'))
  Else GoTopA(A);
End;

Procedure SelectCmd(Rest : String);
Var A : LongInt; V : TVal;
Begin
  A := AreaByName(Rest);
  If A = 0 Then
  Begin
    { expression numerique (SELECT M->zone) }
    Eval(Rest, V);
    ErrNo := 0;
    If V.T = 'N' Then A := Round(V.N)
    Else If V.T = 'C' Then A := AreaByName(V.S);
  End;
  If (A < 1) Or (A > MaxAreas) Then
  Begin
    Fail(17, Tx('Alias inexistant.', 'ALIAS not found.'));
    Exit;
  End;
  FlushRec(Cur);
  Cur := A;
End;

Procedure CloseCmd(Rest : String);
Var A : LongInt; W : String;
Begin
  W := UpStr(Trim(Rest));
  If KwIs(W, 'DATABASES') Or KwIs(W, 'ALL') Then
  Begin
    For A := 1 To MaxAreas Do CloseArea(A);
    Cur := 1;
    If KwIs(W, 'ALL') Then
    Begin
      SetProcFile := '';
      If AltOpen Then
      Begin
        Close(AltF);
        Dummy := IOResult;
        AltOpen := False;
      End;
      PrnClose;
    End;
  End
  Else If KwIs(W, 'INDEX') Then CloseIndexes(Cur)
  Else If KwIs(W, 'FORMAT') Then Area[Cur].FmtFile := ''
  Else If KwIs(W, 'PROCEDURE') Then SetProcFile := ''
  Else If KwIs(W, 'ALTERNATE') Then
  Begin
    If AltOpen Then
    Begin
      Close(AltF);
      Dummy := IOResult;
      AltOpen := False;
    End;
  End
  Else ErrSyntax;
End;

Procedure ClearScreenAll;
Begin
  FillR(0, 0, ScrW - 1, ConBot, ' ', AtNorm);
  ConX := 0;
  ConY := ConTop;
  ConLines := 0;
  SayRow := 0; SayCol := 0;
  NGets := 0;
  FreshLine := True;
End;

Procedure ClearCmd(Rest : String);
Var W : String; A : LongInt;
Begin
  W := UpStr(Trim(Rest));
  If W = '' Then ClearScreenAll
  Else If KwIs(W, 'GETS') Then NGets := 0
  Else If KwIs(W, 'MEMORY') Then
  Begin
    NVars := 0;
  End
  Else If W = 'ALL' Then
  Begin
    For A := 1 To MaxAreas Do CloseArea(A);
    Cur := 1;
    NVars := 0;
    SetProcFile := '';
  End
  Else If KwIs(W, 'TYPEAHEAD') Then QClear
  Else ErrSyntax;
End;

{ ---- ?, ??, STORE, = ---- }

Function ShowVal(Var V : TVal) : String;
Begin
  Case V.T Of
    'N' : ShowVal := NumText(V);
    'D' : ShowVal := DateText(Round(V.N));
  Else
    ShowVal := ValText(V);
  End;
End;

Procedure QCmd(Rest : String; NewLine : Boolean);
Var K : LongInt; V : TVal; S : String;
Begin
  If NewLine Then
  Begin
    If FreshLine Then FreshLine := False Else OutNL;
  End;
  If Trim(Rest) = '' Then Exit;
  SplitList(Rest, ',');
  S := '';
  For K := 0 To NLst - 1 Do
  Begin
    Eval(LstItem[K], V);
    If ErrNo <> 0 Then Exit;
    If K > 0 Then S := S + ' ';
    S := S + ShowVal(V);
  End;
  OutS(S);
  FreshLine := False;
End;

Procedure StoreCmd(Rest : String);
Var V : TVal; K : LongInt;
Begin
  SplitClauses(Rest, ' TO ');
  If Not ClHas('TO') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  Eval(ClT[0], V);
  If ErrNo <> 0 Then Exit;
  SplitList(ClGet('TO'), ',');
  For K := 0 To NLst - 1 Do
  Begin
    StoreVar(LstItem[K], V);
    If ErrNo <> 0 Then Exit;
  End;
End;

{ nom = expression ; Vrai si la ligne est une affectation }
Function TryAssign(S : String) : Boolean;
Var K : LongInt; N : String; V : TVal;
Begin
  TryAssign := False;
  S := Trim(S);
  K := 1;
  If (Length(S) > 3) And (UpStr(Copy(S, 1, 3)) = 'M->') Then K := 4;
  If (K > Length(S)) Or Not (IsLetter(S[K]) Or (S[K] = '_')) Then Exit;
  While (K <= Length(S)) And IsIdCh(S[K]) Do Inc(K);
  N := Copy(S, 1, K - 1);
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  If (K > Length(S)) Or (S[K] <> '=') Then Exit;
  If (K < Length(S)) And (S[K + 1] = '=') Then Exit;
  TryAssign := True;
  Eval(Copy(S, K + 1, 255), V);
  If ErrNo <> 0 Then Exit;
  StoreVar(N, V);
End;

{ ---- RELEASE, PUBLIC, PRIVATE ---- }

Procedure ReleaseCmd(Rest : String);
Var K : LongInt; W, Skel : String; Exc : Boolean;
Begin
  W := UpStr(Trim(Rest));
  If StartsWith(W, 'ALL') Then
  Begin
    SplitClauses(Rest, ' ALL LIKE EXCEPT ');
    Skel := '';
    Exc := False;
    If ClHas('LIKE') Then Skel := ClGet('LIKE');
    If ClHas('EXCEPT') Then
    Begin
      Skel := ClGet('EXCEPT');
      Exc := True;
    End;
    K := NVars - 1;
    While K >= 0 Do
    Begin
      If (Vars[K].Level >= Level) And ((Level = 0) Or Not Vars[K].Pub) Then
        If (Skel = '') Or (LikeMatch(Skel, Vars[K].Name) <> Exc) Then DelVar(K);
      Dec(K);
    End;
    Exit;
  End;
  SplitList(Rest, ',');
  For K := 0 To NLst - 1 Do DelVar(FindVar(LstItem[K]));
End;

Procedure PublicCmd(Rest : String);
Var K, J : LongInt; N : String;
Begin
  SplitList(Rest, ',');
  For K := 0 To NLst - 1 Do
  Begin
    N := UpStr(Trim(LstItem[K]));
    If Not ValidName(N) Then
    Begin
      ErrSyntax;
      Exit;
    End;
    J := FindVar(N);
    If (J >= 0) And Vars[J].Pub Then Continue;
    J := NewVar(N);
    If J < 0 Then Exit;
    Vars[J].Pub := True;
    Vars[J].Level := 0;
    ValL(Vars[J].V, False);
  End;
End;

Procedure PrivateCmd(Rest : String);
Var K, J : LongInt; N : String;
Begin
  If StartsWith(UpStr(Trim(Rest)), 'ALL') Then Exit;   { les nouvelles variables sont deja privees }
  SplitList(Rest, ',');
  For K := 0 To NLst - 1 Do
  Begin
    N := UpStr(Trim(LstItem[K]));
    If Not ValidName(N) Then
    Begin
      ErrSyntax;
      Exit;
    End;
    J := FindVar(N);
    If (J >= 0) And (Vars[J].Level = Level) And Not Vars[J].Pub Then Continue;
    J := NewVar(N);
    If J < 0 Then Exit;
    ValL(Vars[J].V, False);
  End;
End;

{ ---- ACCEPT, INPUT, WAIT ---- }

{ lit une ligne au point de la console }
Function ConReadLine(Var S : String; MaxLen : LongInt) : Boolean;
Var K : LongInt;
Begin
  If LineMode Then
  Begin
    If Eof(Input) Then
    Begin
      S := '';
      Quit := True;
      ConReadLine := False;
      Exit;
    End;
    ReadLn(S);
    ConReadLine := True;
    Exit;
  End;
  If TestMode And QEmpty Then
  Begin
    S := '';
    ConReadLine := True;
    Exit;
  End;
  S := '';
  If ConX >= ScrW - 2 Then ConNL;
  K := LineEdit(ConX, ConY, ScrW - ConX - 1, S, MaxLen, AtEnh);
  PutS(ConX, ConY, S, AtNorm);
  ConX := ConX + Length(S);
  If ConX > ScrW - 1 Then ConX := ScrW - 1;
  ConReadLine := K <> kEsc;
  If K = kEsc Then Interrupted := True;
End;

Procedure AcceptCmd(Rest : String; IsInput : Boolean);
Var P, N, S : String; V : TVal;
Begin
  SplitClauses(Rest, ' TO ');
  N := ClGet('TO');
  If N = '' Then
  Begin
    ErrSyntax;
    Exit;
  End;
  P := '';
  If ClT[0] <> '' Then
  Begin
    P := EvalStr(ClT[0]);
    If ErrNo <> 0 Then Exit;
  End;
  If FreshLine Then FreshLine := False Else OutNL;
  OutS(P);
  If Not ConReadLine(S, 254) Then
  Begin
    If SetEscape And Not LineMode Then
    Begin
      Fail(0, '');
      Interrupted := True;
    End;
  End;
  If IsInput Then
  Begin
    Repeat
      If Trim(S) = '' Then
      Begin
        If TestMode Or LineMode Then Break;
        OutNL;
        OutS(P);
        If Not ConReadLine(S, 254) Then Break;
        Continue;
      End;
      Eval(S, V);
      If ErrNo = 0 Then Break;
      ErrNo := 0;
      OutNL;
      OutS(P);
      If Not ConReadLine(S, 254) Then Break;
    Until Quit;
    If Trim(S) = '' Then ValN(V, 0, 10, 0);
  End
  Else ValC(V, S);
  StoreVar(N, V);
End;

Procedure WaitCmd(Rest : String);
Var P, N : String; K : LongInt; V : TVal;
Begin
  SplitClauses(Rest, ' TO ');
  N := ClGet('TO');
  If ClT[0] <> '' Then P := EvalStr(ClT[0])
  Else P := Tx('Appuyez sur une touche pour continuer...', 'Press any key to continue...');
  If ErrNo <> 0 Then Exit;
  If FreshLine Then FreshLine := False Else OutNL;
  OutS(P);
  If LineMode Then
  Begin
    If Not Eof(Input) Then ReadLn(P) Else P := '';
    K := 13;
    If P <> '' Then K := Ord(P[1]);
  End
  Else K := GetKey;
  If (K = kEsc) And SetEscape And (N = '') Then Interrupted := True;
  If N <> '' Then
  Begin
    If (K >= 32) And (K < 256) Then ValC(V, Chr(K)) Else ValC(V, '');
    StoreVar(N, V);
    If (K >= 32) And (K < 256) Then OutS(Chr(K));
  End;
End;

{ ---- GO, SKIP, LOCATE, CONTINUE, SEEK, FIND ---- }

Procedure GotoCmd(Rest : String);
Var W : String; D : Double;
Begin
  If Not NeedDb Then Exit;
  W := UpStr(Trim(Rest));
  If StartsWith(W, 'RECORD') Then
  Begin
    Delete(W, 1, 6);
    Rest := Trim(W);
  End;
  W := Trim(W);
  If KwIs(W, 'TOP') Then GoTopA(Cur)
  Else If KwIs(W, 'BOTTOM') Then GoBottomA(Cur)
  Else
  Begin
    If Not EvalNum(Rest, D) Then Exit;
    If (Round(D) < 1) Or (Round(D) > Area[Cur].RecCount) Then
    Begin
      Fail(5, Tx('Enregistrement hors de port'#130'e.', 'Record is out of range.'));
      Exit;
    End;
    FlushRec(Cur);
    GoRecord(Cur, Round(D));
    UpdateRelations(Cur);
  End;
End;

Procedure SkipCmd(Rest : String);
Var D : Double;
Begin
  If Not NeedDb Then Exit;
  D := 1;
  If Trim(Rest) <> '' Then
    If Not EvalNum(Rest, D) Then Exit;
  If (D > 0) And Area[Cur].EofF Then
  Begin
    Fail(4, Tx('Fin de fichier rencontr'#130'e.', 'End of file encountered.'));
    Exit;
  End;
  If (D < 0) And Area[Cur].BofF Then
  Begin
    Fail(38, Tx('D'#130'but de fichier rencontr'#130'.', 'Beginning of file encountered.'));
    Exit;
  End;
  SkipA(Cur, Round(D));
  If SetTalk And Not InAssist And (NFrames = 0) Then
    If Area[Cur].EofF Then TalkLn(Tx('Enreg. = ', 'Record No. ') + IStr(Area[Cur].RecCount + 1))
    Else TalkLn(Tx('Enreg. = ', 'Record No. ') + PadL(IStr(Area[Cur].RecNo), 6));
End;

{ cherche depuis l'enregistrement en cours (compris si First) }
Procedure LocateRun(First : Boolean);
Var Sc : TScope; Ok : Boolean;
Begin
  With Area[Cur] Do
  Begin
    Sc.Kind := LocScope; Sc.N := LocLeft;
    Sc.ForE := LocFor; Sc.WhileE := LocWhile;
  End;
  Ok := False;
  If First Then
  Begin
    ScopeStart(Sc, True);
    If (Sc.Kind = 2) Then Sc.N := Area[Cur].LocLeft;
  End
  Else
  Begin
    Sc.Count := 0; Sc.First := False; Sc.Done := False;
    If Sc.Kind = 2 Then
    Begin
      Sc.N := Area[Cur].LocLeft;
    End;
  End;
  Ok := ScopeNext(Sc);
  If Sc.Kind = 2 Then Area[Cur].LocLeft := Sc.N - Sc.Count;
  Area[Cur].Found := Ok;
  If Ok Then
  Begin
    UpdateRelations(Cur);
    If SetTalk And (NFrames = 0) Then TalkLn(Tx('Enreg. = ', 'Record = ') + PadL(IStr(Area[Cur].RecNo), 6));
  End
  Else
  Begin
    If Not Area[Cur].EofF And (Sc.Kind <> 1) And (Sc.Kind <> 4) And (Sc.Kind <> 0) Then
    Else SetEof(Cur);
    Area[Cur].LocActive := Sc.Kind = 2;
    If SetTalk And (NFrames = 0) Then TalkLn(Tx('Fin de la port'#130'e de la recherche', 'End of LOCATE scope'));
  End;
End;

Procedure LocateCmd(Rest : String);
Var Sc : TScope;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD ');
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  If Sc.Kind = 0 Then Sc.Kind := 1;
  If (Sc.Kind = 1) And (Sc.WhileE <> '') Then Sc.Kind := 4;
  With Area[Cur] Do
  Begin
    LocFor := Sc.ForE;
    LocWhile := Sc.WhileE;
    LocScope := Sc.Kind;
    LocLeft := Sc.N;
    LocActive := True;
  End;
  If Sc.Kind = 3 Then GoRecord(Cur, Sc.N);
  If Sc.Kind = 1 Then GoTopA(Cur);
  LocateRun(True);
End;

Procedure ContinueCmd;
Begin
  If Not NeedDb Then Exit;
  If Not Area[Cur].LocActive Then
  Begin
    Fail(42, Tx('CONTINUE sans LOCATE.', 'CONTINUE without LOCATE.'));
    Exit;
  End;
  If Area[Cur].LocScope = 1 Then Area[Cur].LocScope := 4;
  LocateRun(False);
End;

Procedure SeekCmd(Rest : String; IsFind : Boolean);
Var V : TVal; S : String;
Begin
  If Not NeedDb Then Exit;
  If IsFind Then
  Begin
    S := Trim(Rest);
    If (S <> '') And (S[1] In ['"', '''']) Then Eval(S, V)
    Else If MasterIdx(Cur) > 0 Then
    Begin
      If Ix[MasterIdx(Cur)].KeyType = 1 Then Eval(S, V) Else ValC(V, S);
    End
    Else ValC(V, S);
  End
  Else Eval(Rest, V);
  If ErrNo <> 0 Then Exit;
  If Not SeekA(Cur, V) Then
    If (ErrNo = 0) And SetTalk And (NFrames = 0) And Not InAssist Then TalkLn(Tx('Aucune correspondance.', 'No find.'));
End;

{ ---- APPEND, INSERT, REPLACE, DELETE, RECALL ---- }

Function DefFields : String;
Begin
  If FieldsOn Then DefFields := FieldsList Else DefFields := '';
End;

Procedure AppendCmd(Rest : String);
Var W : String;
Begin
  If Not NeedDb Then Exit;
  W := UpStr(Trim(Rest));
  If KwIs(W, 'BLANK') Then
  Begin
    AppendBlankRec(Cur);
    FlushRec(Cur);
    Exit;
  End;
  If StartsWith(W, 'FROM') Then
  Begin
    AppendFrom(Rest);
    Exit;
  End;
  If TestMode Or LineMode Then
  Begin
    AppendBlankRec(Cur);
    FlushRec(Cur);
    Exit;
  End;
  EditScreen(True, DefFields, 0);
End;

{ INSERT [BLANK] [BEFORE] : un enregistrement apres (ou avant) celui en cours }
Procedure InsertCmd(Rest : String);
Var A, R, K, N, Got, W : LongInt; Before, Blank : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  Before := Pos('BEFO', UpStr(Rest)) > 0;
  Blank := Pos('BLAN', UpStr(Rest)) > 0;
  FlushRec(A);
  R := Area[A].RecNo;
  If R > Area[A].RecCount Then R := Area[A].RecCount;
  If Not Before Then Inc(R);
  If R < 1 Then R := 1;
  { les index ouverts seront reconstruits }
  AppendBlankRec(A);
  FlushRec(A);
  N := Area[A].RecCount;
  With Area[A] Do
    For K := N - 1 DownTo R Do
    Begin
      Seek(AF[A], HdrLen + (K - 1) * RecLen);
      BlockRead(AF[A], Buf^, RecLen, Got);
      Seek(AF[A], HdrLen + K * RecLen);
      BlockWrite(AF[A], Buf^, RecLen, W);
    End;
  If R < N Then
  Begin
    BlankBuf(A);
    Area[A].RecNo := R;
    WriteRecRaw(A);
    ReindexArea(A);
  End;
  GoRecord(A, R);
  If Not Blank And Not TestMode And Not LineMode Then EditScreen(False, DefFields, R);
End;

{ decoupe "champ WITH expr" }
Function SplitWith(S : String; Var F, E : String) : Boolean;
Var K, Depth : LongInt; Q : Char; U : String;
Begin
  SplitWith := False;
  U := UpStr(S);
  Q := #0;
  Depth := 0;
  For K := 1 To Length(S) - 5 Do
  Begin
    If Q <> #0 Then
    Begin
      If S[K] = Q Then Q := #0;
      Continue;
    End;
    If (S[K] = '"') Or (S[K] = '''') Then Q := S[K]
    Else If S[K] = '(' Then Inc(Depth)
    Else If S[K] = ')' Then Dec(Depth)
    Else If (Depth = 0) And (Copy(U, K, 6) = ' WITH ') Then
    Begin
      F := Trim(Copy(S, 1, K - 1));
      E := Trim(Copy(S, K + 6, 255));
      SplitWith := True;
      Exit;
    End;
  End;
End;

Procedure ReplaceCmd(Rest : String);
Var Sc : TScope; K, N, A : LongInt; Fl, Ex : Array[0..31] Of String; FA, FF : Array[0..31] Of LongInt;
  V : TVal; F, E : String; P : LongInt;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD ');
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  SplitList(ClT[0], ',');
  N := 0;
  For K := 0 To NLst - 1 Do
  Begin
    If Not SplitWith(' ' + LstItem[K], F, E) Then
    Begin
      ErrSyntax;
      Exit;
    End;
    If N > 31 Then Break;
    Fl[N] := F; Ex[N] := E;
    A := Cur;
    P := Pos('->', F);
    If P > 0 Then
    Begin
      A := AreaByName(Copy(F, 1, P - 1));
      F := Copy(F, P + 2, 255);
    End;
    FA[N] := A;
    FF[N] := 0;
    If (A > 0) And Area[A].Used Then FF[N] := FindField(A, F);
    If FF[N] = 0 Then
    Begin
      Fail(48, Tx('Champ inexistant : ', 'Field not found: ') + Fl[N]);
      Exit;
    End;
    Inc(N);
  End;
  ScopeStart(Sc, False);
  K := 0;
  While ScopeNext(Sc) Do
  Begin
    For P := 0 To N - 1 Do
    Begin
      Eval(Ex[P], V);
      If ErrNo <> 0 Then Break;
      SetFieldVal(FA[P], FF[P], V);
      If ErrNo <> 0 Then Break;
    End;
    If ErrNo <> 0 Then Break;
    Inc(K);
    { avec un index, l'enregistrement change de place : on l'ecrit tout de
      suite pour que SKIP suive le nouvel ordre comme dBASE }
    FlushRec(Cur);
  End;
  FlushRec(Cur);
  If ErrNo = 0 Then Talk(PadL(IStr(K), 6) + RecMsg(K, ' remplac'#130'', 'record| replaced'));
End;

Procedure DeleteCmd(Rest : String; Del : Boolean);
Var Sc : TScope; K : LongInt;
Begin
  If Not NeedDb Then Exit;
  SplitClauses(Rest, ' FOR WHILE NEXT ALL REST RECORD ');
  ScopeFromClauses(Sc);
  If ErrNo <> 0 Then Exit;
  { DELETE agit sur les enregistrements visibles ; RECALL doit voir les
    enregistrements effaces meme avec SET DELETED ON }
  ScopeStart(Sc, False);
  K := 0;
  While ScopeNext(Sc) Do
  Begin
    SetDeletedMark(Cur, Del);
    FlushRec(Cur);
    Inc(K);
  End;
  If Del Then Talk(PadL(IStr(K), 6) + RecMsg(K, ' effac'#130'', 'record| deleted'))
  Else Talk(PadL(IStr(K), 6) + RecMsg(K, ' rappel'#130'', 'record| recalled'));
End;

{ ---- CREATE, MODIFY STRUCTURE ---- }

Procedure CreateCmd(Rest : String);
Var N, T, Fm : String; K : LongInt;
Begin
  SplitClauses(Rest, ' FROM ');
  N := ClT[0];
  If N = '' Then
  Begin
    If TestMode Or LineMode Then
    Begin
      ErrSyntax;
      Exit;
    End;
    If Not AskLine(Tx('Nom du nouveau fichier : ', 'Enter the name of the new file: '), N, 64) Then Exit;
    N := Trim(N);
    If N = '' Then Exit;
  End;
  N := DefPath(DefExt(N, '.DBF'));
  If ClHas('FROM') Then
  Begin
    { structure etendue : FIELD_NAME, FIELD_TYPE, FIELD_LEN, FIELD_DEC }
    Fm := FindPath(DefExt(ClGet('FROM'), '.DBF'));
    T := OpenDbf(TmpA, Fm, True);
    If T <> '' Then
    Begin
      Fail(1, T);
      Exit;
    End;
    NewNF := 0;
    For K := 1 To Area[TmpA].RecCount Do
    Begin
      ReadRec(TmpA, K);
      If NewNF >= MaxFlds Then Break;
      Inc(NewNF);
      NewF[NewNF].Name := UpStr(Trim(FieldRaw(TmpA, 1)));
      T := Trim(FieldRaw(TmpA, 2)) + 'C';
      NewF[NewNF].T := UpA(T[1]);
      Val(Trim(FieldRaw(TmpA, 3)), NewF[NewNF].Len, Dummy);
      Val(Trim(FieldRaw(TmpA, 4)), NewF[NewNF].Dec, Dummy);
    End;
    CloseArea(TmpA);
  End
  Else
  Begin
    If TestMode Or LineMode Then
    Begin
      ErrSyntax;
      Exit;
    End;
    If Not OkOverwrite(N) Then Exit;
    NewNF := 0;
    If Not StructEditor('CREATE', N) Then Exit;
  End;
  If NewNF = 0 Then Exit;
  CloseArea(Cur);
  If Not CreateDbfFile(N) Then
  Begin
    Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  UseCmd(N);
  If (ErrNo = 0) And Not ClHas('FROM') And Not TestMode And Not LineMode Then
    If AskYN(MsgRow, Tx('Entrer des donn'#130'es maintenant ? (O/N) ', 'Input data records now? (Y/N) '), True) Then
      EditScreen(True, '', 0);
End;

Procedure ModifyStructure;
Var A, K, R, F, G : LongInt; N, Tmp, Bak, T : String; V : TVal; D : Double;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  If Area[A].ReadOnly Then
  Begin
    Fail(111, Tx('Ecriture impossible dans un fichier en lecture seule.', 'Cannot write to a read-only file.'));
    Exit;
  End;
  FlushRec(A);
  StructOf(A);
  For K := 1 To NewNF Do StOrig[K] := K;
  If Not StructEditor('MODIFY STRUCTURE', Area[A].FileName) Then Exit;
  N := Area[A].FileName;
  Tmp := ChangeExt(N, '.$$$');
  Bak := ChangeExt(N, '.BAK');
  If Not CreateDbfFile(Tmp) Then
  Begin
    Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  T := OpenDbf(TmpA, Tmp, False);
  If T <> '' Then
  Begin
    Fail(29, T);
    Exit;
  End;
  For R := 1 To Area[A].RecCount Do
  Begin
    ReadRec(A, R);
    AppendBlankRec(TmpA);
    For F := 1 To Area[TmpA].NF Do
    Begin
      G := StOrig[F];
      If (G < 1) Or (G > Area[A].NF) Then Continue;
      If Area[A].Fld[G].T = 'M' Then
      Begin
        If Area[TmpA].Fld[F].T = 'M' Then
        Begin
          MemoLoad(A, G);
          If MemoLen > 0 Then MemoStore(TmpA, F);
        End;
        Continue;
      End;
      GetFieldVal(A, G, V);
      If Area[TmpA].Fld[F].T <> V.T Then
      Begin
        { conversion par le texte }
        T := Trim(FieldRaw(A, G));
        Case Area[TmpA].Fld[F].T Of
          'C' : If V.T = 'D' Then ValC(V, DateText(Round(V.N))) Else ValC(V, Trim(ValText(V)));
          'N' : Begin If Not ParseNum(T, D) Then D := 0; ValN(V, D, 0, 0); End;
          'D' : If Length(T) = 8 Then ValD(V, StoD(T)) Else ValD(V, MaxI(0, ParseDate(T)));
          'L' : ValL(V, (T <> '') And (UpA(T[1]) In ['T', 'Y', 'O']));
        Else
          Continue;
        End;
      End;
      SetFieldVal(TmpA, F, V);
      ErrNo := 0;
    End;
    If RecDeleted(A) Then SetDeletedMark(TmpA, True);
    FlushRec(TmpA);
  End;
  CloseArea(TmpA);
  CloseArea(A);
  Dummy := Ord(EraseFile(Bak));
  Dummy := Ord(RenameFile(N, Bak));
  If FileExists(ChangeExt(N, '.DBT')) Then
  Begin
    Dummy := Ord(EraseFile(ChangeExt(N, '.TBK')));
    Dummy := Ord(RenameFile(ChangeExt(N, '.DBT'), ChangeExt(N, '.TBK')));
  End;
  Dummy := Ord(RenameFile(Tmp, N));
  If FileExists(ChangeExt(Tmp, '.DBT')) Then Dummy := Ord(RenameFile(ChangeExt(Tmp, '.DBT'), ChangeExt(N, '.DBT')));
  UseCmd(N);
End;

{ ---- SET ---- }

Function OnOffArg(S : String; Var B : Boolean) : Boolean;
Var W : String;
Begin
  W := UpStr(Trim(S));
  OnOffArg := True;
  If W = 'ON' Then B := True
  Else If W = 'OFF' Then B := False
  Else OnOffArg := False;
End;

Procedure SetCmd(Rest : String);
Var W, R, T, U : String; B : Boolean; D : Double; K, A : LongInt;
Begin
  FirstWord(Rest, W, R);
  If W = '' Then
  Begin
    DisplayStatus;
    Exit;
  End;
  { SET x TO ... }
  T := '';
  U := UpStr(R);
  If StartsWith(U, 'TO ') Or (U = 'TO') Then T := Trim(Copy(R, 3, 255));
  If KwIs(W, 'TALK') Then B := SetTalk;
  If OnOffArg(R, B) Then
  Begin
    If KwIs(W, 'TALK') Then SetTalk := B
    Else If KwIs(W, 'ECHO') Then SetEcho := B
    Else If KwIs(W, 'DELETED') Then SetDeleted := B
    Else If KwIs(W, 'EXACT') Then SetExact := B
    Else If KwIs(W, 'CONFIRM') Then SetConfirm := B
    Else If W = 'BELL' Then SetBell := B
    Else If KwIs(W, 'CENTURY') Then SetCentury := B
    Else If KwIs(W, 'PRINT') Then
    Begin
      SetPrint := B;
      If Not B Then PrnFlush;
    End
    Else If KwIs(W, 'ALTERNATE') Then SetAlternate := B
    Else If KwIs(W, 'CONSOLE') Then SetConsole := B
    Else If KwIs(W, 'ESCAPE') Then SetEscape := B
    Else If KwIs(W, 'HEADING') Then SetHeading := B
    Else If W = 'MENU' Then SetMenu := B
    Else If KwIs(W, 'MENUS') Then SetMenu := B
    Else If KwIs(W, 'SAFETY') Then SetSafety := B
    Else If KwIs(W, 'STATUS') Then
    Begin
      SetStatus := B;
      If Not B Then FillR(0, StatRow, ScrW - 1, ScrH - 1, ' ', AtNorm);
    End
    Else If KwIs(W, 'UNIQUE') Then SetUnique := B
    Else If KwIs(W, 'INTENSITY') Then SetIntensity := B
    Else If KwIs(W, 'CARRY') Then SetCarry := B
    Else If KwIs(W, 'FIXED') Then SetFixed := B
    Else If KwIs(W, 'SCOREBOARD') Then SetScoreboard := B
    Else If KwIs(W, 'DELIMITERS') Then SetDelimiters := B
    Else If W = 'STEP' Then SetStep := B
    Else If KwIs(W, 'DEBUG') Then SetDebug := B
    Else If W = 'HELP' Then SetHelp := B
    Else If KwIs(W, 'HISTORY') Then SetDoHistory := B
    Else If KwIs(W, 'FIELDS') Then FieldsOn := B
    Else If KwIs(W, 'DOHISTORY') Then SetDoHistory := B
    Else ErrSyntax;
    Exit;
  End;
  If KwIs(W, 'DATE') Then
  Begin
    U := UpStr(Trim(R));
    If StartsWith(U, 'TO ') Then U := Trim(Copy(U, 4, 255));
    If KwIs(U, 'AMERICAN') Then SetDate := 0
    Else If U = 'ANSI' Then SetDate := 1
    Else If KwIs(U, 'BRITISH') Then SetDate := 2
    Else If KwIs(U, 'FRENCH') Then SetDate := 3
    Else If KwIs(U, 'GERMAN') Then SetDate := 4
    Else If KwIs(U, 'ITALIAN') Then SetDate := 5
    Else ErrSyntax;
  End
  Else If KwIs(W, 'DECIMALS') Then
  Begin
    If EvalNum(T, D) Then SetDecimals := MaxI(0, MinI(15, Round(D)));
  End
  Else If KwIs(W, 'MARGIN') Then
  Begin
    If EvalNum(T, D) Then SetMargin := MaxI(0, MinI(254, Round(D)));
  End
  Else If KwIs(W, 'MEMOWIDTH') Then
  Begin
    If EvalNum(T, D) Then SetMemoWidth := MaxI(8, MinI(250, Round(D)));
  End
  Else If KwIs(W, 'HISTORY') Then
  Begin
    If EvalNum(T, D) Then SetHistory := MaxI(0, MinI(MaxHist, Round(D)));
  End
  Else If KwIs(W, 'TYPEAHEAD') Then
  Begin
    If EvalNum(T, D) Then SetTypeahead := MaxI(0, MinI(32000, Round(D)));
  End
  Else If KwIs(W, 'DEFAULT') Then
  Begin
    T := UpStr(Trim(T));
    If (Length(T) = 1) And IsLetter(T[1]) Then T := T + ':';
    SetDefault := T;
  End
  Else If W = 'PATH' Then SetPath := UpStr(Trim(T))
  Else If KwIs(W, 'PRINTER') Then
  Begin
    PrnClose;
    T := Trim(T);
    If T = '' Then SetPrinter := 'PRN' Else SetPrinter := UpStr(T);
  End
  Else If KwIs(W, 'ALTERNATE') Then
  Begin
    If AltOpen Then
    Begin
      Close(AltF);
      Dummy := IOResult;
      AltOpen := False;
    End;
    SetAltFile := '';
    U := UpStr(Trim(T));
    If T <> '' Then
    Begin
      If StartsWith(U, 'ADDI') Then ;
      T := DefPath(DefExt(Trim(T), '.TXT'));
      Assign(AltF, T);
      Rewrite(AltF, 1);
      If IOResult <> 0 Then
      Begin
        Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
        Exit;
      End;
      AltOpen := True;
      SetAltFile := T;
    End;
  End
  Else If KwIs(W, 'PROCEDURE') Then
  Begin
    T := Trim(T);
    If T = '' Then
    Begin
      SetProcFile := '';
      Exit;
    End;
    T := FindPath(DefExt(T, '.PRG'));
    If LoadPrg(T) > 0 Then SetProcFile := T;
  End
  Else If KwIs(W, 'INDEX') Then SetIndexTo(T)
  Else If KwIs(W, 'ORDER') Then
  Begin
    If Not NeedDb Then Exit;
    If Trim(T) = '' Then K := 0 Else If Not EvalNum(T, D) Then Exit Else K := Round(D);
    If (K < 0) Or (K > Area[Cur].NIdx) Then
    Begin
      Fail(5, Tx('Index hors de port'#130'e.', 'Index out of range.'));
      Exit;
    End;
    FlushRec(Cur);
    Area[Cur].Order := K;
    Area[Cur].IPos := -1;
    If SetTalk And (K > 0) Then TalkLn(Tx('Index ma'#140'tre : ', 'Master index: ') + ShowName(Ix[Area[Cur].Idx[K]].FileName));
  End
  Else If KwIs(W, 'FILTER') Then
  Begin
    If Not NeedDb Then Exit;
    U := UpStr(Trim(T));
    If StartsWith(U, 'FILE ') Then T := QueryCond(Trim(Copy(T, 6, 255)));
    If ErrNo <> 0 Then Exit;
    If (Trim(T) <> '') And (TypeOf(T) <> 'L') Then
    Begin
      If ErrNo = 0 Then Fail(37, Tx('Une expression logique est attendue.', 'Not a Logical expression.'));
      Exit;
    End;
    Area[Cur].Filter := Trim(T);
  End
  Else If KwIs(W, 'RELATION') Then
  Begin
    If Not NeedDb Then Exit;
    If Trim(T) = '' Then
    Begin
      Area[Cur].RelExpr := '';
      Area[Cur].RelInto := 0;
      Exit;
    End;
    SplitClauses(T, ' INTO ');
    A := AreaByName(ClGet('INTO'));
    If (A = 0) Or (A = Cur) Or Not Area[A].Used Then
    Begin
      Fail(17, Tx('Alias inexistant.', 'ALIAS not found.'));
      Exit;
    End;
    Area[Cur].RelExpr := ClT[0];
    Area[Cur].RelInto := A;
    UpdateRelations(Cur);
  End
  Else If KwIs(W, 'FORMAT') Then
  Begin
    If Not NeedDb Then Exit;
    T := Trim(T);
    If T = '' Then Area[Cur].FmtFile := ''
    Else
    Begin
      T := FindPath(DefExt(T, '.FMT'));
      If Not FileExists(T) Then
      Begin
        Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
        Exit;
      End;
      Area[Cur].FmtFile := T;
      FmtName := '';
    End;
  End
  Else If KwIs(W, 'FIELDS') Then
  Begin
    T := Trim(T);
    If UpStr(T) = 'ALL' Then FieldsList := ''
    Else If FieldsList = '' Then FieldsList := T
    Else If T <> '' Then FieldsList := FieldsList + ', ' + T;
    If T = '' Then FieldsList := '';
    FieldsOn := FieldsList <> '';
  End
  Else If KwIs(W, 'VIEW') Then SetViewTo(T)
  Else If KwIs(W, 'CATALOG') Then SetCatalogTo(T)
  Else If KwIs(W, 'COLOR') Or KwIs(W, 'COLOUR') Then
  Begin
    U := UpStr(Trim(R));
    If (U = 'ON') Or (U = 'OFF') Then Exit;
    SplitList(T, ',');
    If NLst >= 1 Then If ColorCode(LstItem[0], K) Then AtNorm := K;
    If NLst >= 2 Then If ColorCode(LstItem[1], K) Then AtEnh := K;
    If NLst >= 3 Then If ColorCode(LstItem[2], K) Then AtBorder := K;
  End
  Else If KwIs(W, 'DEVICE') Then
  Begin
    U := UpStr(Trim(T));
    SetDevPrint := KwIs(U, 'PRINT') Or KwIs(U, 'PRINTER');
    If Not SetDevPrint Then PrnFlush;
  End
  Else If KwIs(W, 'FUNCTION') Then
  Begin
    SplitClauses(R, ' TO ');
    If Not EvalNum(ClT[0], D) Then Exit;
    K := Round(D);
    If (K < 2) Or (K > 10) Then
    Begin
      Fail(5, Tx('Touche hors de port'#130'e.', 'Function key out of range.'));
      Exit;
    End;
    FKey[K - 1] := Copy(EvalStr(ClGet('TO')), 1, 30);
  End
  Else If KwIs(W, 'LANGUAGE') Then
  Begin
    U := UpStr(Trim(T));
    If StartsWith(U, 'FR') Then Fr := True
    Else If StartsWith(U, 'EN') Then Fr := False;
  End
  Else If KwIs(W, 'DELIMITERS') Then
  Begin
    T := EvalStr(T);
    If Length(T) = 1 Then T := T + T;
    If T = '' Then T := '::';
    SetDelimChars := Copy(T, 1, 2);
  End
  Else If KwIs(W, 'HELP') Or KwIs(W, 'MESSAGE') Then
  Begin
    MessageText := EvalStr(T);
  End
  Else If KwIs(W, 'ECHO') Or KwIs(W, 'TALK') Then ErrSyntax
  Else If KwIs(W, 'DEBUG') Or KwIs(W, 'STEP') Or KwIs(W, 'DOHISTORY') Then ErrSyntax
  Else Fail(31, Tx('Commande SET invalide.', 'Invalid SET command.'));
End;

{ ---- fichiers : COPY FILE, ERASE, RENAME ---- }

Procedure CopyFileCmd(Rest : String);
Var A, B : String;
Begin
  SplitClauses(Rest, ' TO ');
  A := FindPath(ClT[0]);
  B := DefPath(ClGet('TO'));
  If (Trim(ClT[0]) = '') Or (Trim(ClGet('TO')) = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  If Not FileExists(A) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If Not OkOverwrite(B) Then Exit;
  If Not CopyFileTo(A, B) Then Fail(29, Tx('Copie impossible.', 'File is not accessible.'))
  Else Talk(PadL(IStr(FileLen(B)), 8) + Tx(' octets copi'#130's', ' bytes copied'));
End;

Function FileInUse(N : String) : Boolean;
Var A : LongInt;
Begin
  FileInUse := False;
  For A := 1 To MaxAreas Do
    If Area[A].Used And (UpStr(Area[A].FileName) = UpStr(N)) Then FileInUse := True;
End;

Procedure EraseCmd(Rest : String);
Var N : String;
Begin
  N := Trim(Rest);
  If N = '?' Then N := PickFile('*.*', Tx('Effacer', 'Erase'), False);
  If N = '' Then Exit;
  N := FindPath(N);
  If Not FileExists(N) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If FileInUse(N) Then
  Begin
    Fail(3, Tx('Le fichier est ouvert.', 'File is already open.'));
    Exit;
  End;
  If Not EraseFile(N) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'))
  Else Talk(Tx('Le fichier a '#130't'#130' effac'#130'.', 'File has been deleted.'));
End;

Procedure RenameCmd(Rest : String);
Var A, B : String;
Begin
  SplitClauses(Rest, ' TO ');
  A := FindPath(ClT[0]);
  B := DefPath(ClGet('TO'));
  If Not FileExists(A) Then
  Begin
    Fail(1, Tx('Fichier inexistant.', 'File does not exist.'));
    Exit;
  End;
  If FileExists(B) Then
  Begin
    Fail(7, Tx('Le fichier existe d'#130'j'#133'.', 'File already exists.'));
    Exit;
  End;
  If FileInUse(A) Then
  Begin
    Fail(3, Tx('Le fichier est ouvert.', 'File is already open.'));
    Exit;
  End;
  If Not RenameFile(A, B) Then Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
End;

{ RUN / ! : commande du systeme }
Procedure RunCmd(Rest : String);
{$IFDEF OS2PC}
Var Prog, Arg : String; P, K : LongInt; Res : Array[0..1] Of LongInt; Obj : Array[0..63] Of Byte;
{$ENDIF}
Begin
  Rest := Trim(Rest);
  If Rest = '' Then Exit;
{$IFDEF OS2PC}
  Prog := GetEnv('COMSPEC');
  If Prog = '' Then Prog := 'C:\CMD.EXE';
  Arg := Prog + #0 + '/C ' + Rest + #0#0;
  For K := 1 To Length(Arg) Do ArgBuf[K - 1] := Ord(Arg[K]);
  PutZ(NameZ, Prog);
  If Not TestMode Then
  Begin
    HideMouse;
    FillR(0, 0, ScrW - 1, ScrH - 1, ' ', $07);
    Flush;
    P := VioSetCurPos(0, 0, 0);
  End;
  P := DosExecPgm(LongInt(@Obj), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ));
  If P <> 0 Then Fail(40, Tx('Commande introuvable.', 'Unable to execute command.'));
  If Not TestMode Then
  Begin
    Invalidate;
    ShowMouse;
  End;
{$ELSE}
  Dummy := 0;
  Exec('/bin/sh', '-c "' + Rest + '"');
{$ENDIF}
End;

{ ---- JOIN, UPDATE ---- }

{ JOIN WITH alias TO fichier FOR condition [FIELDS liste] }
Procedure JoinCmd(Rest : String);
Var A, B, K, F, Cnt, R1 : LongInt; N, C, T, Fl : String; Ok : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' WITH TO FOR FIELDS ');
  B := AreaByName(ClGet('WITH'));
  N := ClGet('TO');
  C := ClGet('FOR');
  Fl := ClGet('FIELDS');
  If (B = 0) Or Not Area[B].Used Or (N = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  N := DefPath(DefExt(N, '.DBF'));
  If Not OkOverwrite(N) Then Exit;
  { structure : les champs des deux bases (ceux de la seconde absents de
    la premiere), ou la liste }
  NewNF := 0;
  If Fl <> '' Then
  Begin
    SplitList(Fl, ',');
    For K := 0 To NLst - 1 Do
    Begin
      T := UpStr(LstItem[K]);
      If Pos('->', T) > 0 Then
      Begin
        F := FindField(AreaByName(Copy(T, 1, Pos('->', T) - 1)), Copy(T, Pos('->', T) + 2, 20));
        If F > 0 Then
        Begin
          Inc(NewNF);
          NewF[NewNF] := Area[AreaByName(Copy(T, 1, Pos('->', T) - 1))].Fld[F];
        End;
      End
      Else
      Begin
        F := FindField(A, T);
        If F > 0 Then
        Begin
          Inc(NewNF);
          NewF[NewNF] := Area[A].Fld[F];
        End
        Else
        Begin
          F := FindField(B, T);
          If F > 0 Then
          Begin
            Inc(NewNF);
            NewF[NewNF] := Area[B].Fld[F];
          End;
        End;
      End;
    End;
  End
  Else
  Begin
    For K := 1 To Area[A].NF Do
      If Area[A].Fld[K].T <> 'M' Then
      Begin
        Inc(NewNF);
        NewF[NewNF] := Area[A].Fld[K];
      End;
    For K := 1 To Area[B].NF Do
      If (Area[B].Fld[K].T <> 'M') And (FindField(A, Area[B].Fld[K].Name) = 0) And (NewNF < MaxFlds) Then
      Begin
        Inc(NewNF);
        NewF[NewNF] := Area[B].Fld[K];
      End;
  End;
  If Not CreateDbfFile(N) Then
  Begin
    Fail(29, Tx('Fichier inaccessible.', 'File is not accessible.'));
    Exit;
  End;
  T := OpenDbf(TmpA, N, False);
  If T <> '' Then
  Begin
    Fail(29, T);
    Exit;
  End;
  FlushRec(A);
  FlushRec(B);
  Cnt := 0;
  For R1 := 1 To Area[A].RecCount Do
  Begin
    ReadRec(A, R1);
    If SetDeleted And RecDeleted(A) Then Continue;
    For K := 1 To Area[B].RecCount Do
    Begin
      ReadRec(B, K);
      If SetDeleted And RecDeleted(B) Then Continue;
      Ok := (C = '') Or EvalBool(C);
      If ErrNo <> 0 Then Break;
      If Ok Then
      Begin
        AppendBlankRec(TmpA);
        CopyFields(B, TmpA);
        CopyFields(A, TmpA);
        FlushRec(TmpA);
        Inc(Cnt);
      End;
    End;
    If ErrNo <> 0 Then Break;
  End;
  CloseArea(TmpA);
  GoTopA(A);
  GoTopA(B);
  Talk(PadL(IStr(Cnt), 6) + RecMsg(Cnt, ' joint', 'record| joined'));
End;

{ UPDATE ON cle FROM alias REPLACE champ WITH expr [, ...] [RANDOM] }
Procedure UpdateCmd(Rest : String);
Var A, B, K, N, R : LongInt; E, L, F, X : String; V, KV : TVal; Fl, Ex : Array[0..15] Of String; FF : Array[0..15] Of LongInt;
  Rnd : Boolean;
Begin
  If Not NeedDb Then Exit;
  A := Cur;
  SplitClauses(Rest, ' ON FROM REPLACE RANDOM ');
  E := ClGet('ON');
  B := AreaByName(ClGet('FROM'));
  L := ClGet('REPLACE');
  Rnd := ClHas('RANDOM');
  If (E = '') Or (B = 0) Or Not Area[B].Used Or (L = '') Then
  Begin
    ErrSyntax;
    Exit;
  End;
  If MasterIdx(A) = 0 Then
  Begin
    Fail(26, Tx('La base de donn'#130'es n''est pas index'#130'e.', 'Database is not indexed.'));
    Exit;
  End;
  If Rnd Then ;
  SplitList(L, ',');
  N := 0;
  For K := 0 To MinI(NLst, 16) - 1 Do
    If SplitWith(' ' + LstItem[K], F, X) Then
    Begin
      Fl[N] := F; Ex[N] := X;
      FF[N] := FindField(A, F);
      If FF[N] > 0 Then Inc(N);
    End;
  FlushRec(A);
  For R := 1 To Area[B].RecCount Do
  Begin
    ReadRec(B, R);
    If SetDeleted And RecDeleted(B) Then Continue;
    Cur := B;
    Eval(E, KV);
    Cur := A;
    If ErrNo <> 0 Then Break;
    If SeekA(A, KV) Then
    Begin
      For K := 0 To N - 1 Do
      Begin
        Eval(Ex[K], V);
        If ErrNo <> 0 Then Break;
        SetFieldVal(A, FF[K], V);
      End;
      FlushRec(A);
    End;
    ErrNo := 0;
  End;
  Cur := A;
  GoTopA(A);
End;

{ ---- LIST/DISPLAY HISTORY et FILES ---- }

Procedure ListHistory;
Var K : LongInt;
Begin
  For K := 0 To NHist - 1 Do OutLn(Hist[K]);
End;

Procedure AddHistory(S : String);
Var K : LongInt;
Begin
  If Not SetDoHistory Or (SetHistory = 0) Or (Trim(S) = '') Then Exit;
  If (NHist > 0) And (Hist[NHist - 1] = S) Then Exit;
  If NHist >= MinI(SetHistory, MaxHist) Then
  Begin
    For K := 0 To NHist - 2 Do Hist[K] := Hist[K + 1];
    Dec(NHist);
  End;
  Hist[NHist] := S;
  Inc(NHist);
End;

Procedure ListCmd(Rest : String; IsDisplay : Boolean);
Var W, R : String;
Begin
  FirstWord(Rest, W, R);
  If (W <> '') And KwIs(W, 'STRUCTURE') Then DisplayStructure(R)
  Else If (W <> '') And KwIs(W, 'STATUS') Then
  Begin
    ToPrint := Pos('PRIN', UpStr(R)) > 0;
    ConPause := IsDisplay And Not ToPrint;
    ConLines := 0;
    DisplayStatus;
    ConPause := False;
    If ToPrint Then PrnFlush;
    ToPrint := False;
  End
  Else If (W <> '') And KwIs(W, 'MEMORY') Then
  Begin
    ToPrint := Pos('PRIN', UpStr(R)) > 0;
    ConPause := IsDisplay And Not ToPrint;
    ConLines := 0;
    DisplayMemory;
    ConPause := False;
    If ToPrint Then PrnFlush;
    ToPrint := False;
  End
  Else If (W <> '') And KwIs(W, 'HISTORY') Then ListHistory
  Else If (W = 'FILES') Then
  Begin
    SplitClauses(R, ' LIKE ON ');
    DirCmd(ClGet('LIKE'));
  End
  Else
  Begin
    If (Trim(Rest) = '') Or ((W <> '') And (KwIs(W, 'NEXT') Or KwIs(W, 'ALL') Or KwIs(W, 'REST') Or KwIs(W, 'RECORD')
      Or (W = 'FOR') Or KwIs(W, 'WHILE') Or (W = 'OFF') Or (W = 'TO'))) Then
      If DefFields <> '' Then Rest := 'FIELDS ' + DefFields + ' ' + Rest;
    ListRecords(Rest, IsDisplay);
  End;
End;

{ ==================================================================== }
{ Partie 14 - Aide (HELP), messages d'erreur, interpreteur             }
{ ==================================================================== }

Const
  NHelp = 106;
  { nom | syntaxe | description en francais | description en anglais }
  HelpTab : Array[1..NHelp] Of String[200] = (
    '?|? [liste d''expressions]|Affiche les expressions sur une nouvelle ligne.|Displays expressions on a new line.',
    '??|?? [liste d''expressions]|Affiche les expressions sur la ligne en cours.|Displays expressions on the current line.',
    '@|@ l,c [SAY expr [PICTURE p]] [GET var [PICTURE p] [RANGE a,b]] | CLEAR [TO l,c] | TO l,c [DOUBLE]|Place du texte, un champ a saisir, efface ou trace un cadre.|Displays, gets input, clears or draws a box.',
    'ACCEPT|ACCEPT [invite] TO variable|Lit une chaine au clavier.|Reads a character string from the keyboard.',
    'APPEND|APPEND [BLANK] | APPEND FROM fichier [FOR cond] [SDF|DELIMITED [WITH c]]|Ajoute des enregistrements (ecran, vide, ou depuis un fichier).|Adds records (screen, blank, or from a file).',
    'ASSIST|ASSIST|Ouvre l''Assistant (menus). F2 au point d''invite.|Activates the Assistant menus (F2).',
    'AVERAGE|AVERAGE [liste] [portee] [FOR] [WHILE] [TO variables]|Calcule la moyenne des expressions numeriques.|Computes the average of numeric expressions.',
    'BROWSE|BROWSE [FIELDS liste] [LOCK n] [FREEZE champ]|Affiche et modifie les enregistrements en tableau. F10 : menu.|Full-screen table editing. F10: menu.',
    'CANCEL|CANCEL|Arrete le programme en cours et revient au point d''invite.|Cancels program execution.',
    'CHANGE|CHANGE [portee] [FIELDS liste] [FOR] [WHILE]|Comme EDIT.|Same as EDIT.',
    'CLEAR|CLEAR [ALL|MEMORY|GETS|TYPEAHEAD]|Efface l''ecran, ferme tout ou efface les variables.|Clears the screen, files or memory variables.',
    'CLOSE|CLOSE DATABASES|INDEX|FORMAT|PROCEDURE|ALTERNATE|ALL|Ferme les fichiers du type indique.|Closes files of the given type.',
    'CONTINUE|CONTINUE|Cherche l''enregistrement suivant du dernier LOCATE.|Continues the last LOCATE.',
    'COPY|COPY TO fichier [portee] [FIELDS] [FOR] [WHILE] [SDF|DELIMITED] | COPY STRUCTURE TO f | COPY FILE a TO b|Copie la base, sa structure ou un fichier.|Copies the database, its structure or a file.',
    'COUNT|COUNT [portee] [FOR] [WHILE] [TO variable]|Compte les enregistrements.|Counts records.',
    'CREATE|CREATE [fichier] [FROM structure] | CREATE REPORT|LABEL|SCREEN|QUERY|VIEW f|Cree une base (ecran de structure), un rapport, des etiquettes...|Creates a database, report, labels, screen...',
    'DELETE|DELETE [portee] [FOR] [WHILE] | DELETE FILE f|Marque les enregistrements a effacer (PACK les retire).|Marks records for deletion.',
    'DIR|DIR [masque]|Liste les bases de donnees ou les fichiers.|Lists database files or files.',
    'DISPLAY|DISPLAY [portee] [liste] [FOR] [WHILE] [OFF] [TO PRINT] | STRUCTURE | STATUS | MEMORY | HISTORY|Affiche des enregistrements (pause a chaque ecran).|Displays records, structure, status, memory.',
    'DO|DO programme|procedure [WITH parametres]|Execute un programme .PRG ou une procedure.|Executes a program or procedure.',
    'DO CASE|DO CASE / CASE cond / OTHERWISE / ENDCASE|Choix entre plusieurs branches (programmes).|Multiple branch selection (programs).',
    'DO WHILE|DO WHILE cond / LOOP / EXIT / ENDDO|Boucle tant que la condition est vraie (programmes).|Loops while condition is true (programs).',
    'EDIT|EDIT [n] [FIELDS liste]|Modifie les enregistrements a l''ecran (Ctrl+Fin : fin).|Full-screen record editing.',
    'EJECT|EJECT|Saut de page a l''imprimante.|Ejects a page on the printer.',
    'ERASE|ERASE fichier|Efface un fichier.|Deletes a file.',
    'FIND|FIND chaine|Cherche une cle dans l''index maitre (chaine sans guillemets).|Finds a key in the master index.',
    'GO|GO TOP|BOTTOM|n (GOTO)|Va au premier, au dernier ou a l''enregistrement n.|Positions the record pointer.',
    'HELP|HELP [mot clef]|Affiche l''aide d''une commande ou d''une fonction.|Displays help on a command or function.',
    'IF|IF cond / ELSE / ENDIF|Execution conditionnelle (programmes).|Conditional execution (programs).',
    'INDEX|INDEX ON expr TO fichier [UNIQUE]|Cree un index .NDX.|Creates an index file.',
    'INPUT|INPUT [invite] TO variable|Lit une expression au clavier.|Reads an expression from the keyboard.',
    'INSERT|INSERT [BLANK] [BEFORE]|Insere un enregistrement apres celui en cours.|Inserts a record.',
    'JOIN|JOIN WITH alias TO fichier FOR cond [FIELDS liste]|Cree une base avec les paires d''enregistrements qui verifient la condition.|Joins two databases.',
    'LABEL|LABEL FORM fichier [portee] [FOR] [WHILE] [SAMPLE] [TO PRINT|TO FILE f]|Imprime des etiquettes (.LBL).|Prints labels.',
    'LIST|LIST [portee] [liste] [FOR] [WHILE] [OFF] [TO PRINT] | STRUCTURE | STATUS | MEMORY | HISTORY | FILES|Liste des enregistrements sans pause.|Lists records without pausing.',
    'LOCATE|LOCATE [portee] FOR cond [WHILE cond]|Cherche le premier enregistrement qui verifie la condition.|Finds the first record matching the condition.',
    'LOOP|LOOP|Revient au debut de la boucle DO WHILE.|Returns to the beginning of DO WHILE.',
    'MODIFY|MODIFY STRUCTURE | COMMAND f | REPORT f | LABEL f | SCREEN f | QUERY f | VIEW f|Modifie la structure (donnees gardees), un programme, un rapport...|Modifies a structure, program, report...',
    'NOTE|NOTE texte (ou * texte, && texte)|Commentaire dans un programme.|Comment line.',
    'ON|ON ERROR commande | ON ESCAPE commande | ON KEY commande|Commande executee sur une erreur ou une touche.|Command executed on an error or key.',
    'PACK|PACK|Retire les enregistrements marques effaces et reconstruit les index.|Removes deleted records.',
    'PARAMETERS|PARAMETERS liste|Recoit les parametres de DO ... WITH.|Receives DO ... WITH parameters.',
    'PRIVATE|PRIVATE liste | ALL [LIKE|EXCEPT squelette]|Cache les variables de meme nom des niveaux superieurs.|Hides higher-level variables.',
    'PROCEDURE|PROCEDURE nom|Debut d''une procedure (fichier SET PROCEDURE).|Starts a procedure.',
    'PUBLIC|PUBLIC liste|Variables globales.|Global variables.',
    'QUIT|QUIT|Ferme tous les fichiers et quitte Zero dBASE.|Closes all files and exits.',
    'READ|READ [SAVE]|Saisie des champs @ ... GET.|Activates @ ... GET fields.',
    'RECALL|RECALL [portee] [FOR] [WHILE]|Retire la marque d''effacement.|Unmarks deleted records.',
    'REINDEX|REINDEX|Reconstruit les index ouverts.|Rebuilds open index files.',
    'RELEASE|RELEASE liste | ALL [LIKE|EXCEPT squelette]|Supprime des variables.|Deletes memory variables.',
    'RENAME|RENAME a TO b|Renomme un fichier.|Renames a file.',
    'REPLACE|REPLACE [portee] champ WITH expr [, ...] [FOR] [WHILE]|Remplace le contenu de champs.|Replaces field contents.',
    'REPORT|REPORT FORM fichier [portee] [FOR] [WHILE] [PLAIN] [HEADING e] [NOEJECT] [SUMMARY] [TO PRINT|TO FILE f]|Imprime un rapport (.FRM).|Prints a report.',
    'RESTORE|RESTORE FROM fichier [ADDITIVE]|Relit des variables (.MEM).|Restores memory variables.',
    'RESUME|RESUME|Reprend le programme suspendu.|Resumes a suspended program.',
    'RETRY|RETRY|Revient au programme appelant et refait la ligne.|Returns and retries the calling line.',
    'RETURN|RETURN [TO MASTER]|Fin d''un programme ou d''une procedure.|Ends a program or procedure.',
    'RUN|RUN commande (ou ! commande)|Execute une commande d''OS2-Zero (CMD.EXE).|Executes an operating system command.',
    'SAVE|SAVE TO fichier [ALL LIKE|EXCEPT squelette]|Ecrit les variables (.MEM).|Saves memory variables.',
    'SEEK|SEEK expression|Cherche une cle dans l''index maitre.|Searches the master index.',
    'SELECT|SELECT n | lettre | alias|Choisit la zone de travail (1 a 10).|Selects a work area.',
    'SET|SET (TALK, ECHO, DELETED, EXACT, CONFIRM, BELL, CENTURY, PRINT, ALTERNATE, CONSOLE, ESCAPE, HEADING, MENU, SAFETY, STATUS, UNIQUE...) ON|OFF|Reglages logiques.|Logical settings.',
    'SET TO|SET DATE, DECIMALS, DEFAULT, PATH, PRINTER, ALTERNATE, INDEX, ORDER, FILTER, RELATION, FORMAT, FIELDS, PROCEDURE, VIEW, CATALOG, COLOR, DEVICE, FUNCTION, MARGIN, MEMOWIDTH TO ...|Reglages avec une valeur.|Settings with a value.',
    'SKIP|SKIP [n]|Avance (ou recule) de n enregistrements.|Moves the record pointer.',
    'SORT|SORT TO fichier ON champ [/A] [/D] [/C] [, ...] [portee] [FOR] [WHILE]|Cree une copie triee de la base.|Creates a sorted copy.',
    'STORE|STORE expr TO liste (ou variable = expr)|Affecte une valeur a des variables.|Stores a value to variables.',
    'SUM|SUM [liste] [portee] [FOR] [WHILE] [TO variables]|Additionne des expressions numeriques.|Sums numeric expressions.',
    'SUSPEND|SUSPEND|Suspend le programme (RESUME pour reprendre).|Suspends program execution.',
    'TEXT|TEXT / ENDTEXT|Affiche les lignes telles quelles (programmes).|Displays text lines (programs).',
    'TOTAL|TOTAL ON cle TO fichier [FIELDS liste] [portee] [FOR] [WHILE]|Additionne les champs numeriques par groupe de cle.|Summarizes by key.',
    'TYPE|TYPE fichier [TO PRINT]|Affiche un fichier texte.|Displays a text file.',
    'UPDATE|UPDATE ON cle FROM alias REPLACE champ WITH expr [, ...]|Met a jour la base selon une autre base.|Updates from another database.',
    'USE|USE [fichier] [INDEX liste] [ALIAS nom]|Ouvre (ou ferme) une base dans la zone choisie.|Opens or closes a database.',
    'WAIT|WAIT [invite] [TO variable]|Attend une touche.|Waits for a key.',
    'ZAP|ZAP|Retire tous les enregistrements.|Removes all records.',
    'ABS()|ABS(n)|Valeur absolue.|Absolute value.',
    'AT()|AT(cherche, chaine)|Position d''une sous-chaine (0 si absente).|Position of a substring.',
    'BOF() EOF()|BOF() EOF()|Debut et fin de fichier.|Beginning and end of file.',
    'CDOW() DOW()|CDOW(date) DOW(date)|Nom et numero du jour de la semaine.|Day of week name and number.',
    'CHR() ASC()|CHR(n) ASC(chaine)|Caractere d''un code, code d''un caractere.|Character from code and back.',
    'CMONTH() MONTH()|CMONTH(date) MONTH(date) DAY(date) YEAR(date)|Mois, jour et annee d''une date.|Month, day and year of a date.',
    'CTOD() DTOC()|CTOD(chaine) DTOC(date) DTOS(date)|Conversions entre dates et chaines.|Date and string conversions.',
    'DATE() TIME()|DATE() TIME()|Date et heure du systeme.|System date and time.',
    'DBF() FIELD()|DBF() FIELD(n) NDX(n)|Nom de la base, d''un champ, d''un index.|Database, field and index names.',
    'DELETED()|DELETED()|Vrai si l''enregistrement est marque efface.|True if record is deleted.',
    'DISKSPACE()|DISKSPACE()|Octets libres sur le disque.|Free disk space.',
    'ERROR() MESSAGE()|ERROR() MESSAGE()|Numero et texte de la derniere erreur (ON ERROR).|Last error number and text.',
    'EXP() LOG()|EXP(n) LOG(n) SQRT(n)|Exponentielle, logarithme, racine.|Exponential, logarithm, square root.',
    'FILE()|FILE(nom)|Vrai si le fichier existe.|True if file exists.',
    'FOUND()|FOUND()|Vrai si le dernier SEEK, FIND ou LOCATE a reussi.|True if last search succeeded.',
    'IIF()|IIF(cond, a, b)|a si la condition est vraie, sinon b.|Immediate if.',
    'INKEY()|INKEY() READKEY()|Code de la touche appuyee (0 : aucune).|Key code.',
    'INT() ROUND()|INT(n) ROUND(n, d) MOD(a, b) MAX(a, b) MIN(a, b)|Fonctions numeriques.|Numeric functions.',
    'ISALPHA()|ISALPHA(c) ISLOWER(c) ISUPPER(c) ISCOLOR()|Tests sur le premier caractere.|Character tests.',
    'LEFT() RIGHT()|LEFT(c, n) RIGHT(c, n) SUBSTR(c, p, n) STUFF(c, p, n, r)|Extraction de sous-chaines.|Substrings.',
    'LEN() SPACE()|LEN(c) SPACE(n) REPLICATE(c, n)|Longueur, espaces, repetition.|Length, spaces, repetition.',
    'LOWER() UPPER()|LOWER(c) UPPER(c)|Minuscules, majuscules.|Lower and upper case.',
    'LTRIM() TRIM()|LTRIM(c) RTRIM(c) TRIM(c)|Retire les espaces.|Removes blanks.',
    'LUPDATE()|LUPDATE()|Date de derniere mise a jour de la base.|Last update date.',
    'OS() VERSION()|OS() VERSION() GETENV(nom)|Systeme, version, variable d''environnement.|System, version, environment.',
    'PCOL() PROW()|PCOL() PROW() COL() ROW()|Position a l''imprimante ou a l''ecran.|Printer and screen position.',
    'RECNO()|RECNO() RECCOUNT() RECSIZE()|Numero, nombre et taille des enregistrements.|Record number, count, size.',
    'STR() VAL()|STR(n [, l [, d]]) VAL(c)|Conversions entre nombres et chaines.|Number and string conversions.',
    'TRANSFORM()|TRANSFORM(expr, gabarit)|Mise en forme selon un gabarit PICTURE.|Formats with a PICTURE.',
    'TYPE()|TYPE(chaine)|Type d''une expression : C N D L M U.|Type of an expression.',
    'FKLABEL()|FKLABEL(n) FKMAX()|Nom et nombre des touches de fonction.|Function key names.'
  );

Function HelpField(K, F : LongInt) : String;
Var S : String; P : LongInt;
Begin
  S := HelpTab[K];
  While F > 0 Do
  Begin
    P := Pos('|', S);
    { la syntaxe peut contenir des | : on compte depuis la fin }
    If P = 0 Then
    Begin
      HelpField := '';
      Exit;
    End;
    Delete(S, 1, P);
    Dec(F);
  End;
  P := Pos('|', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  HelpField := S;
End;

{ champs separes depuis la fin : la syntaxe garde ses | }
Procedure HelpParts(K : LongInt; Var N, Syn, D : String);
Var S : String; P : LongInt;
Begin
  S := HelpTab[K];
  P := Pos('|', S);
  N := Copy(S, 1, P - 1);
  Delete(S, 1, P);
  { les deux dernieres parties }
  P := Length(S);
  While (P > 0) And (S[P] <> '|') Do Dec(P);
  If Not Fr Then D := Copy(S, P + 1, 255);
  Delete(S, P, 255);
  P := Length(S);
  While (P > 0) And (S[P] <> '|') Do Dec(P);
  If Fr Then D := Copy(S, P + 1, 255);
  Syn := Copy(S, 1, P - 1);
End;

Function FindHelp(W : String) : LongInt;
Var K : LongInt; N, S, D : String;
Begin
  FindHelp := 0;
  W := UpStr(Trim(W));
  If W = '' Then Exit;
  For K := 1 To NHelp Do
  Begin
    HelpParts(K, N, S, D);
    If (N = W) Or (Pos(W + '()', N) > 0) Or (Pos(W + ' ', N + ' ') = 1) Then
    Begin
      FindHelp := K;
      Exit;
    End;
  End;
  For K := 1 To NHelp Do
  Begin
    HelpParts(K, N, S, D);
    If (Length(W) >= 4) And StartsWith(N, W) Then
    Begin
      FindHelp := K;
      Exit;
    End;
  End;
End;

Procedure HelpPage(K : LongInt);
Var N, S, D, T : String; Y, P : LongInt;
Begin
  HelpParts(K, N, S, D);
  If TestMode Or LineMode Then
  Begin
    OutLn(N);
    OutLn('  ' + S);
    OutLn('  ' + D);
    Exit;
  End;
  SaveScreen;
  FillR(0, 1, 79, 20, ' ', AtNorm);
  Frame(0, 1, 79, 20, True, AtNorm);
  PutS(2, 1, ' ' + N + ' ', AtEnh);
  PutS(3, 3, Tx('Syntaxe :', 'Syntax:'), AtEnh);
  Y := 4;
  T := S;
  While (T <> '') And (Y < 12) Do
  Begin
    P := MinI(Length(T), 72);
    If P < Length(T) Then
      While (P > 30) And (T[P] <> ' ') Do Dec(P);
    PutS(5, Y, Copy(T, 1, P), AtNorm);
    Delete(T, 1, P);
    T := LTrim(T);
    Inc(Y);
  End;
  Inc(Y);
  PutS(3, Y, Tx('Description :', 'Description:'), AtEnh);
  Inc(Y);
  T := D;
  While (T <> '') And (Y < 19) Do
  Begin
    P := MinI(Length(T), 72);
    If P < Length(T) Then
      While (P > 30) And (T[P] <> ' ') Do Dec(P);
    PutS(5, Y, Copy(T, 1, P), AtNorm);
    Delete(T, 1, P);
    T := LTrim(T);
    Inc(Y);
  End;
  RefreshBottom('HELP', Tx('Menu pr'#130'c'#130'dent - F10.  Sortie - Echap.', 'Previous menu - F10.  Exit with Esc.'),
    Tx('Aide de Zero dBASE.', 'Zero dBASE help.'));
  CurOn := False;
  Dummy := GetKey;
  RestoreScreen;
End;

Procedure HelpCmd(Rest : String);
Var K, Sel : LongInt; N, S, D : String;
Begin
  K := FindHelp(Rest);
  If K > 0 Then
  Begin
    HelpPage(K);
    Exit;
  End;
  If Trim(Rest) <> '' Then
  Begin
    TalkLn(Tx('Aucune aide pour ', 'No help for ') + UpStr(Trim(Rest)) + '.');
    If TestMode Or LineMode Then Exit;
  End;
  If TestMode Or LineMode Then
  Begin
    For K := 1 To NHelp Do
    Begin
      HelpParts(K, N, S, D);
      OutLn(PadR(N, 16) + D);
    End;
    Exit;
  End;
  Sel := 0;
  Repeat
    LClear;
    For K := 1 To NHelp Do
    Begin
      HelpParts(K, N, S, D);
      LAdd(PadR(N, 17) + Copy(D, 1, 40));
    End;
    SaveScreen;
    RefreshBottom('HELP', Tx('Choisir - Entr'#130'e.  Sortie - Echap.', 'Select - Enter.  Exit - Esc.'), Tx('Aide de Zero dBASE : commandes et fonctions.', 'Zero dBASE help: commands and functions.'));
    K := ListBox(10, 2, 60, MinI(NLItem, StatRow - 5), Tx(' Aide ', ' Help '), Sel);
    RestoreScreen;
    If K < 0 Then Break;
    Sel := K;
    HelpPage(K + 1);
  Until Quit;
End;

{ ---- affichage d'une erreur ---- }

Procedure ShowError(Line : String);
Var M : String;
Begin
  M := ErrMsg;
  If ErrNo = 10 Then M := '*** ' + M;
  If ErrNo = 16 Then M := '*** ' + M;
  If FreshLine Then FreshLine := False Else TalkLn('');
  TalkLn(M);
  If Line <> '' Then
  Begin
    TalkLn('?');
    TalkLn(Copy(Line, 1, 78));
  End;
  If TestMode Then Log('ERREUR ' + IStr(ErrNo) + ' : ' + ErrMsg + ' [' + Line + ']');
End;

{ ---- l'interpreteur ---- }

Var
  DirectExec : Boolean;

Procedure RunLoop(Base : LongInt); Forward;
Procedure RunAssistant; Forward;
Procedure SuspendLoop; Forward;

Procedure OnCmd(Rest : String);
Var W, R : String;
Begin
  FirstWord(Rest, W, R);
  If KwIs(W, 'ERROR') Then OnErrorCmd := R
  Else If KwIs(W, 'ESCAPE') Then OnEscapeCmd := R
  Else If W = 'KEY' Then OnKeyCmd := R
  Else ErrSyntax;
End;

Procedure ExecCommand(S : String);
Var W, R, W2, R2 : String; Direct : Boolean; B, K : LongInt; D : Double;
Begin
  Direct := DirectExec;
  DirectExec := False;
  S := Trim(S);
  If S = '' Then Exit;
  If Pos('&', S) > 0 Then
  Begin
    If Copy(S, 1, 2) = '&&' Then Exit;
    S := MacroExpand(StripComment(S));
  End;
  If (S = '') Or (S[1] = '*') Then Exit;
  If Copy(S, 1, 2) = '??' Then
  Begin
    QCmd(Copy(S, 3, 255), False);
    Exit;
  End;
  If S[1] = '?' Then
  Begin
    QCmd(Copy(S, 2, 255), True);
    Exit;
  End;
  If S[1] = '@' Then
  Begin
    AtCmd(Copy(S, 2, 255));
    Exit;
  End;
  If S[1] = '!' Then
  Begin
    RunCmd(Copy(S, 2, 255));
    Exit;
  End;
  If IsDigit(S[1]) Then
  Begin
    GotoCmd(S);
    Exit;
  End;
  If TryAssign(S) Then Exit;
  If ErrNo <> 0 Then Exit;
  FirstWord(S, W, R);
  If W = '' Then
  Begin
    Fail(16, Tx('Commande inconnue.', 'Unrecognized command verb.'));
    Exit;
  End;
  If KwIs(W, 'USE') Then UseCmd(R)
  Else If KwIs(W, 'SELECT') Then SelectCmd(R)
  Else If KwIs(W, 'LIST') Then ListCmd(R, False)
  Else If KwIs(W, 'DISPLAY') Then ListCmd(R, True)
  Else If KwIs(W, 'STORE') Then StoreCmd(R)
  Else If KwIs(W, 'APPEND') Then AppendCmd(R)
  Else If KwIs(W, 'EDIT') Or KwIs(W, 'CHANGE') Then
  Begin
    If Not NeedDb Then Exit;
    SplitClauses(R, ' FIELDS RECORD NEXT ALL REST FOR WHILE ');
    K := 0;
    If ClT[0] <> '' Then If EvalNum(ClT[0], D) Then K := Round(D);
    If ClHas('RECORD') Then If EvalNum(ClGet('RECORD'), D) Then K := Round(D);
    If ErrNo <> 0 Then Exit;
    W2 := ClGet('FIELDS');
    If W2 = '' Then W2 := DefFields;
    If TestMode Or LineMode Then Exit;
    EditScreen(False, W2, K);
  End
  Else If KwIs(W, 'BROWSE') Then
  Begin
    If Not NeedDb Then Exit;
    SplitClauses(R, ' FIELDS LOCK FREEZE NOFOLLOW NOMENU WIDTH NOAPPEND ');
    K := 0;
    If ClHas('LOCK') Then If EvalNum(ClGet('LOCK'), D) Then K := Round(D);
    W2 := ClGet('FIELDS');
    If W2 = '' Then W2 := DefFields;
    If TestMode Or LineMode Then Exit;
    BrowseScreen(W2, ClGet('FREEZE'), K);
  End
  Else If KwIs(W, 'INSERT') Then InsertCmd(R)
  Else If KwIs(W, 'REPLACE') Then ReplaceCmd(R)
  Else If KwIs(W, 'DELETE') Then
  Begin
    FirstWord(R, W2, R2);
    If W2 = 'FILE' Then EraseCmd(R2) Else DeleteCmd(R, True);
  End
  Else If KwIs(W, 'RECALL') Then DeleteCmd(R, False)
  Else If W = 'PACK' Then
  Begin
    If NeedDb Then PackArea(Cur);
  End
  Else If W = 'ZAP' Then
  Begin
    If Not NeedDb Then Exit;
    If SetSafety And Not TestMode And Not LineMode Then
      If Not AskYN(MsgRow, Tx('Vider ', 'Zap ') + ShowName(Area[Cur].FileName) + '? (' + Tx('O/N', 'Y/N') + ') ', False) Then Exit;
    ZapArea(Cur);
  End
  Else If (W = 'GO') Or KwIs(W, 'GOTO') Then GotoCmd(R)
  Else If W = 'SKIP' Then SkipCmd(R)
  Else If KwIs(W, 'LOCATE') Then LocateCmd(R)
  Else If KwIs(W, 'CONTINUE') Then ContinueCmd
  Else If W = 'SEEK' Then SeekCmd(R, False)
  Else If W = 'FIND' Then SeekCmd(R, True)
  Else If KwIs(W, 'INDEX') Then IndexOn(R)
  Else If KwIs(W, 'REINDEX') Then
  Begin
    If NeedDb Then ReindexArea(Cur);
  End
  Else If W = 'SORT' Then SortTo(R)
  Else If W = 'COPY' Then
  Begin
    FirstWord(R, W2, R2);
    If W2 = 'FILE' Then CopyFileCmd(R2)
    Else If KwIs(W2, 'STRUCTURE') Then
    Begin
      CopyTo(R2 + ' STRUCTURE');
    End
    Else CopyTo(R);
  End
  Else If KwIs(W, 'CREATE') Or KwIs(W, 'MODIFY') Then
  Begin
    FirstWord(R, W2, R2);
    If KwIs(W2, 'STRUCTURE') And KwIs(W, 'MODIFY') Then
    Begin
      If TestMode Or LineMode Then Exit;
      ModifyStructure;
    End
    Else If KwIs(W2, 'COMMAND') Or (W2 = 'FILE') Then
    Begin
      If TestMode Or LineMode Then Exit;
      ModifyCommand(R2);
      If NFrames = 0 Then ClearPrograms;
    End
    Else If KwIs(W2, 'REPORT') Then
    Begin
      If TestMode Or LineMode Then Exit;
      ReportDesigner(R2, KwIs(W, 'CREATE'));
    End
    Else If KwIs(W2, 'LABEL') Then
    Begin
      If TestMode Or LineMode Then Exit;
      LabelDesigner(R2);
    End
    Else If KwIs(W2, 'SCREEN') Then
    Begin
      If TestMode Or LineMode Then Exit;
      ScreenPainter(R2);
    End
    Else If KwIs(W2, 'QUERY') Then
    Begin
      If TestMode Or LineMode Then Exit;
      CreateQuery(R2);
    End
    Else If W2 = 'VIEW' Then
    Begin
      SplitClauses(R2, ' FROM ');
      If ClHas('FROM') Then WriteView(ClT[0])
      Else
      Begin
        If TestMode Or LineMode Then Exit;
        CreateView(ClT[0]);
      End;
    End
    Else If KwIs(W, 'CREATE') Then CreateCmd(R)
    Else ErrSyntax;
  End
  Else If KwIs(W, 'COUNT') Then Aggregate(R, 0)
  Else If W = 'SUM' Then Aggregate(R, 1)
  Else If KwIs(W, 'AVERAGE') Then Aggregate(R, 2)
  Else If KwIs(W, 'TOTAL') Then TotalOn(R)
  Else If KwIs(W, 'REPORT') Then
  Begin
    FirstWord(R, W2, R2);
    If W2 = 'FORM' Then RunReport(R2) Else ErrSyntax;
  End
  Else If KwIs(W, 'LABEL') Then
  Begin
    FirstWord(R, W2, R2);
    If W2 = 'FORM' Then RunLabel(R2) Else ErrSyntax;
  End
  Else If W = 'SET' Then SetCmd(R)
  Else If KwIs(W, 'CLEAR') Then ClearCmd(R)
  Else If KwIs(W, 'CLOSE') Then CloseCmd(R)
  Else If KwIs(W, 'RELEASE') Then ReleaseCmd(R)
  Else If W = 'SAVE' Then SaveMem(R)
  Else If KwIs(W, 'RESTORE') Then RestoreMem(R)
  Else If KwIs(W, 'PUBLIC') Then PublicCmd(R)
  Else If KwIs(W, 'PRIVATE') Then PrivateCmd(R)
  Else If KwIs(W, 'PARAMETERS') Then ParametersCmd(R)
  Else If W = 'DO' Then
  Begin
    FirstWord(R, W2, R2);
    If KwIs(W2, 'WHILE') Or (W2 = 'CASE') Then
    Begin
      Fail(95, Tx('Valide seulement dans les programmes.', 'Valid only in programs.'));
      Exit;
    End;
    SplitClauses(R, ' WITH ');
    B := NFrames;
    If CallProgram(ClT[0], ClGet('WITH')) Then
      If Not Direct Then RunLoop(B);
  End
  Else If W = 'READ' Then
  Begin
    If TestMode Or LineMode Then NGets := 0 Else ReadGets;
  End
  Else If KwIs(W, 'ACCEPT') Then AcceptCmd(R, False)
  Else If KwIs(W, 'INPUT') Then AcceptCmd(R, True)
  Else If W = 'WAIT' Then WaitCmd(R)
  Else If W = 'QUIT' Then Quit := True
  Else If W = 'HELP' Then HelpCmd(R)
  Else If (W = 'DIR') Or (W = 'DIRECTORY') Then DirCmd(R)
  Else If W = 'TYPE' Then TypeCmd(R)
  Else If W = 'RUN' Then RunCmd(R)
  Else If KwIs(W, 'ERASE') Then EraseCmd(R)
  Else If KwIs(W, 'RENAME') Then RenameCmd(R)
  Else If KwIs(W, 'EJECT') Then
  Begin
    If PrnEnsure Then
    Begin
      PrnEject;
      PrnFlush;
    End;
  End
  Else If W = 'NOTE' Then
  Else If KwIs(W, 'CANCEL') Then
  Begin
    If NFrames > 0 Then CancelAll := True;
  End
  Else If KwIs(W, 'SUSPEND') Then
  Begin
    If NFrames > 0 Then SuspendLoop;
  End
  Else If KwIs(W, 'RESUME') Then
  Begin
    If SuspendDepth > 0 Then ResumeFlag := True;
  End
  Else If KwIs(W, 'RETRY') Then
  Begin
    If NFrames > 0 Then RetryFlag := True;
  End
  Else If KwIs(W, 'ASSIST') Then
  Begin
    If Not TestMode And Not LineMode Then RunAssistant;
  End
  Else If W = 'ON' Then OnCmd(R)
  Else If W = 'JOIN' Then JoinCmd(R)
  Else If KwIs(W, 'UPDATE') Then UpdateCmd(R)
  Else If KwIs(W, 'IMPORT') Then
  Begin
    SplitClauses(R, ' FROM TYPE ');
    If KwIs(UpStr(ClGet('TYPE')), 'PFS') Then Fail(130, Tx('Format PFS non pris en charge.', 'PFS format is not supported.'))
    Else AppendFrom('FROM ' + ClGet('FROM') + ' ' + ClGet('TYPE'));
  End
  Else If KwIs(W, 'EXPORT') Then
  Begin
    SplitClauses(R, ' TO TYPE ');
    If KwIs(UpStr(ClGet('TYPE')), 'PFS') Then Fail(130, Tx('Format PFS non pris en charge.', 'PFS format is not supported.'))
    Else CopyTo('TO ' + ClGet('TO') + ' ' + ClGet('TYPE'));
  End
  Else If (W = 'IF') Or (W = 'ELSE') Or KwIs(W, 'ENDIF') Or KwIs(W, 'ENDDO') Or (W = 'CASE') Or KwIs(W, 'OTHERWISE')
    Or KwIs(W, 'ENDCASE') Or (W = 'LOOP') Or (W = 'EXIT') Or (W = 'TEXT') Or KwIs(W, 'ENDTEXT') Or KwIs(W, 'PROCEDURE') Then
    Fail(95, Tx('Valide seulement dans les programmes.', 'Valid only in programs.'))
  Else If KwIs(W, 'RETURN') Then
  Else Fail(16, Tx('Commande inconnue.', 'Unrecognized command verb.'));
End;

{ erreur dans un programme : Annuler, Ignorer ou Suspendre }
Procedure ProgError(Line : String);
Var K : LongInt; C : Char; Cmd : String;
Begin
  LastErr := ErrNo;
  LastErrMsg := ErrMsg;
  If (OnErrorCmd <> '') And Not InOnError Then
  Begin
    ErrNo := 0;
    InOnError := True;
    Cmd := OnErrorCmd;
    ExecCommand(Cmd);
    InOnError := False;
    ErrNo := 0;
    Exit;
  End;
  ShowError(Line);
  ErrNo := 0;
  If NFrames > 0 Then TalkLn(Tx('Appel'#130' par - ', 'Called from - ') + ShowName(Prg[Frames[NFrames].Prg].Name));
  If TestMode Or LineMode Then
  Begin
    CancelAll := True;
    Exit;
  End;
  If FreshLine Then FreshLine := False Else OutNL;
  OutS(Tx('Annuler, Ignorer ou Suspendre ? (A, I ou S) ', 'Cancel, Ignore, or Suspend? (C, I, or S) '));
  Repeat
    K := GetKey;
    C := UpA(Chr(K And 255));
    If (C = 'C') Or (C = 'A') Or (K = kEsc) Then
    Begin
      CancelAll := True;
      Break;
    End;
    If C = 'I' Then Break;
    If C = 'S' Then
    Begin
      OutNL;
      SuspendLoop;
      Break;
    End;
  Until Quit;
  OutNL;
End;

Procedure RunLoop(Base : LongInt);
Var S, K, L, T : String; Cnt, P : LongInt; B : Boolean;
Begin
  Cnt := 0;
  While (NFrames > Base) And Not Quit Do
  Begin
    If CancelAll Then
    Begin
      While NFrames > 0 Do DoReturn;
      Break;
    End;
    If RetryFlag Then
    Begin
      RetryFlag := False;
      DoReturn;
      If NFrames > 0 Then Frames[NFrames].PC := Frames[NFrames].StartPC;
      Continue;
    End;
    If Not FetchLine(S) Then
    Begin
      DoReturn;
      Continue;
    End;
    S := Trim(S);
    If (S = '') Or (S[1] = '*') Then Continue;
    Inc(Cnt);
    If (Cnt And 15) = 0 Then
    Begin
      If EscPressed Then
      Begin
        Interrupted := False;
        If OnEscapeCmd <> '' Then ExecCommand(OnEscapeCmd)
        Else
        Begin
          Fail(0, '*** ' + Tx('INTERROMPU', 'INTERRUPTED') + ' ***');
          ErrNo := 999;
          ProgError(S);
          Continue;
        End;
      End;
      Flush;
    End;
    If (Pos('&', S) > 0) And (Copy(S, 1, 2) <> '&&') Then S := MacroExpand(S);
    If SetEcho Then TalkLn(S);
    If SetStep And Not TestMode And Not LineMode Then
    Begin
      OutS(Tx('Appuyez sur une touche (Echap : annuler)...', 'Press any key to step (Esc to cancel)...'));
      If GetKey = kEsc Then CancelAll := True;
      OutNL;
      If CancelAll Then Continue;
    End;
    K := CtlKw(S);
    If K = '' Then
    Begin
      DirectExec := True;
      ExecCommand(S);
      DirectExec := False;
    End
    Else If K = 'IF' Then
    Begin
      B := EvalBool(CtlCond(S));
      If (ErrNo = 0) And Not B Then
        If ScanTo('ELSE ENDIF', L) = '' Then ;
    End
    Else If K = 'ELSE' Then
    Begin
      If ScanTo('ENDIF', L) = '' Then ;
    End
    Else If K = 'DOWHILE' Then
    Begin
      P := Frames[NFrames].StartPC;
      If Not ((NW > Frames[NFrames].WBase) And (WStack[NW - 1] = P)) Then
      Begin
        If NW >= MaxCtl Then
        Begin
          Fail(30, Tx('Trop de boucles imbriqu'#130'es.', 'Too many nested loops.'));
        End
        Else
        Begin
          WStack[NW] := P;
          Inc(NW);
        End;
      End;
      If ErrNo = 0 Then
      Begin
        B := EvalBool(CtlCond(S));
        If (ErrNo = 0) And Not B Then
        Begin
          Dec(NW);
          If ScanTo('ENDDO', L) = '' Then ;
        End;
      End;
    End
    Else If K = 'ENDDO' Then
    Begin
      If NW > Frames[NFrames].WBase Then Frames[NFrames].PC := WStack[NW - 1];
    End
    Else If K = 'LOOP' Then
    Begin
      If NW > Frames[NFrames].WBase Then Frames[NFrames].PC := WStack[NW - 1];
    End
    Else If K = 'EXIT' Then
    Begin
      If NW > Frames[NFrames].WBase Then
      Begin
        Frames[NFrames].PC := WStack[NW - 1];
        Dec(NW);
        If FetchLine(L) Then ;
        If ScanTo('ENDDO', L) = '' Then ;
      End;
    End
    Else If K = 'DOCASE' Then
    Begin
      Repeat
        T := ScanTo('CASE OTHERWISE ENDCASE', L);
        If T = 'CASE' Then
        Begin
          B := EvalBool(CtlCond(L));
          If (ErrNo <> 0) Or B Then Break;
        End
        Else Break;
      Until False;
    End
    Else If (K = 'CASE') Or (K = 'OTHERWISE') Then
    Begin
      If ScanTo('ENDCASE', L) = '' Then ;
    End
    Else If K = 'TEXT' Then
    Begin
      While FetchLine(L) Do
      Begin
        If CtlKw(L) = 'ENDTEXT' Then Break;
        OutLn(L);
      End;
    End
    Else If (K = 'RETURN') Then
    Begin
      If Pos('MAST', UpStr(S)) > 0 Then
        While NFrames > MaxI(Base + 1, 1) Do DoReturn;
      DoReturn;
    End
    Else If K = 'PROCEDURE' Then DoReturn
    Else If K = 'PARAMETERS' Then ParametersCmd(CtlCond(S))
    Else If (K = 'ENDIF') Or (K = 'ENDCASE') Or (K = 'ENDTEXT') Then ;
    If ErrNo <> 0 Then ProgError(S);
    If Interrupted Then Interrupted := False;
  End;
End;

{ ==================================================================== }
{ Partie 15 - Point d'invite et Assistant                              }
{ ==================================================================== }

{ lit une commande au point d'invite (historique, touches de fonction) }
Function ReadCommand(Var S : String) : Boolean;
Var K, HP, N : LongInt; T : String; Done : Boolean;
Begin
  ReadCommand := True;
  S := '';
  If LineMode Then
  Begin
    Write('. ');
    If Eof(Input) Then
    Begin
      Quit := True;
      ReadCommand := False;
      Exit;
    End;
    ReadLn(S);
    Exit;
  End;
  If ConX > 0 Then ConNL;
  ConPut('. ');
  StatMode := Tx('Commande', 'Command Line');
  If SetStatus Then DrawBottom('', Tx('Entrez une commande de Zero dBASE.', 'Enter a dBASE command.'));
  HP := NHist;
  Done := False;
  Repeat
    K := LineEdit(2, ConY, ScrW - 3, S, 254, AtNorm);
    Case K Of
      kEnter : Done := True;
      kUp :
        If HP > 0 Then
        Begin
          Dec(HP);
          S := Hist[HP];
        End;
      kDown :
        If HP < NHist - 1 Then
        Begin
          Inc(HP);
          S := Hist[HP];
        End
        Else
        Begin
          HP := NHist;
          S := '';
        End;
      kEsc : S := '';
      kF1 :
        Begin
          S := 'HELP';
          Done := True;
        End;
      kF2, kF3, kF4, kF5, kF6, kF7, kF8, kF9, kF10 :
        Begin
          N := (K Shr 8) - $3B;
          T := FKey[N];
          If (T <> '') And (T[Length(T)] = ';') Then
          Begin
            S := Copy(T, 1, Length(T) - 1);
            Done := True;
          End
          Else S := S + T;
        End;
    End;
  Until Done Or Quit;
  If Quit Then ReadCommand := False;
  PutS(2, ConY, PadR(Copy(S, 1, ScrW - 3), ScrW - 2), AtNorm);
  ConX := 2 + MinI(Length(S), ScrW - 3);
End;

{ execute une ligne tapee au point d'invite }
Procedure DoPromptLine(S : String);
Var C : Char; HW, HR : String;
Begin
  ErrNo := 0;
  Interrupted := False;
  CancelAll := False;
  If Trim(S) = '' Then Exit;
  AddHistory(S);
  If LineMode Then FreshLine := True
  Else
  Begin
    ConNL;
    FreshLine := True;
  End;
  ExecCommand(S);
  If ErrNo <> 0 Then
  Begin
    LastErr := ErrNo;
    LastErrMsg := ErrMsg;
    ShowError(S);
    ErrNo := 0;
    If SetHelp And Not TestMode And Not LineMode And (LastErr <> 0) Then
    Begin
      OutS(Tx('Voulez-vous de l''aide ? (O/N) ', 'Do you want some help? (Y/N) '));
      C := UpA(Chr(GetKey And 255));
      OutNL;
      If (C = 'Y') Or (C = 'O') Then
      Begin
        FirstWord(S, HW, HR);
        HelpCmd(HW);
      End;
    End;
  End;
  CancelAll := False;
  If Interrupted Then
  Begin
    Interrupted := False;
  End;
End;

Procedure SuspendLoop;
Var S : String;
Begin
  Inc(SuspendDepth);
  ResumeFlag := False;
  TalkLn(Tx('Programme suspendu (RESUME pour reprendre, CANCEL pour l''arr'#136'ter).', 'Do suspended (RESUME to continue, CANCEL to stop).'));
  Repeat
    If Not ReadCommand(S) Then Break;
    DoPromptLine(S);
    If InAssist Then ;
  Until Quit Or ResumeFlag Or CancelAll;
  ResumeFlag := False;
  Dec(SuspendDepth);
End;

{ ---- l'Assistant ---- }

Const
  AsMain : Array[0..7] Of String[12] = ('Set Up', 'Create', 'Update', 'Position', 'Retrieve', 'Organize', 'Modify', 'Tools');
  AsMainF : Array[0..7] Of String[12] = ('Ajustement', 'Cr'#130'er', 'Mise '#133' jour', 'Position', 'Demande', 'Organise', 'Modifie', 'Outils');
  AsCount : Array[0..7] Of LongInt = (9, 6, 11, 7, 8, 4, 6, 9);
  { libelles : menu * 11 + element }
  AsItem : Array[0..87] Of String[28] = (
    'Database file', '', 'Format for Screen', 'Query', '', 'Catalog', 'View', '', 'Quit dBASE', '', '',
    'Database file', 'Format', 'View', 'Query', 'Report', 'Label', '', '', '', '', '',
    'Append', '', 'Edit', 'Display', '', 'Browse', 'Replace', '', 'Delete', 'Recall', 'Pack',
    'Seek', '', 'Locate', 'Continue', '', 'Skip', 'Goto Record', '', '', '', '',
    'List', 'Display', 'Report', 'Label', '', 'Sum', 'Average', 'Count', '', '', '',
    'Index', 'Sort', '', 'Copy', '', '', '', '', '', '', '',
    'Database file', 'Format', 'View', 'Query', 'Report', 'Label', '', '', '', '', '',
    'Set drive', 'Copy file', 'Directory', 'Rename', 'Erase', 'List structure', '', 'Import', 'Export', '', '');
  AsItemF : Array[0..87] Of String[28] = (
    'Fichier de base de donn'#130'es', '', 'Format de l'''#130'cran', 'Requ'#136'te', '', 'Catalogue', 'Vue', '', 'Sortir de dBASE', '', '',
    'Fichier de base de donn'#130'es', 'Format', 'Vue', 'Requ'#136'te', 'Rapport', #144'tiquette', '', '', '', '', '',
    'Ajoute', '', 'Edite', 'Affiche', '', 'Navigue', 'Remplace', '', 'Efface', 'Rappel', 'Compacte',
    'Positionne', '', 'Emplacement', 'Continue', '', 'Saut', 'Aller '#133' l''enregistrement', '', '', '', '',
    'Liste', 'Affiche', 'Rapport', #144'tiquette', '', 'Somme', 'Moyenne', 'Compte', '', '', '',
    'Index', 'Tri', '', 'Copie', '', '', '', '', '', '', '',
    'Fichier de base de donn'#130'es', 'Format', 'Vue', 'Requ'#136'te', 'Rapport', #144'tiquette', '', '', '', '', '',
    'Fixe l''unit'#130' de disque', 'Copie le fichier', 'R'#130'pertoire', 'Renomme', 'Efface', 'Liste la structure', '', 'Importe', 'Exporte', '', '');

Var
  AsMn, AsIt : LongInt;
  AsCmd : String;              { commande montree sur la ligne d'action }
  AsX : Array[0..7] Of LongInt;

Function AsLabel(M, I : LongInt) : String;
Begin
  If Fr Then AsLabel := AsItemF[M * 11 + I] Else AsLabel := AsItem[M * 11 + I];
End;

Function AsMainLabel(M : LongInt) : String;
Begin
  If Fr Then AsMainLabel := AsMainF[M] Else AsMainLabel := AsMain[M];
End;

Function AsHelp(M, I : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case M Of
    0 : Case I Of
          0 : S := Tx('Choisir une base de donn'#130'es et ses index.', 'Select a database file and its index files.');
          2 : S := Tx('Choisir un '#130'cran de saisie (.FMT).', 'Select a format file for the screen.');
          3 : S := Tx('Choisir une requ'#136'te (.QRY) : filtre des enregistrements.', 'Select a query file.');
          5 : S := Tx('Choisir ou cr'#130'er un catalogue (.CAT).', 'Select or create a catalog file.');
          6 : S := Tx('Choisir une vue (.VUE) : fichiers, index et relations.', 'Select a view file.');
          8 : S := Tx('Fermer tous les fichiers et quitter Zero dBASE.', 'Close all files and exit.');
        End;
    1 : S := Tx('Cr'#130'er un nouveau fichier de ce type.', 'Create a new file of this type.');
    2 : Case I Of
          0 : S := Tx('Ajouter des enregistrements '#133' la fin de la base.', 'Add new records to the end of the database file.');
          2 : S := Tx('Modifier les enregistrements un par un.', 'Edit the contents of records.');
          3 : S := Tx('Afficher des enregistrements.', 'Display records.');
          5 : S := Tx('Parcourir et modifier les enregistrements en tableau.', 'View and edit records in a table.');
          6 : S := Tx('Remplacer le contenu d''un champ.', 'Replace the contents of a field.');
          8 : S := Tx('Marquer des enregistrements '#133' effacer.', 'Mark records for deletion.');
          9 : S := Tx('Retirer la marque d''effacement.', 'Unmark records marked for deletion.');
          10 : S := Tx('Retirer d'#130'finitivement les enregistrements marqu'#130's.', 'Permanently remove records marked for deletion.');
        End;
    3 : Case I Of
          0 : S := Tx('Chercher une cl'#130' dans l''index ma'#140'tre.', 'Find a key in the master index.');
          2 : S := Tx('Chercher le premier enregistrement qui v'#130'rifie une condition.', 'Find the first record that matches a condition.');
          3 : S := Tx('Chercher l''enregistrement suivant.', 'Find the next record that matches.');
          5 : S := Tx('Avancer ou reculer de n enregistrements.', 'Move forward or backward n records.');
          6 : S := Tx('Aller au premier, au dernier ou '#133' un enregistrement.', 'Go to the top, bottom or a record number.');
        End;
    4 : S := Tx('Extraire des informations de la base.', 'Retrieve information from the database.');
    5 : Case I Of
          0 : S := Tx('Cr'#130'er un index sur une expression.', 'Create an index file.');
          1 : S := Tx('Cr'#130'er une copie tri'#130'e de la base.', 'Create a sorted copy of the database.');
          3 : S := Tx('Copier la base dans un autre fichier.', 'Copy the database to another file.');
        End;
    6 : S := Tx('Modifier un fichier existant.', 'Modify an existing file.');
    7 : S := Tx('Utilitaires : fichiers et unit'#130's de disque.', 'Utilities: files and disk drives.');
  End;
  AsHelp := S;
End;

Procedure AsDrawBar(Open : Boolean);
Var K, X : LongInt; S : String; Wide : Boolean;
Begin
  FillR(0, 0, ScrW - 1, 0, ' ', $70);
  { les intitules francais sont plus longs : un seul espace entre eux, pour
    laisser la place de l'horloge }
  X := 0;
  For K := 0 To 7 Do X := X + Length(AsMainLabel(K)) + 2;
  Wide := X <= ScrW - 10;
  X := 0;
  For K := 0 To 7 Do
  Begin
    If Wide Then S := ' ' + AsMainLabel(K) + ' ' Else S := ' ' + AsMainLabel(K);
    AsX[K] := X;
    If K = AsMn Then PutS(X, 0, S, $07) Else PutS(X, 0, S, $70);
    X := X + Length(S);
  End;
  PutS(ScrW - 9, 0, TimeStr, $70);
End;

Procedure AsDrawAction;
Begin
  FillR(0, StatRow - 1, ScrW - 1, StatRow - 1, ' ', AtNorm);
  If AsCmd <> '' Then PutS(0, StatRow - 1, Copy(Tx('Commande : ', 'Command: ') + AsCmd, 1, 80), AtEnh);
End;

Procedure AsDrawBottom;
Begin
  StatMode := 'ASSIST';
  AsDrawAction;
  If SetStatus Then
    DrawBottom(Tx('D'#130'placer - '#24#25'.  Choisir - '#17#196#217'.  Autre menu - '#27#26'.  Aide - F1.  Sortie - '#144'chap.',
      'Move selection bar - '#24#25'. Select - '#17#196#217'. Leave menu - '#27#26'. Help - F1. Exit - Esc.'), AsHelp(AsMn, AsIt));
End;

{ boite du menu deroulant ; rend la largeur }
Procedure AsDrawMenu;
Var K, W, X, Y : LongInt; S : String;
Begin
  W := 0;
  For K := 0 To AsCount[AsMn] - 1 Do If Length(AsLabel(AsMn, K)) > W Then W := Length(AsLabel(AsMn, K));
  W := W + 3;
  X := AsX[AsMn];
  If X + W + 2 > 79 Then X := 79 - W - 2;
  FillR(X, 1, X + W + 1, AsCount[AsMn] + 2, ' ', AtNorm);
  Frame(X, 1, X + W + 1, AsCount[AsMn] + 2, True, AtNorm);
  For K := 0 To AsCount[AsMn] - 1 Do
  Begin
    Y := 2 + K;
    S := AsLabel(AsMn, K);
    If S = '' Then PutS(X + 1, Y, Rep(#196, W), AtNorm)
    Else If K = AsIt Then PutS(X + 1, Y, PadR(' ' + S, W), $70)
    Else PutS(X + 1, Y, PadR(' ' + S, W), AtNorm);
  End;
End;

Procedure AsClearWork;
Begin
  FillR(0, 1, ScrW - 1, StatRow - 2, ' ', AtNorm);
End;

{ execute la commande composee ; l'affichage reste visible jusqu'a une
  touche }
Procedure AsRun(Cmd : String);
Var Out : Boolean; K : LongInt; W, R : String;
Begin
  AsCmd := Cmd;
  AsDrawAction;
  AsClearWork;
  ConTop := 1;
  ConX := 0; ConY := 1; ConLines := 0;
  FreshLine := True;
  ErrNo := 0;
  Interrupted := False;
  AddHistory(Cmd);
  { pas d'horloge par-dessus BROWSE, EDIT, les editeurs... }
  ClockOn := False;
  ExecCommand(Cmd);
  ClockOn := True;
  DrawStatus;
  Out := (ConY > 1) Or (ConX > 0);
  If ErrNo <> 0 Then
  Begin
    MsgBox(ErrMsg);
    ErrNo := 0;
    Out := False;
  End;
  FirstWord(Cmd, W, R);
  If KwIs(W, 'EDIT') Or KwIs(W, 'BROWSE') Or KwIs(W, 'APPEND') Or KwIs(W, 'CREATE') Or KwIs(W, 'MODIFY') Then Out := False;
  If Out And Not Quit Then
  Begin
    SetMsg(Tx('Appuyez sur une touche pour continuer dans l''Assistant.', 'Press any key to continue work in ASSIST.'));
    K := GetKey;
  End;
  ConTop := 0;
  AsClearWork;
End;

{ portee, liste de champs, conditions : rend la commande ou '' }
Function AsOptions(Verb : String; Fields, Scope, Cond : Boolean; DefScope : String) : String;
Var K, J, LastJ : LongInt; Sc, Fl, Fo, Wh, S : String; Done : Boolean;
  Function Compose : String;
  Var T : String;
  Begin
    T := Verb;
    If Sc <> '' Then T := T + ' ' + Sc;
    If Fl <> '' Then T := T + ' ' + Fl;
    If Fo <> '' Then T := T + ' FOR ' + Fo;
    If Wh <> '' Then T := T + ' WHILE ' + Wh;
    Compose := T;
  End;
Begin
  AsOptions := '';
  Sc := DefScope; Fl := ''; Fo := ''; Wh := '';
  Done := False;
  Repeat
    AsCmd := Compose;
    AsDrawAction;
    LClear;
    LAdd(Tx('Ex'#130'cuter la commande', 'Execute the command'));
    If Scope Then LAdd(Tx('Pr'#130'ciser la port'#130'e', 'Specify scope'));
    If Fields Then LAdd(Tx('Construire une liste de champs', 'Construct a field list'));
    If Cond Then
    Begin
      LAdd(Tx('Construire une condition de recherche', 'Build a search condition'));
      LAdd(Tx('Construire une condition de port'#130'e', 'Build a scope condition'));
    End;
    K := ListBox(AsX[AsMn] + 10, 6, 40, NLItem, '', 0);
    If K < 0 Then Exit;
    S := LItem[K];
    If K = 0 Then
    Begin
      AsOptions := Compose;
      Done := True;
    End
    Else If S = Tx('Pr'#130'ciser la port'#130'e', 'Specify scope') Then
    Begin
      LClear;
      LAdd(Tx('Par d'#130'faut', 'Default'));
      LAdd('ALL');
      LAdd('NEXT');
      LAdd('RECORD');
      LAdd('REST');
      J := ListBox(AsX[AsMn] + 20, 8, 16, 5, '', 0);
      Case J Of
        0 : Sc := '';
        1 : Sc := 'ALL';
        4 : Sc := 'REST';
        2, 3 :
          Begin
            S := '';
            If AskLine(Tx('Entrez un nombre : ', 'Enter a numeric value: '), S, 8) And (Trim(S) <> '') Then
            Begin
              If J = 2 Then Sc := 'NEXT ' + Trim(S) Else Sc := 'RECORD ' + Trim(S);
            End;
          End;
      End;
    End
    Else If S = Tx('Construire une liste de champs', 'Construct a field list') Then
    Begin
      Fl := '';
      LastJ := 0;
      Repeat
        LClear;
        For J := 1 To Area[Cur].NF Do LAdd(PadR(Area[Cur].Fld[J].Name, 11) + Area[Cur].Fld[J].T + PadL(IStr(Area[Cur].Fld[J].Len), 4));
        AsCmd := Compose;
        AsDrawAction;
        SetMsg(Tx('Choisir un champ - Entr'#130'e.  Terminer - '#144'chap.', 'Select a field - Enter.  Finish - Esc.'));
        J := ListBox(AsX[AsMn] + 22, 6, 20, MinI(NLItem, 12), Tx('Champ', 'Field'), LastJ);
        If J >= 0 Then
        Begin
          { le champ suivant est propose ensuite }
          LastJ := J + 1;
          If LastJ >= NLItem Then LastJ := NLItem - 1;
          If Fl <> '' Then Fl := Fl + ', ';
          Fl := Fl + Trim(Copy(LItem[J], 1, 10));
        End;
      Until (J < 0) Or Quit;
    End
    Else If S = Tx('Construire une condition de recherche', 'Build a search condition') Then
    Begin
      If BuildCondition(S, Tx('Condition de recherche (FOR)', 'Search condition (FOR)')) Then Fo := S;
      ErrNo := 0;
    End
    Else If S = Tx('Construire une condition de port'#130'e', 'Build a scope condition') Then
    Begin
      If BuildCondition(S, Tx('Condition de port'#130'e (WHILE)', 'Scope condition (WHILE)')) Then Wh := S;
      ErrNo := 0;
    End;
  Until Done Or Quit;
End;

Function AsNeedDb : Boolean;
Begin
  AsNeedDb := Area[Cur].Used;
  If Not Area[Cur].Used Then MsgBox(Tx('Aucune base de donn'#130'es en usage : Ajustement, Fichier de base de donn'#130'es.', 'No database is in use. Use Set Up, Database file.'));
End;

Function AsPrinter : String;
Begin
  AsPrinter := '';
  If AskYN(MsgRow, Tx('Diriger la sortie vers l''imprimante ? (O/N) ', 'Direct the output to the printer? (Y/N) '), False) Then AsPrinter := ' TO PRINT';
End;

{ nom d'un nouveau fichier }
Function AsName(Prompt : String) : String;
Var S : String;
Begin
  S := '';
  If AskLine(Prompt, S, 64) Then AsName := Trim(S) Else AsName := '';
End;

Procedure AsDo;
Var S, T, U : String; K : LongInt;
Begin
  Case AsMn Of
    0 :
      Case AsIt Of
        0 :
          Begin
            S := PickFile('*.DBF', Tx('Base', 'Database'), False);
            If S = '' Then Exit;
            T := '';
            If AskYN(MsgRow, Tx('Le fichier est-il index'#130' ? (O/N) ', 'Is the file indexed? (Y/N) '), False) Then
              Repeat
                U := PickFile('*.NDX', 'Index', False);
                If U <> '' Then
                Begin
                  If T <> '' Then T := T + ', ';
                  T := T + U;
                  AsCmd := 'USE ' + S + ' INDEX ' + T;
                  AsDrawAction;
                End;
              Until (U = '') Or (Length(T) > 200);
            If T <> '' Then AsRun('USE ' + S + ' INDEX ' + T) Else AsRun('USE ' + S);
          End;
        2 : Begin S := PickFile('*.FMT', 'Format', False); If S <> '' Then AsRun('SET FORMAT TO ' + S); End;
        3 : Begin S := PickFile('*.QRY', Tx('Requ'#136'te', 'Query'), False); If S <> '' Then AsRun('SET FILTER TO FILE ' + S); End;
        5 : Begin S := PickFile('*.CAT', Tx('Catalogue', 'Catalog'), True); If S <> '' Then AsRun('SET CATALOG TO ' + S); End;
        6 : Begin S := PickFile('*.VUE', Tx('Vue', 'View'), False); If S <> '' Then AsRun('SET VIEW TO ' + S); End;
        8 : AsRun('QUIT');
      End;
    1 :
      Begin
        S := AsName(Tx('Nom du fichier : ', 'Enter the name of the file: '));
        If S = '' Then Exit;
        Case AsIt Of
          0 : AsRun('CREATE ' + S);
          1 : If AsNeedDb Then AsRun('CREATE SCREEN ' + S);
          2 : AsRun('CREATE VIEW ' + S);
          3 : If AsNeedDb Then AsRun('CREATE QUERY ' + S);
          4 : If AsNeedDb Then AsRun('CREATE REPORT ' + S);
          5 : If AsNeedDb Then AsRun('CREATE LABEL ' + S);
        End;
      End;
    2 :
      Begin
        If Not AsNeedDb Then Exit;
        Case AsIt Of
          0 : AsRun('APPEND');
          2 : AsRun('EDIT');
          3 : Begin S := AsOptions('DISPLAY', True, True, True, ''); If S <> '' Then AsRun(S); End;
          5 : AsRun('BROWSE');
          6 :
            Begin
              LClear;
              For K := 1 To Area[Cur].NF Do If Area[Cur].Fld[K].T <> 'M' Then LAdd(Area[Cur].Fld[K].Name);
              K := ListBox(AsX[AsMn] + 10, 6, 14, MinI(NLItem, 12), Tx('Champ', 'Field'), 0);
              If K < 0 Then Exit;
              T := LItem[K];
              U := '';
              If Not AskLine(Tx('Remplacer ', 'Replace ') + T + Tx(' par : ', ' WITH: '), U, 200) Or (Trim(U) = '') Then Exit;
              S := AsOptions('REPLACE ' + T + ' WITH ' + QuoteFor(T, U), False, True, True, '');
              If S <> '' Then AsRun(S);
            End;
          8 : Begin S := AsOptions('DELETE', False, True, True, ''); If S <> '' Then AsRun(S); End;
          9 : Begin S := AsOptions('RECALL', False, True, True, ''); If S <> '' Then AsRun(S); End;
          10 : AsRun('PACK');
        End;
      End;
    3 :
      Begin
        If Not AsNeedDb Then Exit;
        Case AsIt Of
          0 :
            Begin
              If MasterIdx(Cur) = 0 Then
              Begin
                MsgBox(Tx('La base de donn'#130'es n''est pas index'#130'e.', 'Database is not indexed.'));
                Exit;
              End;
              S := '';
              If Not AskLine(Tx('Entrez une expression : ', 'Enter an expression: '), S, 200) Or (Trim(S) = '') Then Exit;
              U := Trim(S);
              If (Ix[MasterIdx(Cur)].KeyType = 0) And Not (U[1] In ['"', '''', '[']) Then S := '"' + U + '"';
              AsRun('SEEK ' + S);
              If Not Area[Cur].Found Then MsgBox(Tx('Aucune correspondance.', 'No find.'));
            End;
          2 : Begin S := AsOptions('LOCATE', False, True, True, ''); If S <> '' Then AsRun(S); End;
          3 : AsRun('CONTINUE');
          5 :
            Begin
              S := '1';
              If AskLine(Tx('Nombre d''enregistrements : ', 'Enter a numeric value: '), S, 8) Then AsRun('SKIP ' + Trim(S));
            End;
          6 :
            Begin
              LClear;
              LAdd('TOP');
              LAdd('BOTTOM');
              LAdd('RECORD');
              K := ListBox(AsX[AsMn] + 10, 8, 12, 3, '', 0);
              Case K Of
                0 : AsRun('GOTO TOP');
                1 : AsRun('GOTO BOTTOM');
                2 :
                  Begin
                    S := '';
                    If AskLine(Tx('Num'#130'ro de l''enregistrement : ', 'Enter a numeric value: '), S, 8) And (Trim(S) <> '') Then AsRun('GOTO ' + Trim(S));
                  End;
              End;
            End;
        End;
      End;
    4 :
      Begin
        If Not AsNeedDb Then Exit;
        Case AsIt Of
          0 : Begin S := AsOptions('LIST', True, True, True, ''); If S <> '' Then AsRun(S + AsPrinter); End;
          1 : Begin S := AsOptions('DISPLAY', True, True, True, ''); If S <> '' Then AsRun(S); End;
          2 :
            Begin
              T := PickFile('*.FRM', Tx('Rapport', 'Report'), False);
              If T = '' Then Exit;
              S := AsOptions('REPORT FORM ' + T, False, True, True, '');
              If S <> '' Then AsRun(S + AsPrinter);
            End;
          3 :
            Begin
              T := PickFile('*.LBL', Tx(#144'tiquette', 'Label'), False);
              If T = '' Then Exit;
              S := AsOptions('LABEL FORM ' + T, False, True, True, '');
              If S <> '' Then AsRun(S + AsPrinter);
            End;
          5 : Begin S := AsOptions('SUM', True, True, True, ''); If S <> '' Then AsRun(S); End;
          6 : Begin S := AsOptions('AVERAGE', True, True, True, ''); If S <> '' Then AsRun(S); End;
          7 : Begin S := AsOptions('COUNT', False, True, True, ''); If S <> '' Then AsRun(S); End;
        End;
      End;
    5 :
      Begin
        If Not AsNeedDb Then Exit;
        Case AsIt Of
          0 :
            Begin
              S := '';
              If Not AskLine(Tx('Expression de la cl'#130' : ', 'Enter an index key expression: '), S, 200) Or (Trim(S) = '') Then Exit;
              T := AsName(Tx('Nom du fichier index : ', 'Enter the name of the index file: '));
              If T <> '' Then AsRun('INDEX ON ' + Trim(S) + ' TO ' + T);
            End;
          1 :
            Begin
              S := '';
              Repeat
                LClear;
                For K := 1 To Area[Cur].NF Do If Area[Cur].Fld[K].T <> 'M' Then LAdd(Area[Cur].Fld[K].Name);
                AsCmd := 'SORT ON ' + S;
                AsDrawAction;
                SetMsg(Tx('Choisir les champs du tri - Entr'#130'e.  Terminer - Echap.', 'Select sort fields - Enter.  Finish - Esc.'));
                K := ListBox(AsX[AsMn] + 4, 6, 14, MinI(NLItem, 12), Tx('Champ', 'Field'), 0);
                If K >= 0 Then
                Begin
                  If S <> '' Then S := S + ', ';
                  S := S + LItem[K];
                End;
              Until (K < 0) Or Quit;
              If S = '' Then Exit;
              T := AsName(Tx('Nom du fichier tri'#130' : ', 'Enter the name of the sorted file: '));
              If T <> '' Then AsRun('SORT ON ' + S + ' TO ' + T);
            End;
          3 :
            Begin
              T := AsName(Tx('Nom de la copie : ', 'Enter the name of the target file: '));
              If T = '' Then Exit;
              S := AsOptions('COPY TO ' + T, True, True, True, '');
              If S <> '' Then AsRun(S);
            End;
        End;
      End;
    6 :
      Case AsIt Of
        0 : If AsNeedDb Then AsRun('MODIFY STRUCTURE');
        1 : If AsNeedDb Then Begin S := PickFile('*.FMT', 'Format', True); If S <> '' Then AsRun('MODIFY SCREEN ' + S); End;
        2 : Begin S := PickFile('*.VUE', Tx('Vue', 'View'), True); If S <> '' Then AsRun('CREATE VIEW ' + S); End;
        3 : If AsNeedDb Then Begin S := PickFile('*.QRY', Tx('Requ'#136'te', 'Query'), True); If S <> '' Then AsRun('MODIFY QUERY ' + S); End;
        4 : If AsNeedDb Then Begin S := PickFile('*.FRM', Tx('Rapport', 'Report'), True); If S <> '' Then AsRun('MODIFY REPORT ' + S); End;
        5 : If AsNeedDb Then Begin S := PickFile('*.LBL', Tx(#144'tiquette', 'Label'), True); If S <> '' Then AsRun('MODIFY LABEL ' + S); End;
      End;
    7 :
      Case AsIt Of
        0 :
          Begin
            LClear;
            For K := 0 To 25 Do
              If DirExists(Chr(65 + K) + ':\') Then LAdd(Chr(65 + K) + ':');
            K := ListBox(AsX[AsMn] + 4, 4, 8, MinI(NLItem, 10), '', 0);
            If K >= 0 Then AsRun('SET DEFAULT TO ' + LItem[K]);
          End;
        1 :
          Begin
            S := PickFile('*.*', Tx('Source', 'Source'), False);
            If S = '' Then Exit;
            T := AsName(Tx('Copier vers : ', 'Enter the name of the target file: '));
            If T <> '' Then AsRun('COPY FILE ' + S + ' TO ' + T);
          End;
        2 :
          Begin
            LClear;
            LAdd('*.DBF  ' + Tx('Bases de donn'#130'es', 'Database files'));
            LAdd('*.NDX  Index');
            LAdd('*.PRG  ' + Tx('Programmes', 'Command files'));
            LAdd('*.FRM  ' + Tx('Rapports', 'Report forms'));
            LAdd('*.LBL  ' + Tx(#144'tiquettes', 'Label forms'));
            LAdd('*.FMT  ' + Tx('Ecrans', 'Format files'));
            LAdd('*.*    ' + Tx('Tous les fichiers', 'All files'));
            K := ListBox(AsX[AsMn] + 4, 6, 28, 7, '', 0);
            If K = 0 Then AsRun('DIR')
            Else If K > 0 Then AsRun('DIR ' + Trim(Copy(LItem[K], 1, 6)));
          End;
        3 :
          Begin
            S := PickFile('*.*', Tx('Renommer', 'Rename'), False);
            If S = '' Then Exit;
            T := AsName(Tx('Nouveau nom : ', 'Enter the new file name: '));
            If T <> '' Then AsRun('RENAME ' + S + ' TO ' + T);
          End;
        4 :
          Begin
            S := PickFile('*.*', Tx('Effacer', 'Erase'), False);
            If (S <> '') And AskYN(MsgRow, Tx('Effacer ', 'Erase ') + NameOf(S) + ' ? (' + Tx('O/N', 'Y/N') + ') ', False) Then AsRun('ERASE ' + S);
          End;
        5 : If AsNeedDb Then AsRun('LIST STRUCTURE' + AsPrinter);
        7 :
          Begin
            If Not AsNeedDb Then Exit;
            S := PickFile('*.TXT', Tx('Importer', 'Import'), False);
            If S <> '' Then AsRun('APPEND FROM ' + S + ' DELIMITED');
          End;
        8 :
          Begin
            If Not AsNeedDb Then Exit;
            T := AsName(Tx('Exporter vers (texte d'#130'limit'#130') : ', 'Export to (delimited text): '));
            If T <> '' Then AsRun('COPY TO ' + T + ' DELIMITED');
          End;
      End;
  End;
End;

Procedure RunAssistant;
Var K, X, J : LongInt; Done : Boolean; L : String;
Begin
  If InAssist Then Exit;
  InAssist := True;
  ClockOn := True;
  If AsMn < 0 Then AsMn := 0;
  AsIt := 0;
  Done := False;
  Repeat
    If Quit Then Break;
    FillR(0, 0, ScrW - 1, StatRow - 1, ' ', AtNorm);
    AsDrawBar(True);
    AsDrawMenu;
    AsDrawBottom;
    CurOn := False;
    K := GetKey;
    Case K Of
      kLeft : Begin AsMn := (AsMn + 7) Mod 8; AsIt := 0; End;
      kRight : Begin AsMn := (AsMn + 1) Mod 8; AsIt := 0; End;
      kUp :
        Repeat
          If AsIt > 0 Then Dec(AsIt) Else AsIt := AsCount[AsMn] - 1;
        Until AsLabel(AsMn, AsIt) <> '';
      kDown :
        Repeat
          If AsIt < AsCount[AsMn] - 1 Then Inc(AsIt) Else AsIt := 0;
        Until AsLabel(AsMn, AsIt) <> '';
      kHome : AsIt := 0;
      kEnd : Begin AsIt := AsCount[AsMn] - 1; End;
      kEnter :
        Begin
          AsCmd := '';
          AsDrawBar(False);
          AsDrawAction;
          AsDo;
          ErrNo := 0;
        End;
      kF1 : HelpCmd('ASSIST');
      kEsc : Done := True;
      kMouse :
        If MouY = 0 Then
        Begin
          For J := 0 To 7 Do If MouX >= AsX[J] Then X := J;
          AsMn := X;
          AsIt := 0;
        End
        Else
        Begin
          J := MouY - 2;
          If (J >= 0) And (J < AsCount[AsMn]) And (AsLabel(AsMn, J) <> '') And (MouX >= AsX[AsMn]) And (MouX < AsX[AsMn] + 32) Then
          Begin
            AsIt := J;
            QKey(kEnter);
          End;
        End;
    Else
      { premiere lettre d'un menu }
      If (K < 256) And (K > 32) Then
        For J := 0 To 7 Do
        Begin
          L := AsMainLabel(J);
          If UpA(L[1]) = UpA(Chr(K)) Then
          Begin
            AsMn := J;
            AsIt := 0;
          End;
        End;
    End;
  Until Done Or Quit;
  InAssist := False;
  FillR(0, 0, ScrW - 1, ScrH - 1, ' ', AtNorm);
  ConTop := 0;
  ConX := 0; ConY := 0;
  FreshLine := True;
End;

{ ==================================================================== }
{ Partie 16 - Horloge, INKEY(), exemples, essais, programme principal  }
{ ==================================================================== }

Var
  LastClock : String[10];

Procedure ClockTick;
Var T : String;
Begin
  If Not InAssist Or Not ClockOn Then Exit;
  T := TimeStr;
  If T <> LastClock Then
  Begin
    LastClock := T;
    PutS(ScrW - 9, 0, T, $70);
  End;
End;

Function KbdInkey : LongInt;
Var K : LongInt;
Begin
  KbdInkey := 0;
  If KeyWaiting(K) Then
  Begin
    LastKeyCode := K;
    KbdInkey := InkeyCode(K);
  End;
End;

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
  FillChar(Scr, SizeOf(Scr), 0);
  FillR(0, 0, ScrW - 1, ScrH - 1, ' ', AtNorm);
  Invalidate;
  ConTop := 0;
  ConX := 0; ConY := 0;
End;

Procedure InitDefaults;
Var K : LongInt;
Begin
  SetTalk := True; SetEcho := False; SetDeleted := False; SetExact := False;
  SetConfirm := False; SetBell := True; SetCentury := False; SetPrint := False;
  SetAlternate := False; SetConsole := True; SetEscape := True; SetHeading := True;
  SetMenu := True; SetSafety := True; SetStatus := True; SetUnique := False;
  SetIntensity := True; SetCarry := False; SetFixed := False; SetScoreboard := True;
  SetDelimiters := False; SetStep := False; SetDebug := False; SetHelp := True;
  SetDevPrint := False; SetDoHistory := True;
  SetDate := 0;
  If Fr Then SetDate := 3;
  SetDecimals := 2; SetMargin := 0; SetHistory := 20; SetMemoWidth := 50; SetTypeahead := 20;
  SetDefault := ''; SetPath := ''; SetPrinter := 'PRN'; SetAltFile := ''; SetProcFile := '';
  SetCatalog := '';
  SetDelimChars := '::';
  FKey[1] := 'assist;'; FKey[2] := 'list;'; FKey[3] := 'dir;'; FKey[4] := 'display structure;';
  FKey[5] := 'display status;'; FKey[6] := 'display memory;'; FKey[7] := 'display;';
  FKey[8] := 'append;'; FKey[9] := 'edit;'; FKey[10] := '';
  AtNorm := $07; AtEnh := $70; AtBorder := 0;
  Cur := 1;
  For K := 1 To MaxAreas + 2 Do
  Begin
    FillChar(Area[K], SizeOf(TArea), 0);
    Area[K].IPos := -1;
  End;
  For K := 1 To MaxIdx Do Ix[K].Used := False;
  NVars := 0;
  Level := 0;
  InsMode := True;
  Quit := False;
  FreshLine := True;
  FmtName := '';
  LastClock := '';
  AsMn := 0;
  StatMode := Tx('Commande', 'Command Line');
  StatInfo := '';
End;

{ ---- fichiers d'exemple (C:\DBASE) ---- }

{ ajoute un enregistrement : valeurs separees par | dans l'ordre des
  champs (dates AAAAMMJJ, logiques T/F) }
Procedure AddRow(A : LongInt; S : String);
Var K, P : LongInt; T : String; V : TVal; D : Double;
Begin
  AppendBlankRec(A);
  For K := 1 To Area[A].NF Do
  Begin
    P := Pos('|', S);
    If P = 0 Then P := Length(S) + 1;
    T := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    Case Area[A].Fld[K].T Of
      'N' :
        Begin
          If Not ParseNum(Trim(T), D) Then D := 0;
          ValN(V, D, 0, 0);
          SetFieldVal(A, K, V);
        End;
      'D' :
        Begin
          ValD(V, StoD(T));
          SetFieldVal(A, K, V);
        End;
      'L' :
        Begin
          ValL(V, T = 'T');
          SetFieldVal(A, K, V);
        End;
      'M' :
        If T <> '' Then
        Begin
          ValC(V, T);
          SetFieldVal(A, K, V);
        End;
    Else
      SetFieldRaw(A, K, T);
    End;
  End;
  FlushRec(A);
End;

Procedure AddF(N : String; T : Char; L, D : LongInt);
Begin
  Inc(NewNF);
  NewF[NewNF].Name := N;
  NewF[NewNF].T := T;
  NewF[NewNF].Len := L;
  NewF[NewNF].Dec := D;
End;

Function MakeDb(N : String) : Boolean;
Var T : String;
Begin
  MakeDb := False;
  If Not CreateDbfFile(N) Then Exit;
  T := OpenDbf(Cur, N, False);
  MakeDb := T = '';
End;

Procedure WriteText(N : String; Var L : Array Of String; Cnt : LongInt);
Var K : LongInt;
Begin
  TLClear;
  For K := 0 To Cnt - 1 Do TLAdd(L[K]);
  Dummy := Ord(TLSave(N));
  TLClear;
End;

Procedure WriteExamples(Dir : String);
Var D : String; L : Array[0..79] Of String; N : LongInt;
  Procedure Ad(S : String);
  Begin
    L[N] := S;
    Inc(N);
  End;
Begin
  D := AddSlash(Dir);
  SetDefault := Dir;
  SetTalk := False;
  SetSafety := False;
  Cur := 1;
  { clients, avec des memos }
  NewNF := 0;
  AddF('CODE', 'C', 6, 0); AddF('NOM', 'C', 20, 0); AddF('PRENOM', 'C', 15, 0);
  AddF('ADRESSE', 'C', 30, 0); AddF('VILLE', 'C', 20, 0); AddF('PROVINCE', 'C', 2, 0);
  AddF('CODEPOST', 'C', 7, 0); AddF('TELEPHONE', 'C', 14, 0); AddF('SOLDE', 'N', 10, 2);
  AddF('DEPUIS', 'D', 8, 0); AddF('ACTIF', 'L', 1, 0); AddF('NOTES', 'M', 10, 0);
  If MakeDb(D + 'CLIENTS.DBF') Then
  Begin
    AddRow(Cur, 'C00001|Beaulieu|Martine|125, rue des Ormes|Sherbrooke|QC|J1H 2B4|(819) 555-0134|1250.50|20190314|T|Cliente fid'#138'le depuis 2019. Pr'#130'f'#138're la livraison le matin.');
    AddRow(Cur, 'C00002|Fortier|Jacques|48, avenue du Parc|Qu'#130'bec|QC|G1R 3K2|(418) 555-0177|0|20200602|T|');
    AddRow(Cur, 'C00003|Ouellet|Sophie|2210, boulevard Laurier|Montr'#130'al|QC|H2J 1A5|(514) 555-0198|342.75|20180921|T|Demande une facture d'#130'taill'#130'e '#133' chaque commande.');
    AddRow(Cur, 'C00004|Gauthier|Daniel|9, chemin du Lac|Magog|QC|J1X 4R7|(819) 555-0145|89.99|20210110|T|');
    AddRow(Cur, 'C00005|Pelletier|Nathalie|77, rue Principale|Rimouski|QC|G5L 1C3|(418) 555-0112|2045.00|20170505|T|Grosse commande au printemps. Rappeler en mars.');
    AddRow(Cur, 'C00006|Lemieux|Fran'#135'ois|301, rue King Ouest|Sherbrooke|QC|J1H 1P9|(819) 555-0166|0|20220817|F|Compte ferm'#130' '#133' sa demande.');
    AddRow(Cur, 'C00007|Morin|Isabelle|15, rue Saint-Jean|Qu'#130'bec|QC|G1R 1N7|(418) 555-0101|512.30|20200229|T|');
    AddRow(Cur, 'C00008|Caron|Patrick|640, rue Sherbrooke Est|Montr'#130'al|QC|H2L 1K6|(514) 555-0154|1789.10|20160712|T|Paie toujours par ch'#138'que.');
    AddRow(Cur, 'C00009|Bergeron|Julie|33, rue des Pins|Granby|QC|J2G 5T1|(450) 555-0187|60.00|20230403|T|');
    AddRow(Cur, 'C00010|Gagn'#130'|Luc|1200, boulevard Talbot|Saguenay|QC|G7H 4B5|(418) 555-0123|930.45|20190930|T|');
    AddRow(Cur, 'C00011|Dub'#130'|Ren'#130'e|85, rue Wellington|Gatineau|QC|J8X 2J1|(819) 555-0190|0|20240115|T|Nouvelle cliente.');
    AddRow(Cur, 'C00012|Lapointe|Marc|402, avenue Royale|Qu'#130'bec|QC|G1E 1Y3|(418) 555-0138|275.00|20211108|T|');
    ExecCommand('INDEX ON UPPER(NOM+PRENOM) TO CLINOM');
    ExecCommand('INDEX ON CODE TO CLICODE');
    ExecCommand('INDEX ON VILLE TO CLIVILLE');
    ExecCommand('USE');
  End;
  { produits }
  NewNF := 0;
  AddF('CODE', 'C', 6, 0); AddF('DESCRIPT', 'C', 30, 0); AddF('CATEGORIE', 'C', 12, 0);
  AddF('PRIX', 'N', 9, 2); AddF('STOCK', 'N', 6, 0); AddF('MINIMUM', 'N', 6, 0);
  If MakeDb(D + 'PRODUITS.DBF') Then
  Begin
    AddRow(Cur, 'P10001|Papier blanc 500 feuilles|Papeterie|7.49|340|100');
    AddRow(Cur, 'P10002|Stylos bleus (12)|Papeterie|4.99|125|50');
    AddRow(Cur, 'P10003|Classeur 2 po|Papeterie|6.25|60|40');
    AddRow(Cur, 'P20001|Disquettes 3 1/2 (10)|Informatique|12.95|35|20');
    AddRow(Cur, 'P20002|Ruban pour imprimante|Informatique|18.50|12|15');
    AddRow(Cur, 'P20003|Souris|Informatique|24.99|18|10');
    AddRow(Cur, 'P30001|Chaise de bureau|Mobilier|149.00|5|3');
    AddRow(Cur, 'P30002|Lampe de bureau|Mobilier|39.95|9|5');
    ExecCommand('INDEX ON CODE TO PRODCODE');
    ExecCommand('USE');
  End;
  { factures (une ligne par produit) }
  NewNF := 0;
  AddF('NUMERO', 'N', 6, 0); AddF('CLIENT', 'C', 6, 0); AddF('DATE', 'D', 8, 0);
  AddF('PRODUIT', 'C', 6, 0); AddF('QUANTITE', 'N', 5, 0); AddF('PRIX', 'N', 9, 2);
  AddF('PAYEE', 'L', 1, 0);
  If MakeDb(D + 'FACTURES.DBF') Then
  Begin
    AddRow(Cur, '1001|C00001|20260105|P10001|10|7.49|T');
    AddRow(Cur, '1001|C00001|20260105|P10002|5|4.99|T');
    AddRow(Cur, '1002|C00003|20260112|P20003|2|24.99|T');
    AddRow(Cur, '1003|C00005|20260120|P30001|4|149.00|F');
    AddRow(Cur, '1003|C00005|20260120|P30002|4|39.95|F');
    AddRow(Cur, '1004|C00008|20260203|P20001|6|12.95|T');
    AddRow(Cur, '1005|C00001|20260214|P10003|12|6.25|F');
    AddRow(Cur, '1006|C00010|20260301|P20002|3|18.50|F');
    AddRow(Cur, '1007|C00007|20260310|P10001|20|7.49|T');
    AddRow(Cur, '1008|C00003|20260318|P10002|10|4.99|F');
    ExecCommand('INDEX ON CLIENT TO FACCLI');
    ExecCommand('USE');
  End;
  { rapport des soldes, groupe par ville }
  RpClear;
  RpTitle := 'Soldes des clients;par ville';
  RpGrp := 'VILLE';
  RpGrpHdr := 'Ville :';
  RpLM := 2;
  RpNCol := 4;
  RpCol[1].Expr := 'CODE'; RpCol[1].Hdr := 'Code'; RpCol[1].Width := 6;
  RpCol[2].Expr := 'TRIM(PRENOM)+" "+NOM'; RpCol[2].Hdr := 'Client'; RpCol[2].Width := 30;
  RpCol[3].Expr := 'TELEPHONE'; RpCol[3].Hdr := 'T'#130'l'#130'phone'; RpCol[3].Width := 14;
  RpCol[4].Expr := 'SOLDE'; RpCol[4].Hdr := 'Solde'; RpCol[4].Width := 10; RpCol[4].Dec := 2; RpCol[4].Tot := True;
  Dummy := Ord(SaveFrm(D + 'CLIENTS.FRM'));
  { rapport des factures par client }
  RpClear;
  RpTitle := 'Factures par client';
  RpGrp := 'CLIENT';
  RpGrpHdr := 'Client :';
  RpLM := 2;
  RpNCol := 5;
  RpCol[1].Expr := 'NUMERO'; RpCol[1].Hdr := 'Facture'; RpCol[1].Width := 7;
  RpCol[2].Expr := 'DATE'; RpCol[2].Hdr := 'Date'; RpCol[2].Width := 8;
  RpCol[3].Expr := 'PRODUIT'; RpCol[3].Hdr := 'Produit'; RpCol[3].Width := 7;
  RpCol[4].Expr := 'QUANTITE'; RpCol[4].Hdr := 'Qt'#130; RpCol[4].Width := 5; RpCol[4].Tot := True;
  RpCol[5].Expr := 'QUANTITE*PRIX'; RpCol[5].Hdr := 'Montant'; RpCol[5].Width := 10; RpCol[5].Dec := 2; RpCol[5].Tot := True;
  Dummy := Ord(SaveFrm(D + 'FACTURES.FRM'));
  { etiquettes }
  LbClear;
  LbRemark := 'Clients - 3 1/2 x 15/16 par 2';
  LbAcross := 2; LbSpaces := 4; LbW := 35;
  LbLine[1] := 'TRIM(PRENOM), NOM';
  LbLine[2] := 'ADRESSE';
  LbLine[3] := 'TRIM(VILLE)+",", PROVINCE';
  LbLine[4] := 'CODEPOST';
  Dummy := Ord(SaveLbl(D + 'CLIENTS.LBL'));
  { ecran de saisie }
  N := 0;
  Ad('@ 1, 8 TO 17, 71 DOUBLE');
  Ad('@ 2, 30 SAY "Fiche du client"');
  Ad('@ 4, 12 SAY "Code        " GET CODE PICTURE "!!!!!!"');
  Ad('@ 5, 12 SAY "Nom         " GET NOM');
  Ad('@ 6, 12 SAY "Pr'#130'nom      " GET PRENOM');
  Ad('@ 7, 12 SAY "Adresse     " GET ADRESSE');
  Ad('@ 8, 12 SAY "Ville       " GET VILLE');
  Ad('@ 9, 12 SAY "Province    " GET PROVINCE PICTURE "!!"');
  Ad('@ 10, 12 SAY "Code postal " GET CODEPOST PICTURE "!9! 9!9"');
  Ad('@ 11, 12 SAY "T'#130'l'#130'phone   " GET TELEPHONE');
  Ad('@ 12, 12 SAY "Solde       " GET SOLDE');
  Ad('@ 13, 12 SAY "Client depuis" GET DEPUIS');
  Ad('@ 14, 12 SAY "Actif (O/N) " GET ACTIF');
  Ad('@ 15, 12 SAY "Notes       " GET NOTES');
  WriteText(D + 'CLIENTS.FMT', L, N);
  { programmes }
  N := 0;
  Ad('* MENU.PRG - menu de l''application Clients et factures (exemple)');
  Ad('* Lancement : DO MENU');
  Ad('SET TALK OFF');
  Ad('SET PROCEDURE TO OUTILS');
  Ad('DO WHILE .T.');
  Ad('   CLEAR');
  Ad('   @ 1, 18 TO 3, 61 DOUBLE');
  Ad('   @ 2, 23 SAY "Zero dBASE - Clients et factures"');
  Ad('   @ 5, 24 SAY "1. Liste des clients"');
  Ad('   @ 6, 24 SAY "2. Ajouter un client"');
  Ad('   @ 7, 24 SAY "3. Fiche d''un client"');
  Ad('   @ 8, 24 SAY "4. Facture d''un client"');
  Ad('   @ 9, 24 SAY "5. Rapport des soldes"');
  Ad('   @ 10, 24 SAY "6. '#144'tiquettes"');
  Ad('   @ 11, 24 SAY "0. Quitter"');
  Ad('   choix = " "');
  Ad('   @ 13, 24 SAY "Votre choix :" GET choix PICTURE "9"');
  Ad('   READ');
  Ad('   DO CASE');
  Ad('      CASE choix = "1"');
  Ad('         USE CLIENTS INDEX CLINOM');
  Ad('         CLEAR');
  Ad('         LIST OFF CODE, NOM, PRENOM, VILLE, SOLDE');
  Ad('         WAIT');
  Ad('      CASE choix = "2"');
  Ad('         USE CLIENTS INDEX CLINOM, CLICODE, CLIVILLE');
  Ad('         SET FORMAT TO CLIENTS');
  Ad('         APPEND');
  Ad('         CLOSE FORMAT');
  Ad('      CASE choix = "3"');
  Ad('         USE CLIENTS INDEX CLICODE, CLINOM, CLIVILLE');
  Ad('         mCode = SPACE(6)');
  Ad('         CLEAR');
  Ad('         @ 5, 10 SAY "Code du client :" GET mCode PICTURE "!!!!!!"');
  Ad('         READ');
  Ad('         SEEK mCode');
  Ad('         IF FOUND()');
  Ad('            SET FORMAT TO CLIENTS');
  Ad('            EDIT');
  Ad('            CLOSE FORMAT');
  Ad('         ELSE');
  Ad('            @ 7, 10 SAY "Client inconnu : " + mCode');
  Ad('            WAIT');
  Ad('         ENDIF');
  Ad('      CASE choix = "4"');
  Ad('         DO FACTURE');
  Ad('      CASE choix = "5"');
  Ad('         USE CLIENTS INDEX CLIVILLE');
  Ad('         CLEAR');
  Ad('         REPORT FORM CLIENTS');
  Ad('         WAIT');
  Ad('      CASE choix = "6"');
  Ad('         USE CLIENTS INDEX CLINOM');
  Ad('         CLEAR');
  Ad('         LABEL FORM CLIENTS FOR ACTIF');
  Ad('         WAIT');
  Ad('      CASE choix = "0"');
  Ad('         EXIT');
  Ad('   ENDCASE');
  Ad('ENDDO');
  Ad('CLOSE DATABASES');
  Ad('CLEAR');
  Ad('SET TALK ON');
  Ad('RETURN');
  WriteText(D + 'MENU.PRG', L, N);
  N := 0;
  Ad('* FACTURE.PRG - facture d''un client : lignes, taxes et total (exemple)');
  Ad('SET TALK OFF');
  Ad('SET PROCEDURE TO OUTILS');
  Ad('PARAMETERS pCode');
  Ad('SELECT 1');
  Ad('USE CLIENTS INDEX CLICODE');
  Ad('SELECT 2');
  Ad('USE PRODUITS INDEX PRODCODE');
  Ad('SELECT 3');
  Ad('USE FACTURES INDEX FACCLI');
  Ad('SET RELATION TO PRODUIT INTO PRODUITS');
  Ad('SELECT 1');
  Ad('IF TYPE("pCode") = "C"');
  Ad('   mCode = pCode');
  Ad('ELSE');
  Ad('   mCode = "C00001"');
  Ad('   CLEAR');
  Ad('   @ 3, 5 SAY "Code du client :" GET mCode PICTURE "!!!!!!"');
  Ad('   READ');
  Ad('ENDIF');
  Ad('SEEK mCode');
  Ad('IF .NOT. FOUND()');
  Ad('   ? "Client inconnu : " + mCode');
  Ad('   RETURN');
  Ad('ENDIF');
  Ad('CLEAR');
  Ad('? "Facture de " + TRIM(PRENOM) + " " + TRIM(NOM)');
  Ad('? TRIM(ADRESSE) + ", " + TRIM(VILLE) + " (" + PROVINCE + ") " + CODEPOST');
  Ad('DO Ligne WITH "=", 70');
  Ad('STORE 0 TO mSous, mTps, mTvq, mTotal, nLignes');
  Ad('SELECT 3');
  Ad('SEEK mCode');
  Ad('DO WHILE CLIENT = mCode .AND. .NOT. EOF()');
  Ad('   mMontant = QUANTITE * PRIX');
  Ad('   ? STR(NUMERO, 6), DTOC(DATE), PRODUITS->DESCRIPT, STR(QUANTITE, 4), STR(mMontant, 10, 2)');
  Ad('   mSous = mSous + mMontant');
  Ad('   nLignes = nLignes + 1');
  Ad('   SKIP');
  Ad('ENDDO');
  Ad('DO Ligne WITH "-", 70');
  Ad('DO Taxes WITH mSous, mTps, mTvq, mTotal');
  Ad('? SPACE(40) + "Sous-total  " + STR(mSous, 10, 2)');
  Ad('? SPACE(40) + "TPS (5 %)   " + STR(mTps, 10, 2)');
  Ad('? SPACE(40) + "TVQ         " + STR(mTvq, 10, 2)');
  Ad('? SPACE(40) + "Total       " + STR(mTotal, 10, 2)');
  Ad('?');
  Ad('? LTRIM(STR(nLignes)) + " ligne(s)."');
  Ad('IF TYPE("pCode") <> "C"');
  Ad('   WAIT');
  Ad('ENDIF');
  Ad('CLOSE DATABASES');
  Ad('SET TALK ON');
  Ad('RETURN');
  WriteText(D + 'FACTURE.PRG', L, N);
  N := 0;
  Ad('* OUTILS.PRG - procedures communes (SET PROCEDURE TO OUTILS)');
  Ad('PROCEDURE Taxes');
  Ad('PARAMETERS pSous, pTps, pTvq, pTotal');
  Ad('pTps = ROUND(pSous * 0.05, 2)');
  Ad('pTvq = ROUND(pSous * 0.09975, 2)');
  Ad('pTotal = pSous + pTps + pTvq');
  Ad('RETURN');
  Ad('');
  Ad('PROCEDURE Ligne');
  Ad('PARAMETERS pCar, pLong');
  Ad('? REPLICATE(pCar, pLong)');
  Ad('RETURN');
  WriteText(D + 'OUTILS.PRG', L, N);
  N := 0;
  Ad('* BONJOUR.PRG - premier programme : variables, boucle, dates');
  Ad('SET TALK OFF');
  Ad('CLEAR');
  Ad('? "Bonjour ! Nous sommes le " + CDOW(DATE()) + " " + DTOC(DATE())');
  Ad('?');
  Ad('i = 1');
  Ad('DO WHILE i <= 5');
  Ad('   ? STR(i, 2) + "  " + REPLICATE("*", i * 2)');
  Ad('   i = i + 1');
  Ad('ENDDO');
  Ad('?');
  Ad('USE CLIENTS');
  Ad('COUNT FOR ACTIF TO nActifs');
  Ad('SUM SOLDE TO nTotal');
  Ad('? "Clients actifs :", nActifs');
  Ad('? "Total des soldes :", nTotal');
  Ad('USE');
  Ad('SET TALK ON');
  Ad('RETURN');
  WriteText(D + 'BONJOUR.PRG', L, N);
  { requete et vue }
  N := 0;
  Ad('* Zero dBASE - requ'#136'te sur CLIENTS.DBF');
  Ad('SET FILTER TO SOLDE > 500 .AND. ACTIF');
  WriteText(D + 'GROSSOLD.QRY', L, N);
  N := 0;
  Ad('* Zero dBASE - vue');
  Ad('CLOSE DATABASES');
  Ad('SELECT 2');
  Ad('USE PRODUITS INDEX PRODCODE');
  Ad('SELECT 1');
  Ad('USE FACTURES INDEX FACCLI');
  Ad('SET RELATION TO PRODUIT INTO PRODUITS');
  WriteText(D + 'VENTES.VUE', L, N);
  SetDefault := '';
  SetTalk := True;
  SetSafety := True;
End;

{ ---- essais (/TEST) ---- }

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('OK     ' + Name);
  End
  Else
  Begin
    Inc(TestBad);
    Log('ECHEC  ' + Name + ' : ' + Info);
  End;
End;

Function EvS(E : String) : String;
Var V : TVal;
Begin
  ErrNo := 0;
  Eval(E, V);
  If ErrNo <> 0 Then
  Begin
    EvS := '#ERR ' + ErrMsg;
    ErrNo := 0;
    Exit;
  End;
  EvS := ShowVal(V);
End;

Procedure CheckEv(E, Want : String);
Var R : String;
Begin
  R := EvS(E);
  Check(E, R = Want, '"' + R + '" au lieu de "' + Want + '"');
End;

Procedure Cmd(S : String);
Begin
  ErrNo := 0;
  ExecCommand(S);
  If ErrNo <> 0 Then
  Begin
    Log('       ' + S + ' -> erreur ' + IStr(ErrNo) + ' : ' + ErrMsg);
    Inc(TestBad);
    ErrNo := 0;
  End;
End;

Function Crc32File(N : String) : LongInt;
Var F : File; B : Array[0..1023] Of Byte; Got, K, J : LongInt; C : LongInt;
Begin
  C := -1;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then
  Begin
    Crc32File := 0;
    Exit;
  End;
  Repeat
    BlockRead(F, B, SizeOf(B), Got);
    For K := 0 To Got - 1 Do
    Begin
      C := C Xor B[K];
      For J := 1 To 8 Do
        If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
    End;
  Until Got = 0;
  Close(F);
  Crc32File := Not C;
End;

Function HexL(V : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + H[((V Shr (K * 4)) And 15) + 1];
  HexL := S;
End;

Function CapHas(T : String) : Boolean;
Var K : LongInt;
Begin
  CapHas := False;
  For K := 0 To NCap Do
    If Pos(T, CapLine(K)) > 0 Then
    Begin
      CapHas := True;
      Exit;
    End;
End;

Procedure RunTests(Dir : String);
Var D, S : String; K, N, Bad0 : LongInt; V : TVal; Ok : Boolean; L : Array[0..79] Of String;
Begin
  D := AddSlash(Dir);
  Log('Zero dBASE ' + Version + ' - essais automatiques dans ' + Dir);
  SetDefault := Dir;
  SetTalk := False;
  SetSafety := False;
  Fr := True;
  SetDate := 3;
  { 1. creation }
  NewNF := 0;
  AddF('NOM', 'C', 20, 0); AddF('VILLE', 'C', 15, 0); AddF('SOLDE', 'N', 10, 2);
  AddF('NAISS', 'D', 8, 0); AddF('ACTIF', 'L', 1, 0); AddF('NOTES', 'M', 10, 0);
  Dummy := Ord(EraseFile(D + 'ESSAI.DBF'));
  Dummy := Ord(EraseFile(D + 'ESSAI.DBT'));
  Check('creation de ESSAI.DBF (CREATE)', CreateDbfFile(D + 'ESSAI.DBF') And FileExists(D + 'ESSAI.DBT'), 'fichier non cree');
  Cmd('USE ESSAI');
  Check('USE ESSAI', Area[Cur].Used And (Area[Cur].NF = 6) And (Area[Cur].RecCount = 0), 'NF=' + IStr(Area[Cur].NF));
  { 2. ajout et remplacement }
  Cmd('APPEND BLANK');
  Cmd('REPLACE NOM WITH "Tremblay", VILLE WITH "Montreal", SOLDE WITH 1250.5, NAISS WITH CTOD("14/03/1970"), ACTIF WITH .T.');
  Cmd('REPLACE NOTES WITH "Premier client de l''essai."');
  Cmd('APPEND BLANK');
  Cmd('REPLACE NOM WITH "Gagnon", VILLE WITH "Quebec", SOLDE WITH 80, NAISS WITH CTOD("02/11/1985"), ACTIF WITH .F.');
  Cmd('APPEND BLANK');
  Cmd('REPLACE NOM WITH "Roy", VILLE WITH "Montreal", SOLDE WITH 342.75, ACTIF WITH .T.');
  Cmd('APPEND BLANK');
  Cmd('REPLACE NOM WITH "Bouchard", VILLE WITH "Sherbrooke", SOLDE WITH 0, ACTIF WITH .T.');
  Cmd('APPEND BLANK');
  Cmd('REPLACE NOM WITH "Cote", VILLE WITH "Quebec", SOLDE WITH 2045, ACTIF WITH .T.');
  CheckEv('RECCOUNT()', '         5');
  CheckEv('RECNO()', '         5');
  Cmd('GO 1');
  CheckEv('TRIM(NOM) + "/" + TRIM(VILLE)', 'Tremblay/Montreal');
  CheckEv('SOLDE', '   1250.50');
  CheckEv('DTOC(NAISS)', '14/03/70');
  CheckEv('NOTES', 'Premier client de l''essai.');
  { 3. index et SEEK }
  Cmd('INDEX ON UPPER(NOM) TO ESSNOM');
  Cmd('SEEK "ROY"');
  CheckEv('FOUND()', '.T.');
  CheckEv('TRIM(NOM)', 'Roy');
  Cmd('SEEK "GA"');
  CheckEv('TRIM(NOM)', 'Gagnon');
  Cmd('SEEK "ZZZ"');
  CheckEv('FOUND() .OR. .NOT. EOF()', '.F.');
  Cmd('GO TOP');
  CheckEv('TRIM(NOM)', 'Bouchard');
  Cmd('SKIP');
  CheckEv('TRIM(NOM)', 'Cote');
  Cmd('GO BOTTOM');
  CheckEv('TRIM(NOM)', 'Tremblay');
  Cmd('INDEX ON SOLDE TO ESSSOL');
  Cmd('GO TOP');
  CheckEv('TRIM(NOM)', 'Bouchard');
  Cmd('GO BOTTOM');
  CheckEv('TRIM(NOM)', 'Cote');
  Cmd('SEEK 342.75');
  CheckEv('TRIM(NOM)', 'Roy');
  { 4. index relus du disque }
  Cmd('USE ESSAI INDEX ESSNOM, ESSSOL');
  CheckEv('"ESSNOM.NDX" $ NDX(1)', '.T.');
  Cmd('SEEK "TREMBLAY"');
  CheckEv('RECNO()', '         1');
  Cmd('SET ORDER TO 2');
  Cmd('SEEK 80');
  CheckEv('TRIM(NOM)', 'Gagnon');
  Cmd('SET ORDER TO 1');
  { mise a jour d'une cle : l'index suit }
  Cmd('SEEK "ROY"');
  Cmd('REPLACE NOM WITH "Lavoie"');
  Cmd('SEEK "LAVOIE"');
  CheckEv('FOUND()', '.T.');
  Cmd('SEEK "ROY"');
  CheckEv('FOUND()', '.F.');
  { 5. COUNT, SUM, AVERAGE, LOCATE }
  Cmd('COUNT FOR SOLDE > 100 TO nb');
  CheckEv('nb', '         3');
  Cmd('SUM SOLDE TO tot');
  CheckEv('tot', '   3718.25');
  Cmd('AVERAGE SOLDE TO moy FOR ACTIF');
  CheckEv('moy', '    909.56');
  Cmd('SET ORDER TO 0');
  Cmd('LOCATE FOR VILLE = "Quebec"');
  CheckEv('RECNO()', '         2');
  Cmd('CONTINUE');
  CheckEv('RECNO()', '         5');
  Cmd('CONTINUE');
  CheckEv('EOF()', '.T.');
  Cmd('SET ORDER TO 1');
  { 6. LIST capture }
  CapReset;
  CapOn := True;
  SetConsole := False;
  Cmd('LIST NOM, SOLDE FOR SOLDE > 1000');
  CapOn := False;
  SetConsole := True;
  Check('LIST ... FOR', CapHas('Tremblay') And CapHas('Cote') And Not CapHas('Gagnon'), CapLine(0) + ' / ' + CapLine(1));
  { 7. DELETE, PACK, RECALL }
  Cmd('DELETE FOR VILLE = "Sherbrooke"');
  Cmd('GO 4');
  CheckEv('DELETED()', '.T.');
  Cmd('RECALL ALL');
  CheckEv('DELETED()', '.F.');
  Cmd('DELETE FOR VILLE = "Sherbrooke"');
  Cmd('PACK');
  CheckEv('RECCOUNT()', '         4');
  Cmd('SEEK "BOUCHARD"');
  CheckEv('FOUND()', '.F.');
  Cmd('SEEK "COTE"');
  CheckEv('FOUND()', '.T.');
  Cmd('GO 1');
  CheckEv('NOTES', 'Premier client de l''essai.');
  { 8. rapport }
  RpClear;
  RpTitle := 'Rapport d''essai';
  RpGrp := 'VILLE';
  RpGrpHdr := 'Ville';
  RpNCol := 2;
  RpCol[1].Expr := 'NOM'; RpCol[1].Hdr := 'Nom'; RpCol[1].Width := 20;
  RpCol[2].Expr := 'SOLDE'; RpCol[2].Hdr := 'Solde'; RpCol[2].Width := 10; RpCol[2].Dec := 2; RpCol[2].Tot := True;
  Check('ecriture de ESSAI.FRM', SaveFrm(D + 'ESSAI.FRM'), '');
  RpClear;
  Ok := LoadFrm(D + 'ESSAI.FRM');
  Check('relecture de ESSAI.FRM', Ok And (RpNCol = 2) And (RpCol[2].Expr = 'SOLDE') And RpCol[2].Tot And (RpGrp = 'VILLE'), IStr(RpNCol));
  Cmd('INDEX ON VILLE TO ESSVIL');
  CapReset;
  CapOn := True;
  SetConsole := False;
  Cmd('REPORT FORM ESSAI');
  CapOn := False;
  SetConsole := True;
  Check('REPORT FORM (titre)', CapHas('Rapport d''essai'), CapLine(3));
  Check('REPORT FORM (total 3718.25)', CapHas('3718.25'), CapLine(NCap - 1));
  Check('REPORT FORM (sous-total Quebec 2125.00)', CapHas('2125.00'), '');
  { 9. etiquettes }
  LbClear;
  LbLine[1] := 'NOM';
  LbLine[2] := 'TRIM(VILLE)+",", "QC"';
  LbAcross := 2;
  Check('ecriture de ESSAI.LBL', SaveLbl(D + 'ESSAI.LBL'), '');
  CapReset;
  CapOn := True;
  SetConsole := False;
  Cmd('LABEL FORM ESSAI');
  CapOn := False;
  SetConsole := True;
  Check('LABEL FORM', CapHas('Montreal, QC') And CapHas('Lavoie'), CapLine(0));
  { 10. programme }
  N := 0;
  L[N] := '* essai'; Inc(N);
  L[N] := 'PARAMETERS a, b'; Inc(N);
  L[N] := 'PRIVATE i'; Inc(N);
  L[N] := 's = 0'; Inc(N);
  L[N] := 'i = 1'; Inc(N);
  L[N] := 'DO WHILE i <= a'; Inc(N);
  L[N] := '   IF MOD(i, 2) = 0'; Inc(N);
  L[N] := '      s = s + i'; Inc(N);
  L[N] := '   ELSE'; Inc(N);
  L[N] := '      IF i = 7'; Inc(N);
  L[N] := '         i = i + 1'; Inc(N);
  L[N] := '         LOOP'; Inc(N);
  L[N] := '      ENDIF'; Inc(N);
  L[N] := '   ENDIF'; Inc(N);
  L[N] := '   IF i > 9'; Inc(N);
  L[N] := '      EXIT'; Inc(N);
  L[N] := '   ENDIF'; Inc(N);
  L[N] := '   i = i + 1'; Inc(N);
  L[N] := 'ENDDO'; Inc(N);
  L[N] := 'DO CASE'; Inc(N);
  L[N] := '   CASE s < 10'; Inc(N);
  L[N] := '      c = "petit"'; Inc(N);
  L[N] := '   CASE s < 100'; Inc(N);
  L[N] := '      c = "moyen"'; Inc(N);
  L[N] := '   OTHERWISE'; Inc(N);
  L[N] := '      c = "grand"'; Inc(N);
  L[N] := 'ENDCASE'; Inc(N);
  L[N] := 'DO Double WITH s'; Inc(N);
  L[N] := 'b = s'; Inc(N);
  L[N] := 'PUBLIC pub'; Inc(N);
  L[N] := 'pub = c + "!"'; Inc(N);
  L[N] := 'RETURN'; Inc(N);
  L[N] := 'PROCEDURE Double'; Inc(N);
  L[N] := 'PARAMETERS x'; Inc(N);
  L[N] := 'x = x * 2'; Inc(N);
  L[N] := 'RETURN'; Inc(N);
  WriteText(D + 'ESSAI.PRG', L, N);
  Cmd('res = 0');
  Cmd('i = 99');
  Cmd('DO ESSAI WITH 12, res');
  { pairs de 2 a 10 : 2+4+6+8+10 = 30 ; double : 60 }
  CheckEv('res', '        60');
  CheckEv('i', '        99');
  CheckEv('pub', 'moyen!');
  CheckEv('TYPE("s")', 'U');
  { 11. fonctions }
  CheckEv('STR(3.14159, 6, 2)', '  3.14');
  CheckEv('SUBSTR("Zero dBASE", 6, 5)', 'dBASE');
  CheckEv('UPPER("abc") + LOWER("DEF")', 'ABCdef');
  CheckEv('AT("BA", "dBASE")', '         2');
  CheckEv('LEN(TRIM("abc   "))', '         3');
  CheckEv('ROUND(2.345, 2)', '      2.35');
  CheckEv('INT(-7.8)', '        -7');
  CheckEv('MOD(17, 5)', '         2');
  CheckEv('VAL("12.5") * 2', '     25.00');
  CheckEv('IIF(1 > 2, "oui", "non")', 'non');
  CheckEv('"BA" $ "dBASE"', '.T.');
  CheckEv('DTOC(CTOD("25/12/2026") + 7)', '01/01/27');
  CheckEv('DTOS(CTOD("29/02/2024"))', '20240229');
  CheckEv('CDOW(CTOD("01/01/2026"))', 'Jeudi');
  CheckEv('CMONTH(CTOD("15/08/2026"))', 'Ao'#150't');
  CheckEv('TRANSFORM(1234.5, "9,999.99")', '1,234.50');
  CheckEv('TRANSFORM("abc", "@!")', 'ABC');
  CheckEv('REPLICATE("-", 3) + SPACE(2) + "x"', '---  x');
  CheckEv('STUFF("abcdef", 2, 3, "XY")', 'aXYef');
  CheckEv('LTRIM(STR(RECCOUNT()))', '4');
  CheckEv('ASC("A") + LEN(CHR(66))', '        66');
  CheckEv('MAX(3, 9) - MIN(3, 9)', '         6');
  CheckEv('SQRT(16)', '      4.00');
  CheckEv('10 / 4', '      2.50');
  CheckEv('2 ** 10', '   1024.00');
  CheckEv('"abc" = "ab"', '.T.');
  Cmd('SET EXACT ON');
  CheckEv('"abc" = "ab"', '.F.');
  Cmd('SET EXACT OFF');
  CheckEv('TYPE("SOLDE")', 'N');
  CheckEv('.NOT. .T. .OR. 1 = 1 .AND. "a" < "b"', '.T.');
  Cmd('GO 1');
  Cmd('STORE "NOM" TO champ');
  CheckEv('TRIM(&champ)', 'Tremblay');
  { 12. SAVE / RESTORE }
  Cmd('STORE 42 TO m1');
  Cmd('STORE "texte" TO m2');
  Cmd('STORE CTOD("01/02/2026") TO m3');
  Cmd('STORE .T. TO m4');
  Cmd('SAVE TO ESSAI ALL LIKE M?');
  Cmd('RELEASE ALL LIKE M?');
  CheckEv('TYPE("m1")', 'U');
  Cmd('RESTORE FROM ESSAI ADDITIVE');
  CheckEv('m1 + 1', '        43');
  CheckEv('m2', 'texte');
  CheckEv('DTOC(m3)', '01/02/26');
  CheckEv('m4', '.T.');
  { 13. SORT, COPY, APPEND FROM, TOTAL, COPY STRUCTURE EXTENDED }
  Cmd('SORT TO ESSTRI ON VILLE, SOLDE /D');
  Cmd('USE ESSTRI');
  CheckEv('TRIM(NOM)', 'Tremblay');
  Cmd('GO BOTTOM');
  CheckEv('TRIM(NOM)', 'Gagnon');
  Cmd('COPY TO ESSSDF SDF');
  Cmd('COPY TO ESSDEL DELIMITED');
  Cmd('ZAP');
  CheckEv('RECCOUNT()', '         0');
  Cmd('APPEND FROM ESSSDF SDF');
  CheckEv('RECCOUNT()', '         4');
  Cmd('APPEND FROM ESSDEL DELIMITED');
  CheckEv('RECCOUNT()', '         8');
  Cmd('GO 6');
  CheckEv('TRIM(VILLE) + STR(SOLDE, 8, 2)', 'Montreal  342.75');
  Cmd('TOTAL ON VILLE TO ESSTOT');
  Cmd('USE ESSTOT');
  { groupes consecutifs : Montreal, Quebec, Montreal, Quebec }
  CheckEv('RECCOUNT()', '         4');
  Cmd('LOCATE FOR VILLE = "Montreal"');
  CheckEv('SOLDE', '   1593.25');
  Cmd('USE ESSAI');
  Cmd('COPY TO ESSSTRU STRUCTURE EXTENDED');
  Cmd('CREATE ESSNEW FROM ESSSTRU');
  CheckEv('FIELD(3) + STR(RECCOUNT(), 2)', 'SOLDE 0');
  Cmd('USE');
  { 14. grand index : plusieurs niveaux du B-arbre }
  NewNF := 0;
  AddF('CLE', 'C', 12, 0); AddF('NUM', 'N', 8, 0);
  Check('creation de ESSGRAND.DBF', CreateDbfFile(D + 'ESSGRAND.DBF'), '');
  Cmd('USE ESSGRAND');
  For K := 1 To 3000 Do
  Begin
    AppendBlankRec(Cur);
    S := 'K' + PadL(IStr((K * 7919) Mod 10007), 6);
    SetFieldRaw(Cur, 1, S);
    ValN(V, K, 0, 0);
    SetFieldVal(Cur, 2, V);
    FlushRec(Cur);
  End;
  CheckEv('RECCOUNT()', '      3000');
  Cmd('INDEX ON CLE TO ESSGRAND');
  Cmd('INDEX ON NUM TO ESSGNUM');
  Cmd('USE ESSGRAND INDEX ESSGRAND, ESSGNUM');
  Bad0 := 0;
  For K := 1 To 3000 Do
    If K Mod 37 = 0 Then
    Begin
      ValC(V, 'K' + PadL(IStr((K * 7919) Mod 10007), 6));
      If Not SeekA(Cur, V) Or (Area[Cur].RecNo <> K) Then Inc(Bad0);
    End;
  Check('SEEK dans un index de 3000 cles relu du disque', Bad0 = 0, IStr(Bad0) + ' cles manquees');
  Cmd('SET ORDER TO 2');
  Cmd('SEEK 2500');
  CheckEv('RECNO()', '      2500');
  Cmd('GO TOP');
  K := 0; Ok := True; S := '';
  Cmd('SET ORDER TO 1');
  Cmd('GO TOP');
  While Not Area[Cur].EofF And (K < 4000) Do
  Begin
    If FieldRaw(Cur, 1) < S Then Ok := False;
    S := FieldRaw(Cur, 1);
    SkipA(Cur, 1);
    Inc(K);
  End;
  Check('parcours de l''index dans l''ordre (3000 enregistrements)', Ok And (K = 3000), IStr(K));
  Cmd('USE');
  { 15. sommes de controle (pour comparer d'une construction a l'autre) }
  Log('       CRC32 ESSAI.DBF    ' + HexL(Crc32File(D + 'ESSAI.DBF')) + '  ' + IStr(FileLen(D + 'ESSAI.DBF')) + ' octets');
  Log('       CRC32 ESSAI.DBT    ' + HexL(Crc32File(D + 'ESSAI.DBT')) + '  ' + IStr(FileLen(D + 'ESSAI.DBT')) + ' octets');
  Log('       CRC32 ESSNOM.NDX   ' + HexL(Crc32File(D + 'ESSNOM.NDX')) + '  ' + IStr(FileLen(D + 'ESSNOM.NDX')) + ' octets');
  Log('       CRC32 ESSGRAND.NDX ' + HexL(Crc32File(D + 'ESSGRAND.NDX')) + '  ' + IStr(FileLen(D + 'ESSGRAND.NDX')) + ' octets');
  Log('       CRC32 ESSAI.FRM    ' + HexL(Crc32File(D + 'ESSAI.FRM')) + '  ' + IStr(FileLen(D + 'ESSAI.FRM')) + ' octets');
  Log('       CRC32 ESSAI.LBL    ' + HexL(Crc32File(D + 'ESSAI.LBL')) + '  ' + IStr(FileLen(D + 'ESSAI.LBL')) + ' octets');
  Log('       CRC32 ESSAI.MEM    ' + HexL(Crc32File(D + 'ESSAI.MEM')) + '  ' + IStr(FileLen(D + 'ESSAI.MEM')) + ' octets');
  Check('taille de ESSAI.FRM (1990 octets)', FileLen(D + 'ESSAI.FRM') = 1990, IStr(FileLen(D + 'ESSAI.FRM')));
  Check('taille de ESSAI.LBL (1034 octets)', FileLen(D + 'ESSAI.LBL') = 1034, IStr(FileLen(D + 'ESSAI.LBL')));
  { 16. les exemples s'ecrivent et le programme de facture tourne }
  WriteExamples(Dir);
  SetDefault := Dir;
  SetTalk := False;
  Check('exemples ecrits', FileExists(D + 'CLIENTS.DBF') And FileExists(D + 'CLIENTS.DBT') And FileExists(D + 'MENU.PRG'), '');
  CapReset;
  CapOn := True;
  SetConsole := False;
  Cmd('DO FACTURE WITH "C00001"');
  CapOn := False;
  SetConsole := True;
  { 10*7.49 + 5*4.99 + 12*6.25 = 74.90 + 24.95 + 75.00 = 174.85 ; taxes 8.74 + 17.44 }
  Check('DO FACTURE (sous-total 174.85)', CapHas('174.85'), CapLine(5));
  Check('DO FACTURE (total 201.03)', CapHas('201.03'), CapLine(NCap - 2));
  Cmd('CLOSE DATABASES');
  Log('');
  Log(IStr(TestOk) + ' essai(s) reussi(s), ' + IStr(TestBad) + ' echec(s)');
End;

Procedure Usage;
Begin
  WriteLn(ProgName, ' ', Version, ' - ', Tx('gestionnaire de bases de donn'#130'es '#133' la mani'#138're de dBASE III Plus', 'dBASE III Plus compatible database manager'));
  WriteLn;
  WriteLn(Tx('Syntaxe : ', 'Syntax: '), 'DBASE [programme[.PRG]] [/FR | /EN] [/INVITE]');
  WriteLn('          DBASE /TEST [r'#130'pertoire]');
  WriteLn('          DBASE /EXEMPLES [r'#130'pertoire]');
  WriteLn;
  WriteLn(Tx('  programme  ex'#130'cute le programme .PRG puis affiche le point d''invite',
    '  program    runs the .PRG program, then the dot prompt'));
  WriteLn(Tx('  /FR /EN    langue des messages (sinon SET LANGUAGE)', '  /FR /EN    message language (else SET LANGUAGE)'));
  WriteLn(Tx('  /INVITE    commence au point d''invite (sans l''Assistant)', '  /INVITE    starts at the dot prompt (no Assistant)'));
  WriteLn(Tx('  /TEST      essais automatiques (r'#130'sultats sur COM1)', '  /TEST      automatic tests (results on COM1)'));
  WriteLn(Tx('  /EXEMPLES  '#130'crit les bases, index, rapports et programmes d''exemple', '  /EXEMPLES  writes the example databases, indexes, reports and programs'));
End;

Var
  P, Prog, TDir, Lg : String;
  K0 : LongInt;
  Mode : LongInt;              { 0 normal, 1 essais, 2 exemples }
  NoAssist : Boolean;

Begin
  FpuQuiet;
  GetMem(MemoBuf, MemoMax + 16);
  Lg := UpStr(GetEnv('LANGUAGE'));
  If (Lg <> '') And (Lg[1] = '"') Then Delete(Lg, 1, 1);
  Fr := Not StartsWith(Lg, 'EN');
  Prog := '';
  TDir := '';
  Mode := 0;
  NoAssist := False;
  K0 := 1;
  While K0 <= ParamCount Do
  Begin
    P := ParamStr(K0);
    If (UpStr(P) = '/?') Or (UpStr(P) = '-?') Or (UpStr(P) = '/H') Or (UpStr(P) = '--HELP') Then
    Begin
      InitDefaults;
      Usage;
      Halt(0);
    End
    Else If UpStr(P) = '/FR' Then Fr := True
    Else If UpStr(P) = '/EN' Then Fr := False
    Else If KwIs(UpStr(P), '/INVITE') Or (UpStr(P) = '/PROMPT') Then NoAssist := True
    Else If UpStr(P) = '/LIGNE' Then
    Begin
      LineMode := True;
      NoAssist := True;
    End
    Else If (UpStr(P) = '/TEST') Or (UpStr(P) = '/EXEMPLES') Then
    Begin
      If UpStr(P) = '/TEST' Then Mode := 1 Else Mode := 2;
      If (K0 < ParamCount) And (Copy(ParamStr(K0 + 1), 1, 1) <> '/') Then
      Begin
        Inc(K0);
        TDir := ParamStr(K0);
      End;
    End
    Else If Prog = '' Then Prog := P;
    Inc(K0);
  End;
  InitDefaults;
  ExeDir := DirOf(ParamStr(0));
  StartDir := CurDir;
  If TDir = '' Then TDir := StartDir;
  If Mode = 1 Then
  Begin
    TestMode := True;
{$IFNDEF OS2PC}
    ConsoleOut := True;
{$ENDIF}
    InitScreen;
    RunTests(TDir);
    For K0 := 1 To MaxAreas + 2 Do CloseArea(K0);
{$IFDEF OS2PC}
    WriteLn(ProgName, ' : ', TestOk, ' essai(s) r', #130, 'ussi(s), ', TestBad, ' ', #130, 'chec(s)');
{$ENDIF}
    If TestBad > 0 Then Halt(1) Else Halt(0);
  End;
  If Mode = 2 Then
  Begin
    TestMode := True;
    ConsoleOut := True;
    WriteExamples(TDir);
    For K0 := 1 To MaxAreas + 2 Do CloseArea(K0);
    WriteLn(Tx('Exemples '#130'crits dans ', 'Examples written to '), TDir);
    Halt(0);
  End;
{$IFDEF OS2PC}
  { sans programme : les exemples de C:\DBASE }
  If ((Prog = '') Or (UpStr(ExtOf(Prog)) = '.DBF') And (DirOf(Prog) = '')) And DirExists('C:\DBASE') And Not FileExists(Prog) Then
  Begin
    ChDir('C:\DBASE');
    K0 := IOResult;
  End;
  If (Prog <> '') And (DirOf(Prog) = '') And Not FileExists(DefExt(Prog, '.PRG')) And FileExists('C:\DBASE\' + DefExt(Prog, '.PRG')) Then
  Begin
    ChDir('C:\DBASE');
    K0 := IOResult;
  End;
{$ENDIF}
  If Not LineMode Then InitScreen;
  If (Prog <> '') And (UpStr(ExtOf(Prog)) = '.DBF') Then
  Begin
    { une base (Explorateur) : ouverte dans la zone 1, puis l'Assistant }
    DoPromptLine('USE ' + Prog);
    Prog := '';
  End;
  If Prog <> '' Then
  Begin
    NoAssist := True;
    DoPromptLine('DO ' + Prog);
  End;
  If Not NoAssist And Not Quit Then RunAssistant;
  While Not Quit Do
  Begin
    If Not ReadCommand(P) Then Break;
    DoPromptLine(P);
  End;
  For K0 := 1 To MaxAreas + 2 Do CloseArea(K0);
  PrnClose;
  If AltOpen Then Close(AltF);
  If LineMode Then Halt(0);
  ReleaseMouse;
{$IFDEF OS2PC}
  For K0 := 0 To ScrH * ScrW - 1 Do Scr[K0] := $0720;
  CurX := 0; CurY := 0; CurOn := True; InsMode := False;
  Invalidate;
  Flush;
{$ENDIF}
End.

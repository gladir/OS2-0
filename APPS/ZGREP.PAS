{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ZGREP - Grep pour OS2Zero : recherche et remplacement de
                texte ou d'expressions regulieres dans les fichiers d'un
                dossier (et de ses sous-dossiers), dans une fenetre de
                Presentation Manager a l'allure d'OS/2 Warp 3 (dossier
                Systeme OS2-Zero du bureau). Le moteur d'expressions
                regulieres et les options reprennent la commande GREP du
                depot LINUX-0 (GREP.PAS et KERNEL32/USR/GREP.PAS).
}

{ Grep pour OS2Zero
  =================

  Syntaxe : ZGREP [dossier] [/SEARCH:texte] [/REPLACE:texte] [/REGEX]
                  [/TEXT] [/CASE] [/MASK:masques] [/CONTENT] [/RUN] [/TEST]

    dossier          remplit le champ "Rechercher dans" (un dossier, une
                     unite comme C:, un fichier, ou plusieurs separes par |) ;
                     c'est ainsi que le menu contextuel d'un dossier de
                     l'Explorateur OS2-Zero ("Rechercher avec Grep pour
                     OS2Zero...") lance le programme
    /SEARCH:texte    texte ou expression a chercher
    /REPLACE:texte   texte de remplacement (rien n'est remplace sans le
                     bouton Remplacer et sa confirmation)
    /REGEX, /TEXT    expression reguliere ou texte simple
    /CASE            respecter la casse
    /MASK:masques    noms de fichiers (ex. *.PAS|*.TXT|-*.BAK)
    /CONTENT         resultats en vue Contenu (lignes trouvees)
    /RUN             lance la recherche aussitot
    /TEST            essais du moteur sur le port serie COM1 (expressions
                     regulieres, masques, encodages, recherche et
                     remplacement dans un petit arbre de fichiers cree
                     pour l'essai), sans fenetre

  Fenetre (640 x 480, 16 couleurs ; menus Fichier, Edition, Recherche,
  Affichage, Options et Aide)
  ------------------------------------------------------------------
  - Rechercher dans : dossier(s), unite(s) ou fichier(s) separes par |,
    bouton ... pour choisir un dossier (liste des sous-dossiers et des
    unites).
  - Recherche : expression reguliere ou texte simple ; Chercher, Remplacer
    par ; Respecter la casse ; ". inclut le saut de ligne" (la recherche
    porte alors sur tout le fichier et une correspondance peut s'etendre
    sur plusieurs lignes ; sinon, ligne par ligne) ; Copies de sauvegarde
    (.BAK, avant un remplacement) ; Fichiers en UTF-8 (un fichier sans
    marque d'ordre est lu en UTF-8 meme si son contenu ne l'est pas).
  - Limiter la recherche : toutes les tailles, moins de / plus de N Ko ;
    sous-dossiers, fichiers caches, fichiers systeme, fichiers binaires ;
    Exclure les dossiers (expression reguliere sur le nom du dossier, ex.
    ^(TMP|BUILD)$) ; Noms de fichiers : masques separes par | (ou ;),
    un masque precede de - exclut (*.PAS|*.TXT|-*.BAK), ou une
    expression reguliere sur le nom.
  - Boutons Rechercher (Entree), Remplacer, Arreter (Echap), Tester...
    (essai de l'expression sur un texte, groupes et resultat du
    remplacement ; Appliquer la recopie dans la fenetre principale) et
    Preselections... (reglages nommes enregistres dans ZGREP.INI).
  - Resultats : vue Fichiers (Nom, Taille, Nb de correspondances, Chemin,
    Encodage, Date de modification) ou vue Contenu (Nom, Ligne, Colonne,
    Texte, la correspondance en rouge) ; un clic sur un en-tete trie la
    colonne (un second clic inverse l'ordre) ; double-clic ou Entree :
    ouvre le fichier dans l'editeur du systeme (Pascal Developer, sinon le
    Bloc-notes) ; bouton 2 : menu contextuel (Ouvrir, Ouvrir avec le
    Bloc-notes, Ouvrir le dossier dans l'Explorateur, Copier le chemin,
    Copier le nom, Copier les resultats) ; F11 agrandit la liste.
  - Barre d'etat : "N fichiers examines, N ignores. N correspondances dans
    N fichiers." ; pendant le travail, le dossier en cours et une barre de
    progression qui va et vient.

  Encodages : ANSI (page de codes 850), UTF-8 avec ou sans marque d'ordre
  (EF BB BF), UTF-16 LE et BE avec marque d'ordre (FF FE, FE FF) : le
  texte est converti en page 850 pour la recherche (le texte cherche est
  tape en page 850). Un fichier qui contient un octet nul est binaire
  (ignore sauf avec "Fichiers binaires"). Un remplacement recode le
  fichier dans son encodage d'origine ; un fichier UTF dont un caractere
  n'existe pas en page 850, un fichier binaire ou de plus de 2 Mo n'est
  pas modifie (compte parmi les fichiers ignores).

  Expressions regulieres (moteur propre, par retour arriere, repris de la
  commande /bin/grep de LINUX-0 et etendu) : . * + ? et (m) (m,) (m,n) entre accolades
  [abc] [^a-z] [[:alpha:]] | ( ) (?:...) ^ $ \1..\9 \d \D \w \W \s \S
  \b \B \< \> \t \n \r ; dans le remplacement : $0..$9 ou \0..\9 (groupes),
  \t \n \r, $$. La casse est ignoree aussi pour les lettres accentuees de
  la page 850 (e accent aigu = E accent aigu).

  Fonctionnement : pas de souris figee
  ------------------------------------
  Un programme de PM n'est pas preempte : la recherche se fait dans un fil
  d'execution a part (DosCreateThread) qui cede le processeur
  (DosSleep(0)) toutes les 15 ms et lit les fichiers par morceaux de 2 Mo
  au plus ; la fenetre lit l'etat du travail a la minuterie (150 ms) et ne
  redessine que la liste et la barre d'etat. Arreter interrompt le travail
  apres le fichier en cours. Le fil ne touche pas aux tampons de la
  fenetre : les resultats sont publies apres chaque fichier.

  Langue : variable LANGUAGE (EN : anglais ; sinon francais).
}

Program ZGrep;

{$R-,S-,I-}

Const
  { messages et styles de PM }
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24; VK_F10 = $29; VK_F11 = $2A;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WC_MLE = $FFFF000A;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1; EN_CHANGE = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYITEMTEXT = $0168;
  LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  ID_OK = 1; ID_CANCEL = 2;

  { encodages }
  E_NONE = -1; E_ANSI = 0; E_UTF8 = 1; E_UTF8B = 2; E_U16LE = 3; E_U16BE = 4; E_BIN = 5;

  { limites }
  MaxFil = 10000;          { fichiers dans les resultats }
  MaxHit = 30000;          { correspondances de la vue Contenu }
  MaxDirs = 4096;          { pile des dossiers a parcourir }
  MaxEnt = 4096;           { elements d'un dossier }
  BufMax = 2097152;        { morceau de fichier lu (et taille maximale d'un remplacement) }
  OutMax = 6291456;        { texte apres remplacement }
  EncMax = 12582912;       { texte recode (UTF-16 : deux octets par caractere) }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  PByte = ^Byte;
  PLong = ^LongInt;
  TFil = Record
    Path : String;
    NmPos, Size, Cnt, DT, Enc, Flg : LongInt;
  End;
  PFil = ^TFil;
  THit = Record
    F, Line, Col, MOff, MLen : LongInt;
    Txt : String[99];
  End;
  PHit = ^THit;
  TEnt = Record
    Nm : String;
    Size, Attr, DT : LongInt;
  End;
  PEnt = ^TEnt;
  PStr = ^String;
  { reglages de la fenetre (ZGREP.INI, preselections) }
  TSet = Record
    Path, Srch, Repl, Excl, Names : String;
    Regex, CaseS, DotNl, Backup, Utf8, Subdirs, Hidden, Sys, Binary, NameRx : Boolean;
    SizeMode, SizeKB : LongInt;
  End;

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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, D, Fmt, Fl : LongInt) : LongInt; External 'PMWIN';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCopy(PSrc, PDst, Opt : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';

Var
  English : Boolean;
  Dummy : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function TL(Const Fr, En : String) : String;
Begin
  If English Then TL := En Else TL := Fr;
End;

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

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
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
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function SLo(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  SLo := V;
End;

Function SHi(V : LongInt) : LongInt;
Begin
  SHi := SLo(V Shr 16);
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := IStr(V);
  R := '';
  For K := Length(S) DownTo 1 Do
  Begin
    R := S[K] + R;
    If ((Length(S) - K + 1) Mod 3 = 0) And (K > 1) And (S[K - 1] <> '-') Then R := ' ' + R;
  End;
  NStr := R;
End;

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Function SVal(Const S : String) : LongInt;
Var V, K : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') And (V < 100000000) Then V := V * 10 + Ord(S[K]) - 48;
  SVal := V;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Var
  NameZ, NameZ2 : Array[0..1023] Of Byte;

{ textes ASCIIZ de la fenetre (le fil de recherche a les siens : WName) }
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

Function MsCount : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsCount := T;
End;

{ ==================================================================== }
{ Page de codes 850 : casse, Unicode                                    }
{ ==================================================================== }

Const
  { 80h..FFh de la page 850 -> Unicode }
  U850 : Array[128..255] Of Word = (
    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);
  { majuscule accentuee -> minuscule (page 850) }
  FoldN = 30;
  FoldUp : Array[1..FoldN] Of Byte = (128,142,143,144,146,153,154,157,165,181,182,183,199,209,210,211,212,
    214,215,216,222,224,226,227,229,232,233,234,235,237);
  FoldLo : Array[1..FoldN] Of Byte = (135,132,134,130,145,148,129,155,164,160,131,133,198,208,136,137,138,
    161,140,139,141,162,147,149,228,231,163,150,151,236);

Var
  Fold : Array[0..255] Of Byte;     { minuscule de chaque caractere }
  UpOf : Array[0..255] Of Byte;     { majuscule d'une minuscule (0 : aucune) }
  Lat1 : Array[0..255] Of Byte;     { Latin-1 -> page 850 (0 : aucun) }

Procedure InitTables;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    Fold[K] := K;
    UpOf[K] := 0;
    Lat1[K] := 0;
  End;
  For K := 65 To 90 Do Fold[K] := K + 32;
  For K := 1 To FoldN Do Fold[FoldUp[K]] := FoldLo[K];
  For K := 0 To 255 Do
    If Fold[K] <> K Then UpOf[Fold[K]] := K;
  For K := 0 To 127 Do Lat1[K] := K;
  For K := 128 To 255 Do
    If U850[K] < 256 Then Lat1[U850[K]] := K;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If UpOf[Fold[Ord(S[K])]] <> 0 Then S[K] := Chr(UpOf[Fold[Ord(S[K])]]);
  UpStr := S;
End;

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Chr(Fold[Ord(S[K])]);
  LoStr := S;
End;

{ code Unicode -> page 850 (Lossy : pas d'equivalent) }
Function UniTo850(U : LongInt; Var Lossy : Boolean) : LongInt;
Var K : LongInt;
Begin
  If (U >= 0) And (U < 256) And ((U < 128) Or (Lat1[U] <> 0)) Then
  Begin
    UniTo850 := Lat1[U];
    Exit;
  End;
  For K := 128 To 255 Do
    If U850[K] = U Then
    Begin
      UniTo850 := K;
      Exit;
    End;
  Lossy := True;
  UniTo850 := Ord('?');
End;

{ ==================================================================== }
{ Moteur d'expressions regulieres                                       }
{ ==================================================================== }
{ Repris de la commande /bin/grep de LINUX-0 (KERNEL32/USR/GREP.PAS,
  expressions POSIX etendues) : la compilation produit un petit
  programme (ReProg) execute par retour arriere (ReRun). Changements :
  le texte est lu par un pointeur (ReTxt) ; classes \d \D, \r, \t, \n et
  echappements dans les crochets ; groupes sans capture (?:...) ; casse
  des lettres accentuees de la page 850 ; ^ et $ aux bouts des lignes
  dans un texte de plusieurs lignes (ReMulti) ; garde-fous contre les
  expressions qui exploseraient (profondeur et nombre de pas). }

Const
  ReMaxProg = 8191;
  ReMaxSet = 127;
  ReOpChar = 1;  ReOpAny = 2;   ReOpSet = 3;   ReOpBol = 4;
  ReOpEol = 5;   ReOpWb = 6;    ReOpNwb = 7;   ReOpWbeg = 8;
  ReOpWend = 9;  ReOpSave = 10; ReOpSplit = 11; ReOpJmp = 12;
  ReOpBref = 13; ReOpMatch = 14; ReOpStar = 15; ReOpMark = 16;
  ReOpChk = 17;  ReOpNop = 18;

Type
  TReIns = Record
    Op, C : LongInt;
    X, Y, Z : LongInt;
  End;

Var
  ReProg : Array[0..ReMaxProg] Of TReIns;
  ReN : LongInt;
  ReSets : Array[0..(ReMaxSet + 1) * 32 - 1] Of Byte;
  ReSetN : LongInt;
  ReCap : Array[0..19] Of LongInt;
  ReMarks : Array[0..63] Of LongInt;
  ReTmp : Array[0..511] Of TReIns;
  ReErr, RePat : String;
  RePos, ReGroups, ReLoops : LongInt;
  ReIcase, ReHasAlt, ReBad : Boolean;
  ReMulti, ReDotNl : Boolean;          { texte de plusieurs lignes ; . accepte le saut de ligne }
  ReTxt : PBytes;
  ReLen, ReSteps, ReDepth : LongInt;
  ReAbort : Boolean;
  ReYield : Boolean;                   { le fil de recherche : ceder le processeur }

Procedure WYield; Forward;

Procedure ReReset;
Begin
  ReN := 0;
  ReSetN := 0;
End;

Function ReIsWord(C : LongInt) : Boolean;
Begin
  ReIsWord := ((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 90)) Or
              ((C >= 97) And (C <= 122)) Or (C = 95) Or (C >= 128) And (UpOf[Fold[C]] <> 0);
End;

Procedure ReFail(Const Msg : String);
Begin
  If Not ReBad Then ReErr := Msg;
  ReBad := True;
End;

Function ReEmit(Op, C, X, Y, Z : LongInt) : LongInt;
Begin
  If ReN >= ReMaxProg Then
  Begin
    ReFail(TL('expression trop grande', 'expression too big'));
    ReEmit := 0;
    Exit;
  End;
  ReProg[ReN].Op := Op;
  ReProg[ReN].C := C;
  ReProg[ReN].X := X;
  ReProg[ReN].Y := Y;
  ReProg[ReN].Z := Z;
  ReEmit := ReN;
  Inc(ReN);
End;

{ insere une instruction a la position P (decale le reste) }
Procedure ReInsert(P, Op, X, Y : LongInt);
Var K : LongInt;
Begin
  If ReN >= ReMaxProg Then
  Begin
    ReFail(TL('expression trop grande', 'expression too big'));
    Exit;
  End;
  K := ReN;
  While K > P Do
  Begin
    ReProg[K] := ReProg[K - 1];
    Dec(K);
  End;
  Inc(ReN);
  ReProg[P].Op := Op;
  ReProg[P].C := 0;
  ReProg[P].X := X;
  ReProg[P].Y := Y;
  ReProg[P].Z := 0;
End;

Function ReNewSet : LongInt;
Var K : LongInt;
Begin
  If ReSetN >= ReMaxSet Then
  Begin
    ReFail(TL('trop de classes de caract'#138'res', 'too many character classes'));
    ReNewSet := 0;
    Exit;
  End;
  For K := 0 To 31 Do ReSets[ReSetN * 32 + K] := 0;
  ReNewSet := ReSetN;
  Inc(ReSetN);
End;

Procedure ReSetBit(S, C : LongInt);
Begin
  ReSets[S * 32 + (C Shr 3)] := ReSets[S * 32 + (C Shr 3)] Or (1 Shl (C And 7));
End;

Function ReGetBit(S, C : LongInt) : Boolean;
Begin
  ReGetBit := (ReSets[S * 32 + (C Shr 3)] And (1 Shl (C And 7))) <> 0;
End;

{ caractere C (et son autre casse si la casse est ignoree) }
Procedure ReSetAddC(S, C : LongInt);
Begin
  ReSetBit(S, C);
  If ReIcase Then
  Begin
    ReSetBit(S, Fold[C]);
    If UpOf[Fold[C]] <> 0 Then ReSetBit(S, UpOf[Fold[C]]);
  End;
End;

Function ReInCls(Const Nm : String; C : LongInt) : Boolean;
Begin
  ReInCls := False;
  If Nm = 'alpha' Then ReInCls := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
                                  ((C >= 128) And (UpOf[Fold[C]] <> 0));
  If Nm = 'digit' Then ReInCls := (C >= 48) And (C <= 57);
  If Nm = 'alnum' Then ReInCls := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or
                                  ((C >= 48) And (C <= 57)) Or ((C >= 128) And (UpOf[Fold[C]] <> 0));
  If Nm = 'upper' Then ReInCls := ((C >= 65) And (C <= 90)) Or (ReIcase And (C >= 97) And (C <= 122));
  If Nm = 'lower' Then ReInCls := ((C >= 97) And (C <= 122)) Or (ReIcase And (C >= 65) And (C <= 90));
  If Nm = 'space' Then ReInCls := (C = 32) Or ((C >= 9) And (C <= 13));
  If Nm = 'blank' Then ReInCls := (C = 32) Or (C = 9);
  If Nm = 'punct' Then ReInCls := ((C >= 33) And (C <= 47)) Or ((C >= 58) And (C <= 64)) Or
                                  ((C >= 91) And (C <= 96)) Or ((C >= 123) And (C <= 126));
  If Nm = 'print' Then ReInCls := (C >= 32) And (C <> 127);
  If Nm = 'graph' Then ReInCls := (C >= 33) And (C <> 127);
  If Nm = 'cntrl' Then ReInCls := (C < 32) Or (C = 127);
  If Nm = 'xdigit' Then ReInCls := ((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 70)) Or
                                   ((C >= 97) And (C <= 102));
End;

Procedure ReSetClass(S : LongInt; Const Nm : String);
Var C : LongInt;
Begin
  For C := 0 To 255 Do
    If ReInCls(Nm, C) Then ReSetBit(S, C);
End;

{ \d \w \s (et leurs contraires) dans l'ensemble S ; Faux si Ch n'en est pas une }
Function ReEscCls(S : LongInt; Ch : Char) : Boolean;
Var C : LongInt;
Begin
  ReEscCls := True;
  Case Ch Of
    'd' : ReSetClass(S, 'digit');
    'D' : For C := 0 To 255 Do If Not ReInCls('digit', C) Then ReSetBit(S, C);
    'w' : For C := 0 To 255 Do If ReIsWord(C) Then ReSetBit(S, C);
    'W' : For C := 0 To 255 Do If Not ReIsWord(C) Then ReSetBit(S, C);
    's' : ReSetClass(S, 'space');
    'S' : For C := 0 To 255 Do If Not ReInCls('space', C) Then ReSetBit(S, C);
  Else
    ReEscCls := False;
  End;
End;

Function ReEscChar(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'n' : ReEscChar := 10;
    't' : ReEscChar := 9;
    'r' : ReEscChar := 13;
    'f' : ReEscChar := 12;
  Else
    ReEscChar := Ord(Ch);
  End;
End;

{ [ ... ] : RePos pointe apres le crochet ouvrant }
Procedure ReBracket;
Var S, C, C2, K : LongInt;
    Neg, First : Boolean;
    Nm : String;
Begin
  S := ReNewSet;
  Neg := False;
  If (RePos <= Length(RePat)) And (RePat[RePos] = '^') Then
  Begin
    Neg := True;
    Inc(RePos);
  End;
  First := True;
  While True Do
  Begin
    If RePos > Length(RePat) Then
    Begin
      ReFail(TL('[ sans ]', 'unmatched ['));
      Exit;
    End;
    C := Ord(RePat[RePos]);
    If (C = 93) And (Not First) Then
    Begin
      Inc(RePos);
      Break;
    End;
    First := False;
    If (C = 91) And (RePos < Length(RePat)) And (RePat[RePos + 1] = ':') Then
    Begin
      K := RePos + 2;
      Nm := '';
      While (K < Length(RePat)) And (RePat[K] <> ':') Do
      Begin
        Nm := Nm + RePat[K];
        Inc(K);
      End;
      If (K < Length(RePat)) And (RePat[K + 1] = ']') Then
      Begin
        ReSetClass(S, Nm);
        RePos := K + 2;
        Continue;
      End;
    End;
    If (C = 92) And (RePos < Length(RePat)) Then
    Begin
      { \d, \w, \s, \n, \t... dans les crochets }
      Inc(RePos);
      If ReEscCls(S, RePat[RePos]) Then
      Begin
        Inc(RePos);
        Continue;
      End;
      C := ReEscChar(RePat[RePos]);
    End;
    Inc(RePos);
    If (RePos + 1 <= Length(RePat)) And (RePat[RePos] = '-') And (RePat[RePos + 1] <> ']') Then
    Begin
      C2 := Ord(RePat[RePos + 1]);
      RePos := RePos + 2;
      If (C2 = 92) And (RePos <= Length(RePat)) Then
      Begin
        C2 := ReEscChar(RePat[RePos]);
        Inc(RePos);
      End;
      For K := C To C2 Do ReSetAddC(S, K);
    End
    Else ReSetAddC(S, C);
  End;
  If Neg Then
    For K := 0 To 31 Do ReSets[S * 32 + K] := ReSets[S * 32 + K] Xor 255;
  ReEmit(ReOpSet, 0, S, 0, 0);
End;

Procedure ReAlt; Forward;

{ quantificateur (Mn,Mx) entre accolades (Mx < 0 : sans limite) applique au bloc [PS, ReN) }
Procedure ReRepeat(PS, Mn, Mx : LongInt);
Var N, K, J, S0, Cnt, Op : LongInt;
Begin
  N := ReN - PS;
  If N <= 0 Then Exit;
  Op := ReProg[PS].Op;
  If (N = 1) And ((Op = ReOpChar) Or (Op = ReOpAny) Or (Op = ReOpSet)) Then
  Begin
    { repetition d'un seul caractere : instruction STAR }
    ReProg[PS].Z := Mx;
    ReProg[PS].Y := Mn;
    If Op = ReOpChar Then ReProg[PS].X := -1 - ReProg[PS].C
    Else If Op = ReOpAny Then ReProg[PS].X := -300;
    ReProg[PS].Op := ReOpStar;
    Exit;
  End;
  If (Mn = 1) And (Mx = 1) Then Exit;
  If N > 511 Then
  Begin
    ReFail(TL('expression trop grande', 'expression too big'));
    Exit;
  End;
  For J := 0 To N - 1 Do ReTmp[J] := ReProg[PS + J];
  ReN := PS;
  If (Mn = 0) And (Mx = 0) Then Exit;
  If ReN + (Mn + 4) * (N + 2) + 2 * (MaxI(Mx, 0) - Mn + 1) * (N + 2) > ReMaxProg Then
  Begin
    ReFail(TL('expression trop grande', 'expression too big'));
    Exit;
  End;
  For K := 1 To Mn Do
    For J := 0 To N - 1 Do
      ReEmit(ReTmp[J].Op, ReTmp[J].C, ReTmp[J].X, ReTmp[J].Y, ReTmp[J].Z);
  If Mx < 0 Then
  Begin
    Inc(ReLoops);
    S0 := ReEmit(ReOpSplit, 0, 1, N + 4, 0);
    ReEmit(ReOpMark, 0, ReLoops Mod 64, 0, 0);
    For J := 0 To N - 1 Do
      ReEmit(ReTmp[J].Op, ReTmp[J].C, ReTmp[J].X, ReTmp[J].Y, ReTmp[J].Z);
    ReEmit(ReOpChk, 0, ReLoops Mod 64, 0, 0);
    ReEmit(ReOpJmp, 0, -(N + 3), 0, 0);
    Exit;
  End;
  Cnt := Mx - Mn;
  S0 := ReN;
  For K := 1 To Cnt Do
  Begin
    ReEmit(ReOpSplit, 0, 1, 0, 0);
    For J := 0 To N - 1 Do
      ReEmit(ReTmp[J].Op, ReTmp[J].C, ReTmp[J].X, ReTmp[J].Y, ReTmp[J].Z);
  End;
  For K := 0 To Cnt - 1 Do
    ReProg[S0 + K * (N + 1)].Y := ReN - (S0 + K * (N + 1));
End;

Procedure ReAtomSeq;
Var PS, Mn, Mx, G, K, C : LongInt;
    Ch : Char;
    Done, AtStart : Boolean;

  Function AtSeqEnd : Boolean;
  Begin
    If RePos > Length(RePat) Then AtSeqEnd := True
    Else AtSeqEnd := (RePat[RePos] = '|') Or (RePat[RePos] = ')');
  End;

  Function ReadNum(Var N : LongInt) : Boolean;
  Begin
    ReadNum := False;
    N := 0;
    While (RePos <= Length(RePat)) And (RePat[RePos] >= '0') And (RePat[RePos] <= '9') Do
    Begin
      If N < 10000 Then N := N * 10 + Ord(RePat[RePos]) - 48;
      Inc(RePos);
      ReadNum := True;
    End;
  End;

  { intervalle apres '{' : Faux si ce n'en est pas un ('{' litteral) }
  Function Interval(Var A, B : LongInt) : Boolean;
  Var Sv : LongInt; Okn : Boolean;
  Begin
    Interval := False;
    Sv := RePos;
    Okn := ReadNum(A);
    B := A;
    If (RePos <= Length(RePat)) And (RePat[RePos] = ',') Then
    Begin
      Inc(RePos);
      If Not ReadNum(B) Then B := -1;
      If Not Okn Then A := 0;
    End
    Else If Not Okn Then
    Begin
      RePos := Sv;
      Exit;
    End;
    If (RePos <= Length(RePat)) And (RePat[RePos] = '}') Then
    Begin
      Inc(RePos);
      If (B >= 0) And (B < A) Then ReFail(TL('intervalle {m,n} invalide', 'invalid {m,n} interval'))
      Else If (A > 255) Or (B > 255) Then ReFail(TL('r'#130'p'#130'tition trop grande (255 au plus)',
                                                    'repetition too big (255 at most)'));
      Interval := True;
    End
    Else RePos := Sv;
  End;

  Procedure Quant;
  Var Q : Boolean;
  Begin
    While (RePos <= Length(RePat)) And (Not ReBad) Do
    Begin
      Ch := RePat[RePos];
      Q := False;
      If Ch = '*' Then
      Begin
        Inc(RePos); Mn := 0; Mx := -1; Q := True;
      End
      Else If Ch = '+' Then
      Begin
        Inc(RePos); Mn := 1; Mx := -1; Q := True;
      End
      Else If Ch = '?' Then
      Begin
        Inc(RePos); Mn := 0; Mx := 1; Q := True;
      End
      Else If Ch = '{' Then
      Begin
        Inc(RePos);
        If Interval(Mn, Mx) Then Q := True Else Dec(RePos);
      End;
      If Not Q Then Break;
      If Not ReBad Then ReRepeat(PS, Mn, Mx);
    End;
  End;

Begin
  AtStart := True;
  While (Not AtSeqEnd) And (Not ReBad) Do
  Begin
    PS := ReN;
    C := Ord(RePat[RePos]);
    Ch := RePat[RePos];
    Inc(RePos);
    Done := False;
    If Ch = '\' Then
    Begin
      If RePos > Length(RePat) Then
      Begin
        ReFail(TL('\ en fin d''expression', 'trailing backslash'));
        Exit;
      End;
      Ch := RePat[RePos];
      Inc(RePos);
      If (Ch >= '1') And (Ch <= '9') Then
      Begin
        ReEmit(ReOpBref, 0, Ord(Ch) - 48, 0, 0);
        Done := True;
      End
      Else If Pos(Ch, 'dDwWsS') > 0 Then
      Begin
        K := ReNewSet;
        Dummy := Ord(ReEscCls(K, Ch));
        ReEmit(ReOpSet, 0, K, 0, 0);
        Done := True;
      End
      Else If Ch = 'b' Then
      Begin ReEmit(ReOpWb, 0, 0, 0, 0); Done := True; End
      Else If Ch = 'B' Then
      Begin ReEmit(ReOpNwb, 0, 0, 0, 0); Done := True; End
      Else If Ch = '<' Then
      Begin ReEmit(ReOpWbeg, 0, 0, 0, 0); Done := True; End
      Else If Ch = '>' Then
      Begin ReEmit(ReOpWend, 0, 0, 0, 0); Done := True; End
      Else C := ReEscChar(Ch);
      If Not Done Then
      Begin
        If ReIcase And ((Fold[C] <> C) Or (UpOf[C] <> 0)) Then
        Begin
          K := ReNewSet;
          ReSetAddC(K, C);
          ReEmit(ReOpSet, 0, K, 0, 0);
        End
        Else ReEmit(ReOpChar, C, 0, 0, 0);
      End;
    End
    Else If Ch = '(' Then
    Begin
      G := 0;
      If (RePos + 1 <= Length(RePat)) And (RePat[RePos] = '?') And (RePat[RePos + 1] = ':') Then
        RePos := RePos + 2
      Else
      Begin
        Inc(ReGroups);
        G := ReGroups;
        If G > 9 Then ReFail(TL('plus de 9 groupes', 'too many groups'));
      End;
      If G > 0 Then ReEmit(ReOpSave, 0, 2 * G, 0, 0);
      ReAlt;
      If (RePos <= Length(RePat)) And (RePat[RePos] = ')') Then Inc(RePos)
      Else ReFail(TL('( sans )', 'unmatched ('));
      If G > 0 Then ReEmit(ReOpSave, 0, 2 * G + 1, 0, 0)
      Else ReEmit(ReOpNop, 0, 0, 0, 0);
    End
    Else If Ch = '[' Then ReBracket
    Else If Ch = '.' Then ReEmit(ReOpAny, 0, 0, 0, 0)
    Else If Ch = '^' Then ReEmit(ReOpBol, 0, 0, 0, 0)
    Else If Ch = '$' Then ReEmit(ReOpEol, 0, 0, 0, 0)
    Else If ((Ch = '*') Or (Ch = '+') Or (Ch = '?')) And AtStart Then
      ReFail(TL('quantificateur sans rien avant', 'quantifier without operand'))
    Else
    Begin
      If ReIcase And ((Fold[C] <> C) Or (UpOf[C] <> 0)) Then
      Begin
        K := ReNewSet;
        ReSetAddC(K, C);
        ReEmit(ReOpSet, 0, K, 0, 0);
      End
      Else ReEmit(ReOpChar, C, 0, 0, 0);
    End;
    AtStart := False;
    If ReBad Then Exit;
    If (ReProg[PS].Op <> ReOpBol) And (ReProg[PS].Op <> ReOpEol) Then Quant;
  End;
End;

Procedure ReAlt;
Var S, J : LongInt;
Begin
  S := ReN;
  ReAtomSeq;
  If ReBad Then Exit;
  If (RePos <= Length(RePat)) And (RePat[RePos] = '|') Then
  Begin
    ReHasAlt := True;
    Inc(RePos);
    ReInsert(S, ReOpSplit, 1, 0);
    J := ReEmit(ReOpJmp, 0, 0, 0, 0);
    ReProg[S].Y := J - S + 1;
    ReAlt;
    ReProg[J].X := ReN - J;
  End;
End;

{ compile Pat ; renvoie l'adresse du programme ou -1 (message dans ReErr) }
Function ReCompile(Const Pat : String; Icase : Boolean) : LongInt;
Var Start : LongInt;
Begin
  RePat := Pat;
  RePos := 1;
  ReIcase := Icase;
  ReBad := False;
  ReErr := '';
  ReGroups := 0;
  ReLoops := 0;
  ReHasAlt := False;
  Start := ReN;
  ReEmit(ReOpSave, 0, 0, 0, 0);
  ReAlt;
  If (Not ReBad) And (RePos <= Length(RePat)) Then ReFail(TL(') sans (', 'unmatched )'));
  ReEmit(ReOpSave, 0, 1, 0, 0);
  ReEmit(ReOpMatch, 0, 0, 0, 0);
  If ReBad Then
  Begin
    ReN := Start;
    ReCompile := -1;
    Exit;
  End;
  ReProg[Start].Y := ReGroups;
  ReCompile := Start;
End;

{ ---------- execution ---------- }

Function ReWordAt(P : LongInt) : Boolean;
Begin
  If (P < 0) Or (P >= ReLen) Then ReWordAt := False
  Else ReWordAt := ReIsWord(ReTxt^[P]);
End;

Function ReRun(Pc0, Sp0 : LongInt) : Boolean; Forward;

Function ReRun0(Pc0, Sp0 : LongInt) : Boolean;
Var Pc, Sp, K, N, Mx, I, C, Old, G0, G1, Op : LongInt;
Begin
  Pc := Pc0;
  Sp := Sp0;
  ReRun0 := False;
  While True Do
  Begin
    Inc(ReSteps);
    If ReSteps > 400000 Then
    Begin
      ReAbort := True;
      Exit;
    End;
    Op := ReProg[Pc].Op;
    Case Op Of
      ReOpChar :
        If (Sp < ReLen) And (ReTxt^[Sp] = ReProg[Pc].C) Then
        Begin
          Inc(Pc);
          Inc(Sp);
        End
        Else Exit;
      ReOpAny :
        If (Sp < ReLen) And (ReDotNl Or (ReTxt^[Sp] <> 10)) Then
        Begin
          Inc(Pc);
          Inc(Sp);
        End
        Else Exit;
      ReOpSet :
        If (Sp < ReLen) And ReGetBit(ReProg[Pc].X, ReTxt^[Sp]) Then
        Begin
          Inc(Pc);
          Inc(Sp);
        End
        Else Exit;
      ReOpBol :
        If (Sp = 0) Or (ReMulti And (ReTxt^[Sp - 1] = 10)) Then Inc(Pc) Else Exit;
      ReOpEol :
        If (Sp = ReLen) Or (ReMulti And ((ReTxt^[Sp] = 10) Or (ReTxt^[Sp] = 13))) Then Inc(Pc) Else Exit;
      ReOpWb :
        If ReWordAt(Sp - 1) <> ReWordAt(Sp) Then Inc(Pc) Else Exit;
      ReOpNwb :
        If ReWordAt(Sp - 1) = ReWordAt(Sp) Then Inc(Pc) Else Exit;
      ReOpWbeg :
        If (Not ReWordAt(Sp - 1)) And ReWordAt(Sp) Then Inc(Pc) Else Exit;
      ReOpWend :
        If ReWordAt(Sp - 1) And (Not ReWordAt(Sp)) Then Inc(Pc) Else Exit;
      ReOpSave :
        Begin
          K := ReProg[Pc].X;
          Old := ReCap[K];
          ReCap[K] := Sp;
          If ReRun(Pc + 1, Sp) Then
          Begin
            ReRun0 := True;
            Exit;
          End;
          ReCap[K] := Old;
          Exit;
        End;
      ReOpSplit :
        Begin
          If ReRun(Pc + ReProg[Pc].X, Sp) Then
          Begin
            ReRun0 := True;
            Exit;
          End;
          If ReAbort Then Exit;
          Pc := Pc + ReProg[Pc].Y;
        End;
      ReOpJmp :
        Pc := Pc + ReProg[Pc].X;
      ReOpNop :
        Inc(Pc);
      ReOpMark :
        Begin
          K := ReProg[Pc].X;
          Old := ReMarks[K];
          ReMarks[K] := Sp;
          If ReRun(Pc + 1, Sp) Then
          Begin
            ReRun0 := True;
            Exit;
          End;
          ReMarks[K] := Old;
          Exit;
        End;
      ReOpChk :
        If ReMarks[ReProg[Pc].X] <> Sp Then Inc(Pc) Else Exit;
      ReOpBref :
        Begin
          K := ReProg[Pc].X;
          G0 := ReCap[2 * K];
          G1 := ReCap[2 * K + 1];
          If (G0 < 0) Or (G1 < G0) Then Exit;
          N := G1 - G0;
          If Sp + N > ReLen Then Exit;
          For I := 0 To N - 1 Do
            If (ReTxt^[G0 + I] <> ReTxt^[Sp + I]) And
               ((Not ReIcase) Or (Fold[ReTxt^[G0 + I]] <> Fold[ReTxt^[Sp + I]])) Then Exit;
          Sp := Sp + N;
          Inc(Pc);
        End;
      ReOpStar :
        Begin
          Mx := ReProg[Pc].Z;
          If (Mx < 0) Or (Mx > ReLen - Sp) Then Mx := ReLen - Sp;
          N := 0;
          K := ReProg[Pc].X;
          If K <= -300 Then
          Begin
            If ReDotNl Then N := Mx
            Else While (N < Mx) And (ReTxt^[Sp + N] <> 10) Do Inc(N);
          End
          Else If K < 0 Then
          Begin
            C := -1 - K;
            While (N < Mx) And (ReTxt^[Sp + N] = C) Do Inc(N);
          End
          Else
            While (N < Mx) And ReGetBit(K, ReTxt^[Sp + N]) Do Inc(N);
          If N < ReProg[Pc].Y Then Exit;
          I := N;
          While I >= ReProg[Pc].Y Do
          Begin
            If ReRun(Pc + 1, Sp + I) Then
            Begin
              ReRun0 := True;
              Exit;
            End;
            If ReAbort Then Exit;
            Dec(I);
          End;
          Exit;
        End;
      ReOpMatch :
        Begin
          ReCap[1] := Sp;
          ReRun0 := True;
          Exit;
        End;
    Else
      Exit;
    End;
  End;
End;

Function ReRun(Pc0, Sp0 : LongInt) : Boolean;
Begin
  ReRun := False;
  If ReAbort Then Exit;
  Inc(ReDepth);
  If ReDepth > 2500 Then ReAbort := True
  Else ReRun := ReRun0(Pc0, Sp0);
  Dec(ReDepth);
End;

{ cherche le programme Prog dans le texte Base[0..Len-1] a partir de From ;
  Vrai si trouve : ReCap[0], ReCap[1] = debut et fin }
Function ReSearch(Prog, Base, Len, From : LongInt) : Boolean;
Var S, K, FirstC, FirstS : LongInt;
Begin
  ReTxt := Pointer(Base);
  ReLen := Len;
  ReSearch := False;
  FirstC := -1; FirstS := -1;
  If ReProg[Prog + 1].Op = ReOpChar Then FirstC := ReProg[Prog + 1].C
  Else If ReProg[Prog + 1].Op = ReOpSet Then FirstS := ReProg[Prog + 1].X;
  S := From;
  While S <= Len Do
  Begin
    If FirstC >= 0 Then
    Begin
      While (S < Len) And (ReTxt^[S] <> FirstC) Do Inc(S);
      If S >= Len Then Break;
    End
    Else If FirstS >= 0 Then
    Begin
      While (S < Len) And Not ReGetBit(FirstS, ReTxt^[S]) Do Inc(S);
      If S >= Len Then Break;
    End;
    For K := 0 To 19 Do ReCap[K] := -1;
    ReSteps := 0;
    ReDepth := 0;
    ReAbort := False;
    If ReRun(Prog, S) Then
    Begin
      ReSearch := True;
      Exit;
    End;
    Inc(S);
    If ReYield And ((S And 4095) = 0) Then WYield;
  End;
End;

{ ==================================================================== }
{ Masques de noms de fichiers                                           }
{ ==================================================================== }

{ * et ? ; les deux textes en minuscules }
Function WildMatch(Const G, S : String) : Boolean;
Var Gi, Si, StarG, StarS : LongInt;
Begin
  Gi := 1; Si := 1; StarG := 0; StarS := 0;
  While Si <= Length(S) Do
  Begin
    If (Gi <= Length(G)) And ((G[Gi] = '?') Or (G[Gi] = S[Si])) Then
    Begin
      Inc(Gi);
      Inc(Si);
    End
    Else If (Gi <= Length(G)) And (G[Gi] = '*') Then
    Begin
      StarG := Gi;
      StarS := Si;
      Inc(Gi);
    End
    Else If StarG > 0 Then
    Begin
      Gi := StarG + 1;
      Inc(StarS);
      Si := StarS;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (Gi <= Length(G)) And (G[Gi] = '*') Do Inc(Gi);
  { "*.*" accepte aussi un nom sans point (comme OS/2) }
  If (Gi = Length(G)) And (G[Gi] = '.') And (Gi > 1) And (G[Gi - 1] = '*') And (Pos('.', S) = 0) Then
  Begin
    WildMatch := True;
    Exit;
  End;
  If (Gi + 1 = Length(G)) And (G[Gi] = '.') And (G[Gi + 1] = '*') And (Pos('.', S) = 0) Then Gi := Length(G) + 1;
  WildMatch := Gi > Length(G);
End;

Var
  MskInc, MskExc : Array[0..31] Of String[63];
  MskNInc, MskNExc : LongInt;

Procedure MaskParse(S : String);
Var K : LongInt; T : String;
Begin
  MskNInc := 0; MskNExc := 0;
  S := S + '|';
  T := '';
  For K := 1 To Length(S) Do
    If (S[K] = '|') Or (S[K] = ';') Then
    Begin
      T := LoStr(Trim(T));
      If (T <> '') And (T[1] = '-') Then
      Begin
        Delete(T, 1, 1);
        T := Trim(T);
        If (T <> '') And (MskNExc < 32) Then
        Begin
          MskExc[MskNExc] := T;
          Inc(MskNExc);
        End;
      End
      Else If (T <> '') And (MskNInc < 32) Then
      Begin
        MskInc[MskNInc] := T;
        Inc(MskNInc);
      End;
      T := '';
    End
    Else T := T + S[K];
End;

Function MaskOk(Const Nm : String) : Boolean;
Var K : LongInt; L : String;
Begin
  L := LoStr(Nm);
  MaskOk := False;
  For K := 0 To MskNExc - 1 Do
    If WildMatch(MskExc[K], L) Then Exit;
  If MskNInc = 0 Then
  Begin
    MaskOk := True;
    Exit;
  End;
  For K := 0 To MskNInc - 1 Do
    If WildMatch(MskInc[K], L) Then
    Begin
      MaskOk := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Encodages                                                             }
{ ==================================================================== }

Function EncName(E : LongInt) : String;
Begin
  Case E Of
    E_ANSI : EncName := 'ANSI';
    E_UTF8 : EncName := 'UTF8';
    E_UTF8B : EncName := 'UTF8BOM';
    E_U16LE : EncName := 'UTF16LE';
    E_U16BE : EncName := 'UTF16BE';
    E_BIN : EncName := TL('Binaire', 'Binary');
  Else
    EncName := '';
  End;
End;

{ UTF-8 valide (et au moins un caractere de plus de 7 bits) ? }
Function IsUtf8(B : PBytes; N : LongInt) : Boolean;
Var I, C, Need, K : LongInt; Hi : Boolean;
Begin
  IsUtf8 := False;
  Hi := False;
  I := 0;
  While I < N Do
  Begin
    C := B^[I];
    If C < $80 Then Inc(I)
    Else
    Begin
      If (C And $E0) = $C0 Then Need := 1
      Else If (C And $F0) = $E0 Then Need := 2
      Else If (C And $F8) = $F0 Then Need := 3
      Else Exit;
      If C < $C2 Then Exit;
      { sequence coupee en fin de morceau : acceptee }
      If I + Need >= N Then
      Begin
        IsUtf8 := Hi Or True;
        Exit;
      End;
      For K := 1 To Need Do
        If (B^[I + K] And $C0) <> $80 Then Exit;
      Hi := True;
      I := I + Need + 1;
    End;
  End;
  IsUtf8 := Hi;
End;

Function Detect(B : PBytes; N : LongInt; ForceUtf8 : Boolean) : LongInt;
Var I, M : LongInt;
Begin
  If (N >= 3) And (B^[0] = $EF) And (B^[1] = $BB) And (B^[2] = $BF) Then
  Begin
    Detect := E_UTF8B;
    Exit;
  End;
  If (N >= 2) And (B^[0] = $FF) And (B^[1] = $FE) Then
  Begin
    Detect := E_U16LE;
    Exit;
  End;
  If (N >= 2) And (B^[0] = $FE) And (B^[1] = $FF) Then
  Begin
    Detect := E_U16BE;
    Exit;
  End;
  M := MinI(N, 65536);
  For I := 0 To M - 1 Do
    If B^[I] = 0 Then
    Begin
      Detect := E_BIN;
      Exit;
    End;
  If ForceUtf8 Or IsUtf8(B, N) Then Detect := E_UTF8 Else Detect := E_ANSI;
End;

{ UTF-8 -> page 850 ; renvoie la longueur }
Function DecUtf8(Src, Dst : PBytes; N : LongInt; Var Lossy : Boolean) : LongInt;
Var I, J, C, U, K, Need : LongInt; Ok : Boolean;
Begin
  I := 0; J := 0;
  While I < N Do
  Begin
    C := Src^[I];
    If C < $80 Then
    Begin
      Dst^[J] := C;
      Inc(I);
    End
    Else
    Begin
      Need := -1; U := 0;
      If (C And $E0) = $C0 Then
      Begin
        U := C And $1F; Need := 1;
      End
      Else If (C And $F0) = $E0 Then
      Begin
        U := C And $0F; Need := 2;
      End
      Else If (C And $F8) = $F0 Then
      Begin
        U := C And 7; Need := 3;
      End;
      Ok := (Need > 0) And (I + Need < N);
      If Ok Then
        For K := 1 To Need Do
          If (Src^[I + K] And $C0) <> $80 Then Ok := False
          Else U := (U Shl 6) Or (Src^[I + K] And $3F);
      If Ok Then
      Begin
        Dst^[J] := UniTo850(U, Lossy);
        I := I + Need + 1;
      End
      Else
      Begin
        Dst^[J] := Ord('?');
        Lossy := True;
        Inc(I);
      End;
    End;
    Inc(J);
  End;
  DecUtf8 := J;
End;

{ UTF-16 (LE ou BE) -> page 850 ; renvoie la longueur }
Function DecUtf16(Src, Dst : PBytes; N : LongInt; Be : Boolean; Var Lossy : Boolean) : LongInt;
Var I, J, U : LongInt;
Begin
  I := 0; J := 0;
  While I + 1 < N Do
  Begin
    If Be Then U := (Src^[I] Shl 8) Or Src^[I + 1] Else U := Src^[I] Or (Src^[I + 1] Shl 8);
    I := I + 2;
    If (U >= $D800) And (U <= $DBFF) Then
    Begin
      { paire de substitution : caractere hors de la page 850 }
      If I + 1 < N Then I := I + 2;
      Dst^[J] := Ord('?');
      Lossy := True;
    End
    Else Dst^[J] := UniTo850(U, Lossy);
    Inc(J);
  End;
  If I < N Then Lossy := True;
  DecUtf16 := J;
End;

{ page 850 -> encodage E (marque d'ordre comprise) ; -1 si Max est depasse }
Function Encode(Src, Dst : PBytes; N, E, Max : LongInt) : LongInt;
Var I, J, C, U : LongInt;
Begin
  Encode := -1;
  J := 0;
  If E = E_UTF8B Then
  Begin
    Dst^[0] := $EF; Dst^[1] := $BB; Dst^[2] := $BF; J := 3;
  End
  Else If E = E_U16LE Then
  Begin
    Dst^[0] := $FF; Dst^[1] := $FE; J := 2;
  End
  Else If E = E_U16BE Then
  Begin
    Dst^[0] := $FE; Dst^[1] := $FF; J := 2;
  End;
  For I := 0 To N - 1 Do
  Begin
    If J + 4 > Max Then Exit;
    C := Src^[I];
    If C < 128 Then U := C Else U := U850[C];
    If (E = E_UTF8) Or (E = E_UTF8B) Then
    Begin
      If U < $80 Then
      Begin
        Dst^[J] := U; Inc(J);
      End
      Else If U < $800 Then
      Begin
        Dst^[J] := $C0 Or (U Shr 6); Dst^[J + 1] := $80 Or (U And $3F); J := J + 2;
      End
      Else
      Begin
        Dst^[J] := $E0 Or (U Shr 12); Dst^[J + 1] := $80 Or ((U Shr 6) And $3F);
        Dst^[J + 2] := $80 Or (U And $3F); J := J + 3;
      End;
    End
    Else If E = E_U16LE Then
    Begin
      Dst^[J] := U And 255; Dst^[J + 1] := U Shr 8; J := J + 2;
    End
    Else If E = E_U16BE Then
    Begin
      Dst^[J] := U Shr 8; Dst^[J + 1] := U And 255; J := J + 2;
    End
    Else
    Begin
      Dst^[J] := C; Inc(J);
    End;
  End;
  Encode := J;
End;

{ ==================================================================== }
{ Recherche dans les fichiers (fil de travail)                          }
{ ==================================================================== }

Var
  { parametres du travail (copies avant le lancement du fil) }
  PRoots, PSearch, PRepl : String;
  PRegex, PCase, PDotNl, PBackup, PUtf8, PSubdirs, PHidden, PSys, PBinary, PNameRx, PReplace : Boolean;
  PSizeMode, PSizeKB : LongInt;
  ProgS, ProgX, ProgN : LongInt;     { programmes : recherche, dossiers exclus, noms (-1 : aucun) }
  TxPat : String;                    { texte simple (minuscules si la casse est ignoree) }
  { etat du travail (lu par la fenetre a la minuterie) }
  WState : LongInt;                  { 0 repos, 1 en cours, 2 termine }
  WStop : Boolean;
  WCur : String;                     { dossier en cours }
  WLastY : LongInt;
  StFiles, StSkip, StMatch, StFound, StRepl, StDirs, StErr : LongInt;
  NFil, NHit, NHitPub : LongInt;
  HitFull : Boolean;
  { memoire }
  FilBase, HitBase, DirBase, EntBase, FOrdBase, HOrdBase : LongInt;
  SBuf, SDec, ROut, REnc : PBytes;
  WZ : Array[0..511] Of Byte;        { noms ASCIIZ du fil de travail }
  WFind : Array[0..4095] Of Byte;
  DirN, EntN : LongInt;
  { fichier en cours }
  CurF, CurCnt, CurEnc : LongInt;
  ChunkSz : LongInt;                 { morceau lu (BufMax ; plus petit pour les essais) }
  OutN : LongInt;
  OutOver : Boolean;

Function FR(I : LongInt) : PFil;
Begin
  FR := Pointer(FilBase + I * SizeOf(TFil));
End;

Function HR(I : LongInt) : PHit;
Begin
  HR := Pointer(HitBase + I * SizeOf(THit));
End;

Function DR(I : LongInt) : PStr;
Begin
  DR := Pointer(DirBase + I * 256);
End;

Function ER(I : LongInt) : PEnt;
Begin
  ER := Pointer(EntBase + I * SizeOf(TEnt));
End;

Function FOrd(I : LongInt) : PLong;
Begin
  FOrd := Pointer(FOrdBase + I * 4);
End;

Function HOrd(I : LongInt) : PLong;
Begin
  HOrd := Pointer(HOrdBase + I * 4);
End;

{ ceder le processeur toutes les 15 ms : un programme de PM n'est pas
  preempte ; sans cela, la souris et le bureau figeraient }
Procedure WYield;
Var T : LongInt;
Begin
  T := MsCount;
  If (T - WLastY >= 15) Or (T < WLastY) Then
  Begin
    Dummy := DosSleep(0);
    WLastY := MsCount;
  End;
End;

Function WName(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@WZ), S);
  WName := LongInt(@WZ);
End;

Function JoinPath(Const D, N : String) : String;
Begin
  If (D <> '') And (D[Length(D)] = '\') Then JoinPath := D + N Else JoinPath := D + '\' + N;
End;

{ correspondance suivante dans T[0..Len-1] a partir de From }
Function FindNext(T, Len, From : LongInt; Var MS, ME : LongInt) : Boolean;
Var I, J, M, C0 : LongInt; P : PBytes; Ok : Boolean;
Begin
  FindNext := False;
  If PRegex Then
  Begin
    If ReSearch(ProgS, T, Len, From) Then
    Begin
      MS := ReCap[0];
      ME := ReCap[1];
      FindNext := True;
    End;
    Exit;
  End;
  P := Pointer(T);
  M := Length(TxPat);
  If M = 0 Then Exit;
  C0 := Ord(TxPat[1]);
  I := From;
  While I + M <= Len Do
  Begin
    If PCase Then Ok := P^[I] = C0 Else Ok := Fold[P^[I]] = C0;
    If Ok Then
    Begin
      J := 1;
      If PCase Then
        While (J < M) And (P^[I + J] = Ord(TxPat[J + 1])) Do Inc(J)
      Else
        While (J < M) And (Fold[P^[I + J]] = Ord(TxPat[J + 1])) Do Inc(J);
      If J = M Then
      Begin
        MS := I;
        ME := I + M;
        FindNext := True;
        Exit;
      End;
    End;
    Inc(I);
    If (I And 65535) = 0 Then WYield;
  End;
End;

{ ajoute une correspondance de la vue Contenu }
Procedure AddHit(T : PBytes; LS, LL, Line, MC, ML : LongInt);
Var H : PHit; St, K, C : LongInt; S : String;
Begin
  If NHit >= MaxHit Then
  Begin
    HitFull := True;
    Exit;
  End;
  H := HR(NHit);
  H^.F := CurF;
  H^.Line := Line;
  H^.Col := MC + 1;
  St := 0;
  If MC > 28 Then St := MC - 20;
  If St > 0 Then S := '..' Else S := '';
  K := St;
  While (K < LL) And (Length(S) < 99) Do
  Begin
    C := T^[LS + K];
    If C = 9 Then C := 32
    Else If C < 32 Then C := Ord('.');
    S := S + Chr(C);
    Inc(K);
  End;
  H^.Txt := S;
  H^.MOff := MC - St + 1;
  If St > 0 Then H^.MOff := H^.MOff + 2;
  If ML > LL - MC Then ML := LL - MC;
  H^.MLen := ML;
  Inc(NHit);
End;

Procedure OutPut(C : LongInt);
Begin
  If OutN >= OutMax Then
  Begin
    OutOver := True;
    Exit;
  End;
  ROut^[OutN] := C;
  Inc(OutN);
End;

Procedure OutCopy(T : PBytes; A, B : LongInt);
Var K : LongInt;
Begin
  If OutN + (B - A) > OutMax Then
  Begin
    OutOver := True;
    Exit;
  End;
  For K := A To B - 1 Do ROut^[OutN + K - A] := T^[K];
  OutN := OutN + (B - A);
End;

{ texte de remplacement (expression reguliere : $n, \n, \t, \r, $$) ;
  T est le texte ou la correspondance a ete trouvee (ReCap) }
Procedure OutRepl(T : PBytes; Base : LongInt);
Var K, G, A, B : LongInt; Ch : Char;
Begin
  If Not PRegex Then
  Begin
    For K := 1 To Length(PRepl) Do OutPut(Ord(PRepl[K]));
    Exit;
  End;
  K := 1;
  While K <= Length(PRepl) Do
  Begin
    Ch := PRepl[K];
    G := -1;
    If ((Ch = '$') Or (Ch = '\')) And (K < Length(PRepl)) And (PRepl[K + 1] >= '0') And (PRepl[K + 1] <= '9') Then
    Begin
      G := Ord(PRepl[K + 1]) - 48;
      K := K + 2;
      A := ReCap[2 * G]; B := ReCap[2 * G + 1];
      If (A >= 0) And (B >= A) Then OutCopy(T, Base + A, Base + B);
    End
    Else If (Ch = '\') And (K < Length(PRepl)) Then
    Begin
      Ch := PRepl[K + 1];
      K := K + 2;
      If Ch = 'n' Then
      Begin
        OutPut(13); OutPut(10);
      End
      Else If Ch = 't' Then OutPut(9)
      Else If Ch = 'r' Then OutPut(13)
      Else OutPut(Ord(Ch));
    End
    Else If (Ch = '$') And (K < Length(PRepl)) And (PRepl[K + 1] = '$') Then
    Begin
      OutPut(36);
      K := K + 2;
    End
    Else
    Begin
      OutPut(Ord(Ch));
      Inc(K);
    End;
  End;
End;

{ cherche (et remplace si Rep) dans le texte T[0..TL-1] ; Line : numero de
  la premiere ligne, mis a jour }
Procedure ProcessText(T : PBytes; TL : LongInt; Var Line : LongInt; Rep : Boolean);
Var P, E, LL, From, MS, ME, Last, LS, LNo, Q, LE : LongInt;
Begin
  Last := 0;
  If PDotNl Then
  Begin
    { tout le texte d'un coup : une correspondance peut couvrir plusieurs lignes }
    ReMulti := True; ReDotNl := True;
    From := 0; LS := 0; LNo := Line; Q := 0;
    While (From <= TL) And FindNext(LongInt(T), TL, From, MS, ME) Do
    Begin
      While Q < MS Do
      Begin
        If T^[Q] = 10 Then
        Begin
          Inc(LNo);
          LS := Q + 1;
        End;
        Inc(Q);
      End;
      LE := LS;
      While (LE < TL) And (T^[LE] <> 10) Do Inc(LE);
      If (LE > LS) And (T^[LE - 1] = 13) Then Dec(LE);
      Inc(CurCnt);
      AddHit(T, LS, LE - LS, LNo, MS - LS, ME - MS);
      If Rep Then
      Begin
        OutCopy(T, Last, MS);
        OutRepl(T, 0);
        Last := ME;
      End;
      If ME = MS Then From := ME + 1 Else From := ME;
      If WStop Then Break;
    End;
    While Q < TL Do
    Begin
      If T^[Q] = 10 Then Inc(LNo);
      Inc(Q);
    End;
    If (TL > 0) And (T^[TL - 1] <> 10) Then Inc(LNo);
    Line := LNo;
  End
  Else
  Begin
    ReMulti := False; ReDotNl := False;
    P := 0;
    While P < TL Do
    Begin
      E := P;
      While (E < TL) And (T^[E] <> 10) Do Inc(E);
      LL := E - P;
      If (LL > 0) And (T^[P + LL - 1] = 13) Then Dec(LL);
      From := 0;
      While (From <= LL) And FindNext(LongInt(T) + P, LL, From, MS, ME) Do
      Begin
        Inc(CurCnt);
        AddHit(T, P, LL, Line, MS, ME - MS);
        If Rep Then
        Begin
          OutCopy(T, Last, P + MS);
          OutRepl(T, P);
          Last := P + ME;
        End;
        If ME = MS Then From := ME + 1 Else From := ME;
      End;
      P := E + 1;
      Inc(Line);
      If WStop Then Break;
      WYield;
    End;
  End;
  If Rep Then OutCopy(T, Last, TL);
End;

{ nouveau fichier des resultats (publie seulement s'il est garde) }
Procedure FileBegin(Const Path : String; Size, DT : LongInt);
Var F : PFil; K : LongInt;
Begin
  F := FR(NFil);
  F^.Path := Path;
  K := Length(Path);
  While (K > 0) And (Path[K] <> '\') And (Path[K] <> ':') Do Dec(K);
  F^.NmPos := K + 1;
  F^.Size := Size;
  F^.DT := DT;
  F^.Cnt := 0;
  F^.Enc := E_NONE;
  F^.Flg := 0;
  CurF := NFil;
  CurCnt := 0;
End;

Procedure FilePublish(Keep : Boolean);
Begin
  If Keep Then
  Begin
    FR(CurF)^.Cnt := CurCnt;
    If CurCnt > 0 Then
    Begin
      Inc(StFound);
      StMatch := StMatch + CurCnt;
    End;
    Inc(NFil);
    NHitPub := NHit;
  End
  Else NHit := NHitPub;
End;

{ ecrit un fichier ; 0 ou code d'erreur }
Function WriteFile(Const Path : String; B : PBytes; N : LongInt) : LongInt;
Var H, Act, R, W, K, Part : LongInt;
Begin
  H := 0; Act := 0;
  R := DosOpen(WName(Path), LongInt(@H), LongInt(@Act), N, 0, $12, $41, 0);
  If R <> 0 Then
  Begin
    WriteFile := R;
    Exit;
  End;
  K := 0;
  While (K < N) And (R = 0) Do
  Begin
    Part := MinI(65536, N - K);
    W := 0;
    R := DosWrite(H, LongInt(B) + K, Part, LongInt(@W));
    If (R = 0) And (W <> Part) Then R := 39;
    K := K + Part;
    WYield;
  End;
  Dummy := DosClose(H);
  WriteFile := R;
End;

{ remplacement dans un fichier lu en entier (SBuf[0..N-1]) }
Procedure ReplaceFile(Const Path : String; N : LongInt);
Var Start, TL, Line, R, M, H2, Act : LongInt; T : PBytes; Lossy : Boolean; Bak : String;
Begin
  Lossy := False;
  Start := 0;
  If CurEnc = E_UTF8B Then Start := 3
  Else If (CurEnc = E_U16LE) Or (CurEnc = E_U16BE) Then Start := 2;
  If (CurEnc = E_UTF8) Or (CurEnc = E_UTF8B) Then
  Begin
    TL := DecUtf8(Pointer(LongInt(SBuf) + Start), SDec, N - Start, Lossy);
    T := SDec;
  End
  Else If (CurEnc = E_U16LE) Or (CurEnc = E_U16BE) Then
  Begin
    TL := DecUtf16(Pointer(LongInt(SBuf) + Start), SDec, N - Start, CurEnc = E_U16BE, Lossy);
    T := SDec;
  End
  Else
  Begin
    TL := N;
    T := SBuf;
  End;
  OutN := 0; OutOver := False;
  Line := 1;
  { un fichier qu'on ne pourrait pas reecrire tel quel : recherche seule }
  ProcessText(T, TL, Line, Not Lossy);
  If CurCnt = 0 Then Exit;
  If Lossy Or OutOver Or WStop Then
  Begin
    FR(CurF)^.Flg := FR(CurF)^.Flg Or 2;
    Inc(StSkip);
    Exit;
  End;
  If (CurEnc = E_ANSI) Then M := OutN
  Else
  Begin
    M := Encode(ROut, REnc, OutN, CurEnc, EncMax);
    If M < 0 Then
    Begin
      FR(CurF)^.Flg := FR(CurF)^.Flg Or 2;
      Inc(StSkip);
      Exit;
    End;
  End;
  { le fichier peut-il etre ecrit (support en lecture seule, comme les
    fichiers du CD d'OS2-Zero en direct) ? Sinon : ni copie, ni ecriture }
  H2 := 0; Act := 0;
  R := DosOpen(WName(Path), LongInt(@H2), LongInt(@Act), 0, 0, 1, $41, 0);
  If R <> 0 Then
  Begin
    FR(CurF)^.Flg := FR(CurF)^.Flg Or 4;
    Inc(StErr);
    Exit;
  End;
  Dummy := DosClose(H2);
  If PBackup Then
  Begin
    Bak := Path + '.BAK';
    PutZ(LongInt(@WFind), Bak);
    R := DosCopy(WName(Path), LongInt(@WFind), 1);
    If R <> 0 Then
    Begin
      { systeme de fichiers en 8.3 : NOM.BAK }
      Bak := Path;
      While (Length(Bak) > 0) And (Bak[Length(Bak)] <> '.') And (Bak[Length(Bak)] <> '\') Do
        Delete(Bak, Length(Bak), 1);
      If (Bak <> '') And (Bak[Length(Bak)] = '.') Then Bak := Bak + 'BAK' Else Bak := Path + '.BAK';
      PutZ(LongInt(@WFind), Bak);
      R := DosCopy(WName(Path), LongInt(@WFind), 1);
    End;
    If R <> 0 Then
    Begin
      FR(CurF)^.Flg := FR(CurF)^.Flg Or 4;
      Inc(StErr);
      Exit;
    End;
  End;
  If CurEnc = E_ANSI Then R := WriteFile(Path, ROut, OutN) Else R := WriteFile(Path, REnc, M);
  If R = 0 Then
  Begin
    FR(CurF)^.Flg := FR(CurF)^.Flg Or 1;
    Inc(StRepl);
  End
  Else
  Begin
    FR(CurF)^.Flg := FR(CurF)^.Flg Or 4;
    Inc(StErr);
  End;
End;

{ un fichier : recherche (et remplacement) }
Procedure DoFile(Const Path : String; Size, DT : LongInt);
Var H, Act, R, Got, N, Carry, Start, Cut, I, TL, Line, Req : LongInt;
    First, Eof, Lossy, Keep : Boolean; T : PBytes;
Begin
  FileBegin(Path, Size, DT);
  Inc(StFiles);
  If (PSearch = '') Then
  Begin
    { liste des fichiers seulement }
    FilePublish(True);
    Exit;
  End;
  H := 0; Act := 0;
  R := DosOpen(WName(Path), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0);
  If R <> 0 Then
  Begin
    Inc(StSkip);
    Dec(StFiles);
    FilePublish(False);
    Exit;
  End;
  Keep := True;
  First := True; Eof := False; Carry := 0; Line := 1; CurEnc := E_ANSI;
  Repeat
    Req := ChunkSz - Carry;
    Got := 0;
    R := DosRead(H, LongInt(SBuf) + Carry, Req, LongInt(@Got));
    If R <> 0 Then Got := 0;
    Eof := Got < Req;
    N := Carry + Got;
    If N = 0 Then Break;
    Start := 0;
    If First Then
    Begin
      First := False;
      CurEnc := Detect(SBuf, N, PUtf8);
      FR(CurF)^.Enc := CurEnc;
      If (CurEnc = E_BIN) And Not PBinary Then
      Begin
        Keep := False;
        Inc(StSkip);
        Dec(StFiles);
        Break;
      End;
      If PReplace And Eof Then
      Begin
        { fichier entier en memoire : remplacement possible }
        If CurEnc = E_BIN Then
        Begin
          Line := 1;
          ReMulti := False;
          ProcessText(SBuf, N, Line, False);
          If CurCnt > 0 Then
          Begin
            FR(CurF)^.Flg := FR(CurF)^.Flg Or 2;
            Inc(StSkip);
          End;
        End
        Else ReplaceFile(Path, N);
        Break;
      End;
      If PReplace Then
        FR(CurF)^.Flg := FR(CurF)^.Flg Or 8;   { trop grand : recherche seule }
      If CurEnc = E_UTF8B Then Start := 3
      Else If (CurEnc = E_U16LE) Or (CurEnc = E_U16BE) Then Start := 2;
    End;
    { coupe apres le dernier saut de ligne (le reste passe au morceau suivant) }
    Cut := N;
    If Not Eof Then
    Begin
      If CurEnc = E_U16LE Then
      Begin
        I := N - 2;
        If ((I - Start) And 1) <> 0 Then Dec(I);
        While (I >= Start) And Not ((SBuf^[I] = 10) And (SBuf^[I + 1] = 0)) Do I := I - 2;
        If I >= Start Then Cut := I + 2;
      End
      Else If CurEnc = E_U16BE Then
      Begin
        I := N - 2;
        If ((I - Start) And 1) <> 0 Then Dec(I);
        While (I >= Start) And Not ((SBuf^[I] = 0) And (SBuf^[I + 1] = 10)) Do I := I - 2;
        If I >= Start Then Cut := I + 2;
      End
      Else
      Begin
        I := N - 1;
        While (I >= Start) And (SBuf^[I] <> 10) Do Dec(I);
        If I >= Start Then Cut := I + 1;
      End;
    End;
    Lossy := False;
    If (CurEnc = E_UTF8) Or (CurEnc = E_UTF8B) Then
    Begin
      TL := DecUtf8(Pointer(LongInt(SBuf) + Start), SDec, Cut - Start, Lossy);
      T := SDec;
    End
    Else If (CurEnc = E_U16LE) Or (CurEnc = E_U16BE) Then
    Begin
      TL := DecUtf16(Pointer(LongInt(SBuf) + Start), SDec, Cut - Start, CurEnc = E_U16BE, Lossy);
      T := SDec;
    End
    Else
    Begin
      TL := Cut - Start;
      T := Pointer(LongInt(SBuf) + Start);
    End;
    ProcessText(T, TL, Line, False);
    Carry := N - Cut;
    For I := 0 To Carry - 1 Do SBuf^[I] := SBuf^[Cut + I];
    WYield;
  Until (Eof And (Carry = 0)) Or WStop;
  Dummy := DosClose(H);
  If PReplace And ((FR(CurF)^.Flg And 8) <> 0) And (CurCnt > 0) Then Inc(StSkip);
  FilePublish(Keep And (CurCnt > 0));
End;

{ le fichier passe-t-il les filtres (nom, taille, attributs) ? }
Function FileWanted(Const Nm : String; Size, Attr : LongInt) : Boolean;
Begin
  FileWanted := False;
  If ProgN >= 0 Then
  Begin
    ReMulti := False; ReDotNl := False;
    PutZ(LongInt(@WFind) + 2048, Nm);
    If Not ReSearch(ProgN, LongInt(@WFind) + 2048, Length(Nm), 0) Then Exit;
  End
  Else If Not MaskOk(Nm) Then Exit;
  If (((Attr And 2) <> 0) And Not PHidden) Or (((Attr And 4) <> 0) And Not PSys) Then
  Begin
    Inc(StSkip);
    Exit;
  End;
  If ((PSizeMode = 1) And (Size >= PSizeKB * 1024)) Or ((PSizeMode = 2) And (Size <= PSizeKB * 1024)) Then
  Begin
    Inc(StSkip);
    Exit;
  End;
  FileWanted := True;
End;

Function DirWanted(Const Nm : String; Attr : LongInt) : Boolean;
Begin
  DirWanted := False;
  If (((Attr And 2) <> 0) And Not PHidden) Or (((Attr And 4) <> 0) And Not PSys) Then Exit;
  If ProgX >= 0 Then
  Begin
    ReMulti := False; ReDotNl := False;
    PutZ(LongInt(@WFind) + 2048, Nm);
    If ReSearch(ProgX, LongInt(@WFind) + 2048, Length(Nm), 0) Then Exit;
  End;
  DirWanted := True;
End;

{ un dossier : ses fichiers, puis ses sous-dossiers sur la pile }
Procedure DoDir(Const D : String);
Var H, C, Off, A, K, R, NSub, Sz, Dt : LongInt; S : String; E : PEnt;
Begin
  WCur := D;
  Inc(StDirs);
  EntN := 0;
  H := -1; C := 100;
  R := DosFindFirst(WName(JoinPath(D, '*')), LongInt(@H), $37, LongInt(@WFind), 2048, LongInt(@C), 1);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := RdL(LongInt(@WFind) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@WFind) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@WFind) + Off + 29 + K));
      Sz := RdL(LongInt(@WFind) + Off + 16);
      Dt := (RdW(LongInt(@WFind) + Off + 12) Shl 16) Or RdW(LongInt(@WFind) + Off + 14);
      If (S <> '.') And (S <> '..') And (S <> '') And (EntN < MaxEnt) Then
      Begin
        E := ER(EntN);
        E^.Nm := S; E^.Attr := A; E^.Size := Sz; E^.DT := Dt;
        Inc(EntN);
      End;
      Dec(C);
      If RdL(LongInt(@WFind) + Off) = 0 Then C := 0
      Else Off := Off + RdL(LongInt(@WFind) + Off);
    End;
    C := 100;
    R := DosFindNext(H, LongInt(@WFind), 2048, LongInt(@C));
    WYield;
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  { fichiers }
  For K := 0 To EntN - 1 Do
  Begin
    If WStop Then Exit;
    E := ER(K);
    If ((E^.Attr And $10) = 0) And (NFil < MaxFil) And (Length(D) + Length(E^.Nm) < 254) Then
      If FileWanted(E^.Nm, E^.Size, E^.Attr) Then DoFile(JoinPath(D, E^.Nm), E^.Size, E^.DT);
    WYield;
  End;
  { sous-dossiers : empiles a l'envers (traites dans l'ordre) }
  If Not PSubdirs Then Exit;
  NSub := 0;
  For K := EntN - 1 DownTo 0 Do
  Begin
    E := ER(K);
    If ((E^.Attr And $10) <> 0) And (DirN < MaxDirs) And (Length(D) + Length(E^.Nm) < 250) Then
      If DirWanted(E^.Nm, E^.Attr) Then
      Begin
        DR(DirN)^ := JoinPath(D, E^.Nm);
        Inc(DirN);
        Inc(NSub);
      End;
  End;
End;

{ element d'une racine : dossier, unite ou fichier }
Procedure DoRoot(S : String);
Var H, C, R, A : LongInt;
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  If Length(S) > 3 Then
  Begin
    H := -1; C := 1;
    R := DosFindFirst(WName(S), LongInt(@H), $37, LongInt(@WFind), 2048, LongInt(@C), 1);
    If H <> -1 Then Dummy := DosFindClose(H);
    If (R <> 0) Or (C = 0) Then
    Begin
      Inc(StErr);
      Exit;
    End;
    A := RdL(LongInt(@WFind) + 24);
    If (A And $10) = 0 Then
    Begin
      { un fichier nomme : cherche sans filtre de nom }
      If NFil < MaxFil Then
        DoFile(S, RdL(LongInt(@WFind) + 16), (RdW(LongInt(@WFind) + 12) Shl 16) Or RdW(LongInt(@WFind) + 14));
      Exit;
    End;
  End;
  DirN := 0;
  DR(0)^ := S;
  DirN := 1;
  While (DirN > 0) And Not WStop Do
  Begin
    Dec(DirN);
    S := DR(DirN)^;
    DoDir(S);
  End;
End;

Procedure RunSearch;
Var K : LongInt; S : String;
Begin
  WLastY := MsCount;
  ReYield := True;
  StFiles := 0; StSkip := 0; StMatch := 0; StFound := 0; StRepl := 0; StDirs := 0; StErr := 0;
  NFil := 0; NHit := 0; NHitPub := 0; HitFull := False;
  S := '';
  For K := 1 To Length(PRoots) Do
    If PRoots[K] = '|' Then
    Begin
      If Not WStop Then DoRoot(S);
      S := '';
    End
    Else S := S + PRoots[K];
  If Not WStop Then DoRoot(S);
  WCur := '';
  ReYield := False;
End;

Function WorkerThread(Arg : LongInt) : LongInt;
Begin
  RunSearch;
  WState := 2;
  WorkerThread := 0;
End;

{ prepare les programmes ; '' si tout va bien, sinon le message d'erreur }
Function Prepare(Const Names, Excl : String) : String;
Begin
  Prepare := '';
  ReReset;
  ProgS := -1; ProgX := -1; ProgN := -1;
  If PRegex And (PSearch <> '') Then
  Begin
    ProgS := ReCompile(PSearch, Not PCase);
    If ProgS < 0 Then
    Begin
      Prepare := TL('Expression de recherche : ', 'Search expression: ') + ReErr;
      Exit;
    End;
  End;
  If PCase Then TxPat := PSearch Else TxPat := LoStr(PSearch);
  If Trim(Excl) <> '' Then
  Begin
    ProgX := ReCompile(Trim(Excl), True);
    If ProgX < 0 Then
    Begin
      Prepare := TL('Dossiers exclus : ', 'Excluded folders: ') + ReErr;
      Exit;
    End;
  End;
  If PNameRx And (Trim(Names) <> '') Then
  Begin
    ProgN := ReCompile(Trim(Names), True);
    If ProgN < 0 Then
    Begin
      Prepare := TL('Noms de fichiers : ', 'File names: ') + ReErr;
      Exit;
    End;
  End;
  MaskParse(Names);
End;

Function AllocAll : Boolean;
Var P : LongInt;
Begin
  AllocAll := False;
  FilBase := 0; HitBase := 0; DirBase := 0; EntBase := 0; FOrdBase := 0; HOrdBase := 0;
  If DosAllocMem(LongInt(@FilBase), MaxFil * SizeOf(TFil), $13) <> 0 Then Exit;
  If DosAllocMem(LongInt(@HitBase), MaxHit * SizeOf(THit), $13) <> 0 Then Exit;
  If DosAllocMem(LongInt(@DirBase), MaxDirs * 256, $13) <> 0 Then Exit;
  If DosAllocMem(LongInt(@EntBase), MaxEnt * SizeOf(TEnt), $13) <> 0 Then Exit;
  If DosAllocMem(LongInt(@FOrdBase), MaxFil * 4, $13) <> 0 Then Exit;
  If DosAllocMem(LongInt(@HOrdBase), MaxHit * 4, $13) <> 0 Then Exit;
  P := 0;
  If DosAllocMem(LongInt(@P), BufMax + 16, $13) <> 0 Then Exit;
  SBuf := Pointer(P);
  P := 0;
  If DosAllocMem(LongInt(@P), BufMax + 16, $13) <> 0 Then Exit;
  SDec := Pointer(P);
  ROut := Nil; REnc := Nil;
  AllocAll := True;
End;

{ tampons du remplacement : a la premiere fois }
Function AllocRepl : Boolean;
Var P : LongInt;
Begin
  AllocRepl := True;
  If ROut <> Nil Then Exit;
  AllocRepl := False;
  P := 0;
  If DosAllocMem(LongInt(@P), OutMax + 16, $13) <> 0 Then Exit;
  ROut := Pointer(P);
  P := 0;
  If DosAllocMem(LongInt(@P), EncMax + 16, $13) <> 0 Then
  Begin
    ROut := Nil;
    Exit;
  End;
  REnc := Pointer(P);
  AllocRepl := True;
End;

{ ==================================================================== }
{ Fichier ZGREP.INI : derniers reglages et preselections                }
{ ==================================================================== }

Const
  MaxIni = 400;

Var
  IniSec, IniKey : Array[0..MaxIni - 1] Of String[47];
  IniVal : Array[0..MaxIni - 1] Of String;
  IniN : LongInt;
  IniPath, ExeDir : String;
  IoBuf : Array[0..65535] Of Byte;

Procedure IniLoad;
Var H, Act, N, K : LongInt; S, Sec : String; C : Char;

  Procedure Line;
  Var P : LongInt;
  Begin
    S := Trim(S);
    If S = '' Then Exit;
    If (S[1] = '[') And (S[Length(S)] = ']') Then
    Begin
      Sec := Copy(S, 2, Length(S) - 2);
      Exit;
    End;
    P := Pos('=', S);
    If (P > 1) And (IniN < MaxIni) And (Sec <> '') Then
    Begin
      IniSec[IniN] := Sec;
      IniKey[IniN] := Copy(S, 1, P - 1);
      IniVal[IniN] := Copy(S, P + 1, 255);
      Inc(IniN);
    End;
  End;

Begin
  IniN := 0;
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  N := 0;
  Dummy := DosRead(H, LongInt(@IoBuf), 65535, LongInt(@N));
  Dummy := DosClose(H);
  S := ''; Sec := '';
  For K := 0 To N - 1 Do
  Begin
    C := Chr(IoBuf[K]);
    If (C = #13) Or (C = #10) Then
    Begin
      Line;
      S := '';
    End
    Else If Length(S) < 255 Then S := S + C;
  End;
  Line;
End;

Procedure IniSave;
Var H, Act, N, K, J : LongInt; Sec, S : String;

  Procedure Put(Const T : String);
  Var I : LongInt;
  Begin
    For I := 1 To Length(T) Do
      If N < 65530 Then
      Begin
        IoBuf[N] := Ord(T[I]);
        Inc(N);
      End;
    IoBuf[N] := 13; IoBuf[N + 1] := 10; N := N + 2;
  End;

Begin
  N := 0;
  Put('; ZGREP.INI - Grep pour OS2Zero : derniers reglages et preselections');
  { sections dans l'ordre de leur premiere apparition }
  For K := 0 To IniN - 1 Do
  Begin
    Sec := IniSec[K];
    J := 0;
    While (J < K) And (UpStr(IniSec[J]) <> UpStr(Sec)) Do Inc(J);
    If J = K Then
    Begin
      Put('');
      Put('[' + Sec + ']');
      For J := K To IniN - 1 Do
        If UpStr(IniSec[J]) = UpStr(Sec) Then
        Begin
          S := IniKey[J] + '=' + IniVal[J];
          Put(S);
        End;
    End;
  End;
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), N, 0, $12, $41, 0) <> 0 Then Exit;
  K := 0;
  Dummy := DosWrite(H, LongInt(@IoBuf), N, LongInt(@K));
  Dummy := DosClose(H);
End;

Function IniGet(Const Sec, Key, Def : String) : String;
Var K : LongInt;
Begin
  IniGet := Def;
  For K := 0 To IniN - 1 Do
    If (UpStr(IniSec[K]) = UpStr(Sec)) And (UpStr(IniKey[K]) = UpStr(Key)) Then
    Begin
      IniGet := IniVal[K];
      Exit;
    End;
End;

Procedure IniSet(Const Sec, Key, V : String);
Var K : LongInt;
Begin
  For K := 0 To IniN - 1 Do
    If (UpStr(IniSec[K]) = UpStr(Sec)) And (UpStr(IniKey[K]) = UpStr(Key)) Then
    Begin
      IniVal[K] := V;
      Exit;
    End;
  If IniN >= MaxIni Then Exit;
  IniSec[IniN] := Sec; IniKey[IniN] := Key; IniVal[IniN] := V;
  Inc(IniN);
End;

Procedure IniDelSec(Const Sec : String);
Var K, J : LongInt;
Begin
  J := 0;
  For K := 0 To IniN - 1 Do
    If UpStr(IniSec[K]) <> UpStr(Sec) Then
    Begin
      IniSec[J] := IniSec[K]; IniKey[J] := IniKey[K]; IniVal[J] := IniVal[K];
      Inc(J);
    End;
  IniN := J;
End;

Function B01(B : Boolean) : String;
Begin
  If B Then B01 := '1' Else B01 := '0';
End;

Procedure SetSave(Const Sec : String; Const S : TSet);
Begin
  IniSet(Sec, 'Dossier', S.Path);
  IniSet(Sec, 'Chercher', S.Srch);
  IniSet(Sec, 'Remplacer', S.Repl);
  IniSet(Sec, 'Regex', B01(S.Regex));
  IniSet(Sec, 'Casse', B01(S.CaseS));
  IniSet(Sec, 'PointSautLigne', B01(S.DotNl));
  IniSet(Sec, 'Sauvegarde', B01(S.Backup));
  IniSet(Sec, 'UTF8', B01(S.Utf8));
  IniSet(Sec, 'SousDossiers', B01(S.Subdirs));
  IniSet(Sec, 'Caches', B01(S.Hidden));
  IniSet(Sec, 'Systeme', B01(S.Sys));
  IniSet(Sec, 'Binaires', B01(S.Binary));
  IniSet(Sec, 'TailleMode', IStr(S.SizeMode));
  IniSet(Sec, 'TailleKo', IStr(S.SizeKB));
  IniSet(Sec, 'ExclureDossiers', S.Excl);
  IniSet(Sec, 'Noms', S.Names);
  IniSet(Sec, 'NomsRegex', B01(S.NameRx));
End;

Procedure SetLoad(Const Sec : String; Var S : TSet);
Begin
  S.Path := IniGet(Sec, 'Dossier', S.Path);
  S.Srch := IniGet(Sec, 'Chercher', S.Srch);
  S.Repl := IniGet(Sec, 'Remplacer', S.Repl);
  S.Regex := IniGet(Sec, 'Regex', B01(S.Regex)) = '1';
  S.CaseS := IniGet(Sec, 'Casse', B01(S.CaseS)) = '1';
  S.DotNl := IniGet(Sec, 'PointSautLigne', B01(S.DotNl)) = '1';
  S.Backup := IniGet(Sec, 'Sauvegarde', B01(S.Backup)) = '1';
  S.Utf8 := IniGet(Sec, 'UTF8', B01(S.Utf8)) = '1';
  S.Subdirs := IniGet(Sec, 'SousDossiers', B01(S.Subdirs)) = '1';
  S.Hidden := IniGet(Sec, 'Caches', B01(S.Hidden)) = '1';
  S.Sys := IniGet(Sec, 'Systeme', B01(S.Sys)) = '1';
  S.Binary := IniGet(Sec, 'Binaires', B01(S.Binary)) = '1';
  S.SizeMode := SVal(IniGet(Sec, 'TailleMode', IStr(S.SizeMode))) Mod 3;
  S.SizeKB := SVal(IniGet(Sec, 'TailleKo', IStr(S.SizeKB)));
  S.Excl := IniGet(Sec, 'ExclureDossiers', S.Excl);
  S.Names := IniGet(Sec, 'Noms', S.Names);
  S.NameRx := IniGet(Sec, 'NomsRegex', B01(S.NameRx)) = '1';
End;

Procedure SetDefault(Var S : TSet);
Begin
  S.Path := 'C:\'; S.Srch := ''; S.Repl := ''; S.Excl := ''; S.Names := '';
  S.Regex := False; S.CaseS := False; S.DotNl := False; S.Backup := True; S.Utf8 := False;
  S.Subdirs := True; S.Hidden := False; S.Sys := False; S.Binary := False; S.NameRx := False;
  S.SizeMode := 0; S.SizeKB := 2000;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Const
  { zone cliente (coordonnees de haut en bas) }
  CW = 624; CH = 418;
  LX1 = 4; LX2 = 619;             { liste des resultats }
  SbW = 17;                       { barre de defilement }
  HdrH = 18; RowH = 16;
  StY = 401;                      { barre d'etat }
  { controles }
  ID_PATH = 100; ID_BROWSE = 101; ID_RRX = 102; ID_RTX = 103; ID_SRCH = 104; ID_REPL = 105;
  ID_CASE = 106; ID_DOTNL = 107; ID_BACKUP = 108; ID_UTF8 = 109; ID_SZALL = 110; ID_SZLT = 111;
  ID_SZGT = 112; ID_SZKB = 113; ID_SUB = 114; ID_HID = 115; ID_SYS = 116; ID_BIN = 117;
  ID_EXCL = 118; ID_NAMES = 119; ID_NMASK = 120; ID_NRX = 121;
  ID_BSEARCH = 130; ID_BREPL = 131; ID_BSTOP = 132; ID_BTEST = 133; ID_BPRESET = 134;
  ID_VFILES = 135; ID_VCONT = 136;
  { commandes des menus }
  cmSearch = 201; cmReplace = 202; cmStop = 203; cmBrowse = 204; cmOpen = 205; cmOpenNp = 206;
  cmOpenDir = 207; cmQuit = 208;
  cmCopyPath = 211; cmCopyName = 212; cmCopyAll = 213; cmClear = 214;
  cmRegex = 221; cmText = 222; cmCase = 223; cmDotNl = 224; cmTest = 225;
  cmVFiles = 231; cmVCont = 232; cmBig = 233;
  cmPresets = 241; cmBackup = 242; cmUtf8 = 243; cmSub = 244; cmHid = 245; cmSys = 246; cmBin = 247;
  cmHelp = 251; cmRxHelp = 252; cmAbout = 253;
  { colonnes }
  NColF = 6; NColC = 4;
  ColWF : Array[0..5] Of LongInt = (134, 64, 40, 173, 64, 120);
  ColWC : Array[0..3] Of LongInt = (134, 56, 40, 365);

Var
  Hab, Hmq, Frame, Client, MenuH, Hps, Tid, CtxMenu : LongInt;
  HPath, HBrowse, HRRx, HRTx, HSrch, HRepl, HCase, HDotNl, HBackup, HUtf8 : LongInt;
  HSzAll, HSzLt, HSzGt, HSzKB, HSub, HHid, HSys, HBin, HExcl, HNames, HNMask, HNRx : LongInt;
  HBSearch, HBRepl, HBStop, HBTest, HBPreset, HVFiles, HVCont : LongInt;
  Cur : TSet;
  View : LongInt;                 { 0 fichiers, 1 contenu }
  Big : Boolean;                  { liste agrandie (options cachees) }
  LY1, LY2 : LongInt;
  Sel, Top : LongInt;
  FSortCol, FSortDir, HSortCol, HSortDir : LongInt;
  FSorted, HSorted : LongInt;     { nombre d'elements tries (le reste dans l'ordre) }
  Running, WasStopped, LastRepl : Boolean;
  ShownF, ShownH, Phase : LongInt;
  Dragging : Boolean;
  Qmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  ArgBuf, FailBuf : Array[0..1023] Of Byte;
  ClipBuf : Array[0..32767] Of Byte;
  TmpOrdBase : LongInt;
  UFind : Array[0..4095] Of Byte;

{ --- messages --- }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Const Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShow := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Const Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(Cap, Fl);
End;

Function AppTitle : String;
Begin
  AppTitle := TL('Grep pour OS2Zero', 'Grep for OS2Zero');
End;

{ --- fichiers, programmes --- }

Function FileExists(Const N : String) : Boolean;
Var H, C, Rc : LongInt;
Begin
  H := -1; C := 1;
  Rc := DosFindFirst(Z(N), LongInt(@H), $07, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  FileExists := (Rc = 0) And (C > 0);
End;

{ dossier (ou unite) existant ? }
Function DirExists(S : String) : Boolean;
Var H, C, Rc, D, Map : LongInt;
Begin
  DirExists := False;
  S := Trim(S);
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Length(S) = 3) And (S[2] = ':') And (S[3] = '\') Then
  Begin
    D := 0; Map := 0;
    Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
    D := Ord(UpCase(S[1])) - 65;
    DirExists := (D >= 0) And (D < 26) And ((Map And (1 Shl D)) <> 0);
    Exit;
  End;
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  H := -1; C := 1;
  Rc := DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  DirExists := (Rc = 0) And (C > 0) And ((RdL(LongInt(@UFind) + 24) And $10) <> 0);
End;

Function AppPath(Const N : String) : String;
Begin
  AppPath := '';
  If FileExists('C:\' + N) Then AppPath := 'C:\' + N
  Else If (ExeDir <> '') And FileExists(ExeDir + N) Then AppPath := ExeDir + N;
End;

Function QArg(Const S : String) : String;
Begin
  If (Pos(' ', S) > 0) And (Copy(S, 1, 1) <> '"') Then QArg := '"' + S + '"' Else QArg := S;
End;

{ application de PM dans la session de Presentation Manager }
Procedure RunPm(Const P, Params : String);
Var Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  PutZ(LongInt(@ArgBuf), P);
  PutZ(LongInt(@ArgBuf) + Length(P) + 1, Params);
  WrB(LongInt(@ArgBuf) + Length(P) + Length(Params) + 2, 0);
  PutZ(LongInt(@NameZ2), P);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@NameZ2));
  If Rc <> 0 Then
    Dummy := Ask('SYS1041: ' + TL('Impossible de lancer ', 'Cannot start ') + P + ' (' + IStr(Rc) + ').',
                 AppTitle, MB_OK Or MB_ERROR);
End;

{ --- dessin (coordonnees de haut en bas) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de groupe grave a l'OS/2 Warp, avec son titre }
Procedure GroupBox(X, Y, W, H : LongInt; Const T : String);
Begin
  Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ texte coupe a N caracteres }
Function Cut(Const S : String; N : LongInt) : String;
Begin
  If N < 1 Then Cut := ''
  Else If Length(S) <= N Then Cut := S
  Else If N <= 2 Then Cut := Copy(S, 1, N)
  Else Cut := Copy(S, 1, N - 2) + '..';
End;

{ chemin coupe par la gauche (la fin est la plus parlante) }
Function CutL(Const S : String; N : LongInt) : String;
Begin
  If Length(S) <= N Then CutL := S
  Else If N <= 2 Then CutL := Copy(S, Length(S) - N + 1, N)
  Else CutL := '..' + Copy(S, Length(S) - N + 3, N - 2);
End;

Function NCols : LongInt;
Begin
  If View = 0 Then NCols := NColF Else NCols := NColC;
End;

Function ColW(I : LongInt) : LongInt;
Begin
  If View = 0 Then ColW := ColWF[I] Else ColW := ColWC[I];
End;

Function ColTitle(I : LongInt) : String;
Begin
  ColTitle := '';
  If View = 0 Then
    Case I Of
      0 : ColTitle := TL('Nom', 'Name');
      1 : ColTitle := TL('Taille', 'Size');
      2 : ColTitle := TL('Nb', 'Hits');
      3 : ColTitle := TL('Chemin', 'Path');
      4 : ColTitle := TL('Encodage', 'Encoding');
      5 : ColTitle := TL('Modifi'#130' le', 'Modified');
    End
  Else
    Case I Of
      0 : ColTitle := TL('Nom', 'Name');
      1 : ColTitle := TL('Ligne', 'Line');
      2 : ColTitle := TL('Col.', 'Col.');
      3 : ColTitle := TL('Texte trouv'#130, 'Text found');
    End;
End;

Function ShowCount : LongInt;
Begin
  If View = 0 Then ShowCount := NFil Else ShowCount := NHitPub;
End;

Function VisRows : LongInt;
Begin
  VisRows := (LY2 - 2 - (LY1 + 2 + HdrH)) Div RowH;
End;

{ ligne affichee -> element (ordre de tri) }
Function RowItem(R : LongInt) : LongInt;
Begin
  If View = 0 Then
  Begin
    If R < FSorted Then RowItem := FOrd(R)^ Else RowItem := R;
  End
  Else If R < HSorted Then RowItem := HOrd(R)^ Else RowItem := R;
End;

Function SizeTxt(V : LongInt) : String;
Begin
  If V < 0 Then SizeTxt := '>2 Go'
  Else If V < 10240 Then SizeTxt := NStr(V)
  Else If V < 10485760 Then SizeTxt := NStr((V + 1023) Div 1024) + ' Ko'
  Else SizeTxt := NStr((V Div 1048576)) + ' Mo';
End;

Function DateTxt(DT : LongInt) : String;
Var D, T : LongInt;
Begin
  D := (DT Shr 16) And $FFFF; T := DT And $FFFF;
  If D = 0 Then
  Begin
    DateTxt := '';
    Exit;
  End;
  DateTxt := Pad2(D And 31) + '/' + Pad2((D Shr 5) And 15) + '/' + Pad2(((D Shr 9) + 1980) Mod 100) + ' ' +
             Pad2(T Shr 11) + ':' + Pad2((T Shr 5) And 63);
End;

Function FileDir(F : PFil) : String;
Begin
  FileDir := Copy(F^.Path, 1, F^.NmPos - 1);
End;

Function FileNm(F : PFil) : String;
Begin
  FileNm := Copy(F^.Path, F^.NmPos, 255);
End;

{ texte d'une cellule }
Function CellText(It, C : LongInt) : String;
Var F : PFil; H : PHit; S : String;
Begin
  S := '';
  If View = 0 Then
  Begin
    F := FR(It);
    Case C Of
      0 : S := FileNm(F);
      1 : S := SizeTxt(F^.Size);
      2 : If PSearch <> '' Then S := NStr(F^.Cnt);
      3 : S := FileDir(F);
      4 : S := EncName(F^.Enc);
      5 : S := DateTxt(F^.DT);
    End;
    If (C = 0) And ((F^.Flg And 1) <> 0) Then S := '*' + S;
  End
  Else
  Begin
    H := HR(It);
    Case C Of
      0 : S := FileNm(FR(H^.F));
      1 : S := NStr(H^.Line);
      2 : S := IStr(H^.Col);
      3 : S := H^.Txt;
    End;
  End;
  CellText := S;
End;

Function RightAligned(C : LongInt) : Boolean;
Begin
  If View = 0 Then RightAligned := (C = 1) Or (C = 2) Else RightAligned := (C = 1) Or (C = 2);
End;

Procedure DrawHeader;
Var X, I, W, Y, SC, SD : LongInt; T : String;
Begin
  X := LX1 + 2; Y := LY1 + 2;
  If View = 0 Then
  Begin
    SC := FSortCol; SD := FSortDir;
  End
  Else
  Begin
    SC := HSortCol; SD := HSortDir;
  End;
  For I := 0 To NCols - 1 Do
  Begin
    W := ColW(I);
    FBar(X, Y, X + W - 1, Y + HdrH - 1, CLR_PALEGRAY);
    Edge(X, Y, X + W - 1, Y + HdrH - 1, CLR_WHITE, CLR_DARKGRAY);
    T := ColTitle(I);
    If I = SC Then T := Cut(T, (W - 18) Div 8) Else T := Cut(T, (W - 6) Div 8);
    OutTxt(X + 4, Y + 1, T, CLR_BLACK, CLR_PALEGRAY);
    If I = SC Then
    Begin
      { fleche du tri }
      If SD = 0 Then
      Begin
        FBar(X + W - 12, Y + 6, X + W - 6, Y + 7, CLR_BLACK);
        FBar(X + W - 11, Y + 8, X + W - 7, Y + 9, CLR_BLACK);
        FBar(X + W - 10, Y + 10, X + W - 8, Y + 11, CLR_BLACK);
      End
      Else
      Begin
        FBar(X + W - 10, Y + 6, X + W - 8, Y + 7, CLR_BLACK);
        FBar(X + W - 11, Y + 8, X + W - 7, Y + 9, CLR_BLACK);
        FBar(X + W - 12, Y + 10, X + W - 6, Y + 11, CLR_BLACK);
      End;
    End;
    X := X + W;
  End;
  FBar(X, Y, LX2 - 2, Y + HdrH - 1, CLR_PALEGRAY);
End;

Procedure DrawRow(R : LongInt);
Var X, Y, I, W, It, Fg, Bg, N, A, M : LongInt; T : String; H : PHit; Selected : Boolean;
Begin
  Y := LY1 + 2 + HdrH + (R - Top) * RowH;
  If (R < Top) Or (R >= Top + VisRows) Then Exit;
  X := LX1 + 2;
  If R >= ShowCount Then
  Begin
    FBar(X, Y, LX2 - 2 - SbW, Y + RowH - 1, CLR_WHITE);
    Exit;
  End;
  Selected := R = Sel;
  If Selected Then
  Begin
    Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
  End
  Else
  Begin
    Bg := CLR_WHITE; Fg := CLR_BLACK;
  End;
  FBar(X, Y, LX2 - 2 - SbW, Y + RowH - 1, Bg);
  It := RowItem(R);
  For I := 0 To NCols - 1 Do
  Begin
    W := ColW(I);
    N := (W - 6) Div 8;
    If I = NCols - 1 Then N := (LX2 - 2 - SbW - X - 4) Div 8;
    If (View = 0) And (I = 3) Then T := CutL(CellText(It, I), N) Else T := Cut(CellText(It, I), N);
    If RightAligned(I) Then OutTxt(X + W - 4 - Length(T) * 8, Y, T, Fg, Bg)
    Else OutTxt(X + 3, Y, T, Fg, Bg);
    If (View = 1) And (I = 3) Then
    Begin
      { correspondance en rouge (jaune sur la ligne choisie) }
      H := HR(It);
      A := H^.MOff; M := H^.MLen;
      If A < 1 Then A := 1;
      If A + M - 1 > Length(T) Then M := Length(T) - A + 1;
      If M > 0 Then
        If Selected Then OutTxt(X + 3 + (A - 1) * 8, Y, Copy(T, A, M), CLR_YELLOW, Bg)
        Else OutTxt(X + 3 + (A - 1) * 8, Y, Copy(T, A, M), CLR_RED, Bg);
    End;
    X := X + W;
  End;
End;

Procedure DrawScroll;
Var X1, X2, Y1, Y2, N, V, Th, Tp, Tr : LongInt;
Begin
  X1 := LX2 - 2 - SbW + 1; X2 := LX2 - 2;
  Y1 := LY1 + 2; Y2 := LY2 - 2;
  FBar(X1, Y1, X2, Y2, CLR_PALEGRAY);
  { fleches }
  Edge(X1, Y1, X2, Y1 + SbW - 1, CLR_WHITE, CLR_DARKGRAY);
  Edge(X1, Y2 - SbW + 1, X2, Y2, CLR_WHITE, CLR_DARKGRAY);
  FBar(X1 + 8, Y1 + 5, X1 + 8, Y1 + 5, CLR_BLACK);
  FBar(X1 + 7, Y1 + 6, X1 + 9, Y1 + 6, CLR_BLACK);
  FBar(X1 + 6, Y1 + 7, X1 + 10, Y1 + 7, CLR_BLACK);
  FBar(X1 + 5, Y1 + 8, X1 + 11, Y1 + 8, CLR_BLACK);
  FBar(X1 + 5, Y2 - 8, X1 + 11, Y2 - 8, CLR_BLACK);
  FBar(X1 + 6, Y2 - 7, X1 + 10, Y2 - 7, CLR_BLACK);
  FBar(X1 + 7, Y2 - 6, X1 + 9, Y2 - 6, CLR_BLACK);
  FBar(X1 + 8, Y2 - 5, X1 + 8, Y2 - 5, CLR_BLACK);
  { curseur }
  N := ShowCount; V := VisRows;
  Tr := (Y2 - SbW) - (Y1 + SbW) + 1;
  If N > V Then
  Begin
    Th := MaxI(12, (Tr * V) Div N);
    Tp := Y1 + SbW + ((Tr - Th) * Top) Div MaxI(1, N - V);
  End
  Else
  Begin
    Th := Tr; Tp := Y1 + SbW;
  End;
  FBar(X1, Tp, X2, Tp + Th - 1, CLR_PALEGRAY);
  Edge(X1, Tp, X2, Tp + Th - 1, CLR_WHITE, CLR_DARKGRAY);
End;

Procedure DrawRows;
Var R : LongInt;
Begin
  For R := Top To Top + VisRows - 1 Do DrawRow(R);
  R := LY1 + 2 + HdrH + VisRows * RowH;
  FBar(LX1 + 2, R, LX2 - 2 - SbW, LY2 - 2, CLR_WHITE);
  DrawScroll;
End;

Procedure DrawList;
Begin
  Edge(LX1, LY1, LX2, LY2, CLR_DARKGRAY, CLR_WHITE);
  Edge(LX1 + 1, LY1 + 1, LX2 - 1, LY2 - 1, CLR_BLACK, CLR_PALEGRAY);
  DrawHeader;
  DrawRows;
End;

Function StatText : String;
Var S : String;
Begin
  S := NStr(StFiles) + TL(' fichiers examin'#130's, ', ' files searched, ') + NStr(StSkip) +
       TL(' ignor'#130's. ', ' skipped. ') + NStr(StMatch) + TL(' correspondances dans ', ' matches in ') +
       NStr(StFound) + TL(' fichiers.', ' files.');
  If PSearch = '' Then S := NStr(StFiles) + TL(' fichiers trouv'#130's, ', ' files found, ') + NStr(StSkip) +
                            TL(' ignor'#130's.', ' skipped.');
  If LastRepl Then S := S + ' ' + NStr(StRepl) + TL(' modifi'#130's.', ' modified.');
  If StErr > 0 Then S := S + ' ' + NStr(StErr) + TL(' erreurs.', ' errors.');
  If WasStopped Then S := TL('Arr'#136't'#130'. ', 'Stopped. ') + S;
  If (Length(S) > (CW - 16) Div 8) And (PSearch <> '') Then
  Begin
    { forme courte (remplacement, erreurs, arret) }
    S := NStr(StFiles) + TL(' examin'#130's, ', ' searched, ') + NStr(StSkip) + TL(' ignor'#130's, ', ' skipped, ') +
         NStr(StMatch) + TL(' corresp. dans ', ' matches in ') + NStr(StFound) + TL(' fich.', ' files');
    If LastRepl Then S := S + ', ' + NStr(StRepl) + TL(' modifi'#130's', ' modified');
    If StErr > 0 Then S := S + ', ' + NStr(StErr) + TL(' erreurs', ' errors');
    S := S + '.';
    If WasStopped Then S := TL('Arr'#136't'#130'. ', 'Stopped. ') + S;
  End;
  StatText := S;
End;

Procedure DrawStatus;
Var S : String; X, W, P : LongInt;
Begin
  FBar(0, StY - 2, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(4, StY - 1, CW - 5, CH - 1, CLR_DARKGRAY, CLR_WHITE);
  If Running Then
  Begin
    If LastRepl Then S := TL('Remplacement : ', 'Replacing: ') Else S := TL('Recherche : ', 'Searching: ');
    S := S + NStr(StFiles) + TL(' fichiers, ', ' files, ') + NStr(StMatch) + ' - ';
    S := S + CutL(WCur, 55 - Length(S));
    OutTxt(8, StY, Cut(S, 55), CLR_BLACK, CLR_PALEGRAY);
    { barre de progression qui va et vient }
    X := CW - 168; W := 160;
    Edge(X - 1, StY + 1, X + W, StY + 14, CLR_DARKGRAY, CLR_WHITE);
    FBar(X, StY + 2, X + W - 1, StY + 13, CLR_WHITE);
    P := Phase Mod 40;
    If P >= 20 Then P := 39 - P;
    P := (P * (W - 40)) Div 19;
    FBar(X + P, StY + 3, X + P + 39, StY + 12, CLR_DARKBLUE);
  End
  Else If (StFiles > 0) Or (StSkip > 0) Or WasStopped Or (NFil > 0) Then
    OutTxt(8, StY, Cut(StatText, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(8, StY, Cut(TL('Pr'#136't. Entrez le texte '#133' chercher puis Rechercher (Entr'#130'e).',
                             'Ready. Type the text to find, then Search (Enter).'), (CW - 16) Div 8),
              CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  If Not Big Then
  Begin
    GroupBox(4, 0, 616, 44, TL('Rechercher dans', 'Search in'));
    GroupBox(4, 46, 302, 158, TL('Recherche', 'Search'));
    OutTxt(12, 84, TL('Chercher :', 'Find:'), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(12, 106, TL('Remplacer :', 'Replace:'), CLR_BLACK, CLR_PALEGRAY);
    GroupBox(310, 46, 310, 158, TL('Limiter la recherche', 'Limit search'));
    OutTxt(388, 84, TL('Ko', 'KB'), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(318, 144, TL('Exclure dossiers:', 'Exclude folders:'), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(318, 166, TL('Noms :', 'Names:'), CLR_BLACK, CLR_PALEGRAY);
  End;
  DrawList;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

{ redessine la liste et la barre d'etat (sans toucher aux controles) }
Procedure RefreshList;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawHeader;
  DrawRows;
  DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure RefreshStatus;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawStatus;
  Dummy := WinReleasePS(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ --- menus (gabarit de PM) --- }

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Procedure MAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; Const S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, TL('~Fichier', '~File'));
  MAdd(cmSearch, TL('~Rechercher'#9'Entr'#130'e', '~Search'#9'Enter'));
  MAdd(cmReplace, TL('Re~mplacer...', '~Replace...'));
  MAdd(cmStop, TL('~Arr'#136'ter'#9'Echap', 'S~top'#9'Esc'));
  MAdd(0, '');
  MAdd(cmBrowse, TL('~Choisir le dossier...', '~Choose the folder...'));
  MAdd(0, '');
  MAdd(cmOpen, TL('~Ouvrir le fichier', '~Open the file'));
  MAdd(cmOpenNp, TL('Ouvrir avec le ~Bloc-notes', 'Open with ~Notepad'));
  MAdd(cmOpenDir, TL('Ouvrir le ~dossier (Explorateur)', 'Open the ~folder (Explorer)'));
  MAdd(0, '');
  MAdd(cmQuit, TL('~Quitter'#9'F3', 'E~xit'#9'F3'));
  MSubEnd;
  MSubBegin(301, TL('~Edition', '~Edit'));
  MAdd(cmCopyPath, TL('Copier le ~chemin'#9'Ctrl+C', 'Copy the ~path'#9'Ctrl+C'));
  MAdd(cmCopyName, TL('Copier le ~nom', 'Copy the ~name'));
  MAdd(cmCopyAll, TL('Copier ~les r'#130'sultats', 'Copy ~all results'));
  MAdd(0, '');
  MAdd(cmClear, TL('~Effacer les r'#130'sultats', 'C~lear the results'));
  MSubEnd;
  MSubBegin(302, TL('~Recherche', '~Search'));
  MAdd(cmRegex, TL('~Expression r'#130'guli'#138're', '~Regular expression'));
  MAdd(cmText, TL('~Texte simple', '~Plain text'));
  MAdd(0, '');
  MAdd(cmCase, TL('Respecter la ~casse', 'Match ~case'));
  MAdd(cmDotNl, TL('~. inclut le saut de ligne', '~Dot matches newline'));
  MAdd(0, '');
  MAdd(cmTest, TL('Tester l''~expression...'#9'Ctrl+T', '~Test the expression...'#9'Ctrl+T'));
  MSubEnd;
  MSubBegin(303, TL('~Affichage', '~View'));
  MAdd(cmVFiles, TL('~Fichiers', '~Files'));
  MAdd(cmVCont, TL('~Contenu (lignes trouv'#130'es)', '~Content (lines found)'));
  MAdd(0, '');
  MAdd(cmBig, TL('~Agrandir la liste'#9'F11', '~Enlarge the list'#9'F11'));
  MSubEnd;
  MSubBegin(304, TL('~Options', '~Options'));
  MAdd(cmPresets, TL('~Pr'#130's'#130'lections...', '~Presets...'));
  MAdd(0, '');
  MAdd(cmBackup, TL('Copies de ~sauvegarde (.BAK)', '~Backup copies (.BAK)'));
  MAdd(cmUtf8, TL('Fichiers en ~UTF-8', 'Treat files as ~UTF-8'));
  MAdd(0, '');
  MAdd(cmSub, TL('Sous-~dossiers', 'Sub~folders'));
  MAdd(cmHid, TL('Fichiers ~cach'#130's', '~Hidden files'));
  MAdd(cmSys, TL('Fichiers s~yst'#138'me', '~System files'));
  MAdd(cmBin, TL('Fichiers ~binaires', 'Bi~nary files'));
  MSubEnd;
  MSubBegin(305, TL('~Aide', '~Help'));
  MAdd(cmHelp, TL('~Aide g'#130'n'#130'rale'#9'F1', '~General help'#9'F1'));
  MAdd(cmRxHelp, TL('~Expressions r'#130'guli'#138'res', '~Regular expressions'));
  MAdd(0, '');
  MAdd(cmAbout, TL('~Informations sur le produit', '~Product information'));
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

{ --- controles --- }

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 256, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 255) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure SetText(H : LongInt; Const S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Procedure ReadUI(Var S : TSet);
Begin
  S.Path := Trim(CtlText(HPath));
  S.Srch := CtlText(HSrch);
  S.Repl := CtlText(HRepl);
  S.Regex := Checked(HRRx);
  S.CaseS := Checked(HCase);
  S.DotNl := Checked(HDotNl);
  S.Backup := Checked(HBackup);
  S.Utf8 := Checked(HUtf8);
  S.Subdirs := Checked(HSub);
  S.Hidden := Checked(HHid);
  S.Sys := Checked(HSys);
  S.Binary := Checked(HBin);
  If Checked(HSzLt) Then S.SizeMode := 1 Else If Checked(HSzGt) Then S.SizeMode := 2 Else S.SizeMode := 0;
  S.SizeKB := SVal(CtlText(HSzKB));
  S.Excl := CtlText(HExcl);
  S.Names := CtlText(HNames);
  S.NameRx := Checked(HNRx);
End;

Procedure SyncMenu;
Var S : TSet;
Begin
  ReadUI(S);
  MenuCheck(cmRegex, S.Regex);
  MenuCheck(cmText, Not S.Regex);
  MenuCheck(cmCase, S.CaseS);
  MenuCheck(cmDotNl, S.DotNl);
  MenuCheck(cmBackup, S.Backup);
  MenuCheck(cmUtf8, S.Utf8);
  MenuCheck(cmSub, S.Subdirs);
  MenuCheck(cmHid, S.Hidden);
  MenuCheck(cmSys, S.Sys);
  MenuCheck(cmBin, S.Binary);
  MenuCheck(cmVFiles, View = 0);
  MenuCheck(cmVCont, View = 1);
  MenuCheck(cmBig, Big);
End;

Procedure WriteUI(Const S : TSet);
Begin
  SetText(HPath, S.Path);
  SetText(HSrch, S.Srch);
  SetText(HRepl, S.Repl);
  SetCheck(HRRx, S.Regex);
  SetCheck(HRTx, Not S.Regex);
  SetCheck(HCase, S.CaseS);
  SetCheck(HDotNl, S.DotNl);
  SetCheck(HBackup, S.Backup);
  SetCheck(HUtf8, S.Utf8);
  SetCheck(HSub, S.Subdirs);
  SetCheck(HHid, S.Hidden);
  SetCheck(HSys, S.Sys);
  SetCheck(HBin, S.Binary);
  SetCheck(HSzAll, S.SizeMode = 0);
  SetCheck(HSzLt, S.SizeMode = 1);
  SetCheck(HSzGt, S.SizeMode = 2);
  SetText(HSzKB, IStr(S.SizeKB));
  SetText(HExcl, S.Excl);
  SetText(HNames, S.Names);
  SetCheck(HNMask, Not S.NameRx);
  SetCheck(HNRx, S.NameRx);
  SyncMenu;
End;

{ etat des boutons et des menus selon le travail }
Procedure SyncUI;
Var Idle, HasSel : Boolean;
Begin
  Idle := Not Running;
  HasSel := (Sel >= 0) And (Sel < ShowCount);
  Dummy := WinEnableWindow(HBSearch, Ord(Idle));
  Dummy := WinEnableWindow(HBRepl, Ord(Idle));
  Dummy := WinEnableWindow(HBStop, Ord(Running));
  Dummy := WinEnableWindow(HBTest, Ord(Idle));
  Dummy := WinEnableWindow(HBPreset, Ord(Idle));
  Dummy := WinEnableWindow(HBrowse, Ord(Idle));
  MenuEnable(cmSearch, Idle);
  MenuEnable(cmReplace, Idle);
  MenuEnable(cmStop, Running);
  MenuEnable(cmBrowse, Idle);
  MenuEnable(cmTest, Idle);
  MenuEnable(cmPresets, Idle);
  MenuEnable(cmClear, Idle);
  MenuEnable(cmOpen, HasSel);
  MenuEnable(cmOpenNp, HasSel);
  MenuEnable(cmOpenDir, HasSel);
  MenuEnable(cmCopyPath, HasSel);
  MenuEnable(cmCopyName, HasSel);
  MenuEnable(cmCopyAll, ShowCount > 0);
  SetCheck(HVFiles, View = 0);
  SetCheck(HVCont, View = 1);
  SyncMenu;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, WS_VISIBLE Or Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

{ fond gris (PP_BACKGROUNDCOLORINDEX), comme dans une boite de dialogue }
Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Btn(Const T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := Ctl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, H, Id);
  GrayBack(R);
  Btn := R;
End;

Function Edt(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := Ctl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  Edt := R;
End;

Procedure PlaceButtons(Y : LongInt);
  Procedure Mv(H, X, W : LongInt);
  Begin
    Dummy := WinSetWindowPos(H, 0, X, CH - Y - 24, W, 24, SWP_MOVE Or SWP_SIZE);
  End;
Begin
  Mv(HBSearch, 4, 86);
  Mv(HBRepl, 92, 86);
  Mv(HBStop, 180, 66);
  Mv(HBTest, 248, 74);
  Mv(HBPreset, 324, 110);
  Dummy := WinSetWindowPos(HVFiles, 0, 440, CH - Y - 21, 86, 18, SWP_MOVE Or SWP_SIZE);
  Dummy := WinSetWindowPos(HVCont, 0, 528, CH - Y - 21, 88, 18, SWP_MOVE Or SWP_SIZE);
End;

Procedure CreateControls;
Begin
  HPath := Edt(14, 18, 562, ID_PATH, 255);
  HBrowse := Btn('...', BS_PUSHBUTTON, 582, 17, 30, 22, ID_BROWSE);
  HRRx := Btn(TL('~Expression r'#130'guli'#138're', '~Regular expression'), WS_GROUP Or BS_AUTORADIOBUTTON,
              12, 62, 182, 18, ID_RRX);
  HRTx := Btn(TL('Te~xte', 'Te~xt'), BS_AUTORADIOBUTTON, 198, 62, 100, 18, ID_RTX);
  HSrch := Edt(106, 82, 192, ID_SRCH, 255);
  HRepl := Edt(106, 104, 192, ID_REPL, 255);
  HCase := Btn(TL('Respecter la ~casse', 'Match ~case'), WS_GROUP Or BS_AUTOCHECKBOX, 12, 128, 288, 18, ID_CASE);
  HDotNl := Btn(TL('~. inclut le saut de ligne', '~Dot matches newline'), BS_AUTOCHECKBOX, 12, 146, 288, 18, ID_DOTNL);
  HBackup := Btn(TL('Copies de ~sauvegarde (.BAK)', '~Backup copies (.BAK)'), BS_AUTOCHECKBOX, 12, 164, 288, 18,
                 ID_BACKUP);
  HUtf8 := Btn(TL('Fichiers en ~UTF-8', 'Treat files as ~UTF-8'), BS_AUTOCHECKBOX, 12, 182, 288, 18, ID_UTF8);
  HSzAll := Btn(TL('Toute ~taille', '~All sizes'), WS_GROUP Or BS_AUTORADIOBUTTON, 318, 62, 118, 18, ID_SZALL);
  HSzLt := Btn(TL('Moins ~de', '~Less'), BS_AUTORADIOBUTTON, 440, 62, 88, 18, ID_SZLT);
  HSzGt := Btn(TL('~Plus de', '~More'), BS_AUTORADIOBUTTON, 532, 62, 84, 18, ID_SZGT);
  HSzKB := Edt(318, 82, 64, ID_SZKB, 9);
  HSub := Btn(TL('Sous-~dossiers', 'Sub~folders'), WS_GROUP Or BS_AUTOCHECKBOX, 424, 83, 190, 18, ID_SUB);
  HHid := Btn(TL('Fichiers cac~h'#130's', '~Hidden files'), BS_AUTOCHECKBOX, 318, 104, 146, 18, ID_HID);
  HSys := Btn(TL('Fichiers s~yst'#138'me', '~System files'), BS_AUTOCHECKBOX, 466, 104, 150, 18, ID_SYS);
  HBin := Btn(TL('Fichiers ~binaires', 'Bi~nary files'), BS_AUTOCHECKBOX, 318, 122, 170, 18, ID_BIN);
  HExcl := Edt(462, 142, 152, ID_EXCL, 200);
  HNames := Edt(370, 164, 244, ID_NAMES, 200);
  HNMask := Btn(TL('~Masques', '~Masks'), WS_GROUP Or BS_AUTORADIOBUTTON, 370, 184, 92, 18, ID_NMASK);
  HNRx := Btn(TL('Expr. r'#130'~g.', 'Re~gex'), BS_AUTORADIOBUTTON, 464, 184, 120, 18, ID_NRX);
  HBSearch := Btn(TL('~Rechercher', '~Search'), WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT, 4, 208, 86, 24, ID_BSEARCH);
  HBRepl := Btn(TL('Re~mplacer', 'Re~place'), BS_PUSHBUTTON, 92, 208, 86, 24, ID_BREPL);
  HBStop := Btn(TL('~Arr'#136'ter', 'S~top'), BS_PUSHBUTTON, 180, 208, 66, 24, ID_BSTOP);
  HBTest := Btn(TL('~Tester...', '~Test...'), BS_PUSHBUTTON, 248, 208, 74, 24, ID_BTEST);
  HBPreset := Btn(TL('Pr'#130's'#130'lecti~ons', 'Pres~ets...'), BS_PUSHBUTTON, 324, 208, 110, 24, ID_BPRESET);
  HVFiles := Btn(TL('~Fichiers', '~Files'), WS_GROUP Or BS_AUTORADIOBUTTON, 440, 211, 86, 18, ID_VFILES);
  HVCont := Btn(TL('C~ontenu', 'C~ontent'), BS_AUTORADIOBUTTON, 528, 211, 88, 18, ID_VCONT);
End;

Procedure SetBig(B : Boolean);
Var K : LongInt;
  Procedure Sh(H : LongInt);
  Begin
    Dummy := WinShowWindow(H, Ord(Not Big));
  End;
Begin
  Big := B;
  Sh(HPath); Sh(HBrowse); Sh(HRRx); Sh(HRTx); Sh(HSrch); Sh(HRepl); Sh(HCase); Sh(HDotNl); Sh(HBackup);
  Sh(HUtf8); Sh(HSzAll); Sh(HSzLt); Sh(HSzGt); Sh(HSzKB); Sh(HSub); Sh(HHid); Sh(HSys); Sh(HBin);
  Sh(HExcl); Sh(HNames); Sh(HNMask); Sh(HNRx);
  If Big Then
  Begin
    PlaceButtons(4);
    LY1 := 32;
    { le controle qui avait le focus peut etre cache : focus a la liste }
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End
  Else
  Begin
    PlaceButtons(208);
    LY1 := 236;
  End;
  LY2 := 398;
  K := MaxI(0, ShowCount - VisRows);
  If Top > K Then Top := K;
  SyncMenu;
  Redraw;
End;

{ --- tri des resultats (tri par fusion, stable) --- }

Type
  TLongs = Array[0..$3FFFFFF] Of LongInt;
  PLongs = ^TLongs;

{ compare A[PA..] et B[PB..] sans tenir compte de la casse }
Function CmpFold(Const A, B : String; PA, PB : LongInt) : LongInt;
Var CA, CB : LongInt;
Begin
  While (PA <= Length(A)) And (PB <= Length(B)) Do
  Begin
    CA := Fold[Ord(A[PA])]; CB := Fold[Ord(B[PB])];
    If CA <> CB Then
    Begin
      CmpFold := CA - CB;
      Exit;
    End;
    Inc(PA); Inc(PB);
  End;
  CmpFold := (Length(A) - PA) - (Length(B) - PB);
End;

Function CmpU(A, B : LongInt) : LongInt;
Begin
  { valeurs non signees (dates) }
  If (A Shr 1) <> (B Shr 1) Then
  Begin
    If (A Shr 1) < (B Shr 1) Then CmpU := -1 Else CmpU := 1;
  End
  Else CmpU := (A And 1) - (B And 1);
End;

Function CmpI(A, B : LongInt) : LongInt;
Begin
  If A < B Then CmpI := -1 Else If A > B Then CmpI := 1 Else CmpI := 0;
End;

Function CmpFile(A, B, Col : LongInt) : LongInt;
Var FA, FB : PFil; R : LongInt;
Begin
  FA := FR(A); FB := FR(B);
  R := 0;
  Case Col Of
    0 : R := CmpFold(FA^.Path, FB^.Path, FA^.NmPos, FB^.NmPos);
    1 : R := CmpI(FA^.Size, FB^.Size);
    2 : R := CmpI(FA^.Cnt, FB^.Cnt);
    3 : R := CmpFold(FA^.Path, FB^.Path, 1, 1);
    4 : R := CmpI(FA^.Enc, FB^.Enc);
    5 : R := CmpU(FA^.DT, FB^.DT);
  End;
  If R = 0 Then R := CmpFold(FA^.Path, FB^.Path, 1, 1);
  CmpFile := R;
End;

Function CmpHit(A, B, Col : LongInt) : LongInt;
Var HA, HB : PHit; R : LongInt;
Begin
  HA := HR(A); HB := HR(B);
  R := 0;
  Case Col Of
    0 : R := CmpFold(FR(HA^.F)^.Path, FR(HB^.F)^.Path, FR(HA^.F)^.NmPos, FR(HB^.F)^.NmPos);
    1 : R := CmpI(HA^.Line, HB^.Line);
    2 : R := CmpI(HA^.Col, HB^.Col);
    3 : R := CmpFold(HA^.Txt, HB^.Txt, 1, 1);
  End;
  If R = 0 Then R := CmpI(HA^.F, HB^.F);
  If R = 0 Then R := CmpI(HA^.Line, HB^.Line);
  If R = 0 Then R := CmpI(HA^.Col, HB^.Col);
  CmpHit := R;
End;

Procedure SortIdx(Kind, N, Col, Dir : LongInt);
Var A, T : PLongs; W, I, L, M, R, P, Q, K, C : LongInt;
Begin
  If Kind = 0 Then A := Pointer(FOrdBase) Else A := Pointer(HOrdBase);
  T := Pointer(TmpOrdBase);
  For I := 0 To N - 1 Do A^[I] := I;
  If (Col < 0) Or (N < 2) Then Exit;
  W := 1;
  While W < N Do
  Begin
    L := 0;
    While L < N Do
    Begin
      M := MinI(L + W, N); R := MinI(L + 2 * W, N);
      P := L; Q := M; K := L;
      While (P < M) Or (Q < R) Do
      Begin
        If P >= M Then C := 1
        Else If Q >= R Then C := -1
        Else
        Begin
          If Kind = 0 Then C := CmpFile(A^[P], A^[Q], Col) Else C := CmpHit(A^[P], A^[Q], Col);
          If Dir <> 0 Then C := -C;
          If C = 0 Then C := -1;
        End;
        If C <= 0 Then
        Begin
          T^[K] := A^[P]; Inc(P);
        End
        Else
        Begin
          T^[K] := A^[Q]; Inc(Q);
        End;
        Inc(K);
      End;
      L := R;
    End;
    For I := 0 To N - 1 Do A^[I] := T^[I];
    W := W * 2;
  End;
End;

Procedure ApplySort;
Begin
  If FSortCol >= 0 Then
  Begin
    SortIdx(0, NFil, FSortCol, FSortDir);
    FSorted := NFil;
  End
  Else FSorted := 0;
  If HSortCol >= 0 Then
  Begin
    SortIdx(1, NHitPub, HSortCol, HSortDir);
    HSorted := NHitPub;
  End
  Else HSorted := 0;
End;

{ --- liste : selection, defilement --- }

Procedure ClampTop;
Var M : LongInt;
Begin
  M := MaxI(0, ShowCount - VisRows);
  If Top > M Then Top := M;
  If Top < 0 Then Top := 0;
End;

Procedure ShowSel;
Begin
  If Sel < 0 Then Exit;
  If Sel < Top Then Top := Sel;
  If Sel >= Top + VisRows Then Top := Sel - VisRows + 1;
  ClampTop;
End;

Procedure SetSel(R : LongInt);
Begin
  If ShowCount = 0 Then R := -1
  Else
  Begin
    If R < 0 Then R := 0;
    If R >= ShowCount Then R := ShowCount - 1;
  End;
  Sel := R;
  ShowSel;
  RefreshList;
  SyncUI;
End;

{ chemin du fichier de la ligne choisie ('' : aucune) }
Function SelPath : String;
Var It : LongInt;
Begin
  SelPath := '';
  If (Sel < 0) Or (Sel >= ShowCount) Then Exit;
  It := RowItem(Sel);
  If View = 0 Then SelPath := FR(It)^.Path Else SelPath := FR(HR(It)^.F)^.Path;
End;

Function DirOfPath(Const P : String) : String;
Var K : LongInt; S : String;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  S := Copy(P, 1, K);
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  DirOfPath := S;
End;

Procedure OpenSel(Np : Boolean);
Var P, Ed : String;
Begin
  P := SelPath;
  If P = '' Then Exit;
  If Np Then Ed := AppPath('NOTEPAD.EXE') Else Ed := AppPath('PASDEV.EXE');
  If Ed = '' Then Ed := AppPath('NOTEPAD.EXE');
  If Ed = '' Then Ed := AppPath('PASDEV.EXE');
  If Ed = '' Then
  Begin
    Dummy := Ask(TL('Aucun '#130'diteur (PASDEV.EXE, NOTEPAD.EXE) n''est install'#130'.',
                    'No editor (PASDEV.EXE, NOTEPAD.EXE) is installed.'), AppTitle, MB_OK Or MB_WARNING);
    Exit;
  End;
  RunPm(Ed, QArg(P));
End;

Procedure OpenSelDir;
Var P, Ex : String;
Begin
  P := SelPath;
  If P = '' Then Exit;
  Ex := AppPath('EXPLORER.EXE');
  If Ex = '' Then Exit;
  RunPm(Ex, QArg(DirOfPath(P)));
End;

{ --- presse-papiers --- }

Var
  ClipN : LongInt;

Procedure ClipAdd(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If ClipN < 32700 Then
    Begin
      ClipBuf[ClipN] := Ord(S[K]);
      Inc(ClipN);
    End;
End;

Procedure ClipSend;
Begin
  ClipBuf[ClipN] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CopySel(NameOnly : Boolean);
Var P : String; K : LongInt;
Begin
  P := SelPath;
  If P = '' Then Exit;
  If NameOnly Then
  Begin
    K := Length(P);
    While (K > 0) And (P[K] <> '\') Do Dec(K);
    P := Copy(P, K + 1, 255);
  End;
  ClipN := 0;
  ClipAdd(P);
  ClipSend;
End;

Procedure CopyAll;
Var R, It : LongInt; F : PFil; H : PHit;
Begin
  ClipN := 0;
  For R := 0 To ShowCount - 1 Do
  Begin
    If ClipN > 32400 Then Break;
    It := RowItem(R);
    If View = 0 Then
    Begin
      F := FR(It);
      ClipAdd(F^.Path + #9 + IStr(F^.Size) + #9);
      If PSearch <> '' Then ClipAdd(IStr(F^.Cnt));
      ClipAdd(#9 + EncName(F^.Enc) + #9 + DateTxt(F^.DT) + #13#10);
    End
    Else
    Begin
      H := HR(It);
      ClipAdd(FR(H^.F)^.Path + '(' + IStr(H^.Line) + ',' + IStr(H^.Col) + '): ' + H^.Txt + #13#10);
    End;
  End;
  ClipSend;
End;

{ --- menu contextuel des resultats --- }

Var
  PopTpl : Array[0..1023] Of Byte;
  PopLen, PopCnt : LongInt;

Procedure PAdd(Id : LongInt; Const S : String);
Begin
  If Id = 0 Then S16(@PopTpl, PopLen, MIS_SEPARATOR) Else S16(@PopTpl, PopLen, MIS_TEXT);
  S16(@PopTpl, PopLen + 2, 0);
  S16(@PopTpl, PopLen + 4, Id);
  PopLen := PopLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@PopTpl) + PopLen, S);
    PopLen := PopLen + Length(S) + 1;
  End;
  Inc(PopCnt);
End;

Procedure Context(X, Y : LongInt);
Begin
  If (Sel < 0) Or (Sel >= ShowCount) Then Exit;
  PopLen := 6; PopCnt := 0;
  PAdd(cmOpen, TL('~Ouvrir', '~Open'));
  PAdd(cmOpenNp, TL('Ouvrir avec le ~Bloc-notes', 'Open with ~Notepad'));
  PAdd(cmOpenDir, TL('Ouvrir le ~dossier (Explorateur)', 'Open the ~folder (Explorer)'));
  PAdd(0, '');
  PAdd(cmCopyPath, TL('Copier le ~chemin', 'Copy the ~path'));
  PAdd(cmCopyName, TL('Copier le ~nom', 'Copy the ~name'));
  PAdd(0, '');
  PAdd(cmCopyAll, TL('Copier ~les r'#130'sultats', 'Copy ~all results'));
  S16(@PopTpl, 0, PopLen); S16(@PopTpl, 2, 0); S16(@PopTpl, 4, PopCnt);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@PopTpl));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, cmOpen, 0);
End;

{ --- souris dans la liste --- }

Var
  DragOfs : LongInt;

Procedure ScrollTo(T : LongInt);
Begin
  Top := T;
  ClampTop;
  RefreshList;
End;

{ geometrie du curseur de la barre de defilement }
Procedure ThumbGeom(Var Tp, Th, Y1, Tr : LongInt);
Var N, V : LongInt;
Begin
  Y1 := LY1 + 2 + SbW;
  Tr := (LY2 - 2 - SbW) - Y1 + 1;
  N := ShowCount; V := VisRows;
  If N > V Then
  Begin
    Th := MaxI(12, (Tr * V) Div N);
    Tp := Y1 + ((Tr - Th) * Top) Div MaxI(1, N - V);
  End
  Else
  Begin
    Th := Tr; Tp := Y1;
  End;
End;

Procedure DragTo(Y : LongInt);
Var Tp, Th, Y1, Tr, N, V : LongInt;
Begin
  ThumbGeom(Tp, Th, Y1, Tr);
  N := ShowCount; V := VisRows;
  If (N <= V) Or (Tr - Th <= 0) Then Exit;
  ScrollTo(((Y - DragOfs - Y1) * (N - V) + (Tr - Th) Div 2) Div (Tr - Th));
End;

Procedure HeaderClick(X : LongInt);
Var I, C, XX : LongInt;
Begin
  If Running Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  XX := LX1 + 2; C := -1;
  For I := 0 To NCols - 1 Do
  Begin
    If (X >= XX) And (X < XX + ColW(I)) Then C := I;
    XX := XX + ColW(I);
  End;
  If C < 0 Then Exit;
  If View = 0 Then
  Begin
    If FSortCol = C Then FSortDir := 1 - FSortDir Else
    Begin
      FSortCol := C; FSortDir := 0;
    End;
  End
  Else
  Begin
    If HSortCol = C Then HSortDir := 1 - HSortDir Else
    Begin
      HSortCol := C; HSortDir := 0;
    End;
  End;
  ApplySort;
  Sel := -1; Top := 0;
  RefreshList;
  SyncUI;
End;

{ Vrai si le clic etait dans la liste }
Function ListMouse(Mp1 : LongInt; Dbl, Btn2 : Boolean) : Boolean;
Var X, Y, R, Tp, Th, Y1, Tr : LongInt;
Begin
  ListMouse := False;
  X := SLo(Mp1); Y := CH - 1 - SHi(Mp1);
  If (X < LX1) Or (X > LX2) Or (Y < LY1) Or (Y > LY2) Then Exit;
  ListMouse := True;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If Y < LY1 + 2 + HdrH Then
  Begin
    If Not (Dbl Or Btn2) Then HeaderClick(X);
    Exit;
  End;
  If X > LX2 - 2 - SbW Then
  Begin
    If Btn2 Then Exit;
    If Y < LY1 + 2 + SbW Then ScrollTo(Top - 1)
    Else If Y > LY2 - 2 - SbW Then ScrollTo(Top + 1)
    Else
    Begin
      ThumbGeom(Tp, Th, Y1, Tr);
      If Y < Tp Then ScrollTo(Top - VisRows)
      Else If Y >= Tp + Th Then ScrollTo(Top + VisRows)
      Else
      Begin
        Dragging := True;
        DragOfs := Y - Tp;
      End;
    End;
    Exit;
  End;
  R := Top + (Y - (LY1 + 2 + HdrH)) Div RowH;
  If (R >= ShowCount) Or (R < 0) Then Exit;
  If R <> Sel Then SetSel(R);
  If Dbl Then OpenSel(False);
  If Btn2 Then Context(SLo(Mp1), SHi(Mp1));
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }
{ Cadre de PM (titre, menu systeme, bordure de dialogue) et zone cliente
  grise ; la fenetre principale est desactivee tant qu'une boite est
  ouverte (et la minuterie arretee). 1 : choix du dossier ; 2 : essai de
  l'expression ; 3 : preselections. }

Var
  DlgFr, DlgCl, DlgEnd, DlgKind, DlgW, DlgH : LongInt;
  DlgReg : Boolean;
  { choix du dossier }
  FdEdit, FdList, FdN : LongInt;
  FdCur, FdResult : String;
  FdItem : Array[0..299] Of String[127];
  { essai de l'expression }
  TsExpr, TsRepl, TsCase, TsDot, TsText : LongInt;
  TsRes : Array[0..15] Of String[80];
  TsResC : Array[0..15] Of LongInt;
  TsResN : LongInt;
  TsBuf : Array[0..2047] Of Byte;
  { preselections }
  PsList, PsName, PsN : LongInt;
  PsNames : Array[0..63] Of String[47];

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;
Procedure DlgPaint(Ps : LongInt); Forward;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaint(Ps);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CONTROL : DlgCtl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          If DlgKind = 2 Then DlgCmd(30) Else DlgCmd(ID_OK);
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Const Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('ZGrepDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ZGrepDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Procedure DLabel(Const S : String; X, Y, W : LongInt);
Begin
  Dummy := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0);
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Begin
  DBtn := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
End;

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Foc);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DlgKind := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinStartTimer(Hab, Client, 1, 150);
End;

{ dessin dans une boite (coordonnees de haut en bas) }
Procedure DBar(Ps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := DlgH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := DlgH - Y1;
  Dummy := WinFillRect(Ps, LongInt(@Rc), C);
End;

Procedure DTxt(Ps, X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := DlgH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := DlgH - Y;
  Dummy := WinDrawText(Ps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ ---------- 1. Choix du dossier ---------- }

Procedure FdFill(P : String);
Var H, C, R, A, K, J, Off, Cur0, Map : LongInt; S, T : String;
Begin
  P := Trim(P);
  If (Length(P) = 2) And (P[2] = ':') Then P := P + '\';
  While (Length(P) > 3) And (P[Length(P)] = '\') Do Delete(P, Length(P), 1);
  If Not DirExists(P) Then P := 'C:\';
  FdCur := P;
  FdN := 0;
  If Length(P) > 3 Then
  Begin
    FdItem[0] := '..';
    FdN := 1;
  End;
  H := -1; C := 50;
  R := DosFindFirst(Z(JoinPath(P, '*')), LongInt(@H), $37, LongInt(@UFind), 4096, LongInt(@C), 1);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := RdL(LongInt(@UFind) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@UFind) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@UFind) + Off + 29 + K));
      If ((A And $10) <> 0) And (S <> '.') And (S <> '..') And (S <> '') And (FdN < 270) And (Length(S) <= 127) Then
      Begin
        FdItem[FdN] := S;
        Inc(FdN);
      End;
      Dec(C);
      If RdL(LongInt(@UFind) + Off) = 0 Then C := 0 Else Off := Off + RdL(LongInt(@UFind) + Off);
    End;
    C := 50;
    R := DosFindNext(H, LongInt(@UFind), 4096, LongInt(@C));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  { ordre alphabetique (apres '..') }
  If Length(P) > 3 Then K := 2 Else K := 1;
  For J := K To FdN - 1 Do
  Begin
    T := FdItem[J]; R := J - 1;
    While (R >= K - 1) And (CmpFold(FdItem[R], T, 1, 1) > 0) Do
    Begin
      FdItem[R + 1] := FdItem[R];
      Dec(R);
    End;
    FdItem[R + 1] := T;
  End;
  { unites }
  Cur0 := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Cur0), LongInt(@Map));
  For K := 0 To 25 Do
    If ((Map And (1 Shl K)) <> 0) And (FdN < 300) And (K <> 1) Then
    Begin
      FdItem[FdN] := '[' + Chr(65 + K) + ':]';
      Inc(FdN);
    End;
  Dummy := WinSendMsg(FdList, LM_DELETEALL, 0, 0);
  For K := 0 To FdN - 1 Do Dummy := WinSendMsg(FdList, LM_INSERTITEM, -1, Z(FdItem[K]));
  SetText(FdEdit, FdCur);
End;

Function FdPathOf(I : LongInt) : String;
Var S : String;
Begin
  S := FdItem[I];
  If S = '..' Then
  Begin
    S := FdCur;
    While (Length(S) > 3) And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
    If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
    FdPathOf := S;
  End
  Else If (Length(S) = 4) And (S[1] = '[') Then FdPathOf := S[2] + ':\'
  Else FdPathOf := JoinPath(FdCur, S);
End;

Function BrowseDialog(Var P : String) : Boolean;
Var W, H : LongInt;
Begin
  BrowseDialog := False;
  W := 400; H := 320;
  DlgKind := 1;
  If Not DlgOpen(TL('Choisir le dossier', 'Choose the folder'), W, H) Then Exit;
  DLabel(TL('Dossier :', 'Folder:'), 12, 8, 80);
  FdEdit := DEdit(96, 8, W - 108, 10, 255);
  DLabel(TL('Double-clic ou Entr'#130'e : ouvrir le dossier.', 'Double-click or Enter: open the folder.'), 12, 34,
         W - 24);
  FdList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 58, W - 24, H - 58 - 46, 11);
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, W - 208, H - 36, 96, ID_OK);
  Dummy := DBtn(TL('Annuler', 'Cancel'), BS_PUSHBUTTON, W - 104, H - 36, 92, ID_CANCEL);
  P := Trim(P);
  If Pos('|', P) > 0 Then P := Copy(P, 1, Pos('|', P) - 1);
  FdFill(P);
  If DlgRun(FdList) = ID_OK Then
  Begin
    P := FdResult;
    BrowseDialog := True;
  End;
  DlgClose;
End;

{ ---------- 2. Essai de l'expression ---------- }

Procedure TsAdd(Const S : String; C : LongInt);
Begin
  If TsResN > 15 Then Exit;
  TsRes[TsResN] := Copy(S, 1, 80);
  TsResC[TsResN] := C;
  Inc(TsResN);
End;

{ texte de remplacement d'une correspondance (ReCap) dans B }
Function ExpandStr(Const R : String; B : PBytes) : String;
Var K, G, A, E, J : LongInt; S : String; Ch : Char;
Begin
  S := '';
  K := 1;
  While (K <= Length(R)) And (Length(S) < 200) Do
  Begin
    Ch := R[K];
    If ((Ch = '$') Or (Ch = '\')) And (K < Length(R)) And (R[K + 1] >= '0') And (R[K + 1] <= '9') Then
    Begin
      G := Ord(R[K + 1]) - 48;
      K := K + 2;
      A := ReCap[2 * G]; E := ReCap[2 * G + 1];
      If (A >= 0) And (E >= A) Then
        For J := A To MinI(E, A + 100) - 1 Do S := S + Chr(B^[J]);
    End
    Else If (Ch = '\') And (K < Length(R)) Then
    Begin
      Ch := R[K + 1];
      K := K + 2;
      If Ch = 'n' Then S := S + #10
      Else If Ch = 't' Then S := S + #9
      Else If Ch = 'r' Then S := S + #13
      Else S := S + Ch;
    End
    Else If (Ch = '$') And (K < Length(R)) And (R[K + 1] = '$') Then
    Begin
      S := S + '$';
      K := K + 2;
    End
    Else
    Begin
      S := S + Ch;
      Inc(K);
    End;
  End;
  ExpandStr := S;
End;

Function Shown(B : PBytes; A, E : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  For K := A To E - 1 Do
    If Length(S) < 40 Then
    Begin
      C := B^[K];
      If C = 10 Then S := S + '\n'
      Else If C = 13 Then S := S + '\r'
      Else If C < 32 Then S := S + '.'
      Else S := S + Chr(C);
    End;
  If E - A > 40 Then S := S + '..';
  Shown := #174 + S + #175;
End;

Procedure TsRun;
Var Expr, Repl, Out, Ln : String; N, P, From, Cnt, MS, ME, Last, K, G, Line, LS, NG : LongInt;
    B : PBytes; S : String;
Begin
  TsResN := 0;
  Expr := CtlText(TsExpr);
  Repl := CtlText(TsRepl);
  FillChar(TsBuf, SizeOf(TsBuf), 0);
  N := WinQueryWindowText(TsText, 2000, LongInt(@TsBuf));
  If N < 0 Then N := 0;
  K := 0;
  While (K < N) And (TsBuf[K] <> 0) Do Inc(K);
  N := K;
  B := @TsBuf;
  If Expr = '' Then TsAdd(TL('Entrez une expression r'#130'guli'#138're.', 'Type a regular expression.'), CLR_BLACK)
  Else
  Begin
    ReReset;
    P := ReCompile(Expr, Not Checked(TsCase));
    If P < 0 Then TsAdd(TL('Erreur : ', 'Error: ') + ReErr, CLR_RED)
    Else
    Begin
      ReMulti := True; ReDotNl := Checked(TsDot); ReYield := False;
      NG := ReProg[P].Y;
      From := 0; Cnt := 0; Last := 0; Out := '';
      While (From <= N) And ReSearch(P, LongInt(B), N, From) Do
      Begin
        MS := ReCap[0]; ME := ReCap[1];
        Inc(Cnt);
        If Length(Out) < 250 Then
        Begin
          For K := Last To MS - 1 Do If Length(Out) < 250 Then Out := Out + Chr(B^[K]);
          Out := Out + ExpandStr(Repl, B);
        End;
        Last := ME;
        If ME = MS Then From := ME + 1 Else From := ME;
        If Cnt >= 2000 Then Break;
      End;
      For K := Last To N - 1 Do If Length(Out) < 250 Then Out := Out + Chr(B^[K]);
      If Cnt = 0 Then TsAdd(TL('Aucune correspondance.', 'No match.'), CLR_DARKRED)
      Else
      Begin
        TsAdd(NStr(Cnt) + TL(' correspondance(s) :', ' match(es):'), CLR_BLACK);
        { les premieres correspondances, avec leurs groupes }
        From := 0; K := 0;
        While (From <= N) And (K < 6) And ReSearch(P, LongInt(B), N, From) Do
        Begin
          MS := ReCap[0]; ME := ReCap[1];
          Inc(K);
          Line := 1; LS := 0;
          For G := 0 To MS - 1 Do
            If B^[G] = 10 Then
            Begin
              Inc(Line); LS := G + 1;
            End;
          S := IStr(K) + TL(' : ligne ', ': line ') + IStr(Line) + ', col. ' + IStr(MS - LS + 1) + ' ' +
               Shown(B, MS, ME);
          For G := 1 To MinI(NG, 3) Do
            If ReCap[2 * G] >= 0 Then S := S + ' \' + IStr(G) + '=' + Shown(B, ReCap[2 * G], ReCap[2 * G + 1]);
          TsAdd(S, CLR_DARKBLUE);
          If ME = MS Then From := ME + 1 Else From := ME;
        End;
        If Cnt > 6 Then TsAdd('...', CLR_DARKBLUE);
        TsAdd(TL('Apr'#138's remplacement :', 'After replacement:'), CLR_BLACK);
        Ln := '';
        For K := 1 To Length(Out) Do
          If Out[K] = #10 Then
          Begin
            TsAdd('  ' + Ln, CLR_DARKGREEN);
            Ln := '';
          End
          Else If Out[K] <> #13 Then Ln := Ln + Out[K];
        If Ln <> '' Then TsAdd('  ' + Ln, CLR_DARKGREEN);
      End;
    End;
  End;
  If DlgCl <> 0 Then Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure TsPaint(Ps : LongInt);
Var Y1, Y2, K, N : LongInt;
Begin
  Y1 := 206; Y2 := DlgH - 46;
  DTxt(Ps, 12, Y1 - 20, TL('R'#130'sultat :', 'Result:'), CLR_BLACK, CLR_PALEGRAY);
  DBar(Ps, 12, Y1, DlgW - 13, Y1, CLR_DARKGRAY); DBar(Ps, 12, Y1, 12, Y2, CLR_DARKGRAY);
  DBar(Ps, 12, Y2, DlgW - 13, Y2, CLR_WHITE); DBar(Ps, DlgW - 13, Y1, DlgW - 13, Y2, CLR_WHITE);
  DBar(Ps, 13, Y1 + 1, DlgW - 14, Y2 - 1, CLR_WHITE);
  N := (Y2 - Y1 - 4) Div 16;
  For K := 0 To MinI(TsResN, N) - 1 Do
    DTxt(Ps, 16, Y1 + 2 + K * 16, Copy(TsRes[K], 1, (DlgW - 32) Div 8), TsResC[K], CLR_WHITE);
End;

Procedure TestDialog;
Var W, H : LongInt; S : TSet;
Begin
  ReadUI(S);
  W := 560; H := 400;
  DlgKind := 2;
  If Not DlgOpen(TL('Tester l''expression r'#130'guli'#138're', 'Test the regular expression'), W, H) Then Exit;
  DLabel(TL('Expression :', 'Expression:'), 12, 8, 120);
  TsExpr := DEdit(136, 8, W - 148, 20, 255);
  DLabel(TL('Remplacer par :', 'Replace with:'), 12, 34, 120);
  TsRepl := DEdit(136, 34, W - 148, 21, 255);
  TsCase := DCtl(WC_BUTTON, Z(TL('Respecter la ~casse', 'Match ~case')), WS_TABSTOP Or BS_AUTOCHECKBOX, 12, 60, 200,
                 18, 22);
  TsDot := DCtl(WC_BUTTON, Z(TL('~. inclut le saut de ligne', '~Dot matches newline')), WS_TABSTOP Or BS_AUTOCHECKBOX,
                220, 60, 260, 18, 23);
  DLabel(TL('Texte d''essai :', 'Test text:'), 12, 82, 200);
  TsText := DCtl(WC_MLE, Z(''), WS_TABSTOP, 12, 102, W - 24, 78, 24);
  Dummy := DBtn(TL('~Tester', '~Test'), BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 96, 30);
  Dummy := DBtn(TL('~Appliquer', '~Apply'), BS_PUSHBUTTON, W - 208, H - 36, 96, ID_OK);
  Dummy := DBtn(TL('Fermer', 'Close'), BS_PUSHBUTTON, W - 104, H - 36, 92, ID_CANCEL);
  SetText(TsExpr, S.Srch);
  SetText(TsRepl, S.Repl);
  SetCheck(TsCase, S.CaseS);
  SetCheck(TsDot, S.DotNl);
  SetText(TsText, TL('Grep pour OS2Zero cherche dans OS2-Zero 2026,'#10'Warp 3 et Warp 4 : mots, chiffres 1234,'#10 +
                     'adresses comme info@exemple.org.',
                     'Grep for OS2Zero searches OS2-Zero 2026,'#10'Warp 3 and Warp 4: words, digits 1234,'#10 +
                     'addresses like info@example.org.'));
  TsRun;
  If DlgRun(TsExpr) = ID_OK Then
  Begin
    ReadUI(S);
    S.Srch := CtlText(TsExpr);
    S.Repl := CtlText(TsRepl);
    S.CaseS := Checked(TsCase);
    S.DotNl := Checked(TsDot);
    S.Regex := True;
    DlgClose;
    WriteUI(S);
  End
  Else DlgClose;
End;

{ ---------- 3. Preselections ---------- }

Const
  PsPrefix = 'Preselection:';

Procedure PsFill;
Var K, J : LongInt; S : String; Dup : Boolean;
Begin
  PsN := 0;
  For K := 0 To IniN - 1 Do
    If (Copy(IniSec[K], 1, Length(PsPrefix)) = PsPrefix) And (PsN < 64) Then
    Begin
      S := Copy(IniSec[K], Length(PsPrefix) + 1, 47);
      Dup := False;
      For J := 0 To PsN - 1 Do If UpStr(PsNames[J]) = UpStr(S) Then Dup := True;
      If Not Dup Then
      Begin
        PsNames[PsN] := S;
        Inc(PsN);
      End;
    End;
  Dummy := WinSendMsg(PsList, LM_DELETEALL, 0, 0);
  For K := 0 To PsN - 1 Do Dummy := WinSendMsg(PsList, LM_INSERTITEM, -1, Z(PsNames[K]));
End;

Procedure PsLoad(Const Nm : String);
Var S : TSet; P : String;
Begin
  ReadUI(S);
  P := S.Path;
  SetLoad(PsPrefix + Nm, S);
  S.Path := P;
  WriteUI(S);
End;

Procedure PsSave(Const Nm : String);
Var S : TSet;
Begin
  ReadUI(S);
  S.Path := '';
  IniDelSec(PsPrefix + Nm);
  SetSave(PsPrefix + Nm, S);
  IniSave;
End;

Procedure PresetDialog;
Var W, H : LongInt;
Begin
  W := 420; H := 290;
  DlgKind := 3;
  If Not DlgOpen(TL('Pr'#130's'#130'lections', 'Presets'), W, H) Then Exit;
  DLabel(TL('Pr'#130's'#130'lections enregistr'#130'es (ZGREP.INI) :', 'Saved presets (ZGREP.INI):'), 12, 8, W - 24);
  PsList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 30, W - 24, 150, 40);
  DLabel(TL('Nom :', 'Name:'), 12, 192, 60);
  PsName := DEdit(76, 192, W - 88, 41, 40);
  DLabel(TL('(textes, options et filtres ; sans le dossier)',
            '(texts, options and filters; not the folder)'), 12, 216, W - 24);
  Dummy := DBtn(TL('~Charger', '~Load'), BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 36, 92, ID_OK);
  Dummy := DBtn(TL('~Enregistrer', '~Save'), BS_PUSHBUTTON, 110, H - 36, 104, 31);
  Dummy := DBtn(TL('~Supprimer', '~Delete'), BS_PUSHBUTTON, 220, H - 36, 96, 32);
  Dummy := DBtn(TL('Fermer', 'Close'), BS_PUSHBUTTON, W - 98, H - 36, 86, ID_CANCEL);
  PsFill;
  Dummy := DlgRun(PsName);
  DlgClose;
End;

{ ---------- commandes des boites ---------- }

Procedure DlgCmd(Id : LongInt);
Var S : String; K : LongInt;
Begin
  Case DlgKind Of
    1 :
      If Id = ID_OK Then
      Begin
        S := Trim(CtlText(FdEdit));
        If DirExists(S) Then
        Begin
          FdResult := S;
          DlgEnd := ID_OK;
        End
        Else Dummy := WinAlarm(HWND_DESKTOP, 0);
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    2 :
      If Id = 30 Then TsRun
      Else If (Id = ID_OK) Or (Id = ID_CANCEL) Then DlgEnd := Id;
    3 :
      Begin
        S := Trim(CtlText(PsName));
        If Id = ID_OK Then
        Begin
          If S = '' Then
          Begin
            K := WinSendMsg(PsList, LM_QUERYSELECTION, -1, 0);
            If (K >= 0) And (K < PsN) Then S := PsNames[K];
          End;
          If S = '' Then Dummy := WinAlarm(HWND_DESKTOP, 0)
          Else
          Begin
            PsLoad(S);
            DlgEnd := ID_OK;
          End;
        End
        Else If Id = 31 Then
        Begin
          If S = '' Then Dummy := WinAlarm(HWND_DESKTOP, 0)
          Else
          Begin
            PsSave(S);
            PsFill;
          End;
        End
        Else If Id = 32 Then
        Begin
          If S <> '' Then
          Begin
            IniDelSec(PsPrefix + S);
            IniSave;
            PsFill;
            SetText(PsName, '');
          End;
        End
        Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
      End;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Var K : LongInt;
Begin
  Case DlgKind Of
    1 :
      If Id = 11 Then
      Begin
        K := WinSendMsg(FdList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < FdN) Then
        Begin
          If Code = LN_ENTER Then FdFill(FdPathOf(K))
          Else If (Code = LN_SELECT) And (FdItem[K] <> '..') Then SetText(FdEdit, FdPathOf(K));
        End;
      End;
    2 :
      If ((Id = 20) Or (Id = 21)) And (Code = EN_CHANGE) Then TsRun
      Else If ((Id = 22) Or (Id = 23)) And (Code = BN_CLICKED) Then TsRun;
    3 :
      If Id = 40 Then
      Begin
        K := WinSendMsg(PsList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < PsN) Then
        Begin
          If Code = LN_SELECT Then SetText(PsName, PsNames[K])
          Else If Code = LN_ENTER Then
          Begin
            PsLoad(PsNames[K]);
            DlgEnd := ID_OK;
          End;
        End;
      End;
  End;
End;

Procedure DlgPaint(Ps : LongInt);
Begin
  If DlgKind = 2 Then TsPaint(Ps);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  MAddS(TL('Grep pour OS2Zero cherche un texte ou une expression r'#130'guli'#138're dans les fichiers d''un dossier ',
           'Grep for OS2Zero searches a text or a regular expression in the files of a folder '));
  MAddS(TL('(et de ses sous-dossiers), et peut le remplacer.'#10#10, '(and its subfolders), and can replace it.'#10#10));
  MAddS(TL('Rechercher dans : dossiers, unit'#130's ou fichiers s'#130'par'#130's par |.'#10,
           'Search in: folders, drives or files separated by |.'#10));
  MAddS(TL('Rechercher (Entr'#130'e) liste les fichiers et les occurrences, sans rien modifier ; Remplacer fait ',
           'Search (Enter) lists the files and the matches, changing nothing; Replace does '));
  MAddS(TL('la recherche puis le remplacement, apr'#138's confirmation (copies .BAK si l''option est coch'#130'e).'#10,
           'the search then the replacement, after confirmation (.BAK copies if checked).'#10));
  MAddS(TL('Noms de fichiers : masques s'#130'par'#130's par | ; -masque exclut (ex. *.PAS|*.TXT|-*.BAK).'#10,
           'File names: masks separated by |; -mask excludes (e.g. *.PAS|*.TXT|-*.BAK).'#10));
  MAddS(TL('Exclure dossiers : expression r'#130'guli'#138're sur le nom du dossier (ex. ^(TMP|BUILD)$).'#10#10,
           'Exclude folders: regular expression on the folder name (e.g. ^(TMP|BUILD)$).'#10#10));
  MAddS(TL('Fichiers : nom, taille, nombre de correspondances, chemin, encodage, date ; Contenu : chaque ',
           'Files: name, size, number of matches, path, encoding, date; Content: each '));
  MAddS(TL('correspondance (ligne, colonne, texte). Clic sur un en-t'#136'te : tri. Double-clic ou Entr'#130'e : ',
           'match (line, column, text). Click a header: sort. Double-click or Enter: '));
  MAddS(TL('ouvrir le fichier. Bouton 2 : menu contextuel.'#10#10, 'open the file. Button 2: context menu.'#10#10));
  MAddS(TL('Touches : Entr'#130'e rechercher, Echap arr'#136'ter, F1 aide, F3 quitter, F5 rechercher, F11 agrandir ',
           'Keys: Enter search, Esc stop, F1 help, F3 exit, F5 search, F11 enlarge '));
  MAddS(TL('la liste, Ctrl+T tester l''expression, Ctrl+C copier le chemin.'#10#10,
           'the list, Ctrl+T test the expression, Ctrl+C copy the path.'#10#10));
  MAddS(TL('Ligne de commande : ZGREP [dossier] [/SEARCH:texte] [/REPLACE:texte] [/REGEX] [/TEXT] [/CASE] ',
           'Command line: ZGREP [folder] [/SEARCH:text] [/REPLACE:text] [/REGEX] [/TEXT] [/CASE] '));
  MAddS('[/MASK:...] [/CONTENT] [/RUN] [/TEST]');
  Dummy := MShow(TL('Aide - ', 'Help - ') + AppTitle, MB_OK Or MB_INFORMATION);
End;

Procedure ShowRxHelp;
Begin
  MClr;
  MAddS(TL('Expressions r'#130'guli'#138'res :'#10#10, 'Regular expressions:'#10#10));
  MAddS(TL('.  un caract'#138're   *  0 fois ou plus   +  1 ou plus'#10,
           '.  any character   *  0 or more   +  1 or more'#10));
  MAddS(TL('?  0 ou 1 fois    {m} {m,} {m,n}  r'#130'p'#130'titions'#10,
           '?  0 or 1 time    {m} {m,} {m,n}  repetitions'#10));
  MAddS(TL('[abc] [a-z] [^0-9] [[:alpha:]]  classes'#10, '[abc] [a-z] [^0-9] [[:alpha:]]  classes'#10));
  MAddS(TL('^  d'#130'but de ligne   $  fin de ligne   a|b  a ou b'#10,
           '^  start of line   $  end of line   a|b  a or b'#10));
  MAddS(TL('( ) groupe (rappel : \1..\9)  (?: ) sans capture'#10,
           '( ) group (recall: \1..\9)  (?: ) non-capturing'#10));
  MAddS(TL('\d chiffre   \w lettre ou chiffre   \s espace'#10, '\d digit   \w word character   \s space'#10));
  MAddS(TL('\D \W \S : le contraire   \b limite de mot'#10, '\D \W \S: the opposite   \b word boundary'#10));
  MAddS(TL('\< d'#130'but de mot   \> fin de mot   \t \n \r'#10, '\< word start   \> word end   \t \n \r'#10));
  MAddS(TL('\. \* \\ ... : caract'#138'res litt'#130'raux'#10#10, '\. \* \\ ...: literal characters'#10#10));
  MAddS(TL('Remplacer par : $0 (tout), $1..$9 ou \1..\9'#10, 'Replace with: $0 (whole), $1..$9 or \1..\9'#10));
  MAddS(TL('(groupes) ; \n saut de ligne ; \t tabulation ;'#10'$$ : le caract'#138're $.'#10#10,
           '(groups); \n new line; \t tab;'#10'$$: the $ character.'#10#10));
  MAddS(TL('Exemples :'#10, 'Examples:'#10));
  MAddS('   ^\s*Procedure\s+\w+'#10'   \b(19|20)\d\d\b'#10'   (\w+)@(\w+)\.com  ->  $2 : $1');
  Dummy := MShow(TL('Expressions r'#130'guli'#138'res', 'Regular expressions'), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS(AppTitle + #10#10);
  MAddS(TL('Recherche et remplacement de texte et d''expressions r'#130'guli'#138'res dans les fichiers.'#10,
           'Search and replace of text and regular expressions in files.'#10));
  MAddS(TL('Moteur d''expressions r'#130'guli'#138'res repris de la commande GREP de LINUX-0.'#10#10,
           'Regular expression engine taken from the GREP command of LINUX-0.'#10#10));
  MAddS('OS2-Zero - Sylvain Maltais (support@gladir.com)'#10'https://www.gladir.com/os2-0');
  Dummy := MShow(TL('Informations sur le produit', 'Product information'), MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Travail : lancer, suivre, arreter                                     }
{ ==================================================================== }

{ chaque element de "Rechercher dans" existe-t-il ? ('' ou le premier absent) }
Function BadRoot(Const P : String) : String;
Var K : LongInt; S : String;
Begin
  BadRoot := '';
  S := '';
  For K := 1 To Length(P) + 1 Do
    If (K > Length(P)) Or (P[K] = '|') Then
    Begin
      S := Trim(S);
      If (S <> '') And Not DirExists(S) And Not FileExists(S) Then
      Begin
        BadRoot := S;
        Exit;
      End;
      S := '';
    End
    Else S := S + P[K];
End;

Procedure StartWork(Rep : Boolean);
Var E : String; R : LongInt;
Begin
  If Running Then Exit;
  ReadUI(Cur);
  If Cur.Path = '' Then
  Begin
    Dummy := Ask(TL('Indiquez le dossier o'#151' chercher (champ "Rechercher dans").',
                    'Type the folder to search ("Search in" field).'), AppTitle, MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, HPath);
    Exit;
  End;
  E := BadRoot(Cur.Path);
  If E <> '' Then
  Begin
    Dummy := Ask(TL('Dossier ou fichier introuvable :', 'Folder or file not found:') + #10 + E, AppTitle,
                 MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, HPath);
    Exit;
  End;
  If Rep And (Cur.Srch = '') Then
  Begin
    Dummy := Ask(TL('Indiquez le texte '#133' remplacer (champ "Chercher").', 'Type the text to replace ("Find" field).'),
                 AppTitle, MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, HSrch);
    Exit;
  End;
  PRoots := Cur.Path; PSearch := Cur.Srch; PRepl := Cur.Repl;
  PRegex := Cur.Regex; PCase := Cur.CaseS; PDotNl := Cur.DotNl; PBackup := Cur.Backup; PUtf8 := Cur.Utf8;
  PSubdirs := Cur.Subdirs; PHidden := Cur.Hidden; PSys := Cur.Sys; PBinary := Cur.Binary; PNameRx := Cur.NameRx;
  PSizeMode := Cur.SizeMode; PSizeKB := Cur.SizeKB; PReplace := Rep;
  E := Prepare(Cur.Names, Cur.Excl);
  If E <> '' Then
  Begin
    Dummy := Ask(E, AppTitle, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Rep Then
  Begin
    If Not AllocRepl Then
    Begin
      Dummy := Ask(TL('M'#130'moire insuffisante pour le remplacement.', 'Not enough memory to replace.'), AppTitle,
                   MB_OK Or MB_ERROR);
      Exit;
    End;
    MClr;
    MAddS(TL('Remplacer ', 'Replace ') + #174 + Copy(Cur.Srch, 1, 60) + #175 + TL(' par ', ' with ') + #174 +
          Copy(Cur.Repl, 1, 60) + #175 + #10);
    MAddS(TL('dans les fichiers de : ', 'in the files of: ') + Copy(Cur.Path, 1, 120));
    If Cur.Names <> '' Then MAddS(' (' + Copy(Cur.Names, 1, 60) + ')');
    MAddS(#10#10);
    If Cur.Backup Then
      MAddS(TL('Une copie de sauvegarde (.BAK) de chaque fichier modifi'#130' sera faite.',
               'A backup copy (.BAK) of each modified file will be made.'))
    Else MAddS(TL('ATTENTION : aucune copie de sauvegarde ne sera faite.', 'WARNING: no backup copy will be made.'));
    MAddS(#10#10 + TL('Continuer ?', 'Continue?'));
    If MShow(TL('Remplacer', 'Replace'), MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  NFil := 0; NHit := 0; NHitPub := 0;
  StFiles := 0; StSkip := 0; StMatch := 0; StFound := 0; StRepl := 0; StDirs := 0; StErr := 0;
  Sel := -1; Top := 0; FSorted := 0; HSorted := 0;
  WStop := False; WasStopped := False; LastRepl := Rep;
  WCur := '';
  WState := 1; Running := True;
  ShownF := -1; ShownH := -1;
  Tid := 0;
  R := DosCreateThread(LongInt(@Tid), LongInt(@WorkerThread), 0, 0, 1048576);
  If R <> 0 Then
  Begin
    WState := 0; Running := False;
    Dummy := Ask(TL('Impossible de cr'#130'er le fil de recherche (', 'Cannot create the search thread (') + IStr(R) +
                 ').', AppTitle, MB_OK Or MB_ERROR);
  End;
  SyncUI;
  RefreshList;
End;

Procedure StopWork;
Begin
  If Running Then
  Begin
    WStop := True;
    WasStopped := True;
  End;
End;

Procedure Finished;
Begin
  WState := 0;
  Running := False;
  ApplySort;
  If (Sel < 0) And (ShowCount > 0) Then Sel := 0;
  SyncUI;
  RefreshList;
  If LastRepl And (StErr > 0) Then
    Dummy := Ask(NStr(StErr) + TL(' fichier(s) n''ont pas pu '#136'tre modifi'#130's (lecture seule ou disque plein).',
                                  ' file(s) could not be modified (read-only or disk full).'), AppTitle,
                 MB_OK Or MB_WARNING);
End;

Procedure TimerTick;
Begin
  If WState = 2 Then
  Begin
    Finished;
    Exit;
  End;
  If Not Running Then Exit;
  Inc(Phase);
  If (NFil <> ShownF) Or (NHitPub <> ShownH) Then
  Begin
    ShownF := NFil; ShownH := NHitPub;
    RefreshList;
  End
  Else RefreshStatus;
End;

Procedure SetView(V : LongInt);
Begin
  If V = View Then
  Begin
    SyncUI;
    Exit;
  End;
  View := V;
  Sel := -1; Top := 0;
  If ShowCount > 0 Then Sel := 0;
  SyncUI;
  RefreshList;
End;

Procedure Toggle(H : LongInt);
Begin
  SetCheck(H, Not Checked(H));
  SyncMenu;
End;

Procedure SetRadio(HOn, HOff1, HOff2 : LongInt);
Begin
  SetCheck(HOn, True);
  If HOff1 <> 0 Then SetCheck(HOff1, False);
  If HOff2 <> 0 Then SetCheck(HOff2, False);
  SyncMenu;
End;

Procedure ClearResults;
Begin
  If Running Then Exit;
  NFil := 0; NHit := 0; NHitPub := 0; FSorted := 0; HSorted := 0;
  StFiles := 0; StSkip := 0; StMatch := 0; StFound := 0; StRepl := 0; StErr := 0;
  WasStopped := False; LastRepl := False;
  Sel := -1; Top := 0;
  SyncUI;
  RefreshList;
End;

Procedure Command(Id : LongInt);
Var P : String;
Begin
  Case Id Of
    cmSearch, ID_BSEARCH : StartWork(False);
    cmReplace, ID_BREPL : StartWork(True);
    cmStop, ID_BSTOP : StopWork;
    cmBrowse, ID_BROWSE :
      If Not Running Then
      Begin
        P := CtlText(HPath);
        If BrowseDialog(P) Then SetText(HPath, P);
      End;
    cmOpen : OpenSel(False);
    cmOpenNp : OpenSel(True);
    cmOpenDir : OpenSelDir;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmCopyPath : CopySel(False);
    cmCopyName : CopySel(True);
    cmCopyAll : CopyAll;
    cmClear : ClearResults;
    cmRegex : SetRadio(HRRx, HRTx, 0);
    cmText : SetRadio(HRTx, HRRx, 0);
    cmCase : Toggle(HCase);
    cmDotNl : Toggle(HDotNl);
    cmTest, ID_BTEST : If Not Running Then TestDialog;
    cmVFiles : SetView(0);
    cmVCont : SetView(1);
    cmBig : SetBig(Not Big);
    cmPresets, ID_BPRESET : If Not Running Then PresetDialog;
    cmBackup : Toggle(HBackup);
    cmUtf8 : Toggle(HUtf8);
    cmSub : Toggle(HSub);
    cmHid : Toggle(HHid);
    cmSys : Toggle(HSys);
    cmBin : Toggle(HBin);
    cmHelp : ShowHelp;
    cmRxHelp : ShowRxHelp;
    cmAbout : ShowAbout;
  End;
End;

{ boutons radio dans la zone cliente (pas dans une boite de dialogue) :
  decocher les autres soi-meme }
Procedure Control(Id, Code : LongInt);
Begin
  If Code <> BN_CLICKED Then Exit;
  Case Id Of
    ID_RRX : SetRadio(HRRx, HRTx, 0);
    ID_RTX : SetRadio(HRTx, HRRx, 0);
    ID_SZALL : SetRadio(HSzAll, HSzLt, HSzGt);
    ID_SZLT : SetRadio(HSzLt, HSzAll, HSzGt);
    ID_SZGT : SetRadio(HSzGt, HSzAll, HSzLt);
    ID_NMASK : SetRadio(HNMask, HNRx, 0);
    ID_NRX : SetRadio(HNRx, HNMask, 0);
    ID_VFILES : SetView(0);
    ID_VCONT : SetView(1);
    ID_CASE, ID_DOTNL, ID_BACKUP, ID_UTF8, ID_SUB, ID_HID, ID_SYS, ID_BIN : SyncMenu;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt; OnList : Boolean;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  OnList := WinQueryFocus(HWND_DESKTOP) = Client;
  If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_CTRL) <> 0) And (Ch > 0) And (Ch < 32) Then
  Begin
    If (Ch = 20) Or (Ch = Ord('t')) Or (Ch = Ord('T')) Then
    Begin
      Command(cmTest);
      Exit;
    End;
    If OnList And ((Ch = 3) Or (Ch = Ord('c')) Or (Ch = Ord('C'))) Then
    Begin
      CopySel(False);
      Exit;
    End;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_ESC : Begin StopWork; Exit; End;
      VK_F1 : Begin ShowHelp; Exit; End;
      VK_F3 : Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
      VK_F5 : Begin StartWork(False); Exit; End;
      VK_F11 : Begin SetBig(Not Big); Exit; End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If OnList And (Sel >= 0) Then OpenSel(False) Else StartWork(False);
          Exit;
        End;
    End;
    If OnList Then
      Case Vk Of
        VK_UP : Begin SetSel(Sel - 1); Exit; End;
        VK_DOWN : Begin SetSel(Sel + 1); Exit; End;
        VK_PAGEUP : Begin SetSel(Sel - VisRows); Exit; End;
        VK_PAGEDOWN : Begin SetSel(Sel + VisRows); Exit; End;
        VK_HOME : Begin SetSel(0); Exit; End;
        VK_END : Begin SetSel(ShowCount - 1); Exit; End;
        VK_F10 :
          If (Fl And KC_SHIFT) <> 0 Then
          Begin
            Context(LX1 + 40, CH - (LY1 + 2 + HdrH + (Sel - Top + 1) * RowH));
            Exit;
          End;
      End;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var K : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL : Control(Lo16(Mp1), Hi16(Mp1));
    WM_BUTTON1DOWN :
      If ListMouse(Mp1, False, False) Then MainProc := 1
      Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_BUTTON1DBLCLK :
      If ListMouse(Mp1, True, False) Then MainProc := 1
      Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_BUTTON2DOWN :
      If ListMouse(Mp1, False, True) Then MainProc := 1
      Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    $0070 :                                    { WM_MOUSEMOVE }
      Begin
        If Dragging Then DragTo(CH - 1 - SHi(Mp1));
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    $0072 :                                    { WM_BUTTON1UP }
      Begin
        Dragging := False;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CHAR :
      If KeyChar(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CLOSE :
      Begin
        If Running Then
        Begin
          WStop := True;
          K := 0;
          While (WState = 1) And (K < 100) Do
          Begin
            Dummy := DosSleep(50);
            Inc(K);
          End;
        End;
        ReadUI(Cur);
        SetSave('Dernier', Cur);
        IniSave;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur le port serie COM1                     }
{ ==================================================================== }

Var
  TNum, TOk : LongInt;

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

Procedure Check(Const Nm : String; Ok : Boolean; Const Info : String);
Begin
  Inc(TNum);
  If Ok Then
  Begin
    Inc(TOk);
    Log('  ok     ' + Nm);
  End
  Else Log('  ECHEC  ' + Nm + '  (' + Info + ')');
End;

{ ExpS : debut attendu ; -1 : pas trouve ; -2 : erreur de compilation attendue }
Procedure RxT(Const Pat, Txt : String; Ic : Boolean; ExpS, ExpE : LongInt);
Var P : LongInt; B : Array[0..299] Of Byte; Ok, F : Boolean; Info : String;
Begin
  ReReset;
  P := ReCompile(Pat, Ic);
  Info := '';
  If ExpS = -2 Then
  Begin
    Ok := P < 0;
    Info := 'compilation acceptee';
  End
  Else If P < 0 Then
  Begin
    Ok := False;
    Info := 'erreur : ' + ReErr;
  End
  Else
  Begin
    PutZ(LongInt(@B), Txt);
    ReMulti := False; ReDotNl := False;
    F := ReSearch(P, LongInt(@B), Length(Txt), 0);
    If F Then
    Begin
      Ok := (ReCap[0] = ExpS) And (ReCap[1] = ExpE);
      Info := 'trouve ' + IStr(ReCap[0]) + '..' + IStr(ReCap[1]);
    End
    Else
    Begin
      Ok := ExpS = -1;
      Info := 'pas trouve';
    End;
  End;
  Check('regex ' + Pat + ' / ' + Txt, Ok, Info);
End;

Procedure MkT(Const G, Nm : String; Exp : Boolean);
Begin
  MaskParse(G);
  Check('masque ' + G + ' / ' + Nm, MaskOk(Nm) = Exp, '');
End;

Function BufOf(Const S : String; B : PBytes) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B^[K - 1] := Ord(S[K]);
  BufOf := Length(S);
End;

Procedure PutFile(Const P, S : String);
Var B : Array[0..299] Of Byte;
Begin
  Dummy := WriteFile(P, @B, BufOf(S, @B));
End;

{ contenu d'un fichier (256 octets au plus) }
Function GetFile(Const P : String) : String;
Var H, Act, N, K : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  GetFile := '?';
  H := 0; Act := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  N := 0;
  Dummy := DosRead(H, LongInt(@B), 255, LongInt(@N));
  Dummy := DosClose(H);
  { (S[K] directement : une concatenation de Chr(0) ne donne rien) }
  S[0] := Chr(N);
  For K := 0 To N - 1 Do S[K + 1] := Chr(B[K]);
  GetFile := S;
End;

{ recherche sur l'arbre d'essai (dans ce fil) }
Procedure TSearch(Const Root, Srch, Names, Excl : String; Rx, Sub, Bin, Dot, Rep : Boolean; Const Repl : String);
Var E : String;
Begin
  PRoots := Root; PSearch := Srch; PRepl := Repl;
  PRegex := Rx; PCase := False; PDotNl := Dot; PBackup := True; PUtf8 := False;
  PSubdirs := Sub; PHidden := False; PSys := False; PBinary := Bin; PNameRx := False;
  PSizeMode := 0; PSizeKB := 0; PReplace := Rep;
  WStop := False;
  E := Prepare(Names, Excl);
  If E <> '' Then Log('  (preparation : ' + E + ')');
  RunSearch;
End;

Function HexS(Const S : String) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To MinI(Length(S), 40) Do
    R := R + Hx[(Ord(S[K]) Shr 4) + 1] + Hx[(Ord(S[K]) And 15) + 1];
  HexS := IStr(Length(S)) + ':' + R;
End;

Function Stats : String;
Begin
  Stats := IStr(NFil) + ' fichiers, ' + IStr(StMatch) + ' corresp., ' + IStr(StSkip) + ' ignores, ' +
           IStr(StFiles) + ' examines, ' + IStr(StRepl) + ' modifies';
End;

Function HasFile(Const Nm : String) : Boolean;
Var K : LongInt;
Begin
  HasFile := False;
  For K := 0 To NFil - 1 Do
    If UpStr(FileNm(FR(K))) = UpStr(Nm) Then HasFile := True;
End;

Function FileIdx(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  FileIdx := -1;
  For K := 0 To NFil - 1 Do
    If UpStr(FileNm(FR(K))) = UpStr(Nm) Then FileIdx := K;
End;

Procedure RunTests;
Var B : Array[0..299] Of Byte; D : Array[0..299] Of Byte; N, K, M : LongInt; Lossy : Boolean;
    Root, S, Big : String; H, Act, W : LongInt;
Begin
  TNum := 0; TOk := 0;
  Log('ZGREP /TEST : debut (Grep pour OS2Zero)');
  Log('- moteur d''expressions regulieres');
  RxT('abc', 'xxabcxx', False, 2, 5);
  RxT('a.c', 'abc', False, 0, 3);
  RxT('a.*c', 'abcbc', False, 0, 5);
  RxT('ab+c', 'abbbc', False, 0, 5);
  RxT('ab?c', 'ac', False, 0, 2);
  RxT('colou?r', 'color', False, 0, 5);
  RxT('^abc', 'abc def', False, 0, 3);
  RxT('^def', 'abc def', False, -1, 0);
  RxT('def$', 'abc def', False, 4, 7);
  RxT('[0-9]+', 'ab123c', False, 2, 5);
  RxT('[^a-z]+', 'abc123', False, 3, 6);
  RxT('\d{3}', 'a12b345', False, 4, 7);
  RxT('\d{2,3}', '1 22 4444', False, 2, 4);
  RxT('x{2,}', 'axxxb', False, 1, 4);
  RxT('\w+', '  hello!', False, 2, 7);
  RxT('\s+', 'a  b', False, 1, 3);
  RxT('\bcat\b', 'concat cat', False, 7, 10);
  RxT('cat|dog', 'hotdog', False, 3, 6);
  RxT('(ab)+', 'ababx', False, 0, 4);
  RxT('(a|b)c', 'xbc', False, 1, 3);
  RxT('ABC', 'xabcx', True, 1, 4);
  RxT('ABC', 'xabcx', False, -1, 0);
  RxT('[A-Z]+', 'abc', True, 0, 3);
  RxT('a\.b', 'axb a.b', False, 4, 7);
  RxT(#130't'#130, 'ETE '#144'T'#144, True, 4, 7);
  RxT('^$', '', False, 0, 0);
  RxT('(a', 'a', False, -2, 0);
  RxT('[abc', 'a', False, -2, 0);
  RxT('a{2}b', 'aaab', False, 1, 4);
  RxT('(\d+)-\1', '12-12', False, 0, 5);
  RxT('\D+', '12ab34', False, 2, 4);
  RxT('(?:ab)+c', 'xababc', False, 1, 6);
  RxT('[\d.]+', 'v 1.25 b', False, 2, 6);
  RxT('\<ou', 'vous ou', False, 5, 7);
  RxT('[[:upper:]]+', 'abCDe', False, 2, 4);
  RxT('*a', 'a', False, -2, 0);
  { groupes et remplacement }
  ReReset;
  M := ReCompile('(\w+)@(\w+)', False);
  N := BufOf('mail: bob@host', @B);
  ReMulti := False; ReDotNl := False;
  Check('groupes (\w+)@(\w+)', ReSearch(M, LongInt(@B), N, 0) And (ReCap[2] = 6) And (ReCap[3] = 9) And
        (ReCap[4] = 10) And (ReCap[5] = 14), IStr(ReCap[2]) + ' ' + IStr(ReCap[3]));
  ReReset;
  M := ReCompile('(\w+) (\w+)', False);
  N := BufOf('hello world', @B);
  If ReSearch(M, LongInt(@B), N, 0) Then S := ExpandStr('$2 \1!', @B) Else S := '';
  Check('remplacement $2 \1', S = 'world hello!', S);
  { . et le saut de ligne }
  ReReset;
  M := ReCompile('a.b', False);
  N := BufOf('a'#10'b', @B);
  ReMulti := True; ReDotNl := True;
  Check('. inclut le saut de ligne', ReSearch(M, LongInt(@B), N, 0), '');
  ReDotNl := False;
  Check('. sans le saut de ligne', Not ReSearch(M, LongInt(@B), N, 0), '');
  ReReset;
  M := ReCompile('^b$', False);
  ReMulti := True;
  Check('^ et $ dans un texte de plusieurs lignes', ReSearch(M, LongInt(@B), N, 0) And (ReCap[0] = 2), '');
  { expression qui exploserait : abandon sans planter }
  ReReset;
  M := ReCompile('(a*)*b', False);
  N := BufOf('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaac', @B);
  ReMulti := False;
  Check('garde-fou (a*)*b', Not ReSearch(M, LongInt(@B), N, 0), '');

  Log('- masques de noms');
  MkT('*.PAS|*.TXT', 'x.pas', True);
  MkT('*.*|-*.BAK', 'A.BAK', False);
  MkT('', 'readme', True);
  MkT('-*.BAK', 'A.TXT', True);
  MkT('a?.c', 'ab.c', True);
  MkT('a?.c', 'abc.c', False);
  MkT('*.*', 'MAKEFILE', True);
  MkT('*.PAS;*.INC', 'Z.INC', True);

  Log('- encodages');
  N := BufOf('caf'#$C3#$A9, @B);
  Lossy := False;
  M := DecUtf8(@B, @D, N, Lossy);
  Check('UTF-8 -> 850 (e accent aigu)', (M = 4) And (D[3] = 130) And Not Lossy, IStr(M) + ' ' + IStr(D[3]));
  M := Encode(@D, @B, 4, E_UTF8, 200);
  Check('850 -> UTF-8', (M = 5) And (B[3] = $C3) And (B[4] = $A9), IStr(M));
  N := BufOf(#$FF#$FE'h'#0'i'#0#$AC#$20, @B);
  Lossy := False;
  M := DecUtf16(Pointer(LongInt(@B) + 2), @D, N - 2, False, Lossy);
  Check('UTF-16LE -> 850 (euro : sans equivalent)', (M = 3) And (D[0] = Ord('h')) And (D[2] = Ord('?')) And Lossy,
        IStr(M));
  N := BufOf('abc'#0'def', @B);
  Check('detection binaire', Detect(@B, N, False) = E_BIN, '');
  N := BufOf('caf'#$C3#$A9, @B);
  Check('detection UTF-8', Detect(@B, N, False) = E_UTF8, '');
  N := BufOf('caf'#130, @B);
  Check('detection ANSI', Detect(@B, N, False) = E_ANSI, '');

  Log('- recherche dans un arbre de fichiers');
  Root := 'D:\ZGTEST';
  If DosCreateDir(Z(Root), 0) <> 0 Then
    If Not DirExists(Root) Then
    Begin
      Root := 'C:\ZGTEST';
      Dummy := DosCreateDir(Z(Root), 0);
    End;
  Log('  arbre : ' + Root);
  Dummy := DosCreateDir(Z(Root + '\SUB'), 0);
  Dummy := DosCreateDir(Z(Root + '\SUB\DEEP'), 0);
  PutFile(Root + '\A.TXT', 'Bonjour OS2-Zero'#13#10'ligne deux'#13#10'OS2-Zero encore'#13#10);
  PutFile(Root + '\SUB\B.PAS', 'program b;'#13#10'begin writeln(''OS2-Zero'') end.'#13#10);
  PutFile(Root + '\SUB\C.BAK', 'OS2-Zero');
  PutFile(Root + '\SUB\DEEP\D.TXT', #$EF#$BB#$BF'caf'#$C3#$A9' OS2-Zero'#13#10);
  PutFile(Root + '\E.BIN', 'MZ'#0#1#2'OS2-Zero'#0);
  PutFile(Root + '\U16.TXT', #$FF#$FE'O'#0'S'#0'2'#0'-'#0'Z'#0'e'#0'r'#0'o'#0#13#0#10#0);
  PutFile(Root + '\F.TXT', 'gar'#$C3#$A7'on'#13#10);
  Dummy := DosDelete(Z(Root + '\A.TXT.BAK'));
  Dummy := DosDelete(Z(Root + '\A.BAK'));
  ChunkSz := BufMax;
  TSearch(Root, 'OS2-Zero', '*.*|-*.BAK', '', False, True, False, False, False, '');
  Check('texte OS2-Zero (sous-dossiers, -*.BAK) : 4 fichiers, 5 corresp., 1 ignore',
        (NFil = 4) And (StMatch = 5) And (StSkip = 1) And HasFile('U16.TXT') And HasFile('D.TXT') And
        Not HasFile('C.BAK'), Stats);
  K := FileIdx('D.TXT');
  Check('encodage de D.TXT : UTF8BOM', (K >= 0) And (FR(MaxI(K, 0))^.Enc = E_UTF8B), '');
  K := FileIdx('U16.TXT');
  Check('encodage de U16.TXT : UTF16LE', (K >= 0) And (FR(MaxI(K, 0))^.Enc = E_U16LE), '');
  Check('vue Contenu : 5 lignes', NHitPub = 5, IStr(NHitPub));
  K := 0;
  For M := 0 To NHitPub - 1 Do
    If (FileNm(FR(HR(M)^.F)) = 'A.TXT') And (HR(M)^.Line = 3) And (HR(M)^.Col = 1) Then K := 1;
  Check('A.TXT ligne 3 colonne 1', K = 1, '');
  TSearch(Root, 'OS2-Zero', '*.*|-*.BAK', '', False, True, True, False, False, '');
  Check('avec les fichiers binaires : 5 fichiers', (NFil = 5) And HasFile('E.BIN'), Stats);
  TSearch(Root, 'CAF'#144, '', '', False, True, False, False, False, '');
  Check('caf'#130' (UTF-8, casse ignoree) dans D.TXT', (NFil = 1) And HasFile('D.TXT'), Stats);
  TSearch(Root, 'GAR'#128'ON', '', '', False, True, False, False, False, '');
  Check('GAR'#128'ON dans F.TXT (UTF-8 sans marque)', (NFil = 1) And HasFile('F.TXT'), Stats);
  TSearch(Root, '^ligne', '', '', True, True, False, False, False, '');
  Check('regex ^ligne : A.TXT ligne 2', (NFil = 1) And (NHitPub = 1) And (HR(0)^.Line = 2), Stats);
  TSearch(Root, 'OS2-Zero', '*.*|-*.BAK', '', False, False, False, False, False, '');
  Check('sans sous-dossiers : 2 fichiers', (NFil = 2) And HasFile('A.TXT') And HasFile('U16.TXT'), Stats);
  TSearch(Root, 'OS2-Zero', '*.*|-*.BAK', 'DEEP', False, True, False, False, False, '');
  Check('dossier DEEP exclu : 3 fichiers', (NFil = 3) And Not HasFile('D.TXT'), Stats);
  TSearch(Root, '', '*.TXT', '', False, True, False, False, False, '');
  Check('liste seule *.TXT : 4 fichiers', NFil = 4, Stats);
  PNameRx := True;
  TSearch(Root, 'OS2', '', '', False, True, False, False, False, '');
  PNameRx := False;
  PRoots := Root; PSearch := 'OS2'; PNameRx := True; PRegex := False;
  Dummy := Ord(Prepare('\.PAS$', '') = '');
  RunSearch;
  PNameRx := False;
  Check('noms par expression \.PAS$ : B.PAS', (NFil = 1) And HasFile('B.PAS'), Stats);
  PRoots := Root; PSearch := 'OS2'; PSizeMode := 1; PSizeKB := 0;
  Dummy := Ord(Prepare('', '') = '');
  RunSearch;
  PSizeMode := 0;
  Check('taille de moins de 0 Ko : rien', NFil = 0, Stats);
  TSearch(Root, 'deux.*encore', '', '', True, True, False, True, False, '');
  Check('. inclut le saut de ligne : deux.*encore', (NFil = 1) And (StMatch = 1) And (HR(0)^.Line = 2), Stats);
  TSearch(Root, 'deux.*encore', '', '', True, True, False, False, False, '');
  Check('ligne par ligne : deux.*encore absent', NFil = 0, Stats);
  { lecture par morceaux : 300 lignes, morceaux de 1 Ko }
  H := 0; Act := 0;
  If DosOpen(Z(Root + '\GROS.LOG'), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) = 0 Then
  Begin
    For K := 1 To 300 Do
    Begin
      If K = 250 Then S := 'ligne ' + IStr(K) + ' MARQUEUR fin'#13#10 Else S := 'ligne ' + IStr(K) + ' texte'#13#10;
      W := 0;
      Dummy := DosWrite(H, LongInt(@S) + 1, Length(S), LongInt(@W));
    End;
    Dummy := DosClose(H);
  End;
  ChunkSz := 1024;
  TSearch(Root, 'MARQUEUR', '*.LOG', '', False, False, False, False, False, '');
  ChunkSz := BufMax;
  Check('morceaux de 1 Ko : MARQUEUR ligne 250 col. 11', (NFil = 1) And (NHitPub = 1) And (HR(0)^.Line = 250) And
        (HR(0)^.Col = 11), Stats);
  ChunkSz := 1024;
  TSearch(Root, 'ligne', '*.LOG', '', False, False, False, False, False, '');
  ChunkSz := BufMax;
  Check('morceaux de 1 Ko : 300 lignes', StMatch = 300, Stats);
  Dummy := DosDelete(Z(Root + '\GROS.LOG'));
  { remplacement }
  If Not AllocRepl Then Log('  (memoire du remplacement indisponible)');
  TSearch(Root, 'OS2-Zero', 'A.TXT|D.TXT|U16.TXT', '', False, True, False, False, True, 'OS2Z');
  Check('remplacement dans A.TXT, D.TXT et U16.TXT : 3 modifies', StRepl = 3, Stats);
  S := GetFile(Root + '\A.TXT');
  Check('A.TXT remplace', S = 'Bonjour OS2Z'#13#10'ligne deux'#13#10'OS2Z encore'#13#10, S);
  S := GetFile(Root + '\A.TXT.BAK');
  If S = '?' Then S := GetFile(Root + '\A.BAK');
  Check('copie de sauvegarde A.TXT.BAK', S = 'Bonjour OS2-Zero'#13#10'ligne deux'#13#10'OS2-Zero encore'#13#10, S);
  S := GetFile(Root + '\SUB\DEEP\D.TXT');
  Check('D.TXT recode en UTF-8 avec marque', S = #$EF#$BB#$BF'caf'#$C3#$A9' OS2Z'#13#10, S);
  S := GetFile(Root + '\U16.TXT');
  Check('U16.TXT recode en UTF-16LE', S = #$FF#$FE'O'#0'S'#0'2'#0'Z'#0#13#0#10#0, HexS(S));
  TSearch(Root, '(Bonjour) (OS2Z)', 'A.TXT', '', True, False, False, False, True, '$2 $1');
  S := GetFile(Root + '\A.TXT');
  Check('remplacement par groupes $2 $1', Copy(S, 1, 14) = 'OS2Z Bonjour'#13#10, S);
  TSearch(Root, 'OS2-Zero', 'E.BIN', '', False, False, True, False, True, 'X');
  S := GetFile(Root + '\E.BIN');
  Check('fichier binaire jamais modifie', (StRepl = 0) And (S = 'MZ'#0#1#2'OS2-Zero'#0), Stats + ' ' + HexS(S));
  Log('ZGREP /TEST : ' + IStr(TOk) + '/' + IStr(TNum) + ' essais reussis');
  Log('ZGREP /TEST : fin');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Function GetEnvS(Const N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Var
  Fl, K, Sw, Sh, Fw, Fh : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, U, Lang, CmdPath, CmdSrch, CmdRepl, CmdMask : String;
  TestMode, AutoRun, HasSrch, HasRepl, HasMask : Boolean;
  CmdRegex, CmdCase : LongInt;

BEGIN
  Lang := GetEnvS('LANGUAGE');
  If (Lang <> '') And (Lang[1] = '"') Then Delete(Lang, 1, 1);
  English := (Length(Lang) >= 2) And (UpCase(Lang[1]) = 'E') And (UpCase(Lang[2]) = 'N');
  InitTables;
  ReReset;
  ReYield := False;
  ChunkSz := BufMax;
  WState := 0; WStop := False; Running := False;
  Client := 0; Frame := 0; MenuH := 0; CtxMenu := 0; DlgFr := 0; DlgReg := False; DlgKind := 0;
  View := 0; Big := False; Sel := -1; Top := 0;
  FSortCol := -1; FSortDir := 0; HSortCol := -1; HSortDir := 0; FSorted := 0; HSorted := 0;
  NFil := 0; NHit := 0; NHitPub := 0; Dragging := False; Phase := 0;
  StFiles := 0; StSkip := 0; StMatch := 0; StFound := 0; StRepl := 0; StDirs := 0; StErr := 0;
  WasStopped := False; LastRepl := False; PSearch := '';
  LY1 := 236; LY2 := 398;
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  ExeDir := Copy(S, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  IniPath := ExeDir + 'ZGREP.INI';
  TestMode := False; AutoRun := False; HasSrch := False; HasRepl := False; HasMask := False;
  CmdPath := ''; CmdSrch := ''; CmdRepl := ''; CmdMask := ''; CmdRegex := -1; CmdCase := -1;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If U = '/TEST' Then TestMode := True
    Else If U = '/RUN' Then AutoRun := True
    Else If U = '/REGEX' Then CmdRegex := 1
    Else If U = '/TEXT' Then CmdRegex := 0
    Else If U = '/CASE' Then CmdCase := 1
    Else If U = '/CONTENT' Then View := 1
    Else If Copy(U, 1, 8) = '/SEARCH:' Then
    Begin
      CmdSrch := Copy(S, 9, 255); HasSrch := True;
    End
    Else If Copy(U, 1, 9) = '/REPLACE:' Then
    Begin
      CmdRepl := Copy(S, 10, 255); HasRepl := True;
    End
    Else If Copy(U, 1, 6) = '/MASK:' Then
    Begin
      CmdMask := Copy(S, 7, 255); HasMask := True;
    End
    Else If (S <> '') And (S[1] <> '/') Then
    Begin
      If CmdPath = '' Then CmdPath := S Else CmdPath := CmdPath + '|' + S;
    End;
  End;
  If Not AllocAll Then Halt(8);
  TmpOrdBase := 0;
  If DosAllocMem(LongInt(@TmpOrdBase), MaxHit * 4, $13) <> 0 Then Halt(8);
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('ZGrepMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ZGrepMain'), Z2(AppTitle), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := (Sw - Fw) Div 2; Rc[1] := (Sh - Fh) Div 2;
  If Rc[0] < 0 Then Rc[0] := 0;
  If Rc[1] < 0 Then Rc[1] := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  CreateControls;
  SetDefault(Cur);
  IniLoad;
  SetLoad('Dernier', Cur);
  If CmdPath <> '' Then Cur.Path := CmdPath;
  If HasSrch Then Cur.Srch := CmdSrch;
  If HasRepl Then Cur.Repl := CmdRepl;
  If HasMask Then
  Begin
    Cur.Names := CmdMask; Cur.NameRx := False;
  End;
  If CmdRegex >= 0 Then Cur.Regex := CmdRegex = 1;
  If CmdCase >= 0 Then Cur.CaseS := CmdCase = 1;
  WriteUI(Cur);
  SyncUI;
  Dummy := WinStartTimer(Hab, Client, 1, 150);
  Dummy := WinSetFocus(HWND_DESKTOP, HSrch);
  Dummy := WinSendMsg(HSrch, EM_SETSEL, 255 Shl 16, 0);
  If AutoRun Then Dummy := WinPostMsg(Client, WM_COMMAND, cmSearch, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.

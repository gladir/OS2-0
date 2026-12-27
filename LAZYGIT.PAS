{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LAZYGIT - Zero Lazygit, interface de git en mode texte, a
                panneaux (realisation propre dans l'esprit de lazygit de
                Jesse Duffield) : plein ecran, Fenetre OS/2 ou session SSH.
}

Program ZeroLazygit;

{$R-,S-,I-}

(* Compilation : OS2PC LAZYGIT.PAS LAZYGIT.EXE   (programme en mode texte)

  Zero Lazygit pilote la commande git d'OS2-Zero (Zero Git, GIT.EXE) a
  travers un ecran de panneaux, comme lazygit, l'interface texte de git
  ecrite en Go par Jesse Duffield. Ce programme en est une realisation
  propre, en Pascal, pour OS2-Zero : la disposition, les couleurs et les
  touches suivent lazygit, le code et les textes sont d'ici (libelles en
  francais). Le but premier est de travailler sur un depot depuis une
  session SSH (SSHSRV), mais le programme marche aussi dans une session
  OS/2 plein ecran et dans une Fenetre OS/2 (objet du dossier Developer
  Kit).

  Ecran (la taille de la session : 80 x 25 en plein ecran et en SSH, 70
  colonnes dans une Fenetre OS/2 par defaut) :
    - colonne de gauche, cinq panneaux empiles a cadre simple :
        1 Statut (depot -> branche, avance et retard sur l'amont) ;
        2 Fichiers - Arbres de travail - Sous-modules (git status) ;
        3 Branches locales - Distants - Etiquettes ;
        4 Commits - Reflog (git log, 300 commits) ;
        5 Remise (git stash list) ;
      le panneau actif a son cadre et son titre en vert et prend plus de
      lignes ; compteur "n de N" en bas a droite du cadre ; ascenseur sur
      le bord droit quand la liste depasse ;
    - a droite, le panneau principal : diff colore du fichier choisi
      (lignes + vertes, - rouges, @@ cyan, en-tetes en blanc), le
      panneau "Modifications non indexees" et, dessous, "Modifications
      indexees" quand le fichier a les deux ; commit choisi (git
      show), graphe de la branche choisie, contenu d'une remise ;
    - en bas a droite, le Journal des commandes : titre de chaque action
      en jaune, puis la commande git executee ;
    - derniere ligne : aide des touches du panneau, version a droite.

  Touches (celles de lazygit) :
    globales : 1 a 5 panneau, Tab / Maj+Tab / fleches gauche-droite (h,
      l) panneau suivant ou precedent, haut/bas (k, j) selection, [ et ]
      onglet du panneau, Debut/Fin (<, >), ',' et '.' page de la liste,
      Pg.Prec/Pg.Suiv (Ctrl+U/Ctrl+D) defilement du panneau principal,
      / filtre, ? raccourcis du panneau (Entree execute), x menu des
      commandes du panneau, @ options du journal des commandes, p tirer
      (pull), P pousser (push), f recuperer (fetch), z annuler (reflog),
      Ctrl+Z refaire, R rafraichir, : commande git libre, + agrandir le
      panneau principal, Echap annuler ou revenir, q quitter ;
    Fichiers : Espace indexer/desindexer, a tout indexer ou tout
      desindexer, c commit (boite : resume et description), A amender le
      dernier commit, d abandonner les modifications (menu, confirmation),
      D options de remise a zero (menu), s remiser tout (message), S
      options de remise (menu), i ignorer (.gitignore ou
      .git/info/exclude), Entree indexation par blocs et par lignes, e
      editer, Ctrl+O copier le nom ;
    vue d'indexation (Entree sur un fichier) : haut/bas ligne modifiee,
      gauche/droite bloc precedent ou suivant, a selection ligne ou bloc,
      Espace indexer (ou desindexer) la ligne ou le bloc, d abandonner la
      ligne ou le bloc, Tab passer a l'autre cote (indexe/non indexe),
      Echap retour ; le correctif d'une ligne est construit comme le fait
      git add -p puis applique par git apply --cached [-R] ;
    Branches : Espace extraire (checkout), n nouvelle branche, d supprimer
      (menu local/distant), M fusionner dans la branche courante, r
      rebaser la branche courante sur la branche choisie, R renommer, c
      extraire par nom, g remise a zero sur la branche (menu), u amont
      (menu), f avance rapide depuis l'amont, Entree commits de la branche,
      Ctrl+O copier le nom ; onglet Distants : Entree branches du distant,
      n nouveau distant, d supprimer, e modifier l'adresse, f recuperer ;
      branche distante : Espace extraire (branche locale qui la suit), d
      supprimer sur le distant, M fusionner, r rebaser ; onglet Etiquettes :
      Espace extraire, n nouvelle etiquette, d supprimer, P pousser ;
    Commits : Entree fichiers du commit (puis Entree : diff d'un fichier),
      Espace extraire (tete detachee), g remise a zero (soft, mixed,
      hard), C copier (pour cherry-pick), V coller (cherry-pick), Ctrl+R
      vider les copies, t annuler le commit (revert), T etiqueter, n
      nouvelle branche ici, r reformuler, A amender avec les modifications
      indexees, s ecraser dans le commit du dessous (squash), f fixup, d
      supprimer (drop), e modifier (rebase interactif arrete sur le
      commit), Ctrl+J / Ctrl+K deplacer vers le bas ou le haut, y copier
      (hash, message, auteur...) ; onglet Reflog : Espace extraire, g
      remise a zero ;
    Remise : Espace appliquer, g sortir (pop), d supprimer, n nouvelle
      branche depuis la remise, r renommer, Entree fichiers de la remise.

  Les commandes de rebase interactif (reformuler, squash, fixup, drop,
  edit, deplacer) se font comme dans lazygit : git rebase -i est lance
  avec "-c core.editor=" qui designe ce programme lui-meme en mode
  editeur (LAZYGIT --zl-edit=action:hash fichier) : il recrit la liste
  git-rebase-todo (verbe change, lignes echangees) ou le message du
  commit, puis rend la main a git.

  Execution de git : DosExecPgm synchrone de GIT.EXE (C:\, D:\ ou le
  PATH) dans le dossier du depot, sortie standard redirigee vers un
  fichier de travail (SetStdHandle, le noyau la fait heriter a l'enfant ;
  le fichier est ouvert par CreateFileA du noyau : un handle de DosOpen
  appartient a DOSCALLS.DLL et SetStdHandle ne le connait pas) avec l'option --stderr-to-stdout de Zero Git (la sortie d'erreur suit
  la sortie standard, les questions a la console sont refusees comme avec
  GIT_TERMINAL_PROMPT=0). Le texte relu passe d'UTF-8 a la page de code
  850, les sequences ANSI eventuelles sont retirees. Quand git a besoin
  d'identifiants (push, pull, fetch en HTTPS), la commande est relancee
  a l'ecran, sans redirection : git pose ses questions, puis une touche
  ramene les panneaux. Les messages de commit passent par un fichier (git
  commit -F) : pas de limite de 255 caracteres ni de guillemets.
  GIT.EXE est compresse sur le CD (OS2Z, MKZEXE) : le noyau le
  decompresse a chaque lancement. Zero Lazygit en garde une copie
  decompressee, ZLGIT.EXE dans le dossier de travail (TEMP, TMP, sinon
  C:\), lue par KrnTaskCtl 130 et refaite quand la taille d'origine
  change ; chaque commande git est ainsi deux fois plus rapide. Un
  GIT.EXE plus ancien, sans --stderr-to-stdout, marche aussi (ses
  erreurs vont alors a l'ecran). Fichiers de travail : LAZYGIT.OUT
  (sortie de git), LAZYGIT.MSG (message de commit), LAZYGIT.PAT
  (correctif d'indexation par lignes), LAZYGIT.INI (depots recents).
  Sans touche pendant 10 secondes, les fichiers sont relus (comme le
  rafraichissement automatique de lazygit).

  Ecran et clavier : un tableau de cellules (caractere + attribut) ; seules
  les cellules changees sont envoyees : VioWrtCellStr dans une session
  plein ecran ou une Fenetre OS/2 ; sequences ANSI (ESC[l;cH, ESC[0;3x;4xm)
  sur la sortie standard dans un terminal (pseudo-terminal de SSHSRV ou
  console serie COM1, KrnSesCtl 30) : le noyau les traduit en UTF-8 pour
  le client. Clavier par KbdCharIn sans attente : le noyau traduit les
  sequences d'echappement du terminal (fleches, Pg.Prec, Pg.Suiv, Debut,
  Fin, F1 a F12, Maj+Tab) en touches de la session. Comme dans un
  terminal Ctrl+J arrive comme Entree, le deplacement des commits est
  aussi dans le menu x.

  Ligne de commande :
    LAZYGIT [chemin]           ouvre le depot du dossier (ou du chemin) ;
    LAZYGIT -p chemin          (--path chemin) meme chose ;
    LAZYGIT -h, --help, /?     aide ;
    LAZYGIT -v, --version      version ;
    LAZYGIT /TEST [chemin]     essai automatise : ouvre le depot, ecrit
                               l'etat des panneaux et l'ecran 80 x 25 en
                               texte sur la sortie, puis quitte ;
    LAZYGIT /TEST /KEYS:touches  joue d'abord les touches (~E Entree, ~X
                               Echap, ~_ espace, ~T Tab, ~U ~D ~L ~R
                               fleches, ~P ~N pages, ~J ~K Ctrl+J et
                               Ctrl+K ; une boite qui attend une touche
                               de plus recoit Echap).
  Hors d'un depot, Zero Lazygit propose, comme lazygit, d'initialiser un
  depot (git init), d'ouvrir un depot recent (LAZYGIT.INI) ou un autre
  dossier.

  Defauts d'OS2PC contournes : pas de variable locale nommee Continue ;
  le resultat d'une fonction est toujours calcule dans une variable
  locale (le nom de la fonction lu dans son corps serait un appel) ;
  pas d'affectation A^[N].C := F(...) quand F peut reallouer A.

  Le source est en un seul fichier, sans fichier inclus ; les chaines en
  francais utilisent la page de code 850 (#130 e accent aigu, #138, #133...).
*)

Const
  ZlVersion = '1.0';
  ZlName = 'Zero Lazygit';
  MaxFiles = 600; MaxBr = 400; MaxCm = 300; MaxRl = 200; MaxSt = 100; MaxRm = 32; MaxTg = 400;
  MaxWt = 32; MaxSm = 64; MaxCf = 600; MaxLog = 300; MaxRec = 12;
  pnStatus = 0; pnFiles = 1; pnBranches = 2; pnCommits = 3; pnStash = 4;
  TxMaxW = 160; TxMaxH = 66; TxMaxC = 10560;
  { attributs du mode texte (couleur + fond Shl 4) }
  aNorm = $07; aDim = $08; aGreen = $0A; aDGreen = $02; aRed = $0C; aDRed = $04; aCyan = $0B; aYellow = $0E;
  aWhite = $0F; aBlue = $09; aDBlue = $01; aMag = $0D; aBrown = $06; aTeal = $03;
  aSelBg = $10;
  { touches : caractere, ou $100 + code de balayage }
  kUp = $148; kDown = $150; kLeft = $14B; kRight = $14D; kPgUp = $149; kPgDn = $151; kHome = $147;
  kEnd = $14F; kDel = $153; kIns = $152; kShTab = $10F; kF1 = $13B; kF5 = $13F; kF10 = $144;
  kEnter = 13; kEsc = 27; kTab = 9; kBack = 8; kSpace = 32;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PByte = ^Byte;

  { texte : octets + debut de chaque ligne }
  TText = Record
    P : PBytes;
    Len, Cap : LongInt;
    Off : PLongs;
    N, LCap : LongInt;
  End;

  TFileRec = Record
    XY : String[2];
    Path : String[160];
    Orig : String[100];
  End;
  TBrRec = Record
    Name : String[70];
    Up : String[70];
    Track : String[30];
    Rec : String[12];
  End;
  TCmRec = Record
    Hash : String[12];
    Author : String[30];
    Date : String[14];
    Refs : String[70];
    Subj : String[120];
  End;
  TRlRec = Record
    Hash : String[12];
    Sel : String[16];
    Subj : String[110];
  End;
  TStRec = Record
    Name : String[16];
    Msg : String[110];
  End;
  TRmRec = Record
    Name : String[40];
    Url : String[120];
  End;
  TTgRec = Record
    Name : String[70];
    Subj : String[90];
  End;
  TWtRec = Record
    Path : String[120];
    Br : String[60];
  End;
  TLogRec = Record
    S : String[150];
    A : Byte;
  End;
  TFileArr = Array[0..MaxFiles - 1] Of TFileRec;
  TBrArr = Array[0..MaxBr - 1] Of TBrRec;

{ ---- DOSCALLS ---- }
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
{ fichiers du noyau (les seuls que SetStdHandle sait donner en sortie
  standard a git : les handles de DosOpen sont ceux de DOSCALLS.DLL) }
Function KCreateFile(PName, Acc, Share, Sec, Disp, Fl, Tpl : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KReadFile(H, B, N, PR, Ov : LongInt) : LongInt; External 'DOSCALLS' Name 'ReadFile';
Function KWriteFile(H, B, N, PW, Ov : LongInt) : LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KGetFileSize(H, PHigh : LongInt) : LongInt; External 'DOSCALLS' Name 'GetFileSize';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KGetCommandLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
{ ---- VIOCALLS, KBDCALLS ---- }
Function VioWrtCellStr(PCells, Cb, Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioReadCellStr(PBuf, PCb, Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioReadCellStr';
Function VioSetCurPos(Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function VioGetCurPos(PRow, PCol, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetCurPos';
Function VioSetCurType(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function VioGetMode(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetMode';
Function VioSetState(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetState';
Function KbdCharIn(P, Wait, H : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';

Const
  { Latin-1 (A0h a FFh) -> page de code 850 }
  L1To850 : Array[0..95] Of Byte = (
    $FF, $AD, $BD, $9C, $CF, $BE, $DD, $F5, $F9, $B8, $A6, $AE, $AA, $F0, $A9, $EE,
    $F8, $F1, $FD, $FC, $EF, $E6, $F4, $FA, $F7, $FB, $A7, $AF, $AC, $AB, $F3, $A8,
    $B7, $B5, $B6, $C7, $8E, $8F, $92, $80, $D4, $90, $D2, $D3, $DE, $D6, $D7, $D8,
    $D1, $A5, $E3, $E0, $E2, $E5, $99, $9E, $9D, $EB, $E9, $EA, $9A, $ED, $E8, $E1,
    $85, $A0, $83, $C6, $84, $86, $91, $87, $8A, $82, $88, $89, $8D, $A1, $8C, $8B,
    $D0, $A4, $95, $A2, $93, $E4, $94, $F6, $9B, $97, $A3, $96, $81, $EC, $E7, $98);

Var
  Dummy : LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  ArgBuf : Array[0..599] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  P850ToL1 : Array[0..127] Of Byte;     { page 850 -> Latin-1 (inverse) }

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
  ZBuf[Length(S)] := 0;
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function RdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  SVal := V;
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

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9) Or (S[Length(S)] = #13)) Do
    Delete(S, Length(S), 1);
  TrimS := S;
End;

Function StartsWith(S, P : String) : Boolean;
Begin
  StartsWith := Copy(S, 1, Length(P)) = P;
End;

Function PadR(S : String; W : LongInt) : String;
Begin
  If Length(S) > W Then S := Copy(S, 1, W);
  While Length(S) < W Do S := S + ' ';
  PadR := S;
End;

{ texte coupe a W colonnes avec ... }
Function Ellip(S : String; W : LongInt) : String;
Begin
  If W <= 0 Then S := ''
  Else If Length(S) > W Then
  Begin
    If W > 3 Then S := Copy(S, 1, W - 3) + '...' Else S := Copy(S, 1, W);
  End;
  Ellip := S;
End;

{ champ sep. par Sep (n a partir de 0) }
Function Field(S : String; Sep : Char; N : LongInt) : String;
Var K, I : LongInt; R : String;
Begin
  R := ''; I := 0;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = Sep Then
    Begin
      If I = N Then
      Begin
        Field := R; Exit;
      End;
      Inc(I); R := '';
    End
    Else R := R + S[K];
  End;
  If I = N Then Field := R Else Field := '';
End;

{ argument entre guillemets pour git (\" pour un guillemet) }
Function QArg(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '"';
  For K := 1 To Length(S) Do
    If S[K] = '"' Then R := R + '\"' Else R := R + S[K];
  QArg := R + '"';
End;

Function EnvStr(Name : String) : String;
Var P, K : LongInt; S : String;
Begin
  P := 0; S := '';
  If DosScanEnv(Z(Name), LongInt(@P)) = 0 Then
  Begin
    K := 0;
    While (RdB(P + K) <> 0) And (K < 250) Do
    Begin
      S := S + Chr(RdB(P + K));
      Inc(K);
    End;
  End;
  EnvStr := S;
End;

Function FExists(Name : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FExists := DosQueryPathInfo(Z(Name), 1, LongInt(@Info), 64) = 0;
End;

Function DirExists(P : String) : Boolean;
Var Info : Array[0..63] Of Byte; R : Boolean;
Begin
  R := False;
  If (Length(P) = 2) And (P[2] = ':') Then P := P + '\';
  If (Length(P) = 3) And (P[2] = ':') Then R := DosQueryPathInfo(Z(P), 1, LongInt(@Info), 64) = 0
  Else If DosQueryPathInfo(Z(P), 1, LongInt(@Info), 64) = 0 Then R := (Info[20] And $10) <> 0;
  DirExists := R;
End;

Function CurDirStr : String;
Var D, M, L, K : LongInt; B : Array[0..259] Of Byte; R : String;
Begin
  D := 0; M := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@M));
  R := '';
  If (D >= 1) And (D <= 26) Then
  Begin
    L := 256;
    R := Chr(64 + D) + ':\';
    If DosQueryCurrentDir(0, LongInt(@B), LongInt(@L)) = 0 Then
    Begin
      K := 0;
      While (K < 250) And (B[K] <> 0) Do
      Begin
        R := R + Chr(B[K]); Inc(K);
      End;
    End;
  End;
  CurDirStr := R;
End;

Function GoDir(P : String) : Boolean;
Var R : Boolean;
Begin
  R := False;
  If (Length(P) >= 2) And (P[2] = ':') Then
    Dummy := DosSetDefaultDisk(Ord(UpCase(P[1])) - 64);
  If (Length(P) > 3) And (P[Length(P)] = '\') Then P := Copy(P, 1, Length(P) - 1);
  If (Length(P) = 2) And (P[2] = ':') Then P := P + '\';
  If DosSetCurrentDir(Z(P)) = 0 Then R := True;
  GoDir := R;
End;

Function BaseName(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') And (P[K] <> ':') Do Dec(K);
  BaseName := Copy(P, K + 1, 255);
End;

{ chemin absolu (relatif au dossier courant) }
Function FullPath(P : String) : String;
Var C : String;
Begin
  If P = '' Then P := '.';
  If (Length(P) >= 2) And (P[2] = ':') Then
  Begin
    If (Length(P) = 2) Then P := P + '\';
  End
  Else
  Begin
    C := CurDirStr;
    If (P[1] = '\') Or (P[1] = '/') Then P := Copy(C, 1, 2) + P
    Else
    Begin
      If C[Length(C)] <> '\' Then C := C + '\';
      If P = '.' Then P := C Else P := C + P;
    End;
  End;
  { "\." et "\.." }
  While Pos('\.\', P) > 0 Do Delete(P, Pos('\.\', P), 2);
  If (Length(P) > 3) And (Copy(P, Length(P) - 1, 2) = '\.') Then P := Copy(P, 1, Length(P) - 2);
  If (Length(P) > 3) And (P[Length(P)] = '\') Then P := Copy(P, 1, Length(P) - 1);
  FullPath := P;
End;

{ ---- fichiers (fichiers du noyau : CreateFileA) ---- }

Function FCreate(Name : String; Var H : LongInt) : Boolean;
Begin
  { GENERIC_WRITE, CREATE_ALWAYS }
  H := KCreateFile(Z(Name), $40000000, 0, 0, 2, $80, 0);
  FCreate := H <> -1;
End;

Function FOpenRead(Name : String; Var H : LongInt) : Boolean;
Begin
  { GENERIC_READ, partage en lecture, OPEN_EXISTING }
  H := KCreateFile(Z(Name), LongInt($80000000), 1, 0, 3, $80, 0);
  FOpenRead := H <> -1;
End;

Function FRead(H, B, N : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If KReadFile(H, B, N, LongInt(@R), 0) = 0 Then R := 0;
  FRead := R;
End;

Procedure FClose(H : LongInt);
Begin
  Dummy := KCloseHandle(H);
End;

Procedure FPut(H : LongInt; S : String);
Var A : LongInt;
Begin
  A := 0;
  If Length(S) > 0 Then Dummy := KWriteFile(H, LongInt(@S[1]), Length(S), LongInt(@A), 0);
End;

{ page 850 -> UTF-8 (fichiers lus par git : messages de commit) }
Function ToUtf8(S : String) : String;
Var K, C : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C >= 128 Then
    Begin
      C := P850ToL1[C - 128];
      If C < 128 Then R := R + '?'
      Else R := R + Chr($C0 Or (C Shr 6)) + Chr($80 Or (C And 63));
    End
    Else R := R + S[K];
  End;
  ToUtf8 := R;
End;

Procedure InitCp;
Var K : LongInt;
Begin
  For K := 0 To 127 Do P850ToL1[K] := Ord('?');
  For K := 0 To 95 Do P850ToL1[L1To850[K] - 128] := $A0 + K;
End;

{ presse-papiers du systeme (KrnTaskCtl 140) }
Procedure ClipPut(S : String);
Begin
  If Length(S) > 0 Then Dummy := KTaskCtl(140, LongInt(@S[1]), Length(S), 0);
End;

{ ==================================================================== }
{ Texte : sortie de git, diff                                           }
{ ==================================================================== }

Procedure TxtInit(Var T : TText);
Begin
  T.P := Nil; T.Len := 0; T.Cap := 0; T.Off := Nil; T.N := 0; T.LCap := 0;
End;

Procedure TxtClear(Var T : TText);
Begin
  T.Len := 0; T.N := 0;
End;

Procedure TxtNeed(Var T : TText; N : LongInt);
Var Q : PBytes; C : LongInt;
Begin
  If N <= T.Cap Then Exit;
  C := T.Cap * 2;
  If C < 4096 Then C := 4096;
  While C < N Do C := C * 2;
  GetMem(Q, C);
  If T.Len > 0 Then Move(T.P^[0], Q^[0], T.Len);
  If T.P <> Nil Then FreeMem(T.P, T.Cap);
  T.P := Q; T.Cap := C;
End;

Procedure TxtNewLine(Var T : TText);
Var Q : PLongs; C : LongInt;
Begin
  If T.N >= T.LCap Then
  Begin
    C := T.LCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * 4);
    If T.N > 0 Then Move(T.Off^[0], Q^[0], T.N * 4);
    If T.Off <> Nil Then FreeMem(T.Off, T.LCap * 4);
    T.Off := Q; T.LCap := C;
  End;
  T.Off^[T.N] := T.Len;
  Inc(T.N);
End;

Procedure TxtByte(Var T : TText; B : LongInt);
Begin
  If T.Len >= T.Cap Then TxtNeed(T, T.Len + 1);
  T.P^[T.Len] := B;
  Inc(T.Len);
End;

{ ajoute une ligne (deja en page 850) }
Procedure TxtAdd(Var T : TText; S : String);
Var K : LongInt;
Begin
  TxtNewLine(T);
  TxtNeed(T, T.Len + Length(S) + 1);
  For K := 1 To Length(S) Do TxtByte(T, Ord(S[K]));
  TxtByte(T, 10);
End;

{ ligne I (sans le saut de ligne), 255 caracteres au plus }
Function TxtLine(Var T : TText; I : LongInt) : String;
Var A, E, K : LongInt; R : String;
Begin
  R := '';
  If (I >= 0) And (I < T.N) Then
  Begin
    A := T.Off^[I];
    If I + 1 < T.N Then E := T.Off^[I + 1] Else E := T.Len;
    K := A;
    While (K < E) And (T.P^[K] <> 10) And (Length(R) < 255) Do
    Begin
      R := R + Chr(T.P^[K]);
      Inc(K);
    End;
  End;
  TxtLine := R;
End;

{ octets lus (UTF-8, ANSI, CR, tabulations) -> lignes en page 850 }
Var
  TlEsc, TlUtfN, TlUtfC, TlCol : LongInt;
  TlOpen : Boolean;

Procedure TxtFeedStart;
Begin
  TlEsc := 0; TlUtfN := 0; TlUtfC := 0; TlCol := 0; TlOpen := False;
End;

Procedure TxtPutC(Var T : TText; C : LongInt);
Begin
  If Not TlOpen Then
  Begin
    TxtNewLine(T); TlOpen := True; TlCol := 0;
  End;
  TxtByte(T, C);
  Inc(TlCol);
End;

Procedure TxtFeed(Var T : TText; B : LongInt);
Begin
  { sequence ANSI : ESC [ ... lettre }
  If TlEsc = 1 Then
  Begin
    If B = Ord('[') Then TlEsc := 2 Else TlEsc := 0;
    Exit;
  End;
  If TlEsc = 2 Then
  Begin
    If ((B >= Ord('A')) And (B <= Ord('Z'))) Or ((B >= Ord('a')) And (B <= Ord('z'))) Then TlEsc := 0;
    Exit;
  End;
  If TlUtfN > 0 Then
  Begin
    If (B And $C0) = $80 Then
    Begin
      TlUtfC := (TlUtfC Shl 6) Or (B And 63);
      Dec(TlUtfN);
      If TlUtfN = 0 Then
      Begin
        If (TlUtfC >= $A0) And (TlUtfC <= $FF) Then TxtPutC(T, L1To850[TlUtfC - $A0])
        Else If (TlUtfC = $2192) Then
        Begin
          TxtPutC(T, Ord('-')); TxtPutC(T, Ord('>'));
        End
        Else TxtPutC(T, Ord('?'));
      End;
      Exit;
    End;
    TlUtfN := 0;
    TxtPutC(T, Ord('?'));
  End;
  Case B Of
    27 : TlEsc := 1;
    13 : ;
    10 :
      Begin
        If Not TlOpen Then TxtNewLine(T);
        TxtByte(T, 10);
        TlOpen := False;
      End;
    9 : TxtPutC(T, 9);
    $C0..$DF :
      Begin
        TlUtfN := 1; TlUtfC := B And $1F;
      End;
    $E0..$EF :
      Begin
        TlUtfN := 2; TlUtfC := B And $0F;
      End;
    $F0..$F7 :
      Begin
        TlUtfN := 3; TlUtfC := B And $07;
      End;
    0..8, 11, 12, 14..26, 28..30 : TxtPutC(T, Ord('.'));
  Else
    TxtPutC(T, B);
  End;
End;

Procedure TxtFeedEnd(Var T : TText);
Begin
  If TlOpen Then
  Begin
    TxtByte(T, 10);
    TlOpen := False;
  End;
End;

{ lit un fichier dans T (Max : octets au plus, 0 : tout) ; faux s'il manque }
Function TxtLoad(Var T : TText; Name : String; Max : LongInt) : Boolean;
Var H, R, K, Tot : LongInt; Bf : Array[0..8191] Of Byte; Ok : Boolean;
Begin
  TxtClear(T);
  Ok := FOpenRead(Name, H);
  If Ok Then
  Begin
    TxtFeedStart;
    Tot := 0;
    Repeat
      R := 0;
      R := FRead(H, LongInt(@Bf), SizeOf(Bf));
      For K := 0 To R - 1 Do TxtFeed(T, Bf[K]);
      Tot := Tot + R;
      If (Max > 0) And (Tot >= Max) Then R := 0;
    Until R <= 0;
    TxtFeedEnd(T);
    FClose(H);
  End;
  TxtLoad := Ok;
End;

{ ==================================================================== }
{ Ecran de cellules (VIO ou ANSI) et clavier                            }
{ ==================================================================== }

Var
  TxAnsi : Boolean;          { terminal : rendu par sequences ANSI }
  TxW, TxH : LongInt;
  TxScr, TxShown, UsrScr : Array[0..TxMaxC - 1] Of Word;
  TxCurOn : Boolean;
  TxCurX, TxCurY, TxShCurT, TxShCx, TxShCy : LongInt;
  UsrCx, UsrCy : LongInt;
  TxOut : Array[0..8191] Of Byte;
  TxOutN, TxAx, TxAy, TxAAttr : LongInt;
  KeyPend : LongInt;         { touche lue d'avance (-1 : aucune) }
  TestQ : String;            { /TEST /KEYS: touches simulees }
  TestKeysOn, TestEnd : Boolean;

Procedure TxPut(X, Y : LongInt; C : Char; A : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= TxW) Or (Y >= TxH) Then Exit;
  TxScr[Y * TxW + X] := Ord(C) Or ((A And 255) Shl 8);
End;

Procedure TxStr(X, Y : LongInt; S : String; A : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TxPut(X + K - 1, Y, S[K], A);
End;

{ texte sur W colonnes (complete ou coupe) }
Procedure TxStrW(X, Y, W : LongInt; S : String; A : LongInt);
Begin
  If W <= 0 Then Exit;
  TxStr(X, Y, PadR(S, W), A);
End;

{ texte coupe a la colonne Lim (exclue) ; rend la colonne suivante }
Function TxSeg(X, Y, Lim : LongInt; S : String; A : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 1;
  While (K <= Length(S)) And (X < Lim) Do
  Begin
    TxPut(X, Y, S[K], A);
    Inc(X); Inc(K);
  End;
  TxSeg := X;
End;

Procedure TxFill(X1, Y1_, X2, Yb : LongInt; C : Char; A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1_ To Yb Do
    For X := X1 To X2 Do TxPut(X, Y, C, A);
End;

{ attribut seul (ligne choisie : fond bleu) }
Procedure TxAttrRow(X1, X2, Y, Bg : LongInt);
Var X, I, A : LongInt;
Begin
  If (Y < 0) Or (Y >= TxH) Then Exit;
  For X := X1 To X2 Do
    If (X >= 0) And (X < TxW) Then
    Begin
      I := Y * TxW + X;
      A := (TxScr[I] Shr 8) And $0F;
      If A = (Bg Shr 4) Then A := aWhite;
      TxScr[I] := (TxScr[I] And 255) Or ((A Or Bg) Shl 8);
    End;
End;

{ cadre simple, titre en haut a gauche, texte en bas a droite }
Procedure TxFrame(X1, Y1_, X2, Yb, A : LongInt);
Var K : LongInt;
Begin
  If (X2 <= X1) Or (Yb <= Y1_) Then Exit;
  For K := X1 + 1 To X2 - 1 Do
  Begin
    TxPut(K, Y1_, #196, A); TxPut(K, Yb, #196, A);
  End;
  For K := Y1_ + 1 To Yb - 1 Do
  Begin
    TxPut(X1, K, #179, A); TxPut(X2, K, #179, A);
  End;
  TxPut(X1, Y1_, #218, A); TxPut(X2, Y1_, #191, A); TxPut(X1, Yb, #192, A); TxPut(X2, Yb, #217, A);
End;

{ ascenseur sur le bord droit : Total lignes, Top premiere, Vis visibles }
Procedure TxScroll(X, Y1_, Yb, Total, Top, Vis, A : LongInt);
Var H, P, S, K : LongInt;
Begin
  H := Yb - Y1_ - 1;
  If (H < 1) Or (Total <= Vis) Or (Total <= 0) Then Exit;
  S := (H * Vis) Div Total;
  If S < 1 Then S := 1;
  If Total - Vis > 0 Then P := ((H - S) * Top) Div (Total - Vis) Else P := 0;
  If P > H - S Then P := H - S;
  If P < 0 Then P := 0;
  For K := 0 To S - 1 Do TxPut(X, Y1_ + 1 + P + K, #219, A);
End;

{ --- envoi a l'ecran --- }

Procedure TxCurShape(T : LongInt);
Var C : Array[0..3] Of Word;
Begin
  C[2] := 1; C[3] := 0;
  If T = 0 Then
  Begin
    C[0] := 14; C[1] := 15; C[3] := $FFFF;
  End
  Else
  Begin
    C[0] := 14; C[1] := 15;
  End;
  Dummy := VioSetCurType(LongInt(@C), 0);
End;

Procedure TxOutFlush;
Var A : LongInt;
Begin
  A := 0;
  If TxOutN > 0 Then Dummy := DosWrite(1, LongInt(@TxOut), TxOutN, LongInt(@A));
  TxOutN := 0;
End;

Procedure TxOutC(C : LongInt);
Begin
  If TxOutN >= SizeOf(TxOut) Then TxOutFlush;
  TxOut[TxOutN] := C And 255;
  Inc(TxOutN);
End;

Procedure TxOutS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TxOutC(Ord(S[K]));
End;

{ attribut -> SGR (ordre des couleurs ANSI : l'inverse du VGA) }
Function TxSgr(A : LongInt) : String;
Const Ansi : Array[0..7] Of Byte = (0, 4, 2, 6, 1, 5, 3, 7);
Var F, B : LongInt;
Begin
  F := Ansi[A And 7]; B := Ansi[(A Shr 4) And 7];
  If (A And 8) <> 0 Then F := F + 90 Else F := F + 30;
  If (A And $80) <> 0 Then B := B + 100 Else B := B + 40;
  TxSgr := #27'[0;' + IStr(F) + ';' + IStr(B) + 'm';
End;

Procedure TxFlushAnsi;
Var Y, X, I, C, A, Last : LongInt;
Begin
  Last := TxW * TxH - 1;
  For Y := 0 To TxH - 1 Do
    For X := 0 To TxW - 1 Do
    Begin
      I := Y * TxW + X;
      If (TxScr[I] <> TxShown[I]) And (I <> Last) Then
      Begin
        If (TxAx <> X) Or (TxAy <> Y) Then TxOutS(#27'[' + IStr(Y + 1) + ';' + IStr(X + 1) + 'H');
        A := (TxScr[I] Shr 8) And 255;
        If A <> TxAAttr Then
        Begin
          TxOutS(TxSgr(A));
          TxAAttr := A;
        End;
        C := TxScr[I] And 255;
        { caracteres de controle : fleches de l'avance et du retard }
        If C = 24 Then C := Ord('^')
        Else If C = 25 Then C := Ord('v')
        Else If (C < 32) Or (C = 127) Then C := Ord(' ');
        TxOutC(C);
        TxShown[I] := TxScr[I];
        If X = TxW - 1 Then
        Begin
          TxAx := -1; TxAy := -1;
        End
        Else
        Begin
          TxAx := X + 1; TxAy := Y;
        End;
      End;
    End;
  If TxCurOn Then
  Begin
    If TxShCurT <> 1 Then
    Begin
      TxOutS(#27'[?25h');
      TxShCurT := 1;
    End;
    If (TxAx <> TxCurX) Or (TxAy <> TxCurY) Then
    Begin
      TxOutS(#27'[' + IStr(TxCurY + 1) + ';' + IStr(TxCurX + 1) + 'H');
      TxAx := TxCurX; TxAy := TxCurY;
    End;
  End
  Else If TxShCurT <> 0 Then
  Begin
    TxOutS(#27'[?25l');
    TxShCurT := 0;
  End;
  TxOutFlush;
End;

Procedure TxFlushVio;
Var Y, X, B, T : LongInt; Same : Boolean;
Begin
  For Y := 0 To TxH - 1 Do
  Begin
    B := Y * TxW;
    Same := True;
    For X := 0 To TxW - 1 Do
      If TxScr[B + X] <> TxShown[B + X] Then Same := False;
    If Not Same Then
    Begin
      Dummy := VioWrtCellStr(LongInt(@TxScr[B]), TxW * 2, Y, 0, 0);
      Move(TxScr[B], TxShown[B], TxW * 2);
    End;
  End;
  If TxCurOn Then T := 1 Else T := 0;
  If T <> TxShCurT Then
  Begin
    TxCurShape(T);
    TxShCurT := T;
    TxShCx := -1;
    { la fenetre OS/2 dessine le curseur meme cache : il va dans la
      derniere case de l'ecran, toujours vide }
    If T = 0 Then Dummy := VioSetCurPos(TxH - 1, TxW - 1, 0);
  End;
  If (T <> 0) And ((TxCurX <> TxShCx) Or (TxCurY <> TxShCy)) Then
  Begin
    Dummy := VioSetCurPos(TxCurY, TxCurX, 0);
    TxShCx := TxCurX; TxShCy := TxCurY;
  End;
End;

Procedure TxFlush;
Begin
  If TestKeysOn Or (TxW = 0) Then Exit;
  If TxAnsi Then TxFlushAnsi Else TxFlushVio;
End;

Procedure TxInvalidate;
Var K : LongInt;
Begin
  For K := 0 To TxMaxC - 1 Do TxShown[K] := $FFFF;
  TxShCurT := -1; TxShCx := -1; TxShCy := -1;
  TxAx := -1; TxAy := -1; TxAAttr := -1;
End;

Procedure TxClear;
Var K : LongInt;
Begin
  For K := 0 To TxW * TxH - 1 Do TxScr[K] := $0720;
End;

{ ecran de l'utilisateur (sortie des commandes) et son curseur }
Procedure TxUserGrab;
Var R, K, Cb, Row, Col : LongInt;
Begin
  For R := 0 To TxH - 1 Do
  Begin
    Cb := TxW * 2;
    If VioReadCellStr(LongInt(@UsrScr[R * TxW]), LongInt(@Cb), R, 0, 0) <> 0 Then
      For K := 0 To TxW - 1 Do UsrScr[R * TxW + K] := $0720;
  End;
  Row := 0; Col := 0;
  Dummy := VioGetCurPos(LongInt(@Row), LongInt(@Col), 0);
  If (Row < 0) Or (Row >= TxH) Then Row := TxH - 1;
  If (Col < 0) Or (Col >= TxW) Then Col := 0;
  UsrCy := Row; UsrCx := Col;
End;

{ fond intense au lieu du clignotement }
Procedure TxIntensity(On_ : Boolean);
Var St : Array[0..2] Of Word;
Begin
  If TxAnsi Then Exit;
  St[0] := 6; St[1] := 2; St[2] := Ord(On_);
  Dummy := VioSetState(LongInt(@St), 0);
End;

{ la session est-elle un terminal (SSH, console serie) ? KrnSesCtl 30 ;
  noyau plus ancien : titre de la session donne par SSHSRV }
Function TxIsTerm : Boolean;
Var B : Array[0..79] Of Byte; T : String; K, S : LongInt; R : Boolean;
Begin
  R := True;
  If KSes(30, 0, 0) <> 1 Then
  Begin
    R := False;
    FillChar(B, SizeOf(B), 0);
    S := KSes(1, 0, 0);
    If (S >= 0) And (KSes(7, S, LongInt(@B)) <> 0) Then
    Begin
      T := '';
      K := 16;
      While (K < 64) And (B[K] <> 0) Do
      Begin
        T := T + Chr(B[K]);
        Inc(K);
      End;
      If (Copy(T, 1, 4) = 'SSH ') Or (Copy(T, 1, 16) = 'Terminal distant') Then R := True;
    End;
  End;
  TxIsTerm := R;
End;

Procedure TxInit;
Var Md : Array[0..17] Of Word;
Begin
  TxW := 80; TxH := 25;
  FillChar(Md, SizeOf(Md), 0);
  Md[0] := 12;
  If VioGetMode(LongInt(@Md), 0) = 0 Then
  Begin
    If (Md[2] >= 80) And (Md[2] <= TxMaxW) Then TxW := Md[2];
    If (Md[3] >= 25) And (Md[3] <= TxMaxH) Then TxH := Md[3];
  End;
  If TxW * TxH > TxMaxC Then
  Begin
    TxW := 80; TxH := 25;
  End;
  TxUserGrab;
  TxIntensity(True);
  TxOutN := 0; KeyPend := -1;
  TxCurOn := False;
  TxInvalidate;
  TxClear;
End;

Procedure TxDone;
Begin
  Move(UsrScr[0], TxScr[0], TxW * TxH * 2);
  TxCurOn := True; TxCurX := UsrCx; TxCurY := UsrCy;
  TxFlush;
  If TxAnsi Then
  Begin
    TxOutS(#27'[0m');
    TxOutFlush;
  End;
  TxIntensity(False);
End;

{ --- clavier --- }

{ touche de la session sans attente ; -1 : aucune }
Function KeyRead : LongInt;
Var Ki : Array[0..15] Of Byte; Ch, Sc, St, R : LongInt; C : Char;
Begin
  R := -1;
  If TestKeysOn Then
  Begin
    { ~E Entree, ~X Echap, ~T Tab, ~_ espace, ~U ~D ~L ~R fleches, ~P ~N pages }
    If TestQ = '' Then
    Begin
      TestEnd := True;
      KeyRead := kEsc;
      Exit;
    End;
    C := TestQ[1];
    Delete(TestQ, 1, 1);
    R := Ord(C);
    If (C = '~') And (TestQ <> '') Then
    Begin
      C := TestQ[1];
      Delete(TestQ, 1, 1);
      Case C Of
        'E' : R := kEnter;
        'X' : R := kEsc;
        'T' : R := kTab;
        '_' : R := kSpace;
        'U' : R := kUp;
        'D' : R := kDown;
        'L' : R := kLeft;
        'R' : R := kRight;
        'P' : R := kPgUp;
        'N' : R := kPgDn;
        'J' : R := 10;
        'K' : R := 11;
      Else
        R := Ord(C);
      End;
    End;
    KeyRead := R;
    Exit;
  End;
  FillChar(Ki, SizeOf(Ki), 0);
  Dummy := KbdCharIn(LongInt(@Ki), 1, 0);
  If (Ki[2] And $40) <> 0 Then
  Begin
    Ch := Ki[0]; Sc := Ki[1]; St := Ki[4] Or (Ki[5] Shl 8);
    If (Ch = $E0) And (((Ki[2] And 2) <> 0) Or ((Sc >= $47) And (Sc <= $53)) Or ((Sc >= $73) And (Sc <= $77)) Or
       ((Sc >= $84) And (Sc <= $93))) Then Ch := 0;
    If Ch = 0 Then
    Begin
      R := $100 + Sc;
      { Ctrl+fleches : comme les fleches }
      Case Sc Of
        $8D : R := kUp;
        $91 : R := kDown;
        $73 : R := kLeft;
        $74 : R := kRight;
        $84 : R := kPgUp;
        $76 : R := kPgDn;
        $77 : R := kHome;
        $75 : R := kEnd;
      End;
    End
    Else If (Ch = 9) And ((St And 3) <> 0) Then R := kShTab
    Else If (Ch = 127) Then R := kBack
    Else R := Ch;
  End;
  KeyRead := R;
End;

Function KeyAvail : Boolean;
Begin
  If KeyPend < 0 Then KeyPend := KeyRead;
  KeyAvail := KeyPend >= 0;
End;

Function KeyGet : LongInt;
Var R : LongInt;
Begin
  If KeyPend < 0 Then KeyPend := KeyRead;
  R := KeyPend;
  KeyPend := -1;
  KeyGet := R;
End;

{ attendre une touche (Ms : delai, -1 : sans fin) ; -1 : aucune }
Function KeyWait(Ms : LongInt) : LongInt;
Var T0, R : LongInt;
Begin
  T0 := KTicks;
  R := -1;
  Repeat
    If KeyAvail Then R := KeyGet
    Else
    Begin
      If (Ms >= 0) And (KTicks - T0 >= Ms) Then Break;
      Dummy := DosSleep(10);
    End;
  Until R >= 0;
  KeyWait := R;
End;

{ ==================================================================== }
{ Execution de git, journal des commandes                               }
{ ==================================================================== }

Var
  GitExe, SelfExe : String;
  RepoDir, RepoName, StartDir : String;
  TmpDir, OutName, MsgName, PatchName : String;
  GOut : TText;              { sortie de la derniere commande git }
  GRc : LongInt;
  LogL : Array[0..MaxLog - 1] Of TLogRec;
  LogN, LogScroll : LongInt;
  ShowLog : Boolean;
  TestMode, InRepo : Boolean;
  NeedCreds : Boolean;       { git a refuse de demander des identifiants }

Procedure LogAdd(S : String; A : LongInt);
Var K : LongInt;
Begin
  If LogN >= MaxLog Then
  Begin
    For K := 0 To MaxLog - 2 Do LogL[K] := LogL[K + 1];
    LogN := MaxLog - 1;
  End;
  LogL[LogN].S := Copy(S, 1, 150);
  LogL[LogN].A := A;
  Inc(LogN);
  LogScroll := 0;
End;

{ GIT.EXE : C:\, D:\, puis le PATH }
Function FindGit : String;
Var P, D, R : String; K : LongInt;
Begin
  R := '';
  If FExists('C:\GIT.EXE') Then R := 'C:\GIT.EXE'
  Else If FExists('D:\GIT.EXE') Then R := 'D:\GIT.EXE'
  Else
  Begin
    P := EnvStr('PATH') + ';';
    D := '';
    For K := 1 To Length(P) Do
      If P[K] = ';' Then
      Begin
        If (D <> '') And (R = '') Then
        Begin
          If D[Length(D)] <> '\' Then D := D + '\';
          If FExists(D + 'GIT.EXE') Then R := D + 'GIT.EXE';
        End;
        D := '';
      End
      Else D := D + P[K];
  End;
  FindGit := R;
End;

{ taille d'un fichier (-1 : absent) }
Function FSize(Name : String) : LongInt;
Var H, R : LongInt;
Begin
  R := -1;
  If FOpenRead(Name, H) Then
  Begin
    R := KGetFileSize(H, 0);
    FClose(H);
  End;
  FSize := R;
End;

Var
  GitOrig : String;   { GIT.EXE trouve (GitExe peut etre sa copie) }
  GitOpt : String;    { '--stderr-to-stdout ' (vide : GIT.EXE plus ancien) }

{ GIT.EXE compresse (format OS2Z, MKZEXE de la construction) : le noyau
  le decompresse a chaque lancement (environ une seconde de plus par
  commande git). Zero Lazygit en garde une copie decompressee, ZLGIT.EXE
  dans le dossier de travail, lue par KrnTaskCtl 130 (le programme
  d'origine, octet par octet) ; refaite si la taille ne correspond plus. }
Procedure PrepGit(Tmp : String);
Var Inf : Array[0..3] Of LongInt; Blk : Array[0..2] Of LongInt; Buf : Array[0..32767] Of Byte;
    H, P, R, W : LongInt; Cp : String; Ok : Boolean; Nm : Array[0..259] Of Byte; K : LongInt;
Begin
  GitOrig := GitExe;
  For K := 0 To 3 Do Inf[K] := 0;
  For K := 1 To Length(GitExe) Do Nm[K - 1] := Ord(GitExe[K]);
  Nm[Length(GitExe)] := 0;
  If KTaskCtl(131, LongInt(@Nm), LongInt(@Inf), 0) <> 1 Then Exit;
  If Inf[1] <= 0 Then Exit;
  Cp := Tmp + 'ZLGIT.EXE';
  If FSize(Cp) = Inf[1] Then
  Begin
    GitExe := Cp;
    Exit;
  End;
  If Not FCreate(Cp, H) Then Exit;
  P := 0; Ok := True;
  While Ok And (P < Inf[1]) Do
  Begin
    Blk[0] := P; Blk[1] := LongInt(@Buf); Blk[2] := MinI(SizeOf(Buf), Inf[1] - P);
    R := KTaskCtl(130, LongInt(@Nm), LongInt(@Blk), 0);
    If R <= 0 Then Ok := False
    Else
    Begin
      W := 0;
      If (KWriteFile(H, LongInt(@Buf), R, LongInt(@W), 0) = 0) Or (W <> R) Then Ok := False;
      P := P + R;
    End;
  End;
  FClose(H);
  Dummy := KTaskCtl(132, 0, 0, 0);
  If Ok Then GitExe := Cp Else Dummy := DosDelete(Z(Cp));
End;

{ dossier de travail : TEMP, TMP, C:\, D:\ (fichier de sortie de git) }
Function CanWrite(D : String) : Boolean;
Var H : LongInt; N : String; R : Boolean;
Begin
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  N := D + 'LAZYGIT.$$$';
  R := FCreate(N, H);
  If R Then
  Begin
    FClose(H);
    Dummy := DosDelete(Z(N));
  End;
  CanWrite := R;
End;

Procedure PickTmp;
Var D : String;
Begin
  D := EnvStr('TEMP');
  If (D = '') Or Not CanWrite(D) Then D := EnvStr('TMP');
  If (D = '') Or Not CanWrite(D) Then D := 'C:\';
  If Not CanWrite(D) Then D := 'D:\';
  If D[Length(D)] <> '\' Then D := D + '\';
  TmpDir := D;
  OutName := TmpDir + 'LAZYGIT.OUT';
  MsgName := TmpDir + 'LAZYGIT.MSG';
  PatchName := TmpDir + 'LAZYGIT.PAT';
End;

Procedure SetArgs(Prog, Args : String);
Var K, J : LongInt;
Begin
  For K := 1 To Length(Prog) Do ArgBuf[K - 1] := Ord(Prog[K]);
  ArgBuf[Length(Prog)] := 0;
  J := Length(Prog) + 1;
  For K := 1 To Length(Args) Do ArgBuf[J + K - 1] := Ord(Args[K]);
  ArgBuf[J + Length(Args)] := 0;
  ArgBuf[J + Length(Args) + 1] := 0;
End;

Function OutHas(S : String) : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := False;
  For K := 0 To GOut.N - 1 Do
    If Pos(S, TxtLine(GOut, K)) > 0 Then R := True;
  OutHas := R;
End;

{ git Args : sortie dans GOut, code de retour ; Title <> '' : l'action
  et la commande vont dans le journal des commandes }
Function Git(Args, Title : String) : LongInt;
Var Res : Array[0..1] Of LongInt; Rc, H : LongInt; Full : String;
Begin
  If Title <> '' Then
  Begin
    LogAdd(Title, aYellow);
    LogAdd('  git ' + Args, aCyan);
  End;
  TxtClear(GOut);
  NeedCreds := False;
  Full := GitOpt + Args;
  If Length(Full) > 250 Then
  Begin
    TxtAdd(GOut, 'Commande trop longue (255 caract'#138'res au plus) : git ' + Copy(Args, 1, 60) + '...');
    GRc := -1;
    Git := -1;
    Exit;
  End;
  If Not FCreate(OutName, H) Then
  Begin
    TxtAdd(GOut, 'Impossible de cr'#130'er le fichier de travail ' + OutName);
    GRc := -1;
    Git := -1;
    Exit;
  End;
  SetArgs(GitExe, Full);
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(GitExe));
  Dummy := SetStdHandle(-11, 0);
  FClose(H);
  If Rc <> 0 Then
  Begin
    TxtClear(GOut);
    TxtAdd(GOut, 'SYS1041 : impossible de lancer ' + GitExe + ' (erreur ' + IStr(Rc) + ')');
    GRc := -1;
  End
  Else
  Begin
    Dummy := Ord(TxtLoad(GOut, OutName, 2097152));
    GRc := Res[1];
    If (GRc <> 0) And (OutHas('terminal prompts disabled') Or OutHas('could not read Username')) Then NeedCreds := True;
  End;
  Git := GRc;
End;

{ git a l'ecran (identifiants a taper) : les panneaux s'effacent, git
  ecrit et lit a la console, une touche ramene Zero Lazygit }
Function GitScreen(Args, Title : String) : LongInt;
Var Res : Array[0..1] Of LongInt; Rc, K : LongInt; S : String;
Begin
  LogAdd(Title + ' ('#133' l'''#130'cran)', aYellow);
  LogAdd('  git ' + Args, aCyan);
  For K := 0 To TxW * TxH - 1 Do TxScr[K] := $0720;
  TxCurOn := True; TxCurX := 0; TxCurY := 0;
  TxFlush;
  If TxAnsi Then TxOutS(#27'[0m'#27'[2J'#27'[H');
  TxOutS(ZlName + ' : git ' + Args + #13#10#13#10);
  TxOutFlush;
  TxIntensity(False);
  SetArgs(GitExe, Args);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(GitExe));
  If Rc <> 0 Then Res[1] := -1;
  S := #13#10'(code de retour ' + IStr(Res[1]) + ') Appuyez sur une touche pour revenir '#133' ' + ZlName + '...';
  TxOutS(S);
  TxOutFlush;
  Dummy := KeyWait(-1);
  TxIntensity(True);
  TxInvalidate;
  TxCurOn := False;
  TxtClear(GOut);
  TxtAdd(GOut, '(sortie de git affich'#130'e '#133' l'''#130'cran)');
  GRc := Res[1];
  GitScreen := GRc;
End;

{ premiere ligne de la sortie }
Function Out1 : String;
Begin
  Out1 := TxtLine(GOut, 0);
End;

{ ecrit un message (page 850 -> UTF-8) dans MsgName pour git -F }
Function WriteMsg(Summ, Desc : String) : Boolean;
Var H : LongInt; R : Boolean;
Begin
  R := FCreate(MsgName, H);
  If R Then
  Begin
    FPut(H, ToUtf8(Summ) + #10);
    If Desc <> '' Then FPut(H, #10 + ToUtf8(Desc) + #10);
    FClose(H);
  End;
  WriteMsg := R;
End;

{ ==================================================================== }
{ Donnees des panneaux                                                  }
{ ==================================================================== }

Var
  Fl : TFileArr;  FlN : LongInt;
  Br : TBrArr;  BrN : LongInt;
  Rb : TBrArr;  RbN : LongInt;           { branches d'un distant }
  Cm : Array[0..MaxCm - 1] Of TCmRec;  CmN : LongInt;
  CmCol : Array[0..MaxCm - 1] Of Byte;   { couleur du hash }
  Rl : Array[0..MaxRl - 1] Of TRlRec;  RlN : LongInt;
  St : Array[0..MaxSt - 1] Of TStRec;  StN : LongInt;
  Rm : Array[0..MaxRm - 1] Of TRmRec;  RmN : LongInt;
  Tg : Array[0..MaxTg - 1] Of TTgRec;  TgN : LongInt;
  Wt : Array[0..MaxWt - 1] Of TWtRec;  WtN : LongInt;
  Sm : Array[0..MaxSm - 1] Of TWtRec;  SmN : LongInt;
  Cf : TFileArr;  CfN : LongInt;          { fichiers d'un commit ou d'une remise }
  CurBranch, Upstream, HeadHash : String;
  Ahead, Behind : LongInt;
  Detached, NoCommits, Rebasing, Merging : Boolean;
  MainBranch : String;
  { copies pour cherry-pick }
  Picks : Array[0..63] Of String[12];
  PickN : LongInt;
  { annuler / refaire }
  RedoN : LongInt;
  RedoHash : Array[0..31] Of String[44];

{ "N units ago" -> "Nu" (comme lazygit) }
Function ShortAge(S : String) : String;
Var N, U, R : String; K : LongInt;
Begin
  K := 1; N := '';
  While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
  Begin
    N := N + S[K]; Inc(K);
  End;
  U := LowStr(TrimS(Copy(S, K, 20)));
  R := N;
  If StartsWith(U, 'sec') Then R := N + 's'
  Else If StartsWith(U, 'min') Then R := N + 'm'
  Else If StartsWith(U, 'hour') Then R := N + 'h'
  Else If StartsWith(U, 'day') Then R := N + 'd'
  Else If StartsWith(U, 'week') Then R := N + 'w'
  Else If StartsWith(U, 'month') Then R := N + 'M'
  Else If StartsWith(U, 'year') Then R := N + 'y'
  Else If N = '' Then R := Copy(S, 1, 4);
  ShortAge := R;
End;

{ chemin entre guillemets de git -> texte }
Function UnQuote(S : String) : String;
Var R : String; K : LongInt;
Begin
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then
  Begin
    R := ''; K := 2;
    While K < Length(S) Do
    Begin
      If (S[K] = '\') And (K + 1 < Length(S)) Then
      Begin
        Inc(K);
        If S[K] = 't' Then R := R + ' ' Else R := R + S[K];
      End
      Else R := R + S[K];
      Inc(K);
    End;
    S := R;
  End;
  UnQuote := S;
End;

{ nombre apres Key dans S ("ahead 3") }
Function NumAfter(S, Key : String) : LongInt;
Var K, R : LongInt;
Begin
  R := 0;
  K := Pos(Key, S);
  If K > 0 Then
  Begin
    K := K + Length(Key);
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      R := R * 10 + Ord(S[K]) - 48; Inc(K);
    End;
  End;
  NumAfter := R;
End;

Procedure LoadStatus;
Var K, P : LongInt; L, B : String;
Begin
  FlN := 0;
  CurBranch := ''; Upstream := ''; Ahead := 0; Behind := 0; Detached := False; NoCommits := False;
  If Git('status --porcelain -b', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If StartsWith(L, '## ') Then
    Begin
      B := Copy(L, 4, 255);
      If StartsWith(B, 'No commits yet on ') Then
      Begin
        NoCommits := True; CurBranch := Copy(B, 19, 255);
      End
      Else If StartsWith(B, 'HEAD (no branch)') Then
      Begin
        Detached := True; CurBranch := 'HEAD';
      End
      Else
      Begin
        P := Pos(' [', B);
        If P > 0 Then
        Begin
          Ahead := NumAfter(B, 'ahead ');
          Behind := NumAfter(B, 'behind ');
          B := Copy(B, 1, P - 1);
        End;
        P := Pos('...', B);
        If P > 0 Then
        Begin
          Upstream := Copy(B, P + 3, 255);
          B := Copy(B, 1, P - 1);
        End;
        CurBranch := B;
      End;
    End
    Else If (Length(L) > 3) And (FlN < MaxFiles) Then
    Begin
      Fl[FlN].XY := Copy(L, 1, 2);
      B := Copy(L, 4, 255);
      Fl[FlN].Orig := '';
      P := Pos(' -> ', B);
      If (P > 0) And ((L[1] = 'R') Or (L[1] = 'C')) Then
      Begin
        Fl[FlN].Orig := UnQuote(Copy(B, 1, P - 1));
        B := Copy(B, P + 4, 255);
      End;
      Fl[FlN].Path := UnQuote(B);
      Inc(FlN);
    End;
  End;
  Rebasing := DirExists(RepoDir + '\.git\rebase-merge') Or DirExists(RepoDir + '\.git\rebase-apply');
  Merging := FExists(RepoDir + '\.git\MERGE_HEAD');
End;

Procedure LoadBranches;
Var K, J : LongInt; L : String; T : TBrRec;
Begin
  BrN := 0;
  If Git('for-each-ref --sort=-committerdate --format=%(refname:short)%1f%(upstream:short)%1f%(upstream:track)%1f%(committerdate:relative) refs/heads', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (BrN < MaxBr) Then
    Begin
      Br[BrN].Name := Field(L, #31, 0);
      Br[BrN].Up := Field(L, #31, 1);
      Br[BrN].Track := Field(L, #31, 2);
      Br[BrN].Rec := ShortAge(Field(L, #31, 3));
      Inc(BrN);
    End;
  End;
  { branche courante en tete }
  For K := 1 To BrN - 1 Do
    If Br[K].Name = CurBranch Then
    Begin
      T := Br[K];
      For J := K DownTo 1 Do Br[J] := Br[J - 1];
      Br[0] := T;
    End;
  MainBranch := '';
  For K := 0 To BrN - 1 Do
    If (Br[K].Name = 'master') Or (Br[K].Name = 'main') Then
      If MainBranch = '' Then MainBranch := Br[K].Name;
End;

Procedure LoadRemotes;
Var K, P : LongInt; L, N, U : String;
Begin
  RmN := 0;
  If Git('remote -v', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    For P := 1 To Length(L) Do If L[P] = #9 Then L[P] := ' ';
    If (Pos('(fetch)', L) > 0) And (RmN < MaxRm) Then
    Begin
      P := Pos(' ', L);
      N := L;
      If P > 0 Then N := Copy(L, 1, P - 1);
      U := TrimS(Copy(L, Length(N) + 1, 255));
      P := Pos(' (fetch)', U);
      If P > 0 Then U := Copy(U, 1, P - 1);
      Rm[RmN].Name := N; Rm[RmN].Url := U;
      Inc(RmN);
    End;
  End;
End;

Procedure LoadRemoteBranches(R : String);
Var K : LongInt; L : String;
Begin
  RbN := 0;
  If Git('for-each-ref --sort=refname --format=%(refname:short)%1f%(committerdate:relative) refs/remotes/' + R, '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (RbN < MaxBr) And (Field(L, #31, 0) <> R + '/HEAD') Then
    Begin
      Rb[RbN].Name := Field(L, #31, 0);
      Rb[RbN].Up := ''; Rb[RbN].Track := '';
      Rb[RbN].Rec := ShortAge(Field(L, #31, 1));
      Inc(RbN);
    End;
  End;
End;

Procedure LoadTags;
Var K : LongInt; L : String;
Begin
  TgN := 0;
  If Git('for-each-ref --sort=-creatordate --format=%(refname:short)%1f%(subject) refs/tags', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (TgN < MaxTg) Then
    Begin
      Tg[TgN].Name := Field(L, #31, 0);
      Tg[TgN].Subj := Field(L, #31, 1);
      Inc(TgN);
    End;
  End;
End;

Var
  LogRef : String;            { commits d'une autre branche (Entree) }

Procedure LoadCommits;
Var K, Mb : LongInt; L, R, Base : String;
Begin
  CmN := 0;
  If NoCommits Then Exit;
  R := LogRef;
  If R = '' Then R := 'HEAD';
  If Git('log -n ' + IStr(MaxCm) + ' --format=%h%x1f%an%x1f%ar%x1f%D%x1f%s ' + R, '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (CmN < MaxCm) Then
    Begin
      Cm[CmN].Hash := Field(L, #31, 0);
      Cm[CmN].Author := Field(L, #31, 1);
      Cm[CmN].Date := ShortAge(Field(L, #31, 2));
      Cm[CmN].Refs := Field(L, #31, 3);
      Cm[CmN].Subj := Field(L, #31, 4);
      Inc(CmN);
    End;
  End;
  If CmN = 0 Then Exit;
  HeadHash := Cm[0].Hash;
  { couleur du hash, comme lazygit : vert fusionne dans la branche
    principale, jaune pousse, rouge pas encore pousse }
  Mb := -1;
  Base := '';
  If (MainBranch <> '') And ((LogRef <> '') Or (CurBranch <> MainBranch)) Then
  Begin
    If Git('merge-base ' + R + ' ' + MainBranch, '') = 0 Then Base := Copy(Out1, 1, Length(Cm[0].Hash));
  End
  Else If MainBranch <> '' Then Mb := 0;
  If Base <> '' Then
    For K := CmN - 1 DownTo 0 Do
      If Cm[K].Hash = Base Then Mb := K;
  For K := 0 To CmN - 1 Do
  Begin
    If (Mb >= 0) And (K >= Mb) Then CmCol[K] := aGreen Else CmCol[K] := aYellow;
    If (LogRef = '') And (Upstream <> '') And (K < Ahead) Then CmCol[K] := aRed
    Else If (LogRef = '') And (Upstream = '') And (CmCol[K] <> aGreen) Then CmCol[K] := aRed;
  End;
End;

Procedure LoadReflog;
Var K : LongInt; L : String;
Begin
  RlN := 0;
  If NoCommits Then Exit;
  If Git('reflog -n ' + IStr(MaxRl) + ' --format=%h%x1f%gd%x1f%gs', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (RlN < MaxRl) Then
    Begin
      Rl[RlN].Hash := Field(L, #31, 0);
      Rl[RlN].Sel := Field(L, #31, 1);
      Rl[RlN].Subj := Field(L, #31, 2);
      Inc(RlN);
    End;
  End;
End;

Procedure LoadStash;
Var K, P : LongInt; L : String;
Begin
  StN := 0;
  If Git('stash list', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    P := Pos(': ', L);
    If (P > 0) And StartsWith(L, 'stash@{') And (StN < MaxSt) Then
    Begin
      St[StN].Name := Copy(L, 1, P - 1);
      St[StN].Msg := Copy(L, P + 2, 255);
      Inc(StN);
    End;
  End;
End;

Procedure LoadWorktrees;
Var K, P : LongInt; L : String;
Begin
  WtN := 0;
  If Git('worktree list', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (L <> '') And (WtN < MaxWt) Then
    Begin
      P := Pos(' ', L);
      If P = 0 Then P := Length(L) + 1;
      Wt[WtN].Path := Copy(L, 1, P - 1);
      Wt[WtN].Br := '';
      If Pos('[', L) > 0 Then Wt[WtN].Br := Copy(L, Pos('[', L) + 1, Pos(']', L) - Pos('[', L) - 1)
      Else If Pos('(', L) > 0 Then Wt[WtN].Br := Copy(L, Pos('(', L), 40);
      Inc(WtN);
    End;
  End;
End;

Procedure LoadSubmodules;
Var K : LongInt; L : String;
Begin
  SmN := 0;
  If Not FExists(RepoDir + '\.gitmodules') Then Exit;
  If Git('submodule status', '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (Length(L) > 42) And (SmN < MaxSm) Then
    Begin
      Sm[SmN].Br := Copy(L, 1, 1);
      Sm[SmN].Path := Field(TrimS(Copy(L, 2, 255)), ' ', 1);
      Inc(SmN);
    End;
  End;
End;

{ fichiers d'un commit ou d'une remise (git show --name-status) }
Procedure LoadCommitFiles(Ref : String; IsStash : Boolean);
Var K : LongInt; L, A : String;
Begin
  CfN := 0;
  If IsStash Then A := 'stash show --name-status ' + Ref
  Else A := 'show --name-status --format= ' + Ref;
  If Git(A, '') <> 0 Then Exit;
  For K := 0 To GOut.N - 1 Do
  Begin
    L := TxtLine(GOut, K);
    If (Length(L) > 2) And (L[1] In ['A', 'M', 'D', 'R', 'C', 'T', 'U']) And (CfN < MaxCf) Then
    Begin
      Cf[CfN].XY := L[1];
      L := Copy(L, Pos(#9, L) + 1, 255);
      Cf[CfN].Orig := '';
      If ((Cf[CfN].XY = 'R') Or (Cf[CfN].XY = 'C')) And (Pos(#9, L) > 0) Then
      Begin
        Cf[CfN].Orig := UnQuote(Field(L, #9, 0));
        L := Field(L, #9, 1);
      End;
      Cf[CfN].Path := UnQuote(L);
      Inc(CfN);
    End;
  End;
End;

{ ==================================================================== }
{ Panneaux : listes visibles (filtre), disposition, dessin               }
{ ==================================================================== }

Const
  MaxVis = 600;
  lkStatus = 0; lkFiles = 1; lkWorktrees = 2; lkSubmods = 3; lkBranches = 4; lkRemotes = 5; lkRemoteBr = 6;
  lkTags = 7; lkCommits = 8; lkReflog = 9; lkCFiles = 10; lkStash = 11; lkSFiles = 12;

Var
  Focus : LongInt;
  PSel, PTop, PTab : Array[0..4] Of LongInt;
  FMap : Array[0..4, 0..MaxVis - 1] Of Word;
  FMapN : Array[0..4] Of LongInt;
  Filter : Array[0..4] Of String[60];
  RemoteView : String;        { distant ouvert (onglet Distants), '' : liste }
  RmSaveSel : LongInt;
  CfOn : Boolean;             { fichiers d'un commit ou d'une remise }
  CfRef, CfTitle : String;
  CfSaveSel, CfSaveTop : LongInt;
  ScrMode : LongInt;          { 0 normal, 1 grand panneau principal, 2 plein ecran }
  { panneau principal }
  MainT, Main2T, StgT : TText;
  MainTitle, Main2Title : String;
  MainTop, Main2Top : LongInt;
  MainKind : LongInt;         { 0 texte, 1 diff, 2 graphe }
  MainDirty : Boolean;
  MainKey : String;           { ce que montre le panneau principal }
  { vue d'indexation }
  StgOn, StgLines : Boolean;
  StgSide : LongInt;          { 0 non indexe (MainT), 1 indexe (Main2T) }
  StgPath : String;
  StgCur, StgAnchor : LongInt;
  StgRange : Boolean;
  { geometrie }
  LW, MainY2, LogY1 : LongInt;
  PY1, PY2 : Array[0..4] Of LongInt;
  InfoMsg : String;           { message de la ligne du bas }

Function ListKind(Pn : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := lkStatus;
  Case Pn Of
    pnFiles :
      Case PTab[pnFiles] Of
        1 : R := lkWorktrees;
        2 : R := lkSubmods;
      Else
        R := lkFiles;
      End;
    pnBranches :
      Case PTab[pnBranches] Of
        1 : If RemoteView <> '' Then R := lkRemoteBr Else R := lkRemotes;
        2 : R := lkTags;
      Else
        R := lkBranches;
      End;
    pnCommits :
      If CfOn Then R := lkCFiles
      Else If PTab[pnCommits] = 1 Then R := lkReflog
      Else R := lkCommits;
    pnStash :
      If CfOn Then R := lkSFiles Else R := lkStash;
  End;
  ListKind := R;
End;

{ les fichiers de commit s'affichent dans le panneau d'ou ils viennent }
Var
  CfPanel : LongInt;

Function RawCount(K : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  Case K Of
    lkStatus : R := 1;
    lkFiles : R := FlN;
    lkWorktrees : R := WtN;
    lkSubmods : R := SmN;
    lkBranches : R := BrN;
    lkRemotes : R := RmN;
    lkRemoteBr : R := RbN;
    lkTags : R := TgN;
    lkCommits : R := CmN;
    lkReflog : R := RlN;
    lkCFiles, lkSFiles : R := CfN;
    lkStash : R := StN;
  End;
  RawCount := R;
End;

Function RawKey(K, I : LongInt) : String;
Var R : String;
Begin
  R := '';
  Case K Of
    lkFiles : R := Fl[I].Path;
    lkWorktrees : R := Wt[I].Path + ' ' + Wt[I].Br;
    lkSubmods : R := Sm[I].Path;
    lkBranches : R := Br[I].Name;
    lkRemotes : R := Rm[I].Name + ' ' + Rm[I].Url;
    lkRemoteBr : R := Rb[I].Name;
    lkTags : R := Tg[I].Name + ' ' + Tg[I].Subj;
    lkCommits : R := Cm[I].Hash + ' ' + Cm[I].Author + ' ' + Cm[I].Subj;
    lkReflog : R := Rl[I].Hash + ' ' + Rl[I].Subj;
    lkCFiles, lkSFiles : R := Cf[I].Path;
    lkStash : R := St[I].Msg;
  End;
  RawKey := LowStr(R);
End;

Procedure RebuildMap(Pn : LongInt);
Var K, I, N : LongInt; F : String;
Begin
  K := ListKind(Pn);
  N := 0;
  F := LowStr(Filter[Pn]);
  For I := 0 To RawCount(K) - 1 Do
    If N < MaxVis Then
      If (F = '') Or (K = lkStatus) Or (Pos(F, RawKey(K, I)) > 0) Then
      Begin
        FMap[Pn, N] := I;
        Inc(N);
      End;
  FMapN[Pn] := N;
  If PSel[Pn] >= N Then PSel[Pn] := N - 1;
  If PSel[Pn] < 0 Then PSel[Pn] := 0;
End;

Procedure RebuildAll;
Var P : LongInt;
Begin
  For P := 0 To 4 Do RebuildMap(P);
End;

{ indice reel de la ligne choisie (-1 : liste vide) }
Function Cur(Pn : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If (PSel[Pn] >= 0) And (PSel[Pn] < FMapN[Pn]) Then R := FMap[Pn, PSel[Pn]];
  Cur := R;
End;

Function CurKind : LongInt;
Begin
  CurKind := ListKind(Focus);
End;

{ --- disposition --- }

Procedure Layout;
Var Avail, Rest, Oth, Big, Y, P, H : LongInt; Hs : Array[0..4] Of LongInt;
Begin
  If ScrMode = 2 Then LW := 0
  Else If ScrMode = 1 Then LW := MaxI(24, TxW Div 4)
  Else LW := TxW Div 3 + 4;
  If ShowLog Then LogY1 := TxH - 1 - MaxI(6, (TxH - 1) Div 4) Else LogY1 := TxH - 1;
  MainY2 := LogY1 - 1;
  Avail := TxH - 1;
  Hs[pnStatus] := 3;
  Rest := Avail - 3;
  If Focus = pnStash Then
  Begin
    Hs[pnStash] := MaxI(6, Rest Div 4);
    Rest := Rest - Hs[pnStash];
    Hs[pnFiles] := Rest Div 3; Hs[pnBranches] := Rest Div 3;
    Hs[pnCommits] := Rest - 2 * (Rest Div 3);
  End
  Else
  Begin
    Hs[pnStash] := 3;
    Rest := Rest - 3;
    If (Focus >= pnFiles) And (Focus <= pnCommits) Then
    Begin
      Oth := MaxI(5, Rest Div 4);
      Big := Rest - 2 * Oth;
      For P := pnFiles To pnCommits Do
        If P = Focus Then Hs[P] := Big Else Hs[P] := Oth;
    End
    Else
    Begin
      Hs[pnFiles] := Rest Div 3; Hs[pnBranches] := Rest Div 3;
      Hs[pnCommits] := Rest - 2 * (Rest Div 3);
    End;
  End;
  Y := 0;
  For P := 0 To 4 Do
  Begin
    H := Hs[P];
    PY1[P] := Y; PY2[P] := Y + H - 1;
    Y := Y + H;
  End;
End;

{ lignes visibles d'un panneau de gauche }
Function PRows(Pn : LongInt) : LongInt;
Begin
  PRows := MaxI(1, PY2[Pn] - PY1[Pn] - 1);
End;

Procedure EnsureVis(Pn : LongInt);
Var R : LongInt;
Begin
  R := PRows(Pn);
  If PSel[Pn] < PTop[Pn] Then PTop[Pn] := PSel[Pn];
  If PSel[Pn] >= PTop[Pn] + R Then PTop[Pn] := PSel[Pn] - R + 1;
  If PTop[Pn] > MaxI(0, FMapN[Pn] - R) Then PTop[Pn] := MaxI(0, FMapN[Pn] - R);
  If PTop[Pn] < 0 Then PTop[Pn] := 0;
End;

{ --- couleurs --- }

{ couleur d'un auteur (comme lazygit : d'apres le nom) }
Function AuthorAttr(S : String) : LongInt;
Const Cols : Array[0..5] Of Byte = (aCyan, aMag, aGreen, aYellow, aBlue, aRed);
Var K, H : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := (H * 31 + Ord(S[K])) And $FFFF;
  AuthorAttr := Cols[H Mod 6];
End;

Function Initials(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  S := TrimS(S);
  If S <> '' Then R := UpCase(S[1]);
  For K := 2 To Length(S) Do
    If (S[K - 1] = ' ') And (S[K] <> ' ') And (Length(R) < 2) Then R := R + UpCase(S[K]);
  If (Length(R) < 2) And (Length(S) > 1) Then R := R + S[2];
  Initials := R;
End;

Function BranchAttr(N : String) : LongInt;
Var R : LongInt;
Begin
  R := aNorm;
  If StartsWith(N, 'feature/') Then R := aGreen
  Else If StartsWith(N, 'bugfix/') Then R := aYellow
  Else If StartsWith(N, 'hotfix/') Then R := aRed;
  BranchAttr := R;
End;

{ ligne d'un diff, d'un journal ou d'un show }
Function LineAttr(S : String) : LongInt;
Var R : LongInt;
Begin
  R := aNorm;
  If StartsWith(S, '+++ ') Or StartsWith(S, '--- ') Or StartsWith(S, 'diff --git') Or StartsWith(S, 'index ') Or
     StartsWith(S, 'new file') Or StartsWith(S, 'deleted file') Or StartsWith(S, 'similarity') Or
     StartsWith(S, 'rename ') Then R := aWhite
  Else If StartsWith(S, '@@') Then R := aCyan
  Else If StartsWith(S, '+') Then R := aGreen
  Else If StartsWith(S, '-') Then R := aRed
  Else If StartsWith(S, 'commit ') Then R := aYellow
  Else If StartsWith(S, 'Merge:') Or StartsWith(S, 'Author:') Or StartsWith(S, 'Date:') Then R := aNorm;
  LineAttr := R;
End;

Function ExpTabs(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod 4 = 0) Or (Length(R) >= 250);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpTabs := R;
End;

{ --- titres des cadres --- }

{ titre a onglets : Names separes par |, Sel l'onglet actif }
Procedure DrawTitle(X1, X2, Y : LongInt; Names : String; Sel : LongInt; Active : Boolean; Extra : String);
Var K, X, N, A, Lim, Need : LongInt; S : String; Short : Boolean;
Begin
  X := X1 + 1;
  Lim := X2 - 1;
  N := 0;
  If Active Then A := aGreen Else A := aNorm;
  { trop long : les onglets non choisis sont abreges ("Arbr.") }
  Need := Length(Names) + 2;
  For K := 1 To Length(Names) Do If Names[K] = '|' Then Need := Need + 2;
  If Extra <> '' Then Need := Need + Length(Extra) + 1;
  Short := Need > Lim - X;
  X := TxSeg(X, Y, Lim, ' ', A);
  S := '';
  For K := 1 To Length(Names) + 1 Do
    If (K > Length(Names)) Or (Names[K] = '|') Then
    Begin
      If Short And (N <> Sel) And (Length(S) > 5) Then S := Copy(S, 1, 4) + '.';
      If Short And (N = Sel) And (Pos(' ', S) > 0) Then S := Copy(S, 1, Pos(' ', S) - 1);
      If N > 0 Then X := TxSeg(X, Y, Lim, ' - ', A);
      If (N = Sel) And Active Then X := TxSeg(X, Y, Lim, S, aGreen)
      Else If N = Sel Then X := TxSeg(X, Y, Lim, S, aWhite)
      Else X := TxSeg(X, Y, Lim, S, A);
      Inc(N); S := '';
    End
    Else S := S + Names[K];
  If Extra <> '' Then X := TxSeg(X, Y, Lim, ' ' + Extra, aYellow);
  X := TxSeg(X, Y, Lim, ' ', A);
  If X >= Lim Then
  Begin
    TxPut(Lim - 1, Y, '.', A); TxPut(Lim - 2, Y, '.', A);
  End;
End;

{ texte en bas a droite du cadre ("1 de 3") }
Procedure DrawFoot(X1, X2, Y : LongInt; S : String; A : LongInt);
Var X : LongInt;
Begin
  X := X2 - Length(S) - 1;
  If X > X1 + 1 Then TxStr(X, Y, S, A);
End;

{ --- lignes des listes --- }

Procedure DrawItem(K, I, X, Y, W : LongInt; Sel : Boolean);
Var Lim, A, P : LongInt; S, T : String; C1, C2 : Char;
Begin
  Lim := X + W;
  TxFill(X, Y, Lim - 1, Y, ' ', aNorm);
  Case K Of
    lkStatus :
      Begin
        S := '';
        If Upstream <> '' Then
        Begin
          If Ahead > 0 Then S := #24 + IStr(Ahead);
          If Behind > 0 Then S := S + #25 + IStr(Behind);
          If S <> '' Then X := TxSeg(X, Y, Lim, S + ' ', aYellow);
        End;
        If Rebasing Then X := TxSeg(X, Y, Lim, '(rebase) ', aYellow)
        Else If Merging Then X := TxSeg(X, Y, Lim, '(fusion) ', aYellow);
        X := TxSeg(X, Y, Lim, RepoName, aNorm);
        X := TxSeg(X, Y, Lim, ' -> ', aNorm);
        If Detached Then X := TxSeg(X, Y, Lim, '(HEAD d'#130'tach'#130'e ' + HeadHash + ')', aCyan)
        Else X := TxSeg(X, Y, Lim, CurBranch, aGreen);
      End;
    lkFiles :
      Begin
        C1 := Fl[I].XY[1]; C2 := Fl[I].XY[2];
        If (C1 = '?') Then
        Begin
          X := TxSeg(X, Y, Lim, '??', aRed);
          A := aRed;
        End
        Else
        Begin
          If C1 = ' ' Then X := TxSeg(X, Y, Lim, ' ', aNorm) Else X := TxSeg(X, Y, Lim, C1, aGreen);
          If C2 = ' ' Then X := TxSeg(X, Y, Lim, ' ', aNorm) Else X := TxSeg(X, Y, Lim, C2, aRed);
          If C2 = ' ' Then A := aGreen Else A := aRed;
          If (C1 = 'U') Or (C2 = 'U') Or ((C1 = 'A') And (C2 = 'A')) Or ((C1 = 'D') And (C2 = 'D')) Then A := aRed;
        End;
        S := Fl[I].Path;
        If Fl[I].Orig <> '' Then S := Fl[I].Orig + ' -> ' + S;
        X := TxSeg(X, Y, Lim, ' ' + S, A);
      End;
    lkWorktrees :
      Begin
        If I = 0 Then X := TxSeg(X, Y, Lim, '* ', aGreen) Else X := TxSeg(X, Y, Lim, '  ', aNorm);
        X := TxSeg(X, Y, Lim, Wt[I].Br + ' ', aGreen);
        X := TxSeg(X, Y, Lim, Wt[I].Path, aDim);
      End;
    lkSubmods :
      Begin
        If Sm[I].Br = ' ' Then A := aNorm Else A := aYellow;
        X := TxSeg(X, Y, Lim, Sm[I].Br + ' ' + Sm[I].Path, A);
      End;
    lkBranches :
      Begin
        If Br[I].Name = CurBranch Then X := TxSeg(X, Y, Lim, PadR('*', 4), aGreen)
        Else X := TxSeg(X, Y, Lim, PadR(Br[I].Rec, 4), aDim);
        X := TxSeg(X, Y, Lim, Br[I].Name, BranchAttr(Br[I].Name));
        T := Br[I].Track;
        If Pos('gone', T) > 0 Then X := TxSeg(X, Y, Lim, ' (amont disparu)', aRed)
        Else If (NumAfter(T, 'ahead ') > 0) Or (NumAfter(T, 'behind ') > 0) Then
        Begin
          S := ' ';
          If NumAfter(T, 'ahead ') > 0 Then S := S + #24 + IStr(NumAfter(T, 'ahead '));
          If NumAfter(T, 'behind ') > 0 Then S := S + #25 + IStr(NumAfter(T, 'behind '));
          X := TxSeg(X, Y, Lim, S, aYellow);
        End
        Else If Br[I].Up <> '' Then X := TxSeg(X, Y, Lim, ' =', aGreen);
      End;
    lkRemotes :
      Begin
        X := TxSeg(X, Y, Lim, Rm[I].Name + ' ', aNorm);
        X := TxSeg(X, Y, Lim, Rm[I].Url, aDim);
      End;
    lkRemoteBr :
      Begin
        X := TxSeg(X, Y, Lim, PadR(Rb[I].Rec, 4), aDim);
        X := TxSeg(X, Y, Lim, Rb[I].Name, BranchAttr(Rb[I].Name));
      End;
    lkTags :
      Begin
        X := TxSeg(X, Y, Lim, Tg[I].Name + ' ', aNorm);
        X := TxSeg(X, Y, Lim, Tg[I].Subj, aDim);
      End;
    lkCommits :
      Begin
        A := CmCol[I];
        For P := 0 To PickN - 1 Do
          If Picks[P] = Cm[I].Hash Then A := aCyan;
        X := TxSeg(X, Y, Lim, Cm[I].Hash + ' ', A);
        X := TxSeg(X, Y, Lim, PadR(Initials(Cm[I].Author), 2) + ' ', AuthorAttr(Cm[I].Author));
        S := Cm[I].Refs;
        If S <> '' Then
        Begin
          If StartsWith(S, 'HEAD -> ') Then S := Copy(S, 9, 255);
          If S = 'HEAD' Then S := '';
        End;
        If S <> '' Then X := TxSeg(X, Y, Lim, S + ' ', aCyan);
        X := TxSeg(X, Y, Lim, Cm[I].Subj, aNorm);
      End;
    lkReflog :
      Begin
        X := TxSeg(X, Y, Lim, Rl[I].Hash + ' ', aYellow);
        X := TxSeg(X, Y, Lim, Rl[I].Subj, aNorm);
      End;
    lkCFiles, lkSFiles :
      Begin
        C1 := Cf[I].XY[1];
        Case C1 Of
          'A' : A := aGreen;
          'D' : A := aRed;
          'R', 'C' : A := aCyan;
        Else
          A := aYellow;
        End;
        X := TxSeg(X, Y, Lim, C1 + ' ', A);
        S := Cf[I].Path;
        If Cf[I].Orig <> '' Then S := Cf[I].Orig + ' -> ' + S;
        X := TxSeg(X, Y, Lim, S, aNorm);
      End;
    lkStash :
      Begin
        S := St[I].Name;
        P := Pos('{', S);
        If P > 0 Then S := Copy(S, P + 1, Length(S) - P - 1);
        X := TxSeg(X, Y, Lim, S + ' ', aDim);
        X := TxSeg(X, Y, Lim, St[I].Msg, aNorm);
      End;
  End;
End;

Function PanelNames(Pn : LongInt) : String;
Var R : String;
Begin
  R := '';
  Case Pn Of
    pnStatus : R := 'Statut';
    pnFiles : R := 'Fichiers|Arbres de travail|Sous-modules';
    pnBranches : R := 'Branches locales|Distants|'#144'tiquettes';
    pnCommits : R := 'Commits|Reflog';
    pnStash : R := 'Remise';
  End;
  PanelNames := R;
End;

Procedure DrawPanel(Pn : LongInt);
Var X1, X2, Ya, Yb, A, K, I, R, Row, Tb : LongInt; Act : Boolean; N, Ex : String;
Begin
  If LW <= 0 Then Exit;
  X1 := 0; X2 := LW - 1; Ya := PY1[Pn]; Yb := PY2[Pn];
  Act := (Focus = Pn) And Not StgOn;
  If Act Then A := aGreen Else A := aNorm;
  TxFill(X1, Ya, X2, Yb, ' ', aNorm);
  TxFrame(X1, Ya, X2, Yb, A);
  N := PanelNames(Pn);
  Tb := PTab[Pn];
  Ex := '';
  K := ListKind(Pn);
  If K = lkRemoteBr Then
  Begin
    N := 'Distant ' + RemoteView; Tb := 0;
  End
  Else If (K = lkCFiles) Or (K = lkSFiles) Then
  Begin
    N := CfTitle; Tb := 0;
  End
  Else If (K = lkCommits) And (LogRef <> '') Then Ex := '(' + LogRef + ')';
  If Filter[Pn] <> '' Then Ex := Ex + ' filtre : ' + Filter[Pn];
  DrawTitle(X1, X2, Ya, N, Tb, Act, Ex);
  R := PRows(Pn);
  EnsureVis(Pn);
  For Row := 0 To R - 1 Do
  Begin
    I := PTop[Pn] + Row;
    If (I < FMapN[Pn]) And (Ya + 1 + Row < Yb) Then
    Begin
      DrawItem(K, FMap[Pn, I], X1 + 1, Ya + 1 + Row, X2 - X1 - 1, I = PSel[Pn]);
      If (I = PSel[Pn]) And (Focus = Pn) Then TxAttrRow(X1 + 1, X2 - 1, Ya + 1 + Row, aSelBg);
    End;
  End;
  If (K = lkFiles) And (FlN = 0) And (Ya + 1 < Yb) Then
    TxStr(X1 + 1, Ya + 1, Ellip('(aucune modification)', X2 - X1 - 1), aDim);
  If Pn <> pnStatus Then
  Begin
    If FMapN[Pn] = 0 Then DrawFoot(X1, X2, Yb, '0 de 0', A)
    Else DrawFoot(X1, X2, Yb, IStr(PSel[Pn] + 1) + ' de ' + IStr(FMapN[Pn]), A);
    TxScroll(X2, Ya, Yb, FMapN[Pn], PTop[Pn], R, A);
  End;
End;

{ un panneau de texte (principal) : T, titre, premiere ligne ; selection
  [S1, S2] (vue d'indexation, -1 : aucune) }
Procedure DrawText(Var T : TText; X1, Ya, X2, Yb : LongInt; Title : String; Top : LongInt; Act : Boolean;
                   S1, S2 : LongInt);
Var A, Row, I, R, X : LongInt; S : String;
Begin
  If (Yb - Ya < 2) Or (X2 - X1 < 4) Then Exit;
  If Act Then A := aGreen Else A := aNorm;
  TxFill(X1, Ya, X2, Yb, ' ', aNorm);
  TxFrame(X1, Ya, X2, Yb, A);
  DrawTitle(X1, X2, Ya, Title, 0, Act, '');
  R := Yb - Ya - 1;
  For Row := 0 To R - 1 Do
  Begin
    I := Top + Row;
    If I < T.N Then
    Begin
      S := ExpTabs(TxtLine(T, I));
      X := TxSeg(X1 + 1, Ya + 1 + Row, X2, S, LineAttr(S));
      If (S1 >= 0) And (I >= S1) And (I <= S2) Then TxAttrRow(X1 + 1, X2 - 1, Ya + 1 + Row, aSelBg);
    End;
  End;
  TxScroll(X2, Ya, Yb, T.N, Top, R, A);
End;

{ bornes de la selection de la vue d'indexation }
Procedure StgSelRange(Var A, B : LongInt); Forward;

Procedure DrawMain;
Var X1, X2, Ya, Yb, YM, S1, S2 : LongInt; Two : Boolean;
Begin
  X1 := LW; X2 := TxW - 1; Ya := 0; Yb := MainY2;
  Two := (Main2T.N > 0) Or StgOn;
  If Not Two Then DrawText(MainT, X1, Ya, X2, Yb, MainTitle, MainTop, False, -1, -1)
  Else
  Begin
    YM := (Ya + Yb) Div 2;
    S1 := -1; S2 := -1;
    If StgOn Then StgSelRange(S1, S2);
    If StgOn And (StgSide = 0) Then DrawText(MainT, X1, Ya, X2, YM, MainTitle, MainTop, True, S1, S2)
    Else DrawText(MainT, X1, Ya, X2, YM, MainTitle, MainTop, False, -1, -1);
    If StgOn And (StgSide = 1) Then DrawText(Main2T, X1, YM + 1, X2, Yb, Main2Title, Main2Top, True, S1, S2)
    Else DrawText(Main2T, X1, YM + 1, X2, Yb, Main2Title, Main2Top, False, -1, -1);
  End;
End;

Procedure DrawLog;
Var X1, X2, Ya, Yb, R, Row, I, First : LongInt;
Begin
  If Not ShowLog Then Exit;
  X1 := LW; X2 := TxW - 1; Ya := LogY1; Yb := TxH - 2;
  If Yb - Ya < 2 Then Exit;
  TxFill(X1, Ya, X2, Yb, ' ', aNorm);
  TxFrame(X1, Ya, X2, Yb, aNorm);
  DrawTitle(X1, X2, Ya, 'Journal des commandes', 0, False, '');
  R := Yb - Ya - 1;
  First := LogN - R - LogScroll;
  If First < 0 Then First := 0;
  For Row := 0 To R - 1 Do
  Begin
    I := First + Row;
    If I < LogN Then TxStrW(X1 + 1, Ya + 1 + Row, X2 - X1 - 1, LogL[I].S, LogL[I].A);
  End;
End;

{ aide des touches de la ligne du bas }
Function KeyBar : String;
Var R : String;
Begin
  R := '';
  If StgOn Then
    R := 'Indexer : <espace> | Bloc/ligne : a | Abandonner : d | Changer de c'#147't'#130' : <tab> | Retour : <esc>'
  Else
    Case CurKind Of
      lkStatus : R := 'D'#130'p'#147'ts r'#130'cents : <entr'#130'e> | Raccourcis : ? | Quitter : q';
      lkFiles : R := 'Valider : c | Indexer : <espace> | Remiser : s | Remettre : D | Raccourcis : ? | Annuler : <esc>';
      lkBranches : R := 'Extraire : <espace> | Nouvelle : n | Fusionner : M | Rebaser : r | Raccourcis : ?';
      lkRemotes : R := 'Branches : <entr'#130'e> | Nouveau : n | R'#130'cup'#130'rer : f | Raccourcis : ?';
      lkRemoteBr : R := 'Extraire : <espace> | Supprimer : d | Fusionner : M | Retour : <esc>';
      lkTags : R := 'Extraire : <espace> | Nouvelle : n | Pousser : P | Supprimer : d | Raccourcis : ?';
      lkCommits : R := 'Fichiers : <entr'#130'e> | Remettre : g | Copier : C | Coller : V | Squash : s | Raccourcis : ?';
      lkReflog : R := 'Extraire : <espace> | Remettre : g | Raccourcis : ?';
      lkCFiles, lkSFiles : R := 'Diff : <entr'#130'e> | Retour : <esc> | D'#130'filer : <pgup>/<pgdown>';
      lkStash : R := 'Appliquer : <espace> | Sortir : g | Supprimer : d | Raccourcis : ?';
      lkWorktrees, lkSubmods : R := 'Onglets : [ ] | Raccourcis : ? | Quitter : q';
    End;
  KeyBar := R;
End;

Procedure DrawBar;
Var S, V : String; X : LongInt;
Begin
  TxFill(0, TxH - 1, TxW - 1, TxH - 1, ' ', aNorm);
  V := ZlName + ' ' + ZlVersion;
  If InfoMsg <> '' Then S := InfoMsg Else S := KeyBar;
  If (InfoMsg = '') And (Filter[Focus] <> '') Then S := 'Filtre : ' + Filter[Focus] + ' | Effacer : <esc> | ' + S;
  X := TxW - Length(V) - 1;
  If InfoMsg <> '' Then TxStr(0, TxH - 1, Ellip(S, X - 1), aYellow)
  Else TxStr(0, TxH - 1, Ellip(S, X - 1), aBlue);
  TxStr(X, TxH - 1, V, aMag);
End;

Procedure Render;
Var P : LongInt;
Begin
  Layout;
  TxClear;
  For P := 0 To 4 Do DrawPanel(P);
  DrawMain;
  DrawLog;
  DrawBar;
  TxCurOn := False;
End;

{ ==================================================================== }
{ Boites : message, confirmation, saisie, menu, commit                  }
{ ==================================================================== }

Const
  MaxWrap = 200; MaxMn = 48;

Var
  WrapL : Array[0..MaxWrap - 1] Of String[160];
  WrapN : LongInt;
  MnText : Array[0..MaxMn - 1] Of String[90];
  MnKey : Array[0..MaxMn - 1] Of LongInt;
  MnN : LongInt;

Procedure WrapAdd(S : String);
Begin
  If WrapN < MaxWrap Then
  Begin
    WrapL[WrapN] := S;
    Inc(WrapN);
  End;
End;

{ texte (lignes separees par #10) coupe a W colonnes }
Procedure WrapText(T : String; W : LongInt);
Var L, Wd : String; K, P : LongInt;
Begin
  WrapN := 0;
  L := '';
  T := T + #10;
  For K := 1 To Length(T) Do
    If T[K] = #10 Then
    Begin
      While Length(L) > W Do
      Begin
        P := W;
        While (P > W Div 2) And (L[P] <> ' ') Do Dec(P);
        If L[P] <> ' ' Then P := W;
        WrapAdd(Copy(L, 1, P));
        Wd := Copy(L, P + 1, 255);
        L := Wd;
      End;
      WrapAdd(L);
      L := '';
    End
    Else L := L + T[K];
End;

{ lignes de GOut ajoutees au texte coupe }
Procedure WrapOut(W : LongInt);
Var K : LongInt; S : String;
Begin
  For K := 0 To GOut.N - 1 Do
  Begin
    S := ExpTabs(TxtLine(GOut, K));
    If (S <> '') Or (K < GOut.N - 1) Then WrapAdd(Copy(S, 1, W));
  End;
End;

Procedure PopBox(W, H : LongInt; Title : String; Var X1, Ya, X2, Yb : LongInt);
Begin
  If W > TxW - 2 Then W := TxW - 2;
  If H > TxH - 2 Then H := TxH - 2;
  X1 := (TxW - W) Div 2; X2 := X1 + W - 1;
  Ya := (TxH - 1 - H) Div 2; Yb := Ya + H - 1;
  TxFill(X1, Ya, X2, Yb, ' ', aNorm);
  TxFrame(X1, Ya, X2, Yb, aGreen);
  DrawTitle(X1, X2, Ya, Title, 0, True, '');
End;

Procedure PopBar(S : String);
Begin
  TxFill(0, TxH - 1, TxW - 1, TxH - 1, ' ', aNorm);
  TxStr(0, TxH - 1, Ellip(S, TxW - 1), aBlue);
End;

{ message (les lignes coupees sont dans WrapL) ; defilement si long }
Procedure ShowWrapped(Title : String; W : LongInt; Err : Boolean);
Var X1, Ya, X2, Yb, H, Top, Row, K, Key : LongInt; Done : Boolean; A : LongInt;
Begin
  Top := 0;
  Done := False;
  If Err Then A := aRed Else A := aNorm;
  Repeat
    Render;
    H := MinI(WrapN, TxH - 6) + 2;
    PopBox(W + 4, H, Title, X1, Ya, X2, Yb);
    For Row := 0 To H - 3 Do
    Begin
      K := Top + Row;
      If K < WrapN Then TxStrW(X1 + 2, Ya + 1 + Row, X2 - X1 - 3, WrapL[K], A);
    End;
    TxScroll(X2, Ya, Yb, WrapN, Top, H - 2, aGreen);
    PopBar('Fermer : <entr'#130'e>/<esc> | D'#130'filer : haut/bas, <pgup>/<pgdown>');
    TxFlush;
    Key := KeyWait(-1);
    Case Key Of
      kUp, Ord('k') : If Top > 0 Then Dec(Top);
      kDown, Ord('j') : If Top < WrapN - (H - 2) Then Inc(Top);
      kPgUp : Top := MaxI(0, Top - (H - 2));
      kPgDn : Top := MaxI(0, MinI(WrapN - (H - 2), Top + (H - 2)));
    Else
      Done := True;
    End;
  Until Done;
  InfoMsg := '';
End;

Procedure MsgBox(Title, Text : String);
Var W : LongInt;
Begin
  W := MinI(TxW - 8, 70);
  WrapText(Text, W);
  ShowWrapped(Title, W, False);
End;

{ erreur de git : texte puis sortie de la commande }
Procedure GitErr(Text : String);
Var W : LongInt;
Begin
  W := MinI(TxW - 8, 72);
  WrapText(Text, W);
  WrapOut(W);
  ShowWrapped('Erreur', W, True);
End;

Function Confirm(Title, Text : String) : Boolean;
Var X1, Ya, X2, Yb, W, K, Key : LongInt; R, Done : Boolean;
Begin
  W := MinI(TxW - 8, 64);
  WrapText(Text, W);
  R := False; Done := False;
  Repeat
    Render;
    PopBox(W + 4, MinI(WrapN, TxH - 6) + 2, Title, X1, Ya, X2, Yb);
    For K := 0 To MinI(WrapN, TxH - 6) - 1 Do TxStrW(X1 + 2, Ya + 1 + K, X2 - X1 - 3, WrapL[K], aNorm);
    PopBar('Confirmer : <entr'#130'e> | Annuler : <esc>');
    TxFlush;
    Key := KeyWait(-1);
    If (Key = kEnter) Or (Key = Ord('y')) Or (Key = Ord('o')) Or (Key = Ord('Y')) Or (Key = Ord('O')) Then
    Begin
      R := True; Done := True;
    End
    Else If (Key = kEsc) Or (Key = Ord('n')) Or (Key = Ord('N')) Or (Key = Ord('q')) Then Done := True;
  Until Done;
  Confirm := R;
End;

{ edition d'une ligne : rend vrai si la touche a ete prise }
Function EditKey(Var S : String; Var P : LongInt; Key : LongInt) : Boolean;
Var R : Boolean;
Begin
  R := True;
  If P > Length(S) Then P := Length(S);
  Case Key Of
    kLeft : If P > 0 Then Dec(P);
    kRight : If P < Length(S) Then Inc(P);
    kHome, 1 : P := 0;
    kEnd, 5 : P := Length(S);
    kBack : If P > 0 Then
            Begin
              Delete(S, P, 1); Dec(P);
            End;
    kDel : If P < Length(S) Then Delete(S, P + 1, 1);
    21 :
      Begin
        S := ''; P := 0;
      End;
  Else
    If (Key >= 32) And (Key < 256) And (Key <> 127) And (Length(S) < 250) Then
    Begin
      Insert(Chr(Key), S, P + 1);
      Inc(P);
    End
    Else R := False;
  End;
  EditKey := R;
End;

{ champ de saisie dans [X1, X2] a la ligne Y ; curseur si Act }
Procedure DrawField(X1, X2, Y : LongInt; S : String; P : LongInt; Act : Boolean);
Var W, Ofs : LongInt;
Begin
  W := X2 - X1 + 1;
  Ofs := 0;
  If P >= W Then Ofs := P - W + 1;
  TxStrW(X1, Y, W, Copy(S, Ofs + 1, W), aWhite);
  If Act Then
  Begin
    TxCurOn := True; TxCurX := X1 + P - Ofs; TxCurY := Y;
  End;
End;

Function Prompt(Title : String; Var S : String) : Boolean;
Var X1, Ya, X2, Yb, P, Key : LongInt; R, Done : Boolean;
Begin
  P := Length(S);
  R := False; Done := False;
  Repeat
    Render;
    PopBox(MinI(TxW - 6, 66), 3, Title, X1, Ya, X2, Yb);
    DrawField(X1 + 1, X2 - 1, Ya + 1, S, P, True);
    PopBar('Confirmer : <entr'#130'e> | Annuler : <esc>');
    TxFlush;
    Key := KeyWait(-1);
    If Key = kEnter Then
    Begin
      R := True; Done := True;
    End
    Else If Key = kEsc Then Done := True
    Else If EditKey(S, P, Key) Then ;
  Until Done;
  TxCurOn := False;
  Prompt := R;
End;

{ boite du commit : resume et description (Tab change de champ) }
Function CommitBox(Title : String; Var Summ, Desc : String) : Boolean;
Var X1, Ya, X2, Yb, P1, P2, F, Key : LongInt; R, Done : Boolean;
Begin
  P1 := Length(Summ); P2 := Length(Desc); F := 0;
  R := False; Done := False;
  Repeat
    Render;
    PopBox(MinI(TxW - 6, 70), 7, Title, X1, Ya, X2, Yb);
    If F = 0 Then TxStr(X1 + 1, Ya + 1, 'R'#130'sum'#130, aGreen) Else TxStr(X1 + 1, Ya + 1, 'R'#130'sum'#130, aNorm);
    If F = 1 Then TxStr(X1 + 1, Ya + 3, 'Description', aGreen) Else TxStr(X1 + 1, Ya + 3, 'Description', aNorm);
    DrawField(X1 + 1, X2 - 1, Ya + 2, Summ, P1, F = 0);
    DrawField(X1 + 1, X2 - 1, Ya + 4, Desc, P2, F = 1);
    TxStr(X2 - 6, Yb, ' ' + IStr(Length(Summ)) + ' ', aDim);
    PopBar('Valider : <entr'#130'e> | Changer de champ : <tab> | Annuler : <esc>');
    TxFlush;
    Key := KeyWait(-1);
    If Key = kEnter Then
    Begin
      If TrimS(Summ) <> '' Then
      Begin
        R := True; Done := True;
      End;
    End
    Else If Key = kEsc Then Done := True
    Else If (Key = kTab) Or (Key = kShTab) Or (Key = kUp) Or (Key = kDown) Then F := 1 - F
    Else If F = 0 Then
    Begin
      If EditKey(Summ, P1, Key) Then ;
    End
    Else If EditKey(Desc, P2, Key) Then ;
  Until Done;
  TxCurOn := False;
  CommitBox := R;
End;

Procedure MnClear;
Begin
  MnN := 0;
End;

{ article de menu : touche (0 : aucune) et libelle }
Procedure MnAdd(Key : LongInt; S : String);
Begin
  If MnN < MaxMn Then
  Begin
    MnKey[MnN] := Key; MnText[MnN] := S;
    Inc(MnN);
  End;
End;

Function KeyName(K : LongInt) : String;
Var R : String;
Begin
  Case K Of
    0 : R := '';
    kEnter : R := '<entr'#130'e>';
    kEsc : R := '<esc>';
    kTab : R := '<tab>';
    kSpace : R := '<espace>';
    kUp : R := '<haut>';
    kDown : R := '<bas>';
    kLeft : R := '<gauche>';
    kRight : R := '<droite>';
    kPgUp : R := '<pgup>';
    kPgDn : R := '<pgdown>';
    kHome : R := '<d'#130'but>';
    kEnd : R := '<fin>';
    kShTab : R := '<maj+tab>';
    1..26 : R := '<c-' + Chr(K + 96) + '>';
  Else
    If K < 256 Then R := Chr(K) Else R := '?';
  End;
  KeyName := R;
End;

{ menu : rend l'indice choisi ou -1 }
Function Menu(Title : String) : LongInt;
Var X1, Ya, X2, Yb, W, H, K, Sel, Top, Key, Row, R, KW : LongInt; Done : Boolean;
Begin
  W := 20; KW := 0;
  For K := 0 To MnN - 1 Do
  Begin
    KW := MaxI(KW, Length(KeyName(MnKey[K])));
  End;
  For K := 0 To MnN - 1 Do W := MaxI(W, Length(MnText[K]) + KW + 6);
  W := MinI(W, TxW - 4);
  W := MaxI(W, Length(Title) + 6);
  Sel := 0; Top := 0; R := -1; Done := False;
  Repeat
    Render;
    H := MinI(MnN, TxH - 5) + 2;
    PopBox(W, H, Title, X1, Ya, X2, Yb);
    If Sel < Top Then Top := Sel;
    If Sel >= Top + H - 2 Then Top := Sel - (H - 3);
    For Row := 0 To H - 3 Do
    Begin
      K := Top + Row;
      If K < MnN Then
      Begin
        TxStr(X1 + 1, Ya + 1 + Row, PadR(KeyName(MnKey[K]), KW), aCyan);
        TxStrW(X1 + 2 + KW, Ya + 1 + Row, X2 - X1 - KW - 2, MnText[K], aNorm);
        If K = Sel Then TxAttrRow(X1 + 1, X2 - 1, Ya + 1 + Row, aSelBg);
      End;
    End;
    TxScroll(X2, Ya, Yb, MnN, Top, H - 2, aGreen);
    PopBar('Ex'#130'cuter : <entr'#130'e> | Fermer : <esc> | Choisir : haut/bas ou la touche');
    TxFlush;
    Key := KeyWait(-1);
    If Key = kEsc Then Done := True
    Else If Key = kEnter Then
    Begin
      R := Sel; Done := True;
    End
    Else If (Key = kUp) Or (Key = Ord('k')) Then
    Begin
      If Sel > 0 Then Dec(Sel) Else Sel := MnN - 1;
    End
    Else If (Key = kDown) Or (Key = Ord('j')) Then
    Begin
      If Sel < MnN - 1 Then Inc(Sel) Else Sel := 0;
    End
    Else If Key = kPgUp Then Sel := MaxI(0, Sel - (H - 2))
    Else If Key = kPgDn Then Sel := MinI(MnN - 1, Sel + (H - 2))
    Else If Key = kHome Then Sel := 0
    Else If Key = kEnd Then Sel := MnN - 1
    Else
      For K := 0 To MnN - 1 Do
        If (MnKey[K] = Key) And (Key <> 0) And Not Done Then
        Begin
          R := K; Done := True;
        End;
  Until Done;
  Menu := R;
End;

{ ==================================================================== }
{ Chargement, panneau principal                                         }
{ ==================================================================== }

Const
  rsFiles = 1; rsBranches = 2; rsCommits = 4; rsStash = 8; rsRemotes = 16; rsTags = 32; rsExtra = 64;
  rsAll = 127;

Procedure Refresh(Scope : LongInt);
Begin
  InfoMsg := '';
  { le statut donne la branche courante et l'avance : toujours }
  LoadStatus;
  If (Scope And (rsBranches Or rsCommits)) <> 0 Then LoadBranches;
  If (Scope And rsCommits) <> 0 Then
  Begin
    LoadCommits;
    LoadReflog;
  End;
  If (Scope And rsStash) <> 0 Then LoadStash;
  If (Scope And rsRemotes) <> 0 Then
  Begin
    LoadRemotes;
    If RemoteView <> '' Then LoadRemoteBranches(RemoteView);
  End;
  If (Scope And rsTags) <> 0 Then LoadTags;
  If (Scope And rsExtra) <> 0 Then
  Begin
    LoadWorktrees;
    LoadSubmodules;
  End;
  RebuildAll;
  MainKey := '';
  MainDirty := True;
End;

Procedure TxtCopy(Var S, D : TText);
Begin
  TxtClear(D);
  If S.Len > 0 Then
  Begin
    TxtNeed(D, S.Len);
    Move(S.P^[0], D.P^[0], S.Len);
    D.Len := S.Len;
  End;
  While D.LCap < S.N Do
  Begin
    D.N := D.LCap;
    TxtNewLine(D);
  End;
  If S.N > 0 Then Move(S.Off^[0], D.Off^[0], S.N * 4);
  D.N := S.N;
End;

Procedure StatusText;
Var W : LongInt;
Begin
  TxtClear(MainT);
  W := TxW - LW - 2;
  TxtAdd(MainT, '');
  If W >= 60 Then
  Begin
    TxtAdd(MainT, '  _____                  _                           _ _');
    TxtAdd(MainT, ' |__  /___ _ __ ___     | |    __ _ _____   _  __ _(_) |_');
    TxtAdd(MainT, '   / // _ \ ''__/ _ \    | |   / _` |_  / | | |/ _` | | __|');
    TxtAdd(MainT, '  / /|  __/ | | (_) |   | |__| (_| |/ /| |_| | (_| | | |_');
    TxtAdd(MainT, ' /____\___|_|  \___/    |_____\__,_/___|\__, |\__, |_|\__|');
    TxtAdd(MainT, '                                        |___/ |___/');
  End
  Else
  Begin
    TxtAdd(MainT, '  +----------------+');
    TxtAdd(MainT, '  |  Zero Lazygit  |');
    TxtAdd(MainT, '  +----------------+');
  End;
  TxtAdd(MainT, '');
  TxtAdd(MainT, ' ' + ZlName + ' ' + ZlVersion + ' - interface texte de git pour OS2-Zero');
  TxtAdd(MainT, ' R'#130'alisation propre dans l''esprit de lazygit (Jesse Duffield).');
  TxtAdd(MainT, '');
  TxtAdd(MainT, ' D'#130'p'#147't     : ' + RepoDir);
  If Detached Then TxtAdd(MainT, ' Branche   : (HEAD d'#130'tach'#130'e ' + HeadHash + ')')
  Else TxtAdd(MainT, ' Branche   : ' + CurBranch);
  If Upstream <> '' Then
    TxtAdd(MainT, ' Amont     : ' + Upstream + ' (' + IStr(Ahead) + ' en avance, ' + IStr(Behind) + ' en retard)')
  Else TxtAdd(MainT, ' Amont     : (aucun)');
  TxtAdd(MainT, ' Fichiers  : ' + IStr(FlN) + ' modifi'#130's, ' + IStr(BrN) + ' branches, ' + IStr(StN) + ' remises');
  TxtAdd(MainT, ' git       : ' + GitExe);
  If Rebasing Then TxtAdd(MainT, ' Rebase en cours : m pour continuer ou abandonner.');
  If Merging Then TxtAdd(MainT, ' Fusion en cours : m pour continuer ou abandonner.');
  TxtAdd(MainT, '');
  TxtAdd(MainT, ' Touches : 1-5 panneaux, <tab> suivant, ? raccourcis, x menu,');
  TxtAdd(MainT, '           p tirer, P pousser, f r'#130'cup'#130'rer, z annuler, q quitter.');
  TxtAdd(MainT, ' Entr'#130'e sur ce panneau : d'#130'p'#147'ts r'#130'cents.');
  MainTitle := 'Statut';
End;

{ fichier non suivi : son contenu en lignes ajoutees }
Procedure UntrackedText(P : String);
Var K : LongInt;
Begin
  TxtClear(MainT);
  If (P <> '') And ((P[Length(P)] = '/') Or (P[Length(P)] = '\')) Then
  Begin
    TxtAdd(MainT, 'Dossier non suivi : ' + P);
    TxtAdd(MainT, '<espace> l''indexe en entier, i l''ignore.');
    Exit;
  End;
  For K := 1 To Length(P) Do If P[K] = '/' Then P[K] := '\';
  If Not TxtLoad(GOut, RepoDir + '\' + P, 131072) Then
  Begin
    TxtAdd(MainT, 'Fichier illisible : ' + P);
    Exit;
  End;
  TxtAdd(MainT, 'Nouveau fichier (non suivi) : ' + P);
  For K := 0 To MinI(GOut.N, 2000) - 1 Do TxtAdd(MainT, '+' + TxtLine(GOut, K));
End;

{ que montre le panneau principal pour la selection courante ? }
Function MainWhat : String;
Var K, I : LongInt; R : String;
Begin
  K := CurKind;
  I := Cur(Focus);
  R := IStr(K) + ':' + IStr(I) + ':';
  If I >= 0 Then
    Case K Of
      lkFiles : R := R + Fl[I].XY + Fl[I].Path;
      lkBranches : R := R + Br[I].Name;
      lkRemotes : R := R + Rm[I].Name;
      lkRemoteBr : R := R + Rb[I].Name;
      lkTags : R := R + Tg[I].Name;
      lkCommits : R := R + Cm[I].Hash;
      lkReflog : R := R + Rl[I].Hash;
      lkCFiles, lkSFiles : R := R + CfRef + Cf[I].Path;
      lkStash : R := R + St[I].Name;
    End;
  MainWhat := R;
End;

Procedure UpdateMain;
Var K, I : LongInt; W, P : String;
Begin
  MainDirty := False;
  If StgOn Then Exit;
  W := MainWhat;
  If W = MainKey Then Exit;
  MainKey := W;
  TxtClear(MainT); TxtClear(Main2T);
  MainTop := 0; Main2Top := 0;
  MainTitle := ''; Main2Title := '';
  K := CurKind;
  I := Cur(Focus);
  Case K Of
    lkStatus : StatusText;
    lkFiles :
      If I >= 0 Then
      Begin
        P := QArg(Fl[I].Path);
        If Fl[I].XY = '??' Then
        Begin
          UntrackedText(Fl[I].Path);
          MainTitle := 'Modifications non index'#130'es';
        End
        Else
        Begin
          If Fl[I].XY[2] <> ' ' Then
          Begin
            Dummy := Git('diff -- ' + P, '');
            TxtCopy(GOut, MainT);
            MainTitle := 'Modifications non index'#130'es';
          End;
          If Fl[I].XY[1] <> ' ' Then
          Begin
            If Fl[I].Orig <> '' Then Dummy := Git('diff --cached -M -- ' + QArg(Fl[I].Orig) + ' ' + P, '')
            Else Dummy := Git('diff --cached -- ' + P, '');
            If MainT.N > 0 Then
            Begin
              TxtCopy(GOut, Main2T);
              Main2Title := 'Modifications index'#130'es';
            End
            Else
            Begin
              TxtCopy(GOut, MainT);
              MainTitle := 'Modifications index'#130'es';
            End;
          End;
        End;
      End
      Else
      Begin
        TxtAdd(MainT, 'Aucune modification dans le dossier de travail.');
        MainTitle := 'Modifications non index'#130'es';
      End;
    lkWorktrees :
      Begin
        Dummy := Git('worktree list', '');
        TxtCopy(GOut, MainT);
        MainTitle := 'Arbres de travail';
      End;
    lkSubmods :
      Begin
        If SmN = 0 Then TxtAdd(MainT, 'Aucun sous-module (.gitmodules absent).')
        Else
        Begin
          Dummy := Git('submodule status', '');
          TxtCopy(GOut, MainT);
        End;
        MainTitle := 'Sous-modules';
      End;
    lkBranches, lkRemoteBr :
      If I >= 0 Then
      Begin
        If K = lkBranches Then P := Br[I].Name Else P := Rb[I].Name;
        Dummy := Git('log --graph --oneline --decorate -n 120 ' + P, '');
        TxtCopy(GOut, MainT);
        MainTitle := 'Journal';
      End;
    lkRemotes :
      If I >= 0 Then
      Begin
        TxtAdd(MainT, 'Distant : ' + Rm[I].Name);
        TxtAdd(MainT, 'Adresse : ' + Rm[I].Url);
        TxtAdd(MainT, '');
        TxtAdd(MainT, '<entr'#130'e> : ses branches, f : r'#130'cup'#130'rer (fetch), e : changer l''adresse.');
        MainTitle := 'Distant';
      End
      Else
      Begin
        TxtAdd(MainT, 'Aucun distant. n : ajouter un distant (git remote add).');
        MainTitle := 'Distant';
      End;
    lkTags :
      If I >= 0 Then
      Begin
        Dummy := Git('show --stat ' + Tg[I].Name, '');
        TxtCopy(GOut, MainT);
        MainTitle := #144'tiquette';
      End;
    lkCommits, lkReflog :
      If I >= 0 Then
      Begin
        If K = lkCommits Then P := Cm[I].Hash Else P := Rl[I].Hash;
        Dummy := Git('show --stat -p ' + P, '');
        TxtCopy(GOut, MainT);
        MainTitle := 'Commit ' + P;
      End;
    lkCFiles, lkSFiles :
      If I >= 0 Then
      Begin
        If K = lkSFiles Then Dummy := Git('diff ' + CfRef + '^1 ' + CfRef + ' -- ' + QArg(Cf[I].Path), '')
        Else Dummy := Git('show --format= ' + CfRef + ' -- ' + QArg(Cf[I].Path), '');
        TxtCopy(GOut, MainT);
        MainTitle := Cf[I].Path;
      End;
    lkStash :
      If I >= 0 Then
      Begin
        Dummy := Git('stash show -p ' + St[I].Name, '');
        TxtCopy(GOut, MainT);
        MainTitle := 'Remise ' + St[I].Name;
      End;
  End;
  If MainTitle = '' Then MainTitle := 'Principal';
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure SelChanged;
Begin
  MainDirty := True;
End;

{ commande git d'une action ; erreur affichee ; Scope : a rafraichir }
Function Act(Args, Title : String; Scope : LongInt) : Boolean;
Var R : Boolean;
Begin
  InfoMsg := Title + '...';
  Render; TxFlush;
  R := Git(Args, Title) = 0;
  If Not R Then
  Begin
    If NeedCreds And Confirm('Identifiants', 'git demande un nom d''utilisateur et un mot de passe. Relancer la commande ' +
                             #133' l'''#130'cran pour les taper ?') Then R := GitScreen(Args, Title) = 0
    Else If Not NeedCreds Then GitErr('git ' + Args);
  End;
  InfoMsg := '';
  If Scope <> 0 Then Refresh(Scope);
  Act := R;
End;

{ nom du distant par defaut (origin, sinon le premier) }
Function DefRemote : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 0 To RmN - 1 Do If Rm[K].Name = 'origin' Then R := 'origin';
  If (R = '') And (RmN > 0) Then R := Rm[0].Name;
  DefRemote := R;
End;

Function HasStaged : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := False;
  For K := 0 To FlN - 1 Do
    If (Fl[K].XY[1] <> ' ') And (Fl[K].XY[1] <> '?') Then R := True;
  HasStaged := R;
End;

Function HasUnstaged : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := False;
  For K := 0 To FlN - 1 Do
    If (Fl[K].XY[2] <> ' ') Then R := True;
  HasUnstaged := R;
End;

{ --- fichiers --- }

Procedure FileToggle;
Var I : LongInt; P : String;
Begin
  I := Cur(pnFiles);
  If I < 0 Then Exit;
  P := QArg(Fl[I].Path);
  If (Fl[I].XY[1] <> ' ') And (Fl[I].XY[1] <> '?') And (Fl[I].XY[2] = ' ') Then
  Begin
    If NoCommits Then Dummy := Ord(Act('rm --cached -q -- ' + P, 'D'#130'sindexer le fichier', rsFiles))
    Else Dummy := Ord(Act('reset -q -- ' + P, 'D'#130'sindexer le fichier', rsFiles));
  End
  Else Dummy := Ord(Act('add -A -- ' + P, 'Indexer le fichier', rsFiles));
End;

Procedure FileStageAll;
Var K : LongInt; Un : Boolean;
Begin
  Un := False;
  For K := 0 To FlN - 1 Do If Fl[K].XY[2] <> ' ' Then Un := True;
  If FlN = 0 Then Exit;
  If Un Then Dummy := Ord(Act('add -A', 'Indexer tous les fichiers', rsFiles))
  Else If NoCommits Then Dummy := Ord(Act('rm --cached -r -q .', 'D'#130'sindexer tous les fichiers', rsFiles))
  Else Dummy := Ord(Act('reset -q', 'D'#130'sindexer tous les fichiers', rsFiles));
End;

Procedure DoCommit;
Var Su, De : String;
Begin
  If Not HasStaged Then
  Begin
    If FlN = 0 Then
    Begin
      MsgBox('Commit', 'Rien '#133' valider : aucune modification.');
      Exit;
    End;
    If Not Confirm('Aucun fichier index'#130, 'Aucun fichier n''est index'#130'. Indexer tous les fichiers et valider ?') Then Exit;
    If Not Act('add -A', 'Indexer tous les fichiers', rsFiles) Then Exit;
  End;
  Su := ''; De := '';
  If Not CommitBox('R'#130'sum'#130' du commit', Su, De) Then Exit;
  If Not WriteMsg(Su, De) Then
  Begin
    MsgBox('Erreur', 'Impossible d'''#130'crire ' + MsgName);
    Exit;
  End;
  Dummy := Ord(Act('commit -F ' + QArg(MsgName), 'Valider', rsFiles Or rsCommits));
End;

Procedure DoAmendHead;
Begin
  If NoCommits Then Exit;
  If Not Confirm('Amender le dernier commit', 'Ajouter les modifications index'#130'es au dernier commit (' + HeadHash +
                 ') ? Le message est gard'#130'.') Then Exit;
  Dummy := Ord(Act('commit --amend --no-edit', 'Amender le dernier commit', rsFiles Or rsCommits));
End;

Procedure FileDiscard;
Var I, R : LongInt; P : String;
Begin
  I := Cur(pnFiles);
  If I < 0 Then Exit;
  P := QArg(Fl[I].Path);
  If Fl[I].XY = '??' Then
  Begin
    If Confirm('Supprimer le fichier', 'Supprimer le fichier non suivi ' + Fl[I].Path + ' ? Cette op'#130'ration est d'#130'finitive.') Then
      Dummy := Ord(Act('clean -f -d -- ' + P, 'Supprimer le fichier non suivi', rsFiles));
    Exit;
  End;
  MnClear;
  MnAdd(Ord('x'), 'Abandonner toutes les modifications du fichier');
  If (Fl[I].XY[1] <> ' ') And (Fl[I].XY[2] <> ' ') Then MnAdd(Ord('u'), 'Abandonner les modifications non index'#130'es');
  R := Menu('Abandonner : ' + Fl[I].Path);
  If R < 0 Then Exit;
  If MnKey[R] = Ord('u') Then
  Begin
    Dummy := Ord(Act('checkout -- ' + P, 'Abandonner les modifications non index'#130'es', rsFiles));
    Exit;
  End;
  If Not Confirm('Abandonner', 'Abandonner toutes les modifications de ' + Fl[I].Path + ' ?') Then Exit;
  If Fl[I].XY[1] = 'A' Then Dummy := Ord(Act('rm -f -q -- ' + P, 'Abandonner le nouveau fichier', rsFiles))
  Else If Fl[I].Orig <> '' Then
  Begin
    If Act('reset -q -- ' + QArg(Fl[I].Orig) + ' ' + P, 'Abandonner le renommage', 0) Then
      Dummy := Ord(Act('checkout -- ' + QArg(Fl[I].Orig), 'Abandonner le renommage', rsFiles));
  End
  Else Dummy := Ord(Act('checkout HEAD -- ' + P, 'Abandonner les modifications', rsFiles));
End;

Procedure FileResetMenu;
Var R : LongInt;
Begin
  MnClear;
  MnAdd(Ord('x'), 'Tout effacer : git reset --hard puis git clean -fd');
  MnAdd(Ord('u'), 'Abandonner les modifications non index'#130'es (git checkout -- .)');
  MnAdd(Ord('c'), 'Supprimer les fichiers non suivis (git clean -fd)');
  MnAdd(Ord('S'), 'Remise '#133' z'#130'ro douce (git reset --soft HEAD)');
  MnAdd(Ord('m'), 'Remise '#133' z'#130'ro mixte : tout d'#130'sindexer (git reset --mixed HEAD)');
  MnAdd(Ord('h'), 'Remise '#133' z'#130'ro forte (git reset --hard HEAD)');
  R := Menu('Remettre '#133' z'#130'ro');
  If R < 0 Then Exit;
  Case Chr(MnKey[R]) Of
    'x' :
      If Confirm('Tout effacer', 'Abandonner toutes les modifications et supprimer les fichiers non suivis ?') Then
        If Act('reset --hard HEAD', 'Tout effacer', 0) Then Dummy := Ord(Act('clean -f -d', 'Tout effacer', rsFiles));
    'u' : If Confirm('Abandonner', 'Abandonner toutes les modifications non index'#130'es ?') Then
            Dummy := Ord(Act('checkout -- .', 'Abandonner les modifications non index'#130'es', rsFiles));
    'c' : If Confirm('Supprimer', 'Supprimer tous les fichiers non suivis ?') Then
            Dummy := Ord(Act('clean -f -d', 'Supprimer les fichiers non suivis', rsFiles));
    'S' : Dummy := Ord(Act('reset --soft HEAD', 'Remise '#133' z'#130'ro douce', rsFiles));
    'm' : Dummy := Ord(Act('reset --mixed -q HEAD', 'Remise '#133' z'#130'ro mixte', rsFiles));
    'h' : If Confirm('Remise '#133' z'#130'ro forte', 'Abandonner toutes les modifications des fichiers suivis ?') Then
            Dummy := Ord(Act('reset --hard HEAD', 'Remise '#133' z'#130'ro forte', rsFiles));
  End;
End;

Procedure DoStash(Opt, Title : String);
Var M : String;
Begin
  If FlN = 0 Then
  Begin
    MsgBox('Remise', 'Rien '#133' remiser : aucune modification.');
    Exit;
  End;
  M := '';
  If Not Prompt('Description de la remise', M) Then Exit;
  If M <> '' Then Opt := Opt + ' -m ' + QArg(M);
  Dummy := Ord(Act('stash push' + Opt, Title, rsFiles Or rsStash));
End;

Procedure StashMenu;
Var R : LongInt;
Begin
  MnClear;
  MnAdd(Ord('a'), 'Remiser toutes les modifications');
  MnAdd(Ord('U'), 'Remiser tout, fichiers non suivis compris (-u)');
  MnAdd(Ord('i'), 'Remiser en gardant l''index (--keep-index)');
  R := Menu('Options de remise');
  If R < 0 Then Exit;
  Case Chr(MnKey[R]) Of
    'a' : DoStash('', 'Remiser toutes les modifications');
    'U' : DoStash(' -u', 'Remiser tout (fichiers non suivis compris)');
    'i' : DoStash(' --keep-index', 'Remiser les modifications non index'#130'es');
  End;
End;

Function FAppendLine(Name, S : String) : Boolean;
Var H, A, Sz : LongInt; R : Boolean; B : Array[0..0] Of Byte;
    T : TText; K : LongInt;
Begin
  { relire, ajouter, recrire (DosOpen sans ajout en fin de fichier) }
  TxtInit(T);
  If TxtLoad(T, Name, 0) Then ;
  R := FCreate(Name, H);
  If R Then
  Begin
    For K := 0 To T.N - 1 Do FPut(H, TxtLine(T, K) + #10);
    FPut(H, S + #10);
    FClose(H);
  End;
  A := 0; Sz := 0; B[0] := 0;
  FAppendLine := R;
End;

Procedure FileIgnore;
Var I, R : LongInt; P, F : String;
Begin
  I := Cur(pnFiles);
  If I < 0 Then Exit;
  P := Fl[I].Path;
  MnClear;
  MnAdd(Ord('i'), 'Ajouter '#133' .gitignore');
  MnAdd(Ord('e'), 'Ajouter '#133' .git\info\exclude');
  R := Menu('Ignorer ' + P);
  If R < 0 Then Exit;
  If MnKey[R] = Ord('i') Then F := RepoDir + '\.gitignore'
  Else
  Begin
    Dummy := DosCreateDir(Z(RepoDir + '\.git\info'), 0);
    F := RepoDir + '\.git\info\exclude';
  End;
  LogAdd('Ignorer le fichier', aYellow);
  LogAdd('  echo /' + P + ' >> ' + BaseName(F), aCyan);
  If Not FAppendLine(F, '/' + P) Then MsgBox('Erreur', 'Impossible d'''#130'crire ' + F);
  Refresh(rsFiles);
End;

Procedure FileEdit;
Var I : LongInt; E, P : String; Res : Array[0..1] Of LongInt;
Begin
  I := Cur(pnFiles);
  If I < 0 Then Exit;
  P := Fl[I].Path;
  For I := 1 To Length(P) Do If P[I] = '/' Then P[I] := '\';
  E := EnvStr('EDITOR');
  If (E = '') And TxAnsi Then
  Begin
    MsgBox('Editer', 'Dans un terminal, d'#130'finissez la variable EDITOR (un '#130'diteur qui '#130'crit sur la sortie standard).');
    Exit;
  End;
  If E = '' Then E := 'C:\EDIT.EXE';
  LogAdd('Editer le fichier', aYellow);
  LogAdd('  ' + E + ' ' + P, aCyan);
  SetArgs(E, QArg(RepoDir + '\' + P));
  TxIntensity(False);
  Res[0] := 0; Res[1] := 0;
  If DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(E)) <> 0 Then
    MsgBox('Erreur', 'Impossible de lancer ' + E);
  TxIntensity(True);
  TxInvalidate;
  Refresh(rsFiles);
End;

{ --- vue d'indexation (blocs et lignes) --- }

Function StgText : LongInt;
Begin
  StgText := StgSide;
End;

{ ligne I du texte de la vue active }
Function StgLine(I : LongInt) : String;
Var R : String;
Begin
  If StgSide = 0 Then R := TxtLine(MainT, I) Else R := TxtLine(Main2T, I);
  StgLine := R;
End;

Function StgCount : LongInt;
Var R : LongInt;
Begin
  If StgSide = 0 Then R := MainT.N Else R := Main2T.N;
  StgCount := R;
End;

Function IsChange(S : String) : Boolean;
Begin
  IsChange := ((Copy(S, 1, 1) = '+') And (Copy(S, 1, 3) <> '+++')) Or ((Copy(S, 1, 1) = '-') And (Copy(S, 1, 3) <> '---'));
End;

{ debut du bloc (@@) qui contient la ligne I (-1 : aucun) }
Function HunkStart(I : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := I;
  While (R >= 0) And Not StartsWith(StgLine(R), '@@') Do Dec(R);
  HunkStart := R;
End;

{ derniere ligne du bloc qui commence en H }
Function HunkEnd(H : LongInt) : LongInt;
Var R, N : LongInt;
Begin
  N := StgCount;
  R := H + 1;
  While (R < N) And Not StartsWith(StgLine(R), '@@') And Not StartsWith(StgLine(R), 'diff ') Do Inc(R);
  HunkEnd := R - 1;
End;

Procedure StgSelRange(Var A, B : LongInt);
Var H : LongInt;
Begin
  A := StgCur; B := StgCur;
  If StgCur < 0 Then
  Begin
    A := -1; B := -1; Exit;
  End;
  If Not StgLines Then
  Begin
    H := HunkStart(StgCur);
    If H >= 0 Then
    Begin
      A := H; B := HunkEnd(H);
    End;
  End
  Else If StgRange Then
  Begin
    A := MinI(StgAnchor, StgCur); B := MaxI(StgAnchor, StgCur);
  End;
End;

{ premiere ligne modifiee a partir de I dans le sens D }
Function StgNext(I, D : LongInt) : LongInt;
Var R, N : LongInt;
Begin
  N := StgCount;
  R := I;
  While (R >= 0) And (R < N) And Not IsChange(StgLine(R)) Do R := R + D;
  If (R < 0) Or (R >= N) Then R := -1;
  StgNext := R;
End;

Procedure StgEnsure;
Var H, Vis : LongInt;
Begin
  H := (MainY2 Div 2) - 1;
  Vis := MaxI(1, H);
  If StgSide = 0 Then
  Begin
    If StgCur < MainTop Then MainTop := MaxI(0, StgCur - 2);
    If StgCur >= MainTop + Vis Then MainTop := StgCur - Vis + 2;
  End
  Else
  Begin
    If StgCur < Main2Top Then Main2Top := MaxI(0, StgCur - 2);
    If StgCur >= Main2Top + Vis Then Main2Top := StgCur - Vis + 2;
  End;
End;

{ recharge les deux diffs du fichier de la vue d'indexation }
Procedure StgLoad;
Var P : String;
Begin
  P := QArg(StgPath);
  Dummy := Git('diff -- ' + P, '');
  TxtCopy(GOut, MainT);
  Dummy := Git('diff --cached -- ' + P, '');
  TxtCopy(GOut, Main2T);
  MainTitle := 'Modifications non index'#130'es';
  Main2Title := 'Modifications index'#130'es';
  If (StgSide = 0) And (MainT.N = 0) And (Main2T.N > 0) Then StgSide := 1;
  If (StgSide = 1) And (Main2T.N = 0) And (MainT.N > 0) Then StgSide := 0;
  If StgCur >= StgCount Then StgCur := StgCount - 1;
  If StgCur < 0 Then StgCur := 0;
  If Not IsChange(StgLine(StgCur)) Then
  Begin
    StgCur := StgNext(StgCur, 1);
    If StgCur < 0 Then StgCur := StgNext(StgCount - 1, -1);
  End;
  StgRange := False;
  StgEnsure;
End;

Procedure StgOpen;
Var I : LongInt;
Begin
  I := Cur(pnFiles);
  If I < 0 Then Exit;
  If Fl[I].XY = '??' Then
  Begin
    MsgBox('Indexation', 'Fichier non suivi : <espace> l''indexe en entier.');
    Exit;
  End;
  StgPath := Fl[I].Path;
  StgOn := True; StgLines := True; StgSide := 0; StgCur := 0;
  If Fl[I].XY[2] = ' ' Then StgSide := 1;
  MainTop := 0; Main2Top := 0;
  StgLoad;
End;

Procedure StgClose;
Begin
  StgOn := False;
  MainKey := '';
  Refresh(rsFiles);
End;

{ correctif des lignes [A, B] du bloc ; Rev : sens inverse (desindexer,
  abandonner), comme git add -p }
Function StgPatch(A, B : LongInt; Rev : Boolean) : Boolean;
Var H, E, K, Os, Ns, Oc, Nc, Hd : LongInt; S, C, Hh : String; Ok : Boolean; Body : TText; F : LongInt;
Begin
  StgPatch := False;
  H := HunkStart(A);
  If H < 0 Then Exit;
  E := HunkEnd(H);
  If B > E Then B := E;
  { en-tete du fichier : de "diff --git" au premier @@ }
  Hd := H;
  While (Hd > 0) And Not StartsWith(StgLine(Hd), 'diff ') Do Dec(Hd);
  { @@ -a,b +c,d @@ }
  Hh := StgLine(H);
  Os := NumAfter(Hh, '-');
  Ns := NumAfter(Hh, '+');
  TxtInit(Body);
  Oc := 0; Nc := 0;
  Ok := False;
  For K := H + 1 To E Do
  Begin
    S := StgLine(K);
    C := Copy(S, 1, 1);
    If (C = ' ') Or (S = '') Then
    Begin
      TxtAdd(Body, ' ' + Copy(S, 2, 255)); Inc(Oc); Inc(Nc);
    End
    Else If C = '\' Then TxtAdd(Body, S)
    Else If (K >= A) And (K <= B) Then
    Begin
      TxtAdd(Body, S);
      If C = '+' Then Inc(Nc) Else Inc(Oc);
      Ok := True;
    End
    Else If C = '+' Then
    Begin
      If Rev Then
      Begin
        TxtAdd(Body, ' ' + Copy(S, 2, 255)); Inc(Oc); Inc(Nc);
      End;
    End
    Else If C = '-' Then
    Begin
      If Not Rev Then
      Begin
        TxtAdd(Body, ' ' + Copy(S, 2, 255)); Inc(Oc); Inc(Nc);
      End;
    End;
  End;
  If Not Ok Then Exit;
  If Not FCreate(PatchName, F) Then Exit;
  For K := Hd To H - 1 Do FPut(F, ToUtf8(StgLine(K)) + #10);
  If Rev Then FPut(F, '@@ -' + IStr(Os) + ',' + IStr(Oc) + ' +' + IStr(Ns) + ',' + IStr(Nc) + ' @@' + #10)
  Else FPut(F, '@@ -' + IStr(Os) + ',' + IStr(Oc) + ' +' + IStr(Os) + ',' + IStr(Nc) + ' @@' + #10);
  For K := 0 To Body.N - 1 Do FPut(F, ToUtf8(TxtLine(Body, K)) + #10);
  FClose(F);
  StgPatch := True;
End;

Procedure StgToggle;
Var A, B : LongInt; Ok : Boolean;
Begin
  StgSelRange(A, B);
  If A < 0 Then Exit;
  If StgSide = 0 Then
  Begin
    If Not StgPatch(A, B, False) Then Exit;
    Ok := Act('apply --cached ' + QArg(PatchName), 'Indexer les lignes', 0);
  End
  Else
  Begin
    If Not StgPatch(A, B, True) Then Exit;
    Ok := Act('apply --cached -R ' + QArg(PatchName), 'D'#130'sindexer les lignes', 0);
  End;
  StgLoad;
  If (MainT.N = 0) And (Main2T.N = 0) Then StgClose
  Else Refresh(rsFiles);
End;

Procedure StgDiscard;
Var A, B : LongInt;
Begin
  If StgSide <> 0 Then
  Begin
    MsgBox('Abandonner', 'Seules les modifications non index'#130'es peuvent '#136'tre abandonn'#130'es ici.');
    Exit;
  End;
  StgSelRange(A, B);
  If A < 0 Then Exit;
  If Not Confirm('Abandonner', 'Abandonner la s'#130'lection (lignes non index'#130'es) ?') Then Exit;
  If Not StgPatch(A, B, True) Then Exit;
  Dummy := Ord(Act('apply -R ' + QArg(PatchName), 'Abandonner les lignes', 0));
  StgLoad;
  If (MainT.N = 0) And (Main2T.N = 0) Then StgClose
  Else Refresh(rsFiles);
End;

Procedure StgKey(Key : LongInt);
Var N, H : LongInt;
Begin
  Case Key Of
    kEsc, Ord('q') : StgClose;
    kUp, Ord('k') :
      Begin
        If StgLines Then N := StgNext(StgCur - 1, -1)
        Else
        Begin
          H := HunkStart(StgCur);
          N := StgNext(H - 1, -1);
          If N >= 0 Then N := StgNext(HunkStart(N) + 1, 1);
        End;
        If N >= 0 Then StgCur := N;
        If Not StgRange Then StgAnchor := StgCur;
      End;
    kDown, Ord('j') :
      Begin
        If StgLines Then N := StgNext(StgCur + 1, 1)
        Else N := StgNext(HunkEnd(HunkStart(StgCur)) + 1, 1);
        If N >= 0 Then StgCur := N;
        If Not StgRange Then StgAnchor := StgCur;
      End;
    kLeft, Ord('h') :
      Begin
        H := HunkStart(StgCur);
        N := StgNext(H - 1, -1);
        If N >= 0 Then StgCur := StgNext(HunkStart(N) + 1, 1);
      End;
    kRight, Ord('l') :
      Begin
        N := StgNext(HunkEnd(HunkStart(StgCur)) + 1, 1);
        If N >= 0 Then StgCur := N;
      End;
    Ord('a') : StgLines := Not StgLines;
    Ord('v') :
      Begin
        StgRange := Not StgRange; StgAnchor := StgCur; StgLines := True;
      End;
    kSpace : StgToggle;
    Ord('d') : StgDiscard;
    kTab, kShTab :
      Begin
        If (StgSide = 0) And (Main2T.N > 0) Then StgSide := 1
        Else If (StgSide = 1) And (MainT.N > 0) Then StgSide := 0;
        StgCur := 0; StgRange := False;
        StgCur := StgNext(0, 1);
      End;
    kPgUp : If StgSide = 0 Then MainTop := MaxI(0, MainTop - 10) Else Main2Top := MaxI(0, Main2Top - 10);
    kPgDn : If StgSide = 0 Then MainTop := MainTop + 10 Else Main2Top := Main2Top + 10;
  End;
  If StgOn Then StgEnsure;
End;

{ --- branches --- }

Function CheckoutRef(R, Title : String) : Boolean;
Var Ok : Boolean;
Begin
  InfoMsg := Title + '...';
  Render; TxFlush;
  Ok := Git('checkout ' + R, Title) = 0;
  If Not Ok Then
  Begin
    If OutHas('would be overwritten') Or OutHas('Please commit your changes') Then
    Begin
      If Confirm('Modifications locales', 'Des modifications locales emp'#136'chent l''extraction. Les remiser, extraire ' + R +
                 ' puis les r'#130'appliquer (stash, checkout, stash pop) ?') Then
      Begin
        If Act('stash push -m ' + QArg('Zero Lazygit : extraction de ' + R), 'Remiser avant l''extraction', 0) Then
          If Act('checkout ' + R, Title, 0) Then Ok := Act('stash pop', 'R'#130'appliquer la remise', 0);
      End;
    End
    Else GitErr('git checkout ' + R);
  End;
  InfoMsg := '';
  RemoteView := '';
  { comme lazygit : la branche extraite (en tete de liste) est choisie }
  If Ok Then
  Begin
    PSel[pnBranches] := 0; PTop[pnBranches] := 0;
  End;
  Refresh(rsAll);
  CheckoutRef := Ok;
End;

Procedure NewBranch(From : String);
Var N : String; K : LongInt;
Begin
  N := '';
  If Not Prompt('Nouvelle branche depuis ' + From, N) Then Exit;
  N := TrimS(N);
  If N = '' Then Exit;
  For K := 1 To Length(N) Do If N[K] = ' ' Then N[K] := '-';
  Dummy := Ord(Act('checkout -b ' + N + ' ' + From, 'Cr'#130'er la branche ' + N, rsAll));
End;

Procedure ResetMenuTo(R : String);
Var K : LongInt;
Begin
  MnClear;
  MnAdd(Ord('s'), 'Douce (soft) : garder l''index et les fichiers');
  MnAdd(Ord('m'), 'Mixte (mixed) : garder les fichiers, vider l''index');
  MnAdd(Ord('h'), 'Forte (hard) : abandonner toutes les modifications');
  K := Menu('Remettre '#133' z'#130'ro sur ' + R);
  If K < 0 Then Exit;
  Case Chr(MnKey[K]) Of
    's' : Dummy := Ord(Act('reset --soft ' + R, 'Remise '#133' z'#130'ro douce sur ' + R, rsAll));
    'm' : Dummy := Ord(Act('reset --mixed -q ' + R, 'Remise '#133' z'#130'ro mixte sur ' + R, rsAll));
    'h' : If Confirm('Remise '#133' z'#130'ro forte', 'Abandonner toutes les modifications et remettre la branche sur ' + R + ' ?') Then
            Dummy := Ord(Act('reset --hard ' + R, 'Remise '#133' z'#130'ro forte sur ' + R, rsAll));
  End;
End;

Procedure BranchDelete;
Var I, K : LongInt; N, Rem, B : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  N := Br[I].Name;
  MnClear;
  MnAdd(Ord('c'), 'Supprimer la branche locale ' + N);
  If Br[I].Up <> '' Then MnAdd(Ord('r'), 'Supprimer la branche distante ' + Br[I].Up);
  K := Menu('Supprimer');
  If K < 0 Then Exit;
  If MnKey[K] = Ord('c') Then
  Begin
    If N = CurBranch Then
    Begin
      MsgBox('Supprimer', 'Impossible de supprimer la branche courante : extrayez-en une autre d''abord.');
      Exit;
    End;
    If Not Confirm('Supprimer la branche', 'Supprimer la branche locale ' + N + ' ?') Then Exit;
    If Git('branch -d ' + N, 'Supprimer la branche ' + N) <> 0 Then
    Begin
      If OutHas('not fully merged') Then
      Begin
        If Confirm('Branche non fusionn'#130'e', 'La branche ' + N + ' n''est pas fusionn'#130'e. La supprimer quand m'#136'me (git branch -D) ?') Then
          Dummy := Ord(Act('branch -D ' + N, 'Forcer la suppression de ' + N, 0));
      End
      Else GitErr('git branch -d ' + N);
    End;
  End
  Else
  Begin
    B := Br[I].Up;
    Rem := Copy(B, 1, Pos('/', B) - 1);
    B := Copy(B, Pos('/', B) + 1, 255);
    If Confirm('Supprimer la branche distante', 'Supprimer ' + B + ' sur le distant ' + Rem + ' ?') Then
      Dummy := Ord(Act('push ' + Rem + ' --delete ' + B, 'Supprimer la branche distante ' + Br[I].Up, 0));
  End;
  Refresh(rsAll);
End;

Procedure MergeInto(N : String);
Begin
  If Not Confirm('Fusionner', 'Fusionner ' + N + ' dans ' + CurBranch + ' ?') Then Exit;
  If Not Act('merge --no-edit ' + N, 'Fusionner ' + N, rsAll) Then
    If Merging Then MsgBox('Conflits', 'Conflits de fusion : r'#130'solvez-les, indexez les fichiers (espace) puis m -> continuer.');
End;

Procedure RebaseOnto(N : String);
Begin
  If Not Confirm('Rebaser', 'Rebaser ' + CurBranch + ' sur ' + N + ' ?') Then Exit;
  If Not Act('rebase ' + N, 'Rebaser sur ' + N, rsAll) Then
    If Rebasing Then MsgBox('Conflits', 'Conflits pendant le rebase : r'#130'solvez-les, indexez puis m -> continuer.');
End;

Procedure BranchRename;
Var I : LongInt; N : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  N := Br[I].Name;
  If Not Prompt('Renommer la branche ' + Br[I].Name, N) Then Exit;
  N := TrimS(N);
  If (N = '') Or (N = Br[I].Name) Then Exit;
  Dummy := Ord(Act('branch -m ' + Br[I].Name + ' ' + N, 'Renommer la branche', rsAll));
End;

Procedure BranchUpstream;
Var I, K : LongInt; U : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  MnClear;
  MnAdd(Ord('s'), 'D'#130'finir l''amont de ' + Br[I].Name);
  If Br[I].Up <> '' Then MnAdd(Ord('d'), 'Retirer l''amont (' + Br[I].Up + ')');
  K := Menu('Amont');
  If K < 0 Then Exit;
  If MnKey[K] = Ord('s') Then
  Begin
    U := Br[I].Up;
    If (U = '') And (DefRemote <> '') Then U := DefRemote + '/' + Br[I].Name;
    If Not Prompt('Amont de ' + Br[I].Name + ' (distant/branche)', U) Then Exit;
    Dummy := Ord(Act('branch --set-upstream-to=' + U + ' ' + Br[I].Name, 'D'#130'finir l''amont', rsAll));
  End
  Else Dummy := Ord(Act('branch --unset-upstream ' + Br[I].Name, 'Retirer l''amont', rsAll));
End;

Procedure BranchFastForward;
Var I : LongInt; N, U : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  N := Br[I].Name; U := Br[I].Up;
  If U = '' Then
  Begin
    MsgBox('Avance rapide', 'La branche ' + N + ' n''a pas d''amont (u : d'#130'finir l''amont).');
    Exit;
  End;
  If N = CurBranch Then Dummy := Ord(Act('merge --ff-only ' + U, 'Avance rapide de ' + N, rsAll))
  Else If Git('merge-base --is-ancestor ' + N + ' ' + U, '') = 0 Then
    Dummy := Ord(Act('update-ref refs/heads/' + N + ' ' + U, 'Avance rapide de ' + N, rsAll))
  Else MsgBox('Avance rapide', N + ' ne peut pas avancer jusqu'''#133' ' + U + ' (branches divergentes).');
End;

{ --- distants --- }

Procedure RemoteAdd;
Var N, U : String;
Begin
  N := '';
  If Not Prompt('Nom du nouveau distant', N) Then Exit;
  N := TrimS(N);
  If N = '' Then Exit;
  U := '';
  If Not Prompt('Adresse du distant ' + N, U) Then Exit;
  Dummy := Ord(Act('remote add ' + N + ' ' + QArg(TrimS(U)), 'Ajouter le distant ' + N, rsRemotes Or rsBranches));
End;

Procedure RemoteRemove;
Var I : LongInt;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  If Confirm('Supprimer le distant', 'Supprimer le distant ' + Rm[I].Name + ' ?') Then
    Dummy := Ord(Act('remote remove ' + Rm[I].Name, 'Supprimer le distant', rsRemotes Or rsBranches));
End;

Procedure RemoteSetUrl;
Var I : LongInt; U : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  U := Rm[I].Url;
  If Not Prompt('Adresse du distant ' + Rm[I].Name, U) Then Exit;
  Dummy := Ord(Act('remote set-url ' + Rm[I].Name + ' ' + QArg(TrimS(U)), 'Changer l''adresse du distant', rsRemotes));
End;

Procedure RemoteBranchCheckout;
Var I, K : LongInt; N, L : String; Ex : Boolean;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  N := Rb[I].Name;
  L := Copy(N, Pos('/', N) + 1, 255);
  Ex := False;
  For K := 0 To BrN - 1 Do If Br[K].Name = L Then Ex := True;
  If Ex Then Dummy := Ord(CheckoutRef(L, 'Extraire ' + L))
  Else Dummy := Ord(CheckoutRef('-b ' + L + ' --track ' + N, 'Extraire ' + N));
End;

Procedure RemoteBranchDelete;
Var I : LongInt; N, R, B : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  N := Rb[I].Name;
  R := Copy(N, 1, Pos('/', N) - 1); B := Copy(N, Pos('/', N) + 1, 255);
  If Confirm('Supprimer la branche distante', 'Supprimer ' + B + ' sur le distant ' + R + ' ?') Then
    Dummy := Ord(Act('push ' + R + ' --delete ' + B, 'Supprimer la branche distante ' + N, rsAll));
End;

{ --- etiquettes --- }

Procedure TagCreate(At : String);
Var N, M : String;
Begin
  N := '';
  If Not Prompt('Nom de l'''#130'tiquette (sur ' + At + ')', N) Then Exit;
  N := TrimS(N);
  If N = '' Then Exit;
  M := '';
  If Not Prompt('Message (vide : '#130'tiquette l'#130'g'#138're)', M) Then Exit;
  If TrimS(M) = '' Then Dummy := Ord(Act('tag ' + N + ' ' + At, 'Cr'#130'er l'''#130'tiquette ' + N, rsTags Or rsCommits))
  Else
  Begin
    If WriteMsg(M, '') Then
      Dummy := Ord(Act('tag -a ' + N + ' -F ' + QArg(MsgName) + ' ' + At, 'Cr'#130'er l'''#130'tiquette ' + N, rsTags Or rsCommits));
  End;
End;

Procedure TagPush;
Var I : LongInt; R : String;
Begin
  I := Cur(pnBranches);
  If I < 0 Then Exit;
  R := DefRemote;
  If R = '' Then
  Begin
    MsgBox('Pousser', 'Aucun distant (onglet Distants : n pour en ajouter un).');
    Exit;
  End;
  If Not Prompt('Pousser l'''#130'tiquette ' + Tg[I].Name + ' vers le distant', R) Then Exit;
  Dummy := Ord(Act('push ' + R + ' ' + Tg[I].Name, 'Pousser l'''#130'tiquette ' + Tg[I].Name, rsTags));
End;

{ --- commits --- }

{ git rebase -i avec ce programme comme editeur : Op = action:hash }
Function RebaseEdit(Op, Base, Title : String) : Boolean;
Begin
  RebaseEdit := Act('-c ' + QArg('core.editor=' + SelfExe + ' --zl-edit=' + Op) + ' rebase -i ' + Base, Title, rsAll);
  If Rebasing Then MsgBox('Rebase', 'Le rebase s''est arr'#136't'#130' (modification ou conflit) : m -> continuer ou abandonner.');
End;

Function WorkClean : Boolean;
Begin
  If FlN > 0 Then
  Begin
    MsgBox('Rebase interactif', 'Le dossier de travail doit '#136'tre propre : validez ou remisez d''abord vos modifications.');
    WorkClean := False;
  End
  Else WorkClean := True;
End;

Procedure CommitReword;
Var I : LongInt; Su, De : String;
Begin
  I := Cur(pnCommits);
  If I < 0 Then Exit;
  Su := Cm[I].Subj; De := '';
  If Not CommitBox('Reformuler ' + Cm[I].Hash, Su, De) Then Exit;
  If Not WriteMsg(Su, De) Then Exit;
  If (I = 0) And (LogRef = '') Then
  Begin
    If HasStaged Then
    Begin
      MsgBox('Reformuler', 'Des fichiers sont index'#130's : d'#130'sindexez-les d''abord (ils iraient dans le commit).');
      Exit;
    End;
    Dummy := Ord(Act('commit --amend -F ' + QArg(MsgName), 'Reformuler le commit', rsCommits));
  End
  Else If WorkClean Then
    Dummy := Ord(RebaseEdit('reword:' + Cm[I].Hash + ':' + MsgName, Cm[I].Hash + '~1', 'Reformuler le commit ' + Cm[I].Hash));
End;

Procedure CommitRebaseOp(Op, Title : String; Two : Boolean);
Var I : LongInt; B : String;
Begin
  I := Cur(pnCommits);
  If I < 0 Then Exit;
  If LogRef <> '' Then
  Begin
    MsgBox(Title, 'Seulement sur les commits de la branche courante.');
    Exit;
  End;
  If Two And (I >= CmN - 1) Then
  Begin
    MsgBox(Title, 'Il faut un commit plus ancien sous celui-ci.');
    Exit;
  End;
  If Not WorkClean Then Exit;
  If Two Then B := Cm[I].Hash + '~2' Else B := Cm[I].Hash + '~1';
  Dummy := Ord(RebaseEdit(Op + ':' + Cm[I].Hash, B, Title));
End;

Procedure CommitMoveUp;
Var I : LongInt;
Begin
  I := Cur(pnCommits);
  If (I <= 0) Or (LogRef <> '') Then Exit;
  If Not WorkClean Then Exit;
  If RebaseEdit('up:' + Cm[I].Hash, Cm[I].Hash + '~1', 'D'#130'placer le commit vers le haut') Then
    If PSel[pnCommits] > 0 Then Dec(PSel[pnCommits]);
End;

Procedure CommitMoveDown;
Var I : LongInt;
Begin
  I := Cur(pnCommits);
  If (I < 0) Or (I >= CmN - 2) Or (LogRef <> '') Then Exit;
  If Not WorkClean Then Exit;
  If RebaseEdit('down:' + Cm[I].Hash, Cm[I].Hash + '~2', 'D'#130'placer le commit vers le bas') Then
    Inc(PSel[pnCommits]);
End;

Procedure CommitAmendStaged;
Var I : LongInt;
Begin
  I := Cur(pnCommits);
  If I < 0 Then Exit;
  If Not HasStaged Then
  Begin
    MsgBox('Amender', 'Aucun fichier index'#130' '#133' ajouter au commit.');
    Exit;
  End;
  If (I = 0) And (LogRef = '') Then
  Begin
    DoAmendHead;
    Exit;
  End;
  If HasUnstaged Then
  Begin
    MsgBox('Amender', 'Remisez ou abandonnez d''abord les modifications non index'#130'es (le rebase demande un dossier propre).');
    Exit;
  End;
  If Not Confirm('Amender', 'Ajouter les modifications index'#130'es au commit ' + Cm[I].Hash + ' (commit fixup puis rebase) ?') Then Exit;
  If Act('commit --fixup=' + Cm[I].Hash, 'Commit fixup! pour ' + Cm[I].Hash, rsFiles) Then
    Dummy := Ord(RebaseEdit('fixupto:' + Cm[I].Hash, Cm[I].Hash + '~1', 'Amender le commit ' + Cm[I].Hash));
End;

Procedure CommitCopy;
Var I, K, J : LongInt; F : Boolean;
Begin
  I := Cur(pnCommits);
  If I < 0 Then Exit;
  F := False;
  For K := 0 To PickN - 1 Do
    If Picks[K] = Cm[I].Hash Then
    Begin
      For J := K To PickN - 2 Do Picks[J] := Picks[J + 1];
      Dec(PickN);
      F := True;
      Break;
    End;
  If Not F And (PickN < 64) Then
  Begin
    Picks[PickN] := Cm[I].Hash;
    Inc(PickN);
  End;
  InfoMsg := IStr(PickN) + ' commit(s) copi'#130'(s) : V pour les coller (cherry-pick), <c-r> pour vider.';
End;

Procedure CommitPaste;
Var K, J : LongInt; A : String;
Begin
  If PickN = 0 Then
  Begin
    MsgBox('Coller', 'Aucun commit copi'#130' (C sur un commit pour le copier).');
    Exit;
  End;
  If Not Confirm('Coller', 'Appliquer ' + IStr(PickN) + ' commit(s) copi'#130'(s) sur ' + CurBranch + ' (cherry-pick) ?') Then Exit;
  A := 'cherry-pick';
  { du plus ancien au plus recent : ordre du journal inverse }
  For K := CmN - 1 DownTo 0 Do
    For J := 0 To PickN - 1 Do
      If Picks[J] = Cm[K].Hash Then A := A + ' ' + Picks[J];
  { copies hors de la liste affichee }
  For J := 0 To PickN - 1 Do
    If Pos(Picks[J], A) = 0 Then A := A + ' ' + Picks[J];
  If Act(A, 'Coller les commits (cherry-pick)', rsAll) Then PickN := 0;
End;

Procedure CommitYank;
Var I, K : LongInt; S : String;
Begin
  I := Cur(pnCommits);
  If I < 0 Then Exit;
  MnClear;
  MnAdd(Ord('s'), 'Hash court (' + Cm[I].Hash + ')');
  MnAdd(Ord('m'), 'Message');
  MnAdd(Ord('a'), 'Auteur');
  MnAdd(Ord('d'), 'Date');
  K := Menu('Copier dans le presse-papiers');
  If K < 0 Then Exit;
  Case Chr(MnKey[K]) Of
    's' : S := Cm[I].Hash;
    'm' : S := Cm[I].Subj;
    'a' : S := Cm[I].Author;
  Else
    S := Cm[I].Date;
  End;
  ClipPut(S);
  InfoMsg := 'Copi'#130' : ' + S;
End;

{ --- remise --- }

Procedure StashRename;
Var I : LongInt; M, H : String;
Begin
  I := Cur(pnStash);
  If I < 0 Then Exit;
  M := St[I].Msg;
  If Not Prompt('Renommer la remise ' + St[I].Name, M) Then Exit;
  If Git('rev-parse ' + St[I].Name, '') <> 0 Then Exit;
  H := Out1;
  If Act('stash drop ' + St[I].Name, 'Renommer la remise', 0) Then
    Dummy := Ord(Act('stash store -m ' + QArg(M) + ' ' + H, 'Renommer la remise', rsStash));
  Refresh(rsStash);
End;

{ --- tirer, pousser, recuperer --- }

Procedure DoPull;
Begin
  If (Upstream = '') And Not Detached Then
  Begin
    MsgBox('Tirer', 'La branche ' + CurBranch + ' n''a pas d''amont (Branches : u pour le d'#130'finir).');
    Exit;
  End;
  Dummy := Ord(Act('pull --no-edit', 'Tirer (pull)', rsAll));
End;

Procedure DoPush;
Var U, R : String; Ok : Boolean;
Begin
  If Detached Then
  Begin
    MsgBox('Pousser', 'HEAD est d'#130'tach'#130'e : rien '#133' pousser.');
    Exit;
  End;
  If Upstream = '' Then
  Begin
    R := DefRemote;
    If R = '' Then
    Begin
      MsgBox('Pousser', 'Aucun distant : ajoutez-en un (Branches, onglet Distants, n).');
      Exit;
    End;
    U := R + ' ' + CurBranch;
    If Not Prompt('Amont de ' + CurBranch + ' (distant branche)', U) Then Exit;
    Dummy := Ord(Act('push --set-upstream ' + U, 'Pousser (push)', rsAll));
    Exit;
  End;
  InfoMsg := 'Pousser...';
  Render; TxFlush;
  Ok := Git('push', 'Pousser (push)') = 0;
  If Not Ok Then
  Begin
    If NeedCreds Then
    Begin
      If Confirm('Identifiants', 'git demande un nom d''utilisateur et un mot de passe. Relancer git push '#133' l'''#130'cran ?') Then
        Dummy := GitScreen('push', 'Pousser (push)');
    End
    Else If OutHas('rejected') Or OutHas('non-fast-forward') Or OutHas('fetch first') Then
    Begin
      If Confirm('Pouss'#130'e refus'#130'e', 'Le distant a des commits que vous n''avez pas. Forcer la pouss'#130'e (--force-with-lease) ?') Then
        Dummy := Ord(Act('push --force-with-lease', 'Forcer la pouss'#130'e', 0));
    End
    Else GitErr('git push');
  End;
  InfoMsg := '';
  Refresh(rsAll);
End;

Procedure DoFetch(R : String);
Begin
  If RmN = 0 Then
  Begin
    MsgBox('R'#130'cup'#130'rer', 'Aucun distant (Branches, onglet Distants, n pour en ajouter un).');
    Exit;
  End;
  If R = '' Then Dummy := Ord(Act('fetch --all', 'R'#130'cup'#130'rer (fetch)', rsAll))
  Else Dummy := Ord(Act('fetch ' + R, 'R'#130'cup'#130'rer ' + R, rsAll));
End;

{ --- annuler et refaire (reflog) --- }

Procedure DoUndo;
Var K, T : LongInt; L, S, Target, Desc : String;
Begin
  { un rebase ou une fusion arretes : les abandonner }
  If Rebasing Or Merging Then
  Begin
    If Rebasing Then S := 'rebase' Else S := 'merge';
    If Confirm('Annuler', 'Un ' + S + ' est en cours : l''abandonner (git ' + S + ' --abort) ?') Then
      Dummy := Ord(Act(S + ' --abort', 'Annuler : abandonner le ' + S, rsAll));
    Exit;
  End;
  If Git('reflog -n 60 --format=%H%x1f%gs', '') <> 0 Then
  Begin
    GitErr('git reflog');
    Exit;
  End;
  If GOut.N < 2 Then
  Begin
    MsgBox('Annuler', 'Rien '#133' annuler (journal des r'#130'f'#130'rences trop court).');
    Exit;
  End;
  L := TxtLine(GOut, 0);
  S := Field(L, #31, 1);
  Target := ''; Desc := '';
  If StartsWith(S, 'checkout: moving from ') Then
  Begin
    Target := Copy(S, 23, 255);
    Target := Copy(Target, 1, Pos(' to ', Target) - 1);
    Desc := 'Revenir '#133' ' + Target + ' (git checkout ' + Target + ')';
    If Confirm('Annuler', Desc + ' ?') Then
    Begin
      If RedoN < 32 Then
      Begin
        RedoHash[RedoN] := 'B' + CurBranch;
        Inc(RedoN);
      End;
      Dummy := Ord(CheckoutRef(Target, 'Annuler : ' + S));
    End;
    Exit;
  End;
  T := 1;
  If StartsWith(S, 'rebase') Then
    For K := GOut.N - 1 DownTo 0 Do
      If StartsWith(Field(TxtLine(GOut, K), #31, 1), 'rebase') And (Pos('(start)', TxtLine(GOut, K)) > 0) Then T := K + 1;
  If T >= GOut.N Then T := GOut.N - 1;
  Target := Copy(Field(TxtLine(GOut, T), #31, 0), 1, 12);
  If Not Confirm('Annuler', 'Annuler "' + S + '" : remise '#133' z'#130'ro forte sur HEAD@{' + IStr(T) + '} (' + Target +
                 '). Les modifications non valid'#130'es seront perdues. Continuer ?') Then Exit;
  If RedoN < 32 Then
  Begin
    RedoHash[RedoN] := 'H' + Field(L, #31, 0);
    Inc(RedoN);
  End;
  Dummy := Ord(Act('reset --hard HEAD@{' + IStr(T) + '}', 'Annuler : ' + S, rsAll));
End;

Procedure DoRedo;
Var S : String;
Begin
  If RedoN = 0 Then
  Begin
    MsgBox('Refaire', 'Rien '#133' refaire.');
    Exit;
  End;
  S := RedoHash[RedoN - 1];
  If S[1] = 'B' Then
  Begin
    If Confirm('Refaire', 'Revenir '#133' la branche ' + Copy(S, 2, 255) + ' ?') Then
    Begin
      Dec(RedoN);
      Dummy := Ord(CheckoutRef(Copy(S, 2, 255), 'Refaire'));
    End;
  End
  Else If Confirm('Refaire', 'Remise '#133' z'#130'ro forte sur ' + Copy(S, 2, 12) + ' ?') Then
  Begin
    Dec(RedoN);
    Dummy := Ord(Act('reset --hard ' + Copy(S, 2, 255), 'Refaire', rsAll));
  End;
End;

{ rebase ou fusion en cours : continuer, abandonner, sauter }
Procedure MergeRebaseMenu;
Var K : LongInt; W : String;
Begin
  If Not Rebasing And Not Merging Then
  Begin
    MsgBox('Fusion et rebase', 'Aucune fusion ni aucun rebase en cours.');
    Exit;
  End;
  If Rebasing Then W := 'rebase' Else W := 'merge';
  MnClear;
  MnAdd(Ord('c'), 'Continuer (git ' + W + ' --continue)');
  MnAdd(Ord('a'), 'Abandonner (git ' + W + ' --abort)');
  If Rebasing Then MnAdd(Ord('s'), 'Sauter le commit (git rebase --skip)');
  K := Menu('Options du ' + W);
  If K < 0 Then Exit;
  Case Chr(MnKey[K]) Of
    'c' :
      If Rebasing Then
        Dummy := Ord(Act('-c ' + QArg('core.editor=' + SelfExe + ' --zl-edit=keep:0') + ' rebase --continue', 'Continuer le rebase', rsAll))
      Else Dummy := Ord(Act('commit --no-edit', 'Terminer la fusion', rsAll));
    'a' : Dummy := Ord(Act(W + ' --abort', 'Abandonner le ' + W, rsAll));
    's' : Dummy := Ord(Act('rebase --skip', 'Sauter le commit', rsAll));
  End;
End;

{ --- depots recents (LAZYGIT.INI) --- }

Var
  RecL : Array[0..MaxRec - 1] Of String[120];
  RecN : LongInt;
  IniName : String;

Procedure RecLoad;
Var T : TText; K : LongInt; L : String;
Begin
  RecN := 0;
  TxtInit(T);
  If Not TxtLoad(T, IniName, 0) Then Exit;
  For K := 0 To T.N - 1 Do
  Begin
    L := TxtLine(T, K);
    If StartsWith(UpStr(L), 'RECENT=') And (RecN < MaxRec) Then
    Begin
      RecL[RecN] := Copy(L, 8, 120);
      Inc(RecN);
    End;
  End;
End;

Procedure RecSave(P : String);
Var K, J, H : LongInt;
Begin
  RecLoad;
  For K := RecN - 1 DownTo 0 Do
    If UpStr(RecL[K]) = UpStr(P) Then
    Begin
      For J := K To RecN - 2 Do RecL[J] := RecL[J + 1];
      Dec(RecN);
    End;
  If RecN >= MaxRec Then RecN := MaxRec - 1;
  For J := RecN DownTo 1 Do RecL[J] := RecL[J - 1];
  RecL[0] := P;
  Inc(RecN);
  If FCreate(IniName, H) Then
  Begin
    FPut(H, '; Zero Lazygit : depots recents'#13#10);
    For K := 0 To RecN - 1 Do FPut(H, 'Recent=' + RecL[K] + #13#10);
    FClose(H);
  End;
End;

{ ouvre le depot du dossier D : vrai si c'est un depot git }
Function OpenRepo(D : String) : Boolean;
Var R : Boolean; S : String; K : LongInt;
Begin
  R := False;
  If DirExists(D) And GoDir(D) Then
  Begin
    If Git('rev-parse --show-toplevel', '') = 0 Then
    Begin
      S := TrimS(Out1);
      For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
      If (S <> '') And DirExists(S) Then
      Begin
        RepoDir := S;
        Dummy := Ord(GoDir(RepoDir));
        RepoName := BaseName(RepoDir);
        If RepoName = '' Then RepoName := RepoDir;
        R := True;
      End;
    End;
  End;
  If R Then
  Begin
    InRepo := True;
    If Not TestMode Then RecSave(RepoDir);
    RemoteView := ''; CfOn := False; LogRef := ''; StgOn := False; PickN := 0;
    For K := 0 To 4 Do
    Begin
      PSel[K] := 0; PTop[K] := 0; Filter[K] := '';
    End;
  End;
  OpenRepo := R;
End;

{ choix d'un depot (hors d'un depot, ou Entree sur le Statut) ; faux :
  quitter }
Function ChooseRepo(Why : String) : Boolean;
Var K, R : LongInt; D : String; Done, Ok : Boolean;
Begin
  Ok := False; Done := False;
  Repeat
    RecLoad;
    MnClear;
    If Not InRepo Then MnAdd(Ord('i'), 'Initialiser un d'#130'p'#147't git ici (git init) : ' + Ellip(StartDir, 40));
    For K := 0 To MinI(RecN, 9) - 1 Do MnAdd(Ord('1') + K, Ellip(RecL[K], 70));
    MnAdd(Ord('o'), 'Ouvrir un autre dossier...');
    If InRepo Then MnAdd(kEsc, 'Rester dans ' + RepoName)
    Else MnAdd(Ord('q'), 'Quitter Zero Lazygit');
    R := Menu(Why);
    If R < 0 Then
    Begin
      If InRepo Then Done := True
      Else Done := True;
    End
    Else
      Case MnKey[R] Of
        105 : { i }
          Begin
            Dummy := Ord(GoDir(StartDir));
            If Git('init', 'Initialiser un d'#130'p'#147't') = 0 Then
            Begin
              If OpenRepo(StartDir) Then
              Begin
                Ok := True; Done := True;
              End;
            End
            Else GitErr('git init');
          End;
        49..57 : { 1 a 9 }
          If OpenRepo(RecL[MnKey[R] - Ord('1')]) Then
          Begin
            Ok := True; Done := True;
          End
          Else MsgBox('D'#130'p'#147't', RecL[MnKey[R] - Ord('1')] + ' n''est pas (ou plus) un d'#130'p'#147't git.');
        111 : { o }
          Begin
            D := StartDir;
            If Prompt('Dossier du d'#130'p'#147't', D) Then
            Begin
              D := FullPath(TrimS(D));
              If OpenRepo(D) Then
              Begin
                Ok := True; Done := True;
              End
              Else MsgBox('D'#130'p'#147't', D + ' n''est pas un d'#130'p'#147't git.');
            End;
          End;
      Else
        Done := True;
      End;
  Until Done;
  If InRepo And Not Ok Then Dummy := Ord(GoDir(RepoDir));
  ChooseRepo := Ok Or InRepo;
End;

{ ==================================================================== }
{ Raccourcis, filtre, journal, commande libre                           }
{ ==================================================================== }

{ raccourcis du panneau (Act : commandes seulement, sans la navigation) }
Procedure HelpItems(Act : Boolean);
Begin
  Case CurKind Of
    lkStatus : MnAdd(kEnter, 'D'#130'p'#147'ts r'#130'cents, ouvrir un autre d'#130'p'#147't');
    lkFiles :
      Begin
        MnAdd(kSpace, 'Indexer / d'#130'sindexer le fichier');
        MnAdd(Ord('a'), 'Tout indexer / tout d'#130'sindexer');
        MnAdd(Ord('c'), 'Valider (commit) les modifications index'#130'es');
        MnAdd(Ord('A'), 'Amender le dernier commit');
        MnAdd(Ord('d'), 'Abandonner les modifications du fichier');
        MnAdd(Ord('D'), 'Options de remise '#133' z'#130'ro');
        MnAdd(Ord('s'), 'Remiser toutes les modifications');
        MnAdd(Ord('S'), 'Options de remise (stash)');
        MnAdd(Ord('i'), 'Ignorer le fichier');
        MnAdd(kEnter, 'Indexer par blocs ou par lignes');
        MnAdd(Ord('e'), 'Editer le fichier');
        MnAdd(15, 'Copier le nom du fichier');
        MnAdd(Ord('f'), 'R'#130'cup'#130'rer (fetch)');
      End;
    lkWorktrees : MnAdd(kSpace, 'Ouvrir cet arbre de travail');
    lkSubmods : MnAdd(kSpace, 'Ouvrir ce sous-module');
    lkBranches :
      Begin
        MnAdd(kSpace, 'Extraire la branche (checkout)');
        MnAdd(Ord('n'), 'Nouvelle branche depuis celle-ci');
        MnAdd(Ord('c'), 'Extraire par nom');
        MnAdd(Ord('d'), 'Supprimer la branche (locale ou distante)');
        MnAdd(Ord('M'), 'Fusionner dans la branche courante');
        MnAdd(Ord('r'), 'Rebaser la branche courante sur celle-ci');
        MnAdd(Ord('R'), 'Renommer la branche');
        MnAdd(Ord('g'), 'Remise '#133' z'#130'ro sur cette branche');
        MnAdd(Ord('u'), 'Amont (d'#130'finir, retirer)');
        MnAdd(Ord('f'), 'Avance rapide depuis l''amont');
        MnAdd(kEnter, 'Voir les commits de la branche');
        MnAdd(15, 'Copier le nom de la branche');
      End;
    lkRemotes :
      Begin
        MnAdd(kEnter, 'Voir les branches du distant');
        MnAdd(Ord('n'), 'Ajouter un distant');
        MnAdd(Ord('d'), 'Supprimer le distant');
        MnAdd(Ord('e'), 'Changer l''adresse du distant');
        MnAdd(Ord('f'), 'R'#130'cup'#130'rer le distant (fetch)');
      End;
    lkRemoteBr :
      Begin
        MnAdd(kSpace, 'Extraire (branche locale qui la suit)');
        MnAdd(Ord('n'), 'Nouvelle branche depuis celle-ci');
        MnAdd(Ord('M'), 'Fusionner dans la branche courante');
        MnAdd(Ord('r'), 'Rebaser la branche courante sur celle-ci');
        MnAdd(Ord('d'), 'Supprimer la branche sur le distant');
        MnAdd(kEsc, 'Retour '#133' la liste des distants');
      End;
    lkTags :
      Begin
        MnAdd(kSpace, 'Extraire l'''#130'tiquette (HEAD d'#130'tach'#130'e)');
        MnAdd(Ord('n'), 'Nouvelle '#130'tiquette sur HEAD');
        MnAdd(Ord('d'), 'Supprimer l'''#130'tiquette');
        MnAdd(Ord('P'), 'Pousser l'''#130'tiquette');
        MnAdd(Ord('g'), 'Remise '#133' z'#130'ro sur l'''#130'tiquette');
      End;
    lkCommits :
      Begin
        MnAdd(kEnter, 'Voir les fichiers du commit');
        MnAdd(kSpace, 'Extraire le commit (HEAD d'#130'tach'#130'e)');
        MnAdd(Ord('g'), 'Remise '#133' z'#130'ro sur ce commit');
        MnAdd(Ord('C'), 'Copier le commit (cherry-pick)');
        MnAdd(Ord('V'), 'Coller les commits copi'#130's (cherry-pick)');
        MnAdd(18, 'Vider les commits copi'#130's');
        MnAdd(Ord('t'), 'Annuler le commit (revert)');
        MnAdd(Ord('T'), 'Etiqueter le commit');
        MnAdd(Ord('n'), 'Nouvelle branche sur ce commit');
        MnAdd(Ord('r'), 'Reformuler le message');
        MnAdd(Ord('A'), 'Amender avec les modifications index'#130'es');
        MnAdd(Ord('s'), 'Ecraser dans le commit du dessous (squash)');
        MnAdd(Ord('f'), 'Fixup dans le commit du dessous');
        MnAdd(Ord('d'), 'Supprimer le commit (drop)');
        MnAdd(Ord('e'), 'Modifier le commit (rebase interactif)');
        MnAdd(10, 'D'#130'placer le commit vers le bas');
        MnAdd(11, 'D'#130'placer le commit vers le haut');
        MnAdd(Ord('y'), 'Copier hash, message, auteur ou date');
        MnAdd(15, 'Copier le hash');
      End;
    lkReflog :
      Begin
        MnAdd(kSpace, 'Extraire ce commit (HEAD d'#130'tach'#130'e)');
        MnAdd(Ord('g'), 'Remise '#133' z'#130'ro sur ce commit');
        MnAdd(Ord('C'), 'Copier le commit (cherry-pick)');
        MnAdd(Ord('n'), 'Nouvelle branche sur ce commit');
      End;
    lkCFiles, lkSFiles : MnAdd(kEsc, 'Retour');
    lkStash :
      Begin
        MnAdd(kSpace, 'Appliquer la remise');
        MnAdd(Ord('g'), 'Sortir la remise (pop)');
        MnAdd(Ord('d'), 'Supprimer la remise');
        MnAdd(Ord('n'), 'Nouvelle branche depuis la remise');
        MnAdd(Ord('r'), 'Renommer la remise');
        MnAdd(kEnter, 'Voir les fichiers de la remise');
      End;
  End;
  If Not Act Then
  Begin
    MnAdd(Ord('p'), 'Tirer (pull)');
    MnAdd(Ord('P'), 'Pousser (push)');
    MnAdd(Ord('z'), 'Annuler (reflog)');
    MnAdd(26, 'Refaire');
    MnAdd(Ord('m'), 'Fusion ou rebase en cours : continuer, abandonner');
    MnAdd(Ord('/'), 'Filtrer la liste');
    MnAdd(Ord('@'), 'Options du journal des commandes');
    MnAdd(Ord(':'), 'Commande libre (git ... ou CMD)');
    MnAdd(Ord('R'), 'Rafra'#140'chir');
    MnAdd(Ord('+'), 'Taille du panneau principal');
    MnAdd(Ord('['), 'Onglet pr'#130'c'#130'dent');
    MnAdd(Ord(']'), 'Onglet suivant');
    MnAdd(kPgUp, 'D'#130'filer le panneau principal vers le haut');
    MnAdd(kPgDn, 'D'#130'filer le panneau principal vers le bas');
    MnAdd(Ord('q'), 'Quitter');
  End;
End;

Var
  QuitReq : Boolean;

Procedure HandleKey(Key : LongInt); Forward;

Procedure HelpMenu(Act : Boolean);
Var R : LongInt; T : String;
Begin
  MnClear;
  HelpItems(Act);
  If Act Then T := 'Menu' Else T := 'Raccourcis';
  R := Menu(T);
  If R >= 0 Then HandleKey(MnKey[R]);
End;

Procedure FilterInput;
Var Key : LongInt; S : String;
Begin
  S := Filter[Focus];
  Repeat
    Filter[Focus] := S;
    RebuildMap(Focus);
    Render;
    TxFill(0, TxH - 1, TxW - 1, TxH - 1, ' ', aNorm);
    TxStr(0, TxH - 1, 'Filtre : ', aBlue);
    TxStr(9, TxH - 1, Ellip(S, TxW - 40), aWhite);
    TxStr(TxW - 30, TxH - 1, '<entr'#130'e> garder, <esc> effacer', aBlue);
    TxCurOn := True; TxCurX := 9 + MinI(Length(S), TxW - 40); TxCurY := TxH - 1;
    TxFlush;
    Key := KeyWait(-1);
    If Key = kBack Then
    Begin
      If S <> '' Then Delete(S, Length(S), 1);
      PSel[Focus] := 0;
    End
    Else If (Key >= 32) And (Key < 256) And (Length(S) < 60) Then
    Begin
      S := S + Chr(Key);
      PSel[Focus] := 0;
    End;
  Until (Key = kEnter) Or (Key = kEsc);
  If Key = kEsc Then S := '';
  Filter[Focus] := S;
  TxCurOn := False;
  RebuildMap(Focus);
  SelChanged;
End;

Procedure LogMenu;
Var R, K, W : LongInt;
Begin
  MnClear;
  If ShowLog Then MnAdd(Ord('t'), 'Masquer le journal des commandes')
  Else MnAdd(Ord('t'), 'Afficher le journal des commandes');
  MnAdd(Ord('v'), 'Voir tout le journal');
  MnAdd(Ord('e'), 'Effacer le journal');
  R := Menu('Journal des commandes');
  If R < 0 Then Exit;
  Case Chr(MnKey[R]) Of
    't' : ShowLog := Not ShowLog;
    'e' : LogN := 0;
    'v' :
      Begin
        W := MinI(TxW - 8, 76);
        WrapN := 0;
        For K := 0 To LogN - 1 Do WrapAdd(Copy(LogL[K].S, 1, W));
        If WrapN = 0 Then WrapAdd('(vide)');
        ShowWrapped('Journal des commandes', W, False);
      End;
  End;
End;

{ commande libre : "git ..." ou une commande de CMD.EXE (sortie lue) }
Procedure CustomCmd;
Var S, Ci : String; H, W, Rc : LongInt; Res : Array[0..1] Of LongInt;
Begin
  S := '';
  If Not Prompt('Commande (git ... ou commande de CMD)', S) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  W := MinI(TxW - 8, 76);
  If StartsWith(S, 'git ') Then
  Begin
    Dummy := Git(Copy(S, 5, 255), 'Commande libre');
  End
  Else
  Begin
    LogAdd('Commande libre', aYellow);
    LogAdd('  ' + S, aCyan);
    TxtClear(GOut);
    Ci := EnvStr('COMSPEC');
    If (Ci = '') Or Not FExists(Ci) Then Ci := 'C:\CMD.EXE';
    If FCreate(OutName, H) Then
    Begin
      SetArgs(Ci, '/C ' + S);
      Dummy := SetStdHandle(-11, H);
      Res[0] := 0; Res[1] := 0;
      Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Ci));
      Dummy := SetStdHandle(-11, 0);
      FClose(H);
      Dummy := Ord(TxtLoad(GOut, OutName, 262144));
      TxInvalidate;
    End;
  End;
  WrapText('> ' + S, W);
  WrapOut(W);
  ShowWrapped('Sortie', W, False);
  Refresh(rsAll);
End;

{ ==================================================================== }
{ Touches                                                               }
{ ==================================================================== }

Procedure Move1(D : LongInt);
Var N : LongInt;
Begin
  N := FMapN[Focus];
  If N = 0 Then Exit;
  PSel[Focus] := PSel[Focus] + D;
  If PSel[Focus] < 0 Then PSel[Focus] := 0;
  If PSel[Focus] >= N Then PSel[Focus] := N - 1;
  SelChanged;
End;

Procedure SetFocus(P : LongInt);
Begin
  If P < 0 Then P := 4;
  If P > 4 Then P := 0;
  Focus := P;
  SelChanged;
End;

Procedure SetTab(D : LongInt);
Var N : LongInt;
Begin
  Case Focus Of
    pnFiles, pnBranches : N := 3;
    pnCommits : N := 2;
  Else
    N := 1;
  End;
  If (Focus = pnCommits) And CfOn Then Exit;
  PTab[Focus] := (PTab[Focus] + D + N) Mod N;
  If (Focus = pnFiles) And (PTab[pnFiles] > 0) Then
  Begin
    LoadWorktrees; LoadSubmodules;
  End;
  If (Focus = pnBranches) And (PTab[pnBranches] <> 1) Then RemoteView := '';
  PSel[Focus] := 0; PTop[Focus] := 0;
  RebuildMap(Focus);
  SelChanged;
End;

Procedure OpenCommitFiles(Ref, Title : String; IsStash : Boolean);
Begin
  CfSaveSel := PSel[Focus]; CfSaveTop := PTop[Focus];
  LoadCommitFiles(Ref, IsStash);
  CfOn := True; CfRef := Ref; CfTitle := Title; CfPanel := Focus;
  PSel[Focus] := 0; PTop[Focus] := 0;
  RebuildMap(Focus);
  SelChanged;
End;

Procedure CloseCommitFiles;
Begin
  CfOn := False;
  PSel[Focus] := CfSaveSel; PTop[Focus] := CfSaveTop;
  RebuildMap(Focus);
  SelChanged;
End;

Function KeyFiles(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt;
Begin
  R := True;
  I := Cur(pnFiles);
  Case Key Of
    kSpace : FileToggle;
    Ord('a') : FileStageAll;
    Ord('c') : DoCommit;
    Ord('A') : DoAmendHead;
    Ord('d') : FileDiscard;
    Ord('D') : FileResetMenu;
    Ord('s') : DoStash('', 'Remiser toutes les modifications');
    Ord('S') : StashMenu;
    Ord('i') : FileIgnore;
    kEnter : StgOpen;
    Ord('e') : FileEdit;
    15 : If I >= 0 Then
         Begin
           ClipPut(Fl[I].Path); InfoMsg := 'Copi'#130' : ' + Fl[I].Path;
         End;
  Else
    R := False;
  End;
  KeyFiles := R;
End;

Function KeyBranches(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt; N : String;
Begin
  R := True;
  I := Cur(pnBranches);
  If I >= 0 Then N := Br[I].Name Else N := '';
  Case Key Of
    kSpace : If I >= 0 Then Dummy := Ord(CheckoutRef(N, 'Extraire ' + N));
    Ord('n') : If I >= 0 Then NewBranch(N) Else NewBranch('HEAD');
    Ord('c') :
      Begin
        N := '';
        If Prompt('Branche '#133' extraire', N) Then
          If TrimS(N) <> '' Then Dummy := Ord(CheckoutRef(TrimS(N), 'Extraire ' + TrimS(N)));
      End;
    Ord('d') : BranchDelete;
    Ord('M') : If I >= 0 Then MergeInto(N);
    Ord('r') : If I >= 0 Then RebaseOnto(N);
    Ord('R') : BranchRename;
    Ord('g') : If I >= 0 Then ResetMenuTo(N);
    Ord('u') : BranchUpstream;
    Ord('f') : BranchFastForward;
    kEnter :
      If I >= 0 Then
      Begin
        LogRef := N;
        Focus := pnCommits; PTab[pnCommits] := 0; CfOn := False;
        PSel[pnCommits] := 0; PTop[pnCommits] := 0;
        Refresh(rsCommits);
      End;
    15 : If I >= 0 Then
         Begin
           ClipPut(N); InfoMsg := 'Copi'#130' : ' + N;
         End;
  Else
    R := False;
  End;
  KeyBranches := R;
End;

Function KeyRemotes(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt;
Begin
  R := True;
  I := Cur(pnBranches);
  Case Key Of
    kEnter :
      If I >= 0 Then
      Begin
        RemoteView := Rm[I].Name; RmSaveSel := PSel[pnBranches];
        LoadRemoteBranches(RemoteView);
        PSel[pnBranches] := 0; PTop[pnBranches] := 0;
        RebuildMap(pnBranches);
        SelChanged;
      End;
    Ord('n') : RemoteAdd;
    Ord('d') : RemoteRemove;
    Ord('e') : RemoteSetUrl;
    Ord('f') : If I >= 0 Then DoFetch(Rm[I].Name);
  Else
    R := False;
  End;
  KeyRemotes := R;
End;

Function KeyRemoteBr(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt;
Begin
  R := True;
  I := Cur(pnBranches);
  Case Key Of
    kSpace : RemoteBranchCheckout;
    Ord('n') : If I >= 0 Then NewBranch(Rb[I].Name);
    Ord('M') : If I >= 0 Then MergeInto(Rb[I].Name);
    Ord('r') : If I >= 0 Then RebaseOnto(Rb[I].Name);
    Ord('d') : RemoteBranchDelete;
    kEsc :
      Begin
        RemoteView := '';
        RebuildMap(pnBranches);
        PSel[pnBranches] := RmSaveSel;
        SelChanged;
      End;
  Else
    R := False;
  End;
  KeyRemoteBr := R;
End;

Function KeyTags(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt;
Begin
  R := True;
  I := Cur(pnBranches);
  Case Key Of
    kSpace : If I >= 0 Then
               If Confirm('Extraire', 'Extraire l'''#130'tiquette ' + Tg[I].Name + ' (HEAD d'#130'tach'#130'e) ?') Then
                 Dummy := Ord(CheckoutRef(Tg[I].Name, 'Extraire ' + Tg[I].Name));
    Ord('n') : TagCreate('HEAD');
    Ord('d') : If I >= 0 Then
                 If Confirm('Supprimer', 'Supprimer l'''#130'tiquette ' + Tg[I].Name + ' ?') Then
                   Dummy := Ord(Act('tag -d ' + Tg[I].Name, 'Supprimer l'''#130'tiquette ' + Tg[I].Name, rsTags Or rsCommits));
    Ord('P') : TagPush;
    Ord('g') : If I >= 0 Then ResetMenuTo(Tg[I].Name);
  Else
    R := False;
  End;
  KeyTags := R;
End;

Function KeyCommits(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt; H : String;
Begin
  R := True;
  I := Cur(pnCommits);
  If I >= 0 Then H := Cm[I].Hash Else H := '';
  Case Key Of
    kEnter : If I >= 0 Then OpenCommitFiles(H, 'Fichiers du commit ' + H, False);
    kSpace : If I >= 0 Then
               If Confirm('Extraire', 'Extraire le commit ' + H + ' (HEAD d'#130'tach'#130'e) ?') Then
                 Dummy := Ord(CheckoutRef(H, 'Extraire ' + H));
    Ord('g') : If I >= 0 Then ResetMenuTo(H);
    Ord('C') : CommitCopy;
    Ord('V') : CommitPaste;
    18 :
      Begin
        PickN := 0; InfoMsg := 'Commits copi'#130's vid'#130's.';
      End;
    Ord('t') : If I >= 0 Then
                 If Confirm('Annuler le commit', 'Cr'#130'er un commit qui annule ' + H + ' (git revert) ?') Then
                   Dummy := Ord(Act('revert --no-edit ' + H, 'Annuler le commit ' + H, rsAll));
    Ord('T') : If I >= 0 Then TagCreate(H);
    Ord('n') : If I >= 0 Then NewBranch(H);
    Ord('r') : CommitReword;
    Ord('A') : CommitAmendStaged;
    Ord('s') : If I >= 0 Then
                 If Confirm('Squash', 'Ecraser ' + H + ' dans le commit du dessous (messages r'#130'unis) ?') Then
                   CommitRebaseOp('squash', 'Squash du commit ' + H, True);
    Ord('f') : If I >= 0 Then
                 If Confirm('Fixup', 'Fondre ' + H + ' dans le commit du dessous (son message est abandonn'#130') ?') Then
                   CommitRebaseOp('fixup', 'Fixup du commit ' + H, True);
    Ord('d') : If I >= 0 Then
                 If Confirm('Supprimer le commit', 'Supprimer le commit ' + H + ' (git rebase -i, drop) ?') Then
                   CommitRebaseOp('drop', 'Supprimer le commit ' + H, False);
    Ord('e') : If I >= 0 Then CommitRebaseOp('edit', 'Modifier le commit ' + H, False);
    10 : CommitMoveDown;
    11 : CommitMoveUp;
    Ord('y') : CommitYank;
    15 : If I >= 0 Then
         Begin
           ClipPut(H); InfoMsg := 'Copi'#130' : ' + H;
         End;
    kEsc :
      If LogRef <> '' Then
      Begin
        LogRef := '';
        Focus := pnBranches;
        Refresh(rsCommits);
      End
      Else R := False;
  Else
    R := False;
  End;
  KeyCommits := R;
End;

Function KeyReflog(Key : LongInt) : Boolean;
Var R : Boolean; I, K : LongInt; H : String; F : Boolean;
Begin
  R := True;
  I := Cur(pnCommits);
  If I >= 0 Then H := Rl[I].Hash Else H := '';
  Case Key Of
    kSpace : If I >= 0 Then
               If Confirm('Extraire', 'Extraire le commit ' + H + ' (HEAD d'#130'tach'#130'e) ?') Then
                 Dummy := Ord(CheckoutRef(H, 'Extraire ' + H));
    Ord('g') : If I >= 0 Then ResetMenuTo(H);
    Ord('n') : If I >= 0 Then NewBranch(H);
    Ord('C') :
      If I >= 0 Then
      Begin
        F := False;
        For K := 0 To PickN - 1 Do If Picks[K] = H Then F := True;
        If Not F And (PickN < 64) Then
        Begin
          Picks[PickN] := H; Inc(PickN);
        End;
        InfoMsg := IStr(PickN) + ' commit(s) copi'#130'(s) : V (panneau Commits) pour les coller.';
      End;
  Else
    R := False;
  End;
  KeyReflog := R;
End;

Function KeyStash(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt; N, B : String;
Begin
  R := True;
  I := Cur(pnStash);
  If I >= 0 Then N := St[I].Name Else N := '';
  Case Key Of
    kSpace : If I >= 0 Then Dummy := Ord(Act('stash apply ' + N, 'Appliquer la remise', rsFiles Or rsStash));
    Ord('g') : If I >= 0 Then
                 If Confirm('Sortir la remise', 'Appliquer puis supprimer ' + N + ' (git stash pop) ?') Then
                   Dummy := Ord(Act('stash pop ' + N, 'Sortir la remise', rsFiles Or rsStash));
    Ord('d') : If I >= 0 Then
                 If Confirm('Supprimer la remise', 'Supprimer ' + N + ' (' + St[I].Msg + ') ?') Then
                   Dummy := Ord(Act('stash drop ' + N, 'Supprimer la remise', rsStash));
    Ord('n') : If I >= 0 Then
               Begin
                 B := '';
                 If Prompt('Nouvelle branche depuis ' + N, B) Then
                   If TrimS(B) <> '' Then Dummy := Ord(Act('stash branch ' + TrimS(B) + ' ' + N, 'Branche depuis la remise', rsAll));
               End;
    Ord('r') : StashRename;
    kEnter : If I >= 0 Then OpenCommitFiles(N, 'Fichiers de ' + N, True);
  Else
    R := False;
  End;
  KeyStash := R;
End;

Function KeyOther(Key : LongInt) : Boolean;
Var R : Boolean; I : LongInt; P : String;
Begin
  R := False;
  I := Cur(Focus);
  Case CurKind Of
    lkStatus :
      If Key = kEnter Then
      Begin
        If ChooseRepo('D'#130'p'#147'ts r'#130'cents') Then Refresh(rsAll);
        R := True;
      End;
    lkWorktrees, lkSubmods :
      If ((Key = kSpace) Or (Key = kEnter)) And (I >= 0) Then
      Begin
        If CurKind = lkWorktrees Then P := Wt[I].Path Else P := RepoDir + '\' + Sm[I].Path;
        For I := 1 To Length(P) Do If P[I] = '/' Then P[I] := '\';
        If OpenRepo(P) Then Refresh(rsAll) Else MsgBox('Ouvrir', P + ' n''est pas un d'#130'p'#147't git.');
        R := True;
      End;
    lkCFiles, lkSFiles :
      If Key = kEsc Then
      Begin
        CloseCommitFiles;
        R := True;
      End
      Else If Key = kEnter Then
      Begin
        MainKey := ''; SelChanged;
        R := True;
      End;
  End;
  KeyOther := R;
End;

Procedure HandleKey(Key : LongInt);
Var Done : Boolean; H : LongInt;
Begin
  If Key <> 0 Then InfoMsg := '';
  If StgOn Then
  Begin
    StgKey(Key);
    Exit;
  End;
  Done := False;
  Case CurKind Of
    lkFiles : Done := KeyFiles(Key);
    lkBranches : Done := KeyBranches(Key);
    lkRemotes : Done := KeyRemotes(Key);
    lkRemoteBr : Done := KeyRemoteBr(Key);
    lkTags : Done := KeyTags(Key);
    lkCommits : Done := KeyCommits(Key);
    lkReflog : Done := KeyReflog(Key);
    lkStash : Done := KeyStash(Key);
  Else
    Done := KeyOther(Key);
  End;
  If Done Then Exit;
  H := MaxI(1, MainY2 - 4);
  Case Key Of
    Ord('q') : QuitReq := True;
    49..53 : SetFocus(Key - 49);  { 1 a 5 }
    kTab, kRight, Ord('l') : SetFocus(Focus + 1);
    kShTab, kLeft, Ord('h') : SetFocus(Focus - 1);
    kUp, Ord('k') : Move1(-1);
    kDown, Ord('j') : Move1(1);
    kHome, Ord('<') : Move1(-100000);
    kEnd, Ord('>') : Move1(100000);
    Ord(',') : Move1(-PRows(Focus));
    Ord('.') : Move1(PRows(Focus));
    Ord('[') : SetTab(-1);
    Ord(']') : SetTab(1);
    kPgUp, 21 :
      Begin
        MainTop := MaxI(0, MainTop - H);
        Main2Top := MaxI(0, Main2Top - H);
      End;
    kPgDn, 4 :
      Begin
        If MainTop + H < MainT.N Then MainTop := MainTop + H;
        If Main2Top + H < Main2T.N Then Main2Top := Main2Top + H;
      End;
    Ord('/') : If Focus <> pnStatus Then FilterInput;
    Ord('?') : HelpMenu(False);
    Ord('x') : HelpMenu(True);
    Ord('@') : LogMenu;
    Ord('p') : DoPull;
    Ord('P') : DoPush;
    Ord('f') : DoFetch('');
    Ord('z') : DoUndo;
    26 : DoRedo;
    Ord('R') : Refresh(rsAll);
    Ord(':') : CustomCmd;
    Ord('+') : ScrMode := (ScrMode + 1) Mod 3;
    Ord('_') : ScrMode := (ScrMode + 2) Mod 3;
    Ord('m') : MergeRebaseMenu;
    kEsc :
      If Filter[Focus] <> '' Then
      Begin
        Filter[Focus] := '';
        RebuildMap(Focus);
        SelChanged;
      End;
  End;
End;

{ ==================================================================== }
{ Mode editeur de git rebase -i (--zl-edit)                             }
{ ==================================================================== }

Const
  MaxRaw = 2000;

Var
  RawL : Array[0..MaxRaw - 1] Of String;
  RawN : LongInt;

{ lignes du fichier, octets tels quels (UTF-8 garde) }
Procedure RawLoad(Name : String);
Var H, R, K : LongInt; Bf : Array[0..4095] Of Byte; L : String;
Begin
  RawN := 0;
  If Not FOpenRead(Name, H) Then Exit;
  L := '';
  Repeat
    R := 0;
    R := FRead(H, LongInt(@Bf), SizeOf(Bf));
    For K := 0 To R - 1 Do
      If Bf[K] = 10 Then
      Begin
        If RawN < MaxRaw Then
        Begin
          RawL[RawN] := L; Inc(RawN);
        End;
        L := '';
      End
      Else If (Bf[K] <> 13) And (Length(L) < 255) Then L := L + Chr(Bf[K]);
  Until R <= 0;
  If (L <> '') And (RawN < MaxRaw) Then
  Begin
    RawL[RawN] := L; Inc(RawN);
  End;
  FClose(H);
End;

Procedure RawSave(Name : String);
Var H, K : LongInt;
Begin
  If Not FCreate(Name, H) Then Exit;
  For K := 0 To RawN - 1 Do FPut(H, RawL[K] + #10);
  FClose(H);
End;

{ ligne "verbe hash ..." : le hash correspond-il a H (prefixe) ? }
Function TodoIs(L, H : String) : Boolean;
Var W : String; N : LongInt;
Begin
  TodoIs := False;
  If (L = '') Or (L[1] = '#') Then Exit;
  W := Field(L, ' ', 1);
  N := MinI(Length(W), Length(H));
  If N < 4 Then Exit;
  TodoIs := Copy(W, 1, N) = Copy(H, 1, N);
End;

Function TodoLine(L : String) : Boolean;
Begin
  TodoLine := (L <> '') And (L[1] <> '#') And (Pos(' ', L) > 0);
End;

Procedure ZlEdit(Op, Name : String);
Var Ac, H, M, T : String; K, I, J : LongInt;
Begin
  Ac := Field(Op, ':', 0);
  H := Field(Op, ':', 1);
  K := Pos(':', Op);
  M := Copy(Op, K + 1, 255);
  K := Pos(':', M);
  If K > 0 Then M := Copy(M, K + 1, 255) Else M := '';
  If UpStr(BaseName(Name)) = 'GIT-REBASE-TODO' Then
  Begin
    RawLoad(Name);
    I := -1;
    For K := 0 To RawN - 1 Do
      If (I < 0) And TodoIs(RawL[K], H) Then I := K;
    If I < 0 Then Exit;
    If (Ac = 'reword') Or (Ac = 'squash') Or (Ac = 'fixup') Or (Ac = 'drop') Or (Ac = 'edit') Then
      RawL[I] := Ac + Copy(RawL[I], Pos(' ', RawL[I]), 255)
    Else If Ac = 'up' Then
    Begin
      J := I + 1;
      While (J < RawN) And Not TodoLine(RawL[J]) Do Inc(J);
      If J < RawN Then
      Begin
        T := RawL[I]; RawL[I] := RawL[J]; RawL[J] := T;
      End;
    End
    Else If Ac = 'down' Then
    Begin
      J := I - 1;
      While (J >= 0) And Not TodoLine(RawL[J]) Do Dec(J);
      If J >= 0 Then
      Begin
        T := RawL[I]; RawL[I] := RawL[J]; RawL[J] := T;
      End;
    End
    Else If Ac = 'fixupto' Then
    Begin
      { dernier commit (le fixup! cree juste avant) apres la ligne I }
      J := RawN - 1;
      While (J > I) And Not TodoLine(RawL[J]) Do Dec(J);
      If J > I + 1 Then
      Begin
        T := 'fixup' + Copy(RawL[J], Pos(' ', RawL[J]), 255);
        For K := J DownTo I + 2 Do RawL[K] := RawL[K - 1];
        RawL[I + 1] := T;
      End
      Else If J = I + 1 Then RawL[J] := 'fixup' + Copy(RawL[J], Pos(' ', RawL[J]), 255);
    End;
    RawSave(Name);
  End
  Else If (Ac = 'reword') And (M <> '') Then
  Begin
    RawLoad(M);
    If RawN > 0 Then RawSave(Name);
  End;
End;

{ ==================================================================== }
{ Ligne de commande, essai, programme principal                          }
{ ==================================================================== }

Const
  MaxArg = 16;

Var
  ArgN : LongInt;
  Args : Array[0..MaxArg - 1] Of String;

{ arguments decoupes comme git (guillemets doubles, \") ; Args[0] : le
  programme }
Procedure ParseCmdLine;
Var P, C, Q : LongInt; S : String; InQ, Any : Boolean;
Begin
  ArgN := 0;
  P := KGetCommandLine;
  If P = 0 Then
  Begin
    Args[0] := ParamStr(0); ArgN := 1;
    For C := 1 To ParamCount Do
      If ArgN < MaxArg Then
      Begin
        Args[ArgN] := ParamStr(C); Inc(ArgN);
      End;
    Exit;
  End;
  Repeat
    While (RdB(P) = 32) Or (RdB(P) = 9) Do Inc(P);
    If RdB(P) = 0 Then Break;
    S := ''; InQ := False; Any := False;
    While RdB(P) <> 0 Do
    Begin
      C := RdB(P);
      If ((C = 32) Or (C = 9)) And Not InQ Then Break;
      If (C = 92) And (RdB(P + 1) = 34) Then
      Begin
        If Length(S) < 255 Then S := S + '"';
        P := P + 2; Any := True;
      End
      Else If C = 34 Then
      Begin
        InQ := Not InQ; Any := True; Inc(P);
      End
      Else
      Begin
        If Length(S) < 255 Then S := S + Chr(C);
        Any := True;
        Inc(P);
      End;
    End;
    If (Any Or (S <> '')) And (ArgN < MaxArg) Then
    Begin
      Args[ArgN] := S; Inc(ArgN);
    End;
  Until False;
End;

Procedure Help;
Begin
  WriteLn(ZlName, ' ', ZlVersion, ' - interface texte de git en panneaux (dans l''esprit de lazygit)');
  WriteLn;
  WriteLn('LAZYGIT [chemin] [-p chemin] [-h] [-v] [/TEST [/KEYS:touches]]');
  WriteLn;
  WriteLn('  chemin, -p chemin, --path chemin   dossier du d'#130'p'#147't git (sinon le dossier courant)');
  WriteLn('  -h, --help, /?                      cette aide');
  WriteLn('  -v, --version                       version');
  WriteLn('  /TEST                               essai : '#130'tat des panneaux et '#130'cran 80 x 25 en texte');
  WriteLn('  /KEYS:touches                       touches simul'#130'es pendant /TEST (~E Entr'#130'e, ~X Echap,');
  WriteLn('                                      ~_ espace, ~T Tab, ~U ~D ~L ~R fl'#138'ches)');
  WriteLn;
  WriteLn('Panneaux : 1 Statut, 2 Fichiers, 3 Branches, 4 Commits, 5 Remise ; ? : raccourcis.');
  WriteLn('Fichiers : <espace> indexer, a tout, c commit, d abandonner, s remiser, <entr'#130'e> lignes.');
  WriteLn('Branches : <espace> extraire, n nouvelle, M fusionner, r rebaser, d supprimer.');
  WriteLn('Commits  : <entr'#130'e> fichiers, g remise '#133' z'#130'ro, C/V cherry-pick, s squash, r reformuler.');
  WriteLn('Partout  : p tirer, P pousser, f r'#130'cup'#130'rer, z annuler, / filtrer, x menu, q quitter.');
  WriteLn;
  WriteLn('Fonctionne en session plein '#130'cran, en Fen'#136'tre OS/2 et en session SSH (SSHSRV).');
End;

{ /TEST : panneaux et ecran en texte }
Procedure TestDump;
Var K, Y, X, C : LongInt; S : String;
Begin
  WriteLn(ZlName, ' ', ZlVersion, ' - essai (/TEST)');
  If GitExe <> GitOrig Then WriteLn('git        : ', GitOrig, ' (copie d', #130, 'compress', #130, 'e : ', GitExe, ')')
  Else WriteLn('git        : ', GitExe);
  WriteLn('D'#130'p'#147't      : ', RepoDir, ' (', RepoName, ')');
  WriteLn('Branche    : ', CurBranch, '  amont=', Upstream, '  avance=', Ahead, '  retard=', Behind);
  WriteLn('[2] Fichiers (', FlN, ')');
  For K := 0 To FlN - 1 Do WriteLn('  ', Fl[K].XY, ' ', Fl[K].Path);
  WriteLn('[3] Branches locales (', BrN, ')');
  For K := 0 To BrN - 1 Do WriteLn('  ', PadR(Br[K].Rec, 4), Br[K].Name, '  ', Br[K].Up, ' ', Br[K].Track);
  WriteLn('    Distants (', RmN, ')');
  For K := 0 To RmN - 1 Do WriteLn('  ', Rm[K].Name, ' ', Rm[K].Url);
  WriteLn('    Etiquettes (', TgN, ')');
  For K := 0 To TgN - 1 Do WriteLn('  ', Tg[K].Name, ' ', Tg[K].Subj);
  WriteLn('[4] Commits (', CmN, ')');
  For K := 0 To MinI(CmN, 12) - 1 Do
    WriteLn('  ', Cm[K].Hash, ' ', PadR(Initials(Cm[K].Author), 3), PadR(Cm[K].Date, 4), Cm[K].Refs, ' | ', Cm[K].Subj);
  WriteLn('    Reflog (', RlN, ')');
  For K := 0 To MinI(RlN, 6) - 1 Do WriteLn('  ', Rl[K].Hash, ' ', Rl[K].Sel, ' ', Rl[K].Subj);
  WriteLn('[5] Remise (', StN, ')');
  For K := 0 To StN - 1 Do WriteLn('  ', St[K].Name, ' ', St[K].Msg);
  WriteLn('Journal des commandes (', LogN, ')');
  For K := 0 To LogN - 1 Do WriteLn('  ', LogL[K].S);
  WriteLn('Ecran (', TxW, ' x ', TxH, ') :');
  For Y := 0 To TxH - 1 Do
  Begin
    S := '';
    For X := 0 To TxW - 1 Do
    Begin
      C := TxScr[Y * TxW + X] And 255;
      If C = 24 Then C := Ord('^')
      Else If C = 25 Then C := Ord('v')
      Else If C < 32 Then C := Ord(' ');
      S := S + Chr(C);
    End;
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    WriteLn(S);
  End;
End;

Procedure MainLoop;
Var LastKey, LastAuto, K : LongInt;
Begin
  QuitReq := False;
  LastKey := KTicks; LastAuto := KTicks;
  UpdateMain;
  Render; TxFlush;
  While Not QuitReq Do
  Begin
    If KeyAvail Then
    Begin
      K := KeyGet;
      If TestKeysOn And TestEnd Then QuitReq := True
      Else
      Begin
        HandleKey(K);
        LastKey := KTicks;
        If TestKeysOn Then UpdateMain;
        If Not KeyAvail Then
        Begin
          Render; TxFlush;
        End;
      End;
    End
    Else If MainDirty And (KTicks - LastKey >= 80) Then
    Begin
      UpdateMain;
      Render; TxFlush;
    End
    Else If (KTicks - LastKey > 10000) And (KTicks - LastAuto > 10000) Then
    Begin
      { rafraichissement automatique (comme lazygit) quand rien ne bouge }
      LastAuto := KTicks;
      Refresh(rsFiles);
      UpdateMain;
      Render; TxFlush;
    End
    Else Dummy := DosSleep(15);
  End;
End;

Procedure Main;
Var K : LongInt; A, U, Path, EdOp, EdFile, Keys : String; FHelp, FVer : Boolean;
Begin
  InitCp;
  ParseCmdLine;
  FHelp := False; FVer := False; Path := ''; EdOp := ''; EdFile := ''; Keys := '';
  TestMode := False; TestKeysOn := False; TestEnd := False; TestQ := '';
  K := 1;
  While K < ArgN Do
  Begin
    A := Args[K];
    U := UpStr(A);
    If (U = '-H') Or (U = '--HELP') Or (U = '/?') Or (U = '-?') Or (U = '/H') Then FHelp := True
    Else If (U = '-V') Or (U = '--VERSION') Then FVer := True
    Else If (U = '/TEST') Or (U = '-TEST') Or (U = '--TEST') Then TestMode := True
    Else If StartsWith(U, '/KEYS:') Then Keys := Copy(A, 7, 255)
    Else If StartsWith(A, '--zl-edit=') Then EdOp := Copy(A, 11, 255)
    Else If ((U = '-P') Or (U = '--PATH')) And (K + 1 < ArgN) Then
    Begin
      Path := Args[K + 1]; Inc(K);
    End
    Else If StartsWith(U, '--PATH=') Then Path := Copy(A, 8, 255)
    Else If (A <> '') And (A[1] <> '-') And (A[1] <> '/') Then
    Begin
      If EdOp <> '' Then EdFile := A Else Path := A;
    End;
    Inc(K);
  End;
  If EdOp <> '' Then
  Begin
    { appele par git rebase -i comme editeur }
    If EdFile <> '' Then ZlEdit(EdOp, EdFile);
    Halt(0);
  End;
  If FHelp Then
  Begin
    Help;
    Exit;
  End;
  If FVer Then
  Begin
    WriteLn(ZlName, ' version ', ZlVersion, ' (OS2-Zero)');
    Exit;
  End;
  SelfExe := 'C:\LAZYGIT.EXE';
  If (ArgN > 0) And (Pos(':\', Args[0]) = 2) Then
  Begin
    A := Args[0];
    If Pos('.', BaseName(A)) = 0 Then A := A + '.EXE';
    If FExists(A) Then SelfExe := A;
  End;
  GitExe := FindGit;
  If GitExe = '' Then
  Begin
    WriteLn(ZlName, ' : GIT.EXE introuvable (C:\, D:\ ou le PATH). Installez le composant qui contient Zero Git.');
    Halt(1);
  End;
  PickTmp;
  PrepGit(TmpDir);
  { un GIT.EXE plus ancien ne connait pas --stderr-to-stdout : sans
    l'option, ses messages d'erreur vont a l'ecran }
  GitOpt := '--stderr-to-stdout ';
  TxtInit(GOut);
  If Git('version', '') <> 0 Then GitOpt := '';
  If CanWrite('C:\') Then IniName := 'C:\LAZYGIT.INI' Else IniName := TmpDir + 'LAZYGIT.INI';
  If Path <> '' Then StartDir := FullPath(Path) Else StartDir := CurDirStr;
  TxtInit(GOut); TxtInit(MainT); TxtInit(Main2T); TxtInit(StgT);
  LogN := 0; LogScroll := 0; ShowLog := True; InRepo := False;
  Focus := pnFiles; ScrMode := 0; PickN := 0; RedoN := 0;
  For K := 0 To 4 Do
  Begin
    PSel[K] := 0; PTop[K] := 0; PTab[K] := 0; Filter[K] := ''; FMapN[K] := 0;
  End;
  RemoteView := ''; CfOn := False; LogRef := ''; StgOn := False; MainKey := ''; InfoMsg := '';
  LogAdd(ZlName + ' ' + ZlVersion + ' : journal des commandes git.', aDim);
  LogAdd('@ : options du journal, ? : raccourcis.', aDim);
  If TestMode Then
  Begin
    TestKeysOn := True;
    TestQ := Keys;
    TxW := 80; TxH := 25; TxAnsi := False;
    TxClear;
    If Not OpenRepo(StartDir) Then
    Begin
      WriteLn(ZlName, ' /TEST : ', StartDir, ' n''est pas un d'#130'p'#147't git.');
      Halt(1);
    End;
    Refresh(rsAll);
    If Keys <> '' Then MainLoop;
    UpdateMain;
    Render;
    TestDump;
    Exit;
  End;
  TxAnsi := TxIsTerm;
  TxInit;
  If Not OpenRepo(StartDir) Then
    If Not ChooseRepo('Pas un d'#130'p'#147't git : ' + Ellip(StartDir, 40)) Then
    Begin
      TxDone;
      Exit;
    End;
  Refresh(rsAll);
  MainLoop;
  TxDone;
  Dummy := DosDelete(Z(OutName));
  Dummy := DosDelete(Z(MsgName));
  Dummy := DosDelete(Z(PatchName));
End;

BEGIN
  Main;
END.

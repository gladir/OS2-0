{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HTOP - visualiseur interactif des processus en mode texte,
                a la facon de htop (Linux) : jauges du processeur, de la
                memoire et de l'echange, taches, charge moyenne, liste des
                processus triable, recherche, filtre, arbre, priorite,
                arret ; plein ecran, fenetre OS/2 et session SSH.
}

Program Htop;

{$R-,S-,I-}

{ Compilation : OS2PC HTOP.PAS   (produit HTOP.EXE)

  HTOP reprend l'apparence et les touches de htop (Hisham Muhammad), le
  visualiseur de processus des systemes Unix, pour OS2-Zero :

    - en haut a gauche, une jauge par processeur ("1[|||   2,6%]" : vert
      le temps des programmes, rouge celui du noyau), la memoire ("Mem" :
      vert la memoire utilisee, bleu le tas du noyau, jaune les fichiers en
      memoire) et l'echange ("Ech") ; en haut a droite, les taches
      (processus, fils, processus actifs), la charge moyenne sur 1, 5 et
      15 minutes et le temps depuis le demarrage (en option : l'horloge) ;
    - l'en-tete des colonnes (noir sur vert, la colonne du tri en noir
      sur cyan), puis un processus par ligne : PID, USER, PRI, NI, VIRT,
      RES, SHR, S, CPU%, MEM%, TIME+, Commande (en option PPID, NLWP et
      SESN) ; la ligne choisie en surbrillance cyan, les milliers de Ko en
      cyan, le nom du programme en evidence ;
    - en bas, la barre des touches : le numero sur fond noir, le libelle
      sur fond cyan (F1Aide F2Config F3Cherche F4Filtre F5Arbre F6Tri
      F7Nice- F8Nice+ F9Tuer F10Quitter).

  Touches (comme htop) :
    Haut, Bas, Pg.prec., Pg.suiv., Debut, Fin   choisir un processus
    Gauche, Droite       defilement horizontal de la liste
    F1, h, ?             aide
    F2, S, C             configuration (jauges, affichage, couleurs,
                         colonnes ; gardee dans C:\HTOP.CFG ou D:\HTOP.CFG)
    F3, /                recherche incrementale (F3 : suivant, Maj+F3 :
                         precedent, Entree ou Echap : fin)
    F4, \                filtre (Entree : garder, Echap : effacer)
    F5, t                vue arborescente (parent et enfants) ; + et -
                         deplient et replient une branche
    F6, <, >, .          trier par une colonne (panneau "Trier par")
    P, M, T, N           trier par CPU%, MEM%, TIME+, PID ; I inverse
    F7, ]                Nice - : priorite plus haute
    F8, [                Nice + : priorite plus basse
    F9, k                envoyer un signal (panneau : SIGTERM, SIGKILL,
                         SIGHUP, SIGINT, SIGQUIT : le processus est arrete)
    Espace, c, U         marquer un processus (c : avec ses enfants),
                         tout demarquer ; F9 agit sur les processus marques
    u                    n'afficher que les processus d'un utilisateur
    K                    montrer ou cacher le noyau (OS2KRNL, PID 0)
    p                    chemin complet ou nom du programme
    Z                    figer l'affichage (pause)
    #                    cacher ou montrer les jauges
    0 a 9                aller au PID tape
    Ctrl+L               redessiner l'ecran
    F10, q               quitter

  Ligne de commande (comme htop) :
    HTOP [-d delai] [-s colonne] [-u [utilisateur]] [-p pid[,pid...]]
         [-t] [-C] [-F filtre] [--readonly] [-h] [-v] [/TEST]

  D'ou viennent les chiffres :
    - KrnTaskCtl 34 (etat du systeme, comme le Gestionnaire des taches) :
      tops de la minuterie (100 Hz) depuis le demarrage, tops inactifs,
      tops du noyau, memoire physique, memoire libre, tas du noyau,
      fichiers en memoire, nombre de fils ;
    - KrnTaskCtl 35 (un processus par entree de la table, 64 entrees) :
      PID (numero de serie du processus), PID du parent, nombre de fils,
      tops du processeur, memoire (fenetre du processus, blocs du tas,
      grands blocs), session, image, nom, chemin et, depuis HTOP, la
      classe de priorite (octet 224) ;
    - KrnTaskCtl 38 (ajoute pour HTOP) : change la classe de priorite
      d'un autre processus (DosSetPriority ne change que la sienne) ;
    - KrnSesCtl 7 : titre des sessions (les sessions de SSHSRV s'appellent
      "SSH utilisateur (adresse)" : USER = cet utilisateur) ;
    - DosKillProcess : arret d'un processus (F9).
  OS2-Zero n'a ni utilisateurs Unix, ni valeur "nice", ni fichier
  d'echange, ni charge moyenne :
    - USER : l'utilisateur SSH pour les sessions de SSHSRV, "system" pour
      le noyau, "root" pour les autres (systeme a un seul utilisateur) ;
    - PRI et NI : la classe de priorite d'OS/2 traduite en valeur nice
      (temps libre 19, normale 0, serveur de premier plan -10, temps
      critique -20) ; PRI = 20 + NI ; F7 et F8 passent d'une classe a
      l'autre ;
    - Ech (Swp) : toujours 0 (toute la memoire est physique) ;
    - charge moyenne : calculee par HTOP, moyennes glissantes
      exponentielles (1, 5 et 15 minutes, comme Linux) de l'utilisation du
      processeur, partant de la moyenne depuis le demarrage ;
    - S : R (actif pendant la derniere mesure) ou S (en attente) ;
    - VIRT : la fenetre de 4 Mo du processus (ou sa memoire si elle est
      plus grande) ; RES : sa memoire ; SHR : 0 (les DLL sont communes a
      tous les processus et ne sont comptees pour aucun) ;
    - un seul processeur (QSV_NUMPROCESSORS = 1).

  Ecran : VIOCALLS (VioWrtCellStr, seulement les lignes changees) en
  session plein ecran et dans une fenetre OS/2 (PMVIOP.DLL), a la taille de
  la session (VioGetMode, 80 x 25 au moins) ; dans un terminal (session SSH
  de SSHSRV, console serie COM1 : KrnSesCtl 30), sequences ANSI ecrites sur
  la sortie standard (ESC[ligne;colonneH, ESC[0;3x;4xm), seulement pour les
  cellules changees, comme North Commander en mode texte : le noyau les
  transmet au terminal (CP850 -> UTF-8). La taille d'un terminal est
  celle de l'ecran de la session (VioGetMode), que SSHSRV regle d'apres
  la fenetre du client (pty-req, window-change : KrnSesCtl 33, 80 x 25 a
  160 x 64) ; les variables COLUMNS et LINES (SET LINES=40) la
  remplacent ; la console serie reste en 80 x 25 (demande 403 : avant,
  HTOP prenait toujours 80 x 25 dans un terminal). L'ecran alterne du terminal (ESC[?1049h) garde ce qui
  etait affiche avant HTOP.
  Clavier : KbdCharIn sans attente (le noyau traduit les sequences du
  terminal, ESC[11~, ESC OP..., en touches), attente par DosSleep(10)
  jusqu'au prochain rafraichissement (1,5 s par defaut, -d).
  /TEST : deux mesures, l'ecran rendu en texte sur la sortie, puis des
  essais du tri, du filtre et de l'arbre (console serie : essai
  automatise).

  Defauts d'OS2PC contournes : pas de variable locale nommee Continue ;
  pas d'appel de fonction dans l'indice d'une affectation de tableau ; une
  fonction ne lit jamais son propre nom (variable locale R). }

Const
  HtopVer = '1.0';
  MAXW = 200; MAXH = 100; MAXC = 20000;
  MAXP = 80;
  NCOL = 15;
  MAXLN = 600;

  { touches : caractere (1 a 255) ou 256 + code de balayage }
  KUP = 328; KDOWN = 336; KLEFT = 331; KRIGHT = 333; KHOME = 327; KEND = 335;
  KPGUP = 329; KPGDN = 337; KDEL = 339; KINS = 338;
  KF1 = 315; KF2 = 316; KF3 = 317; KF4 = 318; KF5 = 319; KF6 = 320;
  KF7 = 321; KF8 = 322; KF9 = 323; KF10 = 324; KSF3 = 342;
  KESC = 27; KENTER = 13; KBS = 8; KTAB = 9;

  { couleurs logiques }
  CL_NORM = 0; CL_LABEL = 1; CL_BRACKET = 2; CL_BARUSR = 3; CL_BARSYS = 4;
  CL_MEMBUF = 5; CL_MEMCACHE = 6; CL_SHADOW = 7; CL_VALUE = 8; CL_RUN = 9;
  CL_HEAD = 10; CL_HEADSORT = 11; CL_SEL = 12; CL_FKEY = 13; CL_FLABEL = 14;
  CL_BASE = 15; CL_MEG = 16; CL_GIG = 17; CL_RSTATE = 18; CL_TAG = 19;
  CL_HIPRIO = 20; CL_LOPRIO = 21; CL_FAIL = 22; CL_TITLE = 23; CL_TREE = 24;
  CL_UNFOCUS = 25;
  NCL = 26;
  ClrTab : Array[0..NCL - 1] Of Byte = (
    $07, $03, $0F, $02, $04, $09, $06, $08, $0F, $0A,
    $20, $30, $30, $07, $30, $0B, $03, $02, $0A, $0E,
    $04, $02, $47, $20, $03, $70);
  MonoTab : Array[0..NCL - 1] Of Byte = (
    $07, $07, $0F, $07, $07, $07, $07, $07, $0F, $0F,
    $70, $70, $70, $07, $70, $0F, $07, $07, $0F, $0F,
    $07, $07, $70, $70, $07, $0F);

  { colonnes }
  ColTitle : Array[0..NCOL - 1] Of String[8] = (
    'PID', 'PPID', 'USER', 'PRI', 'NI', 'VIRT', 'RES', 'SHR', 'S', 'CPU%',
    'MEM%', 'TIME+', 'NLWP', 'SESN', 'Commande');
  ColW : Array[0..NCOL - 1] Of Byte = (5, 5, 9, 3, 3, 5, 5, 5, 1, 4, 4, 8, 4, 4, 0);
  ColRight : Array[0..NCOL - 1] Of Byte = (1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0);
  ColKey : Array[0..NCOL - 1] Of String[12] = (
    'PID', 'PPID', 'USER', 'PRIORITY', 'NICE', 'M_VIRT', 'M_RESIDENT', 'M_SHARE',
    'STATE', 'PERCENT_CPU', 'PERCENT_MEM', 'TIME', 'NLWP', 'SESSION', 'COMM');
  ColDesc : Array[0..NCOL - 1] Of String[40] = (
    'PID - num'#130'ro du processus', 'PPID - PID du parent', 'USER - utilisateur',
    'PRI - priorit'#130, 'NI - valeur nice', 'VIRT - espace d''adressage',
    'RES - m'#130'moire r'#130'sidente', 'SHR - m'#130'moire partag'#130'e',
    'S - '#130'tat (R, S)', 'CPU% - processeur', 'MEM% - m'#130'moire',
    'TIME+ - temps du processeur', 'NLWP - nombre de fils', 'SESN - session',
    'Commande - programme');
  ColDef : Array[0..NCOL - 1] Of Byte = (1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1);

  { jauges : 0 processeur, 1 memoire, 2 echange, 3 taches, 4 charge,
    5 temps de fonctionnement, 6 horloge }
  NMET = 7;
  MetName : Array[0..NMET - 1] Of String[24] = (
    'Processeur (CPU)', 'M'#130'moire (Mem)', #144'change (Swp)', 'T'#131'ches',
    'Charge moyenne', 'En marche depuis', 'Horloge');
  MetKey : Array[0..NMET - 1] Of String[8] = ('CPU', 'MEM', 'SWP', 'TASKS', 'LOAD', 'UPTIME', 'CLOCK');
  MetDef : Array[0..NMET - 1] Of Byte = (1, 1, 1, 1, 1, 1, 0);

  { signaux (F9) }
  NSIG = 5;
  SigNum : Array[0..NSIG - 1] Of Byte = (15, 9, 1, 2, 3);
  SigName : Array[0..NSIG - 1] Of String[8] = ('SIGTERM', 'SIGKILL', 'SIGHUP', 'SIGINT', 'SIGQUIT');

  { delais proposes (dixiemes de seconde) }
  NDLY = 8;
  DlyTab : Array[0..NDLY - 1] Of Byte = (5, 10, 15, 20, 30, 50, 100, 200);

  { modes }
  MD_LIST = 0; MD_SEARCH = 1; MD_FILTER = 2; MD_PANEL = 3; MD_HELP = 4; MD_SETUP = 5;
  PN_SORT = 1; PN_KILL = 2; PN_USER = 3;

Type
  TIdx = Array[0..MAXP - 1] Of LongInt;
  PIdx = ^TIdx;

Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KGetPid : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';
Function VioWrtCellStr(PCells, Cb, Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioReadCellStr(PBuf, PCb, Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioReadCellStr';
Function VioSetCurPos(Row, Col, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function VioGetCurPos(PRow, PCol, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetCurPos';
Function VioSetCurType(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function VioGetMode(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetMode';
Function KbdCharIn(P, Wait, H : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';

Var
  Dummy : LongInt;
  { ecran }
  ScrW, ScrH : LongInt;
  Scr, Shown, UsrScr : Array[0..MAXC - 1] Of Word;
  UsrRow, UsrCol : LongInt;
  Ansi, MonoOn, TestMode, RoMode : Boolean;
  OutB : Array[0..8191] Of Byte;
  OutN, AnX, AnY, AnA : LongInt;
  { ligne en construction }
  LnC : Array[0..MAXLN - 1] Of Char;
  LnA : Array[0..MAXLN - 1] Of Byte;
  LnN : LongInt;
  { systeme }
  SysI : Array[0..15] Of LongInt;
  PB : Array[0..63] Of LongInt;
  SesInfo : Array[0..31] Of LongInt;
  SesTitle : Array[0..15] Of String[48];
  OldSer, OldCpu : Array[0..63] Of LongInt;
  LastT, LastIdle, LastKrn, LastSys, Samples : LongInt;
  CpuT, KrnT, SysT : LongInt;      { dixiemes de pour cent }
  MemTotKb, MemUsedKb, MemBufKb, MemCacheKb : LongInt;
  NThr, NRun, NProcs : LongInt;
  Load : Array[0..2] Of Real;
  MyPid : LongInt;
  { processus }
  NP : LongInt;
  PrPid, PrPpid, PrThr, PrTime, PrRes, PrSes, PrImg, PrCls, PrCpu : Array[0..MAXP - 1] Of LongInt;
  PrKern : Array[0..MAXP - 1] Of Boolean;
  PrName : Array[0..MAXP - 1] Of String[63];
  PrPath : Array[0..MAXP - 1] Of String[127];
  PrUser : Array[0..MAXP - 1] Of String[16];
  { liste affichee }
  NV : LongInt;
  Vis : Array[0..MAXP - 1] Of LongInt;
  VisPre : Array[0..MAXP - 1] Of String[48];
  Shw, Done_ : Array[0..MAXP - 1] Of Boolean;
  SelIdx, SelPid, TopIdx, HScroll : LongInt;
  TagPid : Array[0..MAXP - 1] Of LongInt;
  NTag : LongInt;
  ColPid : Array[0..MAXP - 1] Of LongInt;
  NCollapsed : LongInt;
  PidF : Array[0..31] Of LongInt;
  NPidF : LongInt;
  UserF, FilterS, SearchS, PidTyped : String;
  PidTypedT : LongInt;
  SearchFail : Boolean;
  { reglages }
  ColOn : Array[0..NCOL - 1] Of Boolean;
  MetOn : Array[0..NMET - 1] Of Boolean;
  SortCol : LongInt;
  SortDesc, TreeView, ShowKernel, FullPath, HiBase, HideMeters, Paused : Boolean;
  DlyDs : LongInt;                 { dixiemes de seconde }
  CfgName : String;
  { interface }
  Mode, Panel, PanSel, PanN, PanTop : LongInt;
  PanItem : Array[0..31] Of String[24];
  PanTitle : String[24];
  SetCat, SetSel, SetFocus : LongInt;
  Msg : String;
  MsgUntil : LongInt;
  Quit : Boolean;
  ListY, ListH : LongInt;
  ZBuf : Array[0..299] Of Byte;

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

Function RdB(A : LongInt) : LongInt;
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Function GetZ(A : LongInt; Max : LongInt) : String;
Var S : String; K, B : LongInt;
Begin
  S := '';
  K := 0;
  While K < Max Do
  Begin
    B := RdB(A + K);
    If B = 0 Then Break;
    S := S + Chr(B);
    Inc(K);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
End;

Function RPad(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := ' ' + S;
  RPad := S;
End;

Function LPad(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := S + ' ';
  If Length(S) > W Then S := Copy(S, 1, W);
  LPad := S;
End;

Function Z2(V : LongInt) : String;
Begin
  If V < 10 Then Z2 := '0' + IStr(V) Else Z2 := IStr(V);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

{ dixiemes -> "2,6" }
Function Dec1(V : LongInt) : String;
Begin
  If V < 0 Then V := 0;
  Dec1 := IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

{ centiemes -> "0,14" }
Function Dec2(V : LongInt) : String;
Begin
  If V < 0 Then V := 0;
  Dec2 := IStr(V Div 100) + ',' + Z2(V Mod 100);
End;

Function Attr(C : LongInt) : LongInt;
Begin
  If MonoOn Then Attr := MonoTab[C] Else Attr := ClrTab[C];
End;

Function EnvStr(N : String) : String;
Var P : LongInt;
Begin
  EnvStr := '';
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then
    If P <> 0 Then EnvStr := GetZ(P, 200);
End;

Function StrNum(S : String; Var V : LongInt) : Boolean;
Var C : Integer;
Begin
  Val(S, V, C);
  StrNum := (C = 0) And (S <> '');
End;

{ ==================================================================== }
{ Ecran : cellules en memoire, VIO ou sequences ANSI                    }
{ ==================================================================== }

Procedure ClearScr;
Var K : LongInt;
Begin
  For K := 0 To ScrW * ScrH - 1 Do Scr[K] := $0720;
End;

Procedure PutC(X, Y : LongInt; C : Char; A : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= ScrW) Or (Y >= ScrH) Then Exit;
  Scr[Y * ScrW + X] := (A Shl 8) Or Ord(C);
End;

Procedure PutS(X, Y : LongInt; S : String; A : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PutC(X + K - 1, Y, S[K], A);
End;

Procedure FillRow(Y, X1, X2, A : LongInt);
Var X : LongInt;
Begin
  For X := X1 To X2 Do PutC(X, Y, ' ', A);
End;

Procedure OutFlush;
Var A : LongInt;
Begin
  A := 0;
  If OutN > 0 Then Dummy := DosWrite(1, LongInt(@OutB), OutN, LongInt(@A));
  OutN := 0;
End;

Procedure OutC(C : LongInt);
Begin
  If OutN >= SizeOf(OutB) Then OutFlush;
  OutB[OutN] := C And 255;
  Inc(OutN);
End;

Procedure OutS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do OutC(Ord(S[K]));
End;

{ attribut VGA -> SGR (l'ordre des couleurs ANSI est l'inverse du VGA) }
Function Sgr(A : LongInt) : String;
Const AnsiC : Array[0..7] Of Byte = (0, 4, 2, 6, 1, 5, 3, 7);
Var F, B : LongInt;
Begin
  F := AnsiC[A And 7]; B := AnsiC[(A Shr 4) And 7];
  If (A And 8) <> 0 Then F := F + 90 Else F := F + 30;
  Sgr := #27'[0;' + IStr(F) + ';' + IStr(B + 40) + 'm';
End;

Procedure Invalidate;
Var K : LongInt;
Begin
  For K := 0 To MAXC - 1 Do Shown[K] := $FFFF;
  AnX := -1; AnY := -1; AnA := -1;
End;

Procedure FlushAnsi;
Var Y, X, I, C, A, Last : LongInt;
Begin
  Last := ScrW * ScrH - 1;
  For Y := 0 To ScrH - 1 Do
    For X := 0 To ScrW - 1 Do
    Begin
      I := Y * ScrW + X;
      If (Scr[I] <> Shown[I]) And (I <> Last) Then
      Begin
        If (AnX <> X) Or (AnY <> Y) Then OutS(#27'[' + IStr(Y + 1) + ';' + IStr(X + 1) + 'H');
        A := (Scr[I] Shr 8) And 255;
        If A <> AnA Then
        Begin
          OutS(Sgr(A));
          AnA := A;
        End;
        C := Scr[I] And 255;
        If (C < 32) Or (C = 127) Then C := 32;
        OutC(C);
        Shown[I] := Scr[I];
        { apres la derniere colonne, le terminal attend pour passer a la
          ligne : la position est inconnue }
        If X = ScrW - 1 Then
        Begin
          AnX := -1; AnY := -1;
        End
        Else
        Begin
          AnX := X + 1; AnY := Y;
        End;
      End;
    End;
  OutFlush;
End;

Procedure FlushVio;
Var Y, X, B : LongInt; Same : Boolean;
Begin
  For Y := 0 To ScrH - 1 Do
  Begin
    B := Y * ScrW;
    Same := True;
    For X := 0 To ScrW - 1 Do
      If Scr[B + X] <> Shown[B + X] Then Same := False;
    If Not Same Then
    Begin
      Dummy := VioWrtCellStr(LongInt(@Scr[B]), ScrW * 2, Y, 0, 0);
      For X := 0 To ScrW - 1 Do Shown[B + X] := Scr[B + X];
    End;
  End;
  { curseur cache ; une fenetre OS/2 (PMVIOP) le dessine quand meme : il
    va dans la derniere cellule, celle de la barre des touches }
  Dummy := VioSetCurPos(ScrH - 1, ScrW - 1, 0);
End;

Procedure ScrFlush;
Begin
  If TestMode Then Exit;
  If Ansi Then FlushAnsi Else FlushVio;
End;

Procedure CurShape(Hide : Boolean);
Var C : Array[0..3] Of Word;
Begin
  C[0] := 14; C[1] := 15; C[2] := 1; C[3] := 0;
  If Hide Then C[3] := $FFFF;
  Dummy := VioSetCurType(LongInt(@C), 0);
End;

{ la session est-elle un terminal (SSH, console serie) ? KrnSesCtl 30 ;
  un noyau plus ancien rend 0 : le titre de la session (comme NC) }
Function IsTerm : Boolean;
Var T : String; S : LongInt;
Begin
  IsTerm := True;
  If KSes(30, 0, 0) = 1 Then Exit;
  IsTerm := False;
  S := KSes(1, 0, 0);
  If (S < 0) Or (S > 15) Then Exit;
  FillChar(SesInfo, SizeOf(SesInfo), 0);
  If KSes(7, S, LongInt(@SesInfo)) = 0 Then Exit;
  T := GetZ(LongInt(@SesInfo) + 16, 48);
  If (Copy(T, 1, 4) = 'SSH ') Or (Copy(T, 1, 16) = 'Terminal distant') Then IsTerm := True;
End;

Procedure ScreenSize;
Var Md : Array[0..17] Of Word; V : LongInt;
Begin
  ScrW := 80; ScrH := 25;
  If TestMode Then Exit;
  If Ansi Then
  Begin
    { terminal (demande 403) : la taille de l'ecran de la session, que
      SSHSRV donne au noyau d'apres pty-req et window-change (KrnSesCtl
      33) ; COLUMNS et LINES la remplacent si elles sont definies }
    FillChar(Md, SizeOf(Md), 0);
    Md[0] := 12;
    If VioGetMode(LongInt(@Md), 0) = 0 Then
    Begin
      If (Md[2] >= 80) And (Md[2] <= MAXW) Then ScrW := Md[2];
      If (Md[3] >= 24) And (Md[3] <= MAXH) Then ScrH := Md[3];
    End;
    If StrNum(EnvStr('COLUMNS'), V) Then
      If (V >= 80) And (V <= MAXW) Then ScrW := V;
    If StrNum(EnvStr('LINES'), V) Then
      If (V >= 24) And (V <= MAXH) Then ScrH := V;
    If ScrW * ScrH > MAXC Then ScrH := MAXC Div ScrW;
    Exit;
  End;
  FillChar(Md, SizeOf(Md), 0);
  Md[0] := 12;
  If VioGetMode(LongInt(@Md), 0) = 0 Then
  Begin
    If (Md[2] >= 80) And (Md[2] <= MAXW) Then ScrW := Md[2];
    If (Md[3] >= 25) And (Md[3] <= MAXH) Then ScrH := Md[3];
  End;
  If ScrW * ScrH > MAXC Then ScrH := MAXC Div ScrW;
End;

Procedure ScreenInit;
Var Cb, R, C : LongInt;
Begin
  ScreenSize;
  OutN := 0;
  Invalidate;
  If Ansi Then
  Begin
    { ecran alterne du terminal, curseur cache, ecran efface }
    OutS(#27'[?1049h'#27'[?25l'#27'[0m'#27'[2J');
    OutFlush;
  End
  Else
  Begin
    Cb := ScrW * ScrH * 2;
    Dummy := VioReadCellStr(LongInt(@UsrScr), LongInt(@Cb), 0, 0, 0);
    R := 0; C := 0;
    Dummy := VioGetCurPos(LongInt(@R), LongInt(@C), 0);
    UsrRow := R; UsrCol := C;
    CurShape(True);
  End;
End;

Procedure ScreenDone;
Var K : LongInt;
Begin
  If Ansi Then
  Begin
    OutS(#27'[0m'#27'[2J'#27'[H'#27'[?25h'#27'[?1049l');
    OutFlush;
  End
  Else
  Begin
    For K := 0 To ScrW * ScrH - 1 Do Scr[K] := UsrScr[K];
    Invalidate;
    FlushVio;
    Dummy := VioSetCurPos(UsrRow, UsrCol, 0);
    CurShape(False);
  End;
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyPoll : LongInt;
Var Ki : Array[0..15] Of Byte; Ch, Sc, St, R : LongInt;
Begin
  R := 0;
  FillChar(Ki, SizeOf(Ki), 0);
  Dummy := KbdCharIn(LongInt(@Ki), 1, 0);
  If (Ki[2] And $40) <> 0 Then
  Begin
    Ch := Ki[0]; Sc := Ki[1]; St := Ki[4] Or (Ki[5] Shl 8);
    { touches grises : E0h + code de balayage }
    If (Ch = $E0) And (((Ki[2] And 2) <> 0) Or ((Sc >= $47) And (Sc <= $53))) Then Ch := 0;
    If Ch = 0 Then R := 256 + Sc
    Else R := Ch;
    { Maj+F3 }
    If (R = KF3) And ((St And 3) <> 0) Then R := KSF3;
  End;
  KeyPoll := R;
End;

{ attendre une touche au plus Ms millisecondes (0 : aucune) }
Function WaitKey(Ms : LongInt) : LongInt;
Var T0, K : LongInt;
Begin
  T0 := KTicks;
  K := KeyPoll;
  While (K = 0) And (KTicks - T0 < Ms) Do
  Begin
    Dummy := DosSleep(10);
    K := KeyPoll;
  End;
  WaitKey := K;
End;

{ ==================================================================== }
{ Mesures                                                               }
{ ==================================================================== }

Function SesUser(S : LongInt) : String;
Var T, U : String; K : LongInt;
Begin
  U := 'root';
  If (S >= 0) And (S <= 15) Then
  Begin
    T := SesTitle[S];
    If Copy(T, 1, 4) = 'SSH ' Then
    Begin
      U := '';
      K := 5;
      While (K <= Length(T)) And (T[K] <> ' ') Do
      Begin
        U := U + T[K];
        Inc(K);
      End;
      If U = '' Then U := 'ssh';
    End;
  End;
  SesUser := Copy(U, 1, 16);
End;

{ classe de priorite d'OS/2 -> valeur nice }
Function ClsNice(C : LongInt) : LongInt;
Begin
  Case C Of
    1 : ClsNice := 19;
    3 : ClsNice := -20;
    4 : ClsNice := -10;
  Else
    ClsNice := 0;
  End;
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Procedure Sample;
Var T, Dt, D, K, Ser, Cpu, Busy : LongInt; E, N : Real; Nm : String;
Const Per : Array[0..2] Of LongInt = (60, 300, 900);
Begin
  FillChar(SysI, SizeOf(SysI), 0);
  Dummy := KTask(34, LongInt(@SysI), 0, 0);
  T := SysI[0];
  Dt := T - LastT;
  If (Samples > 0) And (Dt > 0) Then
  Begin
    D := SysI[1] - LastIdle;
    CpuT := MaxI(0, MinI(1000, 1000 - (D * 1000 + Dt Div 2) Div Dt));
    D := SysI[2] - LastKrn;
    KrnT := MaxI(0, MinI(CpuT, (D * 1000 + Dt Div 2) Div Dt));
    D := SysI[14] - LastSys;
    SysT := MaxI(0, MinI(CpuT, (D * 1000 + Dt Div 2) Div Dt));
  End
  Else Dt := 0;
  LastT := T; LastIdle := SysI[1]; LastKrn := SysI[2]; LastSys := SysI[14];
  { memoire (comme le Gestionnaire des taches) : disponible = memoire
    libre des processus + tas du noyau libre ; bleu le tas du noyau
    utilise, jaune les fichiers en memoire }
  MemTotKb := SysI[3];
  MemUsedKb := MaxI(0, MemTotKb - (SysI[4] + (SysI[6] - SysI[7]) Div 1024));
  MemBufKb := MinI(MemUsedKb, MaxI(0, (SysI[7] - SysI[8]) Div 1024));
  MemCacheKb := MinI(MemUsedKb - MemBufKb, MaxI(0, SysI[12] Div 1024));
  { sessions }
  For K := 0 To 15 Do
  Begin
    SesTitle[K] := '';
    FillChar(SesInfo, SizeOf(SesInfo), 0);
    If KSes(7, K, LongInt(@SesInfo)) = 1 Then SesTitle[K] := GetZ(LongInt(@SesInfo) + 16, 48);
  End;
  { processus }
  NP := 0; NThr := 0; NRun := 0; NProcs := 0;
  For K := 0 To 63 Do
  Begin
    FillChar(PB, SizeOf(PB), 0);
    If (NP < MAXP - 1) And (KTask(35, K, LongInt(@PB), 0) = 1) Then
    Begin
      Ser := PB[0]; Cpu := PB[3];
      If (Samples > 0) And (OldSer[K] = Ser) Then D := Cpu - OldCpu[K] Else D := 0;
      OldSer[K] := Ser; OldCpu[K] := Cpu;
      PrPid[NP] := Ser; PrPpid[NP] := PB[1]; PrThr[NP] := PB[2]; PrTime[NP] := Cpu;
      PrRes[NP] := PB[4] Div 1024; PrSes[NP] := PB[5]; PrImg[NP] := PB[7];
      PrCls[NP] := PB[56];
      If (PrCls[NP] < 1) Or (PrCls[NP] > 4) Then PrCls[NP] := 2;
      If Dt > 0 Then PrCpu[NP] := MinI(1000, MaxI(0, (D * 1000 + Dt Div 2) Div Dt)) Else PrCpu[NP] := 0;
      PrKern[NP] := False;
      Nm := GetZ(LongInt(@PB) + 96, 127);
      PrPath[NP] := Nm;
      Nm := GetZ(LongInt(@PB) + 32, 63);
      If Nm = '' Then Nm := BaseName(PrPath[NP]);
      If Nm = '' Then Nm := '?';
      PrName[NP] := Nm;
      If PrPath[NP] = '' Then PrPath[NP] := Nm;
      PrUser[NP] := SesUser(PrSes[NP]);
      NThr := NThr + PrThr[NP];
      If (PrCpu[NP] > 0) Or (Ser = MyPid) Then Inc(NRun);
      Inc(NProcs);
      Inc(NP);
    End
    Else OldSer[K] := 0;
  End;
  If NRun < 1 Then NRun := 1;
  { le noyau : PID 0, temps compte par la minuterie (SysTicks), tas du
    noyau qui n'est pas aux processus }
  PrPid[NP] := 0; PrPpid[NP] := -1; PrThr[NP] := 1; PrTime[NP] := SysI[14];
  PrRes[NP] := MaxI(0, (SysI[7] - SysI[8]) Div 1024); PrSes[NP] := -1; PrImg[NP] := 0;
  PrCls[NP] := 3; PrCpu[NP] := SysT; PrKern[NP] := True;
  PrName[NP] := 'OS2KRNL'; PrPath[NP] := 'OS2KRNL'; PrUser[NP] := 'system';
  Inc(NP);
  { charge moyenne : moyennes glissantes de l'utilisation du processeur }
  If (Samples = 0) And (T > 0) Then
  Begin
    Busy := T - SysI[1];
    If Busy < 0 Then Busy := 0;
    N := Busy / T;
    For K := 0 To 2 Do Load[K] := N;
  End
  Else If Dt > 0 Then
  Begin
    N := CpuT / 1000.0;
    For K := 0 To 2 Do
    Begin
      E := Exp(-Dt / (100.0 * Per[K]));
      Load[K] := Load[K] * E + N * (1.0 - E);
      If Load[K] < 0.0001 Then Load[K] := 0.0;
    End;
  End;
  Inc(Samples);
End;

{ ==================================================================== }
{ Liste : filtre, tri, arbre                                            }
{ ==================================================================== }

Function IsTagged(Pid : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsTagged := False;
  For K := 0 To NTag - 1 Do
    If TagPid[K] = Pid Then IsTagged := True;
End;

Procedure SetTag(Pid : LongInt; On_ : Boolean);
Var K, J : LongInt;
Begin
  J := -1;
  For K := 0 To NTag - 1 Do
    If TagPid[K] = Pid Then J := K;
  If On_ And (J < 0) And (NTag < MAXP) Then
  Begin
    TagPid[NTag] := Pid;
    Inc(NTag);
  End
  Else If (Not On_) And (J >= 0) Then
  Begin
    TagPid[J] := TagPid[NTag - 1];
    Dec(NTag);
  End;
End;

Function IsCollapsed(Pid : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsCollapsed := False;
  For K := 0 To NCollapsed - 1 Do
    If ColPid[K] = Pid Then IsCollapsed := True;
End;

Procedure SetCollapsed(Pid : LongInt; On_ : Boolean);
Var K, J : LongInt;
Begin
  J := -1;
  For K := 0 To NCollapsed - 1 Do
    If ColPid[K] = Pid Then J := K;
  If On_ And (J < 0) And (NCollapsed < MAXP) Then
  Begin
    ColPid[NCollapsed] := Pid;
    Inc(NCollapsed);
  End
  Else If (Not On_) And (J >= 0) Then
  Begin
    ColPid[J] := ColPid[NCollapsed - 1];
    Dec(NCollapsed);
  End;
End;

Function CmdText(I : LongInt) : String;
Begin
  If FullPath Then CmdText := PrPath[I] Else CmdText := PrName[I];
End;

Function Passes(I : LongInt) : Boolean;
Var R : Boolean; K : LongInt;
Begin
  R := True;
  If PrKern[I] And Not ShowKernel Then R := False;
  If R And (UserF <> '') Then
    If UpStr(PrUser[I]) <> UpStr(UserF) Then R := False;
  If R And (NPidF > 0) Then
  Begin
    R := False;
    For K := 0 To NPidF - 1 Do
      If PidF[K] = PrPid[I] Then R := True;
  End;
  If R And (FilterS <> '') Then
    If (Pos(UpStr(FilterS), UpStr(PrPath[I])) = 0) And (Pos(UpStr(FilterS), UpStr(PrName[I])) = 0) Then R := False;
  Passes := R;
End;

{ VIRT : la fenetre de 4 Mo du processus (00400000h), ou sa memoire si
  elle est plus grande ; le noyau : sa memoire }
Function VirtKb(I : LongInt) : LongInt;
Begin
  If PrKern[I] Then VirtKb := PrRes[I] Else VirtKb := MaxI(PrRes[I], 4096);
End;

Function ColNum(I, C : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  Case C Of
    0 : R := PrPid[I];
    1 : R := PrPpid[I];
    3 : R := 20 + ClsNice(PrCls[I]);
    4 : R := ClsNice(PrCls[I]);
    5 : R := VirtKb(I);
    6 : R := PrRes[I];
    7 : R := 0;
    8 : If (PrCpu[I] > 0) Or (PrPid[I] = MyPid) Then R := 0 Else R := 1;
    9 : R := PrCpu[I];
    10 : R := PrRes[I];
    11 : R := PrTime[I];
    12 : R := PrThr[I];
    13 : R := PrSes[I];
  End;
  ColNum := R;
End;

{ negatif : A avant B }
Function Cmp(A, B : LongInt) : LongInt;
Var R : LongInt; SA, SB : String;
Begin
  R := 0;
  If (SortCol = 2) Or (SortCol = 14) Then
  Begin
    If SortCol = 2 Then
    Begin
      SA := UpStr(PrUser[A]); SB := UpStr(PrUser[B]);
    End
    Else
    Begin
      SA := UpStr(BaseName(CmdText(A))); SB := UpStr(BaseName(CmdText(B)));
    End;
    If SA < SB Then R := -1 Else If SA > SB Then R := 1;
  End
  Else
  Begin
    If ColNum(A, SortCol) < ColNum(B, SortCol) Then R := -1
    Else If ColNum(A, SortCol) > ColNum(B, SortCol) Then R := 1;
  End;
  If SortDesc Then R := -R;
  If R = 0 Then
    If PrPid[A] < PrPid[B] Then R := -1 Else If PrPid[A] > PrPid[B] Then R := 1;
  Cmp := R;
End;

{ tri par insertion du tableau d'indices a l'adresse A }
Procedure SortIdx(A, N : LongInt);
Var I, J, T : LongInt; Arr : PIdx;
Begin
  Arr := Pointer(A);
  For I := 1 To N - 1 Do
  Begin
    T := Arr^[I];
    J := I - 1;
    While (J >= 0) And (Cmp(Arr^[J], T) > 0) Do
    Begin
      Arr^[J + 1] := Arr^[J];
      Dec(J);
    End;
    Arr^[J + 1] := T;
  End;
End;

Function ParentIdx(I : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  If PrPpid[I] >= 0 Then
    For K := 0 To NP - 1 Do
      If (K <> I) And Shw[K] And (PrPid[K] = PrPpid[I]) Then R := K;
  ParentIdx := R;
End;

Procedure Walk(I, Depth : LongInt; Pre : String; Last : Boolean);
Var Ch : Array[0..MAXP - 1] Of LongInt; NC, K : LongInt; P2, Mk : String;
Begin
  If NV >= MAXP Then Exit;
  Done_[I] := True;
  Vis[NV] := I;
  If Depth = 0 Then VisPre[NV] := ''
  Else
  Begin
    If Last Then Mk := #192 Else Mk := #195;
    If IsCollapsed(PrPid[I]) Then Mk := Mk + '+' Else Mk := Mk + #196;
    VisPre[NV] := Copy(Pre + Mk + ' ', 1, 48);
  End;
  Inc(NV);
  If IsCollapsed(PrPid[I]) Then Exit;
  NC := 0;
  For K := 0 To NP - 1 Do
    If Shw[K] And Not Done_[K] And (ParentIdx(K) = I) Then
    Begin
      Ch[NC] := K;
      Inc(NC);
    End;
  SortIdx(LongInt(@Ch), NC);
  If Depth = 0 Then P2 := ''
  Else If Last Then P2 := Pre + '   '
  Else P2 := Pre + #179'  ';
  If Depth > 12 Then P2 := Pre;
  For K := 0 To NC - 1 Do
    If Not Done_[Ch[K]] Then Walk(Ch[K], Depth + 1, P2, K = NC - 1);
End;

{ compte les processus caches sous une branche repliee }
Procedure BuildList;
Var K, N : LongInt; Roots : Array[0..MAXP - 1] Of LongInt;
Begin
  For K := 0 To NP - 1 Do
  Begin
    Shw[K] := Passes(K);
    Done_[K] := False;
  End;
  NV := 0;
  If TreeView Then
  Begin
    N := 0;
    For K := 0 To NP - 1 Do
      If Shw[K] And (ParentIdx(K) < 0) Then
      Begin
        Roots[N] := K;
        Inc(N);
      End;
    SortIdx(LongInt(@Roots), N);
    For K := 0 To N - 1 Do
      If Not Done_[Roots[K]] Then Walk(Roots[K], 0, '', True);
    { boucles parent -> enfant (ne devrait pas arriver) }
    For K := 0 To NP - 1 Do
      If Shw[K] And Not Done_[K] And (NV < MAXP) Then Walk(K, 0, '', True);
  End
  Else
  Begin
    For K := 0 To NP - 1 Do
      If Shw[K] Then
      Begin
        Vis[NV] := K;
        VisPre[NV] := '';
        Inc(NV);
      End;
    SortIdx(LongInt(@Vis), NV);
  End;
  { la selection suit son processus }
  SelIdx := -1;
  For K := 0 To NV - 1 Do
    If PrPid[Vis[K]] = SelPid Then SelIdx := K;
  If SelIdx < 0 Then SelIdx := 0;
  If SelIdx > NV - 1 Then SelIdx := NV - 1;
  If NV > 0 Then SelPid := PrPid[Vis[SelIdx]] Else SelPid := -1;
End;

Procedure SelectIdx(K : LongInt);
Begin
  If NV <= 0 Then Exit;
  If K < 0 Then K := 0;
  If K > NV - 1 Then K := NV - 1;
  SelIdx := K;
  SelPid := PrPid[Vis[K]];
End;

{ ==================================================================== }
{ Construction d'une ligne (caracteres et couleurs)                     }
{ ==================================================================== }

Procedure LClear;
Begin
  LnN := 0;
End;

Procedure LAdd(S : String; C : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LnN < MAXLN Then
    Begin
      LnC[LnN] := S[K];
      LnA[LnN] := Attr(C);
      Inc(LnN);
    End;
End;

{ memoire en Ko (comme htop) : les milliers en cyan, au-dela de 100 Mo
  en Mo, au-dela de 10 Go en Go }
Procedure LMem(K : LongInt; C : LongInt);
Var M : LongInt; S : String;
Begin
  If K < 1000 Then
  Begin
    If K = 0 Then LAdd(RPad('0', 5), CL_SHADOW) Else LAdd(RPad(IStr(K), 5), C);
  End
  Else If K < 100000 Then
  Begin
    LAdd(RPad(IStr(K Div 1000), 2), CL_MEG);
    S := IStr(K Mod 1000);
    While Length(S) < 3 Do S := '0' + S;
    LAdd(S, C);
  End
  Else
  Begin
    M := K Div 1024;
    If M < 10000 Then
    Begin
      LAdd(RPad(IStr(M), 4), CL_MEG);
      LAdd('M', CL_MEG);
    End
    Else
    Begin
      LAdd(RPad(Dec1((M * 10) Div 1024), 4), CL_GIG);
      LAdd('G', CL_GIG);
    End;
  End;
End;

{ temps en centiemes de seconde : "1:23.45", "12h34:56" }
Procedure LTime(T : LongInt; C : LongInt);
Var H, M, S, Cs : LongInt;
Begin
  Cs := T Mod 100; S := (T Div 100) Mod 60; M := (T Div 6000) Mod 60; H := T Div 360000;
  If H = 0 Then LAdd(RPad(IStr(M) + ':' + Z2(S) + '.' + Z2(Cs), 8), C)
  Else If H < 100 Then
  Begin
    LAdd(RPad(IStr(H), 2), CL_MEG);
    LAdd('h', CL_MEG);
    LAdd(Z2(M) + ':' + Z2(S), C);
  End
  Else
  Begin
    LAdd(RPad(IStr(H), 7), CL_MEG);
    LAdd('h', CL_MEG);
  End;
End;

Procedure LPct(V : LongInt; C : LongInt);
Begin
  If V >= 1000 Then LAdd(RPad('100', 4), C)
  Else If V = 0 Then LAdd(RPad('0,0', 4), CL_SHADOW)
  Else LAdd(RPad(Dec1(V), 4), C);
End;

Procedure BuildHeader;
Var C : LongInt; T : String;
Begin
  LClear;
  For C := 0 To NCOL - 1 Do
    If ColOn[C] Then
    Begin
      T := ColTitle[C];
      If C = 14 Then
      Begin
        If SortCol = C Then LAdd(T, CL_HEADSORT) Else LAdd(T, CL_HEAD);
      End
      Else
      Begin
        If ColRight[C] = 1 Then T := RPad(T, ColW[C]) Else T := LPad(T, ColW[C]);
        If SortCol = C Then LAdd(T, CL_HEADSORT) Else LAdd(T, CL_HEAD);
        LAdd(' ', CL_HEAD);
      End;
    End;
End;

Procedure BuildRow(I, V : LongInt);
Var C, Ni, M, Base : LongInt; S, B : String; Run : Boolean;
Begin
  LClear;
  Run := (PrCpu[I] > 0) Or (PrPid[I] = MyPid);
  Base := CL_NORM;
  For C := 0 To NCOL - 1 Do
    If ColOn[C] Then
    Begin
      Case C Of
        0 : LAdd(RPad(IStr(PrPid[I]), 5), Base);
        1 : If PrPpid[I] < 0 Then LAdd(RPad('0', 5), Base) Else LAdd(RPad(IStr(PrPpid[I]), 5), Base);
        2 : LAdd(LPad(PrUser[I], 9), Base);
        3 : LAdd(RPad(IStr(20 + ClsNice(PrCls[I])), 3), Base);
        4 :
          Begin
            Ni := ClsNice(PrCls[I]);
            If Ni < 0 Then LAdd(RPad(IStr(Ni), 3), CL_HIPRIO)
            Else If Ni > 0 Then LAdd(RPad(IStr(Ni), 3), CL_LOPRIO)
            Else LAdd(RPad('0', 3), Base);
          End;
        5 : LMem(VirtKb(I), Base);
        6 : LMem(PrRes[I], Base);
        7 : LMem(0, Base);
        8 : If Run Then LAdd('R', CL_RSTATE) Else LAdd('S', Base);
        9 : LPct(PrCpu[I], Base);
        10 :
          Begin
            If MemTotKb > 0 Then M := (PrRes[I] * 1000 + MemTotKb Div 2) Div MemTotKb Else M := 0;
            LPct(M, Base);
          End;
        11 : LTime(PrTime[I], Base);
        12 : LAdd(RPad(IStr(PrThr[I]), 4), Base);
        13 : If PrSes[I] < 0 Then LAdd(RPad('-', 4), Base) Else LAdd(RPad(IStr(PrSes[I]), 4), Base);
        14 :
          Begin
            If VisPre[V] <> '' Then LAdd(VisPre[V], CL_TREE);
            S := CmdText(I);
            B := BaseName(S);
            If HiBase And (B <> '') Then
            Begin
              LAdd(Copy(S, 1, Length(S) - Length(B)), Base);
              LAdd(B, CL_BASE);
            End
            Else LAdd(S, Base);
          End;
      End;
      If C <> 14 Then LAdd(' ', Base);
    End;
End;

{ copie la ligne a partir de la colonne Off, a l'ecran en (X, Y) sur W
  colonnes ; Force <> -1 : tout dans cette couleur (ligne choisie) ;
  Tag : texte jaune }
Procedure LBlit(X, Y, W, Off, Force : LongInt; Tag : Boolean);
Var K, J, A : LongInt; Ch : Char;
Begin
  For K := 0 To W - 1 Do
  Begin
    J := Off + K;
    If J < LnN Then
    Begin
      Ch := LnC[J]; A := LnA[J];
    End
    Else
    Begin
      Ch := ' ';
      If LnN > 0 Then A := LnA[LnN - 1] Else A := Attr(CL_NORM);
      If (A And $F0) = 0 Then A := Attr(CL_NORM);
    End;
    If Tag Then A := Attr(CL_TAG);
    If Force >= 0 Then A := Force;
    PutC(X + K, Y, Ch, A);
  End;
End;

{ ==================================================================== }
{ Jauges et en-tete                                                     }
{ ==================================================================== }

{ jauge a la facon de htop : etiquette sur 3 colonnes, [, barre, texte a
  droite dans la barre (dans la couleur de la barre qu'il recouvre), ] }
Procedure DrawBar(X, Y, W : LongInt; Lbl : String; V1, C1, V2, C2, V3, C3, Tot : LongInt; Txt : String);
Var IW, K, N1, N2, N3, A : LongInt; Bar : String; Ch : Char;
Begin
  PutS(X, Y, RPad(Copy(Lbl, 1, 3), 3), Attr(CL_LABEL));
  PutC(X + 3, Y, '[', Attr(CL_BRACKET));
  IW := W - 5;
  If IW < 1 Then Exit;
  Bar := '';
  For K := 1 To IW Do Bar := Bar + ' ';
  If Length(Txt) <= IW Then
    For K := 1 To Length(Txt) Do Bar[IW - Length(Txt) + K] := Txt[K];
  If Tot <= 0 Then Tot := 1;
  N1 := (V1 * IW) Div Tot; N2 := ((V1 + V2) * IW) Div Tot; N3 := ((V1 + V2 + V3) * IW) Div Tot;
  If (V1 > 0) And (N1 = 0) Then N1 := 1;
  If N2 < N1 Then N2 := N1;
  If N3 < N2 Then N3 := N2;
  If N3 > IW Then N3 := IW;
  If N2 > N3 Then N2 := N3;
  If N1 > N2 Then N1 := N2;
  For K := 1 To IW Do
  Begin
    Ch := Bar[K];
    If K <= N1 Then A := C1
    Else If K <= N2 Then A := C2
    Else If K <= N3 Then A := C3
    Else A := CL_SHADOW;
    If (K <= N3) And (Ch = ' ') Then Ch := '|';
    PutC(X + 3 + K, Y, Ch, Attr(A));
  End;
  PutC(X + 4 + IW, Y, ']', Attr(CL_BRACKET));
End;

{ texte a morceaux : '~' bascule entre etiquette et valeur }
Procedure PutRich(X, Y, W : LongInt; S : String; VC : LongInt);
Var K, C, N : LongInt;
Begin
  C := CL_LABEL; N := 0;
  For K := 1 To Length(S) Do
    If S[K] = '~' Then
    Begin
      If C = CL_LABEL Then C := VC Else C := CL_LABEL;
    End
    Else
    Begin
      If N < W Then PutC(X + N, Y, S[K], Attr(C));
      Inc(N);
    End;
End;

Function MbStr(Kb : LongInt) : String;
Begin
  If Kb >= 10240 * 1024 Then MbStr := Dec1((Kb Div 1024) * 10 Div 1024) + 'G'
  Else If Kb >= 10240 Then MbStr := IStr(Kb Div 1024) + 'M'
  Else MbStr := IStr(Kb) + 'K';
End;

Function UptimeStr : String;
Var T, D : LongInt; S : String;
Begin
  T := SysI[0] Div 100;
  D := T Div 86400;
  S := '';
  If D = 1 Then S := '1 jour, '
  Else If D > 1 Then S := IStr(D) + ' jours, ';
  T := T Mod 86400;
  UptimeStr := S + Z2(T Div 3600) + ':' + Z2((T Div 60) Mod 60) + ':' + Z2(T Mod 60);
End;

Function LoadStr(K : LongInt) : String;
Var V : LongInt;
Begin
  V := 0;
  If (Load[K] >= 0.0) And (Load[K] < 1000.0) Then V := Round(Load[K] * 100.0);
  LoadStr := Dec2(V);
End;

{ dessine les jauges ; rend le nombre de lignes de l'en-tete }
Function DrawMeters : LongInt;
Var HW, RW, YL, YR, Lr : LongInt; Dt : Array[0..15] Of Byte;
Begin
  If HideMeters Then
  Begin
    DrawMeters := 0;
    Exit;
  End;
  HW := ScrW Div 2; RW := ScrW - HW;
  YL := 0; YR := 0;
  If MetOn[0] Then
  Begin
    DrawBar(1, YL, HW - 2, '1', CpuT - KrnT, CL_BARUSR, KrnT, CL_BARSYS, 0, CL_SHADOW, 1000, Dec1(CpuT) + '%');
    Inc(YL);
  End;
  If MetOn[1] Then
  Begin
    DrawBar(1, YL, HW - 2, 'Mem', MemUsedKb - MemBufKb - MemCacheKb, CL_BARUSR, MemBufKb, CL_MEMBUF,
            MemCacheKb, CL_MEMCACHE, MemTotKb, MbStr(MemUsedKb) + '/' + MbStr(MemTotKb));
    Inc(YL);
  End;
  If MetOn[2] Then
  Begin
    DrawBar(1, YL, HW - 2, #144'ch', 0, CL_FAIL, 0, CL_SHADOW, 0, CL_SHADOW, 1, '0K/0K');
    Inc(YL);
  End;
  If MetOn[3] Then
  Begin
    PutRich(HW + 1, YR, RW - 2, 'T'#131'ches: ~' + IStr(NProcs) + '~, ~' + IStr(NThr) + '~ fils; ', CL_VALUE);
    Lr := Length('T'#131'ches: ' + IStr(NProcs) + ', ' + IStr(NThr) + ' fils; ');
    PutRich(HW + 1 + Lr, YR, RW - 2 - Lr, '~' + IStr(NRun) + '~ en cours', CL_RUN);
    Inc(YR);
  End;
  If MetOn[4] Then
  Begin
    PutRich(HW + 1, YR, RW - 2, 'Charge moyenne: ~' + LoadStr(0) + ' ' + LoadStr(1) + ' ' + LoadStr(2), CL_VALUE);
    Inc(YR);
  End;
  If MetOn[5] Then
  Begin
    PutRich(HW + 1, YR, RW - 2, 'En marche depuis: ~' + UptimeStr, CL_VALUE);
    Inc(YR);
  End;
  If MetOn[6] Then
  Begin
    FillChar(Dt, SizeOf(Dt), 0);
    Dummy := DosGetDateTime(LongInt(@Dt));
    PutRich(HW + 1, YR, RW - 2, 'Horloge: ~' + Z2(Dt[0]) + ':' + Z2(Dt[1]) + ':' + Z2(Dt[2]), CL_VALUE);
    Inc(YR);
  End;
  If YR > YL Then YL := YR;
  If YL > 0 Then Inc(YL);
  DrawMeters := YL;
End;

{ barre des touches : Keys = "F1|Aide|F2|Config|..." }
Procedure DrawFKeys(Y : LongInt; Keys : String; Extra : String; ExtraC : LongInt);
Var X, P, K : LongInt; T : String; IsKey : Boolean;
Begin
  FillRow(Y, 0, ScrW - 1, Attr(CL_FLABEL));
  X := 0; IsKey := True;
  Keys := Keys + '|';
  T := '';
  For K := 1 To Length(Keys) Do
    If Keys[K] = '|' Then
    Begin
      If IsKey Then PutS(X, Y, T, Attr(CL_FKEY))
      Else
      Begin
        While Length(T) < 5 Do T := T + ' ';
        PutS(X, Y, T, Attr(CL_FLABEL));
      End;
      X := X + Length(T);
      IsKey := Not IsKey;
      T := '';
    End
    Else T := T + Keys[K];
  If Extra <> '' Then
  Begin
    P := X;
    If P < ScrW Then PutS(P, Y, Copy(Extra, 1, ScrW - P), Attr(ExtraC));
  End;
End;

{ ==================================================================== }
{ Ecrans                                                                }
{ ==================================================================== }

Procedure DrawPanel(X, Y, W, H : LongInt);
Var K, I, A : LongInt;
Begin
  PutS(X, Y, LPad(PanTitle, W), Attr(CL_TITLE));
  If PanSel < PanTop Then PanTop := PanSel;
  If PanSel >= PanTop + H - 1 Then PanTop := PanSel - H + 2;
  For K := 1 To H - 1 Do
  Begin
    I := PanTop + K - 1;
    If I < PanN Then
    Begin
      If I = PanSel Then A := Attr(CL_SEL) Else A := Attr(CL_NORM);
      PutS(X, Y + K, LPad(PanItem[I], W), A);
    End
    Else FillRow(Y + K, X, X + W - 1, Attr(CL_NORM));
  End;
End;

Procedure DrawList(Y0 : LongInt);
Var X0, W, K, R, I, F : LongInt;
Begin
  X0 := 0;
  If Mode = MD_PANEL Then X0 := 20;
  W := ScrW - X0;
  ListY := Y0 + 1;
  ListH := ScrH - 2 - Y0;
  If ListH < 1 Then ListH := 1;
  BuildHeader;
  LBlit(X0, Y0, W, HScroll, -1, False);
  { la fin de l'en-tete est verte }
  For K := X0 + MaxI(0, LnN - HScroll) To ScrW - 1 Do PutC(K, Y0, ' ', Attr(CL_HEAD));
  If SelIdx < TopIdx Then TopIdx := SelIdx;
  If SelIdx >= TopIdx + ListH Then TopIdx := SelIdx - ListH + 1;
  If TopIdx > MaxI(0, NV - ListH) Then TopIdx := MaxI(0, NV - ListH);
  If TopIdx < 0 Then TopIdx := 0;
  For R := 0 To ListH - 1 Do
  Begin
    K := TopIdx + R;
    If K < NV Then
    Begin
      I := Vis[K];
      BuildRow(I, K);
      F := -1;
      If K = SelIdx Then F := Attr(CL_SEL);
      LBlit(X0, ListY + R, W, HScroll, F, IsTagged(PrPid[I]) And (K <> SelIdx));
    End
    Else FillRow(ListY + R, X0, ScrW - 1, Attr(CL_NORM));
  End;
  If Paused Then PutS(ScrW - 10, Y0, ' EN PAUSE ', Attr(CL_FAIL));
  If Mode = MD_PANEL Then DrawPanel(0, Y0, 20, ListH + 1);
End;

Procedure DrawBottom;
Var Y : LongInt; F5, Ex : String; C : LongInt;
Begin
  Y := ScrH - 1;
  Case Mode Of
    MD_SEARCH :
      Begin
        If SearchFail Then C := CL_FAIL Else C := CL_NORM;
        DrawFKeys(Y, 'F3|Suivant|S-F3|Pr'#130'c. |Esc|Annuler', ' Cherche: ' + SearchS, C);
        Exit;
      End;
    MD_FILTER :
      Begin
        DrawFKeys(Y, 'Entr'#130'e|Fin|Esc|Effacer', ' Filtre: ' + FilterS, CL_NORM);
        Exit;
      End;
    MD_PANEL :
      Begin
        DrawFKeys(Y, 'Entr'#130'e|Choisir|Esc|Annuler', '', CL_NORM);
        Exit;
      End;
  End;
  If TreeView Then F5 := 'Liste' Else F5 := 'Arbre';
  Ex := '';
  DrawFKeys(Y, 'F1|Aide|F2|Config|F3|Cherche|F4|Filtre|F5|' + F5 + '|F6|Tri|F7|Nice-|F8|Nice+|F9|Tuer|F10|Quitter',
            Ex, CL_FAIL);
  If (Msg <> '') And (KTicks < MsgUntil) Then
    PutS(0, Y, LPad(' ' + Msg, ScrW), Attr(CL_FAIL));
End;

Procedure HelpLine(Y : LongInt; S : String);
Begin
  PutRich(0, Y, ScrW, S, CL_VALUE);
End;

{ une ligne de l'aide : touche (a droite sur 11 colonnes) et texte, deux
  colonnes }
Procedure HelpPair(Var Y : LongInt; K1, T1, K2, T2 : String);
Begin
  If Y >= ScrH - 1 Then Exit;
  PutS(0, Y, RPad(K1, 11), Attr(CL_VALUE));
  PutS(12, Y, T1, Attr(CL_NORM));
  PutS(38, Y, RPad(K2, 11), Attr(CL_VALUE));
  PutS(50, Y, T2, Attr(CL_NORM));
  Inc(Y);
End;

Procedure DrawHelp;
Var Y : LongInt;
Begin
  ClearScr;
  PutS(0, 0, 'HTOP ' + HtopVer + ' pour OS2-Zero - visualiseur des processus (fa'#135'on htop)', Attr(CL_VALUE));
  PutS(0, 1, 'Jauges :', Attr(CL_NORM));
  Y := 2;
  PutS(0, Y, 'Processeur [', Attr(CL_BRACKET));
  PutS(12, Y, 'programmes', Attr(CL_BARUSR));
  PutS(22, Y, '/', Attr(CL_NORM));
  PutS(23, Y, 'noyau', Attr(CL_BARSYS));
  PutS(28, Y, '                     utilis'#130'%]', Attr(CL_SHADOW));
  Inc(Y);
  PutS(0, Y, 'M'#130'moire    [', Attr(CL_BRACKET));
  PutS(12, Y, 'utilis'#130'e', Attr(CL_BARUSR));
  PutS(20, Y, '/', Attr(CL_NORM));
  PutS(21, Y, 'tas du noyau', Attr(CL_MEMBUF));
  PutS(33, Y, '/', Attr(CL_NORM));
  PutS(34, Y, 'fichiers en m'#130'moire', Attr(CL_MEMCACHE));
  PutS(54, Y, '  utilis'#130'e/totale]', Attr(CL_SHADOW));
  Inc(Y);
  PutS(0, Y, #144'change    [aucun fichier d'''#130'change sous OS2-Zero : 0K/0K]', Attr(CL_SHADOW));
  Inc(Y);
  HelpLine(Y, #144'tat : ~R~ actif pendant la derni'#138're mesure ; ~S~ en attente. PRI = 20 + NI.');
  Inc(Y, 2);
  HelpPair(Y, 'Fl'#138'ches', 'choisir un processus', 'Gch Drt', 'd'#130'filer horizontalement');
  HelpPair(Y, 'D'#130'but Fin', 'premier, dernier', 'Pg.pr Pg.sv', 'page pr'#130'c'#130'dente, suivante');
  HelpPair(Y, 'Espace', 'marquer le processus', 'c', 'marquer avec les enfants');
  HelpPair(Y, 'U', 'tout d'#130'marquer', 'u', 'un seul utilisateur');
  HelpPair(Y, 'F3 /', 'chercher (F3 : suivant)', '0-9', 'aller au PID tap'#130);
  HelpPair(Y, 'F4 \', 'filtrer', 'K', 'montrer ou cacher le noyau');
  HelpPair(Y, 'F5 t', 'arbre (+ - : plier)', 'p', 'chemin complet ou nom');
  HelpPair(Y, 'F6 < >', 'trier par...', 'I', 'inverser l''ordre du tri');
  HelpPair(Y, 'P M T N', 'tri CPU% MEM% TIME+ PID', 'Z', 'pause (figer l'''#130'cran)');
  HelpPair(Y, 'F7 ]', 'Nice - (plus prioritaire)', 'F8 [', 'Nice + (moins prioritaire)');
  HelpPair(Y, 'F9 k', 'signal (arr'#136't)', '#', 'cacher les jauges');
  HelpPair(Y, 'F2 S C', 'configuration', 'Ctrl+L', 'redessiner l'''#130'cran');
  HelpPair(Y, 'F1 h ?', 'cette aide', 'F10 q', 'quitter');
  Inc(Y);
  PutS(0, Y, 'Classes de priorit'#130' d''OS/2 : temps libre = NI 19, normale = 0, serveur de', Attr(CL_NORM));
  Inc(Y);
  PutS(0, Y, 'premier plan = -10, temps critique = -20. Signaux : le processus est arr'#136't'#130'.', Attr(CL_NORM));
  Inc(Y);
  PutS(0, Y, 'USER : utilisateur SSH (SSHSRV), system (noyau), root (les autres).', Attr(CL_NORM));
  PutS(0, ScrH - 1, 'Appuyez sur une touche pour revenir.', Attr(CL_VALUE));
End;

{ --- configuration (F2) --- }

Function SetCount(C : LongInt) : LongInt;
Begin
  Case C Of
    0 : SetCount := NMET;
    1 : SetCount := 6;
    2 : SetCount := 2;
  Else
    SetCount := NCOL;
  End;
End;

Function Box(B : Boolean) : String;
Begin
  If B Then Box := '[x] ' Else Box := '[ ] ';
End;

Function SetText(C, I : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case C Of
    0 : S := Box(MetOn[I]) + MetName[I];
    1 :
      Case I Of
        0 : S := Box(TreeView) + 'Vue arborescente';
        1 : S := Box(ShowKernel) + 'Montrer le noyau (OS2KRNL)';
        2 : S := Box(FullPath) + 'Chemin complet des programmes';
        3 : S := Box(HiBase) + 'Nom du programme en '#130'vidence';
        4 : S := Box(HideMeters) + 'Cacher les jauges';
        5 : S := '    D'#130'lai : ' + Dec1(DlyDs) + ' s (Entr'#130'e : changer)';
      End;
    2 :
      Case I Of
        0 : If MonoOn Then S := '( ) Couleurs (htop)' Else S := '(*) Couleurs (htop)';
        1 : If MonoOn Then S := '(*) Monochrome' Else S := '( ) Monochrome';
      End;
  Else
    S := Box(ColOn[I]) + ColDesc[I];
  End;
  SetText := S;
End;

Procedure SetToggle(C, I : LongInt);
Var K, J : LongInt;
Begin
  Case C Of
    0 : MetOn[I] := Not MetOn[I];
    1 :
      Case I Of
        0 : TreeView := Not TreeView;
        1 : ShowKernel := Not ShowKernel;
        2 : FullPath := Not FullPath;
        3 : HiBase := Not HiBase;
        4 : HideMeters := Not HideMeters;
        5 :
          Begin
            J := 0;
            For K := 0 To NDLY - 1 Do
              If DlyTab[K] = DlyDs Then J := K + 1;
            If J >= NDLY Then J := 0;
            DlyDs := DlyTab[J];
          End;
      End;
    2 : MonoOn := I = 1;
  Else
    If I <> 14 Then ColOn[I] := Not ColOn[I];
  End;
  Invalidate;
End;

Procedure DrawSetup;
Const CatName : Array[0..3] Of String[12] = ('Jauges', 'Affichage', 'Couleurs', 'Colonnes');
Var Y0, K, A, N, H, Top : LongInt;
Begin
  ClearScr;
  Y0 := DrawMeters;
  H := ScrH - 1 - Y0;
  PutS(0, Y0, LPad('Configuration', 16), Attr(CL_TITLE));
  For K := 0 To 3 Do
  Begin
    If K = SetCat Then
    Begin
      If SetFocus = 0 Then A := Attr(CL_SEL) Else A := Attr(CL_UNFOCUS);
    End
    Else A := Attr(CL_NORM);
    PutS(0, Y0 + 1 + K, LPad(CatName[K], 16), A);
  End;
  PutS(17, Y0, LPad(CatName[SetCat], ScrW - 17), Attr(CL_TITLE));
  N := SetCount(SetCat);
  Top := 0;
  If SetSel >= H - 1 Then Top := SetSel - H + 2;
  For K := 0 To H - 2 Do
    If Top + K < N Then
    Begin
      If (Top + K = SetSel) And (SetFocus = 1) Then A := Attr(CL_SEL) Else A := Attr(CL_NORM);
      PutS(17, Y0 + 1 + K, LPad(SetText(SetCat, Top + K), ScrW - 17), A);
    End;
  DrawFKeys(ScrH - 1, 'Entr'#130'e|Changer|Tab|Panneau|F10|Termin'#130, '  (gard'#130' dans ' + CfgName + ')', CL_FLABEL);
End;

Procedure Render;
Var Y : LongInt;
Begin
  If Mode = MD_HELP Then
  Begin
    DrawHelp;
    Exit;
  End;
  If Mode = MD_SETUP Then
  Begin
    DrawSetup;
    Exit;
  End;
  ClearScr;
  Y := DrawMeters;
  DrawList(Y);
  DrawBottom;
End;

{ ==================================================================== }
{ Reglages (C:\HTOP.CFG)                                                }
{ ==================================================================== }

Function ColByName(S : String) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  S := UpStr(S);
  For K := 0 To NCOL - 1 Do
    If (S = UpStr(ColKey[K])) Or (S = UpStr(ColTitle[K])) Then R := K;
  If S = 'COMMAND' Then R := 14;
  If (S = 'CPU') Then R := 9;
  If (S = 'MEM') Then R := 10;
  ColByName := R;
End;

Procedure DefaultSort(C : LongInt);
Begin
  SortCol := C;
  SortDesc := (C = 5) Or (C = 6) Or (C = 7) Or (C = 9) Or (C = 10) Or (C = 11) Or (C = 12);
End;

Procedure LoadCfg;
Var F : Text; L, K0, V0 : String; P, K, V : LongInt; Ok : Boolean;
Begin
  Ok := False;
  CfgName := 'C:\HTOP.CFG';
  Assign(F, CfgName);
  Reset(F);
  If IOResult = 0 Then Ok := True
  Else
  Begin
    Assign(F, 'D:\HTOP.CFG');
    Reset(F);
    If IOResult = 0 Then
    Begin
      Ok := True;
      CfgName := 'D:\HTOP.CFG';
    End;
  End;
  If Not Ok Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, L);
    P := Pos('=', L);
    If P > 0 Then
    Begin
      K0 := UpStr(Copy(L, 1, P - 1)); V0 := Copy(L, P + 1, 255);
      V := 0;
      If StrNum(V0, V) Then;
      If K0 = 'DELAY' Then
      Begin
        If (V >= 1) And (V <= 600) Then DlyDs := V;
      End
      Else If K0 = 'SORT' Then
      Begin
        K := ColByName(V0);
        If K >= 0 Then SortCol := K;
      End
      Else If K0 = 'DESC' Then SortDesc := V <> 0
      Else If K0 = 'TREE' Then TreeView := V <> 0
      Else If K0 = 'KERNEL' Then ShowKernel := V <> 0
      Else If K0 = 'PATH' Then FullPath := V <> 0
      Else If K0 = 'BASENAME' Then HiBase := V <> 0
      Else If K0 = 'COLOR' Then MonoOn := V = 0
      Else If K0 = 'HIDEMETERS' Then HideMeters := V <> 0
      Else If K0 = 'COLUMNS' Then
      Begin
        For K := 0 To NCOL - 2 Do ColOn[K] := Pos(',' + ColKey[K] + ',', ',' + UpStr(V0) + ',') > 0;
        ColOn[14] := True;
      End
      Else If K0 = 'METERS' Then
        For K := 0 To NMET - 1 Do MetOn[K] := Pos(',' + MetKey[K] + ',', ',' + UpStr(V0) + ',') > 0;
    End;
  End;
  Close(F);
End;

Function B01(B : Boolean) : String;
Begin
  If B Then B01 := '1' Else B01 := '0';
End;

Function SaveCfg : Boolean;
Var F : Text; K : LongInt; S : String; Ok : Boolean;
Begin
  Ok := False;
  Assign(F, CfgName);
  Rewrite(F);
  If IOResult = 0 Then Ok := True
  Else
  Begin
    If CfgName = 'C:\HTOP.CFG' Then CfgName := 'D:\HTOP.CFG' Else CfgName := 'C:\HTOP.CFG';
    Assign(F, CfgName);
    Rewrite(F);
    If IOResult = 0 Then Ok := True;
  End;
  If Ok Then
  Begin
    WriteLn(F, '# HTOP pour OS2-Zero : reglages (F2)');
    WriteLn(F, 'delay=' + IStr(DlyDs));
    WriteLn(F, 'sort=' + ColKey[SortCol]);
    WriteLn(F, 'desc=' + B01(SortDesc));
    WriteLn(F, 'tree=' + B01(TreeView));
    WriteLn(F, 'kernel=' + B01(ShowKernel));
    WriteLn(F, 'path=' + B01(FullPath));
    WriteLn(F, 'basename=' + B01(HiBase));
    WriteLn(F, 'color=' + B01(Not MonoOn));
    WriteLn(F, 'hidemeters=' + B01(HideMeters));
    S := '';
    For K := 0 To NCOL - 1 Do
      If ColOn[K] Then S := S + ColKey[K] + ',';
    WriteLn(F, 'columns=' + S);
    S := '';
    For K := 0 To NMET - 1 Do
      If MetOn[K] Then S := S + MetKey[K] + ',';
    WriteLn(F, 'meters=' + S);
    Close(F);
    Ok := IOResult = 0;
  End;
  SaveCfg := Ok;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure ShowMsg(S : String);
Begin
  Msg := S;
  MsgUntil := KTicks + 3000;
End;

Procedure OpenPanel(P : LongInt);
Var K, J : LongInt; Found : Boolean; U : String;
Begin
  Panel := P; PanN := 0; PanSel := 0; PanTop := 0;
  Case P Of
    PN_SORT :
      Begin
        PanTitle := 'Trier par';
        For K := 0 To NCOL - 1 Do
        Begin
          PanItem[PanN] := ColTitle[K];
          If K = SortCol Then PanSel := PanN;
          Inc(PanN);
        End;
      End;
    PN_KILL :
      Begin
        PanTitle := 'Envoyer le signal :';
        For K := 0 To NSIG - 1 Do
        Begin
          PanItem[PanN] := RPad(IStr(SigNum[K]), 2) + ' ' + SigName[K];
          Inc(PanN);
        End;
      End;
    PN_USER :
      Begin
        PanTitle := 'Utilisateur :';
        PanItem[0] := '(tous)';
        PanN := 1;
        For K := 0 To NP - 1 Do
        Begin
          U := PrUser[K];
          Found := False;
          For J := 1 To PanN - 1 Do
            If PanItem[J] = U Then Found := True;
          If (Not Found) And (PanN < 32) Then
          Begin
            PanItem[PanN] := U;
            If U = UserF Then PanSel := PanN;
            Inc(PanN);
          End;
        End;
      End;
  End;
  Mode := MD_PANEL;
End;

Procedure DoKill(Sig : LongInt);
Var K, N, Rc, Pid, Bad, LastPid : LongInt; Self_ : Boolean;
Begin
  If RoMode Then
  Begin
    ShowMsg('Mode lecture seule (--readonly) : aucun signal envoy'#130'.');
    Exit;
  End;
  N := 0; Bad := 0; Self_ := False; LastPid := 0; Rc := 0;
  For K := 0 To NP - 1 Do
  Begin
    Pid := PrPid[K];
    If ((NTag > 0) And IsTagged(Pid)) Or ((NTag = 0) And (Pid = SelPid)) Then
    Begin
      If PrKern[K] Then Inc(Bad)
      Else If Pid = MyPid Then Self_ := True
      Else
      Begin
        Rc := DosKillProcess(1, Pid);
        If Rc = 0 Then
        Begin
          Inc(N);
          LastPid := Pid;
        End
        Else Inc(Bad);
      End;
    End;
  End;
  NTag := 0;
  If Self_ Then Quit := True;
  If N = 1 Then ShowMsg('Signal ' + IStr(Sig) + ' : processus ' + IStr(LastPid) + ' arr'#136't'#130'.')
  Else If N > 1 Then ShowMsg('Signal ' + IStr(Sig) + ' : ' + IStr(N) + ' processus arr'#136't'#130's.')
  Else If Bad > 0 Then ShowMsg('Impossible d''arr'#136'ter ce processus (noyau ou erreur ' + IStr(Rc) + ').');
End;

{ F7 (Dir = 1 : priorite plus haute) et F8 (Dir = -1) }
Procedure DoNice(Dir : LongInt);
Const Order : Array[0..3] Of Byte = (1, 2, 4, 3);
Var K, I, J, C, R, N : LongInt;
Begin
  If RoMode Then
  Begin
    ShowMsg('Mode lecture seule (--readonly) : priorit'#130' inchang'#130'e.');
    Exit;
  End;
  N := 0; R := 0;
  For I := 0 To NP - 1 Do
    If (Not PrKern[I]) And (((NTag > 0) And IsTagged(PrPid[I])) Or ((NTag = 0) And (PrPid[I] = SelPid))) Then
    Begin
      J := 1;
      For K := 0 To 3 Do
        If Order[K] = PrCls[I] Then J := K;
      J := J + Dir;
      If J < 0 Then J := 0;
      If J > 3 Then J := 3;
      C := Order[J];
      R := KTask(38, PrPid[I], C, 0);
      If R = C Then
      Begin
        PrCls[I] := C;
        Inc(N);
      End;
    End;
  If N > 0 Then
  Begin
    Case C Of
      1 : ShowMsg('Classe temps libre (NI 19).');
      2 : ShowMsg('Classe normale (NI 0).');
      3 : ShowMsg('Classe temps critique (NI -20).');
      4 : ShowMsg('Classe serveur de premier plan (NI -10).');
    End;
  End
  Else If R = 0 Then ShowMsg('Ce noyau ne permet pas de changer la priorit'#130' (KrnTaskCtl 38).')
  Else ShowMsg('Priorit'#130' inchang'#130'e.');
End;

Procedure TagChildren(Pid : LongInt; Depth : LongInt);
Var K : LongInt;
Begin
  SetTag(Pid, True);
  If Depth > 16 Then Exit;
  For K := 0 To NP - 1 Do
    If (PrPpid[K] = Pid) And (PrPid[K] <> Pid) And Not IsTagged(PrPid[K]) Then TagChildren(PrPid[K], Depth + 1);
End;

Function Matches(K : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := Vis[K];
  Matches := (Pos(UpStr(SearchS), UpStr(CmdText(I))) > 0) Or (Pos(UpStr(SearchS), UpStr(PrName[I])) > 0);
End;

{ recherche a partir de From, vers le bas (Dir = 1) ou le haut (-1) }
Procedure SearchFrom(From, Dir : LongInt);
Var K, N : LongInt;
Begin
  SearchFail := False;
  If (SearchS = '') Or (NV = 0) Then Exit;
  For N := 0 To NV - 1 Do
  Begin
    K := From + N * Dir;
    While K < 0 Do K := K + NV;
    K := K Mod NV;
    If Matches(K) Then
    Begin
      SelectIdx(K);
      Exit;
    End;
  End;
  SearchFail := True;
End;

Procedure PidSearch(C : Char);
Var K : LongInt;
Begin
  If KTicks - PidTypedT > 1500 Then PidTyped := '';
  PidTyped := PidTyped + C;
  PidTypedT := KTicks;
  For K := 0 To NV - 1 Do
    If Copy(IStr(PrPid[Vis[K]]), 1, Length(PidTyped)) = PidTyped Then
    Begin
      SelectIdx(K);
      Exit;
    End;
End;

Procedure SetSort(C : LongInt);
Begin
  DefaultSort(C);
  BuildList;
End;

Procedure KeyList(K : LongInt);
Begin
  Case K Of
    KUP : SelectIdx(SelIdx - 1);
    KDOWN : SelectIdx(SelIdx + 1);
    KPGUP : SelectIdx(SelIdx - ListH);
    KPGDN : SelectIdx(SelIdx + ListH);
    KHOME : SelectIdx(0);
    KEND : SelectIdx(NV - 1);
    KLEFT : HScroll := MaxI(0, HScroll - 8);
    KRIGHT : HScroll := MinI(400, HScroll + 8);
    KF1, Ord('h'), Ord('?') : Mode := MD_HELP;
    KF2, Ord('S'), Ord('C') :
      Begin
        Mode := MD_SETUP;
        SetFocus := 0; SetSel := 0;
      End;
    KF3, Ord('/') :
      Begin
        Mode := MD_SEARCH;
        SearchS := ''; SearchFail := False;
      End;
    KF4, Ord('\') : Mode := MD_FILTER;
    KF5, Ord('t') :
      Begin
        TreeView := Not TreeView;
        BuildList;
      End;
    KF6, Ord('<'), Ord('>'), Ord('.') : OpenPanel(PN_SORT);
    KF7, Ord(']') :
      Begin
        DoNice(1);
        BuildList;
      End;
    KF8, Ord('[') :
      Begin
        DoNice(-1);
        BuildList;
      End;
    KF9, Ord('k') : OpenPanel(PN_KILL);
    KF10, Ord('q'), Ord('Q') : Quit := True;
    Ord(' ') :
      Begin
        If SelPid >= 0 Then SetTag(SelPid, Not IsTagged(SelPid));
        SelectIdx(SelIdx + 1);
      End;
    Ord('c') : If SelPid >= 0 Then TagChildren(SelPid, 0);
    Ord('U') : NTag := 0;
    Ord('u') : OpenPanel(PN_USER);
    Ord('P') : SetSort(9);
    Ord('M') : SetSort(10);
    Ord('T') : SetSort(11);
    Ord('N') : SetSort(0);
    Ord('I') :
      Begin
        SortDesc := Not SortDesc;
        BuildList;
      End;
    Ord('K') :
      Begin
        ShowKernel := Not ShowKernel;
        BuildList;
      End;
    Ord('p') : FullPath := Not FullPath;
    Ord('Z'), Ord('z') : Paused := Not Paused;
    Ord('#') : HideMeters := Not HideMeters;
    Ord('-') :
      If TreeView And (SelPid >= 0) Then
      Begin
        SetCollapsed(SelPid, True);
        BuildList;
      End;
    Ord('+'), Ord('=') :
      If TreeView And (SelPid >= 0) Then
      Begin
        SetCollapsed(SelPid, False);
        BuildList;
      End;
    Ord('H') : ShowMsg('Les fils ne sont pas list'#130's s'#130'par'#130'ment par le noyau (colonne NLWP).');
    Ord('F') : ShowMsg('La s'#130'lection suit toujours son processus.');
    Ord('e'), Ord('l'), Ord('s'), Ord('a'), Ord('i'), Ord('x'), Ord('w') :
      ShowMsg('Fonction de htop non disponible sous OS2-Zero.');
    Ord('0')..Ord('9') : PidSearch(Chr(K));
    12 : Invalidate;
    3 : Quit := True;
  End;
End;

Procedure KeySearch(K : LongInt);
Begin
  Case K Of
    KESC, KENTER : Mode := MD_LIST;
    KF3 : SearchFrom(SelIdx + 1, 1);
    KSF3 : SearchFrom(SelIdx - 1, -1);
    KBS :
      Begin
        If SearchS <> '' Then SearchS := Copy(SearchS, 1, Length(SearchS) - 1);
        SearchFrom(SelIdx, 1);
      End;
    32..255 :
      Begin
        If Length(SearchS) < 40 Then SearchS := SearchS + Chr(K);
        SearchFrom(SelIdx, 1);
      End;
  Else
    Begin
      Mode := MD_LIST;
      KeyList(K);
    End;
  End;
End;

Procedure KeyFilter(K : LongInt);
Begin
  Case K Of
    KENTER : Mode := MD_LIST;
    KESC :
      Begin
        FilterS := '';
        Mode := MD_LIST;
        BuildList;
      End;
    KBS :
      Begin
        If FilterS <> '' Then FilterS := Copy(FilterS, 1, Length(FilterS) - 1);
        BuildList;
      End;
    32..255 :
      Begin
        If Length(FilterS) < 40 Then FilterS := FilterS + Chr(K);
        BuildList;
      End;
  Else
    Begin
      Mode := MD_LIST;
      KeyList(K);
    End;
  End;
End;

Procedure KeyPanel(K : LongInt);
Var S : LongInt;
Begin
  Case K Of
    KUP : If PanSel > 0 Then Dec(PanSel);
    KDOWN : If PanSel < PanN - 1 Then Inc(PanSel);
    KHOME : PanSel := 0;
    KEND : PanSel := PanN - 1;
    KPGUP : PanSel := MaxI(0, PanSel - 8);
    KPGDN : PanSel := MinI(PanN - 1, PanSel + 8);
    KESC, KF10, Ord('q') : Mode := MD_LIST;
    KF6 : If Panel = PN_SORT Then Mode := MD_LIST;
    KF9 : If Panel = PN_KILL Then Mode := MD_LIST;
    KENTER :
      Begin
        Mode := MD_LIST;
        Case Panel Of
          PN_SORT : SetSort(PanSel);
          PN_KILL :
            Begin
              S := SigNum[PanSel];
              DoKill(S);
            End;
          PN_USER :
            Begin
              If PanSel = 0 Then UserF := '' Else UserF := PanItem[PanSel];
              BuildList;
            End;
        End;
      End;
  End;
End;

Procedure KeySetup(K : LongInt);
Var N : LongInt;
Begin
  N := SetCount(SetCat);
  Case K Of
    KESC, KF10, Ord('q') :
      Begin
        Mode := MD_LIST;
        If SaveCfg Then ShowMsg('Configuration gard'#130'e dans ' + CfgName + '.')
        Else ShowMsg('Configuration non gard'#130'e (disque en lecture seule).');
        BuildList;
      End;
    KTAB, KLEFT, KRIGHT :
      Begin
        If K = KLEFT Then SetFocus := 0
        Else If K = KRIGHT Then SetFocus := 1
        Else SetFocus := 1 - SetFocus;
        If SetSel >= N Then SetSel := 0;
      End;
    KUP :
      If SetFocus = 0 Then
      Begin
        If SetCat > 0 Then Dec(SetCat);
        SetSel := 0;
      End
      Else If SetSel > 0 Then Dec(SetSel);
    KDOWN :
      If SetFocus = 0 Then
      Begin
        If SetCat < 3 Then Inc(SetCat);
        SetSel := 0;
      End
      Else If SetSel < N - 1 Then Inc(SetSel);
    KHOME : SetSel := 0;
    KEND : SetSel := N - 1;
    KENTER, Ord(' ') :
      If SetFocus = 0 Then SetFocus := 1
      Else SetToggle(SetCat, SetSel);
  End;
End;

Procedure HandleKey(K : LongInt);
Begin
  Case Mode Of
    MD_LIST : KeyList(K);
    MD_SEARCH : KeySearch(K);
    MD_FILTER : KeyFilter(K);
    MD_PANEL : KeyPanel(K);
    MD_HELP : Mode := MD_LIST;
    MD_SETUP : KeySetup(K);
  End;
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Procedure Usage;
Begin
  WriteLn('HTOP ' + HtopVer + ' pour OS2-Zero - visualiseur interactif des processus (fa'#135'on htop)');
  WriteLn;
  WriteLn('HTOP [-d d'#130'lai] [-s colonne] [-u [utilisateur]] [-p pid[,pid...]] [-t] [-C]');
  WriteLn('     [-F filtre] [--readonly] [-h] [-v] [/TEST]');
  WriteLn;
  WriteLn('  -d, --delay=D       d'#130'lai entre deux mesures, en dixi'#138'mes de seconde (15)');
  WriteLn('  -s, --sort-key=COL  trier par COL : PID, PPID, USER, PRIORITY, NICE, M_VIRT,');
  WriteLn('                      M_RESIDENT, M_SHARE, STATE, PERCENT_CPU, PERCENT_MEM,');
  WriteLn('                      TIME, NLWP, SESSION, COMM (ou CPU%, MEM%, TIME+, RES...)');
  WriteLn('  -u, --user[=NOM]    seulement les processus de cet utilisateur');
  WriteLn('  -p, --pid=PID,...   seulement ces processus');
  WriteLn('  -t, --tree          vue arborescente (parent et enfants)');
  WriteLn('  -C, --no-color      monochrome');
  WriteLn('  -F, --filter=TEXTE  filtre sur le nom du programme');
  WriteLn('  --readonly          ni signal, ni changement de priorit'#130);
  WriteLn('  -h, --help, /?      cette aide        -v, --version   version');
  WriteLn('  /TEST               une mesure, l'''#130'cran rendu en texte et des essais');
  WriteLn;
  WriteLn('Touches : F1 aide, F2 configuration, F3 / chercher, F4 \ filtrer, F5 t arbre,');
  WriteLn('F6 trier, F7 F8 priorit'#130', F9 k signal (arr'#136't), Espace marquer, u utilisateur,');
  WriteLn('P M T tri, I inverser, K noyau, Z pause, F10 q quitter.');
  WriteLn('Plein '#130'cran, fen'#136'tre OS/2 et terminal SSH (SSHSRV) ; taille d''un terminal :');
  WriteLn('variables COLUMNS et LINES (80 x 25 par d'#130'faut).');
End;

{ rend False s'il faut quitter (aide, version, erreur) }
Function ParseArgs : Boolean;
Var K, N, V, P : LongInt; A, U, Val_, Nm : String; HasVal : Boolean;
Begin
  ParseArgs := True;
  N := ParamCount;
  K := 1;
  While K <= N Do
  Begin
    A := ParamStr(K);
    U := UpStr(A);
    Nm := U; Val_ := ''; HasVal := False;
    { --nom=valeur, -dVALEUR }
    P := Pos('=', A);
    If (Copy(A, 1, 2) = '--') And (P > 0) Then
    Begin
      Nm := UpStr(Copy(A, 1, P - 1)); Val_ := Copy(A, P + 1, 255); HasVal := True;
    End
    Else If (Length(A) > 2) And (A[1] = '-') And (Pos(A[2], 'dspFu') > 0) Then
    Begin
      Nm := '-' + A[2]; Val_ := Copy(A, 3, 255); HasVal := True;
    End;
    If (Nm = '/?') Or (Nm = '-?') Or (Nm = '-H') Or (Nm = '--HELP') Or (Nm = '/H') Or (Nm = '/HELP') Then
    Begin
      Usage;
      ParseArgs := False;
      Exit;
    End
    Else If (Nm = '-V') Or (Nm = '--VERSION') Or (Nm = '/V') Then
    Begin
      WriteLn('HTOP ' + HtopVer + ' pour OS2-Zero (fa'#135'on htop 3)');
      ParseArgs := False;
      Exit;
    End
    Else If (Nm = '/TEST') Or (Nm = '-TEST') Or (Nm = '--TEST') Then TestMode := True
    Else If (Nm = '-T') Or (Nm = '--TREE') Then TreeView := True
    Else If (Nm = '-C') Or (Nm = '--NO-COLOR') Or (Nm = '--NO-COLOUR') Then MonoOn := True
    Else If Nm = '--READONLY' Then RoMode := True
    Else If (Nm = '-M') Or (Nm = '--NO-MOUSE') Then
    Else If (Nm = '-D') Or (Nm = '--DELAY') Or (Nm = '-S') Or (Nm = '--SORT-KEY') Or (Nm = '-P') Or
            (Nm = '--PID') Or (Nm = '-F') Or (Nm = '--FILTER') Then
    Begin
      If Not HasVal Then
      Begin
        Inc(K);
        If K > N Then
        Begin
          WriteLn('HTOP : valeur manquante apr'#138's ' + A + ' (HTOP -h pour l''aide)');
          ParseArgs := False;
          Exit;
        End;
        Val_ := ParamStr(K);
      End;
      If (Nm = '-D') Or (Nm = '--DELAY') Then
      Begin
        If StrNum(Val_, V) And (V >= 1) Then DlyDs := MinI(V, 600)
        Else
        Begin
          WriteLn('HTOP : d'#130'lai non valide : ' + Val_);
          ParseArgs := False;
          Exit;
        End;
      End
      Else If (Nm = '-S') Or (Nm = '--SORT-KEY') Then
      Begin
        If UpStr(Val_) = 'HELP' Then
        Begin
          For V := 0 To NCOL - 1 Do WriteLn(LPad(ColKey[V], 12) + ColDesc[V]);
          ParseArgs := False;
          Exit;
        End;
        V := ColByName(Val_);
        If V < 0 Then
        Begin
          WriteLn('HTOP : colonne de tri inconnue : ' + Val_ + ' (HTOP -s help)');
          ParseArgs := False;
          Exit;
        End;
        DefaultSort(V);
      End
      Else If (Nm = '-P') Or (Nm = '--PID') Then
      Begin
        Val_ := Val_ + ',';
        U := '';
        For P := 1 To Length(Val_) Do
          If Val_[P] = ',' Then
          Begin
            If StrNum(U, V) And (NPidF < 32) Then
            Begin
              PidF[NPidF] := V;
              Inc(NPidF);
            End;
            U := '';
          End
          Else U := U + Val_[P];
      End
      Else FilterS := Val_;
    End
    Else If (Nm = '-U') Or (Nm = '--USER') Then
    Begin
      { -u seul : l'utilisateur de la session (SSH ou root) }
      If HasVal Then UserF := Val_
      Else If (K < N) And (Copy(ParamStr(K + 1), 1, 1) <> '-') And (Copy(ParamStr(K + 1), 1, 1) <> '/') Then
      Begin
        Inc(K);
        UserF := ParamStr(K);
      End
      Else UserF := '*';
    End
    Else
    Begin
      WriteLn('HTOP : option inconnue : ' + A + ' (HTOP -h pour l''aide)');
      ParseArgs := False;
      Exit;
    End;
    Inc(K);
  End;
End;

{ ==================================================================== }
{ /TEST                                                                 }
{ ==================================================================== }

Procedure RunTest;
Var Y, X, K, Ok, Tot, N1, Own : LongInt; S : String; C : Char; Found : Boolean;
Begin
  ScrW := 80; ScrH := 25;
  { essais independants des reglages (HTOP.CFG) et des options }
  ShowKernel := True; TreeView := False; HideMeters := False; NPidF := 0; UserF := ''; FilterS := '';
  For K := 0 To NMET - 1 Do MetOn[K] := MetDef[K] = 1;
  WriteLn('HTOP ' + HtopVer + ' /TEST');
  Sample;
  Dummy := DosSleep(500);
  Sample;
  BuildList;
  Render;
  WriteLn('Ecran rendu (80 x 25) :');
  For Y := 0 To ScrH - 1 Do
  Begin
    S := '';
    For X := 0 To ScrW - 1 Do
    Begin
      C := Chr(Scr[Y * ScrW + X] And 255);
      If C < ' ' Then C := ' ';
      S := S + C;
    End;
    While (Length(S) > 0) And (S[Length(S)] = ' ') Do S := Copy(S, 1, Length(S) - 1);
    WriteLn('|' + S);
  End;
  WriteLn('Processeur : ' + Dec1(CpuT) + ' %, noyau ' + Dec1(KrnT) + ' %');
  WriteLn('M'#130'moire : ' + MbStr(MemUsedKb) + '/' + MbStr(MemTotKb) + ', '#130'change 0K/0K');
  WriteLn('T'#131'ches : ' + IStr(NProcs) + ', ' + IStr(NThr) + ' fils, ' + IStr(NRun) + ' en cours');
  WriteLn('Charge moyenne : ' + LoadStr(0) + ' ' + LoadStr(1) + ' ' + LoadStr(2));
  WriteLn('En marche depuis : ' + UptimeStr);
  { essais }
  Ok := 0; Tot := 0;
  Own := -1;
  For K := 0 To NP - 1 Do
    If PrPid[K] = MyPid Then Own := K;
  Inc(Tot);
  If Own >= 0 Then Inc(Ok) Else WriteLn('ECHEC : HTOP absent de la liste');
  Inc(Tot);
  S := '';
  For X := 0 To ScrW - 1 Do S := S + Chr(Scr[(ScrH - 1) * ScrW + X] And 255);
  If (Pos('F1Aide', S) > 0) And (Pos('F10Quitter', S) > 0) Then Inc(Ok) Else WriteLn('ECHEC : barre des touches');
  { tri par PID croissant }
  DefaultSort(0);
  BuildList;
  Inc(Tot);
  Found := True;
  For K := 1 To NV - 1 Do
    If PrPid[Vis[K - 1]] > PrPid[Vis[K]] Then Found := False;
  If Found Then Inc(Ok) Else WriteLn('ECHEC : tri par PID');
  N1 := NV;
  { arbre : memes processus }
  TreeView := True;
  BuildList;
  Inc(Tot);
  If NV = N1 Then Inc(Ok) Else WriteLn('ECHEC : arbre (' + IStr(NV) + ' au lieu de ' + IStr(N1) + ')');
  TreeView := False;
  { filtre sur le nom de HTOP }
  FilterS := 'HTOP';
  BuildList;
  Inc(Tot);
  Found := False;
  For K := 0 To NV - 1 Do
    If PrPid[Vis[K]] = MyPid Then Found := True;
  If Found And (NV < N1) Then Inc(Ok) Else WriteLn('ECHEC : filtre');
  FilterS := '';
  { recherche }
  BuildList;
  SearchS := 'OS2KRNL';
  SearchFrom(0, 1);
  Inc(Tot);
  If (Not SearchFail) And (SelPid = 0) Then Inc(Ok) Else WriteLn('ECHEC : recherche');
  { tri par CPU% decroissant }
  DefaultSort(9);
  BuildList;
  Inc(Tot);
  Found := True;
  For K := 1 To NV - 1 Do
    If PrCpu[Vis[K - 1]] < PrCpu[Vis[K]] Then Found := False;
  If Found Then Inc(Ok) Else WriteLn('ECHEC : tri par CPU%');
  { priorite : lire la classe de HTOP (KrnTaskCtl 38, P2 = 0) }
  Inc(Tot);
  K := KTask(38, MyPid, 0, 0);
  If (K >= 1) And (K <= 4) Then Inc(Ok) Else WriteLn('ECHEC : KrnTaskCtl 38 (noyau trop ancien ?) : ' + IStr(K));
  WriteLn('Essais : ' + IStr(Ok) + '/' + IStr(Tot) + ' r'#130'ussis');
  If Ok = Tot Then WriteLn('HTOP /TEST : OK (' + IStr(NProcs) + ' processus)')
  Else WriteLn('HTOP /TEST : ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Procedure Init;
Var K : LongInt;
Begin
  For K := 0 To NCOL - 1 Do ColOn[K] := ColDef[K] = 1;
  For K := 0 To NMET - 1 Do MetOn[K] := MetDef[K] = 1;
  For K := 0 To 63 Do
  Begin
    OldSer[K] := 0; OldCpu[K] := 0;
  End;
  DefaultSort(9);
  TreeView := False; ShowKernel := True; FullPath := True; HiBase := True; HideMeters := False;
  Paused := False; MonoOn := False; RoMode := False; TestMode := False;
  DlyDs := 15;
  NTag := 0; NCollapsed := 0; NPidF := 0;
  UserF := ''; FilterS := ''; SearchS := ''; PidTyped := ''; PidTypedT := 0;
  SelIdx := 0; SelPid := -1; TopIdx := 0; HScroll := 0;
  Mode := MD_LIST; Panel := 0;
  SetCat := 0; SetSel := 0; SetFocus := 0;
  Msg := ''; MsgUntil := 0; Quit := False;
  Samples := 0; LastT := 0; CpuT := 0; KrnT := 0; SysT := 0;
  ListY := 0; ListH := 1;
  MyPid := KGetPid;
  LoadCfg;
End;

Procedure Main;
Var K, T0, Wt : LongInt;
Begin
  Init;
  If Not ParseArgs Then Exit;
  { -u seul : utilisateur de cette session }
  If UserF = '*' Then UserF := SesUser(KSes(1, 0, 0));
  If TestMode Then
  Begin
    RunTest;
    Exit;
  End;
  Ansi := IsTerm;
  ScreenInit;
  Sample;
  ClearScr;
  ScrFlush;
  Dummy := DosSleep(300);
  Sample;
  BuildList;
  T0 := KTicks;
  While Not Quit Do
  Begin
    K := ScrW * 1000 + ScrH;
    ScreenSize;
    If K <> ScrW * 1000 + ScrH Then
    Begin
      { taille changee : tout redessiner (le terminal est efface d'abord) }
      If Ansi Then
      Begin
        OutS(#27'[0m'#27'[2J');
        OutFlush;
      End;
      Invalidate;
    End;
    Render;
    ScrFlush;
    Wt := DlyDs * 100 - (KTicks - T0);
    If Wt < 0 Then Wt := 0;
    { message : redessiner quand il s'efface }
    If (Msg <> '') And (MsgUntil > KTicks) And (MsgUntil - KTicks < Wt) Then Wt := MsgUntil - KTicks + 10;
    K := WaitKey(Wt);
    If K <> 0 Then HandleKey(K)
    Else If KTicks - T0 >= DlyDs * 100 Then
    Begin
      T0 := KTicks;
      If (Not Paused) And (Mode <> MD_HELP) Then
      Begin
        Sample;
        BuildList;
        If Mode = MD_SEARCH Then
          If SearchS <> '' Then SearchFail := Not Matches(SelIdx);
      End;
    End;
  End;
  ScreenDone;
End;

Begin
  Main;
End.

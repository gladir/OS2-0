{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: QP - Zero QuickPascal, EDI (environnement de developpement
  integre) en mode texte a la facon de QuickPascal, qui compile avec
  OS2PC --quickpascal.
}

{ Zero QuickPascal reprend l'environnement de travail de QuickPascal :
  barre de menus (Fichier, Edition, Vue, Recherche, Compiler, Executer,
  Debogage, Options, Aide), fenetres d'edition numerotees, ecran de
  sortie, fenetre des espions, aide en ligne avec ses liens, debogueur
  pas a pas. A la place de QPC, le compilateur est OS2PC.EXE, appele
  avec le parametre --quickpascal (unite MSGraph, type CSTRING).

  C'est un programme OS/2 32 bits (PE) en mode texte : il s'execute dans
  la session qui le lance, plein ecran (Invite de commandes OS/2) ou
  fenetre (Fenetre OS/2 : console de PMVIOP.DLL), sans limite de memoire
  de l'EDI d'origine pour DOS.

  Ecran (Parties 3, 7, 8, 9) : l'image de l'ecran (80 x 25 cellules
  caractere + attribut) est composee dans le tableau Scr, puis Flush
  recopie par VioWrtCellStr les lignes qui ont change. VIOCALLS ne
  connait que 80 x 25 : les modes 43 et 50 lignes de QuickPascal ne sont
  pas offerts.
  Taille (demande 258) : ScrW x ScrH est lue par InitScrSize
  (VioGetMode) : 80 x 25 en plein ecran et dans la console serie, la
  taille de la fenetre du client (jusqu'a 160 x 64) dans une session
  SSH ; Scr et Shown sont dimensionnes pour 160 x 64.

  Fenetre d'edition (Partie 7, demande 247) : comme dans QuickPascal,
  elle s'ouvre non agrandie, le bureau visible autour (1 ligne sous la
  barre de menus, 1 colonne a gauche, 3 a droite, 2 lignes au-dessus de
  la ligne d'etat, ombre a droite et en bas). Layout calcule son cadre
  (EdX1, EdY1, EdX2, EdY2) ; dessin, curseur, defilement, ascenseurs et
  souris en dependent. Vue -> Agrandir (Ctrl+F10), la fleche du cadre ou
  un double-clic sur la barre de titre l'agrandissent (EdMax) et la
  restaurent ; le choix est garde dans QP.INI (Agrandie=).

  Clavier (Partie 4) : lecture directe de la file de la session par
  KrnKbdRead (code de balayage, caractere, etat des touches), traduite
  en codes etendus du BIOS par DecodeKey. Dans une fenetre OS/2, PMVIOP
  depose deja des codes du BIOS pour Maj/Ctrl/Alt + touches de fonction.
  En plein ecran, KrnKbdCtl 2 (rapport des touches d'etat) signale Alt
  enfonce puis relache seul : la barre de menus s'active comme dans
  QuickPascal. Dans une fenetre, Alt seul et F10 arrivent aussi au
  programme depuis la demande 148 (PMVIOP et KrnKbdCtl 12) ; Alt+Espace
  ouvre le menu de la fenetre.

  Souris (Partie 4) : en plein ecran, file de MOUCALLS.DLL (lue seulement
  quand l'ecran est a la session : KrnSesCtl 9) avec une fleche dessinee
  par Flush ; dans une fenetre OS/2, file de la console de PMVIOP.DLL
  (QueryConsole, WinConsoleAttachMouseUser, WinConsoleReadPointerEvent,
  trouves par DosQueryProcAddr), qui ne signale que les enfoncements.

  Documents (Parties 5, 6, 10) : chaque ligne est une chaine allouee a sa
  taille ; le tableau des lignes grandit par doublement (pas de limite
  pratique de taille). Annuler garde 4000 operations (changement,
  insertion, suppression de ligne) regroupees par commande. Coloration
  syntaxique avec l'etat des commentaires au debut de chaque ligne
  (calcule a la demande). Presse-papiers : celui du systeme (KrnTaskCtl
  140, 141, 142 ; 32 Ko), complete par une copie interne pour un texte
  plus long.

  Menus et boites (Parties 8, 9) : menus deroulants avec mnemoniques,
  boites grises avec champs, cases, boutons radio, listes (une ou
  plusieurs colonnes) ; F1 donne l'aide de la commande ou de la boite.

  Compilation (Partie 15) : le texte de l'editeur est ecrit dans
  QP$TMP.PAS (repertoire de travail), avec les directives des options en
  tete de la premiere ligne, puis OS2PC est lance par DosExecPgm
  (EXEC_ASYNCRESULT), sa sortie standard redirigee dans QP$ERR.TXT
  (SetStdHandle) ; -PRG donne l'avancement par la memoire partagee
  \SHAREMEM\OS2PC.PRG. Les messages (FATAL: ligne N : ..., erreur 3 avec
  NOM(ligne)) sont lus ; le curseur va sur la ligne et sur
  l'identificateur en cause.

  Debogueur (Parties 13, 14, 16) : pour Executer, Tracer et Pas a pas,
  une copie instrumentee du programme est compilee : un appel
  QP__L(ligne, routine) devant la premiere instruction de chaque ligne,
  et la procedure QP__V qui lit et ecrit les variables globales simples.
  Le programme et l'EDI se parlent par \SHAREMEM\QPDEBUG.MEM (mode,
  ligne d'arret, points d'arret en bits, pile des appels, commandes).
  L'ecran du programme est garde (VioReadCellStr) a chaque arret et
  remis a chaque reprise (ecran de sortie, F4).

  Aide (Parties 17, 19) : le texte est dans le programme (procedures
  HelpData*, engendrees), une ligne par appel de H : rubriques, liens
  (avec ou sans fleches), gras, index alphabetique, sommaire, retour,
  notes de l'utilisateur (QPNOTES.TXT).

  Options : QP.INI (a cote de QP.EXE, sinon dans le repertoire de
  travail). Repertoire de travail : C:\QP s'il est inscriptible, sinon
  le repertoire courant, sinon D:\.

  /TEST : essai automatique, resultats sur COM1 (compilation d'un
  exemple, position d'une erreur volontaire, debogueur : point d'arret,
  lecture et modification d'une variable, ecran de sortie, aide).
  /? : syntaxe.
}

Program QP;

{$R-,S-,I-,B-,V-}

Uses Dos;

{ ==================================================================== }
{ Partie 1 - Constantes, appels du systeme, types et variables         }
{ ==================================================================== }

Const
  Version = '1.0';
  ProgName = 'Zero QuickPascal';
  MaxDocs = 16;              { fenetres d'edition }
  MaxUndo = 4000;            { operations gardees pour Annuler }
  MaxErr = 64;               { erreurs de la derniere compilation }
  MaxBp = 64;                { points d'arret }
  MaxWatch = 16;             { espions }
  MaxGVar = 400;             { variables globales connues du debogueur }
  MaxProcN = 600;            { procedures du programme instrumente }
  { ecran : ScrW x ScrH (variables, VioGetMode) : 80 x 25, ou dans une
    session SSH la taille de la fenetre du client, jusqu'a 160 x 64
    (demande 258) }
  MaxCols = 160;
  MaxRows = 64;

  { codes des touches : caractere (1 a 255) ou $100 + code etendu du BIOS }
  kBack = 8; kTab = 9; kEnter = 13; kEsc = 27;
  kShTab = $10F; kAltBack = $10E;
  kF1 = $13B; kF2 = $13C; kF3 = $13D; kF4 = $13E; kF5 = $13F;
  kF6 = $140; kF7 = $141; kF8 = $142; kF9 = $143; kF10 = $144;
  kShF1 = $154; kShF3 = $156; kShF4 = $157; kShF5 = $158; kShF6 = $159;
  kCtrlF1 = $15E; kCtrlF4 = $161; kCtrlF6 = $163;
  kAltF1 = $168; kAltF4 = $16B;
  kHome = $147; kUp = $148; kPgUp = $149; kLeft = $14B; kRight = $14D;
  kEnd = $14F; kDown = $150; kPgDn = $151; kIns = $152; kDel = $153;
  kCtrlLeft = $173; kCtrlRight = $174; kCtrlEnd = $175; kCtrlPgDn = $176;
  kCtrlHome = $177; kCtrlPgUp = $184; kCtrlUp = $18D; kCtrlDown = $191;
  kCtrlIns = $192; kCtrlDel = $193;
  kAltAlone = $1FF;          { Alt enfonce puis relache seul }
  kMouse = $200;             { evenement de la souris (MouX, MouY, MouBtn) }

  { etat des touches (fsState) }
  ksShift = $0003; ksCtrl = $0004; ksAlt = $0008;

  { attributs (texte 80 x 25, 16 couleurs) }
  aMenu = $70;  aMenuHi = $7F;  aMenuSel = $07; aMenuSelHi = $0F; aMenuDis = $78;
  aDesk = $07;  aStatus = $70;  aShadow = $08;
  aDlg = $70;   aDlgHi = $7F;   aDlgDis = $78;  aEdit = $07;  aEditSel = $70;
  aBtn = $70;   aBtnFoc = $7F;  aList = $70;  aListSel = $07;
  aHelp = $07;  aHelpTitle = $70; aHelpLink = $0F; aHelpArrow = $0A; aHelpBold = $0F;
  aHelpSel = $70;

Type
  PStr = ^String;
  TLineArr = Array[0..4000000] Of PStr;
  PLineArr = ^TLineArr;
  TByteArr = Array[0..4000000] Of Byte;
  PByteArr = ^TByteArr;
  TLongArr = Array[0..16383] Of LongInt;
  PLongArr = ^TLongArr;

  TDoc = Record
    Used : Boolean;
    Num : LongInt;             { numero affiche [n] }
    Name : String;             { chemin complet ('' : sans nom) }
    L : PLineArr;              { lignes (Nil = ligne vide) }
    N, Cap : LongInt;          { nombre de lignes, place reservee }
    CY, CX : LongInt;          { curseur (ligne et colonne, a partir de 0) }
    TopY, LeftX : LongInt;     { premiere ligne et colonne visibles }
    SelOn : Boolean;
    SY, SX : LongInt;          { ancre de la selection }
    Modified, ReadOnly : Boolean;
    St : PByteArr;             { etat des commentaires au debut de chaque ligne }
    StCap, StValid : LongInt;
    FTime : LongInt;           { date du fichier a l'ouverture }
  End;

Var
  Docs : Array[1..MaxDocs] Of TDoc;
  Cur : LongInt;              { fenetre d'edition active (0 : aucune) }
  DocCount : LongInt;

{ --- appels du systeme (importes par nom) --- }
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioReadCellStr(PBuf, PCb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetCurPos(PRow, PCol, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetState(PState, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouSetEventMask(PMask, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PFail, CbFail, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';

Var
  Dummy : LongInt;
  ZBuf, ZBuf2 : Array[0..511] Of Char;

{ ==================================================================== }
{ Partie 2 - Utilitaires                                               }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function ZStr(V, W : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < W Do S := '0' + S;
  ZStr := S;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var V : LongInt; E : Integer;
Begin
  Val(S, V, E);
  If E <> 0 Then V := Def;
  SVal := V;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    S[I] := UpCase(S[I]);
    Case S[I] Of
      #130, #138, #136, #137, #144 : S[I] := 'E';
      #133, #131, #132 : S[I] := 'A';
      #135 : S[I] := 'C';
      #147, #148 : S[I] := 'O';
      #150, #151, #129 : S[I] := 'U';
      #139, #140 : S[I] := 'I';
    End;
  End;
  UpStr := S;
End;

Function LoStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'A') And (S[I] <= 'Z') Then S[I] := Chr(Ord(S[I]) + 32);
  LoStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function RTrim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  RTrim := S;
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

Function PadR(S : String; W : LongInt) : String;
Begin
  If Length(S) > W Then S := Copy(S, 1, W);
  While Length(S) < W Do S := S + ' ';
  PadR := S;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsIdStart(C : Char) : Boolean;
Begin
  IsIdStart := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

{ chaine Pascal -> ASCIIZ (deux tampons pour deux parametres) }
Function Z(S : String) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ZBuf[I - 1] := S[I];
  ZBuf[Length(S)] := #0;
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ZBuf2[I - 1] := S[I];
  ZBuf2[Length(S)] := #0;
  Z2 := LongInt(@ZBuf2);
End;

Function PeekB(A : LongInt) : LongInt;
Var P : ^Byte;
Begin
  P := Pointer(A);
  PeekB := P^;
End;

Procedure PokeB(A, V : LongInt);
Var P : ^Byte;
Begin
  P := Pointer(A);
  P^ := V;
End;

Function PeekL(A : LongInt) : LongInt;
Var P : ^LongInt;
Begin
  P := Pointer(A);
  PeekL := P^;
End;

Procedure PokeL(A, V : LongInt);
Var P : ^LongInt;
Begin
  P := Pointer(A);
  P^ := V;
End;

Function GetZ(A : LongInt; Max : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
    While (Length(S) < Max) And (Length(S) < 255) Do
    Begin
      C := PeekB(A + Length(S));
      If C = 0 Then Break;
      S := S + Chr(C);
    End;
  GetZ := S;
End;

{ noms de fichiers }
Function DirOf(P : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '\') And (P[I] <> ':') Do Dec(I);
  DirOf := Copy(P, 1, I);
End;

Function NameOf(P : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '\') And (P[I] <> ':') Do Dec(I);
  NameOf := Copy(P, I + 1, 255);
End;

Function ChangeExt(P, E : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '.') And (P[I] <> '\') Do Dec(I);
  If (I > 0) And (P[I] = '.') Then P := Copy(P, 1, I - 1);
  ChangeExt := P + E;
End;

Function ExtOf(P : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '.') And (P[I] <> '\') Do Dec(I);
  If (I > 0) And (P[I] = '.') Then ExtOf := UpStr(Copy(P, I, 255)) Else ExtOf := '';
End;

Function AddSlash(D : String) : String;
Begin
  If (D <> '') And (D[Length(D)] <> '\') And (D[Length(D)] <> ':') Then D := D + '\';
  AddSlash := D;
End;

Function FileExists(N : String) : Boolean;
Var F : File;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then ;
    FileExists := True;
  End;
End;

Function DirExists(D : String) : Boolean;
Var Sr : SearchRec;
Begin
  If (Length(D) <= 3) And (Length(D) >= 2) And (D[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  If (D <> '') And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  FindFirst(D, Directory, Sr);
  DirExists := (DosError = 0) And ((Sr.Attr And Directory) <> 0);
End;

Function FileTime(N : String) : LongInt;
Var Sr : SearchRec;
Begin
  FileTime := 0;
  FindFirst(N, AnyFile - Directory - VolumeID, Sr);
  If DosError = 0 Then FileTime := Sr.Time;
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := S;
End;

Procedure GoDir(D : String);
Begin
  If D = '' Then Exit;
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  ChDir(D);
  If IOResult <> 0 Then ;
End;

{ chemin complet d'un nom (relatif au repertoire courant) }
Function FullName(N : String) : String;
Var D : String;
Begin
  N := Trim(N);
  If N = '' Then
  Begin
    FullName := '';
    Exit;
  End;
  If (Length(N) >= 2) And (N[2] = ':') Then
  Begin
    If (Length(N) = 2) Or (N[3] <> '\') Then
    Begin
      GetDir(Ord(UpCase(N[1])) - 64, D);
      N := AddSlash(D) + Copy(N, 3, 255);
    End;
  End
  Else If (N[1] = '\') Then N := Copy(CurDir, 1, 2) + N
  Else N := AddSlash(CurDir) + N;
  { . et .. }
  While Pos('\.\', N) > 0 Do Delete(N, Pos('\.\', N), 2);
  While Pos('\..', N) > 0 Do
  Begin
    D := Copy(N, 1, Pos('\..', N) - 1);
    Delete(N, 1, Pos('\..', N) + 2);
    D := DirOf(D);
    If (D <> '') And (D[Length(D)] = '\') And (Length(D) > 3) Then D := Copy(D, 1, Length(D) - 1);
    If (Length(D) = 3) And (N <> '') And (N[1] = '\') Then D := Copy(D, 1, 2);
    N := D + N;
  End;
  FullName := UpStr(N);
End;

{ chemin raccourci pour un titre : C:\...\NOM.PAS }
Function ShortPath(P : String; W : LongInt) : String;
Var D, N : String;
Begin
  If Length(P) <= W Then
  Begin
    ShortPath := P;
    Exit;
  End;
  N := NameOf(P);
  D := Copy(P, 1, 3);
  ShortPath := Copy(D + '...\' + N, 1, W);
End;

{ peut-on ecrire dans ce repertoire ? }
Function CanWrite(D : String) : Boolean;
Var F : File; N : String;
Begin
  N := AddSlash(D) + 'QP$TEST.$$$';
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then ;
    Erase(F);
    If IOResult <> 0 Then ;
    CanWrite := True;
  End
  Else CanWrite := False;
End;

{ appel d'une fonction d'une DLL par son adresse (convention _System) }
Function Call1(F, A1 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,4
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  Call1 := R;
End;

Function Call2(F, A1, A2 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,8
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  Call2 := R;
End;

Function Call3(F, A1, A2, A3 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A3
    push eax
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,12
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  Call3 := R;
End;

{ journal de l'essai /TEST : port serie COM1 }
Procedure ComOut(S : String);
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

{ ==================================================================== }
{ Partie 3 - Ecran texte (VIOCALLS) et souris                          }
{ ==================================================================== }
{ L'ecran de l'EDI est compose dans Scr (caractere + attribut Shl 8),
  puis Flush recopie les lignes qui ont change par VioWrtCellStr. En
  plein ecran, la fleche de la souris est dessinee par Flush (cellule aux
  couleurs inversees) ; dans une fenetre OS/2, Presentation Manager
  dessine son propre pointeur. }

Type
  TScreen = Array[0..MaxCols * MaxRows - 1] Of Word;

Var
  ScrW, ScrH : LongInt;       { taille de l'ecran (InitScrSize) }
  Scr, Shown : TScreen;
  ShownOk : Boolean;          { Shown reflete-t-il l'ecran ? }
  CurOn : Boolean;            { curseur visible }
  CurX, CurY : LongInt;
  CurBig : Boolean;           { curseur plein (refrappe) }
  LastCurOn, LastCurBig : Boolean;
  LastCurX, LastCurY : LongInt;
  RowBuf : Array[0..MaxCols * 2 - 1] Of Byte;
  { souris }
  MouH : LongInt;             { handle de MOUCALLS (plein ecran) }
  ConH, ConRead, ConAttach, ConDetach : LongInt;  { console de PMVIOP (fenetre OS/2) }
  ConTried : Boolean;
  MouX, MouY, MouBtn, MouKind : LongInt;
  MouShow : Boolean;          { fleche dessinee par Flush }
  MouLastT, MouLastX, MouLastY : LongInt;
  MouUpPending : Boolean;
  FgLast : LongInt;
  { clavier }
  EvShift : LongInt;          { etat des touches de la derniere frappe }
  KBurst : Boolean;           { frappes en rafale (collage) }
  AltArmed : Boolean;
  KbdOldMode : LongInt;
  KbdModeSet : Boolean;
  InWindow : Boolean;         { session dans une fenetre OS/2 }
  PushedKey : LongInt;        { touche remise par UngetKey }
  KLastTime : LongInt;        { heure de la touche precedente (ms) }

Const
  mkDown = 1; mkUp = 2; mkMove = 3; mkDouble = 4; mkWheelUp = 5; mkWheelDown = 6; mkRight = 7;

Procedure PutC(X, Y, Ch, A : LongInt);
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
    Scr[Y * ScrW + X] := (Ch And 255) Or ((A And 255) Shl 8);
End;

Procedure PutS(X, Y : LongInt; S : String; A : LongInt);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do PutC(X + I - 1, Y, Ord(S[I]), A);
End;

{ texte avec lettre mnemonique (~x) dans l'attribut AHi ; rend la largeur }
Function PutHi(X, Y : LongInt; S : String; A, AHi : LongInt) : LongInt;
Var I, N : LongInt; Hi : Boolean;
Begin
  N := 0; Hi := False;
  For I := 1 To Length(S) Do
    If S[I] = '~' Then Hi := True
    Else
    Begin
      If Hi Then PutC(X + N, Y, Ord(S[I]), AHi) Else PutC(X + N, Y, Ord(S[I]), A);
      Hi := False;
      Inc(N);
    End;
  PutHi := N;
End;

Function HiLen(S : String) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To Length(S) Do If S[I] <> '~' Then Inc(N);
  HiLen := N;
End;

Function HiKey(S : String) : Char;
Var I : LongInt;
Begin
  HiKey := #0;
  I := Pos('~', S);
  If (I > 0) And (I < Length(S)) Then HiKey := UpStr(S[I + 1])[1];
End;

Procedure Fill(X1, Y1, X2, Y2, Ch, A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do PutC(X, Y, Ch, A);
End;

Procedure SetAttr(X1, Y1, X2, Y2, A : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
        Scr[Y * ScrW + X] := (Scr[Y * ScrW + X] And 255) Or ((A And 255) Shl 8);
End;

{ ombre noire a droite et en bas d'un cadre }
Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Begin
  SetAttr(X2 + 1, Y1 + 1, X2 + 2, Y2 + 1, aShadow);
  SetAttr(X1 + 2, Y2 + 1, X2 + 2, Y2 + 1, aShadow);
End;

{ cadre simple ou double }
Procedure Box(X1, Y1, X2, Y2, A : LongInt; Dbl : Boolean);
Var X, Y, H, V, C1, C2, C3, C4 : LongInt;
Begin
  If Dbl Then
  Begin
    H := 205; V := 186; C1 := 201; C2 := 187; C3 := 200; C4 := 188;
  End
  Else
  Begin
    H := 196; V := 179; C1 := 218; C2 := 191; C3 := 192; C4 := 217;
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
  PutC(X1, Y1, C1, A); PutC(X2, Y1, C2, A); PutC(X1, Y2, C3, A); PutC(X2, Y2, C4, A);
End;

Procedure HLine(X1, X2, Y, A : LongInt; L, M, R : LongInt);
Var X : LongInt;
Begin
  PutC(X1, Y, L, A);
  For X := X1 + 1 To X2 - 1 Do PutC(X, Y, M, A);
  PutC(X2, Y, R, A);
End;

Procedure CenterS(X1, X2, Y : LongInt; S : String; A : LongInt);
Begin
  PutS(X1 + ((X2 - X1 + 1) - Length(S)) Div 2, Y, S, A);
End;

Procedure SetCursor(X, Y : LongInt; Big : Boolean);
Begin
  CurOn := True; CurX := X; CurY := Y; CurBig := Big;
End;

Procedure HideCursor;
Begin
  CurOn := False;
End;

{ taille de l'ecran (demande 258) : celle que rend VioGetMode, 80 x 25
  au moins et MaxCols x MaxRows au plus (session SSH : la fenetre du
  client) ; 80 x 25 pour /TEST. Avant, l'ecran etait toujours de 80 x 25
  et QP n'occupait que le coin d'un terminal plus grand. }
Procedure InitScrSize(Test : Boolean);
Var Bm : Array[0..11] Of Byte; C, R : LongInt;
Begin
  ScrW := 80; ScrH := 25;
  If Test Then Exit;
  FillChar(Bm, SizeOf(Bm), 0);
  Bm[0] := 12;
  If VioGetMode(LongInt(@Bm), 0) = 0 Then
    If (Bm[2] And 2) = 0 Then
    Begin
      C := Bm[4] + Bm[5] * 256; R := Bm[6] + Bm[7] * 256;
      If (C >= 80) And (C <= MaxCols) Then ScrW := C;
      If (R >= 25) And (R <= MaxRows) Then ScrH := R;
    End;
End;

{ ecran en mode texte de ScrW x ScrH (un programme a pu passer en
  graphique) }
Procedure EnsureText;
Var M : Array[0..5] Of Word; Bm : Array[0..11] Of Byte;
Begin
  FillChar(Bm, SizeOf(Bm), 0);
  Bm[0] := 12;
  If VioGetMode(LongInt(@Bm), 0) = 0 Then
    If ((Bm[2] And 2) <> 0) Or (Bm[4] + Bm[5] * 256 <> ScrW) Then
    Begin
      M[0] := 8; M[1] := 1 Or (4 Shl 8); M[2] := ScrW; M[3] := ScrH;
      Dummy := VioSetMode(LongInt(@M), 0);
    End;
  { fond intense au lieu du clignotement }
  M[0] := 6; M[1] := 2; M[2] := 1;
  Dummy := VioSetState(LongInt(@M), 0);
  ShownOk := False;
End;

Procedure Flush;
Var Y, X, P, C, A : LongInt; Diff : Boolean; Ci : Array[0..3] Of Word; Want : Word;
Begin
  For Y := 0 To ScrH - 1 Do
  Begin
    Diff := Not ShownOk;
    For X := 0 To ScrW - 1 Do
    Begin
      P := Y * ScrW + X;
      Want := Scr[P];
      If InWindow And ((Want Shr 8) = $7F) Then Want := (Want And 255) Or ($74 Shl 8);
      If MouShow And (X = MouX) And (Y = MouY) Then
      Begin
        A := (Want Shr 8) And 255;
        A := ((A And $0F) Shl 4) Or ((A Shr 4) And $07);
        If A = ((Want Shr 8) And 255) Then A := $70;
        Want := (Want And 255) Or (A Shl 8);
      End;
      If Want <> Shown[P] Then Diff := True;
    End;
    If Diff Then
    Begin
      For X := 0 To ScrW - 1 Do
      Begin
        P := Y * ScrW + X;
        Want := Scr[P];
        If InWindow And ((Want Shr 8) = $7F) Then Want := (Want And 255) Or ($74 Shl 8);
        If MouShow And (X = MouX) And (Y = MouY) Then
        Begin
          A := (Want Shr 8) And 255;
          A := ((A And $0F) Shl 4) Or ((A Shr 4) And $07);
          If A = ((Want Shr 8) And 255) Then A := $70;
          Want := (Want And 255) Or (A Shl 8);
        End;
        Shown[P] := Want;
        RowBuf[X * 2] := Want And 255;
        RowBuf[X * 2 + 1] := (Want Shr 8) And 255;
      End;
      Dummy := VioWrtCellStr(LongInt(@RowBuf), ScrW * 2, Y, 0, 0);
    End;
  End;
  ShownOk := True;
  { curseur }
  If (CurOn <> LastCurOn) Or (CurBig <> LastCurBig) Then
  Begin
    If CurOn Then
    Begin
      If CurBig Then
      Begin
        Ci[0] := 0; Ci[1] := Word(-100);
      End
      Else
      Begin
        Ci[0] := Word(-80); Ci[1] := Word(-100);
      End;
      Ci[2] := 1; Ci[3] := 0;
    End
    Else
    Begin
      Ci[0] := 0; Ci[1] := Word(-100); Ci[2] := 1; Ci[3] := $FFFF;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    LastCurOn := CurOn; LastCurBig := CurBig;
    LastCurX := -1;
  End;
  If CurOn And ((CurX <> LastCurX) Or (CurY <> LastCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    LastCurX := CurX; LastCurY := CurY;
  End;
End;

{ forcer le redessin complet au prochain Flush }
Procedure InvalidateScreen;
Begin
  ShownOk := False;
  LastCurOn := Not CurOn;
End;

{ ==================================================================== }
{ Partie 4 - Clavier (KrnKbdRead) et souris (MOUCALLS, PMVIOP)         }
{ ==================================================================== }
{ Le clavier est lu directement dans la file de la session par
  KrnKbdRead (comme le fait KBDCALLS.DLL) : code de balayage, caractere
  traduit par le noyau (disposition du clavier) et etat des touches. Les
  codes etendus sont calcules ici comme ceux du BIOS (Maj+F5 = 58h,
  Ctrl+Debut = 77h...). Dans une fenetre OS/2, PMVIOP.DLL depose les
  touches de PM dans la meme file : pour les touches de fonction avec
  Maj, Ctrl ou Alt et Ctrl+fleches, le code est deja celui du BIOS.
  En plein ecran, le mode de rapport des touches d'etat (KrnKbdCtl 2)
  signale Alt enfonce et relache : Alt seul active la barre de menus.

  Souris : en plein ecran, file de MOUCALLS.DLL (lue seulement quand
  l'ecran est a la session, sinon les deplacements seraient enleves a
  Presentation Manager) ; dans une fenetre OS/2, file de la console de
  PMVIOP.DLL (WinConsoleReadPointerEvent, apres
  WinConsoleAttachMouseUser), trouvee par QueryConsole pour la session
  du programme. }

Procedure KbdReport(On : Boolean);
Begin
  If On Then
  Begin
    { remis a chaque retour au premier plan : un programme lance (OS2PC,
      programme essaye) a pu changer le mode du clavier de la session }
    If Not KbdModeSet Then
    Begin
      KbdOldMode := KKbdCtl(2, 1);
      KbdModeSet := True;
    End
    Else Dummy := KKbdCtl(2, 1);
  End
  Else If KbdModeSet Then
  Begin
    Dummy := KKbdCtl(2, KbdOldMode);
    KbdModeSet := False;
  End;
End;

{ console de PMVIOP de la session (fenetre OS/2) }
Procedure ConFind;
Var H, R, I, Q, Me : LongInt; Inf : Array[0..15] Of LongInt; Fail : Array[0..63] Of Byte;
Begin
  If ConTried Then Exit;
  ConTried := True;
  H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('PMVIOP'), LongInt(@H)) <> 0 Then Exit;
  Q := 0; ConRead := 0; ConAttach := 0; ConDetach := 0;
  R := DosQueryProcAddr(H, 0, Z('QUERYCONSOLE'), LongInt(@Q));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEREADPOINTEREVENT'), LongInt(@ConRead));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEATTACHMOUSEUSER'), LongInt(@ConAttach));
  R := DosQueryProcAddr(H, 0, Z('WINCONSOLEDETACHMOUSEUSER'), LongInt(@ConDetach));
  If (Q = 0) Or (ConRead = 0) Or (ConAttach = 0) Then Exit;
  Me := KSes(1, 0, 0);
  For I := 0 To 15 Do
  Begin
    Inf[5] := -9;
    If Call2(Q, $56430001 + I, LongInt(@Inf)) = 0 Then
      If Inf[5] = Me Then ConH := $56430001 + I;
  End;
  If ConH <> 0 Then
    If Call1(ConAttach, ConH) <> 0 Then ConH := 0;
End;

Procedure MouseDone;
Begin
  If MouH <> 0 Then Dummy := MouClose(MouH);
  MouH := 0;
  If (ConH <> 0) And (ConDetach <> 0) Then Dummy := Call1(ConDetach, ConH);
  ConH := 0;
End;

{ l'ecran est-il a la session (plein ecran au premier plan) ? }
Procedure CheckMode;
Var Fg : LongInt; M : LongInt;
Begin
  Fg := KSes(9, 0, 0);
  If Fg <> FgLast Then
  Begin
    FgLast := Fg;
    If Fg <> 0 Then
    Begin
      If MouH = 0 Then
        If MouOpen(0, LongInt(@MouH)) <> 0 Then MouH := 0;
      KbdReport(True);
    End
    Else
      ConFind;
  End;
  { une session d'arriere-plan qui n'a pas de console n'est pas une
    fenetre OS/2 : elle redeviendra plein ecran }
  If InWindow <> ((Fg = 0) And (ConH <> 0)) Then ShownOk := False;
  InWindow := (Fg = 0) And (ConH <> 0);
  MouShow := (Fg <> 0) And (MouH <> 0);
End;

Function NavCtrl(Sc : LongInt) : LongInt;
Begin
  Case Sc Of
    $47 : NavCtrl := $77;  $48 : NavCtrl := $8D;  $49 : NavCtrl := $84;
    $4B : NavCtrl := $73;  $4D : NavCtrl := $74;  $4F : NavCtrl := $75;
    $50 : NavCtrl := $91;  $51 : NavCtrl := $76;  $52 : NavCtrl := $92;
    $53 : NavCtrl := $93;
  Else
    NavCtrl := Sc;
  End;
End;

{ traduit une frappe de la file du noyau ; 0 si elle ne donne rien }
Function DecodeKey(V, Xt : LongInt) : LongInt;
Var Sc, Ch, St : LongInt; Gray : Boolean;
Begin
  DecodeKey := 0;
  Sc := (V Shr 8) And 255; Ch := V And 255; St := Xt And $FFFF;
  Gray := (Xt And $10000) <> 0;
  If (Xt And $40000) <> 0 Then
  Begin
    { touche d'etat : Alt seul ouvre la barre de menus }
    If (Sc And $7F) = $38 Then
    Begin
      If (Xt And $20000) = 0 Then AltArmed := True
      Else If AltArmed Then
      Begin
        AltArmed := False;
        DecodeKey := kAltAlone;
      End;
    End
    Else AltArmed := False;
    Exit;
  End;
  If (Xt And $20000) <> 0 Then Exit;      { relachement }
  AltArmed := False;
  EvShift := St;
  If (Ch = 0) And (Sc > $58) Then
  Begin
    DecodeKey := $100 + Sc;               { deja un code du BIOS (fenetre OS/2) }
    Exit;
  End;
  If InWindow And (Ch = 0) And (Sc >= $54) And (Sc <= $58) And ((St And ksShift) <> 0) Then
  Begin
    DecodeKey := $100 + Sc;               { Maj+F1 a Maj+F5 (fenetre OS/2) }
    Exit;
  End;
  If ((St And ksAlt) <> 0) And Not ((Ch <> 0) And ((St And $0800) <> 0) And ((St And $0200) = 0)) Then
  Begin
    If (Sc >= $3B) And (Sc <= $44) Then DecodeKey := $100 + Sc + $2D
    Else If (Sc >= $02) And (Sc <= $0D) Then DecodeKey := $100 + Sc + $76
    Else If (Sc = $57) Or (Sc = $58) Then DecodeKey := $100 + Sc + $34
    Else If Gray And (Sc >= $47) And (Sc <= $53) Then DecodeKey := $100 + Sc + $50
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If (Sc >= $3B) And (Sc <= $44) And ((Ch = 0) Or (Ch = $E0)) Then
  Begin
    If (St And ksCtrl) <> 0 Then DecodeKey := $100 + Sc + $23
    Else If (St And ksShift) <> 0 Then DecodeKey := $100 + Sc + $19
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If ((Sc = $57) Or (Sc = $58)) And (Ch = 0) Then
  Begin
    If (St And ksCtrl) <> 0 Then DecodeKey := $100 + Sc + $32
    Else If (St And ksShift) <> 0 Then DecodeKey := $100 + Sc + $30
    Else DecodeKey := $100 + Sc + $2E;
    Exit;
  End;
  If (Sc >= $47) And (Sc <= $53) And (Gray Or (Ch = 0) Or (Ch = $E0)) And (Sc <> $4A) And (Sc <> $4E) And (Sc <> $4C) Then
  Begin
    If (St And ksCtrl) <> 0 Then DecodeKey := $100 + NavCtrl(Sc)
    Else DecodeKey := $100 + Sc;
    Exit;
  End;
  If Sc = $0F Then
  Begin
    If (St And ksShift) <> 0 Then DecodeKey := kShTab Else DecodeKey := kTab;
    Exit;
  End;
  If (Ch = $E0) And Gray And (Sc = $1C) Then Ch := 13;
  If Ch <> 0 Then
  Begin
    If (St And ksCtrl) <> 0 Then
    Begin
      If ((Ch >= 64) And (Ch <= 95)) Or ((Ch >= 97) And (Ch <= 122)) Then Ch := Ch And $1F
      Else If Ch = 8 Then Ch := 127;
    End;
    DecodeKey := Ch;
    Exit;
  End;
  If Sc <> 0 Then DecodeKey := $100 + Sc;
End;

{ evenement de la souris (plein ecran : MOUCALLS) }
Function MouPoll : Boolean;
Var Ev : Array[0..15] Of Byte; W, Fs, T, B, R, C : LongInt;
Begin
  MouPoll := False;
  If MouUpPending Then
  Begin
    MouUpPending := False;
    MouKind := mkUp; MouBtn := 0;
    MouPoll := True;
    Exit;
  End;
  If MouShow Then
  Begin
    W := 0;
    FillChar(Ev, SizeOf(Ev), 0);
    If MouReadEventQue(LongInt(@Ev), LongInt(@W), MouH) <> 0 Then Exit;
    Fs := Ev[0] + Ev[1] * 256;
    T := Ev[2] + Ev[3] Shl 8 + Ev[4] Shl 16 + Ev[5] Shl 24;
    If (Fs = 0) And (T = 0) Then Exit;
    R := Ev[6] + Ev[7] * 256; C := Ev[8] + Ev[9] * 256;
    If R > ScrH - 1 Then R := ScrH - 1;
    If C > ScrW - 1 Then C := ScrW - 1;
    MouX := C; MouY := R;
    If (Fs And $100) <> 0 Then
    Begin
      MouKind := mkWheelUp; MouPoll := True;
      Exit;
    End;
    If (Fs And $200) <> 0 Then
    Begin
      MouKind := mkWheelDown; MouPoll := True;
      Exit;
    End;
    B := 0;
    If (Fs And $06) <> 0 Then B := B Or 1;
    If (Fs And $18) <> 0 Then B := B Or 2;
    If ((B And 1) <> 0) And ((MouBtn And 1) = 0) Then
    Begin
      MouKind := mkDown;
      If (KTicks - MouLastT < 450) And (MouLastX = MouX) And (MouLastY = MouY) Then
      Begin
        MouKind := mkDouble;
        MouLastT := 0;
      End
      Else MouLastT := KTicks;
      MouLastX := MouX; MouLastY := MouY;
    End
    Else If ((B And 2) <> 0) And ((MouBtn And 2) = 0) Then MouKind := mkRight
    Else If (B = 0) And (MouBtn <> 0) Then MouKind := mkUp
    Else MouKind := mkMove;
    MouBtn := B;
    If MouKind = mkMove Then
    Begin
      MouPoll := MouBtn <> 0;
      If MouBtn = 0 Then Flush;          { la fleche suit la souris }
    End
    Else MouPoll := True;
    Exit;
  End;
  If InWindow And (ConRead <> 0) Then
  Begin
    FillChar(Ev, SizeOf(Ev), 0);
    If Call3(ConRead, ConH, LongInt(@Ev), 0) <> 0 Then Exit;
    Fs := Ev[0] + Ev[1] * 256;
    R := Ev[6] + Ev[7] * 256; C := Ev[8] + Ev[9] * 256;
    If R > ScrH - 1 Then R := ScrH - 1;
    If C > ScrW - 1 Then C := ScrW - 1;
    MouX := C; MouY := R;
    { la console ne signale que les enfoncements : le relachement suit }
    If (Fs And 4) <> 0 Then
    Begin
      MouKind := mkDown;
      If (KTicks - MouLastT < 450) And (MouLastX = MouX) And (MouLastY = MouY) Then
      Begin
        MouKind := mkDouble;
        MouLastT := 0;
      End
      Else MouLastT := KTicks;
      MouLastX := MouX; MouLastY := MouY;
      MouBtn := 1;
      MouUpPending := True;
      EvShift := KKbdCtl(0, 0);
      MouPoll := True;
    End
    Else If (Fs And 16) <> 0 Then
    Begin
      MouKind := mkRight; MouBtn := 0;
      MouPoll := True;
    End;
  End;
End;

Procedure UngetKey(K : LongInt);
Begin
  PushedKey := K;
End;

{ evenement suivant : touche (code), kMouse, ou 0 (sans attente) }
Function GetEvent(Wait : Boolean) : LongInt;
Var Raw : Array[0..3] Of LongInt; K : LongInt;
Begin
  GetEvent := 0;
  If PushedKey <> 0 Then
  Begin
    GetEvent := PushedKey;
    PushedKey := 0;
    Exit;
  End;
  Repeat
    CheckMode;
    While KKbdRead(LongInt(@Raw), 0) = 1 Do
    Begin
      K := DecodeKey(Raw[0], Raw[1]);
      If K <> 0 Then
      Begin
        { collage (Maj+Inser du systeme) : touches a moins de 20 ms }
        KBurst := (KKbdCtl(4, 0) > 0) Or ((Raw[2] - KLastTime >= 0) And (Raw[2] - KLastTime < 20));
        KLastTime := Raw[2];
        GetEvent := K;
        Exit;
      End;
    End;
    KBurst := False;
    If MouPoll Then
    Begin
      GetEvent := kMouse;
      Exit;
    End;
    If Wait Then Dummy := DosSleep(15);
  Until Not Wait;
End;

{ une touche est-elle en attente (sans la retirer) ? }
Function KeyWaiting : Boolean;
Begin
  KeyWaiting := (PushedKey <> 0) Or (KKbdCtl(4, 0) > 0);
End;

{ vider la file du clavier }
Procedure FlushKeys;
Var Raw : Array[0..3] Of LongInt;
Begin
  While KKbdRead(LongInt(@Raw), 0) = 1 Do ;
  PushedKey := 0;
End;

Function ShiftDown : Boolean;
Begin
  ShiftDown := (EvShift And ksShift) <> 0;
End;

Function CtrlDown : Boolean;
Begin
  CtrlDown := (EvShift And ksCtrl) <> 0;
End;

{ ==================================================================== }
{ Partie 5 - Documents : lignes en memoire dynamique, annulation       }
{ ==================================================================== }
{ Chaque ligne est une chaine allouee a sa taille (Nil : ligne vide) ;
  le tableau des lignes grandit par doublement : la taille d'un source
  n'est limitee que par la memoire (cible PE 32 bits, tas du noyau). }

Const
  uChange = 1; uIns = 2; uDel = 3;

Var
  UDoc, UKind, ULine, UGroup, UCY, UCX : Array[1..MaxUndo] Of LongInt;
  UText : Array[1..MaxUndo] Of PStr;
  UCount, UGroupNo : LongInt;
  UNoRecord : Boolean;
  ULastLine, ULastDoc : LongInt;   { frappe en cours (regroupee) }
  EditSeq : LongInt;               { change a chaque modification d'un texte }

Function NewPStr(S : String) : PStr;
Var P : PStr;
Begin
  If S = '' Then
  Begin
    NewPStr := Nil;
    Exit;
  End;
  GetMem(P, Length(S) + 1);
  P^ := S;
  NewPStr := P;
End;

Procedure FreePStr(Var P : PStr);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 1);
  P := Nil;
End;

Function DocLine(D, I : LongInt) : String;
Begin
  DocLine := '';
  If (I >= 0) And (I < Docs[D].N) Then
    If Docs[D].L^[I] <> Nil Then DocLine := Docs[D].L^[I]^;
End;

Procedure DocGrow(D, Need : LongInt);
Var NL : PLineArr; NC, I : LongInt; NS : PByteArr;
Begin
  If Need <= Docs[D].Cap Then Exit;
  NC := Docs[D].Cap * 2;
  If NC < 64 Then NC := 64;
  While NC < Need Do NC := NC * 2;
  GetMem(NL, NC * SizeOf(PStr));
  For I := 0 To Docs[D].N - 1 Do NL^[I] := Docs[D].L^[I];
  For I := Docs[D].N To NC - 1 Do NL^[I] := Nil;
  If Docs[D].L <> Nil Then FreeMem(Docs[D].L, Docs[D].Cap * SizeOf(PStr));
  Docs[D].L := NL;
  GetMem(NS, NC);
  For I := 0 To NC - 1 Do NS^[I] := 0;
  If Docs[D].St <> Nil Then FreeMem(Docs[D].St, Docs[D].StCap);
  Docs[D].St := NS; Docs[D].StCap := NC; Docs[D].StValid := 0;
  Docs[D].Cap := NC;
End;

Procedure UndoFreeOne(I : LongInt);
Begin
  FreePStr(UText[I]);
End;

Procedure UndoPush(D, Kind, Line : LongInt; Old : String);
Var I : LongInt;
Begin
  If UNoRecord Then Exit;
  If UCount >= MaxUndo Then
  Begin
    UndoFreeOne(1);
    For I := 1 To MaxUndo - 1 Do
    Begin
      UDoc[I] := UDoc[I + 1]; UKind[I] := UKind[I + 1]; ULine[I] := ULine[I + 1];
      UGroup[I] := UGroup[I + 1]; UText[I] := UText[I + 1]; UCY[I] := UCY[I + 1]; UCX[I] := UCX[I + 1];
    End;
    UText[MaxUndo] := Nil;
    Dec(UCount);
  End;
  Inc(UCount);
  UDoc[UCount] := D; UKind[UCount] := Kind; ULine[UCount] := Line; UGroup[UCount] := UGroupNo;
  UText[UCount] := NewPStr(Old);
  UCY[UCount] := Docs[D].CY; UCX[UCount] := Docs[D].CX;
End;

{ debut d'une nouvelle operation pour Annuler }
Procedure UndoGroup;
Begin
  Inc(UGroupNo);
  ULastLine := -1;
End;

Procedure DocInvalidate(D, I : LongInt);
Begin
  If I < Docs[D].StValid Then Docs[D].StValid := MaxL(0, I);
End;

Procedure BpLineShift(D, From, Delta : LongInt); Forward;

Procedure DocSetLine(D, I : LongInt; S : String);
Begin
  If (I < 0) Or (I >= Docs[D].N) Then Exit;
  UndoPush(D, uChange, I, DocLine(D, I));
  Inc(EditSeq);
  FreePStr(Docs[D].L^[I]);
  Docs[D].L^[I] := NewPStr(S);
  Docs[D].Modified := True;
  DocInvalidate(D, I);
End;

Procedure DocInsLine(D, I : LongInt; S : String);
Var K : LongInt;
Begin
  If I < 0 Then I := 0;
  If I > Docs[D].N Then I := Docs[D].N;
  DocGrow(D, Docs[D].N + 1);
  For K := Docs[D].N DownTo I + 1 Do Docs[D].L^[K] := Docs[D].L^[K - 1];
  Docs[D].L^[I] := NewPStr(S);
  Inc(Docs[D].N);
  UndoPush(D, uIns, I, '');
  Inc(EditSeq);
  Docs[D].Modified := True;
  DocInvalidate(D, I);
  BpLineShift(D, I, 1);
End;

Procedure DocDelLine(D, I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= Docs[D].N) Then Exit;
  If Docs[D].N = 1 Then
  Begin
    DocSetLine(D, 0, '');
    Exit;
  End;
  UndoPush(D, uDel, I, DocLine(D, I));
  Inc(EditSeq);
  FreePStr(Docs[D].L^[I]);
  For K := I To Docs[D].N - 2 Do Docs[D].L^[K] := Docs[D].L^[K + 1];
  Docs[D].L^[Docs[D].N - 1] := Nil;
  Dec(Docs[D].N);
  Docs[D].Modified := True;
  DocInvalidate(D, I);
  BpLineShift(D, I + 1, -1);
End;

Procedure DocClear(D : LongInt);
Var I : LongInt;
Begin
  If Docs[D].L <> Nil Then
  Begin
    For I := 0 To Docs[D].N - 1 Do FreePStr(Docs[D].L^[I]);
    FreeMem(Docs[D].L, Docs[D].Cap * SizeOf(PStr));
  End;
  If Docs[D].St <> Nil Then FreeMem(Docs[D].St, Docs[D].StCap);
  Docs[D].L := Nil; Docs[D].St := Nil;
  Docs[D].N := 0; Docs[D].Cap := 0; Docs[D].StCap := 0; Docs[D].StValid := 0;
End;

{ retirer de la pile d'annulation les operations d'un document ferme }
Procedure UndoForget(D : LongInt);
Var I, J : LongInt;
Begin
  J := 0;
  For I := 1 To UCount Do
    If UDoc[I] = D Then FreePStr(UText[I])
    Else
    Begin
      Inc(J);
      UDoc[J] := UDoc[I]; UKind[J] := UKind[I]; ULine[J] := ULine[I]; UGroup[J] := UGroup[I];
      UText[J] := UText[I]; UCY[J] := UCY[I]; UCX[J] := UCX[I];
    End;
  UCount := J;
End;

Function NextDocNum : LongInt;
Var N, I : LongInt; Used : Boolean;
Begin
  N := 1;
  Repeat
    Used := False;
    For I := 1 To MaxDocs Do
      If Docs[I].Used And (Docs[I].Num = N) Then Used := True;
    If Used Then Inc(N);
  Until Not Used;
  NextDocNum := N;
End;

Function NewDoc : LongInt;
Var D, K : LongInt;
Begin
  NewDoc := 0;
  K := 0;
  For D := MaxDocs DownTo 1 Do
    If Not Docs[D].Used Then K := D;
  D := K;
  If D = 0 Then Exit;
  NewDoc := D;
  FillChar(Docs[D], SizeOf(TDoc), 0);
  Docs[D].Used := True;
  Docs[D].Num := NextDocNum;
  Docs[D].Name := '';
  Docs[D].L := Nil; Docs[D].St := Nil;
  DocGrow(D, 64);
  Docs[D].N := 1;
  Docs[D].L^[0] := Nil;
  Inc(DocCount);
End;

Procedure CloseDocData(D : LongInt);
Begin
  UndoForget(D);
  DocClear(D);
  Docs[D].Used := False;
  Dec(DocCount);
End;

{ lecture d'un fichier texte (lignes de plus de 255 caracteres coupees) }
Function DocLoad(D : LongInt; Fn : String) : Boolean;
Var F : File; Buf : Array[0..16383] Of Char; Got, I : LongInt; S : String; R : Integer;
    LastCR : Boolean;

  Procedure AddLine;
  Begin
    DocGrow(D, Docs[D].N + 1);
    Docs[D].L^[Docs[D].N] := NewPStr(S);
    Inc(Docs[D].N);
    S := '';
  End;

Begin
  DocLoad := False;
  Assign(F, Fn);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  DocClear(D);
  DocGrow(D, 256);
  Docs[D].N := 0;
  S := ''; LastCR := False;
  Repeat
    BlockRead(F, Buf, SizeOf(Buf), R);
    Got := R;
    If IOResult <> 0 Then Got := 0;
    For I := 0 To Got - 1 Do
    Begin
      Case Buf[I] Of
        #13 : Begin
                AddLine;
                LastCR := True;
              End;
        #10 : Begin
                If Not LastCR Then AddLine;
                LastCR := False;
              End;
        #26 : ;
        #9  : Begin
                LastCR := False;
                Repeat
                  If Length(S) < 255 Then S := S + ' ';
                Until (Length(S) Mod 8 = 0) Or (Length(S) >= 255);
              End;
      Else
        Begin
          LastCR := False;
          If Length(S) >= 255 Then AddLine;
          S := S + Buf[I];
        End;
      End;
    End;
  Until Got = 0;
  If (S <> '') Or (Docs[D].N = 0) Then AddLine;
  Close(F);
  If IOResult <> 0 Then ;
  Docs[D].Name := FullName(Fn);
  Docs[D].CY := 0; Docs[D].CX := 0; Docs[D].TopY := 0; Docs[D].LeftX := 0;
  Docs[D].SelOn := False; Docs[D].Modified := False;
  Docs[D].FTime := FileTime(Fn);
  Docs[D].StValid := 0;
  DocLoad := True;
End;

{ ecriture : lignes terminees par CR LF, espaces de droite retires }
Function DocWrite(D : LongInt; Fn : String) : Boolean;
Var F : File; Buf : Array[0..16383] Of Char; P, I, K : LongInt; S : String; W : Integer;

  Procedure Out;
  Begin
    If P > 0 Then BlockWrite(F, Buf, P, W);
    P := 0;
  End;

Begin
  DocWrite := False;
  Assign(F, Fn);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  P := 0;
  For I := 0 To Docs[D].N - 1 Do
  Begin
    S := RTrim(DocLine(D, I));
    If (I = Docs[D].N - 1) And (S = '') Then Break;
    If P + Length(S) + 2 > SizeOf(Buf) Then Out;
    For K := 1 To Length(S) Do
    Begin
      Buf[P] := S[K];
      Inc(P);
    End;
    Buf[P] := #13; Buf[P + 1] := #10;
    P := P + 2;
  End;
  Out;
  Close(F);
  DocWrite := IOResult = 0;
End;

{ texte d'une ligne vers une autre liste (instrumentation, compilation) }
Function WriteLines(Fn : String; Var Lines : Array Of PStr; N : LongInt) : Boolean;
Var F : File; Buf : Array[0..16383] Of Char; P, I, K : LongInt; S : String; W : Integer;
Begin
  WriteLines := False;
  Assign(F, Fn);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  P := 0;
  For I := 0 To N - 1 Do
  Begin
    If Lines[I] = Nil Then S := '' Else S := Lines[I]^;
    If P + Length(S) + 2 > SizeOf(Buf) Then
    Begin
      BlockWrite(F, Buf, P, W);
      P := 0;
    End;
    For K := 1 To Length(S) Do
    Begin
      Buf[P] := S[K];
      Inc(P);
    End;
    Buf[P] := #13; Buf[P + 1] := #10;
    P := P + 2;
  End;
  If P > 0 Then BlockWrite(F, Buf, P, W);
  Close(F);
  WriteLines := IOResult = 0;
End;

{ ==================================================================== }
{ Partie 6 - Coloration syntaxique du Pascal                           }
{ ==================================================================== }

Const
  NRes = 58;
  ResW : Array[1..NRes] Of String[14] = (
    'ABSOLUTE','AND','ARRAY','ASM','BEGIN','CASE','CONST','CONSTRUCTOR',
    'DESTRUCTOR','DIV','DO','DOWNTO','ELSE','END','EXCEPT','EXTERNAL','FILE',
    'FINALLY','FOR','FORWARD','FUNCTION','GOTO','IF','IMPLEMENTATION','IN',
    'INHERITED','INLINE','INTERFACE','INTERRUPT','LABEL','MOD','NIL','NOT',
    'OBJECT','OF','OR','OVERRIDE','PACKED','PROCEDURE','PROGRAM','RECORD',
    'REPEAT','SET','SHL','SHR','STRING','THEN','TO','TRY','TYPE','UNIT',
    'UNTIL','USES','VAR','VIRTUAL','WHILE','WITH','XOR');

Var
  ColNormal, ColRes, ColStr, ColCom, ColNum, ColDir : LongInt;
  SynColor : Boolean;

Function IsResWord(U : String) : Boolean;
Var I : LongInt;
Begin
  IsResWord := False;
  If (Length(U) < 2) Or (Length(U) > 14) Then Exit;
  For I := 1 To NRes Do
    If ResW[I] = U Then
    Begin
      IsResWord := True;
      Exit;
    End;
End;

{ etat de fin de ligne a partir de l'etat de debut : 0 rien, 1 dans un
  commentaire entre accolades, 2 dans un commentaire parenthese-etoile }
Function LineEndState(S : String; St : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  I := 1; N := Length(S);
  While I <= N Do
  Begin
    If St = 1 Then
    Begin
      If S[I] = '}' Then St := 0;
      Inc(I);
    End
    Else If St = 2 Then
    Begin
      If (S[I] = '*') And (I < N) And (S[I + 1] = ')') Then
      Begin
        St := 0;
        I := I + 2;
      End
      Else Inc(I);
    End
    Else
    Begin
      Case S[I] Of
        '{' : St := 1;
        '(' : If (I < N) And (S[I + 1] = '*') Then
              Begin
                St := 2;
                Inc(I);
              End;
        '/' : If (I < N) And (S[I + 1] = '/') Then I := N;
        '''' : Begin
                 Inc(I);
                 While (I <= N) And (S[I] <> '''') Do Inc(I);
               End;
      End;
      Inc(I);
    End;
  End;
  LineEndState := St;
End;

Function DocState(D, I : LongInt) : LongInt;
Var K : LongInt;
Begin
  If I <= 0 Then
  Begin
    DocState := 0;
    Exit;
  End;
  If I >= Docs[D].StCap Then I := Docs[D].StCap - 1;
  If Docs[D].StValid < 1 Then
  Begin
    Docs[D].St^[0] := 0;
    Docs[D].StValid := 1;
  End;
  K := Docs[D].StValid;
  While K <= I Do
  Begin
    Docs[D].St^[K] := LineEndState(DocLine(D, K - 1), Docs[D].St^[K - 1]);
    Inc(K);
  End;
  If K > Docs[D].StValid Then Docs[D].StValid := K;
  DocState := Docs[D].St^[I];
End;

{ couleurs des caracteres d'une ligne (Attr[1..Length(S)]) }
Procedure ColorLine(S : String; St : LongInt; Var Attr : Array Of Byte; Base : LongInt);
Var I, J, N : LongInt; W : String;
Begin
  N := Length(S);
  For I := 1 To N Do Attr[I] := Base Or ColNormal;
  If Not SynColor Then Exit;
  I := 1;
  While I <= N Do
  Begin
    If St = 1 Then
    Begin
      Attr[I] := Base Or ColCom;
      If S[I] = '}' Then St := 0;
      Inc(I);
    End
    Else If St = 2 Then
    Begin
      Attr[I] := Base Or ColCom;
      If (S[I] = '*') And (I < N) And (S[I + 1] = ')') Then
      Begin
        Attr[I + 1] := Base Or ColCom;
        St := 0;
        I := I + 2;
      End
      Else Inc(I);
    End
    Else If S[I] = '{' Then
    Begin
      If (I < N) And (S[I + 1] = '$') Then
      Begin
        { directive de compilation }
        J := I;
        While (J <= N) And (S[J] <> '}') Do
        Begin
          Attr[J] := Base Or ColDir;
          Inc(J);
        End;
        If J <= N Then Attr[J] := Base Or ColDir;
        I := J + 1;
      End
      Else
      Begin
        St := 1;
        Attr[I] := Base Or ColCom;
        Inc(I);
      End;
    End
    Else If (S[I] = '(') And (I < N) And (S[I + 1] = '*') Then
    Begin
      St := 2;
      Attr[I] := Base Or ColCom; Attr[I + 1] := Base Or ColCom;
      I := I + 2;
    End
    Else If (S[I] = '/') And (I < N) And (S[I + 1] = '/') Then
    Begin
      For J := I To N Do Attr[J] := Base Or ColCom;
      I := N + 1;
    End
    Else If (S[I] = '''') Or (S[I] = '#') Then
    Begin
      If S[I] = '''' Then
      Begin
        Attr[I] := Base Or ColStr;
        Inc(I);
        While (I <= N) And (S[I] <> '''') Do
        Begin
          Attr[I] := Base Or ColStr;
          Inc(I);
        End;
        If I <= N Then
        Begin
          Attr[I] := Base Or ColStr;
          Inc(I);
        End;
      End
      Else
      Begin
        Attr[I] := Base Or ColStr;
        Inc(I);
        While (I <= N) And (((S[I] >= '0') And (S[I] <= '9')) Or (S[I] = '$')) Do
        Begin
          Attr[I] := Base Or ColStr;
          Inc(I);
        End;
      End;
    End
    Else If IsIdStart(S[I]) Then
    Begin
      J := I;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      W := UpStr(Copy(S, I, J - I));
      If IsResWord(W) Then
        For I := I To J - 1 Do Attr[I] := Base Or ColRes;
      I := J;
    End
    Else If ((S[I] >= '0') And (S[I] <= '9')) Or ((S[I] = '$') And (I < N) And (UpCase(S[I + 1]) In ['0'..'9', 'A'..'F'])) Then
    Begin
      J := I;
      If S[J] = '$' Then Inc(J);
      While (J <= N) And ((UpCase(S[J]) In ['0'..'9', 'A'..'F']) Or (S[J] = '.')) Do Inc(J);
      For I := I To J - 1 Do Attr[I] := Base Or ColNum;
      I := J;
    End
    Else Inc(I);
  End;
End;

{ ==================================================================== }
{ Partie 7 - Etat de l'EDI, disposition des fenetres                   }
{ ==================================================================== }

Var
  ActPane : LongInt;           { 0 edition, 1 aide, 2 espions }
  HelpVis : LongInt;           { 0 cachee, 1 sous l'editeur, 2 tout l'ecran }
  WatchVis : Boolean;
  EdY1, EdY2, HlY1, HlY2, WtY1, WtY2 : LongInt;
  EdX1, EdX2 : LongInt;        { colonnes du cadre de la fenetre d'edition }
  EdMax : Boolean;             { fenetre d'edition agrandie (Vue -> Agrandir) }
  StatusMode : LongInt;        { 0 edition, 1 menu, 2 boite, 3 aide }
  StatusMsg : String;          { message temporaire de la ligne d'etat }
  InsMode : Boolean;           { insertion (sinon refrappe) }
  AutoIndent, ScrollBars, BeepOn, AutoSave, SwapScreen : Boolean;
  TabSize : LongInt;
  MainFile : String;           { fichier principal (Make) }
  { debogage }
  DbgOn : Boolean;             { un programme est arrete dans le debogueur }
  DbgDoc, DbgLine : LongInt;   { prochaine instruction }
  BpDoc, BpLine : Array[1..MaxBp] Of LongInt;
  BpCount : LongInt;
  WatchExpr, WatchVal : Array[1..MaxWatch] Of String[78];
  WatchCount : LongInt;
  { erreurs de compilation }
  ErrLine, ErrCol : Array[1..MaxErr] Of LongInt;
  ErrMsg : Array[1..MaxErr] Of String[120];
  ErrCount, ErrIdx, ErrDoc : LongInt;
  { ecran de sortie du programme }
  OutScr : TScreen;
  OutX, OutY : LongInt;
  QuitReq : Boolean;

Procedure BpLineShift(D, From, Delta : LongInt);
Var I : LongInt;
Begin
  For I := 1 To BpCount Do
    If (BpDoc[I] = D) And (BpLine[I] >= From) Then BpLine[I] := BpLine[I] + Delta;
  If (DbgDoc = D) And (DbgLine >= From) Then DbgLine := DbgLine + Delta;
  For I := 1 To ErrCount Do
    If (ErrDoc = D) And (ErrLine[I] - 1 >= From) Then ErrLine[I] := ErrLine[I] + Delta;
End;

Function IsBp(D, L : LongInt) : Boolean;
Var I : LongInt;
Begin
  IsBp := False;
  For I := 1 To BpCount Do
    If (BpDoc[I] = D) And (BpLine[I] = L) Then IsBp := True;
End;

Procedure Layout;
Var Top, Bot, Mid, H : LongInt;
Begin
  Top := 1; Bot := ScrH - 2;
  WtY1 := -1; WtY2 := -1; HlY1 := -1; HlY2 := -1; EdY1 := -1; EdY2 := -1;
  { fenetre d'edition : agrandie, tout l'espace entre la barre de menus et
    la ligne d'etat ; sinon (au demarrage, comme QuickPascal) le bureau se
    voit autour : 1 ligne au-dessus, 1 colonne a gauche, 3 a droite et
    2 lignes en bas (l'ombre de la fenetre y est dessinee) }
  If EdMax Then
  Begin
    EdX1 := 0; EdX2 := ScrW - 1;
  End
  Else
  Begin
    EdX1 := 1; EdX2 := ScrW - 4;
  End;
  If WatchVis And (WatchCount > 0) Then
  Begin
    H := MinL(WatchCount, 6);
    WtY1 := Top; WtY2 := Top + H + 1;
    Top := WtY2 + 1;
  End;
  If (HelpVis = 2) Or ((HelpVis = 1) And (Cur = 0)) Then
  Begin
    HlY1 := Top; HlY2 := Bot;
  End
  Else If HelpVis = 1 Then
  Begin
    { l'aide en haut, l'editeur en dessous (comme QuickPascal) }
    Mid := Top + (Bot - Top) Div 2 - 1;
    HlY1 := Top; HlY2 := Mid;
    EdY1 := Mid + 1; EdY2 := Bot;
  End
  Else
  Begin
    EdY1 := Top; EdY2 := Bot;
    { une ligne de bureau sous la barre de menus (pas d'espions au-dessus) }
    If Not EdMax And (Top = 1) Then EdY1 := Top + 1;
  End;
  If Not EdMax And (EdY1 >= 0) Then EdY2 := Bot - 2;
  If Cur = 0 Then
  Begin
    EdY1 := -1; EdY2 := -1;
  End;
  If (ActPane = 1) And (HlY1 < 0) Then ActPane := 0;
  If (ActPane = 2) And (WtY1 < 0) Then ActPane := 0;
  If (ActPane = 0) And (EdY1 < 0) Then
  Begin
    If HlY1 >= 0 Then ActPane := 1;
  End;
  { la ligne du curseur reste visible quand l'editeur rapetisse }
  If (Cur > 0) And (EdY1 >= 0) Then
  Begin
    H := MaxL(1, EdY2 - EdY1 - 1);
    If Docs[Cur].CY >= Docs[Cur].TopY + H Then Docs[Cur].TopY := Docs[Cur].CY - H + 1;
    If Docs[Cur].TopY > Docs[Cur].CY Then Docs[Cur].TopY := Docs[Cur].CY;
    If Docs[Cur].TopY < 0 Then Docs[Cur].TopY := 0;
  End;
End;

{ lignes de texte visibles dans l'editeur }
Function EdRows : LongInt;
Begin
  EdRows := MaxL(1, EdY2 - EdY1 - 1);
End;

{ colonnes de texte visibles dans l'editeur (78 agrandi, 74 sinon) }
Function EdCols : LongInt;
Begin
  EdCols := MaxL(1, EdX2 - EdX1 - 1);
End;

{ cadre d'une fenetre de l'EDI : [x] a gauche, titre au centre, a droite
  [fleche haut] pour agrandir, ou [double fleche] pour restaurer }
Procedure DrawFrame(X1, Y1, X2, Y2 : LongInt; Title : String; A : LongInt; Active : Boolean; Maxi : Boolean);
Var TA : LongInt;
Begin
  Box(X1, Y1, X2, Y2, A, Active);
  PutS(X1 + 1, Y1, '[' + #254 + ']', A);
  If Maxi Then PutS(X2 - 3, Y1, '[' + #18 + ']', A) Else PutS(X2 - 3, Y1, '[' + #24 + ']', A);
  If Length(Title) > X2 - X1 - 11 Then Title := Copy(Title, 1, X2 - X1 - 11);
  If Active Then TA := (A And $F0) Or $0F Else TA := A;
  If ((A Shr 4) And 7) = 0 Then
    CenterS(X1, X2, Y1, ' ' + Title + ' ', aHelpTitle)
  Else
    CenterS(X1, X2, Y1, ' ' + Title + ' ', TA);
End;

{ barre de defilement verticale (colonne X, lignes Y1..Y2) }
Procedure VScroll(X, Y1, Y2, Pos, Total, A : LongInt);
Var Y, T : LongInt;
Begin
  If Y2 - Y1 < 2 Then Exit;
  PutC(X, Y1, 24, A);
  PutC(X, Y2, 25, A);
  For Y := Y1 + 1 To Y2 - 1 Do PutC(X, Y, 177, A);
  If Total <= 1 Then T := 0 Else T := (Pos * (Y2 - Y1 - 2)) Div (Total - 1);
  If T > Y2 - Y1 - 2 Then T := Y2 - Y1 - 2;
  If T < 0 Then T := 0;
  PutC(X, Y1 + 1 + T, 219, A);
End;

Procedure HScroll(Y, X1, X2, Pos, Total, A : LongInt);
Var X, T : LongInt;
Begin
  If X2 - X1 < 2 Then Exit;
  PutC(X1, Y, 27, A);
  PutC(X2, Y, 26, A);
  For X := X1 + 1 To X2 - 1 Do PutC(X, Y, 177, A);
  If Total <= 1 Then T := 0 Else T := (Pos * (X2 - X1 - 2)) Div (Total - 1);
  If T > X2 - X1 - 2 Then T := X2 - X1 - 2;
  If T < 0 Then T := 0;
  PutC(X1 + 1 + T, Y, 219, A);
End;

Function DocTitle(D : LongInt) : String;
Var N : String;
Begin
  If Docs[D].Name = '' Then N := AddSlash(CurDir) + 'SANSNOM.PAS' Else N := Docs[D].Name;
  DocTitle := '[' + IStr(Docs[D].Num) + '] ' + ShortPath(N, 56);
End;

Function SelRange(D : LongInt; Var Y1, X1, Y2, X2 : LongInt) : Boolean;
Begin
  SelRange := False;
  If Not Docs[D].SelOn Then Exit;
  If (Docs[D].SY = Docs[D].CY) And (Docs[D].SX = Docs[D].CX) Then Exit;
  If (Docs[D].SY < Docs[D].CY) Or ((Docs[D].SY = Docs[D].CY) And (Docs[D].SX < Docs[D].CX)) Then
  Begin
    Y1 := Docs[D].SY; X1 := Docs[D].SX; Y2 := Docs[D].CY; X2 := Docs[D].CX;
  End
  Else
  Begin
    Y1 := Docs[D].CY; X1 := Docs[D].CX; Y2 := Docs[D].SY; X2 := Docs[D].SX;
  End;
  SelRange := True;
End;

Procedure DrawEditor;
Var D, R, I, X, C, St, Base, A, SY1, SX1, SY2, SX2, FA : LongInt; S : String;
    Attr : Array[0..256] Of Byte; HasSel, InSel : Boolean;
Begin
  D := Cur;
  If (D = 0) Or (EdY1 < 0) Then Exit;
  If ActPane = 0 Then FA := $1F Else FA := $17;
  DrawFrame(EdX1, EdY1, EdX2, EdY2, DocTitle(D), FA, ActPane = 0, EdMax);
  If Not EdMax Then Shadow(EdX1, EdY1, EdX2, EdY2);
  HasSel := SelRange(D, SY1, SX1, SY2, SX2);
  For R := 0 To EdRows - 1 Do
  Begin
    I := Docs[D].TopY + R;
    Fill(EdX1 + 1, EdY1 + 1 + R, EdX1 + EdCols, EdY1 + 1 + R, 32, $10 Or ColNormal);
    If I >= Docs[D].N Then Continue;
    S := DocLine(D, I);
    Base := $10;
    If IsBp(D, I) Then Base := $40;
    If DbgOn And (DbgDoc = D) And (DbgLine = I) Then Base := $70;
    St := DocState(D, I);
    ColorLine(S, St, Attr, Base);
    If Base <> $10 Then
    Begin
      If Base = $70 Then A := $70 Else A := $4F;
      Fill(EdX1 + 1, EdY1 + 1 + R, EdX1 + EdCols, EdY1 + 1 + R, 32, A);
      For C := 1 To Length(S) Do Attr[C] := A;
    End;
    For X := 0 To EdCols - 1 Do
    Begin
      C := Docs[D].LeftX + X + 1;
      If HasSel Then
      Begin
        InSel := ((I > SY1) Or ((I = SY1) And (C - 1 >= SX1))) And ((I < SY2) Or ((I = SY2) And (C - 1 < SX2)));
      End
      Else InSel := False;
      If C <= Length(S) Then
      Begin
        If InSel Then A := aEditSel Else A := Attr[C];
        PutC(EdX1 + 1 + X, EdY1 + 1 + R, Ord(S[C]), A);
      End
      Else If InSel And (I < SY2) And (C - 1 = Length(S)) Then
        PutC(EdX1 + 1 + X, EdY1 + 1 + R, 32, aEditSel);
    End;
  End;
  If ScrollBars Then
  Begin
    VScroll(EdX2, EdY1 + 1, EdY2 - 1, Docs[D].CY, Docs[D].N, $17);
    HScroll(EdY2, EdX1 + 1, EdX2 - 1, Docs[D].LeftX, 256, $17);
  End;
End;

Procedure DrawDesktop(Y1, Y2 : LongInt);
Begin
  Fill(0, Y1, ScrW - 1, Y2, 177, aDesk);
End;

Procedure DrawHelpPane; Forward;
Procedure DrawWatchPane; Forward;

Var
  StatusLeft : String;

Procedure DrawStatus;
Var S, P : String; St : LongInt;
Begin
  Fill(0, ScrH - 1, ScrW - 1, ScrH - 1, 32, aStatus);
  Case StatusMode Of
    1 : S := '<F1=Aide> <Entr'#130'e> <Echap=Annuler>';
    2 : S := '<F1=Aide> <Entr'#130'e> <Echap=Annuler> <Tab=Champ suivant>';
    3 : S := '<F1=Aide> <Alt=Menu> <Pg.Suiv> <Ctrl+F1=Suivant> <Alt+F1=Retour>';
  Else
    If DbgOn Then S := '<F1=Aide> <F5=Continuer> <F8=Tracer> <F10=Pas '#133' pas>'
    Else S := '<F1=Aide> <Alt=Menu> <F5=Ex'#130'cuter> <F8=Tracer> <F10=Pas '#133' pas>';
  End;
  If StatusMsg <> '' Then S := StatusMsg;
  StatusLeft := S;
  PutS(1, ScrH - 1, Copy(S, 1, 62), aStatus);
  PutC(64, ScrH - 1, 179, aStatus);
  St := KKbdCtl(0, 0);
  If (Cur > 0) And Docs[Cur].ReadOnly Then PutC(66, ScrH - 1, Ord('R'), aStatus);
  If (St And $40) <> 0 Then PutC(67, ScrH - 1, Ord('C'), aStatus);
  If (St And $20) <> 0 Then PutC(68, ScrH - 1, Ord('N'), aStatus);
  If Not InsMode Then PutC(69, ScrH - 1, Ord('O'), aStatus);
  If (Cur > 0) And (StatusMode <> 3) Then
  Begin
    P := ZStr(Docs[Cur].CY + 1, 5) + ':' + ZStr(Docs[Cur].CX + 1, 3);
    PutS(ScrW - 1 - Length(P), ScrH - 1, P, aStatus);
  End;
End;

{ ==================================================================== }
{ Partie 8 - Menus (barre en haut de l'ecran, menus deroulants)        }
{ ==================================================================== }

Const
  cmNew = 101; cmOpen = 102; cmMerge = 103; cmSave = 104; cmSaveAs = 105; cmSaveAll = 106;
  cmPrint = 107; cmShell = 108; cmExit = 109;
  cmUndo = 201; cmCut = 202; cmCopy = 203; cmPaste = 204; cmClear = 205; cmSelAll = 206; cmReadOnly = 207;
  cmSource = 301; cmOutput = 302; cmNextStmt = 303; cmWatchWin = 304; cmHelpWin = 305;
  cmNextWin = 306; cmCloseWin = 307; cmViewOpts = 308; cmMaximize = 309;
  cmFind = 401; cmSelText = 402; cmRepeat = 403; cmChange = 404; cmFunction = 405;
  cmNextErr = 406; cmPrevErr = 407;
  cmCompile = 501; cmBuild = 502; cmRebuild = 503; cmSetMain = 504; cmClearMain = 505;
  cmRestart = 601; cmGo = 602; cmToCursor = 603; cmTrace = 604; cmStep = 605; cmAnimate = 606;
  cmCalls = 701; cmSetBp = 702; cmEditBp = 703; cmWatch = 704; cmModify = 705;
  cmOptDisplay = 801; cmOptEnv = 802; cmOptComp = 803; cmOptDirs = 804; cmOptArgs = 805;
  cmHelpIndex = 901; cmHelpContents = 902; cmHelpTopic = 903; cmHelpHelp = 904; cmAbout = 905;

  NMenu = 9;
  MnTitle : Array[1..NMenu] Of String[14] = (
    '~Fichier', '~Edition', '~Vue', '~Recherche', 'Co~mpiler', 'E~x'#130'cuter',
    '~D'#130'bogage', '~Options', 'A~ide');
  { lettres d'origine (File, Edit, View, Search, Make, Run, Debug, Options,
    Help) acceptees aussi avec Alt }
  MnAlias : Array[1..NMenu] Of Char = ('F', 'E', 'V', 'S', 'M', 'R', 'D', 'O', 'H');
  MnFirst : Array[1..NMenu + 1] Of Byte = (1, 13, 22, 35, 44, 50, 57, 63, 69, 75);
  NItem = 74;
  MiText : Array[1..NItem] Of String[44] = (
    { Fichier }
    '~Nouveau', '~Ouvrir...', '~Fusionner...', '~Enregistrer', 'Enregistrer ~sous...',
    '~Tout enregistrer', '-', '~Imprimer...', 'Invite de comman~des', '-', '~Quitter'#9'Alt+F4', '',
    { Edition }
    '~Annuler'#9'Alt+Ret.arr.', 'Co~uper'#9'Maj+Suppr', '~Copier'#9'Ctrl+Inser', 'C~oller'#9'Maj+Inser',
    '~Effacer'#9'Suppr', '-', 'Tout ~s'#130'lectionner', '~Lecture seule', '',
    { Vue }
    '~Source...', '-', 'Ecran de so~rtie'#9'F4', 'Instruction s~uivante', '-',
    'Fen'#136'tre des ~espions', 'Fen'#136'tre d''~aide', 'Fen'#136'tre sui~vante'#9'F6',
    'A~grandir'#9'Ctrl+F10', '~Fermer la fen'#136'tre'#9'Ctrl+F4', '-', '~Options...', '',
    { Recherche }
    '~Rechercher...', 'Texte ~s'#130'lectionn'#130#9'Ctrl+\', 'R'#130'p'#130'ter la ~derni'#138're'#9'F3',
    '~Modifier...', '~Fonction/proc'#130'dure...', '-', 'Erreur s~uivante'#9'Maj+F3',
    'Erreur ~pr'#130'c'#130'dente'#9'Maj+F4', '',
    { Compiler }
    '~Compiler le fichier', 'C~onstruire le fichier principal', '~Reconstruire le fichier principal', '-',
    '~D'#130'finir le fichier principal...', '~Effacer le fichier principal',
    { Execution }
    '~Red'#130'marrer'#9'Maj+F5', '~Ex'#130'cuter'#9'F5', '~Continuer jusqu''au curseur'#9'F7',
    '~Tracer'#9'F8', '~Pas '#133' pas'#9'F10', '~Animer', '',
    { Debogage }
    '~Appels...', '~Point d''arr'#136't...'#9'F9', 'Modifier les points d''a~rr'#136't...', '-',
    '~Espionner une valeur...', '~Modifier une valeur...',
    { Options }
    '~Affichage...', '~Environnement...', 'Indicateurs du ~compilateur...', '~R'#130'pertoires...',
    '-', 'Ar~guments du programme...',
    { Aide }
    '~Index', '~Sommaire', '~Rubrique'#9'F1', 'Aide sur l''~aide'#9'Maj+F1', '-',
    'A ~propos de Zero QuickPascal...');
  MiCmd : Array[1..NItem] Of Word = (
    cmNew, cmOpen, cmMerge, cmSave, cmSaveAs, cmSaveAll, 0, cmPrint, cmShell, 0, cmExit, 0,
    cmUndo, cmCut, cmCopy, cmPaste, cmClear, 0, cmSelAll, cmReadOnly, 0,
    cmSource, 0, cmOutput, cmNextStmt, 0, cmWatchWin, cmHelpWin, cmNextWin, cmMaximize, cmCloseWin, 0, cmViewOpts, 0,
    cmFind, cmSelText, cmRepeat, cmChange, cmFunction, 0, cmNextErr, cmPrevErr, 0,
    cmCompile, cmBuild, cmRebuild, 0, cmSetMain, cmClearMain,
    cmRestart, cmGo, cmToCursor, cmTrace, cmStep, cmAnimate, 0,
    cmCalls, cmSetBp, cmEditBp, 0, cmWatch, cmModify,
    cmOptDisplay, cmOptEnv, cmOptComp, cmOptDirs, 0, cmOptArgs,
    cmHelpIndex, cmHelpContents, cmHelpTopic, cmHelpHelp, 0, cmAbout);

Var
  MnX : Array[1..NMenu] Of LongInt;    { colonne de chaque titre }
  ClipLen : LongInt;                   { longueur du presse-papiers du systeme }
  LastFind : String;

Function MainName : String;
Begin
  If MainFile <> '' Then MainName := MainFile
  Else If Cur > 0 Then
  Begin
    If Docs[Cur].Name <> '' Then MainName := Docs[Cur].Name Else MainName := 'SANSNOM.PAS';
  End
  Else MainName := '';
End;

Function WordAtCursor : String; Forward;
Function CanUndo : Boolean; Forward;
Function HasSelection : Boolean; Forward;
Function ClipboardHasText : Boolean; Forward;

{ texte d'un element (une partie est calculee : noms de fichiers, mot) }
Function ItemText(I : LongInt) : String;
Var S, N : String;
Begin
  S := MiText[I];
  Case MiCmd[I] Of
    cmCompile :
      If Cur > 0 Then
      Begin
        If Docs[Cur].Name = '' Then N := 'SANSNOM.PAS' Else N := NameOf(Docs[Cur].Name);
        S := S + #9 + N;
      End;
    cmBuild, cmRebuild :
      If MainName <> '' Then S := S + #9 + ChangeExt(NameOf(MainName), '.EXE');
    cmHelpTopic :
      Begin
        N := WordAtCursor;
        If N = '' Then N := 'Sommaire';
        S := '~Rubrique : ' + Copy(N, 1, 16) + #9'F1';
      End;
  End;
  ItemText := S;
End;

Function CmdEnabled(C : LongInt) : Boolean;
Var E : Boolean;
Begin
  E := True;
  Case C Of
    cmMerge, cmSave, cmSaveAs, cmSaveAll, cmPrint, cmSelAll, cmReadOnly, cmCloseWin,
    cmFind, cmSelText, cmRepeat, cmChange, cmFunction, cmCompile, cmSetBp, cmToCursor :
      E := Cur > 0;
    cmUndo : E := (Cur > 0) And CanUndo;
    cmCut, cmClear : E := (Cur > 0) And HasSelection And Not Docs[Cur].ReadOnly;
    cmCopy : E := ((Cur > 0) And HasSelection) Or (ActPane = 1);
    cmPaste : E := (Cur > 0) And ClipboardHasText And Not Docs[Cur].ReadOnly;
    cmBuild, cmRebuild, cmGo, cmTrace, cmStep, cmAnimate : E := (Cur > 0) Or (MainFile <> '') Or DbgOn;
    cmClearMain : E := MainFile <> '';
    cmNextErr, cmPrevErr : E := ErrCount > 0;
    cmCalls, cmModify, cmNextStmt : E := DbgOn;
    cmRestart : E := (Cur > 0) Or (MainFile <> '');
    cmEditBp : E := BpCount > 0;
    cmWatchWin : E := WatchCount > 0;
    cmNextWin : E := (DocCount > 1) Or (HelpVis > 0);
    cmMaximize : E := (Cur > 0) Or (HelpVis > 0);
  End;
  CmdEnabled := E;
End;

Procedure DrawMenuBar(Sel : LongInt; ShowHi : Boolean);
Var I, X, A, AH : LongInt;
Begin
  Fill(0, 0, ScrW - 1, 0, 32, aMenu);
  X := 0;
  For I := 1 To NMenu Do
  Begin
    If I = NMenu Then X := ScrW - 1 - HiLen(MnTitle[I]) - 2;
    MnX[I] := X;
    If I = Sel Then
    Begin
      A := aMenuSel; AH := aMenuSelHi;
    End
    Else
    Begin
      A := aMenu;
      If ShowHi Or True Then AH := aMenuHi Else AH := aMenu;
    End;
    PutC(X, 0, 32, A);
    Dummy := PutHi(X + 1, 0, MnTitle[I], A, AH);
    PutC(X + 1 + HiLen(MnTitle[I]), 0, 32, A);
    X := X + HiLen(MnTitle[I]) + 2;
  End;
End;

Function MenuWidth(M : LongInt) : LongInt;
Var I, W, L, T : LongInt; S : String;
Begin
  W := 10;
  For I := MnFirst[M] To MnFirst[M + 1] - 1 Do
  Begin
    S := ItemText(I);
    If (S = '') Or (S = '-') Then Continue;
    T := Pos(#9, S);
    If T > 0 Then L := HiLen(Copy(S, 1, T - 1)) + 3 + Length(Copy(S, T + 1, 255))
    Else L := HiLen(S);
    If L > W Then W := L;
  End;
  MenuWidth := W + 4;
End;

Procedure MenuRect(M : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var N, I : LongInt;
Begin
  N := 0;
  For I := MnFirst[M] To MnFirst[M + 1] - 1 Do
    If MiText[I] <> '' Then Inc(N);
  X1 := MnX[M] - 1;
  If X1 < 0 Then X1 := 0;
  X2 := X1 + MenuWidth(M) - 1;
  If X2 > ScrW - 3 Then
  Begin
    X1 := X1 - (X2 - (ScrW - 3));
    X2 := ScrW - 3;
  End;
  Y1 := 1; Y2 := Y1 + N + 1;
End;

Procedure DrawDropDown(M, Sel : LongInt);
Var X1, Y1, X2, Y2, I, Y, T, A, AH : LongInt; S, R : String; En : Boolean;
Begin
  MenuRect(M, X1, Y1, X2, Y2);
  Fill(X1, Y1, X2, Y2, 32, aMenu);
  Box(X1, Y1, X2, Y2, aMenu, False);
  Shadow(X1, Y1, X2, Y2);
  Y := Y1 + 1;
  For I := MnFirst[M] To MnFirst[M + 1] - 1 Do
  Begin
    S := ItemText(I);
    If S = '' Then Continue;
    If S = '-' Then
    Begin
      HLine(X1, X2, Y, aMenu, 195, 196, 180);
      Inc(Y);
      Continue;
    End;
    En := CmdEnabled(MiCmd[I]);
    If I = Sel Then
    Begin
      A := aMenuSel; AH := aMenuSelHi;
      If Not En Then AH := $08;
      If Not En Then A := $08;
      Fill(X1 + 1, Y, X2 - 1, Y, 32, aMenuSel);
    End
    Else If En Then
    Begin
      A := aMenu; AH := aMenuHi;
    End
    Else
    Begin
      A := aMenuDis; AH := aMenuDis;
    End;
    T := Pos(#9, S);
    If T > 0 Then
    Begin
      R := Copy(S, T + 1, 255);
      S := Copy(S, 1, T - 1);
      PutS(X2 - 1 - Length(R), Y, R, A);
    End;
    Dummy := PutHi(X1 + 2, Y, S, A, AH);
    { coche (Lecture seule, fenetres des espions et de l'aide, Agrandir) }
    If ((MiCmd[I] = cmReadOnly) And (Cur > 0) And Docs[Cur].ReadOnly) Or
       ((MiCmd[I] = cmMaximize) And (((ActPane = 1) And (HelpVis = 2)) Or ((ActPane <> 1) And EdMax))) Or
       ((MiCmd[I] = cmWatchWin) And WatchVis And (WatchCount > 0)) Or
       ((MiCmd[I] = cmHelpWin) And (HelpVis > 0)) Then PutC(X1 + 1, Y, 251, A);
    Inc(Y);
  End;
End;

Function ItemAtRow(M, Row : LongInt) : LongInt;
Var I, Y : LongInt;
Begin
  ItemAtRow := 0;
  Y := 2;
  For I := MnFirst[M] To MnFirst[M + 1] - 1 Do
  Begin
    If MiText[I] = '' Then Continue;
    If Y = Row Then
    Begin
      If MiText[I] <> '-' Then ItemAtRow := I;
      Exit;
    End;
    Inc(Y);
  End;
End;

Function FirstItem(M : LongInt) : LongInt;
Var I : LongInt;
Begin
  FirstItem := MnFirst[M];
  For I := MnFirst[M + 1] - 1 DownTo MnFirst[M] Do
    If (MiText[I] <> '') And (MiText[I] <> '-') Then FirstItem := I;
End;

Function NextItem(M, I, Dir : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := MnFirst[M + 1] - MnFirst[M];
  K := I;
  Repeat
    K := K + Dir;
    If K >= MnFirst[M + 1] Then K := MnFirst[M];
    If K < MnFirst[M] Then K := MnFirst[M + 1] - 1;
    Dec(N);
  Until ((MiText[K] <> '') And (MiText[K] <> '-')) Or (N < 0);
  NextItem := K;
End;

Function MenuAtX(X : LongInt) : LongInt;
Var I : LongInt;
Begin
  MenuAtX := 0;
  For I := 1 To NMenu Do
    If (X >= MnX[I]) And (X <= MnX[I] + HiLen(MnTitle[I]) + 1) Then MenuAtX := I;
End;

Procedure DrawAll; Forward;
Procedure ShowHelpTopic(Id : String); Forward;
Procedure HelpOnCmd(C : LongInt); Forward;

{ menus : rend la commande choisie (0 : aucune) ; Start = menu ouvert
  (0 : barre seule, premier titre en surbrillance) }
Function MenuRun(Start : LongInt; Drop : Boolean) : LongInt;
Var M, It, K, I, X1, Y1, X2, Y2 : LongInt; Done : Boolean; C : Char;
Begin
  MenuRun := 0;
  M := Start;
  If M = 0 Then M := 1;
  It := FirstItem(M);
  Done := False;
  StatusMode := 1;
  Repeat
    DrawAll;
    DrawMenuBar(M, True);
    If Drop Then DrawDropDown(M, It);
    HideCursor;
    Flush;
    K := GetEvent(True);
    If K = kMouse Then
    Begin
      If (MouKind = mkDown) Or (MouKind = mkDouble) Or ((MouKind = mkMove) And (MouBtn <> 0)) Or (MouKind = mkUp) Then
      Begin
        If MouY = 0 Then
        Begin
          I := MenuAtX(MouX);
          If (I > 0) And ((MouKind = mkDown) Or (MouKind = mkDouble) Or (I <> M)) Then
          Begin
            If (I = M) And Drop And (MouKind = mkDown) And Not InWindow Then
            Begin
              Done := True;
            End
            Else
            Begin
              M := I; It := FirstItem(M); Drop := True;
            End;
          End
          Else If (I = 0) And (MouKind = mkDown) Then Done := True;
        End
        Else If Drop Then
        Begin
          MenuRect(M, X1, Y1, X2, Y2);
          If (MouX > X1) And (MouX < X2) And (MouY > Y1) And (MouY < Y2) Then
          Begin
            I := ItemAtRow(M, MouY);
            If I > 0 Then
            Begin
              It := I;
              If ((MouKind = mkUp) Or (MouKind = mkDouble) Or (InWindow And (MouKind = mkDown))) And CmdEnabled(MiCmd[I]) Then
              Begin
                MenuRun := MiCmd[I];
                Done := True;
              End;
            End;
          End
          Else If (MouKind = mkDown) Or (MouKind = mkDouble) Then Done := True;
        End
        Else If MouKind = mkDown Then Done := True;
      End
      Else If MouKind = mkRight Then Done := True;
      Continue;
    End;
    Case K Of
      kEsc, kAltAlone : Done := True;
      kLeft :
        Begin
          Dec(M);
          If M < 1 Then M := NMenu;
          It := FirstItem(M);
        End;
      kRight :
        Begin
          Inc(M);
          If M > NMenu Then M := 1;
          It := FirstItem(M);
        End;
      kDown :
        If Drop Then It := NextItem(M, It, 1)
        Else
        Begin
          Drop := True;
          It := FirstItem(M);
        End;
      kUp :
        If Drop Then It := NextItem(M, It, -1)
        Else
        Begin
          Drop := True;
          It := NextItem(M, FirstItem(M), -1);
        End;
      kHome : If Drop Then It := FirstItem(M);
      kEnd : If Drop Then It := NextItem(M, FirstItem(M), -1);
      kEnter :
        If Not Drop Then
        Begin
          Drop := True;
          It := FirstItem(M);
        End
        Else If CmdEnabled(MiCmd[It]) Then
        Begin
          MenuRun := MiCmd[It];
          Done := True;
        End
        Else If BeepOn Then Dummy := DosBeep(440, 40);
      kF1 :
        Begin
          StatusMode := 0;
          If Drop Then HelpOnCmd(MiCmd[It]) Else ShowHelpTopic('MENUS');
          Done := True;
        End;
    Else
      If (K >= 32) And (K < 256) Then
      Begin
        C := UpStr(Chr(K))[1];
        If Not Drop Then
        Begin
          For I := 1 To NMenu Do
            If (HiKey(MnTitle[I]) = C) Or ((MnAlias[I] = C) And (HiKey(MnTitle[I]) <> C)) Then
            Begin
              M := I; Drop := True; It := FirstItem(M);
              Break;
            End;
        End
        Else
        Begin
          For I := MnFirst[M] To MnFirst[M + 1] - 1 Do
            If (MiText[I] <> '') And (MiText[I] <> '-') And (HiKey(ItemText(I)) = C) Then
            Begin
              It := I;
              If CmdEnabled(MiCmd[I]) Then
              Begin
                MenuRun := MiCmd[I];
                Done := True;
              End;
              Break;
            End;
        End;
      End
      Else If (K >= $110) And (K <= $132) Then
      Begin
        { Alt+lettre : autre menu }
        Done := True;
        UngetKey(K);
      End;
    End;
  Until Done;
  StatusMode := 0;
End;

{ Alt+lettre -> menu (0 : aucun) }
Function AltMenu(K : LongInt) : LongInt;
Const
  AltSc : Array[1..26] Of Byte = ($1E, $30, $2E, $20, $12, $21, $22, $23, $17, $24, $25, $26, $32,
                                  $31, $18, $19, $10, $13, $1F, $14, $16, $2F, $11, $2D, $15, $2C);
Var I, L : LongInt; C : Char;
Begin
  AltMenu := 0;
  C := #0;
  For L := 1 To 26 Do
    If K = $100 + AltSc[L] Then C := Chr(64 + L);
  If C = #0 Then Exit;
  For I := 1 To NMenu Do
    If HiKey(MnTitle[I]) = C Then
    Begin
      AltMenu := I;
      Exit;
    End;
  For I := 1 To NMenu Do
    If MnAlias[I] = C Then
    Begin
      AltMenu := I;
      Exit;
    End;
End;

{ ==================================================================== }
{ Partie 9 - Boites de dialogue (grises, a la facon de QuickPascal)    }
{ ==================================================================== }
{ Une boite est une liste de controles : etiquette, champ de saisie,
  bouton, case a cocher, bouton radio, liste (une ou plusieurs colonnes),
  cadre. RunDlg rend l'identifiant du bouton presse (0 : Echap), ou
  -(numero du controle) quand Entree ou un double clic choisit un element
  d'une liste (l'appelant met la boite a jour et rappelle RunDlg). }

Const
  ctLabel = 1; ctEdit = 2; ctButton = 3; ctCheck = 4; ctRadio = 5; ctList = 6; ctFrame = 7;
  MaxCtl = 40;
  idOk = 1; idCancel = 2; idHelp = 3;

Var
  DlgX, DlgY, DlgW, DlgH : LongInt;
  DlgTitle : String[60];
  DlgHelp : String[30];         { rubrique d'aide de la boite }
  CKind, CX, CY, CW, CH, CId, CVal, CGroup, CList : Array[1..MaxCtl] Of LongInt;
  CText : Array[1..MaxCtl] Of String;
  CDef, CEn : Array[1..MaxCtl] Of Boolean;
  NCtl, DFocus : LongInt;
  EPos, EScr : LongInt;         { champ de saisie : curseur, decalage }
  EFresh : Boolean;             { le premier caractere remplace le texte }
  { listes : 2 au plus par boite }
  LItems : Array[0..1] Of PLineArr;
  LCount, LCap, LTop, LSel, LCols, LColW : Array[0..1] Of LongInt;
  LNotify : Array[0..1] Of Boolean;   { rendre aussi quand la selection change }

Procedure DlgInit(W, H : LongInt; Title : String);
Begin
  DlgW := W; DlgH := H;
  DlgX := (ScrW - W) Div 2; DlgY := (ScrH - H) Div 2;
  If DlgY < 1 Then DlgY := 1;
  DlgTitle := Title;
  DlgHelp := '';
  NCtl := 0; DFocus := 0;
  LNotify[0] := False; LNotify[1] := False;
End;

Function DlgAdd(Kind, X, Y, W, H, Id : LongInt; T : String) : LongInt;
Begin
  DlgAdd := 0;
  If NCtl >= MaxCtl Then Exit;
  Inc(NCtl);
  CKind[NCtl] := Kind; CX[NCtl] := X; CY[NCtl] := Y; CW[NCtl] := W; CH[NCtl] := H;
  CId[NCtl] := Id; CText[NCtl] := T; CVal[NCtl] := 0; CGroup[NCtl] := 0; CList[NCtl] := 0;
  CDef[NCtl] := False; CEn[NCtl] := True;
  If (DFocus = 0) And (Kind In [ctEdit, ctButton, ctCheck, ctRadio, ctList]) Then DFocus := NCtl;
  DlgAdd := NCtl;
End;

Procedure ListClear(L : LongInt);
Var I : LongInt;
Begin
  If LItems[L] <> Nil Then
  Begin
    For I := 0 To LCount[L] - 1 Do FreePStr(LItems[L]^[I]);
  End;
  LCount[L] := 0; LTop[L] := 0; LSel[L] := 0;
End;

Procedure ListAdd(L : LongInt; S : String);
Var NL : PLineArr; NC, I : LongInt;
Begin
  If LCount[L] >= LCap[L] Then
  Begin
    NC := LCap[L] * 2;
    If NC < 64 Then NC := 64;
    GetMem(NL, NC * SizeOf(PStr));
    For I := 0 To LCount[L] - 1 Do NL^[I] := LItems[L]^[I];
    If LItems[L] <> Nil Then FreeMem(LItems[L], LCap[L] * SizeOf(PStr));
    LItems[L] := NL; LCap[L] := NC;
  End;
  LItems[L]^[LCount[L]] := NewPStr(S);
  Inc(LCount[L]);
End;

Function ListItem(L, I : LongInt) : String;
Begin
  ListItem := '';
  If (I >= 0) And (I < LCount[L]) Then
    If LItems[L]^[I] <> Nil Then ListItem := LItems[L]^[I]^;
End;

{ tri alphabetique (insertion) des elements From..LCount-1 }
Procedure ListSort(L, From : LongInt);
Var I, J : LongInt; P : PStr; S : String;
Begin
  For I := From + 1 To LCount[L] - 1 Do
  Begin
    P := LItems[L]^[I];
    S := UpStr(ListItem(L, I));
    J := I - 1;
    While (J >= From) And (UpStr(ListItem(L, J)) > S) Do
    Begin
      LItems[L]^[J + 1] := LItems[L]^[J];
      Dec(J);
    End;
    LItems[L]^[J + 1] := P;
  End;
End;

Function CtlById(Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  CtlById := 0;
  For I := 1 To NCtl Do
    If CId[I] = Id Then
    Begin
      CtlById := I;
      Exit;
    End;
End;

Function CanFocus(I : LongInt) : Boolean;
Begin
  CanFocus := (CKind[I] In [ctEdit, ctButton, ctCheck, ctRadio, ctList]) And CEn[I];
End;

{ la lettre mnemonique d'un controle (pour une etiquette : le suivant) }
Function CtlHot(I : LongInt) : Char;
Begin
  CtlHot := HiKey(CText[I]);
End;

Procedure ListVisible(I : LongInt; Var Rows, Cols : LongInt);
Var L : LongInt;
Begin
  L := CList[I];
  Rows := CH[I] - 2;
  If LCols[L] > 1 Then Rows := CH[I] - 3;
  If Rows < 1 Then Rows := 1;
  Cols := LCols[L];
  If Cols < 1 Then Cols := 1;
End;

Procedure ListFix(I : LongInt);
Var L, Rows, Cols, Per : LongInt;
Begin
  L := CList[I];
  ListVisible(I, Rows, Cols);
  If LSel[L] >= LCount[L] Then LSel[L] := LCount[L] - 1;
  If LSel[L] < 0 Then LSel[L] := 0;
  If Cols = 1 Then
  Begin
    If LSel[L] < LTop[L] Then LTop[L] := LSel[L];
    If LSel[L] >= LTop[L] + Rows Then LTop[L] := LSel[L] - Rows + 1;
  End
  Else
  Begin
    { LTop = premiere colonne visible }
    Per := Rows;
    If LSel[L] Div Per < LTop[L] Then LTop[L] := LSel[L] Div Per;
    If LSel[L] Div Per >= LTop[L] + Cols Then LTop[L] := LSel[L] Div Per - Cols + 1;
  End;
  If LTop[L] < 0 Then LTop[L] := 0;
End;

Procedure DrawCtl(I : LongInt; Foc : Boolean);
Var X, Y, A, K, L, R, C, Rows, Cols, Idx, W : LongInt; S : String;
Begin
  X := DlgX + CX[I]; Y := DlgY + CY[I];
  Case CKind[I] Of
    ctLabel :
      Begin
        If CEn[I] Then Dummy := PutHi(X, Y, CText[I], aDlg, aDlgHi)
        Else Dummy := PutHi(X, Y, CText[I], aDlgDis, aDlgDis);
      End;
    ctFrame :
      Begin
        Box(X, Y, X + CW[I] - 1, Y + CH[I] - 1, aDlg, False);
        If CText[I] <> '' Then Dummy := PutHi(X + 2, Y, ' ' + CText[I] + ' ', aDlg, aDlgHi);
      End;
    ctEdit :
      Begin
        PutC(X, Y, Ord('['), aDlg);
        PutC(X + CW[I] + 1, Y, Ord(']'), aDlg);
        S := CText[I];
        If Foc Then
        Begin
          If EPos < EScr Then EScr := EPos;
          If EPos - EScr > CW[I] - 1 Then EScr := EPos - CW[I] + 1;
        End
        Else EScr := 0;
        For K := 0 To CW[I] - 1 Do
        Begin
          If K + EScr + 1 <= Length(S) Then C := Ord(S[K + EScr + 1]) Else C := 32;
          If Foc And EFresh And (K + EScr + 1 <= Length(S)) Then A := aEditSel Else A := aDlg;
          PutC(X + 1 + K, Y, C, A);
        End;
        If Foc Then SetCursor(X + 1 + EPos - EScr, Y, False);
      End;
    ctButton :
      Begin
        If Foc Or CDef[I] Then A := aBtnFoc Else A := aBtn;
        If Not CEn[I] Then A := aDlgDis;
        S := CText[I];
        W := HiLen(S);
        PutC(X, Y, Ord('<'), A);
        If CEn[I] Then Dummy := PutHi(X + 2, Y, S, A, aDlgHi) Else Dummy := PutHi(X + 2, Y, S, A, A);
        PutC(X + 1, Y, 32, aDlg);
        PutC(X + 2 + W, Y, 32, aDlg);
        PutC(X + 3 + W, Y, Ord('>'), A);
        If Foc Then SetCursor(X + 2, Y, False);
      End;
    ctCheck :
      Begin
        If CVal[I] <> 0 Then S := '[X] ' Else S := '[ ] ';
        If CEn[I] Then A := aDlg Else A := aDlgDis;
        PutS(X, Y, S, A);
        If CEn[I] Then Dummy := PutHi(X + 4, Y, CText[I], A, aDlgHi) Else Dummy := PutHi(X + 4, Y, CText[I], A, A);
        If Foc Then SetCursor(X + 1, Y, False);
      End;
    ctRadio :
      Begin
        If CVal[I] <> 0 Then S := '('#7') ' Else S := '( ) ';
        If CEn[I] Then A := aDlg Else A := aDlgDis;
        PutS(X, Y, S, A);
        If CEn[I] Then Dummy := PutHi(X + 4, Y, CText[I], A, aDlgHi) Else Dummy := PutHi(X + 4, Y, CText[I], A, A);
        If Foc Then SetCursor(X + 1, Y, False);
      End;
    ctList :
      Begin
        L := CList[I];
        Box(X, Y, X + CW[I] - 1, Y + CH[I] - 1, aDlg, False);
        Fill(X + 1, Y + 1, X + CW[I] - 2, Y + CH[I] - 2, 32, aList);
        ListVisible(I, Rows, Cols);
        If Cols = 1 Then
        Begin
          For R := 0 To Rows - 1 Do
          Begin
            Idx := LTop[L] + R;
            If Idx >= LCount[L] Then Break;
            S := PadR(' ' + ListItem(L, Idx), CW[I] - 3);
            If Idx = LSel[L] Then
            Begin
              If Foc Then A := aListSel Else A := $78;
            End
            Else A := aList;
            PutS(X + 1, Y + 1 + R, S, A);
            If (Idx = LSel[L]) And Foc Then SetCursor(X + 2, Y + 1 + R, False);
          End;
          VScroll(X + CW[I] - 1, Y + 1, Y + CH[I] - 2, LSel[L], LCount[L], aDlg);
        End
        Else
        Begin
          W := LColW[L];
          For C := 0 To Cols - 1 Do
            For R := 0 To Rows - 1 Do
            Begin
              Idx := (LTop[L] + C) * Rows + R;
              If Idx >= LCount[L] Then Break;
              S := PadR(' ' + ListItem(L, Idx), W - 1);
              If Idx = LSel[L] Then
              Begin
                If Foc Then A := aListSel Else A := $78;
              End
              Else A := aList;
              PutS(X + 1 + C * W, Y + 1 + R, S, A);
              If (Idx = LSel[L]) And Foc Then SetCursor(X + 2 + C * W, Y + 1 + R, False);
            End;
          HScroll(Y + CH[I] - 2, X + 1, X + CW[I] - 2, LSel[L], LCount[L], aDlg);
        End;
      End;
  End;
End;

Procedure DrawDlg;
Var I : LongInt;
Begin
  Fill(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1, 32, aDlg);
  Box(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1, aDlg, False);
  If DlgTitle <> '' Then CenterS(DlgX, DlgX + DlgW - 1, DlgY, ' ' + DlgTitle + ' ', aDlg);
  Shadow(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1);
  HideCursor;
  For I := 1 To NCtl Do DrawCtl(I, I = DFocus);
End;

Procedure FocusNext(Dir : LongInt);
Var I, N : LongInt;
Begin
  I := DFocus; N := NCtl;
  Repeat
    I := I + Dir;
    If I > NCtl Then I := 1;
    If I < 1 Then I := NCtl;
    Dec(N);
  Until CanFocus(I) Or (N < 0);
  { un groupe de boutons radio : le bouton coche recoit le focus }
  If CKind[I] = ctRadio Then
  Begin
    For N := 1 To NCtl Do
      If (CKind[N] = ctRadio) And (CGroup[N] = CGroup[I]) And (CVal[N] <> 0) Then I := N;
  End;
  DFocus := I;
  If CKind[I] = ctEdit Then
  Begin
    EPos := Length(CText[I]); EScr := 0; EFresh := True;
  End;
End;

Procedure SetFocus(I : LongInt);
Begin
  If (I < 1) Or (I > NCtl) Then Exit;
  DFocus := I;
  If CKind[I] = ctEdit Then
  Begin
    EPos := Length(CText[I]); EScr := 0; EFresh := True;
  End;
End;

Procedure RadioSet(I : LongInt);
Var K : LongInt;
Begin
  For K := 1 To NCtl Do
    If (CKind[K] = ctRadio) And (CGroup[K] = CGroup[I]) Then CVal[K] := 0;
  CVal[I] := 1;
End;

Function RadioValue(G : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  RadioValue := 0; N := 0;
  For K := 1 To NCtl Do
    If (CKind[K] = ctRadio) And (CGroup[K] = G) Then
    Begin
      If CVal[K] <> 0 Then RadioValue := N;
      Inc(N);
    End;
End;

{ touche dans un champ de saisie ; vrai si elle est prise }
Function EditKey(I, K : LongInt) : Boolean;
Var S : String;
Begin
  EditKey := True;
  S := CText[I];
  Case K Of
    kLeft : If EPos > 0 Then Dec(EPos);
    kRight : If EPos < Length(S) Then Inc(EPos);
    kHome : EPos := 0;
    kEnd : EPos := Length(S);
    kBack :
      If EFresh Then
      Begin
        S := ''; EPos := 0;
      End
      Else If EPos > 0 Then
      Begin
        Delete(S, EPos, 1);
        Dec(EPos);
      End;
    kDel :
      If EFresh Then
      Begin
        S := ''; EPos := 0;
      End
      Else If EPos < Length(S) Then Delete(S, EPos + 1, 1);
  Else
    If (K >= 32) And (K < 256) And (K <> 127) Then
    Begin
      If EFresh Then
      Begin
        S := ''; EPos := 0;
      End;
      If Length(S) < 250 Then
      Begin
        Insert(Chr(K), S, EPos + 1);
        Inc(EPos);
      End;
    End
    Else EditKey := False;
  End;
  CText[I] := S;
  If (K = kLeft) Or (K = kRight) Or (K = kHome) Or (K = kEnd) Or (K = kBack) Or (K = kDel) Or
     ((K >= 32) And (K < 256) And (K <> 127)) Then EFresh := False;
End;

Procedure ListKey(I, K : LongInt; Var Changed : Boolean);
Var L, Rows, Cols, Old, J : LongInt; C : Char;
Begin
  L := CList[I];
  ListVisible(I, Rows, Cols);
  Old := LSel[L];
  Case K Of
    kUp : Dec(LSel[L]);
    kDown : Inc(LSel[L]);
    kLeft : If Cols > 1 Then LSel[L] := LSel[L] - Rows;
    kRight : If Cols > 1 Then LSel[L] := MinL(LSel[L] + Rows, LCount[L] - 1);
    kPgUp : LSel[L] := LSel[L] - Rows * Cols;
    kPgDn : LSel[L] := LSel[L] + Rows * Cols;
    kHome : LSel[L] := 0;
    kEnd : LSel[L] := LCount[L] - 1;
  Else
    If (K > 32) And (K < 256) Then
    Begin
      C := UpCase(Chr(K));
      For J := 1 To LCount[L] Do
        If UpCase((ListItem(L, (Old + J) Mod LCount[L]) + ' ')[1]) = C Then
        Begin
          LSel[L] := (Old + J) Mod LCount[L];
          Break;
        End;
    End;
  End;
  If LSel[L] < 0 Then LSel[L] := 0;
  If LSel[L] >= LCount[L] Then LSel[L] := LCount[L] - 1;
  ListFix(I);
  Changed := LSel[L] <> Old;
End;

{ clic dans une liste : element sous la souris (-1 : aucun) }
Function ListHit(I, MX, MY : LongInt) : LongInt;
Var L, X, Y, Rows, Cols, Idx : LongInt;
Begin
  ListHit := -1;
  L := CList[I];
  X := DlgX + CX[I]; Y := DlgY + CY[I];
  ListVisible(I, Rows, Cols);
  If (MY <= Y) Or (MY > Y + Rows) Or (MX <= X) Or (MX >= X + CW[I] - 1) Then Exit;
  If Cols = 1 Then Idx := LTop[L] + MY - Y - 1
  Else Idx := (LTop[L] + (MX - X - 1) Div LColW[L]) * Rows + MY - Y - 1;
  If (Idx >= 0) And (Idx < LCount[L]) Then ListHit := Idx;
End;

Function CtlAt(MX, MY : LongInt) : LongInt;
Var I, X, Y : LongInt;
Begin
  CtlAt := 0;
  For I := 1 To NCtl Do
  Begin
    X := DlgX + CX[I]; Y := DlgY + CY[I];
    Case CKind[I] Of
      ctEdit : If (MY = Y) And (MX >= X) And (MX <= X + CW[I] + 1) Then CtlAt := I;
      ctButton : If (MY = Y) And (MX >= X) And (MX <= X + HiLen(CText[I]) + 3) Then CtlAt := I;
      ctCheck, ctRadio : If (MY = Y) And (MX >= X) And (MX <= X + 4 + HiLen(CText[I])) Then CtlAt := I;
      ctList : If (MY >= Y) And (MY < Y + CH[I]) And (MX >= X) And (MX < X + CW[I]) Then CtlAt := I;
    End;
  End;
End;

Function DefButton : LongInt;
Var I : LongInt;
Begin
  DefButton := 0;
  For I := 1 To NCtl Do
    If (CKind[I] = ctButton) And CDef[I] Then DefButton := I;
End;


Function RunDlg : LongInt;
Var K, I, J, R, L, Rows, Cols, Hit : LongInt; Done, Ch : Boolean; C : Char;
Begin
  RunDlg := 0;
  Done := False;
  R := 0;
  If (DFocus > 0) And (CKind[DFocus] = ctEdit) And (EPos > Length(CText[DFocus])) Then EPos := Length(CText[DFocus]);
  For I := 1 To NCtl Do If CKind[I] = ctList Then ListFix(I);
  Repeat
    StatusMode := 2;
    DrawAll;
    DrawDlg;
    Flush;
    K := GetEvent(True);
    If K = kMouse Then
    Begin
      If (MouKind = mkDown) Or (MouKind = mkDouble) Then
      Begin
        I := CtlAt(MouX, MouY);
        If I = 0 Then Continue;
        If Not CEn[I] Then Continue;
        Case CKind[I] Of
          ctButton :
            Begin
              SetFocus(I);
              R := CId[I]; Done := True;
            End;
          ctCheck :
            Begin
              SetFocus(I);
              CVal[I] := 1 - CVal[I];
            End;
          ctRadio :
            Begin
              SetFocus(I);
              RadioSet(I);
            End;
          ctEdit :
            Begin
              SetFocus(I);
              EFresh := False;
              EPos := MinL(Length(CText[I]), MaxL(0, MouX - (DlgX + CX[I] + 1) + EScr));
            End;
          ctList :
            Begin
              SetFocus(I);
              L := CList[I];
              ListVisible(I, Rows, Cols);
              Hit := ListHit(I, MouX, MouY);
              If Hit >= 0 Then
              Begin
                J := LSel[L];
                LSel[L] := Hit;
                If MouKind = mkDouble Then
                Begin
                  R := -I; Done := True;
                End
                Else If LNotify[L] And (J <> Hit) Then
                Begin
                  R := -100 - I; Done := True;
                End;
              End
              Else If Cols = 1 Then
              Begin
                { barre de defilement }
                If MouX = DlgX + CX[I] + CW[I] - 1 Then
                Begin
                  If MouY <= DlgY + CY[I] + 1 Then Dec(LSel[L])
                  Else If MouY >= DlgY + CY[I] + CH[I] - 2 Then Inc(LSel[L])
                  Else LSel[L] := ((MouY - DlgY - CY[I] - 1) * LCount[L]) Div MaxL(1, CH[I] - 2);
                  If LSel[L] < 0 Then LSel[L] := 0;
                  If LSel[L] >= LCount[L] Then LSel[L] := LCount[L] - 1;
                  If LNotify[L] Then
                  Begin
                    R := -100 - I; Done := True;
                  End;
                End;
              End
              Else If MouY = DlgY + CY[I] + CH[I] - 2 Then
              Begin
                If MouX <= DlgX + CX[I] + 1 Then LSel[L] := LSel[L] - Rows
                Else If MouX >= DlgX + CX[I] + CW[I] - 2 Then LSel[L] := LSel[L] + Rows;
                If LSel[L] < 0 Then LSel[L] := 0;
                If LSel[L] >= LCount[L] Then LSel[L] := LCount[L] - 1;
              End;
              ListFix(I);
            End;
        End;
      End
      Else If (MouKind = mkWheelUp) Or (MouKind = mkWheelDown) Then
      Begin
        I := CtlAt(MouX, MouY);
        If (I > 0) And (CKind[I] = ctList) Then
        Begin
          If MouKind = mkWheelUp Then ListKey(I, kUp, Ch) Else ListKey(I, kDown, Ch);
        End;
      End;
      Continue;
    End;
    If K = kEsc Then
    Begin
      R := 0; Done := True;
    End
    Else If K = kTab Then FocusNext(1)
    Else If K = kShTab Then FocusNext(-1)
    Else If K = kF1 Then
    Begin
      If DlgHelp <> '' Then
      Begin
        R := idHelp; Done := True;
      End;
    End
    Else If K = kEnter Then
    Begin
      If (DFocus > 0) And (CKind[DFocus] = ctButton) Then
      Begin
        R := CId[DFocus]; Done := True;
      End
      Else If (DFocus > 0) And (CKind[DFocus] = ctList) Then
      Begin
        R := -DFocus; Done := True;
      End
      Else
      Begin
        I := DefButton;
        If I > 0 Then R := CId[I] Else R := idOk;
        Done := True;
      End;
    End
    Else If DFocus > 0 Then
    Begin
      I := DFocus;
      Case CKind[I] Of
        ctEdit :
          If Not EditKey(I, K) Then
          Begin
            If (K = kUp) Or (K = kDown) Then FocusNext(1);
          End;
        ctCheck :
          If K = 32 Then CVal[I] := 1 - CVal[I]
          Else If (K = kUp) Or (K = kLeft) Then FocusNext(-1)
          Else If (K = kDown) Or (K = kRight) Then FocusNext(1);
        ctRadio :
          If (K = kUp) Or (K = kLeft) Or (K = kDown) Or (K = kRight) Then
          Begin
            J := I;
            Repeat
              If (K = kUp) Or (K = kLeft) Then Dec(J) Else Inc(J);
              If J < 1 Then J := NCtl;
              If J > NCtl Then J := 1;
            Until (CKind[J] = ctRadio) And (CGroup[J] = CGroup[I]);
            RadioSet(J);
            DFocus := J;
          End
          Else If K = 32 Then RadioSet(I);
        ctList :
          Begin
            ListKey(I, K, Ch);
            If Ch And LNotify[CList[I]] Then
            Begin
              R := -100 - I; Done := True;
            End;
          End;
        ctButton :
          If K = 32 Then
          Begin
            R := CId[I]; Done := True;
          End
          Else If (K = kLeft) Or (K = kUp) Then FocusNext(-1)
          Else If (K = kRight) Or (K = kDown) Then FocusNext(1);
      End;
      { Alt+lettre, ou lettre hors d'un champ de saisie et d'une liste :
        controle de cette lettre }
      If Not Done And (((K >= $110) And (K <= $132)) Or ((K > 32) And (K < 128) And Not (CKind[I] In [ctEdit, ctList]))) Then
      Begin
        If K >= $100 Then
        Begin
          C := #0;
          Case K - $100 Of
            $1E : C := 'A'; $30 : C := 'B'; $2E : C := 'C'; $20 : C := 'D'; $12 : C := 'E';
            $21 : C := 'F'; $22 : C := 'G'; $23 : C := 'H'; $17 : C := 'I'; $24 : C := 'J';
            $25 : C := 'K'; $26 : C := 'L'; $32 : C := 'M'; $31 : C := 'N'; $18 : C := 'O';
            $19 : C := 'P'; $10 : C := 'Q'; $13 : C := 'R'; $1F : C := 'S'; $14 : C := 'T';
            $16 : C := 'U'; $2F : C := 'V'; $11 : C := 'W'; $2D : C := 'X'; $15 : C := 'Y';
            $2C : C := 'Z';
          End;
        End
        Else C := UpCase(Chr(K));
        For J := 1 To NCtl Do
          If (C <> #0) And (CtlHot(J) = C) And CEn[J] Then
          Begin
            Case CKind[J] Of
              ctLabel, ctFrame :
                If (J < NCtl) And CanFocus(J + 1) Then SetFocus(J + 1);
              ctButton :
                Begin
                  SetFocus(J);
                  R := CId[J]; Done := True;
                End;
              ctCheck :
                Begin
                  SetFocus(J);
                  CVal[J] := 1 - CVal[J];
                End;
              ctRadio :
                Begin
                  SetFocus(J);
                  RadioSet(J);
                End;
            Else
              SetFocus(J);
            End;
            Break;
          End;
      End;
    End;
  Until Done;
  StatusMode := 0;
  HideCursor;
  RunDlg := R;
End;

{ boite de message : Lines separees par '|' ; Buttons separes par '|'
  (le premier est le bouton par defaut) ; rend le numero du bouton (1..),
  0 pour Echap }
Function MsgBox(Title, Text, Buttons : String) : LongInt;
Var Lines : Array[1..16] Of String[76]; NL, I, W, P, NB, X, BW, R : LongInt; S, B : String;
    BT : Array[1..5] Of String[30];
Begin
  NL := 0;
  S := Text;
  While (S <> '') And (NL < 16) Do
  Begin
    P := Pos('|', S);
    If P = 0 Then P := Length(S) + 1;
    B := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    { coupure des lignes trop longues }
    While (Length(B) > 66) And (NL < 15) Do
    Begin
      I := 66;
      While (I > 20) And (B[I] <> ' ') Do Dec(I);
      Inc(NL);
      Lines[NL] := Copy(B, 1, I - 1);
      Delete(B, 1, I);
    End;
    Inc(NL);
    Lines[NL] := B;
  End;
  NB := 0;
  S := Buttons;
  While (S <> '') And (NB < 5) Do
  Begin
    P := Pos('|', S);
    If P = 0 Then P := Length(S) + 1;
    Inc(NB);
    BT[NB] := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  End;
  W := 30;
  For I := 1 To NL Do If Length(Lines[I]) + 6 > W Then W := Length(Lines[I]) + 6;
  BW := 0;
  For I := 1 To NB Do BW := BW + HiLen(BT[I]) + 6;
  If BW + 4 > W Then W := BW + 4;
  If W > 76 Then W := 76;
  DlgInit(W, NL + 6, Title);
  For I := 1 To NL Do Dummy := DlgAdd(ctLabel, 3, 1 + I, Length(Lines[I]), 1, 0, Lines[I]);
  X := (W - BW) Div 2 + 1;
  For I := 1 To NB Do
  Begin
    R := DlgAdd(ctButton, X, NL + 4, 0, 1, I, BT[I]);
    If I = 1 Then CDef[R] := True;
    X := X + HiLen(BT[I]) + 6;
  End;
  { premier bouton : le focus }
  For I := 1 To NCtl Do
    If CKind[I] = ctButton Then
    Begin
      DFocus := I;
      Break;
    End;
  Dummy := 0;
  FillChar(Lines, SizeOf(Lines), 0);
  MsgBox := RunDlg;
End;

Procedure Info(Title, Text : String);
Begin
  Dummy := MsgBox(Title, Text, 'OK');
End;

Function Confirm(Title, Text : String) : LongInt;
Var R : LongInt;
Begin
  { 1 Oui, 2 Non, 0 Annuler }
  R := MsgBox(Title, Text, '~Oui|~Non|Annuler');
  If R = 3 Then R := 0;
  Confirm := R;
End;

{ boite d'une ligne de saisie ; vrai si OK }
Function AskStr(Title, Prompt : String; Var S : String; W : LongInt) : Boolean;
Var E, B : LongInt;
Begin
  AskStr := False;
  If W < 20 Then W := 20;
  DlgInit(W + 8, 8, Title);
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, Prompt);
  E := DlgAdd(ctEdit, 3, 3, W, 1, 10, S);
  B := DlgAdd(ctButton, (W + 8) Div 2 - 12, 5, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, (W + 8) Div 2 + 2, 5, 0, 1, idCancel, 'Annuler');
  SetFocus(E);
  If RunDlg = idOk Then
  Begin
    S := CText[E];
    AskStr := True;
  End;
End;

{ ==================================================================== }
{ Partie 10 - Editeur : curseur, saisie, blocs, presse-papiers         }
{ ==================================================================== }

Var
  Marks : Array[0..3] Of LongInt;      { signets (Ctrl+K n, Ctrl+Q n) : ligne + 1 }
  MarkDoc : Array[0..3] Of LongInt;
  ClipData : PByteArr;                 { presse-papiers interne (texte complet) }
  ClipSize, ClipCap, ClipSeqMine : LongInt;
  LastRawTime, KeyGap : LongInt;
  Dragging : Boolean;

Procedure EnsureVisible;
Var D, R : LongInt;
Begin
  D := Cur;
  If D = 0 Then Exit;
  If Docs[D].CY < 0 Then Docs[D].CY := 0;
  If Docs[D].CY >= Docs[D].N Then Docs[D].CY := Docs[D].N - 1;
  If Docs[D].CX < 0 Then Docs[D].CX := 0;
  If Docs[D].CX > 254 Then Docs[D].CX := 254;
  R := EdRows;
  If EdY1 < 0 Then R := 20;
  If Docs[D].CY < Docs[D].TopY Then Docs[D].TopY := Docs[D].CY;
  If Docs[D].CY >= Docs[D].TopY + R Then Docs[D].TopY := Docs[D].CY - R + 1;
  If Docs[D].TopY < 0 Then Docs[D].TopY := 0;
  If Docs[D].CX < Docs[D].LeftX Then Docs[D].LeftX := MaxL(0, Docs[D].CX - 8);
  If Docs[D].CX >= Docs[D].LeftX + EdCols Then Docs[D].LeftX := Docs[D].CX - EdCols + 8;
End;

{ Vue -> Agrandir (Ctrl+F10, [fleche] du cadre, double-clic sur le titre) :
  la fenetre d'edition passe de sa taille de depart (bureau visible autour)
  a tout l'espace entre la barre de menus et la ligne d'etat, et inversement }
Procedure ToggleEdMax;
Begin
  EdMax := Not EdMax;
  Layout;
  EnsureVisible;
End;

Function HasSelection : Boolean;
Var A, B, C, E : LongInt;
Begin
  HasSelection := (Cur > 0) And SelRange(Cur, A, B, C, E);
End;

Function CanUndo : Boolean;
Var I : LongInt;
Begin
  CanUndo := False;
  For I := UCount DownTo 1 Do
    If UDoc[I] = Cur Then
    Begin
      CanUndo := True;
      Exit;
    End;
End;

Function ClipboardHasText : Boolean;
Begin
  ClipboardHasText := KTask(141, 0, 0, 0) > 0;
End;

Procedure SelStart;
Begin
  If Not Docs[Cur].SelOn Then
  Begin
    Docs[Cur].SelOn := True;
    Docs[Cur].SY := Docs[Cur].CY; Docs[Cur].SX := Docs[Cur].CX;
  End;
End;

Procedure SelNone;
Begin
  If Cur > 0 Then Docs[Cur].SelOn := False;
End;

{ ---- presse-papiers ---- }

Procedure ClipReserve(N : LongInt);
Var NB : PByteArr; NC, I : LongInt;
Begin
  If N <= ClipCap Then Exit;
  NC := ClipCap * 2;
  If NC < 32768 Then NC := 32768;
  While NC < N Do NC := NC * 2;
  GetMem(NB, NC);
  For I := 0 To ClipSize - 1 Do NB^[I] := ClipData^[I];
  If ClipData <> Nil Then FreeMem(ClipData, ClipCap);
  ClipData := NB; ClipCap := NC;
End;

Procedure ClipAddStr(S : String);
Var I : LongInt;
Begin
  ClipReserve(ClipSize + Length(S) + 2);
  For I := 1 To Length(S) Do ClipData^[ClipSize + I - 1] := Ord(S[I]);
  ClipSize := ClipSize + Length(S);
End;

{ texte de la selection dans le presse-papiers interne (CR LF entre les lignes) }
Procedure SelToClip;
Var Y1, X1, Y2, X2, I : LongInt; S : String;
Begin
  ClipSize := 0;
  If Not SelRange(Cur, Y1, X1, Y2, X2) Then Exit;
  For I := Y1 To Y2 Do
  Begin
    S := DocLine(Cur, I);
    If I = Y2 Then S := Copy(S, 1, X2);
    If I = Y1 Then
    Begin
      While Length(S) < X1 Do S := S + ' ';
      S := Copy(S, X1 + 1, 255);
    End;
    ClipAddStr(S);
    If I < Y2 Then ClipAddStr(#13#10);
  End;
End;

Procedure ClipToSystem;
Begin
  ClipReserve(ClipSize + 1);
  ClipData^[ClipSize] := 0;
  ClipSeqMine := KTask(140, LongInt(ClipData), MinL(ClipSize, 32767), 0);
End;

{ presse-papiers du systeme -> interne (sauf si c'est encore notre texte,
  qui peut depasser les 32 Ko du presse-papiers du systeme) }
Procedure ClipFromSystem;
Var N : LongInt;
Begin
  If (ClipSeqMine <> 0) And (KTask(142, 0, 0, 0) = ClipSeqMine) Then Exit;
  N := KTask(141, 0, 0, 0);
  ClipReserve(N + 2);
  N := KTask(141, LongInt(ClipData), ClipCap, 0);
  If N < 0 Then N := 0;
  ClipSize := N;
  ClipSeqMine := 0;
End;

Procedure DeleteSel;
Var Y1, X1, Y2, X2, I : LongInt; A, B : String;
Begin
  If Not SelRange(Cur, Y1, X1, Y2, X2) Then
  Begin
    SelNone;
    Exit;
  End;
  A := DocLine(Cur, Y1);
  While Length(A) < X1 Do A := A + ' ';
  A := Copy(A, 1, X1);
  B := Copy(DocLine(Cur, Y2), X2 + 1, 255);
  For I := Y2 DownTo Y1 + 1 Do DocDelLine(Cur, I);
  If Length(A) + Length(B) > 255 Then B := Copy(B, 1, 255 - Length(A));
  DocSetLine(Cur, Y1, A + B);
  Docs[Cur].CY := Y1; Docs[Cur].CX := X1;
  Docs[Cur].SelOn := False;
End;

{ inserer un texte (CR LF ou LF entre les lignes) au curseur }
Procedure InsertBuf(P : PByteArr; N : LongInt);
Var I, Y, X : LongInt; Head, Tail, S : String; C : Char; First : Boolean;
Begin
  If N <= 0 Then Exit;
  Y := Docs[Cur].CY; X := Docs[Cur].CX;
  Head := DocLine(Cur, Y);
  While Length(Head) < X Do Head := Head + ' ';
  Tail := Copy(Head, X + 1, 255);
  Head := Copy(Head, 1, X);
  S := Head; First := True;
  I := 0;
  While I < N Do
  Begin
    C := Chr(P^[I]);
    If (C = #13) Or (C = #10) Then
    Begin
      If (C = #13) And (I + 1 < N) And (P^[I + 1] = 10) Then Inc(I);
      If First Then DocSetLine(Cur, Y, S) Else DocInsLine(Cur, Y, S);
      First := False;
      Inc(Y);
      S := '';
    End
    Else If C = #9 Then
    Begin
      Repeat
        If Length(S) < 255 Then S := S + ' ';
      Until (Length(S) Mod 8 = 0) Or (Length(S) >= 255);
    End
    Else If (C >= ' ') Or (C = #26) Then
    Begin
      If (C <> #26) And (Length(S) < 255) Then S := S + C;
    End;
    Inc(I);
  End;
  X := Length(S);
  If Length(S) + Length(Tail) > 255 Then Tail := Copy(Tail, 1, 255 - Length(S));
  If First Then DocSetLine(Cur, Y, S + Tail) Else DocInsLine(Cur, Y, S + Tail);
  Docs[Cur].CY := Y; Docs[Cur].CX := X;
End;

Procedure EdCopy;
Begin
  If Not HasSelection Then Exit;
  SelToClip;
  ClipToSystem;
End;

Procedure EdCut;
Begin
  If Not HasSelection Or Docs[Cur].ReadOnly Then Exit;
  UndoGroup;
  SelToClip;
  ClipToSystem;
  DeleteSel;
End;

Procedure EdPaste;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  ClipFromSystem;
  If ClipSize = 0 Then Exit;
  UndoGroup;
  If HasSelection Then DeleteSel;
  SelNone;
  InsertBuf(ClipData, ClipSize);
  UndoGroup;
End;

Procedure EdClear;
Begin
  If Not HasSelection Or Docs[Cur].ReadOnly Then Exit;
  UndoGroup;
  DeleteSel;
End;

Procedure EdUndo;
Var I, G, D, K : LongInt;
Begin
  I := UCount;
  While (I > 0) And (UDoc[I] <> Cur) Do Dec(I);
  If I = 0 Then Exit;
  G := UGroup[I];
  UNoRecord := True;
  D := Cur;
  While (I > 0) And (UDoc[I] = D) And (UGroup[I] = G) Do
  Begin
    Case UKind[I] Of
      uChange :
        Begin
          FreePStr(Docs[D].L^[ULine[I]]);
          Inc(EditSeq);
          If UText[I] <> Nil Then Docs[D].L^[ULine[I]] := NewPStr(UText[I]^);
          DocInvalidate(D, ULine[I]);
        End;
      uIns : DocDelLine(D, ULine[I]);
      uDel :
        If UText[I] <> Nil Then DocInsLine(D, ULine[I], UText[I]^) Else DocInsLine(D, ULine[I], '');
    End;
    Docs[D].CY := UCY[I]; Docs[D].CX := UCX[I];
    FreePStr(UText[I]);
    { retirer l'element I de la pile }
    For K := I To UCount - 1 Do
    Begin
      UDoc[K] := UDoc[K + 1]; UKind[K] := UKind[K + 1]; ULine[K] := ULine[K + 1];
      UGroup[K] := UGroup[K + 1]; UText[K] := UText[K + 1]; UCY[K] := UCY[K + 1]; UCX[K] := UCX[K + 1];
    End;
    UText[UCount] := Nil;
    Dec(UCount);
    Dec(I);
    While (I > 0) And (UDoc[I] <> D) Do Dec(I);
  End;
  UNoRecord := False;
  Docs[D].SelOn := False;
  Docs[D].Modified := True;
  ULastLine := -1;
End;

{ ---- saisie ---- }

Function LeadSpaces(S : String) : LongInt;
Var I : LongInt;
Begin
  I := 0;
  While (I < Length(S)) And (S[I + 1] = ' ') Do Inc(I);
  If I = Length(S) Then LeadSpaces := -1 Else LeadSpaces := I;
End;

{ retrait de la ligne : celui de la derniere ligne non vide au-dessus }
Function IndentFor(Y : LongInt) : LongInt;
Var K, L : LongInt;
Begin
  IndentFor := 0;
  For K := Y DownTo MaxL(0, Y - 200) Do
  Begin
    L := LeadSpaces(DocLine(Cur, K));
    If L >= 0 Then
    Begin
      IndentFor := L;
      Exit;
    End;
  End;
End;

Procedure TypeChar(C : Char);
Var S : String; X : LongInt;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  If HasSelection Then
  Begin
    UndoGroup;
    DeleteSel;
  End;
  SelNone;
  If (ULastLine <> Docs[Cur].CY) Or (ULastDoc <> Cur) Then UndoGroup;
  ULastLine := Docs[Cur].CY; ULastDoc := Cur;
  S := DocLine(Cur, Docs[Cur].CY);
  X := Docs[Cur].CX;
  While Length(S) < X Do S := S + ' ';
  If InsMode Or (X >= Length(S)) Then
  Begin
    If Length(S) >= 255 Then
    Begin
      If BeepOn Then Dummy := DosBeep(880, 30);
      Exit;
    End;
    Insert(C, S, X + 1);
  End
  Else S[X + 1] := C;
  DocSetLine(Cur, Docs[Cur].CY, S);
  Inc(Docs[Cur].CX);
End;

Procedure EdEnter;
Var S, A, B : String; Ind, Y : LongInt;
Begin
  If Docs[Cur].ReadOnly Then
  Begin
    If Docs[Cur].CY < Docs[Cur].N - 1 Then Inc(Docs[Cur].CY);
    Docs[Cur].CX := 0;
    Exit;
  End;
  If HasSelection Then
  Begin
    UndoGroup;
    DeleteSel;
  End;
  SelNone;
  UndoGroup;
  Y := Docs[Cur].CY;
  S := DocLine(Cur, Y);
  Ind := 0;
  If AutoIndent And Not KBurst Then
  Begin
    Ind := LeadSpaces(S);
    If Ind < 0 Then Ind := MinL(Docs[Cur].CX, IndentFor(Y));
    If Ind > Docs[Cur].CX Then Ind := Docs[Cur].CX;
  End;
  If Not InsMode Then
  Begin
    { refrappe : Entree passe seulement a la ligne suivante }
    If Y = Docs[Cur].N - 1 Then DocInsLine(Cur, Y + 1, '');
    Docs[Cur].CY := Y + 1;
    Docs[Cur].CX := Ind;
    Exit;
  End;
  If Docs[Cur].CX >= Length(S) Then
  Begin
    A := RTrim(S); B := '';
  End
  Else
  Begin
    A := RTrim(Copy(S, 1, Docs[Cur].CX));
    B := Copy(S, Docs[Cur].CX + 1, 255);
    If Ind > 0 Then
      While (B <> '') And (B[1] = ' ') Do Delete(B, 1, 1);
  End;
  If A <> S Then DocSetLine(Cur, Y, A);
  If B <> '' Then B := Spaces(Ind) + B;
  DocInsLine(Cur, Y + 1, B);
  Docs[Cur].CY := Y + 1;
  Docs[Cur].CX := Ind;
  UndoGroup;
End;

Procedure EdBackspace;
Var S, P : String; X, Y, Ind : LongInt;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  If HasSelection Then
  Begin
    UndoGroup;
    DeleteSel;
    Exit;
  End;
  SelNone;
  Y := Docs[Cur].CY; X := Docs[Cur].CX;
  S := DocLine(Cur, Y);
  If X > 0 Then
  Begin
    If (ULastLine <> Y) Or (ULastDoc <> Cur) Then UndoGroup;
    ULastLine := Y; ULastDoc := Cur;
    If X > Length(S) Then
    Begin
      Dec(Docs[Cur].CX);
      Exit;
    End;
    { dans le retrait : revenir au retrait precedent }
    If AutoIndent And (LeadSpaces(S) = X) And (X > 0) Then
    Begin
      Ind := 0;
      If Y > 0 Then
      Begin
        Ind := IndentFor(Y - 1);
        While (Ind >= X) And (Ind > 0) Do Ind := MaxL(0, Ind - 2);
      End;
      If Ind >= X Then Ind := X - 1;
      Delete(S, Ind + 1, X - Ind);
      DocSetLine(Cur, Y, S);
      Docs[Cur].CX := Ind;
      Exit;
    End;
    If InsMode Then Delete(S, X, 1) Else S[X] := ' ';
    DocSetLine(Cur, Y, S);
    Dec(Docs[Cur].CX);
  End
  Else If Y > 0 Then
  Begin
    UndoGroup;
    P := DocLine(Cur, Y - 1);
    X := Length(P);
    If Length(P) + Length(S) > 255 Then Exit;
    DocSetLine(Cur, Y - 1, P + S);
    DocDelLine(Cur, Y);
    Docs[Cur].CY := Y - 1; Docs[Cur].CX := X;
    UndoGroup;
  End;
End;

Procedure EdDelete;
Var S, NS : String; X, Y : LongInt;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  If HasSelection Then
  Begin
    UndoGroup;
    DeleteSel;
    Exit;
  End;
  SelNone;
  Y := Docs[Cur].CY; X := Docs[Cur].CX;
  S := DocLine(Cur, Y);
  If X < Length(S) Then
  Begin
    If (ULastLine <> Y) Or (ULastDoc <> Cur) Then UndoGroup;
    ULastLine := Y; ULastDoc := Cur;
    Delete(S, X + 1, 1);
    DocSetLine(Cur, Y, S);
  End
  Else If Y < Docs[Cur].N - 1 Then
  Begin
    UndoGroup;
    While Length(S) < X Do S := S + ' ';
    NS := DocLine(Cur, Y + 1);
    If Length(S) + Length(NS) > 255 Then Exit;
    DocSetLine(Cur, Y, S + NS);
    DocDelLine(Cur, Y + 1);
    UndoGroup;
  End;
End;

Procedure EdDelLine;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  UndoGroup;
  SelNone;
  { la ligne supprimee va dans le presse-papiers (comme Ctrl+Y) }
  ClipSize := 0;
  ClipAddStr(DocLine(Cur, Docs[Cur].CY));
  ClipAddStr(#13#10);
  ClipToSystem;
  If Docs[Cur].N = 1 Then DocSetLine(Cur, 0, '') Else DocDelLine(Cur, Docs[Cur].CY);
  Docs[Cur].CX := 0;
  UndoGroup;
End;

Procedure EdDelEol;
Var S : String;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  UndoGroup;
  S := DocLine(Cur, Docs[Cur].CY);
  If Docs[Cur].CX < Length(S) Then DocSetLine(Cur, Docs[Cur].CY, Copy(S, 1, Docs[Cur].CX));
  UndoGroup;
End;

Procedure EdDelWord;
Var S : String; X, E : LongInt;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  S := DocLine(Cur, Docs[Cur].CY);
  X := Docs[Cur].CX;
  If X >= Length(S) Then
  Begin
    EdDelete;
    Exit;
  End;
  UndoGroup;
  E := X + 1;
  If IsIdCh(S[E]) Then
    While (E <= Length(S)) And IsIdCh(S[E]) Do Inc(E)
  Else If S[E] <> ' ' Then Inc(E);
  While (E <= Length(S)) And (S[E] = ' ') Do Inc(E);
  Delete(S, X + 1, E - X - 1);
  DocSetLine(Cur, Docs[Cur].CY, S);
  UndoGroup;
End;

Procedure EdInsLineBelow;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  UndoGroup;
  DocInsLine(Cur, Docs[Cur].CY + 1, '');
  UndoGroup;
End;

Procedure EdTab(Back : Boolean);
Var Y1, X1, Y2, X2, I, N : LongInt; S : String;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  If HasSelection Then
  Begin
    { retrait (Tab) ou desindentation (Maj+Tab) des lignes du bloc }
    Dummy := Ord(SelRange(Cur, Y1, X1, Y2, X2));
    If (X2 = 0) And (Y2 > Y1) Then Dec(Y2);
    UndoGroup;
    For I := Y1 To Y2 Do
    Begin
      S := DocLine(Cur, I);
      If S = '' Then Continue;
      If Back Then
      Begin
        N := 0;
        While (N < TabSize) And (N < Length(S)) And (S[N + 1] = ' ') Do Inc(N);
        If N > 0 Then DocSetLine(Cur, I, Copy(S, N + 1, 255));
      End
      Else If Length(S) + TabSize <= 255 Then DocSetLine(Cur, I, Spaces(TabSize) + S);
    End;
    UndoGroup;
    Exit;
  End;
  If Back Then
  Begin
    N := ((Docs[Cur].CX - 1) Div TabSize) * TabSize;
    If N < 0 Then N := 0;
    Docs[Cur].CX := N;
    Exit;
  End;
  N := TabSize - (Docs[Cur].CX Mod TabSize);
  If InsMode Then
  Begin
    S := DocLine(Cur, Docs[Cur].CY);
    If Docs[Cur].CX < Length(S) Then
    Begin
      UndoGroup;
      While N > 0 Do
      Begin
        TypeChar(' ');
        Dec(N);
      End;
      UndoGroup;
      Exit;
    End;
  End;
  Docs[Cur].CX := Docs[Cur].CX + N;
End;

{ ---- deplacements ---- }

Procedure WordLeft;
Var S : String; X, Y : LongInt;
Begin
  Y := Docs[Cur].CY; X := Docs[Cur].CX;
  S := DocLine(Cur, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Docs[Cur].CY := Y - 1;
      Docs[Cur].CX := Length(DocLine(Cur, Y - 1));
    End;
    Exit;
  End;
  While (X > 0) And Not IsIdCh(S[X]) Do Dec(X);
  While (X > 0) And IsIdCh(S[X]) Do Dec(X);
  Docs[Cur].CX := X;
End;

Procedure WordRight;
Var S : String; X, Y : LongInt;
Begin
  Y := Docs[Cur].CY; X := Docs[Cur].CX;
  S := DocLine(Cur, Y);
  If X >= Length(S) Then
  Begin
    If Y < Docs[Cur].N - 1 Then
    Begin
      Docs[Cur].CY := Y + 1;
      S := DocLine(Cur, Y + 1);
      X := 0;
      While (X < Length(S)) And (S[X + 1] = ' ') Do Inc(X);
      Docs[Cur].CX := X;
    End;
    Exit;
  End;
  While (X < Length(S)) And IsIdCh(S[X + 1]) Do Inc(X);
  While (X < Length(S)) And Not IsIdCh(S[X + 1]) Do Inc(X);
  Docs[Cur].CX := X;
End;

Function WordAtCursor : String;
Var S : String; X, A, B : LongInt;
Begin
  WordAtCursor := '';
  If (Cur = 0) Or (ActPane <> 0) Then Exit;
  S := DocLine(Cur, Docs[Cur].CY);
  X := Docs[Cur].CX + 1;
  If (X > Length(S)) Or Not IsIdCh(S[X]) Then
  Begin
    If (X > 1) And (X - 1 <= Length(S)) And IsIdCh(S[X - 1]) Then Dec(X) Else Exit;
  End;
  A := X; B := X;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  WordAtCursor := Copy(S, A, B - A + 1);
End;

Procedure SelectWord;
Var S : String; X, A, B : LongInt;
Begin
  S := DocLine(Cur, Docs[Cur].CY);
  X := Docs[Cur].CX + 1;
  If (X > Length(S)) Or Not IsIdCh(S[X]) Then Exit;
  A := X; B := X;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Docs[Cur].SelOn := True;
  Docs[Cur].SY := Docs[Cur].CY; Docs[Cur].SX := A - 1;
  Docs[Cur].CX := B;
End;

Procedure SelectAll;
Begin
  Docs[Cur].SelOn := True;
  Docs[Cur].SY := 0; Docs[Cur].SX := 0;
  Docs[Cur].CY := Docs[Cur].N - 1;
  Docs[Cur].CX := Length(DocLine(Cur, Docs[Cur].N - 1));
End;

{ touche de deplacement ; vrai si elle en est une }
Function MoveKey(K : LongInt) : Boolean;
Var R, S : LongInt; L : String;
Begin
  MoveKey := True;
  R := EdRows;
  Case K Of
    kLeft : If Docs[Cur].CX > 0 Then Dec(Docs[Cur].CX);
    kRight : If Docs[Cur].CX < 254 Then Inc(Docs[Cur].CX);
    kUp : If Docs[Cur].CY > 0 Then Dec(Docs[Cur].CY);
    kDown : If Docs[Cur].CY < Docs[Cur].N - 1 Then Inc(Docs[Cur].CY);
    kHome :
      Begin
        L := DocLine(Cur, Docs[Cur].CY);
        S := LeadSpaces(L);
        If (S > 0) And (Docs[Cur].CX <> S) Then Docs[Cur].CX := S Else Docs[Cur].CX := 0;
      End;
    kEnd : Docs[Cur].CX := Length(DocLine(Cur, Docs[Cur].CY));
    kPgUp :
      Begin
        Docs[Cur].CY := Docs[Cur].CY - R + 1;
        Docs[Cur].TopY := Docs[Cur].TopY - R + 1;
        If Docs[Cur].TopY < 0 Then Docs[Cur].TopY := 0;
        If Docs[Cur].CY < 0 Then Docs[Cur].CY := 0;
      End;
    kPgDn :
      Begin
        Docs[Cur].CY := Docs[Cur].CY + R - 1;
        If Docs[Cur].CY >= Docs[Cur].N Then Docs[Cur].CY := Docs[Cur].N - 1;
        If Docs[Cur].TopY + R - 1 < Docs[Cur].N - 1 Then Docs[Cur].TopY := Docs[Cur].TopY + R - 1;
      End;
    kCtrlHome :
      Begin
        Docs[Cur].CY := 0; Docs[Cur].CX := 0;
      End;
    kCtrlEnd :
      Begin
        Docs[Cur].CY := Docs[Cur].N - 1;
        Docs[Cur].CX := Length(DocLine(Cur, Docs[Cur].CY));
      End;
    kCtrlLeft : WordLeft;
    kCtrlRight : WordRight;
    kCtrlUp :
      Begin
        If Docs[Cur].TopY > 0 Then Dec(Docs[Cur].TopY);
        If Docs[Cur].CY >= Docs[Cur].TopY + R Then Docs[Cur].CY := Docs[Cur].TopY + R - 1;
      End;
    kCtrlDown :
      Begin
        If Docs[Cur].TopY < Docs[Cur].N - 1 Then Inc(Docs[Cur].TopY);
        If Docs[Cur].CY < Docs[Cur].TopY Then Docs[Cur].CY := Docs[Cur].TopY;
      End;
    kCtrlPgUp :
      Begin
        Docs[Cur].CX := MaxL(0, Docs[Cur].CX - EdCols);
        Docs[Cur].LeftX := MaxL(0, Docs[Cur].LeftX - EdCols);
      End;
    kCtrlPgDn :
      Begin
        Docs[Cur].CX := MinL(254, Docs[Cur].CX + EdCols);
        Docs[Cur].LeftX := MinL(254 - EdCols, Docs[Cur].LeftX + EdCols);
      End;
  Else
    MoveKey := False;
  End;
End;

{ touche WordStar (Ctrl+lettre) -> touche de deplacement equivalente }
Function WordStar(K : LongInt) : LongInt;
Begin
  Case K Of
    19 : WordStar := kLeft;      { Ctrl+S }
    4 : WordStar := kRight;      { Ctrl+D }
    5 : WordStar := kUp;         { Ctrl+E }
    24 : WordStar := kDown;      { Ctrl+X }
    1 : WordStar := kCtrlLeft;   { Ctrl+A }
    6 : WordStar := kCtrlRight;  { Ctrl+F }
    18 : WordStar := kPgUp;      { Ctrl+R }
    3 : WordStar := kPgDn;       { Ctrl+C }
    23 : WordStar := kCtrlUp;    { Ctrl+W }
    26 : WordStar := kCtrlDown;  { Ctrl+Z }
  Else
    WordStar := 0;
  End;
End;

{ ==================================================================== }
{ Partie 11 - Fichiers : Ouvrir, Enregistrer, Imprimer, Invite         }
{ ==================================================================== }

Var
  ExeDir, WorkDir, IniName : String;
  SrcDir : String;               { repertoire des sources (Options -> Repertoires) }
  OutDir : String;               { repertoire des .EXE ('' : celui du source) }
  CompPath : String;             { chemin de OS2PC.EXE }
  RunArgs : String;              { arguments du programme (Options -> Arguments) }

{ liste des fichiers et des repertoires de la boite Ouvrir }
Procedure FillFileLists(Mask : String; ShowFiles : Boolean);
Var Sr : SearchRec; Disk, Map, I : LongInt; NDirs : LongInt;
Begin
  ListClear(0); ListClear(1);
  If ShowFiles Then
  Begin
    FindFirst(Mask, AnyFile - Directory - VolumeID, Sr);
    While DosError = 0 Do
    Begin
      If (Sr.Attr And Directory) = 0 Then ListAdd(0, UpStr(Sr.Name));
      FindNext(Sr);
    End;
    ListSort(0, 0);
  End;
  If Length(CurDir) > 3 Then ListAdd(1, '..');
  FindFirst('*.*', AnyFile, Sr);
  While DosError = 0 Do
  Begin
    If ((Sr.Attr And Directory) <> 0) And (Sr.Name <> '.') And (Sr.Name <> '..') Then ListAdd(1, UpStr(Sr.Name));
    FindNext(Sr);
  End;
  If (LCount[1] > 0) And (ListItem(1, 0) = '..') Then ListSort(1, 1) Else ListSort(1, 0);
  NDirs := LCount[1];
  Disk := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Disk), LongInt(@Map));
  If Map = 0 Then Map := 4;
  For I := 0 To 25 Do
    If (Map And (1 Shl I)) <> 0 Then ListAdd(1, '[-' + Chr(65 + I) + '-]');
  If NDirs = 0 Then ;
End;

Function HasWild(S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

{ boite Ouvrir / Enregistrer sous / Fusionner ; Fn recoit le chemin complet }
Function FileDlg(Title, Mask : String; Var Fn : String; SaveMode : Boolean) : Boolean;
Var EName, LFiles, LDirs, LDir, R, I, BOk : LongInt; S, D : String; Done : Boolean;
Begin
  FileDlg := False;
  If Mask = '' Then Mask := '*.PAS';
  Done := False;
  If SaveMode Then S := Fn Else S := Mask;
  Repeat
    DlgInit(66, 21, Title);
    DlgHelp := 'DLGFICHIER';
    Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Nom du fichier :');
    EName := DlgAdd(ctEdit, 21, 2, 40, 1, 10, S);
    LDir := DlgAdd(ctLabel, 3, 4, 0, 1, 0, ShortPath(CurDir, 60));
    Dummy := DlgAdd(ctLabel, 3, 5, 0, 1, 0, '~Fichiers :');
    LFiles := DlgAdd(ctList, 2, 6, 44, 12, 11, '');
    CList[LFiles] := 0; LCols[0] := 3; LColW[0] := 14; LNotify[0] := True;
    Dummy := DlgAdd(ctLabel, 48, 5, 0, 1, 0, '~R'#130'pertoires :');
    LDirs := DlgAdd(ctList, 48, 6, 16, 12, 12, '');
    CList[LDirs] := 1; LCols[1] := 1; LColW[1] := 14;
    BOk := DlgAdd(ctButton, 14, 19, 0, 1, idOk, '  OK  ');
    CDef[BOk] := True;
    Dummy := DlgAdd(ctButton, 27, 19, 0, 1, idCancel, 'Annuler');
    Dummy := DlgAdd(ctButton, 41, 19, 0, 1, idHelp, ' ~Aide ');
    FillFileLists(Mask, True);
    SetFocus(EName);
    Repeat
      CText[LDir] := ShortPath(CurDir, 60);
      R := RunDlg;
      S := Trim(CText[EName]);
      If R = -100 - LFiles Then
      Begin
        { selection dans la liste : le nom passe dans le champ }
        If LCount[0] > 0 Then CText[EName] := ListItem(0, LSel[0]);
        DFocus := LFiles;
        Continue;
      End;
      If R = idHelp Then
      Begin
        ShowHelpTopic(DlgHelp);
        Continue;
      End;
      If R = 0 Then
      Begin
        ListClear(0); ListClear(1);
        Exit;
      End;
      If R = -LFiles Then
      Begin
        If LCount[0] = 0 Then Continue;
        S := ListItem(0, LSel[0]);
        R := idOk;
      End
      Else If R = -LDirs Then
      Begin
        D := ListItem(1, LSel[1]);
        If (Length(D) = 5) And (D[1] = '[') Then GoDir(D[3] + ':')
        Else GoDir(D);
        FillFileLists(Mask, True);
        CText[EName] := Mask;
        EPos := Length(Mask);
        Continue;
      End;
      If R = idOk Then
      Begin
        If S = '' Then Continue;
        If HasWild(S) Then
        Begin
          { nouveau filtre (avec un repertoire eventuel) }
          D := DirOf(S);
          If D <> '' Then GoDir(D);
          Mask := NameOf(S);
          FillFileLists(Mask, True);
          CText[EName] := Mask;
          Continue;
        End;
        If DirExists(S) And Not FileExists(S) Then
        Begin
          GoDir(S);
          FillFileLists(Mask, True);
          CText[EName] := Mask;
          Continue;
        End;
        If ExtOf(S) = '' Then
          If (S[Length(S)] <> '.') Then S := S + '.PAS';
        Fn := FullName(S);
        Done := True;
        Break;
      End;
    Until False;
  Until Done;
  ListClear(0); ListClear(1);
  FileDlg := True;
End;

Function FindDoc(Fn : String) : LongInt;
Var I : LongInt;
Begin
  FindDoc := 0;
  Fn := UpStr(Fn);
  For I := 1 To MaxDocs Do
    If Docs[I].Used And (UpStr(Docs[I].Name) = Fn) Then FindDoc := I;
End;

Procedure ActivateDoc(D : LongInt);
Begin
  If (D < 1) Or (D > MaxDocs) Or Not Docs[D].Used Then Exit;
  Cur := D;
  ActPane := 0;
  Layout;
  EnsureVisible;
End;

{ ouvrir un fichier (ou activer sa fenetre) ; un nouveau fichier est cree vide }
Function OpenFile(Fn : String; Quiet : Boolean) : Boolean;
Var D : LongInt;
Begin
  OpenFile := False;
  Fn := FullName(Fn);
  D := FindDoc(Fn);
  If D > 0 Then
  Begin
    ActivateDoc(D);
    OpenFile := True;
    Exit;
  End;
  { la fenetre active vide et sans nom est remplacee }
  If (Cur > 0) And (Docs[Cur].Name = '') And Not Docs[Cur].Modified And (Docs[Cur].N <= 1) And (DocLine(Cur, 0) = '') Then
    CloseDocData(Cur);
  D := NewDoc;
  If D = 0 Then
  Begin
    If Not Quiet Then Info('Ouvrir', 'Trop de fen'#136'tres ouvertes (' + IStr(MaxDocs) + ' au plus).');
    Exit;
  End;
  If FileExists(Fn) Then
  Begin
    If Not DocLoad(D, Fn) Then
    Begin
      CloseDocData(D);
      If Not Quiet Then Info('Ouvrir', 'Impossible de lire ' + Fn + '.');
      Exit;
    End;
  End
  Else
  Begin
    Docs[D].Name := Fn;
    If Not Quiet Then
      If MsgBox('Ouvrir', 'Le fichier ' + NameOf(Fn) + ' n''existe pas.|Cr'#130'er un nouveau fichier ?', '~Oui|~Non') <> 1 Then
      Begin
        CloseDocData(D);
        Exit;
      End;
  End;
  ActivateDoc(D);
  OpenFile := True;
End;

Function SaveDocAs(D : LongInt) : Boolean; Forward;

Function SaveDoc(D : LongInt) : Boolean;
Begin
  SaveDoc := False;
  If (D < 1) Or Not Docs[D].Used Then Exit;
  If Docs[D].Name = '' Then
  Begin
    SaveDoc := SaveDocAs(D);
    Exit;
  End;
  If DocWrite(D, Docs[D].Name) Then
  Begin
    Docs[D].Modified := False;
    Docs[D].FTime := FileTime(Docs[D].Name);
    SaveDoc := True;
  End
  Else
  Begin
    If MsgBox('Enregistrer', 'Impossible d'''#130'crire ' + Docs[D].Name + '.|Enregistrer sous un autre nom ?', '~Oui|~Non') = 1 Then
      SaveDoc := SaveDocAs(D);
  End;
End;

Function SaveDocAs(D : LongInt) : Boolean;
Var Fn : String; Old : String;
Begin
  SaveDocAs := False;
  If Docs[D].Name = '' Then Fn := 'SANSNOM.PAS' Else Fn := NameOf(Docs[D].Name);
  Old := CurDir;
  If Docs[D].Name <> '' Then GoDir(DirOf(Docs[D].Name));
  If Not FileDlg('Enregistrer sous', '*.PAS', Fn, True) Then
  Begin
    GoDir(Old);
    Exit;
  End;
  If (FindDoc(Fn) > 0) And (FindDoc(Fn) <> D) Then
  Begin
    Info('Enregistrer sous', 'Ce fichier est d'#130'j'#133' ouvert dans une autre fen'#136'tre.');
    Exit;
  End;
  If FileExists(Fn) And (UpStr(Fn) <> UpStr(Docs[D].Name)) Then
    If MsgBox('Enregistrer sous', Fn + ' existe d'#130'j'#133'.|Le remplacer ?', '~Oui|~Non') <> 1 Then Exit;
  Old := Docs[D].Name;
  Docs[D].Name := Fn;
  If DocWrite(D, Fn) Then
  Begin
    Docs[D].Modified := False;
    Docs[D].FTime := FileTime(Fn);
    SaveDocAs := True;
  End
  Else
  Begin
    Docs[D].Name := Old;
    Info('Enregistrer sous', 'Impossible d'''#130'crire ' + Fn + '.');
  End;
End;

{ demander s'il faut enregistrer un document modifie ; faux = Annuler }
Function AskSave(D : LongInt) : Boolean;
Var R : LongInt; N : String;
Begin
  AskSave := True;
  If Not Docs[D].Modified Then Exit;
  If Docs[D].Name = '' Then N := 'SANSNOM.PAS' Else N := NameOf(Docs[D].Name);
  Cur := D; ActPane := 0; Layout;
  R := Confirm(ProgName, 'Le fichier ' + N + ' a '#130't'#130' modifi'#130'.|Voulez-vous l''enregistrer ?');
  If R = 0 Then AskSave := False
  Else If R = 1 Then AskSave := SaveDoc(D);
End;

Procedure CloseDoc(D : LongInt);
Var I : LongInt;
Begin
  If (D < 1) Or Not Docs[D].Used Then Exit;
  If Not AskSave(D) Then Exit;
  For I := BpCount DownTo 1 Do
    If BpDoc[I] = D Then
    Begin
      BpDoc[I] := BpDoc[BpCount]; BpLine[I] := BpLine[BpCount];
      Dec(BpCount);
    End;
  If DbgDoc = D Then DbgDoc := 0;
  If ErrDoc = D Then ErrCount := 0;
  CloseDocData(D);
  Cur := 0;
  For I := MaxDocs DownTo 1 Do
    If Docs[I].Used Then Cur := I;
  Layout;
End;

Procedure NextWindow;
Var I, D : LongInt;
Begin
  { editeurs, puis l'aide }
  If (ActPane = 0) And (HelpVis > 0) And (Cur > 0) Then
  Begin
    D := 0;
    For I := Cur + 1 To MaxDocs Do
      If (D = 0) And Docs[I].Used Then D := I;
    If D > 0 Then
    Begin
      ActivateDoc(D);
      Exit;
    End;
    ActPane := 1;
    Exit;
  End;
  If ActPane = 1 Then
  Begin
    D := 0;
    For I := 1 To MaxDocs Do
      If (D = 0) And Docs[I].Used Then D := I;
    If D > 0 Then ActivateDoc(D);
    Exit;
  End;
  If Cur = 0 Then Exit;
  D := 0;
  For I := Cur + 1 To MaxDocs Do
    If (D = 0) And Docs[I].Used Then D := I;
  If D = 0 Then
    For I := 1 To Cur Do
      If (D = 0) And Docs[I].Used Then D := I;
  If D > 0 Then ActivateDoc(D);
End;

{ Affichage -> Source... : liste des fenetres ouvertes et des fichiers recents }
Procedure ViewSource;
Var I, L, R, B : LongInt; Map : Array[0..MaxDocs] Of LongInt; Fn : String;
Begin
  DlgInit(60, 18, 'Source');
  DlgHelp := 'DLGSOURCE';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Fen'#136'tres ouvertes :');
  L := DlgAdd(ctList, 2, 3, 56, 11, 11, '');
  CList[L] := 0; LCols[0] := 1; LColW[0] := 54;
  ListClear(0);
  For I := 1 To MaxDocs Do
    If Docs[I].Used Then
    Begin
      Map[LCount[0]] := I;
      If Docs[I].Name = '' Then Fn := 'SANSNOM.PAS' Else Fn := Docs[I].Name;
      If Docs[I].Modified Then Fn := Fn + ' *';
      ListAdd(0, '[' + IStr(Docs[I].Num) + '] ' + Fn);
      If I = Cur Then LSel[0] := LCount[0] - 1;
    End;
  B := DlgAdd(ctButton, 8, 15, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 20, 15, 0, 1, 4, '~Ouvrir...');
  Dummy := DlgAdd(ctButton, 35, 15, 0, 1, idCancel, 'Annuler');
  SetFocus(L);
  R := RunDlg;
  If ((R = idOk) Or (R = -L)) And (LCount[0] > 0) Then ActivateDoc(Map[LSel[0]])
  Else If R = 4 Then
  Begin
    ListClear(0);
    Fn := '';
    If FileDlg('Ouvrir', '*.PAS', Fn, False) Then Dummy := Ord(OpenFile(Fn, False));
  End
  Else If R = idHelp Then ShowHelpTopic(DlgHelp);
  ListClear(0);
End;

Procedure CmdNew;
Var D : LongInt;
Begin
  D := NewDoc;
  If D = 0 Then
  Begin
    Info('Nouveau', 'Trop de fen'#136'tres ouvertes.');
    Exit;
  End;
  ActivateDoc(D);
End;

Procedure CmdOpen;
Var Fn : String;
Begin
  Fn := '';
  If FileDlg('Ouvrir', '*.PAS', Fn, False) Then Dummy := Ord(OpenFile(Fn, False));
End;

Procedure CmdMerge;
Var Fn : String; T, Y : LongInt;
Begin
  If Cur = 0 Then Exit;
  Fn := '';
  If Not FileDlg('Fusionner', '*.PAS', Fn, False) Then Exit;
  T := NewDoc;
  If T = 0 Then Exit;
  If DocLoad(T, Fn) Then
  Begin
    UndoGroup;
    SelNone;
    Docs[Cur].CX := 0;
    For Y := 0 To Docs[T].N - 1 Do DocInsLine(Cur, Docs[Cur].CY + Y, DocLine(T, Y));
    UndoGroup;
  End
  Else Info('Fusionner', 'Impossible de lire ' + Fn + '.');
  CloseDocData(T);
End;

Procedure CmdSaveAll;
Var I : LongInt;
Begin
  For I := 1 To MaxDocs Do
    If Docs[I].Used And Docs[I].Modified Then Dummy := Ord(SaveDoc(I));
End;

{ Fichier -> Imprimer : vers l'imprimante (PRN), sinon dans QP.PRN }
Procedure CmdPrint;
Var R, Ck, Y1, X1, Y2, X2, I, Rb1 : LongInt; F : Text; Dest, S : String; Sel : Boolean;
Begin
  If Cur = 0 Then Exit;
  DlgInit(48, 12, 'Imprimer');
  DlgHelp := 'DLGIMPRIMER';
  Rb1 := DlgAdd(ctRadio, 4, 2, 0, 1, 10, '~Texte s'#130'lectionn'#130);
  CGroup[Rb1] := 1;
  CEn[Rb1] := HasSelection;
  I := DlgAdd(ctRadio, 4, 3, 0, 1, 11, '~Fen'#136'tre active');
  CGroup[I] := 1;
  If HasSelection Then CVal[Rb1] := 1 Else CVal[I] := 1;
  Ck := DlgAdd(ctCheck, 4, 5, 0, 1, 12, 'Dans le ~fichier QP.PRN (sinon PRN)');
  R := DlgAdd(ctButton, 8, 9, 0, 1, idOk, '  OK  ');
  CDef[R] := True;
  Dummy := DlgAdd(ctButton, 20, 9, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 33, 9, 0, 1, idHelp, ' ~Aide ');
  SetFocus(R);
  R := RunDlg;
  If R = idHelp Then
  Begin
    ShowHelpTopic(DlgHelp);
    Exit;
  End;
  If R <> idOk Then Exit;
  Sel := (CVal[Rb1] <> 0) And SelRange(Cur, Y1, X1, Y2, X2);
  If Not Sel Then
  Begin
    Y1 := 0; Y2 := Docs[Cur].N - 1;
  End;
  Dest := 'PRN';
  If CVal[Ck] <> 0 Then Dest := AddSlash(WorkDir) + 'QP.PRN';
  Assign(F, Dest);
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    Dest := AddSlash(WorkDir) + 'QP.PRN';
    Assign(F, Dest);
    Rewrite(F);
    If IOResult <> 0 Then
    Begin
      Info('Imprimer', 'Impossible d''ouvrir l''imprimante ni ' + Dest + '.');
      Exit;
    End;
  End;
  For I := Y1 To Y2 Do
  Begin
    S := DocLine(Cur, I);
    WriteLn(F, S);
  End;
  Write(F, #12);
  Close(F);
  If IOResult <> 0 Then Info('Imprimer', 'Erreur d'''#130'criture (' + Dest + ').')
  Else StatusMsg := IStr(Y2 - Y1 + 1) + ' lignes envoy'#130'es vers ' + Dest + '.';
End;

{ ==================================================================== }
{ Partie 12 - Options : dialogues et fichier QP.INI                    }
{ ==================================================================== }

Var
  OptR, OptS, OptI, OptV, OptB, OptX, OptDebug, OptWarn, OptLx, OptSmart : Boolean;
  OptDefines : String;
  ColNames : Array[0..5] Of String[24];

Const
  ColorName : Array[0..15] Of String[14] = (
    'Noir', 'Bleu', 'Vert', 'Cyan', 'Rouge', 'Magenta', 'Brun', 'Gris clair',
    'Gris fonc'#130, 'Bleu clair', 'Vert clair', 'Cyan clair', 'Rouge clair',
    'Magenta clair', 'Jaune', 'Blanc');

{ ligne N=1 ou N=0 de QP.INI. (Une procedure locale qui ecrivait dans le
  fichier F de SaveIni n'ecrivait rien : les cases a cocher n'etaient pas
  gardees ; d'ou ces deux fonctions sans acces aux variables locales.) }
Function IniB(N : String; V : Boolean) : String;
Begin
  If V Then IniB := N + '=1' Else IniB := N + '=0';
End;

{ nombre suivant d'une liste N1,N2,... (couleur de 0 a 15) }
Function IniNum(Var V : String) : LongInt;
Var Q : LongInt;
Begin
  Q := Pos(',', V);
  If Q = 0 Then Q := Length(V) + 1;
  IniNum := SVal(Copy(V, 1, Q - 1), 7) And 15;
  Delete(V, 1, Q);
End;

Procedure SaveIni;
Var F : Text;
Begin
  Assign(F, IniName);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; Zero QuickPascal - configuration');
  WriteLn(F, IniB('Coloration', SynColor)); WriteLn(F, IniB('Barres', ScrollBars)); WriteLn(F, IniB('Retrait', AutoIndent));
  WriteLn(F, IniB('Bip', BeepOn)); WriteLn(F, IniB('Enregistrer', AutoSave)); WriteLn(F, IniB('Insertion', InsMode));
  WriteLn(F, 'Tab=', TabSize);
  WriteLn(F, IniB('Agrandie', EdMax));
  WriteLn(F, 'Couleurs=', ColNormal, ',', ColRes, ',', ColStr, ',', ColCom, ',', ColNum, ',', ColDir);
  WriteLn(F, IniB('R', OptR)); WriteLn(F, IniB('S', OptS)); WriteLn(F, IniB('I', OptI)); WriteLn(F, IniB('V', OptV)); WriteLn(F, IniB('B', OptB)); WriteLn(F, IniB('X', OptX));
  WriteLn(F, IniB('Debogage', OptDebug)); WriteLn(F, IniB('Avertissements', OptWarn)); WriteLn(F, IniB('LX', OptLx));
  WriteLn(F, 'Symboles=', OptDefines);
  WriteLn(F, 'Sources=', SrcDir);
  WriteLn(F, 'Sorties=', OutDir);
  WriteLn(F, 'Compilateur=', CompPath);
  WriteLn(F, 'Arguments=', RunArgs);
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure LoadIni;
Var F : Text; S, K, V : String; P : LongInt;
Begin
  Assign(F, IniName);
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    K := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If K = 'COLORATION' Then SynColor := V = '1'
    Else If K = 'BARRES' Then ScrollBars := V = '1'
    Else If K = 'RETRAIT' Then AutoIndent := V = '1'
    Else If K = 'BIP' Then BeepOn := V = '1'
    Else If K = 'ENREGISTRER' Then AutoSave := V = '1'
    Else If K = 'INSERTION' Then InsMode := V = '1'
    Else If K = 'TAB' Then TabSize := MaxL(1, MinL(16, SVal(V, 4)))
    Else If K = 'AGRANDIE' Then EdMax := V = '1'
    Else If K = 'COULEURS' Then
    Begin
      ColNormal := IniNum(V); ColRes := IniNum(V); ColStr := IniNum(V);
      ColCom := IniNum(V); ColNum := IniNum(V); ColDir := IniNum(V);
    End
    Else If K = 'R' Then OptR := V = '1'
    Else If K = 'S' Then OptS := V = '1'
    Else If K = 'I' Then OptI := V = '1'
    Else If K = 'V' Then OptV := V = '1'
    Else If K = 'B' Then OptB := V = '1'
    Else If K = 'X' Then OptX := V = '1'
    Else If K = 'DEBOGAGE' Then OptDebug := V = '1'
    Else If K = 'AVERTISSEMENTS' Then OptWarn := V = '1'
    Else If K = 'LX' Then OptLx := V = '1'
    Else If K = 'SYMBOLES' Then OptDefines := V
    Else If K = 'SOURCES' Then SrcDir := V
    Else If K = 'SORTIES' Then OutDir := V
    Else If K = 'COMPILATEUR' Then
    Begin
      If V <> '' Then CompPath := V;
    End
    Else If K = 'ARGUMENTS' Then RunArgs := V;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure OptDisplay;
Var R, Ck1, Ck2, ET, LEl, LCol, B, Sel, I : LongInt; Cols : Array[0..5] Of LongInt;

  Procedure Sync;
  Begin
    LSel[1] := Cols[LSel[0]];
  End;

Begin
  Cols[0] := ColNormal; Cols[1] := ColRes; Cols[2] := ColStr; Cols[3] := ColCom; Cols[4] := ColNum; Cols[5] := ColDir;
  DlgInit(62, 19, 'Affichage');
  DlgHelp := 'DLGAFFICHAGE';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~El'#130'ment :');
  LEl := DlgAdd(ctList, 2, 3, 26, 8, 11, '');
  CList[LEl] := 0; LCols[0] := 1; LColW[0] := 24; LNotify[0] := True;
  Dummy := DlgAdd(ctLabel, 31, 2, 0, 1, 0, '~Couleur du texte :');
  LCol := DlgAdd(ctList, 30, 3, 30, 8, 12, '');
  CList[LCol] := 1; LCols[1] := 1; LColW[1] := 28; LNotify[1] := True;
  ListClear(0); ListClear(1);
  For I := 0 To 5 Do ListAdd(0, ColNames[I]);
  For I := 0 To 15 Do ListAdd(1, ColorName[I]);
  Ck1 := DlgAdd(ctCheck, 3, 12, 0, 1, 13, 'Coloration ~syntaxique');
  If SynColor Then CVal[Ck1] := 1;
  Ck2 := DlgAdd(ctCheck, 3, 13, 0, 1, 14, '~Barres de d'#130'filement');
  If ScrollBars Then CVal[Ck2] := 1;
  Dummy := DlgAdd(ctLabel, 34, 12, 0, 1, 0, '~Tabulations :');
  ET := DlgAdd(ctEdit, 48, 12, 4, 1, 15, IStr(TabSize));
  B := DlgAdd(ctButton, 12, 16, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 24, 16, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 37, 16, 0, 1, idHelp, ' ~Aide ');
  Sync;
  SetFocus(LEl);
  Repeat
    { apercu de la couleur }
    R := RunDlg;
    If R = -100 - LEl Then Sync
    Else If R = -100 - LCol Then Cols[LSel[0]] := LSel[1]
    Else If R = idHelp Then ShowHelpTopic(DlgHelp)
    Else If (R = -LEl) Or (R = -LCol) Then
    Begin
      Cols[LSel[0]] := LSel[1];
      R := idOk;
    End;
    If R = -100 - LCol Then
    Begin
      Sel := LCol;
      DFocus := Sel;
    End;
  Until (R = idOk) Or (R = 0) Or (R = idCancel);
  If R = idOk Then
  Begin
    { le fond de l'editeur est bleu : le bleu ne serait pas visible }
    For I := 0 To 5 Do If Cols[I] = 1 Then Cols[I] := 9;
    ColNormal := Cols[0]; ColRes := Cols[1]; ColStr := Cols[2]; ColCom := Cols[3]; ColNum := Cols[4]; ColDir := Cols[5];
    SynColor := CVal[Ck1] <> 0;
    ScrollBars := CVal[Ck2] <> 0;
    TabSize := MaxL(1, MinL(16, SVal(CText[ET], TabSize)));
    SaveIni;
  End;
  ListClear(0); ListClear(1);
End;

Procedure OptEnv;
Var R, C1, C2, C3, C4, B : LongInt;
Begin
  DlgInit(56, 12, 'Environnement');
  DlgHelp := 'DLGENV';
  C1 := DlgAdd(ctCheck, 4, 2, 0, 1, 10, '~Retrait automatique');
  If AutoIndent Then CVal[C1] := 1;
  C2 := DlgAdd(ctCheck, 4, 3, 0, 1, 11, 'Mode ~insertion au d'#130'marrage');
  If InsMode Then CVal[C2] := 1;
  C3 := DlgAdd(ctCheck, 4, 4, 0, 1, 12, '~Enregistrer avant de compiler');
  If AutoSave Then CVal[C3] := 1;
  C4 := DlgAdd(ctCheck, 4, 5, 0, 1, 13, '~Signal sonore');
  If BeepOn Then CVal[C4] := 1;
  B := DlgAdd(ctButton, 10, 9, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 22, 9, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 35, 9, 0, 1, idHelp, ' ~Aide ');
  R := RunDlg;
  If R = idHelp Then ShowHelpTopic(DlgHelp);
  If R <> idOk Then Exit;
  AutoIndent := CVal[C1] <> 0;
  InsMode := CVal[C2] <> 0;
  AutoSave := CVal[C3] <> 0;
  BeepOn := CVal[C4] <> 0;
  SaveIni;
End;

Procedure OptCompiler;
Var R, B, K : LongInt; C : Array[1..9] Of LongInt; ED, Ra1, Ra2 : LongInt;
Begin
  DlgInit(64, 20, 'Indicateurs du compilateur');
  DlgHelp := 'DLGCOMPIL';
  Dummy := DlgAdd(ctFrame, 2, 1, 29, 9, 0, 'V'#130'rifications');
  C[1] := DlgAdd(ctCheck, 4, 2, 0, 1, 10, '~Bornes ($R)');
  C[2] := DlgAdd(ctCheck, 4, 3, 0, 1, 11, '~Pile ($S)');
  C[3] := DlgAdd(ctCheck, 4, 4, 0, 1, 12, '~Entr'#130'es/sorties ($I)');
  C[4] := DlgAdd(ctCheck, 4, 5, 0, 1, 13, 'Cha'#140'nes ~var ($V)');
  C[5] := DlgAdd(ctCheck, 4, 6, 0, 1, 14, 'Eval. ~compl'#138'te ($B)');
  C[6] := DlgAdd(ctCheck, 4, 7, 0, 1, 15, 'Synta~xe '#130'tendue ($X)');
  Dummy := DlgAdd(ctFrame, 33, 1, 29, 9, 0, 'Code');
  C[7] := DlgAdd(ctCheck, 35, 2, 0, 1, 16, '~D'#130'bogage (pas '#133' pas)');
  C[8] := DlgAdd(ctCheck, 35, 3, 0, 1, 17, '~Avertissements (-w)');
  Ra1 := DlgAdd(ctRadio, 35, 5, 0, 1, 18, '~OS/2 PE (-COS2)');
  CGroup[Ra1] := 1;
  Ra2 := DlgAdd(ctRadio, 35, 6, 0, 1, 19, 'OS/2 ~LX (-COS2LX)');
  CGroup[Ra2] := 1;
  If OptLx Then CVal[Ra2] := 1 Else CVal[Ra1] := 1;
  If OptR Then CVal[C[1]] := 1;
  If OptS Then CVal[C[2]] := 1;
  If OptI Then CVal[C[3]] := 1;
  If OptV Then CVal[C[4]] := 1;
  If OptB Then CVal[C[5]] := 1;
  If OptX Then CVal[C[6]] := 1;
  If OptDebug Then CVal[C[7]] := 1;
  If OptWarn Then CVal[C[8]] := 1;
  Dummy := DlgAdd(ctLabel, 3, 11, 0, 1, 0, '~Symboles conditionnels (s'#130'par'#130's par ;) :');
  ED := DlgAdd(ctEdit, 3, 12, 56, 1, 20, OptDefines);
  Dummy := DlgAdd(ctLabel, 3, 14, 0, 1, 0, 'Le compilateur est toujours appel'#130' avec --quickpascal.');
  B := DlgAdd(ctButton, 14, 17, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 26, 17, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 39, 17, 0, 1, idHelp, ' ~Aide ');
  SetFocus(C[1]);
  R := RunDlg;
  If R = idHelp Then ShowHelpTopic(DlgHelp);
  If R <> idOk Then Exit;
  OptR := CVal[C[1]] <> 0; OptS := CVal[C[2]] <> 0; OptI := CVal[C[3]] <> 0;
  OptV := CVal[C[4]] <> 0; OptB := CVal[C[5]] <> 0; OptX := CVal[C[6]] <> 0;
  OptDebug := CVal[C[7]] <> 0; OptWarn := CVal[C[8]] <> 0;
  OptLx := CVal[Ra2] <> 0;
  OptDefines := Trim(CText[ED]);
  K := 0;
  SaveIni;
End;

Procedure OptDirs;
Var R, E1, E2, E3, B : LongInt;
Begin
  DlgInit(66, 14, 'R'#130'pertoires');
  DlgHelp := 'DLGREP';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, 'R'#130'pertoire des ~sources :');
  E1 := DlgAdd(ctEdit, 3, 3, 58, 1, 10, SrcDir);
  Dummy := DlgAdd(ctLabel, 3, 5, 0, 1, 0, 'R'#130'pertoire des ~ex'#130'cutables (vide : celui du source) :');
  E2 := DlgAdd(ctEdit, 3, 6, 58, 1, 11, OutDir);
  Dummy := DlgAdd(ctLabel, 3, 8, 0, 1, 0, '~Compilateur :');
  E3 := DlgAdd(ctEdit, 3, 9, 58, 1, 12, CompPath);
  B := DlgAdd(ctButton, 15, 11, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 27, 11, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 40, 11, 0, 1, idHelp, ' ~Aide ');
  R := RunDlg;
  If R = idHelp Then ShowHelpTopic(DlgHelp);
  If R <> idOk Then Exit;
  SrcDir := UpStr(Trim(CText[E1]));
  OutDir := UpStr(Trim(CText[E2]));
  If Trim(CText[E3]) <> '' Then CompPath := UpStr(Trim(CText[E3]));
  If (SrcDir <> '') And DirExists(SrcDir) Then GoDir(SrcDir);
  SaveIni;
End;

Procedure OptArgs;
Var S : String;
Begin
  S := RunArgs;
  If AskStr('Arguments du programme', '~Ligne de commande du programme :', S, 56) Then
  Begin
    RunArgs := S;
    SaveIni;
  End;
End;

{ ==================================================================== }
{ Partie 13 - Analyse du source : lexemes                              }
{ ==================================================================== }
{ Petit analyseur lexical du Pascal sur les lignes d'un document (il
  saute commentaires, directives et chaines) : il sert a la liste des
  procedures (Recherche -> Fonction/procedure) et a l'instrumentation du
  debogueur. }

Const
  tkEof = 0; tkId = 1; tkNum = 2; tkStr = 3; tkSym = 4;

Var
  TkD, TkY, TkX : LongInt;
  TkS : String;
  TkKind, TkLine, TkCol, TkEnd : LongInt;  { TkCol..TkEnd : colonnes (1..) du lexeme }
  TkU : String;                            { lexeme en majuscules }

Procedure TkInit(D : LongInt);
Begin
  TkD := D; TkY := 0; TkX := 1;
  TkS := DocLine(D, 0);
End;

Procedure TkNext;
Var C : Char; Done : Boolean;

  Function NextLine : Boolean;
  Begin
    Inc(TkY);
    TkX := 1;
    If TkY >= Docs[TkD].N Then
    Begin
      NextLine := False;
      TkS := '';
    End
    Else
    Begin
      TkS := DocLine(TkD, TkY);
      NextLine := True;
    End;
  End;

Begin
  TkKind := tkEof; TkU := '';
  Done := False;
  Repeat
    If TkX > Length(TkS) Then
    Begin
      If Not NextLine Then Exit;
      Continue;
    End;
    C := TkS[TkX];
    If (C = ' ') Or (C = #9) Then
    Begin
      Inc(TkX);
      Continue;
    End;
    If C = '{' Then
    Begin
      Repeat
        While (TkX <= Length(TkS)) And (TkS[TkX] <> '}') Do Inc(TkX);
        If TkX <= Length(TkS) Then Break;
        If Not NextLine Then Exit;
      Until False;
      Inc(TkX);
      Continue;
    End;
    If (C = '(') And (TkX < Length(TkS)) And (TkS[TkX + 1] = '*') Then
    Begin
      TkX := TkX + 2;
      Repeat
        While (TkX < Length(TkS)) And Not ((TkS[TkX] = '*') And (TkS[TkX + 1] = ')')) Do Inc(TkX);
        If TkX < Length(TkS) Then Break;
        If Not NextLine Then Exit;
      Until False;
      TkX := TkX + 2;
      Continue;
    End;
    If (C = '/') And (TkX < Length(TkS)) And (TkS[TkX + 1] = '/') Then
    Begin
      TkX := Length(TkS) + 1;
      Continue;
    End;
    Done := True;
  Until Done;
  TkLine := TkY; TkCol := TkX;
  C := TkS[TkX];
  If (C = '''') Or (C = '#') Then
  Begin
    TkKind := tkStr;
    While (TkX <= Length(TkS)) And ((TkS[TkX] = '''') Or (TkS[TkX] = '#')) Do
    Begin
      If TkS[TkX] = '''' Then
      Begin
        Inc(TkX);
        While (TkX <= Length(TkS)) And (TkS[TkX] <> '''') Do Inc(TkX);
        Inc(TkX);
      End
      Else
      Begin
        Inc(TkX);
        While (TkX <= Length(TkS)) And (UpCase(TkS[TkX]) In ['0'..'9', '$', 'A'..'F']) Do Inc(TkX);
      End;
    End;
    TkU := Copy(TkS, TkCol, TkX - TkCol);
  End
  Else If IsIdStart(C) Then
  Begin
    TkKind := tkId;
    While (TkX <= Length(TkS)) And IsIdCh(TkS[TkX]) Do Inc(TkX);
    TkU := UpStr(Copy(TkS, TkCol, TkX - TkCol));
  End
  Else If ((C >= '0') And (C <= '9')) Or (C = '$') Then
  Begin
    TkKind := tkNum;
    Inc(TkX);
    While (TkX <= Length(TkS)) And ((UpCase(TkS[TkX]) In ['0'..'9', 'A'..'F', 'E']) Or
          ((TkS[TkX] = '.') And (TkX < Length(TkS)) And (TkS[TkX + 1] <> '.'))) Do Inc(TkX);
    TkU := UpStr(Copy(TkS, TkCol, TkX - TkCol));
  End
  Else
  Begin
    TkKind := tkSym;
    Inc(TkX);
    If TkX <= Length(TkS) Then
      If ((C = ':') And (TkS[TkX] = '=')) Or ((C = '.') And (TkS[TkX] = '.')) Or
         ((C = '<') And ((TkS[TkX] = '=') Or (TkS[TkX] = '>'))) Or ((C = '>') And (TkS[TkX] = '=')) Then Inc(TkX);
    TkU := Copy(TkS, TkCol, TkX - TkCol);
  End;
  TkEnd := TkX - 1;
End;

{ Recherche -> Fonction/procedure : liste des routines du document }
Procedure CmdFunction;
Var L, R, B, K, Ln : LongInt; Lines : Array[0..511] Of LongInt; Hdr, Name : String;
Begin
  If Cur = 0 Then Exit;
  ListClear(0);
  TkInit(Cur);
  Hdr := '';
  Repeat
    TkNext;
    If TkKind = tkEof Then Break;
    If (TkKind = tkId) And ((TkU = 'PROCEDURE') Or (TkU = 'FUNCTION') Or (TkU = 'CONSTRUCTOR') Or (TkU = 'DESTRUCTOR')) Then
    Begin
      Hdr := TkU; Ln := TkLine;
      TkNext;
      If TkKind = tkId Then
      Begin
        Name := Copy(TkS, TkCol, TkEnd - TkCol + 1);
        TkNext;
        If TkU = '.' Then
        Begin
          TkNext;
          Name := Name + '.' + Copy(TkS, TkCol, TkEnd - TkCol + 1);
        End;
        If LCount[0] < 512 Then
        Begin
          Lines[LCount[0]] := Ln;
          If Hdr = 'FUNCTION' Then Hdr := 'Function' Else If Hdr = 'PROCEDURE' Then Hdr := 'Procedure'
          Else If Hdr = 'CONSTRUCTOR' Then Hdr := 'Constructor' Else Hdr := 'Destructor';
          ListAdd(0, PadR(Name, 34) + ' ' + PadR(Hdr, 12) + ZStr(Ln + 1, 5));
        End;
      End;
    End;
  Until False;
  If LCount[0] = 0 Then
  Begin
    Info('Fonction/proc'#130'dure', 'Aucune proc'#130'dure ni fonction dans ce fichier.');
    Exit;
  End;
  DlgInit(64, 19, 'Fonction/proc'#130'dure');
  DlgHelp := 'DLGFONCTION';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Routines du fichier :');
  L := DlgAdd(ctList, 2, 3, 60, 12, 11, '');
  CList[L] := 0; LCols[0] := 1; LColW[0] := 58;
  { routine qui contient le curseur }
  For K := 0 To LCount[0] - 1 Do
    If Lines[K] <= Docs[Cur].CY Then LSel[0] := K;
  B := DlgAdd(ctButton, 14, 16, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 26, 16, 0, 1, idCancel, 'Annuler');
  Dummy := DlgAdd(ctButton, 39, 16, 0, 1, idHelp, ' ~Aide ');
  SetFocus(L);
  R := RunDlg;
  If R = idHelp Then ShowHelpTopic(DlgHelp)
  Else If (R = idOk) Or (R = -L) Then
  Begin
    SelNone;
    Docs[Cur].CY := Lines[LSel[0]]; Docs[Cur].CX := 0;
    Docs[Cur].TopY := MaxL(0, Docs[Cur].CY - 2);
    EnsureVisible;
  End;
  ListClear(0);
End;

{ ==================================================================== }
{ Partie 14 - Instrumentation pour le debogueur                        }
{ ==================================================================== }
{ Pour Executer, Tracer et Pas a pas, une copie du source est compilee
  avec un appel QP__L(ligne, routine) devant la premiere instruction de
  chaque ligne (apres Begin, Repeat, Try ou un point-virgule d'une suite
  d'instructions ; jamais dans un Case, un Asm ou une section Except).
  QP__L communique avec l'EDI par la memoire partagee
  \SHAREMEM\QPDEBUG.MEM :
    [0] 'QPD1'   [1] mode : 0 executer, 1 tracer (chaque ligne), 2 pas a
    pas (pile >= [2]), 3 jusqu'a la ligne [3]   [4] 1 = arrete (l'EDI
    remet 0 pour reprendre)   [5] ligne   [6] pile (adresse d'un
    parametre)   [7] commande de l'EDI : 2 lire la variable [8] (indice
    [9]), 3 l'ecrire (texte), 9 arreter le programme   [10] etat de la
    commande   [11] demande d'arret (Ctrl+Maj)   [12] routine
    [20] nombre d'appels, puis [98+2n] routine et [99+2n] pile
    octet 1024 : texte (chaine Pascal) ; octet 8192 : points d'arret (un
    bit par ligne).
  Les variables globales simples (entiers, reels, caracteres, booleens,
  chaines, enumerations, tableaux a une dimension de ces types) sont lues
  et modifiees par QP__V, engendree d'apres les declarations Var du
  programme principal. }

Const
  MaxEv = 65536;
  DbgMemSize = 16384;

Type
  TBigL = Array[0..4000000] Of LongInt;
  PBigL = ^TBigL;

Var
  EvLine, EvCol, EvKind : PBigL;
  EvText : PLineArr;
  EvCount, EvCap : LongInt;
  OutLines : PLineArr;
  OutMap : PBigL;               { ligne d'origine (0..) ; -1 - ligne : code ajoute }
  OutCount, OutCap : LongInt;
  ProcName : Array[0..MaxProcN] Of String[40];
  ProcCount : LongInt;
  GVName : Array[0..MaxGVar] Of String[40];
  GVKind : Array[0..MaxGVar] Of Byte;
  GVLo, GVHi : Array[0..MaxGVar] Of String[30];
  GVCount : LongInt;
  TyName : Array[0..199] Of String[40];
  TyText : Array[0..199] Of String[120];
  TyCount : LongInt;
  DbgMem : PBigL;               { memoire partagee du debogueur }
  PrgMem : PBigL;               { progression d'OS2PC (-PRG) }

Procedure EvAdd(Line, Col, Kind : LongInt; T : String);
Var NC, I : LongInt; NL, NCl, NK : PBigL; NT : PLineArr;
Begin
  If EvCount >= EvCap Then
  Begin
    NC := EvCap * 2;
    If NC < 256 Then NC := 256;
    GetMem(NL, NC * 4); GetMem(NCl, NC * 4); GetMem(NK, NC * 4); GetMem(NT, NC * SizeOf(PStr));
    For I := 0 To EvCount - 1 Do
    Begin
      NL^[I] := EvLine^[I]; NCl^[I] := EvCol^[I]; NK^[I] := EvKind^[I]; NT^[I] := EvText^[I];
    End;
    If EvCap > 0 Then
    Begin
      FreeMem(EvLine, EvCap * 4); FreeMem(EvCol, EvCap * 4); FreeMem(EvKind, EvCap * 4);
      FreeMem(EvText, EvCap * SizeOf(PStr));
    End;
    EvLine := NL; EvCol := NCl; EvKind := NK; EvText := NT; EvCap := NC;
  End;
  EvLine^[EvCount] := Line; EvCol^[EvCount] := Col; EvKind^[EvCount] := Kind;
  EvText^[EvCount] := NewPStr(T);
  Inc(EvCount);
End;

Procedure EvClear;
Var I : LongInt;
Begin
  For I := 0 To EvCount - 1 Do FreePStr(EvText^[I]);
  EvCount := 0;
End;

Procedure OutAdd(S : String; Map : LongInt);
Var NC, I : LongInt; NL : PLineArr; NM : PBigL;
Begin
  If OutCount >= OutCap Then
  Begin
    NC := OutCap * 2;
    If NC < 1024 Then NC := 1024;
    GetMem(NL, NC * SizeOf(PStr)); GetMem(NM, NC * 4);
    For I := 0 To OutCount - 1 Do
    Begin
      NL^[I] := OutLines^[I]; NM^[I] := OutMap^[I];
    End;
    If OutCap > 0 Then
    Begin
      FreeMem(OutLines, OutCap * SizeOf(PStr)); FreeMem(OutMap, OutCap * 4);
    End;
    OutLines := NL; OutMap := NM; OutCap := NC;
  End;
  OutLines^[OutCount] := NewPStr(S);
  OutMap^[OutCount] := Map;
  Inc(OutCount);
End;

Procedure OutClear;
Var I : LongInt;
Begin
  For I := 0 To OutCount - 1 Do FreePStr(OutLines^[I]);
  OutCount := 0;
End;

Function ProcAdd(N : String) : LongInt;
Begin
  If ProcCount < MaxProcN Then
  Begin
    Inc(ProcCount);
    ProcName[ProcCount] := N;
    ProcAdd := ProcCount;
  End
  Else ProcAdd := MaxProcN;
End;

{ ---- types des variables globales ---- }

Const
  gvInt = 1; gvReal = 2; gvChar = 3; gvBool = 4; gvStr = 5; gvEnum = 6; gvArr = 16;

Function TypeKind(T : String; Depth : LongInt; Var Lo, Hi : String) : LongInt;
Var I, P, Q, K : LongInt; E, L2, H2 : String;
Begin
  TypeKind := 0;
  If Depth > 5 Then Exit;
  If Copy(T, 1, 6) = 'PACKED' Then T := Copy(T, 8, 255);
  T := Trim(T);
  If (T = 'INTEGER') Or (T = 'LONGINT') Or (T = 'WORD') Or (T = 'BYTE') Or (T = 'SHORTINT') Or
     (T = 'SMALLINT') Or (T = 'CARDINAL') Or (T = 'LONGWORD') Or (T = 'DWORD') Then TypeKind := gvInt
  Else If (T = 'REAL') Or (T = 'SINGLE') Or (T = 'DOUBLE') Or (T = 'EXTENDED') Or (T = 'COMP') Then TypeKind := gvReal
  Else If T = 'CHAR' Then TypeKind := gvChar
  Else If T = 'BOOLEAN' Then TypeKind := gvBool
  Else If (T = 'STRING') Or ((Copy(T, 1, 7) = 'STRING[') And (Pos(']', T) = Length(T))) Then TypeKind := gvStr
  Else If (T <> '') And (T[1] = '(') Then TypeKind := gvEnum
  Else If (Pos('..', T) > 0) And (Copy(T, 1, 5) <> 'ARRAY') And (Pos('''', T) = 0) And (Pos('[', T) = 0) Then TypeKind := gvInt
  Else If (Copy(T, 1, 6) = 'ARRAY[') Then
  Begin
    P := Pos(']', T);
    Q := Pos('..', T);
    If (P = 0) Or (Q = 0) Or (Q > P) Or (Pos(',', Copy(T, 1, P)) > 0) Then Exit;
    E := Copy(T, P + 1, 255);
    If Copy(E, 1, 2) <> 'OF' Then Exit;
    E := Trim(Copy(E, 3, 255));
    K := TypeKind(E, Depth + 1, L2, H2);
    If (K = 0) Or (K >= gvArr) Or (K = gvEnum) Then Exit;
    Lo := Copy(T, 7, Q - 7);
    Hi := Copy(T, Q + 2, P - Q - 2);
    If (Pos('''', Lo) > 0) Then Exit;
    TypeKind := gvArr + K;
  End
  Else
  Begin
    For I := 0 To TyCount - 1 Do
      If TyName[I] = T Then
      Begin
        TypeKind := TypeKind(TyText[I], Depth + 1, Lo, Hi);
        Exit;
      End;
  End;
End;

{ ---- analyse du programme et evenements d'insertion ---- }

Var
  InsOk : Boolean;           { le programme a pu etre instrumente }
  InsMainLine : LongInt;

Procedure Instrument(D : LongInt);
Var Ctx : Array[0..255] Of Char; CtxN : LongInt;
    Rout : Array[0..63] Of String[40]; RoutN : LongInt;
    CurProc, LastHook, Prev2 : LongInt;
    AtStmt, IsUnit, HaveTop, HaveMain, GotHdr : Boolean;
    PrevU : String;
    Sect : LongInt;           { 1 var, 2 type (niveau du programme) }
    DPhase, DNest, DParen : LongInt;
    DNames : Array[0..31] Of String[40]; DNameN : LongInt;
    DType : String;
    I, K : LongInt; Lo, Hi, Nm : String;

  Function Top : Char;
  Begin
    If CtxN = 0 Then Top := ' ' Else Top := Ctx[CtxN - 1];
  End;

  Procedure Push(C : Char);
  Begin
    If CtxN < 255 Then
    Begin
      Ctx[CtxN] := C;
      Inc(CtxN);
    End;
  End;

  Procedure Pop;
  Begin
    If CtxN > 0 Then Dec(CtxN);
    If CtxN = 0 Then CurProc := -1;
  End;

  Function InCode : Boolean;
  Begin
    InCode := Top In ['B', 'P', 'T', 'F'];
  End;

  Procedure FinishDecl;
  Var J, Kd : LongInt;
  Begin
    If Sect = 1 Then
    Begin
      For J := 0 To DNameN - 1 Do
      Begin
        Lo := ''; Hi := '';
        Kd := TypeKind(DType, 0, Lo, Hi);
        If (Kd <> 0) And (GVCount < MaxGVar) Then
        Begin
          GVName[GVCount] := DNames[J]; GVKind[GVCount] := Kd;
          GVLo[GVCount] := Lo; GVHi[GVCount] := Hi;
          Inc(GVCount);
        End;
      End;
    End
    Else If (Sect = 2) And (DNameN > 0) And (TyCount < 200) Then
    Begin
      TyName[TyCount] := DNames[0]; TyText[TyCount] := Copy(DType, 1, 120);
      Inc(TyCount);
    End;
    DNameN := 0; DType := ''; DPhase := 0; DNest := 0; DParen := 0;
  End;

Begin
  EvClear;
  ProcCount := 0; GVCount := 0; TyCount := 0;
  ProcName[0] := 'Programme principal';
  CtxN := 0; RoutN := 0; CurProc := -1; LastHook := -1;
  AtStmt := False; IsUnit := False; HaveTop := False; HaveMain := False; GotHdr := False;
  Sect := 0; DPhase := 0; DNest := 0; DParen := 0; DNameN := 0; DType := '';
  PrevU := ''; Prev2 := 0;
  InsOk := False;
  TkInit(D);
  TkNext;
  { en-tete : Program X; Uses ...; -> declarations ajoutees apres }
  If (TkKind = tkId) And (TkU = 'UNIT') Then Exit;
  If (TkKind = tkId) And (TkU = 'PROGRAM') Then
  Begin
    While (TkKind <> tkEof) And (TkU <> ';') Do TkNext;
    If TkKind = tkEof Then Exit;
    K := TkLine; I := TkEnd + 1;
    TkNext;
  End
  Else
  Begin
    K := TkLine; I := TkCol;
    If TkKind = tkEof Then Exit;
    I := -I;     { avant le premier lexeme }
  End;
  If (TkKind = tkId) And (TkU = 'USES') Then
  Begin
    While (TkKind <> tkEof) And (TkU <> ';') Do TkNext;
    If TkKind = tkEof Then Exit;
    K := TkLine; I := TkEnd + 1;
    TkNext;
  End;
  If I < 0 Then I := -I;
  EvAdd(K, I, 2, '');
  HaveTop := True;
  While TkKind <> tkEof Do
  Begin
    { asm ... end : saute }
    If (TkKind = tkId) And (TkU = 'ASM') Then
    Begin
      { routine Assembler : son corps est le bloc Asm }
      If (CtxN = 0) And (RoutN > 0) Then Dec(RoutN);
      Repeat
        TkNext;
      Until (TkKind = tkEof) Or ((TkKind = tkId) And (TkU = 'END'));
      AtStmt := False;
      TkNext;
      Continue;
    End;
    { premiere instruction d'une ligne : appel du debogueur }
    If AtStmt And InCode And (TkLine <> LastHook) And (CurProc >= 0) Then
      If Not ((TkKind = tkId) And ((TkU = 'END') Or (TkU = 'UNTIL') Or (TkU = 'EXCEPT') Or (TkU = 'FINALLY') Or (TkU = 'ELSE'))) And
         Not ((TkKind = tkSym) And (TkU = ';')) Then
      Begin
        EvAdd(TkLine, TkCol, 1, 'QP__L(' + IStr(TkLine + 1) + ',' + IStr(CurProc) + ');');
        LastHook := TkLine;
      End;
    AtStmt := False;
    { declarations globales (Var et Type du programme principal) }
    If ((CtxN = 0) Or (DPhase = 1)) And (RoutN = 0) And Not HaveMain And (Sect > 0) Then
    Begin
      If (TkKind = tkId) And (DPhase = 0) And ((TkU = 'VAR') Or (TkU = 'CONST') Or (TkU = 'TYPE') Or (TkU = 'LABEL') Or
         (TkU = 'PROCEDURE') Or (TkU = 'FUNCTION') Or (TkU = 'BEGIN') Or (TkU = 'CONSTRUCTOR') Or (TkU = 'DESTRUCTOR')) Then
        Sect := 0
      Else If DPhase = 0 Then
      Begin
        If (TkKind = tkId) And (DNameN < 32) Then
        Begin
          DNames[DNameN] := TkU;
          Inc(DNameN);
        End
        Else If (TkU = ':') And (Sect = 1) Then DPhase := 1
        Else If (TkU = '=') And (Sect = 2) Then DPhase := 1;
      End
      Else
      Begin
        If (TkU = ';') And (DNest = 0) And (DParen = 0) Then FinishDecl
        Else
        Begin
          If (TkU = 'RECORD') Or (TkU = 'OBJECT') Or (TkU = 'CLASS') Then
          Begin
            Inc(DNest);
            DType := DType + '?';
          End
          Else If (TkU = 'CASE') And (DNest > 0) Then
          Else If (TkU = 'END') And (DNest > 0) Then Dec(DNest)
          Else If TkU = '(' Then Inc(DParen)
          Else If TkU = ')' Then Dec(DParen);
          If (DType <> '') And (TkKind In [tkId, tkNum]) And (PrevU <> '') And (UpCase(PrevU[Length(PrevU)]) In ['A'..'Z', '0'..'9', '_']) Then
            DType := DType + ' ';
          If Length(DType) < 200 Then DType := DType + TkU;
        End;
      End;
    End;
    If TkKind = tkId Then
    Begin
      If (CtxN = 0) And (RoutN = 0) And Not HaveMain And (DPhase = 0) Then
      Begin
        If TkU = 'VAR' Then
        Begin
          Sect := 1; DNameN := 0;
        End
        Else If TkU = 'TYPE' Then
        Begin
          Sect := 2; DNameN := 0;
        End;
      End;
      If (TkU = 'BEGIN') Then
      Begin
        If CtxN = 0 Then
        Begin
          If RoutN > 0 Then
          Begin
            Dec(RoutN);
            CurProc := ProcAdd(Rout[RoutN]);
          End
          Else
          Begin
            { Begin du programme principal : le code du debogueur avant }
            HaveMain := True;
            InsMainLine := TkLine;
            EvAdd(TkLine, TkCol, 3, '');
            CurProc := 0;
          End;
        End;
        Push('B');
        AtStmt := True;
      End
      Else If TkU = 'REPEAT' Then
      Begin
        Push('P');
        AtStmt := True;
      End
      Else If TkU = 'TRY' Then
      Begin
        Push('T');
        AtStmt := True;
      End
      Else If TkU = 'FINALLY' Then
      Begin
        If CtxN > 0 Then Ctx[CtxN - 1] := 'F';
        AtStmt := True;
      End
      Else If TkU = 'EXCEPT' Then
      Begin
        If CtxN > 0 Then Ctx[CtxN - 1] := 'X';
      End
      Else If TkU = 'CASE' Then
      Begin
        If Top In ['B', 'P', 'T', 'F', 'C', 'X'] Then Push('C');
      End
      Else If (TkU = 'RECORD') Then Push('R')
      Else If ((TkU = 'OBJECT') Or (TkU = 'CLASS')) And (PrevU <> 'OF') Then
      Begin
        { "class of", "procedure of object" : pas de bloc }
        Push('O');
      End
      Else If TkU = 'END' Then
      Begin
        Pop;
        If (CtxN = 0) And HaveMain Then
        Begin
          TkNext;
          If TkU = '.' Then Break;
          Continue;
        End;
      End
      Else If TkU = 'UNTIL' Then
      Begin
        If Top = 'P' Then Pop;
      End
      Else If ((TkU = 'PROCEDURE') Or (TkU = 'FUNCTION') Or (TkU = 'CONSTRUCTOR') Or (TkU = 'DESTRUCTOR')) And (CtxN = 0) And (PrevU <> '=') And (PrevU <> ':') Then
      Begin
        TkNext;
        If TkKind = tkId Then
        Begin
          Nm := Copy(TkS, TkCol, TkEnd - TkCol + 1);
          TkNext;
          If TkU = '.' Then
          Begin
            TkNext;
            Nm := Nm + '.' + Copy(TkS, TkCol, TkEnd - TkCol + 1);
            TkNext;
          End;
          If RoutN < 64 Then
          Begin
            Rout[RoutN] := Nm;
            Inc(RoutN);
          End;
        End;
        PrevU := 'PROCEDURE';
        Continue;
      End
      Else If ((TkU = 'FORWARD') Or (TkU = 'EXTERNAL')) And (CtxN = 0) Then
      Begin
        If RoutN > 0 Then Dec(RoutN);
      End;
    End
    Else If (TkKind = tkSym) And (TkU = ';') Then
    Begin
      If InCode Then AtStmt := True;
    End;
    PrevU := TkU;
    TkNext;
  End;
  If Not HaveMain Or IsUnit Or Not HaveTop Then Exit;
  InsOk := True;
End;

{ ---- texte du code ajoute ---- }

Procedure AddTopDecl(L : LongInt);
Begin
  OutAdd('Procedure QP__L(L, P : LongInt); Forward;', -1 - L);
  OutAdd('Function QP__Shm(A, B, C : LongInt) : LongInt; External ''DOSCALLS'' Name ''DosGetNamedSharedMem'';', -1 - L);
  OutAdd('Function QP__Slp(A : LongInt) : LongInt; External ''DOSCALLS'' Name ''DosSleep'';', -1 - L);
End;

Procedure AddVarCode(K, L : LongInt);
Var Nm, E, Rd, Wr : String; Kd : LongInt;
Begin
  Nm := GVName[K];
  Kd := GVKind[K];
  E := Nm;
  If Kd >= gvArr Then
  Begin
    E := Nm + '[QP__I]';
    Kd := Kd - gvArr;
  End;
  Case Kd Of
    gvInt :
      Begin
        Rd := 'Str(' + E + ', QP__S)';
        Wr := 'Begin Val(QP__S, QP__T, QP__E); If QP__E = 0 Then ' + E + ' := QP__T Else QP__M^[10] := 1; End';
      End;
    gvReal :
      Begin
        Rd := 'Str(' + E + ', QP__S)';
        Wr := 'Begin Val(QP__S, QP__R, QP__E); If QP__E = 0 Then ' + E + ' := QP__R Else QP__M^[10] := 1; End';
      End;
    gvChar :
      Begin
        Rd := 'QP__S := '''''''' + ' + E + ' + ''''''''';
        Wr := 'If Length(QP__S) = 1 Then ' + E + ' := QP__S[1] Else QP__M^[10] := 1';
      End;
    gvBool :
      Begin
        Rd := 'If ' + E + ' Then QP__S := ''TRUE'' Else QP__S := ''FALSE''';
        Wr := E + ' := QP__S = ''TRUE''';
      End;
    gvStr :
      Begin
        Rd := 'QP__S := '''''''' + Copy(' + E + ', 1, 240) + ''''''''';
        Wr := E + ' := QP__S';
      End;
  Else
    Begin
      Rd := 'Str(Ord(' + E + '), QP__S)';
      Wr := 'QP__M^[10] := 2';
    End;
  End;
  If GVKind[K] >= gvArr Then
  Begin
    OutAdd('  ' + IStr(K) + ' : If (QP__I < (' + GVLo[K] + ')) Or (QP__I > (' + GVHi[K] + ')) Then QP__M^[10] := 3 Else', -1 - L);
    OutAdd('      If QP__W = 0 Then ' + Rd + ' Else ' + Wr + ';', -1 - L);
  End
  Else
    OutAdd('  ' + IStr(K) + ' : If QP__W = 0 Then ' + Rd + ' Else ' + Wr + ';', -1 - L);
End;

Procedure AddMainCode(L : LongInt);
Var K : LongInt;
Begin
  OutAdd('Type QP__TA = Array[0..4095] Of LongInt; QP__PA = ^QP__TA;', -1 - L);
  OutAdd('Var QP__M : QP__PA; QP__S : String; QP__T : LongInt; QP__E : Integer; QP__R : Double;', -1 - L);
  OutAdd('  QP__I : LongInt; QP__N : String[31]; QP__Q : Boolean;', -1 - L);
  OutAdd('Procedure QP__V(QP__K, QP__W : LongInt);', -1 - L);
  OutAdd('Var QP__P : ^String;', -1 - L);
  OutAdd('Begin', -1 - L);
  OutAdd('  QP__P := Pointer(LongInt(QP__M) + 1024);', -1 - L);
  OutAdd('  QP__M^[10] := 0; QP__S := ''''; QP__I := QP__M^[9];', -1 - L);
  OutAdd('  If QP__W <> 0 Then QP__S := QP__P^;', -1 - L);
  If GVCount > 0 Then
  Begin
    OutAdd('  Case QP__K Of', -1 - L);
    For K := 0 To GVCount - 1 Do AddVarCode(K, L);
    OutAdd('  Else QP__M^[10] := 4;', -1 - L);
    OutAdd('  End;', -1 - L);
  End
  Else OutAdd('  QP__M^[10] := 4;', -1 - L);
  OutAdd('  If QP__W = 0 Then QP__P^ := QP__S;', -1 - L);
  OutAdd('End;', -1 - L);
  OutAdd('Procedure QP__L(L, P : LongInt);', -1 - L);
  OutAdd('Var E, N, Md : LongInt; Stop : Boolean;', -1 - L);
  OutAdd('Begin', -1 - L);
  OutAdd('  If QP__M = Nil Then', -1 - L);
  OutAdd('  Begin', -1 - L);
  OutAdd('    If QP__Q Then Exit;', -1 - L);
  OutAdd('    QP__Q := True;', -1 - L);
  OutAdd('    QP__N := ''\SHAREMEM\QPDEBUG.MEM'' + #0;', -1 - L);
  OutAdd('    If QP__Shm(LongInt(@QP__M), LongInt(@QP__N[1]), 3) <> 0 Then QP__M := Nil;', -1 - L);
  OutAdd('    If QP__M = Nil Then Exit;', -1 - L);
  OutAdd('    If QP__M^[0] <> $31445051 Then', -1 - L);
  OutAdd('    Begin', -1 - L);
  OutAdd('      QP__M := Nil;', -1 - L);
  OutAdd('      Exit;', -1 - L);
  OutAdd('    End;', -1 - L);
  OutAdd('  End;', -1 - L);
  OutAdd('  E := LongInt(@L);', -1 - L);
  OutAdd('  N := QP__M^[20];', -1 - L);
  OutAdd('  While (N > 0) And (QP__M^[99 + 2 * N] < E) Do Dec(N);', -1 - L);
  OutAdd('  If (N > 0) And (QP__M^[99 + 2 * N] = E) Then QP__M^[98 + 2 * N] := P', -1 - L);
  OutAdd('  Else If N < 400 Then', -1 - L);
  OutAdd('  Begin', -1 - L);
  OutAdd('    Inc(N); QP__M^[98 + 2 * N] := P; QP__M^[99 + 2 * N] := E;', -1 - L);
  OutAdd('  End;', -1 - L);
  OutAdd('  QP__M^[20] := N;', -1 - L);
  OutAdd('  Md := QP__M^[1];', -1 - L);
  OutAdd('  Stop := False;', -1 - L);
  OutAdd('  If (L > 0) And (L < 65536) Then Stop := ((QP__M^[2048 + (L Shr 5)] Shr (L And 31)) And 1) <> 0;', -1 - L);
  OutAdd('  If Md = 1 Then Stop := True', -1 - L);
  OutAdd('  Else If (Md = 2) And (E >= QP__M^[2]) Then Stop := True', -1 - L);
  OutAdd('  Else If (Md = 3) And (L = QP__M^[3]) Then Stop := True;', -1 - L);
  OutAdd('  If QP__M^[11] <> 0 Then Stop := True;', -1 - L);
  OutAdd('  If Not Stop Then Exit;', -1 - L);
  OutAdd('  QP__M^[11] := 0;', -1 - L);
  OutAdd('  QP__M^[5] := L; QP__M^[6] := E; QP__M^[12] := P;', -1 - L);
  OutAdd('  QP__M^[4] := 1;', -1 - L);
  OutAdd('  While QP__M^[4] = 1 Do', -1 - L);
  OutAdd('  Begin', -1 - L);
  OutAdd('    Md := QP__M^[7];', -1 - L);
  OutAdd('    If Md = 2 Then QP__V(QP__M^[8], 0)', -1 - L);
  OutAdd('    Else If Md = 3 Then QP__V(QP__M^[8], 1)', -1 - L);
  OutAdd('    Else If Md = 9 Then', -1 - L);
  OutAdd('    Begin', -1 - L);
  OutAdd('      QP__M^[7] := 0; QP__M^[4] := 0;', -1 - L);
  OutAdd('      Halt(0);', -1 - L);
  OutAdd('    End;', -1 - L);
  OutAdd('    If Md <> 0 Then QP__M^[7] := 0;', -1 - L);
  OutAdd('    QP__Slp(5);', -1 - L);
  OutAdd('  End;', -1 - L);
  OutAdd('End;', -1 - L);
End;

{ lignes du programme a compiler : avec le code du debogueur (Debug) ou
  telles quelles ; Dir = directives des options du compilateur, en tete
  de la premiere ligne }
Procedure BuildOutput(D : LongInt; Debug : Boolean; Dir : String);
Var Y, E, P : LongInt; S, O : String;
Begin
  OutClear;
  If Debug Then Instrument(D) Else InsOk := False;
  If Not InsOk Then EvClear;
  E := 0;
  For Y := 0 To Docs[D].N - 1 Do
  Begin
    S := DocLine(D, Y);
    If Y = 0 Then S := Dir + S;
    O := ''; P := 1;
    While (E < EvCount) And (EvLine^[E] = Y) Do
    Begin
      If Y = 0 Then EvCol^[E] := EvCol^[E] + Length(Dir);
      O := O + Copy(S, P, EvCol^[E] - P);
      P := EvCol^[E];
      Case EvKind^[E] Of
        1 : If EvText^[E] <> Nil Then O := O + EvText^[E]^;
        2 :
          Begin
            OutAdd(O, Y);
            O := '';
            AddTopDecl(Y);
          End;
        3 :
          Begin
            OutAdd(O, Y);
            O := '';
            AddMainCode(Y);
          End;
      End;
      Inc(E);
    End;
    O := O + Copy(S, P, 255);
    OutAdd(O, Y);
  End;
End;

{ ligne du document correspondant a une ligne (1..) du fichier compile }
Function MapLine(L : LongInt; Var Gen : Boolean) : LongInt;
Begin
  Gen := False;
  If (L < 1) Or (L > OutCount) Then
  Begin
    MapLine := L - 1;
    Exit;
  End;
  If OutMap^[L - 1] < 0 Then
  Begin
    Gen := True;
    MapLine := -1 - OutMap^[L - 1];
  End
  Else MapLine := OutMap^[L - 1];
End;

{ ==================================================================== }
{ Partie 15 - Compilation par OS2PC --quickpascal                      }
{ ==================================================================== }

Var
  ArgBuf : Array[0..1023] Of Char;
  FailBuf : Array[0..63] Of Char;
  LastExe, LastSrc : String;      { derniere compilation reussie }
  LastSeq : LongInt;              { EditSeq de cette compilation }
  LastDebug : Boolean;            { avec le code du debogueur }
  LastDbgOk : Boolean;            { instrumentation reussie }
  RunDoc : LongInt;               { document du programme lance }
  ChildPid : LongInt;             { programme en cours (0 : aucun) }
  ChildEnded : Boolean;
  ChildCode : LongInt;
  CompMsg : String;               { resume de la derniere compilation }
  TestMode : Boolean;             { /TEST }

Procedure SetArgs(Prog, Args : String);
Var I, K : LongInt;
Begin
  K := 0;
  For I := 1 To Length(Prog) Do
  Begin
    ArgBuf[K] := Prog[I];
    Inc(K);
  End;
  ArgBuf[K] := #0;
  Inc(K);
  For I := 1 To Length(Args) Do
  Begin
    ArgBuf[K] := Args[I];
    Inc(K);
  End;
  ArgBuf[K] := #0;
  ArgBuf[K + 1] := #0;
End;

Function PhaseName(P : LongInt) : String;
Begin
  Case P Of
    1 : PhaseName := 'Lecture du source';
    2 : PhaseName := 'D'#130'clarations';
    3 : PhaseName := 'Proc'#130'dures';
    4 : PhaseName := 'Production du code';
    5 : PhaseName := 'Ecriture de l''ex'#130'cutable';
    9 : PhaseName := 'Termin'#130;
  Else
    PhaseName := 'D'#130'marrage du compilateur';
  End;
End;

Procedure DrawCompBox(Name : String; T0 : LongInt);
Var X1, Y1, X2, Y2 : LongInt; S : String;
Begin
  X1 := 16; Y1 := 8; X2 := 63; Y2 := 15;
  Fill(X1, Y1, X2, Y2, 32, aDlg);
  Box(X1, Y1, X2, Y2, aDlg, False);
  CenterS(X1, X2, Y1, ' Compilation ', aDlg);
  Shadow(X1, Y1, X2, Y2);
  PutS(X1 + 3, Y1 + 2, 'Fichier : ' + Copy(Name, 1, 32), aDlg);
  If PrgMem <> Nil Then
  Begin
    PutS(X1 + 3, Y1 + 3, PadR(PhaseName(PrgMem^[1]), 40), aDlg);
    S := 'Lignes : ' + IStr(PrgMem^[3]);
    If PrgMem^[2] > 0 Then S := S + '   ligne en cours : ' + IStr(PrgMem^[2]);
    PutS(X1 + 3, Y1 + 4, PadR(S, 42), aDlg);
  End;
  PutS(X1 + 3, Y1 + 5, 'Temps : ' + IStr((KTicks - T0) Div 1000) + ',' + IStr(((KTicks - T0) Div 100) Mod 10) + ' s', aDlg);
  PutS(X1 + 3, Y1 + 6, '<Echap> : abandonner', aDlgDis);
  HideCursor;
  Flush;
End;

Procedure ClearErrors;
Begin
  ErrCount := 0; ErrIdx := 0;
End;

Procedure AddError(L, C : LongInt; M : String);
Begin
  If ErrCount >= MaxErr Then Exit;
  Inc(ErrCount);
  ErrLine[ErrCount] := L; ErrCol[ErrCount] := C; ErrMsg[ErrCount] := Copy(M, 1, 120);
End;

{ colonne d'un identificateur dans une ligne (0 si absent) }
Function FindIdCol(S, Id : String) : LongInt;
Var U : String; P, I : LongInt;
Begin
  FindIdCol := 0;
  U := UpStr(S); Id := UpStr(Id);
  I := 1;
  Repeat
    P := Pos(Id, Copy(U, I, 255));
    If P = 0 Then Exit;
    P := P + I - 1;
    If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(Id) > Length(U)) Or Not IsIdCh(U[P + Length(Id)])) Then
    Begin
      FindIdCol := P;
      Exit;
    End;
    I := P + 1;
  Until False;
End;

{ lecture des messages du compilateur }
Procedure ParseCompOutput(Fn : String; D : LongInt; Var Ok : Boolean; Var Summary : String);
Var F : Text; S, M, Id, T : String; P, Q, L, C, K : LongInt; Gen : Boolean;
Begin
  ClearErrors;
  ErrDoc := D;
  Summary := '';
  Assign(F, Fn);
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    If Copy(S, 1, 6) <> 'OS2PC:' Then Continue;
    S := Trim(Copy(S, 7, 255));
    If Copy(S, 1, 9) = 'warning: ' Then Continue;
    If Copy(S, 1, 26) = 'identificateur(s) non decl' Then
    Begin
      { NOM(ligne), NOM(ligne)... }
      P := Pos(':', S);
      T := Copy(S, P + 1, 255);
      While T <> '' Do
      Begin
        P := Pos('(', T);
        Q := Pos(')', T);
        If (P = 0) Or (Q < P) Then Break;
        Id := Trim(Copy(T, 1, P - 1));
        While (Id <> '') And Not IsIdCh(Id[1]) Do Delete(Id, 1, 1);
        L := SVal(Copy(T, P + 1, Q - P - 1), 0);
        Delete(T, 1, Q);
        L := MapLine(L, Gen);
        C := FindIdCol(DocLine(D, L), Id);
        If C > 0 Then Dec(C);
        AddError(L, C, 'Identificateur inconnu : ' + Id);
      End;
      Continue;
    End;
    If Copy(S, 1, 7) = 'FATAL: ' Then
    Begin
      M := Copy(S, 8, 255);
      If Copy(M, 1, 9) = 'erreur 3 ' Then
      Begin
        If Summary = '' Then Summary := M;
        Continue;
      End;
      L := -1; C := 0;
      P := Pos('ligne ', M);
      If P > 0 Then
      Begin
        Q := P + 6;
        K := 0;
        While (Q <= Length(M)) And (M[Q] >= '0') And (M[Q] <= '9') Do
        Begin
          K := K * 10 + Ord(M[Q]) - 48;
          Inc(Q);
        End;
        If K > 0 Then
        Begin
          L := MapLine(K, Gen);
          If Gen Then M := M + ' (code du d'#130'bogueur)';
          { message sans le prefixe "ligne N : " }
          If P = 1 Then
          Begin
            While (Q <= Length(M)) And ((M[Q] = ' ') Or (M[Q] = ':')) Do Inc(Q);
            M := Copy(M, Q, 255);
          End;
          { un identificateur entre apostrophes : sa colonne }
          P := Pos('''', M);
          If P > 0 Then
          Begin
            Q := P + 1;
            While (Q <= Length(M)) And (M[Q] <> '''') Do Inc(Q);
            Id := Copy(M, P + 1, Q - P - 1);
            If (Id <> '') And IsIdStart(Id[1]) Then C := MaxL(0, FindIdCol(DocLine(D, L), Id) - 1);
          End;
          If (C = 0) And (L >= 0) Then C := MaxL(0, LeadSpaces(DocLine(D, L)));
        End;
      End;
      { premiere lettre en majuscule }
      If (M <> '') And (M[1] >= 'a') And (M[1] <= 'z') Then M[1] := UpCase(M[1]);
      AddError(L, C, M);
      If Summary = '' Then Summary := M;
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
  If ErrCount > 0 Then Ok := False;
End;

{ directives des options du compilateur (en tete de la premiere ligne) }
Function CompDirs : String;
Var S : String;
  Procedure A(C : Char; V : Boolean);
  Begin
    If S <> '' Then S := S + ',';
    If V Then S := S + C + '+' Else S := S + C + '-';
  End;
Begin
  S := '';
  A('R', OptR); A('S', OptS); A('I', OptI); A('V', OptV); A('B', OptB); A('X', OptX);
  CompDirs := '{$' + S + '}';
End;

Function DocFileName(D : LongInt) : String;
Begin
  If Docs[D].Name <> '' Then DocFileName := Docs[D].Name
  Else DocFileName := AddSlash(WorkDir) + 'SANSNOM.PAS';
End;

{ document du fichier principal (ou le document actif) }
Function MainDoc : LongInt;
Var D, Old : LongInt;
Begin
  MainDoc := 0;
  If MainFile <> '' Then
  Begin
    D := FindDoc(MainFile);
    If D = 0 Then
    Begin
      Old := Cur;
      If OpenFile(MainFile, True) Then D := Cur;
      If (Old > 0) And Docs[Old].Used Then ActivateDoc(Old);
    End;
    MainDoc := D;
  End
  Else MainDoc := Cur;
End;

{ compiler le document D ; ForRun : vers l'executable de l'EDI (avec le
  code du debogueur si l'option est choisie) ; rend vrai si reussi }
Function CompileDoc(D : LongInt; ForRun : Boolean) : Boolean;
Var Src, Exe, Tmp, ErrN, Args, Summ, N : String; F : Text; R, Pid, T0, K, Fh : LongInt;
    Res : Array[0..1] Of LongInt; Ok, Debug, Cancel : Boolean; PL : ^LongInt;
Begin
  CompileDoc := False;
  If (D < 1) Or Not Docs[D].Used Then Exit;
  If AutoSave And Docs[D].Modified And (Docs[D].Name <> '') And Not TestMode Then Dummy := Ord(SaveDoc(D));
  If Not FileExists(CompPath) Then
  Begin
    Info('Compiler', 'Le compilateur OS2PC.EXE est introuvable (' + CompPath + ').|Voir Options -> R'#130'pertoires.');
    Exit;
  End;
  Src := DocFileName(D);
  N := ChangeExt(NameOf(Src), '.EXE');
  Debug := ForRun And OptDebug;
  If ForRun And Debug Then Exe := AddSlash(WorkDir) + 'QP$RUN.EXE'
  Else
  Begin
    If OutDir <> '' Then Exe := AddSlash(OutDir) + N Else Exe := DirOf(Src) + N;
    If Not CanWrite(DirOf(Exe)) Then Exe := AddSlash(WorkDir) + N;
  End;
  Tmp := AddSlash(WorkDir) + 'QP$TMP.PAS';
  ErrN := AddSlash(WorkDir) + 'QP$ERR.TXT';
  { copie du texte (avec le code du debogueur) }
  BuildOutput(D, Debug, CompDirs);
  If Debug And Not InsOk Then
  Begin
    StatusMsg := 'D'#130'bogage impossible pour ce programme : ex'#130'cution sans pas '#133' pas.';
    Debug := False;
  End;
  If Not WriteLines(Tmp, OutLines^, OutCount) Then
  Begin
    Info('Compiler', 'Impossible d'''#130'crire ' + Tmp + '.');
    Exit;
  End;
  Assign(F, ErrN);
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    Info('Compiler', 'Impossible de cr'#130'er ' + ErrN + '.');
    Exit;
  End;
  Args := '--quickpascal -Q';
  If OptLx And Not Debug Then Args := Args + ' -COS2LX' Else Args := Args + ' -COS2';
  If OptWarn Then Args := Args + ' -w';
  If OptDefines <> '' Then Args := Args + ' -D' + OptDefines;
  If PrgMem <> Nil Then
  Begin
    For K := 0 To 15 Do PrgMem^[K] := 0;
    PrgMem^[0] := $31475250;
    Args := Args + ' -PRG';
  End;
  Args := Args + ' ' + Tmp + ' ' + Exe;
  SetArgs(CompPath, Args);
  { la sortie standard du compilateur va dans le fichier }
  PL := @F;
  Fh := PL^;
  Dummy := SetStdHandle(-11, Fh);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(CompPath));
  Dummy := SetStdHandle(-11, 0);
  If R <> 0 Then
  Begin
    Close(F);
    Info('Compiler', 'Impossible de lancer ' + CompPath + ' (erreur ' + IStr(R) + ').');
    Exit;
  End;
  Pid := Res[0];
  T0 := KTicks;
  Cancel := False;
  Repeat
    If Not TestMode Then
    Begin
      DrawAll;
      DrawCompBox(NameOf(Src), T0);
    End;
    Res[0] := 0; Res[1] := 0;
    R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@K), Pid);
    If R <> 129 Then Break;
    If Not TestMode Then
      While KeyWaiting Do
        If GetEvent(False) = kEsc Then
        Begin
          Dummy := DosKillProcess(1, Pid);
          Cancel := True;
        End;
    Dummy := DosSleep(50);
  Until False;
  FgLast := -1;                 { CheckMode remet le rapport de Alt }
  Close(F);
  If IOResult <> 0 Then ;
  If Cancel Then
  Begin
    StatusMsg := 'Compilation abandonn'#130'e.';
    Exit;
  End;
  Ok := Res[1] = 0;
  Summ := '';
  ParseCompOutput(ErrN, D, Ok, Summ);
  If Ok And Not FileExists(Exe) Then
  Begin
    Ok := False;
    If ErrCount = 0 Then AddError(-1, 0, 'Le compilateur n''a pas produit ' + Exe + '.');
  End;
  If Not Ok And (ErrCount = 0) Then AddError(-1, 0, 'Erreur de compilation (code ' + IStr(Res[1]) + ').');
  If Ok Then
  Begin
    LastExe := Exe; LastSrc := UpStr(Src); LastSeq := EditSeq; LastDebug := ForRun And OptDebug; LastDbgOk := Debug;
    K := 0;
    If PrgMem <> Nil Then K := PrgMem^[3];
    CompMsg := NameOf(Src) + ' compil'#130' : ' + IStr(Docs[D].N) + ' lignes, ' + NameOf(Exe) + ' (' +
               IStr((KTicks - T0) Div 100 Div 10) + ',' + IStr(((KTicks - T0) Div 100) Mod 10) + ' s).';
    StatusMsg := CompMsg;
    If ForRun And OptDebug And Not Debug Then StatusMsg := CompMsg + ' Sans d'#130'bogage.';
  End
  Else
  Begin
    LastSeq := -1;
    CompMsg := ErrMsg[1];
  End;
  CompileDoc := Ok;
End;

{ aller a l'erreur I de la liste }
Procedure ShowError(I : LongInt);
Var D : LongInt; S : String;
Begin
  If (I < 1) Or (I > ErrCount) Then Exit;
  ErrIdx := I;
  D := ErrDoc;
  If (D > 0) And Docs[D].Used And (ErrLine[I] >= 0) Then
  Begin
    ActivateDoc(D);
    SelNone;
    Docs[D].CY := MinL(ErrLine[I], Docs[D].N - 1);
    Docs[D].CX := ErrCol[I];
    EnsureVisible;
    S := '';
    If ErrCount > 1 Then S := ' (' + IStr(I) + '/' + IStr(ErrCount) + ', Maj+F3 : suivante)';
    StatusMsg := 'Ligne ' + IStr(ErrLine[I] + 1) + ' : ' + ErrMsg[I] + S;
  End;
  If Not TestMode Then
  Begin
    DrawAll;
    Flush;
    If ErrLine[I] >= 0 Then
      Info('Erreur de compilation', 'Ligne ' + IStr(ErrLine[I] + 1) + ', colonne ' + IStr(ErrCol[I] + 1) + ' :|' + ErrMsg[I])
    Else Info('Erreur de compilation', ErrMsg[I]);
  End;
End;

Procedure CmdCompile(Main : Boolean);
Var D : LongInt;
Begin
  If Main Then D := MainDoc Else D := Cur;
  If D = 0 Then Exit;
  If CompileDoc(D, False) Then
  Begin
    If Not TestMode Then Info('Compiler', CompMsg);
  End
  Else If ErrCount > 0 Then ShowError(1);
End;

Procedure CmdSetMain;
Var Fn : String;
Begin
  Fn := MainFile;
  If (Fn = '') And (Cur > 0) Then Fn := Docs[Cur].Name;
  If FileDlg('D'#130'finir le fichier principal', '*.PAS', Fn, False) Then
  Begin
    MainFile := Fn;
    StatusMsg := 'Fichier principal : ' + MainFile;
  End;
End;

{ ==================================================================== }
{ Partie 16 - Execution, ecran de sortie et debogueur                  }
{ ==================================================================== }

Procedure SaveOutScreen;
Var Cb, R, C : LongInt;
Begin
  Cb := ScrW * ScrH * 2;
  If VioReadCellStr(LongInt(@OutScr), LongInt(@Cb), 0, 0, 0) <> 0 Then ;
  R := 0; C := 0;
  Dummy := VioGetCurPos(LongInt(@R), LongInt(@C), 0);
  OutY := R And $FFFF; OutX := C And $FFFF;
End;

Procedure RestoreOutScreen;
Var Ci : Array[0..3] Of Word;
Begin
  Dummy := VioWrtCellStr(LongInt(@OutScr), ScrW * ScrH * 2, 0, 0, 0);
  Dummy := VioSetCurPos(OutY, OutX, 0);
  Ci[0] := Word(-80); Ci[1] := Word(-100); Ci[2] := 1; Ci[3] := 0;
  Dummy := VioSetCurType(LongInt(@Ci), 0);
  LastCurOn := True; LastCurBig := False; LastCurX := -1;
  ShownOk := False;
End;

Procedure ClearOutScreen;
Var I : LongInt;
Begin
  For I := 0 To ScrW * ScrH - 1 Do OutScr[I] := $0720;
  OutX := 0; OutY := 0;
End;

{ Affichage -> Ecran de sortie (F4) : jusqu'a une touche }
Procedure ViewOutput;
Var K : LongInt;
Begin
  RestoreOutScreen;
  Repeat
    K := GetEvent(True);
  Until (K <> kMouse) Or (MouKind = mkDown) Or (MouKind = mkRight);
  InvalidateScreen;
End;

Function DbgReady : Boolean;
Begin
  DbgReady := DbgMem <> Nil;
End;

Procedure SetBpBitmap;
Var I, L : LongInt;
Begin
  If DbgMem = Nil Then Exit;
  For I := 2048 To 4095 Do DbgMem^[I] := 0;
  For I := 1 To BpCount Do
    If BpDoc[I] = RunDoc Then
    Begin
      L := BpLine[I] + 1;
      If (L > 0) And (L < 65536) Then DbgMem^[2048 + (L Shr 5)] := DbgMem^[2048 + (L Shr 5)] Or (1 Shl (L And 31));
    End;
End;

Procedure UpdateWatches; Forward;

{ attendre la fin du programme ou son arret dans le debogueur }
Procedure WaitChild;
Var R, Pid, St, T : LongInt; Res : Array[0..1] Of LongInt; Asked : Boolean;
Begin
  Asked := False; T := 0;
  Repeat
    Res[0] := 0; Res[1] := 0; Pid := 0;
    R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), ChildPid);
    If R <> 129 Then
    Begin
      ChildEnded := True;
      ChildCode := Res[1];
      Break;
    End;
    If LastDbgOk And (DbgMem <> Nil) And (DbgMem^[4] = 1) Then Break;
    { Ctrl+Maj enfonces : interrompre le programme }
    St := KKbdCtl(0, 0);
    If ((St And ksCtrl) <> 0) And ((St And ksShift) <> 0) Then
    Begin
      If LastDbgOk And (DbgMem <> Nil) Then
      Begin
        DbgMem^[11] := 1;
        If Not Asked Then T := KTicks;
        Asked := True;
        { programme qui n'execute plus d'instruction (attente du clavier) }
        If KTicks - T > 3000 Then
        Begin
          Dummy := DosKillProcess(1, ChildPid);
          Asked := False;
        End;
      End
      Else Dummy := DosKillProcess(1, ChildPid);
    End;
    Dummy := DosSleep(20);
  Until False;
  SaveOutScreen;
  EnsureText;
  FgLast := -1;                 { CheckMode remet le rapport de Alt }
  If ChildEnded Then
  Begin
    ChildPid := 0;
    DbgOn := False;
  End
  Else
  Begin
    DbgOn := True;
    DbgDoc := RunDoc;
    DbgLine := DbgMem^[5] - 1;
    If (DbgDoc > 0) And Docs[DbgDoc].Used Then
    Begin
      ActivateDoc(DbgDoc);
      SelNone;
      Docs[DbgDoc].CY := MinL(DbgLine, Docs[DbgDoc].N - 1);
      Docs[DbgDoc].CX := LeadSpaces(DocLine(DbgDoc, Docs[DbgDoc].CY));
      If Docs[DbgDoc].CX < 0 Then Docs[DbgDoc].CX := 0;
      EnsureVisible;
    End;
    UpdateWatches;
  End;
  FlushKeys;
  InvalidateScreen;
End;

{ fin du programme : message sur l'ecran de sortie }
Procedure ShowEnded;
Var S : String; I : LongInt; Cells : Array[0..MaxCols * 2 - 1] Of Byte;
Begin
  S := 'Programme termin'#130;
  If ChildCode <> 0 Then S := S + ' (code de sortie ' + IStr(ChildCode) + ')';
  S := S + '. Appuyez sur une touche pour revenir '#133' Zero QuickPascal.';
  If TestMode Then Exit;
  RestoreOutScreen;
  For I := 0 To ScrW - 1 Do
  Begin
    If I < Length(S) Then Cells[I * 2] := Ord(S[I + 1]) Else Cells[I * 2] := 32;
    Cells[I * 2 + 1] := $70;
  End;
  Dummy := VioWrtCellStr(LongInt(@Cells), ScrW * 2, ScrH - 1, 0, 0);
  CheckMode;
  Repeat
    I := GetEvent(True);
  Until (I <> kMouse) Or (MouKind = mkDown);
  InvalidateScreen;
End;

{ arreter le programme en cours }
Procedure KillChild;
Var T : LongInt;
Begin
  If ChildPid = 0 Then Exit;
  If (DbgMem <> Nil) And DbgOn Then
  Begin
    DbgMem^[7] := 9;
    DbgMem^[4] := 0;
    T := KTicks;
    While (KTicks - T < 1000) And (DbgMem^[7] = 9) Do Dummy := DosSleep(10);
  End;
  Dummy := DosKillProcess(1, ChildPid);
  T := KTicks;
  ChildEnded := False;
  While KTicks - T < 2000 Do
  Begin
    If DosWaitChild(0, 1, LongInt(@ArgBuf), LongInt(@FailBuf), ChildPid) <> 129 Then Break;
    Dummy := DosSleep(10);
  End;
  ChildPid := 0;
  DbgOn := False;
  SaveOutScreen;
  EnsureText;
  InvalidateScreen;
End;

{ mode : 0 executer, 1 tracer, 2 pas a pas, 3 jusqu'au curseur ;
  Restart : relancer depuis le debut }
Procedure RunProgram(Mode : LongInt; Restart : Boolean);
Var D, R, K : LongInt; Res : Array[0..1] Of LongInt; Old, Dir, Src : String;
Begin
  If Restart And (ChildPid <> 0) Then KillChild;
  If (ChildPid <> 0) And Not DbgOn Then ChildPid := 0;
  If ChildPid = 0 Then
  Begin
    D := MainDoc;
    If D = 0 Then Exit;
    Src := UpStr(DocFileName(D));
    { compiler si le texte a change depuis la derniere compilation }
    If (LastSeq <> EditSeq) Or (LastSrc <> Src) Or (LastDebug <> OptDebug) Or Not FileExists(LastExe) Or
       (UpStr(NameOf(LastExe)) <> 'QP$RUN.EXE') And OptDebug Then
    Begin
      If Not CompileDoc(D, True) Then
      Begin
        If ErrCount > 0 Then ShowError(1);
        Exit;
      End;
    End;
    If (Mode <> 0) And Not LastDbgOk Then
    Begin
      If Not OptDebug Then
        Info('D'#130'bogage', 'Le pas '#133' pas demande l''option D'#130'bogage|(Options -> Indicateurs du compilateur).')
      Else
        Info('D'#130'bogage', 'Ce programme n''a pas pu '#136'tre pr'#130'par'#130' pour le pas '#133' pas.');
      Exit;
    End;
    RunDoc := D;
    If DbgMem <> Nil Then
    Begin
      For K := 0 To 31 Do DbgMem^[K] := 0;
      DbgMem^[0] := $31445051;
      DbgMem^[1] := Mode; DbgMem^[2] := $7FFFFFFF;
      If Mode = 2 Then DbgMem^[1] := 1;     { premiere ligne }
      If Mode = 3 Then DbgMem^[3] := Docs[Cur].CY + 1;
      SetBpBitmap;
    End;
    ClearOutScreen;
    RestoreOutScreen;
    KbdReport(False);
    SetArgs(LastExe, RunArgs);
    Old := CurDir;
    Dir := DirOf(Src);
    If DirExists(Dir) Then GoDir(Dir);
    Res[0] := 0; Res[1] := 0;
    R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(LastExe));
    GoDir(Old);
    If R <> 0 Then
    Begin
      InvalidateScreen;
      Info('Ex'#130'cuter', 'Impossible de lancer ' + LastExe + ' (erreur ' + IStr(R) + ').');
      Exit;
    End;
    ChildPid := Res[0];
    ChildEnded := False;
  End
  Else
  Begin
    { reprise d'un programme arrete }
    DbgMem^[1] := Mode;
    If Mode = 2 Then DbgMem^[2] := DbgMem^[6];
    If Mode = 3 Then DbgMem^[3] := Docs[Cur].CY + 1;
    SetBpBitmap;
    RestoreOutScreen;
    KbdReport(False);
    DbgOn := False;
    DbgMem^[4] := 0;
  End;
  WaitChild;
  If ChildEnded Then ShowEnded;
End;

{ Animer : tracer ligne par ligne jusqu'a une touche }
Procedure Animate;
Var K : LongInt;
Begin
  RunProgram(1, False);
  While DbgOn And (ChildPid <> 0) Do
  Begin
    DrawAll;
    Flush;
    K := 0;
    While K < 30 Do
    Begin
      Dummy := DosSleep(10);
      Inc(K);
      If KeyWaiting Then Break;
    End;
    If KeyWaiting Then
    Begin
      FlushKeys;
      Break;
    End;
    RunProgram(1, False);
  End;
End;

{ Invite de commandes : CMD.EXE dans la meme session (EXIT pour revenir) }
Procedure DosShell;
Var Cmd : String; Res : Array[0..1] Of LongInt; R, I : LongInt; Cells : Array[0..MaxCols * 2 - 1] Of Byte; S : String;
Begin
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  ClearOutScreen;
  RestoreOutScreen;
  S := 'Tapez EXIT pour revenir '#133' Zero QuickPascal.';
  For I := 0 To ScrW - 1 Do
  Begin
    If I < Length(S) Then Cells[I * 2] := Ord(S[I + 1]) Else Cells[I * 2] := 32;
    Cells[I * 2 + 1] := $07;
  End;
  Dummy := VioWrtCellStr(LongInt(@Cells), ScrW * 2, 0, 0, 0);
  Dummy := VioSetCurPos(2, 0, 0);
  KbdReport(False);
  SetArgs(Cmd, '');
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  SaveOutScreen;
  EnsureText;
  FgLast := -1;
  FlushKeys;
  InvalidateScreen;
  If R <> 0 Then Info('Invite de commandes', 'Impossible de lancer ' + Cmd + ' (erreur ' + IStr(R) + ').');
End;

{ ---- points d'arret ---- }

Procedure ToggleBp(D, L : LongInt);
Var I : LongInt;
Begin
  For I := 1 To BpCount Do
    If (BpDoc[I] = D) And (BpLine[I] = L) Then
    Begin
      BpDoc[I] := BpDoc[BpCount]; BpLine[I] := BpLine[BpCount];
      Dec(BpCount);
      SetBpBitmap;
      Exit;
    End;
  If BpCount >= MaxBp Then
  Begin
    Info('Point d''arr'#136't', 'Trop de points d''arr'#136't (' + IStr(MaxBp) + ' au plus).');
    Exit;
  End;
  Inc(BpCount);
  BpDoc[BpCount] := D; BpLine[BpCount] := L;
  SetBpBitmap;
End;

Procedure EditBreakpoints;
Var L, R, B, I : LongInt; Map : Array[0..MaxBp] Of LongInt; S : String;
Begin
  Repeat
    DlgInit(66, 18, 'Points d''arr'#136't');
    DlgHelp := 'DLGPOINTS';
    Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Points d''arr'#136't :');
    L := DlgAdd(ctList, 2, 3, 62, 11, 11, '');
    CList[L] := 0; LCols[0] := 1; LColW[0] := 60;
    ListClear(0);
    For I := 1 To BpCount Do
    Begin
      Map[LCount[0]] := I;
      If Docs[BpDoc[I]].Name = '' Then S := 'SANSNOM.PAS' Else S := NameOf(Docs[BpDoc[I]].Name);
      ListAdd(0, PadR(S, 13) + ZStr(BpLine[I] + 1, 5) + '  ' + Copy(Trim(DocLine(BpDoc[I], BpLine[I])), 1, 38));
    End;
    B := DlgAdd(ctButton, 3, 15, 0, 1, 5, '~Aller');
    CDef[B] := True;
    Dummy := DlgAdd(ctButton, 14, 15, 0, 1, 6, '~Supprimer');
    Dummy := DlgAdd(ctButton, 29, 15, 0, 1, 7, '~Tout supprimer');
    Dummy := DlgAdd(ctButton, 48, 15, 0, 1, idCancel, 'Fermer');
    SetFocus(L);
    R := RunDlg;
    If (LCount[0] > 0) And ((R = 5) Or (R = -L)) Then
    Begin
      I := Map[LSel[0]];
      ActivateDoc(BpDoc[I]);
      Docs[Cur].CY := BpLine[I]; Docs[Cur].CX := 0;
      EnsureVisible;
      R := 0;
    End
    Else If (R = 6) And (LCount[0] > 0) Then
    Begin
      I := Map[LSel[0]];
      ToggleBp(BpDoc[I], BpLine[I]);
    End
    Else If R = 7 Then
    Begin
      BpCount := 0;
      SetBpBitmap;
    End
    Else If R = idHelp Then
    Begin
      ShowHelpTopic(DlgHelp);
      R := 0;
    End;
  Until (R = 0) Or (R = idCancel) Or (BpCount = 0);
  ListClear(0);
End;

{ ---- variables ---- }

{ commande au programme arrete (lire ou ecrire une variable) }
Function DbgCmd(Cmd, K, Idx : LongInt; Var S : String) : LongInt;
Var T : LongInt; P : ^String;
Begin
  DbgCmd := -1;
  If (DbgMem = Nil) Or Not DbgOn Or (ChildPid = 0) Then Exit;
  P := Pointer(LongInt(DbgMem) + 1024);
  If Cmd = 3 Then P^ := S;
  DbgMem^[8] := K; DbgMem^[9] := Idx; DbgMem^[10] := 0;
  DbgMem^[7] := Cmd;
  T := KTicks;
  While (DbgMem^[7] <> 0) And (KTicks - T < 1500) Do Dummy := DosSleep(5);
  If DbgMem^[7] <> 0 Then
  Begin
    DbgMem^[7] := 0;
    Exit;
  End;
  If Cmd = 2 Then S := P^;
  DbgCmd := DbgMem^[10];
End;

{ expression d'un espion : NOM ou NOM[indice] -> variable et indice }
Function ParseWatch(E : String; Var K, Idx : LongInt; Var Err : String) : Boolean;
Var N, I : String; P, Q, J : LongInt;
Begin
  ParseWatch := False;
  E := UpStr(Trim(E));
  P := Pos('[', E);
  Idx := 0;
  If P > 0 Then
  Begin
    Q := Pos(']', E);
    If Q < P Then
    Begin
      Err := 'Expression incorrecte';
      Exit;
    End;
    N := Trim(Copy(E, 1, P - 1));
    I := Trim(Copy(E, P + 1, Q - P - 1));
    Idx := SVal(I, -2147483647);
    If Idx = -2147483647 Then
    Begin
      Err := 'Indice : nombre entier attendu';
      Exit;
    End;
  End
  Else N := E;
  K := -1;
  For J := 0 To GVCount - 1 Do
    If GVName[J] = N Then K := J;
  If K < 0 Then
  Begin
    Err := 'Variable globale inconnue';
    Exit;
  End;
  If (P > 0) And (GVKind[K] < gvArr) Then
  Begin
    Err := 'Ce n''est pas un tableau';
    Exit;
  End;
  If (P = 0) And (GVKind[K] >= gvArr) Then
  Begin
    Err := 'Tableau : pr'#130'ciser l''indice, ex. ' + N + '[1]';
    Exit;
  End;
  ParseWatch := True;
End;

Function EvalWatch(E : String) : String;
Var K, Idx, R : LongInt; S, Err : String;
Begin
  If Not DbgOn Then
  Begin
    EvalWatch := '<programme non arr'#136't'#130'>';
    Exit;
  End;
  Err := '';
  If Not ParseWatch(E, K, Idx, Err) Then
  Begin
    EvalWatch := '<' + Err + '>';
    Exit;
  End;
  S := '';
  R := DbgCmd(2, K, Idx, S);
  Case R Of
    0 : EvalWatch := S;
    3 : EvalWatch := '<indice hors des bornes>';
  Else
    EvalWatch := '<non disponible>';
  End;
End;

Procedure UpdateWatches;
Var I : LongInt;
Begin
  For I := 1 To WatchCount Do WatchVal[I] := Copy(EvalWatch(WatchExpr[I]), 1, 78);
End;

Procedure AddWatch;
Var S : String;
Begin
  S := WordAtCursor;
  If Not AskStr('Espionner une valeur', '~Expression (variable globale, ex. Total ou T[3]) :', S, 50) Then Exit;
  S := Trim(S);
  If S = '' Then Exit;
  If WatchCount >= MaxWatch Then
  Begin
    Info('Espions', 'Trop d''espions (' + IStr(MaxWatch) + ' au plus).');
    Exit;
  End;
  Inc(WatchCount);
  WatchExpr[WatchCount] := Copy(S, 1, 40);
  WatchVal[WatchCount] := Copy(EvalWatch(S), 1, 78);
  WatchVis := True;
  Layout;
End;

Procedure DelWatches;
Var L, R, B, I : LongInt;
Begin
  If WatchCount = 0 Then Exit;
  DlgInit(56, 16, 'Supprimer un espion');
  L := DlgAdd(ctList, 2, 2, 52, 10, 11, '');
  CList[L] := 0; LCols[0] := 1; LColW[0] := 50;
  ListClear(0);
  For I := 1 To WatchCount Do ListAdd(0, WatchExpr[I]);
  B := DlgAdd(ctButton, 4, 13, 0, 1, 5, '~Supprimer');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 19, 13, 0, 1, 6, '~Tout supprimer');
  Dummy := DlgAdd(ctButton, 38, 13, 0, 1, idCancel, 'Annuler');
  SetFocus(L);
  R := RunDlg;
  If (R = 5) Or (R = -L) Then
  Begin
    For I := LSel[0] + 1 To WatchCount - 1 Do
    Begin
      WatchExpr[I] := WatchExpr[I + 1]; WatchVal[I] := WatchVal[I + 1];
    End;
    Dec(WatchCount);
  End
  Else If R = 6 Then WatchCount := 0;
  ListClear(0);
  Layout;
End;

Procedure ModifyValue;
Var S, V, Err, Nm : String; K, Idx, R, Kd : LongInt;
Begin
  If Not DbgOn Then Exit;
  S := WordAtCursor;
  If Not AskStr('Modifier une valeur', '~Variable (globale) :', S, 50) Then Exit;
  Err := '';
  If Not ParseWatch(S, K, Idx, Err) Then
  Begin
    Info('Modifier une valeur', Err + ' : ' + S);
    Exit;
  End;
  V := EvalWatch(S);
  If Not AskStr('Modifier une valeur', 'Nouvelle ~valeur de ' + UpStr(S) + ' :', V, 50) Then Exit;
  V := Trim(V);
  Kd := GVKind[K];
  If Kd >= gvArr Then Kd := Kd - gvArr;
  If (Kd = gvChar) Or (Kd = gvStr) Then
  Begin
    { 'texte' -> texte }
    If (Length(V) >= 2) And (V[1] = '''') And (V[Length(V)] = '''') Then V := Copy(V, 2, Length(V) - 2);
  End
  Else If Kd = gvBool Then
  Begin
    V := UpStr(V);
    If (V <> 'TRUE') And (V <> 'FALSE') Then
    Begin
      Info('Modifier une valeur', 'TRUE ou FALSE attendu.');
      Exit;
    End;
  End;
  R := DbgCmd(3, K, Idx, V);
  If R <> 0 Then Info('Modifier une valeur', 'Valeur refus'#130'e (' + IStr(R) + ').');
  UpdateWatches;
  Nm := '';
End;

Procedure ShowCalls;
Var L, R, B, N, I, P : LongInt; Lines : Array[0..400] Of LongInt;
Begin
  If Not DbgOn Or (DbgMem = Nil) Then Exit;
  DlgInit(56, 17, 'Appels');
  DlgHelp := 'DLGAPPELS';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Routines actives (la plus r'#130'cente en haut) :');
  L := DlgAdd(ctList, 2, 3, 52, 10, 11, '');
  CList[L] := 0; LCols[0] := 1; LColW[0] := 50;
  ListClear(0);
  N := DbgMem^[20];
  If N > 400 Then N := 400;
  For I := N DownTo 1 Do
  Begin
    P := DbgMem^[98 + 2 * I];
    If (P >= 0) And (P <= ProcCount) Then ListAdd(0, ProcName[P]) Else ListAdd(0, '?');
  End;
  If LCount[0] = 0 Then ListAdd(0, ProcName[0]);
  B := DlgAdd(ctButton, 10, 14, 0, 1, idOk, '  OK  ');
  CDef[B] := True;
  Dummy := DlgAdd(ctButton, 22, 14, 0, 1, idHelp, ' ~Aide ');
  SetFocus(L);
  R := RunDlg;
  If R = idHelp Then ShowHelpTopic(DlgHelp);
  ListClear(0);
  If Lines[0] = 0 Then ;
End;

Procedure DrawWatchPane;
Var I, Y, A : LongInt; S : String;
Begin
  If WtY1 < 0 Then Exit;
  If ActPane = 2 Then A := $3F Else A := $30;
  Fill(0, WtY1, ScrW - 1, WtY2, 32, $30);
  Box(0, WtY1, ScrW - 1, WtY2, A, ActPane = 2);
  CenterS(0, ScrW - 1, WtY1, ' Espions ', A);
  Y := WtY1 + 1;
  For I := 1 To WatchCount Do
  Begin
    If Y >= WtY2 Then Break;
    S := WatchExpr[I] + ' : ' + WatchVal[I];
    PutS(2, Y, Copy(S, 1, ScrW - 4), $30);
    Inc(Y);
  End;
End;

{ ==================================================================== }
{ Partie 17 - Aide en ligne                                            }
{ ==================================================================== }
{ Le texte de l'aide est dans le programme (Partie 19, procedures
  HelpData*) : une ligne par appel de H. Une ligne qui commence par #1
  ouvre une rubrique : #1 IDENT | Titre | autres noms (pour F1 sur un
  mot). Dans le texte : #2 ... #3 en gras, #4 texte #5 CIBLE #6 lien
  simple, #7 texte #5 CIBLE #6 lien avec fleches (comme les boutons de
  l'aide de QuickPascal). En tete de chaque rubrique, l'EDI ajoute la
  ligne de navigation (Sommaire, Index, Retour, Notes). }

Const
  MaxTopic = 700;
  MaxLink = 400;
  MaxHist = 40;

Var
  HLines : PLineArr;
  HCount, HCap : LongInt;
  TopicId : Array[0..MaxTopic] Of String[16];
  TopicTitle : Array[0..MaxTopic] Of String[60];
  TopicAlias : Array[0..MaxTopic] Of PStr;
  TopicStart, TopicEnd : Array[0..MaxTopic] Of LongInt;
  TopicCount : LongInt;
  { rubrique affichee }
  HTopic : LongInt;
  HVis, HAtt : PLineArr;          { lignes visibles et leurs attributs }
  HVisN, HVisCap : LongInt;
  HTop : LongInt;                 { premiere ligne visible }
  LkLine, LkX1, LkX2 : Array[1..MaxLink] Of LongInt;
  LkTarget : Array[1..MaxLink] Of String[16];
  LkCount, LkSel : LongInt;
  Hist : Array[1..MaxHist] Of LongInt;
  HistTop : Array[1..MaxHist] Of LongInt;
  HistN : LongInt;
  NotesFile : String;

Procedure H(S : String);
Var NL : PLineArr; NC, I : LongInt;
Begin
  If HCount >= HCap Then
  Begin
    NC := HCap * 2;
    If NC < 1024 Then NC := 1024;
    GetMem(NL, NC * SizeOf(PStr));
    For I := 0 To HCount - 1 Do NL^[I] := HLines^[I];
    If HCap > 0 Then FreeMem(HLines, HCap * SizeOf(PStr));
    HLines := NL; HCap := NC;
  End;
  HLines^[HCount] := NewPStr(S);
  Inc(HCount);
End;

Function HelpLine(I : LongInt) : String;
Begin
  HelpLine := '';
  If (I >= 0) And (I < HCount) Then
    If HLines^[I] <> Nil Then HelpLine := HLines^[I]^;
End;

{ index des rubriques (apres le chargement du texte) }
Procedure HelpIndex;
Var I, P, Q : LongInt; S : String;
Begin
  TopicCount := 0;
  For I := 0 To HCount - 1 Do
  Begin
    S := HelpLine(I);
    If (S <> '') And (S[1] = #1) And (TopicCount < MaxTopic) Then
    Begin
      If TopicCount > 0 Then TopicEnd[TopicCount - 1] := I;
      Delete(S, 1, 1);
      P := Pos('|', S);
      If P = 0 Then P := Length(S) + 1;
      TopicId[TopicCount] := UpStr(Copy(S, 1, P - 1));
      Delete(S, 1, P);
      Q := Pos('|', S);
      If Q = 0 Then Q := Length(S) + 1;
      TopicTitle[TopicCount] := Copy(S, 1, Q - 1);
      Delete(S, 1, Q);
      If S <> '' Then TopicAlias[TopicCount] := NewPStr(',' + UpStr(S) + ',') Else TopicAlias[TopicCount] := Nil;
      TopicStart[TopicCount] := I + 1;
      Inc(TopicCount);
    End;
  End;
  If TopicCount > 0 Then TopicEnd[TopicCount - 1] := HCount;
End;

Function FindTopic(Id : String) : LongInt;
Var I : LongInt;
Begin
  FindTopic := -1;
  Id := UpStr(Trim(Id));
  If Id = '' Then Exit;
  For I := 0 To TopicCount - 1 Do
    If TopicId[I] = Id Then
    Begin
      FindTopic := I;
      Exit;
    End;
  For I := 0 To TopicCount - 1 Do
    If TopicAlias[I] <> Nil Then
      If Pos(',' + Id + ',', TopicAlias[I]^) > 0 Then
      Begin
        FindTopic := I;
        Exit;
      End;
End;

Procedure HVisClear;
Var I : LongInt;
Begin
  For I := 0 To HVisN - 1 Do
  Begin
    FreePStr(HVis^[I]);
    FreePStr(HAtt^[I]);
  End;
  HVisN := 0;
  LkCount := 0;
End;

Procedure HVisAdd(V, A : String);
Var NV, NA : PLineArr; NC, I : LongInt;
Begin
  If HVisN >= HVisCap Then
  Begin
    NC := HVisCap * 2;
    If NC < 256 Then NC := 256;
    GetMem(NV, NC * SizeOf(PStr)); GetMem(NA, NC * SizeOf(PStr));
    For I := 0 To HVisN - 1 Do
    Begin
      NV^[I] := HVis^[I]; NA^[I] := HAtt^[I];
    End;
    If HVisCap > 0 Then
    Begin
      FreeMem(HVis, HVisCap * SizeOf(PStr)); FreeMem(HAtt, HVisCap * SizeOf(PStr));
    End;
    HVis := NV; HAtt := NA; HVisCap := NC;
  End;
  HVis^[HVisN] := NewPStr(V);
  HAtt^[HVisN] := NewPStr(A);
  Inc(HVisN);
End;

{ mise en forme d'une ligne de l'aide }
Procedure HRender(S : String);
Var V, A, T, Tg : String; I, Mode, X1 : LongInt; Bold : Boolean;
Begin
  V := ''; A := ''; Bold := False;
  I := 1;
  While I <= Length(S) Do
  Begin
    Case S[I] Of
      #2 : Bold := True;
      #3 : Bold := False;
      #4, #7 :
        Begin
          Mode := Ord(S[I]);
          T := ''; Tg := '';
          Inc(I);
          While (I <= Length(S)) And (S[I] <> #5) And (S[I] <> #6) Do
          Begin
            T := T + S[I];
            Inc(I);
          End;
          If (I <= Length(S)) And (S[I] = #5) Then
          Begin
            Inc(I);
            While (I <= Length(S)) And (S[I] <> #6) Do
            Begin
              Tg := Tg + S[I];
              Inc(I);
            End;
          End;
          If Tg = '' Then Tg := T;
          X1 := Length(V);
          If Mode = 7 Then
          Begin
            V := V + #17 + T + #16;
            A := A + Chr(aHelpArrow);
            While Length(A) < Length(V) - 1 Do A := A + Chr(aHelpLink);
            A := A + Chr(aHelpArrow);
          End
          Else
          Begin
            V := V + T;
            While Length(A) < Length(V) Do A := A + Chr(aHelpLink);
          End;
          If LkCount < MaxLink Then
          Begin
            Inc(LkCount);
            LkLine[LkCount] := HVisN; LkX1[LkCount] := X1; LkX2[LkCount] := Length(V) - 1;
            LkTarget[LkCount] := UpStr(Tg);
          End;
        End;
    Else
      Begin
        V := V + S[I];
        If Bold Then A := A + Chr(aHelpBold) Else A := A + Chr(aHelp);
      End;
    End;
    Inc(I);
  End;
  HVisAdd(V, A);
End;

Procedure HelpLoadTopic(T : LongInt);
Var I : LongInt;
Begin
  HVisClear;
  HTopic := T;
  HTop := 0; LkSel := 0;
  If (T < 0) Or (T >= TopicCount) Then Exit;
  HRender(#7'Sommaire'#5'SOMMAIRE'#6'  '#7'Index'#5'INDEX'#6'  '#7'Retour'#5'@RETOUR'#6'  '#7'Notes'#5'@NOTES'#6);
  HVisAdd(Spaces(0), '');
  For I := TopicStart[T] To TopicEnd[T] - 1 Do HRender(HelpLine(I));
  If LkCount >= 5 Then LkSel := 5 Else If LkCount > 0 Then LkSel := 1;
End;

Procedure HelpShowIdx(T : LongInt; Push : Boolean);
Begin
  If T < 0 Then Exit;
  If Push And (HTopic >= 0) And (HTopic <> T) Then
  Begin
    If HistN >= MaxHist Then
    Begin
      Move(Hist[2], Hist[1], (MaxHist - 1) * SizeOf(LongInt));
      Move(HistTop[2], HistTop[1], (MaxHist - 1) * SizeOf(LongInt));
      Dec(HistN);
    End;
    Inc(HistN);
    Hist[HistN] := HTopic; HistTop[HistN] := HTop;
  End;
  HelpLoadTopic(T);
  If HelpVis = 0 Then HelpVis := 1;
  ActPane := 1;
  Layout;
End;

Procedure HelpBack;
Var T : LongInt;
Begin
  If HistN = 0 Then Exit;
  T := HistTop[HistN];
  HelpLoadTopic(Hist[HistN]);
  HTop := T;
  Dec(HistN);
End;

Procedure ShowNotes; Forward;

Procedure ShowHelpTopic(Id : String);
Var T : LongInt;
Begin
  T := FindTopic(Id);
  If T < 0 Then
  Begin
    If Not TestMode Then
      Info('Aide', 'Aucune rubrique d''aide pour ' + Id + '.|Voir l''index de l''aide (Aide -> Index).');
    Exit;
  End;
  HelpShowIdx(T, True);
End;

Procedure HelpFollow(Tg : String);
Begin
  If Tg = '@RETOUR' Then HelpBack
  Else If Tg = '@NOTES' Then ShowNotes
  Else ShowHelpTopic(Tg);
End;

Procedure HelpOnCmd(C : LongInt);
Begin
  If FindTopic('M' + IStr(C)) >= 0 Then ShowHelpTopic('M' + IStr(C)) Else ShowHelpTopic('MENUS');
End;

{ F1 : aide sur le mot du curseur }
Procedure HelpOnWord;
Var W : String; T : LongInt;
Begin
  W := WordAtCursor;
  If W = '' Then
  Begin
    ShowHelpTopic('SOMMAIRE');
    Exit;
  End;
  T := FindTopic(W);
  If T < 0 Then
  Begin
    StatusMsg := 'Pas de rubrique pour ' + W + ' : index de l''aide.';
    T := FindTopic('IDX_' + UpCase(W[1]));
    If T < 0 Then T := FindTopic('INDEX');
  End;
  HelpShowIdx(T, True);
End;

{ notes de l'utilisateur (fichier QPNOTES.TXT) }
Procedure ShowNotes;
Var T : LongInt; F : Text; S : String; N : LongInt;
Begin
  T := FindTopic('NOTES');
  If T < 0 Then Exit;
  HelpShowIdx(T, True);
  { lignes du fichier a la suite du texte de la rubrique }
  Assign(F, NotesFile);
  Reset(F);
  If IOResult <> 0 Then Exit;
  N := 0;
  HVisAdd('', '');
  While Not Eof(F) And (N < 500) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    HVisAdd(Copy(S, 1, 76), '');
    Inc(N);
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure DrawHelpPane;
Var R, Y, X, I, A, FA : LongInt; V, At : String;
Begin
  If HlY1 < 0 Then Exit;
  Fill(0, HlY1, ScrW - 1, HlY2, 32, aHelp);
  If ActPane = 1 Then FA := $0F Else FA := $07;
  Box(0, HlY1, ScrW - 1, HlY2, FA, ActPane = 1);
  PutS(1, HlY1, '[' + #254 + ']', FA);
  If HelpVis = 2 Then PutS(ScrW - 4, HlY1, '[' + #18 + ']', FA) Else PutS(ScrW - 4, HlY1, '[' + #24 + ']', FA);
  If (HTopic >= 0) And (HTopic < TopicCount) Then
    CenterS(0, ScrW - 1, HlY1, ' Aide : ' + TopicTitle[HTopic] + ' ', aHelpTitle);
  For R := 0 To HlY2 - HlY1 - 2 Do
  Begin
    I := HTop + R;
    If I >= HVisN Then Break;
    Y := HlY1 + 1 + R;
    If HVis^[I] <> Nil Then V := HVis^[I]^ Else V := '';
    If HAtt^[I] <> Nil Then At := HAtt^[I]^ Else At := '';
    For X := 1 To MinL(Length(V), ScrW - 3) Do
    Begin
      If X <= Length(At) Then A := Ord(At[X]) Else A := aHelp;
      PutC(1 + X, Y, Ord(V[X]), A);
    End;
  End;
  { lien choisi }
  If (LkSel > 0) And (LkSel <= LkCount) And (ActPane = 1) Then
    If (LkLine[LkSel] >= HTop) And (LkLine[LkSel] <= HTop + HlY2 - HlY1 - 2) Then
      For X := LkX1[LkSel] To LkX2[LkSel] Do
        SetAttr(2 + X, HlY1 + 1 + LkLine[LkSel] - HTop, 2 + X, HlY1 + 1 + LkLine[LkSel] - HTop, aHelpSel);
  VScroll(ScrW - 1, HlY1 + 1, HlY2 - 1, HTop, HVisN, $07);
End;

Function HelpRows : LongInt;
Begin
  HelpRows := MaxL(1, HlY2 - HlY1 - 1);
End;

Procedure HelpEnsureLink;
Begin
  If (LkSel < 1) Or (LkSel > LkCount) Then Exit;
  If LkLine[LkSel] < HTop Then HTop := LkLine[LkSel];
  If LkLine[LkSel] >= HTop + HelpRows Then HTop := LkLine[LkSel] - HelpRows + 1;
End;

{ copier le texte de la rubrique (Edition -> Copier dans l'aide) }
Procedure HelpCopy;
Var I : LongInt;
Begin
  ClipSize := 0;
  For I := 2 To HVisN - 1 Do
  Begin
    If HVis^[I] <> Nil Then ClipAddStr(HVis^[I]^);
    ClipAddStr(#13#10);
  End;
  ClipToSystem;
  StatusMsg := 'Texte de la rubrique copi'#130' dans le presse-papiers.';
End;

{ touche dans la fenetre d'aide ; faux si elle n'est pas prise }
Function HelpKey(K : LongInt) : Boolean;
Var I, Best : LongInt; C : Char;
Begin
  HelpKey := True;
  Case K Of
    kEsc :
      Begin
        HelpVis := 0;
        ActPane := 0;
        Layout;
      End;
    kUp : If HTop > 0 Then Dec(HTop);
    kDown : If HTop < HVisN - 1 Then Inc(HTop);
    kPgUp : HTop := MaxL(0, HTop - HelpRows + 1);
    kPgDn : If HTop + HelpRows < HVisN Then HTop := HTop + HelpRows - 1;
    kHome, kCtrlHome : HTop := 0;
    kEnd, kCtrlEnd : HTop := MaxL(0, HVisN - HelpRows);
    kTab, kRight :
      If LkCount > 0 Then
      Begin
        Inc(LkSel);
        If LkSel > LkCount Then LkSel := 1;
        HelpEnsureLink;
      End;
    kShTab, kLeft :
      If LkCount > 0 Then
      Begin
        Dec(LkSel);
        If LkSel < 1 Then LkSel := LkCount;
        HelpEnsureLink;
      End;
    kEnter, kF1 :
      If (LkSel > 0) And (LkSel <= LkCount) Then HelpFollow(LkTarget[LkSel])
      Else If K = kF1 Then ShowHelpTopic('AIDEAIDE');
    kAltF1 : HelpBack;
    kCtrlF1 :
      If HTopic + 1 < TopicCount Then HelpShowIdx(HTopic + 1, True);
  Else
    If (K > 32) And (K < 127) Then
    Begin
      { lettre : lien suivant qui commence par cette lettre }
      C := UpCase(Chr(K));
      Best := 0;
      For I := 1 To LkCount Do
        If (Best = 0) And (I > LkSel) And (HVis^[LkLine[I]] <> Nil) Then
          If UpCase(HVis^[LkLine[I]]^[LkX1[I] + 1 + Ord(HVis^[LkLine[I]]^[LkX1[I] + 1] = #17)]) = C Then Best := I;
      For I := 1 To LkCount Do
        If (Best = 0) And (HVis^[LkLine[I]] <> Nil) Then
          If UpCase(HVis^[LkLine[I]]^[LkX1[I] + 1 + Ord(HVis^[LkLine[I]]^[LkX1[I] + 1] = #17)]) = C Then Best := I;
      If Best > 0 Then
      Begin
        LkSel := Best;
        HelpEnsureLink;
      End;
    End
    Else HelpKey := False;
  End;
End;

{ clic dans l'aide }
Procedure HelpMouse;
Var I, L, X : LongInt;
Begin
  If (MouY = HlY1) And (MouX >= 1) And (MouX <= 3) Then
  Begin
    HelpVis := 0;
    ActPane := 0;
    Layout;
    Exit;
  End;
  If (MouY = HlY1) And (MouX >= ScrW - 4) And (MouX <= ScrW - 2) Then
  Begin
    If HelpVis = 2 Then HelpVis := 1 Else HelpVis := 2;
    Layout;
    Exit;
  End;
  If MouX = ScrW - 1 Then
  Begin
    If MouY <= HlY1 + 1 Then Dummy := Ord(HelpKey(kUp))
    Else If MouY >= HlY2 - 1 Then Dummy := Ord(HelpKey(kDown))
    Else HTop := ((MouY - HlY1 - 1) * HVisN) Div MaxL(1, HlY2 - HlY1 - 2);
    Exit;
  End;
  L := HTop + MouY - HlY1 - 1;
  X := MouX - 2;
  For I := 1 To LkCount Do
    If (LkLine[I] = L) And (X >= LkX1[I]) And (X <= LkX2[I]) Then
    Begin
      LkSel := I;
      { clic sur un lien : le suivre (double clic aussi) }
      HelpFollow(LkTarget[I]);
      Exit;
    End;
End;

{ ==================================================================== }
{ Partie 18 - Rechercher et Modifier                                   }
{ ==================================================================== }
{ Options : respect des majuscules, mot entier, expression reguliere
  simple ( .  *  [abc]  [a-z]  [^abc]  ^  $  \x ). }

Var
  FindStr, ChangeStr : String;
  FindCase, FindWord, FindRegex : Boolean;
  RePat, ReStr : String;
  ReCaseI : Boolean;

Function ReCh(C : Char) : Char;
Begin
  If ReCaseI Then ReCh := UpStr(C)[1] Else ReCh := C;
End;

{ longueur de l'atome du motif a la position I }
Function ReAtomLen(I : LongInt) : LongInt;
Var J : LongInt;
Begin
  If RePat[I] = '\' Then
  Begin
    If I < Length(RePat) Then ReAtomLen := 2 Else ReAtomLen := 1;
  End
  Else If RePat[I] = '[' Then
  Begin
    J := I + 1;
    If (J <= Length(RePat)) And (RePat[J] = '^') Then Inc(J);
    If (J <= Length(RePat)) And (RePat[J] = ']') Then Inc(J);
    While (J <= Length(RePat)) And (RePat[J] <> ']') Do Inc(J);
    If J > Length(RePat) Then ReAtomLen := 1 Else ReAtomLen := J - I + 1;
  End
  Else ReAtomLen := 1;
End;

Function ReAtomMatch(I, L : LongInt; C : Char) : Boolean;
Var J, E : LongInt; Neg, Ok : Boolean; A, B : Char;
Begin
  C := ReCh(C);
  If (L = 2) And (RePat[I] = '\') Then ReAtomMatch := ReCh(RePat[I + 1]) = C
  Else If (L > 2) And (RePat[I] = '[') Then
  Begin
    J := I + 1; E := I + L - 1;
    Neg := RePat[J] = '^';
    If Neg Then Inc(J);
    Ok := False;
    While J < E Do
    Begin
      A := ReCh(RePat[J]);
      If (J + 2 < E) And (RePat[J + 1] = '-') Then
      Begin
        B := ReCh(RePat[J + 2]);
        If (C >= A) And (C <= B) Then Ok := True;
        J := J + 3;
      End
      Else
      Begin
        If C = A Then Ok := True;
        Inc(J);
      End;
    End;
    ReAtomMatch := Ok <> Neg;
  End
  Else If RePat[I] = '.' Then ReAtomMatch := True
  Else ReAtomMatch := ReCh(RePat[I]) = C;
End;

Function ReHere(PI, SI : LongInt; Var EndPos : LongInt) : Boolean;
Var L, K : LongInt;
Begin
  ReHere := False;
  If PI > Length(RePat) Then
  Begin
    EndPos := SI;
    ReHere := True;
    Exit;
  End;
  If (RePat[PI] = '$') And (PI = Length(RePat)) Then
  Begin
    If SI = Length(ReStr) + 1 Then
    Begin
      EndPos := SI;
      ReHere := True;
    End;
    Exit;
  End;
  L := ReAtomLen(PI);
  If (PI + L <= Length(RePat)) And (RePat[PI + L] = '*') Then
  Begin
    K := SI;
    While (K <= Length(ReStr)) And ReAtomMatch(PI, L, ReStr[K]) Do Inc(K);
    While K >= SI Do
    Begin
      If ReHere(PI + L + 1, K, EndPos) Then
      Begin
        ReHere := True;
        Exit;
      End;
      Dec(K);
    End;
    Exit;
  End;
  If (SI <= Length(ReStr)) And ReAtomMatch(PI, L, ReStr[SI]) Then ReHere := ReHere(PI + L, SI + 1, EndPos);
End;

{ cherche Pat dans S a partir de la position From (1..) ; MPos, MLen }
Function MatchIn(S : String; From : LongInt; Var MPos, MLen : LongInt) : Boolean;
Var I, E, P : LongInt; U, F : String; Ok : Boolean;
Begin
  MatchIn := False;
  If FindStr = '' Then Exit;
  If FindRegex Then
  Begin
    RePat := FindStr; ReStr := S; ReCaseI := Not FindCase;
    If (RePat <> '') And (RePat[1] = '^') Then
    Begin
      Delete(RePat, 1, 1);
      If From > 1 Then Exit;
      If ReHere(1, 1, E) Then
      Begin
        MPos := 1; MLen := E - 1;
        MatchIn := True;
      End;
      Exit;
    End;
    For I := From To Length(S) + 1 Do
      If ReHere(1, I, E) Then
      Begin
        If (E > I) Or (I <= Length(S)) Then
        Begin
          Ok := True;
          If FindWord Then
            Ok := ((I = 1) Or Not IsIdCh(S[I - 1])) And ((E > Length(S)) Or Not IsIdCh(S[E]));
          If Ok And (E > I) Then
          Begin
            MPos := I; MLen := E - I;
            MatchIn := True;
            Exit;
          End;
        End;
      End;
    Exit;
  End;
  If FindCase Then
  Begin
    U := S; F := FindStr;
  End
  Else
  Begin
    U := UpStr(S); F := UpStr(FindStr);
  End;
  I := From;
  While I <= Length(U) - Length(F) + 1 Do
  Begin
    P := Pos(F, Copy(U, I, 255));
    If P = 0 Then Exit;
    P := P + I - 1;
    Ok := True;
    If FindWord Then
      Ok := ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(F) > Length(U)) Or Not IsIdCh(U[P + Length(F)]));
    If Ok Then
    Begin
      MPos := P; MLen := Length(F);
      MatchIn := True;
      Exit;
    End;
    I := P + 1;
  End;
End;

{ recherche suivante a partir du curseur ; selectionne le texte trouve }
Function SearchNext(Quiet : Boolean) : Boolean;
Var Y, From, P, L, N, Start : LongInt; S : String;
Begin
  SearchNext := False;
  If (Cur = 0) Or (FindStr = '') Then Exit;
  Y := Docs[Cur].CY;
  From := Docs[Cur].CX + 1;
  If HasSelection And (Docs[Cur].SY = Y) Then From := MaxL(Docs[Cur].SX, Docs[Cur].CX) + 1;
  Start := Y;
  N := 0;
  While N <= Docs[Cur].N Do
  Begin
    S := DocLine(Cur, Y);
    If MatchIn(S, From, P, L) Then
    Begin
      Docs[Cur].SelOn := True;
      Docs[Cur].SY := Y; Docs[Cur].SX := P - 1;
      Docs[Cur].CY := Y; Docs[Cur].CX := P - 1 + L;
      EnsureVisible;
      SearchNext := True;
      Exit;
    End;
    Inc(Y);
    If Y >= Docs[Cur].N Then Y := 0;
    From := 1;
    Inc(N);
  End;
  If Not Quiet Then
  Begin
    If BeepOn Then Dummy := DosBeep(440, 60);
    Info('Rechercher', 'Texte introuvable : ' + FindStr);
  End;
  If Start = 0 Then ;
End;

Function FindDlg(Change : Boolean) : LongInt;
Var E1, E2, C1, C2, C3, B, R : LongInt; S : String;
Begin
  FindDlg := 0;
  S := FindStr;
  If HasSelection And (Docs[Cur].SY = Docs[Cur].CY) Then
    S := Copy(DocLine(Cur, Docs[Cur].CY), MinL(Docs[Cur].SX, Docs[Cur].CX) + 1, Abs(Docs[Cur].CX - Docs[Cur].SX))
  Else If WordAtCursor <> '' Then S := WordAtCursor;
  If Change Then DlgInit(64, 15, 'Modifier') Else DlgInit(64, 12, 'Rechercher');
  If Change Then DlgHelp := 'DLGMODIFIER' Else DlgHelp := 'DLGRECHERCHE';
  Dummy := DlgAdd(ctLabel, 3, 2, 0, 1, 0, '~Rechercher :');
  E1 := DlgAdd(ctEdit, 18, 2, 40, 1, 10, S);
  E2 := 0;
  If Change Then
  Begin
    Dummy := DlgAdd(ctLabel, 3, 4, 0, 1, 0, 'Remplacer ~par :');
    E2 := DlgAdd(ctEdit, 18, 4, 40, 1, 11, ChangeStr);
  End;
  R := 4;
  If Change Then R := 6;
  C1 := DlgAdd(ctCheck, 4, R, 0, 1, 12, '~Majuscules/minuscules');
  If FindCase Then CVal[C1] := 1;
  C2 := DlgAdd(ctCheck, 4, R + 1, 0, 1, 13, 'Mot ~entier');
  If FindWord Then CVal[C2] := 1;
  C3 := DlgAdd(ctCheck, 4, R + 2, 0, 1, 14, 'E~xpression r'#130'guli'#138're');
  If FindRegex Then CVal[C3] := 1;
  If Change Then
  Begin
    B := DlgAdd(ctButton, 3, 12, 0, 1, 5, '~V'#130'rifier');
    CDef[B] := True;
    Dummy := DlgAdd(ctButton, 17, 12, 0, 1, 6, '~Tout modifier');
    Dummy := DlgAdd(ctButton, 35, 12, 0, 1, idCancel, 'Annuler');
    Dummy := DlgAdd(ctButton, 49, 12, 0, 1, idHelp, ' ~Aide ');
  End
  Else
  Begin
    B := DlgAdd(ctButton, 12, 9, 0, 1, idOk, '  OK  ');
    CDef[B] := True;
    Dummy := DlgAdd(ctButton, 24, 9, 0, 1, idCancel, 'Annuler');
    Dummy := DlgAdd(ctButton, 37, 9, 0, 1, idHelp, ' ~Aide ');
  End;
  SetFocus(E1);
  R := RunDlg;
  If R = idHelp Then
  Begin
    ShowHelpTopic(DlgHelp);
    Exit;
  End;
  If (R = 0) Or (R = idCancel) Then Exit;
  FindStr := CText[E1];
  If Change Then ChangeStr := CText[E2];
  FindCase := CVal[C1] <> 0; FindWord := CVal[C2] <> 0; FindRegex := CVal[C3] <> 0;
  FindDlg := R;
End;

Procedure CmdFind;
Begin
  If FindDlg(False) = idOk Then Dummy := Ord(SearchNext(False));
End;

Procedure CmdSelText;
Var W : String;
Begin
  If HasSelection And (Docs[Cur].SY = Docs[Cur].CY) Then
    W := Copy(DocLine(Cur, Docs[Cur].CY), MinL(Docs[Cur].SX, Docs[Cur].CX) + 1, Abs(Docs[Cur].CX - Docs[Cur].SX))
  Else W := WordAtCursor;
  If W = '' Then Exit;
  FindStr := W; FindRegex := False;
  Dummy := Ord(SearchNext(False));
End;

{ remplace la selection (le texte trouve) par ChangeStr }
Procedure ReplaceSel;
Var S : String; Y, X1, X2 : LongInt;
Begin
  Y := Docs[Cur].CY;
  X1 := MinL(Docs[Cur].SX, Docs[Cur].CX); X2 := MaxL(Docs[Cur].SX, Docs[Cur].CX);
  S := DocLine(Cur, Y);
  If Length(S) - (X2 - X1) + Length(ChangeStr) > 255 Then Exit;
  S := Copy(S, 1, X1) + ChangeStr + Copy(S, X2 + 1, 255);
  DocSetLine(Cur, Y, S);
  Docs[Cur].SelOn := False;
  Docs[Cur].CX := X1 + Length(ChangeStr);
End;

Procedure CmdChange;
Var R, N, A, Y, From, P, L : LongInt; Done, Changed : Boolean; S : String;
Begin
  If Docs[Cur].ReadOnly Then Exit;
  R := FindDlg(True);
  If (R <> 5) And (R <> 6) Then Exit;
  If FindStr = '' Then Exit;
  UndoGroup;
  N := 0;
  If R = 6 Then
  Begin
    { Tout modifier : depuis le debut du fichier }
    For Y := 0 To Docs[Cur].N - 1 Do
    Begin
      S := DocLine(Cur, Y); From := 1; Changed := False;
      While MatchIn(S, From, P, L) Do
      Begin
        If Length(S) - L + Length(ChangeStr) > 255 Then Break;
        S := Copy(S, 1, P - 1) + ChangeStr + Copy(S, P + L, 255);
        From := P + Length(ChangeStr);
        If L = 0 Then Inc(From);
        Inc(N);
        Changed := True;
        If From > Length(S) Then Break;
      End;
      If Changed Then DocSetLine(Cur, Y, S);
    End;
    Docs[Cur].SelOn := False;
    EnsureVisible;
  End
  Else
  Begin
    Done := False;
    While Not Done And SearchNext(N = 0) Do
    Begin
      DrawAll;
      Flush;
      A := MsgBox('Modifier', 'Remplacer ce texte ?', '~Remplacer|~Suivant|Annuler');
      Case A Of
        1 :
          Begin
            ReplaceSel;
            Inc(N);
          End;
        2 : ;
      Else
        Done := True;
      End;
    End;
  End;
  UndoGroup;
  StatusMsg := IStr(N) + ' remplacement(s).';
End;

{ ==================================================================== }
{ Partie 19 - Texte de l'aide (engendre, une ligne par appel de H)    }
{ ==================================================================== }

Procedure HelpData1;
Begin
  H(#1'SOMMAIRE|Sommaire');
  H(#2'Zero QuickPascal - Sommaire de l''aide'#3);
  H('');
  H(#2'Utiliser Zero QuickPascal'#3'                '#2'Le langage Pascal'#3);
  H('  '#7'Aide sur l''aide'#5'AIDEAIDE'#6'                        '#7'Structure d''un programme'#5'STRUCTURE'#6);
  H('  '#7'Les menus'#5'MENUS'#6'                              '#7'Mots r'#130'serv'#130's'#5'MOTS'#6);
  H('  '#7'Touches d'''#130'dition'#5'TOUCHESEDIT'#6'                      '#7'Types de donn'#130'es'#5'TYPES'#6);
  H('  '#7'Touches de d'#130'placement'#5'TOUCHESDEPL'#6'                 '#7'Instructions'#5'INSTRUCTIONS'#6);
  H('  '#7'S'#130'lection et presse-papiers'#5'TOUCHESSEL'#6'            '#7'Op'#130'rateurs'#5'OPERATEURS'#6);
  H('  '#7'Fen'#136'tres et souris'#5'FENETRES'#6'                     '#7'Directives de compilation'#5'DIRECTIVES'#6);
  H('  '#7'Compiler un programme'#5'COMPILATION'#6'                ');
  H('  '#7'Ex'#130'cuter et d'#130'boguer'#5'DEBOGAGE'#6'                 '#2'Unit'#130's et routines'#3);
  H('  '#7'Options et QP.INI'#5'OPTIONS'#6'                      '#7'Unit'#130' System'#5'SYSTEM'#6);
  H('                                           '#7'Unit'#130' Crt'#5'CRT'#6);
  H(#2'Divers'#3'                                     '#7'Unit'#130' Dos'#5'DOS'#6);
  H('  '#7'Index alphab'#130'tique'#5'INDEX'#6'                     '#7'Unit'#130' MSGraph'#5'MSGRAPH'#6);
  H('  '#7'Exemples de C:\QP'#5'EXEMPLES'#6'                      '#7'Unit'#130' Printer'#5'PRINTER'#6);
  H('  '#7'Diff'#130'rences avec QuickPascal'#5'LIMITES'#6'           '#7'Couleurs (Crt)'#5'COULEURS'#6);
  H('  '#7'Codes d''erreur d''ex'#130'cution'#5'ERREURS'#6'           ');
  H('  '#7'A propos de Zero QuickPascal'#5'APROPOS'#6'         ');
  H('');
  H('Tab ou les fl'#138'ches choisissent un lien, Entr'#130'e (ou un clic) le suit.');
  H('Alt+F1 revient '#133' la rubrique pr'#130'c'#130'dente ; Echap ferme l''aide.');
  H(#1'AIDEAIDE|Aide sur l''aide');
  H(#2'Aide sur l''aide'#3);
  H('');
  H('L''aide de Zero QuickPascal s''affiche dans une fen'#136'tre en haut de l'''#130'cran,');
  H('au-dessus de la fen'#136'tre d'''#130'dition. Elle est faite de rubriques reli'#130'es');
  H('par des liens : un lien est '#130'crit en blanc, souvent entre deux fl'#138'ches');
  H('comme '#7'Sommaire'#5'SOMMAIRE'#6'.');
  H('');
  H(#2'Pour obtenir de l''aide'#3);
  H('  F1             aide sur le mot sous le curseur (mot r'#130'serv'#130', routine,');
  H('                 type...) ; sans mot connu : l''index');
  H('  Maj+F1         cette rubrique');
  H('  Clic droit     aide sur le mot cliqu'#130' dans l'''#130'diteur');
  H('  F1 dans un     aide sur la commande choisie');
  H('  menu');
  H('  F1 dans une    aide sur la bo'#140'te de dialogue');
  H('  bo'#140'te');
  H('');
  H(#2'Dans la fen'#136'tre d''aide'#3);
  H('  Tab, Maj+Tab   lien suivant, lien pr'#130'c'#130'dent');
  H('  lettre         lien suivant qui commence par cette lettre');
  H('  Entr'#130'e, F1     suivre le lien choisi (ou cliquer dessus)');
  H('  Alt+F1         revenir '#133' la rubrique pr'#130'c'#130'dente (40 rubriques gard'#130'es)');
  H('  Ctrl+F1        rubrique suivante dans l''ordre de l''aide');
  H('  Pg.Pr'#130'c/Suiv   faire d'#130'filer le texte');
  H('  F6             passer '#133' la fen'#136'tre d'''#130'dition (puis revenir '#133' l''aide)');
  H('  Ctrl+F10       agrandir l''aide '#133' tout l'''#130'cran, ou la r'#130'duire (dans');
  H('                 l'''#130'diteur : '#7'Vue -> Agrandir'#5'M309'#6')');
  H('  Echap          fermer l''aide');
  H('');
  H(#2'Boutons de navigation'#3' (en t'#136'te de chaque rubrique)');
  H('  '#7'Sommaire'#5'SOMMAIRE'#6'   les grandes parties de l''aide');
  H('  '#7'Index'#5'INDEX'#6'      tous les mots, de A '#133' Z');
  H('  '#7'Retour'#5'@RETOUR'#6'     la rubrique pr'#130'c'#130'dente');
  H('  '#7'Notes'#5'@NOTES'#6'      vos propres notes (fichier QPNOTES.TXT)');
  H('');
  H('Edition -> Copier, quand la fen'#136'tre d''aide est active, copie le texte de');
  H('la rubrique dans le presse-papiers : un exemple peut ainsi '#136'tre coll'#130);
  H('dans l'''#130'diteur (Maj+Inser).');
  H(#1'NOTES|Notes');
  H(#2'Notes personnelles'#3);
  H('');
  H('Vos notes sont lues dans le fichier QPNOTES.TXT du r'#130'pertoire de travail');
  H('de Zero QuickPascal (C:\QP en g'#130'n'#130'ral). Pour les modifier, ouvrez ce');
  H('fichier par Fichier -> Ouvrir : c''est un texte ordinaire. Ses lignes');
  H('s''affichent ci-dessous.');
  H(#1'APROPOS|A propos de Zero QuickPascal');
  H(#2'Zero QuickPascal'#3);
  H('');
  H('EDI texte d''OS2-Zero, '#133' la fa'#135'on de QuickPascal : '#130'diteur '#133' plusieurs');
  H('fen'#136'tres, compilation par OS2PC (--quickpascal), ex'#130'cution, d'#130'bogueur');
  H('pas '#133' pas, aide en ligne.');
  H('');
  H('Le programme tourne en mode texte (80 x 25) : en session OS/2 plein');
  H(#130'cran comme dans une fen'#136'tre OS/2 du bureau, avec le clavier et la');
  H('souris. C''est un programme OS/2 32 bits (format PE) : la taille des');
  H('sources n''est limit'#130'e que par la m'#130'moire.');
  H('');
  H('(c) 2026 Sylvain Maltais / gladir.com');
  H('');
  H('Voir aussi : '#7'Diff'#130'rences avec QuickPascal'#5'LIMITES'#6);
  H(#1'MENUS|Les menus');
  H(#2'Les menus'#3);
  H('');
  H('Alt seul (en plein '#130'cran) ou Alt+lettre ouvre la barre de menus ; un clic');
  H('sur un titre aussi. Les lettres en blanc choisissent une commande ; F1');
  H('donne l''aide de la commande en surbrillance. Les lettres des menus de');
  H('QuickPascal sont aussi accept'#130'es avec Alt (Alt+F, E, V, S, M, R, D, O, H).');
  H('');
  H('  '#7'Fichier'#5'MENUFICHIER'#6'     nouveau, ouvrir, enregistrer, imprimer, quitter');
  H('  '#7'Edition'#5'MENUEDITION'#6'     annuler, couper, copier, coller');
  H('  '#7'Vue'#5'MENUVUE'#6'         fen'#136'tres, '#130'cran de sortie, espions');
  H('  '#7'Recherche'#5'MENURECHERCHE'#6'   rechercher, modifier, erreurs');
  H('  '#7'Compiler'#5'MENUCOMPILER'#6'    compiler, construire, fichier principal');
  H('  '#7'Ex'#130'cuter'#5'MENUEXECUTER'#6'    ex'#130'cuter, tracer, pas '#133' pas, animer');
  H('  '#7'D'#130'bogage'#5'MENUDEBOGAGE'#6'    appels, points d''arr'#136't, espions');
  H('  '#7'Options'#5'MENUOPTIONS'#6'     affichage, environnement, compilateur');
  H('  '#7'Aide'#5'MENUAIDE'#6'        index, sommaire, rubrique');
  H('');
  H('Dans une fen'#136'tre OS/2 aussi, Alt seul active la barre de menus ;');
  H('Alt+Espace ouvre le menu de la fen'#136'tre.');
  H(#1'MENUFICHIER|Menu Fichier');
  H(#2'Menu Fichier'#3);
  H('');
  H('  '#7'Nouveau'#5'M101'#6'              ouvre une fen'#136'tre d'''#130'dition vide');
  H('  '#7'Ouvrir...'#5'M102'#6'            ouvre un fichier source');
  H('  '#7'Fusionner...'#5'M103'#6'         ins'#138're un fichier au curseur');
  H('  '#7'Enregistrer'#5'M104'#6'          enregistre la fen'#136'tre active');
  H('  '#7'Enregistrer sous...'#5'M105'#6'  enregistre sous un autre nom');
  H('  '#7'Tout enregistrer'#5'M106'#6'     enregistre toutes les fen'#136'tres modifi'#130'es');
  H('  '#7'Imprimer...'#5'M107'#6'          imprime la s'#130'lection ou le fichier');
  H('  '#7'Invite de commandes'#5'M108'#6'  CMD.EXE, retour par EXIT');
  H('  '#7'Quitter'#5'M109'#6'              quitte Zero QuickPascal (Alt+F4)');
  H(#1'MENUEDITION|Menu Edition');
  H(#2'Menu Edition'#3);
  H('');
  H('  '#7'Annuler'#5'M201'#6'          Alt+Retour arri'#138're');
  H('  '#7'Couper'#5'M202'#6'           Maj+Suppr');
  H('  '#7'Copier'#5'M203'#6'           Ctrl+Inser');
  H('  '#7'Coller'#5'M204'#6'           Maj+Inser');
  H('  '#7'Effacer'#5'M205'#6'          Suppr');
  H('  '#7'Tout s'#130'lectionner'#5'M206'#6);
  H('  '#7'Lecture seule'#5'M207'#6);
  H('');
  H('Voir aussi : '#7'S'#130'lection et presse-papiers'#5'TOUCHESSEL'#6);
  H(#1'MENUVUE|Menu Vue');
  H(#2'Menu Vue'#3);
  H('');
  H('  '#7'Source...'#5'M301'#6'                liste des fen'#136'tres ouvertes (F2)');
  H('  '#7'Ecran de sortie'#5'M302'#6'          '#130'cran du programme (F4)');
  H('  '#7'Instruction suivante'#5'M303'#6'     va '#133' la ligne o'#151' le programme est arr'#136't'#130);
  H('  '#7'Fen'#136'tre des espions'#5'M304'#6'      montre ou cache les espions');
  H('  '#7'Fen'#136'tre d''aide'#5'M305'#6'           montre ou cache l''aide');
  H('  '#7'Fen'#136'tre suivante'#5'M306'#6'         F6');
  H('  '#7'Agrandir'#5'M309'#6'                 agrandit ou restaure la fen'#136'tre (Ctrl+F10)');
  H('  '#7'Fermer la fen'#136'tre'#5'M307'#6'        Ctrl+F4');
  H('  '#7'Options...'#5'M308'#6'               couleurs et affichage');
  H(#1'MENURECHERCHE|Menu Recherche');
  H(#2'Menu Recherche'#3);
  H('');
  H('  '#7'Rechercher...'#5'M401'#6'               cherche un texte');
  H('  '#7'Texte s'#130'lectionn'#130#5'M402'#6'           cherche le mot du curseur (Ctrl+\)');
  H('  '#7'R'#130'p'#130'ter la derni'#138're'#5'M403'#6'         F3');
  H('  '#7'Modifier...'#5'M404'#6'                 rechercher et remplacer');
  H('  '#7'Fonction/proc'#130'dure...'#5'M405'#6'       liste des routines du fichier');
  H('  '#7'Erreur suivante'#5'M406'#6'             Maj+F3');
  H('  '#7'Erreur pr'#130'c'#130'dente'#5'M407'#6'           Maj+F4');
  H(#1'MENUCOMPILER|Menu Compiler');
  H(#2'Menu Compiler'#3);
  H('');
  H('  '#7'Compiler le fichier'#5'M501'#6'                 Alt+F9');
  H('  '#7'Construire le fichier principal'#5'M502'#6);
  H('  '#7'Reconstruire le fichier principal'#5'M503'#6);
  H('  '#7'D'#130'finir le fichier principal...'#5'M504'#6);
  H('  '#7'Effacer le fichier principal'#5'M505'#6);
  H('');
  H('Voir aussi : '#7'Compiler un programme'#5'COMPILATION'#6);
  H(#1'MENUEXECUTER|Menu Ex'#130'cuter');
  H(#2'Menu Ex'#130'cuter'#3);
  H('');
  H('  '#7'Red'#130'marrer'#5'M601'#6'                  Maj+F5');
  H('  '#7'Ex'#130'cuter'#5'M602'#6'                    F5');
  H('  '#7'Continuer jusqu''au curseur'#5'M603'#6'  F7');
  H('  '#7'Tracer'#5'M604'#6'                      F8');
  H('  '#7'Pas '#133' pas'#5'M605'#6'                   F10');
  H('  '#7'Animer'#5'M606'#6);
  H('');
  H('Voir aussi : '#7'Ex'#130'cuter et d'#130'boguer'#5'DEBOGAGE'#6);
  H(#1'MENUDEBOGAGE|Menu D'#130'bogage');
  H(#2'Menu D'#130'bogage'#3);
  H('');
  H('  '#7'Appels...'#5'M701'#6'                   routines actives');
  H('  '#7'Point d''arr'#136't...'#5'M702'#6'            F9');
  H('  '#7'Modifier les points d''arr'#136't...'#5'M703'#6);
  H('  '#7'Espionner une valeur...'#5'M704'#6);
  H('  '#7'Modifier une valeur...'#5'M705'#6);
  H(#1'MENUOPTIONS|Menu Options');
  H(#2'Menu Options'#3);
  H('');
  H('  '#7'Affichage...'#5'M801'#6'                     couleurs, tabulations');
  H('  '#7'Environnement...'#5'M802'#6'                 retrait, insertion, signal');
  H('  '#7'Indicateurs du compilateur...'#5'M803'#6'    $R $S $I $V $B $X, d'#130'bogage');
  H('  '#7'R'#130'pertoires...'#5'M804'#6'                   sources, ex'#130'cutables, OS2PC');
  H('  '#7'Arguments du programme...'#5'M805'#6'        ligne de commande');
  H('');
  H('Les options sont gard'#130'es dans QP.INI. Voir '#7'Options et QP.INI'#5'OPTIONS'#6'.');
  H(#1'MENUAIDE|Menu Aide');
  H(#2'Menu Aide'#3);
  H('');
  H('  '#7'Index'#5'M901'#6'                  tous les mots de A '#133' Z');
  H('  '#7'Sommaire'#5'M902'#6'               les parties de l''aide');
  H('  '#7'Rubrique'#5'M903'#6'               aide sur le mot du curseur (F1)');
  H('  '#7'Aide sur l''aide'#5'M904'#6'        Maj+F1');
  H('  '#7'A propos...'#5'M905'#6'            version et auteur');
  H(#1'M101|Fichier -> Nouveau');
  H(#2'Fichier -> Nouveau'#3);
  H('');
  H('Ouvre une nouvelle fen'#136'tre d'''#130'dition vide, nomm'#130'e SANSNOM.PAS jusqu''au');
  H('premier enregistrement. Seize fen'#136'tres peuvent '#136'tre ouvertes en m'#136'me');
  H('temps ; chacune porte un num'#130'ro [n] dans sa barre de titre.');
  H(#1'M102|Fichier -> Ouvrir...');
  H(#2'Fichier -> Ouvrir...'#3);
  H('');
  H('Ouvre un fichier source dans une nouvelle fen'#136'tre (ou active sa fen'#136'tre');
  H('s''il est d'#130'j'#133' ouvert). La bo'#140'te montre les fichiers du r'#130'pertoire');
  H('courant selon le filtre (*.PAS), les r'#130'pertoires et les lecteurs.');
  H('Voir '#7'La bo'#140'te Ouvrir'#5'DLGFICHIER'#6'.');
  H(#1'M103|Fichier -> Fusionner...');
  H(#2'Fichier -> Fusionner...'#3);
  H('');
  H('Ins'#138're le contenu d''un fichier dans la fen'#136'tre active, '#133' la ligne du');
  H('curseur. Annuler (Alt+Retour arri'#138're) retire le texte ins'#130'r'#130'.');
  H(#1'M104|Fichier -> Enregistrer');
  H(#2'Fichier -> Enregistrer'#3);
  H('');
  H('Enregistre la fen'#136'tre active dans son fichier (lignes termin'#130'es par');
  H('CR LF, espaces de fin de ligne retir'#130's). Un fichier sans nom passe par');
  H('Enregistrer sous.');
  H(#1'M105|Fichier -> Enregistrer sous...');
  H(#2'Fichier -> Enregistrer sous...'#3);
  H('');
  H('Enregistre la fen'#136'tre active sous un nouveau nom ; l''extension .PAS est');
  H('ajout'#130'e si elle manque. Un fichier qui existe d'#130'j'#133' n''est remplac'#130);
  H('qu''apr'#138's confirmation.');
  H(#1'M106|Fichier -> Tout enregistrer');
  H(#2'Fichier -> Tout enregistrer'#3);
  H('');
  H('Enregistre toutes les fen'#136'tres modifi'#130'es.');
  H(#1'M107|Fichier -> Imprimer...');
  H(#2'Fichier -> Imprimer...'#3);
  H('');
  H('Imprime le texte s'#130'lectionn'#130' ou toute la fen'#136'tre active sur');
  H('l''imprimante (PRN). Si l''imprimante ne peut pas '#136'tre ouverte, ou si la');
  H('case '#174' Dans le fichier QP.PRN '#175' est coch'#130'e, le texte est '#130'crit dans');
  H('QP.PRN, dans le r'#130'pertoire de travail.');
  H(#1'M108|Fichier -> Invite de commandes');
  H(#2'Fichier -> Invite de commandes'#3);
  H('');
  H('Lance l''interpr'#130'teur de commandes (CMD.EXE, ou celui de COMSPEC) dans la');
  H('m'#136'me session. Tapez EXIT pour revenir '#133' Zero QuickPascal : les fen'#136'tres');
  H('et leur texte sont gard'#130's.');
  H(#1'M109|Fichier -> Quitter');
  H(#2'Fichier -> Quitter'#3);
  H('');
  H('Quitte Zero QuickPascal (Alt+F4). Pour chaque fen'#136'tre modifi'#130'e, une');
  H('bo'#140'te demande s''il faut l''enregistrer. Un programme arr'#136't'#130' dans le');
  H('d'#130'bogueur est termin'#130'.');
  H(#1'M201|Edition -> Annuler');
  H(#2'Edition -> Annuler'#3);
  H('');
  H('Annule la derni'#138're modification de la fen'#136'tre active (Alt+Retour');
  H('arri'#138're). Plusieurs annulations successives remontent l''historique :');
  H('4 000 op'#130'rations sont gard'#130'es, toutes fen'#136'tres confondues. Une frappe');
  H('continue sur une m'#136'me ligne s''annule d''un coup.');
  H(#1'M202|Edition -> Couper');
  H(#2'Edition -> Couper'#3);
  H('');
  H('Retire le texte s'#130'lectionn'#130' et le place dans le presse-papiers');
  H('(Maj+Suppr). Voir '#7'S'#130'lection et presse-papiers'#5'TOUCHESSEL'#6'.');
  H(#1'M203|Edition -> Copier');
  H(#2'Edition -> Copier'#3);
  H('');
  H('Copie le texte s'#130'lectionn'#130' dans le presse-papiers d''OS2-Zero, partag'#130);
  H('avec les autres programmes et le bureau (Ctrl+Inser). Quand la fen'#136'tre');
  H('d''aide est active, Copier prend le texte de la rubrique.');
  H(#1'M204|Edition -> Coller');
  H(#2'Edition -> Coller'#3);
  H('');
  H('Ins'#138're au curseur le texte du presse-papiers (Maj+Inser) ; il remplace');
  H('la s'#130'lection s''il y en a une. Le presse-papiers du syst'#138'me garde 32 Ko ;');
  H('un texte plus long copi'#130' dans Zero QuickPascal est gard'#130' en entier.');
  H(#1'M205|Edition -> Effacer');
  H(#2'Edition -> Effacer'#3);
  H('');
  H('Supprime le texte s'#130'lectionn'#130' sans le copier (Suppr).');
  H(#1'M206|Edition -> Tout s'#130'lectionner');
  H(#2'Edition -> Tout s'#130'lectionner'#3);
  H('');
  H('S'#130'lectionne tout le texte de la fen'#136'tre active.');
  H(#1'M207|Edition -> Lecture seule');
  H(#2'Edition -> Lecture seule'#3);
  H('');
  H('Prot'#138'ge la fen'#136'tre active contre les modifications (R dans la ligne');
  H('d'''#130'tat). Choisir '#133' nouveau la commande retire la protection.');
  H(#1'M301|Vue -> Source...');
  H(#2'Vue -> Source...'#3);
  H('');
  H('Liste les fen'#136'tres d'''#130'dition ouvertes (* : modifi'#130'e) ; Entr'#130'e active la');
  H('fen'#136'tre choisie, Ouvrir... ouvre un autre fichier (F2).');
  H(#1'M302|Vue -> Ecran de sortie');
  H(#2'Vue -> Ecran de sortie'#3);
  H('');
  H('Montre l'''#130'cran du dernier programme ex'#130'cut'#130', tel qu''il l''a laiss'#130' ; une');
  H('touche (ou un clic) revient '#133' l''EDI (F4).');
  H(#1'M303|Vue -> Instruction suivante');
  H(#2'Vue -> Instruction suivante'#3);
  H('');
  H('Quand un programme est arr'#136't'#130' dans le d'#130'bogueur, place le curseur sur la');
  H('ligne qui sera ex'#130'cut'#130'e (en surbrillance).');
  H(#1'M304|Vue -> Fen'#136'tre des espions');
  H(#2'Vue -> Fen'#136'tre des espions'#3);
  H('');
  H('Montre ou cache la fen'#136'tre des espions, en haut de l'''#130'cran. Voir');
  H(#7'Espionner une valeur'#5'M704'#6'.');
  H(#1'M305|Vue -> Fen'#136'tre d''aide');
  H(#2'Vue -> Fen'#136'tre d''aide'#3);
  H('');
  H('Montre ou cache la fen'#136'tre d''aide.');
  H(#1'M306|Vue -> Fen'#136'tre suivante');
  H(#2'Vue -> Fen'#136'tre suivante'#3);
  H('');
  H('Active la fen'#136'tre d'''#130'dition suivante, puis la fen'#136'tre d''aide si elle');
  H('est ouverte (F6).');
  H(#1'M309|Vue -> Agrandir');
  H(#2'Vue -> Agrandir'#3);
  H('');
  H('Au d'#130'marrage, comme dans QuickPascal, la fen'#136'tre d'''#130'dition n''occupe pas');
  H('tout l'''#130'cran : le bureau se voit autour (une ligne sous la barre de');
  H('menus, une colonne '#133' gauche, trois '#133' droite avec l''ombre, deux lignes');
  H('au-dessus de la ligne d'''#130'tat). Agrandir (Ctrl+F10) lui donne tout');
  H('l''espace entre la barre de menus et la ligne d'''#130'tat ; la commande est');
  H('coch'#130'e et la fl'#138'che ['#24'] du cadre devient ['#18'] : choisir '#133' nouveau la');
  H('commande, cliquer sur ['#18'] ou double-cliquer sur la barre de titre rend '#133);
  H('la fen'#136'tre sa taille de d'#130'part. Le choix est gard'#130' dans QP.INI.');
  H('');
  H('Quand la fen'#136'tre d''aide est active, Agrandir lui donne tout l'''#130'cran ou');
  H('la remet au-dessus de l'''#130'diteur. Les espions et l''aide occupent toujours');
  H('toute la largeur ; la fen'#136'tre d'''#130'dition non agrandie garde ses marges');
  H('sous elles.');
  H(#1'M307|Vue -> Fermer la fen'#136'tre');
  H(#2'Vue -> Fermer la fen'#136'tre'#3);
  H('');
  H('Ferme la fen'#136'tre active (Ctrl+F4) ; si son texte a '#130't'#130' modifi'#130', une');
  H('bo'#140'te propose de l''enregistrer. Un clic sur la case ['#254'] du cadre fait de');
  H('m'#136'me.');
  H(#1'M308|Vue -> Options...');
  H(#2'Vue -> Options...'#3);
  H('');
  H('Couleurs de l'''#130'diteur, coloration syntaxique, barres de d'#130'filement et');
  H('tabulations. Voir '#7'La bo'#140'te Affichage'#5'DLGAFFICHAGE'#6'.');
  H(#1'M401|Recherche -> Rechercher...');
  H(#2'Recherche -> Rechercher...'#3);
  H('');
  H('Cherche un texte '#133' partir du curseur, en revenant au d'#130'but du fichier');
  H('apr'#138's la fin. Options : majuscules/minuscules, mot entier, expression');
  H('r'#130'guli'#138're. Voir '#7'La bo'#140'te Rechercher'#5'DLGRECHERCHE'#6'.');
  H(#1'M402|Recherche -> Texte s'#130'lectionn'#130);
  H(#2'Recherche -> Texte s'#130'lectionn'#130#3);
  H('');
  H('Cherche l''occurrence suivante du texte s'#130'lectionn'#130', ou du mot sous le');
  H('curseur (Ctrl+\).');
  H(#1'M403|Recherche -> R'#130'p'#130'ter la derni'#138're');
  H(#2'Recherche -> R'#130'p'#130'ter la derni'#138're recherche'#3);
  H('');
  H('Cherche '#133' nouveau le dernier texte recherch'#130' (F3).');
  H(#1'M404|Recherche -> Modifier...');
  H(#2'Recherche -> Modifier...'#3);
  H('');
  H('Remplace un texte par un autre. V'#130'rifier demande une confirmation pour');
  H('chaque occurrence (Remplacer, Suivant, Annuler) ; Tout modifier remplace');
  H('toutes les occurrences du fichier d''un coup. Annuler (Alt+Retour');
  H('arri'#138're) d'#130'fait l''op'#130'ration. Voir '#7'La bo'#140'te Modifier'#5'DLGMODIFIER'#6'.');
  H(#1'M405|Recherche -> Fonction/proc'#130'dure...');
  H(#2'Recherche -> Fonction/proc'#130'dure...'#3);
  H('');
  H('Liste les proc'#130'dures, fonctions, constructeurs et destructeurs de la');
  H('fen'#136'tre active avec leur num'#130'ro de ligne ; Entr'#130'e place le curseur sur');
  H('la routine choisie.');
  H(#1'M406|Recherche -> Erreur suivante');
  H(#2'Recherche -> Erreur suivante'#3);
  H('');
  H('Apr'#138's une compilation qui a '#130'chou'#130', place le curseur sur l''erreur');
  H('suivante de la liste (Maj+F3).');
  H(#1'M407|Recherche -> Erreur pr'#130'c'#130'dente');
  H(#2'Recherche -> Erreur pr'#130'c'#130'dente'#3);
  H('');
  H('Place le curseur sur l''erreur pr'#130'c'#130'dente (Maj+F4).');
  H(#1'M501|Compiler -> Compiler le fichier');
  H(#2'Compiler -> Compiler le fichier'#3);
  H('');
  H('Compile la fen'#136'tre active par OS2PC --quickpascal et produit');
  H('l''ex'#130'cutable (m'#136'me nom, extension .EXE), dans le r'#130'pertoire du source ou');
  H('celui choisi par '#7'Options -> R'#130'pertoires'#5'M804'#6'. Le texte compil'#130' est');
  H('celui de l'''#130'diteur, m'#136'me s''il n''est pas enregistr'#130'. En cas d''erreur, le');
  H('curseur est plac'#130' sur la ligne et la colonne de l''erreur (Alt+F9).');
  H('Voir '#7'Compiler un programme'#5'COMPILATION'#6'.');
  H(#1'M502|Compiler -> Construire le fichier principal');
  H(#2'Compiler -> Construire le fichier principal'#3);
  H('');
  H('Compile le fichier principal (voir '#7'D'#130'finir le fichier principal'#5'M504'#6')');
  H('ou, s''il n''y en a pas, la fen'#136'tre active.');
  H(#1'M503|Compiler -> Reconstruire le fichier principal');
  H(#2'Compiler -> Reconstruire le fichier principal'#3);
  H('');
  H('Comme Construire, en for'#135'ant une nouvelle compilation. OS2PC compile un');
  H('programme en un seul fichier : il n''y a pas d''unit'#130's '#133' reconstruire.');
  H(#1'M504|Compiler -> D'#130'finir le fichier principal...');
  H(#2'Compiler -> D'#130'finir le fichier principal...'#3);
  H('');
  H('Choisit le fichier compil'#130' et ex'#130'cut'#130' par Construire, Ex'#130'cuter, Tracer');
  H('et Pas '#133' pas, quelle que soit la fen'#136'tre active.');
  H(#1'M505|Compiler -> Effacer le fichier principal');
  H(#2'Compiler -> Effacer le fichier principal'#3);
  H('');
  H('Oublie le fichier principal : la fen'#136'tre active est '#133' nouveau compil'#130'e');
  H('et ex'#130'cut'#130'e.');
  H(#1'M601|Ex'#130'cuter -> Red'#130'marrer');
  H(#2'Ex'#130'cuter -> Red'#130'marrer'#3);
  H('');
  H('Termine le programme en cours (s''il est arr'#136't'#130' dans le d'#130'bogueur), le');
  H('recompile si le texte a chang'#130', puis l''ex'#130'cute depuis le d'#130'but (Maj+F5).');
  H(#1'M602|Ex'#130'cuter -> Ex'#130'cuter');
  H(#2'Ex'#130'cuter -> Ex'#130'cuter'#3);
  H('');
  H('Compile le programme si le texte a chang'#130' depuis la derni'#138're');
  H('compilation, puis l''ex'#130'cute ; un programme arr'#136't'#130' dans le d'#130'bogueur');
  H('continue jusqu''au point d''arr'#136't suivant ou jusqu'''#133' la fin (F5). L'''#130'cran');
  H('de sortie est montr'#130' pendant l''ex'#130'cution ; '#133' la fin, une touche revient');
  H(#133' l''EDI. Ctrl+Maj enfonc'#130's ensemble interrompent le programme.');
End;

Procedure HelpData2;
Begin
  H(#1'M603|Ex'#130'cuter -> Continuer jusqu''au curseur');
  H(#2'Ex'#130'cuter -> Continuer jusqu''au curseur'#3);
  H('');
  H('Ex'#130'cute le programme jusqu'''#133' la ligne du curseur (ou jusqu'''#133' un point');
  H('d''arr'#136't rencontr'#130' avant) (F7).');
  H(#1'M604|Ex'#130'cuter -> Tracer');
  H(#2'Ex'#130'cuter -> Tracer'#3);
  H('');
  H('Ex'#130'cute la ligne suivante, en entrant dans les proc'#130'dures et fonctions');
  H('appel'#130'es (F8). Au premier appel, le programme est lanc'#130' et s''arr'#136'te sur');
  H('sa premi'#138're instruction.');
  H(#1'M605|Ex'#130'cuter -> Pas '#133' pas');
  H(#2'Ex'#130'cuter -> Pas '#133' pas'#3);
  H('');
  H('Ex'#130'cute la ligne suivante ; une proc'#130'dure appel'#130'e est ex'#130'cut'#130'e en');
  H('entier, sans s''y arr'#136'ter (F10).');
  H(#1'M606|Ex'#130'cuter -> Animer');
  H(#2'Ex'#130'cuter -> Animer'#3);
  H('');
  H('Trace le programme ligne par ligne automatiquement, en montrant chaque');
  H('ligne ex'#130'cut'#130'e ; une touche arr'#136'te l''animation.');
  H(#1'M701|D'#130'bogage -> Appels...');
  H(#2'D'#130'bogage -> Appels...'#3);
  H('');
  H('Montre la pile des appels : les proc'#130'dures et fonctions actives, la plus');
  H('r'#130'cente en haut, jusqu''au programme principal.');
  H(#1'M702|D'#130'bogage -> Point d''arr'#136't...');
  H(#2'D'#130'bogage -> Point d''arr'#136't...'#3);
  H('');
  H('Place un point d''arr'#136't sur la ligne du curseur, ou le retire (F9). La');
  H('ligne s''affiche en rouge ; le programme s''arr'#136'tera avant de l''ex'#130'cuter.');
  H(#1'M703|D'#130'bogage -> Modifier les points d''arr'#136't...');
  H(#2'D'#130'bogage -> Modifier les points d''arr'#136't...'#3);
  H('');
  H('Liste les points d''arr'#136't (fichier, ligne, texte) : Aller place le');
  H('curseur dessus, Supprimer retire le point choisi, Tout supprimer les');
  H('retire tous.');
  H(#1'M704|D'#130'bogage -> Espionner une valeur...');
  H(#2'D'#130'bogage -> Espionner une valeur...'#3);
  H('');
  H('Ajoute une expression '#133' la fen'#136'tre des espions : le nom d''une variable');
  H('globale du programme, ou un '#130'l'#130'ment de tableau (T[3]). Les valeurs sont');
  H('relues '#133' chaque arr'#136't du programme. Un double clic dans la fen'#136'tre des');
  H('espions (ou Suppr) permet d''en retirer.');
  H('Voir '#7'Ex'#130'cuter et d'#130'boguer'#5'DEBOGAGE'#6'.');
  H(#1'M705|D'#130'bogage -> Modifier une valeur...');
  H(#2'D'#130'bogage -> Modifier une valeur...'#3);
  H('');
  H('Change la valeur d''une variable globale (ou d''un '#130'l'#130'ment de tableau)');
  H('pendant que le programme est arr'#136't'#130'. Les cha'#140'nes et les caract'#138'res');
  H('s'''#130'crivent avec ou sans apostrophes ; un bool'#130'en vaut TRUE ou FALSE.');
  H(#1'M801|Options -> Affichage...');
  H(#2'Options -> Affichage...'#3);
  H('');
  H('Voir '#7'La bo'#140'te Affichage'#5'DLGAFFICHAGE'#6'.');
  H(#1'M802|Options -> Environnement...');
  H(#2'Options -> Environnement...'#3);
  H('');
  H('Voir '#7'La bo'#140'te Environnement'#5'DLGENV'#6'.');
  H(#1'M803|Options -> Indicateurs du compilateur...');
  H(#2'Options -> Indicateurs du compilateur...'#3);
  H('');
  H('Voir '#7'La bo'#140'te Indicateurs du compilateur'#5'DLGCOMPIL'#6'.');
  H(#1'M804|Options -> R'#130'pertoires...');
  H(#2'Options -> R'#130'pertoires...'#3);
  H('');
  H('Voir '#7'La bo'#140'te R'#130'pertoires'#5'DLGREP'#6'.');
  H(#1'M805|Options -> Arguments du programme...');
  H(#2'Options -> Arguments du programme...'#3);
  H('');
  H('Ligne de commande pass'#130'e au programme ex'#130'cut'#130' (lue par ParamStr et');
  H('ParamCount).');
  H(#1'M901|Aide -> Index');
  H(#2'Aide -> Index'#3);
  H('');
  H('Montre l'''#7'index alphab'#130'tique'#5'INDEX'#6' de l''aide.');
  H(#1'M902|Aide -> Sommaire');
  H(#2'Aide -> Sommaire'#3);
  H('');
  H('Montre le '#7'sommaire'#5'SOMMAIRE'#6' de l''aide.');
  H(#1'M903|Aide -> Rubrique');
  H(#2'Aide -> Rubrique'#3);
  H('');
  H('Montre la rubrique du mot sous le curseur (F1) : mot r'#130'serv'#130', type,');
  H('routine des unit'#130's System, Crt, Dos, MSGraph ou Printer.');
  H(#1'M904|Aide -> Aide sur l''aide');
  H(#2'Aide -> Aide sur l''aide'#3);
  H('');
  H('Voir '#7'Aide sur l''aide'#5'AIDEAIDE'#6'.');
  H(#1'M905|Aide -> A propos...');
  H(#2'Aide -> A propos de Zero QuickPascal...'#3);
  H('');
  H('Version de Zero QuickPascal et auteur. Voir '#7'A propos'#5'APROPOS'#6'.');
  H(#1'DLGFICHIER|La bo'#140'te Ouvrir');
  H(#2'La bo'#140'te Ouvrir (et Enregistrer sous, Fusionner)'#3);
  H('');
  H('  Nom du fichier    un nom, un chemin complet ou un filtre (*.PAS) ;');
  H('                    un nom de r'#130'pertoire y passe');
  H('  Fichiers          fichiers du r'#130'pertoire courant (en colonnes) ;');
  H('                    choisir un fichier met son nom dans le champ,');
  H('                    Entr'#130'e ou un double clic l''ouvre');
  H('  R'#130'pertoires       .. remonte d''un niveau ; [-C-] change de lecteur');
  H('');
  H('Tab passe d''une partie '#133' l''autre ; Alt+lettre va au champ de cette');
  H('lettre.');
  H(#1'DLGSOURCE|La bo'#140'te Source');
  H(#2'La bo'#140'te Source'#3);
  H('');
  H('Liste des fen'#136'tres ouvertes. Entr'#130'e ou OK active la fen'#136'tre choisie.');
  H(#1'DLGIMPRIMER|La bo'#140'te Imprimer');
  H(#2'La bo'#140'te Imprimer'#3);
  H('');
  H('Texte s'#130'lectionn'#130' ou fen'#136'tre active ; la case '#174' Dans le fichier QP.PRN '#175);
  H(#130'crit le texte dans un fichier au lieu de l''imprimante.');
  H(#1'DLGAFFICHAGE|La bo'#140'te Affichage');
  H(#2'La bo'#140'te Affichage'#3);
  H('');
  H('  El'#130'ment             texte normal, mots r'#130'serv'#130's, cha'#140'nes,');
  H('                      commentaires, nombres, directives');
  H('  Couleur du texte    couleur de l'''#130'l'#130'ment choisi (fond bleu)');
  H('  Coloration syntaxique   couleurs selon le langage, ou texte uni');
  H('  Barres de d'#130'filement    barres '#133' droite et en bas de l'''#130'diteur');
  H('  Tabulations         largeur d''une tabulation (1 '#133' 16)');
  H(#1'DLGENV|La bo'#140'te Environnement');
  H(#2'La bo'#140'te Environnement'#3);
  H('');
  H('  Retrait automatique   Entr'#130'e aligne la nouvelle ligne sur la');
  H('                        pr'#130'c'#130'dente ; Retour arri'#138're dans le retrait');
  H('                        recule au retrait pr'#130'c'#130'dent');
  H('  Mode insertion        au d'#130'marrage (Inser bascule ensuite)');
  H('  Enregistrer avant de compiler   enregistre la fen'#136'tre compil'#130'e');
  H('  Signal sonore         bip quand une recherche '#130'choue');
  H(#1'DLGCOMPIL|La bo'#140'te Indicateurs du compilateur');
  H(#2'La bo'#140'te Indicateurs du compilateur'#3);
  H('');
  H('  Bornes ($R)          v'#130'rification des indices et des intervalles');
  H('  Pile ($S)            v'#130'rification de la pile');
  H('  Entr'#130'es/sorties ($I) erreur d''ex'#130'cution si une E/S '#130'choue');
  H('  Cha'#140'nes var ($V)     contr'#147'le strict des cha'#140'nes en param'#138'tre Var');
  H('  Eval. compl'#138'te ($B)  '#130'value enti'#138'rement les expressions bool'#130'ennes');
  H('  Syntaxe '#130'tendue ($X) fonctions appel'#130'es comme des proc'#130'dures');
  H('  D'#130'bogage             pr'#130'pare le programme pour Tracer, Pas '#133' pas,');
  H('                       les points d''arr'#136't et les espions');
  H('  Avertissements (-w)  messages d''avertissement d''OS2PC');
  H('  OS/2 PE / OS/2 LX    format de l''ex'#130'cutable : PE d''OS2-Zero, ou LX');
  H('                       (qui tourne aussi sur un OS/2 d''origine)');
  H('  Symboles             symboles conditionnels pour {$IFDEF}');
  H('');
  H('Les directives choisies sont plac'#130'es en t'#136'te du texte compil'#130' ; celles');
  H(#130'crites dans le source ont priorit'#130'. OS2PC est toujours appel'#130' avec');
  H('--quickpascal (unit'#130' MSGraph, type CSTRING).');
  H(#1'DLGREP|La bo'#140'te R'#130'pertoires');
  H(#2'La bo'#140'te R'#130'pertoires'#3);
  H('');
  H('  Sources        r'#130'pertoire de d'#130'part de Zero QuickPascal');
  H('  Ex'#130'cutables    o'#151' '#130'crire les .EXE (vide : '#133' c'#147't'#130' du source)');
  H('  Compilateur    chemin de OS2PC.EXE (C:\OS2PC.EXE par d'#130'faut)');
  H(#1'DLGFONCTION|La bo'#140'te Fonction/proc'#130'dure');
  H(#2'La bo'#140'te Fonction/proc'#130'dure'#3);
  H('');
  H('Routines du fichier, avec leur genre et leur ligne. La routine qui');
  H('contient le curseur est choisie d''avance.');
  H(#1'DLGRECHERCHE|La bo'#140'te Rechercher');
  H(#2'La bo'#140'te Rechercher'#3);
  H('');
  H('  Rechercher               texte cherch'#130' (le mot du curseur d''avance)');
  H('  Majuscules/minuscules    distingue A et a');
  H('  Mot entier               ne trouve pas le texte dans un mot plus long');
  H('  Expression r'#130'guli'#138're     . un caract'#138're   * r'#130'p'#138'te ce qui pr'#130'c'#138'de');
  H('                           [abc] [a-z] [^0-9] un caract'#138're d''un');
  H('                           ensemble   ^ d'#130'but de ligne   $ fin de ligne');
  H('                           \x le caract'#138're x lui-m'#136'me');
  H('');
  H('Exemple : ^ *Procedure trouve les lignes qui commencent par Procedure.');
  H(#1'DLGMODIFIER|La bo'#140'te Modifier');
  H(#2'La bo'#140'te Modifier'#3);
  H('');
  H('Comme '#7'Rechercher'#5'DLGRECHERCHE'#6', avec le texte de remplacement.');
  H('V'#130'rifier : confirmation pour chaque occurrence. Tout modifier : toutes');
  H('les occurrences du fichier.');
  H(#1'DLGPOINTS|La bo'#140'te Points d''arr'#136't');
  H(#2'La bo'#140'te Points d''arr'#136't'#3);
  H('');
  H('Liste des points d''arr'#136't : Aller, Supprimer, Tout supprimer.');
  H(#1'DLGAPPELS|La bo'#140'te Appels');
  H(#2'La bo'#140'te Appels'#3);
  H('');
  H('Routines actives au point d''arr'#136't, la plus r'#130'cente en haut.');
  H(#1'TOUCHESEDIT|Touches d'''#130'dition');
  H(#2'Touches d'''#130'dition'#3);
  H('');
  H('  Inser, Ctrl+V          insertion ou refrappe (O dans la ligne d'''#130'tat)');
  H('  Retour arri'#138're, Ctrl+H supprime le caract'#138're '#133' gauche');
  H('  Suppr, Ctrl+G          supprime le caract'#138're sous le curseur, ou la');
  H('                         s'#130'lection');
  H('  Ctrl+T                 supprime le mot '#133' droite');
  H('  Ctrl+Y                 supprime la ligne (copi'#130'e dans le presse-papiers)');
  H('  Ctrl+Q Y               supprime jusqu'''#133' la fin de la ligne');
  H('  Ctrl+N                 ins'#138're une ligne sous le curseur');
  H('  Entr'#130'e                 coupe la ligne (retrait automatique)');
  H('  Tab, Maj+Tab           tabulation ; avec une s'#130'lection : d'#130'cale les');
  H('                         lignes '#133' droite ou '#133' gauche');
  H('  Ctrl+P                 caract'#138're de contr'#147'le litt'#130'ral');
  H('  Alt+Retour arri'#138're     annuler');
  H('  Ctrl+K 0..3            place un signet ; Ctrl+Q 0..3 y revient');
  H('');
  H('Voir aussi : '#7'D'#130'placement'#5'TOUCHESDEPL'#6' '#7'S'#130'lection'#5'TOUCHESSEL'#6);
  H(#1'TOUCHESDEPL|Touches de d'#130'placement');
  H(#2'Touches de d'#130'placement'#3);
  H('');
  H('  Fl'#138'ches ou Ctrl+S D E X     caract'#138're, ligne');
  H('  Ctrl+Gauche/Droite, Ctrl+A F  mot pr'#130'c'#130'dent, mot suivant');
  H('  D'#130'but, Fin                  d'#130'but (retrait) et fin de la ligne');
  H('  Pg.Pr'#130'c, Pg.Suiv, Ctrl+R C  page pr'#130'c'#130'dente, page suivante');
  H('  Ctrl+D'#130'but, Ctrl+Fin        d'#130'but et fin du fichier');
  H('  Ctrl+Q R, Ctrl+Q C          d'#130'but et fin du fichier');
  H('  Ctrl+Haut/Bas, Ctrl+W Z     fait d'#130'filer d''une ligne');
  H('  Ctrl+Pg.Pr'#130'c/Suiv           page '#133' gauche, page '#133' droite');
  H('  Ctrl+Q E, Ctrl+Q X          haut et bas de la fen'#136'tre');
  H(#1'TOUCHESSEL|S'#130'lection et presse-papiers');
  H(#2'S'#130'lection et presse-papiers'#3);
  H('');
  H('  Maj+fl'#138'ches, Maj+D'#130'but/Fin,  '#130'tendent la s'#130'lection');
  H('  Maj+Pg.Pr'#130'c/Suiv');
  H('  Clic et glisser              s'#130'lectionne '#133' la souris (plein '#130'cran)');
  H('  Maj+clic                     '#130'tend la s'#130'lection jusqu''au clic');
  H('  Double clic                  s'#130'lectionne un mot');
  H('  Maj+Suppr                    couper');
  H('  Ctrl+Inser                   copier');
  H('  Maj+Inser                    coller');
  H('  Suppr                        effacer la s'#130'lection');
  H('');
  H('Le presse-papiers est celui d''OS2-Zero : un texte copi'#130' dans un autre');
  H('programme (ou sur le bureau) se colle dans Zero QuickPascal, et');
  H('inversement. En plein '#130'cran comme dans une fen'#136'tre OS/2, le syst'#138'me');
  H('garde Ctrl+Inser et Maj+Inser pour son propre marquage et son collage');
  H('(le texte coll'#130' arrive comme s''il '#130'tait tap'#130') : utilisez alors le menu');
  H('Edition pour copier et coller la s'#130'lection de l'''#130'diteur. Pendant un');
  H('collage tap'#130', le retrait automatique est suspendu.');
  H(#1'FENETRES|Fen'#136'tres et souris');
  H(#2'Fen'#136'tres et souris'#3);
  H('');
  H('L'''#130'cran a 80 colonnes et 25 lignes : la barre de menus en haut, la');
  H('ligne d'''#130'tat en bas ; entre les deux, la fen'#136'tre des espions, la');
  H('fen'#136'tre d''aide et la fen'#136'tre d'''#130'dition active. Au d'#130'marrage, la');
  H('fen'#136'tre d'''#130'dition laisse voir le bureau autour d''elle ; '#7'Vue -> Agrandir'#5'M309'#6);
  H('(Ctrl+F10) lui donne tout l''espace.');
  H('');
  H(#2'Souris'#3);
  H('  clic sur un titre de menu     ouvre le menu');
  H('  clic dans le texte            place le curseur');
  H('  ['#254'] du cadre                  ferme la fen'#136'tre');
  H('  ['#24'] du cadre                  agrandit la fen'#136'tre d'''#130'dition');
  H('  ['#18'] du cadre                  lui rend sa taille de d'#130'part');
  H('  double-clic sur le titre      agrandit ou restaure la fen'#136'tre');
  H('  barres de d'#130'filement          font d'#130'filer le texte');
  H('  indications de la ligne       <F1=Aide>, <F5=Ex'#130'cuter>... : comme');
  H('  d'''#130'tat                        la touche');
  H('  clic droit                    aide sur le mot');
  H('');
  H('En plein '#130'cran, la fl'#138'che de la souris est un caract'#138're en couleurs');
  H('invers'#130'es ; dans une fen'#136'tre OS/2, c''est le pointeur du bureau. Dans');
  H('une fen'#136'tre OS/2, la console ne signale que les enfoncements des');
  H('boutons : un clic choisit, mais le glisser n''est pas possible.');
  H('');
  H(#2'Plein '#130'cran et fen'#136'tre'#3);
  H('Zero QuickPascal s''ouvre dans la session de la commande qui le lance :');
  H(#174' Invite de commandes OS/2 '#175' (plein '#130'cran) ou '#174' Fen'#136'tre OS/2 '#175'. Dans');
  H('une fen'#136'tre, Alt seul et F10 arrivent '#133' l''EDI ; le bureau garde');
  H('Maj+Haut/Bas (d'#130'filement de l''historique de la fen'#136'tre).');
  H(#1'OPTIONS|Options et QP.INI');
  H(#2'Options et QP.INI'#3);
  H('');
  H('Les options des bo'#140'tes du menu Options sont '#130'crites dans QP.INI, '#133' c'#147't'#130);
  H('de QP.EXE ou, si ce r'#130'pertoire est en lecture seule, dans le r'#130'pertoire');
  H('de travail. Le r'#130'pertoire de travail (fichiers temporaires QP$TMP.PAS,');
  H('QP$ERR.TXT, QP$RUN.EXE) est C:\QP s''il est inscriptible, sinon le');
  H('r'#130'pertoire courant, sinon D:\.');
  H(#1'COMPILATION|Compiler un programme');
  H(#2'Compiler un programme'#3);
  H('');
  H('Zero QuickPascal appelle le compilateur d''OS2-Zero :');
  H('');
  H('  OS2PC --quickpascal -COS2 [-w] [-Dsymboles] QP$TMP.PAS PROGRAMME.EXE');
  H('');
  H('QP$TMP.PAS est une copie du texte de l'''#130'diteur, avec les directives des');
  H(#7'options du compilateur'#5'DLGCOMPIL'#6' en t'#136'te (et le code du d'#130'bogueur pour');
  H('Ex'#130'cuter, Tracer et Pas '#133' pas). Une bo'#140'te montre l''avancement ('#130'tape,');
  H('nombre de lignes) ; Echap abandonne.');
  H('');
  H('Les messages d''OS2PC sont lus : le curseur va sur la ligne de la');
  H('premi'#138're erreur et sur l''identificateur en cause ; Maj+F3 et Maj+F4');
  H('passent d''une erreur '#133' l''autre. OS2PC compile un programme en un seul');
  H('fichier : les unit'#130's de l''utilisateur (Uses MonUnite) ne sont pas');
  H('prises en charge, seules les unit'#130's de la biblioth'#138'que le sont');
  H('('#7'System'#5'SYSTEM'#6', '#7'Crt'#5'CRT'#6', '#7'Dos'#5'DOS'#6', '#7'MSGraph'#5'MSGRAPH'#6', '#7'Printer'#5'PRINTER'#6').');
  H('');
  H('Un programme qui emploie MSGraph ouvre une fen'#136'tre graphique sur le');
  H('bureau d''OS2-Zero (biblioth'#138'que W32GUI) : lanc'#130' d''une session plein');
  H(#130'cran, revenez au bureau (Ctrl+Echap) pour la voir.');
  H(#1'DEBOGAGE|Ex'#130'cuter et d'#130'boguer');
  H(#2'Ex'#130'cuter et d'#130'boguer'#3);
  H('');
  H('  F5          ex'#130'cuter (ou continuer)');
  H('  Maj+F5      red'#130'marrer depuis le d'#130'but');
  H('  F8          tracer : ligne suivante, en entrant dans les routines');
  H('  F10         pas '#133' pas : ligne suivante, routines ex'#130'cut'#130'es d''un coup');
  H('  F7          continuer jusqu''au curseur');
  H('  F9          poser ou retirer un point d''arr'#136't');
  H('  F4          '#130'cran de sortie');
  H('  Ctrl+Maj    interrompre le programme (il s''arr'#136'te sur la ligne en');
  H('              cours s''il a '#130't'#130' compil'#130' avec le d'#130'bogage)');
  H('');
  H('La ligne qui sera ex'#130'cut'#130'e s''affiche en surbrillance, les points');
  H('d''arr'#136't en rouge. Les '#7'espions'#5'M704'#6' montrent la valeur des variables');
  H('globales '#133' chaque arr'#136't ; '#7'Modifier une valeur'#5'M705'#6' les change ;');
  H(#7'Appels'#5'M701'#6' montre les routines actives.');
  H('');
  H(#2'Comment cela fonctionne'#3);
  H('Avec l''option D'#130'bogage (Options -> Indicateurs du compilateur), une copie');
  H('du programme est compil'#130'e avec un appel au d'#130'bogueur devant la premi'#138're');
  H('instruction de chaque ligne. Le programme et Zero QuickPascal se parlent');
  H('par une m'#130'moire partag'#130'e (\SHAREMEM\QPDEBUG.MEM). Cons'#130'quences :');
  H('  - l''arr'#136't se fait ligne par ligne (pas dans une expression) ;');
  H('  - les espions ne voient que les variables globales simples (entiers,');
  H('    r'#130'els, caract'#138'res, bool'#130'ens, cha'#140'nes, '#130'num'#130'rations et tableaux '#133);
  H('    une dimension de ces types) ;');
  H('  - une instruction Case, un bloc Asm et une section Except ne sont pas');
  H('    d'#130'coup'#130's en lignes.');
  H('Construire (menu Compiler) produit toujours un ex'#130'cutable sans ce code.');
  H(#1'ERREURS|Codes d''erreur d''ex'#130'cution');
  H(#2'Codes d''erreur d''ex'#130'cution'#3);
  H('');
  H('Un programme arr'#136't'#130' par une erreur rend un code de sortie, montr'#130' '#133' la');
  H('fin de l''ex'#130'cution. Codes courants (comme Turbo Pascal) :');
  H('');
  H('  2   fichier introuvable          100  erreur de lecture du disque');
  H('  3   chemin introuvable           101  erreur d'''#130'criture du disque');
  H('  4   trop de fichiers ouverts     103  fichier non ouvert');
  H('  5   acc'#138's refus'#130'                 106  format num'#130'rique incorrect');
  H('  200 division par z'#130'ro            201  hors des bornes ($R+)');
  H('  202 d'#130'bordement de la pile ($S+) 203  m'#130'moire insuffisante');
  H('  204 pointeur incorrect           205  d'#130'bordement en virgule flottante');
  H('  207 op'#130'ration flottante incorrecte');
  H(#1'EXEMPLES|Exemples de C:\QP');
  H(#2'Exemples de C:\QP'#3);
  H('');
  H('Zero QuickPascal lanc'#130' sans fichier se place dans C:\QP, o'#151' se trouvent');
  H('des exemples '#133' ouvrir par Fichier -> Ouvrir :');
  H('');
  H('  BONJOUR.PAS    le premier programme : Write, ReadLn');
  H('  DEVINE.PAS     deviner un nombre : Random, Repeat ... Until');
  H('  TABLES.PAS     tables de multiplication : For, Write avec format');
  H('  FICHIER.PAS    '#130'crire puis relire un fichier texte');
  H('  COULEURS.PAS   unit'#130' Crt : couleurs, GotoXY, ReadKey');
  H('  TRI.PAS        tri d''un tableau, proc'#130'dures (bon pour le d'#130'bogueur)');
  H('  DESSIN.PAS     unit'#130' MSGraph : rectangles, ellipses, lignes');
  H('  RECURS.PAS     r'#130'cursivit'#130' : factorielle et tours de Hano'#139);
  H('');
  H('Pour essayer le d'#130'bogueur : ouvrez TRI.PAS, placez le curseur dans la');
  H('boucle et appuyez sur F9, puis F5 ; ajoutez l''espion Nombre[1]');
  H('(D'#130'bogage -> Espionner une valeur) et continuez avec F10.');
  H(#1'LIMITES|Diff'#130'rences avec QuickPascal');
  H(#2'Diff'#130'rences avec QuickPascal'#3);
  H('');
  H('Zero QuickPascal reprend les menus, les touches et la fa'#135'on de');
  H('travailler de QuickPascal, avec ces diff'#130'rences :');
  H('  - le compilateur est OS2PC (--quickpascal) : programmes OS/2 32 bits ;');
  H('    pas de m'#130'moire limit'#130'e '#133' 640 Ko, ni pour l''EDI ni pour le programme ;');
  H('  - un programme tient en un seul fichier source (pas d''unit'#130's de');
  H('    l''utilisateur) ;');
  H('  - le d'#130'bogueur s''arr'#136'te ligne par ligne et ne voit que les variables');
  H('    globales simples (voir '#7'Ex'#130'cuter et d'#130'boguer'#5'DEBOGAGE'#6') ;');
  H('  - pas de d'#130'bogage au niveau des instructions machine, ni d''espions');
  H('    conditionnels ('#174' Watchpoint '#175') ;');
  H('  - l'''#130'cran reste en 80 x 25 (les modes 43 et 50 lignes ne sont pas');
  H('    offerts par la console d''OS2-Zero) ;');
  H('  - dans une fen'#136'tre OS/2, le glisser de la souris n''est pas');
  H('    disponible (voir '#7'Fen'#136'tres et souris'#5'FENETRES'#6') ;');
  H('  - l''aide est un texte original d''OS2-Zero, en fran'#135'ais.');
  H(#1'STRUCTURE|Structure d''un programme|PROGRAM');
  H(#2'Structure d''un programme'#3);
  H('');
  H('  Program Nom;              { en-t'#136'te (facultatif) }');
  H('  Uses Crt, Dos;            { unit'#130's employ'#130'es }');
  H('  Const ...                 { constantes }');
  H('  Type ...                  { types }');
  H('  Var ...                   { variables globales }');
  H('  Procedure ...; Function ...;');
  H('  Begin');
  H('    { instructions du programme principal }');
  H('  End.');
  H('');
  H('Les sections Const, Type, Var, Label et les routines peuvent venir dans');
  H('n''importe quel ordre et se r'#130'p'#130'ter. Un identificateur doit '#136'tre d'#130'clar'#130);
  H('avant d'''#136'tre employ'#130'. Les commentaires s'''#130'crivent { ... } ou (* ... *).');
  H('');
  H('Voir aussi : '#7'Uses'#5'USES'#6' '#7'Procedure'#5'PROCEDURE'#6' '#7'Directives'#5'DIRECTIVES'#6);
  H(#1'MOTS|Mots r'#130'serv'#130's');
  H(#2'Mots r'#130'serv'#130's'#3);
  H('');
  H('  '#7'And'#5'AND'#6'       '#7'Array'#5'ARRAY'#6'     '#7'Asm'#5'ASM'#6'       '#7'Begin'#5'BEGIN'#6'     '#7'Case'#5'CASE'#6);
  H('  '#7'Const'#5'CONST'#6'     '#7'Constructor'#5'CONSTRUCTOR'#6' '#7'Destructor'#5'DESTRUCTOR'#6'  '#7'Div'#5'DIV'#6);
  H('  '#7'Do'#5'DO'#6'        '#7'Downto'#5'DOWNTO'#6'    '#7'Else'#5'ELSE'#6'      '#7'End'#5'END'#6'       '#7'External'#5'EXTERNAL'#6);
  H('  '#7'File'#5'FILE'#6'      '#7'For'#5'FOR'#6'       '#7'Forward'#5'FORWARD'#6'   '#7'Function'#5'FUNCTION'#6'  '#7'Goto'#5'GOTO'#6);
  H('  '#7'If'#5'IF'#6'        '#7'In'#5'IN'#6'        '#7'Inherited'#5'INHERITED'#6' '#7'Inline'#5'INLINE'#6);
  H('  '#7'Label'#5'LABEL'#6'     '#7'Mod'#5'MOD'#6'       '#7'Nil'#5'NIL'#6'       '#7'Not'#5'NOT'#6'       '#7'Object'#5'OBJECT'#6);
  H('  '#7'Of'#5'OF'#6'        '#7'Or'#5'OR'#6'        '#7'Packed'#5'PACKED'#6'    '#7'Procedure'#5'PROCEDURE'#6);
  H('  '#7'Program'#5'STRUCTURE'#6'   '#7'Record'#5'RECORD'#6'    '#7'Repeat'#5'REPEAT'#6'    '#7'Set'#5'SET'#6'       '#7'Shl'#5'SHL'#6);
  H('  '#7'Shr'#5'SHR'#6'       '#7'String'#5'STRING'#6'    '#7'Then'#5'THEN'#6'      '#7'To'#5'TO'#6'        '#7'Type'#5'TYPE'#6);
  H('  '#7'Unit'#5'UNIT'#6'      '#7'Until'#5'UNTIL'#6'     '#7'Uses'#5'USES'#6'      '#7'Var'#5'VAR'#6'       '#7'Virtual'#5'VIRTUAL'#6);
  H('  '#7'While'#5'WHILE'#6'     '#7'With'#5'WITH'#6'      '#7'Xor'#5'XOR'#6);
End;

Procedure HelpData3;
Begin
  H(#1'INSTRUCTIONS|Instructions');
  H(#2'Instructions'#3);
  H('');
  H('  variable := expression;          '#7'affectation'#5'AFFECTATION'#6);
  H('  Begin ... End                    '#7'instruction compos'#130'e'#5'BEGIN'#6);
  H('  If ... Then ... Else ...         '#7'test'#5'IF'#6);
  H('  Case ... Of ... End              '#7'choix multiple'#5'CASE'#6);
  H('  For ... To/Downto ... Do ...     '#7'boucle compt'#130'e'#5'FOR'#6);
  H('  While ... Do ...                 '#7'boucle tant que'#5'WHILE'#6);
  H('  Repeat ... Until ...             '#7'boucle jusqu'''#133#5'REPEAT'#6);
  H('  With ... Do ...                  '#7'acc'#138's aux champs'#5'WITH'#6);
  H('  Goto '#130'tiquette                   '#7'saut'#5'GOTO'#6);
  H('  Nom(param'#138'tres)                  appel de '#7'proc'#130'dure'#5'PROCEDURE'#6);
  H('  Exit, Halt                       '#7'sortie'#5'EXIT'#6', '#7'fin du programme'#5'HALT'#6);
  H(#1'AFFECTATION|Affectation');
  H(#2'Affectation'#3);
  H('');
  H('  variable := expression;');
  H('');
  H('La valeur de l''expression est rang'#130'e dans la variable. Un entier peut');
  H(#136'tre affect'#130' '#133' un r'#130'el, pas l''inverse (utiliser '#7'Round'#5'ROUND'#6' ou '#7'Trunc'#5'TRUNC'#6').');
  H('');
  H('  Total := Total + Prix * Quantite;');
  H('  Nom := ''Zero QuickPascal'';');
  H(#1'OPERATEURS|Op'#130'rateurs');
  H(#2'Op'#130'rateurs'#3' (par priorit'#130' d'#130'croissante)');
  H('');
  H('  @  Not                         adresse, n'#130'gation');
  H('  *  /  Div  Mod  And  Shl  Shr  multiplication, division r'#130'elle,');
  H('                                 division enti'#138're, reste, et, d'#130'calages');
  H('  +  -  Or  Xor                  addition, soustraction, ou, ou exclusif');
  H('  =  <>  <  >  <=  >=  In        comparaisons, appartenance '#133' un ensemble');
  H('');
  H('  7 / 2 vaut 3.5 ; 7 Div 2 vaut 3 ; 7 Mod 2 vaut 1');
  H('  $FF And $0F vaut 15 ; 1 Shl 4 vaut 16');
  H('');
  H('Voir aussi : '#7'And'#5'AND'#6' '#7'Or'#5'OR'#6' '#7'Not'#5'NOT'#6' '#7'Div'#5'DIV'#6' '#7'Mod'#5'MOD'#6' '#7'In'#5'IN'#6);
  H(#1'TYPES|Types de donn'#130'es');
  H(#2'Types de donn'#130'es'#3);
  H('');
  H('  Entiers     '#7'Integer'#5'INTEGER'#6', LongInt, Word, Byte, ShortInt');
  H('  R'#130'els       '#7'Real'#5'REAL'#6', Single, Double, Extended, Comp');
  H('  Autres      '#7'Boolean'#5'BOOLEAN'#6', '#7'Char'#5'CHAR'#6', '#7'String'#5'STRING'#6', '#7'CString'#5'CSTRING'#6', '#7'Pointer'#5'POINTER'#6);
  H('  Structur'#130's  '#7'Array'#5'ARRAY'#6', '#7'Record'#5'RECORD'#6', '#7'Set'#5'SET'#6', '#7'File'#5'FILE'#6', '#7'Text'#5'TEXT'#6', '#7'Object'#5'OBJECT'#6);
  H('  D'#130'finis     '#130'num'#130'rations (Rouge, Vert, Bleu), intervalles (1..10)');
  H(#1'INTEGER|Types entiers|LONGINT,WORD,BYTE,SHORTINT,SMALLINT,CARDINAL');
  H(#2'Types entiers'#3);
  H('');
  H('  ShortInt    -128 .. 127                       1 octet');
  H('  Byte        0 .. 255                          1 octet');
  H('  Integer     -32768 .. 32767                   2 octets');
  H('  Word        0 .. 65535                        2 octets');
  H('  LongInt     -2147483648 .. 2147483647         4 octets');
  H('');
  H('Les constantes hexad'#130'cimales s'''#130'crivent $1F. MaxInt vaut 32767 et');
  H('MaxLongInt 2147483647.');
  H('');
  H('  Var Compteur : Integer;  Taille : LongInt;');
  H(#1'REAL|Types r'#130'els|SINGLE,DOUBLE,EXTENDED,COMP');
  H(#2'Types r'#130'els'#3);
  H('');
  H('  Real        6 octets, 11 '#133' 12 chiffres significatifs');
  H('  Single      4 octets, 7 '#133' 8 chiffres');
  H('  Double      8 octets, 15 '#133' 16 chiffres');
  H('  Extended    10 octets, 19 '#133' 20 chiffres');
  H('  Comp        entier de 8 octets trait'#130' comme un r'#130'el');
  H('');
  H('  Var Prix : Real;');
  H('  Prix := 19.95;');
  H('  WriteLn(Prix:8:2);        { affiche    19.95 }');
  H('');
  H('Voir aussi : '#7'Round'#5'ROUND'#6' '#7'Trunc'#5'TRUNC'#6' '#7'Int'#5'INT'#6' '#7'Frac'#5'FRAC'#6);
  H(#1'BOOLEAN|Boolean|TRUE,FALSE');
  H(#2'Boolean'#3);
  H('');
  H('Valeurs : False et True (Ord(False) = 0, Ord(True) = 1). R'#130'sultat des');
  H('comparaisons ; op'#130'rateurs '#7'And'#5'AND'#6', '#7'Or'#5'OR'#6', '#7'Not'#5'NOT'#6', '#7'Xor'#5'XOR'#6'.');
  H('');
  H('  Var Fini : Boolean;');
  H('  Fini := (Reponse = ''O'') Or (Essais > 10);');
  H(#1'CHAR|Char');
  H(#2'Char'#3);
  H('');
  H('Un caract'#138're (1 octet). Constantes : ''A'', #13 (code), ^M (contr'#147'le).');
  H('');
  H('  Var C : Char;');
  H('  C := UpCase(C);');
  H('  If C In [''0''..''9''] Then ...');
  H('');
  H('Voir aussi : '#7'Chr'#5'CHR'#6' '#7'Ord'#5'ORD'#6' '#7'UpCase'#5'UPCASE'#6);
  H(#1'STRING|String');
  H(#2'String'#3);
  H('');
  H('Cha'#140'ne de 255 caract'#138'res au plus ; String[n] limite la longueur '#133' n.');
  H('S[0] contient la longueur, S[1] le premier caract'#138're. Les cha'#140'nes se');
  H('comparent et se concat'#138'nent avec +.');
  H('');
  H('  Var Nom : String[30];');
  H('  Nom := ''Zero'' + '' '' + ''QuickPascal'';');
  H('  WriteLn(Length(Nom));     { 16 }');
  H('');
  H('Voir aussi : '#7'Length'#5'LENGTH'#6' '#7'Copy'#5'COPY'#6' '#7'Pos'#5'POS'#6' '#7'Delete'#5'DELETE'#6' '#7'Insert'#5'INSERT'#6);
  H(#7'Str'#5'STR'#6' '#7'Val'#5'VAL'#6' '#7'Concat'#5'CONCAT'#6);
  H(#1'CSTRING|CString (QuickPascal)');
  H(#2'CString'#3' (mode QuickPascal)');
  H('');
  H('Cha'#140'ne termin'#130'e par un z'#130'ro, comme en langage C, propre '#133' QuickPascal ;');
  H('OS2PC la reconna'#140't avec --quickpascal (toujours employ'#130' par Zero');
  H('QuickPascal). Utile pour appeler des routines du syst'#138'me qui attendent');
  H('une cha'#140'ne ASCIIZ.');
  H('');
  H('  Var Nom : CString[80];');
  H(#1'POINTER|Pointer');
  H(#2'Pointer'#3);
  H('');
  H('Pointeur sans type ; ^T est un pointeur vers une valeur de type T.');
  H(#7'Nil'#5'NIL'#6' ne d'#130'signe rien. '#7'New'#5'NEW'#6' et '#7'Dispose'#5'DISPOSE'#6' cr'#130'ent et lib'#138'rent une');
  H('variable dynamique ; '#7'GetMem'#5'GETMEM'#6' et '#7'FreeMem'#5'FREEMEM'#6' un bloc de taille donn'#130'e.');
  H('');
  H('  Type PNoeud = ^TNoeud;');
  H('       TNoeud = Record Valeur : Integer; Suivant : PNoeud; End;');
  H('  Var P : PNoeud;');
  H('  New(P); P^.Valeur := 5; P^.Suivant := Nil; Dispose(P);');
  H(#1'TEXT|Text');
  H(#2'Text'#3);
  H('');
  H('Fichier texte (lignes termin'#130'es par CR LF). Input et Output sont les');
  H('fichiers texte standard (clavier et '#130'cran).');
  H('');
  H('  Var F : Text; Ligne : String;');
  H('  Assign(F, ''NOTES.TXT''); Reset(F);');
  H('  While Not Eof(F) Do Begin ReadLn(F, Ligne); WriteLn(Ligne); End;');
  H('  Close(F);');
  H('');
  H('Voir aussi : '#7'Assign'#5'ASSIGN'#6' '#7'Reset'#5'RESET'#6' '#7'Rewrite'#5'REWRITE'#6' '#7'Append'#5'APPEND'#6' '#7'Close'#5'CLOSE'#6);
  H(#1'AND|And');
  H(#2'And'#3' (op'#130'rateur)');
  H('');
  H('Et logique entre bool'#130'ens, ou et bit '#133' bit entre entiers.');
  H('');
  H('  If (X > 0) And (X < 10) Then ...');
  H('  Bas := Valeur And $FF;');
  H(#1'OR|Or');
  H(#2'Or'#3' (op'#130'rateur)');
  H('');
  H('Ou logique entre bool'#130'ens, ou bit '#133' bit entre entiers.');
  H('');
  H('  If (C = ''O'') Or (C = ''o'') Then ...');
  H(#1'XOR|Xor');
  H(#2'Xor'#3' (op'#130'rateur)');
  H('');
  H('Ou exclusif : vrai si un seul des deux op'#130'randes est vrai ; bit '#133' bit');
  H('entre entiers.');
  H('');
  H('  Bascule := Bascule Xor True;');
  H(#1'NOT|Not');
  H(#2'Not'#3' (op'#130'rateur)');
  H('');
  H('N'#130'gation d''un bool'#130'en, ou compl'#130'ment bit '#133' bit d''un entier.');
  H('');
  H('  While Not Eof(F) Do ...');
  H(#1'DIV|Div');
  H(#2'Div'#3' (op'#130'rateur)');
  H('');
  H('Division enti'#138're (le quotient est tronqu'#130') : 17 Div 5 vaut 3.');
  H('');
  H('Voir aussi : '#7'Mod'#5'MOD'#6);
  H(#1'MOD|Mod');
  H(#2'Mod'#3' (op'#130'rateur)');
  H('');
  H('Reste de la division enti'#138're : 17 Mod 5 vaut 2.');
  H('');
  H('  If N Mod 2 = 0 Then WriteLn(''pair'');');
  H(#1'SHL|Shl|SHR');
  H(#2'Shl, Shr'#3' (op'#130'rateurs)');
  H('');
  H('D'#130'calage des bits d''un entier vers la gauche ou la droite.');
  H('');
  H('  1 Shl 3 vaut 8 ; 256 Shr 4 vaut 16');
  H(#1'IN|In');
  H(#2'In'#3' (op'#130'rateur)');
  H('');
  H('Appartenance d''une valeur '#133' un '#7'ensemble'#5'SET'#6'.');
  H('');
  H('  If C In [''A''..''Z'', ''a''..''z''] Then WriteLn(''lettre'');');
  H(#1'ARRAY|Array');
  H(#2'Array'#3' (tableau)');
  H('');
  H('  Array[indice] Of type');
  H('  Array[1..10, 1..10] Of Real          { deux dimensions }');
  H('');
  H('  Var Notes : Array[1..30] Of Integer;');
  H('      I : Integer;');
  H('  For I := 1 To 30 Do Notes[I] := 0;');
  H('');
  H('Le d'#130'bogueur peut espionner un '#130'l'#130'ment d''un tableau '#133' une dimension :');
  H('Notes[3].');
  H(#1'BEGIN|Begin|END');
  H(#2'Begin ... End'#3);
  H('');
  H('Instruction compos'#130'e : les instructions entre Begin et End, s'#130'par'#130'es');
  H('par des points-virgules, sont ex'#130'cut'#130'es l''une apr'#138's l''autre. End. (avec');
  H('un point) termine le programme.');
  H('');
  H('  If X < 0 Then');
  H('  Begin');
  H('    X := -X;');
  H('    Signe := -1;');
  H('  End;');
  H(#1'IF|If|THEN,ELSE');
  H(#2'If ... Then ... Else'#3);
  H('');
  H('  If condition Then instruction');
  H('  If condition Then instruction1 Else instruction2');
  H('');
  H('Pas de point-virgule devant Else.');
  H('');
  H('  If Note >= 10 Then WriteLn(''Re'#135'u'') Else WriteLn(''Ajourn'#130''');');
  H(#1'CASE|Case|OF');
  H(#2'Case ... Of'#3);
  H('');
  H('  Case expression Of');
  H('    valeur1 : instruction;');
  H('    valeur2, valeur3 : instruction;');
  H('    min..max : instruction;');
  H('  Else instruction');
  H('  End;');
  H('');
  H('  Case Touche Of');
  H('    ''O'', ''o'' : Continuer := True;');
  H('    ''N'', ''n'' : Continuer := False;');
  H('  Else WriteLn(''R'#130'pondez O ou N'');');
  H('  End;');
  H(#1'FOR|For|TO,DOWNTO,DO');
  H(#2'For ... To/Downto ... Do'#3);
  H('');
  H('  For variable := d'#130'but To fin Do instruction');
  H('  For variable := d'#130'but Downto fin Do instruction');
  H('');
  H('La variable (enti'#138're, caract'#138're ou '#130'num'#130'ration) prend toutes les');
  H('valeurs de d'#130'but '#133' fin.');
  H('');
  H('  For I := 1 To 10 Do WriteLn(I:3, I * I:6);');
  H('  For C := ''Z'' Downto ''A'' Do Write(C);');
  H(#1'WHILE|While');
  H(#2'While ... Do'#3);
  H('');
  H('  While condition Do instruction');
  H('');
  H('L''instruction est r'#130'p'#130't'#130'e tant que la condition est vraie (peut-'#136'tre');
  H('jamais).');
  H('');
  H('  While N > 0 Do');
  H('  Begin');
  H('    Somme := Somme + N Mod 10;');
  H('    N := N Div 10;');
  H('  End;');
  H(#1'REPEAT|Repeat|UNTIL');
  H(#2'Repeat ... Until'#3);
  H('');
  H('  Repeat instructions Until condition');
  H('');
  H('Les instructions sont ex'#130'cut'#130'es au moins une fois, jusqu'''#133' ce que la');
  H('condition soit vraie.');
  H('');
  H('  Repeat');
  H('    Write(''Nombre (1-100) : ''); ReadLn(N);');
  H('  Until (N >= 1) And (N <= 100);');
  H(#1'WITH|With');
  H(#2'With ... Do'#3);
  H('');
  H('Donne acc'#138's aux champs d''un enregistrement sans r'#130'p'#130'ter son nom.');
  H('');
  H('  With Client Do');
  H('  Begin');
  H('    Nom := ''Tremblay''; Ville := ''Montr'#130'al'';');
  H('  End;');
  H(#1'GOTO|Goto|LABEL');
  H(#2'Goto, Label'#3);
  H('');
  H('Saut '#133' une '#130'tiquette d'#130'clar'#130'e par Label dans la m'#136'me routine.');
  H('');
  H('  Label Fin;');
  H('  ...');
  H('  If Erreur Then Goto Fin;');
  H('  ...');
  H('  Fin:');
  H(#1'CONST|Const');
  H(#2'Const'#3);
  H('');
  H('D'#130'clare des constantes, ou des constantes typ'#130'es (variables');
  H('initialis'#130'es).');
  H('');
  H('  Const');
  H('    TVA = 0.15;');
  H('    Titre = ''Zero QuickPascal'';');
  H('    Jours : Array[1..3] Of String[8] = (''lundi'', ''mardi'', ''mercredi'');');
  H(#1'VAR|Var');
  H(#2'Var'#3);
  H('');
  H('D'#130'clare des variables ; dans l''en-t'#136'te d''une routine, Var d'#130'signe un');
  H('param'#138'tre pass'#130' par adresse (la routine peut le modifier).');
  H('');
  H('  Var I, J : Integer;  Nom : String;');
  H('  Procedure Echange(Var A, B : Integer);');
  H(#1'TYPE|Type');
  H(#2'Type'#3);
  H('');
  H('D'#130'clare de nouveaux types.');
  H('');
  H('  Type');
  H('    TCouleur = (Rouge, Vert, Bleu);');
  H('    TNote = 0..20;');
  H('    TPoint = Record X, Y : Integer; End;');
  H(#1'RECORD|Record');
  H(#2'Record'#3' (enregistrement)');
  H('');
  H('  Type TPersonne = Record');
  H('         Nom : String[30];');
  H('         Age : Integer;');
  H('       End;');
  H('  Var P : TPersonne;');
  H('  P.Nom := ''Gagnon''; P.Age := 42;');
  H('');
  H('Voir aussi : '#7'With'#5'WITH'#6);
  H(#1'SET|Set');
  H(#2'Set Of'#3' (ensemble)');
  H('');
  H('Ensemble de valeurs d''un type ordinal (256 au plus).');
  H('');
  H('  Var Voyelles : Set Of Char;');
  H('  Voyelles := [''A'', ''E'', ''I'', ''O'', ''U'', ''Y''];');
  H('  If UpCase(C) In Voyelles Then ...');
  H(#1'FILE|File');
  H(#2'File'#3' (fichier)');
  H('');
  H('  File Of type      fichier typ'#130' (Read, Write, Seek)');
  H('  File              fichier sans type (BlockRead, BlockWrite)');
  H('  Text              fichier texte ('#7'Text'#5'TEXT'#6')');
  H('');
  H('Voir aussi : '#7'Assign'#5'ASSIGN'#6' '#7'Reset'#5'RESET'#6' '#7'Seek'#5'SEEK'#6' '#7'BlockRead'#5'BLOCKREAD'#6);
  H(#1'PROCEDURE|Procedure');
  H(#2'Procedure'#3);
  H('');
  H('  Procedure Nom(param'#138'tres);');
  H('  d'#130'clarations locales');
  H('  Begin');
  H('    instructions');
  H('  End;');
  H('');
  H('  Procedure Ligne(N : Integer; C : Char);');
  H('  Var I : Integer;');
  H('  Begin');
  H('    For I := 1 To N Do Write(C);');
  H('    WriteLn;');
  H('  End;');
  H('');
  H('Voir aussi : '#7'Function'#5'FUNCTION'#6' '#7'Var'#5'VAR'#6' '#7'Forward'#5'FORWARD'#6' '#7'Exit'#5'EXIT'#6);
  H(#1'FUNCTION|Function');
  H(#2'Function'#3);
  H('');
  H('Comme une proc'#130'dure, mais rend une valeur : on l''affecte au nom de la');
  H('fonction.');
  H('');
  H('  Function Carre(X : Real) : Real;');
  H('  Begin');
  H('    Carre := X * X;');
  H('  End;');
  H(#1'FORWARD|Forward');
  H(#2'Forward'#3);
  H('');
  H('Annonce une routine d'#130'finie plus loin (appels crois'#130's).');
  H('');
  H('  Procedure B(N : Integer); Forward;');
  H('  Procedure A(N : Integer); Begin If N > 0 Then B(N - 1); End;');
  H('  Procedure B(N : Integer); Begin If N > 0 Then A(N - 1); End;');
  H(#1'EXTERNAL|External');
  H(#2'External'#3);
  H('');
  H('Routine d''une biblioth'#138'que du syst'#138'me (DLL), import'#130'e par son nom :');
  H('');
  H('  Function DosBeep(Freq, Duree : LongInt) : LongInt; External ''DOSCALLS'';');
  H('');
  H('Les param'#138'tres sont des valeurs de 32 bits.');
  H(#1'INLINE|Inline|ASM');
  H(#2'Asm, Inline'#3);
  H('');
  H('Asm ... End contient des instructions de l''assembleur 80386 '#130'crites');
  H('dans le source. Le d'#130'bogueur ne s''arr'#136'te pas dans un bloc Asm.');
  H('');
  H('  Asm');
  H('    mov eax, 1');
  H('  End;');
  H(#1'OBJECT|Object|CONSTRUCTOR,DESTRUCTOR,VIRTUAL,INHERITED');
  H(#2'Object'#3' (programmation objet)');
  H('');
  H('  Type');
  H('    TForme = Object');
  H('      X, Y : Integer;');
  H('      Constructor Init(AX, AY : Integer);');
  H('      Procedure Dessiner; Virtual;');
  H('    End;');
  H('');
  H('Constructor initialise l''objet (obligatoire avec des m'#130'thodes');
  H('Virtual), Destructor le termine ; Inherited appelle la m'#130'thode de');
  H('l''anc'#136'tre.');
End;

Procedure HelpData4;
Begin
  H(#1'PACKED|Packed');
  H(#2'Packed'#3);
  H('');
  H('Accept'#130' pour la compatibilit'#130' (Packed Array, Packed Record) ; n''a pas');
  H('d''effet en 32 bits.');
  H(#1'NIL|Nil');
  H(#2'Nil'#3);
  H('');
  H('Valeur d''un pointeur qui ne d'#130'signe rien.');
  H('');
  H('  If P <> Nil Then Dispose(P);');
  H(#1'USES|Uses|UNIT');
  H(#2'Uses'#3);
  H('');
  H('Nomme les unit'#130's employ'#130'es par le programme ; vient juste apr'#138's');
  H('l''en-t'#136'te Program.');
  H('');
  H('  Uses Crt, Dos, MSGraph;');
  H('');
  H('Unit'#130's disponibles : '#7'System'#5'SYSTEM'#6' (toujours), '#7'Crt'#5'CRT'#6', '#7'Dos'#5'DOS'#6', '#7'MSGraph'#5'MSGRAPH'#6',');
  H(#7'Printer'#5'PRINTER'#6'. OS2PC ne compile pas d''unit'#130's de l''utilisateur pour');
  H('OS2-Zero : '#130'crivez le programme en un seul fichier.');
  H(#1'DIRECTIVES|Directives de compilation');
  H(#2'Directives de compilation'#3);
  H('');
  H('S'''#130'crivent dans un commentaire qui commence par $ :');
  H('');
  H('  {$R+} {$R-}     v'#130'rification des bornes');
  H('  {$S+} {$S-}     v'#130'rification de la pile');
  H('  {$I+} {$I-}     contr'#147'le des entr'#130'es/sorties (avec IOResult)');
  H('  {$V+} {$V-}     contr'#147'le des cha'#140'nes Var');
  H('  {$B+} {$B-}     '#130'valuation bool'#130'enne compl'#138'te');
  H('  {$X+} {$X-}     syntaxe '#130'tendue');
  H('  {$DEFINE X}  {$IFDEF X} ... {$ELSE} ... {$ENDIF}   compilation');
  H('                  conditionnelle (symboles aussi par Options)');
  H('');
  H('Voir aussi : '#7'Indicateurs du compilateur'#5'DLGCOMPIL'#6);
  H(#1'EXIT|Exit');
  H(#2'Exit'#3' (proc'#130'dure)');
  H('');
  H('Quitte la routine en cours (le programme si on est dans le programme');
  H('principal).');
  H('');
  H('  If N < 0 Then Exit;');
  H(#1'HALT|Halt');
  H(#2'Halt'#3' (proc'#130'dure)');
  H('');
  H('  Halt;  Halt(code);');
  H('');
  H('Termine le programme ; le code de sortie (0 par d'#130'faut) est montr'#130' par');
  H('Zero QuickPascal '#133' la fin de l''ex'#130'cution.');
  H(#1'COULEURS|Couleurs de l''unit'#130' Crt|BLACK,BLUE,GREEN,CYAN,RED,MAGENTA,BROWN,LIGHTGRAY,DARKGRAY,LIGHTBLUE,LIGHTGREEN,LIGHTCYAN,LIGHTRED,LIGHTMAGENTA,YELLOW,WHITE,BLINK,TEXTATTR');
  H(#2'Couleurs de l''unit'#130' Crt'#3);
  H('');
  H('  0 Black       4 Red          8 DarkGray     12 LightRed');
  H('  1 Blue        5 Magenta      9 LightBlue    13 LightMagenta');
  H('  2 Green       6 Brown       10 LightGreen   14 Yellow');
  H('  3 Cyan        7 LightGray   11 LightCyan    15 White');
  H('  Blink = 128 (ajout'#130' '#133' la couleur du texte)');
  H('');
  H('TextAttr contient l''attribut courant : texte + 16 * fond.');
  H('');
  H('  TextColor(White); TextBackground(Blue);');
  H('');
  H('Voir aussi : '#7'TextColor'#5'TEXTCOLOR'#6' '#7'TextBackground'#5'TEXTBACKGROUND'#6);
  H(#1'ABS|Abs');
  H(#2'Abs'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Abs(X) : m'#136'me type que X');
  H('');
  H('Valeur absolue d''un entier ou d''un r'#130'el.');
  H('');
  H('Exemple :');
  H('  WriteLn(Abs(-5));      { 5 }');
  H('');
  H('Voir aussi : '#7'Sqr'#5'SQR'#6);
  H(#1'ADDR|Addr');
  H(#2'Addr'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Addr(X) : Pointer');
  H('');
  H('Adresse d''une variable ou d''une routine (comme l''op'#130'rateur @).');
  H('');
  H('Exemple :');
  H('  P := Addr(Tableau);');
  H('');
  H('Voir aussi : '#7'Pointer'#5'POINTER'#6);
  H(#1'APPEND|Append');
  H(#2'Append'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Append(Var F : Text)');
  H('');
  H('Ouvre un fichier texte existant pour ajouter des lignes '#133' la fin.');
  H('');
  H('Exemple :');
  H('  Assign(F, ''JOURNAL.TXT''); Append(F);');
  H('  WriteLn(F, ''Nouvelle ligne''); Close(F);');
  H('');
  H('Voir aussi : '#7'Assign'#5'ASSIGN'#6' '#7'Rewrite'#5'REWRITE'#6);
  H(#1'ARCTAN|ArcTan');
  H(#2'ArcTan'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function ArcTan(X : Real) : Real');
  H('');
  H('Arc tangente de X, en radians.');
  H('');
  H('Exemple :');
  H('  Pi4 := ArcTan(1);      { 0.785... }');
  H('');
  H('Voir aussi : '#7'Sin'#5'SIN'#6' '#7'Cos'#5'COS'#6);
  H(#1'ASSIGN|Assign');
  H(#2'Assign'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Assign(Var F; Nom : String)');
  H('');
  H('Associe un nom de fichier '#133' une variable fichier, avant Reset, Rewrite ou');
  H('Append. Un nom vide d'#130'signe l''entr'#130'e ou la sortie standard.');
  H('');
  H('Exemple :');
  H('  Assign(F, ''C:\QP\DONNEES.TXT'');');
  H('');
  H('Voir aussi : '#7'Reset'#5'RESET'#6' '#7'Rewrite'#5'REWRITE'#6' '#7'Close'#5'CLOSE'#6);
  H(#1'BLOCKREAD|BlockRead');
  H(#2'BlockRead'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure BlockRead(Var F : File; Var Tampon; N : Word [; Var Lus :');
  H('        Word])');
  H('');
  H('Lit N blocs d''un fichier sans type ouvert par Reset(F, Taille).');
  H('');
  H('Exemple :');
  H('  Reset(F, 1); BlockRead(F, Tampon, SizeOf(Tampon), Lus);');
  H('');
  H('Voir aussi : '#7'BlockWrite'#5'BLOCKWRITE'#6' '#7'Reset'#5'RESET'#6);
  H(#1'BLOCKWRITE|BlockWrite');
  H(#2'BlockWrite'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure BlockWrite(Var F : File; Var Tampon; N : Word [; Var Ecrits :');
  H('        Word])');
  H('');
  H('Ecrit N blocs dans un fichier sans type.');
  H('');
  H('Exemple :');
  H('  Rewrite(F, 1); BlockWrite(F, Tampon, 512);');
  H('');
  H('Voir aussi : '#7'BlockRead'#5'BLOCKREAD'#6);
  H(#1'CHDIR|ChDir');
  H(#2'ChDir'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure ChDir(Chemin : String)');
  H('');
  H('Change le r'#130'pertoire courant (et le lecteur si le chemin en contient un).');
  H('');
  H('Exemple :');
  H('  ChDir(''C:\QP'');');
  H('');
  H('Voir aussi : '#7'GetDir'#5'GETDIR'#6' '#7'MkDir'#5'MKDIR'#6' '#7'RmDir'#5'RMDIR'#6);
  H(#1'CHR|Chr');
  H(#2'Chr'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Chr(Code : Byte) : Char');
  H('');
  H('Caract'#138're dont le code est donn'#130'.');
  H('');
  H('Exemple :');
  H('  Write(Chr(65));        { A }');
  H('');
  H('Voir aussi : '#7'Ord'#5'ORD'#6);
  H(#1'CLOSE|Close');
  H(#2'Close'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Close(Var F)');
  H('');
  H('Ferme un fichier ouvert (et '#130'crit ce qui reste en m'#130'moire).');
  H('');
  H('Exemple :');
  H('  Close(F);');
  H('');
  H('Voir aussi : '#7'Assign'#5'ASSIGN'#6' '#7'Reset'#5'RESET'#6);
  H(#1'CONCAT|Concat');
  H(#2'Concat'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Concat(S1, S2 [, ...] : String) : String');
  H('');
  H('Met des cha'#140'nes bout '#133' bout (comme +).');
  H('');
  H('Exemple :');
  H('  S := Concat(''Zero'', '' '', ''QuickPascal'');');
  H('');
  H('Voir aussi : '#7'Copy'#5'COPY'#6);
  H(#1'COPY|Copy');
  H(#2'Copy'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Copy(S : String; Debut, N : Integer) : String');
  H('');
  H('Partie de la cha'#140'ne S : N caract'#138'res '#133' partir de la position Debut.');
  H('');
  H('Exemple :');
  H('  WriteLn(Copy(''Bonjour'', 1, 3));   { Bon }');
  H('');
  H('Voir aussi : '#7'Delete'#5'DELETE'#6' '#7'Insert'#5'INSERT'#6' '#7'Pos'#5'POS'#6);
  H(#1'COS|Cos');
  H(#2'Cos'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Cos(X : Real) : Real');
  H('');
  H('Cosinus de X (en radians).');
  H('');
  H('Exemple :');
  H('  Y := Cos(Pi / 3);      { 0.5 }');
  H('');
  H('Voir aussi : '#7'Sin'#5'SIN'#6' '#7'ArcTan'#5'ARCTAN'#6);
  H(#1'DEC|Dec');
  H(#2'Dec'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Dec(Var X [; N : LongInt])');
  H('');
  H('Diminue une variable ordinale de 1 (ou de N).');
  H('');
  H('Exemple :');
  H('  Dec(Compteur); Dec(Total, 10);');
  H('');
  H('Voir aussi : '#7'Inc'#5'INC'#6' '#7'Pred'#5'PRED'#6);
  H(#1'DELETE|Delete');
  H(#2'Delete'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Delete(Var S : String; Debut, N : Integer)');
  H('');
  H('Retire N caract'#138'res de S '#133' partir de la position Debut.');
  H('');
  H('Exemple :');
  H('  S := ''Bonjour''; Delete(S, 4, 4);   { Bon }');
  H('');
  H('Voir aussi : '#7'Insert'#5'INSERT'#6' '#7'Copy'#5'COPY'#6);
  H(#1'DISPOSE|Dispose');
  H(#2'Dispose'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Dispose(P : Pointer)');
  H('');
  H('Lib'#138're une variable dynamique cr'#130#130'e par New.');
  H('');
  H('Exemple :');
  H('  Dispose(P);');
  H('');
  H('Voir aussi : '#7'New'#5'NEW'#6' '#7'FreeMem'#5'FREEMEM'#6);
  H(#1'EOF|Eof');
  H(#2'Eof'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Eof(Var F) : Boolean');
  H('');
  H('Vrai '#133' la fin d''un fichier.');
  H('');
  H('Exemple :');
  H('  While Not Eof(F) Do ReadLn(F, Ligne);');
  H('');
  H('Voir aussi : '#7'Eoln'#5'EOLN'#6);
  H(#1'EOLN|Eoln');
  H(#2'Eoln'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Eoln(Var F : Text) : Boolean');
  H('');
  H('Vrai '#133' la fin d''une ligne d''un fichier texte.');
  H('');
  H('Voir aussi : '#7'Eof'#5'EOF'#6);
  H(#1'ERASE|Erase');
  H(#2'Erase'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Erase(Var F)');
  H('');
  H('Supprime le fichier (ferm'#130') associ'#130' '#133' F.');
  H('');
  H('Exemple :');
  H('  Assign(F, ''ANCIEN.TXT''); Erase(F);');
  H('');
  H('Voir aussi : '#7'Rename'#5'RENAME'#6);
  H(#1'EXP|Exp');
  H(#2'Exp'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Exp(X : Real) : Real');
  H('');
  H('Exponentielle de X (e puissance X).');
  H('');
  H('Voir aussi : '#7'Ln'#5'LN'#6);
  H(#1'FILEPOS|FilePos');
  H(#2'FilePos'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function FilePos(Var F) : LongInt');
  H('');
  H('Position courante dans un fichier typ'#130' ou sans type (en '#130'l'#130'ments).');
  H('');
  H('Voir aussi : '#7'Seek'#5'SEEK'#6' '#7'FileSize'#5'FILESIZE'#6);
  H(#1'FILESIZE|FileSize');
  H(#2'FileSize'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function FileSize(Var F) : LongInt');
  H('');
  H('Nombre d'''#130'l'#130'ments d''un fichier typ'#130' ou sans type.');
  H('');
  H('Exemple :');
  H('  WriteLn(FileSize(F), '' octets'');');
  H('');
  H('Voir aussi : '#7'FilePos'#5'FILEPOS'#6);
  H(#1'FILLCHAR|FillChar');
  H(#2'FillChar'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure FillChar(Var X; N : Word; Valeur)');
  H('');
  H('Remplit N octets de X avec une valeur (octet ou caract'#138're).');
  H('');
  H('Exemple :');
  H('  FillChar(Tableau, SizeOf(Tableau), 0);');
  H('');
  H('Voir aussi : '#7'Move'#5'MOVE'#6);
  H(#1'FRAC|Frac');
  H(#2'Frac'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Frac(X : Real) : Real');
  H('');
  H('Partie fractionnaire de X.');
  H('');
  H('Exemple :');
  H('  WriteLn(Frac(3.75):4:2);   { 0.75 }');
  H('');
  H('Voir aussi : '#7'Int'#5'INT'#6' '#7'Trunc'#5'TRUNC'#6);
  H(#1'FREEMEM|FreeMem');
  H(#2'FreeMem'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure FreeMem(P : Pointer; Taille : Word)');
  H('');
  H('Lib'#138're un bloc allou'#130' par GetMem.');
  H('');
  H('Voir aussi : '#7'GetMem'#5'GETMEM'#6);
  H(#1'GETDIR|GetDir');
  H(#2'GetDir'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GetDir(Lecteur : Byte; Var S : String)');
  H('');
  H('R'#130'pertoire courant d''un lecteur (0 = lecteur courant, 1 = A:...).');
  H('');
  H('Exemple :');
  H('  GetDir(0, Rep); WriteLn(Rep);');
  H('');
  H('Voir aussi : '#7'ChDir'#5'CHDIR'#6);
  H(#1'GETMEM|GetMem');
  H(#2'GetMem'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GetMem(Var P : Pointer; Taille : Word)');
  H('');
  H('Alloue un bloc de m'#130'moire. Un programme OS/2 32 bits dispose de toute la');
  H('m'#130'moire du syst'#138'me.');
  H('');
  H('Exemple :');
  H('  GetMem(P, 10000);');
  H('');
  H('Voir aussi : '#7'FreeMem'#5'FREEMEM'#6' '#7'New'#5'NEW'#6);
  H(#1'HI|Hi');
  H(#2'Hi'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Hi(X) : Byte');
  H('');
  H('Octet de poids fort d''un mot.');
  H('');
  H('Exemple :');
  H('  WriteLn(Hi($1234));    { $12 = 18 }');
  H('');
  H('Voir aussi : '#7'Lo'#5'LO'#6' '#7'Swap'#5'SWAP'#6);
  H(#1'INC|Inc');
  H(#2'Inc'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Inc(Var X [; N : LongInt])');
  H('');
  H('Augmente une variable ordinale de 1 (ou de N).');
  H('');
  H('Exemple :');
  H('  Inc(I); Inc(Total, Prix);');
  H('');
  H('Voir aussi : '#7'Dec'#5'DEC'#6' '#7'Succ'#5'SUCC'#6);
End;

Procedure HelpData5;
Begin
  H(#1'INSERT|Insert');
  H(#2'Insert'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Insert(Source : String; Var S : String; Position : Integer)');
  H('');
  H('Ins'#138're une cha'#140'ne dans une autre.');
  H('');
  H('Exemple :');
  H('  S := ''QPascal''; Insert(''uick'', S, 2);   { QuickPascal }');
  H('');
  H('Voir aussi : '#7'Delete'#5'DELETE'#6' '#7'Copy'#5'COPY'#6);
  H(#1'INT|Int');
  H(#2'Int'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Int(X : Real) : Real');
  H('');
  H('Partie enti'#138're de X (en r'#130'el).');
  H('');
  H('Voir aussi : '#7'Frac'#5'FRAC'#6' '#7'Trunc'#5'TRUNC'#6' '#7'Round'#5'ROUND'#6);
  H(#1'IORESULT|IOResult');
  H(#2'IOResult'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function IOResult : Integer');
  H('');
  H('R'#130'sultat (0 = r'#130'ussi) de la derni'#138're entr'#130'e/sortie faite avec {$I-}.');
  H('');
  H('Exemple :');
  H('  {$I-} Reset(F); {$I+}');
  H('  If IOResult <> 0 Then WriteLn(''Fichier introuvable'');');
  H('');
  H('Voir aussi : '#7'Directives'#5'DIRECTIVES'#6);
  H(#1'LENGTH|Length');
  H(#2'Length'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Length(S : String) : Integer');
  H('');
  H('Longueur d''une cha'#140'ne.');
  H('');
  H('Exemple :');
  H('  WriteLn(Length(''OS2-Zero''));   { 8 }');
  H('');
  H('Voir aussi : '#7'String'#5'STRING'#6);
  H(#1'LN|Ln');
  H(#2'Ln'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Ln(X : Real) : Real');
  H('');
  H('Logarithme n'#130'p'#130'rien de X (X > 0).');
  H('');
  H('Voir aussi : '#7'Exp'#5'EXP'#6);
  H(#1'LO|Lo');
  H(#2'Lo'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Lo(X) : Byte');
  H('');
  H('Octet de poids faible d''un mot.');
  H('');
  H('Voir aussi : '#7'Hi'#5'HI'#6);
  H(#1'MAXAVAIL|MaxAvail');
  H(#2'MaxAvail'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function MaxAvail : LongInt');
  H('');
  H('Taille du plus grand bloc de m'#130'moire libre.');
  H('');
  H('Voir aussi : '#7'MemAvail'#5'MEMAVAIL'#6);
  H(#1'MEMAVAIL|MemAvail');
  H(#2'MemAvail'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function MemAvail : LongInt');
  H('');
  H('M'#130'moire libre totale.');
  H('');
  H('Exemple :');
  H('  WriteLn(MemAvail, '' octets libres'');');
  H('');
  H('Voir aussi : '#7'MaxAvail'#5'MAXAVAIL'#6);
  H(#1'MKDIR|MkDir');
  H(#2'MkDir'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure MkDir(Chemin : String)');
  H('');
  H('Cr'#130'e un r'#130'pertoire.');
  H('');
  H('Exemple :');
  H('  MkDir(''C:\QP\ESSAIS'');');
  H('');
  H('Voir aussi : '#7'RmDir'#5'RMDIR'#6' '#7'ChDir'#5'CHDIR'#6);
  H(#1'MOVE|Move');
  H(#2'Move'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Move(Var Source, Dest; N : Word)');
  H('');
  H('Copie N octets d''une variable dans une autre.');
  H('');
  H('Exemple :');
  H('  Move(A, B, SizeOf(A));');
  H('');
  H('Voir aussi : '#7'FillChar'#5'FILLCHAR'#6);
  H(#1'NEW|New');
  H(#2'New'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure New(Var P : Pointer)');
  H('');
  H('Cr'#130'e une variable dynamique et range son adresse dans P.');
  H('');
  H('Exemple :');
  H('  New(P); P^ := 10;');
  H('');
  H('Voir aussi : '#7'Dispose'#5'DISPOSE'#6' '#7'Pointer'#5'POINTER'#6);
  H(#1'ODD|Odd');
  H(#2'Odd'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Odd(X : LongInt) : Boolean');
  H('');
  H('Vrai si X est impair.');
  H('');
  H('Exemple :');
  H('  If Odd(N) Then WriteLn(''impair'');');
  H('');
  H('Voir aussi : '#7'Mod'#5'MOD'#6);
  H(#1'ORD|Ord');
  H(#2'Ord'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Ord(X) : LongInt');
  H('');
  H('Rang d''une valeur ordinale (code d''un caract'#138're, rang d''une '#130'num'#130'ration).');
  H('');
  H('Exemple :');
  H('  WriteLn(Ord(''A''));     { 65 }');
  H('');
  H('Voir aussi : '#7'Chr'#5'CHR'#6);
  H(#1'PARAMCOUNT|ParamCount');
  H(#2'ParamCount'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function ParamCount : Word');
  H('');
  H('Nombre de param'#138'tres de la ligne de commande (voir Options -> Arguments du');
  H('programme).');
  H('');
  H('Voir aussi : '#7'ParamStr'#5'PARAMSTR'#6);
  H(#1'PARAMSTR|ParamStr');
  H(#2'ParamStr'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function ParamStr(N : Word) : String');
  H('');
  H('Param'#138'tre N de la ligne de commande ; ParamStr(0) est le nom du programme.');
  H('');
  H('Exemple :');
  H('  For I := 1 To ParamCount Do WriteLn(ParamStr(I));');
  H('');
  H('Voir aussi : '#7'ParamCount'#5'PARAMCOUNT'#6);
  H(#1'PI|Pi');
  H(#2'Pi'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Pi : Real');
  H('');
  H('Le nombre pi (3.14159...).');
  H('');
  H('Exemple :');
  H('  Aire := Pi * Sqr(R);');
  H('');
  H('Voir aussi : '#7'Sin'#5'SIN'#6' '#7'Cos'#5'COS'#6);
  H(#1'POS|Pos');
  H(#2'Pos'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Pos(Sous, S : String) : Byte');
  H('');
  H('Position de Sous dans S (0 si absent).');
  H('');
  H('Exemple :');
  H('  WriteLn(Pos(''Quick'', ''Zero QuickPascal''));   { 6 }');
  H('');
  H('Voir aussi : '#7'Copy'#5'COPY'#6);
  H(#1'PRED|Pred');
  H(#2'Pred'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Pred(X) : m'#136'me type');
  H('');
  H('Valeur pr'#130'c'#130'dente d''un type ordinal.');
  H('');
  H('Voir aussi : '#7'Succ'#5'SUCC'#6' '#7'Dec'#5'DEC'#6);
  H(#1'RANDOM|Random');
  H(#2'Random'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Random [(N : Word)] : Word ou Real');
  H('');
  H('Nombre au hasard : r'#130'el entre 0 et 1, ou entier de 0 '#133' N-1. Appeler');
  H('Randomize au d'#130'but du programme.');
  H('');
  H('Exemple :');
  H('  Randomize; De := Random(6) + 1;');
  H('');
  H('Voir aussi : '#7'Randomize'#5'RANDOMIZE'#6);
  H(#1'RANDOMIZE|Randomize');
  H(#2'Randomize'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Randomize');
  H('');
  H('Initialise le g'#130'n'#130'rateur de nombres au hasard d''apr'#138's l''horloge.');
  H('');
  H('Voir aussi : '#7'Random'#5'RANDOM'#6);
  H(#1'READ|Read');
  H(#2'Read'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Read([Var F;] V1 [, V2...])');
  H('');
  H('Lit des valeurs au clavier (ou dans un fichier) sans passer '#133' la ligne');
  H('suivante.');
  H('');
  H('Voir aussi : '#7'ReadLn'#5'READLN'#6' '#7'Write'#5'WRITE'#6);
  H(#1'READLN|ReadLn');
  H(#2'ReadLn'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure ReadLn([Var F : Text;] [V1, V2...])');
  H('');
  H('Lit des valeurs puis passe '#133' la ligne suivante. Au clavier, attend Entr'#130'e.');
  H('');
  H('Exemple :');
  H('  Write(''Votre nom : ''); ReadLn(Nom);');
  H('');
  H('Voir aussi : '#7'Read'#5'READ'#6' '#7'WriteLn'#5'WRITELN'#6);
  H(#1'RENAME|Rename');
  H(#2'Rename'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Rename(Var F; NouveauNom : String)');
  H('');
  H('Renomme le fichier (ferm'#130') associ'#130' '#133' F.');
  H('');
  H('Voir aussi : '#7'Erase'#5'ERASE'#6);
  H(#1'RESET|Reset');
  H(#2'Reset'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Reset(Var F [; Taille : Word])');
  H('');
  H('Ouvre un fichier existant en lecture (fichier typ'#130' : lecture et '#130'criture).');
  H('');
  H('Exemple :');
  H('  Assign(F, ''DONNEES.TXT''); Reset(F);');
  H('');
  H('Voir aussi : '#7'Rewrite'#5'REWRITE'#6' '#7'Append'#5'APPEND'#6' '#7'IOResult'#5'IORESULT'#6);
  H(#1'REWRITE|Rewrite');
  H(#2'Rewrite'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Rewrite(Var F [; Taille : Word])');
  H('');
  H('Cr'#130'e un fichier (ou le vide s''il existe) et l''ouvre en '#130'criture.');
  H('');
  H('Exemple :');
  H('  Assign(F, ''SORTIE.TXT''); Rewrite(F);');
  H('  WriteLn(F, ''Bonjour''); Close(F);');
  H('');
  H('Voir aussi : '#7'Reset'#5'RESET'#6' '#7'Append'#5'APPEND'#6);
  H(#1'RMDIR|RmDir');
  H(#2'RmDir'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure RmDir(Chemin : String)');
  H('');
  H('Supprime un r'#130'pertoire vide.');
  H('');
  H('Voir aussi : '#7'MkDir'#5'MKDIR'#6);
  H(#1'ROUND|Round');
  H(#2'Round'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Round(X : Real) : LongInt');
  H('');
  H('Arrondit X '#133' l''entier le plus proche.');
  H('');
  H('Exemple :');
  H('  WriteLn(Round(2.6));   { 3 }');
  H('');
  H('Voir aussi : '#7'Trunc'#5'TRUNC'#6' '#7'Int'#5'INT'#6);
  H(#1'SEEK|Seek');
  H(#2'Seek'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Seek(Var F; N : LongInt)');
  H('');
  H('Place la position d''un fichier typ'#130' ou sans type sur l'''#130'l'#130'ment N (0 =');
  H('premier).');
  H('');
  H('Voir aussi : '#7'FilePos'#5'FILEPOS'#6);
  H(#1'SIN|Sin');
  H(#2'Sin'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Sin(X : Real) : Real');
  H('');
  H('Sinus de X (en radians).');
  H('');
  H('Exemple :');
  H('  Y := Sin(Angle * Pi / 180);');
  H('');
  H('Voir aussi : '#7'Cos'#5'COS'#6' '#7'ArcTan'#5'ARCTAN'#6);
  H(#1'SIZEOF|SizeOf');
  H(#2'SizeOf'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function SizeOf(X) : Word');
  H('');
  H('Taille en octets d''une variable ou d''un type.');
  H('');
  H('Exemple :');
  H('  WriteLn(SizeOf(LongInt));   { 4 }');
  H('');
  H('Voir aussi : '#7'FillChar'#5'FILLCHAR'#6);
  H(#1'SQR|Sqr');
  H(#2'Sqr'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Sqr(X) : m'#136'me type');
  H('');
  H('Carr'#130' de X.');
  H('');
  H('Voir aussi : '#7'Sqrt'#5'SQRT'#6);
  H(#1'SQRT|Sqrt');
  H(#2'Sqrt'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Sqrt(X : Real) : Real');
  H('');
  H('Racine carr'#130'e de X (X >= 0).');
  H('');
  H('Exemple :');
  H('  Hyp := Sqrt(Sqr(A) + Sqr(B));');
  H('');
  H('Voir aussi : '#7'Sqr'#5'SQR'#6);
  H(#1'STR|Str');
  H(#2'Str'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Str(X [:Largeur[:Decimales]]; Var S : String)');
  H('');
  H('Convertit un nombre en cha'#140'ne.');
  H('');
  H('Exemple :');
  H('  Str(3.14159:0:2, S);   { ''3.14'' }');
  H('');
  H('Voir aussi : '#7'Val'#5'VAL'#6);
  H(#1'SUCC|Succ');
  H(#2'Succ'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Succ(X) : m'#136'me type');
  H('');
  H('Valeur suivante d''un type ordinal.');
  H('');
  H('Voir aussi : '#7'Pred'#5'PRED'#6' '#7'Inc'#5'INC'#6);
  H(#1'SWAP|Swap');
  H(#2'Swap'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Swap(X : Word) : Word');
  H('');
  H('Echange les deux octets d''un mot.');
  H('');
  H('Voir aussi : '#7'Hi'#5'HI'#6' '#7'Lo'#5'LO'#6);
  H(#1'TRUNC|Trunc');
  H(#2'Trunc'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function Trunc(X : Real) : LongInt');
  H('');
  H('Partie enti'#138're de X (vers z'#130'ro).');
  H('');
  H('Exemple :');
  H('  WriteLn(Trunc(-2.7));  { -2 }');
  H('');
  H('Voir aussi : '#7'Round'#5'ROUND'#6' '#7'Int'#5'INT'#6);
  H(#1'UPCASE|UpCase');
  H(#2'UpCase'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Function UpCase(C : Char) : Char');
  H('');
  H('Majuscule d''une lettre (les autres caract'#138'res sont rendus tels quels).');
  H('');
  H('Exemple :');
  H('  Repeat C := UpCase(ReadKey); Until C In [''O'', ''N''];');
  H('');
  H('Voir aussi : '#7'Char'#5'CHAR'#6);
End;

Procedure HelpData6;
Begin
  H(#1'VAL|Val');
  H(#2'Val'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Val(S : String; Var X; Var Code : Integer)');
  H('');
  H('Convertit une cha'#140'ne en nombre ; Code = 0 si r'#130'ussi, sinon la position du');
  H('caract'#138're fautif.');
  H('');
  H('Exemple :');
  H('  Val(''123'', N, Code);');
  H('  If Code <> 0 Then WriteLn(''Nombre incorrect'');');
  H('');
  H('Voir aussi : '#7'Str'#5'STR'#6);
  H(#1'WRITE|Write');
  H(#2'Write'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Write([Var F;] V1 [, V2...])');
  H('');
  H('Affiche des valeurs (ou les '#130'crit dans un fichier) sans passer '#133' la ligne.');
  H('V:L aligne sur L colonnes ; V:L:D pour un r'#130'el avec D d'#130'cimales.');
  H('');
  H('Exemple :');
  H('  Write(''Total : '', Total:8:2);');
  H('');
  H('Voir aussi : '#7'WriteLn'#5'WRITELN'#6);
  H(#1'WRITELN|WriteLn');
  H(#2'WriteLn'#3' (unit'#130' '#7'System'#5'SYSTEM'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure WriteLn([Var F : Text;] [V1, V2...])');
  H('');
  H('Comme Write, puis passe '#133' la ligne.');
  H('');
  H('Exemple :');
  H('  WriteLn(''Bonjour de Zero QuickPascal !'');');
  H('');
  H('Voir aussi : '#7'Write'#5'WRITE'#6' '#7'ReadLn'#5'READLN'#6);
  H(#1'CLRSCR|ClrScr');
  H(#2'ClrScr'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure ClrScr');
  H('');
  H('Efface l'''#130'cran (ou la fen'#136'tre de Window) et place le curseur en haut '#133);
  H('gauche.');
  H('');
  H('Voir aussi : '#7'ClrEol'#5'CLREOL'#6' '#7'GotoXY'#5'GOTOXY'#6);
  H(#1'CLREOL|ClrEol');
  H(#2'ClrEol'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure ClrEol');
  H('');
  H('Efface la ligne depuis le curseur jusqu''au bout.');
  H('');
  H('Voir aussi : '#7'ClrScr'#5'CLRSCR'#6);
  H(#1'DELAY|Delay');
  H(#2'Delay'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Delay(Ms : Word)');
  H('');
  H('Attend Ms millisecondes.');
  H('');
  H('Exemple :');
  H('  Delay(500);');
  H('');
  H('Voir aussi : '#7'Sound'#5'SOUND'#6);
  H(#1'DELLINE|DelLine');
  H(#2'DelLine'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure DelLine');
  H('');
  H('Supprime la ligne du curseur ; les lignes du dessous remontent.');
  H('');
  H('Voir aussi : '#7'InsLine'#5'INSLINE'#6);
  H(#1'GOTOXY|GotoXY');
  H(#2'GotoXY'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GotoXY(X, Y : Byte)');
  H('');
  H('Place le curseur en colonne X, ligne Y (1, 1 = en haut '#133' gauche).');
  H('');
  H('Exemple :');
  H('  GotoXY(30, 12); Write(''Au centre'');');
  H('');
  H('Voir aussi : '#7'WhereX'#5'WHEREX'#6' '#7'WhereY'#5'WHEREY'#6);
  H(#1'HIGHVIDEO|HighVideo');
  H(#2'HighVideo'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure HighVideo');
  H('');
  H('Texte en couleur intense.');
  H('');
  H('Voir aussi : '#7'LowVideo'#5'LOWVIDEO'#6' '#7'NormVideo'#5'NORMVIDEO'#6);
  H(#1'INSLINE|InsLine');
  H(#2'InsLine'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure InsLine');
  H('');
  H('Ins'#138're une ligne vide '#133' la ligne du curseur.');
  H('');
  H('Voir aussi : '#7'DelLine'#5'DELLINE'#6);
  H(#1'KEYPRESSED|KeyPressed');
  H(#2'KeyPressed'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Function KeyPressed : Boolean');
  H('');
  H('Vrai si une touche attend d'''#136'tre lue (sans la lire).');
  H('');
  H('Exemple :');
  H('  Repeat ... Until KeyPressed;');
  H('');
  H('Voir aussi : '#7'ReadKey'#5'READKEY'#6);
  H(#1'LOWVIDEO|LowVideo');
  H(#2'LowVideo'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure LowVideo');
  H('');
  H('Texte en couleur normale (non intense).');
  H('');
  H('Voir aussi : '#7'HighVideo'#5'HIGHVIDEO'#6);
  H(#1'NORMVIDEO|NormVideo');
  H(#2'NormVideo'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure NormVideo');
  H('');
  H('Couleurs du d'#130'but du programme.');
  H('');
  H('Voir aussi : '#7'TextColor'#5'TEXTCOLOR'#6);
  H(#1'NOSOUND|NoSound');
  H(#2'NoSound'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure NoSound');
  H('');
  H('Arr'#136'te le son de Sound.');
  H('');
  H('Voir aussi : '#7'Sound'#5'SOUND'#6);
  H(#1'READKEY|ReadKey');
  H(#2'ReadKey'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Function ReadKey : Char');
  H('');
  H('Lit une touche sans l''afficher. Une touche sp'#130'ciale (fl'#138'che, F1...) donne');
  H('#0 puis son code.');
  H('');
  H('Exemple :');
  H('  C := ReadKey;');
  H('  If C = #0 Then Code := Ord(ReadKey);');
  H('');
  H('Voir aussi : '#7'KeyPressed'#5'KEYPRESSED'#6);
  H(#1'SOUND|Sound');
  H(#2'Sound'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Sound(Frequence : Word)');
  H('');
  H('Emet un son continu (jusqu'''#133' NoSound).');
  H('');
  H('Exemple :');
  H('  Sound(440); Delay(200); NoSound;');
  H('');
  H('Voir aussi : '#7'NoSound'#5'NOSOUND'#6' '#7'Delay'#5'DELAY'#6);
  H(#1'TEXTBACKGROUND|TextBackground');
  H(#2'TextBackground'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure TextBackground(Couleur : Byte)');
  H('');
  H('Couleur du fond (0 '#133' 7) pour le texte '#130'crit ensuite.');
  H('');
  H('Exemple :');
  H('  TextBackground(Blue);');
  H('');
  H('Voir aussi : '#7'TextColor'#5'TEXTCOLOR'#6' '#7'Couleurs'#5'COULEURS'#6);
  H(#1'TEXTCOLOR|TextColor');
  H(#2'TextColor'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure TextColor(Couleur : Byte)');
  H('');
  H('Couleur du texte (0 '#133' 15, + Blink pour clignoter).');
  H('');
  H('Exemple :');
  H('  TextColor(Yellow); WriteLn(''Attention'');');
  H('');
  H('Voir aussi : '#7'TextBackground'#5'TEXTBACKGROUND'#6' '#7'Couleurs'#5'COULEURS'#6);
  H(#1'WHEREX|WhereX');
  H(#2'WhereX'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Function WhereX : Byte');
  H('');
  H('Colonne du curseur.');
  H('');
  H('Voir aussi : '#7'GotoXY'#5'GOTOXY'#6' '#7'WhereY'#5'WHEREY'#6);
  H(#1'WHEREY|WhereY');
  H(#2'WhereY'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Function WhereY : Byte');
  H('');
  H('Ligne du curseur.');
  H('');
  H('Voir aussi : '#7'GotoXY'#5'GOTOXY'#6' '#7'WhereX'#5'WHEREX'#6);
  H(#1'WINDOW|Window');
  H(#2'Window'#3' (unit'#130' '#7'Crt'#5'CRT'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Window(X1, Y1, X2, Y2 : Byte)');
  H('');
  H('Limite l''affichage '#133' une fen'#136'tre de l'''#130'cran.');
  H('');
  H('Exemple :');
  H('  Window(10, 5, 70, 20); ClrScr;');
  H('');
  H('Voir aussi : '#7'ClrScr'#5'CLRSCR'#6);
  H(#1'DISKFREE|DiskFree');
  H(#2'DiskFree'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function DiskFree(Lecteur : Byte) : LongInt');
  H('');
  H('Place libre sur un lecteur (0 = courant, 3 = C:).');
  H('');
  H('Exemple :');
  H('  WriteLn(DiskFree(3) Div 1024, '' Ko libres'');');
  H('');
  H('Voir aussi : '#7'DiskSize'#5'DISKSIZE'#6);
  H(#1'DISKSIZE|DiskSize');
  H(#2'DiskSize'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function DiskSize(Lecteur : Byte) : LongInt');
  H('');
  H('Taille d''un lecteur.');
  H('');
  H('Voir aussi : '#7'DiskFree'#5'DISKFREE'#6);
  H(#1'DOSVERSION|DosVersion');
  H(#2'DosVersion'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function DosVersion : Word');
  H('');
  H('Version du syst'#138'me (octet faible : majeure).');
  H(#1'ENVCOUNT|EnvCount');
  H(#2'EnvCount'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function EnvCount : Integer');
  H('');
  H('Nombre de variables d''environnement.');
  H('');
  H('Voir aussi : '#7'EnvStr'#5'ENVSTR'#6' '#7'GetEnv'#5'GETENV'#6);
  H(#1'ENVSTR|EnvStr');
  H(#2'EnvStr'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function EnvStr(N : Integer) : String');
  H('');
  H('Variable d''environnement N, sous la forme NOM=valeur.');
  H('');
  H('Voir aussi : '#7'EnvCount'#5'ENVCOUNT'#6);
  H(#1'EXEC|Exec');
  H(#2'Exec'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure Exec(Programme, Parametres : String)');
  H('');
  H('Lance un autre programme et attend sa fin ; DosExitCode rend son code de');
  H('sortie.');
  H('');
  H('Exemple :');
  H('  Exec(''C:\CMD.EXE'', ''/C DIR'');');
  H('');
  H('Voir aussi : '#7'DosError'#5'DOSERROR'#6);
  H(#1'FEXPAND|FExpand');
  H(#2'FExpand'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function FExpand(Nom : String) : String');
  H('');
  H('Chemin complet d''un nom de fichier.');
  H('');
  H('Voir aussi : '#7'FSplit'#5'FSPLIT'#6);
  H(#1'FINDFIRST|FindFirst');
  H(#2'FindFirst'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure FindFirst(Masque : String; Attr : Word; Var S : SearchRec)');
  H('');
  H('Cherche le premier fichier qui correspond au masque ; DosError = 0 si');
  H('trouv'#130'. S.Name, S.Size, S.Time, S.Attr d'#130'crivent le fichier.');
  H('');
  H('Exemple :');
  H('  FindFirst(''*.PAS'', AnyFile, S);');
  H('  While DosError = 0 Do');
  H('  Begin WriteLn(S.Name); FindNext(S); End;');
  H('');
  H('Voir aussi : '#7'FindNext'#5'FINDNEXT'#6);
  H(#1'FINDNEXT|FindNext');
  H(#2'FindNext'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure FindNext(Var S : SearchRec)');
  H('');
  H('Fichier suivant d''une recherche commenc'#130'e par FindFirst.');
  H('');
  H('Voir aussi : '#7'FindFirst'#5'FINDFIRST'#6);
  H(#1'FSPLIT|FSplit');
  H(#2'FSplit'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure FSplit(Nom : String; Var Rep, Base, Ext : String)');
  H('');
  H('D'#130'coupe un nom de fichier en r'#130'pertoire, nom et extension.');
  H('');
  H('Voir aussi : '#7'FExpand'#5'FEXPAND'#6);
  H(#1'GETDATE|GetDate');
  H(#2'GetDate'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GetDate(Var Annee, Mois, Jour, JourSemaine : Word)');
  H('');
  H('Date du syst'#138'me.');
  H('');
  H('Exemple :');
  H('  GetDate(A, M, J, S); WriteLn(J, ''/'', M, ''/'', A);');
  H('');
  H('Voir aussi : '#7'GetTime'#5'GETTIME'#6);
  H(#1'GETENV|GetEnv');
  H(#2'GetEnv'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Function GetEnv(Nom : String) : String');
  H('');
  H('Valeur d''une variable d''environnement.');
  H('');
  H('Exemple :');
  H('  WriteLn(GetEnv(''PATH''));');
  H('');
  H('Voir aussi : '#7'EnvStr'#5'ENVSTR'#6);
  H(#1'GETFATTR|GetFAttr');
  H(#2'GetFAttr'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GetFAttr(Var F; Var Attr : Word)');
  H('');
  H('Attributs d''un fichier (ReadOnly, Hidden, SysFile, Archive...).');
  H('');
  H('Voir aussi : '#7'FindFirst'#5'FINDFIRST'#6);
  H(#1'GETTIME|GetTime');
  H(#2'GetTime'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure GetTime(Var Heure, Minute, Seconde, Centieme : Word)');
  H('');
  H('Heure du syst'#138'me.');
  H('');
  H('Exemple :');
  H('  GetTime(H, M, S, C); WriteLn(H, '':'', M);');
  H('');
  H('Voir aussi : '#7'GetDate'#5'GETDATE'#6);
  H(#1'DOSERROR|DosError');
  H(#2'DosError'#3' (unit'#130' '#7'Dos'#5'DOS'#6')');
  H('');
  H('Syntaxe :');
  H('  Var DosError : Integer');
  H('');
  H('R'#130'sultat de la derni'#138're routine de l''unit'#130' Dos (0 = r'#130'ussi ; 2 fichier');
  H('introuvable, 18 plus de fichier).');
  H('');
  H('Voir aussi : '#7'FindFirst'#5'FINDFIRST'#6);
  H(#1'_SETVIDEOMODE|_SetVideoMode');
  H(#2'_SetVideoMode'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Function _SetVideoMode(Mode : Integer) : Integer');
  H('');
  H('Passe en mode graphique (_VRES16COLOR : 640 x 480, 16 couleurs ;');
  H('_MRES256COLOR : 320 x 200, 256 couleurs ; _MAXRESMODE...) ou revient au');
  H('texte (_DEFAULTMODE). Rend le nombre de lignes de texte, 0 si le mode est');
  H('refus'#130'. Sous OS2-Zero, le dessin se fait dans une fen'#136'tre du bureau.');
  H('');
  H('Exemple :');
  H('  If _SetVideoMode(_VRES16COLOR) = 0 Then Halt(1);');
  H('  ...');
  H('  _SetVideoMode(_DEFAULTMODE);');
  H('');
  H('Voir aussi : '#7'_ClearScreen'#5'_CLEARSCREEN'#6' '#7'_GetVideoConfig'#5'_GETVIDEOCONFIG'#6);
End;

Procedure HelpData7;
Begin
  H(#1'_CLEARSCREEN|_ClearScreen');
  H(#2'_ClearScreen'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _ClearScreen(Zone : Integer)');
  H('');
  H('Efface l'''#130'cran (_GCLEARSCREEN), la zone de vue (_GVIEWPORT) ou la fen'#136'tre');
  H('de texte (_GWINDOW) avec la couleur de fond.');
  H('');
  H('Exemple :');
  H('  _ClearScreen(_GCLEARSCREEN);');
  H('');
  H('Voir aussi : '#7'_SetBkColor'#5'_SETBKCOLOR'#6);
  H(#1'_SETCOLOR|_SetColor');
  H(#2'_SetColor'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetColor(Couleur : Integer)');
  H('');
  H('Couleur des lignes, rectangles, ellipses et points dessin'#130's ensuite (0 '#133);
  H('15 en 16 couleurs).');
  H('');
  H('Exemple :');
  H('  _SetColor(14);   { jaune }');
  H('');
  H('Voir aussi : '#7'_GetColor'#5'_GETCOLOR'#6' '#7'_SetBkColor'#5'_SETBKCOLOR'#6);
  H(#1'_GETCOLOR|_GetColor');
  H(#2'_GetColor'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Function _GetColor : Integer');
  H('');
  H('Couleur de dessin courante.');
  H('');
  H('Voir aussi : '#7'_SetColor'#5'_SETCOLOR'#6);
  H(#1'_SETBKCOLOR|_SetBkColor');
  H(#2'_SetBkColor'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetBkColor(Couleur : LongInt)');
  H('');
  H('Couleur du fond (utilis'#130'e par _ClearScreen).');
  H('');
  H('Voir aussi : '#7'_ClearScreen'#5'_CLEARSCREEN'#6);
  H(#1'_MOVETO|_MoveTo');
  H(#2'_MoveTo'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _MoveTo(X, Y : Integer)');
  H('');
  H('D'#130'place la position graphique sans dessiner.');
  H('');
  H('Exemple :');
  H('  _MoveTo(0, 0); _LineTo(639, 479);');
  H('');
  H('Voir aussi : '#7'_LineTo'#5'_LINETO'#6);
  H(#1'_LINETO|_LineTo');
  H(#2'_LineTo'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _LineTo(X, Y : Integer)');
  H('');
  H('Trace une ligne de la position graphique jusqu'''#133' (X, Y), qui devient la');
  H('nouvelle position.');
  H('');
  H('Voir aussi : '#7'_MoveTo'#5'_MOVETO'#6' '#7'_SetLineStyle'#5'_SETLINESTYLE'#6);
  H(#1'_RECTANGLE|_Rectangle');
  H(#2'_Rectangle'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _Rectangle(Mode, X1, Y1, X2, Y2 : Integer)');
  H('');
  H('Rectangle : contour (_GBORDER) ou plein (_GFILLINTERIOR).');
  H('');
  H('Exemple :');
  H('  _Rectangle(_GBORDER, 10, 10, 200, 100);');
  H('');
  H('Voir aussi : '#7'_Ellipse'#5'_ELLIPSE'#6);
  H(#1'_ELLIPSE|_Ellipse');
  H(#2'_Ellipse'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _Ellipse(Mode, X1, Y1, X2, Y2 : Integer)');
  H('');
  H('Ellipse inscrite dans le rectangle (X1, Y1)-(X2, Y2) : contour (_GBORDER)');
  H('ou pleine (_GFILLINTERIOR).');
  H('');
  H('Exemple :');
  H('  _Ellipse(_GFILLINTERIOR, 100, 100, 300, 200);');
  H('');
  H('Voir aussi : '#7'_Rectangle'#5'_RECTANGLE'#6' '#7'_Arc'#5'_ARC'#6' '#7'_Pie'#5'_PIE'#6);
  H(#1'_ARC|_Arc');
  H(#2'_Arc'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _Arc(X1, Y1, X2, Y2, X3, Y3, X4, Y4 : Integer)');
  H('');
  H('Arc de l''ellipse inscrite dans (X1, Y1)-(X2, Y2), du rayon qui passe par');
  H('(X3, Y3) '#133' celui qui passe par (X4, Y4).');
  H('');
  H('Voir aussi : '#7'_Ellipse'#5'_ELLIPSE'#6' '#7'_Pie'#5'_PIE'#6);
  H(#1'_PIE|_Pie');
  H(#2'_Pie'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _Pie(Mode, X1, Y1, X2, Y2, X3, Y3, X4, Y4 : Integer)');
  H('');
  H('Part de tarte (comme _Arc, ferm'#130'e par deux rayons).');
  H('');
  H('Voir aussi : '#7'_Arc'#5'_ARC'#6);
  H(#1'_SETPIXEL|_SetPixel');
  H(#2'_SetPixel'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetPixel(X, Y : Integer)');
  H('');
  H('Allume un point dans la couleur courante.');
  H('');
  H('Exemple :');
  H('  _SetPixel(320, 240);');
  H('');
  H('Voir aussi : '#7'_GetPixel'#5'_GETPIXEL'#6);
  H(#1'_GETPIXEL|_GetPixel');
  H(#2'_GetPixel'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Function _GetPixel(X, Y : Integer) : Integer');
  H('');
  H('Couleur d''un point.');
  H('');
  H('Voir aussi : '#7'_SetPixel'#5'_SETPIXEL'#6);
  H(#1'_FLOODFILL|_FloodFill');
  H(#2'_FloodFill'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _FloodFill(X, Y, Bordure : Integer)');
  H('');
  H('Remplit une zone, '#133' partir de (X, Y), jusqu''aux points de la couleur');
  H('Bordure.');
  H('');
  H('Voir aussi : '#7'_SetFillMask'#5'_SETFILLMASK'#6);
  H(#1'_SETLINESTYLE|_SetLineStyle');
  H(#2'_SetLineStyle'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetLineStyle(Masque : Word)');
  H('');
  H('Motif des lignes : $FFFF plein, $AAAA pointill'#130'...');
  H('');
  H('Voir aussi : '#7'_LineTo'#5'_LINETO'#6);
  H(#1'_SETFILLMASK|_SetFillMask');
  H(#2'_SetFillMask'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetFillMask(Masque : _FillMask)');
  H('');
  H('Motif de remplissage (8 octets de 8 points).');
  H('');
  H('Voir aussi : '#7'_FloodFill'#5'_FLOODFILL'#6);
  H(#1'_SETTEXTPOSITION|_SetTextPosition');
  H(#2'_SetTextPosition'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetTextPosition(Ligne, Colonne : Integer)');
  H('');
  H('Position du texte '#130'crit par _OutText (1, 1 = en haut '#133' gauche).');
  H('');
  H('Exemple :');
  H('  _SetTextPosition(2, 10); _OutText(''Bonjour'');');
  H('');
  H('Voir aussi : '#7'_OutText'#5'_OUTTEXT'#6);
  H(#1'_OUTTEXT|_OutText');
  H(#2'_OutText'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _OutText(Texte : String)');
  H('');
  H('Ecrit un texte '#133' la position de texte courante, dans la couleur de');
  H('_SetTextColor.');
  H('');
  H('Voir aussi : '#7'_SetTextPosition'#5'_SETTEXTPOSITION'#6' '#7'_SetTextColor'#5'_SETTEXTCOLOR'#6);
  H(#1'_SETTEXTCOLOR|_SetTextColor');
  H(#2'_SetTextColor'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetTextColor(Couleur : Integer)');
  H('');
  H('Couleur du texte de _OutText.');
  H('');
  H('Voir aussi : '#7'_OutText'#5'_OUTTEXT'#6);
  H(#1'_GETVIDEOCONFIG|_GetVideoConfig');
  H(#2'_GetVideoConfig'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _GetVideoConfig(Var Config : _VideoConfig)');
  H('');
  H('Caract'#130'ristiques du mode : NumXPixels, NumYPixels, NumColors, NumTextCols,');
  H('NumTextRows, Mode, Adapter...');
  H('');
  H('Exemple :');
  H('  _GetVideoConfig(Vc); WriteLn(Vc.NumXPixels);');
  H('');
  H('Voir aussi : '#7'_SetVideoMode'#5'_SETVIDEOMODE'#6);
  H(#1'_SETVIEWPORT|_SetViewPort');
  H(#2'_SetViewPort'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetViewPort(X1, Y1, X2, Y2 : Integer)');
  H('');
  H('Limite le dessin '#133' une zone ; l''origine (0, 0) devient son coin sup'#130'rieur');
  H('gauche.');
  H('');
  H('Voir aussi : '#7'_SetViewOrg'#5'_SETVIEWORG'#6' '#7'_SetWindow'#5'_SETWINDOW'#6);
  H(#1'_SETVIEWORG|_SetViewOrg');
  H(#2'_SetViewOrg'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetViewOrg(X, Y : Integer; Var Ancienne : _XYCoord)');
  H('');
  H('D'#130'place l''origine des coordonn'#130'es.');
  H('');
  H('Voir aussi : '#7'_SetViewPort'#5'_SETVIEWPORT'#6);
  H(#1'_SETWINDOW|_SetWindow');
  H(#2'_SetWindow'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _SetWindow(Inverser : Boolean; X1, Y1, X2, Y2 : Real)');
  H('');
  H('Coordonn'#130'es r'#130'elles ('#174' fen'#136'tre '#175') pour les routines en _W.');
  H('');
  H('Voir aussi : '#7'_SetViewPort'#5'_SETVIEWPORT'#6);
  H(#1'_GRSTATUS|_GrStatus');
  H(#2'_GrStatus'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Function _GrStatus : Integer');
  H('');
  H('R'#130'sultat de la derni'#138're routine graphique (_GROK = 0 ; n'#130'gatif : erreur ;');
  H('positif : avertissement).');
  H('');
  H('Voir aussi : '#7'_SetVideoMode'#5'_SETVIDEOMODE'#6);
  H(#1'_OUTGTEXT|_OutGText');
  H(#2'_OutGText'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _OutGText(Texte : String)');
  H('');
  H('Ecrit un texte dans la police graphique choisie par _SetFont.');
  H('');
  H('Voir aussi : '#7'_SetFont'#5'_SETFONT'#6);
  H(#1'_SETFONT|_SetFont');
  H(#2'_SetFont'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Function _SetFont(Options : CString) : Integer');
  H('');
  H('Choisit une police graphique enregistr'#130'e par _RegisterFonts.');
  H('');
  H('Voir aussi : '#7'_OutGText'#5'_OUTGTEXT'#6);
  H(#1'_GETIMAGE|_GetImage');
  H(#2'_GetImage'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _GetImage(X1, Y1, X2, Y2 : Integer; Var Tampon)');
  H('');
  H('Copie une zone de l'''#130'cran dans un tampon (taille : _ImageSize).');
  H('');
  H('Voir aussi : '#7'_PutImage'#5'_PUTIMAGE'#6);
  H(#1'_PUTIMAGE|_PutImage');
  H(#2'_PutImage'#3' (unit'#130' '#7'MSGraph'#5'MSGRAPH'#6')');
  H('');
  H('Syntaxe :');
  H('  Procedure _PutImage(X, Y : Integer; Var Tampon; Action : Integer)');
  H('');
  H('Affiche une image copi'#130'e par _GetImage (_GPSET, _GXOR...).');
  H('');
  H('Voir aussi : '#7'_GetImage'#5'_GETIMAGE'#6);
  H(#1'LST|Lst');
  H(#2'Lst'#3' (unit'#130' '#7'Printer'#5'PRINTER'#6')');
  H('');
  H('Syntaxe :');
  H('  Var Lst : Text');
  H('');
  H('Fichier texte de l''imprimante, ouvert par l''unit'#130' Printer.');
  H('');
  H('Exemple :');
  H('  Uses Printer;');
  H('  ...');
  H('  WriteLn(Lst, ''Imprim'#130' par Zero QuickPascal'');');
  H('');
  H('Voir aussi : '#7'Printer'#5'PRINTER'#6);
  H(#1'SYSTEM|Unit'#130' System');
  H(#2'Unit'#130' System'#3);
  H('');
  H('Toujours pr'#130'sente (pas besoin de Uses) : entr'#130'es/sorties, cha'#140'nes, calcul,');
  H('m'#130'moire, fichiers.');
  H('');
  H('  '#7'Abs'#5'ABS'#6'             '#7'Addr'#5'ADDR'#6'            '#7'Append'#5'APPEND'#6'          '#7'ArcTan'#5'ARCTAN'#6);
  H('  '#7'Assign'#5'ASSIGN'#6'          '#7'BlockRead'#5'BLOCKREAD'#6'       '#7'BlockWrite'#5'BLOCKWRITE'#6'      '#7'ChDir'#5'CHDIR'#6);
  H('  '#7'Chr'#5'CHR'#6'             '#7'Close'#5'CLOSE'#6'           '#7'Concat'#5'CONCAT'#6'          '#7'Copy'#5'COPY'#6);
  H('  '#7'Cos'#5'COS'#6'             '#7'Dec'#5'DEC'#6'             '#7'Delete'#5'DELETE'#6'          '#7'Dispose'#5'DISPOSE'#6);
  H('  '#7'Eof'#5'EOF'#6'             '#7'Eoln'#5'EOLN'#6'            '#7'Erase'#5'ERASE'#6'           '#7'Exp'#5'EXP'#6);
  H('  '#7'FilePos'#5'FILEPOS'#6'         '#7'FileSize'#5'FILESIZE'#6'        '#7'FillChar'#5'FILLCHAR'#6'        '#7'Frac'#5'FRAC'#6);
  H('  '#7'FreeMem'#5'FREEMEM'#6'         '#7'GetDir'#5'GETDIR'#6'          '#7'GetMem'#5'GETMEM'#6'          '#7'Hi'#5'HI'#6);
  H('  '#7'Inc'#5'INC'#6'             '#7'Insert'#5'INSERT'#6'          '#7'Int'#5'INT'#6'             '#7'IOResult'#5'IORESULT'#6);
  H('  '#7'Length'#5'LENGTH'#6'          '#7'Ln'#5'LN'#6'              '#7'Lo'#5'LO'#6'              '#7'MaxAvail'#5'MAXAVAIL'#6);
  H('  '#7'MemAvail'#5'MEMAVAIL'#6'        '#7'MkDir'#5'MKDIR'#6'           '#7'Move'#5'MOVE'#6'            '#7'New'#5'NEW'#6);
  H('  '#7'Odd'#5'ODD'#6'             '#7'Ord'#5'ORD'#6'             '#7'ParamCount'#5'PARAMCOUNT'#6'      '#7'ParamStr'#5'PARAMSTR'#6);
  H('  '#7'Pi'#5'PI'#6'              '#7'Pos'#5'POS'#6'             '#7'Pred'#5'PRED'#6'            '#7'Random'#5'RANDOM'#6);
  H('  '#7'Randomize'#5'RANDOMIZE'#6'       '#7'Read'#5'READ'#6'            '#7'ReadLn'#5'READLN'#6'          '#7'Rename'#5'RENAME'#6);
  H('  '#7'Reset'#5'RESET'#6'           '#7'Rewrite'#5'REWRITE'#6'         '#7'RmDir'#5'RMDIR'#6'           '#7'Round'#5'ROUND'#6);
  H('  '#7'Seek'#5'SEEK'#6'            '#7'Sin'#5'SIN'#6'             '#7'SizeOf'#5'SIZEOF'#6'          '#7'Sqr'#5'SQR'#6);
  H('  '#7'Sqrt'#5'SQRT'#6'            '#7'Str'#5'STR'#6'             '#7'Succ'#5'SUCC'#6'            '#7'Swap'#5'SWAP'#6);
  H('  '#7'Trunc'#5'TRUNC'#6'           '#7'UpCase'#5'UPCASE'#6'          '#7'Val'#5'VAL'#6'             '#7'Write'#5'WRITE'#6);
  H('  '#7'WriteLn'#5'WRITELN'#6);
  H(#1'CRT|Unit'#130' Crt');
  H(#2'Unit'#130' Crt'#3);
  H('');
  H('Ecran texte et clavier : couleurs, position du curseur, touches, son.');
  H('Ecrire Uses Crt;');
  H('');
  H('  '#7'ClrEol'#5'CLREOL'#6'          '#7'ClrScr'#5'CLRSCR'#6'          '#7'Delay'#5'DELAY'#6'           '#7'DelLine'#5'DELLINE'#6);
  H('  '#7'GotoXY'#5'GOTOXY'#6'          '#7'HighVideo'#5'HIGHVIDEO'#6'       '#7'InsLine'#5'INSLINE'#6'         '#7'KeyPressed'#5'KEYPRESSED'#6);
  H('  '#7'LowVideo'#5'LOWVIDEO'#6'        '#7'NormVideo'#5'NORMVIDEO'#6'       '#7'NoSound'#5'NOSOUND'#6'         '#7'ReadKey'#5'READKEY'#6);
  H('  '#7'Sound'#5'SOUND'#6'           '#7'TextBackground'#5'TEXTBACKGROUND'#6'  '#7'TextColor'#5'TEXTCOLOR'#6'       '#7'WhereX'#5'WHEREX'#6);
  H('  '#7'WhereY'#5'WHEREY'#6'          '#7'Window'#5'WINDOW'#6);
  H('');
  H('Voir aussi : '#7'Couleurs'#5'COULEURS'#6);
  H(#1'DOS|Unit'#130' Dos');
  H(#2'Unit'#130' Dos'#3);
  H('');
  H('Fichiers et r'#130'pertoires, date et heure, environnement, lancement de');
  H('programmes. Ecrire Uses Dos;');
  H('');
  H('  '#7'DiskFree'#5'DISKFREE'#6'        '#7'DiskSize'#5'DISKSIZE'#6'        '#7'DosError'#5'DOSERROR'#6'        '#7'DosVersion'#5'DOSVERSION'#6);
  H('  '#7'EnvCount'#5'ENVCOUNT'#6'        '#7'EnvStr'#5'ENVSTR'#6'          '#7'Exec'#5'EXEC'#6'            '#7'FExpand'#5'FEXPAND'#6);
  H('  '#7'FindFirst'#5'FINDFIRST'#6'       '#7'FindNext'#5'FINDNEXT'#6'        '#7'FSplit'#5'FSPLIT'#6'          '#7'GetDate'#5'GETDATE'#6);
  H('  '#7'GetEnv'#5'GETENV'#6'          '#7'GetFAttr'#5'GETFATTR'#6'        '#7'GetTime'#5'GETTIME'#6);
  H(#1'MSGRAPH|Unit'#130' MSGraph');
  H(#2'Unit'#130' MSGraph'#3);
  H('');
  H('Graphisme de QuickPascal (OS2PC --quickpascal). Ecrire Uses MSGraph; Sous');
  H('OS2-Zero, le dessin se fait dans une fen'#136'tre du bureau (W32GUI).');
  H('Constantes : _DEFAULTMODE, _VRES16COLOR, _MRES256COLOR, _GBORDER,');
  H('_GFILLINTERIOR, _GCLEARSCREEN...');
  H('');
  H('  '#7'_Arc'#5'_ARC'#6'            '#7'_ClearScreen'#5'_CLEARSCREEN'#6'    '#7'_Ellipse'#5'_ELLIPSE'#6'        '#7'_FloodFill'#5'_FLOODFILL'#6);
  H('  '#7'_GetColor'#5'_GETCOLOR'#6'       '#7'_GetImage'#5'_GETIMAGE'#6'       '#7'_GetPixel'#5'_GETPIXEL'#6'       '#7'_GetVideoConfig'#5'_GETVIDEOCONFIG'#6);
  H('  '#7'_GrStatus'#5'_GRSTATUS'#6'       '#7'_LineTo'#5'_LINETO'#6'         '#7'_MoveTo'#5'_MOVETO'#6'         '#7'_OutGText'#5'_OUTGTEXT'#6);
  H('  '#7'_OutText'#5'_OUTTEXT'#6'        '#7'_Pie'#5'_PIE'#6'            '#7'_PutImage'#5'_PUTIMAGE'#6'       '#7'_Rectangle'#5'_RECTANGLE'#6);
  H('  '#7'_SetBkColor'#5'_SETBKCOLOR'#6'     '#7'_SetColor'#5'_SETCOLOR'#6'       '#7'_SetFillMask'#5'_SETFILLMASK'#6'    '#7'_SetFont'#5'_SETFONT'#6);
  H('  '#7'_SetLineStyle'#5'_SETLINESTYLE'#6'   '#7'_SetPixel'#5'_SETPIXEL'#6'       '#7'_SetTextColor'#5'_SETTEXTCOLOR'#6'   '#7'_SetTextPosition'#5'_SETTEXTPOSITION'#6);
  H('  '#7'_SetVideoMode'#5'_SETVIDEOMODE'#6'   '#7'_SetViewOrg'#5'_SETVIEWORG'#6'     '#7'_SetViewPort'#5'_SETVIEWPORT'#6'    '#7'_SetWindow'#5'_SETWINDOW'#6);
  H(#1'PRINTER|Unit'#130' Printer');
  H(#2'Unit'#130' Printer'#3);
  H('');
  H('Impression : Uses Printer; donne le fichier texte Lst, reli'#130' '#133);
  H('l''imprimante.');
  H('');
  H('  '#7'Lst'#5'LST'#6);
  H(#1'INDEX|Index');
  H(#2'Index alphab'#130'tique'#3);
  H('');
  H('Choisissez une lettre :');
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('F1 sur un mot de l'''#130'diteur ouvre directement sa rubrique ; un mot');
  H('sans rubrique m'#138'ne '#133' la lettre de l''index.');
  H(#1'IDX_A|Index A');
  H(#2'Index : A'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'A propos de Zero QuickPascal'#5'APROPOS'#6'        '#4'Append'#5'APPEND'#6);
  H('  '#4'Abs'#5'ABS'#6'                                 '#4'_Arc'#5'_ARC'#6);
  H('  '#4'Addr'#5'ADDR'#6'                                '#4'ArcTan'#5'ARCTAN'#6);
  H('  '#4'Affectation'#5'AFFECTATION'#6'                         '#4'Array'#5'ARRAY'#6);
  H('  '#4'Aide sur l''aide'#5'AIDEAIDE'#6'                     '#4'Asm'#5'INLINE'#6);
  H('  '#4'And'#5'AND'#6'                                 '#4'Assign'#5'ASSIGN'#6);
  H(#1'IDX_B|Index B');
  H(#2'Index : B'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Begin'#5'BEGIN'#6'                               '#4'Blue'#5'COULEURS'#6);
  H('  '#4'Black'#5'COULEURS'#6'                               '#4'Boolean'#5'BOOLEAN'#6);
  H('  '#4'Blink'#5'COULEURS'#6'                               '#4'Brown'#5'COULEURS'#6);
  H('  '#4'BlockRead'#5'BLOCKREAD'#6'                           '#4'Byte'#5'INTEGER'#6);
  H('  '#4'BlockWrite'#5'BLOCKWRITE'#6'                          ');
  H(#1'IDX_C|Index C');
  H(#2'Index : C'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Cardinal'#5'INTEGER'#6'                            '#4'Comp'#5'REAL'#6);
  H('  '#4'Case'#5'CASE'#6'                                '#4'Compiler un programme'#5'COMPILATION'#6);
  H('  '#4'Char'#5'CHAR'#6'                                '#4'Concat'#5'CONCAT'#6);
  H('  '#4'ChDir'#5'CHDIR'#6'                               '#4'Const'#5'CONST'#6);
  H('  '#4'Chr'#5'CHR'#6'                                 '#4'Constructor'#5'OBJECT'#6);
  H('  '#4'_ClearScreen'#5'_CLEARSCREEN'#6'                        '#4'Copy'#5'COPY'#6);
  H('  '#4'Close'#5'CLOSE'#6'                               '#4'Cos'#5'COS'#6);
  H('  '#4'ClrEol'#5'CLREOL'#6'                              '#4'Couleurs de l''unit'#130' Crt'#5'COULEURS'#6);
  H('  '#4'ClrScr'#5'CLRSCR'#6'                              '#4'CString (QuickPascal)'#5'CSTRING'#6);
  H('  '#4'Codes d''erreur d''ex'#130'cution'#5'ERREURS'#6'          '#4'Cyan'#5'COULEURS'#6);
End;

Procedure HelpData8;
Begin
  H(#1'IDX_D|Index D');
  H(#2'Index : D'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Darkgray'#5'COULEURS'#6'                            '#4'DiskSize'#5'DISKSIZE'#6);
  H('  '#4'Dec'#5'DEC'#6'                                 '#4'Dispose'#5'DISPOSE'#6);
  H('  '#4'Delay'#5'DELAY'#6'                               '#4'Div'#5'DIV'#6);
  H('  '#4'Delete'#5'DELETE'#6'                              '#4'Do'#5'FOR'#6);
  H('  '#4'DelLine'#5'DELLINE'#6'                             '#4'DosError'#5'DOSERROR'#6);
  H('  '#4'Destructor'#5'OBJECT'#6'                          '#4'DosVersion'#5'DOSVERSION'#6);
  H('  '#4'Diff'#130'rences avec QuickPascal'#5'LIMITES'#6'        '#4'Double'#5'REAL'#6);
  H('  '#4'Directives de compilation'#5'DIRECTIVES'#6'           '#4'Downto'#5'FOR'#6);
  H('  '#4'DiskFree'#5'DISKFREE'#6'                            ');
  H(#1'IDX_E|Index E');
  H(#2'Index : E'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'_Ellipse'#5'_ELLIPSE'#6'                            '#4'Exec'#5'EXEC'#6);
  H('  '#4'Else'#5'IF'#6'                                '#4'Ex'#130'cuter et d'#130'boguer'#5'DEBOGAGE'#6);
  H('  '#4'End'#5'BEGIN'#6'                                 '#4'Exemples de C:\QP'#5'EXEMPLES'#6);
  H('  '#4'EnvCount'#5'ENVCOUNT'#6'                            '#4'Exit'#5'EXIT'#6);
  H('  '#4'EnvStr'#5'ENVSTR'#6'                              '#4'Exp'#5'EXP'#6);
  H('  '#4'Eof'#5'EOF'#6'                                 '#4'Extended'#5'REAL'#6);
  H('  '#4'Eoln'#5'EOLN'#6'                                '#4'External'#5'EXTERNAL'#6);
  H('  '#4'Erase'#5'ERASE'#6'                               ');
  H(#1'IDX_F|Index F');
  H(#2'Index : F'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'False'#5'BOOLEAN'#6'                               '#4'FindNext'#5'FINDNEXT'#6);
  H('  '#4'Fen'#136'tres et souris'#5'FENETRES'#6'                  '#4'_FloodFill'#5'_FLOODFILL'#6);
  H('  '#4'FExpand'#5'FEXPAND'#6'                             '#4'For'#5'FOR'#6);
  H('  '#4'File'#5'FILE'#6'                                '#4'Forward'#5'FORWARD'#6);
  H('  '#4'FilePos'#5'FILEPOS'#6'                             '#4'Frac'#5'FRAC'#6);
  H('  '#4'FileSize'#5'FILESIZE'#6'                            '#4'FreeMem'#5'FREEMEM'#6);
  H('  '#4'FillChar'#5'FILLCHAR'#6'                            '#4'FSplit'#5'FSPLIT'#6);
  H('  '#4'FindFirst'#5'FINDFIRST'#6'                           '#4'Function'#5'FUNCTION'#6);
  H(#1'IDX_G|Index G');
  H(#2'Index : G'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'_GetColor'#5'_GETCOLOR'#6'                           '#4'_GetPixel'#5'_GETPIXEL'#6);
  H('  '#4'GetDate'#5'GETDATE'#6'                             '#4'GetTime'#5'GETTIME'#6);
  H('  '#4'GetDir'#5'GETDIR'#6'                              '#4'_GetVideoConfig'#5'_GETVIDEOCONFIG'#6);
  H('  '#4'GetEnv'#5'GETENV'#6'                              '#4'Goto'#5'GOTO'#6);
  H('  '#4'GetFAttr'#5'GETFATTR'#6'                            '#4'GotoXY'#5'GOTOXY'#6);
  H('  '#4'_GetImage'#5'_GETIMAGE'#6'                           '#4'Green'#5'COULEURS'#6);
  H('  '#4'GetMem'#5'GETMEM'#6'                              '#4'_GrStatus'#5'_GRSTATUS'#6);
  H(#1'IDX_H|Index H');
  H(#2'Index : H'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Halt'#5'HALT'#6'                                '#4'HighVideo'#5'HIGHVIDEO'#6);
  H('  '#4'Hi'#5'HI'#6'                                  ');
  H(#1'IDX_I|Index I');
  H(#2'Index : I'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'If'#5'IF'#6'                                  '#4'Insert'#5'INSERT'#6);
  H('  '#4'In'#5'IN'#6'                                  '#4'InsLine'#5'INSLINE'#6);
  H('  '#4'Inc'#5'INC'#6'                                 '#4'Instructions'#5'INSTRUCTIONS'#6);
  H('  '#4'Inherited'#5'OBJECT'#6'                           '#4'Int'#5'INT'#6);
  H('  '#4'Inline'#5'INLINE'#6'                              '#4'IOResult'#5'IORESULT'#6);
  H(#1'IDX_K|Index K');
  H(#2'Index : K'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'KeyPressed'#5'KEYPRESSED'#6'                          ');
  H(#1'IDX_L|Index L');
  H(#2'Index : L'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Label'#5'GOTO'#6'                               '#4'Lightred'#5'COULEURS'#6);
  H('  '#4'Length'#5'LENGTH'#6'                              '#4'_LineTo'#5'_LINETO'#6);
  H('  '#4'Lightblue'#5'COULEURS'#6'                           '#4'Ln'#5'LN'#6);
  H('  '#4'Lightcyan'#5'COULEURS'#6'                           '#4'Lo'#5'LO'#6);
  H('  '#4'Lightgray'#5'COULEURS'#6'                           '#4'Longint'#5'INTEGER'#6);
  H('  '#4'Lightgreen'#5'COULEURS'#6'                          '#4'LowVideo'#5'LOWVIDEO'#6);
  H('  '#4'Lightmagenta'#5'COULEURS'#6'                        '#4'Lst'#5'LST'#6);
  H(#1'IDX_M|Index M');
  H(#2'Index : M'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Magenta'#5'COULEURS'#6'                             '#4'Mod'#5'MOD'#6);
  H('  '#4'MaxAvail'#5'MAXAVAIL'#6'                            '#4'Mots r'#130'serv'#130's'#5'MOTS'#6);
  H('  '#4'MemAvail'#5'MEMAVAIL'#6'                            '#4'Move'#5'MOVE'#6);
  H('  '#4'MkDir'#5'MKDIR'#6'                               '#4'_MoveTo'#5'_MOVETO'#6);
  H(#1'IDX_N|Index N');
  H(#2'Index : N'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'New'#5'NEW'#6'                                 '#4'NoSound'#5'NOSOUND'#6);
  H('  '#4'Nil'#5'NIL'#6'                                 '#4'Not'#5'NOT'#6);
  H('  '#4'NormVideo'#5'NORMVIDEO'#6'                           ');
  H(#1'IDX_O|Index O');
  H(#2'Index : O'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Object'#5'OBJECT'#6'                              '#4'Or'#5'OR'#6);
  H('  '#4'Odd'#5'ODD'#6'                                 '#4'Ord'#5'ORD'#6);
  H('  '#4'Of'#5'CASE'#6'                                  '#4'_OutGText'#5'_OUTGTEXT'#6);
  H('  '#4'Op'#130'rateurs'#5'OPERATEURS'#6'                          '#4'_OutText'#5'_OUTTEXT'#6);
  H('  '#4'Options et QP.INI'#5'OPTIONS'#6'                   ');
  H(#1'IDX_P|Index P');
  H(#2'Index : P'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Packed'#5'PACKED'#6'                              '#4'Pos'#5'POS'#6);
  H('  '#4'ParamCount'#5'PARAMCOUNT'#6'                          '#4'Pred'#5'PRED'#6);
  H('  '#4'ParamStr'#5'PARAMSTR'#6'                            '#4'Procedure'#5'PROCEDURE'#6);
  H('  '#4'Pi'#5'PI'#6'                                  '#4'Program'#5'STRUCTURE'#6);
  H('  '#4'_Pie'#5'_PIE'#6'                                '#4'_PutImage'#5'_PUTIMAGE'#6);
  H('  '#4'Pointer'#5'POINTER'#6'                             ');
  H(#1'IDX_R|Index R');
  H(#2'Index : R'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Random'#5'RANDOM'#6'                              '#4'Red'#5'COULEURS'#6);
  H('  '#4'Randomize'#5'RANDOMIZE'#6'                           '#4'Rename'#5'RENAME'#6);
  H('  '#4'Read'#5'READ'#6'                                '#4'Repeat'#5'REPEAT'#6);
  H('  '#4'ReadKey'#5'READKEY'#6'                             '#4'Reset'#5'RESET'#6);
  H('  '#4'ReadLn'#5'READLN'#6'                              '#4'Rewrite'#5'REWRITE'#6);
  H('  '#4'Record'#5'RECORD'#6'                              '#4'RmDir'#5'RMDIR'#6);
  H('  '#4'_Rectangle'#5'_RECTANGLE'#6'                          '#4'Round'#5'ROUND'#6);
  H(#1'IDX_S|Index S');
  H(#2'Index : S'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Seek'#5'SEEK'#6'                                '#4'Shl'#5'SHL'#6);
  H('  '#4'S'#130'lection et presse-papiers'#5'TOUCHESSEL'#6'         '#4'Shortint'#5'INTEGER'#6);
  H('  '#4'Set'#5'SET'#6'                                 '#4'Shr'#5'SHL'#6);
  H('  '#4'_SetBkColor'#5'_SETBKCOLOR'#6'                         '#4'Sin'#5'SIN'#6);
  H('  '#4'_SetColor'#5'_SETCOLOR'#6'                           '#4'Single'#5'REAL'#6);
  H('  '#4'_SetFillMask'#5'_SETFILLMASK'#6'                        '#4'SizeOf'#5'SIZEOF'#6);
  H('  '#4'_SetFont'#5'_SETFONT'#6'                            '#4'Smallint'#5'INTEGER'#6);
  H('  '#4'_SetLineStyle'#5'_SETLINESTYLE'#6'                       '#4'Sound'#5'SOUND'#6);
  H('  '#4'_SetPixel'#5'_SETPIXEL'#6'                           '#4'Sqr'#5'SQR'#6);
  H('  '#4'_SetTextColor'#5'_SETTEXTCOLOR'#6'                       '#4'Sqrt'#5'SQRT'#6);
  H('  '#4'_SetTextPosition'#5'_SETTEXTPOSITION'#6'                    '#4'Str'#5'STR'#6);
  H('  '#4'_SetVideoMode'#5'_SETVIDEOMODE'#6'                       '#4'String'#5'STRING'#6);
  H('  '#4'_SetViewOrg'#5'_SETVIEWORG'#6'                         '#4'Structure d''un programme'#5'STRUCTURE'#6);
  H('  '#4'_SetViewPort'#5'_SETVIEWPORT'#6'                        '#4'Succ'#5'SUCC'#6);
  H('  '#4'_SetWindow'#5'_SETWINDOW'#6'                          '#4'Swap'#5'SWAP'#6);
  H(#1'IDX_T|Index T');
  H(#2'Index : T'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Text'#5'TEXT'#6'                                '#4'Touches de d'#130'placement'#5'TOUCHESDEPL'#6);
  H('  '#4'Textattr'#5'COULEURS'#6'                            '#4'True'#5'BOOLEAN'#6);
  H('  '#4'TextBackground'#5'TEXTBACKGROUND'#6'                      '#4'Trunc'#5'TRUNC'#6);
  H('  '#4'TextColor'#5'TEXTCOLOR'#6'                           '#4'Type'#5'TYPE'#6);
  H('  '#4'Then'#5'IF'#6'                                '#4'Types de donn'#130'es'#5'TYPES'#6);
  H('  '#4'To'#5'FOR'#6'                                  '#4'Types entiers'#5'INTEGER'#6);
  H('  '#4'Touches d'''#130'dition'#5'TOUCHESEDIT'#6'                   '#4'Types r'#130'els'#5'REAL'#6);
  H(#1'IDX_U|Index U');
  H(#2'Index : U'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Unit'#5'USES'#6'                                '#4'Unit'#130' System'#5'SYSTEM'#6);
  H('  '#4'Unit'#130' Crt'#5'CRT'#6'                           '#4'Until'#5'REPEAT'#6);
  H('  '#4'Unit'#130' Dos'#5'DOS'#6'                           '#4'UpCase'#5'UPCASE'#6);
  H('  '#4'Unit'#130' MSGraph'#5'MSGRAPH'#6'                       '#4'Uses'#5'USES'#6);
  H('  '#4'Unit'#130' Printer'#5'PRINTER'#6'                       ');
  H(#1'IDX_V|Index V');
  H(#2'Index : V'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Val'#5'VAL'#6'                                 '#4'Virtual'#5'OBJECT'#6);
  H('  '#4'Var'#5'VAR'#6'                                 ');
  H(#1'IDX_W|Index W');
  H(#2'Index : W'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'WhereX'#5'WHEREX'#6'                              '#4'With'#5'WITH'#6);
  H('  '#4'WhereY'#5'WHEREY'#6'                              '#4'Word'#5'INTEGER'#6);
  H('  '#4'While'#5'WHILE'#6'                               '#4'Write'#5'WRITE'#6);
  H('  '#4'White'#5'COULEURS'#6'                               '#4'WriteLn'#5'WRITELN'#6);
  H('  '#4'Window'#5'WINDOW'#6'                              ');
  H(#1'IDX_X|Index X');
  H(#2'Index : X'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Xor'#5'XOR'#6'                                 ');
  H(#1'IDX_Y|Index Y');
  H(#2'Index : Y'#3);
  H('');
  H('  '#4'A'#5'IDX_A'#6'  '#4'B'#5'IDX_B'#6'  '#4'C'#5'IDX_C'#6'  '#4'D'#5'IDX_D'#6'  '#4'E'#5'IDX_E'#6'  '#4'F'#5'IDX_F'#6'  '#4'G'#5'IDX_G'#6'  '#4'H'#5'IDX_H'#6'  '#4'I'#5'IDX_I'#6'  J  '#4'K'#5'IDX_K'#6'  '#4'L'#5'IDX_L'#6'  '#4'M'#5'IDX_M'#6);
  H('  '#4'N'#5'IDX_N'#6'  '#4'O'#5'IDX_O'#6'  '#4'P'#5'IDX_P'#6'  Q  '#4'R'#5'IDX_R'#6'  '#4'S'#5'IDX_S'#6'  '#4'T'#5'IDX_T'#6'  '#4'U'#5'IDX_U'#6'  '#4'V'#5'IDX_V'#6'  '#4'W'#5'IDX_W'#6'  '#4'X'#5'IDX_X'#6'  '#4'Y'#5'IDX_Y'#6'  Z');
  H('');
  H('  '#4'Yellow'#5'COULEURS'#6'                              ');
End;

Procedure HelpLoad;
Begin
  HelpData1;
  HelpData2;
  HelpData3;
  HelpData4;
  HelpData5;
  HelpData6;
  HelpData7;
  HelpData8;
End;

{ ==================================================================== }
{ Partie 20 - Ecran complet, souris, commandes, boucle principale      }
{ ==================================================================== }

Procedure DrawAll;
Var X, Y : LongInt;
Begin
  Layout;
  DrawMenuBar(0, False);
  DrawDesktop(1, ScrH - 2);
  DrawWatchPane;
  DrawHelpPane;
  DrawEditor;
  DrawStatus;
  HideCursor;
  If (ActPane = 0) And (Cur > 0) And (EdY1 >= 0) And (StatusMode = 0) Then
  Begin
    X := EdX1 + 1 + Docs[Cur].CX - Docs[Cur].LeftX;
    Y := EdY1 + 1 + Docs[Cur].CY - Docs[Cur].TopY;
    If (X > EdX1) And (X <= EdX1 + EdCols) And (Y > EdY1) And (Y < EdY2) Then SetCursor(X, Y, Not InsMode);
  End;
End;

Procedure About;
Begin
  Dummy := MsgBox('A propos de Zero QuickPascal',
    'Zero QuickPascal ' + Version + '|' +
    'EDI texte d''OS2-Zero, '#133' la fa'#135'on de QuickPascal|' +
    'Compilateur : OS2PC (--quickpascal)|' +
    '|' +
    '(c) 2026 Sylvain Maltais / gladir.com', 'OK');
End;

Procedure CmdExit;
Var I : LongInt;
Begin
  For I := 1 To MaxDocs Do
    If Docs[I].Used And Docs[I].Modified Then
      If Not AskSave(I) Then Exit;
  If ChildPid <> 0 Then KillChild;
  QuitReq := True;
End;

Procedure GotoNextStmt;
Begin
  If Not DbgOn Or (DbgDoc = 0) Or Not Docs[DbgDoc].Used Then Exit;
  ActivateDoc(DbgDoc);
  SelNone;
  Docs[Cur].CY := MinL(DbgLine, Docs[Cur].N - 1);
  Docs[Cur].CX := MaxL(0, LeadSpaces(DocLine(Cur, Docs[Cur].CY)));
  EnsureVisible;
End;

Procedure SetBpDialog;
Var S : String; L : LongInt;
Begin
  If Cur = 0 Then Exit;
  ToggleBp(Cur, Docs[Cur].CY);
  If S = '' Then ;
  L := 0;
End;

Procedure DoCommand(C : LongInt);
Begin
  Case C Of
    cmNew : CmdNew;
    cmOpen : CmdOpen;
    cmMerge : CmdMerge;
    cmSave : If Cur > 0 Then Dummy := Ord(SaveDoc(Cur));
    cmSaveAs : If Cur > 0 Then Dummy := Ord(SaveDocAs(Cur));
    cmSaveAll : CmdSaveAll;
    cmPrint : CmdPrint;
    cmShell : DosShell;
    cmExit : CmdExit;
    cmUndo : If Cur > 0 Then EdUndo;
    cmCut : If Cur > 0 Then EdCut;
    cmCopy : If ActPane = 1 Then HelpCopy Else If Cur > 0 Then EdCopy;
    cmPaste : If Cur > 0 Then EdPaste;
    cmClear : If Cur > 0 Then EdClear;
    cmSelAll : If Cur > 0 Then SelectAll;
    cmReadOnly : If Cur > 0 Then Docs[Cur].ReadOnly := Not Docs[Cur].ReadOnly;
    cmSource : ViewSource;
    cmOutput : ViewOutput;
    cmNextStmt : GotoNextStmt;
    cmWatchWin :
      Begin
        WatchVis := Not WatchVis;
        Layout;
      End;
    cmHelpWin :
      Begin
        If HelpVis > 0 Then
        Begin
          HelpVis := 0;
          ActPane := 0;
        End
        Else
        Begin
          If HTopic < 0 Then ShowHelpTopic('SOMMAIRE') Else HelpVis := 1;
          ActPane := 1;
        End;
        Layout;
      End;
    cmNextWin : NextWindow;
    cmMaximize :
      If (ActPane = 1) And (HelpVis > 0) Then
      Begin
        { fenetre d'aide active : tout l'ecran, ou partagee avec l'editeur }
        If HelpVis = 2 Then HelpVis := 1 Else HelpVis := 2;
        Layout;
      End
      Else If HelpVis = 2 Then
      Begin
        HelpVis := 1;
        Layout;
      End
      Else If Cur > 0 Then ToggleEdMax;
    cmCloseWin :
      If ActPane = 1 Then
      Begin
        HelpVis := 0;
        ActPane := 0;
        Layout;
      End
      Else If Cur > 0 Then CloseDoc(Cur);
    cmViewOpts : OptDisplay;
    cmFind : If Cur > 0 Then CmdFind;
    cmSelText : If Cur > 0 Then CmdSelText;
    cmRepeat : If Cur > 0 Then
               Begin
                 If FindStr = '' Then CmdFind Else Dummy := Ord(SearchNext(False));
               End;
    cmChange : If Cur > 0 Then CmdChange;
    cmFunction : CmdFunction;
    cmNextErr : If ErrCount > 0 Then
                Begin
                  If ErrIdx < ErrCount Then ShowError(ErrIdx + 1) Else ShowError(1);
                End;
    cmPrevErr : If ErrCount > 0 Then
                Begin
                  If ErrIdx > 1 Then ShowError(ErrIdx - 1) Else ShowError(ErrCount);
                End;
    cmCompile : CmdCompile(False);
    cmBuild : CmdCompile(True);
    cmRebuild :
      Begin
        LastSeq := -1;
        CmdCompile(True);
      End;
    cmSetMain : CmdSetMain;
    cmClearMain :
      Begin
        MainFile := '';
        StatusMsg := 'Fichier principal effac'#130' : le source actif sera compil'#130'.';
      End;
    cmRestart : RunProgram(0, True);
    cmGo : RunProgram(0, False);
    cmToCursor : RunProgram(3, False);
    cmTrace : RunProgram(1, False);
    cmStep : RunProgram(2, False);
    cmAnimate : Animate;
    cmCalls : ShowCalls;
    cmSetBp : SetBpDialog;
    cmEditBp : EditBreakpoints;
    cmWatch : AddWatch;
    cmModify : ModifyValue;
    cmOptDisplay : OptDisplay;
    cmOptEnv : OptEnv;
    cmOptComp : OptCompiler;
    cmOptDirs : OptDirs;
    cmOptArgs : OptArgs;
    cmHelpIndex : ShowHelpTopic('INDEX');
    cmHelpContents : ShowHelpTopic('SOMMAIRE');
    cmHelpTopic : HelpOnWord;
    cmHelpHelp : ShowHelpTopic('AIDEAIDE');
    cmAbout : About;
  End;
End;

{ ---- souris ---- }

{ touche correspondant a une indication <F5=...> de la ligne d'etat }
Function StatusKeyAt(X : LongInt) : LongInt;
Var I, A, B : LongInt; T : String;
Begin
  StatusKeyAt := 0;
  I := 1;
  While I <= Length(StatusLeft) Do
  Begin
    If StatusLeft[I] = '<' Then
    Begin
      A := I;
      B := I;
      While (B <= Length(StatusLeft)) And (StatusLeft[B] <> '>') Do Inc(B);
      If (X >= A) And (X <= B) Then
      Begin
        T := Copy(StatusLeft, A + 1, B - A - 1);
        If Pos('=', T) > 0 Then T := Copy(T, 1, Pos('=', T) - 1);
        If T = 'F1' Then StatusKeyAt := kF1
        Else If T = 'F5' Then StatusKeyAt := kF5
        Else If T = 'F8' Then StatusKeyAt := kF8
        Else If T = 'F10' Then StatusKeyAt := kF10
        Else If T = 'Alt' Then StatusKeyAt := kAltAlone
        Else If T = 'Entr'#130'e' Then StatusKeyAt := kEnter
        Else If T = 'Echap' Then StatusKeyAt := kEsc
        Else If T = 'Pg.Suiv' Then StatusKeyAt := kPgDn
        Else If T = 'Ctrl+F1' Then StatusKeyAt := kCtrlF1
        Else If T = 'Alt+F1' Then StatusKeyAt := kAltF1
        Else If T = 'Tab' Then StatusKeyAt := kTab;
        Exit;
      End;
      I := B;
    End;
    Inc(I);
  End;
End;

Procedure HandleKey(K : LongInt); Forward;

Procedure EditorMouse;
Var D, Row, Col, Y : LongInt;
Begin
  D := Cur;
  If D = 0 Then Exit;
  If MouY = EdY1 Then
  Begin
    If (MouX >= EdX1 + 1) And (MouX <= EdX1 + 3) Then
    Begin
      If MouKind = mkDown Then CloseDoc(D);
    End
    Else If (MouX >= EdX2 - 3) And (MouX <= EdX2 - 1) Then
    Begin
      { [fleche haut] : agrandir ; [double fleche] : restaurer }
      If MouKind = mkDown Then ToggleEdMax;
    End
    Else If MouKind = mkDouble Then
      ToggleEdMax;               { double-clic sur la barre de titre }
    Exit;
  End;
  If (MouX = EdX2) And (MouY > EdY1) And (MouY < EdY2) And ScrollBars Then
  Begin
    If MouKind = mkUp Then Exit;
    If MouY = EdY1 + 1 Then Dummy := Ord(MoveKey(kCtrlUp))
    Else If MouY = EdY2 - 1 Then Dummy := Ord(MoveKey(kCtrlDown))
    Else
    Begin
      Y := ((MouY - EdY1 - 2) * (Docs[D].N - 1)) Div MaxL(1, EdY2 - EdY1 - 4);
      Docs[D].CY := MaxL(0, MinL(Docs[D].N - 1, Y));
      Docs[D].TopY := MaxL(0, Docs[D].CY - EdRows Div 2);
    End;
    EnsureVisible;
    Exit;
  End;
  If (MouY = EdY2) And ScrollBars Then
  Begin
    If MouKind = mkUp Then Exit;
    If (MouX <= EdX1) Or (MouX >= EdX2) Then Exit;
    If MouX = EdX1 + 1 Then Docs[D].LeftX := MaxL(0, Docs[D].LeftX - 1)
    Else If MouX = EdX2 - 1 Then Docs[D].LeftX := MinL(200, Docs[D].LeftX + 1)
    Else Docs[D].LeftX := ((MouX - EdX1 - 2) * 200) Div MaxL(1, EdX2 - EdX1 - 4);
    If Docs[D].CX < Docs[D].LeftX Then Docs[D].CX := Docs[D].LeftX;
    If Docs[D].CX >= Docs[D].LeftX + EdCols Then Docs[D].CX := Docs[D].LeftX + EdCols - 1;
    Exit;
  End;
  If (MouY <= EdY1) Or (MouY >= EdY2) Or (MouX <= EdX1) Or (MouX > EdX1 + EdCols) Then
  Begin
    { glisser hors du texte : le curseur reste au bord }
    If Not (((MouKind = mkMove) And Dragging) Or (MouKind = mkUp)) Then Exit;
  End;
  Row := Docs[D].TopY + MaxL(0, MinL(EdRows - 1, MouY - EdY1 - 1));
  Col := Docs[D].LeftX + MaxL(0, MinL(EdCols - 1, MouX - EdX1 - 1));
  If Row >= Docs[D].N Then Row := Docs[D].N - 1;
  Case MouKind Of
    mkDown :
      Begin
        If ShiftDown Then SelStart
        Else
        Begin
          SelNone;
          Docs[D].SelOn := True;
          Docs[D].SY := Row; Docs[D].SX := Col;
        End;
        Docs[D].CY := Row; Docs[D].CX := Col;
        Dragging := True;
      End;
    mkMove :
      If Dragging And (MouBtn <> 0) Then
      Begin
        Docs[D].CY := Row; Docs[D].CX := Col;
      End;
    mkUp : Dragging := False;
    mkDouble :
      Begin
        Docs[D].CY := Row; Docs[D].CX := Col;
        SelNone;
        SelectWord;
      End;
    mkRight :
      Begin
        Docs[D].CY := Row; Docs[D].CX := Col;
        HelpOnWord;
      End;
  End;
  EnsureVisible;
End;

Procedure HandleMouse;
Var M, K : LongInt;
Begin
  If (MouKind = mkWheelUp) Or (MouKind = mkWheelDown) Then
  Begin
    If (ActPane = 1) And (HlY1 >= 0) Then
    Begin
      If MouKind = mkWheelUp Then HTop := MaxL(0, HTop - 3) Else If HTop + 3 < HVisN Then HTop := HTop + 3;
    End
    Else If Cur > 0 Then
    Begin
      If MouKind = mkWheelUp Then Docs[Cur].TopY := MaxL(0, Docs[Cur].TopY - 3)
      Else Docs[Cur].TopY := MinL(Docs[Cur].N - 1, Docs[Cur].TopY + 3);
      If Docs[Cur].CY < Docs[Cur].TopY Then Docs[Cur].CY := Docs[Cur].TopY;
      If Docs[Cur].CY >= Docs[Cur].TopY + EdRows Then Docs[Cur].CY := Docs[Cur].TopY + EdRows - 1;
    End;
    Exit;
  End;
  If (MouKind = mkMove) Or (MouKind = mkUp) Then
  Begin
    If Dragging And (ActPane = 0) Then EditorMouse;
    Exit;
  End;
  If MouY = 0 Then
  Begin
    If (MouKind = mkDown) Or (MouKind = mkDouble) Then
    Begin
      M := MenuAtX(MouX);
      If M > 0 Then
      Begin
        K := MenuRun(M, True);
        If K > 0 Then DoCommand(K);
      End;
    End;
    Exit;
  End;
  If MouY = ScrH - 1 Then
  Begin
    If MouKind = mkDown Then
    Begin
      K := StatusKeyAt(MouX);
      If K <> 0 Then HandleKey(K);
    End;
    Exit;
  End;
  If (WtY1 >= 0) And (MouY >= WtY1) And (MouY <= WtY2) Then
  Begin
    ActPane := 2;
    If MouKind = mkDouble Then DelWatches;
    Exit;
  End;
  If (HlY1 >= 0) And (MouY >= HlY1) And (MouY <= HlY2) Then
  Begin
    ActPane := 1;
    If (MouKind = mkDown) Or (MouKind = mkDouble) Then HelpMouse;
    Exit;
  End;
  If (EdY1 >= 0) And (MouY >= EdY1) And (MouY <= EdY2) And (MouX >= EdX1) And (MouX <= EdX2) Then
  Begin
    ActPane := 0;
    EditorMouse;
  End;
End;

{ ---- clavier ---- }

Var
  Prefix : LongInt;          { 17 : Ctrl+Q, 11 : Ctrl+K }

Procedure PrefixKey(K : LongInt);
Var P : LongInt; C : Char;
Begin
  P := Prefix;
  Prefix := 0;
  StatusMsg := '';
  If (K >= 1) And (K <= 26) Then C := Chr(K + 64)
  Else If (K >= 32) And (K < 128) Then C := UpCase(Chr(K))
  Else Exit;
  If P = 17 Then
  Begin
    Case C Of
      'F' : CmdFind;
      'A' : CmdChange;
      'Y' : EdDelEol;
      'S' : Dummy := Ord(MoveKey(kHome));
      'D' : Dummy := Ord(MoveKey(kEnd));
      'R' : Dummy := Ord(MoveKey(kCtrlHome));
      'C' : Dummy := Ord(MoveKey(kCtrlEnd));
      'E' : Docs[Cur].CY := Docs[Cur].TopY;
      'X' : Docs[Cur].CY := MinL(Docs[Cur].N - 1, Docs[Cur].TopY + EdRows - 1);
      '0'..'3' :
        If (Marks[Ord(C) - 48] > 0) And (MarkDoc[Ord(C) - 48] = Cur) Then
        Begin
          Docs[Cur].CY := MinL(Marks[Ord(C) - 48] - 1, Docs[Cur].N - 1);
          Docs[Cur].CX := 0;
        End;
    End;
  End
  Else If P = 11 Then
  Begin
    Case C Of
      '0'..'3' :
        Begin
          Marks[Ord(C) - 48] := Docs[Cur].CY + 1;
          MarkDoc[Ord(C) - 48] := Cur;
          StatusMsg := 'Signet ' + C + ' plac'#130' (Ctrl+Q ' + C + ' pour y revenir).';
        End;
      'B' : SelStart;
      'H' : SelNone;
    End;
  End;
  EnsureVisible;
End;

Procedure EditorKey(K : LongInt);
Var W : LongInt; Sh : Boolean;
Begin
  If Cur = 0 Then Exit;
  If Prefix <> 0 Then
  Begin
    PrefixKey(K);
    Exit;
  End;
  Sh := ShiftDown;
  { deplacements (avec Maj : selection) }
  W := WordStar(K);
  If W <> 0 Then
  Begin
    SelNone;
    Dummy := Ord(MoveKey(W));
    EnsureVisible;
    Exit;
  End;
  If (K >= $100) And (K <> kDel) And (K <> kIns) And (K <> kCtrlIns) And (K <> kCtrlDel) Then
  Begin
    If Sh And ((K = kLeft) Or (K = kRight) Or (K = kUp) Or (K = kDown) Or (K = kHome) Or (K = kEnd) Or
       (K = kPgUp) Or (K = kPgDn) Or (K = kCtrlLeft) Or (K = kCtrlRight) Or (K = kCtrlHome) Or (K = kCtrlEnd)) Then
    Begin
      SelStart;
      Dummy := Ord(MoveKey(K));
      EnsureVisible;
      Exit;
    End;
    If MoveKey(K) Then
    Begin
      SelNone;
      EnsureVisible;
      Exit;
    End;
  End;
  Case K Of
    kEnter : EdEnter;
    kBack : EdBackspace;
    kDel :
      If Sh Then EdCut Else EdDelete;
    kIns :
      If Sh Then EdPaste Else InsMode := Not InsMode;
    kCtrlIns : EdCopy;
    kTab : EdTab(False);
    kShTab : EdTab(True);
    25 : EdDelLine;             { Ctrl+Y }
    14 : EdInsLineBelow;        { Ctrl+N }
    20 : EdDelWord;             { Ctrl+T }
    22 : InsMode := Not InsMode;{ Ctrl+V }
    7 : EdDelete;               { Ctrl+G }
    28 : CmdSelText;            { Ctrl+\ }
    12 : DoCommand(cmRepeat);   { Ctrl+L }
    17, 11 :
      Begin
        Prefix := K;
        If K = 17 Then StatusMsg := '^Q' Else StatusMsg := '^K';
      End;
    16 :                        { Ctrl+P : caractere de controle litteral }
      Begin
        DrawAll;
        Flush;
        W := GetEvent(True);
        If (W > 0) And (W < 256) Then TypeChar(Chr(W));
      End;
  Else
    If (K >= 32) And (K < 256) And (K <> 127) Then TypeChar(Chr(K));
  End;
  EnsureVisible;
End;

Procedure HandleKey(K : LongInt);
Var M, C : LongInt;
Begin
  If K = kAltAlone Then
  Begin
    C := MenuRun(0, False);
    If C > 0 Then DoCommand(C);
    Exit;
  End;
  M := AltMenu(K);
  If M > 0 Then
  Begin
    C := MenuRun(M, True);
    If C > 0 Then DoCommand(C);
    Exit;
  End;
  Case K Of
    kF1 :
      If ActPane = 1 Then Dummy := Ord(HelpKey(K)) Else HelpOnWord;
    kShF1 : ShowHelpTopic('AIDEAIDE');
    kAltF1 : If HelpVis > 0 Then HelpBack;
    kCtrlF1 : If HelpVis > 0 Then Dummy := Ord(HelpKey(K));
    kF2 : ViewSource;
    kF3 : DoCommand(cmRepeat);
    kShF3 : DoCommand(cmNextErr);
    kShF4 : DoCommand(cmPrevErr);
    kF4 : ViewOutput;
    kF5 : RunProgram(0, False);
    kShF5 : RunProgram(0, True);
    kF6 : NextWindow;
    kShF6 : NextWindow;
    kF7 : RunProgram(3, False);
    kF8 : RunProgram(1, False);
    kF9 : SetBpDialog;
    kF10 : RunProgram(2, False);
    kCtrlF4 : DoCommand(cmCloseWin);
    kAltF4 : CmdExit;
    $167 : DoCommand(cmMaximize); { Ctrl+F10 : agrandir / restaurer la fenetre active }
    $170 : DoCommand(cmCompile); { Alt+F9 }
    kAltBack : DoCommand(cmUndo);
  Else
    If ActPane = 1 Then
    Begin
      If Not HelpKey(K) Then
        If (K >= 32) And (K < 256) And (Cur > 0) Then
        Begin
          ActPane := 0;
          EditorKey(K);
        End;
    End
    Else If ActPane = 2 Then
    Begin
      If K = kEsc Then ActPane := 0
      Else If (K = kDel) Or (K = kEnter) Then DelWatches
      Else ActPane := 0;
    End
    Else EditorKey(K);
  End;
End;

{ ==================================================================== }
{ Partie 21 - Demarrage, essai /TEST, programme principal              }
{ ==================================================================== }

Procedure Defaults;
Begin
  InsMode := True; AutoIndent := True; ScrollBars := True; SynColor := True; BeepOn := True;
  AutoSave := False; TabSize := 4;
  EdMax := False;                { fenetre d'edition non agrandie au depart }
  ColNormal := 7; ColRes := 15; ColStr := 14; ColCom := 3; ColNum := 11; ColDir := 13;
  OptR := False; OptS := False; OptI := True; OptV := True; OptB := False; OptX := True;
  OptDebug := True; OptWarn := False; OptLx := False;
  OptDefines := '';
  ColNames[0] := 'Texte normal'; ColNames[1] := 'Mots r'#130'serv'#130's'; ColNames[2] := 'Cha'#140'nes';
  ColNames[3] := 'Commentaires'; ColNames[4] := 'Nombres'; ColNames[5] := 'Directives';
  HTopic := -1;
  DbgDoc := 0;
  FgLast := -1;
End;

Procedure ChooseDirs;
Var S : String;
Begin
  ExeDir := DirOf(ParamStr(0));
  If ExeDir = '' Then ExeDir := AddSlash(CurDir);
  CompPath := ExeDir + 'OS2PC.EXE';
  If Not FileExists(CompPath) Then CompPath := 'C:\OS2PC.EXE';
  { repertoire de travail (fichiers temporaires) : C:\QP, le repertoire
    courant ou D:\ (CD-ROM en lecture seule) }
  WorkDir := '';
  If DirExists('C:\QP') And CanWrite('C:\QP') Then WorkDir := 'C:\QP'
  Else If CanWrite(CurDir) Then WorkDir := CurDir
  Else If CanWrite(ExeDir) Then WorkDir := ExeDir
  Else If CanWrite('D:\') Then WorkDir := 'D:\'
  Else WorkDir := 'C:\';
  S := AddSlash(ExeDir);
  If CanWrite(S) Then IniName := S + 'QP.INI' Else IniName := AddSlash(WorkDir) + 'QP.INI';
  NotesFile := AddSlash(WorkDir) + 'QPNOTES.TXT';
End;

Procedure InitShared;
Var P : PBigL;
Begin
  P := Nil;
  If DosAllocSharedMem(LongInt(@P), Z('\SHAREMEM\QPDEBUG.MEM'), DbgMemSize, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@P), Z('\SHAREMEM\QPDEBUG.MEM'), 3) <> 0 Then P := Nil;
  DbgMem := P;
  P := Nil;
  If DosAllocSharedMem(LongInt(@P), Z('\SHAREMEM\OS2PC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@P), Z('\SHAREMEM\OS2PC.PRG'), 3) <> 0 Then P := Nil;
  PrgMem := P;
End;

Procedure ShowSyntax;
Begin
  WriteLn('Zero QuickPascal ', Version, ' - EDI texte d''OS2-Zero ', #133, ' la fa', #135, 'on de QuickPascal');
  WriteLn;
  WriteLn('Syntaxe : QP [fichier.PAS ...] [/TEST] [/?]');
  WriteLn;
  WriteLn('  fichier.PAS  source(s) '#133' ouvrir (cr'#130#130's s''ils n''existent pas)');
  WriteLn('  /TEST        essai automatique (r'#130'sultats sur COM1) : compilation');
  WriteLn('               d''un programme, position d''une erreur, d'#130'bogueur, aide');
  WriteLn('  /?           cette aide');
  WriteLn;
  WriteLn('Compilateur : OS2PC.EXE --quickpascal (Options -> R'#130'pertoires).');
  WriteLn('Sans fichier, Zero QuickPascal se place dans C:\QP (exemples).');
End;

{ ---- essai automatique ---- }

Var
  TestFails : LongInt;

Procedure TestLog(Ok : Boolean; S : String);
Begin
  If Ok Then ComOut('QP /TEST : OK     ' + S)
  Else
  Begin
    ComOut('QP /TEST : ECHEC  ' + S);
    Inc(TestFails);
  End;
End;

Function TestDoc(Name : String; A, B, C, D, E, F, G : String) : LongInt;
Var Dc : LongInt;
Begin
  Dc := NewDoc;
  TestDoc := Dc;
  If Dc = 0 Then Exit;
  Docs[Dc].Name := AddSlash(WorkDir) + Name;
  DocSetLine(Dc, 0, A);
  DocInsLine(Dc, 1, B); DocInsLine(Dc, 2, C); DocInsLine(Dc, 3, D);
  DocInsLine(Dc, 4, E); DocInsLine(Dc, 5, F); DocInsLine(Dc, 6, G);
  Docs[Dc].Modified := False;
  ActivateDoc(Dc);
End;

Procedure RunTest;
Var D, Cells, Cb, I : LongInt; S, V : String; Ok : Boolean; Row : Array[0..159] Of Byte;
Begin
  TestMode := True;
  TestFails := 0;
  ComOut('QP /TEST : Zero QuickPascal ' + Version + ', compilateur ' + CompPath + ', travail ' + WorkDir);
  TestLog(FileExists(CompPath), 'compilateur present : ' + CompPath);
  TestLog(TopicCount > 100, 'aide : ' + IStr(TopicCount) + ' rubriques');
  TestLog(FindTopic('WRITELN') >= 0, 'aide : rubrique WriteLn');
  TestLog(FindTopic('_SETVIDEOMODE') >= 0, 'aide : rubrique _SetVideoMode (MSGraph)');
  { 1. exemple de C:\QP : compilation }
  If FileExists('C:\QP\BONJOUR.PAS') Then
  Begin
    Ok := OpenFile('C:\QP\BONJOUR.PAS', True);
    TestLog(Ok, 'ouverture de C:\QP\BONJOUR.PAS (' + IStr(Docs[Cur].N) + ' lignes)');
    OptDebug := False;
    Ok := Ok And CompileDoc(Cur, False);
    S := '';
    If Not Ok And (ErrCount > 0) Then S := ' : ' + ErrMsg[1];
    TestLog(Ok, 'compilation de BONJOUR.PAS par OS2PC --quickpascal' + S);
    If Ok Then TestLog(FileExists(LastExe), 'executable produit : ' + LastExe);
  End
  Else TestLog(False, 'C:\QP\BONJOUR.PAS absent');
  { 2. erreur volontaire : ligne 5, colonne 11 }
  D := TestDoc('QPESSAI1.PAS', 'Program Essai1;', 'Var I : Integer;', 'Begin', '  I := 1;',
               '  WriteLn(Inconnu, I);', 'End.', '');
  OptDebug := False;
  Ok := CompileDoc(D, False);
  TestLog(Not Ok, 'erreur detectee dans QPESSAI1.PAS');
  If ErrCount > 0 Then
  Begin
    ShowError(1);
    TestLog((Docs[Cur].CY = 4) And (Docs[Cur].CX = 10),
      'curseur sur l''erreur : ligne ' + IStr(Docs[Cur].CY + 1) + ' colonne ' + IStr(Docs[Cur].CX + 1) +
      ' (attendu 5:11) - ' + ErrMsg[1]);
  End
  Else TestLog(False, 'aucun message d''erreur');
  CloseDocData(D);
  { 3. programme qui affiche une ligne : execution }
  D := TestDoc('QPESSAI2.PAS', 'Program Essai2;', 'Var Total, I : Integer;', 'Begin', '  Total := 0;',
               '  For I := 1 To 5 Do Total := Total + I;', '  WriteLn(''Total = '', Total);', 'End.');
  OptDebug := True;
  BpCount := 0;
  ToggleBp(D, 5);
  RunProgram(0, True);
  TestLog(DbgOn And (DbgLine = 5), 'debogueur : arret au point d''arret ligne ' + IStr(DbgLine + 1) + ' (attendu 6)');
  V := EvalWatch('Total');
  TestLog(V = '15', 'debogueur : Total = ' + V + ' (attendu 15)');
  S := '20';
  Ok := (GVCount > 0) And (DbgCmd(3, 0, 0, S) = 0);
  V := EvalWatch('Total');
  TestLog(Ok And (V = '20'), 'debogueur : Modifier une valeur, Total = ' + V + ' (attendu 20)');
  If DbgOn Then RunProgram(0, False);
  TestLog(ChildEnded And (ChildPid = 0), 'programme termine, code ' + IStr(ChildCode));
  { ligne ecrite par le programme sur l'ecran de sortie }
  Ok := False;
  For I := 0 To ScrH - 1 Do
  Begin
    S := '';
    For Cells := 0 To ScrW - 1 Do S := S + Chr(OutScr[I * ScrW + Cells] And 255);
    If Pos('Total = 20', S) > 0 Then Ok := True;
  End;
  TestLog(Ok, 'ecran de sortie : "Total = 20"');
  CloseDocData(D);
  ComOut('QP /TEST : fin, ' + IStr(TestFails) + ' echec(s)');
  Cb := 0;
  If Row[0] = 0 Then ;
  If Cb = 0 Then ;
End;

Procedure MainLoop;
Var K : LongInt;
Begin
  Repeat
    DrawAll;
    Flush;
    K := GetEvent(True);
    If K <> kMouse Then StatusMsg := ''
    Else If MouKind = mkDown Then StatusMsg := '';
    If K = kMouse Then HandleMouse Else HandleKey(K);
  Until QuitReq;
End;

Var
  Ai, Opened : LongInt;
  Arg, Up : String;
  WantTest : Boolean;
  ExitCells : Array[0..1] Of Byte;

Begin
  Defaults;
  WantTest := False;
  For Ai := 1 To ParamCount Do
  Begin
    Up := UpStr(ParamStr(Ai));
    If (Up = '/?') Or (Up = '-?') Or (Up = '/H') Or (Up = '-H') Or (Up = '--HELP') Then
    Begin
      ShowSyntax;
      Halt(0);
    End;
    If (Up = '/TEST') Or (Up = '-TEST') Then WantTest := True;
  End;
  InitScrSize(WantTest);
  ChooseDirs;
  LoadIni;
  InitShared;
  HelpLoad;
  HelpIndex;
  { sans fichier : repertoire des exemples }
  Opened := 0;
  For Ai := 1 To ParamCount Do
  Begin
    Arg := ParamStr(Ai);
    If (Arg <> '') And (Arg[1] <> '/') And (Arg[1] <> '-') Then
    Begin
      If ExtOf(Arg) = '' Then Arg := Arg + '.PAS';
      If OpenFile(Arg, True) Then Inc(Opened);
    End;
  End;
  If (Opened = 0) And DirExists('C:\QP') Then GoDir('C:\QP');
  If (SrcDir <> '') And DirExists(SrcDir) And (Opened = 0) Then GoDir(SrcDir);
  EnsureText;
  ClearOutScreen;
  If WantTest Then
  Begin
    RunTest;
    Halt(TestFails);
  End;
  If Opened = 0 Then CmdNew;
  CheckMode;
  FlushKeys;
  MainLoop;
  { fin : ecran de la session efface }
  KbdReport(False);
  MouseDone;
  SaveIni;
  ClearOutScreen;
  RestoreOutScreen;
  ExitCells[0] := 0;
End.

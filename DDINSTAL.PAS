{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: DDINSTAL - Configuration des unites : installation de
                pilotes de peripheriques par leurs profils .DDP, comme
                Device Driver Install (DDINSTAL.EXE) d'OS/2 Warp.
}

Program DDINSTAL;

{$R-,S-,I-}

{ Compilation : OS2PC DDINSTAL.PAS   (produit DDINSTAL.EXE)

  Objet "Configuration des unites" du dossier Configuration du systeme
  (demande 165). Sous OS/2 Warp, l'objet Device Driver Install installe
  les pilotes livres sur une disquette du fabricant : chaque pilote y est
  decrit par un profil .DDP (Device Driver Profile) qui donne son nom,
  les fichiers a copier et les lignes a ajouter a CONFIG.SYS. Ce
  programme fait la meme chose pour OS2-Zero.

  La fenetre
  ----------
  Une boite grise a la Warp 3 : repertoire source (A:\ par defaut, la
  disquette du fabricant ; bouton Parcourir...), repertoire de
  destination (C:\ par defaut, ou sont les pilotes d'OS2-Zero ; bouton
  Parcourir...), le CONFIG.SYS modifie (celui du lecteur de demarrage,
  variable OS2_BOOTDRIVE), et les boutons Installer, Annuler et Aide.
  Installer lit les profils .DDP du repertoire source et ouvre la boite
  "Selection des pilotes" : la liste des pilotes trouves (une case a
  cocher devant chacun ; clic ou Espace pour cocher), le detail du
  pilote touche en dernier (fichiers, lignes de CONFIG.SYS), et les
  boutons Installer, Tout cocher, Annuler et Aide. Parcourir... ouvre
  une petite boite de choix d'un repertoire (unites, [..], sous-
  repertoires ; nombre de profils .DDP du repertoire montre).

  Le profil .DDP (sous-ensemble du format d'OS/2)
  -------------------------------------------------
  Un fichier texte ; une balise seule sur sa ligne commence une section,
  les lignes qui suivent (non vides) en sont le contenu :
    :TITLE.       nom du pilote montre dans la liste (plusieurs lignes
                  sont mises bout a bout) ; sans titre : nom du .DDP ;
    :KEY.         cle du pilote (montree dans le detail) ;
    :FILES.       un fichier par ligne (premier mot de la ligne), cherche
                  dans le repertoire source et copie dans le repertoire
                  de destination (remplace s'il existe) ;
    :CONFIG.SYS.  lignes a mettre dans CONFIG.SYS (aussi :CONFIG.) ; la
                  macro $PATH$ est remplacee par le repertoire de
                  destination (sans la barre oblique inverse finale :
                  DEVICE=$PATH$\PILOTE.SYS donne DEVICE=C:\PILOTE.SYS).
  Les autres balises d'OS/2 (:README., :MODE., :INSTALL., :EXECUTE.,
  :DISKNAME....) sont lues mais sans effet (le detail les signale). Une
  ligne qui commence par un point-virgule est un commentaire (extension
  d'OS2-Zero).

  CONFIG.SYS
  ----------
  Les fins de ligne du fichier sont gardees (CR LF, ou LF seul comme le
  CONFIG.SYS du CD). Avant tout changement, CONFIG.SYS est copie dans le meme repertoire
  sous le premier nom libre CONFIG.001, CONFIG.002... (chaque
  installation garde la version d'avant). Chaque ligne du profil est
  ensuite mise a sa place :
    - deja presente a l'identique (sans tenir compte des majuscules) :
      rien ne change ;
    - SET NOM=valeur : remplace la ligne SET NOM= existante (sinon
      ajoutee a la fin) ;
    - IFS=, DEVICE=, BASEDEV=, RUN=, CALL= : remplace la ligne du meme
      mot-cle qui charge un fichier du meme nom (parametres changes),
      sinon ajoutee a la fin ;
    - DEVINFO=xxx, : remplace la ligne DEVINFO= du meme peripherique ;
    - autre MOT= (LIBPATH=, CODEPAGE=...) : remplace la ligne du meme
      mot-cle, sinon ajoutee a la fin.
  Les lignes REM ne sont jamais touchees. Ce que CONFIG.SYS d'OS2-Zero
  sait charger (noyau, partie 14) : IFS= (systemes de fichiers : HPFS,
  NTFS, FAT32, SMB, VBOXSF...), RUN=, SET (pilote son : SET
  AUDIODRIVER=SBAUDIO, ICHAUDIO, ESAUDIO ; carte reseau : SET
  NETDRIVER=E1000, PCNET, ENA, XENNET ; SET BLASTER=...), DEVINFO=KBD,
  COUNTRY=, CODEPAGE=, LIBPATH=... ; DEVICE= et BASEDEV= sont acceptees
  sans effet (pilotes 16 bits d'OS/2). Les changements valent au
  prochain demarrage. Sur le CD-ROM en direct, C: est le CD : les
  fichiers ecrits n'y vivent qu'en memoire, jusqu'a l'arret (le
  programme le dit).

  Exemples : C:\DDINSTAL contient SBLASTER.DDP (Sound Blaster 16 :
  SBAUDIO.DLL, SET AUDIODRIVER=SBAUDIO et SET BLASTER=...) et PCNET.DDP
  (AMD PCnet : PCNET.DLL, SET NETDRIVER=PCNET), avec ces pilotes ;
  choisir C:\DDINSTAL comme repertoire source pour les essayer.

  Parametres : /SOURCE:rep, /DEST:rep (valeurs de depart) ; /TEST
  (essais sans fenetre, resultats sur le port serie COM1 : lecture d'un
  profil, copie des fichiers et mise a jour d'un CONFIG.SYS d'essai dans
  C:\DDTEST (pilotes copies dans C:\DDDEST), copie de sauvegarde,
  seconde installation sans ligne en double, erreurs, puis les profils
  de C:\DDINSTAL ; les fichiers d'essai sont retires a la fin). }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030;
  WM_DRAWITEM = $0037; WM_ERASEBACKGROUND = $004F; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_NEWLINE = 8; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  LS_MULTIPLESEL = 1; LS_OWNERDRAW = 2;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  DRO_FILL = 1; DRO_OUTLINE = 2;

  AppName = 'Configuration des unit'#130's';

  { fenetre principale, selection des pilotes, choix d'un repertoire
    (zones clientes ; coordonnees des controles depuis le haut) }
  MW = 470; MH = 244;
  SW = 470; SH = 340;
  BW = 420; BH = 330;
  ID_SRC = 101; ID_SRCB = 102; ID_DST = 103; ID_DSTB = 104; ID_INST = 105; ID_CANCEL = 106; ID_HELP = 107;
  ID_LIST = 201; ID_OK = 202; ID_ALL = 203; ID_SCANCEL = 204; ID_SHELP = 205;
  ID_BPATH = 301; ID_BLIST = 302; ID_BOK = 303; ID_BCANCEL = 304;

  MaxDrv = 32; MaxFiles = 16; MaxCfg = 16;
  MaxLines = 600;
  CfgCap = 65536;
  MaxItems = 300;

Type
  PBytes = ^TBytes;
  TBytes = Array[0..65535] Of Byte;
  PLong = ^LongInt;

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
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function DosOpen(PName, PH, PAct, Size, Attr, OFlag, OMode, Ea : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, P, N, PGot : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, P, N, PDone : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Var
  Hab, Hmq, Frame, Client, Dummy, Hps, PH : LongInt;
  HSrc, HDst, HInst : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  FindBuf : Array[0..4095] Of Byte;
  CfgIn : Array[0..CfgCap - 1] Of Byte;
  CfgOut : Array[0..CfgCap - 1] Of Byte;
  CopyBuf : Array[0..32767] Of Byte;
  { pilotes lus dans les profils .DDP }
  NDrv : LongInt;
  DrvDdp : Array[0..MaxDrv - 1] Of String[12];
  DrvTitle : Array[0..MaxDrv - 1] Of String[80];
  DrvKey : Array[0..MaxDrv - 1] Of String[40];
  DrvIgn : Array[0..MaxDrv - 1] Of String[60];
  DrvNF, DrvNC : Array[0..MaxDrv - 1] Of LongInt;
  DrvFile : Array[0..MaxDrv - 1, 0..MaxFiles - 1] Of String[40];
  DrvCfg : Array[0..MaxDrv - 1, 0..MaxCfg - 1] Of String[200];
  DrvOn : Array[0..MaxDrv - 1] Of Boolean;
  { CONFIG.SYS en lignes }
  NLines : LongInt;
  CrLf : Boolean;                    { fins de ligne CR LF (sinon LF seul, comme le fichier lu) }
  Lines : Array[0..MaxLines - 1] Of String;
  CfgPathTest : String;              { CONFIG.SYS d'essai (/TEST) }
  SrcDir, DstDir : String;
  { boite Selection des pilotes }
  SFrame, SClient, SList : LongInt;
  SDone, SOk : Boolean;
  SMark, SNew : Array[0..MaxDrv - 1] Of Boolean;
  STog : LongInt;
  { boite de choix d'un repertoire }
  BFrame, BClient, BPath, BList : LongInt;
  BDone, BOk : Boolean;
  BDir, BRes : String;
  BN, BDdp : LongInt;
  BItem : Array[0..MaxItems - 1] Of String[80];
  Modal : Boolean;
  { resultat d'une installation }
  InstFiles, InstFail, InstSame, InstRepl, InstAdd : LongInt;
  InstBak, InstErr : String;
  TestMode : Boolean;
  TestOk, TestFail : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes;
Begin
  S := '';
  P := Pointer(A);
  If A <> 0 Then
    While (P^[Length(S)] <> 0) And (Length(S) < 255) Do S := S + Chr(P^[Length(S)]);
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

Function RdL(A : LongInt) : LongInt;
Var P : PLong;
Begin
  P := Pointer(A);
  RdL := P^;
End;

Procedure WrL(A, V : LongInt);
Var P : PLong;
Begin
  P := Pointer(A);
  P^ := V;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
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

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ premier mot de S }
Function FirstWord(S : String) : String;
Var K : LongInt;
Begin
  S := Trim(S);
  K := 1;
  While (K <= Length(S)) And (S[K] <> ' ') And (S[K] <> #9) Do Inc(K);
  FirstWord := Copy(S, 1, K - 1);
End;

{ nom du fichier sans son chemin }
Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

{ repertoire termine par \ (A: -> A:\, lettre d'unite en majuscule) }
Function NormDir(S : String) : String;
Begin
  S := Trim(S);
  If S = '' Then
  Begin
    NormDir := '';
    Exit;
  End;
  If (Length(S) >= 2) And (S[2] = ':') Then S[1] := UpCase(S[1]);
  If S[Length(S)] <> '\' Then S := S + '\';
  NormDir := S;
End;

{ repertoire sans la barre finale (macro $PATH$ : C:\ -> C:) }
Function NoSlash(S : String) : String;
Begin
  If (Length(S) > 0) And (S[Length(S)] = '\') Then S := Copy(S, 1, Length(S) - 1);
  NoSlash := S;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function FileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End
  Else FileExists := False;
End;

{ fichier entier dans CfgIn (rend la taille, -1 : absent) }
Function ReadAll(Path : String) : LongInt;
Var H, A, Got : LongInt;
Begin
  ReadAll := -1;
  H := 0; A := 0; Got := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@CfgIn), CfgCap - 1, LongInt(@Got)) <> 0 Then Got := 0;
  Dummy := DosClose(H);
  If (Got < 0) Or (Got > CfgCap - 1) Then Got := 0;
  ReadAll := Got;
End;

{ CfgOut[0..N-1] -> fichier ; faux : impossible (lecture seule...) }
Function WriteAll(Path : String; N : LongInt) : Boolean;
Var H, A, Done : LongInt;
Begin
  WriteAll := False;
  H := 0; A := 0; Done := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  If DosWrite(H, LongInt(@CfgOut), N, LongInt(@Done)) = 0 Then WriteAll := Done = N;
  Dummy := DosClose(H);
End;

{ copie d'un fichier (remplace la destination) ; rend la taille, -1 :
  source introuvable, -2 : ecriture impossible }
Function CopyFile(Src, Dst : String) : LongInt;
Var Hs, Hd, A, Got, Done, Tot : LongInt; Ok : Boolean;
Begin
  CopyFile := -1;
  Hs := 0; Hd := 0; A := 0;
  If DosOpen(Z(Src), LongInt(@Hs), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  CopyFile := -2;
  If DosOpen(Z(Dst), LongInt(@Hd), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    Dummy := DosClose(Hs);
    Exit;
  End;
  Tot := 0; Ok := True;
  Repeat
    Got := 0;
    If DosRead(Hs, LongInt(@CopyBuf), SizeOf(CopyBuf), LongInt(@Got)) <> 0 Then Got := 0;
    If Got > 0 Then
    Begin
      Done := 0;
      If (DosWrite(Hd, LongInt(@CopyBuf), Got, LongInt(@Done)) <> 0) Or (Done <> Got) Then Ok := False;
      Tot := Tot + Got;
    End;
  Until (Got <= 0) Or Not Ok;
  Dummy := DosClose(Hs);
  Dummy := DosClose(Hd);
  If Ok Then CopyFile := Tot;
End;

{ CONFIG.SYS du lecteur de demarrage }
Function CfgSysPath : String;
Var S : String;
Begin
  If CfgPathTest <> '' Then
  Begin
    CfgSysPath := CfgPathTest;
    Exit;
  End;
  S := GetEnvS('OS2_BOOTDRIVE');
  If (Length(S) < 2) Or (S[2] <> ':') Then S := 'C:';
  CfgSysPath := Copy(S, 1, 2) + '\CONFIG.SYS';
End;

{ demarrage du CD-ROM en direct : C: est le CD }
Function LiveCd : Boolean;
Begin
  LiveCd := KDisk(12, 0, 0) = 2;
End;

{ port serie COM1 (/TEST) }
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

{ ==================================================================== }
{ Profils .DDP                                                          }
{ ==================================================================== }

{ lire le profil Path (nom Name) dans la table des pilotes }
Function LoadDdp(Path, Name : String) : Boolean;
Var N, K, D, Sect : LongInt; L, U, W : String; C : Byte;

  Procedure DoLine;
  Begin
    L := Trim(L);
    If L = '' Then Exit;
    U := UpStr(L);
    If (L[1] = ':') And (L[Length(L)] = '.') And (Pos(' ', L) = 0) Then
    Begin
      If U = ':TITLE.' Then Sect := 1
      Else If U = ':KEY.' Then Sect := 2
      Else If U = ':FILES.' Then Sect := 3
      Else If (U = ':CONFIG.SYS.') Or (U = ':CONFIG.') Then Sect := 4
      Else
      Begin
        Sect := 0;
        If Length(DrvIgn[D]) + Length(U) < 58 Then DrvIgn[D] := DrvIgn[D] + U + ' ';
      End;
      Exit;
    End;
    If L[1] = ';' Then Exit;
    Case Sect Of
      1 :
        Begin
          If DrvTitle[D] <> '' Then DrvTitle[D] := DrvTitle[D] + ' ';
          DrvTitle[D] := Copy(DrvTitle[D] + L, 1, 80);
        End;
      2 : DrvKey[D] := Copy(L, 1, 40);
      3 :
        Begin
          W := FirstWord(L);
          If (W <> '') And (DrvNF[D] < MaxFiles) Then
          Begin
            DrvFile[D, DrvNF[D]] := Copy(BaseName(W), 1, 40);
            Inc(DrvNF[D]);
          End;
        End;
      4 :
        If DrvNC[D] < MaxCfg Then
        Begin
          DrvCfg[D, DrvNC[D]] := Copy(L, 1, 200);
          Inc(DrvNC[D]);
        End;
    End;
  End;

Begin
  LoadDdp := False;
  If NDrv >= MaxDrv Then Exit;
  N := ReadAll(Path);
  If N <= 0 Then Exit;
  D := NDrv;
  DrvDdp[D] := Copy(Name, 1, 12); DrvTitle[D] := ''; DrvKey[D] := ''; DrvIgn[D] := '';
  DrvNF[D] := 0; DrvNC[D] := 0; DrvOn[D] := False;
  Sect := 0; L := '';
  For K := 0 To N - 1 Do
  Begin
    C := CfgIn[K];
    If (C = 10) Or (C = 13) Then
    Begin
      DoLine;
      L := '';
    End
    Else If (C = 26) Then
    Begin
      { fin de fichier (Ctrl+Z) }
    End
    Else If Length(L) < 250 Then L := L + Chr(C);
  End;
  DoLine;
  If (DrvNF[D] = 0) And (DrvNC[D] = 0) Then Exit;
  If DrvTitle[D] = '' Then DrvTitle[D] := Name;
  Inc(NDrv);
  LoadDdp := True;
End;

{ noms des fichiers Mask du repertoire Dir (tries) dans BItem ; rend
  leur nombre (Dirs : les sous-repertoires seulement) }
Function ListDir(Dir, Mask : String; Dirs : Boolean) : LongInt;
Var H, N, Rc, Off, A, K, I, J, Cnt : LongInt; S, T : String;
Begin
  Cnt := 0;
  H := -1; N := 1;
  If Dirs Then A := $37 Else A := $07;
  Rc := DosFindFirst(Z(Dir + Mask), LongInt(@H), A, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      A := FindBuf[Off + 24];
      S := '';
      For K := 0 To FindBuf[Off + 28] - 1 Do
        If K < 78 Then S := S + Chr(FindBuf[Off + 29 + K]);
      If (S <> '.') And (S <> '..') And (Cnt < MaxItems) And (((A And $10) <> 0) = Dirs) Then
      Begin
        BItem[Cnt] := S;
        Inc(Cnt);
      End;
      Dec(N);
      K := FindBuf[Off] Or (FindBuf[Off + 1] Shl 8);
      If K = 0 Then N := 0 Else Off := Off + K;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  { tri par insertion, sans tenir compte de la casse }
  For I := 1 To Cnt - 1 Do
  Begin
    T := BItem[I]; S := UpStr(T);
    J := I;
    While (J > 0) And (UpStr(BItem[J - 1]) > S) Do
    Begin
      BItem[J] := BItem[J - 1];
      Dec(J);
    End;
    BItem[J] := T;
  End;
  ListDir := Cnt;
End;

{ tous les profils .DDP du repertoire Dir ; rend leur nombre }
Function ScanDdp(Dir : String) : LongInt;
Var Cnt, K : LongInt;
    Nm : Array[0..MaxDrv - 1] Of String[12];
Begin
  NDrv := 0;
  Cnt := ListDir(Dir, '*.DDP', False);
  If Cnt > MaxDrv Then Cnt := MaxDrv;
  For K := 0 To Cnt - 1 Do Nm[K] := Copy(BItem[K], 1, 12);
  For K := 0 To Cnt - 1 Do Dummy := Ord(LoadDdp(Dir + Nm[K], Nm[K]));
  ScanDdp := NDrv;
End;

{ ==================================================================== }
{ CONFIG.SYS                                                            }
{ ==================================================================== }

{ cle d'une ligne : deux lignes de meme cle se remplacent ('' : aucune) }
Function LineKey(L : String) : String;
Var U, W, R : String; P : LongInt;
Begin
  LineKey := '';
  U := UpStr(Trim(L));
  If (U = '') Or (Copy(U, 1, 3) = 'REM') Then Exit;
  If Copy(U, 1, 4) = 'SET ' Then
  Begin
    P := Pos('=', U);
    If P > 5 Then LineKey := 'SET ' + Trim(Copy(U, 5, P - 5));
    Exit;
  End;
  P := Pos('=', U);
  If P < 2 Then Exit;
  W := Trim(Copy(U, 1, P - 1));
  R := Trim(Copy(U, P + 1, 255));
  If (W = 'IFS') Or (W = 'DEVICE') Or (W = 'BASEDEV') Or (W = 'RUN') Or (W = 'CALL') Then
    LineKey := W + ' ' + BaseName(FirstWord(R))
  Else If W = 'DEVINFO' Then
  Begin
    P := Pos(',', R);
    If P > 0 Then R := Copy(R, 1, P - 1);
    LineKey := W + ' ' + Trim(R);
  End
  Else LineKey := W;
End;

{ CONFIG.SYS (CfgIn[0..N-1]) en lignes }
Procedure SplitLines(N : LongInt);
Var K : LongInt; L : String;
Begin
  NLines := 0; L := '';
  CrLf := N = 0;
  For K := 0 To N - 1 Do
    If CfgIn[K] = 13 Then CrLf := True;
  For K := 0 To N - 1 Do
    If CfgIn[K] = 10 Then
    Begin
      If NLines < MaxLines Then
      Begin
        Lines[NLines] := L;
        Inc(NLines);
      End;
      L := '';
    End
    Else If (CfgIn[K] <> 13) And (CfgIn[K] <> 26) And (Length(L) < 255) Then L := L + Chr(CfgIn[K]);
  If (L <> '') And (NLines < MaxLines) Then
  Begin
    Lines[NLines] := L;
    Inc(NLines);
  End;
End;

{ lignes -> CfgOut (fins de ligne du fichier lu : CR LF ou LF) ; rend
  la taille }
Function JoinLines : LongInt;
Var K, J, Out : LongInt;
Begin
  Out := 0;
  For K := 0 To NLines - 1 Do
  Begin
    For J := 1 To Length(Lines[K]) Do
      If Out < CfgCap - 2 Then
      Begin
        CfgOut[Out] := Ord(Lines[K][J]);
        Inc(Out);
      End;
    If Out < CfgCap - 2 Then
    Begin
      If CrLf Then
      Begin
        CfgOut[Out] := 13;
        Inc(Out);
      End;
      CfgOut[Out] := 10;
      Inc(Out);
    End;
  End;
  JoinLines := Out;
End;

{ macro $PATH$ : repertoire de destination }
Function Subst(L, Dst : String) : String;
Var P : LongInt;
Begin
  P := Pos('$PATH$', UpStr(L));
  While P > 0 Do
  Begin
    L := Copy(L, 1, P - 1) + NoSlash(Dst) + Copy(L, P + 6, 255);
    P := Pos('$PATH$', UpStr(L));
  End;
  Subst := L;
End;

{ mettre la ligne L dans les lignes de CONFIG.SYS : 0 deja presente,
  1 remplace une ligne de meme cle, 2 ajoutee }
Function MergeLine(L : String) : LongInt;
Var K : LongInt; Key, U : String;
Begin
  L := Trim(L);
  U := UpStr(L);
  For K := 0 To NLines - 1 Do
    If UpStr(Trim(Lines[K])) = U Then
    Begin
      MergeLine := 0;
      Exit;
    End;
  Key := LineKey(L);
  If Key <> '' Then
    For K := 0 To NLines - 1 Do
      If LineKey(Lines[K]) = Key Then
      Begin
        Lines[K] := L;
        MergeLine := 1;
        Exit;
      End;
  If NLines < MaxLines Then
  Begin
    Lines[NLines] := L;
    Inc(NLines);
  End;
  MergeLine := 2;
End;

{ premier nom libre CONFIG.001, CONFIG.002... a cote de Path }
Function BackupName(Path : String) : String;
Var K : LongInt; D, S : String;
Begin
  K := Length(Path);
  While (K > 0) And (Path[K] <> '\') Do Dec(K);
  D := Copy(Path, 1, K);
  BackupName := '';
  For K := 1 To 999 Do
  Begin
    S := IStr(K);
    While Length(S) < 3 Do S := '0' + S;
    If Not FileExists(D + 'CONFIG.' + S) Then
    Begin
      BackupName := D + 'CONFIG.' + S;
      Exit;
    End;
  End;
End;

{ installer les pilotes coches : copie des fichiers de Src dans Dst,
  puis CONFIG.SYS (copie de sauvegarde d'abord) ; vrai si tout a reussi }
Function Install(Src, Dst : String) : Boolean;
Var D, K, R, N : LongInt; Path : String; Need : Boolean;
Begin
  Install := False;
  InstFiles := 0; InstFail := 0; InstSame := 0; InstRepl := 0; InstAdd := 0;
  InstBak := ''; InstErr := '';
  Src := NormDir(Src); Dst := NormDir(Dst);
  { 1. fichiers }
  For D := 0 To NDrv - 1 Do
    If DrvOn[D] Then
      For K := 0 To DrvNF[D] - 1 Do
      Begin
        If UpStr(Src + DrvFile[D, K]) = UpStr(Dst + DrvFile[D, K]) Then Inc(InstFiles)
        Else
        Begin
          R := CopyFile(Src + DrvFile[D, K], Dst + DrvFile[D, K]);
          If R >= 0 Then Inc(InstFiles)
          Else
          Begin
            Inc(InstFail);
            If InstErr = '' Then
            Begin
              If R = -1 Then InstErr := 'Fichier introuvable : ' + Src + DrvFile[D, K]
              Else InstErr := 'Impossible d'''#130'crire ' + Dst + DrvFile[D, K];
            End;
          End;
        End;
      End;
  { 2. CONFIG.SYS }
  Need := False;
  For D := 0 To NDrv - 1 Do
    If DrvOn[D] And (DrvNC[D] > 0) Then Need := True;
  If Need Then
  Begin
    Path := CfgSysPath;
    N := ReadAll(Path);
    If N < 0 Then
    Begin
      InstErr := 'Fichier introuvable : ' + Path;
      Exit;
    End;
    SplitLines(N);
    InstBak := BackupName(Path);
    If (InstBak = '') Or (CopyFile(Path, InstBak) < 0) Then
    Begin
      InstErr := 'Copie de sauvegarde de ' + Path + ' impossible (lecture seule ?)';
      InstBak := '';
      Exit;
    End;
    For D := 0 To NDrv - 1 Do
      If DrvOn[D] Then
        For K := 0 To DrvNC[D] - 1 Do
          Case MergeLine(Subst(DrvCfg[D, K], Dst)) Of
            0 : Inc(InstSame);
            1 : Inc(InstRepl);
          Else
            Inc(InstAdd);
          End;
    If Not WriteAll(Path, JoinLines) Then
    Begin
      InstErr := 'Impossible d'''#130'crire ' + Path;
      Exit;
    End;
  End;
  Install := InstFail = 0;
End;

{ ==================================================================== }
{ Dessin et controles (coordonnees depuis le haut de la zone cliente)   }
{ ==================================================================== }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Owner : LongInt; Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  MShow := WinMessageBox(HWND_DESKTOP, Owner, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Procedure Say(Owner : LongInt; S : String; Fl : LongInt);
Begin
  MClr;
  MAddS(S);
  Dummy := MShow(Owner, AppName, Fl);
End;

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := PH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := PH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := PH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := PH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

{ texte coupe a Max caracteres }
Procedure OutCut(X, Y : LongInt; S : String; Max, Fg : LongInt);
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max - 1) + '>';
  OutTxt(X, Y, S, Fg);
End;

{ trait en creux (separateur des boutons) }
Procedure Groove(X1, X2, Y : LongInt);
Begin
  FBar(X1, Y, X2, Y, CLR_DARKGRAY);
  FBar(X1, Y + 1, X2, Y + 1, CLR_WHITE);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

{ controle de la zone cliente Par (hauteur Ht) en X, Y (depuis le haut) }
Function Ctl(Par, Ht, Cls : LongInt; Txt : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Par, Cls, Z(Txt), WS_VISIBLE Or Style, X, Ht - Y - H, W, H, Par, HWND_TOP, Id, 0, 0);
End;

Function Entry(Par, Ht, X, Y, W, Id : LongInt; S : String) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(Par, Ht, WC_ENTRYFIELD, S, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(H, EM_SETTEXTLIMIT, 200, 0);
  Entry := H;
End;

Function Button(Par, Ht, X, Y, W, Id : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  Button := Ctl(Par, Ht, WC_BUTTON, S, St, X, Y, W, 26, Id);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function GetText(H : LongInt) : String;
Begin
  TxtBuf[0] := 0;
  Dummy := WinQueryWindowText(H, 250, LongInt(@TxtBuf));
  GetText := Trim(GetZ(LongInt(@TxtBuf)));
End;

{ fenetre Frm de zone cliente W x H, centree, au premier plan }
Procedure Place(Frm, W, H : LongInt);
Var Rc : Array[0..3] Of LongInt; Fw, Fh : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Frm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(Frm, HWND_TOP, MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ ==================================================================== }
{ Boite de choix d'un repertoire (Parcourir...)                         }
{ ==================================================================== }

Procedure BFill;
Var K, Dsk, Map : LongInt;
Begin
  Dummy := WinSendMsg(BList, LM_DELETEALL, 0, 0);
  BN := ListDir(BDir, '*.*', True);
  For K := BN - 1 DownTo 0 Do BItem[K + 1] := '[' + BItem[K] + ']';
  Inc(BN);
  If Length(BDir) > 3 Then BItem[0] := '[..]'
  Else
  Begin
    For K := 1 To BN - 1 Do BItem[K - 1] := BItem[K];
    Dec(BN);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If (((Map Shr K) And 1) <> 0) And (BN < MaxItems) Then
      Begin
        BItem[BN] := '[-' + Chr(65 + K) + '-]';
        Inc(BN);
      End;
  For K := 0 To BN - 1 Do
  Begin
    PutZ(LongInt(@TxtBuf), BItem[K]);
    Dummy := WinSendMsg(BList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  End;
  { profils .DDP du repertoire (ListDir reutilise BItem : apres la liste) }
  BDdp := ListDir(BDir, '*.DDP', False);
  SetText(BPath, BDir);
  If BClient <> 0 Then Dummy := WinInvalidateRect(BClient, 0, 0);
End;

Procedure BEnter(S : String);
Var K : LongInt;
Begin
  If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') Then BDir := S[3] + ':\'
  Else If S = '[..]' Then
  Begin
    K := Length(BDir) - 1;
    While (K > 0) And (BDir[K] <> '\') Do Dec(K);
    If K > 0 Then BDir := Copy(BDir, 1, K);
  End
  Else If (Length(S) > 2) And (S[1] = '[') Then BDir := BDir + Copy(S, 2, Length(S) - 2) + '\';
  BFill;
End;

Function BrowseProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, Fl, Vk, SH, SP : LongInt; S : String;
Begin
  BrowseProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        SH := Hps; SP := PH;
        Hps := WinBeginPaint(H, 0, 0);
        PH := BH;
        FBar(0, 0, BW - 1, BH - 1, CLR_PALEGRAY);
        OutTxt(16, 10, 'R'#130'pertoire :', CLR_BLACK);
        If BDdp > 0 Then OutTxt(16, 262, IStr(BDdp) + ' profil(s) de pilote (.DDP) dans ce r'#130'pertoire', CLR_DARKGREEN)
        Else OutTxt(16, 262, 'Aucun profil de pilote (.DDP) dans ce r'#130'pertoire', CLR_DARKGRAY);
        Groove(8, BW - 9, 284);
        Dummy := WinEndPaint(Hps);
        Hps := SH; PH := SP;
      End;
    WM_ERASEBACKGROUND : BrowseProc := 0;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_BLIST) And (Hi16(Mp1) = LN_ENTER) Then
      Begin
        K := WinSendMsg(BList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < BN) Then BEnter(BItem[K]);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_BOK :
          Begin
            S := NormDir(GetText(BPath));
            If S <> '' Then
            Begin
              BRes := S; BOk := True; BDone := True;
            End;
          End;
      Else
        BDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then BDone := True
        Else BrowseProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : BDone := True;
  Else
    BrowseProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ choisir un repertoire (depart Path) ; vrai si OK }
Function Browse(Owner : LongInt; Title : String; Var Path : String) : Boolean;
Var Fl : LongInt; Q : Array[0..7] Of LongInt;
Begin
  Browse := False;
  BDir := NormDir(Path);
  If BDir = '' Then BDir := 'C:\';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  BClient := 0;
  BFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DdiBrowse'), Z2(Title), 0, 0, 0,
                               LongInt(@BClient));
  If BFrame = 0 Then Exit;
  BPath := Entry(BClient, BH, 16, 30, BW - 32, ID_BPATH, BDir);
  BList := Ctl(BClient, BH, WC_LISTBOX, '', WS_TABSTOP, 16, 60, BW - 32, 192, ID_BLIST);
  Dummy := Button(BClient, BH, 16, 294, 96, ID_BOK, 'OK', True);
  Dummy := Button(BClient, BH, 118, 294, 96, ID_BCANCEL, 'Annuler', False);
  BFill;
  Place(BFrame, BW, BH);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, BFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, BList);
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 0);
  BDone := False; BOk := False; BRes := '';
  While Not BDone Do
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then BDone := True
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 1);
  Dummy := WinDestroyWindow(BFrame);
  BFrame := 0; BClient := 0;
  If Owner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
  If BOk Then
  Begin
    Path := BRes;
    Browse := True;
  End;
End;

{ ==================================================================== }
{ Boite Selection des pilotes                                           }
{ ==================================================================== }

Procedure GLine(Hp, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hp, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hp, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hp, LongInt(@P));
End;

Procedure GRect(Hp, X1, Y1, X2, Y2, C, Fl : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hp, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hp, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hp, Fl, LongInt(@P), 0, 0);
End;

{ pilotes coches (selection de la liste a choix multiple) }
Procedure SCollect;
Var I : LongInt;
Begin
  For I := 0 To NDrv - 1 Do SNew[I] := False;
  I := WinSendMsg(SList, LM_QUERYSELECTION, -1, 0);
  While (I >= 0) And (I < NDrv) Do
  Begin
    SNew[I] := True;
    I := WinSendMsg(SList, LM_QUERYSELECTION, I, 0);
  End;
  For I := NDrv - 1 DownTo 0 Do
  Begin
    If SNew[I] <> SMark[I] Then STog := I;
    SMark[I] := SNew[I];
  End;
End;

Procedure SelPaint(H : LongInt);
Var D, K, Y, N : LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PH := SH;
  FBar(0, 0, SW - 1, SH - 1, CLR_PALEGRAY);
  OutCut(16, 8, 'Pilotes trouv'#130's dans ' + SrcDir + ' : ' + IStr(NDrv), 54, CLR_BLACK);
  OutTxt(16, 26, 'Cochez ceux '#133' installer (clic ou Espace) :', CLR_DARKBLUE);
  D := STog;
  If (D >= 0) And (D < NDrv) Then
  Begin
    S := DrvDdp[D];
    If DrvKey[D] <> '' Then S := S + ', cl'#130' ' + DrvKey[D];
    OutCut(16, 196, 'Profil : ' + S, 54, CLR_BLACK);
    S := '';
    For K := 0 To DrvNF[D] - 1 Do
    Begin
      If S <> '' Then S := S + ', ';
      S := S + DrvFile[D, K];
    End;
    If S = '' Then S := '(aucun)';
    OutCut(16, 214, 'Fichiers : ' + S, 54, CLR_BLACK);
    OutTxt(16, 232, 'CONFIG.SYS :', CLR_BLACK);
    Y := 232; N := 0;
    For K := 0 To DrvNC[D] - 1 Do
      If N < 2 Then
      Begin
        OutCut(124, Y, Subst(DrvCfg[D, K], DstDir), 41, CLR_DARKBLUE);
        Y := Y + 18; Inc(N);
      End;
    If DrvNC[D] > 2 Then OutTxt(124, Y, '(' + IStr(DrvNC[D] - 2) + ' autre(s) ligne(s))', CLR_DARKGRAY)
    Else If DrvNC[D] = 0 Then OutTxt(124, 232, '(rien)', CLR_DARKGRAY);
    If DrvIgn[D] <> '' Then OutCut(16, 268, 'Sans effet : ' + DrvIgn[D], 54, CLR_DARKGRAY);
  End
  Else OutTxt(16, 214, 'Touchez un pilote pour voir son d'#130'tail.', CLR_DARKGRAY);
  Groove(8, SW - 9, 292);
  Dummy := WinEndPaint(Hps);
End;

Function SelProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var K, Fl, Vk, X, Y, Hp : LongInt;
Begin
  SelProc := 0;
  Case Msg Of
    WM_PAINT : SelPaint(H);
    WM_ERASEBACKGROUND : SelProc := 0;
    WM_DRAWITEM :
      { case a cocher devant le titre (OWNERITEM : hps +4, fsState +8,
        rclItem +24) ; PMWIN ecrit le texte apres }
      If Lo16(Mp1) = ID_LIST Then
      Begin
        Hp := RdL(Mp2 + 4); X := RdL(Mp2 + 24); Y := RdL(Mp2 + 28);
        GRect(Hp, X + 4, Y + 2, X + 15, Y + 13, CLR_WHITE, DRO_FILL);
        GRect(Hp, X + 4, Y + 2, X + 15, Y + 13, CLR_BLACK, DRO_OUTLINE);
        If RdL(Mp2 + 8) <> 0 Then
          For K := 0 To 1 Do
          Begin
            GLine(Hp, X + 6, Y + 8 - K, X + 8, Y + 5 - K, CLR_BLACK);
            GLine(Hp, X + 8, Y + 5 - K, X + 13, Y + 11 - K, CLR_BLACK);
          End;
        WrL(Mp2 + 24, X + 22);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        SCollect;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK :
          Begin
            SCollect;
            K := 0;
            For Vk := 0 To NDrv - 1 Do
              If SMark[Vk] Then Inc(K);
            If K = 0 Then Say(SFrame, 'Cochez au moins un pilote '#133' installer.', MB_OK Or MB_WARNING)
            Else
            Begin
              For Vk := 0 To NDrv - 1 Do DrvOn[Vk] := SMark[Vk];
              SOk := True; SDone := True;
            End;
          End;
        ID_ALL :
          Begin
            For K := 0 To NDrv - 1 Do Dummy := WinSendMsg(SList, LM_SELECTITEM, K, 1);
            SCollect;
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        ID_SHELP :
          Say(SFrame, 'Cochez les pilotes '#133' installer (clic ou barre d''espacement), puis Installer. Le d'#130'tail ' +
              'montre le profil (.DDP) du dernier pilote touch'#130' : les fichiers copi'#130's dans ' + DstDir +
              ' et les lignes mises dans CONFIG.SYS.', MB_OK Or MB_INFORMATION);
      Else
        SDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then SDone := True
        Else SelProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : SDone := True;
  Else
    SelProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite de selection ; vrai si Installer (DrvOn : pilotes coches) }
Function SelectDrivers : Boolean;
Var Fl, K : LongInt; Q : Array[0..7] Of LongInt;
Begin
  SelectDrivers := False;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  SClient := 0;
  SFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DdiSelect'), Z2('S'#130'lection des pilotes'),
                               0, 0, 0, LongInt(@SClient));
  If SFrame = 0 Then Exit;
  SList := Ctl(SClient, SH, WC_LISTBOX, '', WS_TABSTOP Or LS_MULTIPLESEL Or LS_OWNERDRAW, 16, 46, SW - 32, 144,
               ID_LIST);
  For K := 0 To NDrv - 1 Do
  Begin
    PutZ(LongInt(@TxtBuf), DrvTitle[K]);
    Dummy := WinSendMsg(SList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
    SMark[K] := False;
  End;
  STog := -1;
  If NDrv = 1 Then STog := 0;
  Dummy := Button(SClient, SH, 16, 304, 96, ID_OK, 'Installer', True);
  Dummy := Button(SClient, SH, 118, 304, 110, ID_ALL, 'Tout cocher', False);
  Dummy := Button(SClient, SH, 234, 304, 96, ID_SCANCEL, 'Annuler', False);
  Dummy := Button(SClient, SH, 336, 304, 80, ID_SHELP, 'Aide', False);
  Place(SFrame, SW, SH);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, SFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, SList);
  Dummy := WinEnableWindow(Frame, 0);
  SDone := False; SOk := False;
  While Not SDone Do
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then SDone := True
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(SFrame);
  SFrame := 0; SClient := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  SelectDrivers := SOk;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  MAddS('Configuration des unit'#130's installe les pilotes de p'#130'riph'#130'riques d'#130'crits par un profil .DDP ');
  MAddS('(comme Device Driver Install d''OS/2 Warp). 1. R'#130'pertoire source : la disquette du fabricant (A:\) ');
  MAddS('ou le r'#130'pertoire qui contient les profils .DDP et les pilotes. 2. R'#130'pertoire de destination : o'#151' ');
  MAddS('copier les pilotes (C:\). 3. Installer : cochez les pilotes, puis Installer. Les fichiers sont copi'#130's, ');
  MAddS('CONFIG.SYS est gard'#130' (CONFIG.001, CONFIG.002...) puis mis '#133' jour ; red'#130'marrez OS2-Zero. ');
  MAddS('Exemples : C:\DDINSTAL (Sound Blaster 16, AMD PCnet).');
  Dummy := MShow(Frame, 'Aide - ' + AppName, MB_OK Or MB_INFORMATION);
End;

Procedure DoInstall;
Var S : String;
Begin
  SrcDir := NormDir(GetText(HSrc));
  DstDir := NormDir(GetText(HDst));
  If SrcDir = '' Then
  Begin
    Say(Frame, 'Indiquez le r'#130'pertoire source.', MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, HSrc);
    Exit;
  End;
  If DstDir = '' Then
  Begin
    Say(Frame, 'Indiquez le r'#130'pertoire de destination.', MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, HDst);
    Exit;
  End;
  SetText(HSrc, SrcDir); SetText(HDst, DstDir);
  If ScanDdp(SrcDir) = 0 Then
  Begin
    Say(Frame, 'Aucun profil de pilote (.DDP) dans ' + SrcDir + '. Ins'#130'rez la disquette des pilotes, ou ' +
        'choisissez un autre r'#130'pertoire source (Parcourir...). Exemples : C:\DDINSTAL.', MB_OK Or MB_WARNING);
    Exit;
  End;
  Modal := True;
  If Not SelectDrivers Then
  Begin
    Modal := False;
    Exit;
  End;
  Modal := False;
  If Install(SrcDir, DstDir) Then
  Begin
    MClr;
    MAddS(IStr(InstFiles) + ' fichier(s) copi'#130'(s) dans ' + DstDir + '. ');
    If InstBak <> '' Then
    Begin
      MAddS(CfgSysPath + ' mis '#133' jour : ' + IStr(InstAdd) + ' ligne(s) ajout'#130'e(s), ' + IStr(InstRepl) +
            ' remplac'#130'e(s), ' + IStr(InstSame) + ' d'#130'j'#133' pr'#130'sente(s) ; copie de sauvegarde : ' + InstBak + '. ');
    End;
    If LiveCd Then
      MAddS('CD-ROM en direct : ces fichiers ne vivent qu''en m'#130'moire jusqu'''#133' l''arr'#136't du syst'#138'me. ')
    Else MAddS('Red'#130'marrez OS2-Zero pour que les changements prennent effet.');
    Dummy := MShow(Frame, AppName, MB_OK Or MB_INFORMATION);
  End
  Else
  Begin
    S := InstErr;
    If S = '' Then S := 'L''installation a '#130'chou'#130'.';
    MClr;
    MAddS(S + '. ');
    If InstFail > 0 Then MAddS(IStr(InstFail) + ' fichier(s) non copi'#130'(s). ');
    If InstBak <> '' Then MAddS('Copie de sauvegarde de CONFIG.SYS : ' + InstBak + '.');
    Dummy := MShow(Frame, AppName, MB_OK Or MB_ERROR);
  End;
End;

Procedure MainPaint(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PH := MH;
  FBar(0, 0, MW - 1, MH - 1, CLR_PALEGRAY);
  OutTxt(16, 8, 'Ins'#130'rez la disquette des pilotes dans l''unit'#130' source, ou', CLR_BLACK);
  OutTxt(16, 26, 'indiquez le r'#130'pertoire qui contient les profils (.DDP).', CLR_BLACK);
  OutTxt(16, 54, 'R'#130'pertoire source :', CLR_DARKBLUE);
  OutTxt(16, 110, 'R'#130'pertoire de destination :', CLR_DARKBLUE);
  OutCut(16, 164, 'Fichier de configuration : ' + CfgSysPath, 54, CLR_BLACK);
  Groove(8, MW - 9, 194);
  Dummy := WinEndPaint(Hps);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt; S : String;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : MainPaint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_COMMAND :
      If Not Modal Then
        Case Lo16(Mp1) Of
          ID_INST : DoInstall;
          ID_CANCEL : Dummy := WinPostMsg(H, WM_CLOSE, 0, 0);
          ID_HELP : ShowHelp;
          ID_SRCB, ID_DSTB :
            Begin
              If Lo16(Mp1) = ID_SRCB Then S := GetText(HSrc) Else S := GetText(HDst);
              Modal := True;
              If Lo16(Mp1) = ID_SRCB Then
              Begin
                If Browse(Frame, 'R'#130'pertoire source', S) Then SetText(HSrc, S);
              End
              Else If Browse(Frame, 'R'#130'pertoire de destination', S) Then SetText(HDst, S);
              Modal := False;
            End;
        End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1) Then ShowHelp
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_F3) Or (Vk = VK_ESC)) Then
          Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : If Not Modal Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST, sortie sur COM1)                                       }
{ ==================================================================== }

Procedure TCheck(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('OK    ' + S);
  End
  Else
  Begin
    Inc(TestFail);
    Log('ECHEC ' + S);
  End;
End;

{ fichier d'essai a partir de S (lignes separees par |) }
Procedure PutTestFile(Path, S : String);
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do
    If S[K] = '|' Then
    Begin
      CfgOut[N] := 13; CfgOut[N + 1] := 10;
      N := N + 2;
    End
    Else
    Begin
      CfgOut[N] := Ord(S[K]);
      Inc(N);
    End;
  Dummy := Ord(WriteAll(Path, N));
End;

{ fichier d'essai -> lignes separees par | }
Function FileLines(Path : String) : String;
Var N, K : LongInt; S : String;
Begin
  S := '';
  N := ReadAll(Path);
  For K := 0 To N - 1 Do
    If CfgIn[K] = 10 Then S := S + '|'
    Else If (CfgIn[K] <> 13) And (Length(S) < 250) Then S := S + Chr(CfgIn[K]);
  FileLines := S;
End;

Procedure RunTests;
Var S, T : String; K, D : LongInt;
Begin
  TestOk := 0; TestFail := 0;
  Log('DDINSTAL /TEST : debut');
  { 1. cles des lignes de CONFIG.SYS }
  TCheck(LineKey('set audiodriver = SBAUDIO') = 'SET AUDIODRIVER', 'LineKey SET');
  TCheck(LineKey('IFS=C:\VBOXSF.IFS /X') = 'IFS VBOXSF.IFS', 'LineKey IFS (nom du fichier)');
  TCheck(LineKey('DEVICE=D:\PILOTES\COM.SYS') = 'DEVICE COM.SYS', 'LineKey DEVICE');
  TCheck(LineKey('DEVINFO=KBD,FR,C:\KEYBOARD.DCP') = 'DEVINFO KBD', 'LineKey DEVINFO');
  TCheck(LineKey('LIBPATH=.;C:\;') = 'LIBPATH', 'LineKey LIBPATH');
  TCheck(LineKey('REM SET BLASTER=A220') = '', 'LineKey REM');
  TCheck(Subst('DEVICE=$PATH$\X.SYS', 'C:\') = 'DEVICE=C:\X.SYS', 'macro $PATH$ (C:\)');
  TCheck(Subst('RUN=$path$\Y.EXE', 'D:\PILOTES\') = 'RUN=D:\PILOTES\Y.EXE', 'macro $PATH$ (D:\PILOTES\)');
  { 2. profil et repertoires d'essai }
  Dummy := DosCreateDir(Z('C:\DDTEST'), 0);
  Dummy := DosCreateDir(Z('C:\DDDEST'), 0);
  PutTestFile('C:\DDTEST\ESSAI.DDP', ':TITLE.|Pilote d''essai|de DDINSTAL|:KEY.|ESSAI01|:FILES.|ESSAI.DLL|' +
              'ESSAI.TXT  sous-rep|:CONFIG.SYS.|SET AUDIODRIVER=ESSAI|IFS=$PATH$\ESSAI.DLL /Q|RUN=$PATH$\ESSAI.TXT|' +
              ':README.|; commentaire|lisez-moi|');
  PutTestFile('C:\DDTEST\ESSAI.DLL', 'MZ essai de copie|ligne 2|');
  PutTestFile('C:\DDTEST\ESSAI.TXT', 'texte|');
  PutTestFile('C:\DDTEST\VIDE.DDP', ':TITLE.|Rien|');
  PutTestFile('C:\DDTEST\CONFIG.SYS', 'REM essai|PROTSHELL=C:\PMSHELL.EXE|IFS=C:\HPFS.IFS /CACHE:32|' +
              'REM SET AUDIODRIVER=SBAUDIO|SET AUDIODRIVER=ICHAUDIO|SET PATH=C:\;');
  K := 0;
  While K < 30 Do
  Begin
    Dummy := DosDelete(Z('C:\DDTEST\CONFIG.' + Copy('00' + IStr(K + 1), Length(IStr(K + 1)), 3)));
    Inc(K);
  End;
  Dummy := DosDelete(Z('C:\DDDEST\ESSAI.DLL'));
  TCheck(ScanDdp('C:\DDTEST\') = 1, 'ScanDdp : 1 profil valable (VIDE.DDP sans fichier ni ligne ignore)');
  TCheck(DrvTitle[0] = 'Pilote d''essai de DDINSTAL', 'titre sur deux lignes : ' + DrvTitle[0]);
  TCheck((DrvKey[0] = 'ESSAI01') And (DrvDdp[0] = 'ESSAI.DDP'), 'cle et nom du profil');
  TCheck((DrvNF[0] = 2) And (DrvFile[0, 0] = 'ESSAI.DLL') And (DrvFile[0, 1] = 'ESSAI.TXT'), ':FILES. (premier mot)');
  TCheck((DrvNC[0] = 3) And (DrvCfg[0, 1] = 'IFS=$PATH$\ESSAI.DLL /Q'), ':CONFIG.SYS. (3 lignes)');
  TCheck(DrvIgn[0] = ':README. ', 'balise :README. signalee sans effet');
  { 3. installation }
  CfgPathTest := 'C:\DDTEST\CONFIG.SYS';
  DrvOn[0] := True;
  TCheck(Install('C:\DDTEST', 'C:\DDDEST'), 'Install : ' + InstErr);
  TCheck((InstFiles = 2) And (InstFail = 0), 'deux fichiers copies');
  TCheck(FileLines('C:\DDDEST\ESSAI.DLL') = 'MZ essai de copie|ligne 2|', 'contenu de C:\DDDEST\ESSAI.DLL');
  TCheck(InstBak = 'C:\DDTEST\CONFIG.001', 'copie de sauvegarde ' + InstBak);
  TCheck(FileLines('C:\DDTEST\CONFIG.001') = 'REM essai|PROTSHELL=C:\PMSHELL.EXE|IFS=C:\HPFS.IFS /CACHE:32|' +
         'REM SET AUDIODRIVER=SBAUDIO|SET AUDIODRIVER=ICHAUDIO|SET PATH=C:\;', 'CONFIG.001 = CONFIG.SYS d''avant');
  S := FileLines('C:\DDTEST\CONFIG.SYS');
  Log('  -> ' + S);
  TCheck(S = 'REM essai|PROTSHELL=C:\PMSHELL.EXE|IFS=C:\HPFS.IFS /CACHE:32|REM SET AUDIODRIVER=SBAUDIO|' +
         'SET AUDIODRIVER=ESSAI|SET PATH=C:\;|IFS=C:\DDDEST\ESSAI.DLL /Q|RUN=C:\DDDEST\ESSAI.TXT|',
         'CONFIG.SYS : SET remplace a sa place, REM intact, IFS et RUN ajoutees');
  TCheck((InstAdd = 2) And (InstRepl = 1) And (InstSame = 0), 'compte : 2 ajoutees, 1 remplacee');
  { 4. seconde installation : pas de ligne en double, CONFIG.002 }
  DrvCfg[0, 1] := 'IFS=$PATH$\ESSAI.DLL /Q /V';
  TCheck(Install('C:\DDTEST\', 'C:\DDDEST\'), 'seconde Install');
  T := FileLines('C:\DDTEST\CONFIG.SYS');
  Log('  -> ' + T);
  TCheck(InstBak = 'C:\DDTEST\CONFIG.002', 'seconde copie de sauvegarde ' + InstBak);
  TCheck(T = 'REM essai|PROTSHELL=C:\PMSHELL.EXE|IFS=C:\HPFS.IFS /CACHE:32|REM SET AUDIODRIVER=SBAUDIO|' +
         'SET AUDIODRIVER=ESSAI|SET PATH=C:\;|IFS=C:\DDDEST\ESSAI.DLL /Q /V|RUN=C:\DDDEST\ESSAI.TXT|',
         'pas de double ; IFS du meme pilote remplacee (parametres)');
  TCheck((InstSame = 2) And (InstRepl = 1) And (InstAdd = 0), 'compte : 2 deja presentes, 1 remplacee');
  { 5. erreurs }
  DrvFile[0, 0] := 'ABSENT.DLL';
  TCheck(Not Install('C:\DDTEST\', 'C:\DDDEST\') And (InstFail = 1), 'fichier absent signale : ' + InstErr);
  CfgPathTest := 'C:\DDTEST\ABSENT.SYS';
  DrvFile[0, 0] := 'ESSAI.DLL';
  TCheck(Not Install('C:\DDTEST\', 'C:\DDDEST\'), 'CONFIG.SYS absent signale : ' + InstErr);
  CfgPathTest := '';
  { 6. profils livres dans C:\DDINSTAL }
  D := ScanDdp('C:\DDINSTAL\');
  TCheck(D >= 2, 'C:\DDINSTAL : ' + IStr(D) + ' profil(s)');
  For K := 0 To NDrv - 1 Do
  Begin
    S := DrvTitle[K] + ' [' + DrvDdp[K] + '] fichiers :';
    For D := 0 To DrvNF[K] - 1 Do
    Begin
      S := S + ' ' + DrvFile[K, D];
      TCheck(FileExists('C:\DDINSTAL\' + DrvFile[K, D]), '  ' + DrvFile[K, D] + ' present dans C:\DDINSTAL');
    End;
    Log('  ' + S);
    For D := 0 To DrvNC[K] - 1 Do Log('    CONFIG.SYS : ' + Subst(DrvCfg[K, D], 'C:\'));
  End;
  { 7. menage : fichiers d'essai retires }
  Dummy := DosDelete(Z('C:\DDDEST\ESSAI.DLL'));
  Dummy := DosDelete(Z('C:\DDDEST\ESSAI.TXT'));
  For K := 1 To 3 Do Dummy := DosDelete(Z('C:\DDTEST\CONFIG.00' + IStr(K)));
  Dummy := DosDelete(Z('C:\DDTEST\CONFIG.SYS'));
  Dummy := DosDelete(Z('C:\DDTEST\ESSAI.DDP'));
  Dummy := DosDelete(Z('C:\DDTEST\VIDE.DDP'));
  Dummy := DosDelete(Z('C:\DDTEST\ESSAI.DLL'));
  Dummy := DosDelete(Z('C:\DDTEST\ESSAI.TXT'));
  Log('DDINSTAL /TEST : ' + IStr(TestOk) + ' OK, ' + IStr(TestFail) + ' ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K : LongInt;
  S : String;

BEGIN
  TestMode := False; CfgPathTest := ''; Modal := False;
  SrcDir := 'A:\'; DstDir := 'C:\';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If UpStr(S) = '/TEST' Then TestMode := True
    Else If UpStr(Copy(S, 1, 8)) = '/SOURCE:' Then SrcDir := NormDir(Copy(S, 9, 200))
    Else If UpStr(Copy(S, 1, 6)) = '/DEST:' Then DstDir := NormDir(Copy(S, 7, 200));
  End;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('DdiMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DdiSelect'), LongInt(@SelProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DdiBrowse'), LongInt(@BrowseProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DdiMain'), Z2(AppName), 0, 0, 0, LongInt(@Client));
  If Frame = 0 Then Halt(1);
  HSrc := Entry(Client, MH, 16, 74, 330, ID_SRC, SrcDir);
  Dummy := Button(Client, MH, 354, 71, 100, ID_SRCB, 'Parcourir...', False);
  HDst := Entry(Client, MH, 16, 130, 330, ID_DST, DstDir);
  Dummy := Button(Client, MH, 354, 127, 100, ID_DSTB, 'Parcourir...', False);
  HInst := Button(Client, MH, 16, 206, 96, ID_INST, 'Installer', True);
  Dummy := Button(Client, MH, 118, 206, 96, ID_CANCEL, 'Annuler', False);
  Dummy := Button(Client, MH, 220, 206, 80, ID_HELP, 'Aide', False);
  Place(Frame, MW, MH);
  Dummy := WinSetFocus(HWND_DESKTOP, HSrc);
  Dummy := WinSendMsg(HSrc, EM_SETSEL, $7FFF0000, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.

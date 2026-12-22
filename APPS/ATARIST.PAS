{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ATARIST - Emulateur Atari ST pour OS2-Zero : processeur
                68000 et electronique du ST ; TOS, GEM (AES, VDI), bureau
                et OSS Personal Pascal reecrits en Pascal.
}

{ Compilation : OS2PC -Q APPS\ATARIST.PAS ATARIST.EXE
  Banc d'essai sous Linux : fpc -Mtp -O1 -oatarist APPS/ATARIST.PAS
    (sans Presentation Manager ; le disque C: est le repertoire stroot)
    atarist /COMPILE src dest   comme sous OS2-Zero (meme resultat, octet
                                pour octet)
    atarist /RUN prog script    lance prog sur le bureau, pilote par un
                                script (w n : attendre n trames, m x y,
                                d, u : souris, k, t, r : clavier, j n :
                                manette, s f.ppm : copie d'ecran, q : fin)
    atarist /DESK script        le bureau GEM, pilote par un script
    atarist /C src.PAS type     compile puis execute (type 0 GEM, 1 TOS)
    STRES=0/1/2 : resolution ; STACC=1 : charge les accessoires (/RUN)

  Utilisation :
    ATARIST                     fenetre de Presentation Manager
    ATARIST /FS                 plein ecran, dans sa propre session
                                (Ctrl+Echap revient au bureau d'OS2-Zero)
    ATARIST /FS /VGA            plein ecran en VGA 16 couleurs (plans)
    ATARIST disque.ST           demarre avec l'image dans le lecteur A:
    ATARIST prog.PRG            demarre le bureau GEM puis lance le
                                programme (.PRG, .APP, .TOS ou .TTP : les
                                parametres d'un .TTP sont demandes) ; c'est
                                ce que font l'Explorateur, le bureau et
                                North Commander au double clic. Un programme
                                de C:\ATARIST est lance sur place ; un
                                programme d'ailleurs est d'abord copie dans
                                C:\ATARIST avec les fichiers de meme nom
                                (.RSC, .INF...), le disque C: du ST
    ATARIST /COMPILE src dest   compile un programme de Personal Pascal
                                (dest : .PRG programme GEM, .TOS ou .TTP
                                programme TOS, .ACC accessoire) ; rend 0
                                si la compilation et la liaison reussissent
    ATARIST /TEST [programme]   essai sans fenetre (sortie sur COM1)

  Ce que fait le programme
  ------------------------
  ATARIST n'execute que des programmes de l'Atari ST : il n'a besoin
  d'aucune ROM. Le systeme d'exploitation du ST (TOS) et son interface
  graphique (GEM) sont reecrits ici en Pascal et s'executent dans l'hote
  (emulation de haut niveau) : quand un programme du ST appelle le
  GEMDOS (TRAP #1), le BIOS (TRAP #13), le XBIOS (TRAP #14), l'AES ou le
  VDI (TRAP #2) ou une fonction Line-A, une petite ROM de remplacement
  (192 Ko, construite au demarrage par BuildRom) passe la main a l'hote
  par une instruction Line-F reservee (F000h + numero). Tout le reste est
  emule au niveau du materiel :

  - le processeur 68000 complet (toutes les instructions, modes
    d'adressage, exceptions, mode superviseur, erreurs de bus et
    d'adresse, compte des cycles) ;
  - la memoire (512 Ko a 4 Mo), les variables du systeme (0400h a
    0800h), le Shifter (basse 320 x 200 en 16 couleurs, moyenne 640 x 200
    en 4 couleurs, haute 640 x 400 monochrome ; palette, adresse de
    l'ecran, compteur video), le MFP 68901 (minuteries A a D,
    interruptions), l'ACIA 6850 et le processeur du clavier (IKBD :
    souris relative ou absolue, manettes, horloge) et le YM2149 (son).
    Les disquettes sont des images .ST et .MSA lues et ecrites par l'hote
    (FAT12) : le controleur WD1772 et le DMA ne sont pas emules, si bien
    qu'un programme qui pilote lui-meme le controleur ne fonctionne
    pas. L'imprimante (PRN:) est recopiee dans C:\IMPRIM.TXT.

  Le TOS de l'hote : GEMDOS (fichiers, repertoires, Pexec, memoire,
  console VT52), BIOS, XBIOS (dont Dosound, Setscreen, Rsconf, Setprt,
  Kbrate, Supexec), Line-A ; le disque C: est le repertoire C:\ATARIST
  d'OS2-Zero (noms 8.3), A: et B: des images de disquette.

  Le GEM : un VDI complet (lignes, polygones, remplissages et motifs,
  marqueurs, texte avec nos polices 8 x 8 et 8 x 16 dessinees pour
  OS2-Zero, effets, copies de blocs, pointeur, entrees), un AES complet
  (appl, evnt, menu, objc avec tous les types d'objets, form, graf, scrp,
  fsel, wind, rsrc, shel), le selecteur de fichiers et les accessoires
  (.ACC charges au demarrage, menu Bureau). Le bureau GEM (Fichier,
  Affichage, Options) : fenetres de repertoires, icones, copie et
  deplacement par glisser-deposer, Nouveau dossier, Montrer infos,
  Formater, Installer une application, Installer un lecteur, Preferences,
  Enregistrer le Bureau (DESKTOP.INF), corbeille, imprimer l'ecran,
  icone Personal Pascal (ouvre C:\PASCAL.PRG ; un .PAS depose dessus
  s'ouvre dans l'IDE).

  OSS Personal Pascal : le compilateur de Personal Pascal d'OSSPAS.PAS
  (depot DEV-COOLS de l'auteur), adapte pour s'executer dans le ST de
  l'hote ; son editeur de liens, sa bibliotheque d'execution et les
  bibliotheques GEMSUBS (AES et VDI). C:\PASCAL.PRG ouvre l'environnement
  integre (edition, compilation, liaison, execution, messages). Les
  accessoires livres dans C:\ATARIST (Panneau de controle, Imprimante,
  RS232, Terminal VT52, Horloge), les jeux et les demonstrations sont des
  programmes de Personal Pascal compiles par ce compilateur ; leurs
  sources sont a cote (.PAS) et ATARIST /COMPILE les reproduit.

  Frontal d'OS2-Zero (fin du fichier) : deux fils. Le fil de
  l'emulation fait tourner le ST en temps reel (50 Hz en couleur, 71 Hz
  en monochrome) ; a chaque trame il prend les touches et la souris de
  la fenetre, lit la manette (GAMEPAD.DLL : port 1 du ST), produit le son
  du YM2149 (MDM.DLL) et convertit les lignes de l'ecran qui ont change.
  Le fil principal est la fenetre de PM (menus Fichier, Machine, Options,
  Aide) ou, avec /FS, la boucle du plein ecran (VESA 640 x 480 en 256
  couleurs ou VGA en plans, souris absolue de VirtualBox ou VMware).

  Aucune ROM, aucun logiciel ni aucune image d'Atari ou de Digital
  Research n'est inclus : les textes, les icones et les polices sont
  propres a OS2-Zero. }

Program AtariSt;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{$IFNDEF OS2PC}
Uses Dos;
{$ENDIF}

{ ==================================================================== }
{ Types et utilitaires                                                  }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PByte = ^Byte;
  PLong = ^LongInt;
  PWord16 = ^Word;

Const
  Hex : String[16] = '0123456789ABCDEF';

{$IFDEF OS2PC}
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Flags : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KVideo(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';
Function KMouRead(P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMouRead';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';
{$ENDIF}

Var
  Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function HexN(V, N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := N - 1 DownTo 0 Do S := S + Hex[((V Shr (I * 4)) And 15) + 1];
  HexN := S;
End;

Function HexL(V : LongInt) : String;
Begin
  HexL := HexN(V, 6);
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

Function LowStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'A') And (S[I] <= 'Z') Then S[I] := Chr(Ord(S[I]) + 32);
  LowStr := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var V : LongInt; C : Integer;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  SVal := V;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Procedure PokeB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function PeekB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  PeekB := Q^;
End;

Procedure PokeL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function PeekL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  PeekL := Q^;
End;

Procedure PokeW(A, V : LongInt);
Begin
  PokeB(A, V And 255);
  PokeB(A + 1, (V Shr 8) And 255);
End;

Function PeekW(A : LongInt) : LongInt;
Begin
  PeekW := PeekB(A) Or (PeekB(A + 1) Shl 8);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PokeB(A + K - 1, Ord(S[K]));
  PokeB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := PeekB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := PeekB(A);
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

Function BigMem(N : LongInt) : Pointer;
Var P : Pointer;
{$IFDEF OS2PC}
    A : LongInt;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  P := Pointer(A);
  {$ELSE}
  GetMem(P, N);
  {$ENDIF}
  If P <> Nil Then FillChar(P^, N, 0);
  BigMem := P;
End;

Procedure BigFree(P : Pointer; N : LongInt);
Begin
  If P = Nil Then Exit;
  {$IFDEF OS2PC}
  Dummy := DosFreeMem(LongInt(P));
  {$ELSE}
  FreeMem(P, N);
  {$ENDIF}
End;

{ milliseconde de l'horloge du systeme }
Function NowMs : LongInt;
{$IFDEF OS2PC}
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;
{$ELSE}
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  NowMs := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + LongInt(C) * 10;
End;
{$ENDIF}

Procedure SleepMs(Ms : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosSleep(Ms);
  {$ENDIF}
End;

Function GetEnvS(N : String) : String;
{$IFDEF OS2PC}
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;
{$ELSE}
Begin
  GetEnvS := GetEnv(N);
End;
{$ENDIF}

{ ---------------------------------------------------- journal (COM1) }

Var
  TestMode : Boolean;
  LogOn : Boolean;

Procedure ComOut(S : String);
{$IFDEF OS2PC}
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
{$ELSE}
Begin
  WriteLn(S);
End;
{$ENDIF}

Procedure Log(S : String);
Begin
  If LogOn Or TestMode Then ComOut(S);
End;

{ ==================================================================== }
{ Fichiers de l'hote (OS2-Zero, ou Linux pour le banc d'essai)          }
{ ==================================================================== }
{ Poignees : entiers ; -1 = echec. Dates et heures au format du DOS (et
  du GEMDOS) : heure = h * 2048 + mn * 32 + s / 2, date = (annee - 1980)
  * 512 + mois * 32 + jour. }

Type
  THFind = Record
    Name : String[255];
    Attr, Size, FTime, FDate : LongInt;
    H : LongInt;
  End;

{$IFDEF OS2PC}
Var
  HFindBuf : Array[0..1023] Of Byte;
  HInfo : Array[0..63] Of Byte;

Function HOpen(N : String; Mode : LongInt) : LongInt;
Var H, A, Am : LongInt;
Begin
  H := 0; A := 0;
  If Mode = 0 Then Am := $40 Else Am := $42;
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, 1, Am, 0) <> 0 Then H := -1;
  HOpen := H;
End;

Function HCreate(N : String) : LongInt;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) <> 0 Then H := -1;
  HCreate := H;
End;

Function HRead(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, LongInt(@Buf), N, LongInt(@A)) <> 0 Then A := -1;
  HRead := A;
End;

Function HWrite(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If N = 0 Then
  Begin
    Dummy := DosSetFilePtr(H, 0, 1, LongInt(@A));
    Dummy := DosSetFileSize(H, A);
    HWrite := 0;
    Exit;
  End;
  If DosWrite(H, LongInt(@Buf), N, LongInt(@A)) <> 0 Then A := -1;
  HWrite := A;
End;

Function HSeek(H, P, M : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, P, M, LongInt(@A)) <> 0 Then A := -1;
  HSeek := A;
End;

Procedure HClose(H : LongInt);
Begin
  If H >= 0 Then Dummy := DosClose(H);
End;

Function HSize(H : LongInt) : LongInt;
Var C, E : LongInt;
Begin
  C := HSeek(H, 0, 1);
  E := HSeek(H, 0, 2);
  Dummy := HSeek(H, C, 0);
  HSize := E;
End;

Function HDelete(N : String) : Boolean;
Begin
  HDelete := DosDelete(Z(N)) = 0;
End;

Function HRename(A, B : String) : Boolean;
Begin
  HRename := DosMove(Z(A), Z2(B)) = 0;
End;

Function HMkDir(N : String) : Boolean;
Begin
  HMkDir := DosCreateDir(Z(N), 0) = 0;
End;

Function HRmDir(N : String) : Boolean;
Begin
  HRmDir := DosDeleteDir(Z(N)) = 0;
End;

Procedure HFill(Var F : THFind);
Var B : LongInt;
Begin
  B := LongInt(@HFindBuf);
  F.FDate := PeekW(B + 12); F.FTime := PeekW(B + 14);
  F.Size := PeekL(B + 16); F.Attr := PeekB(B + 24);
  F.Name := GetZ(B + 29);
End;

Function HFindFirst(Spec : String; Attr : LongInt; Var F : THFind) : Boolean;
Var N : LongInt;
Begin
  F.H := -1; N := 1;
  If DosFindFirst(Z(Spec), LongInt(@F.H), Attr And $37, LongInt(@HFindBuf), SizeOf(HFindBuf), LongInt(@N), 1) = 0 Then
  Begin
    HFill(F);
    HFindFirst := True;
  End
  Else
  Begin
    F.H := -1;
    HFindFirst := False;
  End;
End;

Function HFindNext(Var F : THFind) : Boolean;
Var N : LongInt;
Begin
  N := 1;
  If (F.H <> -1) And (DosFindNext(F.H, LongInt(@HFindBuf), SizeOf(HFindBuf), LongInt(@N)) = 0) Then
  Begin
    HFill(F);
    HFindNext := True;
  End
  Else HFindNext := False;
End;

Procedure HFindClose(Var F : THFind);
Begin
  If F.H <> -1 Then Dummy := DosFindClose(F.H);
  F.H := -1;
End;

Procedure HGetFTime(H : LongInt; Var Tm, Dt : LongInt);
Begin
  Tm := 0; Dt := 0;
  If DosQueryFileInfo(H, 1, LongInt(@HInfo), 24) = 0 Then
  Begin
    Dt := PeekW(LongInt(@HInfo) + 8);
    Tm := PeekW(LongInt(@HInfo) + 10);
  End;
End;

Procedure HSetFTime(H, Tm, Dt : LongInt);
Begin
  If DosQueryFileInfo(H, 1, LongInt(@HInfo), 24) = 0 Then
  Begin
    PokeW(LongInt(@HInfo) + 8, Dt);
    PokeW(LongInt(@HInfo) + 10, Tm);
    Dummy := DosSetFileInfo(H, 1, LongInt(@HInfo), 24);
  End;
End;

Function HGetAttr(N : String) : LongInt;
Begin
  If DosQueryPathInfo(Z(N), 1, LongInt(@HInfo), 24) = 0 Then HGetAttr := PeekB(LongInt(@HInfo) + 20)
  Else HGetAttr := -1;
End;

Procedure HSetAttr(N : String; A : LongInt);
Begin
  If DosQueryPathInfo(Z(N), 1, LongInt(@HInfo), 24) = 0 Then
  Begin
    PokeL(LongInt(@HInfo) + 20, A And $27);
    Dummy := DosSetPathInfo(Z(N), 1, LongInt(@HInfo), 24, 0);
  End;
End;

Procedure HNow(Var Tm, Dt : LongInt);
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  Tm := (LongInt(B[0]) Shl 11) Or (LongInt(B[1]) Shl 5) Or (B[2] Shr 1);
  Dt := ((PeekW(LongInt(@B) + 6) - 1980) Shl 9) Or (LongInt(B[5]) Shl 5) Or B[4];
End;

{ heure de l'hote a la seconde pres }
Function HSecs : LongInt;
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  HSecs := LongInt(B[0]) * 3600 + LongInt(B[1]) * 60 + B[2];
End;

{$ELSE}

Const
  HMax = 40;

Var
  HF : Array[0..HMax - 1] Of File;
  HUsed : Array[0..HMax - 1] Of Boolean;
  HSr : Array[0..15] Of SearchRec;
  HSrUsed : Array[0..15] Of Boolean;

Function HSlot : LongInt;
Var I : LongInt;
Begin
  HSlot := -1;
  For I := 0 To HMax - 1 Do
    If Not HUsed[I] Then
    Begin
      HSlot := I;
      Exit;
    End;
End;

Function HOpen(N : String; Mode : LongInt) : LongInt;
Var I : LongInt;
Begin
  HOpen := -1;
  I := HSlot;
  If I < 0 Then Exit;
  Assign(HF[I], N);
  If Mode = 0 Then FileMode := 0 Else FileMode := 2;
  Reset(HF[I], 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  HUsed[I] := True;
  HOpen := I + 5;
End;

Function HCreate(N : String) : LongInt;
Var I : LongInt;
Begin
  HCreate := -1;
  I := HSlot;
  If I < 0 Then Exit;
  Assign(HF[I], N);
  Rewrite(HF[I], 1);
  If IOResult <> 0 Then Exit;
  HUsed[I] := True;
  HCreate := I + 5;
End;

Function HRead(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  Got := 0;
  BlockRead(HF[H - 5], Buf, N, Got);
  If IOResult <> 0 Then Got := -1;
  HRead := Got;
End;

Function HWrite(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  Got := 0;
  If N = 0 Then
  Begin
    Truncate(HF[H - 5]);
    If IOResult <> 0 Then ;
    HWrite := 0;
    Exit;
  End;
  BlockWrite(HF[H - 5], Buf, N, Got);
  If IOResult <> 0 Then Got := -1;
  HWrite := Got;
End;

Function HSeek(H, P, M : LongInt) : LongInt;
Var Np : LongInt;
Begin
  Case M Of
    0 : Np := P;
    1 : Np := FilePos(HF[H - 5]) + P;
  Else
    Np := FileSize(HF[H - 5]) + P;
  End;
  If Np < 0 Then Np := 0;
  Seek(HF[H - 5], Np);
  If IOResult <> 0 Then Np := -1;
  HSeek := Np;
End;

Procedure HClose(H : LongInt);
Begin
  If (H >= 5) And (H < 5 + HMax) And HUsed[H - 5] Then
  Begin
    Close(HF[H - 5]);
    If IOResult <> 0 Then ;
    HUsed[H - 5] := False;
  End;
End;

Function HSize(H : LongInt) : LongInt;
Begin
  HSize := FileSize(HF[H - 5]);
End;

Function HDelete(N : String) : Boolean;
Var F : File;
Begin
  Assign(F, N);
  Erase(F);
  HDelete := IOResult = 0;
End;

Function HRename(A, B : String) : Boolean;
Var F : File;
Begin
  Assign(F, A);
  Rename(F, B);
  HRename := IOResult = 0;
End;

Function HMkDir(N : String) : Boolean;
Begin
  MkDir(N);
  HMkDir := IOResult = 0;
End;

Function HRmDir(N : String) : Boolean;
Begin
  RmDir(N);
  HRmDir := IOResult = 0;
End;

Procedure HFill(Var F : THFind);
Var Dt : DateTime;
Begin
  F.Name := HSr[F.H].Name;
  F.Attr := HSr[F.H].Attr;
  F.Size := HSr[F.H].Size;
  UnpackTime(HSr[F.H].Time, Dt);
  F.FTime := (LongInt(Dt.Hour) Shl 11) Or (LongInt(Dt.Min) Shl 5) Or (Dt.Sec Shr 1);
  F.FDate := ((LongInt(Dt.Year) - 1980) Shl 9) Or (LongInt(Dt.Month) Shl 5) Or Dt.Day;
End;

Function HFindFirst(Spec : String; Attr : LongInt; Var F : THFind) : Boolean;
Var I : LongInt;
Begin
  HFindFirst := False;
  F.H := -1;
  For I := 0 To 15 Do
    If (F.H < 0) And Not HSrUsed[I] Then F.H := I;
  If F.H < 0 Then Exit;
  FindFirst(Spec, Attr Or $21, HSr[F.H]);
  If DosError <> 0 Then
  Begin
    F.H := -1;
    Exit;
  End;
  HSrUsed[F.H] := True;
  HFill(F);
  HFindFirst := True;
End;

Function HFindNext(Var F : THFind) : Boolean;
Begin
  HFindNext := False;
  If F.H < 0 Then Exit;
  FindNext(HSr[F.H]);
  If DosError <> 0 Then Exit;
  HFill(F);
  HFindNext := True;
End;

Procedure HFindClose(Var F : THFind);
Begin
  If F.H >= 0 Then
  Begin
    FindClose(HSr[F.H]);
    HSrUsed[F.H] := False;
  End;
  F.H := -1;
End;

Procedure HGetFTime(H : LongInt; Var Tm, Dt : LongInt);
Var T : LongInt; D : DateTime;
Begin
  GetFTime(HF[H - 5], T);
  UnpackTime(T, D);
  Tm := (LongInt(D.Hour) Shl 11) Or (LongInt(D.Min) Shl 5) Or (D.Sec Shr 1);
  Dt := ((LongInt(D.Year) - 1980) Shl 9) Or (LongInt(D.Month) Shl 5) Or D.Day;
End;

Procedure HSetFTime(H, Tm, Dt : LongInt);
Var T : LongInt; D : DateTime;
Begin
  D.Hour := Tm Shr 11; D.Min := (Tm Shr 5) And 63; D.Sec := (Tm And 31) * 2;
  D.Year := (Dt Shr 9) + 1980; D.Month := (Dt Shr 5) And 15; D.Day := Dt And 31;
  PackTime(D, T);
  SetFTime(HF[H - 5], T);
End;

Function HGetAttr(N : String) : LongInt;
Var F : File; A : Word;
Begin
  Assign(F, N);
  GetFAttr(F, A);
  If DosError <> 0 Then HGetAttr := -1 Else HGetAttr := A;
End;

Procedure HSetAttr(N : String; A : LongInt);
Var F : File;
Begin
  Assign(F, N);
  SetFAttr(F, A And $27);
End;

Procedure HNow(Var Tm, Dt : LongInt);
Var Y, Mo, D, Dw, H, Mi, S, C : Word;
Begin
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, S, C);
  Tm := (LongInt(H) Shl 11) Or (LongInt(Mi) Shl 5) Or (S Shr 1);
  Dt := ((LongInt(Y) - 1980) Shl 9) Or (LongInt(Mo) Shl 5) Or D;
End;

Function HSecs : LongInt;
Var H, Mi, S, C : Word;
Begin
  GetTime(H, Mi, S, C);
  HSecs := LongInt(H) * 3600 + LongInt(Mi) * 60 + S;
End;
{$ENDIF}

Function HExists(N : String) : Boolean;
Var H : LongInt;
Begin
  H := HOpen(N, 0);
  If H >= 0 Then HClose(H);
  HExists := H >= 0;
End;

Function HDirExists(N : String) : Boolean;
Var A : LongInt;
Begin
  If (Length(N) > 3) And ((N[Length(N)] = '\') Or (N[Length(N)] = '/')) Then N := Copy(N, 1, Length(N) - 1);
  A := HGetAttr(N);
  HDirExists := (A >= 0) And ((A And $10) <> 0);
End;

{ chargement d'un fichier entier dans un tampon de l'hote }
Function HLoad(N : String; Var P : PBytes; Var Len : LongInt) : Boolean;
Var H : LongInt;
Begin
  HLoad := False;
  P := Nil; Len := 0;
  H := HOpen(N, 0);
  If H < 0 Then Exit;
  Len := HSize(H);
  P := BigMem(Len + 16);
  If P = Nil Then
  Begin
    HClose(H);
    Exit;
  End;
  If Len > 0 Then
    If HRead(H, P^, Len) <> Len Then
    Begin
      HClose(H);
      Exit;
    End;
  HClose(H);
  HLoad := True;
End;
Const
 Fnt8Dat : Array[0..2047] Of Byte = (
  $00,$00,$00,$00,$00,$00,$00,$00,
  $18,$3C,$7E,$18,$18,$18,$18,$00,
  $18,$18,$18,$18,$7E,$3C,$18,$00,
  $08,$0C,$FE,$FE,$0C,$08,$00,$00,
  $10,$30,$7F,$7F,$30,$10,$00,$00,
  $FC,$84,$B4,$94,$B4,$84,$FC,$00,
  $00,$7C,$44,$5F,$51,$71,$11,$1F,
  $FC,$A4,$94,$8C,$9C,$84,$FC,$00,
  $03,$06,$0C,$98,$D8,$70,$20,$00,
  $3C,$52,$91,$9D,$81,$42,$3C,$00,
  $10,$38,$38,$38,$7C,$00,$10,$00,
  $0C,$0E,$0B,$08,$38,$78,$30,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $18,$3C,$3C,$18,$18,$00,$18,$00,
  $66,$66,$24,$00,$00,$00,$00,$00,
  $6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
  $10,$7C,$C4,$78,$16,$F8,$10,$00,
  $C2,$C6,$0C,$18,$30,$66,$C6,$00,
  $38,$6C,$38,$76,$DC,$CC,$76,$00,
  $18,$18,$30,$00,$00,$00,$00,$00,
  $0C,$18,$30,$30,$30,$18,$0C,$00,
  $30,$18,$0C,$0C,$0C,$18,$30,$00,
  $00,$66,$3C,$FF,$3C,$66,$00,$00,
  $00,$18,$18,$7E,$18,$18,$00,$00,
  $00,$00,$00,$00,$00,$18,$18,$30,
  $00,$00,$00,$7E,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$18,$18,$00,
  $03,$06,$0C,$18,$30,$60,$C0,$00,
  $3C,$66,$6E,$7E,$76,$66,$3C,$00,
  $18,$38,$18,$18,$18,$18,$7E,$00,
  $3C,$66,$06,$0C,$38,$60,$7E,$00,
  $3C,$66,$06,$1C,$06,$66,$3C,$00,
  $0C,$1C,$3C,$6C,$7E,$0C,$0C,$00,
  $7E,$60,$7C,$06,$06,$66,$3C,$00,
  $1C,$30,$60,$7C,$66,$66,$3C,$00,
  $7E,$06,$0C,$18,$30,$30,$30,$00,
  $3C,$66,$66,$3C,$66,$66,$3C,$00,
  $3C,$66,$66,$3E,$06,$0C,$38,$00,
  $00,$18,$18,$00,$18,$18,$00,$00,
  $00,$18,$18,$00,$18,$18,$30,$00,
  $0C,$18,$30,$60,$30,$18,$0C,$00,
  $00,$00,$7E,$00,$7E,$00,$00,$00,
  $60,$30,$18,$0C,$18,$30,$60,$00,
  $3C,$66,$06,$0C,$18,$00,$18,$00,
  $7C,$C6,$DE,$DE,$DC,$C0,$7C,$00,
  $18,$3C,$66,$66,$7E,$66,$66,$00,
  $7C,$66,$66,$7C,$66,$66,$7C,$00,
  $3C,$66,$60,$60,$60,$66,$3C,$00,
  $78,$6C,$66,$66,$66,$6C,$78,$00,
  $7E,$60,$60,$7C,$60,$60,$7E,$00,
  $7E,$60,$60,$7C,$60,$60,$60,$00,
  $3C,$66,$60,$6E,$66,$66,$3E,$00,
  $66,$66,$66,$7E,$66,$66,$66,$00,
  $3C,$18,$18,$18,$18,$18,$3C,$00,
  $1E,$0C,$0C,$0C,$0C,$6C,$38,$00,
  $66,$6C,$78,$70,$78,$6C,$66,$00,
  $60,$60,$60,$60,$60,$60,$7E,$00,
  $C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
  $66,$76,$7E,$7E,$6E,$66,$66,$00,
  $3C,$66,$66,$66,$66,$66,$3C,$00,
  $7C,$66,$66,$7C,$60,$60,$60,$00,
  $3C,$66,$66,$66,$6E,$6C,$36,$00,
  $7C,$66,$66,$7C,$78,$6C,$66,$00,
  $3C,$66,$60,$3C,$06,$66,$3C,$00,
  $7E,$18,$18,$18,$18,$18,$18,$00,
  $66,$66,$66,$66,$66,$66,$3C,$00,
  $66,$66,$66,$66,$66,$3C,$18,$00,
  $C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
  $66,$66,$3C,$18,$3C,$66,$66,$00,
  $66,$66,$66,$3C,$18,$18,$18,$00,
  $7E,$06,$0C,$18,$30,$60,$7E,$00,
  $3C,$30,$30,$30,$30,$30,$3C,$00,
  $C0,$60,$30,$18,$0C,$06,$03,$00,
  $3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
  $10,$38,$6C,$C6,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$FF,
  $30,$18,$08,$00,$00,$00,$00,$00,
  $00,$00,$3C,$06,$3E,$66,$3E,$00,
  $60,$60,$7C,$66,$66,$66,$7C,$00,
  $00,$00,$3C,$60,$60,$60,$3C,$00,
  $06,$06,$3E,$66,$66,$66,$3E,$00,
  $00,$00,$3C,$66,$7E,$60,$3C,$00,
  $1C,$30,$30,$7C,$30,$30,$30,$00,
  $00,$00,$3E,$66,$66,$3E,$06,$3C,
  $60,$60,$7C,$66,$66,$66,$66,$00,
  $18,$00,$38,$18,$18,$18,$3C,$00,
  $0C,$00,$1C,$0C,$0C,$0C,$6C,$38,
  $60,$60,$66,$6C,$78,$6C,$66,$00,
  $38,$18,$18,$18,$18,$18,$3C,$00,
  $00,$00,$6C,$FE,$D6,$D6,$C6,$00,
  $00,$00,$7C,$66,$66,$66,$66,$00,
  $00,$00,$3C,$66,$66,$66,$3C,$00,
  $00,$00,$7C,$66,$66,$7C,$60,$60,
  $00,$00,$3E,$66,$66,$3E,$06,$06,
  $00,$00,$7C,$66,$60,$60,$60,$00,
  $00,$00,$3E,$60,$3C,$06,$7C,$00,
  $30,$30,$7C,$30,$30,$30,$1C,$00,
  $00,$00,$66,$66,$66,$66,$3E,$00,
  $00,$00,$66,$66,$66,$3C,$18,$00,
  $00,$00,$C6,$D6,$D6,$FE,$6C,$00,
  $00,$00,$66,$3C,$18,$3C,$66,$00,
  $00,$00,$66,$66,$66,$3E,$06,$3C,
  $00,$00,$7E,$0C,$18,$30,$7E,$00,
  $0E,$18,$18,$70,$18,$18,$0E,$00,
  $18,$18,$18,$18,$18,$18,$18,$18,
  $70,$18,$18,$0E,$18,$18,$70,$00,
  $76,$DC,$00,$00,$00,$00,$00,$00,
  $10,$38,$6C,$C6,$C6,$FE,$00,$00,
  $3C,$66,$60,$60,$66,$3C,$0C,$18,
  $66,$00,$66,$66,$66,$66,$3E,$00,
  $0C,$18,$3C,$66,$7E,$60,$3C,$00,
  $18,$24,$3C,$06,$3E,$66,$3E,$00,
  $66,$00,$3C,$06,$3E,$66,$3E,$00,
  $30,$18,$3C,$06,$3E,$66,$3E,$00,
  $18,$24,$3C,$06,$3E,$66,$3E,$00,
  $00,$00,$3C,$60,$60,$3C,$18,$30,
  $18,$24,$3C,$66,$7E,$60,$3C,$00,
  $66,$00,$3C,$66,$7E,$60,$3C,$00,
  $30,$18,$3C,$66,$7E,$60,$3C,$00,
  $66,$00,$38,$18,$18,$18,$3C,$00,
  $18,$24,$38,$18,$18,$18,$3C,$00,
  $30,$18,$38,$18,$18,$18,$3C,$00,
  $66,$00,$3C,$66,$7E,$66,$66,$00,
  $3C,$24,$3C,$66,$7E,$66,$66,$00,
  $0C,$18,$7E,$60,$7C,$60,$7E,$00,
  $00,$00,$76,$1B,$7F,$D8,$77,$00,
  $3F,$6C,$CC,$FE,$CC,$CC,$CF,$00,
  $18,$24,$3C,$66,$66,$66,$3C,$00,
  $66,$00,$3C,$66,$66,$66,$3C,$00,
  $30,$18,$3C,$66,$66,$66,$3C,$00,
  $18,$24,$66,$66,$66,$66,$3E,$00,
  $30,$18,$66,$66,$66,$66,$3E,$00,
  $66,$00,$66,$66,$66,$3E,$06,$3C,
  $66,$00,$3C,$66,$66,$66,$3C,$00,
  $66,$00,$66,$66,$66,$66,$3C,$00,
  $18,$18,$3C,$60,$60,$3C,$18,$18,
  $38,$6C,$60,$F0,$60,$66,$FC,$00,
  $66,$66,$3C,$7E,$18,$7E,$18,$00,
  $3C,$66,$66,$6C,$66,$66,$6C,$60,
  $0E,$1B,$18,$7E,$18,$18,$D8,$70,
  $0C,$18,$3C,$06,$3E,$66,$3E,$00,
  $0C,$18,$38,$18,$18,$18,$3C,$00,
  $0C,$18,$3C,$66,$66,$66,$3C,$00,
  $0C,$18,$66,$66,$66,$66,$3E,$00,
  $76,$DC,$7C,$66,$66,$66,$66,$00,
  $76,$DC,$66,$76,$7E,$6E,$66,$00,
  $3C,$06,$3E,$66,$3E,$00,$7E,$00,
  $3C,$66,$66,$66,$3C,$00,$7E,$00,
  $18,$00,$18,$30,$60,$66,$3C,$00,
  $00,$00,$7E,$60,$60,$00,$00,$00,
  $00,$00,$7E,$06,$06,$00,$00,$00,
  $61,$63,$66,$6E,$36,$66,$CC,$8F,
  $61,$63,$66,$6D,$36,$6B,$DF,$83,
  $18,$00,$18,$18,$3C,$3C,$18,$00,
  $00,$33,$66,$CC,$66,$33,$00,$00,
  $00,$CC,$66,$33,$66,$CC,$00,$00,
  $76,$DC,$3C,$06,$3E,$66,$3E,$00,
  $76,$DC,$3C,$66,$66,$66,$3C,$00,
  $3D,$66,$6E,$7E,$76,$66,$BC,$00,
  $00,$02,$3C,$6E,$7E,$76,$3C,$40,
  $00,$00,$6C,$D6,$DE,$D0,$6E,$00,
  $3F,$6C,$CC,$CF,$CC,$6C,$3F,$00,
  $30,$18,$3C,$66,$7E,$66,$66,$00,
  $76,$DC,$3C,$66,$7E,$66,$66,$00,
  $76,$DC,$3C,$66,$66,$66,$3C,$00,
  $66,$00,$00,$00,$00,$00,$00,$00,
  $0C,$18,$00,$00,$00,$00,$00,$00,
  $18,$18,$7E,$18,$18,$18,$18,$00,
  $3F,$7B,$7B,$3B,$0B,$0B,$0B,$00,
  $3C,$42,$9D,$A1,$9D,$42,$3C,$00,
  $3C,$42,$B9,$A5,$B9,$55,$3C,$00,
  $FE,$2B,$2A,$28,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $3C,$60,$3C,$66,$3C,$06,$3C,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$66,$66,$66,$7C,$60,$C0,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $18,$18,$7E,$18,$18,$00,$7E,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $00,$18,$00,$7E,$00,$18,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $3C,$66,$3C,$00,$00,$00,$00,$00,
  $00,$00,$18,$3C,$3C,$18,$00,$00,
  $00,$00,$00,$18,$18,$00,$00,$00,
  $0F,$0C,$0C,$0C,$EC,$78,$38,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,
  $78,$0C,$30,$7C,$00,$00,$00,$00,
  $78,$18,$0C,$78,$00,$00,$00,$00,
  $7E,$00,$00,$00,$00,$00,$00,$00);
 Fnt16Dat : Array[0..4095] Of Byte = (
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $18,$18,$3C,$3C,$7E,$7E,$18,$18,$18,$18,$18,$18,$18,$18,$00,$00,
  $18,$18,$18,$18,$18,$18,$18,$18,$7E,$7E,$3C,$3C,$18,$18,$00,$00,
  $08,$08,$0C,$0C,$FE,$FE,$FE,$FE,$0C,$0C,$08,$08,$00,$00,$00,$00,
  $10,$10,$30,$30,$7F,$7F,$7F,$7F,$30,$30,$10,$10,$00,$00,$00,$00,
  $FC,$FC,$84,$84,$B4,$B4,$94,$94,$B4,$B4,$84,$84,$FC,$FC,$00,$00,
  $00,$00,$7C,$7C,$44,$44,$5F,$5F,$51,$51,$71,$71,$11,$11,$1F,$1F,
  $FC,$FC,$A4,$B4,$94,$9C,$8C,$8C,$9C,$9C,$84,$84,$FC,$FC,$00,$00,
  $03,$03,$06,$06,$0C,$0C,$98,$98,$D8,$D8,$70,$70,$20,$20,$00,$00,
  $3C,$7E,$52,$D3,$91,$91,$9D,$9D,$81,$C3,$42,$66,$3C,$3C,$00,$00,
  $10,$10,$38,$38,$38,$38,$38,$38,$7C,$7C,$00,$00,$10,$10,$00,$00,
  $0C,$0C,$0E,$0E,$0B,$0B,$08,$08,$38,$38,$78,$78,$30,$30,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $18,$18,$3C,$3C,$3C,$3C,$18,$18,$18,$18,$00,$00,$18,$18,$00,$00,
  $66,$66,$66,$66,$24,$24,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $6C,$6C,$6C,$6C,$FE,$FE,$6C,$6C,$FE,$FE,$6C,$6C,$6C,$6C,$00,$00,
  $10,$10,$7C,$7C,$C4,$CC,$78,$7C,$16,$1E,$F8,$F8,$10,$10,$00,$00,
  $C2,$C2,$C6,$C6,$0C,$0C,$18,$18,$30,$30,$66,$66,$C6,$C6,$00,$00,
  $38,$38,$6C,$6C,$38,$3C,$76,$76,$DC,$DC,$CC,$DC,$76,$76,$00,$00,
  $18,$18,$18,$18,$30,$30,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $0C,$0C,$18,$18,$30,$30,$30,$30,$30,$30,$18,$18,$0C,$0C,$00,$00,
  $30,$30,$18,$18,$0C,$0C,$0C,$0C,$0C,$0C,$18,$18,$30,$30,$00,$00,
  $00,$00,$66,$66,$3C,$3C,$FF,$FF,$3C,$3C,$66,$66,$00,$00,$00,$00,
  $00,$00,$18,$18,$18,$18,$7E,$7E,$18,$18,$18,$18,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$18,$18,$18,$18,$30,$30,
  $00,$00,$00,$00,$00,$00,$7E,$7E,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$18,$18,$18,$18,$00,$00,
  $03,$03,$06,$06,$0C,$0C,$18,$18,$30,$30,$60,$60,$C0,$C0,$00,$00,
  $3C,$3C,$66,$66,$6E,$6E,$7E,$7E,$76,$76,$66,$66,$3C,$3C,$00,$00,
  $18,$18,$38,$38,$18,$18,$18,$18,$18,$18,$18,$18,$7E,$7E,$00,$00,
  $3C,$3C,$66,$66,$06,$06,$0C,$0C,$38,$38,$60,$60,$7E,$7E,$00,$00,
  $3C,$3C,$66,$66,$06,$06,$1C,$1C,$06,$06,$66,$66,$3C,$3C,$00,$00,
  $0C,$0C,$1C,$1C,$3C,$3C,$6C,$6C,$7E,$7E,$0C,$0C,$0C,$0C,$00,$00,
  $7E,$7E,$60,$60,$7C,$7C,$06,$06,$06,$06,$66,$66,$3C,$3C,$00,$00,
  $1C,$1C,$30,$30,$60,$60,$7C,$7C,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $7E,$7E,$06,$06,$0C,$0C,$18,$18,$30,$30,$30,$30,$30,$30,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$3C,$3C,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$3E,$3E,$06,$06,$0C,$0C,$38,$38,$00,$00,
  $00,$00,$18,$18,$18,$18,$00,$00,$18,$18,$18,$18,$00,$00,$00,$00,
  $00,$00,$18,$18,$18,$18,$00,$00,$18,$18,$18,$18,$30,$30,$00,$00,
  $0C,$0C,$18,$18,$30,$30,$60,$60,$30,$30,$18,$18,$0C,$0C,$00,$00,
  $00,$00,$00,$00,$7E,$7E,$00,$00,$7E,$7E,$00,$00,$00,$00,$00,$00,
  $60,$60,$30,$30,$18,$18,$0C,$0C,$18,$18,$30,$30,$60,$60,$00,$00,
  $3C,$3C,$66,$66,$06,$06,$0C,$0C,$18,$18,$00,$00,$18,$18,$00,$00,
  $7C,$7C,$C6,$C6,$DE,$DE,$DE,$DE,$DC,$DC,$C0,$C0,$7C,$7C,$00,$00,
  $18,$18,$3C,$3C,$66,$66,$66,$66,$7E,$7E,$66,$66,$66,$66,$00,$00,
  $7C,$7C,$66,$66,$66,$66,$7C,$7C,$66,$66,$66,$66,$7C,$7C,$00,$00,
  $3C,$3C,$66,$66,$60,$60,$60,$60,$60,$60,$66,$66,$3C,$3C,$00,$00,
  $78,$78,$6C,$6C,$66,$66,$66,$66,$66,$66,$6C,$6C,$78,$78,$00,$00,
  $7E,$7E,$60,$60,$60,$60,$7C,$7C,$60,$60,$60,$60,$7E,$7E,$00,$00,
  $7E,$7E,$60,$60,$60,$60,$7C,$7C,$60,$60,$60,$60,$60,$60,$00,$00,
  $3C,$3C,$66,$66,$60,$60,$6E,$6E,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $66,$66,$66,$66,$66,$66,$7E,$7E,$66,$66,$66,$66,$66,$66,$00,$00,
  $3C,$3C,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $1E,$1E,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$6C,$6C,$38,$38,$00,$00,
  $66,$66,$6C,$6C,$78,$78,$70,$70,$78,$78,$6C,$6C,$66,$66,$00,$00,
  $60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$60,$7E,$7E,$00,$00,
  $C6,$C6,$EE,$EE,$FE,$FE,$D6,$D6,$C6,$C6,$C6,$C6,$C6,$C6,$00,$00,
  $66,$66,$76,$76,$7E,$7E,$7E,$7E,$6E,$6E,$66,$66,$66,$66,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $7C,$7C,$66,$66,$66,$66,$7C,$7C,$60,$60,$60,$60,$60,$60,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$66,$66,$6E,$6E,$6C,$7C,$36,$36,$00,$00,
  $7C,$7C,$66,$66,$66,$66,$7C,$7C,$78,$78,$6C,$6C,$66,$66,$00,$00,
  $3C,$3C,$66,$66,$60,$60,$3C,$3C,$06,$06,$66,$66,$3C,$3C,$00,$00,
  $7E,$7E,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$00,$00,
  $66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $66,$66,$66,$66,$66,$66,$66,$66,$66,$66,$3C,$3C,$18,$18,$00,$00,
  $C6,$C6,$C6,$C6,$C6,$C6,$D6,$D6,$FE,$FE,$EE,$EE,$C6,$C6,$00,$00,
  $66,$66,$66,$66,$3C,$3C,$18,$18,$3C,$3C,$66,$66,$66,$66,$00,$00,
  $66,$66,$66,$66,$66,$66,$3C,$3C,$18,$18,$18,$18,$18,$18,$00,$00,
  $7E,$7E,$06,$06,$0C,$0C,$18,$18,$30,$30,$60,$60,$7E,$7E,$00,$00,
  $3C,$3C,$30,$30,$30,$30,$30,$30,$30,$30,$30,$30,$3C,$3C,$00,$00,
  $C0,$C0,$60,$60,$30,$30,$18,$18,$0C,$0C,$06,$06,$03,$03,$00,$00,
  $3C,$3C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$3C,$3C,$00,$00,
  $10,$10,$38,$38,$6C,$6C,$C6,$C6,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,$FF,
  $30,$30,$18,$18,$08,$08,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $60,$60,$60,$60,$7C,$7C,$66,$66,$66,$66,$66,$66,$7C,$7C,$00,$00,
  $00,$00,$00,$00,$3C,$3C,$60,$60,$60,$60,$60,$60,$3C,$3C,$00,$00,
  $06,$06,$06,$06,$3E,$3E,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $00,$00,$00,$00,$3C,$3C,$66,$66,$7E,$7E,$60,$60,$3C,$3C,$00,$00,
  $1C,$1C,$30,$30,$30,$30,$7C,$7C,$30,$30,$30,$30,$30,$30,$00,$00,
  $00,$00,$00,$00,$3E,$3E,$66,$66,$66,$66,$3E,$3E,$06,$06,$3C,$3C,
  $60,$60,$60,$60,$7C,$7C,$66,$66,$66,$66,$66,$66,$66,$66,$00,$00,
  $18,$18,$00,$00,$38,$38,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $0C,$0C,$00,$00,$1C,$1C,$0C,$0C,$0C,$0C,$0C,$0C,$6C,$6C,$38,$38,
  $60,$60,$60,$60,$66,$66,$6C,$6C,$78,$78,$6C,$6C,$66,$66,$00,$00,
  $38,$38,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $00,$00,$00,$00,$6C,$6C,$FE,$FE,$D6,$D6,$D6,$D6,$C6,$C6,$00,$00,
  $00,$00,$00,$00,$7C,$7C,$66,$66,$66,$66,$66,$66,$66,$66,$00,$00,
  $00,$00,$00,$00,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $00,$00,$00,$00,$7C,$7C,$66,$66,$66,$66,$7C,$7C,$60,$60,$60,$60,
  $00,$00,$00,$00,$3E,$3E,$66,$66,$66,$66,$3E,$3E,$06,$06,$06,$06,
  $00,$00,$00,$00,$7C,$7C,$66,$66,$60,$60,$60,$60,$60,$60,$00,$00,
  $00,$00,$00,$00,$3E,$3E,$60,$60,$3C,$3C,$06,$06,$7C,$7C,$00,$00,
  $30,$30,$30,$30,$7C,$7C,$30,$30,$30,$30,$30,$30,$1C,$1C,$00,$00,
  $00,$00,$00,$00,$66,$66,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $00,$00,$00,$00,$66,$66,$66,$66,$66,$66,$3C,$3C,$18,$18,$00,$00,
  $00,$00,$00,$00,$C6,$C6,$D6,$D6,$D6,$D6,$FE,$FE,$6C,$6C,$00,$00,
  $00,$00,$00,$00,$66,$66,$3C,$3C,$18,$18,$3C,$3C,$66,$66,$00,$00,
  $00,$00,$00,$00,$66,$66,$66,$66,$66,$66,$3E,$3E,$06,$06,$3C,$3C,
  $00,$00,$00,$00,$7E,$7E,$0C,$0C,$18,$18,$30,$30,$7E,$7E,$00,$00,
  $0E,$0E,$18,$18,$18,$18,$70,$70,$18,$18,$18,$18,$0E,$0E,$00,$00,
  $18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,
  $70,$70,$18,$18,$18,$18,$0E,$0E,$18,$18,$18,$18,$70,$70,$00,$00,
  $76,$76,$DC,$DC,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $10,$10,$38,$38,$6C,$6C,$C6,$C6,$C6,$C6,$FE,$FE,$00,$00,$00,$00,
  $3C,$3C,$66,$66,$60,$60,$60,$60,$66,$66,$3C,$3C,$0C,$0C,$18,$18,
  $66,$66,$00,$00,$66,$66,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $0C,$0C,$18,$18,$3C,$3C,$66,$66,$7E,$7E,$60,$60,$3C,$3C,$00,$00,
  $18,$3C,$24,$24,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $66,$66,$00,$00,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $30,$30,$18,$18,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $18,$3C,$24,$24,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $00,$00,$00,$00,$3C,$3C,$60,$60,$60,$60,$3C,$3C,$18,$18,$30,$30,
  $18,$3C,$24,$24,$3C,$3C,$66,$66,$7E,$7E,$60,$60,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$3C,$3C,$66,$66,$7E,$7E,$60,$60,$3C,$3C,$00,$00,
  $30,$30,$18,$18,$3C,$3C,$66,$66,$7E,$7E,$60,$60,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$38,$38,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $18,$3C,$24,$2C,$38,$38,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $30,$30,$18,$18,$38,$38,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$3C,$3C,$66,$66,$7E,$7E,$66,$66,$66,$66,$00,$00,
  $3C,$3C,$24,$24,$3C,$3C,$66,$66,$7E,$7E,$66,$66,$66,$66,$00,$00,
  $0C,$0C,$18,$18,$7E,$7E,$60,$60,$7C,$7C,$60,$60,$7E,$7E,$00,$00,
  $00,$00,$00,$00,$76,$7E,$1B,$1B,$7F,$7F,$D8,$DC,$77,$77,$00,$00,
  $3F,$3F,$6C,$6C,$CC,$CC,$FE,$FE,$CC,$CC,$CC,$CC,$CF,$CF,$00,$00,
  $18,$3C,$24,$24,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $30,$30,$18,$18,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $18,$3C,$24,$24,$66,$66,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $30,$30,$18,$3C,$66,$66,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $66,$66,$00,$00,$66,$66,$66,$66,$66,$66,$3E,$3E,$06,$06,$3C,$3C,
  $66,$66,$00,$00,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$66,$66,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $18,$18,$18,$18,$3C,$3C,$60,$60,$60,$60,$3C,$3C,$18,$18,$18,$18,
  $38,$38,$6C,$6C,$60,$60,$F0,$F0,$60,$60,$66,$66,$FC,$FC,$00,$00,
  $66,$66,$66,$66,$3C,$3C,$7E,$7E,$18,$18,$7E,$7E,$18,$18,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$6C,$6C,$66,$66,$66,$66,$6C,$6C,$60,$60,
  $0E,$0E,$1B,$1B,$18,$18,$7E,$7E,$18,$18,$18,$18,$D8,$D8,$70,$70,
  $0C,$0C,$18,$18,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $0C,$0C,$18,$18,$38,$38,$18,$18,$18,$18,$18,$18,$3C,$3C,$00,$00,
  $0C,$0C,$18,$18,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $0C,$0C,$18,$3C,$66,$66,$66,$66,$66,$66,$66,$66,$3E,$3E,$00,$00,
  $76,$76,$DC,$DC,$7C,$7C,$66,$66,$66,$66,$66,$66,$66,$66,$00,$00,
  $76,$76,$DC,$FC,$66,$66,$76,$76,$7E,$7E,$6E,$6E,$66,$66,$00,$00,
  $3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,$7E,$7E,$00,$00,
  $3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,$7E,$7E,$00,$00,
  $18,$18,$00,$00,$18,$18,$30,$30,$60,$60,$66,$66,$3C,$3C,$00,$00,
  $00,$00,$00,$00,$7E,$7E,$60,$60,$60,$60,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$7E,$7E,$06,$06,$06,$06,$00,$00,$00,$00,$00,$00,
  $61,$61,$63,$63,$66,$66,$6E,$7E,$36,$36,$66,$66,$CC,$CC,$8F,$8F,
  $61,$61,$63,$63,$66,$67,$6D,$7F,$36,$3E,$6B,$7B,$DF,$DF,$83,$83,
  $18,$18,$00,$00,$18,$18,$18,$18,$3C,$3C,$3C,$3C,$18,$18,$00,$00,
  $00,$00,$33,$33,$66,$66,$CC,$CC,$66,$66,$33,$33,$00,$00,$00,$00,
  $00,$00,$CC,$CC,$66,$66,$33,$33,$66,$66,$CC,$CC,$00,$00,$00,$00,
  $76,$76,$DC,$FC,$3C,$3C,$06,$06,$3E,$3E,$66,$66,$3E,$3E,$00,$00,
  $76,$76,$DC,$FC,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $3D,$3F,$66,$66,$6E,$6E,$7E,$7E,$76,$76,$66,$E6,$BC,$BC,$00,$00,
  $00,$00,$02,$06,$3C,$3C,$6E,$6E,$7E,$7E,$76,$76,$3C,$7C,$40,$40,
  $00,$00,$00,$00,$6C,$7C,$D6,$D6,$DE,$DE,$D0,$F8,$6E,$6E,$00,$00,
  $3F,$3F,$6C,$6C,$CC,$CC,$CF,$CF,$CC,$CC,$6C,$6C,$3F,$3F,$00,$00,
  $30,$30,$18,$18,$3C,$3C,$66,$66,$7E,$7E,$66,$66,$66,$66,$00,$00,
  $76,$76,$DC,$FC,$3C,$3C,$66,$66,$7E,$7E,$66,$66,$66,$66,$00,$00,
  $76,$76,$DC,$FC,$3C,$3C,$66,$66,$66,$66,$66,$66,$3C,$3C,$00,$00,
  $66,$66,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $0C,$0C,$18,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $18,$18,$18,$18,$7E,$7E,$18,$18,$18,$18,$18,$18,$18,$18,$00,$00,
  $3F,$3F,$7B,$7B,$7B,$7B,$3B,$3B,$0B,$0B,$0B,$0B,$0B,$0B,$00,$00,
  $3C,$7E,$42,$C7,$9D,$BD,$A1,$B1,$9D,$DF,$42,$66,$3C,$3C,$00,$00,
  $3C,$7E,$42,$E3,$B9,$BD,$A5,$AD,$B9,$FD,$55,$75,$3C,$3C,$00,$00,
  $FE,$FE,$2B,$2B,$2A,$2A,$28,$28,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $3C,$3C,$60,$60,$3C,$3C,$66,$66,$3C,$3C,$06,$06,$3C,$3C,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$66,$66,$66,$66,$66,$66,$7C,$7C,$60,$60,$C0,$C0,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $18,$18,$18,$18,$7E,$7E,$18,$18,$18,$18,$00,$00,$7E,$7E,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$18,$18,$00,$00,$7E,$7E,$00,$00,$18,$18,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $3C,$3C,$66,$66,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $00,$00,$00,$00,$18,$18,$3C,$3C,$3C,$3C,$18,$18,$00,$00,$00,$00,
  $00,$00,$00,$00,$00,$00,$18,$18,$18,$18,$00,$00,$00,$00,$00,$00,
  $0F,$0F,$0C,$0C,$0C,$0C,$0C,$0C,$EC,$EC,$78,$78,$38,$38,$00,$00,
  $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,
  $78,$78,$0C,$1C,$30,$30,$7C,$7C,$00,$00,$00,$00,$00,$00,$00,$00,
  $78,$78,$18,$18,$0C,$0C,$78,$78,$00,$00,$00,$00,$00,$00,$00,$00,
  $7E,$7E,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);

{ ==================================================================== }
{ Memoire de l'Atari ST                                                 }
{ ==================================================================== }
{ Carte de la memoire (24 bits d'adresse) :
    000000 - RamSize-1   memoire vive (512 Ko a 4 Mo) ; les 2 premiers
                          Ko ne sont accessibles qu'en mode superviseur
    RamSize - 3FFFFF      rien (lecture : 0)
    400000 - F9FFFF       erreur de bus
    FA0000 - FBFFFF       cartouche (lecture : FFh)
    FC0000 - FEFFFF       ROM : le TOS de remplacement d'ATARIST (192 Ko)
    FF8000 - FFFFFF       registres du materiel (Shifter, DMA, YM2149,
                          MFP 68901, ACIA 6850) ; une adresse sans
                          circuit donne une erreur de bus (c'est ainsi
                          que les programmes reconnaissent un ST) }

Const
  RomBase = $FC0000;
  RomSize = $30000;
  FLT_BUS = 2;
  FLT_ADR = 3;

Var
  Ram : PBytes;
  Rom : PBytes;
  RamSize : LongInt;
  { processeur }
  R : Array[0..15] Of LongInt;          { D0-D7, A0-A7 (A7 = pile active) }
  PC, OpPC, Op : LongInt;
  FC, FV, FZ, FN, FX : LongInt;         { indicateurs (0 ou 1) }
  SrT, SrS, SrIpl : LongInt;
  OSP : LongInt;                        { autre pile : USP en superviseur, SSP en utilisateur }
  Cyc : LongInt;                        { cycles de 8 MHz depuis le debut de la ligne }
  Fault, FaultAdr, FaultWr : LongInt;
  CpuStop, CpuHalt : Boolean;
  CpuMsg : String;
  EaK, EaA : LongInt;                   { adresse effective : genre (0 Dn, 1 An, 2 memoire, 3 immediat) }
  IrqLvl : LongInt;                     { niveau de la demande d'interruption la plus haute }
  HblPend, VblPend : Boolean;
  HostOp : LongInt;                     { appel de l'hote demande (code F000h-FFFh en ROM), -1 sinon }
  InstrCount : LongInt;

{ ---------------------------------------------------------- materiel }

Var
  MemCfg : LongInt;
  VBaseHi, VBaseMid : LongInt;          { FF8201, FF8203 }
  SyncMode : LongInt;                   { FF820A }
  ShiftRes : LongInt;                   { FF8260 : 0 basse, 1 moyenne, 2 haute }
  Pal : Array[0..15] Of LongInt;        { FF8240 : 0000 0RRR 0GGG 0BBB }
  PalDirty : Boolean;
  PsgSel : LongInt;
  PsgReg : Array[0..15] Of LongInt;
  PsgWrites : LongInt;                  { compteur des ecritures (le son suit) }
  MfpR : Array[0..23] Of LongInt;       { registres du MFP 68901 }
  MfpCnt : Array[0..3] Of LongInt;      { compteurs des minuteries A, B, C, D }
  MfpPre : Array[0..3] Of LongInt;      { reste du prediviseur (horloges du MFP) }
  MfpAcc : LongInt;                     { horloges du MFP en 1/10000 }
  AciaCtl, AciaStat, AciaRx : LongInt;
  MidiCtl : LongInt;
  IkQ : Array[0..1023] Of Byte;         { octets envoyes par le clavier IKBD vers l'ACIA }
  IkQh, IkQt : LongInt;
  IkDelay : LongInt;                    { lignes avant l'octet suivant }
  DmaMode, DmaSect, FdcSel : LongInt;
  LineNo : LongInt;                     { ligne video courante }
  LinesPerFrame, CycPerLine, FirstLine : LongInt;

Procedure IkbdCmd(B : LongInt); Forward;
Procedure MfpUpdateIrq; Forward;
Function VideoCounter : LongInt; Forward;

Function Sx8(V : LongInt) : LongInt;
Begin
  V := V And $FF;
  If V >= $80 Then V := V - $100;
  Sx8 := V;
End;

Function Sx16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  Sx16 := V;
End;

{ ---- YM2149 : ecriture d'un registre, notee avec la ligne video pour
  que le synthetiseur de l'hote la place au bon moment dans la trame
  (sons numeriques joues par les minuteries du MFP) ---- }

Const
  PsgLogMax = 8192;

Var
  PsgLog : Array[0..PsgLogMax - 1] Of LongInt;   { ligne shl 16 + registre shl 8 + valeur }
  PsgLogN : LongInt;

Procedure PsgSet(N, V : LongInt);
Begin
  N := N And 15; V := V And $FF;
  PsgReg[N] := V;
  Inc(PsgWrites);
  If PsgLogN < PsgLogMax Then
  Begin
    PsgLog[PsgLogN] := (LineNo Shl 16) Or (N Shl 8) Or V;
    Inc(PsgLogN);
  End;
End;

{ ---- acces "systeme" : sans cycle ni erreur (TOS de l'hote) ---- }

Function SRB(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  If A < RamSize Then SRB := Ram^[A]
  Else If (A >= RomBase) And (A < RomBase + RomSize) Then SRB := Rom^[A - RomBase]
  Else SRB := 0;
End;

Function SRW(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFE;
  If A < RamSize - 1 Then SRW := (LongInt(Ram^[A]) Shl 8) Or Ram^[A + 1]
  Else SRW := (SRB(A) Shl 8) Or SRB(A + 1);
End;

Function SRL(A : LongInt) : LongInt;
Begin
  SRL := (SRW(A) Shl 16) Or SRW(A + 2);
End;

Function SRWs(A : LongInt) : LongInt;
Begin
  SRWs := Sx16(SRW(A));
End;

Procedure SWB(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  If A < RamSize Then Ram^[A] := V And $FF;
End;

Procedure SWW(A, V : LongInt);
Begin
  A := A And $FFFFFE;
  If A < RamSize - 1 Then
  Begin
    Ram^[A] := (V Shr 8) And $FF;
    Ram^[A + 1] := V And $FF;
  End;
End;

Procedure SWL(A, V : LongInt);
Begin
  SWW(A, (V Shr 16) And $FFFF);
  SWW(A + 2, V And $FFFF);
End;

{ chaine C (ASCIIZ) en memoire du ST }
Function SGetZ(A : LongInt; Max : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If Max > 255 Then Max := 255;
  If A <> 0 Then
  Begin
    C := SRB(A);
    While (C <> 0) And (Length(S) < Max) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := SRB(A);
    End;
  End;
  SGetZ := S;
End;

Procedure SPutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do SWB(A + K - 1, Ord(S[K]));
  SWB(A + Length(S), 0);
End;

{ ---- erreurs ---- }

Procedure BusErr(A, Wr : LongInt);
Begin
  If Fault = 0 Then
  Begin
    Fault := FLT_BUS; FaultAdr := A; FaultWr := Wr;
  End;
End;

Procedure AdrErr(A, Wr : LongInt);
Begin
  If Fault = 0 Then
  Begin
    Fault := FLT_ADR; FaultAdr := A; FaultWr := Wr;
  End;
End;

{ ---- registres du materiel (octets) ---- }

Function IoRB(A : LongInt) : LongInt;
Var V, N : LongInt;
Begin
  V := 0;
  If (A >= $FF8000) And (A < $FF8002) Then
  Begin
    If A = $FF8001 Then V := MemCfg Else V := $FF;
  End
  Else If (A >= $FF8200) And (A < $FF8280) Then
  Begin
    Case A Of
      $FF8201 : V := VBaseHi;
      $FF8203 : V := VBaseMid;
      $FF8205 : V := (VideoCounter Shr 16) And $FF;
      $FF8207 : V := (VideoCounter Shr 8) And $FF;
      $FF8209 : V := VideoCounter And $FF;
      $FF820A : V := SyncMode Or $FC;
      $FF8260 : V := ShiftRes Or $FC;
    Else
      If (A >= $FF8240) And (A < $FF8260) Then
      Begin
        N := (A - $FF8240) Shr 1;
        If (A And 1) = 0 Then V := (Pal[N] Shr 8) And 7 Else V := Pal[N] And $77;
      End
      Else If (A And 1) = 0 Then V := $FF
      Else V := 0;
    End;
  End
  Else If (A >= $FF8600) And (A < $FF8610) Then
  Begin
    Case A Of
      $FF8604 : V := 0;
      $FF8605 : V := 0;
      $FF8606 : V := 0;
      $FF8607 : V := 1;                 { DMA : pas d'erreur }
    Else
      V := 0;
    End;
  End
  Else If (A >= $FF8800) And (A < $FF8900) Then
  Begin
    If (A And 2) = 0 Then V := PsgReg[PsgSel And 15] Else V := $FF;
    If (PsgSel And 15) = 14 Then V := V Or $07;
    If (PsgSel And 15) = 15 Then V := $FF;
  End
  Else If (A >= $FFFA00) And (A < $FFFA40) Then
  Begin
    If (A And 1) = 0 Then V := $FF
    Else
    Begin
      N := (A - $FFFA01) Shr 1;
      If N <= 23 Then
      Begin
        Case N Of
          0 : V := (MfpR[0] And $6F) Or $10;  { GPIP : ACIA (bit 4) au repos, moniteur couleur (bit 7) }
          15 : V := MfpCnt[0] And $FF;
          16 : V := MfpCnt[1] And $FF;
          17 : V := MfpCnt[2] And $FF;
          18 : V := MfpCnt[3] And $FF;
          21, 22 : V := $80;
        Else
          V := MfpR[N];
        End;
        If N = 0 Then
        Begin
          If ShiftRes <> 2 Then V := V Or $80;
          If (AciaStat And $80) <> 0 Then V := V And $EF;
        End;
      End;
    End;
  End
  Else If (A >= $FFFC00) And (A < $FFFC08) Then
  Begin
    Case A Of
      $FFFC00 : V := AciaStat;
      $FFFC02 :
        Begin
          V := AciaRx;
          AciaStat := AciaStat And Not $81;
          If IkDelay < 1 Then IkDelay := 1;
          MfpUpdateIrq;
        End;
      $FFFC04 : V := 2;
      $FFFC06 : V := 0;
    Else
      V := $FF;
    End;
  End
  Else
  Begin
    BusErr(A, 0);
    V := $FF;
  End;
  IoRB := V;
End;

Procedure MfpWrite(N, V : LongInt); Forward;

Procedure IoWB(A, V : LongInt);
Var N : LongInt;
Begin
  V := V And $FF;
  If (A >= $FF8000) And (A < $FF8002) Then
  Begin
    If A = $FF8001 Then MemCfg := V;
  End
  Else If (A >= $FF8200) And (A < $FF8280) Then
  Begin
    Case A Of
      $FF8201 : VBaseHi := V And $3F;
      $FF8203 : VBaseMid := V;
      $FF820A : SyncMode := V And 3;
      $FF8260 : Begin ShiftRes := V And 3; If ShiftRes = 3 Then ShiftRes := 2; PalDirty := True; End;
    Else
      If (A >= $FF8240) And (A < $FF8260) Then
      Begin
        N := (A - $FF8240) Shr 1;
        If (A And 1) = 0 Then Pal[N] := (Pal[N] And $77) Or ((V And 7) Shl 8)
        Else Pal[N] := (Pal[N] And $700) Or (V And $77);
        PalDirty := True;
      End;
    End;
  End
  Else If (A >= $FF8600) And (A < $FF8610) Then
  Begin
    Case A Of
      $FF8606 : DmaMode := (DmaMode And $FF) Or (V Shl 8);
      $FF8607 : DmaMode := (DmaMode And $FF00) Or V;
    End;
  End
  Else If (A >= $FF8800) And (A < $FF8900) Then
  Begin
    If (A And 2) = 0 Then PsgSel := V
    Else If (PsgSel And $F0) = 0 Then
    Begin
      PsgSet(PsgSel And 15, V);
    End;
  End
  Else If (A >= $FFFA00) And (A < $FFFA40) Then
  Begin
    If (A And 1) <> 0 Then
    Begin
      N := (A - $FFFA01) Shr 1;
      If N <= 23 Then MfpWrite(N, V);
    End;
  End
  Else If (A >= $FFFC00) And (A < $FFFC08) Then
  Begin
    Case A Of
      $FFFC00 :
        Begin
          AciaCtl := V;
          If (V And 3) = 3 Then AciaStat := 2;
          MfpUpdateIrq;
        End;
      $FFFC02 : IkbdCmd(V);
      $FFFC04 : MidiCtl := V;
    End;
  End
  Else BusErr(A, 1);
End;

{ ---- acces du processeur ---- }

Function SlowRB(A : LongInt) : LongInt;
Begin
  If A < $400000 Then SlowRB := 0
  Else If (A >= RomBase) And (A < RomBase + RomSize) Then SlowRB := Rom^[A - RomBase]
  Else If (A >= $FA0000) And (A < RomBase) Then SlowRB := $FF
  Else If A >= $FF8000 Then SlowRB := IoRB(A)
  Else
  Begin
    BusErr(A, 0);
    SlowRB := $FF;
  End;
End;

Function MRB(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If A < RamSize Then
  Begin
    If (A < $800) And (SrS = 0) Then BusErr(A, 0);
    MRB := Ram^[A];
  End
  Else MRB := SlowRB(A);
End;

Function MRW(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If (A And 1) <> 0 Then
  Begin
    AdrErr(A, 0);
    MRW := 0;
  End
  Else If A < RamSize Then
  Begin
    If (A < $800) And (SrS = 0) Then BusErr(A, 0);
    MRW := (LongInt(Ram^[A]) Shl 8) Or Ram^[A + 1];
  End
  Else If (A >= RomBase) And (A < RomBase + RomSize) Then
    MRW := (LongInt(Rom^[A - RomBase]) Shl 8) Or Rom^[A - RomBase + 1]
  Else If (A >= $FF8240) And (A < $FF8260) Then MRW := Pal[(A - $FF8240) Shr 1] And $777
  Else MRW := (SlowRB(A) Shl 8) Or SlowRB(A + 1);
End;

Function MRL(A : LongInt) : LongInt;
Var H : LongInt;
Begin
  A := A And $FFFFFF;
  If (A < RamSize - 3) And ((A And 1) = 0) And ((A >= $800) Or (SrS <> 0)) Then
  Begin
    Inc(Cyc, 8);
    MRL := (LongInt(Ram^[A]) Shl 24) Or (LongInt(Ram^[A + 1]) Shl 16) Or (LongInt(Ram^[A + 2]) Shl 8) Or Ram^[A + 3];
  End
  Else
  Begin
    H := MRW(A);
    MRL := (H Shl 16) Or MRW(A + 2);
  End;
End;

Procedure MWB(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If Fault <> 0 Then Exit;
  If A < RamSize Then
  Begin
    If (A < $800) And (SrS = 0) Then BusErr(A, 1)
    Else Ram^[A] := V And $FF;
  End
  Else If A >= $FF8000 Then IoWB(A, V)
  Else If A >= $400000 Then BusErr(A, 1);
End;

Procedure MWW(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If Fault <> 0 Then Exit;
  If (A And 1) <> 0 Then AdrErr(A, 1)
  Else If A < RamSize Then
  Begin
    If (A < $800) And (SrS = 0) Then BusErr(A, 1)
    Else
    Begin
      Ram^[A] := (V Shr 8) And $FF;
      Ram^[A + 1] := V And $FF;
    End;
  End
  Else If A >= $FF8000 Then
  Begin
    If (A >= $FF8240) And (A < $FF8260) Then
    Begin
      Pal[(A - $FF8240) Shr 1] := V And $777;
      PalDirty := True;
    End
    Else
    Begin
      IoWB(A, V Shr 8);
      IoWB(A + 1, V);
    End;
  End
  Else If A >= $400000 Then BusErr(A, 1);
End;

Procedure MWL(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  If (A < RamSize - 3) And ((A And 1) = 0) And ((A >= $800) Or (SrS <> 0)) And (Fault = 0) Then
  Begin
    Inc(Cyc, 8);
    Ram^[A] := (V Shr 24) And $FF;
    Ram^[A + 1] := (V Shr 16) And $FF;
    Ram^[A + 2] := (V Shr 8) And $FF;
    Ram^[A + 3] := V And $FF;
  End
  Else
  Begin
    MWW(A, (V Shr 16) And $FFFF);
    MWW(A + 2, V And $FFFF);
  End;
End;

{ ==================================================================== }
{ Processeur Motorola 68000                                             }
{ ==================================================================== }
{ Interpretation instruction par instruction ; une table de 65536
  procedures (une par code d'operation) est construite au demarrage :
  chaque procedure lit les champs de Op. Les cas illegaux (modes
  d'adressage interdits, codes libres) vont a l'exception "instruction
  illegale". Une erreur de bus ou d'adresse pendant une instruction
  positionne Fault ; l'instruction se termine sans ecrire, puis
  l'exception (groupe 0, cadre de 14 octets) est prise. }

Type
  TOpProc = Procedure;
  TOpTab = Array[0..65535] Of TOpProc;
  POpTab = ^TOpTab;

Var
  OpTab : POpTab;

Const
  ShTab : Array[0..4] Of LongInt = (0, 24, 16, 0, 0);
  MskTab : Array[0..4] Of LongInt = (0, $FF, $FFFF, 0, -1);

Function GetSR : LongInt;
Begin
  GetSR := (SrT Shl 15) Or (SrS Shl 13) Or (SrIpl Shl 8) Or (FX Shl 4) Or (FN Shl 3) Or (FZ Shl 2) Or (FV Shl 1) Or FC;
End;

Procedure SetCCR(V : LongInt);
Begin
  FX := (V Shr 4) And 1; FN := (V Shr 3) And 1; FZ := (V Shr 2) And 1;
  FV := (V Shr 1) And 1; FC := V And 1;
End;

Procedure SetSR(V : LongInt);
Var S, T : LongInt;
Begin
  SetCCR(V);
  SrT := (V Shr 15) And 1;
  SrIpl := (V Shr 8) And 7;
  S := (V Shr 13) And 1;
  If S <> SrS Then
  Begin
    T := R[15]; R[15] := OSP; OSP := T;
    SrS := S;
  End;
End;

Function GetUSP : LongInt;
Begin
  If SrS <> 0 Then GetUSP := OSP Else GetUSP := R[15];
End;

Function GetSSP : LongInt;
Begin
  If SrS <> 0 Then GetSSP := R[15] Else GetSSP := OSP;
End;

Procedure SetUSP(V : LongInt);
Begin
  If SrS <> 0 Then OSP := V Else R[15] := V;
End;

Procedure SetSSP(V : LongInt);
Begin
  If SrS <> 0 Then R[15] := V Else OSP := V;
End;

Function Fetch16 : LongInt;
Begin
  Fetch16 := MRW(PC);
  PC := PC + 2;
End;

Function Fetch32 : LongInt;
Var H : LongInt;
Begin
  H := MRW(PC);
  Fetch32 := (H Shl 16) Or MRW(PC + 2);
  PC := PC + 4;
End;

Procedure Push32(V : LongInt);
Begin
  R[15] := R[15] - 4;
  MWL(R[15], V);
End;

Procedure Push16(V : LongInt);
Begin
  R[15] := R[15] - 2;
  MWW(R[15], V);
End;

Function Pop32 : LongInt;
Begin
  Pop32 := MRL(R[15]);
  R[15] := R[15] + 4;
End;

Function Pop16 : LongInt;
Begin
  Pop16 := MRW(R[15]);
  R[15] := R[15] + 2;
End;

{ ---- exceptions ---- }

Procedure CpuError(S : String);
Begin
  If Not CpuHalt Then CpuMsg := S;
  CpuHalt := True;
End;

Procedure Exception(Vec, RetPC : LongInt);
Var Old, T : LongInt;
Begin
  Old := GetSR;
  If SrS = 0 Then
  Begin
    T := R[15]; R[15] := OSP; OSP := T;
    SrS := 1;
  End;
  SrT := 0;
  Push32(RetPC);
  Push16(Old);
  PC := MRL(Vec * 4);
  Inc(Cyc, 26);
  If Fault <> 0 Then
  Begin
    CpuError('Double erreur de bus (exception ' + IStr(Vec) + ')');
    Fault := 0;
  End;
  CpuStop := False;
End;

{ groupe 0 : erreur de bus ou d'adresse }
Procedure FaultException;
Var Old, T, Vec, Adr, Wr : LongInt;
Begin
  Vec := Fault; Adr := FaultAdr; Wr := FaultWr;
  Fault := 0;
  Old := GetSR;
  If SrS = 0 Then
  Begin
    T := R[15]; R[15] := OSP; OSP := T;
    SrS := 1;
  End;
  SrT := 0;
  Push32(OpPC + 2);
  Push16(Old);
  Push16(Op);
  Push32(Adr);
  If Wr <> 0 Then Push16($05) Else Push16($15);
  PC := MRL(Vec * 4);
  Inc(Cyc, 50);
  If Fault <> 0 Then
  Begin
    CpuError('Double erreur de bus a $' + HexL(Adr) + ' (PC $' + HexL(OpPC) + ')');
    Fault := 0;
  End;
End;

Procedure Illegal;
Begin
  PC := OpPC;
  If (Op And $F000) = $A000 Then Exception(10, OpPC)
  Else If (Op And $F000) = $F000 Then Exception(11, OpPC)
  Else Exception(4, OpPC);
End;

Procedure Privilege;
Begin
  Exception(8, OpPC);
End;

{ ---- adresses effectives ---- }

Function IndexEA(Base : LongInt) : LongInt;
Var E, X : LongInt;
Begin
  E := Fetch16;
  X := R[(E Shr 12) And 15];
  If (E And $800) = 0 Then X := Sx16(X);
  IndexEA := Base + Sx8(E) + X;
  Inc(Cyc, 2);
End;

Procedure CalcEA(M, Rg, Sz : LongInt);
Var B : LongInt;
Begin
  Case M Of
    0 : Begin EaK := 0; EaA := Rg; End;
    1 : Begin EaK := 1; EaA := Rg; End;
    2 : Begin EaK := 2; EaA := R[8 + Rg]; End;
    3 : Begin
          EaK := 2; EaA := R[8 + Rg];
          If (Rg = 7) And (Sz = 1) Then R[15] := R[15] + 2 Else R[8 + Rg] := R[8 + Rg] + Sz;
        End;
    4 : Begin
          EaK := 2;
          If (Rg = 7) And (Sz = 1) Then R[15] := R[15] - 2 Else R[8 + Rg] := R[8 + Rg] - Sz;
          EaA := R[8 + Rg];
          Inc(Cyc, 2);
        End;
    5 : Begin EaK := 2; EaA := R[8 + Rg] + Sx16(Fetch16); End;
    6 : Begin EaK := 2; EaA := IndexEA(R[8 + Rg]); End;
  Else
    EaK := 2;
    Case Rg Of
      0 : EaA := Sx16(Fetch16);
      1 : EaA := Fetch32;
      2 : Begin B := PC; EaA := B + Sx16(Fetch16); End;
      3 : Begin B := PC; EaA := IndexEA(B); End;
    Else
      EaK := 3;
      If Sz = 4 Then EaA := Fetch32
      Else If Sz = 2 Then EaA := Fetch16
      Else EaA := Fetch16 And $FF;
    End;
  End;
End;

Function LoadEA(Sz : LongInt) : LongInt;
Begin
  Case EaK Of
    0 : If Sz = 4 Then LoadEA := R[EaA] Else LoadEA := R[EaA] And MskTab[Sz];
    1 : If Sz = 4 Then LoadEA := R[8 + EaA] Else LoadEA := R[8 + EaA] And MskTab[Sz];
    2 : If Sz = 1 Then LoadEA := MRB(EaA) Else If Sz = 2 Then LoadEA := MRW(EaA) Else LoadEA := MRL(EaA);
  Else
    LoadEA := EaA;
  End;
End;

Procedure StoreEA(Sz, V : LongInt);
Begin
  Case EaK Of
    0 : If Sz = 4 Then R[EaA] := V
        Else If Sz = 2 Then R[EaA] := (R[EaA] And LongInt($FFFF0000)) Or (V And $FFFF)
        Else R[EaA] := (R[EaA] And LongInt($FFFFFF00)) Or (V And $FF);
    1 : R[8 + EaA] := V;
    2 : If Sz = 1 Then MWB(EaA, V) Else If Sz = 2 Then MWW(EaA, V) Else MWL(EaA, V);
  End;
End;

Function ReadEA(M, Rg, Sz : LongInt) : LongInt;
Begin
  CalcEA(M, Rg, Sz);
  ReadEA := LoadEA(Sz);
End;

Procedure SetDn(N, Sz, V : LongInt);
Begin
  If Sz = 4 Then R[N] := V
  Else If Sz = 2 Then R[N] := (R[N] And LongInt($FFFF0000)) Or (V And $FFFF)
  Else R[N] := (R[N] And LongInt($FFFFFF00)) Or (V And $FF);
End;

{ ---- unite arithmetique ---- }

Procedure FlagsLogic(V, Sz : LongInt);
Var T : LongInt;
Begin
  T := V Shl ShTab[Sz];
  FN := (T Shr 31) And 1;
  If T = 0 Then FZ := 1 Else FZ := 0;
  FV := 0; FC := 0;
End;

Function DoAdd(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := ShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := A + B;
  FC := (((A And B) Or ((Not X) And (A Or B))) Shr 31) And 1;
  FV := (((A Xor X) And (B Xor X)) Shr 31) And 1;
  FN := (X Shr 31) And 1;
  If X = 0 Then FZ := 1 Else FZ := 0;
  FX := FC;
  DoAdd := X Shr Sh;
End;

Function DoSub(S, D, Sz : LongInt) : LongInt;       { D - S }
Var Sh, A, B, X : LongInt;
Begin
  Sh := ShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A;
  FC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  FV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  FN := (X Shr 31) And 1;
  If X = 0 Then FZ := 1 Else FZ := 0;
  FX := FC;
  DoSub := X Shr Sh;
End;

Procedure DoCmp(S, D, Sz : LongInt);
Var Sh, A, B, X : LongInt;
Begin
  Sh := ShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A;
  FC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  FV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  FN := (X Shr 31) And 1;
  If X = 0 Then FZ := 1 Else FZ := 0;
End;

Function DoAddX(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := ShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := A + B + (FX Shl Sh);
  FC := (((A And B) Or ((Not X) And (A Or B))) Shr 31) And 1;
  FV := (((A Xor X) And (B Xor X)) Shr 31) And 1;
  FN := (X Shr 31) And 1;
  If X <> 0 Then FZ := 0;
  FX := FC;
  DoAddX := X Shr Sh;
End;

Function DoSubX(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := ShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A - (FX Shl Sh);
  FC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  FV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  FN := (X Shr 31) And 1;
  If X <> 0 Then FZ := 0;
  FX := FC;
  DoSubX := X Shr Sh;
End;

Function CondOk(C : LongInt) : Boolean;
Begin
  Case C Of
    0 : CondOk := True;
    1 : CondOk := False;
    2 : CondOk := (FC = 0) And (FZ = 0);
    3 : CondOk := (FC <> 0) Or (FZ <> 0);
    4 : CondOk := FC = 0;
    5 : CondOk := FC <> 0;
    6 : CondOk := FZ = 0;
    7 : CondOk := FZ <> 0;
    8 : CondOk := FV = 0;
    9 : CondOk := FV <> 0;
    10 : CondOk := FN = 0;
    11 : CondOk := FN <> 0;
    12 : CondOk := FN = FV;
    13 : CondOk := FN <> FV;
    14 : CondOk := (FZ = 0) And (FN = FV);
  Else
    CondOk := (FZ <> 0) Or (FN <> FV);
  End;
End;

{ ---- champs du code d'operation ---- }

Function OpSz : LongInt;          { bits 7-6 : 00 octet, 01 mot, 10 long }
Begin
  Case (Op Shr 6) And 3 Of
    0 : OpSz := 1;
    1 : OpSz := 2;
  Else
    OpSz := 4;
  End;
End;

{ ==================================================================== }
{ Instructions                                                          }
{ ==================================================================== }

Procedure IIllegal;
Begin
  Illegal;
End;

{ ORI, ANDI, SUBI, ADDI, EORI, CMPI }
Procedure IImm;
Var Sz, S, D, V, K : LongInt;
Begin
  Sz := OpSz;
  If Sz = 4 Then S := Fetch32 Else If Sz = 2 Then S := Fetch16 Else S := Fetch16 And $FF;
  CalcEA((Op Shr 3) And 7, Op And 7, Sz);
  D := LoadEA(Sz);
  K := (Op Shr 9) And 7;
  Case K Of
    0 : Begin V := D Or S; FlagsLogic(V, Sz); StoreEA(Sz, V); End;
    1 : Begin V := D And S; FlagsLogic(V, Sz); StoreEA(Sz, V); End;
    2 : StoreEA(Sz, DoSub(S, D, Sz));
    3 : StoreEA(Sz, DoAdd(S, D, Sz));
    5 : Begin V := D Xor S; FlagsLogic(V, Sz); StoreEA(Sz, V); End;
    6 : DoCmp(S, D, Sz);
  End;
  If (Sz = 4) And (EaK = 0) Then Inc(Cyc, 4);
End;

{ ORI/ANDI/EORI vers CCR et SR }
Procedure IImmSR;
Var V, K : LongInt;
Begin
  V := Fetch16;
  K := (Op Shr 9) And 7;
  If (Op And $40) <> 0 Then
  Begin
    If SrS = 0 Then
    Begin
      Privilege;
      Exit;
    End;
    Case K Of
      0 : SetSR(GetSR Or V);
      1 : SetSR(GetSR And V);
      5 : SetSR(GetSR Xor V);
    End;
  End
  Else
    Case K Of
      0 : SetCCR(GetSR Or (V And $1F));
      1 : SetCCR(GetSR And (V Or $FF00));
      5 : SetCCR(GetSR Xor (V And $1F));
    End;
  Inc(Cyc, 12);
End;

{ BTST/BCHG/BCLR/BSET : bit dans Dn (dynamique) ou immediat }
Procedure IBit;
Var B, M, V, Kind : LongInt;
Begin
  If (Op And $100) <> 0 Then B := R[(Op Shr 9) And 7] Else B := Fetch16;
  Kind := (Op Shr 6) And 3;
  If ((Op Shr 3) And 7) = 0 Then
  Begin
    B := B And 31;
    M := LongInt(1) Shl B;
    V := R[Op And 7];
    If (V And M) = 0 Then FZ := 1 Else FZ := 0;
    Case Kind Of
      1 : R[Op And 7] := V Xor M;
      2 : R[Op And 7] := V And Not M;
      3 : R[Op And 7] := V Or M;
    End;
    Inc(Cyc, 2);
  End
  Else
  Begin
    B := B And 7;
    M := 1 Shl B;
    CalcEA((Op Shr 3) And 7, Op And 7, 1);
    V := LoadEA(1);
    If (V And M) = 0 Then FZ := 1 Else FZ := 0;
    Case Kind Of
      1 : StoreEA(1, V Xor M);
      2 : StoreEA(1, V And Not M);
      3 : StoreEA(1, V Or M);
    End;
  End;
End;

Procedure IMovep;
Var A, Dn, V : LongInt;
Begin
  A := R[8 + (Op And 7)] + Sx16(Fetch16);
  Dn := (Op Shr 9) And 7;
  Case (Op Shr 6) And 3 Of
    0 : R[Dn] := (R[Dn] And LongInt($FFFF0000)) Or (MRB(A) Shl 8) Or MRB(A + 2);
    1 : R[Dn] := (MRB(A) Shl 24) Or (MRB(A + 2) Shl 16) Or (MRB(A + 4) Shl 8) Or MRB(A + 6);
    2 : Begin
          V := R[Dn];
          MWB(A, V Shr 8); MWB(A + 2, V);
        End;
    3 : Begin
          V := R[Dn];
          MWB(A, V Shr 24); MWB(A + 2, V Shr 16); MWB(A + 4, V Shr 8); MWB(A + 6, V);
        End;
  End;
End;

{ MOVE.B/.W/.L }
Procedure IMove;
Var Sz, V : LongInt;
Begin
  Case (Op Shr 12) And 3 Of
    1 : Sz := 1;
    3 : Sz := 2;
  Else
    Sz := 4;
  End;
  V := ReadEA((Op Shr 3) And 7, Op And 7, Sz);
  CalcEA((Op Shr 6) And 7, (Op Shr 9) And 7, Sz);
  StoreEA(Sz, V);
  FlagsLogic(V, Sz);
End;

Procedure IMovea;
Var V : LongInt;
Begin
  If (Op And $1000) <> 0 Then V := Sx16(ReadEA((Op Shr 3) And 7, Op And 7, 2))
  Else V := ReadEA((Op Shr 3) And 7, Op And 7, 4);
  R[8 + ((Op Shr 9) And 7)] := V;
End;

{ NEGX, CLR, NEG, NOT }
Procedure IUnary;
Var Sz, V : LongInt;
Begin
  Sz := OpSz;
  CalcEA((Op Shr 3) And 7, Op And 7, Sz);
  Case (Op Shr 9) And 7 Of
    0 : Begin V := LoadEA(Sz); StoreEA(Sz, DoSubX(V, 0, Sz)); End;
    1 : Begin
          If EaK = 2 Then V := LoadEA(Sz);
          StoreEA(Sz, 0);
          FN := 0; FZ := 1; FV := 0; FC := 0;
        End;
    2 : Begin V := LoadEA(Sz); StoreEA(Sz, DoSub(V, 0, Sz)); End;
    3 : Begin V := Not LoadEA(Sz); FlagsLogic(V, Sz); StoreEA(Sz, V); End;
  End;
  If (Sz = 4) And (EaK = 0) Then Inc(Cyc, 2);
End;

Procedure IMoveFromSR;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 2);
  If EaK = 2 Then MRW(EaA);
  StoreEA(2, GetSR);
End;

Procedure IMoveToCCR;
Begin
  SetCCR(ReadEA((Op Shr 3) And 7, Op And 7, 2));
  Inc(Cyc, 8);
End;

Procedure IMoveToSR;
Var V : LongInt;
Begin
  If SrS = 0 Then
  Begin
    Privilege;
    Exit;
  End;
  V := ReadEA((Op Shr 3) And 7, Op And 7, 2);
  SetSR(V);
  Inc(Cyc, 8);
End;

Procedure INbcd;
Var D, Res, Vv : LongInt;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 1);
  D := LoadEA(1);
  Res := ($9A - D - FX) And $FF;
  If Res <> $9A Then
  Begin
    Vv := Not Res;
    If (Res And $0F) = $0A Then Res := (Res And $F0) + $10;
    Res := Res And $FF;
    FV := ((Vv And Res) Shr 7) And 1;
    StoreEA(1, Res);
    If Res <> 0 Then FZ := 0;
    FC := 1; FX := 1;
  End
  Else
  Begin
    FV := 0; FC := 0; FX := 0;
  End;
  FN := (Res Shr 7) And 1;
End;

Procedure ISwap;
Var V, N : LongInt;
Begin
  N := Op And 7;
  V := R[N];
  V := ((V Shr 16) And $FFFF) Or (V Shl 16);
  R[N] := V;
  FlagsLogic(V, 4);
End;

Procedure IPea;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 4);
  Push32(EaA);
End;

Procedure IExt;
Var N, V : LongInt;
Begin
  N := Op And 7;
  If (Op And $40) = 0 Then
  Begin
    V := Sx8(R[N]) And $FFFF;
    R[N] := (R[N] And LongInt($FFFF0000)) Or V;
    FlagsLogic(V, 2);
  End
  Else
  Begin
    V := Sx16(R[N]);
    R[N] := V;
    FlagsLogic(V, 4);
  End;
End;

Procedure IMovemToMem;
Var Mask, Sz, M, Rg, A, I : LongInt;
Begin
  Mask := Fetch16;
  If (Op And $40) <> 0 Then Sz := 4 Else Sz := 2;
  M := (Op Shr 3) And 7; Rg := Op And 7;
  If M = 4 Then
  Begin
    A := R[8 + Rg];
    For I := 0 To 15 Do
      If (Mask And (1 Shl I)) <> 0 Then
      Begin
        A := A - Sz;
        If Sz = 4 Then MWL(A, R[15 - I]) Else MWW(A, R[15 - I]);
      End;
    R[8 + Rg] := A;
  End
  Else
  Begin
    CalcEA(M, Rg, Sz);
    A := EaA;
    For I := 0 To 15 Do
      If (Mask And (1 Shl I)) <> 0 Then
      Begin
        If Sz = 4 Then MWL(A, R[I]) Else MWW(A, R[I]);
        A := A + Sz;
      End;
  End;
End;

Procedure IMovemToReg;
Var Mask, Sz, M, Rg, A, I : LongInt;
Begin
  Mask := Fetch16;
  If (Op And $40) <> 0 Then Sz := 4 Else Sz := 2;
  M := (Op Shr 3) And 7; Rg := Op And 7;
  If M = 3 Then A := R[8 + Rg]
  Else
  Begin
    CalcEA(M, Rg, Sz);
    A := EaA;
  End;
  For I := 0 To 15 Do
    If (Mask And (1 Shl I)) <> 0 Then
    Begin
      If Sz = 4 Then R[I] := MRL(A) Else R[I] := Sx16(MRW(A));
      A := A + Sz;
    End;
  If M = 3 Then R[8 + Rg] := A;
End;

Procedure ITst;
Var Sz : LongInt;
Begin
  Sz := OpSz;
  FlagsLogic(ReadEA((Op Shr 3) And 7, Op And 7, Sz), Sz);
End;

Procedure ITas;
Var V : LongInt;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 1);
  V := LoadEA(1);
  FlagsLogic(V, 1);
  StoreEA(1, V Or $80);
End;


Procedure ITrap;
Begin
  Exception(32 + (Op And 15), PC);
End;

Procedure ILink;
Var Rg, D : LongInt;
Begin
  Rg := Op And 7;
  D := Sx16(Fetch16);
  Push32(R[8 + Rg]);
  R[8 + Rg] := R[15];
  R[15] := R[15] + D;
End;

Procedure IUnlk;
Var Rg : LongInt;
Begin
  Rg := Op And 7;
  R[15] := R[8 + Rg];
  R[8 + Rg] := Pop32;
End;

Procedure IMoveUsp;
Begin
  If SrS = 0 Then
  Begin
    Privilege;
    Exit;
  End;
  If (Op And 8) = 0 Then OSP := R[8 + (Op And 7)]
  Else R[8 + (Op And 7)] := OSP;
End;

Procedure IMisc4E7;
Var V, N : LongInt;
Begin
  Case Op And 7 Of
    0 : If SrS = 0 Then Privilege Else Inc(Cyc, 128);   { RESET }
    1 : ;                                               { NOP }
    2 : Begin                                           { STOP }
          If SrS = 0 Then Privilege
          Else
          Begin
            V := Fetch16;
            SetSR(V);
            CpuStop := True;
          End;
        End;
    3 : Begin                                           { RTE }
          If SrS = 0 Then Privilege
          Else
          Begin
            V := Pop16;
            N := Pop32;
            PC := N;
            SetSR(V);
          End;
        End;
    5 : PC := Pop32;                                    { RTS }
    6 : If FV <> 0 Then Exception(7, PC);               { TRAPV }
    7 : Begin                                           { RTR }
          V := Pop16;
          SetCCR(V);
          PC := Pop32;
        End;
  Else
    Illegal;
  End;
End;

Procedure IJsr;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 4);
  Push32(PC);
  PC := EaA;
End;

Procedure IJmp;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 4);
  PC := EaA;
End;

Procedure IChk;
Var B, V : LongInt;
Begin
  B := Sx16(ReadEA((Op Shr 3) And 7, Op And 7, 2));
  V := Sx16(R[(Op Shr 9) And 7]);
  If V < 0 Then
  Begin
    FN := 1;
    Exception(6, PC);
  End
  Else If V > B Then
  Begin
    FN := 0;
    Exception(6, PC);
  End;
  Inc(Cyc, 6);
End;

Procedure ILea;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 4);
  R[8 + ((Op Shr 9) And 7)] := EaA;
End;

{ ADDQ, SUBQ }
Procedure IAddq;
Var Sz, K, V : LongInt;
Begin
  K := (Op Shr 9) And 7;
  If K = 0 Then K := 8;
  Sz := OpSz;
  If ((Op Shr 3) And 7) = 1 Then
  Begin
    If (Op And $100) <> 0 Then R[8 + (Op And 7)] := R[8 + (Op And 7)] - K
    Else R[8 + (Op And 7)] := R[8 + (Op And 7)] + K;
    Inc(Cyc, 4);
    Exit;
  End;
  CalcEA((Op Shr 3) And 7, Op And 7, Sz);
  V := LoadEA(Sz);
  If (Op And $100) <> 0 Then StoreEA(Sz, DoSub(K, V, Sz)) Else StoreEA(Sz, DoAdd(K, V, Sz));
  If (Sz = 4) And (EaK = 0) Then Inc(Cyc, 4);
End;

Procedure IScc;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 1);
  If EaK = 2 Then MRB(EaA);
  If CondOk((Op Shr 8) And 15) Then StoreEA(1, $FF) Else StoreEA(1, 0);
End;

Procedure IDbcc;
Var D, N, V : LongInt;
Begin
  D := Sx16(Fetch16);
  If Not CondOk((Op Shr 8) And 15) Then
  Begin
    N := Op And 7;
    V := (R[N] - 1) And $FFFF;
    R[N] := (R[N] And LongInt($FFFF0000)) Or V;
    If V <> $FFFF Then
    Begin
      PC := OpPC + 2 + D;
      Inc(Cyc, 2);
    End;
  End;
End;

Procedure IBcc;
Var D, C : LongInt;
Begin
  D := Op And $FF;
  If D = 0 Then D := Sx16(Fetch16) Else D := Sx8(D);
  C := (Op Shr 8) And 15;
  If C = 1 Then
  Begin
    Push32(PC);
    PC := OpPC + 2 + D;
  End
  Else If CondOk(C) Then
  Begin
    PC := OpPC + 2 + D;
    Inc(Cyc, 2);
  End;
End;

Procedure IMoveq;
Var V : LongInt;
Begin
  V := Sx8(Op);
  R[(Op Shr 9) And 7] := V;
  FlagsLogic(V, 4);
End;

{ OR, AND, EOR (Dn <op> <ea>) }
Procedure ILogic;
Var Sz, S, D, V, K : LongInt;
Begin
  Sz := OpSz;
  K := (Op Shr 12) And 15;
  CalcEA((Op Shr 3) And 7, Op And 7, Sz);
  If ((Op And $100) <> 0) Or (K = $B) Then
  Begin
    S := R[(Op Shr 9) And 7];
    D := LoadEA(Sz);
    Case K Of
      8 : V := D Or S;
      $C : V := D And S;
    Else
      V := D Xor S;
    End;
    FlagsLogic(V, Sz);
    StoreEA(Sz, V);
  End
  Else
  Begin
    S := LoadEA(Sz);
    D := R[(Op Shr 9) And 7];
    If K = 8 Then V := D Or S Else V := D And S;
    FlagsLogic(V, Sz);
    SetDn((Op Shr 9) And 7, Sz, V);
    If Sz = 4 Then Inc(Cyc, 2);
  End;
End;

{ ADD, SUB (forme <ea>,Dn ou Dn,<ea>) }
Procedure IAddSub;
Var Sz, S, D, N : LongInt; IsSub : Boolean;
Begin
  Sz := OpSz;
  IsSub := ((Op Shr 12) And 15) = 9;
  N := (Op Shr 9) And 7;
  CalcEA((Op Shr 3) And 7, Op And 7, Sz);
  If (Op And $100) <> 0 Then
  Begin
    S := R[N];
    D := LoadEA(Sz);
    If IsSub Then StoreEA(Sz, DoSub(S, D, Sz)) Else StoreEA(Sz, DoAdd(S, D, Sz));
  End
  Else
  Begin
    S := LoadEA(Sz);
    D := R[N];
    If IsSub Then SetDn(N, Sz, DoSub(S, D, Sz)) Else SetDn(N, Sz, DoAdd(S, D, Sz));
    If Sz = 4 Then Inc(Cyc, 2);
  End;
End;

Procedure IAddaSuba;
Var S, N : LongInt;
Begin
  If (Op And $100) <> 0 Then S := ReadEA((Op Shr 3) And 7, Op And 7, 4)
  Else S := Sx16(ReadEA((Op Shr 3) And 7, Op And 7, 2));
  N := 8 + ((Op Shr 9) And 7);
  If ((Op Shr 12) And 15) = 9 Then R[N] := R[N] - S Else R[N] := R[N] + S;
  Inc(Cyc, 4);
End;

Procedure IAddxSubx;
Var Sz, S, D, Rx, Ry, A : LongInt;
Begin
  Sz := OpSz;
  Rx := Op And 7; Ry := (Op Shr 9) And 7;
  If (Op And 8) = 0 Then
  Begin
    S := R[Rx]; D := R[Ry];
    If ((Op Shr 12) And 15) = 9 Then SetDn(Ry, Sz, DoSubX(S, D, Sz)) Else SetDn(Ry, Sz, DoAddX(S, D, Sz));
  End
  Else
  Begin
    CalcEA(4, Rx, Sz); S := LoadEA(Sz);
    CalcEA(4, Ry, Sz); D := LoadEA(Sz);
    A := EaA;
    If ((Op Shr 12) And 15) = 9 Then StoreEA(Sz, DoSubX(S, D, Sz)) Else StoreEA(Sz, DoAddX(S, D, Sz));
  End;
End;

Procedure ICmp;
Var Sz, S : LongInt;
Begin
  Sz := OpSz;
  S := ReadEA((Op Shr 3) And 7, Op And 7, Sz);
  DoCmp(S, R[(Op Shr 9) And 7], Sz);
End;

Procedure ICmpa;
Var S : LongInt;
Begin
  If (Op And $100) <> 0 Then S := ReadEA((Op Shr 3) And 7, Op And 7, 4)
  Else S := Sx16(ReadEA((Op Shr 3) And 7, Op And 7, 2));
  DoCmp(S, R[8 + ((Op Shr 9) And 7)], 4);
  Inc(Cyc, 2);
End;

Procedure ICmpm;
Var Sz, S, D : LongInt;
Begin
  Sz := OpSz;
  S := ReadEA(3, Op And 7, Sz);
  D := ReadEA(3, (Op Shr 9) And 7, Sz);
  DoCmp(S, D, Sz);
End;

Procedure IMul;
Var S, D, V : LongInt;
Begin
  S := ReadEA((Op Shr 3) And 7, Op And 7, 2);
  D := R[(Op Shr 9) And 7];
  If (Op And $100) = 0 Then V := (D And $FFFF) * (S And $FFFF)
  Else V := Sx16(D) * Sx16(S);
  R[(Op Shr 9) And 7] := V;
  FlagsLogic(V, 4);
  Inc(Cyc, 50);
End;

Procedure IDiv;
Var S, D, Q, Rm, N : LongInt; Dd, Qq : Int64;
Begin
  S := ReadEA((Op Shr 3) And 7, Op And 7, 2);
  N := (Op Shr 9) And 7;
  D := R[N];
  If (S And $FFFF) = 0 Then
  Begin
    FC := 0;
    Exception(5, PC);
    Exit;
  End;
  If (Op And $100) = 0 Then
  Begin
    S := S And $FFFF;
    If D >= 0 Then
    Begin
      Q := D Div S; Rm := D Mod S;
    End
    Else
    Begin
      Dd := D And $7FFFFFFF;
      Dd := Dd + 2147483647; Dd := Dd + 1;
      Qq := Dd Div S;
      If Qq > $FFFF Then Q := $10000 Else Q := Qq;
      Rm := Dd - Qq * S;
    End;
    If (Q > $FFFF) Or (Q < 0) Then
    Begin
      FV := 1; FC := 0; FN := 1;
    End
    Else
    Begin
      R[N] := (Rm Shl 16) Or Q;
      FN := (Q Shr 15) And 1;
      If Q = 0 Then FZ := 1 Else FZ := 0;
      FV := 0; FC := 0;
    End;
    Inc(Cyc, 136);
  End
  Else
  Begin
    S := Sx16(S);
    If (D = LongInt($80000000)) And (S = -1) Then
    Begin
      FV := 1; FC := 0; FN := 1;
    End
    Else
    Begin
      Q := D Div S; Rm := D Mod S;
      If (Q > 32767) Or (Q < -32768) Then
      Begin
        FV := 1; FC := 0; FN := 1;
      End
      Else
      Begin
        R[N] := ((Rm And $FFFF) Shl 16) Or (Q And $FFFF);
        FN := (Q Shr 15) And 1;
        If Q = 0 Then FZ := 1 Else FZ := 0;
        FV := 0; FC := 0;
      End;
    End;
    Inc(Cyc, 154);
  End;
End;

{ ABCD, SBCD }
Procedure IBcd;
Var S, D, Res, Vv, Rx, Ry : LongInt; Mem : Boolean;
Begin
  Rx := Op And 7; Ry := (Op Shr 9) And 7;
  Mem := (Op And 8) <> 0;
  If Mem Then
  Begin
    CalcEA(4, Rx, 1); S := LoadEA(1);
    CalcEA(4, Ry, 1); D := LoadEA(1);
  End
  Else
  Begin
    S := R[Rx] And $FF; D := R[Ry] And $FF;
  End;
  If ((Op Shr 12) And 15) = $C Then
  Begin
    Res := (S And $0F) + (D And $0F) + FX;
    Vv := Not Res;
    If Res > 9 Then Res := Res + 6;
    Res := Res + (S And $F0) + (D And $F0);
    If Res > $99 Then FC := 1 Else FC := 0;
    If FC <> 0 Then Res := Res - $A0;
    FV := ((Vv And Res) Shr 7) And 1;
  End
  Else
  Begin
    Res := (D And $0F) - (S And $0F) - FX;
    Vv := Not Res;
    If (Res > 9) Or (Res < 0) Then Res := Res - 6;
    Res := Res + (D And $F0) - (S And $F0);
    If (Res > $99) Or (Res < 0) Then FC := 1 Else FC := 0;
    If FC <> 0 Then Res := Res + $A0;
    FV := ((Vv And Res) Shr 7) And 1;
  End;
  FX := FC;
  Res := Res And $FF;
  FN := (Res Shr 7) And 1;
  If Res <> 0 Then FZ := 0;
  If Mem Then StoreEA(1, Res) Else SetDn(Ry, 1, Res);
End;

Procedure IExg;
Var Rx, Ry, T : LongInt;
Begin
  Rx := (Op Shr 9) And 7; Ry := Op And 7;
  Case (Op Shr 3) And $1F Of
    8 : Begin T := R[Rx]; R[Rx] := R[Ry]; R[Ry] := T; End;
    9 : Begin T := R[8 + Rx]; R[8 + Rx] := R[8 + Ry]; R[8 + Ry] := T; End;
  Else
    T := R[Rx]; R[Rx] := R[8 + Ry]; R[8 + Ry] := T;
  End;
  Inc(Cyc, 2);
End;

{ decalages et rotations ; Kind : 0 AS, 1 LS, 2 ROX, 3 RO }
Function Shift(Kind : LongInt; Left : Boolean; V, Cnt, Sz : LongInt) : LongInt;
Var Sh, X, I, Msb, Cy : LongInt;
Begin
  Sh := ShTab[Sz];
  X := V Shl Sh;
  FV := 0;
  If Cnt = 0 Then
  Begin
    If Kind = 2 Then FC := FX Else FC := 0;
  End
  Else
  Begin
    Inc(Cyc, 2 * Cnt);
    For I := 1 To Cnt Do
    Begin
      If Left Then
      Begin
        Cy := (X Shr 31) And 1;
        Case Kind Of
          0 : Begin
                X := X Shl 1;
                If ((X Shr 31) And 1) <> Cy Then FV := 1;
              End;
          1 : X := X Shl 1;
          2 : Begin X := (X Shl 1) Or (FX Shl Sh); FX := Cy; End;
        Else
          X := (X Shl 1) Or (Cy Shl Sh);
        End;
      End
      Else
      Begin
        Cy := (X Shr Sh) And 1;
        Case Kind Of
          0 : Begin
                Msb := X And LongInt($80000000);
                X := ((X Shr 1) Or Msb) And (MskTab[Sz] Shl Sh);
              End;
          1 : X := (X Shr 1) And (MskTab[Sz] Shl Sh);
          2 : Begin X := ((X Shr 1) Or (FX Shl 31)) And (MskTab[Sz] Shl Sh); FX := Cy; End;
        Else
          X := ((X Shr 1) Or (Cy Shl 31)) And (MskTab[Sz] Shl Sh);
        End;
      End;
      FC := Cy;
    End;
    If Kind < 2 Then FX := FC;
    If Kind = 2 Then FC := FX;
  End;
  FN := (X Shr 31) And 1;
  If X = 0 Then FZ := 1 Else FZ := 0;
  Shift := X Shr Sh;
End;

Procedure IShiftReg;
Var Sz, Cnt, N : LongInt;
Begin
  Sz := OpSz;
  If (Op And $20) <> 0 Then Cnt := R[(Op Shr 9) And 7] And 63
  Else
  Begin
    Cnt := (Op Shr 9) And 7;
    If Cnt = 0 Then Cnt := 8;
  End;
  N := Op And 7;
  SetDn(N, Sz, Shift((Op Shr 3) And 3, (Op And $100) <> 0, R[N] And MskTab[Sz], Cnt, Sz));
  Inc(Cyc, 2);
  If Sz = 4 Then Inc(Cyc, 2);
End;

Procedure IShiftMem;
Var V : LongInt;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 2);
  V := LoadEA(2);
  StoreEA(2, Shift((Op Shr 9) And 3, (Op And $100) <> 0, V, 1, 2));
End;

Procedure ILineA;
Begin
  Exception(10, OpPC);
End;

Procedure ILineF;
Begin
  If (OpPC >= RomBase) And (OpPC < RomBase + RomSize) Then HostOp := Op And $FFF
  Else Exception(11, OpPC);
End;

{ ==================================================================== }
{ Construction de la table de decodage                                  }
{ ==================================================================== }

Function EaOk(M, Rg : LongInt) : Boolean;
Begin
  EaOk := (M < 7) Or (Rg <= 4);
End;

Function EaData(M, Rg : LongInt) : Boolean;
Begin
  EaData := EaOk(M, Rg) And (M <> 1);
End;

Function EaAlt(M, Rg : LongInt) : Boolean;
Begin
  EaAlt := (M < 7) Or (Rg <= 1);
End;

Function EaDataAlt(M, Rg : LongInt) : Boolean;
Begin
  EaDataAlt := (M <> 1) And EaAlt(M, Rg);
End;

Function EaMemAlt(M, Rg : LongInt) : Boolean;
Begin
  EaMemAlt := (M >= 2) And EaAlt(M, Rg);
End;

Function EaCtrl(M, Rg : LongInt) : Boolean;
Begin
  EaCtrl := (M = 2) Or (M = 5) Or (M = 6) Or ((M = 7) And (Rg <= 3));
End;

Procedure Decode(O : LongInt; Var P : TOpProc);
Var M, Rg, Sz, Hi, Dn, Sm, K : LongInt;
Begin
  P := IIllegal;
  M := (O Shr 3) And 7; Rg := O And 7; Sm := (O Shr 6) And 3; Dn := (O Shr 9) And 7;
  Hi := (O Shr 12) And 15;
  Case Hi Of
    0 :
      Begin
        If ((O And $100) <> 0) And (M = 1) Then P := IMovep
        Else If (O And $100) <> 0 Then
        Begin
          If Sm = 0 Then
          Begin
            If EaData(M, Rg) Then P := IBit;
          End
          Else If EaDataAlt(M, Rg) Then P := IBit;
        End
        Else
        Begin
          K := (O Shr 9) And 7;
          If (K = 4) Then
          Begin
            If Sm = 0 Then
            Begin
              If EaData(M, Rg) And Not ((M = 7) And (Rg = 4)) Then P := IBit;
            End
            Else If EaDataAlt(M, Rg) Then P := IBit;
          End
          Else If (K = 0) Or (K = 1) Or (K = 5) Then
          Begin
            If (O And $FF) = $3C Then P := IImmSR
            Else If (O And $FF) = $7C Then P := IImmSR
            Else If (Sm < 3) And EaDataAlt(M, Rg) Then P := IImm;
          End
          Else If (K = 2) Or (K = 3) Or (K = 6) Then
          Begin
            If (Sm < 3) And EaDataAlt(M, Rg) Then P := IImm;
          End;
        End;
      End;
    1, 2, 3 :
      Begin
        If Hi = 1 Then Sz := 1 Else Sz := 2;
        If EaOk(M, Rg) And Not ((Sz = 1) And (M = 1)) Then
        Begin
          K := (O Shr 6) And 7;
          If K = 1 Then
          Begin
            If Hi <> 1 Then P := IMovea;
          End
          Else If EaDataAlt(K, Dn) Then P := IMove;
        End;
      End;
    4 :
      Begin
        If (O And $1C0) = $1C0 Then
        Begin
          If EaCtrl(M, Rg) Then P := ILea;
        End
        Else If (O And $1C0) = $180 Then
        Begin
          If EaData(M, Rg) Then P := IChk;
        End
        Else
          Case (O Shr 8) And 15 Of
            0, 2, 4, 6 :
              Begin
                If Sm < 3 Then
                Begin
                  If EaDataAlt(M, Rg) Then P := IUnary;
                End
                Else
                  Case (O Shr 8) And 15 Of
                    0 : If EaDataAlt(M, Rg) Then P := IMoveFromSR;
                    4 : If EaData(M, Rg) Then P := IMoveToCCR;
                    6 : If EaData(M, Rg) Then P := IMoveToSR;
                  End;
              End;
            8 :
              Case Sm Of
                0 : If EaDataAlt(M, Rg) Then P := INbcd;
                1 : If M = 0 Then P := ISwap Else If EaCtrl(M, Rg) Then P := IPea;
                2, 3 : If M = 0 Then P := IExt
                       Else If EaCtrl(M, Rg) And EaAlt(M, Rg) Then P := IMovemToMem
                       Else If M = 4 Then P := IMovemToMem;
              End;
            $A :
              Begin
                If O = $4AFC Then P := IIllegal
                Else If Sm = 3 Then
                Begin
                  If EaDataAlt(M, Rg) Then P := ITas;
                End
                Else If EaDataAlt(M, Rg) Then P := ITst;
              End;
            $C :
              If (Sm >= 2) And ((EaCtrl(M, Rg)) Or (M = 3)) Then P := IMovemToReg;
            $E :
              Begin
                If (O And $FFF0) = $4E40 Then P := ITrap
                Else If (O And $FFF8) = $4E50 Then P := ILink
                Else If (O And $FFF8) = $4E58 Then P := IUnlk
                Else If (O And $FFF0) = $4E60 Then P := IMoveUsp
                Else If (O And $FFF8) = $4E70 Then
                Begin
                  If (O And 7) <> 4 Then P := IMisc4E7;
                End
                Else If Sm = 2 Then
                Begin
                  If EaCtrl(M, Rg) Then P := IJsr;
                End
                Else If Sm = 3 Then
                Begin
                  If EaCtrl(M, Rg) Then P := IJmp;
                End;
              End;
          End;
      End;
    5 :
      Begin
        If Sm = 3 Then
        Begin
          If M = 1 Then P := IDbcc
          Else If EaDataAlt(M, Rg) Then P := IScc;
        End
        Else If EaAlt(M, Rg) And Not ((M = 1) And (Sm = 0)) Then P := IAddq;
      End;
    6 : P := IBcc;
    7 : If (O And $100) = 0 Then P := IMoveq;
    8, $C :
      Begin
        If Sm = 3 Then
        Begin
          If EaData(M, Rg) Then
          Begin
            If Hi = 8 Then P := IDiv Else P := IMul;
          End;
        End
        Else If ((O And $1F0) = $100) Then P := IBcd
        Else If (Hi = $C) And (((O And $1F8) = $140) Or ((O And $1F8) = $148) Or ((O And $1F8) = $188)) Then P := IExg
        Else If (O And $100) = 0 Then
        Begin
          If EaData(M, Rg) Then P := ILogic;
        End
        Else If EaMemAlt(M, Rg) Then P := ILogic;
      End;
    9, $D :
      Begin
        If Sm = 3 Then
        Begin
          If EaOk(M, Rg) Then P := IAddaSuba;
        End
        Else If ((O And $130) = $100) Then P := IAddxSubx
        Else If (O And $100) = 0 Then
        Begin
          If EaOk(M, Rg) And Not ((Sm = 0) And (M = 1)) Then P := IAddSub;
        End
        Else If EaMemAlt(M, Rg) Then P := IAddSub;
      End;
    $A : P := ILineA;
    $B :
      Begin
        If Sm = 3 Then
        Begin
          If EaOk(M, Rg) Then P := ICmpa;
        End
        Else If (O And $100) = 0 Then
        Begin
          If EaOk(M, Rg) And Not ((Sm = 0) And (M = 1)) Then P := ICmp;
        End
        Else If M = 1 Then P := ICmpm
        Else If EaDataAlt(M, Rg) Then P := ILogic;
      End;
    $E :
      Begin
        If Sm = 3 Then
        Begin
          If ((O And $800) = 0) And EaMemAlt(M, Rg) Then P := IShiftMem;
        End
        Else P := IShiftReg;
      End;
    $F : P := ILineF;
  End;
End;

Procedure CpuInitTable;
Var I : LongInt; P : TOpProc;
Begin
  If OpTab = Nil Then OpTab := BigMem(SizeOf(TOpTab));
  For I := 0 To 65535 Do
  Begin
    Decode(I, P);
    OpTab^[I] := P;
  End;
End;

{ une instruction }
Procedure CpuStep;
Var P : TOpProc; Tr : LongInt;
Begin
  Tr := SrT;
  OpPC := PC;
  Op := MRW(PC);
  PC := PC + 2;
  If Fault = 0 Then
  Begin
    P := OpTab^[Op];
    P;
  End;
  If Fault <> 0 Then FaultException
  Else If (Tr <> 0) And (HostOp < 0) Then Exception(9, PC);
  Inc(InstrCount);
End;

{ ==================================================================== }
{ Electronique : MFP 68901, IKBD (clavier, souris, manettes), video     }
{ ==================================================================== }

Const
  MfpPrescale : Array[0..7] Of LongInt = (0, 4, 10, 16, 50, 64, 100, 200);
  { canaux du MFP des minuteries A, B, C, D }
  MfpTimCh : Array[0..3] Of LongInt = (13, 8, 5, 4);

Var
  { manettes : bits 0 haut, 1 bas, 2 gauche, 3 droite, 7 tir }
  JoyState : Array[0..1] Of LongInt;
  JoySent : Array[0..1] Of LongInt;
  { etat de l'IKBD }
  IkMouseMode : LongInt;               { 0 relatif, 1 absolu, 2 touches, 3 coupe }
  IkJoyMode : LongInt;                 { 0 evenements, 1 interrogation, 2 coupe, 3 surveillance }
  IkPaused : Boolean;
  IkYTop : Boolean;
  IkAbsX, IkAbsY, IkAbsMaxX, IkAbsMaxY : LongInt;
  IkCmdBuf : Array[0..7] Of LongInt;
  IkCmdN, IkCmdNeed : LongInt;
  IkBtnPrev : LongInt;
  IkMemSkip : LongInt;
  { souris de l'hote (position voulue dans l'ecran du ST) }
  HostMx, HostMy, HostMb : LongInt;
  HostMouseValid : Boolean;
  { position que le ST croit avoir (pour les paquets relatifs) }
  StMx, StMy : LongInt;
  FrameCount : LongInt;
  DispBase : LongInt;                  { adresse de l'ecran au dernier VBL }
  DispRes : LongInt;
  DispPal : Array[0..15] Of LongInt;
  AciaIrqOld : Boolean;

Procedure IkSend(B : LongInt);
Begin
  If ((IkQh + 1) And 1023) = IkQt Then Exit;
  IkQ[IkQh] := B And $FF;
  IkQh := (IkQh + 1) And 1023;
End;

Function IkQCount : LongInt;
Begin
  IkQCount := (IkQh - IkQt) And 1023;
End;

Procedure IkReset;
Begin
  IkMouseMode := 0; IkJoyMode := 0; IkPaused := False; IkYTop := True;
  IkCmdN := 0; IkCmdNeed := 0; IkMemSkip := 0;
  IkAbsMaxX := 639; IkAbsMaxY := 399;
  JoySent[0] := 0; JoySent[1] := 0;
End;

Function Bcd(V : LongInt) : LongInt;
Begin
  Bcd := ((V Div 10) Shl 4) Or (V Mod 10);
End;

{ commande envoyee au clavier par le programme (ACIA, FFFC02) }
Procedure IkbdCmd(B : LongInt);
Var C, Tm, Dt : LongInt;
Begin
  B := B And $FF;
  If IkMemSkip > 0 Then
  Begin
    Dec(IkMemSkip);
    Exit;
  End;
  If IkCmdNeed > 0 Then
  Begin
    IkCmdBuf[IkCmdN] := B;
    Inc(IkCmdN);
    Dec(IkCmdNeed);
    If IkCmdNeed > 0 Then Exit;
    C := IkCmdBuf[0];
  End
  Else
  Begin
    C := B;
    IkCmdBuf[0] := B; IkCmdN := 1;
    Case C Of
      $07, $17, $80 : IkCmdNeed := 1;
      $09 : IkCmdNeed := 4;
      $0A, $0B, $0C : IkCmdNeed := 2;
      $0E : IkCmdNeed := 5;
      $19 : IkCmdNeed := 6;
      $1B : IkCmdNeed := 6;
      $20 : IkCmdNeed := 3;
      $21, $22 : IkCmdNeed := 2;
    Else
      IkCmdNeed := 0;
    End;
    If IkCmdNeed > 0 Then Exit;
  End;
  IkPaused := (C = $13);
  Case C Of
    $80 : If IkCmdBuf[1] = 1 Then
          Begin
            IkReset;
            IkSend($F0);
          End;
    $08 : IkMouseMode := 0;
    $09 : Begin
            IkMouseMode := 1;
            IkAbsMaxX := (IkCmdBuf[1] Shl 8) Or IkCmdBuf[2];
            IkAbsMaxY := (IkCmdBuf[3] Shl 8) Or IkCmdBuf[4];
          End;
    $0A : IkMouseMode := 2;
    $0D : Begin
            IkSend($F7); IkSend(0);
            IkSend(IkAbsX Shr 8); IkSend(IkAbsX); IkSend(IkAbsY Shr 8); IkSend(IkAbsY);
          End;
    $0E : Begin
            IkAbsX := (IkCmdBuf[2] Shl 8) Or IkCmdBuf[3];
            IkAbsY := (IkCmdBuf[4] Shl 8) Or IkCmdBuf[5];
          End;
    $0F : IkYTop := False;
    $10 : IkYTop := True;
    $12 : IkMouseMode := 3;
    $14 : Begin IkJoyMode := 0; If IkMouseMode = 3 Then IkMouseMode := 3; End;
    $15 : IkJoyMode := 1;
    $16 : Begin
            IkSend($FD);
            IkSend(JoyState[0]); IkSend(JoyState[1]);
          End;
    $17 : IkJoyMode := 3;
    $1A : IkJoyMode := 2;
    $1C : Begin
            HNow(Tm, Dt);
            IkSend($FC);
            IkSend(Bcd(((Dt Shr 9) + 80) Mod 100)); IkSend(Bcd((Dt Shr 5) And 15)); IkSend(Bcd(Dt And 31));
            IkSend(Bcd(Tm Shr 11)); IkSend(Bcd((Tm Shr 5) And 63)); IkSend(Bcd((Tm And 31) * 2));
          End;
    $20 : IkMemSkip := IkCmdBuf[3];
    $21 : Begin
            IkSend($F6);
            For Tm := 1 To 6 Do IkSend(0);
          End;
  End;
  IkCmdN := 0;
End;

{ touche : code de balayage du ST, enfoncee ou relachee }
Procedure IkKey(Sc : LongInt; Down : Boolean);
Begin
  If IkPaused Then Exit;
  If Down Then IkSend(Sc And $7F) Else IkSend((Sc And $7F) Or $80);
End;

{ souris : deplacement vers la position voulue par l'hote }
Procedure IkMouse;
Var Dx, Dy, B, H : LongInt;
Begin
  If IkPaused Or (IkMouseMode = 3) Or Not HostMouseValid Then Exit;
  B := 0;
  If (HostMb And 1) <> 0 Then B := B Or 2;
  If (HostMb And 2) <> 0 Then B := B Or 1;
  If IkMouseMode = 1 Then
  Begin
    IkAbsX := MaxL(0, MinL(IkAbsMaxX, HostMx));
    IkAbsY := MaxL(0, MinL(IkAbsMaxY, HostMy));
    IkBtnPrev := B;
    Exit;
  End;
  Dx := HostMx - StMx; Dy := HostMy - StMy;
  If (Dx = 0) And (Dy = 0) And (B = IkBtnPrev) Then Exit;
  If IkQCount > 900 Then Exit;
  Repeat
    H := Dx; If H > 127 Then H := 127; If H < -128 Then H := -128;
    Dx := Dx - H;
    StMx := StMx + H;
    IkSend($F8 Or B);
    IkSend(H And $FF);
    H := Dy; If H > 127 Then H := 127; If H < -128 Then H := -128;
    Dy := Dy - H;
    StMy := StMy + H;
    If IkYTop Then IkSend(H And $FF) Else IkSend((-H) And $FF);
  Until (Dx = 0) And (Dy = 0);
  IkBtnPrev := B;
End;

Procedure IkJoy;
Var I : LongInt;
Begin
  If IkPaused Or (IkJoyMode <> 0) Then Exit;
  For I := 0 To 1 Do
    If JoyState[I] <> JoySent[I] Then
    Begin
      If (I = 0) And (IkMouseMode <> 3) Then Continue;
      IkSend($FE + I);
      IkSend(JoyState[I]);
      JoySent[I] := JoyState[I];
    End;
End;

{ ---- MFP 68901 ---- }

Procedure MfpUpdateIrq;
Var Pend, I, Lvl, Isr : LongInt; Acia : Boolean;
Begin
  { ACIA : son IRQ descend GPIP4 ; un front descendant leve le canal 6 }
  Acia := (AciaStat And $80) <> 0;
  If Acia And Not AciaIrqOld Then
    If (MfpR[4] And $40) <> 0 Then MfpR[6] := MfpR[6] Or $40;
  AciaIrqOld := Acia;
  Pend := ((MfpR[5] And MfpR[9]) Shl 8) Or (MfpR[6] And MfpR[10]);
  Isr := (MfpR[7] Shl 8) Or MfpR[8];
  Lvl := 0;
  If Pend <> 0 Then
    For I := 15 DownTo 0 Do
    Begin
      If (Isr And (1 Shl I)) <> 0 Then Break;
      If (Pend And (1 Shl I)) <> 0 Then
      Begin
        Lvl := 6;
        Break;
      End;
    End;
  If VblPend Then
  Begin
    If Lvl < 4 Then Lvl := 4;
  End;
  If HblPend And (Lvl < 2) Then Lvl := 2;
  IrqLvl := Lvl;
End;

Procedure MfpRequest(Ch : LongInt);
Begin
  If Ch >= 8 Then
  Begin
    If (MfpR[3] And (1 Shl (Ch - 8))) <> 0 Then MfpR[5] := MfpR[5] Or (1 Shl (Ch - 8));
  End
  Else If (MfpR[4] And (1 Shl Ch)) <> 0 Then MfpR[6] := MfpR[6] Or (1 Shl Ch);
  MfpUpdateIrq;
End;

{ canal servi par l'interruption ; -1 s'il n'y en a plus }
Function MfpAck : LongInt;
Var Pend, I, Isr : LongInt;
Begin
  MfpAck := -1;
  Pend := ((MfpR[5] And MfpR[9]) Shl 8) Or (MfpR[6] And MfpR[10]);
  Isr := (MfpR[7] Shl 8) Or MfpR[8];
  For I := 15 DownTo 0 Do
  Begin
    If (Isr And (1 Shl I)) <> 0 Then Exit;
    If (Pend And (1 Shl I)) <> 0 Then
    Begin
      If I >= 8 Then MfpR[5] := MfpR[5] And Not (1 Shl (I - 8))
      Else MfpR[6] := MfpR[6] And Not (1 Shl I);
      If (MfpR[11] And 8) <> 0 Then
      Begin
        If I >= 8 Then MfpR[7] := MfpR[7] Or (1 Shl (I - 8))
        Else MfpR[8] := MfpR[8] Or (1 Shl I);
      End;
      MfpAck := I;
      Exit;
    End;
  End;
End;

Function MfpCtl(T : LongInt) : LongInt;
Begin
  Case T Of
    0 : MfpCtl := MfpR[12] And 15;
    1 : MfpCtl := MfpR[13] And 15;
    2 : MfpCtl := (MfpR[14] Shr 4) And 7;
  Else
    MfpCtl := MfpR[14] And 7;
  End;
End;

Function MfpData(T : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := MfpR[15 + T] And $FF;
  If V = 0 Then V := 256;
  MfpData := V;
End;

Procedure MfpWrite(N, V : LongInt);
Var T, Old : LongInt;
Begin
  Old := MfpR[N];
  Case N Of
    0 : MfpR[0] := (MfpR[0] And Not MfpR[2]) Or (V And MfpR[2]);
    3 : Begin MfpR[3] := V; MfpR[5] := MfpR[5] And V; End;
    4 : Begin MfpR[4] := V; MfpR[6] := MfpR[6] And V; End;
    5, 6, 7, 8 : MfpR[N] := MfpR[N] And V;
    12, 13, 14 :
      Begin
        MfpR[N] := V;
        For T := 0 To 3 Do
          If (MfpCtl(T) <> 0) Then
          Begin
            If MfpCnt[T] <= 0 Then MfpCnt[T] := MfpData(T);
          End;
        If (N = 12) And ((V And 16) <> 0) Then MfpCnt[0] := MfpData(0);
        If (N = 13) And ((V And 16) <> 0) Then MfpCnt[1] := MfpData(1);
      End;
    15, 16, 17, 18 :
      Begin
        MfpR[N] := V;
        T := N - 15;
        If MfpCtl(T) = 0 Then MfpCnt[T] := MfpData(T)
        Else If MfpCnt[T] <= 0 Then MfpCnt[T] := MfpData(T);
      End;
  Else
    MfpR[N] := V;
  End;
  If Old = V Then ;
  MfpUpdateIrq;
End;

{ minuteries en mode delai : Clk horloges de 2,4576 MHz ecoulees }
Procedure MfpTick(Clk : LongInt);
Var T, C, P, N, Rl, Nn : LongInt;
Begin
  For T := 0 To 3 Do
  Begin
    C := MfpCtl(T);
    If (C >= 1) And (C <= 7) Or (C >= 9) Then
    Begin
      If C >= 9 Then C := C - 8;
      P := MfpPrescale[C];
      MfpPre[T] := MfpPre[T] + Clk;
      N := MfpPre[T] Div P;
      MfpPre[T] := MfpPre[T] Mod P;
      If N > 0 Then
      Begin
        Rl := MfpData(T);
        If MfpCnt[T] <= 0 Then MfpCnt[T] := Rl;
        If N < MfpCnt[T] Then MfpCnt[T] := MfpCnt[T] - N
        Else
        Begin
          Nn := N - MfpCnt[T];
          MfpCnt[T] := Rl - (Nn Mod Rl);
          MfpRequest(MfpTimCh[T]);
        End;
      End;
    End;
  End;
End;

{ mode comptage (minuterie B : fin des lignes affichees) }
Procedure MfpEvent(T : LongInt);
Begin
  If MfpCtl(T) <> 8 Then Exit;
  If MfpCnt[T] <= 0 Then MfpCnt[T] := MfpData(T);
  Dec(MfpCnt[T]);
  If MfpCnt[T] <= 0 Then
  Begin
    MfpCnt[T] := MfpData(T);
    MfpRequest(MfpTimCh[T]);
  End;
End;

{ ---- video ---- }

Function ScreenLines : LongInt;
Begin
  If ShiftRes = 2 Then ScreenLines := 400 Else ScreenLines := 200;
End;

Function LineBytes : LongInt;
Begin
  If ShiftRes = 2 Then LineBytes := 80 Else LineBytes := 160;
End;

Procedure VideoTiming;
Begin
  If ShiftRes = 2 Then
  Begin
    LinesPerFrame := 501; CycPerLine := 224; FirstLine := 34;
  End
  Else If (SyncMode And 2) <> 0 Then
  Begin
    LinesPerFrame := 313; CycPerLine := 512; FirstLine := 63;
  End
  Else
  Begin
    LinesPerFrame := 263; CycPerLine := 508; FirstLine := 34;
  End;
End;

Function VideoCounter : LongInt;
Var L, O : LongInt;
Begin
  L := LineNo - FirstLine;
  If L < 0 Then O := 0
  Else If L >= ScreenLines Then O := ScreenLines * LineBytes
  Else
  Begin
    O := (Cyc - 56) Div 2;
    If O < 0 Then O := 0;
    If O > LineBytes Then O := LineBytes;
    O := O + L * LineBytes;
  End;
  VideoCounter := DispBase + O;
End;

{ ==================================================================== }
{ Interruptions et marche du processeur                                 }
{ ==================================================================== }

Type
  TCtx = Record
    R : Array[0..15] Of LongInt;
    PC, SR, OSP : LongInt;
    Stop : Boolean;
  End;

Const
  MaxLvl = 40;

Var
  RunLevel : LongInt;
  KillLvl : LongInt;                   { les niveaux >= KillLvl se terminent (Pterm) }
  EndLvl : Array[0..MaxLvl] Of Boolean;
  AbortAll : Boolean;                  { reinitialisation ou fin demandee }
  RomIdle, RomRet : LongInt;           { adresses en ROM : attente, retour a l'hote }
  IdleDepth : LongInt;
  { cadence reelle }
  PaceT0, PaceFrames : LongInt;
  Turbo : Boolean;
  SpeedPct : LongInt;
  EmuFps : LongInt;

Procedure HostCall(N : LongInt); Forward;
Procedure FrameHook; Forward;

Function Unwinding : Boolean;
Begin
  Unwinding := AbortAll Or (KillLvl <= RunLevel);
End;

Procedure CtxSave(Var C : TCtx);
Var I : LongInt;
Begin
  For I := 0 To 15 Do C.R[I] := R[I];
  C.PC := PC; C.SR := GetSR; C.OSP := OSP; C.Stop := CpuStop;
End;

Procedure CtxLoad(Var C : TCtx);
Var I : LongInt;
Begin
  SrS := (C.SR Shr 13) And 1;
  For I := 0 To 15 Do R[I] := C.R[I];
  OSP := C.OSP;
  SetSR(C.SR);
  PC := C.PC; CpuStop := C.Stop;
End;

Procedure TakeIrq;
Var Lvl, Ch, Vec : LongInt;
Begin
  Lvl := IrqLvl;
  Vec := 0;
  If Lvl = 6 Then
  Begin
    Ch := MfpAck;
    If Ch < 0 Then
    Begin
      MfpUpdateIrq;
      Exit;
    End;
    Vec := (MfpR[11] And $F0) + Ch;
  End
  Else If Lvl = 4 Then
  Begin
    VblPend := False;
    Vec := 28;
  End
  Else If Lvl = 2 Then
  Begin
    HblPend := False;
    Vec := 26;
  End;
  MfpUpdateIrq;
  If Vec = 0 Then Exit;
  Exception(Vec, PC);
  SrIpl := Lvl;
  Inc(Cyc, 18);
End;

Var
  MfpClkLine : LongInt;

{ fin d'une ligne video }
Procedure LineEnd;
Var L : LongInt;
Begin
  { minuteries : 2457600 / 8000000 horloges du MFP par cycle }
  MfpAcc := MfpAcc + CycPerLine * 3072;
  MfpTick(MfpAcc Div 10000);
  MfpAcc := MfpAcc Mod 10000;
  L := LineNo - FirstLine;
  If (L >= 0) And (L < ScreenLines) Then MfpEvent(1);
  If SrIpl < 2 Then
  Begin
    HblPend := True;
    MfpUpdateIrq;
  End;
  { octet suivant de l'IKBD }
  If IkDelay > 0 Then Dec(IkDelay);
  If (IkDelay = 0) And ((AciaStat And 1) = 0) And (IkQh <> IkQt) Then
  Begin
    AciaRx := IkQ[IkQt];
    IkQt := (IkQt + 1) And 1023;
    AciaStat := AciaStat Or 1;
    If (AciaCtl And $80) <> 0 Then AciaStat := AciaStat Or $80;
    MfpUpdateIrq;
  End;
  Inc(LineNo);
  If LineNo >= LinesPerFrame Then
  Begin
    LineNo := 0;
    Inc(FrameCount);
    DispBase := (VBaseHi Shl 16) Or (VBaseMid Shl 8);
    DispRes := ShiftRes;
    VideoTiming;
    VblPend := True;
    MfpUpdateIrq;
    FrameHook;
  End;
End;

{ une ligne d'instructions ; s'arrete aussi si le niveau courant est fini }
Procedure RunLine;
Var N : LongInt;
Begin
  While Cyc < CycPerLine Do
  Begin
    If IrqLvl > SrIpl Then TakeIrq;
    If CpuStop Or CpuHalt Then
    Begin
      Cyc := CycPerLine;
      Break;
    End;
    CpuStep;
    If HostOp >= 0 Then
    Begin
      N := HostOp; HostOp := -1;
      HostCall(N);
      If EndLvl[RunLevel] Or AbortAll Or (RunLevel >= KillLvl) Then Exit;
    End;
  End;
  If Cyc >= CycPerLine Then
  Begin
    Cyc := Cyc - CycPerLine;
    LineEnd;
  End;
End;

{ execute le processeur jusqu'a la fin du niveau courant (EndLvl) }
Procedure RunNested;
Var Me : LongInt;
Begin
  Inc(RunLevel);
  Me := RunLevel;
  EndLvl[Me] := False;
  While Not EndLvl[Me] And Not AbortAll And (Me < KillLvl) Do
  Begin
    RunLine;
    If CpuHalt Then EndLvl[Me] := True;
  End;
  EndLvl[Me] := False;
  If KillLvl = Me Then KillLvl := 9999;
  Dec(RunLevel);
End;

{ l'hote attend (evenements de l'AES, pauses) : le processeur reste a
  l'adresse d'attente de la ROM ; les interruptions sont servies }
Procedure HostIdle(Ms : LongInt);
Var C : TCtx; N, I : LongInt;
Begin
  If AbortAll Then
  Begin
    SleepMs(5);
    Exit;
  End;
  CtxSave(C);
  Inc(IdleDepth);
  SetSR($2300);
  PC := RomIdle;
  CpuStop := True;
  N := (Ms * 1000) Div 64;
  If N < 1 Then N := 1;
  Inc(RunLevel);
  EndLvl[RunLevel] := False;
  For I := 1 To N Do
  Begin
    RunLine;
    If AbortAll Or CpuHalt Or (RunLevel >= KillLvl) Then Break;
  End;
  EndLvl[RunLevel] := False;
  Dec(RunLevel);
  Dec(IdleDepth);
  CtxLoad(C);
End;

{ appel d'une routine du 68000 depuis l'hote (vecteurs des programmes) ;
  la routine revient par RTS a l'adresse RomRet de la ROM }
Procedure CallCpu(Adr : LongInt);
Var C : TCtx; Sp : LongInt;
Begin
  If (Adr = 0) Or AbortAll Then Exit;
  CtxSave(C);
  Sp := R[15];
  R[15] := (R[15] - 64) And Not 1;
  Push32(RomRet);
  PC := Adr;
  CpuStop := False;
  RunNested;
  CtxLoad(C);
  If Sp = 0 Then ;
End;

{ ==================================================================== }
{ TOS de remplacement : ROM, variables du systeme, console VT52,        }
{ BIOS, XBIOS, clavier et souris                                        }
{ ==================================================================== }
{ La ROM d'ATARIST ne contient que de petits morceaux de code 68000
  ecrits a la main : chaque vecteur (TRAP #1, #2, #13, #14, VBL, MFP,
  ligne A...) pointe sur un morceau qui execute un code Fxxx ; ce code,
  pris dans la ROM, est un appel de l'hote (HostCall) : la fonction est
  faite en Pascal par ATARIST. Un programme peut donc detourner les
  vecteurs comme sur un vrai ST et rappeler l'ancien vecteur. }

Const
  { appels de l'hote (codes Fxxx de la ROM) }
  H_GEMDOS = $001;  H_AES = $002;  H_PASLIB = $006;  H_BIOS = $00D;  H_XBIOS = $00E;
  H_VBL = $010;  H_TIMERC = $011;  H_ACIA = $012;  H_MOUSE = $013;  H_LINEA = $015;
  H_RET = $016;  H_MFPDEF = $017;  H_REBOOT = $020;  H_LAFN = $040;  H_CRASH = $100;
  { adresses dans la ROM }
  RO_HDR = 0;  RO_RESET = $30;  RO_IDLE = $40;  RO_RET = $48;  RO_TRAP1 = $50;
  RO_TRAP2 = $54;  RO_TRAP6 = $58;  RO_TRAP13 = $5C;  RO_TRAP14 = $60;  RO_VBL = $64;
  RO_HBL = $68;  RO_RTE = $70;  RO_RTS = $74;  RO_CRITIC = $78;  RO_TIMERC = $84;
  RO_ACIA = $88;  RO_MFPDEF = $8C;  RO_MOUSE = $90;  RO_LINEA = $94;  RO_MUPB = $98;
  RO_LAFN = $C0;  RO_CRASH = $200;  RO_FONT16 = $1000;  RO_FONT8 = $2000;
  RO_FOFF = $2800;  RO_FHDR = $2C00;  RO_FPTR = $2D00;  RO_LATAB = $2D20;
  { memoire basse reservee au TOS d'ATARIST }
  M_IOREC = $800;  M_KBDV = $840;  M_PRUN = $880;  M_KBSHIFT = $884;  M_MPB = $890;
  M_KBUF = $900;  M_KTAB = $A00;  M_MPKT = $B80;  M_JPKT = $BB0;  M_SPKT = $BC0;
  M_DSKBUF = $1800;  M_ENV = $4800;  M_SSPTOP = $3FF0;  LA = $4400;
  M_ACCSTK = $5000;  M_AESMEM = $8000;  M_TPA = $20000;
  { variables de la ligne A (deplacements depuis LA) }
  LA_PLANES = 0;  LA_WIDTH = 2;  LA_CEL_HT = -46;  LA_CEL_MX = -44;  LA_CEL_MY = -42;
  LA_CEL_WR = -40;  LA_COL_BG = -38;  LA_COL_FG = -36;  LA_CUR_AD = -34;  LA_CUR_OFF = -30;
  LA_CUR_CX = -28;  LA_CUR_CY = -26;  LA_PERIOD = -24;  LA_CUR_CT = -23;  LA_FNT_AD = -22;
  LA_FNT_ND = -18;  LA_FNT_ST = -16;  LA_FNT_WD = -14;  LA_REZ_HZ = -12;  LA_OFF_AD = -10;
  LA_REZ_VT = -4;  LA_BYTES_LIN = -2;  LA_GCURX = -602;  LA_GCURY = -600;  LA_HID_CT = -598;
  LA_MOUSE_BT = -596;  LA_DEV_TAB = -692;  LA_SIZ_TAB = -498;  LA_CUR_FONT = -906;
  LA_CUR_MS_STAT = -348;  LA_CUR_X = -344;  LA_CUR_Y = -342;  LA_USER_TIM = -66;
  LA_NEXT_TIM = -62;  LA_USER_BUT = -58;  LA_USER_CUR = -54;  LA_USER_MOT = -50;
  LA_DEF_FONT = -910;  LA_FONT_RING = -906 + 4;

  StdPal : Array[0..15] Of LongInt = ($777, $700, $070, $770, $007, $707, $077, $555,
                                      $333, $733, $373, $773, $337, $737, $377, $000);

  { touches : table par defaut (clavier QWERTY du ST, codes de balayage) }
  KUnshift : String[128] =
    #0#27'1234567890-='#8#9'qwertyuiop[]'#13#0'asdfghjkl;'#39'`'#0'\zxcvbnm,./'#0#0#0' '#0#0#0#0#0#0#0#0#0#0#0#0#0 +
    #0#0#0'-'#0#0#0'+'#0#0#0#0#127#0#0#0#0#0#0#0#0#0#0#0#0'<'#0#0'()/*789456123'+'0.'#13#0#0#0#0#0#0#0#0#0#0#0#0#0;
  KShift : String[128] =
    #0#27'!@#$%^&*()_+'#8#9'QWERTYUIOP{}'#13#0'ASDFGHJKL:"~'#0'|ZXCVBNM<>?'#0#0#0' '#0#0#0#0#0#0#0#0#0#0#0#0#0 +
    #0#0#0'-'#0#0#0'+'#0#0#0#0#127#0#0#0#0#0#0#0#0#0#0#0#0'>'#0#0'()/*789456123'+'0.'#13#0#0#0#0#0#0#0#0#0#0#0#0#0;

Var
  { console VT52 }
  ConX, ConY, ConFg, ConBg : LongInt;
  ConRev, ConWrap, ConCurOn, ConCurShown : Boolean;
  ConEsc, ConArg : LongInt;
  ConSavX, ConSavY : LongInt;
  ConBlink : LongInt;
  ConHide : LongInt;                   { > 0 : le curseur n'est pas dessine }
  { clavier }
  KbdPkt : Array[0..7] Of LongInt;
  KbdPktN, KbdPktLen : LongInt;
  KeyHeldSc, KeyHeldCode, KeyRepDelay : LongInt;
  HostChQ : Array[0..63] Of LongInt;   { caracteres de l'hote : code shl 8 + caractere }
  HostChH, HostChT : LongInt;
  { souris du GEM }
  GemMx, GemMy, GemMb : LongInt;
  GemMbPrev : LongInt;
  GemClicks : LongInt;
  { son XBIOS Dosound }
  SndPtr, SndDelay, SndTemp, SndLoopReg, SndLoopInc, SndLoopEnd : LongInt;
  { ecran }
  ScrW, ScrH, ScrPlanes, ScrBpl : LongInt;
  NewLogBase, NewPhysBase, NewRes : LongInt;
  TickC : LongInt;
  BootDev : LongInt;
  SysLang : LongInt;                   { 0 francais, 1 anglais }

Procedure RomW(O, V : LongInt);
Begin
  Rom^[O] := (V Shr 8) And $FF;
  Rom^[O + 1] := V And $FF;
End;

Procedure RomL(O, V : LongInt);
Begin
  RomW(O, (V Shr 16) And $FFFF);
  RomW(O + 2, V And $FFFF);
End;

Function SetBit(V, B : LongInt; On : Boolean) : LongInt;
Begin
  If On Then SetBit := V Or (1 Shl B) Else SetBit := V And Not (1 Shl B);
End;

{ ---- en-tete des polices du systeme (format GEM) ---- }
Procedure RomFont(Hd, Id, Pt, H, Dat : LongInt; Nm : String; Nx : LongInt);
Var I : LongInt;
Begin
  RomW(Hd + 0, Id); RomW(Hd + 2, Pt);
  For I := 1 To 32 Do
    If I <= Length(Nm) Then Rom^[Hd + 3 + I] := Ord(Nm[I]) Else Rom^[Hd + 3 + I] := 0;
  RomW(Hd + 36, 0); RomW(Hd + 38, 255);
  If H = 16 Then
  Begin
    RomW(Hd + 40, 13); RomW(Hd + 42, 11); RomW(Hd + 44, 7); RomW(Hd + 46, 2); RomW(Hd + 48, 2);
  End
  Else
  Begin
    RomW(Hd + 40, 6); RomW(Hd + 42, 6); RomW(Hd + 44, 4); RomW(Hd + 46, 1); RomW(Hd + 48, 1);
  End;
  RomW(Hd + 50, 7); RomW(Hd + 52, 8); RomW(Hd + 54, 0); RomW(Hd + 56, 0);
  RomW(Hd + 58, 1); RomW(Hd + 60, 1); RomW(Hd + 62, $5555); RomW(Hd + 64, $5555);
  RomW(Hd + 66, 5);
  RomL(Hd + 68, 0); RomL(Hd + 72, RomBase + RO_FOFF); RomL(Hd + 76, RomBase + Dat);
  RomW(Hd + 80, 256); RomW(Hd + 82, H);
  If Nx <> 0 Then RomL(Hd + 84, RomBase + Nx) Else RomL(Hd + 84, 0);
End;

{ construit la ROM }
Procedure BuildRom;
Var I, O : LongInt;
Begin
  FillChar(Rom^, RomSize, 0);
  { en-tete du systeme (OSHEADER) }
  RomW(0, $602E);                      { BRA.S vers la reinitialisation }
  RomW(2, $0104);                      { version 1.04 }
  RomL(4, RomBase + RO_RESET);
  RomL(8, RomBase);
  RomL(12, M_TPA);
  RomL(16, RomBase + RO_RESET);
  RomL(20, RomBase + RO_MUPB);
  RomL(24, $12202026);
  RomW(28, (2 Shl 1) Or 1);            { France, PAL }
  RomW(30, ((2026 - 1980) Shl 9) Or (12 Shl 5) Or 20);
  RomL(32, M_MPB);
  RomL(36, M_KBSHIFT);
  RomL(40, M_PRUN);
  RomL(44, 0);
  RomW(RO_RESET, $F000 + H_REBOOT);
  { attente : STOP #$2300 ; BRA.S attente }
  RomW(RO_IDLE, $4E72); RomW(RO_IDLE + 2, $2300); RomW(RO_IDLE + 4, $60FA);
  RomW(RO_RET, $F000 + H_RET);
  RomW(RO_TRAP1, $F000 + H_GEMDOS); RomW(RO_TRAP1 + 2, $4E73);
  RomW(RO_TRAP2, $F000 + H_AES); RomW(RO_TRAP2 + 2, $4E73);
  RomW(RO_TRAP6, $F000 + H_PASLIB); RomW(RO_TRAP6 + 2, $4E73);
  RomW(RO_TRAP13, $F000 + H_BIOS); RomW(RO_TRAP13 + 2, $4E73);
  RomW(RO_TRAP14, $F000 + H_XBIOS); RomW(RO_TRAP14 + 2, $4E73);
  RomW(RO_VBL, $F000 + H_VBL); RomW(RO_VBL + 2, $4E73);
  { HBL : ORI.W #$0300,(SP) ; RTE }
  RomW(RO_HBL, $0057); RomW(RO_HBL + 2, $0300); RomW(RO_HBL + 4, $4E73);
  RomW(RO_RTE, $4E73);
  RomW(RO_RTS, $4E75);
  { etv_critic : MOVE.W 4(SP),D0 ; EXT.L D0 ; RTS }
  RomW(RO_CRITIC, $302F); RomW(RO_CRITIC + 2, 4); RomW(RO_CRITIC + 4, $48C0); RomW(RO_CRITIC + 6, $4E75);
  RomW(RO_TIMERC, $F000 + H_TIMERC); RomW(RO_TIMERC + 2, $4E73);
  RomW(RO_ACIA, $F000 + H_ACIA); RomW(RO_ACIA + 2, $4E73);
  RomW(RO_MFPDEF, $F000 + H_MFPDEF); RomW(RO_MFPDEF + 2, $4E73);
  RomW(RO_MOUSE, $F000 + H_MOUSE); RomW(RO_MOUSE + 2, $4E75);
  RomW(RO_LINEA, $F000 + H_LINEA); RomW(RO_LINEA + 2, $4E73);
  { GEM_MUPB : magique, fin de la memoire de l'AES, entree de l'AES }
  RomL(RO_MUPB, -$789ABCDF); RomL(RO_MUPB + 4, M_TPA); RomL(RO_MUPB + 8, RomBase + RO_RESET);
  { fonctions de la ligne A appelees par la table (JSR) }
  For I := 0 To 15 Do
  Begin
    RomW(RO_LAFN + I * 4, $F000 + H_LAFN + I);
    RomW(RO_LAFN + I * 4 + 2, $4E75);
    RomL(RO_LATAB + I * 4, RomBase + RO_LAFN + I * 4);
  End;
  { exceptions fatales : un morceau par vecteur }
  For I := 0 To 63 Do
  Begin
    RomW(RO_CRASH + I * 4, $F000 + H_CRASH + I);
    RomW(RO_CRASH + I * 4 + 2, $4E73);
  End;
  { polices : formes de 256 caracteres de large }
  For I := 0 To 255 Do
    For O := 0 To 15 Do Rom^[RO_FONT16 + O * 256 + I] := Fnt16Dat[I * 16 + O];
  For I := 0 To 255 Do
    For O := 0 To 7 Do Rom^[RO_FONT8 + O * 256 + I] := Fnt8Dat[I * 8 + O];
  For I := 0 To 256 Do RomW(RO_FOFF + I * 2, I * 8);
  RomFont(RO_FHDR, 1, 8, 8, RO_FONT8, '6x6 system font', RO_FHDR + 96);
  RomFont(RO_FHDR + 96, 1, 9, 8, RO_FONT8, '8x8 system font', RO_FHDR + 192);
  RomFont(RO_FHDR + 192, 1, 10, 16, RO_FONT16, '8x16 system font', 0);
  RomL(RO_FPTR, RomBase + RO_FHDR);
  RomL(RO_FPTR + 4, RomBase + RO_FHDR + 96);
  RomL(RO_FPTR + 8, RomBase + RO_FHDR + 192);
  RomL(RO_FPTR + 12, 0);
End;

Function RomAdr(O : LongInt) : LongInt;
Begin
  RomAdr := RomBase + O;
End;

{ ---- resolution ---- }
Procedure ScrGeom;
Begin
  Case ShiftRes Of
    0 : Begin ScrW := 320; ScrH := 200; ScrPlanes := 4; ScrBpl := 160; End;
    1 : Begin ScrW := 640; ScrH := 200; ScrPlanes := 2; ScrBpl := 160; End;
  Else
    Begin ScrW := 640; ScrH := 400; ScrPlanes := 1; ScrBpl := 80; End;
  End;
End;

Function LogBase : LongInt;
Begin
  LogBase := SRL($44E);
End;

Function PhysBase : LongInt;
Begin
  PhysBase := (VBaseHi Shl 16) Or (VBaseMid Shl 8);
End;

Function CellH : LongInt;
Begin
  If ShiftRes = 2 Then CellH := 16 Else CellH := 8;
End;

Function ConCols : LongInt;
Begin
  ConCols := ScrW Div 8;
End;

Function ConRows : LongInt;
Begin
  ConRows := ScrH Div CellH;
End;

{ variables de la ligne A qui decrivent l'ecran et la console }
Procedure LaScreenVars;
Var H : LongInt;
Begin
  H := CellH;
  SWW(LA + LA_PLANES, ScrPlanes);
  SWW(LA + LA_WIDTH, ScrBpl);
  SWW(LA + LA_BYTES_LIN, ScrBpl);
  SWW(LA + LA_REZ_HZ, ScrW);
  SWW(LA + LA_REZ_VT, ScrH);
  SWW(LA + LA_CEL_HT, H);
  SWW(LA + LA_CEL_MX, ConCols - 1);
  SWW(LA + LA_CEL_MY, ConRows - 1);
  SWW(LA + LA_CEL_WR, ScrBpl * H);
  SWW(LA + LA_FNT_ND, 255); SWW(LA + LA_FNT_ST, 0); SWW(LA + LA_FNT_WD, 256);
  If H = 16 Then SWL(LA + LA_FNT_AD, RomAdr(RO_FONT16)) Else SWL(LA + LA_FNT_AD, RomAdr(RO_FONT8));
  SWL(LA + LA_OFF_AD, RomAdr(RO_FOFF));
  If H = 16 Then SWL(LA + LA_CUR_FONT, RomAdr(RO_FHDR + 192)) Else SWL(LA + LA_CUR_FONT, RomAdr(RO_FHDR + 96));
  SWL(LA + LA_DEF_FONT, SRL(LA + LA_CUR_FONT));
  { DEV_TAB : comme vq_extnd / v_opnwk }
  SWW(LA + LA_DEV_TAB, ScrW - 1);
  SWW(LA + LA_DEV_TAB + 2, ScrH - 1);
  SWW(LA + LA_DEV_TAB + 26, 1 Shl ScrPlanes);
  SWW(LA + LA_DEV_TAB + 78, 1 Shl ScrPlanes);
End;

{ ==================================================================== }
{ Console VT52                                                          }
{ ==================================================================== }

Function GlyphRow(C, Rw : LongInt) : LongInt;
Begin
  If CellH = 16 Then GlyphRow := Fnt16Dat[(C And 255) * 16 + Rw]
  Else GlyphRow := Fnt8Dat[(C And 255) * 8 + Rw];
End;

{ adresse de l'octet de la colonne de texte Cx, ligne de points Y, plan 0 }
Function CellAdr(Base, Cx, Y : LongInt) : LongInt;
Begin
  Case ScrPlanes Of
    4 : CellAdr := Base + Y * ScrBpl + (Cx Shr 1) * 8 + (Cx And 1);
    2 : CellAdr := Base + Y * ScrBpl + (Cx Shr 1) * 4 + (Cx And 1);
  Else
    CellAdr := Base + Y * ScrBpl + Cx;
  End;
End;

Procedure PutCell(Cx, Cy, C, Fg, Bg : LongInt);
Var Rw, H, A, Bits, P, V, Base : LongInt;
Begin
  H := CellH;
  Base := LogBase;
  For Rw := 0 To H - 1 Do
  Begin
    Bits := GlyphRow(C, Rw);
    A := CellAdr(Base, Cx, Cy * H + Rw);
    For P := 0 To ScrPlanes - 1 Do
    Begin
      V := 0;
      If ((Fg Shr P) And 1) <> 0 Then V := Bits;
      If ((Bg Shr P) And 1) <> 0 Then V := V Or (Not Bits And $FF);
      SWB(A + P * 2, V);
    End;
  End;
End;

Procedure XorCell(Cx, Cy : LongInt);
Var Rw, H, A, P, Base : LongInt;
Begin
  H := CellH;
  Base := LogBase;
  For Rw := 0 To H - 1 Do
  Begin
    A := CellAdr(Base, Cx, Cy * H + Rw);
    For P := 0 To ScrPlanes - 1 Do SWB(A + P * 2, SRB(A + P * 2) Xor $FF);
  End;
End;

Procedure ClearCells(Cx1, Cy1, Cx2, Cy2 : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Cy1 To Cy2 Do
    For X := Cx1 To Cx2 Do PutCell(X, Y, 32, ConFg, ConBg);
End;

Procedure CurHide;
Begin
  If ConCurShown Then
  Begin
    XorCell(ConX, ConY);
    ConCurShown := False;
  End;
End;

Procedure CurShow;
Begin
  If ConCurOn And Not ConCurShown And (ConHide = 0) Then
  Begin
    XorCell(ConX, ConY);
    ConCurShown := True;
  End;
  ConBlink := 30;
End;

Procedure ConSyncLa;
Begin
  SWW(LA + LA_CUR_CX, ConX);
  SWW(LA + LA_CUR_CY, ConY);
  SWW(LA + LA_COL_FG, ConFg);
  SWW(LA + LA_COL_BG, ConBg);
  SWL(LA + LA_CUR_AD, CellAdr(LogBase, ConX, ConY * CellH));
End;

{ deplace des lignes de texte (defilement) }
Procedure MoveRows(Src, Dst, N : LongInt);
Var Lb, Base, I : LongInt;
Begin
  If N <= 0 Then Exit;
  Lb := ScrBpl * CellH;
  Base := LogBase;
  If (Base < 0) Or (Base + ScrBpl * ScrH > RamSize) Then Exit;
  If Dst < Src Then
    For I := 0 To N * Lb - 1 Do Ram^[Base + Dst * Lb + I] := Ram^[Base + Src * Lb + I]
  Else
    For I := N * Lb - 1 DownTo 0 Do Ram^[Base + Dst * Lb + I] := Ram^[Base + Src * Lb + I];
End;

Procedure ConScrollUp;
Begin
  MoveRows(1, 0, ConRows - 1);
  ClearCells(0, ConRows - 1, ConCols - 1, ConRows - 1);
End;

Procedure ConLF;
Begin
  If ConY < ConRows - 1 Then Inc(ConY) Else ConScrollUp;
End;

Procedure ConReset;
Begin
  ConX := 0; ConY := 0;
  ConFg := (1 Shl ScrPlanes) - 1; ConBg := 0;
  ConRev := False; ConWrap := True; ConEsc := 0;
  ConCurShown := False;
  ConSyncLa;
End;

Procedure ConClear;
Begin
  CurHide;
  ClearCells(0, 0, ConCols - 1, ConRows - 1);
  ConX := 0; ConY := 0;
End;

Procedure ConRawChar(C : LongInt);
Var Fg, Bg : LongInt;
Begin
  If ConX >= ConCols Then
  Begin
    If ConWrap Then
    Begin
      ConX := 0;
      ConLF;
    End
    Else ConX := ConCols - 1;
  End;
  Fg := ConFg; Bg := ConBg;
  If ConRev Then Begin Fg := ConBg; Bg := ConFg; End;
  PutCell(ConX, ConY, C, Fg, Bg);
  Inc(ConX);
  If (ConX >= ConCols) And Not ConWrap Then ConX := ConCols - 1;
End;

Procedure Bell;
Begin
  { carillon : une note breve sur la voie A du YM2149 }
  If (SRB($484) And 4) = 0 Then Exit;
  PsgSet(0, $80); PsgSet(1, 0); PsgSet(7, (PsgReg[7] And $F8) Or 6);
  PsgSet(8, 13);
  SndPtr := 0; SndDelay := 8; SndLoopReg := -2;
End;

Procedure ConOut(C : LongInt);
Var I : LongInt;
Begin
  C := C And $FF;
  CurHide;
  Case ConEsc Of
    1 : Begin
          ConEsc := 0;
          Case Chr(C) Of
            'A' : If ConY > 0 Then Dec(ConY);
            'B' : If ConY < ConRows - 1 Then Inc(ConY);
            'C' : If ConX < ConCols - 1 Then Inc(ConX);
            'D' : If ConX > 0 Then Dec(ConX);
            'E' : ConClear;
            'H' : Begin ConX := 0; ConY := 0; End;
            'I' : If ConY > 0 Then Dec(ConY) Else
                  Begin
                    MoveRows(0, 1, ConRows - 1);
                    ClearCells(0, 0, ConCols - 1, 0);
                  End;
            'J' : Begin
                    ClearCells(ConX, ConY, ConCols - 1, ConY);
                    If ConY < ConRows - 1 Then ClearCells(0, ConY + 1, ConCols - 1, ConRows - 1);
                  End;
            'K' : ClearCells(ConX, ConY, ConCols - 1, ConY);
            'L' : Begin
                    MoveRows(ConY, ConY + 1, ConRows - 1 - ConY);
                    ClearCells(0, ConY, ConCols - 1, ConY);
                    ConX := 0;
                  End;
            'M' : Begin
                    MoveRows(ConY + 1, ConY, ConRows - 1 - ConY);
                    ClearCells(0, ConRows - 1, ConCols - 1, ConRows - 1);
                    ConX := 0;
                  End;
            'Y' : ConEsc := 2;
            'b' : ConEsc := 4;
            'c' : ConEsc := 5;
            'd' : Begin
                    If ConY > 0 Then ClearCells(0, 0, ConCols - 1, ConY - 1);
                    ClearCells(0, ConY, ConX, ConY);
                  End;
            'e' : ConCurOn := True;
            'f' : ConCurOn := False;
            'j' : Begin ConSavX := ConX; ConSavY := ConY; End;
            'k' : Begin ConX := ConSavX; ConY := ConSavY; End;
            'l' : Begin ClearCells(0, ConY, ConCols - 1, ConY); ConX := 0; End;
            'o' : ClearCells(0, ConY, ConX, ConY);
            'p' : ConRev := True;
            'q' : ConRev := False;
            'v' : ConWrap := True;
            'w' : ConWrap := False;
          End;
        End;
    2 : Begin ConArg := C - 32; ConEsc := 3; End;
    3 : Begin
          ConEsc := 0;
          ConY := MaxL(0, MinL(ConRows - 1, ConArg));
          ConX := MaxL(0, MinL(ConCols - 1, C - 32));
        End;
    4 : Begin ConFg := C And ((1 Shl ScrPlanes) - 1); ConEsc := 0; End;
    5 : Begin ConBg := C And ((1 Shl ScrPlanes) - 1); ConEsc := 0; End;
  Else
    Case C Of
      7 : Bell;
      8 : If ConX > 0 Then Dec(ConX);
      9 : Begin
            I := (ConX + 8) And Not 7;
            If I >= ConCols Then I := ConCols - 1;
            ConX := I;
          End;
      10, 11, 12 : ConLF;
      13 : ConX := 0;
      27 : ConEsc := 1;
    Else
      If C >= 32 Then ConRawChar(C);
    End;
  End;
  If ConX >= ConCols Then
  Begin
    If Not ConWrap Then ConX := ConCols - 1;
  End;
  ConSyncLa;
  CurShow;
End;

Procedure ConStr(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ConOut(Ord(S[I]));
End;

{ ==================================================================== }
{ Clavier : tampon IOREC, tables, touches de l'hote                     }
{ ==================================================================== }

Procedure KbdPut(V : LongInt);
Var Tl, Sz : LongInt;
Begin
  Sz := SRW(M_IOREC + 4);
  If Sz <= 0 Then Exit;
  Tl := SRW(M_IOREC + 8) + 4;
  If Tl >= Sz Then Tl := 0;
  If Tl = SRW(M_IOREC + 6) Then Exit;      { plein }
  If (SRB($484) And 8) <> 0 Then V := (V And $FFFFFF) Or (SRB(M_KBSHIFT) Shl 24);
  SWL(SRL(M_IOREC) + Tl, V);
  SWW(M_IOREC + 8, Tl);
End;

Function KbdAvail : Boolean;
Begin
  KbdAvail := SRW(M_IOREC + 6) <> SRW(M_IOREC + 8);
End;

Function KbdGet : LongInt;
Var Hd, Sz : LongInt;
Begin
  KbdGet := 0;
  If Not KbdAvail Then Exit;
  Sz := SRW(M_IOREC + 4);
  Hd := SRW(M_IOREC + 6) + 4;
  If Hd >= Sz Then Hd := 0;
  SWW(M_IOREC + 6, Hd);
  KbdGet := SRL(SRL(M_IOREC) + Hd);
End;

Procedure KbdFlush;
Begin
  SWW(M_IOREC + 6, SRW(M_IOREC + 8));
End;

{ caractere tape sur le clavier de l'hote, associe a un code de balayage }
Procedure HostChar(Sc, Ch : LongInt);
Var N : LongInt;
Begin
  N := (HostChH + 1) And 63;
  If N = HostChT Then Exit;
  HostChQ[HostChH] := (Sc Shl 8) Or (Ch And $FF);
  HostChH := N;
End;

Function HostCharFor(Sc : LongInt) : LongInt;
Var V : LongInt;
Begin
  HostCharFor := -1;
  While HostChT <> HostChH Do
  Begin
    V := HostChQ[HostChT];
    HostChT := (HostChT + 1) And 63;
    If (V Shr 8) = Sc Then
    Begin
      HostCharFor := V And $FF;
      Exit;
    End;
  End;
End;

Procedure KeyTables;
Var I : LongInt;
Begin
  For I := 0 To 127 Do
  Begin
    SWB(M_KTAB + I, Ord(KUnshift[I + 1]));
    SWB(M_KTAB + 128 + I, Ord(KShift[I + 1]));
    If (KUnshift[I + 1] >= 'a') And (KUnshift[I + 1] <= 'z') Then
      SWB(M_KTAB + 256 + I, Ord(KUnshift[I + 1]) - 32)
    Else SWB(M_KTAB + 256 + I, Ord(KUnshift[I + 1]));
  End;
  SWL(M_KTAB + 400, M_KTAB);
  SWL(M_KTAB + 404, M_KTAB + 128);
  SWL(M_KTAB + 408, M_KTAB + 256);
End;

{ code de balayage enfonce : produit le caractere dans le tampon }
Procedure KeyMake(Sc : LongInt);
Var Sh, A, Code, H : LongInt;
Begin
  Sh := SRB(M_KBSHIFT);
  Case Sc Of
    $2A : Begin SWB(M_KBSHIFT, Sh Or 2); Exit; End;
    $36 : Begin SWB(M_KBSHIFT, Sh Or 1); Exit; End;
    $1D : Begin SWB(M_KBSHIFT, Sh Or 4); Exit; End;
    $38 : Begin SWB(M_KBSHIFT, Sh Or 8); Exit; End;
    $3A : Begin SWB(M_KBSHIFT, Sh Xor 16); Exit; End;
  End;
  H := HostCharFor(Sc);
  If (Sh And 3) <> 0 Then A := SRB(SRL(M_KTAB + 404) + Sc)
  Else If (Sh And 16) <> 0 Then A := SRB(SRL(M_KTAB + 408) + Sc)
  Else A := SRB(SRL(M_KTAB + 400) + Sc);
  If (H > 0) And ((Sh And 8) = 0) Then A := H;
  Code := Sc;
  If (Sh And 4) <> 0 Then
  Begin
    If (A >= $40) And (A < $80) Then A := A And $1F
    Else If Sc = $47 Then Code := $77
    Else If Sc = $4B Then Code := $73
    Else If Sc = $4D Then Code := $74;
  End;
  If (Sh And 8) <> 0 Then
  Begin
    If (Sc >= 2) And (Sc <= 13) Then Code := Sc + $76;
    A := 0;
  End;
  If (Sh And 3) <> 0 Then
    If (Sc >= $3B) And (Sc <= $44) Then Code := Sc + $19;
  KbdPut((Code Shl 16) Or (A And $FF));
  { cliquetis et repetition }
  KeyHeldSc := Sc;
  KeyHeldCode := (Code Shl 16) Or (A And $FF);
  KeyRepDelay := SRB(M_KBDV + 37);
  If KeyRepDelay = 0 Then KeyRepDelay := 15;
End;

Procedure KeyBreak(Sc : LongInt);
Var Sh : LongInt;
Begin
  Sh := SRB(M_KBSHIFT);
  Case Sc Of
    $2A : SWB(M_KBSHIFT, Sh And Not 2);
    $36 : SWB(M_KBSHIFT, Sh And Not 1);
    $1D : SWB(M_KBSHIFT, Sh And Not 4);
    $38 : SWB(M_KBSHIFT, Sh And Not 8);
  End;
  If Sc = KeyHeldSc Then KeyHeldSc := 0;
End;

{ ==================================================================== }
{ Souris du GEM et appels des vecteurs des programmes                   }
{ ==================================================================== }

Procedure CallCpuA0(Adr, A0 : LongInt);
Var C : TCtx;
Begin
  If (Adr = 0) Or AbortAll Then Exit;
  CtxSave(C);
  R[8] := A0;
  R[15] := (R[15] - 64) And Not 1;
  Push32(A0);
  Push32(RomRet);
  PC := Adr;
  CpuStop := False;
  RunNested;
  CtxLoad(C);
End;

{ appelle une routine de l'utilisateur avec D0, D1 ; rend D0, D1 }
Procedure CallCpuD(Adr : LongInt; Var D0, D1 : LongInt);
Var C : TCtx;
Begin
  If (Adr = 0) Or AbortAll Then Exit;
  CtxSave(C);
  R[0] := D0; R[1] := D1;
  R[15] := (R[15] - 64) And Not 1;
  Push32(RomRet);
  PC := Adr;
  CpuStop := False;
  RunNested;
  D0 := R[0]; D1 := R[1];
  CtxLoad(C);
End;

Var
  VexButv, VexMotv, VexCurv, VexTimv : LongInt;   { vecteurs du VDI (0 : aucun) }

Procedure GemMouseMoveTo(X, Y : LongInt);
Var D0, D1 : LongInt;
Begin
  X := MaxL(0, MinL(ScrW - 1, X));
  Y := MaxL(0, MinL(ScrH - 1, Y));
  If VexMotv <> 0 Then
  Begin
    D0 := X; D1 := Y;
    CallCpuD(VexMotv, D0, D1);
    X := MaxL(0, MinL(ScrW - 1, Sx16(D0)));
    Y := MaxL(0, MinL(ScrH - 1, Sx16(D1)));
  End;
  GemMx := X; GemMy := Y;
  SWW(LA + LA_GCURX, X); SWW(LA + LA_GCURY, Y);
  SWW(LA + LA_CUR_X, X); SWW(LA + LA_CUR_Y, Y);
  If VexCurv <> 0 Then
  Begin
    D0 := X; D1 := Y;
    CallCpuD(VexCurv, D0, D1);
  End;
End;

Procedure GemButtons(B : LongInt);
Var D0, D1 : LongInt;
Begin
  If VexButv <> 0 Then
  Begin
    D0 := B; D1 := 0;
    CallCpuD(VexButv, D0, D1);
    B := D0 And 3;
  End;
  If (B And 1) <> 0 Then
    If (GemMb And 1) = 0 Then Inc(GemClicks);
  GemMb := B;
  SWW(LA + LA_MOUSE_BT, B);
End;

{ vecteur de la souris par defaut : paquet relatif en A0 }
Procedure HMouse;
Var A, H, Dx, Dy, B : LongInt;
Begin
  A := R[8];
  H := SRB(A);
  If (H And $FC) <> $F8 Then Exit;
  Dx := Sx8(SRB(A + 1)); Dy := Sx8(SRB(A + 2));
  If (Dx <> 0) Or (Dy <> 0) Then GemMouseMoveTo(GemMx + Dx, GemMy + Dy);
  B := 0;
  If (H And 2) <> 0 Then B := B Or 1;
  If (H And 1) <> 0 Then B := B Or 2;
  If B <> GemMb Then GemButtons(B);
End;

{ ==================================================================== }
{ Interruptions du clavier (ACIA), de la minuterie C et du VBL          }
{ ==================================================================== }

Procedure IkbdPacketDone;
Var H, V : LongInt;
Begin
  H := KbdPkt[0];
  Case H Of
    $F8..$FB :
      Begin
        For V := 0 To 2 Do SWB(M_MPKT + V, KbdPkt[V]);
        CallCpuA0(SRL(M_KBDV + 16), M_MPKT);
      End;
    $F7 :
      Begin
        For V := 0 To 5 Do SWB(M_MPKT + V, KbdPkt[V]);
        CallCpuA0(SRL(M_KBDV + 16), M_MPKT);
      End;
    $FE, $FF :
      Begin
        SWB(M_JPKT, H); SWB(M_JPKT + 1 + (H - $FE), KbdPkt[1]);
        CallCpuA0(SRL(M_KBDV + 24), M_JPKT);
      End;
    $FD :
      Begin
        SWB(M_JPKT, H); SWB(M_JPKT + 1, KbdPkt[1]); SWB(M_JPKT + 2, KbdPkt[2]);
        CallCpuA0(SRL(M_KBDV + 24), M_JPKT);
      End;
    $FC :
      Begin
        For V := 0 To 6 Do SWB(M_SPKT + V, KbdPkt[V]);
        CallCpuA0(SRL(M_KBDV + 20), M_SPKT);
      End;
    $F6 :
      Begin
        For V := 0 To 7 Do SWB(M_SPKT + V, KbdPkt[V]);
        CallCpuA0(SRL(M_KBDV + 12), M_SPKT);
      End;
  End;
End;

Procedure IkbdByte(B : LongInt);
Begin
  If KbdPktLen > 0 Then
  Begin
    KbdPkt[KbdPktN] := B;
    Inc(KbdPktN);
    If KbdPktN >= KbdPktLen Then
    Begin
      KbdPktLen := 0;
      IkbdPacketDone;
    End;
    Exit;
  End;
  If B >= $F6 Then
  Begin
    KbdPkt[0] := B; KbdPktN := 1;
    Case B Of
      $F6 : KbdPktLen := 8;
      $F7 : KbdPktLen := 6;
      $F8..$FB : KbdPktLen := 3;
      $FC : KbdPktLen := 7;
      $FD : KbdPktLen := 3;
      $FE, $FF : KbdPktLen := 2;
    End;
    Exit;
  End;
  If (B And $80) = 0 Then KeyMake(B) Else KeyBreak(B And $7F);
End;

{ interruption de l'ACIA du clavier (canal 6 du MFP) }
Procedure HAcia;
Var B : LongInt;
Begin
  While (AciaStat And 1) <> 0 Do
  Begin
    B := AciaRx;
    AciaStat := AciaStat And Not $81;
    IkbdByte(B);
  End;
  MfpR[8] := MfpR[8] And Not $40;
  MfpUpdateIrq;
End;

{ etape du son de Dosound (50 fois par seconde) }
Procedure DosoundTick;
Var C, V, N : LongInt;
Begin
  If SndPtr = 0 Then
  Begin
    If SndDelay > 0 Then
    Begin
      Dec(SndDelay);
      If (SndDelay = 0) And (SndLoopReg = -2) Then
      Begin
        PsgSet(8, 0);
        SndLoopReg := -1;
      End;
    End;
    Exit;
  End;
  If SndDelay > 0 Then
  Begin
    Dec(SndDelay);
    Exit;
  End;
  N := 0;
  While (SndPtr <> 0) And (N < 200) Do
  Begin
    Inc(N);
    C := SRB(SndPtr);
    If C < 16 Then
    Begin
      PsgSet(C, SRB(SndPtr + 1));
      SndPtr := SndPtr + 2;
    End
    Else If C = $80 Then
    Begin
      SndTemp := SRB(SndPtr + 1);
      SndPtr := SndPtr + 2;
    End
    Else If C = $81 Then
    Begin
      SndLoopReg := SRB(SndPtr + 1) And 15;
      SndLoopInc := Sx8(SRB(SndPtr + 2));
      SndLoopEnd := SRB(SndPtr + 3);
      SndPtr := SndPtr + 4;
      PsgSet(SndLoopReg, SndTemp);
      If SndTemp = SndLoopEnd Then Continue;
      SndTemp := (SndTemp + SndLoopInc) And $FF;
      SndPtr := SndPtr - 4;
      Exit;
    End
    Else
    Begin
      V := SRB(SndPtr + 1);
      SndPtr := SndPtr + 2;
      If V = 0 Then
      Begin
        SndPtr := 0;
        Exit;
      End;
      SndDelay := V - 1;
      Exit;
    End;
  End;
End;

{ minuterie C : 200 Hz }
Procedure HTimerC;
Var Ms, V : LongInt;
Begin
  SWL($4BA, SRL($4BA) + 1);
  MfpR[8] := MfpR[8] And Not $20;
  MfpUpdateIrq;
  Inc(TickC);
  If (TickC And 3) <> 0 Then Exit;
  DosoundTick;
  { repetition des touches }
  If (KeyHeldSc <> 0) And ((SRB($484) And 2) <> 0) Then
  Begin
    Dec(KeyRepDelay);
    If KeyRepDelay <= 0 Then
    Begin
      V := SRB(M_KBDV + 38);
      If V = 0 Then V := 2;
      KeyRepDelay := V;
      KbdPut(KeyHeldCode);
    End;
  End;
  V := SRL($400);
  If V <> RomAdr(RO_RTS) Then
  Begin
    Ms := SRW($442);
    R[15] := R[15] - 2;
    SWW(R[15], Ms);
    CallCpuA0(V, 0);
    R[15] := R[15] + 2;
  End;
  { vecteur de minuterie du VDI (vex_timv) }
  If VexTimv <> 0 Then CallCpuA0(VexTimv, 0);
End;

Procedure HVbl;
Var N, I, A : LongInt;
Begin
  SWL($466, SRL($466) + 1);
  If SRW($452) = 0 Then Exit;
  SWL($462, SRL($462) + 1);
  { changement d'ecran demande par Setscreen / Setpalette }
  If SRL($45E) <> 0 Then
  Begin
    A := SRL($45E);
    VBaseHi := (A Shr 16) And $FF; VBaseMid := (A Shr 8) And $FF;
    SWL($45E, 0);
  End;
  If SRL($45A) <> 0 Then
  Begin
    A := SRL($45A);
    For I := 0 To 15 Do Pal[I] := SRW(A + I * 2) And $777;
    PalDirty := True;
    SWL($45A, 0);
  End;
  { clignotement du curseur de la console }
  If ConCurOn And (ConHide = 0) Then
  Begin
    Dec(ConBlink);
    If ConBlink <= 0 Then
    Begin
      ConBlink := 30;
      XorCell(ConX, ConY);
      ConCurShown := Not ConCurShown;
    End;
  End;
  { file des routines VBL }
  N := SRW($454);
  A := SRL($456);
  If (N > 0) And (N < 64) And (A <> 0) Then
    For I := 0 To N - 1 Do
      If SRL(A + I * 4) <> 0 Then CallCpuA0(SRL(A + I * 4), 0);
End;

{ ==================================================================== }
{ Exceptions fatales : bombes                                           }
{ ==================================================================== }

Procedure KillCurrent(Code : LongInt); Forward;

Const
  BombImg : Array[0..15] Of LongInt = ($0600, $2900, $0080, $4840, $11F0, $01F0, $07FC, $0FFE,
                                       $0FFE, $1FFF, $1FEF, $0FEE, $0FDE, $07FC, $03F8, $00E0);

Procedure DrawBombs(N : LongInt);
Var I, Y, A, P, Base, V, Ww : LongInt;
Begin
  Base := LogBase;
  If (Base < 0) Or (Base + 32000 > RamSize) Then Exit;
  If N > 12 Then N := 12;
  For I := 0 To N - 1 Do
    For Y := 0 To 15 Do
    Begin
      V := BombImg[Y];
      Case ScrPlanes Of
        4 : Begin
              A := Base + (ScrH Div 2 - 8 + Y) * ScrBpl + I * 8;
              For P := 0 To 3 Do SWW(A + P * 2, V);
            End;
        2 : Begin
              A := Base + (ScrH Div 2 - 8 + Y) * ScrBpl + I * 4;
              For P := 0 To 1 Do SWW(A + P * 2, V);
            End;
      Else
        Begin
          Ww := (ScrH Div 2 - 8 + Y) * ScrBpl + I * 2;
          SWW(Base + Ww, V);
        End;
      End;
    End;
End;

Procedure HCrash(Vec : LongInt);
Begin
  Log('Exception ' + IStr(Vec) + ' a ' + HexL(SRL(R[15] + 2)) + ' (PC ' + HexL(OpPC) + ')');
  CpuMsg := 'Exception ' + IStr(Vec);
  DrawBombs(Vec);
  KillCurrent(-1);
End;

{ ==================================================================== }
{ Lecteurs du ST : C: = repertoire de l'hote, A: et B: = images de      }
{ disquettes (.ST, .MSA) en FAT12                                       }
{ ==================================================================== }

Const
  E_OK = 0;  ERROR = -1;  EDRVNR = -2;  EWRPRO = -13;  EFILNF = -33;  EPTHNF = -34;
  ENHNDL = -35;  EACCDN = -36;  EIHNDL = -37;  ENSMEM = -39;  EIMBA = -40;
  EDRIVE = -46;  ENSAME = -48;  ENMFIL = -49;  ERANGE = -64;  EINTRN = -65;
  EPLFMT = -66;  EGSBF = -67;

  MaxFo = 48;
  MaxDirE = 400;

Type
  TDisk = Record
    Img : PBytes;
    Size, Bps, Spc, Res, NFats, NDirs, NSects, Spf, Spt, Sides : LongInt;
    RootSec, DataSec, NClus : LongInt;
    Present, Dirty, Prot, IsMsa, Changed : Boolean;
    Path : String;
  End;

  TFo = Record
    Used : Boolean;
    Drv, Kind : LongInt;                 { Kind : 1 hote, 2 FAT }
    HH : LongInt;
    Pos, Size, First, EntOff : LongInt;
    Wr : Boolean;
    Owner : LongInt;
    Name : String[80];
  End;

  TDirE = Record
    Name : String[12];
    Attr, Time, Date, Size : LongInt;
  End;
  TDirList = Array[0..MaxDirE - 1] Of TDirE;
  PDirList = ^TDirList;

Var
  Disk : Array[0..1] Of TDisk;
  HostRoot : String;
  CurDrv : LongInt;
  CurDir : Array[0..25] Of String[100];
  Fo : Array[0..MaxFo - 1] Of TFo;
  DirTmp : PDirList;
  DirTmpN : LongInt;

{ ---------------------------------------------------------- chemins }

Function DrvOk(D : LongInt) : Boolean;
Begin
  If (D = 0) Or (D = 1) Then DrvOk := Disk[D].Present
  Else DrvOk := D = 2;
End;

Function DrvBits : LongInt;
Var V : LongInt;
Begin
  V := 4 Or 1;
  If Disk[1].Present Then V := V Or 2;
  DrvBits := V;
End;

{ chemin du ST -> lecteur et chemin absolu en majuscules ("\DIR\FIC.EXT") }
Function StNorm(P : String; Var Drv : LongInt) : String;
Var S, C, R : String; I : LongInt;
Begin
  P := UpStr(Trim(P));
  For I := 1 To Length(P) Do If P[I] = '/' Then P[I] := '\';
  Drv := CurDrv;
  If (Length(P) >= 2) And (P[2] = ':') Then
  Begin
    Drv := Ord(P[1]) - 65;
    Delete(P, 1, 2);
  End;
  If (Drv < 0) Or (Drv > 25) Then Drv := CurDrv;
  If (P = '') Or (P[1] <> '\') Then S := CurDir[Drv] + '\' + P Else S := P;
  R := '';
  I := 1;
  While I <= Length(S) Do
  Begin
    C := '';
    While (I <= Length(S)) And (S[I] <> '\') Do
    Begin
      C := C + S[I];
      Inc(I);
    End;
    Inc(I);
    If (C = '') Or (C = '.') Then Continue;
    If C = '..' Then
    Begin
      While (R <> '') And (R[Length(R)] <> '\') Do Delete(R, Length(R), 1);
      If R <> '' Then Delete(R, Length(R), 1);
    End
    Else R := R + '\' + C;
  End;
  StNorm := R;
End;

Function PathDir(P : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '\') Do Dec(I);
  If I > 0 Then PathDir := Copy(P, 1, I - 1) Else PathDir := '';
End;

Function PathName(P : String) : String;
Var I : LongInt;
Begin
  I := Length(P);
  While (I > 0) And (P[I] <> '\') And (P[I] <> ':') And (P[I] <> '/') Do Dec(I);
  PathName := Copy(P, I + 1, 255);
End;

Function HostPathOf(P : String) : String;
Var I : LongInt; S : String;
Begin
  S := HostRoot + P;
  {$IFNDEF OS2PC}
  For I := 1 To Length(S) Do If S[I] = '\' Then S[I] := '/';
  {$ENDIF}
  If S = '' Then S := '.';
  HostPathOf := S;
  If I = 0 Then ;
End;

{ fichier de C: en lecture seule (copie du CD d'OS2-Zero) : l'attribut
  est retire avant une ecriture, un effacement ou un changement de nom }
Procedure HostWritable(N : String);
Var A : LongInt;
Begin
  A := HGetAttr(N);
  If (A >= 0) And ((A And 1) <> 0) And ((A And $10) = 0) Then HSetAttr(N, A And Not 1);
End;

Function ValidName83(N : String) : Boolean;
Var P, I : LongInt;
Begin
  ValidName83 := False;
  If (N = '') Or (N = '.') Or (N = '..') Then Exit;
  P := Pos('.', N);
  If P = 0 Then
  Begin
    If Length(N) > 8 Then Exit;
  End
  Else
  Begin
    If (P > 9) Or (P = 1) Or (Length(N) - P > 3) Then Exit;
    For I := P + 1 To Length(N) Do If N[I] = '.' Then Exit;
  End;
  For I := 1 To Length(N) Do If (N[I] <= ' ') Or (Pos(N[I], '*?"/\[]|<>+=;,:') > 0) Then Exit;
  ValidName83 := True;
End;

{ correspondance d'un nom avec un motif GEMDOS ("*.*", "A?C.PRG") }
Function MatchPart(N, M : String) : Boolean;
Var I : LongInt;
Begin
  MatchPart := True;
  For I := 1 To Length(M) Do
  Begin
    If M[I] = '*' Then Exit;
    If I > Length(N) Then
    Begin
      If M[I] <> '?' Then MatchPart := False;
      Continue;
    End;
    If (M[I] <> '?') And (M[I] <> N[I]) Then
    Begin
      MatchPart := False;
      Exit;
    End;
  End;
  If Length(N) > Length(M) Then MatchPart := False;
End;

Function WildMatch(N, M : String) : Boolean;
Var Nn, Ne, Mn, Me : String; P : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  If (M = '*.*') Or (M = '*') Then
  Begin
    WildMatch := True;
    Exit;
  End;
  P := Pos('.', N);
  If P > 0 Then Begin Nn := Copy(N, 1, P - 1); Ne := Copy(N, P + 1, 3); End Else Begin Nn := N; Ne := ''; End;
  P := Pos('.', M);
  If P > 0 Then Begin Mn := Copy(M, 1, P - 1); Me := Copy(M, P + 1, 3); End Else Begin Mn := M; Me := ''; End;
  WildMatch := MatchPart(Nn, Mn) And MatchPart(Ne, Me);
End;

{ ---------------------------------------------------------- FAT12 }

Function DkW(Var D : TDisk; O : LongInt) : LongInt;
Begin
  DkW := D.Img^[O] Or (LongInt(D.Img^[O + 1]) Shl 8);
End;

Procedure DkSetW(Var D : TDisk; O, V : LongInt);
Begin
  D.Img^[O] := V And $FF;
  D.Img^[O + 1] := (V Shr 8) And $FF;
End;

Function DkL(Var D : TDisk; O : LongInt) : LongInt;
Begin
  DkL := DkW(D, O) Or (DkW(D, O + 2) Shl 16);
End;

Procedure DkSetL(Var D : TDisk; O, V : LongInt);
Begin
  DkSetW(D, O, V And $FFFF);
  DkSetW(D, O + 2, (V Shr 16) And $FFFF);
End;

Function DkGeom(Var D : TDisk) : Boolean;
Begin
  DkGeom := False;
  D.Bps := DkW(D, 11); D.Spc := D.Img^[13]; D.Res := DkW(D, 14); D.NFats := D.Img^[16];
  D.NDirs := DkW(D, 17); D.NSects := DkW(D, 19); D.Spf := DkW(D, 22); D.Spt := DkW(D, 24);
  D.Sides := DkW(D, 26);
  If (D.Bps <> 512) Or (D.Spc < 1) Or (D.NFats < 1) Or (D.Spf < 1) Then
  Begin
    { secteur d'amorce sans BPB : on devine d'apres la taille }
    D.Bps := 512; D.Spc := 2; D.Res := 1; D.NFats := 2; D.NDirs := 112;
    D.NSects := D.Size Div 512; D.Spf := 5; D.Spt := 9;
    If D.NSects <= 720 Then D.Sides := 1 Else D.Sides := 2;
  End;
  If D.Res < 1 Then D.Res := 1;
  If D.NSects = 0 Then D.NSects := D.Size Div 512;
  If D.NSects * 512 > D.Size Then D.NSects := D.Size Div 512;
  D.RootSec := D.Res + D.NFats * D.Spf;
  D.DataSec := D.RootSec + (D.NDirs * 32 + 511) Div 512;
  D.NClus := (D.NSects - D.DataSec) Div D.Spc;
  DkGeom := D.NClus > 0;
End;

Function FatGet(Var D : TDisk; C : LongInt) : LongInt;
Var O, V : LongInt;
Begin
  O := D.Res * 512 + (C * 3) Div 2;
  V := DkW(D, O);
  If Odd(C) Then FatGet := V Shr 4 Else FatGet := V And $FFF;
End;

Procedure FatSet(Var D : TDisk; C, V : LongInt);
Var O, W, F : LongInt;
Begin
  For F := 0 To D.NFats - 1 Do
  Begin
    O := (D.Res + F * D.Spf) * 512 + (C * 3) Div 2;
    W := DkW(D, O);
    If Odd(C) Then W := (W And $000F) Or ((V And $FFF) Shl 4)
    Else W := (W And $F000) Or (V And $FFF);
    DkSetW(D, O, W);
  End;
  D.Dirty := True;
End;

Function ClusOfs(Var D : TDisk; C : LongInt) : LongInt;
Begin
  ClusOfs := (D.DataSec + (C - 2) * D.Spc) * 512;
End;

Function FatFree(Var D : TDisk) : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  For C := 2 To D.NClus + 1 Do If FatGet(D, C) = 0 Then Inc(N);
  FatFree := N;
End;

Function FatAlloc(Var D : TDisk) : LongInt;
Var C, I : LongInt;
Begin
  FatAlloc := 0;
  For C := 2 To D.NClus + 1 Do
    If FatGet(D, C) = 0 Then
    Begin
      FatSet(D, C, $FFF);
      For I := 0 To D.Spc * 512 - 1 Do D.Img^[ClusOfs(D, C) + I] := 0;
      FatAlloc := C;
      Exit;
    End;
End;

Procedure FatFreeChain(Var D : TDisk; C : LongInt);
Var N, K : LongInt;
Begin
  K := 0;
  While (C >= 2) And (C < $FF0) And (K < 4096) Do
  Begin
    N := FatGet(D, C);
    FatSet(D, C, 0);
    C := N;
    Inc(K);
  End;
End;

{ position (octet) de l'entree Idx du repertoire Dc (0 : racine) ; -1 a la fin }
Function DirSlot(Var D : TDisk; Dc, Idx : LongInt; Grow : Boolean) : LongInt;
Var Per, C, K, N, I : LongInt;
Begin
  DirSlot := -1;
  If Dc = 0 Then
  Begin
    If Idx < D.NDirs Then DirSlot := D.RootSec * 512 + Idx * 32;
    Exit;
  End;
  Per := D.Spc * 512 Div 32;
  C := Dc;
  K := Idx Div Per;
  I := 0;
  While K > 0 Do
  Begin
    N := FatGet(D, C);
    If (N < 2) Or (N >= $FF0) Then
    Begin
      If Not Grow Then Exit;
      N := FatAlloc(D);
      If N = 0 Then Exit;
      FatSet(D, C, N);
    End;
    C := N;
    Dec(K);
    Inc(I);
    If I > 4096 Then Exit;
  End;
  DirSlot := ClusOfs(D, C) + (Idx Mod Per) * 32;
End;

Function Name11(N : String) : String;
Var S : String; P, I : LongInt;
Begin
  S := '           ';
  P := Pos('.', N);
  If P = 0 Then P := Length(N) + 1;
  For I := 1 To MinL(8, P - 1) Do S[I] := N[I];
  For I := 1 To MinL(3, Length(N) - P) Do S[8 + I] := N[P + I];
  Name11 := S;
End;

Function EntName(Var D : TDisk; O : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To 7 Do If D.Img^[O + I] <> 32 Then S := S + Chr(D.Img^[O + I]);
  If D.Img^[O + 8] <> 32 Then
  Begin
    S := S + '.';
    For I := 8 To 10 Do If D.Img^[O + I] <> 32 Then S := S + Chr(D.Img^[O + I]);
  End;
  EntName := S;
End;

Function DirFind(Var D : TDisk; Dc : LongInt; N : String) : LongInt;
Var I, O : LongInt; N11 : String;
Begin
  DirFind := -1;
  N11 := Name11(N);
  I := 0;
  Repeat
    O := DirSlot(D, Dc, I, False);
    If O < 0 Then Exit;
    If D.Img^[O] = 0 Then Exit;
    If (D.Img^[O] <> $E5) And ((D.Img^[O + 11] And 8) = 0) Then
      If Name11(EntName(D, O)) = N11 Then
      Begin
        DirFind := O;
        Exit;
      End;
    Inc(I);
  Until I > 4096;
End;

{ repertoire (cluster) d'un chemin "\A\B" ; -1 si absent }
Function DirOfPath(Var D : TDisk; P : String) : LongInt;
Var C, I, O : LongInt; S : String;
Begin
  C := 0;
  I := 1;
  While I <= Length(P) Do
  Begin
    If P[I] = '\' Then Inc(I);
    S := '';
    While (I <= Length(P)) And (P[I] <> '\') Do
    Begin
      S := S + P[I];
      Inc(I);
    End;
    If S = '' Then Continue;
    O := DirFind(D, C, S);
    If (O < 0) Or ((D.Img^[O + 11] And $10) = 0) Then
    Begin
      DirOfPath := -1;
      Exit;
    End;
    C := DkW(D, O + 26);
  End;
  DirOfPath := C;
End;

Function DirNewSlot(Var D : TDisk; Dc : LongInt) : LongInt;
Var I, O : LongInt;
Begin
  DirNewSlot := -1;
  I := 0;
  Repeat
    O := DirSlot(D, Dc, I, True);
    If O < 0 Then Exit;
    If (D.Img^[O] = 0) Or (D.Img^[O] = $E5) Then
    Begin
      DirNewSlot := O;
      Exit;
    End;
    Inc(I);
  Until I > 4096;
End;

Procedure EntInit(Var D : TDisk; O : LongInt; N : String; Attr, Clus : LongInt);
Var I, Tm, Dt : LongInt; N11 : String;
Begin
  N11 := Name11(N);
  For I := 0 To 10 Do D.Img^[O + I] := Ord(N11[I + 1]);
  If N = '.' Then Begin For I := 1 To 10 Do D.Img^[O + I] := 32; End;
  If N = '..' Then Begin D.Img^[O + 1] := Ord('.'); For I := 2 To 10 Do D.Img^[O + I] := 32; End;
  D.Img^[O + 11] := Attr;
  For I := 12 To 21 Do D.Img^[O + I] := 0;
  HNow(Tm, Dt);
  DkSetW(D, O + 22, Tm); DkSetW(D, O + 24, Dt);
  DkSetW(D, O + 26, Clus); DkSetL(D, O + 28, 0);
  D.Dirty := True;
End;

{ ---------------------------------------------------------- images }

Function DiskLoad(Dv : LongInt; Path : String) : Boolean;
Var P : PBytes; Len, Spt, Sides, T0, T1, T, S, L, O, Q, I, B, N : LongInt;
Begin
  DiskLoad := False;
  If Not HLoad(Path, P, Len) Then Exit;
  Disk[Dv].IsMsa := False;
  If (Len > 10) And (P^[0] = $0E) And (P^[1] = $0F) Then
  Begin
    { image MSA : pistes compressees (E5 octet compte) }
    Spt := (LongInt(P^[2]) Shl 8) Or P^[3];
    Sides := ((LongInt(P^[4]) Shl 8) Or P^[5]) + 1;
    T0 := (LongInt(P^[6]) Shl 8) Or P^[7];
    T1 := (LongInt(P^[8]) Shl 8) Or P^[9];
    Disk[Dv].Size := (T1 + 1) * Sides * Spt * 512;
    Disk[Dv].Img := BigMem(Disk[Dv].Size + 512);
    O := 10;
    For T := T0 To T1 Do
      For S := 0 To Sides - 1 Do
      Begin
        If O + 2 > Len Then Break;
        L := (LongInt(P^[O]) Shl 8) Or P^[O + 1];
        O := O + 2;
        Q := (T * Sides + S) * Spt * 512;
        If L = Spt * 512 Then
        Begin
          For I := 0 To L - 1 Do Disk[Dv].Img^[Q + I] := P^[O + I];
          O := O + L;
        End
        Else
        Begin
          I := 0;
          N := O + L;
          While (O < N) And (I < Spt * 512) Do
          Begin
            B := P^[O];
            If B = $E5 Then
            Begin
              B := P^[O + 1];
              L := (LongInt(P^[O + 2]) Shl 8) Or P^[O + 3];
              O := O + 4;
              While (L > 0) And (I < Spt * 512) Do
              Begin
                Disk[Dv].Img^[Q + I] := B;
                Inc(I); Dec(L);
              End;
            End
            Else
            Begin
              Disk[Dv].Img^[Q + I] := B;
              Inc(I); Inc(O);
            End;
          End;
          O := N;
        End;
      End;
    BigFree(P, Len + 16);
    Disk[Dv].IsMsa := True;
  End
  Else
  Begin
    Disk[Dv].Img := P;
    Disk[Dv].Size := Len;
  End;
  Disk[Dv].Path := Path;
  Disk[Dv].Present := True;
  Disk[Dv].Dirty := False;
  Disk[Dv].Changed := True;
  Disk[Dv].Prot := False;
  If Not DkGeom(Disk[Dv]) Then ;
  DiskLoad := True;
End;

Procedure DiskSave(Dv : LongInt);
Var H, T, S, Tr, Q : LongInt; Hd : Array[0..9] Of Byte; W : Array[0..1] Of Byte;
Begin
  If Not Disk[Dv].Present Or Not Disk[Dv].Dirty Or (Disk[Dv].Path = '') Then Exit;
  H := HCreate(Disk[Dv].Path);
  If H < 0 Then Exit;
  If Disk[Dv].IsMsa Then
  Begin
    Tr := Disk[Dv].NSects Div (Disk[Dv].Spt * Disk[Dv].Sides);
    Hd[0] := $0E; Hd[1] := $0F;
    Hd[2] := 0; Hd[3] := Disk[Dv].Spt;
    Hd[4] := 0; Hd[5] := Disk[Dv].Sides - 1;
    Hd[6] := 0; Hd[7] := 0;
    Hd[8] := ((Tr - 1) Shr 8) And $FF; Hd[9] := (Tr - 1) And $FF;
    Dummy := HWrite(H, Hd, 10);
    For T := 0 To Tr - 1 Do
      For S := 0 To Disk[Dv].Sides - 1 Do
      Begin
        Q := Disk[Dv].Spt * 512;
        W[0] := (Q Shr 8) And $FF; W[1] := Q And $FF;
        Dummy := HWrite(H, W, 2);
        Dummy := HWrite(H, Disk[Dv].Img^[(T * Disk[Dv].Sides + S) * Q], Q);
      End;
  End
  Else Dummy := HWrite(H, Disk[Dv].Img^[0], Disk[Dv].Size);
  HClose(H);
  Disk[Dv].Dirty := False;
End;

Procedure DiskEject(Dv : LongInt);
Begin
  DiskSave(Dv);
  If Disk[Dv].Img <> Nil Then BigFree(Disk[Dv].Img, Disk[Dv].Size + 16);
  Disk[Dv].Img := Nil;
  Disk[Dv].Present := False;
  Disk[Dv].Changed := True;
  Disk[Dv].Path := '';
  CurDir[Dv] := '';
End;

{ disquette vierge formatee (720 Ko, ou 360 Ko simple face) }
Procedure DiskFormat(Dv : LongInt; Sides : LongInt; Lbl : String);
Var D : TDisk; I, O : LongInt;
Begin
  D := Disk[Dv];
  If (D.Img = Nil) Or (D.Size < 80 * 9 * Sides * 512) Then
  Begin
    If D.Img <> Nil Then BigFree(D.Img, D.Size + 16);
    D.Size := 80 * 9 * Sides * 512;
    D.Img := BigMem(D.Size + 16);
  End;
  FillChar(D.Img^, D.Size, 0);
  D.Img^[0] := $60; D.Img^[1] := $38;
  For I := 2 To 7 Do D.Img^[I] := Ord('A');
  D.Img^[8] := Random(256); D.Img^[9] := Random(256); D.Img^[10] := Random(256);
  DkSetW(D, 11, 512); D.Img^[13] := 2; DkSetW(D, 14, 1); D.Img^[16] := 2;
  DkSetW(D, 17, 112); DkSetW(D, 19, 80 * 9 * Sides); D.Img^[21] := $F9;
  DkSetW(D, 22, 5); DkSetW(D, 24, 9); DkSetW(D, 26, Sides);
  D.Dirty := True; D.Present := True; D.Changed := True;
  If DkGeom(D) Then ;
  For I := 0 To D.NFats - 1 Do
  Begin
    O := (D.Res + I * D.Spf) * 512;
    D.Img^[O] := $F9; D.Img^[O + 1] := $FF; D.Img^[O + 2] := $FF;
  End;
  If Lbl <> '' Then
  Begin
    O := D.RootSec * 512;
    EntInit(D, O, Copy(Lbl, 1, 8), 8, 0);
  End;
  Disk[Dv] := D;
End;

{ ---------------------------------------------------------- operations }

Function FoNew : LongInt;
Var I : LongInt;
Begin
  FoNew := -1;
  For I := 0 To MaxFo - 1 Do
    If Not Fo[I].Used Then
    Begin
      FillChar(Fo[I], SizeOf(TFo), 0);
      Fo[I].Used := True;
      FoNew := I;
      Exit;
    End;
End;

{ liste d'un repertoire (DirTmp^) : entrees qui correspondent au motif }
Function VfsList(Dv : LongInt; Dir, Pat : String; AttrMask : LongInt) : LongInt;
Var F : THFind; Ok : Boolean; Dc, I, O, A : LongInt; N : String;

  Procedure AddE(Nm : String; At, Tm, Dt, Sz : LongInt);
  Begin
    If DirTmpN >= MaxDirE Then Exit;
    If ((At And $16) <> 0) And ((At And AttrMask And $16) = 0) Then Exit;
    If (At And 8) <> 0 Then Exit;
    If Not WildMatch(Nm, Pat) Then Exit;
    DirTmp^[DirTmpN].Name := Nm;
    DirTmp^[DirTmpN].Attr := At;
    DirTmp^[DirTmpN].Time := Tm;
    DirTmp^[DirTmpN].Date := Dt;
    DirTmp^[DirTmpN].Size := Sz;
    Inc(DirTmpN);
  End;

Begin
  DirTmpN := 0;
  VfsList := EPTHNF;
  If DirTmp = Nil Then DirTmp := BigMem(SizeOf(TDirList));
  If Not DrvOk(Dv) Then
  Begin
    VfsList := EDRIVE;
    Exit;
  End;
  If (AttrMask And 8) <> 0 Then
  Begin
    { etiquette du volume }
    If Dv = 2 Then
    Begin
      DirTmp^[0].Name := 'OS2-ZERO'; DirTmp^[0].Attr := 8; DirTmpN := 1;
    End;
    VfsList := 0;
    If AttrMask = 8 Then Exit;
  End;
  If Dv = 2 Then
  Begin
    If (Dir <> '') And Not HDirExists(HostPathOf(Dir)) Then Exit;
    {$IFDEF OS2PC}
    Ok := HFindFirst(HostPathOf(Dir + '\*'), $37, F);
    {$ELSE}
    Ok := HFindFirst(HostPathOf(Dir + '\*'), $3F, F);
    {$ENDIF}
    While Ok Do
    Begin
      N := UpStr(F.Name);
      If ValidName83(N) Then AddE(N, F.Attr And $37, F.FTime, F.FDate, F.Size)
      Else If ((N = '.') Or (N = '..')) And (Dir <> '') Then AddE(N, $10, F.FTime, F.FDate, 0);
      Ok := HFindNext(F);
    End;
    HFindClose(F);
    VfsList := 0;
    Exit;
  End;
  Dc := DirOfPath(Disk[Dv], Dir);
  If Dc < 0 Then Exit;
  I := 0;
  Repeat
    O := DirSlot(Disk[Dv], Dc, I, False);
    If O < 0 Then Break;
    If Disk[Dv].Img^[O] = 0 Then Break;
    If Disk[Dv].Img^[O] <> $E5 Then
    Begin
      A := Disk[Dv].Img^[O + 11];
      AddE(EntName(Disk[Dv], O), A, DkW(Disk[Dv], O + 22), DkW(Disk[Dv], O + 24), DkL(Disk[Dv], O + 28));
    End;
    Inc(I);
  Until I > 4096;
  VfsList := 0;
End;

Function VfsOpen(P : String; Mode : LongInt) : LongInt;
Var Dv, I, O, Dc, H : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsOpen := EFILNF;
  If Not DrvOk(Dv) Then
  Begin
    VfsOpen := EDRIVE;
    Exit;
  End;
  If (Np = '') Then Exit;
  I := FoNew;
  If I < 0 Then
  Begin
    VfsOpen := ENHNDL;
    Exit;
  End;
  Fo[I].Drv := Dv; Fo[I].Wr := (Mode And 3) <> 0; Fo[I].Name := Copy(Np, 1, 80);
  If Dv = 2 Then
  Begin
    If Fo[I].Wr Then H := HOpen(HostPathOf(Np), 2) Else H := HOpen(HostPathOf(Np), 0);
    If H < 0 Then
    Begin
      Fo[I].Used := False;
      If Not HDirExists(HostPathOf(PathDir(Np))) Then VfsOpen := EPTHNF;
      Exit;
    End;
    Fo[I].Kind := 1; Fo[I].HH := H; Fo[I].Size := HSize(H);
  End
  Else
  Begin
    Dc := DirOfPath(Disk[Dv], PathDir(Np));
    If Dc < 0 Then
    Begin
      Fo[I].Used := False;
      VfsOpen := EPTHNF;
      Exit;
    End;
    O := DirFind(Disk[Dv], Dc, PathName(Np));
    If (O < 0) Or ((Disk[Dv].Img^[O + 11] And $10) <> 0) Then
    Begin
      Fo[I].Used := False;
      Exit;
    End;
    If Fo[I].Wr And (((Disk[Dv].Img^[O + 11] And 1) <> 0) Or Disk[Dv].Prot) Then
    Begin
      Fo[I].Used := False;
      VfsOpen := EACCDN;
      Exit;
    End;
    Fo[I].Kind := 2; Fo[I].EntOff := O;
    Fo[I].First := DkW(Disk[Dv], O + 26); Fo[I].Size := DkL(Disk[Dv], O + 28);
  End;
  Fo[I].Pos := 0;
  VfsOpen := I;
End;

Function VfsCreate(P : String; Attr : LongInt) : LongInt;
Var Dv, I, O, Dc, H : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsCreate := EPTHNF;
  If Not DrvOk(Dv) Then
  Begin
    VfsCreate := EDRIVE;
    Exit;
  End;
  If Not ValidName83(PathName(Np)) Then
  Begin
    VfsCreate := EACCDN;
    Exit;
  End;
  I := FoNew;
  If I < 0 Then
  Begin
    VfsCreate := ENHNDL;
    Exit;
  End;
  Fo[I].Drv := Dv; Fo[I].Wr := True; Fo[I].Name := Copy(Np, 1, 80);
  If Dv = 2 Then
  Begin
    HostWritable(HostPathOf(Np));
    H := HCreate(HostPathOf(Np));
    If H < 0 Then
    Begin
      Fo[I].Used := False;
      If HDirExists(HostPathOf(PathDir(Np))) Or (PathDir(Np) = '') Then VfsCreate := EACCDN;
      Exit;
    End;
    Fo[I].Kind := 1; Fo[I].HH := H; Fo[I].Size := 0;
  End
  Else
  Begin
    If Disk[Dv].Prot Then
    Begin
      Fo[I].Used := False;
      VfsCreate := EWRPRO;
      Exit;
    End;
    Dc := DirOfPath(Disk[Dv], PathDir(Np));
    If Dc < 0 Then
    Begin
      Fo[I].Used := False;
      Exit;
    End;
    O := DirFind(Disk[Dv], Dc, PathName(Np));
    If O >= 0 Then
    Begin
      If (Disk[Dv].Img^[O + 11] And $11) <> 0 Then
      Begin
        Fo[I].Used := False;
        VfsCreate := EACCDN;
        Exit;
      End;
      FatFreeChain(Disk[Dv], DkW(Disk[Dv], O + 26));
    End
    Else O := DirNewSlot(Disk[Dv], Dc);
    If O < 0 Then
    Begin
      Fo[I].Used := False;
      VfsCreate := EACCDN;
      Exit;
    End;
    EntInit(Disk[Dv], O, PathName(Np), Attr And $27, 0);
    Fo[I].Kind := 2; Fo[I].EntOff := O; Fo[I].First := 0; Fo[I].Size := 0;
  End;
  Fo[I].Pos := 0;
  VfsCreate := I;
End;

{ cluster qui contient l'octet Pos du fichier (alloue si Grow) }
Function FoClus(I, Pos : LongInt; Grow : Boolean) : LongInt;
Var Dv, C, K, N, Cs : LongInt;
Begin
  FoClus := 0;
  Dv := Fo[I].Drv;
  Cs := Disk[Dv].Spc * 512;
  If Fo[I].First < 2 Then
  Begin
    If Not Grow Then Exit;
    C := FatAlloc(Disk[Dv]);
    If C = 0 Then Exit;
    Fo[I].First := C;
    DkSetW(Disk[Dv], Fo[I].EntOff + 26, C);
  End;
  C := Fo[I].First;
  K := Pos Div Cs;
  While K > 0 Do
  Begin
    N := FatGet(Disk[Dv], C);
    If (N < 2) Or (N >= $FF0) Then
    Begin
      If Not Grow Then Exit;
      N := FatAlloc(Disk[Dv]);
      If N = 0 Then Exit;
      FatSet(Disk[Dv], C, N);
    End;
    C := N;
    Dec(K);
  End;
  FoClus := C;
End;

Function VfsRead(I : LongInt; Dst : PBytes; DOff, N : LongInt) : LongInt;
Var Dv, Got, C, O, Cs, K, J : LongInt;
Begin
  VfsRead := EIHNDL;
  If (I < 0) Or (I >= MaxFo) Or Not Fo[I].Used Then Exit;
  If N < 0 Then N := 0;
  If Fo[I].Kind = 1 Then
  Begin
    Got := HRead(Fo[I].HH, Dst^[DOff], N);
    If Got > 0 Then Fo[I].Pos := Fo[I].Pos + Got;
    VfsRead := Got;
    Exit;
  End;
  Dv := Fo[I].Drv;
  If N > Fo[I].Size - Fo[I].Pos Then N := Fo[I].Size - Fo[I].Pos;
  Cs := Disk[Dv].Spc * 512;
  Got := 0;
  While Got < N Do
  Begin
    C := FoClus(I, Fo[I].Pos, False);
    If C = 0 Then Break;
    O := Fo[I].Pos Mod Cs;
    K := MinL(Cs - O, N - Got);
    For J := 0 To K - 1 Do Dst^[DOff + Got + J] := Disk[Dv].Img^[ClusOfs(Disk[Dv], C) + O + J];
    Got := Got + K;
    Fo[I].Pos := Fo[I].Pos + K;
  End;
  VfsRead := Got;
End;

Function VfsWrite(I : LongInt; Src : PBytes; SOff, N : LongInt) : LongInt;
Var Dv, Put, C, O, Cs, K, J : LongInt;
Begin
  VfsWrite := EIHNDL;
  If (I < 0) Or (I >= MaxFo) Or Not Fo[I].Used Then Exit;
  If Not Fo[I].Wr Then
  Begin
    VfsWrite := EACCDN;
    Exit;
  End;
  If N <= 0 Then
  Begin
    VfsWrite := 0;
    Exit;
  End;
  If Fo[I].Kind = 1 Then
  Begin
    Put := HWrite(Fo[I].HH, Src^[SOff], N);
    If Put > 0 Then Fo[I].Pos := Fo[I].Pos + Put;
    If Fo[I].Pos > Fo[I].Size Then Fo[I].Size := Fo[I].Pos;
    VfsWrite := Put;
    Exit;
  End;
  Dv := Fo[I].Drv;
  Cs := Disk[Dv].Spc * 512;
  Put := 0;
  While Put < N Do
  Begin
    C := FoClus(I, Fo[I].Pos, True);
    If C = 0 Then Break;
    O := Fo[I].Pos Mod Cs;
    K := MinL(Cs - O, N - Put);
    For J := 0 To K - 1 Do Disk[Dv].Img^[ClusOfs(Disk[Dv], C) + O + J] := Src^[SOff + Put + J];
    Put := Put + K;
    Fo[I].Pos := Fo[I].Pos + K;
  End;
  If Fo[I].Pos > Fo[I].Size Then
  Begin
    Fo[I].Size := Fo[I].Pos;
    DkSetL(Disk[Dv], Fo[I].EntOff + 28, Fo[I].Size);
  End;
  Disk[Dv].Dirty := True;
  VfsWrite := Put;
End;

Function VfsSeek(I, Ofs, Mode : LongInt) : LongInt;
Var P : LongInt;
Begin
  VfsSeek := EIHNDL;
  If (I < 0) Or (I >= MaxFo) Or Not Fo[I].Used Then Exit;
  Case Mode Of
    0 : P := Ofs;
    1 : P := Fo[I].Pos + Ofs;
  Else
    P := Fo[I].Size + Ofs;
  End;
  If (P < 0) Or (P > Fo[I].Size) Then
  Begin
    VfsSeek := ERANGE;
    Exit;
  End;
  If Fo[I].Kind = 1 Then P := HSeek(Fo[I].HH, P, 0);
  Fo[I].Pos := P;
  VfsSeek := P;
End;

Procedure VfsClose(I : LongInt);
Begin
  If (I < 0) Or (I >= MaxFo) Or Not Fo[I].Used Then Exit;
  If Fo[I].Kind = 1 Then HClose(Fo[I].HH)
  Else If Fo[I].Wr Then DiskSave(Fo[I].Drv);
  Fo[I].Used := False;
End;

Function VfsDelete(P : String) : LongInt;
Var Dv, O, Dc : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsDelete := EFILNF;
  If Not DrvOk(Dv) Then Begin VfsDelete := EDRIVE; Exit; End;
  If Dv = 2 Then
  Begin
    HostWritable(HostPathOf(Np));
    If HDelete(HostPathOf(Np)) Then VfsDelete := 0;
    Exit;
  End;
  Dc := DirOfPath(Disk[Dv], PathDir(Np));
  If Dc < 0 Then Begin VfsDelete := EPTHNF; Exit; End;
  O := DirFind(Disk[Dv], Dc, PathName(Np));
  If O < 0 Then Exit;
  If (Disk[Dv].Img^[O + 11] And $11) <> 0 Then Begin VfsDelete := EACCDN; Exit; End;
  FatFreeChain(Disk[Dv], DkW(Disk[Dv], O + 26));
  Disk[Dv].Img^[O] := $E5;
  Disk[Dv].Dirty := True;
  DiskSave(Dv);
  VfsDelete := 0;
End;

Function VfsMkDir(P : String) : LongInt;
Var Dv, O, Dc, C, O2 : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsMkDir := EACCDN;
  If Not DrvOk(Dv) Then Begin VfsMkDir := EDRIVE; Exit; End;
  If Not ValidName83(PathName(Np)) Then Exit;
  If Dv = 2 Then
  Begin
    If HMkDir(HostPathOf(Np)) Then VfsMkDir := 0;
    Exit;
  End;
  Dc := DirOfPath(Disk[Dv], PathDir(Np));
  If Dc < 0 Then Begin VfsMkDir := EPTHNF; Exit; End;
  If DirFind(Disk[Dv], Dc, PathName(Np)) >= 0 Then Exit;
  O := DirNewSlot(Disk[Dv], Dc);
  If O < 0 Then Exit;
  C := FatAlloc(Disk[Dv]);
  If C = 0 Then Exit;
  EntInit(Disk[Dv], O, PathName(Np), $10, C);
  O2 := ClusOfs(Disk[Dv], C);
  EntInit(Disk[Dv], O2, '.', $10, C);
  EntInit(Disk[Dv], O2 + 32, '..', $10, Dc);
  DiskSave(Dv);
  VfsMkDir := 0;
End;

Function VfsRmDir(P : String) : LongInt;
Var Dv, O, Dc, C, I, Q : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsRmDir := EPTHNF;
  If Not DrvOk(Dv) Then Begin VfsRmDir := EDRIVE; Exit; End;
  If Dv = 2 Then
  Begin
    If HRmDir(HostPathOf(Np)) Then VfsRmDir := 0 Else VfsRmDir := EACCDN;
    Exit;
  End;
  Dc := DirOfPath(Disk[Dv], PathDir(Np));
  If Dc < 0 Then Exit;
  O := DirFind(Disk[Dv], Dc, PathName(Np));
  If (O < 0) Or ((Disk[Dv].Img^[O + 11] And $10) = 0) Then Exit;
  C := DkW(Disk[Dv], O + 26);
  For I := 2 To 4096 Do
  Begin
    Q := DirSlot(Disk[Dv], C, I, False);
    If (Q < 0) Or (Disk[Dv].Img^[Q] = 0) Then Break;
    If Disk[Dv].Img^[Q] <> $E5 Then
    Begin
      VfsRmDir := EACCDN;
      Exit;
    End;
  End;
  FatFreeChain(Disk[Dv], C);
  Disk[Dv].Img^[O] := $E5;
  DiskSave(Dv);
  VfsRmDir := 0;
End;

Function VfsRename(A, B : String) : LongInt;
Var Da, Db, O, Dc, Dc2, O2, I : LongInt; Na, Nb : String;
Begin
  Na := StNorm(A, Da); Nb := StNorm(B, Db);
  VfsRename := EFILNF;
  If Da <> Db Then Begin VfsRename := ENSAME; Exit; End;
  If Not DrvOk(Da) Then Begin VfsRename := EDRIVE; Exit; End;
  If Not ValidName83(PathName(Nb)) Then Begin VfsRename := EACCDN; Exit; End;
  If Da = 2 Then
  Begin
    HostWritable(HostPathOf(Na));
    If HRename(HostPathOf(Na), HostPathOf(Nb)) Then VfsRename := 0 Else VfsRename := EACCDN;
    Exit;
  End;
  Dc := DirOfPath(Disk[Da], PathDir(Na));
  Dc2 := DirOfPath(Disk[Da], PathDir(Nb));
  If (Dc < 0) Or (Dc2 < 0) Then Begin VfsRename := EPTHNF; Exit; End;
  O := DirFind(Disk[Da], Dc, PathName(Na));
  If O < 0 Then Exit;
  If DirFind(Disk[Da], Dc2, PathName(Nb)) >= 0 Then Begin VfsRename := EACCDN; Exit; End;
  If Dc2 = Dc Then
  Begin
    Nb := Name11(PathName(Nb));
    For I := 0 To 10 Do Disk[Da].Img^[O + I] := Ord(Nb[I + 1]);
  End
  Else
  Begin
    O2 := DirNewSlot(Disk[Da], Dc2);
    If O2 < 0 Then Begin VfsRename := EACCDN; Exit; End;
    For I := 0 To 31 Do Disk[Da].Img^[O2 + I] := Disk[Da].Img^[O + I];
    Nb := Name11(PathName(Nb));
    For I := 0 To 10 Do Disk[Da].Img^[O2 + I] := Ord(Nb[I + 1]);
    Disk[Da].Img^[O] := $E5;
  End;
  Disk[Da].Dirty := True;
  DiskSave(Da);
  VfsRename := 0;
End;

{ attribut d'un fichier ; Setit : ecrit Attr }
Function VfsAttr(P : String; SetIt : Boolean; Attr : LongInt) : LongInt;
Var Dv, O, Dc, A : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  VfsAttr := EFILNF;
  If Not DrvOk(Dv) Then Begin VfsAttr := EDRIVE; Exit; End;
  If Dv = 2 Then
  Begin
    A := HGetAttr(HostPathOf(Np));
    If A < 0 Then Exit;
    If SetIt Then HSetAttr(HostPathOf(Np), Attr);
    VfsAttr := A And $37;
    Exit;
  End;
  Dc := DirOfPath(Disk[Dv], PathDir(Np));
  If Dc < 0 Then Begin VfsAttr := EPTHNF; Exit; End;
  O := DirFind(Disk[Dv], Dc, PathName(Np));
  If O < 0 Then Exit;
  A := Disk[Dv].Img^[O + 11];
  If SetIt Then
  Begin
    Disk[Dv].Img^[O + 11] := (A And $18) Or (Attr And $27);
    Disk[Dv].Dirty := True;
    DiskSave(Dv);
  End;
  VfsAttr := A;
End;

Function VfsExists(P : String) : Boolean;
Begin
  VfsExists := VfsAttr(P, False, 0) >= 0;
End;

Function VfsIsDir(P : String) : Boolean;
Var A, Dv : LongInt; Np : String;
Begin
  Np := StNorm(P, Dv);
  If Np = '' Then
  Begin
    VfsIsDir := DrvOk(Dv);
    Exit;
  End;
  A := VfsAttr(P, False, 0);
  VfsIsDir := (A >= 0) And ((A And $10) <> 0);
End;

{ espace : grappes libres et totales, octets par grappe }
Procedure VfsFree(Dv : LongInt; Var FreeC, TotC, Bpc : LongInt);
Begin
  If (Dv = 0) Or (Dv = 1) Then
  Begin
    If Disk[Dv].Present Then
    Begin
      FreeC := FatFree(Disk[Dv]); TotC := Disk[Dv].NClus; Bpc := Disk[Dv].Spc * 512;
    End
    Else Begin FreeC := 0; TotC := 0; Bpc := 1024; End;
  End
  Else
  Begin
    FreeC := 32000; TotC := 65000; Bpc := 1024;
  End;
End;

{ fichier entier : chargement dans un tampon de l'hote, ecriture }
Function VfsLoad(P : String; Var Buf : PBytes; Var Len : LongInt) : Boolean;
Var I : LongInt;
Begin
  VfsLoad := False;
  Buf := Nil; Len := 0;
  I := VfsOpen(P, 0);
  If I < 0 Then Exit;
  Len := Fo[I].Size;
  Buf := BigMem(Len + 16);
  If Buf = Nil Then
  Begin
    VfsClose(I);
    Exit;
  End;
  If Len > 0 Then
    If VfsRead(I, Buf, 0, Len) <> Len Then
    Begin
      VfsClose(I);
      BigFree(Buf, Len + 16);
      Buf := Nil;
      Exit;
    End;
  VfsClose(I);
  VfsLoad := True;
End;

Function VfsSave(P : String; Buf : PBytes; Len : LongInt) : Boolean;
Var I : LongInt;
Begin
  VfsSave := False;
  I := VfsCreate(P, 0);
  If I < 0 Then Exit;
  VfsSave := VfsWrite(I, Buf, 0, Len) = Len;
  VfsClose(I);
End;

{ copie d'un fichier (bureau) }
Function VfsCopy(A, B : String) : LongInt;
Var Buf : PBytes; Len, Tm, Dt, I : LongInt;
Begin
  VfsCopy := EFILNF;
  If Not VfsLoad(A, Buf, Len) Then Exit;
  I := VfsCreate(B, 0);
  If I < 0 Then
  Begin
    BigFree(Buf, Len + 16);
    VfsCopy := I;
    Exit;
  End;
  If VfsWrite(I, Buf, 0, Len) <> Len Then VfsCopy := EACCDN Else VfsCopy := 0;
  VfsClose(I);
  BigFree(Buf, Len + 16);
  If Tm = Dt Then ;
End;

{ ==================================================================== }
{ GEMDOS : memoire, processus, fichiers, console                        }
{ ==================================================================== }

Const
  MaxMb = 256;
  MaxProc = 24;
  MaxSrch = 16;
  OWN_SYS = 1;                         { memoire de l'AES et du bureau }
  OWN_RES = 2;                         { programme resident (Ptermres) }

Type
  TProc = Record
    Used : Boolean;
    Bp, Lvl, Parent, Code : LongInt;
    IsAcc : Boolean;
    StdMap : Array[0..5] Of LongInt;
    Name : String[12];
  End;

Var
  MbStart, MbSize, MbOwner : Array[0..MaxMb - 1] Of LongInt;
  MbN : LongInt;
  MemTop : LongInt;
  Proc : Array[0..MaxProc - 1] Of TProc;
  CurProc : LongInt;                   { 0 : aucun programme (bureau) }
  StdMap : Array[0..5] Of LongInt;
  Srch : Array[0..MaxSrch - 1] Of PDirList;
  SrchN : Array[0..MaxSrch - 1] Of LongInt;
  SrchDir : Array[0..MaxSrch - 1] Of String[100];
  SrchNext : LongInt;
  ExitCode : LongInt;
  RandSeed2 : LongInt;
  TestEcho : Boolean;                  { recopie de la console sur COM1 }
  ConLine : String;
  ChainName : String;                  { CHAIN de Personal Pascal : programme suivant }

{ ---------------------------------------------------------- memoire }

Procedure MemInit(Bot, Top : LongInt);
Begin
  MbN := 1;
  MbStart[0] := Bot; MbSize[0] := Top - Bot; MbOwner[0] := 0;
  MemTop := Top;
End;

Procedure MbInsert(I : LongInt);
Var J : LongInt;
Begin
  If MbN >= MaxMb Then Exit;
  For J := MbN DownTo I + 1 Do
  Begin
    MbStart[J] := MbStart[J - 1]; MbSize[J] := MbSize[J - 1]; MbOwner[J] := MbOwner[J - 1];
  End;
  Inc(MbN);
End;

Procedure MbDelete(I : LongInt);
Var J : LongInt;
Begin
  For J := I To MbN - 2 Do
  Begin
    MbStart[J] := MbStart[J + 1]; MbSize[J] := MbSize[J + 1]; MbOwner[J] := MbOwner[J + 1];
  End;
  Dec(MbN);
End;

Procedure MbMerge;
Var I : LongInt;
Begin
  I := 0;
  While I < MbN - 1 Do
  Begin
    If (MbOwner[I] = 0) And (MbOwner[I + 1] = 0) Then
    Begin
      MbSize[I] := MbSize[I] + MbSize[I + 1];
      MbDelete(I + 1);
    End
    Else Inc(I);
  End;
End;

Function MAlloc(N, Owner : LongInt) : LongInt;
Var I, Best : LongInt;
Begin
  MAlloc := 0;
  If N = -1 Then
  Begin
    Best := 0;
    For I := 0 To MbN - 1 Do
      If (MbOwner[I] = 0) And (MbSize[I] > Best) Then Best := MbSize[I];
    MAlloc := Best;
    Exit;
  End;
  If N <= 0 Then Exit;
  N := (N + 1) And Not 1;
  For I := 0 To MbN - 1 Do
    If (MbOwner[I] = 0) And (MbSize[I] >= N) Then
    Begin
      If (MbSize[I] > N) And (MbN < MaxMb) Then
      Begin
        MbInsert(I + 1);
        MbStart[I + 1] := MbStart[I] + N;
        MbSize[I + 1] := MbSize[I] - N;
        MbOwner[I + 1] := 0;
        MbSize[I] := N;
      End;
      MbOwner[I] := Owner;
      MAlloc := MbStart[I];
      Exit;
    End;
End;

{ le plus grand bloc libre, entierement }
Function MAllocAll(Owner : LongInt; Var Size : LongInt) : LongInt;
Var I, Best, Bi : LongInt;
Begin
  Best := 0; Bi := -1;
  For I := 0 To MbN - 1 Do
    If (MbOwner[I] = 0) And (MbSize[I] > Best) Then
    Begin
      Best := MbSize[I];
      Bi := I;
    End;
  MAllocAll := 0; Size := 0;
  If Bi < 0 Then Exit;
  MbOwner[Bi] := Owner;
  Size := MbSize[Bi];
  MAllocAll := MbStart[Bi];
End;

Function MbFind(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  MbFind := -1;
  For I := 0 To MbN - 1 Do
    If (MbStart[I] = A) And (MbOwner[I] <> 0) Then
    Begin
      MbFind := I;
      Exit;
    End;
End;

Function MFree(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := MbFind(A);
  If I < 0 Then
  Begin
    MFree := EIMBA;
    Exit;
  End;
  MbOwner[I] := 0;
  MbMerge;
  MFree := 0;
End;

Function MShrink(A, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := MbFind(A);
  If I < 0 Then
  Begin
    MShrink := EIMBA;
    Exit;
  End;
  N := (N + 1) And Not 1;
  If N > MbSize[I] Then
  Begin
    MShrink := EGSBF;
    Exit;
  End;
  If (N < MbSize[I]) And (MbN < MaxMb) Then
  Begin
    MbInsert(I + 1);
    MbStart[I + 1] := A + N;
    MbSize[I + 1] := MbSize[I] - N;
    MbOwner[I + 1] := 0;
    MbSize[I] := N;
    MbMerge;
  End;
  MShrink := 0;
End;

Function MBlockSize(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := MbFind(A);
  If I < 0 Then MBlockSize := 0 Else MBlockSize := MbSize[I];
End;

Procedure MFreeOwner(Owner : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MbN - 1 Do If MbOwner[I] = Owner Then MbOwner[I] := 0;
  MbMerge;
End;

{ ---------------------------------------------------------- appels }

{ adresse des parametres d'un appel TRAP (pile de l'appelant) }
Function TrapArgs : LongInt;
Var Sr : LongInt;
Begin
  Sr := SRW(R[15]);
  If (Sr And $2000) <> 0 Then TrapArgs := R[15] + 6 Else TrapArgs := GetUSP;
End;

Var
  ArgP : LongInt;

Function AW(O : LongInt) : LongInt;
Begin
  AW := SRW(ArgP + O);
End;

Function AWs(O : LongInt) : LongInt;
Begin
  AWs := Sx16(SRW(ArgP + O));
End;

Function AL(O : LongInt) : LongInt;
Begin
  AL := SRL(ArgP + O);
End;

Function CurBp : LongInt;
Begin
  CurBp := SRL(M_PRUN);
End;

{ attente d'une touche (les interruptions continuent) }
Function WaitKey : LongInt;
Begin
  WaitKey := 0;
  While Not KbdAvail Do
  Begin
    HostIdle(20);
    If Unwinding Then Exit;
  End;
  WaitKey := KbdGet;
End;

Procedure ConEcho(C : LongInt);
Begin
  ConOut(C);
  If TestEcho Then
  Begin
    If C = 10 Then
    Begin
      ComOut('CON: ' + ConLine);
      ConLine := '';
    End
    Else If (C >= 32) And (Length(ConLine) < 200) Then ConLine := ConLine + Chr(C);
  End;
End;

{ lecture d'une ligne au clavier (Cconrs) }
Function ConReadLine(Max : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  Repeat
    K := WaitKey;
    If Unwinding Then Break;
    C := K And $FF;
    If (C = 13) Or (C = 10) Then Break;
    If (C = 8) Or (C = 127) Then
    Begin
      If S <> '' Then
      Begin
        Delete(S, Length(S), 1);
        ConStr(#8' '#8);
      End;
    End
    Else If (C = 27) Or (C = 21) Then
    Begin
      While S <> '' Do
      Begin
        Delete(S, Length(S), 1);
        ConStr(#8' '#8);
      End;
    End
    Else If (C >= 32) And (Length(S) < Max) And (Length(S) < 250) Then
    Begin
      S := S + Chr(C);
      ConEcho(C);
    End;
  Until False;
  ConReadLine := S;
End;

{ ---------------------------------------------------------- poignees }

Function HandleOf(H : LongInt) : LongInt;     { < 0 : peripherique ; >= 0 : Fo }
Begin
  If (H >= 0) And (H <= 5) Then H := StdMap[H];
  If H < 0 Then HandleOf := H
  Else If (H >= 6) And (H < 6 + MaxFo) And Fo[H - 6].Used Then HandleOf := H - 6
  Else HandleOf := -100;
End;

Procedure CloseOwned(Bp : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MaxFo - 1 Do
    If Fo[I].Used And (Fo[I].Owner = Bp) Then VfsClose(I);
End;

{ ---------------------------------------------------------- recherche }

Function DoSfirst(Dta : LongInt; Spec : String; Attr : LongInt) : LongInt; Forward;

Function DoSnext(Dta : LongInt) : LongInt;
Var Sl, P : LongInt;
Begin
  DoSnext := ENMFIL;
  If SRB(Dta) <> Ord('Z') Then Exit;
  Sl := SRB(Dta + 1);
  P := SRW(Dta + 2);
  If (Sl >= MaxSrch) Or (Srch[Sl] = Nil) Or (P >= SrchN[Sl]) Then Exit;
  SWB(Dta + 21, Srch[Sl]^[P].Attr);
  SWW(Dta + 22, Srch[Sl]^[P].Time);
  SWW(Dta + 24, Srch[Sl]^[P].Date);
  SWL(Dta + 26, Srch[Sl]^[P].Size);
  SPutZ(Dta + 30, Srch[Sl]^[P].Name);
  SWW(Dta + 2, P + 1);
  DoSnext := 0;
End;

Function DoSfirst(Dta : LongInt; Spec : String; Attr : LongInt) : LongInt;
Var Dv, Sl, E : LongInt; Np : String;
Begin
  Np := StNorm(Spec, Dv);
  Sl := SrchNext;
  SrchNext := (SrchNext + 1) Mod MaxSrch;
  E := VfsList(Dv, PathDir(Np), PathName(Np), Attr);
  If E < 0 Then
  Begin
    DoSfirst := E;
    Exit;
  End;
  If Srch[Sl] = Nil Then Srch[Sl] := BigMem(SizeOf(TDirList));
  SrchN[Sl] := DirTmpN;
  If DirTmpN > 0 Then Move(DirTmp^, Srch[Sl]^, DirTmpN * SizeOf(TDirE));
  SWB(Dta, Ord('Z')); SWB(Dta + 1, Sl); SWW(Dta + 2, 0);
  If DirTmpN = 0 Then
  Begin
    DoSfirst := EFILNF;
    Exit;
  End;
  DoSfirst := DoSnext(Dta);
End;

{ ---------------------------------------------------------- processus }

Function ProcNew : LongInt;
Var I : LongInt;
Begin
  ProcNew := -1;
  For I := 1 To MaxProc - 1 Do
    If Not Proc[I].Used Then
    Begin
      FillChar(Proc[I], SizeOf(TProc), 0);
      Proc[I].Used := True;
      ProcNew := I;
      Exit;
    End;
End;

Function ProcOfBp(Bp : LongInt) : LongInt;
Var I : LongInt;
Begin
  ProcOfBp := 0;
  For I := 1 To MaxProc - 1 Do
    If Proc[I].Used And (Proc[I].Bp = Bp) Then
    Begin
      ProcOfBp := I;
      Exit;
    End;
End;

Procedure PasProcEnd(Bp : LongInt); Forward;
Procedure AesProcEnd(Bp : LongInt); Forward;

{ cree une page de base dans le plus grand bloc libre }
Function MakeBasepage(Tail, Env : LongInt) : LongInt;
Var Bp, Sz, I, N, Ev, Parent : LongInt;
Begin
  MakeBasepage := ENSMEM;
  { environnement : copie de celui du parent }
  Parent := CurBp;
  If Env = 0 Then
  Begin
    If Parent <> 0 Then Env := SRL(Parent + 44) Else Env := M_ENV;
  End;
  N := 0;
  While (N < 4000) And Not ((SRB(Env + N) = 0) And (SRB(Env + N + 1) = 0)) Do Inc(N);
  Ev := MAlloc(N + 2, OWN_SYS);
  If Ev = 0 Then Exit;
  For I := 0 To N + 1 Do SWB(Ev + I, SRB(Env + I));
  Bp := MAllocAll(OWN_SYS, Sz);
  If (Bp = 0) Or (Sz < 4096) Then
  Begin
    If Bp <> 0 Then Dummy := MFree(Bp);
    Dummy := MFree(Ev);
    Exit;
  End;
  For I := 0 To 255 Do SWB(Bp + I, 0);
  MbOwner[MbFind(Bp)] := Bp;
  MbOwner[MbFind(Ev)] := Bp;
  SWL(Bp, Bp); SWL(Bp + 4, Bp + Sz);
  SWL(Bp + 8, Bp + 256);
  SWL(Bp + 32, Bp + 128);
  SWL(Bp + 36, Parent);
  SWL(Bp + 44, Ev);
  If Tail <> 0 Then
    For I := 0 To 127 Do SWB(Bp + 128 + I, SRB(Tail + I));
  MakeBasepage := Bp;
End;

{ charge un programme GEMDOS ; rend la page de base ou une erreur }
Function LoadPrg(Name : String; Tail, Env : LongInt; Var IsPas : Boolean; Var SKb, UKb : LongInt) : LongInt;
Var Buf : PBytes; Len, Bp, TLen, DLen, BLen, SLen, Rel, P, A, I, B, Fl : LongInt;
Function BW(O : LongInt) : LongInt;
Begin
  BW := (LongInt(Buf^[O]) Shl 8) Or Buf^[O + 1];
End;
Function BL(O : LongInt) : LongInt;
Begin
  BL := (BW(O) Shl 16) Or BW(O + 2);
End;
Begin
  IsPas := False; SKb := 0; UKb := 0;
  If Not VfsLoad(Name, Buf, Len) Then
  Begin
    LoadPrg := EFILNF;
    Exit;
  End;
  LoadPrg := EPLFMT;
  If (Len < 28) Or (BW(0) <> $601A) Then
  Begin
    BigFree(Buf, Len + 16);
    Exit;
  End;
  TLen := BL(2); DLen := BL(6); BLen := BL(10); SLen := BL(14);
  SKb := BW(18); UKb := BW(20);
  Fl := BL(22);
  If (TLen < 0) Or (DLen < 0) Or (BLen < 0) Or (28 + TLen + DLen > Len) Then
  Begin
    BigFree(Buf, Len + 16);
    Exit;
  End;
  Bp := MakeBasepage(Tail, Env);
  If Bp < 0 Then
  Begin
    BigFree(Buf, Len + 16);
    LoadPrg := Bp;
    Exit;
  End;
  If 256 + TLen + DLen + BLen + 1024 > SRL(Bp + 4) - Bp Then
  Begin
    MFreeOwner(Bp);
    BigFree(Buf, Len + 16);
    LoadPrg := ENSMEM;
    Exit;
  End;
  For I := 0 To TLen + DLen - 1 Do SWB(Bp + 256 + I, Buf^[28 + I]);
  For I := 0 To BLen - 1 Do SWB(Bp + 256 + TLen + DLen + I, 0);
  { relocation }
  P := 28 + TLen + DLen + SLen;
  If (BW(26) = 0) And (P + 4 <= Len) Then
  Begin
    Rel := BL(P);
    P := P + 4;
    If Rel <> 0 Then
    Begin
      A := Bp + 256 + Rel;
      SWL(A, SRL(A) + Bp + 256);
      While P < Len Do
      Begin
        B := Buf^[P];
        Inc(P);
        If B = 0 Then Break;
        If B = 1 Then A := A + 254
        Else
        Begin
          A := A + B;
          SWL(A, SRL(A) + Bp + 256);
        End;
      End;
    End;
  End;
  SWL(Bp + 8, Bp + 256); SWL(Bp + 12, TLen);
  SWL(Bp + 16, Bp + 256 + TLen); SWL(Bp + 20, DLen);
  SWL(Bp + 24, Bp + 256 + TLen + DLen); SWL(Bp + 28, BLen);
  { programme de Personal Pascal : LEA globales,A4 ; SUBA.L A6,A6 }
  IsPas := (TLen > 8) And (Buf^[28] = $49) And (Buf^[29] = $F9) And (Buf^[34] = $9D) And (Buf^[35] = $CE);
  BigFree(Buf, Len + 16);
  If Fl = 0 Then ;
  LoadPrg := Bp;
End;

{ execute la page de base Bp (programme charge) ; rend le code de sortie }
Function RunBasepage(Bp : LongInt; IsAcc : Boolean; Name : String) : LongInt;
Var C : TCtx; Pi, Sp, I, OldProc, Ssp : LongInt; OldStd : Array[0..5] Of LongInt;
Begin
  RunBasepage := EINTRN;
  Pi := ProcNew;
  If Pi < 0 Then Exit;
  CtxSave(C);
  OldProc := CurProc;
  For I := 0 To 5 Do OldStd[I] := StdMap[I];
  Proc[Pi].Bp := Bp; Proc[Pi].Parent := SRL(M_PRUN); Proc[Pi].IsAcc := IsAcc;
  Proc[Pi].Name := Copy(Name, 1, 12);
  Proc[Pi].Lvl := RunLevel + 1;
  CurProc := Pi;
  SWL(M_PRUN, Bp);
  { pile du superviseur : sous celle de l'appelant }
  If SrS <> 0 Then Ssp := R[15] Else Ssp := OSP;
  Ssp := (Ssp - 32) And Not 3;
  { pile de l'utilisateur au sommet du TPA }
  Sp := (SRL(Bp + 4) - 8) And Not 3;
  SWL(Sp + 4, Bp); SWL(Sp, 0);
  SrS := 1; R[15] := Ssp;
  SetSR($2300);
  For I := 0 To 14 Do R[I] := 0;
  If IsAcc Then R[8] := Bp;
  SetUSP(Sp);
  SetSR($0300);
  PC := SRL(Bp + 8);
  CpuStop := False;
  ExitCode := 0;
  RunNested;
  RunBasepage := ExitCode;
  AesProcEnd(Bp);
  PasProcEnd(Bp);
  CloseOwned(Bp);
  Proc[Pi].Used := False;
  CurProc := OldProc;
  For I := 0 To 5 Do StdMap[I] := OldStd[I];
  SWL(M_PRUN, Proc[Pi].Parent);
  CtxLoad(C);
  If ExitCode = -32 Then ;
End;

{ fin du processus courant (Pterm, bombes) }
Procedure TermCurrent(Code : LongInt; Keep : LongInt);
Var A, Bp : LongInt;
Begin
  If CurProc <= 0 Then Exit;
  Bp := Proc[CurProc].Bp;
  A := SRL($408);
  If (A <> RomAdr(RO_RTS)) And (A <> 0) Then
  Begin
    CallCpuA0(A, 0);
    SWL($408, RomAdr(RO_RTS));
  End;
  ExitCode := Code;
  If Keep > 0 Then
  Begin
    Dummy := MShrink(Bp, Keep);
    A := MbFind(Bp);
    If A >= 0 Then MbOwner[A] := OWN_RES;
  End;
  KillLvl := Proc[CurProc].Lvl;
End;

Procedure AesKillAcc; Forward;
Function InAcc : Boolean; Forward;

Procedure KillCurrent(Code : LongInt);
Begin
  If InAcc Then AesKillAcc
  Else If CurProc > 0 Then TermCurrent(Code, 0)
  Else If RunLevel > 0 Then KillLvl := RunLevel;
End;

Function DoPexec(Mode : LongInt; Name : String; Tail, Env : LongInt) : LongInt;
Var Bp, SKb, UKb, Need, Sz, Sp : LongInt; IsPas : Boolean;
Begin
  DoPexec := EINTRN;
  Case Mode Of
    0, 3 :
      Begin
        Bp := LoadPrg(Name, Tail, Env, IsPas, SKb, UKb);
        If Bp < 0 Then
        Begin
          DoPexec := Bp;
          Exit;
        End;
        If IsPas Then
        Begin
          Need := 256 + SRL(Bp + 12) + SRL(Bp + 20) + SRL(Bp + 28);
          Sz := SRL(Bp + 4) - Bp;
          If SKb > 0 Then
          Begin
            Sp := Need + SKb * 1024 + 1024;
            If Sp < Sz Then
            Begin
              Dummy := MShrink(Bp, Sp);
              SWL(Bp + 4, Bp + Sp);
            End;
          End
          Else If (UKb > 0) And (Sz - UKb * 1024 > Need + 4096) Then
          Begin
            Dummy := MShrink(Bp, Sz - UKb * 1024);
            SWL(Bp + 4, Bp + Sz - UKb * 1024);
          End;
        End;
        If Mode = 3 Then
        Begin
          DoPexec := Bp;
          Exit;
        End;
        DoPexec := RunBasepage(Bp, False, PathName(Name));
        MFreeOwner(Bp);
      End;
    4, 6 :
      Begin
        DoPexec := RunBasepage(Tail, False, 'PROG');
        If Mode = 6 Then MFreeOwner(Tail);
      End;
    5, 7 :
      Begin
        Bp := MakeBasepage(Tail, Env);
        DoPexec := Bp;
      End;
  Else
    DoPexec := EINTRN;
  End;
End;

{ ---------------------------------------------------------- GEMDOS }

Procedure SetD0(V : LongInt);
Begin
  R[0] := V;
End;

Procedure GemdosCall;
Var F, H, N, I, B, V, Dv, T, D, Fc, Tc, Bpc : LongInt; S : String; C : TCtx;
Begin
  ArgP := TrapArgs;
  F := AW(0);
  Case F Of
    $00 : Begin TermCurrent(0, 0); SetD0(0); End;
    $01 : Begin V := WaitKey; ConEcho(V And $FF); SetD0(V); End;
    $02 : Begin ConEcho(AW(2) And $FF); SetD0(0); End;
    $03 : SetD0(0);
    $04 : SetD0(0);
    $05 : SetD0(-1);
    $06 : Begin
            V := AW(2) And $FF;
            If V = $FF Then
            Begin
              If KbdAvail Then SetD0(KbdGet) Else SetD0(0);
            End
            Else
            Begin
              ConEcho(V);
              SetD0(0);
            End;
          End;
    $07, $08 : SetD0(WaitKey);
    $09 : Begin
            I := AL(2); N := 0;
            While (SRB(I) <> 0) And (N < 100000) Do
            Begin
              ConEcho(SRB(I));
              Inc(I); Inc(N);
            End;
            SetD0(0);
          End;
    $0A : Begin
            B := AL(2);
            S := ConReadLine(SRB(B));
            SWB(B + 1, Length(S));
            For I := 1 To Length(S) Do SWB(B + 1 + I, Ord(S[I]));
            ConOut(13);
            SetD0(Length(S));
          End;
    $0B : If KbdAvail Then SetD0(-1) Else SetD0(0);
    $0E : Begin
            V := AW(2);
            If (V >= 0) And (V < 26) And DrvOk(V) Then CurDrv := V;
            SetD0(DrvBits);
          End;
    $10 : SetD0(-1);
    $11 : SetD0(0);
    $12 : SetD0(0);
    $13 : SetD0(-1);
    $19 : SetD0(CurDrv);
    $1A : Begin
            If CurBp <> 0 Then SWL(CurBp + 32, AL(2)) Else SWL(M_PRUN + 4, AL(2));
            SetD0(0);
          End;
    $20 : Begin
            V := AL(2);
            T := SRW(R[15]);
            If V = 1 Then
            Begin
              If (T And $2000) <> 0 Then SetD0(-1) Else SetD0(0);
            End
            Else If (T And $2000) = 0 Then
            Begin
              { utilisateur -> superviseur : la pile du superviseur devient celle de l'utilisateur }
              D := SRL(R[15] + 2);
              N := R[15] + 6;
              If V = 0 Then V := GetUSP;
              V := V - 6;
              SWW(V, T Or $2000); SWL(V + 2, D);
              R[15] := V;
              SetD0(N);
            End
            Else
            Begin
              { superviseur -> utilisateur }
              D := SRL(R[15] + 2);
              N := R[15] + 6;
              SetUSP(N);
              V := (V - 6) And Not 1;
              SWW(V, T And Not $2000); SWL(V + 2, D);
              R[15] := V;
              SetD0(0);
            End;
          End;
    $2A : Begin HNow(T, D); SetD0(D); End;
    $2B : SetD0(0);
    $2C : Begin HNow(T, D); SetD0(T); End;
    $2D : SetD0(0);
    $2F : If CurBp <> 0 Then SetD0(SRL(CurBp + 32)) Else SetD0(SRL(M_PRUN + 4));
    $30 : SetD0($1500);
    $31 : Begin TermCurrent(AWs(6), AL(2)); SetD0(0); End;
    $36 : Begin
            B := AL(2); V := AW(6);
            If V = 0 Then Dv := CurDrv Else Dv := V - 1;
            If Not DrvOk(Dv) Then SetD0(EDRIVE)
            Else
            Begin
              VfsFree(Dv, Fc, Tc, Bpc);
              SWL(B, Fc); SWL(B + 4, Tc); SWL(B + 8, 512); SWL(B + 12, Bpc Div 512);
              SetD0(0);
            End;
          End;
    $39 : SetD0(VfsMkDir(SGetZ(AL(2), 128)));
    $3A : SetD0(VfsRmDir(SGetZ(AL(2), 128)));
    $3B : Begin
            S := SGetZ(AL(2), 128);
            S := StNorm(S, Dv);
            If Not VfsIsDir(Chr(65 + Dv) + ':' + S) Then SetD0(EPTHNF)
            Else
            Begin
              CurDir[Dv] := S;
              SetD0(0);
            End;
          End;
    $3C : Begin
            V := VfsCreate(SGetZ(AL(2), 128), AW(6));
            If V >= 0 Then
            Begin
              Fo[V].Owner := CurBp;
              V := V + 6;
            End;
            SetD0(V);
          End;
    $3D : Begin
            V := VfsOpen(SGetZ(AL(2), 128), AW(6));
            If V >= 0 Then
            Begin
              Fo[V].Owner := CurBp;
              V := V + 6;
            End;
            SetD0(V);
          End;
    $3E : Begin
            H := AWs(2);
            If (H >= 0) And (H <= 5) Then
            Begin
              StdMap[H] := -1;
              If H = 2 Then StdMap[H] := -2;
              If H = 3 Then StdMap[H] := -3;
              SetD0(0);
            End
            Else
            Begin
              I := HandleOf(H);
              If I >= 0 Then
              Begin
                VfsClose(I);
                SetD0(0);
              End
              Else SetD0(EIHNDL);
            End;
          End;
    $3F : Begin
            I := HandleOf(AWs(2)); N := AL(4); B := AL(8);
            If I >= 0 Then
            Begin
              If (B < 0) Or (B + N > RamSize) Then SetD0(ERANGE) Else SetD0(VfsRead(I, Ram, B, N));
            End
            Else If I = -1 Then
            Begin
              S := ConReadLine(MinL(N, 250));
              ConStr(#13#10);
              S := S + #13#10;
              V := MinL(N, Length(S));
              For T := 1 To V Do SWB(B + T - 1, Ord(S[T]));
              SetD0(V);
            End
            Else If I < -50 Then SetD0(EIHNDL)
            Else SetD0(0);
          End;
    $40 : Begin
            I := HandleOf(AWs(2)); N := AL(4); B := AL(8);
            If I >= 0 Then
            Begin
              If (B < 0) Or (B + N > RamSize) Then SetD0(ERANGE) Else SetD0(VfsWrite(I, Ram, B, N));
            End
            Else If I = -1 Then
            Begin
              For T := 0 To N - 1 Do ConEcho(SRB(B + T));
              SetD0(N);
            End
            Else If I < -50 Then SetD0(EIHNDL)
            Else SetD0(N);
          End;
    $41 : SetD0(VfsDelete(SGetZ(AL(2), 128)));
    $42 : Begin
            I := HandleOf(AWs(6));
            If I >= 0 Then SetD0(VfsSeek(I, AL(2), AW(8))) Else SetD0(0);
          End;
    $43 : Begin
            S := SGetZ(AL(2), 128);
            SetD0(VfsAttr(S, AW(6) <> 0, AW(8)));
          End;
    $44 : Begin
            V := AL(2);
            SetD0(MAlloc(V, MaxL(CurBp, OWN_SYS)));
          End;
    $45 : Begin
            H := AWs(2);
            If (H >= 0) And (H <= 5) Then SetD0(StdMap[H]) Else SetD0(EIHNDL);
          End;
    $46 : Begin
            H := AWs(2); V := AWs(4);
            If (H >= 0) And (H <= 5) Then
            Begin
              StdMap[H] := V;
              SetD0(0);
            End
            Else SetD0(EIHNDL);
          End;
    $47 : Begin
            B := AL(2); V := AW(6);
            If V = 0 Then Dv := CurDrv Else Dv := V - 1;
            If (Dv < 0) Or (Dv > 25) Then SetD0(EDRIVE)
            Else
            Begin
              SPutZ(B, CurDir[Dv]);
              SetD0(0);
            End;
          End;
    $48 : Begin
            V := AL(2);
            SetD0(MAlloc(V, MaxL(CurBp, OWN_SYS)));
          End;
    $49 : SetD0(MFree(AL(2)));
    $4A : Begin
            V := MShrink(AL(4), AL(8));
            If (V = 0) And (AL(4) = CurBp) Then SWL(CurBp + 4, CurBp + ((AL(8) + 1) And Not 1));
            SetD0(V);
          End;
    $4B : Begin
            V := AW(2);
            If (V = 4) Or (V = 6) Then SetD0(DoPexec(V, '', AL(8), 0))
            Else SetD0(DoPexec(V, SGetZ(AL(4), 128), AL(8), AL(12)));
          End;
    $4C : Begin TermCurrent(AWs(2), 0); SetD0(0); End;
    $4E : Begin
            If CurBp <> 0 Then B := SRL(CurBp + 32) Else B := SRL(M_PRUN + 4);
            If B = 0 Then B := M_PRUN + 8;
            SetD0(DoSfirst(B, SGetZ(AL(2), 128), AW(6)));
          End;
    $4F : Begin
            If CurBp <> 0 Then B := SRL(CurBp + 32) Else B := SRL(M_PRUN + 4);
            If B = 0 Then B := M_PRUN + 8;
            SetD0(DoSnext(B));
          End;
    $56 : SetD0(VfsRename(SGetZ(AL(4), 128), SGetZ(AL(8), 128)));
    $57 : Begin
            B := AL(2); I := HandleOf(AWs(6));
            If I < 0 Then SetD0(EIHNDL)
            Else If AW(8) = 0 Then
            Begin
              If Fo[I].Kind = 1 Then HGetFTime(Fo[I].HH, T, D)
              Else
              Begin
                T := DkW(Disk[Fo[I].Drv], Fo[I].EntOff + 22);
                D := DkW(Disk[Fo[I].Drv], Fo[I].EntOff + 24);
              End;
              SWW(B, T); SWW(B + 2, D);
              SetD0(0);
            End
            Else
            Begin
              If Fo[I].Kind = 1 Then HSetFTime(Fo[I].HH, SRW(B), SRW(B + 2))
              Else
              Begin
                DkSetW(Disk[Fo[I].Drv], Fo[I].EntOff + 22, SRW(B));
                DkSetW(Disk[Fo[I].Drv], Fo[I].EntOff + 24, SRW(B + 2));
                Disk[Fo[I].Drv].Dirty := True;
              End;
              SetD0(0);
            End;
          End;
  Else
    SetD0(EINTRN);
  End;
  If C.PC = 0 Then ;
End;

{ ==================================================================== }
{ BIOS (TRAP #13) et XBIOS (TRAP #14)                                   }
{ ==================================================================== }

Var
  PrnLine : String;

{ l'imprimante : chaque ligne est ajoutee a C:\IMPRIM.TXT (racine de C:) }
Procedure PrnFlush;
Var H : LongInt; S : String;
Begin
  S := PrnLine + #13#10;
  H := HOpen(HostPathOf('\IMPRIM.TXT'), 2);
  If H < 0 Then H := HCreate(HostPathOf('\IMPRIM.TXT'));
  If H >= 0 Then
  Begin
    Dummy := HSeek(H, 0, 2);
    Dummy := HWrite(H, S[1], Length(S));
    HClose(H);
  End;
End;

Procedure PrnOut(C : LongInt);
Begin
  If C = 10 Then
  Begin
    Log('PRN: ' + PrnLine);
    PrnFlush;
    PrnLine := '';
  End
  Else If C = 12 Then
  Begin
    PrnLine := PrnLine + #12;
    PrnFlush;
    PrnLine := '';
  End
  Else If (C >= 32) And (Length(PrnLine) < 200) Then PrnLine := PrnLine + Chr(C);
End;

Procedure ApplyRes(Rz : LongInt); Forward;

Procedure MakeBpb(Dv : LongInt);
Var A : LongInt;
Begin
  A := $1C00 + Dv * 32;
  SWW(A, 512); SWW(A + 2, Disk[Dv].Spc); SWW(A + 4, Disk[Dv].Spc * 512);
  SWW(A + 6, (Disk[Dv].NDirs * 32 + 511) Div 512); SWW(A + 8, Disk[Dv].Spf);
  SWW(A + 10, Disk[Dv].Res + Disk[Dv].Spf); SWW(A + 12, Disk[Dv].DataSec);
  SWW(A + 14, Disk[Dv].NClus); SWW(A + 16, 0);
End;

Function SectorIo(Wr : Boolean; Buf, Cnt, Rec, Dv : LongInt) : LongInt;
Var I, O : LongInt;
Begin
  SectorIo := EDRVNR;
  If (Dv < 0) Or (Dv > 1) Or Not Disk[Dv].Present Then Exit;
  If (Rec < 0) Or ((Rec + Cnt) * 512 > Disk[Dv].Size) Then
  Begin
    SectorIo := -6;
    Exit;
  End;
  O := Rec * 512;
  If Wr Then
  Begin
    If Disk[Dv].Prot Then
    Begin
      SectorIo := EWRPRO;
      Exit;
    End;
    For I := 0 To Cnt * 512 - 1 Do Disk[Dv].Img^[O + I] := SRB(Buf + I);
    Disk[Dv].Dirty := True;
    If (Rec = 0) Then If DkGeom(Disk[Dv]) Then ;
    DiskSave(Dv);
  End
  Else
    For I := 0 To Cnt * 512 - 1 Do SWB(Buf + I, Disk[Dv].Img^[O + I]);
  SectorIo := 0;
End;

Procedure BiosCall;
Var F, Dv, V, A : LongInt;
Begin
  ArgP := TrapArgs;
  F := AW(0);
  Case F Of
    0 : Begin
          A := AL(2);
          SWL(A, 0); SWL(A + 4, 0); SWL(A + 8, 0);
          SetD0(0);
        End;
    1 : Begin
          Dv := AW(2);
          If (Dv = 2) And KbdAvail Then SetD0(-1) Else SetD0(0);
        End;
    2 : Begin
          Dv := AW(2);
          If Dv = 2 Then SetD0(WaitKey) Else SetD0(0);
        End;
    3 : Begin
          Dv := AW(2); V := AW(4) And $FF;
          Case Dv Of
            0 : PrnOut(V);
            2 : ConEcho(V);
            4 : IkbdCmd(V);
            5 : Begin CurHide; ConRawChar(V); ConSyncLa; CurShow; End;
          End;
          SetD0(-1);
        End;
    4 : SetD0(SectorIo((AW(2) And 1) <> 0, AL(4), AW(8), AW(10), AW(12)));
    5 : Begin
          V := AW(2); A := AL(4);
          SetD0(SRL(V * 4));
          If (A <> -1) And (V < 512) Then SWL(V * 4, A);
        End;
    6 : SetD0(20);
    7 : Begin
          Dv := AW(2);
          If ((Dv = 0) Or (Dv = 1)) And Disk[Dv].Present Then
          Begin
            MakeBpb(Dv);
            SetD0($1C00 + Dv * 32);
          End
          Else SetD0(0);
        End;
    8 : SetD0(-1);
    9 : Begin
          Dv := AW(2);
          If ((Dv = 0) Or (Dv = 1)) And Disk[Dv].Changed Then
          Begin
            Disk[Dv].Changed := False;
            SetD0(2);
          End
          Else SetD0(0);
        End;
    10 : SetD0(DrvBits);
    11 : Begin
           SetD0(SRB(M_KBSHIFT));
           If AWs(2) >= 0 Then SWB(M_KBSHIFT, AW(2));
         End;
  Else
    SetD0(-3);
  End;
End;

Function XRandom : LongInt;
Begin
  RandSeed2 := RandSeed2 * 3141592621 + 1;
  XRandom := (RandSeed2 Shr 8) And $FFFFFF;
End;

Procedure MfpVecEnable(Ch : LongInt; On : Boolean);
Begin
  If Ch >= 8 Then
  Begin
    MfpR[3] := SetBit(MfpR[3], Ch - 8, On);
    MfpR[9] := SetBit(MfpR[9], Ch - 8, On);
  End
  Else
  Begin
    MfpR[4] := SetBit(MfpR[4], Ch, On);
    MfpR[10] := SetBit(MfpR[10], Ch, On);
  End;
  MfpUpdateIrq;
End;

Function SupCall(Adr : LongInt) : LongInt;
Var D0, D1 : LongInt;
Begin
  D0 := 0; D1 := 0;
  CallCpuD(Adr, D0, D1);
  SupCall := D0;
End;

Var
  PrtCfg : LongInt;                     { Setprt : configuration de l'imprimante }
  RsSpeed, RsFlow, RsUcr : LongInt;      { Rsconf : port serie }

Procedure XbiosCall;
Var F, V, A, I, N, T, D, Dv, Fr : LongInt;
Begin
  ArgP := TrapArgs;
  F := AW(0);
  Case F Of
    0 : Begin
          V := AW(2); A := AL(4);
          Case V Of
            0 : IkbdCmd($12);
            1 : IkbdCmd($08);
            2 : Begin
                  IkbdCmd($09);
                  IkbdCmd(0); IkbdCmd(ScrW - 1); IkbdCmd(1); IkbdCmd(ScrH - 1);
                End;
            4 : IkbdCmd($0A);
          End;
          If AL(8) <> 0 Then SWL(M_KBDV + 16, AL(8));
          SetD0(0);
        End;
    1 : SetD0(0);
    2 : SetD0(PhysBase);
    3 : SetD0(LogBase);
    4 : SetD0(ShiftRes);
    5 : Begin
          If AL(2) <> -1 Then SWL($44E, AL(2));
          If AL(6) <> -1 Then
          Begin
            VBaseHi := (AL(6) Shr 16) And $FF; VBaseMid := (AL(6) Shr 8) And $FF;
          End;
          If (AWs(10) >= 0) And (AWs(10) <= 2) Then ApplyRes(AWs(10));
          SetD0(0);
        End;
    6 : Begin SWL($45A, AL(2)); SetD0(0); End;
    7 : Begin
          N := AW(2) And 15; V := AWs(4);
          SetD0(Pal[N]);
          If V >= 0 Then
          Begin
            Pal[N] := V And $777;
            PalDirty := True;
          End;
        End;
    8, 9, 19 :
        Begin
          A := AL(2); Dv := AW(10); T := AW(14); D := AW(16);
          N := AW(18);
          If (Dv < 0) Or (Dv > 1) Or Not Disk[Dv].Present Then SetD0(EDRVNR)
          Else
          Begin
            V := ((AW(14) * Disk[Dv].Sides + D) * Disk[Dv].Spt) + AW(12) - 1;
            If F = 19 Then SetD0(0)
            Else SetD0(SectorIo(F = 9, A, N, V, Dv));
          End;
          If T = 0 Then ;
        End;
    10 : Begin
           Dv := AW(10);
           If (Dv < 0) Or (Dv > 1) Or Not Disk[Dv].Present Then SetD0(EDRVNR)
           Else
           Begin
             V := ((AW(16) * Disk[Dv].Sides + AW(18)) * Disk[Dv].Spt) * 512;
             For I := 0 To AW(12) * 512 - 1 Do
               If V + I < Disk[Dv].Size Then Disk[Dv].Img^[V + I] := $E5;
             Disk[Dv].Dirty := True;
             SetD0(0);
           End;
         End;
    12 : SetD0(0);
    13 : Begin
           N := AW(2) And 15; A := AL(4);
           If A <> 0 Then
           Begin
             SWL(($40 + N) * 4, A);
             MfpVecEnable(N, True);
           End;
           SetD0(0);
         End;
    14 : Case AW(2) Of
           0 : SetD0(M_IOREC + 16);
           1 : SetD0(M_IOREC);
         Else
           SetD0(M_IOREC + 44);
         End;
    15 : Begin
           { Rsconf(vitesse, controle, ucr, rsr, tsr, scr) ; -2 : vitesse actuelle }
           If AWs(2) = -2 Then SetD0(RsSpeed)
           Else
           Begin
             SetD0((RsUcr And $FF) Shl 24);
             If AWs(2) >= 0 Then RsSpeed := AW(2);
             If AWs(4) >= 0 Then RsFlow := AW(4);
             If AWs(6) >= 0 Then RsUcr := AW(6);
           End;
         End;
    16 : Begin
           If AL(2) <> -1 Then SWL(M_KTAB + 400, AL(2));
           If AL(6) <> -1 Then SWL(M_KTAB + 404, AL(6));
           If AL(10) <> -1 Then SWL(M_KTAB + 408, AL(10));
           SetD0(M_KTAB + 400);
         End;
    17 : SetD0(XRandom);
    18 : Begin
           A := AL(2); V := AL(6); T := AWs(10);
           If V >= 0 Then
           Begin
             If V > $FFFFFF Then V := XRandom;
             SWB(A + 8, V And $FF); SWB(A + 9, (V Shr 8) And $FF); SWB(A + 10, (V Shr 16) And $FF);
           End;
           If T >= 0 Then
           Begin
             SWB(A + 11, 0); SWB(A + 12, 2); SWB(A + 13, 2); SWB(A + 14, 1); SWB(A + 15, 0);
             SWB(A + 16, 2); SWB(A + 17, 112); SWB(A + 18, 0);
             If T = 2 Then Begin SWB(A + 19, $A0); SWB(A + 20, 5); End
             Else Begin SWB(A + 19, $D0); SWB(A + 20, 2); End;
             SWB(A + 21, $F9); SWB(A + 22, 5); SWB(A + 23, 0); SWB(A + 24, 9); SWB(A + 25, 0);
             If T = 2 Then SWB(A + 26, 2) Else SWB(A + 26, 1);
             SWB(A + 27, 0);
           End;
           SetD0(0);
         End;
    20 : SetD0(0);
    21 : Begin
           V := AW(2);
           SetD0(0);
           Case V Of
             0 : Begin CurHide; ConCurOn := False; End;
             1 : Begin ConCurOn := True; CurShow; End;
             5 : SetD0(SRB(LA + LA_PERIOD));
             4 : SWB(LA + LA_PERIOD, AW(4));
           End;
         End;
    22 : SetD0(0);
    23 : Begin
           HNow(T, D);
           SetD0((D Shl 16) Or T);
         End;
    24 : Begin KeyTables; SetD0(0); End;
    25 : Begin
           N := AW(2); A := AL(4);
           For I := 0 To N Do IkbdCmd(SRB(A + I));
           SetD0(0);
         End;
    26 : Begin MfpVecEnable(AW(2) And 15, False); SetD0(0); End;
    27 : Begin MfpVecEnable(AW(2) And 15, True); SetD0(0); End;
    28 : Begin
           V := AW(4);
           If (V And $80) <> 0 Then
           Begin
             PsgSet(V And 15, AW(2));
             SetD0(0);
           End
           Else SetD0(PsgReg[V And 15]);
         End;
    29 : Begin PsgReg[14] := PsgReg[14] And AW(2); SetD0(0); End;
    30 : Begin PsgReg[14] := PsgReg[14] Or AW(2); SetD0(0); End;
    31 : Begin
           T := AW(2) And 3; V := AW(4); D := AW(6); A := AL(8);
           Case T Of
             0 : Begin MfpWrite(12, V); MfpWrite(15, D); N := 13; End;
             1 : Begin MfpWrite(13, V); MfpWrite(16, D); N := 8; End;
             2 : Begin MfpWrite(14, (MfpR[14] And $0F) Or ((V And 7) Shl 4)); MfpWrite(17, D); N := 5; End;
           Else
             Begin MfpWrite(14, (MfpR[14] And $F0) Or (V And 7)); MfpWrite(18, D); N := 4; End;
           End;
           If A <> 0 Then
           Begin
             SWL(((MfpR[11] And $F0) + N) * 4, A);
             MfpVecEnable(N, True);
           End;
           SetD0(0);
         End;
    32 : Begin
           A := AL(2);
           If SndPtr <> 0 Then SetD0(SndPtr) Else SetD0(0);
           If A >= 0 Then
           Begin
             SndPtr := A; SndDelay := 0; SndLoopReg := -1;
           End;
         End;
    33 : Begin
           SetD0(PrtCfg);
           If AWs(2) >= 0 Then PrtCfg := AW(2);
         End;
    34 : SetD0(M_KBDV);
    35 : Begin
           SetD0((SRB(M_KBDV + 37) Shl 8) Or SRB(M_KBDV + 38));
           If AWs(2) >= 0 Then SWB(M_KBDV + 37, AW(2));
           If AWs(4) >= 0 Then SWB(M_KBDV + 38, AW(4));
         End;
    36 : SetD0(0);
    37 : Begin
           Fr := SRL($466);
           While SRL($466) = Fr Do
           Begin
             HostIdle(5);
             If Unwinding Then Break;
           End;
           SetD0(0);
         End;
    38 : SetD0(SupCall(AL(2)));
    39 : SetD0(0);
    64 : SetD0(0);
  Else
    SetD0(F);
  End;
End;

{ ==================================================================== }
{ Demarrage de la machine                                               }
{ ==================================================================== }

Var
  CfgRes : LongInt;                    { resolution demandee : 0 basse, 1 moyenne, 2 haute }
  CfgRamKb : LongInt;
  ScreenAdr : LongInt;

Procedure VdiResChanged; Forward;

Procedure ApplyRes(Rz : LongInt);
Begin
  If (Rz < 0) Or (Rz > 2) Then Exit;
  ShiftRes := Rz;
  SyncMode := 2;
  ScrGeom;
  VideoTiming;
  SWB($44C, Rz);
  LaScreenVars;
  ConReset;
  If Rz = 1 Then Pal[3] := $000 Else Pal[3] := StdPal[3];
  If Rz = 2 Then Pal[0] := $777;
  PalDirty := True;
  VdiResChanged;
End;

Procedure SetVec(V, A : LongInt);
Begin
  SWL(V * 4, A);
End;

Procedure MachineBoot;
Var I : LongInt;
Begin
  If (CfgRamKb < 512) Or (CfgRamKb > 4096) Then CfgRamKb := 1024;
  RamSize := CfgRamKb * 1024;
  FillChar(Ram^, RamSize, 0);
  PrtCfg := 0; RsSpeed := 1; RsFlow := 0; RsUcr := $88;
  BuildRom;
  RomIdle := RomAdr(RO_IDLE);
  RomRet := RomAdr(RO_RET);
  { vecteurs }
  SWL(0, M_SSPTOP); SWL(4, RomAdr(RO_RESET));
  For I := 2 To 63 Do SetVec(I, RomAdr(RO_CRASH + I * 4));
  SetVec(10, RomAdr(RO_LINEA));
  For I := 24 To 31 Do SetVec(I, RomAdr(RO_RTE));
  SetVec(26, RomAdr(RO_HBL));
  SetVec(28, RomAdr(RO_VBL));
  SetVec(33, RomAdr(RO_TRAP1));
  SetVec(34, RomAdr(RO_TRAP2));
  SetVec(38, RomAdr(RO_TRAP6));
  SetVec(45, RomAdr(RO_TRAP13));
  SetVec(46, RomAdr(RO_TRAP14));
  For I := 48 To 63 Do SetVec(I, RomAdr(RO_RTE));
  For I := $40 To $4F Do SetVec(I, RomAdr(RO_MFPDEF));
  SetVec($45, RomAdr(RO_TIMERC));
  SetVec($46, RomAdr(RO_ACIA));
  For I := $50 To $FF Do SetVec(I, RomAdr(RO_RTE));
  { variables du systeme }
  SWL($400, RomAdr(RO_RTS));            { etv_timer }
  SWL($404, RomAdr(RO_CRITIC));         { etv_critic }
  SWL($408, RomAdr(RO_RTS));            { etv_term }
  SWL($420, $752019F3);                 { memvalid }
  SWB($424, $0A);                       { memcntlr }
  SWL($426, 0);
  SWL($42A, 0);
  SWL($42E, RamSize);                   { phystop }
  SWL($432, M_TPA);                     { _membot }
  ScreenAdr := (RamSize - $8000) And Not $FF;
  SWL($436, ScreenAdr);                 { _memtop }
  SWL($43A, $237698AA);                 { memval2 }
  SWW($43E, 0);                         { flock }
  SWW($440, 3);                         { seekrate }
  SWW($442, 20);                        { _timr_ms }
  SWW($444, 1);                         { _fverify }
  SWW($446, BootDev);                   { _bootdev }
  SWW($448, 1);                         { palmode }
  SWB($44A, CfgRes);
  SWB($44C, CfgRes);
  SWL($44E, ScreenAdr);                 { _v_bas_ad }
  SWW($452, 1);                         { vblsem }
  SWW($454, 8);                         { nvbls }
  SWL($456, $4CE);                      { _vblqueue }
  SWL($45A, 0); SWL($45E, 0);
  SWL($462, 0); SWL($466, 0);
  SWL($46A, RomAdr(RO_RTS));            { hdv_init }
  SWL($46E, RomAdr(RO_RTS));            { swv_vec }
  SWL($472, RomAdr(RO_RTS));            { hdv_bpb }
  SWL($476, RomAdr(RO_RTS));            { hdv_rw }
  SWL($47A, RomAdr(RO_RTS));            { hdv_boot }
  SWL($47E, RomAdr(RO_RTS));            { hdv_mediach }
  SWW($482, 0);                         { _cmdload }
  SWB($484, 7);                         { conterm }
  SWL($4A2, $1E00);                     { savptr }
  SWW($4A6, 2);                         { _nflops }
  SWL($4BA, 0);                         { _hz_200 }
  SWL($4BE, M_ENV + 200);               { the_env }
  SWL($4C2, DrvBits);                   { _drvbits }
  SWL($4C6, M_DSKBUF);                  { _dskbufp }
  SWL($4CA, 0);
  For I := 0 To 7 Do SWL($4CE + I * 4, 0);
  SWW($4EE, -1);                        { _prt_cnt }
  SWL($4F2, RomBase);                   { _sysbase }
  SWL($4F6, 0);                         { _shell_p }
  SWL($4FA, M_TPA);                     { end_os }
  SWL($4FE, RomAdr(RO_RESET));          { exec_os }
  { environnement }
  SPutZ(M_ENV, 'PATH=C:\;A:\');
  SWB(M_ENV + 13, 0);
  { clavier : tampon et vecteurs }
  SWL(M_IOREC, M_KBUF); SWW(M_IOREC + 4, 256); SWW(M_IOREC + 6, 0); SWW(M_IOREC + 8, 0);
  SWW(M_IOREC + 10, 64); SWW(M_IOREC + 12, 192);
  SWL(M_IOREC + 16, M_KBUF); SWW(M_IOREC + 20, 4);
  SWL(M_IOREC + 44, M_KBUF); SWW(M_IOREC + 48, 4);
  For I := 0 To 8 Do SWL(M_KBDV + I * 4, RomAdr(RO_RTS));
  SWL(M_KBDV + 16, RomAdr(RO_MOUSE));
  SWB(M_KBDV + 37, 15); SWB(M_KBDV + 38, 2);
  KeyTables;
  SWL(M_PRUN, 0); SWL(M_PRUN + 4, M_PRUN + 8);
  SWB(M_KBSHIFT, 0);
  { materiel }
  FillChar(MfpR, SizeOf(MfpR), 0);
  FillChar(MfpCnt, SizeOf(MfpCnt), 0);
  FillChar(MfpPre, SizeOf(MfpPre), 0);
  MfpR[0] := $80 * Ord(CfgRes <> 2) Or $10;
  MfpR[1] := $04;
  MfpR[11] := $48;
  MfpR[17] := 192;
  MfpR[14] := $50;
  MfpR[4] := $60; MfpR[10] := $60;
  AciaCtl := $96; AciaStat := 2; AciaRx := 0;
  IkQh := 0; IkQt := 0; IkDelay := 0;
  IkReset;
  KbdPktLen := 0; KeyHeldSc := 0;
  FillChar(PsgReg, SizeOf(PsgReg), 0);
  PsgReg[7] := $FF; PsgReg[14] := $07; Inc(PsgWrites);
  SndPtr := 0; SndDelay := 0; SndLoopReg := -1;
  For I := 0 To 15 Do Pal[I] := StdPal[I];
  If CfgRes = 2 Then Pal[0] := $777;
  PalDirty := True;
  VBaseHi := (ScreenAdr Shr 16) And $FF; VBaseMid := (ScreenAdr Shr 8) And $FF;
  DispBase := ScreenAdr;
  LineNo := 0; Cyc := 0; MfpAcc := 0;
  IrqLvl := 0; HblPend := False; VblPend := False;
  { ligne A et console }
  SWW(LA + LA_HID_CT, 1);
  SWB(LA + LA_PERIOD, 30);
  ApplyRes(CfgRes);
  ConCurOn := False; ConHide := 0;
  ConClear;
  { lecteurs, processus, memoire }
  For I := 0 To 25 Do CurDir[I] := '';
  CurDrv := 2;
  For I := 0 To MaxFo - 1 Do Fo[I].Used := False;
  For I := 0 To MaxProc - 1 Do Proc[I].Used := False;
  CurProc := 0;
  StdMap[0] := -1; StdMap[1] := -1; StdMap[2] := -2; StdMap[3] := -3; StdMap[4] := -1; StdMap[5] := -1;
  MemInit(M_TPA, ScreenAdr);
  { processeur : superviseur, pile du demarrage, a l'arret dans la ROM }
  SrS := 1; SrT := 0; SrIpl := 3;
  R[15] := M_SSPTOP; OSP := $3000;
  PC := RomIdle; CpuStop := True; CpuHalt := False;
  HostOp := -1; Fault := 0;
  RunLevel := 0; KillLvl := 9999; AbortAll := False;
  For I := 0 To MaxLvl Do EndLvl[I] := False;
  GemMx := ScrW Div 2; GemMy := ScrH Div 2; GemMb := 0;
  StMx := GemMx; StMy := GemMy; HostMx := GemMx; HostMy := GemMy;
  VexButv := 0; VexMotv := 0; VexCurv := 0; VexTimv := 0;
  VideoTiming;
End;

{ ==================================================================== }
{ Personal Pascal : compilateur 68000 et editeur de liens               }
{ ==================================================================== }
{ Repris de DEV-COOLS (OSSPAS.PAS, du meme auteur) : analyse lexicale,
  types et symboles, generation de code 68000, fichiers objets .O et
  editeur de liens produisant des programmes GEMDOS (.PRG, .TOS, .ACC).
  Adaptations pour ATARIST : les fichiers sont lus et ecrits par les
  lecteurs du ST (C:, A:, B:) ; la verification de la pile et le numero
  de ligne du mode de mise au point sont rapportes a A4 (les 16 premiers
  octets des variables globales) au lieu des adresses fixes 506h et 500h,
  inaccessibles en mode utilisateur sur un vrai ST. }

Type
  PString = ^String;
  PByteArr = PBytes;

Var
  Lang : Integer;

Function T3(Const En, Fr, De : String) : String;
Begin
  Case Lang Of
    0 : T3 := En;
    2 : T3 := De;
  Else
    T3 := Fr;
  End;
End;

Function IntStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IntStr := S;
End;

Function Upper(S : String) : String;
Var I : Integer;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  Upper := S;
End;

Function TrimStr(Const S : String) : String;
Var A, B : Integer;
Begin
  A := 1; B := Length(S);
  While (A <= B) And (S[A] <= ' ') Do Inc(A);
  While (B >= A) And (S[B] <= ' ') Do Dec(B);
  TrimStr := Copy(S, A, B - A + 1);
End;

Function ShortName(Const N : String) : String;
Var I : Integer;
Begin
  I := Length(N);
  While (I > 0) And (N[I] <> '\') And (N[I] <> '/') And (N[I] <> ':') Do Dec(I);
  ShortName := Copy(N, I + 1, 255);
End;

Function NewStr(Const S : String) : PString;
Var P : PString;
Begin
  GetMem(P, Length(S) + 1);
  P^ := S;
  NewStr := P;
End;

Procedure FreeStr(Var P : PString);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 1);
  P := Nil;
End;

Function ResolveFile(Const N : String) : String;
Begin
  ResolveFile := N;
End;

Function FileExists(Const N : String) : Boolean;
Begin
  FileExists := VfsExists(N);
End;

Const
 S_MULL=1;   S_DIVL=2;   S_MODL=3;   S_ERR=4;    S_HALT=5;
 S_RADD=10;  S_RSUB=11;  S_RMUL=12;  S_RDIV=13;  S_RNEG=14;  S_RCMP=15;
 S_ITOR=16;  S_RTRUNC=17;S_RROUND=18;S_RABS=19;  S_RSQR=20;  S_RSQRT=21;
 S_RSIN=22;  S_RCOS=23;  S_RATAN=24; S_RLN=25;   S_REXP=26;  S_RPWR=27;
 S_SCAT=30;  S_SCMP=31;  S_SASG=32;  S_C2S=33;   S_SPOS=34;  S_SCOPY=35;
 S_SDEL=36;  S_SINS=37;  S_SUPPER=38;S_STRVAL=39;
 S_SETNEW=40;S_SETADD=41;S_SETRNG=42;S_SETUNI=43;S_SETDIF=44;S_SETINT=45;
 S_SETEQ=46; S_SETSUB=47;S_SETIN=48;
 S_NEW=50;   S_MARK=51;  S_RELEASE=52;S_RANDOM=53;S_TICKS=54;
 S_SELOUT=60;S_WRI=61;   S_WRC=62;   S_WRB=63;   S_WRS=64;   S_WRR=65;
 S_WRLN=66;  S_SELIN=67; S_RDI=68;   S_RDC=69;   S_RDS=70;   S_RDR=71;
 S_RDLN=72;  S_EOF=73;   S_EOLN=74;  S_FRESET=75;S_FCLOSE=76;S_FREAD=77;
 S_FWRITE=78;S_FSEEK=79; S_FPAGE=80; S_FERASE=81;
 S_PEEKB=90; S_PEEKW=91; S_PEEKL=92; S_POKEB=93; S_POKEW=94; S_POKEL=95;
 S_MOVEB=96;
 S_INITGEM=100;S_EXITGEM=101;S_ALERT=102;S_LINE=103;S_MOVETO=104;
 S_LINETO=105;S_PLOT=106;S_PRECT=107;S_FRECT=108;S_DRAWSTR=109;
 S_LINECOL=110;S_PAINTCOL=111;S_TEXTCOL=112;S_POVAL=113;S_FOVAL=114;
 S_PSTYLE=115;S_SHOWM=116;S_HIDEM=117;S_DMODE=118;S_LSTYLE=119;
 S_CLRSCR=120;S_PARC=121;S_FARC=122;S_PRRECT=123;S_FRRECT=124;
 S_GETKEY=125;S_KEYPRESS=126;S_PAINTOUT=127;S_SETCOLOR=128;S_TEXTHT=129;
 S_TEXTSTY=130;S_DELAY=131;S_GETMOUSE=132;S_SETCLIP=133;S_SETMOUSE=134;
 S_PACK=200;S_UNPACK=201;S_PWRTEN=202;S_FRENAME=203;S_FERASEF=204;S_CHAIN=205;S_BASEPAGE=206;
 S_OPTION=207;S_CMDARGS=208;S_CMDGETARG=209;S_FILENAME=210;S_HANDLE=211;S_IDENT=212;
 S_GETDATE=213;S_GETTIME=214;S_SETDATE=215;S_SETTIME=216;S_C2P=217;S_P2C=218;
 S_SAVESCR=219;S_RESTSCR=220;S_READSCR=221;S_WRITESCR=222;S_IOSTATE=223;S_IORESULT=224;S_IOCHECK=225;
 S_CARRASG=230;S_ARR2S=231;S_GOTOXY=226;S_TCOLOR=227;S_TBACK=228;S_CLOCK=229;
 S_VT0=240;
 S_NOEXT=139;S_MOVEW=97;S_MOVEL=98;S_WRIH=99;S_FBUF=82;S_GET=83;S_PUT=84;S_SYSFONT=135;S_INSUPER=136;S_NOP1=137;
 S_NEWMENU=140;S_DELMENU=141;S_ADDMTITLE=142;S_ADDMITEM=143;S_DRAWMENU=144;
 S_ERASEMENU=145;S_MENUHI=146;S_MENUNORMAL=147;S_MENUCHECK=148;S_MENUENABLE=149;
 S_MENUDISABLE=150;S_MENUTEXT=151;S_MENUREG=152;
 S_NEWWIN=153;S_OPENWIN=154;S_CLOSEWIN=155;S_DELWIN=156;S_SETWSIZE=157;
 S_SETWNAME=158;S_SETWINFO=159;S_BORDERRECT=160;S_WORKRECT=161;S_FIRSTRECT=162;
 S_NEXTRECT=163;S_RECTINT=164;S_FRONTWIN=165;S_BRINGFRONT=166;S_SETWINDOW=167;
 S_GETWINDOW=168;S_WINDGET=169;S_WINDSET=170;S_GETEVENT=171;
 S_NEWDLG=172;S_DELDLG=173;S_ADDDITEM=174;S_DCOLOR=175;S_SETDTEXT=176;
 S_SETDEDIT=177;S_OBJSETSTATE=178;S_OBJSTATE=179;S_OBJSETFLAGS=180;S_OBJFLAGS=181;
 S_CENTERDLG=182;S_DODLG=183;S_GETDEDIT=184;S_REDODLG=185;S_ENDDLG=186;
 S_SHOWDLG=187;S_GETINFILE=188;S_GETOUTFILE=189;S_SETMFORM=190;S_SETMOUSE2=191;
 S_SHOWMOUSE=192;S_HIDEMOUSE=193;S_LOADRSC=194;S_FINDMENU=195;S_FINDDLG=196;S_FINDALERT=197;S_FREERSC=198;

{ ------------------------------ reels ---------------------------------- }
{ Real de Personal Pascal : flottant DECIMAL (BCD), mantisse de 11 chiffres,
  exposant -38..38. Format memoire sur 8 octets (poids fort d'abord) :
    octets 0-3 : chiffres 1 a 8 (BCD)         -> D0.L
    octet  4   : chiffres 9 et 10 (BCD)       -> D1.W, octet fort
    octet  5   : chiffre 11 (quartet fort) et signe (8 = negatif)
    octets 6-7 : facteur d'echelle, entier signe 16 bits
  valeur = d1.d2d3...d11 x 10^echelle ; une mantisse nulle vaut 0.
  Les calculs sont faits en flottant binaire hote puis arrondis a 11 chiffres
  decimaux a chaque stockage : 0.1+0.2 vaut exactement 0.3. }

Const
 REAL_MAXM = 100000000000;    (* 10^11 *)
 REAL_MINM = 10000000000;     (* 10^10 *)

Var
 Pw10   : Array[-100..100] Of Extended;
 Pw10Ok : Boolean;

Procedure InitPw10;
Var K: Integer;
Begin
 Pw10[0]:=1;
 For K:=1 To 100 Do Pw10[K]:=Pw10[K-1]*10;
 For K:=1 To 100 Do Pw10[-K]:=1/Pw10[K];
 Pw10Ok:=True;
End;

{ arrondi d'un reel positif (< 10^12) a l'entier 64 bits le plus proche,
  sans Round ni Trunc vers Int64 : sous OS2PC, ces deux conversions passent
  par un entier 32 bits et rendent $80000000 au-dela de 2^31 (defaut du
  compilateur) ; on separe donc la partie haute (Trunc 32 bits) et la
  partie basse (moins de 100000) }
Function Round64(T: Extended): Int64;
Var H,L: LongInt; R,C: Extended;
Begin
 { C en variable : une constante 100000.0 serait calculee en simple
   precision par Free Pascal }
 C:=100000;
 If T<0 Then T:=0;
 H:=Trunc(T/C);
 R:=T-H*C;
 If R<0 Then Begin Dec(H);R:=R+C;End;
 If R>=C Then Begin Inc(H);R:=R-C;End;
 L:=Round(R);
 Round64:=Int64(H)*100000+L;
End;

{ chiffres decimaux de X : X = (+/-) M x 10^(E-10), 10^10 <= M < 10^11.
  Retourne False si X vaut 0 (ou sous 1e-39 : sous-passement). E peut depasser
  38 : debordement, a tester par l'appelant. }
Function DecDigits(X: Double; Var Neg: Boolean; Var M: Int64; Var E: Integer): Boolean;
Var Ax,T: Extended; K: Integer;
Begin
 If Not Pw10Ok Then InitPw10;
 DecDigits:=False;M:=0;E:=0;Neg:=(X<0);
 Ax:=Abs(X);
 If Ax<1E-40 Then Exit;
 If Ax>=1E+60 Then Begin M:=REAL_MINM;E:=60;DecDigits:=True;Exit;End;
 E:=Round(Ln(Ax)/2.302585092994046);
 If E>59 Then E:=59;
 If E<-39 Then E:=-39;
 For K:=1 To 4 Do Begin
  T:=Ax/Pw10[E-10];
  M:=Round64(T);
  If M>=REAL_MAXM Then Inc(E)
  Else If M<REAL_MINM Then Dec(E)
  Else Break;
 End;
 If M>=REAL_MAXM Then Begin M:=REAL_MINM;Inc(E);End;
 If M<REAL_MINM Then M:=REAL_MINM;
 DecDigits:=True;
End;

Function BcdOf(V: LongInt; N: Integer): Int64;
{ N chiffres decimaux de V en BCD }
Var R: Int64; I: Integer;
Begin
 R:=0;
 For I:=0 To N-1 Do Begin R:=R Or (Int64(V Mod 10) Shl (4*I));V:=V Div 10;End;
 BcdOf:=R;
End;

{ 0 : ok ; 1 : debordement (|X| > 1e38) ; sous-passement : 0 }
Function EncodeReal(X: Double; Var Bits: Int64): Integer;
Var Neg: Boolean; M: Int64; E: Integer; Hi8,Lo3: LongInt; Sg: Int64;
Begin
 Bits:=0;EncodeReal:=0;
 If Not DecDigits(X,Neg,M,E) Then Exit;
 If E>38 Then Begin EncodeReal:=1;Exit;End;
 If E<-38 Then Exit;
 Hi8:=M Div 1000;Lo3:=M Mod 1000;
 If Neg Then Sg:=8 Else Sg:=0;
 Bits:=(BcdOf(Hi8,8) Shl 32) Or (BcdOf(Lo3 Div 10,2) Shl 24) Or (Int64(Lo3 Mod 10) Shl 20)
       Or (Sg Shl 16) Or Int64(E And $FFFF);
End;

Function DecodeReal(Bits: Int64): Double;
Var I,E: Integer; M: Int64; Nb: Int64; V: Extended;
Begin
 If Not Pw10Ok Then InitPw10;
 M:=0;
 For I:=15 DownTo 8 Do Begin
  Nb:=(Bits Shr (4*I)) And 15;
  If Nb>9 Then Nb:=9;
  M:=M*10+Nb;
 End;
 For I:=7 DownTo 6 Do Begin
  Nb:=(Bits Shr (4*I)) And 15;
  If Nb>9 Then Nb:=9;
  M:=M*10+Nb;
 End;
 Nb:=(Bits Shr 20) And 15;
 If Nb>9 Then Nb:=9;
 M:=M*10+Nb;                          { M : 11 chiffres }
 If M=0 Then Begin DecodeReal:=0;Exit;End;
 E:=SmallInt(Bits And $FFFF);
 If E>60 Then E:=60;
 If E<-60 Then E:=-60;
 { division par une puissance de dix exacte : resultat arrondi correctement,
   le meme sous OS2PC et sous Free Pascal (1/10^k est inexact) }
 If E>=10 Then V:=M*Pw10[E-10] Else V:=M/Pw10[10-E];
 If ((Bits Shr 16) And 8)<>0 Then V:=-V;
 DecodeReal:=V;
End;


{ ====================================================================== }
{       COMPILATEUR PERSONAL PASCAL -> 68000 : ANALYSE LEXICALE          }
{ ====================================================================== }

Const
 { jetons }
 T_EOF=0;  T_ID=1;   T_INT=2;  T_REAL=3; T_STR=4;
 T_PLUS=10;T_MINUS=11;T_STAR=12;T_SLASH=13;T_EQ=14;T_NE=15;T_LT=16;T_GT=17;
 T_LE=18;  T_GE=19;  T_LP=20;  T_RP=21;  T_LB=22; T_RB=23;T_DOT=24;T_COMMA=25;
 T_COLON=26;T_SEMI=27;T_CARET=28;T_ASSIGN=29;T_DOTDOT=30;T_AMP=31;T_BAR=32;
 T_TILDE=33;T_AT=34;
 K_AND=100;K_ARRAY=101;K_BEGIN=102;K_CASE=103;K_CONST=104;K_DIV=105;K_DO=106;
 K_DOWNTO=107;K_ELSE=108;K_END=109;K_FILE=110;K_FOR=111;K_FUNCTION=112;
 K_GOTO=113;K_IF=114;K_IN=115;K_LABEL=116;K_LOOP=117;K_MOD=118;K_NIL=119;
 K_NOT=120;K_OF=121;K_OR=122;K_OTHERWISE=123;K_PACKED=124;K_PROCEDURE=125;
 K_PROGRAM=126;K_RECORD=127;K_REPEAT=128;K_SET=129;K_THEN=130;K_TO=131;
 K_TYPE=132;K_UNTIL=133;K_VAR=134;K_WHILE=135;K_WITH=136;
 NKEY=37;

 MAXSRC = 12000;
 MAXERR = 60;

Type
 TKeyTab = Array[1..NKEY] Of String[10];

Const
 KeyWords : TKeyTab = ('AND','ARRAY','BEGIN','CASE','CONST','DIV','DO','DOWNTO',
  'ELSE','END','FILE','FOR','FUNCTION','GOTO','IF','IN','LABEL','LOOP','MOD',
  'NIL','NOT','OF','OR','OTHERWISE','PACKED','PROCEDURE','PROGRAM','RECORD',
  'REPEAT','SET','THEN','TO','TYPE','UNTIL','VAR','WHILE','WITH');

Type
 TCompOpts = Record
  ProgType  : Integer;      { 0 GEM, 1 TOS, 2 ACC }
  PauseErr  : Boolean;
  ChainLink : Boolean;
  FullDebug : Boolean;
  PrintList : Boolean;
  RangeChk  : Boolean;
  ClearVars : Boolean;
  StackChk  : Boolean;
 End;

 TErrRec = Record
  Line,Col,Num : Integer;
  Msg : String[100];
 End;

Var
 Conf    : TCompOpts;       { options (boite de dialogue) }
 Opt     : TCompOpts;       { options actives pendant la compilation (directives) }
 SpaceS,SpaceU : Integer;     (* directives S et U (Ko), -1 : absente *)
 LongIntOn : Boolean;       (* directive L+ : INTEGER devient LONG_INTEGER *)
 SrcL    : Array[1..MAXSRC] Of PString;
 SrcN    : Integer;
 IncL    : Array[1..3000] Of PString;
 IncN    : Integer;
 InInc   : Boolean;
 IncI    : Integer;
 CurLn   : Integer;         { ligne courante du fichier principal }
 CurTxt  : String;
 CurPos  : Integer;
 CurBase : String;          { nom du fichier source }
 Tok     : Integer;
 TokS    : String;
 TokI    : LongInt;
 TokR    : Double;
 TokLine,TokCol : Integer;
 PrevLine,PrevCol : Integer;
 CErrs   : Array[1..MAXERR] Of TErrRec;
 CErrN   : Integer;
 CHalt   : Boolean;          { compilation interrompue }
 CGoEdit : Boolean;          { l'utilisateur veut aller dans l'editeur }
 ListHook: Boolean;
 SrcFileName : String;
 ModuleMode,ExportOn : Boolean;
 ExpName : Array[1..60] Of String[8];
 ExpLab  : Array[1..60] Of Integer;
 ExpN    : Integer;
 ExtName : Array[1..60] Of String[8];
 ExtFirst,ExtCnt : Array[1..60] Of Integer;
 ExtN    : Integer;
 ExtPos  : Array[1..3000] Of LongInt;
 ExtPosN : Integer;

Function CompilerErrorHook(Line,Col,Num: Integer; Const Msg: String): Integer; Forward;
Procedure CompilerListHook(Ln: Integer; Const S: String); Forward;

Function ErrMsg(N: Integer): String;
Begin
 Case N Of
  1: ErrMsg:=T3('Identifier expected','Identificateur attendu','Bezeichner erwartet');
  3: ErrMsg:=T3('Undefined identifier','Identificateur non d'#130'fini','Unbekannter Bezeichner');
  4: ErrMsg:=T3('Duplicate identifier','Identificateur en double','Bezeichner doppelt');
  5: ErrMsg:=T3('Type mismatch','Types incompatibles','Typen unvertraeglich');
  6: ErrMsg:=T3('Illegal expression','Expression ill'#130'gale','Unerlaubter Ausdruck');
  7: ErrMsg:=T3('Constant expected','Constante attendue','Konstante erwartet');
  8: ErrMsg:=T3('Type expected','Type attendu','Typ erwartet');
  9: ErrMsg:=T3('Ordinal type expected','Type ordinal attendu','Ordinaltyp erwartet');
  10: ErrMsg:=T3('Boolean expression expected','Expression bool'#130'enne attendue','Boolescher Ausdruck erwartet');
  11: ErrMsg:=T3('Integer value expected','Valeur enti'#138're attendue','Ganzzahl erwartet');
  12: ErrMsg:=T3('Variable expected','Variable attendue','Variable erwartet');
  13: ErrMsg:=T3('Wrong number or type of parameters','Nombre ou type de param'#138'tres incorrect','Falsche Parameter');
  14: ErrMsg:=T3('Not a procedure','Ce n''est pas une proc'#130'dure','Keine Prozedur');
  15: ErrMsg:=T3('Unterminated string','Cha'#140'ne non termin'#130'e','String nicht beendet');
  16: ErrMsg:=T3('Unterminated comment','Commentaire non termin'#130,'Kommentar nicht beendet');
  17: ErrMsg:=T3('Illegal character','Caract'#138're ill'#130'gal','Unerlaubtes Zeichen');
  18: ErrMsg:=T3('Number too large','Nombre trop grand','Zahl zu gross');
  19: ErrMsg:=T3('Statement expected','Instruction attendue','Anweisung erwartet');
  20: ErrMsg:=T3('Label not declared','Etiquette non d'#130'clar'#130'e','Marke nicht deklariert');
  21: ErrMsg:=T3('Unexpected end of file','Fin de fichier inattendue','Unerwartetes Dateiende');
  22: ErrMsg:=T3('Unknown record field','Champ d''enregistrement inconnu','Unbekanntes Feld');
  23: ErrMsg:=T3('Not an array or string','Ce n''est pas un tableau','Kein Feld');
  24: ErrMsg:=T3('Not a pointer','Ce n''est pas un pointeur','Kein Zeiger');
  25: ErrMsg:=T3('Not a record','Ce n''est pas un enregistrement','Kein Verbund');
  26: ErrMsg:=T3('Program too large','Programme trop grand','Programm zu gross');
  27: ErrMsg:=T3('Branch too far','Saut trop loin','Sprung zu weit');
  28: ErrMsg:=T3('Include file not found','Fichier d''inclusion introuvable','Include-Datei fehlt');
  29: ErrMsg:=T3('Nested include not allowed','Inclusion imbriqu'#130'e interdite','Verschachteltes Include');
  30: ErrMsg:=T3('Invalid set element','El'#130'ment d''ensemble invalide','Ungueltiges Mengenelement');
  31: ErrMsg:=T3('Invalid string operation','Op'#130'ration de cha'#140'ne invalide','Ungueltige Stringoperation');
  32: ErrMsg:=T3('Invalid case label','Etiquette CASE invalide','Ungueltige CASE-Marke');
  33: ErrMsg:=T3('Forward declaration not resolved','D'#130'claration forward non r'#130'solue','Forward nicht aufgeloest');
  34: ErrMsg:=T3('Too many errors','Trop d''erreurs','Zu viele Fehler');
  35: ErrMsg:=T3('Illegal assignment','Affectation ill'#130'gale','Unerlaubte Zuweisung');
  36: ErrMsg:=T3('Division by zero','Division par z'#130'ro','Division durch Null');
  37: ErrMsg:=T3('Real value not allowed here','Valeur r'#130'elle interdite ici','Real hier nicht erlaubt');
  38: ErrMsg:=T3('Invalid file operation','Op'#130'ration de fichier invalide','Ungueltige Dateioperation');
  39: ErrMsg:=T3('Invalid type size','Taille de type invalide','Ungueltige Typgroesse');
  40: ErrMsg:=T3('Bad directive','Directive incorrecte','Falsche Direktive');
  41: ErrMsg:=T3('Too many symbols','Trop de symboles','Zu viele Symbole');
  42: ErrMsg:=T3('Value out of range','Valeur hors limites','Wert ausser Bereich');
  43: ErrMsg:=T3('Not a function','Ce n''est pas une fonction','Keine Funktion');
  44: ErrMsg:=T3('Illegal use of identifier','Utilisation ill'#130'gale de l''identificateur','Falsche Verwendung');
  45: ErrMsg:=T3('Procedure nesting too deep','Imbrication de proc'#130'dures trop profonde','Verschachtelung zu tief');
 Else ErrMsg:=T3('Syntax error','Erreur de syntaxe','Syntaxfehler');
 End;
End;

Procedure CompError(Num: Integer; Const Msg: String);
Var R: Integer;
Begin
 If CHalt Then Exit;
 If CErrN>=MAXERR Then Begin CHalt:=True;Exit;End;
 Inc(CErrN);
 CErrs[CErrN].Line:=TokLine;CErrs[CErrN].Col:=TokCol;
 CErrs[CErrN].Num:=Num;CErrs[CErrN].Msg:=Copy(Msg,1,100);
 R:=CompilerErrorHook(TokLine,TokCol,Num,Msg);
 If R>=2 Then Begin CHalt:=True;If R=3 Then CGoEdit:=True;End;
End;

Function PPNum(N: Integer): Integer;
{ numero d'erreur de Personal Pascal (fichier ERRORS.TXT) }
Begin
 Case N Of
  1: PPNum:=2;   3: PPNum:=104;  4: PPNum:=101;  5: PPNum:=145;  6: PPNum:=58;
  7: PPNum:=50;  8: PPNum:=10;   9: PPNum:=115;  10: PPNum:=135; 11: PPNum:=15;
  12: PPNum:=59; 13: PPNum:=126; 14: PPNum:=174; 15: PPNum:=202; 16: PPNum:=401;
  17: PPNum:=400; 18: PPNum:=203; 19: PPNum:=6;  20: PPNum:=167; 21: PPNum:=401;
  22: PPNum:=152; 23: PPNum:=138; 24: PPNum:=141; 25: PPNum:=140; 26: PPNum:=253;
  27: PPNum:=253; 28: PPNum:=403; 29: PPNum:=406; 30: PPNum:=136; 31: PPNum:=134;
  32: PPNum:=147; 33: PPNum:=117; 35: PPNum:=150; 36: PPNum:=300; 37: PPNum:=124;
  38: PPNum:=116; 39: PPNum:=398; 40: PPNum:=394; 41: PPNum:=250; 42: PPNum:=303;
  43: PPNum:=174; 44: PPNum:=103; 45: PPNum:=251;
 Else PPNum:=6;
 End;
End;

Function PPText(N: Integer): String;
Begin
 PPText:='';
 Case N Of
  2: PPText:='Identifier expected';
  10: PPText:='Error in type';
  15: PPText:='Integer expected';
  50: PPText:='Error in constant';
  58: PPText:='Error in <factor> (bad expression)';
  59: PPText:='Error in variable';
  101: PPText:='Identifier declared twice';
  103: PPText:='Identifier is not of the appropriate class';
  104: PPText:='Undeclared identifier';
  115: PPText:='Base type must be a scalar or a subrange';
  117: PPText:='Unsatisfied forward reference';
  124: PPText:='F-format for reals only';
  126: PPText:='Number of parameters does not agree with declaration';
  134: PPText:='Illegal type of operand(s)';
  135: PPText:='Type of operand must be boolean';
  136: PPText:='Set element type must be scalar or subrange';
  138: PPText:='Type of variable is not array';
  140: PPText:='Type of variable is not record';
  141: PPText:='Type of variable must be file or pointer';
  145: PPText:='Type conflict';
  147: PPText:='Label type incompatible with selecting expression';
  150: PPText:='Assignment to standard function is not allowed';
  152: PPText:='No such field in this record';
  167: PPText:='Undeclared label';
  174: PPText:='Pascal function or procedure expected';
  202: PPText:='String constant must not exceed source line';
  203: PPText:='Integer constant exceeds range';
  250: PPText:='Too many scopes of nested identifiers';
  251: PPText:='Too many nested procedures or functions';
  253: PPText:='Procedure too long';
  300: PPText:='Division by zero';
  303: PPText:='Value to be assigned is out of bounds';
  394: PPText:='GEMDOS, BIOS, XBIOS, C, EXTERNAL or FORWARD expected';
  398: PPText:='Implementation restriction';
  400: PPText:='Illegal character in text';
  401: PPText:='Unexpected end of input';
  403: PPText:='Error in reading include file';
  406: PPText:='Include file not legal';
 End;
End;

Procedure Err(N: Integer);
Var P: Integer; T: String;
Begin
 P:=PPNum(N);
 T:=ErrMsg(N);
 If (Lang=0) And (PPText(P)<>'') Then T:=PPText(P);
 CompError(P,T);
End;

Procedure ErrExp(Const What: String);
Var P: Integer; T: String;
Begin
 P:=6;
 If What=';' Then P:=14 Else If What=')' Then P:=4 Else If What=':' Then P:=5
 Else If What='OF' Then P:=8 Else If What='(' Then P:=9 Else If What='[' Then P:=11
 Else If What=']' Then P:=12 Else If What='END' Then P:=13 Else If What='=' Then P:=16
 Else If What='BEGIN' Then P:=17 Else If What='.' Then P:=20 Else If What=':=' Then P:=51
 Else If What='THEN' Then P:=52 Else If What='UNTIL' Then P:=53 Else If What='DO' Then P:=54;
 CompError(P,''''+What+''' '+T3('expected','attendu','erwartet'));
End;

{ ------------------------------ sources -------------------------------- }

Function LoadLines(Const Name: String; Include: Boolean): Boolean;
Var S: String; Buf: PBytes; Len,P,Q: LongInt;
Begin
 LoadLines:=False;
 If Not VfsLoad(Name,Buf,Len) Then Exit;
 If Include Then IncN:=0 Else SrcN:=0;
 P:=0;
 While P<Len Do Begin
  S:='';Q:=P;
  While (Q<Len) And (Buf^[Q]<>10) And (Buf^[Q]<>13) Do Begin If Length(S)<255 Then S:=S+Chr(Buf^[Q]);Inc(Q);End;
  If (Q<Len) And (Buf^[Q]=13) Then Inc(Q);
  If (Q<Len) And (Buf^[Q]=10) Then Inc(Q);
  If (Q>=Len) And (S='') And (Q=P) Then Break;
  P:=Q;
  If Include Then Begin
   If IncN<3000 Then Begin Inc(IncN);IncL[IncN]:=NewStr(S);End;
  End Else Begin
   If SrcN<MAXSRC Then Begin Inc(SrcN);SrcL[SrcN]:=NewStr(S);End;
  End;
 End;
 BigFree(Buf,Len+16);
 LoadLines:=True;
End;

Procedure FreeSource;
Var I: Integer;
Begin
 For I:=1 To SrcN Do FreeStr(SrcL[I]);
 For I:=1 To IncN Do FreeStr(IncL[I]);
 SrcN:=0;IncN:=0;
End;

Function ReadLineRaw(Var S: String): Boolean;
{ ligne suivante (inclusion ou source principal) }
Begin
 ReadLineRaw:=False;
 If InInc Then Begin
  If IncI<IncN Then Begin Inc(IncI);S:=IncL[IncI]^;ReadLineRaw:=True;Exit;End;
  InInc:=False;
 End;
 If CurLn<SrcN Then Begin
  Inc(CurLn);S:=SrcL[CurLn]^;ReadLineRaw:=True;
  If Opt.PrintList And ListHook Then CompilerListHook(CurLn,S);
 End;
End;

Function Peek1: Char;
Begin
 If CurPos<=Length(CurTxt) Then Peek1:=CurTxt[CurPos] Else Peek1:=#0;
End;

Function Peek2: Char;
Begin
 If CurPos+1<=Length(CurTxt) Then Peek2:=CurTxt[CurPos+1] Else Peek2:=#0;
End;

Function NextLineOk: Boolean;
Var S: String;
Begin
 If ReadLineRaw(S) Then Begin CurTxt:=S;CurPos:=1;NextLineOk:=True;End
 Else NextLineOk:=False;
End;

{ texte des bibliotheques integrees GEMCONST, GEMTYPE et GEMSUBS (sans les mots CONST et TYPE) }
Procedure IncAdd(Const S: String);
Begin
 If IncN<3000 Then Begin Inc(IncN);IncL[IncN]:=NewStr(S);End;
End;

Function BuiltinInc(Const Bn: String): Boolean;
Begin
 BuiltinInc:=True;IncN:=0;
 If Bn='GEMCONST.PAS' Then Begin
  IncAdd('G_Name = 1; G_Close = 2; G_Full = 4; G_Move = 8; G_Info = 16; G_Size = 32;');
  IncAdd('G_UpArrow = 64; G_DnArrow = 128; G_VSlide = 256; G_LArrow = 512; G_RArrow = 1024;');
  IncAdd('G_HSlide = 2048; G_All = 4095;');
  IncAdd('E_Keyboard = 1; E_Button = 2; E_MRect_1 = 4; E_MRect_2 = 8; E_Message = 16; E_Timer = 32;');
  IncAdd('MN_Selected = 10; WM_Redraw = 20; WM_Topped = 21; WM_Closed = 22; WM_Fulled = 23;');
  IncAdd('WM_Arrowed = 24; WM_HSlid = 25; WM_VSlid = 26; WM_Sized = 27; WM_Moved = 28; WM_NewTop = 29;');
  IncAdd('AC_Open = 40; AC_Close = 41;');
  IncAdd('WA_UpPage = 0; WA_DnPage = 1; WA_UpLine = 2; WA_DnLine = 3;');
  IncAdd('WA_LfPage = 4; WA_RtPage = 5; WA_LfLine = 6; WA_RtLine = 7;');
  IncAdd('G_Box = 20; G_Text = 21; G_BoxText = 22; G_Image = 23; G_IBox = 25; G_Button = 26;');
  IncAdd('G_BoxChar = 27; G_String = 28; G_FText = 29; G_FBoxText = 30; G_Icon = 31; G_Title = 32;');
  IncAdd('Selectable = 1; Default = 2; Exit_Btn = 4; Editable = 8; Radio_Btn = 16;');
  IncAdd('Touch_Exit = 64; Hide_Tree = 128;');
  IncAdd('Normal = 0; Selected = 1; Crossed = 2; Checked = 4; Disabled = 8; Outlined = 16; Shadowed = 32;');
  IncAdd('System_Font = 3; Small_Font = 5; TE_Left = 0; TE_Right = 1; TE_Center = 2;');
  IncAdd('Replace_Mode = 1; Trans_Mode = 2; XOR_Mode = 3; Rev_Trans_Mode = 4;');
  IncAdd('White = 0; Black = 1; Red = 2; Green = 3; Blue = 4; Cyan = 5; Yellow = 6; Magenta = 7;');
  IncAdd('Light_Gray = 8; Dark_Gray = 9; Dark_Red = 10; Dark_Green = 11; Dark_Blue = 12;');
  IncAdd('Dark_Cyan = 13; Dark_Yellow = 14; Dark_Magenta = 15;');
  IncAdd('Arrow = 0; Text_Cursor = 1; Bee = 2; Hourglass = 2; Point_Hand = 3; Flat_Hand = 4;');
  IncAdd('Thin_Cross = 5; Thick_Cross = 6; Outln_Cross = 7;');
  IncAdd('WF_Kind = 1; WF_Name = 2; WF_Info = 3; WF_WorkXYWH = 4; WF_CurrXYWH = 5; WF_PrevXYWH = 6;');
  IncAdd('WF_FullXYWH = 7; WF_HSlide = 8; WF_VSlide = 9; WF_Top = 10; WF_HSlSize = 15; WF_VSlSize = 16;');
  IncAdd('None = 0; K_RShift = 1; K_LShift = 2; K_Ctrl = 4; K_Alt = 8;');
 End Else If Bn='GEMTYPE.PAS' Then Begin
  IncAdd('Str255 = STRING[255];');
  IncAdd('Window_Title = STRING[80];');
  IncAdd('Path_Name = STRING[80];');
  IncAdd('Menu_Ptr = LONG_INTEGER;');
  IncAdd('Dialog_Ptr = LONG_INTEGER;');
  IncAdd('Tree_Index = INTEGER;');
  IncAdd('Message_Buffer = ARRAY[0..15] OF INTEGER;');
  IncAdd('Mouse_Form = ARRAY[0..36] OF INTEGER;');
 End Else If Bn='GEMSUBS.PAS' Then Begin
  IncAdd('FUNCTION New_Menu(n_items: INTEGER; about: Str255): Menu_Ptr; EXTERNAL;');
  IncAdd('PROCEDURE Delete_Menu(m: Menu_Ptr); EXTERNAL;');
  IncAdd('FUNCTION Add_MTitle(m: Menu_Ptr; title: Str255): INTEGER; EXTERNAL;');
  IncAdd('FUNCTION Add_MItem(m: Menu_Ptr; title: INTEGER; item: Str255): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Draw_Menu(m: Menu_Ptr); EXTERNAL;');
  IncAdd('PROCEDURE Erase_Menu(m: Menu_Ptr); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Hilight(m: Menu_Ptr; title: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Normal(m: Menu_Ptr; title: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Check(m: Menu_Ptr; item: INTEGER; checked: BOOLEAN); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Enable(m: Menu_Ptr; item: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Disable(m: Menu_Ptr; item: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Menu_Text(m: Menu_Ptr; item: INTEGER; s: Str255); EXTERNAL;');
  IncAdd('FUNCTION Menu_Register(ap_id: INTEGER; name: Str255): INTEGER; EXTERNAL;');
  IncAdd('FUNCTION New_Window(flags: INTEGER; title: Str255; x, y, w, h: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Open_Window(wh, x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Close_Window(wh: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Delete_Window(wh: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Set_WSize(wh, x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Set_WName(wh: INTEGER; s: Str255); EXTERNAL;');
  IncAdd('PROCEDURE Set_WInfo(wh: INTEGER; s: Str255); EXTERNAL;');
  IncAdd('PROCEDURE Border_Rect(wh: INTEGER; VAR x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Work_Rect(wh: INTEGER; VAR x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE First_Rect(wh: INTEGER; VAR x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Next_Rect(wh: INTEGER; VAR x, y, w, h: INTEGER); EXTERNAL;');
  IncAdd('FUNCTION Rect_Intersect(x, y, w, h: INTEGER; VAR x2, y2, w2, h2: INTEGER): BOOLEAN; EXTERNAL;');
  IncAdd('FUNCTION Front_Window: INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Bring_To_Front(wh: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Set_Window(wh: INTEGER); EXTERNAL;');
  IncAdd('FUNCTION Get_Window: INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Wind_Get(wh, field: INTEGER; VAR g1, g2, g3, g4: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Wind_Set(wh, field, g1, g2, g3, g4: INTEGER); EXTERNAL;');
  IncAdd('FUNCTION Get_Event(mask, b_mask, b_state, n_clicks: INTEGER; ticks: LONG_INTEGER;');
  IncAdd('  m1_flag: BOOLEAN; m1x, m1y, m1w, m1h: INTEGER; m2_flag: BOOLEAN; m2x, m2y, m2w, m2h: INTEGER;');
  IncAdd('  VAR msg: Message_Buffer; VAR key, b_st, b_cnt, mx, my, kbd: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('FUNCTION New_Dialog(n_items, x, y, w, h: INTEGER): Dialog_Ptr; EXTERNAL;');
  IncAdd('PROCEDURE Delete_Dialog(d: Dialog_Ptr); EXTERNAL;');
  IncAdd('FUNCTION Add_DItem(d: Dialog_Ptr; typ, flags, x, y, w, h, thick, color: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('FUNCTION D_Color(border, text: INTEGER; opaque: BOOLEAN; pattern, interior: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Set_DText(d: Dialog_Ptr; item: INTEGER; s: Str255; font, just: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Set_DEdit(d: Dialog_Ptr; item: INTEGER; tmpl, valid, init: Str255; font, just: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Obj_SetState(d: Dialog_Ptr; item, state: INTEGER; redraw: BOOLEAN); EXTERNAL;');
  IncAdd('FUNCTION Obj_State(d: Dialog_Ptr; item: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Obj_SetFlags(d: Dialog_Ptr; item, flags: INTEGER); EXTERNAL;');
  IncAdd('FUNCTION Obj_Flags(d: Dialog_Ptr; item: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Center_Dialog(d: Dialog_Ptr); EXTERNAL;');
  IncAdd('FUNCTION Do_Dialog(d: Dialog_Ptr; start: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE Get_DEdit(d: Dialog_Ptr; item: INTEGER; VAR s: Str255); EXTERNAL;');
  IncAdd('FUNCTION Redo_Dialog(d: Dialog_Ptr; start: INTEGER): INTEGER; EXTERNAL;');
  IncAdd('PROCEDURE End_Dialog(d: Dialog_Ptr); EXTERNAL;');
  IncAdd('PROCEDURE Show_Dialog(d: Dialog_Ptr; item: INTEGER); EXTERNAL;');
  IncAdd('FUNCTION Get_In_File(VAR path, name: Path_Name): BOOLEAN; EXTERNAL;');
  IncAdd('FUNCTION Get_Out_File(title: Str255; VAR name: Path_Name): BOOLEAN; EXTERNAL;');
  IncAdd('PROCEDURE Set_MForm(VAR form: Mouse_Form); EXTERNAL;');
  IncAdd('FUNCTION Load_Resource(name: Str255): BOOLEAN; EXTERNAL;');
  IncAdd('PROCEDURE Free_Resource; EXTERNAL;');
  IncAdd('PROCEDURE Find_Menu(n: INTEGER; VAR m: Menu_Ptr); EXTERNAL;');
  IncAdd('PROCEDURE Find_Dialog(n: INTEGER; VAR d: Dialog_Ptr); EXTERNAL;');
  IncAdd('PROCEDURE Find_Alert(n: INTEGER; VAR s: Str255); EXTERNAL;');
  IncAdd('PROCEDURE Sys_Font_Size(VAR cw, ch, bw, bh: INTEGER); EXTERNAL;');
  IncAdd('PROCEDURE Begin_Update; EXTERNAL;');
  IncAdd('PROCEDURE End_Update; EXTERNAL;');
 End Else BuiltinInc:=False;
End;

Procedure Directive(Const D: String);
{ D = texte entre le signe dollar d accolade ouvrante et l accolade fermante }
Var C: Char; S: String; I,N: Integer; On: Boolean; Nm,Bn,Dir0: String;
Begin
 S:=D;
 If S='' Then Exit;
 C:=UpCase(S[1]);
 If (C='I') And (Length(S)>1) And (S[2]<>'+') And (S[2]<>'-') Then Begin
  Nm:=TrimStr(Copy(S,2,100));
  If InInc Then Begin Err(29);Exit;End;
  Bn:=ShortName(Nm);
  If Pos('.',Bn)=0 Then Bn:=Bn+'.PAS';
  Dir0:=Copy(SrcFileName,1,Length(SrcFileName)-Length(ShortName(SrcFileName)));
  If LoadLines(Dir0+Bn,True) Or LoadLines(Bn,True) Or LoadLines(Nm,True) Then Begin InInc:=True;IncI:=0;End
  Else If (Upper(Bn)='GEMSUBS.PAS') Or (Upper(Bn)='AUXSUBS.PAS') Or
          (Upper(Bn)='GEMCONST.PAS') Or (Upper(Bn)='GEMTYPE.PAS') Then Begin
   { bibliotheque integree }
   If BuiltinInc(Upper(Bn)) Then Begin InInc:=True;IncI:=0;End;
  End Else Err(28);
  Exit;
 End;
 I:=1;
 While I<=Length(S) Do Begin
  C:=UpCase(S[I]);
  If (C>='A') And (C<='Z') Then Begin
   On:=True;
   If (I<Length(S)) And (S[I+1]='-') Then On:=False;
   Case C Of
    'R': Opt.RangeChk:=On;
    'P': Opt.StackChk:=On;
    'C': Opt.ClearVars:=On;
    'D': Opt.FullDebug:=On;
    'A': If On Then Opt.ProgType:=2;
    'M': ModuleMode:=On;
    'L': LongIntOn:=On;
    'E': ExportOn:=On;
    'T': Opt.StackChk:=On;
    'S','U': Begin
      N:=0;
      While (I<Length(S)) And (S[I+1]>='0') And (S[I+1]<='9') Do Begin N:=N*10+Ord(S[I+1])-48;Inc(I);End;
      If C='S' Then Begin
       If SpaceU>=0 Then Err(40) Else SpaceS:=N;
      End Else Begin
       If SpaceS>=0 Then Err(40) Else SpaceU:=N;
      End;
     End;
   End;
  End;
  Inc(I);
 End;
End;

Procedure SkipBlanks;
Var C: Char; Dir: String; Depth: Integer; Close1: Char;
Begin
 Repeat
  C:=Peek1;
  If CurPos>Length(CurTxt) Then Begin
   If Not NextLineOk Then Exit;
  End Else If C<=' ' Then Inc(CurPos)
  Else If (C='{') Or ((C='(') And (Peek2='*')) Then Begin
   Dir:='';
   If C='{' Then Begin Close1:='}';Inc(CurPos);End Else Begin Close1:=')';Inc(CurPos,2);End;
   If (Peek1='$') Then Begin
    Inc(CurPos);
    While (CurPos<=Length(CurTxt)) And (CurTxt[CurPos]<>'}') And
          Not ((Close1=')') And (CurTxt[CurPos]='*') And (Peek2=')')) Do Begin
     Dir:=Dir+CurTxt[CurPos];Inc(CurPos);
    End;
   End;
   Depth:=1;
   Repeat
    If CurPos>Length(CurTxt) Then Begin
     If Not NextLineOk Then Begin TokLine:=CurLn;TokCol:=1;Err(16);Exit;End;
    End Else If Close1='}' Then Begin
     If CurTxt[CurPos]='}' Then Begin Dec(Depth);Inc(CurPos);End
     Else If CurTxt[CurPos]='{' Then Begin Inc(Depth);Inc(CurPos);End
     Else Inc(CurPos);
    End Else Begin
     If (CurTxt[CurPos]='*') And (Peek2=')') Then Begin Dec(Depth);Inc(CurPos,2);End
     Else If (CurTxt[CurPos]='(') And (Peek2='*') Then Begin Inc(Depth);Inc(CurPos,2);End
     Else Inc(CurPos);
    End;
   Until Depth=0;
   If Dir<>'' Then Directive(Dir);
  End Else Exit;
 Until False;
End;

Function IsLetter(C: Char): Boolean;
Begin
 IsLetter:=((C>='A') And (C<='Z')) Or ((C>='a') And (C<='z')) Or (C='_');
End;

Function IsDig(C: Char): Boolean;
Begin
 IsDig:=(C>='0') And (C<='9');
End;

Function IsHex(C: Char): Boolean;
Begin
 IsHex:=IsDig(C) Or ((C>='A') And (C<='F')) Or ((C>='a') And (C<='f'));
End;

Procedure NextTok;
Var C: Char; I: Integer; S: String; V: Double; Cd: Integer; L: Int64; Q: Boolean;
Begin
 PrevLine:=TokLine;PrevCol:=TokCol;
 If CHalt Then Begin Tok:=T_EOF;Exit;End;
 SkipBlanks;
 TokLine:=CurLn;TokCol:=CurPos;
 If InInc Then TokLine:=CurLn;
 TokS:='';TokI:=0;
 If CurPos>Length(CurTxt) Then Begin Tok:=T_EOF;Exit;End;
 C:=CurTxt[CurPos];
 If IsLetter(C) Then Begin
  While (CurPos<=Length(CurTxt)) And (IsLetter(CurTxt[CurPos]) Or IsDig(CurTxt[CurPos])) Do Begin
   TokS:=TokS+UpCase(CurTxt[CurPos]);Inc(CurPos);
  End;
  Tok:=T_ID;
  For I:=1 To NKEY Do If KeyWords[I]=TokS Then Tok:=99+I;
  Exit;
 End;
 If IsDig(C) Or ((C='$') And IsHex(Peek2)) Or ((C='"') And IsHex(Peek2)) Then Begin
  If (C='$') Or (C='"') Then Begin
   Inc(CurPos);L:=0;
   While (CurPos<=Length(CurTxt)) And IsHex(CurTxt[CurPos]) Do Begin
    S:=UpCase(CurTxt[CurPos]);
    If S[1]>='A' Then L:=L*16+Ord(S[1])-55 Else L:=L*16+Ord(S[1])-48;
    If L>$FFFFFFFF Then Begin Err(18);L:=0;End;
    Inc(CurPos);
   End;
   If L>$7FFFFFFF Then L:=L-$100000000;
   TokI:=L;Tok:=T_INT;Exit;
  End;
  S:='';
  While (CurPos<=Length(CurTxt)) And IsDig(CurTxt[CurPos]) Do Begin S:=S+CurTxt[CurPos];Inc(CurPos);End;
  Q:=False;
  If (Peek1='.') And IsDig(Peek2) Then Begin
   Q:=True;S:=S+'.';Inc(CurPos);
   While (CurPos<=Length(CurTxt)) And IsDig(CurTxt[CurPos]) Do Begin S:=S+CurTxt[CurPos];Inc(CurPos);End;
  End;
  If (UpCase(Peek1)='E') And (IsDig(Peek2) Or (((Peek2='-') Or (Peek2='+')) And
     (CurPos+2<=Length(CurTxt)) And IsDig(CurTxt[CurPos+2]))) Then Begin
   Q:=True;S:=S+'E';Inc(CurPos);
   If (Peek1='-') Or (Peek1='+') Then Begin S:=S+Peek1;Inc(CurPos);End;
   While (CurPos<=Length(CurTxt)) And IsDig(CurTxt[CurPos]) Do Begin S:=S+CurTxt[CurPos];Inc(CurPos);End;
  End;
  If Q Then Begin
   Val(S,V,Cd);
   If Cd<>0 Then Begin Err(18);V:=0;End;
   TokR:=V;Tok:=T_REAL;
  End Else Begin
   Val(S,L,Cd);
   If (Cd<>0) Or (L>2147483647) Then Begin Err(18);L:=0;End;
   TokI:=L;Tok:=T_INT;
  End;
  Exit;
 End;
 If (C='''') Or (C='#') Then Begin
  S:='';
  Repeat
   If Peek1='''' Then Begin
    Inc(CurPos);
    Repeat
     If CurPos>Length(CurTxt) Then Begin Err(15);Break;End;
     If CurTxt[CurPos]='''' Then Begin
      If Peek2='''' Then Begin S:=S+'''';Inc(CurPos,2);End
      Else Begin Inc(CurPos);Break;End;
     End Else Begin S:=S+CurTxt[CurPos];Inc(CurPos);End;
    Until False;
   End Else If Peek1='#' Then Begin
    Inc(CurPos);L:=0;
    While IsDig(Peek1) Do Begin L:=L*10+Ord(Peek1)-48;Inc(CurPos);End;
    S:=S+Chr(L And 255);
   End Else Break;
  Until False;
  TokS:=S;Tok:=T_STR;
  Exit;
 End;
 Inc(CurPos);
 Case C Of
  '+': Tok:=T_PLUS;
  '-': Tok:=T_MINUS;
  '*': Tok:=T_STAR;
  '/': Tok:=T_SLASH;
  '=': Tok:=T_EQ;
  '<': If Peek1='>' Then Begin Tok:=T_NE;Inc(CurPos);End
       Else If Peek1='=' Then Begin Tok:=T_LE;Inc(CurPos);End
       Else Tok:=T_LT;
  '>': If Peek1='=' Then Begin Tok:=T_GE;Inc(CurPos);End Else Tok:=T_GT;
  '(': Tok:=T_LP;
  ')': Tok:=T_RP;
  '[': Tok:=T_LB;
  ']': Tok:=T_RB;
  '.': If Peek1='.' Then Begin Tok:=T_DOTDOT;Inc(CurPos);End
       Else If Peek1=')' Then Begin Tok:=T_RB;Inc(CurPos);End
       Else Tok:=T_DOT;
  ',': Tok:=T_COMMA;
  ':': If Peek1='=' Then Begin Tok:=T_ASSIGN;Inc(CurPos);End Else Tok:=T_COLON;
  ';': Tok:=T_SEMI;
  '^': Tok:=T_CARET;
  '&': Tok:=T_AMP;
  '|': Tok:=T_BAR;
  '~': Tok:=T_TILDE;
  '@': Tok:=T_CARET;
 Else
  Err(17);Tok:=T_EOF;
  If Not CHalt Then NextTok;
 End;
End;

Procedure LexInit(Const Name: String);
Begin
 CurLn:=0;CurTxt:='';CurPos:=1;InInc:=False;IncI:=0;
 TokLine:=1;TokCol:=1;PrevLine:=1;PrevCol:=1;
 CErrN:=0;CHalt:=False;CGoEdit:=False;
 ModuleMode:=False;ExportOn:=False;ExpN:=0;ExtN:=0;ExtPosN:=0;LongIntOn:=False;SpaceS:=-1;SpaceU:=-1;
 Opt:=Conf;
End;

Procedure Skip(T: Integer);
Begin
 If Tok=T Then NextTok Else Begin
  Case T Of
   T_SEMI: ErrExp(';');
   T_COLON: ErrExp(':');
   T_RP: ErrExp(')');
   T_RB: ErrExp(']');
   T_LP: ErrExp('(');
   T_EQ: ErrExp('=');
   T_ASSIGN: ErrExp(':=');
   T_DOT: ErrExp('.');
   T_COMMA: ErrExp(',');
   K_END: ErrExp('END');
   K_THEN: ErrExp('THEN');
   K_DO: ErrExp('DO');
   K_OF: ErrExp('OF');
   K_UNTIL: ErrExp('UNTIL');
   K_BEGIN: ErrExp('BEGIN');
  Else Err(0);
  End;
 End;
End;


{ ====================================================================== }
{         COMPILATEUR : TYPES, SYMBOLES ET GENERATION DE CODE 68000      }
{ ====================================================================== }

Const
 TK_INT=1;TK_LONG=2;TK_BYTE=3;TK_BOOL=4;TK_CHAR=5;TK_ENUM=6;TK_SUB=7;TK_REAL=8;
 TK_STR=9;TK_ARR=10;TK_REC=11;TK_PTR=12;TK_SET=13;TK_FILE=14;TK_NIL=15;TK_VOID=16;
 TY_INT=1;TY_LONG=2;TY_BYTE=3;TY_BOOL=4;TY_CHAR=5;TY_REAL=6;TY_STR=7;TY_NIL=8;
 TY_TEXT=9;TY_VOID=10;TY_STRLIT=11;TY_SETE=12;

 SK_CONST=1;SK_TYPE=2;SK_VAR=3;SK_PROC=4;SK_FUNC=5;SK_STD=6;SK_STDFILE=7;
 SK_WITH=8;

 MAXTY=1500;MAXSYM=3500;MAXFLD=4000;MAXPARM=2000;MAXND=4000;MAXLAB=9000;
 MAXFIX=12000;MAXREL=12000;MAXLIT=3000;MAXWITH=12;MAXPEND=60;
 CODEMAX=262144;
 G_BIAS=32760;

Type
 TTy = Record
  K    : Byte;
  Size : LongInt;
  Lo,Hi: LongInt;
  Base : Integer;
  Idx  : Integer;
  F1   : Integer;
 End;

 TFld = Record
  Name : String[40];
  Ty   : Integer;
  Off  : LongInt;
  Next : Integer;
 End;

 TParm = Record
  Name : String[40];
  Ty   : Integer;
  Ref  : Boolean;
  Off  : LongInt;       { decalage sur la pile (par rapport a A6) }
  Slot : Integer;
  Proc : Integer;       { > 0 : parametre procedural, symbole modele de la signature }
 End;

 TSym = Record
  Name  : String[40];
  K     : Byte;
  Ty    : Integer;
  Lvl   : Integer;
  Off   : LongInt;
  RVal  : Double;
  SVal  : PString;       { chaine d'une constante (dans le tas) }
  Ref   : Boolean;
  PFirst: Integer;
  PCnt  : Integer;
  PSize : LongInt;
  Fwd   : Boolean;
  Std   : Integer;
  Dir   : Byte;           { 1 GEMDOS 2 BIOS 3 XBIOS 4 externe }
  DirN  : Integer;
  Lab   : Integer;        { etiquette du point d'entree }
  Res   : Integer;        { variable resultat (fonction) }
  Tpl   : Integer;        { > 0 : parametre procedural, symbole modele }
 End;

 TAddr = Record
  M : Byte;               { 0 globale (A4), 1 locale (A6), 2 relative a A0 }
  D : LongInt;
 End;

 TFix = Record
  Pos : LongInt;
  Lab : Integer;
  Kind: Byte;
 End;

 TLit = Record
  Lab : Integer;
  K   : Byte;             { 0 chaine, 1 reel }
  S   : PString;          { dans le tas }
  R   : Double;
 End;

 TWith = Record
  Ty  : Integer;
  Slot: LongInt;
  Lvl : Integer;
 End;

 PCodeBuf = ^TCodeBuf;
 TCodeBuf = Array[0..CODEMAX-1] Of Byte;

Type
 TFlArr = Array[1..MAXFLD] Of TFld;
 TPmArr = Array[1..MAXPARM] Of TParm;
 TSyArr = Array[1..MAXSYM] Of TSym;
 TLabNmArr = Array[1..MAXLAB] Of String[24];

Var
 Ty     : Array[1..MAXTY] Of TTy;
 TyN    : Integer;
 Fl     : ^TFlArr;         { tables dans le tas (image < 4 Mo) }
 FlN    : Integer;
 Pm     : ^TPmArr;
 PmN    : Integer;
 Sy     : ^TSyArr;
 SyN    : Integer;
 Code   : PCodeBuf;
 CP     : LongInt;
 LabPos : Array[1..MAXLAB] Of LongInt;
 LabNm  : ^TLabNmArr;
 LabExt : Array[1..MAXLAB] Of Boolean;
 LabN   : Integer;
 Fix    : Array[1..MAXFIX] Of TFix;
 FixN   : Integer;
 Rel    : Array[1..MAXREL] Of LongInt;
 RelN   : Integer;
 Lits   : Array[1..MAXLIT] Of TLit;
 LitN   : Integer;
 Withs  : Array[1..MAXWITH] Of TWith;
 WithN  : Integer;
 CurLvl : Integer;
 LocSize: LongInt;
 GSize  : LongInt;
 CurFunc: Integer;          { symbole de la procedure en cours de compilation }
 ProgName : String;
 PendTy : Array[1..MAXPEND] Of Integer;
 PendNm : Array[1..MAXPEND] Of String[40];
 PendN  : Integer;
 EntryLab,MainLab : Integer;
 SymNames : Array[1..400] Of String[12];
 SymAddrLab : Array[1..400] Of Integer;
 SymCnt : Integer;
 MaxLocal : LongInt;

{ ------------------------------- types -------------------------------- }

Function NewTy(K: Byte; Size: LongInt): Integer;
Begin
 If TyN>=MAXTY Then Begin Err(41);NewTy:=1;Exit;End;
 Inc(TyN);
 Ty[TyN].K:=K;Ty[TyN].Size:=Size;Ty[TyN].Lo:=0;Ty[TyN].Hi:=0;
 Ty[TyN].Base:=0;Ty[TyN].Idx:=0;Ty[TyN].F1:=0;
 NewTy:=TyN;
End;

Procedure InitTypes;
Var T: Integer;
Begin
 TyN:=0;
 T:=NewTy(TK_INT,2);Ty[T].Lo:=-32768;Ty[T].Hi:=32767;
 T:=NewTy(TK_LONG,4);Ty[T].Lo:=-2147483647;Ty[T].Hi:=2147483647;
 T:=NewTy(TK_BYTE,1);Ty[T].Lo:=0;Ty[T].Hi:=255;
 T:=NewTy(TK_BOOL,1);Ty[T].Lo:=0;Ty[T].Hi:=1;
 T:=NewTy(TK_CHAR,1);Ty[T].Lo:=0;Ty[T].Hi:=255;
 T:=NewTy(TK_REAL,8);
 T:=NewTy(TK_STR,82);Ty[T].Hi:=80;
 T:=NewTy(TK_NIL,4);
 T:=NewTy(TK_FILE,4);Ty[T].Base:=0;
 T:=NewTy(TK_VOID,0);
 T:=NewTy(TK_STR,258);Ty[T].Hi:=255;
 T:=NewTy(TK_SET,32);Ty[T].Base:=TY_INT;
End;

Function IsOrd(T: Integer): Boolean;
Begin
 IsOrd:=Ty[T].K In [TK_INT,TK_LONG,TK_BYTE,TK_BOOL,TK_CHAR,TK_ENUM,TK_SUB];
End;

Function Root(T: Integer): Integer;
Begin
 While Ty[T].K=TK_SUB Do T:=Ty[T].Base;
 Root:=T;
End;

Function IsIntLike(T: Integer): Boolean;
Begin
 T:=Root(T);
 IsIntLike:=Ty[T].K In [TK_INT,TK_LONG,TK_BYTE];
End;

Function IsNum(T: Integer): Boolean;
Begin
 IsNum:=IsIntLike(T) Or (Ty[T].K=TK_REAL);
End;

Function IsStrLike(T: Integer): Boolean;
Begin
 IsStrLike:=(Ty[T].K=TK_STR);
End;

Function IsAgg(T: Integer): Boolean;
Begin
 IsAgg:=Ty[T].K In [TK_STR,TK_ARR,TK_REC,TK_SET];
End;

Function OrdSize(Lo,Hi: LongInt): LongInt;
Begin
 If (Lo>=0) And (Hi<=255) Then OrdSize:=1
 Else If (Lo>=-32768) And (Hi<=32767) Then OrdSize:=2
 Else OrdSize:=4;
End;

Function MakeSub(Base: Integer; Lo,Hi: LongInt): Integer;
Var T: Integer;
Begin
 T:=NewTy(TK_SUB,OrdSize(Lo,Hi));
 Ty[T].Base:=Root(Base);Ty[T].Lo:=Lo;Ty[T].Hi:=Hi;
 MakeSub:=T;
End;

Function MakeStr(Max: LongInt): Integer;
Var T: Integer;
Begin
 If (Max<1) Or (Max>255) Then Begin Err(39);Max:=80;End;
 T:=NewTy(TK_STR,(Max+2) And (Not 1));Ty[T].Hi:=Max;
 MakeStr:=T;
End;

Function MakeArr(Idx,Elem: Integer): Integer;
Var T: Integer; N: LongInt; Es: LongInt;
Begin
 T:=NewTy(TK_ARR,0);
 Ty[T].Idx:=Idx;Ty[T].Base:=Elem;
 N:=Ty[Idx].Hi-Ty[Idx].Lo+1;
 If N<1 Then N:=1;
 Es:=Ty[Elem].Size;
 If (Es>1) And Odd(Es) Then Es:=Es+1;
 Ty[T].Size:=N*Es;
 If Odd(Ty[T].Size) Then Ty[T].Size:=Ty[T].Size+1;
 MakeArr:=T;
End;

Function ElemStride(T: Integer): LongInt;
Var Es: LongInt;
Begin
 Es:=Ty[Ty[T].Base].Size;
 If (Es>1) And Odd(Es) Then Es:=Es+1;
 ElemStride:=Es;
End;

Function MakePtr(Target: Integer): Integer;
Var T: Integer;
Begin
 T:=NewTy(TK_PTR,4);Ty[T].Base:=Target;MakePtr:=T;
End;

Function MakeSet(Base: Integer): Integer;
Var T: Integer;
Begin
 T:=NewTy(TK_SET,32);Ty[T].Base:=Base;MakeSet:=T;
End;

Function MakeFile(Elem: Integer): Integer;
Var T: Integer;
Begin
 T:=NewTy(TK_FILE,4);Ty[T].Base:=Elem;MakeFile:=T;
End;

Function FindFld(T: Integer; Const Nm: String): Integer;
Var F: Integer;
Begin
 FindFld:=0;
 F:=Ty[T].F1;
 While F<>0 Do Begin
  If Fl^[F].Name=Nm Then Begin FindFld:=F;Exit;End;
  F:=Fl^[F].Next;
 End;
End;

{ compatibilite d'affectation de types (sans conversion) }
Function SameTy(A,B: Integer): Boolean;
Begin
 If A=B Then Begin SameTy:=True;Exit;End;
 If IsIntLike(A) And IsIntLike(B) Then Begin SameTy:=True;Exit;End;
 If IsOrd(A) And IsOrd(B) Then Begin SameTy:=(Root(A)=Root(B));Exit;End;
 If (Ty[A].K=TK_STR) And (Ty[B].K=TK_STR) Then Begin SameTy:=True;Exit;End;
 If (Ty[A].K=TK_REAL) And (Ty[B].K=TK_REAL) Then Begin SameTy:=True;Exit;End;
 If (Ty[A].K=TK_PTR) And (Ty[B].K=TK_NIL) Then Begin SameTy:=True;Exit;End;
 If (Ty[A].K=TK_NIL) And (Ty[B].K=TK_PTR) Then Begin SameTy:=True;Exit;End;
 If (Ty[A].K=TK_PTR) And (Ty[B].K=TK_PTR) Then Begin
  SameTy:=(Ty[A].Base=Ty[B].Base) Or (Ty[A].Base=0) Or (Ty[B].Base=0);Exit;
 End;
 If (Ty[A].K=TK_SET) And (Ty[B].K=TK_SET) Then Begin
  SameTy:=(Ty[B].Base=TY_INT) Or (Root(Ty[A].Base)=Root(Ty[B].Base)) Or
          (IsIntLike(Ty[A].Base) And IsIntLike(Ty[B].Base));Exit;
 End;
 If (Ty[A].K=TK_ARR) And (Ty[B].K=TK_ARR) Then Begin
  SameTy:=(Ty[A].Size=Ty[B].Size) And (Ty[A].Base=Ty[B].Base);Exit;
 End;
 SameTy:=False;
End;

{ ------------------------------ symboles ------------------------------- }

Function FindSym(Const Nm: String): Integer;
Var I: Integer;
Begin
 For I:=SyN DownTo 1 Do
  If Sy^[I].Name=Nm Then Begin FindSym:=I;Exit;End;
 FindSym:=0;
End;

Function AddSym(Const Nm: String; K: Byte; T: Integer): Integer;
Var I: Integer;
Begin
 If SyN>=MAXSYM Then Begin Err(41);AddSym:=SyN;Exit;End;
 { doublon dans la portee courante ? }
 I:=SyN;
 While (I>0) And (Sy^[I].Lvl=CurLvl) Do Begin
  If (Sy^[I].Name=Nm) And (Nm<>'') And (Sy^[I].K<>SK_WITH) Then Begin
   If Not (Sy^[I].Fwd) Then Err(4);
   Break;
  End;
  Dec(I);
 End;
 Inc(SyN);
 FillChar(Sy^[SyN],SizeOf(TSym),0);
 Sy^[SyN].Name:=Nm;Sy^[SyN].K:=K;Sy^[SyN].Ty:=T;Sy^[SyN].Lvl:=CurLvl;
 AddSym:=SyN;
End;

Procedure DefConst(Const Nm: String; T: Integer; V: LongInt);
Var I: Integer;
Begin
 I:=AddSym(Nm,SK_CONST,T);Sy^[I].Off:=V;
End;

Procedure DefType(Const Nm: String; T: Integer);
Var I: Integer;
Begin
 I:=AddSym(Nm,SK_TYPE,T);
End;

{ ------------------------- emission du code --------------------------- }

Procedure E8(B: LongInt);
Begin
 If CP>=CODEMAX-16 Then Begin
  If Not CHalt Then Err(26);
  CHalt:=True;Exit;
 End;
 Code^[CP]:=B And $FF;Inc(CP);
End;

Procedure E16(W: LongInt);
Begin
 E8((W Shr 8) And $FF);E8(W And $FF);
End;

Procedure E32(L: LongInt);
Begin
 E16((L Shr 16) And $FFFF);E16(L And $FFFF);
End;

Procedure Put16(Pos,W: LongInt);
Begin
 If (Pos>=0) And (Pos<CODEMAX-2) Then Begin
  Code^[Pos]:=(W Shr 8) And $FF;Code^[Pos+1]:=W And $FF;
 End;
End;

Procedure Put32(Pos,L: LongInt);
Begin
 Put16(Pos,(L Shr 16) And $FFFF);Put16(Pos+2,L And $FFFF);
End;

Function NewLab: Integer;
Begin
 If LabN>=MAXLAB Then Begin Err(26);NewLab:=1;Exit;End;
 Inc(LabN);LabPos[LabN]:=-1;NewLab:=LabN;
End;

Procedure Place(L: Integer);
Begin
 LabPos[L]:=CP;
End;

Procedure BraLab(CC: Integer; L: Integer);
{ Bcc.W vers une etiquette (CC : 0 BRA, 1 BSR, 6 BNE, 7 BEQ ...) }
Begin
 E16($6000 Or (CC Shl 8));
 If FixN<MAXFIX Then Begin
  Inc(FixN);Fix[FixN].Pos:=CP;Fix[FixN].Lab:=L;Fix[FixN].Kind:=0;
 End Else Err(26);
 E16(0);
End;

Procedure AbsLab(Op: LongInt; L: Integer);
{ instruction avec operande absolu long = adresse d'une etiquette (relogee) }
Begin
 E16(Op);
 If FixN<MAXFIX Then Begin
  Inc(FixN);Fix[FixN].Pos:=CP;Fix[FixN].Lab:=L;Fix[FixN].Kind:=1;
 End Else Err(26);
 If RelN<MAXREL Then Begin Inc(RelN);Rel[RelN]:=CP;End Else Err(26);
 E32(0);
End;

Function BccS(CC: Integer): LongInt;
Begin
 E16($6000 Or (CC Shl 8));
 BccS:=CP-2;
End;

Procedure PatchS(Pos: LongInt);
Var D: LongInt;
Begin
 D:=CP-(Pos+2);
 If (D<0) Or (D>127) Then Err(27)
 Else Code^[Pos+1]:=D;
End;

Function LitStr(Const S: String): Integer;
Begin
 If LitN>=MAXLIT Then Begin Err(26);LitStr:=1;Exit;End;
 Inc(LitN);
 Lits[LitN].Lab:=NewLab;Lits[LitN].K:=0;FreeStr(Lits[LitN].S);Lits[LitN].S:=NewStr(S);
 LitStr:=Lits[LitN].Lab;
End;

Function LitReal(R: Double): Integer;
Begin
 If LitN>=MAXLIT Then Begin Err(26);LitReal:=1;Exit;End;
 Inc(LitN);
 Lits[LitN].Lab:=NewLab;Lits[LitN].K:=1;Lits[LitN].R:=R;
 LitReal:=Lits[LitN].Lab;
End;

{ ---- instructions de base ---- }

Procedure PushD0;  Begin E16($2F00); End;
Procedure PopD1;   Begin E16($221F); End;
Procedure PopD0;   Begin E16($201F); End;
Procedure PushA0;  Begin E16($2F08); End;
Procedure PopA0;   Begin E16($205F); End;

Procedure LoadImm(V: LongInt);
Begin
 If (V>=-128) And (V<=127) Then E16($7000 Or (V And $FF))
 Else Begin E16($203C);E32(V);End;
End;

Procedure PushImm(V: LongInt);
Begin
 E16($2F3C);E32(V);
End;

Procedure Svc(N: Integer);
Begin
 E16($303C);E16(N);E16($4E46);
End;

Procedure ErrStub(C: Integer);
Begin
 PushImm(C);Svc(S_ERR);
End;

Procedure Normalize(Var A: TAddr);
Begin
 Case A.M Of
  0: If (A.D-G_BIAS<-32768) Or (A.D-G_BIAS>32767) Then Begin Err(26);A.D:=G_BIAS;End;
  1: If (A.D<-32768) Or (A.D>32767) Then Begin Err(26);A.D:=0;End;
  2: If (A.D<-32768) Or (A.D>32767) Then Begin
      E16($D1FC);E32(A.D);A.D:=0;
     End;
 End;
End;

Function ARegOf(A: TAddr): Integer;
Begin
 Case A.M Of
  0: ARegOf:=4;
  1: ARegOf:=6;
 Else ARegOf:=0;
 End;
End;

Function ADisp(A: TAddr): LongInt;
Begin
 If A.M=0 Then ADisp:=A.D-G_BIAS Else ADisp:=A.D;
End;

Procedure LeaA0(A: TAddr);
Begin
 Normalize(A);
 Case A.M Of
  0: Begin E16($41EC);E16(ADisp(A));End;
  1: Begin E16($41EE);E16(ADisp(A));End;
 Else If A.D<>0 Then Begin E16($41E8);E16(A.D);End;
 End;
End;

Procedure PeaOf(A: TAddr);
Begin
 Normalize(A);
 Case A.M Of
  0: Begin E16($486C);E16(ADisp(A));End;
  1: Begin E16($486E);E16(ADisp(A));End;
 Else Begin E16($4868);E16(A.D);End;
 End;
End;

{ charge une valeur ordinale (taille Sz) de l'adresse A dans D0 }
Procedure LdOrd(A: TAddr; Sz: LongInt);
Begin
 Normalize(A);
 Case Sz Of
  1: Begin E16($7000);E16($1028 Or ARegOf(A));E16(ADisp(A));End;
  2: Begin E16($3028 Or ARegOf(A));E16(ADisp(A));E16($48C0);End;
 Else Begin E16($2028 Or ARegOf(A));E16(ADisp(A));End;
 End;
End;

{ range D0 dans l'adresse A }
Procedure StOrd(A: TAddr; Sz: LongInt);
Var Base: LongInt;
Begin
 Normalize(A);
 Case Sz Of
  1: Base:=$1000;
  2: Base:=$3000;
 Else Base:=$2000;
 End;
 E16(Base Or (ARegOf(A) Shl 9) Or (5 Shl 6));
 E16(ADisp(A));
End;

{ D0:D1 <- reel a l'adresse A ; reel D0:D1 -> adresse A }
Procedure LdReal(A: TAddr);
Var B: TAddr;
Begin
 Normalize(A);
 E16($2028 Or ARegOf(A));E16(ADisp(A));
 B:=A;B.D:=B.D+4;
 Normalize(B);
 E16($2228 Or ARegOf(B));E16(ADisp(B));
End;

Procedure StReal(A: TAddr);
Var B: TAddr;
Begin
 Normalize(A);
 E16($2000 Or (ARegOf(A) Shl 9) Or (5 Shl 6));E16(ADisp(A));
 B:=A;B.D:=B.D+4;
 Normalize(B);
 E16($2001 Or (ARegOf(B) Shl 9) Or (5 Shl 6));E16(ADisp(B));
End;

Procedure PushReal;
Begin
 E16($2F01);E16($2F00);       { MOVE.L D1,-(A7) ; MOVE.L D0,-(A7) }
End;

Procedure TstD0;
Begin
 E16($4A80);
End;

{ copie de N octets de (A1) vers (A0) }
Procedure BlockCopy(N: LongInt);
Var L: Integer; W: LongInt;
Begin
 W:=(N+1) Div 2;
 If W<=0 Then Exit;
 If W=1 Then Begin E16($30D9);Exit;End;
 If W=2 Then Begin E16($20D9);Exit;End;
 E16($203C);E32(W-1);              { MOVE.L #w-1,D0 }
 L:=CP;
 E16($30D9);                       { MOVE.W (A1)+,(A0)+ }
 E16($51C8);E16(L-(CP));           { DBRA D0,loop }
End;

Procedure BlockClear(N: LongInt);
{ met a zero N octets a partir de (A0) }
Var W: LongInt; L: LongInt;
Begin
 W:=(N+1) Div 2;
 If W<=0 Then Exit;
 E16($203C);E32(W-1);
 L:=CP;
 E16($4258);                       { CLR.W (A0)+ }
 E16($51C8);E16(L-CP);
End;

Procedure AdjSP(N: LongInt);
{ reajuste la pile : LEA N(A7),A7 }
Begin
 If N=0 Then Exit;
 If N<=8 Then Begin E16($508F Or ((N And 7) Shl 9));End
 Else Begin E16($4FEF);E16(N);End;
End;


{ ====================================================================== }
{          COMPILATEUR : EXPRESSIONS (ARBRE) ET GENERATION DE CODE       }
{ ====================================================================== }

Const
 N_INT=1;N_REAL=2;N_STR=3;N_CHR=4;N_NIL=5;N_VAR=6;N_FIELD=7;N_INDEX=8;N_SIDX=9;
 N_DEREF=10;N_FUNC=11;N_STD=12;N_UN=13;N_BIN=14;N_CONV=15;N_SET=16;N_RNG=17;
 N_WITH=18;N_STDFILE=19;N_FBUF=20;N_PROCREF=21;
 B_ADD=1;B_SUB=2;B_MUL=3;B_DIV=4;B_MOD=5;B_RDIV=6;B_AND=7;B_OR=8;B_EQ=9;B_NE=10;
 B_LT=11;B_GT=12;B_LE=13;B_GE=14;B_IN=15;
 F_ABS=1;F_SQR=2;F_SQRT=3;F_SIN=4;F_COS=5;F_ATAN=6;F_LN=7;F_EXP=8;F_TRUNC=9;
 F_ROUND=10;F_ODD=11;F_ORD=12;F_CHR=13;F_SUCC=14;F_PRED=15;F_LENGTH=16;
 F_CONCAT=17;F_COPY=18;F_POS=19;F_EOF=20;F_EOLN=21;F_SIZEOF=22;F_RANDOM=23;
 F_PEEK=24;F_WPEEK=25;F_LPEEK=26;F_ADDR=27;F_STRTRUNC=28;F_UPCASE=29;F_SHL=30;F_SHR=31;F_INT=32;F_PWR=33;
 P_WRITE=40;P_WRITELN=41;P_READ=42;P_READLN=43;P_NEW=44;P_DISPOSE=45;P_MARK=46;
 P_RELEASE=47;P_INSERT=48;P_DELETE=49;P_RESET=50;P_REWRITE=51;P_CLOSE=52;
 P_SEEK=53;P_PAGE=54;P_HALT=55;P_POKE=56;P_WPOKE=57;P_LPOKE=58;P_MOVEB=59;
 P_GET=60;P_PUT=61;P_ERASE=62;P_PACK=63;P_UNPACK=64;
 NHOSTMAX=240;

Type
 TNode = Record
  Op  : Byte;
  Ty  : Integer;
  A,B : Integer;
  Nxt : Integer;
  V   : LongInt;
  R   : Double;
  Sym : Integer;
  Len : Integer;
 End;

Var
 Nd   : Array[1..MAXND] Of TNode;
 NdN  : Integer;
 HSvc : Array[1..NHOSTMAX] Of Integer;
 HSig : Array[1..NHOSTMAX] Of String[8];
 HRes : Array[1..NHOSTMAX] Of Char;
 HNm  : Array[1..NHOSTMAX] Of String[24];
 HostN: Integer;
 GCVia : Integer;        { variable procedurale appelee par le GenCall suivant }

Function NewNd(Op: Byte; T: Integer): Integer;
Begin
 If NdN>=MAXND Then Begin Err(6);NdN:=1;End;
 Inc(NdN);
 FillChar(Nd[NdN],SizeOf(TNode),0);
 Nd[NdN].Op:=Op;Nd[NdN].Ty:=T;
 NewNd:=NdN;
End;

Function MkInt(V: LongInt; T: Integer): Integer;
Var N: Integer;
Begin
 N:=NewNd(N_INT,T);Nd[N].V:=V;MkInt:=N;
End;

Function IntTy(V: LongInt): Integer;
Begin
 If (V>=-32768) And (V<=32767) Then IntTy:=TY_INT Else IntTy:=TY_LONG;
End;

Function IsLval(N: Integer): Boolean;
Begin
 IsLval:=Nd[N].Op In [N_VAR,N_FIELD,N_INDEX,N_SIDX,N_DEREF,N_WITH,N_FBUF];
End;

Function MkStrNode(Const S: String): Integer;
Var N: Integer;
Begin
 N:=NewNd(N_STR,TY_STRLIT);
 Nd[N].V:=LitStr(S);Nd[N].Len:=Length(S);
 Nd[N].R:=0;
 MkStrNode:=N;
End;

Function ToReal(N: Integer): Integer;
Var M: Integer;
Begin
 If Ty[Nd[N].Ty].K=TK_REAL Then Begin ToReal:=N;Exit;End;
 If Nd[N].Op=N_INT Then Begin
  M:=NewNd(N_REAL,TY_REAL);Nd[M].R:=Nd[N].V;ToReal:=M;Exit;
 End;
 M:=NewNd(N_CONV,TY_REAL);Nd[M].A:=N;Nd[M].V:=1;ToReal:=M;
End;

Function IsCharArr(T: Integer): Boolean;
Begin
 IsCharArr:=(Ty[T].K=TK_ARR) And (Ty[Ty[T].Base].K=TK_CHAR);
End;

Function ToStrN(N: Integer): Integer;
Var M: Integer;
Begin
 If Ty[Nd[N].Ty].K=TK_STR Then Begin ToStrN:=N;Exit;End;
 If IsCharArr(Nd[N].Ty) Then Begin
  M:=NewNd(N_CONV,TY_STRLIT);Nd[M].A:=N;Nd[M].V:=3;ToStrN:=M;Exit;
 End;
 If Nd[N].Op=N_CHR Then Begin ToStrN:=MkStrNode(Chr(Nd[N].V And 255));Exit;End;
 M:=NewNd(N_CONV,TY_STRLIT);Nd[M].A:=N;Nd[M].V:=2;ToStrN:=M;
End;

{ force le noeud N a etre de type T (affectation / passage de parametre) }
Function Coerce(N: Integer; T: Integer): Integer;
Var K: Integer; E: Integer;
Begin
 Coerce:=N;
 If CHalt Then Exit;
 K:=Ty[T].K;
 If (K=TK_REAL) And IsIntLike(Nd[N].Ty) Then Begin Coerce:=ToReal(N);Exit;End;
 If (K=TK_STR) And ((Ty[Nd[N].Ty].K=TK_CHAR) Or (Ty[Nd[N].Ty].K=TK_STR) Or IsCharArr(Nd[N].Ty)) Then Begin
  Coerce:=ToStrN(N);Exit;
 End;
 If IsCharArr(T) And (Ty[Nd[N].Ty].K=TK_STR) Then Begin
  { affectation d'une chaine a un tableau de caracteres (ALFA, PACKED ARRAY OF CHAR) }
  If (Nd[N].Op=N_STR) And (Nd[N].Len>Ty[T].Size) Then Err(5);
  Exit;
 End;
 If (K=TK_CHAR) And (Ty[Nd[N].Ty].K=TK_STR) And (Nd[N].Op=N_STR) And (Nd[N].Len=1) Then Begin
  E:=NewNd(N_CHR,TY_CHAR);Nd[E].V:=Ord(' ');Coerce:=E;Err(5);Exit;
 End;
 If (K=TK_SET) And (Nd[N].Op=N_SET) Then Begin Nd[N].Ty:=T;Exit;End;
 If SameTy(T,Nd[N].Ty) Then Exit;
 Err(5);
End;

{ ------------------------- evaluation constante ----------------------- }

Function ConstEval(N: Integer; Var V: LongInt; Var R: Double; Var IsR: Boolean): Boolean;
Var V1,V2: LongInt; R1,R2: Double; I1,I2: Boolean; B: Integer;
Begin
 ConstEval:=False;V:=0;R:=0;IsR:=False;
 Case Nd[N].Op Of
  N_INT,N_CHR: Begin V:=Nd[N].V;ConstEval:=True;End;
  N_REAL: Begin R:=Nd[N].R;IsR:=True;ConstEval:=True;End;
  N_UN: If ConstEval(Nd[N].A,V1,R1,I1) Then Begin
    If Nd[N].V=1 Then Begin
     If I1 Then Begin R:=-R1;IsR:=True;End Else V:=-V1;
     ConstEval:=True;
    End Else If (Nd[N].V=2) And (Not I1) Then Begin
     If Ty[Nd[N].Ty].K=TK_BOOL Then V:=V1 Xor 1 Else V:=Not V1;
     ConstEval:=True;
    End;
   End;
  N_CONV: If (Nd[N].V=1) And ConstEval(Nd[N].A,V1,R1,I1) Then Begin
    R:=V1;IsR:=True;ConstEval:=True;
   End;
  N_BIN: If ConstEval(Nd[N].A,V1,R1,I1) And ConstEval(Nd[N].B,V2,R2,I2) Then Begin
    B:=Nd[N].V;
    If I1 Or I2 Then Begin
     If Not I1 Then R1:=V1;
     If Not I2 Then R2:=V2;
     IsR:=True;ConstEval:=True;
     Case B Of
      B_ADD: R:=R1+R2;
      B_SUB: R:=R1-R2;
      B_MUL: R:=R1*R2;
      B_RDIV: If R2<>0 Then R:=R1/R2 Else Begin Err(36);R:=0;End;
     Else ConstEval:=False;
     End;
    End Else Begin
     ConstEval:=True;
     Case B Of
      B_ADD: V:=V1+V2;
      B_SUB: V:=V1-V2;
      B_MUL: V:=V1*V2;
      B_DIV: If V2<>0 Then V:=V1 Div V2 Else Begin Err(36);V:=0;End;
      B_MOD: If V2<>0 Then V:=V1 Mod V2 Else Begin Err(36);V:=0;End;
      B_AND: V:=V1 And V2;
      B_OR: V:=V1 Or V2;
      B_RDIV: Begin If V2<>0 Then R:=V1/V2 Else R:=0;IsR:=True;End;
     Else ConstEval:=False;
     End;
    End;
   End;
 End;
End;

{ ------------------------- generation : adresses ---------------------- }

Procedure Expr(N: Integer); Forward;
Function GenAddr(N: Integer): TAddr; Forward;
Procedure AddrToA0(N: Integer); Forward;
Procedure GenCall(Sym: Integer; Args: Integer); Forward;
Procedure GenStdFunc(N: Integer); Forward;

{ A0 <- pointeur contenu a l'adresse A }
Procedure PtrToA0(A: TAddr);
Begin
 Normalize(A);
 E16($2040 Or (5 Shl 3) Or ARegOf(A));
 E16(ADisp(A));
End;

Procedure StaticTo(Hops: Integer);
{ A0 <- cadre de l'activation situee Hops niveaux plus haut (Hops>=1) }
Var I: Integer;
Begin
 E16($206E);E16(8);                   { MOVEA.L 8(A6),A0 }
 For I:=2 To Hops Do Begin E16($2068);E16(8);End;
End;

Function VarAddr(S: Integer): TAddr;
Var A: TAddr; Hops: Integer;
Begin
 If Sy^[S].Lvl<=1 Then Begin A.M:=0;A.D:=Sy^[S].Off;End
 Else If Sy^[S].Lvl=CurLvl Then Begin A.M:=1;A.D:=Sy^[S].Off;End
 Else Begin
  Hops:=CurLvl-Sy^[S].Lvl;
  If Hops<1 Then Hops:=1;
  StaticTo(Hops);
  A.M:=2;A.D:=Sy^[S].Off;
 End;
 If Sy^[S].Ref Then Begin
  PtrToA0(A);
  A.M:=2;A.D:=0;
 End;
 VarAddr:=A;
End;

Procedure RangeCheck(Lo,Hi: LongInt);
{ D0 dans [Lo,Hi] sinon erreur d'intervalle }
Var P1,P2: LongInt;
Begin
 E16($0C80);E32(Lo);                  { CMPI.L #lo,D0 }
 P1:=BccS(13);                        { BLT.S erreur }
 E16($0C80);E32(Hi);
 P2:=BccS(15);                        { BLE.S ok }
 PatchS(P1);
 ErrStub(1);
 PatchS(P2);
End;

Function GenAddr(N: Integer): TAddr;
Var A,B: TAddr; Lo,St: LongInt; T: Integer; P: LongInt; IsC: Boolean; V: LongInt; R: Double; IsR: Boolean;
Begin
 A.M:=0;A.D:=0;
 Case Nd[N].Op Of
  N_VAR: A:=VarAddr(Nd[N].Sym);
  N_WITH: Begin
    If Nd[N].Sym<=1 Then Begin B.M:=0;B.D:=Nd[N].V;End Else Begin B.M:=1;B.D:=Nd[N].V;End;
    PtrToA0(B);A.M:=2;A.D:=0;
   End;
  N_FIELD: Begin
    A:=GenAddr(Nd[N].A);
    A.D:=A.D+Nd[N].V;
   End;
  N_FBUF: Begin
    AddrToA0(Nd[N].A);PushA0;Svc(S_FBUF);E16($2040);
    A.M:=2;A.D:=0;
   End;
  N_DEREF: Begin
    If IsLval(Nd[N].A) Then Begin B:=GenAddr(Nd[N].A);PtrToA0(B);End
    Else Begin Expr(Nd[N].A);E16($2040);End;
    If Opt.StackChk Then Begin
     E16($2008);P:=BccS(6);ErrStub(3);PatchS(P);
    End;
    A.M:=2;A.D:=0;
   End;
  N_INDEX: Begin
    T:=Nd[Nd[N].A].Ty;
    St:=ElemStride(T);Lo:=Ty[Ty[T].Idx].Lo;
    B:=GenAddr(Nd[N].A);
    If ConstEval(Nd[N].B,V,R,IsR) And (Not IsR) Then Begin
     If (V<Lo) Or (V>Ty[Ty[T].Idx].Hi) Then Begin Err(42);V:=Lo;End;
     B.D:=B.D+(V-Lo)*St;
     A:=B;
    End Else Begin
     LeaA0(B);PushA0;
     Expr(Nd[N].B);
     If Opt.RangeChk Then RangeCheck(Lo,Ty[Ty[T].Idx].Hi);
     If Lo<>0 Then Begin E16($0480);E32(Lo);End;     { SUBI.L #lo,D0 }
     If St<>1 Then Begin
      Case St Of
       2: E16($D080);
       4: Begin E16($D080);E16($D080);End;
       8: Begin E16($D080);E16($D080);E16($D080);End;
      Else Begin E16($C1FC);E16(St);End;                { MULS #st,D0 }
      End;
     End;
     PopA0;
     E16($D1C0);                                         { ADDA.L D0,A0 }
     A.M:=2;A.D:=0;
    End;
   End;
  N_SIDX: Begin
    T:=Nd[Nd[N].A].Ty;
    If IsLval(Nd[N].A) Then Begin B:=GenAddr(Nd[N].A);End
    Else Begin Expr(Nd[N].A);E16($2040);B.M:=2;B.D:=0;End;
    If ConstEval(Nd[N].B,V,R,IsR) And (Not IsR) Then Begin
     B.D:=B.D+V;
     A:=B;
     If Opt.RangeChk And ((V<1) Or (V>Ty[T].Hi)) Then Err(42);
    End Else Begin
     LeaA0(B);PushA0;
     Expr(Nd[N].B);
     If Opt.RangeChk Then RangeCheck(1,Ty[T].Hi);
     PopA0;
     E16($D1C0);
     A.M:=2;A.D:=0;
    End;
   End;
 End;
 GenAddr:=A;
End;

{ adresse (dans A0) d'un noeud de type agrege ou lvalue }
Procedure AddrToA0(N: Integer);
Var A: TAddr;
Begin
 If IsLval(N) Then Begin A:=GenAddr(N);LeaA0(A);End
 Else Begin Expr(N);E16($2040);End;
End;

Procedure PushValue(N: Integer);
{ empile la valeur d'un noeud scalaire (long) ou reel (8 octets) }
Begin
 Expr(N);
 If Ty[Nd[N].Ty].K=TK_REAL Then PushReal Else PushD0;
End;

Procedure LoadNode(N: Integer);
Var A: TAddr; T: Integer;
Begin
 A:=GenAddr(N);
 T:=Nd[N].Ty;
 Case Ty[T].K Of
  TK_REAL: LdReal(A);
  TK_STR,TK_ARR,TK_REC,TK_SET: Begin LeaA0(A);E16($2008);End;
 Else LdOrd(A,Ty[T].Size);
 End;
End;

Procedure CondSet(CC: Integer);
{ D0 <- 1 si la condition CC est vraie }
Begin
 E16($50C0 Or (CC Shl 8));
 E16($0280);E32(1);
End;

Procedure GenBin(N: Integer);
Var Op,TA,TB: Integer; Small: Boolean; CC: Integer;
Begin
 Op:=Nd[N].V;
 TA:=Nd[Nd[N].A].Ty;TB:=Nd[Nd[N].B].Ty;
 { ensembles }
 If Op=B_IN Then Begin
  Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETIN);Exit;
 End;
 If (Ty[TA].K=TK_SET) Then Begin
  Case Op Of
   B_ADD: Begin Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETUNI);End;
   B_SUB: Begin Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETDIF);End;
   B_MUL: Begin Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETINT);End;
   B_EQ,B_NE: Begin
     Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETEQ);
     If Op=B_NE Then Begin E16($0A80);E32(1);End;
    End;
   B_LE: Begin Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;Svc(S_SETSUB);End;
   B_GE: Begin Expr(Nd[N].B);PushD0;Expr(Nd[N].A);PushD0;Svc(S_SETSUB);End;
  Else Err(5);
  End;
  Exit;
 End;
 { chaines }
 If Ty[TA].K=TK_STR Then Begin
  Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PushD0;
  If Op=B_ADD Then Svc(S_SCAT)
  Else Begin
   Svc(S_SCMP);TstD0;
   Case Op Of
    B_EQ: CC:=7; B_NE: CC:=6; B_LT: CC:=13; B_GT: CC:=14; B_LE: CC:=15;
   Else CC:=12;
   End;
   CondSet(CC);
  End;
  Exit;
 End;
 { reels }
 If (Ty[TA].K=TK_REAL) Or (Ty[TB].K=TK_REAL) Then Begin
  PushValue(Nd[N].A);PushValue(Nd[N].B);
  Case Op Of
   B_ADD: Svc(S_RADD);
   B_SUB: Svc(S_RSUB);
   B_MUL: Svc(S_RMUL);
   B_RDIV: Svc(S_RDIV);
  Else Begin
    Svc(S_RCMP);TstD0;
    Case Op Of
     B_EQ: CC:=7; B_NE: CC:=6; B_LT: CC:=13; B_GT: CC:=14; B_LE: CC:=15;
    Else CC:=12;
    End;
    CondSet(CC);
   End;
  End;
  Exit;
 End;
 { entiers, booleens, caracteres, enumeres, pointeurs }
 Expr(Nd[N].A);PushD0;Expr(Nd[N].B);PopD1;     { D1 = gauche, D0 = droite }
 Small:=(Ty[TA].Size<=2) And (Ty[TB].Size<=2);
 Case Op Of
  B_ADD: E16($D081);
  B_SUB: Begin E16($9280);E16($2001);End;
  B_MUL: If Small Then E16($C1C1)
         Else Begin E16($2F01);E16($2F00);Svc(S_MULL);End;
  B_DIV: If Small Then Begin E16($83C0);E16($48C1);E16($2001);End
         Else Begin E16($2F01);E16($2F00);Svc(S_DIVL);End;
  B_MOD: If Small Then Begin E16($83C0);E16($4841);E16($48C1);E16($2001);End
         Else Begin E16($2F01);E16($2F00);Svc(S_MODL);End;
  B_AND: E16($C081);
  B_OR: E16($8081);
 Else Begin
   E16($B280);                       { CMP.L D0,D1 }
   Case Op Of
    B_EQ: CC:=7; B_NE: CC:=6; B_LT: CC:=13; B_GT: CC:=14; B_LE: CC:=15;
   Else CC:=12;
   End;
   CondSet(CC);
  End;
 End;
End;

Procedure Expr(N: Integer);
Var A: TAddr; T: Integer; I: Integer; E: Integer;
Begin
 If CHalt Then Exit;
 Case Nd[N].Op Of
  N_INT,N_CHR: LoadImm(Nd[N].V);
  N_NIL: LoadImm(0);
  N_STDFILE: LoadImm(0);
  N_REAL: Begin
    AbsLab($41F9,LitReal(Nd[N].R));
    A.M:=2;A.D:=0;LdReal(A);
   End;
  N_STR: Begin AbsLab($41F9,Nd[N].V);E16($2008);End;
  N_VAR,N_FIELD,N_INDEX,N_SIDX,N_DEREF,N_WITH,N_FBUF: LoadNode(N);
  N_FUNC: Begin GCVia:=Nd[N].V;GenCall(Nd[N].Sym,Nd[N].A);End;
  N_STD: GenStdFunc(N);
  N_UN: Begin
    Expr(Nd[N].A);
    If Nd[N].V=3 Then Begin End
    Else If Nd[N].V=1 Then Begin
     If Ty[Nd[N].Ty].K=TK_REAL Then Begin PushReal;Svc(S_RNEG);End Else E16($4480);
    End Else Begin
     If Ty[Nd[N].Ty].K=TK_BOOL Then Begin E16($0A80);E32(1);End Else E16($4680);
    End;
   End;
  N_BIN: GenBin(N);
  N_CONV: Begin
    If Nd[N].V=3 Then Begin
     AddrToA0(Nd[N].A);PushA0;PushImm(Ty[Nd[Nd[N].A].Ty].Size);Svc(S_ARR2S);
    End Else Begin
     Expr(Nd[N].A);
     PushD0;
     If Nd[N].V=1 Then Svc(S_ITOR) Else Svc(S_C2S);
    End;
   End;
  N_SET: Begin
    Svc(S_SETNEW);
    E:=Nd[N].A;
    While E<>0 Do Begin
     PushD0;
     If Nd[E].Op=N_RNG Then Begin
      Expr(Nd[E].A);PushD0;Expr(Nd[E].B);PushD0;Svc(S_SETRNG);
     End Else Begin
      Expr(E);PushD0;Svc(S_SETADD);
     End;
     E:=Nd[E].Nxt;
    End;
   End;
 End;
End;

{ ------------------------- analyse des expressions -------------------- }

Function PExpr: Integer; Forward;

Function MkBin(Op: Integer; A,B: Integer): Integer;
Var TA,TB,RT,N: Integer; V1,V2: LongInt; R1,R2: Double; I1,I2: Boolean;
Begin
 TA:=Nd[A].Ty;TB:=Nd[B].Ty;
 RT:=TY_INT;
 { chaines et caracteres }
 If (Ty[TA].K=TK_STR) Or (Ty[TB].K=TK_STR) Or
    ((Ty[TA].K=TK_CHAR) And (Ty[TB].K=TK_CHAR) And (Op=B_ADD)) Then Begin
  If ((Ty[TA].K=TK_STR) Or (Ty[TA].K=TK_CHAR)) And ((Ty[TB].K=TK_STR) Or (Ty[TB].K=TK_CHAR)) Then Begin
   If (Ty[TA].K=TK_CHAR) And (Ty[TB].K=TK_CHAR) And (Op<>B_ADD) Then Begin
    { comparaison de caracteres }
   End Else Begin
    A:=ToStrN(A);B:=ToStrN(B);
    N:=NewNd(N_BIN,TY_BOOL);
    If Op=B_ADD Then Nd[N].Ty:=TY_STRLIT
    Else If Not (Op In [B_EQ,B_NE,B_LT,B_GT,B_LE,B_GE]) Then Err(31);
    Nd[N].V:=Op;Nd[N].A:=A;Nd[N].B:=B;
    MkBin:=N;Exit;
   End;
  End Else Begin Err(31);MkBin:=A;Exit;End;
 End;
 { ensembles }
 If (Ty[TA].K=TK_SET) Or (Ty[TB].K=TK_SET) Then Begin
  If Op=B_IN Then Begin
   If (Ty[TB].K<>TK_SET) Or (Not IsOrd(TA)) Then Begin Err(5);MkBin:=A;Exit;End;
   N:=NewNd(N_BIN,TY_BOOL);Nd[N].V:=B_IN;Nd[N].A:=A;Nd[N].B:=B;MkBin:=N;Exit;
  End;
  If (Ty[TA].K<>TK_SET) Or (Ty[TB].K<>TK_SET) Then Begin Err(5);MkBin:=A;Exit;End;
  If Op In [B_ADD,B_SUB,B_MUL] Then RT:=TA Else RT:=TY_BOOL;
  If Not (Op In [B_ADD,B_SUB,B_MUL,B_EQ,B_NE,B_LE,B_GE]) Then Err(5);
  If Nd[A].Op=N_SET Then Nd[A].Ty:=TB;
  If Nd[B].Op=N_SET Then Nd[B].Ty:=TA;
  N:=NewNd(N_BIN,RT);Nd[N].V:=Op;Nd[N].A:=A;Nd[N].B:=B;MkBin:=N;Exit;
 End;
 If Op=B_IN Then Begin Err(5);MkBin:=A;Exit;End;
 { numeriques }
 If (Ty[TA].K=TK_REAL) Or (Ty[TB].K=TK_REAL) Or (Op=B_RDIV) Then Begin
  If Not (IsNum(TA) And IsNum(TB)) Then Begin Err(5);MkBin:=A;Exit;End;
  A:=ToReal(A);B:=ToReal(B);
  If Op In [B_DIV,B_MOD,B_AND,B_OR] Then Begin Err(37);MkBin:=A;Exit;End;
  If Op=B_ADD Then RT:=TY_REAL Else If Op=B_SUB Then RT:=TY_REAL Else If Op=B_MUL Then RT:=TY_REAL
  Else If Op=B_RDIV Then RT:=TY_REAL Else RT:=TY_BOOL;
  N:=NewNd(N_BIN,RT);Nd[N].V:=Op;Nd[N].A:=A;Nd[N].B:=B;
  If ConstEval(N,V1,R1,I1) And I1 Then Begin
   N:=NewNd(N_REAL,TY_REAL);Nd[N].R:=R1;
  End;
  MkBin:=N;Exit;
 End;
 { ordinaux }
 If IsOrd(TA) And IsOrd(TB) Then Begin
  If Not SameTy(TA,TB) Then Err(5);
  If Op In [B_ADD,B_SUB,B_MUL,B_DIV,B_MOD] Then Begin
   If Not (IsIntLike(TA) And IsIntLike(TB)) Then Err(5);
   If (Ty[TA].Size<=2) And (Ty[TB].Size<=2) Then RT:=TY_INT Else RT:=TY_LONG;
   If (Op In [B_ADD,B_SUB,B_MUL]) And ((Ty[TA].Size>2) Or (Ty[TB].Size>2)) Then RT:=TY_LONG;
  End Else If Op In [B_AND,B_OR] Then Begin
   If Ty[Root(TA)].K=TK_BOOL Then RT:=TY_BOOL
   Else If IsIntLike(TA) Then Begin
    If (Ty[TA].Size<=2) And (Ty[TB].Size<=2) Then RT:=TY_INT Else RT:=TY_LONG;
   End Else Err(5);
  End Else RT:=TY_BOOL;
  N:=NewNd(N_BIN,RT);Nd[N].V:=Op;Nd[N].A:=A;Nd[N].B:=B;
  If RT<>TY_BOOL Then If ConstEval(N,V1,R1,I1) And (Not I1) Then Begin
   N:=NewNd(N_INT,IntTy(V1));Nd[N].V:=V1;
  End;
  MkBin:=N;Exit;
 End;
 { pointeurs }
 If ((Ty[TA].K=TK_PTR) Or (Ty[TA].K=TK_NIL)) And ((Ty[TB].K=TK_PTR) Or (Ty[TB].K=TK_NIL)) And
    (Op In [B_EQ,B_NE]) Then Begin
  N:=NewNd(N_BIN,TY_BOOL);Nd[N].V:=Op;Nd[N].A:=A;Nd[N].B:=B;MkBin:=N;Exit;
 End;
 Err(5);
 MkBin:=A;
End;

Function PSet: Integer;
Var First,Last,E,Lo,Hi: Integer; T: Integer;
Begin
 { '[' deja consomme }
 First:=0;Last:=0;T:=TY_INT;
 While (Tok<>T_RB) And (Tok<>T_EOF) And (Not CHalt) Do Begin
  E:=PExpr;
  If Not IsOrd(Nd[E].Ty) Then Err(30) Else T:=Nd[E].Ty;
  If Tok=T_DOTDOT Then Begin
   NextTok;
   Hi:=PExpr;
   Lo:=E;
   E:=NewNd(N_RNG,Nd[Lo].Ty);Nd[E].A:=Lo;Nd[E].B:=Hi;
  End;
  If First=0 Then First:=E Else Nd[Last].Nxt:=E;
  Last:=E;
  If Tok=T_COMMA Then NextTok Else Break;
 End;
 Skip(T_RB);
 E:=NewNd(N_SET,MakeSet(T));
 If First=0 Then Ty[Nd[E].Ty].Base:=TY_INT;
 Nd[E].A:=First;
 PSet:=E;
End;

Function PSelectors(N: Integer): Integer;
Var T,F,I,E: Integer;
Begin
 While Not CHalt Do Begin
  T:=Nd[N].Ty;
  If Tok=T_LB Then Begin
   NextTok;
   Repeat
    T:=Nd[N].Ty;
    E:=PExpr;
    If Ty[T].K=TK_ARR Then Begin
     If Not IsOrd(Nd[E].Ty) Then Err(9);
     I:=NewNd(N_INDEX,Ty[T].Base);Nd[I].A:=N;Nd[I].B:=E;N:=I;
    End Else If Ty[T].K=TK_STR Then Begin
     If Not IsIntLike(Nd[E].Ty) Then Err(11);
     I:=NewNd(N_SIDX,TY_CHAR);Nd[I].A:=N;Nd[I].B:=E;N:=I;
    End Else Begin Err(23);End;
    If Tok=T_COMMA Then NextTok Else Break;
   Until CHalt;
   Skip(T_RB);
  End Else If Tok=T_DOT Then Begin
   NextTok;
   If Ty[T].K<>TK_REC Then Begin Err(25);If Tok=T_ID Then NextTok;End
   Else If Tok<>T_ID Then Err(1)
   Else Begin
    F:=FindFld(T,TokS);
    If F=0 Then Err(22)
    Else Begin
     I:=NewNd(N_FIELD,Fl^[F].Ty);Nd[I].A:=N;Nd[I].V:=Fl^[F].Off;N:=I;
    End;
    NextTok;
   End;
  End Else If Tok=T_CARET Then Begin
   NextTok;
   If (Ty[T].K=TK_FILE) And (Ty[T].Base<>0) Then Begin
    I:=NewNd(N_FBUF,Ty[T].Base);Nd[I].A:=N;N:=I;
   End Else If Ty[T].K<>TK_PTR Then Err(24)
   Else Begin
    I:=NewNd(N_DEREF,Ty[T].Base);Nd[I].A:=N;N:=I;
   End;
  End Else Break;
 End;
 PSelectors:=N;
End;

{ le sous-programme S a-t-il la forme (signature) du modele T ? }
Function SigMatch(T,S: Integer): Boolean;
Var I: Integer; A,B: TParm;
Begin
 SigMatch:=False;
 If Sy^[T].K<>Sy^[S].K Then Exit;
 If Sy^[T].PCnt<>Sy^[S].PCnt Then Exit;
 If (Sy^[T].K=SK_FUNC) And (Not SameTy(Sy^[T].Ty,Sy^[S].Ty)) Then Exit;
 For I:=1 To Sy^[T].PCnt Do Begin
  A:=Pm^[Sy^[T].PFirst+I-1];B:=Pm^[Sy^[S].PFirst+I-1];
  If A.Ref<>B.Ref Then Exit;
  If (A.Proc<>0)<>(B.Proc<>0) Then Exit;
  If (A.Proc=0) And (Not SameTy(A.Ty,B.Ty)) Then Exit;
 End;
 SigMatch:=True;
End;

{ argument effectif pour un parametre procedural : nom d'un sous-programme }
Function PProcArg(Tpl: Integer): Integer;
Var S,N: Integer;
Begin
 N:=NewNd(N_PROCREF,TY_VOID);
 PProcArg:=N;
 If Tok<>T_ID Then Begin Err(1);Exit;End;
 S:=FindSym(TokS);
 If S=0 Then Begin Err(3);NextTok;Exit;End;
 NextTok;
 If ((Sy^[S].K=SK_PROC) Or (Sy^[S].K=SK_FUNC)) And (Sy^[S].Dir In [0,4]) Then Begin
  If Not SigMatch(Tpl,S) Then Err(5);
  Nd[N].Sym:=S;
 End Else If (Sy^[S].K=SK_VAR) And (Sy^[S].Tpl<>0) Then Begin
  If Not SigMatch(Tpl,Sy^[S].Tpl) Then Err(5);
  Nd[N].Sym:=S;
 End Else Err(5);
End;

{ analyse des arguments d'un appel de sous-programme utilisateur }
Function PArgs(S: Integer): Integer;
Var P,First,Last,E,I,Cnt: Integer; Pr: TParm;
Begin
 First:=0;Last:=0;
 Cnt:=Sy^[S].PCnt;
 If Cnt>0 Then Begin
  If Tok<>T_LP Then Begin ErrExp('(');PArgs:=0;Exit;End;
  NextTok;
  For I:=1 To Cnt Do Begin
   Pr:=Pm^[Sy^[S].PFirst+I-1];
   If Pr.Proc<>0 Then E:=PProcArg(Pr.Proc) Else E:=PExpr;
   If Pr.Proc<>0 Then Begin End
   Else If Pr.Ref Then Begin
    If Not IsLval(E) Then Err(12)
    Else If Not (SameTy(Pr.Ty,Nd[E].Ty) Or (Ty[Pr.Ty].K=TK_STR) And (Ty[Nd[E].Ty].K=TK_STR)) Then Err(5)
    Else If (Ty[Pr.Ty].K=TK_ARR) And (Ty[Nd[E].Ty].K<>TK_ARR) Then Err(5);
   End Else E:=Coerce(E,Pr.Ty);
   If First=0 Then First:=E Else Nd[Last].Nxt:=E;
   Last:=E;
   If I<Cnt Then Begin If Tok=T_COMMA Then NextTok Else Begin ErrExp(',');Break;End;End;
  End;
  Skip(T_RP);
 End Else If Tok=T_LP Then Begin
  NextTok;Skip(T_RP);
 End;
 PArgs:=First;
End;

Function PStdFunc(Id: Integer; Const Nm: String): Integer; Forward;

Function PFactorX(Dm: Integer): Integer;
Var S,N,E,F,I,T: Integer; Nm: String; V: LongInt; R: Double; IsR: Boolean;
Begin
 PFactorX:=MkInt(0,TY_INT);
 If CHalt Then Exit;
 Case Tok Of
  T_INT: Begin N:=MkInt(TokI,IntTy(TokI));NextTok;PFactorX:=N;End;
  T_REAL: Begin N:=NewNd(N_REAL,TY_REAL);Nd[N].R:=TokR;NextTok;PFactorX:=N;End;
  T_STR: Begin
    If Length(TokS)=1 Then Begin N:=NewNd(N_CHR,TY_CHAR);Nd[N].V:=Ord(TokS[1]);End
    Else N:=MkStrNode(TokS);
    NextTok;PFactorX:=N;
   End;
  K_NIL: Begin N:=NewNd(N_NIL,TY_NIL);NextTok;PFactorX:=N;End;
  T_LP: Begin
    NextTok;N:=PExpr;Skip(T_RP);PFactorX:=PSelectors(N);
   End;
  T_LB: Begin NextTok;PFactorX:=PSet;End;
  K_NOT,T_TILDE: Begin
    NextTok;N:=PFactorX(0);
    If Ty[Nd[N].Ty].K=TK_BOOL Then Begin
     E:=NewNd(N_UN,TY_BOOL);Nd[E].V:=2;Nd[E].A:=N;PFactorX:=E;
    End Else If IsIntLike(Nd[N].Ty) Then Begin
     E:=NewNd(N_UN,Nd[N].Ty);Nd[E].V:=2;Nd[E].A:=N;PFactorX:=E;
    End Else Begin Err(10);PFactorX:=N;End;
   End;
  T_MINUS: Begin
    NextTok;N:=PFactorX(0);
    If Not IsNum(Nd[N].Ty) Then Err(5);
    E:=NewNd(N_UN,Nd[N].Ty);Nd[E].V:=1;Nd[E].A:=N;
    If ConstEval(E,V,R,IsR) Then Begin
     If IsR Then Begin E:=NewNd(N_REAL,TY_REAL);Nd[E].R:=R;End
     Else Begin E:=MkInt(V,IntTy(V));End;
    End;
    PFactorX:=E;
   End;
  T_PLUS: Begin NextTok;PFactorX:=PFactorX(0);End;
  T_ID: Begin
    Nm:=TokS;
    { champs des enregistrements ouverts par WITH }
    For I:=WithN DownTo 1 Do Begin
     F:=FindFld(Withs[I].Ty,Nm);
     If F<>0 Then Begin
      N:=NewNd(N_WITH,Withs[I].Ty);Nd[N].V:=Withs[I].Slot;Nd[N].Sym:=Withs[I].Lvl;
      E:=NewNd(N_FIELD,Fl^[F].Ty);Nd[E].A:=N;Nd[E].V:=Fl^[F].Off;
      NextTok;
      PFactorX:=PSelectors(E);
      Exit;
     End;
    End;
    S:=FindSym(Nm);
    If S=0 Then Begin Err(3);NextTok;Exit;End;
    NextTok;
    Case Sy^[S].K Of
     SK_CONST: Begin
       T:=Sy^[S].Ty;
       If Ty[T].K=TK_REAL Then Begin N:=NewNd(N_REAL,TY_REAL);Nd[N].R:=Sy^[S].RVal;End
       Else If Ty[T].K=TK_STR Then Begin
        If Length(Sy^[S].SVal^)=1 Then Begin N:=NewNd(N_CHR,TY_CHAR);Nd[N].V:=Ord(Sy^[S].SVal^[1]);End
        Else N:=MkStrNode(Sy^[S].SVal^);
       End Else N:=MkInt(Sy^[S].Off,T);
       PFactorX:=N;
      End;
     SK_VAR: Begin
       If Sy^[S].Tpl<>0 Then Begin
        { appel d'une fonction recue en parametre }
        If Sy^[Sy^[S].Tpl].K<>SK_FUNC Then Begin Err(43);PFactorX:=MkInt(0,TY_INT);Exit;End;
        N:=NewNd(N_FUNC,Sy^[Sy^[S].Tpl].Ty);Nd[N].Sym:=Sy^[S].Tpl;Nd[N].V:=S;Nd[N].A:=PArgs(Sy^[S].Tpl);
        PFactorX:=PSelectors(N);
        Exit;
       End;
       N:=NewNd(N_VAR,Sy^[S].Ty);Nd[N].Sym:=S;
       PFactorX:=PSelectors(N);
      End;
     SK_STDFILE: Begin
       N:=NewNd(N_STDFILE,TY_TEXT);PFactorX:=N;
      End;
     SK_FUNC: Begin
       N:=NewNd(N_FUNC,Sy^[S].Ty);Nd[N].Sym:=S;Nd[N].A:=PArgs(S);
       PFactorX:=PSelectors(N);
      End;
     SK_PROC: Begin Err(43);PFactorX:=MkInt(0,TY_INT);End;
     SK_TYPE: Begin
       { conversion de type : Type(expr) }
       If Tok=T_LP Then Begin
        NextTok;N:=PExpr;Skip(T_RP);
        If (IsOrd(Sy^[S].Ty) Or (Ty[Sy^[S].Ty].K=TK_PTR)) And (IsOrd(Nd[N].Ty) Or (Ty[Nd[N].Ty].K=TK_PTR)) Then Begin
         If Nd[N].Op=N_INT Then E:=MkInt(Nd[N].V,Sy^[S].Ty)
         Else Begin E:=NewNd(N_UN,Sy^[S].Ty);Nd[E].V:=3;Nd[E].A:=N;End;
         PFactorX:=E;
        End Else Begin Err(5);PFactorX:=N;End;
       End Else Begin Err(44);End;
      End;
     SK_STD: PFactorX:=PStdFunc(Sy^[S].Std,Nm);
    Else Err(44);
    End;
  End;
 Else
  Err(6);
  If (Tok<>T_EOF) And (Tok<>T_SEMI) And (Tok<>K_END) Then NextTok;
 End;
End;

Function PFactor: Integer;
Begin
 PFactor:=PFactorX(0);
End;

Function PTerm: Integer;
Var N,M,Op: Integer;
Begin
 N:=PFactor;
 While (Tok=T_STAR) Or (Tok=T_SLASH) Or (Tok=K_DIV) Or (Tok=K_MOD) Or (Tok=K_AND) Or (Tok=T_AMP) Do Begin
  Case Tok Of
   T_STAR: Op:=B_MUL; T_SLASH: Op:=B_RDIV; K_DIV: Op:=B_DIV; K_MOD: Op:=B_MOD;
  Else Op:=B_AND;
  End;
  NextTok;
  M:=PFactor;
  N:=MkBin(Op,N,M);
 End;
 PTerm:=N;
End;

Function PSimple: Integer;
Var N,M,Op: Integer;
Begin
 N:=PTerm;
 While (Tok=T_PLUS) Or (Tok=T_MINUS) Or (Tok=K_OR) Or (Tok=T_BAR) Do Begin
  Case Tok Of
   T_PLUS: Op:=B_ADD; T_MINUS: Op:=B_SUB;
  Else Op:=B_OR;
  End;
  NextTok;
  M:=PTerm;
  N:=MkBin(Op,N,M);
 End;
 PSimple:=N;
End;

Function PExpr: Integer;
Var N,M,Op: Integer;
Begin
 N:=PSimple;
 Op:=0;
 Case Tok Of
  T_EQ: Op:=B_EQ; T_NE: Op:=B_NE; T_LT: Op:=B_LT; T_GT: Op:=B_GT;
  T_LE: Op:=B_LE; T_GE: Op:=B_GE; K_IN: Op:=B_IN;
 End;
 If Op<>0 Then Begin
  NextTok;
  M:=PSimple;
  N:=MkBin(Op,N,M);
 End;
 PExpr:=N;
End;

Function PBool: Integer;
Var N: Integer;
Begin
 N:=PExpr;
 If Ty[Nd[N].Ty].K<>TK_BOOL Then Err(10);
 PBool:=N;
End;

Function PConstInt(Var V: LongInt): Boolean;
Var N: Integer; R: Double; IsR: Boolean;
Begin
 N:=PExpr;
 PConstInt:=False;V:=0;
 If ConstEval(N,V,R,IsR) And (Not IsR) Then PConstInt:=True Else Err(7);
End;

{ ------------------------- fonctions standard ------------------------- }

Function PStdFunc(Id: Integer; Const Nm: String): Integer;
Var A,B,C,N,I: Integer; V: LongInt; S: Integer; Sig: String; K: Integer; R: Double; IsR: Boolean;
    First,Last: Integer;
 Procedure OneArg;
 Begin
  Skip(T_LP);A:=PExpr;Skip(T_RP);
 End;
Begin
 PStdFunc:=MkInt(0,TY_INT);
 Case Id Of
  F_ABS: Begin
    OneArg;
    If Not IsNum(Nd[A].Ty) Then Err(5);
    N:=NewNd(N_STD,Nd[A].Ty);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_SQR: Begin
    OneArg;
    If Not IsNum(Nd[A].Ty) Then Err(5);
    K:=Nd[A].Ty;
    If IsIntLike(K) Then Begin If Ty[K].Size<=2 Then K:=TY_LONG;End;
    N:=NewNd(N_STD,K);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_SQRT,F_SIN,F_COS,F_ATAN,F_LN,F_EXP: Begin
    OneArg;
    If Not IsNum(Nd[A].Ty) Then Err(5);
    A:=ToReal(A);
    N:=NewNd(N_STD,TY_REAL);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_TRUNC,F_ROUND: Begin
    OneArg;
    A:=ToReal(A);
    { TRUNC / ROUND : Short_Integer, sauf avec la directive L+ }
    If (Nm='SHORT_TRUNC') Or (Nm='SHORT_ROUND') Then K:=TY_INT
    Else If (Nm='LONG_TRUNC') Or (Nm='LONG_ROUND') Then K:=TY_LONG
    Else If LongIntOn Then K:=TY_LONG Else K:=TY_INT;
    N:=NewNd(N_STD,K);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_ODD: Begin
    OneArg;
    If Not IsIntLike(Nd[A].Ty) Then Err(11);
    N:=NewNd(N_STD,TY_BOOL);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_ORD: Begin
    OneArg;
    If Not IsOrd(Nd[A].Ty) Then Err(9);
    If (Nd[A].Op=N_INT) Or (Nd[A].Op=N_CHR) Then PStdFunc:=MkInt(Nd[A].V,TY_INT) Else Begin
     If Ty[Nd[A].Ty].Size>2 Then K:=TY_LONG Else K:=TY_INT;
     N:=NewNd(N_STD,K);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
    End;
   End;
  F_CHR: Begin
    OneArg;
    If Not IsIntLike(Nd[A].Ty) Then Err(11);
    N:=NewNd(N_STD,TY_CHAR);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_SUCC,F_PRED: Begin
    OneArg;
    If Not IsOrd(Nd[A].Ty) Then Err(9);
    N:=NewNd(N_STD,Nd[A].Ty);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_LENGTH: Begin
    OneArg;
    If Ty[Nd[A].Ty].K=TK_CHAR Then A:=ToStrN(A);
    If Ty[Nd[A].Ty].K<>TK_STR Then Err(31);
    N:=NewNd(N_STD,TY_INT);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_UPCASE: Begin
    OneArg;
    A:=Coerce(A,TY_CHAR);
    N:=NewNd(N_STD,TY_CHAR);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_CONCAT: Begin
    Skip(T_LP);
    A:=ToStrN(PExpr);
    While (Tok=T_COMMA) And (Not CHalt) Do Begin
     NextTok;
     B:=ToStrN(PExpr);
     A:=MkBin(B_ADD,A,B);
    End;
    Skip(T_RP);
    PStdFunc:=A;
   End;
  F_COPY: Begin
    Skip(T_LP);A:=ToStrN(PExpr);Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    N:=NewNd(N_STD,TY_STRLIT);Nd[N].V:=Id;Nd[N].A:=A;Nd[A].Nxt:=B;Nd[B].Nxt:=C;PStdFunc:=N;
   End;
  F_POS: Begin
    Skip(T_LP);A:=ToStrN(PExpr);Skip(T_COMMA);B:=ToStrN(PExpr);Skip(T_RP);
    N:=NewNd(N_STD,TY_INT);Nd[N].V:=Id;Nd[N].A:=A;Nd[A].Nxt:=B;PStdFunc:=N;
   End;
  F_EOF,F_EOLN: Begin
    A:=0;
    If Tok=T_LP Then Begin NextTok;A:=PExpr;Skip(T_RP);End;
    N:=NewNd(N_STD,TY_BOOL);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_SIZEOF: Begin
    Skip(T_LP);
    If (Tok=T_ID) And (FindSym(TokS)<>0) And (Sy^[FindSym(TokS)].K=SK_TYPE) Then Begin
     V:=Ty[Sy^[FindSym(TokS)].Ty].Size;
     If LongIntOn And (TokS='INTEGER') Then V:=4;
     NextTok;
    End Else Begin A:=PExpr;V:=Ty[Nd[A].Ty].Size;End;
    Skip(T_RP);
    PStdFunc:=MkInt(V,IntTy(V));
   End;
  F_SHL,F_SHR: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_RP);
    If Not (IsIntLike(Nd[A].Ty) And IsIntLike(Nd[B].Ty)) Then Err(11);
    N:=NewNd(N_STD,Nd[A].Ty);Nd[N].V:=Id;Nd[N].A:=A;Nd[A].Nxt:=B;PStdFunc:=N;
   End;
  F_INT: Begin
    OneArg;
    If Not IsIntLike(Nd[A].Ty) Then Err(11);
    N:=NewNd(N_STD,TY_INT);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_PWR: Begin
    OneArg;
    If Not IsIntLike(Nd[A].Ty) Then Err(11);
    N:=NewNd(N_STD,TY_REAL);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_RANDOM: Begin
    OneArg;
    N:=NewNd(N_STD,TY_INT);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_PEEK,F_WPEEK,F_LPEEK: Begin
    OneArg;
    If Id=F_LPEEK Then K:=TY_LONG Else K:=TY_INT;
    N:=NewNd(N_STD,K);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
  F_ADDR: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If Not IsLval(A) Then Err(12);
    N:=NewNd(N_STD,TY_LONG);Nd[N].V:=Id;Nd[N].A:=A;PStdFunc:=N;
   End;
 Else
  If Id>=1000 Then Begin
   { fonction de la bibliotheque GEM }
   I:=Id-1000;
   Sig:=HSig[I];
   First:=0;Last:=0;
   If Sig<>'' Then Begin
    Skip(T_LP);
    For K:=1 To Length(Sig) Do Begin
     A:=PExpr;
     Case Sig[K] Of
      'I': If Not IsOrd(Nd[A].Ty) Then Err(11);
      'S': A:=Coerce(A,TY_STRLIT);
      'R': A:=Coerce(A,TY_REAL);
      'V': If Not IsLval(A) Then Err(12);
     End;
     If First=0 Then First:=A Else Nd[Last].Nxt:=A;
     Last:=A;
     If K<Length(Sig) Then Skip(T_COMMA);
    End;
    Skip(T_RP);
   End Else If Tok=T_LP Then Begin NextTok;Skip(T_RP);End;
   N:=NewNd(N_STD,TY_INT);Nd[N].V:=Id;Nd[N].A:=First;
   If HRes[I]='B' Then Nd[N].Ty:=TY_BOOL;
   If HRes[I]=' ' Then Err(43);
   PStdFunc:=N;
  End Else Err(43);
 End;
End;

{ ------------------------- appels de sous-programmes ------------------ }

Procedure PushStaticLink(S: Integer);
Var Hops: Integer;
Begin
 Hops:=CurLvl-Sy^[S].Lvl;
 If Hops<=0 Then E16($2F0E)
 Else Begin StaticTo(Hops);E16($2F08);End;
End;

{ empile (adresse de code, lien statique) d'un sous-programme passe en parametre }
Procedure PushProcArg(N: Integer);
Var S: Integer; Ad: TAddr;
Begin
 S:=Nd[N].Sym;
 If S=0 Then Begin LoadImm(0);PushD0;PushD0;Exit;End;
 If Sy^[S].K=SK_VAR Then Begin
  { transmission d'un parametre procedural a un autre sous-programme }
  Ad:=VarAddr(S);LeaA0(Ad);
  E16($2F28);E16(4);                    { MOVE.L 4(A0),-(A7) : adresse }
  E16($2F10);                           { MOVE.L (A0),-(A7)  : lien statique }
 End Else Begin
  AbsLab($4879,Sy^[S].Lab);              { PEA adresse }
  PushStaticLink(S);
 End;
End;

Procedure GenCall(Sym: Integer; Args: Integer);
Var P,I,Cnt: Integer; A: Integer; Pr: TParm; Arr: Array[1..40] Of Integer; Tot: LongInt; Sz: Integer;
    Tp: Integer; Via: Integer; Ad: TAddr;
Begin
 Via:=GCVia;GCVia:=0;
 Cnt:=Sy^[Sym].PCnt;
 A:=Args;
 For I:=1 To Cnt Do Begin
  Arr[I]:=A;
  If A<>0 Then A:=Nd[A].Nxt;
 End;
 If Sy^[Sym].Dir=5 Then Begin
  { routine de la bibliotheque integree (PASGEM / PASAUX) }
  For I:=1 To Cnt Do Begin
   Pr:=Pm^[Sy^[Sym].PFirst+I-1];
   If Pr.Ref Or IsAgg(Pr.Ty) Or (Ty[Pr.Ty].K=TK_ARR) Or (Ty[Pr.Ty].K=TK_REC) Then Begin
    AddrToA0(Arr[I]);PushA0;
   End Else If Ty[Pr.Ty].K=TK_REAL Then Begin Expr(Arr[I]);PushReal;End
   Else Begin Expr(Arr[I]);PushD0;End;
  End;
  Svc(HSvc[Sy^[Sym].DirN]);
  Exit;
 End;
 If Sy^[Sym].Dir In [1,2,3] Then Begin
  { appel systeme : arguments empiles en ordre inverse, tailles naturelles }
  Tot:=0;
  For I:=Cnt DownTo 1 Do Begin
   Pr:=Pm^[Sy^[Sym].PFirst+I-1];
   If Pr.Ref Then Begin
    AddrToA0(Arr[I]);PushA0;Tot:=Tot+4;
   End Else Begin
    Sz:=Ty[Pr.Ty].Size;
    Expr(Arr[I]);
    If Ty[Pr.Ty].K=TK_REAL Then Begin PushReal;Tot:=Tot+8;End
    Else If Sz<=2 Then Begin E16($3F00);Tot:=Tot+2;End
    Else Begin PushD0;Tot:=Tot+4;End;
   End;
  End;
  E16($3F3C);E16(Sy^[Sym].DirN);Tot:=Tot+2;
  Case Sy^[Sym].Dir Of
   1: E16($4E41);
   2: E16($4E4D);
  Else E16($4E4E);
  End;
  AdjSP(Tot);
  If (Sy^[Sym].K=SK_FUNC) Then Begin
   Tp:=Sy^[Sym].Ty;
   If Ty[Tp].Size=2 Then E16($48C0)
   Else If Ty[Tp].Size=1 Then Begin E16($0280);E32($FF);End;
  End;
  Exit;
 End;
 Tot:=0;
 For I:=1 To Cnt Do Begin
  Pr:=Pm^[Sy^[Sym].PFirst+I-1];
  If Pr.Proc<>0 Then Begin
   PushProcArg(Arr[I]);
  End Else If Pr.Ref Then Begin
   AddrToA0(Arr[I]);PushA0;
  End Else If IsAgg(Pr.Ty) Or (Ty[Pr.Ty].K=TK_ARR) Or (Ty[Pr.Ty].K=TK_REC) Then Begin
   AddrToA0(Arr[I]);PushA0;
  End Else If Ty[Pr.Ty].K=TK_REAL Then Begin
   Expr(Arr[I]);PushReal;
  End Else Begin
   Expr(Arr[I]);PushD0;
  End;
 End;
 If Via<>0 Then Begin
  { appel indirect par une variable procedurale : (lien statique, adresse) }
  Ad:=VarAddr(Via);LeaA0(Ad);
  E16($2F10);                           { MOVE.L (A0),-(A7) : lien statique }
  E16($2068);E16(4);                    { MOVEA.L 4(A0),A0 : adresse }
  E16($4E90);                           { JSR (A0) }
  AdjSP(Sy^[Sym].PSize+4);
  Exit;
 End;
 PushStaticLink(Sym);
 AbsLab($4EB9,Sy^[Sym].Lab);
 AdjSP(Sy^[Sym].PSize+4);
End;

Procedure GenStdFunc(N: Integer);
Var Id,I: Integer; A,B,C: Integer; T: Integer; P: LongInt; Ad: TAddr; K: Integer; Sig: String; E: Integer;
Begin
 Id:=Nd[N].V;A:=Nd[N].A;
 Case Id Of
  F_ABS: Begin
    Expr(A);
    If Ty[Nd[A].Ty].K=TK_REAL Then Begin PushReal;Svc(S_RABS);End
    Else Begin E16($4A80);E16($6A02);E16($4480);End;
   End;
  F_SQR: Begin
    If Ty[Nd[A].Ty].K=TK_REAL Then Begin Expr(A);PushReal;Svc(S_RSQR);End
    Else If Ty[Nd[A].Ty].Size<=2 Then Begin Expr(A);E16($2200);E16($C1C1);End
    Else Begin Expr(A);PushD0;E16($2F00);Svc(S_MULL);End;
   End;
  F_SQRT: Begin Expr(A);PushReal;Svc(S_RSQRT);End;
  F_SIN: Begin Expr(A);PushReal;Svc(S_RSIN);End;
  F_COS: Begin Expr(A);PushReal;Svc(S_RCOS);End;
  F_ATAN: Begin Expr(A);PushReal;Svc(S_RATAN);End;
  F_LN: Begin Expr(A);PushReal;Svc(S_RLN);End;
  F_EXP: Begin Expr(A);PushReal;Svc(S_REXP);End;
  F_TRUNC: Begin Expr(A);PushReal;Svc(S_RTRUNC);End;
  F_ROUND: Begin Expr(A);PushReal;Svc(S_RROUND);End;
  F_ODD: Begin Expr(A);E16($0280);E32(1);End;
  F_ORD,F_CHR: Expr(A);
  F_UPCASE: Begin Expr(A);PushD0;Svc(S_C2S);PushD0;Svc(S_SUPPER);E16($2040);E16($7000);E16($1028);E16(1);End;
  F_SUCC: Begin Expr(A);E16($5280);End;
  F_PRED: Begin Expr(A);E16($5380);End;
  F_LENGTH: Begin Expr(A);E16($2040);E16($7000);E16($1010);End;
  F_COPY: Begin
    B:=Nd[A].Nxt;C:=Nd[B].Nxt;
    Expr(A);PushD0;Expr(B);PushD0;Expr(C);PushD0;Svc(S_SCOPY);
   End;
  F_POS: Begin
    B:=Nd[A].Nxt;
    Expr(A);PushD0;Expr(B);PushD0;Svc(S_SPOS);
   End;
  F_EOF,F_EOLN: Begin
    If (A=0) Or (Nd[A].Op=N_STDFILE) Then LoadImm(0) Else Begin AddrToA0(A);E16($2008);End;
    PushD0;
    If Id=F_EOF Then Svc(S_EOF) Else Svc(S_EOLN);
   End;
  F_SHL,F_SHR: Begin
    B:=Nd[A].Nxt;
    Expr(A);PushD0;Expr(B);E16($2200);PopD0;
    If Id=F_SHL Then E16($E3A8) Else E16($E2A8);
   End;
  F_INT: Begin Expr(A);E16($48C0);End;
  F_PWR: Begin Expr(A);PushD0;Svc(S_PWRTEN);End;
  F_RANDOM: Begin Expr(A);PushD0;Svc(S_RANDOM);End;
  F_PEEK: Begin Expr(A);PushD0;Svc(S_PEEKB);End;
  F_WPEEK: Begin Expr(A);PushD0;Svc(S_PEEKW);End;
  F_LPEEK: Begin Expr(A);PushD0;Svc(S_PEEKL);End;
  F_ADDR: Begin
    Ad:=GenAddr(A);LeaA0(Ad);E16($2008);
   End;
 Else
  If Id>=1000 Then Begin
   I:=Id-1000;Sig:=HSig[I];E:=A;
   For K:=1 To Length(Sig) Do Begin
    Case Sig[K] Of
     'R': Begin Expr(E);PushReal;End;
     'V': Begin AddrToA0(E);PushA0;End;
    Else Begin Expr(E);PushD0;End;
    End;
    E:=Nd[E].Nxt;
   End;
   Svc(HSvc[I]);
  End;
 End;
End;

Procedure AddHostT(Const Nm: String; Sv: Integer; Const Sig: String; Res: Char);
Begin
 If HostN>=NHOSTMAX Then Exit;
 Inc(HostN);
 HSvc[HostN]:=Sv;HSig[HostN]:=Sig;HRes[HostN]:=Res;HNm[HostN]:=Nm;
End;

Procedure AddHost(Const Nm: String; Sv: Integer; Const Sig: String; Res: Char);
Var I: Integer;
Begin
 AddHostT(Nm,Sv,Sig,Res);
 I:=AddSym(Nm,SK_STD,TY_INT);
 Sy^[I].Std:=1000+HostN;
End;

Function FindHost(Const Nm: String): Integer;
Var I: Integer;
Begin
 FindHost:=0;
 For I:=1 To HostN Do If HNm[I]=Nm Then Begin FindHost:=I;Exit;End;
End;


{ ====================================================================== }
{       COMPILATEUR : INSTRUCTIONS, DECLARATIONS ET PROGRAMME            }
{ ====================================================================== }

Const
 MAXRLAB = 400;
 MAXLOOP = 40;

Var
 RLabNum : Array[1..MAXRLAB] Of LongInt;
 RLabLab : Array[1..MAXRLAB] Of Integer;
 RLabDef : Array[1..MAXRLAB] Of Boolean;
 RLabN   : Integer;
 RLabBase: Integer;
 LoopExit: Array[1..MAXLOOP] Of Integer;
 LoopN   : Integer;
 FuncStk : Array[1..20] Of Integer;
 CurLine : Integer;

Procedure PStatement; Forward;

Procedure StA0(A: TAddr);
{ MOVE.L A0,d(An) }
Begin
 Normalize(A);
 E16($2008 Or (ARegOf(A) Shl 9) Or (5 Shl 6));E16(ADisp(A));
End;

Function AllocTemp(Size: LongInt): TAddr;
Var A: TAddr;
Begin
 Size:=(Size+1) And (Not 1);
 If CurLvl<=1 Then Begin
  A.M:=0;A.D:=GSize;GSize:=GSize+Size;
  If GSize>65500 Then Begin Err(26);GSize:=0;End;
 End Else Begin
  LocSize:=LocSize+Size;
  A.M:=1;A.D:=-LocSize;
  If LocSize>32000 Then Begin Err(26);LocSize:=2;End;
 End;
 AllocTemp:=A;
End;

Function NeedsD0(N: Integer): Boolean;
Var V: LongInt; R: Double; IsR: Boolean;
Begin
 Case Nd[N].Op Of
  N_VAR,N_WITH: NeedsD0:=False;
  N_FIELD: NeedsD0:=NeedsD0(Nd[N].A);
  N_INDEX,N_SIDX: Begin
    If ConstEval(Nd[N].B,V,R,IsR) And (Not IsR) Then NeedsD0:=NeedsD0(Nd[N].A)
    Else NeedsD0:=True;
   End;
 Else NeedsD0:=True;
 End;
End;

Procedure DebugLine;
Begin
 If Opt.FullDebug Then Begin
  E16($397C);E16(TokLine And $7FFF);E16($800C);
 End;
End;

Procedure GenAssign(L,R: Integer);
Var A: TAddr; T: Integer; K: Integer;
Begin
 T:=Nd[L].Ty;K:=Ty[T].K;
 Case K Of
  TK_REAL: Begin
    Expr(R);
    If NeedsD0(L) Then Begin
     PushReal;A:=GenAddr(L);E16($201F);E16($221F);StReal(A);
    End Else Begin A:=GenAddr(L);StReal(A);End;
   End;
  TK_STR: Begin
    AddrToA0(L);PushA0;
    Expr(R);PushD0;PushImm(Ty[T].Hi);Svc(S_SASG);
   End;
  TK_ARR,TK_REC,TK_SET: Begin
    If (K=TK_ARR) And (Ty[Nd[R].Ty].K=TK_STR) Then Begin
     AddrToA0(L);PushA0;Expr(R);PushD0;PushImm(Ty[T].Size);Svc(S_CARRASG);
    End Else Begin
     AddrToA0(L);PushA0;
     AddrToA0(R);E16($2248);PopA0;
     BlockCopy(Ty[T].Size);
    End;
   End;
 Else Begin
   Expr(R);
   If Opt.RangeChk And (K In [TK_SUB]) Then RangeCheck(Ty[T].Lo,Ty[T].Hi);
   If NeedsD0(L) Then Begin
    PushD0;A:=GenAddr(L);PopD0;
   End Else A:=GenAddr(L);
   StOrd(A,Ty[T].Size);
  End;
 End;
End;

{ ------------------------- procedures standard ------------------------ }

Function FileArg(N: Integer): Boolean;
Begin
 FileArg:=(Ty[Nd[N].Ty].K=TK_FILE);
End;

Procedure PushFileAddr(N: Integer);
Begin
 If Nd[N].Op=N_STDFILE Then LoadImm(0)
 Else Begin AddrToA0(N);E16($2008);End;
 PushD0;
End;

Procedure WItem(N,W,D: Integer; Hex: Boolean);
Var T,K: Integer;
Begin
 T:=Nd[N].Ty;K:=Ty[T].K;
 If IsCharArr(T) Then Begin N:=ToStrN(N);T:=Nd[N].Ty;K:=Ty[T].K;End;
 If IsIntLike(T) Then Begin
  Expr(N);PushD0;
  If W<>0 Then Expr(W) Else If Hex Then LoadImm(0)
  Else If Ty[T].Size>2 Then LoadImm(11) Else LoadImm(6);
  PushD0;
  If Hex Then Svc(S_WRIH) Else Svc(S_WRI);
 End Else If K=TK_CHAR Then Begin
  Expr(N);PushD0;If W<>0 Then Expr(W) Else LoadImm(0);PushD0;Svc(S_WRC);
 End Else If K=TK_BOOL Then Begin
  Expr(N);PushD0;If W<>0 Then Expr(W) Else LoadImm(0);PushD0;Svc(S_WRB);
 End Else If K=TK_STR Then Begin
  Expr(N);PushD0;If W<>0 Then Expr(W) Else LoadImm(0);PushD0;Svc(S_WRS);
 End Else If K=TK_REAL Then Begin
  PushValue(N);If W<>0 Then Expr(W) Else LoadImm(0);PushD0;
  If D<>0 Then Expr(D) Else LoadImm(-1);PushD0;Svc(S_WRR);
 End Else Err(5);
End;

Procedure PWrite(Ln: Boolean);
Var N,W,D,F: Integer; HasF,Typed,Hex: Boolean; T: Integer;
Begin
 F:=0;HasF:=False;Typed:=False;
 If Tok=T_LP Then Begin
  NextTok;
  N:=PExpr;
  If FileArg(N) Then Begin
   HasF:=True;F:=N;
   Typed:=(Ty[Nd[N].Ty].Base<>0);
   PushFileAddr(F);
   If Not Typed Then Svc(S_SELOUT);
   If Tok=T_COMMA Then NextTok;
   N:=0;
  End Else Begin
   LoadImm(0);PushD0;Svc(S_SELOUT);
  End;
  Repeat
   If N=0 Then Begin
    If (Tok=T_RP) Or (Tok=T_EOF) Then Break;
    N:=PExpr;
   End;
   W:=0;D:=0;Hex:=False;
   If Tok=T_COLON Then Begin
    NextTok;W:=PExpr;
    If Tok=T_COLON Then Begin
     NextTok;
     If (Tok=T_ID) And (TokS='H') Then Begin Hex:=True;NextTok;End Else D:=PExpr;
    End;
   End;
   T:=Nd[N].Ty;
   If Typed Then Begin
    If IsLval(N) Then Begin
     E16($2F17);AddrToA0(N);PushA0;PushImm(Ty[T].Size);Svc(S_FWRITE);
    End Else Err(12);
   End Else WItem(N,W,D,Hex);
   N:=0;
   If Tok=T_COMMA Then NextTok Else Break;
  Until CHalt;
  Skip(T_RP);
  If Typed Then AdjSP(4);
 End Else Begin
  LoadImm(0);PushD0;Svc(S_SELOUT);
 End;
 If Typed Then Begin End
 Else If Ln Then Svc(S_WRLN);
End;

Procedure PRead(Ln: Boolean);
Var N,T,K: Integer; F: Integer; Typed: Boolean;
Begin
 Typed:=False;
 If Tok=T_LP Then Begin
  NextTok;
  N:=PExpr;
  If FileArg(N) Then Begin
   Typed:=(Ty[Nd[N].Ty].Base<>0);
   PushFileAddr(N);
   If Not Typed Then Svc(S_SELIN);
   If Tok=T_COMMA Then NextTok;
  End Else Begin
   LoadImm(0);PushD0;Svc(S_SELIN);
   If Not IsLval(N) Then Err(12) Else Begin
    T:=Nd[N].Ty;K:=Ty[T].K;
    AddrToA0(N);PushA0;
    If IsIntLike(T) Then Begin PushImm(Ty[T].Size);Svc(S_RDI);End
    Else If K=TK_CHAR Then Svc(S_RDC)
    Else If K=TK_STR Then Begin PushImm(Ty[T].Hi);Svc(S_RDS);End
    Else If K=TK_REAL Then Svc(S_RDR)
    Else Err(5);
   End;
   If Tok=T_COMMA Then NextTok;
  End;
  While (Tok<>T_RP) And (Tok<>T_EOF) And (Not CHalt) Do Begin
   N:=PExpr;
   If Not IsLval(N) Then Err(12) Else Begin
    T:=Nd[N].Ty;K:=Ty[T].K;
    If Typed Then Begin
     E16($2F17);AddrToA0(N);PushA0;PushImm(Ty[T].Size);Svc(S_FREAD);
    End Else Begin
     AddrToA0(N);PushA0;
     If IsIntLike(T) Then Begin PushImm(Ty[T].Size);Svc(S_RDI);End
     Else If K=TK_CHAR Then Svc(S_RDC)
     Else If K=TK_STR Then Begin PushImm(Ty[T].Hi);Svc(S_RDS);End
     Else If K=TK_REAL Then Svc(S_RDR)
     Else Err(5);
    End;
   End;
   If Tok=T_COMMA Then NextTok Else Break;
  End;
  Skip(T_RP);
  If Typed Then AdjSP(4);
 End Else Begin
  LoadImm(0);PushD0;Svc(S_SELIN);
 End;
 If Ln And (Not Typed) Then Svc(S_RDLN);
End;

Procedure StoreFromD0(L: Integer);
Var A: TAddr;
Begin
 If NeedsD0(L) Then Begin PushD0;A:=GenAddr(L);PopD0;End
 Else A:=GenAddr(L);
 StOrd(A,4);
End;

Procedure PStdProc(Id: Integer);
Var N,A,B,C,I,K: Integer; T: Integer; Sig: String; First,Last,E: Integer; Es: LongInt;
Begin
 Case Id Of
  P_WRITE: PWrite(False);
  P_WRITELN: PWrite(True);
  P_READ: PRead(False);
  P_READLN: PRead(True);
  P_PAGE: Begin
    If Tok=T_LP Then Begin NextTok;A:=PExpr;Skip(T_RP);PushFileAddr(A);End
    Else Begin LoadImm(0);PushD0;End;
    Svc(S_FPAGE);
   End;
  P_NEW: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If (Not IsLval(A)) Or (Ty[Nd[A].Ty].K<>TK_PTR) Then Err(24)
    Else Begin
     PushImm(Ty[Ty[Nd[A].Ty].Base].Size);Svc(S_NEW);
     StoreFromD0(A);
    End;
   End;
  P_DISPOSE: Begin Skip(T_LP);A:=PExpr;Skip(T_RP);End;
  P_MARK: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If (Not IsLval(A)) Or (Ty[Nd[A].Ty].K<>TK_PTR) Then Err(24)
    Else Begin Svc(S_MARK);StoreFromD0(A);End;
   End;
  P_RELEASE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    Expr(A);PushD0;Svc(S_RELEASE);
   End;
  P_INSERT: Begin
    Skip(T_LP);A:=ToStrN(PExpr);Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    If (Not IsLval(B)) Or (Ty[Nd[B].Ty].K<>TK_STR) Then Err(31)
    Else Begin
     Expr(A);PushD0;AddrToA0(B);PushA0;Expr(C);PushD0;PushImm(Ty[Nd[B].Ty].Hi);Svc(S_SINS);
    End;
   End;
  P_DELETE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    If (Not IsLval(A)) Or (Ty[Nd[A].Ty].K<>TK_STR) Then Err(31)
    Else Begin
     AddrToA0(A);PushA0;Expr(B);PushD0;Expr(C);PushD0;Svc(S_SDEL);
    End;
   End;
  P_RESET,P_REWRITE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=ToStrN(PExpr);Skip(T_RP);
    If Not FileArg(A) Then Err(38)
    Else Begin
     AddrToA0(A);PushA0;Expr(B);PushD0;
     If Ty[Nd[A].Ty].Base=0 Then PushImm(0)
     Else Begin
      Es:=Ty[Ty[Nd[A].Ty].Base].Size;
      If Es<1 Then Es:=1;
      PushImm(Es);
     End;
     If Id=P_RESET Then PushImm(0) Else PushImm(1);
     Svc(S_FRESET);
    End;
   End;
  P_CLOSE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If Not FileArg(A) Then Err(38) Else Begin AddrToA0(A);PushA0;Svc(S_FCLOSE);End;
   End;
  P_SEEK: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_RP);
    If Not FileArg(A) Then Err(38) Else Begin AddrToA0(A);PushA0;Expr(B);PushD0;Svc(S_FSEEK);End;
   End;
  P_GET,P_PUT: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If (Not FileArg(A)) Or (Ty[Nd[A].Ty].Base=0) Then Err(38)
    Else Begin AddrToA0(A);PushA0;If Id=P_GET Then Svc(S_GET) Else Svc(S_PUT);End;
   End;
  P_ERASE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_RP);
    If FileArg(A) Then Begin AddrToA0(A);PushA0;Svc(S_FERASEF);End
    Else Begin A:=ToStrN(A);Expr(A);PushD0;Svc(S_FERASE);End;
   End;
  P_PACK: Begin
    { Pack(vnonpack, debut, vpack) }
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    If (Not IsLval(A)) Or (Ty[Nd[A].Ty].K<>TK_ARR) Or (Not IsLval(C)) Or (Ty[Nd[C].Ty].K<>TK_ARR) Then Err(5)
    Else Begin
     AddrToA0(A);PushA0;Expr(B);PushD0;
     PushImm(Ty[Ty[Nd[A].Ty].Idx].Lo);PushImm(Ty[Ty[Nd[A].Ty].Idx].Hi-Ty[Ty[Nd[A].Ty].Idx].Lo+1);
     AddrToA0(C);PushA0;
     PushImm(Ty[Ty[Nd[C].Ty].Idx].Hi-Ty[Ty[Nd[C].Ty].Idx].Lo+1);
     PushImm(ElemStride(Nd[A].Ty));
     Svc(S_PACK);
    End;
   End;
  P_UNPACK: Begin
    { UnPack(vpack, vnonpack, debut) }
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    If (Not IsLval(A)) Or (Ty[Nd[A].Ty].K<>TK_ARR) Or (Not IsLval(B)) Or (Ty[Nd[B].Ty].K<>TK_ARR) Then Err(5)
    Else Begin
     AddrToA0(A);PushA0;
     PushImm(Ty[Ty[Nd[A].Ty].Idx].Hi-Ty[Ty[Nd[A].Ty].Idx].Lo+1);
     AddrToA0(B);PushA0;Expr(C);PushD0;
     PushImm(Ty[Ty[Nd[B].Ty].Idx].Lo);PushImm(Ty[Ty[Nd[B].Ty].Idx].Hi-Ty[Ty[Nd[B].Ty].Idx].Lo+1);
     PushImm(ElemStride(Nd[A].Ty));
     Svc(S_UNPACK);
    End;
   End;
  P_HALT: Begin
    If Tok=T_LP Then Begin NextTok;A:=PExpr;Skip(T_RP);Expr(A);End Else LoadImm(0);
    PushD0;Svc(S_HALT);
   End;
  P_POKE,P_WPOKE,P_LPOKE: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_RP);
    Expr(A);PushD0;Expr(B);PushD0;
    If Id=P_POKE Then Svc(S_POKEB) Else If Id=P_WPOKE Then Svc(S_POKEW) Else Svc(S_POKEL);
   End;
  P_MOVEB: Begin
    Skip(T_LP);A:=PExpr;Skip(T_COMMA);B:=PExpr;Skip(T_COMMA);C:=PExpr;Skip(T_RP);
    Expr(A);PushD0;Expr(B);PushD0;Expr(C);PushD0;Svc(S_MOVEB);
   End;
 Else
  If Id>=1000 Then Begin
   I:=Id-1000;Sig:=HSig[I];
   If Sig<>'' Then Begin
    Skip(T_LP);
    For K:=1 To Length(Sig) Do Begin
     A:=PExpr;
     Case Sig[K] Of
      'I': Begin If Not IsOrd(Nd[A].Ty) Then Err(11);Expr(A);PushD0;End;
      'S': Begin A:=Coerce(A,TY_STRLIT);Expr(A);PushD0;End;
      'R': Begin A:=Coerce(A,TY_REAL);Expr(A);PushReal;End;
      'V': Begin If Not IsLval(A) Then Err(12) Else Begin AddrToA0(A);PushA0;End;End;
     End;
     If K<Length(Sig) Then Skip(T_COMMA);
    End;
    Skip(T_RP);
   End Else If Tok=T_LP Then Begin NextTok;Skip(T_RP);End;
   Svc(HSvc[I]);
  End Else Err(14);
 End;
End;

{ ------------------------- instructions ------------------------------- }

Function FindRLab(Num: LongInt): Integer;
Var I: Integer;
Begin
 FindRLab:=0;
 For I:=RLabN DownTo RLabBase+1 Do If RLabNum[I]=Num Then Begin FindRLab:=I;Exit;End;
End;

Function IsFuncName(Const Nm: String): Integer;
Var L: Integer;
Begin
 IsFuncName:=0;
 For L:=CurLvl DownTo 2 Do
  If (FuncStk[L]<>0) And (Sy^[FuncStk[L]].K=SK_FUNC) And (Sy^[FuncStk[L]].Name=Nm) Then Begin
   IsFuncName:=FuncStk[L];Exit;
  End;
End;

Procedure PCompound(Stop: Integer);
Begin
 While (Tok<>Stop) And (Tok<>T_EOF) And (Not CHalt) Do Begin
  PStatement;
  If Tok=T_SEMI Then NextTok
  Else If (Tok<>Stop) And (Tok<>K_ELSE) Then Begin
   If Tok=K_END Then Break;
   ErrExp(';');
   { resynchronisation }
   While (Tok<>T_SEMI) And (Tok<>Stop) And (Tok<>K_END) And (Tok<>T_EOF) Do NextTok;
   If Tok=T_SEMI Then NextTok;
  End;
 End;
End;

Procedure PIf;
Var C,Lelse,Lend: Integer;
Begin
 NextTok;
 C:=PBool;Expr(C);TstD0;
 Lelse:=NewLab;BraLab(7,Lelse);
 Skip(K_THEN);
 PStatement;
 If Tok=K_ELSE Then Begin
  Lend:=NewLab;BraLab(0,Lend);Place(Lelse);
  NextTok;PStatement;Place(Lend);
 End Else Place(Lelse);
End;

Procedure PWhile;
Var C,Ltop,Lend: Integer;
Begin
 NextTok;
 Ltop:=NewLab;Lend:=NewLab;Place(Ltop);
 C:=PBool;Expr(C);TstD0;BraLab(7,Lend);
 Skip(K_DO);
 PStatement;
 BraLab(0,Ltop);Place(Lend);
End;

Procedure PRepeat;
Var C,Ltop: Integer;
Begin
 NextTok;
 Ltop:=NewLab;Place(Ltop);
 PCompound(K_UNTIL);
 Skip(K_UNTIL);
 NdN:=0;
 C:=PBool;Expr(C);TstD0;BraLab(7,Ltop);
End;

Procedure PLoop;
Var Ltop,Lend: Integer;
Begin
 NextTok;
 Ltop:=NewLab;Lend:=NewLab;Place(Ltop);
 If LoopN<MAXLOOP Then Begin Inc(LoopN);LoopExit[LoopN]:=Lend;End;
 PCompound(K_END);
 Skip(K_END);
 BraLab(0,Ltop);Place(Lend);
 Dec(LoopN);
End;

Procedure PExitIf;
Var C: Integer;
Begin
 NextTok;
 If Tok<>K_IF Then Begin ErrExp('IF');Exit;End;
 NextTok;
 C:=PBool;Expr(C);TstD0;
 If LoopN<1 Then Err(19) Else BraLab(6,LoopExit[LoopN]);
End;


Procedure LdD1(A: TAddr);
Begin
 Normalize(A);
 E16($2228 Or ARegOf(A));E16(ADisp(A));
End;

Procedure PFor;
Var V,A,B: Integer; Down: Boolean; Lt,Lend: Integer; VA,TA: TAddr; Sz: LongInt;
Begin
 NextTok;
 If Tok<>T_ID Then Begin Err(1);Exit;End;
 V:=PFactor;
 If Nd[V].Op<>N_VAR Then Err(12);
 If Not IsOrd(Nd[V].Ty) Then Err(9);
 Skip(T_ASSIGN);
 A:=PExpr;
 If Tok=K_DOWNTO Then Begin Down:=True;NextTok;End
 Else Begin Down:=False;Skip(K_TO);End;
 B:=PExpr;
 Skip(K_DO);
 If CHalt Then Exit;
 Sz:=Ty[Nd[V].Ty].Size;
 TA:=AllocTemp(4);
 VA:=GenAddr(V);
 If VA.M=2 Then Err(44);
 A:=Coerce(A,Nd[V].Ty);
 Expr(A);StOrd(VA,Sz);
 Expr(B);StOrd(TA,4);
 Lt:=NewLab;Lend:=NewLab;
 Place(Lt);
 LdOrd(VA,Sz);LdD1(TA);E16($B081);
 If Down Then BraLab(13,Lend) Else BraLab(14,Lend);
 PStatement;
 LdOrd(VA,Sz);LdD1(TA);E16($B081);BraLab(7,Lend);
 If Down Then E16($5380) Else E16($5280);
 StOrd(VA,Sz);
 BraLab(0,Lt);Place(Lend);
End;

Procedure PCase;
Var S,Lb,Ltests,Lend,Lother,I,N: Integer; V1,V2: LongInt; P: LongInt;
    LV1,LV2: Array[1..160] Of LongInt; LL: Array[1..160] Of Integer;
Begin
 NextTok;
 S:=PExpr;
 If Not IsOrd(Nd[S].Ty) Then Err(9);
 Skip(K_OF);
 Expr(S);
 Ltests:=NewLab;Lend:=NewLab;Lother:=0;N:=0;
 BraLab(0,Ltests);
 While (Tok<>K_END) And (Tok<>K_OTHERWISE) And (Tok<>T_EOF) And (Not CHalt) Do Begin
  Lb:=NewLab;
  Repeat
   NdN:=0;
   If PConstInt(V1) Then Begin End;
   V2:=V1;
   If Tok=T_DOTDOT Then Begin NextTok;PConstInt(V2);End;
   If N<160 Then Begin Inc(N);LV1[N]:=V1;LV2[N]:=V2;LL[N]:=Lb;End Else Err(32);
   If Tok=T_COMMA Then NextTok Else Break;
  Until CHalt;
  Skip(T_COLON);
  Place(Lb);
  PStatement;
  BraLab(0,Lend);
  If Tok=T_SEMI Then NextTok
  Else If (Tok<>K_END) And (Tok<>K_OTHERWISE) Then Begin
   ErrExp(';');
   While (Tok<>T_SEMI) And (Tok<>K_END) And (Tok<>K_OTHERWISE) And (Tok<>T_EOF) Do NextTok;
   If Tok=T_SEMI Then NextTok;
  End;
 End;
 If Tok=K_OTHERWISE Then Begin
  NextTok;
  Lother:=NewLab;Place(Lother);
  PCompound(K_END);
  BraLab(0,Lend);
 End;
 Skip(K_END);
 Place(Ltests);
 For I:=1 To N Do Begin
  If LV1[I]=LV2[I] Then Begin
   E16($0C80);E32(LV1[I]);BraLab(7,LL[I]);
  End Else Begin
   E16($0C80);E32(LV1[I]);P:=BccS(13);
   E16($0C80);E32(LV2[I]);BraLab(15,LL[I]);
   PatchS(P);
  End;
 End;
 If Lother<>0 Then BraLab(0,Lother);
 Place(Lend);
End;

Procedure PWith;
Var N,Cnt: Integer; TA,A: TAddr;
Begin
 NextTok;Cnt:=0;
 Repeat
  N:=PExpr;
  If (Not IsLval(N)) Or (Ty[Nd[N].Ty].K<>TK_REC) Then Err(25)
  Else If WithN<MAXWITH Then Begin
   TA:=AllocTemp(4);
   A:=GenAddr(N);LeaA0(A);StA0(TA);
   Inc(WithN);Inc(Cnt);
   Withs[WithN].Ty:=Nd[N].Ty;Withs[WithN].Slot:=TA.D;Withs[WithN].Lvl:=CurLvl;
  End;
  If Tok=T_COMMA Then NextTok Else Break;
 Until CHalt;
 Skip(K_DO);
 PStatement;
 Dec(WithN,Cnt);
End;

Procedure PGoto;
Var Lb: Integer;
Begin
 NextTok;
 If Tok<>T_INT Then Begin Err(20);Exit;End;
 Lb:=FindRLab(TokI);
 If Lb=0 Then Err(20) Else BraLab(0,RLabLab[Lb]);
 NextTok;
End;

Procedure PAssignOrCall;
Var Nm: String; S,N,R,F,I,Args: Integer; IsWith: Boolean; Tgt: Integer;
Begin
 Nm:=TokS;
 DebugLine;
 IsWith:=False;
 For I:=WithN DownTo 1 Do If FindFld(Withs[I].Ty,Nm)<>0 Then IsWith:=True;
 If Not IsWith Then Begin
  S:=FindSym(Nm);
  If S=0 Then Begin
   Err(3);
   While (Tok<>T_SEMI) And (Tok<>K_END) And (Tok<>T_EOF) And (Tok<>K_ELSE) And (Tok<>K_UNTIL) Do NextTok;
   Exit;
  End;
  Case Sy^[S].K Of
   SK_VAR: If Sy^[S].Tpl<>0 Then Begin
     { appel d'une procedure/fonction recue en parametre }
     NextTok;
     Args:=PArgs(Sy^[S].Tpl);
     GCVia:=S;
     GenCall(Sy^[S].Tpl,Args);
     Exit;
    End;
   SK_PROC,SK_FUNC: Begin
     F:=0;
     If Sy^[S].K=SK_FUNC Then F:=IsFuncName(Nm);
     NextTok;
     If (F<>0) And (Tok=T_ASSIGN) Then Begin
      NextTok;
      N:=NewNd(N_VAR,Sy^[F].Ty);Nd[N].Sym:=Sy^[F].Res;
      R:=PExpr;R:=Coerce(R,Sy^[F].Ty);
      If (Not IsAgg(Sy^[F].Ty)) Or (Ty[Sy^[F].Ty].K=TK_STR) Then GenAssign(N,R) Else Err(35);
      Exit;
     End;
     Args:=PArgs(S);
     GenCall(S,Args);
     Exit;
    End;
   SK_STD: Begin NextTok;PStdProc(Sy^[S].Std);Exit;End;
   SK_CONST,SK_TYPE: Begin Err(35);NextTok;Exit;End;
  End;
 End;
 N:=PFactor;
 If CHalt Then Exit;
 If Not IsLval(N) Then Begin Err(12);Exit;End;
 Skip(T_ASSIGN);
 R:=PExpr;
 R:=Coerce(R,Nd[N].Ty);
 If Not CHalt Then GenAssign(N,R);
End;

Procedure PStatement;
Var Lb: Integer;
Begin
 NdN:=0;
 If CHalt Then Exit;
 While Tok=T_INT Do Begin
  Lb:=FindRLab(TokI);
  If Lb=0 Then Err(20) Else Begin Place(RLabLab[Lb]);RLabDef[Lb]:=True;End;
  NextTok;Skip(T_COLON);NdN:=0;
 End;
 Case Tok Of
  K_BEGIN: Begin NextTok;PCompound(K_END);Skip(K_END);End;
  K_IF: Begin DebugLine;PIf;End;
  K_WHILE: Begin DebugLine;PWhile;End;
  K_REPEAT: PRepeat;
  K_FOR: Begin DebugLine;PFor;End;
  K_LOOP: PLoop;
  K_CASE: Begin DebugLine;PCase;End;
  K_WITH: PWith;
  K_GOTO: Begin DebugLine;PGoto;End;
  T_ID: Begin
    If (TokS='EXIT') And (FindSym('EXIT')=0) Then Begin DebugLine;PExitIf;End
    Else PAssignOrCall;
   End;
  T_SEMI,K_END,K_ELSE,K_UNTIL,T_EOF: ;
 Else
  Err(19);
  If Tok<>T_EOF Then NextTok;
 End;
End;

{ ------------------------- declarations de types --------------------- }

Procedure PType(Var T: Integer); Forward;

Procedure PSubrangeType(Var T: Integer);
Var N1,N2: Integer; V1,V2: LongInt; R: Double; IsR: Boolean; Base: Integer;
Begin
 N1:=PSimple;
 If Not (ConstEval(N1,V1,R,IsR) And (Not IsR)) Then Begin Err(7);V1:=0;End;
 Base:=Nd[N1].Ty;
 Skip(T_DOTDOT);
 N2:=PSimple;
 If Not (ConstEval(N2,V2,R,IsR) And (Not IsR)) Then Begin Err(7);V2:=0;End;
 If V2<V1 Then Begin Err(42);V2:=V1;End;
 If Not IsOrd(Base) Then Err(9);
 T:=MakeSub(Base,V1,V2);
End;

Procedure PFields(Var Off: LongInt; Var First,Last: Integer);
Var Names: Array[1..24] Of String[40]; NN,I,FT,F: Integer; Base,Mx: LongInt; V: LongInt; Tag: String;
    T2: Integer; SF,SL: Integer;
Begin
 While (Tok=T_ID) And (Not CHalt) Do Begin
  NN:=0;
  Repeat
   If Tok<>T_ID Then Begin Err(1);Break;End;
   If NN<24 Then Begin Inc(NN);Names[NN]:=TokS;End;
   NextTok;
   If Tok=T_COMMA Then NextTok Else Break;
  Until CHalt;
  Skip(T_COLON);
  PType(FT);
  For I:=1 To NN Do Begin
   If FlN>=MAXFLD Then Begin Err(41);Exit;End;
   Inc(FlN);F:=FlN;
   Fl^[F].Name:=Names[I];Fl^[F].Ty:=FT;Fl^[F].Next:=0;
   If (Ty[FT].Size>1) And Odd(Off) Then Inc(Off);
   Fl^[F].Off:=Off;
   Off:=Off+Ty[FT].Size;
   If Last=0 Then First:=F Else Fl^[Last].Next:=F;
   Last:=F;
  End;
  If Tok=T_SEMI Then NextTok Else Break;
 End;
 If Tok=K_CASE Then Begin
  NextTok;
  If Tok=T_ID Then Begin
   Tag:=TokS;NextTok;
   If Tok=T_COLON Then Begin
    NextTok;PType(FT);
    If FlN<MAXFLD Then Begin
     Inc(FlN);F:=FlN;Fl^[F].Name:=Tag;Fl^[F].Ty:=FT;Fl^[F].Next:=0;
     If (Ty[FT].Size>1) And Odd(Off) Then Inc(Off);
     Fl^[F].Off:=Off;Off:=Off+Ty[FT].Size;
     If Last=0 Then First:=F Else Fl^[Last].Next:=F;
     Last:=F;
    End;
   End;
  End Else Err(1);
  Skip(K_OF);
  Base:=Off;Mx:=Off;
  While (Tok<>K_END) And (Tok<>T_RP) And (Tok<>T_EOF) And (Not CHalt) Do Begin
   Repeat
    NdN:=0;PConstInt(V);
    If Tok=T_COMMA Then NextTok Else Break;
   Until CHalt;
   Skip(T_COLON);Skip(T_LP);
   Off:=Base;
   PFields(Off,First,Last);
   Skip(T_RP);
   If Off>Mx Then Mx:=Off;
   If Tok=T_SEMI Then NextTok Else Break;
  End;
  Off:=Mx;
 End;
End;

Procedure PType(Var T: Integer);
Var S,I,N: Integer; Idx: Array[1..8] Of Integer; NI: Integer; V: LongInt; E: Integer; Off: LongInt;
    First,Last: Integer; B: Integer; Nm: String;
Begin
 T:=TY_INT;
 Case Tok Of
  K_PACKED: Begin NextTok;PType(T);End;
  T_CARET: Begin
    NextTok;
    If Tok<>T_ID Then Begin Err(1);Exit;End;
    S:=FindSym(TokS);
    If (S<>0) And (Sy^[S].K=SK_TYPE) Then T:=MakePtr(Sy^[S].Ty)
    Else Begin
     T:=MakePtr(0);
     If PendN<MAXPEND Then Begin Inc(PendN);PendTy[PendN]:=T;PendNm[PendN]:=TokS;End;
    End;
    NextTok;
   End;
  T_LP: Begin
    NextTok;N:=0;
    T:=NewTy(TK_ENUM,1);
    Repeat
     If Tok<>T_ID Then Begin Err(1);Break;End;
     DefConst(TokS,T,N);Inc(N);NextTok;
     If Tok=T_COMMA Then NextTok Else Break;
    Until CHalt;
    Skip(T_RP);
    Ty[T].Lo:=0;Ty[T].Hi:=N-1;
    If N>256 Then Ty[T].Size:=2;
   End;
  K_ARRAY: Begin
    NextTok;Skip(T_LB);NI:=0;
    Repeat
     If NI<8 Then Inc(NI);
     If (Tok=T_ID) And (FindSym(TokS)<>0) And (Sy^[FindSym(TokS)].K=SK_TYPE) Then Begin
      Idx[NI]:=Sy^[FindSym(TokS)].Ty;NextTok;
      If Not IsOrd(Idx[NI]) Then Err(9);
     End Else PSubrangeType(Idx[NI]);
     If Tok=T_COMMA Then NextTok Else Break;
    Until CHalt;
    Skip(T_RB);Skip(K_OF);
    PType(B);
    For I:=NI DownTo 1 Do B:=MakeArr(Idx[I],B);
    T:=B;
   End;
  K_RECORD: Begin
    NextTok;Off:=0;First:=0;Last:=0;
    PFields(Off,First,Last);
    Skip(K_END);
    T:=NewTy(TK_REC,(Off+1) And (Not 1));
    Ty[T].F1:=First;
   End;
  K_SET: Begin
    NextTok;Skip(K_OF);
    PType(B);
    If Not IsOrd(B) Then Err(9)
    Else If (Ty[B].Lo<0) Or (Ty[B].Hi>255) Then Err(30);
    T:=MakeSet(B);
   End;
  K_FILE: Begin
    NextTok;Skip(K_OF);
    PType(B);
    T:=MakeFile(B);
   End;
  T_ID: Begin
    S:=FindSym(TokS);
    If (S<>0) And (Sy^[S].K=SK_TYPE) Then Begin
     T:=Sy^[S].Ty;
     Nm:=TokS;
     If LongIntOn And (Nm='INTEGER') Then T:=TY_LONG;
     NextTok;
     If (Nm='STRING') And (Tok=T_LB) Then Begin
      NextTok;PConstInt(V);Skip(T_RB);
      T:=MakeStr(V);
     End;
    End Else If (S<>0) And (Sy^[S].K=SK_CONST) Then PSubrangeType(T)
    Else Begin Err(8);NextTok;End;
   End;
  T_INT,T_MINUS,T_PLUS,T_STR: PSubrangeType(T);
 Else
  Err(8);
 End;
End;

Procedure ResolvePending;
Var I,S: Integer;
Begin
 For I:=1 To PendN Do Begin
  S:=FindSym(PendNm[I]);
  If (S=0) Or (Sy^[S].K<>SK_TYPE) Then Begin Err(3);Ty[PendTy[I]].Base:=TY_INT;End
  Else Ty[PendTy[I]].Base:=Sy^[S].Ty;
 End;
 PendN:=0;
End;

Procedure PConstSection;
Var Nm: String; S,N: Integer; V: LongInt; R: Double; IsR: Boolean;
Begin
 NextTok;
 While (Tok=T_ID) And (Not CHalt) Do Begin
  Nm:=TokS;NextTok;
  Skip(T_EQ);
  NdN:=0;
  If Tok=T_STR Then Begin
   If Length(TokS)=1 Then Begin
    S:=AddSym(Nm,SK_CONST,TY_CHAR);Sy^[S].Off:=Ord(TokS[1]);
   End Else Begin
    S:=AddSym(Nm,SK_CONST,TY_STRLIT);Sy^[S].SVal:=NewStr(TokS);
   End;
   NextTok;
  End Else Begin
   N:=PExpr;
   If ConstEval(N,V,R,IsR) Then Begin
    If IsR Then Begin S:=AddSym(Nm,SK_CONST,TY_REAL);Sy^[S].RVal:=R;End
    Else Begin
     If Ty[Nd[N].Ty].K=TK_INT Then S:=AddSym(Nm,SK_CONST,IntTy(V))
     Else If Ty[Nd[N].Ty].K=TK_LONG Then S:=AddSym(Nm,SK_CONST,IntTy(V))
     Else S:=AddSym(Nm,SK_CONST,Nd[N].Ty);
     Sy^[S].Off:=V;
    End;
   End Else Begin
    Err(7);S:=AddSym(Nm,SK_CONST,TY_INT);
   End;
  End;
  Skip(T_SEMI);
 End;
End;

Procedure PTypeSection;
Var Nm: String; T,S: Integer;
Begin
 NextTok;
 While (Tok=T_ID) And (Not CHalt) Do Begin
  Nm:=TokS;NextTok;
  Skip(T_EQ);
  PType(T);
  S:=AddSym(Nm,SK_TYPE,T);
  Skip(T_SEMI);
 End;
 ResolvePending;
End;

Function AllocVar(Size: LongInt): LongInt;
Begin
 If Odd(Size) Then Inc(Size);
 If CurLvl<=1 Then Begin
  AllocVar:=GSize;GSize:=GSize+Size;
  If GSize>65500 Then Begin Err(26);GSize:=0;End;
 End Else Begin
  LocSize:=LocSize+Size;
  AllocVar:=-LocSize;
  If LocSize>32000 Then Begin Err(26);LocSize:=2;End;
 End;
End;

Procedure PVarSection;
Var Names: Array[1..24] Of String[40]; NN,I,T,S: Integer;
Begin
 NextTok;
 While (Tok=T_ID) And (Not CHalt) Do Begin
  NN:=0;
  Repeat
   If Tok<>T_ID Then Begin Err(1);Break;End;
   If NN<24 Then Begin Inc(NN);Names[NN]:=TokS;End;
   NextTok;
   If Tok=T_COMMA Then NextTok Else Break;
  Until CHalt;
  Skip(T_COLON);
  PType(T);
  For I:=1 To NN Do Begin
   S:=AddSym(Names[I],SK_VAR,T);
   Sy^[S].Off:=AllocVar(Ty[T].Size);
  End;
  Skip(T_SEMI);
 End;
 ResolvePending;
End;

Procedure PLabelSection;
Begin
 NextTok;
 Repeat
  If Tok=T_INT Then Begin
   If RLabN<MAXRLAB Then Begin
    Inc(RLabN);RLabNum[RLabN]:=TokI;RLabLab[RLabN]:=NewLab;RLabDef[RLabN]:=False;
   End;
   NextTok;
  End Else Begin Err(11);Break;End;
  If Tok=T_COMMA Then NextTok Else Break;
 Until CHalt;
 Skip(T_SEMI);
End;

{ ------------------------- sous-programmes --------------------------- }

Procedure PDecls; Forward;

Procedure PProcHeader(Var Tpl: Integer; Var PNm: String); Forward;

{ liste de parametres formels "( ... )" : Tok = '(' ; les parametres sont ajoutes
  de facon contigue dans Pm (les modeles des parametres proceduraux d'abord) }
Procedure PParamList(Var First,Cnt: Integer; Var PSz: LongInt);
Var LP: Array[1..40] Of TParm; LN,NN,K,PT,Tpl: Integer; Ref: Boolean;
    Names: Array[1..20] Of String[40]; PNm: String;
Begin
 LN:=0;PSz:=0;
 NextTok;
 While (Tok<>T_RP) And (Tok<>T_EOF) And (Not CHalt) Do Begin
  If (Tok=K_PROCEDURE) Or (Tok=K_FUNCTION) Then Begin
   { parametre procedural ou fonctionnel }
   PProcHeader(Tpl,PNm);
   If LN>=40 Then Begin Err(41);Break;End;
   Inc(LN);
   LP[LN].Name:=PNm;LP[LN].Ty:=TY_VOID;LP[LN].Ref:=False;LP[LN].Slot:=8;LP[LN].Proc:=Tpl;
   LP[LN].Off:=0;
   PSz:=PSz+8;
  End Else Begin
   Ref:=False;
   If Tok=K_VAR Then Begin Ref:=True;NextTok;End;
   NN:=0;
   Repeat
    If Tok<>T_ID Then Begin Err(1);Break;End;
    If NN<20 Then Begin Inc(NN);Names[NN]:=TokS;End;
    NextTok;
    If Tok=T_COMMA Then NextTok Else Break;
   Until CHalt;
   Skip(T_COLON);
   PType(PT);
   For K:=1 To NN Do Begin
    If LN>=40 Then Begin Err(41);Break;End;
    Inc(LN);
    LP[LN].Name:=Names[K];LP[LN].Ty:=PT;LP[LN].Ref:=Ref;LP[LN].Proc:=0;LP[LN].Off:=0;
    If (Not Ref) And (Ty[PT].K=TK_REAL) Then LP[LN].Slot:=8 Else LP[LN].Slot:=4;
    PSz:=PSz+LP[LN].Slot;
   End;
  End;
  If Tok=T_SEMI Then NextTok Else Break;
 End;
 Skip(T_RP);
 { copie contigue dans Pm }
 First:=PmN+1;Cnt:=LN;
 For K:=1 To LN Do Begin
  If PmN>=MAXPARM Then Begin Err(41);Break;End;
  Inc(PmN);Pm^[PmN]:=LP[K];
 End;
End;

{ en-tete d'un parametre procedural : PROCEDURE p(...) ou FUNCTION f(...) : type }
Procedure PProcHeader(Var Tpl: Integer; Var PNm: String);
Var IsF: Boolean; S,First,Cnt: Integer; PSz: LongInt; T: Integer;
Begin
 IsF:=(Tok=K_FUNCTION);
 NextTok;
 PNm:='';
 If Tok=T_ID Then Begin PNm:=TokS;NextTok;End Else Err(1);
 If IsF Then S:=AddSym('',SK_FUNC,TY_VOID) Else S:=AddSym('',SK_PROC,TY_VOID);
 Sy^[S].Name:='';
 First:=PmN+1;Cnt:=0;PSz:=0;
 If Tok=T_LP Then PParamList(First,Cnt,PSz);
 Sy^[S].PFirst:=First;Sy^[S].PCnt:=Cnt;Sy^[S].PSize:=PSz;
 If IsF Then Begin
  Skip(T_COLON);
  PType(T);
  If IsAgg(T) And (Ty[T].K<>TK_STR) Then Err(35);
  Sy^[S].Ty:=T;
 End;
 Tpl:=S;
End;

Procedure PProcDecl;
Var IsF,Ref: Boolean; Nm: String; S,I,K,Cnt,First,NN,T,PT,LinkPos: Integer;
    Names: Array[1..20] Of String[40]; SavedSyN,SavedBase,SavedRN: Integer; OldLoc,PSz,Off,V: LongInt;
    OldWithN,OldLoopN: Integer; Res: Integer;
    CpSlot,CpLoc,CpSize: Array[1..30] Of LongInt; NCp: Integer;
    ClrPos1,ClrPos2: LongInt; P2: LongInt; Ad: TAddr; Ps: Integer; Sl: LongInt; Pr: TParm;
Begin
 IsF:=(Tok=K_FUNCTION);
 NextTok;
 If Tok<>T_ID Then Begin Err(1);Exit;End;
 Nm:=TokS;NextTok;
 S:=0;
 I:=SyN;
 While (I>0) And (Sy^[I].Lvl=CurLvl) Do Begin
  If (Sy^[I].Name=Nm) And Sy^[I].Fwd Then Begin S:=I;Break;End;
  Dec(I);
 End;
 If S=0 Then Begin
  If IsF Then S:=AddSym(Nm,SK_FUNC,TY_VOID) Else S:=AddSym(Nm,SK_PROC,TY_VOID);
  Sy^[S].Lab:=NewLab;LabNm^[Sy^[S].Lab]:=Copy(Nm,1,24);
  First:=PmN+1;Cnt:=0;PSz:=0;
  If Tok=T_LP Then PParamList(First,Cnt,PSz);
  Sy^[S].PFirst:=First;Sy^[S].PCnt:=Cnt;Sy^[S].PSize:=PSz;
  If IsF Then Begin
   Skip(T_COLON);
   PType(T);
   If IsAgg(T) And (Ty[T].K<>TK_STR) Then Err(35);
   Sy^[S].Ty:=T;
  End;
 End Else Begin
  Sy^[S].Fwd:=False;IsF:=(Sy^[S].K=SK_FUNC);
 End;
 Skip(T_SEMI);
 { directives }
 If Tok=T_ID Then Begin
  If TokS='FORWARD' Then Begin Sy^[S].Fwd:=True;NextTok;Skip(T_SEMI);Exit;End;
  If (TokS='EXTERNAL') Or (TokS='C') Then Begin
   Sy^[S].Dir:=4;LabExt[Sy^[S].Lab]:=True;
   K:=FindHost(Nm);
   If K>0 Then Begin Sy^[S].Dir:=5;Sy^[S].DirN:=K;End;
   NextTok;Skip(T_SEMI);Exit;
  End;
  If (TokS='GEMDOS') Or (TokS='BIOS') Or (TokS='XBIOS') Then Begin
   If TokS='GEMDOS' Then Sy^[S].Dir:=1 Else If TokS='BIOS' Then Sy^[S].Dir:=2 Else Sy^[S].Dir:=3;
   NextTok;Skip(T_LP);PConstInt(V);Skip(T_RP);Sy^[S].DirN:=V;Skip(T_SEMI);
   Exit;
  End;
 End;
 { corps }
 SavedSyN:=SyN;SavedBase:=RLabBase;SavedRN:=RLabN;OldLoc:=LocSize;
 OldWithN:=WithN;OldLoopN:=LoopN;
 WithN:=0;LoopN:=0;
 Inc(CurLvl);
 If CurLvl>18 Then Err(45);
 FuncStk[CurLvl]:=S;
 RLabBase:=RLabN;
 LocSize:=0;
 If Opt.ClearVars Then LocSize:=2;
 NCp:=0;
 { symboles des parametres }
 Off:=12+Sy^[S].PSize;
 For I:=1 To Sy^[S].PCnt Do Begin
  Pr:=Pm^[Sy^[S].PFirst+I-1];
  Off:=Off-Pr.Slot;
  Ps:=AddSym(Pr.Name,SK_VAR,Pr.Ty);
  Sy^[Ps].Off:=Off;
  If Pr.Proc<>0 Then Sy^[Ps].Tpl:=Pr.Proc
  Else If Pr.Ref Then Sy^[Ps].Ref:=True
  Else If IsAgg(Pr.Ty) Or (Ty[Pr.Ty].K=TK_ARR) Or (Ty[Pr.Ty].K=TK_REC) Then Begin
   Sl:=AllocVar(Ty[Pr.Ty].Size);
   If NCp<30 Then Begin Inc(NCp);CpSlot[NCp]:=Off;CpLoc[NCp]:=Sl;CpSize[NCp]:=Ty[Pr.Ty].Size;End;
   Sy^[Ps].Off:=Sl;
  End Else If (Ty[Pr.Ty].K<>TK_REAL) And (Ty[Pr.Ty].Size<4) Then
   Sy^[Ps].Off:=Off+(4-Ty[Pr.Ty].Size);
 End;
 Res:=0;
 If IsF Then Begin
  Res:=AddSym('',SK_VAR,Sy^[S].Ty);
  Sy^[Res].Off:=AllocVar(Ty[Sy^[S].Ty].Size);
  Sy^[S].Res:=Res;
 End;
 PDecls;
 { prologue }
 Place(Sy^[S].Lab);
 If ExportOn And (CurLvl=2) And (ExpN<60) Then Begin Inc(ExpN);ExpName[ExpN]:=Copy(Nm,1,8);ExpLab[ExpN]:=Sy^[S].Lab;End;
 If Opt.FullDebug And (SymCnt<400) Then Begin Inc(SymCnt);SymNames[SymCnt]:=Copy(Nm,1,8);SymAddrLab[SymCnt]:=Sy^[S].Lab;End;
 E16($4E56);LinkPos:=CP;E16(0);
 If Opt.StackChk Then Begin
  E16($BFEC);E16($8008);P2:=BccS(2);ErrStub(5);PatchS(P2);
 End;
 If Opt.ClearVars Then Begin
  E16($41EE);ClrPos1:=CP;E16(0);          { LEA -n(A6),A0 }
  E16($203C);ClrPos2:=CP;E32(0);          { MOVE.L #cnt,D0 }
  P2:=CP;E16($4258);E16($51C8);E16(P2-CP);
 End Else Begin ClrPos1:=0;ClrPos2:=0;End;
 If IsF And Opt.ClearVars Then Begin End;
 For I:=1 To NCp Do Begin
  E16($226E);E16(CpSlot[I]);              { MOVEA.L slot(A6),A1 }
  E16($41EE);E16(CpLoc[I]);               { LEA loc(A6),A0 }
  BlockCopy(CpSize[I]);
 End;
 Skip(K_BEGIN);
 PCompound(K_END);
 Skip(K_END);
 Skip(T_SEMI);
 { resultat de la fonction }
 If IsF Then Begin
  Ad.M:=1;Ad.D:=Sy^[Res].Off;
  Case Ty[Sy^[S].Ty].K Of
   TK_REAL: LdReal(Ad);
   TK_STR: Begin
     LeaA0(Ad);PushA0;AbsLab($41F9,LitStr(''));PushA0;Svc(S_SCAT);
    End;
  Else LdOrd(Ad,Ty[Sy^[S].Ty].Size);
  End;
 End;
 E16($4E5E);E16($4E75);
 If LocSize And 1=1 Then Inc(LocSize);
 Put16(LinkPos,-LocSize);
 If ClrPos1<>0 Then Begin
  Put16(ClrPos1,-LocSize);
  Put32(ClrPos2,(LocSize Div 2)-1);
 End;
 { fin de portee }
 For I:=SavedRN DownTo RLabBase+1 Do Begin End;
 For I:=RLabBase+1 To RLabN Do
  If (Not RLabDef[I]) And (Not CHalt) Then Begin Err(20);Break;End;
 RLabN:=RLabBase;RLabBase:=SavedBase;
 SyN:=SavedSyN;
 Dec(CurLvl);
 LocSize:=OldLoc;
 WithN:=OldWithN;LoopN:=OldLoopN;
End;

Procedure PDecls;
Begin
 While Not CHalt Do Begin
  Case Tok Of
   K_LABEL: PLabelSection;
   K_CONST: PConstSection;
   K_TYPE: PTypeSection;
   K_VAR: PVarSection;
   K_PROCEDURE,K_FUNCTION: PProcDecl;
   K_BEGIN: Break;
  Else
   If Tok=T_EOF Then Break;
   Err(19);NextTok;
  End;
 End;
End;

{ ------------------------- symboles predefinis ------------------------ }

Procedure InitSymbols;
Var S: Integer;
Begin
 SyN:=0;CurLvl:=0;
 DefType('INTEGER',TY_INT);DefType('SHORT_INTEGER',TY_INT);DefType('LONG_INTEGER',TY_LONG);
 DefType('BYTE',TY_BYTE);DefType('BOOLEAN',TY_BOOL);DefType('CHAR',TY_CHAR);
 DefType('REAL',TY_REAL);DefType('STRING',TY_STR);DefType('TEXT',TY_TEXT);
 DefType('ALFA',MakeArr(MakeSub(TY_INT,1,10),TY_CHAR));
 DefConst('FALSE',TY_BOOL,0);DefConst('TRUE',TY_BOOL,1);
 DefConst('MAXINT',TY_INT,32767);DefConst('LONG_MAXINT',TY_LONG,2147483647);
 S:=AddSym('INPUT',SK_STDFILE,TY_TEXT);S:=AddSym('OUTPUT',SK_STDFILE,TY_TEXT);
 HostN:=0;
 S:=AddSym('ABS',SK_STD,TY_INT);Sy^[S].Std:=F_ABS;
 S:=AddSym('SQR',SK_STD,TY_INT);Sy^[S].Std:=F_SQR;
 S:=AddSym('SQRT',SK_STD,TY_INT);Sy^[S].Std:=F_SQRT;
 S:=AddSym('SIN',SK_STD,TY_INT);Sy^[S].Std:=F_SIN;
 S:=AddSym('COS',SK_STD,TY_INT);Sy^[S].Std:=F_COS;
 S:=AddSym('ARCTAN',SK_STD,TY_INT);Sy^[S].Std:=F_ATAN;
 S:=AddSym('LN',SK_STD,TY_INT);Sy^[S].Std:=F_LN;
 S:=AddSym('EXP',SK_STD,TY_INT);Sy^[S].Std:=F_EXP;
 S:=AddSym('TRUNC',SK_STD,TY_INT);Sy^[S].Std:=F_TRUNC;
 S:=AddSym('LONG_TRUNC',SK_STD,TY_INT);Sy^[S].Std:=F_TRUNC;
 S:=AddSym('SHORT_TRUNC',SK_STD,TY_INT);Sy^[S].Std:=F_TRUNC;
 S:=AddSym('ROUND',SK_STD,TY_INT);Sy^[S].Std:=F_ROUND;
 S:=AddSym('SHORT_ROUND',SK_STD,TY_INT);Sy^[S].Std:=F_ROUND;
 S:=AddSym('LONG_ROUND',SK_STD,TY_INT);Sy^[S].Std:=F_ROUND;
 S:=AddSym('ODD',SK_STD,TY_INT);Sy^[S].Std:=F_ODD;
 S:=AddSym('ORD',SK_STD,TY_INT);Sy^[S].Std:=F_ORD;
 S:=AddSym('CHR',SK_STD,TY_INT);Sy^[S].Std:=F_CHR;
 S:=AddSym('SUCC',SK_STD,TY_INT);Sy^[S].Std:=F_SUCC;
 S:=AddSym('PRED',SK_STD,TY_INT);Sy^[S].Std:=F_PRED;
 S:=AddSym('LENGTH',SK_STD,TY_INT);Sy^[S].Std:=F_LENGTH;
 S:=AddSym('CONCAT',SK_STD,TY_INT);Sy^[S].Std:=F_CONCAT;
 S:=AddSym('COPY',SK_STD,TY_INT);Sy^[S].Std:=F_COPY;
 S:=AddSym('POS',SK_STD,TY_INT);Sy^[S].Std:=F_POS;
 S:=AddSym('EOF',SK_STD,TY_INT);Sy^[S].Std:=F_EOF;
 S:=AddSym('EOLN',SK_STD,TY_INT);Sy^[S].Std:=F_EOLN;
 S:=AddSym('SIZEOF',SK_STD,TY_INT);Sy^[S].Std:=F_SIZEOF;
 S:=AddSym('RANDOM',SK_STD,TY_INT);Sy^[S].Std:=F_RANDOM;
 S:=AddSym('PEEK',SK_STD,TY_INT);Sy^[S].Std:=F_PEEK;
 S:=AddSym('WPEEK',SK_STD,TY_INT);Sy^[S].Std:=F_WPEEK;
 S:=AddSym('LPEEK',SK_STD,TY_INT);Sy^[S].Std:=F_LPEEK;
 S:=AddSym('ADDR',SK_STD,TY_INT);Sy^[S].Std:=F_ADDR;
 S:=AddSym('UPCASE',SK_STD,TY_INT);Sy^[S].Std:=F_UPCASE;
 S:=AddSym('SHL',SK_STD,TY_INT);Sy^[S].Std:=F_SHL;
 S:=AddSym('SHR',SK_STD,TY_INT);Sy^[S].Std:=F_SHR;
 S:=AddSym('INT',SK_STD,TY_INT);Sy^[S].Std:=F_INT;
 S:=AddSym('PWROFTEN',SK_STD,TY_INT);Sy^[S].Std:=F_PWR;
 S:=AddSym('PACK',SK_STD,TY_INT);Sy^[S].Std:=P_PACK;
 S:=AddSym('UNPACK',SK_STD,TY_INT);Sy^[S].Std:=P_UNPACK;
 S:=AddSym('GET',SK_STD,TY_INT);Sy^[S].Std:=P_GET;
 S:=AddSym('PUT',SK_STD,TY_INT);Sy^[S].Std:=P_PUT;
 S:=AddSym('WRITE',SK_STD,TY_INT);Sy^[S].Std:=P_WRITE;
 S:=AddSym('WRITELN',SK_STD,TY_INT);Sy^[S].Std:=P_WRITELN;
 S:=AddSym('READ',SK_STD,TY_INT);Sy^[S].Std:=P_READ;
 S:=AddSym('READLN',SK_STD,TY_INT);Sy^[S].Std:=P_READLN;
 S:=AddSym('NEW',SK_STD,TY_INT);Sy^[S].Std:=P_NEW;
 S:=AddSym('DISPOSE',SK_STD,TY_INT);Sy^[S].Std:=P_DISPOSE;
 S:=AddSym('MARK',SK_STD,TY_INT);Sy^[S].Std:=P_MARK;
 S:=AddSym('RELEASE',SK_STD,TY_INT);Sy^[S].Std:=P_RELEASE;
 S:=AddSym('INSERT',SK_STD,TY_INT);Sy^[S].Std:=P_INSERT;
 S:=AddSym('DELETE',SK_STD,TY_INT);Sy^[S].Std:=P_DELETE;
 S:=AddSym('RESET',SK_STD,TY_INT);Sy^[S].Std:=P_RESET;
 S:=AddSym('REWRITE',SK_STD,TY_INT);Sy^[S].Std:=P_REWRITE;
 S:=AddSym('CLOSE',SK_STD,TY_INT);Sy^[S].Std:=P_CLOSE;
 S:=AddSym('SEEK',SK_STD,TY_INT);Sy^[S].Std:=P_SEEK;
 S:=AddSym('PAGE',SK_STD,TY_INT);Sy^[S].Std:=P_PAGE;
 S:=AddSym('HALT',SK_STD,TY_INT);Sy^[S].Std:=P_HALT;
 S:=AddSym('ERASE',SK_STD,TY_INT);Sy^[S].Std:=P_ERASE;
 S:=AddSym('POKE',SK_STD,TY_INT);Sy^[S].Std:=P_POKE;
 S:=AddSym('WPOKE',SK_STD,TY_INT);Sy^[S].Std:=P_WPOKE;
 S:=AddSym('LPOKE',SK_STD,TY_INT);Sy^[S].Std:=P_LPOKE;
 S:=AddSym('MOVE_BYTE',SK_STD,TY_INT);Sy^[S].Std:=P_MOVEB;
 { bibliotheque GEM (PASGEM / GEMSUBS) integree }
 AddHost('INIT_GEM',S_INITGEM,'','I');
 AddHost('EXIT_GEM',S_EXITGEM,'',' ');
 AddHost('DO_ALERT',S_ALERT,'SI','I');
 AddHost('LINE',S_LINE,'IIII',' ');
 AddHost('MOVE_TO',S_MOVETO,'II',' ');
 AddHost('LINE_TO',S_LINETO,'II',' ');
 AddHost('PLOT',S_PLOT,'II',' ');
 AddHost('PAINT_RECT',S_PRECT,'IIII',' ');
 AddHost('FRAME_RECT',S_FRECT,'IIII',' ');
 AddHost('PAINT_ROUND_RECT',S_PRRECT,'IIII',' ');
 AddHost('FRAME_ROUND_RECT',S_FRRECT,'IIII',' ');
 AddHost('PAINT_OVAL',S_POVAL,'IIII',' ');
 AddHost('FRAME_OVAL',S_FOVAL,'IIII',' ');
 AddHost('PAINT_ARC',S_PARC,'IIIIII',' ');
 AddHost('FRAME_ARC',S_FARC,'IIIIII',' ');
 AddHost('DRAW_STRING',S_DRAWSTR,'IIS',' ');
 AddHost('LINE_COLOR',S_LINECOL,'I',' ');
 AddHost('PAINT_COLOR',S_PAINTCOL,'I',' ');
 AddHost('TEXT_COLOR',S_TEXTCOL,'I',' ');
 AddHost('SET_COLOR',S_SETCOLOR,'IIII',' ');
 AddHost('DRAW_MODE',S_DMODE,'I',' ');
 AddHost('PAINT_STYLE',S_PSTYLE,'I',' ');
 AddHost('PAINT_OUTLINE',S_PAINTOUT,'I',' ');
 AddHost('LINE_STYLE',S_LSTYLE,'I',' ');
 AddHost('TEXT_HEIGHT',S_TEXTHT,'I',' ');
 AddHost('TEXT_STYLE',S_TEXTSTY,'I',' ');
 AddHost('SET_CLIP',S_SETCLIP,'IIII',' ');
 AddHost('SET_MOUSE',S_SETMOUSE2,'I',' ');
 AddHost('SHOW_MOUSE',S_SHOWMOUSE,'',' ');
 AddHost('HIDE_MOUSE',S_HIDEMOUSE,'',' ');
 AddHost('INIT_MOUSE',S_SHOWMOUSE,'',' ');
 AddHost('BEGIN_MOUSE',S_SHOWMOUSE,'',' ');
 AddHost('END_MOUSE',S_SHOWM,'',' ');
 AddHost('CLEAR_SCREEN',S_CLRSCR,'',' ');
 AddHost('GET_KEY',S_GETKEY,'','I');
 AddHost('KEY_PRESSED',S_KEYPRESS,'','B');
 AddHost('KEYPRESS',S_KEYPRESS,'','B');
 AddHost('PAUSE',S_DELAY,'I',' ');
 AddHost('TICKS',S_TICKS,'','I');
 AddHostT('SYS_FONT_SIZE',S_SYSFONT,'IIII',' ');
 AddHostT('BEGIN_UPDATE',S_SHOWM,'',' ');
 AddHostT('END_UPDATE',S_SHOWM,'',' ');
 { AES / PASGEM }
 AddHostT('NEW_MENU',S_NEWMENU,'IS','I');AddHostT('DELETE_MENU',S_DELMENU,'I',' ');
 AddHostT('ADD_MTITLE',S_ADDMTITLE,'IS','I');AddHostT('ADD_MITEM',S_ADDMITEM,'IIS','I');
 AddHostT('DRAW_MENU',S_DRAWMENU,'I',' ');AddHostT('ERASE_MENU',S_ERASEMENU,'I',' ');
 AddHostT('MENU_HILIGHT',S_MENUHI,'II',' ');AddHostT('MENU_NORMAL',S_MENUNORMAL,'II',' ');
 AddHostT('MENU_CHECK',S_MENUCHECK,'III',' ');AddHostT('MENU_ENABLE',S_MENUENABLE,'II',' ');
 AddHostT('MENU_DISABLE',S_MENUDISABLE,'II',' ');AddHostT('MENU_TEXT',S_MENUTEXT,'IIS',' ');
 AddHostT('MENU_REGISTER',S_MENUREG,'IS','I');
 AddHostT('NEW_WINDOW',S_NEWWIN,'ISIIII','I');AddHostT('OPEN_WINDOW',S_OPENWIN,'IIIII',' ');
 AddHostT('CLOSE_WINDOW',S_CLOSEWIN,'I',' ');AddHostT('DELETE_WINDOW',S_DELWIN,'I',' ');
 AddHostT('SET_WSIZE',S_SETWSIZE,'IIIII',' ');AddHostT('SET_WNAME',S_SETWNAME,'IS',' ');
 AddHostT('SET_WINFO',S_SETWINFO,'IS',' ');AddHostT('BORDER_RECT',S_BORDERRECT,'IIIII',' ');
 AddHostT('WORK_RECT',S_WORKRECT,'IIIII',' ');AddHostT('FIRST_RECT',S_FIRSTRECT,'IIIII',' ');
 AddHostT('NEXT_RECT',S_NEXTRECT,'IIIII',' ');AddHostT('RECT_INTERSECT',S_RECTINT,'IIIIIIII','B');
 AddHostT('FRONT_WINDOW',S_FRONTWIN,'','I');AddHostT('BRING_TO_FRONT',S_BRINGFRONT,'I',' ');
 AddHostT('SET_WINDOW',S_SETWINDOW,'I',' ');AddHostT('GET_WINDOW',S_GETWINDOW,'','I');
 AddHostT('WIND_GET',S_WINDGET,'IIIIII',' ');AddHostT('WIND_SET',S_WINDSET,'IIIIII',' ');
 AddHostT('GET_EVENT',S_GETEVENT,'IIIIIIIIIIIIIIIIIIIIII','I');
 AddHostT('NEW_DIALOG',S_NEWDLG,'IIIII','I');AddHostT('DELETE_DIALOG',S_DELDLG,'I',' ');
 AddHostT('ADD_DITEM',S_ADDDITEM,'IIIIIIIII','I');AddHostT('D_COLOR',S_DCOLOR,'IIIII','I');
 AddHostT('SET_DTEXT',S_SETDTEXT,'IISII',' ');AddHostT('SET_DEDIT',S_SETDEDIT,'IISSSII',' ');
 AddHostT('OBJ_SETSTATE',S_OBJSETSTATE,'IIII',' ');AddHostT('OBJ_STATE',S_OBJSTATE,'II','I');
 AddHostT('OBJ_SETFLAGS',S_OBJSETFLAGS,'III',' ');AddHostT('OBJ_FLAGS',S_OBJFLAGS,'II','I');
 AddHostT('CENTER_DIALOG',S_CENTERDLG,'I',' ');AddHostT('DO_DIALOG',S_DODLG,'II','I');
 AddHostT('GET_DEDIT',S_GETDEDIT,'IIS',' ');AddHostT('REDO_DIALOG',S_REDODLG,'II','I');
 AddHostT('END_DIALOG',S_ENDDLG,'I',' ');AddHostT('SHOW_DIALOG',S_SHOWDLG,'II',' ');
 AddHostT('GET_IN_FILE',S_GETINFILE,'II','B');AddHostT('GET_OUT_FILE',S_GETOUTFILE,'SI','B');
 AddHostT('SET_MFORM',S_SETMFORM,'I',' ');
 AddHostT('LOAD_RESOURCE',S_LOADRSC,'S','B');AddHostT('FREE_RESOURCE',S_FREERSC,'',' ');
 AddHostT('FIND_MENU',S_FINDMENU,'II',' ');AddHostT('FIND_DIALOG',S_FINDDLG,'II',' ');
 AddHostT('FIND_ALERT',S_FINDALERT,'II',' ');
 { bibliotheque auxiliaire (AUXSUBS.PAS) }
 AddHostT('PEEK',S_PEEKB,'I','I');
 AddHostT('WPEEK',S_PEEKW,'I','I');
 AddHostT('LPEEK',S_PEEKL,'I','I');
 AddHostT('POKE',S_POKEB,'II',' ');
 AddHostT('WPOKE',S_POKEW,'II',' ');
 AddHostT('LPOKE',S_POKEL,'II',' ');
 AddHostT('MOVE_BYTE',S_MOVEB,'III',' ');
 AddHost('MOVE_WORD',S_MOVEW,'III',' ');
 AddHost('MOVE_LONG',S_MOVEL,'III',' ');
 AddHostT('IN_SUPER',S_INSUPER,'','B');
 AddHostT('SUPER',S_NOP1,'I',' ');
 { suite de la bibliotheque auxiliaire (AUXSUBS.PAS) et divers }
 AddHost('GET_DATE',S_GETDATE,'VVV',' ');AddHost('GET_TIME',S_GETTIME,'VVV',' ');
 AddHost('SET_DATE',S_SETDATE,'III',' ');AddHost('SET_TIME',S_SETTIME,'III',' ');
 AddHost('CLOCK',S_CLOCK,'','I');
 AddHost('C_TO_PSTR',S_C2P,'VV',' ');AddHost('P_TO_CSTR',S_P2C,'VV',' ');
 AddHost('SAVE_SCRN',S_SAVESCR,'V',' ');AddHost('RESTR_SCRN',S_RESTSCR,'V',' ');
 AddHost('READ_SCRN',S_READSCR,'SV','I');AddHost('WRITE_SCRN',S_WRITESCR,'SV','I');
 AddHost('IO_STATE',S_IOSTATE,'','B');AddHost('IO_RESULT',S_IORESULT,'','I');
 AddHost('IO_CHECK',S_IOCHECK,'I',' ');
 AddHost('CLREOL',S_VT0,'',' ');AddHost('CLRSCR',S_VT0+1,'',' ');AddHost('CLRSCRN',S_VT0+1,'',' ');
 AddHost('CRTINIT',S_VT0+2,'',' ');AddHost('CRTEXIT',S_VT0+3,'',' ');
 AddHost('DELLINE',S_VT0+4,'',' ');AddHost('INSLINE',S_VT0+5,'',' ');
 AddHost('INVERSEVIDEO',S_VT0+6,'',' ');AddHost('NORMVIDEO',S_VT0+7,'',' ');
 AddHost('CURS_UP',S_VT0+8,'',' ');AddHost('CURS_DOWN',S_VT0+9,'',' ');
 AddHost('CURS_RIGHT',S_VT0+10,'',' ');AddHost('CURS_LEFT',S_VT0+11,'',' ');
 AddHost('CURS_HOME',S_VT0+12,'',' ');AddHost('CURS_UP_2',S_VT0+13,'',' ');
 AddHost('CLREOS',S_VT0+14,'',' ');AddHost('CLR_EOS',S_VT0+14,'',' ');
 AddHost('CURS_ON',S_VT0+15,'',' ');AddHost('CURS_OFF',S_VT0+16,'',' ');
 AddHost('GOTOXY',S_GOTOXY,'II',' ');
 AddHost('TEXTCOLOR',S_TCOLOR,'I',' ');AddHost('TEXTBACKGROUND',S_TBACK,'I',' ');
 AddHost('CMD_ARGS',S_CMDARGS,'','I');AddHost('CMD_GETARG',S_CMDGETARG,'IV',' ');
 AddHost('OPTION',S_OPTION,'S','B');AddHost('FILENAME',S_FILENAME,'S','B');
 AddHost('HANDLE',S_HANDLE,'V','I');AddHost('BASEPAGE',S_BASEPAGE,'V',' ');
 AddHost('CHAIN',S_CHAIN,'S',' ');AddHost('RENAME',S_FRENAME,'VV',' ');
 { Ptr / Addr : declarations EXTERNAL de l'utilisateur }
 AddHostT('PTR',S_IDENT,'I','I');AddHostT('ADDR',S_IDENT,'V','I');
 AddHostT('PTR_BYTE',S_IDENT,'I','I');AddHostT('PTR_CHAR',S_IDENT,'I','I');
 AddHostT('PTR_INTEGER',S_IDENT,'I','I');AddHostT('PTR_LONG_INTEGER',S_IDENT,'I','I');
 AddHostT('PTR_L',S_IDENT,'I','I');
 AddHostT('ADDR_BYTE',S_IDENT,'V','I');AddHostT('ADDR_CHAR',S_IDENT,'V','I');
 AddHostT('ADDR_INTEGER',S_IDENT,'V','I');AddHostT('ADDR_LONG_INTEGER',S_IDENT,'V','I');
End;

{ ------------------------- programme complet -------------------------- }

Procedure ResolveFixes;
Var I,P: Integer; D: LongInt; V: LongInt;
Begin
 For I:=1 To FixN Do Begin
  P:=Fix[I].Lab;
  If Fix[I].Kind=2 Then Continue;
  If LabPos[P]<0 Then Begin
   If Not CHalt Then Begin
    TokLine:=CurLn;
    If LabNm^[P]<>'' Then CompError(117,T3('Unsatisfied external or forward: ','Externe ou forward non r'#130'solu : ','Nicht aufgeloest: ')+LabNm^[P]) Else Err(33);
   End;
   Continue;
  End;
  If Fix[I].Kind=0 Then Begin
   D:=LabPos[P]-Fix[I].Pos;
   If (D<-32768) Or (D>32767) Then Begin Err(27);D:=0;End;
   Put16(Fix[I].Pos,D);
  End Else Begin
   V:=LabPos[P];
   Put32(Fix[I].Pos,V);
  End;
 End;
End;

Procedure EmitLiterals;
Var I,J: Integer; D: Double; B: Int64; S: String;
Begin
 If Odd(CP) Then E8(0);
 For I:=1 To LitN Do Begin
  Place(Lits[I].Lab);
  If Lits[I].K=0 Then Begin
   S:=Lits[I].S^;
   E8(Length(S));
   For J:=1 To Length(S) Do E8(Ord(S[J]));
   If Odd(CP) Then E8(0);
  End Else Begin
   If EncodeReal(Lits[I].R,B)<>0 Then Begin Err(18);B:=0;End;
   E32(LongInt(Cardinal(B Shr 32)));E32(LongInt(Cardinal(B And $FFFFFFFF)));
  End;
 End;
End;

Function ProgramBody: Boolean;
Var S,I: Integer; EndLab: Integer; StartPos: LongInt;
Begin
 ProgramBody:=False;
 NextTok;
 If Tok=K_PROGRAM Then Begin
  NextTok;
  If Tok=T_ID Then Begin ProgName:=TokS;NextTok;End Else Err(1);
  If Tok=T_LP Then Begin
   While (Tok<>T_RP) And (Tok<>T_EOF) Do NextTok;
   Skip(T_RP);
  End;
  Skip(T_SEMI);
 End Else Err(0);
 InitTypes;InitSymbols;
 CurLvl:=1;
 CP:=0;LabN:=0;FixN:=0;FillChar(LabNm^,SizeOf(TLabNmArr),0);FillChar(LabExt,SizeOf(LabExt),0);RelN:=0;LitN:=0;WithN:=0;LoopN:=0;
 GSize:=16;LocSize:=0;PendN:=0;SymCnt:=0;RLabN:=0;RLabBase:=0;PmN:=0;FlN:=0;
 FillChar(FuncStk,SizeOf(FuncStk),0);
 MainLab:=NewLab;LabNm^[MainLab]:='MAIN';
 { amorcage : A4 <- base des variables globales ; A6 <- 0 ; appel du corps }
 E16($49F9);
 If FixN<MAXFIX Then Begin Inc(FixN);Fix[FixN].Pos:=CP;Fix[FixN].Lab:=0;Fix[FixN].Kind:=2;End;
 If RelN<MAXREL Then Begin Inc(RelN);Rel[RelN]:=CP;End;
 E32(0);
 E16($9DCE);
 AbsLab($4EB9,MainLab);
 E16($4267);E16($4E41);
 PDecls;
 If CHalt Then Exit;
 { corps du programme principal }
 Place(MainLab);
 If Opt.FullDebug And (SymCnt<400) Then Begin Inc(SymCnt);SymNames[SymCnt]:='MAIN';SymAddrLab[SymCnt]:=MainLab;End;
 Skip(K_BEGIN);
 PCompound(K_END);
 Skip(K_END);
 If Tok<>T_DOT Then ErrExp('.') Else NextTok;
 E16($4E75);
 { routines externes non disponibles : appel -> erreur d'execution explicite }
 For S:=1 To LabN Do
  If LabExt[S] And (LabPos[S]<0) Then Begin
   If ExtN<60 Then Begin
    Inc(ExtN);ExtName[ExtN]:=Copy(LabNm^[S],1,8);ExtFirst[ExtN]:=ExtPosN+1;ExtCnt[ExtN]:=0;
    For I:=1 To FixN Do
     If (Fix[I].Kind=1) And (Fix[I].Lab=S) And (ExtPosN<3000) Then Begin
      Inc(ExtPosN);ExtPos[ExtPosN]:=Fix[I].Pos;Inc(ExtCnt[ExtN]);
     End;
   End;
   Place(S);
   AbsLab($41F9,LitStr(LabNm^[S]));
   PushA0;Svc(S_NOEXT);E16($4E75);
  End;
 EmitLiterals;
 ProgramBody:=Not CHalt;
End;

{ ------------------------- fichier objet (.O) ------------------------- }

Var
 ObjFlags : LongInt;
 OutProgType : Integer;
 OutModule : Boolean;

Var
 OBuf : PBytes;
 OLen, OMax : LongInt;
 IBuf : PBytes;
 ILen, IPos : LongInt;

Procedure OBegin;
Begin
 If OBuf=Nil Then Begin OMax:=CODEMAX+65536;OBuf:=BigMem(OMax);End;
 OLen:=0;
End;

Procedure OPutB(V: LongInt);
Begin
 If OLen<OMax Then Begin OBuf^[OLen]:=V And $FF;Inc(OLen);End;
End;

Procedure OPut(Var X; N: LongInt);
Var I: LongInt; P: PBytes;
Begin
 P:=PBytes(@X);
 For I:=0 To N-1 Do OPutB(P^[I]);
End;

Function OEnd(Const Name: String): Boolean;
Begin
 OEnd:=VfsSave(Name,OBuf,OLen);
End;

Function IBegin(Const Name: String): Boolean;
Begin
 IPos:=0;
 IBegin:=VfsLoad(Name,IBuf,ILen);
End;

Procedure IGet(Var X; N: LongInt; Var Got: Word);
Var I: LongInt; P: PBytes;
Begin
 P:=PBytes(@X);Got:=0;
 For I:=0 To N-1 Do If IPos<ILen Then Begin P^[I]:=IBuf^[IPos];Inc(IPos);Inc(Got);End;
End;

Procedure IEnd;
Begin
 If IBuf<>Nil Then BigFree(IBuf,ILen+16);
 IBuf:=Nil;
End;

Procedure PutL(V: LongInt);
Begin
 OPutB(V Shr 24);OPutB(V Shr 16);OPutB(V Shr 8);OPutB(V);
End;

Function GetL(Var V: LongInt): Boolean;
Var B: Array[0..3] Of Byte; N: Word;
Begin
 IGet(B,4,N);
 GetL:=(N=4);
 V:=(LongInt(B[0]) Shl 24) Or (LongInt(B[1]) Shl 16) Or (LongInt(B[2]) Shl 8) Or B[3];
End;

Procedure PatchFixKind2;
Var I: Integer;
Begin
 For I:=1 To FixN Do
  If Fix[I].Kind=2 Then Put32(Fix[I].Pos,CP+G_BIAS);
End;

Function WriteObject(Const Name: String): Boolean;
Var I,J: Integer; Hdr: Array[0..3] Of Char; S: String; Nm: Array[0..7] Of Char; A: LongInt;
Begin
 WriteObject:=False;
 PatchFixKind2;
 ResolveFixes;
 If CHalt Or (CErrN>0) Then Exit;
 ObjFlags:=Opt.ProgType;OutProgType:=Opt.ProgType;OutModule:=ModuleMode;
 If ModuleMode Then ObjFlags:=ObjFlags Or $200;
 If Conf.FullDebug Or Opt.FullDebug Then ObjFlags:=ObjFlags Or $100;
 If SpaceS>=0 Then Begin
  If SpaceS>1022 Then SpaceS:=1022;
  ObjFlags:=ObjFlags Or (LongInt(SpaceS+1) Shl 12);
 End;
 If SpaceU>=0 Then Begin
  If SpaceU>510 Then SpaceU:=510;
  ObjFlags:=ObjFlags Or (LongInt(SpaceU+1) Shl 22);
 End;
 OBegin;
 Hdr[0]:='P';Hdr[1]:='P';Hdr[2]:='O';Hdr[3]:='2';
 OPut(Hdr,4);
 PutL(ObjFlags);PutL(CP);PutL(GSize);PutL(RelN);PutL(SymCnt);
 OPut(Code^,CP);
 For I:=1 To RelN Do PutL(Rel[I]);
 For I:=1 To SymCnt Do Begin
  FillChar(Nm,8,0);
  S:=SymNames[I];
  For J:=1 To Length(S) Do If J<=8 Then Nm[J-1]:=S[J];
  OPut(Nm,8);
  PutL(LabPos[SymAddrLab[I]]);
 End;
 { symboles exportes et references externes (compilation modulaire) }
 PutL(ExpN);
 For I:=1 To ExpN Do Begin
  FillChar(Nm,8,0);
  For J:=1 To Length(ExpName[I]) Do If J<=8 Then Nm[J-1]:=ExpName[I][J];
  OPut(Nm,8);PutL(LabPos[ExpLab[I]]);
 End;
 PutL(ExtN);
 For I:=1 To ExtN Do Begin
  FillChar(Nm,8,0);
  For J:=1 To Length(ExtName[I]) Do If J<=8 Then Nm[J-1]:=ExtName[I][J];
  OPut(Nm,8);PutL(ExtCnt[I]);
  For J:=ExtFirst[I] To ExtFirst[I]+ExtCnt[I]-1 Do PutL(ExtPos[J]);
 End;
 WriteObject:=OEnd(Name);
End;

{ Compile le fichier source Name ; ecrit Name.O ; retourne True si succes }
Procedure CompAlloc;
Begin
 If Sy=Nil Then Begin
  Sy:=BigMem(SizeOf(TSyArr));Fl:=BigMem(SizeOf(TFlArr));Pm:=BigMem(SizeOf(TPmArr));
  LabNm:=BigMem(SizeOf(TLabNmArr));
  FillChar(Sy^,SizeOf(TSyArr),0);
 End;
End;

Function CompileFile(Const Name,ObjName: String): Boolean;
Var Ok: Boolean;
Begin
 CompAlloc;
 CompileFile:=False;
 FreeSource;
 SrcFileName:=Name;
 If Not LoadLines(Name,False) Then Begin
  CErrN:=1;CErrs[1].Line:=0;CErrs[1].Col:=0;CErrs[1].Num:=28;
  CErrs[1].Msg:=T3('File not found: ','Fichier introuvable : ','Datei nicht gefunden: ')+Copy(Name,1,60);
  Exit;
 End;
 If Code=Nil Then Code:=BigMem(CODEMAX);
 LexInit(Name);
 Ok:=ProgramBody;
 If Ok Then Ok:=WriteObject(ObjName);
 If CErrN>0 Then Ok:=False;
 FreeSource;
 CompileFile:=Ok;
End;

{ ------------------------- editeur de liens --------------------------- }
{ Lit un ou plusieurs fichiers .O (programme + modules) et produit un
  programme GEMDOS (.PRG / .TOS / .ACC) en y associant la bibliotheque
  d'execution (PASLIB / PASGEM) integree. Les references externes d'un
  fichier sont resolues avec les symboles exportes (directive E+) des autres. }

Const MAXLO = 5;

Type
 TLObj = Record
  Fl,Tl,Bl : LongInt;
  Buf  : PByteArr;
  NRel : Integer;
  Rl   : Array[1..MAXREL] Of LongInt;
  NSym : Integer;
  SN   : Array[1..400] Of String[8];
  SA   : Array[1..400] Of LongInt;
  NExp : Integer;
  EN   : Array[1..60] Of String[8];
  EO   : Array[1..60] Of LongInt;
  NExt : Integer;
  XN   : Array[1..60] Of String[8];
  XF,XC: Array[1..60] Of Integer;
  XP   : Array[1..3000] Of LongInt;
  Base : LongInt;
 End;

Type
 TLOArr = Array[1..MAXLO] Of TLObj;

Var
 LO : ^TLOArr;

Function ReadNm8: String;
Var Nm: Array[0..7] Of Char; N: Word; S: String; I: Integer;
Begin
 IGet(Nm,8,N);
 S:='';
 For I:=0 To 7 Do If Nm[I]<>#0 Then S:=S+Nm[I];
 ReadNm8:=S;
End;

Function ReadObj(Const Name: String; K: Integer; Var Msg: String): Boolean;
Var Hdr: Array[0..3] Of Char; N: Word; NR,NS,I,J,C: LongInt; V: LongInt;
Begin
 ReadObj:=False;
 If Not IBegin(Name) Then Begin Msg:=T3('Cannot open ','Impossible d''ouvrir ','Kann nicht oeffnen ')+Name;Exit;End;
 IGet(Hdr,4,N);
 If (N<4) Or (Hdr[0]<>'P') Or (Hdr[1]<>'P') Or (Hdr[2]<>'O') Then Begin
  IEnd;Msg:=T3('Not an object file: ','Fichier objet invalide : ','Kein Objektfile: ')+Name;Exit;
 End;
 GetL(LO^[K].Fl);GetL(LO^[K].Tl);GetL(LO^[K].Bl);GetL(NR);GetL(NS);
 If (LO^[K].Tl<=0) Or (LO^[K].Tl>CODEMAX) Or (NR>MAXREL) Or (NS>400) Then Begin IEnd;Msg:='Bad object';Exit;End;
 LO^[K].Buf:=BigMem(CODEMAX);
 IGet(LO^[K].Buf^,LO^[K].Tl,N);
 LO^[K].NRel:=NR;
 For I:=1 To NR Do GetL(LO^[K].Rl[I]);
 LO^[K].NSym:=NS;
 For I:=1 To NS Do Begin LO^[K].SN[I]:=ReadNm8;GetL(LO^[K].SA[I]);End;
 LO^[K].NExp:=0;LO^[K].NExt:=0;
 If GetL(C) Then Begin
  LO^[K].NExp:=C;
  For I:=1 To C Do Begin LO^[K].EN[I]:=ReadNm8;GetL(LO^[K].EO[I]);End;
  GetL(C);
  LO^[K].NExt:=C;
  J:=0;
  For I:=1 To C Do Begin
   LO^[K].XN[I]:=ReadNm8;GetL(V);
   LO^[K].XF[I]:=J+1;LO^[K].XC[I]:=V;
   While V>0 Do Begin Inc(J);GetL(LO^[K].XP[J]);Dec(V);End;
  End;
 End;
 IEnd;
 ReadObj:=True;
End;

Procedure LinkAlloc;
Begin
 If LO=Nil Then LO:=BigMem(SizeOf(TLOArr));
End;

Function LinkObject(Const ObjName,PrgName,Extra: String; Var Msg: String): Boolean;
Var NObj,K,I,J,M,P: Integer; Cat: PByteArr; Tot,BlMax,Last,D,Ad: LongInt; B: Byte; Hd: Array[0..1] Of Byte;
    Stat: Word; Ent: Array[0..13] Of Byte; Nm,L: String; NS: Integer; Bn: String;
    Names: Array[1..MAXLO] Of String[80]; RAll: Array[1..MAXREL] Of LongInt; NR: Integer; Found: Boolean;
    SyN: Array[1..400] Of String[8]; SyA: Array[1..400] Of LongInt; SKb,UKb: LongInt;
 Procedure W32(V: LongInt);
 Begin PutL(V);End;
 Function Stem(Const S0: String): String;
 Var T: String; Q: Integer;
 Begin
  T:=Upper(ShortName(S0));
  Q:=Pos('.',T);
  If Q>0 Then T:=Copy(T,1,Q-1);
  Stem:=T;
 End;
Begin
 LinkObject:=False;Msg:='';
 NObj:=1;Names[1]:=ObjName;
 L:=Extra;
 While (L<>'') And (NObj<MAXLO) Do Begin
  P:=Pos(',',L);
  If P=0 Then Begin Nm:=TrimStr(L);L:='';End Else Begin Nm:=TrimStr(Copy(L,1,P-1));L:=Copy(L,P+1,200);End;
  If Nm<>'' Then Begin
   If Pos('.',ShortName(Nm))=0 Then Nm:=Nm+'.O';
   If Stem(Nm)<>Stem(ObjName) Then Begin Inc(NObj);Names[NObj]:=Nm;End;
  End;
 End;
 For K:=1 To NObj Do LO^[K].Buf:=Nil;
 For K:=1 To NObj Do
  If Not ReadObj(Names[K],K,Msg) Then Begin
   For I:=1 To NObj Do If LO^[I].Buf<>Nil Then BigFree(LO^[I].Buf,CODEMAX);
   Exit;
  End;
 { assemblage }
 Cat:=BigMem(CODEMAX);
 Tot:=0;BlMax:=0;
 For K:=1 To NObj Do Begin
  LO^[K].Base:=Tot;
  If Tot+LO^[K].Tl>CODEMAX Then Begin Msg:=ErrMsg(26);BigFree(Cat,CODEMAX);Exit;End;
  Move(LO^[K].Buf^,Cat^[Tot],LO^[K].Tl);
  Tot:=Tot+LO^[K].Tl;
  If Odd(Tot) Then Begin Cat^[Tot]:=0;Inc(Tot);End;
  If LO^[K].Bl>BlMax Then BlMax:=LO^[K].Bl;
 End;
 { decalage des adresses absolues des modules }
 For K:=2 To NObj Do
  For I:=1 To LO^[K].NRel Do Begin
   P:=LO^[K].Base+LO^[K].Rl[I];
   Ad:=(LongInt(Cat^[P]) Shl 24) Or (LongInt(Cat^[P+1]) Shl 16) Or (LongInt(Cat^[P+2]) Shl 8) Or Cat^[P+3];
   Ad:=Ad+LO^[K].Base;
   Cat^[P]:=(Ad Shr 24) And $FF;Cat^[P+1]:=(Ad Shr 16) And $FF;Cat^[P+2]:=(Ad Shr 8) And $FF;Cat^[P+3]:=Ad And $FF;
  End;
 { resolution des references externes }
 For K:=1 To NObj Do
  For I:=1 To LO^[K].NExt Do Begin
   Found:=False;Ad:=0;
   For M:=1 To NObj Do
    If M<>K Then
     For J:=1 To LO^[M].NExp Do
      If (Not Found) And (LO^[M].EN[J]=LO^[K].XN[I]) Then Begin Found:=True;Ad:=LO^[M].Base+LO^[M].EO[J];End;
   If Found Then
    For J:=LO^[K].XF[I] To LO^[K].XF[I]+LO^[K].XC[I]-1 Do Begin
     P:=LO^[K].Base+LO^[K].XP[J];
     Cat^[P]:=(Ad Shr 24) And $FF;Cat^[P+1]:=(Ad Shr 16) And $FF;Cat^[P+2]:=(Ad Shr 8) And $FF;Cat^[P+3]:=Ad And $FF;
    End;
  End;
 NR:=0;
 For K:=1 To NObj Do
  For I:=1 To LO^[K].NRel Do If NR<MAXREL Then Begin Inc(NR);RAll[NR]:=LO^[K].Base+LO^[K].Rl[I];End;
 NS:=0;
 For K:=1 To NObj Do
  For I:=1 To LO^[K].NSym Do If NS<400 Then Begin Inc(NS);SyN[NS]:=LO^[K].SN[I];SyA[NS]:=LO^[K].Base+LO^[K].SA[I];End;
 OBegin;
 Hd[0]:=$60;Hd[1]:=$1A;
 OPut(Hd,2);
 W32(Tot);W32(0);W32(BlMax+4096);W32(NS*14);
 { champ reserve : taille pile+tas ($S, Ko) en mot fort, memoire laissee ($U, Ko) en mot faible }
 SKb:=(LO^[1].Fl Shr 12) And $3FF;UKb:=(LO^[1].Fl Shr 22) And $1FF;
 If SKb>0 Then Begin Dec(SKb);If SKb=0 Then SKb:=1;UKb:=0;End
 Else Begin
  If UKb>0 Then Dec(UKb) Else If (LO^[1].Fl And 3)=1 Then UKb:=0 Else UKb:=10;
 End;
 W32((LongInt(SKb) Shl 16) Or UKb);
 W32(LO^[1].Fl And $100);
 Stat:=0;OPut(Stat,2);
 OPut(Cat^,Tot);
 For I:=1 To NS Do Begin
  FillChar(Ent,14,0);
  For J:=1 To Length(SyN[I]) Do Ent[J-1]:=Ord(SyN[I][J]);
  Ent[8]:=$02;Ent[9]:=$00;
  Ent[10]:=(SyA[I] Shr 24) And $FF;Ent[11]:=(SyA[I] Shr 16) And $FF;Ent[12]:=(SyA[I] Shr 8) And $FF;Ent[13]:=SyA[I] And $FF;
  OPut(Ent,14);
 End;
 If NR=0 Then W32(0)
 Else Begin
  Last:=RAll[1];W32(Last);
  For I:=2 To NR Do Begin
   D:=RAll[I]-Last;Last:=RAll[I];
   While D>254 Do Begin B:=1;OPut(B,1);D:=D-254;End;
   B:=D;OPut(B,1);
  End;
  B:=0;OPut(B,1);
 End;
 For I:=1 To NObj Do BigFree(LO^[I].Buf,CODEMAX);
 BigFree(Cat,CODEMAX);
 If Not OEnd(PrgName) Then Begin
  Msg:=T3('Cannot create ','Impossible de cr'#130'er ','Kann nicht erzeugen ')+PrgName;Exit;
 End;
 LinkObject:=True;
End;

{ ---- compilation et liaison : appels depuis l'environnement integre ---- }

Var
  CompLog : Array[1..60] Of String[120];
  CompLogN : LongInt;
  CompQuiet : Boolean;

Function CompilerErrorHook(Line, Col, Num : Integer; Const Msg : String) : Integer;
Begin
  CompilerErrorHook := 1;
  If CompLogN < 60 Then
  Begin
    Inc(CompLogN);
    CompLog[CompLogN] := ShortName(SrcFileName) + '(' + IStr(Line) + ',' + IStr(Col) + ') erreur ' + IStr(Num) + ' : ' + Msg;
  End;
End;

Procedure CompilerListHook(Ln : Integer; Const S : String);
Begin
End;

Function ChangeExt(Const N, Ext : String) : String;
Var I : LongInt;
Begin
  I := Length(N);
  While (I > 0) And (N[I] <> '.') And (N[I] <> '\') And (N[I] <> ':') Do Dec(I);
  If (I > 0) And (N[I] = '.') Then ChangeExt := Copy(N, 1, I) + Ext Else ChangeExt := N + '.' + Ext;
End;

Function PrgExt(T : LongInt) : String;
Begin
  Case T Of
    1 : PrgExt := 'TOS';
    2 : PrgExt := 'ACC';
  Else
    PrgExt := 'PRG';
  End;
End;

Var
  CompiledInit : Boolean;

{ compile Src (chemin du ST) puis lie le programme ; ProgT : 0 GEM, 1 TOS,
  2 ACC ; rend le nom du programme produit ou '' (erreurs dans CompLog) }
{ le resultat n'est ecrit qu'a la sortie (sous OS2PC, le resultat ecrit
  au debut etait abime par la liaison quand elle echouait) }
Function PasBuild(Src : String; ProgT : LongInt; Debug : Boolean) : String;
Var Obj, Prg, Msg : String; Ok : Boolean;
Begin
  If Not CompiledInit Then
  Begin
    Lang := 1;
    CompiledInit := True;
  End;
  CompLogN := 0;
  CompAlloc; LinkAlloc;
  FillChar(Conf, SizeOf(Conf), 0);
  Conf.ProgType := ProgT; Conf.PauseErr := False; Conf.ChainLink := True;
  Conf.FullDebug := Debug; Conf.RangeChk := True; Conf.ClearVars := True; Conf.StackChk := True;
  Obj := ChangeExt(Src, 'O');
  ListHook := False;
  Ok := CompileFile(Src, Obj);
  If Not Ok Then
  Begin
    If CErrN = 0 Then
    Begin
      Inc(CompLogN);
      CompLog[CompLogN] := 'Compilation impossible : ' + Src;
    End;
    PasBuild := '';
    Exit;
  End;
  If OutModule Then
  Begin
    PasBuild := Obj;
    Exit;
  End;
  Prg := ChangeExt(Src, PrgExt(OutProgType));
  If Not LinkObject(Obj, Prg, '', Msg) Then
  Begin
    Inc(CompLogN);
    CompLog[CompLogN] := Msg;
    PasBuild := '';
    Exit;
  End;
  Dummy := VfsDelete(Obj);
  PasBuild := Prg;
End;

{ ==================================================================== }
{ Bibliotheque d'execution de Personal Pascal (TRAP #6)                 }
{ ==================================================================== }
{ Les programmes produits par le compilateur appellent leur bibliotheque
  par TRAP #6 (numero du service dans D0.W, arguments empiles de gauche a
  droite, depiles par le service, resultat dans D0 ; reels : D0 mot fort,
  D1 mot faible). Comme dans DEV-COOLS (OSSPAS.PAS), la bibliotheque est
  faite par l'hote ; ATARIST la garde residente : c'est le " PASLIB
  resident " d'ATARIST. Chaque programme (et chaque accessoire) a son
  propre etat, retrouve par l'adresse de ses variables globales (A4). }

Const
  MaxPSlot = 10;
  MaxPFile = 16;
  S_IDE = 400;                         { PASCAL.PRG : ouvre l'environnement integre }

Type
  TPFile = Record
    Used, IsText, Writing, EofV : Boolean;
    Fh : LongInt;                      { poignee du systeme de fichiers (Fo) }
    ESize, Pk : LongInt;
    Name : String[80];
    RBuf : Array[0..511] Of Byte;
    RLen, RPos : LongInt;
    WBuf : Array[0..511] Of Byte;
    WLen : LongInt;
    Gh : LongInt;
  End;

  TPSlot = Record
    Used : Boolean;
    A4, Bp : LongInt;
    HeapLo, HeapPtr : LongInt;
    TmpA, SetA, FBufA : LongInt;
    TmpIdx, SetIdx : LongInt;
    F : Array[1..MaxPFile] Of TPFile;
    OutSel, InSel : LongInt;
    ConBuf : String;
    ConPos : LongInt;
    Seed : LongInt;
    IoCheckOn : Boolean;
    IoRes : LongInt;
    { graphisme de GEMSUBS }
    GemOn : Boolean;
    PenX, PenY, LinCol, FilCol, TxtCol, FilSty, DMode, TxtHt : LongInt;
    ClipOn : Boolean;
    ClX, ClY, ClW, ClH : LongInt;
    CurWin, OrgX, OrgY : LongInt;       { Set_Window : origine des dessins }
  End;
  PPSlot = ^TPSlot;

Var
  PSlots : Array[0..MaxPSlot - 1] Of PPSlot;
  PS : PPSlot;                          { etat du programme courant }
  RtSv : LongInt;
  RtArg : LongInt;
  ClockAdj : LongInt;
  DateOvOn : Boolean;                   { date choisie par Set_Date }
  DateOvY, DateOvM, DateOvD, DateOvHost : LongInt;

Function RtPop : LongInt;
Begin
  RtPop := SRL(RtArg);
  RtArg := RtArg + 4;
End;

Function GetPS(A : LongInt) : String;
Var S : String; N, I : LongInt;
Begin
  N := SRB(A);
  S := '';
  For I := 1 To N Do S := S + Chr(SRB(A + I));
  GetPS := S;
End;

Procedure PutPS(A : LongInt; Const S : String; Max : LongInt);
Var N, I : LongInt;
Begin
  N := Length(S);
  If N > Max Then N := Max;
  If N > 255 Then N := 255;
  SWB(A, N);
  For I := 1 To N Do SWB(A + I, Ord(S[I]));
End;

Function PopR : Double;
Var Hi, Lo : LongInt; I : Int64;
Begin
  Hi := RtPop; Lo := RtPop;
  I := (Int64(Hi) Shl 32) Or (Int64(Lo) And $FFFFFFFF);
  PopR := DecodeReal(I);
End;

Procedure RtFail(C : LongInt); Forward;

Procedure RetR(D : Double);
Var I : Int64;
Begin
  If EncodeReal(D, I) <> 0 Then
  Begin
    RtFail(10);
    I := 0;
  End;
  R[0] := LongInt(I Shr 32);
  R[1] := LongInt(I And $FFFFFFFF);
End;

Function ReadRealMem(A : LongInt) : Double;
Var I : Int64;
Begin
  I := (Int64(SRL(A)) Shl 32) Or (Int64(SRL(A + 4)) And $FFFFFFFF);
  ReadRealMem := DecodeReal(I);
End;

Procedure WriteRealMem(A : LongInt; D : Double);
Var I : Int64;
Begin
  If EncodeReal(D, I) <> 0 Then
  Begin
    RtFail(10);
    I := 0;
  End;
  SWL(A, LongInt(I Shr 32));
  SWL(A + 4, LongInt(I And $FFFFFFFF));
End;

Function IncDecStr(Const S : String) : String;
Var Rr : String; I : LongInt;
Begin
  Rr := S; I := Length(Rr);
  While I >= 1 Do
  Begin
    If Rr[I] = '9' Then
    Begin
      Rr[I] := '0';
      Dec(I);
    End
    Else
    Begin
      Rr[I] := Chr(Ord(Rr[I]) + 1);
      IncDecStr := Rr;
      Exit;
    End;
  End;
  IncDecStr := '1' + Rr;
End;

{ D >= 0 : notation fixe W:D ; D < 0 : notation E (1.23456E+02) }
Function FmtReal(X : Double; W, D : LongInt) : String;
Var S, Dg, Ip, Fp, Zz : String; Neg, Nz : Boolean; M : Int64; E, I : Integer;
Begin
  If DecDigits(X, Neg, M, E) Then Str(M, Dg)
  Else
  Begin
    Dg := '00000000000'; E := 0; Neg := False;
  End;
  If D >= 0 Then
  Begin
    If D > 20 Then D := 20;
    If W < 0 Then W := 0;
    If E >= 0 Then
    Begin
      Ip := Copy(Dg, 1, E + 1); Fp := Copy(Dg, E + 2, 40);
      While Length(Ip) < E + 1 Do Ip := Ip + '0';
    End
    Else
    Begin
      Ip := '0'; Zz := '';
      For I := 1 To -E - 1 Do Zz := Zz + '0';
      Fp := Zz + Dg;
    End;
    If Length(Fp) > D Then
    Begin
      Nz := (Fp[D + 1] >= '5');
      Fp := Copy(Fp, 1, D);
    End
    Else
    Begin
      Nz := False;
      While Length(Fp) < D Do Fp := Fp + '0';
    End;
    If Nz Then
    Begin
      Zz := IncDecStr(Ip + Fp);
      If D > 0 Then
      Begin
        Ip := Copy(Zz, 1, Length(Zz) - D); Fp := Copy(Zz, Length(Zz) - D + 1, D);
      End
      Else
      Begin
        Ip := Zz; Fp := '';
      End;
    End;
    S := Ip;
    If D > 0 Then S := S + '.' + Fp;
    Nz := False;
    For I := 1 To Length(Ip) Do If Ip[I] <> '0' Then Nz := True;
    For I := 1 To Length(Fp) Do If Fp[I] <> '0' Then Nz := True;
    If Neg And Nz Then S := '-' + S;
    While Length(S) < W Do S := ' ' + S;
  End
  Else
  Begin
    If Dg = '00000000000' Then S := '0.00000E+00'
    Else
    Begin
      Fp := Copy(Dg, 1, 6);
      If Dg[7] >= '5' Then
      Begin
        Fp := IncDecStr(Fp);
        If Length(Fp) > 6 Then
        Begin
          Fp := Copy(Fp, 1, 6);
          Inc(E);
        End;
      End;
      S := Fp[1] + '.' + Copy(Fp, 2, 5);
      If E < 0 Then S := S + 'E-' Else S := S + 'E+';
      If Abs(E) < 10 Then S := S + '0';
      S := S + IStr(Abs(E));
      If Neg Then S := '-' + S;
    End;
    While Length(S) < W Do S := ' ' + S;
  End;
  FmtReal := S;
End;

{ ---------------------------------------------------------- etat }

Function SlotOf(A4 : LongInt) : PPSlot;
Var I, Fr, Bp, Hs : LongInt; P : PPSlot;
Begin
  Fr := -1;
  For I := 0 To MaxPSlot - 1 Do
    If (PSlots[I] <> Nil) And PSlots[I]^.Used Then
    Begin
      If PSlots[I]^.A4 = A4 Then
      Begin
        SlotOf := PSlots[I];
        Exit;
      End;
    End
    Else If Fr < 0 Then Fr := I;
  SlotOf := Nil;
  If Fr < 0 Then Exit;
  If PSlots[Fr] = Nil Then PSlots[Fr] := BigMem(SizeOf(TPSlot));
  P := PSlots[Fr];
  FillChar(P^, SizeOf(TPSlot), 0);
  P^.Used := True;
  P^.A4 := A4;
  Bp := CurBp;
  P^.Bp := Bp;
  If Bp <> 0 Then Hs := SRL(Bp + 24) + SRL(Bp + 28) Else Hs := A4 + 65536;
  Hs := (Hs + 3) And Not 3;
  P^.TmpA := Hs;
  P^.SetA := Hs + 16 * 258 + 2;
  P^.FBufA := P^.SetA + 16 * 32;
  P^.HeapLo := (P^.FBufA + (MaxPFile + 1) * 256 + 3) And Not 3;
  P^.HeapPtr := P^.HeapLo;
  P^.ConPos := 1;
  P^.LinCol := 1; P^.FilCol := 1; P^.TxtCol := 1; P^.FilSty := 1; P^.DMode := 1;
  P^.Seed := NowMs;
  P^.IoCheckOn := True;
  P^.LinCol := 1; P^.FilCol := 1; P^.TxtCol := 1; P^.FilSty := 1; P^.DMode := 1;
  SWL(A4 - 32760, P^.HeapPtr + 512);
  SlotOf := P;
End;

Procedure PFlush(Var F : TPFile);
Begin
  If F.WLen > 0 Then
  Begin
    Dummy := VfsWrite(F.Fh, PBytes(@F.WBuf), 0, F.WLen);
    F.WLen := 0;
  End;
End;

Procedure PFileClose(H : LongInt);
Begin
  If (H < 1) Or (H > MaxPFile) Or Not PS^.F[H].Used Then Exit;
  PFlush(PS^.F[H]);
  VfsClose(PS^.F[H].Fh);
  PS^.F[H].Used := False;
End;

Procedure PasProcEnd(Bp : LongInt);
Var I, J : LongInt; Old : PPSlot;
Begin
  Old := PS;
  For I := 0 To MaxPSlot - 1 Do
    If (PSlots[I] <> Nil) And PSlots[I]^.Used And (PSlots[I]^.Bp = Bp) Then
    Begin
      PS := PSlots[I];
      For J := 1 To MaxPFile Do PFileClose(J);
      PSlots[I]^.Used := False;
    End;
  PS := Old;
End;

{ ---------------------------------------------------------- erreurs }

Function RtErrText(C : LongInt) : String;
Begin
  Case C Of
    1 : RtErrText := 'Erreur d''intervalle';
    2 : RtErrText := 'Division par z'#130'ro';
    3 : RtErrText := 'Erreur de pointeur';
    4 : RtErrText := 'D'#130'passement de cha'#140'ne';
    5 : RtErrText := 'D'#130'passement de pile';
    6 : RtErrText := 'Erreur de fichier';
    7 : RtErrText := 'M'#130'moire insuffisante';
    8 : RtErrText := 'Valeur d''entr'#130'e incorrecte';
    9 : RtErrText := 'D'#130'passement d''ensemble';
    10 : RtErrText := 'D'#130'passement de r'#130'el';
  Else
    RtErrText := 'Erreur d''ex'#130'cution ' + IStr(C);
  End;
End;

Var
  RtFailed : Boolean;

Function PasAlert(Txt : String; Def : LongInt) : LongInt; Forward;

Procedure RtFail(C : LongInt);
Var S : String;
Begin
  If RtFailed Then Exit;
  RtFailed := True;
  S := RtErrText(C) + ' (PC ' + HexN(SRL(R[15] + 2), 6) + ')';
  Log('Personal Pascal : ' + S);
  If (PS <> Nil) And PS^.GemOn Then
    Dummy := PasAlert('[3][Personal Pascal|' + S + '][ Fin ]', 1)
  Else
  Begin
    ConStr(#13#10 + S + #13#10 + 'Appuyez sur une touche.');
    Dummy := WaitKey;
  End;
  TermCurrent(-1, 0);
End;

Procedure IoFail(Pas, Tos : LongInt);
Begin
  If Tos <> 0 Then PS^.IoRes := Tos Else PS^.IoRes := Pas;
  If PS^.IoCheckOn Then RtFail(6);
End;

Function NewTmpStr : LongInt;
Begin
  PS^.TmpIdx := (PS^.TmpIdx + 1) And 15;
  NewTmpStr := PS^.TmpA + PS^.TmpIdx * 258;
End;

Function NewTmpSet : LongInt;
Var A, I : LongInt;
Begin
  PS^.SetIdx := (PS^.SetIdx + 1) And 15;
  A := PS^.SetA + PS^.SetIdx * 32;
  For I := 0 To 31 Do SWB(A + I, 0);
  NewTmpSet := A;
End;

{ ---------------------------------------------------------- texte }

Procedure PutCh(Ch : Char);
Var F : LongInt;
Begin
  F := PS^.OutSel;
  If F = 0 Then
  Begin
    If Ch = #10 Then ConEcho(13);
    ConEcho(Ord(Ch));
  End
  Else If (F <= MaxPFile) And PS^.F[F].Used And PS^.F[F].IsText Then
  Begin
    If Ch = #10 Then
    Begin
      PS^.F[F].WBuf[PS^.F[F].WLen] := 13;
      Inc(PS^.F[F].WLen);
      If PS^.F[F].WLen >= 512 Then PFlush(PS^.F[F]);
    End;
    PS^.F[F].WBuf[PS^.F[F].WLen] := Ord(Ch);
    Inc(PS^.F[F].WLen);
    If PS^.F[F].WLen >= 512 Then PFlush(PS^.F[F]);
  End;
End;

Procedure PutStrOut(Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do PutCh(S[I]);
End;

Procedure PadOut(Const S : String; W : LongInt);
Var I : LongInt;
Begin
  For I := Length(S) + 1 To W Do PutCh(' ');
  PutStrOut(S);
End;

Function FileOf(A : LongInt) : LongInt;
Var H : LongInt;
Begin
  If A = 0 Then FileOf := 0
  Else
  Begin
    H := SRL(A);
    If (H < 1) Or (H > MaxPFile) Then FileOf := -1
    Else If Not PS^.F[H].Used Then FileOf := -1
    Else FileOf := H;
  End;
End;

Procedure ConFetch;
Var S : String;
Begin
  S := ConReadLine(250);
  ConStr(#13#10);
  PS^.ConBuf := S + #13;
  PS^.ConPos := 1;
End;

Function FileByte(H : LongInt) : LongInt;
Begin
  If PS^.F[H].RPos >= PS^.F[H].RLen Then
  Begin
    PS^.F[H].RLen := VfsRead(PS^.F[H].Fh, PBytes(@PS^.F[H].RBuf), 0, 512);
    PS^.F[H].RPos := 0;
    If PS^.F[H].RLen <= 0 Then
    Begin
      PS^.F[H].RLen := 0;
      FileByte := -1;
      Exit;
    End;
  End;
  FileByte := PS^.F[H].RBuf[PS^.F[H].RPos];
  Inc(PS^.F[H].RPos);
End;

Function SrcPeek : LongInt;
Var H, C : LongInt;
Begin
  If PS^.InSel = 0 Then
  Begin
    If PS^.ConPos > Length(PS^.ConBuf) Then ConFetch;
    If Unwinding Then
    Begin
      SrcPeek := 13;
      Exit;
    End;
    SrcPeek := Ord(PS^.ConBuf[PS^.ConPos]);
    Exit;
  End;
  H := PS^.InSel;
  If (H < 1) Or (H > MaxPFile) Or Not PS^.F[H].Used Then
  Begin
    SrcPeek := -1;
    Exit;
  End;
  If PS^.F[H].Pk = -2 Then
  Begin
    If PS^.F[H].IsText Then
    Begin
      Repeat
        C := FileByte(H);
        If C < 0 Then Begin PS^.F[H].Pk := -1; Break; End;
        If C = 26 Then Begin PS^.F[H].Pk := -1; Break; End;
        If C = 10 Then Begin PS^.F[H].Pk := 13; Break; End;
        If C <> 13 Then Begin PS^.F[H].Pk := C; Break; End;
      Until False;
    End
    Else PS^.F[H].Pk := -1;
  End;
  SrcPeek := PS^.F[H].Pk;
End;

Procedure SrcSkip;
Begin
  If PS^.InSel = 0 Then
  Begin
    If PS^.ConPos <= Length(PS^.ConBuf) Then Inc(PS^.ConPos);
  End
  Else If (PS^.InSel >= 1) And (PS^.InSel <= MaxPFile) Then PS^.F[PS^.InSel].Pk := -2;
End;

Procedure RdSkipBlanks;
Var C : LongInt;
Begin
  Repeat
    C := SrcPeek;
    If (C >= 0) And (C <= 32) Then SrcSkip Else Break;
  Until Unwinding;
End;

Function RdNumberStr(IsReal : Boolean) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  RdSkipBlanks;
  C := SrcPeek;
  If (C = Ord('-')) Or (C = Ord('+')) Then
  Begin
    S := S + Chr(C);
    SrcSkip;
  End;
  Repeat
    C := SrcPeek;
    If (C >= Ord('0')) And (C <= Ord('9')) Then
    Begin
      S := S + Chr(C);
      SrcSkip;
    End
    Else If IsReal And ((C = Ord('.')) Or (C = Ord('E')) Or (C = Ord('e')) Or
      (((C = Ord('-')) Or (C = Ord('+'))) And (S <> '') And (UpCase(S[Length(S)]) = 'E'))) Then
    Begin
      S := S + Chr(C);
      SrcSkip;
    End
    Else Break;
  Until Unwinding Or (Length(S) > 60);
  RdNumberStr := S;
End;

Procedure StoreSized(A, V, Sz : LongInt);
Begin
  Case Sz Of
    1 : SWB(A, V And $FF);
    2 : SWW(A, V And $FFFF);
  Else
    SWL(A, V);
  End;
End;

{ ---------------------------------------------------------- fichiers }

Procedure FetchFile(H : LongInt);
Var N : LongInt;
Begin
  N := 0;
  If PS^.F[H].ESize > 256 Then
  Begin
    PS^.F[H].EofV := True;
    Exit;
  End;
  N := VfsRead(PS^.F[H].Fh, Ram, PS^.FBufA + H * 256, PS^.F[H].ESize);
  PS^.F[H].EofV := N < PS^.F[H].ESize;
End;

Procedure FileOpen(FA, NA, ESz, Mode : LongInt);
Var H, K : LongInt; Nm : String;
Begin
  K := FileOf(FA);
  If K > 0 Then PFileClose(K);
  H := 0;
  For K := 1 To MaxPFile Do If (H = 0) And Not PS^.F[K].Used Then H := K;
  PS^.IoRes := 0;
  If H = 0 Then
  Begin
    IoFail(0, ENHNDL);
    Exit;
  End;
  Nm := GetPS(NA);
  FillChar(PS^.F[H], SizeOf(TPFile), 0);
  PS^.F[H].IsText := (ESz = 0);
  PS^.F[H].ESize := ESz;
  PS^.F[H].Pk := -2;
  PS^.F[H].Name := Nm;
  PS^.F[H].Writing := Mode <> 0;
  If Mode = 0 Then K := VfsOpen(Nm, 0) Else K := VfsCreate(Nm, 0);
  If K < 0 Then
  Begin
    SWL(FA, 0);
    If Mode = 0 Then IoFail(0, EFILNF) Else IoFail(0, EACCDN);
    Exit;
  End;
  Fo[K].Owner := PS^.Bp;
  PS^.F[H].Fh := K;
  PS^.F[H].Used := True;
  PS^.F[H].EofV := True;
  SWL(FA, H);
  If (ESz <> 0) And (Mode = 0) Then FetchFile(H);
End;

Function CmdTail : String;
Begin
  If PS^.Bp <> 0 Then CmdTail := GetPS(PS^.Bp + 128) Else CmdTail := '';
End;

Function CmdArgCount : LongInt;
Var T : String; I, N : LongInt; InW : Boolean;
Begin
  T := CmdTail; N := 0; InW := False;
  For I := 1 To Length(T) Do
    If T[I] > ' ' Then
    Begin
      If Not InW Then
      Begin
        Inc(N);
        InW := True;
      End;
    End
    Else InW := False;
  CmdArgCount := N;
End;

Function CmdArg(K : LongInt) : String;
Var T, W : String; I, N : LongInt; InW : Boolean;
Begin
  T := CmdTail; N := 0; InW := False; W := ''; CmdArg := '';
  For I := 1 To Length(T) + 1 Do
  Begin
    If (I <= Length(T)) And (T[I] > ' ') Then
    Begin
      If Not InW Then
      Begin
        Inc(N);
        InW := True;
        W := '';
      End;
      If N = K Then W := W + T[I];
    End
    Else
    Begin
      If InW And (N = K) Then
      Begin
        CmdArg := W;
        Exit;
      End;
      InW := False;
    End;
  End;
End;

{ heure du ST en secondes depuis minuit, date (annee, mois, jour) }
Procedure StNow(Var Secs, Y, Mo, D : LongInt);
Var Tm, Dt : LongInt;
Begin
  HNow(Tm, Dt);
  Secs := HSecs;
  Y := (Dt Shr 9) + 1980; Mo := (Dt Shr 5) And 15; D := Dt And 31;
  If DateOvOn And (Dt = DateOvHost) Then Begin Y := DateOvY; Mo := DateOvM; D := DateOvD; End;
  Secs := Secs + ClockAdj;
  While Secs < 0 Do Secs := Secs + 86400;
  Secs := Secs Mod 86400;
End;

Const
  VT_SEQ = 'KE  MLpqABCDHIJef';

Function PasGemService(Sv : LongInt) : Boolean; Forward;
Procedure PasIde; Forward;
Procedure GsLine(X1, Y1, X2, Y2 : LongInt); Forward;
Procedure GsRect(X, Y, W, H : LongInt; Fill : Boolean); Forward;
Procedure GsOval(X, Y, W, H, A1, A2 : LongInt; Fill : Boolean); Forward;
Procedure GsText(X, Y : LongInt; S : String); Forward;
Procedure GsClear; Forward;
Procedure GsResave; Forward;

Function Cmp3(V : LongInt) : LongInt;
Begin
  If V < 0 Then Cmp3 := -1 Else If V > 0 Then Cmp3 := 1 Else Cmp3 := 0;
End;

Function SafeExp(X : Double) : Double;
Begin
  If X > 88.0 Then
  Begin
    RtFail(10);
    SafeExp := 0;
  End
  Else If X < -88.0 Then SafeExp := 0
  Else SafeExp := Exp(X);
End;

Procedure PasService;
Var Sv, A, B, C, D, E, F, G, I, Fr : LongInt; X, Y : Double; S, S2 : String; M : Int64;
    Secs, Yy, Mm, Dd, Tm, Dt : LongInt; Sr : LongInt;
    OldArg, OldSv : LongInt; OldPs : PPSlot;
Begin
  { un accessoire peut s'executer pendant ce service (attente d'un
    evenement du GEM) et rappeler PasService : l'etat global (pile des
    arguments, service, programme courant) est rendu a la sortie, sinon
    l'appelant repartirait avec la pile de l'accessoire }
  OldArg := RtArg; OldSv := RtSv; OldPs := PS;
  RtArg := TrapArgs;
  Sv := R[0] And $FFFF;
  RtSv := Sv;
  RtFailed := False;
  PS := SlotOf(R[12]);
  If PS = Nil Then
  Begin
    Log('Personal Pascal : trop de programmes');
    TermCurrent(-1, 0);
    RtArg := OldArg; RtSv := OldSv; PS := OldPs;
    Exit;
  End;
  Case Sv Of
    S_MULL : Begin B := RtPop; A := RtPop; M := Int64(A) * Int64(B); R[0] := LongInt(M And $FFFFFFFF); End;
    S_DIVL : Begin B := RtPop; A := RtPop; If B = 0 Then RtFail(2) Else R[0] := A Div B; End;
    S_MODL : Begin B := RtPop; A := RtPop; If B = 0 Then RtFail(2) Else R[0] := A Mod B; End;
    S_ERR : Begin A := RtPop; RtFail(A); End;
    S_HALT : Begin A := RtPop; TermCurrent(A, 0); End;
    S_RADD : Begin Y := PopR; X := PopR; RetR(X + Y); End;
    S_RSUB : Begin Y := PopR; X := PopR; RetR(X - Y); End;
    S_RMUL : Begin Y := PopR; X := PopR; RetR(X * Y); End;
    S_RDIV : Begin Y := PopR; X := PopR; If Y = 0 Then Begin RtFail(2); RetR(0); End Else RetR(X / Y); End;
    S_RNEG : Begin X := PopR; RetR(-X); End;
    S_RCMP : Begin Y := PopR; X := PopR; If X < Y Then R[0] := -1 Else If X > Y Then R[0] := 1 Else R[0] := 0; End;
    S_ITOR : Begin A := RtPop; RetR(A); End;
    S_RTRUNC : Begin
                 X := PopR;
                 If Abs(X) > 2147483647.0 Then Begin RtFail(1); R[0] := 0; End Else R[0] := Trunc(X);
               End;
    S_RROUND : Begin
                 X := PopR;
                 If Abs(X) > 2147483647.0 Then Begin RtFail(1); R[0] := 0; End
                 Else If X >= 0 Then R[0] := Trunc(X + 0.5) Else R[0] := -Trunc(-X + 0.5);
               End;
    S_RABS : Begin X := PopR; RetR(Abs(X)); End;
    S_RSQR : Begin X := PopR; RetR(X * X); End;
    S_RSQRT : Begin X := PopR; If X < 0 Then Begin RtFail(1); RetR(0); End Else RetR(Sqrt(X)); End;
    S_RSIN : Begin X := PopR; RetR(Sin(X)); End;
    S_RCOS : Begin X := PopR; RetR(Cos(X)); End;
    S_RATAN : Begin X := PopR; RetR(ArcTan(X)); End;
    S_RLN : Begin X := PopR; If X <= 0 Then Begin RtFail(1); RetR(0); End Else RetR(Ln(X)); End;
    S_REXP : Begin X := PopR; RetR(SafeExp(X)); End;
    S_RPWR : Begin
               Y := PopR; X := PopR;
               If X <= 0 Then Begin RtFail(1); RetR(0); End Else RetR(SafeExp(Y * Ln(X)));
             End;
    S_SCAT : Begin
               B := RtPop; A := RtPop;
               S := GetPS(A); S2 := GetPS(B);
               If Length(S) + Length(S2) > 255 Then S2 := Copy(S2, 1, 255 - Length(S));
               C := NewTmpStr; PutPS(C, S + S2, 255); R[0] := C;
             End;
    S_SCMP : Begin
               B := RtPop; A := RtPop;
               S := GetPS(A); S2 := GetPS(B);
               If S < S2 Then R[0] := -1 Else If S > S2 Then R[0] := 1 Else R[0] := 0;
             End;
    S_SASG : Begin
               C := RtPop; B := RtPop; A := RtPop;
               S := GetPS(B);
               If Length(S) > C Then S := Copy(S, 1, C);
               PutPS(A, S, 255);
             End;
    S_C2S : Begin A := RtPop; C := NewTmpStr; SWB(C, 1); SWB(C + 1, A And $FF); R[0] := C; End;
    S_SPOS : Begin B := RtPop; A := RtPop; R[0] := Pos(GetPS(A), GetPS(B)); End;
    S_SCOPY : Begin
                C := RtPop; B := RtPop; A := RtPop;
                S := GetPS(A);
                If (B < 1) Or (C < 0) Then Begin RtFail(1); S := ''; End Else S := Copy(S, B, C);
                D := NewTmpStr; PutPS(D, S, 255); R[0] := D;
              End;
    S_SDEL : Begin
               C := RtPop; B := RtPop; A := RtPop;
               S := GetPS(A); Delete(S, B, C); PutPS(A, S, 255);
             End;
    S_SINS : Begin
               D := RtPop; C := RtPop; B := RtPop; A := RtPop;
               S := GetPS(B); S2 := GetPS(A);
               If Length(S) + Length(S2) > 255 Then S2 := Copy(S2, 1, 255 - Length(S));
               Insert(S2, S, C);
               If Length(S) > D Then S := Copy(S, 1, D);
               PutPS(B, S, 255);
             End;
    S_SUPPER : Begin
                 A := RtPop; S := GetPS(A);
                 For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
                 C := NewTmpStr; PutPS(C, S, 255); R[0] := C;
               End;
    S_SETNEW : R[0] := NewTmpSet;
    S_SETADD : Begin
                 B := RtPop; A := RtPop;
                 If (B < 0) Or (B > 255) Then RtFail(9) Else SWB(A + (B Shr 3), SRB(A + (B Shr 3)) Or (1 Shl (B And 7)));
                 R[0] := A;
               End;
    S_SETRNG : Begin
                 C := RtPop; B := RtPop; A := RtPop;
                 If (B < 0) Or (C > 255) Then RtFail(9)
                 Else For I := B To C Do SWB(A + (I Shr 3), SRB(A + (I Shr 3)) Or (1 Shl (I And 7)));
                 R[0] := A;
               End;
    S_SETUNI, S_SETDIF, S_SETINT :
               Begin
                 B := RtPop; A := RtPop; C := NewTmpSet;
                 For I := 0 To 31 Do
                   Case Sv Of
                     S_SETUNI : SWB(C + I, SRB(A + I) Or SRB(B + I));
                     S_SETDIF : SWB(C + I, SRB(A + I) And Not SRB(B + I));
                   Else
                     SWB(C + I, SRB(A + I) And SRB(B + I));
                   End;
                 R[0] := C;
               End;
    S_SETEQ : Begin
                B := RtPop; A := RtPop; R[0] := 1;
                For I := 0 To 31 Do If SRB(A + I) <> SRB(B + I) Then R[0] := 0;
              End;
    S_SETSUB : Begin
                 B := RtPop; A := RtPop; R[0] := 1;
                 For I := 0 To 31 Do If (SRB(A + I) And Not SRB(B + I)) <> 0 Then R[0] := 0;
               End;
    S_SETIN : Begin
                B := RtPop; A := RtPop;
                If (A < 0) Or (A > 255) Then R[0] := 0
                Else If (SRB(B + (A Shr 3)) And (1 Shl (A And 7))) <> 0 Then R[0] := 1 Else R[0] := 0;
              End;
    S_NEW : Begin
              A := RtPop; A := (A + 3) And Not 3;
              If (A < 0) Or (PS^.HeapPtr + A + 1024 > RtArg) Then
              Begin
                RtFail(7);
                R[0] := 0;
              End
              Else
              Begin
                R[0] := PS^.HeapPtr;
                For I := 0 To A - 1 Do SWB(PS^.HeapPtr + I, 0);
                PS^.HeapPtr := PS^.HeapPtr + A;
                SWL(PS^.A4 - 32760, PS^.HeapPtr + 512);
              End;
            End;
    S_MARK : R[0] := PS^.HeapPtr;
    S_RELEASE : Begin
                  A := RtPop;
                  If (A >= PS^.HeapLo) And (A <= PS^.HeapPtr) Then
                  Begin
                    PS^.HeapPtr := A;
                    SWL(PS^.A4 - 32760, PS^.HeapPtr + 512);
                  End;
                End;
    S_RANDOM : Begin
                 A := RtPop;
                 PS^.Seed := PS^.Seed * 1103515245 + 12345;
                 If A <= 0 Then R[0] := 0 Else R[0] := ((PS^.Seed Shr 8) And $7FFFFF) Mod A;
               End;
    S_TICKS : R[0] := SRL($4BA) Div 2;
    S_SELOUT : Begin A := RtPop; F := FileOf(A); If F < 0 Then Begin RtFail(6); F := 0; End; PS^.OutSel := F; End;
    S_WRI : Begin B := RtPop; A := RtPop; Str(A, S); PadOut(S, B); End;
    S_WRC : Begin B := RtPop; A := RtPop; PadOut(Chr(A And $FF), B); End;
    S_WRB : Begin
              B := RtPop; A := RtPop;
              If A <> 0 Then S := 'TRUE' Else S := 'FALSE';
              If (B > 0) And (Length(S) > B) Then S := Copy(S, 1, B);
              PadOut(S, B);
            End;
    S_WRS : Begin
              B := RtPop; A := RtPop; S := GetPS(A);
              If (B > 0) And (Length(S) > B) Then S := Copy(S, 1, B);
              PadOut(S, B);
            End;
    S_WRR : Begin C := RtPop; B := RtPop; X := PopR; PadOut(FmtReal(X, B, C), 0); End;
    S_WRLN : PutCh(#10);
    S_SELIN : Begin A := RtPop; F := FileOf(A); If F < 0 Then Begin RtFail(6); F := 0; End; PS^.InSel := F; End;
    S_RDI : Begin
              B := RtPop; A := RtPop;
              S := RdNumberStr(False);
              Val(S, D, I);
              If (I <> 0) Or (S = '') Then
              Begin
                PS^.IoRes := 7;
                If PS^.IoCheckOn Then RtFail(8);
                D := 0;
              End
              Else PS^.IoRes := 0;
              StoreSized(A, D, B);
            End;
    S_RDC : Begin
              A := RtPop;
              I := SrcPeek;
              If I < 0 Then SWB(A, 32)
              Else If I = 13 Then
              Begin
                SWB(A, 32);
                SrcSkip;
              End
              Else
              Begin
                SWB(A, I);
                SrcSkip;
              End;
            End;
    S_RDS : Begin
              B := RtPop; A := RtPop;
              S := '';
              Repeat
                I := SrcPeek;
                If (I < 0) Or (I = 13) Then Break;
                If Length(S) < B Then S := S + Chr(I);
                SrcSkip;
              Until Unwinding;
              PutPS(A, S, 255);
            End;
    S_RDR : Begin
              A := RtPop;
              S := RdNumberStr(True);
              Val(S, X, I);
              If (I <> 0) Or (S = '') Then
              Begin
                PS^.IoRes := 10;
                If PS^.IoCheckOn Then RtFail(8);
                X := 0;
              End
              Else PS^.IoRes := 0;
              WriteRealMem(A, X);
            End;
    S_RDLN : Begin
               If PS^.InSel = 0 Then
               Begin
                 If PS^.ConPos > Length(PS^.ConBuf) Then ConFetch
                 Else PS^.ConPos := Length(PS^.ConBuf) + 1;
               End
               Else
                 Repeat
                   I := SrcPeek;
                   If I < 0 Then Break;
                   SrcSkip;
                   If I = 13 Then Break;
                 Until False;
             End;
    S_EOF : Begin
              A := RtPop; F := FileOf(A);
              If F <= 0 Then R[0] := 0
              Else If PS^.F[F].IsText Then
              Begin
                I := PS^.InSel; PS^.InSel := F;
                If SrcPeek = -1 Then R[0] := 1 Else R[0] := 0;
                PS^.InSel := I;
              End
              Else If PS^.F[F].Writing Or PS^.F[F].EofV Then R[0] := 1 Else R[0] := 0;
            End;
    S_EOLN : Begin
               A := RtPop; F := FileOf(A);
               If F < 0 Then F := 0;
               I := PS^.InSel; PS^.InSel := F;
               C := SrcPeek;
               PS^.InSel := I;
               If (C = 13) Or (C < 0) Then R[0] := 1 Else R[0] := 0;
             End;
    S_FRESET : Begin
                 PS^.IoRes := 0;
                 D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                 FileOpen(A, B, C, D);
               End;
    S_FCLOSE : Begin
                 PS^.IoRes := 0; A := RtPop; F := FileOf(A);
                 If F > 0 Then
                 Begin
                   PFileClose(F);
                   SWL(A, 0);
                 End;
               End;
    S_FREAD : Begin
                C := RtPop; B := RtPop; A := RtPop; F := FileOf(A); PS^.IoRes := 0;
                If F <= 0 Then IoFail(2, 0)
                Else If PS^.F[F].EofV Then IoFail(1, 0)
                Else
                Begin
                  If C > 256 Then C := 256;
                  For I := 0 To C - 1 Do SWB(B + I, SRB(PS^.FBufA + F * 256 + I));
                  FetchFile(F);
                End;
              End;
    S_FWRITE : Begin
                 C := RtPop; B := RtPop; A := RtPop; F := FileOf(A); PS^.IoRes := 0;
                 If F <= 0 Then IoFail(3, 0)
                 Else If VfsWrite(PS^.F[F].Fh, Ram, B, C) < C Then IoFail(0, -12);
               End;
    S_FSEEK : Begin
                B := RtPop; A := RtPop; F := FileOf(A); PS^.IoRes := 0;
                If F <= 0 Then IoFail(6, 0)
                Else If B < 0 Then IoFail(5, 0)
                Else If VfsSeek(PS^.F[F].Fh, B * PS^.F[F].ESize, 0) < 0 Then IoFail(0, -6)
                Else If Not PS^.F[F].Writing Then FetchFile(F);
              End;
    S_FBUF : Begin
               A := RtPop; F := FileOf(A);
               If F <= 0 Then Begin RtFail(6); R[0] := PS^.FBufA; End Else R[0] := PS^.FBufA + F * 256;
             End;
    S_GET : Begin A := RtPop; F := FileOf(A); PS^.IoRes := 0; If F <= 0 Then IoFail(2, 0) Else FetchFile(F); End;
    S_PUT : Begin
              A := RtPop; F := FileOf(A); PS^.IoRes := 0;
              If F <= 0 Then IoFail(3, 0)
              Else If VfsWrite(PS^.F[F].Fh, Ram, PS^.FBufA + F * 256, PS^.F[F].ESize) < PS^.F[F].ESize Then IoFail(0, -12);
            End;
    S_WRIH : Begin
               B := RtPop; A := RtPop;
               S := HexL(A);
               While (Length(S) > 1) And (S[1] = '0') Do Delete(S, 1, 1);
               While Length(S) < B Do S := '0' + S;
               PutStrOut(S);
             End;
    S_FPAGE : Begin
                A := RtPop; F := FileOf(A); If F < 0 Then F := 0;
                I := PS^.OutSel; PS^.OutSel := F; PutCh(#12); PS^.OutSel := I;
              End;
    S_FERASE : Begin
                 A := RtPop;
                 Dummy := VfsDelete(GetPS(A));
               End;
    S_PEEKB : Begin A := RtPop; R[0] := SRB(A); End;
    S_PEEKW : Begin A := RtPop; R[0] := SRWs(A); End;
    S_PEEKL : Begin A := RtPop; R[0] := SRL(A); End;
    S_POKEB : Begin B := RtPop; A := RtPop; If A >= $400 Then SWB(A, B And $FF); End;
    S_POKEW : Begin B := RtPop; A := RtPop; If A >= $400 Then SWW(A, B And $FFFF); End;
    S_POKEL : Begin B := RtPop; A := RtPop; If A >= $400 Then SWL(A, B); End;
    S_MOVEB, S_MOVEW, S_MOVEL :
              Begin
                C := RtPop; B := RtPop; A := RtPop;
                If Sv = S_MOVEW Then C := C * 2 Else If Sv = S_MOVEL Then C := C * 4;
                If (A >= 0) And (B >= $800) And (C > 0) And (A + C <= RamSize) And (B + C <= RamSize) Then
                  Move(Ram^[A], Ram^[B], C);
              End;
    S_INITGEM : Begin
                  PS^.GemOn := True;
                  If Not PasGemService(Sv) Then R[0] := 1;
                End;
    S_EXITGEM : Begin
                  If Not PasGemService(Sv) Then ;
                  PS^.GemOn := False;
                End;
    S_LINE : Begin
               D := RtPop; C := RtPop; B := RtPop; A := RtPop;
               GsLine(A, B, C, D); PS^.PenX := C; PS^.PenY := D;
             End;
    S_MOVETO : Begin PS^.PenY := RtPop; PS^.PenX := RtPop; End;
    S_LINETO : Begin
                 B := RtPop; A := RtPop;
                 GsLine(PS^.PenX, PS^.PenY, A, B); PS^.PenX := A; PS^.PenY := B;
               End;
    S_PLOT : Begin B := RtPop; A := RtPop; GsLine(A, B, A, B); PS^.PenX := A; PS^.PenY := B; End;
    S_PRECT, S_PRRECT : Begin D := RtPop; C := RtPop; B := RtPop; A := RtPop; GsRect(A, B, C, D, True); End;
    S_FRECT, S_FRRECT : Begin D := RtPop; C := RtPop; B := RtPop; A := RtPop; GsRect(A, B, C, D, False); End;
    S_DRAWSTR : Begin C := RtPop; B := RtPop; A := RtPop; GsText(A, B, GetPS(C)); End;
    S_LINECOL : PS^.LinCol := RtPop;
    S_PAINTCOL : PS^.FilCol := RtPop;
    S_TEXTCOL : PS^.TxtCol := RtPop;
    S_POVAL : Begin D := RtPop; C := RtPop; B := RtPop; A := RtPop; GsOval(A, B, C, D, 0, 3600, True); End;
    S_FOVAL : Begin D := RtPop; C := RtPop; B := RtPop; A := RtPop; GsOval(A, B, C, D, 0, 3600, False); End;
    S_PARC : Begin
               F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
               GsOval(A, B, C, D, E, F, True);
             End;
    S_FARC : Begin
               F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
               GsOval(A, B, C, D, E, F, False);
             End;
    S_PSTYLE : PS^.FilSty := RtPop;
    S_PAINTOUT : A := RtPop;
    S_SHOWM, S_HIDEM : ;
    S_DMODE : PS^.DMode := RtPop;
    S_LSTYLE : A := RtPop;
    S_SETCOLOR : Begin
                   D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                   If (A >= 0) And (A < 16) Then
                   Begin
                     Pal[A] := ((MinL(7, B Div 143) Shl 8) Or (MinL(7, C Div 143) Shl 4) Or MinL(7, D Div 143));
                     PalDirty := True;
                   End;
                 End;
    S_SETCLIP : Begin
                  D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  PS^.ClX := A; PS^.ClY := B; PS^.ClW := C; PS^.ClH := D; PS^.ClipOn := (C > 0) And (D > 0);
                End;
    S_SETMOUSE, S_NOP1 : A := RtPop;
    S_NOEXT : Begin
                A := RtPop;
                ConStr(#13#10'Routine de biblioth'#138'que absente : ' + GetPS(A) + #13#10);
                RtFail(100);
              End;
    S_INSUPER : If (SRW(R[15]) And $2000) <> 0 Then R[0] := 1 Else R[0] := 0;
    S_SYSFONT : Begin
                  D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  SWW(A, 8); SWW(B, CellH); SWW(C, 8); SWW(D, CellH);
                End;
    S_TEXTHT : PS^.TxtHt := RtPop;
    S_TEXTSTY : A := RtPop;
    S_CLRSCR : GsClear;
    S_GETKEY : R[0] := WaitKey;
    S_KEYPRESS : If KbdAvail Then R[0] := 1 Else R[0] := 0;
    S_DELAY : Begin
                A := RtPop;
                Fr := SRL($4BA) + (A + 4) Div 5;
                While SRL($4BA) < Fr Do
                Begin
                  HostIdle(10);
                  If Unwinding Then Break;
                End;
              End;
    S_GETMOUSE : Begin
                   A := RtPop;
                   SWW(A, GemMx); SWW(A + 2, GemMy); SWW(A + 4, GemMb And 3);
                 End;
    S_PACK : Begin
               F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop; G := RtPop;
               M := C - (A - B);
               If (A < B) Or (M < 0) Or (M > E) Then RtFail(1)
               Else If M > 0 Then Move(Ram^[G + (A - B) * F], Ram^[D], M * F);
             End;
    S_UNPACK : Begin
                 F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop; G := RtPop;
                 M := (C - D) + A;
                 If (C < D) Or (M > E) Then RtFail(1)
                 Else If A > 0 Then Move(Ram^[G], Ram^[B + (C - D) * F], A * F);
               End;
    S_PWRTEN : Begin
                 A := RtPop;
                 If (A < 0) Or (A > 38) Then Begin RtFail(1); X := 1; End
                 Else Begin X := 1; For I := 1 To A Do X := X * 10; End;
                 RetR(X);
               End;
    S_FRENAME : Begin
                  B := RtPop; A := RtPop;
                  PS^.IoRes := 0;
                  C := FileOf(A); D := FileOf(B);
                  If (C <= 0) Or (D <= 0) Then IoFail(2, 0)
                  Else
                  Begin
                    S := PS^.F[C].Name; S2 := PS^.F[D].Name;
                    PFileClose(C); PFileClose(D); SWL(A, 0); SWL(B, 0);
                    Dummy := VfsDelete(S2);
                    If VfsRename(S, S2) <> 0 Then IoFail(0, EACCDN);
                  End;
                End;
    S_FERASEF : Begin
                  A := RtPop;
                  PS^.IoRes := 0;
                  C := FileOf(A);
                  If C <= 0 Then IoFail(2, 0)
                  Else
                  Begin
                    S := PS^.F[C].Name;
                    PFileClose(C); SWL(A, 0);
                    If VfsDelete(S) <> 0 Then IoFail(0, EFILNF);
                  End;
                End;
    S_CHAIN : Begin
                A := RtPop;
                S := Trim(GetPS(A));
                I := Pos(' ', S);
                If I > 0 Then Begin S2 := Copy(S, I + 1, 120); S := Copy(S, 1, I - 1); End Else S2 := '';
                SPutZ(M_ENV + 300, '');
                SWB(M_ENV + 300, Length(S2));
                For I := 1 To Length(S2) Do SWB(M_ENV + 300 + I, Ord(S2[I]));
                SWB(M_ENV + 301 + Length(S2), 0);
                ChainName := S;
                TermCurrent(0, 0);
              End;
    S_BASEPAGE : Begin A := RtPop; SWL(A, PS^.Bp); End;
    S_OPTION : Begin
                 A := RtPop; S := UpStr(GetPS(A)); R[0] := 0;
                 For I := 1 To CmdArgCount Do If UpStr(CmdArg(I)) = S Then R[0] := 1;
               End;
    S_CMDARGS : R[0] := CmdArgCount;
    S_CMDGETARG : Begin
                    B := RtPop; A := RtPop;
                    If (A < 1) Or (A > CmdArgCount) Then SWB(B, 0) Else PutPS(B, CmdArg(A), 255);
                  End;
    S_FILENAME : Begin A := RtPop; If ValidName83(PathName(UpStr(GetPS(A)))) Then R[0] := 1 Else R[0] := 0; End;
    S_HANDLE : Begin
                 A := RtPop; F := FileOf(A); R[0] := 0;
                 If F <= 0 Then IoFail(2, 0)
                 Else
                 Begin
                   PFlush(PS^.F[F]);
                   R[0] := PS^.F[F].Fh + 6;
                 End;
               End;
    S_IDENT : Begin A := RtPop; R[0] := A; End;
    S_CARRASG : Begin
                  C := RtPop; B := RtPop; A := RtPop;
                  S := GetPS(B);
                  For I := 1 To C Do If I <= Length(S) Then SWB(A + I - 1, Ord(S[I])) Else SWB(A + I - 1, 32);
                End;
    S_ARR2S : Begin
                B := RtPop; A := RtPop;
                S := '';
                If B > 255 Then B := 255;
                For I := 1 To B Do S := S + Chr(SRB(A + I - 1));
                C := NewTmpStr; PutPS(C, S, 255); R[0] := C;
              End;
    S_GETDATE : Begin
                  C := RtPop; B := RtPop; A := RtPop;
                  StNow(Secs, Yy, Mm, Dd);
                  SWW(A, Mm); SWW(B, Dd); SWW(C, Yy);
                End;
    S_GETTIME : Begin
                  C := RtPop; B := RtPop; A := RtPop;
                  StNow(Secs, Yy, Mm, Dd);
                  SWW(A, Secs Div 3600); SWW(B, (Secs Div 60) Mod 60); SWW(C, Secs Mod 60);
                End;
    S_SETDATE : Begin
                  C := RtPop; B := RtPop; A := RtPop;
                  If (A < 1) Or (A > 12) Or (B < 1) Or (B > 31) Or (C < 1980) Or (C > 2107) Then IoFail(0, -32)
                  Else
                  Begin
                    HNow(Tm, Dt);
                    DateOvOn := True; DateOvHost := Dt;
                    DateOvM := A; DateOvD := B; DateOvY := C;
                  End;
                End;
    S_SETTIME : Begin
                  C := RtPop; B := RtPop; A := RtPop;
                  If (A < 0) Or (A > 23) Or (B < 0) Or (B > 59) Or (C < 0) Or (C > 59) Then IoFail(0, -32)
                  Else
                  Begin
                    StNow(Secs, Yy, Mm, Dd);
                    ClockAdj := ClockAdj + (A * 3600 + B * 60 + C) - Secs;
                  End;
                End;
    S_CLOCK : Begin StNow(Secs, Yy, Mm, Dd); R[0] := Secs; End;
    S_C2P : Begin
              B := RtPop; A := RtPop; S := '';
              While (Length(S) < 255) And (SRB(A + Length(S)) <> 0) Do S := S + Chr(SRB(A + Length(S)));
              PutPS(B, S, 255);
            End;
    S_P2C : Begin
              B := RtPop; A := RtPop; S := GetPS(A);
              For I := 1 To Length(S) Do SWB(B + I - 1, Ord(S[I]));
              SWB(B + Length(S), 0);
            End;
    S_SAVESCR : Begin
                  A := RtPop;
                  SWW(A, ShiftRes);
                  For I := 0 To 15 Do SWW(A + 2 + I * 2, Pal[I]);
                  Move(Ram^[LogBase], Ram^[A + 34], 32000);
                End;
    S_RESTSCR : Begin
                  A := RtPop;
                  Move(Ram^[A + 34], Ram^[LogBase], 32000);
                End;
    S_READSCR, S_WRITESCR :
                Begin
                  B := RtPop; A := RtPop;
                  R[0] := 0;
                  If Sv = S_READSCR Then F := VfsOpen(GetPS(A), 0) Else F := VfsCreate(GetPS(A), 0);
                  If F < 0 Then R[0] := F
                  Else
                  Begin
                    If Sv = S_READSCR Then C := VfsRead(F, Ram, B, 32034) Else C := VfsWrite(F, Ram, B, 32034);
                    If C < 32034 Then R[0] := -11;
                    VfsClose(F);
                  End;
                  PS^.IoRes := R[0];
                  If (R[0] <> 0) And PS^.IoCheckOn Then RtFail(6);
                End;
    S_IOSTATE : If PS^.IoCheckOn Then R[0] := 1 Else R[0] := 0;
    S_IORESULT : R[0] := PS^.IoRes;
    S_IOCHECK : Begin A := RtPop; PS^.IoCheckOn := (A <> 0); End;
    S_GOTOXY : Begin
                 B := RtPop; A := RtPop;
                 ConOut(27); ConOut(Ord('Y')); ConOut((32 + B) And $FF); ConOut((32 + A) And $FF);
               End;
    S_TCOLOR, S_TBACK : Begin
                          A := RtPop;
                          ConOut(27);
                          If Sv = S_TCOLOR Then ConOut(Ord('b')) Else ConOut(Ord('c'));
                          ConOut((32 + A) And $FF);
                        End;
    S_VT0..S_VT0 + 16 : Begin
                          I := Sv - S_VT0;
                          If VT_SEQ[I + 1] <> ' ' Then
                          Begin
                            ConOut(27);
                            ConOut(Ord(VT_SEQ[I + 1]));
                          End;
                        End;
    S_IDE : PasIde;
  Else
    If Not PasGemService(Sv) Then RtFail(100 + Sv);
  End;
  { les arguments sont depiles : la pile de l'appelant remonte }
  Sr := SRW(R[15]);
  If (Sr And $2000) <> 0 Then
  Begin
    A := R[15];
    For I := 5 DownTo 0 Do SWB(RtArg - 6 + I, SRB(A + I));
    R[15] := RtArg - 6;
  End
  Else SetUSP(RtArg);
  { Get_Event d'un accessoire suspendu : contexte pris apres le depilement }
  GsResave;
  RtArg := OldArg; RtSv := OldSv; PS := OldPs;
End;

{ ==================================================================== }
{ VDI : dessin dans la memoire de l'ecran du ST (plans entrelaces)      }
{ ==================================================================== }
{ Toutes les primitives ecrivent dans l'ecran logique (_v_bas_ad) ou dans
  une forme memoire (MFDB) ; les couleurs du VDI sont converties en
  valeurs de points par la table habituelle du ST (le noir, couleur 1,
  est le dernier registre de la palette). Les motifs de remplissage, les
  formes de la souris et la police sont dessines pour ATARIST. }

Const
  MaxVwk = 16;
  MaxPts = 512;
  Vdi2Pix16 : Array[0..15] Of LongInt = (0, 15, 1, 2, 4, 6, 3, 5, 7, 8, 9, 10, 12, 14, 11, 13);
  Vdi2Pix4 : Array[0..3] Of LongInt = (0, 3, 1, 2);
  LineStyles : Array[1..6] Of LongInt = ($FFFF, $FFF0, $C0C0, $FF18, $FF00, $F191);

  { motifs 16 x 16 (1 a 24) : une ligne de 16 bits par rangee, 8 rangees repetees }
  PatTab : Array[0..23, 0..7] Of LongInt = (
    ($0000, $0000, $0000, $0000, $0101, $0000, $0000, $0000),
    ($0000, $1010, $0000, $0101, $0000, $1010, $0000, $0101),
    ($8888, $0000, $2222, $0000, $8888, $0000, $2222, $0000),
    ($AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555),
    ($7777, $FFFF, $DDDD, $FFFF, $7777, $FFFF, $DDDD, $FFFF),
    ($FFFF, $EFEF, $FFFF, $FEFE, $FFFF, $EFEF, $FFFF, $FEFE),
    ($FFFF, $FFFF, $FFFF, $FEFE, $FFFF, $FFFF, $FFFF, $FFFF),
    ($FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF, $FFFF),
    ($FFFF, $8080, $8080, $8080, $FFFF, $0808, $0808, $0808),
    ($8181, $4242, $2424, $1818, $1818, $2424, $4242, $8181),
    ($0000, $2222, $5555, $8888, $0000, $2222, $5555, $8888),
    ($0000, $0000, $1818, $3C3C, $3C3C, $1818, $0000, $0000),
    ($F0F0, $F0F0, $F0F0, $F0F0, $0F0F, $0F0F, $0F0F, $0F0F),
    ($C3C3, $6666, $3C3C, $1818, $C3C3, $6666, $3C3C, $1818),
    ($1010, $2828, $4444, $8282, $0101, $8282, $4444, $2828),
    ($FFFF, $0000, $FFFF, $0000, $FFFF, $0000, $FFFF, $0000),
    ($CCCC, $CCCC, $CCCC, $CCCC, $CCCC, $CCCC, $CCCC, $CCCC),
    ($8080, $C0C0, $E0E0, $F0F0, $F8F8, $FCFC, $FEFE, $FFFF),
    ($E7E7, $C3C3, $8181, $0000, $0000, $8181, $C3C3, $E7E7),
    ($FFFF, $8181, $BDBD, $A5A5, $A5A5, $BDBD, $8181, $FFFF),
    ($1111, $2222, $4444, $8888, $1111, $2222, $4444, $8888),
    ($6666, $9999, $9999, $6666, $6666, $9999, $9999, $6666),
    ($0000, $7E7E, $4242, $4242, $4242, $4242, $7E7E, $0000),
    ($AAAA, $0000, $AAAA, $0000, $AAAA, $0000, $AAAA, $0000));
  HatchTab : Array[0..11, 0..7] Of LongInt = (
    ($0101, $0202, $0404, $0808, $1010, $2020, $4040, $8080),
    ($0303, $0606, $0C0C, $1818, $3030, $6060, $C0C0, $8181),
    ($8080, $4040, $2020, $1010, $0808, $0404, $0202, $0101),
    ($C0C0, $6060, $3030, $1818, $0C0C, $0606, $0303, $8181),
    ($FFFF, $0000, $0000, $0000, $FFFF, $0000, $0000, $0000),
    ($8888, $8888, $8888, $8888, $8888, $8888, $8888, $8888),
    ($FFFF, $8080, $8080, $8080, $FFFF, $8080, $8080, $8080),
    ($8181, $4242, $2424, $1818, $1818, $2424, $4242, $8181),
    ($FFFF, $0000, $FFFF, $0000, $0000, $0000, $0000, $0000),
    ($AAAA, $0000, $0000, $0000, $AAAA, $0000, $0000, $0000),
    ($FFFF, $8888, $8888, $8888, $FFFF, $8888, $8888, $8888),
    ($1111, $AAAA, $4444, $AAAA, $1111, $0000, $0000, $0000));

  { formes de la souris : 16 mots de masque puis 16 mots de dessin }
  MsArrow : Array[0..31] Of LongInt = (
    $C000, $E000, $F000, $F800, $FC00, $FE00, $FF00, $FF80, $FFC0, $FE00, $EF00, $CF00, $0780, $0780, $03C0, $0000,
    $0000, $4000, $6000, $7000, $7800, $7C00, $7E00, $7F00, $7C00, $6C00, $4600, $0600, $0300, $0300, $0000, $0000);
  MsText : Array[0..31] Of LongInt = (
    $7E00, $7E00, $1800, $1800, $1800, $1800, $1800, $1800, $1800, $1800, $1800, $1800, $1800, $7E00, $7E00, $0000,
    $3C00, $1800, $0800, $0800, $0800, $0800, $0800, $0800, $0800, $0800, $0800, $0800, $0800, $1800, $3C00, $0000);
  MsBusy : Array[0..31] Of LongInt = (
    $7FFC, $7FFC, $7FFC, $3FF8, $1FF0, $0FE0, $07C0, $0380, $07C0, $0FE0, $1FF0, $3FF8, $7FFC, $7FFC, $7FFC, $0000,
    $0000, $3FF8, $1FF0, $1830, $0C60, $06C0, $0380, $0100, $0380, $06C0, $0D60, $1BB0, $37D8, $3FF8, $0000, $0000);
  MsHand : Array[0..31] Of LongInt = (
    $0C00, $1E00, $1E00, $1E00, $1FE0, $1FF8, $1FFC, $7FFC, $FFFC, $FFFC, $7FFC, $3FFC, $1FF8, $0FF8, $07F0, $07F0,
    $0000, $0C00, $0C00, $0C00, $0C00, $0DB0, $0DB4, $0DB4, $6DB4, $6FFC, $3FFC, $1FF8, $0FF8, $07F0, $03E0, $0000);
  MsFlat : Array[0..31] Of LongInt = (
    $0000, $0E70, $1FF8, $3FFC, $7FFE, $FFFE, $FFFE, $FFFF, $FFFF, $7FFF, $3FFE, $1FFE, $0FFC, $07F8, $03F0, $0000,
    $0000, $0000, $0E70, $1248, $2244, $4044, $4042, $4002, $4002, $2002, $1004, $0804, $0408, $03F0, $0000, $0000);
  MsCross : Array[0..31] Of LongInt = (
    $0380, $0380, $0380, $0380, $0380, $0380, $FFFE, $FFFE, $FFFE, $0380, $0380, $0380, $0380, $0380, $0380, $0000,
    $0000, $0100, $0100, $0100, $0100, $0100, $0100, $7FFC, $0100, $0100, $0100, $0100, $0100, $0100, $0000, $0000);

Type
  TVwk = Record
    Used : Boolean;
    LCol, LType, LWidth, LUdsty, LBeg, LEnd : LongInt;
    MCol, MType, MHeight : LongInt;
    FCol, FInt, FStyle, FPerim : LongInt;
    TCol, THeight, TEff, THAlign, TVAlign, TFont : LongInt;
    WMode : LongInt;
    ClipOn : Boolean;
    Cx1, Cy1, Cx2, Cy2 : LongInt;
    UdPat : Array[0..15] Of LongInt;
    InMode : LongInt;
  End;

Var
  Vwk : Array[1..MaxVwk] Of TVwk;
  Cv : LongInt;                        { poste de travail courant }
  { surface de dessin courante }
  DBase, DBpl, DPlanes, DW, DH : LongInt;
  { decoupage courant }
  ClX1, ClY1, ClX2, ClY2 : LongInt;
  { points d'un polygone }
  PtX, PtY : Array[0..MaxPts] Of LongInt;
  PtN : LongInt;
  { souris }
  MsForm : Array[0..31] Of LongInt;
  MsHotX, MsHotY, MsFg, MsBg : LongInt;
  MsDirty : Boolean;
  { motif courant d'un remplissage }
  CurPat : Array[0..15] Of LongInt;
  CurPatPlanes : Boolean;

Function PixOfVdi(C : LongInt) : LongInt;
Begin
  Case ScrPlanes Of
    4 : PixOfVdi := Vdi2Pix16[C And 15];
    2 : PixOfVdi := Vdi2Pix4[C And 3];
  Else
    PixOfVdi := C And 1;
  End;
End;

Function VdiOfPix(P : LongInt) : LongInt;
Var I : LongInt;
Begin
  VdiOfPix := P;
  For I := 0 To (1 Shl ScrPlanes) - 1 Do
    If PixOfVdi(I) = P Then
    Begin
      VdiOfPix := I;
      Exit;
    End;
End;

{ surface : l'ecran logique }
{ temps de l'AES et du bureau : le compteur 200 Hz de la machine
  (_hz_200, $4BA) en millisecondes ; il suit le temps emule }
Function AesMs : LongInt;
Begin
  AesMs := SRL($4BA) * 5;
End;

Procedure SurfScreen;
Begin
  DBase := LogBase; DBpl := ScrBpl; DPlanes := ScrPlanes; DW := ScrW; DH := ScrH;
End;

Procedure ClipFull;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := DW - 1; ClY2 := DH - 1;
End;

Procedure ClipSet(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxL(0, MinL(X1, X2)); ClY1 := MaxL(0, MinL(Y1, Y2));
  ClX2 := MinL(DW - 1, MaxL(X1, X2)); ClY2 := MinL(DH - 1, MaxL(Y1, Y2));
End;

{ ---- points ---- }

Function PixGet(X, Y : LongInt) : LongInt;
Var A, M, P, V : LongInt;
Begin
  PixGet := 0;
  If (X < 0) Or (Y < 0) Or (X >= DW) Or (Y >= DH) Then Exit;
  A := DBase + Y * DBpl + (X Shr 4) * DPlanes * 2;
  If (A < 0) Or (A + DPlanes * 2 > RamSize) Then Exit;
  M := $8000 Shr (X And 15);
  V := 0;
  For P := 0 To DPlanes - 1 Do
    If (((LongInt(Ram^[A + P * 2]) Shl 8) Or Ram^[A + P * 2 + 1]) And M) <> 0 Then V := V Or (1 Shl P);
  PixGet := V;
End;

{ ecrit un point (deja decoupe) : Op 0 couleur C, 1 inverser }
Procedure PixPut(X, Y, C, Op : LongInt);
Var A, Mh, Ml, P : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= DW) Or (Y >= DH) Then Exit;
  A := DBase + Y * DBpl + (X Shr 4) * DPlanes * 2;
  If (X And 15) >= 8 Then Inc(A);
  If (A < 0) Or (A + DPlanes * 2 > RamSize) Then Exit;
  Mh := $80 Shr (X And 7);
  Ml := Not Mh And $FF;
  For P := 0 To DPlanes - 1 Do
  Begin
    If Op = 1 Then Ram^[A + P * 2] := Ram^[A + P * 2] Xor Mh
    Else If ((C Shr P) And 1) <> 0 Then Ram^[A + P * 2] := Ram^[A + P * 2] Or Mh
    Else Ram^[A + P * 2] := Ram^[A + P * 2] And Ml;
  End;
End;

{ un point selon le mode d'ecriture du VDI : Bit = bit du motif }
Procedure PixMode(X, Y, Bit, Fg, Mode : LongInt);
Begin
  Case Mode Of
    2 : If Bit <> 0 Then PixPut(X, Y, Fg, 0);
    3 : If Bit <> 0 Then PixPut(X, Y, 0, 1);
    4 : If Bit = 0 Then PixPut(X, Y, Fg, 0);
  Else
    If Bit <> 0 Then PixPut(X, Y, Fg, 0) Else PixPut(X, Y, 0, 0);
  End;
End;

{ segment horizontal avec motif (Pat : 16 bits ; Pat < 0 : motif courant) }
Procedure Span(X1, X2, Y, Pat, Fg, Mode : LongInt);
Var X, T, A, P, W, Wv, Pw, I, Xe : LongInt; Full : Boolean;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If (Y < ClY1) Or (Y > ClY2) Then Exit;
  If X1 < ClX1 Then X1 := ClX1;
  If X2 > ClX2 Then X2 := ClX2;
  If X1 > X2 Then Exit;
  If Pat < 0 Then Pw := CurPat[Y And 15] Else Pw := Pat And $FFFF;
  { mots entiers : remplacement ou inversion rapides }
  X := X1;
  Full := (Mode = 1) Or ((Mode = 3) And (Pw = $FFFF)) Or ((Mode = 2) And (Pw = $FFFF));
  While X <= X2 Do
  Begin
    If Full And ((X And 15) = 0) And (X + 15 <= X2) Then
    Begin
      A := DBase + Y * DBpl + (X Shr 4) * DPlanes * 2;
      If (A >= 0) And (A + DPlanes * 2 <= RamSize) Then
        For P := 0 To DPlanes - 1 Do
        Begin
          If Mode = 3 Then
          Begin
            Ram^[A + P * 2] := Ram^[A + P * 2] Xor $FF;
            Ram^[A + P * 2 + 1] := Ram^[A + P * 2 + 1] Xor $FF;
          End
          Else
          Begin
            If ((Fg Shr P) And 1) <> 0 Then Wv := Pw Else Wv := 0;
            Ram^[A + P * 2] := (Wv Shr 8) And $FF;
            Ram^[A + P * 2 + 1] := Wv And $FF;
          End;
        End;
      X := X + 16;
      Continue;
    End;
    Xe := MinL(X2, X Or 15);
    For I := X To Xe Do
    Begin
      W := (Pw Shr (15 - (I And 15))) And 1;
      PixMode(I, Y, W, Fg, Mode);
    End;
    X := Xe + 1;
  End;
End;

{ ---- lignes ---- }

Procedure LineRaw(X1, Y1, X2, Y2, Fg, Mode, Style : LongInt; LastPix : Boolean);
Var Dx, Dy, Sx, Sy, Er, E2, Bit, Msk : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  Er := Dx + Dy;
  Msk := $8000;
  Repeat
    If (X1 = X2) And (Y1 = Y2) And Not LastPix Then Break;
    If (X1 >= ClX1) And (X1 <= ClX2) And (Y1 >= ClY1) And (Y1 <= ClY2) Then
    Begin
      If (Style And Msk) <> 0 Then Bit := 1 Else Bit := 0;
      PixMode(X1, Y1, Bit, Fg, Mode);
    End;
    Msk := Msk Shr 1;
    If Msk = 0 Then Msk := $8000;
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * Er;
    If E2 >= Dy Then Begin Er := Er + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin Er := Er + Dx; Y1 := Y1 + Sy; End;
  Until False;
End;

Procedure ThickLine(X1, Y1, X2, Y2, Fg, Mode, Style, Wd : LongInt);
Var I, H : LongInt;
Begin
  If Wd <= 1 Then
  Begin
    LineRaw(X1, Y1, X2, Y2, Fg, Mode, Style, True);
    Exit;
  End;
  H := Wd Div 2;
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
  Begin
    For I := -H To Wd - 1 - H Do LineRaw(X1, Y1 + I, X2, Y2 + I, Fg, Mode, Style, True);
  End
  Else
    For I := -H To Wd - 1 - H Do LineRaw(X1 + I, Y1, X2 + I, Y2, Fg, Mode, Style, True);
End;

{ ---- polygones ---- }

Procedure PolyFill(N, Fg, Mode : LongInt);
Var Ymin, Ymax, Y, I, J, K, Xa, Xb, T, Cnt : LongInt; Xs : Array[0..MaxPts] Of LongInt;
Begin
  If N < 2 Then Exit;
  If N > MaxPts - 1 Then N := MaxPts - 1;
  Ymin := PtY[0]; Ymax := PtY[0];
  For I := 1 To N - 1 Do
  Begin
    If PtY[I] < Ymin Then Ymin := PtY[I];
    If PtY[I] > Ymax Then Ymax := PtY[I];
  End;
  If Ymin < ClY1 Then Ymin := ClY1;
  If Ymax > ClY2 Then Ymax := ClY2;
  For Y := Ymin To Ymax Do
  Begin
    Cnt := 0;
    For I := 0 To N - 1 Do
    Begin
      J := (I + 1) Mod N;
      If PtY[I] = PtY[J] Then Continue;
      If ((Y >= PtY[I]) And (Y < PtY[J])) Or ((Y >= PtY[J]) And (Y < PtY[I])) Then
      Begin
        Xs[Cnt] := PtX[I] + ((Y - PtY[I]) * (PtX[J] - PtX[I])) Div (PtY[J] - PtY[I]);
        Inc(Cnt);
        If Cnt >= MaxPts Then Break;
      End;
    End;
    For I := 1 To Cnt - 1 Do
    Begin
      T := Xs[I]; K := I - 1;
      While (K >= 0) And (Xs[K] > T) Do
      Begin
        Xs[K + 1] := Xs[K];
        Dec(K);
      End;
      Xs[K + 1] := T;
    End;
    I := 0;
    While I + 1 < Cnt Do
    Begin
      Xa := Xs[I]; Xb := Xs[I + 1];
      Span(Xa, Xb, Y, -1, Fg, Mode);
      I := I + 2;
    End;
    { ligne du haut et du bas : aussi les aretes horizontales }
    If (Y = Ymax) Or (Cnt = 0) Then
      For I := 0 To N - 1 Do
      Begin
        J := (I + 1) Mod N;
        If (PtY[I] = Y) And (PtY[J] = Y) Then Span(PtX[I], PtX[J], Y, -1, Fg, Mode);
      End;
  End;
End;

Procedure PatSolid;
Var I : LongInt;
Begin
  For I := 0 To 15 Do CurPat[I] := $FFFF;
End;

{ choisit le motif de remplissage du poste courant }
Procedure PatOfVwk;
Var I, St : LongInt;
Begin
  St := Vwk[Cv].FStyle;
  Case Vwk[Cv].FInt Of
    0 : For I := 0 To 15 Do CurPat[I] := 0;
    1 : PatSolid;
    2 : Begin
          If (St < 1) Or (St > 24) Then St := 1;
          For I := 0 To 15 Do CurPat[I] := PatTab[St - 1, I And 7];
        End;
    3 : Begin
          If (St < 1) Or (St > 12) Then St := 1;
          For I := 0 To 15 Do CurPat[I] := HatchTab[St - 1, I And 7];
        End;
    4 : For I := 0 To 15 Do CurPat[I] := Vwk[Cv].UdPat[I];
  Else
    PatSolid;
  End;
End;

Procedure FillRect(X1, Y1, X2, Y2, Fg, Mode : LongInt);
Var Y, T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  For Y := MaxL(Y1, ClY1) To MinL(Y2, ClY2) Do Span(X1, X2, Y, -1, Fg, Mode);
End;

Procedure SolidRect(X1, Y1, X2, Y2, Fg, Mode : LongInt);
Var Y, T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  For Y := MaxL(Y1, ClY1) To MinL(Y2, ClY2) Do Span(X1, X2, Y, $FFFF, Fg, Mode);
End;

Procedure FrameRect(X1, Y1, X2, Y2, Fg, Mode : LongInt);
Begin
  Span(X1, X2, Y1, $FFFF, Fg, Mode);
  If Y2 <> Y1 Then Span(X1, X2, Y2, $FFFF, Fg, Mode);
  If Y2 - Y1 > 1 Then
  Begin
    LineRaw(X1, Y1 + 1, X1, Y2 - 1, Fg, Mode, $FFFF, True);
    If X2 <> X1 Then LineRaw(X2, Y1 + 1, X2, Y2 - 1, Fg, Mode, $FFFF, True);
  End;
End;

{ rapport des points : hauteur relative d'un point (moyenne resolution : 2) }
Function AspectY(R : LongInt) : LongInt;
Begin
  If ShiftRes = 1 Then AspectY := R Div 2 Else AspectY := R;
End;

{ points d'un arc d'ellipse (angles en dixiemes de degre) }
Procedure EllPoints(Cx, Cy, Rx, Ry, A1, A2 : LongInt; Pie : Boolean);
Var N, I, A : LongInt; Ang, Fa : Double;
Begin
  PtN := 0;
  While A2 < A1 Do A2 := A2 + 3600;
  N := (Rx + Ry) Div 2 + 8;
  If N > 120 Then N := 120;
  N := MaxL(4, (N * (A2 - A1)) Div 3600 + 2);
  If Pie Then
  Begin
    PtX[0] := Cx; PtY[0] := Cy; PtN := 1;
  End;
  For I := 0 To N Do
  Begin
    A := A1 + ((A2 - A1) * I) Div N;
    Fa := A * 3.14159265358979 / 1800.0;
    PtX[PtN] := Cx + Round(Rx * Cos(Fa));
    PtY[PtN] := Cy - Round(Ry * Sin(Fa));
    Inc(PtN);
    If PtN >= MaxPts - 1 Then Break;
  End;
End;

{ contour d'un rectangle aux coins arrondis (rayon R) dans PtX/PtY }
Procedure RoundPts(X1, Y1, X2, Y2, R : LongInt);
Var Q, I, N, Cx, Cy : LongInt; Fa : Double;
Begin
  PtN := 0;
  N := 6;
  For Q := 0 To 3 Do
  Begin
    Case Q Of
      0 : Begin Cx := X2 - R; Cy := Y1 + R; End;
      1 : Begin Cx := X1 + R; Cy := Y1 + R; End;
      2 : Begin Cx := X1 + R; Cy := Y2 - AspectY(R); End;
    Else
      Begin Cx := X2 - R; Cy := Y2 - AspectY(R); End;
    End;
    If Q < 2 Then Cy := Y1 + AspectY(R);
    For I := 0 To N Do
    Begin
      Fa := (Q * 90 + (90 * I) / N) * 3.14159265358979 / 180.0;
      PtX[PtN] := Cx + Round(R * Cos(Fa));
      PtY[PtN] := Cy - Round(AspectY(R) * Sin(Fa));
      Inc(PtN);
    End;
  End;
End;

Procedure PolyLine(N, Fg, Mode, Style, Wd : LongInt);
Var I : LongInt;
Begin
  If N = 1 Then ThickLine(PtX[0], PtY[0], PtX[0], PtY[0], Fg, Mode, Style, Wd);
  For I := 0 To N - 2 Do ThickLine(PtX[I], PtY[I], PtX[I + 1], PtY[I + 1], Fg, Mode, Style, Wd);
End;

{ ---- texte ---- }

Function FontH(Big : Boolean) : LongInt;
Begin
  If Big Then FontH := 16 Else FontH := 8;
End;

Function GlyphOf(C, Rw : LongInt; Big : Boolean) : LongInt;
Begin
  If Big Then GlyphOf := Fnt16Dat[(C And 255) * 16 + Rw]
  Else GlyphOf := Fnt8Dat[(C And 255) * 8 + Rw];
End;

{ texte a la position X, Y (haut de la cellule) ; Eff : 1 gras, 2 clair,
  4 italique, 8 souligne, 16 contour }
Procedure TextAt(X, Y : LongInt; S : String; Big : Boolean; Fg, Mode, Eff : LongInt);
Var I, Rw, H, Bits, Cx, B, K, Sk, W : LongInt;
Begin
  H := FontH(Big);
  W := 8;
  If (Eff And 1) <> 0 Then Inc(W);
  If (Eff And 16) <> 0 Then W := W + 2;
  For I := 1 To Length(S) Do
  Begin
    Cx := X + (I - 1) * W;
    If Cx > ClX2 Then Break;
    If Cx + W + 8 < ClX1 Then Continue;
    For Rw := 0 To H - 1 Do
    Begin
      If (Y + Rw < ClY1) Or (Y + Rw > ClY2) Then Continue;
      Bits := GlyphOf(Ord(S[I]), Rw, Big) Shl 2;
      If (Eff And 1) <> 0 Then Bits := Bits Or (Bits Shr 1);
      If (Eff And 2) <> 0 Then
      Begin
        If Odd(Rw) Then Bits := Bits And $2AA Else Bits := Bits And $155;
      End;
      If ((Eff And 8) <> 0) And (Rw = H - 2) Then Bits := $3FF;
      If (Eff And 16) <> 0 Then
      Begin
        K := Bits;
        If Rw > 0 Then K := K Or (GlyphOf(Ord(S[I]), Rw - 1, Big) Shl 2);
        If Rw < H - 1 Then K := K Or (GlyphOf(Ord(S[I]), Rw + 1, Big) Shl 2);
        K := K Or (K Shl 1) Or (K Shr 1);
        Bits := K And Not Bits;
      End;
      Sk := 0;
      If (Eff And 4) <> 0 Then Sk := (H - 1 - Rw) Div 4;
      For B := 0 To W + 1 Do
      Begin
        K := (Bits Shr (9 - B)) And 1;
        If (Mode = 1) Or (K <> 0) Or (Mode = 4) Then
          If (Cx + B + Sk - 1 >= ClX1) And (Cx + B + Sk - 1 <= ClX2) Then
          Begin
            If (B = 0) Or (B > W) Then
            Begin
              If K <> 0 Then PixMode(Cx + B + Sk - 1, Y + Rw, 1, Fg, Mode);
            End
            Else PixMode(Cx + B + Sk - 1, Y + Rw, K, Fg, Mode);
          End;
      End;
    End;
  End;
End;

Function TextW(S : String; Eff : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := 8;
  If (Eff And 1) <> 0 Then Inc(W);
  If (Eff And 16) <> 0 Then W := W + 2;
  TextW := Length(S) * W;
End;

{ ---- formes memoire (MFDB) et copies de rasters ---- }

Type
  TMfdb = Record
    Adr, W, H, Wdw, Std, Planes : LongInt;
    Scr : Boolean;
  End;

Procedure ReadMfdb(A : LongInt; Var M : TMfdb);
Begin
  M.Adr := SRL(A);
  If M.Adr = 0 Then
  Begin
    M.Adr := LogBase; M.W := ScrW; M.H := ScrH; M.Wdw := ScrW Div 16; M.Std := 0;
    M.Planes := ScrPlanes; M.Scr := True;
  End
  Else
  Begin
    M.W := SRW(A + 4); M.H := SRW(A + 6); M.Wdw := SRW(A + 8); M.Std := SRW(A + 10);
    M.Planes := SRW(A + 12); M.Scr := False;
    If M.Planes < 1 Then M.Planes := 1;
    If M.Planes > 4 Then M.Planes := 4;
  End;
End;

{ bit d'un point d'une forme (plan P) ; format du peripherique (entrelace) }
Function MfBit(Var M : TMfdb; X, Y, P : LongInt) : LongInt;
Var A : LongInt;
Begin
  MfBit := 0;
  If (X < 0) Or (Y < 0) Or (X >= M.Wdw * 16) Then Exit;
  If M.Std <> 0 Then A := M.Adr + (LongInt(P) * M.H + Y) * M.Wdw * 2 + (X Shr 3)
  Else A := M.Adr + Y * M.Wdw * 2 * M.Planes + (X Shr 4) * M.Planes * 2 + P * 2 + ((X Shr 3) And 1);
  If (A < 0) Or (A >= RamSize) Then Exit;
  MfBit := (Ram^[A] Shr (7 - (X And 7))) And 1;
End;

Procedure MfSet(Var M : TMfdb; X, Y, P, V : LongInt);
Var A, Mk : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= M.Wdw * 16) Then Exit;
  If M.Std <> 0 Then A := M.Adr + (LongInt(P) * M.H + Y) * M.Wdw * 2 + (X Shr 3)
  Else A := M.Adr + Y * M.Wdw * 2 * M.Planes + (X Shr 4) * M.Planes * 2 + P * 2 + ((X Shr 3) And 1);
  If (A < $800) Or (A >= RamSize) Then Exit;
  Mk := $80 Shr (X And 7);
  If V <> 0 Then Ram^[A] := Ram^[A] Or Mk Else Ram^[A] := Ram^[A] And Not Mk;
End;

Function LogicOp(Op, S, D : LongInt) : LongInt;
Begin
  Case Op And 15 Of
    0 : LogicOp := 0;
    1 : LogicOp := S And D;
    2 : LogicOp := S And (1 - D);
    3 : LogicOp := S;
    4 : LogicOp := (1 - S) And D;
    5 : LogicOp := D;
    6 : LogicOp := S Xor D;
    7 : LogicOp := S Or D;
    8 : LogicOp := 1 - (S Or D);
    9 : LogicOp := 1 - (S Xor D);
    10 : LogicOp := 1 - D;
    11 : LogicOp := S Or (1 - D);
    12 : LogicOp := 1 - S;
    13 : LogicOp := (1 - S) Or D;
    14 : LogicOp := 1 - (S And D);
  Else
    LogicOp := 1;
  End;
End;

{ vro_cpyfm : copie opaque ; les rectangles sont deja decoupes }
Procedure CopyRaster(Op : LongInt; Var Sm, Dm : TMfdb; Sx, Sy, Dx, Dy, W, H : LongInt);
Var X, Y, P, Xs, Xe, Xi, Ys, Ye, Yi, Np, Sb, Db, Ad, As, Bm, I : LongInt; Fast : Boolean;
Begin
  If (W <= 0) Or (H <= 0) Then Exit;
  Np := MinL(Sm.Planes, Dm.Planes);
  If Dm.Planes > Np Then Np := Dm.Planes;
  { copie rapide d'octets entiers (meme format, alignement sur 8 points) }
  Fast := (Op = 3) And (Sm.Std = 0) And (Dm.Std = 0) And (Sm.Planes = Dm.Planes) And
          ((Sx And 15) = (Dx And 15)) And ((Sx And 15) = 0) And ((W And 15) = 0);
  If Dy > Sy Then Begin Ys := H - 1; Ye := -1; Yi := -1; End Else Begin Ys := 0; Ye := H; Yi := 1; End;
  If Fast Then
  Begin
    Bm := (W Div 16) * Sm.Planes * 2;
    Y := Ys;
    While Y <> Ye Do
    Begin
      As := Sm.Adr + (Sy + Y) * Sm.Wdw * 2 * Sm.Planes + (Sx Shr 4) * Sm.Planes * 2;
      Ad := Dm.Adr + (Dy + Y) * Dm.Wdw * 2 * Dm.Planes + (Dx Shr 4) * Dm.Planes * 2;
      If (As >= 0) And (Ad >= $800) And (As + Bm <= RamSize) And (Ad + Bm <= RamSize) Then
        Move(Ram^[As], Ram^[Ad], Bm);
      Y := Y + Yi;
    End;
    Exit;
  End;
  If Dx > Sx Then Begin Xs := W - 1; Xe := -1; Xi := -1; End Else Begin Xs := 0; Xe := W; Xi := 1; End;
  Y := Ys;
  While Y <> Ye Do
  Begin
    X := Xs;
    While X <> Xe Do
    Begin
      For P := 0 To Dm.Planes - 1 Do
      Begin
        If P < Sm.Planes Then Sb := MfBit(Sm, Sx + X, Sy + Y, P) Else Sb := 0;
        Db := MfBit(Dm, Dx + X, Dy + Y, P);
        I := LogicOp(Op, Sb, Db);
        If I <> Db Then MfSet(Dm, Dx + X, Dy + Y, P, I);
      End;
      X := X + Xi;
    End;
    Y := Y + Yi;
  End;
End;

{ vrt_cpyfm : source monochrome, couleurs Fg (1) et Bg (0) }
Procedure CopyRasterT(Mode : LongInt; Var Sm, Dm : TMfdb; Sx, Sy, Dx, Dy, W, H, Fg, Bg : LongInt);
Var X, Y, P, S, C : LongInt;
Begin
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      S := MfBit(Sm, Sx + X, Sy + Y, 0);
      Case Mode Of
        1 : If S <> 0 Then C := Fg Else C := Bg;
        2 : If S <> 0 Then C := Fg Else C := -1;
        3 : If S <> 0 Then C := -2 Else C := -1;
      Else
        If S = 0 Then C := Fg Else C := -1;
      End;
      If C = -1 Then Continue;
      For P := 0 To Dm.Planes - 1 Do
        If C = -2 Then MfSet(Dm, Dx + X, Dy + Y, P, 1 - MfBit(Dm, Dx + X, Dy + Y, P))
        Else MfSet(Dm, Dx + X, Dy + Y, P, (C Shr P) And 1);
    End;
End;

{ ---- souris ---- }

Procedure MouseFormSet(Var F : Array Of LongInt; Hx, Hy : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 31 Do MsForm[I] := F[I];
  MsHotX := Hx; MsHotY := Hy; MsFg := 1; MsBg := 0;
  MsDirty := True;
End;

Procedure MouseShape(N : LongInt);
Begin
  Case N Of
    1 : MouseFormSet(MsText, 3, 7);
    2 : MouseFormSet(MsBusy, 7, 7);
    3 : MouseFormSet(MsHand, 5, 1);
    4 : MouseFormSet(MsFlat, 8, 8);
    5, 6, 7 : MouseFormSet(MsCross, 7, 7);
  Else
    MouseFormSet(MsArrow, 1, 1);
  End;
End;

Procedure MouseShow(Reset : Boolean);
Var N : LongInt;
Begin
  N := SRWs(LA + LA_HID_CT);
  If Reset Then N := 0 Else If N > 0 Then Dec(N);
  SWW(LA + LA_HID_CT, N);
  MsDirty := True;
End;

Procedure MouseHide;
Begin
  SWW(LA + LA_HID_CT, SRWs(LA + LA_HID_CT) + 1);
  MsDirty := True;
End;

Function MouseVisible : Boolean;
Begin
  MouseVisible := SRWs(LA + LA_HID_CT) <= 0;
End;

{ ==================================================================== }
{ Appels du VDI (TRAP #2, D0 = 73h)                                     }
{ ==================================================================== }

Var
  VCtl, VIin, VPin, VIout, VPout : LongInt;

Function CI(N : LongInt) : LongInt; Begin CI := SRWs(VCtl + N * 2); End;
Function II(N : LongInt) : LongInt; Begin II := SRWs(VIin + N * 2); End;
Function PI(N : LongInt) : LongInt; Begin PI := SRWs(VPin + N * 2); End;
Procedure SetIO(N, V : LongInt); Begin SWW(VIout + N * 2, V); End;
Procedure SetPO(N, V : LongInt); Begin SWW(VPout + N * 2, V); End;
Procedure SetCO(N, V : LongInt); Begin SWW(VCtl + N * 2, V); End;

Procedure VwkDefaults(H : LongInt);
Var I : LongInt;
Begin
  FillChar(Vwk[H], SizeOf(TVwk), 0);
  Vwk[H].Used := True;
  Vwk[H].LCol := 1; Vwk[H].LType := 1; Vwk[H].LWidth := 1;
  Vwk[H].MCol := 1; Vwk[H].MType := 1; Vwk[H].MHeight := 8;
  Vwk[H].FCol := 1; Vwk[H].FInt := 0; Vwk[H].FStyle := 1; Vwk[H].FPerim := 1;
  Vwk[H].TCol := 1; Vwk[H].TFont := 1;
  If ShiftRes = 2 Then Vwk[H].THeight := 13 Else Vwk[H].THeight := 6;
  Vwk[H].WMode := 1;
  Vwk[H].LUdsty := $FFFF;
  For I := 0 To 15 Do Vwk[H].UdPat[I] := $AAAA;
  Vwk[H].Cx2 := ScrW - 1; Vwk[H].Cy2 := ScrH - 1;
End;

Procedure AesResChanged; Forward;

Procedure VdiResChanged;
Var I : LongInt;
Begin
  For I := 1 To MaxVwk Do
    If Vwk[I].Used Then
    Begin
      Vwk[I].Cx2 := ScrW - 1; Vwk[I].Cy2 := ScrH - 1;
      If ShiftRes = 2 Then Vwk[I].THeight := 13 Else Vwk[I].THeight := 6;
    End;
  If Not Vwk[1].Used Then VwkDefaults(1);
  MouseShape(0);
  AesResChanged;
End;

Procedure WorkOut(Ext : Boolean);
Var I : LongInt;
Begin
  For I := 0 To 44 Do SetIO(I, 0);
  For I := 0 To 11 Do SetPO(I, 0);
  If Ext Then
  Begin
    SetIO(0, 4); SetIO(1, 16); SetIO(2, $1F); SetIO(3, 0); SetIO(4, ScrPlanes); SetIO(5, 1);
    SetIO(6, 1000); SetIO(7, 1); SetIO(8, 0); SetIO(9, 4); SetIO(10, 2); SetIO(11, 1);
    SetIO(14, 128); SetIO(15, -1); SetIO(16, 2); SetIO(19, 1);
    SetPO(0, Vwk[Cv].Cx1); SetPO(1, Vwk[Cv].Cy1); SetPO(2, Vwk[Cv].Cx2); SetPO(3, Vwk[Cv].Cy2);
    Exit;
  End;
  SetIO(0, ScrW - 1); SetIO(1, ScrH - 1); SetIO(2, 0);
  Case ShiftRes Of
    0 : Begin SetIO(3, 338); SetIO(4, 372); End;
    1 : Begin SetIO(3, 169); SetIO(4, 372); End;
  Else
    Begin SetIO(3, 372); SetIO(4, 372); End;
  End;
  SetIO(5, 0); SetIO(6, 7); SetIO(7, 0); SetIO(8, 6); SetIO(9, 8); SetIO(10, 1);
  SetIO(11, 24); SetIO(12, 12); SetIO(13, 1 Shl ScrPlanes); SetIO(14, 10);
  For I := 1 To 10 Do SetIO(14 + I, I);
  SetIO(25, 3); SetIO(26, 0); SetIO(27, 3); SetIO(28, 3); SetIO(29, 3);
  SetIO(30, 0); SetIO(31, 3); SetIO(32, 0); SetIO(33, 3); SetIO(34, 2);
  If ScrPlanes > 1 Then SetIO(35, 1) Else SetIO(35, 0);
  SetIO(36, 0); SetIO(37, 1); SetIO(38, 0); SetIO(39, 512); SetIO(40, 2); SetIO(41, 1);
  SetIO(42, 1); SetIO(43, 1); SetIO(44, 2);
  SetPO(0, 7); SetPO(1, 6); SetPO(2, 7); SetPO(3, CellH); SetPO(4, 1); SetPO(6, 40);
  SetPO(8, 15); SetPO(9, 11); SetPO(10, 120); SetPO(11, 88);
End;

{ prepare le dessin avec les attributs du poste Cv }
Procedure VPrep;
Begin
  SurfScreen;
  If Vwk[Cv].ClipOn Then ClipSet(Vwk[Cv].Cx1, Vwk[Cv].Cy1, Vwk[Cv].Cx2, Vwk[Cv].Cy2) Else ClipFull;
End;

Function LStyleOf : LongInt;
Begin
  If Vwk[Cv].LType = 7 Then LStyleOf := Vwk[Cv].LUdsty
  Else If (Vwk[Cv].LType >= 1) And (Vwk[Cv].LType <= 6) Then LStyleOf := LineStyles[Vwk[Cv].LType]
  Else LStyleOf := $FFFF;
End;

Procedure ReadPts(N : LongInt);
Var I : LongInt;
Begin
  If N > MaxPts - 1 Then N := MaxPts - 1;
  For I := 0 To N - 1 Do
  Begin
    PtX[I] := PI(I * 2); PtY[I] := PI(I * 2 + 1);
  End;
  PtN := N;
End;

Procedure FillPts(Perim : Boolean);
Var Fg : LongInt;
Begin
  PatOfVwk;
  Fg := PixOfVdi(Vwk[Cv].FCol);
  If Vwk[Cv].FInt <> 0 Then PolyFill(PtN, Fg, Vwk[Cv].WMode);
  If Perim And (Vwk[Cv].FPerim <> 0) Or (Vwk[Cv].FInt = 0) Then
  Begin
    PtX[PtN] := PtX[0]; PtY[PtN] := PtY[0];
    PolyLine(PtN + 1, Fg, Vwk[Cv].WMode, $FFFF, 1);
  End;
End;

Procedure VdiText(X, Y : LongInt; S : String);
Var Big : Boolean; H, Tp, W : LongInt;
Begin
  Big := Vwk[Cv].THeight >= 13;
  H := FontH(Big);
  If Big Then Tp := 13 Else Tp := 6;
  Case Vwk[Cv].TVAlign Of
    1 : Y := Y - (Tp - H Div 3);
    2 : Y := Y - (Tp - 1);
    3 : Y := Y - (H - 1);
    4 : Y := Y - (H - 2);
    5 : ;
  Else
    Y := Y - Tp;
  End;
  W := TextW(S, Vwk[Cv].TEff);
  Case Vwk[Cv].THAlign Of
    1 : X := X - W Div 2;
    2 : X := X - W;
  End;
  TextAt(X, Y, S, Big, PixOfVdi(Vwk[Cv].TCol), Vwk[Cv].WMode, Vwk[Cv].TEff);
End;

Function IntinStr(N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To MinL(N, 250) - 1 Do S := S + Chr(II(I) And 255);
  IntinStr := S;
End;

Procedure VdiGdp(Sub : LongInt);
Var X1, Y1, X2, Y2, Rx, Ry, Fg, R2, T : LongInt;
Begin
  Fg := PixOfVdi(Vwk[Cv].FCol);
  Case Sub Of
    1 : Begin
          ReadPts(2);
          PatOfVwk;
          FillRect(PtX[0], PtY[0], PtX[1], PtY[1], Fg, Vwk[Cv].WMode);
          If Vwk[Cv].FPerim <> 0 Then FrameRect(MinL(PtX[0], PtX[1]), MinL(PtY[0], PtY[1]),
            MaxL(PtX[0], PtX[1]), MaxL(PtY[0], PtY[1]), Fg, Vwk[Cv].WMode);
        End;
    2, 3 :
        Begin
          Rx := PI(6);
          EllPoints(PI(0), PI(1), Rx, AspectY(Rx), II(0), II(1), Sub = 3);
          If Sub = 2 Then PolyLine(PtN, PixOfVdi(Vwk[Cv].LCol), Vwk[Cv].WMode, LStyleOf, Vwk[Cv].LWidth)
          Else FillPts(True);
        End;
    4 : Begin
          Rx := PI(4);
          EllPoints(PI(0), PI(1), Rx, AspectY(Rx), 0, 3600, False);
          FillPts(True);
        End;
    5 : Begin
          EllPoints(PI(0), PI(1), PI(2), PI(3), 0, 3600, False);
          FillPts(True);
        End;
    6, 7 :
        Begin
          EllPoints(PI(0), PI(1), PI(2), PI(3), II(0), II(1), Sub = 7);
          If Sub = 6 Then PolyLine(PtN, PixOfVdi(Vwk[Cv].LCol), Vwk[Cv].WMode, LStyleOf, Vwk[Cv].LWidth)
          Else FillPts(True);
        End;
    8, 9 :
        Begin
          X1 := MinL(PI(0), PI(2)); X2 := MaxL(PI(0), PI(2));
          Y1 := MinL(PI(1), PI(3)); Y2 := MaxL(PI(1), PI(3));
          R2 := MinL(8, MinL((X2 - X1) Div 2, (Y2 - Y1) Div 2));
          RoundPts(X1, Y1, X2, Y2, R2);
          If Sub = 8 Then
          Begin
            PtX[PtN] := PtX[0]; PtY[PtN] := PtY[0];
            PolyLine(PtN + 1, PixOfVdi(Vwk[Cv].LCol), Vwk[Cv].WMode, LStyleOf, Vwk[Cv].LWidth);
          End
          Else FillPts(True);
        End;
    10 : Begin
           VdiText(PI(0), PI(1), IntinStr(CI(3) - 2));
         End;
  End;
End;

{ ---- remplissage a partir d'un point (v_contourfill, Line-A A00F) ---- }

Var
  FlVis : PBytes;                      { 1 bit par point visite }
  FlStk : Array[0..4095] Of LongInt;   { pile des germes : y shl 16 + x }

{ Bnd >= 0 : couleur de la frontiere (valeur de point) ; Bnd < 0 : la zone
  est faite des points de la couleur du germe }
Procedure SeedFill(Sx, Sy, Bnd, Fg, Mode : LongInt);
Var Sp, X, Y, Xl, Xr, Seed, I, Bi, N : LongInt; Up : Boolean;

  Function Inside(Px, Py : LongInt) : Boolean;
  Var C, B : LongInt;
  Begin
    Inside := False;
    If (Px < ClX1) Or (Px > ClX2) Or (Py < ClY1) Or (Py > ClY2) Then Exit;
    B := Py * DW + Px;
    If (FlVis^[B Shr 3] And ($80 Shr (B And 7))) <> 0 Then Exit;
    C := PixGet(Px, Py);
    If Bnd >= 0 Then Inside := C <> Bnd Else Inside := C = Seed;
  End;

  Procedure PushS(Px, Py : LongInt);
  Begin
    If Sp <= High(FlStk) Then
    Begin
      FlStk[Sp] := (Py Shl 16) Or Px;
      Inc(Sp);
    End;
  End;

Begin
  If (Sx < ClX1) Or (Sx > ClX2) Or (Sy < ClY1) Or (Sy > ClY2) Then Exit;
  N := (DW * DH + 7) Div 8;
  If FlVis = Nil Then FlVis := BigMem(640 * 400 Div 8 + 16);
  FillChar(FlVis^, N, 0);
  Seed := PixGet(Sx, Sy);
  If (Bnd >= 0) And (Seed = Bnd) Then Exit;
  Sp := 0;
  PushS(Sx, Sy);
  While Sp > 0 Do
  Begin
    Dec(Sp);
    X := FlStk[Sp] And $FFFF; Y := FlStk[Sp] Shr 16;
    If Not Inside(X, Y) Then Continue;
    Xl := X;
    While Inside(Xl - 1, Y) Do Dec(Xl);
    Xr := X;
    While Inside(Xr + 1, Y) Do Inc(Xr);
    For I := Xl To Xr Do
    Begin
      Bi := Y * DW + I;
      FlVis^[Bi Shr 3] := FlVis^[Bi Shr 3] Or ($80 Shr (Bi And 7));
    End;
    For Up := False To True Do
    Begin
      If Up Then N := Y - 1 Else N := Y + 1;
      I := Xl;
      While I <= Xr Do
      Begin
        If Inside(I, N) Then
        Begin
          PushS(I, N);
          While (I <= Xr) And Inside(I, N) Do Inc(I);
        End;
        Inc(I);
      End;
    End;
  End;
  { remplissage avec le motif des segments marques }
  For Y := ClY1 To ClY2 Do
  Begin
    X := ClX1;
    While X <= ClX2 Do
    Begin
      Bi := Y * DW + X;
      If (FlVis^[Bi Shr 3] And ($80 Shr (Bi And 7))) <> 0 Then
      Begin
        Xl := X;
        Repeat
          Inc(X);
          Bi := Y * DW + X;
        Until (X > ClX2) Or ((FlVis^[Bi Shr 3] And ($80 Shr (Bi And 7))) = 0);
        Span(Xl, X - 1, Y, -1, Fg, Mode);
      End
      Else Inc(X);
    End;
  End;
End;

{ ---- marqueurs ---- }

Procedure Marker(X, Y, Typ, H, Fg, Mode : LongInt);
Var S : LongInt;
Begin
  S := MaxL(1, H Div 2);
  Case Typ Of
    2 : Begin
          LineRaw(X - S, Y, X + S, Y, Fg, Mode, $FFFF, True);
          LineRaw(X, Y - AspectY(S), X, Y + AspectY(S), Fg, Mode, $FFFF, True);
        End;
    3 : Begin
          LineRaw(X - S, Y, X + S, Y, Fg, Mode, $FFFF, True);
          LineRaw(X, Y - AspectY(S), X, Y + AspectY(S), Fg, Mode, $FFFF, True);
          LineRaw(X - S, Y - AspectY(S), X + S, Y + AspectY(S), Fg, Mode, $FFFF, True);
          LineRaw(X - S, Y + AspectY(S), X + S, Y - AspectY(S), Fg, Mode, $FFFF, True);
        End;
    4 : FrameRect(X - S, Y - AspectY(S), X + S, Y + AspectY(S), Fg, Mode);
    5 : Begin
          LineRaw(X - S, Y - AspectY(S), X + S, Y + AspectY(S), Fg, Mode, $FFFF, True);
          LineRaw(X - S, Y + AspectY(S), X + S, Y - AspectY(S), Fg, Mode, $FFFF, True);
        End;
    6 : Begin
          LineRaw(X - S, Y, X, Y - AspectY(S), Fg, Mode, $FFFF, True);
          LineRaw(X, Y - AspectY(S), X + S, Y, Fg, Mode, $FFFF, True);
          LineRaw(X + S, Y, X, Y + AspectY(S), Fg, Mode, $FFFF, True);
          LineRaw(X, Y + AspectY(S), X - S, Y, Fg, Mode, $FFFF, True);
        End;
  Else
    If (X >= ClX1) And (X <= ClX2) And (Y >= ClY1) And (Y <= ClY2) Then PixMode(X, Y, 1, Fg, Mode);
  End;
End;

Procedure ReadForm(A : LongInt);
Var I : LongInt; F : Array[0..31] Of LongInt;
Begin
  For I := 0 To 31 Do F[I] := SRW(A + 10 + I * 2);
  MouseFormSet(F, SRWs(A) And 15, SRWs(A + 2) And 15);
  MsBg := SRWs(A + 6); MsFg := SRWs(A + 8);
End;

Procedure VdiCopy(Trans : Boolean);
Var Sm, Dm : TMfdb; Sx1, Sy1, Sx2, Sy2, Dx1, Dy1, Dx2, Dy2, W, H, T, Fg, Bg, Mode : LongInt;
Begin
  ReadMfdb(SRL(VCtl + 14), Sm);
  ReadMfdb(SRL(VCtl + 18), Dm);
  Sx1 := PI(0); Sy1 := PI(1); Sx2 := PI(2); Sy2 := PI(3);
  Dx1 := PI(4); Dy1 := PI(5); Dx2 := PI(6); Dy2 := PI(7);
  If Sx1 > Sx2 Then Begin T := Sx1; Sx1 := Sx2; Sx2 := T; End;
  If Sy1 > Sy2 Then Begin T := Sy1; Sy1 := Sy2; Sy2 := T; End;
  If Dx1 > Dx2 Then Begin T := Dx1; Dx1 := Dx2; Dx2 := T; End;
  If Dy1 > Dy2 Then Begin T := Dy1; Dy1 := Dy2; Dy2 := T; End;
  W := Sx2 - Sx1 + 1; H := Sy2 - Sy1 + 1;
  { decoupage de la destination (ecran : rectangle de decoupage du poste) }
  If Dm.Scr And Vwk[Cv].ClipOn Then
  Begin
    T := MaxL(Vwk[Cv].Cx1, 0) - Dx1; If T > 0 Then Begin Dx1 := Dx1 + T; Sx1 := Sx1 + T; W := W - T; End;
    T := MaxL(Vwk[Cv].Cy1, 0) - Dy1; If T > 0 Then Begin Dy1 := Dy1 + T; Sy1 := Sy1 + T; H := H - T; End;
    T := Dx1 + W - 1 - Vwk[Cv].Cx2; If T > 0 Then W := W - T;
    T := Dy1 + H - 1 - Vwk[Cv].Cy2; If T > 0 Then H := H - T;
  End;
  { limites des formes }
  If Sx1 < 0 Then Begin Dx1 := Dx1 - Sx1; W := W + Sx1; Sx1 := 0; End;
  If Sy1 < 0 Then Begin Dy1 := Dy1 - Sy1; H := H + Sy1; Sy1 := 0; End;
  If Dx1 < 0 Then Begin Sx1 := Sx1 - Dx1; W := W + Dx1; Dx1 := 0; End;
  If Dy1 < 0 Then Begin Sy1 := Sy1 - Dy1; H := H + Dy1; Dy1 := 0; End;
  W := MinL(W, MinL(Sm.Wdw * 16 - Sx1, Dm.Wdw * 16 - Dx1));
  H := MinL(H, MinL(Sm.H - Sy1, Dm.H - Dy1));
  If (W <= 0) Or (H <= 0) Then Exit;
  If Trans Then
  Begin
    Mode := II(0); Fg := PixOfVdi(II(1)); Bg := PixOfVdi(II(2));
    CopyRasterT(Mode, Sm, Dm, Sx1, Sy1, Dx1, Dy1, W, H, Fg, Bg);
  End
  Else CopyRaster(II(0), Sm, Dm, Sx1, Sy1, Dx1, Dy1, W, H);
End;

Procedure VdiTrnfm;
Var Sm, Dm : TMfdb; X, Y, P, Sa, Da : LongInt;
Begin
  Sa := SRL(VCtl + 14); Da := SRL(VCtl + 18);
  ReadMfdb(Sa, Sm);
  ReadMfdb(Da, Dm);
  If Sm.Scr Or Dm.Scr Then Exit;
  Dm.Std := 1 - Sm.Std;
  Dm.W := Sm.W; Dm.H := Sm.H; Dm.Wdw := Sm.Wdw; Dm.Planes := Sm.Planes;
  SWW(Da + 10, Dm.Std);
  If Sa = Da Then
  Begin
    { conversion sur place : par une copie temporaire en fin de memoire du GEM }
    Exit;
  End;
  For Y := 0 To Sm.H - 1 Do
    For X := 0 To Sm.Wdw * 16 - 1 Do
      For P := 0 To Sm.Planes - 1 Do MfSet(Dm, X, Y, P, MfBit(Sm, X, Y, P));
End;

Procedure VexDo(Var V : LongInt);
Var Old, Nv : LongInt;
Begin
  If V = 0 Then Old := RomAdr(RO_RTS) Else Old := V;
  Nv := SRL(VCtl + 14);
  If (Nv = RomAdr(RO_RTS)) Or (Nv = 0) Then V := 0 Else V := Nv;
  SWL(VCtl + 18, Old);
End;

Procedure VdiEscape(Sub : LongInt);
Var I : LongInt;
Begin
  Case Sub Of
    1 : Begin SetIO(0, ConRows); SetIO(1, ConCols); SetCO(4, 2); End;
    2 : Begin ConOut(27); ConOut(Ord('f')); ConOut(27); ConOut(Ord('E')); End;
    3 : Begin ConOut(27); ConOut(Ord('E')); ConOut(27); ConOut(Ord('e')); End;
    4 : Begin ConOut(27); ConOut(Ord('A')); End;
    5 : Begin ConOut(27); ConOut(Ord('B')); End;
    6 : Begin ConOut(27); ConOut(Ord('C')); End;
    7 : Begin ConOut(27); ConOut(Ord('D')); End;
    8 : Begin ConOut(27); ConOut(Ord('H')); End;
    9 : Begin ConOut(27); ConOut(Ord('J')); End;
    10 : Begin ConOut(27); ConOut(Ord('K')); End;
    11 : Begin
           ConOut(27); ConOut(Ord('Y'));
           ConOut(31 + MaxL(1, II(0))); ConOut(31 + MaxL(1, II(1)));
         End;
    12 : For I := 0 To CI(3) - 1 Do ConOut(II(I) And 255);
    13 : Begin ConOut(27); ConOut(Ord('p')); End;
    14 : Begin ConOut(27); ConOut(Ord('q')); End;
    15 : Begin SetIO(0, ConY + 1); SetIO(1, ConX + 1); SetCO(4, 2); End;
    16 : Begin SetIO(0, 1); SetCO(4, 1); End;
    18 : Begin GemMouseMoveTo(PI(0), PI(1)); MouseShow(False); End;
    19 : MouseHide;
  End;
End;

Procedure VdiOpen(Phys : Boolean);
Var H, I : LongInt;
Begin
  H := 0;
  If Phys Then H := 1
  Else
    For I := 2 To MaxVwk Do
      If (H = 0) And Not Vwk[I].Used Then H := I;
  If H = 0 Then
  Begin
    SetCO(6, 0);
    Exit;
  End;
  VwkDefaults(H);
  Cv := H;
  If CI(3) >= 11 Then
  Begin
    If II(1) > 0 Then Vwk[H].LType := II(1);
    Vwk[H].LCol := II(2); Vwk[H].MType := MaxL(1, II(3)); Vwk[H].MCol := II(4);
    Vwk[H].TCol := II(6); Vwk[H].FInt := II(7); Vwk[H].FStyle := MaxL(1, II(8)); Vwk[H].FCol := II(9);
  End;
  SetCO(6, H);
  WorkOut(False);
  SetCO(2, 6); SetCO(4, 45);
  If Phys Then
  Begin
    SurfScreen;
    ClipFull;
    SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
    MouseShape(0);
  End;
End;

Procedure VdiCall(Pb : LongInt);
Var Op, H, I, Fg, X, Y, N, Sv : LongInt; S : String;
Begin
  VCtl := SRL(Pb); VIin := SRL(Pb + 4); VPin := SRL(Pb + 8);
  VIout := SRL(Pb + 12); VPout := SRL(Pb + 16);
  Op := CI(0);
  H := CI(6);
  If (Op <> 1) And (Op <> 100) Then
  Begin
    If (H < 1) Or (H > MaxVwk) Or Not Vwk[H].Used Then H := 1;
    If Not Vwk[1].Used Then VwkDefaults(1);
    Cv := H;
  End;
  SetCO(2, 0); SetCO(4, 0);
  VPrep;
  Case Op Of
    1 : VdiOpen(True);
    100 : VdiOpen(False);
    2 : ;
    101 : If H > 1 Then Vwk[H].Used := False;
    3 : Begin ClipFull; SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1); End;
    4 : ;
    5 : VdiEscape(CI(5));
    6 : Begin
          ReadPts(CI(1));
          PolyLine(PtN, PixOfVdi(Vwk[Cv].LCol), Vwk[Cv].WMode, LStyleOf, Vwk[Cv].LWidth);
        End;
    7 : Begin
          ReadPts(CI(1));
          For I := 0 To PtN - 1 Do
            Marker(PtX[I], PtY[I], Vwk[Cv].MType, Vwk[Cv].MHeight, PixOfVdi(Vwk[Cv].MCol), Vwk[Cv].WMode);
        End;
    8 : VdiText(PI(0), PI(1), IntinStr(CI(3)));
    9 : Begin ReadPts(CI(1)); FillPts(True); End;
    10 : ;
    11 : VdiGdp(CI(5));
    12 : Begin
           If PI(1) >= 13 Then Vwk[Cv].THeight := 13 Else Vwk[Cv].THeight := 6;
           SetPO(0, 7); SetPO(1, Vwk[Cv].THeight); SetPO(2, 8);
           SetPO(3, FontH(Vwk[Cv].THeight >= 13)); SetCO(2, 2);
         End;
    13 : Begin SetIO(0, 0); SetCO(4, 1); End;
    14 : Begin
           I := II(0) And 15;
           If I < (1 Shl ScrPlanes) Then
           Begin
             N := PixOfVdi(I);
             Pal[N] := (((II(1) * 7 + 500) Div 1000) And 7) Shl 8 Or
                       (((II(2) * 7 + 500) Div 1000) And 7) Shl 4 Or
                       (((II(3) * 7 + 500) Div 1000) And 7);
           End;
         End;
    15 : Begin Vwk[Cv].LType := MaxL(1, MinL(7, II(0))); SetIO(0, Vwk[Cv].LType); SetCO(4, 1); End;
    16 : Begin
           I := MaxL(1, MinL(40, PI(0)));
           If Not Odd(I) Then Dec(I);
           Vwk[Cv].LWidth := I; SetPO(0, I); SetPO(1, 0); SetCO(2, 1);
         End;
    17 : Begin Vwk[Cv].LCol := II(0) And 15; SetIO(0, Vwk[Cv].LCol); SetCO(4, 1); End;
    18 : Begin Vwk[Cv].MType := MaxL(1, MinL(6, II(0))); SetIO(0, Vwk[Cv].MType); SetCO(4, 1); End;
    19 : Begin Vwk[Cv].MHeight := MaxL(1, PI(1)); SetPO(0, Vwk[Cv].MHeight); SetPO(1, Vwk[Cv].MHeight); SetCO(2, 1); End;
    20 : Begin Vwk[Cv].MCol := II(0) And 15; SetIO(0, Vwk[Cv].MCol); SetCO(4, 1); End;
    21 : Begin SetIO(0, 1); SetCO(4, 1); End;
    22 : Begin Vwk[Cv].TCol := II(0) And 15; SetIO(0, Vwk[Cv].TCol); SetCO(4, 1); End;
    23 : Begin Vwk[Cv].FInt := MaxL(0, MinL(4, II(0))); SetIO(0, Vwk[Cv].FInt); SetCO(4, 1); End;
    24 : Begin Vwk[Cv].FStyle := MaxL(1, MinL(24, II(0))); SetIO(0, Vwk[Cv].FStyle); SetCO(4, 1); End;
    25 : Begin Vwk[Cv].FCol := II(0) And 15; SetIO(0, Vwk[Cv].FCol); SetCO(4, 1); End;
    26 : Begin
           I := II(0) And 15;
           N := Pal[PixOfVdi(I)];
           SetIO(0, I);
           SetIO(1, (((N Shr 8) And 7) * 1000) Div 7);
           SetIO(2, (((N Shr 4) And 7) * 1000) Div 7);
           SetIO(3, ((N And 7) * 1000) Div 7);
           SetCO(4, 4);
         End;
    27 : ;
    28 : Begin
           { position de la souris ; en mode demande, attend un clic }
           If (Vwk[Cv].InMode And 2) <> 0 Then
           Begin
             Sv := 0;
             While (GemMb = 0) And (Sv < 100000) Do
             Begin
               HostIdle(20);
               If Unwinding Then Exit;
               Inc(Sv);
             End;
             SetIO(0, $20 + GemMb); SetCO(4, 1);
           End;
           SetPO(0, GemMx); SetPO(1, GemMy); SetCO(2, 1);
         End;
    29 : Begin SetIO(0, II(0)); SetIO(1, 0); SetCO(4, 2); End;
    30 : Begin SetIO(0, 1); SetCO(4, 1); End;
    31 : Begin
           N := 0;
           If (Vwk[Cv].InMode And 16) <> 0 Then
           Begin
             Repeat
               X := WaitKey;
               If Unwinding Then Exit;
               If (X And 255) = 13 Then Break;
               If II(1) <> 0 Then SetIO(N, X And $FFFF) Else SetIO(N, X And 255);
               Inc(N);
             Until N >= Abs(II(0));
           End
           Else
             While KbdAvail And (N < Abs(II(0))) Do
             Begin
               X := KbdGet;
               SetIO(N, X And 255);
               Inc(N);
             End;
           SetCO(4, N);
         End;
    32 : Begin Vwk[Cv].WMode := MaxL(1, MinL(4, II(0))); SetIO(0, Vwk[Cv].WMode); SetCO(4, 1); End;
    33 : Begin
           I := MaxL(1, MinL(4, II(0)));
           If II(1) = 1 Then Vwk[Cv].InMode := Vwk[Cv].InMode Or (1 Shl I)
           Else Vwk[Cv].InMode := Vwk[Cv].InMode And Not (1 Shl I);
           SetIO(0, II(1)); SetCO(4, 1);
         End;
    35 : Begin
           SetIO(0, Vwk[Cv].LType - 1); SetIO(1, Vwk[Cv].LCol); SetIO(2, Vwk[Cv].WMode);
           SetIO(3, Vwk[Cv].LBeg); SetIO(4, Vwk[Cv].LEnd);
           SetPO(0, Vwk[Cv].LWidth); SetPO(1, 0); SetCO(2, 1); SetCO(4, 5);
         End;
    36 : Begin
           SetIO(0, Vwk[Cv].MType - 1); SetIO(1, Vwk[Cv].MCol); SetIO(2, Vwk[Cv].WMode);
           SetPO(0, Vwk[Cv].MHeight); SetPO(1, Vwk[Cv].MHeight); SetCO(2, 1); SetCO(4, 3);
         End;
    37 : Begin
           SetIO(0, Vwk[Cv].FInt); SetIO(1, Vwk[Cv].FCol); SetIO(2, Vwk[Cv].FStyle);
           SetIO(3, Vwk[Cv].WMode); SetIO(4, Vwk[Cv].FPerim); SetCO(4, 5);
         End;
    38 : Begin
           SetIO(0, 1); SetIO(1, Vwk[Cv].TCol); SetIO(2, 0); SetIO(3, Vwk[Cv].THAlign);
           SetIO(4, Vwk[Cv].TVAlign); SetIO(5, Vwk[Cv].WMode);
           SetPO(0, 7); SetPO(1, Vwk[Cv].THeight); SetPO(2, 8); SetPO(3, FontH(Vwk[Cv].THeight >= 13));
           SetCO(2, 2); SetCO(4, 6);
         End;
    39 : Begin
           Vwk[Cv].THAlign := MaxL(0, MinL(2, II(0))); Vwk[Cv].TVAlign := MaxL(0, MinL(5, II(1)));
           SetIO(0, Vwk[Cv].THAlign); SetIO(1, Vwk[Cv].TVAlign); SetCO(4, 2);
         End;
    102 : Begin WorkOut(II(0) <> 0); SetCO(2, 6); SetCO(4, 45); End;
    103 : Begin
            PatOfVwk;
            I := II(0);
            If I >= 0 Then I := PixOfVdi(I);
            SeedFill(PI(0), PI(1), I, PixOfVdi(Vwk[Cv].FCol), Vwk[Cv].WMode);
          End;
    104 : Begin Vwk[Cv].FPerim := II(0); SetIO(0, II(0)); SetCO(4, 1); End;
    105 : Begin
            I := PixGet(PI(0), PI(1));
            SetIO(0, I); SetIO(1, VdiOfPix(I)); SetCO(4, 2);
          End;
    106 : Begin Vwk[Cv].TEff := II(0) And 31; SetIO(0, Vwk[Cv].TEff); SetCO(4, 1); End;
    107 : Begin
            If II(0) >= 10 Then Vwk[Cv].THeight := 13 Else Vwk[Cv].THeight := 6;
            If Vwk[Cv].THeight = 13 Then SetIO(0, 10) Else SetIO(0, 9);
            SetPO(0, 7); SetPO(1, Vwk[Cv].THeight); SetPO(2, 8);
            SetPO(3, FontH(Vwk[Cv].THeight >= 13)); SetCO(2, 2); SetCO(4, 1);
          End;
    108 : Begin
            Vwk[Cv].LBeg := II(0); Vwk[Cv].LEnd := II(1);
          End;
    109 : VdiCopy(False);
    110 : VdiTrnfm;
    111 : ReadForm(VIin);
    112 : For I := 0 To 15 Do
            If I < CI(3) Then Vwk[Cv].UdPat[I] := SRW(VIin + I * 2)
            Else Vwk[Cv].UdPat[I] := Vwk[Cv].UdPat[I And 7];
    113 : Vwk[Cv].LUdsty := II(0) And $FFFF;
    114 : Begin
            ReadPts(2);
            PatOfVwk;
            FillRect(PtX[0], PtY[0], PtX[1], PtY[1], PixOfVdi(Vwk[Cv].FCol), Vwk[Cv].WMode);
          End;
    115 : Begin
            If (Vwk[Cv].InMode And (1 Shl MaxL(1, MinL(4, II(0))))) <> 0 Then SetIO(0, 1) Else SetIO(0, 2);
            SetCO(4, 1);
          End;
    116 : Begin
            S := IntinStr(CI(3));
            X := TextW(S, Vwk[Cv].TEff); Y := FontH(Vwk[Cv].THeight >= 13);
            SetPO(0, 0); SetPO(1, 0); SetPO(2, X); SetPO(3, 0);
            SetPO(4, X); SetPO(5, Y); SetPO(6, 0); SetPO(7, Y); SetCO(2, 4);
          End;
    117 : Begin
            SetIO(0, II(0)); SetPO(0, 8); SetPO(1, 0); SetPO(2, 0); SetPO(3, 0);
            SetPO(4, 0); SetPO(5, 0); SetCO(2, 3); SetCO(4, 1);
          End;
    118 : Begin VexDo(VexTimv); SetIO(0, 20); SetCO(4, 1); End;
    119 : Begin SetIO(0, 0); SetCO(4, 1); End;
    120 : ;
    121 : VdiCopy(True);
    122 : MouseShow(II(0) = 0);
    123 : MouseHide;
    124 : Begin SetIO(0, GemMb); SetPO(0, GemMx); SetPO(1, GemMy); SetCO(2, 1); SetCO(4, 1); End;
    125 : VexDo(VexButv);
    126 : VexDo(VexMotv);
    127 : VexDo(VexCurv);
    128 : Begin SetIO(0, SRB(M_KBSHIFT) And 15); SetCO(4, 1); End;
    129 : Begin
            Vwk[Cv].ClipOn := II(0) <> 0;
            Vwk[Cv].Cx1 := MaxL(0, MinL(PI(0), PI(2))); Vwk[Cv].Cy1 := MaxL(0, MinL(PI(1), PI(3)));
            Vwk[Cv].Cx2 := MinL(ScrW - 1, MaxL(PI(0), PI(2))); Vwk[Cv].Cy2 := MinL(ScrH - 1, MaxL(PI(1), PI(3)));
          End;
    130 : Begin
            SetIO(0, 1);
            S := 'Syst'#138'me 8 x 16';
            For I := 1 To 32 Do
              If I <= Length(S) Then SetIO(I, Ord(S[I])) Else SetIO(I, 0);
            SetCO(4, 33);
          End;
    131 : Begin
            SetIO(0, 0); SetIO(1, 255);
            Y := FontH(Vwk[Cv].THeight >= 13);
            SetPO(0, 8); SetPO(1, Y - Vwk[Cv].THeight - 1); SetPO(2, 0); SetPO(3, 1);
            SetPO(4, 0); SetPO(5, Y Div 4); SetPO(6, 0); SetPO(7, 1);
            SetPO(8, 0); SetPO(9, Vwk[Cv].THeight); SetCO(2, 5); SetCO(4, 2);
          End;
  Else
    Log('VDI : fonction non prise en charge ' + IStr(Op));
  End;
  If (Op = 6) Or (Op = 7) Or (Op = 8) Or (Op = 9) Or (Op = 11) Or (Op = 103) Or (Op = 109) Or (Op = 114) Or (Op = 121) Then
    MsDirty := True;
End;

{ ==================================================================== }
{ Line-A (A000 a A00F)                                                  }
{ ==================================================================== }

Function LaW(O : LongInt) : LongInt; Begin LaW := SRWs(LA + O); End;

Function LaColor : LongInt;
Var C, P : LongInt;
Begin
  C := 0;
  For P := 0 To 3 Do
    If LaW(24 + P * 2) <> 0 Then C := C Or (1 Shl P);
  LaColor := C;
End;

Function LaMode : LongInt;
Begin
  LaMode := MaxL(0, MinL(3, LaW(36))) + 1;
End;

Procedure LaClip;
Begin
  SurfScreen;
  If LaW(54) <> 0 Then ClipSet(LaW(56), LaW(58), LaW(60), LaW(62)) Else ClipFull;
End;

Procedure LaPattern;
Var I, Pp, Pm : LongInt;
Begin
  Pp := SRL(LA + 46); Pm := LaW(50) And 15;
  If Pp = 0 Then PatSolid
  Else
    For I := 0 To 15 Do CurPat[I] := SRW(Pp + (I And Pm) * 2);
End;

Var
  LaSprDraw : Boolean;

{ A00D : dessine un sprite (D0, D1 : position ; A0 : definition ; A2 : sauvegarde) }
Procedure LaDrawSprite;
Var X, Y, Df, Sv, Hx, Hy, Fmt, Bg, Fg, Rw, Cl, P, A, Bx, Mk, Dt, B, Pv : LongInt;
Begin
  X := Sx16(R[0]); Y := Sx16(R[1]); Df := R[8]; Sv := R[10];
  Hx := SRWs(Df); Hy := SRWs(Df + 2); Fmt := SRWs(Df + 4); Bg := SRWs(Df + 6); Fg := SRWs(Df + 8);
  X := X - Hx; Y := Y - Hy;
  SurfScreen; ClipFull;
  Bx := (X Div 16) * 16;
  If X < 0 Then Bx := ((X - 15) Div 16) * 16;
  { sauvegarde : mot 0 hauteur, long 2 x, long 6 y, puis 2 colonnes x 16 lignes x plans }
  SWW(Sv, 16); SWL(Sv + 2, Bx); SWL(Sv + 6, Y); SWW(Sv + 10, 1);
  For Rw := 0 To 15 Do
    For Cl := 0 To 1 Do
      For P := 0 To DPlanes - 1 Do
      Begin
        A := Sv + 12 + ((Rw * 2 + Cl) * DPlanes + P) * 2;
        If (Y + Rw >= 0) And (Y + Rw < DH) And (Bx + Cl * 16 >= 0) And (Bx + Cl * 16 < DW) Then
          SWW(A, SRW(DBase + (Y + Rw) * DBpl + ((Bx + Cl * 16) Shr 4) * DPlanes * 2 + P * 2))
        Else SWW(A, 0);
      End;
  For Rw := 0 To 15 Do
  Begin
    Mk := SRW(Df + 10 + Rw * 4); Dt := SRW(Df + 12 + Rw * 4);
    For B := 0 To 15 Do
    Begin
      If (X + B < 0) Or (X + B >= DW) Or (Y + Rw < 0) Or (Y + Rw >= DH) Then Continue;
      Pv := $8000 Shr B;
      If (Mk And Pv) <> 0 Then PixPut(X + B, Y + Rw, Bg, 0);
      If (Dt And Pv) <> 0 Then
      Begin
        If Fmt = -1 Then PixPut(X + B, Y + Rw, 0, 1) Else PixPut(X + B, Y + Rw, Fg, 0);
      End;
    End;
  End;
End;

Procedure LaUndrawSprite;
Var Sv, Bx, Y, Rw, Cl, P, A : LongInt;
Begin
  Sv := R[10];
  If SRW(Sv + 10) = 0 Then Exit;
  SurfScreen;
  Bx := SRL(Sv + 2); Y := SRL(Sv + 6);
  For Rw := 0 To 15 Do
    For Cl := 0 To 1 Do
      If (Y + Rw >= 0) And (Y + Rw < DH) And (Bx + Cl * 16 >= 0) And (Bx + Cl * 16 < DW) Then
        For P := 0 To DPlanes - 1 Do
        Begin
          A := Sv + 12 + ((Rw * 2 + Cl) * DPlanes + P) * 2;
          SWW(DBase + (Y + Rw) * DBpl + ((Bx + Cl * 16) Shr 4) * DPlanes * 2 + P * 2, SRW(A));
        End;
  SWW(Sv + 10, 0);
End;

{ A007 : bit-blt (A6 : bloc de parametres) }
Procedure LaBitBlt;
Var Pb, W, H, Np, Fg, Bg, Sx, Sy, Sf, Snw, Snl, Snp, Dx, Dy, Df, Dnw, Dnl, Dnp : LongInt;
    X, Y, P, Op, Sb, Db, V, Sa, Da, Pa, Pnl, Pnp, Pm, Pw : LongInt;

  Function Bit(Base, Nw, Nl, Np2, Px, Py, Pl : LongInt) : LongInt;
  Var A : LongInt;
  Begin
    A := Base + Py * Nl + (Px Shr 4) * Nw + Pl * Np2 + ((Px Shr 3) And 1);
    If (A < 0) Or (A >= RamSize) Then Bit := 0
    Else Bit := (Ram^[A] Shr (7 - (Px And 7))) And 1;
  End;

Begin
  Pb := R[14];
  W := SRWs(Pb); H := SRWs(Pb + 2); Np := SRWs(Pb + 4); Fg := SRWs(Pb + 6); Bg := SRWs(Pb + 8);
  Sx := SRWs(Pb + 14); Sy := SRWs(Pb + 16); Sf := SRL(Pb + 18); Snw := SRWs(Pb + 22); Snl := SRWs(Pb + 24); Snp := SRWs(Pb + 26);
  Dx := SRWs(Pb + 28); Dy := SRWs(Pb + 30); Df := SRL(Pb + 32); Dnw := SRWs(Pb + 36); Dnl := SRWs(Pb + 38); Dnp := SRWs(Pb + 40);
  Pa := SRL(Pb + 42); Pnl := SRWs(Pb + 46); Pnp := SRWs(Pb + 48); Pm := SRWs(Pb + 50);
  If (W <= 0) Or (H <= 0) Or (Np <= 0) Then Exit;
  For P := 0 To MinL(Np, 4) - 1 Do
  Begin
    Op := SRB(Pb + 10 + ((Fg Shr P) And 1) * 2 + ((Bg Shr P) And 1)) And 15;
    For Y := 0 To H - 1 Do
    Begin
      If Pa <> 0 Then Pw := SRW(Pa + ((Dy + Y) And Pm) * Pnl + P * Pnp) Else Pw := $FFFF;
      For X := 0 To W - 1 Do
      Begin
        If Sf <> 0 Then Sb := Bit(Sf, Snw, Snl, Snp, Sx + X, Sy + Y, P) Else Sb := 0;
        If Pa <> 0 Then Sb := Sb And ((Pw Shr (15 - ((Dx + X) And 15))) And 1);
        Db := Bit(Df, Dnw, Dnl, Dnp, Dx + X, Dy + Y, P);
        V := LogicOp(Op, Sb, Db);
        If V <> Db Then
        Begin
          Da := Df + (Dy + Y) * Dnl + ((Dx + X) Shr 4) * Dnw + P * Dnp + (((Dx + X) Shr 3) And 1);
          If (Da >= $800) And (Da < RamSize) Then Ram^[Da] := Ram^[Da] Xor ($80 Shr ((Dx + X) And 7));
        End;
      End;
    End;
  End;
  Sa := 0;
End;

{ A008 : texte par bloc (police dans FBASE) }
Procedure LaTextBlt;
Var Fb, Fw, Sx, Sy, Dx, Dy, W, H, Fg, Bg, Md, X, Y, B : LongInt;
Begin
  LaClip;
  Fb := SRL(LA + 84); Fw := LaW(88);
  Sx := LaW(72); Sy := LaW(74); Dx := LaW(76); Dy := LaW(78); W := LaW(80); H := LaW(82);
  Fg := LaW(106); Bg := LaW(114); Md := LaMode;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      If (Dx + X < ClX1) Or (Dx + X > ClX2) Or (Dy + Y < ClY1) Or (Dy + Y > ClY2) Then Continue;
      B := (SRB(Fb + (Sy + Y) * Fw + ((Sx + X) Shr 3)) Shr (7 - ((Sx + X) And 7))) And 1;
      If Md = 1 Then
      Begin
        If B <> 0 Then PixPut(Dx + X, Dy + Y, Fg, 0) Else PixPut(Dx + X, Dy + Y, Bg, 0);
      End
      Else PixMode(Dx + X, Dy + Y, B, Fg, Md);
    End;
  SWW(LA + 76, Dx + W);
End;

Procedure LineAFn(N : LongInt);
Var Fg, I, Sv, Svi, Svp, Svo, Svpo, Cnt : LongInt;
Begin
  Case N Of
    0 : Begin
          R[0] := LA; R[8] := LA;
          R[9] := RomAdr(RO_FPTR); R[10] := RomAdr(RO_LATAB);
        End;
    1 : Begin
          SurfScreen; ClipFull;
          PixPut(SRWs(SRL(LA + 12)), SRWs(SRL(LA + 12) + 2), SRWs(SRL(LA + 8)), 0);
        End;
    2 : Begin
          SurfScreen;
          R[0] := PixGet(SRWs(SRL(LA + 12)), SRWs(SRL(LA + 12) + 2));
        End;
    3 : Begin
          SurfScreen; ClipFull;
          LineRaw(LaW(38), LaW(40), LaW(42), LaW(44), LaColor, LaMode, LaW(34) And $FFFF, LaW(32) <> 0);
        End;
    4 : Begin
          SurfScreen; ClipFull;
          LaPattern;
          Span(LaW(38), LaW(42), LaW(40), -1, LaColor, LaMode);
        End;
    5 : Begin
          LaClip;
          LaPattern;
          FillRect(LaW(38), LaW(40), LaW(42), LaW(44), LaColor, LaMode);
        End;
    6 : Begin
          LaClip;
          LaPattern;
          Cnt := SRWs(SRL(LA + 4) + 2);
          If Cnt > MaxPts - 1 Then Cnt := MaxPts - 1;
          For I := 0 To Cnt - 1 Do
          Begin
            PtX[I] := SRWs(SRL(LA + 12) + I * 4); PtY[I] := SRWs(SRL(LA + 12) + I * 4 + 2);
          End;
          ClY1 := MaxL(ClY1, LaW(40)); ClY2 := MinL(ClY2, LaW(40));
          PolyFill(Cnt, LaColor, LaMode);
        End;
    7 : LaBitBlt;
    8 : LaTextBlt;
    9 : MouseShow(SRWs(SRL(LA + 8)) = 0);
    10 : MouseHide;
    11 : ReadForm(SRL(LA + 8));
    12 : LaUndrawSprite;
    13 : LaDrawSprite;
    14 : Begin
           Svi := VIin; Svp := VPin; Sv := VCtl; Svo := VIout; Svpo := VPout;
           VCtl := SRL(LA + 4); VIin := SRL(LA + 8); VPin := SRL(LA + 12);
           Cv := 1;
           If Not Vwk[1].Used Then VwkDefaults(1);
           VdiCopy(LaW(116) <> 0);
           VCtl := Sv; VIin := Svi; VPin := Svp; VIout := Svo; VPout := Svpo;
         End;
    15 : Begin
           LaClip;
           LaPattern;
           Fg := SRWs(SRL(LA + 8));
           SeedFill(SRWs(SRL(LA + 12)), SRWs(SRL(LA + 12) + 2), Fg, LaColor, LaMode);
         End;
  End;
  MsDirty := True;
End;

{ exception de la ligne A : le PC empile designe l'instruction }
Procedure HLineA;
Var Pc, Op : LongInt;
Begin
  Pc := SRL(R[15] + 2);
  Op := SRW(Pc);
  SWL(R[15] + 2, Pc + 2);
  LineAFn(Op And 15);
End;

{ ==================================================================== }
{ AES : objets (OBJECT, TEDINFO, ICONBLK, BITBLK), dessin et ressources }
{ ==================================================================== }
{ Les arbres d'objets sont dans la memoire du ST : les programmes du ST
  et le bureau (ecrit en Pascal, cote hote) les dessinent avec le meme
  code. OBJECT : 24 octets (suivant, premier, dernier, type, drapeaux,
  etat, spec, x, y, largeur, hauteur). }

Const
  G_BOX = 20; G_TEXT = 21; G_BOXTEXT = 22; G_IMAGE = 23; G_PROGDEF = 24; G_IBOX = 25;
  G_BUTTON = 26; G_BOXCHAR = 27; G_STRING = 28; G_FTEXT = 29; G_FBOXTEXT = 30;
  G_ICON = 31; G_TITLE = 32;
  OF_SELECTABLE = 1; OF_DEFAULT = 2; OF_EXIT = 4; OF_EDITABLE = 8; OF_RBUTTON = 16;
  OF_LASTOB = 32; OF_TOUCHEXIT = 64; OF_HIDETREE = 128; OF_INDIRECT = 256;
  OS_SELECTED = 1; OS_CROSSED = 2; OS_CHECKED = 4; OS_DISABLED = 8; OS_OUTLINED = 16;
  OS_SHADOWED = 32;
  NIL_OB = -1;

Var
  GlWChar, GlHChar, GlWBox, GlHBox : LongInt;
  DeskX, DeskY, DeskW, DeskH : LongInt;
  AesMemTop, AesMemEnd : LongInt;
  AesScr : LongInt;                    { zone de travail de l'AES (PARMBLK, chaines) }
  AcX1, AcY1, AcX2, AcY2 : LongInt;    { decoupage du dessin de l'AES }

{ ---- memoire de l'AES (dans la memoire du ST) ---- }

Function AesMem(N : LongInt) : LongInt;
Var I : LongInt;
Begin
  N := (N + 3) And Not 3;
  If AesMemTop + N > AesMemEnd Then
  Begin
    Log('AES : memoire epuisee');
    AesMem := AesScr + 512;
    Exit;
  End;
  AesMem := AesMemTop;
  For I := 0 To N - 1 Do Ram^[AesMemTop + I] := 0;
  AesMemTop := AesMemTop + N;
End;

Function AesStr(S : String) : LongInt;
Var A : LongInt;
Begin
  A := AesMem(Length(S) + 1);
  SPutZ(A, S);
  AesStr := A;
End;

{ ---- champs d'un objet ---- }

Function OA(T, N : LongInt) : LongInt; Begin OA := T + N * 24; End;
Function ONext(T, N : LongInt) : LongInt; Begin ONext := SRWs(T + N * 24); End;
Function OHead(T, N : LongInt) : LongInt; Begin OHead := SRWs(T + N * 24 + 2); End;
Function OTail(T, N : LongInt) : LongInt; Begin OTail := SRWs(T + N * 24 + 4); End;
Function OType(T, N : LongInt) : LongInt; Begin OType := SRW(T + N * 24 + 6) And $FF; End;
Function OFlags(T, N : LongInt) : LongInt; Begin OFlags := SRW(T + N * 24 + 8); End;
Function OState(T, N : LongInt) : LongInt; Begin OState := SRW(T + N * 24 + 10); End;
Function OX(T, N : LongInt) : LongInt; Begin OX := SRWs(T + N * 24 + 16); End;
Function OY(T, N : LongInt) : LongInt; Begin OY := SRWs(T + N * 24 + 18); End;
Function OW(T, N : LongInt) : LongInt; Begin OW := SRWs(T + N * 24 + 20); End;
Function OH(T, N : LongInt) : LongInt; Begin OH := SRWs(T + N * 24 + 22); End;
Procedure SetOState(T, N, V : LongInt); Begin SWW(T + N * 24 + 10, V); End;
Procedure SetOFlags(T, N, V : LongInt); Begin SWW(T + N * 24 + 8, V); End;

Function OSpec(T, N : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := SRL(T + N * 24 + 12);
  If (OFlags(T, N) And OF_INDIRECT) <> 0 Then S := SRL(S);
  OSpec := S;
End;

Procedure SetOSpec(T, N, V : LongInt);
Begin
  If (OFlags(T, N) And OF_INDIRECT) <> 0 Then SWL(SRL(T + N * 24 + 12), V)
  Else SWL(T + N * 24 + 12, V);
End;

Function ObjParent(T, N : LongInt) : LongInt;
Var Last, G : LongInt;
Begin
  ObjParent := NIL_OB;
  If N <= 0 Then Exit;
  G := 0;
  Repeat
    Last := N;
    N := ONext(T, N);
    Inc(G);
    If (N < 0) Or (G > 2000) Then Exit;
  Until OTail(T, N) = Last;
  ObjParent := N;
End;

Procedure ObjOffset(T, N : LongInt; Var X, Y : LongInt);
Var G : LongInt;
Begin
  X := 0; Y := 0; G := 0;
  While (N >= 0) And (G < 200) Do
  Begin
    X := X + OX(T, N); Y := Y + OY(T, N);
    N := ObjParent(T, N);
    Inc(G);
  End;
End;

{ chaine C de la memoire du ST }
Function CStr(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If (A <= 0) Or (A >= RamSize + RomSize + RomBase) Then
  Begin
    CStr := '';
    Exit;
  End;
  While Length(S) < 250 Do
  Begin
    C := SRB(A);
    If C = 0 Then Break;
    S := S + Chr(C);
    Inc(A);
  End;
  CStr := S;
End;

{ ---- dessin de l'AES (ecran, decoupage AcX1..AcY2) ---- }

Procedure AClip(X, Y, W, H : LongInt);
Begin
  AcX1 := MaxL(0, X); AcY1 := MaxL(0, Y);
  AcX2 := MinL(ScrW - 1, X + W - 1); AcY2 := MinL(ScrH - 1, Y + H - 1);
End;

Procedure AClipFull;
Begin
  AcX1 := 0; AcY1 := 0; AcX2 := ScrW - 1; AcY2 := ScrH - 1;
End;

Procedure APrep;
Begin
  SurfScreen;
  ClX1 := AcX1; ClY1 := AcY1; ClX2 := AcX2; ClY2 := AcY2;
  MsDirty := True;
End;

Procedure ADensity(D : LongInt);
Var I : LongInt;
Begin
  D := D And 7;
  If D = 7 Then PatSolid
  Else If D = 0 Then For I := 0 To 15 Do CurPat[I] := 0
  Else For I := 0 To 15 Do CurPat[I] := PatTab[D - 1, I And 7];
End;

{ rectangle plein : motif 0 (vide = couleur 0) a 7 (plein) dans la couleur C }
Procedure ABar(X1, Y1, X2, Y2, Pat, C : LongInt);
Var Y : LongInt;
Begin
  APrep;
  If (Pat And 7) = 0 Then
  Begin
    SolidRect(X1, Y1, X2, Y2, 0, 1);
    Exit;
  End;
  ADensity(Pat);
  For Y := MaxL(Y1, ClY1) To MinL(Y2, ClY2) Do Span(X1, X2, Y, -1, PixOfVdi(C), 1);
End;

{ motif transparent (seuls les points du motif sont ecrits) }
Procedure ABarT(X1, Y1, X2, Y2, Pat, C : LongInt);
Var Y : LongInt;
Begin
  APrep;
  ADensity(Pat);
  For Y := MaxL(Y1, ClY1) To MinL(Y2, ClY2) Do Span(X1, X2, Y, -1, PixOfVdi(C), 2);
End;

Procedure AFrame(X, Y, W, H, Th, C : LongInt);
Var I, P : LongInt;
Begin
  APrep;
  P := PixOfVdi(C);
  If Th > 0 Then
    For I := 0 To Th - 1 Do FrameRect(X + I, Y + I, X + W - 1 - I, Y + H - 1 - I, P, 1)
  Else
    For I := 1 To -Th Do FrameRect(X - I, Y - I, X + W - 1 + I, Y + H - 1 + I, P, 1);
End;

Procedure AInvert(X1, Y1, X2, Y2 : LongInt);
Begin
  APrep;
  SolidRect(X1, Y1, X2, Y2, 0, 3);
End;

Procedure ALine(X1, Y1, X2, Y2, C : LongInt);
Begin
  APrep;
  LineRaw(X1, Y1, X2, Y2, PixOfVdi(C), 1, $FFFF, True);
End;

Procedure AText(X, Y : LongInt; S : String; Big : Boolean; C : LongInt; Opaque : Boolean);
Begin
  APrep;
  If Opaque Then SolidRect(X, Y, X + Length(S) * 8 - 1, Y + FontH(Big) - 1, 0, 1);
  TextAt(X, Y, S, Big, PixOfVdi(C), 2, 0);
End;

{ texte grise (etat DISABLED) : un point sur deux efface }
Procedure AGrey(X1, Y1, X2, Y2 : LongInt);
Var Y : LongInt;
Begin
  APrep;
  For Y := MaxL(Y1, ClY1) To MinL(Y2, ClY2) Do
    If Odd(Y) Then Span(X1, X2, Y, $AAAA, 0, 4)
    Else Span(X1, X2, Y, $5555, 0, 4);
End;

Function SysBig : Boolean;
Begin
  SysBig := GlHChar >= 16;
End;

{ ---- dessin d'un objet ---- }

Var
  PbAdr : LongInt;                     { PARMBLK des objets G_PROGDEF }

Function CallCpuRet(Adr, Arg : LongInt) : LongInt;
Var C : TCtx;
Begin
  CallCpuRet := 0;
  If (Adr = 0) Or AbortAll Then Exit;
  CtxSave(C);
  R[15] := (R[15] - 64) And Not 1;
  Push32(Arg);
  Push32(RomRet);
  PC := Adr;
  CpuStop := False;
  RunNested;
  CallCpuRet := R[0];
  CtxLoad(C);
End;

{ texte d'un champ (G_FTEXT) : le modele dont les '_' recoivent le texte }
Function FieldStr(Ted : LongInt) : String;
Var Tp, Tx, S : String; I, K : LongInt;
Begin
  Tx := CStr(SRL(Ted));
  Tp := CStr(SRL(Ted + 4));
  S := ''; K := 1;
  For I := 1 To Length(Tp) Do
    If Tp[I] = '_' Then
    Begin
      If K <= Length(Tx) Then S := S + Tx[K] Else S := S + '_';
      Inc(K);
    End
    Else S := S + Tp[I];
  FieldStr := S;
End;

Procedure ColorWord(Cw : LongInt; Var Fc, Tc, Opq, Pat, Ic : LongInt);
Begin
  Fc := (Cw Shr 12) And 15; Tc := (Cw Shr 8) And 15; Opq := (Cw Shr 7) And 1;
  Pat := (Cw Shr 4) And 7; Ic := Cw And 15;
End;

{ Clip : rectangle de decoupage courant (deja fixe dans AcX1..AcY2) }
Procedure DrawObj(T, N, X, Y : LongInt);
Var Typ, Fl, St, W, H, Spec, Th, Fc, Tc, Opq, Pat, Ic, Font, Just, Ted, Sh, Tx, Ty, Wi, Hi : LongInt;
    S : String; Big : Boolean; I, J, Ma, Da, Wb, Bm, Bd, Xi, Yi, Fg, Bg, Ch, Xt, Yt, Wt, Ht, P : LongInt;
    Ca : Array[0..3] Of LongInt;
Begin
  Typ := OType(T, N); Fl := OFlags(T, N); St := OState(T, N);
  W := OW(T, N); H := OH(T, N);
  Spec := OSpec(T, N);
  Th := 0; Fc := 1; Tc := 1; Opq := 0; Pat := 0; Ic := 0; Font := 3; Just := 0; Ted := 0;
  Big := SysBig;
  Case Typ Of
    G_BOX, G_IBOX, G_BOXCHAR :
      Begin
        Th := Sx8((Spec Shr 16) And $FF);
        ColorWord(Spec And $FFFF, Fc, Tc, Opq, Pat, Ic);
      End;
    G_TEXT, G_BOXTEXT, G_FTEXT, G_FBOXTEXT :
      Begin
        Ted := Spec;
        ColorWord(SRW(Ted + 18), Fc, Tc, Opq, Pat, Ic);
        Th := SRWs(Ted + 22);
        If (Th > 127) Or (Th < -128) Then Th := Sx8(Th And $FF);
        Just := SRW(Ted + 16); Font := SRW(Ted + 12);
        If Font = 5 Then Big := False;
      End;
    G_BUTTON :
      Begin
        Th := -1;
        If (Fl And OF_EXIT) <> 0 Then Dec(Th);
        If (Fl And OF_DEFAULT) <> 0 Then Dec(Th);
      End;
  End;
  { objet du programme }
  If Typ = G_PROGDEF Then
  Begin
    If PbAdr = 0 Then PbAdr := AesMem(32);
    SWL(PbAdr, T); SWW(PbAdr + 4, N); SWW(PbAdr + 6, St); SWW(PbAdr + 8, St);
    SWW(PbAdr + 10, X); SWW(PbAdr + 12, Y); SWW(PbAdr + 14, W); SWW(PbAdr + 16, H);
    SWW(PbAdr + 18, AcX1); SWW(PbAdr + 20, AcY1); SWW(PbAdr + 22, AcX2 - AcX1 + 1); SWW(PbAdr + 24, AcY2 - AcY1 + 1);
    SWL(PbAdr + 26, SRL(Spec + 4));
    St := CallCpuRet(SRL(Spec), PbAdr) And $FFFF;
    MsDirty := True;
  End;
  { ombre }
  If (St And OS_SHADOWED) <> 0 Then
  Begin
    Sh := MaxL(2, Abs(Th) * 2);
    If Th < 0 Then I := -Th Else I := 0;
    ABar(X + W + I, Y + Sh - I, X + W + I + Sh - 1, Y + H + I + Sh - 1, 7, Fc);
    ABar(X + Sh - I, Y + H + I, X + W + I + Sh - 1, Y + H + I + Sh - 1, 7, Fc);
  End;
  { fond }
  Case Typ Of
    G_BOX, G_BOXCHAR, G_BOXTEXT, G_FBOXTEXT : ABar(X, Y, X + W - 1, Y + H - 1, Pat, Ic);
    G_BUTTON : ABar(X, Y, X + W - 1, Y + H - 1, 0, 0);
    G_TEXT, G_FTEXT : If Opq <> 0 Then ABar(X, Y, X + W - 1, Y + H - 1, Pat, Ic);
  End;
  { contenu }
  Case Typ Of
    G_TEXT, G_BOXTEXT, G_FTEXT, G_FBOXTEXT :
      Begin
        If (Typ = G_FTEXT) Or (Typ = G_FBOXTEXT) Then S := FieldStr(Ted) Else S := CStr(SRL(Ted));
        Hi := FontH(Big); Wi := Length(S) * 8;
        Case Just Of
          1 : Tx := X + W - Wi;
          2 : Tx := X + (W - Wi) Div 2;
        Else
          Tx := X;
        End;
        Ty := Y + (H - Hi) Div 2;
        AText(Tx, Ty, S, Big, Tc, (Opq <> 0) And ((Typ = G_TEXT) Or (Typ = G_FTEXT)) And False);
      End;
    G_BUTTON :
      Begin
        S := CStr(Spec);
        AText(X + (W - Length(S) * 8) Div 2, Y + (H - FontH(Big)) Div 2, S, Big, 1, False);
      End;
    G_STRING, G_TITLE :
      Begin
        S := CStr(Spec);
        { un titre de menu est opaque : fond blanc sous le texte }
        If Typ = G_TITLE Then ABar(X, Y, X + W - 1, Y + H - 1, 0, 0);
        AText(X, Y + (H - FontH(Big)) Div 2, S, Big, 1, False);
      End;
    G_BOXCHAR :
      Begin
        S := Chr((Spec Shr 24) And $FF);
        AText(X + (W - 8) Div 2, Y + (H - FontH(Big)) Div 2, S, Big, Tc, False);
      End;
    G_IMAGE :
      Begin
        Da := SRL(Spec); Wb := SRWs(Spec + 4); Hi := SRWs(Spec + 6);
        Xi := SRWs(Spec + 8); Yi := SRWs(Spec + 10); Fg := PixOfVdi(SRW(Spec + 12) And 15);
        APrep;
        For J := 0 To Hi - 1 Do
          For I := 0 To Wb * 8 - 1 Do
            If (SRB(Da + J * Wb + (I Shr 3)) And ($80 Shr (I And 7))) <> 0 Then
              If (X + Xi + I >= ClX1) And (X + Xi + I <= ClX2) And (Y + Yi + J >= ClY1) And (Y + Yi + J <= ClY2) Then
                PixPut(X + Xi + I, Y + Yi + J, Fg, 0);
      End;
    G_ICON :
      Begin
        Ma := SRL(Spec); Da := SRL(Spec + 4);
        Ch := SRW(Spec + 12);
        Fg := PixOfVdi((Ch Shr 12) And 15); Bg := PixOfVdi((Ch Shr 8) And 15);
        If (St And OS_SELECTED) <> 0 Then Begin I := Fg; Fg := Bg; Bg := I; End;
        Xi := SRWs(Spec + 18); Yi := SRWs(Spec + 20); Wi := SRWs(Spec + 22); Hi := SRWs(Spec + 24);
        Wb := ((Wi + 15) Div 16) * 2;
        APrep;
        For J := 0 To Hi - 1 Do
          For I := 0 To Wi - 1 Do
          Begin
            P := J * Wb + (I Shr 3);
            Bm := SRB(Ma + P) And ($80 Shr (I And 7));
            Bd := SRB(Da + P) And ($80 Shr (I And 7));
            If (X + Xi + I < ClX1) Or (X + Xi + I > ClX2) Or (Y + Yi + J < ClY1) Or (Y + Yi + J > ClY2) Then Continue;
            If Bd <> 0 Then PixPut(X + Xi + I, Y + Yi + J, Fg, 0)
            Else If Bm <> 0 Then PixPut(X + Xi + I, Y + Yi + J, Bg, 0);
          End;
        S := CStr(SRL(Spec + 8));
        Xt := SRWs(Spec + 26); Yt := SRWs(Spec + 28); Wt := SRWs(Spec + 30); Ht := SRWs(Spec + 32);
        If (Wt > 0) And (Ht > 0) Then
        Begin
          If (St And OS_SELECTED) <> 0 Then ABar(X + Xt, Y + Yt, X + Xt + Wt - 1, Y + Yt + Ht - 1, 7, 1)
          Else ABar(X + Xt, Y + Yt, X + Xt + Wt - 1, Y + Yt + Ht - 1, 0, 0);
          If Length(S) * 8 > Wt Then S := Copy(S, 1, Wt Div 8);
          APrep;
          If (St And OS_SELECTED) <> 0 Then I := 0 Else I := PixOfVdi(1);
          TextAt(X + Xt + (Wt - Length(S) * 8) Div 2, Y + Yt + (Ht - 8) Div 2, S, False, I, 2, 0);
        End;
        If (Ch And $FF) <> 0 Then
        Begin
          APrep;
          TextAt(X + Xi + SRWs(Spec + 14), Y + Yi + SRWs(Spec + 16), Chr(Ch And $FF), False, Fg, 2, 0);
        End;
        St := St And Not OS_SELECTED;
      End;
  End;
  { cadre }
  If (Th <> 0) And (Typ <> G_STRING) And (Typ <> G_TITLE) And (Typ <> G_ICON) And (Typ <> G_IMAGE) Then
    AFrame(X, Y, W, H, Th, Fc);
  { etats }
  If (St And OS_CHECKED) <> 0 Then
  Begin
    APrep;
    TextAt(X + 2, Y + (H - FontH(Big)) Div 2, #8, Big, PixOfVdi(1), 2, 0);
  End;
  If (St And OS_CROSSED) <> 0 Then
  Begin
    ALine(X, Y, X + W - 1, Y + H - 1, 0);
    ALine(X, Y + H - 1, X + W - 1, Y, 0);
  End;
  If (St And OS_SELECTED) <> 0 Then
  Begin
    If Th > 0 Then AInvert(X + Th, Y + Th, X + W - 1 - Th, Y + H - 1 - Th)
    Else If Typ <> G_IBOX Then AInvert(X, Y, X + W - 1, Y + H - 1)
    Else AInvert(X, Y, X + W - 1, Y + H - 1);
  End;
  If (St And OS_DISABLED) <> 0 Then AGrey(X, Y, X + W - 1, Y + H - 1);
  If (St And OS_OUTLINED) <> 0 Then
  Begin
    APrep;
    If Th < 0 Then I := -Th Else I := 0;
    FrameRect(X - I - 3, Y - I - 3, X + W - 1 + I + 3, Y + H - 1 + I + 3, PixOfVdi(1), 1);
    FrameRect(X - I - 2, Y - I - 2, X + W + I + 1, Y + H + I + 1, 0, 1);
    FrameRect(X - I - 1, Y - I - 1, X + W + I, Y + H + I, 0, 1);
  End;
  If Ca[0] = 0 Then ;
End;

{ dessine l'arbre T depuis Start jusqu'a la profondeur Depth, dans le
  rectangle de decoupage (Cx, Cy, Cw, Ch) }
Procedure ObjDraw(T, Start, Depth, Cx, Cy, Cw, Ch : LongInt);
Var Px, Py, Par : LongInt;

  Procedure Walk(N, Bx, By, D : LongInt);
  Var C, X, Y, G : LongInt;
  Begin
    If (OFlags(T, N) And OF_HIDETREE) <> 0 Then Exit;
    X := Bx + OX(T, N); Y := By + OY(T, N);
    DrawObj(T, N, X, Y);
    If D >= Depth Then Exit;
    C := OHead(T, N); G := 0;
    While (C >= 0) And (C <> N) And (G < 1000) Do
    Begin
      AClip(Cx, Cy, Cw, Ch);
      Walk(C, X, Y, D + 1);
      C := ONext(T, C);
      Inc(G);
    End;
  End;

Begin
  If T = 0 Then Exit;
  AClip(Cx, Cy, Cw, Ch);
  If (AcX1 > AcX2) Or (AcY1 > AcY2) Then Exit;
  Par := ObjParent(T, Start);
  If Par >= 0 Then ObjOffset(T, Par, Px, Py) Else Begin Px := 0; Py := 0; End;
  Walk(Start, Px, Py, 0);
End;

{ objet le plus profond sous (Mx, My) ; -1 si aucun }
Function ObjFind(T, Start, Depth, Mx, My : LongInt) : LongInt;
Var Px, Py, Res, Par : LongInt;

  Procedure Walk(N, Bx, By, D : LongInt);
  Var C, X, Y, G : LongInt;
  Begin
    If (OFlags(T, N) And OF_HIDETREE) <> 0 Then Exit;
    X := Bx + OX(T, N); Y := By + OY(T, N);
    If (Mx < X) Or (My < Y) Or (Mx >= X + OW(T, N)) Or (My >= Y + OH(T, N)) Then Exit;
    Res := N;
    If D >= Depth Then Exit;
    C := OHead(T, N); G := 0;
    While (C >= 0) And (C <> N) And (G < 1000) Do
    Begin
      Walk(C, X, Y, D + 1);
      C := ONext(T, C);
      Inc(G);
    End;
  End;

Begin
  Res := -1;
  Par := ObjParent(T, Start);
  If Par >= 0 Then ObjOffset(T, Par, Px, Py) Else Begin Px := 0; Py := 0; End;
  If T <> 0 Then Walk(Start, Px, Py, 0);
  ObjFind := Res;
End;

{ objc_change. Comme le GEM : quand seul l'etat SELECTED change, la
  zone de l'objet est inversee (ou exclusif) au lieu d'etre redessinee ;
  un objet transparent (G_STRING, G_IBOX, G_IMAGE, texte sans fond) ne
  repeint pas son fond, si bien qu'un simple redessin le laissait noir
  quand il etait deselectionne. }
Procedure ObjChange(T, N, Cx, Cy, Cw, Ch, NewSt : LongInt; Redraw : Boolean);
Var X, Y, Old, Typ, Th, Ted : LongInt;
Begin
  Old := OState(T, N);
  SetOState(T, N, NewSt);
  If Redraw Then
  Begin
    ObjOffset(T, N, X, Y);
    AClip(Cx, Cy, Cw, Ch);
    Typ := OType(T, N);
    If ((Old Xor NewSt) And $FFFF) = OS_SELECTED Then
      If (Typ = G_STRING) Or (Typ = G_IBOX) Or (Typ = G_IMAGE) Or (Typ = G_TEXT) Or (Typ = G_FTEXT) Then
      Begin
        { meme rectangle que l'inversion de DrawObj }
        Th := 0;
        If Typ = G_IBOX Then Th := Sx8((OSpec(T, N) Shr 16) And $FF);
        If (Typ = G_TEXT) Or (Typ = G_FTEXT) Then
        Begin
          Ted := OSpec(T, N);
          Th := SRWs(Ted + 22);
          If (Th > 127) Or (Th < -128) Then Th := Sx8(Th And $FF);
        End;
        If Th > 0 Then AInvert(X + Th, Y + Th, X + OW(T, N) - 1 - Th, Y + OH(T, N) - 1 - Th)
        Else AInvert(X, Y, X + OW(T, N) - 1, Y + OH(T, N) - 1);
        Exit;
      End;
    { meme etat qu'avant pour un objet transparent selectionne : rien a
      redessiner (un second dessin inverserait le texte deja inverse) }
    If (Old = NewSt) And ((NewSt And OS_SELECTED) <> 0) And
       ((Typ = G_STRING) Or (Typ = G_IBOX) Or (Typ = G_IMAGE)) Then Exit;
    DrawObj(T, N, X, Y);
  End;
End;

Procedure ObjAdd(T, Par, Ch : LongInt);
Begin
  SWW(OA(T, Ch), Par);
  If OHead(T, Par) < 0 Then
  Begin
    SWW(OA(T, Par) + 2, Ch);
  End
  Else SWW(OA(T, OTail(T, Par)), Ch);
  SWW(OA(T, Par) + 4, Ch);
End;

Procedure ObjDelete(T, N : LongInt);
Var Par, C, Prev : LongInt;
Begin
  Par := ObjParent(T, N);
  If Par < 0 Then Exit;
  If OHead(T, Par) = N Then
  Begin
    If OTail(T, Par) = N Then
    Begin
      SWW(OA(T, Par) + 2, -1); SWW(OA(T, Par) + 4, -1);
    End
    Else SWW(OA(T, Par) + 2, ONext(T, N));
  End
  Else
  Begin
    C := OHead(T, Par); Prev := -1;
    While (C >= 0) And (C <> N) And (C <> Par) Do Begin Prev := C; C := ONext(T, C); End;
    If Prev >= 0 Then
    Begin
      SWW(OA(T, Prev), ONext(T, N));
      If OTail(T, Par) = N Then SWW(OA(T, Par) + 4, Prev);
    End;
  End;
End;

Procedure ObjOrder(T, N, Pos : LongInt);
Var Par, C, I, Prev : LongInt;
Begin
  Par := ObjParent(T, N);
  If Par < 0 Then Exit;
  ObjDelete(T, N);
  If (Pos < 0) Or (OHead(T, Par) < 0) Then
  Begin
    ObjAdd(T, Par, N);
    Exit;
  End;
  If Pos = 0 Then
  Begin
    SWW(OA(T, N), OHead(T, Par));
    SWW(OA(T, Par) + 2, N);
    Exit;
  End;
  C := OHead(T, Par); I := 0; Prev := -1;
  While (C <> Par) And (I < Pos) Do Begin Prev := C; C := ONext(T, C); Inc(I); End;
  If C = Par Then ObjAdd(T, Par, N)
  Else
  Begin
    SWW(OA(T, N), C);
    SWW(OA(T, Prev), N);
  End;
End;

{ ---- edition des champs (objc_edit) ---- }

Function EdSlots(Ted : LongInt) : LongInt;
Var Tp : String; I, N : LongInt;
Begin
  Tp := CStr(SRL(Ted + 4)); N := 0;
  For I := 1 To Length(Tp) Do If Tp[I] = '_' Then Inc(N);
  EdSlots := N;
End;

Function EdValid(Ted, Idx : LongInt; Var C : LongInt) : Boolean;
Var V : String; Vc : Char; Ch : Char;
Begin
  V := CStr(SRL(Ted + 8));
  If V = '' Then Vc := 'X'
  Else If Idx + 1 <= Length(V) Then Vc := V[Idx + 1] Else Vc := V[Length(V)];
  Ch := Chr(C And 255);
  EdValid := False;
  Case Vc Of
    '9' : EdValid := Ch In ['0'..'9'];
    'A' : Begin
            If Ch In ['a'..'z'] Then Ch := Chr(Ord(Ch) - 32);
            EdValid := Ch In ['A'..'Z', ' '];
          End;
    'a' : EdValid := Ch In ['A'..'Z', 'a'..'z', ' ', #128..#255];
    'N' : Begin
            If Ch In ['a'..'z'] Then Ch := Chr(Ord(Ch) - 32);
            EdValid := Ch In ['A'..'Z', '0'..'9', ' '];
          End;
    'n' : EdValid := Ch In ['A'..'Z', 'a'..'z', '0'..'9', ' ', #128..#255];
    'F' : Begin
            If Ch In ['a'..'z'] Then Ch := Chr(Ord(Ch) - 32);
            EdValid := Ch In ['A'..'Z', '0'..'9', '_', '-', '!', '#', '$', '%', '&', '(', ')', '@', '^', '~', ':', '?', '*'];
          End;
    'P', 'p' :
          Begin
            If Ch In ['a'..'z'] Then Ch := Chr(Ord(Ch) - 32);
            EdValid := (Ch In ['A'..'Z', '0'..'9', '_', '-', '\', ':', '.', '!', '#', '$', '%', '&', '(', ')', '@']) Or
                       ((Vc = 'P') And (Ch In ['*', '?']));
          End;
  Else
    EdValid := Ch >= ' ';
  End;
  C := Ord(Ch);
End;

{ position (pixels) du curseur pour l'indice Idx du texte }
Procedure EdCurXY(T, N, Idx : LongInt; Var Cx, Cy : LongInt);
Var Ted, X, Y, I, K, Wi, Hi, Just : LongInt; Tp : String; Big : Boolean;
Begin
  Ted := OSpec(T, N);
  ObjOffset(T, N, X, Y);
  Tp := CStr(SRL(Ted + 4));
  Big := SysBig;
  If SRW(Ted + 12) = 5 Then Big := False;
  Wi := Length(Tp) * 8; Hi := FontH(Big);
  Just := SRW(Ted + 16);
  Case Just Of
    1 : X := X + OW(T, N) - Wi;
    2 : X := X + (OW(T, N) - Wi) Div 2;
  End;
  K := 0; Cx := X + Length(Tp) * 8;
  For I := 1 To Length(Tp) Do
    If Tp[I] = '_' Then
    Begin
      If K = Idx Then
      Begin
        Cx := X + (I - 1) * 8;
        Break;
      End;
      Inc(K);
    End;
  If (K < Idx) Or (Idx >= EdSlots(Ted)) Then
  Begin
    { apres le dernier caractere : juste apres le dernier '_' }
    I := Length(Tp);
    While (I > 0) And (Tp[I] <> '_') Do Dec(I);
    If Idx >= EdSlots(Ted) Then Cx := X + I * 8;
  End;
  Cy := Y + (OH(T, N) - Hi) Div 2;
End;

Procedure EdCursor(T, N, Idx : LongInt);
Var Cx, Cy, Ted, Hi : LongInt;
Begin
  Ted := OSpec(T, N);
  EdCurXY(T, N, Idx, Cx, Cy);
  If SRW(Ted + 12) = 5 Then Hi := 8 Else Hi := GlHChar;
  AClipFull;
  APrep;
  SolidRect(Cx, Cy - 1, Cx, Cy + Hi, 0, 3);
End;

Procedure EdRedraw(T, N : LongInt);
Var X, Y : LongInt;
Begin
  ObjOffset(T, N, X, Y);
  AClipFull;
  DrawObj(T, N, X, Y);
End;

{ caractere litteral du modele apres le curseur (ex. '.' d'un nom de
  fichier) : comme le GEM, on complete le texte d'espaces jusqu'a lui }
Function EdJump(Ted, C : LongInt; Var Tx : String; Var Idx : LongInt) : Boolean;
Var Tp : String; I, K : LongInt;
Begin
  EdJump := False;
  Tp := CStr(SRL(Ted + 4));
  K := 0;
  For I := 1 To Length(Tp) Do
    If Tp[I] = '_' Then Inc(K)
    Else If (K >= Idx) And (K > 0) And (Ord(Tp[I]) = C) Then
    Begin
      If Length(Tx) > K Then Exit;
      While Length(Tx) < K Do Tx := Tx + ' ';
      Idx := K;
      EdJump := True;
      Exit;
    End;
End;

{ une touche dans le champ N ; Idx : position ; rend True si traitee }
Function EdKey(T, N, Key : LongInt; Var Idx : LongInt) : Boolean;
Var Ted, Mx, Sc, C, L : LongInt; Tx : String;
Begin
  EdKey := True;
  Ted := OSpec(T, N);
  Tx := CStr(SRL(Ted));
  Mx := EdSlots(Ted);
  L := MaxL(0, SRWs(Ted + 24) - 1);
  If (L > 0) And (Mx > L) Then Mx := L;
  Sc := (Key Shr 8) And $FF; C := Key And $FF;
  If Idx > Length(Tx) Then Idx := Length(Tx);
  If C = 8 Then
  Begin
    If Idx > 0 Then
    Begin
      Delete(Tx, Idx, 1);
      Dec(Idx);
    End;
  End
  Else If (C = 127) Or (Sc = $53) Then
  Begin
    If Idx < Length(Tx) Then Delete(Tx, Idx + 1, 1);
  End
  Else If C = 27 Then
  Begin
    Tx := ''; Idx := 0;
  End
  Else If (Sc = $4B) And (C = 0) Then
  Begin
    If Idx > 0 Then Dec(Idx);
  End
  Else If (Sc = $4D) And (C = 0) Then
  Begin
    If Idx < Length(Tx) Then Inc(Idx);
  End
  Else If (C >= 32) And EdJump(Ted, C, Tx, Idx) Then
  Begin
    { saut au separateur du modele : le texte est complete d'espaces }
  End
  Else If C >= 32 Then
  Begin
    If Not EdValid(Ted, Idx, C) Then
    Begin
      { saut au separateur du modele (ex. '.' d'un nom de fichier) }
      EdKey := True;
      Exit;
    End;
    If Length(Tx) < Mx Then
    Begin
      Insert(Chr(C), Tx, Idx + 1);
      Inc(Idx);
    End
    Else If Idx < Mx Then
    Begin
      Tx[Idx + 1] := Chr(C);
      Inc(Idx);
    End;
  End
  Else
  Begin
    EdKey := False;
    Exit;
  End;
  SPutZ(SRL(Ted), Tx);
End;

{ ---- ressources (.RSC) ---- }

Procedure ObFix(T, N : LongInt);
Var I, V, Lo, Hi, Cs : LongInt;
Begin
  For I := 0 To 3 Do
  Begin
    V := SRW(T + N * 24 + 16 + I * 2);
    Lo := V And $FF; Hi := (V Shr 8) And $FF;
    If (I And 1) = 0 Then Cs := GlWChar Else Cs := GlHChar;
    V := Lo * Cs + Sx8(Hi);
    { la valeur 80 caracteres en largeur = tout l'ecran }
    If (I = 2) And (Lo = 80) Then V := ScrW + Sx8(Hi);
    SWW(T + N * 24 + 16 + I * 2, V);
  End;
End;

Type
  TRsc = Record
    Base, Size : LongInt;
    NObs, NTree, NTed, NIco, NBit, NFrStr, NFrImg : LongInt;
    ObO, TedO, IcoO, BitO, FrStrO, FrImgO, TrO : LongInt;
  End;

Procedure RscInfo(A : LongInt; Var R : TRsc);
Begin
  R.Base := A;
  R.ObO := A + SRW(A + 2); R.TedO := A + SRW(A + 4); R.IcoO := A + SRW(A + 6);
  R.BitO := A + SRW(A + 8); R.FrStrO := A + SRW(A + 10); R.FrImgO := A + SRW(A + 16);
  R.TrO := A + SRW(A + 18);
  R.NObs := SRW(A + 20); R.NTree := SRW(A + 22); R.NTed := SRW(A + 24); R.NIco := SRW(A + 26);
  R.NBit := SRW(A + 28); R.NFrStr := SRW(A + 30); R.NFrImg := SRW(A + 32);
  R.Size := SRW(A + 34);
End;

{ relocalise une ressource chargee a l'adresse A }
Procedure RscFix(A : LongInt);
Var R : TRsc; I, O, T : LongInt;
Begin
  RscInfo(A, R);
  For I := 0 To R.NTree - 1 Do SWL(R.TrO + I * 4, SRL(R.TrO + I * 4) + A);
  For I := 0 To R.NFrStr - 1 Do SWL(R.FrStrO + I * 4, SRL(R.FrStrO + I * 4) + A);
  For I := 0 To R.NFrImg - 1 Do SWL(R.FrImgO + I * 4, SRL(R.FrImgO + I * 4) + A);
  For I := 0 To R.NTed - 1 Do
  Begin
    O := R.TedO + I * 28;
    SWL(O, SRL(O) + A); SWL(O + 4, SRL(O + 4) + A); SWL(O + 8, SRL(O + 8) + A);
  End;
  For I := 0 To R.NIco - 1 Do
  Begin
    O := R.IcoO + I * 34;
    SWL(O, SRL(O) + A); SWL(O + 4, SRL(O + 4) + A); SWL(O + 8, SRL(O + 8) + A);
  End;
  For I := 0 To R.NBit - 1 Do
  Begin
    O := R.BitO + I * 14;
    SWL(O, SRL(O) + A);
  End;
  For I := 0 To R.NObs - 1 Do
  Begin
    O := R.ObO + I * 24;
    T := SRW(O + 6) And $FF;
    Case T Of
      G_TEXT, G_BOXTEXT, G_IMAGE, G_BUTTON, G_STRING, G_FTEXT, G_FBOXTEXT, G_ICON, G_TITLE :
        SWL(O + 12, SRL(O + 12) + A);
    End;
    ObFix(R.ObO, I);
  End;
End;

Function RscGaddr(A, Typ, Ix : LongInt) : LongInt;
Var R : TRsc;
Begin
  RscGaddr := 0;
  If A = 0 Then Exit;
  RscInfo(A, R);
  If Ix < 0 Then Exit;
  Case Typ Of
    0 : If Ix < R.NTree Then RscGaddr := SRL(R.TrO + Ix * 4);
    1 : If Ix < R.NObs Then RscGaddr := R.ObO + Ix * 24;
    2 : If Ix < R.NTed Then RscGaddr := R.TedO + Ix * 28;
    3 : If Ix < R.NIco Then RscGaddr := R.IcoO + Ix * 34;
    4 : If Ix < R.NBit Then RscGaddr := R.BitO + Ix * 14;
    5 : If Ix < R.NFrStr Then RscGaddr := SRL(R.FrStrO + Ix * 4);
    6 : If Ix < R.NTed Then RscGaddr := SRL(R.TedO + Ix * 28);
    7 : If Ix < R.NTed Then RscGaddr := SRL(R.TedO + Ix * 28 + 4);
    8 : If Ix < R.NTed Then RscGaddr := SRL(R.TedO + Ix * 28 + 8);
    9 : If Ix < R.NIco Then RscGaddr := SRL(R.IcoO + Ix * 34);
    10 : If Ix < R.NIco Then RscGaddr := SRL(R.IcoO + Ix * 34 + 4);
    11 : If Ix < R.NIco Then RscGaddr := SRL(R.IcoO + Ix * 34 + 8);
    12 : If Ix < R.NBit Then RscGaddr := SRL(R.BitO + Ix * 14);
    13 : If Ix < R.NFrStr Then RscGaddr := R.FrStrO + Ix * 4;
    14 : If Ix < R.NFrImg Then RscGaddr := R.FrImgO + Ix * 4;
    15 : If Ix < R.NFrImg Then RscGaddr := SRL(R.FrImgO + Ix * 4);
  End;
End;

{ ---- construction d'arbres cote hote (bureau, alertes, selecteur) ---- }

Var
  TbTree, TbN : LongInt;

Procedure TbBegin(MaxObj : LongInt);
Begin
  TbTree := AesMem(MaxObj * 24);
  TbN := 0;
End;

Function TbAdd(Par, Typ, Fl, St, Spec, X, Y, W, H : LongInt) : LongInt;
Var A, N : LongInt;
Begin
  N := TbN;
  A := OA(TbTree, N);
  SWW(A, -1); SWW(A + 2, -1); SWW(A + 4, -1);
  SWW(A + 6, Typ); SWW(A + 8, Fl); SWW(A + 10, St); SWL(A + 12, Spec);
  SWW(A + 16, X); SWW(A + 18, Y); SWW(A + 20, W); SWW(A + 22, H);
  If (Par >= 0) And (N > 0) Then ObjAdd(TbTree, Par, N);
  Inc(TbN);
  TbAdd := N;
End;

Procedure TbEnd;
Begin
  If TbN > 0 Then SetOFlags(TbTree, TbN - 1, OFlags(TbTree, TbN - 1) Or OF_LASTOB);
End;

Function TbTed(Txt, Tmpl, Valid : String; MaxLen, Font, Just, Color, Thick : LongInt) : LongInt;
Var T, A : LongInt;
Begin
  T := AesMem(28);
  A := AesMem(MaxL(MaxLen, Length(Txt)) + 2);
  SPutZ(A, Txt);
  SWL(T, A);
  SWL(T + 4, AesStr(Tmpl));
  SWL(T + 8, AesStr(Valid));
  SWW(T + 12, Font); SWW(T + 16, Just); SWW(T + 18, Color); SWW(T + 22, Thick);
  SWW(T + 24, MaxLen + 1); SWW(T + 26, Length(Tmpl) + 1);
  TbTed := T;
End;

{ ==================================================================== }
{ AES : applications, fenetres, listes de rectangles, barre des menus   }
{ ==================================================================== }

Const
  MaxApp = 8;                          { 0 : programme principal ou bureau ; 1..7 : accessoires }
  MaxWin = 12;
  MaxRl = 96;
  MsgQLen = 16;
  { elements des fenetres }
  W_NAME = 1; W_CLOSER = 2; W_FULLER = 4; W_MOVER = 8; W_INFO = 16; W_SIZER = 32;
  W_UPARROW = 64; W_DNARROW = 128; W_VSLIDE = 256; W_LFARROW = 512; W_RTARROW = 1024; W_HSLIDE = 2048;
  { messages }
  MN_SELECTED = 10; WM_REDRAW = 20; WM_TOPPED = 21; WM_CLOSED = 22; WM_FULLED = 23;
  WM_ARROWED = 24; WM_HSLID = 25; WM_VSLID = 26; WM_SIZED = 27; WM_MOVED = 28; WM_NEWTOP = 29;
  AC_OPEN = 40; AC_CLOSE = 41;

Type
  TApp = Record
    Used, IsAcc, Dead, Waiting, Host : Boolean;
    Name : String[8];
    Bp : LongInt;
    Msg : Array[0..MsgQLen - 1, 0..7] Of LongInt;
    MsgN : LongInt;
    Rsc, RscLen : LongInt;
    Glob : LongInt;
    { attente d'un accessoire }
    Ctx : TCtx;
    WFlags, WClicks, WMask, WState : LongInt;
    WM1 : Array[0..4] Of LongInt;
    WM2 : Array[0..4] Of LongInt;
    WMsgBuf, WDeadline, WIntOut, WOp, WLen : LongInt;
    Ssp : LongInt;
    MenuId : LongInt;
  End;

  TWin = Record
    Used, Open : Boolean;
    Owner, Kind : LongInt;
    X, Y, W, H : LongInt;
    PX, PY, PW, PH : LongInt;
    FX, FY, FW, FH : LongInt;
    NameA, InfoA : LongInt;
    HSl, VSl, HSz, VSz : LongInt;
    RlI : LongInt;
  End;

  TRl = Record
    N : LongInt;
    X1, Y1, X2, Y2 : Array[0..MaxRl - 1] Of LongInt;
  End;

Var
  App : Array[0..MaxApp - 1] Of TApp;
  Win : Array[0..MaxWin] Of TWin;
  WOrder : Array[0..MaxWin] Of LongInt;   { fenetres ouvertes, la premiere au-dessus }
  WCount : LongInt;
  WinUpd, WinMctrl : LongInt;
  DeskTree, DeskRoot, DeskOwner : LongInt;
  MenuTree, MenuOwner : LongInt;
  AccName : Array[0..5] Of String[24];
  AccApp : Array[0..5] Of LongInt;
  AccN : LongInt;
  CurApp : LongInt;                     { application qui appelle l'AES }
  WRl : TRl;
  DeskPat, DeskCol : LongInt;
  AesOn : Boolean;                      { l'AES est en service (bureau ou programme GEM) }

Procedure SendMsg(Ap, Typ, A3, A4, A5, A6, A7 : LongInt); Forward;

{ ---- rectangles ---- }

Function RIsect(Var X1, Y1, X2, Y2 : LongInt; Bx1, By1, Bx2, By2 : LongInt) : Boolean;
Begin
  X1 := MaxL(X1, Bx1); Y1 := MaxL(Y1, By1); X2 := MinL(X2, Bx2); Y2 := MinL(Y2, By2);
  RIsect := (X1 <= X2) And (Y1 <= Y2);
End;

Procedure RlAdd(Var L : TRl; X1, Y1, X2, Y2 : LongInt);
Begin
  If (X1 > X2) Or (Y1 > Y2) Or (L.N >= MaxRl) Then Exit;
  L.X1[L.N] := X1; L.Y1[L.N] := Y1; L.X2[L.N] := X2; L.Y2[L.N] := Y2;
  Inc(L.N);
End;

{ retire le rectangle (Ax1..Ay2) de la liste }
Procedure RlSub(Var L : TRl; Ax1, Ay1, Ax2, Ay2 : LongInt);
Var O : TRl; I, X1, Y1, X2, Y2, Iy1, Iy2 : LongInt;
Begin
  O := L;
  L.N := 0;
  For I := 0 To O.N - 1 Do
  Begin
    X1 := O.X1[I]; Y1 := O.Y1[I]; X2 := O.X2[I]; Y2 := O.Y2[I];
    If (Ax1 > X2) Or (Ax2 < X1) Or (Ay1 > Y2) Or (Ay2 < Y1) Then
    Begin
      RlAdd(L, X1, Y1, X2, Y2);
      Continue;
    End;
    If Ay1 > Y1 Then RlAdd(L, X1, Y1, X2, Ay1 - 1);
    If Ay2 < Y2 Then RlAdd(L, X1, Ay2 + 1, X2, Y2);
    Iy1 := MaxL(Y1, Ay1); Iy2 := MinL(Y2, Ay2);
    If Ax1 > X1 Then RlAdd(L, X1, Iy1, Ax1 - 1, Iy2);
    If Ax2 < X2 Then RlAdd(L, Ax2 + 1, Iy1, X2, Iy2);
  End;
End;

{ ---- geometrie des fenetres ---- }

Function WTitle(K : LongInt) : Boolean;
Begin
  WTitle := (K And (W_NAME Or W_CLOSER Or W_FULLER Or W_MOVER)) <> 0;
End;

Function WHRow(K : LongInt) : Boolean;
Begin
  WHRow := (K And (W_LFARROW Or W_RTARROW Or W_HSLIDE)) <> 0;
End;

Function WVCol(K : LongInt) : Boolean;
Begin
  WVCol := ((K And (W_UPARROW Or W_DNARROW Or W_VSLIDE)) <> 0) Or (((K And W_SIZER) <> 0) And Not WHRow(K));
End;

Function GadW : LongInt; Begin GadW := GlWBox + 3; End;
Function GadH : LongInt; Begin GadH := GlHBox; End;

{ bordure -> travail (Dir 1) ou travail -> bordure (Dir 0) }
Procedure WCalc(Dir, K, X, Y, W, H : LongInt; Var Ox, Oy, Ow, Oh : LongInt);
Var Tp, Rt, Bt : LongInt;
Begin
  Tp := 0;
  If WTitle(K) Then Tp := Tp + GadH;
  If (K And W_INFO) <> 0 Then Tp := Tp + GadH;
  Rt := 0; Bt := 0;
  If WVCol(K) Then Rt := GadW - 1;
  If WHRow(K) Then Bt := GadH;
  If Dir = 1 Then
  Begin
    Ox := X + 1; Oy := Y + 1 + Tp; Ow := W - 2 - Rt; Oh := H - 2 - Tp - Bt;
  End
  Else
  Begin
    Ox := X - 1; Oy := Y - 1 - Tp; Ow := W + 2 + Rt; Oh := H + 2 + Tp + Bt;
  End;
End;

Procedure WWork(Hd : LongInt; Var X, Y, W, H : LongInt);
Begin
  If Hd = 0 Then
  Begin
    X := DeskX; Y := DeskY; W := DeskW; H := DeskH;
    Exit;
  End;
  WCalc(1, Win[Hd].Kind, Win[Hd].X, Win[Hd].Y, Win[Hd].W, Win[Hd].H, X, Y, W, H);
End;

Function WTop : LongInt;
Begin
  If WCount > 0 Then WTop := WOrder[0] Else WTop := 0;
End;

{ liste des parties visibles (bordure comprise) de la fenetre Hd ; 0 : bureau }
Procedure WVisible(Hd : LongInt; Var L : TRl);
Var I, H2 : LongInt;
Begin
  L.N := 0;
  If Hd = 0 Then RlAdd(L, DeskX, DeskY, DeskX + DeskW - 1, DeskY + DeskH - 1)
  Else
  Begin
    If Not Win[Hd].Open Then Exit;
    RlAdd(L, MaxL(0, Win[Hd].X), MaxL(DeskY, Win[Hd].Y), MinL(ScrW - 1, Win[Hd].X + Win[Hd].W - 1),
      MinL(ScrH - 1, Win[Hd].Y + Win[Hd].H - 1));
  End;
  For I := 0 To WCount - 1 Do
  Begin
    H2 := WOrder[I];
    If H2 = Hd Then Break;
    RlSub(L, Win[H2].X, Win[H2].Y, Win[H2].X + Win[H2].W - 1, Win[H2].Y + Win[H2].H - 1);
    If L.N = 0 Then Break;
  End;
End;

Function WFind(X, Y : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  WFind := 0;
  For I := 0 To WCount - 1 Do
  Begin
    H := WOrder[I];
    If (X >= Win[H].X) And (Y >= Win[H].Y) And (X < Win[H].X + Win[H].W) And (Y < Win[H].Y + Win[H].H) Then
    Begin
      WFind := H;
      Exit;
    End;
  End;
End;

{ ---- dessin du bureau et des cadres ---- }

Procedure DrawDeskRect(X1, Y1, X2, Y2 : LongInt);
Begin
  If (X1 > X2) Or (Y1 > Y2) Then Exit;
  If DeskTree <> 0 Then ObjDraw(DeskTree, DeskRoot, 8, X1, Y1, X2 - X1 + 1, Y2 - Y1 + 1)
  Else
  Begin
    AClip(X1, Y1, X2 - X1 + 1, Y2 - Y1 + 1);
    ABar(X1, Y1, X2, Y2, DeskPat, DeskCol);
  End;
End;

{ boite d'un element de cadre }
Procedure GBox(X, Y, W, H : LongInt);
Begin
  ABar(X, Y, X + W - 1, Y + H - 1, 0, 0);
  AFrame(X, Y, W, H, 1, 1);
End;

Procedure GGlyph(X, Y, W, H, C : LongInt);
Begin
  GBox(X, Y, W, H);
  APrep;
  TextAt(X + (W - 8) Div 2, Y + (H - FontH(SysBig)) Div 2, Chr(C), SysBig, PixOfVdi(1), 2, 0);
End;

{ position des curseurs des ascenseurs : bornes de la piste et du curseur }
Procedure VTrack(Hd : LongInt; Var Tx, Ty1, Ty2, Sy1, Sy2 : LongInt);
Var K, X, Y, W, H, Len, Sz, P : LongInt;
Begin
  K := Win[Hd].Kind; X := Win[Hd].X; Y := Win[Hd].Y; W := Win[Hd].W; H := Win[Hd].H;
  Tx := X + W - GadW;
  Ty1 := Y;
  If WTitle(K) Then Ty1 := Ty1 + GadH;
  If (K And W_INFO) <> 0 Then Ty1 := Ty1 + GadH;
  If (K And W_UPARROW) <> 0 Then Ty1 := Ty1 + GadH;
  Ty2 := Y + H - 1;
  If ((K And W_SIZER) <> 0) Or WHRow(K) Then Ty2 := Ty2 - GadH;
  If (K And W_DNARROW) <> 0 Then Ty2 := Ty2 - GadH;
  Len := Ty2 - Ty1 - 1;
  If Len < 4 Then Len := 4;
  If Win[Hd].VSz <= 0 Then Sz := GadH Else Sz := MaxL(GadH Div 2, (Len * Win[Hd].VSz) Div 1000);
  If Sz > Len Then Sz := Len;
  P := ((Len - Sz) * MaxL(0, MinL(1000, Win[Hd].VSl))) Div 1000;
  Sy1 := Ty1 + 1 + P; Sy2 := Sy1 + Sz - 1;
End;

Procedure HTrack(Hd : LongInt; Var Ty, Tx1, Tx2, Sx1, Sx2 : LongInt);
Var K, X, Y, W, H, Len, Sz, P : LongInt;
Begin
  K := Win[Hd].Kind; X := Win[Hd].X; Y := Win[Hd].Y; W := Win[Hd].W; H := Win[Hd].H;
  Ty := Y + H - 1 - GadH;
  Tx1 := X;
  If (K And W_LFARROW) <> 0 Then Tx1 := Tx1 + GadW - 1;
  Tx2 := X + W - 1;
  If WVCol(K) Or ((K And W_SIZER) <> 0) Then Tx2 := Tx2 - GadW + 1;
  If (K And W_RTARROW) <> 0 Then Tx2 := Tx2 - GadW + 1;
  Len := Tx2 - Tx1 - 1;
  If Len < 4 Then Len := 4;
  If Win[Hd].HSz <= 0 Then Sz := GadW Else Sz := MaxL(GadW Div 2, (Len * Win[Hd].HSz) Div 1000);
  If Sz > Len Then Sz := Len;
  P := ((Len - Sz) * MaxL(0, MinL(1000, Win[Hd].HSl))) Div 1000;
  Sx1 := Tx1 + 1 + P; Sx2 := Sx1 + Sz - 1;
End;

{ dessine le cadre de la fenetre Hd, decoupe par le rectangle de AcX1..AcY2 }
Procedure WDrawFrame(Hd : LongInt; Cx1, Cy1, Cx2, Cy2 : LongInt);
Var K, X, Y, W, H, Tx, Tw, Ty, S, Ty1, Ty2, Sy1, Sy2, Tx1, Tx2, Sx1, Sx2, Gw, Gh, Wx, Wy, Ww, Wh : LongInt;
    Active : Boolean; Nm : String;

  Procedure Clip;
  Begin
    AcX1 := Cx1; AcY1 := Cy1; AcX2 := Cx2; AcY2 := Cy2;
  End;

Begin
  K := Win[Hd].Kind; X := Win[Hd].X; Y := Win[Hd].Y; W := Win[Hd].W; H := Win[Hd].H;
  Gw := GadW; Gh := GadH;
  Active := Hd = WTop;
  Clip;
  AFrame(X, Y, W, H, 1, 1);
  Ty := Y;
  If WTitle(K) Then
  Begin
    Clip;
    Tx := X; Tw := W;
    If (K And W_CLOSER) <> 0 Then
    Begin
      GGlyph(X, Y, Gw, Gh + 1, 5);
      Tx := X + Gw - 1; Tw := Tw - Gw + 1;
    End;
    If (K And W_FULLER) <> 0 Then
    Begin
      Clip;
      GGlyph(X + W - Gw, Y, Gw, Gh + 1, 7);
      Tw := Tw - Gw + 1;
    End;
    Clip;
    GBox(Tx, Y, Tw, Gh + 1);
    Nm := '';
    If Win[Hd].NameA <> 0 Then Nm := CStr(Win[Hd].NameA);
    If Active And ((K And W_MOVER) <> 0) Then
    Begin
      Clip;
      For S := Y + 2 To Y + Gh - 2 Do
        If Odd(S - Y) Then
        Begin
          APrep;
          Span(Tx + 2, Tx + Tw - 3, S, $FFFF, PixOfVdi(1), 1);
        End;
    End;
    If Length(Nm) * 8 > Tw - 16 Then Nm := Copy(Nm, 1, MaxL(0, (Tw - 16) Div 8));
    If Nm <> '' Then
    Begin
      Clip;
      AText(Tx + (Tw - Length(Nm) * 8) Div 2, Y + (Gh + 1 - FontH(SysBig)) Div 2, Nm, SysBig, 1, True);
      If Not Active Then
      Begin
        Clip;
        AGrey(Tx + 1, Y + 1, Tx + Tw - 2, Y + Gh - 1);
      End;
    End;
    Ty := Y + Gh;
  End;
  If (K And W_INFO) <> 0 Then
  Begin
    Clip;
    GBox(X, Ty, W, Gh + 1);
    Nm := '';
    If Win[Hd].InfoA <> 0 Then Nm := CStr(Win[Hd].InfoA);
    If Length(Nm) * 8 > W - 8 Then Nm := Copy(Nm, 1, MaxL(0, (W - 8) Div 8));
    Clip;
    AText(X + 4, Ty + (Gh + 1 - FontH(SysBig)) Div 2, Nm, SysBig, 1, False);
    Ty := Ty + Gh;
  End;
  If WVCol(K) Then
  Begin
    Clip;
    Tx := X + W - Gw;
    If (K And W_UPARROW) <> 0 Then
    Begin
      Clip;
      GGlyph(Tx, Ty, Gw, Gh + 1, 1);
    End;
    If (K And W_VSLIDE) <> 0 Then
    Begin
      VTrack(Hd, Tx, Ty1, Ty2, Sy1, Sy2);
      Clip;
      GBox(Tx, Ty1, Gw, Ty2 - Ty1 + 1);
      Clip;
      ABar(Tx + 1, Ty1 + 1, Tx + Gw - 2, Ty2 - 1, 4, 1);
      Clip;
      GBox(Tx, Sy1 - 1, Gw, Sy2 - Sy1 + 3);
    End
    Else
    Begin
      Clip;
      GBox(Tx, Ty, Gw, Y + H - Ty);
    End;
    If (K And W_DNARROW) <> 0 Then
    Begin
      S := Y + H - 1 - Gh;
      If ((K And W_SIZER) <> 0) Or WHRow(K) Then S := S - Gh;
      Clip;
      GGlyph(Tx, S, Gw, Gh + 1, 2);
    End;
  End;
  If WHRow(K) Then
  Begin
    Ty := Y + H - 1 - Gh;
    If (K And W_LFARROW) <> 0 Then
    Begin
      Clip;
      GGlyph(X, Ty, Gw, Gh + 1, 4);
    End;
    If (K And W_HSLIDE) <> 0 Then
    Begin
      HTrack(Hd, Ty, Tx1, Tx2, Sx1, Sx2);
      Clip;
      GBox(Tx1, Ty, Tx2 - Tx1 + 1, Gh + 1);
      Clip;
      ABar(Tx1 + 1, Ty + 1, Tx2 - 1, Ty + Gh - 1, 4, 1);
      Clip;
      GBox(Sx1 - 1, Ty, Sx2 - Sx1 + 3, Gh + 1);
    End;
    If (K And W_RTARROW) <> 0 Then
    Begin
      S := X + W - Gw;
      If WVCol(K) Or ((K And W_SIZER) <> 0) Then S := S - Gw + 1;
      Clip;
      GGlyph(S, Ty, Gw, Gh + 1, 3);
    End;
  End;
  If (K And W_SIZER) <> 0 Then
  Begin
    Clip;
    GGlyph(X + W - Gw, Y + H - 1 - Gh, Gw, Gh + 1, 6);
  End;
  WWork(Hd, Wx, Wy, Ww, Wh);
  If Wx = 0 Then ;
End;

{ dessine le cadre visible de Hd dans la zone (X1..Y2) }
Procedure WFrameArea(Hd, X1, Y1, X2, Y2 : LongInt);
Var L : TRl; I, A1, B1, A2, B2 : LongInt;
Begin
  WVisible(Hd, L);
  For I := 0 To L.N - 1 Do
  Begin
    A1 := L.X1[I]; B1 := L.Y1[I]; A2 := L.X2[I]; B2 := L.Y2[I];
    If RIsect(A1, B1, A2, B2, X1, Y1, X2, Y2) Then WDrawFrame(Hd, A1, B1, A2, B2);
  End;
End;

{ redessine une zone de l'ecran : bureau, cadres, messages WM_REDRAW }
Procedure RedrawArea(X1, Y1, X2, Y2 : LongInt);
Var L : TRl; I, J, Hd, A1, B1, A2, B2, Wx, Wy, Ww, Wh : LongInt;
Begin
  If Not RIsect(X1, Y1, X2, Y2, 0, DeskY, ScrW - 1, ScrH - 1) Then Exit;
  WVisible(0, L);
  For I := 0 To L.N - 1 Do
  Begin
    A1 := L.X1[I]; B1 := L.Y1[I]; A2 := L.X2[I]; B2 := L.Y2[I];
    If RIsect(A1, B1, A2, B2, X1, Y1, X2, Y2) Then DrawDeskRect(A1, B1, A2, B2);
  End;
  For J := WCount - 1 DownTo 0 Do
  Begin
    Hd := WOrder[J];
    WFrameArea(Hd, X1, Y1, X2, Y2);
    WWork(Hd, Wx, Wy, Ww, Wh);
    A1 := Wx; B1 := Wy; A2 := Wx + Ww - 1; B2 := Wy + Wh - 1;
    If RIsect(A1, B1, A2, B2, X1, Y1, X2, Y2) Then
      SendMsg(Win[Hd].Owner, WM_REDRAW, Hd, A1, B1, A2 - A1 + 1, B2 - B1 + 1);
  End;
End;

{ ---- operations sur les fenetres ---- }

Function WCreate(Owner, Kind, X, Y, W, H : LongInt) : LongInt;
Var I : LongInt;
Begin
  WCreate := -1;
  For I := 1 To MaxWin Do
    If Not Win[I].Used Then
    Begin
      FillChar(Win[I], SizeOf(TWin), 0);
      Win[I].Used := True; Win[I].Owner := Owner; Win[I].Kind := Kind;
      Win[I].FX := X; Win[I].FY := Y; Win[I].FW := W; Win[I].FH := H;
      Win[I].X := X; Win[I].Y := Y; Win[I].W := W; Win[I].H := H;
      Win[I].HSz := -1; Win[I].VSz := -1;
      WCreate := I;
      Exit;
    End;
End;

Procedure WOrderRemove(Hd : LongInt);
Var I, J : LongInt;
Begin
  For I := 0 To WCount - 1 Do
    If WOrder[I] = Hd Then
    Begin
      For J := I To WCount - 2 Do WOrder[J] := WOrder[J + 1];
      Dec(WCount);
      Exit;
    End;
End;

Procedure WOrderTop(Hd : LongInt);
Var I : LongInt;
Begin
  WOrderRemove(Hd);
  For I := WCount DownTo 1 Do WOrder[I] := WOrder[I - 1];
  WOrder[0] := Hd;
  Inc(WCount);
End;

Procedure WFullRedraw(Hd : LongInt);
Var Wx, Wy, Ww, Wh : LongInt;
Begin
  WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1);
  WWork(Hd, Wx, Wy, Ww, Wh);
  SendMsg(Win[Hd].Owner, WM_REDRAW, Hd, Wx, Wy, Ww, Wh);
End;

Function WOpen(Hd, X, Y, W, H : LongInt) : Boolean;
Var Old : LongInt;
Begin
  WOpen := False;
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Used Or Win[Hd].Open Then Exit;
  If W < 3 * GadW Then W := 3 * GadW;
  If H < 3 * GadH Then H := 3 * GadH;
  Old := WTop;
  Win[Hd].X := X; Win[Hd].Y := MaxL(DeskY, Y); Win[Hd].W := W; Win[Hd].H := H;
  Win[Hd].PX := Win[Hd].X; Win[Hd].PY := Win[Hd].Y; Win[Hd].PW := W; Win[Hd].PH := H;
  Win[Hd].Open := True;
  WOrderTop(Hd);
  If Old <> 0 Then WFrameArea(Old, 0, 0, ScrW - 1, ScrH - 1);
  WFullRedraw(Hd);
  WOpen := True;
End;

Procedure WClose(Hd : LongInt);
Var X, Y, W, H, Nt : LongInt;
Begin
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Open Then Exit;
  X := Win[Hd].X; Y := Win[Hd].Y; W := Win[Hd].W; H := Win[Hd].H;
  Win[Hd].Open := False;
  WOrderRemove(Hd);
  RedrawArea(X, Y, X + W - 1, Y + H - 1);
  Nt := WTop;
  If Nt <> 0 Then WFrameArea(Nt, 0, 0, ScrW - 1, ScrH - 1);
End;

Procedure WDelete(Hd : LongInt);
Begin
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Used Then Exit;
  If Win[Hd].Open Then WClose(Hd);
  Win[Hd].Used := False;
End;

Procedure WSetCurr(Hd, X, Y, W, H : LongInt);
Var Ox, Oy, Ow, Oh : LongInt;
Begin
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Used Then Exit;
  If W < 3 * GadW Then W := 3 * GadW;
  If H < 3 * GadH Then H := 3 * GadH;
  If Y < DeskY Then Y := DeskY;
  Ox := Win[Hd].X; Oy := Win[Hd].Y; Ow := Win[Hd].W; Oh := Win[Hd].H;
  If (Ox = X) And (Oy = Y) And (Ow = W) And (Oh = H) Then Exit;
  Win[Hd].PX := Ox; Win[Hd].PY := Oy; Win[Hd].PW := Ow; Win[Hd].PH := Oh;
  Win[Hd].X := X; Win[Hd].Y := Y; Win[Hd].W := W; Win[Hd].H := H;
  If Not Win[Hd].Open Then Exit;
  { l'ancienne zone, puis la fenetre a sa nouvelle place }
  RedrawArea(Ox, Oy, Ox + Ow - 1, Oy + Oh - 1);
  If (Ox <> X) Or (Oy <> Y) Or (W > Ow) Or (H > Oh) Then WFullRedraw(Hd)
  Else WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1);
End;

Procedure WSetTop(Hd : LongInt);
Var Old : LongInt;
Begin
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Open Or (WTop = Hd) Then Exit;
  Old := WTop;
  WOrderTop(Hd);
  If Old <> 0 Then WFrameArea(Old, 0, 0, ScrW - 1, ScrH - 1);
  WFullRedraw(Hd);
End;

{ ferme et supprime les fenetres d'une application (Ap < 0 : toutes) }
Procedure WKillApp(Ap : LongInt);
Var I : LongInt;
Begin
  For I := 1 To MaxWin Do
    If Win[I].Used And ((Ap < 0) Or (Win[I].Owner = Ap)) Then WDelete(I);
End;

{ ---- barre des menus ---- }

Function MenuBarH : LongInt;
Begin
  MenuBarH := DeskY;
End;

{ objets THEBAR, THEACTIVE, THESCREEN d'un arbre de menu }
Procedure MenuParts(T : LongInt; Var Bar, Act, Scr : LongInt);
Begin
  Bar := OHead(T, 0);
  If Bar < 0 Then Bar := 1;
  Act := OHead(T, Bar);
  Scr := ONext(T, Bar);
End;

Procedure MenuDrawBar;
Var Bar, Act, Scr : LongInt;
Begin
  AClipFull;
  If MenuTree = 0 Then
  Begin
    ABar(0, 0, ScrW - 1, DeskY - 2, 0, 0);
    ALine(0, DeskY - 1, ScrW - 1, DeskY - 1, 1);
    Exit;
  End;
  MenuParts(MenuTree, Bar, Act, Scr);
  ABar(0, 0, ScrW - 1, DeskY - 1, 0, 0);
  ObjDraw(MenuTree, Bar, 8, 0, 0, ScrW, DeskY);
  AClipFull;
  ALine(0, DeskY - 1, ScrW - 1, DeskY - 1, 1);
End;

{ n-ieme enfant de P (0 : le premier) }
Function ChildN(T, P, N : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  ChildN := -1;
  C := OHead(T, P); I := 0;
  While (C >= 0) And (C <> P) And (I < 200) Do
  Begin
    If I = N Then
    Begin
      ChildN := C;
      Exit;
    End;
    C := ONext(T, C);
    Inc(I);
  End;
End;

Function ChildIdx(T, P, Ch : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  ChildIdx := -1;
  C := OHead(T, P); I := 0;
  While (C >= 0) And (C <> P) And (I < 200) Do
  Begin
    If C = Ch Then
    Begin
      ChildIdx := I;
      Exit;
    End;
    C := ONext(T, C);
    Inc(I);
  End;
End;

{ ecrit les accessoires dans le menu Bureau (premier menu) }
Procedure MenuSetAcc(T : LongInt);
Var Bar, Act, Scr, Box, C, I, N, Ih, Mw, Sa : LongInt; S : String;
Begin
  If T = 0 Then Exit;
  MenuParts(T, Bar, Act, Scr);
  If Scr < 0 Then Exit;
  Box := OHead(T, Scr);
  If Box < 0 Then Exit;
  C := ChildN(T, Box, 0);
  If C < 0 Then Exit;
  Ih := OH(T, C);
  If Ih <= 0 Then Ih := GlHChar;
  Mw := OW(T, Box);
  N := 0;
  For I := 0 To 5 Do
  Begin
    C := ChildN(T, Box, 2 + I);
    If C < 0 Then Break;
    If (I < AccN) Then
    Begin
      S := '  ' + AccName[I];
      While Length(S) * 8 < Mw Do S := S + ' ';
      Sa := AesStr(Copy(S, 1, Mw Div 8));
      SWW(OA(T, C) + 6, G_STRING);
      SWL(OA(T, C) + 12, Sa);
      SetOFlags(T, C, OFlags(T, C) And Not OF_HIDETREE);
      SetOState(T, C, 0);
      Inc(N);
    End
    Else SetOFlags(T, C, OFlags(T, C) Or OF_HIDETREE);
  End;
  SWW(OA(T, Box) + 22, (2 + N) * Ih);
End;

Var
  MnSave : PBytes;
  MnSaveY1, MnSaveY2 : LongInt;

Procedure ScrSave(Y1, Y2 : LongInt);
Var N : LongInt;
Begin
  Y1 := MaxL(0, Y1); Y2 := MinL(ScrH - 1, Y2);
  MnSaveY1 := Y1; MnSaveY2 := Y2;
  If MnSave = Nil Then MnSave := BigMem(32768);
  N := (Y2 - Y1 + 1) * ScrBpl;
  If N > 32000 Then N := 32000;
  If N > 0 Then Move(Ram^[LogBase + Y1 * ScrBpl], MnSave^[0], N);
End;

Procedure ScrRestore;
Var N : LongInt;
Begin
  If MnSave = Nil Then Exit;
  N := (MnSaveY2 - MnSaveY1 + 1) * ScrBpl;
  If N > 32000 Then N := 32000;
  If N > 0 Then Move(MnSave^[0], Ram^[LogBase + MnSaveY1 * ScrBpl], N);
  MsDirty := True;
End;

Procedure AesWaitTick;
Begin
  HostIdle(10);
End;

Function ItemOk(T, It : LongInt) : Boolean;
Var S : String;
Begin
  ItemOk := False;
  If It < 0 Then Exit;
  If (OState(T, It) And OS_DISABLED) <> 0 Then Exit;
  If (OFlags(T, It) And OF_HIDETREE) <> 0 Then Exit;
  If OType(T, It) = G_STRING Then
  Begin
    S := CStr(OSpec(T, It));
    If (S <> '') And (S[1] = '-') Then Exit;
  End;
  ItemOk := True;
End;

{ deroulement d'un menu : le pointeur est sur le titre Ti }
Procedure MenuTrack(Ti : LongInt);
Var T, Bar, Act, Scr, Box, Bx, By, Bw, Bh, It, NewIt, Nt, K, Px, Py, Ap, I : LongInt;
    Done, Pressed : Boolean;

  Procedure Open;
  Begin
    K := ChildIdx(T, Act, Ti);
    Box := ChildN(T, Scr, K);
    SetOState(T, Ti, OState(T, Ti) Or OS_SELECTED);
    ObjDraw(T, Ti, 0, 0, 0, ScrW, DeskY);
    If Box < 0 Then Exit;
    ObjOffset(T, Box, Bx, By);
    Bw := OW(T, Box); Bh := OH(T, Box);
    If Bx + Bw + 2 > ScrW Then
    Begin
      SWW(OA(T, Box) + 16, OX(T, Box) - (Bx + Bw + 2 - ScrW));
      ObjOffset(T, Box, Bx, By);
    End;
    ScrSave(By - 1, By + Bh + 2);
    ObjDraw(T, Box, 8, 0, 0, ScrW, ScrH);
    AClipFull;
    AFrame(Bx, By, Bw, Bh, -1, 1);
    It := -1;
  End;

  Procedure Close;
  Begin
    If Box >= 0 Then
    Begin
      If It >= 0 Then SetOState(T, It, OState(T, It) And Not OS_SELECTED);
      ScrRestore;
    End;
    It := -1;
    SetOState(T, Ti, OState(T, Ti) And Not OS_SELECTED);
    ObjDraw(T, Ti, 0, 0, 0, ScrW, DeskY);
    Box := -1;
  End;

  Procedure HiItem(N : LongInt; On : Boolean);
  Var X, Y : LongInt;
  Begin
    If (N < 0) Or (Box < 0) Then Exit;
    If On Then SetOState(T, N, OState(T, N) Or OS_SELECTED)
    Else SetOState(T, N, OState(T, N) And Not OS_SELECTED);
    ObjOffset(T, N, X, Y);
    { un article (G_STRING) est transparent : redessiner seulement l'objet
      laissait le fond noir de la mise en evidence quand le pointeur le
      quittait. On redessine donc la boite du menu (son fond blanc puis
      l'article), decoupee au rectangle de l'article. }
    ObjDraw(T, Box, 8, X, Y, OW(T, N), OH(T, N));
    AClipFull;
  End;

Begin
  T := MenuTree;
  If T = 0 Then Exit;
  MenuParts(T, Bar, Act, Scr);
  If (OState(T, Ti) And OS_DISABLED) <> 0 Then Exit;
  Box := -1; It := -1;
  Open;
  Done := False;
  Pressed := GemMb <> 0;
  While Not Done Do
  Begin
    AesWaitTick;
    If Unwinding Then Begin Close; Exit; End;
    Px := GemMx; Py := GemMy;
    If Py < DeskY Then
    Begin
      Nt := ObjFind(T, Act, 1, Px, Py);
      If (Nt >= 0) And (Nt <> Act) And (Nt <> Ti) And (OType(T, Nt) = G_TITLE) And
         ((OState(T, Nt) And OS_DISABLED) = 0) Then
      Begin
        Close;
        Ti := Nt;
        Open;
      End;
    End;
    NewIt := -1;
    If Box >= 0 Then
    Begin
      NewIt := ObjFind(T, Box, 1, Px, Py);
      If NewIt = Box Then NewIt := -1;
      If Not ItemOk(T, NewIt) Then NewIt := -1;
    End;
    If NewIt <> It Then
    Begin
      HiItem(It, False);
      It := NewIt;
      HiItem(It, True);
    End;
    If GemMb <> 0 Then
    Begin
      If Not Pressed Then
      Begin
        Pressed := True;
        Done := True;
      End;
    End
    Else
    Begin
      Pressed := False;
      { relachement sur un article apres un glisser depuis le titre }
    End;
    If (Py >= DeskY) And (Box >= 0) And Not ((Px >= Bx - 2) And (Px < Bx + Bw + 2) And (Py < By + Bh + 2)) Then
      If Done Then It := -1;
  End;
  { attendre le relachement }
  While (GemMb <> 0) And Not Unwinding Do AesWaitTick;
  NewIt := It;
  If NewIt >= 0 Then
  Begin
    SetOState(T, NewIt, OState(T, NewIt) And Not OS_SELECTED);
    It := -1;
    ScrRestore;
    Box := -1;
    { accessoire du menu Bureau ? }
    I := ChildIdx(T, OHead(T, Scr), NewIt);
    If (K = 0) And (I >= 2) And (I - 2 < AccN) Then
    Begin
      SetOState(T, Ti, OState(T, Ti) And Not OS_SELECTED);
      ObjDraw(T, Ti, 0, 0, 0, ScrW, DeskY);
      Ap := AccApp[I - 2];
      SendMsg(Ap, AC_OPEN, 0, I - 2, 0, 0, 0);
    End
    Else SendMsg(MenuOwner, MN_SELECTED, Ti, NewIt, 0, 0, 0);
  End
  Else Close;
End;

{ ---- contours en ou exclusif (graf_*) ---- }

Procedure XorBox(X, Y, W, H : LongInt);
Begin
  SurfScreen; ClipFull;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  LineRaw(X, Y, X + W - 1, Y, 0, 3, $5555, True);
  LineRaw(X, Y + H - 1, X + W - 1, Y + H - 1, 0, 3, $5555, True);
  If H > 2 Then
  Begin
    LineRaw(X, Y + 1, X, Y + H - 2, 0, 3, $5555, True);
    LineRaw(X + W - 1, Y + 1, X + W - 1, Y + H - 2, 0, 3, $5555, True);
  End;
  MsDirty := True;
End;

{ deplace un contour W x H tant que le bouton est enfonce ; limites Bx..Bh }
Procedure DragBox(W, H : LongInt; Var X, Y : LongInt; Bx, By, Bw, Bh : LongInt);
Var Mx0, My0, Nx, Ny, Ox, Oy : LongInt;
Begin
  Mx0 := GemMx - X; My0 := GemMy - Y;
  Ox := X; Oy := Y;
  XorBox(X, Y, W, H);
  While (GemMb And 1) <> 0 Do
  Begin
    AesWaitTick;
    If Unwinding Then Break;
    Nx := GemMx - Mx0; Ny := GemMy - My0;
    If Nx < Bx Then Nx := Bx;
    If Ny < By Then Ny := By;
    If Nx + W > Bx + Bw Then Nx := Bx + Bw - W;
    If Ny + H > By + Bh Then Ny := By + Bh - H;
    If (Nx <> Ox) Or (Ny <> Oy) Then
    Begin
      XorBox(Ox, Oy, W, H);
      Ox := Nx; Oy := Ny;
      XorBox(Ox, Oy, W, H);
    End;
  End;
  XorBox(Ox, Oy, W, H);
  X := Ox; Y := Oy;
End;

Procedure RubberBox(X, Y, Mw, Mh : LongInt; Var W, H : LongInt);
Var Ow, Oh, Nw, Nh : LongInt;
Begin
  Ow := MaxL(Mw, GemMx - X + 1); Oh := MaxL(Mh, GemMy - Y + 1);
  XorBox(X, Y, Ow, Oh);
  While (GemMb And 1) <> 0 Do
  Begin
    AesWaitTick;
    If Unwinding Then Break;
    Nw := MaxL(Mw, GemMx - X + 1); Nh := MaxL(Mh, GemMy - Y + 1);
    If (Nw <> Ow) Or (Nh <> Oh) Then
    Begin
      XorBox(X, Y, Ow, Oh);
      Ow := Nw; Oh := Nh;
      XorBox(X, Y, Ow, Oh);
    End;
  End;
  XorBox(X, Y, Ow, Oh);
  W := Ow; H := Oh;
End;

{ animation d'une boite qui grandit (Dir 1) ou retrecit (Dir -1) }
Procedure MoveBox(W1, H1, X1, Y1, X2, Y2, W2, H2 : LongInt);
Var I, X, Y, W, H : LongInt;
Begin
  For I := 0 To 6 Do
  Begin
    X := X1 + ((X2 - X1) * I) Div 6; Y := Y1 + ((Y2 - Y1) * I) Div 6;
    W := W1 + ((W2 - W1) * I) Div 6; H := H1 + ((H2 - H1) * I) Div 6;
    XorBox(X, Y, W, H);
    HostIdle(8);
    XorBox(X, Y, W, H);
  End;
End;

{ ---- clics sur le cadre des fenetres ---- }

Function InR(X, Y, X1, Y1, X2, Y2 : LongInt) : Boolean;
Begin
  InR := (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2);
End;

{ attend le relachement ; rend True si le pointeur est encore dans la boite }
Function WatchRect(X1, Y1, X2, Y2 : LongInt) : Boolean;
Var In0, In1 : Boolean;
Begin
  In0 := True;
  AInvert(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1);
  While (GemMb And 1) <> 0 Do
  Begin
    AesWaitTick;
    If Unwinding Then Break;
    In1 := InR(GemMx, GemMy, X1, Y1, X2, Y2);
    If In1 <> In0 Then
    Begin
      AClipFull;
      AInvert(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1);
      In0 := In1;
    End;
  End;
  If In0 Then
  Begin
    AClipFull;
    AInvert(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1);
  End;
  WatchRect := In0;
End;

{ rend True si le clic (Mx, My) a ete traite par le gestionnaire d'ecran }
Function WBorderClick(Hd, Mx, My : LongInt) : Boolean;
Var K, X, Y, W, H, Wx, Wy, Ww, Wh, Gw, Gh, Tx, Ty1, Ty2, Sy1, Sy2, Tx1, Tx2, Sx1, Sx2, Ty, Nx, Ny, Nw, Nh, P, Ow, Rp : LongInt;
Begin
  WBorderClick := True;
  K := Win[Hd].Kind; X := Win[Hd].X; Y := Win[Hd].Y; W := Win[Hd].W; H := Win[Hd].H;
  Gw := GadW; Gh := GadH;
  Ow := Win[Hd].Owner;
  WWork(Hd, Wx, Wy, Ww, Wh);
  If Hd <> WTop Then
  Begin
    If InR(Mx, My, Wx, Wy, Wx + Ww - 1, Wy + Wh - 1) Or (WinMctrl = 0) Then
    Begin
      SendMsg(Ow, WM_TOPPED, Hd, 0, 0, 0, 0);
      While (GemMb And 1) <> 0 Do AesWaitTick;
    End;
    Exit;
  End;
  If InR(Mx, My, Wx, Wy, Wx + Ww - 1, Wy + Wh - 1) Then
  Begin
    WBorderClick := False;
    Exit;
  End;
  AClipFull;
  { barre de titre }
  If WTitle(K) And (My < Y + Gh) Then
  Begin
    If ((K And W_CLOSER) <> 0) And (Mx < X + Gw) Then
    Begin
      If WatchRect(X, Y, X + Gw - 1, Y + Gh) Then SendMsg(Ow, WM_CLOSED, Hd, 0, 0, 0, 0);
      Exit;
    End;
    If ((K And W_FULLER) <> 0) And (Mx >= X + W - Gw) Then
    Begin
      If WatchRect(X + W - Gw, Y, X + W - 1, Y + Gh) Then SendMsg(Ow, WM_FULLED, Hd, 0, 0, 0, 0);
      Exit;
    End;
    If (K And W_MOVER) <> 0 Then
    Begin
      Nx := X; Ny := Y;
      DragBox(W, H, Nx, Ny, -W + 32, DeskY, ScrW + 2 * W - 64, ScrH - DeskY + H - Gh);
      If (Nx <> X) Or (Ny <> Y) Then SendMsg(Ow, WM_MOVED, Hd, Nx, Ny, W, H);
    End;
    Exit;
  End;
  { case de taille }
  If ((K And W_SIZER) <> 0) And (Mx >= X + W - Gw) And (My >= Y + H - Gh - 1) Then
  Begin
    RubberBox(X, Y, 4 * Gw, 4 * Gh, Nw, Nh);
    If (Nw <> W) Or (Nh <> H) Then SendMsg(Ow, WM_SIZED, Hd, X, Y, Nw, Nh);
    Exit;
  End;
  { colonne de droite }
  If WVCol(K) And (Mx >= X + W - Gw) Then
  Begin
    VTrack(Hd, Tx, Ty1, Ty2, Sy1, Sy2);
    If ((K And W_UPARROW) <> 0) And (My < Ty1) Then Rp := 2
    Else If ((K And W_DNARROW) <> 0) And (My > Ty2) Then Rp := 3
    Else If (K And W_VSLIDE) <> 0 Then
    Begin
      If My < Sy1 Then Rp := 0
      Else If My > Sy2 Then Rp := 1
      Else
      Begin
        { glisser le curseur }
        Nx := Tx + 1; Ny := Sy1;
        DragBox(Gw - 2, Sy2 - Sy1 + 1, Nx, Ny, Tx + 1, Ty1 + 1, Gw - 2, Ty2 - Ty1 - 1);
        If Ty2 - Ty1 - 1 - (Sy2 - Sy1 + 1) > 0 Then P := ((Ny - Ty1 - 1) * 1000) Div (Ty2 - Ty1 - 1 - (Sy2 - Sy1 + 1))
        Else P := 0;
        SendMsg(Ow, WM_VSLID, Hd, MaxL(0, MinL(1000, P)), 0, 0, 0);
        Exit;
      End;
    End
    Else Exit;
    SendMsg(Ow, WM_ARROWED, Hd, Rp, 0, 0, 0);
    { repetition tant que le bouton reste enfonce }
    P := 0;
    While (GemMb And 1) <> 0 Do
    Begin
      AesWaitTick;
      Inc(P);
      If (P > 25) And ((P Mod 6) = 0) And (App[Ow].MsgN = 0) Then SendMsg(Ow, WM_ARROWED, Hd, Rp, 0, 0, 0);
      If Unwinding Then Break;
    End;
    Exit;
  End;
  { ligne du bas }
  If WHRow(K) And (My >= Y + H - 1 - Gh) Then
  Begin
    HTrack(Hd, Ty, Tx1, Tx2, Sx1, Sx2);
    If ((K And W_LFARROW) <> 0) And (Mx < Tx1) Then Rp := 6
    Else If ((K And W_RTARROW) <> 0) And (Mx > Tx2) Then Rp := 7
    Else If (K And W_HSLIDE) <> 0 Then
    Begin
      If Mx < Sx1 Then Rp := 4
      Else If Mx > Sx2 Then Rp := 5
      Else
      Begin
        Nx := Sx1; Ny := Ty + 1;
        DragBox(Sx2 - Sx1 + 1, Gh - 2, Nx, Ny, Tx1 + 1, Ty + 1, Tx2 - Tx1 - 1, Gh - 2);
        If Tx2 - Tx1 - 1 - (Sx2 - Sx1 + 1) > 0 Then P := ((Nx - Tx1 - 1) * 1000) Div (Tx2 - Tx1 - 1 - (Sx2 - Sx1 + 1))
        Else P := 0;
        SendMsg(Ow, WM_HSLID, Hd, MaxL(0, MinL(1000, P)), 0, 0, 0);
        Exit;
      End;
    End
    Else Exit;
    SendMsg(Ow, WM_ARROWED, Hd, Rp, 0, 0, 0);
    P := 0;
    While (GemMb And 1) <> 0 Do
    Begin
      AesWaitTick;
      Inc(P);
      If (P > 25) And ((P Mod 6) = 0) And (App[Ow].MsgN = 0) Then SendMsg(Ow, WM_ARROWED, Hd, Rp, 0, 0, 0);
      If Unwinding Then Break;
    End;
    Exit;
  End;
End;

{ ==================================================================== }
{ AES : evenements, gestionnaire d'ecran, accessoires de bureau         }
{ ==================================================================== }
{ Le programme principal (ou le bureau) est l'application 0. Les
  accessoires (.ACC) sont des coroutines : quand un accessoire attend un
  evenement (evnt_*), son contexte est mis de cote et son niveau
  d'execution se termine ; il reprend quand son evenement arrive, pendant
  qu'une autre application attend dans l'AES. }

Const
  MU_KEYBD = 1; MU_BUTTON = 2; MU_M1 = 4; MU_M2 = 8; MU_MESAG = 16; MU_TIMER = 32;

Type
  TEvRes = Record
    Which, Mx, My, Mb, Ks, Key, Clicks : LongInt;
  End;

Var
  AccCur : LongInt;                     { accessoire en cours d'execution (0 : aucun) }
  SmPrevMb : LongInt;
  BtnEaten : Boolean;                   { le clic appartient au gestionnaire d'ecran }
  BtnTarget : LongInt;
  DClickMs : LongInt;
  DClickSpeed : LongInt;
  AesBusy : LongInt;                    { > 0 : un dialogue modal de l'AES est ouvert }

Function InAcc : Boolean;
Begin
  InAcc := AccCur > 0;
End;

Procedure SendMsg(Ap, Typ, A3, A4, A5, A6, A7 : LongInt);
Var I, X1, Y1, X2, Y2 : LongInt;
Begin
  If (Ap < 0) Or (Ap >= MaxApp) Or Not App[Ap].Used Or App[Ap].Dead Then Exit;
  If Typ = WM_REDRAW Then
    For I := 0 To App[Ap].MsgN - 1 Do
      If (App[Ap].Msg[I, 0] = WM_REDRAW) And (App[Ap].Msg[I, 3] = A3) Then
      Begin
        X1 := MinL(A4, App[Ap].Msg[I, 4]); Y1 := MinL(A5, App[Ap].Msg[I, 5]);
        X2 := MaxL(A4 + A6, App[Ap].Msg[I, 4] + App[Ap].Msg[I, 6]);
        Y2 := MaxL(A5 + A7, App[Ap].Msg[I, 5] + App[Ap].Msg[I, 7]);
        App[Ap].Msg[I, 4] := X1; App[Ap].Msg[I, 5] := Y1;
        App[Ap].Msg[I, 6] := X2 - X1; App[Ap].Msg[I, 7] := Y2 - Y1;
        Exit;
      End;
  If App[Ap].MsgN >= MsgQLen Then Exit;
  I := App[Ap].MsgN;
  App[Ap].Msg[I, 0] := Typ; App[Ap].Msg[I, 1] := 0; App[Ap].Msg[I, 2] := 0;
  App[Ap].Msg[I, 3] := A3; App[Ap].Msg[I, 4] := A4; App[Ap].Msg[I, 5] := A5;
  App[Ap].Msg[I, 6] := A6; App[Ap].Msg[I, 7] := A7;
  Inc(App[Ap].MsgN);
End;

Procedure PutMsgRaw(Ap, Buf : LongInt);
Var I, N : LongInt;
Begin
  If (Ap < 0) Or (Ap >= MaxApp) Or Not App[Ap].Used Then Exit;
  If App[Ap].MsgN >= MsgQLen Then Exit;
  N := App[Ap].MsgN;
  For I := 0 To 7 Do App[Ap].Msg[N, I] := SRWs(Buf + I * 2);
  Inc(App[Ap].MsgN);
End;

Function PopMsg(Ap, Buf : LongInt) : Boolean;
Var I, J : LongInt;
Begin
  PopMsg := False;
  If App[Ap].MsgN = 0 Then Exit;
  For I := 0 To 7 Do SWW(Buf + I * 2, App[Ap].Msg[0, I]);
  For J := 0 To App[Ap].MsgN - 2 Do
    For I := 0 To 7 Do App[Ap].Msg[J, I] := App[Ap].Msg[J + 1, I];
  Dec(App[Ap].MsgN);
  PopMsg := True;
End;

Function FocusApp : LongInt;
Var T : LongInt;
Begin
  T := WTop;
  If (T > 0) And App[Win[T].Owner].Used And Not App[Win[T].Owner].Dead Then FocusApp := Win[T].Owner
  Else FocusApp := 0;
End;

Function KeyWord(K : LongInt) : LongInt;
Begin
  KeyWord := (((K Shr 16) And $FF) Shl 8) Or (K And $FF);
End;

{ ---- gestionnaire d'ecran : menus et cadres des fenetres ---- }

Procedure SmStep;
Var Hd, Ti, Bar, Act, Scr : LongInt;
Begin
  If AesBusy > 0 Then Exit;
  { menus deroulants au survol }
  If (MenuTree <> 0) And (WinUpd = 0) And (WinMctrl = 0) And (GemMy < DeskY) And ((GemMb And 1) = 0) Then
  Begin
    MenuParts(MenuTree, Bar, Act, Scr);
    Ti := ObjFind(MenuTree, Act, 1, GemMx, GemMy);
    If (Ti >= 0) And (Ti <> Act) And (OType(MenuTree, Ti) = G_TITLE) Then
    Begin
      Inc(AesBusy);
      MenuTrack(Ti);
      Dec(AesBusy);
    End;
  End;
  { nouveau clic }
  If ((GemMb And 1) <> 0) And ((SmPrevMb And 1) = 0) Then
  Begin
    BtnEaten := False;
    BtnTarget := FocusApp;
    If WinMctrl = 0 Then
    Begin
      If GemMy < DeskY Then BtnEaten := True
      Else
      Begin
        Hd := WFind(GemMx, GemMy);
        If Hd > 0 Then
        Begin
          If (WinUpd = 0) Then
          Begin
            Inc(AesBusy);
            If WBorderClick(Hd, GemMx, GemMy) Then BtnEaten := True
            Else BtnTarget := Win[Hd].Owner;
            Dec(AesBusy);
          End;
        End
        Else BtnTarget := 0;
      End;
    End;
  End;
  If (GemMb And 1) = 0 Then BtnEaten := False;
  SmPrevMb := GemMb;
End;

{ ---- verification des evenements (sans attente) ---- }

Function InRect5(Var M : Array Of LongInt) : Boolean;
Var Ins : Boolean;
Begin
  Ins := (GemMx >= M[1]) And (GemMy >= M[2]) And (GemMx < M[1] + M[3]) And (GemMy < M[2] + M[4]);
  If M[0] = 0 Then InRect5 := Ins Else InRect5 := Not Ins;
End;

Function EvCheck(Ap, Fl, Clk, Msk, Sta : LongInt; Var M1, M2 : Array Of LongInt; MsgBuf, Deadline : LongInt;
  Var Rs : TEvRes) : Boolean;
Var K, N, T0, Prev : LongInt;
Begin
  Rs.Which := 0;
  If ((Fl And MU_MESAG) <> 0) And (MsgBuf <> 0) Then
    If PopMsg(Ap, MsgBuf) Then Rs.Which := Rs.Which Or MU_MESAG;
  If ((Fl And MU_KEYBD) <> 0) And (Ap = FocusApp) And KbdAvail Then
  Begin
    K := KbdGet;
    Rs.Key := KeyWord(K);
    Rs.Which := Rs.Which Or MU_KEYBD;
  End;
  If ((Fl And MU_BUTTON) <> 0) And Not BtnEaten And (Ap = BtnTarget) Then
  Begin
    If (Msk And 3) = 0 Then Msk := 1;
    If (GemMb And Msk) = (Sta And Msk) Then
    Begin
      N := 1;
      If (Clk > 1) And ((Sta And Msk) <> 0) Then
      Begin
        { compte les clics suivants pendant le delai du double clic }
        T0 := AesMs; Prev := GemMb;
        While (AesMs - T0 < DClickMs) And (N < Clk) Do
        Begin
          HostIdle(10);
          If Unwinding Then Break;
          If ((GemMb And Msk) <> 0) And ((Prev And Msk) = 0) Then Inc(N);
          Prev := GemMb;
        End;
      End;
      Rs.Clicks := N;
      Rs.Which := Rs.Which Or MU_BUTTON;
    End;
  End;
  If ((Fl And MU_M1) <> 0) And InRect5(M1) Then Rs.Which := Rs.Which Or MU_M1;
  If ((Fl And MU_M2) <> 0) And InRect5(M2) Then Rs.Which := Rs.Which Or MU_M2;
  If ((Fl And MU_TIMER) <> 0) And (AesMs - Deadline >= 0) Then Rs.Which := Rs.Which Or MU_TIMER;
  Rs.Mx := GemMx; Rs.My := GemMy; Rs.Mb := GemMb And 3; Rs.Ks := SRB(M_KBSHIFT) And 15;
  EvCheck := Rs.Which <> 0;
End;

{ ---- accessoires ---- }

Procedure AccResume(Ap : LongInt); Forward;
Procedure GsEvOut(Ap : LongInt; Var Rs : TEvRes); Forward;

Procedure WriteEvOut(Ap : LongInt; Var Rs : TEvRes);
Var A : LongInt;
Begin
  If App[Ap].WOp = 200 Then
  Begin
    GsEvOut(Ap, Rs);
    Exit;
  End;
  A := App[Ap].WIntOut;
  If A = 0 Then Exit;
  Case App[Ap].WOp Of
    20 : SWW(A, Rs.Key);                                   { evnt_keybd }
    21 : Begin SWW(A, Rs.Clicks); SWW(A + 2, Rs.Mx); SWW(A + 4, Rs.My); SWW(A + 6, Rs.Mb); SWW(A + 8, Rs.Ks); End;
    22 : Begin SWW(A, 1); SWW(A + 2, Rs.Mx); SWW(A + 4, Rs.My); SWW(A + 6, Rs.Mb); SWW(A + 8, Rs.Ks); End;
    23, 24, 11 : SWW(A, 1);
  Else
    Begin
      SWW(A, Rs.Which); SWW(A + 2, Rs.Mx); SWW(A + 4, Rs.My); SWW(A + 6, Rs.Mb);
      SWW(A + 8, Rs.Ks); SWW(A + 10, Rs.Key); SWW(A + 12, Rs.Clicks);
    End;
  End;
End;

{ fait avancer les accessoires dont l'evenement est arrive }
Procedure AccRunReady;
Var I : LongInt; Rs : TEvRes;
Begin
  If InAcc Or (RunLevel >= MaxLvl - 6) Then Exit;
  For I := 1 To MaxApp - 1 Do
    If App[I].Used And App[I].IsAcc And App[I].Waiting And Not App[I].Dead Then
    Begin
      If App[I].WOp = 11 Then
      Begin
        { appl_read : messages bruts }
        If App[I].MsgN > 0 Then
        Begin
          If PopMsg(I, App[I].WMsgBuf) Then ;
          SWW(App[I].WIntOut, 1);
          AccResume(I);
        End;
      End
      Else If EvCheck(I, App[I].WFlags, App[I].WClicks, App[I].WMask, App[I].WState, App[I].WM1, App[I].WM2,
        App[I].WMsgBuf, App[I].WDeadline, Rs) Then
      Begin
        WriteEvOut(I, Rs);
        AccResume(I);
      End;
      If Unwinding Then Exit;
    End;
End;

{ un tour d'attente de l'AES }
Procedure AesIdle;
Begin
  HostIdle(10);
  If Unwinding Then Exit;
  SmStep;
  AccRunReady;
End;

{ attente bloquante d'un evenement (programme principal ou bureau) }
Procedure EvWait(Ap, Fl, Clk, Msk, Sta : LongInt; Var M1, M2 : Array Of LongInt; MsgBuf, Ms : LongInt;
  Var Rs : TEvRes);
Var Dl : LongInt;
Begin
  Dl := AesMs + Ms;
  If ((Fl And MU_TIMER) <> 0) And (Ms <= 0) Then
  Begin
    SmStep;
    AccRunReady;
  End;
  Repeat
    If EvCheck(Ap, Fl, Clk, Msk, Sta, M1, M2, MsgBuf, Dl, Rs) Then Exit;
    AesIdle;
  Until Unwinding Or AbortAll;
  Rs.Which := 0;
End;

{ ---- chargement et execution des accessoires ---- }

Procedure AccResume(Ap : LongInt);
Var Sv : TCtx; OldAcc, OldProc, OldPrun, OldApp, Pi : LongInt;
Begin
  CtxSave(Sv);
  OldAcc := AccCur; OldProc := CurProc; OldPrun := SRL(M_PRUN); OldApp := CurApp;
  AccCur := Ap; CurApp := Ap;
  Pi := ProcOfBp(App[Ap].Bp);
  If Pi > 0 Then
  Begin
    CurProc := Pi;
    Proc[Pi].Lvl := RunLevel + 1;
  End;
  SWL(M_PRUN, App[Ap].Bp);
  App[Ap].Waiting := False;
  CtxLoad(App[Ap].Ctx);
  CpuStop := False;
  RunNested;
  AccCur := OldAcc; CurProc := OldProc; CurApp := OldApp;
  SWL(M_PRUN, OldPrun);
  CtxLoad(Sv);
End;

{ l'accessoire courant attend : son contexte est garde, son niveau finit }
Procedure AccBlock(Op, Fl, Clk, Msk, Sta, MsgBuf, Ms, IntOut : LongInt; Var M1, M2 : Array Of LongInt);
Var Ap, I : LongInt;
Begin
  Ap := AccCur;
  App[Ap].WOp := Op; App[Ap].WFlags := Fl; App[Ap].WClicks := Clk; App[Ap].WMask := Msk;
  App[Ap].WState := Sta; App[Ap].WMsgBuf := MsgBuf; App[Ap].WDeadline := AesMs + Ms;
  App[Ap].WIntOut := IntOut;
  For I := 0 To 4 Do Begin App[Ap].WM1[I] := M1[I]; App[Ap].WM2[I] := M2[I]; End;
  CtxSave(App[Ap].Ctx);
  App[Ap].Waiting := True;
  EndLvl[RunLevel] := True;
End;

Procedure AesKillAcc;
Var Ap : LongInt;
Begin
  Ap := AccCur;
  If Ap <= 0 Then Exit;
  App[Ap].Dead := True;
  App[Ap].Waiting := False;
  WKillApp(Ap);
  Log('Accessoire arrete : ' + App[Ap].Name);
  EndLvl[RunLevel] := True;
End;

Function AppNew(IsAcc : Boolean; Bp : LongInt; Nm : String) : LongInt;
Var I, S : LongInt;
Begin
  AppNew := -1;
  If IsAcc Then S := 1 Else S := 0;
  For I := S To MaxApp - 1 Do
  Begin
    If (Not IsAcc) And (I > 0) Then Break;
    If Not App[I].Used Or (Not IsAcc) Then
    Begin
      FillChar(App[I], SizeOf(TApp), 0);
      App[I].Used := True; App[I].IsAcc := IsAcc; App[I].Bp := Bp;
      Nm := UpStr(Nm);
      If Pos('.', Nm) > 0 Then Nm := Copy(Nm, 1, Pos('.', Nm) - 1);
      App[I].Name := Copy(PadR(Nm, 8), 1, 8);
      App[I].MenuId := -1;
      AppNew := I;
      Exit;
    End;
  End;
End;

{ charge et demarre un accessoire (au demarrage du bureau) }
Function AccLoad(Name : String) : Boolean;
Var Bp, Ap, Pi, Need, Sz, Sp : LongInt; IsPas : Boolean; SKb, UKb : LongInt;
Begin
  AccLoad := False;
  Bp := LoadPrg(Name, M_ENV + 100, 0, IsPas, SKb, UKb);
  If Bp < 0 Then Exit;
  Need := 256 + SRL(Bp + 12) + SRL(Bp + 20) + SRL(Bp + 28);
  If IsPas Then Sz := Need + MaxL(SKb * 1024 + 1024, 24 * 1024)
  Else Sz := Need + 8192;
  Sz := (Sz + 15) And Not 15;
  If Sz < SRL(Bp + 4) - Bp Then
  Begin
    Dummy := MShrink(Bp, Sz);
    SWL(Bp + 4, Bp + Sz);
  End;
  Ap := AppNew(True, Bp, PathName(Name));
  Pi := ProcNew;
  If (Ap < 0) Or (Pi < 0) Then
  Begin
    MFreeOwner(Bp);
    Exit;
  End;
  Proc[Pi].Bp := Bp; Proc[Pi].IsAcc := True; Proc[Pi].Parent := 0; Proc[Pi].Name := Copy(PathName(Name), 1, 12);
  { pile : superviseur dans la zone des accessoires, utilisateur au sommet du bloc }
  App[Ap].Ssp := M_ACCSTK + Ap * 1536 - 16;
  CtxSave(App[Ap].Ctx);
  FillChar(App[Ap].Ctx.R, SizeOf(App[Ap].Ctx.R), 0);
  Sp := (SRL(Bp + 4) - 8) And Not 3;
  SWL(Sp + 4, Bp); SWL(Sp, 0);
  App[Ap].Ctx.R[8] := Bp;
  App[Ap].Ctx.R[15] := Sp;
  App[Ap].Ctx.OSP := App[Ap].Ssp;
  App[Ap].Ctx.SR := $0300;
  App[Ap].Ctx.PC := SRL(Bp + 8);
  App[Ap].Ctx.Stop := False;
  { premier lancement : jusqu'a sa premiere attente }
  AccResume(Ap);
  AccLoad := Not App[Ap].Dead;
End;

{ fin du programme principal : nettoyage de l'AES }
Procedure AesMainEnd;
Var I : LongInt;
Begin
  WKillApp(-1);
  MenuTree := 0; MenuOwner := 0;
  DeskTree := 0;
  WinUpd := 0; WinMctrl := 0;
  App[0].MsgN := 0;
  For I := 1 To MaxApp - 1 Do
    If App[I].Used And App[I].IsAcc And Not App[I].Dead Then
    Begin
      App[I].MsgN := 0;
      SendMsg(I, AC_CLOSE, 0, App[I].MenuId, 0, 0, 0);
    End;
  MouseShape(0);
  MouseShow(True);
End;

Procedure AesProcEnd(Bp : LongInt);
Var I : LongInt;
Begin
  If Not AesOn Then Exit;
  If App[0].Used And Not App[0].Host And (App[0].Bp = Bp) Then
  Begin
    AesMainEnd;
    App[0].Used := False;
  End;
  For I := 1 To MaxApp - 1 Do
    If App[I].Used And (App[I].Bp = Bp) Then App[I].Dead := True;
End;

{ ==================================================================== }
{ AES : formulaires (form_*), alertes, glisseurs (graf_*), selecteur    }
{ ==================================================================== }

Var
  AlIcon : Array[1..3] Of LongInt;      { BITBLK des icones d'alerte (dessins d'ATARIST) }

Procedure ModalTick;
Begin
  HostIdle(10);
End;

Procedure WaitRelease;
Begin
  While ((GemMb And 3) <> 0) And Not Unwinding Do ModalTick;
End;

{ ---- icones des alertes : dessinees au demarrage de l'AES ---- }

Procedure IconPlot(D, X, Y : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X > 31) Or (Y > 31) Then Exit;
  SWB(D + Y * 4 + (X Shr 3), SRB(D + Y * 4 + (X Shr 3)) Or ($80 Shr (X And 7)));
End;

Procedure IconGlyph(D, Cx, Y0 : LongInt; C : Char);
Var R, B, G : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    G := Fnt16Dat[Ord(C) * 16 + R];
    For B := 0 To 7 Do
      If (G And ($80 Shr B)) <> 0 Then
      Begin
        IconPlot(D, Cx + B * 2, Y0 + R);
        IconPlot(D, Cx + B * 2 + 1, Y0 + R);
      End;
  End;
End;

Procedure MakeAlertIcons;
Var K, D, X, Y, T : LongInt; Fx, Fy : Double;
Begin
  For K := 1 To 3 Do
  Begin
    D := AesMem(128);
    Case K Of
      1 : Begin
            { triangle }
            For Y := 1 To 30 Do
            Begin
              T := (Y * 15) Div 30;
              For X := 15 - T To 16 + T Do
                If (Y >= 28) Or (X <= 16 - T) Or (X >= 15 + T) Or (X = 15 - T + 1) Or (X = 16 + T - 1) Then IconPlot(D, X, Y);
              If Y >= 29 Then For X := 0 To 31 Do IconPlot(D, X, Y);
            End;
            IconGlyph(D, 8, 11, '!');
          End;
      2 : Begin
            { bulle ronde }
            For Y := 0 To 31 Do
              For X := 0 To 31 Do
              Begin
                Fx := X - 15.5; Fy := Y - 15.5;
                If (Fx * Fx + Fy * Fy <= 15.5 * 15.5) And (Fx * Fx + Fy * Fy >= 13.0 * 13.0) Then IconPlot(D, X, Y);
              End;
            IconGlyph(D, 8, 8, '?');
          End;
    Else
      Begin
        { octogone avec une main levee stylisee }
        For Y := 0 To 31 Do
          For X := 0 To 31 Do
            If (X + Y >= 9) And (X + Y <= 53) And (X - Y <= 22) And (Y - X <= 22) Then
              If Not ((X + Y >= 12) And (X + Y <= 50) And (X - Y <= 19) And (Y - X <= 19) And (X >= 2) And (X <= 29) And (Y >= 2) And (Y <= 29)) Then
                IconPlot(D, X, Y);
        For Y := 8 To 24 Do
        Begin
          IconPlot(D, 10, Y); IconPlot(D, 11, Y);
          IconPlot(D, 13, Y - 2); IconPlot(D, 14, Y - 2);
          IconPlot(D, 16, Y - 2); IconPlot(D, 17, Y - 2);
          IconPlot(D, 19, Y); IconPlot(D, 20, Y);
        End;
        For Y := 18 To 25 Do For X := 10 To 22 Do IconPlot(D, X, Y);
      End;
    End;
    AlIcon[K] := AesMem(14);
    SWL(AlIcon[K], D); SWW(AlIcon[K] + 4, 4); SWW(AlIcon[K] + 6, 32);
    SWW(AlIcon[K] + 8, 0); SWW(AlIcon[K] + 10, 0); SWW(AlIcon[K] + 12, 1);
  End;
End;

{ ---- form_do ---- }

Function NextEdit(T, Cur, Dir : LongInt) : LongInt;
Var I, N, Best : LongInt;
Begin
  N := 0;
  While ((OFlags(T, N) And OF_LASTOB) = 0) And (N < 2000) Do Inc(N);
  Best := Cur;
  If Dir > 0 Then
  Begin
    For I := Cur + 1 To N Do
      If ((OFlags(T, I) And OF_EDITABLE) <> 0) And ((OFlags(T, I) And OF_HIDETREE) = 0) Then
      Begin
        NextEdit := I;
        Exit;
      End;
  End
  Else
    For I := Cur - 1 DownTo 0 Do
      If ((OFlags(T, I) And OF_EDITABLE) <> 0) And ((OFlags(T, I) And OF_HIDETREE) = 0) Then
      Begin
        NextEdit := I;
        Exit;
      End;
  NextEdit := Best;
End;

Function FindDefault(T : LongInt) : LongInt;
Var N : LongInt;
Begin
  FindDefault := -1;
  N := 0;
  Repeat
    If ((OFlags(T, N) And OF_DEFAULT) <> 0) And ((OFlags(T, N) And OF_HIDETREE) = 0) Then
    Begin
      FindDefault := N;
      Exit;
    End;
    If (OFlags(T, N) And OF_LASTOB) <> 0 Then Break;
    Inc(N);
  Until N > 2000;
End;

{ selection a la souris d'un objet (form_button) ; rend True pour sortir }
Function FormButton(T, N, Clicks : LongInt; Var Ret : LongInt) : Boolean;
Var Fl, St, P, C, X, Y, Ins, Was : LongInt; In0, In1 : Boolean;
Begin
  FormButton := False;
  Fl := OFlags(T, N); St := OState(T, N);
  If (St And OS_DISABLED) <> 0 Then Exit;
  If (Fl And OF_SELECTABLE) = 0 Then
  Begin
    If (Fl And OF_TOUCHEXIT) <> 0 Then
    Begin
      Ret := N;
      If Clicks > 1 Then Ret := N Or $8000;
      FormButton := True;
    End;
    Exit;
  End;
  If (Fl And OF_RBUTTON) <> 0 Then
  Begin
    P := ObjParent(T, N);
    If P >= 0 Then
    Begin
      C := OHead(T, P);
      While (C >= 0) And (C <> P) Do
      Begin
        If (C <> N) And ((OFlags(T, C) And OF_RBUTTON) <> 0) And ((OState(T, C) And OS_SELECTED) <> 0) Then
          ObjChange(T, C, 0, 0, ScrW, ScrH, OState(T, C) And Not OS_SELECTED, True);
        C := ONext(T, C);
      End;
    End;
    ObjChange(T, N, 0, 0, ScrW, ScrH, St Or OS_SELECTED, True);
    WaitRelease;
  End
  Else If (Fl And OF_TOUCHEXIT) <> 0 Then
  Begin
    ObjChange(T, N, 0, 0, ScrW, ScrH, St Xor OS_SELECTED, True);
  End
  Else
  Begin
    { suivi du pointeur tant que le bouton est enfonce }
    Was := St;
    Ins := St Xor OS_SELECTED;
    ObjChange(T, N, 0, 0, ScrW, ScrH, Ins, True);
    In0 := True;
    ObjOffset(T, N, X, Y);
    While ((GemMb And 1) <> 0) And Not Unwinding Do
    Begin
      ModalTick;
      In1 := (GemMx >= X) And (GemMy >= Y) And (GemMx < X + OW(T, N)) And (GemMy < Y + OH(T, N));
      If In1 <> In0 Then
      Begin
        If In1 Then ObjChange(T, N, 0, 0, ScrW, ScrH, Ins, True)
        Else ObjChange(T, N, 0, 0, ScrW, ScrH, Was, True);
        In0 := In1;
      End;
    End;
    If Not In0 Then Exit;
  End;
  If ((Fl And OF_EXIT) <> 0) Or ((Fl And OF_TOUCHEXIT) <> 0) Then
  Begin
    Ret := N;
    If Clicks > 1 Then Ret := N Or $8000;
    FormButton := True;
  End;
End;

{ place le curseur du champ N au plus pres du point X }
Function EdIdxAt(T, N, Mx : LongInt) : LongInt;
Var I, Cx, Cy, Best, Bd, L : LongInt;
Begin
  L := Length(CStr(SRL(OSpec(T, N))));
  Best := L; Bd := 99999;
  For I := 0 To L Do
  Begin
    EdCurXY(T, N, I, Cx, Cy);
    If Abs(Cx - Mx) < Bd Then Begin Bd := Abs(Cx - Mx); Best := I; End;
  End;
  EdIdxAt := Best;
End;

Function FormDo(T, Start : LongInt) : LongInt;
Var Ed, Idx, K, Sc, C, N, Ret, Clk, T0, Prev, Df : LongInt; Done : Boolean;

  Procedure CurOn;
  Begin
    If Ed > 0 Then EdCursor(T, Ed, Idx);
  End;

Begin
  Inc(AesBusy);
  Ed := Start;
  If (Ed <= 0) Or ((OFlags(T, Ed) And OF_EDITABLE) = 0) Then
  Begin
    Ed := NextEdit(T, 0, 1);
    If (Ed = 0) And ((OFlags(T, 0) And OF_EDITABLE) = 0) Then Ed := 0;
  End;
  If Ed > 0 Then Idx := Length(CStr(SRL(OSpec(T, Ed)))) Else Idx := 0;
  CurOn;
  WaitRelease;
  Prev := 0;
  Ret := -1; Done := False;
  While Not Done Do
  Begin
    ModalTick;
    If Unwinding Then Break;
    If KbdAvail Then
    Begin
      K := KbdGet;
      Sc := (K Shr 16) And $FF; C := K And $FF;
      If (C = 13) Or (Sc = $72) Then
      Begin
        Df := FindDefault(T);
        If Df >= 0 Then
        Begin
          CurOn; Ed := -Ed;
          ObjChange(T, Df, 0, 0, ScrW, ScrH, OState(T, Df) Or OS_SELECTED, True);
          Ret := Df; Done := True;
        End;
      End
      Else If (C = 9) Or ((Sc = $50) And (C = 0)) Or ((Sc = $48) And (C = 0)) Then
      Begin
        If Ed > 0 Then
        Begin
          CurOn;
          If ((Sc = $48) And (C = 0)) Or ((C = 9) And ((SRB(M_KBSHIFT) And 3) <> 0)) Then Ed := NextEdit(T, Ed, -1)
          Else Ed := NextEdit(T, Ed, 1);
          Idx := Length(CStr(SRL(OSpec(T, Ed))));
          CurOn;
        End;
      End
      Else If Ed > 0 Then
      Begin
        CurOn;
        If EdKey(T, Ed, (Sc Shl 8) Or C, Idx) Then EdRedraw(T, Ed);
        CurOn;
      End;
    End;
    If ((GemMb And 1) <> 0) And ((Prev And 1) = 0) Then
    Begin
      N := ObjFind(T, 0, 8, GemMx, GemMy);
      If N < 0 Then Bell
      Else
      Begin
        Clk := 1;
        If (OFlags(T, N) And OF_TOUCHEXIT) <> 0 Then
        Begin
          { double clic ? }
          T0 := AesMs;
          While ((GemMb And 1) <> 0) And (AesMs - T0 < DClickMs) And Not Unwinding Do ModalTick;
          While (AesMs - T0 < DClickMs) And Not Unwinding Do
          Begin
            ModalTick;
            If (GemMb And 1) <> 0 Then Begin Clk := 2; Break; End;
          End;
        End;
        If (OFlags(T, N) And OF_EDITABLE) <> 0 Then
        Begin
          CurOn;
          Ed := N;
          Idx := EdIdxAt(T, N, GemMx);
          CurOn;
        End;
        If Ed > 0 Then CurOn;
        If FormButton(T, N, Clk, Ret) Then Done := True;
        If Not Done And (Ed > 0) Then CurOn;
        If Done Then Ed := -Ed;
      End;
    End;
    Prev := GemMb;
  End;
  If Ed > 0 Then CurOn;
  Dec(AesBusy);
  FormDo := Ret;
End;

{ ---- form_dial, form_center ---- }

Procedure FormCenter(T : LongInt; Var X, Y, W, H : LongInt);
Begin
  W := OW(T, 0); H := OH(T, 0);
  X := (ScrW - W) Div 2; Y := DeskY + (ScrH - DeskY - H) Div 2;
  If Y < DeskY Then Y := DeskY;
  X := X And Not 7;
  SWW(OA(T, 0) + 16, X); SWW(OA(T, 0) + 18, Y);
  X := X - 3; Y := Y - 3; W := W + 6; H := H + 6;
End;

Procedure FormDial(Mode, Lx, Ly, Lw, Lh, X, Y, W, H : LongInt);
Begin
  Case Mode Of
    1 : MoveBox(Lw, Lh, Lx, Ly, X, Y, W, H);
    2 : MoveBox(W, H, X, Y, Lx, Ly, Lw, Lh);
    3 : Begin
          RedrawArea(X, Y, X + W - 1, Y + H - 1);
          If Y < DeskY Then MenuDrawBar;
        End;
  End;
End;

{ ---- form_alert ---- }

Function SplitBar(S : String; Var A : Array Of String) : LongInt;
Var N, P : LongInt;
Begin
  N := 0;
  While (S <> '') And (N <= High(A)) Do
  Begin
    P := Pos('|', S);
    If P = 0 Then Begin A[N] := S; S := ''; End
    Else Begin A[N] := Copy(S, 1, P - 1); Delete(S, 1, P); End;
    Inc(N);
  End;
  SplitBar := N;
End;

Function FormAlert(Def : LongInt; S : String) : LongInt;
Var Ic, P, Nl, Nb, I, Mw, Bw, Tw, Th, X, Y, W, H, Root, Tx, Mark, Ret, Lh, Bh, Fx, Fy, Fw, Fh, B : LongInt;
    Ln : Array[0..5] Of String; Bt : Array[0..2] Of String; Part : String;
Begin
  FormAlert := 1;
  { [icone][ligne|ligne][bouton|bouton] }
  Ic := 0;
  P := Pos('[', S);
  If P > 0 Then
  Begin
    Ic := SVal(Copy(S, P + 1, Pos(']', S) - P - 1), 0);
    Delete(S, 1, Pos(']', S));
  End;
  P := Pos('[', S); Part := '';
  If P > 0 Then
  Begin
    Part := Copy(S, P + 1, Pos(']', S) - P - 1);
    Delete(S, 1, Pos(']', S));
  End;
  Nl := SplitBar(Part, Ln);
  P := Pos('[', S); Part := '';
  If P > 0 Then Part := Copy(S, P + 1, Pos(']', S) - P - 1);
  Nb := SplitBar(Part, Bt);
  If Nb = 0 Then Begin Bt[0] := 'OK'; Nb := 1; End;
  Lh := GlHChar; Bh := GlHChar + 4;
  Mw := 0;
  For I := 0 To Nl - 1 Do Mw := MaxL(Mw, Length(Ln[I]) * 8);
  Bw := 0;
  For I := 0 To Nb - 1 Do Bw := MaxL(Bw, (Length(Bt[I]) + 2) * 8);
  If (Ic < 0) Or (Ic > 3) Then Ic := 0;
  If Ic > 0 Then Tx := 56 Else Tx := 16;
  W := MaxL(Tx + Mw + 16, Nb * (Bw + 16) + 16);
  Th := MaxL(Nl * Lh, 36 * Ord(Ic > 0));
  H := 12 + Th + 12 + Bh + 12;
  Mark := AesMemTop;
  TbBegin(16);
  Root := TbAdd(-1, G_BOX, 0, OS_OUTLINED, $00021100, 0, 0, W, H);
  If Ic > 0 Then TbAdd(Root, G_IMAGE, 0, 0, AlIcon[Ic], 12, 10, 32, 32);
  For I := 0 To Nl - 1 Do
    TbAdd(Root, G_STRING, 0, 0, AesStr(Ln[I]), Tx, 12 + I * Lh, Length(Ln[I]) * 8, Lh);
  B := TbN;
  For I := 0 To Nb - 1 Do
  Begin
    If I + 1 = Def Then P := OF_SELECTABLE Or OF_EXIT Or OF_DEFAULT Else P := OF_SELECTABLE Or OF_EXIT;
    TbAdd(Root, G_BUTTON, P, 0, AesStr(Bt[I]), W - (Nb - I) * (Bw + 16), H - 12 - Bh, Bw, Bh);
  End;
  TbEnd;
  FormCenter(TbTree, Fx, Fy, Fw, Fh);
  ScrSave(Fy - 2, Fy + Fh + 2);
  ObjDraw(TbTree, 0, 8, 0, 0, ScrW, ScrH);
  WaitRelease;
  Ret := FormDo(TbTree, 0);
  ScrRestore;
  If Ret >= B Then FormAlert := (Ret And $7FFF) - B + 1 Else FormAlert := Def;
  AesMemTop := Mark;
  MsDirty := True;
End;

Function FormError(Code : LongInt) : LongInt;
Var S : String;
Begin
  Case Code Of
    2, 18 : S := '[1][Ce fichier est introuvable.|V'#130'rifiez son nom|et le dossier.][ Annuler ]';
    3 : S := '[1][Ce dossier est introuvable.][ Annuler ]';
    4 : S := '[1][Trop de fichiers ouverts.|Fermez une fen'#136'tre.][ Annuler ]';
    5 : S := '[1][Acc'#138's refus'#130' : ce fichier|est prot'#130'g'#130' ou ouvert.][ Annuler ]';
    8, 10, 11 : S := '[3][M'#130'moire insuffisante|pour cette op'#130'ration.][ Annuler ]';
    15 : S := '[1][Ce lecteur n''existe pas|ou ne r'#130'pond pas.][ Annuler ]';
    16 : S := '[1][Impossible de supprimer|le dossier courant.][ Annuler ]';
  Else
    S := '[1][Erreur TOS n'#248' ' + IStr(Code) + '.][ Annuler ]';
  End;
  FormError := FormAlert(1, S);
End;

{ form_keybd : rend False quand le formulaire doit se terminer }
Function FormKeybd(T, Obj, Nxt, Ch : LongInt; Var NewObj, OutCh : LongInt) : Boolean;
Var Sc, C, Df : LongInt;
Begin
  FormKeybd := True;
  NewObj := Obj; OutCh := Ch;
  Sc := (Ch Shr 8) And $FF; C := Ch And $FF;
  If (C = 13) Or (Sc = $72) Then
  Begin
    Df := FindDefault(T);
    If Df >= 0 Then
    Begin
      ObjChange(T, Df, 0, 0, ScrW, ScrH, OState(T, Df) Or OS_SELECTED, True);
      NewObj := Df; OutCh := 0;
      FormKeybd := False;
    End;
  End
  Else If (C = 9) Or ((Sc = $50) And (C = 0)) Then
  Begin
    NewObj := NextEdit(T, Obj, 1); OutCh := 0;
  End
  Else If (Sc = $48) And (C = 0) Then
  Begin
    NewObj := NextEdit(T, Obj, -1); OutCh := 0;
  End;
End;

{ ---- graf_watchbox, graf_slidebox ---- }

Function WatchBox(T, N, InSt, OutSt : LongInt) : LongInt;
Var X, Y : LongInt; In0, In1 : Boolean;
Begin
  ObjOffset(T, N, X, Y);
  In0 := True;
  ObjChange(T, N, 0, 0, ScrW, ScrH, InSt, True);
  While ((GemMb And 1) <> 0) And Not Unwinding Do
  Begin
    ModalTick;
    In1 := (GemMx >= X) And (GemMy >= Y) And (GemMx < X + OW(T, N)) And (GemMy < Y + OH(T, N));
    If In1 <> In0 Then
    Begin
      If In1 Then ObjChange(T, N, 0, 0, ScrW, ScrH, InSt, True)
      Else ObjChange(T, N, 0, 0, ScrW, ScrH, OutSt, True);
      In0 := In1;
    End;
  End;
  WatchBox := Ord(In0);
End;

Function SlideBox(T, Par, Ch, Vert : LongInt) : LongInt;
Var Px, Py, Cx, Cy, Pw, Ph, Cw, Chh, Nx, Ny : LongInt;
Begin
  ObjOffset(T, Par, Px, Py); ObjOffset(T, Ch, Cx, Cy);
  Pw := OW(T, Par); Ph := OH(T, Par); Cw := OW(T, Ch); Chh := OH(T, Ch);
  Nx := Cx; Ny := Cy;
  If Vert <> 0 Then DragBox(Cw, Chh, Nx, Ny, Cx, Py, Cw, Ph)
  Else DragBox(Cw, Chh, Nx, Ny, Px, Cy, Pw, Chh);
  If Vert <> 0 Then
  Begin
    If Ph - Chh > 0 Then SlideBox := ((Ny - Py) * 1000) Div (Ph - Chh) Else SlideBox := 0;
  End
  Else If Pw - Cw > 0 Then SlideBox := ((Nx - Px) * 1000) Div (Pw - Cw) Else SlideBox := 0;
End;

{ ==================================================================== }
{ Selecteur de fichiers (fsel_input, fsel_exinput)                      }
{ ==================================================================== }

Const
  FsRows = 10;

Var
  FsN, FsTop : LongInt;
  FsName : Array[0..MaxDirE - 1] Of String[12];
  FsDir : Array[0..MaxDirE - 1] Of Boolean;

Procedure FsRead(Dv : LongInt; Dir, Pat : String);
Var I, J : LongInt; T : String; B : Boolean;
Begin
  FsN := 0; FsTop := 0;
  If VfsList(Dv, Dir, '*.*', $10) < 0 Then Exit;
  For I := 0 To DirTmpN - 1 Do
  Begin
    T := DirTmp^[I].Name;
    If (T = '.') Or (T = '..') Then Continue;
    If ((DirTmp^[I].Attr And $10) = 0) And Not WildMatch(T, Pat) Then Continue;
    FsName[FsN] := T; FsDir[FsN] := (DirTmp^[I].Attr And $10) <> 0;
    Inc(FsN);
  End;
  { dossiers d'abord, puis ordre alphabetique }
  For I := 1 To FsN - 1 Do
    For J := I DownTo 1 Do
    Begin
      If (FsDir[J] And Not FsDir[J - 1]) Or ((FsDir[J] = FsDir[J - 1]) And (FsName[J] < FsName[J - 1])) Then
      Begin
        T := FsName[J]; FsName[J] := FsName[J - 1]; FsName[J - 1] := T;
        B := FsDir[J]; FsDir[J] := FsDir[J - 1]; FsDir[J - 1] := B;
      End
      Else Break;
    End;
End;

{ nom 8.3 <-> texte du champ ("NOMFICHEXT" sans le point) }
Function FsToField(S : String) : String;
Var P : LongInt;
Begin
  P := Pos('.', S);
  If P = 0 Then FsToField := S
  Else FsToField := PadR(Copy(S, 1, P - 1), 8) + Copy(S, P + 1, 3);
End;

Function FsFromField(S : String) : String;
Var A, B : String;
Begin
  A := Trim(Copy(S, 1, 8)); B := Trim(Copy(S, 9, 3));
  If B <> '' Then FsFromField := A + '.' + B Else FsFromField := A;
End;

Function FselInput(Var Path, Fname : String; Title : String) : Boolean;
Var Root, ObTitle, ObPath, ObSel, ObList, ObUp, ObDn, ObTrack, ObSlid, ObClose, ObOk, ObCan, ObDrv, ObItems : LongInt;
    Mark, I, R, Fx, Fy, Fw, Fh, W, H, Lh, PathTed, SelTed, Dv, Ty, Bw : LongInt;
    Dir, Pat, S, P : String; Done, Ok, Dbl : Boolean;

  Procedure SplitPath;
  Var Q : LongInt;
  Begin
    P := UpStr(Path);
    If P = '' Then P := Chr(65 + CurDrv) + ':' + CurDir[CurDrv] + '\*.*';
    If (Length(P) < 2) Or (P[2] <> ':') Then P := Chr(65 + CurDrv) + ':' + P;
    Dv := Ord(P[1]) - 65;
    Q := Length(P);
    While (Q > 0) And (P[Q] <> '\') Do Dec(Q);
    If Q = 0 Then
    Begin
      Pat := Copy(P, 3, 255); Dir := '';
    End
    Else
    Begin
      Pat := Copy(P, Q + 1, 255);
      Dir := Copy(P, 3, Q - 3);
    End;
    If Pat = '' Then Pat := '*.*';
    Path := Chr(65 + Dv) + ':' + Dir + '\' + Pat;
  End;

  Procedure Fill;
  Var I, Ix : LongInt; S2 : String;
  Begin
    For I := 0 To FsRows - 1 Do
    Begin
      Ix := FsTop + I;
      If Ix < FsN Then
      Begin
        If FsDir[Ix] Then S2 := #7' ' + FsName[Ix] Else S2 := '  ' + FsName[Ix];
      End
      Else S2 := '';
      SPutZ(OSpec(TbTree, ObItems + I), PadR(S2, 16));
      SetOState(TbTree, ObItems + I, 0);
    End;
    SPutZ(SRL(PathTed), Copy(Path, 1, 40));
    { curseur de l'ascenseur }
    If FsN > FsRows Then
    Begin
      SWW(OA(TbTree, ObSlid) + 22, MaxL(8, (OH(TbTree, ObTrack) * FsRows) Div FsN));
      SWW(OA(TbTree, ObSlid) + 18, ((OH(TbTree, ObTrack) - OH(TbTree, ObSlid)) * FsTop) Div (FsN - FsRows));
    End
    Else
    Begin
      SWW(OA(TbTree, ObSlid) + 22, OH(TbTree, ObTrack));
      SWW(OA(TbTree, ObSlid) + 18, 0);
    End;
  End;

  Procedure Show;
  Begin
    Fill;
    ObjDraw(TbTree, 0, 8, 0, 0, ScrW, ScrH);
  End;

  Procedure Reload;
  Begin
    Path := Chr(65 + Dv) + ':' + Dir + '\' + Pat;
    FsRead(Dv, Dir, Pat);
    Show;
  End;

Begin
  FselInput := False;
  SplitPath;
  FsRead(Dv, Dir, Pat);
  Lh := GlHChar;
  W := 400; H := 7 * Lh + FsRows * Lh + 24;
  Mark := AesMemTop;
  TbBegin(48);
  Root := TbAdd(-1, G_BOX, 0, OS_OUTLINED, $00021100, 0, 0, W, H);
  If Title = '' Then Title := 'S'#130'lecteur de fichiers';
  ObTitle := TbAdd(Root, G_STRING, 0, 0, AesStr(Title), (W - Length(Title) * 8) Div 2, 6, Length(Title) * 8, Lh);
  TbAdd(Root, G_STRING, 0, 0, AesStr('R'#130'pertoire :'), 12, 6 + Lh + 6, 13 * 8, Lh);
  PathTed := TbTed(Copy(Path, 1, 40), '________________________________________', 'PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP', 40, 3, 0, $1180, 0);
  ObPath := TbAdd(Root, G_FTEXT, OF_EDITABLE, 0, PathTed, 12, 6 + 2 * Lh + 6, 40 * 8, Lh);
  TbAdd(Root, G_STRING, 0, 0, AesStr('S'#130'lection :'), 228, 6 + 3 * Lh + 12, 12 * 8, Lh);
  SelTed := TbTed(FsToField(Fname), '________.___', 'FFFFFFFFFFF', 11, 3, 0, $1180, 0);
  ObSel := TbAdd(Root, G_FTEXT, OF_EDITABLE, 0, SelTed, 228, 6 + 4 * Lh + 12, 12 * 8, Lh);
  Ty := 6 + 3 * Lh + 12;
  ObList := TbAdd(Root, G_BOX, 0, 0, $00FF1100, 12, Ty + Lh + 2, 16 * 8 + 4, FsRows * Lh + 4);
  ObClose := TbAdd(Root, G_BOXCHAR, OF_TOUCHEXIT, 0, $05FF1100, 12, Ty, 20, Lh + 2);
  TbAdd(Root, G_BOXTEXT, 0, 0, TbTed(Copy(Pat, 1, 12), '', '', 12, 3, 2, $1180, 1), 31, Ty, 16 * 8 + 4 - 19, Lh + 2);
  ObUp := TbAdd(Root, G_BOXCHAR, OF_TOUCHEXIT, 0, $01FF1100, 12 + 16 * 8 + 3, Ty + Lh + 2, 20, Lh + 2);
  ObDn := TbAdd(Root, G_BOXCHAR, OF_TOUCHEXIT, 0, $02FF1100, 12 + 16 * 8 + 3, Ty + Lh + 2 + FsRows * Lh + 4 - Lh - 2, 20, Lh + 2);
  ObTrack := TbAdd(Root, G_BOX, OF_TOUCHEXIT, 0, $00FF1141, 12 + 16 * 8 + 3, Ty + 2 * Lh + 3, 20, FsRows * Lh + 4 - 2 * Lh - 6);
  ObSlid := TbAdd(ObTrack, G_BOX, OF_TOUCHEXIT, 0, $00FF1100, 0, 0, 20, 16);
  ObItems := TbN;
  For I := 0 To FsRows - 1 Do
    TbAdd(ObList, G_STRING, OF_TOUCHEXIT Or OF_SELECTABLE, 0, AesMem(18), 2, 2 + I * Lh, 16 * 8, Lh);
  ObDrv := TbN;
  Bw := 32;
  For I := 0 To 2 Do
    TbAdd(Root, G_BUTTON, OF_TOUCHEXIT Or OF_SELECTABLE Or OF_RBUTTON, 0, AesStr(Chr(65 + I) + ':'),
      228 + I * (Bw + 8), Ty + 4 * Lh, Bw, Lh + 2);
  ObOk := TbAdd(Root, G_BUTTON, OF_SELECTABLE Or OF_EXIT Or OF_DEFAULT, 0, AesStr('OK'), 228, H - Lh - 16, 72, Lh + 4);
  ObCan := TbAdd(Root, G_BUTTON, OF_SELECTABLE Or OF_EXIT, 0, AesStr('Annuler'), 312, H - Lh - 16, 72, Lh + 4);
  TbEnd;
  If (Dv >= 0) And (Dv <= 2) Then SetOState(TbTree, ObDrv + Dv, OS_SELECTED);
  FormCenter(TbTree, Fx, Fy, Fw, Fh);
  Inc(AesBusy);
  ScrSave(Fy - 2, Fy + Fh + 2);
  Show;
  Done := False; Ok := False;
  While Not Done And Not Unwinding Do
  Begin
    R := FormDo(TbTree, ObSel);
    If R < 0 Then Break;
    I := R And $7FFF;
    Dbl := (R And $8000) <> 0;
    If I = ObOk Then
    Begin
      { un nouveau chemin tape dans le champ du repertoire ? }
      S := UpStr(CStr(SRL(PathTed)));
      If S <> UpStr(Path) Then
      Begin
        Path := S;
        SplitPath;
        SetOState(TbTree, ObOk, 0);
        Reload;
        Continue;
      End;
      Ok := True; Done := True;
    End
    Else If I = ObCan Then Done := True
    Else If I = ObClose Then
    Begin
      If Dir <> '' Then Dir := PathDir(Dir);
      Reload;
    End
    Else If I = ObUp Then
    Begin
      If FsTop > 0 Then Begin Dec(FsTop); Show; End;
    End
    Else If I = ObDn Then
    Begin
      If FsTop + FsRows < FsN Then Begin Inc(FsTop); Show; End;
    End
    Else If (I = ObTrack) Or (I = ObSlid) Then
    Begin
      If I = ObSlid Then
      Begin
        R := SlideBox(TbTree, ObTrack, ObSlid, 1);
        FsTop := (R * MaxL(0, FsN - FsRows)) Div 1000;
      End
      Else
      Begin
        ObjOffset(TbTree, ObSlid, Fx, Fy);
        If GemMy < Fy Then FsTop := MaxL(0, FsTop - FsRows)
        Else FsTop := MaxL(0, MinL(FsN - FsRows, FsTop + FsRows));
      End;
      Show;
    End
    Else If (I >= ObDrv) And (I < ObDrv + 3) Then
    Begin
      If DrvOk(I - ObDrv) Then
      Begin
        Dv := I - ObDrv; Dir := '';
        Reload;
      End
      Else Bell;
    End
    Else If (I >= ObItems) And (I < ObItems + FsRows) Then
    Begin
      R := FsTop + I - ObItems;
      If R < FsN Then
      Begin
        If FsDir[R] Then
        Begin
          Dir := Dir + '\' + FsName[R];
          Reload;
        End
        Else
        Begin
          SPutZ(SRL(SelTed), FsToField(FsName[R]));
          ObjDraw(TbTree, ObSel, 0, 0, 0, ScrW, ScrH);
          If Dbl Then Begin Ok := True; Done := True; End;
        End;
      End;
      SetOState(TbTree, I, 0);
    End;
  End;
  ScrRestore;
  Dec(AesBusy);
  If Ok Then
  Begin
    Fname := FsFromField(CStr(SRL(SelTed)));
    FselInput := True;
  End;
  AesMemTop := Mark;
End;

{ ==================================================================== }
{ AES : appels des programmes (TRAP #2, D0 = C8h)                       }
{ ==================================================================== }

Var
  AC, AG, AI, AO, AAi, AAo : LongInt;    { tableaux du AESPB }
  WinRl : TRl;
  WinRlI, WinRlH : LongInt;
  ShelCmd, ShelTail : String;           { programme en cours (shel_read) }
  ShelNext, ShelNextTail : String;      { programme demande par shel_write }
  ShelNextGem : Boolean;
  ShelBuf : LongInt;                    { DESKTOP.INF en memoire (shel_get / shel_put) }
  ShelBufLen : LongInt;
  ScrpDir : String;
  AesBaseMark : LongInt;

Function AIn(N : LongInt) : LongInt; Begin AIn := SRWs(AI + N * 2); End;
Function AAd(N : LongInt) : LongInt; Begin AAd := SRL(AAi + N * 4); End;
Procedure AOut(N, V : LongInt); Begin SWW(AO + N * 2, V); End;

Procedure AesGeometry;
Begin
  GlWChar := 8;
  GlHChar := CellH;
  GlWBox := 16;
  GlHBox := GlHChar + 3;
  DeskX := 0; DeskY := GlHBox; DeskW := ScrW; DeskH := ScrH - DeskY;
  If ScrPlanes = 1 Then Begin DeskPat := 4; DeskCol := 1; End
  Else Begin DeskPat := 7; DeskCol := 3; End;
End;

Procedure GsInit; Forward;

Procedure AesInit;
Begin
  FillChar(App, SizeOf(App), 0);
  FillChar(Win, SizeOf(Win), 0);
  WCount := 0; WinUpd := 0; WinMctrl := 0;
  DeskTree := 0; MenuTree := 0; MenuOwner := 0;
  AccN := 0; AccCur := 0; CurApp := 0;
  DClickMs := 330; DClickSpeed := 2;
  AesMemTop := M_AESMEM; AesMemEnd := M_TPA - $4000;
  AesScr := AesMem(1024);
  GsInit;
  PbAdr := AesMem(32);
  ShelBuf := AesMem(1024); ShelBufLen := 0;
  MakeAlertIcons;
  AesGeometry;
  ScrpDir := 'C:\CLIPBRD';
  ShelCmd := ''; ShelTail := ''; ShelNext := '';
  AesBaseMark := AesMemTop;
  AesOn := True;
End;

{ applique la nouvelle resolution a l'AES }
Procedure AesResChanged;
Begin
  AesGeometry;
End;

{ recherche d'un fichier : tel quel, dossier du programme, racine, PATH }
Function ShelFind(N : String) : String;
Var P, D : String; I : LongInt;
Begin
  ShelFind := '';
  If VfsExists(N) Then Begin ShelFind := N; Exit; End;
  P := PathName(N);
  If ShelCmd <> '' Then
  Begin
    D := ShelCmd;
    I := Length(D);
    While (I > 0) And (D[I] <> '\') Do Dec(I);
    D := Copy(D, 1, I) + P;
    If VfsExists(D) Then Begin ShelFind := D; Exit; End;
  End;
  D := Chr(65 + CurDrv) + ':\' + P;
  If VfsExists(D) Then Begin ShelFind := D; Exit; End;
  D := 'C:\' + P;
  If VfsExists(D) Then Begin ShelFind := D; Exit; End;
  D := 'A:\' + P;
  If DrvOk(0) And VfsExists(D) Then ShelFind := D;
End;

Function RsrcLoad(Ap : LongInt; N : String) : Boolean;
Var F, Buf : PBytes; Len, A, I : LongInt; P : String;
Begin
  RsrcLoad := False;
  P := ShelFind(N);
  If P = '' Then Exit;
  If Not VfsLoad(P, Buf, Len) Then Exit;
  A := MAlloc(Len + 16, CurBp);
  If A = 0 Then
  Begin
    BigFree(Buf, Len + 16);
    Exit;
  End;
  For I := 0 To Len - 1 Do Ram^[A + I] := Buf^[I];
  BigFree(Buf, Len + 16);
  RscFix(A);
  App[Ap].Rsc := A; App[Ap].RscLen := Len;
  F := Nil;
  If F = Nil Then ;
  RsrcLoad := True;
End;

Procedure GlobalSet(Ap, G : LongInt);
Var R : TRsc;
Begin
  If G = 0 Then Exit;
  SWW(G, $0140); SWW(G + 2, 1); SWW(G + 4, Ap);
  If App[Ap].Rsc <> 0 Then
  Begin
    RscInfo(App[Ap].Rsc, R);
    SWL(G + 10, R.TrO);
    SWL(G + 14, App[Ap].Rsc);
    SWW(G + 18, App[Ap].RscLen);
  End;
  SWW(G + 20, ScrPlanes);
  SWW(G + 26, 0); SWW(G + 28, DrvBits);
End;

Function EnvFind(Name : String) : LongInt;
Var A, I, L : LongInt; Ok : Boolean;
Begin
  EnvFind := 0;
  A := 0;
  If CurBp <> 0 Then A := SRL(CurBp + 44);
  If A = 0 Then A := M_ENV;
  L := Length(Name);
  While SRB(A) <> 0 Do
  Begin
    Ok := True;
    For I := 1 To L Do
      If UpCase(Chr(SRB(A + I - 1))) <> UpCase(Name[I]) Then Begin Ok := False; Break; End;
    If Ok Then
    Begin
      EnvFind := A + L;
      Exit;
    End;
    While SRB(A) <> 0 Do Inc(A);
    Inc(A);
  End;
End;

Procedure WGetRl(Hd : LongInt);
Var L : TRl; I, X1, Y1, X2, Y2, Wx, Wy, Ww, Wh : LongInt;
Begin
  WinRl.N := 0;
  WinRlI := 0; WinRlH := Hd;
  If (Hd < 0) Or (Hd > MaxWin) Then Exit;
  If (Hd > 0) And Not Win[Hd].Open Then Exit;
  WVisible(Hd, L);
  WWork(Hd, Wx, Wy, Ww, Wh);
  For I := 0 To L.N - 1 Do
  Begin
    X1 := L.X1[I]; Y1 := L.Y1[I]; X2 := L.X2[I]; Y2 := L.Y2[I];
    If RIsect(X1, Y1, X2, Y2, Wx, Wy, Wx + Ww - 1, Wy + Wh - 1) Then RlAdd(WinRl, X1, Y1, X2, Y2);
  End;
End;

Procedure OutRl;
Begin
  If WinRlI < WinRl.N Then
  Begin
    AOut(1, WinRl.X1[WinRlI]); AOut(2, WinRl.Y1[WinRlI]);
    AOut(3, WinRl.X2[WinRlI] - WinRl.X1[WinRlI] + 1); AOut(4, WinRl.Y2[WinRlI] - WinRl.Y1[WinRlI] + 1);
    Inc(WinRlI);
  End
  Else
  Begin
    AOut(1, 0); AOut(2, 0); AOut(3, 0); AOut(4, 0);
  End;
End;

Procedure WindGet(Hd, F : LongInt);
Var X, Y, W, H : LongInt;
Begin
  AOut(0, 1);
  If (Hd < 0) Or (Hd > MaxWin) Or ((Hd > 0) And Not Win[Hd].Used) Then
  Begin
    If F <> 10 Then Begin AOut(0, 0); Exit; End;
  End;
  Case F Of
    1 : AOut(1, Win[Hd].Kind);
    2 : Begin AOut(1, Win[Hd].NameA Shr 16); AOut(2, Win[Hd].NameA And $FFFF); End;
    3 : Begin AOut(1, Win[Hd].InfoA Shr 16); AOut(2, Win[Hd].InfoA And $FFFF); End;
    4 : Begin WWork(Hd, X, Y, W, H); AOut(1, X); AOut(2, Y); AOut(3, W); AOut(4, H); End;
    5 : If Hd = 0 Then Begin AOut(1, 0); AOut(2, 0); AOut(3, ScrW); AOut(4, ScrH); End
        Else Begin AOut(1, Win[Hd].X); AOut(2, Win[Hd].Y); AOut(3, Win[Hd].W); AOut(4, Win[Hd].H); End;
    6 : Begin AOut(1, Win[Hd].PX); AOut(2, Win[Hd].PY); AOut(3, Win[Hd].PW); AOut(4, Win[Hd].PH); End;
    7 : If Hd = 0 Then Begin AOut(1, DeskX); AOut(2, DeskY); AOut(3, DeskW); AOut(4, DeskH); End
        Else Begin AOut(1, Win[Hd].FX); AOut(2, Win[Hd].FY); AOut(3, Win[Hd].FW); AOut(4, Win[Hd].FH); End;
    8 : AOut(1, Win[Hd].HSl);
    9 : AOut(1, Win[Hd].VSl);
    10 : Begin AOut(1, WTop); If WTop > 0 Then AOut(2, Win[WTop].Owner) Else AOut(2, 0); End;
    11 : Begin WGetRl(Hd); OutRl; End;
    12 : Begin If WinRlH <> Hd Then WGetRl(Hd); OutRl; End;
    14 : Begin AOut(1, DeskTree Shr 16); AOut(2, DeskTree And $FFFF); AOut(3, DeskRoot); End;
    15 : AOut(1, Win[Hd].HSz);
    16 : AOut(1, Win[Hd].VSz);
    17 : Begin AOut(1, AesScr Shr 16); AOut(2, AesScr And $FFFF); AOut(3, 0); AOut(4, 1024); End;
  Else
    AOut(0, 0);
  End;
End;

Procedure WindSet(Hd, F : LongInt);
Var V : LongInt;
Begin
  AOut(0, 1);
  If (Hd = 0) And (F = 14) Then
  Begin
    DeskTree := (AIn(2) Shl 16) Or (AIn(3) And $FFFF);
    DeskRoot := AIn(4);
    DeskOwner := CurApp;
    If DeskTree <> 0 Then
    Begin
      SWW(OA(DeskTree, 0) + 16, DeskX); SWW(OA(DeskTree, 0) + 18, DeskY);
    End;
    Exit;
  End;
  If (Hd < 1) Or (Hd > MaxWin) Or Not Win[Hd].Used Then
  Begin
    AOut(0, 0);
    Exit;
  End;
  V := (AIn(2) Shl 16) Or (AIn(3) And $FFFF);
  Case F Of
    2 : Begin Win[Hd].NameA := V; If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
    3 : Begin Win[Hd].InfoA := V; If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
    5 : WSetCurr(Hd, AIn(2), AIn(3), AIn(4), AIn(5));
    8 : Begin Win[Hd].HSl := AIn(2); If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
    9 : Begin Win[Hd].VSl := AIn(2); If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
    10 : WSetTop(Hd);
    15 : Begin Win[Hd].HSz := AIn(2); If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
    16 : Begin Win[Hd].VSz := AIn(2); If Win[Hd].Open Then WFrameArea(Hd, 0, 0, ScrW - 1, ScrH - 1); End;
  Else
    AOut(0, 0);
  End;
End;

Procedure MenuBar(T, Show : LongInt);
Begin
  If Show <> 0 Then
  Begin
    MenuTree := T; MenuOwner := CurApp;
    SWW(OA(T, 0) + 20, ScrW);
    If OHead(T, 0) >= 0 Then SWW(OA(T, OHead(T, 0)) + 20, ScrW);
    MenuSetAcc(T);
  End
  Else If (MenuTree = T) Or (T = 0) Then MenuTree := 0;
  MenuDrawBar;
End;

Function MenuRegister(Ap : LongInt; S : String) : LongInt;
Begin
  MenuRegister := -1;
  If AccN >= 6 Then Exit;
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  AccName[AccN] := Copy(S, 1, 22);
  AccApp[AccN] := Ap;
  App[Ap].MenuId := AccN;
  MenuRegister := AccN;
  Inc(AccN);
  If MenuTree <> 0 Then MenuSetAcc(MenuTree);
End;

{ fonctions d'evenement : bloquantes pour le programme principal, suspendues pour un accessoire }
Procedure AesEvent(Op : LongInt);
Var Fl, Clk, Msk, Sta, Ms, Buf, I : LongInt; M1, M2 : Array[0..4] Of LongInt; Rs : TEvRes;
Begin
  Fl := 0; Clk := 1; Msk := 1; Sta := 1; Ms := 0; Buf := 0;
  For I := 0 To 4 Do Begin M1[I] := 0; M2[I] := 0; End;
  Case Op Of
    20 : Fl := MU_KEYBD;
    21 : Begin Fl := MU_BUTTON; Clk := AIn(0); Msk := AIn(1); Sta := AIn(2); End;
    22 : Begin Fl := MU_M1; For I := 0 To 4 Do M1[I] := AIn(I); End;
    23 : Begin Fl := MU_MESAG; Buf := AAd(0); End;
    24 : Begin Fl := MU_TIMER; Ms := (AIn(1) Shl 16) Or (AIn(0) And $FFFF); End;
    25 : Begin
           Fl := AIn(0); Clk := AIn(1); Msk := AIn(2); Sta := AIn(3);
           For I := 0 To 4 Do Begin M1[I] := AIn(4 + I); M2[I] := AIn(9 + I); End;
           Ms := (AIn(15) Shl 16) Or (AIn(14) And $FFFF);
           Buf := AAd(0);
         End;
  End;
  If InAcc Then
  Begin
    If EvCheck(AccCur, Fl, Clk, Msk, Sta, M1, M2, Buf, AesMs + Ms, Rs) Then
    Begin
      App[AccCur].WOp := Op; App[AccCur].WIntOut := AO;
      WriteEvOut(AccCur, Rs);
    End
    Else AccBlock(Op, Fl, Clk, Msk, Sta, Buf, Ms, AO, M1, M2);
    Exit;
  End;
  EvWait(CurApp, Fl, Clk, Msk, Sta, M1, M2, Buf, Ms, Rs);
  App[CurApp].WOp := Op; App[CurApp].WIntOut := AO;
  WriteEvOut(CurApp, Rs);
End;

Procedure AesCall(Pb : LongInt);
Var Op, T, N, X, Y, W, H, I, V, R2 : LongInt; S, S2 : String; Rs : TEvRes;
Begin
  AC := SRL(Pb); AG := SRL(Pb + 4); AI := SRL(Pb + 8); AO := SRL(Pb + 12);
  AAi := SRL(Pb + 16); AAo := SRL(Pb + 20);
  Op := SRW(AC);
  If InAcc Then CurApp := AccCur Else CurApp := 0;
  If Not App[CurApp].Used And (Op <> 10) Then
  Begin
    { programme qui oublie appl_init : on l'enregistre }
    I := AppNew(False, CurBp, ShelCmd);
    If I = 0 Then App[0].Glob := AG;
  End;
  AOut(0, 1);
  Case Op Of
    10 : Begin
           If Not InAcc Then
           Begin
             I := AppNew(False, CurBp, PathName(ShelCmd));
             App[0].Glob := AG;
           End
           Else App[AccCur].Glob := AG;
           GlobalSet(CurApp, AG);
           AOut(0, CurApp);
         End;
    11 : Begin
           N := AIn(1) Div 16;
           If N < 1 Then N := 1;
           If InAcc And (App[AccCur].MsgN = 0) Then
           Begin
             For I := 0 To 4 Do Rs.Which := 0;
             App[AccCur].WOp := 11; App[AccCur].WMsgBuf := AAd(0); App[AccCur].WIntOut := AO;
             CtxSave(App[AccCur].Ctx);
             App[AccCur].Waiting := True;
             EndLvl[RunLevel] := True;
             Exit;
           End;
           For I := 0 To N - 1 Do
           Begin
             While (App[CurApp].MsgN = 0) And Not Unwinding Do AesIdle;
             If Unwinding Then Exit;
             If PopMsg(CurApp, AAd(0) + I * 16) Then ;
           End;
         End;
    12 : Begin
           N := AIn(1) Div 16;
           For I := 0 To N - 1 Do PutMsgRaw(AIn(0), AAd(0) + I * 16);
         End;
    13 : Begin
           S := UpStr(Copy(CStr(AAd(0)), 1, 8));
           S := PadR(S, 8);
           AOut(0, -1);
           For I := 0 To MaxApp - 1 Do
             If App[I].Used And Not App[I].Dead And (App[I].Name = S) Then AOut(0, I);
         End;
    14 : AOut(0, 1);
    15 : AOut(0, 0);
    16 : AOut(0, 1);
    19 : AOut(0, 1);
    20, 21, 22, 23, 24, 25 : AesEvent(Op);
    26 : Begin
           If AIn(1) <> 0 Then
           Begin
             DClickSpeed := MaxL(0, MinL(4, AIn(0)));
             DClickMs := 450 - DClickSpeed * 70;
           End;
           AOut(0, DClickSpeed);
         End;
    30 : MenuBar(AAd(0), AIn(0));
    31 : Begin
           T := AAd(0); N := AIn(0);
           If AIn(1) <> 0 Then SetOState(T, N, OState(T, N) Or OS_CHECKED)
           Else SetOState(T, N, OState(T, N) And Not OS_CHECKED);
         End;
    32 : Begin
           T := AAd(0); N := AIn(0) And $7FFF;
           If AIn(1) <> 0 Then SetOState(T, N, OState(T, N) And Not OS_DISABLED)
           Else SetOState(T, N, OState(T, N) Or OS_DISABLED);
           If (T = MenuTree) And (OType(T, N) = G_TITLE) Then ObjDraw(T, N, 0, 0, 0, ScrW, DeskY);
         End;
    33 : Begin
           T := AAd(0); N := AIn(0);
           If AIn(1) <> 0 Then SetOState(T, N, OState(T, N) And Not OS_SELECTED)
           Else SetOState(T, N, OState(T, N) Or OS_SELECTED);
           If T = MenuTree Then ObjDraw(T, N, 0, 0, 0, ScrW, DeskY);
         End;
    34 : SetOSpec(AAd(0), AIn(0), AAd(1));
    35 : AOut(0, MenuRegister(AIn(0), CStr(AAd(0))));
    40 : ObjAdd(AAd(0), AIn(0), AIn(1));
    41 : ObjDelete(AAd(0), AIn(0));
    42 : ObjDraw(AAd(0), AIn(0), AIn(1), AIn(2), AIn(3), AIn(4), AIn(5));
    43 : AOut(0, ObjFind(AAd(0), AIn(0), AIn(1), AIn(2), AIn(3)));
    44 : Begin ObjOffset(AAd(0), AIn(0), X, Y); AOut(1, X); AOut(2, Y); End;
    45 : ObjOrder(AAd(0), AIn(0), AIn(1));
    46 : Begin
           T := AAd(0); N := AIn(0); V := AIn(2);
           Case AIn(3) Of
             1 : Begin V := Length(CStr(SRL(OSpec(T, N)))); EdCursor(T, N, V); End;
             2 : Begin
                   EdCursor(T, N, V);
                   If EdKey(T, N, AIn(1), V) Then EdRedraw(T, N);
                   EdCursor(T, N, V);
                 End;
             3 : EdCursor(T, N, V);
           End;
           AOut(1, V);
         End;
    47 : ObjChange(AAd(0), AIn(0), AIn(2), AIn(3), AIn(4), AIn(5), AIn(6), AIn(7) <> 0);
    50 : AOut(0, FormDo(AAd(0), AIn(0)));
    51 : FormDial(AIn(0), AIn(1), AIn(2), AIn(3), AIn(4), AIn(5), AIn(6), AIn(7), AIn(8));
    52 : AOut(0, FormAlert(AIn(0), CStr(AAd(0))));
    53 : AOut(0, FormError(AIn(0)));
    54 : Begin FormCenter(AAd(0), X, Y, W, H); AOut(1, X); AOut(2, Y); AOut(3, W); AOut(4, H); End;
    55 : Begin
           If FormKeybd(AAd(0), AIn(0), AIn(1), AIn(2), N, V) Then AOut(0, 1) Else AOut(0, 0);
           AOut(1, N); AOut(2, V);
         End;
    56 : Begin
           N := AIn(0);
           If FormButton(AAd(0), N, AIn(1), V) Then Begin AOut(0, 0); AOut(1, V); End
           Else Begin AOut(0, 1); AOut(1, 0); End;
         End;
    70 : Begin RubberBox(AIn(0), AIn(1), AIn(2), AIn(3), W, H); AOut(1, W); AOut(2, H); End;
    71 : Begin
           X := AIn(2); Y := AIn(3);
           DragBox(AIn(0), AIn(1), X, Y, AIn(4), AIn(5), AIn(6), AIn(7));
           AOut(1, X); AOut(2, Y);
         End;
    72 : MoveBox(AIn(0), AIn(1), AIn(2), AIn(3), AIn(4), AIn(5), AIn(0), AIn(1));
    73 : MoveBox(AIn(2), AIn(3), AIn(0), AIn(1), AIn(4), AIn(5), AIn(6), AIn(7));
    74 : MoveBox(AIn(2), AIn(3), AIn(0), AIn(1), AIn(4), AIn(5), AIn(6), AIn(7));
    75 : AOut(0, WatchBox(AAd(0), AIn(1), AIn(2), AIn(3)));
    76 : AOut(0, SlideBox(AAd(0), AIn(0), AIn(1), AIn(2)));
    77 : Begin AOut(0, 1); AOut(1, GlWChar); AOut(2, GlHChar); AOut(3, GlWBox); AOut(4, GlHBox); End;
    78 : Begin
           N := AIn(0);
           If N = 256 Then MouseHide
           Else If N = 257 Then MouseShow(False)
           Else If N = 255 Then ReadForm(AAd(0))
           Else MouseShape(N);
         End;
    79 : Begin AOut(1, GemMx); AOut(2, GemMy); AOut(3, GemMb And 3); AOut(4, SRB(M_KBSHIFT) And 15); End;
    80 : SPutZ(AAd(0), ScrpDir);
    81 : ScrpDir := CStr(AAd(0));
    90, 91 :
         Begin
           S := CStr(AAd(0)); S2 := CStr(AAd(1));
           If Op = 91 Then
           Begin
             If FselInput(S, S2, CStr(AAd(2))) Then AOut(1, 1) Else AOut(1, 0);
           End
           Else If FselInput(S, S2, '') Then AOut(1, 1) Else AOut(1, 0);
           SPutZ(AAd(0), S); SPutZ(AAd(1), S2);
           AOut(0, 1);
         End;
    100 : AOut(0, WCreate(CurApp, AIn(0), AIn(1), AIn(2), AIn(3), AIn(4)));
    101 : If WOpen(AIn(0), AIn(1), AIn(2), AIn(3), AIn(4)) Then AOut(0, 1) Else AOut(0, 0);
    102 : WClose(AIn(0));
    103 : WDelete(AIn(0));
    104 : WindGet(AIn(0), AIn(1));
    105 : WindSet(AIn(0), AIn(1));
    106 : AOut(0, WFind(AIn(0), AIn(1)));
    107 : Begin
            Case AIn(0) And 3 Of
              0 : If WinUpd > 0 Then Dec(WinUpd);
              1 : Inc(WinUpd);
              2 : If WinMctrl > 0 Then Dec(WinMctrl);
              3 : Inc(WinMctrl);
            End;
          End;
    108 : Begin
            WCalc(AIn(0), AIn(1), AIn(2), AIn(3), AIn(4), AIn(5), X, Y, W, H);
            AOut(1, X); AOut(2, Y); AOut(3, W); AOut(4, H);
          End;
    109 : Begin WKillApp(CurApp); WinUpd := 0; WinMctrl := 0; End;
    110 : Begin
            If RsrcLoad(CurApp, CStr(AAd(0))) Then
            Begin
              GlobalSet(CurApp, AG);
              AOut(0, 1);
            End
            Else AOut(0, 0);
          End;
    111 : Begin
            If App[CurApp].Rsc <> 0 Then Dummy := MFree(App[CurApp].Rsc);
            App[CurApp].Rsc := 0;
          End;
    112 : Begin
            I := RscGaddr(App[CurApp].Rsc, AIn(0), AIn(1));
            SWL(AAo, I);
            If I = 0 Then AOut(0, 0);
          End;
    113 : Begin
            I := RscGaddr(App[CurApp].Rsc, AIn(0), AIn(1));
            If I = 0 Then AOut(0, 0)
            Else
              Case AIn(0) Of
                1 : ;
                5 : Begin
                      V := App[CurApp].Rsc;
                      SWL(V + SRW(V + 10) + AIn(1) * 4, AAd(0));
                    End;
              Else
                SWL(I, AAd(0));
              End;
          End;
    114 : ObFix(AAd(0), AIn(0));
    120 : Begin SPutZ(AAd(0), ShelCmd); SWB(AAd(1), Length(ShelTail)); SPutZ(AAd(1) + 1, ShelTail); End;
    121 : Begin
            If AIn(0) <> 0 Then
            Begin
              ShelNext := CStr(AAd(0));
              S := CStr(AAd(1) + 1);
              ShelNextTail := Copy(S, 1, MinL(SRB(AAd(1)), 125));
              ShelNextGem := AIn(1) <> 0;
            End
            Else ShelNext := '';
          End;
    122 : Begin
            N := MinL(AIn(0), 1024);
            For I := 0 To N - 1 Do SWB(AAd(0) + I, SRB(ShelBuf + I));
          End;
    123 : Begin
            N := MinL(AIn(0), 1023);
            For I := 0 To N - 1 Do SWB(ShelBuf + I, SRB(AAd(0) + I));
            SWB(ShelBuf + N, 0);
            ShelBufLen := N;
          End;
    124 : Begin
            S := ShelFind(CStr(AAd(0)));
            If S <> '' Then SPutZ(AAd(0), S) Else AOut(0, 0);
          End;
    125 : SWL(AAd(0), EnvFind(CStr(AAd(1))));
  Else
    Log('AES : fonction non prise en charge ' + IStr(Op));
    AOut(0, 0);
  End;
  If R2 = 0 Then ;
End;

{ ==================================================================== }
{ Le bureau du GEM (ecrit en Pascal, cote hote)                         }
{ ==================================================================== }
{ Le bureau est l'application 0 de l'AES quand aucun programme ne tourne :
  il se sert des memes fenetres, menus, formulaires et alertes que les
  programmes du ST. Icones des lecteurs et corbeille, fenetres des
  repertoires (icones ou texte, tri, masque), glisser-deposer pour copier
  (Ctrl : deplacer) ou supprimer, nouveau dossier, informations et
  changement de nom, formatage, installation de lecteurs et
  d'applications, preferences, enregistrement de DESKTOP.INF, lancement
  des programmes (.PRG, .APP, .TOS, .TTP) et retour au bureau. }

Const
  MaxDW = 4;
  MaxDIc = 10;
  MaxInst = 16;
  IK_FLOPPY = 0; IK_HARD = 1; IK_TRASH = 2; IK_FOLDER = 3; IK_PROG = 4; IK_DOC = 5;
  IK_PASCAL = 6;                       { icone Personal Pascal du bureau }

Type
  TDWin = Record
    Used : Boolean;
    Hd, Drv : LongInt;
    Dir : String[100];
    N, Top, Cols, Rows, Bytes : LongInt;
    Ent : PDirList;
    Sel : Array[0..MaxDirE - 1] Of Boolean;
    Tree, TreeN, First : LongInt;
  End;
  PDWin = ^TDWin;

  TDIcon = Record
    Used : Boolean;
    Kind, Drv : LongInt;
    Lbl : String[12];
    X, Y : LongInt;
    Sel : Boolean;
  End;

  TInst = Record
    Used : Boolean;
    Prog : String[64];
    Ext : String[3];
    Typ : LongInt;                     { 0 GEM, 1 TOS, 2 TOS avec parametres }
  End;

Var
  DWn : Array[1..MaxDW] Of PDWin;
  DIc : Array[0..MaxDIc - 1] Of TDIcon;
  Inst : Array[0..MaxInst - 1] Of TInst;
  IcData, IcMask : Array[0..6] Of LongInt;
  DkTree, DkMenu, DkMsg : LongInt;
  DkTreeMark : LongInt;
  ViewText : Boolean;
  SortMode : LongInt;
  FileMask : String[12];
  ConfDel, ConfCopy : Boolean;
  DeskRes : LongInt;
  SelWhere : LongInt;                   { -1 rien, 0 bureau, 1..4 fenetre }
  { articles du menu }
  MnAbout, MnOpen, MnInfo, MnNewDir, MnClose, MnCloseW, MnFormat : LongInt;
  MnIcons, MnText, MnSName, MnSDate, MnSSize, MnSType, MnMask : LongInt;
  MnInstD, MnInstA, MnPrefs, MnSaveD, MnPrint, MnQuit : LongInt;
  TDesk, TFile, TView, TOpts : LongInt;
  DkQuit : Boolean;
  DkCellW, DkCellH : LongInt;

{ ---- icones du bureau (dessins d'ATARIST) ---- }

Procedure IcPix(D, X, Y : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X > 31) Or (Y > 31) Then Exit;
  SWB(D + Y * 4 + (X Shr 3), SRB(D + Y * 4 + (X Shr 3)) Or ($80 Shr (X And 7)));
End;

Procedure IcFill(D, X1, Y1, X2, Y2 : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do For X := X1 To X2 Do IcPix(D, X, Y);
End;

Procedure IcFrame(D, X1, Y1, X2, Y2 : LongInt);
Var X, Y : LongInt;
Begin
  For X := X1 To X2 Do Begin IcPix(D, X, Y1); IcPix(D, X, Y2); End;
  For Y := Y1 To Y2 Do Begin IcPix(D, X1, Y); IcPix(D, X2, Y); End;
End;

Procedure MakeIcons;
Var K, D, M, I, Y : LongInt;
Begin
  For K := 0 To 6 Do
  Begin
    D := AesMem(128); M := AesMem(128);
    Case K Of
      IK_PASCAL :
        Begin
          { dessin d'OS2-Zero : une feuille de programme (bandeau en haut),
            le signe d'affectation ":=" de Pascal et un crayon en travers }
          IcFill(M, 2, 1, 29, 30);
          IcFrame(D, 2, 1, 26, 28); IcFill(D, 3, 2, 25, 5);
          IcFill(D, 5, 9, 7, 11); IcFill(D, 5, 15, 7, 17);
          IcFill(D, 11, 10, 21, 11); IcFill(D, 11, 15, 21, 16);
          For I := 0 To 12 Do
          Begin
            IcPix(D, 16 + I, 30 - I); IcPix(D, 17 + I, 30 - I);
            IcPix(D, 18 + I, 30 - I); IcPix(D, 19 + I, 30 - I);
          End;
          For I := 0 To 3 Do IcPix(D, 15 + I, 30);
          For Y := 20 To 26 Do For I := 4 To 12 Do
            If (Y = 20) Or (Y = 23) Or (Y = 26) Then IcPix(D, I, Y);
        End;
      IK_FLOPPY :
        Begin
          IcFill(M, 4, 1, 27, 30);
          IcFrame(D, 4, 1, 27, 30); IcFrame(D, 5, 2, 26, 29);
          IcFrame(D, 10, 2, 21, 10); IcFill(D, 17, 4, 19, 8);
          IcFrame(D, 8, 15, 23, 29);
          For Y := 18 To 26 Do If Odd(Y) Then For I := 10 To 21 Do IcPix(D, I, Y);
        End;
      IK_HARD :
        Begin
          IcFill(M, 1, 8, 30, 25);
          IcFrame(D, 1, 8, 30, 25); IcFrame(D, 2, 9, 29, 24);
          For I := 4 To 27 Do IcPix(D, I, 19);
          IcFill(D, 24, 21, 26, 22);
          For I := 5 To 15 Do If Odd(I) Then IcFill(D, I, 12, I, 16);
        End;
      IK_TRASH :
        Begin
          IcFill(M, 5, 3, 26, 30);
          IcFill(D, 12, 3, 19, 5); IcFill(D, 5, 6, 26, 8);
          For Y := 9 To 30 Do
          Begin
            IcPix(D, 7 + (Y - 9) Div 11, Y); IcPix(D, 24 - (Y - 9) Div 11, Y);
          End;
          For I := 7 To 24 Do IcPix(D, I, 30);
          For Y := 11 To 27 Do Begin IcPix(D, 12, Y); IcPix(D, 16, Y); IcPix(D, 20, Y); End;
        End;
      IK_FOLDER :
        Begin
          IcFill(M, 2, 6, 29, 27);
          IcFrame(D, 2, 9, 29, 27); IcFrame(D, 2, 6, 13, 9);
          For I := 3 To 28 Do IcPix(D, I, 12);
        End;
      IK_PROG :
        Begin
          IcFill(M, 2, 3, 29, 28);
          IcFrame(D, 2, 3, 29, 28); IcFill(D, 3, 4, 28, 8);
          For Y := 12 To 24 Do
          Begin
            I := Abs(Y - 18);
            IcPix(D, 15 - (6 - I), Y); IcPix(D, 16 + (6 - I), Y);
          End;
        End;
    Else
      Begin
        IcFill(M, 6, 1, 25, 30);
        For Y := 1 To 30 Do Begin IcPix(D, 6, Y); IcPix(D, 25, Y); End;
        For I := 6 To 19 Do IcPix(D, I, 1);
        For I := 6 To 25 Do IcPix(D, I, 30);
        For I := 0 To 6 Do Begin IcPix(D, 19 + I, 1 + I); IcPix(D, 19, 1 + I); IcPix(D, 19 + I, 7); End;
        For Y := 11 To 26 Do If (Y Mod 3) = 2 Then For I := 9 To 22 Do IcPix(D, I, Y);
      End;
    End;
    IcData[K] := D; IcMask[K] := M;
  End;
End;

{ ICONBLK pour une icone de type K et le texte S (memoire de l'AES) }
Function NewIconBlk(K : LongInt; S : String; Ch : LongInt) : LongInt;
Var B, Ta : LongInt;
Begin
  B := AesMem(36);
  Ta := AesMem(14);
  SPutZ(Ta, Copy(S, 1, 12));
  SWL(B, IcMask[K]); SWL(B + 4, IcData[K]); SWL(B + 8, Ta);
  SWW(B + 12, $1000 Or (Ch And $FF));
  SWW(B + 14, 4); SWW(B + 16, 4);
  SWW(B + 18, (DkCellW - 32) Div 2); SWW(B + 20, 0); SWW(B + 22, 32); SWW(B + 24, 32);
  SWW(B + 26, 0); SWW(B + 28, 33); SWW(B + 30, DkCellW); SWW(B + 32, 9);
  NewIconBlk := B;
End;

{ ---- arbre du bureau (fond et icones) ---- }

Function DIconKind(I : LongInt) : LongInt;
Begin
  If DIc[I].Kind = 1 Then DIconKind := IK_TRASH
  Else If DIc[I].Kind = 2 Then DIconKind := IK_PASCAL
  Else If DIc[I].Drv >= 2 Then DIconKind := IK_HARD
  Else DIconKind := IK_FLOPPY;
End;

Procedure BuildDeskTree;
Var I, R, Spec : LongInt;
Begin
  AesMemTop := DkTreeMark;
  TbBegin(MaxDIc + 2);
  If ScrPlanes = 1 Then Spec := $00001143 Else Spec := $00001173;
  R := TbAdd(-1, G_BOX, 0, 0, Spec, DeskX, DeskY, DeskW, DeskH);
  For I := 0 To MaxDIc - 1 Do
    If DIc[I].Used Then
    Begin
      If DIc[I].Kind >= 1 Then
        TbAdd(R, G_ICON, OF_SELECTABLE, Ord(DIc[I].Sel) * OS_SELECTED, NewIconBlk(DIconKind(I), DIc[I].Lbl, 0),
          DIc[I].X, DIc[I].Y, DkCellW, 42)
      Else
        TbAdd(R, G_ICON, OF_SELECTABLE, Ord(DIc[I].Sel) * OS_SELECTED, NewIconBlk(DIconKind(I), DIc[I].Lbl, 65 + DIc[I].Drv),
          DIc[I].X, DIc[I].Y, DkCellW, 42);
    End;
  TbEnd;
  DkTree := TbTree;
  DeskTree := DkTree; DeskRoot := 0; DeskOwner := 0;
End;

{ indice de l'icone du bureau representee par l'objet N }
Function DIconOfObj(N : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  DIconOfObj := -1;
  K := 0;
  For I := 0 To MaxDIc - 1 Do
    If DIc[I].Used Then
    Begin
      Inc(K);
      If K = N Then
      Begin
        DIconOfObj := I;
        Exit;
      End;
    End;
End;

Function ObjOfDIcon(I : LongInt) : LongInt;
Var J, K : LongInt;
Begin
  K := 0;
  For J := 0 To I Do If DIc[J].Used Then Inc(K);
  ObjOfDIcon := K;
End;

Procedure DeskIconsRedraw;
Begin
  BuildDeskTree;
  RedrawArea(DeskX, DeskY, DeskX + DeskW - 1, DeskY + DeskH - 1);
End;

{ ---- menus du bureau ---- }

Var
  MbT, MbBar, MbAct, MbScr, MbTx, MbCur, MbBoxW, MbItems : LongInt;
  MbTitles : Array[0..5] Of LongInt;
  MbBoxes : Array[0..5] Of LongInt;
  MbNT : LongInt;

Procedure MenuBegin;
Begin
  TbBegin(80);
  MbT := TbTree;
  TbAdd(-1, G_IBOX, 0, 0, 0, 0, 0, ScrW, ScrH);
  MbBar := TbAdd(0, G_BOX, 0, 0, $00001100, 0, 0, ScrW, DeskY - 1);
  MbAct := TbAdd(MbBar, G_IBOX, 0, 0, 0, 16, 0, ScrW - 32, DeskY - 1);
  MbNT := 0; MbTx := 0;
End;

Function MenuTitle(S : String) : LongInt;
Var T : LongInt;
Begin
  S := ' ' + S + ' ';
  T := TbAdd(MbAct, G_TITLE, 0, 0, AesStr(S), MbTx, 0, Length(S) * 8, DeskY - 1);
  MbTitles[MbNT] := T;
  Inc(MbNT);
  MbTx := MbTx + Length(S) * 8;
  MenuTitle := T;
End;

Procedure MenuScreen;
Begin
  MbScr := TbAdd(0, G_IBOX, 0, 0, 0, 0, DeskY, ScrW, ScrH - DeskY);
End;

Procedure MenuBox(Ti, W : LongInt);
Var X, Tx, Ty : LongInt;
Begin
  ObjOffset(MbT, MbTitles[Ti], Tx, Ty);
  X := Tx;
  If X + W * 8 > ScrW - 2 Then X := ScrW - 2 - W * 8;
  MbCur := TbAdd(MbScr, G_BOX, 0, 0, $00FF1100, X, 0, W * 8, 0);
  MbBoxes[Ti] := MbCur;
  MbBoxW := W; MbItems := 0;
End;

Function MenuItem(S : String; Dis : Boolean) : LongInt;
Var N, St : LongInt;
Begin
  While Length(S) < MbBoxW Do S := S + ' ';
  If Dis Then St := OS_DISABLED Else St := 0;
  N := TbAdd(MbCur, G_STRING, 0, St, AesStr(Copy(S, 1, MbBoxW)), 0, MbItems * GlHChar, MbBoxW * 8, GlHChar);
  Inc(MbItems);
  SWW(OA(MbT, MbCur) + 22, MbItems * GlHChar);
  MenuItem := N;
End;

Function MenuSep : LongInt;
Var S : String;
Begin
  S := '';
  While Length(S) < MbBoxW Do S := S + '-';
  MenuSep := MenuItem(S, True);
End;

Procedure BuildMenu;
Var I : LongInt;
Begin
  MenuBegin;
  TDesk := MenuTitle('Bureau');
  TFile := MenuTitle('Fichier');
  TView := MenuTitle('Affichage');
  TOpts := MenuTitle('Options');
  MenuScreen;
  MenuBox(0, 26);
  MnAbout := MenuItem('  Infos sur le Bureau...', False);
  MenuSep;
  For I := 1 To 6 Do MenuItem('  Accessoire ' + IStr(I), False);
  MenuBox(1, 22);
  MnOpen := MenuItem('  Ouvrir', False);
  MnInfo := MenuItem('  Montrer infos...', False);
  MenuSep;
  MnNewDir := MenuItem('  Nouveau dossier...', False);
  MnClose := MenuItem('  Fermer', False);
  MnCloseW := MenuItem('  Fermer la fen'#136'tre', False);
  MenuSep;
  MnFormat := MenuItem('  Formater...', False);
  MenuSep;
  MnQuit := MenuItem('  Quitter ATARIST', False);
  MenuBox(2, 26);
  MnIcons := MenuItem('  Montrer en ic'#147'nes', False);
  MnText := MenuItem('  Montrer en texte', False);
  MenuSep;
  MnSName := MenuItem('  Trier par nom', False);
  MnSDate := MenuItem('  Trier par date', False);
  MnSSize := MenuItem('  Trier par taille', False);
  MnSType := MenuItem('  Trier par type', False);
  MenuSep;
  MnMask := MenuItem('  Masque des fichiers...', False);
  MenuBox(3, 32);
  MnInstD := MenuItem('  Installer un lecteur...', False);
  MnInstA := MenuItem('  Installer une application...', False);
  MenuSep;
  MnPrefs := MenuItem('  Pr'#130'f'#130'rences...', False);
  MnSaveD := MenuItem('  Enregistrer le Bureau', False);
  MnPrint := MenuItem('  Imprimer l'''#130'cran', False);
  TbEnd;
  DkMenu := MbT;
End;

Procedure MenuChecks;
Begin
  If ViewText Then
  Begin
    SetOState(DkMenu, MnText, OState(DkMenu, MnText) Or OS_CHECKED);
    SetOState(DkMenu, MnIcons, OState(DkMenu, MnIcons) And Not OS_CHECKED);
  End
  Else
  Begin
    SetOState(DkMenu, MnIcons, OState(DkMenu, MnIcons) Or OS_CHECKED);
    SetOState(DkMenu, MnText, OState(DkMenu, MnText) And Not OS_CHECKED);
  End;
  SetOState(DkMenu, MnSName, (OState(DkMenu, MnSName) And Not OS_CHECKED) Or Ord(SortMode = 0) * OS_CHECKED);
  SetOState(DkMenu, MnSDate, (OState(DkMenu, MnSDate) And Not OS_CHECKED) Or Ord(SortMode = 1) * OS_CHECKED);
  SetOState(DkMenu, MnSSize, (OState(DkMenu, MnSSize) And Not OS_CHECKED) Or Ord(SortMode = 2) * OS_CHECKED);
  SetOState(DkMenu, MnSType, (OState(DkMenu, MnSType) And Not OS_CHECKED) Or Ord(SortMode = 3) * OS_CHECKED);
End;

{ ---- fenetres des repertoires ---- }

Function DwPath(K : LongInt) : String;
Begin
  DwPath := Chr(65 + DWn[K]^.Drv) + ':' + DWn[K]^.Dir + '\';
End;

Function DwOfHd(Hd : LongInt) : LongInt;
Var K : LongInt;
Begin
  DwOfHd := 0;
  For K := 1 To MaxDW Do
    If DWn[K]^.Used And (DWn[K]^.Hd = Hd) Then
    Begin
      DwOfHd := K;
      Exit;
    End;
End;

Function ExtOf(N : String) : String;
Var P : LongInt;
Begin
  P := Pos('.', N);
  If P = 0 Then ExtOf := '' Else ExtOf := Copy(N, P + 1, 3);
End;

Function DeLess(Var A, B : TDirE) : Boolean;
Var Da, Db : Boolean;
Begin
  Da := (A.Attr And $10) <> 0; Db := (B.Attr And $10) <> 0;
  If Da <> Db Then Begin DeLess := Da; Exit; End;
  Case SortMode Of
    1 : If A.Date <> B.Date Then Begin DeLess := A.Date > B.Date; Exit; End
        Else If A.Time <> B.Time Then Begin DeLess := A.Time > B.Time; Exit; End;
    2 : If A.Size <> B.Size Then Begin DeLess := A.Size > B.Size; Exit; End;
    3 : If ExtOf(A.Name) <> ExtOf(B.Name) Then Begin DeLess := ExtOf(A.Name) < ExtOf(B.Name); Exit; End;
  End;
  DeLess := A.Name < B.Name;
End;

Procedure DwLoad(K : LongInt);
Var I, J : LongInt; T : TDirE; W : PDWin;
Begin
  W := DWn[K];
  W^.N := 0; W^.Bytes := 0;
  If VfsList(W^.Drv, W^.Dir, '*.*', $10) >= 0 Then
    For I := 0 To DirTmpN - 1 Do
    Begin
      If (DirTmp^[I].Name = '.') Or (DirTmp^[I].Name = '..') Then Continue;
      If ((DirTmp^[I].Attr And $10) = 0) And Not WildMatch(DirTmp^[I].Name, FileMask) Then Continue;
      W^.Ent^[W^.N] := DirTmp^[I];
      W^.Bytes := W^.Bytes + DirTmp^[I].Size;
      Inc(W^.N);
    End;
  { tri par insertion }
  For I := 1 To W^.N - 1 Do
  Begin
    T := W^.Ent^[I]; J := I - 1;
    While (J >= 0) And DeLess(T, W^.Ent^[J]) Do
    Begin
      W^.Ent^[J + 1] := W^.Ent^[J];
      Dec(J);
    End;
    W^.Ent^[J + 1] := T;
  End;
  For I := 0 To W^.N - 1 Do W^.Sel[I] := False;
  W^.Top := 0;
End;

Function EntKind(Var E : TDirE) : LongInt;
Var X : String;
Begin
  If (E.Attr And $10) <> 0 Then EntKind := IK_FOLDER
  Else
  Begin
    X := ExtOf(E.Name);
    If (X = 'PRG') Or (X = 'APP') Or (X = 'TOS') Or (X = 'TTP') Or (X = 'ACC') Then EntKind := IK_PROG
    Else EntKind := IK_DOC;
  End;
End;

Function Dig2(V : LongInt) : String;
Begin
  Dig2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Function EntLine(Var E : TDirE) : String;
Var S, Nm, Ex : String; P : LongInt;
Begin
  Nm := E.Name; Ex := '';
  P := Pos('.', Nm);
  If P > 0 Then Begin Ex := Copy(Nm, P + 1, 3); Nm := Copy(Nm, 1, P - 1); End;
  If (E.Attr And $10) <> 0 Then S := #7' ' Else S := '  ';
  S := S + PadR(Nm, 9) + PadR(Ex, 4);
  If (E.Attr And $10) <> 0 Then S := S + '         '
  Else S := S + PadL(IStr(E.Size), 8) + ' ';
  S := S + ' ' + Dig2(E.Date And 31) + '/' + Dig2((E.Date Shr 5) And 15) + '/' + Dig2(((E.Date Shr 9) + 80) Mod 100);
  S := S + '  ' + Dig2((E.Time Shr 11) And 31) + ':' + Dig2((E.Time Shr 5) And 63);
  EntLine := S;
End;

{ geometrie du contenu et arbre des elements visibles }
Procedure DwBuild(K : LongInt);
Var W : PDWin; Wx, Wy, Ww, Wh, R, I, Ix, Vis, Rw, Lh, Spec : LongInt; S : String;
Begin
  W := DWn[K];
  WWork(W^.Hd, Wx, Wy, Ww, Wh);
  Lh := GlHChar;
  If ViewText Then
  Begin
    W^.Cols := 1;
    W^.Rows := MaxL(1, Wh Div Lh);
  End
  Else
  Begin
    W^.Cols := MaxL(1, Ww Div DkCellW);
    W^.Rows := MaxL(1, Wh Div DkCellH);
  End;
  Rw := (W^.N + W^.Cols - 1) Div W^.Cols;
  If W^.Top > Rw - W^.Rows Then W^.Top := MaxL(0, Rw - W^.Rows);
  If W^.Top < 0 Then W^.Top := 0;
  W^.Tree := AesMem((W^.Cols * (W^.Rows + 1) + 2) * 24);
  TbTree := W^.Tree; TbN := 0;
  R := TbAdd(-1, G_BOX, 0, 0, $00001170, Wx, Wy, Ww, Wh);
  If ScrPlanes = 1 Then SWL(OA(TbTree, R) + 12, $00001100);
  W^.First := W^.Top * W^.Cols;
  Vis := W^.Cols * (W^.Rows + 1);
  For I := 0 To Vis - 1 Do
  Begin
    Ix := W^.First + I;
    If Ix >= W^.N Then Break;
    If W^.Sel[Ix] Then Spec := OS_SELECTED Else Spec := 0;
    If ViewText Then
    Begin
      S := EntLine(W^.Ent^[Ix]);
      TbAdd(R, G_STRING, OF_SELECTABLE, Spec, AesStr(S), 4, I * Lh, Length(S) * 8, Lh);
    End
    Else
      TbAdd(R, G_ICON, OF_SELECTABLE, Spec, NewIconBlk(EntKind(W^.Ent^[Ix]), W^.Ent^[Ix].Name, 0),
        (I Mod W^.Cols) * DkCellW, (I Div W^.Cols) * DkCellH + 4, DkCellW, 42);
  End;
  TbEnd;
  W^.TreeN := TbN;
  { ascenseur }
  If Rw > W^.Rows Then
  Begin
    Win[W^.Hd].VSz := (W^.Rows * 1000) Div Rw;
    Win[W^.Hd].VSl := (W^.Top * 1000) Div MaxL(1, Rw - W^.Rows);
  End
  Else
  Begin
    Win[W^.Hd].VSz := 1000; Win[W^.Hd].VSl := 0;
  End;
End;

Var
  DwInfo : Array[1..MaxDW] Of String[60];
  DwName : Array[1..MaxDW] Of String[110];
  { titre et ligne d'information de chaque fenetre : memoire de l'AES
    reservee une fois pour toutes (DeskStartUi), avant la marque des
    arbres du bureau que BuildDeskTree remet a zero }
  DwNameA, DwInfoA : Array[1..MaxDW] Of LongInt;

{ titre et ligne d'information de la fenetre K, large de Wd points : la
  ligne d'information se raccourcit quand la fenetre est etroite (basse
  resolution), au lieu d'etre coupee au milieu d'un mot }
Procedure DwTitlesW(K, Wd : LongInt);
Var W : PDWin; S, E : String; Nc : LongInt;
Begin
  W := DWn[K];
  DwName[K] := ' ' + DwPath(K) + FileMask + ' ';
  If W^.N > 1 Then E := ' '#130'l'#130'ments' Else E := ' '#130'l'#130'ment';
  Nc := (Wd - 8) Div 8;
  S := ' ' + IStr(W^.Bytes) + ' octets utilis'#130's dans ' + IStr(W^.N) + E + '.';
  If Length(S) > Nc Then S := ' ' + IStr(W^.Bytes) + ' octets dans ' + IStr(W^.N) + E + '.';
  If Length(S) > Nc Then S := ' ' + IStr(W^.Bytes) + ' octets, ' + IStr(W^.N) + E;
  If Length(S) > Nc Then S := ' ' + IStr(W^.Bytes) + ' o, ' + IStr(W^.N) + ' '#130'l.';
  DwInfo[K] := S;
  If DwNameA[K] = 0 Then DwNameA[K] := AesMem(112);
  If DwInfoA[K] = 0 Then DwInfoA[K] := AesMem(64);
  Win[W^.Hd].NameA := DwNameA[K];
  Win[W^.Hd].InfoA := DwInfoA[K];
  SPutZ(Win[W^.Hd].NameA, DwName[K]);
  SPutZ(Win[W^.Hd].InfoA, DwInfo[K]);
End;

Procedure DwTitles(K : LongInt);
Begin
  DwTitlesW(K, Win[DWn[K]^.Hd].W);
End;

{ dessine le contenu de la fenetre K dans la zone (X1..Y2) }
Procedure DwDraw(K, X1, Y1, X2, Y2 : LongInt);
Var L : TRl; I, A1, B1, A2, B2, Mark : LongInt;
Begin
  If Not DWn[K]^.Used Then Exit;
  Mark := AesMemTop;
  DwBuild(K);
  WVisible(DWn[K]^.Hd, L);
  For I := 0 To L.N - 1 Do
  Begin
    A1 := L.X1[I]; B1 := L.Y1[I]; A2 := L.X2[I]; B2 := L.Y2[I];
    If RIsect(A1, B1, A2, B2, X1, Y1, X2, Y2) Then
      ObjDraw(DWn[K]^.Tree, 0, 8, A1, B1, A2 - A1 + 1, B2 - B1 + 1);
  End;
  AesMemTop := Mark;
End;

Procedure DwRefresh(K : LongInt);
Var Wx, Wy, Ww, Wh : LongInt;
Begin
  If Not DWn[K]^.Used Then Exit;
  DwTitles(K);
  WFrameArea(DWn[K]^.Hd, 0, 0, ScrW - 1, ScrH - 1);
  WWork(DWn[K]^.Hd, Wx, Wy, Ww, Wh);
  DwDraw(K, Wx, Wy, Wx + Ww - 1, Wy + Wh - 1);
End;

Procedure DwReloadAll;
Var K : LongInt;
Begin
  For K := 1 To MaxDW Do
    If DWn[K]^.Used Then
    Begin
      DwLoad(K);
      DwRefresh(K);
    End;
End;

Function DwOpen(Drv : LongInt; Dir : String; X, Y, W, H : LongInt) : LongInt;
Var K, I, Hd : LongInt;
Begin
  DwOpen := 0;
  If Not DrvOk(Drv) Then
  Begin
    Dummy := FormAlert(1, '[1][Le lecteur ' + Chr(65 + Drv) + ': ne r'#130'pond pas.|Ins'#130'rez une disquette|(menu Fichier d''ATARIST).][ Annuler ]');
    Exit;
  End;
  K := 0;
  For I := 1 To MaxDW Do If (K = 0) And Not DWn[I]^.Used Then K := I;
  If K = 0 Then
  Begin
    Dummy := FormAlert(1, '[1][Pas plus de quatre|fen'#136'tres sur le Bureau.][ Annuler ]');
    Exit;
  End;
  Hd := WCreate(0, W_NAME Or W_CLOSER Or W_FULLER Or W_MOVER Or W_INFO Or W_SIZER Or W_UPARROW Or W_DNARROW Or W_VSLIDE,
    DeskX, DeskY, DeskW, DeskH);
  If Hd < 0 Then Exit;
  DWn[K]^.Used := True; DWn[K]^.Hd := Hd; DWn[K]^.Drv := Drv; DWn[K]^.Dir := Dir;
  DwLoad(K);
  DwTitles(K);
  If W <= 0 Then
  Begin
    X := 8 + (K - 1) * 24; Y := DeskY + 8 + (K - 1) * 20;
    W := MinL(ScrW - X - 8, 480); H := MinL(ScrH - Y - 8, (DeskH * 2) Div 3);
  End;
  DwTitlesW(K, W);
  If WOpen(Hd, X, Y, W, H) Then ;
  DwOpen := K;
End;

Procedure DwClose(K : LongInt);
Begin
  If Not DWn[K]^.Used Then Exit;
  WDelete(DWn[K]^.Hd);
  DWn[K]^.Used := False;
  If SelWhere = K Then SelWhere := -1;
End;

{ ---- selection ---- }

Procedure SelClear;
Var K, I : LongInt; Ch : Boolean;
Begin
  Ch := False;
  For I := 0 To MaxDIc - 1 Do
    If DIc[I].Sel Then Begin DIc[I].Sel := False; Ch := True; End;
  If Ch Then DeskIconsRedraw;
  For K := 1 To MaxDW Do
    If DWn[K]^.Used Then
    Begin
      Ch := False;
      For I := 0 To DWn[K]^.N - 1 Do If DWn[K]^.Sel[I] Then Begin DWn[K]^.Sel[I] := False; Ch := True; End;
      If Ch Then DwRefresh(K);
    End;
  SelWhere := -1;
End;

Function SelCount(Var Files, Dirs : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  Files := 0; Dirs := 0;
  If SelWhere = 0 Then
  Begin
    For I := 0 To MaxDIc - 1 Do If DIc[I].Used And DIc[I].Sel Then Inc(Dirs);
  End
  Else If SelWhere > 0 Then
  Begin
    K := SelWhere;
    For I := 0 To DWn[K]^.N - 1 Do
      If DWn[K]^.Sel[I] Then
      Begin
        If (DWn[K]^.Ent^[I].Attr And $10) <> 0 Then Inc(Dirs) Else Inc(Files);
      End;
  End;
  SelCount := Files + Dirs;
End;

Function FirstSel(K : LongInt) : LongInt;
Var I : LongInt;
Begin
  FirstSel := -1;
  If K = 0 Then
  Begin
    For I := 0 To MaxDIc - 1 Do If DIc[I].Used And DIc[I].Sel Then Begin FirstSel := I; Exit; End;
  End
  Else If K > 0 Then
    For I := 0 To DWn[K]^.N - 1 Do If DWn[K]^.Sel[I] Then Begin FirstSel := I; Exit; End;
End;

{ ---- boites de dialogue du bureau ---- }

Var
  DgX, DgW : LongInt;

Function DgBegin(Cols, Rows : LongInt; Title : String) : LongInt;
Var R : LongInt;
Begin
  TbBegin(64);
  DgW := Cols * 8;
  R := TbAdd(-1, G_BOX, 0, OS_OUTLINED, $00021100, 0, 0, Cols * 8, Rows * GlHChar);
  If Title <> '' Then
    TbAdd(R, G_STRING, 0, 0, AesStr(Title), (Cols * 8 - Length(Title) * 8) Div 2, GlHChar Div 2, Length(Title) * 8, GlHChar);
  DgBegin := R;
End;

Function DgText(C, Rw : LongInt; S : String) : LongInt;
Begin
  DgText := TbAdd(0, G_STRING, 0, 0, AesStr(S), C * 8, Rw * GlHChar, Length(S) * 8, GlHChar);
End;

Function DgField(C, Rw : LongInt; Lbl, Value : String; Len : LongInt; Valid : String; Var Ted : LongInt) : LongInt;
Var Tm, Vl : String; I : LongInt;
Begin
  Tm := Lbl; Vl := '';
  For I := 1 To Len Do Begin Tm := Tm + '_'; Vl := Vl + Valid; End;
  Ted := TbTed(Value, Tm, Vl, Len, 3, 0, $1180, 0);
  DgField := TbAdd(0, G_FTEXT, OF_EDITABLE, 0, Ted, C * 8, Rw * GlHChar, Length(Tm) * 8, GlHChar);
End;

Function DgButton(C, Rw, Wc : LongInt; S : String; Fl : LongInt) : LongInt;
Begin
  DgButton := TbAdd(0, G_BUTTON, OF_SELECTABLE Or Fl, 0, AesStr(S), C * 8, Rw * GlHChar - 2, Wc * 8, GlHChar + 4);
End;

Function DgRun(Start : LongInt) : LongInt;
Var X, Y, W, H, R : LongInt;
Begin
  TbEnd;
  FormCenter(TbTree, X, Y, W, H);
  Inc(AesBusy);
  ScrSave(Y - 2, Y + H + 2);
  ObjDraw(TbTree, 0, 8, 0, 0, ScrW, ScrH);
  R := FormDo(TbTree, Start);
  ScrRestore;
  Dec(AesBusy);
  If R >= 0 Then R := R And $7FFF;
  DgRun := R;
End;

Function TedStr(Ted : LongInt) : String;
Begin
  TedStr := CStr(SRL(Ted));
End;

{ ---- operations sur les fichiers ---- }

Var
  OpAbort : Boolean;
  OpFiles, OpDirs : LongInt;

Function JoinP(D, N : String) : String;
Begin
  If (D <> '') And (D[Length(D)] = '\') Then JoinP := D + N Else JoinP := D + '\' + N;
End;

Procedure CountTree(P : String; Var Files, Dirs, Bytes : LongInt);
Var Dv, I, N : LongInt; D : String; Nm : Array[0..199] Of String[12]; At : Array[0..199] Of LongInt; Sz : Array[0..199] Of LongInt;
Begin
  D := StNorm(P, Dv);
  If VfsList(Dv, D, '*.*', $10) < 0 Then Exit;
  N := MinL(DirTmpN, 200);
  For I := 0 To N - 1 Do Begin Nm[I] := DirTmp^[I].Name; At[I] := DirTmp^[I].Attr; Sz[I] := DirTmp^[I].Size; End;
  For I := 0 To N - 1 Do
  Begin
    If (Nm[I] = '.') Or (Nm[I] = '..') Then Continue;
    If (At[I] And $10) <> 0 Then
    Begin
      Inc(Dirs);
      CountTree(JoinP(P, Nm[I]), Files, Dirs, Bytes);
    End
    Else
    Begin
      Inc(Files);
      Bytes := Bytes + Sz[I];
    End;
  End;
End;

Function DeleteTree(P : String) : Boolean;
Var Dv, I, N : LongInt; D : String; Nm : Array[0..199] Of String[12]; At : Array[0..199] Of LongInt;
Begin
  DeleteTree := False;
  D := StNorm(P, Dv);
  If VfsList(Dv, D, '*.*', $10) < 0 Then Exit;
  N := MinL(DirTmpN, 200);
  For I := 0 To N - 1 Do Begin Nm[I] := DirTmp^[I].Name; At[I] := DirTmp^[I].Attr; End;
  For I := 0 To N - 1 Do
  Begin
    If (Nm[I] = '.') Or (Nm[I] = '..') Then Continue;
    If (At[I] And $10) <> 0 Then
    Begin
      If Not DeleteTree(JoinP(P, Nm[I])) Then Exit;
    End
    Else If VfsDelete(JoinP(P, Nm[I])) < 0 Then Exit;
  End;
  DeleteTree := VfsRmDir(P) >= 0;
End;

{ nom en double : demande un autre nom ; rend '' pour sauter }
Function AskDup(Var Nm : String) : Boolean;
Var R, Ted, Bc, Bs, Ba : LongInt;
Begin
  AskDup := False;
  DgBegin(40, 9, 'NOM EN DOUBLE');
  DgText(2, 2, 'Un fichier porte d'#130'j'#133' ce nom.');
  DgText(2, 3, 'Donnez un autre nom ou sautez-le.');
  DgField(2, 5, 'Nom : ', FsToField(Nm), 11, 'F', Ted);
  SWL(Ted + 4, AesStr('Nom : ________.___'));
  Bc := DgButton(2, 7, 10, 'Copier', OF_EXIT Or OF_DEFAULT);
  Bs := DgButton(14, 7, 10, 'Sauter', OF_EXIT);
  Ba := DgButton(26, 7, 11, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R = Ba Then OpAbort := True;
  If R = Bc Then
  Begin
    Nm := FsFromField(TedStr(Ted));
    AskDup := Nm <> '';
  End;
End;

Function CopyTree(Src, DstDir : String; Move0 : Boolean) : Boolean;
Var Dv, I, N : LongInt; D, Nm, Dst : String; Nms : Array[0..199] Of String[12]; At : Array[0..199] Of LongInt;
Begin
  CopyTree := False;
  If OpAbort Then Exit;
  Nm := PathName(Src);
  Dst := JoinP(DstDir, Nm);
  While VfsExists(Dst) Do
  Begin
    If Not AskDup(Nm) Then Begin CopyTree := Not OpAbort; Exit; End;
    Dst := JoinP(DstDir, Nm);
  End;
  If VfsIsDir(Src) Then
  Begin
    If VfsMkDir(Dst) < 0 Then Exit;
    D := StNorm(Src, Dv);
    If VfsList(Dv, D, '*.*', $10) < 0 Then Exit;
    N := MinL(DirTmpN, 200);
    For I := 0 To N - 1 Do Begin Nms[I] := DirTmp^[I].Name; At[I] := DirTmp^[I].Attr; End;
    For I := 0 To N - 1 Do
    Begin
      If (Nms[I] = '.') Or (Nms[I] = '..') Then Continue;
      If Not CopyTree(JoinP(Src, Nms[I]), Dst, Move0) Then Exit;
    End;
    If Move0 Then Dummy := VfsRmDir(Src);
    Inc(OpDirs);
  End
  Else
  Begin
    If Move0 And (UpCase(Src[1]) = UpCase(Dst[1])) Then
    Begin
      If VfsRename(Src, Dst) < 0 Then Exit;
    End
    Else
    Begin
      If VfsCopy(Src, Dst) < 0 Then
      Begin
        Dummy := FormAlert(1, '[1][Impossible de copier|' + Nm + '.|Le disque est peut-'#136'tre plein.][ Annuler ]');
        OpAbort := True;
        Exit;
      End;
      If Move0 Then Dummy := VfsDelete(Src);
    End;
    Inc(OpFiles);
  End;
  CopyTree := True;
End;

{ liste des chemins selectionnes }
Var
  SelP : Array[0..199] Of String[80];
  SelN : LongInt;

Procedure GatherSel;
Var K, I : LongInt;
Begin
  SelN := 0;
  If SelWhere = 0 Then
  Begin
    For I := 0 To MaxDIc - 1 Do
      If DIc[I].Used And DIc[I].Sel And (DIc[I].Kind = 0) And (SelN < 200) Then
      Begin
        SelP[SelN] := Chr(65 + DIc[I].Drv) + ':';
        Inc(SelN);
      End;
  End
  Else If SelWhere > 0 Then
  Begin
    K := SelWhere;
    For I := 0 To DWn[K]^.N - 1 Do
      If DWn[K]^.Sel[I] And (SelN < 200) Then
      Begin
        SelP[SelN] := DwPath(K) + DWn[K]^.Ent^[I].Name;
        Inc(SelN);
      End;
  End;
End;

Function ConfirmBox(Title : String; Files, Dirs : LongInt) : Boolean;
Var Bo, R : LongInt;
Begin
  DgBegin(36, 8, Title);
  DgText(4, 2, 'Dossiers  : ' + IStr(Dirs));
  DgText(4, 3, 'Fichiers  : ' + IStr(Files));
  Bo := DgButton(6, 6, 10, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(20, 6, 10, 'Annuler', OF_EXIT);
  R := DgRun(0);
  ConfirmBox := R = Bo;
End;

Procedure CopyDiskContents(Src, DstDir : String);
Var I, N, Dv : LongInt; Nms : Array[0..199] Of String[12];
Begin
  Dv := Ord(UpCase(Src[1])) - 65;
  If VfsList(Dv, '', '*.*', $10) < 0 Then Exit;
  N := MinL(DirTmpN, 200);
  For I := 0 To N - 1 Do Nms[I] := DirTmp^[I].Name;
  For I := 0 To N - 1 Do
  Begin
    If (Nms[I] = '.') Or (Nms[I] = '..') Then Continue;
    If Not CopyTree(Src + '\' + Nms[I], DstDir, False) Then Exit;
  End;
End;

Procedure DoCopy(DstDir : String; Mv : Boolean);
Var I, F, D, B : LongInt; Ttl : String;
Begin
  GatherSel;
  If SelN = 0 Then Exit;
  F := 0; D := 0; B := 0;
  For I := 0 To SelN - 1 Do
    If (Length(SelP[I]) = 2) Or VfsIsDir(SelP[I]) Then
    Begin
      If Length(SelP[I]) > 2 Then Inc(D);
      CountTree(SelP[I], F, D, B);
    End
    Else Inc(F);
  If Mv Then Ttl := 'D'#130'PLACER LES ' + #144'L'#144'MENTS' Else Ttl := 'COPIER LES '#144'L'#144'MENTS';
  If ConfCopy And Not ConfirmBox(Ttl, F, D) Then Exit;
  OpAbort := False; OpFiles := 0; OpDirs := 0;
  MouseShape(2);
  For I := 0 To SelN - 1 Do
  Begin
    If OpAbort Then Break;
    If Length(SelP[I]) = 2 Then
    Begin
      { copie d'un disque entier : son contenu }
      If VfsList(Ord(SelP[I][1]) - 65, '', '*.*', $10) >= 0 Then ;
      CopyDiskContents(SelP[I], DstDir);
    End
    Else If Not CopyTree(SelP[I], DstDir, Mv) Then Break;
  End;
  MouseShape(0);
  DwReloadAll;
End;

Procedure DoDelete;
Var I, F, D, B : LongInt; Ok : Boolean;
Begin
  GatherSel;
  If (SelN = 0) Or (SelWhere <= 0) Then Exit;
  F := 0; D := 0; B := 0;
  For I := 0 To SelN - 1 Do
    If VfsIsDir(SelP[I]) Then
    Begin
      Inc(D);
      CountTree(SelP[I], F, D, B);
    End
    Else Inc(F);
  If ConfDel And Not ConfirmBox('SUPPRIMER LES '#144'L'#144'MENTS', F, D) Then Exit;
  MouseShape(2);
  For I := 0 To SelN - 1 Do
  Begin
    If VfsIsDir(SelP[I]) Then Ok := DeleteTree(SelP[I]) Else Ok := VfsDelete(SelP[I]) >= 0;
    If Not Ok Then
    Begin
      MouseShape(0);
      Dummy := FormAlert(1, '[1][Impossible de supprimer|' + PathName(SelP[I]) + '.|Il est peut-'#136'tre prot'#130'g'#130'.][ Annuler ]');
      Break;
    End;
  End;
  MouseShape(0);
  DwReloadAll;
End;

{ ---- lancement des programmes ---- }

Type
  TDwSave = Record
    Used : Boolean;
    Drv, X, Y, W, H : LongInt;
    Dir : String[100];
  End;

Var
  DwSaved : Array[1..MaxDW] Of TDwSave;
  QuitHook : Boolean;

Procedure DeskStartUi; Forward;

Procedure DeskHide;
Var K : LongInt;
Begin
  For K := 1 To MaxDW Do
  Begin
    DwSaved[K].Used := DWn[K]^.Used;
    If DWn[K]^.Used Then
    Begin
      DwSaved[K].Drv := DWn[K]^.Drv; DwSaved[K].Dir := DWn[K]^.Dir;
      DwSaved[K].X := Win[DWn[K]^.Hd].X; DwSaved[K].Y := Win[DWn[K]^.Hd].Y;
      DwSaved[K].W := Win[DWn[K]^.Hd].W; DwSaved[K].H := Win[DWn[K]^.Hd].H;
      DWn[K]^.Used := False;
    End;
  End;
  WKillApp(-1);
  MenuTree := 0; DeskTree := 0;
  SelWhere := -1;
End;

Function ProgType(P : String) : LongInt;
Var X : String;
Begin
  X := ExtOf(PathName(P));
  If (X = 'TOS') Then ProgType := 1
  Else If X = 'TTP' Then ProgType := 2
  Else If (X = 'PRG') Or (X = 'APP') Then ProgType := 0
  Else ProgType := -1;
End;

Procedure RunOne(Path, Tail : String; Gem : Boolean);
Var I, Rc, Dv : LongInt; D : String;
Begin
  ShelCmd := Path; ShelTail := Tail;
  D := StNorm(Path, Dv);
  CurDrv := Dv; CurDir[Dv] := PathDir(D);
  SWB(M_ENV + 300, Length(Tail));
  For I := 1 To Length(Tail) Do SWB(M_ENV + 300 + I, Ord(Tail[I]));
  SWB(M_ENV + 301 + Length(Tail), 0);
  App[0].Used := False;
  SurfScreen; ClipFull;
  If Gem Then
  Begin
    AClipFull;
    MenuTree := 0;
    MenuDrawBar;
    DrawDeskRect(DeskX, DeskY, DeskX + DeskW - 1, DeskY + DeskH - 1);
    MouseShape(2);
    MouseShow(True);
  End
  Else
  Begin
    MouseHide;
    SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
    ConReset;
    ConClear;
    ConOut(27); ConOut(Ord('e'));
  End;
  ChainName := ''; ShelNext := '';
  Log('Bureau : lancement de ' + Path + ' ' + Tail);
  Rc := DoPexec(0, Path, M_ENV + 300, 0);
  Log('Bureau : fin de ' + Path + ' (code ' + IStr(Rc) + ')');
  If AbortAll Then Exit;
  If Rc < 0 Then
  Begin
    { erreur du GEMDOS : la refaire connaitre }
    AesOn := True;
    DeskStartUi;
    Case Rc Of
      -33, -34 : Dummy := FormError(2);
      -39 : Dummy := FormError(8);
      -66 : Dummy := FormAlert(1, '[1][Ce fichier n''est pas|un programme du ST.][ Annuler ]');
    Else
      Dummy := FormError(-Rc - 31);
    End;
  End;
End;

Procedure DeskLaunch(Path, Tail : String; Typ : LongInt);
Var Gem : Boolean; N : LongInt;
Begin
  DeskHide;
  Gem := Typ = 0;
  N := 0;
  Repeat
    RunOne(Path, Tail, Gem);
    If AbortAll Then Exit;
    If ShiftRes <> DeskRes Then ApplyRes(DeskRes);
    Path := '';
    If ChainName <> '' Then
    Begin
      Path := ChainName; Tail := CStr(M_ENV + 301); Gem := ProgType(Path) = 0;
    End
    Else If ShelNext <> '' Then
    Begin
      Path := ShelNext; Tail := ShelNextTail; Gem := ShelNextGem;
    End;
    Inc(N);
  Until (Path = '') Or (N > 20);
  ShelCmd := ''; ShelTail := '';
  ConOut(27); ConOut(Ord('f'));
  DeskStartUi;
End;

{ demande des parametres d'un programme .TTP }
Function AskParams(Var Tail : String) : Boolean;
Var Ted, Bo, R : LongInt;
Begin
  { 40 colonnes au plus : les dialogues tiennent en basse resolution }
  DgBegin(40, 8, 'PARAM'#138'TRES DU PROGRAMME');
  DgText(2, 2, 'Ligne de commande :');
  DgField(2, 4, '', '', 36, 'X', Ted);
  Bo := DgButton(5, 6, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(23, 6, 12, 'Annuler', OF_EXIT);
  R := DgRun(0);
  Tail := TedStr(Ted);
  AskParams := R = Bo;
End;

Procedure ShowFile(P : String);
Var Buf : PBytes; Len, I, Ln, C, K : LongInt; Quit : Boolean;
Begin
  If Not VfsLoad(P, Buf, Len) Then
  Begin
    Dummy := FormError(2);
    Exit;
  End;
  MouseHide;
  SurfScreen; ClipFull;
  SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
  ConReset; ConClear;
  Ln := 0; Quit := False; I := 0;
  While (I < Len) And Not Quit Do
  Begin
    C := Buf^[I];
    Inc(I);
    If C = 13 Then Continue;
    If C = 10 Then
    Begin
      ConOut(13); ConOut(10);
      Inc(Ln);
      If Ln >= ConRows - 1 Then
      Begin
        ConStr(#27'p-- Suite : Espace   Ligne : Retour   Fin : Q --'#27'q');
        K := WaitKey And $FF;
        ConOut(13); ConOut(27); ConOut(Ord('K'));
        If (K = Ord('q')) Or (K = Ord('Q')) Or (K = 27) Or Unwinding Then Quit := True
        Else If K = 13 Then Ln := ConRows - 2
        Else Ln := 0;
      End;
    End
    Else If C = 9 Then Repeat ConOut(32) Until (ConX Mod 8) = 0
    Else ConOut(C);
  End;
  If Not Quit Then
  Begin
    ConStr(#13#10#27'p-- Fin du fichier : une touche --'#27'q');
    K := WaitKey;
  End;
  BigFree(Buf, Len + 16);
  DeskStartUi;
End;

Procedure PrintFile(P : String);
Var Buf, Ob : PBytes; Len, OLen : LongInt; Q : String;
Begin
  If Not VfsLoad(P, Buf, Len) Then Exit;
  Q := 'C:\IMPRIM.TXT';
  OLen := 0;
  If VfsLoad(Q, Ob, OLen) Then BigFree(Ob, OLen + 16);
  If VfsSave(Q, Buf, Len) Then
    Dummy := FormAlert(1, '[1][Le fichier a '#130't'#130' envoy'#130'|'#133' l''imprimante :|C:\IMPRIM.TXT][ OK ]');
  BigFree(Buf, Len + 16);
End;

{ ouverture d'un fichier (double clic ou Fichier -> Ouvrir) }
Procedure OpenFile(Path : String);
Var T, I, R : LongInt; X, Tail : String;
Begin
  T := ProgType(Path);
  If T >= 0 Then
  Begin
    Tail := '';
    For I := 0 To MaxInst - 1 Do
      If Inst[I].Used And (UpStr(PathName(Inst[I].Prog)) = UpStr(PathName(Path))) Then T := Inst[I].Typ;
    If T = 2 Then
      If Not AskParams(Tail) Then Exit;
    DeskLaunch(Path, Tail, T);
    Exit;
  End;
  X := ExtOf(PathName(Path));
  For I := 0 To MaxInst - 1 Do
    If Inst[I].Used And (Inst[I].Ext = X) And (X <> '') Then
    Begin
      DeskLaunch(Inst[I].Prog, Path, MinL(Inst[I].Typ, 1));
      Exit;
    End;
  R := FormAlert(3, '[2][Que faire de ' + PathName(Path) + ' ?|Ce document n''est associ'#130'|'#133' aucune application.][Afficher|Imprimer|Annuler]');
  If R = 1 Then ShowFile(Path)
  Else If R = 2 Then PrintFile(Path);
End;

{ ---- informations ---- }

Function DateStr(D, T : LongInt) : String;
Begin
  DateStr := Dig2(D And 31) + '/' + Dig2((D Shr 5) And 15) + '/' + IStr(1980 + (D Shr 9)) + '  ' +
    Dig2((T Shr 11) And 31) + ':' + Dig2((T Shr 5) And 63);
End;

Procedure InfoDisk(Dv : LongInt);
Var F, D, B, Fc, Tc, Bpc : LongInt; Lbl : String;
Begin
  If Not DrvOk(Dv) Then
  Begin
    Dummy := FormError(15);
    Exit;
  End;
  MouseShape(2);
  F := 0; D := 0; B := 0;
  CountTree(Chr(65 + Dv) + ':', F, D, B);
  VfsFree(Dv, Fc, Tc, Bpc);
  Lbl := '';
  If VfsList(Dv, '', '*.*', 8) >= 0 Then
    If DirTmpN > 0 Then Lbl := DirTmp^[0].Name;
  MouseShape(0);
  DgBegin(40, 12, 'INFORMATIONS SUR LE DISQUE');
  DgText(3, 2, 'Lecteur          : ' + Chr(65 + Dv) + ':');
  DgText(3, 3, 'Nom du disque    : ' + Lbl);
  DgText(3, 4, 'Dossiers         : ' + IStr(D));
  DgText(3, 5, 'Fichiers         : ' + IStr(F));
  DgText(3, 6, 'Octets utilis'#130's  : ' + IStr(B));
  DgText(3, 7, 'Octets libres    : ' + IStr(Fc * Bpc));
  DgButton(14, 10, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  Dummy := DgRun(0);
End;

Procedure InfoItem(K, Ix : LongInt);
Var E : TDirE; P, Nn : String; Ted, Bo, Rw, Ro, R, F, D, B, Rc, A : LongInt; IsDir : Boolean;
Begin
  E := DWn[K]^.Ent^[Ix];
  P := DwPath(K) + E.Name;
  IsDir := (E.Attr And $10) <> 0;
  If IsDir Then
  Begin
    F := 0; D := 0; B := 0;
    CountTree(P, F, D, B);
    DgBegin(40, 12, 'INFORMATIONS SUR LE DOSSIER');
    DgField(3, 2, 'Nom du dossier : ', FsToField(E.Name), 11, 'F', Ted);
    SWL(Ted + 4, AesStr('Nom du dossier : ________.___'));
    DgText(3, 4, 'Cr'#130#130' le         : ' + DateStr(E.Date, E.Time));
    DgText(3, 5, 'Dossiers        : ' + IStr(D));
    DgText(3, 6, 'Fichiers        : ' + IStr(F));
    DgText(3, 7, 'Octets utilis'#130's : ' + IStr(B));
    Bo := DgButton(6, 10, 12, 'OK', OF_EXIT Or OF_DEFAULT);
    DgButton(22, 10, 12, 'Annuler', OF_EXIT);
    Ro := -1; Rw := -1;
  End
  Else
  Begin
    DgBegin(40, 13, 'INFORMATIONS SUR LE FICHIER');
    DgField(3, 2, 'Nom    : ', FsToField(E.Name), 11, 'F', Ted);
    SWL(Ted + 4, AesStr('Nom    : ________.___'));
    DgText(3, 4, 'Taille : ' + IStr(E.Size) + ' octets');
    DgText(3, 5, 'Date   : ' + DateStr(E.Date, E.Time));
    DgText(3, 7, 'Attributs :');
    Rw := DgButton(3, 9, 16, 'Lecture/'#130'criture', OF_RBUTTON);
    Ro := DgButton(21, 9, 15, 'Lecture seule', OF_RBUTTON);
    If (E.Attr And 1) <> 0 Then SetOState(TbTree, Ro, OS_SELECTED) Else SetOState(TbTree, Rw, OS_SELECTED);
    Bo := DgButton(6, 11, 12, 'OK', OF_EXIT Or OF_DEFAULT);
    DgButton(22, 11, 12, 'Annuler', OF_EXIT);
  End;
  R := DgRun(0);
  If R <> Bo Then Exit;
  Nn := FsFromField(TedStr(Ted));
  If (Nn <> '') And (Nn <> E.Name) Then
  Begin
    Rc := VfsRename(P, DwPath(K) + Nn);
    If Rc < 0 Then Dummy := FormAlert(1, '[1][Impossible de renommer|' + E.Name + '.][ Annuler ]')
    Else P := DwPath(K) + Nn;
  End;
  If Ro >= 0 Then
  Begin
    A := E.Attr And $27;
    If (OState(TbTree, Ro) And OS_SELECTED) <> 0 Then A := A Or 1 Else A := A And Not 1;
    If A <> (E.Attr And $27) Then Dummy := VfsAttr(P, True, A);
  End;
  DwReloadAll;
End;

Procedure DoShowInfo;
Var I : LongInt;
Begin
  If SelWhere = 0 Then
  Begin
    I := FirstSel(0);
    If I < 0 Then Exit;
    If DIc[I].Kind = 1 Then
      Dummy := FormAlert(1, '[1][La corbeille :|d'#130'posez-y des fichiers|ou des dossiers pour|les supprimer.][ OK ]')
    Else If DIc[I].Kind = 2 Then
      Dummy := FormAlert(1, '[1][Personal Pascal :|ouvrez l''ic'#147'ne pour '#130'diter,|compiler et ex'#130'cuter ;|d'#130'posez-y un fichier .PAS|pour l''ouvrir.][ OK ]')
    Else InfoDisk(DIc[I].Drv);
  End
  Else If SelWhere > 0 Then
  Begin
    I := FirstSel(SelWhere);
    If I >= 0 Then InfoItem(SelWhere, I);
  End
  Else Dummy := FormAlert(1, '[1][Choisissez d''abord une|ic'#147'ne ou un fichier.][ OK ]');
End;

Procedure DoNewFolder;
Var K, Ted, Bo, R : LongInt; Nm : String;
Begin
  K := DwOfHd(WTop);
  If K = 0 Then
  Begin
    Dummy := FormAlert(1, '[1][Ouvrez d''abord la fen'#136'tre|o'#151' cr'#130'er le dossier.][ OK ]');
    Exit;
  End;
  DgBegin(36, 8, 'NOUVEAU DOSSIER');
  DgField(4, 3, 'Nom : ', '', 11, 'F', Ted);
  SWL(Ted + 4, AesStr('Nom : ________.___'));
  Bo := DgButton(4, 6, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(20, 6, 12, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R <> Bo Then Exit;
  Nm := FsFromField(TedStr(Ted));
  If Nm = '' Then Exit;
  If VfsMkDir(DwPath(K) + Nm) < 0 Then
    Dummy := FormAlert(1, '[1][Impossible de cr'#130'er|le dossier ' + Nm + '.][ Annuler ]');
  DwLoad(K);
  DwRefresh(K);
End;

Procedure DoFormat;
Var Ted, Ra, Rb, S1, S2, Bf, R, Dv, I : LongInt;
Begin
  Dv := 0;
  If SelWhere = 0 Then
  Begin
    I := FirstSel(0);
    If (I >= 0) And (DIc[I].Kind = 0) And (DIc[I].Drv < 2) Then Dv := DIc[I].Drv;
  End;
  DgBegin(40, 12, 'FORMATER UNE DISQUETTE');
  DgText(3, 2, 'Lecteur :');
  Ra := DgButton(16, 2, 5, 'A:', OF_RBUTTON);
  Rb := DgButton(23, 2, 5, 'B:', OF_RBUTTON);
  SetOState(TbTree, Ra + Dv, OS_SELECTED);
  DgField(3, 4, 'Nom du disque : ', '', 11, 'X', Ted);
  DgText(3, 6, 'Faces   :');
  S1 := DgButton(16, 6, 9, 'Simple', OF_RBUTTON);
  S2 := DgButton(27, 6, 9, 'Double', OF_RBUTTON);
  SetOState(TbTree, S2, OS_SELECTED);
  Bf := DgButton(5, 10, 13, 'Formater', OF_EXIT Or OF_DEFAULT);
  DgButton(22, 10, 13, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R <> Bf Then Exit;
  If (OState(TbTree, Rb) And OS_SELECTED) <> 0 Then Dv := 1 Else Dv := 0;
  If FormAlert(2, '[3][Toutes les donn'#130'es de la|disquette ' + Chr(65 + Dv) + ': seront effac'#130'es.][Formater|Annuler]') <> 1 Then Exit;
  MouseShape(2);
  If (OState(TbTree, S1) And OS_SELECTED) <> 0 Then DiskFormat(Dv, 1, UpStr(TedStr(Ted)))
  Else DiskFormat(Dv, 2, UpStr(TedStr(Ted)));
  MouseShape(0);
  DwReloadAll;
  InfoDisk(Dv);
End;

Procedure DoInstallDrive;
Var TId, TLb, Bi, Bs, R, I, Sel, Dv : LongInt; L : String;
Begin
  Sel := -1;
  If SelWhere = 0 Then Sel := FirstSel(0);
  DgBegin(40, 10, 'INSTALLER UN LECTEUR');
  If (Sel >= 0) And (DIc[Sel].Kind = 0) Then
  Begin
    DgField(3, 2, 'Lettre du lecteur : ', Chr(65 + DIc[Sel].Drv), 1, 'A', TId);
    DgField(3, 4, 'Nom de l''ic'#147'ne  : ', DIc[Sel].Lbl, 12, 'X', TLb);
  End
  Else
  Begin
    DgField(3, 2, 'Lettre du lecteur : ', '', 1, 'A', TId);
    DgField(3, 4, 'Nom de l''ic'#147'ne  : ', '', 12, 'X', TLb);
  End;
  Bi := DgButton(2, 7, 11, 'Installer', OF_EXIT Or OF_DEFAULT);
  Bs := DgButton(15, 7, 11, 'Supprimer', OF_EXIT);
  DgButton(28, 7, 10, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R = Bs Then
  Begin
    If (Sel >= 0) And (DIc[Sel].Kind = 0) Then DIc[Sel].Used := False;
    DeskIconsRedraw;
    Exit;
  End;
  If R <> Bi Then Exit;
  L := UpStr(TedStr(TId));
  If L = '' Then Exit;
  Dv := Ord(L[1]) - 65;
  If (Dv < 0) Or (Dv > 15) Then Exit;
  If (Sel >= 0) And (DIc[Sel].Kind = 0) Then I := Sel
  Else
  Begin
    I := -1;
    For R := 0 To MaxDIc - 1 Do If (I < 0) And Not DIc[R].Used Then I := R;
    If I < 0 Then Exit;
    DIc[I].Used := True; DIc[I].Kind := 0; DIc[I].Sel := False;
    DIc[I].X := 8; DIc[I].Y := DeskH - 2 * DkCellH;
  End;
  DIc[I].Drv := Dv;
  DIc[I].Lbl := TedStr(TLb);
  If DIc[I].Lbl = '' Then DIc[I].Lbl := 'DISQUE ' + Chr(65 + Dv);
  DeskIconsRedraw;
End;

Procedure DoInstallApp;
Var K, Ix, TEx, Bg, Bt, Bp, Bi, Bs, R, I, Slot : LongInt; Nm, P : String;
Begin
  K := SelWhere;
  Ix := -1;
  If K > 0 Then Ix := FirstSel(K);
  If (Ix < 0) Or (ProgType(DWn[K]^.Ent^[Ix].Name) < 0) Then
  Begin
    Dummy := FormAlert(1, '[1][Choisissez d''abord un|programme dans une fen'#136'tre.][ OK ]');
    Exit;
  End;
  Nm := DWn[K]^.Ent^[Ix].Name;
  P := DwPath(K) + Nm;
  Slot := -1;
  For I := 0 To MaxInst - 1 Do
    If Inst[I].Used And (UpStr(PathName(Inst[I].Prog)) = Nm) Then Slot := I;
  DgBegin(40, 13, 'INSTALLER UNE APPLICATION');
  DgText(3, 2, 'Application : ' + Nm);
  If Slot >= 0 Then DgField(3, 4, 'Type de document : ', Inst[Slot].Ext, 3, 'X', TEx)
  Else DgField(3, 4, 'Type de document : ', '', 3, 'X', TEx);
  DgText(3, 6, 'Type d''application :');
  Bg := DgButton(2, 8, 8, 'GEM', OF_RBUTTON);
  Bt := DgButton(11, 8, 8, 'TOS', OF_RBUTTON);
  Bp := DgButton(20, 8, 17, 'TOS-param'#138'tres', OF_RBUTTON);
  If Slot >= 0 Then I := Inst[Slot].Typ Else I := MaxL(0, ProgType(Nm));
  SetOState(TbTree, Bg + I, OS_SELECTED);
  Bi := DgButton(1, 11, 11, 'Installer', OF_EXIT Or OF_DEFAULT);
  Bs := DgButton(14, 11, 11, 'Supprimer', OF_EXIT);
  DgButton(27, 11, 11, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R = Bs Then
  Begin
    If Slot >= 0 Then Inst[Slot].Used := False;
    Exit;
  End;
  If R <> Bi Then Exit;
  If Slot < 0 Then
    For I := 0 To MaxInst - 1 Do If (Slot < 0) And Not Inst[I].Used Then Slot := I;
  If Slot < 0 Then Exit;
  Inst[Slot].Used := True;
  Inst[Slot].Prog := P;
  Inst[Slot].Ext := UpStr(TedStr(TEx));
  If (OState(TbTree, Bt) And OS_SELECTED) <> 0 Then Inst[Slot].Typ := 1
  Else If (OState(TbTree, Bp) And OS_SELECTED) <> 0 Then Inst[Slot].Typ := 2
  Else Inst[Slot].Typ := 0;
End;

Procedure DeskResChange(Rz : LongInt);
Var K : LongInt;
Begin
  If Rz = ShiftRes Then Exit;
  DeskHide;
  DeskRes := Rz;
  ApplyRes(Rz);
  { les fenetres se rouvrent a une taille adaptee }
  For K := 1 To MaxDW Do
    If DwSaved[K].Used Then
    Begin
      DwSaved[K].X := MinL(DwSaved[K].X, ScrW - 64); DwSaved[K].Y := MinL(MaxL(DwSaved[K].Y, DeskY), ScrH - 48);
      DwSaved[K].W := MinL(DwSaved[K].W, ScrW - DwSaved[K].X); DwSaved[K].H := MinL(DwSaved[K].H, ScrH - DwSaved[K].Y);
    End;
  For K := 0 To MaxDIc - 1 Do
    If DIc[K].Used Then
    Begin
      DIc[K].X := MinL(DIc[K].X, ScrW - DkCellW); DIc[K].Y := MinL(DIc[K].Y, DeskH - 44);
    End;
  DeskStartUi;
End;

Procedure DoPrefs;
Var Dy, Dn, Cy, Cn, Rl, Rm, Rh, Bo, R : LongInt;
Begin
  DgBegin(40, 13, 'PR'#144'F'#144'RENCES');
  DgText(2, 2, 'Confirmer suppressions :');
  Dy := DgButton(27, 2, 5, 'Oui', OF_RBUTTON);
  Dn := DgButton(33, 2, 5, 'Non', OF_RBUTTON);
  If ConfDel Then SetOState(TbTree, Dy, OS_SELECTED) Else SetOState(TbTree, Dn, OS_SELECTED);
  DgText(2, 4, 'Confirmer copies       :');
  Cy := DgButton(27, 4, 5, 'Oui', OF_RBUTTON);
  Cn := DgButton(33, 4, 5, 'Non', OF_RBUTTON);
  If ConfCopy Then SetOState(TbTree, Cy, OS_SELECTED) Else SetOState(TbTree, Cn, OS_SELECTED);
  DgText(2, 6, 'R'#130'solution de l'''#130'cran :');
  Rl := DgButton(2, 8, 11, 'Basse', OF_RBUTTON);
  Rm := DgButton(14, 8, 11, 'Moyenne', OF_RBUTTON);
  Rh := DgButton(26, 8, 11, 'Haute', OF_RBUTTON);
  SetOState(TbTree, Rl + ShiftRes, OS_SELECTED);
  Bo := DgButton(5, 11, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(23, 11, 12, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R <> Bo Then Exit;
  ConfDel := (OState(TbTree, Dy) And OS_SELECTED) <> 0;
  ConfCopy := (OState(TbTree, Cy) And OS_SELECTED) <> 0;
  If (OState(TbTree, Rl) And OS_SELECTED) <> 0 Then DeskResChange(0)
  Else If (OState(TbTree, Rm) And OS_SELECTED) <> 0 Then DeskResChange(1)
  Else DeskResChange(2);
End;

Procedure DoMask;
Var Ted, Bo, R : LongInt; S : String;
Begin
  DgBegin(36, 8, 'MASQUE DES FICHIERS');
  DgField(4, 3, 'Masque : ', FsToField(FileMask), 11, 'P', Ted);
  SWL(Ted + 4, AesStr('Masque : ________.___'));
  Bo := DgButton(4, 6, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(20, 6, 12, 'Annuler', OF_EXIT);
  R := DgRun(0);
  If R <> Bo Then Exit;
  S := FsFromField(TedStr(Ted));
  If S = '' Then S := '*.*';
  FileMask := S;
  DwReloadAll;
End;

{ ---- DESKTOP.INF (format d'ATARIST) ---- }

Procedure SaveDesk;
Var S : String; Buf : PBytes; N, I, K : LongInt;

  Procedure Ln(T : String);
  Var J : LongInt;
  Begin
    For J := 1 To Length(T) Do Begin Buf^[N] := Ord(T[J]); Inc(N); End;
    Buf^[N] := 13; Buf^[N + 1] := 10; N := N + 2;
  End;

Begin
  Buf := BigMem(8192);
  N := 0;
  Ln(';Bureau d''ATARIST pour OS2-Zero');
  Ln('PREF ' + IStr(Ord(ConfDel)) + ' ' + IStr(Ord(ConfCopy)) + ' ' + IStr(ShiftRes) + ' ' + IStr(Ord(ViewText)) + ' ' + IStr(SortMode));
  Ln('MASK ' + FileMask);
  For I := 0 To MaxDIc - 1 Do
    If DIc[I].Used Then
      Ln('ICON ' + IStr(DIc[I].Kind) + ' ' + IStr(DIc[I].Drv) + ' ' + IStr(DIc[I].X) + ' ' + IStr(DIc[I].Y) + ' ' + DIc[I].Lbl);
  For K := 1 To MaxDW Do
    If DWn[K]^.Used Then
      Ln('WIN ' + IStr(DWn[K]^.Drv) + ' ' + IStr(Win[DWn[K]^.Hd].X) + ' ' + IStr(Win[DWn[K]^.Hd].Y) + ' ' +
        IStr(Win[DWn[K]^.Hd].W) + ' ' + IStr(Win[DWn[K]^.Hd].H) + ' ' + DWn[K]^.Dir + '\');
  For I := 0 To MaxInst - 1 Do
    If Inst[I].Used Then Ln('APP ' + IStr(Inst[I].Typ) + ' ' + PadR(Inst[I].Ext, 3) + ' ' + Inst[I].Prog);
  If VfsSave('C:\DESKTOP.INF', Buf, N) Then
    Dummy := FormAlert(1, '[1][Le Bureau a '#130't'#130' enregistr'#130'|dans C:\DESKTOP.INF.][ OK ]')
  Else Dummy := FormAlert(1, '[1][Impossible d''enregistrer|C:\DESKTOP.INF.][ Annuler ]');
  For I := 0 To MinL(N, 1023) - 1 Do SWB(ShelBuf + I, Buf^[I]);
  ShelBufLen := MinL(N, 1023);
  SWB(ShelBuf + ShelBufLen, 0);
  BigFree(Buf, 8192);
  If S = '' Then ;
End;

Function Word1(Var S : String) : String;
Var P : LongInt;
Begin
  S := Trim(S);
  P := Pos(' ', S);
  If P = 0 Then Begin Word1 := S; S := ''; End
  Else Begin Word1 := Copy(S, 1, P - 1); Delete(S, 1, P); End;
End;

{ icone Personal Pascal (genre 2) a la place I : sous le disque C, ou en
  haut a droite quand la colonne de gauche n'a plus la place }
Procedure DefaultPascalIcon(I : LongInt);
Begin
  FillChar(DIc[I], SizeOf(DIc[I]), 0);
  DIc[I].Used := True; DIc[I].Kind := 2; DIc[I].Drv := 2;
  DIc[I].Lbl := 'PERS. PASCAL';
  DIc[I].X := 8; DIc[I].Y := 4 + 3 * DkCellH;
  If DIc[I].Y + 44 > DeskH Then
  Begin
    DIc[I].X := MaxL(8, ScrW - DkCellW - 8); DIc[I].Y := 4;
  End;
End;

Procedure DefaultDesk;
Var I : LongInt;
Begin
  FillChar(DIc, SizeOf(DIc), 0);
  For I := 0 To 2 Do
  Begin
    DIc[I].Used := True; DIc[I].Kind := 0; DIc[I].Drv := I;
    DIc[I].X := 8; DIc[I].Y := 4 + I * DkCellH;
  End;
  DIc[0].Lbl := 'DISQUETTE A'; DIc[1].Lbl := 'DISQUETTE B'; DIc[2].Lbl := 'DISQUE C';
  DIc[3].Used := True; DIc[3].Kind := 1; DIc[3].Drv := 0; DIc[3].Lbl := 'CORBEILLE';
  { corbeille en bas a droite (en basse resolution, la colonne de gauche
    n'a pas la place de quatre icones) }
  DIc[3].X := MaxL(8, ScrW - DkCellW - 8); DIc[3].Y := DeskH - DkCellH;
  DefaultPascalIcon(4);
  FillChar(Inst, SizeOf(Inst), 0);
  Inst[0].Used := True; Inst[0].Prog := 'C:\PASCAL.PRG'; Inst[0].Ext := 'PAS'; Inst[0].Typ := 0;
  ConfDel := True; ConfCopy := True; ViewText := False; SortMode := 0; FileMask := '*.*';
End;

Procedure LoadDesk;
Var Buf : PBytes; Len, I, Nd, Ni, Na, K : LongInt; S, W1 : String;
Begin
  DefaultDesk;
  For K := 1 To MaxDW Do DwSaved[K].Used := False;
  If Not VfsLoad('C:\DESKTOP.INF', Buf, Len) Then Exit;
  Nd := 0; Ni := 0; Na := 0; K := 0;
  S := '';
  For I := 0 To Len Do
  Begin
    If (I = Len) Or (Buf^[I] = 10) Then
    Begin
      W1 := Word1(S);
      If W1 = 'PREF' Then
      Begin
        ConfDel := Word1(S) = '1'; ConfCopy := Word1(S) = '1';
        DeskRes := SVal(Word1(S), DeskRes);
        ViewText := Word1(S) = '1'; SortMode := SVal(Word1(S), 0);
      End
      Else If W1 = 'MASK' Then FileMask := Copy(Word1(S), 1, 12)
      Else If (W1 = 'ICON') And (Ni < MaxDIc) Then
      Begin
        If Ni = 0 Then FillChar(DIc, SizeOf(DIc), 0);
        DIc[Ni].Used := True; DIc[Ni].Kind := SVal(Word1(S), 0); DIc[Ni].Drv := SVal(Word1(S), 0);
        DIc[Ni].X := SVal(Word1(S), 8); DIc[Ni].Y := SVal(Word1(S), 8); DIc[Ni].Lbl := Copy(Trim(S), 1, 12);
        Inc(Ni);
      End
      Else If (W1 = 'WIN') And (Nd < MaxDW) Then
      Begin
        Inc(Nd);
        DwSaved[Nd].Used := True; DwSaved[Nd].Drv := SVal(Word1(S), 2);
        DwSaved[Nd].X := SVal(Word1(S), 8); DwSaved[Nd].Y := SVal(Word1(S), 40);
        DwSaved[Nd].W := SVal(Word1(S), 300); DwSaved[Nd].H := SVal(Word1(S), 200);
        W1 := Trim(S);
        If (W1 <> '') And (W1[Length(W1)] = '\') Then Delete(W1, Length(W1), 1);
        DwSaved[Nd].Dir := W1;
      End
      Else If (W1 = 'APP') And (Na < MaxInst) Then
      Begin
        If Na = 0 Then FillChar(Inst, SizeOf(Inst), 0);
        Inst[Na].Used := True; Inst[Na].Typ := SVal(Word1(S), 0); Inst[Na].Ext := Trim(Word1(S));
        Inst[Na].Prog := Trim(S);
        Inc(Na);
      End;
      S := '';
    End
    Else If Buf^[I] <> 13 Then
      If Length(S) < 250 Then S := S + Chr(Buf^[I]);
  End;
  { DESKTOP.INF d'avant l'icone Personal Pascal : on l'ajoute }
  If Ni > 0 Then
  Begin
    K := -1;
    For I := 0 To MaxDIc - 1 Do If DIc[I].Used And (DIc[I].Kind = 2) Then K := I;
    If K < 0 Then
    Begin
      For I := MaxDIc - 1 DownTo 0 Do If Not DIc[I].Used Then K := I;
      If K >= 0 Then DefaultPascalIcon(K);
    End;
  End;
  For I := 0 To MinL(Len, 1023) - 1 Do SWB(ShelBuf + I, Buf^[I]);
  ShelBufLen := MinL(Len, 1023);
  SWB(ShelBuf + ShelBufLen, 0);
  BigFree(Buf, Len + 16);
End;

{ Imprimer l'ecran : image au format DEGAS (.PI1, .PI2, .PI3) }
Procedure PrintScreen;
Var Buf : PBytes; I, N : LongInt; P : String;
Begin
  Buf := BigMem(32034 + 16);
  Buf^[0] := 0; Buf^[1] := ShiftRes;
  For I := 0 To 15 Do Begin Buf^[2 + I * 2] := (Pal[I] Shr 8) And 7; Buf^[3 + I * 2] := Pal[I] And $77; End;
  Move(Ram^[PhysBase], Buf^[34], 32000);
  N := 1;
  Repeat
    P := 'C:\ECRAN' + IStr(N) + '.PI' + IStr(ShiftRes + 1);
    Inc(N);
  Until Not VfsExists(P) Or (N > 99);
  If VfsSave(P, Buf, 32034) Then
    Dummy := FormAlert(1, '[1][L'''#130'cran a '#130't'#130' enregistr'#130'|dans ' + P + '.][ OK ]');
  BigFree(Buf, 32034 + 16);
  DwReloadAll;
End;

Procedure DoAbout;
Var R : LongInt;
Begin
  DgBegin(40, 11, 'BUREAU D''ATARIST');
  DgText(1, 2, 'Bureau du GEM r'#130#130'crit en Pascal');
  DgText(1, 3, 'pour l'''#130'mulateur Atari ST d''OS2-Zero.');
  DgText(1, 5, 'AES, VDI, GEMDOS, BIOS, XBIOS et');
  DgText(1, 6, 'Line-A : r'#130#130'crits, sans ROM d''origine.');
  DgText(1, 7, 'Sylvain Maltais, 2026');
  DgButton(14, 9, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  R := DgRun(0);
End;

{ ---- ouverture ---- }

Procedure OpenDIcon(I : LongInt);
Begin
  If DIc[I].Kind = 1 Then
  Begin
    Dummy := FormAlert(1, '[1][La corbeille ne s''ouvre pas :|d'#130'posez-y des fichiers|pour les supprimer.][ OK ]');
    Exit;
  End;
  { Personal Pascal : comme une application (l'IDE garde son alerte en
    basse resolution) }
  If DIc[I].Kind = 2 Then
  Begin
    OpenFile('C:\PASCAL.PRG');
    Exit;
  End;
  If DwOpen(DIc[I].Drv, '', 0, 0, 0, 0) > 0 Then ;
End;

Procedure OpenItem(K, Ix : LongInt);
Var E : TDirE;
Begin
  E := DWn[K]^.Ent^[Ix];
  If (E.Attr And $10) <> 0 Then
  Begin
    DWn[K]^.Dir := DWn[K]^.Dir + '\' + E.Name;
    DwLoad(K);
    DwRefresh(K);
    SelWhere := -1;
  End
  Else OpenFile(DwPath(K) + E.Name);
End;

Procedure DoOpen;
Var I : LongInt;
Begin
  If SelWhere = 0 Then
  Begin
    I := FirstSel(0);
    If I >= 0 Then OpenDIcon(I);
  End
  Else If SelWhere > 0 Then
  Begin
    I := FirstSel(SelWhere);
    If I >= 0 Then OpenItem(SelWhere, I);
  End;
End;

Procedure DwUp(K : LongInt);
Begin
  If DWn[K]^.Dir = '' Then DwClose(K)
  Else
  Begin
    DWn[K]^.Dir := PathDir(DWn[K]^.Dir);
    DwLoad(K);
    DwRefresh(K);
  End;
End;

{ ---- clics et glisser-deposer ---- }

Var
  DrX, DrY, DrW, DrH : Array[0..31] Of LongInt;
  DrN : LongInt;

{ rectangles des elements selectionnes (pour les contours) }
Procedure DragRects;
Var I, K, Ix, X, Y, Mark : LongInt;
Begin
  DrN := 0;
  If SelWhere = 0 Then
  Begin
    For I := 0 To MaxDIc - 1 Do
      If DIc[I].Used And DIc[I].Sel And (DrN < 32) Then
      Begin
        DrX[DrN] := DeskX + DIc[I].X + (DkCellW - 32) Div 2; DrY[DrN] := DeskY + DIc[I].Y;
        DrW[DrN] := 32; DrH[DrN] := 32;
        Inc(DrN);
      End;
  End
  Else If SelWhere > 0 Then
  Begin
    K := SelWhere;
    Mark := AesMemTop;
    DwBuild(K);
    For I := 1 To DWn[K]^.TreeN - 1 Do
    Begin
      Ix := DWn[K]^.First + I - 1;
      If (Ix < DWn[K]^.N) And DWn[K]^.Sel[Ix] And (DrN < 32) Then
      Begin
        ObjOffset(DWn[K]^.Tree, I, X, Y);
        If ViewText Then
        Begin
          DrX[DrN] := X; DrY[DrN] := Y; DrW[DrN] := OW(DWn[K]^.Tree, I); DrH[DrN] := GlHChar;
        End
        Else
        Begin
          DrX[DrN] := X + (DkCellW - 32) Div 2; DrY[DrN] := Y; DrW[DrN] := 32; DrH[DrN] := 32;
        End;
        Inc(DrN);
      End;
    End;
    AesMemTop := Mark;
  End;
End;

Procedure DragDraw(Dx, Dy : LongInt);
Var I : LongInt;
Begin
  For I := 0 To DrN - 1 Do XorBox(DrX[I] + Dx, DrY[I] + Dy, DrW[I], DrH[I]);
End;

{ element sous le point : fenetre K et indice, ou icone du bureau }
Function ItemAt(Mx, My : LongInt; Var K, Ix : LongInt) : Boolean;
Var Hd, O, Mark : LongInt;
Begin
  ItemAt := False;
  Hd := WFind(Mx, My);
  K := DwOfHd(Hd); Ix := -1;
  If Hd = 0 Then
  Begin
    K := 0;
    O := ObjFind(DkTree, 0, 1, Mx, My);
    If O > 0 Then Begin Ix := DIconOfObj(O); ItemAt := Ix >= 0; End;
    Exit;
  End;
  If K = 0 Then Begin K := -1; Exit; End;
  Mark := AesMemTop;
  DwBuild(K);
  O := ObjFind(DWn[K]^.Tree, 0, 1, Mx, My);
  If O > 0 Then
  Begin
    Ix := DWn[K]^.First + O - 1;
    If Ix >= DWn[K]^.N Then Ix := -1;
  End;
  AesMemTop := Mark;
  ItemAt := Ix >= 0;
End;

Procedure DropAt(Mx, My, Dx, Dy : LongInt);
Var K, Ix, I, Src : LongInt; Mv : Boolean; Dst : String;
Begin
  Mv := (SRB(M_KBSHIFT) And 4) <> 0;
  Src := SelWhere;
  If ItemAt(Mx, My, K, Ix) Then
  Begin
    If K = 0 Then
    Begin
      If DIc[Ix].Sel And (Src = 0) Then
      Begin
        { deplacement sur soi-meme : on deplace les icones }
      End
      Else If DIc[Ix].Kind = 1 Then
      Begin
        If Src > 0 Then DoDelete
        Else Dummy := FormAlert(1, '[1][Un lecteur ne peut pas|aller '#133' la corbeille.][ OK ]');
        Exit;
      End
      Else If DIc[Ix].Kind = 2 Then
      Begin
        { un fichier source depose sur Personal Pascal : l'IDE l'ouvre }
        I := -1;
        If Src > 0 Then I := FirstSel(Src);
        If (I >= 0) And ((DWn[Src]^.Ent^[I].Attr And $10) = 0) Then
          DeskLaunch('C:\PASCAL.PRG', DwPath(Src) + DWn[Src]^.Ent^[I].Name, 0)
        Else
          Dummy := FormAlert(1, '[1][D'#130'posez un fichier source|(.PAS) sur Personal Pascal|pour l''ouvrir.][ OK ]');
        Exit;
      End
      Else
      Begin
        DoCopy(Chr(65 + DIc[Ix].Drv) + ':\', Mv);
        Exit;
      End;
    End
    Else If K > 0 Then
    Begin
      If (DWn[K]^.Ent^[Ix].Attr And $10) <> 0 Then
      Begin
        If (K = Src) And DWn[K]^.Sel[Ix] Then Exit;
        DoCopy(DwPath(K) + DWn[K]^.Ent^[Ix].Name, Mv);
        Exit;
      End;
    End;
  End;
  If K > 0 Then
  Begin
    If K <> Src Then DoCopy(DwPath(K), Mv);
    Exit;
  End;
  If (K = 0) And (Src = 0) Then
  Begin
    { deplacer les icones du bureau }
    For I := 0 To MaxDIc - 1 Do
      If DIc[I].Used And DIc[I].Sel Then
      Begin
        DIc[I].X := MaxL(0, MinL(DeskW - DkCellW, DIc[I].X + Dx));
        DIc[I].Y := MaxL(0, MinL(DeskH - 44, DIc[I].Y + Dy));
      End;
    DeskIconsRedraw;
  End;
End;

Procedure DragSel(Mx0, My0 : LongInt);
Var Dx, Dy, Ox, Oy : LongInt;
Begin
  DragRects;
  If DrN = 0 Then Exit;
  Ox := 0; Oy := 0;
  MouseShape(4);
  DragDraw(0, 0);
  While ((GemMb And 1) <> 0) And Not Unwinding Do
  Begin
    HostIdle(10);
    Dx := GemMx - Mx0; Dy := GemMy - My0;
    If (Dx <> Ox) Or (Dy <> Oy) Then
    Begin
      DragDraw(Ox, Oy);
      Ox := Dx; Oy := Dy;
      DragDraw(Ox, Oy);
    End;
  End;
  DragDraw(Ox, Oy);
  MouseShape(0);
  If (Abs(Ox) > 2) Or (Abs(Oy) > 2) Then DropAt(GemMx, GemMy, Ox, Oy);
End;

{ selection par un rectangle elastique }
Procedure RubberSel(K, Mx, My : LongInt);
Var W, H, I, X, Y, Mark, Ix, X2, Y2 : LongInt;
Begin
  RubberBox(Mx, My, 1, 1, W, H);
  X2 := Mx + W - 1; Y2 := My + H - 1;
  If K = 0 Then
  Begin
    For I := 0 To MaxDIc - 1 Do
      If DIc[I].Used Then
      Begin
        X := DeskX + DIc[I].X + (DkCellW - 32) Div 2; Y := DeskY + DIc[I].Y;
        If (X + 31 >= Mx) And (X <= X2) And (Y + 31 >= My) And (Y <= Y2) Then
        Begin
          DIc[I].Sel := True;
          SelWhere := 0;
        End;
      End;
    DeskIconsRedraw;
  End
  Else
  Begin
    Mark := AesMemTop;
    DwBuild(K);
    For I := 1 To DWn[K]^.TreeN - 1 Do
    Begin
      Ix := DWn[K]^.First + I - 1;
      If Ix >= DWn[K]^.N Then Break;
      ObjOffset(DWn[K]^.Tree, I, X, Y);
      If (X + OW(DWn[K]^.Tree, I) - 1 >= Mx) And (X <= X2) And (Y + 31 >= My) And (Y <= Y2) Then
      Begin
        DWn[K]^.Sel[Ix] := True;
        SelWhere := K;
      End;
    End;
    AesMemTop := Mark;
    DwRefresh(K);
  End;
End;

Procedure DeskClick(Mx, My, Clicks : LongInt);
Var K, Ix, T0 : LongInt; Shift, Moved : Boolean;
Begin
  Shift := (SRB(M_KBSHIFT) And 3) <> 0;
  If Not ItemAt(Mx, My, K, Ix) Then
  Begin
    If K < 0 Then Exit;
    If Not Shift Then SelClear;
    If (GemMb And 1) <> 0 Then RubberSel(K, Mx, My);
    Exit;
  End;
  { selection de l'element }
  If K = 0 Then
  Begin
    If SelWhere <> 0 Then SelClear;
    If Not DIc[Ix].Sel Then
    Begin
      If Not Shift Then SelClear;
      DIc[Ix].Sel := True;
    End
    Else If Shift Then DIc[Ix].Sel := False;
    SelWhere := 0;
    DeskIconsRedraw;
  End
  Else
  Begin
    If SelWhere <> K Then SelClear;
    If Not DWn[K]^.Sel[Ix] Then
    Begin
      If Not Shift Then SelClear;
      DWn[K]^.Sel[Ix] := True;
    End
    Else If Shift Then DWn[K]^.Sel[Ix] := False;
    SelWhere := K;
    DwRefresh(K);
  End;
  If Clicks >= 2 Then
  Begin
    WaitRelease;
    If K = 0 Then OpenDIcon(Ix) Else OpenItem(K, Ix);
    Exit;
  End;
  { glisser ? }
  Moved := False;
  T0 := AesMs;
  While ((GemMb And 1) <> 0) And Not Unwinding Do
  Begin
    If (Abs(GemMx - Mx) > 3) Or (Abs(GemMy - My) > 3) Then Begin Moved := True; Break; End;
    HostIdle(10);
  End;
  If Moved Then DragSel(Mx, My);
  If T0 = 0 Then ;
End;

{ ---- menus ---- }

Procedure DeskMenu(Ti, It : LongInt);
Var K : LongInt;
Begin
  If It = MnAbout Then DoAbout
  Else If It = MnOpen Then DoOpen
  Else If It = MnInfo Then DoShowInfo
  Else If It = MnNewDir Then DoNewFolder
  Else If It = MnClose Then
  Begin
    K := DwOfHd(WTop);
    If K > 0 Then DwUp(K);
  End
  Else If It = MnCloseW Then
  Begin
    K := DwOfHd(WTop);
    If K > 0 Then DwClose(K);
  End
  Else If It = MnFormat Then DoFormat
  Else If It = MnQuit Then
  Begin
    If FormAlert(1, '[2][Quitter l'''#130'mulateur|Atari ST ?][Quitter|Annuler]') = 1 Then DkQuit := True;
  End
  Else If (It = MnIcons) Or (It = MnText) Then
  Begin
    ViewText := It = MnText;
    MenuChecks;
    For K := 1 To MaxDW Do If DWn[K]^.Used Then DwRefresh(K);
  End
  Else If (It = MnSName) Or (It = MnSDate) Or (It = MnSSize) Or (It = MnSType) Then
  Begin
    If It = MnSName Then SortMode := 0
    Else If It = MnSDate Then SortMode := 1
    Else If It = MnSSize Then SortMode := 2
    Else SortMode := 3;
    MenuChecks;
    DwReloadAll;
  End
  Else If It = MnMask Then DoMask
  Else If It = MnInstD Then DoInstallDrive
  Else If It = MnInstA Then DoInstallApp
  Else If It = MnPrefs Then DoPrefs
  Else If It = MnSaveD Then SaveDesk
  Else If It = MnPrint Then PrintScreen;
  If DkMenu = MenuTree Then
  Begin
    SetOState(DkMenu, Ti, OState(DkMenu, Ti) And Not OS_SELECTED);
    ObjDraw(DkMenu, Ti, 0, 0, 0, ScrW, DeskY);
  End;
End;

{ ---- messages ---- }

Procedure DeskMessage;
Var Typ, Hd, K, X, Y, W, H, Rw : LongInt;
Begin
  Typ := SRW(DkMsg); Hd := SRW(DkMsg + 6);
  X := SRWs(DkMsg + 8); Y := SRWs(DkMsg + 10); W := SRWs(DkMsg + 12); H := SRWs(DkMsg + 14);
  K := DwOfHd(Hd);
  Case Typ Of
    MN_SELECTED : DeskMenu(Hd, X);
    WM_REDRAW : If K > 0 Then DwDraw(K, X, Y, X + W - 1, Y + H - 1);
    WM_TOPPED, WM_NEWTOP : WSetTop(Hd);
    WM_CLOSED : If K > 0 Then DwUp(K);
    WM_FULLED :
      If K > 0 Then
      Begin
        If (Win[Hd].X = DeskX) And (Win[Hd].Y = DeskY) And (Win[Hd].W = DeskW) And (Win[Hd].H = DeskH) Then
        Begin
          DwTitlesW(K, Win[Hd].PW);
          WSetCurr(Hd, Win[Hd].PX, Win[Hd].PY, Win[Hd].PW, Win[Hd].PH);
        End
        Else
        Begin
          DwTitlesW(K, DeskW);
          WSetCurr(Hd, DeskX, DeskY, DeskW, DeskH);
        End;
      End;
    WM_ARROWED :
      If K > 0 Then
      Begin
        Rw := (DWn[K]^.N + DWn[K]^.Cols - 1) Div MaxL(1, DWn[K]^.Cols);
        Case X Of
          0 : DWn[K]^.Top := DWn[K]^.Top - DWn[K]^.Rows;
          1 : DWn[K]^.Top := DWn[K]^.Top + DWn[K]^.Rows;
          2 : Dec(DWn[K]^.Top);
          3 : Inc(DWn[K]^.Top);
        End;
        DWn[K]^.Top := MaxL(0, MinL(DWn[K]^.Top, Rw - DWn[K]^.Rows));
        DwRefresh(K);
      End;
    WM_VSLID :
      If K > 0 Then
      Begin
        Rw := (DWn[K]^.N + DWn[K]^.Cols - 1) Div MaxL(1, DWn[K]^.Cols);
        DWn[K]^.Top := (X * MaxL(0, Rw - DWn[K]^.Rows)) Div 1000;
        DwRefresh(K);
      End;
    WM_SIZED, WM_MOVED :
      If K > 0 Then
      Begin
        WSetCurr(Hd, X, Y, W, H);
        DwRefresh(K);
      End;
  End;
End;

{ ---- demarrage, interface et boucle ---- }

Procedure DeskStartUi;
Var K : LongInt;
Begin
  AesOn := True;
  AesGeometry;
  If GlHChar >= 16 Then DkCellH := 52 Else DkCellH := 46;
  DkCellW := 104;
  { icones du bureau toujours dans l'ecran (DESKTOP.INF d'une autre
    resolution) }
  For K := 0 To MaxDIc - 1 Do
    If DIc[K].Used Then
    Begin
      If DIc[K].X > ScrW - DkCellW Then DIc[K].X := MaxL(0, ScrW - DkCellW);
      If DIc[K].Y > DeskH - DkCellH Then DIc[K].Y := MaxL(0, DeskH - DkCellH);
    End;
  FillChar(App[0], SizeOf(TApp), 0);
  App[0].Used := True; App[0].Host := True; App[0].Name := 'DESKTOP ';
  CurApp := 0;
  WinUpd := 0; WinMctrl := 0;
  AesMemTop := AesBaseMark;
  DkMsg := AesMem(32);
  BuildMenu;
  For K := 1 To MaxDW Do
    If DWn[K]^.Used Then
    Begin
      DwSaved[K].Used := True; DwSaved[K].Drv := DWn[K]^.Drv; DwSaved[K].Dir := DWn[K]^.Dir;
      DwSaved[K].X := Win[DWn[K]^.Hd].X; DwSaved[K].Y := Win[DWn[K]^.Hd].Y;
      DwSaved[K].W := Win[DWn[K]^.Hd].W; DwSaved[K].H := Win[DWn[K]^.Hd].H;
      DWn[K]^.Used := False;
    End;
  WKillApp(-1);
  For K := 1 To MaxDW Do
  Begin
    DwNameA[K] := AesMem(112);
    DwInfoA[K] := AesMem(64);
  End;
  DkTreeMark := AesMemTop;
  BuildDeskTree;
  MenuChecks;
  SurfScreen; ClipFull;
  MouseShape(0);
  MouseShow(True);
  MenuTree := DkMenu; MenuOwner := 0;
  MenuSetAcc(DkMenu);
  MenuDrawBar;
  RedrawArea(0, DeskY, ScrW - 1, ScrH - 1);
  SelWhere := -1;
  For K := 1 To MaxDW Do
    If DwSaved[K].Used Then
    Begin
      If DwOpen(DwSaved[K].Drv, DwSaved[K].Dir, DwSaved[K].X, DwSaved[K].Y, DwSaved[K].W, DwSaved[K].H) > 0 Then ;
      DwSaved[K].Used := False;
    End;
  { les arbres des icones des fenetres viennent apres celui du bureau }
  DkTreeMark := DkTreeMark;
  App[0].MsgN := 0;
  For K := 1 To MaxDW Do If DWn[K]^.Used Then DwRefresh(K);
End;

{ programmes du dossier AUTO puis accessoires }
Procedure MakePascalPrg; Forward;

Procedure DeskBoot;
Var I, N : LongInt; Nm : Array[0..15] Of String[12];
Begin
  MakePascalPrg;
  If VfsList(2, '\AUTO', '*.PRG', 0) >= 0 Then
  Begin
    N := MinL(DirTmpN, 16);
    For I := 0 To N - 1 Do Nm[I] := DirTmp^[I].Name;
    For I := 0 To N - 1 Do
    Begin
      ShelCmd := 'C:\AUTO\' + Nm[I];
      SWB(M_ENV + 100, 0);
      Log('AUTO : ' + Nm[I]);
      Dummy := DoPexec(0, 'C:\AUTO\' + Nm[I], M_ENV + 100, 0);
      If AbortAll Then Exit;
    End;
  End;
  SurfScreen; ClipFull;
  SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
  If VfsList(2, '', '*.ACC', 0) >= 0 Then
  Begin
    N := MinL(DirTmpN, 6);
    For I := 0 To N - 1 Do Nm[I] := DirTmp^[I].Name;
    For I := 0 To N - 1 Do
    Begin
      Log('Accessoire : ' + Nm[I]);
      If AccLoad('C:\' + Nm[I]) Then ;
      If AbortAll Then Exit;
    End;
  End;
End;

Procedure DeskInit;
Var K : LongInt;
Begin
  For K := 1 To MaxDW Do
  Begin
    If DWn[K] = Nil Then
    Begin
      DWn[K] := BigMem(SizeOf(TDWin));
      DWn[K]^.Ent := BigMem(SizeOf(TDirList));
    End;
    DWn[K]^.Used := False;
  End;
  AesInit;
  MakeIcons;
  AesBaseMark := AesMemTop;
  DeskRes := ShiftRes;
  DkCellW := 104; DkCellH := 52;
  LoadDesk;
  If DeskRes <> ShiftRes Then ApplyRes(DeskRes);
  AesGeometry;
End;

{ programme a lancer des que le bureau est pret (ATARIST prog.PRG : double
  clic sur un .PRG, .APP, .TOS ou .TTP dans l'Explorateur, le bureau ou
  North Commander) ; chemin du ST (C:\...), vide apres le lancement }
Var StartPrg : String;

Procedure DeskMain;
Var Rs : TEvRes; M1, M2 : Array[0..4] Of LongInt; I, K, Sc, C : LongInt; S0 : String;
Begin
  DeskBoot;
  If AbortAll Then Exit;
  DeskStartUi;
  If StartPrg <> '' Then
  Begin
    { programme demande sur la ligne de commande : comme un double clic
      sur son icone (parametres demandes pour un .TTP) ; au retour, le
      bureau GEM reste ouvert }
    S0 := StartPrg;
    StartPrg := '';
    Log('Lancement : ' + S0);
    OpenFile(S0);
    If AbortAll Then Exit;
  End;
  For I := 0 To 4 Do Begin M1[I] := 0; M2[I] := 0; End;
  DkQuit := False;
  While Not DkQuit And Not AbortAll Do
  Begin
    EvWait(0, MU_MESAG Or MU_BUTTON Or MU_KEYBD, 2, 1, 1, M1, M2, DkMsg, 0, Rs);
    If AbortAll Then Break;
    If (Rs.Which And MU_MESAG) <> 0 Then DeskMessage;
    If (Rs.Which And MU_BUTTON) <> 0 Then DeskClick(Rs.Mx, Rs.My, Rs.Clicks);
    If (Rs.Which And MU_KEYBD) <> 0 Then
    Begin
      Sc := (Rs.Key Shr 8) And $FF; C := Rs.Key And $FF;
      K := DwOfHd(WTop);
      If (C = 27) And (K > 0) Then Begin DwLoad(K); DwRefresh(K); End
      Else If (C = 127) Or (Sc = $53) Then DoDelete
      Else If (C = 13) Then DoOpen;
    End;
  End;
End;
{ ==================================================================== }
{ Bibliotheque GEMSUBS de Personal Pascal (TRAP #6, services 100-198)   }
{ ==================================================================== }
{ Reprise de la bibliotheque PASGEM / GEMSUBS integree a OSSPAS.PAS
  (DEV-COOLS), recrite sur l'AES et le VDI de l'emulateur : un menu
  (Menu_Ptr) et un dialogue (Dialog_Ptr) sont de vrais arbres d'objets
  dans la memoire du ST, une fenetre est une fenetre de l'AES (meme
  numero), Get_Event est evnt_multi. Les arbres d'une ressource (.RSC)
  trouves par Find_Menu / Find_Dialog s'utilisent donc avec les memes
  routines.

  Arbre d'un menu construit par New_Menu (indices fixes) :
    0 racine, 1 barre, 2 titres actifs, 3..12 titres (3 : Bureau),
    13 ecran, 14..23 boites, 24 a propos, 25 separateur, 26..31 les
    accessoires, 32.. les articles ajoutes par Add_MItem.
  Le numero renvoye par Add_MTitle / Add_MItem est donc le numero de
  l'objet, celui que l'AES met dans le message MN_SELECTED. }

Const
  GsMenuObj = 256;
  GsT0 = 3; GsMaxT = 10; GsScr = 13; GsBox0 = 14; GsAbout = 24; GsItem0 = 32;
  GsItemW = 40;
  GsMaxDlg = 16;

Type
  TGsMenu = Record
    T : LongInt;                        { adresse de l'arbre (0 : libre) }
    NT, NextOb, TitX : LongInt;
    BoxW : Array[0..GsMaxT - 1] Of LongInt;
    NI : Array[0..GsMaxT - 1] Of LongInt;
  End;
  TGsDlg = Record
    T, Cap, N : LongInt;
    Shown : Boolean;
    X, Y, W, H : LongInt;
  End;

Var
  GsMenus : Array[0..7] Of TGsMenu;
  GsDlgs : Array[0..GsMaxDlg - 1] Of TGsDlg;
  GsWinStr : LongInt;                   { titres et lignes d'info des fenetres (82 octets chacun) }
  GsPoolTop, GsPoolEnd : LongInt;       { memoire des accessoires }
  GsBlocked : LongInt;                  { accessoire suspendu dans Get_Event }
  GsOut : Array[0..MaxApp - 1, 0..6] Of LongInt;

Procedure GsInit;
Begin
  GsPoolTop := M_TPA - $4000; GsPoolEnd := M_TPA;
  GsWinStr := AesMem(MaxWin * 164);
  FillChar(GsMenus, SizeOf(GsMenus), 0);
  FillChar(GsDlgs, SizeOf(GsDlgs), 0);
  FillChar(GsOut, SizeOf(GsOut), 0);
  GsBlocked := 0;
End;

{ memoire durable : celle de l'AES pour le programme, une reserve pour les accessoires }
Function GsMem(N : LongInt) : LongInt;
Var I : LongInt;
Begin
  N := (N + 3) And Not 3;
  If InAcc Then
  Begin
    If GsPoolTop + N > GsPoolEnd Then
    Begin
      Log('GEMSUBS : memoire des accessoires epuisee');
      GsMem := AesScr + 512;
      Exit;
    End;
    GsMem := GsPoolTop;
    For I := 0 To N - 1 Do Ram^[GsPoolTop + I] := 0;
    GsPoolTop := GsPoolTop + N;
  End
  Else GsMem := AesMem(N);
End;

Procedure GsAppSet;
Begin
  If InAcc Then CurApp := AccCur Else CurApp := 0;
  If Not App[CurApp].Used Then
    If AppNew(False, CurBp, PathName(ShelCmd)) = 0 Then ;
End;

Procedure GsResave;
Begin
  If GsBlocked > 0 Then
  Begin
    CtxSave(App[GsBlocked].Ctx);
    GsBlocked := 0;
  End;
End;

{ ---- dessin (Line, Paint_Rect, Draw_String...) ---- }

Procedure GsPrep(Var Fg : LongInt; IsFill : Boolean);
Var X, Y, W, H, X1, Y1, X2, Y2, St, I : LongInt;
Begin
  SurfScreen;
  ClipFull;
  X1 := 0; Y1 := 0; X2 := ScrW - 1; Y2 := ScrH - 1;
  If PS^.ClipOn Then
  Begin
    X1 := MaxL(X1, PS^.ClX); Y1 := MaxL(Y1, PS^.ClY);
    X2 := MinL(X2, PS^.ClX + PS^.ClW - 1); Y2 := MinL(Y2, PS^.ClY + PS^.ClH - 1);
  End;
  If (PS^.CurWin > 0) And (PS^.CurWin <= MaxWin) And Win[PS^.CurWin].Open Then
  Begin
    WWork(PS^.CurWin, X, Y, W, H);
    X1 := MaxL(X1, X); Y1 := MaxL(Y1, Y);
    X2 := MinL(X2, X + W - 1); Y2 := MinL(Y2, Y + H - 1);
  End;
  If (X2 < X1) Or (Y2 < Y1) Then
  Begin
    ClX1 := 1; ClX2 := 0; ClY1 := 1; ClY2 := 0;
  End
  Else
  Begin
    ClX1 := X1; ClY1 := Y1; ClX2 := X2; ClY2 := Y2;
  End;
  If IsFill Then
  Begin
    Fg := PixOfVdi(PS^.FilCol);
    St := PS^.FilSty;
    If St <= 0 Then For I := 0 To 15 Do CurPat[I] := 0
    Else If St = 1 Then PatSolid
    Else If St <= 25 Then For I := 0 To 15 Do CurPat[I] := PatTab[St - 2, I And 7]
    Else If St <= 37 Then For I := 0 To 15 Do CurPat[I] := HatchTab[St - 26, I And 7]
    Else PatSolid;
  End
  Else Fg := PixOfVdi(PS^.LinCol);
End;

Function GsMode : LongInt;
Begin
  If (PS^.DMode >= 1) And (PS^.DMode <= 4) Then GsMode := PS^.DMode Else GsMode := 1;
End;

Procedure GsLine(X1, Y1, X2, Y2 : LongInt);
Var Fg : LongInt;
Begin
  GsPrep(Fg, False);
  LineRaw(X1 + PS^.OrgX, Y1 + PS^.OrgY, X2 + PS^.OrgX, Y2 + PS^.OrgY, Fg, GsMode, $FFFF, True);
End;

Procedure GsRect(X, Y, W, H : LongInt; Fill : Boolean);
Var Fg : LongInt;
Begin
  X := X + PS^.OrgX; Y := Y + PS^.OrgY;
  If (W <= 0) Or (H <= 0) Then Exit;
  If Fill Then
  Begin
    GsPrep(Fg, True);
    If PS^.FilSty > 0 Then FillRect(X, Y, X + W - 1, Y + H - 1, Fg, GsMode);
  End
  Else
  Begin
    GsPrep(Fg, False);
    FrameRect(X, Y, X + W - 1, Y + H - 1, Fg, GsMode);
  End;
End;

{ ovale : centre (X, Y), rayons W et H ; angles en dixiemes de degre }
Procedure GsOval(X, Y, W, H, A1, A2 : LongInt; Fill : Boolean);
Var Fg, Full : LongInt;
Begin
  X := X + PS^.OrgX; Y := Y + PS^.OrgY;
  Full := A2 - A1;
  If Fill Then
  Begin
    GsPrep(Fg, True);
    EllPoints(X, Y, W, H, A1, A2, (Full > 0) And (Full < 3600));
    If PS^.FilSty > 0 Then PolyFill(PtN, Fg, GsMode);
  End
  Else
  Begin
    GsPrep(Fg, False);
    EllPoints(X, Y, W, H, A1, A2, False);
    PolyLine(PtN, Fg, GsMode, $FFFF, 1);
  End;
End;

{ texte : Y est la ligne de base, comme v_gtext }
Procedure GsText(X, Y : LongInt; S : String);
Var Fg, Dummy2 : LongInt; Big : Boolean;
Begin
  GsPrep(Dummy2, False);
  Fg := PixOfVdi(PS^.TxtCol);
  If PS^.TxtHt > 0 Then Big := PS^.TxtHt >= 13 Else Big := CellH >= 16;
  If Big Then Y := Y - 13 Else Y := Y - 6;
  TextAt(X + PS^.OrgX, Y + PS^.OrgY, S, Big, Fg, GsMode, 0);
End;

Procedure GsClear;
Var X, Y, W, H : LongInt;
Begin
  SurfScreen;
  ClipFull;
  If PS^.GemOn And (PS^.CurWin > 0) And (PS^.CurWin <= MaxWin) And Win[PS^.CurWin].Open Then
  Begin
    WWork(PS^.CurWin, X, Y, W, H);
    ClipSet(X, Y, X + W - 1, Y + H - 1);
    SolidRect(X, Y, X + W - 1, Y + H - 1, 0, 1);
    ClipFull;
  End
  Else If PS^.GemOn Then SolidRect(0, DeskY, ScrW - 1, ScrH - 1, 0, 1)
  Else
  Begin
    ConOut(27); ConOut(Ord('E'));
  End;
End;

Function PasAlert(Txt : String; Def : LongInt) : LongInt;
Begin
  If Not AesOn Then
  Begin
    ConStr(#13#10 + Txt + #13#10);
    PasAlert := Def;
    Exit;
  End;
  GsAppSet;
  PasAlert := FormAlert(Def, Txt);
End;

{ ---- menus ---- }

Function GsMenuOf(T : LongInt) : LongInt;
Var I : LongInt;
Begin
  GsMenuOf := -1;
  For I := 0 To 7 Do
    If GsMenus[I].T = T Then
    Begin
      GsMenuOf := I;
      Exit;
    End;
End;

Procedure GsObj(T, N, Typ, Fl, St, Spec, X, Y, W, H : LongInt);
Var A : LongInt;
Begin
  A := OA(T, N);
  SWW(A, -1); SWW(A + 2, -1); SWW(A + 4, -1);
  SWW(A + 6, Typ); SWW(A + 8, Fl); SWW(A + 10, St); SWL(A + 12, Spec);
  SWW(A + 16, X); SWW(A + 18, Y); SWW(A + 20, W); SWW(A + 22, H);
End;

{ chaine de largeur fixe d'un article (pour Menu_Text) }
Function GsItemStr(S : String; W : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := GsMem(GsItemW + 2);
  While Length(S) < W Do S := S + ' ';
  SPutZ(A, Copy(S, 1, GsItemW));
  GsItemStr := A;
End;

{ largeur d'une boite : la plus longue chaine ; repositionne la boite }
Procedure GsBoxFit(M, K : LongInt);
Var T, Bx, C, W, I, Tx, Ty, X : LongInt; S : String;
Begin
  T := GsMenus[M].T;
  Bx := GsBox0 + K;
  W := GsMenus[M].BoxW[K];
  C := OHead(T, Bx); I := 0;
  While (C >= 0) And (C <> Bx) And (I < 200) Do
  Begin
    S := CStr(OSpec(T, C));
    While Length(S) < W Do S := S + ' ';
    If (S <> '') And (S[1] = '-') Then
      While Length(S) < W Do S := S + '-';
    SPutZ(OSpec(T, C), Copy(S, 1, MinL(W, GsItemW)));
    SWW(OA(T, C) + 20, W * 8);
    C := ONext(T, C);
    Inc(I);
  End;
  SWW(OA(T, Bx) + 20, W * 8);
  ObjOffset(T, GsT0 + K, Tx, Ty);
  X := OX(T, GsT0 + K) + OX(T, 2);
  If X + W * 8 > ScrW - 2 Then X := ScrW - 2 - W * 8;
  If X < 0 Then X := 0;
  SWW(OA(T, Bx) + 16, X);
End;

Function GsNewMenu(About : String) : LongInt;
Var M, I, T : LongInt; S : String;
Begin
  GsNewMenu := 0;
  M := -1;
  For I := 0 To 7 Do If (M < 0) And (GsMenus[I].T = 0) Then M := I;
  If M < 0 Then Exit;
  T := GsMem(GsMenuObj * 24);
  FillChar(GsMenus[M], SizeOf(TGsMenu), 0);
  GsMenus[M].T := T;
  For I := 0 To GsMenuObj - 1 Do GsObj(T, I, G_IBOX, 0, 0, 0, 0, 0, 0, 0);
  GsObj(T, 0, G_IBOX, 0, 0, 0, 0, 0, ScrW, ScrH);
  GsObj(T, 1, G_BOX, 0, 0, $00001100, 0, 0, ScrW, DeskY - 1);
  GsObj(T, 2, G_IBOX, 0, 0, 0, 16, 0, ScrW - 32, DeskY - 1);
  ObjAdd(T, 0, 1); ObjAdd(T, 1, 2);
  GsObj(T, GsScr, G_IBOX, 0, 0, 0, 0, DeskY, ScrW, ScrH - DeskY);
  ObjAdd(T, 0, GsScr);
  { titre Bureau et sa boite : a propos, separateur, 6 accessoires }
  S := ' Bureau ';
  GsObj(T, GsT0, G_TITLE, 0, 0, AesStr(S), 0, 0, Length(S) * 8, DeskY - 1);
  ObjAdd(T, 2, GsT0);
  GsMenus[M].TitX := Length(S) * 8;
  GsMenus[M].NT := 1;
  GsObj(T, GsBox0, G_BOX, 0, 0, $00FF1100, 0, 0, 22 * 8, 0);
  ObjAdd(T, GsScr, GsBox0);
  GsMenus[M].BoxW[0] := 22;
  If About = '' Then About := '  A propos...';
  GsObj(T, GsAbout, G_STRING, 0, 0, GsItemStr(About, 22), 0, 0, 22 * 8, GlHChar);
  ObjAdd(T, GsBox0, GsAbout);
  GsObj(T, GsAbout + 1, G_STRING, 0, OS_DISABLED, GsItemStr('----------------------------------------', 22),
    0, GlHChar, 22 * 8, GlHChar);
  ObjAdd(T, GsBox0, GsAbout + 1);
  For I := 0 To 5 Do
  Begin
    GsObj(T, GsAbout + 2 + I, G_STRING, 0, 0, GsItemStr('  Accessoire', 22), 0, (2 + I) * GlHChar, 22 * 8, GlHChar);
    ObjAdd(T, GsBox0, GsAbout + 2 + I);
  End;
  SWW(OA(T, GsBox0) + 22, 8 * GlHChar);
  GsMenus[M].NI[0] := 8;
  GsMenus[M].NextOb := GsItem0;
  If Length(About) + 1 > GsMenus[M].BoxW[0] Then GsMenus[M].BoxW[0] := MinL(GsItemW, Length(About) + 1);
  GsBoxFit(M, 0);
  SetOFlags(T, GsMenuObj - 1, OF_LASTOB);
  GsNewMenu := T;
End;

Function GsAddTitle(T : LongInt; S : String) : LongInt;
Var M, K, N : LongInt;
Begin
  GsAddTitle := -1;
  M := GsMenuOf(T);
  If (M < 0) Or (GsMenus[M].NT >= GsMaxT) Then Exit;
  K := GsMenus[M].NT;
  N := GsT0 + K;
  If (S = '') Or (S[1] <> ' ') Then S := ' ' + S;
  If S[Length(S)] <> ' ' Then S := S + ' ';
  GsObj(T, N, G_TITLE, 0, 0, AesStr(S), GsMenus[M].TitX, 0, Length(S) * 8, DeskY - 1);
  ObjAdd(T, 2, N);
  GsMenus[M].TitX := GsMenus[M].TitX + Length(S) * 8;
  GsObj(T, GsBox0 + K, G_BOX, 0, 0, $00FF1100, 0, 0, 8 * 8, 0);
  ObjAdd(T, GsScr, GsBox0 + K);
  GsMenus[M].BoxW[K] := 8;
  GsMenus[M].NI[K] := 0;
  Inc(GsMenus[M].NT);
  GsBoxFit(M, K);
  GsAddTitle := N;
End;

Function GsAddItem(T, Ti : LongInt; S : String) : LongInt;
Var M, K, N, St, L : LongInt;
Begin
  GsAddItem := -1;
  M := GsMenuOf(T);
  If M < 0 Then Exit;
  K := Ti - GsT0;
  If (K < 1) Or (K >= GsMenus[M].NT) Or (GsMenus[M].NextOb >= GsMenuObj - 1) Then Exit;
  N := GsMenus[M].NextOb;
  Inc(GsMenus[M].NextOb);
  St := 0;
  If (S <> '') And (S[1] = '-') Then St := OS_DISABLED;
  GsObj(T, N, G_STRING, 0, St, GsItemStr(S, Length(S)), 0, GsMenus[M].NI[K] * GlHChar, Length(S) * 8, GlHChar);
  ObjAdd(T, GsBox0 + K, N);
  Inc(GsMenus[M].NI[K]);
  SWW(OA(T, GsBox0 + K) + 22, GsMenus[M].NI[K] * GlHChar);
  { une colonne blanche a droite du texte, comme le GEM (sinon le texte
    touche le bord de la boite, surtout en moyenne resolution) }
  L := Length(S);
  If (St = 0) And (L > 0) And (S[L] <> ' ') Then Inc(L);
  If L > GsMenus[M].BoxW[K] Then GsMenus[M].BoxW[K] := MinL(GsItemW, L);
  GsBoxFit(M, K);
  GsAddItem := N;
End;

Procedure GsMenuText(T, N : LongInt; S : String);
Var Old : String; L : LongInt;
Begin
  If (T = 0) Or (N < 0) Then Exit;
  Old := CStr(OSpec(T, N));
  L := Length(Old);
  If GsMenuOf(T) >= 0 Then L := MaxL(L, MinL(GsItemW, Length(S)));
  While Length(S) < L Do S := S + ' ';
  SPutZ(OSpec(T, N), Copy(S, 1, L));
End;

{ ---- dialogues ---- }

Function GsDlgOf(T : LongInt) : LongInt;
Var I, F : LongInt;
Begin
  F := -1;
  For I := 0 To GsMaxDlg - 1 Do
  Begin
    If GsDlgs[I].T = T Then
    Begin
      GsDlgOf := I;
      Exit;
    End;
    If (F < 0) And (GsDlgs[I].T = 0) Then F := I;
  End;
  { arbre d'une ressource : on l'inscrit }
  If F >= 0 Then
  Begin
    FillChar(GsDlgs[F], SizeOf(TGsDlg), 0);
    GsDlgs[F].T := T;
  End;
  GsDlgOf := F;
End;

Function IsTed(Typ : LongInt) : Boolean;
Begin
  IsTed := (Typ = G_TEXT) Or (Typ = G_BOXTEXT) Or (Typ = G_FTEXT) Or (Typ = G_FBOXTEXT);
End;

Function GsNewDlg(N, X, Y, W, H : LongInt) : LongInt;
Var D, I, T : LongInt;
Begin
  GsNewDlg := 0;
  D := -1;
  For I := 0 To GsMaxDlg - 1 Do If (D < 0) And (GsDlgs[I].T = 0) Then D := I;
  If D < 0 Then Exit;
  If N < 1 Then N := 1;
  If N > 200 Then N := 200;
  T := GsMem((N + 1) * 24);
  FillChar(GsDlgs[D], SizeOf(TGsDlg), 0);
  GsDlgs[D].T := T; GsDlgs[D].Cap := N + 1; GsDlgs[D].N := 0;
  GsObj(T, 0, G_BOX, OF_LASTOB, OS_OUTLINED, $00021100, X * 8, Y * GlHChar, W * 8, H * GlHChar);
  GsNewDlg := T;
End;

Function GsAddDItem(T, Typ, Fl, X, Y, W, H, Bd, Col : LongInt) : LongInt;
Var D, N, Spec, Ted : LongInt;
Begin
  GsAddDItem := -1;
  D := GsDlgOf(T);
  If (D < 0) Or (GsDlgs[D].Cap = 0) Or (GsDlgs[D].N + 1 >= GsDlgs[D].Cap) Then Exit;
  N := GsDlgs[D].N + 1;
  Typ := Typ And $FF;
  If ((Typ = G_BUTTON) Or (Typ = G_STRING)) And (H = 0) Then H := 1;
  If IsTed(Typ) Then
  Begin
    Ted := GsMem(28);
    SWL(Ted, GsMem(82)); SWL(Ted + 4, GsMem(82)); SWL(Ted + 8, GsMem(82));
    SWW(Ted + 12, 3); SWW(Ted + 16, 0); SWW(Ted + 18, Col And $FFFF); SWW(Ted + 22, Bd);
    SWW(Ted + 24, 1); SWW(Ted + 26, 1);
    Spec := Ted;
  End
  Else If (Typ = G_BUTTON) Or (Typ = G_STRING) Or (Typ = G_TITLE) Then Spec := GsMem(82)
  Else Spec := ((Bd And $FF) Shl 16) Or (Col And $FFFF);
  SetOFlags(T, GsDlgs[D].N, OFlags(T, GsDlgs[D].N) And Not OF_LASTOB);
  GsObj(T, N, Typ, (Fl And Not OF_LASTOB) Or OF_LASTOB, 0, Spec, X * 8, Y * GlHChar, W * 8, H * GlHChar);
  ObjAdd(T, 0, N);
  GsDlgs[D].N := N;
  GsAddDItem := N;
End;

Procedure GsSetText(T, N : LongInt; S : String; Font, Just : LongInt);
Var Ty, Ted : LongInt;
Begin
  If (T = 0) Or (N < 0) Then Exit;
  Ty := OType(T, N);
  S := Copy(S, 1, 80);
  If IsTed(Ty) Then
  Begin
    Ted := OSpec(T, N);
    SPutZ(SRL(Ted), S);
    SPutZ(SRL(Ted + 4), S);
    SPutZ(SRL(Ted + 8), '');
    If (Font = 5) Or (Font = 3) Then SWW(Ted + 12, Font);
    SWW(Ted + 16, Just And 3);
    SWW(Ted + 24, Length(S) + 1); SWW(Ted + 26, Length(S) + 1);
  End
  Else If (Ty = G_BUTTON) Or (Ty = G_STRING) Or (Ty = G_TITLE) Then SPutZ(OSpec(T, N), S);
End;

Procedure GsSetEdit(T, N : LongInt; Tmpl, Valid, Init : String; Font, Just : LongInt);
Var Ted, Slots, I : LongInt;
Begin
  If (T = 0) Or (N < 0) Or Not IsTed(OType(T, N)) Then Exit;
  Ted := OSpec(T, N);
  Tmpl := Copy(Tmpl, 1, 80);
  Slots := 0;
  For I := 1 To Length(Tmpl) Do If Tmpl[I] = '_' Then Inc(Slots);
  If Valid = '' Then Valid := 'X';
  While Length(Valid) < Slots Do Valid := Valid + Valid[Length(Valid)];
  Init := Copy(Init, 1, Slots);
  SPutZ(SRL(Ted), Init);
  SPutZ(SRL(Ted + 4), Tmpl);
  SPutZ(SRL(Ted + 8), Copy(Valid, 1, 80));
  If (Font = 5) Or (Font = 3) Then SWW(Ted + 12, Font);
  SWW(Ted + 16, Just And 3);
  SWW(Ted + 24, Slots + 1); SWW(Ted + 26, Length(Tmpl) + 1);
  SetOFlags(T, N, OFlags(T, N) Or OF_EDITABLE);
End;

Procedure GsDlgRect(T : LongInt; Var X, Y, W, H : LongInt);
Begin
  X := OX(T, 0) - 3; Y := OY(T, 0) - 3; W := OW(T, 0) + 6; H := OH(T, 0) + 6;
End;

Procedure GsShow(D : LongInt);
Var T : LongInt;
Begin
  T := GsDlgs[D].T;
  If Not GsDlgs[D].Shown Then
  Begin
    { un dialogue jamais place est centre }
    If (OX(T, 0) = 0) And (OY(T, 0) = 0) Then FormCenter(T, GsDlgs[D].X, GsDlgs[D].Y, GsDlgs[D].W, GsDlgs[D].H);
    GsDlgRect(T, GsDlgs[D].X, GsDlgs[D].Y, GsDlgs[D].W, GsDlgs[D].H);
    GsDlgs[D].Shown := True;
  End;
  AClipFull;
  ObjDraw(T, 0, 8, 0, 0, ScrW, ScrH);
End;

Procedure GsHide(D : LongInt);
Begin
  If Not GsDlgs[D].Shown Then Exit;
  GsDlgs[D].Shown := False;
  FormDial(3, 0, 0, 0, 0, GsDlgs[D].X, GsDlgs[D].Y, GsDlgs[D].W, GsDlgs[D].H);
End;

{ ---- Get_Event ---- }

Procedure GsTransMsg(Ap : LongInt);
Begin
  { rien a traduire : les numeros des articles sont ceux des objets }
End;

Procedure GsEvOut(Ap : LongInt; Var Rs : TEvRes);
Begin
  If GsOut[Ap, 1] <> 0 Then SWW(GsOut[Ap, 1], Rs.Key);
  If GsOut[Ap, 2] <> 0 Then SWW(GsOut[Ap, 2], Rs.Mb);
  If GsOut[Ap, 3] <> 0 Then SWW(GsOut[Ap, 3], Rs.Clicks);
  If GsOut[Ap, 4] <> 0 Then SWW(GsOut[Ap, 4], Rs.Mx);
  If GsOut[Ap, 5] <> 0 Then SWW(GsOut[Ap, 5], Rs.My);
  If GsOut[Ap, 6] <> 0 Then SWW(GsOut[Ap, 6], Rs.Ks);
  If (Rs.Which And MU_KEYBD) = 0 Then
    If GsOut[Ap, 1] <> 0 Then SWW(GsOut[Ap, 1], 0);
  App[Ap].Ctx.R[0] := Rs.Which;
End;

Procedure GsGetEvent(Var Av : Array Of LongInt);
Var Fl, Clk, Msk, Sta, Ms, Buf, I, Ap : LongInt; M1, M2 : Array[0..4] Of LongInt; Rs : TEvRes;
Begin
  { Av[0..21] : masque, boutons, etat, clics, delai, rect. 1 (5), rect. 2 (5),
    puis les adresses : message, touche, boutons, clics, x, y, touches mortes }
  Fl := Av[0] And 63; Msk := Av[1]; Sta := Av[2]; Clk := Av[3]; Ms := Av[4];
  For I := 0 To 4 Do Begin M1[I] := Av[5 + I]; M2[I] := Av[10 + I]; End;
  Buf := Av[15];
  If Buf = 0 Then Fl := Fl And Not MU_MESAG;
  If Clk < 1 Then Clk := 1;
  GsAppSet;
  Ap := CurApp;
  For I := 0 To 6 Do GsOut[Ap, I] := Av[15 + I];
  If InAcc Then
  Begin
    If EvCheck(Ap, Fl, Clk, Msk, Sta, M1, M2, Buf, AesMs + Ms, Rs) Then
    Begin
      GsEvOut(Ap, Rs);
      R[0] := Rs.Which;
    End
    Else
    Begin
      AccBlock(200, Fl, Clk, Msk, Sta, Buf, Ms, 0, M1, M2);
      GsBlocked := Ap;
    End;
    Exit;
  End;
  EvWait(Ap, Fl, Clk, Msk, Sta, M1, M2, Buf, Ms, Rs);
  GsEvOut(Ap, Rs);
  R[0] := Rs.Which;
End;

{ ---- aiguillage ---- }

Function PasGemService(Sv : LongInt) : Boolean;
Var A, B, C, D, E, F, G, H, I, X, Y, W, Hh : LongInt; S, S2 : String; Av : Array[0..21] Of LongInt;
    L : TRl;
Begin
  PasGemService := True;
  If Not AesOn Then
  Begin
    PasGemService := False;
    Exit;
  End;
  GsAppSet;
  Case Sv Of
    S_INITGEM : Begin
                  PS^.CurWin := 0; PS^.OrgX := 0; PS^.OrgY := 0;
                  PS^.LinCol := 1; PS^.FilCol := 1; PS^.TxtCol := 1; PS^.FilSty := 1; PS^.DMode := 1;
                  MouseShape(0);
                  R[0] := CurApp;
                End;
    S_EXITGEM : Begin
                  If Not InAcc Then
                  Begin
                    If (MenuTree <> 0) And (MenuOwner = 0) And (GsMenuOf(MenuTree) >= 0) Then MenuBar(0, 0);
                    WKillApp(0);
                  End;
                End;
    S_ALERT : Begin B := RtPop; A := RtPop; R[0] := FormAlert(B, GetPS(A)); End;
    S_NEWMENU : Begin B := RtPop; A := RtPop; R[0] := GsNewMenu(GetPS(B)); End;
    S_DELMENU : Begin
                  A := RtPop;
                  If MenuTree = A Then MenuBar(0, 0);
                  I := GsMenuOf(A);
                  If I >= 0 Then GsMenus[I].T := 0;
                End;
    S_ADDMTITLE : Begin B := RtPop; A := RtPop; R[0] := GsAddTitle(A, GetPS(B)); End;
    S_ADDMITEM : Begin C := RtPop; B := RtPop; A := RtPop; R[0] := GsAddItem(A, B, GetPS(C)); End;
    S_DRAWMENU : Begin A := RtPop; If A <> 0 Then MenuBar(A, 1); End;
    S_ERASEMENU : Begin A := RtPop; If MenuTree = A Then MenuBar(0, 0); End;
    S_MENUHI, S_MENUNORMAL :
      Begin
        B := RtPop; A := RtPop;
        If (A <> 0) And (B > 0) Then
        Begin
          If Sv = S_MENUHI Then SetOState(A, B, OState(A, B) Or OS_SELECTED)
          Else SetOState(A, B, OState(A, B) And Not OS_SELECTED);
          If A = MenuTree Then MenuDrawBar;
        End;
      End;
    S_MENUCHECK : Begin
                    C := RtPop; B := RtPop; A := RtPop;
                    If (A <> 0) And (B > 0) Then
                      If C <> 0 Then SetOState(A, B, OState(A, B) Or OS_CHECKED)
                      Else SetOState(A, B, OState(A, B) And Not OS_CHECKED);
                  End;
    S_MENUENABLE, S_MENUDISABLE :
      Begin
        B := RtPop; A := RtPop;
        If (A <> 0) And (B > 0) Then
        Begin
          If Sv = S_MENUENABLE Then SetOState(A, B, OState(A, B) And Not OS_DISABLED)
          Else SetOState(A, B, OState(A, B) Or OS_DISABLED);
          If (A = MenuTree) And (OType(A, B) = G_TITLE) Then MenuDrawBar;
        End;
      End;
    S_MENUTEXT : Begin C := RtPop; B := RtPop; A := RtPop; GsMenuText(A, B, GetPS(C)); End;
    S_MENUREG : Begin B := RtPop; A := RtPop; R[0] := MenuRegister(CurApp, GetPS(B)); End;
    S_NEWWIN : Begin
                 H := RtPop; G := RtPop; F := RtPop; E := RtPop; B := RtPop; A := RtPop;
                 If (G <= 0) Or (H <= 0) Then Begin E := DeskX; F := DeskY; G := DeskW; H := DeskH; End;
                 I := WCreate(CurApp, A And $FFF, E, F, G, H);
                 If I > 0 Then
                 Begin
                   Win[I].NameA := GsWinStr + (I - 1) * 164;
                   Win[I].InfoA := Win[I].NameA + 82;
                   SPutZ(Win[I].NameA, Copy(GetPS(B), 1, 80));
                   SPutZ(Win[I].InfoA, '');
                   R[0] := I;
                 End
                 Else R[0] := -1;
               End;
    S_OPENWIN : Begin
                  E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
                  Begin
                    If (D <= 0) Or (E <= 0) Then
                    Begin
                      B := Win[A].FX + 20; C := Win[A].FY + 10; D := Win[A].FW - 40; E := Win[A].FH - 20;
                      If (D < 80) Or (E < 60) Then Begin B := Win[A].FX; C := Win[A].FY; D := Win[A].FW; E := Win[A].FH; End;
                    End;
                    If WOpen(A, B, C, D, E) Then ;
                  End;
                End;
    S_CLOSEWIN : Begin A := RtPop; If (A >= 1) And (A <= MaxWin) And Win[A].Used And Win[A].Open Then WClose(A); End;
    S_DELWIN : Begin
                 A := RtPop;
                 If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
                 Begin
                   If Win[A].Open Then WClose(A);
                   WDelete(A);
                   If PS^.CurWin = A Then Begin PS^.CurWin := 0; PS^.OrgX := 0; PS^.OrgY := 0; End;
                 End;
               End;
    S_SETWSIZE : Begin
                   E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                   If (A >= 1) And (A <= MaxWin) And Win[A].Used Then WSetCurr(A, B, C, D, E);
                 End;
    S_SETWNAME, S_SETWINFO :
      Begin
        B := RtPop; A := RtPop;
        If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
        Begin
          If Sv = S_SETWNAME Then C := Win[A].NameA Else C := Win[A].InfoA;
          If (C >= GsWinStr) And (C < GsWinStr + MaxWin * 164) Then
          Begin
            SPutZ(C, Copy(GetPS(B), 1, 80));
            If Win[A].Open Then WFrameArea(A, 0, 0, ScrW - 1, ScrH - 1);
          End;
        End;
      End;
    S_BORDERRECT, S_WORKRECT :
      Begin
        E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
        If (A < 1) Or (A > MaxWin) Or Not Win[A].Used Then
        Begin
          If Sv = S_BORDERRECT Then Begin X := 0; Y := 0; W := ScrW; Hh := ScrH; End
          Else Begin X := DeskX; Y := DeskY; W := DeskW; Hh := DeskH; End;
        End
        Else If Sv = S_BORDERRECT Then Begin X := Win[A].X; Y := Win[A].Y; W := Win[A].W; Hh := Win[A].H; End
        Else WWork(A, X, Y, W, Hh);
        SWW(B, X); SWW(C, Y); SWW(D, W); SWW(E, Hh);
      End;
    S_FIRSTRECT, S_NEXTRECT :
      Begin
        E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
        If (Sv = S_FIRSTRECT) Or (WinRlH <> A) Then WGetRl(A);
        If WinRlI < WinRl.N Then
        Begin
          SWW(B, WinRl.X1[WinRlI]); SWW(C, WinRl.Y1[WinRlI]);
          SWW(D, WinRl.X2[WinRlI] - WinRl.X1[WinRlI] + 1); SWW(E, WinRl.Y2[WinRlI] - WinRl.Y1[WinRlI] + 1);
          Inc(WinRlI);
        End
        Else Begin SWW(B, 0); SWW(C, 0); SWW(D, 0); SWW(E, 0); End;
      End;
    S_RECTINT : Begin
                  H := RtPop; G := RtPop; F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  X := MaxL(A, SRWs(E)); Y := MaxL(B, SRWs(F));
                  W := MinL(A + C, SRWs(E) + SRWs(G)) - X; Hh := MinL(B + D, SRWs(F) + SRWs(H)) - Y;
                  SWW(E, X); SWW(F, Y);
                  If (W > 0) And (Hh > 0) Then Begin SWW(G, W); SWW(H, Hh); R[0] := 1; End
                  Else Begin SWW(G, 0); SWW(H, 0); R[0] := 0; End;
                End;
    S_FRONTWIN : R[0] := WTop;
    S_BRINGFRONT : Begin A := RtPop; If (A >= 1) And (A <= MaxWin) And Win[A].Used And Win[A].Open Then WSetTop(A); End;
    S_SETWINDOW : Begin
                    A := RtPop;
                    If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
                    Begin
                      PS^.CurWin := A;
                      WWork(A, X, Y, W, Hh);
                      PS^.OrgX := X; PS^.OrgY := Y;
                    End
                    Else Begin PS^.CurWin := 0; PS^.OrgX := 0; PS^.OrgY := 0; End;
                  End;
    S_GETWINDOW : R[0] := PS^.CurWin;
    S_WINDGET : Begin
                  F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  X := 0; Y := 0; W := 0; Hh := 0;
                  If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
                    Case B Of
                      4 : WWork(A, X, Y, W, Hh);
                      5 : Begin X := Win[A].X; Y := Win[A].Y; W := Win[A].W; Hh := Win[A].H; End;
                      6 : Begin X := Win[A].PX; Y := Win[A].PY; W := Win[A].PW; Hh := Win[A].PH; End;
                      7 : Begin X := Win[A].FX; Y := Win[A].FY; W := Win[A].FW; Hh := Win[A].FH; End;
                      8 : X := Win[A].HSl;
                      9 : X := Win[A].VSl;
                      10 : X := WTop;
                      15 : X := Win[A].HSz;
                      16 : X := Win[A].VSz;
                    End
                  Else If B = 4 Then Begin X := DeskX; Y := DeskY; W := DeskW; Hh := DeskH; End
                  Else If B = 10 Then X := WTop;
                  If C <> 0 Then SWW(C, X);
                  If D <> 0 Then SWW(D, Y);
                  If E <> 0 Then SWW(E, W);
                  If F <> 0 Then SWW(F, Hh);
                End;
    S_WINDSET : Begin
                  F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                  If (A >= 1) And (A <= MaxWin) And Win[A].Used Then
                    Case B Of
                      5 : WSetCurr(A, C, D, E, F);
                      8 : Win[A].HSl := C;
                      9 : Win[A].VSl := C;
                      10 : If Win[A].Open Then WSetTop(A);
                      15 : Win[A].HSz := C;
                      16 : Win[A].VSz := C;
                    End;
                  If (A >= 1) And (A <= MaxWin) And Win[A].Used And Win[A].Open And (B In [8, 9, 15, 16]) Then
                    WFrameArea(A, 0, 0, ScrW - 1, ScrH - 1);
                End;
    S_GETEVENT : Begin
                   For I := 21 DownTo 0 Do Av[I] := RtPop;
                   GsGetEvent(Av);
                 End;
    S_NEWDLG : Begin
                 E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                 R[0] := GsNewDlg(A, B, C, D, E);
               End;
    S_DELDLG, S_ENDDLG :
      Begin
        A := RtPop;
        I := GsDlgOf(A);
        If I >= 0 Then
        Begin
          GsHide(I);
          If Sv = S_DELDLG Then GsDlgs[I].T := 0;
        End;
      End;
    S_ADDDITEM : Begin
                   I := RtPop; H := RtPop; G := RtPop; F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                   R[0] := GsAddDItem(A, B, C, D, E, F, G, H, I);
                 End;
    S_DCOLOR : Begin
                 E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                 If C <> 0 Then C := 1;
                 R[0] := ((A And 15) Shl 12) Or ((B And 15) Shl 8) Or (C Shl 7) Or ((D And 7) Shl 4) Or (E And 15);
               End;
    S_SETDTEXT : Begin
                   E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                   GsSetText(A, B, GetPS(C), D, E);
                 End;
    S_SETDEDIT : Begin
                   G := RtPop; F := RtPop; E := RtPop; D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                   GsSetEdit(A, B, GetPS(C), GetPS(D), GetPS(E), F, G);
                 End;
    S_OBJSETSTATE : Begin
                      D := RtPop; C := RtPop; B := RtPop; A := RtPop;
                      If (A <> 0) And (B >= 0) Then
                      Begin
                        SetOState(A, B, C);
                        I := GsDlgOf(A);
                        If (D <> 0) And (I >= 0) And GsDlgs[I].Shown Then
                        Begin
                          AClipFull;
                          ObjDraw(A, B, 8, 0, 0, ScrW, ScrH);
                        End;
                      End;
                    End;
    S_OBJSTATE : Begin B := RtPop; A := RtPop; If (A <> 0) And (B >= 0) Then R[0] := OState(A, B) Else R[0] := 0; End;
    S_OBJSETFLAGS : Begin C := RtPop; B := RtPop; A := RtPop; If (A <> 0) And (B >= 0) Then SetOFlags(A, B, C); End;
    S_OBJFLAGS : Begin B := RtPop; A := RtPop; If (A <> 0) And (B >= 0) Then R[0] := OFlags(A, B) Else R[0] := 0; End;
    S_CENTERDLG : Begin A := RtPop; If A <> 0 Then FormCenter(A, X, Y, W, Hh); End;
    S_DODLG, S_REDODLG :
      Begin
        B := RtPop; A := RtPop;
        I := GsDlgOf(A);
        If I < 0 Then R[0] := 0
        Else
        Begin
          If Not GsDlgs[I].Shown Then GsShow(I);
          R[0] := FormDo(A, B) And $7FFF;
        End;
      End;
    S_GETDEDIT : Begin
                   C := RtPop; B := RtPop; A := RtPop;
                   If (A <> 0) And (B >= 0) And IsTed(OType(A, B)) Then PutPS(C, CStr(SRL(OSpec(A, B))), 255)
                   Else If (A <> 0) And (B >= 0) Then PutPS(C, CStr(OSpec(A, B)), 255)
                   Else PutPS(C, '', 255);
                 End;
    S_SHOWDLG : Begin
                  B := RtPop; A := RtPop;
                  I := GsDlgOf(A);
                  If I >= 0 Then
                  Begin
                    If (B <= 0) Or Not GsDlgs[I].Shown Then GsShow(I)
                    Else
                    Begin
                      AClipFull;
                      ObjDraw(A, B, 8, 0, 0, ScrW, ScrH);
                    End;
                  End;
                End;
    S_GETINFILE : Begin
                    B := RtPop; A := RtPop;
                    S := GetPS(A); S2 := GetPS(B);
                    If Pos('\', S2) > 0 Then
                    Begin
                      I := Length(S2);
                      While (I > 0) And (S2[I] <> '\') Do Dec(I);
                      If S = '' Then S := Copy(S2, 1, I) + '*.*';
                      S2 := Copy(S2, I + 1, 255);
                    End;
                    If FselInput(S, S2, 'Choisir un fichier') And (S2 <> '') Then
                    Begin
                      PutPS(A, S, 80);
                      I := Length(S);
                      While (I > 0) And (S[I] <> '\') Do Dec(I);
                      PutPS(B, Copy(S, 1, I) + S2, 80);
                      R[0] := 1;
                    End
                    Else R[0] := 0;
                  End;
    S_GETOUTFILE : Begin
                     B := RtPop; A := RtPop;
                     S2 := GetPS(B); S := '';
                     I := Length(S2);
                     While (I > 0) And (S2[I] <> '\') Do Dec(I);
                     If I > 0 Then Begin S := Copy(S2, 1, I) + '*.*'; S2 := Copy(S2, I + 1, 255); End;
                     If FselInput(S, S2, Copy(GetPS(A), 1, 30)) And (S2 <> '') Then
                     Begin
                       I := Length(S);
                       While (I > 0) And (S[I] <> '\') Do Dec(I);
                       PutPS(B, Copy(S, 1, I) + S2, 80);
                       R[0] := 1;
                     End
                     Else R[0] := 0;
                   End;
    S_SETMFORM : Begin A := RtPop; ReadForm(A); End;
    S_SETMOUSE2 : Begin A := RtPop; MouseShape(A); End;
    S_SHOWMOUSE : MouseShow(False);
    S_HIDEMOUSE : MouseHide;
    S_LOADRSC : Begin
                  A := RtPop;
                  If RsrcLoad(CurApp, GetPS(A)) Then R[0] := 1 Else R[0] := 0;
                End;
    S_FREERSC : App[CurApp].Rsc := 0;
    S_FINDMENU, S_FINDDLG :
      Begin
        B := RtPop; A := RtPop;
        If App[CurApp].Rsc <> 0 Then SWL(B, RscGaddr(App[CurApp].Rsc, 0, A)) Else SWL(B, 0);
      End;
    S_FINDALERT : Begin
                    B := RtPop; A := RtPop;
                    If App[CurApp].Rsc <> 0 Then
                    Begin
                      C := RscGaddr(App[CurApp].Rsc, 5, A);
                      If C <> 0 Then PutPS(B, CStr(C), 255) Else PutPS(B, '', 255);
                    End
                    Else PutPS(B, '', 255);
                  End;
  Else
    PasGemService := False;
  End;
End;
{ ==================================================================== }
{ Environnement integre de Personal Pascal (PASCAL.PRG)                 }
{ ==================================================================== }
{ Adapte de l'environnement de OSSPAS.PAS (DEV-COOLS) : PASCAL.PRG est
  un petit programme du ST (MOVE.W #400,D0 ; TRAP #6) qui demande a
  l'hote d'ouvrir l'environnement. Celui-ci est une application du GEM
  ecrite en Pascal cote hote, comme le bureau : une fenetre d'edition,
  les menus Fichier, Edition, Compiler et Options, le compilateur et
  l'editeur de liens de Personal Pascal (partie 9) et l'execution du
  programme produit dans la meme machine (Pexec), puis le retour a
  l'editeur. }

Const
  EdMax = 4000;

Type
  TEdLines = Array[1..EdMax] Of String;
  PEdLines = ^TEdLines;

Var
  Ed : PEdLines;
  EdN, CurL, CurC, TopL, LeftC : LongInt;
  EdMod : Boolean;
  EdFile : String;
  EdProgT : LongInt;                    { 0 GEM, 1 TOS, 2 accessoire }
  EdDebug : Boolean;
  IdeW : LongInt;                       { fenetre de l'AES }
  IdeMenu, IdeMsg : LongInt;
  IdeQuit : Boolean;
  IdeClip : String;
  IdeFind : String;
  IdePath : String;
  MiAbout, MiNew, MiOpen, MiSave, MiSaveAs, MiPrint, MiQuit : LongInt;
  MiCut, MiCopy, MiPaste, MiDelL, MiFind, MiNext, MiGoto : LongInt;
  MiComp, MiLink, MiRun, MiCompRun, MiMsgs : LongInt;
  MiGem, MiTos, MiAcc, MiDbg : LongInt;
  TiFile, TiEdit, TiComp, TiOpt : LongInt;

Function EdLineH : LongInt;
Begin
  EdLineH := GlHChar;
End;

Procedure IdeWork(Var X, Y, W, H : LongInt);
Begin
  If IdeW > 0 Then WWork(IdeW, X, Y, W, H)
  Else Begin X := 0; Y := DeskY; W := ScrW; H := ScrH - DeskY; End;
End;

Function EdRows : LongInt;
Var X, Y, W, H : LongInt;
Begin
  IdeWork(X, Y, W, H);
  EdRows := MaxL(1, H Div EdLineH);
End;

Function EdCols : LongInt;
Var X, Y, W, H : LongInt;
Begin
  IdeWork(X, Y, W, H);
  EdCols := MaxL(1, W Div 8);
End;

{ ---- dessin ---- }

Procedure EdDrawIn(Cx1, Cy1, Cx2, Cy2 : LongInt);
Var X, Y, W, H, I, L, Ly, Cc : LongInt; S : String; Big : Boolean;
Begin
  IdeWork(X, Y, W, H);
  If Not RIsect(Cx1, Cy1, Cx2, Cy2, X, Y, X + W - 1, Y + H - 1) Then Exit;
  SurfScreen;
  ClipSet(Cx1, Cy1, Cx2, Cy2);
  SolidRect(Cx1, Cy1, Cx2, Cy2, 0, 1);
  Big := GlHChar >= 16;
  X := X + 4;
  For I := 0 To EdRows Do
  Begin
    L := TopL + I;
    If L > EdN Then Break;
    Ly := Y + I * EdLineH;
    If (Ly > Cy2) Or (Ly + EdLineH - 1 < Cy1) Then Continue;
    S := Copy(Ed^[L], LeftC, EdCols + 1);
    If S <> '' Then TextAt(X, Ly, S, Big, PixOfVdi(1), 2, 0);
    If L = CurL Then
    Begin
      Cc := CurC - LeftC;
      If (Cc >= 0) And (Cc <= EdCols) Then
        SolidRect(X + Cc * 8, Ly, X + Cc * 8 + 7, Ly + EdLineH - 1, 0, 3);
    End;
  End;
  ClipFull;
End;

{ rectangle de l'ecran : parties visibles de la fenetre }
Procedure EdRedrawRect(X1, Y1, X2, Y2 : LongInt);
Var L : TRl; I, A1, B1, A2, B2 : LongInt;
Begin
  If IdeW <= 0 Then Exit;
  WVisible(IdeW, L);
  For I := 0 To L.N - 1 Do
  Begin
    A1 := L.X1[I]; B1 := L.Y1[I]; A2 := L.X2[I]; B2 := L.Y2[I];
    If RIsect(A1, B1, A2, B2, X1, Y1, X2, Y2) Then EdDrawIn(A1, B1, A2, B2);
  End;
End;

Procedure EdRedrawAll;
Var X, Y, W, H : LongInt;
Begin
  IdeWork(X, Y, W, H);
  EdRedrawRect(X, Y, X + W - 1, Y + H - 1);
End;

Procedure EdRedrawLine(L : LongInt);
Var X, Y, W, H, Ly : LongInt;
Begin
  If (L < TopL) Or (L >= TopL + EdRows) Then Exit;
  IdeWork(X, Y, W, H);
  Ly := Y + (L - TopL) * EdLineH;
  EdRedrawRect(X, Ly, X + W - 1, Ly + EdLineH - 1);
End;

Procedure EdInfo;
Var S : String;
Begin
  If IdeW <= 0 Then Exit;
  S := ' Ligne ' + IStr(CurL) + '/' + IStr(EdN) + '  Colonne ' + IStr(CurC);
  If EdMod Then S := S + '  (modifi'#130')';
  Case EdProgT Of
    1 : S := S + '  - programme TOS';
    2 : S := S + '  - accessoire';
  Else
    S := S + '  - programme GEM';
  End;
  { fenetre etroite (basse resolution) : forme courte plutot qu'une ligne
    coupee au milieu d'un mot }
  If Length(S) > (Win[IdeW].W - 8) Div 8 Then
  Begin
    S := ' Ligne ' + IStr(CurL) + '/' + IStr(EdN) + '  Col. ' + IStr(CurC);
    If EdMod Then S := S + ' (modifi'#130')';
    Case EdProgT Of
      1 : S := S + '  TOS';
      2 : S := S + '  ACC';
    Else
      S := S + '  GEM';
    End;
  End;
  SPutZ(Win[IdeW].InfoA, Copy(S, 1, 80));
  If EdN > EdRows Then
  Begin
    Win[IdeW].VSl := ((TopL - 1) * 1000) Div MaxL(1, EdN - EdRows);
    Win[IdeW].VSz := MinL(1000, (EdRows * 1000) Div EdN);
  End
  Else
  Begin
    Win[IdeW].VSl := 0; Win[IdeW].VSz := 1000;
  End;
  If Win[IdeW].Open Then WFrameArea(IdeW, 0, 0, ScrW - 1, ScrH - 1);
End;

Procedure EdTitle;
Var S : String;
Begin
  If IdeW <= 0 Then Exit;
  If EdFile = '' Then S := ' Personal Pascal - SANSNOM.PAS ' Else S := ' Personal Pascal - ' + EdFile + ' ';
  SPutZ(Win[IdeW].NameA, Copy(S, 1, 80));
End;

{ la ligne du curseur reste visible ; Vrai si tout est a redessiner }
Function EdScroll : Boolean;
Var Ch : Boolean;
Begin
  Ch := False;
  If CurL < 1 Then CurL := 1;
  If CurL > EdN Then CurL := EdN;
  If CurC < 1 Then CurC := 1;
  If CurC > 250 Then CurC := 250;
  If CurL < TopL Then Begin TopL := CurL; Ch := True; End;
  If CurL >= TopL + EdRows Then Begin TopL := CurL - EdRows + 1; Ch := True; End;
  If CurC < LeftC Then Begin LeftC := MaxL(1, CurC - 8); Ch := True; End;
  If CurC >= LeftC + EdCols Then Begin LeftC := CurC - EdCols + 8; Ch := True; End;
  EdScroll := Ch;
End;

Procedure EdMoved(OldL : LongInt);
Begin
  If EdScroll Then EdRedrawAll
  Else
  Begin
    If OldL <> CurL Then EdRedrawLine(OldL);
    EdRedrawLine(CurL);
  End;
  EdInfo;
End;

{ ---- fichiers ---- }

Procedure EdClear;
Begin
  EdN := 1; Ed^[1] := '';
  CurL := 1; CurC := 1; TopL := 1; LeftC := 1;
  EdMod := False;
End;

Function EdLoad(P : String) : Boolean;
Var Buf : PBytes; Len, I, C : LongInt; S : String;
Begin
  EdLoad := False;
  If Not VfsLoad(P, Buf, Len) Then Exit;
  EdN := 0; S := '';
  For I := 0 To Len - 1 Do
  Begin
    C := Buf^[I];
    If C = 13 Then Continue;
    If C = 10 Then
    Begin
      If EdN < EdMax Then Begin Inc(EdN); Ed^[EdN] := S; End;
      S := '';
    End
    Else If C = 9 Then S := S + '  '
    Else If (C <> 26) And (Length(S) < 250) Then S := S + Chr(C);
  End;
  If (S <> '') Or (EdN = 0) Then
    If EdN < EdMax Then Begin Inc(EdN); Ed^[EdN] := S; End;
  BigFree(Buf, Len + 16);
  CurL := 1; CurC := 1; TopL := 1; LeftC := 1;
  EdMod := False;
  EdFile := UpStr(P);
  EdLoad := True;
End;

Function EdSave(P : String) : Boolean;
Var Buf : PBytes; Len, I, J, N : LongInt;
Begin
  N := 0;
  For I := 1 To EdN Do N := N + Length(Ed^[I]) + 2;
  Buf := BigMem(N + 16);
  Len := 0;
  For I := 1 To EdN Do
  Begin
    For J := 1 To Length(Ed^[I]) Do Begin Buf^[Len] := Ord(Ed^[I][J]); Inc(Len); End;
    Buf^[Len] := 13; Buf^[Len + 1] := 10; Len := Len + 2;
  End;
  EdSave := VfsSave(P, Buf, Len);
  BigFree(Buf, N + 16);
  EdFile := UpStr(P);
  EdMod := False;
End;

{ ---- l'environnement : fenetre et menus ---- }

Procedure IdeChecks;
Begin
  If EdProgT = 0 Then SetOState(IdeMenu, MiGem, OS_CHECKED) Else SetOState(IdeMenu, MiGem, 0);
  If EdProgT = 1 Then SetOState(IdeMenu, MiTos, OS_CHECKED) Else SetOState(IdeMenu, MiTos, 0);
  If EdProgT = 2 Then SetOState(IdeMenu, MiAcc, OS_CHECKED) Else SetOState(IdeMenu, MiAcc, 0);
  If EdDebug Then SetOState(IdeMenu, MiDbg, OS_CHECKED) Else SetOState(IdeMenu, MiDbg, 0);
End;

Procedure IdeBuildMenu;
Var I : LongInt;
Begin
  MenuBegin;
  MenuTitle('Bureau');
  TiFile := MenuTitle('Fichier');
  TiEdit := MenuTitle(#144'dition');
  TiComp := MenuTitle('Compiler');
  TiOpt := MenuTitle('Options');
  MenuScreen;
  MenuBox(0, 26);
  MiAbout := MenuItem('  Infos sur Pascal...', False);
  MenuSep;
  For I := 1 To 6 Do MenuItem('  Accessoire ' + IStr(I), False);
  MenuBox(1, 26);
  MiNew := MenuItem('  Nouveau', False);
  MiOpen := MenuItem('  Ouvrir...          ^O', False);
  MiSave := MenuItem('  Enregistrer        ^S', False);
  MiSaveAs := MenuItem('  Enregistrer sous...', False);
  MenuSep;
  MiPrint := MenuItem('  Imprimer', False);
  MenuSep;
  MiQuit := MenuItem('  Quitter            ^Q', False);
  MenuBox(2, 26);
  MiCut := MenuItem('  Couper la ligne    ^X', False);
  MiCopy := MenuItem('  Copier la ligne    ^C', False);
  MiPaste := MenuItem('  Coller             ^V', False);
  MiDelL := MenuItem('  Effacer la ligne   ^Y', False);
  MenuSep;
  MiFind := MenuItem('  Rechercher...      ^F', False);
  MiNext := MenuItem('  Suivant            ^N', False);
  MiGoto := MenuItem('  Aller '#133' la ligne...^G', False);
  MenuBox(3, 28);
  MiComp := MenuItem('  Compiler             F9', False);
  MiLink := MenuItem('  Compiler et lier    F10', False);
  MiRun := MenuItem('  Ex'#130'cuter             F8', False);
  MiCompRun := MenuItem('  Tout faire et ex'#130'cuter ^R', False);
  MenuSep;
  MiMsgs := MenuItem('  Messages du compilateur', False);
  MenuBox(4, 26);
  MiGem := MenuItem('  Programme GEM (.PRG)', False);
  MiTos := MenuItem('  Programme TOS (.TOS)', False);
  MiAcc := MenuItem('  Accessoire (.ACC)', False);
  MenuSep;
  MiDbg := MenuItem('  Mode de mise au point', False);
  TbEnd;
  IdeMenu := MbT;
End;

Procedure IdeOpenUi;
Var X, Y, W, H : LongInt;
Begin
  AesOn := True;
  If Not App[0].Used Then
    If AppNew(False, CurBp, 'PASCAL') = 0 Then ;
  CurApp := 0;
  WKillApp(0);
  IdeBuildMenu;
  IdeChecks;
  IdeMsg := AesMem(32);
  MenuBar(IdeMenu, 1);
  SurfScreen; ClipFull;
  MouseShape(0);
  MouseShow(True);
  RedrawArea(0, DeskY, ScrW - 1, ScrH - 1);
  IdeW := WCreate(0, $FFF And Not (W_HSLIDE Or W_LFARROW Or W_RTARROW), DeskX, DeskY, DeskW, DeskH);
  If IdeW > 0 Then
  Begin
    Win[IdeW].NameA := AesMem(84);
    Win[IdeW].InfoA := AesMem(84);
    EdTitle;
    SPutZ(Win[IdeW].InfoA, '');
    X := DeskX; Y := DeskY; W := DeskW; H := DeskH;
    If WOpen(IdeW, X, Y, W, H) Then ;
    App[0].MsgN := 0;
    EdInfo;
    EdRedrawAll;
  End;
End;

Procedure IdeCloseUi;
Begin
  If IdeW > 0 Then
  Begin
    If Win[IdeW].Open Then WClose(IdeW);
    WDelete(IdeW);
  End;
  IdeW := 0;
  MenuBar(0, 0);
End;

{ ---- boites de dialogue ---- }

Function IdeAsk(Title, Lbl, Value : String; Len : LongInt; Valid : String; Var R : String) : Boolean;
Var Ted, Bo, Rs, Mark : LongInt;
Begin
  Mark := AesMemTop;
  DgBegin(MaxL(40, Length(Lbl) + Len + 6), 8, Title);
  DgField(2, 3, Lbl, Value, Len, Valid, Ted);
  Bo := DgButton(6, 6, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  DgButton(22, 6, 12, 'Annuler', OF_EXIT);
  Rs := DgRun(0);
  R := TedStr(Ted);
  IdeAsk := Rs = Bo;
  AesMemTop := Mark;
End;

Function IdeAlert(Def : LongInt; S : String) : LongInt;
Var Mark : LongInt;
Begin
  Mark := AesMemTop;
  IdeAlert := FormAlert(Def, S);
  AesMemTop := Mark;
End;

Function IdeFsel(Title : String; Var P : String) : Boolean;
Var Path, Nm : String; I, Mark : LongInt;
Begin
  Mark := AesMemTop;
  Path := IdePath;
  If Path = '' Then Path := 'C:\*.PAS';
  Nm := '';
  If P <> '' Then
  Begin
    I := Length(P);
    While (I > 0) And (P[I] <> '\') Do Dec(I);
    Nm := Copy(P, I + 1, 12);
  End;
  IdeFsel := False;
  If FselInput(Path, Nm, Title) And (Nm <> '') Then
  Begin
    IdePath := Path;
    I := Length(Path);
    While (I > 0) And (Path[I] <> '\') Do Dec(I);
    P := Copy(Path, 1, I) + Nm;
    If Pos('.', Nm) = 0 Then P := P + '.PAS';
    IdeFsel := True;
  End;
  AesMemTop := Mark;
  EdRedrawAll;
End;

Function IdeSaveAs : Boolean;
Var P : String;
Begin
  IdeSaveAs := False;
  P := EdFile;
  If Not IdeFsel('ENREGISTRER LE SOURCE', P) Then Exit;
  If VfsExists(P) Then
    If IdeAlert(2, '[2][' + PathName(P) + '|existe d'#130'j'#133'.|Le remplacer ?][Remplacer|Annuler]') <> 1 Then Exit;
  If Not EdSave(P) Then
  Begin
    Dummy := IdeAlert(1, '[3][Enregistrement impossible.][ Annuler ]');
    Exit;
  End;
  EdTitle;
  EdInfo;
  IdeSaveAs := True;
End;

Function IdeSave : Boolean;
Begin
  If EdFile = '' Then IdeSave := IdeSaveAs
  Else
  Begin
    IdeSave := EdSave(EdFile);
    EdInfo;
  End;
End;

{ Vrai si l'on peut abandonner le texte }
Function IdeCanDrop : Boolean;
Var R : LongInt;
Begin
  IdeCanDrop := True;
  If Not EdMod Then Exit;
  R := IdeAlert(1, '[2][Le texte a '#130't'#130' modifi'#130'.|L''enregistrer ?][Enregistrer|Abandonner|Annuler]');
  If R = 1 Then IdeCanDrop := IdeSave
  Else IdeCanDrop := R = 2;
End;

{ ---- compilation ---- }

Procedure IdeMessages;
Var I, N, Mark, Bo : LongInt;
Begin
  Mark := AesMemTop;
  N := MinL(CompLogN, 12);
  DgBegin(70, N + 6, 'MESSAGES DU COMPILATEUR');
  If N = 0 Then DgText(2, 2, 'Aucun message.')
  Else For I := 1 To N Do DgText(2, 1 + I, Copy(CompLog[I], 1, 66));
  Bo := DgButton(29, N + 4, 12, 'OK', OF_EXIT Or OF_DEFAULT);
  Dummy := DgRun(0);
  AesMemTop := Mark;
  EdRedrawAll;
  If Bo = 0 Then ;
End;

{ position de la premiere erreur : NOM(ligne,colonne) }
Procedure IdeGotoErr;
Var S : String; P, Q, L, C, Old : LongInt;
Begin
  If CompLogN = 0 Then Exit;
  S := CompLog[1];
  P := Pos('(', S); Q := Pos(')', S);
  If (P = 0) Or (Q < P) Then Exit;
  S := Copy(S, P + 1, Q - P - 1);
  P := Pos(',', S);
  If P = 0 Then Exit;
  L := SVal(Copy(S, 1, P - 1), 0); C := SVal(Copy(S, P + 1, 9), 1);
  If (L >= 1) And (L <= EdN) Then
  Begin
    Old := CurL;
    CurL := L; CurC := MaxL(1, C);
    EdMoved(Old);
  End;
End;

Var
  IdeLast : String;                     { dernier programme produit }

Function IdeBuild : Boolean;
Var P, Q, Msg : String; Mark, R : LongInt;
Begin
  IdeBuild := False;
  If EdMod Or (EdFile = '') Then
    If Not IdeSave Then Exit;
  MouseShape(2);
  Msg := '';
  P := PasBuild(EdFile, EdProgT, EdDebug);
  MouseShape(0);
  If P = '' Then
  Begin
    IdeGotoErr;
    If CompLogN > 0 Then Q := CompLog[1] Else Q := 'erreur inconnue';
    R := Pos(')', Q);
    If (R > 0) And (R < 40) Then Q := Copy(Q, R + 2, 255);
    { coupure du message en lignes de 30 caracteres au plus }
    Msg := '';
    While Length(Q) > 30 Do
    Begin
      R := 30;
      While (R > 1) And (Q[R] <> ' ') Do Dec(R);
      If R <= 1 Then R := 30;
      Msg := Msg + '|' + Copy(Q, 1, R);
      Q := Copy(Q, R + 1, 255);
    End;
    Msg := Msg + '|' + Q;
    { fichier de sortie protege (ex. fichier venu du CD en direct) }
    If (CompLogN > 0) And (Pos('Impossible de cr', CompLog[1]) > 0) Then
      Msg := Msg + '|(fichier en lecture seule ?)';
    Mark := AesMemTop;
    R := FormAlert(1, '[3][Erreur de compilation' + Msg + '|(' + IStr(CompLogN) + ' message(s))][ OK |Messages]');
    AesMemTop := Mark;
    If R = 2 Then IdeMessages;
    EdRedrawAll;
    Exit;
  End;
  IdeLast := P;
  IdeBuild := True;
End;

{ execution du programme produit, puis retour a l'editeur }
Procedure IdeRun(P : String);
Var Sv : TApp; Gem : Boolean; Rc, I : LongInt; Ext, Tail : String;
Begin
  If (P = '') Or Not VfsExists(P) Then
  Begin
    Dummy := IdeAlert(1, '[1][Aucun programme '#133' ex'#130'cuter :|compilez d''abord.][ OK ]');
    Exit;
  End;
  Ext := ExtOf(PathName(P));
  If Ext = 'ACC' Then
  Begin
    Dummy := IdeAlert(1, '[1][Un accessoire est charg'#130'|au d'#130'marrage du bureau :|copiez-le sur C:\ puis|r'#130'initialisez la machine.][ OK ]');
    Exit;
  End;
  Gem := (Ext = 'PRG') Or (Ext = 'APP');
  Tail := '';
  If Ext = 'TTP' Then
    If Not IdeAsk('PARAM'#138'TRES', 'Param'#138'tres : ', '', 30, 'X', Tail) Then Exit;
  Sv := App[0];
  IdeCloseUi;
  App[0].Used := False;
  SurfScreen; ClipFull;
  If Gem Then
  Begin
    MenuDrawBar;
    DrawDeskRect(DeskX, DeskY, DeskX + DeskW - 1, DeskY + DeskH - 1);
    MouseShape(2);
  End
  Else
  Begin
    MouseHide;
    SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
    ConReset; ConClear;
    ConOut(27); ConOut(Ord('e'));
  End;
  SWB(M_ENV + 300, Length(Tail));
  For I := 1 To Length(Tail) Do SWB(M_ENV + 300 + I, Ord(Tail[I]));
  SWB(M_ENV + 301 + Length(Tail), 0);
  Log('Personal Pascal : execution de ' + P);
  Rc := DoPexec(0, P, M_ENV + 300, 0);
  If AbortAll Then Exit;
  If Not Gem Then
  Begin
    ConStr(#13#10'Fin du programme (code ' + IStr(Rc) + ') : appuyez sur une touche.');
    KbdFlush;
    Dummy := WaitKey;
    ConOut(27); ConOut(Ord('f'));
  End;
  If ShiftRes <> DeskRes Then ApplyRes(DeskRes);
  AesGeometry;
  App[0] := Sv;
  App[0].Used := True;
  App[0].MsgN := 0;
  IdeOpenUi;
End;

{ ---- edition ---- }

Procedure EdInsLine(At : LongInt; S : String);
Var I : LongInt;
Begin
  If EdN >= EdMax Then Exit;
  For I := EdN DownTo At Do Ed^[I + 1] := Ed^[I];
  Ed^[At] := S;
  Inc(EdN);
End;

Procedure EdDelLine(At : LongInt);
Var I : LongInt;
Begin
  If EdN <= 1 Then
  Begin
    Ed^[1] := '';
    Exit;
  End;
  For I := At To EdN - 1 Do Ed^[I] := Ed^[I + 1];
  Dec(EdN);
End;

Procedure EdTouch;
Begin
  If Not EdMod Then
  Begin
    EdMod := True;
  End;
End;

Procedure EdFindNext;
Var L, P, Old : LongInt; S, F : String;
Begin
  If IdeFind = '' Then Exit;
  F := UpStr(IdeFind);
  For L := CurL To EdN Do
  Begin
    S := UpStr(Ed^[L]);
    If L = CurL Then
    Begin
      P := Pos(F, Copy(S, CurC + 1, 255));
      If P > 0 Then P := P + CurC;
    End
    Else P := Pos(F, S);
    If P > 0 Then
    Begin
      Old := CurL;
      CurL := L; CurC := P;
      EdMoved(Old);
      Exit;
    End;
  End;
  Dummy := IdeAlert(1, '[1][Texte introuvable :|' + Copy(IdeFind, 1, 30) + '][ OK ]');
End;

Procedure IdeCommand(It : LongInt);
Var P, S : String; Old, N, I : LongInt;
Begin
  Old := CurL;
  If It = MiAbout Then
    Dummy := IdeAlert(1, '[1][Personal Pascal pour ATARIST|Compilateur, '#130'diteur de liens|et environnement adapt'#130's de|OSSPAS (DEV-COOLS)][ OK ]')
  Else If It = MiNew Then
  Begin
    If IdeCanDrop Then
    Begin
      EdClear; EdFile := '';
      EdTitle; EdInfo; EdRedrawAll;
    End;
  End
  Else If It = MiOpen Then
  Begin
    If IdeCanDrop Then
    Begin
      P := '';
      If IdeFsel('OUVRIR UN SOURCE', P) Then
        If Not EdLoad(P) Then Dummy := IdeAlert(1, '[3][Fichier introuvable :|' + PathName(P) + '][ Annuler ]');
      EdTitle; EdInfo; EdRedrawAll;
    End;
  End
  Else If It = MiSave Then Begin If IdeSave Then ; End
  Else If It = MiSaveAs Then Begin If IdeSaveAs Then ; End
  Else If It = MiPrint Then
  Begin
    For N := 1 To EdN Do
    Begin
      For I := 1 To Length(Ed^[N]) Do PrnOut(Ord(Ed^[N][I]));
      PrnOut(13); PrnOut(10);
    End;
    Dummy := IdeAlert(1, '[1][Texte envoy'#130' '#133' l''imprimante.][ OK ]');
  End
  Else If It = MiQuit Then
  Begin
    If IdeCanDrop Then IdeQuit := True;
  End
  Else If It = MiCut Then
  Begin
    IdeClip := Ed^[CurL]; EdDelLine(CurL); EdTouch;
    If CurL > EdN Then CurL := EdN;
    CurC := 1; EdScroll; EdRedrawAll; EdInfo;
  End
  Else If It = MiCopy Then IdeClip := Ed^[CurL]
  Else If It = MiPaste Then
  Begin
    EdInsLine(CurL, IdeClip); EdTouch;
    Inc(CurL); CurC := 1;
    EdScroll; EdRedrawAll; EdInfo;
  End
  Else If It = MiDelL Then
  Begin
    EdDelLine(CurL); EdTouch;
    If CurL > EdN Then CurL := EdN;
    CurC := 1; EdScroll; EdRedrawAll; EdInfo;
  End
  Else If It = MiFind Then
  Begin
    If IdeAsk('RECHERCHER', 'Texte : ', IdeFind, 30, 'X', S) Then
    Begin
      IdeFind := S;
      EdRedrawAll;
      EdFindNext;
    End
    Else EdRedrawAll;
  End
  Else If It = MiNext Then EdFindNext
  Else If It = MiGoto Then
  Begin
    If IdeAsk('ALLER '#133' LA LIGNE', 'Ligne : ', IStr(CurL), 5, '9', S) Then
    Begin
      CurL := SVal(S, CurL); CurC := 1;
      EdRedrawAll;
      EdMoved(Old);
    End
    Else EdRedrawAll;
  End
  Else If It = MiComp Then
  Begin
    If IdeBuild Then
      Dummy := IdeAlert(1, '[1][Compilation et liaison r'#130'ussies :|' + IdeLast + '][ OK ]');
  End
  Else If It = MiLink Then
  Begin
    If IdeBuild Then
      If IdeAlert(1, '[1][Programme produit :|' + IdeLast + '][ OK |Ex'#130'cuter]') = 2 Then IdeRun(IdeLast);
  End
  Else If It = MiRun Then
  Begin
    If IdeLast = '' Then
    Begin
      If EdFile <> '' Then
      Begin
        P := ChangeExt(EdFile, PrgExt(EdProgT));
        If VfsExists(P) Then IdeLast := P;
      End;
    End;
    IdeRun(IdeLast);
  End
  Else If It = MiCompRun Then
  Begin
    If IdeBuild Then IdeRun(IdeLast);
  End
  Else If It = MiMsgs Then IdeMessages
  Else If It = MiGem Then Begin EdProgT := 0; IdeChecks; EdInfo; End
  Else If It = MiTos Then Begin EdProgT := 1; IdeChecks; EdInfo; End
  Else If It = MiAcc Then Begin EdProgT := 2; IdeChecks; EdInfo; End
  Else If It = MiDbg Then Begin EdDebug := Not EdDebug; IdeChecks; End;
End;

Procedure IdeKey(K, Ks : LongInt);
Var Sc, Ch, Old, I, Ind : LongInt; S : String; Ctl : Boolean;
Begin
  Sc := (K Shr 8) And $FF; Ch := K And $FF;
  Ctl := (Ks And 4) <> 0;
  Old := CurL;
  { raccourcis }
  If (Ch > 0) And (Ch < 32) And (Ch <> 8) And (Ch <> 9) And (Ch <> 13) And (Ch <> 27) Then
  Begin
    Case Ch + 64 Of
      Ord('O') : IdeCommand(MiOpen);
      Ord('S') : IdeCommand(MiSave);
      Ord('Q') : IdeCommand(MiQuit);
      Ord('X') : IdeCommand(MiCut);
      Ord('C') : IdeCommand(MiCopy);
      Ord('V') : IdeCommand(MiPaste);
      Ord('Y') : IdeCommand(MiDelL);
      Ord('F') : IdeCommand(MiFind);
      Ord('N') : IdeCommand(MiNext);
      Ord('G') : IdeCommand(MiGoto);
      Ord('R') : IdeCommand(MiCompRun);
    End;
    Exit;
  End;
  Case Sc Of
    $43 : Begin IdeCommand(MiComp); Exit; End;      { F9 }
    $44 : Begin IdeCommand(MiLink); Exit; End;      { F10 }
    $42 : Begin IdeCommand(MiRun); Exit; End;       { F8 }
    $48 : Begin Dec(CurL); EdMoved(Old); Exit; End;
    $50 : Begin If CurL < EdN Then Inc(CurL); EdMoved(Old); Exit; End;
    $4B : Begin If CurC > 1 Then Dec(CurC) Else If CurL > 1 Then Begin Dec(CurL); CurC := Length(Ed^[CurL]) + 1; End; EdMoved(Old); Exit; End;
    $4D : Begin Inc(CurC); EdMoved(Old); Exit; End;
    $73 : Begin CurC := 1; EdMoved(Old); Exit; End;
    $74 : Begin CurC := Length(Ed^[CurL]) + 1; EdMoved(Old); Exit; End;
    $47 : Begin
            If (Ks And 3) <> 0 Then Begin CurL := EdN; CurC := 1; End
            Else Begin CurL := 1; CurC := 1; End;
            EdMoved(Old); Exit;
          End;
    $49, $4A : Begin CurL := CurL - EdRows; TopL := MaxL(1, TopL - EdRows); EdScroll; EdRedrawAll; EdInfo; Exit; End;
    $51, $4E : Begin
                 CurL := MinL(EdN, CurL + EdRows);
                 TopL := MaxL(1, MinL(TopL + EdRows, EdN - EdRows + 1));
                 EdScroll; EdRedrawAll; EdInfo; Exit;
               End;
    $61 : Exit;                                      { Undo }
    $62 : Begin IdeCommand(MiAbout); Exit; End;      { Help }
  End;
  S := Ed^[CurL];
  While Length(S) < CurC - 1 Do S := S + ' ';
  If (Ch = 13) Or (Sc = $72) Then
  Begin
    Ind := 0;
    While (Ind < Length(Ed^[CurL])) And (Ed^[CurL][Ind + 1] = ' ') Do Inc(Ind);
    Ed^[CurL] := Copy(S, 1, CurC - 1);
    EdInsLine(CurL + 1, '');
    S := Copy(S, CurC, 255);
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    For I := 1 To MinL(Ind, CurC - 1) Do S := ' ' + S;
    Ed^[CurL + 1] := S;
    Inc(CurL); CurC := MinL(Ind, Old) + 1;
    If CurC > Ind + 1 Then CurC := Ind + 1;
    EdTouch;
    EdScroll; EdRedrawAll; EdInfo;
    Exit;
  End;
  If Ch = 8 Then
  Begin
    If CurC > 1 Then
    Begin
      Delete(S, CurC - 1, 1);
      Ed^[CurL] := S; Dec(CurC);
      EdTouch; EdScroll; EdRedrawLine(CurL); EdInfo;
    End
    Else If CurL > 1 Then
    Begin
      CurC := Length(Ed^[CurL - 1]) + 1;
      Ed^[CurL - 1] := Ed^[CurL - 1] + Ed^[CurL];
      EdDelLine(CurL);
      Dec(CurL);
      EdTouch; EdScroll; EdRedrawAll; EdInfo;
    End;
    Exit;
  End;
  If (Ch = 127) Or (Sc = $53) Then
  Begin
    If CurC <= Length(Ed^[CurL]) Then
    Begin
      Delete(S, CurC, 1);
      Ed^[CurL] := S;
      EdTouch; EdRedrawLine(CurL); EdInfo;
    End
    Else If CurL < EdN Then
    Begin
      Ed^[CurL] := S + Ed^[CurL + 1];
      EdDelLine(CurL + 1);
      EdTouch; EdRedrawAll; EdInfo;
    End;
    Exit;
  End;
  If Ch = 9 Then
  Begin
    Insert('  ', S, CurC);
    Ed^[CurL] := Copy(S, 1, 250); CurC := CurC + 2;
    EdTouch; If EdScroll Then EdRedrawAll Else EdRedrawLine(CurL); EdInfo;
    Exit;
  End;
  If (Ch >= 32) And (Ch <> 127) Then
  Begin
    If Length(S) >= 250 Then Exit;
    Insert(Chr(Ch), S, CurC);
    Ed^[CurL] := S; Inc(CurC);
    EdTouch;
    If EdScroll Then EdRedrawAll Else EdRedrawLine(CurL);
    EdInfo;
  End;
End;

Procedure IdeClick(Mx, My, Clicks : LongInt);
Var X, Y, W, H, Old : LongInt;
Begin
  IdeWork(X, Y, W, H);
  If (Mx < X) Or (My < Y) Or (Mx >= X + W) Or (My >= Y + H) Then Exit;
  Old := CurL;
  CurL := MinL(EdN, TopL + (My - Y) Div EdLineH);
  CurC := LeftC + MaxL(0, Mx - X - 4) Div 8;
  EdMoved(Old);
End;

Procedure IdeMessage(Bf : LongInt);
Var Ty, Old, N : LongInt;
Begin
  Ty := SRW(Bf);
  Case Ty Of
    MN_SELECTED :
      Begin
        IdeCommand(SRW(Bf + 8));
        If IdeMenu <> 0 Then
        Begin
          SetOState(IdeMenu, SRW(Bf + 6), OState(IdeMenu, SRW(Bf + 6)) And Not OS_SELECTED);
          If MenuTree = IdeMenu Then MenuDrawBar;
        End;
      End;
    WM_REDRAW : If SRW(Bf + 6) = IdeW Then
                  EdRedrawRect(SRWs(Bf + 8), SRWs(Bf + 10), SRWs(Bf + 8) + SRWs(Bf + 12) - 1, SRWs(Bf + 10) + SRWs(Bf + 14) - 1);
    WM_TOPPED : WSetTop(SRW(Bf + 6));
    WM_CLOSED : IdeCommand(MiQuit);
    WM_FULLED : If SRW(Bf + 6) = IdeW Then
                Begin
                  If (Win[IdeW].W = DeskW) And (Win[IdeW].H = DeskH) Then
                    WSetCurr(IdeW, DeskX + 40, DeskY + 30, DeskW - 80, DeskH - 60)
                  Else WSetCurr(IdeW, DeskX, DeskY, DeskW, DeskH);
                  EdScroll; EdInfo;
                End;
    WM_SIZED, WM_MOVED :
      If SRW(Bf + 6) = IdeW Then
      Begin
        WSetCurr(IdeW, SRWs(Bf + 8), SRWs(Bf + 10), MaxL(160, SRWs(Bf + 12)), MaxL(80, SRWs(Bf + 14)));
        EdScroll; EdInfo;
      End;
    WM_ARROWED :
      Begin
        Old := CurL;
        Case SRW(Bf + 8) Of
          0 : TopL := MaxL(1, TopL - EdRows);
          1 : TopL := MaxL(1, MinL(TopL + EdRows, EdN - EdRows + 1));
          2 : TopL := MaxL(1, TopL - 1);
          3 : If TopL + EdRows <= EdN Then Inc(TopL);
        End;
        If CurL < TopL Then CurL := TopL;
        If CurL >= TopL + EdRows Then CurL := TopL + EdRows - 1;
        EdRedrawAll; EdInfo;
      End;
    WM_VSLID :
      Begin
        N := MaxL(0, EdN - EdRows);
        TopL := 1 + (SRW(Bf + 8) * N) Div 1000;
        If CurL < TopL Then CurL := TopL;
        If CurL >= TopL + EdRows Then CurL := TopL + EdRows - 1;
        EdRedrawAll; EdInfo;
      End;
  End;
End;

Procedure PasIde;
Var Rs : TEvRes; M1, M2 : Array[0..4] Of LongInt; I, SvArg, SvSv, Mark : LongInt; SvPs : PPSlot;
Begin
  SvArg := RtArg; SvSv := RtSv; SvPs := PS;
  { l'editeur demande 80 colonnes : moyenne ou haute resolution }
  If ScrW < 640 Then
  Begin
    Mark := AesMemTop;
    MouseShape(0);
    Dummy := FormAlert(1, '[3][Personal Pascal demande la|moyenne ou la haute r'#130'solution|(Options -> Pr'#130'f'#130'rences).][ OK ]');
    AesMemTop := Mark;
    RtArg := SvArg; RtSv := SvSv; PS := SvPs;
    Exit;
  End;
  If Ed = Nil Then
  Begin
    Ed := BigMem(SizeOf(TEdLines));
    EdClear;
    EdFile := '';
    IdeFind := '';
    IdeClip := '';
    EdProgT := 0;
  End;
  For I := 0 To 4 Do Begin M1[I] := 0; M2[I] := 0; End;
  IdeQuit := False;
  IdeLast := '';
  { fichier donne sur la ligne de commande (PASCAL.PRG NOM.PAS) }
  If ShelTail <> '' Then
  Begin
    If EdLoad(Trim(ShelTail)) Then ;
    ShelTail := '';
  End;
  IdeOpenUi;
  While Not IdeQuit And Not Unwinding Do
  Begin
    EvWait(0, MU_MESAG Or MU_KEYBD Or MU_BUTTON, 2, 1, 1, M1, M2, IdeMsg, 0, Rs);
    If Unwinding Then Break;
    If (Rs.Which And MU_MESAG) <> 0 Then IdeMessage(IdeMsg);
    If (Rs.Which And MU_KEYBD) <> 0 Then IdeKey(Rs.Key, Rs.Ks);
    If (Rs.Which And MU_BUTTON) <> 0 Then IdeClick(Rs.Mx, Rs.My, Rs.Clicks);
  End;
  IdeCloseUi;
  RtArg := SvArg; RtSv := SvSv; PS := SvPs;
End;

{ PASCAL.PRG : se reduit (Mshrink, pile dans son BSS) puis demande
  l'environnement a l'hote :
    MOVEA.L 4(SP),A0 ; LEA $500(A0),SP ; Mshrink(A0, $600)
    MOVE.W #400,D0 ; TRAP #6 ; CLR.W -(SP) ; TRAP #1 }
Procedure MakePascalPrg;
Var B : PBytes; I : LongInt;
Const Code : Array[0..69] Of Byte = (
  $60, $1A, 0, 0, 0, 38, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
  $20, $6F, $00, $04, $4F, $E8, $05, $00, $2F, $3C, $00, $00, $06, $00, $2F, $08,
  $42, $67, $3F, $3C, $00, $4A, $4E, $41, $4F, $EF, $00, $0C,
  $30, $3C, $01, $90, $4E, $46, $42, $67, $4E, $41,
  0, 0, 0, 0);
Begin
  If VfsExists('C:\PASCAL.PRG') Then Exit;
  B := BigMem(80);
  For I := 0 To 69 Do B^[I] := Code[I];
  If VfsSave('C:\PASCAL.PRG', B, 70) Then Log('C:\PASCAL.PRG cree');
  BigFree(B, 80);
End;
{ ==================================================================== }
{ Appels de l'hote (instructions Line-F de la ROM)                      }
{ ==================================================================== }

Procedure HostCall(N : LongInt);
Begin
  Case N Of
    H_GEMDOS : GemdosCall;
    H_BIOS : BiosCall;
    H_XBIOS : XbiosCall;
    H_PASLIB : PasService;
    H_VBL : HVbl;
    H_TIMERC : HTimerC;
    H_ACIA : HAcia;
    H_MOUSE : HMouse;
    H_AES : Case R[0] And $FFFF Of
              $73 : VdiCall(R[1]);
              $C8 : AesCall(R[1]);
              $C9 : AesIdle;
            End;
    H_LINEA : HLineA;
    H_RET : EndLvl[RunLevel] := True;
    H_MFPDEF : Begin MfpR[7] := 0; MfpR[8] := 0; MfpUpdateIrq; End;
  Else
    If (N >= H_LAFN) And (N < H_LAFN + 16) Then LineAFn(N - H_LAFN)
    Else If (N >= H_CRASH) And (N < H_CRASH + 64) Then HCrash(N - H_CRASH)
    Else
    Begin
      Log('Appel hote inconnu ' + HexL(N));
      CpuHalt := True;
    End;
  End;
End;


{ ==================================================================== }
{ ATARIST /COMPILE source destination                                   }
{ ==================================================================== }
{ Compile un programme de Personal Pascal hors de la machine, avec le
  meme compilateur et le meme editeur de liens que l'environnement
  integre : le repertoire du source devient le disque C: le temps de la
  compilation. Le type du programme vient de l'extension de la
  destination : .TOS ou .TTP programme TOS, .ACC accessoire, sinon
  programme GEM (.PRG). Les messages vont sur la console (COM1 sous
  OS2-Zero). Rend 0 si la compilation et la liaison ont reussi. }
Function PasCompileHost(Src, Dest : String) : LongInt;
Var Dir, Nm, Ext, Outp, Vo : String; I, T, Len, H : LongInt; Buf : PBytes;
Begin
  PasCompileHost := 1;
  I := Length(Src);
  While (I > 0) And (Src[I] <> '\') And (Src[I] <> '/') Do Dec(I);
  Dir := Copy(Src, 1, I - 1);
  Nm := UpStr(Copy(Src, I + 1, 255));
  If I = 0 Then Dir := '.';
  HostRoot := Dir;
  Ext := UpStr(ExtOf(Dest));
  If (Ext = 'TOS') Or (Ext = 'TTP') Then T := 1
  Else If Ext = 'ACC' Then T := 2
  Else T := 0;
  Outp := PasBuild('C:\' + Nm, T, False);
  For I := 1 To CompLogN Do ComOut(CompLog[I]);
  Vo := ChangeExt('\' + Nm, 'O');
  If HDelete(HostPathOf(Vo)) Then ;
  If Outp = '' Then
  Begin
    ComOut('ATARIST /COMPILE : echec pour ' + Src);
    Exit;
  End;
  { le programme produit (C:\NOM.PRG...) est recopie vers la destination }
  Vo := Copy(Outp, 3, 255);
  If Not HLoad(HostPathOf(Vo), Buf, Len) Then
  Begin
    ComOut('ATARIST /COMPILE : programme introuvable ' + Outp);
    Exit;
  End;
  If UpStr(HostPathOf(Vo)) <> UpStr(Dest) Then
  Begin
    If HDelete(HostPathOf(Vo)) Then ;
    H := HCreate(Dest);
    If H < 0 Then
    Begin
      ComOut('ATARIST /COMPILE : ecriture impossible ' + Dest);
      Exit;
    End;
    If HWrite(H, Buf^[0], Len) <> Len Then
    Begin
      HClose(H);
      ComOut('ATARIST /COMPILE : ecriture incomplete ' + Dest);
      Exit;
    End;
    HClose(H);
  End;
  ComOut('ATARIST /COMPILE : ' + Dest + ' (' + IStr(Len) + ' octets)');
  PasCompileHost := 0;
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Frontal d'OS2-Zero : fenetre de Presentation Manager, plein ecran,    }
{ image, son du YM2149, manette de jeu et clavier                       }
{ ==================================================================== }
{ Deux fils :
  - le fil de l'emulation (EmuThread) fait tout le travail du ST : le
    68000, le materiel, le TOS de l'hote, l'AES, le bureau et Personal
    Pascal. A la fin de chaque trame (FrameHook), il prend les entrees
    deposees par la fenetre (touches, souris, disquettes), lit la
    manette, produit le son de la trame, convertit l'image du ST en
    image de 8 bits (640 x 400) et attend le temps reel (50 Hz en basse
    et moyenne resolution, 71 Hz en haute resolution) ;
  - le fil principal est la fenetre de PM (minuterie de 20 ms : image,
    pointeur, clavier) ou, avec /FS, la boucle du plein ecran.
  L'image : seules les lignes du ST qui ont change depuis la trame
  precedente (comparees a une copie) sont converties, a l'aide de
  tables (4 points par mot de 32 bits) ; le pointeur du GEM est dessine
  par-dessus. La bande de lignes changee est remise a la fenetre
  (DrawPend) : tant qu'elle ne l'a pas affichee, l'image n'est plus
  touchee (pas de dechirure). }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_ACTIVATE = $000D; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_BUTTON2DBLCLK = $0076;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_BORDER = $200;
  FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = LongInt($80000000); WS_TABSTOP = $00020000;
  WC_BUTTON = LongInt($FFFF0003); WC_STATIC = LongInt($FFFF0005); WC_ENTRYFIELD = LongInt($FFFF0006);
  WC_LISTBOX = LongInt($FFFF0007);
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_ENTER = $1E; VK_NEWLINE = $08; VK_ESC = $0F;
  CLR_PALEGRAY = 15; CLR_BLACK = -1;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21;
  { menus }
  idFile = 100; idInsA = 101; idInsB = 102; idEjA = 103; idEjB = 104; idNewDisk = 105; idExit = 106;
  idMach = 200; idReset = 201; idPause = 202; idResM = 203; idRamM = 204; idSpdM = 205;
  idRes0 = 210;                        { 210 a 212 : basse, moyenne, haute }
  idRam0 = 215;                        { 215 a 218 : 512 Ko, 1, 2, 4 Mo }
  idSpd0 = 220;                        { 220 a 222 : normale, 200 %, maximale }
  idOpt = 300; idPad = 301; idSound = 302; idKeyPad = 303;
  idHelpM = 400; idUsage = 401; idKeys = 402; idAbout = 403;
  TimerId = 1;
  PmW = 640; PmH = 400;                { image affichee (le ST double en basse resolution) }
  RingS = 16384;                       { trames de l'anneau du son (44 100 Hz, stereo) }
  RingBytes = RingS * 4;
  OutRate = 44100;
  SpeedTab : Array[0..2] Of LongInt = (100, 200, 0);
  RamTab : Array[0..3] Of LongInt = (512, 1024, 2048, 4096);
  { amplitude des 16 niveaux du YM2149 (logarithmique, environ 3 dB) }
  YmAmp : Array[0..15] Of LongInt = (0, 65, 92, 130, 184, 260, 368, 520, 735, 1040, 1470, 2080, 2940,
    4160, 5880, 8300);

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinShowPointer(HD, Show : LongInt) : LongInt; External 'PMWIN';
Function WinQueryPointerPos(HD, P : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';

Var
  { chaines du fil de la fenetre (NameZ et Z() sont au fil de l'emulation) }
  PNameZ, PNameZ2 : Array[0..511] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  LBuf : Array[0..2047] Of Byte;
  LLen : LongInt;
  { reglages }
  WantRes, WantRam, SpeedSel : LongInt;
  ResForce : Boolean;                  { resolution choisie dans le menu de PM }
  SndOn, PadOn, KeyPadJoy, FsMode : Boolean;
  DiskPath : Array[0..1] Of String;
  StartArg : String;
  { fil de l'emulation }
  EmuTid : LongInt;
  EmuQuit, EmuGone, ResetReq, Paused : Boolean;
  EmuFrames : LongInt;
  ReqOp : Array[0..1] Of LongInt;      { 1 inserer ReqPath, 2 ejecter, 3 disquette vierge ReqPath }
  ReqPath : Array[0..1] Of String;
  DiskSaveT : LongInt;
  { entrees de la fenetre vers l'emulation }
  KeyQ : Array[0..255] Of LongInt;     { bas : caractere ; 8..15 code du ST ; 16 enfoncee ; 17 Ctrl }
  KeyQh, KeyQt : LongInt;
  HostCx, HostCy : LongInt;            { pointeur dans l'image 640 x 400 }
  HostBtn : LongInt;
  BtnQ : Array[0..63] Of LongInt;      { changements des boutons : x, y shl 10, etat shl 20 }
  BtnQh, BtnQt : LongInt;
  HostIn : Boolean;
  KeyDn : Array[0..127] Of Boolean;    { touches du ST enfoncees (codes) }
  JoyKeys : LongInt;                   { manette au pave numerique }
  { image }
  OutBuf : PBytes;                     { 640 x 400, 8 bits, rangees du bas vers le haut }
  Shadow : PBytes;                     { copie de l'ecran du ST (32000 octets) }
  RowForce : Array[0..399] Of Boolean;
  DrawPend : Boolean;                  { bande prete pour l'affichage }
  DrawY1, DrawY2 : LongInt;            { rangees (de haut en bas) a afficher }
  ForceFull : Boolean;
  OutRgb : Array[0..17] Of LongInt;    { couleurs de l'image (00RRGGBB) }
  PalOut : Boolean;                    { couleurs changees depuis le dernier affichage }
  LastRes, LastBase : LongInt;
  LastPal : Array[0..15] Of LongInt;
  PtrX, PtrY, PtrSum : LongInt;
  PtrVis : Boolean;
  PtrFg, PtrBg : LongInt;
  Planar16 : Boolean;                  { plein ecran VGA : 16 couleurs seulement }
  Spr : Array[0..15] Of LongInt;       { 4 bits -> 4 points }
  SprD0, SprD1 : Array[0..15] Of LongInt;   { 4 bits -> 8 points (doubles) }
  RenderT : LongInt;
  { cadence }
  PaceAcc : LongInt;
  PaceReset : Boolean;
  FpsT, FpsN, FpsVal : LongInt;

Function PZ(S : String) : LongInt;
Begin
  PutZ(LongInt(@PNameZ), S);
  PZ := LongInt(@PNameZ);
End;

Function PZ2(S : String) : LongInt;
Begin
  PutZ(LongInt(@PNameZ2), S);
  PZ2 := LongInt(@PNameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function FeBase(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  FeBase := Copy(S, K + 1, 255);
End;

Function FeDir(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  FeDir := Copy(S, 1, K);
End;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 2046 Then
    Begin
      If S[K] = '|' Then LBuf[LLen] := 10 Else LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

{ ------------------------------------------- profil de l'utilisateur }

Function PrfGet(Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, PZ('ATARIST'), PZ2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, PZ('ATARIST'), PZ2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  If S = '' Then PrfInt := Def Else PrfInt := SVal(S, Def);
End;

Procedure SaveSettings;
Begin
  PrfPut('RES', IStr(WantRes));
  PrfPut('RAM', IStr(WantRam));
  PrfPut('SPEED', IStr(SpeedSel));
  PrfPut('SOUND', IStr(Ord(SndOn)));
  PrfPut('PAD', IStr(Ord(PadOn)));
  PrfPut('KEYPAD', IStr(Ord(KeyPadJoy)));
  PrfPut('DISKA', DiskPath[0]);
  PrfPut('DISKB', DiskPath[1]);
End;

Procedure LoadSettings;
Begin
  WantRes := MinL(2, MaxL(0, PrfInt('RES', 0)));
  WantRam := PrfInt('RAM', 1024);
  If (WantRam <> 512) And (WantRam <> 1024) And (WantRam <> 2048) And (WantRam <> 4096) Then WantRam := 1024;
  SpeedSel := MinL(2, MaxL(0, PrfInt('SPEED', 0)));
  SndOn := PrfInt('SOUND', 1) <> 0;
  PadOn := PrfInt('PAD', 1) <> 0;
  KeyPadJoy := PrfInt('KEYPAD', 0) <> 0;
  DiskPath[0] := PrfGet('DISKA');
  DiskPath[1] := PrfGet('DISKB');
End;

{ ==================================================================== }
{ Appels des DLL chargees a l'execution (MDM, GAMEPAD, VBOXGST)          }
{ ==================================================================== }

Function DllCall(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var Rv : LongInt;
Begin
  Rv := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P5
      push eax
      mov eax,P4
      push eax
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov Rv,eax
    end;
  DllCall := Rv;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, PZ(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ ==================================================================== }
{ Son : synthetiseur du YM2149 (3 voies carrees, bruit, enveloppe) et   }
{ flux de MDM.DLL (44 100 Hz, stereo). Les ecritures des registres de  }
{ la trame (PsgLog, avec la ligne video) sont appliquees a la position }
{ correspondante dans la trame : les sons numeriques joues par les      }
{ minuteries du MFP (volume change tres vite) sont ainsi rendus.        }
{ ==================================================================== }

Var
  MdmMod, FnStream, FnFeed, FnStop : LongInt;
  StreamOn : Boolean;
  Fed, SndT0, SndF0 : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;
  YmR : Array[0..15] Of LongInt;
  YmTc, YmOut : Array[0..2] Of LongInt;
  YmNc, YmNoise, YmNOut : LongInt;
  YmEc, YmEStep, YmEAtt : LongInt;
  YmEHold, YmEAlt, YmEHolding : Boolean;
  YmAcc, SampAcc : LongInt;
  DcX, DcY : LongInt;

Procedure MdmLoad;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, PZ('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED');
  FnStop := ProcOf(MdmMod, 'MDMSTOP');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
  End;
End;

Procedure SndStop;
Begin
  If StreamOn And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0, 0);
  StreamOn := False;
End;

Procedure SndPut(V : LongInt);
Var P : LongInt;
Begin
  P := (Fed Mod RingS) * 4;
  PokeL(LongInt(@Ring) + P, (V And $FFFF) Or (V Shl 16));
  Inc(Fed);
End;

Procedure SndStart;
Var K : LongInt;
Begin
  StreamOn := False; Fed := 0;
  If FnStream = 0 Then Exit;
  FillChar(Ring, RingBytes, 0);
  For K := 1 To 2600 Do SndPut(0);
  SndT0 := NowMs; SndF0 := 0;
  If DllCall(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := True;
    Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
  End;
End;

{ position que devrait avoir l'ecriture d'apres l'horloge (0,2 s d'avance) }
Function SndTarget : LongInt;
Var Now : LongInt;
Begin
  Now := NowMs;
  While Now - SndT0 >= 10000 Do
  Begin
    SndT0 := SndT0 + 10000;
    SndF0 := SndF0 + 441000;
  End;
  SndTarget := SndF0 + (Now - SndT0) * 441 Div 10 + 8820;
End;

Procedure YmEnvStart(V : LongInt);
Begin
  If (V And 4) <> 0 Then YmEAtt := 15 Else YmEAtt := 0;
  If (V And 8) = 0 Then
  Begin
    YmEHold := True; YmEAlt := YmEAtt <> 0;
  End
  Else
  Begin
    YmEHold := (V And 1) <> 0; YmEAlt := (V And 2) <> 0;
  End;
  YmEStep := 15; YmEHolding := False; YmEc := 0;
End;

Procedure YmWrite(N, V : LongInt);
Begin
  YmR[N And 15] := V And $FF;
  If (N And 15) = 13 Then YmEnvStart(V);
End;

Procedure YmReset;
Var I : LongInt;
Begin
  For I := 0 To 15 Do YmR[I] := 0;
  YmR[7] := $FF;
  For I := 0 To 2 Do Begin YmTc[I] := 0; YmOut[I] := 0; End;
  YmNc := 0; YmNoise := 1; YmNOut := 0;
  YmEnvStart(0); YmEHolding := True; YmEStep := 0;
  YmAcc := 0; DcX := 0; DcY := 0;
  PsgLogN := 0;
End;

{ un echantillon (44 100 Hz) : 250 000 pas par seconde (horloge / 8) }
Function YmSample : LongInt;
Var K, C, Per, S, V, L : LongInt;
Begin
  YmAcc := YmAcc + 250000;
  K := YmAcc Div OutRate;
  YmAcc := YmAcc Mod OutRate;
  For C := 0 To 2 Do
  Begin
    Per := YmR[C * 2] Or ((YmR[C * 2 + 1] And 15) Shl 8);
    If Per < 4 Then YmOut[C] := 1
    Else
    Begin
      YmTc[C] := YmTc[C] + K;
      While YmTc[C] >= Per Do
      Begin
        YmTc[C] := YmTc[C] - Per;
        YmOut[C] := 1 - YmOut[C];
      End;
    End;
  End;
  Per := (YmR[6] And 31) * 2;
  If Per < 2 Then Per := 2;
  YmNc := YmNc + K;
  While YmNc >= Per Do
  Begin
    YmNc := YmNc - Per;
    V := (YmNoise Xor (YmNoise Shr 3)) And 1;
    YmNoise := (YmNoise Shr 1) Or (V Shl 16);
    YmNOut := YmNoise And 1;
  End;
  If Not YmEHolding Then
  Begin
    Per := (YmR[11] Or (YmR[12] Shl 8)) * 2;
    If Per < 2 Then Per := 2;
    YmEc := YmEc + K;
    While (YmEc >= Per) And Not YmEHolding Do
    Begin
      YmEc := YmEc - Per;
      Dec(YmEStep);
      If YmEStep < 0 Then
      Begin
        If YmEAlt Then YmEAtt := YmEAtt Xor 15;
        If YmEHold Then
        Begin
          YmEHolding := True;
          YmEStep := 0;
        End
        Else YmEStep := 15;
      End;
    End;
  End;
  S := 0;
  For C := 0 To 2 Do
  Begin
    If (((YmR[7] Shr C) And 1) <> 0) Or (YmOut[C] <> 0) Then
      If (((YmR[7] Shr (C + 3)) And 1) <> 0) Or (YmNOut <> 0) Then
      Begin
        V := YmR[8 + C];
        If (V And 16) <> 0 Then L := YmEStep Xor YmEAtt Else L := V And 15;
        S := S + YmAmp[L And 15];
      End;
  End;
  { filtre passe-haut : retire la composante continue }
  DcY := S - DcX + (DcY * 252) Div 256;
  DcX := S;
  If DcY > 32000 Then DcY := 32000;
  If DcY < -32000 Then DcY := -32000;
  YmSample := DcY;
End;

{ son de la trame : N echantillons, ecritures des registres a leur place }
Procedure SoundFrame(FrUs : LongInt; Play : Boolean);
Var N, I, J, Ln, V, T : LongInt;
Begin
  SampAcc := SampAcc + OutRate * (FrUs Div 10);
  N := SampAcc Div 100000;
  SampAcc := SampAcc Mod 100000;
  If N > 4000 Then N := 4000;
  If Not Play Then
  Begin
    For J := 0 To PsgLogN - 1 Do YmWrite((PsgLog[J] Shr 8) And 15, PsgLog[J] And $FF);
    PsgLogN := 0;
    Exit;
  End;
  T := SndTarget;
  If Fed > T + 4410 Then N := 0;
  If Fed < T - 4410 Then
    While Fed < T - 2205 Do SndPut(0);
  J := 0;
  For I := 0 To N - 1 Do
  Begin
    Ln := (I * LinesPerFrame) Div MaxL(1, N);
    While (J < PsgLogN) And ((PsgLog[J] Shr 16) <= Ln) Do
    Begin
      YmWrite((PsgLog[J] Shr 8) And 15, PsgLog[J] And $FF);
      Inc(J);
    End;
    V := YmSample;
    SndPut(V);
  End;
  While J < PsgLogN Do
  Begin
    YmWrite((PsgLog[J] Shr 8) And 15, PsgLog[J] And $FF);
    Inc(J);
  End;
  PsgLogN := 0;
  If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := False;
  If Fed > 400000000 Then
  Begin
    SndStop;
    SndStart;
  End;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL (manette 1 -> port 1 du ST, manette 2 -> }
{ port 0 quand la souris est coupee)                                    }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnPoll : LongInt;
  PadOk : Boolean;
  GpSt : Array[0..15] Of LongInt;

Procedure PadLoad;
Begin
  PadOk := False; GpMod := 0; FnOpen := 0; FnClose := 0; FnPoll := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, PZ('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnPoll := ProcOf(GpMod, 'GpPoll');
  If (FnOpen = 0) Or (FnPoll = 0) Then Exit;
  If DllCall(FnOpen, 0, 0, 0, 0, 0) < 0 Then Exit;
  PadOk := True;
End;

Procedure PadClose;
Begin
  If PadOk And (FnClose <> 0) Then Dummy := DllCall(FnClose, 0, 0, 0, 0, 0);
  PadOk := False;
End;

{ octet du port de manette du ST : 0 haut, 1 bas, 2 gauche, 3 droite,
  7 bouton ; croix, chapeau ou manche gauche ; boutons A, B, X, Y }
Function PadByte(I : LongInt) : LongInt;
Var B, N, Hat : LongInt;
Begin
  PadByte := 0;
  If Not PadOk Or Not PadOn Then Exit;
  FillChar(GpSt, SizeOf(GpSt), 0);
  If (DllCall(FnPoll, I, LongInt(@GpSt), 0, 0, 0) <> 0) Or (GpSt[0] = 0) Then Exit;
  B := GpSt[1];
  N := 0;
  If (B And $800) <> 0 Then N := N Or 1;
  If (B And $1000) <> 0 Then N := N Or 2;
  If (B And $2000) <> 0 Then N := N Or 4;
  If (B And $4000) <> 0 Then N := N Or 8;
  Hat := GpSt[10];
  If (Hat = 0) Or (Hat = 1) Or (Hat = 7) Then N := N Or 1;
  If (Hat >= 3) And (Hat <= 5) Then N := N Or 2;
  If (Hat >= 5) And (Hat <= 7) Then N := N Or 4;
  If (Hat >= 1) And (Hat <= 3) Then N := N Or 8;
  If GpSt[3] > 12000 Then N := N Or 1;
  If GpSt[3] < -12000 Then N := N Or 2;
  If GpSt[2] < -12000 Then N := N Or 4;
  If GpSt[2] > 12000 Then N := N Or 8;
  If (B And $0F) <> 0 Then N := N Or $80;
  If (N And 3) = 3 Then N := N And Not 3;
  If (N And 12) = 12 Then N := N And Not 12;
  PadByte := N;
End;

Procedure PostQuit; Forward;

{ ==================================================================== }
{ Clavier : codes de balayage du PC (jeu 1) -> codes du ST              }
{ ==================================================================== }
{ Les touches sont presque toutes au meme code. Pave numerique (VerrNum
  actif) : codes du pave du ST (67h a 72h) ; touches etendues : fleches,
  Inser, Suppr, Debut (Clr/Home) au meme code, Entree du pave 72h, / du
  pave 65h ; PgPrec et F11 = Help (62h), PgSuiv, Fin et F12 = Undo
  (61h). Alt Gr n'est pas transmis (le caractere de l'hote suffit). }
Function PcToSt(Sc : LongInt; Ext, Num : Boolean) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If Ext Then
  Begin
    Case Sc Of
      $48, $50, $4B, $4D, $47, $52, $53, $1D : R := Sc;
      $1C : R := $72;
      $35 : R := $65;
      $49 : R := $62;
      $51, $4F : R := $61;
    End;
  End
  Else
  Begin
    Case Sc Of
      $57 : R := $62;
      $58 : R := $61;
      $37 : R := $66;
      $47..$53 :
        If Not Num Or (Sc = $4A) Or (Sc = $4E) Then
        Begin
          R := Sc;
          If Sc = $49 Then R := $62
          Else If (Sc = $51) Or (Sc = $4F) Then R := $61;
        End
        Else
          Case Sc Of
            $47 : R := $67; $48 : R := $68; $49 : R := $69;
            $4B : R := $6A; $4C : R := $6B; $4D : R := $6C;
            $4F : R := $6D; $50 : R := $6E; $51 : R := $6F;
            $52 : R := $70; $53 : R := $71;
          End;
    Else
      If (Sc >= 1) And (Sc <= $44) Then R := Sc
      Else If Sc = $56 Then R := $60;
    End;
  End;
  PcToSt := R;
End;

{ touche de l'hote : (code shl 8) or caractere, etat et drapeaux du noyau
  ($10000 etendue, $20000 relachee, $40000/$60000 touche d'etat) }
Procedure HostKey(ScCh, Xt : LongInt);
Var Sc, Ch, St, N : LongInt; Down, Ext : Boolean;
Begin
  Sc := (ScCh Shr 8) And $7F; Ch := ScCh And $FF;
  If Ch = $E0 Then Ch := 0;
  Ext := (Xt And $10000) <> 0;
  Down := ((Xt And $20000) = 0) And ((Xt And $60000) <> $60000);
  { Alt+F4 : fermer la fenetre }
  If Down And Not FsMode And (Sc = $3E) And ((Xt And 8) <> 0) Then
  Begin
    PostQuit;
    Exit;
  End;
  St := PcToSt(Sc, Ext, (Xt And $20) <> 0);
  If St < 0 Then Exit;
  { pave numerique comme manette (port 1) : 8 4 6 2, 0 = bouton }
  If KeyPadJoy Then
  Begin
    N := 0;
    Case St Of
      $68 : N := 1; $6E : N := 2; $6A : N := 4; $6C : N := 8; $70 : N := $80;
    End;
    If N <> 0 Then
    Begin
      If Down Then JoyKeys := JoyKeys Or N Else JoyKeys := JoyKeys And Not N;
      Exit;
    End;
  End;
  If Down And KeyDn[St] And ((Xt And $40000) = 0) Then Exit;      { repetition de l'hote }
  If (Xt And $40000) <> 0 Then
    If KeyDn[St] = Down Then Exit;
  KeyDn[St] := Down;
  If ((KeyQh + 1) And 255) = KeyQt Then Exit;
  N := (St Shl 8) Or (Ch And $FF);
  If Down Then N := N Or $10000;
  If (Xt And 4) <> 0 Then N := N Or $20000;
  KeyQ[KeyQh] := N;
  KeyQh := (KeyQh + 1) And 255;
End;

Procedure BtnPush;
Begin
  If ((BtnQh + 1) And 63) = BtnQt Then Exit;
  BtnQ[BtnQh] := (HostCx And 1023) Or ((HostCy And 1023) Shl 10) Or ((HostBtn And 3) Shl 20);
  BtnQh := (BtnQh + 1) And 63;
End;

Procedure KeysUp;
Var K : LongInt;
Begin
  For K := 0 To 127 Do
    If KeyDn[K] Then
    Begin
      KeyDn[K] := False;
      If ((KeyQh + 1) And 255) <> KeyQt Then
      Begin
        KeyQ[KeyQh] := K Shl 8;
        KeyQh := (KeyQh + 1) And 255;
      End;
    End;
  JoyKeys := 0;
End;

{ ==================================================================== }
{ Image : ecran du ST -> image de 8 bits 640 x 400                       }
{ ==================================================================== }

Procedure RenderInit;
Var N, B3, B2, B1, B0 : LongInt;
Begin
  For N := 0 To 15 Do
  Begin
    B3 := (N Shr 3) And 1; B2 := (N Shr 2) And 1; B1 := (N Shr 1) And 1; B0 := N And 1;
    Spr[N] := B3 Or (B2 Shl 8) Or (B1 Shl 16) Or (B0 Shl 24);
    SprD0[N] := B3 Or (B3 Shl 8) Or (B2 Shl 16) Or (B2 Shl 24);
    SprD1[N] := B1 Or (B1 Shl 8) Or (B0 Shl 16) Or (B0 Shl 24);
  End;
  OutBuf := BigMem(PmW * PmH + 64);
  Shadow := BigMem(32768);
  ForceFull := True;
End;

Function StRgb(V : LongInt) : LongInt;
Begin
  StRgb := ((((V Shr 8) And 7) * 255 Div 7) Shl 16) Or ((((V Shr 4) And 7) * 255 Div 7) Shl 8) Or ((V And 7) * 255 Div 7);
End;

Procedure RenderColors;
Var I, N, L, Lmin, Lmax : LongInt;
Begin
  If DispRes = 2 Then
  Begin
    If (Pal[0] And 1) <> 0 Then Begin OutRgb[0] := $FFFFFF; OutRgb[1] := 0; End
    Else Begin OutRgb[0] := 0; OutRgb[1] := $FFFFFF; End;
    N := 2;
  End
  Else
  Begin
    If DispRes = 1 Then N := 4 Else N := 16;
    For I := 0 To N - 1 Do OutRgb[I] := StRgb(Pal[I]);
  End;
  For I := N To 15 Do OutRgb[I] := 0;
  OutRgb[16] := 0; OutRgb[17] := $FFFFFF;
  If Planar16 Then
  Begin
    { 16 couleurs seulement : pointeur dans la plus sombre et la plus claire }
    Lmin := 9999; Lmax := -1; PtrFg := 0; PtrBg := 0;
    For I := 0 To N - 1 Do
    Begin
      L := ((OutRgb[I] Shr 16) And 255) * 3 + ((OutRgb[I] Shr 8) And 255) * 6 + (OutRgb[I] And 255);
      If L < Lmin Then Begin Lmin := L; PtrFg := I; End;
      If L > Lmax Then Begin Lmax := L; PtrBg := I; End;
    End;
  End
  Else
  Begin
    PtrFg := 16; PtrBg := 17;
  End;
  PalOut := True;
End;

{ une ligne du ST convertie dans les rangees R (et R + 1 si Fy = 2) }
Procedure RenderLine(A, R, Fy : LongInt);
Var G, Q, O, W0, W1, W2, W3, Nb, Sh, L0, L1 : LongInt; P : PLongs;
Begin
  O := ((PmH - 1 - R) * PmW) Div 4;
  P := PLongs(OutBuf);
  If DispRes = 0 Then
  Begin
    For G := 0 To 19 Do
    Begin
      Q := A + G * 8;
      W0 := (LongInt(Ram^[Q]) Shl 8) Or Ram^[Q + 1];
      W1 := (LongInt(Ram^[Q + 2]) Shl 8) Or Ram^[Q + 3];
      W2 := (LongInt(Ram^[Q + 4]) Shl 8) Or Ram^[Q + 5];
      W3 := (LongInt(Ram^[Q + 6]) Shl 8) Or Ram^[Q + 7];
      For Nb := 0 To 3 Do
      Begin
        Sh := 12 - Nb * 4;
        L0 := SprD0[(W0 Shr Sh) And 15] Or (SprD0[(W1 Shr Sh) And 15] Shl 1) Or
              (SprD0[(W2 Shr Sh) And 15] Shl 2) Or (SprD0[(W3 Shr Sh) And 15] Shl 3);
        L1 := SprD1[(W0 Shr Sh) And 15] Or (SprD1[(W1 Shr Sh) And 15] Shl 1) Or
              (SprD1[(W2 Shr Sh) And 15] Shl 2) Or (SprD1[(W3 Shr Sh) And 15] Shl 3);
        P^[O] := L0; P^[O + 1] := L1;
        O := O + 2;
      End;
    End;
  End
  Else If DispRes = 1 Then
  Begin
    For G := 0 To 39 Do
    Begin
      Q := A + G * 4;
      W0 := (LongInt(Ram^[Q]) Shl 8) Or Ram^[Q + 1];
      W1 := (LongInt(Ram^[Q + 2]) Shl 8) Or Ram^[Q + 3];
      For Nb := 0 To 3 Do
      Begin
        Sh := 12 - Nb * 4;
        P^[O] := Spr[(W0 Shr Sh) And 15] Or (Spr[(W1 Shr Sh) And 15] Shl 1);
        Inc(O);
      End;
    End;
  End
  Else
  Begin
    For G := 0 To 79 Do
    Begin
      W0 := Ram^[A + G];
      P^[O] := Spr[W0 Shr 4]; P^[O + 1] := Spr[W0 And 15];
      O := O + 2;
    End;
  End;
  If Fy = 2 Then
  Begin
    O := ((PmH - 1 - R) * PmW) Div 4;
    For G := 0 To 159 Do P^[O - 160 + G] := P^[O + G];
  End;
End;

{ ligne Ln du pointeur (0 a 15) par-dessus la rangee R }
Procedure RenderPtr(Ln, R, Fx : LongInt);
Var B, X, M, D, O, K : LongInt;
Begin
  M := MsForm[Ln]; D := MsForm[16 + Ln];
  O := (PmH - 1 - R) * PmW;
  For B := 0 To 15 Do
  Begin
    X := PtrX + B;
    If (X >= 0) And (X * Fx < PmW) Then
      If ((D Shr (15 - B)) And 1) <> 0 Then
      Begin
        For K := 0 To Fx - 1 Do OutBuf^[O + X * Fx + K] := PtrFg;
      End
      Else If ((M Shr (15 - B)) And 1) <> 0 Then
        For K := 0 To Fx - 1 Do OutBuf^[O + X * Fx + K] := PtrBg;
  End;
End;

Procedure ForceRows(Y, Fy : LongInt);
Var L, R : LongInt;
Begin
  For L := Y To Y + 15 Do
    For R := L * Fy To L * Fy + Fy - 1 Do
      If (R >= 0) And (R < PmH) Then RowForce[R] := True;
End;

Procedure Render;
Var H, Lb, Fx, Fy, L, A, K, R, Nx, Ny, Sum, Y1, Y2 : LongInt; Ch, All, Vis : Boolean; P, S : PLongs;
Begin
  If OutBuf = Nil Then Exit;
  If DispRes = 2 Then Begin H := 400; Lb := 80; Fx := 1; Fy := 1; End
  Else If DispRes = 1 Then Begin H := 200; Lb := 160; Fx := 1; Fy := 2; End
  Else Begin H := 200; Lb := 160; Fx := 2; Fy := 2; End;
  All := ForceFull Or (DispRes <> LastRes) Or (DispBase <> LastBase);
  ForceFull := False;
  For K := 0 To 15 Do
    If Pal[K] <> LastPal[K] Then
    Begin
      LastPal[K] := Pal[K];
      All := True;
    End;
  If All Or (DispRes <> LastRes) Then RenderColors;
  LastRes := DispRes; LastBase := DispBase;
  { pointeur du GEM }
  Vis := MouseVisible;
  Nx := GemMx - MsHotX; Ny := GemMy - MsHotY;
  Sum := 0;
  For K := 0 To 31 Do Sum := Sum * 3 + MsForm[K];
  If (Vis <> PtrVis) Or (Nx <> PtrX) Or (Ny <> PtrY) Or (Sum <> PtrSum) Then
  Begin
    If PtrVis Then ForceRows(PtrY, Fy);
    PtrVis := Vis; PtrX := Nx; PtrY := Ny; PtrSum := Sum;
    If PtrVis Then ForceRows(PtrY, Fy);
  End;
  Y1 := 9999; Y2 := -1;
  For L := 0 To H - 1 Do
  Begin
    A := DispBase + L * Lb;
    If A + Lb > RamSize Then Break;
    P := PLongs(@Ram^[A]);
    S := PLongs(@Shadow^[L * Lb]);
    Ch := All Or RowForce[L * Fy];
    If Not Ch Then
      For K := 0 To (Lb Div 4) - 1 Do
        If P^[K] <> S^[K] Then
        Begin
          Ch := True;
          Break;
        End;
    If Ch Then
    Begin
      For K := 0 To (Lb Div 4) - 1 Do S^[K] := P^[K];
      R := L * Fy;
      RenderLine(A, R, Fy);
      If PtrVis And (L >= PtrY) And (L < PtrY + 16) Then
      Begin
        RenderPtr(L - PtrY, R, Fx);
        If Fy = 2 Then RenderPtr(L - PtrY, R + 1, Fx);
      End;
      RowForce[R] := False;
      If Fy = 2 Then RowForce[R + 1] := False;
      If R < Y1 Then Y1 := R;
      If R + Fy - 1 > Y2 Then Y2 := R + Fy - 1;
    End;
  End;
  If Y2 >= Y1 Then
  Begin
    DrawY1 := Y1; DrawY2 := Y2;
    DrawPend := True;
  End
  Else If PalOut Then
  Begin
    DrawY1 := 0; DrawY2 := PmH - 1;
    DrawPend := True;
  End;
End;

{ ==================================================================== }
{ Fin de chaque trame (fil de l'emulation)                              }
{ ==================================================================== }

Procedure HostInput;
Var V, Sc, Ch, W, H : LongInt;
Begin
  { touches : le caractere de l'hote suit le code (disposition KEYB) }
  While KeyQt <> KeyQh Do
  Begin
    V := KeyQ[KeyQt];
    KeyQt := (KeyQt + 1) And 255;
    Sc := (V Shr 8) And $7F; Ch := V And $FF;
    If (V And $10000) <> 0 Then
    Begin
      If ((V And $20000) <> 0) And (Ch >= 1) And (Ch <= 26) Then Ch := Ch + 96;
      If (Ch >= 32) And (Ch <> 127) Then
      Begin
        If ((HostChH - HostChT) And 63) > 40 Then HostChT := (HostChT + 16) And 63;
        HostChar(Sc, Ch);
      End;
      IkKey(Sc, True);
    End
    Else IkKey(Sc, False);
  End;
  { souris : position voulue dans l'image du ST ; un changement des
    boutons par trame (un double-clic de PM tient dans une trame) }
  If HostIn Then
  Begin
    If DispRes = 2 Then Begin W := 640; H := 400; End
    Else If DispRes = 1 Then Begin W := 640; H := 200; End
    Else Begin W := 320; H := 200; End;
    If BtnQt <> BtnQh Then
    Begin
      V := BtnQ[BtnQt];
      BtnQt := (BtnQt + 1) And 63;
      Sc := V And 1023; Ch := (V Shr 10) And 1023;
      HostMb := (V Shr 20) And 3;
    End
    Else
    Begin
      Sc := HostCx; Ch := HostCy;
      HostMb := HostBtn;
    End;
    HostMx := MaxL(0, MinL(PmW - 1, Sc)) * W Div PmW;
    HostMy := MaxL(0, MinL(PmH - 1, Ch)) * H Div PmH;
    HostMouseValid := True;
    { vecteur de la souris du TOS : le pointeur du GEM est la reference }
    If (IkMouseMode = 0) And (IkQCount = 0) And (SRL(M_KBDV + 16) = RomAdr(RO_MOUSE)) Then
    Begin
      StMx := GemMx; StMy := GemMy;
    End;
    IkMouse;
  End;
  { manettes }
  JoyState[1] := PadByte(0) Or JoyKeys;
  JoyState[0] := PadByte(1);
  IkJoy;
End;

Procedure HostRequests;
Var D : LongInt;
Begin
  For D := 0 To 1 Do
    If ReqOp[D] <> 0 Then
    Begin
      Case ReqOp[D] Of
        1 : Begin
              DiskEject(D);
              If Not DiskLoad(D, ReqPath[D]) Then ComOut('ATARIST : image illisible ' + ReqPath[D]);
            End;
        2 : DiskEject(D);
        3 : Begin
              DiskEject(D);
              DiskFormat(D, 2, '');
              Disk[D].Path := ReqPath[D];
              Disk[D].Dirty := True;
              DiskSave(D);
            End;
      End;
      ReqOp[D] := 0;
    End;
  { disquettes modifiees : enregistrees toutes les 5 secondes }
  Inc(DiskSaveT);
  If DiskSaveT >= 250 Then
  Begin
    DiskSaveT := 0;
    For D := 0 To 1 Do
      If Disk[D].Present And Disk[D].Dirty Then DiskSave(D);
  End;
End;

Procedure FrameHook;
Var FrUs, Spd, Now, Due : LongInt; Play : Boolean;
Begin
  Inc(EmuFrames);
  HostRequests;
  HostInput;
  { /TEST : sans clavier, une touche Retour toutes les 100 trames quand
    le tampon du clavier est vide (programmes qui attendent une touche) }
  If TestMode And ((EmuFrames Mod 100) = 50) And (SRW(M_IOREC + 6) = SRW(M_IOREC + 8)) Then
    KbdPut($1C000D);
  FrUs := LinesPerFrame * CycPerLine Div 8;
  Spd := SpeedTab[SpeedSel];
  { son : seulement a la vitesse normale }
  Play := SndOn And (Spd = 100) And Not Paused And Not TestMode;
  If Play And Not StreamOn And (FnStream <> 0) Then SndStart;
  If Not Play And StreamOn Then SndStop;
  SoundFrame(FrUs, StreamOn);
  { image }
  Now := NowMs;
  If Not DrawPend And ((Spd <> 0) Or (Now - RenderT >= 20)) Then
  Begin
    RenderT := Now;
    Render;
  End;
  { pause }
  While Paused And Not AbortAll And Not EmuQuit Do
  Begin
    SleepMs(20);
    PaceReset := True;
  End;
  { temps reel }
  If (Spd = 0) Or TestMode Then Exit;
  Now := NowMs;
  If PaceReset Then
  Begin
    PaceReset := False;
    PaceT0 := Now; PaceAcc := 0;
  End;
  PaceAcc := PaceAcc + FrUs * 100 Div Spd;
  Due := PaceT0 + PaceAcc Div 1000;
  If Now - Due > 250 Then
  Begin
    PaceT0 := Now; PaceAcc := 0;
  End
  Else If Due > Now Then SleepMs(Due - Now);
  If PaceAcc > 100000000 Then
  Begin
    PaceT0 := PaceT0 + PaceAcc Div 1000;
    PaceAcc := PaceAcc Mod 1000;
  End;
End;

Function EmuThread(Arg0 : LongInt) : LongInt;
Var D : LongInt;
Begin
  Dummy := KTaskCtl(37, 1, 0, 0);
  While Not EmuQuit Do
  Begin
    CfgRes := WantRes; CfgRamKb := WantRam;
    MachineBoot;
    ResetReq := False;
    PaceReset := True; ForceFull := True;
    YmReset;
    KeyQt := KeyQh;
    For D := 0 To 1 Do
      If Not Disk[D].Present And (DiskPath[D] <> '') Then
        If Not DiskLoad(D, DiskPath[D]) Then DiskPath[D] := '';
    DeskInit;
    If ResForce Then
    Begin
      ResForce := False;
      If ShiftRes <> WantRes Then ApplyRes(WantRes);
      DeskRes := WantRes;
      AesGeometry;
    End;
    If Not AbortAll Then DeskMain;
    If DkQuit And Not AbortAll Then EmuQuit := True;
    If Not ResetReq And Not EmuQuit Then SleepMs(200);
  End;
  For D := 0 To 1 Do DiskSave(D);
  SndStop;
  EmuGone := True;
  If DkQuit Then PostQuit;
  EmuThread := 0;
End;

Procedure EmuStart;
Begin
  EmuQuit := False; EmuGone := False; ResetReq := False; Paused := False;
  EmuTid := 0;
  If DosCreateThread(LongInt(@EmuTid), LongInt(@EmuThread), 0, 0, 4 * 1048576) <> 0 Then
  Begin
    EmuTid := 0;
    EmuGone := True;
  End;
End;

Procedure EmuStop;
Var T : LongInt;
Begin
  EmuQuit := True;
  AbortAll := True;
  Paused := False;
  T := NowMs;
  While (EmuTid <> 0) And Not EmuGone And (NowMs - T < 5000) Do Dummy := DosSleep(10);
End;

Procedure MachineReset;
Begin
  ResetReq := True;
  Paused := False;
  AbortAll := True;
End;

{ ==================================================================== }
{ Fenetre de Presentation Manager                                       }
{ ==================================================================== }

Var
  Hab, Hmq, Frame, Client, MenuHw : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DeskCx, DeskCy : LongInt;
  MenuOn, Active, PtrHidden, Captured : Boolean;
  InDlg : LongInt;
  MonOn, MonBusy : Boolean;
  MonPk : Array[0..3] Of LongInt;
  TitleT : LongInt;
  TitleS : String;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgW, DlgH, DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..299] Of String[40];
  FindBuf : Array[0..2047] Of Byte;

Procedure PostQuit;
Begin
  If FsMode Then Exit;
  If Client <> 0 Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(InDlg);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, PZ(T), PZ2('Atari ST'), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), PZ2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function PmFileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  PmFileExists := False;
  If DosOpen(PZ(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  PmFileExists := True;
End;

Function PmDirExists(D : String) : Boolean;
Var H, N, A : LongInt;
Begin
  PmDirExists := False;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    PmDirExists := True;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(PZ(D), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := PeekB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    PmDirExists := (A And $10) <> 0;
  End;
End;

{ ------------------------------------------- menus }

Procedure MnB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
  MnB(V And 255); MnB((V Shr 8) And 255);
End;

Function PmMnOpen : LongInt;
Begin
  PmMnOpen := MenuLen;
  MnW(0); MnW(0); MnW(0);
End;

Procedure PmMnClose(H, Count : LongInt);
Begin
  PokeW(LongInt(@MenuT) + H, MenuLen - H);
  PokeW(LongInt(@MenuT) + H + 4, Count);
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

Procedure PmBuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := PmMnOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idInsA, 'Ins'#130'rer une disquette dans ~A:...');
  MnItem(MIS_TEXT, 0, idInsB, 'Ins'#130'rer une disquette dans ~B:...');
  MnItem(MIS_TEXT, 0, idEjA, #144'~jecter la disquette A:');
  MnItem(MIS_TEXT, 0, idEjB, #144'je~cter la disquette B:');
  MnItem(MIS_TEXT, 0, idNewDisk, '~Nouvelle disquette vierge dans A:...');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'Alt+F4');
  PmMnClose(H1, 7);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idMach, '~Machine');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idReset, '~R'#130'initialiser');
  MnItem(MIS_TEXT, 0, idPause, '~Pause');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idResM, 'R'#130'~solution');
  H2 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idRes0, '~Basse (320 x 200, 16 couleurs)');
  MnItem(MIS_TEXT, 0, idRes0 + 1, '~Moyenne (640 x 200, 4 couleurs)');
  MnItem(MIS_TEXT, 0, idRes0 + 2, '~Haute (640 x 400, monochrome)');
  PmMnClose(H2, 3);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idRamM, 'M'#130'~moire');
  H2 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idRam0, '~512 Ko');
  MnItem(MIS_TEXT, 0, idRam0 + 1, '~1 Mo');
  MnItem(MIS_TEXT, 0, idRam0 + 2, '~2 Mo');
  MnItem(MIS_TEXT, 0, idRam0 + 3, '~4 Mo');
  PmMnClose(H2, 4);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpdM, '~Vitesse');
  H2 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idSpd0, '~Normale (8 MHz)');
  MnItem(MIS_TEXT, 0, idSpd0 + 1, '~Double (200 %)');
  MnItem(MIS_TEXT, 0, idSpd0 + 2, '~Maximale');
  PmMnClose(H2, 3);
  PmMnClose(H1, 6);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idPad, '~Manette de jeu (port 1)');
  MnItem(MIS_TEXT, 0, idKeyPad, '~Pav'#130' num'#130'rique comme manette');
  MnItem(MIS_TEXT, 0, idSound, '~Son');
  PmMnClose(H1, 3);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := PmMnOpen;
  MnItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  MnItem(MIS_TEXT, 0, idKeys, '~Clavier et manette');
  MnItem(MIS_SEPARATOR, 0, 0, '');
  MnItem(MIS_TEXT, 0, idAbout, '~A propos de l'''#130'mulateur Atari ST...');
  PmMnClose(H1, 4);
  PmMnClose(H0, 4);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure InitMenu;
Var K : LongInt;
Begin
  For K := 0 To 2 Do MenuAttr(idRes0 + K, MIA_CHECKED, K = ShiftRes);
  For K := 0 To 3 Do MenuAttr(idRam0 + K, MIA_CHECKED, RamTab[K] = WantRam);
  For K := 0 To 2 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedSel);
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idPad, MIA_CHECKED, PadOn);
  MenuAttr(idPad, MIA_DISABLED, Not PadOk);
  MenuAttr(idKeyPad, MIA_CHECKED, KeyPadJoy);
  MenuAttr(idSound, MIA_CHECKED, SndOn);
  MenuAttr(idSound, MIA_DISABLED, FnStream = 0);
  MenuAttr(idEjA, MIA_DISABLED, DiskPath[0] = '');
  MenuAttr(idEjB, MIA_DISABLED, DiskPath[1] = '');
End;

{ ------------------------------------------- boites de dialogue }

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('ATSTDLG'), PZ2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (DeskCx - W) Div 2);
  Y := MaxL(0, (DeskCy - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
  Dec(InDlg);
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DCtl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Function DLabel(S : String; X, Y, W, H, Id : LongInt) : LongInt;
Var C, Gc : LongInt;
Begin
  C := DCtl(WC_STATIC, PZ(S), SS_TEXT Or DT_VCENTER, X, Y, W, H, Id);
  Gc := CLR_PALEGRAY;
  Dummy := WinSetPresParam(C, 4, 4, LongInt(@Gc));
  DLabel := C;
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function FdMatch1(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch1 := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch1 := J > Length(M);
End;

Function FdMatch(N, M : String) : Boolean;
Var K : LongInt; P : String;
Begin
  FdMatch := False;
  N := UpStr(N); M := UpStr(M) + ';';
  P := '';
  For K := 1 To Length(M) Do
    If M[K] = ';' Then
    Begin
      If (P <> '') And FdMatch1(N, P) Then
      Begin
        FdMatch := True;
        Exit;
      End;
      P := '';
    End
    Else P := P + M[K];
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 299 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, PZ(S));
End;

Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(PZ(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := PeekB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To PeekB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(PeekB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') And (Length(S) <= 38) Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FdMatch(S, FdMask) Then FdAdd(S);
        End;
        Dec(N);
        K := PeekB(LongInt(@FindBuf) + Off) Or (PeekB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, PZ(FdDir + FdMask));
End;

Procedure FdEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FdDir) - 1;
    While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(FdDir, 1, K);
  End
  Else FdDir := FdDir + D + '\';
  FdFill;
End;

Function FdChoose(S : String) : Boolean;
Begin
  FdChoose := False;
  S := Trim(S);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  If PmDirExists(S) Then
  Begin
    FdDir := S + '\'; FdFill;
    Exit;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileDialog(Title, Mask, Btn : String; Var Name : String) : Boolean;
Var W, H : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen(Title, W, H) Then Exit;
  Dummy := DLabel('Nom du fichier :', 10, H - 28, W - 20, 20, 10);
  DlgEf := DCtl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  Dummy := DLabel('R'#130'pertoire :', 10, H - 78, 100, 20, 11);
  DlgDl := DLabel('', 110, H - 78, W - 120, 20, 12);
  DlgLb := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := DCtl(WC_BUTTON, PZ(Btn), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := DCtl(WC_BUTTON, PZ('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := FeDir(Name);
  If FdDir = '' Then FdDir := 'C:\ATARIST\';
  S := FeBase(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, PZ(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  DlgClose;
End;

Procedure FileControl(Mp1 : LongInt);
Var I : LongInt;
Begin
  If Lo16(Mp1) <> ID_LIST Then Exit;
  I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= FdN) Then Exit;
  If Hi16(Mp1) = LN_ENTER Then
  Begin
    If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
  End
  Else If Hi16(Mp1) = LN_SELECT Then
    If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, PZ(FdItem[I]));
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL : FileControl(Mp1);
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------- clavier : moniteur KBD$ }

Procedure MonPoll;
Var N : LongInt;
Begin
  N := 0;
  While (N < 64) And (KMonIo(0, 1, LongInt(@MonPk)) = 1) Do
  Begin
    Inc(N);
    HostKey(MonPk[0], MonPk[1]);
  End;
End;

Procedure MonSet(On : Boolean);
Begin
  If On = MonOn Then Exit;
  If On Then
  Begin
    If MonBusy Then Exit;
    If KMonIo(0, 0, 1) <> 0 Then
    Begin
      MonBusy := True;
      Exit;
    End;
    MonOn := True;
  End
  Else
  Begin
    MonPoll;
    Dummy := KMonIo(0, 0, 0);
    MonOn := False;
    KeysUp;
  End;
End;

{ ------------------------------------------- commandes }

Procedure ChooseDisk(D : LongInt);
Var N : String;
Begin
  N := DiskPath[D];
  If N = '' Then N := 'C:\ATARIST\';
  If Not FileDialog('Ins'#130'rer une disquette dans ' + Chr(65 + D) + ':', '*.ST;*.MSA', 'Ins'#130'rer', N) Then Exit;
  If Not PmFileExists(N) Then
  Begin
    Dummy := MsgBox('Fichier introuvable :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  DiskPath[D] := N;
  ReqPath[D] := N;
  ReqOp[D] := 1;
End;

Procedure NewDisk;
Var N : String;
Begin
  N := 'C:\ATARIST\VIERGE.ST';
  If Not FileDialog('Nouvelle disquette vierge (720 Ko)', '*.ST', 'Cr'#130'er', N) Then Exit;
  If UpStr(ExtOf(N)) = '' Then N := N + '.ST';
  If PmFileExists(N) Then
    If MsgBox('Le fichier ' + N + ' existe d'#130'j'#133'.|Le remplacer par une disquette vierge ?',
              MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  DiskPath[0] := N;
  ReqPath[0] := N;
  ReqOp[0] := 3;
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('Le bureau GEM s''ouvre au d'#130'marrage : le disque C: est le r'#130'pertoire C:\ATARIST ');
  LAdd('d''OS2-Zero, A: et B: sont des images de disquette (.ST ou .MSA) choisies par le menu Fichier.||');
  LAdd('Double-cliquez sur un programme (.PRG, .TOS, .TTP, .APP) pour le lancer. PASCAL.PRG ouvre ');
  LAdd('l''environnement de Personal Pascal (Fichier, Edition, Compiler...).||');
  LAdd('Les accessoires (.ACC) de C:\ sont charg'#130's au d'#130'marrage : menu Bureau du GEM.||');
  LAdd('Machine -> R'#130'solution et M'#130'moire r'#130'initialisent le ST. ');
  LAdd('ATARIST /FS : plein '#130'cran (Ctrl+Echap revient au bureau d''OS2-Zero).');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure HelpKeys;
Begin
  LClr;
  LAdd('Le clavier du ST suit la disposition du clavier d''OS2-Zero (KEYB).||');
  LAdd('F11 ou Page pr'#130'c'#130'dente : Help|F12, Page suivante ou Fin : Undo|');
  LAdd('D'#130'but : Clr/Home|Pav'#130' num'#130'rique : pav'#130' du ST (VerrNum actif)||');
  LAdd('Manette de jeu (GAMEPAD.DLL) : port 1 du ST ; croix, chapeau ou manche gauche, ');
  LAdd('boutons A, B, X ou Y = bouton de tir. La seconde manette va au port 0 quand un jeu coupe la souris.||');
  LAdd('Options -> Pav'#130' num'#130'rique comme manette : 8, 4, 6, 2 et 0 (tir).||');
  LAdd('Alt+F4 ferme l'''#130'mulateur.');
  Dummy := LMsgBox('Clavier et manette', MB_OK Or MB_INFORMATION);
End;

Procedure AboutBox;
Begin
  LClr;
  LAdd('Atari ST pour OS2-Zero||');
  LAdd('Processeur 68000, Shifter, MFP 68901, clavier IKBD, YM2149, disquettes .ST et .MSA.||');
  LAdd('Le TOS (GEMDOS, BIOS, XBIOS, Line-A), le GEM (AES, VDI) et le bureau sont r'#130#130'crits ');
  LAdd('en Pascal : aucune ROM d''origine n''est utilis'#130'e.||');
  LAdd('Personal Pascal int'#130'gr'#130' (C:\PASCAL.PRG), d''apr'#138's OSSPAS de DEV-COOLS.||');
  LAdd('Son : ');
  If FnStream <> 0 Then LAdd('MDM.DLL') Else LAdd('aucun (MDM.DLL absente)');
  LAdd(' ; manette : ');
  If PadOk Then LAdd('GAMEPAD.DLL') Else LAdd('aucune');
  LAdd('|Gladir.com - OS2-Zero');
  Dummy := LMsgBox('A propos', MB_OK Or MB_INFORMATION);
End;

Procedure PmCommand(Id : LongInt);
Var K : LongInt;
Begin
  Case Id Of
    idInsA : ChooseDisk(0);
    idInsB : ChooseDisk(1);
    idEjA : Begin DiskPath[0] := ''; ReqOp[0] := 2; End;
    idEjB : Begin DiskPath[1] := ''; ReqOp[1] := 2; End;
    idNewDisk : NewDisk;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idReset : MachineReset;
    idPause : Paused := Not Paused;
    idPad : PadOn := Not PadOn;
    idKeyPad : KeyPadJoy := Not KeyPadJoy;
    idSound : SndOn := Not SndOn;
    idUsage : HelpUsage;
    idKeys : HelpKeys;
    idAbout : AboutBox;
  Else
    If (Id >= idRes0) And (Id <= idRes0 + 2) Then
    Begin
      WantRes := Id - idRes0;
      ResForce := True;
      MachineReset;
    End
    Else If (Id >= idRam0) And (Id <= idRam0 + 3) Then
    Begin
      K := RamTab[Id - idRam0];
      If K <> WantRam Then
        If MsgBox('Changer la m'#130'moire r'#130'initialise le ST.|Continuer ?', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
        Begin
          WantRam := K;
          MachineReset;
        End;
    End
    Else If (Id >= idSpd0) And (Id <= idSpd0 + 2) Then
    Begin
      SpeedSel := Id - idSpd0;
      PaceReset := True;
    End;
  End;
  SaveSettings;
End;

{ ------------------------------------------- affichage }

Procedure BmiSet;
Var I, A, C : LongInt;
Begin
  PokeL(LongInt(@Bmi), 16);
  PokeL(LongInt(@Bmi) + 4, PmW);
  PokeL(LongInt(@Bmi) + 8, PmH);
  PokeW(LongInt(@Bmi) + 12, 1);
  PokeW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 255 Do
  Begin
    If I < 18 Then C := OutRgb[I] Else C := 0;
    A := LongInt(@Bmi) + 16 + I * 4;
    PokeB(A, C And 255); PokeB(A + 1, (C Shr 8) And 255); PokeB(A + 2, (C Shr 16) And 255); PokeB(A + 3, 0);
  End;
End;

Procedure Blit(Hps, R1, R2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If OutBuf = Nil Then Exit;
  P[0] := 0; P[1] := PmH - 1 - R2; P[2] := PmW; P[3] := PmH - R1;
  P[4] := 0; P[5] := PmH - 1 - R2; P[6] := PmW; P[7] := PmH - R1;
  Dummy := GpiDrawBits(Hps, LongInt(OutBuf), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure SetTitle;
Var S : String;
Begin
  S := 'Atari ST';
  If Paused Then S := S + ' (pause)'
  Else If SpeedSel <> 0 Then S := S + ' - ' + IStr(FpsVal) + ' im/s';
  If S <> TitleS Then
  Begin
    TitleS := S;
    Dummy := WinSetWindowText(Frame, PZ(S));
  End;
End;

Procedure Tick;
Var Hps, Now : LongInt; Pt : Array[0..1] Of LongInt; Inside : Boolean;
Begin
  Active := WinQueryActiveWindow(HWND_DESKTOP) = Frame;
  { clavier : moniteur quand la fenetre est active (codes enfonces et relaches) }
  MonSet(Active And Not MenuOn And (InDlg = 0) And Not EmuGone);
  If MonOn Then MonPoll;
  { pointeur : celui de PM est cache au-dessus de l'image du ST }
  Pt[0] := 0; Pt[1] := 0;
  Dummy := WinQueryPointerPos(HWND_DESKTOP, LongInt(@Pt));
  Dummy := WinMapWindowPoints(HWND_DESKTOP, Client, LongInt(@Pt), 1);
  Inside := (Pt[0] >= 0) And (Pt[0] < PmW) And (Pt[1] >= 0) And (Pt[1] < PmH);
  If Inside Or Captured Then
  Begin
    HostCx := MaxL(0, MinL(PmW - 1, Pt[0]));
    HostCy := PmH - 1 - MaxL(0, MinL(PmH - 1, Pt[1]));
    HostIn := Active Or Captured;
  End;
  Inside := Inside And Active And Not MenuOn And (InDlg = 0);
  If Inside <> PtrHidden Then
  Begin
    PtrHidden := Inside;
    Dummy := WinShowPointer(HWND_DESKTOP, Ord(Not Inside));
  End;
  { image }
  If DrawPend Then
  Begin
    Hps := WinGetPS(Client);
    If PalOut Then
    Begin
      PalOut := False;
      BmiSet;
    End;
    Blit(Hps, DrawY1, DrawY2);
    Dummy := WinReleasePS(Hps);
    DrawPend := False;
  End;
  Now := NowMs;
  If Now - FpsT >= 1000 Then
  Begin
    FpsVal := ((EmuFrames - FpsN) * 1000 + (Now - FpsT) Div 2) Div (Now - FpsT);
    FpsN := EmuFrames; FpsT := Now;
    SetTitle;
  End;
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  BmiSet;
  Blit(Hps, 0, PmH - 1);
  Dummy := WinEndPaint(Hps);
  ForceFull := True;
End;

Procedure PmShutdown;
Var Swp : Array[0..8] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, TimerId);
  MonSet(False);
  If PtrHidden Then Dummy := WinShowPointer(HWND_DESKTOP, 1);
  PtrHidden := False;
  EmuStop;
  SndStop;
  PadClose;
  FillChar(Swp, SizeOf(Swp), 0);
  If WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0 Then
    PrfPut('POS', IStr(Swp[4]) + ' ' + IStr(Swp[3]));
  SaveSettings;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Sc, Ch, Xt : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : ClientProc := 1;
    WM_TIMER : If Lo16(Mp1) = TimerId Then Tick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, WM_BUTTON2DBLCLK :
      Begin
        MenuOn := False;
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        HostCx := MaxL(0, MinL(PmW - 1, Sx16(Mp1 And $FFFF)));
        HostCy := PmH - 1 - MaxL(0, MinL(PmH - 1, Sx16(Mp1 Shr 16)));
        HostIn := True;
        If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then HostBtn := HostBtn Or 1
        Else HostBtn := HostBtn Or 2;
        BtnPush;
        If Not Captured Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, H);
          Captured := True;
        End;
        ClientProc := 1;
      End;
    WM_BUTTON1UP, WM_BUTTON2UP :
      Begin
        If Msg = WM_BUTTON1UP Then HostBtn := HostBtn And Not 1 Else HostBtn := HostBtn And Not 2;
        HostCx := MaxL(0, MinL(PmW - 1, Sx16(Mp1 And $FFFF)));
        HostCy := PmH - 1 - MaxL(0, MinL(PmH - 1, Sx16(Mp1 Shr 16)));
        BtnPush;
        If (HostBtn = 0) And Captured Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          Captured := False;
        End;
        ClientProc := 1;
      End;
    WM_MOUSEMOVE : ClientProc := 1;
    WM_CHAR :
      Begin
        { sans le moniteur du clavier (deja pris) : touches de PM }
        Fl := Lo16(Mp1);
        If MonOn Then
        Begin
          ClientProc := 1;
          Exit;
        End;
        If ((Fl And KC_ALT) <> 0) And ((Fl And KC_KEYUP) = 0) Then
        Begin
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        Sc := (Mp1 Shr 24) And 255; Ch := Lo16(Mp2) And 255;
        If (Fl And KC_CHAR) = 0 Then Ch := 0;
        Xt := 0;
        If (Fl And KC_VIRTUALKEY) <> 0 Then
          If (Sc = $48) Or (Sc = $50) Or (Sc = $4B) Or (Sc = $4D) Or (Sc = $47) Or (Sc = $49) Or
             (Sc = $4F) Or (Sc = $51) Or (Sc = $52) Or (Sc = $53) Then Xt := $10000;
        If (Fl And KC_CTRL) <> 0 Then Xt := Xt Or 4;
        If Sc <> 0 Then
        Begin
          If (Fl And KC_KEYUP) <> 0 Then HostKey((Sc Shl 8) Or Ch, Xt Or $20000)
          Else
          Begin
            HostKey((Sc Shl 8) Or Ch, Xt);
            If (Fl And KC_SCANCODE) = 0 Then HostKey((Sc Shl 8) Or Ch, Xt Or $20000);
          End;
        End;
        ClientProc := 1;
      End;
    WM_INITMENU :
      Begin
        MenuOn := True;
        MonSet(False);
        InitMenu;
      End;
    WM_MENUEND : MenuOn := False;
    WM_COMMAND : PmCommand(Lo16(Mp1));
    WM_CLOSE :
      Begin
        PmShutdown;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure PmMain;
Var Fl, X, Y, W, H, P : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; Client := 0; DlgFr := 0; MenuHw := 0;
  MenuOn := False; InDlg := 0; MonOn := False; MonBusy := False; PtrHidden := False; Captured := False;
  TitleS := '';
  Dummy := WinRegisterClass(Hab, PZ('ATARIST'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, PZ('ATSTDLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_BORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('ATARIST'), PZ2('Atari ST'), 0, 0, 0, LongInt(@Client));
  PmBuildMenu;
  DeskCx := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); DeskCy := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := PmW; Rc[3] := PmH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := (DeskCx - W) Div 2; Y := (DeskCy - H) Div 2;
  If W <= DeskCx Then X := MaxL(0, X);
  If H <= DeskCy Then Y := MaxL(0, Y);
  S := PrfGet('POS') + ' ';
  P := Pos(' ', S);
  If (P > 1) And (W < DeskCx) Then
  Begin
    X := SVal(Copy(S, 1, P - 1), X);
    Delete(S, 1, P);
    P := Pos(' ', S);
    If P > 1 Then Y := SVal(Copy(S, 1, P - 1), Y);
    If (X < 0) Or (X + W > DeskCx) Then X := MaxL(0, (DeskCx - W) Div 2);
    If (Y < 0) Or (Y + H > DeskCy) Then Y := MaxL(0, (DeskCy - H) Div 2);
  End;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  FpsT := NowMs; FpsN := 0;
  EmuStart;
  If EmuTid = 0 Then Dummy := MsgBox('Impossible de cr'#130'er le fil de l'''#130'mulation.', MB_OK Or MB_ERROR);
  Dummy := WinStartTimer(Hab, Client, TimerId, 20);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
End;

{ ==================================================================== }
{ Plein ecran : ATARIST /FS dans sa propre session (comme WIN-OS/2 /FS) }
{ ==================================================================== }
{ VESA 640 x 480 en 256 couleurs a memoire lineaire (KrnVideo 2 et 3),
  sinon VGA 12h (16 couleurs en quatre plans, ecrits par mots de 32 bits
  compares a une copie). L'image du ST (640 x 400) est centree (40
  lignes noires en haut et en bas). Clavier par KrnKbdRead (mode 3 :
  touches relachees et touches d'etat), souris par KrnMouRead (ou la
  souris absolue de VirtualBox / VMware). Ctrl+Echap (noyau) revient au
  bureau d'OS2-Zero ; Quitter dans le bureau GEM ferme la session. }

Type
  TFsShad = Array[0..3, 0..9599] Of LongInt;

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsMask : LongInt;
  FsNoVbe, FsShadOk : Boolean;
  FsTab : Array[0..255] Of LongInt;
  FsShad : ^TFsShad;
  FsPl : Array[0..3, 0..19] Of LongInt;
  FsAbFn : LongInt;
  FsAbPk : Array[0..7] Of LongInt;
  FsAbName : Array[0..15] Of Byte;

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Procedure FsFindVbe;
Var I, N : LongInt; E : Array[0..12] Of LongInt;
Begin
  FsVbe := 0; FsVbeLfb := 0; FsPitch := 0;
  If FsNoVbe Then Exit;
  If KVideo(0, 0, 0) = 0 Then Exit;
  N := KVideo(1, 0, 0);
  For I := 0 To N - 1 Do
    If (FsVbe = 0) And (KVideo(2, I, LongInt(@E)) <> 0) Then
      If (E[1] = 640) And (E[2] = 480) And (E[3] = 8) And (E[5] <> 0) And (E[4] >= 640) Then
      Begin
        FsVbe := E[0]; FsPitch := E[4]; FsVbeLfb := E[5];
      End;
End;

Procedure FsInitTab;
Var C : LongInt;
Begin
  For C := 0 To 255 Do
  Begin
    FsTab[C] := 0;
    If (C And 1) <> 0 Then FsTab[C] := FsTab[C] Or $00000001;
    If (C And 2) <> 0 Then FsTab[C] := FsTab[C] Or $00000100;
    If (C And 4) <> 0 Then FsTab[C] := FsTab[C] Or $00010000;
    If (C And 8) <> 0 Then FsTab[C] := FsTab[C] Or $01000000;
  End;
End;

{ couleurs de l'image dans le DAC (VESA : entrees 0 a 17 ; VGA : les 16
  entrees choisies par le controleur d'attributs) }
Procedure FsPalette;
Const AttrMap : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var I, N : LongInt;
Begin
  If FsLfb <> 0 Then N := 18 Else N := 16;
  For I := 0 To N - 1 Do
  Begin
    If FsLfb <> 0 Then OutB($3C8, I) Else OutB($3C8, AttrMap[I]);
    OutB($3C9, ((OutRgb[I] Shr 16) And $FF) Shr 2);
    OutB($3C9, ((OutRgb[I] Shr 8) And $FF) Shr 2);
    OutB($3C9, (OutRgb[I] And $FF) Shr 2);
  End;
End;

Procedure FsSetMode;
Var I : LongInt;
Begin
  FsShadOk := False; FsMask := -1;
  If FsShad = Nil Then FsShad := BigMem(SizeOf(TFsShad));
  If (FsVbe <> 0) And (KVideo(3, FsVbe, 0) = 0) Then
  Begin
    FsLfb := FsVbeLfb;
    Planar16 := False;
    For I := 0 To 479 Do FillChar(Pointer(FsLfb + I * FsPitch)^, 640, 0);
  End
  Else
  Begin
    FsLfb := 0;
    Planar16 := True;
    Dummy := KVideo(4, $12, 0);
  End;
  ForceFull := True;
  RenderColors;
  FsPalette;
End;

{ rangees R1 a R2 de l'image (de haut en bas) vers l'ecran, ligne 40 + R }
Procedure FsFlush(R1, R2 : LongInt);
Var R, Y, A, S, X, D, G, K, P, Acc, W : LongInt; Dif : Boolean;
Begin
  If FsLfb <> 0 Then
  Begin
    For R := R1 To R2 Do
    Begin
      A := FsLfb + (40 + R) * FsPitch;
      S := LongInt(OutBuf) + (PmH - 1 - R) * PmW;
      Move(Pointer(S)^, Pointer(A)^, PmW);
    End;
    Exit;
  End;
  OutB($3CE, 5); OutB($3CF, 0);
  OutB($3CE, 1); OutB($3CF, 0);
  OutB($3CE, 3); OutB($3CF, 0);
  OutB($3CE, 8); OutB($3CF, $FF);
  For R := R1 To R2 Do
  Begin
    Y := 40 + R;
    S := (PmH - 1 - R) * PmW;
    For D := 0 To 19 Do
    Begin
      For P := 0 To 3 Do FsPl[P, D] := 0;
      For G := 0 To 3 Do
      Begin
        Acc := 0;
        X := S + D * 32 + G * 8;
        For K := 0 To 7 Do Acc := (Acc Shl 1) Or FsTab[OutBuf^[X + K]];
        For P := 0 To 3 Do
          FsPl[P, D] := FsPl[P, D] Or (((Acc Shr (P * 8)) And $FF) Shl (G * 8));
      End;
    End;
    A := $A0000 + Y * 80;
    W := Y * 20;
    For P := 0 To 3 Do
      For D := 0 To 19 Do
      Begin
        If (FsShad = Nil) Or Not FsShadOk Then Dif := True Else Dif := FsShad^[P, W + D] <> FsPl[P, D];
        If Dif Then
        Begin
          If FsMask <> P Then
          Begin
            OutB($3C4, 2); OutB($3C5, 1 Shl P);
            FsMask := P;
          End;
          PokeL(A + D * 4, FsPl[P, D]);
          If FsShad <> Nil Then FsShad^[P, W + D] := FsPl[P, D];
        End;
      End;
  End;
  If (R1 = 0) And (R2 = PmH - 1) Then FsShadOk := True;
End;

Function FsCallPtr1(F, A1 : LongInt) : LongInt;
Var Rv : LongInt;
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
    mov Rv,eax
    pop edi
    pop esi
    pop ebx
  end;
  FsCallPtr1 := Rv;
End;

Function FsPciId(D : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := $80000000 Or (D Shl 11);
  asm
    mov edx,3320
    mov eax,V
    out dx,eax
    mov edx,3324
    in eax,dx
    mov V,eax
  end;
  FsPciId := V;
End;

Function FsVmmDev : Boolean;
Var D : LongInt;
Begin
  FsVmmDev := False;
  For D := 0 To 31 Do
    If FsPciId(D) = LongInt($CAFE80EE) Then FsVmmDev := True;
End;

Function FsVmware : Boolean;
Var A, B, D : LongInt; Rv : Boolean;
Begin
  A := 0; B := 0;
  asm
    push ebx
    mov eax,1447909480
    mov ebx,-1
    mov ecx,10
    mov edx,22104
    in eax,dx
    mov A,eax
    mov B,ebx
    pop ebx
  end;
  Rv := (B = 1447909480) And (A <> -1);
  If Rv Then
  Begin
    Rv := False;
    For D := 0 To 31 Do
      If FsPciId(D) = $040515AD Then Rv := True;
  End;
  FsVmware := Rv;
End;

{ souris absolue de VirtualBox ou de VMware (0..65535) }
Function FsAbs(Var X, Y, Bt : LongInt) : Boolean;
Var H, F, K : LongInt; S : String;
Begin
  FsAbs := False;
  If FsAbFn = 0 Then
  Begin
    FsAbFn := -1;
    If FsVmmDev Then S := 'VBOXGST'
    Else If FsVmware Then S := 'VMWTOOLS'
    Else Exit;
    For K := 1 To Length(S) Do FsAbName[K - 1] := Ord(S[K]);
    FsAbName[Length(S)] := 0;
    H := 0; F := 0;
    If DosLoadModule(LongInt(@FailBuf), 64, LongInt(@FsAbName), LongInt(@H)) = 0 Then
      If (DosQueryProcAddr(H, 1, 0, LongInt(@F)) = 0) And (F <> 0) Then
      Begin
        FsAbPk[0] := 1;
        If FsCallPtr1(F, LongInt(@FsAbPk)) <> 0 Then FsAbFn := F;
      End;
  End;
  If FsAbFn = -1 Then Exit;
  FsAbPk[0] := 2; FsAbPk[3] := 0; FsAbPk[4] := 0;
  If FsCallPtr1(FsAbFn, LongInt(@FsAbPk)) = 0 Then Exit;
  X := FsAbPk[1]; Y := FsAbPk[2];
  If FsAbPk[4] <> 0 Then Bt := FsAbPk[3] And 7;
  FsAbs := True;
End;

Procedure FsAbsPos(Ax, Ay : LongInt);
Begin
  HostCx := MaxL(0, MinL(PmW - 1, (Ax * 640) Div 65536));
  HostCy := MaxL(0, MinL(PmH - 1, (Ay * 480) Div 65536 - 40));
End;

Procedure FsRun;
Var Mine : Boolean; Ep, E, K, B, Ax, Ay, OldMode, Mx, My : LongInt;
    Kb : Array[0..3] Of LongInt; Mo : Array[0..3] Of LongInt;
Begin
  Dummy := KSes(8, 1, 0);           { la session est graphique }
  FsInitTab;
  FsFindVbe;
  Mine := False; Ep := -1; OldMode := 0;
  HostCx := PmW Div 2; HostCy := PmH Div 2; HostBtn := 0;
  EmuStart;
  While Not EmuGone Do
  Begin
    If KSes(9, 0, 0) = 1 Then
    Begin
      E := KSes(2, 0, 0);
      If Not Mine Or (E <> Ep) Then
      Begin
        Mine := True; Ep := E;
        OldMode := KKbdCtl(2, 3);
        FsSetMode;
        DrawPend := False;
        While KMouRead(LongInt(@Mo)) = 1 Do ;
        If FsLfb <> 0 Then ComOut('ATARIST /FS : VESA 640 x 480 x 8 (mode ' + IStr(FsVbe) + ')')
        Else ComOut('ATARIST /FS : VGA 640 x 480 x 16 (plans)');
      End;
      { clavier }
      While KKbdRead(LongInt(@Kb), 0) = 1 Do HostKey(Kb[0], Kb[1]);
      { souris (relative : un pas = un point du ST) }
      K := 0;
      While (K < 64) And (KMouRead(LongInt(@Mo)) = 1) Do
      Begin
        B := Mo[2];
        If (B And $10000) <> 0 Then FsAbsPos(Mo[0], Mo[1])
        Else If FsAbs(Ax, Ay, B) Then FsAbsPos(Ax, Ay)
        Else
        Begin
          If DispRes = 0 Then Begin Mx := 2; My := 2; End
          Else If DispRes = 1 Then Begin Mx := 1; My := 2; End
          Else Begin Mx := 1; My := 1; End;
          HostCx := MaxL(0, MinL(PmW - 1, HostCx + Mo[0] * Mx));
          HostCy := MaxL(0, MinL(PmH - 1, HostCy + Mo[1] * My));
        End;
        If (B And 3) <> HostBtn Then
        Begin
          HostBtn := B And 3;
          BtnPush;
        End;
        Inc(K);
      End;
      If K = 0 Then
      Begin
        B := HostBtn;
        If FsAbs(Ax, Ay, B) Then
        Begin
          FsAbsPos(Ax, Ay);
          If (B And 3) <> HostBtn Then
          Begin
            HostBtn := B And 3;
            BtnPush;
          End;
        End;
      End;
      HostIn := True;
      { image }
      If DrawPend Then
      Begin
        If PalOut Then
        Begin
          PalOut := False;
          FsPalette;
        End;
        FsFlush(DrawY1, DrawY2);
        DrawPend := False;
      End;
      Dummy := DosSleep(10);
    End
    Else
    Begin
      If Mine Then
      Begin
        KeysUp;
        HostBtn := 0;
        Dummy := KKbdCtl(2, OldMode);
      End;
      Mine := False;
      DrawPend := False;
      Dummy := DosSleep(30);
    End;
  End;
  If Mine Then Dummy := KKbdCtl(2, OldMode);
  Dummy := KVideo(4, 3, 0);
End;

{ ==================================================================== }
{ Mode /TEST : essais sur COM1, sans fenetre                             }
{ ==================================================================== }

Procedure TestMain(Prog : String);
Var Rc : LongInt;
Begin
  TestEcho := True;
  CfgRes := WantRes; CfgRamKb := WantRam;
  MachineBoot;
  ComOut('ATARIST /TEST : ' + IStr(RamSize Div 1024) + ' Ko, r' + #130 + 'solution ' + IStr(ShiftRes) +
         ', ' + IStr(ScrW) + ' x ' + IStr(ScrH));
  DeskInit;
  MakePascalPrg;
  If Prog = '' Then Prog := 'C:\DEMOTOS.TOS';
  SWB(M_ENV + 100, 0);
  ShelCmd := Prog;
  Rc := DoPexec(0, Prog, M_ENV + 100, 0);
  ComOut('ATARIST /TEST : ' + Prog + ' -> code ' + IStr(Rc) + ', trames ' + IStr(EmuFrames) + ' ' + CpuMsg);
End;

{ ATARIST prog.PRG : chemin du programme pour le ST. Le disque C: du ST
  est le repertoire C:\ATARIST : un programme qui s'y trouve (ou dans un
  de ses sous-repertoires) est lance sur place ; un programme d'ailleurs
  y est copie, avec les fichiers de meme nom (ressource .RSC, .INF,
  .DAT...), car le ST ne voit pas les autres disques d'OS2-Zero. Rend ''
  si la copie echoue. }
Function StartPrgPath(Host : String) : String;
Var U, Dir, Base, Nm : String; I, Hs, Hd, N, K : LongInt; F : THFind; Ok : Boolean;
  Buf : Array[0..4095] Of Byte;
Begin
  StartPrgPath := '';
  U := UpStr(Host);
  For I := 1 To Length(U) Do If U[I] = '/' Then U[I] := '\';
  { (un chemin relatif part du repertoire courant d'OS2-Zero : copie) }
  If Copy(U, 1, 11) = 'C:\ATARIST\' Then
  Begin
    StartPrgPath := 'C:\' + Copy(U, 12, 255);
    Exit;
  End;
  I := Length(U);
  While (I > 0) And (U[I] <> '\') Do Dec(I);
  Dir := Copy(U, 1, I);
  Nm := Copy(U, I + 1, 255);
  Base := Nm;
  K := Pos('.', Base);
  If K > 0 Then Base := Copy(Base, 1, K - 1);
  Ok := False;
  If HFindFirst(Dir + Base + '.*', 0, F) Then
  Begin
    Repeat
      { copie du programme et de ses fichiers de meme nom }
      Hs := HOpen(Dir + F.Name, 0);
      If Hs >= 0 Then
      Begin
        HostWritable('C:\ATARIST\' + UpStr(F.Name));
        Hd := HCreate('C:\ATARIST\' + UpStr(F.Name));
        If Hd >= 0 Then
        Begin
          Repeat
            N := HRead(Hs, Buf, SizeOf(Buf));
            If N > 0 Then K := HWrite(Hd, Buf, N);
          Until N <= 0;
          HClose(Hd);
          If UpStr(F.Name) = Nm Then Ok := True;
        End;
        HClose(Hs);
      End;
    Until Not HFindNext(F);
    HFindClose(F);
  End;
  If Ok Then StartPrgPath := 'C:\' + Nm;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  ArgI, Rc0 : LongInt;
  Arg, UArg, TestProg, CSrc, CDst : String;
  OptTest, OptComp : Boolean;

Begin
  FsMode := False; OptTest := False; OptComp := False; StartArg := ''; TestProg := '';
  CSrc := ''; CDst := '';
  ArgI := 1;
  While ArgI <= ParamCount Do
  Begin
    Arg := ParamStr(ArgI);
    UArg := UpStr(Arg);
    If (UArg = '/FS') Or (UArg = '-FS') Then FsMode := True
    Else If (UArg = '/VGA') Or (UArg = '-VGA') Then FsNoVbe := True
    Else If (UArg = '/TEST') Or (UArg = '-TEST') Then OptTest := True
    Else If (UArg = '/COMPILE') Or (UArg = '-COMPILE') Then
    Begin
      OptComp := True;
      CSrc := ParamStr(ArgI + 1); CDst := ParamStr(ArgI + 2);
      ArgI := ArgI + 2;
    End
    Else If OptTest Then TestProg := Arg
    Else StartArg := Arg;
    Inc(ArgI);
  End;
  Ram := BigMem(4096 * 1024);
  Rom := BigMem(RomSize);
  If (Ram = Nil) Or (Rom = Nil) Then
  Begin
    ComOut('ATARIST : m' + #130 + 'moire insuffisante');
    Halt(1);
  End;
  CpuInitTable;
  HostRoot := 'C:\ATARIST';
  Dummy := DosCreateDir(Z('C:\ATARIST'), 0);
  BootDev := 2;
  If OptComp Then
  Begin
    TestMode := True;
    WantRes := 2; WantRam := 1024;
    CfgRes := 2; CfgRamKb := 1024;
    MachineBoot;
    Rc0 := PasCompileHost(CSrc, CDst);
    Halt(Rc0);
  End;
  LoadSettings;
  If (StartArg <> '') And ((UpStr(ExtOf(StartArg)) = 'ST') Or (UpStr(ExtOf(StartArg)) = 'MSA')) Then
    DiskPath[0] := StartArg;
  { programme du ST (double clic sur un .PRG, .APP, .TOS ou .TTP) : lance
    des que le bureau GEM est pret }
  StartPrg := '';
  UArg := UpStr(ExtOf(PathName(StartArg)));
  If (StartArg <> '') And ((UArg = 'PRG') Or (UArg = 'APP') Or (UArg = 'TOS') Or (UArg = 'TTP')) Then
  Begin
    StartPrg := StartPrgPath(StartArg);
    If StartPrg = '' Then ComOut('ATARIST : impossible de copier ' + StartArg + ' dans C:\ATARIST');
  End;
  RenderInit;
  If OptTest Then
  Begin
    TestMode := True;
    TestMain(TestProg);
    Halt(0);
  End;
  MdmLoad;
  PadLoad;
  KeyQh := 0; KeyQt := 0; HostChH := 0; HostChT := 0;
  If FsMode Then
  Begin
    FsRun;
    SndStop;
    PadClose;
    SaveSettings;
    Halt(0);
  End;
  PmMain;
END.
{$ELSE}
{ banc d'essai (Free Pascal) }

Const VB = $30000;
Procedure VdiT(Op, Sub : LongInt; Const Ints : Array Of LongInt; Const Pts : Array Of LongInt);
Var I : LongInt;
Begin
  SWL(VB, VB + $100); SWL(VB + 4, VB + $200); SWL(VB + 8, VB + $600);
  SWL(VB + 12, VB + $A00); SWL(VB + 16, VB + $E00);
  For I := 0 To 11 Do SWW(VB + $100 + I * 2, 0);
  SWW(VB + $100, Op); SWW(VB + $102, (High(Pts) + 1) Div 2); SWW(VB + $106, High(Ints) + 1);
  SWW(VB + $10A, Sub); SWW(VB + $10C, 1);
  For I := 0 To High(Ints) Do SWW(VB + $200 + I * 2, Ints[I]);
  For I := 0 To High(Pts) Do SWW(VB + $600 + I * 2, Pts[I]);
  VdiCall(VB);
End;

Procedure VdiTS(X, Y : LongInt; S : String);
Var I : LongInt; A : Array[0..80] Of LongInt;
Begin
  For I := 1 To Length(S) Do A[I - 1] := Ord(S[I]);
  SWL(VB, VB + $100); SWL(VB + 4, VB + $200); SWL(VB + 8, VB + $600);
  SWL(VB + 12, VB + $A00); SWL(VB + 16, VB + $E00);
  SWW(VB + $100, 8); SWW(VB + $102, 1); SWW(VB + $106, Length(S)); SWW(VB + $10C, 1);
  For I := 1 To Length(S) Do SWW(VB + $200 + (I - 1) * 2, A[I - 1]);
  SWW(VB + $600, X); SWW(VB + $602, Y);
  VdiCall(VB);
End;

Procedure DumpPpm(N : String);
Var Mi, Bm, Bd : LongInt;
Var F : File; X, Y, C, V : LongInt; B : Array[0..2] Of Byte; Hd : String;
Begin
  Assign(F, N); Rewrite(F, 1);
  Hd := 'P6 ' + IStr(ScrW) + ' ' + IStr(ScrH) + ' 255'#10;
  BlockWrite(F, Hd[1], Length(Hd));
  SurfScreen;
  For Y := 0 To ScrH - 1 Do
    For X := 0 To ScrW - 1 Do
    Begin
      C := PixGet(X, Y);
      If ScrPlanes = 1 Then
      Begin
        If C = 0 Then V := 255 Else V := 0;
        B[0] := V; B[1] := V; B[2] := V;
      End
      Else
      Begin
        V := Pal[C];
        B[0] := ((V Shr 8) And 7) * 36; B[1] := ((V Shr 4) And 7) * 36; B[2] := (V And 7) * 36;
      End;
      { pointeur de la souris }
      If MouseVisible And (X - GemMx + MsHotX >= 0) And (X - GemMx + MsHotX < 16) And (Y - GemMy + MsHotY >= 0) And (Y - GemMy + MsHotY < 16) Then
      Begin
        Mi := Y - GemMy + MsHotY;
        Bm := (MsForm[Mi] Shr (15 - (X - GemMx + MsHotX))) And 1;
        Bd := (MsForm[16 + Mi] Shr (15 - (X - GemMx + MsHotX))) And 1;
        If Bd <> 0 Then Begin B[0] := 0; B[1] := 0; B[2] := 0; End
        Else If Bm <> 0 Then Begin B[0] := 255; B[1] := 255; B[2] := 255; End;
      End;
      BlockWrite(F, B, 3);
    End;
  Close(F);
End;

Var
  Scr : Array[0..499] Of String;
  ScrN, ScrI, ScrWait, FrameNo : LongInt;

Procedure FrameHook;
Var L, Cmd : String; A, B, P : LongInt;
Begin
  Inc(FrameNo);
  If ScrWait > 0 Then Begin Dec(ScrWait); Exit; End;
  While (ScrI < ScrN) And (ScrWait = 0) Do
  Begin
    L := Scr[ScrI]; Inc(ScrI);
    P := Pos(' ', L);
    If P > 0 Then Begin Cmd := Copy(L, 1, P - 1); L := Copy(L, P + 1, 255); End Else Begin Cmd := L; L := ''; End;
    If Cmd = 'w' Then ScrWait := SVal(L, 1)
    Else If Cmd = 'm' Then
    Begin
      P := Pos(' ', L); A := SVal(Copy(L, 1, P - 1), 0); B := SVal(Copy(L, P + 1, 20), 0);
      GemMouseMoveTo(A, B);
    End
    Else If Cmd = 'd' Then GemButtons(1)
    Else If Cmd = 'u' Then GemButtons(0)
    Else If Cmd = 'k' Then KbdPut(SVal('$' + L, 0))
    Else If Cmd = 't' Then
    Begin
      For P := 1 To Length(L) Do KbdPut(Ord(L[P]));
    End
    Else If Cmd = 'r' Then KbdPut($1C000D)
    Else If Cmd = 's' Then DumpPpm(L)
    Else If Cmd = 'shift' Then SWB(M_KBSHIFT, SVal(L, 0))
    Else If Cmd = 'j' Then Begin JoyState[1] := SVal(L, 0); IkJoy; End
    Else If Cmd = 'q' Then Begin Log('q ' + IStr(NowMs) + ' aes ' + IStr(AesMs) + ' trames ' + IStr(FrameNo)); AbortAll := True; End;
  End;
End;

Procedure VdiTest;
Var I : LongInt;
Begin
  VdiT(100, 0, [1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 2], []);
  ComOut('handle ' + IStr(SRW(VB + $10C)) + ' w ' + IStr(SRW(VB + $A00)) + ' h ' + IStr(SRW(VB + $A02)));
  VdiT(6, 0, [], [10, 10, 300, 100, 10, 100]);
  VdiT(16, 0, [], [5, 0]);
  VdiT(6, 0, [], [320, 10, 620, 100]);
  VdiT(16, 0, [], [1, 0]);
  VdiT(15, 0, [3], []);
  VdiT(6, 0, [], [320, 30, 620, 120]);
  VdiT(23, 0, [2], []);
  For I := 1 To 24 Do
  Begin
    VdiT(24, 0, [I], []);
    VdiT(11, 1, [], [10 + (I - 1) * 26, 130, 30 + (I - 1) * 26, 160]);
  End;
  VdiT(23, 0, [3], []);
  For I := 1 To 12 Do
  Begin
    VdiT(24, 0, [I], []);
    VdiT(11, 1, [], [10 + (I - 1) * 40, 170, 40 + (I - 1) * 40, 200]);
  End;
  VdiT(23, 0, [2], []); VdiT(24, 0, [4], []);
  VdiT(11, 4, [], [80, 260, 0, 0, 50, 0]);
  VdiT(11, 5, [], [200, 260, 60, 40]);
  VdiT(11, 3, [450, 2700], [320, 260, 0, 0, 0, 0, 50, 0]);
  VdiT(11, 2, [0, 1800], [420, 260, 0, 0, 0, 0, 40, 0]);
  VdiT(11, 9, [], [480, 220, 620, 300]);
  VdiT(23, 0, [1], []);
  VdiT(9, 0, [], [10, 320, 100, 310, 130, 390, 50, 360]);
  VdiT(12, 0, [], [0, 13]);
  VdiTS(150, 330, 'Bonjour VDI 8x16');
  VdiT(106, 0, [1], []); VdiTS(150, 350, 'Gras');
  VdiT(106, 0, [4], []); VdiTS(250, 350, 'Italique');
  VdiT(106, 0, [8], []); VdiTS(350, 350, 'Souligne');
  VdiT(106, 0, [16], []); VdiTS(450, 350, 'Contour');
  VdiT(106, 0, [2], []); VdiTS(550, 350, 'Clair');
  VdiT(106, 0, [0], []); VdiT(12, 0, [], [0, 6]); VdiTS(150, 380, 'Police 8x8 systeme');
  VdiT(23, 0, [0], []);
  VdiT(11, 1, [], [500, 360, 600, 395]);
  VdiT(25, 0, [1], []); VdiT(23, 0, [2], []); VdiT(24, 0, [2], []);
  VdiT(103, 0, [1], [550, 380]);
  VdiT(32, 0, [3], []);
  VdiT(23, 0, [1], []);
  VdiT(114, 0, [], [600, 10, 630, 390]);
  VdiT(7, 0, [], [20, 220, 40, 220, 60, 220]);
  DumpPpm('vdi.ppm');
End;

Var Rc, I : LongInt; Arg, P : String; Tf : Text;
Begin
  TestMode := True; TestEcho := True;
  Ram := BigMem(4096 * 1024);
  Rom := BigMem(RomSize);
  CpuInitTable;
  HostRoot := 'stroot';
  CfgRes := 2; If GetEnv('STRES') <> '' Then CfgRes := SVal(GetEnv('STRES'), 2); CfgRamKb := 1024; BootDev := 2;
  MachineBoot;
  Arg := ParamStr(1);
  If UpStr(Arg) = '/VDI' Then Begin VdiTest; Halt(0); End;
  If UpStr(Arg) = '/DESK' Then
  Begin
    Assign(Tf, ParamStr(2)); Reset(Tf);
    While Not Eof(Tf) And (ScrN < 500) Do Begin ReadLn(Tf, Scr[ScrN]); Inc(ScrN); End;
    Close(Tf);
    TestEcho := ParamStr(3) = 'ECHO';
    DeskInit;
    DeskMain;
    ComOut('fin du bureau, trames ' + IStr(FrameNo));
    Halt(0);
  End;
  If UpStr(Arg) = '/RUN' Then
  Begin
    Assign(Tf, ParamStr(3)); Reset(Tf);
    While Not Eof(Tf) And (ScrN < 500) Do Begin ReadLn(Tf, Scr[ScrN]); Inc(ScrN); End;
    Close(Tf);
    DeskInit;
    MakePascalPrg;
    If GetEnv('STACC') <> '' Then DeskBoot;
    SurfScreen; ClipFull;
    SolidRect(0, 0, ScrW - 1, ScrH - 1, 0, 1);
    AesGeometry;
    RedrawArea(0, DeskY, ScrW - 1, ScrH - 1);
    MenuDrawBar;
    SWB(M_ENV + 100, 0);
    ShelCmd := ParamStr(2);
    Rc := DoPexec(0, ParamStr(2), M_ENV + 100, 0);
    ComOut('code de sortie ' + IStr(Rc) + ' trames ' + IStr(FrameNo) + ' ' + CpuMsg);
    DumpPpm('fin.ppm');
    Halt(0);
  End;
  If UpStr(Arg) = '/COMPILE' Then Halt(PasCompileHost(ParamStr(2), ParamStr(3)));
  If UpStr(Arg) = '/C' Then
  Begin
    P := PasBuild(ParamStr(2), SVal(ParamStr(3), 1), False);
    For I := 1 To CompLogN Do ComOut(CompLog[I]);
    ComOut('resultat : ' + P);
    Arg := P;
    If P = '' Then Halt(1);
  End;
  If Arg = '' Then Arg := 'C:\HELLO.TOS';
  SWB(M_ENV + 100, 0);
  Rc := DoPexec(0, Arg, M_ENV + 100, 0);
  ComOut('code de sortie ' + IStr(Rc) + ' instr ' + IStr(InstrCount) + ' ' + CpuMsg);
End.
{$ENDIF}

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: AMIGA - Amiga pour OS2-Zero : processeur 68000/68020,
                electronique OCS/ECS (Agnus, Denise, Paula, CIA) ;
                AmigaOS, AmigaDOS, Workbench et programmes integres
                reecrits en Pascal.
}

{ ====================================================================
  AMIGA.PAS - fonctionnement
  ====================================================================

  Ce programme n'est pas un emulateur qui charge une ROM Kickstart : il
  reproduit l'electronique de l'Amiga et recrit, en Pascal, les
  bibliotheques et les programmes du systeme. Les programmes de l'Amiga
  (fichiers HUNK, 68000) s'executent sur le processeur emule ; quand ils
  appellent une bibliotheque (exec, dos, graphics, intuition, layers,
  gadtools, asl, icon, workbench, diskfont, utility, keymap, ...), le
  saut de la table des vecteurs mene a une instruction reservee ($F000
  suivie d'un numero) que le processeur emule passe a l'hote : la
  fonction est faite en Pascal, puis le programme reprend.

  Parties du source, dans l'ordre :
  - base : chaines, fichiers de l'hote (OS2-Zero ou Linux pour le banc
    d'essai), memoire ;
  - polices topaz 8 et plaque 16 (dessins propres) ;
  - memoire de l'Amiga : Chip (512 Ko a 2 Mo) a l'adresse 0, Fast (0 a
    8 Mo) a partir de $200000, registres des circuits a $DFF000, CIA a
    $BFE001 / $BFD000, ROM de l'hote (petits sous-programmes 68000) a
    $F80000 ;
  - processeur 68000 (et les instructions du 68020 les plus courantes) ;
  - Agnus (DMA, Copper, Blitter, balayage PAL / NTSC / productivite),
    Denise (basse et haute resolution, entrelace, lutins, 32 couleurs,
    EHB, HAM), Paula (quatre voix de son, interruptions, disquette), CIA
    (minuteries, horloge, clavier, port de la manette) ;
  - exec : taches, signaux, ports, messages, memoire, interruptions,
    bibliotheques, peripheriques ; l'ordonnancement suit les priorites
    et la tranche de temps de l'Amiga ;
  - systemes de fichiers : disque systeme Workbench (DH0:, le
    repertoire C:\AMIGA d'OS2-Zero, plus les tiroirs et les programmes
    integres), Ram Disk (RAM:), disquette DF0: (image .ADF, OFS ou FFS,
    recrite en FFS) ; AMIGA.IDX donne les noms longs de l'Amiga des
    fichiers 8.3 de l'hote ;
  - dos.library : verrous, fichiers, processus, LoadSeg (HUNK), lecture
    des arguments (ReadArgs), variables, assignations, codes d'erreur ;
  - graphics, layers, intuition (ecrans, fenetres, gadgets, menus,
    requetes), console (CON:, RAW:), input, keyboard, gameport, timer,
    audio, trackdisk ;
  - icon et workbench : fichiers .info, Workbench en francais (volumes,
    tiroirs, menus Workbench / Fenetre / Icones / Outils, glisser-
    deposer, double clic, Informations, corbeille) ;
  - AmigaShell : scripts (If, Else, Skip, Lab, .KEY), redirections,
    alias, chemins, Run, NewShell, Execute, et les commandes du tiroir C
    (Dir, List, Copy, Delete, Rename, MakeDir, Type, Echo, Info,
    Version, Assign, Path, Avail, Date, Protect, Search, Sort, Eval,
    Format, Asm...) ;
  - programmes integres : les treize editeurs de Prefs, Clock,
    Calculator, NotePad (et Ed), More, MultiView (texte, images IFF
    ILBM avec HAM, sons IFF 8SVX), IconEdit, Memoire, KeyShow,
    Joystick, Format, DiskCopy ;
  - assembleur 68000 (commande Asm de l'AmigaShell, ou AMIGA /ASM
    source destination) qui ecrit de vrais fichiers HUNK : les
    programmes du tiroir Demos en sont faits ;
  - frontal : fenetre de Presentation Manager 640 x 480 (menus
    Fichier, Machine, Options, Aide ; sur un bureau de 480 lignes,
    l'image est reduite en hauteur pour que la barre de titre reste
    visible, sans perdre de ligne en PAL), plein ecran AMIGA /FS (VESA
    640 x 480 x 8, sinon VGA 16 couleurs ; Ctrl+Echap revient au
    bureau ; Workbench -> Quitter..., la commande Quit tapee dans
    l'AmigaShell ou Alt+F4 terminent l'Amiga et sa session), son par MDM.DLL (flux sans attente), manette par
    GAMEPAD.DLL (port 2 de l'Amiga) ou pave numerique, mode /TEST
    (sortie sur COM1). L'emulation tourne dans un fil a part, cadencee
    a 50 ou 60 images par seconde.

  Aucune ROM, aucun logo ni texte protege : les polices, les icones et
  les dessins sont des realisations propres dans le style de l'Amiga.

  Origines : reprend des idees et des structures des depots AMIGADOS-0
  (commandes et AmigaDOS en Pascal) et AMIGA-TOOLS de l'auteur ; le
  frontal (fenetre PM, plein ecran, son, manette) est copie et adapte
  d'APPS/ATARIST.PAS d'OS2-Zero.
}

Program Amiga;

{$R-,S-,I-}
{ Optimiseur d OS2PC : variables locales et parametres de 32 bits dans
  ESI, EDI ou EBX, optimisations a lucarne (voir OS2PC.PAS, RvFlush) ;
  les acces a la memoire du 68000 (MRB...MWL), l adressage (CalcEA,
  LoadEA, StoreEA) et l unite arithmetique recoivent leurs parametres
  en registres (Register) }
{$OPTIMIZATION REGVAR,PEEPHOLE}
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
{ Memoire de l'Amiga                                                    }
{ ==================================================================== }
{ Carte de la memoire (24 bits d'adresse) :
    000000 - 1FFFFF   memoire Chip (512 Ko a 2 Mo) : la seule que voient
                      les circuits (Copper, Blitter, plans, lutins, son)
    200000 - 9FFFFF   memoire Fast (0 a 8 Mo, comme une carte Zorro II)
    BFD000 - BFDFFF   CIA-B (octets pairs)
    BFE001 - BFEFFF   CIA-A (octets impairs)
    DFF000 - DFF1FF   circuits specialises (Agnus, Denise, Paula)
    F80000 - FFFFFF   ROM de remplacement d'AMIGA (512 Ko) : aucune
                      Kickstart ; seulement des appels de l'hote (Line-F)
  Le reste se lit 0 (l'Amiga n'a pas d'erreur de bus) ; les ecritures y
  sont ignorees. Les octets sont ranges dans l'ordre du 68000 (poids fort
  d'abord). }

Const
  RomBase = $F80000;
  RomSize = $80000;
  FastBase = $200000;
  FLT_ADR = 3;

Var
  Mem : PBytes;                         { Chip (0) puis Fast ($200000) }
  Rom : PBytes;
  ChipSize, FastSize, ChipMask : LongInt;
  MemTop : LongInt;                     { FastBase + FastSize, ou ChipSize sans Fast }
  { processeur }
  R : Array[0..15] Of LongInt;          { D0-D7, A0-A7 (A7 = pile active) }
  PC, OpPC, Op : LongInt;
  FC, FV, FZ, FN, FX : LongInt;         { indicateurs (0 ou 1) }
  SrT, SrS, SrIpl : LongInt;
  OSP : LongInt;                        { autre pile : USP en superviseur, SSP en utilisateur }
  Cyc : LongInt;                        { cycles depuis le debut de la ligne }
  Fault, FaultAdr, FaultWr : LongInt;
  CpuStop, CpuHalt : Boolean;
  CpuMsg : String;
  EaK, EaA : LongInt;                   { adresse effective : genre (0 Dn, 1 An, 2 memoire, 3 immediat) }
  IrqLvl : LongInt;                     { niveau de la demande d'interruption la plus haute }
  HostOp : LongInt;                     { appel de l'hote demande (F000 en ROM + mot), -1 sinon }
  InstrCount : LongInt;
  CpuModel : LongInt;                   { 0 : 68000 ; 2 : 68020 }
  Vbr, Cacr : LongInt;

Function CustRW(A : LongInt) : LongInt; Forward;
Procedure CustWW(A, V : LongInt); Forward;
Function CiaRead(A : LongInt) : LongInt; Forward;
Procedure CiaWrite(A, V : LongInt); Forward;

Function Sx8(V : LongInt) : LongInt; Register;
Begin
  V := V And $FF;
  If V >= $80 Then V := V - $100;
  Sx8 := V;
End;

Function Sx16(V : LongInt) : LongInt; Register;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  Sx16 := V;
End;

{ ---- acces "systeme" : sans cycle (systeme de l'hote) ---- }

Function SRB(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  If A < MemTop Then SRB := Mem^[A]
  Else If A >= RomBase Then SRB := Rom^[A - RomBase]
  Else SRB := 0;
End;

Function SRW(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFE;
  If A < MemTop - 1 Then SRW := (LongInt(Mem^[A]) Shl 8) Or Mem^[A + 1]
  Else If A >= RomBase Then SRW := (LongInt(Rom^[A - RomBase]) Shl 8) Or Rom^[A - RomBase + 1]
  Else SRW := 0;
End;

Function SRL(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFE;
  If A < MemTop - 3 Then
    SRL := (LongInt(Mem^[A]) Shl 24) Or (LongInt(Mem^[A + 1]) Shl 16) Or (LongInt(Mem^[A + 2]) Shl 8) Or Mem^[A + 3]
  Else SRL := (SRW(A) Shl 16) Or SRW(A + 2);
End;

Function SRWs(A : LongInt) : LongInt;
Begin
  SRWs := Sx16(SRW(A));
End;

Function SRBs(A : LongInt) : LongInt;
Begin
  SRBs := Sx8(SRB(A));
End;

Procedure SWB(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  If A < MemTop Then Mem^[A] := V And $FF;
End;

Procedure SWW(A, V : LongInt);
Begin
  A := A And $FFFFFE;
  If A < MemTop - 1 Then
  Begin
    Mem^[A] := (V Shr 8) And $FF;
    Mem^[A + 1] := V And $FF;
  End;
End;

Procedure SWL(A, V : LongInt);
Begin
  A := A And $FFFFFE;
  If A < MemTop - 3 Then
  Begin
    Mem^[A] := (V Shr 24) And $FF;
    Mem^[A + 1] := (V Shr 16) And $FF;
    Mem^[A + 2] := (V Shr 8) And $FF;
    Mem^[A + 3] := V And $FF;
  End;
End;

{ ROM (construite au demarrage) }
Procedure RomW(A, V : LongInt);
Begin
  Rom^[A - RomBase] := (V Shr 8) And $FF;
  Rom^[A - RomBase + 1] := V And $FF;
End;

Procedure RomL(A, V : LongInt);
Begin
  RomW(A, (V Shr 16) And $FFFF);
  RomW(A + 2, V And $FFFF);
End;

{ chaine C (ASCIIZ) en memoire de l'Amiga }
Function SGetZ(A : LongInt; Max : LongInt) : String;
Var S : String; C, N : LongInt;
Begin
  S := '';
  If Max > 255 Then Max := 255;
  N := 0;
  If A <> 0 Then
  Begin
    C := SRB(A);
    While (C <> 0) And (N < Max) Do
    Begin
      Inc(N);
      S[0] := Chr(N);
      S[N] := Chr(C);
      Inc(A);
      C := SRB(A);
    End;
  End;
  SGetZ := S;
End;

Function SGetS(A : LongInt) : String;
Begin
  SGetS := SGetZ(A, 255);
End;

Procedure SPutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do SWB(A + K - 1, Ord(S[K]));
  SWB(A + Length(S), 0);
End;

{ chaine BCPL (longueur puis caracteres) a l'adresse A }
Function SGetB(A : LongInt) : String;
Var S : String; N, K : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    N := SRB(A);
    For K := 1 To N Do
    Begin
      S[0] := Chr(K);
      S[K] := Chr(SRB(A + K));
    End;
  End;
  SGetB := S;
End;

Procedure SPutB(A : LongInt; S : String);
Var K : LongInt;
Begin
  SWB(A, Length(S));
  For K := 1 To Length(S) Do SWB(A + K, Ord(S[K]));
  SWB(A + Length(S) + 1, 0);
End;

Procedure SFill(A, N, V : LongInt);
Var K : LongInt;
Begin
  A := A And $FFFFFF;
  If (A + N <= MemTop) And (N > 0) Then FillChar(Mem^[A], N, V)
  Else For K := 0 To N - 1 Do SWB(A + K, V);
End;

Procedure SCopy(Src, Dst, N : LongInt);
Var K : LongInt;
Begin
  Src := Src And $FFFFFF; Dst := Dst And $FFFFFF;
  If N <= 0 Then Exit;
  If (Src + N <= MemTop) And (Dst + N <= MemTop) Then Move(Mem^[Src], Mem^[Dst], N)
  Else If Src > Dst Then
  Begin
    For K := 0 To N - 1 Do SWB(Dst + K, SRB(Src + K));
  End
  Else
    For K := N - 1 DownTo 0 Do SWB(Dst + K, SRB(Src + K));
End;

{ ---- erreurs ---- }

Procedure AdrErr(A, Wr : LongInt);
Begin
  If Fault = 0 Then
  Begin
    Fault := FLT_ADR; FaultAdr := A; FaultWr := Wr;
  End;
End;

{ ---- acces du processeur ---- }

Function SlowRB(A : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  If A >= RomBase Then SlowRB := Rom^[A - RomBase]
  Else If (A And $FFF000) = $DFF000 Then
  Begin
    V := CustRW(A And $FFE);
    If (A And 1) = 0 Then SlowRB := (V Shr 8) And $FF Else SlowRB := V And $FF;
  End
  Else If (A >= $BFD000) And (A < $BFF000) Then SlowRB := CiaRead(A)
  Else SlowRB := 0;
End;

Function MRB(A : LongInt) : LongInt; Register;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If A < MemTop Then MRB := Mem^[A]
  Else MRB := SlowRB(A);
End;

Function MRW(A : LongInt) : LongInt; Register;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If (A And 1) <> 0 Then
  Begin
    If CpuModel >= 2 Then MRW := (MRB(A) Shl 8) Or MRB(A + 1)
    Else
    Begin
      AdrErr(A, 0);
      MRW := 0;
    End;
  End
  Else If A < MemTop Then MRW := (LongInt(Mem^[A]) Shl 8) Or Mem^[A + 1]
  Else If A >= RomBase Then MRW := (LongInt(Rom^[A - RomBase]) Shl 8) Or Rom^[A - RomBase + 1]
  Else If (A And $FFF000) = $DFF000 Then MRW := CustRW(A And $FFE)
  Else MRW := (SlowRB(A) Shl 8) Or SlowRB(A + 1);
End;

Function MRL(A : LongInt) : LongInt; Register;
Var H : LongInt;
Begin
  A := A And $FFFFFF;
  If (A < MemTop - 3) And ((A And 1) = 0) Then
  Begin
    Inc(Cyc, 8);
    MRL := (LongInt(Mem^[A]) Shl 24) Or (LongInt(Mem^[A + 1]) Shl 16) Or (LongInt(Mem^[A + 2]) Shl 8) Or Mem^[A + 3];
  End
  Else
  Begin
    H := MRW(A);
    MRL := (H Shl 16) Or MRW(A + 2);
  End;
End;

Procedure MWB(A, V : LongInt); Register;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If Fault <> 0 Then Exit;
  If A < MemTop Then Mem^[A] := V And $FF
  Else If (A And $FFF000) = $DFF000 Then CustWW(A And $FFE, ((V And $FF) Shl 8) Or (V And $FF))
  Else If (A >= $BFD000) And (A < $BFF000) Then CiaWrite(A, V And $FF);
End;

Procedure MWW(A, V : LongInt); Register;
Begin
  A := A And $FFFFFF;
  Inc(Cyc, 4);
  If Fault <> 0 Then Exit;
  If (A And 1) <> 0 Then
  Begin
    If CpuModel >= 2 Then
    Begin
      MWB(A, V Shr 8); MWB(A + 1, V);
    End
    Else AdrErr(A, 1);
  End
  Else If A < MemTop Then
  Begin
    Mem^[A] := (V Shr 8) And $FF;
    Mem^[A + 1] := V And $FF;
  End
  Else If (A And $FFF000) = $DFF000 Then CustWW(A And $FFE, V And $FFFF)
  Else If (A >= $BFD000) And (A < $BFF000) Then
  Begin
    CiaWrite(A, (V Shr 8) And $FF);
    CiaWrite(A + 1, V And $FF);
  End;
End;

Procedure MWL(A, V : LongInt); Register;
Begin
  A := A And $FFFFFF;
  If (A < MemTop - 3) And ((A And 1) = 0) And (Fault = 0) Then
  Begin
    Inc(Cyc, 8);
    Mem^[A] := (V Shr 24) And $FF;
    Mem^[A + 1] := (V Shr 16) And $FF;
    Mem^[A + 2] := (V Shr 8) And $FF;
    Mem^[A + 3] := V And $FF;
  End
  Else
  Begin
    MWW(A, (V Shr 16) And $FFFF);
    MWW(A + 2, V And $FFFF);
  End;
End;

{ memoire Chip vue par les circuits (adresse paire, repliee sur la taille) }
Function ChipW(A : LongInt) : LongInt; Register;
Begin
  A := A And ChipMask And $FFFFFE;
  ChipW := (LongInt(Mem^[A]) Shl 8) Or Mem^[A + 1];
End;

Procedure ChipWW(A, V : LongInt); Register;
Begin
  A := A And ChipMask And $FFFFFE;
  Mem^[A] := (V Shr 8) And $FF;
  Mem^[A + 1] := V And $FF;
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
Var A : LongInt;
Begin
  { chemin rapide : mot pair en memoire Chip ou Fast (sans appel de MRW) }
  A := PC And $FFFFFF;
  If (A < MemTop) And ((A And 1) = 0) Then
  Begin
    Inc(Cyc, 4);
    Fetch16 := (LongInt(Mem^[A]) Shl 8) Or Mem^[A + 1];
  End
  Else Fetch16 := MRW(PC);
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
  { 68010 et suivants : cadre de format 0 (mot format / deplacement du vecteur) }
  If CpuModel >= 1 Then Push16((Vec * 4) And $FFF);
  Push32(RetPC);
  Push16(Old);
  PC := MRL(Vbr + Vec * 4);
  Inc(Cyc, 26);
  If Fault <> 0 Then
  Begin
    CpuError('Double erreur (exception ' + IStr(Vec) + ')');
    Fault := 0;
  End;
  CpuStop := False;
End;

{ groupe 0 : erreur d'adresse (mot ou long a une adresse impaire, 68000) }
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
  PC := MRL(Vbr + Vec * 4);
  Inc(Cyc, 50);
  If Fault <> 0 Then
  Begin
    CpuError('Double erreur d''adresse a $' + HexL(Adr) + ' (PC $' + HexL(OpPC) + ')');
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

{ index : format court (68000 ; facteur d'echelle sur 68020) ou format
  complet du 68020 (base supprimable, deplacements de 16 ou 32 bits,
  indirection memoire avant ou apres l'index) }
Function IndexEA(Base : LongInt) : LongInt;
Var E, X, Bd, Od, A, Iis : LongInt;
Begin
  E := Fetch16;
  X := R[(E Shr 12) And 15];
  If (E And $800) = 0 Then X := Sx16(X);
  If CpuModel >= 2 Then X := X Shl ((E Shr 9) And 3);
  If (CpuModel < 2) Or ((E And $100) = 0) Then
  Begin
    IndexEA := Base + Sx8(E) + X;
    Inc(Cyc, 2);
    Exit;
  End;
  { format complet }
  If (E And $80) <> 0 Then Base := 0;
  If (E And $40) <> 0 Then X := 0;
  Case (E Shr 4) And 3 Of
    2 : Bd := Sx16(Fetch16);
    3 : Bd := Fetch32;
  Else
    Bd := 0;
  End;
  Iis := E And 7;
  Case Iis And 3 Of
    2 : Od := Sx16(Fetch16);
    3 : Od := Fetch32;
  Else
    Od := 0;
  End;
  If Iis = 0 Then A := Base + Bd + X
  Else If (Iis And 4) = 0 Then A := MRL(Base + Bd + X) + Od
  Else A := MRL(Base + Bd) + X + Od;
  Inc(Cyc, 6);
  IndexEA := A;
End;

Procedure CalcEA(M, Rg, Sz : LongInt); Register;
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

Function LoadEA(Sz : LongInt) : LongInt; Register;
Begin
  Case EaK Of
    0 : If Sz = 4 Then LoadEA := R[EaA] Else LoadEA := R[EaA] And MskTab[Sz];
    1 : If Sz = 4 Then LoadEA := R[8 + EaA] Else LoadEA := R[8 + EaA] And MskTab[Sz];
    2 : If Sz = 1 Then LoadEA := MRB(EaA) Else If Sz = 2 Then LoadEA := MRW(EaA) Else LoadEA := MRL(EaA);
  Else
    LoadEA := EaA;
  End;
End;

Procedure StoreEA(Sz, V : LongInt); Register;
Begin
  Case EaK Of
    0 : If Sz = 4 Then R[EaA] := V
        Else If Sz = 2 Then R[EaA] := (R[EaA] And LongInt($FFFF0000)) Or (V And $FFFF)
        Else R[EaA] := (R[EaA] And LongInt($FFFFFF00)) Or (V And $FF);
    1 : R[8 + EaA] := V;
    2 : If Sz = 1 Then MWB(EaA, V) Else If Sz = 2 Then MWW(EaA, V) Else MWL(EaA, V);
  End;
End;

Function ReadEA(M, Rg, Sz : LongInt) : LongInt; Register;
Begin
  CalcEA(M, Rg, Sz);
  ReadEA := LoadEA(Sz);
End;

Procedure SetDn(N, Sz, V : LongInt); Register;
Begin
  If Sz = 4 Then R[N] := V
  Else If Sz = 2 Then R[N] := (R[N] And LongInt($FFFF0000)) Or (V And $FFFF)
  Else R[N] := (R[N] And LongInt($FFFFFF00)) Or (V And $FF);
End;

{ ---- unite arithmetique ---- }

Procedure FlagsLogic(V, Sz : LongInt); Register;
Var T : LongInt;
Begin
  T := V Shl ShTab[Sz];
  FN := (T Shr 31) And 1;
  If T = 0 Then FZ := 1 Else FZ := 0;
  FV := 0; FC := 0;
End;

Function DoAdd(S, D, Sz : LongInt) : LongInt; Register;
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

Function DoSub(S, D, Sz : LongInt) : LongInt; Register;   { D - S }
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

Procedure DoCmp(S, D, Sz : LongInt); Register;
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
Var V, N, F : LongInt;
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
            If CpuModel >= 1 Then
            Begin
              F := (Pop16 Shr 12) And 15;
              If F = 2 Then R[15] := R[15] + 4
              Else If F = 9 Then R[15] := R[15] + 12
              Else If F = $A Then R[15] := R[15] + 24
              Else If F = $B Then R[15] := R[15] + 84;
            End;
            PC := N;
            SetSR(V);
          End;
        End;
    4 : If CpuModel >= 1 Then                           { RTD }
        Begin
          V := Sx16(Fetch16);
          PC := Pop32;
          R[15] := R[15] + V;
        End
        Else Illegal;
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
  If D = 0 Then D := Sx16(Fetch16)
  Else If (D = $FF) And (CpuModel >= 2) Then D := Fetch32
  Else D := Sx8(D);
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
  If (OpPC >= RomBase) And (Op = $F000) Then HostOp := Fetch16
  Else Exception(11, OpPC);
End;

{ ==================================================================== }
{ Instructions du 68010 et du 68020 (modele 68020 seulement)           }
{ ==================================================================== }

Procedure IMovec;
Var E, Rn, C, V : LongInt;
Begin
  If CpuModel = 0 Then
  Begin
    Illegal;
    Exit;
  End;
  If SrS = 0 Then
  Begin
    Privilege;
    Exit;
  End;
  E := Fetch16;
  Rn := (E Shr 12) And 15;
  C := E And $FFF;
  If (Op And 1) = 0 Then
  Begin
    Case C Of
      $000, $001 : V := 0;                { SFC, DFC }
      $002 : V := Cacr;
      $800 : V := OSP;                    { USP }
      $801 : V := Vbr;
      $802, $803, $804 : V := 0;          { CAAR, MSP, ISP }
    Else
      Begin
        Illegal;
        Exit;
      End;
    End;
    R[Rn] := V;
  End
  Else
  Begin
    V := R[Rn];
    Case C Of
      $000, $001 : ;
      $002 : Cacr := V And $3;
      $800 : OSP := V;
      $801 : Vbr := V And $FFFFFF;
      $802, $803, $804 : ;
    Else
      Illegal;
    End;
  End;
End;

Procedure IMoveFromCCR;
Begin
  CalcEA((Op Shr 3) And 7, Op And 7, 2);
  StoreEA(2, GetSR And $1F);
End;

Procedure IExtb;
Var N, V : LongInt;
Begin
  N := Op And 7;
  V := Sx8(R[N]);
  R[N] := V;
  FlagsLogic(V, 4);
End;

Procedure ILinkL;
Var Rg, D : LongInt;
Begin
  Rg := Op And 7;
  D := Fetch32;
  Push32(R[8 + Rg]);
  R[8 + Rg] := R[15];
  R[15] := R[15] + D;
End;

Procedure IChkL;
Var B, V : LongInt;
Begin
  B := ReadEA((Op Shr 3) And 7, Op And 7, 4);
  V := R[(Op Shr 9) And 7];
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
End;

{ produit non signe de 32 x 32 bits -> Hi:Lo }
Procedure UMul64(A, B : LongInt; Var Hi, Lo : LongInt);
Var A0, A1, B0, B1, P0, P1, P2, P3, Mid, Cy : LongInt;
Begin
  A0 := A And $FFFF; A1 := (A Shr 16) And $FFFF;
  B0 := B And $FFFF; B1 := (B Shr 16) And $FFFF;
  P0 := A0 * B0;
  P1 := A1 * B0;
  P2 := A0 * B1;
  P3 := A1 * B1;
  { Lo = P0 + (P1 + P2) shl 16 ; Hi = P3 + (P1 + P2) shr 16 + retenues }
  Mid := ((P0 Shr 16) And $FFFF) + (P1 And $FFFF) + (P2 And $FFFF);
  Lo := (P0 And $FFFF) Or (Mid Shl 16);
  Cy := (Mid Shr 16) And $FFFF;
  Hi := P3 + ((P1 Shr 16) And $FFFF) + ((P2 Shr 16) And $FFFF) + Cy;
End;

{ comparaison non signee }
Function ULess(A, B : LongInt) : Boolean;
Begin
  If (A Xor B) < 0 Then ULess := A >= 0 Else ULess := A < B;
End;

{ division non signee de Hi:Lo (64 bits) par D : quotient (32 bits), reste ;
  Faux si debordement }
Function UDiv64(Hi, Lo, D : LongInt; Var Q, Rm : LongInt) : Boolean;
Var I, Top : LongInt;
Begin
  UDiv64 := False;
  If Not ULess(Hi, D) Then Exit;
  Q := 0;
  For I := 1 To 32 Do
  Begin
    Top := Hi Shr 31;
    Hi := (Hi Shl 1) Or ((Lo Shr 31) And 1);
    Lo := Lo Shl 1;
    Q := Q Shl 1;
    If (Top <> 0) Or Not ULess(Hi, D) Then
    Begin
      Hi := Hi - D;
      Q := Q Or 1;
    End;
  End;
  Rm := Hi;
  UDiv64 := True;
End;

Procedure INeg64(Var Hi, Lo : LongInt);
Begin
  Lo := Not Lo; Hi := Not Hi;
  Lo := Lo + 1;
  If Lo = 0 Then Hi := Hi + 1;
End;

Procedure IMulL;
Var E, S, Dl, Dh, Hi, Lo, A, B : LongInt; Sg, Neg : Boolean;
Begin
  E := Fetch16;
  S := ReadEA((Op Shr 3) And 7, Op And 7, 4);
  Dl := (E Shr 12) And 7; Dh := E And 7;
  Sg := (E And $800) <> 0;
  A := R[Dl]; B := S; Neg := False;
  If Sg Then
  Begin
    If A < 0 Then Begin A := -A; Neg := Not Neg; End;
    If B < 0 Then Begin B := -B; Neg := Not Neg; End;
  End;
  UMul64(A, B, Hi, Lo);
  If Neg Then INeg64(Hi, Lo);
  R[Dl] := Lo;
  If (E And $400) <> 0 Then
  Begin
    R[Dh] := Hi;
    FN := (Hi Shr 31) And 1;
    If (Hi = 0) And (Lo = 0) Then FZ := 1 Else FZ := 0;
    FV := 0;
  End
  Else
  Begin
    FN := (Lo Shr 31) And 1;
    If Lo = 0 Then FZ := 1 Else FZ := 0;
    If Sg Then
    Begin
      If ((Lo < 0) And (Hi <> -1)) Or ((Lo >= 0) And (Hi <> 0)) Then FV := 1 Else FV := 0;
    End
    Else If Hi <> 0 Then FV := 1 Else FV := 0;
  End;
  FC := 0;
  Inc(Cyc, 40);
End;

Procedure IDivL;
Var E, S, Dq, Dr, Hi, Lo, Q, Rm, D : LongInt; Sg, NegQ, NegR : Boolean;
Begin
  E := Fetch16;
  S := ReadEA((Op Shr 3) And 7, Op And 7, 4);
  Dq := (E Shr 12) And 7; Dr := E And 7;
  Sg := (E And $800) <> 0;
  If S = 0 Then
  Begin
    FC := 0;
    Exception(5, PC);
    Exit;
  End;
  Lo := R[Dq];
  If (E And $400) <> 0 Then Hi := R[Dr]
  Else If Sg And (Lo < 0) Then Hi := -1
  Else Hi := 0;
  D := S; NegQ := False; NegR := False;
  If Sg Then
  Begin
    If Hi < 0 Then
    Begin
      INeg64(Hi, Lo);
      NegQ := True; NegR := True;
    End;
    If D < 0 Then
    Begin
      D := -D;
      NegQ := Not NegQ;
    End;
  End;
  If Not UDiv64(Hi, Lo, D, Q, Rm) Then
  Begin
    FV := 1; FC := 0;
    Exit;
  End;
  If Sg Then
  Begin
    If (Q < 0) And Not (NegQ And (Q = LongInt($80000000))) Then
    Begin
      FV := 1; FC := 0;
      Exit;
    End;
    If NegQ Then Q := -Q;
    If NegR Then Rm := -Rm;
  End;
  If Dr <> Dq Then R[Dr] := Rm;
  R[Dq] := Q;
  FN := (Q Shr 31) And 1;
  If Q = 0 Then FZ := 1 Else FZ := 0;
  FV := 0; FC := 0;
  Inc(Cyc, 76);
End;

{ BFTST, BFEXTU, BFCHG, BFEXTS, BFCLR, BFFFO, BFSET, BFINS }
Procedure IBitField;
Var E, Ofs, W, K, M, Rg, A, V, I, Fld, Bit, N, Dn : LongInt; IsReg : Boolean;
Begin
  E := Fetch16;
  K := (Op Shr 8) And 7;
  M := (Op Shr 3) And 7; Rg := Op And 7;
  If (E And $800) <> 0 Then Ofs := R[(E Shr 6) And 7] Else Ofs := (E Shr 6) And 31;
  If (E And $20) <> 0 Then W := R[E And 7] And 31 Else W := E And 31;
  If W = 0 Then W := 32;
  Dn := (E Shr 12) And 7;
  IsReg := M = 0;
  A := 0;
  If Not IsReg Then
  Begin
    CalcEA(M, Rg, 1);
    A := EaA;
    { decalage signe sur les octets }
    If Ofs >= 0 Then
    Begin
      A := A + (Ofs Shr 3);
      Ofs := Ofs And 7;
    End
    Else
    Begin
      A := A + ((Ofs - 7) Div 8);
      Ofs := Ofs And 7;
    End;
  End
  Else Ofs := Ofs And 31;
  { lecture du champ, bit a bit (du plus fort au plus faible) }
  Fld := 0;
  For I := 0 To W - 1 Do
  Begin
    N := Ofs + I;
    If IsReg Then Bit := (R[Rg] Shr (31 - (N And 31))) And 1
    Else Bit := (MRB(A + (N Shr 3)) Shr (7 - (N And 7))) And 1;
    Fld := (Fld Shl 1) Or Bit;
  End;
  FN := (Fld Shr (W - 1)) And 1;
  If Fld = 0 Then FZ := 1 Else FZ := 0;
  FV := 0; FC := 0;
  Case K Of
    0 : ;
    1 : R[Dn] := Fld;
    3 : If (FN <> 0) And (W < 32) Then R[Dn] := Fld Or (LongInt(-1) Shl W) Else R[Dn] := Fld;
    5 : Begin
          V := Ofs;
          If Not IsReg Then V := V + ((EaA - A) * -8);
          I := 0;
          While (I < W) And (((Fld Shr (W - 1 - I)) And 1) = 0) Do Inc(I);
          If (E And $800) <> 0 Then R[Dn] := R[(E Shr 6) And 7] + I Else R[Dn] := ((E Shr 6) And 31) + I;
        End;
  Else
    Begin
      { 2 BFCHG, 4 BFCLR, 6 BFSET, 7 BFINS : ecriture du champ }
      Case K Of
        2 : V := Not Fld;
        4 : V := 0;
        6 : V := -1;
      Else
        Begin
          V := R[Dn];
          If W < 32 Then V := V And ((LongInt(1) Shl W) - 1);
          FN := (V Shr (W - 1)) And 1;
          If V = 0 Then FZ := 1 Else FZ := 0;
        End;
      End;
      For I := 0 To W - 1 Do
      Begin
        N := Ofs + I;
        Bit := (V Shr (W - 1 - I)) And 1;
        If IsReg Then
        Begin
          If Bit <> 0 Then R[Rg] := R[Rg] Or (LongInt(1) Shl (31 - (N And 31)))
          Else R[Rg] := R[Rg] And Not (LongInt(1) Shl (31 - (N And 31)));
        End
        Else
        Begin
          Fld := MRB(A + (N Shr 3));
          If Bit <> 0 Then Fld := Fld Or (1 Shl (7 - (N And 7)))
          Else Fld := Fld And Not (1 Shl (7 - (N And 7)));
          MWB(A + (N Shr 3), Fld);
        End;
      End;
    End;
  End;
End;

Procedure ITrapcc;
Begin
  Case Op And 7 Of
    2 : PC := PC + 2;
    3 : PC := PC + 4;
  End;
  If CondOk((Op Shr 8) And 15) Then Exception(7, PC);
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
        If ((O And $FFF8) = $49C0) And (CpuModel >= 2) Then P := IExtb
        Else If ((O And $FFF8) = $4808) And (CpuModel >= 2) Then P := ILinkL
        Else If ((O And $1C0) = $100) And (CpuModel >= 2) Then
        Begin
          If EaData(M, Rg) Then P := IChkL;
        End
        Else If (O And $1C0) = $1C0 Then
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
                    2 : If (CpuModel >= 1) And EaDataAlt(M, Rg) Then P := IMoveFromCCR;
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
                Else If EaDataAlt(M, Rg) Then P := ITst
                Else If (CpuModel >= 2) And EaOk(M, Rg) And Not ((M = 1) And (Sm = 0)) Then P := ITst;
              End;
            $C :
              If (Sm >= 2) And ((EaCtrl(M, Rg)) Or (M = 3)) Then P := IMovemToReg
              Else If (Sm = 0) And (CpuModel >= 2) And EaData(M, Rg) Then P := IMulL
              Else If (Sm = 1) And (CpuModel >= 2) And EaData(M, Rg) Then P := IDivL;
            $E :
              Begin
                If (O And $FFF0) = $4E40 Then P := ITrap
                Else If (O And $FFF8) = $4E50 Then P := ILink
                Else If (O And $FFF8) = $4E58 Then P := IUnlk
                Else If (O And $FFF0) = $4E60 Then P := IMoveUsp
                Else If (O And $FFF8) = $4E70 Then P := IMisc4E7
                Else If (O = $4E7A) Or (O = $4E7B) Then P := IMovec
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
          If (M = 7) And (Rg >= 2) And (Rg <= 4) And (CpuModel >= 2) Then P := ITrapcc
          Else If M = 1 Then P := IDbcc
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
          If ((O And $800) = 0) And EaMemAlt(M, Rg) Then P := IShiftMem
          Else If ((O And $800) <> 0) And (CpuModel >= 2) And ((M = 0) Or EaCtrl(M, Rg)) Then P := IBitField;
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
  Op := Fetch16;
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
{ Electronique de l'Amiga : Agnus (DMA, Copper, Blitter), Denise        }
{ (plans, lutins, couleurs), Paula (interruptions, son, ports), CIA     }
{ ==================================================================== }
{ Le circuit est emule ligne par ligne : au debut de chaque ligne le
  Copper execute ses instructions jusqu'a la prochaine attente non
  satisfaite ; en fin de ligne Denise compose la ligne (plans lus en
  memoire Chip, lutins, priorites, double plan de jeu, HAM, demi-teinte)
  dans une ligne de couleurs de 12 bits, convertie dans l'image de
  l'hote (640 x 480, 8 bits) seulement si elle a change. Le Blitter fait
  son travail au moment de l'ecriture de BLTSIZE (modes surface, ligne
  et remplissage) puis leve son interruption. Paula : 4 voies de son en
  DMA (ou par AUDxDAT), interruptions des niveaux 1 a 6, ports des
  manettes et de la souris (JOYxDAT, POTGOR). Les deux CIA 8520 :
  minuteries A et B, horloges TOD, clavier (SDR), boutons de tir,
  temoin d'alimentation.

  Balayage : NTSC (262 lignes de 455 cycles, 60 Hz), PAL (312 lignes,
  50 Hz) ou "productivite" de l'ECS (525 lignes de 31 kHz, 640 x 480 sans
  entrelacement), choisi par BEAMCON0 (PAL, VARBEAMEN) comme sur l'ECS. }

Const
  { bits de INTENA / INTREQ }
  INT_TBE = $0001; INT_DSKBLK = $0002; INT_SOFT = $0004; INT_PORTS = $0008;
  INT_COPER = $0010; INT_VERTB = $0020; INT_BLIT = $0040; INT_AUD0 = $0080;
  INT_RBF = $0800; INT_DSKSYN = $1000; INT_EXTER = $2000; INT_INTEN = $4000;
  { bits de DMACON }
  DMA_AUD0 = 1; DMA_DSK = $10; DMA_SPR = $20; DMA_BLT = $40; DMA_COP = $80; DMA_BPL = $100;
  DMA_EN = $200; DMA_BLTPRI = $400;
  HostW = 640; HostH = 480;

Type
  TCia = Record
    Pra, Prb, Ddra, Ddrb : LongInt;
    Ta, TaLatch, Tb, TbLatch : LongInt;
    Cra, Crb : LongInt;
    IcrMask, IcrData : LongInt;
    Tod, TodLatch, TodAlarm : LongInt;
    TodHalt, TodLatched : Boolean;
    Sdr : LongInt;
    EAcc : LongInt;
  End;

  TSprite = Record
    Pt : LongInt;
    Pos, Ctl, DatA, DatB : LongInt;
    VStart, VStop : LongInt;
    Armed : Boolean;                    { donnees presentes : affiche }
    DmaState : LongInt;                 { 0 attend POS/CTL, 1 attend VSTART, 2 affiche, 3 fini }
  End;

  TAudio = Record
    Lc, Len, Per, Vol, Dat : LongInt;
    Pt, Cnt : LongInt;                  { pointeur et mots restants }
    Cur : LongInt;                      { mot en cours }
    Half : LongInt;                     { 0 : octet fort, 1 : octet faible, 2 : vide }
    Acc : LongInt;                      { horloges de Paula accumulees (x 1000) }
    Smp : LongInt;                      { echantillon courant (signe) }
    On : Boolean;                       { DMA en marche }
    Manual : Boolean;                   { AUDxDAT ecrit par le processeur }
  End;

Var
  DmaCon, IntEna, IntReq, AdkCon : LongInt;
  Cia : Array[0..1] Of TCia;
  { video }
  BeamMode : LongInt;                   { 0 NTSC, 1 PAL, 2 productivite }
  BeamCon0 : LongInt;
  LinesPerFrame, CycPerLine, LineNo, FrameCount : LongInt;
  Lof : LongInt;                        { trame longue (entrelacement) }
  VisFirst, VisCount : LongInt;         { lignes visibles du balayage }
  LineRate : LongInt;                   { lignes par seconde }
  { Copper }
  Cop1Lc, Cop2Lc, CopPc : LongInt;
  CopWaiting, CopDone : Boolean;
  CopWV, CopWH, CopVE, CopHE : LongInt;
  CopDanger : Boolean;
  { Denise }
  BplCon0, BplCon1, BplCon2, BplCon3 : LongInt;
  BplPt : Array[0..5] Of LongInt;
  Bpl1Mod, Bpl2Mod : LongInt;
  DiwStrt, DiwStop, DiwHigh, DdfStrt, DdfStop : LongInt;
  ColorReg : Array[0..31] Of LongInt;
  ColSum : LongInt;
  Spr : Array[0..7] Of TSprite;
  ClxDat, ClxCon : LongInt;
  { Blitter }
  BltCon0, BltCon1, BltAfwm, BltAlwm : LongInt;
  BltApt, BltBpt, BltCpt, BltDpt : LongInt;
  BltAmod, BltBmod, BltCmod, BltDmod : LongInt;
  BltAdat, BltBdat, BltCdat, BltDdat : LongInt;
  BltSizV : LongInt;
  BltZero : Boolean;
  BlitCount : LongInt;
  { Paula }
  Aud : Array[0..3] Of TAudio;
  PotGo : LongInt;
  DskPt, DskLen, DskSync : LongInt;
  SerOut : String;
  { entrees }
  Joy0Dat, Joy1Dat : LongInt;           { compteurs de la souris (port 1), manette (port 2) }
  MouseBtnL, MouseBtnR : Boolean;
  JoyPort2 : LongInt;                   { bits 0 haut, 1 bas, 2 gauche, 3 droite, 7 tir, 6 tir 2 }
  JoyPort1 : LongInt;                   { manette au port 1 (quand la souris est debranchee) }
  KbdQ : Array[0..255] Of LongInt;      { codes du clavier de l'Amiga (bit 7 : relachee) }
  KbdQh, KbdQt, KbdDelay : LongInt;
  KbdAck : Boolean;
  LedOn : Boolean;
  DiwHighOn : Boolean;
  SprStartLine : LongInt;

Procedure UpdateIrq;
Var P, L : LongInt;
Begin
  { CIA : leurs demandes vont a INTREQ (PORTS et EXTER) }
  If (Cia[0].IcrData And Cia[0].IcrMask And $1F) <> 0 Then IntReq := IntReq Or INT_PORTS;
  If (Cia[1].IcrData And Cia[1].IcrMask And $1F) <> 0 Then IntReq := IntReq Or INT_EXTER;
  L := 0;
  If (IntEna And INT_INTEN) <> 0 Then
  Begin
    P := IntReq And IntEna And $3FFF;
    If P <> 0 Then
    Begin
      If (P And $2000) <> 0 Then L := 6
      Else If (P And $1800) <> 0 Then L := 5
      Else If (P And $0780) <> 0 Then L := 4
      Else If (P And $0070) <> 0 Then L := 3
      Else If (P And $0008) <> 0 Then L := 2
      Else L := 1;
    End;
  End;
  IrqLvl := L;
End;

Procedure RaiseInt(B : LongInt);
Begin
  IntReq := IntReq Or B;
  UpdateIrq;
End;

{ ---------------------------------------------------------- CIA 8520 }

Procedure CiaIrq(N, B : LongInt);
Begin
  Cia[N].IcrData := Cia[N].IcrData Or B;
  UpdateIrq;
End;

{ T E-clocks ecoulees }
Procedure CiaTick(N, T : LongInt);
Var Un, K : LongInt;
Begin
  If T <= 0 Then Exit;
  Un := 0;
  With Cia[N] Do
  Begin
    If ((Cra And 1) <> 0) And ((Cra And $20) = 0) Then
    Begin
      Ta := Ta - T;
      While Ta < 0 Do
      Begin
        Inc(Un);
        CiaIrq(N, 1);
        If (Cra And 8) <> 0 Then
        Begin
          Cra := Cra And Not 1;
          Ta := TaLatch;
          Break;
        End;
        If TaLatch <= 0 Then K := 1 Else K := TaLatch + 1;
        Ta := Ta + K;
        If Un > 1000 Then Begin Ta := TaLatch; Break; End;
      End;
    End;
    If (Crb And 1) <> 0 Then
    Begin
      Case (Crb Shr 5) And 3 Of
        0 : K := T;
        2, 3 : K := Un;
      Else
        K := 0;
      End;
      If K > 0 Then
      Begin
        Tb := Tb - K;
        Un := 0;
        While Tb < 0 Do
        Begin
          Inc(Un);
          CiaIrq(N, 2);
          If (Crb And 8) <> 0 Then
          Begin
            Crb := Crb And Not 1;
            Tb := TbLatch;
            Break;
          End;
          If TbLatch <= 0 Then K := 1 Else K := TbLatch + 1;
          Tb := Tb + K;
          If Un > 1000 Then Begin Tb := TbLatch; Break; End;
        End;
      End;
    End;
  End;
End;

Procedure CiaTod(N : LongInt);
Begin
  With Cia[N] Do
    If Not TodHalt Then
    Begin
      Tod := (Tod + 1) And $FFFFFF;
      If Tod = TodAlarm Then CiaIrq(N, 4);
    End;
End;

Function CiaRead(A : LongInt) : LongInt;
Var N, Rg, V : LongInt;
Begin
  { CIA-A : octets impairs de BFE001 ; CIA-B : octets pairs de BFD000 }
  If (A And 1) <> 0 Then N := 0 Else N := 1;
  If (N = 0) And ((A And $FFF000) <> $BFE000) Then N := 1;
  If (N = 1) And ((A And $FFF000) <> $BFD000) Then N := 0;
  Rg := (A Shr 8) And 15;
  V := $FF;
  With Cia[N] Do
    Case Rg Of
      0 : Begin
            If N = 0 Then
            Begin
              { entrees : /FIR1 (port 2), /FIR0 (port 1, bouton gauche), /RDY, /TK0, /WPRO, /CHNG }
              V := $FC Or (Pra And 3);
              If (JoyPort2 And $80) <> 0 Then V := V And Not $80;
              If MouseBtnL Or ((JoyPort1 And $80) <> 0) Then V := V And Not $40;
              V := (V And Not Ddra) Or (Pra And Ddra);
            End
            Else V := (Pra And Ddra) Or ($FF And Not Ddra);
          End;
      1 : V := (Prb And Ddrb) Or ($FF And Not Ddrb);
      2 : V := Ddra;
      3 : V := Ddrb;
      4 : V := Ta And $FF;
      5 : V := (Ta Shr 8) And $FF;
      6 : V := Tb And $FF;
      7 : V := (Tb Shr 8) And $FF;
      8 : Begin
            If TodLatched Then V := TodLatch And $FF Else V := Tod And $FF;
            TodLatched := False;
          End;
      9 : If TodLatched Then V := (TodLatch Shr 8) And $FF Else V := (Tod Shr 8) And $FF;
      10 : Begin
             TodLatch := Tod; TodLatched := True;
             V := (Tod Shr 16) And $FF;
           End;
      12 : V := Sdr;
      13 : Begin
             V := IcrData And $1F;
             If (IcrData And IcrMask And $1F) <> 0 Then V := V Or $80;
             IcrData := 0;
             If N = 0 Then
             Begin
               { la lecture de SDR acheve un octet du clavier }
               IntReq := IntReq And Not INT_PORTS;
             End
             Else IntReq := IntReq And Not INT_EXTER;
             UpdateIrq;
           End;
      14 : V := Cra And $EF;
      15 : V := Crb And $EF;
    Else
      V := 0;
    End;
  CiaRead := V;
End;

Procedure CiaWrite(A, V : LongInt);
Var N, Rg : LongInt;
Begin
  If (A And 1) <> 0 Then N := 0 Else N := 1;
  If (N = 0) And ((A And $FFF000) <> $BFE000) Then N := 1;
  If (N = 1) And ((A And $FFF000) <> $BFD000) Then N := 0;
  Rg := (A Shr 8) And 15;
  V := V And $FF;
  With Cia[N] Do
    Case Rg Of
      0 : Begin
            Pra := V;
            If N = 0 Then LedOn := (V And 2) = 0;
          End;
      1 : Prb := V;
      2 : Ddra := V;
      3 : Ddrb := V;
      4 : TaLatch := (TaLatch And $FF00) Or V;
      5 : Begin
            TaLatch := (TaLatch And $FF) Or (V Shl 8);
            If (Cra And 1) = 0 Then Ta := TaLatch;
            If (Cra And 8) <> 0 Then
            Begin
              Ta := TaLatch;
              Cra := Cra Or 1;
            End;
          End;
      6 : TbLatch := (TbLatch And $FF00) Or V;
      7 : Begin
            TbLatch := (TbLatch And $FF) Or (V Shl 8);
            If (Crb And 1) = 0 Then Tb := TbLatch;
            If (Crb And 8) <> 0 Then
            Begin
              Tb := TbLatch;
              Crb := Crb Or 1;
            End;
          End;
      8 : If (Crb And $80) <> 0 Then TodAlarm := (TodAlarm And $FFFF00) Or V
          Else
          Begin
            Tod := (Tod And $FFFF00) Or V;
            TodHalt := False;
          End;
      9 : If (Crb And $80) <> 0 Then TodAlarm := (TodAlarm And $FF00FF) Or (V Shl 8)
          Else Tod := (Tod And $FF00FF) Or (V Shl 8);
      10 : If (Crb And $80) <> 0 Then TodAlarm := (TodAlarm And $00FFFF) Or (V Shl 16)
           Else
           Begin
             Tod := (Tod And $00FFFF) Or (V Shl 16);
             TodHalt := True;
           End;
      12 : Begin
             Sdr := V;
             If (Cra And $40) <> 0 Then CiaIrq(N, 8);
           End;
      13 : Begin
             If (V And $80) <> 0 Then IcrMask := IcrMask Or (V And $1F)
             Else IcrMask := IcrMask And Not (V And $1F);
             UpdateIrq;
           End;
      14 : Begin
             If (N = 0) And ((V And $40) <> 0) And ((Cra And $40) = 0) Then KbdAck := True;
             Cra := V And $EF;
             If (V And $10) <> 0 Then Ta := TaLatch;
           End;
      15 : Begin
             Crb := V And $EF;
             If (V And $10) <> 0 Then Tb := TbLatch;
           End;
    End;
End;

{ clavier : un code par CIA-A (registre SDR, interruption SP) }
Procedure KbdPush(Code : LongInt);
Begin
  If ((KbdQh + 1) And 255) = KbdQt Then Exit;
  KbdQ[KbdQh] := Code And $FF;
  KbdQh := (KbdQh + 1) And 255;
End;

Procedure KbdLine;
Var C : LongInt;
Begin
  If KbdDelay > 0 Then
  Begin
    Dec(KbdDelay);
    Exit;
  End;
  If KbdQh = KbdQt Then Exit;
  C := KbdQ[KbdQt];
  KbdQt := (KbdQt + 1) And 255;
  { bits envoyes 6..0 puis 7, inverses }
  Cia[0].Sdr := (Not ((C Shl 1) Or (C Shr 7))) And $FF;
  KbdAck := False;
  KbdDelay := 40;
  CiaIrq(0, 8);
End;

{ ---------------------------------------------------------- video }

Procedure BeamSetup;
Begin
  If (BeamCon0 And $80) <> 0 Then BeamMode := 2
  Else If (BeamCon0 And $20) <> 0 Then BeamMode := 1
  Else BeamMode := 0;
  Case BeamMode Of
    1 : Begin LinesPerFrame := 312; CycPerLine := 454; VisFirst := 28; VisCount := 272; LineRate := 15625; End;
    2 : Begin LinesPerFrame := 525; CycPerLine := 227; VisFirst := 44; VisCount := 480; LineRate := 31469; End;
  Else
    Begin LinesPerFrame := 262; CycPerLine := 455; VisFirst := 24; VisCount := 240; LineRate := 15734; End;
  End;
End;

Function BeamH : LongInt;
Var H : LongInt;
Begin
  H := (Cyc * 227) Div CycPerLine;
  If H > $E2 Then H := $E2;
  BeamH := H;
End;

{ ---------------------------------------------------------- Blitter }

Function Minterm(A, B, C, M : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  If (M And $80) <> 0 Then D := D Or (A And B And C);
  If (M And $40) <> 0 Then D := D Or (A And B And Not C);
  If (M And $20) <> 0 Then D := D Or (A And Not B And C);
  If (M And $10) <> 0 Then D := D Or (A And Not B And Not C);
  If (M And $08) <> 0 Then D := D Or (Not A And B And C);
  If (M And $04) <> 0 Then D := D Or (Not A And B And Not C);
  If (M And $02) <> 0 Then D := D Or (Not A And Not B And C);
  If (M And $01) <> 0 Then D := D Or (Not A And Not B And Not C);
  Minterm := D And $FFFF;
End;

Procedure BlitLine(Hgt : LongInt);
Var I, Ash, Sign, Apt, Cpt, Dpt, Nxt, Ahold, Bhold, Cdat, D, LineA, LineB, Bsh, Mt : LongInt;
    OneDot, Sing, UseC, UseD : Boolean;

  Procedure IncX;
  Begin
    Inc(Ash);
    If Ash = 16 Then
    Begin
      Ash := 0;
      Nxt := Nxt + 2;
    End;
  End;

  Procedure DecX;
  Begin
    Dec(Ash);
    If Ash < 0 Then
    Begin
      Ash := 15;
      Nxt := Nxt - 2;
    End;
  End;

  Procedure IncY;
  Begin
    Nxt := Nxt + BltCmod;
    OneDot := False;
  End;

  Procedure DecY;
  Begin
    Nxt := Nxt - BltCmod;
    OneDot := False;
  End;

Begin
  Ash := (BltCon0 Shr 12) And 15;
  Bsh := (BltCon1 Shr 12) And 15;
  Mt := BltCon0 And $FF;
  Sign := (BltCon1 Shr 6) And 1;
  Apt := Sx16(BltApt);
  Cpt := BltCpt; Dpt := BltDpt; Nxt := Cpt;
  LineA := BltAdat;
  LineB := ((BltBdat Shr Bsh) Or (BltBdat Shl (16 - Bsh))) And $FFFF;
  Sing := (BltCon1 And 2) <> 0;
  UseC := (BltCon0 And $200) <> 0;
  UseD := (BltCon0 And $100) <> 0;
  OneDot := False;
  BltZero := True;
  For I := 1 To Hgt Do
  Begin
    If UseC Then Cdat := ChipW(Cpt) Else Cdat := BltCdat;
    Ahold := ((LineA And BltAfwm) Shr Ash) And $FFFF;
    If Sing And OneDot Then Ahold := 0;
    OneDot := True;
    If (LineB And 1) <> 0 Then Bhold := $FFFF Else Bhold := 0;
    D := Minterm(Ahold, Bhold, Cdat, Mt);
    If D <> 0 Then BltZero := False;
    { pas suivant }
    If (BltCon0 And $800) <> 0 Then
    Begin
      If Sign <> 0 Then Apt := Sx16(Apt + Sx16(BltBmod)) Else Apt := Sx16(Apt + Sx16(BltAmod));
    End;
    Nxt := Cpt;
    If Sign = 0 Then
    Begin
      If (BltCon1 And $10) <> 0 Then
      Begin
        If (BltCon1 And 8) <> 0 Then DecY Else IncY;
      End
      Else
      Begin
        If (BltCon1 And 8) <> 0 Then DecX Else IncX;
      End;
    End;
    If (BltCon1 And $10) <> 0 Then
    Begin
      If (BltCon1 And 4) <> 0 Then DecX Else IncX;
    End
    Else
    Begin
      If (BltCon1 And 4) <> 0 Then DecY Else IncY;
    End;
    If Apt < 0 Then Sign := 1 Else Sign := 0;
    LineB := ((LineB Shl 1) Or (LineB Shr 15)) And $FFFF;
    If UseD Then ChipWW(Dpt, D);
    BltDdat := D;
    Dpt := Cpt;
    Cpt := Nxt;
  End;
  BltApt := Apt And $FFFF;
  BltCpt := Cpt; BltDpt := Dpt;
  BltCon0 := (BltCon0 And $0FFF) Or (Ash Shl 12);
  If Sign <> 0 Then BltCon1 := BltCon1 Or $40 Else BltCon1 := BltCon1 And Not $40;
End;

Procedure DoBlit(Hgt, Wid : LongInt);
Var X, Y, A, B, C, D, Am, OldA, OldB, Ash, Bsh, Mt, Inc2, Fc, Fci, K, Bit, Res : LongInt;
    UseA, UseB, UseC, UseD, Desc, Fill, Efe : Boolean;
Begin
  Inc(BlitCount);
  If (BltCon1 And 1) <> 0 Then
  Begin
    BlitLine(Hgt);
    RaiseInt(INT_BLIT);
    Exit;
  End;
  UseA := (BltCon0 And $800) <> 0; UseB := (BltCon0 And $400) <> 0;
  UseC := (BltCon0 And $200) <> 0; UseD := (BltCon0 And $100) <> 0;
  Ash := (BltCon0 Shr 12) And 15; Bsh := (BltCon1 Shr 12) And 15;
  Mt := BltCon0 And $FF;
  Desc := (BltCon1 And 2) <> 0;
  Efe := (BltCon1 And $10) <> 0;
  Fill := ((BltCon1 And 8) <> 0) Or Efe;
  Fci := (BltCon1 Shr 2) And 1;
  If Desc Then Inc2 := -2 Else Inc2 := 2;
  BltZero := True;
  OldA := 0; OldB := 0;
  For Y := 0 To Hgt - 1 Do
  Begin
    Fc := Fci;
    For X := 0 To Wid - 1 Do
    Begin
      If UseA Then
      Begin
        BltAdat := ChipW(BltApt);
        BltApt := BltApt + Inc2;
      End;
      Am := BltAdat;
      If X = 0 Then Am := Am And BltAfwm;
      If X = Wid - 1 Then Am := Am And BltAlwm;
      If Desc Then A := ((Am Shl Ash) Or (OldA Shr (16 - Ash))) And $FFFF
      Else A := ((OldA Shl (16 - Ash)) Or (Am Shr Ash)) And $FFFF;
      If Ash = 0 Then A := Am;
      OldA := Am;
      If UseB Then
      Begin
        BltBdat := ChipW(BltBpt);
        BltBpt := BltBpt + Inc2;
      End;
      If Bsh = 0 Then B := BltBdat
      Else If Desc Then B := ((BltBdat Shl Bsh) Or (OldB Shr (16 - Bsh))) And $FFFF
      Else B := ((OldB Shl (16 - Bsh)) Or (BltBdat Shr Bsh)) And $FFFF;
      OldB := BltBdat;
      If UseC Then
      Begin
        BltCdat := ChipW(BltCpt);
        BltCpt := BltCpt + Inc2;
      End;
      C := BltCdat;
      D := Minterm(A, B, C, Mt);
      If Fill Then
      Begin
        Res := 0;
        For K := 0 To 15 Do
        Begin
          Bit := (D Shr K) And 1;
          If Efe Then
          Begin
            If Bit <> 0 Then Fc := Fc Xor 1;
            Res := Res Or (Fc Shl K);
          End
          Else
          Begin
            If Bit <> 0 Then
            Begin
              Res := Res Or (1 Shl K);
              Fc := Fc Xor 1;
            End
            Else Res := Res Or (Fc Shl K);
          End;
        End;
        D := Res;
      End;
      If D <> 0 Then BltZero := False;
      BltDdat := D;
      If UseD Then
      Begin
        ChipWW(BltDpt, D);
        BltDpt := BltDpt + Inc2;
      End;
    End;
    If Desc Then
    Begin
      If UseA Then BltApt := BltApt - BltAmod;
      If UseB Then BltBpt := BltBpt - BltBmod;
      If UseC Then BltCpt := BltCpt - BltCmod;
      If UseD Then BltDpt := BltDpt - BltDmod;
    End
    Else
    Begin
      If UseA Then BltApt := BltApt + BltAmod;
      If UseB Then BltBpt := BltBpt + BltBmod;
      If UseC Then BltCpt := BltCpt + BltCmod;
      If UseD Then BltDpt := BltDpt + BltDmod;
    End;
  End;
  BltApt := BltApt And $FFFFFF; BltBpt := BltBpt And $FFFFFF;
  BltCpt := BltCpt And $FFFFFF; BltDpt := BltDpt And $FFFFFF;
  RaiseInt(INT_BLIT);
End;

{ ---------------------------------------------------------- Paula : son }

Procedure AudStart(N : LongInt);
Begin
  With Aud[N] Do
  Begin
    Pt := Lc;
    If Len = 0 Then Cnt := $10000 Else Cnt := Len;
    Half := 2;
    On := True;
    Manual := False;
  End;
  RaiseInt(INT_AUD0 Shl N);
End;

{ echantillon suivant d'une voie (octet signe) }
Procedure AudNext(N : LongInt);
Begin
  With Aud[N] Do
  Begin
    If Half >= 2 Then
    Begin
      If On Then
      Begin
        Cur := ChipW(Pt);
        Pt := Pt + 2;
        Dec(Cnt);
        If Cnt <= 0 Then
        Begin
          { fin du bloc : recharge et interruption }
          Pt := Lc;
          If Len = 0 Then Cnt := $10000 Else Cnt := Len;
          RaiseInt(INT_AUD0 Shl N);
        End;
      End
      Else If Manual Then
      Begin
        Cur := Dat;
        Manual := False;
        RaiseInt(INT_AUD0 Shl N);
      End
      Else
      Begin
        Smp := 0;
        Exit;
      End;
      Half := 0;
    End;
    If Half = 0 Then Smp := Sx8(Cur Shr 8) Else Smp := Sx8(Cur);
    Inc(Half);
  End;
End;

{ ---------------------------------------------------------- registres }

Procedure DmaChanged(Old : LongInt);
Var N, B : LongInt;
Begin
  For N := 0 To 3 Do
  Begin
    B := (DMA_AUD0 Shl N) Or DMA_EN;
    If ((DmaCon And B) = B) And ((Old And B) <> B) Then AudStart(N)
    Else If ((DmaCon And B) <> B) And ((Old And B) = B) Then Aud[N].On := False;
  End;
End;

Procedure CopJump(N : LongInt);
Begin
  If N = 1 Then CopPc := Cop1Lc Else CopPc := Cop2Lc;
  CopWaiting := False;
  CopDone := False;
End;

Procedure SprWrite(N, Rg, V : LongInt);
Begin
  With Spr[N] Do
    Case Rg Of
      0 : Begin
            Pos := V;
            VStart := ((V Shr 8) And $FF) Or ((Ctl And 4) Shl 6) Or ((Ctl And $40) Shl 3);
          End;
      1 : Begin
            Ctl := V;
            VStart := ((Pos Shr 8) And $FF) Or ((V And 4) Shl 6) Or ((V And $40) Shl 3);
            VStop := ((V Shr 8) And $FF) Or ((V And 2) Shl 7) Or ((V And $20) Shl 4);
            Armed := False;
          End;
      2 : Begin DatA := V; Armed := True; End;
      3 : DatB := V;
    End;
End;

Function CustRW(A : LongInt) : LongInt;
Var V, H, VP : LongInt;
Begin
  V := 0;
  Case A And $1FE Of
    $000 : V := BltDdat;
    $002 : Begin
             V := DmaCon And $07FF;
             If BltZero Then V := V Or $2000;
           End;
    $004 : Begin
             VP := LineNo;
             V := (Lof Shl 15) Or ((VP Shr 8) And 7);
             If BeamMode = 1 Then V := V Or $2000 Else V := V Or $3000;
           End;
    $006 : Begin
             H := BeamH;
             V := ((LineNo And $FF) Shl 8) Or H;
           End;
    $008 : V := 0;
    $00A : V := Joy0Dat And $FFFF;
    $00C : V := Joy1Dat And $FFFF;
    $00E : Begin V := ClxDat Or $8000; ClxDat := 0; End;
    $010 : V := AdkCon;
    $012, $014 : V := 0;
    $016 : Begin
             V := $FF00;
             If MouseBtnR Then V := V And Not $0400;
             If (JoyPort2 And $40) <> 0 Then V := V And Not $4000;
           End;
    $018 : V := $3000;
    $01A : V := 0;
    $01C : V := IntEna;
    $01E : V := IntReq;
    $07C : V := $FFFC;
  Else
    V := 0;
  End;
  CustRW := V And $FFFF;
End;

Procedure ColWrite(N, V : LongInt);
Begin
  V := V And $FFF;
  If ColorReg[N] <> V Then
  Begin
    ColSum := ColSum + (V - ColorReg[N]) * (N * 7 + 13);
    ColorReg[N] := V;
  End;
End;

Procedure CustWW(A, V : LongInt);
Var Rg, Old, N : LongInt;
Begin
  Rg := A And $1FE;
  V := V And $FFFF;
  Case Rg Of
    $020 : DskPt := (DskPt And $FFFF) Or ((V And $1F) Shl 16);
    $022 : DskPt := (DskPt And $1F0000) Or (V And $FFFE);
    $024 : DskLen := V;
    $02E : CopDanger := (V And 2) <> 0;
    $030 : Begin
             If (V And $FF) = 10 Then
             Begin
               If SerOut <> '' Then Log('[serie] ' + SerOut);
               SerOut := '';
             End
             Else If ((V And $FF) >= 32) And (Length(SerOut) < 200) Then SerOut := SerOut + Chr(V And $FF);
             RaiseInt(INT_TBE);
           End;
    $034 : PotGo := V;
    $040 : BltCon0 := V;
    $042 : BltCon1 := V;
    $044 : BltAfwm := V;
    $046 : BltAlwm := V;
    $048 : BltCpt := (BltCpt And $FFFF) Or ((V And $1F) Shl 16);
    $04A : BltCpt := (BltCpt And $1F0000) Or (V And $FFFE);
    $04C : BltBpt := (BltBpt And $FFFF) Or ((V And $1F) Shl 16);
    $04E : BltBpt := (BltBpt And $1F0000) Or (V And $FFFE);
    $050 : BltApt := (BltApt And $FFFF) Or ((V And $1F) Shl 16);
    $052 : BltApt := (BltApt And $1F0000) Or (V And $FFFE);
    $054 : BltDpt := (BltDpt And $FFFF) Or ((V And $1F) Shl 16);
    $056 : BltDpt := (BltDpt And $1F0000) Or (V And $FFFE);
    $058 : Begin
             N := (V Shr 6) And $3FF; If N = 0 Then N := 1024;
             Old := V And $3F; If Old = 0 Then Old := 64;
             DoBlit(N, Old);
           End;
    $05A : BltCon0 := (BltCon0 And $FF00) Or (V And $FF);
    $05C : BltSizV := V And $7FFF;
    $05E : Begin
             N := BltSizV; If N = 0 Then N := $8000;
             Old := V And $7FF; If Old = 0 Then Old := $800;
             DoBlit(N, Old);
           End;
    $060 : BltCmod := Sx16(V And $FFFE);
    $062 : BltBmod := Sx16(V And $FFFE);
    $064 : BltAmod := Sx16(V And $FFFE);
    $066 : BltDmod := Sx16(V And $FFFE);
    $070 : BltCdat := V;
    $072 : BltBdat := V;
    $074 : BltAdat := V;
    $07E : DskSync := V;
    $080 : Cop1Lc := (Cop1Lc And $FFFF) Or ((V And $1F) Shl 16);
    $082 : Cop1Lc := (Cop1Lc And $1F0000) Or (V And $FFFE);
    $084 : Cop2Lc := (Cop2Lc And $FFFF) Or ((V And $1F) Shl 16);
    $086 : Cop2Lc := (Cop2Lc And $1F0000) Or (V And $FFFE);
    $088 : CopJump(1);
    $08A : CopJump(2);
    $08E : Begin DiwStrt := V; DiwHighOn := False; End;
    $090 : Begin DiwStop := V; DiwHighOn := False; End;
    $092 : DdfStrt := V And $FC;
    $094 : DdfStop := V And $FC;
    $096 : Begin
             Old := DmaCon;
             If (V And $8000) <> 0 Then DmaCon := DmaCon Or (V And $7FF)
             Else DmaCon := DmaCon And Not (V And $7FF);
             DmaChanged(Old);
           End;
    $098 : ClxCon := V;
    $09A : Begin
             If (V And $8000) <> 0 Then IntEna := IntEna Or (V And $7FFF)
             Else IntEna := IntEna And Not (V And $7FFF);
             UpdateIrq;
           End;
    $09C : Begin
             If (V And $8000) <> 0 Then IntReq := IntReq Or (V And $7FFF)
             Else IntReq := IntReq And Not (V And $7FFF);
             UpdateIrq;
           End;
    $09E : If (V And $8000) <> 0 Then AdkCon := AdkCon Or (V And $7FFF)
           Else AdkCon := AdkCon And Not (V And $7FFF);
    $0A0..$0DE :
      Begin
        N := (Rg - $0A0) Shr 4;
        With Aud[N] Do
          Case Rg And $E Of
            0 : Lc := (Lc And $FFFF) Or ((V And $1F) Shl 16);
            2 : Lc := (Lc And $1F0000) Or (V And $FFFE);
            4 : Len := V;
            6 : Per := V;
            8 : Begin Vol := V And $7F; If Vol > 64 Then Vol := 64; End;
            $A : Begin
                   Dat := V;
                   If Not On Then Manual := True;
                 End;
          End;
      End;
    $0E0..$0F6 :
      Begin
        N := (Rg - $0E0) Shr 2;
        If (Rg And 2) = 0 Then BplPt[N] := (BplPt[N] And $FFFF) Or ((V And $1F) Shl 16)
        Else BplPt[N] := (BplPt[N] And $1F0000) Or (V And $FFFE);
      End;
    $100 : BplCon0 := V;
    $102 : BplCon1 := V;
    $104 : BplCon2 := V;
    $106 : BplCon3 := V;
    $108 : Bpl1Mod := Sx16(V And $FFFE);
    $10A : Bpl2Mod := Sx16(V And $FFFE);
    $120..$13E :
      Begin
        N := (Rg - $120) Shr 2;
        If (Rg And 2) = 0 Then Spr[N].Pt := (Spr[N].Pt And $FFFF) Or ((V And $1F) Shl 16)
        Else Spr[N].Pt := (Spr[N].Pt And $1F0000) Or (V And $FFFE);
      End;
    $140..$17E : SprWrite((Rg - $140) Shr 3, ((Rg - $140) Shr 1) And 3, V);
    $180..$1BE : ColWrite((Rg - $180) Shr 1, V);
    $1DC : Begin
             BeamCon0 := V;
             BeamSetup;
           End;
    $1E4 : Begin DiwHigh := V; DiwHighOn := True; End;
  End;
End;

{ ---------------------------------------------------------- Copper }

Function CopSatisfied(L : LongInt) : Boolean;
Var Vb, Vw, Msk : LongInt;
Begin
  Msk := CopVE Or $80;
  Vb := (L And $FF) And Msk;
  Vw := CopWV And Msk;
  If Vb > Vw Then CopSatisfied := True
  Else If Vb < Vw Then CopSatisfied := False
  Else CopSatisfied := (CopWH And CopHE) <= $E2;
End;

Procedure CopperLine(L : LongInt);
Var I1, I2, N, Rg : LongInt;
Begin
  If ((DmaCon And (DMA_COP Or DMA_EN)) <> (DMA_COP Or DMA_EN)) Or CopDone Then Exit;
  N := 0;
  While N < 600 Do
  Begin
    Inc(N);
    If CopWaiting Then
    Begin
      If Not CopSatisfied(L) Then Exit;
      CopWaiting := False;
      { attente de la fin de la ligne (ex. $FFE1) : la suite au debut de la ligne suivante }
      If ((CopWH And CopHE) >= $DE) And (((L And $FF) And (CopVE Or $80)) = (CopWV And (CopVE Or $80))) Then Exit;
    End;
    I1 := ChipW(CopPc); I2 := ChipW(CopPc + 2);
    CopPc := (CopPc + 4) And $1FFFFE;
    If (I1 And 1) = 0 Then
    Begin
      Rg := I1 And $1FE;
      If (Rg < $40) And Not (CopDanger And (Rg >= $20)) Then
      Begin
        CopDone := True;
        Exit;
      End;
      CustWW(Rg, I2);
      If (Rg = $088) Or (Rg = $08A) Then Exit;
    End
    Else
    Begin
      CopWV := (I1 Shr 8) And $FF; CopWH := I1 And $FE;
      CopVE := (I2 Shr 8) And $7F; CopHE := I2 And $FE;
      If (I2 And 1) = 0 Then
      Begin
        If (I1 = $FFFF) And (I2 = $FFFE) Then
        Begin
          CopDone := True;
          Exit;
        End;
        CopWaiting := True;
      End
      Else If CopSatisfied(L) Then CopPc := (CopPc + 4) And $1FFFFE;
    End;
  End;
End;

{ ---------------------------------------------------------- Denise : image }
{ Image de l'hote : 640 x 480 points, 8 bits, rangees du bas vers le haut.
  Les couleurs de 12 bits de l'Amiga recoivent un indice de la palette de
  l'hote a leur premiere apparition (256 au plus ; au-dela : la plus
  proche, et la palette est refaite a la trame suivante). }

Var
  OutBuf : PBytes;
  OutRgb : Array[0..255] Of LongInt;
  Col12Idx : Array[0..4095] Of LongInt;
  NPal : LongInt;
  PalOut, PalFull, ForceFull : Boolean;
  RowSig : Array[0..479] Of LongInt;
  RowDirty : Array[0..479] Of Boolean;
  DirtyY1, DirtyY2 : LongInt;
  PlW : Array[0..5, 0..127] Of LongInt;
  OddPix, EvenPix : Array[0..2063] Of Byte;
  SprCol, SprPri : Array[0..647] Of Byte;
  LineCol : Array[0..639] Of LongInt;
  ExpA, ExpB : Array[0..255] Of LongInt;
  Dpf1, Dpf2 : Array[0..63] Of Byte;
  Planar16 : Boolean;

Procedure VideoInit;
Var B, J, A, C : LongInt;
Begin
  For B := 0 To 255 Do
  Begin
    A := 0; C := 0;
    For J := 0 To 3 Do
    Begin
      A := A Or (((B Shr (7 - J)) And 1) Shl (J * 8));
      C := C Or (((B Shr (3 - J)) And 1) Shl (J * 8));
    End;
    ExpA[B] := A; ExpB[B] := C;
  End;
  For B := 0 To 63 Do
  Begin
    Dpf1[B] := (B And 1) Or ((B Shr 1) And 2) Or ((B Shr 2) And 4);
    Dpf2[B] := ((B Shr 1) And 1) Or ((B Shr 2) And 2) Or ((B Shr 3) And 4);
  End;
  If OutBuf = Nil Then OutBuf := BigMem(HostW * HostH + 64);
  FillChar(OutBuf^, HostW * HostH, 0);
  For B := 0 To 4095 Do Col12Idx[B] := -1;
  NPal := 0; PalOut := True; ForceFull := True; PalFull := False;
  For B := 0 To 479 Do RowSig[B] := -1;
End;

Function C12Rgb(C : LongInt) : LongInt;
Begin
  C12Rgb := (((C Shr 8) And 15) * $11 Shl 16) Or (((C Shr 4) And 15) * $11 Shl 8) Or ((C And 15) * $11);
End;

Function NearIdx(C : LongInt) : LongInt;
Var I, D, Best, Bd, R, G, B, X : LongInt;
Begin
  R := (C Shr 8) And 15; G := (C Shr 4) And 15; B := C And 15;
  Best := 0; Bd := 999999;
  For I := 0 To NPal - 1 Do
  Begin
    X := OutRgb[I];
    D := Sqr(R - ((X Shr 16) And 255) Div 17) * 3 + Sqr(G - ((X Shr 8) And 255) Div 17) * 4 + Sqr(B - (X And 255) Div 17) * 2;
    If D < Bd Then Begin Bd := D; Best := I; End;
  End;
  NearIdx := Best;
End;

Function ColIdx(C : LongInt) : LongInt;
Var I : LongInt;
Begin
  C := C And $FFF;
  I := Col12Idx[C];
  If I < 0 Then
  Begin
    If NPal < 256 Then
    Begin
      I := NPal; Inc(NPal);
      OutRgb[I] := C12Rgb(C);
      PalOut := True;
    End
    Else
    Begin
      I := NearIdx(C);
      PalFull := True;
    End;
    Col12Idx[C] := I;
  End;
  ColIdx := I;
End;

{ debut de trame : palette refaite si elle a deborde }
Procedure PalFrame;
Var B : LongInt;
Begin
  If PalFull Then
  Begin
    For B := 0 To 4095 Do Col12Idx[B] := -1;
    NPal := 0; PalFull := False; PalOut := True;
    ForceFull := True;
  End;
  If ForceFull Then
  Begin
    For B := 0 To 479 Do RowSig[B] := -1;
    ForceFull := False;
  End;
End;

Procedure RowsOf(L : LongInt; Var R1, R2 : LongInt);
Var I, F, Lace : LongInt;
Begin
  R1 := 0; R2 := -1;
  I := L - VisFirst;
  If (I < 0) Or (I >= VisCount) Then Exit;
  If (BplCon0 And 4) <> 0 Then Lace := 1 Else Lace := 0;
  F := 1 - Lof;
  Case BeamMode Of
    0 : If Lace <> 0 Then Begin R1 := I * 2 + F; R2 := R1; End
        Else Begin R1 := I * 2; R2 := R1 + 1; End;
    1 : If Lace <> 0 Then
        Begin
          R1 := ((I * 2 + F) * 480) Div 544; R2 := ((I * 2 + F + 1) * 480) Div 544 - 1;
        End
        Else
        Begin
          R1 := (I * 480) Div 272; R2 := ((I + 1) * 480) Div 272 - 1;
        End;
  Else
    Begin R1 := I; R2 := I; End;
  End;
  If R2 > 479 Then R2 := 479;
End;

{ lutins : DMA (mots de position, puis donnees jusqu'a VSTOP) }
Procedure SprDmaLine(L : LongInt);
Var N : LongInt;
Begin
  For N := 0 To 7 Do
    With Spr[N] Do
    Begin
      If L = SprStartLine Then DmaState := 0;
      If DmaState = 0 Then
      Begin
        SprWrite(N, 0, ChipW(Pt)); SprWrite(N, 1, ChipW(Pt + 2));
        Pt := (Pt + 4) And $1FFFFE;
        If (Pos = 0) And (Ctl = 0) Then DmaState := 3 Else DmaState := 1;
      End;
      If (DmaState = 1) And (L = VStart) Then DmaState := 2;
      If DmaState = 2 Then
      Begin
        If L >= VStop Then
        Begin
          Armed := False;
          SprWrite(N, 0, ChipW(Pt)); SprWrite(N, 1, ChipW(Pt + 2));
          Pt := (Pt + 4) And $1FFFFE;
          If (Pos = 0) And (Ctl = 0) Then DmaState := 3
          Else If L = VStart Then
          Begin
            DmaState := 2;
            DatA := ChipW(Pt); DatB := ChipW(Pt + 2); Armed := True;
            Pt := (Pt + 4) And $1FFFFE;
          End
          Else DmaState := 1;
        End
        Else
        Begin
          DatA := ChipW(Pt); DatB := ChipW(Pt + 2); Armed := True;
          Pt := (Pt + 4) And $1FFFFE;
        End;
      End
      Else If DmaState <> 2 Then Armed := False;
    End;
End;

{ lutins de la ligne dans SprCol (indice de couleur 16..31, 0 : rien) }
Function SprLine(Var Sig : LongInt) : Boolean;
Var N, H, X, B, C, Hx, K, W, Px : LongInt; Att, Any : Boolean;
Begin
  Any := False;
  For N := 0 To 7 Do
    If Spr[N].Armed And ((Spr[N].DatA Or Spr[N].DatB) <> 0) Then Any := True;
  SprLine := Any;
  If Not Any Then Exit;
  FillChar(SprCol, SizeOf(SprCol), 0);
  If BeamMode = 2 Then Px := 1 Else Px := 2;
  For N := 7 DownTo 0 Do
    With Spr[N] Do
      If Armed Then
      Begin
        Att := ((N And 1) = 1) And ((Ctl And $80) <> 0) And Spr[N - 1].Armed;
        If ((N And 1) = 0) And ((N < 7) And ((Spr[N + 1].Ctl And $80) <> 0) And Spr[N + 1].Armed) Then Continue;
        H := ((Pos And $FF) Shl 1) Or (Ctl And 1);
        Sig := Sig * 31 + H * 7 + DatA * 3 + DatB + N;
        If Att Then Sig := Sig * 17 + Spr[N - 1].DatA * 5 + Spr[N - 1].DatB;
        Hx := (H - 128) * 2;
        For B := 0 To 15 Do
        Begin
          C := ((DatA Shr (15 - B)) And 1) Or (((DatB Shr (15 - B)) And 1) Shl 1);
          If Att Then
          Begin
            C := (C Shl 2) Or ((Spr[N - 1].DatA Shr (15 - B)) And 1) Or (((Spr[N - 1].DatB Shr (15 - B)) And 1) Shl 1);
            If C <> 0 Then C := 16 + C;
          End
          Else If C <> 0 Then C := 16 + (N Shr 1) * 4 + C;
          If C <> 0 Then
            For K := 0 To Px - 1 Do
            Begin
              X := Hx + B * Px + K;
              If (X >= 0) And (X < 640) Then
              Begin
                SprCol[X] := C; SprPri[X] := N Shr 1;
              End;
            End;
        End;
      End;
End;

{ une ligne du balayage : lecture des plans, lutins, composition }
Procedure DeniseLine(L : LongInt);
Var R1, R2, Nb, P, Wd, I, W, Hires, Shres, Ddf, Vs, Ve, Hs, He, X0, D1, D2, Nat, X, N1, N2 : LongInt;
    Sig, C, Idx, Pf1, Pf2, Pri, S, Hold, Mx, K, A : LongInt;
    Fetch, Ham, Dpf, Ehb, HasSpr : Boolean; PL, PO : PLongs;
Begin
  RowsOf(L, R1, R2);
  Nb := (BplCon0 Shr 12) And 7;
  Hires := (BplCon0 Shr 15) And 1;
  Shres := (BplCon0 Shr 6) And 1;
  If Nb > 6 Then Nb := 4;
  If (Hires <> 0) And (Nb > 4) Then Nb := 4;
  If DiwHighOn Then
  Begin
    Vs := ((DiwStrt Shr 8) And $FF) Or ((DiwHigh And 7) Shl 8);
    Ve := ((DiwStop Shr 8) And $FF) Or (((DiwHigh Shr 8) And 7) Shl 8);
  End
  Else
  Begin
    Vs := (DiwStrt Shr 8) And $FF;
    Ve := ((DiwStop Shr 8) And $FF) Or (((Not DiwStop) And $8000) Shr 7);
  End;
  Fetch := ((DmaCon And (DMA_BPL Or DMA_EN)) = (DMA_BPL Or DMA_EN)) And (Nb > 0) And (L >= Vs) And (L < Ve);
  Wd := 0;
  If Fetch Then
  Begin
    Ddf := DdfStop - DdfStrt;
    If Ddf < 0 Then Ddf := 0;
    If Shres <> 0 Then Wd := (Ddf Div 8 + 1) * 4
    Else If Hires <> 0 Then Wd := (Ddf Div 8 + 1) * 2
    Else Wd := Ddf Div 8 + 1;
    If Wd > 120 Then Wd := 120;
    For P := 0 To Nb - 1 Do
    Begin
      A := BplPt[P];
      For I := 0 To Wd - 1 Do
      Begin
        PlW[P, I] := ChipW(A);
        A := A + 2;
      End;
      If (P And 1) = 0 Then A := A + Bpl1Mod Else A := A + Bpl2Mod;
      BplPt[P] := A And $1FFFFE;
    End;
  End;
  If (DmaCon And (DMA_SPR Or DMA_EN)) = (DMA_SPR Or DMA_EN) Then SprDmaLine(L);
  If R2 < R1 Then Exit;
  { signature de la ligne }
  Sig := ColSum * 7 + BplCon0 * 3 + BplCon1 * 5 + BplCon2 * 11 + DdfStrt * 13 + DiwStrt * 17 + DiwStop * 19 + R1 + ColorReg[0];
  If Fetch Then
  Begin
    For P := 0 To Nb - 1 Do
      For I := 0 To Wd - 1 Do Sig := Sig * 31 + PlW[P, I];
    Sig := Sig + Wd * 977;
  End
  Else Sig := Sig Xor $5A5A5A;
  HasSpr := SprLine(Sig);
  If (Sig = RowSig[R1]) And (RowSig[R2] = Sig) Then Exit;
  For I := R1 To R2 Do RowSig[I] := Sig;
  { plans -> points }
  Ham := ((BplCon0 And $800) <> 0) And (Nb >= 5) And (Hires = 0);
  Dpf := (BplCon0 And $400) <> 0;
  Ehb := (Nb = 6) And Not Ham And Not Dpf;
  Hs := ((DiwStrt And $FF) - 129) * 2;
  He := ((DiwStop And $FF) + 256 - 129) * 2;
  If DiwHighOn And ((DiwHigh And $2000) = 0) Then He := ((DiwStop And $FF) - 129) * 2;
  If Hs < 0 Then Hs := 0;
  If He > 640 Then He := 640;
  C := ColorReg[0];
  For X := 0 To 639 Do LineCol[X] := C;
  If Fetch Then
  Begin
    N1 := Wd * 16;
    FillChar(OddPix, N1 + 8, 0); FillChar(EvenPix, N1 + 8, 0);
    PO := PLongs(@OddPix); PL := PLongs(@EvenPix);
    For P := 0 To Nb - 1 Do
      For I := 0 To Wd - 1 Do
      Begin
        W := PlW[P, I];
        If W <> 0 Then
          If (P And 1) = 0 Then
          Begin
            PO^[I * 4] := PO^[I * 4] Or (ExpA[W Shr 8] Shl P);
            PO^[I * 4 + 1] := PO^[I * 4 + 1] Or (ExpB[W Shr 8] Shl P);
            PO^[I * 4 + 2] := PO^[I * 4 + 2] Or (ExpA[W And 255] Shl P);
            PO^[I * 4 + 3] := PO^[I * 4 + 3] Or (ExpB[W And 255] Shl P);
          End
          Else
          Begin
            PL^[I * 4] := PL^[I * 4] Or (ExpA[W Shr 8] Shl P);
            PL^[I * 4 + 1] := PL^[I * 4 + 1] Or (ExpB[W Shr 8] Shl P);
            PL^[I * 4 + 2] := PL^[I * 4 + 2] Or (ExpA[W And 255] Shl P);
            PL^[I * 4 + 3] := PL^[I * 4 + 3] Or (ExpB[W And 255] Shl P);
          End;
      End;
    If Hires <> 0 Then X0 := (DdfStrt * 2 + 9 - 129) * 2
    Else X0 := (DdfStrt * 2 + 17 - 129) * 2;
    D1 := (BplCon1 And 15) * 2; D2 := ((BplCon1 Shr 4) And 15) * 2;
    Hold := ColorReg[0];
    Pri := (BplCon2 Shr 3) And 7;
    For X := Hs To He - 1 Do
    Begin
      If Shres <> 0 Then
      Begin
        Nat := (X - X0 - D1) * 2; If (Nat >= 0) And (Nat < N1) Then Pf1 := OddPix[Nat] Else Pf1 := 0;
        Nat := (X - X0 - D2) * 2; If (Nat >= 0) And (Nat < N1) Then Pf2 := EvenPix[Nat] Else Pf2 := 0;
      End
      Else If Hires <> 0 Then
      Begin
        Nat := X - X0 - D1; If (Nat >= 0) And (Nat < N1) Then Pf1 := OddPix[Nat] Else Pf1 := 0;
        Nat := X - X0 - D2; If (Nat >= 0) And (Nat < N1) Then Pf2 := EvenPix[Nat] Else Pf2 := 0;
      End
      Else
      Begin
        Nat := X - X0 - D1; If (Nat >= 0) And (Nat < N1 * 2) Then Pf1 := OddPix[Nat Shr 1] Else Pf1 := 0;
        Nat := X - X0 - D2; If (Nat >= 0) And (Nat < N1 * 2) Then Pf2 := EvenPix[Nat Shr 1] Else Pf2 := 0;
      End;
      If Dpf Then
      Begin
        N2 := Dpf2[Pf2]; Idx := Dpf1[Pf1];
        S := 0;
        If HasSpr Then S := SprCol[X];
        If (S <> 0) And (((Idx = 0) And (N2 = 0)) Or (SprPri[X] < (BplCon2 And 7)) Or ((Idx = 0) And (SprPri[X] < Pri))) Then
          C := ColorReg[S]
        Else If (BplCon2 And $40) <> 0 Then
        Begin
          If N2 <> 0 Then C := ColorReg[8 + N2] Else If Idx <> 0 Then C := ColorReg[Idx] Else C := ColorReg[0];
        End
        Else
        Begin
          If Idx <> 0 Then C := ColorReg[Idx] Else If N2 <> 0 Then C := ColorReg[8 + N2] Else C := ColorReg[0];
        End;
      End
      Else
      Begin
        Idx := Pf1 Or Pf2;
        If Ham Then
        Begin
          K := Idx And 15;
          Case (Idx Shr 4) And 3 Of
            0 : Hold := ColorReg[K];
            1 : Hold := (Hold And $FF0) Or K;
            2 : Hold := (Hold And $0FF) Or (K Shl 8);
            3 : Hold := (Hold And $F0F) Or (K Shl 4);
          End;
          C := Hold;
        End
        Else If Idx < 32 Then C := ColorReg[Idx]
        Else C := (ColorReg[Idx - 32] Shr 1) And $777;
        If HasSpr Then
        Begin
          S := SprCol[X];
          If (S <> 0) And ((Idx = 0) Or (SprPri[X] < Pri)) Then C := ColorReg[S];
        End;
      End;
      LineCol[X] := C;
    End;
  End
  Else If HasSpr Then
    For X := Hs To He - 1 Do
      If SprCol[X] <> 0 Then LineCol[X] := ColorReg[SprCol[X]];
  { vers l'image de l'hote }
  Mx := (HostH - 1 - R1) * HostW;
  For X := 0 To 639 Do OutBuf^[Mx + X] := ColIdx(LineCol[X]);
  For I := R1 + 1 To R2 Do Move(OutBuf^[Mx], OutBuf^[(HostH - 1 - I) * HostW], HostW);
  If R1 < DirtyY1 Then DirtyY1 := R1;
  If R2 > DirtyY2 Then DirtyY2 := R2;
End;

{ rangees hors du balayage visible : fond }
Procedure BlankRows;
Var I, R1, R2, L, C, Sig : LongInt; Used : Array[0..479] Of Boolean;
Begin
  FillChar(Used, SizeOf(Used), 0);
  For L := VisFirst To VisFirst + VisCount - 1 Do
  Begin
    RowsOf(L, R1, R2);
    For I := R1 To R2 Do If (I >= 0) And (I < 480) Then Used[I] := True;
  End;
  If (BplCon0 And 4) <> 0 Then Exit;
  C := ColorReg[0];
  Sig := C * 13 + 77;
  For I := 0 To 479 Do
    If Not Used[I] And (RowSig[I] <> Sig) Then
    Begin
      RowSig[I] := Sig;
      FillChar(OutBuf^[(HostH - 1 - I) * HostW], HostW, ColIdx(C));
      If I < DirtyY1 Then DirtyY1 := I;
      If I > DirtyY2 Then DirtyY2 := I;
    End;
End;

{ ---------------------------------------------------------- Paula : sortie }

Const
  OutRate = 44100;
  RingS = 16384;
  RingBytes = RingS * 4;

Var
  SampAcc : LongInt;
  SndBufL, SndBufR : Array[0..4095] Of SmallInt;
  SndN : LongInt;
  SndFilter : Boolean;
  FiltL, FiltR : LongInt;

{ echantillons de la ligne (toujours calcules : les interruptions du son
  en dependent, meme sans sortie) }
Procedure PaulaLine;
Var N, K, V, L, R, Clk, P : LongInt;
Begin
  SampAcc := SampAcc + OutRate;
  N := SampAcc Div LineRate;
  SampAcc := SampAcc Mod LineRate;
  If BeamMode = 1 Then Clk := 80430 Else Clk := 81169;
  For K := 1 To N Do
  Begin
    For V := 0 To 3 Do
      With Aud[V] Do
        If On Or Manual Or (Half < 2) Then
        Begin
          P := Per; If P < 64 Then P := 64;
          Acc := Acc + Clk;
          While Acc >= P * 1000 Do
          Begin
            Acc := Acc - P * 1000;
            AudNext(V);
          End;
        End
        Else Smp := 0;
    L := Aud[0].Smp * Aud[0].Vol + Aud[3].Smp * Aud[3].Vol;
    R := Aud[1].Smp * Aud[1].Vol + Aud[2].Smp * Aud[2].Vol;
    If SndFilter Then
    Begin
      FiltL := (FiltL * 3 + L * 2) Div 5; FiltR := (FiltR * 3 + R * 2) Div 5;
      L := FiltL; R := FiltR;
    End;
    If SndN < 4096 Then
    Begin
      SndBufL[SndN] := L * 15 Div 8; SndBufR[SndN] := R * 15 Div 8;
      Inc(SndN);
    End;
  End;
End;

{ ==================================================================== }
{ Taches, interruptions et marche du processeur                         }
{ ==================================================================== }
{ Les taches de l'Amiga (programmes 68000) ont chacune un contexte du
  processeur garde par l'hote (TTask). L'ordonnanceur choisit la tache
  prete de plus haute priorite (tourniquet entre egales) ; une tache est
  preemptee a la fin de son quantum (2 trames) si une autre est prete,
  sauf sous Forbid. Sans tache prete, le processeur attend en superviseur
  a l'adresse RomIdle (STOP #$2000) : les interruptions sont servies.

  Les programmes integres (Workbench, Shell, Preferences...) ne sont pas
  des taches du 68000 : ce sont des automates de l'hote appeles a chaque
  trame et a chaque evenement de leurs fenetres.

  Appels de l'hote : une bibliotheque de l'Amiga a une table de sauts
  (JMP adresse.L) vers la ROM, ou chaque fonction est "F000 code ; RTS"
  (ligne F en ROM). Un appel bloquant (Wait, WaitPort, Delay, lecture
  de la console, requete de fichiers) garde le contexte de la tache (PC
  sur le RTS) et passe a une autre ; le reveil ecrit D0 dans le contexte.
  Un appel d'une routine du 68000 par l'hote (serveurs d'interruption,
  crochets) s'execute dans un niveau imbrique (RunNested) et revient par
  l'adresse RomRet. }

Type
  TCtx = Record
    R : Array[0..15] Of LongInt;
    PC, SR, OSP : LongInt;
    Stop : Boolean;
  End;

Const
  MaxLvl = 40;
  MaxTask = 96;
  TK_FREE = 0; TK_READY = 1; TK_WAIT = 2; TK_BLOCK = 3; TK_RUN = 4;
  HC_RET = $FFF0; HC_EXIT = $FFF1; HC_IRQ = $FE00; HC_EXC = $FE10;
  HC_BUILTIN = $FD00;

Type
  TTask = Record
    State : LongInt;
    Adr : LongInt;                      { structure Task / Process }
    Ctx : TCtx;
    Pri : LongInt;
    BlkD0 : LongInt;
    BlkDone : Boolean;
    IsProc : Boolean;
    Owner, OwnerId : LongInt;           { qui attend la fin : 1 Shell, 2 Workbench, 3 CreateProc }
    Seg : LongInt;                      { liste de segments a liberer (0 : aucune) }
    StackMem, StackSize : LongInt;
    Quant : LongInt;
    WaitFrames : LongInt;               { Delay / WaitTOF : trames restantes }
    Name : String[40];
    Started : LongInt;
  End;

Var
  Tk : Array[0..MaxTask - 1] Of TTask;
  CurT : LongInt;                       { tache en marche, -1 : attente }
  Resched, SwitchNow : Boolean;
  RunLevel : LongInt;
  EndLvl : Array[0..MaxLvl] Of Boolean;
  AbortAll : Boolean;
  RomIdle, RomRet, RomExit : LongInt;
  IntStub : Array[0..7] Of LongInt;
  SspTop : LongInt;
  InIrq : LongInt;
  EB : LongInt;                         { ExecBase }
  CpuMult : LongInt;                    { cycles du processeur par ligne (x CycPerLine / 4) }
  LineBudget : LongInt;
  EAcc : LongInt;
  HostAppsBusy : Boolean;
  FrameTick : LongInt;
  CallRegs : Array[0..15] Of LongInt;    { registres a la fin d'un CallCpu }

Procedure HostCall(N : LongInt); Forward;
Procedure FrameHook; Forward;
Procedure IrqDispatch(Lvl : LongInt); Forward;
Procedure TaskEnded(T, Code : LongInt); Forward;
Procedure CrashTask(Vec : LongInt); Forward;
Procedure GfxFrame; Forward;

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

{ ---------------------------------------------------------- ordonnanceur }

Function TaskOf(Adr : LongInt) : LongInt;
Var I : LongInt;
Begin
  TaskOf := -1;
  If Adr = 0 Then Exit;
  For I := 0 To MaxTask - 1 Do
    If (Tk[I].State <> TK_FREE) And (Tk[I].Adr = Adr) Then
    Begin
      TaskOf := I;
      Exit;
    End;
End;

Function CurTaskAdr : LongInt;
Begin
  If CurT >= 0 Then CurTaskAdr := Tk[CurT].Adr Else CurTaskAdr := 0;
End;

Procedure IdleCtx;
Begin
  SrS := 1;
  R[15] := SspTop; OSP := SspTop;
  SetSR($2000);
  PC := RomIdle; CpuStop := True;
  SWL(EB + 276, 0);
  SWB(EB + 294, $FF); SWB(EB + 295, $FF);
End;

Function PickTask : LongInt;
Var I, J, Best, Bp : LongInt;
Begin
  Best := -1; Bp := -9999;
  For J := 1 To MaxTask Do
  Begin
    I := (CurT + J + MaxTask) Mod MaxTask;
    If ((Tk[I].State = TK_READY) Or (Tk[I].State = TK_RUN)) And (Tk[I].Pri > Bp) Then
    Begin
      Best := I; Bp := Tk[I].Pri;
    End;
  End;
  PickTask := Best;
End;

{ change de tache ; Keep : le contexte courant est garde (sinon : fini) }
Procedure DoSwitch(Keep : Boolean);
Var N, A : LongInt;
Begin
  If (CurT >= 0) And Keep Then
  Begin
    CtxSave(Tk[CurT].Ctx);
    A := Tk[CurT].Adr;
    SWB(A + 16, SRB(EB + 294)); SWB(A + 17, SRB(EB + 295));
    SWL(A + 54, GetUSP);
    If Tk[CurT].State = TK_RUN Then Tk[CurT].State := TK_READY;
  End;
  Resched := False; SwitchNow := False;
  N := PickTask;
  If N < 0 Then
  Begin
    CurT := -1;
    IdleCtx;
    Exit;
  End;
  CurT := N;
  Tk[N].State := TK_RUN;
  Tk[N].Quant := 2;
  CtxLoad(Tk[N].Ctx);
  If SrS = 0 Then OSP := SspTop;
  A := Tk[N].Adr;
  SWL(EB + 276, A);
  SWB(A + 15, 2);
  SWB(EB + 294, SRB(A + 16)); SWB(EB + 295, SRB(A + 17));
  { Disable() de la tache : INTEN suit son compteur }
  If SRBs(EB + 294) >= 0 Then IntEna := IntEna And Not INT_INTEN
  Else IntEna := IntEna Or INT_INTEN;
  UpdateIrq;
  Inc(Tk[N].Started);
  SWL(EB + 284, SRL(EB + 284) + 1);
End;

{ peut-on changer de tache maintenant ? }
Function CanSwitch : Boolean;
Begin
  If RunLevel <> 0 Then CanSwitch := False
  Else If CurT < 0 Then CanSwitch := CpuStop Or ((PC >= RomIdle) And (PC < RomIdle + 8))
  Else CanSwitch := (SrS = 0) And (SRBs(EB + 295) < 0);
End;

Procedure WakeTask(T : LongInt);
Begin
  If (T < 0) Or (Tk[T].State = TK_FREE) Then Exit;
  If (Tk[T].State = TK_WAIT) Or (Tk[T].State = TK_BLOCK) Then
  Begin
    Tk[T].BlkDone := True;
    Tk[T].State := TK_READY;
    SWB(Tk[T].Adr + 15, 3);
    If (CurT < 0) Or (Tk[T].Pri > Tk[CurT].Pri) Then Resched := True;
  End;
End;

{ Signal() : reveille la tache si elle attend un de ces signaux (elle
  refait alors son appel Wait, qui prend les signaux) }
Procedure SignalTask(TA, Sigs : LongInt);
Var T, Rc : LongInt;
Begin
  If TA = 0 Then Exit;
  Rc := SRL(TA + 26) Or Sigs;
  SWL(TA + 26, Rc);
  T := TaskOf(TA);
  If T < 0 Then Exit;
  If (Tk[T].State = TK_WAIT) And ((Rc And SRL(TA + 22)) <> 0) Then WakeTask(T);
End;

Procedure RunLine; Forward;

{ attente sur place (hors d'une tache, ou dans un niveau imbrique) : une
  ligne de l'emulation, processeur arrete ; les interruptions du systeme
  sont servies par l'hote }
Procedure SpinLine;
Var C : TCtx; L : LongInt;
Begin
  CtxSave(C);
  L := IrqLvl;
  If (L > 0) And (L > (C.SR Shr 8) And 7) And (MRL(Vbr + (24 + L) * 4) = IntStub[L]) Then IrqDispatch(L);
  SetSR(GetSR Or $0700);
  CpuStop := True;
  RunLine;
  CtxLoad(C);
End;

{ appel bloquant : la tache courante attend (Kind = TK_WAIT : signaux
  Mask ; TK_BLOCK : WakeTask de l'hote) puis REFAIT l'appel (PC remis
  sur l'instruction F000). Renvoie True si l'appelant doit verifier a
  nouveau sa condition tout de suite (attente sur place d'une ligne),
  False si la tache est suspendue (l'appelant revient sans rien changer). }
Function BlockRetry(Kind, Mask : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := CurT;
  If (T >= 0) And (RunLevel = 0) And (SrS = 0) Then
  Begin
    Tk[T].BlkDone := False;
    Tk[T].State := Kind;
    If Kind = TK_WAIT Then
    Begin
      SWL(Tk[T].Adr + 22, Mask);
      SWB(Tk[T].Adr + 15, 4);
    End;
    PC := OpPC;
    SwitchNow := True;
    BlockRetry := False;
    Exit;
  End;
  If AbortAll Then
  Begin
    BlockRetry := False;
    Exit;
  End;
  SpinLine;
  BlockRetry := True;
End;

{ ---------------------------------------------------------- interruptions }

Procedure TakeIrq;
Var L, V : LongInt;
Begin
  L := IrqLvl;
  V := MRL(Vbr + (24 + L) * 4);
  If V = IntStub[L] Then
  Begin
    { gestionnaire du systeme : appele directement }
    IrqDispatch(L);
    Exit;
  End;
  Exception(24 + L, PC);
  SrIpl := L;
  Inc(Cyc, 18);
End;

{ fin de ligne : image, son, CIA, clavier ; fin de trame }
Procedure LineEnd;
Var E : LongInt;
Begin
  DeniseLine(LineNo);
  PaulaLine;
  EAcc := EAcc + CycPerLine;
  E := EAcc Div 10;
  EAcc := EAcc Mod 10;
  CiaTick(0, E);
  CiaTick(1, E);
  CiaTod(1);
  KbdLine;
  Inc(LineNo);
  If LineNo >= LinesPerFrame + Lof Then
  Begin
    LineNo := 0;
    Inc(FrameCount);
    If (BplCon0 And 4) <> 0 Then Lof := 1 - Lof Else Lof := 1;
    CiaTod(0);
    BlankRows;
    PalFrame;
    GfxFrame;
    CopJump(1);
    RaiseInt(INT_VERTB);
    FrameHook;
  End;
  CopperLine(LineNo);
End;

{ une ligne d'instructions }
Procedure RunLine;
Var N : LongInt;
Begin
  { cycles du processeur par ligne : 68000 a 7 MHz ; le 68020 (14 MHz,
    cache) en fait environ trois fois plus }
  LineBudget := CycPerLine;
  If CpuModel = 2 Then LineBudget := CycPerLine * 3;
  If LineBudget < 100 Then LineBudget := 454;
  While Cyc < LineBudget Do
  Begin
    If IrqLvl > SrIpl Then TakeIrq;
    If CpuStop Or CpuHalt Then
    Begin
      Cyc := LineBudget;
      Break;
    End;
    CpuStep;
    If HostOp >= 0 Then
    Begin
      N := HostOp; HostOp := -1;
      HostCall(N);
      If SwitchNow And (RunLevel = 0) Then DoSwitch(CurT >= 0);
      If EndLvl[RunLevel] Or AbortAll Then Exit;
    End;
    If Resched And CanSwitch Then DoSwitch(True);
  End;
  If Resched And CanSwitch Then DoSwitch(True);
  If Cyc >= LineBudget Then
  Begin
    Cyc := Cyc - LineBudget;
    If Cyc > LineBudget Then Cyc := 0;
    LineEnd;
  End;
End;

{ execute le processeur jusqu'a la fin du niveau courant }
Procedure RunNested;
Var Me : LongInt;
Begin
  Inc(RunLevel);
  Me := RunLevel;
  EndLvl[Me] := False;
  While Not EndLvl[Me] And Not AbortAll Do
  Begin
    RunLine;
    If CpuHalt Then EndLvl[Me] := True;
  End;
  EndLvl[Me] := False;
  Dec(RunLevel);
End;

{ appel d'une routine du 68000 depuis l'hote ; revient par RomRet.
  Sup : en superviseur, niveau d'interruption Ipl }
Function CallCpuX(Adr, Ipl : LongInt; Sup : Boolean) : LongInt;
Var C : TCtx; Sv : Boolean; Rv, Me2 : LongInt;
Begin
  CallCpuX := 0;
  If (Adr = 0) Or AbortAll Or (RunLevel >= MaxLvl - 1) Then Exit;
  CtxSave(C);
  If Sup Then SetSR($2000 Or (Ipl Shl 8))
  Else If SrS = 0 Then R[15] := (R[15] - 16) And Not 3;
  If Sup And (R[15] = SspTop) Then R[15] := SspTop - 16;
  R[15] := (R[15] - 64) And Not 3;
  Push32(RomRet);
  PC := Adr;
  CpuStop := False;
  Sv := CpuHalt;
  RunNested;
  Rv := R[0];
  For Me2 := 0 To 15 Do CallRegs[Me2] := R[Me2];
  If CpuHalt And Not Sv Then
  Begin
    Log('Routine 68000 a ' + HexL(Adr) + ' : ' + CpuMsg);
    CpuHalt := False;
  End;
  CtxLoad(C);
  CallCpuX := Rv;
End;

Function CallCpu(Adr : LongInt) : LongInt;
Begin
  CallCpu := CallCpuX(Adr, 0, False);
End;

{ ---------------------------------------------------------- ROM }

Var
  RomPtr : LongInt;

Procedure RomPutW(V : LongInt);
Begin
  RomW(RomPtr, V);
  RomPtr := RomPtr + 2;
End;

{ adresse en ROM de la fonction K de la bibliotheque L }
Function LibStub(L, K : LongInt) : LongInt;
Begin
  LibStub := $F90000 + (L * 256 + K) * 6;
End;

Procedure RomBuild;
Var L, K, A, I : LongInt;
Begin
  FillChar(Rom^, RomSize, 0);
  RomPtr := RomBase + $100;
  RomIdle := RomPtr;
  RomPutW($4E72); RomPutW($2000);            { STOP #$2000 }
  RomPutW($60FA);                           { BRA.S RomIdle }
  RomPutW($4E71);
  RomRet := RomPtr;
  RomPutW($F000); RomPutW(HC_RET); RomPutW($60F8);
  RomPutW($4E71);
  RomExit := RomPtr;
  RomPutW($F000); RomPutW(HC_EXIT); RomPutW($60F8);
  RomPutW($4E71);
  For I := 1 To 7 Do
  Begin
    IntStub[I] := RomPtr;
    RomPutW($F000); RomPutW(HC_IRQ + I); RomPutW($4E73);
  End;
  IntStub[0] := 0;
  RomPtr := RomBase + $400;
  For I := 2 To 47 Do
  Begin
    RomPutW($F000); RomPutW(HC_EXC + I); RomPutW($4E73);
  End;
  { appels des bibliotheques }
  For L := 0 To 63 Do
    For K := 0 To 255 Do
    Begin
      A := LibStub(L, K);
      RomW(A, $F000); RomW(A + 2, (L Shl 8) Or K); RomW(A + 4, $4E75);
    End;
End;

Function ExcStub(V : LongInt) : LongInt;
Begin
  ExcStub := RomBase + $400 + (V - 2) * 6;
End;

{ vecteurs de la table des exceptions (adresse 0) }
Procedure VectorsInit;
Var I : LongInt;
Begin
  SWL(0, 0);
  For I := 2 To 47 Do SWL(I * 4, ExcStub(I));
  For I := 1 To 7 Do SWL((24 + I) * 4, IntStub[I]);
  SWL(24 * 4, ExcStub(24));
  For I := 48 To 63 Do SWL(I * 4, ExcStub(4));
End;

{ ==================================================================== }
{ exec.library                                                          }
{ ==================================================================== }
{ Structures en memoire de l'Amiga comme sur la vraie machine (ExecBase,
  listes, ports, messages, taches, bibliotheques) ; la memoire libre est
  tenue par l'hote (listes de blocs libres, Chip et Fast). }

Const
  MEMF_PUBLIC = 1; MEMF_CHIP = 2; MEMF_FAST = 4; MEMF_CLEAR = $10000;
  MEMF_LARGEST = $20000; MEMF_REVERSE = $40000; MEMF_TOTAL = $80000;
  NT_TASK = 1; NT_INTERRUPT = 2; NT_DEVICE = 3; NT_MSGPORT = 4; NT_MESSAGE = 5;
  NT_FREEMSG = 6; NT_REPLYMSG = 7; NT_RESOURCE = 8; NT_LIBRARY = 9; NT_MEMORY = 10;
  NT_SOFTINT = 11; NT_PROCESS = 13; NT_SEMAPHORE = 15;
  MaxFree = 6000;
  { bibliotheques, peripheriques et ressources de l'hote }
  LB_EXEC = 1; LB_DOS = 2; LB_GFX = 3; LB_INT = 4; LB_LAYERS = 5; LB_GT = 6; LB_ASL = 7;
  LB_ICON = 8; LB_WB = 9; LB_UTIL = 10; LB_DFONT = 11; LB_KEYMAP = 12; LB_FFP = 13;
  LB_FFPT = 14; LB_DBAS = 15; LB_DTRANS = 16; LB_SBAS = 17; LB_STRANS = 18;
  LB_LOCALE = 19; LB_CX = 20; LB_EXPANS = 21; LB_IFF = 22; LB_REXX = 23;
  LB_DT = 24; LB_TRANSL = 25; LB_LOWLEVEL = 26;
  DV_TIMER = 32; DV_CON = 33; DV_INPUT = 34; DV_KBD = 35; DV_GAME = 36; DV_TD = 37;
  DV_AUDIO = 38; DV_SERIAL = 39; DV_PAR = 40; DV_PRT = 41; DV_CLIP = 42; DV_NARR = 43;
  RS_CIAA = 48; RS_CIAB = 49; RS_POTGO = 50; RS_MISC = 51; RS_DISK = 52; RS_FS = 53;
  RS_BATT = 54;

Type
  TFreeList = Record
    A, S : Array[0..MaxFree - 1] Of LongInt;
    N : LongInt;
    Lo, Hi : LongInt;
  End;

Var
  FreeChip, FreeFast : TFreeList;
  LibBase : Array[0..63] Of LongInt;
  LibNameS : Array[0..63] Of String[32];
  LibNVec : Array[0..63] Of LongInt;
  LibOpen : Array[0..63] Of Boolean;
  IntSrv : Array[0..15, 0..15] Of LongInt;   { serveurs (structures Interrupt) par bit }
  IntSrvN : Array[0..15] Of LongInt;
  IntHand : Array[0..15] Of LongInt;         { gestionnaires (SetIntVector) }
  Pools : Array[0..2047] Of LongInt;         { (pool, bloc) des AllocPooled }
  PoolsN : LongInt;
  HostPort : Array[0..63] Of LongInt;        { ports de l'hote : messages remis a l'hote }
  HostPortN : LongInt;
  WarmReset : Boolean;

{ ---------------------------------------------------------- listes }

Procedure NewList(L : LongInt);
Begin
  SWL(L, L + 4); SWL(L + 4, 0); SWL(L + 8, L);
End;

Function ListEmpty(L : LongInt) : Boolean;
Begin
  ListEmpty := SRL(L + 8) = L;
End;

Procedure AddHeadL(L, N : LongInt);
Var H : LongInt;
Begin
  H := SRL(L);
  SWL(N, H); SWL(N + 4, L);
  SWL(H + 4, N); SWL(L, N);
End;

Procedure AddTailL(L, N : LongInt);
Var P : LongInt;
Begin
  P := SRL(L + 8);
  SWL(N, L + 4); SWL(N + 4, P);
  SWL(P, N); SWL(L + 8, N);
End;

Procedure RemoveL(N : LongInt);
Var S, P : LongInt;
Begin
  S := SRL(N); P := SRL(N + 4);
  If (S = 0) Or (P = 0) Then Exit;
  SWL(P, S); SWL(S + 4, P);
End;

Function RemHeadL(L : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := SRL(L);
  If SRL(N) = 0 Then
  Begin
    RemHeadL := 0;
    Exit;
  End;
  RemoveL(N);
  RemHeadL := N;
End;

Function RemTailL(L : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := SRL(L + 8);
  If N = L Then
  Begin
    RemTailL := 0;
    Exit;
  End;
  RemoveL(N);
  RemTailL := N;
End;

Procedure InsertL(L, N, Pred : LongInt);
Var S : LongInt;
Begin
  If Pred = 0 Then
  Begin
    AddHeadL(L, N);
    Exit;
  End;
  S := SRL(Pred);
  If S = 0 Then
  Begin
    AddTailL(L, N);
    Exit;
  End;
  SWL(N, S); SWL(N + 4, Pred);
  SWL(S + 4, N); SWL(Pred, N);
End;

Procedure EnqueueL(L, N : LongInt);
Var P, X : LongInt;
Begin
  P := SRBs(N + 9);
  X := SRL(L);
  While SRL(X) <> 0 Do
  Begin
    If SRBs(X + 9) < P Then
    Begin
      InsertL(L, N, SRL(X + 4));
      Exit;
    End;
    X := SRL(X);
  End;
  AddTailL(L, N);
End;

Function SameName(A : LongInt; S : String) : Boolean;
Begin
  SameName := (A <> 0) And (SGetZ(A, 80) = S);
End;

Function FindNameL(L : LongInt; S : String) : LongInt;
Var X : LongInt;
Begin
  FindNameL := 0;
  X := SRL(L);
  While (X <> 0) And (SRL(X) <> 0) Do
  Begin
    If SameName(SRL(X + 10), S) Then
    Begin
      FindNameL := X;
      Exit;
    End;
    X := SRL(X);
  End;
End;

{ ---------------------------------------------------------- memoire }

Procedure FlInit(Var F : TFreeList; Lo, Hi : LongInt);
Begin
  F.N := 0; F.Lo := Lo; F.Hi := Hi;
  If Hi > Lo Then
  Begin
    F.A[0] := Lo; F.S[0] := Hi - Lo; F.N := 1;
  End;
End;

Function FlAlloc(Var F : TFreeList; Size : LongInt; Rev : Boolean) : LongInt;
Var I, A, J : LongInt;
Begin
  FlAlloc := 0;
  If Rev Then
  Begin
    For I := F.N - 1 DownTo 0 Do
      If F.S[I] >= Size Then
      Begin
        F.S[I] := F.S[I] - Size;
        FlAlloc := F.A[I] + F.S[I];
        If F.S[I] = 0 Then
        Begin
          For J := I To F.N - 2 Do Begin F.A[J] := F.A[J + 1]; F.S[J] := F.S[J + 1]; End;
          Dec(F.N);
        End;
        Exit;
      End;
  End
  Else
    For I := 0 To F.N - 1 Do
      If F.S[I] >= Size Then
      Begin
        A := F.A[I];
        F.A[I] := A + Size; F.S[I] := F.S[I] - Size;
        If F.S[I] = 0 Then
        Begin
          For J := I To F.N - 2 Do Begin F.A[J] := F.A[J + 1]; F.S[J] := F.S[J + 1]; End;
          Dec(F.N);
        End;
        FlAlloc := A;
        Exit;
      End;
End;

Procedure FlFree(Var F : TFreeList; A, Size : LongInt);
Var I, J : LongInt;
Begin
  I := 0;
  While (I < F.N) And (F.A[I] < A) Do Inc(I);
  { refus des doubles liberations evidentes }
  If (I < F.N) And (A + Size > F.A[I]) Then Exit;
  If (I > 0) And (F.A[I - 1] + F.S[I - 1] > A) Then Exit;
  If (I > 0) And (F.A[I - 1] + F.S[I - 1] = A) Then
  Begin
    F.S[I - 1] := F.S[I - 1] + Size;
    If (I < F.N) And (F.A[I - 1] + F.S[I - 1] = F.A[I]) Then
    Begin
      F.S[I - 1] := F.S[I - 1] + F.S[I];
      For J := I To F.N - 2 Do Begin F.A[J] := F.A[J + 1]; F.S[J] := F.S[J + 1]; End;
      Dec(F.N);
    End;
    Exit;
  End;
  If (I < F.N) And (A + Size = F.A[I]) Then
  Begin
    F.A[I] := A; F.S[I] := F.S[I] + Size;
    Exit;
  End;
  If F.N >= MaxFree Then Exit;
  For J := F.N DownTo I + 1 Do Begin F.A[J] := F.A[J - 1]; F.S[J] := F.S[J - 1]; End;
  F.A[I] := A; F.S[I] := Size;
  Inc(F.N);
End;

Function FlAvail(Var F : TFreeList; Largest : Boolean) : LongInt;
Var I, T : LongInt;
Begin
  T := 0;
  For I := 0 To F.N - 1 Do
    If Largest Then Begin If F.S[I] > T Then T := F.S[I]; End
    Else T := T + F.S[I];
  FlAvail := T;
End;

Function AllocMemX(Size, Req : LongInt) : LongInt;
Var A : LongInt; Rev : Boolean;
Begin
  AllocMemX := 0;
  If (Size <= 0) Or (Size > $1000000) Then Exit;
  Size := (Size + 7) And Not 7;
  Rev := (Req And MEMF_REVERSE) <> 0;
  A := 0;
  If (Req And MEMF_CHIP) = 0 Then A := FlAlloc(FreeFast, Size, Rev);
  If (A = 0) And ((Req And MEMF_FAST) = 0) Then A := FlAlloc(FreeChip, Size, Rev);
  If (A <> 0) And ((Req And MEMF_CLEAR) <> 0) Then FillChar(Mem^[A], Size, 0);
  AllocMemX := A;
End;

Procedure FreeMemX(A, Size : LongInt);
Begin
  If (A = 0) Or (Size <= 0) Then Exit;
  Size := (Size + 7) And Not 7;
  A := A And Not 7;
  If (A >= FreeFast.Lo) And (A < FreeFast.Hi) Then FlFree(FreeFast, A, Size)
  Else If (A >= FreeChip.Lo) And (A < FreeChip.Hi) Then FlFree(FreeChip, A, Size);
End;

Function AllocVecX(Size, Req : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(Size + 8, Req);
  If A <> 0 Then
  Begin
    SWL(A, Size + 8);
    A := A + 8;
  End;
  AllocVecX := A;
End;

Procedure FreeVecX(A : LongInt);
Begin
  If A = 0 Then Exit;
  FreeMemX(A - 8, SRL(A - 8));
End;

Function AvailMemX(Req : LongInt) : LongInt;
Var T : LongInt; Lg : Boolean;
Begin
  Lg := (Req And MEMF_LARGEST) <> 0;
  T := 0;
  If (Req And MEMF_TOTAL) <> 0 Then
  Begin
    If (Req And MEMF_FAST) = 0 Then T := T + ChipSize;
    If (Req And MEMF_CHIP) = 0 Then T := T + FastSize;
  End
  Else
  Begin
    If (Req And MEMF_FAST) = 0 Then T := FlAvail(FreeChip, Lg);
    If (Req And MEMF_CHIP) = 0 Then
      If Lg Then T := MaxL(T, FlAvail(FreeFast, True)) Else T := T + FlAvail(FreeFast, False);
  End;
  AvailMemX := T;
End;

Function TypeOfMemX(A : LongInt) : LongInt;
Begin
  If (A >= 0) And (A < ChipSize) Then TypeOfMemX := MEMF_CHIP Or MEMF_PUBLIC
  Else If (A >= FastBase) And (A < FastBase + FastSize) Then TypeOfMemX := MEMF_FAST Or MEMF_PUBLIC
  Else TypeOfMemX := 0;
End;

{ chaine C dans la memoire de l'Amiga (allouee) }
Function NewStr(S : String) : LongInt;
Var A : LongInt;
Begin
  A := AllocVecX(Length(S) + 1, MEMF_PUBLIC);
  If A <> 0 Then SPutZ(A, S);
  NewStr := A;
End;

{ ---------------------------------------------------------- bibliotheques }

{ cree une bibliotheque de l'hote : NV fonctions (table de sauts), Pos
  octets de donnees ; liste : LibList, DeviceList ou ResourceList }
Function MakeHostLib(L : LongInt; Name : String; NV, Pos, Ver, Kind : LongInt) : LongInt;
Var Neg, A, B, K, Lst : LongInt;
Begin
  Neg := ((NV * 6) + 3) And Not 3;
  A := AllocMemX(Neg + Pos, MEMF_PUBLIC Or MEMF_CLEAR Or MEMF_CHIP);
  B := A + Neg;
  For K := 1 To NV Do
  Begin
    SWW(B - K * 6, $4EF9);
    SWL(B - K * 6 + 2, LibStub(L, K));
  End;
  SWB(B + 8, Kind);
  SWL(B + 10, NewStr(Name));
  SWB(B + 14, 6);                         { LIBF_SUMUSED | LIBF_CHANGED }
  SWW(B + 16, Neg); SWW(B + 18, Pos);
  SWW(B + 20, Ver); SWW(B + 22, 0);
  SWL(B + 24, NewStr(Name + ' 40.1 (20.12.2026)'));
  LibBase[L] := B; LibNameS[L] := Name; LibNVec[L] := NV;
  If Kind = NT_DEVICE Then Lst := EB + 350
  Else If Kind = NT_RESOURCE Then Lst := EB + 336
  Else Lst := EB + 378;
  If EB <> 0 Then AddTailL(Lst, B);
  MakeHostLib := B;
End;

{ ---------------------------------------------------------- ports }

Function IsHostPort(P : LongInt) : LongInt;
Var I : LongInt;
Begin
  IsHostPort := -1;
  For I := 0 To HostPortN - 1 Do
    If HostPort[I] = P Then
    Begin
      IsHostPort := I;
      Exit;
    End;
End;

Procedure HostPortMsg(Id, Port, Msg : LongInt); Forward;

Procedure PutMsgX(Port, Msg : LongInt; Typ : LongInt);
Var H, F : LongInt;
Begin
  If (Port = 0) Or (Msg = 0) Then Exit;
  SWB(Msg + 8, Typ);
  H := IsHostPort(Port);
  If H >= 0 Then
  Begin
    HostPortMsg(H, Port, Msg);
    Exit;
  End;
  AddTailL(Port + 20, Msg);
  F := SRB(Port + 14) And 3;
  If F = 0 Then SignalTask(SRL(Port + 16), 1 Shl (SRB(Port + 15) And 31))
  Else If F = 1 Then CallCpuX(SRL(SRL(Port + 16) + 18), 1, True);
End;

Function NewPortX(Sig, Task : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := AllocMemX(34, MEMF_PUBLIC Or MEMF_CLEAR);
  SWB(P + 8, NT_MSGPORT);
  SWB(P + 15, Sig); SWL(P + 16, Task);
  NewList(P + 20);
  NewPortX := P;
End;

Function MakeHostPort : LongInt;
Var P : LongInt;
Begin
  P := NewPortX(0, 0);
  SWB(P + 14, 2);
  If HostPortN < 64 Then
  Begin
    HostPort[HostPortN] := P;
    Inc(HostPortN);
  End;
  MakeHostPort := P;
End;

{ ---------------------------------------------------------- signaux }

Function AllocSignalX(TA, N : LongInt) : LongInt;
Var A, B : LongInt;
Begin
  AllocSignalX := -1;
  If TA = 0 Then Exit;
  A := SRL(TA + 18);
  If N < 0 Then
  Begin
    For B := 31 DownTo 0 Do
      If ((A Shr B) And 1) = 0 Then
      Begin
        N := B;
        Break;
      End;
    If N < 0 Then Exit;
  End
  Else If ((A Shr N) And 1) <> 0 Then Exit;
  SWL(TA + 18, A Or (1 Shl N));
  SWL(TA + 26, SRL(TA + 26) And Not (1 Shl N));
  AllocSignalX := N;
End;

{ ---------------------------------------------------------- taches }

{ nouvelle tache de l'hote pour la structure Task TA }
Function NewTaskX(TA, InitPC, FinalPC, SP : LongInt) : LongInt;
Var I, K : LongInt;
Begin
  NewTaskX := -1;
  For I := 0 To MaxTask - 1 Do
    If Tk[I].State = TK_FREE Then
    Begin
      FillChar(Tk[I], SizeOf(TTask), 0);
      Tk[I].Adr := TA;
      Tk[I].Pri := SRBs(TA + 9);
      If SRL(TA + 10) <> 0 Then Tk[I].Name := SGetZ(SRL(TA + 10), 40);
      Tk[I].IsProc := SRB(TA + 8) = NT_PROCESS;
      For K := 0 To 15 Do Tk[I].Ctx.R[K] := 0;
      If FinalPC = 0 Then FinalPC := RomExit;
      SP := (SP - 4) And Not 3;
      SWL(SP, FinalPC);
      Tk[I].Ctx.R[15] := SP;
      Tk[I].Ctx.PC := InitPC;
      Tk[I].Ctx.SR := 0;
      Tk[I].Ctx.OSP := SspTop;
      Tk[I].State := TK_READY;
      SWB(TA + 15, 3);
      SWB(TA + 16, $FF); SWB(TA + 17, $FF);
      If SRL(TA + 18) = 0 Then SWL(TA + 18, $FFFF);
      AddTailL(EB + 406, TA);
      If (CurT < 0) Or (Tk[I].Pri > Tk[CurT].Pri) Then Resched := True;
      NewTaskX := I;
      Exit;
    End;
End;

{ fin d'une tache (retour de son code, RemTask, erreur) }
Procedure KillTask(T, Code : LongInt);
Var TA : LongInt;
Begin
  If (T < 0) Or (Tk[T].State = TK_FREE) Then Exit;
  TA := Tk[T].Adr;
  If SRL(TA) <> 0 Then RemoveL(TA);
  SWB(TA + 15, 6);
  TaskEnded(T, Code);
  Tk[T].State := TK_FREE;
  If T = CurT Then
  Begin
    CurT := -1;
    SwitchNow := True;
    Resched := True;
  End;
End;

{ ---------------------------------------------------------- semaphores }

Procedure InitSemX(S : LongInt);
Begin
  SFill(S, 46, 0);
  SWB(S + 8, NT_SEMAPHORE);
  NewList(S + 16);
  SWW(S + 44, $FFFF);
End;

{ prend le semaphore ; False : la tache doit attendre (appel refait) }
Function ObtainSemX(S : LongInt; Try : Boolean) : Boolean;
Var Me, Ow : LongInt;
Begin
  Me := CurTaskAdr;
  Ow := SRL(S + 40);
  ObtainSemX := True;
  If (SRWs(S + 44) < 0) Or (Ow = Me) Or (Ow = 0) Then
  Begin
    SWW(S + 44, SRW(S + 44) + 1);
    SWW(S + 14, SRW(S + 14) + 1);
    SWL(S + 40, Me);
    Exit;
  End;
  { une tache qui n'existe plus ne garde pas le semaphore }
  If TaskOf(Ow) < 0 Then
  Begin
    SWW(S + 44, 0); SWW(S + 14, 1); SWL(S + 40, Me);
    Exit;
  End;
  ObtainSemX := False;
End;

Procedure ReleaseSemX(S : LongInt);
Var I : LongInt;
Begin
  SWW(S + 14, SRW(S + 14) - 1);
  SWW(S + 44, SRW(S + 44) - 1);
  If SRWs(S + 14) <= 0 Then
  Begin
    SWW(S + 14, 0); SWW(S + 44, $FFFF);
    SWL(S + 40, 0);
    { les taches en attente refont leur appel }
    For I := 0 To MaxTask - 1 Do
      If Tk[I].State = TK_BLOCK Then WakeTask(I);
  End;
End;

{ ---------------------------------------------------------- RawDoFmt }

Var
  FmtOut : String;
  FmtBig : Array[0..4095] Of Char;
  FmtN : LongInt;

Procedure FmtPut(C : Char);
Begin
  If FmtN < 4096 Then
  Begin
    FmtBig[FmtN] := C;
    Inc(FmtN);
  End;
End;

{ format de exec (%ld %d %u %x %s %b %c, largeur, '-', '0', l) : le
  resultat dans FmtBig ; renvoie l'adresse suivant les donnees lues }
Function DoFmt(F, D : LongInt; Bcpl : Boolean) : LongInt;
Var C : Char; Left, Zero, Lng : Boolean; W, Prec, V, K, A : LongInt; S : String;
Begin
  FmtN := 0;
  While True Do
  Begin
    C := Chr(SRB(F)); Inc(F);
    If C = #0 Then Break;
    If C <> '%' Then
    Begin
      FmtPut(C);
      Continue;
    End;
    Left := False; Zero := False; Lng := Bcpl; W := 0; Prec := -1;
    C := Chr(SRB(F)); Inc(F);
    If C = '-' Then Begin Left := True; C := Chr(SRB(F)); Inc(F); End;
    If C = '0' Then Begin Zero := True; C := Chr(SRB(F)); Inc(F); End;
    While (C >= '0') And (C <= '9') Do
    Begin
      W := W * 10 + Ord(C) - 48;
      C := Chr(SRB(F)); Inc(F);
    End;
    If C = '.' Then
    Begin
      Prec := 0;
      C := Chr(SRB(F)); Inc(F);
      While (C >= '0') And (C <= '9') Do
      Begin
        Prec := Prec * 10 + Ord(C) - 48;
        C := Chr(SRB(F)); Inc(F);
      End;
    End;
    If C = 'l' Then Begin Lng := True; C := Chr(SRB(F)); Inc(F); End;
    S := '';
    Case C Of
      'd', 'D', 'i', 'u', 'U', 'x', 'X', 'c' :
        Begin
          If Lng Then Begin V := SRL(D); D := D + 4; End
          Else Begin V := SRW(D); D := D + 2; If (C = 'd') Or (C = 'D') Or (C = 'i') Then V := Sx16(V); End;
          If (C = 'd') Or (C = 'D') Or (C = 'i') Then S := IStr(V)
          Else If (C = 'u') Or (C = 'U') Then
          Begin
            If V < 0 Then S := IStr((V Shr 1) Div 5) + IStr(V - ((V Shr 1) Div 5) * 10)
            Else S := IStr(V);
          End
          Else If C = 'c' Then S := Chr(V And 255)
          Else
          Begin
            If Lng Then S := HexN(V, 8) Else S := HexN(V, 4);
            While (Length(S) > 1) And (S[1] = '0') Do Delete(S, 1, 1);
            If C = 'x' Then S := LowStr(S);
          End;
        End;
      's' :
        Begin
          A := SRL(D); D := D + 4;
          If Bcpl Then A := A Shl 2;
          S := SGetZ(A, 250);
          If (Prec >= 0) And (Length(S) > Prec) Then S := Copy(S, 1, Prec);
        End;
      'b' :
        Begin
          A := SRL(D) Shl 2; D := D + 4;
          S := SGetB(A);
        End;
      '%' : S := '%';
    Else
      S := C;
    End;
    If Zero And Not Left Then
      While Length(S) < W Do
        If (S <> '') And (S[1] = '-') Then S := '-0' + Copy(S, 2, 255) Else S := '0' + S;
    If Not Left Then While Length(S) < W Do S := ' ' + S;
    For K := 1 To Length(S) Do FmtPut(S[K]);
    For K := Length(S) + 1 To W Do If Left Then FmtPut(' ');
  End;
  DoFmt := D;
End;

Procedure RawDoFmtX;
Var D, P, A, K, C : LongInt;
Begin
  D := DoFmt(R[8], R[9], False);
  P := R[10]; A := R[11];
  If (P = 0) Or (SRL(P) = $16C04E75) Then
  Begin
    For K := 0 To FmtN - 1 Do SWB(A + K, Ord(FmtBig[K]));
    SWB(A + FmtN, 0);
    R[11] := A + FmtN + 1;
  End
  Else If P = 1 Then
  Begin
    { RawPutChar (V40) : vers la console de deverminage }
  End
  Else
  Begin
    For K := 0 To FmtN Do
    Begin
      If K < FmtN Then C := Ord(FmtBig[K]) Else C := 0;
      R[0] := C; R[11] := A;
      CallCpu(P);
      A := CallRegs[11];
    End;
  End;
  R[0] := D;
End;

{ ---------------------------------------------------------- exec : appels }

Function DevOpen(L, Un, Io, Flags : LongInt) : LongInt; Forward;
Procedure DevClose(L, Io : LongInt); Forward;
Procedure DevBeginIO(L, Io : LongInt); Forward;
Procedure DevAbortIO(L, Io : LongInt); Forward;
Function LibByBase(B : LongInt) : LongInt; Forward;
Function OpenLibX(Name : String; Ver : LongInt) : LongInt; Forward;
Procedure ColdResetReq; Forward;
Procedure SysAlert(Code : LongInt; S : String); Forward;

Const
  IOF_QUICK = 1;

Var
  DoIoWait : Array[0..MaxTask - 1] Of LongInt;

{ attend la fin d'une requete (type NT_REPLYMSG) ; False : suspendue }
Function WaitIOX(Io : LongInt) : Boolean;
Var Port : LongInt;
Begin
  WaitIOX := True;
  While SRB(Io + 8) <> NT_REPLYMSG Do
  Begin
    If (SRB(Io + 30) And IOF_QUICK) <> 0 Then Break;
    Port := SRL(Io + 14);
    If Not BlockRetry(TK_WAIT, 1 Shl (SRB(Port + 15) And 31)) Then
    Begin
      WaitIOX := False;
      Exit;
    End;
  End;
  If SRB(Io + 8) = NT_REPLYMSG Then RemoveL(Io);
  R[0] := SRBs(Io + 31);
End;

{ fin d'une requete par un peripherique de l'hote }
Procedure ReplyIO(Io : LongInt);
Begin
  If (SRB(Io + 30) And IOF_QUICK) <> 0 Then SWB(Io + 8, NT_REPLYMSG)
  Else PutMsgX(SRL(Io + 14), Io, NT_REPLYMSG);
End;

Procedure ExecFn(K : LongInt);
Var A, B, C, D, I, T, Old : LongInt; S : String;
Begin
  Case K Of
    1 : R[0] := EB;                                     { Open }
    2, 3, 4 : R[0] := 0;
    5 : Begin                                           { Supervisor }
          A := R[13];
          Old := GetSR;
          SetSR(Old Or $2000);
          If CpuModel >= 1 Then Push16(32 * 4);
          Push32(PC); Push16(Old);
          PC := A;
        End;
    6..12 : R[0] := 0;
    13 : Begin                                          { InitStruct (sous-ensemble) }
           If R[0] > 0 Then SFill(R[10], R[0], 0);
         End;
    14 : Begin                                          { MakeLibrary }
           A := R[8]; C := 0;
           If SRW(A) = $FFFF Then
           Begin
             I := A + 2;
             While SRW(I) <> $FFFF Do Begin Inc(C); I := I + 2; End;
           End
           Else
             While SRL(A + C * 4) <> -1 Do Inc(C);
           D := ((C * 6) + 3) And Not 3;
           B := AllocMemX(D + R[0], MEMF_PUBLIC Or MEMF_CLEAR) + D;
           For I := 0 To C - 1 Do
           Begin
             SWW(B - (I + 1) * 6, $4EF9);
             If SRW(A) = $FFFF Then SWL(B - (I + 1) * 6 + 2, A + SRWs(A + 2 + I * 2))
             Else SWL(B - (I + 1) * 6 + 2, SRL(A + I * 4));
           End;
           SWW(B + 16, D); SWW(B + 18, R[0]);
           If R[10] <> 0 Then
           Begin
             R[0] := B; R[8] := R[1];
             T := CallCpu(R[10]);
             If T <> 0 Then B := T;
           End;
           R[0] := B;
         End;
    15 : Begin                                          { MakeFunctions }
           A := R[9]; B := R[8]; C := 0;
           While SRL(A + C * 4) <> -1 Do
           Begin
             SWW(B - (C + 1) * 6, $4EF9);
             If R[10] <> 0 Then SWL(B - (C + 1) * 6 + 2, R[10] + SRWs(A + C * 2))
             Else SWL(B - (C + 1) * 6 + 2, SRL(A + C * 4));
             Inc(C);
           End;
           R[0] := C * 6;
         End;
    16 : R[0] := 0;                                     { FindResident }
    17 : R[0] := 0;
    18 : SysAlert(R[7], '');                            { Alert }
    19 : ;
    20 : Begin                                          { Disable }
           SWB(EB + 294, SRB(EB + 294) + 1);
           IntEna := IntEna And Not INT_INTEN; UpdateIrq;
         End;
    21 : Begin                                          { Enable }
           SWB(EB + 294, SRB(EB + 294) - 1);
           If SRBs(EB + 294) < 0 Then Begin IntEna := IntEna Or INT_INTEN; UpdateIrq; End;
         End;
    22 : SWB(EB + 295, SRB(EB + 295) + 1);              { Forbid }
    23 : Begin                                          { Permit }
           SWB(EB + 295, SRB(EB + 295) - 1);
           If SRBs(EB + 295) < -1 Then SWB(EB + 295, $FF);
         End;
    24 : Begin                                          { SetSR }
           Old := GetSR;
           SetSR((Old And Not R[1]) Or (R[0] And R[1]));
           R[0] := Old;
         End;
    25 : Begin                                          { SuperState }
           If SrS <> 0 Then R[0] := 0
           Else
           Begin
             A := R[15];
             R[0] := OSP;
             OSP := A;
             SetSR(GetSR Or $2000);
             R[15] := A;
           End;
         End;
    26 : Begin                                          { UserState }
           A := R[15];
           SetSR(GetSR And Not $2000);
           R[15] := A;
           OSP := R[0];
         End;
    27 : Begin                                          { SetIntVector }
           I := R[0] And 15;
           R[0] := IntHand[I];
           IntHand[I] := R[9];
         End;
    28 : Begin                                          { AddIntServer }
           I := R[0] And 15;
           If IntSrvN[I] < 16 Then
           Begin
             C := IntSrvN[I];
             While (C > 0) And (SRBs(IntSrv[I, C - 1] + 9) < SRBs(R[9] + 9)) Do
             Begin
               IntSrv[I, C] := IntSrv[I, C - 1];
               Dec(C);
             End;
             IntSrv[I, C] := R[9];
             Inc(IntSrvN[I]);
             If I = 5 Then IntEna := IntEna Or INT_VERTB;
             If I = 3 Then IntEna := IntEna Or INT_PORTS;
             If I = 4 Then IntEna := IntEna Or INT_COPER;
             If I = 13 Then IntEna := IntEna Or INT_EXTER;
             UpdateIrq;
           End;
         End;
    29 : Begin                                          { RemIntServer }
           I := R[0] And 15;
           For C := 0 To IntSrvN[I] - 1 Do
             If IntSrv[I, C] = R[9] Then
             Begin
               For D := C To IntSrvN[I] - 2 Do IntSrv[I, D] := IntSrv[I, D + 1];
               Dec(IntSrvN[I]);
               Break;
             End;
         End;
    30 : Begin                                          { Cause }
           A := R[9];
           R[9] := SRL(A + 14); R[13] := SRL(A + 18);
           CallCpuX(SRL(A + 18), 1, True);
         End;
    31 : R[0] := 0;
    32 : ;
    33 : R[0] := AllocMemX(R[0], R[1]);                 { AllocMem }
    34 : R[0] := 0;                                     { AllocAbs }
    35 : FreeMemX(R[9], R[0]);                          { FreeMem }
    36 : R[0] := AvailMemX(R[1]);                       { AvailMem }
    37 : Begin                                          { AllocEntry }
           A := R[8];
           C := SRW(A + 14);
           B := AllocMemX(16 + C * 8, MEMF_PUBLIC Or MEMF_CLEAR);
           SWW(B + 14, C);
           For I := 0 To C - 1 Do
           Begin
             D := AllocMemX(SRL(A + 20 + I * 8), SRL(A + 16 + I * 8));
             SWL(B + 16 + I * 8, D);
             SWL(B + 20 + I * 8, SRL(A + 20 + I * 8));
           End;
           R[0] := B;
         End;
    38 : Begin                                          { FreeEntry }
           A := R[8];
           For I := 0 To SRW(A + 14) - 1 Do FreeMemX(SRL(A + 16 + I * 8), SRL(A + 20 + I * 8));
         End;
    39 : InsertL(R[8], R[9], R[10]);
    40 : AddHeadL(R[8], R[9]);
    41 : AddTailL(R[8], R[9]);
    42 : RemoveL(R[9]);
    43 : R[0] := RemHeadL(R[8]);
    44 : R[0] := RemTailL(R[8]);
    45 : EnqueueL(R[8], R[9]);
    46 : R[0] := FindNameL(R[8], SGetZ(R[9], 80));
    47 : Begin                                          { AddTask }
           A := R[9];
           T := NewTaskX(A, R[10], R[11], SRL(A + 54));
           If T >= 0 Then R[0] := A Else R[0] := 0;
         End;
    48 : Begin                                          { RemTask }
           If (R[9] = 0) Or (R[9] = CurTaskAdr) Then KillTask(CurT, 0)
           Else KillTask(TaskOf(R[9]), 0);
         End;
    49 : Begin                                          { FindTask }
           If R[9] = 0 Then R[0] := CurTaskAdr
           Else
           Begin
             S := SGetZ(R[9], 40);
             R[0] := 0;
             For I := 0 To MaxTask - 1 Do
               If (Tk[I].State <> TK_FREE) And (Tk[I].Name = S) Then
               Begin
                 R[0] := Tk[I].Adr;
                 Break;
               End;
           End;
         End;
    50 : Begin                                          { SetTaskPri }
           Old := SRBs(R[9] + 9);
           SWB(R[9] + 9, R[0]);
           T := TaskOf(R[9]);
           If T >= 0 Then Tk[T].Pri := Sx8(R[0]);
           Resched := True;
           R[0] := Old;
         End;
    51 : Begin                                          { SetSignal }
           A := CurTaskAdr;
           If A <> 0 Then
           Begin
             Old := SRL(A + 26);
             SWL(A + 26, (Old And Not R[1]) Or (R[0] And R[1]));
             R[0] := Old;
           End
           Else R[0] := 0;
         End;
    52 : Begin                                          { SetExcept }
           A := CurTaskAdr;
           Old := SRL(A + 30);
           SWL(A + 30, (Old And Not R[1]) Or (R[0] And R[1]));
           R[0] := Old;
         End;
    53 : Begin                                          { Wait }
           A := CurTaskAdr;
           If (A = 0) Or (R[0] = 0) Then
           Begin
             R[0] := 0;
             Exit;
           End;
           While True Do
           Begin
             C := SRL(A + 26) And R[0];
             If C <> 0 Then
             Begin
               SWL(A + 26, SRL(A + 26) And Not C);
               R[0] := C;
               Exit;
             End;
             If Not BlockRetry(TK_WAIT, R[0]) Then Exit;
           End;
         End;
    54 : SignalTask(R[9], R[0]);                        { Signal }
    55 : R[0] := AllocSignalX(CurTaskAdr, Sx8(R[0]));   { AllocSignal }
    56 : Begin                                          { FreeSignal }
           A := CurTaskAdr;
           If (A <> 0) And (R[0] >= 0) And (R[0] < 32) Then SWL(A + 18, SRL(A + 18) And Not (1 Shl R[0]));
         End;
    57 : R[0] := -1;
    58 : ;
    59 : Begin                                          { AddPort }
           NewList(R[9] + 20);
           SWB(R[9] + 8, NT_MSGPORT);
           EnqueueL(EB + 392, R[9]);
         End;
    60 : RemoveL(R[9]);
    61 : PutMsgX(R[8], R[9], NT_MESSAGE);               { PutMsg }
    62 : R[0] := RemHeadL(R[8] + 20);                   { GetMsg }
    63 : Begin                                          { ReplyMsg }
           A := SRL(R[9] + 14);
           If A = 0 Then SWB(R[9] + 8, NT_FREEMSG)
           Else PutMsgX(A, R[9], NT_REPLYMSG);
         End;
    64 : Begin                                          { WaitPort }
           A := R[8];
           While ListEmpty(A + 20) Do
             If Not BlockRetry(TK_WAIT, 1 Shl (SRB(A + 15) And 31)) Then Exit;
           R[0] := SRL(A + 20);
         End;
    65 : R[0] := FindNameL(EB + 392, SGetZ(R[9], 80));  { FindPort }
    66 : Begin                                          { AddLibrary }
           EnqueueL(EB + 378, R[9]);
         End;
    67 : Begin RemoveL(R[9]); R[0] := 0; End;
    68 : R[0] := OpenLibX(SGetZ(R[9], 80), 0);          { OldOpenLibrary }
    69 : Begin                                          { CloseLibrary }
           If R[9] <> 0 Then SWW(R[9] + 32, MaxL(0, SRW(R[9] + 32) - 1));
           R[0] := 0;
         End;
    70 : Begin                                          { SetFunction }
           A := R[9] + SRWs(LongInt(R[8]) And $FFFF);
           A := R[9] + Sx16(R[8]);
           Old := SRL(A + 2);
           SWW(A, $4EF9);
           SWL(A + 2, R[0]);
           R[0] := Old;
         End;
    71 : ;
    72 : EnqueueL(EB + 350, R[9]);                      { AddDevice }
    73 : RemoveL(R[9]);
    74 : Begin                                          { OpenDevice }
           S := SGetZ(R[8], 80);
           A := FindNameL(EB + 350, S);
           T := -1;
           If A <> 0 Then T := LibByBase(A);
           If (A <> 0) And (T >= 0) Then
             R[0] := DevOpen(T, R[0], R[9], R[1])
           Else If A <> 0 Then
           Begin
             { peripherique du 68000 : son vecteur Open }
             SWL(R[9] + 20, A);
             SWB(R[9] + 31, 0);
             R[6] := A; R[14] := A;
             CallCpu(A - 6);
             R[0] := SRBs(R[9] + 31);
           End
           Else
           Begin
             SWB(R[9] + 31, -1);
             R[0] := -1;
           End;
         End;
    75 : Begin                                          { CloseDevice }
           A := SRL(R[9] + 20);
           T := LibByBase(A);
           If T >= 0 Then DevClose(T, R[9]);
         End;
    76, 77 : Begin                                      { DoIO, SendIO }
           A := R[9];
           B := SRL(A + 20);
           { DoIO refait apres une attente : seulement attendre }
           If (K = 76) And (CurT >= 0) And (DoIoWait[CurT] = A) Then
           Begin
             If Not WaitIOX(A) Then Exit;
             DoIoWait[CurT] := 0;
             Exit;
           End;
           If K = 76 Then SWB(A + 30, IOF_QUICK) Else SWB(A + 30, 0);
           SWB(A + 8, NT_MESSAGE);
           SWB(A + 31, 0);
           T := LibByBase(B);
           If T >= 0 Then DevBeginIO(T, A)
           Else If B <> 0 Then
           Begin
             R[14] := B;
             CallCpu(B - 30);
           End;
           If K = 76 Then
           Begin
             If (SRB(A + 30) And IOF_QUICK) <> 0 Then SWB(A + 8, NT_REPLYMSG);
             SWB(A + 30, SRB(A + 30) And Not IOF_QUICK);
             If SRB(A + 8) <> NT_REPLYMSG Then
             Begin
               { pas fini : on attend comme WaitIO (l'appel est refait) }
               R[9] := A;
               If CurT >= 0 Then DoIoWait[CurT] := A;
               If Not WaitIOX(A) Then Exit;
               If CurT >= 0 Then DoIoWait[CurT] := 0;
             End
             Else
             Begin
               If SRL(A) <> 0 Then
                 If SRL(A + 4) <> 0 Then
                   If (SRL(SRL(A + 4)) = A) Then RemoveL(A);
               R[0] := SRBs(A + 31);
             End;
           End;
         End;
    78 : Begin                                          { CheckIO }
           If SRB(R[9] + 8) = NT_REPLYMSG Then R[0] := R[9]
           Else If (SRB(R[9] + 30) And IOF_QUICK) <> 0 Then R[0] := R[9]
           Else R[0] := 0;
         End;
    79 : WaitIOX(R[9]);                                 { WaitIO }
    80 : Begin                                          { AbortIO }
           A := R[9];
           T := LibByBase(SRL(A + 20));
           If T >= 0 Then DevAbortIO(T, A);
           R[0] := 0;
         End;
    81 : EnqueueL(EB + 336, R[9]);
    82 : RemoveL(R[9]);
    83 : R[0] := FindNameL(EB + 336, SGetZ(R[9], 80));  { OpenResource }
    84, 85 : R[0] := -1;
    86 : ;
    87 : RawDoFmtX;
    88 : R[0] := GetSR And $1F;
    89 : R[0] := TypeOfMemX(R[9]);
    90 : R[0] := 1;
    91 : ;
    92 : R[0] := OpenLibX(SGetZ(R[9], 80), R[0]);       { OpenLibrary }
    93 : InitSemX(R[8]);
    94, 113 : Begin                                     { ObtainSemaphore(Shared) }
           While Not ObtainSemX(R[8], False) Do
             If Not BlockRetry(TK_BLOCK, 0) Then Exit;
         End;
    95 : ReleaseSemX(R[8]);
    96, 120 : If ObtainSemX(R[8], True) Then R[0] := 1 Else R[0] := 0;
    97, 98 : ;
    99 : R[0] := FindNameL(EB + 532, SGetZ(R[9], 80));
    100 : Begin InitSemX(R[9]); EnqueueL(EB + 532, R[9]); End;
    101 : RemoveL(R[9]);
    102 : R[0] := 0;
    103 : ;
    104, 105 : SCopy(R[8], R[9], R[0]);                 { CopyMem }
    106, 107 : ;
    108 : R[0] := 0;
    109 : Begin                                         { CreateIORequest }
            If (R[8] = 0) Or (R[0] < 20) Then R[0] := 0
            Else
            Begin
              A := AllocMemX(R[0], MEMF_PUBLIC Or MEMF_CLEAR);
              SWB(A + 8, NT_REPLYMSG);
              SWL(A + 14, R[8]);
              SWW(A + 18, R[0]);
              R[0] := A;
            End;
          End;
    110 : If R[8] <> 0 Then FreeMemX(R[8], SRW(R[8] + 18));
    111 : Begin                                         { CreateMsgPort }
            A := CurTaskAdr;
            I := AllocSignalX(A, -1);
            If I < 0 Then I := 31;
            R[0] := NewPortX(I, A);
          End;
    112 : If R[8] <> 0 Then                             { DeleteMsgPort }
          Begin
            A := CurTaskAdr;
            I := SRB(R[8] + 15);
            If (A <> 0) And (I >= 16) Then SWL(A + 18, SRL(A + 18) And Not (1 Shl I));
            FreeMemX(R[8], 34);
          End;
    114 : R[0] := AllocVecX(R[0], R[1]);
    115 : FreeVecX(R[9]);
    116 : Begin                                         { CreatePool }
            A := AllocMemX(16, MEMF_PUBLIC Or MEMF_CLEAR);
            SWL(A, R[0]);
            R[0] := A;
          End;
    117 : Begin                                         { DeletePool }
            I := 0;
            While I < PoolsN Do
              If Pools[I] = R[8] Then
              Begin
                FreeVecX(Pools[I + 1]);
                Pools[I] := Pools[PoolsN - 2]; Pools[I + 1] := Pools[PoolsN - 1];
                PoolsN := PoolsN - 2;
              End
              Else I := I + 2;
            FreeMemX(R[8], 16);
          End;
    118 : Begin                                         { AllocPooled }
            A := AllocVecX(R[0], SRL(R[8]));
            If (A <> 0) And (PoolsN < 2046) Then
            Begin
              Pools[PoolsN] := R[8]; Pools[PoolsN + 1] := A;
              PoolsN := PoolsN + 2;
            End;
            R[0] := A;
          End;
    119 : Begin                                         { FreePooled }
            For I := 0 To PoolsN Div 2 - 1 Do
              If Pools[I * 2 + 1] = R[9] Then
              Begin
                Pools[I * 2] := Pools[PoolsN - 2]; Pools[I * 2 + 1] := Pools[PoolsN - 1];
                PoolsN := PoolsN - 2;
                Break;
              End;
            FreeVecX(R[9]);
          End;
    121 : ColdResetReq;
    122 : Begin                                         { StackSwap }
            A := R[8];
            B := SRL(A + 8);
            C := R[15];
            D := SRL(C);                                { adresse de retour }
            SWL(A + 8, C + 4);
            Old := SRL(A); SWL(A, SRL(CurTaskAdr + 58)); SWL(CurTaskAdr + 58, Old);
            Old := SRL(A + 4); SWL(A + 4, SRL(CurTaskAdr + 62)); SWL(CurTaskAdr + 62, Old);
            R[15] := B - 4;
            SWL(R[15], D);
          End;
    127, 128 : R[0] := R[0];
  Else
    R[0] := 0;
  End;
End;

{ ==================================================================== }
{ Systemes de fichiers : disque systeme, Ram Disk, disquette DF0:       }
{ ==================================================================== }
{ Chemins internes : "WB:a/b", "RAM:a/b", "DF0:a/b".
  - WB: (volume "Workbench", SYS:, DH0:) : le repertoire C:\AMIGA de
    l'hote, plus des tiroirs et des fichiers integres (C, Prefs,
    Utilities, Tools, System, S, Libs, Fonts...) : les commandes et les
    programmes integres y apparaissent comme des fichiers. AMIGA.IDX
    donne les noms longs de l'Amiga des fichiers de l'hote ("Demos/Balle
    rebondissante=BALLE.HNK").
  - RAM: (volume "Ram Disk") : arborescence en memoire de l'hote.
  - DF0: : une image de disquette .ADF (OFS ou FFS) lue entierement dans
    une arborescence en memoire ; modifiee, elle est recrite en FFS dans
    le fichier .ADF (a l'ejection et toutes les 5 secondes). }

Const
  MaxNode = 2000;
  MaxEnt = 400;
  ST_FILE = -3; ST_USERDIR = 2; ST_ROOT = 1;
  VK_HOST = 0; VK_DIR = 1; VK_CMD = 2; VK_TOOL = 3; VK_LIB = 4; VK_TEXT = 5;
  VK_FONT = 6; VK_DEV = 7; VK_MEM = 8; VK_KEYMAP = 9;

Type
  TNode = Record
    Used, IsDir : Boolean;
    Parent, Vol : LongInt;
    Name : String[31];
    Data : PBytes;
    Size, Cap : LongInt;
    Days, Mins, Ticks, Prot : LongInt;
    Comment : String[79];
    Open : LongInt;
  End;
  TEnt = Record
    Name : String[107];
    IsDir : Boolean;
    Size, Days, Mins, Ticks, Prot : LongInt;
    Kind, Id : LongInt;
    Host : String;
    Comment : String[79];
  End;
  TNdArr = Array[0..MaxNode - 1] Of TNode;
  PNdArr = ^TNdArr;
  TEntArr = Array[0..MaxEnt - 1] Of TEnt;
  PEntArr = ^TEntArr;
  TMatchArr = Array[0..199] Of TEnt;
  PMatchArr = ^TMatchArr;

Var
  Nd : PNdArr;                     { sur le tas (taille de l'image) }
  RamRoot, DfRoot : LongInt;
  DfIn, DfDirty, DfProt : Boolean;
  DfPath : String;
  DfName : String[31];
  DfSaveT : LongInt;
  HostRoot : String;
  HSep : Char;
  Ent : PEntArr;
  EntN : LongInt;
  IdxV, IdxH : Array[0..127] Of String[80];
  IdxN : LongInt;
  AsgName : Array[0..31] Of String[31];
  AsgPath : Array[0..31] Of String[127];
  AsgN : LongInt;
  FsErr : LongInt;

{ ---------------------------------------------------------- dates }

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4) = 0) And (((Y Mod 100) <> 0) Or ((Y Mod 400) = 0));
End;

Const
  MDays : Array[1..12] Of LongInt = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);

Function DaysOf(Y, M, D : LongInt) : LongInt;
Var N, I : LongInt;
Begin
  N := 0;
  For I := 1978 To Y - 1 Do If IsLeap(I) Then N := N + 366 Else N := N + 365;
  For I := 1 To M - 1 Do
  Begin
    N := N + MDays[I];
    If (I = 2) And IsLeap(Y) Then Inc(N);
  End;
  DaysOf := N + D - 1;
End;

Procedure YmdOf(Days : LongInt; Var Y, M, D : LongInt);
Var L : LongInt;
Begin
  Y := 1978;
  While True Do
  Begin
    If IsLeap(Y) Then L := 366 Else L := 365;
    If Days < L Then Break;
    Days := Days - L;
    Inc(Y);
  End;
  M := 1;
  While True Do
  Begin
    L := MDays[M];
    If (M = 2) And IsLeap(Y) Then Inc(L);
    If (Days < L) Or (M = 12) Then Break;
    Days := Days - L;
    Inc(M);
  End;
  D := Days + 1;
End;

Var
  ClockOfs : LongInt;                   { decalage de l'horloge reglee par Prefs/Time (secondes) }

Procedure NowStamp(Var Days, Mins, Ticks : LongInt);
Var Tm, Dt, S, Ms : LongInt;
Begin
  HNow(Tm, Dt);
  Days := DaysOf((Dt Shr 9) + 1980, (Dt Shr 5) And 15, Dt And 31);
  S := HSecs + ClockOfs;
  Ms := NowMs Mod 1000;
  If S < 0 Then
  Begin
    Ms := (86399 - S) Div 86400;
    S := S + Ms * 86400; Days := Days - Ms;
    Ms := NowMs Mod 1000;
  End;
  Days := Days + S Div 86400; S := S Mod 86400;
  Mins := S Div 60;
  Ticks := (S Mod 60) * 50 + Ms Div 20;
End;

Procedure HostStamp(FDate, FTime : LongInt; Var Days, Mins, Ticks : LongInt);
Var Y, M, D : LongInt;
Begin
  Y := (FDate Shr 9) + 1980; M := (FDate Shr 5) And 15; D := FDate And 31;
  If (M < 1) Or (M > 12) Then M := 1;
  If D < 1 Then D := 1;
  Days := DaysOf(Y, M, D);
  Mins := (FTime Shr 11) * 60 + ((FTime Shr 5) And 63);
  Ticks := (FTime And 31) * 100;
End;

Function Two(N : LongInt) : String;
Begin
  Two := Chr(48 + (N Div 10) Mod 10) + Chr(48 + N Mod 10);
End;

Const
  MonNames : Array[1..12] Of String[3] = ('jan', 'f'#233'v', 'mar', 'avr', 'mai', 'jun', 'jul', 'ao'#251, 'sep', 'oct', 'nov', 'd'#233'c');

Function DateStr(Days : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  YmdOf(Days, Y, M, D);
  DateStr := Two(D) + '-' + MonNames[M] + '-' + Two(Y Mod 100);
End;

Function TimeStr(Mins, Ticks : LongInt) : String;
Begin
  TimeStr := Two(Mins Div 60) + ':' + Two(Mins Mod 60) + ':' + Two(Ticks Div 50);
End;

{ ---------------------------------------------------------- arbre en memoire }

Function NodeNew(Parent, Vol : LongInt; Name : String; Dir : Boolean) : LongInt;
Var I : LongInt;
Begin
  NodeNew := -1;
  For I := 0 To MaxNode - 1 Do
    If Not Nd^[I].Used Then
    Begin
      FillChar(Nd^[I], SizeOf(TNode), 0);
      Nd^[I].Used := True; Nd^[I].IsDir := Dir; Nd^[I].Parent := Parent; Nd^[I].Vol := Vol;
      Nd^[I].Name := Copy(Name, 1, 30);
      NowStamp(Nd^[I].Days, Nd^[I].Mins, Nd^[I].Ticks);
      NodeNew := I;
      Exit;
    End;
End;

Procedure NodeFree(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or Not Nd^[I].Used Then Exit;
  For J := 0 To MaxNode - 1 Do
    If Nd^[J].Used And (Nd^[J].Parent = I) And (J <> I) Then NodeFree(J);
  If Nd^[I].Data <> Nil Then BigFree(Nd^[I].Data, Nd^[I].Cap);
  Nd^[I].Data := Nil;
  Nd^[I].Used := False;
End;

Function NodeChild(P : LongInt; Name : String) : LongInt;
Var I : LongInt; U : String;
Begin
  NodeChild := -1;
  U := UpStr(Name);
  For I := 0 To MaxNode - 1 Do
    If Nd^[I].Used And (Nd^[I].Parent = P) And (I <> P) And (UpStr(Nd^[I].Name) = U) Then
    Begin
      NodeChild := I;
      Exit;
    End;
End;

Procedure NodeGrow(I, N : LongInt);
Var C : LongInt; P : PBytes;
Begin
  If N <= Nd^[I].Cap Then Exit;
  C := MaxL(N, Nd^[I].Cap * 2);
  If C < 1024 Then C := 1024;
  P := BigMem(C);
  If P = Nil Then Exit;
  If Nd^[I].Data <> Nil Then
  Begin
    Move(Nd^[I].Data^, P^, Nd^[I].Size);
    BigFree(Nd^[I].Data, Nd^[I].Cap);
  End;
  Nd^[I].Data := P; Nd^[I].Cap := C;
End;

{ ---------------------------------------------------------- chemins }

{ composants d'un chemin interne }
Procedure SplitVol(P : String; Var Vol, Rest : String);
Var K : LongInt;
Begin
  K := Pos(':', P);
  Vol := Copy(P, 1, K - 1);
  Rest := Copy(P, K + 1, 255);
End;

Function ParentPath(P : String) : String;
Var K : LongInt; V, Rs : String;
Begin
  SplitVol(P, V, Rs);
  K := Length(Rs);
  While (K > 0) And (Rs[K] <> '/') Do Dec(K);
  If K = 0 Then ParentPath := V + ':' Else ParentPath := V + ':' + Copy(Rs, 1, K - 1);
End;

Function BaseName(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '/') And (P[K] <> ':') Do Dec(K);
  BaseName := Copy(P, K + 1, 255);
End;

Function JoinPath(P, N : String) : String;
Begin
  If (P = '') Or (P[Length(P)] = ':') Then JoinPath := P + N Else JoinPath := P + '/' + N;
End;

Function VolDisplay(V : String) : String;
Begin
  If V = 'WB' Then VolDisplay := 'Workbench'
  Else If V = 'RAM' Then VolDisplay := 'Ram Disk'
  Else If V = 'DF0' Then
  Begin
    If DfIn Then VolDisplay := DfName Else VolDisplay := 'DF0';
  End
  Else VolDisplay := V;
End;

{ nom de l'Amiga d'un chemin interne ("Workbench:Prefs") }
Function AmigaPath(P : String) : String;
Var V, Rs : String;
Begin
  SplitVol(P, V, Rs);
  AmigaPath := VolDisplay(V) + ':' + Rs;
End;

Function AsgFind(N : String) : LongInt;
Var I : LongInt;
Begin
  AsgFind := -1;
  N := UpStr(N);
  For I := 0 To AsgN - 1 Do
    If UpStr(AsgName[I]) = N Then
    Begin
      AsgFind := I;
      Exit;
    End;
End;

Procedure AsgSet(N, P : String);
Var I : LongInt;
Begin
  I := AsgFind(N);
  If I < 0 Then
  Begin
    If AsgN >= 32 Then Exit;
    I := AsgN; Inc(AsgN);
  End;
  AsgName[I] := N; AsgPath[I] := P;
  If P = '' Then
  Begin
    AsgName[I] := AsgName[AsgN - 1]; AsgPath[I] := AsgPath[AsgN - 1];
    Dec(AsgN);
  End;
End;

{ nom de l'Amiga -> chemin interne ; Base : repertoire courant }
Function Resolve(Name, Base : String) : String;
Var K, I : LongInt; Dv, Rs, P, C, V, R0 : String;
Begin
  FsErr := 0;
  K := Pos(':', Name);
  If K > 0 Then
  Begin
    Dv := UpStr(Copy(Name, 1, K - 1));
    Rs := Copy(Name, K + 1, 255);
    If Dv = '' Then
    Begin
      SplitVol(Base, V, R0);
      P := V + ':';
    End
    Else If (Dv = 'SYS') Or (Dv = 'WORKBENCH') Or (Dv = 'DH0') Or (Dv = 'WB') Then P := 'WB:'
    Else If (Dv = 'RAM') Or (Dv = 'RAM DISK') Then P := 'RAM:'
    Else If (Dv = 'DF0') Or (DfIn And (Dv = UpStr(DfName))) Then P := 'DF0:'
    Else
    Begin
      I := AsgFind(Dv);
      If I < 0 Then
      Begin
        FsErr := 218;
        Resolve := '';
        Exit;
      End;
      P := AsgPath[I];
    End;
  End
  Else
  Begin
    P := Base;
    Rs := Name;
  End;
  { composants }
  While Rs <> '' Do
  Begin
    K := Pos('/', Rs);
    If K = 0 Then Begin C := Rs; Rs := ''; End
    Else Begin C := Copy(Rs, 1, K - 1); Rs := Copy(Rs, K + 1, 255); End;
    If C = '' Then P := ParentPath(P)
    Else If C <> '.' Then P := JoinPath(P, C);
  End;
  Resolve := P;
End;

{ ---------------------------------------------------------- disque systeme }

Const
  NVDir = 19;
  VDirs : Array[1..NVDir] Of String[24] = ('C', 'Prefs', 'Prefs/Env-Archive', 'Prefs/Presets',
    'Utilities', 'Tools', 'System', 'Devs', 'Devs/Keymaps', 'S', 'L', 'Libs', 'Fonts',
    'Locale', 'Demos', 'Trashcan', 'Storage', 'Expansion', 'Devs/DOSDrivers');

Type
  TBuiltin = Record
    Dir : String[12];
    Name : String[27];
    Kind, Id, Size : LongInt;
  End;

Const
  NBuiltin = 125;
  { Id : numero de commande (C), de programme (outils), de bibliotheque }
  Builtins : Array[1..NBuiltin] Of TBuiltin = (
    (Dir:'C'; Name:'Assign'; Kind:VK_CMD; Id:1; Size:4232), (Dir:'C'; Name:'Avail'; Kind:VK_CMD; Id:2; Size:1932),
    (Dir:'C'; Name:'Break'; Kind:VK_CMD; Id:3; Size:452), (Dir:'C'; Name:'CD'; Kind:VK_CMD; Id:4; Size:720),
    (Dir:'C'; Name:'ChangeTaskPri'; Kind:VK_CMD; Id:5; Size:420), (Dir:'C'; Name:'Copy'; Kind:VK_CMD; Id:6; Size:6844),
    (Dir:'C'; Name:'Date'; Kind:VK_CMD; Id:7; Size:2328), (Dir:'C'; Name:'Delete'; Kind:VK_CMD; Id:8; Size:3200),
    (Dir:'C'; Name:'Dir'; Kind:VK_CMD; Id:9; Size:3520), (Dir:'C'; Name:'DiskChange'; Kind:VK_CMD; Id:10; Size:412),
    (Dir:'C'; Name:'Echo'; Kind:VK_CMD; Id:11; Size:620), (Dir:'C'; Name:'Ed'; Kind:VK_CMD; Id:12; Size:19976),
    (Dir:'C'; Name:'Else'; Kind:VK_CMD; Id:13; Size:204), (Dir:'C'; Name:'EndCLI'; Kind:VK_CMD; Id:14; Size:212),
    (Dir:'C'; Name:'EndIf'; Kind:VK_CMD; Id:15; Size:204), (Dir:'C'; Name:'EndShell'; Kind:VK_CMD; Id:16; Size:212),
    (Dir:'C'; Name:'Eval'; Kind:VK_CMD; Id:17; Size:2508), (Dir:'C'; Name:'Execute'; Kind:VK_CMD; Id:18; Size:4880),
    (Dir:'C'; Name:'Failat'; Kind:VK_CMD; Id:19; Size:332), (Dir:'C'; Name:'Format'; Kind:VK_CMD; Id:20; Size:2120),
    (Dir:'C'; Name:'Get'; Kind:VK_CMD; Id:21; Size:368), (Dir:'C'; Name:'GetEnv'; Kind:VK_CMD; Id:22; Size:368),
    (Dir:'C'; Name:'If'; Kind:VK_CMD; Id:23; Size:1112), (Dir:'C'; Name:'Info'; Kind:VK_CMD; Id:24; Size:1680),
    (Dir:'C'; Name:'Join'; Kind:VK_CMD; Id:25; Size:1020), (Dir:'C'; Name:'Lab'; Kind:VK_CMD; Id:26; Size:204),
    (Dir:'C'; Name:'List'; Kind:VK_CMD; Id:27; Size:7312), (Dir:'C'; Name:'MakeDir'; Kind:VK_CMD; Id:28; Size:520),
    (Dir:'C'; Name:'MakeLink'; Kind:VK_CMD; Id:29; Size:604), (Dir:'C'; Name:'Mount'; Kind:VK_CMD; Id:30; Size:3772),
    (Dir:'C'; Name:'NewCLI'; Kind:VK_CMD; Id:31; Size:380), (Dir:'C'; Name:'NewShell'; Kind:VK_CMD; Id:32; Size:380),
    (Dir:'C'; Name:'Path'; Kind:VK_CMD; Id:33; Size:1240), (Dir:'C'; Name:'Prompt'; Kind:VK_CMD; Id:34; Size:288),
    (Dir:'C'; Name:'Protect'; Kind:VK_CMD; Id:35; Size:1328), (Dir:'C'; Name:'Quit'; Kind:VK_CMD; Id:36; Size:300),
    (Dir:'C'; Name:'Relabel'; Kind:VK_CMD; Id:37; Size:624), (Dir:'C'; Name:'Rename'; Kind:VK_CMD; Id:38; Size:1084),
    (Dir:'C'; Name:'Resident'; Kind:VK_CMD; Id:39; Size:1532), (Dir:'C'; Name:'Run'; Kind:VK_CMD; Id:40; Size:552),
    (Dir:'C'; Name:'Search'; Kind:VK_CMD; Id:41; Size:2848), (Dir:'C'; Name:'Set'; Kind:VK_CMD; Id:42; Size:460),
    (Dir:'C'; Name:'SetClock'; Kind:VK_CMD; Id:43; Size:668), (Dir:'C'; Name:'SetDate'; Kind:VK_CMD; Id:44; Size:928),
    (Dir:'C'; Name:'SetEnv'; Kind:VK_CMD; Id:45; Size:460), (Dir:'C'; Name:'Skip'; Kind:VK_CMD; Id:46; Size:236),
    (Dir:'C'; Name:'Sort'; Kind:VK_CMD; Id:47; Size:2556), (Dir:'C'; Name:'Stack'; Kind:VK_CMD; Id:48; Size:536),
    (Dir:'C'; Name:'Status'; Kind:VK_CMD; Id:49; Size:1236), (Dir:'C'; Name:'Type'; Kind:VK_CMD; Id:50; Size:1584),
    (Dir:'C'; Name:'Unset'; Kind:VK_CMD; Id:51; Size:304), (Dir:'C'; Name:'UnsetEnv'; Kind:VK_CMD; Id:52; Size:304),
    (Dir:'C'; Name:'Version'; Kind:VK_CMD; Id:53; Size:1852), (Dir:'C'; Name:'Wait'; Kind:VK_CMD; Id:54; Size:760),
    (Dir:'C'; Name:'Which'; Kind:VK_CMD; Id:55; Size:960), (Dir:'C'; Name:'Why'; Kind:VK_CMD; Id:56; Size:292),
    (Dir:'C'; Name:'Alias'; Kind:VK_CMD; Id:57; Size:300), (Dir:'C'; Name:'Ask'; Kind:VK_CMD; Id:58; Size:480),
    (Dir:'C'; Name:'CPU'; Kind:VK_CMD; Id:59; Size:900), (Dir:'C'; Name:'Asm'; Kind:VK_CMD; Id:60; Size:15872),
    (Dir:'C'; Name:'Cls'; Kind:VK_CMD; Id:61; Size:180), (Dir:'C'; Name:'History'; Kind:VK_CMD; Id:62; Size:300),
    (Dir:'C'; Name:'LoadWB'; Kind:VK_CMD; Id:63; Size:536), (Dir:'C'; Name:'Lock'; Kind:VK_CMD; Id:64; Size:640),
    (Dir:'C'; Name:'IconX'; Kind:VK_CMD; Id:65; Size:1200), (Dir:'C'; Name:'Beep'; Kind:VK_CMD; Id:66; Size:200),
    (Dir:'C'; Name:'SetPatch'; Kind:VK_CMD; Id:67; Size:2620),
    { Preferences }
    (Dir:'Prefs'; Name:'Time'; Kind:VK_TOOL; Id:10; Size:5432), (Dir:'Prefs'; Name:'Palette'; Kind:VK_TOOL; Id:11; Size:9880),
    (Dir:'Prefs'; Name:'ScreenMode'; Kind:VK_TOOL; Id:12; Size:8456), (Dir:'Prefs'; Name:'Locale'; Kind:VK_TOOL; Id:13; Size:7620),
    (Dir:'Prefs'; Name:'Pointer'; Kind:VK_TOOL; Id:14; Size:11344), (Dir:'Prefs'; Name:'WBPattern'; Kind:VK_TOOL; Id:15; Size:9752),
    (Dir:'Prefs'; Name:'Input'; Kind:VK_TOOL; Id:16; Size:6328), (Dir:'Prefs'; Name:'Font'; Kind:VK_TOOL; Id:17; Size:7808),
    (Dir:'Prefs'; Name:'Sound'; Kind:VK_TOOL; Id:18; Size:6900), (Dir:'Prefs'; Name:'Serial'; Kind:VK_TOOL; Id:19; Size:6532),
    (Dir:'Prefs'; Name:'Printer'; Kind:VK_TOOL; Id:20; Size:8112), (Dir:'Prefs'; Name:'IControl'; Kind:VK_TOOL; Id:21; Size:6544),
    (Dir:'Prefs'; Name:'Overscan'; Kind:VK_TOOL; Id:22; Size:7660),
    { Utilitaires et outils }
    (Dir:'Utilities'; Name:'Clock'; Kind:VK_TOOL; Id:30; Size:14508), (Dir:'Utilities'; Name:'MultiView'; Kind:VK_TOOL; Id:31; Size:12880),
    (Dir:'Utilities'; Name:'NotePad'; Kind:VK_TOOL; Id:32; Size:21640), (Dir:'Utilities'; Name:'Calculator'; Kind:VK_TOOL; Id:33; Size:9628),
    (Dir:'Utilities'; Name:'More'; Kind:VK_TOOL; Id:34; Size:5728), (Dir:'Tools'; Name:'IconEdit'; Kind:VK_TOOL; Id:35; Size:25432),
    (Dir:'Tools'; Name:'Calculator'; Kind:VK_TOOL; Id:33; Size:9628), (Dir:'Tools'; Name:'Memoire'; Kind:VK_TOOL; Id:36; Size:4012),
    (Dir:'Tools'; Name:'KeyShow'; Kind:VK_TOOL; Id:37; Size:6480), (Dir:'Tools'; Name:'Joystick'; Kind:VK_TOOL; Id:38; Size:4216),
    (Dir:'System'; Name:'Shell'; Kind:VK_TOOL; Id:40; Size:3912), (Dir:'System'; Name:'Format'; Kind:VK_TOOL; Id:41; Size:9672),
    (Dir:'System'; Name:'DiskCopy'; Kind:VK_TOOL; Id:42; Size:7036), (Dir:'System'; Name:'FixFonts'; Kind:VK_TOOL; Id:43; Size:1820),
    (Dir:'System'; Name:'NoFastMem'; Kind:VK_TOOL; Id:44; Size:1004), (Dir:'System'; Name:'RexxMast'; Kind:VK_TOOL; Id:45; Size:2508),
    { bibliotheques (dans la ROM de l'hote) }
    (Dir:'Libs'; Name:'asl.library'; Kind:VK_LIB; Id:7; Size:32012), (Dir:'Libs'; Name:'gadtools.library'; Kind:VK_LIB; Id:6; Size:13392),
    (Dir:'Libs'; Name:'icon.library'; Kind:VK_LIB; Id:8; Size:12208), (Dir:'Libs'; Name:'diskfont.library'; Kind:VK_LIB; Id:11; Size:11896),
    (Dir:'Libs'; Name:'mathtrans.library'; Kind:VK_LIB; Id:14; Size:5340), (Dir:'Libs'; Name:'mathieeedoubbas.library'; Kind:VK_LIB; Id:15; Size:1748),
    (Dir:'Libs'; Name:'mathieeedoubtrans.library'; Kind:VK_LIB; Id:16; Size:12452), (Dir:'Libs'; Name:'mathieeesingbas.library'; Kind:VK_LIB; Id:17; Size:1580),
    (Dir:'Libs'; Name:'locale.library'; Kind:VK_LIB; Id:19; Size:19256), (Dir:'Libs'; Name:'commodities.library'; Kind:VK_LIB; Id:20; Size:12392),
    (Dir:'Libs'; Name:'iffparse.library'; Kind:VK_LIB; Id:22; Size:11592), (Dir:'Libs'; Name:'lowlevel.library'; Kind:VK_LIB; Id:26; Size:9008),
    (Dir:'Libs'; Name:'translator.library'; Kind:VK_LIB; Id:25; Size:4408), (Dir:'Libs'; Name:'workbench.library'; Kind:VK_LIB; Id:9; Size:2120),
    (Dir:'Fonts'; Name:'topaz.font'; Kind:VK_FONT; Id:0; Size:264), (Dir:'Fonts'; Name:'Plaque.font'; Kind:VK_FONT; Id:1; Size:264),
    (Dir:'Devs'; Name:'clipboard.device'; Kind:VK_DEV; Id:42; Size:7192), (Dir:'Devs'; Name:'parallel.device'; Kind:VK_DEV; Id:40; Size:4012),
    (Dir:'Devs'; Name:'serial.device'; Kind:VK_DEV; Id:39; Size:5220), (Dir:'Devs'; Name:'printer.device'; Kind:VK_DEV; Id:41; Size:25672),
    (Dir:'Devs'; Name:'system-configuration'; Kind:VK_TEXT; Id:4; Size:232),
    (Dir:'Devs/Keymaps'; Name:'f'; Kind:VK_KEYMAP; Id:1; Size:1360), (Dir:'Devs/Keymaps'; Name:'usa'; Kind:VK_KEYMAP; Id:0; Size:1360),
    (Dir:'S'; Name:'Startup-Sequence'; Kind:VK_TEXT; Id:1; Size:0), (Dir:'S'; Name:'Shell-Startup'; Kind:VK_TEXT; Id:2; Size:0),
    (Dir:'S'; Name:'User-Startup'; Kind:VK_TEXT; Id:3; Size:0), (Dir:'L'; Name:'Ram-Handler'; Kind:VK_LIB; Id:0; Size:7232),
    (Dir:''; Name:'Disk.info'; Kind:VK_TEXT; Id:5; Size:0),
    (Dir:'Utilities'; Name:'Lisez-moi'; Kind:VK_TEXT; Id:6; Size:0));

Function BuiltinText(Id : LongInt) : String;
Var S, NL : String;
Begin
  NL := Chr(10);
  Case Id Of
    1 : S := '; S:Startup-Sequence d''AMIGA (OS2-Zero)' + NL + 'SetPatch QUIET' + NL + 'C:Assign ENV: RAM:Env' + NL +
             'C:Assign T: RAM:T' + NL + 'C:Execute S:User-Startup' + NL + 'C:LoadWB' + NL + 'EndCLI >NIL:' + NL;
    2 : S := '; S:Shell-Startup' + NL + 'Prompt "%N.%S> "' + NL + 'Alias Clear "Echo *"*E[0;0H*E[J*" NOLINE"' + NL;
    3 : S := '; S:User-Startup : commandes ajoutees par l''utilisateur' + NL;
    4 : S := 'AMIGA-OS2Z' + NL;
    5 : S := '';
    6 : S := 'AMIGA pour OS2-Zero' + NL + NL + 'Ce disque contient les commandes (C), les preferences' + NL +
             '(Prefs), les utilitaires et des programmes de demonstration' + NL + '(Demos), qui sont de vrais executables 68000.' + NL;
  Else
    S := '';
  End;
  BuiltinText := S;
End;

Function IsVDir(P : String) : Boolean;
Var I : LongInt;
Begin
  IsVDir := False;
  P := UpStr(P);
  For I := 1 To NVDir Do
    If UpStr(VDirs[I]) = P Then
    Begin
      IsVDir := True;
      Exit;
    End;
End;

{ chemin de l'hote d'un chemin du disque systeme (sans le "WB:") }
Function HostOf(Rs : String) : String;
Var I : LongInt;
Begin
  For I := 0 To IdxN - 1 Do
    If UpStr(IdxV[I]) = UpStr(Rs) Then
    Begin
      HostOf := HostRoot + HSep + IdxH[I];
      Exit;
    End;
  For I := 1 To Length(Rs) Do If Rs[I] = '/' Then Rs[I] := HSep;
  If Rs = '' Then HostOf := HostRoot Else HostOf := HostRoot + HSep + Rs;
End;

Function BuiltinAt(Rs : String) : LongInt;
Var I : LongInt; U : String;
Begin
  BuiltinAt := 0;
  U := UpStr(Rs);
  For I := 1 To NBuiltin Do
    If UpStr(JoinPath(Builtins[I].Dir, Builtins[I].Name)) = U Then
    Begin
      BuiltinAt := I;
      Exit;
    End;
End;

Procedure HostEnt(Var E : TEnt; Var F : THFind);
Begin
  E.IsDir := (F.Attr And $10) <> 0;
  E.Size := F.Size;
  HostStamp(F.FDate, F.FTime, E.Days, E.Mins, E.Ticks);
  E.Prot := 0;
  If (F.Attr And 1) <> 0 Then E.Prot := 5;
  E.Kind := VK_HOST; E.Id := 0; E.Comment := '';
End;

Procedure EntBuiltin(Var E : TEnt; I : LongInt);
Var S : String;
Begin
  E.Name := Builtins[I].Name;
  E.IsDir := False;
  E.Size := Builtins[I].Size;
  If Builtins[I].Kind = VK_TEXT Then
  Begin
    S := BuiltinText(Builtins[I].Id);
    E.Size := Length(S);
  End;
  E.Days := DaysOf(2026, 12, 20); E.Mins := 600; E.Ticks := 0;
  E.Prot := 5;
  If Builtins[I].Kind = VK_CMD Then E.Prot := $25;
  E.Kind := Builtins[I].Kind; E.Id := Builtins[I].Id;
  E.Comment := ''; E.Host := '';
End;

Procedure EntDir(Var E : TEnt; N : String);
Begin
  E.Name := N; E.IsDir := True; E.Size := 0;
  E.Days := DaysOf(2026, 12, 20); E.Mins := 600; E.Ticks := 0;
  E.Prot := 0; E.Kind := VK_DIR; E.Id := 0; E.Comment := ''; E.Host := '';
End;

{ informations sur un objet (False : n'existe pas) }
Function VStat(P : String; Var E : TEnt) : Boolean;
Var V, Rs, Hp : String; I, N : LongInt; F : THFind;
Begin
  VStat := False;
  FillChar(E, SizeOf(E), 0);
  SplitVol(P, V, Rs);
  If V = 'WB' Then
  Begin
    If Rs = '' Then
    Begin
      EntDir(E, 'Workbench');
      E.Prot := 0;
      VStat := True;
      Exit;
    End;
    For I := 0 To IdxN - 1 Do
      If UpStr(IdxV[I]) = UpStr(Rs) Then
      Begin
        Hp := HostRoot + HSep + IdxH[I];
        If HFindFirst(Hp, $37, F) Then
        Begin
          HostEnt(E, F);
          HFindClose(F);
          E.Name := BaseName(Rs); E.Host := Hp;
          VStat := True;
        End;
        Exit;
      End;
    If IsVDir(Rs) Then
    Begin
      EntDir(E, BaseName(Rs));
      VStat := True;
      Exit;
    End;
    I := BuiltinAt(Rs);
    If I > 0 Then
    Begin
      EntBuiltin(E, I);
      VStat := True;
      Exit;
    End;
    Hp := HostOf(Rs);
    If HFindFirst(Hp, $37, F) Then
    Begin
      HostEnt(E, F);
      HFindClose(F);
      E.Name := BaseName(Rs); E.Host := Hp;
      VStat := True;
    End;
    Exit;
  End;
  { volumes en memoire }
  If V = 'RAM' Then N := RamRoot
  Else If (V = 'DF0') And DfIn Then N := DfRoot
  Else
  Begin
    FsErr := 226;
    Exit;
  End;
  While Rs <> '' Do
  Begin
    I := Pos('/', Rs);
    If I = 0 Then Begin Hp := Rs; Rs := ''; End
    Else Begin Hp := Copy(Rs, 1, I - 1); Rs := Copy(Rs, I + 1, 255); End;
    N := NodeChild(N, Hp);
    If N < 0 Then Exit;
  End;
  E.Name := Nd^[N].Name; E.IsDir := Nd^[N].IsDir; E.Size := Nd^[N].Size;
  E.Days := Nd^[N].Days; E.Mins := Nd^[N].Mins; E.Ticks := Nd^[N].Ticks;
  E.Prot := Nd^[N].Prot; E.Comment := Nd^[N].Comment;
  E.Kind := VK_MEM; E.Id := N;
  VStat := True;
End;

Function VNode(P : String) : LongInt;
Var E : TEnt;
Begin
  VNode := -1;
  If VStat(P, E) And (E.Kind = VK_MEM) Then VNode := E.Id;
End;

Procedure EntAdd(Var E : TEnt);
Var I : LongInt;
Begin
  For I := 0 To EntN - 1 Do
    If UpStr(Ent^[I].Name) = UpStr(E.Name) Then Exit;
  If EntN < MaxEnt Then
  Begin
    Ent^[EntN] := E;
    Inc(EntN);
  End;
End;

{ contenu d'un tiroir dans Ent^[0..EntN-1] }
Function VList(P : String) : Boolean;
Var V, Rs, Up, D, Hp, Nm : String; I, K, N : LongInt; E : TEnt; F : THFind; Ok, Skip : Boolean;
Begin
  EntN := 0;
  VList := False;
  If Not VStat(P, E) Or Not E.IsDir Then Exit;
  VList := True;
  SplitVol(P, V, Rs);
  If V = 'WB' Then
  Begin
    Up := UpStr(Rs);
    For I := 1 To NVDir Do
      If UpStr(ParentPath('WB:' + VDirs[I])) = UpStr('WB:' + Rs) Then
      Begin
        EntDir(E, BaseName(VDirs[I]));
        EntAdd(E);
      End;
    For I := 1 To NBuiltin Do
      If UpStr(Builtins[I].Dir) = Up Then
      Begin
        EntBuiltin(E, I);
        EntAdd(E);
      End;
    For I := 0 To IdxN - 1 Do
    Begin
      D := UpStr(ParentPath('WB:' + IdxV[I]));
      If D = UpStr('WB:' + Rs) Then
        If VStat('WB:' + IdxV[I], E) Then EntAdd(E);
    End;
    Hp := HostOf(Rs);
    Ok := HFindFirst(Hp + HSep + '*', $37, F);
    While Ok Do
    Begin
      Nm := F.Name;
      Skip := (Nm = '.') Or (Nm = '..') Or (UpStr(Nm) = 'AMIGA.IDX') Or (UpStr(Nm) = 'AMIGA.CFG');
      If (Rs = '') And Not Skip Then
        For K := 0 To IdxN - 1 Do
          If UpStr(IdxH[K]) = UpStr(Nm) Then Skip := True;
      If Not Skip Then
      Begin
        HostEnt(E, F);
        E.Name := Nm; E.Host := Hp + HSep + Nm;
        EntAdd(E);
      End;
      Ok := HFindNext(F);
    End;
    HFindClose(F);
    Exit;
  End;
  N := E.Id;
  For I := 0 To MaxNode - 1 Do
    If Nd^[I].Used And (Nd^[I].Parent = N) And (I <> N) Then
    Begin
      E.Name := Nd^[I].Name; E.IsDir := Nd^[I].IsDir; E.Size := Nd^[I].Size;
      E.Days := Nd^[I].Days; E.Mins := Nd^[I].Mins; E.Ticks := Nd^[I].Ticks;
      E.Prot := Nd^[I].Prot; E.Comment := Nd^[I].Comment; E.Kind := VK_MEM; E.Id := I;
      EntAdd(E);
    End;
End;

Function VolWritable(V : String) : Boolean;
Begin
  If V = 'DF0' Then VolWritable := DfIn And Not DfProt
  Else VolWritable := True;
End;

Function VMkDir(P : String) : Boolean;
Var V, Rs : String; E : TEnt; Pn, N : LongInt;
Begin
  VMkDir := False;
  If VStat(P, E) Then Begin FsErr := 203; Exit; End;
  SplitVol(P, V, Rs);
  If Not VolWritable(V) Then Begin FsErr := 214; Exit; End;
  If V = 'WB' Then
  Begin
    VMkDir := HMkDir(HostOf(Rs));
    If Not HDirExists(HostOf(Rs)) Then FsErr := 214 Else VMkDir := True;
    Exit;
  End;
  Pn := VNode(ParentPath(P));
  If (Pn < 0) Or Not Nd^[Pn].IsDir Then Begin FsErr := 205; Exit; End;
  N := NodeNew(Pn, Nd^[Pn].Vol, BaseName(P), True);
  If N < 0 Then Begin FsErr := 221; Exit; End;
  If V = 'DF0' Then DfDirty := True;
  VMkDir := True;
End;

Function VDelete(P : String) : Boolean;
Var V, Rs : String; E : TEnt; I : LongInt;
Begin
  VDelete := False;
  If Not VStat(P, E) Then Begin FsErr := 205; Exit; End;
  SplitVol(P, V, Rs);
  If Not VolWritable(V) Then Begin FsErr := 214; Exit; End;
  If (E.Prot And 1) <> 0 Then Begin FsErr := 222; Exit; End;
  If E.Kind = VK_MEM Then
  Begin
    If Nd^[E.Id].IsDir Then
      For I := 0 To MaxNode - 1 Do
        If Nd^[I].Used And (Nd^[I].Parent = E.Id) And (I <> E.Id) Then
        Begin
          FsErr := 216;
          Exit;
        End;
    If Nd^[E.Id].Open > 0 Then Begin FsErr := 202; Exit; End;
    NodeFree(E.Id);
    If V = 'DF0' Then DfDirty := True;
    VDelete := True;
    Exit;
  End;
  If E.Kind <> VK_HOST Then Begin FsErr := 214; Exit; End;
  If E.IsDir Then VDelete := HRmDir(E.Host) Else VDelete := HDelete(E.Host);
  If VStat(P, E) Then FsErr := 214 Else VDelete := True;
End;

Function VRename(A, B : String) : Boolean;
Var Va, Vb, Ra, Rb : String; E, E2 : TEnt; Pn : LongInt;
Begin
  VRename := False;
  If Not VStat(A, E) Then Begin FsErr := 205; Exit; End;
  If VStat(B, E2) And (UpStr(A) <> UpStr(B)) Then Begin FsErr := 203; Exit; End;
  SplitVol(A, Va, Ra); SplitVol(B, Vb, Rb);
  If Va <> Vb Then Begin FsErr := 215; Exit; End;
  If Not VolWritable(Va) Then Begin FsErr := 214; Exit; End;
  If E.Kind = VK_MEM Then
  Begin
    Pn := VNode(ParentPath(B));
    If (Pn < 0) Or Not Nd^[Pn].IsDir Then Begin FsErr := 205; Exit; End;
    Nd^[E.Id].Parent := Pn;
    Nd^[E.Id].Name := Copy(BaseName(B), 1, 30);
    If Va = 'DF0' Then DfDirty := True;
    VRename := True;
    Exit;
  End;
  If E.Kind <> VK_HOST Then Begin FsErr := 214; Exit; End;
  VRename := HRename(E.Host, HostOf(Rb));
End;

Function VSetProt(P : String; Pr : LongInt) : Boolean;
Var E : TEnt; V, Rs : String;
Begin
  VSetProt := False;
  If Not VStat(P, E) Then Begin FsErr := 205; Exit; End;
  SplitVol(P, V, Rs);
  If E.Kind = VK_MEM Then
  Begin
    Nd^[E.Id].Prot := Pr;
    If V = 'DF0' Then DfDirty := True;
  End
  Else If E.Kind = VK_HOST Then
  Begin
    If (Pr And 5) = 5 Then HSetAttr(E.Host, 1) Else HSetAttr(E.Host, 0);
  End;
  VSetProt := True;
End;

Function VSetComment(P, C : String) : Boolean;
Var E : TEnt;
Begin
  VSetComment := False;
  If Not VStat(P, E) Then Begin FsErr := 205; Exit; End;
  If E.Kind = VK_MEM Then Nd^[E.Id].Comment := C;
  VSetComment := True;
End;

{ ---------------------------------------------------------- fichiers ouverts }

Const
  MaxVF = 64;
  VF_HOST = 1; VF_MEM = 2; VF_TEXT = 3; VF_NIL = 4; VF_CON = 5;

Type
  TVFile = Record
    Kind : LongInt;
    H, Node, Pos, Con : LongInt;
    Path : String[160];
    Txt : PBytes;
    TxtLen : LongInt;
    Wr : Boolean;
    Fh : LongInt;                       { FileHandle de l'Amiga }
    UnGet : LongInt;
  End;

Var
  VF : Array[1..MaxVF] Of TVFile;

Function VFNew : LongInt;
Var I : LongInt;
Begin
  VFNew := 0;
  For I := 1 To MaxVF Do
    If VF[I].Kind = 0 Then
    Begin
      FillChar(VF[I], SizeOf(TVFile), 0);
      VF[I].UnGet := -1;
      VFNew := I;
      Exit;
    End;
End;

{ Mode : 1005 lecture, 1006 nouveau, 1004 lecture-ecriture }
Function VOpen(P : String; Mode : LongInt) : LongInt;
Var I, N, Pn, Len : LongInt; E : TEnt; V, Rs, S : String; Ex : Boolean;
Begin
  VOpen := 0;
  I := VFNew;
  If I = 0 Then Begin FsErr := 103; Exit; End;
  Ex := VStat(P, E);
  If Ex And E.IsDir Then Begin FsErr := 212; Exit; End;
  SplitVol(P, V, Rs);
  VF[I].Path := P;
  If (Mode = 1005) And Not Ex Then Begin FsErr := 205; Exit; End;
  If (Mode <> 1005) And Not VolWritable(V) Then Begin FsErr := 214; Exit; End;
  If (Mode = 1004) And Not Ex Then Mode := 1006;
  If Ex And (E.Kind <> VK_HOST) And (E.Kind <> VK_MEM) Then
  Begin
    If Mode <> 1005 Then Begin FsErr := 223; Exit; End;
    { fichier integre : contenu genere }
    VF[I].Kind := VF_TEXT;
    If E.Kind = VK_TEXT Then S := BuiltinText(E.Id)
    Else S := 'AMIGA' + Chr(0) + E.Name + Chr(0);
    Len := Length(S);
    If E.Kind <> VK_TEXT Then Len := E.Size;
    VF[I].Txt := BigMem(Len + 16);
    FillChar(VF[I].Txt^, Len + 16, 0);
    For N := 1 To Length(S) Do If N <= Len Then VF[I].Txt^[N - 1] := Ord(S[N]);
    VF[I].TxtLen := Len;
    VOpen := I;
    Exit;
  End;
  If V = 'WB' Then
  Begin
    If Ex Then S := E.Host Else S := HostOf(Rs);
    If Mode = 1006 Then N := HCreate(S)
    Else If Mode = 1004 Then N := HOpen(S, 2)
    Else N := HOpen(S, 0);
    If N < 0 Then
    Begin
      If Mode = 1005 Then FsErr := 202 Else FsErr := 214;
      Exit;
    End;
    VF[I].Kind := VF_HOST; VF[I].H := N; VF[I].Wr := Mode <> 1005;
    VOpen := I;
    Exit;
  End;
  If Ex Then N := E.Id
  Else
  Begin
    Pn := VNode(ParentPath(P));
    If (Pn < 0) Or Not Nd^[Pn].IsDir Then Begin FsErr := 205; Exit; End;
    N := NodeNew(Pn, Nd^[Pn].Vol, BaseName(P), False);
    If N < 0 Then Begin FsErr := 221; Exit; End;
  End;
  If Mode = 1006 Then
  Begin
    Nd^[N].Size := 0;
    NowStamp(Nd^[N].Days, Nd^[N].Mins, Nd^[N].Ticks);
  End;
  If (Mode <> 1005) And (V = 'DF0') Then DfDirty := True;
  VF[I].Kind := VF_MEM; VF[I].Node := N; VF[I].Wr := Mode <> 1005;
  Inc(Nd^[N].Open);
  VOpen := I;
End;

Procedure VClose(I : LongInt);
Begin
  If (I < 1) Or (I > MaxVF) Then Exit;
  Case VF[I].Kind Of
    VF_HOST : HClose(VF[I].H);
    VF_MEM : If Nd^[VF[I].Node].Open > 0 Then Dec(Nd^[VF[I].Node].Open);
    VF_TEXT : If VF[I].Txt <> Nil Then BigFree(VF[I].Txt, VF[I].TxtLen + 16);
  End;
  VF[I].Kind := 0;
End;

{ lecture vers la memoire de l'Amiga }
Function VRead(I, A, N : LongInt) : LongInt;
Var K, Got : LongInt;
Begin
  VRead := -1;
  If N < 0 Then Exit;
  If (A < 0) Or (A + N > MemTop) Then N := MaxL(0, MemTop - A);
  Got := 0;
  Case VF[I].Kind Of
    VF_HOST : Got := HRead(VF[I].H, Mem^[A], N);
    VF_MEM :
      Begin
        K := VF[I].Node;
        Got := MinL(N, Nd^[K].Size - VF[I].Pos);
        If Got < 0 Then Got := 0;
        If Got > 0 Then Move(Nd^[K].Data^[VF[I].Pos], Mem^[A], Got);
        VF[I].Pos := VF[I].Pos + Got;
      End;
    VF_TEXT :
      Begin
        Got := MinL(N, VF[I].TxtLen - VF[I].Pos);
        If Got < 0 Then Got := 0;
        If Got > 0 Then Move(VF[I].Txt^[VF[I].Pos], Mem^[A], Got);
        VF[I].Pos := VF[I].Pos + Got;
      End;
    VF_NIL : Got := 0;
  Else
    Exit;
  End;
  VRead := Got;
End;

Function VWrite(I, A, N : LongInt) : LongInt;
Var K : LongInt;
Begin
  VWrite := -1;
  If N < 0 Then Exit;
  If (A < 0) Or (A + N > MemTop) Then N := MaxL(0, MemTop - A);
  Case VF[I].Kind Of
    VF_HOST : VWrite := HWrite(VF[I].H, Mem^[A], N);
    VF_MEM :
      Begin
        K := VF[I].Node;
        NodeGrow(K, VF[I].Pos + N);
        If Nd^[K].Cap < VF[I].Pos + N Then Begin FsErr := 221; Exit; End;
        If VF[I].Pos > Nd^[K].Size Then FillChar(Nd^[K].Data^[Nd^[K].Size], VF[I].Pos - Nd^[K].Size, 0);
        If N > 0 Then Move(Mem^[A], Nd^[K].Data^[VF[I].Pos], N);
        VF[I].Pos := VF[I].Pos + N;
        If VF[I].Pos > Nd^[K].Size Then Nd^[K].Size := VF[I].Pos;
        NowStamp(Nd^[K].Days, Nd^[K].Mins, Nd^[K].Ticks);
        If Nd^[K].Vol = 1 Then DfDirty := True;
        VWrite := N;
      End;
    VF_NIL : VWrite := N;
  End;
End;

Function VSize(I : LongInt) : LongInt;
Begin
  Case VF[I].Kind Of
    VF_HOST : VSize := HSize(VF[I].H);
    VF_MEM : VSize := Nd^[VF[I].Node].Size;
    VF_TEXT : VSize := VF[I].TxtLen;
  Else
    VSize := 0;
  End;
End;

{ renvoie l'ancienne position, -1 en cas d'erreur }
Function VSeek(I, P, M : LongInt) : LongInt;
Var Old, Np, Sz : LongInt;
Begin
  If VF[I].Kind = VF_HOST Then Old := HSeek(VF[I].H, 0, 1) Else Old := VF[I].Pos;
  Sz := VSize(I);
  Case M Of
    -1 : Np := P;
    1 : Np := Sz + P;
  Else
    Np := Old + P;
  End;
  If (Np < 0) Or (Np > Sz) Then
  Begin
    FsErr := 219;
    VSeek := -1;
    Exit;
  End;
  If VF[I].Kind = VF_HOST Then HSeek(VF[I].H, Np, 0) Else VF[I].Pos := Np;
  VSeek := Old;
End;

Function VPos(I : LongInt) : LongInt;
Begin
  If VF[I].Kind = VF_HOST Then VPos := HSeek(VF[I].H, 0, 1) Else VPos := VF[I].Pos;
End;

{ fichier entier d'un chemin interne vers un tampon de l'hote }
Function VLoad(P : String; Var B : PBytes; Var Len : LongInt) : Boolean;
Var E : TEnt; S : String; I : LongInt;
Begin
  VLoad := False; B := Nil; Len := 0;
  If Not VStat(P, E) Or E.IsDir Then Exit;
  If E.Kind = VK_HOST Then
  Begin
    VLoad := HLoad(E.Host, B, Len);
    Exit;
  End;
  If E.Kind = VK_MEM Then
  Begin
    Len := Nd^[E.Id].Size;
    B := BigMem(Len + 16);
    If Len > 0 Then Move(Nd^[E.Id].Data^, B^, Len);
    VLoad := True;
    Exit;
  End;
  If E.Kind = VK_TEXT Then
  Begin
    S := BuiltinText(E.Id);
    Len := Length(S);
    B := BigMem(Len + 16);
    For I := 1 To Len Do B^[I - 1] := Ord(S[I]);
    VLoad := True;
  End;
End;

{ ecrit un tampon de l'hote dans un fichier (cree ou remplace) }
Function VSave(P : String; B : PBytes; Len : LongInt) : Boolean;
Var I, A, K, N : LongInt;
Begin
  VSave := False;
  I := VOpen(P, 1006);
  If I = 0 Then Exit;
  If VF[I].Kind = VF_HOST Then
    VSave := HWrite(VF[I].H, B^, Len) = Len
  Else If VF[I].Kind = VF_MEM Then
  Begin
    K := VF[I].Node;
    NodeGrow(K, Len);
    If Len > 0 Then Move(B^, Nd^[K].Data^, Len);
    Nd^[K].Size := Len;
    VSave := True;
  End;
  VClose(I);
  If A = 0 Then ;
  If N = 0 Then ;
End;

{ ---------------------------------------------------------- disquette .ADF }

Var
  Adf : PBytes;

Function AdfL(B, O : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := B * 512 + O;
  AdfL := (LongInt(Adf^[A]) Shl 24) Or (LongInt(Adf^[A + 1]) Shl 16) Or (LongInt(Adf^[A + 2]) Shl 8) Or Adf^[A + 3];
End;

Procedure AdfPL(B, O, V : LongInt);
Var A : LongInt;
Begin
  A := B * 512 + O;
  Adf^[A] := (V Shr 24) And 255; Adf^[A + 1] := (V Shr 16) And 255;
  Adf^[A + 2] := (V Shr 8) And 255; Adf^[A + 3] := V And 255;
End;

Function AdfName(B, O : LongInt) : String;
Var S : String; N, K : LongInt;
Begin
  N := Adf^[B * 512 + O];
  If N > 30 Then N := 30;
  S := '';
  For K := 1 To N Do S := S + Chr(Adf^[B * 512 + O + K]);
  AdfName := S;
End;

Var
  AdfFfs : Boolean;
  AdfDepth : LongInt;

Procedure AdfFile(B, Node : LongInt);
Var Size, Got, Hdr, I, Blk, N, Cnt : LongInt;
Begin
  Size := AdfL(B, 324);
  If (Size < 0) Or (Size > 1000000) Then Size := 0;
  NodeGrow(Node, Size + 1);
  Got := 0; Hdr := B; Cnt := 0;
  While (Got < Size) And (Hdr > 1) And (Hdr < 1760) And (Cnt < 2000) Do
  Begin
    For I := 0 To 71 Do
    Begin
      If Got >= Size Then Break;
      Blk := AdfL(Hdr, 308 - I * 4);
      If (Blk < 2) Or (Blk >= 1760) Then Break;
      Inc(Cnt);
      If AdfFfs Then
      Begin
        N := MinL(512, Size - Got);
        Move(Adf^[Blk * 512], Nd^[Node].Data^[Got], N);
      End
      Else
      Begin
        N := MinL(AdfL(Blk, 12), MinL(488, Size - Got));
        If N < 0 Then N := 0;
        Move(Adf^[Blk * 512 + 24], Nd^[Node].Data^[Got], N);
      End;
      Got := Got + N;
    End;
    Hdr := AdfL(Hdr, 504);
  End;
  Nd^[Node].Size := Got;
End;

Procedure AdfDir(B, Parent : LongInt);
Var H, K, N, St, Cnt : LongInt; Nm : String;
Begin
  Inc(AdfDepth);
  If AdfDepth > 20 Then Begin Dec(AdfDepth); Exit; End;
  For H := 0 To 71 Do
  Begin
    K := AdfL(B, 24 + H * 4);
    Cnt := 0;
    While (K > 1) And (K < 1760) And (Cnt < 500) Do
    Begin
      Inc(Cnt);
      St := AdfL(K, 508);
      Nm := AdfName(K, 432);
      If St = ST_USERDIR Then
      Begin
        N := NodeNew(Parent, 1, Nm, True);
        If N >= 0 Then
        Begin
          Nd^[N].Days := AdfL(K, 420); Nd^[N].Mins := AdfL(K, 424); Nd^[N].Ticks := AdfL(K, 428);
          Nd^[N].Prot := AdfL(K, 320);
          AdfDir(K, N);
        End;
      End
      Else If St = ST_FILE Then
      Begin
        N := NodeNew(Parent, 1, Nm, False);
        If N >= 0 Then
        Begin
          Nd^[N].Days := AdfL(K, 420); Nd^[N].Mins := AdfL(K, 424); Nd^[N].Ticks := AdfL(K, 428);
          Nd^[N].Prot := AdfL(K, 320);
          Nd^[N].Comment := AdfName(K, 328);
          AdfFile(K, N);
        End;
      End;
      K := AdfL(K, 496);
    End;
  End;
  Dec(AdfDepth);
End;

Procedure DfEject; Forward;

{ insere une image .ADF dans DF0: }
Function DfInsert(Path : String) : Boolean;
Var Len : LongInt; B : PBytes; Ok : Boolean;
Begin
  DfInsert := False;
  DfEject;
  If Not HLoad(Path, B, Len) Then Exit;
  If Len < 901120 Then
  Begin
    BigFree(B, Len + 16);
    Exit;
  End;
  Adf := B;
  DfRoot := NodeNew(-1, 1, 'DF0', True);
  Nd^[DfRoot].Parent := DfRoot;
  Ok := (Adf^[0] = Ord('D')) And (Adf^[1] = Ord('O')) And (Adf^[2] = Ord('S')) And (AdfL(880, 508) = ST_ROOT);
  If Ok Then
  Begin
    AdfFfs := (Adf^[3] And 1) <> 0;
    DfName := AdfName(880, 432);
    AdfDepth := 0;
    AdfDir(880, DfRoot);
  End
  Else DfName := 'NDOS';
  DfPath := Path;
  DfIn := True; DfDirty := False;
  DfProt := (HGetAttr(Path) And 1) <> 0;
  BigFree(B, Len + 16);
  Adf := Nil;
  DfInsert := True;
End;

{ ecriture FFS de l'arbre de DF0: dans une image neuve }
Var
  AdfNext : LongInt;
  AdfFull : Boolean;
  AdfUsed : Array[0..1759] Of Boolean;

{ blocs : 882 a 1759 puis 2 a 879 }
Function AdfAlloc : LongInt;
Begin
  If AdfFull Then
  Begin
    AdfAlloc := 1759;
    Exit;
  End;
  AdfAlloc := AdfNext;
  AdfUsed[AdfNext] := True;
  Inc(AdfNext);
  If AdfNext = 1760 Then AdfNext := 2;
  If AdfNext = 880 Then AdfFull := True;
End;

Procedure AdfSum(B, O : LongInt);
Var I, S : LongInt;
Begin
  AdfPL(B, O, 0);
  S := 0;
  For I := 0 To 127 Do S := S + AdfL(B, I * 4);
  AdfPL(B, O, -S);
End;

Function AdfHash(Nm : String) : LongInt;
Var H, I, C : LongInt;
Begin
  H := Length(Nm);
  For I := 1 To Length(Nm) Do
  Begin
    C := Ord(Nm[I]);
    If (C >= 97) And (C <= 122) Then C := C - 32;
    If (C >= 224) And (C <= 254) And (C <> 247) Then C := C - 32;
    H := (H * 13 + C) And $7FF;
  End;
  AdfHash := H Mod 72;
End;

Procedure AdfPName(B, O : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max);
  Adf^[B * 512 + O] := Length(S);
  For K := 1 To Length(S) Do Adf^[B * 512 + O + K] := Ord(S[K]);
End;

Procedure AdfLink(Dir, Blk : LongInt; Nm : String);
Var H, K : LongInt;
Begin
  H := AdfHash(Nm);
  K := AdfL(Dir, 24 + H * 4);
  If K = 0 Then AdfPL(Dir, 24 + H * 4, Blk)
  Else
  Begin
    While AdfL(K, 496) <> 0 Do K := AdfL(K, 496);
    AdfPL(K, 496, Blk);
    AdfSum(K, 20);
  End;
End;

Procedure AdfWriteDir(Node, Blk : LongInt);
Var I, B, Hdr, Ext, N, Got, D, Sz, Cnt : LongInt;
Begin
  For I := 0 To MaxNode - 1 Do
    If Nd^[I].Used And (Nd^[I].Parent = Node) And (I <> Node) And Not AdfFull Then
    Begin
      B := AdfAlloc;
      AdfPL(B, 0, 2); AdfPL(B, 4, B);
      AdfPL(B, 320, Nd^[I].Prot);
      AdfPName(B, 328, Nd^[I].Comment, 79);
      AdfPL(B, 420, Nd^[I].Days); AdfPL(B, 424, Nd^[I].Mins); AdfPL(B, 428, Nd^[I].Ticks);
      AdfPName(B, 432, Nd^[I].Name, 30);
      AdfPL(B, 500, Blk);
      If Nd^[I].IsDir Then
      Begin
        AdfPL(B, 508, ST_USERDIR);
        AdfWriteDir(I, B);
      End
      Else
      Begin
        AdfPL(B, 508, ST_FILE);
        Sz := Nd^[I].Size;
        AdfPL(B, 324, Sz);
        Hdr := B; Got := 0; Cnt := 0; N := 0;
        While (Got < Sz) And Not AdfFull Do
        Begin
          If Cnt = 72 Then
          Begin
            AdfPL(Hdr, 8, 72);
            Ext := AdfAlloc;
            AdfPL(Ext, 0, 16); AdfPL(Ext, 4, Ext); AdfPL(Ext, 500, B); AdfPL(Ext, 508, ST_FILE);
            AdfPL(Hdr, 504, Ext);
            If Hdr <> B Then AdfSum(Hdr, 20);
            Hdr := Ext; Cnt := 0;
          End;
          D := AdfAlloc;
          If N = 0 Then AdfPL(B, 16, D);
          Move(Nd^[I].Data^[Got], Adf^[D * 512], MinL(512, Sz - Got));
          AdfPL(Hdr, 308 - Cnt * 4, D);
          Inc(Cnt); Inc(N);
          Got := Got + 512;
        End;
        AdfPL(Hdr, 8, Cnt);
        If Hdr <> B Then AdfSum(Hdr, 20);
      End;
      AdfLink(Blk, B, Nd^[I].Name);
      AdfSum(B, 20);
    End;
End;

Function DfSave : Boolean;
Var H, I, W, Days, Mins, Ticks : LongInt;
Begin
  DfSave := False;
  If Not DfIn Or Not DfDirty Or DfProt Then Exit;
  Adf := BigMem(901120 + 16);
  FillChar(Adf^, 901120, 0);
  Adf^[0] := Ord('D'); Adf^[1] := Ord('O'); Adf^[2] := Ord('S'); Adf^[3] := 1;
  AdfPL(0, 8, 880);
  AdfNext := 882; AdfFull := False;
  FillChar(AdfUsed, SizeOf(AdfUsed), 0);
  AdfUsed[880] := True; AdfUsed[881] := True;
  NowStamp(Days, Mins, Ticks);
  AdfPL(880, 0, 2); AdfPL(880, 12, 72);
  AdfPL(880, 312, -1); AdfPL(880, 316, 881);
  AdfPL(880, 420, Days); AdfPL(880, 424, Mins); AdfPL(880, 428, Ticks);
  AdfPName(880, 432, DfName, 30);
  AdfPL(880, 472, Days); AdfPL(880, 476, Mins); AdfPL(880, 480, Ticks);
  AdfPL(880, 484, Days); AdfPL(880, 488, Mins); AdfPL(880, 492, Ticks);
  AdfPL(880, 508, ST_ROOT);
  AdfWriteDir(DfRoot, 880);
  AdfSum(880, 20);
  { table des blocs libres (bit a 1 : libre) }
  For I := 2 To 1759 Do
    If Not AdfUsed[I] Then
    Begin
      W := 4 + ((I - 2) Div 32) * 4;
      AdfPL(881, W, AdfL(881, W) Or (1 Shl ((I - 2) Mod 32)));
    End;
  AdfPL(881, 0, 0);
  H := 0;
  For I := 1 To 127 Do H := H + AdfL(881, I * 4);
  AdfPL(881, 0, -H);
  H := HCreate(DfPath);
  If H >= 0 Then
  Begin
    DfSave := HWrite(H, Adf^, 901120) = 901120;
    HClose(H);
    DfDirty := False;
  End;
  BigFree(Adf, 901120 + 16);
  Adf := Nil;
End;

Procedure DfEject;
Begin
  If Not DfIn Then Exit;
  DfSave;
  NodeFree(DfRoot);
  DfRoot := -1;
  DfIn := False;
  DfName := '';
End;

{ disquette vierge (Format) }
Function DfFormat(Path, Name : String) : Boolean;
Begin
  DfEject;
  DfRoot := NodeNew(-1, 1, 'DF0', True);
  Nd^[DfRoot].Parent := DfRoot;
  DfName := Name; DfPath := Path;
  DfIn := True; DfDirty := True; DfProt := False;
  DfFormat := DfSave;
End;

Procedure FsInit;
Var B : PBytes; Len, I, K : LongInt; S, L : String;
Begin
  FillChar(Nd^, SizeOf(TNdArr), 0);
  RamRoot := NodeNew(-1, 0, 'Ram Disk', True);
  Nd^[RamRoot].Parent := RamRoot;
  DfRoot := -1;
  K := NodeNew(RamRoot, 0, 'T', True);
  K := NodeNew(RamRoot, 0, 'Env', True);
  K := NodeNew(RamRoot, 0, 'Clipboards', True);
  AsgN := 0;
  AsgSet('C', 'WB:C'); AsgSet('S', 'WB:S'); AsgSet('L', 'WB:L'); AsgSet('LIBS', 'WB:Libs');
  AsgSet('DEVS', 'WB:Devs'); AsgSet('FONTS', 'WB:Fonts'); AsgSet('LOCALE', 'WB:Locale');
  AsgSet('ENV', 'RAM:Env'); AsgSet('ENVARC', 'WB:Prefs/Env-Archive'); AsgSet('T', 'RAM:T');
  AsgSet('KEYMAPS', 'WB:Devs/Keymaps'); AsgSet('CLIPS', 'RAM:Clipboards');
  AsgSet('REXX', 'WB:S');
  { noms longs des fichiers de l'hote }
  IdxN := 0;
  If HLoad(HostRoot + HSep + 'AMIGA.IDX', B, Len) Then
  Begin
    L := '';
    For I := 0 To Len Do
    Begin
      If (I = Len) Or (B^[I] = 10) Or (B^[I] = 13) Then
      Begin
        L := Trim(L);
        K := Pos('=', L);
        If (L <> '') And (L[1] <> ';') And (K > 1) And (IdxN < 128) Then
        Begin
          IdxV[IdxN] := Trim(Copy(L, 1, K - 1));
          IdxH[IdxN] := Trim(Copy(L, K + 1, 80));
          Inc(IdxN);
        End;
        L := '';
      End
      Else If Length(L) < 200 Then L := L + Chr(B^[I]);
    End;
    BigFree(B, Len + 16);
  End;
  If S = '' Then ;
End;

{ ==================================================================== }
{ dos.library : verrous, fichiers, processus, HUNK, ReadArgs, motifs    }
{ ==================================================================== }

Const
  MaxLock = 400;
  DOSTRUE = -1;
  SIGBREAKF_CTRL_C = $1000;
  ERR_NOMEM = 103; ERR_INUSE = 202; ERR_EXISTS = 203; ERR_DIRNF = 204; ERR_NOTFOUND = 205;
  ERR_WRONGTYPE = 212; ERR_WPROT = 214; ERR_NOTEMPTY = 216; ERR_NOMORE = 232;
  ERR_BADHUNK = 121; ERR_REQARG = 116; ERR_TOOMANY = 118; ERR_BADNUM = 115; ERR_KEYARG = 117;
  ERR_BADTPL = 114; ERR_NOTKNOWN = 209; ERR_INVLOCK = 211; ERR_LINELONG = 120;

Var
  LockP : Array[1..MaxLock] Of String[160];
  LockA : Array[1..MaxLock] Of LongInt;
  DOSBase, FsPort, ConPortBase : LongInt;
  DosListHead : LongInt;
  BootPath : String;

{ console : mise en oeuvre avec Intuition (plus loin) }
Function ConOpen(Spec : String; Raw : Boolean) : LongInt; Forward;
Procedure ConClose(C : LongInt); Forward;
Function ConRead(C, A, N : LongInt) : LongInt; Forward;
Procedure ConWrite(C, A, N : LongInt); Forward;
Procedure ConWriteS(C : LongInt; S : String); Forward;
Function ConCharReady(C : LongInt) : Boolean; Forward;
Procedure ConSetRaw(C : LongInt; Raw : Boolean); Forward;
Function ConWindow(C : LongInt) : LongInt; Forward;
Function ConPortOf(C : LongInt) : LongInt; Forward;
Function ConOfPort(P : LongInt) : LongInt; Forward;
Procedure ConRef(C, D : LongInt); Forward;
Function BuiltinCmd(Id : LongInt; Args : String; Fin, Fout : LongInt) : LongInt; Forward;
Procedure ToolRun(Id : LongInt; Args, Path : String); Forward;
Procedure ChildDone(Owner, Id, Code : LongInt); Forward;

Procedure SetIoErr(E : LongInt);
Var P : LongInt;
Begin
  P := CurTaskAdr;
  If (P <> 0) And (SRB(P + 8) = NT_PROCESS) Then SWL(P + 148, E);
End;

{ ---------------------------------------------------------- verrous }

Function LockNew(P : String; Mode : LongInt) : LongInt;
Var I, A : LongInt;
Begin
  LockNew := 0;
  For I := 1 To MaxLock Do
    If LockA[I] = 0 Then
    Begin
      A := AllocMemX(20, MEMF_PUBLIC Or MEMF_CLEAR);
      If A = 0 Then Exit;
      SWL(A + 4, I); SWL(A + 8, Mode); SWL(A + 12, FsPort);
      LockP[I] := P; LockA[I] := A;
      LockNew := A Shr 2;
      Exit;
    End;
End;

Function LockIdx(B : LongInt) : LongInt;
Var A, K : LongInt;
Begin
  LockIdx := 0;
  If B = 0 Then Exit;
  A := B Shl 2;
  K := SRL(A + 4);
  If (K >= 1) And (K <= MaxLock) And (LockA[K] = A) Then LockIdx := K;
End;

Function LockPath(B : LongInt) : String;
Var K : LongInt;
Begin
  K := LockIdx(B);
  If K = 0 Then LockPath := BootPath Else LockPath := LockP[K];
End;

Procedure LockFree(B : LongInt);
Var K : LongInt;
Begin
  K := LockIdx(B);
  If K = 0 Then Exit;
  FreeMemX(LockA[K], 20);
  LockA[K] := 0;
End;

Var
  HostActive : Boolean;             { un programme de l'hote travaille (CurDir) }
  HostCur : String;

{ repertoire courant du processus courant }
Function CurDir : String;
Var P : LongInt;
Begin
  If HostActive Then Begin CurDir := HostCur; Exit; End;
  P := CurTaskAdr;
  If (P <> 0) And (SRB(P + 8) = NT_PROCESS) Then CurDir := LockPath(SRL(P + 152))
  Else CurDir := BootPath;
End;

Function ResolveCur(N : String) : String;
Begin
  ResolveCur := Resolve(N, CurDir);
End;

{ ---------------------------------------------------------- descripteurs }

Var
  NilFh : LongInt;

Function FhNew(V : LongInt; Interactive : Boolean) : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(44, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(A + 36, V);
  If Interactive Then SWL(A + 4, -1);
  SWL(A + 8, FsPort);
  If (V > 0) And (VF[V].Kind = VF_CON) Then SWL(A + 8, ConPortOf(VF[V].Con));
  SWL(A + 20, -1);
  VF[V].Fh := A;
  FhNew := A Shr 2;
End;

Function FhIdx(B : LongInt) : LongInt;
Var A, V : LongInt;
Begin
  FhIdx := 0;
  If B = 0 Then Exit;
  A := B Shl 2;
  If (A <= 0) Or (A >= MemTop) Then Exit;
  V := SRL(A + 36);
  If (V >= 1) And (V <= MaxVF) And (VF[V].Kind <> 0) And (VF[V].Fh = A) Then FhIdx := V;
End;

{ ouverture d'un fichier ou d'un peripherique (CON:, RAW:, NIL:, * ) }
Function OpenX(Name : String; Mode : LongInt) : LongInt;
Var V, C, P : LongInt; U, Path : String;
Begin
  OpenX := 0;
  U := UpStr(Name);
  If (U = 'NIL:') Then
  Begin
    V := VFNew;
    VF[V].Kind := VF_NIL;
    OpenX := FhNew(V, False);
    Exit;
  End;
  If (U = '*') Or (U = 'CONSOLE:') Then
  Begin
    P := CurTaskAdr;
    C := -1;
    If (P <> 0) And (SRB(P + 8) = NT_PROCESS) Then C := ConOfPort(SRL(P + 164));
    If C <= 0 Then
    Begin
      SetIoErr(ERR_NOTFOUND);
      Exit;
    End;
    V := VFNew;
    VF[V].Kind := VF_CON; VF[V].Con := C;
    ConRef(C, 1);
    OpenX := FhNew(V, True);
    Exit;
  End;
  If (Copy(U, 1, 4) = 'CON:') Or (Copy(U, 1, 4) = 'RAW:') Then
  Begin
    C := ConOpen(Copy(Name, 5, 255), Copy(U, 1, 4) = 'RAW:');
    If C <= 0 Then
    Begin
      SetIoErr(ERR_NOMEM);
      Exit;
    End;
    V := VFNew;
    VF[V].Kind := VF_CON; VF[V].Con := C;
    ConRef(C, 1);
    OpenX := FhNew(V, True);
    Exit;
  End;
  Path := ResolveCur(Name);
  If Path = '' Then
  Begin
    SetIoErr(ERR_NOTFOUND);
    Exit;
  End;
  V := VOpen(Path, Mode);
  If V = 0 Then
  Begin
    SetIoErr(FsErr);
    Exit;
  End;
  If Mode <> 1005 Then EntN := 0;
  OpenX := FhNew(V, False);
End;

Procedure CloseX(B : LongInt);
Var V : LongInt;
Begin
  V := FhIdx(B);
  If V = 0 Then Exit;
  If VF[V].Kind = VF_CON Then
  Begin
    ConRef(VF[V].Con, -1);
    VF[V].Kind := 0;
  End
  Else VClose(V);
  FreeMemX(B Shl 2, 44);
End;

{ lecture : -2 si la console n'a pas encore de donnees }
Function ReadX(B, A, N : LongInt) : LongInt;
Var V : LongInt;
Begin
  ReadX := -1;
  V := FhIdx(B);
  If V = 0 Then Exit;
  If N <= 0 Then Begin ReadX := 0; Exit; End;
  If VF[V].UnGet >= 0 Then
  Begin
    SWB(A, VF[V].UnGet);
    VF[V].UnGet := -1;
    ReadX := 1;
    Exit;
  End;
  If VF[V].Kind = VF_CON Then ReadX := ConRead(VF[V].Con, A, N)
  Else ReadX := VRead(V, A, N);
End;

Function WriteX(B, A, N : LongInt) : LongInt;
Var V : LongInt;
Begin
  WriteX := -1;
  V := FhIdx(B);
  If V = 0 Then Exit;
  If N < 0 Then Exit;
  If VF[V].Kind = VF_CON Then
  Begin
    ConWrite(VF[V].Con, A, N);
    WriteX := N;
  End
  Else WriteX := VWrite(V, A, N);
End;

{ texte de l'hote vers un descripteur (tampon temporaire dans la Chip) }
Var
  TmpBuf : LongInt;

Procedure WriteS(B : LongInt; S : String);
Var K, V : LongInt;
Begin
  V := FhIdx(B);
  If V = 0 Then Exit;
  If VF[V].Kind = VF_CON Then
  Begin
    ConWriteS(VF[V].Con, S);
    Exit;
  End;
  For K := 1 To Length(S) Do SWB(TmpBuf + K - 1, Ord(S[K]));
  WriteX(B, TmpBuf, Length(S));
End;

Function InputFh : LongInt;
Var P : LongInt;
Begin
  P := CurTaskAdr;
  If (P <> 0) And (SRB(P + 8) = NT_PROCESS) Then InputFh := SRL(P + 156) Else InputFh := 0;
End;

Function OutputFh : LongInt;
Var P : LongInt;
Begin
  P := CurTaskAdr;
  If (P <> 0) And (SRB(P + 8) = NT_PROCESS) Then OutputFh := SRL(P + 160) Else OutputFh := 0;
End;

{ ---------------------------------------------------------- Examine }

Procedure FillFib(F : LongInt; Var E : TEnt; Key : LongInt);
Var T : LongInt;
Begin
  SFill(F, 260, 0);
  SWL(F, Key);
  If E.IsDir Then T := ST_USERDIR Else T := ST_FILE;
  If E.Name = '' Then T := ST_ROOT;
  SWL(F + 4, T); SWL(F + 120, T);
  SPutB(F + 8, Copy(E.Name, 1, 106));
  SWL(F + 116, E.Prot);
  SWL(F + 124, E.Size);
  SWL(F + 128, (E.Size + 487) Div 488);
  SWL(F + 132, E.Days); SWL(F + 136, E.Mins); SWL(F + 140, E.Ticks);
  SPutB(F + 144, Copy(E.Comment, 1, 79));
End;

Var
  ExamP : String;
  ExamOk : Boolean;

Function ExamineX(L, F : LongInt) : Boolean;
Var P : String; E : TEnt;
Begin
  ExamineX := False;
  P := LockPath(L);
  If Not VStat(P, E) Then
  Begin
    SetIoErr(ERR_NOTFOUND);
    Exit;
  End;
  If (Pos(':', P) = Length(P)) Then
  Begin
    E.Name := VolDisplay(Copy(P, 1, Length(P) - 1));
    FillFib(F, E, 0);
    SWL(F + 4, ST_ROOT); SWL(F + 120, ST_ROOT);
  End
  Else FillFib(F, E, 0);
  ExamOk := False;
  ExamineX := True;
End;

Function ExNextX(L, F : LongInt) : Boolean;
Var P : String; K : LongInt;
Begin
  ExNextX := False;
  P := LockPath(L);
  K := SRL(F);
  If (K = 0) Or (ExamP <> P) Or Not ExamOk Then
  Begin
    If Not VList(P) Then
    Begin
      SetIoErr(ERR_NOTFOUND);
      Exit;
    End;
    ExamP := P; ExamOk := True;
  End;
  If K >= EntN Then
  Begin
    ExamOk := False;
    SetIoErr(ERR_NOMORE);
    Exit;
  End;
  FillFib(F, Ent^[K], K + 1);
  ExNextX := True;
End;

Procedure FillInfo(Path : String; D : LongInt);
Var V, Rs : String; I, U : LongInt;
Begin
  SplitVol(Path, V, Rs);
  SFill(D, 36, 0);
  SWL(D + 8, 82);
  SWL(D + 20, 512);
  SWL(D + 24, $444F5301);
  If V = 'WB' Then
  Begin
    SWL(D + 12, 200000); SWL(D + 16, 120000);
  End
  Else If V = 'RAM' Then
  Begin
    U := 0;
    For I := 0 To MaxNode - 1 Do If Nd^[I].Used And (Nd^[I].Vol = 0) Then U := U + 1 + Nd^[I].Size Div 512;
    SWL(D + 12, U); SWL(D + 16, U);
    SWL(D + 24, $444F5300);
  End
  Else
  Begin
    U := 2;
    For I := 0 To MaxNode - 1 Do If Nd^[I].Used And (Nd^[I].Vol = 1) Then U := U + 1 + (Nd^[I].Size + 511) Div 512;
    SWL(D + 12, 1758); SWL(D + 16, MinL(1758, U));
    If DfProt Then SWL(D + 8, 80);
    If Not DfIn Then SWL(D + 24, -1);
  End;
End;

{ ---------------------------------------------------------- HUNK }

Var
  HkBuf : PBytes;
  HkLen, HkPos : LongInt;

Function HkL : LongInt;
Var V : LongInt;
Begin
  If HkPos + 4 > HkLen Then
  Begin
    HkPos := HkLen + 1;
    HkL := 0;
    Exit;
  End;
  V := (LongInt(HkBuf^[HkPos]) Shl 24) Or (LongInt(HkBuf^[HkPos + 1]) Shl 16) Or (LongInt(HkBuf^[HkPos + 2]) Shl 8) Or HkBuf^[HkPos + 3];
  HkPos := HkPos + 4;
  HkL := V;
End;

Function HkW : LongInt;
Var V : LongInt;
Begin
  If HkPos + 2 > HkLen Then
  Begin
    HkPos := HkLen + 1;
    HkW := 0;
    Exit;
  End;
  V := (LongInt(HkBuf^[HkPos]) Shl 8) Or HkBuf^[HkPos + 1];
  HkPos := HkPos + 2;
  HkW := V;
End;

{ libere une liste de segments (BPTR) }
Procedure UnLoadSegX(S : LongInt);
Var A, N : LongInt;
Begin
  While S <> 0 Do
  Begin
    A := (S Shl 2) - 4;
    N := SRL(A + 4);
    FreeMemX(A, SRL(A));
    S := N;
  End;
End;

{ charge un executable HUNK depuis un tampon ; renvoie le BPTR de la
  liste des segments (0 : erreur) }
Function LoadHunks(B : PBytes; Len : LongInt) : LongInt;
Var T, N, First, Last, I, K, Sz, Mf, Cur, Typ, Cnt, Hn, Off, A : LongInt;
    Seg : Array[0..255] Of LongInt; Ok : Boolean;
Begin
  LoadHunks := 0;
  HkBuf := B; HkLen := Len; HkPos := 0;
  If HkL <> $3F3 Then
  Begin
    SetIoErr(ERR_BADHUNK);
    Exit;
  End;
  { noms des bibliotheques residentes : non geres }
  While True Do
  Begin
    N := HkL;
    If N = 0 Then Break;
    HkPos := HkPos + N * 4;
    If HkPos > HkLen Then Exit;
  End;
  T := HkL; First := HkL; Last := HkL;
  If (Last - First + 1 > 256) Or (Last < First) Then Exit;
  For I := First To Last Do
  Begin
    Sz := HkL;
    Mf := (Sz Shr 30) And 3;
    If Mf = 3 Then HkL;
    Sz := (Sz And $3FFFFFFF) * 4;
    If Mf = 1 Then Mf := MEMF_CHIP Or MEMF_PUBLIC
    Else If Mf = 2 Then Mf := MEMF_FAST Or MEMF_PUBLIC
    Else Mf := MEMF_PUBLIC;
    A := AllocMemX(Sz + 8, Mf Or MEMF_CLEAR);
    If (A = 0) And ((Mf And MEMF_FAST) <> 0) Then A := AllocMemX(Sz + 8, MEMF_PUBLIC Or MEMF_CLEAR);
    If A = 0 Then
    Begin
      For K := First To I - 1 Do FreeMemX(Seg[K - First] - 8, SRL(Seg[K - First] - 8));
      SetIoErr(ERR_NOMEM);
      Exit;
    End;
    SWL(A, Sz + 8);
    Seg[I - First] := A + 8;
  End;
  For I := First To Last Do
    If I < Last Then SWL(Seg[I - First] - 4, (Seg[I + 1 - First] - 4) Shr 2)
    Else SWL(Seg[I - First] - 4, 0);
  Cur := 0; Ok := True;
  While (HkPos < HkLen) And Ok Do
  Begin
    Typ := HkL And $3FFFFFFF;
    Case Typ Of
      $3E7, $3E8 : Begin N := HkL; HkPos := HkPos + N * 4; End;   { unit, name }
      $3E9, $3EA :
        Begin
          N := HkL And $3FFFFFFF;
          If Cur > Last - First Then Begin Ok := False; Break; End;
          If (N * 4 <= SRL(Seg[Cur] - 8) - 8) And (HkPos + N * 4 <= HkLen) Then
            Move(HkBuf^[HkPos], Mem^[Seg[Cur]], N * 4);
          HkPos := HkPos + N * 4;
        End;
      $3EB : HkL;
      $3EC, $3ED :
        Begin
          While True Do
          Begin
            Cnt := HkL;
            If (Cnt = 0) Or (HkPos > HkLen) Then Break;
            Hn := HkL - First;
            For K := 1 To Cnt Do
            Begin
              Off := HkL;
              If (Hn >= 0) And (Hn <= Last - First) Then
              Begin
                A := Seg[Cur] + Off;
                SWL(A, SRL(A) + Seg[Hn]);
              End;
            End;
          End;
        End;
      $3F7, $3FC :
        Begin
          { relocations courtes (mots) }
          While True Do
          Begin
            Cnt := HkW;
            If (Cnt = 0) Or (HkPos > HkLen) Then Break;
            Hn := HkW - First;
            For K := 1 To Cnt Do
            Begin
              Off := HkW;
              If (Hn >= 0) And (Hn <= Last - First) Then
              Begin
                A := Seg[Cur] + Off;
                SWL(A, SRL(A) + Seg[Hn]);
              End;
            End;
          End;
          If (HkPos And 2) <> 0 Then HkPos := HkPos + 2;
        End;
      $3F0 :
        While True Do
        Begin
          N := HkL;
          If (N = 0) Or (HkPos > HkLen) Then Break;
          HkPos := HkPos + N * 4 + 4;
        End;
      $3F1 : Begin N := HkL; HkPos := HkPos + N * 4; End;
      $3F2 : Inc(Cur);
    Else
      Ok := False;
    End;
  End;
  If T = 0 Then ;
  LoadHunks := (Seg[0] - 4) Shr 2;
End;

{ liste de segments d'un programme integre : F000, code, RTS }
Function BuiltinSeg(Code : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(24, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(A, 24); SWL(A + 4, 0);
  SWW(A + 8, $F000); SWW(A + 10, Code); SWW(A + 12, $4E75);
  BuiltinSeg := (A + 4) Shr 2;
End;

Var
  BuiltinSegs : Array[0..4] Of LongInt;

{ LoadSeg : fichier HUNK, ou programme integre }
Function LoadSegX(Path : String) : LongInt;
Var E : TEnt; B : PBytes; Len : LongInt;
Begin
  LoadSegX := 0;
  If Not VStat(Path, E) Or E.IsDir Then
  Begin
    SetIoErr(ERR_NOTFOUND);
    Exit;
  End;
  If E.Kind = VK_CMD Then
  Begin
    LoadSegX := BuiltinSeg(HC_BUILTIN + E.Id);
    Exit;
  End;
  If E.Kind = VK_TOOL Then
  Begin
    LoadSegX := BuiltinSeg($FC00 + E.Id);
    Exit;
  End;
  If Not VLoad(Path, B, Len) Then
  Begin
    SetIoErr(ERR_NOTFOUND);
    Exit;
  End;
  LoadSegX := LoadHunks(B, Len);
  BigFree(B, Len + 16);
End;

{ ---------------------------------------------------------- processus }

Type
  TProcArgs = Record
    Name : String[60];
    Seg, Entry, Stack, Pri : LongInt;
    Fin, Fout, Ferr : LongInt;
    CloseIn, CloseOut : Boolean;
    Dir, HomeDir : LongInt;               { verrous (copies faites ici) }
    Cli : Boolean;
    Args : String;
    ConPort, WinPtr : LongInt;
    FreeSeg : Boolean;
    Owner, OwnerId : LongInt;
  End;

Var
  PrFlags : Array[0..MaxTask - 1] Of LongInt;   { 1 ferme Input, 2 ferme Output, 4 libere Seg, 8 libere Dir }

Procedure ProcDefaults(Var Pa : TProcArgs);
Begin
  FillChar(Pa, SizeOf(Pa), 0);
  Pa.Stack := 16384; Pa.Name := 'Processus';
End;

Function MakeProcess(Var Pa : TProcArgs) : LongInt;
Var P, St, Sp, T, Cli, A, Pc : LongInt; S : String;
Begin
  MakeProcess := 0;
  P := AllocMemX(228 + 16, MEMF_PUBLIC Or MEMF_CLEAR);
  If Pa.Stack < 4096 Then Pa.Stack := 4096;
  St := AllocMemX(Pa.Stack, MEMF_PUBLIC);
  If (P = 0) Or (St = 0) Then Exit;
  SWB(P + 8, NT_PROCESS);
  SWB(P + 9, Pa.Pri);
  SWL(P + 10, NewStr(Pa.Name));
  SWL(P + 18, $FFFF);
  SWL(P + 58, St); SWL(P + 62, St + Pa.Stack);
  NewList(P + 74);
  { port du processus (signal 8) }
  SWB(P + 92 + 8, NT_MSGPORT); SWB(P + 92 + 15, 8); SWL(P + 92 + 16, P);
  NewList(P + 92 + 20);
  SWL(P + 128, Pa.Seg);
  SWL(P + 132, Pa.Stack);
  SWL(P + 144, St Shr 2);
  SWL(P + 152, Pa.Dir);
  SWL(P + 156, Pa.Fin); SWL(P + 160, Pa.Fout); SWL(P + 224, Pa.Ferr);
  SWL(P + 164, Pa.ConPort);
  SWL(P + 168, FsPort);
  SWL(P + 184, Pa.WinPtr);
  SWL(P + 188, Pa.HomeDir);
  S := Pa.Args + Chr(10);
  A := NewStr(S);
  SWL(P + 204, A);
  NewList(P + 208);
  If Pa.Cli Then
  Begin
    Cli := AllocMemX(64 + 512, MEMF_PUBLIC Or MEMF_CLEAR);
    SPutB(Cli + 64, CurDir);
    SWL(Cli + 4, (Cli + 64) Shr 2);
    SPutB(Cli + 64 + 128, Pa.Name);
    SWL(Cli + 16, (Cli + 64 + 128) Shr 2);
    SPutB(Cli + 64 + 256, '%N> ');
    SWL(Cli + 24, (Cli + 64 + 256) Shr 2);
    SWL(Cli + 28, Pa.Fin); SWL(Cli + 32, Pa.Fin);
    SWL(Cli + 40, -1);
    SWL(Cli + 48, Pa.Fout); SWL(Cli + 56, Pa.Fout);
    SWL(Cli + 52, Pa.Stack Div 4);
    SWL(Cli + 60, Pa.Seg);
    SWL(P + 172, Cli Shr 2);
  End;
  If Pa.Entry <> 0 Then Pc := Pa.Entry Else Pc := (Pa.Seg Shl 2) + 4;
  Sp := St + Pa.Stack;
  SWL(Sp - 4, Pa.Stack);
  Sp := Sp - 4;
  T := NewTaskX(P, Pc, RomExit, Sp);
  If T < 0 Then Exit;
  Tk[T].Ctx.R[8] := A;
  Tk[T].Ctx.R[0] := Length(S);
  Tk[T].Ctx.R[14] := EB;
  Tk[T].StackMem := St; Tk[T].StackSize := Pa.Stack;
  Tk[T].Owner := Pa.Owner; Tk[T].OwnerId := Pa.OwnerId;
  PrFlags[T] := 0;
  If Pa.CloseIn Then PrFlags[T] := PrFlags[T] Or 1;
  If Pa.CloseOut Then PrFlags[T] := PrFlags[T] Or 2;
  If Pa.FreeSeg Then PrFlags[T] := PrFlags[T] Or 4;
  Tk[T].Seg := Pa.Seg;
  Tk[T].Name := Pa.Name;
  MakeProcess := P;
End;

{ fin d'un processus : fermetures et avis au proprietaire }
Procedure TaskEnded(T, Code : LongInt);
Var P, F : LongInt;
Begin
  P := Tk[T].Adr;
  F := PrFlags[T];
  If Tk[T].IsProc Then
  Begin
    If (F And 1) <> 0 Then CloseX(SRL(P + 156));
    If (F And 2) <> 0 Then CloseX(SRL(P + 160));
    If (F And 4) <> 0 Then UnLoadSegX(Tk[T].Seg);
    If SRL(P + 152) <> 0 Then LockFree(SRL(P + 152));
  End;
  PrFlags[T] := 0;
  { les fenetres restees ouvertes sont gardees (comme sur l'Amiga) }
  ChildDone(Tk[T].Owner, Tk[T].OwnerId, Code);
  If Tk[T].StackMem <> 0 Then FreeMemX(Tk[T].StackMem, Tk[T].StackSize);
  Tk[T].StackMem := 0;
End;

{ ---------------------------------------------------------- ReadArgs }

Const
  MaxArg = 24;

Type
  TArgs = Record
    N : LongInt;
    Key : Array[0..MaxArg - 1] Of String[40];
    Fl : Array[0..MaxArg - 1] Of String[8];
    Has : Array[0..MaxArg - 1] Of Boolean;
    Str : Array[0..MaxArg - 1] Of String;
    Num : Array[0..MaxArg - 1] Of LongInt;
    MFirst, MCount : Array[0..MaxArg - 1] Of LongInt;
    Multi : Array[0..63] Of String[120];
    MultiN : LongInt;
  End;

Var
  Tok : Array[0..63] Of String;
  TokQ : Array[0..63] Of Boolean;
  TokRest : Array[0..63] Of String;
  TokN : LongInt;

{ decoupe d'une ligne de commande (guillemets, *" *N *E) }
Procedure Tokenize(L : String);
Var I : LongInt; S : String; Q : Boolean;
Begin
  TokN := 0; I := 1;
  While (I <= Length(L)) And (TokN < 64) Do
  Begin
    While (I <= Length(L)) And ((L[I] = ' ') Or (L[I] = #9) Or (L[I] = #10) Or (L[I] = #13)) Do Inc(I);
    If I > Length(L) Then Break;
    TokRest[TokN] := Copy(L, I, 255);
    While (Length(TokRest[TokN]) > 0) And (TokRest[TokN][Length(TokRest[TokN])] In [#10, #13, ' ']) Do
      TokRest[TokN] := Copy(TokRest[TokN], 1, Length(TokRest[TokN]) - 1);
    S := ''; Q := False;
    If L[I] = '"' Then
    Begin
      Q := True; Inc(I);
      While (I <= Length(L)) And (L[I] <> '"') Do
      Begin
        If (L[I] = '*') And (I < Length(L)) Then
        Begin
          Inc(I);
          Case UpCase(L[I]) Of
            'N' : S := S + #10;
            'E' : S := S + #27;
          Else
            S := S + L[I];
          End;
        End
        Else S := S + L[I];
        Inc(I);
      End;
      Inc(I);
    End
    Else
      While (I <= Length(L)) And Not (L[I] In [' ', #9, #10, #13]) Do
      Begin
        If (L[I] = '=') And (S <> '') And (I < Length(L)) And (L[I + 1] = '"') Then
        Begin
          S := S + '=';
          Inc(I, 2);
          While (I <= Length(L)) And (L[I] <> '"') Do Begin S := S + L[I]; Inc(I); End;
          Inc(I);
          Break;
        End;
        S := S + L[I];
        Inc(I);
      End;
    Tok[TokN] := S; TokQ[TokN] := Q;
    Inc(TokN);
  End;
End;

Function TplFind(Var Ar : TArgs; K : String) : LongInt;
Var I, P : LongInt; Ks, One : String;
Begin
  TplFind := -1;
  K := UpStr(K);
  For I := 0 To Ar.N - 1 Do
  Begin
    Ks := UpStr(Ar.Key[I]) + '=';
    While Ks <> '' Do
    Begin
      P := Pos('=', Ks);
      One := Copy(Ks, 1, P - 1);
      Ks := Copy(Ks, P + 1, 255);
      If One = K Then
      Begin
        TplFind := I;
        Exit;
      End;
    End;
  End;
End;

{ analyse d'apres un modele "FROM/M,TO/A,ALL/S..." ; 0 ou code d'erreur }
Function ArgParse(Tpl, Line : String; Var Ar : TArgs) : LongInt;
Var I, J, K, P, Pp : LongInt; S, It : String; Used : Array[0..63] Of Boolean; Code : Integer;
Begin
  FillChar(Ar, SizeOf(Ar), 0);
  ArgParse := 0;
  S := Tpl + ',';
  While (S <> '') And (Ar.N < MaxArg) Do
  Begin
    P := Pos(',', S);
    It := Copy(S, 1, P - 1);
    S := Copy(S, P + 1, 255);
    P := Pos('/', It);
    If P > 0 Then
    Begin
      Ar.Key[Ar.N] := Copy(It, 1, P - 1);
      Ar.Fl[Ar.N] := UpStr(Copy(It, P, 8));
    End
    Else
    Begin
      Ar.Key[Ar.N] := It; Ar.Fl[Ar.N] := '';
    End;
    Inc(Ar.N);
  End;
  Tokenize(Line);
  FillChar(Used, SizeOf(Used), 0);
  { mots-cles }
  I := 0;
  While I < TokN Do
  Begin
    If Not TokQ[I] Then
    Begin
      P := Pos('=', Tok[I]);
      If P > 1 Then K := TplFind(Ar, Copy(Tok[I], 1, P - 1)) Else K := TplFind(Ar, Tok[I]);
      If (K >= 0) And Not Ar.Has[K] Then
      Begin
        Used[I] := True;
        If (Pos('/S', Ar.Fl[K]) > 0) Or (Pos('/T', Ar.Fl[K]) > 0) Then Ar.Has[K] := True
        Else If Pos('/F', Ar.Fl[K]) > 0 Then
        Begin
          If P > 1 Then Ar.Str[K] := Copy(TokRest[I], P + 1, 255)
          Else If I + 1 < TokN Then Ar.Str[K] := TokRest[I + 1];
          Ar.Has[K] := True;
          For J := I + 1 To TokN - 1 Do Used[J] := True;
          Break;
        End
        Else
        Begin
          If P > 1 Then Ar.Str[K] := Copy(Tok[I], P + 1, 255)
          Else If I + 1 < TokN Then
          Begin
            Inc(I);
            Ar.Str[K] := Tok[I];
            Used[I] := True;
          End
          Else
          Begin
            ArgParse := ERR_KEYARG;
            Exit;
          End;
          Ar.Has[K] := True;
        End;
      End;
    End;
    Inc(I);
  End;
  { positionnels }
  K := 0;
  For I := 0 To TokN - 1 Do
    If Not Used[I] Then
    Begin
      While (K < Ar.N) And (Ar.Has[K] Or (Pos('/K', Ar.Fl[K]) > 0) Or (Pos('/S', Ar.Fl[K]) > 0) Or (Pos('/T', Ar.Fl[K]) > 0)) Do Inc(K);
      If K >= Ar.N Then
      Begin
        { un /M deja rempli prend le reste }
        Pp := -1;
        For J := 0 To Ar.N - 1 Do If Pos('/M', Ar.Fl[J]) > 0 Then Pp := J;
        If (Pp >= 0) And (Ar.MultiN < 64) Then
        Begin
          Ar.Multi[Ar.MultiN] := Tok[I]; Inc(Ar.MultiN); Inc(Ar.MCount[Pp]);
          Continue;
        End;
        ArgParse := ERR_TOOMANY;
        Exit;
      End;
      If Pos('/F', Ar.Fl[K]) > 0 Then
      Begin
        Ar.Str[K] := TokRest[I];
        Ar.Has[K] := True;
        Break;
      End;
      If Pos('/M', Ar.Fl[K]) > 0 Then
      Begin
        If Ar.MCount[K] = 0 Then Ar.MFirst[K] := Ar.MultiN;
        If Ar.MultiN < 64 Then
        Begin
          Ar.Multi[Ar.MultiN] := Tok[I]; Inc(Ar.MultiN);
          Inc(Ar.MCount[K]);
        End;
        { le /M laisse les derniers mots aux /A qui suivent }
        Pp := 0;
        For J := K + 1 To Ar.N - 1 Do If (Pos('/A', Ar.Fl[J]) > 0) And Not Ar.Has[J] Then Inc(Pp);
        J := 0;
        For P := I + 1 To TokN - 1 Do If Not Used[P] Then Inc(J);
        If J <= Pp Then
        Begin
          Ar.Has[K] := True;
          Inc(K);
        End;
        Continue;
      End;
      Ar.Str[K] := Tok[I];
      Ar.Has[K] := True;
      Inc(K);
    End;
  For K := 0 To Ar.N - 1 Do
  Begin
    If (Pos('/M', Ar.Fl[K]) > 0) And (Ar.MCount[K] > 0) Then Ar.Has[K] := True;
    If (Pos('/A', Ar.Fl[K]) > 0) And Not Ar.Has[K] Then
    Begin
      ArgParse := ERR_REQARG;
      Exit;
    End;
    If Ar.Has[K] And (Pos('/N', Ar.Fl[K]) > 0) Then
    Begin
      Val(Ar.Str[K], Ar.Num[K], Code);
      If Code <> 0 Then
      Begin
        ArgParse := ERR_BADNUM;
        Exit;
      End;
    End;
  End;
End;

{ ReadArgs du 68000 : resultats dans le tableau Arr }
Var
  RdMem : Array[0..1023] Of LongInt;     { (rdargs, bloc) }
  RdMemN : LongInt;

Function RdAlloc(Rd, Size : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AllocVecX(Size, MEMF_PUBLIC Or MEMF_CLEAR);
  If RdMemN < 1022 Then
  Begin
    RdMem[RdMemN] := Rd; RdMem[RdMemN + 1] := A;
    RdMemN := RdMemN + 2;
  End;
  RdAlloc := A;
End;

Function ReadArgsX(TplA, Arr, Rd : LongInt) : LongInt;
Var Tpl, Line : String; Ar : TArgs; E, K, A, J, Src, N : LongInt; Own : Boolean;
Begin
  ReadArgsX := 0;
  Tpl := SGetZ(TplA, 255);
  Own := Rd = 0;
  If Own Then Rd := AllocVecX(32, MEMF_PUBLIC Or MEMF_CLEAR);
  Src := SRL(Rd);
  If Src <> 0 Then
  Begin
    N := SRL(Rd + 4);
    Line := '';
    For K := 0 To MinL(N, 250) - 1 Do
      If SRB(Src + K) <> 0 Then Line := Line + Chr(SRB(Src + K)) Else Break;
  End
  Else
  Begin
    K := CurTaskAdr;
    If K <> 0 Then Line := SGetZ(SRL(K + 204), 250) Else Line := '';
  End;
  E := ArgParse(Tpl, Line, Ar);
  If E <> 0 Then
  Begin
    SetIoErr(E);
    If Own Then FreeVecX(Rd);
    Exit;
  End;
  For K := 0 To Ar.N - 1 Do
    If Ar.Has[K] Then
    Begin
      If (Pos('/S', Ar.Fl[K]) > 0) Or (Pos('/T', Ar.Fl[K]) > 0) Then SWL(Arr + K * 4, -1)
      Else If Pos('/N', Ar.Fl[K]) > 0 Then
      Begin
        A := RdAlloc(Rd, 4);
        SWL(A, Ar.Num[K]);
        SWL(Arr + K * 4, A);
      End
      Else If Pos('/M', Ar.Fl[K]) > 0 Then
      Begin
        A := RdAlloc(Rd, (Ar.MCount[K] + 1) * 4);
        For J := 0 To Ar.MCount[K] - 1 Do
          SWL(A + J * 4, NewStr(Ar.Multi[Ar.MFirst[K] + J]));
        For J := 0 To Ar.MCount[K] - 1 Do
          If RdMemN < 1022 Then
          Begin
            RdMem[RdMemN] := Rd; RdMem[RdMemN + 1] := SRL(A + J * 4);
            RdMemN := RdMemN + 2;
          End;
        SWL(Arr + K * 4, A);
      End
      Else
      Begin
        A := RdAlloc(Rd, Length(Ar.Str[K]) + 1);
        SPutZ(A, Ar.Str[K]);
        SWL(Arr + K * 4, A);
      End;
    End;
  ReadArgsX := Rd;
End;

Procedure FreeArgsX(Rd : LongInt);
Var I : LongInt;
Begin
  I := 0;
  While I < RdMemN Do
    If RdMem[I] = Rd Then
    Begin
      FreeVecX(RdMem[I + 1]);
      RdMem[I] := RdMem[RdMemN - 2]; RdMem[I + 1] := RdMem[RdMemN - 1];
      RdMemN := RdMemN - 2;
    End
    Else I := I + 2;
End;

{ ---------------------------------------------------------- motifs }

{ motifs d'AmigaDOS : #? (n'importe quoi), ? (un caractere), #x (x
  repete), [a-z], (a|b), ~ (negation), * (si accepte) ; sans casse }
Function WildM(Const P : String; Pi : LongInt; Const S : String; Si : LongInt) : Boolean;
Var C : Char; K, E, D, J, Q : LongInt; Ok, Neg : Boolean; Alt : String;
Begin
  WildM := False;
  While Pi <= Length(P) Do
  Begin
    C := P[Pi];
    If (C = '#') And (Pi < Length(P)) Then
    Begin
      { #x : x zero ou plusieurs fois }
      If P[Pi + 1] = '?' Then
      Begin
        For K := Length(S) + 1 DownTo Si Do
          If WildM(P, Pi + 2, S, K) Then
          Begin
            WildM := True;
            Exit;
          End;
        Exit;
      End;
      E := Pi + 2;
      If P[Pi + 1] = '[' Then
      Begin
        While (E <= Length(P)) And (P[E - 1] <> ']') Do Inc(E);
      End;
      If WildM(P, E, S, Si) Then Begin WildM := True; Exit; End;
      K := Si;
      While (K <= Length(S)) And WildM(Copy(P, Pi + 1, E - Pi - 1), 1, Copy(S, K, 1), 1) Do
      Begin
        Inc(K);
        If WildM(P, E, S, K) Then Begin WildM := True; Exit; End;
      End;
      Exit;
    End;
    If C = '*' Then
    Begin
      For K := Length(S) + 1 DownTo Si Do
        If WildM(P, Pi + 1, S, K) Then Begin WildM := True; Exit; End;
      Exit;
    End;
    If C = '(' Then
    Begin
      { alternatives jusqu'a la parenthese fermante }
      D := 0; E := Pi;
      Repeat
        If P[E] = '(' Then Inc(D);
        If P[E] = ')' Then Dec(D);
        Inc(E);
      Until (D = 0) Or (E > Length(P));
      Alt := Copy(P, Pi + 1, E - Pi - 2) + '|';
      While Alt <> '' Do
      Begin
        D := 0; Q := 1;
        While (Q <= Length(Alt)) And Not ((Alt[Q] = '|') And (D = 0)) Do
        Begin
          If Alt[Q] = '(' Then Inc(D);
          If Alt[Q] = ')' Then Dec(D);
          Inc(Q);
        End;
        If WildM(Copy(Alt, 1, Q - 1) + Copy(P, E, 255), 1, S, Si) Then Begin WildM := True; Exit; End;
        Alt := Copy(Alt, Q + 1, 255);
      End;
      Exit;
    End;
    If Si > Length(S) Then Exit;
    If C = '?' Then
    Begin
      Inc(Pi); Inc(Si);
      Continue;
    End;
    If C = '[' Then
    Begin
      Ok := False; Neg := False; J := Pi + 1;
      If (J <= Length(P)) And (P[J] = '~') Then Begin Neg := True; Inc(J); End;
      While (J <= Length(P)) And (P[J] <> ']') Do
      Begin
        If (J + 2 <= Length(P)) And (P[J + 1] = '-') And (P[J + 2] <> ']') Then
        Begin
          If (UpCase(S[Si]) >= UpCase(P[J])) And (UpCase(S[Si]) <= UpCase(P[J + 2])) Then Ok := True;
          J := J + 3;
        End
        Else
        Begin
          If UpCase(S[Si]) = UpCase(P[J]) Then Ok := True;
          Inc(J);
        End;
      End;
      If Ok = Neg Then Exit;
      Pi := J + 1; Inc(Si);
      Continue;
    End;
    If C = '''' Then
    Begin
      Inc(Pi);
      If Pi > Length(P) Then Exit;
      C := P[Pi];
    End;
    If UpCase(C) <> UpCase(S[Si]) Then Exit;
    Inc(Pi); Inc(Si);
  End;
  WildM := Si > Length(S);
End;

Function WildMatch(P, S : String) : Boolean;
Begin
  If (P <> '') And (P[1] = '~') Then WildMatch := Not WildM(Copy(P, 2, 255), 1, S, 1)
  Else WildMatch := WildM(P, 1, S, 1);
End;

Function HasWild(P : String) : Boolean;
Begin
  HasWild := (Pos('#', P) > 0) Or (Pos('?', P) > 0) Or (Pos('*', P) > 0) Or (Pos('[', P) > 0) Or (Pos('(', P) > 0) Or (Pos('~', P) > 0);
End;

{ ---------------------------------------------------------- variables }

Const
  MaxVar = 64;

Var
  VarName : Array[0..MaxVar - 1] Of String[40];
  VarVal : Array[0..MaxVar - 1] Of String;
  VarN : LongInt;

Function GetVarS(N : String; Var V : String) : Boolean;
Var I, F : LongInt; P : String; B : PBytes; Len : LongInt;
Begin
  GetVarS := False;
  For I := 0 To VarN - 1 Do
    If UpStr(VarName[I]) = UpStr(N) Then
    Begin
      V := VarVal[I];
      GetVarS := True;
      Exit;
    End;
  P := 'RAM:Env/' + N;
  If VLoad(P, B, Len) Then
  Begin
    V := '';
    For F := 0 To MinL(Len, 250) - 1 Do
      If B^[F] <> 10 Then V := V + Chr(B^[F]);
    BigFree(B, Len + 16);
    GetVarS := True;
  End;
End;

Procedure SetVarS(N, V : String; Global : Boolean);
Var I : LongInt; B : PBytes;
Begin
  If Global Then
  Begin
    B := BigMem(Length(V) + 16);
    For I := 1 To Length(V) Do B^[I - 1] := Ord(V[I]);
    VSave('RAM:Env/' + N, B, Length(V));
    BigFree(B, Length(V) + 16);
    Exit;
  End;
  For I := 0 To VarN - 1 Do
    If UpStr(VarName[I]) = UpStr(N) Then
    Begin
      VarVal[I] := V;
      Exit;
    End;
  If VarN < MaxVar Then
  Begin
    VarName[VarN] := N; VarVal[VarN] := V;
    Inc(VarN);
  End;
End;

Procedure DelVarS(N : String; Global : Boolean);
Var I : LongInt;
Begin
  If Global Then
  Begin
    VDelete('RAM:Env/' + N);
    Exit;
  End;
  For I := 0 To VarN - 1 Do
    If UpStr(VarName[I]) = UpStr(N) Then
    Begin
      VarName[I] := VarName[VarN - 1]; VarVal[I] := VarVal[VarN - 1];
      Dec(VarN);
      Exit;
    End;
End;

{ ---------------------------------------------------------- messages d'erreur }

Function FaultS(C : LongInt) : String;
Var S : String;
Begin
  Case C Of
    0 : S := '';
    103 : S := 'm'#233'moire insuffisante';
    114 : S := 'mod'#232'le incorrect';
    115 : S := 'nombre incorrect';
    116 : S := 'argument obligatoire absent';
    117 : S := 'valeur absente apr'#232's le mot-cl'#233;
    118 : S := 'trop d''arguments';
    119 : S := 'guillemets non ferm'#233's';
    120 : S := 'ligne trop longue';
    121 : S := 'ce fichier n''est pas un ex'#233'cutable';
    122 : S := 'biblioth'#232'que r'#233'sidente incorrecte';
    201 : S := 'pas de r'#233'pertoire par d'#233'faut';
    202 : S := 'objet en cours d''utilisation';
    203 : S := 'l''objet existe d'#233'j'#224;
    204 : S := 'r'#233'pertoire introuvable';
    205 : S := 'objet introuvable';
    206 : S := 'nom de flux incorrect';
    207 : S := 'objet trop grand';
    209 : S := 'action inconnue';
    210 : S := 'nom d''objet incorrect';
    211 : S := 'verrou incorrect';
    212 : S := 'objet d''un mauvais type';
    213 : S := 'disque non valid'#233;
    214 : S := 'disque prot'#233'g'#233' en '#233'criture';
    215 : S := 'renommage impossible entre volumes';
    216 : S := 'r'#233'pertoire non vide';
    217 : S := 'trop de niveaux';
    218 : S := 'p'#233'riph'#233'rique (ou volume) non mont'#233;
    219 : S := 'erreur de positionnement';
    220 : S := 'commentaire trop long';
    221 : S := 'disque plein';
    222 : S := 'fichier prot'#233'g'#233' contre l''effacement';
    223 : S := 'fichier prot'#233'g'#233' en '#233'criture';
    224 : S := 'fichier prot'#233'g'#233' en lecture';
    225 : S := 'ce n''est pas un disque AmigaDOS';
    226 : S := 'aucun disque dans le lecteur';
    232 : S := 'plus d''entr'#233'es';
    304 : S := 'interrompu (Ctrl-C)';
    305 : S := 'fichier non ex'#233'cutable';
  Else
    S := 'erreur ' + IStr(C);
  End;
  FaultS := S;
End;

{ ---------------------------------------------------------- liste des volumes }

Function DosNode(Typ : LongInt; Name : String; Lock, Next : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(44 + 40, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(A, Next);
  SWL(A + 4, Typ);
  SWL(A + 8, FsPort);
  SWL(A + 12, Lock);
  SPutB(A + 44, Name);
  SWL(A + 40, (A + 44) Shr 2);
  DosNode := A Shr 2;
End;

Procedure DosListBuild;
Var N, I, Di : LongInt;
Begin
  N := 0;
  For I := AsgN - 1 DownTo 0 Do N := DosNode(1, AsgName[I], LockNew(AsgPath[I], -2), N);
  If DfIn Then N := DosNode(2, DfName, 0, N);
  N := DosNode(2, 'Ram Disk', 0, N);
  N := DosNode(2, 'Workbench', 0, N);
  N := DosNode(0, 'RAM', 0, N);
  N := DosNode(0, 'DF0', 0, N);
  N := DosNode(0, 'DH0', 0, N);
  DosListHead := N;
  Di := SRL(SRL(DOSBase + 34) + 24) Shl 2;
  If Di <> 0 Then SWL(Di + 4, N);
End;

{ ---------------------------------------------------------- dos : appels }

Type
  TPend = Record
    Op, Val, Res : LongInt;
    Done : Boolean;
  End;

Var
  Pend : Array[0..MaxTask - 1] Of TPend;

{ commande lancee par Execute/System : programme integre ou HUNK }
Function RunCmdLine(Line : String; Fin, Fout : LongInt; Async : Boolean; Var Started : Boolean) : LongInt;
Var Cmd, Args, Path : String; K : LongInt; E : TEnt; Seg : LongInt; Pa : TProcArgs;
Begin
  RunCmdLine := 0; Started := False;
  Line := Trim(Line);
  If Line = '' Then Exit;
  If Line[1] = '"' Then
  Begin
    K := Pos('"', Copy(Line, 2, 255));
    Cmd := Copy(Line, 2, K - 1);
    Args := Trim(Copy(Line, K + 2, 255));
  End
  Else
  Begin
    K := Pos(' ', Line);
    If K = 0 Then K := Length(Line) + 1;
    Cmd := Copy(Line, 1, K - 1);
    Args := Trim(Copy(Line, K + 1, 255));
  End;
  Path := ResolveCur(Cmd);
  If (Path = '') Or Not VStat(Path, E) Or E.IsDir Then
  Begin
    Path := Resolve('C:' + Cmd, CurDir);
    If (Pos(':', Cmd) > 0) Or Not VStat(Path, E) Then
    Begin
      WriteS(Fout, Cmd + ': commande introuvable' + Chr(10));
      SetIoErr(ERR_NOTFOUND);
      RunCmdLine := 10;
      Exit;
    End;
  End;
  If E.Kind = VK_CMD Then
  Begin
    RunCmdLine := BuiltinCmd(E.Id, Args, Fin, Fout);
    Exit;
  End;
  If E.Kind = VK_TOOL Then
  Begin
    ToolRun(E.Id, Args, Path);
    Exit;
  End;
  Seg := LoadSegX(Path);
  If Seg = 0 Then
  Begin
    WriteS(Fout, Cmd + ': ' + FaultS(ERR_BADHUNK) + Chr(10));
    RunCmdLine := 20;
    Exit;
  End;
  ProcDefaults(Pa);
  Pa.Name := BaseName(Path); Pa.Seg := Seg; Pa.FreeSeg := True;
  Pa.Fin := Fin; Pa.Fout := Fout; Pa.Ferr := Fout;
  Pa.Cli := True; Pa.Args := Args;
  Pa.Dir := LockNew(CurDir, -2);
  Pa.ConPort := SRL(CurTaskAdr + 164);
  Pa.Stack := 32768;
  If Not Async Then
  Begin
    Pa.Owner := 3; Pa.OwnerId := CurT;
  End;
  If MakeProcess(Pa) = 0 Then
  Begin
    RunCmdLine := 20;
    Exit;
  End;
  Started := Not Async;
End;

{ un processus de l'hote attendait la fin de son enfant }
Procedure ParentWake(T, Code : LongInt);
Begin
  If (T < 0) Or (T >= MaxTask) Then Exit;
  If Pend[T].Op = 2 Then
  Begin
    Pend[T].Done := True;
    Pend[T].Res := Code;
    WakeTask(T);
  End;
End;

Function TagData(Tags, Tag, Def : LongInt) : LongInt;
Var T, N : LongInt;
Begin
  TagData := Def;
  N := 0;
  While (Tags <> 0) And (N < 200) Do
  Begin
    Inc(N);
    T := SRL(Tags);
    If T = 0 Then Exit;
    If T = 1 Then Begin Tags := Tags + 8; Continue; End;       { TAG_IGNORE }
    If T = 2 Then Begin Tags := SRL(Tags + 4); Continue; End;  { TAG_MORE }
    If T = 3 Then Begin Tags := Tags + 8 + SRL(Tags + 4) * 8; Continue; End;
    If T = Tag Then
    Begin
      TagData := SRL(Tags + 4);
      Exit;
    End;
    Tags := Tags + 8;
  End;
End;

Function HasTag(Tags, Tag : LongInt) : Boolean;
Begin
  HasTag := TagData(Tags, Tag, $7FFF1234) <> $7FFF1234;
End;

Const
  NP_ = $800003E8;

Var
  MatchList : PMatchArr;
  MatchN, MatchI, MatchAp : LongInt;
  MatchDir : String;

Procedure DosFn(K : LongInt);
Var A, B, C, D, V, I, T, Prev, Sz : LongInt; S, P, Q : String; E : TEnt; Pa : TProcArgs; St : Boolean;
Begin
  T := CurT;
  Case K Of
    1 : R[0] := DOSBase;
    2, 3, 4 : R[0] := 0;
    5 : R[0] := OpenX(SGetZ(R[1], 255), R[2]);                       { Open }
    6 : Begin CloseX(R[1]); R[0] := DOSTRUE; End;                   { Close }
    7, 54 : Begin                                                   { Read, FRead }
          If K = 54 Then Begin C := R[3] * R[4]; End Else C := R[3];
          A := ReadX(R[1], R[2], C);
          If A = -2 Then
          Begin
            If Not BlockRetry(TK_BLOCK, 0) Then Exit;
            Exit;
          End;
          If (K = 54) And (A > 0) And (R[3] > 0) Then A := A Div R[3];
          R[0] := A;
        End;
    8, 55 : Begin                                                   { Write, FWrite }
          If K = 55 Then C := R[3] * R[4] Else C := R[3];
          A := WriteX(R[1], R[2], C);
          If (K = 55) And (A > 0) And (R[3] > 0) Then A := A Div R[3];
          R[0] := A;
        End;
    9 : R[0] := InputFh;
    10 : R[0] := OutputFh;
    11 : Begin                                                      { Seek }
           V := FhIdx(R[1]);
           If (V = 0) Or (VF[V].Kind = VF_CON) Then R[0] := -1
           Else
           Begin
             R[0] := VSeek(V, R[2], R[3]);
             If R[0] < 0 Then SetIoErr(FsErr);
           End;
         End;
    12 : Begin                                                      { DeleteFile }
           EntN := 0;
           If VDelete(ResolveCur(SGetZ(R[1], 255))) Then R[0] := DOSTRUE
           Else Begin R[0] := 0; SetIoErr(FsErr); End;
         End;
    13 : Begin                                                      { Rename }
           EntN := 0;
           If VRename(ResolveCur(SGetZ(R[1], 255)), ResolveCur(SGetZ(R[2], 255))) Then R[0] := DOSTRUE
           Else Begin R[0] := 0; SetIoErr(FsErr); End;
         End;
    14 : Begin                                                      { Lock }
           P := ResolveCur(SGetZ(R[1], 255));
           If (P <> '') And VStat(P, E) Then R[0] := LockNew(P, R[2])
           Else Begin R[0] := 0; If P = '' Then SetIoErr(218) Else SetIoErr(ERR_NOTFOUND); End;
         End;
    15 : LockFree(R[1]);                                             { UnLock }
    16 : If R[1] = 0 Then R[0] := 0 Else R[0] := LockNew(LockPath(R[1]), -2);  { DupLock }
    17 : If ExamineX(R[1], R[2]) Then R[0] := DOSTRUE Else R[0] := 0;
    18 : If ExNextX(R[1], R[2]) Then R[0] := DOSTRUE Else R[0] := 0;
    19 : Begin FillInfo(LockPath(R[1]), R[2]); R[0] := DOSTRUE; End; { Info }
    20 : Begin                                                      { CreateDir }
           P := ResolveCur(SGetZ(R[1], 255));
           EntN := 0;
           If VMkDir(P) Then R[0] := LockNew(P, -1)
           Else Begin R[0] := 0; SetIoErr(FsErr); End;
         End;
    21 : Begin                                                      { CurrentDir }
           A := CurTaskAdr;
           If A <> 0 Then
           Begin
             R[0] := SRL(A + 152);
             SWL(A + 152, R[1]);
           End;
         End;
    22 : Begin                                                      { IoErr }
           A := CurTaskAdr;
           If (A <> 0) And (SRB(A + 8) = NT_PROCESS) Then R[0] := SRL(A + 148) Else R[0] := 0;
         End;
    23 : Begin                                                      { CreateProc }
           ProcDefaults(Pa);
           Pa.Name := SGetZ(R[1], 60); Pa.Pri := Sx8(R[2]); Pa.Seg := R[3]; Pa.Stack := R[4];
           A := MakeProcess(Pa);
           If A <> 0 Then R[0] := A + 92 Else R[0] := 0;
         End;
    24 : If T >= 0 Then KillTask(T, R[1]);                          { Exit }
    25, 126, 128 : Begin                                            { LoadSeg }
           P := ResolveCur(SGetZ(R[1], 255));
           R[0] := LoadSegX(P);
         End;
    26, 127 : Begin UnLoadSegX(R[1]); R[0] := DOSTRUE; End;
    29 : R[0] := FsPort;                                            { DeviceProc }
    30 : Begin                                                      { SetComment }
           If VSetComment(ResolveCur(SGetZ(R[1], 255)), SGetZ(R[2], 80)) Then R[0] := DOSTRUE Else R[0] := 0;
         End;
    31 : Begin                                                      { SetProtection }
           If VSetProt(ResolveCur(SGetZ(R[1], 255)), R[2]) Then R[0] := DOSTRUE Else R[0] := 0;
         End;
    32 : Begin                                                      { DateStamp }
           NowStamp(A, B, C);
           SWL(R[1], A); SWL(R[1] + 4, B); SWL(R[1] + 8, C);
           R[0] := R[1];
         End;
    33 : Begin                                                      { Delay }
           If T < 0 Then Exit;
           If (Pend[T].Op = 1) And Pend[T].Done Then
           Begin
             Pend[T].Op := 0;
             R[0] := 0;
             Exit;
           End;
           If R[1] <= 0 Then Exit;
           Pend[T].Op := 1; Pend[T].Done := False;
           Pend[T].Val := NowMs + R[1] * 20;
           Tk[T].WaitFrames := R[1];
           If Not BlockRetry(TK_BLOCK, 0) Then Exit;
           { niveau imbrique : attente sur place }
           While NowMs < Pend[T].Val Do SpinLine;
           Pend[T].Op := 0;
         End;
    34 : Begin                                                      { WaitForChar }
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Kind = VF_CON) Then
           Begin
             If ConCharReady(VF[V].Con) Then
             Begin
               R[0] := DOSTRUE;
               If T >= 0 Then Pend[T].Op := 0;
               Exit;
             End;
             If T < 0 Then Begin R[0] := 0; Exit; End;
             If (Pend[T].Op = 5) And (NowMs >= Pend[T].Val) Then
             Begin
               Pend[T].Op := 0;
               R[0] := 0;
               Exit;
             End;
             If Pend[T].Op <> 5 Then
             Begin
               Pend[T].Op := 5;
               Pend[T].Val := NowMs + R[2] Div 1000;
             End;
             If R[2] <= 0 Then Begin Pend[T].Op := 0; R[0] := 0; Exit; End;
             If Not BlockRetry(TK_BLOCK, 0) Then Exit;
             R[0] := 0;
           End
           Else R[0] := DOSTRUE;
         End;
    35 : Begin                                                      { ParentDir }
           P := LockPath(R[1]);
           If P[Length(P)] = ':' Then R[0] := 0 Else R[0] := LockNew(ParentPath(P), -2);
         End;
    36 : Begin                                                      { IsInteractive }
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Kind = VF_CON) Then R[0] := DOSTRUE Else R[0] := 0;
         End;
    37, 101, 84 : Begin                                             { Execute, SystemTagList, RunCommand }
           If T < 0 Then Begin R[0] := -1; Exit; End;
           If (Pend[T].Op = 2) Then
           Begin
             If Pend[T].Done Then
             Begin
               Pend[T].Op := 0;
               R[0] := Pend[T].Res;
               If K = 37 Then R[0] := DOSTRUE;
               Exit;
             End;
             If Not BlockRetry(TK_BLOCK, 0) Then Exit;
             Exit;
           End;
           If K = 84 Then
           Begin
             { RunCommand : la liste de segments dans un processus enfant }
             ProcDefaults(Pa);
             Pa.Seg := R[1]; Pa.Stack := R[2];
             S := '';
             For I := 0 To MinL(R[4], 250) - 1 Do
               If SRB(R[3] + I) <> 10 Then S := S + Chr(SRB(R[3] + I));
             Pa.Args := S;
             Pa.Fin := InputFh; Pa.Fout := OutputFh; Pa.Ferr := OutputFh;
             Pa.Cli := True; Pa.Name := Tk[T].Name;
             Pa.Dir := LockNew(CurDir, -2);
             Pa.ConPort := SRL(CurTaskAdr + 164);
             Pa.Owner := 3; Pa.OwnerId := T;
             If MakeProcess(Pa) = 0 Then Begin R[0] := -1; Exit; End;
             St := True;
           End
           Else
           Begin
             S := SGetZ(R[1], 255);
             If K = 37 Then
             Begin
               B := R[2]; C := R[3];
               If C = 0 Then C := OutputFh;
               If B = 0 Then B := InputFh;
               A := RunCmdLine(S, B, C, False, St);
             End
             Else
             Begin
               B := TagData(R[2], $80000020 + 1, InputFh);      { SYS_Input }
               C := TagData(R[2], $80000020 + 2, OutputFh);     { SYS_Output }
               A := RunCmdLine(S, B, C, TagData(R[2], $80000020 + 3, 0) <> 0, St);
             End;
           End;
           If Not St Then
           Begin
             R[0] := A;
             If K = 37 Then R[0] := DOSTRUE;
             Exit;
           End;
           Pend[T].Op := 2; Pend[T].Done := False;
           If Not BlockRetry(TK_BLOCK, 0) Then Exit;
         End;
    38 : Begin                                                      { AllocDosObject }
           Case R[1] Of
             0 : Begin V := VFNew; VF[V].Kind := VF_NIL; R[0] := FhNew(V, False) Shl 2; End;
             1 : R[0] := AllocVecX(16, MEMF_PUBLIC Or MEMF_CLEAR);
             2 : R[0] := AllocVecX(260, MEMF_PUBLIC Or MEMF_CLEAR);
             3 : R[0] := AllocVecX(68 + 48, MEMF_PUBLIC Or MEMF_CLEAR);
             4 : R[0] := AllocVecX(64, MEMF_PUBLIC Or MEMF_CLEAR);
             5 : R[0] := AllocVecX(32, MEMF_PUBLIC Or MEMF_CLEAR);
           Else
             R[0] := 0;
           End;
         End;
    39 : If R[1] = 0 Then CloseX(R[2] Shr 2) Else FreeVecX(R[2]);    { FreeDosObject }
    40 : Begin                                                      { DoPkt }
           A := R[1]; B := R[2];
           C := ConOfPort(A);
           R[0] := DOSTRUE;
           If C >= 0 Then
           Begin
             If B = 994 Then ConSetRaw(C, R[3] <> 0)
             Else If B = 25 Then
             Begin
               D := R[3] Shl 2;
               SFill(D, 36, 0);
               SWL(D + 28, ConWindow(C));
               SWL(D + 24, $434F4E00);
             End
             Else If B = 20 Then
             Begin
               If ConCharReady(C) Then R[0] := DOSTRUE Else R[0] := 0;
             End;
           End
           Else If (B = 25) Or (B = 26) Then
           Begin
             If B = 25 Then D := R[3] Shl 2 Else D := R[4] Shl 2;
             FillInfo(BootPath, D);
           End;
         End;
    45..48 : R[0] := DOSTRUE;
    49 : Begin A := CurTaskAdr; R[0] := SRL(A + 156); SWL(A + 156, R[1]); End;
    50 : Begin A := CurTaskAdr; R[0] := SRL(A + 160); SWL(A + 160, R[1]); End;
    51 : Begin                                                      { FGetC }
           A := ReadX(R[1], TmpBuf, 1);
           If A = -2 Then
           Begin
             If Not BlockRetry(TK_BLOCK, 0) Then Exit;
             Exit;
           End;
           If A = 1 Then R[0] := SRB(TmpBuf) Else R[0] := -1;
         End;
    52 : Begin                                                      { FPutC }
           SWB(TmpBuf, R[2]);
           If WriteX(R[1], TmpBuf, 1) = 1 Then R[0] := R[2] And 255 Else R[0] := -1;
         End;
    53 : Begin                                                      { UnGetC }
           V := FhIdx(R[1]);
           If V <> 0 Then VF[V].UnGet := R[2] And 255;
           R[0] := DOSTRUE;
         End;
    56 : Begin                                                      { FGets }
           A := R[2]; C := 0;
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Kind = VF_CON) Then
           Begin
             B := ConRead(VF[V].Con, A, R[3] - 1);
             If B = -2 Then
             Begin
               If Not BlockRetry(TK_BLOCK, 0) Then Exit;
               Exit;
             End;
             If B <= 0 Then Begin R[0] := 0; Exit; End;
             SWB(A + B, 0);
             R[0] := A;
             Exit;
           End;
           While C < R[3] - 1 Do
           Begin
             If ReadX(R[1], A + C, 1) <> 1 Then Break;
             Inc(C);
             If SRB(A + C - 1) = 10 Then Break;
           End;
           SWB(A + C, 0);
           If C = 0 Then R[0] := 0 Else R[0] := A;
         End;
    57 : Begin                                                      { FPuts }
           S := SGetZ(R[2], 255);
           A := R[2]; C := 0;
           While (SRB(A + C) <> 0) And (C < 100000) Do Inc(C);
           If WriteX(R[1], A, C) = C Then R[0] := 0 Else R[0] := -1;
         End;
    58, 59, 159 : Begin                                             { VFWritef, VFPrintf, VPrintf }
           If K = 159 Then Begin B := OutputFh; A := R[1]; C := R[2]; End
           Else Begin B := R[1]; A := R[2]; C := R[3]; End;
           DoFmt(A, C, K = 58);
           For I := 0 To FmtN - 1 Do SWB(TmpBuf + I, Ord(FmtBig[I]));
           WriteX(B, TmpBuf, FmtN);
           R[0] := FmtN;
         End;
    60, 61 : R[0] := DOSTRUE;                                       { Flush, SetVBuf }
    62 : Begin                                                      { DupLockFromFH }
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Path <> '') Then R[0] := LockNew(VF[V].Path, -2) Else R[0] := 0;
         End;
    63 : Begin                                                      { OpenFromLock }
           P := LockPath(R[1]);
           V := VOpen(P, 1005);
           If V <> 0 Then
           Begin
             LockFree(R[1]);
             R[0] := FhNew(V, False);
           End
           Else R[0] := 0;
         End;
    64 : Begin                                                      { ParentOfFH }
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Path <> '') Then R[0] := LockNew(ParentPath(VF[V].Path), -2) Else R[0] := 0;
         End;
    65 : Begin                                                      { ExamineFH }
           V := FhIdx(R[1]);
           If (V <> 0) And VStat(VF[V].Path, E) Then
           Begin
             FillFib(R[2], E, 0);
             R[0] := DOSTRUE;
           End
           Else R[0] := 0;
         End;
    66 : R[0] := DOSTRUE;                                           { SetFileDate }
    67, 68 : Begin                                                  { NameFromLock, NameFromFH }
           If K = 67 Then P := LockPath(R[1])
           Else
           Begin
             V := FhIdx(R[1]);
             If V <> 0 Then P := VF[V].Path Else P := '';
           End;
           S := AmigaPath(P);
           If Length(S) + 1 > R[3] Then Begin R[0] := 0; SetIoErr(ERR_LINELONG); End
           Else Begin SPutZ(R[2], S); R[0] := DOSTRUE; End;
         End;
    69 : Begin                                                      { SplitName }
           S := SGetZ(R[1], 255);
           A := R[4] + 1; C := 0;
           While (A <= Length(S)) And (S[A] <> Chr(R[2] And 255)) And (C < R[5] - 1) Do
           Begin
             SWB(R[3] + C, Ord(S[A]));
             Inc(A); Inc(C);
           End;
           SWB(R[3] + C, 0);
           If A > Length(S) Then R[0] := -1 Else R[0] := A;
         End;
    70 : Begin                                                      { SameLock }
           P := LockPath(R[1]); Q := LockPath(R[2]);
           If UpStr(P) = UpStr(Q) Then R[0] := 0
           Else If Copy(P, 1, Pos(':', P)) = Copy(Q, 1, Pos(':', Q)) Then R[0] := 1
           Else R[0] := -1;
         End;
    71 : Begin                                                      { SetMode }
           V := FhIdx(R[1]);
           If (V <> 0) And (VF[V].Kind = VF_CON) Then ConSetRaw(VF[V].Con, R[2] <> 0);
           R[0] := DOSTRUE;
         End;
    72 : Begin                                                      { ExAll }
           P := LockPath(R[1]);
           A := R[2]; B := R[3]; D := R[4]; C := R[5];
           If (SRL(C + 4) = 0) Or (ExamP <> P) Then
           Begin
             If Not VList(P) Then Begin R[0] := 0; SetIoErr(ERR_NOTFOUND); Exit; End;
             ExamP := P;
           End;
           I := SRL(C + 4); V := 0; Prev := 0;
           SWL(C, 0);
           Case D Of
             1 : Sz := 8; 2 : Sz := 12; 3 : Sz := 16; 4 : Sz := 20; 5 : Sz := 32; 6 : Sz := 36;
           Else
             Sz := 40;
           End;
           While I < EntN Do
           Begin
             If (SRL(C + 8) <> 0) And Not WildMatch(SGetZ(SRL(C + 8), 120), Ent^[I].Name) Then
             Begin
               Inc(I);
               Continue;
             End;
             If V + Sz + Length(Ent^[I].Name) + Length(Ent^[I].Comment) + 6 > B Then Break;
             SFill(A + V, Sz, 0);
             SWL(A + V + 4, A + V + Sz);
             SPutZ(A + V + Sz, Ent^[I].Name);
             If D >= 2 Then If Ent^[I].IsDir Then SWL(A + V + 8, ST_USERDIR) Else SWL(A + V + 8, ST_FILE);
             If D >= 3 Then SWL(A + V + 12, Ent^[I].Size);
             If D >= 4 Then SWL(A + V + 16, Ent^[I].Prot);
             If D >= 5 Then Begin SWL(A + V + 20, Ent^[I].Days); SWL(A + V + 24, Ent^[I].Mins); SWL(A + V + 28, Ent^[I].Ticks); End;
             If D >= 6 Then
             Begin
               SWL(A + V + 32, A + V + Sz + Length(Ent^[I].Name) + 1);
               SPutZ(A + V + Sz + Length(Ent^[I].Name) + 1, Ent^[I].Comment);
             End;
             If Prev <> 0 Then SWL(Prev, A + V);
             Prev := A + V;
             SWL(C, SRL(C) + 1);
             V := (V + Sz + Length(Ent^[I].Name) + Length(Ent^[I].Comment) + 2 + 3) And Not 3;
             Inc(I);
           End;
           SWL(C + 4, I);
           If I >= EntN Then Begin R[0] := 0; SetIoErr(ERR_NOMORE); End Else R[0] := DOSTRUE;
         End;
    73, 74 : Begin R[0] := 0; SetIoErr(ERR_NOTKNOWN); End;
    75 : R[0] := DOSTRUE;
    76 : Begin                                                      { SetFileSize }
           V := FhIdx(R[1]);
           R[0] := -1;
           If (V <> 0) And (VF[V].Kind = VF_MEM) Then
           Begin
             Case R[3] Of
               -1 : A := R[2];
               1 : A := Nd^[VF[V].Node].Size + R[2];
             Else
               A := VF[V].Pos + R[2];
             End;
             If A >= 0 Then
             Begin
               NodeGrow(VF[V].Node, A);
               Nd^[VF[V].Node].Size := A;
               R[0] := A;
             End;
           End;
         End;
    77 : Begin A := CurTaskAdr; If A <> 0 Then Begin R[0] := SRL(A + 148); SWL(A + 148, R[1]); End; End;
    78 : Begin                                                      { Fault }
           S := FaultS(R[1]);
           If R[2] <> 0 Then S := SGetZ(R[2], 100) + ': ' + S;
           If Length(S) >= R[4] Then S := Copy(S, 1, MaxL(0, R[4] - 1));
           SPutZ(R[3], S);
           R[0] := Length(S);
         End;
    79 : Begin                                                      { PrintFault }
           S := FaultS(R[1]);
           If R[2] <> 0 Then S := SGetZ(R[2], 100) + ': ' + S;
           WriteS(OutputFh, S + Chr(10));
           R[0] := DOSTRUE;
         End;
    80 : R[0] := DOSTRUE;
    82 : Begin A := CurTaskAdr; If A <> 0 Then R[0] := SRL(A + 172) Shl 2 Else R[0] := 0; End;
    83 : Begin                                                      { CreateNewProc }
           A := R[1];
           ProcDefaults(Pa);
           Pa.Seg := TagData(A, NP_ + 1, 0);
           Pa.FreeSeg := TagData(A, NP_ + 2, -1) <> 0;
           Pa.Entry := TagData(A, NP_ + 3, 0);
           If Pa.Entry <> 0 Then Pa.FreeSeg := False;
           Pa.Fin := TagData(A, NP_ + 4, 0);
           If Pa.Fin = 0 Then Pa.Fin := OpenX('NIL:', 1005);
           Pa.Fout := TagData(A, NP_ + 5, 0);
           If Pa.Fout = 0 Then Pa.Fout := OpenX('NIL:', 1006);
           Pa.CloseIn := TagData(A, NP_ + 6, -1) <> 0;
           Pa.CloseOut := TagData(A, NP_ + 7, -1) <> 0;
           Pa.Ferr := TagData(A, NP_ + 8, Pa.Fout);
           B := TagData(A, NP_ + 10, -9);
           If B = -9 Then Pa.Dir := LockNew(CurDir, -2) Else If B <> 0 Then Pa.Dir := B;
           Pa.Stack := TagData(A, NP_ + 11, 4000);
           C := TagData(A, NP_ + 12, 0);
           If C <> 0 Then Pa.Name := SGetZ(C, 60) Else Pa.Name := 'Nouveau processus';
           Pa.Pri := TagData(A, NP_ + 13, 0);
           Pa.ConPort := TagData(A, NP_ + 14, SRL(CurTaskAdr + 164));
           Pa.WinPtr := TagData(A, NP_ + 15, 0);
           Pa.Cli := TagData(A, NP_ + 18, 0) <> 0;
           C := TagData(A, NP_ + 21, 0);
           If C <> 0 Then Pa.Args := SGetZ(C, 250);
           R[0] := MakeProcess(Pa);
         End;
    85 : Begin A := CurTaskAdr; R[0] := SRL(A + 164); End;
    86 : Begin A := CurTaskAdr; R[0] := SRL(A + 164); SWL(A + 164, R[1]); End;
    87 : R[0] := FsPort;
    88 : R[0] := FsPort;
    89 : Begin A := CurTaskAdr; R[0] := SRL(A + 204); End;
    90 : Begin A := CurTaskAdr; R[0] := SRL(A + 204); SWL(A + 204, R[1]); End;
    91 : R[0] := 0;
    92 : R[0] := 1;
    93, 95, 97 : Begin                                              { SetCurrentDirName, SetProgramName, SetPrompt }
           A := SRL(CurTaskAdr + 172) Shl 2;
           If A <> 0 Then
           Begin
             If K = 93 Then B := SRL(A + 4) Shl 2 Else If K = 95 Then B := SRL(A + 16) Shl 2 Else B := SRL(A + 24) Shl 2;
             If B <> 0 Then SPutB(B, Copy(SGetZ(R[1], 120), 1, 120));
             R[0] := DOSTRUE;
           End
           Else R[0] := 0;
         End;
    94, 96, 98 : Begin                                              { GetCurrentDirName, GetProgramName, GetPrompt }
           A := SRL(CurTaskAdr + 172) Shl 2;
           S := '';
           If A <> 0 Then
           Begin
             If K = 94 Then B := SRL(A + 4) Shl 2 Else If K = 96 Then B := SRL(A + 16) Shl 2 Else B := SRL(A + 24) Shl 2;
             If B <> 0 Then S := SGetB(B);
           End
           Else If K = 94 Then S := AmigaPath(CurDir)
           Else If (K = 96) And (T >= 0) Then S := Tk[T].Name;
           If Length(S) >= R[2] Then S := Copy(S, 1, MaxL(0, R[2] - 1));
           SPutZ(R[1], S);
           R[0] := DOSTRUE;
         End;
    99 : Begin A := CurTaskAdr; R[0] := SRL(A + 188); SWL(A + 188, R[1]); End;
    100 : Begin A := CurTaskAdr; R[0] := SRL(A + 188); End;
    102, 103, 104, 105 : Begin                                      { AssignLock, AssignLate, AssignPath, AssignAdd }
           S := SGetZ(R[1], 40);
           If K = 102 Then
           Begin
             If R[2] = 0 Then AsgSet(S, '') Else AsgSet(S, LockPath(R[2]));
             LockFree(R[2]);
           End
           Else If K = 105 Then AsgSet(S, LockPath(R[2]))
           Else AsgSet(S, ResolveCur(SGetZ(R[2], 200)));
           DosListBuild;
           R[0] := DOSTRUE;
         End;
    106 : R[0] := DOSTRUE;
    107 : Begin                                                     { GetDeviceProc }
           A := AllocVecX(16, MEMF_PUBLIC Or MEMF_CLEAR);
           SWL(A, FsPort);
           P := ResolveCur(SGetZ(R[1], 200));
           If P = '' Then Begin FreeVecX(A); R[0] := 0; Exit; End;
           SWL(A + 4, LockNew(ParentPath(P), -2));
           R[0] := A;
         End;
    108 : If R[1] <> 0 Then Begin LockFree(SRL(R[1] + 4)); FreeVecX(R[1]); End;
    109, 111 : R[0] := DosListHead Shl 2;                           { LockDosList }
    110 : ;
    112, 113 : R[0] := DOSTRUE;
    114 : Begin                                                     { FindDosEntry }
           S := UpStr(SGetZ(R[2], 60));
           If (Length(S) > 0) And (S[Length(S)] = ':') Then S := Copy(S, 1, Length(S) - 1);
           B := R[1];
           If B = DosListHead Shl 2 Then B := DosListHead Shl 2 Else B := SRL(B) Shl 2;
           R[0] := 0;
           While B <> 0 Do
           Begin
             If S = UpStr(SGetB(SRL(B + 40) Shl 2)) Then
             Begin
               R[0] := B;
               Break;
             End;
             B := SRL(B) Shl 2;
           End;
         End;
    115 : Begin                                                     { NextDosEntry }
           A := SRL(R[1]) Shl 2;
           While (A <> 0) And (((R[2] Shr 2) And (1 Shl SRL(A + 4))) = 0) And ((R[2] And $1C) <> 0) Do A := SRL(A) Shl 2;
           R[0] := A;
         End;
    116 : R[0] := DosNode(R[2], SGetZ(R[1], 60), 0, 0) Shl 2;
    117 : ;
    118 : R[0] := DOSTRUE;                                          { IsFileSystem }
    119 : Begin                                                     { Format }
           If DfIn Or (DfPath <> '') Then
           Begin
             If DfPath = '' Then Begin R[0] := 0; Exit; End;
             If DfFormat(DfPath, SGetZ(R[2], 30)) Then R[0] := DOSTRUE Else R[0] := 0;
           End
           Else R[0] := 0;
         End;
    120 : Begin                                                     { Relabel }
           S := UpStr(SGetZ(R[1], 40));
           If (S = 'DF0:') And DfIn Then
           Begin
             DfName := SGetZ(R[2], 30); DfDirty := True;
             DosListBuild;
             R[0] := DOSTRUE;
           End
           Else R[0] := 0;
         End;
    121, 122 : R[0] := DOSTRUE;
    123 : Begin                                                     { CompareDates }
           A := SRL(R[1]) - SRL(R[2]);
           If A = 0 Then A := SRL(R[1] + 4) - SRL(R[2] + 4);
           If A = 0 Then A := SRL(R[1] + 8) - SRL(R[2] + 8);
           R[0] := -A;
         End;
    124 : Begin                                                     { DateToStr }
           A := R[1];
           If SRL(A + 14) <> 0 Then SPutZ(SRL(A + 14), 'Dimanche');
           If SRL(A + 18) <> 0 Then SPutZ(SRL(A + 18), DateStr(SRL(A)));
           If SRL(A + 22) <> 0 Then SPutZ(SRL(A + 22), TimeStr(SRL(A + 4), SRL(A + 8)));
           R[0] := DOSTRUE;
         End;
    125 : R[0] := DOSTRUE;
    129, 131 : R[0] := DOSTRUE;
    130 : R[0] := 0;
    132 : Begin                                                     { CheckSignal }
           A := CurTaskAdr;
           B := SRL(A + 26) And R[1];
           SWL(A + 26, SRL(A + 26) And Not B);
           R[0] := B;
         End;
    133 : R[0] := ReadArgsX(R[1], R[2], R[3]);                      { ReadArgs }
    134 : Begin                                                     { FindArg }
           S := SGetZ(R[1], 255);
           Q := UpStr(SGetZ(R[2], 60));
           A := 0; R[0] := -1;
           S := S + ',';
           While S <> '' Do
           Begin
             I := Pos(',', S);
             P := UpStr(Copy(S, 1, I - 1));
             S := Copy(S, I + 1, 255);
             If Pos('/', P) > 0 Then P := Copy(P, 1, Pos('/', P) - 1);
             P := P + '=';
             While P <> '' Do
             Begin
               I := Pos('=', P);
               If Copy(P, 1, I - 1) = Q Then Begin R[0] := A; Exit; End;
               P := Copy(P, I + 1, 255);
             End;
             Inc(A);
           End;
         End;
    135 : Begin                                                     { ReadItem }
           A := R[3];
           If A = 0 Then Begin R[0] := 0; Exit; End;
           B := SRL(A); C := SRL(A + 4); D := SRL(A + 8);
           While (D < C) And (SRB(B + D) In [32, 9]) Do Inc(D);
           If (D >= C) Or (SRB(B + D) In [10, 0, Ord(';')]) Then
           Begin
             SWL(A + 8, D);
             SWB(R[1], 0);
             R[0] := 0;
             Exit;
           End;
           I := 0;
           If SRB(B + D) = 34 Then
           Begin
             Inc(D);
             While (D < C) And (SRB(B + D) <> 34) And (I < R[2] - 1) Do
             Begin
               SWB(R[1] + I, SRB(B + D)); Inc(I); Inc(D);
             End;
             Inc(D);
             R[0] := 2;
           End
           Else
           Begin
             While (D < C) And Not (SRB(B + D) In [32, 9, 10, 0, Ord('=')]) And (I < R[2] - 1) Do
             Begin
               SWB(R[1] + I, SRB(B + D)); Inc(I); Inc(D);
             End;
             If (D < C) And (SRB(B + D) = Ord('=')) Then Inc(D);
             R[0] := 1;
           End;
           SWB(R[1] + I, 0);
           SWL(A + 8, D);
         End;
    136 : Begin                                                     { StrToLong }
           S := SGetZ(R[1], 40);
           I := 1; A := 0; B := 1;
           While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
           If (I <= Length(S)) And (S[I] = '-') Then Begin B := -1; Inc(I); End
           Else If (I <= Length(S)) And (S[I] = '+') Then Inc(I);
           C := I;
           While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
           Begin
             A := A * 10 + Ord(S[I]) - 48;
             Inc(I);
           End;
           If I = C Then R[0] := -1
           Else
           Begin
             SWL(R[2], A * B);
             R[0] := I - 1;
           End;
         End;
    137, 138 : Begin                                                { MatchFirst, MatchNext }
           If K = 137 Then
           Begin
             A := R[2]; S := SGetZ(R[1], 255);
             P := ResolveCur(S);
             Q := BaseName(P);
             If Not HasWild(Q) Then
             Begin
               If VStat(P, E) Then
               Begin
                 MatchList^[0] := E; MatchN := 1;
                 MatchDir := ParentPath(P);
               End
               Else MatchN := 0;
             End
             Else
             Begin
               MatchDir := ParentPath(P);
               MatchN := 0;
               If VList(MatchDir) Then
                 For I := 0 To EntN - 1 Do
                   If WildMatch(Q, Ent^[I].Name) And (MatchN < 200) Then
                   Begin
                     MatchList^[MatchN] := Ent^[I];
                     Inc(MatchN);
                   End;
             End;
             MatchI := 0;
             MatchAp := A;
             B := AllocVecX(280, MEMF_PUBLIC Or MEMF_CLEAR);
             SWL(B + 8, LockNew(MatchDir, -2));
             SWL(A, B); SWL(A + 4, B);
           End;
           A := R[1];
           If K = 137 Then A := R[2];
           If MatchI >= MatchN Then
           Begin
             R[0] := ERR_NOMORE;
             SetIoErr(ERR_NOMORE);
             Exit;
           End;
           FillFib(A + 20, MatchList^[MatchI], MatchI + 1);
           B := SRW(A + 18);
           If B > 0 Then
           Begin
             S := AmigaPath(JoinPath(MatchDir, MatchList^[MatchI].Name));
             If Length(S) >= B Then S := Copy(S, 1, B - 1);
             SPutZ(A + 280, S);
           End;
           Inc(MatchI);
           R[0] := 0;
         End;
    139 : Begin                                                     { MatchEnd }
           B := SRL(R[1]);
           If B <> 0 Then
           Begin
             LockFree(SRL(B + 8));
             FreeVecX(B);
             SWL(R[1], 0); SWL(R[1] + 4, 0);
           End;
         End;
    140, 161 : Begin                                                { ParsePattern(NoCase) }
           S := SGetZ(R[1], 255);
           If Length(S) >= R[3] Then Begin R[0] := -1; Exit; End;
           If K = 161 Then S := UpStr(S);
           SPutZ(R[2], S);
           If HasWild(S) Then R[0] := 1 Else R[0] := 0;
         End;
    141, 162 : If WildMatch(SGetZ(R[1], 255), SGetZ(R[2], 255)) Then R[0] := DOSTRUE Else R[0] := 0;
    143 : FreeArgsX(R[1]);
    145 : Begin                                                     { FilePart }
           A := R[1]; S := SGetZ(A, 255);
           I := Length(S);
           While (I > 0) And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
           R[0] := A + I;
         End;
    146 : Begin                                                     { PathPart }
           A := R[1]; S := SGetZ(A, 255);
           I := Length(S);
           While (I > 0) And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
           If (I > 0) And (S[I] = '/') Then Dec(I);
           If (I > 0) And (S[I] = ':') Then R[0] := A + I Else R[0] := A + I;
           If (I > 0) And (S[I + 1] = '/') Then R[0] := A + I;
         End;
    147 : Begin                                                     { AddPart }
           S := SGetZ(R[1], 255); Q := SGetZ(R[2], 255);
           If Pos(':', Q) > 0 Then S := Q
           Else If (S = '') Or (S[Length(S)] = ':') Or (S[Length(S)] = '/') Then S := S + Q
           Else S := S + '/' + Q;
           If Length(S) >= R[3] Then R[0] := 0
           Else Begin SPutZ(R[1], S); R[0] := DOSTRUE; End;
         End;
    148, 149 : R[0] := DOSTRUE;
    150 : Begin                                                     { SetVar }
           S := SGetZ(R[1], 40);
           If R[3] < 0 Then Q := SGetZ(R[2], 250) Else Q := SGetZ(R[2], MinL(R[3], 250));
           SetVarS(S, Q, (R[4] And $200) = 0);
           If (R[4] And $200) = 0 Then SetVarS(S, Q, False);
           R[0] := DOSTRUE;
         End;
    151 : Begin                                                     { GetVar }
           If GetVarS(SGetZ(R[1], 40), Q) Then
           Begin
             If Length(Q) >= R[3] Then Q := Copy(Q, 1, MaxL(0, R[3] - 1));
             SPutZ(R[2], Q);
             R[0] := Length(Q);
           End
           Else
           Begin
             R[0] := -1;
             SetIoErr(ERR_NOTFOUND);
           End;
         End;
    152 : Begin DelVarS(SGetZ(R[1], 40), False); DelVarS(SGetZ(R[1], 40), True); R[0] := DOSTRUE; End;
    153 : R[0] := 0;
    157 : R[0] := WriteX(OutputFh, R[1], R[2]);                     { WriteChars }
    158 : Begin                                                     { PutStr }
           A := R[1]; C := 0;
           While (SRB(A + C) <> 0) And (C < 100000) Do Inc(C);
           WriteX(OutputFh, A, C);
           R[0] := 0;
         End;
    164 : R[0] := DOSTRUE;
    165 : ;
    166 : R[0] := DOSTRUE;
  Else
    R[0] := 0;
  End;
End;

{ ==================================================================== }
{ graphics.library : dessin dans les plans, texte, copies, vues         }
{ ==================================================================== }
{ Le dessin se fait directement dans les plans de bits de la memoire de
  l'Amiga (BitMap). Un RastPort qui a une couche (Layer) de l'hote est
  celui d'une fenetre : il dessine dans l'image privee de la fenetre
  (decalage et rectangle de coupe de la couche), et la zone touchee est
  recopiee a l'ecran a la fin de la trame (composition, voir Intuition).
  Les vues (View, ViewPort) deviennent de vraies listes du Copper. }

Const
  JAM1 = 0; JAM2 = 1; COMPLEMENT = 2; INVERSVID = 4;
  MaxLay = 96;

Var
  GfxBase, LayersBase : LongInt;
  { etat du dessin courant (RpSet) }
  GRp, GBm, GBpr, GRows, GDepth, GOx, GOy, GCx1, GCy1, GCx2, GCy2, GWin : LongInt;
  GFg, GBg, GMode, GMask, GOl : LongInt;
  GPl : Array[0..7] Of LongInt;
  GOk : Boolean;
  DX1, DY1, DX2, DY2 : LongInt;          { zone touchee (coordonnees de l'image) }
  { couches de l'hote }
  LyAdr, LyOx, LyOy, LyX1, LyY1, LyX2, LyY2, LyWin : Array[0..MaxLay - 1] Of LongInt;
  { polices }
  Glyph8 : Array[0..255, 0..7] Of Byte;
  Glyph16 : Array[0..255, 0..15] Of Byte;
  Topaz8, Plaque16 : LongInt;
  { sprites }
  SprData : Array[0..7] Of LongInt;
  SprBlank : LongInt;
  SprOwned : Array[0..7] Of Boolean;
  { vue active }
  CopInit : LongInt;
  BeamWant : LongInt;                   { 0 NTSC, 1 PAL : vues des programmes }
  ViewBeam : LongInt;

Procedure WinDirty(W, X1, Y1, X2, Y2 : LongInt); Forward;

{ ---------------------------------------------------------- couches }

Function LayIdx(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  LayIdx := -1;
  If A = 0 Then Exit;
  For I := 0 To MaxLay - 1 Do
    If LyAdr[I] = A Then
    Begin
      LayIdx := I;
      Exit;
    End;
End;

Function LayNew(A, Ox, Oy, X1, Y1, X2, Y2, W : LongInt) : LongInt;
Var I : LongInt;
Begin
  LayNew := -1;
  For I := 0 To MaxLay - 1 Do
    If LyAdr[I] = 0 Then
    Begin
      LyAdr[I] := A; LyOx[I] := Ox; LyOy[I] := Oy;
      LyX1[I] := X1; LyY1[I] := Y1; LyX2[I] := X2; LyY2[I] := Y2;
      LyWin[I] := W;
      LayNew := I;
      Exit;
    End;
End;

Procedure LayFree(A : LongInt);
Var I : LongInt;
Begin
  I := LayIdx(A);
  If I >= 0 Then LyAdr[I] := 0;
End;

{ ---------------------------------------------------------- RastPort }

Procedure RpSet(Rp : LongInt);
Var I, L, W : LongInt;
Begin
  GOk := False;
  GRp := Rp;
  If Rp = 0 Then Exit;
  GBm := SRL(Rp + 4);
  If GBm = 0 Then Exit;
  GBpr := SRW(GBm); GRows := SRW(GBm + 2); GDepth := SRB(GBm + 5);
  If GDepth > 8 Then GDepth := 8;
  For I := 0 To 7 Do GPl[I] := SRL(GBm + 8 + I * 4);
  GOx := 0; GOy := 0; GCx1 := 0; GCy1 := 0;
  GCx2 := GBpr * 8 - 1; GCy2 := GRows - 1; GWin := -1;
  L := LayIdx(SRL(Rp));
  If L >= 0 Then
  Begin
    GOx := LyOx[L]; GOy := LyOy[L];
    GCx1 := MaxL(GCx1, LyX1[L]); GCy1 := MaxL(GCy1, LyY1[L]);
    GCx2 := MinL(GCx2, LyX2[L]); GCy2 := MinL(GCy2, LyY2[L]);
    GWin := LyWin[L];
  End;
  GFg := SRB(Rp + 25); GBg := SRB(Rp + 26); GMode := SRB(Rp + 28);
  GMask := SRB(Rp + 24); GOl := SRB(Rp + 27);
  If (GMode And INVERSVID) <> 0 Then
  Begin
    W := GFg; GFg := GBg; GBg := W;
  End;
  DX1 := 99999; DY1 := 99999; DX2 := -1; DY2 := -1;
  GOk := (GBpr > 0) And (GRows > 0);
End;

Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < DX1 Then DX1 := X1;
  If Y1 < DY1 Then DY1 := Y1;
  If X2 > DX2 Then DX2 := X2;
  If Y2 > DY2 Then DY2 := Y2;
End;

{ fin d'une operation de dessin : la fenetre est a recomposer }
Procedure GDone;
Begin
  If (GWin >= 0) And (DX2 >= DX1) Then WinDirty(GWin, DX1, DY1, DX2, DY2);
End;

Function PlaneOk(P : LongInt) : Boolean;
Begin
  PlaneOk := (P > 0) And (P < MemTop) And (P <> -1);
End;

{ un point (coordonnees de l'image, deja coupees) }
Procedure PutPix(X, Y, Pen : LongInt);
Var P, A, B : LongInt;
Begin
  B := $80 Shr (X And 7);
  For P := 0 To GDepth - 1 Do
    If ((GMask Shr P) And 1) <> 0 Then
      If PlaneOk(GPl[P]) Then
      Begin
        A := GPl[P] + Y * GBpr + (X Shr 3);
        If (GMode And COMPLEMENT) <> 0 Then Mem^[A] := Mem^[A] Xor B
        Else If ((Pen Shr P) And 1) <> 0 Then Mem^[A] := Mem^[A] Or B
        Else Mem^[A] := Mem^[A] And Not B;
      End;
End;

Function GetPix(X, Y : LongInt) : LongInt;
Var P, A, B, V : LongInt;
Begin
  V := 0;
  B := $80 Shr (X And 7);
  For P := 0 To GDepth - 1 Do
    If PlaneOk(GPl[P]) Then
    Begin
      A := GPl[P] + Y * GBpr + (X Shr 3);
      If (Mem^[A] And B) <> 0 Then V := V Or (1 Shl P);
    End;
  GetPix := V;
End;

{ point aux coordonnees du RastPort }
Procedure GPlot(X, Y, Pen : LongInt);
Begin
  X := X + GOx; Y := Y + GOy;
  If (X < GCx1) Or (X > GCx2) Or (Y < GCy1) Or (Y > GCy2) Then Exit;
  PutPix(X, Y, Pen);
  GTouch(X, Y, X, Y);
End;

{ segment horizontal X1..X2 (coordonnees de l'image, coupe) }
Procedure HSpan(X1, X2, Y, Pen : LongInt);
Var P, A, B1, B2, M1, M2, K, V : LongInt; Cmp, On : Boolean;
Begin
  If X1 < GCx1 Then X1 := GCx1;
  If X2 > GCx2 Then X2 := GCx2;
  If (X2 < X1) Or (Y < GCy1) Or (Y > GCy2) Then Exit;
  GTouch(X1, Y, X2, Y);
  B1 := X1 Shr 3; B2 := X2 Shr 3;
  M1 := $FF Shr (X1 And 7);
  M2 := ($FF00 Shr ((X2 And 7) + 1)) And $FF;
  Cmp := (GMode And COMPLEMENT) <> 0;
  For P := 0 To GDepth - 1 Do
    If (((GMask Shr P) And 1) <> 0) And PlaneOk(GPl[P]) Then
    Begin
      A := GPl[P] + Y * GBpr;
      On := ((Pen Shr P) And 1) <> 0;
      If B1 = B2 Then
      Begin
        M1 := M1 And M2;
        If Cmp Then Mem^[A + B1] := Mem^[A + B1] Xor M1
        Else If On Then Mem^[A + B1] := Mem^[A + B1] Or M1
        Else Mem^[A + B1] := Mem^[A + B1] And Not M1;
      End
      Else
      Begin
        If Cmp Then
        Begin
          Mem^[A + B1] := Mem^[A + B1] Xor M1;
          For K := B1 + 1 To B2 - 1 Do Mem^[A + K] := Mem^[A + K] Xor $FF;
          Mem^[A + B2] := Mem^[A + B2] Xor M2;
        End
        Else
        Begin
          If On Then V := $FF Else V := 0;
          If On Then Mem^[A + B1] := Mem^[A + B1] Or M1 Else Mem^[A + B1] := Mem^[A + B1] And Not M1;
          If B2 - B1 > 1 Then FillChar(Mem^[A + B1 + 1], B2 - B1 - 1, V);
          If On Then Mem^[A + B2] := Mem^[A + B2] Or M2 Else Mem^[A + B2] := Mem^[A + B2] And Not M2;
        End;
      End;
    End;
End;

{ rectangle plein (coordonnees du RastPort) avec motif de remplissage }
Procedure GRect(X1, Y1, X2, Y2, Pen : LongInt);
Var Y, X, Pt, Sz, W : LongInt;
Begin
  X1 := X1 + GOx; X2 := X2 + GOx; Y1 := Y1 + GOy; Y2 := Y2 + GOy;
  If Y1 < GCy1 Then Y1 := GCy1;
  If Y2 > GCy2 Then Y2 := GCy2;
  Pt := SRL(GRp + 8);
  Sz := SRBs(GRp + 29);
  If (Pt = 0) Or (Sz < 0) Then
  Begin
    For Y := Y1 To Y2 Do HSpan(X1, X2, Y, Pen);
    Exit;
  End;
  If X1 < GCx1 Then X1 := GCx1;
  If X2 > GCx2 Then X2 := GCx2;
  If X2 < X1 Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    W := SRW(Pt + ((Y - GOy) And ((1 Shl Sz) - 1)) * 2);
    For X := X1 To X2 Do
      If ((W Shr (15 - ((X - GOx) And 15))) And 1) <> 0 Then PutPix(X, Y, Pen)
      Else If (GMode And 7) = JAM2 Then PutPix(X, Y, GBg);
  End;
  GTouch(X1, Y1, X2, Y2);
End;

{ ligne avec motif de trait (rp_LinePtrn) }
Procedure GLine(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, Er, E2, Pt, Cnt : LongInt;
Begin
  Pt := SRW(GRp + 34);
  Cnt := SRB(GRp + 30);
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  Er := Dx + Dy;
  While True Do
  Begin
    If (Pt = $FFFF) Or (((Pt Shr (15 - (Cnt And 15))) And 1) <> 0) Then GPlot(X1, Y1, GFg)
    Else If (GMode And 7) = JAM2 Then GPlot(X1, Y1, GBg);
    Inc(Cnt);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * Er;
    If E2 >= Dy Then Begin Er := Er + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin Er := Er + Dx; Y1 := Y1 + Sy; End;
  End;
  SWB(GRp + 30, Cnt And 15);
End;

{ 8 points d'un caractere (bits, de gauche a droite) a (X, Y) de l'image }
Procedure Put8(X, Y, Bits, Wd : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Wd - 1 Do
  Begin
    If (X + K < GCx1) Or (X + K > GCx2) Then Continue;
    If ((Bits Shr (7 - K)) And 1) <> 0 Then PutPix(X + K, Y, GFg)
    Else If (GMode And 7) = JAM2 Then PutPix(X + K, Y, GBg);
  End;
End;

{ version rapide : caractere aligne sur un octet, entierement visible }
Procedure Put8Fast(X, Y, Bits : LongInt);
Var P, A : LongInt;
Begin
  For P := 0 To GDepth - 1 Do
    If (((GMask Shr P) And 1) <> 0) And PlaneOk(GPl[P]) Then
    Begin
      A := GPl[P] + Y * GBpr + (X Shr 3);
      If (GMode And COMPLEMENT) <> 0 Then Mem^[A] := Mem^[A] Xor Bits
      Else If (GMode And 7) = JAM2 Then
      Begin
        If ((GFg Shr P) And 1) <> 0 Then
        Begin
          If ((GBg Shr P) And 1) <> 0 Then Mem^[A] := $FF Else Mem^[A] := Bits;
        End
        Else If ((GBg Shr P) And 1) <> 0 Then Mem^[A] := Bits Xor $FF
        Else Mem^[A] := 0;
      End
      Else If ((GFg Shr P) And 1) <> 0 Then Mem^[A] := Mem^[A] Or Bits
      Else Mem^[A] := Mem^[A] And Not Bits;
    End;
End;

{ police d'un RastPort : 8 ou 16 lignes }
Function FontH(F : LongInt) : LongInt;
Begin
  If (F <> 0) And (SRW(F + 20) >= 12) Then FontH := 16 Else FontH := 8;
End;

Function FontBase(F : LongInt) : LongInt;
Begin
  If (F <> 0) And (SRW(F + 20) >= 12) Then FontBase := 12 Else FontBase := 6;
End;

{ texte (Latin-1) a la position courante ; avance cp_x }
Procedure GText(S : String);
Var I, X, Y, H, R, B, C, F, St, Wd, Yb : LongInt; Fast : Boolean;
Begin
  F := SRL(GRp + 52);
  H := FontH(F);
  St := SRB(GRp + 56);
  X := SRWs(GRp + 36) + GOx;
  Yb := SRWs(GRp + 38) + GOy;
  Y := Yb - FontBase(F);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    Wd := 8;
    If (X > GCx2) Then Break;
    If X + Wd - 1 >= GCx1 Then
    Begin
      Fast := ((X And 7) = 0) And (X >= GCx1) And (X + 7 <= GCx2) And ((St And 2) = 0);
      For R := 0 To H - 1 Do
      Begin
        If (Y + R < GCy1) Or (Y + R > GCy2) Then Continue;
        If H = 16 Then B := Glyph16[C, R] Else B := Glyph8[C, R];
        If (St And 2) <> 0 Then B := B Or (B Shr 1);
        If ((St And 1) <> 0) And (R = H - 1) Then B := $FF;
        If Fast Then Put8Fast(X, Y + R, B) Else Put8(X, Y + R, B, Wd);
      End;
      GTouch(MaxL(X, GCx1), MaxL(Y, GCy1), MinL(X + Wd - 1, GCx2), MinL(Y + H - 1, GCy2));
    End;
    X := X + Wd;
  End;
  SWW(GRp + 36, X - GOx);
End;

{ chaine de l'Amiga (adresse, longueur) }
Function SGetN(A, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  S[0] := Chr(N);
  For K := 1 To N Do S[K] := Chr(SRB(A + K - 1));
  SGetN := S;
End;

{ ---------------------------------------------------------- copies de bits }

{ N bits (1..16) d'une ligne d'un plan, a partir du point X }
Function GetBits(Pl, Bpr, X, Y, N : LongInt) : LongInt;
Var A, V : LongInt;
Begin
  A := Pl + Y * Bpr + (X Shr 3);
  V := (LongInt(Mem^[A]) Shl 16) Or (LongInt(Mem^[A + 1]) Shl 8) Or Mem^[A + 2];
  V := (V Shl (X And 7)) And $FFFFFF;
  GetBits := (V Shr (24 - N)) And ((1 Shl N) - 1);
End;

Procedure PutBits(Pl, Bpr, X, Y, N, V : LongInt);
Var A, Sh, M, Old : LongInt;
Begin
  A := Pl + Y * Bpr + (X Shr 3);
  Sh := 24 - N - (X And 7);
  M := (((1 Shl N) - 1) Shl Sh) And $FFFFFF;
  V := ((V And ((1 Shl N) - 1)) Shl Sh) And $FFFFFF;
  Old := (LongInt(Mem^[A]) Shl 16) Or (LongInt(Mem^[A + 1]) Shl 8) Or Mem^[A + 2];
  Old := (Old And Not M) Or V;
  Mem^[A] := (Old Shr 16) And 255;
  If (M And $FF00) <> 0 Then Mem^[A + 1] := (Old Shr 8) And 255;
  If (M And $FF) <> 0 Then Mem^[A + 2] := Old And 255;
End;

Var
  RowTmp : Array[0..1023] Of LongInt;

{ copie d'un rectangle de plans avec un minterme (A = masque) ;
  MaskPl : plan de masque (0 : aucun) }
Procedure BitBlt(SBm, Sx, Sy, DBm, Dx, Dy, W, H, Mt, PlMask, MaskPl, MaskBpr : LongInt);
Var P, Y, Yi, X, N, S, D, A, Sp, Dp, Sbpr, Dbpr, Dep, Ys, Yd, K : LongInt;
Begin
  If (W <= 0) Or (H <= 0) Or (SBm = 0) Or (DBm = 0) Then Exit;
  Sbpr := SRW(SBm); Dbpr := SRW(DBm);
  Dep := MinL(SRB(SBm + 5), SRB(DBm + 5));
  If Dep > 8 Then Dep := 8;
  Mt := Mt And $FF;
  For P := 0 To Dep - 1 Do
  Begin
    If ((PlMask Shr P) And 1) = 0 Then Continue;
    Sp := SRL(SBm + 8 + P * 4); Dp := SRL(DBm + 8 + P * 4);
    If Not PlaneOk(Dp) Then Continue;
    For Yi := 0 To H - 1 Do
    Begin
      { sens de la copie : de bas en haut si la destination est plus bas }
      If (Sp = Dp) And (Dy > Sy) Then Y := H - 1 - Yi Else Y := Yi;
      Ys := Sy + Y; Yd := Dy + Y;
      { copie simple alignee sur l'octet }
      If (Mt = $C0) And (MaskPl = 0) And PlaneOk(Sp) And ((Sx And 7) = 0) And ((Dx And 7) = 0) And (W >= 8) Then
      Begin
        N := W Shr 3;
        Move(Mem^[Sp + Ys * Sbpr + (Sx Shr 3)], Mem^[Dp + Yd * Dbpr + (Dx Shr 3)], N);
        X := N * 8;
        While X < W Do
        Begin
          N := MinL(16, W - X);
          PutBits(Dp, Dbpr, Dx + X, Yd, N, GetBits(Sp, Sbpr, Sx + X, Ys, N));
          X := X + N;
        End;
        Continue;
      End;
      X := 0; K := 0;
      { ligne source en tampon (recouvrements) }
      While X < W Do
      Begin
        N := MinL(16, W - X);
        If PlaneOk(Sp) Then S := GetBits(Sp, Sbpr, Sx + X, Ys, N)
        Else If Sp = -1 Then S := (1 Shl N) - 1
        Else S := 0;
        RowTmp[K] := S;
        Inc(K);
        X := X + N;
      End;
      X := 0; K := 0;
      While X < W Do
      Begin
        N := MinL(16, W - X);
        S := RowTmp[K] Shl (16 - N);
        D := GetBits(Dp, Dbpr, Dx + X, Yd, N) Shl (16 - N);
        If MaskPl <> 0 Then A := GetBits(MaskPl, MaskBpr, Sx + X, Ys, N) Shl (16 - N)
        Else A := $FFFF;
        If (Mt = $C0) And (MaskPl = 0) Then D := S
        Else If Mt = $C0 Then D := (S And A) Or (D And Not A)
        Else D := Minterm(A, S, D, Mt);
        PutBits(Dp, Dbpr, Dx + X, Yd, N, D Shr (16 - N));
        Inc(K);
        X := X + N;
      End;
    End;
  End;
End;

{ copie vers un RastPort (coupe et decalage de la couche) }
Procedure BltToRp(SBm, Sx, Sy, Rp, Dx, Dy, W, H, Mt, MaskPl : LongInt);
Var D : LongInt;
Begin
  RpSet(Rp);
  If Not GOk Then Exit;
  Dx := Dx + GOx; Dy := Dy + GOy;
  If Dx < GCx1 Then Begin D := GCx1 - Dx; Sx := Sx + D; W := W - D; Dx := GCx1; End;
  If Dy < GCy1 Then Begin D := GCy1 - Dy; Sy := Sy + D; H := H - D; Dy := GCy1; End;
  If Dx + W - 1 > GCx2 Then W := GCx2 - Dx + 1;
  If Dy + H - 1 > GCy2 Then H := GCy2 - Dy + 1;
  If (W <= 0) Or (H <= 0) Then Exit;
  BitBlt(SBm, Sx, Sy, GBm, Dx, Dy, W, H, Mt, SRB(Rp + 24), MaskPl, SRW(SBm));
  GTouch(Dx, Dy, Dx + W - 1, Dy + H - 1);
  GDone;
End;

{ ScrollRaster : deplace le contenu de (-Dx, -Dy) et efface le reste }
Procedure GScroll(Dx, Dy, X1, Y1, X2, Y2 : LongInt);
Var W, H : LongInt;
Begin
  X1 := X1 + GOx; X2 := X2 + GOx; Y1 := Y1 + GOy; Y2 := Y2 + GOy;
  X1 := MaxL(X1, GCx1); Y1 := MaxL(Y1, GCy1); X2 := MinL(X2, GCx2); Y2 := MinL(Y2, GCy2);
  W := X2 - X1 + 1; H := Y2 - Y1 + 1;
  If (W <= 0) Or (H <= 0) Then Exit;
  If (Abs(Dx) >= W) Or (Abs(Dy) >= H) Then
  Begin
    GRect(X1 - GOx, Y1 - GOy, X2 - GOx, Y2 - GOy, GBg);
    Exit;
  End;
  If Dy >= 0 Then
    BitBlt(GBm, X1 + MaxL(Dx, 0), Y1 + Dy, GBm, X1 + MaxL(-Dx, 0), Y1, W - Abs(Dx), H - Dy, $C0, GMask, 0, 0)
  Else
    BitBlt(GBm, X1 + MaxL(Dx, 0), Y1, GBm, X1 + MaxL(-Dx, 0), Y1 - Dy, W - Abs(Dx), H + Dy, $C0, GMask, 0, 0);
  GTouch(X1, Y1, X2, Y2);
  SWB(GRp + 28, SRB(GRp + 28) And Not COMPLEMENT);
  GMode := GMode And Not COMPLEMENT;
  If Dy > 0 Then GRect(X1 - GOx, Y2 - Dy + 1 - GOy, X2 - GOx, Y2 - GOy, GBg);
  If Dy < 0 Then GRect(X1 - GOx, Y1 - GOy, X2 - GOx, Y1 - Dy - 1 - GOy, GBg);
  If Dx > 0 Then GRect(X2 - Dx + 1 - GOx, Y1 - GOy, X2 - GOx, Y2 - GOy, GBg);
  If Dx < 0 Then GRect(X1 - GOx, Y1 - GOy, X1 - Dx - 1 - GOx, Y2 - GOy, GBg);
End;

{ ---------------------------------------------------------- surfaces }

Var
  AreaX, AreaY : Array[0..1023] Of LongInt;
  AreaN : LongInt;
  AreaInfoA : LongInt;
  AreaStart : LongInt;
  Xs : Array[0..1023] Of LongInt;

Procedure PolyFill(N : LongInt);
Var Y, I, J, K, Ymin, Ymax, X1, Y1, X2, Y2, Nx, T : LongInt;
Begin
  If N < 3 Then Exit;
  Ymin := 99999; Ymax := -99999;
  For I := 0 To N - 1 Do
  Begin
    If AreaY[I] < Ymin Then Ymin := AreaY[I];
    If AreaY[I] > Ymax Then Ymax := AreaY[I];
  End;
  For Y := Ymin To Ymax Do
  Begin
    Nx := 0;
    For I := 0 To N - 1 Do
    Begin
      J := (I + 1) Mod N;
      X1 := AreaX[I]; Y1 := AreaY[I]; X2 := AreaX[J]; Y2 := AreaY[J];
      If Y1 = Y2 Then Continue;
      If Y1 > Y2 Then Begin T := X1; X1 := X2; X2 := T; T := Y1; Y1 := Y2; Y2 := T; End;
      If (Y >= Y1) And (Y < Y2) And (Nx < 1024) Then
      Begin
        Xs[Nx] := X1 + ((Y - Y1) * (X2 - X1)) Div (Y2 - Y1);
        Inc(Nx);
      End;
    End;
    For I := 1 To Nx - 1 Do
    Begin
      T := Xs[I]; K := I - 1;
      While (K >= 0) And (Xs[K] > T) Do Begin Xs[K + 1] := Xs[K]; Dec(K); End;
      Xs[K + 1] := T;
    End;
    I := 0;
    While I + 1 < Nx Do
    Begin
      HSpan(Xs[I] + GOx, Xs[I + 1] + GOx, Y + GOy, GFg);
      I := I + 2;
    End;
  End;
  If (SRW(GRp + 32) And 8) <> 0 Then
  Begin
    T := GFg;
    GFg := GOl;
    For I := 0 To N - 1 Do GLine(AreaX[I], AreaY[I], AreaX[(I + 1) Mod N], AreaY[(I + 1) Mod N]);
    GFg := T;
  End;
End;

Procedure EllipsePts(Cx, Cy, A, B : LongInt);
Var I, N : LongInt; T : Real;
Begin
  N := 64;
  If N > 1024 - AreaN Then N := 1024 - AreaN;
  For I := 0 To N - 1 Do
  Begin
    T := I * 2 * Pi / N;
    AreaX[AreaN] := Cx + Round(A * Cos(T));
    AreaY[AreaN] := Cy + Round(B * Sin(T));
    Inc(AreaN);
  End;
End;

{ remplissage par diffusion : Mode 1 (meme couleur), 0 (jusqu'au contour) }
Procedure GFlood(X, Y, Mode : LongInt);
Var Sx, Sy : Array[0..4095] Of LongInt;
    N, C0, L, Rr, Cx, Cy, I, Cnt : LongInt;

  Function Inside(Px, Py : LongInt) : Boolean;
  Var C : LongInt;
  Begin
    Inside := False;
    If (Px < GCx1) Or (Px > GCx2) Or (Py < GCy1) Or (Py > GCy2) Then Exit;
    C := GetPix(Px, Py);
    If Mode = 1 Then Inside := (C = C0) And (C <> GFg)
    Else Inside := (C <> GOl) And (C <> GFg);
  End;

Begin
  X := X + GOx; Y := Y + GOy;
  If (X < GCx1) Or (X > GCx2) Or (Y < GCy1) Or (Y > GCy2) Then Exit;
  C0 := GetPix(X, Y);
  N := 0; Cnt := 0;
  Sx[0] := X; Sy[0] := Y; N := 1;
  While (N > 0) And (Cnt < 200000) Do
  Begin
    Dec(N);
    Cx := Sx[N]; Cy := Sy[N];
    If Not Inside(Cx, Cy) Then Continue;
    L := Cx; Rr := Cx;
    While Inside(L - 1, Cy) Do Dec(L);
    While Inside(Rr + 1, Cy) Do Inc(Rr);
    HSpan(L, Rr, Cy, GFg);
    Inc(Cnt);
    For I := L To Rr Do
    Begin
      If (N < 4094) And Inside(I, Cy - 1) And ((I = L) Or Not Inside(I - 1, Cy - 1)) Then
      Begin Sx[N] := I; Sy[N] := Cy - 1; Inc(N); End;
      If (N < 4094) And Inside(I, Cy + 1) And ((I = L) Or Not Inside(I - 1, Cy + 1)) Then
      Begin Sx[N] := I; Sy[N] := Cy + 1; Inc(N); End;
    End;
  End;
End;

{ ---------------------------------------------------------- polices }

Const
  { Latin-1 160..255 -> glyphe de la police (jeu de l'Atari ST), 0 : a voir }
  LatMap : Array[160..255] Of Byte = (
    32, 173, 155, 156, 32, 157, 124, 221, 185, 189, 166, 174, 170, 45, 190, 45,
    248, 241, 253, 51, 186, 230, 188, 250, 44, 49, 167, 175, 172, 171, 51, 168,
    182, 65, 65, 183, 142, 143, 146, 128, 69, 144, 69, 69, 73, 73, 73, 73,
    68, 165, 79, 79, 79, 184, 153, 120, 178, 85, 85, 85, 154, 89, 80, 158,
    133, 160, 131, 176, 132, 134, 145, 135, 138, 130, 136, 137, 141, 161, 140, 139,
    100, 164, 149, 162, 147, 177, 148, 246, 179, 151, 163, 150, 129, 121, 112, 152);
  { CP850 128..255 (chaines du programme) -> Latin-1 }
  Cp850Lat : Array[128..255] Of Byte = (
    $C7, $FC, $E9, $E2, $E4, $E0, $E5, $E7, $EA, $EB, $E8, $EF, $EE, $EC, $C4, $C5,
    $C9, $E6, $C6, $F4, $F6, $F2, $FB, $F9, $FF, $D6, $DC, $F8, $A3, $D8, $D7, $66,
    $E1, $ED, $F3, $FA, $F1, $D1, $AA, $BA, $BF, $AE, $AC, $BD, $BC, $A1, $AB, $BB,
    $2D, $2D, $2D, $7C, $7C, $C1, $C2, $C0, $A9, $7C, $7C, $2B, $2B, $A2, $A5, $2B,
    $2B, $2D, $2D, $2B, $2D, $2B, $E3, $C3, $2B, $2B, $2D, $2D, $7C, $3D, $2B, $A4,
    $F0, $D0, $CA, $CB, $C8, $69, $CD, $CE, $CF, $2B, $2B, $23, $5F, $A6, $CC, $23,
    $D3, $DF, $D4, $D2, $F5, $D5, $B5, $FE, $DE, $DA, $DB, $D9, $FD, $DD, $AF, $B4,
    $AD, $B1, $3D, $BE, $B6, $A7, $F7, $B8, $B0, $A8, $B7, $B9, $B3, $B2, $23, $20);

{ chaine du programme (CP850) -> Latin-1 de l'Amiga }
Function L1(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If Ord(S[I]) >= 128 Then S[I] := Chr(Cp850Lat[Ord(S[I])]);
  L1 := S;
End;

Procedure FontsInit;
Var C, R, G : LongInt;
Begin
  For C := 0 To 255 Do
  Begin
    If (C >= 32) And (C < 127) Then G := C
    Else If C >= 160 Then G := LatMap[C]
    Else G := 32;
    For R := 0 To 7 Do Glyph8[C, R] := Fnt8Dat[G * 8 + R];
    For R := 0 To 15 Do Glyph16[C, R] := Fnt16Dat[G * 16 + R];
  End;
End;

{ structure TextFont dans la memoire de l'Amiga (police fixe de 8 points) }
Function MakeFont(Name : String; H : LongInt) : LongInt;
Var F, Cd, Cl, C, R, B : LongInt;
Begin
  F := AllocMemX(52 + 40, MEMF_PUBLIC Or MEMF_CLEAR Or MEMF_CHIP);
  SWB(F + 8, 12);                          { NT_FONT }
  SWL(F + 10, NewStr(Name));
  SWW(F + 18, 52);
  SWW(F + 20, H);
  SWB(F + 23, $42);                        { FPF_ROMFONT | FPF_DESIGNED }
  SWW(F + 24, 8);
  If H = 16 Then SWW(F + 26, 12) Else SWW(F + 26, 6);
  SWW(F + 28, 1);
  SWB(F + 32, 32); SWB(F + 33, 255);
  Cd := AllocMemX(224 * H, MEMF_PUBLIC Or MEMF_CHIP);
  Cl := AllocMemX(225 * 4, MEMF_PUBLIC);
  For C := 32 To 255 Do
  Begin
    For R := 0 To H - 1 Do
    Begin
      If H = 16 Then B := Glyph16[C, R] Else B := Glyph8[C, R];
      SWB(Cd + R * 224 + (C - 32), B);
    End;
    SWL(Cl + (C - 32) * 4, ((C - 32) * 8) Shl 16 Or 8);
  End;
  SWL(Cl + 224 * 4, (223 * 8) Shl 16 Or 8);
  SWL(F + 34, Cd); SWW(F + 38, 224); SWL(F + 40, Cl);
  MakeFont := F;
End;

{ OpenFont : topaz 8 ou la police de 16 lignes }
Function OpenFontX(Ta : LongInt) : LongInt;
Begin
  If (Ta <> 0) And (SRW(Ta + 4) >= 12) Then OpenFontX := Plaque16 Else OpenFontX := Topaz8;
End;

Procedure SetFontRp(Rp, F : LongInt);
Begin
  If F = 0 Then F := Topaz8;
  SWL(Rp + 52, F);
  SWW(Rp + 58, SRW(F + 20));
  SWW(Rp + 60, SRW(F + 24));
  SWW(Rp + 62, SRW(F + 26));
  SWW(Rp + 64, SRW(F + 24));
End;

Procedure InitRpX(Rp : LongInt);
Begin
  SFill(Rp, 100, 0);
  SWB(Rp + 24, $FF);
  SWB(Rp + 25, 1); SWB(Rp + 26, 0); SWB(Rp + 27, 1);
  SWB(Rp + 28, JAM2);
  SWW(Rp + 34, $FFFF);
  SWW(Rp + 32, 1);                        { FRST_DOT }
  SetFontRp(Rp, Topaz8);
End;

{ ---------------------------------------------------------- vues et Copper }

Var
  CopBuf : Array[0..4095] Of LongInt;
  CopN : LongInt;

Procedure CMoveH(Rg, V : LongInt);
Begin
  If CopN < 4090 Then
  Begin
    CopBuf[CopN] := ((Rg And $1FE) Shl 16) Or (V And $FFFF);
    Inc(CopN);
  End;
End;

Procedure CWaitH(V, H : LongInt);
Begin
  If CopN < 4090 Then
  Begin
    CopBuf[CopN] := (((V And $FF) Shl 8) Or (H And $FE) Or 1) Shl 16 Or $FFFE;
    Inc(CopN);
  End;
End;

{ ecrit la liste construite dans une liste cprlist (allouee au besoin) }
Function CopStore(Old : LongInt) : LongInt;
Var L, A, K : LongInt;
Begin
  L := Old;
  If (L = 0) Or (SRW(L + 8) < CopN + 2) Then
  Begin
    L := AllocMemX(12, MEMF_PUBLIC Or MEMF_CLEAR);
    A := AllocMemX((CopN + 64) * 4, MEMF_CHIP Or MEMF_PUBLIC);
    SWL(L + 4, A);
    SWW(L + 8, CopN + 64);
  End;
  A := SRL(L + 4);
  For K := 0 To CopN - 1 Do SWL(A + K * 4, CopBuf[K]);
  SWL(A + CopN * 4, -2);
  CopStore := L;
End;

{ mode de balayage d'un ViewPort (BeamWant, ou productivite) }
Var
  VpProd : Array[0..31] Of LongInt;     { ViewPorts affiches en 640 x 480 }
  VpProdN : LongInt;

Function VpIsProd(Vp : LongInt) : Boolean;
Var I : LongInt;
Begin
  VpIsProd := False;
  For I := 0 To VpProdN - 1 Do
    If VpProd[I] = Vp Then VpIsProd := True;
End;

Procedure VpSetProd(Vp : LongInt; On : Boolean);
Var I : LongInt;
Begin
  For I := 0 To VpProdN - 1 Do
    If VpProd[I] = Vp Then
    Begin
      If Not On Then
      Begin
        VpProd[I] := VpProd[VpProdN - 1];
        Dec(VpProdN);
      End;
      Exit;
    End;
  If On And (VpProdN < 32) Then
  Begin
    VpProd[VpProdN] := Vp;
    Inc(VpProdN);
  End;
End;

{ Copper d'un ViewPort ; Field : 0 trame longue, 1 courte }
Procedure CopVp(V, Vp, Field : LongInt);
Var Ri, Bm, Bpr, Dep, Md, W, H, Lace, Hires, Prod, Y0, Hs, Ds, De, Words, I, A, Cm, Ct, N, Mod1, Ox, Oy, Ve, Rx, Ry : LongInt;
Begin
  Ri := SRL(Vp + 36);
  If Ri = 0 Then Exit;
  Bm := SRL(Ri + 4);
  If Bm = 0 Then Exit;
  Bpr := SRW(Bm); Dep := SRB(Bm + 5);
  Md := SRW(Vp + 32);
  W := SRWs(Vp + 24); H := SRWs(Vp + 26);
  Lace := Ord((Md And 4) <> 0);
  Hires := Ord((Md And $8000) <> 0);
  Prod := Ord(VpIsProd(Vp));
  If Prod <> 0 Then Begin Hires := 1; Lace := 0; End;
  If (Hires <> 0) And (Dep > 4) Then Dep := 4;
  If Dep > 6 Then Dep := 6;
  Rx := SRWs(Ri + 8); Ry := SRWs(Ri + 10);
  Ox := SRWs(Vp + 28); Oy := SRWs(Vp + 30);
  If Prod <> 0 Then Y0 := 44 + Oy
  Else Y0 := $2C + Oy;
  If Lace <> 0 Then H := H Div 2;
  If Y0 < 20 Then Y0 := 20;
  { fenetre horizontale centree }
  If Hires <> 0 Then Words := (W + 15) Div 16 Else Words := (W + 15) Div 16;
  If Hires <> 0 Then Hs := $81 + (Ox Div 2) - ((W - 640) Div 4) Else Hs := $81 + Ox - (W - 320) Div 2;
  If Hires <> 0 Then Hs := $81 + Ox Div 2 - (W - 640) Div 4;
  If Hs < $3D Then Hs := $3D;
  If Hires <> 0 Then
  Begin
    Ds := ((Hs - 9) Div 2) And $FC;
    If Ds < $18 Then Ds := $18;
    De := Ds + ((Words + 1) Div 2 - 1) * 8;
  End
  Else
  Begin
    Ds := ((Hs - 17) Div 2) And $F8;
    If Ds < $18 Then Ds := $18;
    De := Ds + (Words - 1) * 8;
  End;
  If De > $D8 Then De := $D8;
  If Hires <> 0 Then Hs := Ds * 2 + 9 Else Hs := Ds * 2 + 17;
  CWaitH(MaxL(0, Y0 - 2) And $FF, 0);
  If Y0 - 2 > 255 Then CWaitH(255, $E0);
  CMoveH($100, $0200);
  CMoveH($08E, ((Y0 And $FF) Shl 8) Or (Hs And $FF));
  Ve := Y0 + H;
  If Hires <> 0 Then A := Hs + W Div 2 Else A := Hs + W;
  If A > $1C1 + 32 Then A := $1C1 + 32;
  CMoveH($090, ((Ve And $FF) Shl 8) Or (A And $FF));
  CMoveH($1E4, ((Y0 Shr 8) And 7) Or (((Ve Shr 8) And 7) Shl 8) Or ((A And $100) Shl 5) Or $20 * 0);
  CMoveH($092, Ds); CMoveH($094, De);
  If Hires <> 0 Then N := ((De - Ds) Div 8 + 1) * 2 Else N := (De - Ds) Div 8 + 1;
  Mod1 := Bpr - N * 2;
  If Lace <> 0 Then Mod1 := Mod1 + Bpr;
  CMoveH($108, Mod1); CMoveH($10A, Mod1);
  CMoveH($102, 0); CMoveH($104, $24 + SRB(Vp + 34) * 0);
  For I := 0 To Dep - 1 Do
  Begin
    A := SRL(Bm + 8 + I * 4);
    If A = -1 Then A := 0;
    A := A + (Ry + Field * Lace) * Bpr + (Rx Div 16) * 2;
    CMoveH($0E0 + I * 4, (A Shr 16) And $FFFF);
    CMoveH($0E2 + I * 4, A And $FFFF);
  End;
  { couleurs }
  Cm := SRL(Vp + 4);
  If Cm <> 0 Then
  Begin
    Ct := SRL(Cm + 4);
    N := MinL(32, SRW(Cm + 2));
    For I := 0 To N - 1 Do CMoveH($180 + I * 2, SRW(Ct + I * 2));
  End;
  A := ((Dep And 7) Shl 12) Or $200 Or (Hires Shl 15) Or (Lace Shl 2);
  If Prod <> 0 Then A := A And Not 4;
  If (Md And $800) <> 0 Then A := A Or $800;
  If (Md And $400) <> 0 Then A := A Or $400;
  CMoveH($100, A);
  { fin de l'image du ViewPort }
  If Ve > 255 Then
  Begin
    CWaitH(255, $E0);
    CWaitH(Ve And $FF, 0);
  End
  Else CWaitH(Ve, 0);
  CMoveH($100, $0200);
  If (Md And $8000) = 0 Then ;
  If Rx = 0 Then ;
End;

{ construit les listes du Copper d'une vue (MrgCop) }
Procedure MrgCopX(V : LongInt);
Var Vp, F, L : LongInt; Lace : Boolean;
Begin
  If V = 0 Then Exit;
  Lace := (SRW(V + 16) And 4) <> 0;
  For F := 0 To 1 Do
  Begin
    If (F = 1) And Not Lace Then Break;
    CopN := 0;
    For L := 0 To 7 Do
    Begin
      If SprData[L] <> 0 Then Vp := SprData[L] Else Vp := SprBlank;
      CMoveH($120 + L * 4, (Vp Shr 16) And $FFFF);
      CMoveH($122 + L * 4, Vp And $FFFF);
    End;
    Vp := SRL(V);
    While Vp <> 0 Do
    Begin
      If (SRW(Vp + 32) And $2000) = 0 Then CopVp(V, Vp, F);
      Vp := SRL(Vp);
    End;
    If F = 0 Then
    Begin
      L := CopStore(SRL(V + 4));
      SWL(V + 4, L);
    End
    Else
    Begin
      L := CopStore(SRL(V + 8));
      SWL(V + 8, L);
    End;
  End;
End;

{ la vue devient celle de l'ecran ; copinit saute a sa liste }
Procedure LoadViewX(V : LongInt);
Var L, Prod : LongInt; Vp : LongInt;
Begin
  SWL(GfxBase + 34, V);
  If V = 0 Then
  Begin
    { pas de vue : ecran vide }
    L := CopInit + 32;
    SWL(CopInit + 4, $00840000 Or ((L Shr 16) And $FFFF));
    SWL(CopInit + 8, $00860000 Or (L And $FFFF));
    Exit;
  End;
  Prod := 0;
  Vp := SRL(V);
  While Vp <> 0 Do
  Begin
    If VpIsProd(Vp) And ((SRW(Vp + 32) And $2000) = 0) Then Prod := 1;
    Vp := SRL(Vp);
  End;
  If SRL(V + 4) = 0 Then MrgCopX(V);
  L := SRL(SRL(V + 4) + 4);
  SWL(GfxBase + 50, SRL(V + 4));
  SWL(GfxBase + 54, SRL(V + 8));
  SWL(CopInit + 4, $00840000 Or ((L Shr 16) And $FFFF));
  SWL(CopInit + 8, $00860000 Or (L And $FFFF));
  If Prod <> 0 Then ViewBeam := 2 Else ViewBeam := BeamWant;
  Case ViewBeam Of
    2 : CustWW($1DC, $80);
    1 : CustWW($1DC, $20);
  Else
    CustWW($1DC, 0);
  End;
  Cop1Lc := CopInit;
  ForceFull := True;
End;

{ debut de trame : liste longue ou courte de la vue entrelacee }
Procedure GfxFrame;
Var V, L : LongInt;
Begin
  SWL(GfxBase + 584, SRL(GfxBase + 584) + 1);
  V := SRL(GfxBase + 34);
  If (V = 0) Or (SRL(V + 8) = 0) Or ((SRW(V + 16) And 4) = 0) Then Exit;
  If Lof = 0 Then L := SRL(SRL(V + 4) + 4) Else L := SRL(SRL(V + 8) + 4);
  If Lof = 0 Then L := SRL(SRL(V + 8) + 4) Else L := SRL(SRL(V + 4) + 4);
  SWL(CopInit + 4, $00840000 Or ((L Shr 16) And $FFFF));
  SWL(CopInit + 8, $00860000 Or (L And $FFFF));
End;

Function GetColorMapX(N : LongInt) : LongInt;
Var Cm : LongInt;
Begin
  If N < 2 Then N := 2;
  Cm := AllocMemX(52, MEMF_PUBLIC Or MEMF_CLEAR);
  SWB(Cm + 1, 1);
  SWW(Cm + 2, N);
  SWL(Cm + 4, AllocMemX(N * 2 + 2, MEMF_PUBLIC Or MEMF_CLEAR));
  SWL(Cm + 12, AllocMemX(N * 2 + 2, MEMF_PUBLIC Or MEMF_CLEAR));
  GetColorMapX := Cm;
End;

{ ViewPort affiche ? }
Function VpShown(Vp : LongInt) : Boolean;
Var V, X : LongInt;
Begin
  VpShown := False;
  V := SRL(GfxBase + 34);
  If V = 0 Then Exit;
  X := SRL(V);
  While X <> 0 Do
  Begin
    If X = Vp Then VpShown := True;
    X := SRL(X);
  End;
End;

Procedure VpColorsChanged(Vp : LongInt);
Var V : LongInt;
Begin
  If Not VpShown(Vp) Then Exit;
  V := SRL(GfxBase + 34);
  MrgCopX(V);
  LoadViewX(V);
End;

Procedure SetRGB4X(Vp, N, C : LongInt);
Var Cm : LongInt;
Begin
  Cm := SRL(Vp + 4);
  If (Cm = 0) Or (N < 0) Or (N >= SRW(Cm + 2)) Then Exit;
  SWW(SRL(Cm + 4) + N * 2, C And $FFF);
End;

{ ---------------------------------------------------------- graphics : appels }

Function AllocBitMapX(W, H, D, Fl : LongInt) : LongInt;
Var B, Bpr, I, P : LongInt;
Begin
  AllocBitMapX := 0;
  If D > 8 Then D := 8;
  Bpr := ((W + 15) Div 16) * 2;
  B := AllocMemX(40, MEMF_PUBLIC Or MEMF_CLEAR);
  If B = 0 Then Exit;
  SWW(B, Bpr); SWW(B + 2, H); SWB(B + 4, 0); SWB(B + 5, D);
  For I := 0 To D - 1 Do
  Begin
    P := AllocMemX(Bpr * H, MEMF_CHIP Or MEMF_PUBLIC Or MEMF_CLEAR);
    If P = 0 Then
    Begin
      AllocBitMapX := 0;
      Exit;
    End;
    SWL(B + 8 + I * 4, P);
  End;
  AllocBitMapX := B;
End;

Procedure FreeBitMapX(B : LongInt);
Var I, Sz : LongInt;
Begin
  If B = 0 Then Exit;
  Sz := SRW(B) * SRW(B + 2);
  For I := 0 To SRB(B + 5) - 1 Do
    If PlaneOk(SRL(B + 8 + I * 4)) Then FreeMemX(SRL(B + 8 + I * 4), Sz);
  FreeMemX(B, 40);
End;

Procedure WaitFrameX;
Var T, F : LongInt;
Begin
  T := CurT;
  If T < 0 Then
  Begin
    F := FrameCount;
    While (FrameCount = F) And Not AbortAll Do SpinLine;
    Exit;
  End;
  If (Pend[T].Op = 6) And Pend[T].Done Then
  Begin
    Pend[T].Op := 0;
    Exit;
  End;
  Pend[T].Op := 6; Pend[T].Done := False;
  If Not BlockRetry(TK_BLOCK, 0) Then Exit;
  F := FrameCount;
  While (FrameCount = F) And Not AbortAll Do SpinLine;
  Pend[T].Op := 0;
End;

Procedure GfxFn(K : LongInt);
Var A, B, C, D, I, X, Y, N : LongInt; S : String;
Begin
  Case K Of
    1 : R[0] := GfxBase;
    2..4 : R[0] := 0;
    5 : Begin                                                       { BltBitMap }
          BitBlt(R[8], R[0], R[1], R[9], R[2], R[3], R[4], R[5], R[6], R[7], 0, 0);
          R[0] := MinL(SRB(R[8] + 5), SRB(R[9] + 5));
        End;
    6 : Begin                                                       { BltTemplate }
          RpSet(R[9]);
          If GOk Then
          Begin
            For Y := 0 To R[5] - 1 Do
              For X := 0 To R[4] - 1 Do
              Begin
                A := R[8] + Y * R[1] + ((R[0] + X) Shr 3);
                If ((SRB(A) Shr (7 - ((R[0] + X) And 7))) And 1) <> 0 Then GPlot(R[2] + X, R[3] + Y, GFg)
                Else If (GMode And 7) = JAM2 Then GPlot(R[2] + X, R[3] + Y, GBg);
              End;
            GDone;
          End;
        End;
    7 : Begin                                                       { ClearEOL }
          RpSet(R[9]);
          If GOk Then
          Begin
            Y := SRWs(R[9] + 38) - SRW(R[9] + 62);
            GMode := GMode And Not COMPLEMENT;
            GRect(SRWs(R[9] + 36), Y, GCx2 - GOx, Y + SRW(R[9] + 58) - 1, GBg);
            GDone;
          End;
        End;
    8 : Begin                                                       { ClearScreen }
          RpSet(R[9]);
          If GOk Then
          Begin
            Y := SRWs(R[9] + 38) - SRW(R[9] + 62);
            GMode := GMode And Not COMPLEMENT;
            GRect(SRWs(R[9] + 36), Y, GCx2 - GOx, Y + SRW(R[9] + 58) - 1, GBg);
            GRect(GCx1 - GOx, Y + SRW(R[9] + 58), GCx2 - GOx, GCy2 - GOy, GBg);
            GDone;
          End;
        End;
    9 : R[0] := R[0] * 8;                                           { TextLength }
    10 : Begin                                                      { Text }
           RpSet(R[9]);
           If GOk Then
           Begin
             A := R[8]; N := R[0];
             While N > 0 Do
             Begin
               C := MinL(N, 200);
               GText(SGetN(A, C));
               A := A + C; N := N - C;
             End;
             GDone;
           End;
           R[0] := 0;
         End;
    11 : SetFontRp(R[9], R[8]);                                     { SetFont }
    12 : R[0] := OpenFontX(R[8]);                                   { OpenFont }
    13 : ;
    14 : R[0] := $07;                                               { AskSoftStyle }
    15 : Begin                                                      { SetSoftStyle }
           A := (SRB(R[9] + 56) And Not R[1]) Or (R[0] And R[1]);
           SWB(R[9] + 56, A And 7);
           R[0] := A And 7;
         End;
    16..29 : R[0] := 0;                                             { GELs : non geres }
    30, 31 : Begin                                                  { DrawEllipse, AreaEllipse }
           If K = 30 Then
           Begin
             RpSet(R[9]);
             If GOk Then
             Begin
               AreaN := 0;
               EllipsePts(R[0], R[1], R[2], R[3]);
               For I := 0 To AreaN - 1 Do GLine(AreaX[I], AreaY[I], AreaX[(I + 1) Mod AreaN], AreaY[(I + 1) Mod AreaN]);
               AreaN := 0;
               GDone;
             End;
           End
           Else
           Begin
             If AreaN > 0 Then
             Begin
               RpSet(R[9]);
               If GOk Then PolyFill(AreaN);
               GDone;
             End;
             AreaN := 0;
             EllipsePts(R[0], R[1], R[2], R[3]);
             RpSet(R[9]);
             If GOk Then PolyFill(AreaN);
             GDone;
             AreaN := 0;
           End;
           R[0] := 0;
         End;
    32 : Begin                                                      { LoadRGB4 }
           For I := 0 To R[0] - 1 Do SetRGB4X(R[8], I, SRW(R[9] + I * 2));
           VpColorsChanged(R[8]);
         End;
    33 : InitRpX(R[9]);                                             { InitRastPort }
    34 : Begin SFill(R[8], 40, 0); End;                             { InitVPort }
    35 : MrgCopX(R[9]);                                             { MrgCop }
    36 : R[0] := 0;                                                 { MakeVPort }
    37 : LoadViewX(R[9]);                                           { LoadView }
    38 : ;                                                           { WaitBlit }
    39 : Begin                                                      { SetRast }
           RpSet(R[9]);
           If GOk Then
           Begin
             GMode := JAM2; GMask := $FF;
             GRect(GCx1 - GOx, GCy1 - GOy, GCx2 - GOx, GCy2 - GOy, R[0]);
             GDone;
           End;
         End;
    40 : Begin SWW(R[9] + 36, R[0]); SWW(R[9] + 38, R[1]); End;     { Move }
    41 : Begin                                                      { Draw }
           RpSet(R[9]);
           If GOk Then
           Begin
             GLine(SRWs(R[9] + 36), SRWs(R[9] + 38), Sx16(R[0]), Sx16(R[1]));
             GDone;
           End;
           SWW(R[9] + 36, R[0]); SWW(R[9] + 38, R[1]);
         End;
    42 : Begin                                                      { AreaMove }
           If AreaN > 0 Then
           Begin
             RpSet(R[9]);
             If GOk Then PolyFill(AreaN);
             GDone;
           End;
           AreaN := 0;
           AreaX[0] := Sx16(R[0]); AreaY[0] := Sx16(R[1]); AreaN := 1;
           R[0] := 0;
         End;
    43 : Begin                                                      { AreaDraw }
           If AreaN < 1023 Then
           Begin
             AreaX[AreaN] := Sx16(R[0]); AreaY[AreaN] := Sx16(R[1]);
             Inc(AreaN);
           End;
           R[0] := 0;
         End;
    44 : Begin                                                      { AreaEnd }
           RpSet(R[9]);
           If GOk Then PolyFill(AreaN);
           GDone;
           AreaN := 0;
           R[0] := 0;
         End;
    45, 67 : WaitFrameX;                                            { WaitTOF, WaitBOVP }
    46, 49 : Begin                                                  { QBlit, QBSBlit }
           A := R[9];
           For I := 1 To 2000 Do
           Begin
             R[0] := 0;
             If CallCpu(SRL(A + 4)) = 0 Then Break;
           End;
           If (SRB(A + 8) And $40) <> 0 Then CallCpu(SRL(A + 14));
         End;
    47 : Begin                                                      { InitArea }
           SFill(R[8], 24, 0);
           SWL(R[8], R[9]); SWL(R[8] + 4, R[9]);
           SWW(R[8] + 18, R[0]);
           AreaN := 0;
         End;
    48 : Begin                                                      { SetRGB4 }
           SetRGB4X(R[8], R[0], ((R[1] And 15) Shl 8) Or ((R[2] And 15) Shl 4) Or (R[3] And 15));
           VpColorsChanged(R[8]);
         End;
    50 : SFill(R[9], R[0], 0);                                      { BltClear }
    51 : Begin                                                      { RectFill }
           RpSet(R[9]);
           If GOk Then
           Begin
             GRect(Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), GFg);
             GDone;
           End;
         End;
    52 : Begin                                                      { BltPattern }
           RpSet(R[9]);
           If GOk Then
           Begin
             If R[8] = 0 Then GRect(Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), GFg)
             Else
               For Y := Sx16(R[1]) To Sx16(R[3]) Do
                 For X := Sx16(R[0]) To Sx16(R[2]) Do
                 Begin
                   A := R[8] + (Y - Sx16(R[1])) * R[4] + ((X - Sx16(R[0])) Shr 3);
                   If ((SRB(A) Shr (7 - ((X - Sx16(R[0])) And 7))) And 1) <> 0 Then GPlot(X, Y, GFg);
                 End;
             GDone;
           End;
         End;
    53 : Begin                                                      { ReadPixel }
           RpSet(R[9]);
           R[0] := -1;
           If GOk Then
           Begin
             X := Sx16(R[0]) + GOx; Y := Sx16(R[1]) + GOy;
             If (X >= GCx1) And (X <= GCx2) And (Y >= GCy1) And (Y <= GCy2) Then R[0] := GetPix(X, Y);
           End;
         End;
    54 : Begin                                                      { WritePixel }
           RpSet(R[9]);
           If GOk Then
           Begin
             GPlot(Sx16(R[0]), Sx16(R[1]), GFg);
             GDone;
           End;
           R[0] := 0;
         End;
    55 : Begin                                                      { Flood }
           RpSet(R[9]);
           If GOk Then
           Begin
             GFlood(Sx16(R[0]), Sx16(R[1]), R[2]);
             GDone;
           End;
           R[0] := -1;
         End;
    56 : Begin                                                      { PolyDraw }
           RpSet(R[9]);
           If GOk Then
           Begin
             X := SRWs(R[9] + 36); Y := SRWs(R[9] + 38);
             For I := 0 To R[0] - 1 Do
             Begin
               A := SRWs(R[8] + I * 4); B := SRWs(R[8] + I * 4 + 2);
               GLine(X, Y, A, B);
               X := A; Y := B;
             End;
             SWW(R[9] + 36, X); SWW(R[9] + 38, Y);
             GDone;
           End;
         End;
    57 : SWB(R[9] + 25, R[0]);                                      { SetAPen }
    58 : SWB(R[9] + 26, R[0]);                                      { SetBPen }
    59 : SWB(R[9] + 28, R[0]);                                      { SetDrMd }
    60 : SFill(R[9], 18, 0);                                        { InitView }
    61 : R[0] := 0;
    62, 63 : R[0] := 0;                                             { CMove, CWait (UCopList) }
    64 : R[0] := LineNo;                                            { VBeamPos }
    65 : Begin                                                      { InitBitMap }
           SFill(R[8], 40, 0);
           SWW(R[8], ((R[1] + 15) Div 16) * 2);
           SWW(R[8] + 2, R[2]);
           SWB(R[8] + 5, R[0]);
         End;
    66, 167 : Begin                                                 { ScrollRaster(BF) }
           RpSet(R[9]);
           If GOk Then
           Begin
             GScroll(Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), Sx16(R[4]), Sx16(R[5]));
             GDone;
           End;
         End;
    68 : Begin                                                      { GetSprite }
           N := Sx16(R[0]);
           R[0] := -1;
           If N < 0 Then
           Begin
             For I := 2 To 7 Do If Not SprOwned[I] Then Begin N := I; Break; End;
           End;
           If (N >= 1) And (N <= 7) And Not SprOwned[N] Then
           Begin
             SprOwned[N] := True;
             SWW(R[8] + 10, N);
             R[0] := N;
           End;
         End;
    69 : Begin                                                      { FreeSprite }
           If (R[0] >= 1) And (R[0] <= 7) Then
           Begin
             SprOwned[R[0]] := False;
             SprData[R[0]] := 0;
             VpColorsChanged(SRL(SRL(GfxBase + 34)));
           End;
         End;
    70, 71 : Begin                                                  { ChangeSprite, MoveSprite }
           A := R[9];
           N := SRW(A + 10);
           If K = 70 Then
           Begin
             SWL(A, R[10]);
             If (N >= 0) And (N <= 7) Then SprData[N] := R[10];
             X := SRWs(A + 6); Y := SRWs(A + 8);
           End
           Else
           Begin
             X := Sx16(R[0]); Y := Sx16(R[1]);
             SWW(A + 6, X); SWW(A + 8, Y);
           End;
           D := SRL(A);
           If D <> 0 Then
           Begin
             C := SRW(A + 4);
             If R[8] <> 0 Then
             Begin
               If (SRW(R[8] + 32) And $8000) <> 0 Then X := X Div 2;
               If (SRW(R[8] + 32) And 4) <> 0 Then Begin Y := Y Div 2; End;
               If VpIsProd(R[8]) Then Y := Y + 44 + SRWs(R[8] + 30) Else Y := Y + $2C + SRWs(R[8] + 30);
             End
             Else Y := Y + $2C;
             X := X + $80;
             B := Y + C;
             SWW(D, ((Y And $FF) Shl 8) Or ((X Shr 1) And $FF));
             SWW(D + 2, ((B And $FF) Shl 8) Or ((Y Shr 6) And 4) Or ((B Shr 7) And 2) Or (X And 1) Or ((Y Shr 3) And $40) Or ((B Shr 4) And $20));
           End;
           If K = 70 Then VpColorsChanged(R[8]);
         End;
    72, 73, 109 : R[0] := -1;                                       { LockLayerRom... }
    74, 75 : ;
    76, 77 : ;                                                      { OwnBlitter, DisownBlitter }
    78 : Begin SWL(R[8], R[9]); SWL(R[8] + 4, R[0]); R[0] := R[8]; End;   { InitTmpRas }
    79 : Begin                                                      { AskFont }
           A := SRL(R[9] + 52);
           SWL(R[8], SRL(A + 10)); SWW(R[8] + 4, SRW(A + 20));
           SWB(R[8] + 6, SRB(A + 22)); SWB(R[8] + 7, SRB(A + 23));
         End;
    80, 81 : ;
    82 : R[0] := AllocMemX(((R[0] + 15) Div 16) * 2 * R[1], MEMF_CHIP Or MEMF_PUBLIC Or MEMF_CLEAR);
    83 : FreeMemX(R[8], ((R[0] + 15) Div 16) * 2 * R[1]);
    84, 85, 87, 93, 102, 103, 104 : R[0] := -1;                     { regions }
    86 : R[0] := AllocMemX(16, MEMF_PUBLIC Or MEMF_CLEAR);           { NewRegion }
    88 : ;
    89 : FreeMemX(R[8], 16);
    90, 91, 94 : ;
    92 : Begin                                                      { ClipBlit }
           RpSet(R[8]);
           If GOk Then
           Begin
             A := GBm; X := Sx16(R[0]) + GOx; Y := Sx16(R[1]) + GOy;
             BltToRp(A, X, Y, R[9], Sx16(R[2]), Sx16(R[3]), Sx16(R[4]), Sx16(R[5]), R[6], 0);
           End;
         End;
    95 : R[0] := GetColorMapX(R[0]);                                { GetColorMap }
    96 : ;
    97 : Begin                                                      { GetRGB4 }
           If (R[8] <> 0) And (R[0] < SRW(R[8] + 2)) Then R[0] := SRW(SRL(R[8] + 4) + R[0] * 2) Else R[0] := -1;
         End;
    98 : VpColorsChanged(R[8]);                                     { ScrollVPort }
    99 : R[0] := 0;
    100 : ;
    101 : BltToRp(R[8], Sx16(R[0]), Sx16(R[1]), R[9], Sx16(R[2]), Sx16(R[3]), Sx16(R[4]), Sx16(R[5]), R[6], 0);
    105 : SetRGB4X(R[8] - 4 + 4, R[0], 0);
    106 : BltToRp(R[8], Sx16(R[0]), Sx16(R[1]), R[9], Sx16(R[2]), Sx16(R[3]), Sx16(R[4]), Sx16(R[5]), R[6], R[10]);
    110 : R[0] := AllocMemX(64, MEMF_PUBLIC Or MEMF_CLEAR);         { GfxNew }
    111, 112 : ;
    113 : R[0] := 0;
    114 : If R[1] <> 0 Then R[0] := (R[0] * R[2]) Div R[1] Else R[0] := 0;
    115 : Begin                                                     { TextExtent }
            A := SRL(R[9] + 52);
            SWW(R[10], R[0] * 8); SWW(R[10] + 2, FontH(A));
            SWW(R[10] + 4, 0); SWW(R[10] + 6, -FontBase(A));
            SWW(R[10] + 8, R[0] * 8 - 1); SWW(R[10] + 10, FontH(A) - FontBase(A) - 1);
            R[0] := 0;
          End;
    116 : Begin                                                     { TextFit }
            N := R[2] Div 8;
            If N > R[0] Then N := R[0];
            If N < 0 Then N := 0;
            If R[10] <> 0 Then
            Begin
              SWW(R[10], N * 8); SWW(R[10] + 2, 8);
            End;
            R[0] := N;
          End;
    117 : R[0] := 0;
    118 : R[0] := 0;                                                { VideoControl }
    119 : R[0] := AllocMemX(64, MEMF_PUBLIC Or MEMF_CLEAR);
    120 : ;
    121 : R[0] := R[0] Or $10000;                                    { FindDisplayInfo }
    122 : Begin                                                     { NextDisplayInfo }
            Case R[0] Of
              -1 : R[0] := $00000000;
              $00000000 : R[0] := $00008000;
              $00008000 : R[0] := $00008004;
              $00008004 : R[0] := $00000004;
              $00000004 : R[0] := $00000800;
              $00000800 : R[0] := $00039024;
            Else
              R[0] := -1;
            End;
          End;
    126 : Begin                                                     { GetDisplayInfoData }
            A := R[9]; B := R[1]; D := R[2] And $FFFF;
            SFill(A, R[0], 0);
            SWL(A, B); SWL(A + 4, D);
            If B = $80001000 Then                                   { DTAG_DISP }
            Begin
              SWW(A + 18, $200);
            End
            Else If B = $80003000 Then                              { DTAG_DIMS }
            Begin
              SWW(A + 16, 8);
              If (D And $8000) <> 0 Then X := 640 Else X := 320;
              If (D And 4) <> 0 Then Y := 400 Else Y := 200;
              If R[2] = $39024 Then Begin X := 640; Y := 480; End;
              SWW(A + 18, 16); SWW(A + 20, 16);
              SWW(A + 22, X); SWW(A + 24, Y);
              SWW(A + 34, X - 1); SWW(A + 36, Y - 1);
              SWW(A + 42, X - 1); SWW(A + 44, Y - 1);
              SWW(A + 50, X - 1); SWW(A + 52, Y - 1);
            End
            Else If B = $80004000 Then                              { DTAG_MNTR }
            Begin
              SWW(A + 24, 60);
            End
            Else If B = $80005000 Then                              { DTAG_NAME }
            Begin
              If R[2] = $39024 Then S := 'PRODUCTIVITE: 640x480'
              Else If (D And $8000) <> 0 Then S := 'NTSC: Haute r'#130'solution'
              Else S := 'NTSC: Basse r'#130'solution';
              SPutZ(A + 16, L1(S));
            End;
            R[0] := MinL(R[0], 56);
          End;
    127 : R[0] := 0;
    128, 129 : Begin                                                { ReadPixelLine8, WritePixelLine8 }
            RpSet(R[8]);
            If GOk Then
            Begin
              For I := 0 To Sx16(R[2]) - 1 Do
              Begin
                X := Sx16(R[0]) + I + GOx; Y := Sx16(R[1]) + GOy;
                If (X < GCx1) Or (X > GCx2) Or (Y < GCy1) Or (Y > GCy2) Then Continue;
                If K = 128 Then SWB(R[10] + I, GetPix(X, Y))
                Else Begin GMode := JAM2; PutPix(X, Y, SRB(R[10] + I)); GTouch(X, Y, X, Y); End;
              End;
              GDone;
            End;
            R[0] := Sx16(R[2]);
          End;
    130, 131, 176 : Begin                                           { Read/WritePixelArray8, WriteChunkyPixels }
            RpSet(R[8]);
            N := 0;
            If GOk Then
            Begin
              If K = 176 Then C := R[4] Else C := Sx16(R[2]) - Sx16(R[0]) + 1;
              For Y := Sx16(R[1]) To Sx16(R[3]) Do
                For X := Sx16(R[0]) To Sx16(R[2]) Do
                Begin
                  A := R[10] + (Y - Sx16(R[1])) * C + (X - Sx16(R[0]));
                  If (X + GOx < GCx1) Or (X + GOx > GCx2) Or (Y + GOy < GCy1) Or (Y + GOy > GCy2) Then Continue;
                  If K = 130 Then SWB(A, GetPix(X + GOx, Y + GOy))
                  Else Begin GMode := JAM2; PutPix(X + GOx, Y + GOy, SRB(A)); End;
                  Inc(N);
                End;
              If K <> 130 Then GTouch(MaxL(GCx1, Sx16(R[0]) + GOx), MaxL(GCy1, Sx16(R[1]) + GOy), MinL(GCx2, Sx16(R[2]) + GOx), MinL(GCy2, Sx16(R[3]) + GOy));
              GDone;
            End;
            R[0] := N;
          End;
    132 : Begin                                                     { GetVPModeID }
            If VpIsProd(R[8]) Then R[0] := $39024 Else R[0] := SRW(R[8] + 32) And $8804;
          End;
    133 : R[0] := 0;                                                { ModeNotAvailable }
    134 : R[0] := 0;
    135 : Begin                                                     { EraseRect }
            RpSet(R[9]);
            If GOk Then
            Begin
              GMode := JAM2;
              GRect(Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), 0);
              GDone;
            End;
          End;
    136, 137 : R[0] := -1;
    138 : R[0] := 0;
    139 : R[0] := 0;
    140, 159 : Begin                                                { ObtainBestPenA, ObtainPen }
            A := R[8];
            If K = 159 Then Begin N := R[0]; End Else N := -1;
            C := ((R[1] Shr 28) Shl 8) Or ((R[2] Shr 28) Shl 4) Or (R[3] Shr 28);
            If (N >= 0) And (A <> 0) Then
            Begin
              SWW(SRL(A + 4) + N * 2, C);
              R[0] := N;
            End
            Else
            Begin
              { couleur la plus proche }
              R[0] := 1;
              If A <> 0 Then
              Begin
                B := 9999;
                For I := 0 To SRW(A + 2) - 1 Do
                Begin
                  D := SRW(SRL(A + 4) + I * 2);
                  X := Sqr(((D Shr 8) And 15) - ((C Shr 8) And 15)) + Sqr(((D Shr 4) And 15) - ((C Shr 4) And 15)) + Sqr((D And 15) - (C And 15));
                  If X < B Then Begin B := X; R[0] := I; End;
                End;
              End;
            End;
          End;
    142, 166 : Begin                                                { SetRGB32, SetRGB32CM }
            If K = 142 Then A := SRL(R[8] + 4) Else A := R[8];
            If (A <> 0) And (R[0] < SRW(A + 2)) Then
              SWW(SRL(A + 4) + R[0] * 2, ((R[1] Shr 28) And 15) Shl 8 Or ((R[2] Shr 28) And 15) Shl 4 Or ((R[3] Shr 28) And 15));
            If K = 142 Then VpColorsChanged(R[8]);
          End;
    143 : R[0] := SRB(R[8] + 25);
    144 : R[0] := SRB(R[8] + 26);
    145 : R[0] := SRB(R[8] + 28);
    146 : R[0] := SRB(R[8] + 27);
    147 : Begin                                                     { LoadRGB32 }
            A := R[9];
            If A <> 0 Then
              While SRW(A) <> 0 Do
              Begin
                N := SRW(A); B := SRW(A + 2);
                A := A + 4;
                For I := 0 To N - 1 Do
                Begin
                  SetRGB4X(R[8], B + I, ((SRL(A) Shr 28) And 15) Shl 8 Or ((SRL(A + 4) Shr 28) And 15) Shl 4 Or ((SRL(A + 8) Shr 28) And 15));
                  A := A + 12;
                End;
              End;
            VpColorsChanged(R[8]);
          End;
    148 : R[0] := 3;
    149 : Begin SWB(R[9] + 25, R[0]); SWB(R[9] + 26, R[1]); SWB(R[9] + 28, R[2]); End;
    150 : Begin                                                     { GetRGB32 }
            For I := 0 To R[1] - 1 Do
            Begin
              If R[0] + I < SRW(R[8] + 2) Then C := SRW(SRL(R[8] + 4) + (R[0] + I) * 2) Else C := 0;
              SWL(R[9] + I * 12, ((C Shr 8) And 15) * $11111111);
              SWL(R[9] + I * 12 + 4, ((C Shr 4) And 15) * $11111111);
              SWL(R[9] + I * 12 + 8, (C And 15) * $11111111);
            End;
          End;
    153 : R[0] := AllocBitMapX(R[0], R[1], R[2], R[3]);
    154 : FreeBitMapX(R[8]);
    155 : R[0] := 0;
    156 : R[0] := R[1];
    157 : ;
    158 : ;
    160 : Begin                                                     { GetBitMapAttr }
            Case R[1] Of
              0 : R[0] := SRW(R[8] + 2);
              4 : R[0] := SRB(R[8] + 5);
              8 : R[0] := SRW(R[8]) * 8;
              12 : R[0] := 0;
            Else
              R[0] := 0;
            End;
          End;
    161 : R[0] := AllocMemX(64, MEMF_PUBLIC Or MEMF_CLEAR);
    162 : ;
    163 : Begin SWB(R[8] + 27, R[0]); SWW(R[8] + 32, SRW(R[8] + 32) Or 8); End;
    164 : Begin SWB(R[8] + 24, R[0]); R[0] := -1; End;
    165 : ;
    168 : Begin                                                     { FindColor }
            A := R[11]; R[0] := 0;
            C := ((R[1] Shr 28) Shl 8) Or ((R[2] Shr 28) Shl 4) Or (R[3] Shr 28);
            If A <> 0 Then
            Begin
              B := 9999;
              N := SRW(A + 2);
              If (R[4] >= 0) And (R[4] < N) Then N := R[4] + 1;
              For I := 0 To N - 1 Do
              Begin
                D := SRW(SRL(A + 4) + I * 2);
                X := Sqr(((D Shr 8) And 15) - ((C Shr 8) And 15)) + Sqr(((D Shr 4) And 15) - ((C Shr 4) And 15)) + Sqr((D And 15) - (C And 15));
                If X < B Then Begin B := X; R[0] := I; End;
              End;
            End;
          End;
    170 : R[0] := 0;
    173 : Begin                                                     { SetRPAttrsA }
            A := R[9];
            C := TagData(A, $80000000 + 1, -1); If C <> -1 Then SetFontRp(R[8], C);
            C := TagData(A, $80000000 + 2, -1); If C <> -1 Then SWB(R[8] + 25, C);
            C := TagData(A, $80000000 + 3, -1); If C <> -1 Then SWB(R[8] + 26, C);
            C := TagData(A, $80000000 + 4, -1); If C <> -1 Then SWB(R[8] + 28, C);
            C := TagData(A, $80000000 + 5, -1); If C <> -1 Then SWB(R[8] + 27, C);
            C := TagData(A, $80000000 + 6, -1); If C <> -1 Then SWB(R[8] + 24, C);
          End;
    174 : Begin                                                     { GetRPAttrsA }
            A := R[9];
            I := 0;
            While (SRL(A) <> 0) And (I < 32) Do
            Begin
              B := SRL(A + 4);
              Case SRL(A) Of
                $80000001 : SWL(B, SRL(R[8] + 52));
                $80000002 : SWL(B, SRB(R[8] + 25));
                $80000003 : SWL(B, SRB(R[8] + 26));
                $80000004 : SWL(B, SRB(R[8] + 28));
                $80000005 : SWL(B, SRB(R[8] + 27));
                $80000006 : SWL(B, SRB(R[8] + 24));
                $80000007 : SWL(B, 8);
              End;
              A := A + 8; Inc(I);
            End;
          End;
    175 : R[0] := $8000;                                            { BestModeIDA }
  Else
    R[0] := 0;
  End;
End;

{ ==================================================================== }
{ intuition.library : ecrans, fenetres, composition                     }
{ ==================================================================== }
{ Chaque ecran a son image (BitMap) affichee par le Copper. Chaque
  fenetre a sa propre image, de la taille de la fenetre (cadre compris) :
  le programme y dessine par son RastPort sans se soucier des autres
  fenetres. Une carte des proprietaires (un octet par point de l'ecran)
  dit quelle fenetre est visible en chaque point ; a la fin de chaque
  trame, les zones dessinees sont recopiees de l'image de la fenetre vers
  l'image de l'ecran, la ou la fenetre est visible (composition). La barre
  de titre de l'ecran est une pseudo-fenetre (proprietaire 255) placee
  entre les fenetres de fond (BACKDROP) et les autres.
  Les menus et les traits de deplacement se dessinent directement dans
  l'image de l'ecran ; on recompose la zone quand ils disparaissent. }

Const
  MaxScr = 8;
  MaxWin = 64;
  OWN_BAR = 255;
  { IDCMP }
  IDCMP_SIZEVERIFY = $1; IDCMP_NEWSIZE = $2; IDCMP_REFRESHWINDOW = $4;
  IDCMP_MOUSEBUTTONS = $8; IDCMP_MOUSEMOVE = $10; IDCMP_GADGETDOWN = $20;
  IDCMP_GADGETUP = $40; IDCMP_REQSET = $80; IDCMP_MENUPICK = $100;
  IDCMP_CLOSEWINDOW = $200; IDCMP_RAWKEY = $400; IDCMP_REQVERIFY = $800;
  IDCMP_REQCLEAR = $1000; IDCMP_MENUVERIFY = $2000; IDCMP_NEWPREFS = $4000;
  IDCMP_DISKINSERTED = $8000; IDCMP_DISKREMOVED = $10000;
  IDCMP_ACTIVEWINDOW = $40000; IDCMP_INACTIVEWINDOW = $80000;
  IDCMP_DELTAMOVE = $100000; IDCMP_VANILLAKEY = $200000;
  IDCMP_INTUITICKS = $400000; IDCMP_IDCMPUPDATE = $800000;
  IDCMP_CHANGEWINDOW = $2000000;
  { drapeaux des fenetres }
  WFLG_SIZEGADGET = $1; WFLG_DRAGBAR = $2; WFLG_DEPTHGADGET = $4;
  WFLG_CLOSEGADGET = $8; WFLG_SIZEBRIGHT = $10; WFLG_SIZEBBOTTOM = $20;
  WFLG_SIMPLE_REFRESH = $40; WFLG_SUPER_BITMAP = $80; WFLG_BACKDROP = $100;
  WFLG_REPORTMOUSE = $200; WFLG_GIMMEZEROZERO = $400; WFLG_BORDERLESS = $800;
  WFLG_ACTIVATE = $1000; WFLG_WINDOWACTIVE = $2000; WFLG_INREQUEST = $4000;
  WFLG_MENUSTATE = $8000; WFLG_RMBTRAP = $10000; WFLG_NOCAREREFRESH = $20000;
  WFLG_NEWLOOKMENUS = $200000; WFLG_WBENCHWINDOW = $2000000;
  WFLG_HASZOOM = $20000000; WFLG_ZOOMED = $10000000;
  { gadgets }
  GFLG_GADGHCOMP = 0; GFLG_GADGHBOX = 1; GFLG_GADGHIMAGE = 2; GFLG_GADGHNONE = 3;
  GFLG_GADGIMAGE = 4; GFLG_RELBOTTOM = 8; GFLG_RELRIGHT = $10;
  GFLG_RELWIDTH = $20; GFLG_RELHEIGHT = $40; GFLG_SELECTED = $80;
  GFLG_DISABLED = $100;
  GACT_RELVERIFY = 1; GACT_IMMEDIATE = 2; GACT_ENDGADGET = 4;
  GACT_FOLLOWMOUSE = 8; GACT_RIGHTBORDER = $10; GACT_LEFTBORDER = $20;
  GACT_TOPBORDER = $40; GACT_BOTTOMBORDER = $80; GACT_TOGGLESELECT = $100;
  GACT_STRINGCENTER = $200; GACT_STRINGRIGHT = $400; GACT_LONGINT = $800;
  GTYP_BOOL = 1; GTYP_PROP = 3; GTYP_STR = 4; GTYP_CUSTOM = 5;
  GTYP_GZZ = $2000; GTYP_REQ = $1000;
  { stylos (DrawInfo) }
  P_DETAIL = 0; P_BLOCK = 1; P_TEXT = 2; P_SHINE = 3; P_SHADOW = 4;
  P_FILL = 5; P_FILLTEXT = 6; P_BACK = 7; P_HITEXT = 8;
  P_BARDETAIL = 9; P_BARBLOCK = 10; P_BARTRIM = 11;
  { qualificatifs }
  IEQ_LSHIFT = 1; IEQ_RSHIFT = 2; IEQ_CAPS = 4; IEQ_CTRL = 8;
  IEQ_LALT = $10; IEQ_RALT = $20; IEQ_LCMD = $40; IEQ_RCMD = $80;
  IEQ_NUMPAD = $100; IEQ_REPEAT = $200; IEQ_RBUTTON = $2000; IEQ_LBUTTON = $4000;
  { decalages dans la structure Window (prive : apres 136) }
  WO_RP = 140; WO_BRP = 240; WO_LAY = 340; WO_BLAY = 500; WO_IRP = 660;
  WO_ILAY = 760; WO_SIZE = 920;

Type
  TScr = Record
    A, W, H, Dep, Bm, Vp, Rp, BarH, BarBm : LongInt;
    Own : PBytes;
    Z : Array[0..MaxWin - 1] Of LongInt;   { de l'arriere vers l'avant }
    ZN : LongInt;
    Prod, ShowTitle, Hires, Lace, Quiet, IsWB : Boolean;
    Pens : Array[0..11] Of LongInt;
    Dri : LongInt;
    Pub : String[31];
    Locks : LongInt;
    Font : LongInt;
    Owner : LongInt;                       { tache qui l'a ouvert (-1 hote) }
    DispY0, DispHs : LongInt;              { position du ViewPort (balayage) }
  End;
  TWin = Record
    A, S, Bm, X, Y, W, H, Bl, Bt, Br, Bb : LongInt;
    Flags, Idcmp, App, Kind : LongInt;
    Gzz, Used, OwnPort : Boolean;
    DX1, DY1, DX2, DY2 : LongInt;
    ZX, ZY, ZW, ZH : LongInt;
    MinW, MinH, MaxW, MaxH : LongInt;
    Pending : LongInt;
    PtrD, PtrH, PtrW, PtrX, PtrY : LongInt;
    Busy : Boolean;
    Task : LongInt;
    ReqId : LongInt;
  End;
  THEv = Record
    App, Wi, Cls, Code, Qual, IAdr, Mx, My : LongInt;
  End;

Var
  IntBase : LongInt;
  Sc : Array[1..MaxScr] Of TScr;
  Wn : Array[1..MaxWin - 1] Of TWin;
  ScOrd : Array[0..MaxScr - 1] Of LongInt;   { de l'avant vers l'arriere }
  ScN : LongInt;
  WbScr : LongInt;
  ActW : LongInt;
  IRp, ITmpBm, GhostPat, IReplyPort : LongInt;
  HEv : Array[0..127] Of THEv;
  HEvN : LongInt;
  { souris (coordonnees de l'ecran de devant) }
  MouX, MouY, MouHx, MouHy : LongInt;
  MouL, MouR, MouM : Boolean;
  Qual : LongInt;
  PtrSpr, PtrDefH : LongInt;
  PtrCur : LongInt;                     { image actuelle (0 : fleche) }
  BarDirty : Boolean;
  TickCnt : LongInt;
  IntuiDirty : Boolean;
  WbPattern : Array[0..15] Of LongInt;
  WbPatOn : Boolean;

Procedure AppEvent(App, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt); Forward;
Function GtIndex(G : LongInt) : LongInt; Forward;
Procedure GtRender(Wi, G, Gi : LongInt); Forward;

{ ---------------------------------------------------------- dessin simple }

Procedure DSet(Bm : LongInt);
Begin
  InitRpX(IRp);
  SWL(IRp + 4, Bm);
  RpSet(IRp);
End;

Procedure DFill(Bm, X1, Y1, X2, Y2, Pen : LongInt);
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  DSet(Bm);
  If GOk Then GRect(X1, Y1, X2, Y2, Pen);
End;

Procedure DFrame(Bm, X1, Y1, X2, Y2, Pen : LongInt);
Begin
  DFill(Bm, X1, Y1, X2, Y1, Pen); DFill(Bm, X1, Y2, X2, Y2, Pen);
  DFill(Bm, X1, Y1, X1, Y2, Pen); DFill(Bm, X2, Y1, X2, Y2, Pen);
End;

Procedure DText(Bm, X, Y : LongInt; S : String; Fg, Bg : LongInt; J2 : Boolean);
Begin
  DSet(Bm);
  If Not GOk Then Exit;
  SWB(IRp + 25, Fg); SWB(IRp + 26, Bg);
  If J2 Then SWB(IRp + 28, JAM2) Else SWB(IRp + 28, JAM1);
  SWW(IRp + 36, X); SWW(IRp + 38, Y + 6);
  RpSet(IRp);
  GText(S);
End;

Procedure DCompl(Bm, X1, Y1, X2, Y2 : LongInt);
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  DSet(Bm);
  If Not GOk Then Exit;
  GMode := COMPLEMENT;
  GRect(X1, Y1, X2, Y2, 1);
End;

{ relief : Up = bosse (clair en haut a gauche) }
Procedure DBevel(Bm, X1, Y1, X2, Y2 : LongInt; Up : Boolean; A, B : LongInt);
Var T : LongInt;
Begin
  If Not Up Then Begin T := A; A := B; B := T; End;
  DFill(Bm, X1, Y1, X2, Y1, A); DFill(Bm, X1, Y1, X1, Y2, A);
  DFill(Bm, X1 + 1, Y2, X2, Y2, B); DFill(Bm, X2, Y1 + 1, X2, Y2, B);
End;

{ ---------------------------------------------------------- RastPort d'une fenetre }

{ RastPort interne de la fenetre (toute la fenetre, stylos a zero) }
Function WRp(Wi : LongInt) : LongInt;
Var R, F : LongInt;
Begin
  R := Wn[Wi].A + WO_IRP;
  F := SRL(R + 52);
  SWB(R + 24, $FF); SWB(R + 28, JAM2); SWL(R + 8, 0); SWB(R + 29, 0);
  SWW(R + 34, $FFFF); SWB(R + 56, 0);
  If F = 0 Then SetFontRp(R, Topaz8);
  WRp := R;
End;

Procedure WSetPen(R, Fg, Bg, Md : LongInt);
Begin
  SWB(R + 25, Fg); SWB(R + 26, Bg); SWB(R + 28, Md);
End;

Procedure WFill(Wi, X1, Y1, X2, Y2, Pen : LongInt);
Var R : LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  R := WRp(Wi);
  WSetPen(R, Pen, 0, JAM2);
  RpSet(R);
  If GOk Then
  Begin
    GRect(X1, Y1, X2, Y2, Pen);
    GDone;
  End;
End;

Procedure WText(Wi, X, Y : LongInt; S : String; Fg, Bg : LongInt; J2 : Boolean);
Var R : LongInt;
Begin
  R := WRp(Wi);
  If J2 Then WSetPen(R, Fg, Bg, JAM2) Else WSetPen(R, Fg, Bg, JAM1);
  SWW(R + 36, X); SWW(R + 38, Y + FontBase(SRL(R + 52)));
  RpSet(R);
  If GOk Then
  Begin
    GText(S);
    GDone;
  End;
End;

Procedure WCompl(Wi, X1, Y1, X2, Y2 : LongInt);
Var R : LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  R := WRp(Wi);
  WSetPen(R, 1, 0, COMPLEMENT);
  RpSet(R);
  If GOk Then
  Begin
    GRect(X1, Y1, X2, Y2, 1);
    GDone;
  End;
End;

Procedure WBevel(Wi, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B, S : LongInt;
Begin
  S := Wn[Wi].S;
  If Up Then Begin A := Sc[S].Pens[P_SHINE]; B := Sc[S].Pens[P_SHADOW]; End
  Else Begin A := Sc[S].Pens[P_SHADOW]; B := Sc[S].Pens[P_SHINE]; End;
  WFill(Wi, X1, Y1, X2, Y1, A); WFill(Wi, X1, Y1, X1, Y2, A);
  WFill(Wi, X1 + 1, Y2, X2, Y2, B); WFill(Wi, X2, Y1 + 1, X2, Y2, B);
End;

{ motif fantome (gadget ou article desactive) }
Procedure WGhost(Wi, X1, Y1, X2, Y2 : LongInt);
Var R : LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  R := WRp(Wi);
  WSetPen(R, Sc[Wn[Wi].S].Pens[P_BLOCK], 0, JAM1);
  SWL(R + 8, GhostPat); SWB(R + 29, 1);
  RpSet(R);
  If GOk Then
  Begin
    GRect(X1, Y1, X2, Y2, GFg);
    GDone;
  End;
  SWL(R + 8, 0); SWB(R + 29, 0);
End;

{ ---------------------------------------------------------- carte des proprietaires }

Procedure OwnRect(S, X1, Y1, X2, Y2, O : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 >= Sc[S].W Then X2 := Sc[S].W - 1;
  If Y2 >= Sc[S].H Then Y2 := Sc[S].H - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  For Y := Y1 To Y2 Do FillChar(Sc[S].Own^[Y * Sc[S].W + X1], X2 - X1 + 1, O);
End;

Procedure OwnBuild(S : LongInt);
Var I, Wi : LongInt;
Begin
  If Sc[S].Own = Nil Then Exit;
  FillChar(Sc[S].Own^[0], Sc[S].W * Sc[S].H, 0);
  For I := 0 To Sc[S].ZN - 1 Do
  Begin
    Wi := Sc[S].Z[I];
    If (Wn[Wi].Flags And WFLG_BACKDROP) <> 0 Then
      OwnRect(S, Wn[Wi].X, Wn[Wi].Y, Wn[Wi].X + Wn[Wi].W - 1, Wn[Wi].Y + Wn[Wi].H - 1, Wi);
  End;
  If Sc[S].ShowTitle Then OwnRect(S, 0, 0, Sc[S].W - 1, Sc[S].BarH, OWN_BAR);
  For I := 0 To Sc[S].ZN - 1 Do
  Begin
    Wi := Sc[S].Z[I];
    If (Wn[Wi].Flags And WFLG_BACKDROP) = 0 Then
      OwnRect(S, Wn[Wi].X, Wn[Wi].Y, Wn[Wi].X + Wn[Wi].W - 1, Wn[Wi].Y + Wn[Wi].H - 1, Wi);
  End;
End;

{ copie de N points d'un plan a un autre }
Procedure CopyRun(Sp, Sbpr, Sx, Sy, Dp, Dbpr, Dx, Dy, N : LongInt);
Var K, M : LongInt;
Begin
  If Not PlaneOk(Dp) Then Exit;
  If ((Sx And 7) = 0) And ((Dx And 7) = 0) And (N >= 8) And PlaneOk(Sp) Then
  Begin
    M := N Shr 3;
    Move(Mem^[Sp + Sy * Sbpr + (Sx Shr 3)], Mem^[Dp + Dy * Dbpr + (Dx Shr 3)], M);
    K := M * 8;
  End
  Else K := 0;
  While K < N Do
  Begin
    M := MinL(16, N - K);
    If PlaneOk(Sp) Then PutBits(Dp, Dbpr, Dx + K, Dy, M, GetBits(Sp, Sbpr, Sx + K, Sy, M))
    Else PutBits(Dp, Dbpr, Dx + K, Dy, M, 0);
    K := K + M;
  End;
End;

{ recompose un rectangle de l'ecran }
Procedure Composite(S, X1, Y1, X2, Y2 : LongInt);
Var Y, X, X0, O, P, Dep, Sbm, Dbm, Sbpr, Dbpr, Sx, Sy, Pen : LongInt; Ow : PBytes;
Begin
  If (S < 1) Or (Sc[S].A = 0) Or (Sc[S].Own = Nil) Then Exit;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 >= Sc[S].W Then X2 := Sc[S].W - 1;
  If Y2 >= Sc[S].H Then Y2 := Sc[S].H - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Ow := Sc[S].Own;
  Dbm := Sc[S].Bm; Dbpr := SRW(Dbm);
  Dep := Sc[S].Dep;
  Pen := Sc[S].Pens[P_BACK];
  For Y := Y1 To Y2 Do
  Begin
    X := X1;
    While X <= X2 Do
    Begin
      O := Ow^[Y * Sc[S].W + X];
      X0 := X;
      While (X <= X2) And (Ow^[Y * Sc[S].W + X] = O) Do Inc(X);
      If O = 0 Then
      Begin
        DSet(Dbm);
        If GOk Then HSpan(X0, X - 1, Y, Pen);
      End
      Else
      Begin
        If O = OWN_BAR Then
        Begin
          Sbm := Sc[S].BarBm; Sx := X0; Sy := Y;
        End
        Else
        Begin
          Sbm := Wn[O].Bm; Sx := X0 - Wn[O].X; Sy := Y - Wn[O].Y;
        End;
        If Sbm <> 0 Then
        Begin
          Sbpr := SRW(Sbm);
          For P := 0 To Dep - 1 Do
            CopyRun(SRL(Sbm + 8 + P * 4), Sbpr, Sx, Sy, SRL(Dbm + 8 + P * 4), Dbpr, X0, Y, X - X0);
        End;
      End;
    End;
  End;
End;

Procedure CompositeWin(Wi : LongInt);
Begin
  If Not Wn[Wi].Used Then Exit;
  Composite(Wn[Wi].S, Wn[Wi].X, Wn[Wi].Y, Wn[Wi].X + Wn[Wi].W - 1, Wn[Wi].Y + Wn[Wi].H - 1);
End;

Procedure WinDirty(W, X1, Y1, X2, Y2 : LongInt);
Begin
  If (W < 1) Or (W >= MaxWin) Then
  Begin
    If W = -2 Then BarDirty := True;
    Exit;
  End;
  If Not Wn[W].Used Then Exit;
  With Wn[W] Do
  Begin
    If X1 < DX1 Then DX1 := X1;
    If Y1 < DY1 Then DY1 := Y1;
    If X2 > DX2 Then DX2 := X2;
    If Y2 > DY2 Then DY2 := Y2;
  End;
  IntuiDirty := True;
End;

Procedure CompositeDirty;
Var I : LongInt;
Begin
  If Not IntuiDirty Then Exit;
  IntuiDirty := False;
  For I := 1 To MaxWin - 1 Do
    With Wn[I] Do
      If Used And (DX2 >= DX1) Then
      Begin
        Composite(S, X + DX1, Y + DY1, X + DX2, Y + DY2);
        DX1 := 99999; DY1 := 99999; DX2 := -1; DY2 := -1;
      End;
End;

{ ---------------------------------------------------------- ecran : barre de titre }

Function ScrOf(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  ScrOf := 0;
  If A = 0 Then Exit;
  For I := 1 To MaxScr Do
    If Sc[I].A = A Then
    Begin
      ScrOf := I;
      Exit;
    End;
End;

Function WinOf(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  WinOf := 0;
  If A = 0 Then Exit;
  For I := 1 To MaxWin - 1 Do
    If Wn[I].Used And (Wn[I].A = A) Then
    Begin
      WinOf := I;
      Exit;
    End;
End;

{ la petite boite de profondeur (deux rectangles) }
Procedure DrawDepthIcon(Bm, X, Y, H, S : LongInt);
Begin
  DFrame(Bm, X + 4, Y + 2, X + 12, Y + H - 4, Sc[S].Pens[P_SHADOW]);
  DFill(Bm, X + 8, Y + 4, X + 17, Y + H - 2, Sc[S].Pens[P_SHINE]);
  DFrame(Bm, X + 8, Y + 4, X + 17, Y + H - 2, Sc[S].Pens[P_SHADOW]);
End;

Procedure DrawBar(S : LongInt);
Var Bm, T, W, Wi : LongInt; Tl : String;
Begin
  Bm := Sc[S].BarBm;
  If Bm = 0 Then Exit;
  W := Sc[S].W;
  DFill(Bm, 0, 0, W - 1, Sc[S].BarH - 1, Sc[S].Pens[P_BARBLOCK]);
  DFill(Bm, 0, Sc[S].BarH, W - 1, Sc[S].BarH, Sc[S].Pens[P_BARTRIM]);
  T := SRL(Sc[S].A + 22);
  { titre de la fenetre active si elle en propose un }
  Wi := ActW;
  If (Wi > 0) And (Wn[Wi].S = S) And (SRL(Wn[Wi].A + 104) <> 0) Then T := SRL(Wn[Wi].A + 104);
  If T <> 0 Then
  Begin
    Tl := SGetZ(T, (W - 40) Div 8);
    DText(Bm, 4, (Sc[S].BarH - 8) Div 2 + 1, Tl, Sc[S].Pens[P_BARDETAIL], 0, False);
  End;
  { gadget de profondeur de l'ecran }
  DFill(Bm, W - 23, 0, W - 23, Sc[S].BarH - 1, Sc[S].Pens[P_SHADOW]);
  DFill(Bm, W - 22, 0, W - 22, Sc[S].BarH - 1, Sc[S].Pens[P_SHINE]);
  DrawDepthIcon(Bm, W - 21, 0, Sc[S].BarH, S);
End;

Procedure BarRefresh(S : LongInt);
Begin
  If (S < 1) Or (Sc[S].A = 0) Or Not Sc[S].ShowTitle Then Exit;
  DrawBar(S);
  Composite(S, 0, 0, Sc[S].W - 1, Sc[S].BarH);
End;

{ ---------------------------------------------------------- cadre des fenetres }

Procedure DrawFrame(Wi : LongInt);
Var S, W, H, Bl, Bt, Br, Bb, Fp, Tp, Fl, X, X2, Gx : LongInt; Act : Boolean; Tl : String;
Begin
  If Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  W := Wn[Wi].W; H := Wn[Wi].H;
  Bl := Wn[Wi].Bl; Bt := Wn[Wi].Bt; Br := Wn[Wi].Br; Bb := Wn[Wi].Bb;
  Fl := Wn[Wi].Flags;
  If (Bl = 0) And (Bt = 0) And (Br = 0) And (Bb = 0) Then Exit;
  Act := Wi = ActW;
  If Act Then Begin Fp := Sc[S].Pens[P_FILL]; Tp := Sc[S].Pens[P_FILLTEXT]; End
  Else Begin Fp := Sc[S].Pens[P_BACK]; Tp := Sc[S].Pens[P_TEXT]; End;
  WFill(Wi, 0, 0, W - 1, Bt - 1, Fp);
  WFill(Wi, 0, Bt, Bl - 1, H - 1, Fp);
  WFill(Wi, W - Br, Bt, W - 1, H - 1, Fp);
  WFill(Wi, Bl, H - Bb, W - Br - 1, H - 1, Fp);
  WBevel(Wi, 0, 0, W - 1, H - 1, True);
  If (Bl > 1) And (Bt > 1) Then WBevel(Wi, Bl - 1, Bt - 1, W - Br, H - Bb, False);
  { gadgets du systeme }
  X := 2; X2 := W - 2;
  If (Fl And WFLG_CLOSEGADGET) <> 0 Then
  Begin
    WFill(Wi, 19, 1, 19, Bt - 2, Sc[S].Pens[P_SHADOW]);
    WFill(Wi, 20, 1, 20, Bt - 2, Sc[S].Pens[P_SHINE]);
    WFill(Wi, 7, (Bt Div 2) - 2, 12, (Bt Div 2) + 1, Sc[S].Pens[P_SHINE]);
    WBevel(Wi, 6, (Bt Div 2) - 3, 13, (Bt Div 2) + 2, False);
    X := 23;
  End;
  If (Fl And WFLG_DEPTHGADGET) <> 0 Then
  Begin
    Gx := W - 23;
    WFill(Wi, Gx - 1, 1, Gx - 1, Bt - 2, Sc[S].Pens[P_SHADOW]);
    WFill(Wi, Gx, 1, Gx, Bt - 2, Sc[S].Pens[P_SHINE]);
    WFill(Wi, Gx + 5, 2, Gx + 12, Bt - 5, Fp);
    WBevel(Wi, Gx + 4, 2, Gx + 12, Bt - 4, False);
    WFill(Wi, Gx + 9, 4, Gx + 17, Bt - 3, Sc[S].Pens[P_SHINE]);
    WBevel(Wi, Gx + 8, 4, Gx + 17, Bt - 2, False);
    X2 := Gx - 2;
  End;
  If (Fl And WFLG_HASZOOM) <> 0 Then
  Begin
    Gx := X2 - 22;
    WFill(Wi, Gx - 1, 1, Gx - 1, Bt - 2, Sc[S].Pens[P_SHADOW]);
    WFill(Wi, Gx, 1, Gx, Bt - 2, Sc[S].Pens[P_SHINE]);
    WBevel(Wi, Gx + 4, 2, Gx + 17, Bt - 3, False);
    WFill(Wi, Gx + 6, 3, Gx + 10, Bt - 5, Sc[S].Pens[P_SHINE]);
    WBevel(Wi, Gx + 5, 3, Gx + 10, Bt - 5, True);
    X2 := Gx - 2;
  End;
  If (Fl And WFLG_SIZEGADGET) <> 0 Then
  Begin
    WFill(Wi, W - Br, H - Bb, W - 2, H - 2, Fp);
    WBevel(Wi, W - 18, H - 10, W - 1, H - 1, True);
    WBevel(Wi, W - 14, H - 8, W - 5, H - 3, False);
    WFill(Wi, W - 13, H - 7, W - 9, H - 5, Sc[S].Pens[P_SHINE]);
  End;
  { titre }
  If (SRL(Wn[Wi].A + 32) <> 0) And (Bt >= 9) Then
  Begin
    Tl := SGetZ(SRL(Wn[Wi].A + 32), MaxL(0, (X2 - X - 4) Div 8));
    WText(Wi, X + 3, (Bt - 8) Div 2, Tl, Tp, Fp, False);
  End;
End;

{ ---------------------------------------------------------- gadgets : geometrie }

Procedure GadBox(Wi, G : LongInt; Var X, Y, W, H : LongInt);
Var F, Ty, Ww, Wh : LongInt;
Begin
  F := SRW(G + 12); Ty := SRW(G + 16);
  X := SRWs(G + 4); Y := SRWs(G + 6); W := SRWs(G + 8); H := SRWs(G + 10);
  Ww := Wn[Wi].W; Wh := Wn[Wi].H;
  If Wn[Wi].Gzz And ((Ty And GTYP_GZZ) = 0) Then
  Begin
    Ww := Ww - Wn[Wi].Bl - Wn[Wi].Br;
    Wh := Wh - Wn[Wi].Bt - Wn[Wi].Bb;
  End;
  If (F And GFLG_RELRIGHT) <> 0 Then X := X + Ww - 1;
  If (F And GFLG_RELBOTTOM) <> 0 Then Y := Y + Wh - 1;
  If (F And GFLG_RELWIDTH) <> 0 Then W := W + Ww;
  If (F And GFLG_RELHEIGHT) <> 0 Then H := H + Wh;
  If Wn[Wi].Gzz And ((Ty And GTYP_GZZ) = 0) Then
  Begin
    X := X + Wn[Wi].Bl; Y := Y + Wn[Wi].Bt;
  End;
End;

{ ---------------------------------------------------------- Border, IntuiText, Image }

Procedure DrawBorderRp(Rp, B, L, T : LongInt);
Var N, I, Xy, X0, Y0, X1, Y1, Guard : LongInt;
Begin
  Guard := 0;
  While (B <> 0) And (Guard < 64) Do
  Begin
    Inc(Guard);
    SWB(Rp + 25, SRB(B + 4)); SWB(Rp + 26, SRB(B + 5)); SWB(Rp + 28, SRB(B + 6));
    RpSet(Rp);
    If Not GOk Then Exit;
    N := SRB(B + 7); Xy := SRL(B + 8);
    X0 := L + SRWs(B); Y0 := T + SRWs(B + 2);
    If N = 1 Then GPlot(X0 + SRWs(Xy), Y0 + SRWs(Xy + 2), GFg);
    For I := 1 To N - 1 Do
    Begin
      X1 := X0 + SRWs(Xy + (I - 1) * 4); Y1 := Y0 + SRWs(Xy + (I - 1) * 4 + 2);
      GLine(X1, Y1, X0 + SRWs(Xy + I * 4), Y0 + SRWs(Xy + I * 4 + 2));
    End;
    GDone;
    B := SRL(B + 12);
  End;
End;

Function ITextLen(It : LongInt) : LongInt;
Begin
  ITextLen := Length(SGetZ(SRL(It + 12), 255)) * 8;
End;

Procedure PrintITextRp(Rp, It, L, T : LongInt);
Var Guard, F, Of0 : LongInt;
Begin
  Guard := 0;
  Of0 := SRL(Rp + 52);
  While (It <> 0) And (Guard < 64) Do
  Begin
    Inc(Guard);
    SWB(Rp + 25, SRB(It)); SWB(Rp + 26, SRB(It + 1)); SWB(Rp + 28, SRB(It + 2));
    F := SRL(It + 8);
    If F <> 0 Then SetFontRp(Rp, OpenFontX(F));
    SWW(Rp + 36, L + SRWs(It + 4));
    SWW(Rp + 38, T + SRWs(It + 6) + FontBase(SRL(Rp + 52)));
    RpSet(Rp);
    If GOk Then
    Begin
      GText(SGetZ(SRL(It + 12), 255));
      GDone;
    End;
    It := SRL(It + 16);
  End;
  If Of0 <> 0 Then SetFontRp(Rp, Of0);
End;

Procedure DrawImageRp(Rp, Img, L, T : LongInt);
Var W, H, D, Dat, Pp, Po, P, K, Sz, Bpr, Guard, Rd : LongInt;
Begin
  Guard := 0;
  While (Img <> 0) And (Guard < 32) Do
  Begin
    Inc(Guard);
    W := SRWs(Img + 4); H := SRWs(Img + 6); D := SRWs(Img + 8);
    Dat := SRL(Img + 10); Pp := SRB(Img + 14); Po := SRB(Img + 15);
    If (W > 0) And (H > 0) Then
    Begin
      Bpr := ((W + 15) Div 16) * 2;
      Sz := Bpr * H;
      Rd := 8;
      If SRL(Rp + 4) <> 0 Then Rd := SRB(SRL(Rp + 4) + 5);
      SWW(ITmpBm, Bpr); SWW(ITmpBm + 2, H); SWB(ITmpBm + 5, MinL(8, Rd));
      K := 0;
      For P := 0 To 7 Do
      Begin
        If (((Pp Shr P) And 1) <> 0) And (K < D) And (Dat <> 0) Then
        Begin
          SWL(ITmpBm + 8 + P * 4, Dat + K * Sz);
          Inc(K);
        End
        Else If ((Po Shr P) And 1) <> 0 Then SWL(ITmpBm + 8 + P * 4, -1)
        Else SWL(ITmpBm + 8 + P * 4, 0);
      End;
      BltToRp(ITmpBm, 0, 0, Rp, L + SRWs(Img), T + SRWs(Img + 2), W, H, $C0, 0);
    End;
    Img := SRL(Img + 16);
  End;
End;

{ ---------------------------------------------------------- gadgets : dessin }

Procedure GtLabel(Wi, I, X, Y, W, H : LongInt); Forward;

Procedure GadDraw(Wi, G : LongInt);
Var X, Y, W, H, F, Ty, R, Gi, Pi, Kx, Ky, Kw, Kh, Cw, Ch, Si, Buf, Dp, Pos, N, S, Lx : LongInt; T : String;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  GadBox(Wi, G, X, Y, W, H);
  F := SRW(G + 12); Ty := SRW(G + 16) And 7;
  R := WRp(Wi);
  Gi := GtIndex(G);
  If (Gi >= 0) And ((Ty = GTYP_PROP) Or (Ty = GTYP_STR)) Then GtLabel(Wi, Gi, X, Y, W, H);
  If (Gi >= 0) And (Ty <> GTYP_PROP) And (Ty <> GTYP_STR) Then
  Begin
    GtRender(Wi, G, Gi);
    Exit;
  End;
  Case Ty Of
    GTYP_PROP :
      Begin
        Pi := SRL(G + 34);
        If Pi = 0 Then Exit;
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Sc[S].Pens[P_BACK]);
        If (SRW(Pi) And 8) = 0 Then
        Begin
          WBevel(Wi, X, Y, X + W - 1, Y + H - 1, False);
          Cw := W - 4; Ch := H - 4; Kx := X + 2; Ky := Y + 2;
        End
        Else
        Begin
          Cw := W; Ch := H; Kx := X; Ky := Y;
        End;
        If (Cw <= 0) Or (Ch <= 0) Then Exit;
        WGhost(Wi, Kx, Ky, Kx + Cw - 1, Ky + Ch - 1);
        SWW(Pi + 10, Cw); SWW(Pi + 12, Ch);
        Kw := Cw; Kh := Ch;
        If (SRW(Pi) And 2) <> 0 Then
        Begin
          Kw := MaxL(6, (Cw * SRW(Pi + 6)) Div $FFFF);
          Kx := Kx + ((Cw - Kw) * SRW(Pi + 2)) Div $FFFF;
        End;
        If (SRW(Pi) And 4) <> 0 Then
        Begin
          Kh := MaxL(4, (Ch * SRW(Pi + 8)) Div $FFFF);
          Ky := Ky + ((Ch - Kh) * SRW(Pi + 4)) Div $FFFF;
        End;
        If (SRW(Pi) And 1) <> 0 Then
        Begin
          WFill(Wi, Kx, Ky, Kx + Kw - 1, Ky + Kh - 1, Sc[S].Pens[P_BACK]);
          WBevel(Wi, Kx, Ky, Kx + Kw - 1, Ky + Kh - 1, True);
        End
        Else If SRL(G + 18) <> 0 Then
        Begin
          SWW(SRL(G + 18), Kx - X); SWW(SRL(G + 18) + 2, Ky - Y);
          DrawImageRp(R, SRL(G + 18), X, Y);
        End;
      End;
    GTYP_STR :
      Begin
        If (F And GFLG_GADGIMAGE) <> 0 Then DrawImageRp(R, SRL(G + 18), X, Y)
        Else DrawBorderRp(R, SRL(G + 18), X, Y);
        Si := SRL(G + 34);
        If Si = 0 Then Exit;
        Buf := SRL(Si);
        Dp := SRWs(Si + 12); Pos := SRWs(Si + 8);
        N := MaxL(1, W Div 8);
        If Pos < Dp Then Dp := Pos;
        If Pos >= Dp + N Then Dp := Pos - N + 1;
        If Dp < 0 Then Dp := 0;
        SWW(Si + 12, Dp);
        T := SGetZ(Buf + Dp, N);
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Sc[S].Pens[P_BACK]);
        Lx := X;
        If (SRW(G + 14) And GACT_STRINGCENTER) <> 0 Then Lx := X + (W - Length(T) * 8) Div 2
        Else If (SRW(G + 14) And GACT_STRINGRIGHT) <> 0 Then Lx := X + W - Length(T) * 8;
        WText(Wi, Lx, Y + (H - 8) Div 2, T, Sc[S].Pens[P_TEXT], Sc[S].Pens[P_BACK], True);
        If (F And GFLG_SELECTED) <> 0 Then
          WCompl(Wi, Lx + (Pos - Dp) * 8, Y + (H - 8) Div 2, Lx + (Pos - Dp) * 8 + 7, Y + (H - 8) Div 2 + 7);
      End;
  Else
    Begin
      If (F And GFLG_GADGIMAGE) <> 0 Then
      Begin
        If ((F And GFLG_SELECTED) <> 0) And ((F And 3) = GFLG_GADGHIMAGE) And (SRL(G + 22) <> 0) Then
          DrawImageRp(R, SRL(G + 22), X, Y)
        Else DrawImageRp(R, SRL(G + 18), X, Y);
      End
      Else
      Begin
        If ((F And GFLG_SELECTED) <> 0) And ((F And 3) = GFLG_GADGHIMAGE) And (SRL(G + 22) <> 0) Then
          DrawBorderRp(R, SRL(G + 22), X, Y)
        Else DrawBorderRp(R, SRL(G + 18), X, Y);
      End;
    End;
  End;
  If SRL(G + 26) <> 0 Then
  Begin
    R := WRp(Wi);
    PrintITextRp(R, SRL(G + 26), X, Y);
  End;
  If (Ty = GTYP_BOOL) And ((F And GFLG_SELECTED) <> 0) Then
  Begin
    If (F And 3) = GFLG_GADGHCOMP Then WCompl(Wi, X, Y, X + W - 1, Y + H - 1)
    Else If (F And 3) = GFLG_GADGHBOX Then
    Begin
      WCompl(Wi, X - 4, Y - 2, X + W + 3, Y - 1); WCompl(Wi, X - 4, Y + H, X + W + 3, Y + H + 1);
      WCompl(Wi, X - 4, Y, X - 1, Y + H - 1); WCompl(Wi, X + W, Y, X + W + 3, Y + H - 1);
    End;
  End;
  If (F And GFLG_DISABLED) <> 0 Then WGhost(Wi, X, Y, X + W - 1, Y + H - 1);
End;

Procedure RefreshGads(Wi, G, N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While (G <> 0) And ((N < 0) Or (K < N)) And (K < 512) Do
  Begin
    GadDraw(Wi, G);
    G := SRL(G);
    Inc(K);
  End;
End;

{ ---------------------------------------------------------- ecrans }

Var
  WbCols : Array[0..3] Of LongInt;        { couleurs des ecrans (Prefs/Palette) }
  PtrCols : Array[0..2] Of LongInt;       { couleurs du pointeur (Prefs/Pointer) }

Const
  DefPens4 : Array[0..11] Of LongInt = (0, 1, 1, 2, 1, 3, 1, 0, 2, 1, 2, 1);
  DefPens2 : Array[0..11] Of LongInt = (0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 0, 1);

Procedure ScrLink;
Var I, A, Prev : LongInt;
Begin
  Prev := 0;
  For I := ScN - 1 DownTo 0 Do
  Begin
    A := Sc[ScOrd[I]].A;
    SWL(A, Prev);
    Prev := A;
  End;
  SWL(IntBase + 60, Prev);
  If ScN > 0 Then SWL(IntBase + 56, Sc[ScOrd[0]].A) Else SWL(IntBase + 56, 0);
End;

{ enchainement des fenetres d'un ecran (de l'avant vers l'arriere) }
Procedure WinLink(S : LongInt);
Var I, Prev : LongInt;
Begin
  Prev := 0;
  For I := 0 To Sc[S].ZN - 1 Do
  Begin
    SWL(Wn[Sc[S].Z[I]].A, Prev);
    Prev := Wn[Sc[S].Z[I]].A;
  End;
  SWL(Sc[S].A + 4, Prev);
End;

{ la vue d'Intuition : l'ecran de devant }
Procedure RethinkX;
Var V, S, Vp : LongInt;
Begin
  V := IntBase + 34;
  If ScN = 0 Then
  Begin
    SWL(V, 0);
    MrgCopX(V);
    LoadViewX(V);
    Exit;
  End;
  S := ScOrd[0];
  Vp := Sc[S].Vp;
  SWL(Vp, 0);
  SWL(V, Vp);
  If Sc[S].Lace Then SWW(V + 16, 4) Else SWW(V + 16, 0);
  MrgCopX(V);
  LoadViewX(V);
End;

Function FrontScr : LongInt;
Begin
  If ScN > 0 Then FrontScr := ScOrd[0] Else FrontScr := 0;
End;

Procedure ScrToFront(S : LongInt);
Var I, K : LongInt;
Begin
  K := -1;
  For I := 0 To ScN - 1 Do If ScOrd[I] = S Then K := I;
  If K < 0 Then Exit;
  For I := K DownTo 1 Do ScOrd[I] := ScOrd[I - 1];
  ScOrd[0] := S;
  ScrLink;
  RethinkX;
End;

Procedure ScrToBack(S : LongInt);
Var I, K : LongInt;
Begin
  K := -1;
  For I := 0 To ScN - 1 Do If ScOrd[I] = S Then K := I;
  If K < 0 Then Exit;
  For I := K To ScN - 2 Do ScOrd[I] := ScOrd[I + 1];
  ScOrd[ScN - 1] := S;
  ScrLink;
  RethinkX;
End;

Type
  TNewScr = Record
    W, H, Dep, Modes, DispId, Font, Title, CustBm, Colors, Colors32, Pens : LongInt;
    Pub : String[31];
    Behind, Quiet, ShowTitle, IsWB, Prod : Boolean;
    Owner : LongInt;
  End;

Procedure NsDefaults(Var N : TNewScr);
Begin
  FillChar(N, SizeOf(N), 0);
  N.W := 640; N.H := 200; N.Dep := 2; N.ShowTitle := True; N.Owner := -1;
End;

Function OpenScrX(Var N : TNewScr) : LongInt;
Var S, I, A, Bm, Vp, Cm, Ri, Dep, C, K : LongInt;
Begin
  OpenScrX := 0;
  S := 0;
  For I := 1 To MaxScr Do If (S = 0) And (Sc[I].A = 0) Then S := I;
  If S = 0 Then Exit;
  If N.Dep < 1 Then N.Dep := 1;
  If N.Dep > 8 Then N.Dep := 8;
  If N.DispId = $39024 Then N.Prod := True;
  If N.Prod Then
  Begin
    If N.W <= 0 Then N.W := 640;
    If N.H <= 0 Then N.H := 480;
  End;
  If (N.W <= 0) Then N.W := 640;
  If (N.H <= 0) Then N.H := 200;
  If N.W > 1024 Then N.W := 1024;
  If N.H > 1024 Then N.H := 1024;
  Dep := N.Dep;
  FillChar(Sc[S], SizeOf(TScr), 0);
  A := AllocMemX(400, MEMF_PUBLIC Or MEMF_CLEAR);
  If A = 0 Then Exit;
  Sc[S].A := A; Sc[S].W := N.W; Sc[S].H := N.H; Sc[S].Dep := Dep;
  Sc[S].Prod := N.Prod; Sc[S].IsWB := N.IsWB; Sc[S].Pub := N.Pub;
  Sc[S].ShowTitle := N.ShowTitle; Sc[S].Quiet := N.Quiet;
  Sc[S].Owner := N.Owner;
  Sc[S].Hires := N.Prod Or ((N.Modes And $8000) <> 0) Or ((N.DispId And $8000) <> 0) Or (N.W >= 640);
  Sc[S].Lace := (Not N.Prod) And (((N.Modes And 4) <> 0) Or ((N.DispId And 4) <> 0) Or (N.H >= 400));
  Sc[S].BarH := 10;
  Sc[S].Font := Topaz8;
  If N.Font <> 0 Then Sc[S].Font := OpenFontX(N.Font);
  { BitMap de l'ecran }
  Bm := A + 184;
  If N.CustBm <> 0 Then
  Begin
    SCopy(N.CustBm, Bm, 40);
  End
  Else
  Begin
    SWW(Bm, ((N.W + 15) Div 16) * 2); SWW(Bm + 2, N.H); SWB(Bm + 5, Dep);
    For I := 0 To Dep - 1 Do
    Begin
      K := AllocMemX(SRW(Bm) * N.H, MEMF_CHIP Or MEMF_PUBLIC Or MEMF_CLEAR);
      If K = 0 Then Exit;
      SWL(Bm + 8 + I * 4, K);
    End;
  End;
  Sc[S].Bm := Bm;
  { RastPort de l'ecran }
  InitRpX(A + 84);
  SWL(A + 84 + 4, Bm);
  SetFontRp(A + 84, Sc[S].Font);
  Sc[S].Rp := A + 84;
  { ViewPort }
  Vp := A + 44;
  SWW(Vp + 24, N.W); SWW(Vp + 26, N.H);
  I := 0;
  If Sc[S].Hires Then I := I Or $8000;
  If Sc[S].Lace Then I := I Or 4;
  I := I Or (N.Modes And $0C00);
  SWW(Vp + 32, I);
  Ri := AllocMemX(12, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(Ri + 4, Bm);
  SWL(Vp + 36, Ri);
  Cm := GetColorMapX(MaxL(32, 1 Shl MinL(Dep, 8)));
  SWL(Vp + 4, Cm);
  Sc[S].Vp := Vp;
  VpSetProd(Vp, N.Prod);
  { couleurs }
  For I := 0 To 31 Do
  Begin
    C := ((I * 5) And 15) * $111;
    If I < 4 Then C := WbCols[I];
    If (I >= 17) And (I <= 19) Then C := PtrCols[I - 17];
    SetRGB4X(Vp, I, C);
  End;
  If Dep = 1 Then SetRGB4X(Vp, 1, $000);
  If N.Colors <> 0 Then
  Begin
    K := N.Colors;
    While (SRWs(K) >= 0) And (SRWs(K) < 256) Do
    Begin
      SetRGB4X(Vp, SRW(K), ((SRW(K + 2) And 15) Shl 8) Or ((SRW(K + 4) And 15) Shl 4) Or (SRW(K + 6) And 15));
      K := K + 8;
    End;
  End;
  If N.Colors32 <> 0 Then
  Begin
    K := N.Colors32;
    While SRW(K) <> 0 Do
    Begin
      C := SRW(K + 2);
      For I := 0 To SRW(K) - 1 Do
        SetRGB4X(Vp, C + I, ((SRL(K + 4 + I * 12) Shr 28) And 15) Shl 8 Or ((SRL(K + 8 + I * 12) Shr 28) And 15) Shl 4 Or ((SRL(K + 12 + I * 12) Shr 28) And 15));
      K := K + 4 + SRW(K) * 12;
    End;
  End;
  { stylos }
  For I := 0 To 11 Do
    If Dep >= 2 Then Sc[S].Pens[I] := DefPens4[I] Else Sc[S].Pens[I] := DefPens2[I];
  If N.Pens <> 0 Then
  Begin
    I := 0;
    While (I < 12) And (SRWs(N.Pens + I * 2) <> -1) Do
    Begin
      Sc[S].Pens[I] := SRW(N.Pens + I * 2);
      Inc(I);
    End;
  End;
  { champs de la structure Screen }
  SWW(A + 8, 0); SWW(A + 10, 0); SWW(A + 12, N.W); SWW(A + 14, N.H);
  SWW(A + 20, $F);
  If N.IsWB Then SWW(A + 20, 1);
  If N.CustBm <> 0 Then SWW(A + 20, SRW(A + 20) Or $40);
  SWL(A + 22, N.Title); SWL(A + 26, N.Title);
  SWB(A + 30, Sc[S].BarH); SWB(A + 31, 1); SWB(A + 32, 5);
  SWB(A + 33, 2); SWB(A + 34, 4);
  SWB(A + 35, Sc[S].BarH + 1 - 0); SWB(A + 36, 4); SWB(A + 37, 4); SWB(A + 38, 2);
  SWB(A + 35, 11);
  { TextAttr de la police }
  SWL(A + 350, SRL(Sc[S].Font + 10)); SWW(A + 354, SRW(Sc[S].Font + 20));
  SWL(A + 40, A + 350);
  SWB(A + 330, Sc[S].Pens[P_DETAIL]); SWB(A + 331, Sc[S].Pens[P_BLOCK]);
  { DrawInfo }
  K := AllocMemX(64 + 32, MEMF_PUBLIC Or MEMF_CLEAR);
  SWW(K, 2); SWW(K + 2, 12); SWL(K + 4, K + 64); SWL(K + 8, Sc[S].Font);
  SWW(K + 12, Dep); SWW(K + 14, 44); SWW(K + 16, 44); SWL(K + 18, 1);
  For I := 0 To 11 Do SWW(K + 64 + I * 2, Sc[S].Pens[I]);
  SWW(K + 64 + 24, $FFFF);
  Sc[S].Dri := K;
  { barre de titre et carte }
  Sc[S].BarBm := AllocBitMapX(N.W, Sc[S].BarH + 1, Dep, 0);
  Sc[S].Own := BigMem(N.W * N.H + 16);
  Sc[S].ZN := 0;
  OwnBuild(S);
  DFill(Bm, 0, 0, N.W - 1, N.H - 1, Sc[S].Pens[P_BACK]);
  If Sc[S].ShowTitle Then
  Begin
    DrawBar(S);
    Composite(S, 0, 0, N.W - 1, Sc[S].BarH);
  End;
  { ordre des ecrans }
  If N.Behind Then
  Begin
    ScOrd[ScN] := S;
  End
  Else
  Begin
    For I := ScN DownTo 1 Do ScOrd[I] := ScOrd[I - 1];
    ScOrd[0] := S;
  End;
  Inc(ScN);
  ScrLink;
  RethinkX;
  OpenScrX := S;
End;

{ ---------------------------------------------------------- pointeur }

Const
  { fleche originale : 0 transparent, 1..3 couleurs 17..19 }
  PtrArrow : Array[0..10] Of String[11] = (
    '31.........',
    '3221.......',
    '.32221.....',
    '.3222221...',
    '..32222221.',
    '..3222111..',
    '...322.....',
    '...3.32....',
    '....3..32..',
    '.........32',
    '..........3');
  PtrBusy : Array[0..15] Of String[16] = (
    '.....333333.....',
    '...33222222.....',
    '..3222222223....',
    '.322221222223...',
    '.322221222223...',
    '32222212222223..',
    '32222211112223..',
    '32222222222223..',
    '.32222222222231.',
    '.32222222222231.',
    '..3222222223311.',
    '...332222231111.',
    '.....3333331111.',
    '...............1',
    '................',
    '................');

Procedure PtrSetImage(Busy : Boolean);
Var Y, X, A, B, C, H : LongInt; L : String;
Begin
  If Busy Then H := 16 Else H := 11;
  For Y := 0 To H - 1 Do
  Begin
    A := 0; B := 0;
    If Busy Then L := PtrBusy[Y] Else L := PtrArrow[Y];
    For X := 1 To Length(L) Do
    Begin
      If L[X] = '.' Then C := 0 Else C := Ord(L[X]) - 48;
      If (C And 1) <> 0 Then A := A Or ($8000 Shr (X - 1));
      If (C And 2) <> 0 Then B := B Or ($8000 Shr (X - 1));
    End;
    SWW(PtrSpr + 4 + Y * 4, A); SWW(PtrSpr + 6 + Y * 4, B);
  End;
  SWL(PtrSpr + 4 + H * 4, 0);
  PtrDefH := H;
  PtrCur := 0;
End;

Procedure PtrCustom(D, H : LongInt);
Var Y : LongInt;
Begin
  If H > 60 Then H := 60;
  For Y := 0 To H - 1 Do SWL(PtrSpr + 4 + Y * 4, SRL(D + 4 + Y * 4));
  SWL(PtrSpr + 4 + H * 4, 0);
  PtrDefH := H;
  PtrCur := D;
End;

Var
  PtrOx, PtrOy : LongInt;
  PtrWant : LongInt;          { -1 fleche, -2 montre, sinon fenetre }

Procedure PtrUpdate;
Var S, Y0, Hs, X, Y, Vs, Ve, Hx, Wi : LongInt;
Begin
  { image voulue }
  Wi := ActW;
  If (Wi > 0) And Wn[Wi].Used And (Wn[Wi].PtrD <> 0) Then
  Begin
    If PtrCur <> Wn[Wi].PtrD Then PtrCustom(Wn[Wi].PtrD, Wn[Wi].PtrH);
    PtrOx := Wn[Wi].PtrX; PtrOy := Wn[Wi].PtrY;
  End
  Else If (Wi > 0) And Wn[Wi].Used And Wn[Wi].Busy Then
  Begin
    If PtrCur <> -2 Then Begin PtrSetImage(True); PtrCur := -2; End;
    PtrOx := -7; PtrOy := -7;
  End
  Else
  Begin
    If PtrCur <> 0 Then PtrSetImage(False);
    PtrOx := 0; PtrOy := 0;
  End;
  S := FrontScr;
  If S = 0 Then Exit;
  Y0 := Sc[S].DispY0; Hs := Sc[S].DispHs;
  X := MouX + PtrOx; Y := MouY + PtrOy;
  If Sc[S].Hires Then Hx := Hs - 1 + X Div 2 Else Hx := Hs - 1 + X;
  If Sc[S].Lace Then Vs := Y0 + Y Div 2 Else Vs := Y0 + Y;
  Ve := Vs + PtrDefH;
  SWW(PtrSpr, ((Vs And $FF) Shl 8) Or ((Hx Shr 1) And $FF));
  SWW(PtrSpr + 2, ((Ve And $FF) Shl 8) Or ((Vs Shr 6) And 4) Or ((Ve Shr 7) And 2) Or (Hx And 1) Or ((Vs Shr 3) And $40) Or ((Ve Shr 4) And $20));
End;

{ position de l'ecran dans le balayage (comme CopVp) }
Procedure ScrDispPos(S : LongInt);
Var W, Ox, Oy, Hs, Ds, Y0 : LongInt;
Begin
  W := Sc[S].W; Ox := SRWs(Sc[S].Vp + 28); Oy := SRWs(Sc[S].Vp + 30);
  If Sc[S].Prod Then Y0 := 44 + Oy Else Y0 := $2C + Oy;
  If Y0 < 20 Then Y0 := 20;
  If Sc[S].Hires Then
  Begin
    Hs := $81 + Ox Div 2 - (W - 640) Div 4;
    If Hs < $3D Then Hs := $3D;
    Ds := ((Hs - 9) Div 2) And $FC;
    If Ds < $18 Then Ds := $18;
    Hs := Ds * 2 + 9;
  End
  Else
  Begin
    Hs := $81 + Ox - (W - 320) Div 2;
    If Hs < $3D Then Hs := $3D;
    Ds := ((Hs - 17) Div 2) And $F8;
    If Ds < $18 Then Ds := $18;
    Hs := Ds * 2 + 17;
  End;
  Sc[S].DispY0 := Y0; Sc[S].DispHs := Hs;
End;

{ point de la sortie (640 x 480) -> point de l'ecran de devant }
Procedure OutToScr(Hx, Hy : LongInt; Var X, Y : LongInt);
Var S, Line, Lores : LongInt;
Begin
  S := FrontScr;
  X := Hx; Y := Hy;
  If S = 0 Then Exit;
  ScrDispPos(S);
  Line := VisFirst + (Hy * VisCount) Div 480;
  Lores := Hx Div 2 + 129;
  If BeamMode = 2 Then Lores := Hx Div 2 + 129;
  If Sc[S].Hires Then X := (Lores - Sc[S].DispHs) * 2 + (Hx And 1) Else X := Lores - Sc[S].DispHs;
  If Sc[S].Lace Then Y := (Line - Sc[S].DispY0) * 2 + ((Hy * VisCount * 2) Div 480) And 1
  Else Y := Line - Sc[S].DispY0;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  If X >= Sc[S].W Then X := Sc[S].W - 1;
  If Y >= Sc[S].H Then Y := Sc[S].H - 1;
End;

{ ---------------------------------------------------------- messages IDCMP }

Procedure HEvPush(App, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Begin
  If HEvN >= 128 Then Exit;
  HEv[HEvN].App := App; HEv[HEvN].Wi := Wi; HEv[HEvN].Cls := Cls;
  HEv[HEvN].Code := Code; HEv[HEvN].Qual := Qu; HEv[HEvN].IAdr := IAdr;
  HEv[HEvN].Mx := Mx; HEv[HEvN].My := My;
  Inc(HEvN);
End;

Procedure ReqEvent(Wi, Cls, Code, IAdr : LongInt); Forward;

{ secondes depuis le 1er janvier 1978 }
Function AmigaSecs : LongInt;
Var D, M, T : LongInt;
Begin
  NowStamp(D, M, T);
  AmigaSecs := D * 86400 + M * 60 + T Div 50;
End;

Procedure IdcmpSend(Wi, Cls, Code, Qu, IAdr : LongInt);
Var M, P, Sec, Mic, T, Mx, My : LongInt;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  If Wn[Wi].Kind = 1 Then
  Begin
    ReqEvent(Wi, Cls, Code, IAdr);
    Exit;
  End;
  Mx := MouX - Wn[Wi].X; My := MouY - Wn[Wi].Y;
  If Wn[Wi].App > 0 Then
  Begin
    HEvPush(Wn[Wi].App, Wi, Cls, Code, Qu, IAdr, Mx, My);
    Exit;
  End;
  If (Wn[Wi].Idcmp And Cls) = 0 Then Exit;
  P := SRL(Wn[Wi].A + 86);
  If P = 0 Then Exit;
  If (Cls = IDCMP_MOUSEMOVE) And (Wn[Wi].Pending > 6) Then Exit;
  If (Cls = IDCMP_INTUITICKS) And (Wn[Wi].Pending > 1) Then Exit;
  If Wn[Wi].Pending > 200 Then Exit;
  M := AllocMemX(56, MEMF_PUBLIC Or MEMF_CLEAR);
  If M = 0 Then Exit;
  SWB(M + 8, 5);
  SWL(M + 14, IReplyPort); SWW(M + 18, 52);
  SWL(M + 20, Cls); SWW(M + 24, Code); SWW(M + 26, Qu Or Qual); SWL(M + 28, IAdr);
  If Cls = IDCMP_DELTAMOVE Then
  Begin
    SWW(M + 32, 0); SWW(M + 34, 0);
  End
  Else
  Begin
    SWW(M + 32, Mx); SWW(M + 34, My);
  End;
  Sec := AmigaSecs;
  Mic := (NowMs Mod 1000) * 1000;
  T := 0;
  SWL(M + 36, Sec); SWL(M + 40, Mic);
  SWL(M + 44, Wn[Wi].A);
  Inc(Wn[Wi].Pending);
  PutMsgX(P, M, 5);
  If T = 0 Then ;
End;

Procedure IntuiReplied(M : LongInt);
Var Wi : LongInt;
Begin
  Wi := WinOf(SRL(M + 44));
  If (Wi > 0) And (Wn[Wi].Pending > 0) Then Dec(Wn[Wi].Pending);
  FreeMemX(M, 56);
End;

{ ---------------------------------------------------------- fenetres }

Type
  TNewWin = Record
    L, T, W, H, DPen, BPen, Idcmp, Flags, Gads, Title, Scr, MinW, MinH, MaxW, MaxH : LongInt;
    STitle, InnerW, InnerH, Zoom, App, Kind : LongInt;
    AutoAdj : Boolean;
  End;

Procedure NwDefaults(Var N : TNewWin);
Begin
  FillChar(N, SizeOf(N), 0);
  N.W := 200; N.H := 100; N.DPen := -1; N.BPen := -1;
  N.MinW := 40; N.MinH := 20; N.MaxW := 4096; N.MaxH := 4096;
End;

Procedure ZPut(S, Wi : LongInt; Front : Boolean);
Var I, K : LongInt;
Begin
  If Sc[S].ZN >= MaxWin Then Exit;
  If Front Then
  Begin
    Sc[S].Z[Sc[S].ZN] := Wi;
    Inc(Sc[S].ZN);
  End
  Else
  Begin
    For I := Sc[S].ZN DownTo 1 Do Sc[S].Z[I] := Sc[S].Z[I - 1];
    Sc[S].Z[0] := Wi;
    Inc(Sc[S].ZN);
  End;
  If K = 0 Then ;
End;

Procedure ZDel(S, Wi : LongInt);
Var I, K : LongInt;
Begin
  K := 0;
  For I := 0 To Sc[S].ZN - 1 Do
    If Sc[S].Z[I] <> Wi Then
    Begin
      Sc[S].Z[K] := Sc[S].Z[I];
      Inc(K);
    End;
  Sc[S].ZN := K;
End;

{ RastPort et couches de la fenetre selon sa taille }
Procedure WinLayers(Wi : LongInt);
Var A, R, L, B, W, H : LongInt;
Begin
  A := Wn[Wi].A; W := Wn[Wi].W; H := Wn[Wi].H;
  LayFree(A + WO_LAY); LayFree(A + WO_BLAY); LayFree(A + WO_ILAY);
  R := A + WO_RP; L := A + WO_LAY;
  SWL(R + 4, Wn[Wi].Bm); SWL(R, L);
  SWL(L + 12, R); SWL(L + 40, A);
  If Wn[Wi].Gzz Then
  Begin
    SWW(L + 16, Wn[Wi].X + Wn[Wi].Bl); SWW(L + 18, Wn[Wi].Y + Wn[Wi].Bt);
    SWW(L + 20, Wn[Wi].X + W - Wn[Wi].Br - 1); SWW(L + 22, Wn[Wi].Y + H - Wn[Wi].Bb - 1);
    LayNew(L, Wn[Wi].Bl, Wn[Wi].Bt, Wn[Wi].Bl, Wn[Wi].Bt, W - Wn[Wi].Br - 1, H - Wn[Wi].Bb - 1, Wi);
    B := A + WO_BRP;
    SWL(B + 4, Wn[Wi].Bm); SWL(B, A + WO_BLAY);
    SWL(A + WO_BLAY + 12, B); SWL(A + WO_BLAY + 40, A);
    SWW(A + WO_BLAY + 16, Wn[Wi].X); SWW(A + WO_BLAY + 18, Wn[Wi].Y);
    SWW(A + WO_BLAY + 20, Wn[Wi].X + W - 1); SWW(A + WO_BLAY + 22, Wn[Wi].Y + H - 1);
    LayNew(A + WO_BLAY, 0, 0, 0, 0, W - 1, H - 1, Wi);
    SWL(A + 58, B);
  End
  Else
  Begin
    SWW(L + 16, Wn[Wi].X); SWW(L + 18, Wn[Wi].Y);
    SWW(L + 20, Wn[Wi].X + W - 1); SWW(L + 22, Wn[Wi].Y + H - 1);
    LayNew(L, 0, 0, 0, 0, W - 1, H - 1, Wi);
    SWL(A + 58, 0);
  End;
  R := A + WO_IRP;
  SWL(R + 4, Wn[Wi].Bm); SWL(R, A + WO_ILAY);
  LayNew(A + WO_ILAY, 0, 0, 0, 0, W - 1, H - 1, Wi);
  { champs publics de la fenetre }
  SWW(A + 4, Wn[Wi].X); SWW(A + 6, Wn[Wi].Y); SWW(A + 8, W); SWW(A + 10, H);
  SWB(A + 54, Wn[Wi].Bl); SWB(A + 55, Wn[Wi].Bt); SWB(A + 56, Wn[Wi].Br); SWB(A + 57, Wn[Wi].Bb);
  SWW(A + 112, W - Wn[Wi].Bl - Wn[Wi].Br); SWW(A + 114, H - Wn[Wi].Bt - Wn[Wi].Bb);
End;

Procedure WinRedrawAll(Wi : LongInt);
Var S : LongInt;
Begin
  S := Wn[Wi].S;
  WFill(Wi, 0, 0, Wn[Wi].W - 1, Wn[Wi].H - 1, Sc[S].Pens[P_BACK]);
  DrawFrame(Wi);
  RefreshGads(Wi, SRL(Wn[Wi].A + 62), -1);
End;

Procedure ActivateWin(Wi : LongInt);
Var Old, S : LongInt;
Begin
  If (Wi > 0) And Not Wn[Wi].Used Then Wi := 0;
  Old := ActW;
  If Old = Wi Then Exit;
  ActW := Wi;
  If (Old > 0) And Wn[Old].Used Then
  Begin
    SWL(Wn[Old].A + 24, SRL(Wn[Old].A + 24) And Not WFLG_WINDOWACTIVE);
    DrawFrame(Old);
    IdcmpSend(Old, IDCMP_INACTIVEWINDOW, 0, 0, 0);
    S := Wn[Old].S;
    If Sc[S].ShowTitle And ((Wi = 0) Or (Wn[Wi].S <> S)) Then BarRefresh(S);
  End;
  If Wi > 0 Then
  Begin
    SWL(Wn[Wi].A + 24, SRL(Wn[Wi].A + 24) Or WFLG_WINDOWACTIVE);
    DrawFrame(Wi);
    IdcmpSend(Wi, IDCMP_ACTIVEWINDOW, 0, 0, 0);
    SWL(IntBase + 52, Wn[Wi].A);
    BarRefresh(Wn[Wi].S);
  End
  Else SWL(IntBase + 52, 0);
End;

Function OpenWinX(Var N : TNewWin) : LongInt;
Var Wi, I, S, A, Bl, Bt, Br, Bb, Fl, W, H, X, Y, P, Sg, Bm : LongInt;
Begin
  OpenWinX := 0;
  S := ScrOf(N.Scr);
  If S = 0 Then S := WbScr;
  If (S = 0) Or (Sc[S].A = 0) Then Exit;
  Wi := 0;
  For I := 1 To MaxWin - 1 Do If (Wi = 0) And Not Wn[I].Used Then Wi := I;
  If Wi = 0 Then Exit;
  Fl := N.Flags;
  { bordures }
  If (Fl And WFLG_BORDERLESS) <> 0 Then
  Begin
    Bl := 0; Bt := 0; Br := 0; Bb := 0;
    If (N.Title <> 0) Or ((Fl And (WFLG_DRAGBAR Or WFLG_DEPTHGADGET Or WFLG_CLOSEGADGET)) <> 0) Then Bt := 11;
  End
  Else
  Begin
    Bl := 4; Br := 4; Bb := 2; Bt := 2;
    If (N.Title <> 0) Or ((Fl And (WFLG_DRAGBAR Or WFLG_DEPTHGADGET Or WFLG_CLOSEGADGET Or WFLG_HASZOOM)) <> 0) Then
      Bt := FontH(Sc[S].Font) + 3;
    If (Fl And WFLG_SIZEGADGET) <> 0 Then
    Begin
      If ((Fl And WFLG_SIZEBBOTTOM) = 0) Or ((Fl And WFLG_SIZEBRIGHT) <> 0) Then Br := 18;
      If ((Fl And WFLG_SIZEBRIGHT) = 0) Or ((Fl And WFLG_SIZEBBOTTOM) <> 0) Then Bb := 10;
    End;
  End;
  W := N.W; H := N.H;
  If N.InnerW > 0 Then W := N.InnerW + Bl + Br;
  If N.InnerH > 0 Then H := N.InnerH + Bt + Bb;
  If W <= 0 Then W := Sc[S].W;
  If H <= 0 Then H := Sc[S].H;
  If W > Sc[S].W Then W := Sc[S].W;
  If H > Sc[S].H Then H := Sc[S].H;
  If W < Bl + Br + 1 Then W := Bl + Br + 1;
  If H < Bt + Bb + 1 Then H := Bt + Bb + 1;
  X := N.L; Y := N.T;
  If X + W > Sc[S].W Then X := Sc[S].W - W;
  If Y + H > Sc[S].H Then Y := Sc[S].H - H;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  A := AllocMemX(WO_SIZE, MEMF_PUBLIC Or MEMF_CLEAR);
  If A = 0 Then Exit;
  Bm := AllocBitMapX(W, H, Sc[S].Dep, 0);
  If Bm = 0 Then
  Begin
    FreeMemX(A, WO_SIZE);
    Exit;
  End;
  FillChar(Wn[Wi], SizeOf(TWin), 0);
  Wn[Wi].Used := True; Wn[Wi].A := A; Wn[Wi].S := S; Wn[Wi].Bm := Bm;
  Wn[Wi].X := X; Wn[Wi].Y := Y; Wn[Wi].W := W; Wn[Wi].H := H;
  Wn[Wi].Bl := Bl; Wn[Wi].Bt := Bt; Wn[Wi].Br := Br; Wn[Wi].Bb := Bb;
  Wn[Wi].Flags := Fl; Wn[Wi].Idcmp := N.Idcmp; Wn[Wi].App := N.App; Wn[Wi].Kind := N.Kind;
  Wn[Wi].Gzz := (Fl And WFLG_GIMMEZEROZERO) <> 0;
  Wn[Wi].DX1 := 99999; Wn[Wi].DY1 := 99999; Wn[Wi].DX2 := -1; Wn[Wi].DY2 := -1;
  Wn[Wi].MinW := MaxL(N.MinW, Bl + Br + 40); Wn[Wi].MinH := MaxL(N.MinH, Bt + Bb + 10);
  If N.MinW = 0 Then Wn[Wi].MinW := W;
  If N.MinH = 0 Then Wn[Wi].MinH := H;
  If Wn[Wi].MinW > W Then Wn[Wi].MinW := W;
  If Wn[Wi].MinH > H Then Wn[Wi].MinH := H;
  Wn[Wi].MaxW := N.MaxW; Wn[Wi].MaxH := N.MaxH;
  If (Wn[Wi].MaxW <= 0) Or (Wn[Wi].MaxW > Sc[S].W) Then Wn[Wi].MaxW := Sc[S].W;
  If (Wn[Wi].MaxH <= 0) Or (Wn[Wi].MaxH > Sc[S].H) Then Wn[Wi].MaxH := Sc[S].H;
  If N.MaxW = 0 Then Wn[Wi].MaxW := W;
  If N.MaxH = 0 Then Wn[Wi].MaxH := H;
  If Wn[Wi].MaxW < W Then Wn[Wi].MaxW := W;
  If Wn[Wi].MaxH < H Then Wn[Wi].MaxH := H;
  { zoom }
  If N.Zoom <> 0 Then
  Begin
    Wn[Wi].ZX := SRWs(N.Zoom); Wn[Wi].ZY := SRWs(N.Zoom + 2);
    Wn[Wi].ZW := SRWs(N.Zoom + 4); Wn[Wi].ZH := SRWs(N.Zoom + 6);
    Fl := Fl Or WFLG_HASZOOM;
    Wn[Wi].Flags := Fl;
  End
  Else If (Fl And WFLG_SIZEGADGET) <> 0 Then
  Begin
    Wn[Wi].ZX := X; Wn[Wi].ZY := Y; Wn[Wi].ZW := Wn[Wi].MinW; Wn[Wi].ZH := Wn[Wi].MinH;
  End;
  { structure Window }
  SWW(A + 16, Wn[Wi].MinW); SWW(A + 18, Wn[Wi].MinH);
  SWW(A + 20, Wn[Wi].MaxW); SWW(A + 22, Wn[Wi].MaxH);
  SWL(A + 24, Fl And Not WFLG_WINDOWACTIVE);
  SWL(A + 32, N.Title);
  SWL(A + 46, Sc[S].A);
  SWL(A + 50, A + WO_RP);
  SWL(A + 62, N.Gads);
  SWB(A + 78, 0);
  SWL(A + 82, N.Idcmp);
  If N.DPen < 0 Then N.DPen := Sc[S].Pens[P_DETAIL];
  If N.BPen < 0 Then N.BPen := Sc[S].Pens[P_BLOCK];
  SWB(A + 98, N.DPen); SWB(A + 99, N.BPen);
  SWL(A + 104, N.STitle);
  SWL(A + 124, A + WO_LAY);
  SWL(A + 128, Sc[S].Font);
  SWL(A + 90, IReplyPort);
  InitRpX(A + WO_RP); InitRpX(A + WO_BRP); InitRpX(A + WO_IRP);
  SetFontRp(A + WO_RP, Sc[S].Font); SetFontRp(A + WO_BRP, Sc[S].Font);
  SetFontRp(A + WO_IRP, Topaz8);
  WinLayers(Wi);
  { port IDCMP }
  If (N.Idcmp <> 0) And (N.App = 0) And (CurTaskAdr <> 0) Then
  Begin
    Sg := AllocSignalX(CurTaskAdr, -1);
    If Sg >= 0 Then
    Begin
      P := NewPortX(Sg, CurTaskAdr);
      SWL(A + 86, P);
      Wn[Wi].OwnPort := True;
    End;
  End;
  Wn[Wi].Task := CurTaskAdr;
  { ordre }
  If (Fl And WFLG_BACKDROP) <> 0 Then ZPut(S, Wi, False) Else ZPut(S, Wi, True);
  WinLink(S);
  OwnBuild(S);
  WinRedrawAll(Wi);
  CompositeWin(Wi);
  Wn[Wi].DX1 := 99999; Wn[Wi].DY1 := 99999; Wn[Wi].DX2 := -1; Wn[Wi].DY2 := -1;
  If (Fl And WFLG_ACTIVATE) <> 0 Then ActivateWin(Wi);
  OpenWinX := Wi;
End;

Procedure CloseWinX(Wi : LongInt);
Var S, A, P, M, Nx, Sg : LongInt;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S; A := Wn[Wi].A;
  If ActW = Wi Then
  Begin
    ActW := 0;
    SWL(IntBase + 52, 0);
  End;
  { messages en attente de cette fenetre }
  P := SRL(A + 86);
  If P <> 0 Then
  Begin
    M := SRL(P + 20);
    While (M <> 0) And (SRL(M) <> 0) Do
    Begin
      Nx := SRL(M);
      If (SRL(M + 14) = IReplyPort) And (SRL(M + 44) = A) Then
      Begin
        RemoveL(M);
        FreeMemX(M, 56);
      End;
      M := Nx;
    End;
    If Wn[Wi].OwnPort Then
    Begin
      Sg := SRB(P + 15);
      If SRL(P + 16) <> 0 Then SWL(SRL(P + 16) + 18, SRL(SRL(P + 16) + 18) And Not (1 Shl Sg));
      FreeMemX(P, 34);
    End;
  End;
  LayFree(A + WO_LAY); LayFree(A + WO_BLAY); LayFree(A + WO_ILAY);
  ZDel(S, Wi);
  WinLink(S);
  Wn[Wi].Used := False;
  OwnBuild(S);
  Composite(S, Wn[Wi].X, Wn[Wi].Y, Wn[Wi].X + Wn[Wi].W - 1, Wn[Wi].Y + Wn[Wi].H - 1);
  FreeBitMapX(Wn[Wi].Bm);
  FreeMemX(A, WO_SIZE);
  Wn[Wi].A := 0;
  If Sc[S].ShowTitle Then BarRefresh(S);
End;

{ deplacement et taille }
Procedure ChangeWin(Wi, X, Y, W, H : LongInt);
Var S, Ox, Oy, Ow, Oh, Nb, Ob, Cw, Ch : LongInt;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  If W < Wn[Wi].Bl + Wn[Wi].Br + 1 Then W := Wn[Wi].Bl + Wn[Wi].Br + 1;
  If H < Wn[Wi].Bt + Wn[Wi].Bb + 1 Then H := Wn[Wi].Bt + Wn[Wi].Bb + 1;
  If W > Sc[S].W Then W := Sc[S].W;
  If H > Sc[S].H Then H := Sc[S].H;
  If X + W > Sc[S].W Then X := Sc[S].W - W;
  If Y + H > Sc[S].H Then Y := Sc[S].H - H;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Ox := Wn[Wi].X; Oy := Wn[Wi].Y; Ow := Wn[Wi].W; Oh := Wn[Wi].H;
  If (X = Ox) And (Y = Oy) And (W = Ow) And (H = Oh) Then Exit;
  If (W <> Ow) Or (H <> Oh) Then
  Begin
    Nb := AllocBitMapX(W, H, Sc[S].Dep, 0);
    If Nb = 0 Then Exit;
    Ob := Wn[Wi].Bm;
    Cw := MinL(W, Ow) - Wn[Wi].Br; Ch := MinL(H, Oh) - Wn[Wi].Bb;
    If (Cw > 0) And (Ch > 0) Then BitBlt(Ob, 0, 0, Nb, 0, 0, Cw, Ch, $C0, $FF, 0, 0);
    Wn[Wi].Bm := Nb;
    FreeBitMapX(Ob);
  End;
  Wn[Wi].X := X; Wn[Wi].Y := Y; Wn[Wi].W := W; Wn[Wi].H := H;
  WinLayers(Wi);
  If (W <> Ow) Or (H <> Oh) Then
  Begin
    { fond des parties nouvelles, cadre et gadgets }
    If W > Ow Then WFill(Wi, Ow - Wn[Wi].Br, 0, W - 1, H - 1, Sc[S].Pens[P_BACK]);
    If H > Oh Then WFill(Wi, 0, Oh - Wn[Wi].Bb, W - 1, H - 1, Sc[S].Pens[P_BACK]);
    If W < Ow Then WFill(Wi, W - Wn[Wi].Br, 0, W - 1, H - 1, Sc[S].Pens[P_BACK]);
    If H < Oh Then WFill(Wi, 0, H - Wn[Wi].Bb, W - 1, H - 1, Sc[S].Pens[P_BACK]);
    DrawFrame(Wi);
    RefreshGads(Wi, SRL(Wn[Wi].A + 62), -1);
  End;
  OwnBuild(S);
  Composite(S, Ox, Oy, Ox + Ow - 1, Oy + Oh - 1);
  CompositeWin(Wi);
  Wn[Wi].DX1 := 99999; Wn[Wi].DY1 := 99999; Wn[Wi].DX2 := -1; Wn[Wi].DY2 := -1;
  If (W <> Ow) Or (H <> Oh) Then
  Begin
    IdcmpSend(Wi, IDCMP_NEWSIZE, 0, 0, 0);
    IdcmpSend(Wi, IDCMP_REFRESHWINDOW, 0, 0, 0);
  End;
  IdcmpSend(Wi, IDCMP_CHANGEWINDOW, 0, 0, 0);
  If Sc[S].ShowTitle And (Oy <= Sc[S].BarH) Then BarRefresh(S);
End;

Procedure WinToFront(Wi : LongInt);
Var S : LongInt;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  ZDel(S, Wi);
  If (Wn[Wi].Flags And WFLG_BACKDROP) <> 0 Then ZPut(S, Wi, False) Else ZPut(S, Wi, True);
  WinLink(S);
  OwnBuild(S);
  CompositeWin(Wi);
End;

Procedure WinToBack(Wi : LongInt);
Var S, I, K : LongInt;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  ZDel(S, Wi);
  { derriere les autres, mais devant les fenetres de fond }
  K := 0;
  If (Wn[Wi].Flags And WFLG_BACKDROP) = 0 Then
    For I := 0 To Sc[S].ZN - 1 Do
      If (Wn[Sc[S].Z[I]].Flags And WFLG_BACKDROP) <> 0 Then K := I + 1;
  For I := Sc[S].ZN DownTo K + 1 Do Sc[S].Z[I] := Sc[S].Z[I - 1];
  Sc[S].Z[K] := Wi;
  Inc(Sc[S].ZN);
  WinLink(S);
  OwnBuild(S);
  CompositeWin(Wi);
End;

Function WinIsTop(Wi : LongInt) : Boolean;
Var S : LongInt;
Begin
  S := Wn[Wi].S;
  WinIsTop := (Sc[S].ZN > 0) And (Sc[S].Z[Sc[S].ZN - 1] = Wi);
End;

Procedure CloseScrX(S : LongInt);
Var I, K, Dep, Sz : LongInt;
Begin
  If (S < 1) Or (Sc[S].A = 0) Then Exit;
  For I := 1 To MaxWin - 1 Do
    If Wn[I].Used And (Wn[I].S = S) Then CloseWinX(I);
  K := 0;
  For I := 0 To ScN - 1 Do
    If ScOrd[I] <> S Then
    Begin
      ScOrd[K] := ScOrd[I];
      Inc(K);
    End;
  ScN := K;
  VpSetProd(Sc[S].Vp, False);
  Dep := Sc[S].Dep;
  Sz := SRW(Sc[S].Bm) * Sc[S].H;
  { les plans de l'image (sauf image fournie par le programme) }
  For I := 0 To Dep - 1 Do
    If (SRL(Sc[S].Bm + 8 + I * 4) <> 0) And (TypeOfMemX(SRL(Sc[S].Bm + 8 + I * 4)) <> 0) And ((SRW(Sc[S].A + 20) And $40) = 0) Then
      FreeMemX(SRL(Sc[S].Bm + 8 + I * 4), Sz);
  FreeBitMapX(Sc[S].BarBm);
  If Sc[S].Own <> Nil Then BigFree(Sc[S].Own, Sc[S].W * Sc[S].H + 16);
  Sc[S].Own := Nil;
  FreeMemX(Sc[S].A, 400);
  Sc[S].A := 0;
  If WbScr = S Then WbScr := 0;
  ScrLink;
  RethinkX;
  If ScN > 0 Then
  Begin
    { fenetre active : la premiere de l'ecran de devant }
    If (ActW = 0) Then
    Begin
      K := FrontScr;
      If Sc[K].ZN > 0 Then ActivateWin(Sc[K].Z[Sc[K].ZN - 1]);
    End;
  End;
End;

{ ---------------------------------------------------------- requetes (EasyRequest) }

Const
  MaxReq = 16;
  REQ_DONE = $7FFF0001;              { classe d'evenement de l'hote : requete finie }

Type
  TReq = Record
    Used, Done, Built : Boolean;
    Wi, Res, T, App, Mem, MemSz, NB : LongInt;
  End;

Var
  Rq : Array[1..MaxReq] Of TReq;
  KeyPrev : LongInt;

Function InputHandlers(Cls, Code, Qu, X, Y : LongInt) : Boolean; Forward;
Function ConKeyHook(Wi, Raw, Up, Ch : LongInt) : Boolean; Forward;
Function GtCode(G, Gi : LongInt) : LongInt; Forward;
Function GtClickX(Wi, G, Gi, Mx, My : LongInt; Var Code, Cls : LongInt) : Boolean; Forward;

{ bordure en relief pour un gadget (W x H) ; Mem : zone allouee }
Procedure MakeBevel(Mem, W, H : LongInt; Up : Boolean; Shine, Shadow : LongInt);
Var B1, B2, A, C : LongInt;
Begin
  If Not Up Then Begin C := Shine; Shine := Shadow; Shadow := C; End;
  B1 := Mem; B2 := Mem + 16; A := Mem + 32;
  SFill(Mem, 32, 0);
  SWB(B1 + 4, Shine); SWB(B1 + 6, JAM1); SWB(B1 + 7, 5); SWL(B1 + 8, A); SWL(B1 + 12, B2);
  SWB(B2 + 4, Shadow); SWB(B2 + 6, JAM1); SWB(B2 + 7, 5); SWL(B2 + 8, A + 20);
  { clair : bas-gauche -> haut-gauche -> haut-droite }
  SWW(A, 0); SWW(A + 2, H - 1); SWW(A + 4, 0); SWW(A + 6, 0); SWW(A + 8, W - 1); SWW(A + 10, 0);
  SWW(A + 12, 1); SWW(A + 14, 0); SWW(A + 16, 1); SWW(A + 18, H - 2);
  { sombre : bas-gauche -> bas-droite -> haut-droite }
  SWW(A + 20, 1); SWW(A + 22, H - 1); SWW(A + 24, W - 1); SWW(A + 26, H - 1); SWW(A + 28, W - 1); SWW(A + 30, 0);
  SWW(A + 32, W - 2); SWW(A + 34, 1); SWW(A + 36, W - 2); SWW(A + 38, H - 1);
End;
{ taille : 72 octets }

Function ReqWin(Wi : LongInt) : LongInt;
Var I : LongInt;
Begin
  ReqWin := 0;
  For I := 1 To MaxReq Do
    If Rq[I].Used And (Rq[I].Wi = Wi) Then ReqWin := I;
End;

{ ouvre une requete : Body (lignes separees par #10), Gads (separes par '|') }
Function EasyOpen(S : LongInt; Title, Body, Gads : String; App, T : LongInt) : LongInt;
Var R, I, K, N, NL, MaxL0, W, H, Bw, Tot, X, Gx, Mem, G, Bt, Y : LongInt;
  Lines : Array[0..19] Of String[80];
  Bn : Array[0..9] Of String[40];
  Nw : TNewWin; P : String;
Begin
  EasyOpen := 0;
  If (S < 1) Or (Sc[S].A = 0) Then S := WbScr;
  If S = 0 Then Exit;
  R := 0;
  For I := 1 To MaxReq Do If (R = 0) And Not Rq[I].Used Then R := I;
  If R = 0 Then Exit;
  { lignes du texte }
  NL := 0; P := '';
  For I := 1 To Length(Body) Do
    If Body[I] = Chr(10) Then
    Begin
      If NL < 20 Then Begin Lines[NL] := Copy(P, 1, 80); Inc(NL); End;
      P := '';
    End
    Else P := P + Body[I];
  If (P <> '') And (NL < 20) Then Begin Lines[NL] := Copy(P, 1, 80); Inc(NL); End;
  If NL = 0 Then Begin Lines[0] := ''; NL := 1; End;
  N := 0; P := '';
  For I := 1 To Length(Gads) Do
    If Gads[I] = '|' Then
    Begin
      If N < 10 Then Begin Bn[N] := Copy(P, 1, 40); Inc(N); End;
      P := '';
    End
    Else P := P + Gads[I];
  If N < 10 Then Begin Bn[N] := Copy(P, 1, 40); Inc(N); End;
  MaxL0 := 0;
  For I := 0 To NL - 1 Do If Length(Lines[I]) > MaxL0 Then MaxL0 := Length(Lines[I]);
  Tot := 0;
  For I := 0 To N - 1 Do Tot := Tot + Length(Bn[I]) * 8 + 24 + 8;
  W := MaxL(MaxL0 * 8 + 40, Tot + 16);
  If W < 200 Then W := 200;
  If W > Sc[S].W Then W := Sc[S].W;
  Bt := FontH(Sc[S].Font) + 3;
  H := Bt + 8 + NL * 9 + 8 + 14 + 8 + 2;
  If H > Sc[S].H Then H := Sc[S].H;
  { gadgets : 44 (Gadget) + 72 (bordure) + 20 (IntuiText) + 44 (texte) }
  Mem := AllocMemX(N * 180 + 16 + 84, MEMF_PUBLIC Or MEMF_CLEAR);
  If Mem = 0 Then Exit;
  Gx := 8;
  For I := 0 To N - 1 Do
  Begin
    G := Mem + I * 180;
    Bw := Length(Bn[I]) * 8 + 24;
    If N = 1 Then X := (W - Bw) Div 2
    Else If I = N - 1 Then X := W - Bw - 8
    Else If I = 0 Then X := 8
    Else X := 8 + ((W - 16 - Bw) * I) Div (N - 1);
    If I < N - 1 Then SWL(G, Mem + (I + 1) * 180) Else SWL(G, 0);
    SWW(G + 4, X); SWW(G + 6, H - 2 - 14 - 4); SWW(G + 8, Bw); SWW(G + 10, 14);
    SWW(G + 12, GFLG_GADGHCOMP); SWW(G + 14, GACT_RELVERIFY); SWW(G + 16, GTYP_BOOL);
    MakeBevel(G + 44, Bw, 14, True, Sc[S].Pens[P_SHINE], Sc[S].Pens[P_SHADOW]);
    SWL(G + 18, G + 44);
    SWB(G + 116, Sc[S].Pens[P_TEXT]); SWB(G + 118, JAM1);
    SWW(G + 120, 12); SWW(G + 122, 3);
    SPutZ(G + 136, Bn[I]);
    SWL(G + 128, G + 136);
    SWL(G + 26, G + 116);
    If I = N - 1 Then K := 0 Else K := I + 1;
    If N = 1 Then K := 1;
    SWW(G + 38, K);
  End;
  NwDefaults(Nw);
  Nw.W := W; Nw.H := H;
  Nw.L := (Sc[S].W - W) Div 2; Nw.T := (Sc[S].H - H) Div 2;
  Nw.Flags := WFLG_DRAGBAR Or WFLG_DEPTHGADGET Or WFLG_ACTIVATE Or WFLG_NOCAREREFRESH;
  Nw.Idcmp := IDCMP_GADGETUP Or IDCMP_VANILLAKEY;
  SPutZ(Mem + N * 180 + 16, Copy(Title, 1, 80));
  Nw.Title := Mem + N * 180 + 16;
  Nw.Gads := Mem;
  Nw.Scr := Sc[S].A;
  Nw.Kind := 1;
  K := OpenWinX(Nw);
  If K = 0 Then
  Begin
    FreeMemX(Mem, N * 180 + 16 + 84);
    Exit;
  End;
  { texte dans un cadre en creux }
  WBevel(K, 6, Bt + 3, W - 7, Bt + 6 + NL * 9 + 4, False);
  For I := 0 To NL - 1 Do
  Begin
    P := Lines[I];
    Y := Bt + 6 + I * 9;
    WText(K, (W - Length(P) * 8) Div 2, Y, P, Sc[S].Pens[P_TEXT], 0, False);
  End;
  Rq[R].Used := True; Rq[R].Done := False; Rq[R].Built := False;
  Rq[R].Wi := K; Rq[R].Res := -1; Rq[R].T := T; Rq[R].App := App;
  Rq[R].Mem := Mem; Rq[R].MemSz := N * 180 + 16 + 84; Rq[R].NB := N;
  EasyOpen := R;
End;

Procedure ReqClose(R : LongInt);
Begin
  If (R < 1) Or Not Rq[R].Used Then Exit;
  If Rq[R].Wi > 0 Then CloseWinX(Rq[R].Wi);
  Rq[R].Wi := 0;
  If Rq[R].Mem <> 0 Then FreeMemX(Rq[R].Mem, Rq[R].MemSz);
  Rq[R].Mem := 0;
  Rq[R].Used := False;
End;

Procedure ReqFinish(R, Res : LongInt);
Begin
  If (R < 1) Or Not Rq[R].Used Or Rq[R].Done Then Exit;
  Rq[R].Done := True; Rq[R].Res := Res;
  If Rq[R].App > 0 Then HEvPush(Rq[R].App, Rq[R].Wi, REQ_DONE, Res, 0, R, 0, 0);
  If (Rq[R].T >= 0) And (Rq[R].T < MaxTask) And (Tk[Rq[R].T].State <> TK_FREE) Then WakeTask(Rq[R].T);
  If Not Rq[R].Built Then
  Begin
    { la fenetre disparait ; la structure reste pour lire le resultat }
    CloseWinX(Rq[R].Wi);
    Rq[R].Wi := 0;
    If Rq[R].App > 0 Then
    Begin
      If Rq[R].Mem <> 0 Then FreeMemX(Rq[R].Mem, Rq[R].MemSz);
      Rq[R].Mem := 0;
      Rq[R].Used := False;
    End;
  End;
End;

Procedure ReqEvent(Wi, Cls, Code, IAdr : LongInt);
Var R : LongInt;
Begin
  R := ReqWin(Wi);
  If R = 0 Then Exit;
  If Cls = IDCMP_GADGETUP Then ReqFinish(R, SRW(IAdr + 38))
  Else If Cls = IDCMP_VANILLAKEY Then
  Begin
    If (Code = 13) Then
    Begin
      If Rq[R].NB = 1 Then ReqFinish(R, 1) Else ReqFinish(R, 1);
    End
    Else If Code = 27 Then ReqFinish(R, 0);
  End;
End;

{ ---------------------------------------------------------- etat de la souris }

Const
  GS_NONE = 0; GS_BOOL = 1; GS_PROP = 2; GS_SYS = 4; GS_DRAG = 5; GS_SIZE = 6;
  GS_MENU = 7; GS_SDEPTH = 8; GS_GT = 9;
  SG_CLOSE = 1; SG_DEPTH = 2; SG_ZOOM = 3;

Var
  GState, GWi, GG, GSys, GGi : LongInt;
  GIn : Boolean;
  GDx, GDy, GOx1, GOy1, GOx2, GOy2 : LongInt;
  GKx, GKy : LongInt;
  StrWi, StrG : LongInt;              { gadget texte actif }
  { menus }
  MnWi, MnS, MnMenu, MnItem, MnSub, MnMenuN, MnItemN, MnSubN : LongInt;
  MnBx1, MnBy1, MnBx2, MnBy2, MnSx1, MnSy1, MnSx2, MnSy2 : LongInt;
  MnDx1, MnDy1, MnDx2, MnDy2 : LongInt;
  LastLx, LastLy : LongInt;

Procedure OutlineXor(S, X1, Y1, X2, Y2 : LongInt);
Begin
  DCompl(Sc[S].Bm, X1, Y1, X2, Y1);
  DCompl(Sc[S].Bm, X1, Y2, X2, Y2);
  DCompl(Sc[S].Bm, X1, Y1 + 1, X1, Y2 - 1);
  DCompl(Sc[S].Bm, X2, Y1 + 1, X2, Y2 - 1);
End;

Function InBox(X, Y, Bx, By, Bw, Bh : LongInt) : Boolean;
Begin
  InBox := (X >= Bx) And (X < Bx + Bw) And (Y >= By) And (Y < By + Bh);
End;

Function GadAt(Wi, Lx, Ly : LongInt) : LongInt;
Var G, X, Y, W, H, K : LongInt;
Begin
  GadAt := 0;
  G := SRL(Wn[Wi].A + 62); K := 0;
  While (G <> 0) And (K < 512) Do
  Begin
    GadBox(Wi, G, X, Y, W, H);
    If InBox(Lx, Ly, X, Y, W, H) And ((SRW(G + 12) And GFLG_DISABLED) = 0) Then
    Begin
      GadAt := G;
      Exit;
    End;
    G := SRL(G);
    Inc(K);
  End;
End;

Function GadCode(G : LongInt) : LongInt;
Var Gi : LongInt;
Begin
  Gi := GtIndex(G);
  If Gi >= 0 Then GadCode := GtCode(G, Gi) Else GadCode := 0;
End;

{ ---------------------------------------------------------- gadget texte }

Procedure StrDeactivate(SendUp : Boolean; Code : LongInt);
Var Wi, G, Si : LongInt;
Begin
  Wi := StrWi; G := StrG;
  StrWi := 0; StrG := 0;
  If (Wi < 1) Or Not Wn[Wi].Used Or (G = 0) Then Exit;
  SWW(G + 12, SRW(G + 12) And Not GFLG_SELECTED);
  Si := SRL(G + 34);
  If (Si <> 0) And ((SRW(G + 14) And GACT_LONGINT) <> 0) Then
    SWL(Si + 28, SVal(SGetZ(SRL(Si), 40), 0));
  GadDraw(Wi, G);
  If SendUp And ((SRW(G + 14) And GACT_RELVERIFY) <> 0) Then IdcmpSend(Wi, IDCMP_GADGETUP, Code, 0, G)
  Else If SendUp And (Wn[Wi].App > 0) Then IdcmpSend(Wi, IDCMP_GADGETUP, Code, 0, G);
End;

Procedure StrActivate(Wi, G, Lx : LongInt);
Var Si, X, Y, W, H, P, N : LongInt;
Begin
  If StrG <> 0 Then StrDeactivate(True, 0);
  Si := SRL(G + 34);
  If Si = 0 Then Exit;
  StrWi := Wi; StrG := G;
  SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED);
  N := Length(SGetZ(SRL(Si), 255));
  SWW(Si + 16, N);
  GadBox(Wi, G, X, Y, W, H);
  If Lx >= 0 Then
  Begin
    P := SRWs(Si + 12) + (Lx - X) Div 8;
    If P > N Then P := N;
    If P < 0 Then P := 0;
  End
  Else P := N;
  SWW(Si + 8, P);
  If SRL(Si + 4) <> 0 Then SPutZ(SRL(Si + 4), SGetZ(SRL(Si), 255));
  GadDraw(Wi, G);
End;

Function NextStrGad(Wi, G : LongInt) : LongInt;
Var X, K : LongInt;
Begin
  NextStrGad := 0;
  X := SRL(G); K := 0;
  While (X <> 0) And (K < 512) Do
  Begin
    If ((SRW(X + 16) And 7) = GTYP_STR) And ((SRW(X + 12) And GFLG_DISABLED) = 0) Then
    Begin
      NextStrGad := X;
      Exit;
    End;
    X := SRL(X); Inc(K);
  End;
  X := SRL(Wn[Wi].A + 62); K := 0;
  While (X <> 0) And (X <> G) And (K < 512) Do
  Begin
    If ((SRW(X + 16) And 7) = GTYP_STR) And ((SRW(X + 12) And GFLG_DISABLED) = 0) Then
    Begin
      NextStrGad := X;
      Exit;
    End;
    X := SRL(X); Inc(K);
  End;
End;

Procedure StrKey(Raw, Ch : LongInt);
Var Si, Buf, P, N, Mx, I, Wi, G, Nx : LongInt; S : String;
Begin
  Wi := StrWi; G := StrG;
  Si := SRL(G + 34);
  Buf := SRL(Si);
  S := SGetZ(Buf, 255);
  N := Length(S);
  P := SRWs(Si + 8);
  If P > N Then P := N;
  Mx := SRWs(Si + 10);
  If (Raw = $44) Or (Raw = $43) Then
  Begin
    StrDeactivate(True, 0);
    Exit;
  End;
  If Raw = $42 Then
  Begin
    Nx := NextStrGad(Wi, G);
    StrDeactivate(True, 9);
    If (Nx <> 0) And Wn[Wi].Used Then StrActivate(Wi, Nx, -1);
    Exit;
  End;
  If Raw = $45 Then
  Begin
    StrDeactivate(False, 0);
    Exit;
  End;
  If Raw = $4F Then
  Begin
    If (Qual And 3) <> 0 Then P := 0 Else If P > 0 Then Dec(P);
  End
  Else If Raw = $4E Then
  Begin
    If (Qual And 3) <> 0 Then P := N Else If P < N Then Inc(P);
  End
  Else If Raw = $41 Then
  Begin
    If (Qual And 3) <> 0 Then
    Begin
      Delete(S, 1, P); P := 0;
    End
    Else If P > 0 Then
    Begin
      Delete(S, P, 1); Dec(P);
    End;
  End
  Else If Raw = $46 Then
  Begin
    If (Qual And 3) <> 0 Then S := Copy(S, 1, P)
    Else If P < N Then Delete(S, P + 1, 1);
  End
  Else If ((Qual And IEQ_RCMD) <> 0) And ((Ch = Ord('x')) Or (Ch = Ord('X'))) Then
  Begin
    S := ''; P := 0;
  End
  Else If ((Qual And IEQ_RCMD) <> 0) And ((Ch = Ord('q')) Or (Ch = Ord('Q'))) Then
  Begin
    If SRL(Si + 4) <> 0 Then S := SGetZ(SRL(Si + 4), 255);
    P := Length(S);
  End
  Else If (Ch >= 32) And (Ch <> 127) Then
  Begin
    If ((SRW(G + 14) And GACT_LONGINT) <> 0) And Not (((Ch >= 48) And (Ch <= 57)) Or (Ch = 45)) Then Exit;
    If (N < Mx - 1) And (N < 254) Then
    Begin
      S := Copy(S, 1, P) + Chr(Ch) + Copy(S, P + 1, 255);
      Inc(P);
    End;
  End
  Else Exit;
  For I := 1 To Length(S) Do SWB(Buf + I - 1, Ord(S[I]));
  SWB(Buf + Length(S), 0);
  SWW(Si + 8, P); SWW(Si + 16, Length(S));
  GadDraw(Wi, G);
End;

{ ---------------------------------------------------------- gadgets proportionnels }

Procedure PropGeom(Wi, G : LongInt; Var Cx, Cy, Cw, Ch, Kx, Ky, Kw, Kh : LongInt);
Var X, Y, W, H, Pi : LongInt;
Begin
  GadBox(Wi, G, X, Y, W, H);
  Pi := SRL(G + 34);
  If (SRW(Pi) And 8) = 0 Then
  Begin
    Cx := X + 2; Cy := Y + 2; Cw := W - 4; Ch := H - 4;
  End
  Else
  Begin
    Cx := X; Cy := Y; Cw := W; Ch := H;
  End;
  Kw := Cw; Kh := Ch; Kx := Cx; Ky := Cy;
  If (SRW(Pi) And 2) <> 0 Then
  Begin
    Kw := MaxL(6, (Cw * SRW(Pi + 6)) Div $FFFF);
    Kx := Cx + ((Cw - Kw) * SRW(Pi + 2)) Div $FFFF;
  End;
  If (SRW(Pi) And 4) <> 0 Then
  Begin
    Kh := MaxL(4, (Ch * SRW(Pi + 8)) Div $FFFF);
    Ky := Cy + ((Ch - Kh) * SRW(Pi + 4)) Div $FFFF;
  End;
End;

Procedure PropMove(Wi, G, Lx, Ly : LongInt);
Var Cx, Cy, Cw, Ch, Kx, Ky, Kw, Kh, Pi, V : LongInt;
Begin
  PropGeom(Wi, G, Cx, Cy, Cw, Ch, Kx, Ky, Kw, Kh);
  Pi := SRL(G + 34);
  If ((SRW(Pi) And 2) <> 0) And (Cw > Kw) Then
  Begin
    V := ((Lx - GKx - Cx) * $FFFF) Div (Cw - Kw);
    If V < 0 Then V := 0;
    If V > $FFFF Then V := $FFFF;
    SWW(Pi + 2, V);
  End;
  If ((SRW(Pi) And 4) <> 0) And (Ch > Kh) Then
  Begin
    V := ((Ly - GKy - Cy) * $FFFF) Div (Ch - Kh);
    If V < 0 Then V := 0;
    If V > $FFFF Then V := $FFFF;
    SWW(Pi + 4, V);
  End;
  GadDraw(Wi, G);
End;

{ ---------------------------------------------------------- menus }

Function MenuNth(Strip, N : LongInt) : LongInt;
Var M, K : LongInt;
Begin
  M := Strip; K := 0;
  While (M <> 0) And (K < N) And (K < 32) Do
  Begin
    M := SRL(M); Inc(K);
  End;
  MenuNth := M;
End;

Function ItemNth(It, N : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (It <> 0) And (K < N) And (K < 64) Do
  Begin
    It := SRL(It); Inc(K);
  End;
  ItemNth := It;
End;

Procedure MnTouch(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < MnDx1 Then MnDx1 := X1;
  If Y1 < MnDy1 Then MnDy1 := Y1;
  If X2 > MnDx2 Then MnDx2 := X2;
  If Y2 > MnDy2 Then MnDy2 := Y2;
End;

Procedure MnBarDraw;
Var S, Bm, M, K, X, Fl : LongInt;
Begin
  S := MnS; Bm := Sc[S].Bm;
  DFill(Bm, 0, 0, Sc[S].W - 1, Sc[S].BarH - 1, Sc[S].Pens[P_BARBLOCK]);
  DFill(Bm, 0, Sc[S].BarH, Sc[S].W - 1, Sc[S].BarH, Sc[S].Pens[P_BARTRIM]);
  M := SRL(Wn[MnWi].A + 28); K := 0;
  While (M <> 0) And (K < 32) Do
  Begin
    X := SRWs(M + 4);
    Fl := SRW(M + 12);
    DText(Bm, X + 4, 1, SGetZ(SRL(M + 14), 40), Sc[S].Pens[P_BARDETAIL], 0, False);
    If (Fl And 1) = 0 Then
    Begin
      DSet(Bm);
      SWL(IRp + 8, GhostPat); SWB(IRp + 29, 1); SWB(IRp + 25, Sc[S].Pens[P_BARBLOCK]); SWB(IRp + 28, JAM1);
      RpSet(IRp);
      GRect(X, 0, X + SRWs(M + 8) - 1, Sc[S].BarH - 1, Sc[S].Pens[P_BARBLOCK]);
    End;
    If K = MnMenu Then DCompl(Bm, X, 0, X + SRWs(M + 8) - 1, Sc[S].BarH - 1);
    M := SRL(M); Inc(K);
  End;
  MnTouch(0, 0, Sc[S].W - 1, Sc[S].BarH);
End;

Procedure ItemBounds(It, Ox, Oy : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var K : LongInt;
Begin
  X1 := 9999; Y1 := 9999; X2 := -9999; Y2 := -9999; K := 0;
  While (It <> 0) And (K < 64) Do
  Begin
    X1 := MinL(X1, Ox + SRWs(It + 4)); Y1 := MinL(Y1, Oy + SRWs(It + 6));
    X2 := MaxL(X2, Ox + SRWs(It + 4) + SRWs(It + 8) - 1);
    Y2 := MaxL(Y2, Oy + SRWs(It + 6) + SRWs(It + 10) - 1);
    It := SRL(It); Inc(K);
  End;
  X1 := X1 - 4; Y1 := Y1 - 2; X2 := X2 + 4; Y2 := Y2 + 2;
End;

Procedure DrawCheck(Bm, X, Y, Pen : LongInt);
Begin
  DFill(Bm, X + 1, Y + 4, X + 2, Y + 5, Pen);
  DFill(Bm, X + 3, Y + 5, X + 4, Y + 6, Pen);
  DFill(Bm, X + 5, Y + 3, X + 6, Y + 4, Pen);
  DFill(Bm, X + 7, Y + 1, X + 8, Y + 2, Pen);
  DFill(Bm, X + 6, Y + 2, X + 7, Y + 3, Pen);
  DFill(Bm, X + 4, Y + 4, X + 5, Y + 5, Pen);
End;

Procedure DrawItems(It, Ox, Oy : LongInt; MenuOn : Boolean);
Var S, Bm, K, X, Y, W, H, Fl, Pn : LongInt;
Begin
  S := MnS; Bm := Sc[S].Bm;
  K := 0;
  While (It <> 0) And (K < 64) Do
  Begin
    X := Ox + SRWs(It + 4); Y := Oy + SRWs(It + 6);
    W := SRWs(It + 8); H := SRWs(It + 10);
    Fl := SRW(It + 12);
    DSet(Bm);
    If (Fl And 2) <> 0 Then PrintITextRp(IRp, SRL(It + 18), X, Y)
    Else If SRL(It + 18) <> 0 Then DrawImageRp(IRp, SRL(It + 18), X, Y);
    Pn := Sc[S].Pens[P_BARDETAIL];
    If ((Fl And 1) <> 0) And ((Fl And $100) <> 0) Then DrawCheck(Bm, X + 2, Y + (H - 8) Div 2, Pn);
    If (Fl And 4) <> 0 Then
    Begin
      DFill(Bm, X + W - 27, Y + (H - 8) Div 2, X + W - 19, Y + (H - 8) Div 2 + 7, Pn);
      DText(Bm, X + W - 27, Y + (H - 8) Div 2, 'A', Sc[S].Pens[P_BARBLOCK], 0, False);
      DText(Bm, X + W - 16, Y + (H - 8) Div 2, Chr(SRB(It + 26)), Pn, 0, False);
    End;
    If SRL(It + 28) <> 0 Then DText(Bm, X + W - 10, Y + (H - 8) Div 2, Chr(187), Pn, 0, False);
    If ((Fl And $10) = 0) Or Not MenuOn Then
    Begin
      DSet(Bm);
      SWL(IRp + 8, GhostPat); SWB(IRp + 29, 1); SWB(IRp + 25, Sc[S].Pens[P_BARBLOCK]); SWB(IRp + 28, JAM1);
      RpSet(IRp);
      GRect(X, Y, X + W - 1, Y + H - 1, Sc[S].Pens[P_BARBLOCK]);
    End;
    It := SRL(It); Inc(K);
  End;
End;

Procedure HiliteItem(It, Ox, Oy : LongInt);
Var X, Y, W, H, Fl, Bm : LongInt;
Begin
  If It = 0 Then Exit;
  Fl := SRW(It + 12);
  If (Fl And $10) = 0 Then Exit;
  X := Ox + SRWs(It + 4); Y := Oy + SRWs(It + 6); W := SRWs(It + 8); H := SRWs(It + 10);
  Bm := Sc[MnS].Bm;
  Case Fl And $C0 Of
    $40 : DCompl(Bm, X, Y, X + W - 1, Y + H - 1);
    $80 : Begin
            DCompl(Bm, X - 2, Y - 1, X + W + 1, Y - 1); DCompl(Bm, X - 2, Y + H, X + W + 1, Y + H);
            DCompl(Bm, X - 2, Y, X - 1, Y + H - 1); DCompl(Bm, X + W, Y, X + W + 1, Y + H - 1);
          End;
    $00 : If SRL(It + 22) <> 0 Then
          Begin
            DSet(Bm);
            If (Fl And 2) <> 0 Then PrintITextRp(IRp, SRL(It + 22), X, Y)
            Else DrawImageRp(IRp, SRL(It + 22), X, Y);
          End
          Else DCompl(Bm, X, Y, X + W - 1, Y + H - 1);
  End;
End;

Function MenuOrigin(M : LongInt; Var Ox, Oy : LongInt) : Boolean;
Begin
  Ox := SRWs(M + 4); Oy := Sc[MnS].BarH + 1;
  MenuOrigin := SRL(M + 18) <> 0;
End;

Procedure BoxDraw(X1, Y1, X2, Y2 : LongInt);
Var S, Bm : LongInt;
Begin
  S := MnS; Bm := Sc[S].Bm;
  If X1 < 0 Then X1 := 0;
  If X2 >= Sc[S].W Then X2 := Sc[S].W - 1;
  If Y2 >= Sc[S].H Then Y2 := Sc[S].H - 1;
  DFill(Bm, X1, Y1, X2, Y2, Sc[S].Pens[P_BARBLOCK]);
  DFrame(Bm, X1, Y1, X2, Y2, Sc[S].Pens[P_BARDETAIL]);
  MnTouch(X1, Y1, X2, Y2);
End;

{ redessine tout l'etat du menu (barre, boite, sous-boite) }
Procedure MenuRedraw;
Var M, It, Ox, Oy, Sx, Sy, Si, Fl : LongInt; MenuOn : Boolean;
Begin
  If (MnDx2 >= MnDx1) Then Composite(MnS, MnDx1, MnDy1, MnDx2, MnDy2);
  MnDx1 := 99999; MnDy1 := 99999; MnDx2 := -1; MnDy2 := -1;
  MnBarDraw;
  If MnMenu < 0 Then Exit;
  M := MenuNth(SRL(Wn[MnWi].A + 28), MnMenu);
  If M = 0 Then Exit;
  MenuOn := (SRW(M + 12) And 1) <> 0;
  If Not MenuOrigin(M, Ox, Oy) Then Exit;
  ItemBounds(SRL(M + 18), Ox, Oy, MnBx1, MnBy1, MnBx2, MnBy2);
  If MnBx2 >= Sc[MnS].W Then
  Begin
    Ox := Ox - (MnBx2 - Sc[MnS].W + 1);
    ItemBounds(SRL(M + 18), Ox, Oy, MnBx1, MnBy1, MnBx2, MnBy2);
  End;
  BoxDraw(MnBx1, MnBy1, MnBx2, MnBy2);
  DrawItems(SRL(M + 18), Ox, Oy, MenuOn);
  If MnItem < 0 Then Exit;
  It := ItemNth(SRL(M + 18), MnItem);
  If (It = 0) Or Not MenuOn Then Exit;
  HiliteItem(It, Ox, Oy);
  Fl := SRW(It + 12);
  Si := SRL(It + 28);
  If (Si <> 0) And ((Fl And $10) <> 0) Then
  Begin
    Sx := Ox + SRWs(It + 4);
    Sy := Oy + SRWs(It + 6);
    ItemBounds(Si, Sx, Sy, MnSx1, MnSy1, MnSx2, MnSy2);
    BoxDraw(MnSx1, MnSy1, MnSx2, MnSy2);
    DrawItems(Si, Sx, Sy, True);
    If MnSub >= 0 Then HiliteItem(ItemNth(Si, MnSub), Sx, Sy);
  End;
End;

Procedure MenuStart(Wi : LongInt);
Begin
  MnWi := Wi; MnS := Wn[Wi].S;
  MnMenu := -1; MnItem := -1; MnSub := -1;
  MnDx1 := 99999; MnDy1 := 99999; MnDx2 := -1; MnDy2 := -1;
  MnSx2 := -1;
  GState := GS_MENU;
  SWL(Wn[Wi].A + 24, SRL(Wn[Wi].A + 24) Or WFLG_MENUSTATE);
  MenuRedraw;
End;

{ ou est la souris dans les menus }
Procedure MenuTrack;
Var M, It, Ox, Oy, K, NM, NI, NS, X, Y, Si, Sx, Sy : LongInt;
Begin
  X := MouX; Y := MouY;
  NM := MnMenu; NI := -1; NS := -1;
  If Y <= Sc[MnS].BarH Then
  Begin
    M := SRL(Wn[MnWi].A + 28); K := 0; NM := -1;
    While (M <> 0) And (K < 32) Do
    Begin
      If (X >= SRWs(M + 4)) And (X < SRWs(M + 4) + SRWs(M + 8)) Then NM := K;
      M := SRL(M); Inc(K);
    End;
    If NM < 0 Then NM := MnMenu;
  End
  Else If MnMenu >= 0 Then
  Begin
    M := MenuNth(SRL(Wn[MnWi].A + 28), MnMenu);
    If (M <> 0) And MenuOrigin(M, Ox, Oy) Then
    Begin
      If MnBx2 >= Sc[MnS].W - 1 Then
      Begin
        ItemBounds(SRL(M + 18), Ox, Oy, MnBx1, MnBy1, MnBx2, MnBy2);
        If MnBx2 >= Sc[MnS].W Then Ox := Ox - (MnBx2 - Sc[MnS].W + 1);
      End;
      { sous-menu d'abord }
      If (MnItem >= 0) And (MnSx2 >= MnSx1) And (X >= MnSx1) And (X <= MnSx2) And (Y >= MnSy1) And (Y <= MnSy2) Then
      Begin
        It := ItemNth(SRL(M + 18), MnItem);
        NI := MnItem;
        Si := SRL(It + 28);
        Sx := Ox + SRWs(It + 4);
        Sy := Oy + SRWs(It + 6);
        K := 0;
        While (Si <> 0) And (K < 64) Do
        Begin
          If InBox(X, Y, Sx + SRWs(Si + 4), Sy + SRWs(Si + 6), SRWs(Si + 8), SRWs(Si + 10)) Then NS := K;
          Si := SRL(Si); Inc(K);
        End;
      End
      Else
      Begin
        It := SRL(M + 18); K := 0;
        While (It <> 0) And (K < 64) Do
        Begin
          If InBox(X, Y, Ox + SRWs(It + 4), Oy + SRWs(It + 6), SRWs(It + 8), SRWs(It + 10)) Then NI := K;
          It := SRL(It); Inc(K);
        End;
      End;
    End;
  End;
  If (NM <> MnMenu) Or (NI <> MnItem) Or (NS <> MnSub) Then
  Begin
    If (NI <> MnItem) Or (NM <> MnMenu) Then MnSx2 := -1;
    If NI <> MnItem Then
    Begin
      MnSx1 := 0; MnSy1 := 0; MnSx2 := -1; MnSy2 := -1;
    End;
    MnMenu := NM; MnItem := NI; MnSub := NS;
    MenuRedraw;
  End;
End;

Procedure MenuEnd;
Var M, It, Si, Code, Fl, Ex, K, X, Wi : LongInt;
Begin
  GState := GS_NONE;
  Wi := MnWi;
  If (MnDx2 >= MnDx1) Then Composite(MnS, MnDx1, MnDy1, MnDx2, MnDy2);
  BarRefresh(MnS);
  If Not Wn[Wi].Used Then Exit;
  SWL(Wn[Wi].A + 24, SRL(Wn[Wi].A + 24) And Not WFLG_MENUSTATE);
  Code := $FFFF;
  If (MnMenu >= 0) And (MnItem >= 0) Then
  Begin
    M := MenuNth(SRL(Wn[Wi].A + 28), MnMenu);
    It := ItemNth(SRL(M + 18), MnItem);
    If (M <> 0) And (It <> 0) And ((SRW(M + 12) And 1) <> 0) Then
    Begin
      Si := SRL(It + 28);
      If (Si <> 0) Then
      Begin
        If MnSub >= 0 Then
        Begin
          It := ItemNth(Si, MnSub);
          Code := MnMenu Or (MnItem Shl 5) Or (MnSub Shl 11);
        End
        Else It := 0;
      End
      Else Code := MnMenu Or (MnItem Shl 5) Or ($1F Shl 11);
      If (It <> 0) And ((SRW(It + 12) And $10) <> 0) Then
      Begin
        Fl := SRW(It + 12);
        If (Fl And 1) <> 0 Then
        Begin
          If (Fl And 8) <> 0 Then Fl := Fl Xor $100 Else Fl := Fl Or $100;
          SWW(It + 12, Fl);
          { exclusion mutuelle }
          Ex := SRL(It + 14);
          If (Ex <> 0) And ((Fl And $100) <> 0) Then
          Begin
            If Si <> 0 Then X := Si Else X := SRL(M + 18);
            K := 0;
            While (X <> 0) And (K < 32) Do
            Begin
              If ((Ex Shr K) And 1) <> 0 Then SWW(X + 12, SRW(X + 12) And Not $100);
              X := SRL(X); Inc(K);
            End;
          End;
        End;
        SWW(It + 32, $FFFF);
      End
      Else Code := $FFFF;
    End;
  End;
  IdcmpSend(Wi, IDCMP_MENUPICK, Code, 0, 0);
End;

{ raccourci Amiga droite + touche }
Function MenuKey(Wi, Ch : LongInt) : Boolean;
Var M, It, Si, Mi, Ii, Sj, C : LongInt;
Begin
  MenuKey := False;
  If (Wi < 1) Or (SRL(Wn[Wi].A + 28) = 0) Then Exit;
  C := Ord(UpCase(Chr(Ch)));
  M := SRL(Wn[Wi].A + 28); Mi := 0;
  While (M <> 0) And (Mi < 32) Do
  Begin
    It := SRL(M + 18); Ii := 0;
    While (It <> 0) And (Ii < 64) Do
    Begin
      If ((SRW(It + 12) And 4) <> 0) And (Ord(UpCase(Chr(SRB(It + 26)))) = C) And ((SRW(It + 12) And $10) <> 0) And ((SRW(M + 12) And 1) <> 0) Then
      Begin
        If (SRW(It + 12) And 1) <> 0 Then
        Begin
          If (SRW(It + 12) And 8) <> 0 Then SWW(It + 12, SRW(It + 12) Xor $100) Else SWW(It + 12, SRW(It + 12) Or $100);
        End;
        IdcmpSend(Wi, IDCMP_MENUPICK, Mi Or (Ii Shl 5) Or ($1F Shl 11), 0, 0);
        MenuKey := True;
        Exit;
      End;
      Si := SRL(It + 28); Sj := 0;
      While (Si <> 0) And (Sj < 32) Do
      Begin
        If ((SRW(Si + 12) And 4) <> 0) And (Ord(UpCase(Chr(SRB(Si + 26)))) = C) Then
        Begin
          IdcmpSend(Wi, IDCMP_MENUPICK, Mi Or (Ii Shl 5) Or (Sj Shl 11), 0, 0);
          MenuKey := True;
          Exit;
        End;
        Si := SRL(Si); Inc(Sj);
      End;
      It := SRL(It); Inc(Ii);
    End;
    M := SRL(M); Inc(Mi);
  End;
End;

{ ---------------------------------------------------------- souris }

Procedure MouseDown;
Var S, O, Wi, Lx, Ly, G, Ty, X, Y, W, H, Gi, Code, Cls, Cx, Cy, Cw, Ch, Kx, Ky, Kw, Kh, Pi : LongInt;
Begin
  S := FrontScr;
  If S = 0 Then Exit;
  If GState = GS_MENU Then Exit;
  O := Sc[S].Own^[MouY * Sc[S].W + MouX];
  If O = OWN_BAR Then
  Begin
    If MouX >= Sc[S].W - 23 Then GState := GS_SDEPTH;
    Exit;
  End;
  If O = 0 Then
  Begin
    If StrG <> 0 Then StrDeactivate(True, 0);
    Exit;
  End;
  Wi := O;
  If Wi <> ActW Then ActivateWin(Wi);
  Lx := MouX - Wn[Wi].X; Ly := MouY - Wn[Wi].Y;
  LastLx := Lx; LastLy := Ly;
  G := GadAt(Wi, Lx, Ly);
  If (StrG <> 0) And (G <> StrG) Then StrDeactivate(True, 0);
  If G <> 0 Then
  Begin
    Ty := SRW(G + 16) And 7;
    GWi := Wi; GG := G;
    Gi := GtIndex(G);
    If (Gi >= 0) And (Ty <> GTYP_PROP) And (Ty <> GTYP_STR) Then
    Begin
      GState := GS_GT; GGi := Gi; GIn := True;
      Code := 0; Cls := 0;
      If GtClickX(Wi, G, Gi, Lx, Ly, Code, Cls) And (Cls = IDCMP_GADGETDOWN) Then
        IdcmpSend(Wi, IDCMP_GADGETDOWN, Code, 0, G);
      Exit;
    End;
    Case Ty Of
      GTYP_STR :
        Begin
          StrActivate(Wi, G, Lx);
          If (SRW(G + 14) And GACT_IMMEDIATE) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETDOWN, 0, 0, G);
        End;
      GTYP_PROP :
        Begin
          Pi := SRL(G + 34);
          PropGeom(Wi, G, Cx, Cy, Cw, Ch, Kx, Ky, Kw, Kh);
          If InBox(Lx, Ly, Kx, Ky, Kw, Kh) Then
          Begin
            GKx := Lx - Kx; GKy := Ly - Ky;
            SWW(Pi, SRW(Pi) Or $100);
            GState := GS_PROP;
          End
          Else
          Begin
            { saut d'une page }
            If (SRW(Pi) And 2) <> 0 Then
            Begin
              If Lx < Kx Then SWW(Pi + 2, MaxL(0, SRW(Pi + 2) - MaxL(1, SRW(Pi + 6))))
              Else If Lx >= Kx + Kw Then SWW(Pi + 2, MinL($FFFF, SRW(Pi + 2) + MaxL(1, SRW(Pi + 6))));
            End;
            If (SRW(Pi) And 4) <> 0 Then
            Begin
              If Ly < Ky Then SWW(Pi + 4, MaxL(0, SRW(Pi + 4) - MaxL(1, SRW(Pi + 8))))
              Else If Ly >= Ky + Kh Then SWW(Pi + 4, MinL($FFFF, SRW(Pi + 4) + MaxL(1, SRW(Pi + 8))));
            End;
            GadDraw(Wi, G);
            GState := GS_NONE;
            If (SRW(G + 14) And GACT_IMMEDIATE) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETDOWN, GadCode(G), 0, G);
            If (SRW(G + 14) And GACT_RELVERIFY) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETUP, GadCode(G), 0, G)
            Else If Wn[Wi].App > 0 Then IdcmpSend(Wi, IDCMP_GADGETUP, GadCode(G), 0, G);
            Exit;
          End;
          If (SRW(G + 14) And GACT_IMMEDIATE) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETDOWN, GadCode(G), 0, G);
        End;
    Else
      Begin
        GState := GS_BOOL; GIn := True;
        If (SRW(G + 14) And GACT_TOGGLESELECT) <> 0 Then
        Begin
          If (SRW(G + 12) And GFLG_SELECTED) <> 0 Then SWW(G + 12, SRW(G + 12) And Not GFLG_SELECTED)
          Else SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED);
          GadDraw(Wi, G);
          GState := GS_NONE;
          If (SRW(G + 14) And GACT_IMMEDIATE) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETDOWN, 0, 0, G);
          If (SRW(G + 14) And GACT_RELVERIFY) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETUP, 0, 0, G);
          Exit;
        End;
        SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED);
        GadBox(Wi, G, X, Y, W, H);
        If ((SRW(G + 12) And 3) = GFLG_GADGHCOMP) Or ((SRW(G + 12) And 3) = GFLG_GADGHBOX) Then GadDraw(Wi, G)
        Else GadDraw(Wi, G);
        If (SRW(G + 14) And GACT_IMMEDIATE) <> 0 Then IdcmpSend(Wi, IDCMP_GADGETDOWN, 0, 0, G);
      End;
    End;
    Exit;
  End;
  { gadgets du systeme }
  W := Wn[Wi].W; H := Wn[Wi].H;
  If (Ly < Wn[Wi].Bt) And (Wn[Wi].Bt > 0) Then
  Begin
    GWi := Wi; GSys := 0;
    If ((Wn[Wi].Flags And WFLG_CLOSEGADGET) <> 0) And (Lx < 20) Then GSys := SG_CLOSE
    Else If ((Wn[Wi].Flags And WFLG_DEPTHGADGET) <> 0) And (Lx >= W - 24) Then GSys := SG_DEPTH
    Else If ((Wn[Wi].Flags And WFLG_HASZOOM) <> 0) And (Lx >= W - 48) And (Lx < W - 24) Then GSys := SG_ZOOM;
    If GSys <> 0 Then
    Begin
      GState := GS_SYS;
      Exit;
    End;
    If (Wn[Wi].Flags And WFLG_DRAGBAR) <> 0 Then
    Begin
      GState := GS_DRAG;
      GDx := Lx; GDy := Ly;
      GOx1 := Wn[Wi].X; GOy1 := Wn[Wi].Y; GOx2 := GOx1 + W - 1; GOy2 := GOy1 + H - 1;
      OutlineXor(Wn[Wi].S, GOx1, GOy1, GOx2, GOy2);
      Exit;
    End;
  End;
  If ((Wn[Wi].Flags And WFLG_SIZEGADGET) <> 0) And (Lx >= W - 18) And (Ly >= H - 10) Then
  Begin
    GWi := Wi; GState := GS_SIZE;
    GDx := W - Lx; GDy := H - Ly;
    GOx1 := Wn[Wi].X; GOy1 := Wn[Wi].Y; GOx2 := GOx1 + W - 1; GOy2 := GOy1 + H - 1;
    OutlineXor(Wn[Wi].S, GOx1, GOy1, GOx2, GOy2);
    Exit;
  End;
  IdcmpSend(Wi, IDCMP_MOUSEBUTTONS, $68, IEQ_LBUTTON, 0);
End;

Procedure MouseMoved;
Var Wi, Lx, Ly, X, Y, W, H, S, Nx, Ny, Nw, Nh : LongInt; Inn : Boolean;
Begin
  Case GState Of
    GS_MENU : MenuTrack;
    GS_BOOL :
      If Wn[GWi].Used Then
      Begin
        Lx := MouX - Wn[GWi].X; Ly := MouY - Wn[GWi].Y;
        GadBox(GWi, GG, X, Y, W, H);
        Inn := InBox(Lx, Ly, X, Y, W, H);
        If Inn <> GIn Then
        Begin
          GIn := Inn;
          If Inn Then SWW(GG + 12, SRW(GG + 12) Or GFLG_SELECTED)
          Else SWW(GG + 12, SRW(GG + 12) And Not GFLG_SELECTED);
          If (SRW(GG + 12) And 3) = GFLG_GADGHCOMP Then
          Begin
            WCompl(GWi, X, Y, X + W - 1, Y + H - 1);
          End
          Else GadDraw(GWi, GG);
        End;
      End;
    GS_PROP :
      If Wn[GWi].Used Then
      Begin
        Lx := MouX - Wn[GWi].X; Ly := MouY - Wn[GWi].Y;
        PropMove(GWi, GG, Lx, Ly);
        If (SRW(GG + 14) And GACT_FOLLOWMOUSE) <> 0 Then IdcmpSend(GWi, IDCMP_MOUSEMOVE, GadCode(GG), 0, GG)
        Else If GtIndex(GG) >= 0 Then IdcmpSend(GWi, IDCMP_MOUSEMOVE, GadCode(GG), 0, GG);
      End;
    GS_DRAG :
      If Wn[GWi].Used Then
      Begin
        S := Wn[GWi].S;
        OutlineXor(S, GOx1, GOy1, GOx2, GOy2);
        Nx := MouX - GDx; Ny := MouY - GDy;
        If Nx < 0 Then Nx := 0;
        If Ny < 0 Then Ny := 0;
        If Nx + Wn[GWi].W > Sc[S].W Then Nx := Sc[S].W - Wn[GWi].W;
        If Ny + Wn[GWi].H > Sc[S].H Then Ny := Sc[S].H - Wn[GWi].H;
        GOx1 := Nx; GOy1 := Ny; GOx2 := Nx + Wn[GWi].W - 1; GOy2 := Ny + Wn[GWi].H - 1;
        OutlineXor(S, GOx1, GOy1, GOx2, GOy2);
      End;
    GS_SIZE :
      If Wn[GWi].Used Then
      Begin
        S := Wn[GWi].S;
        OutlineXor(S, GOx1, GOy1, GOx2, GOy2);
        Nw := MouX + GDx - Wn[GWi].X; Nh := MouY + GDy - Wn[GWi].Y;
        If Nw < Wn[GWi].MinW Then Nw := Wn[GWi].MinW;
        If Nh < Wn[GWi].MinH Then Nh := Wn[GWi].MinH;
        If Nw > Wn[GWi].MaxW Then Nw := Wn[GWi].MaxW;
        If Nh > Wn[GWi].MaxH Then Nh := Wn[GWi].MaxH;
        If Wn[GWi].X + Nw > Sc[S].W Then Nw := Sc[S].W - Wn[GWi].X;
        If Wn[GWi].Y + Nh > Sc[S].H Then Nh := Sc[S].H - Wn[GWi].Y;
        GOx2 := GOx1 + Nw - 1; GOy2 := GOy1 + Nh - 1;
        OutlineXor(S, GOx1, GOy1, GOx2, GOy2);
      End;
  Else
    Begin
      Wi := ActW;
      If (Wi > 0) And Wn[Wi].Used And (Wn[Wi].S = FrontScr) Then
        If ((SRL(Wn[Wi].A + 24) And WFLG_REPORTMOUSE) <> 0) Or (Wn[Wi].App > 0) Then
          IdcmpSend(Wi, IDCMP_MOUSEMOVE, 0, 0, 0);
    End;
  End;
End;

Procedure MouseUp;
Var Wi, Lx, Ly, X, Y, W, H, S, Code, Cls : LongInt; Inn : Boolean;
Begin
  Case GState Of
    GS_BOOL :
      Begin
        GState := GS_NONE;
        If Not Wn[GWi].Used Then Exit;
        Lx := MouX - Wn[GWi].X; Ly := MouY - Wn[GWi].Y;
        GadBox(GWi, GG, X, Y, W, H);
        Inn := InBox(Lx, Ly, X, Y, W, H);
        If (SRW(GG + 12) And GFLG_SELECTED) <> 0 Then
        Begin
          SWW(GG + 12, SRW(GG + 12) And Not GFLG_SELECTED);
          If (SRW(GG + 12) And 3) = GFLG_GADGHCOMP Then WCompl(GWi, X, Y, X + W - 1, Y + H - 1)
          Else
          Begin
            If (SRW(GG + 12) And 3) = GFLG_GADGHBOX Then
            Begin
              WCompl(GWi, X - 4, Y - 2, X + W + 3, Y - 1); WCompl(GWi, X - 4, Y + H, X + W + 3, Y + H + 1);
              WCompl(GWi, X - 4, Y, X - 1, Y + H - 1); WCompl(GWi, X + W, Y, X + W + 3, Y + H - 1);
            End
            Else GadDraw(GWi, GG);
          End;
        End;
        If Inn And (((SRW(GG + 14) And GACT_RELVERIFY) <> 0) Or (Wn[GWi].App > 0) Or (Wn[GWi].Kind = 1)) Then
          IdcmpSend(GWi, IDCMP_GADGETUP, 0, 0, GG);
      End;
    GS_GT :
      Begin
        GState := GS_NONE;
        If Not Wn[GWi].Used Then Exit;
        Lx := MouX - Wn[GWi].X; Ly := MouY - Wn[GWi].Y;
        GadBox(GWi, GG, X, Y, W, H);
        If InBox(Lx, Ly, X, Y, W, H) Then
        Begin
          Code := 0; Cls := 1;
          If GtClickX(GWi, GG, GGi, Lx, Ly, Code, Cls) And (Cls = IDCMP_GADGETUP) Then
            IdcmpSend(GWi, IDCMP_GADGETUP, Code, 0, GG);
        End;
      End;
    GS_PROP :
      Begin
        GState := GS_NONE;
        If Not Wn[GWi].Used Then Exit;
        SWW(SRL(GG + 34), SRW(SRL(GG + 34)) And Not $100);
        If ((SRW(GG + 14) And GACT_RELVERIFY) <> 0) Or (Wn[GWi].App > 0) Or (GtIndex(GG) >= 0) Then
          IdcmpSend(GWi, IDCMP_GADGETUP, GadCode(GG), 0, GG);
      End;
    GS_SYS :
      Begin
        GState := GS_NONE;
        Wi := GWi;
        If Not Wn[Wi].Used Then Exit;
        Lx := MouX - Wn[Wi].X; Ly := MouY - Wn[Wi].Y;
        If (Ly < 0) Or (Ly >= Wn[Wi].Bt) Or (Lx < 0) Or (Lx >= Wn[Wi].W) Then Exit;
        Case GSys Of
          SG_CLOSE : IdcmpSend(Wi, IDCMP_CLOSEWINDOW, 0, 0, 0);
          SG_DEPTH : If WinIsTop(Wi) Then WinToBack(Wi) Else WinToFront(Wi);
          SG_ZOOM :
            Begin
              X := Wn[Wi].ZX; Y := Wn[Wi].ZY; W := Wn[Wi].ZW; H := Wn[Wi].ZH;
              Wn[Wi].ZX := Wn[Wi].X; Wn[Wi].ZY := Wn[Wi].Y; Wn[Wi].ZW := Wn[Wi].W; Wn[Wi].ZH := Wn[Wi].H;
              If X < 0 Then X := Wn[Wi].X;
              If Y < 0 Then Y := Wn[Wi].Y;
              If W <= 0 Then W := Wn[Wi].W;
              If H <= 0 Then H := Wn[Wi].H;
              ChangeWin(Wi, X, Y, W, H);
              SWL(Wn[Wi].A + 24, SRL(Wn[Wi].A + 24) Xor WFLG_ZOOMED);
            End;
        End;
      End;
    GS_DRAG, GS_SIZE :
      Begin
        Wi := GWi;
        S := Wn[Wi].S;
        OutlineXor(S, GOx1, GOy1, GOx2, GOy2);
        GState := GS_NONE;
        If Wn[Wi].Used Then ChangeWin(Wi, GOx1, GOy1, GOx2 - GOx1 + 1, GOy2 - GOy1 + 1);
      End;
    GS_SDEPTH :
      Begin
        GState := GS_NONE;
        S := FrontScr;
        If (S > 0) And (MouY <= Sc[S].BarH) And (MouX >= Sc[S].W - 23) Then ScrToBack(S);
      End;
  Else
    Begin
      Wi := ActW;
      If (Wi > 0) And Wn[Wi].Used Then IdcmpSend(Wi, IDCMP_MOUSEBUTTONS, $E8, 0, 0);
    End;
  End;
End;

Procedure RightDown;
Var Wi : LongInt;
Begin
  If GState <> GS_NONE Then Exit;
  Wi := ActW;
  If (Wi < 1) Or Not Wn[Wi].Used Or (Wn[Wi].S <> FrontScr) Then Exit;
  If (SRL(Wn[Wi].A + 24) And WFLG_RMBTRAP) <> 0 Then
  Begin
    IdcmpSend(Wi, IDCMP_MOUSEBUTTONS, $69, IEQ_RBUTTON, 0);
    Exit;
  End;
  If (SRL(Wn[Wi].A + 28) <> 0) And Sc[Wn[Wi].S].ShowTitle Then MenuStart(Wi)
  Else IdcmpSend(Wi, IDCMP_MOUSEBUTTONS, $69, IEQ_RBUTTON, 0);
End;

Procedure RightUp;
Var Wi : LongInt;
Begin
  If GState = GS_MENU Then
  Begin
    MenuEnd;
    Exit;
  End;
  Wi := ActW;
  If (Wi > 0) And Wn[Wi].Used Then IdcmpSend(Wi, IDCMP_MOUSEBUTTONS, $E9, 0, 0);
End;

{ ---------------------------------------------------------- clavier }

Procedure KeyEvent(Raw, Up, Ch : LongInt);
Var Wi, B, S : LongInt;
Begin
  { qualificatifs }
  If (Raw >= $60) And (Raw <= $67) Then
  Begin
    B := 1 Shl (Raw - $60);
    If Raw = $62 Then
    Begin
      If Up = 0 Then Qual := Qual Xor IEQ_CAPS;
    End
    Else If Up <> 0 Then Qual := Qual And Not B Else Qual := Qual Or B;
  End;
  Wi := ActW;
  If (Wi > 0) And Not Wn[Wi].Used Then Wi := 0;
  If Up = 0 Then
  Begin
    { Amiga droite + M / N : ordre des ecrans }
    If (Qual And IEQ_LCMD) <> 0 Then
    Begin
      If (Ch = Ord('m')) Or (Ch = Ord('M')) Then
      Begin
        S := FrontScr;
        If S > 0 Then ScrToBack(S);
        Exit;
      End;
      If (Ch = Ord('n')) Or (Ch = Ord('N')) Then
      Begin
        If WbScr > 0 Then ScrToFront(WbScr);
        Exit;
      End;
    End;
    If (StrG <> 0) And (StrWi = Wi) And (Raw < $60) Then
    Begin
      StrKey(Raw, Ch);
      Exit;
    End;
    If (Wi > 0) And ((Qual And IEQ_RCMD) <> 0) And (Ch > 32) Then
      If MenuKey(Wi, Ch) Then Exit;
  End;
  If Wi = 0 Then Exit;
  If ConKeyHook(Wi, Raw, Up, Ch) Then Exit;
  If (Wn[Wi].App > 0) Then
  Begin
    IdcmpSend(Wi, IDCMP_RAWKEY, Raw Or (Up Shl 7), 0, Ch);
    Exit;
  End;
  If (Up = 0) And (Ch > 0) And (((Wn[Wi].Idcmp And IDCMP_VANILLAKEY) <> 0) Or (Wn[Wi].Kind = 1)) Then
  Begin
    IdcmpSend(Wi, IDCMP_VANILLAKEY, Ch, 0, 0);
    Exit;
  End;
  If (Wn[Wi].Idcmp And IDCMP_RAWKEY) <> 0 Then IdcmpSend(Wi, IDCMP_RAWKEY, Raw Or (Up Shl 7), 0, KeyPrev);
End;

{ ---------------------------------------------------------- file des entrees de l'hote }

Type
  TInEv = Record
    K, A, B, C : LongInt;
  End;

Var
  InQ : Array[0..511] Of TInEv;
  InW, InR : LongInt;
  BeepN : LongInt;
  BeepCol : LongInt;
  BeepMode : LongInt;
  MouseSwap : Boolean;                    { Prefs/Input : boutons inverses }                     { Prefs/Sound : 0 ecran, 1 son, 2 les deux }
  LastTick : LongInt;
  WbWant : Boolean;

Procedure WbOpenReq; Forward;
Procedure BeepSound; Forward;
Procedure KeyMatSet(Raw, Up : LongInt); Forward;
Procedure KeyLearn(Raw, Ch : LongInt); Forward;
Function WbCloseReq : Boolean; Forward;

{ appele par le fil de l'interface PM }
Procedure InPush(K, A, B, C : LongInt);
Var N : LongInt;
Begin
  N := (InW + 1) And 511;
  If N = InR Then Exit;
  InQ[InW].K := K; InQ[InW].A := A; InQ[InW].B := B; InQ[InW].C := C;
  InW := N;
End;

Procedure IntuiInput;
Var E : TInEv; Dx, Dy, X, Y, Cx, Cy : LongInt;
Begin
  While InR <> InW Do
  Begin
    E := InQ[InR];
    InR := (InR + 1) And 511;
    Case E.K Of
      1 : Begin
            Dx := E.A - MouHx; Dy := E.B - MouHy;
            MouHx := E.A; MouHy := E.B;
            { compteurs de la souris (port 1) }
            Cx := ((Joy0Dat And $FF) + Dx Div 2) And $FF;
            Cy := (((Joy0Dat Shr 8) And $FF) + Dy Div 2) And $FF;
            If (Dx <> 0) And (Dx Div 2 = 0) Then Cx := ((Joy0Dat And $FF) + Dx) And $FF;
            If (Dy <> 0) And (Dy Div 2 = 0) Then Cy := (((Joy0Dat Shr 8) And $FF) + Dy) And $FF;
            Joy0Dat := (Cy Shl 8) Or Cx;
            OutToScr(E.A, E.B, X, Y);
            If (X <> MouX) Or (Y <> MouY) Then
            Begin
              MouX := X; MouY := Y;
              If InputHandlers(2, $FF, Qual, Dx, Dy) Then MouseMoved;
            End;
          End;
      2 : Begin
            If MouseSwap And (E.A <= 1) Then E.A := 1 - E.A;
            Case E.A Of
              0 : MouseBtnL := E.B <> 0;
              1 : MouseBtnR := E.B <> 0;
            End;
            If E.A = 0 Then
            Begin
              If E.B <> 0 Then Qual := Qual Or IEQ_LBUTTON Else Qual := Qual And Not IEQ_LBUTTON;
              If InputHandlers(2, $68 Or ((1 - E.B) Shl 7), Qual, 0, 0) Then
                If E.B <> 0 Then MouseDown Else MouseUp;
            End
            Else If E.A = 1 Then
            Begin
              If E.B <> 0 Then Qual := Qual Or IEQ_RBUTTON Else Qual := Qual And Not IEQ_RBUTTON;
              If InputHandlers(2, $69 Or ((1 - E.B) Shl 7), Qual, 0, 0) Then
                If E.B <> 0 Then RightDown Else RightUp;
            End;
          End;
      3 : Begin
            KbdPush(E.A Or (E.B Shl 7));
            KeyLearn(E.A, E.C);
            KeyMatSet(E.A, E.B);
            If InputHandlers(1, E.A Or (E.B Shl 7), Qual, 0, 0) Then KeyEvent(E.A, E.B, E.C);
          End;
    End;
  End;
End;

Procedure IntuiFrame;
Var I, N, S, Wi, Vp : LongInt; Q : Array[0..127] Of THEv;
Begin
  IntuiInput;
  CompositeDirty;
  { evenements des applications de l'hote }
  If HEvN > 0 Then
  Begin
    N := HEvN;
    For I := 0 To N - 1 Do Q[I] := HEv[I];
    HEvN := 0;
    For I := 0 To N - 1 Do
      AppEvent(Q[I].App, Q[I].Wi, Q[I].Cls, Q[I].Code, Q[I].Qual, Q[I].IAdr, Q[I].Mx, Q[I].My);
    CompositeDirty;
  End;
  { tic toutes les 100 ms }
  If NowMs - LastTick >= 100 Then
  Begin
    LastTick := NowMs;
    Wi := ActW;
    If (Wi > 0) And Wn[Wi].Used Then IdcmpSend(Wi, IDCMP_INTUITICKS, 0, 0, 0);
    For I := 1 To MaxWin - 1 Do
      If Wn[I].Used And (Wn[I].App > 0) And (I <> Wi) Then HEvPush(Wn[I].App, I, IDCMP_INTUITICKS, 0, 0, 0, 0, 0);
  End;
  { souris dans les structures }
  S := FrontScr;
  If S > 0 Then
  Begin
    SWW(IntBase + 68, MouY); SWW(IntBase + 70, MouX);
    SWW(Sc[S].A + 16, MouY); SWW(Sc[S].A + 18, MouX);
    For I := 0 To Sc[S].ZN - 1 Do
    Begin
      Wi := Sc[S].Z[I];
      SWW(Wn[Wi].A + 12, MouY - Wn[Wi].Y); SWW(Wn[Wi].A + 14, MouX - Wn[Wi].X);
      SWW(Wn[Wi].A + 108, MouX - Wn[Wi].X - Wn[Wi].Bl); SWW(Wn[Wi].A + 110, MouY - Wn[Wi].Y - Wn[Wi].Bt);
    End;
  End;
  { DisplayBeep : la couleur 0 clignote }
  If BeepN > 0 Then
  Begin
    Dec(BeepN);
    If S > 0 Then
    Begin
      Vp := Sc[S].Vp;
      If (BeepN = 5) And (BeepMode >= 1) Then BeepSound;
      If (BeepN = 5) And (BeepMode = 1) Then BeepN := 0
      Else If BeepN = 5 Then
      Begin
        BeepCol := SRW(SRL(SRL(Vp + 4) + 4));
        SetRGB4X(Vp, 0, $FFF - BeepCol);
        VpColorsChanged(Vp);
      End
      Else If BeepN = 0 Then
      Begin
        SetRGB4X(Vp, 0, BeepCol);
        VpColorsChanged(Vp);
      End;
    End;
  End;
  If WbWant Then
  Begin
    WbWant := False;
    WbOpenReq;
  End;
  PtrUpdate;
End;

{ ---------------------------------------------------------- etiquettes }

Function SetFl(V, F, D : LongInt) : LongInt;
Begin
  If D <> 0 Then SetFl := V Or F Else SetFl := V And Not F;
End;

Function FindPubScr(NameA : LongInt) : LongInt;
Var I : LongInt; S : String;
Begin
  FindPubScr := WbScr;
  If NameA = 0 Then Exit;
  S := UpStr(SGetZ(NameA, 31));
  If (S = '') Or (S = 'WORKBENCH') Then Exit;
  FindPubScr := 0;
  For I := 1 To MaxScr Do
    If (Sc[I].A <> 0) And (UpStr(Sc[I].Pub) = S) Then FindPubScr := I;
End;

Procedure WinTags(Var N : TNewWin; Tags : LongInt);
Var T, D, K, S : LongInt;
Begin
  K := 0;
  While (Tags <> 0) And (K < 300) Do
  Begin
    Inc(K);
    T := SRL(Tags); D := SRL(Tags + 4);
    If T = 0 Then Exit;
    If T = 1 Then Begin Tags := Tags + 8; Continue; End;
    If T = 2 Then Begin Tags := D; Continue; End;
    If T = 3 Then Begin Tags := Tags + 8 + D * 8; Continue; End;
    Case T Of
      $80000064 : N.L := D;
      $80000065 : N.T := D;
      $80000066 : N.W := D;
      $80000067 : N.H := D;
      $80000068 : N.DPen := D And $FF;
      $80000069 : N.BPen := D And $FF;
      $8000006A : N.Idcmp := D;
      $8000006B : N.Flags := D;
      $8000006C : N.Gads := D;
      $8000006E : N.Title := D;
      $8000006F : N.STitle := D;
      $80000070 : N.Scr := D;
      $80000072 : N.MinW := D;
      $80000073 : N.MinH := D;
      $80000074 : N.MaxW := D;
      $80000075 : N.MaxH := D;
      $80000076 : N.InnerW := D;
      $80000077 : N.InnerH := D;
      $80000078 : Begin S := FindPubScr(D); If S > 0 Then N.Scr := Sc[S].A; End;
      $80000079 : N.Scr := D;
      $8000007D : N.Zoom := D;
      $80000081 : N.Flags := SetFl(N.Flags, WFLG_SIZEGADGET, D);
      $80000082 : N.Flags := SetFl(N.Flags, WFLG_DRAGBAR, D);
      $80000083 : N.Flags := SetFl(N.Flags, WFLG_DEPTHGADGET, D);
      $80000084 : N.Flags := SetFl(N.Flags, WFLG_CLOSEGADGET, D);
      $80000085 : N.Flags := SetFl(N.Flags, WFLG_BACKDROP, D);
      $80000086 : N.Flags := SetFl(N.Flags, WFLG_REPORTMOUSE, D);
      $80000087 : N.Flags := SetFl(N.Flags, WFLG_NOCAREREFRESH, D);
      $80000088 : N.Flags := SetFl(N.Flags, WFLG_BORDERLESS, D);
      $80000089 : N.Flags := SetFl(N.Flags, WFLG_ACTIVATE, D);
      $8000008A : N.Flags := SetFl(N.Flags, WFLG_RMBTRAP, D);
      $8000008C : N.Flags := SetFl(N.Flags, WFLG_SIMPLE_REFRESH, D);
      $8000008E : N.Flags := SetFl(N.Flags, WFLG_SIZEBRIGHT, D);
      $8000008F : N.Flags := SetFl(N.Flags, WFLG_SIZEBBOTTOM, D);
      $80000090 : N.AutoAdj := D <> 0;
      $80000091 : N.Flags := SetFl(N.Flags, WFLG_GIMMEZEROZERO, D);
      $80000093 : N.Flags := SetFl(N.Flags, WFLG_NEWLOOKMENUS, D);
    End;
    Tags := Tags + 8;
  End;
End;

{ ---------------------------------------------------------- appels d'Intuition }

Procedure ScrTags(Var N : TNewScr; Tags : LongInt);
Var T, D, K : LongInt;
Begin
  K := 0;
  While (Tags <> 0) And (K < 300) Do
  Begin
    Inc(K);
    T := SRL(Tags); D := SRL(Tags + 4);
    If T = 0 Then Exit;
    If T = 1 Then Begin Tags := Tags + 8; Continue; End;
    If T = 2 Then Begin Tags := D; Continue; End;
    If T = 3 Then Begin Tags := Tags + 8 + D * 8; Continue; End;
    Case T Of
      $80000023 : If D > 0 Then N.W := D;
      $80000024 : If D > 0 Then N.H := D;
      $80000025 : N.Dep := D;
      $80000028 : N.Title := D;
      $80000029 : N.Colors := D;
      $8000002B : N.Font := D;
      $8000002E : N.CustBm := D;
      $8000002F : N.Pub := SGetZ(D, 31);
      $80000032 : Begin N.DispId := D; N.Modes := D And $FFFF; End;
      $80000036 : N.ShowTitle := D <> 0;
      $80000037 : N.Behind := D <> 0;
      $80000038 : N.Quiet := D <> 0;
      $8000003A : N.Pens := D;
      $80000043 : N.Colors32 := D;
      $80000047 : If (D <> 0) And (WbScr > 0) Then
                  Begin
                    N.W := Sc[WbScr].W; N.H := Sc[WbScr].H; N.Dep := Sc[WbScr].Dep;
                    N.Prod := Sc[WbScr].Prod;
                  End;
    End;
    Tags := Tags + 8;
  End;
End;

Function DefScrH(Lace : Boolean) : LongInt;
Var H : LongInt;
Begin
  If BeamWant = 1 Then H := 256 Else H := 200;
  If Lace Then H := H * 2;
  DefScrH := H;
End;

Function OpenScreenCall(Ns, Tags : LongInt) : LongInt;
Var N : TNewScr; S, Ty : LongInt;
Begin
  NsDefaults(N);
  N.Owner := CurT;
  N.W := -1; N.H := -1;
  If Ns <> 0 Then
  Begin
    N.W := SRWs(Ns + 4); N.H := SRWs(Ns + 6); N.Dep := SRWs(Ns + 8);
    N.Modes := SRW(Ns + 12); Ty := SRW(Ns + 14);
    N.Font := SRL(Ns + 16); N.Title := SRL(Ns + 20);
    If (Ty And $40) <> 0 Then N.CustBm := SRL(Ns + 28);
    N.ShowTitle := (Ty And $10) <> 0;
    N.Behind := (Ty And $80) <> 0;
    N.Quiet := (Ty And $100) <> 0;
    If (Ty And $1000) <> 0 Then ScrTags(N, SRL(Ns + 32));
  End;
  ScrTags(N, Tags);
  If N.DispId <> 0 Then N.Modes := N.DispId And $FFFF;
  If N.W <= 0 Then
  Begin
    If ((N.Modes And $8000) <> 0) Or N.Prod Then N.W := 640 Else N.W := 320;
  End;
  If N.H <= 0 Then
  Begin
    If N.Prod Then N.H := 480 Else N.H := DefScrH((N.Modes And 4) <> 0);
  End;
  If N.Dep <= 0 Then N.Dep := 2;
  N.ShowTitle := N.ShowTitle Or (Ns = 0);
  If (Ns = 0) And HasTag(Tags, $80000036) Then N.ShowTitle := TagData(Tags, $80000036, 1) <> 0;
  S := OpenScrX(N);
  If S = 0 Then OpenScreenCall := 0 Else OpenScreenCall := Sc[S].A;
End;

Function OpenWindowCall(Nw, Tags : LongInt) : LongInt;
Var N : TNewWin; Wi, Ty, S : LongInt;
Begin
  NwDefaults(N);
  If Nw <> 0 Then
  Begin
    N.L := SRWs(Nw); N.T := SRWs(Nw + 2); N.W := SRWs(Nw + 4); N.H := SRWs(Nw + 6);
    N.DPen := SRB(Nw + 8); N.BPen := SRB(Nw + 9);
    If N.DPen = 255 Then N.DPen := -1;
    If N.BPen = 255 Then N.BPen := -1;
    N.Idcmp := SRL(Nw + 10); N.Flags := SRL(Nw + 14);
    N.Gads := SRL(Nw + 18); N.Title := SRL(Nw + 26);
    Ty := SRW(Nw + 46);
    If Ty = $F Then N.Scr := SRL(Nw + 30);
    N.MinW := SRWs(Nw + 38); N.MinH := SRWs(Nw + 40);
    N.MaxW := SRW(Nw + 42); N.MaxH := SRW(Nw + 44);
    If (N.Flags And $40000) <> 0 Then WinTags(N, SRL(Nw + 48));
  End
  Else
  Begin
    N.MinW := 0; N.MinH := 0; N.MaxW := 0; N.MaxH := 0;
    N.W := 0; N.H := 0;
  End;
  WinTags(N, Tags);
  If N.Scr = 0 Then
  Begin
    If WbScr = 0 Then WbOpenReq;
    S := WbScr;
    If S > 0 Then N.Scr := Sc[S].A;
  End;
  If (Nw = 0) And (N.MaxW = 0) Then N.MaxW := -1;
  If (Nw = 0) And (N.MaxH = 0) Then N.MaxH := -1;
  If (Nw = 0) And (N.MinW = 0) Then N.MinW := 40;
  If (Nw = 0) And (N.MinH = 0) Then N.MinH := 20;
  If N.MaxW = $FFFF Then N.MaxW := -1;
  If N.MaxH = $FFFF Then N.MaxH := -1;
  Wi := OpenWinX(N);
  If Wi = 0 Then OpenWindowCall := 0 Else OpenWindowCall := Wn[Wi].A;
End;

Procedure RemoveIdcmp(Wi : LongInt);
Var P, M, Nx, Sg : LongInt;
Begin
  P := SRL(Wn[Wi].A + 86);
  If P = 0 Then Exit;
  M := SRL(P + 20);
  While (M <> 0) And (SRL(M) <> 0) Do
  Begin
    Nx := SRL(M);
    If (SRL(M + 14) = IReplyPort) And (SRL(M + 44) = Wn[Wi].A) Then
    Begin
      RemoveL(M);
      FreeMemX(M, 56);
    End;
    M := Nx;
  End;
  If Wn[Wi].OwnPort Then
  Begin
    Sg := SRB(P + 15);
    If SRL(P + 16) <> 0 Then SWL(SRL(P + 16) + 18, SRL(SRL(P + 16) + 18) And Not (1 Shl Sg));
    FreeMemX(P, 34);
  End;
  Wn[Wi].OwnPort := False;
  Wn[Wi].Pending := 0;
  SWL(Wn[Wi].A + 86, 0);
End;

{ adresse de l'article d'un numero de menu }
Function ItemAddr(Strip, Num : LongInt) : LongInt;
Var M, It, Mi, Ii, Si : LongInt;
Begin
  ItemAddr := 0;
  If (Num And $FFFF) = $FFFF Then Exit;
  Mi := Num And $1F; Ii := (Num Shr 5) And $3F; Si := (Num Shr 11) And $1F;
  M := MenuNth(Strip, Mi);
  If M = 0 Then Exit;
  If Ii = $3F Then Begin ItemAddr := M; Exit; End;
  It := ItemNth(SRL(M + 18), Ii);
  If It = 0 Then Exit;
  If (Si <> $1F) And (SRL(It + 28) <> 0) Then It := ItemNth(SRL(It + 28), Si);
  ItemAddr := It;
End;

Procedure OnOffMenu(Wi, Num : LongInt; On : Boolean);
Var M, It, Mi, Ii, Si, F : LongInt;
Begin
  If Wi = 0 Then Exit;
  Mi := Num And $1F; Ii := (Num Shr 5) And $3F; Si := (Num Shr 11) And $1F;
  M := MenuNth(SRL(Wn[Wi].A + 28), Mi);
  If M = 0 Then Exit;
  If Ii = $3F Then
  Begin
    F := SRW(M + 12);
    If On Then F := F Or 1 Else F := F And Not 1;
    SWW(M + 12, F);
    Exit;
  End;
  It := ItemNth(SRL(M + 18), Ii);
  If It = 0 Then Exit;
  If (Si <> $1F) And (SRL(It + 28) <> 0) Then It := ItemNth(SRL(It + 28), Si);
  If It = 0 Then Exit;
  F := SRW(It + 12);
  If On Then F := F Or $10 Else F := F And Not $10;
  SWW(It + 12, F);
End;

Function AddGList(Wi, G, Pos, Num : LongInt) : LongInt;
Var L, P, K, Last : LongInt;
Begin
  AddGList := 0;
  If (Wi = 0) Or (G = 0) Then Exit;
  Last := G; K := 1;
  While (SRL(Last) <> 0) And ((Num < 0) Or (K < Num)) And (K < 512) Do
  Begin
    Last := SRL(Last); Inc(K);
  End;
  L := Wn[Wi].A + 62;
  K := 0;
  While (SRL(L) <> 0) And ((Pos < 0) Or (Pos > K)) And (K < 512) Do
  Begin
    L := SRL(L); Inc(K);
  End;
  P := SRL(L);
  SWL(Last, P);
  SWL(L, G);
  AddGList := K;
End;

Function RemGList(Wi, G, Num : LongInt) : LongInt;
Var L, K, Last, I : LongInt;
Begin
  RemGList := -1;
  If (Wi = 0) Or (G = 0) Then Exit;
  L := Wn[Wi].A + 62; K := 0;
  While (SRL(L) <> 0) And (SRL(L) <> G) And (K < 512) Do
  Begin
    L := SRL(L); Inc(K);
  End;
  If SRL(L) <> G Then Exit;
  Last := G; I := 1;
  While (SRL(Last) <> 0) And ((Num < 0) Or (I < Num)) And (I < 512) Do
  Begin
    Last := SRL(Last); Inc(I);
  End;
  SWL(L, SRL(Last));
  SWL(Last, 0);
  If (StrG <> 0) Then StrDeactivate(False, 0);
  RemGList := K;
End;

Procedure GadOnOff(Wi, G : LongInt; On : Boolean);
Var X, Y, W, H : LongInt;
Begin
  If On Then SWW(G + 12, SRW(G + 12) And Not GFLG_DISABLED)
  Else SWW(G + 12, SRW(G + 12) Or GFLG_DISABLED);
  If (Wi > 0) And Wn[Wi].Used Then
  Begin
    If On Then
    Begin
      GadBox(Wi, G, X, Y, W, H);
      WFill(Wi, X, Y, X + W - 1, Y + H - 1, Sc[Wn[Wi].S].Pens[P_BACK]);
    End;
    GadDraw(Wi, G);
  End;
End;

{ texte d'un IntuiText (chaine des lignes) }
Function ITextStr(It : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (It <> 0) And (K < 20) Do
  Begin
    If S <> '' Then S := S + Chr(10);
    S := S + SGetZ(SRL(It + 12), 120);
    It := SRL(It + 16); Inc(K);
  End;
  ITextStr := Copy(S, 1, 255);
End;

Function FmtStr : String;
Var S : String; I, N : LongInt;
Begin
  N := FmtN;
  If N > 255 Then N := 255;
  S[0] := Chr(N);
  For I := 1 To N Do S[I] := FmtBig[I - 1];
  FmtStr := S;
End;

{ requete bloquante pour une tache de l'Amiga ; resultat dans R[0] }
Procedure ReqBlocking(S : LongInt; Title, Body, Gads : String; IsBool : Boolean);
Var T, Rr : LongInt;
Begin
  T := CurT;
  If (T < 0) Or (RunLevel <> 0) Or (SrS <> 0) Then
  Begin
    Rr := EasyOpen(S, Title, Body, Gads, 0, -1);
    If Rr = 0 Then Begin R[0] := 0; Exit; End;
    While Not Rq[Rr].Done And Not AbortAll Do SpinLine;
    R[0] := Rq[Rr].Res;
    ReqClose(Rr);
    Exit;
  End;
  If (Pend[T].Op = 7) Then
  Begin
    Rr := Pend[T].Val;
    If Rq[Rr].Used And Rq[Rr].Done Then
    Begin
      R[0] := Rq[Rr].Res;
      ReqClose(Rr);
      Pend[T].Op := 0;
      Exit;
    End;
    If Rq[Rr].Used Then
    Begin
      If BlockRetry(TK_BLOCK, 0) Then ;
      Exit;
    End;
    Pend[T].Op := 0;
  End;
  Rr := EasyOpen(S, Title, Body, Gads, 0, T);
  If Rr = 0 Then Begin R[0] := 0; Exit; End;
  Pend[T].Op := 7; Pend[T].Val := Rr; Pend[T].Done := False;
  If BlockRetry(TK_BLOCK, 0) Then ;
  If IsBool Then ;
End;

Function WinScr(Win : LongInt) : LongInt;
Var Wi : LongInt;
Begin
  Wi := WinOf(Win);
  If Wi > 0 Then WinScr := Wn[Wi].S Else WinScr := WbScr;
End;

Function EasyText(Es, Args : LongInt; Var Title, Body, Gads : String) : Boolean;
Var A : LongInt;
Begin
  EasyText := False;
  If Es = 0 Then Exit;
  If SRL(Es + 8) <> 0 Then Title := SGetZ(SRL(Es + 8), 80) Else Title := 'Requ'#136'te';
  Title := L1(Title);
  A := DoFmt(SRL(Es + 12), Args, False);
  Body := FmtStr;
  A := DoFmt(SRL(Es + 16), A, False);
  Gads := FmtStr;
  EasyText := True;
End;

Procedure IntuitionFn(K : LongInt);
Var Wi, S, A, B, C, I, N, G, X, Y, W, H : LongInt; T1, T2, T3 : String;
Begin
  Case K Of
    5, 6 : ;                                                    { OpenIntuition, Intuition }
    7 : R[0] := AddGList(WinOf(R[8]), R[9], R[0], 1);           { AddGadget }
    73 : R[0] := AddGList(WinOf(R[8]), R[9], R[0], R[1]);       { AddGList }
    38 : R[0] := RemGList(WinOf(R[8]), R[9], 1);                { RemoveGadget }
    74 : R[0] := RemGList(WinOf(R[8]), R[9], R[0]);             { RemoveGList }
    37 : RefreshGads(WinOf(R[9]), R[8], -1);                    { RefreshGadgets }
    72 : RefreshGads(WinOf(R[9]), R[8], R[0]);                  { RefreshGList }
    29, 31 : GadOnOff(WinOf(R[9]), R[8], K = 31);               { OffGadget, OnGadget }
    8, 43 : R[0] := -1;                                         { ClearDMRequest, SetDMRequest }
    9 : Begin                                                   { ClearMenuStrip }
          Wi := WinOf(R[8]);
          If (GState = GS_MENU) And (MnWi = Wi) Then MenuEnd;
          SWL(R[8] + 28, 0);
        End;
    44, 117 : Begin SWL(R[8] + 28, R[9]); R[0] := -1; End;      { SetMenuStrip, ResetMenuStrip }
    10 : Begin                                                  { ClearPointer }
          Wi := WinOf(R[8]);
          If Wi > 0 Then Begin Wn[Wi].PtrD := 0; Wn[Wi].Busy := False; End;
        End;
    45 : Begin                                                  { SetPointer }
          Wi := WinOf(R[8]);
          If Wi > 0 Then
          Begin
            Wn[Wi].PtrD := R[9]; Wn[Wi].PtrH := R[0]; Wn[Wi].PtrW := R[1];
            Wn[Wi].PtrX := Sx16(R[2]); Wn[Wi].PtrY := Sx16(R[3]);
            PtrCur := -1;
          End;
        End;
    136 : Begin                                                 { SetWindowPointerA }
          Wi := WinOf(R[8]);
          If Wi > 0 Then
          Begin
            Wn[Wi].Busy := TagData(R[9], $80000098, 0) <> 0;
            Wn[Wi].PtrD := 0;
          End;
        End;
    11 : Begin CloseScrX(ScrOf(R[8])); R[0] := -1; End;         { CloseScreen }
    12 : Begin                                                  { CloseWindow }
          Wi := WinOf(R[8]);
          If (GState <> GS_NONE) And (GWi = Wi) Then GState := GS_NONE;
          If (GState = GS_MENU) And (MnWi = Wi) Then GState := GS_NONE;
          If StrWi = Wi Then Begin StrWi := 0; StrG := 0; End;
          CloseWinX(Wi);
        End;
    13 : If WbCloseReq Then R[0] := -1 Else R[0] := 0;          { CloseWorkBench }
    14 : Begin                                                  { CurrentTime }
          If R[8] <> 0 Then SWL(R[8], AmigaSecs);
          If R[9] <> 0 Then SWL(R[9], (NowMs Mod 1000) * 1000);
        End;
    15, 137 : Begin                                             { DisplayAlert, TimedDisplayAlert }
          A := R[8]; T1 := ''; N := 0;
          If K = 137 Then A := R[8];
          While (A <> 0) And (N < 8) Do
          Begin
            T2 := SGetZ(A + 3, 79);
            If T1 <> '' Then T1 := T1 + Chr(10);
            T1 := T1 + T2;
            A := A + 3 + Length(T2) + 1;
            If SRB(A) = 0 Then A := 0 Else Inc(A);
            Inc(N);
          End;
          If (R[0] And $80000000) <> 0 Then T2 := 'Red'#130'marrer' Else T2 := 'Continuer|Annuler';
          ReqBlocking(FrontScr, 'Alerte du syst'#138'me', T1 + Chr(10) + 'Code ' + HexL(R[0]), L1(T2), True);
          If R[0] <> 0 Then R[0] := -1;
        End;
    16 : Begin BeepN := 6; R[0] := 0; End;                      { DisplayBeep }
    17 : Begin                                                  { DoubleClick }
          A := (R[2] - R[0]) * 1000 + (R[3] - R[1]) Div 1000;
          If (A >= 0) And (A <= 500) Then R[0] := -1 Else R[0] := 0;
        End;
    18 : DrawBorderRp(R[8], R[9], Sx16(R[0]), Sx16(R[1]));      { DrawBorder }
    19, 103 : DrawImageRp(R[8], R[9], Sx16(R[0]), Sx16(R[1]));  { DrawImage, DrawImageState }
    105 : Begin                                                 { EraseImage }
          RpSet(R[8]);
          If GOk And (R[9] <> 0) Then
          Begin
            GMode := JAM2;
            GRect(Sx16(R[0]) + SRWs(R[9]), Sx16(R[1]) + SRWs(R[9] + 2), Sx16(R[0]) + SRWs(R[9]) + SRWs(R[9] + 4) - 1, Sx16(R[1]) + SRWs(R[9] + 2) + SRWs(R[9] + 6) - 1, 0);
            GDone;
          End;
        End;
    104 : R[0] := -1;                                           { PointInImage }
    36 : PrintITextRp(R[8], R[9], Sx16(R[0]), Sx16(R[1]));      { PrintIText }
    55 : R[0] := ITextLen(R[8]);                                { IntuiTextLength }
    20 : ;                                                      { EndRequest }
    23 : SFill(R[8], 112, 0);                                   { InitRequester }
    40 : R[0] := -1;                                            { Request }
    21, 22 : Begin                                              { GetDefPrefs, GetPrefs }
          A := R[8]; N := MinL(R[0], 232);
          SFill(A, N, 0);
          If N > 1 Then SWB(A, 8);
          If N > 4 Then SWW(A + 2, 9600);
          If N > 28 Then
          Begin
            SWL(A + 4, 0); SWL(A + 8, 40000); SWL(A + 12, 0); SWL(A + 16, 500000);
            SWL(A + 20, 0); SWL(A + 24, 500000);
          End;
          If N > 118 Then
          Begin
            SWW(A + 102, PtrCols[0]); SWW(A + 104, PtrCols[1]); SWW(A + 106, PtrCols[2]);
            For I := 0 To 3 Do SWW(A + 110 + I * 2, WbCols[I]);
          End;
          R[0] := A;
        End;
    54 : R[0] := R[8];                                          { SetPrefs }
    24 : R[0] := ItemAddr(R[8], R[0]);                          { ItemAddress }
    25 : Begin                                                  { ModifyIDCMP }
          Wi := WinOf(R[8]);
          R[0] := -1;
          If Wi = 0 Then Exit;
          Wn[Wi].Idcmp := R[0];
          SWL(R[8] + 82, R[0]);
          If R[0] = 0 Then RemoveIdcmp(Wi)
          Else If (SRL(R[8] + 86) = 0) And (CurTaskAdr <> 0) Then
          Begin
            A := AllocSignalX(CurTaskAdr, -1);
            If A >= 0 Then
            Begin
              SWL(R[8] + 86, NewPortX(A, CurTaskAdr));
              Wn[Wi].OwnPort := True;
            End
            Else R[0] := 0;
          End;
          Wn[Wi].Idcmp := SRL(R[8] + 82);
          R[0] := -1;
        End;
    26, 78 : Begin                                              { ModifyProp, NewModifyProp }
          A := SRL(R[8] + 34);
          If A <> 0 Then
          Begin
            SWW(A, (SRW(A) And $FF00) Or (R[0] And $FF));
            SWW(A + 2, R[1]); SWW(A + 4, R[2]); SWW(A + 6, R[3]); SWW(A + 8, R[4]);
          End;
          Wi := WinOf(R[9]);
          If Wi > 0 Then GadDraw(Wi, R[8]);
        End;
    27, 132 : ;                                                 { MoveScreen, ScreenPosition }
    28 : Begin                                                  { MoveWindow }
          Wi := WinOf(R[8]);
          If Wi > 0 Then ChangeWin(Wi, Wn[Wi].X + Sx16(R[0]), Wn[Wi].Y + Sx16(R[1]), Wn[Wi].W, Wn[Wi].H);
        End;
    48 : Begin                                                  { SizeWindow }
          Wi := WinOf(R[8]);
          If Wi > 0 Then ChangeWin(Wi, Wn[Wi].X, Wn[Wi].Y, Wn[Wi].W + Sx16(R[0]), Wn[Wi].H + Sx16(R[1]));
        End;
    81 : Begin                                                  { ChangeWindowBox }
          Wi := WinOf(R[8]);
          If Wi > 0 Then ChangeWin(Wi, Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]));
        End;
    84 : Begin                                                  { ZipWindow }
          Wi := WinOf(R[8]);
          If Wi > 0 Then
          Begin
            X := Wn[Wi].ZX; Y := Wn[Wi].ZY; W := Wn[Wi].ZW; H := Wn[Wi].ZH;
            Wn[Wi].ZX := Wn[Wi].X; Wn[Wi].ZY := Wn[Wi].Y; Wn[Wi].ZW := Wn[Wi].W; Wn[Wi].ZH := Wn[Wi].H;
            If W > 0 Then ChangeWin(Wi, X, Y, W, H);
          End;
        End;
    53 : Begin                                                  { WindowLimits }
          Wi := WinOf(R[8]);
          If Wi > 0 Then
          Begin
            If R[0] > 0 Then Wn[Wi].MinW := R[0];
            If R[1] > 0 Then Wn[Wi].MinH := R[1];
            If (R[2] And $FFFF) > 0 Then Wn[Wi].MaxW := MinL(R[2] And $FFFF, Sc[Wn[Wi].S].W);
            If (R[3] And $FFFF) > 0 Then Wn[Wi].MaxH := MinL(R[3] And $FFFF, Sc[Wn[Wi].S].H);
          End;
          R[0] := -1;
        End;
    30, 32 : OnOffMenu(WinOf(R[8]), R[0], K = 32);              { OffMenu, OnMenu }
    33 : R[0] := OpenScreenCall(R[8], 0);                       { OpenScreen }
    102 : R[0] := OpenScreenCall(R[8], R[9]);                   { OpenScreenTagList }
    34 : R[0] := OpenWindowCall(R[8], 0);                       { OpenWindow }
    101 : R[0] := OpenWindowCall(R[8], R[9]);                   { OpenWindowTagList }
    35 : Begin                                                  { OpenWorkBench }
          If WbScr = 0 Then WbOpenReq;
          If WbScr > 0 Then R[0] := Sc[WbScr].A Else R[0] := 0;
        End;
    39 : Begin                                                  { ReportMouse }
          A := R[8];
          If A <> 0 Then
          Begin
            If (R[0] And $FFFF) <> 0 Then SWL(A + 24, SRL(A + 24) Or WFLG_REPORTMOUSE)
            Else SWL(A + 24, SRL(A + 24) And Not WFLG_REPORTMOUSE);
          End;
        End;
    41 : ScrToBack(ScrOf(R[8]));                                { ScreenToBack }
    42 : ScrToFront(ScrOf(R[8]));                               { ScreenToFront }
    131 : If (R[0] And 1) <> 0 Then ScrToBack(ScrOf(R[8])) Else ScrToFront(ScrOf(R[8]));
    56 : If WbScr > 0 Then ScrToBack(WbScr);                     { WBenchToBack }
    57 : If WbScr > 0 Then ScrToFront(WbScr);                    { WBenchToFront }
    46 : Begin                                                  { SetWindowTitles }
          Wi := WinOf(R[8]);
          If Wi > 0 Then
          Begin
            If R[9] <> -1 Then SWL(R[8] + 32, R[9]);
            If R[10] <> -1 Then SWL(R[8] + 104, R[10]);
            DrawFrame(Wi);
            If ActW = Wi Then BarRefresh(Wn[Wi].S);
          End;
        End;
    47 : Begin                                                  { ShowTitle }
          S := ScrOf(R[8]);
          If S > 0 Then
          Begin
            Sc[S].ShowTitle := R[0] <> 0;
            OwnBuild(S);
            If Sc[S].ShowTitle Then DrawBar(S);
            Composite(S, 0, 0, Sc[S].W - 1, Sc[S].BarH);
          End;
        End;
    49 : R[0] := IntBase + 34;                                  { ViewAddress }
    50 : Begin                                                  { ViewPortAddress }
          Wi := WinOf(R[8]);
          If Wi > 0 Then R[0] := Sc[Wn[Wi].S].Vp Else R[0] := 0;
        End;
    51 : WinToBack(WinOf(R[8]));                                { WindowToBack }
    52 : WinToFront(WinOf(R[8]));                               { WindowToFront }
    80 : WinToFront(WinOf(R[8]));                               { MoveWindowInFrontOf }
    75 : ActivateWin(WinOf(R[8]));                              { ActivateWindow }
    76 : DrawFrame(WinOf(R[8]));                                { RefreshWindowFrame }
    77 : Begin                                                  { ActivateGadget }
          Wi := WinOf(R[9]);
          R[0] := 0;
          If (Wi > 0) And (R[8] <> 0) And ((SRW(R[8] + 16) And 7) = GTYP_STR) Then
          Begin
            StrActivate(Wi, R[8], -1);
            R[0] := -1;
          End;
        End;
    58 : Begin                                                  { AutoRequest }
          T1 := ITextStr(R[9]);
          T2 := ITextStr(R[10]); T3 := ITextStr(R[11]);
          If (R[10] <> 0) And (R[11] <> 0) Then T2 := T2 + '|' + T3
          Else If R[10] = 0 Then T2 := T3;
          ReqBlocking(WinScr(R[8]), L1('Requ'#136'te syst'#138'me'), T1, T2, True);
          If (R[10] <> 0) And (R[0] <> 0) Then R[0] := -1 Else R[0] := 0;
        End;
    60 : Begin                                                  { BuildSysRequest }
          T1 := ITextStr(R[9]);
          T2 := ITextStr(R[10]); T3 := ITextStr(R[11]);
          If (R[10] <> 0) And (R[11] <> 0) Then T2 := T2 + '|' + T3
          Else If R[10] = 0 Then T2 := T3;
          A := EasyOpen(WinScr(R[8]), L1('Requ'#136'te syst'#138'me'), T1, T2, 0, -1);
          R[0] := 0;
          If A > 0 Then
          Begin
            Rq[A].Built := True;
            R[0] := Wn[Rq[A].Wi].A;
          End;
        End;
    62 : Begin                                                  { FreeSysRequest }
          Wi := WinOf(R[8]);
          A := ReqWin(Wi);
          If A > 0 Then ReqClose(A);
        End;
    98 : Begin                                                  { EasyRequestArgs }
          If (CurT >= 0) And (Pend[CurT].Op = 7) Then
          Begin
            ReqBlocking(0, '', '', '', False);
            Exit;
          End;
          If Not EasyText(R[9], R[11], T1, T2, T3) Then Begin R[0] := -1; Exit; End;
          ReqBlocking(WinScr(R[8]), T1, T2, T3, False);
        End;
    99 : Begin                                                  { BuildEasyRequestArgs }
          R[0] := 0;
          If Not EasyText(R[9], R[11], T1, T2, T3) Then Exit;
          A := EasyOpen(WinScr(R[8]), T1, T2, T3, 0, -1);
          If A > 0 Then
          Begin
            Rq[A].Built := True;
            R[0] := Wn[Rq[A].Wi].A;
          End;
        End;
    100 : Begin                                                 { SysReqHandler }
          Wi := WinOf(R[8]);
          A := ReqWin(Wi);
          R[0] := -2;
          If A = 0 Then Exit;
          If Not Rq[A].Done And (R[0] <> 0) And False Then ;
          If Rq[A].Done Then R[0] := Rq[A].Res;
        End;
    59, 61 : ;                                                  { BeginRefresh, EndRefresh }
    63, 64, 65 : RethinkX;                                      { MakeScreen, RemakeDisplay, RethinkDisplay }
    66 : Begin                                                  { AllocRemember }
          A := AllocMemX(12, MEMF_PUBLIC Or MEMF_CLEAR);
          B := AllocMemX(R[0], R[1]);
          If (A = 0) Or (B = 0) Then Begin R[0] := 0; Exit; End;
          SWL(A + 4, R[0]); SWL(A + 8, B);
          SWL(A, SRL(R[8]));
          SWL(R[8], A);
          R[0] := B;
        End;
    68 : Begin                                                  { FreeRemember }
          A := SRL(R[8]); N := 0;
          While (A <> 0) And (N < 10000) Do
          Begin
            B := SRL(A);
            If R[0] <> 0 Then FreeMemX(SRL(A + 8), SRL(A + 4));
            FreeMemX(A, 12);
            A := B; Inc(N);
          End;
          SWL(R[8], 0);
        End;
    67 : ;                                                      { AlohaWorkbench }
    69 : R[0] := 0;                                             { LockIBase }
    70 : ;
    71 : Begin                                                  { GetScreenData }
          S := ScrOf(R[9]);
          If S = 0 Then S := WbScr;
          If S = 0 Then Begin R[0] := 0; Exit; End;
          SCopy(Sc[S].A, R[8], MinL(R[0], 346));
          R[0] := -1;
        End;
    79 : Begin                                                  { QueryOverscan }
          If (R[8] And $8000) <> 0 Then W := 640 Else W := 320;
          If R[8] = $39024 Then Begin W := 640; H := 480; End
          Else H := DefScrH((R[8] And 4) <> 0);
          SWW(R[9], 0); SWW(R[9] + 2, 0); SWW(R[9] + 4, W - 1); SWW(R[9] + 6, H - 1);
          R[0] := -1;
        End;
    82 : R[0] := 0;                                             { SetEditHook }
    83 : R[0] := 5;                                             { SetMouseQueue }
    85 : Begin                                                  { LockPubScreen }
          S := FindPubScr(R[8]);
          If (S = 0) And (R[8] = 0) Then
          Begin
            WbOpenReq;
            S := WbScr;
          End;
          If S > 0 Then
          Begin
            Inc(Sc[S].Locks);
            R[0] := Sc[S].A;
          End
          Else R[0] := 0;
        End;
    86 : Begin                                                  { UnlockPubScreen }
          S := ScrOf(R[9]);
          If (S = 0) And (R[8] <> 0) Then S := FindPubScr(R[8]);
          If (S > 0) And (Sc[S].Locks > 0) Then Dec(Sc[S].Locks);
        End;
    87 : R[0] := IntBase + 200;                                 { LockPubScreenList }
    88 : ;
    89, 97 : Begin                                              { NextPubScreen, GetDefaultPubScreen }
          If K = 89 Then A := R[9] Else A := R[8];
          If A <> 0 Then SPutZ(A, 'Workbench');
          R[0] := A;
        End;
    90 : ;
    91 : R[0] := 0;
    92 : R[0] := 0;
    93 : Begin                                                  { ObtainGIRPort }
          R[0] := 0;
          If R[8] <> 0 Then
          Begin
            Wi := WinOf(SRL(R[8] + 4));
            If Wi > 0 Then R[0] := Wn[Wi].A + WO_RP;
          End;
        End;
    94, 95, 134, 138 : ;
    106, 108, 109, 110, 111, 113, 135 : R[0] := 0;              { BOOPSI : non gere }
    107, 114, 118 : ;
    119 : R[0] := -1;
    115 : Begin                                                 { GetScreenDrawInfo }
          S := ScrOf(R[8]);
          If S > 0 Then R[0] := Sc[S].Dri Else R[0] := 0;
        End;
    116 : ;
    128 : Begin                                                 { AllocScreenBuffer }
          S := ScrOf(R[8]);
          R[0] := 0;
          If S = 0 Then Exit;
          A := AllocMemX(8, MEMF_PUBLIC Or MEMF_CLEAR);
          If (R[0] And 1) <> 0 Then B := Sc[S].Bm
          Else If R[9] <> 0 Then B := R[9]
          Else
          Begin
            B := AllocBitMapX(Sc[S].W, Sc[S].H, Sc[S].Dep, 0);
            If (R[0] And 2) <> 0 Then BitBlt(Sc[S].Bm, 0, 0, B, 0, 0, Sc[S].W, Sc[S].H, $C0, $FF, 0, 0);
          End;
          SWL(A, B);
          R[0] := A;
        End;
    129 : If R[9] <> 0 Then FreeMemX(R[9], 8);                  { FreeScreenBuffer }
    130 : Begin                                                 { ChangeScreenBuffer }
          S := ScrOf(R[8]);
          If (S > 0) And (R[9] <> 0) Then
          Begin
            SWL(SRL(Sc[S].Vp + 36) + 4, SRL(R[9]));
            If S = FrontScr Then RethinkX;
          End;
          R[0] := -1;
        End;
    133 : Begin                                                 { ScrollWindowRaster }
          Wi := WinOf(R[9]);
          If Wi > 0 Then
          Begin
            RpSet(Wn[Wi].A + WO_RP);
            If GOk Then
            Begin
              GScroll(Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), Sx16(R[4]), Sx16(R[5]));
              GDone;
            End;
          End;
        End;
  Else
    R[0] := 0;
  End;
  If (C = 0) And (G = 0) Then ;
End;

{ ---------------------------------------------------------- layers.library }

Procedure LayersFn(K : LongInt);
Var A, Rp, L, I : LongInt;
Begin
  Case K Of
    6, 7, 31, 32 : Begin                                        { CreateUpfront/BehindLayer }
          A := AllocMemX(160 + 100, MEMF_PUBLIC Or MEMF_CLEAR);
          Rp := A + 160;
          InitRpX(Rp);
          SWL(Rp, A); SWL(Rp + 4, R[9]);
          SWL(A + 12, Rp);
          SWW(A + 16, R[0]); SWW(A + 18, R[1]); SWW(A + 20, R[2]); SWW(A + 22, R[3]);
          SWW(A + 30, R[4]);
          LayNew(A, Sx16(R[0]), Sx16(R[1]), Sx16(R[0]), Sx16(R[1]), Sx16(R[2]), Sx16(R[3]), -1);
          R[0] := A;
        End;
    8, 9, 28 : R[0] := -1;                                      { Upfront, Behind, MoveInFrontOf }
    10 : Begin                                                  { MoveLayer : A1 couche, D0 dx, D1 dy }
          L := LayIdx(R[9]);
          If L >= 0 Then
          Begin
            LyOx[L] := LyOx[L] + Sx16(R[0]); LyOy[L] := LyOy[L] + Sx16(R[1]);
            LyX1[L] := LyX1[L] + Sx16(R[0]); LyX2[L] := LyX2[L] + Sx16(R[0]);
            LyY1[L] := LyY1[L] + Sx16(R[1]); LyY2[L] := LyY2[L] + Sx16(R[1]);
          End;
          R[0] := -1;
        End;
    11 : Begin                                                  { SizeLayer }
          L := LayIdx(R[9]);
          If L >= 0 Then
          Begin
            LyX2[L] := LyX2[L] + Sx16(R[0]); LyY2[L] := LyY2[L] + Sx16(R[1]);
          End;
          R[0] := -1;
        End;
    30 : R[0] := -1;
    12, 13, 14 : R[0] := -1;                                    { ScrollLayer, BeginUpdate, EndUpdate }
    15 : Begin                                                  { DeleteLayer }
          If WinOf(SRL(R[9] + 40)) = 0 Then
          Begin
            LayFree(R[9]);
            FreeMemX(R[9], 260);
          End;
          R[0] := -1;
        End;
    16, 17, 18, 19, 20, 23 : ;                                  { verrous }
    22 : Begin                                                  { WhichLayer }
          R[0] := 0;
          For I := 0 To MaxLay - 1 Do
            If (LyAdr[I] <> 0) And (Sx16(R[0]) >= LyX1[I]) And (Sx16(R[0]) <= LyX2[I]) Then R[0] := LyAdr[I];
        End;
    24 : R[0] := AllocMemX(102, MEMF_PUBLIC Or MEMF_CLEAR);     { NewLayerInfo }
    25 : If R[8] <> 0 Then FreeMemX(R[8], 102);                 { DisposeLayerInfo }
    26 : R[0] := -1;
    27 : ;
    29 : Begin                                                  { InstallClipRegion }
          R[0] := SRL(R[8] + 64);
          SWL(R[8] + 64, R[9]);
        End;
    33, 34 : R[0] := 0;
    21, 35, 36 : ;
  Else
    R[0] := 0;
  End;
End;

{ ==================================================================== }
{ Consoles (CON:, RAW:, console.device)                                 }
{ ==================================================================== }
{ Une console est une fenetre d'Intuition et une grille de caracteres de
  8 x 8 points. En mode ligne (CON:), l'utilisateur edite sa ligne (avec
  un historique) et le programme la recoit a l'appui sur Retour ; en mode
  brut (RAW:), chaque touche est livree, les touches speciales sous forme
  de sequences CSI. Les sorties comprennent un sous-ensemble des
  sequences ANSI de la console de l'Amiga (curseur, effacement, couleurs,
  insertion et suppression, rapport de position). }

Const
  MaxCon = 16;
  APP_CON = 100;
  CSI = #155;

Type
  TCon = Record
    Used, Raw, OwnWin, Wait, AutoW, CurOn, CurShown, Eof, Closing, NoClose : Boolean;
    Wi, Cols, Rows, CX, CY, X0, Y0, Fg, Bg, Style, Refs, Waiter, Port, Task, App : LongInt;
    InBuf : String;
    Line : String;
    LPos : LongInt;
    Hist : Array[0..15] Of String[120];
    HistN, HistI : LongInt;
    Esc : LongInt;                       { 0 normal, 1 ESC, 2 CSI }
    EscP : String[40];
    Pend : String;                       { texte en attente d'ecriture (une ligne) }
    PendX, PendY : LongInt;
    DevIo : Array[0..7] Of LongInt;      { lectures console.device en attente }
    DevN : LongInt;
  End;

Var
  Cn : Array[1..MaxCon] Of TCon;

Function ConOfWin(Wi : LongInt) : LongInt;
Var I : LongInt;
Begin
  ConOfWin := 0;
  If Wi < 1 Then Exit;
  For I := 1 To MaxCon Do
    If Cn[I].Used And (Cn[I].Wi = Wi) Then ConOfWin := I;
End;

Procedure ConGeom(C : LongInt);
Var Wi : LongInt;
Begin
  Wi := Cn[C].Wi;
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  Cn[C].X0 := Wn[Wi].Bl + 2; Cn[C].Y0 := Wn[Wi].Bt + 1;
  Cn[C].Cols := MaxL(1, (Wn[Wi].W - Wn[Wi].Bl - Wn[Wi].Br - 4) Div 8);
  Cn[C].Rows := MaxL(1, (Wn[Wi].H - Wn[Wi].Bt - Wn[Wi].Bb - 2) Div 8);
  If Cn[C].CX >= Cn[C].Cols Then Cn[C].CX := Cn[C].Cols - 1;
  If Cn[C].CY >= Cn[C].Rows Then Cn[C].CY := Cn[C].Rows - 1;
End;

Function ConOk(C : LongInt) : Boolean;
Begin
  ConOk := (C >= 1) And (C <= MaxCon) And Cn[C].Used And (Cn[C].Wi > 0) And Wn[Cn[C].Wi].Used;
End;

{ curseur (pave inverse) }
Procedure ConCursor(C : LongInt; Show : Boolean);
Var X, Y : LongInt;
Begin
  If Not ConOk(C) Then Exit;
  If Show = Cn[C].CurShown Then Exit;
  If Show And Not Cn[C].CurOn Then Exit;
  X := Cn[C].X0 + Cn[C].CX * 8; Y := Cn[C].Y0 + Cn[C].CY * 8;
  WCompl(Cn[C].Wi, X, Y, X + 7, Y + 7);
  Cn[C].CurShown := Show;
End;

Procedure ConFlush(C : LongInt);
Var Fg, Bg, R : LongInt;
Begin
  If Cn[C].Pend = '' Then Exit;
  If Not ConOk(C) Then Begin Cn[C].Pend := ''; Exit; End;
  Fg := Cn[C].Fg; Bg := Cn[C].Bg;
  If (Cn[C].Style And 4) <> 0 Then Begin R := Fg; Fg := Bg; Bg := R; End;
  R := WRp(Cn[C].Wi);
  SWB(R + 56, Cn[C].Style And 3);
  WText(Cn[C].Wi, Cn[C].X0 + Cn[C].PendX * 8, Cn[C].Y0 + Cn[C].PendY * 8, Cn[C].Pend, Fg, Bg, True);
  SWB(R + 56, 0);
  Cn[C].Pend := '';
End;

Procedure ConClearRect(C, X1, Y1, X2, Y2 : LongInt);
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  WFill(Cn[C].Wi, Cn[C].X0 + X1 * 8, Cn[C].Y0 + Y1 * 8, Cn[C].X0 + X2 * 8 + 7, Cn[C].Y0 + Y2 * 8 + 7, Cn[C].Bg);
End;

{ fait monter (N > 0) ou descendre les lignes Y1..Rows-1 }
Procedure ConScroll(C, Y1, N : LongInt);
Var R, X0, Y0, X2, Y2 : LongInt;
Begin
  ConFlush(C);
  R := WRp(Cn[C].Wi);
  WSetPen(R, Cn[C].Fg, Cn[C].Bg, JAM2);
  X0 := Cn[C].X0; Y0 := Cn[C].Y0 + Y1 * 8;
  X2 := Cn[C].X0 + Cn[C].Cols * 8 - 1; Y2 := Cn[C].Y0 + Cn[C].Rows * 8 - 1;
  RpSet(R);
  If GOk Then
  Begin
    GScroll(0, N * 8, X0, Y0, X2, Y2);
    GDone;
  End;
End;

Procedure ConNewLine(C : LongInt);
Begin
  ConFlush(C);
  Cn[C].CX := 0;
  If Cn[C].CY < Cn[C].Rows - 1 Then Inc(Cn[C].CY)
  Else ConScroll(C, 0, 1);
End;

Procedure ConPutCh(C : LongInt; Ch : Char);
Begin
  If Cn[C].CX >= Cn[C].Cols Then ConNewLine(C);
  If (Cn[C].Pend <> '') And ((Cn[C].PendY <> Cn[C].CY) Or (Cn[C].PendX + Length(Cn[C].Pend) <> Cn[C].CX) Or (Length(Cn[C].Pend) >= 200)) Then ConFlush(C);
  If Cn[C].Pend = '' Then
  Begin
    Cn[C].PendX := Cn[C].CX; Cn[C].PendY := Cn[C].CY;
  End;
  Cn[C].Pend := Cn[C].Pend + Ch;
  Inc(Cn[C].CX);
End;

Procedure ConInput(C : LongInt; S : String);
Begin
  If Length(Cn[C].InBuf) + Length(S) <= 255 Then Cn[C].InBuf := Cn[C].InBuf + S;
End;

Function PNum(Var P : String; Def : LongInt) : LongInt;
Var K, V : LongInt; T : String;
Begin
  K := Pos(';', P);
  If K = 0 Then Begin T := P; P := ''; End
  Else Begin T := Copy(P, 1, K - 1); P := Copy(P, K + 1, 40); End;
  V := SVal(T, Def);
  If T = '' Then V := Def;
  PNum := V;
End;

Procedure ConCsi(C : LongInt; F : Char);
Var P : String; N, M, I, V : LongInt;
Begin
  ConFlush(C);
  P := Cn[C].EscP;
  Case F Of
    'A' : Cn[C].CY := MaxL(0, Cn[C].CY - PNum(P, 1));
    'B' : Cn[C].CY := MinL(Cn[C].Rows - 1, Cn[C].CY + PNum(P, 1));
    'C' : Cn[C].CX := MinL(Cn[C].Cols - 1, Cn[C].CX + PNum(P, 1));
    'D' : Cn[C].CX := MaxL(0, Cn[C].CX - PNum(P, 1));
    'E' : Begin Cn[C].CY := MinL(Cn[C].Rows - 1, Cn[C].CY + PNum(P, 1)); Cn[C].CX := 0; End;
    'F' : Begin Cn[C].CY := MaxL(0, Cn[C].CY - PNum(P, 1)); Cn[C].CX := 0; End;
    'H', 'f' : Begin
            N := PNum(P, 1); M := PNum(P, 1);
            Cn[C].CY := MaxL(0, MinL(Cn[C].Rows - 1, N - 1));
            Cn[C].CX := MaxL(0, MinL(Cn[C].Cols - 1, M - 1));
          End;
    'J' : Begin
            ConClearRect(C, Cn[C].CX, Cn[C].CY, Cn[C].Cols - 1, Cn[C].CY);
            ConClearRect(C, 0, Cn[C].CY + 1, Cn[C].Cols - 1, Cn[C].Rows - 1);
          End;
    'K' : ConClearRect(C, Cn[C].CX, Cn[C].CY, Cn[C].Cols - 1, Cn[C].CY);
    'L' : ConScroll(C, Cn[C].CY, -PNum(P, 1));
    'M' : ConScroll(C, Cn[C].CY, PNum(P, 1));
    'S' : ConScroll(C, 0, PNum(P, 1));
    'T' : ConScroll(C, 0, -PNum(P, 1));
    'P', '@' : Begin
            N := PNum(P, 1);
            I := WRp(Cn[C].Wi);
            WSetPen(I, Cn[C].Fg, Cn[C].Bg, JAM2);
            RpSet(I);
            If GOk Then
            Begin
              If F = 'P' Then V := N * 8 Else V := -N * 8;
              GScroll(V, 0, Cn[C].X0 + Cn[C].CX * 8, Cn[C].Y0 + Cn[C].CY * 8, Cn[C].X0 + Cn[C].Cols * 8 - 1, Cn[C].Y0 + Cn[C].CY * 8 + 7);
              GDone;
            End;
          End;
    'm' : Begin
            If P = '' Then P := '0';
            I := 0;
            While (P <> '') And (I < 10) Do
            Begin
              V := PNum(P, 0);
              Case V Of
                0 : Begin Cn[C].Style := 0; Cn[C].Fg := 1; Cn[C].Bg := 0; End;
                1 : Cn[C].Style := Cn[C].Style Or 2;
                3 : Cn[C].Style := Cn[C].Style Or 1 * 0;
                4 : Cn[C].Style := Cn[C].Style Or 1;
                7 : Cn[C].Style := Cn[C].Style Or 4;
                22 : Cn[C].Style := Cn[C].Style And Not 2;
                24 : Cn[C].Style := Cn[C].Style And Not 1;
                27 : Cn[C].Style := Cn[C].Style And Not 4;
                30..37 : Cn[C].Fg := V - 30;
                39 : Cn[C].Fg := 1;
                40..47 : Cn[C].Bg := V - 40;
                49 : Cn[C].Bg := 0;
              End;
              Inc(I);
            End;
          End;
    'n' : If P = '6' Then ConInput(C, CSI + IStr(Cn[C].CY + 1) + ';' + IStr(Cn[C].CX + 1) + 'R');
    'p' : If Pos(' ', P) > 0 Then Cn[C].CurOn := Copy(P, 1, 1) <> '0';
    'q' : If Pos(' ', P) > 0 Then ConInput(C, CSI + '1;1;' + IStr(Cn[C].Rows) + ';' + IStr(Cn[C].Cols) + ' r');
  End;
End;

Procedure ConOut(C : LongInt; Ch : Char);
Var B : LongInt;
Begin
  B := Ord(Ch);
  If Cn[C].Esc = 1 Then
  Begin
    If Ch = '[' Then Begin Cn[C].Esc := 2; Cn[C].EscP := ''; End
    Else
    Begin
      Cn[C].Esc := 0;
      If Ch = 'c' Then
      Begin
        ConFlush(C);
        Cn[C].Fg := 1; Cn[C].Bg := 0; Cn[C].Style := 0;
        ConClearRect(C, 0, 0, Cn[C].Cols - 1, Cn[C].Rows - 1);
        Cn[C].CX := 0; Cn[C].CY := 0;
      End;
    End;
    Exit;
  End;
  If Cn[C].Esc = 2 Then
  Begin
    If ((B >= $40) And (B <= $7E)) Then
    Begin
      Cn[C].Esc := 0;
      ConCsi(C, Ch);
    End
    Else If Length(Cn[C].EscP) < 40 Then Cn[C].EscP := Cn[C].EscP + Ch;
    Exit;
  End;
  Case B Of
    7 : Begin ConFlush(C); BeepN := 6; End;
    8 : Begin ConFlush(C); If Cn[C].CX > 0 Then Dec(Cn[C].CX); End;
    9 : Begin ConFlush(C); Cn[C].CX := MinL(Cn[C].Cols - 1, (Cn[C].CX + 8) And Not 7); End;
    10 : ConNewLine(C);
    11 : Begin ConFlush(C); If Cn[C].CY > 0 Then Dec(Cn[C].CY); End;
    12 : Begin
           ConFlush(C);
           ConClearRect(C, 0, 0, Cn[C].Cols - 1, Cn[C].Rows - 1);
           Cn[C].CX := 0; Cn[C].CY := 0;
         End;
    13 : Begin ConFlush(C); Cn[C].CX := 0; End;
    14, 15 : ;
    27 : Cn[C].Esc := 1;
    155 : Begin Cn[C].Esc := 2; Cn[C].EscP := ''; End;
  Else
    If (B >= 32) Then ConPutCh(C, Ch);
  End;
End;

Procedure ConWriteS(C : LongInt; S : String);
Var I : LongInt;
Begin
  If Not ConOk(C) Then Exit;
  ConCursor(C, False);
  For I := 1 To Length(S) Do ConOut(C, S[I]);
  ConFlush(C);
  ConCursor(C, True);
End;

Procedure ConWrite(C, A, N : LongInt);
Var I : LongInt;
Begin
  If Not ConOk(C) Then Exit;
  ConCursor(C, False);
  For I := 0 To N - 1 Do ConOut(C, Chr(SRB(A + I)));
  ConFlush(C);
  ConCursor(C, True);
End;

{ reveil de la tache qui attend une lecture }
Procedure ConWake(C : LongInt);
Begin
  If (Cn[C].Waiter >= 0) Then
  Begin
    WakeTask(Cn[C].Waiter);
    Cn[C].Waiter := -1;
  End;
End;

Procedure ConDevPoll(C : LongInt); Forward;

Function ConRead(C, A, N : LongInt) : LongInt;
Var K, I : LongInt;
Begin
  ConRead := -1;
  If Not ConOk(C) Then
  Begin
    ConRead := 0;
    Exit;
  End;
  If Cn[C].InBuf = '' Then
  Begin
    If Cn[C].Eof Then
    Begin
      Cn[C].Eof := False;
      ConRead := 0;
      Exit;
    End;
    Cn[C].Waiter := CurT;
    If CurT >= 0 Then Cn[C].Task := CurT;
    ConRead := -2;
    Exit;
  End;
  K := Length(Cn[C].InBuf);
  If Not Cn[C].Raw Then
  Begin
    I := Pos(Chr(10), Cn[C].InBuf);
    If I > 0 Then K := I;
  End;
  If K > N Then K := N;
  For I := 1 To K Do SWB(A + I - 1, Ord(Cn[C].InBuf[I]));
  Delete(Cn[C].InBuf, 1, K);
  ConRead := K;
End;

Function ConCharReady(C : LongInt) : Boolean;
Begin
  ConCharReady := ConOk(C) And ((Cn[C].InBuf <> '') Or Cn[C].Eof);
End;

Function ConLineReady(C : LongInt) : Boolean;
Begin
  ConLineReady := ConOk(C) And ((Pos(Chr(10), Cn[C].InBuf) > 0) Or Cn[C].Eof);
End;

Function ConGetLine(C : LongInt) : String;
Var I : LongInt; S : String;
Begin
  S := '';
  If ConOk(C) Then
  Begin
    I := Pos(Chr(10), Cn[C].InBuf);
    If I > 0 Then
    Begin
      S := Copy(Cn[C].InBuf, 1, I - 1);
      Delete(Cn[C].InBuf, 1, I);
    End
    Else
    Begin
      S := Cn[C].InBuf;
      Cn[C].InBuf := '';
    End;
  End;
  ConGetLine := S;
End;

Procedure ConSetRaw(C : LongInt; Raw : Boolean);
Begin
  If (C >= 1) And (C <= MaxCon) Then Cn[C].Raw := Raw;
End;

Function ConWindow(C : LongInt) : LongInt;
Begin
  If ConOk(C) Then ConWindow := Wn[Cn[C].Wi].A Else ConWindow := 0;
End;

Function ConPortOf(C : LongInt) : LongInt;
Begin
  If (C >= 1) And (C <= MaxCon) And Cn[C].Used Then ConPortOf := Cn[C].Port Else ConPortOf := 0;
End;

Function ConOfPort(P : LongInt) : LongInt;
Var I : LongInt;
Begin
  ConOfPort := 0;
  If P = 0 Then Exit;
  For I := 1 To MaxCon Do
    If Cn[I].Used And (Cn[I].Port = P) Then ConOfPort := I;
End;

{ console sur une fenetre ; Own : la console ferme la fenetre }
Function ConAttach(Wi : LongInt; Own : Boolean) : LongInt;
Var C, I : LongInt;
Begin
  ConAttach := 0;
  C := 0;
  For I := 1 To MaxCon Do If (C = 0) And Not Cn[I].Used Then C := I;
  If C = 0 Then Exit;
  FillChar(Cn[C], SizeOf(TCon), 0);
  Cn[C].Used := True; Cn[C].Wi := Wi; Cn[C].OwnWin := Own;
  Cn[C].Fg := 1; Cn[C].Bg := 0; Cn[C].CurOn := True;
  Cn[C].Waiter := -1; Cn[C].Task := -1;
  If Cn[C].Port = 0 Then Cn[C].Port := MakeHostPort;
  ConGeom(C);
  ConCursor(C, True);
  ConAttach := C;
End;

{ CON:x/y/l/h/titre/options }
Function ConOpen(Spec : String; Raw : Boolean) : LongInt;
Var P : Array[0..5] Of String; K, I, C, Wi, S : LongInt; Nw : TNewWin; Opt, U, Tl : String;
Begin
  ConOpen := 0;
  For I := 0 To 5 Do P[I] := '';
  K := 0;
  For I := 1 To Length(Spec) Do
    If (Spec[I] = '/') And (K < 4) Then Inc(K)
    Else If (Spec[I] = '/') And (K = 4) Then Inc(K)
    Else P[K] := P[K] + Spec[I];
  Opt := UpStr(P[5]);
  S := WbScr;
  If S = 0 Then
  Begin
    WbOpenReq;
    S := WbScr;
  End;
  If S = 0 Then Exit;
  NwDefaults(Nw);
  Nw.L := SVal(P[0], 0); Nw.T := SVal(P[1], Sc[S].BarH + 1);
  Nw.W := SVal(P[2], 640); Nw.H := SVal(P[3], 200);
  If P[2] = '' Then Nw.W := Sc[S].W;
  If P[3] = '' Then Nw.H := 200;
  Tl := P[4];
  Nw.Flags := WFLG_DRAGBAR Or WFLG_DEPTHGADGET Or WFLG_SIZEGADGET Or WFLG_ACTIVATE Or WFLG_SIZEBRIGHT;
  If Pos('CLOSE', Opt) > 0 Then Nw.Flags := Nw.Flags Or WFLG_CLOSEGADGET;
  If Pos('NOSIZE', Opt) > 0 Then Nw.Flags := Nw.Flags And Not WFLG_SIZEGADGET;
  If Pos('NODRAG', Opt) > 0 Then Nw.Flags := Nw.Flags And Not WFLG_DRAGBAR;
  If Pos('INACTIVE', Opt) > 0 Then Nw.Flags := Nw.Flags And Not WFLG_ACTIVATE;
  If Pos('BACKDROP', Opt) > 0 Then Nw.Flags := Nw.Flags Or WFLG_BACKDROP;
  If Pos('NOBORDER', Opt) > 0 Then Nw.Flags := Nw.Flags Or WFLG_BORDERLESS;
  Nw.MinW := 100; Nw.MinH := 40; Nw.MaxW := -1; Nw.MaxH := -1;
  Nw.Scr := Sc[S].A;
  Nw.Title := NewStr(Tl);
  Nw.App := APP_CON;
  Wi := OpenWinX(Nw);
  If Wi = 0 Then Exit;
  C := ConAttach(Wi, True);
  If C = 0 Then
  Begin
    CloseWinX(Wi);
    Exit;
  End;
  Wn[Wi].App := APP_CON + C;
  Cn[C].Raw := Raw;
  Cn[C].Wait := Pos('WAIT', Opt) > 0;
  Cn[C].AutoW := Pos('AUTO', Opt) > 0;
  U := '';
  ConOpen := C;
End;

Procedure ConClose(C : LongInt);
Var Wi, T : LongInt;
Begin
  If (C < 1) Or (C > MaxCon) Or Not Cn[C].Used Then Exit;
  Wi := Cn[C].Wi;
  If Cn[C].OwnWin And (Wi > 0) And Wn[Wi].Used Then
  Begin
    T := SRL(Wn[Wi].A + 32);
    CloseWinX(Wi);
    If T <> 0 Then FreeVecX(T);
  End
  Else ConCursor(C, False);
  ConWake(C);
  Cn[C].Used := False;
End;

Procedure ConRef(C, D : LongInt);
Begin
  If (C < 1) Or (C > MaxCon) Or Not Cn[C].Used Then Exit;
  Cn[C].Refs := Cn[C].Refs + D;
  If (Cn[C].Refs <= 0) And (D < 0) And (Cn[C].App = 0) Then
  Begin
    If Cn[C].Wait Then Cn[C].Closing := True Else ConClose(C);
  End;
End;

{ ---------------------------------------------------------- clavier de la console }

Procedure ConRedrawLine(C, OldLen : LongInt);
Var I, X0, Y0 : LongInt;
Begin
  ConCursor(C, False);
  X0 := Cn[C].CX; Y0 := Cn[C].CY;
  For I := 1 To Length(Cn[C].Line) Do ConOut(C, Cn[C].Line[I]);
  ConFlush(C);
  For I := Length(Cn[C].Line) + 1 To OldLen Do ConOut(C, ' ');
  ConFlush(C);
  Cn[C].CX := X0; Cn[C].CY := Y0;
End;

{ position du curseur dans la ligne editee }
Procedure ConLineCursor(C, Start, StartY : LongInt);
Var P : LongInt;
Begin
  P := Start + Cn[C].LPos;
  Cn[C].CY := StartY + P Div Cn[C].Cols;
  Cn[C].CX := P Mod Cn[C].Cols;
  If Cn[C].CY >= Cn[C].Rows Then Cn[C].CY := Cn[C].Rows - 1;
End;

Var
  ConLX, ConLY : Array[1..MaxCon] Of LongInt;

Procedure ConKey(C, Raw, Up, Ch : LongInt);
Var S, Old : String; Ol, Sig, T : LongInt;
Begin
  If Up <> 0 Then Exit;
  If Cn[C].Raw Then
  Begin
    Case Raw Of
      $4C : S := CSI + 'A';
      $4D : S := CSI + 'B';
      $4E : S := CSI + 'C';
      $4F : S := CSI + 'D';
      $50..$59 : S := CSI + IStr(Raw - $50) + '~';
      $5F : S := CSI + '?~';
    Else
      If Ch > 0 Then S := Chr(Ch) Else S := '';
    End;
    If S <> '' Then
    Begin
      ConInput(C, S);
      ConWake(C);
      ConDevPoll(C);
    End;
    Exit;
  End;
  { Ctrl-C..F : signaux d'arret }
  If ((Qual And IEQ_CTRL) <> 0) And (Ch >= 3) And (Ch <= 6) Then
  Begin
    Sig := 1 Shl (12 + Ch - 3);
    T := Cn[C].Task;
    If (T >= 0) And (Tk[T].State <> TK_FREE) Then SignalTask(Tk[T].Adr, Sig);
    If Cn[C].App > 0 Then HEvPush(Cn[C].App, Cn[C].Wi, $7FFF0002, Ch, 0, C, 0, 0);
    ConWriteS(C, '^' + Chr(Ch + 64));
    Exit;
  End;
  If ((Qual And IEQ_CTRL) <> 0) And (Ch = 28) Then
  Begin
    Cn[C].Eof := True;
    ConWake(C);
    Exit;
  End;
  If Cn[C].LPos = 0 Then If Cn[C].Line = '' Then
  Begin
    ConLX[C] := Cn[C].CX; ConLY[C] := Cn[C].CY;
  End;
  Old := Cn[C].Line; Ol := Length(Old);
  ConCursor(C, False);
  Cn[C].CX := ConLX[C]; Cn[C].CY := ConLY[C];
  Case Raw Of
    $44, $43 :
      Begin
        ConCursor(C, False);
        Cn[C].LPos := Length(Cn[C].Line);
        ConLineCursor(C, ConLX[C], ConLY[C]);
        ConWriteS(C, Chr(10));
        If (Cn[C].Line <> '') Then
        Begin
          If Cn[C].HistN < 16 Then Inc(Cn[C].HistN)
          Else Move(Cn[C].Hist[1], Cn[C].Hist[0], SizeOf(Cn[C].Hist[0]) * 15);
          Cn[C].Hist[Cn[C].HistN - 1] := Copy(Cn[C].Line, 1, 120);
        End;
        Cn[C].HistI := Cn[C].HistN;
        ConInput(C, Cn[C].Line + Chr(10));
        Cn[C].Line := ''; Cn[C].LPos := 0;
        ConWake(C);
        ConDevPoll(C);
        Exit;
      End;
    $41 : If Cn[C].LPos > 0 Then
          Begin
            Delete(Cn[C].Line, Cn[C].LPos, 1);
            Dec(Cn[C].LPos);
          End;
    $46 : If Cn[C].LPos < Length(Cn[C].Line) Then Delete(Cn[C].Line, Cn[C].LPos + 1, 1);
    $4F : If (Qual And 3) <> 0 Then Cn[C].LPos := 0 Else If Cn[C].LPos > 0 Then Dec(Cn[C].LPos);
    $4E : If (Qual And 3) <> 0 Then Cn[C].LPos := Length(Cn[C].Line)
          Else If Cn[C].LPos < Length(Cn[C].Line) Then Inc(Cn[C].LPos);
    $4C : If Cn[C].HistI > 0 Then
          Begin
            Dec(Cn[C].HistI);
            Cn[C].Line := Cn[C].Hist[Cn[C].HistI];
            Cn[C].LPos := Length(Cn[C].Line);
          End;
    $4D : If Cn[C].HistI < Cn[C].HistN Then
          Begin
            Inc(Cn[C].HistI);
            If Cn[C].HistI < Cn[C].HistN Then Cn[C].Line := Cn[C].Hist[Cn[C].HistI] Else Cn[C].Line := '';
            Cn[C].LPos := Length(Cn[C].Line);
          End;
  Else
    Begin
      If ((Qual And IEQ_CTRL) <> 0) And (Ch = 24) Then
      Begin
        Cn[C].Line := ''; Cn[C].LPos := 0;
      End
      Else If (Ch >= 32) And (Ch <> 127) And (Length(Cn[C].Line) < 250) Then
      Begin
        Cn[C].Line := Copy(Cn[C].Line, 1, Cn[C].LPos) + Chr(Ch) + Copy(Cn[C].Line, Cn[C].LPos + 1, 255);
        Inc(Cn[C].LPos);
      End
      Else If Ch = 8 Then
      Begin
        If Cn[C].LPos > 0 Then
        Begin
          Delete(Cn[C].Line, Cn[C].LPos, 1);
          Dec(Cn[C].LPos);
        End;
      End
      Else Exit;
    End;
  End;
  { reaffiche la ligne }
  ConCursor(C, False);
  Cn[C].CX := ConLX[C]; Cn[C].CY := ConLY[C];
  ConRedrawLine(C, Ol);
  { la ligne a pu faire defiler la fenetre }
  If ConLY[C] + (ConLX[C] + MaxL(Ol, Length(Cn[C].Line))) Div Cn[C].Cols >= Cn[C].Rows Then
  Begin
    ConLY[C] := Cn[C].CY - (ConLX[C] + MaxL(Ol, Length(Cn[C].Line))) Div Cn[C].Cols;
    If ConLY[C] < 0 Then ConLY[C] := 0;
  End;
  ConLineCursor(C, ConLX[C], ConLY[C]);
  ConCursor(C, True);
End;

{ evenement de la fenetre d'une console }
Procedure ConEvent(C, Cls, Code, IAdr : LongInt);
Begin
  If Not ConOk(C) Then Exit;
  Case Cls Of
    IDCMP_RAWKEY : If (Code And $80) = 0 Then ConKey(C, Code And $7F, 0, IAdr);
    IDCMP_NEWSIZE :
      Begin
        ConCursor(C, False);
        ConGeom(C);
        ConCursor(C, True);
      End;
    IDCMP_CLOSEWINDOW :
      Begin
        If Cn[C].App > 0 Then HEvPush(Cn[C].App, Cn[C].Wi, IDCMP_CLOSEWINDOW, 0, 0, C, 0, 0)
        Else If Cn[C].Closing Then ConClose(C)
        Else
        Begin
          Cn[C].Eof := True;
          ConWake(C);
        End;
      End;
    IDCMP_ACTIVEWINDOW, IDCMP_INACTIVEWINDOW : ;
  End;
End;

{ console.device sur une fenetre de programme : touches recues }
Function ConKeyHook(Wi, Raw, Up, Ch : LongInt) : Boolean;
Var C : LongInt;
Begin
  ConKeyHook := False;
  If (Wi < 1) Or (Wn[Wi].App <> 0) Then Exit;
  C := ConOfWin(Wi);
  If C = 0 Then Exit;
  If Up = 0 Then
  Begin
    Cn[C].Raw := True;
    ConKey(C, Raw, Up, Ch);
  End;
  { la fenetre recoit aussi ses messages IDCMP }
  ConKeyHook := (Wn[Wi].Idcmp And (IDCMP_RAWKEY Or IDCMP_VANILLAKEY)) = 0;
End;

{ ==================================================================== }
{ Peripheriques (devices) et ressources de l'hote ; interruptions       }
{ ==================================================================== }
{ timer, console, input, keyboard, gameport, trackdisk, audio, serial,
  parallel, printer, clipboard, narrator. Une requete est finie tout de
  suite (IOF_QUICK) quand c'est possible ; sinon elle est rangee dans une
  file de l'hote et terminee plus tard (fin de la minuterie, touche,
  mouvement de la manette...) par ReplyIO. }

Const
  CMD_RESET = 1; CMD_READ = 2; CMD_WRITE = 3; CMD_UPDATE = 4; CMD_CLEAR = 5;
  CMD_STOP = 6; CMD_START = 7; CMD_FLUSH = 8;
  IOERR_OPENFAIL = -1; IOERR_ABORTED = -2; IOERR_NOCMD = -3;
  MaxTim = 128;

Type
  TTim = Record
    Io, Due : LongInt;
    Kind : LongInt;                      { 0 minuterie, 1 fin d'un son }
  End;

Var
  Tim : Array[0..MaxTim - 1] Of TTim;
  TimN : LongInt;
  { gestionnaires d'entree (input.device) }
  InHand : Array[0..15] Of LongInt;
  InHandN : LongInt;
  InEvBuf : LongInt;
  { clavier et manettes }
  KeyMat : Array[0..15] Of Byte;
  KbdQ2 : Array[0..15] Of LongInt;      { lectures KBD_READEVENT }
  KbdQ2N : LongInt;
  KbdEv : Array[0..63] Of LongInt;      { touches pour keyboard.device }
  KbdEvN : LongInt;
  GpQ : Array[0..15] Of LongInt;
  GpQN : LongInt;
  GpType : Array[0..1] Of LongInt;
  GpLast : LongInt;
  { audio }
  AudKey : LongInt;
  AudOwner : Array[0..3] Of LongInt;
  { presse-papiers }
  ClipBuf : PBytes;
  ClipLen, ClipId : LongInt;
  { unites des peripheriques }
  UnitMem : LongInt;
  ConUnitA : Array[1..MaxCon] Of LongInt;
  { ressources CIA }
  CiaVec : Array[0..1, 0..4] Of LongInt;

{ ---------------------------------------------------------- minuteries }

Procedure TimAdd(Io, Due, Kind : LongInt);
Begin
  If TimN >= MaxTim Then
  Begin
    ReplyIO(Io);
    Exit;
  End;
  Tim[TimN].Io := Io; Tim[TimN].Due := Due; Tim[TimN].Kind := Kind;
  Inc(TimN);
End;

Function TimRemove(Io : LongInt) : Boolean;
Var I : LongInt;
Begin
  TimRemove := False;
  For I := 0 To TimN - 1 Do
    If Tim[I].Io = Io Then
    Begin
      Tim[I] := Tim[TimN - 1];
      Dec(TimN);
      TimRemove := True;
      Exit;
    End;
End;

Procedure TimTick;
Var I, Now, Io : LongInt;
Begin
  Now := NowMs;
  I := 0;
  While I < TimN Do
  Begin
    If Now - Tim[I].Due >= 0 Then
    Begin
      Io := Tim[I].Io;
      Tim[I] := Tim[TimN - 1];
      Dec(TimN);
      SWB(Io + 31, 0);
      ReplyIO(Io);
    End
    Else Inc(I);
  End;
End;

{ taches qui attendent l'hote (Delay, WaitForChar, WaitTOF) }
Procedure PendTick;
Var T : LongInt;
Begin
  For T := 0 To MaxTask - 1 Do
    If (Tk[T].State = TK_BLOCK) Then
      Case Pend[T].Op Of
        1 : If NowMs - Pend[T].Val >= 0 Then Begin Pend[T].Done := True; WakeTask(T); End;
        5 : If NowMs - Pend[T].Val >= 0 Then WakeTask(T);
        6 : Begin Pend[T].Done := True; WakeTask(T); End;
      End;
End;

{ ---------------------------------------------------------- input.device }

Procedure InEvFill(Cls, Code, Qu, X, Y : LongInt);
Begin
  SFill(InEvBuf, 22, 0);
  SWB(InEvBuf + 4, Cls); SWW(InEvBuf + 6, Code); SWW(InEvBuf + 8, Qu);
  SWW(InEvBuf + 10, X); SWW(InEvBuf + 12, Y);
  SWL(InEvBuf + 14, AmigaSecs); SWL(InEvBuf + 18, (NowMs Mod 1000) * 1000);
End;

{ les gestionnaires du 68000 voient l'evenement ; False : il a ete mange }
Function InputHandlers(Cls, Code, Qu, X, Y : LongInt) : Boolean;
Var I, H, Res : LongInt;
Begin
  InputHandlers := True;
  If InHandN = 0 Then Exit;
  InEvFill(Cls, Code, Qu, X, Y);
  For I := 0 To InHandN - 1 Do
  Begin
    H := InHand[I];
    R[8] := InEvBuf; R[9] := SRL(H + 14);
    Res := CallCpuX(SRL(H + 18), 0, True);
    If CallRegs[0] = 0 Then
    Begin
      InputHandlers := False;
      Exit;
    End;
    If Res = 0 Then ;
  End;
End;

{ ---------------------------------------------------------- clavier et manettes }

Procedure KeyMatSet(Raw, Up : LongInt);
Begin
  If (Raw < 0) Or (Raw > 127) Then Exit;
  If Up = 0 Then KeyMat[Raw Shr 3] := KeyMat[Raw Shr 3] Or (1 Shl (Raw And 7))
  Else KeyMat[Raw Shr 3] := KeyMat[Raw Shr 3] And Not (1 Shl (Raw And 7));
  If KbdEvN < 64 Then
  Begin
    KbdEv[KbdEvN] := Raw Or (Up Shl 7);
    Inc(KbdEvN);
  End;
End;

Procedure KbdPoll;
Var Io, N, K, A, I : LongInt;
Begin
  While (KbdQ2N > 0) And (KbdEvN > 0) Do
  Begin
    Io := KbdQ2[0];
    For I := 0 To KbdQ2N - 2 Do KbdQ2[I] := KbdQ2[I + 1];
    Dec(KbdQ2N);
    N := SRL(Io + 36) Div 22;
    If N < 1 Then N := 1;
    A := SRL(Io + 40); K := 0;
    While (K < N) And (KbdEvN > 0) Do
    Begin
      SFill(A + K * 22, 22, 0);
      SWB(A + K * 22 + 4, 1);
      SWW(A + K * 22 + 6, KbdEv[0]);
      SWW(A + K * 22 + 8, Qual);
      For I := 0 To KbdEvN - 2 Do KbdEv[I] := KbdEv[I + 1];
      Dec(KbdEvN);
      Inc(K);
    End;
    SWL(Io + 32, K * 22);
    ReplyIO(Io);
  End;
  If KbdQ2N = 0 Then KbdEvN := 0;
End;

Procedure GpPoll;
Var Io, A, J, X, Y, C, I : LongInt;
Begin
  J := JoyPort2;
  If (GpQN = 0) Or (J = GpLast) Then
  Begin
    GpLast := J;
    Exit;
  End;
  C := $FF;
  If ((J Xor GpLast) And $80) <> 0 Then
  Begin
    If (J And $80) <> 0 Then C := $68 Else C := $E8;
  End;
  GpLast := J;
  X := 0; Y := 0;
  If (J And 4) <> 0 Then X := -1;
  If (J And 8) <> 0 Then X := 1;
  If (J And 1) <> 0 Then Y := -1;
  If (J And 2) <> 0 Then Y := 1;
  Io := GpQ[0];
  For I := 0 To GpQN - 2 Do GpQ[I] := GpQ[I + 1];
  Dec(GpQN);
  A := SRL(Io + 40);
  SFill(A, 22, 0);
  SWB(A + 4, 2); SWW(A + 6, C); SWW(A + 10, X); SWW(A + 12, Y);
  SWL(Io + 32, 22);
  ReplyIO(Io);
End;

{ ---------------------------------------------------------- console.device }

Procedure ConDevPoll(C : LongInt);
Var Io, N, I : LongInt;
Begin
  While (Cn[C].DevN > 0) And (Cn[C].InBuf <> '') Do
  Begin
    Io := Cn[C].DevIo[0];
    For I := 0 To Cn[C].DevN - 2 Do Cn[C].DevIo[I] := Cn[C].DevIo[I + 1];
    Dec(Cn[C].DevN);
    N := ConRead(C, SRL(Io + 40), SRL(Io + 36));
    If N < 0 Then N := 0;
    SWL(Io + 32, N);
    ReplyIO(Io);
  End;
End;

Function ConOfUnit(U : LongInt) : LongInt;
Var I : LongInt;
Begin
  ConOfUnit := 0;
  For I := 1 To MaxCon Do
    If (ConUnitA[I] = U) And Cn[I].Used Then ConOfUnit := I;
End;

{ ---------------------------------------------------------- table des touches }

Const
  { touches brutes 0..$40 -> caracteres (clavier americain, sans majuscule) }
  UsKeys : String[64] = '`1234567890-=\ 0qwertyuiop[] 123asdfghjkl;''  456 zxcvbnm,./ .789';

Var
  KeyCh : Array[0..127, 0..1] Of Byte;     { appris des touches de l'hote }

Procedure KeyLearn(Raw, Ch : LongInt);
Var Sh : LongInt;
Begin
  If (Raw < 0) Or (Raw > 127) Or (Ch <= 0) Or (Ch > 255) Then Exit;
  If (Qual And 3) <> 0 Then Sh := 1 Else Sh := 0;
  If (Qual And (IEQ_CTRL Or IEQ_LALT Or IEQ_RALT)) <> 0 Then Exit;
  KeyCh[Raw, Sh] := Ch;
End;

Function MapKey(Raw, Qu : LongInt) : LongInt;
Var Sh, C : LongInt;
Begin
  Raw := Raw And $7F;
  If (Qu And 3) <> 0 Then Sh := 1 Else Sh := 0;
  C := KeyCh[Raw, Sh];
  If C = 0 Then
  Begin
    Case Raw Of
      $40 : C := 32;
      $41 : C := 8;
      $42 : C := 9;
      $43, $44 : C := 13;
      $45 : C := 27;
      $46 : C := 127;
    Else
      If (Raw < 64) And (UsKeys[Raw + 1] <> ' ') Then
      Begin
        C := Ord(UsKeys[Raw + 1]);
        If (Sh = 1) And (C >= 97) And (C <= 122) Then C := C - 32;
      End;
    End;
  End;
  If ((Qu And IEQ_CTRL) <> 0) And (C >= 64) And (C < 128) Then C := C And 31;
  MapKey := C;
End;

{ RawKeyConvert : evenement clavier -> caracteres (A0 evt, A1 tampon, D1 taille) }
Function RawKeyConv(Ev, Buf, Len : LongInt) : LongInt;
Var Code, Ch, N : LongInt; S : String;
Begin
  RawKeyConv := 0;
  If (Ev = 0) Or (SRB(Ev + 4) <> 1) Then Exit;
  Code := SRW(Ev + 6);
  If (Code And $80) <> 0 Then Exit;
  Ch := MapKey(Code, SRW(Ev + 8));
  Case Code Of
    $4C : S := CSI + 'A';
    $4D : S := CSI + 'B';
    $4E : S := CSI + 'C';
    $4F : S := CSI + 'D';
    $50..$59 : S := CSI + IStr(Code - $50) + '~';
    $5F : S := CSI + '?~';
  Else
    If Ch > 0 Then S := Chr(Ch) Else S := '';
  End;
  N := MinL(Length(S), Len);
  For Ch := 1 To N Do SWB(Buf + Ch - 1, Ord(S[Ch]));
  RawKeyConv := N;
End;

{ ---------------------------------------------------------- trackdisk.device }

Function TdRaw(Off, Buf, Len : LongInt; Wr : Boolean) : Boolean;
Var H, K : LongInt; P : PBytes;
Begin
  TdRaw := False;
  If Not DfIn Or (Off < 0) Or (Off + Len > 901120) Then Exit;
  If DfDirty Then DfSave;
  If Wr Then H := HOpen(DfPath, 2) Else H := HOpen(DfPath, 0);
  If H < 0 Then Exit;
  P := BigMem(Len + 16);
  HSeek(H, Off, 0);
  If Wr Then
  Begin
    For K := 0 To Len - 1 Do P^[K] := SRB(Buf + K);
    HWrite(H, P^, Len);
  End
  Else
  Begin
    HRead(H, P^, Len);
    For K := 0 To Len - 1 Do SWB(Buf + K, P^[K]);
  End;
  HClose(H);
  BigFree(P, Len + 16);
  TdRaw := True;
End;

{ ---------------------------------------------------------- ouverture }

Function DevOpen(L, Un, Io, Flags : LongInt) : LongInt;
Var B, C, Wi, U : LongInt;
Begin
  DevOpen := 0;
  B := LibBase[L];
  SWL(Io + 20, B);
  SWB(Io + 31, 0);
  U := UnitMem + (L - 32) * 64;
  If L = DV_GAME Then U := U + (Un And 1) * 32;
  SWL(Io + 24, U);
  Case L Of
    DV_CON :
      Begin
        If Un = -1 Then
        Begin
          SWL(Io + 24, 0);
        End
        Else
        Begin
          Wi := WinOf(SRL(Io + 40));
          If Wi = 0 Then
          Begin
            SWB(Io + 31, IOERR_OPENFAIL);
            DevOpen := IOERR_OPENFAIL;
            Exit;
          End;
          C := ConAttach(Wi, False);
          If C = 0 Then
          Begin
            SWB(Io + 31, IOERR_OPENFAIL);
            DevOpen := IOERR_OPENFAIL;
            Exit;
          End;
          Cn[C].Raw := True;
          If ConUnitA[C] = 0 Then ConUnitA[C] := AllocMemX(300, MEMF_PUBLIC Or MEMF_CLEAR);
          U := ConUnitA[C];
          SWL(U + 34, SRL(Io + 40));
          SWW(U + 40, Cn[C].Cols - 1); SWW(U + 42, Cn[C].Rows - 1);
          SWL(Io + 24, U);
        End;
      End;
    DV_TD :
      If Un <> 0 Then
      Begin
        SWB(Io + 31, 32);
        DevOpen := 32;
        Exit;
      End;
    DV_GAME : If (Un < 0) Or (Un > 1) Then Begin DevOpen := IOERR_OPENFAIL; SWB(Io + 31, IOERR_OPENFAIL); Exit; End;
    DV_NARR :
      Begin
        SWB(Io + 31, IOERR_OPENFAIL);
        DevOpen := IOERR_OPENFAIL;
        Exit;
      End;
  End;
  SWW(B + 32, SRW(B + 32) + 1);
  If Flags = 0 Then ;
End;

Procedure DevClose(L, Io : LongInt);
Var C : LongInt;
Begin
  If L = DV_CON Then
  Begin
    C := ConOfUnit(SRL(Io + 24));
    If C > 0 Then
    Begin
      ConUnitA[C] := 0;
      ConClose(C);
    End;
  End;
  If L = DV_AUDIO Then
  Begin
    For C := 0 To 3 Do If AudOwner[C] = SRW(Io + 32) Then AudOwner[C] := 0;
  End;
  SWW(LibBase[L] + 32, MaxL(0, SRW(LibBase[L] + 32) - 1));
  SWL(Io + 20, -1); SWL(Io + 24, -1);
End;

{ ---------------------------------------------------------- audio.device }

Procedure AudPlay(Io : LongInt);
Var M, Ch, Adr, Len, Per, Vol, Cyc, Ms : LongInt;
Begin
  M := SRL(Io + 24) And 15;
  Adr := SRL(Io + 34); Len := SRL(Io + 38);
  Per := SRW(Io + 42); Vol := SRW(Io + 44); Cyc := SRW(Io + 46);
  If Per < 124 Then Per := 124;
  For Ch := 0 To 3 Do
    If ((M Shr Ch) And 1) <> 0 Then
    Begin
      CustWW($A0 + Ch * 16, (Adr Shr 16) And $FFFF);
      CustWW($A2 + Ch * 16, Adr And $FFFF);
      CustWW($A4 + Ch * 16, MaxL(1, Len Div 2));
      CustWW($A6 + Ch * 16, Per);
      CustWW($A8 + Ch * 16, MinL(64, Vol));
      CustWW($96, $8200 Or (1 Shl Ch));
    End;
  If Cyc = 0 Then
  Begin
    { joue sans fin : la requete reste en cours }
    SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
    TimAdd(Io, NowMs + 1000000000, 1);
    Exit;
  End;
  Ms := (Len * Per * Cyc) Div 3547;
  SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
  TimAdd(Io, NowMs + Ms, 1);
End;

Procedure AudStop(M : LongInt);
Var Ch : LongInt;
Begin
  For Ch := 0 To 3 Do
    If ((M Shr Ch) And 1) <> 0 Then CustWW($96, 1 Shl Ch);
End;

{ ---------------------------------------------------------- BeginIO }

Procedure DevBeginIO(L, Io : LongInt);
Var Cmd, A, N, C, D, I, K, M : LongInt; S : String;
Begin
  Cmd := SRW(Io + 28);
  SWB(Io + 31, 0);
  Case L Of
    DV_TIMER :
      Case Cmd Of
        9 : Begin                                           { TR_ADDREQUEST }
              A := SRL(Io + 32) * 1000 + SRL(Io + 36) Div 1000;
              If SRL(Io + 32) > 2000000 Then
              Begin
                { WAITUNTIL : heure absolue }
                A := (SRL(Io + 32) - AmigaSecs) * 1000;
              End;
              If A <= 0 Then
              Begin
                ReplyIO(Io);
                Exit;
              End;
              SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
              TimAdd(Io, NowMs + A, 0);
              Exit;
            End;
        10 : Begin                                          { TR_GETSYSTIME }
              SWL(Io + 32, AmigaSecs); SWL(Io + 36, (NowMs Mod 1000) * 1000);
            End;
        11 : ;                                              { TR_SETSYSTIME }
      Else
        SWB(Io + 31, IOERR_NOCMD);
      End;
    DV_CON :
      Begin
        C := ConOfUnit(SRL(Io + 24));
        Case Cmd Of
          CMD_WRITE :
            If C > 0 Then
            Begin
              N := SRL(Io + 36); A := SRL(Io + 40);
              If N = -1 Then
              Begin
                N := 0;
                While (SRB(A + N) <> 0) And (N < 65536) Do Inc(N);
              End;
              ConWrite(C, A, N);
              SWL(Io + 32, N);
            End;
          CMD_READ :
            If C > 0 Then
            Begin
              If Cn[C].InBuf <> '' Then
              Begin
                N := ConRead(C, SRL(Io + 40), SRL(Io + 36));
                If N < 0 Then N := 0;
                SWL(Io + 32, N);
              End
              Else If Cn[C].DevN < 8 Then
              Begin
                Cn[C].DevIo[Cn[C].DevN] := Io;
                Inc(Cn[C].DevN);
                SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
                Exit;
              End;
            End;
          CMD_CLEAR : If C > 0 Then Cn[C].InBuf := '';
        End;
      End;
    DV_INPUT :
      Case Cmd Of
        9 : If InHandN < 16 Then                            { IND_ADDHANDLER }
            Begin
              A := SRL(Io + 40);
              K := InHandN;
              While (K > 0) And (SRBs(InHand[K - 1] + 9) < SRBs(A + 9)) Do
              Begin
                InHand[K] := InHand[K - 1];
                Dec(K);
              End;
              InHand[K] := A;
              Inc(InHandN);
            End;
        10 : Begin                                          { IND_REMHANDLER }
              A := SRL(Io + 40);
              K := 0;
              For I := 0 To InHandN - 1 Do
                If InHand[I] <> A Then Begin InHand[K] := InHand[I]; Inc(K); End;
              InHandN := K;
            End;
        11 : Begin                                          { IND_WRITEEVENT }
              A := SRL(Io + 40);
              Case SRB(A + 4) Of
                1 : Begin
                      D := SRW(A + 6);
                      InPush(3, D And $7F, (D Shr 7) And 1, MapKey(D And $7F, SRW(A + 8)));
                    End;
                2 : Begin
                      D := SRW(A + 6);
                      If (D And $7F) = $68 Then InPush(2, 0, 1 - ((D Shr 7) And 1), 0)
                      Else If (D And $7F) = $69 Then InPush(2, 1, 1 - ((D Shr 7) And 1), 0);
                      If (SRWs(A + 10) <> 0) Or (SRWs(A + 12) <> 0) Then
                        InPush(1, MouHx + SRWs(A + 10), MouHy + SRWs(A + 12), 0);
                    End;
              End;
            End;
      End;
    DV_KBD :
      Case Cmd Of
        9 : Begin                                           { KBD_READEVENT }
              If KbdQ2N < 16 Then
              Begin
                KbdQ2[KbdQ2N] := Io; Inc(KbdQ2N);
                SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
                Exit;
              End;
            End;
        10 : Begin                                          { KBD_READMATRIX }
              N := MinL(16, SRL(Io + 36));
              For I := 0 To N - 1 Do SWB(SRL(Io + 40) + I, KeyMat[I]);
              SWL(Io + 32, N);
            End;
      End;
    DV_GAME :
      Case Cmd Of
        9 : If GpQN < 16 Then                               { GPD_READEVENT }
            Begin
              GpQ[GpQN] := Io; Inc(GpQN);
              SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
              Exit;
            End;
        10 : SWB(SRL(Io + 40), GpType[((SRL(Io + 24) - UnitMem) Div 32) And 1]);
        11 : GpType[1] := SRBs(SRL(Io + 40));
        12, 13 : ;
      End;
    DV_TD :
      Case Cmd Of
        CMD_READ, 3, 11 :
          Begin
            If Not DfIn Then SWB(Io + 31, 29)
            Else If Not TdRaw(SRL(Io + 44), SRL(Io + 40), SRL(Io + 36), Cmd <> CMD_READ) Then SWB(Io + 31, 21)
            Else SWL(Io + 32, SRL(Io + 36));
            If (Cmd <> CMD_READ) And DfIn Then DfInsert(DfPath);
          End;
        13 : SWL(Io + 32, 1);                               { TD_CHANGENUM }
        14 : If DfIn Then SWL(Io + 32, 0) Else SWL(Io + 32, 1);
        15 : If DfProt Then SWL(Io + 32, 1) Else SWL(Io + 32, 0);
        18 : SWL(Io + 32, 1);                               { DRIVE3_5 }
        19 : SWL(Io + 32, 160);
      End;
    DV_AUDIO :
      Case Cmd Of
        32 : Begin                                          { ADCMD_ALLOCATE }
              A := SRL(Io + 34); N := SRL(Io + 38);
              SWW(Io + 32, 0);
              M := 0;
              For I := 0 To N - 1 Do
              Begin
                D := SRB(A + I);
                K := 0;
                For C := 0 To 3 Do
                  If (((D Shr C) And 1) <> 0) And (AudOwner[C] <> 0) Then K := 1;
                If (K = 0) And (D <> 0) Then
                Begin
                  M := D;
                  Break;
                End;
              End;
              If M = 0 Then
              Begin
                SWB(Io + 31, -10);
                SWL(Io + 24, 0);
              End
              Else
              Begin
                Inc(AudKey);
                For C := 0 To 3 Do If ((M Shr C) And 1) <> 0 Then AudOwner[C] := AudKey;
                SWW(Io + 32, AudKey);
                SWL(Io + 24, M);
              End;
            End;
        9 : Begin                                           { ADCMD_FREE }
              For C := 0 To 3 Do If ((SRL(Io + 24) Shr C) And 1) <> 0 Then AudOwner[C] := 0;
              AudStop(SRL(Io + 24));
            End;
        CMD_WRITE : Begin AudPlay(Io); Exit; End;
        CMD_RESET, CMD_FLUSH, 11 : AudStop(SRL(Io + 24));
        12 : Begin                                          { ADCMD_PERVOL }
              For C := 0 To 3 Do
                If ((SRL(Io + 24) Shr C) And 1) <> 0 Then
                Begin
                  CustWW($A6 + C * 16, SRW(Io + 42)); CustWW($A8 + C * 16, SRW(Io + 44));
                End;
            End;
      End;
    DV_CLIP :
      Case Cmd Of
        CMD_WRITE :
          Begin
            If ClipBuf = Nil Then ClipBuf := BigMem(65536 + 16);
            A := SRL(Io + 44); N := SRL(Io + 36);
            If SRL(Io + 48) = 0 Then
            Begin
              Inc(ClipId);
              SWL(Io + 48, ClipId);
              ClipLen := 0;
            End;
            For I := 0 To N - 1 Do
              If A + I < 65536 Then ClipBuf^[A + I] := SRB(SRL(Io + 40) + I);
            If A + N > ClipLen Then ClipLen := MinL(65536, A + N);
            SWL(Io + 44, A + N);
            SWL(Io + 32, N);
          End;
        CMD_READ :
          Begin
            A := SRL(Io + 44); N := SRL(Io + 36);
            If SRL(Io + 48) = 0 Then SWL(Io + 48, ClipId);
            If (ClipBuf = Nil) Or (A >= ClipLen) Then N := 0
            Else If A + N > ClipLen Then N := ClipLen - A;
            For I := 0 To N - 1 Do SWB(SRL(Io + 40) + I, ClipBuf^[A + I]);
            SWL(Io + 44, A + N);
            SWL(Io + 32, N);
          End;
        CMD_UPDATE : ;
        10, 11 : SWL(Io + 48, ClipId);
      End;
    DV_SERIAL, DV_PAR, DV_PRT :
      Case Cmd Of
        CMD_WRITE :
          Begin
            N := SRL(Io + 36); A := SRL(Io + 40);
            If N = -1 Then
            Begin
              N := 0;
              While (SRB(A + N) <> 0) And (N < 65536) Do Inc(N);
            End;
            If TestMode Then
            Begin
              S := SGetN(A, MinL(N, 200));
              ComOut(S);
            End;
            SWL(Io + 32, N);
          End;
        CMD_READ :
          Begin
            { aucune donnee : la requete attend (AbortIO la termine) }
            SWB(Io + 30, SRB(Io + 30) And Not IOF_QUICK);
            TimAdd(Io, NowMs + 1000000000, 0);
            Exit;
          End;
        9 : SWL(Io + 32, 0);
      End;
  Else
    SWB(Io + 31, IOERR_NOCMD);
  End;
  ReplyIO(Io);
End;

Procedure DevAbortIO(L, Io : LongInt);
Var C, I, K : LongInt;
Begin
  If TimRemove(Io) Then
  Begin
    If L = DV_AUDIO Then AudStop(SRL(Io + 24));
    SWB(Io + 31, IOERR_ABORTED);
    ReplyIO(Io);
    Exit;
  End;
  If L = DV_CON Then
  Begin
    C := ConOfUnit(SRL(Io + 24));
    If C > 0 Then
    Begin
      K := 0;
      For I := 0 To Cn[C].DevN - 1 Do
        If Cn[C].DevIo[I] <> Io Then Begin Cn[C].DevIo[K] := Cn[C].DevIo[I]; Inc(K); End;
      If K <> Cn[C].DevN Then
      Begin
        Cn[C].DevN := K;
        SWB(Io + 31, IOERR_ABORTED);
        ReplyIO(Io);
      End;
    End;
  End;
  If L = DV_KBD Then
  Begin
    K := 0;
    For I := 0 To KbdQ2N - 1 Do If KbdQ2[I] <> Io Then Begin KbdQ2[K] := KbdQ2[I]; Inc(K); End;
    If K <> KbdQ2N Then Begin KbdQ2N := K; SWB(Io + 31, IOERR_ABORTED); ReplyIO(Io); End;
  End;
  If L = DV_GAME Then
  Begin
    K := 0;
    For I := 0 To GpQN - 1 Do If GpQ[I] <> Io Then Begin GpQ[K] := GpQ[I]; Inc(K); End;
    If K <> GpQN Then Begin GpQN := K; SWB(Io + 31, IOERR_ABORTED); ReplyIO(Io); End;
  End;
End;

{ fonctions propres des peripheriques (au-dela de BeginIO/AbortIO) }
Procedure DevFn(L, K : LongInt);
Var A, B, S1, M1 : LongInt;
Begin
  Case K Of
    1 : R[0] := DevOpen(L, R[0], R[9], R[1]);
    2 : DevClose(L, R[9]);
    3, 4 : R[0] := 0;
    5 : DevBeginIO(L, R[9]);
    6 : Begin DevAbortIO(L, R[9]); R[0] := 0; End;
  Else
    Case L Of
      DV_TIMER :
        Case K Of
          7, 8 : Begin                                      { AddTime, SubTime }
                A := R[8]; B := R[9];
                If K = 7 Then
                Begin
                  S1 := SRL(A) + SRL(B); M1 := SRL(A + 4) + SRL(B + 4);
                  If M1 >= 1000000 Then Begin M1 := M1 - 1000000; Inc(S1); End;
                End
                Else
                Begin
                  S1 := SRL(A) - SRL(B); M1 := SRL(A + 4) - SRL(B + 4);
                  If M1 < 0 Then Begin M1 := M1 + 1000000; Dec(S1); End;
                End;
                SWL(A, S1); SWL(A + 4, M1);
              End;
          9 : Begin                                         { CmpTime }
                A := R[8]; B := R[9];
                If SRL(A) <> SRL(B) Then
                Begin
                  If SRL(A) > SRL(B) Then R[0] := -1 Else R[0] := 1;
                End
                Else If SRL(A + 4) > SRL(B + 4) Then R[0] := -1
                Else If SRL(A + 4) < SRL(B + 4) Then R[0] := 1
                Else R[0] := 0;
              End;
          10 : Begin                                        { ReadEClock }
                A := NowMs * 709;
                SWL(R[8], 0); SWL(R[8] + 4, A);
                R[0] := 709379;
              End;
          11 : Begin SWL(R[8], AmigaSecs); SWL(R[8] + 4, (NowMs Mod 1000) * 1000); End;
        End;
      DV_CON :
        Case K Of
          7 : R[0] := R[8];                                 { CDInputHandler }
          8 : R[0] := RawKeyConv(R[8], R[9], R[1]);         { RawKeyConvert }
        End;
      DV_INPUT : If K = 7 Then R[0] := Qual;                { PeekQualifier }
    End;
  End;
End;

{ ---------------------------------------------------------- ressources }

Procedure ResFn(L, K : LongInt);
Var C, B : LongInt;
Begin
  Case L Of
    RS_CIAA, RS_CIAB :
      Begin
        C := L - RS_CIAA;
        Case K Of
          1 : Begin                                         { AddICRVector }
                B := R[0] And 7;
                If (B < 5) And (CiaVec[C, B] = 0) Then
                Begin
                  CiaVec[C, B] := R[9];
                  If C = 0 Then CiaWrite($BFED01, $80 Or (1 Shl B)) Else CiaWrite($BFDD00, $80 Or (1 Shl B));
                  R[0] := 0;
                End
                Else If B < 5 Then R[0] := CiaVec[C, B]
                Else R[0] := 0;
              End;
          2 : Begin                                         { RemICRVector }
                B := R[0] And 7;
                If B < 5 Then CiaVec[C, B] := 0;
              End;
          3, 4 : Begin                                      { AbleICR, SetICR }
                If K = 3 Then
                Begin
                  R[0] := Cia[C].IcrMask;
                  If C = 0 Then CiaWrite($BFED01, R[0]) Else CiaWrite($BFDD00, R[0]);
                  R[0] := Cia[C].IcrMask;
                End
                Else R[0] := Cia[C].IcrData;
              End;
        End;
      End;
    RS_POTGO :
      Case K Of
        1 : R[0] := R[0];
        2 : ;
        3 : CustWW($34, (PotGo And Not R[1]) Or (R[0] And R[1]));
      End;
    RS_MISC : If K = 1 Then R[0] := 0;
    RS_BATT :
      Case K Of
        2 : R[0] := AmigaSecs;
        3 : ;
      End;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- interruptions de l'hote }

Const
  LvlMask : Array[1..6] Of LongInt = ($0007, $0008, $0070, $0780, $1800, $2000);

Procedure CiaServe(C : LongInt);
Var V, B : LongInt;
Begin
  If C = 0 Then V := CiaRead($BFED01) Else V := CiaRead($BFDD00);
  For B := 0 To 4 Do
    If (((V Shr B) And 1) <> 0) And (CiaVec[C, B] <> 0) Then
    Begin
      R[9] := SRL(CiaVec[C, B] + 14);
      CallCpuX(SRL(CiaVec[C, B] + 18), 6, True);
    End;
End;

Procedure IrqDispatch(Lvl : LongInt);
Var Bits, B, I, Srv : LongInt;
Begin
  If (Lvl < 1) Or (Lvl > 6) Then Exit;
  Bits := IntReq And IntEna And LvlMask[Lvl];
  If (IntEna And $4000) = 0 Then Bits := 0;
  If Bits = 0 Then
  Begin
    { requete deja partie : rien a servir }
    CustWW($9C, LvlMask[Lvl]);
    Exit;
  End;
  InIrq := 1;
  For B := 0 To 13 Do
    If ((Bits Shr B) And 1) <> 0 Then
    Begin
      If B = 3 Then CiaServe(0);
      If B = 13 Then CiaServe(1);
      If IntHand[B] <> 0 Then
      Begin
        R[9] := SRL(IntHand[B] + 14); R[0] := IntReq And IntEna; R[8] := $DFF000; R[13] := SRL(IntHand[B] + 18);
        CallCpuX(SRL(IntHand[B] + 18), Lvl, True);
      End
      Else
      Begin
        I := 0;
        While I < IntSrvN[B] Do
        Begin
          Srv := IntSrv[B, I];
          R[9] := SRL(Srv + 14); R[8] := $DFF000; R[13] := SRL(Srv + 18);
          CallCpuX(SRL(Srv + 18), Lvl, True);
          If (B <> 5) And (CallRegs[0] <> 0) Then Break;
          Inc(I);
        End;
      End;
      If IntHand[B] = 0 Then CustWW($9C, 1 Shl B);
    End;
  InIrq := 0;
End;

{ ---------------------------------------------------------- plantage d'une tache }

Procedure CrashTask(Vec : LongInt);
Var T : LongInt; S : String;
Begin
  T := CurT;
  If T < 0 Then
  Begin
    Log('Exception ' + IStr(Vec) + ' hors tache, PC=' + HexL(PC));
    Exit;
  End;
  S := 'Le programme "' + Tk[T].Name + '" a fait une erreur' + Chr(10) +
       'du logiciel (exception ' + IStr(Vec) + ', PC ' + HexL(PC) + ').' + Chr(10) +
       'La t'#131'che est arr'#136't'#130'e.';
  Log('Erreur du logiciel : ' + Tk[T].Name + ' exception ' + IStr(Vec) + ' PC=' + HexL(PC));
  EasyOpen(WbScr, L1('Erreur du logiciel'), L1(S), L1('Arr'#136'ter'), 1, -1);
  KillTask(T, 20);
End;
{ ==================================================================== }
{ Bibliotheques : ouverture, utility, keymap, math, locale, lowlevel,   }
{ diskfont, workbench et petites bibliotheques                          }
{ ==================================================================== }

Function LibByBase(B : LongInt) : LongInt;
Var I : LongInt;
Begin
  LibByBase := -1;
  If B = 0 Then Exit;
  For I := 1 To 63 Do
    If LibBase[I] = B Then
    Begin
      LibByBase := I;
      Exit;
    End;
End;

{ bibliotheque d'un disque (HUNK avec une structure Resident) }
Function DiskLib(Name : String; Ver : LongInt) : LongInt;
Var Seg, S, A, Hi, Init, Vec, B, Sz, Fn, Sv0, Sv8, Sv9, Sv10, Sv1, Sv14 : LongInt;
Begin
  DiskLib := 0;
  Seg := LoadSegX(Resolve('LIBS:' + Name, CurDir));
  If Seg = 0 Then Seg := LoadSegX(ResolveCur(Name));
  If Seg = 0 Then Exit;
  { recherche de RTC_MATCHWORD ($4AFC) suivi de son adresse }
  S := Seg;
  B := 0;
  While (S <> 0) And (B = 0) Do
  Begin
    A := (S Shl 2) + 4;
    Hi := A + SRL((S Shl 2) - 4) - 8;
    While A < Hi Do
    Begin
      If (SRW(A) = $4AFC) And (SRL(A + 2) = A) Then
      Begin
        B := A;
        Break;
      End;
      A := A + 2;
    End;
    S := SRL(S Shl 2);
  End;
  If B = 0 Then
  Begin
    UnLoadSegX(Seg);
    Exit;
  End;
  Init := SRL(B + 22);
  Sv0 := R[0]; Sv1 := R[1]; Sv8 := R[8]; Sv9 := R[9]; Sv10 := R[10]; Sv14 := R[14];
  If (SRB(B + 10) And $80) <> 0 Then
  Begin
    { RTF_AUTOINIT : taille, vecteurs, structure, routine }
    Sz := SRL(Init); Vec := SRL(Init + 4); Fn := SRL(Init + 12);
    R[0] := Sz; R[8] := Vec; R[9] := SRL(Init + 8); R[10] := 0; R[1] := Seg;
    ExecFn(14);
    A := R[0];
    If A <> 0 Then
    Begin
      If SRL(Init + 8) <> 0 Then ;
      SWB(A + 8, SRB(B + 12));
      SWL(A + 10, SRL(B + 14));
      SWL(A + 24, SRL(B + 18));
      SWW(A + 20, SRB(B + 11));
      If Fn <> 0 Then
      Begin
        R[0] := A; R[8] := Seg; R[14] := EB;
        A := CallCpu(Fn);
      End;
    End;
  End
  Else
  Begin
    R[0] := 0; R[8] := Seg; R[14] := EB;
    A := CallCpu(Init);
  End;
  If A <> 0 Then
  Begin
    If FindNameL(EB + 378, Name) = 0 Then EnqueueL(EB + 378, A);
    R[14] := A; R[0] := Ver;
    A := CallCpu(A - 6);
  End;
  R[0] := Sv0; R[1] := Sv1; R[8] := Sv8; R[9] := Sv9; R[10] := Sv10; R[14] := Sv14;
  DiskLib := A;
End;

Function OpenLibX(Name : String; Ver : LongInt) : LongInt;
Var I, A, Sv : LongInt; U, B : String;
Begin
  OpenLibX := 0;
  B := Name;
  I := Length(B);
  While (I > 0) And (B[I] <> '/') And (B[I] <> ':') Do Dec(I);
  B := Copy(B, I + 1, 255);
  U := LowStr(B);
  For I := 1 To 31 Do
    If (LibBase[I] <> 0) And (LowStr(LibNameS[I]) = U) Then
    Begin
      If Ver > 45 Then Exit;
      A := LibBase[I];
      SWW(A + 32, SRW(A + 32) + 1);
      OpenLibX := A;
      Exit;
    End;
  { bibliotheque du 68000 deja chargee }
  A := FindNameL(EB + 378, B);
  If A <> 0 Then
  Begin
    If SRW(A + 20) < Ver Then Exit;
    If LibByBase(A) < 0 Then
    Begin
      Sv := R[14];
      R[14] := A; R[0] := Ver;
      A := CallCpu(A - 6);
      R[14] := Sv;
    End
    Else SWW(A + 32, SRW(A + 32) + 1);
    OpenLibX := A;
    Exit;
  End;
  OpenLibX := DiskLib(B, Ver);
End;

{ ---------------------------------------------------------- utility }

Function TagFind(Tags, Tag : LongInt) : LongInt;
Var T, N : LongInt;
Begin
  TagFind := 0;
  N := 0;
  While (Tags <> 0) And (N < 500) Do
  Begin
    Inc(N);
    T := SRL(Tags);
    If T = 0 Then Exit;
    If T = 1 Then Begin Tags := Tags + 8; Continue; End;
    If T = 2 Then Begin Tags := SRL(Tags + 4); Continue; End;
    If T = 3 Then Begin Tags := Tags + 8 + SRL(Tags + 4) * 8; Continue; End;
    If T = Tag Then
    Begin
      TagFind := Tags;
      Exit;
    End;
    Tags := Tags + 8;
  End;
End;

{ NextTagItem : A0 = adresse du pointeur }
Function TagNext(PP : LongInt) : LongInt;
Var Tags, T, N : LongInt;
Begin
  TagNext := 0;
  Tags := SRL(PP);
  N := 0;
  While (Tags <> 0) And (N < 500) Do
  Begin
    Inc(N);
    T := SRL(Tags);
    If T = 0 Then Begin SWL(PP, 0); Exit; End;
    If T = 1 Then Begin Tags := Tags + 8; Continue; End;
    If T = 2 Then Begin Tags := SRL(Tags + 4); Continue; End;
    If T = 3 Then Begin Tags := Tags + 8 + SRL(Tags + 4) * 8; Continue; End;
    SWL(PP, Tags + 8);
    TagNext := Tags;
    Exit;
  End;
  SWL(PP, 0);
End;

Procedure Amiga2DateX(Secs, Cd : LongInt);
Var Days, Y, M, D, Rm : LongInt;
Begin
  Days := Secs Div 86400;
  Rm := Secs Mod 86400;
  If Rm < 0 Then Begin Rm := Rm + 86400; Dec(Days); End;
  YmdOf(Days, Y, M, D);
  SWW(Cd, Rm Mod 60); SWW(Cd + 2, (Rm Div 60) Mod 60); SWW(Cd + 4, Rm Div 3600);
  SWW(Cd + 6, D); SWW(Cd + 8, M); SWW(Cd + 10, Y);
  SWW(Cd + 12, (Days + 0) Mod 7);
End;

Function Date2AmigaX(Cd : LongInt; Check : Boolean) : LongInt;
Var Y, M, D : LongInt;
Begin
  Y := SRW(Cd + 10); M := SRW(Cd + 8); D := SRW(Cd + 6);
  If Check And ((M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Or (Y < 1978) Or
     (SRW(Cd + 4) > 23) Or (SRW(Cd + 2) > 59) Or (SRW(Cd) > 59)) Then
  Begin
    Date2AmigaX := 0;
    Exit;
  End;
  Date2AmigaX := DaysOf(Y, M, D) * 86400 + SRW(Cd + 4) * 3600 + SRW(Cd + 2) * 60 + SRW(Cd);
End;

Function UpCh(C : LongInt) : LongInt;
Begin
  If ((C >= 97) And (C <= 122)) Or ((C >= 224) And (C <= 254) And (C <> 247)) Then UpCh := C - 32
  Else UpCh := C;
End;

Function LoCh(C : LongInt) : LongInt;
Begin
  If ((C >= 65) And (C <= 90)) Or ((C >= 192) And (C <= 222) And (C <> 215)) Then LoCh := C + 32
  Else LoCh := C;
End;

Function StrICmp(A, B, N : LongInt) : LongInt;
Var I, X, Y : LongInt;
Begin
  StrICmp := 0;
  I := 0;
  While (N < 0) Or (I < N) Do
  Begin
    X := UpCh(SRB(A + I)); Y := UpCh(SRB(B + I));
    If X <> Y Then
    Begin
      If X < Y Then StrICmp := -1 Else StrICmp := 1;
      Exit;
    End;
    If X = 0 Then Exit;
    Inc(I);
    If I > 65535 Then Exit;
  End;
End;

Var
  UniqueId : LongInt;

Procedure UDivMod(A, B : LongInt; Var Q, Rm : LongInt);
Var Qq, Rr : Int64; Ua, Ub : Int64;
Begin
  Ua := A And $FFFFFFFF; Ub := B And $FFFFFFFF;
  If Ub = 0 Then Begin Q := 0; Rm := 0; Exit; End;
  Qq := Ua Div Ub; Rr := Ua Mod Ub;
  Q := LongInt(Qq And $FFFFFFFF); Rm := LongInt(Rr And $FFFFFFFF);
End;

Procedure UtilFn(K : LongInt);
Var A, B, N, I, T : LongInt; X : Int64;
Begin
  Case K Of
    1..4 : R[0] := 0;
    5 : R[0] := TagFind(R[8], R[0]);                          { FindTagItem }
    6 : R[0] := TagData(R[8], R[0], R[1]);                    { GetTagData }
    7 : Begin                                                 { PackBoolTags }
          A := R[8]; B := R[9]; N := R[0];
          While (B <> 0) And (SRL(B) <> 0) Do
          Begin
            T := TagFind(A, SRL(B));
            If T <> 0 Then
            Begin
              If SRL(T + 4) <> 0 Then N := N Or SRL(B + 4) Else N := N And Not SRL(B + 4);
            End;
            B := B + 8;
          End;
          R[0] := N;
        End;
    8 : R[0] := TagNext(R[8]);                                { NextTagItem }
    9, 10, 14, 16, 31 : R[0] := 0;
    11 : Begin                                                { AllocateTagItems }
           R[0] := AllocVecX(MaxL(1, R[0]) * 8 + 8, MEMF_PUBLIC Or MEMF_CLEAR);
         End;
    12 : Begin                                                { CloneTagItems }
           A := R[8]; N := 0;
           I := A;
           While (I <> 0) And (N < 500) Do
           Begin
             If SRL(I) = 0 Then Break;
             If SRL(I) = 2 Then Begin I := SRL(I + 4); Continue; End;
             Inc(N); I := I + 8;
           End;
           B := AllocVecX(N * 8 + 8, MEMF_PUBLIC Or MEMF_CLEAR);
           I := A; T := B;
           While (I <> 0) And (B <> 0) Do
           Begin
             If SRL(I) = 0 Then Break;
             If SRL(I) = 2 Then Begin I := SRL(I + 4); Continue; End;
             SWL(T, SRL(I)); SWL(T + 4, SRL(I + 4));
             T := T + 8; I := I + 8;
           End;
           R[0] := B;
         End;
    13 : If R[8] <> 0 Then FreeVecX(R[8]);                    { FreeTagItems }
    15 : Begin                                                { TagInArray }
           A := R[8]; R[0] := 0;
           While SRL(A) <> 0 Do
           Begin
             If SRL(A) = R[0] Then Begin R[0] := 1; Break; End;
             A := A + 4;
           End;
         End;
    17 : Begin                                                { CallHookPkt }
           If R[8] <> 0 Then R[0] := CallCpuX(SRL(R[8] + 8), 0, False) Else R[0] := 0;
         End;
    20 : Amiga2DateX(R[0], R[8]);
    21 : R[0] := Date2AmigaX(R[8], False);
    22 : R[0] := Date2AmigaX(R[8], True);
    23, 24 : R[0] := R[0] * R[1];                              { SMult32, UMult32 }
    25 : Begin                                                { SDivMod32 }
           If R[1] = 0 Then Begin R[0] := 0; R[1] := 0; End
           Else Begin A := R[0] Div R[1]; B := R[0] Mod R[1]; R[0] := A; R[1] := B; End;
         End;
    26 : Begin UDivMod(R[0], R[1], A, B); R[0] := A; R[1] := B; End;
    27 : R[0] := StrICmp(R[8], R[9], -1);
    28 : R[0] := StrICmp(R[8], R[9], R[0]);
    29 : R[0] := UpCh(R[0] And 255);
    30 : R[0] := LoCh(R[0] And 255);
    33 : Begin X := Int64(R[0]) * Int64(R[1]); R[0] := LongInt(X And $FFFFFFFF); R[1] := LongInt(X Shr 32); End;
    34 : Begin
           X := (Int64(R[0]) And $FFFFFFFF) * (Int64(R[1]) And $FFFFFFFF);
           R[0] := LongInt(X And $FFFFFFFF); R[1] := LongInt((X Shr 32) And $FFFFFFFF);
         End;
    45 : Begin Inc(UniqueId); R[0] := UniqueId; End;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- keymap }

Procedure KeymapFn(K : LongInt);
Var I, N, C, Q : LongInt; S : String;
Begin
  Case K Of
    5 : ;
    6 : R[0] := 0;
    7 : R[0] := RawKeyConv(R[8], R[9], R[1]);                  { MapRawKey }
    8 : Begin                                                 { MapANSI : caractere -> touche }
          N := 0;
          For I := 0 To R[0] - 1 Do
          Begin
            C := SRB(R[8] + I);
            S := '';
            For Q := 0 To 127 Do
            Begin
              If MapKey(Q, 0) = C Then Begin S := Chr(Q) + #0; Break; End;
              If MapKey(Q, 1) = C Then Begin S := Chr(Q) + #1; Break; End;
            End;
            If (S <> '') And (N + 2 <= R[1]) Then
            Begin
              SWB(R[9] + N, Ord(S[1])); SWB(R[9] + N + 1, Ord(S[2]));
              N := N + 2;
            End;
          End;
          R[0] := N Div 2;
        End;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- math }

Const
  DMAX = 1.7E308;

Var
  FpOk : Boolean;

Function SafeE(X : Extended) : Extended;
Begin
  If X > DMAX Then X := DMAX;
  If X < -DMAX Then X := -DMAX;
  If (X > -1.0E-307) And (X < 1.0E-307) Then X := 0;
  SafeE := X;
End;

Function Pow2(E : LongInt) : Extended;
Var X : Extended;
Begin
  X := 1;
  While E > 0 Do Begin X := X * 2; Dec(E); End;
  While E < 0 Do Begin X := X / 2; Inc(E); End;
  Pow2 := X;
End;

{ FFP de Motorola : mantisse 24 bits, signe bit 7, exposant excedent 64 }
Function FfpToE(V : LongInt) : Extended;
Var M : LongInt; X : Extended;
Begin
  M := (V Shr 8) And $FFFFFF;
  If M = 0 Then Begin FfpToE := 0; Exit; End;
  X := M * Pow2((V And $7F) - 64 - 24);
  If (V And $80) <> 0 Then X := -X;
  FfpToE := X;
End;

Function EToFfp(X : Extended) : LongInt;
Var E, M, S : LongInt;
Begin
  EToFfp := 0;
  If X = 0 Then Exit;
  S := 0;
  If X < 0 Then Begin S := $80; X := -X; End;
  E := 0;
  While X >= 1 Do Begin X := X / 2; Inc(E); If E > 200 Then Break; End;
  While X < 0.5 Do Begin X := X * 2; Dec(E); If E < -200 Then Break; End;
  M := Round(X * 16777216.0);
  If M >= $1000000 Then Begin M := M Shr 1; Inc(E); End;
  If E + 64 < 0 Then Exit;
  If E + 64 > 127 Then Begin EToFfp := LongInt($FFFFFF00) Or $7F Or S; Exit; End;
  EToFfp := (M Shl 8) Or S Or (E + 64);
End;

Function DblToE(Hi, Lo : LongInt; Var Bad : Boolean) : Extended;
Var W : Array[0..1] Of LongInt; D : Double;
Begin
  Bad := ((Hi Shr 20) And $7FF) = $7FF;
  If Bad Or (((Hi Shr 20) And $7FF) = 0) Then
  Begin
    DblToE := 0;
    Exit;
  End;
  W[0] := Lo; W[1] := Hi;
  Move(W, D, 8);
  DblToE := D;
End;

Procedure EToDbl(X : Extended; Var Hi, Lo : LongInt);
Var W : Array[0..1] Of LongInt; D : Double;
Begin
  D := SafeE(X);
  Move(D, W, 8);
  Lo := W[0]; Hi := W[1];
End;

Function SglToE(V : LongInt; Var Bad : Boolean) : Extended;
Var S : Single;
Begin
  Bad := ((V Shr 23) And $FF) = $FF;
  If Bad Or (((V Shr 23) And $FF) = 0) Then
  Begin
    SglToE := 0;
    Exit;
  End;
  Move(V, S, 4);
  SglToE := S;
End;

Function EToSgl(X : Extended) : LongInt;
Var S : Single; V : LongInt;
Begin
  If X > 3.4E38 Then X := 3.4E38;
  If X < -3.4E38 Then X := -3.4E38;
  If (X > -1.2E-38) And (X < 1.2E-38) Then X := 0;
  S := X;
  Move(S, V, 4);
  EToSgl := V;
End;

Procedure SetCmp(C : LongInt);
Begin
  FV := 0; FC := 0;
  If C = 0 Then Begin FZ := 1; FN := 0; End
  Else If C < 0 Then Begin FZ := 0; FN := 1; End
  Else Begin FZ := 0; FN := 0; End;
End;

Function ECmp(A, B : Extended) : LongInt;
Begin
  If A > B Then ECmp := 1 Else If A < B Then ECmp := -1 Else ECmp := 0;
End;

Function EFix(X : Extended) : LongInt;
Begin
  If X >= 2147483647.0 Then EFix := $7FFFFFFF
  Else If X <= -2147483648.0 Then EFix := LongInt($80000000)
  Else EFix := Trunc(X);
End;

Function EFloor(X : Extended) : Extended;
Var F : Extended;
Begin
  If (X > 1.0E18) Or (X < -1.0E18) Then Begin EFloor := X; Exit; End;
  F := Int(X);
  If F > X Then F := F - 1;
  EFloor := F;
End;

Function ECeil(X : Extended) : Extended;
Begin
  ECeil := -EFloor(-X);
End;

Function EArcSin(X : Extended) : Extended;
Begin
  If X >= 1 Then EArcSin := Pi / 2
  Else If X <= -1 Then EArcSin := -Pi / 2
  Else EArcSin := ArcTan(X / Sqrt(1 - X * X));
End;

Function EExp(X : Extended) : Extended;
Begin
  If X > 709 Then EExp := DMAX
  Else If X < -709 Then EExp := 0
  Else EExp := Exp(X);
End;

Function ELn(X : Extended) : Extended;
Begin
  If X <= 0 Then ELn := -DMAX Else ELn := Ln(X);
End;

Function EPow(B, E : Extended) : Extended;
Var I : LongInt; X : Extended;
Begin
  If B = 0 Then Begin If E > 0 Then EPow := 0 Else EPow := 1; Exit; End;
  If B < 0 Then
  Begin
    If (E = Int(E)) And (Abs(E) < 10000) Then
    Begin
      X := 1;
      For I := 1 To Abs(Trunc(E)) Do X := SafeE(X * B);
      If (E < 0) And (X <> 0) Then X := 1 / X;
      EPow := X;
    End
    Else EPow := 0;
    Exit;
  End;
  X := E * Ln(B);
  EPow := EExp(X);
End;

{ fonctions transcendantes communes : N = numero, X = argument }
Function TransE(N : LongInt; X, Y : Extended; Var C : Extended) : Extended;
Var V : Extended;
Begin
  V := 0; C := 0;
  Case N Of
    5 : V := ArcTan(X);
    6 : If Abs(X) < 1.0E15 Then V := Sin(X);
    7 : If Abs(X) < 1.0E15 Then V := Cos(X) Else V := 1;
    8 : If Abs(X) < 1.0E15 Then
        Begin
          C := Cos(X);
          If Abs(C) < 1.0E-300 Then V := DMAX Else V := Sin(X) / C;
        End;
    9 : If Abs(X) < 1.0E15 Then Begin V := Sin(X); C := Cos(X); End Else C := 1;
    10 : V := SafeE((EExp(X) - EExp(-X)) / 2);
    11 : V := SafeE((EExp(X) + EExp(-X)) / 2);
    12 : If X > 40 Then V := 1 Else If X < -40 Then V := -1
         Else V := (EExp(X) - EExp(-X)) / (EExp(X) + EExp(-X));
    13 : V := EExp(X);
    14 : V := ELn(X);
    15 : V := SafeE(EPow(X, Y));
    16 : If X > 0 Then V := Sqrt(X);
    19 : V := EArcSin(X);
    20 : V := Pi / 2 - EArcSin(X);
    21 : If X > 0 Then V := Ln(X) / Ln(10) Else V := -DMAX;
  End;
  TransE := SafeE(V);
End;

Procedure FfpFn(K : LongInt);
Var A, B : Extended;
Begin
  Case K Of
    5 : R[0] := EFix(FfpToE(R[0]));
    6 : R[0] := EToFfp(R[0]);
    7 : Begin R[0] := ECmp(FfpToE(R[1]), FfpToE(R[0])); SetCmp(R[0]); End;
    8 : Begin A := FfpToE(R[1]); If A > 0 Then R[0] := 1 Else If A < 0 Then R[0] := -1 Else R[0] := 0; SetCmp(R[0]); End;
    9 : R[0] := R[0] And Not $80;
    10 : If R[0] <> 0 Then R[0] := R[0] Xor $80;
    11 : R[0] := EToFfp(FfpToE(R[1]) + FfpToE(R[0]));
    12 : R[0] := EToFfp(FfpToE(R[1]) - FfpToE(R[0]));
    13 : R[0] := EToFfp(FfpToE(R[1]) * FfpToE(R[0]));
    14 : Begin
           B := FfpToE(R[0]);
           If B = 0 Then R[0] := LongInt($FFFFFF7F) Else R[0] := EToFfp(FfpToE(R[1]) / B);
         End;
    15 : R[0] := EToFfp(EFloor(FfpToE(R[0])));
    16 : R[0] := EToFfp(ECeil(FfpToE(R[0])));
  Else
    R[0] := 0;
  End;
End;

Procedure FfptFn(K : LongInt);
Var X, C : Extended; Bad : Boolean;
Begin
  Case K Of
    5..14, 16, 19..21 :
      Begin
        X := TransE(K, FfpToE(R[0]), 0, C);
        If K = 9 Then SWL(R[1], EToFfp(C));
        R[0] := EToFfp(X);
      End;
    15 : R[0] := EToFfp(TransE(15, FfpToE(R[0]), FfpToE(R[1]), C));
    17 : R[0] := EToSgl(FfpToE(R[0]));
    18 : R[0] := EToFfp(SglToE(R[0], Bad));
  Else
    R[0] := 0;
  End;
End;

Procedure DBasFn(K : LongInt);
Var A, B : Extended; Ba, Bb : Boolean; H, L : LongInt;
Begin
  A := DblToE(R[0], R[1], Ba);
  B := DblToE(R[2], R[3], Bb);
  Case K Of
    5 : R[0] := EFix(A);
    6 : Begin EToDbl(R[0], H, L); R[0] := H; R[1] := L; End;
    7 : Begin R[0] := ECmp(A, B); SetCmp(R[0]); End;
    8 : Begin R[0] := ECmp(A, 0); SetCmp(R[0]); End;
    9 : R[0] := R[0] And $7FFFFFFF;
    10 : If (R[0] Or R[1]) <> 0 Then R[0] := R[0] Xor LongInt($80000000);
    11..16 :
      Begin
        If Ba Or Bb Then Exit;
        Case K Of
          11 : A := A + B;
          12 : A := A - B;
          13 : A := A * B;
          14 : If B = 0 Then A := DMAX Else A := A / B;
          15 : A := EFloor(A);
          16 : A := ECeil(A);
        End;
        EToDbl(A, H, L); R[0] := H; R[1] := L;
      End;
  Else
    R[0] := 0;
  End;
End;

Procedure DTransFn(K : LongInt);
Var A, B, C : Extended; Ba, Bb : Boolean; H, L : LongInt;
Begin
  A := DblToE(R[0], R[1], Ba);
  Case K Of
    5..14, 16, 19..21 :
      Begin
        If Ba Then Exit;
        A := TransE(K, A, 0, C);
        If K = 9 Then Begin EToDbl(C, H, L); SWL(R[8], H); SWL(R[8] + 4, L); End;
        EToDbl(A, H, L); R[0] := H; R[1] := L;
      End;
    15 : Begin
           B := DblToE(R[2], R[3], Bb);
           A := TransE(15, A, B, C);
           EToDbl(A, H, L); R[0] := H; R[1] := L;
         End;
    17 : R[0] := EToSgl(A);
    18 : Begin A := SglToE(R[0], Ba); EToDbl(A, H, L); R[0] := H; R[1] := L; End;
  Else
    R[0] := 0;
  End;
End;

Procedure SBasFn(K : LongInt);
Var A, B : Extended; Ba, Bb : Boolean;
Begin
  A := SglToE(R[0], Ba);
  B := SglToE(R[1], Bb);
  Case K Of
    5 : R[0] := EFix(A);
    6 : R[0] := EToSgl(R[0]);
    7 : Begin R[0] := ECmp(A, B); SetCmp(R[0]); End;
    8 : Begin R[0] := ECmp(A, 0); SetCmp(R[0]); End;
    9 : R[0] := R[0] And $7FFFFFFF;
    10 : If R[0] <> 0 Then R[0] := R[0] Xor LongInt($80000000);
    11 : R[0] := EToSgl(A + B);
    12 : R[0] := EToSgl(A - B);
    13 : R[0] := EToSgl(A * B);
    14 : If B = 0 Then R[0] := EToSgl(3.4E38) Else R[0] := EToSgl(A / B);
    15 : R[0] := EToSgl(EFloor(A));
    16 : R[0] := EToSgl(ECeil(A));
  Else
    R[0] := 0;
  End;
End;

Procedure STransFn(K : LongInt);
Var A, C : Extended; Ba : Boolean;
Begin
  A := SglToE(R[0], Ba);
  Case K Of
    5..14, 16, 19..21 :
      Begin
        A := TransE(K, A, 0, C);
        If K = 9 Then SWL(R[8], EToSgl(C));
        R[0] := EToSgl(A);
      End;
    15 : R[0] := EToSgl(TransE(15, A, SglToE(R[1], Ba), C));
    17 : ;
    18 : ;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- locale }

Const
  JourL : Array[0..6] Of String[9] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');
  MoisL : Array[1..12] Of String[9] = ('janvier', 'f'#233'vrier', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'ao'#251't', 'septembre', 'octobre', 'novembre', 'd'#233'cembre');

Var
  LocBase, LocStrs : Array[0..63] Of LongInt;
  TheLocale : LongInt;

Function LocStr(Id : LongInt) : String;
Begin
  Case Id Of
    1..7 : LocStr := JourL[Id - 1];
    8..14 : LocStr := Copy(JourL[Id - 8], 1, 3) + '.';
    15..26 : LocStr := MoisL[Id - 14];
    27..38 : LocStr := Copy(MoisL[Id - 26], 1, 4);
    39 : LocStr := 'Oui';
    40 : LocStr := 'Non';
    41 : LocStr := 'AM';
    42 : LocStr := 'PM';
    43 : LocStr := '-';
    44 : LocStr := '-';
    45 : LocStr := #171;
    46 : LocStr := #187;
    47 : LocStr := 'Hier';
    48 : LocStr := 'Aujourd''hui';
    49 : LocStr := 'Demain';
    50 : LocStr := 'Futur';
  Else
    LocStr := '';
  End;
End;

Function MakeLocale : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(200, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(A, NewStr('francais.language'));
  SWL(A + 4, NewStr('fran'#231'ais'));
  SWL(A + 8, SRL(A + 4));
  SWL(A + 56, $43414E);                 { CAN }
  SWL(A + 60, 1);
  SWL(A + 64, 300);
  SWB(A + 68, 0);
  SWL(A + 72, NewStr('%A %e %B %Y %H:%M:%S'));
  SWL(A + 76, NewStr('%A %e %B %Y'));
  SWL(A + 80, NewStr('%H:%M:%S'));
  SWL(A + 84, NewStr('%Y-%m-%d %H:%M:%S'));
  SWL(A + 88, NewStr('%Y-%m-%d'));
  SWL(A + 92, NewStr('%H:%M'));
  SWL(A + 96, NewStr(','));
  SWL(A + 100, NewStr(' '));
  SWL(A + 104, NewStr(' '));
  SWL(A + 108, NewStr(#3));
  SWL(A + 112, NewStr(#3));
  SWL(A + 116, NewStr(','));
  SWL(A + 120, NewStr(' '));
  SWL(A + 124, NewStr(' '));
  SWL(A + 128, NewStr(#3));
  SWL(A + 132, NewStr(#3));
  SWB(A + 136, 2); SWB(A + 137, 2);
  SWL(A + 140, NewStr('$'));
  SWL(A + 144, NewStr('c'));
  SWL(A + 148, NewStr('CAD'));
  SWL(A + 152, NewStr(''));
  SWL(A + 160, NewStr('-'));
  MakeLocale := A;
End;

{ date (DateStamp) selon un gabarit strftime }
Function FmtDate(F : String; Days, Mins, Ticks : LongInt) : String;
Var I, Y, M, D, H, Mi, Se, W : LongInt; S : String; C : Char;
Begin
  YmdOf(Days, Y, M, D);
  H := Mins Div 60; Mi := Mins Mod 60; Se := Ticks Div 50;
  W := Days Mod 7;
  S := '';
  I := 1;
  While I <= Length(F) Do
  Begin
    C := F[I];
    If (C = '%') And (I < Length(F)) Then
    Begin
      Inc(I);
      Case F[I] Of
        'a' : S := S + LocStr(8 + W);
        'A' : S := S + LocStr(1 + W);
        'b', 'h' : S := S + LocStr(27 + M - 1);
        'B' : S := S + LocStr(15 + M - 1);
        'c' : S := S + FmtDate('%a %b %d %H:%M:%S %Y', Days, Mins, Ticks);
        'd' : S := S + Two(D);
        'e' : S := S + IStr(D);
        'D' : S := S + Two(M) + '/' + Two(D) + '/' + Two(Y Mod 100);
        'H' : S := S + Two(H);
        'I' : If H Mod 12 = 0 Then S := S + '12' Else S := S + Two(H Mod 12);
        'j' : S := S + PadL(IStr(Days - DaysOf(Y, 1, 1) + 1), 3);
        'm' : S := S + Two(M);
        'M' : S := S + Two(Mi);
        'n' : S := S + Chr(10);
        'p' : If H < 12 Then S := S + 'AM' Else S := S + 'PM';
        'q' : S := S + IStr(H);
        'Q' : If H Mod 12 = 0 Then S := S + '12' Else S := S + IStr(H Mod 12);
        'r' : S := S + FmtDate('%I:%M:%S %p', Days, Mins, Ticks);
        'R' : S := S + Two(H) + ':' + Two(Mi);
        'S' : S := S + Two(Se);
        't' : S := S + Chr(9);
        'T' : S := S + Two(H) + ':' + Two(Mi) + ':' + Two(Se);
        'w' : S := S + IStr(W);
        'x' : S := S + Two(D) + '/' + Two(M) + '/' + Two(Y Mod 100);
        'X' : S := S + Two(H) + ':' + Two(Mi) + ':' + Two(Se);
        'y' : S := S + Two(Y Mod 100);
        'Y' : S := S + IStr(Y);
        '%' : S := S + '%';
      End;
    End
    Else S := S + C;
    Inc(I);
  End;
  FmtDate := S;
End;

{ remet une chaine a un crochet (A0 crochet, A2 locale, A1 caractere) }
Procedure HookChars(Hook, Loc : LongInt; S : String; Zero : Boolean);
Var I : LongInt;
Begin
  If Hook = 0 Then Exit;
  For I := 1 To Length(S) Do
  Begin
    R[8] := Hook; R[10] := Loc; R[9] := Ord(S[I]);
    CallCpuX(SRL(Hook + 8), 0, False);
  End;
  If Zero Then
  Begin
    R[8] := Hook; R[10] := Loc; R[9] := 0;
    CallCpuX(SRL(Hook + 8), 0, False);
  End;
End;

Procedure LocaleFn(K : LongInt);
Var A, I, C : LongInt; S : String;
Begin
  Case K Of
    1 : R[0] := LibBase[LB_LOCALE];
    6, 7 : R[0] := 0;
    8 : R[0] := LoCh(R[0] And 255);
    9 : R[0] := UpCh(R[0] And 255);
    10 : Begin                                                { FormatDate }
           A := R[10];
           S := FmtDate(SGetZ(R[9], 255), SRL(A), SRL(A + 4), SRL(A + 8));
           HookChars(R[11], R[8], S, True);
         End;
    11 : Begin                                                { FormatString }
           A := DoFmt(R[9], R[10], False);
           S := '';
           For I := 0 To MinL(FmtN, 255) - 1 Do S := S + FmtBig[I];
           HookChars(R[11], R[8], S, True);
           R[0] := A;
         End;
    12 : R[0] := R[9];                                        { GetCatalogStr : texte par defaut }
    13 : Begin                                                { GetLocaleStr }
           I := R[0] And 63;
           If LocStrs[I] = 0 Then LocStrs[I] := NewStr(LocStr(I));
           R[0] := LocStrs[I];
         End;
    14..24 : Begin
           C := R[0] And 255;
           Case K Of
             14 : I := Ord(((C >= 48) And (C <= 57)) Or (UpCh(C) <> LoCh(C)));
             15 : I := Ord(UpCh(C) <> LoCh(C));
             16 : I := Ord((C < 32) Or (C = 127));
             17 : I := Ord((C >= 48) And (C <= 57));
             18 : I := Ord((C > 32) And (C <> 127) And (C <> 160));
             19 : I := Ord((LoCh(C) = C) And (UpCh(C) <> C));
             20 : I := Ord((C >= 32) And (C <> 127));
             21 : I := Ord(((C > 32) And (C < 48)) Or ((C > 57) And (C < 65)) Or ((C > 90) And (C < 97)) Or ((C > 122) And (C < 127)));
             22 : I := Ord((C = 32) Or ((C >= 9) And (C <= 13)) Or (C = 160));
             23 : I := Ord((UpCh(C) = C) And (LoCh(C) <> C));
             24 : I := Ord(((C >= 48) And (C <= 57)) Or ((C >= 65) And (C <= 70)) Or ((C >= 97) And (C <= 102)));
           Else
             I := 0;
           End;
           R[0] := I;
         End;
    25 : R[0] := 0;                                           { OpenCatalogA : pas de catalogue }
    26 : Begin                                                { OpenLocale }
           If TheLocale = 0 Then TheLocale := MakeLocale;
           R[0] := TheLocale;
         End;
    27 : R[0] := 0;
    29 : Begin                                                { StrConvert : copie }
           I := 0;
           While (I < R[0] - 1) And (SRB(R[9] + I) <> 0) Do
           Begin
             SWB(R[10] + I, SRB(R[9] + I));
             Inc(I);
           End;
           If R[0] > 0 Then SWB(R[10] + I, 0);
           R[0] := I;
         End;
    30 : R[0] := StrICmp(R[9], R[10], R[0]);
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- lowlevel }

Var
  LlTime : LongInt;

Function JoyPortState(P : LongInt) : LongInt;
Var J, V : LongInt;
Begin
  If P = 0 Then
  Begin
    V := $20000000 Or ((Joy0Dat Shr 8) And $FF) Shl 8 Or (Joy0Dat And $FF);
    If MouseBtnL Then V := V Or $400000;
    If MouseBtnR Then V := V Or $800000;
    JoyPortState := V;
    Exit;
  End;
  J := JoyPort2;
  V := $30000000;
  If (J And 1) <> 0 Then V := V Or 8;
  If (J And 2) <> 0 Then V := V Or 4;
  If (J And 4) <> 0 Then V := V Or 2;
  If (J And 8) <> 0 Then V := V Or 1;
  If (J And $80) <> 0 Then V := V Or $400000;
  If (J And $40) <> 0 Then V := V Or $800000;
  JoyPortState := V;
End;

Procedure LowLevelFn(K : LongInt);
Var N : LongInt;
Begin
  Case K Of
    5 : R[0] := JoyPortState(R[0]);
    6 : R[0] := 4;                                            { LANG_FRENCH }
    8 : R[0] := $FF;                                          { GetKey }
    9 : ;
    17 : Begin                                                { ElapsedTime : EClockVal en A0 }
           N := NowMs;
           R[0] := ((N - LlTime) * 65536) Div 1000;
           LlTime := N;
         End;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- diskfont }

Procedure DFontFn(K : LongInt);
Var A, N : LongInt;
Begin
  Case K Of
    5 : R[0] := OpenFontX(R[8]);                              { OpenDiskFont }
    6 : Begin                                                 { AvailFonts }
          A := R[8];
          If R[0] < 2 + 2 * 10 Then
          Begin
            R[0] := 2 + 2 * 10 - R[0];
            Exit;
          End;
          SWW(A, 2);
          For N := 0 To 1 Do
          Begin
            SWW(A + 2 + N * 10, 2);                           { AFF_DISK }
            If N = 0 Then Begin SWL(A + 4 + N * 10, NewStr('topaz.font')); SWW(A + 8 + N * 10, 8); End
            Else Begin SWL(A + 4 + N * 10, NewStr('Plaque.font')); SWW(A + 8 + N * 10, 16); End;
            SWB(A + 10 + N * 10, 0); SWB(A + 11 + N * 10, 0);
          End;
          R[0] := 0;
        End;
    9 : R[0] := OpenFontX(R[9]);
  Else
    R[0] := 0;
  End;
End;
{ ==================================================================== }
{ icon.library : fichiers .info (DiskObject) et icones par defaut       }
{ ==================================================================== }
{ Un fichier .info est lu tel quel (en-tete DiskObject de 78 octets,
  DrawerData, images planaires, outil par defaut, types d'outil) dans un
  bloc de la memoire de l'Amiga. Les icones par defaut sont des dessins
  originaux de 32 x 16 points en 4 couleurs (0 gris, 1 noir, 2 blanc,
  3 bleu), ecrits plus bas sous forme de chaines. }

Const
  NIcon = 13;
  IC_DISK = 0; IC_RAM = 1; IC_DRAWER = 2; IC_TOOL = 3; IC_PROJECT = 4; IC_TRASH = 5;
  IC_SHELL = 6; IC_PREFS = 7; IC_CLOCK = 8; IC_CALC = 9; IC_NOTE = 10; IC_VIEW = 11;
  IC_GAME = 12;
  WBDISK = 1; WBDRAWER = 2; WBTOOL = 3; WBPROJECT = 4; WBGARBAGE = 5; WBDEVICE = 6;
  WBKICK = 7; WBAPPICON = 8;
  DO_SIZE = 148;
  NO_ICON_POS = LongInt($80000000);
  IconArt : Array[0..NIcon * 16 - 1] Of String[32] = (
    '................................', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kbbbkwwwwwwwwwwwwwwwwwwkbbbk..', '..kbbbkwwwkkkkkkkkkkkkwwwkbbbk..',
    '..kbbbkwwwwwwwwwwwwwwwwwwkbbbk..', '..kbbbkwwwkkkkkkkkkkwwwwwkbbbk..',
    '..kbbbkwwwwwwwwwwwwwwwwwwkbbbk..', '..kbbbbkkkkkkkkkkkkkkkkkkbbbbk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbbbbk..', '..kbbbbbbkkkkkkkkkkkkkkbbbbbbk..',
    '..kbbbbbbkwwwwwwkkkwwwkbbbbbbk..', '..kbbbbbbkwwwwwwkkkwwwkbbbbbbk..',
    '..kbbbbbbkwwwwwwkkkwwwkbbbbbbk..', '..kkbbbbbkwwwwwwwwwwwwkbbbbbbk..',
    '...kkkkkkkkkkkkkkkkkkkkkkkkkkk..', '................................',
    '................................', '.....k...k...k...k...k...k......',
    '.....k...k...k...k...k...k......', '...kkkkkkkkkkkkkkkkkkkkkkkkkk...',
    '...kbbbbbbbbbbbbbbbbbbbbbbbbk...', '...kbwwwwwwwwwwwwwwwwwwwwwwbk...',
    '...kbwkkkkwwkkkwwkwwwkwwwwwbk...', '...kbwkwwkwkwwwkwkkwkkwwwwwbk...',
    '...kbwkkkkwkkkkkwkwkwkwwwwwbk...', '...kbwkwkwwkwwwkwkwwwkwwwwwbk...',
    '...kbwkwwkwkwwwkwkwwwkwwwwwbk...', '...kbwwwwwwwwwwwwwwwwwwwwwwbk...',
    '...kbbbbbbbbbbbbbbbbbbbbbbbbk...', '...kkkkkkkkkkkkkkkkkkkkkkkkkk...',
    '.....k...k...k...k...k...k......', '.....k...k...k...k...k...k......',
    '................................', '...kkkkkkkkkkkkkkkkkkkkkkkkkk...',
    '...kwwwwwwwwwwwwwwwwwwwwwwwwk...', '...kwbbbbbbbbbbbbbbbbbbbbbbwk...',
    '...kwbwwwwwwwwwwwwwwwwwwwwbwk...', '...kwbwwwwwwwkkkkkkwwwwwwwbwk...',
    '...kwbwwwwwwwkwwwwkwwwwwwwbwk...', '...kwbwwwwwwwkkkkkkwwwwwwwbwk...',
    '...kwbbbbbbbbbbbbbbbbbbbbbbwk...', '...kwwwwwwwwwwwwwwwwwwwwwwwwk...',
    '...kwbbbbbbbbbbbbbbbbbbbbbbwk...', '...kwbwwwwwwwkkkkkkwwwwwwwbwk...',
    '...kwbwwwwwwwkwwwwkwwwwwwwbwk...', '...kwbbbbbbbbbbbbbbbbbbbbbbwk...',
    '...kkkkkkkkkkkkkkkkkkkkkkkkkk...', '................................',
    '................................', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbkwwk..', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kwwwwwwwwwwwwwwwwwwwwwwwwwwk..', '..kwwwwwwwwwwkkwwwwwwwwwwwwwwk..',
    '..kwwwwwwwkwkkkkwkwwwwwwwwwwwk..', '..kwwwwwwwwkkwwkkwwwwwwwwwwwwk..',
    '..kwwwwwwwkkwwwwkkwwwwwwwwwwwk..', '..kwwwwwwwwkkwwkkwwwwbbbbbbwwk..',
    '..kwwwwwwwkwkkkkwkwwwbwwwwbwwk..', '..kwwwwwwwwwwkkwwwwwwbbbbbbwwk..',
    '..kwwwwwwwwwwwwwwwwwwwwwwwwwwk..', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '................................', '................................',
    '................................', '.......kkkkkkkkkkkkkkkk.........',
    '.......kwwwwwwwwwwwwwwkk........', '.......kwwwwwwwwwwwwwwkwk.......',
    '.......kwkkkkkkkkkkwwwkkkk......', '.......kwwwwwwwwwwwwwwwwwk......',
    '.......kwkkkkkkkkkkkkkkwwk......', '.......kwwwwwwwwwwwwwwwwwk......',
    '.......kwkkkkkkkkkkkkwwwwk......', '.......kwwwwwwwwwwwwwwwwwk......',
    '.......kwkkkkkkkkkkkkkkwwk......', '.......kwwwwwwwwwwwwwwwwwk......',
    '.......kwkkkkkkkkwwwwwwwwk......', '.......kwwwwwwwwwwwwwwwwwk......',
    '.......kkkkkkkkkkkkkkkkkkk......', '................................',
    '.............kkkkkk.............', '..........kkkkwwwwkkkk..........',
    '.....kkkkkkkkkkkkkkkkkkkkkk.....', '.....kwwwwwwwwwwwwwwwwwwwwk.....',
    '.....kkkkkkkkkkkkkkkkkkkkkk.....', '......kwwbwwbwwbwwbwwbwwwk......',
    '......kwwbwwbwwbwwbwwbwwwk......', '......kwwbwwbwwbwwbwwbwwwk......',
    '......kwwbwwbwwbwwbwwbwwwk......', '......kwwbwwbwwbwwbwwbwwwk......',
    '......kwwbwwbwwbwwbwwbwwwk......', '......kwwbwwbwwbwwbwwbwwwk......',
    '......kwwbwwbwwbwwbwwbwwwk......', '......kwwwwwwwwwwwwwwwwwwk......',
    '.......kkkkkkkkkkkkkkkkkk.......', '................................',
    '................................', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbkwwk..', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbbbbk..', '..kbwwwbwwbbbbbbbbbbbbbbbbbbbk..',
    '..kbbwwbbwwbbbbbbbbbbbbbbbbbbk..', '..kbbwwbbbwwbbbbbbbbbbbbbbbbbk..',
    '..kbbwwbbwwbbbbbbbbbbbbbbbbbbk..', '..kbwwwwbwbbbwwwwwwbbbbbbbbbbk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbbbbk..', '..kbbbbbbbbbbbbbbbbbbbbbbbbbbk..',
    '..kbbbbbbbbbbbbbbbbbbbbbbbbbbk..', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '................................', '................................',
    '................................', '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..',
    '..kwwwwwwwwwwwwwwwwwwwwwwwwwwk..', '..kwkkkkkkkkkkkkkkkkkkkkkkkwwk..',
    '..kwkwwwwwwkbbbkwwwwwwwwwwkwwk..', '..kwkkkkkkkkbbbkkkkkkkkkkkkwwk..',
    '..kwwwwwwwwwkkkwwwwwwwwwwwwwwk..', '..kwkkkkkkkkkkkkkkkkkkkkkkkwwk..',
    '..kwkwwwwwwwwwwwwwwkbbbkwwkwwk..', '..kwkkkkkkkkkkkkkkkkbbbkkkkwwk..',
    '..kwwwwwwwwwwwwwwwwkkkwwwwwwwk..', '..kwkkkkkkkkkkkkkkkkkkkkkkkwwk..',
    '..kwkwwkbbbkwwwwwwwwwwwwwwkwwk..', '..kwkkkkbbbkkkkkkkkkkkkkkkkwwk..',
    '..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..', '................................',
    '...........kkkkkkkkkk...........', '........kkkwwwwwwwwwwkkk........',
    '......kkwwwwwwwkwwwwwwwwkk......', '.....kwwwkwwwwwkwwwwwwkwwwk.....',
    '....kwwwwwwwwwwkwwwwwwwwwwwk....', '....kwwwwwwwwwwkwwwwwwwwwwwk....',
    '...kwwkwwwwwwwwkwwwwwwwwwkwwk...', '...kwwwwwwwwwwwkbbbbbbbwwwwwk...',
    '...kwwkwwwwwwwwwwwwwwwwwwkwwk...', '....kwwwwwwwwwwwwwwwwwwwwwwk....',
    '....kwwwwwwwwwwwwwwwwwwwwwwk....', '.....kwwwkwwwwwwwwwwwwkwwwk.....',
    '......kkwwwwwwwkwwwwwwwwkk......', '........kkkwwwwwwwwwwkkk........',
    '...........kkkkkkkkkk...........', '................................',
    '........kkkkkkkkkkkkkkkk........', '........kbbbbbbbbbbbbbbk........',
    '........kbkkkkkkkkkkkkbk........', '........kbkwwwwwwwkwkwbk........',
    '........kbkkkkkkkkkkkkbk........', '........kbbbbbbbbbbbbbbk........',
    '........kbwwbwwbwwbkkbbk........', '........kbbbbbbbbbbbbbbk........',
    '........kbwwbwwbwwbkkbbk........', '........kbbbbbbbbbbbbbbk........',
    '........kbwwbwwbwwbkkbbk........', '........kbbbbbbbbbbbbbbk........',
    '........kbwwwwwbwwbwwbbk........', '........kbbbbbbbbbbbbbbk........',
    '........kkkkkkkkkkkkkkkk........', '................................',
    '................................', '.......kkkkkkkkkkkkkkkkkkk......',
    '.......kbbbbbbbbbbbbbbbbbk......', '.......kkkkkkkkkkkkkkkkkkk......',
    '.......kwwwwwwwwwwwwwwwwwk......', '.......kwkkkkkwkkkkkkwwwwk......',
    '.......kwwwwwwwwwwwwwwwwwk......', '.......kwkkkkkkkkwkkkkkwwk......',
    '.......kwwwwwwwwwwwwwwwwwk......', '.......kwkkkwkkkkkkkkwwwwk......',
    '.......kwwwwwwwwwwwwwwwkwk......', '.......kwkkkkkkkwwwwwwkbkk......',
    '.......kwwwwwwwwwwwwwkbkwk......', '.......kwwwwwwwwwwwwkkkwwk......',
    '.......kkkkkkkkkkkkkkkkkkk......', '................................',
    '................................', '................................',
    '..........kkkkkkkkkkkk..........', '.......kkkwwwwwwwwwwwwkkk.......',
    '.....kkwwwwwwkkkkkkwwwwwwkk.....', '....kwwwwwwkkbbbbbbkkwwwwwwk....',
    '...kwwwwwwkbbbkkkkbbbkwwwwwwk...', '..kwwwwwwwkbbkkkkkkbbkwwwwwwwk..',
    '...kwwwwwwkbbbkkkkbbbkwwwwwwk...', '....kwwwwwwkkbbbbbbkkwwwwwwk....',
    '.....kkwwwwwwkkkkkkwwwwwwkk.....', '.......kkkwwwwwwwwwwwwkkk.......',
    '..........kkkkkkkkkkkk..........', '................................',
    '................................', '................................',
    '................................', '...............kkk..............',
    '..............kbbbk.............', '..............kbbbk.............',
    '...............kkk..............', '...............kwk..............',
    '...............kwk..............', '...............kwk..............',
    '.......kkkkkkkkkwkkkkkkkk.......', '......kwwwwwwwwwwwwwwwwwwk......',
    '.....kwbbkwwwwwwwwwwwwwwwwk.....', '.....kwbbkwwwwwwwwwwwwwwwwk.....',
    '.....kwwwwwwwwwwwwwwwwwwwwk.....', '......kkkkkkkkkkkkkkkkkkkk......',
    '................................', '................................');

Var
  IconImg : Array[0..NIcon - 1, 0..1] Of LongInt;

{ image planaire (2 plans) d'un dessin ; Sel : couleurs complementees }
Function IconImage(N : LongInt; Sel : Boolean) : LongInt;
Var A, D, Y, X, C, W0, W1 : LongInt; S : String[32];
Begin
  A := AllocMemX(20 + 2 * 2 * 2 * 16, MEMF_CHIP Or MEMF_CLEAR);
  D := A + 20;
  SWW(A, 0); SWW(A + 2, 0); SWW(A + 4, 32); SWW(A + 6, 16); SWW(A + 8, 2);
  SWL(A + 10, D); SWB(A + 14, 3); SWB(A + 15, 0); SWL(A + 16, 0);
  For Y := 0 To 15 Do
  Begin
    S := IconArt[N * 16 + Y];
    W0 := 0; W1 := 0;
    For X := 0 To 31 Do
    Begin
      Case S[X + 1] Of
        'k' : C := 1;
        'w' : C := 2;
        'b' : C := 3;
      Else
        C := 0;
      End;
      If Sel Then C := C Xor 3;
      If (C And 1) <> 0 Then W0 := W0 Or (1 Shl (31 - X));
      If (C And 2) <> 0 Then W1 := W1 Or (1 Shl (31 - X));
    End;
    SWL(D + Y * 4, W0);
    SWL(D + 64 + Y * 4, W1);
  End;
  IconImage := A;
End;

Procedure IconsInit;
Var I : LongInt;
Begin
  For I := 0 To NIcon - 1 Do
  Begin
    IconImg[I, 0] := IconImage(I, False);
    IconImg[I, 1] := IconImage(I, True);
  End;
End;

{ DiskObject neuf avec une image par defaut }
Function NewDObj(Typ, Art : LongInt) : LongInt;
Var D, Nw : LongInt;
Begin
  D := AllocVecX(DO_SIZE, MEMF_PUBLIC Or MEMF_CLEAR);
  NewDObj := D;
  If D = 0 Then Exit;
  SWW(D, $E310); SWW(D + 2, 1);
  SWW(D + 12, 32); SWW(D + 14, 17);
  SWW(D + 16, 6); SWW(D + 18, 3); SWW(D + 20, 1);
  SWL(D + 22, IconImg[Art, 0]); SWL(D + 26, IconImg[Art, 1]);
  SWL(D + 44, 1);
  SWB(D + 48, Typ);
  SWL(D + 58, NO_ICON_POS); SWL(D + 62, NO_ICON_POS);
  SWL(D + 74, 4096);
  If (Typ = WBDISK) Or (Typ = WBDRAWER) Or (Typ = WBGARBAGE) Then
  Begin
    Nw := D + 78;
    SWW(Nw, 40); SWW(Nw + 2, 30); SWW(Nw + 4, 420); SWW(Nw + 6, 130);
    SWB(Nw + 8, 255); SWB(Nw + 9, 255);
    SWL(D + 66, Nw);
  End;
  SWL(D + 140, 0);
End;

Procedure FreeDObj(D : LongInt);
Begin
  If D = 0 Then Exit;
  If SRL(D + 140) <> 0 Then FreeVecX(SRL(D + 140));
  FreeVecX(D);
End;

{ ---------------------------------------------------------- lecture d'un .info }

Function BL(B : PBytes; O, Len : LongInt) : LongInt;
Begin
  If (O < 0) Or (O + 4 > Len) Then BL := 0
  Else BL := (LongInt(B^[O]) Shl 24) Or (LongInt(B^[O + 1]) Shl 16) Or (LongInt(B^[O + 2]) Shl 8) Or B^[O + 3];
End;

Function BW(B : PBytes; O, Len : LongInt) : LongInt;
Begin
  If (O < 0) Or (O + 2 > Len) Then BW := 0
  Else BW := (LongInt(B^[O]) Shl 8) Or B^[O + 1];
End;

Var
  IxPos, IxLen, IxEnd : LongInt;
  IxBuf : PBytes;

Procedure IxCopy(N, Dst : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
    If IxPos + I < IxLen Then SWB(Dst + I, IxBuf^[IxPos + I]);
  IxPos := IxPos + N;
End;

Function IxImage : LongInt;
Var A, W, H, D, Sz : LongInt;
Begin
  A := IxEnd;
  W := BW(IxBuf, IxPos + 4, IxLen); H := BW(IxBuf, IxPos + 6, IxLen); D := BW(IxBuf, IxPos + 8, IxLen);
  If D > 8 Then D := 8;
  Sz := ((W + 15) Div 16) * 2 * H * D;
  IxCopy(20, A);
  SWL(A + 16, 0);
  If BL(IxBuf, IxPos - 10, IxLen) <> 0 Then
  Begin
    SWL(A + 10, A + 20);
    IxCopy(Sz, A + 20);
  End
  Else
  Begin
    SWL(A + 10, 0);
    Sz := 0;
  End;
  IxEnd := (A + 20 + Sz + 3) And Not 3;
  IxImage := A;
End;

Function IxStr : LongInt;
Var N, A : LongInt;
Begin
  N := BL(IxBuf, IxPos, IxLen);
  IxPos := IxPos + 4;
  If (N < 0) Or (N > 4000) Then N := 0;
  A := IxEnd;
  IxCopy(N, A);
  SWB(A + N, 0);
  IxEnd := (A + N + 1 + 3) And Not 3;
  IxStr := A;
End;

Function IconParse(B : PBytes; Len : LongInt) : LongInt;
Var D, X, N, I, Arr : LongInt; HasDd : Boolean;
Begin
  IconParse := 0;
  If (Len < 78) Or (BW(B, 0, Len) <> $E310) Then Exit;
  D := AllocVecX(DO_SIZE, MEMF_PUBLIC Or MEMF_CLEAR);
  X := AllocVecX(Len * 2 + 512, MEMF_CHIP Or MEMF_CLEAR);
  If (D = 0) Or (X = 0) Then Exit;
  IxBuf := B; IxLen := Len; IxPos := 0; IxEnd := X;
  IxCopy(78, D);
  SWL(D + 140, X);
  SWL(D + 4, 0);
  HasDd := SRL(D + 66) <> 0;
  If HasDd Then
  Begin
    IxCopy(56, D + 78);
    SWL(D + 66, D + 78);
  End;
  If SRL(D + 22) <> 0 Then SWL(D + 22, IxImage);
  If SRL(D + 26) <> 0 Then SWL(D + 26, IxImage);
  SWL(D + 30, 0); SWL(D + 38, 0);
  If SRL(D + 50) <> 0 Then SWL(D + 50, IxStr);
  If SRL(D + 54) <> 0 Then
  Begin
    N := BL(B, IxPos, Len) Div 4 - 1;
    IxPos := IxPos + 4;
    If (N < 0) Or (N > 200) Then N := 0;
    Arr := IxEnd;
    IxEnd := IxEnd + (N + 1) * 4;
    For I := 0 To N - 1 Do SWL(Arr + I * 4, IxStr);
    SWL(Arr + N * 4, 0);
    SWL(D + 54, Arr);
  End;
  If SRL(D + 70) <> 0 Then SWL(D + 70, IxStr);
  If HasDd And (SRL(D + 44) > 0) And (IxPos + 6 <= Len) Then IxCopy(6, D + 78 + 56);
  { image absente : icone par defaut }
  If SRL(D + 22) = 0 Then
  Begin
    Case SRB(D + 48) Of
      WBDISK : N := IC_DISK;
      WBDRAWER : N := IC_DRAWER;
      WBTOOL : N := IC_TOOL;
      WBGARBAGE : N := IC_TRASH;
    Else
      N := IC_PROJECT;
    End;
    SWL(D + 22, IconImg[N, 0]); SWL(D + 26, IconImg[N, 1]);
  End;
  IconParse := D;
End;

Function IconLoad(Path : String) : LongInt;
Var B : PBytes; Len : LongInt;
Begin
  IconLoad := 0;
  If Not VLoad(Path + '.info', B, Len) Then Exit;
  IconLoad := IconParse(B, Len);
  BigFree(B, Len + 16);
End;

{ ---------------------------------------------------------- ecriture d'un .info }

Var
  OxBuf : PBytes;
  OxN : LongInt;

Procedure OxB(V : LongInt);
Begin
  If OxN < 65000 Then OxBuf^[OxN] := V And 255;
  Inc(OxN);
End;

Procedure OxL(V : LongInt);
Begin
  OxB(V Shr 24); OxB(V Shr 16); OxB(V Shr 8); OxB(V);
End;

Procedure OxMem(A, N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do OxB(SRB(A + I));
End;

Procedure OxImage(Img : LongInt);
Var W, H, D : LongInt;
Begin
  OxMem(Img, 20);
  W := SRWs(Img + 4); H := SRWs(Img + 6); D := SRWs(Img + 8);
  If SRL(Img + 10) <> 0 Then OxMem(SRL(Img + 10), ((W + 15) Div 16) * 2 * H * D);
End;

Procedure OxStr(A : LongInt);
Var S : String;
Begin
  S := SGetZ(A, 255);
  OxL(Length(S) + 1);
  OxMem(A, Length(S));
  OxB(0);
End;

Function IconWrite(Path : String; D : LongInt) : Boolean;
Var I, N, T : LongInt;
Begin
  IconWrite := False;
  If (D = 0) Or (SRW(D) <> $E310) Then Exit;
  OxBuf := BigMem(65536);
  OxN := 0;
  OxMem(D, 78);
  If SRL(D + 66) <> 0 Then OxMem(SRL(D + 66), 56);
  If SRL(D + 22) <> 0 Then OxImage(SRL(D + 22));
  If SRL(D + 26) <> 0 Then OxImage(SRL(D + 26));
  If SRL(D + 50) <> 0 Then OxStr(SRL(D + 50));
  T := SRL(D + 54);
  If T <> 0 Then
  Begin
    N := 0;
    While (N < 200) And (SRL(T + N * 4) <> 0) Do Inc(N);
    OxL((N + 1) * 4);
    For I := 0 To N - 1 Do OxStr(SRL(T + I * 4));
  End;
  If SRL(D + 70) <> 0 Then OxStr(SRL(D + 70));
  If (SRL(D + 66) <> 0) And (SRL(D + 44) > 0) Then OxMem(SRL(D + 66) + 56, 6);
  IconWrite := VSave(Path + '.info', OxBuf, MinL(OxN, 65536));
  BigFree(OxBuf, 65536);
End;

{ ---------------------------------------------------------- icone d'un objet }

{ dessin par defaut d'un programme integre }
Function ToolArt(Id : LongInt) : LongInt;
Begin
  Case Id Of
    10..22 : ToolArt := IC_PREFS;
    30 : ToolArt := IC_CLOCK;
    31 : ToolArt := IC_VIEW;
    32, 34 : ToolArt := IC_NOTE;
    33 : ToolArt := IC_CALC;
    38 : ToolArt := IC_GAME;
    40 : ToolArt := IC_SHELL;
  Else
    ToolArt := IC_TOOL;
  End;
End;

Function IsHunkFile(Path : String) : Boolean;
Var V, N : LongInt;
Begin
  IsHunkFile := False;
  V := VOpen(Path, 1005);
  If V = 0 Then Exit;
  N := VRead(V, TmpBuf, 4);
  VClose(V);
  IsHunkFile := (N = 4) And (SRL(TmpBuf) = $3F3);
End;

{ icone d'un objet (le .info, sinon une icone par defaut) }
Function IconFor(Path : String; Var E : TEnt) : LongInt;
Var D, T, A : LongInt; U : String;
Begin
  D := IconLoad(Path);
  If D <> 0 Then
  Begin
    IconFor := D;
    Exit;
  End;
  U := UpStr(Path);
  If E.IsDir Then
  Begin
    If (U = 'WB:') Or (U = 'DF0:') Then Begin T := WBDISK; A := IC_DISK; End
    Else If U = 'RAM:' Then Begin T := WBDISK; A := IC_RAM; End
    Else If UpStr(E.Name) = 'TRASHCAN' Then Begin T := WBGARBAGE; A := IC_TRASH; End
    Else Begin T := WBDRAWER; A := IC_DRAWER; End;
  End
  Else If E.Kind = VK_TOOL Then Begin T := WBTOOL; A := ToolArt(E.Id); End
  Else If E.Kind = VK_CMD Then Begin T := WBTOOL; A := IC_SHELL; End
  Else If (E.Kind = VK_TEXT) Then Begin T := WBPROJECT; A := IC_NOTE; End
  Else If IsHunkFile(Path) Then
  Begin
    T := WBTOOL;
    If Pos('DEMOS', U) > 0 Then A := IC_GAME Else A := IC_TOOL;
  End
  Else Begin T := WBPROJECT; A := IC_PROJECT; End;
  IconFor := NewDObj(T, A);
End;

{ ---------------------------------------------------------- icon.library }

Function ToolTypeFind(Arr : LongInt; Name : String) : LongInt;
Var I, A, K : LongInt; S, N : String;
Begin
  ToolTypeFind := 0;
  If Arr = 0 Then Exit;
  N := UpStr(Name);
  I := 0;
  While (I < 200) And (SRL(Arr + I * 4) <> 0) Do
  Begin
    A := SRL(Arr + I * 4);
    S := SGetZ(A, 255);
    K := Pos('=', S);
    If K = 0 Then
    Begin
      If UpStr(S) = N Then
      Begin
        ToolTypeFind := A + Length(S);
        Exit;
      End;
    End
    Else If UpStr(Copy(S, 1, K - 1)) = N Then
    Begin
      ToolTypeFind := A + K;
      Exit;
    End;
    Inc(I);
  End;
End;

Function MatchValue(T, V : String) : Boolean;
Var K : LongInt; P : String;
Begin
  MatchValue := False;
  V := UpStr(V);
  T := UpStr(T);
  While T <> '' Do
  Begin
    K := Pos('|', T);
    If K = 0 Then Begin P := T; T := ''; End
    Else Begin P := Copy(T, 1, K - 1); T := Copy(T, K + 1, 255); End;
    If P = V Then
    Begin
      MatchValue := True;
      Exit;
    End;
  End;
End;

Function BumpRev(S : String) : String;
Var K, N : LongInt;
Begin
  If Copy(S, 1, 9) = 'copie de ' Then BumpRev := 'copie 2 de ' + Copy(S, 10, 255)
  Else If Copy(S, 1, 6) = 'copie ' Then
  Begin
    K := Pos(' de ', S);
    N := SVal(Copy(S, 7, K - 7), 0);
    If (K > 7) And (N > 0) Then BumpRev := 'copie ' + IStr(N + 1) + Copy(S, K, 255)
    Else BumpRev := 'copie de ' + S;
  End
  Else BumpRev := 'copie de ' + S;
End;

Procedure IconFn(K : LongInt);
Var P, S : String; E : TEnt; D : LongInt;
Begin
  Case K Of
    13, 22 : Begin                                            { GetDiskObject(New) }
           P := ResolveCur(SGetZ(R[8], 255));
           R[0] := 0;
           If P = '' Then Exit;
           D := IconLoad(P);
           If (D = 0) And (K = 22) Then
           Begin
             If Not VStat(P, E) Then
             Begin
               FillChar(E, SizeOf(E), 0);
               E.Name := BaseName(P);
             End;
             D := IconFor(P, E);
           End;
           If D = 0 Then SetIoErr(ERR_NOTFOUND);
           R[0] := D;
         End;
    14 : Begin                                                { PutDiskObject }
           P := ResolveCur(SGetZ(R[8], 255));
           If (P <> '') And IconWrite(P, R[9]) Then R[0] := 1 Else R[0] := 0;
         End;
    15 : FreeDObj(R[8]);                                      { FreeDiskObject }
    16 : R[0] := ToolTypeFind(R[8], SGetZ(R[9], 255));       { FindToolType }
    17 : If MatchValue(SGetZ(R[8], 255), SGetZ(R[9], 255)) Then R[0] := 1 Else R[0] := 0;
    18 : Begin                                                { BumpRevision }
           S := Copy(BumpRev(SGetZ(R[9], 255)), 1, 30);
           SPutZ(R[8], S);
           R[0] := R[8];
         End;
    20 : Begin                                                { GetDefDiskObject }
           Case R[0] Of
             WBDISK : D := IC_DISK;
             WBDRAWER : D := IC_DRAWER;
             WBTOOL : D := IC_TOOL;
             WBGARBAGE : D := IC_TRASH;
           Else
             D := IC_PROJECT;
           End;
           R[0] := NewDObj(R[0], D);
         End;
    21 : R[0] := 1;                                           { PutDefDiskObject }
    23 : Begin                                                { DeleteDiskObject }
           P := ResolveCur(SGetZ(R[8], 255));
           If (P <> '') And VDelete(P + '.info') Then R[0] := 1 Else R[0] := 0;
         End;
  Else
    R[0] := 0;
  End;
End;
{ ==================================================================== }
{ gadtools.library et asl.library                                       }
{ ==================================================================== }
{ Les gadgets de GadTools sont de vrais gadgets d'Intuition. Le bouton
  est un gadget booleen avec un relief (Border) et un texte ; la chaine
  et l'entier sont des gadgets STR dont le relief est dessine autour de
  la boite ; le curseur et la barre de defilement sont des gadgets PROP.
  Les autres (case a cocher, cycle, choix exclusif, liste, palette, texte,
  nombre) sont dessines et manipules par l'hote (table GtTab). Les
  programmes integres de l'hote se servent des memes fonctions (GtMake). }

Const
  GENERIC_KIND = 0; BUTTON_KIND = 1; CHECKBOX_KIND = 2; INTEGER_KIND = 3;
  LISTVIEW_KIND = 4; MX_KIND = 5; NUMBER_KIND = 6; CYCLE_KIND = 7;
  PALETTE_KIND = 8; SCROLLER_KIND = 9; SLIDER_KIND = 11; STRING_KIND = 12;
  TEXT_KIND = 13;
  PLACETEXT_LEFT = 1; PLACETEXT_RIGHT = 2; PLACETEXT_ABOVE = 4; PLACETEXT_BELOW = 8;
  PLACETEXT_IN = $10;
  GTB = LongInt($80080000);
  MaxGt = 400;

Type
  TGt = Record
    Used : Boolean;
    G, Kind, S, Wi : LongInt;
    Lab : LongInt;                { tableau de chaines (cycle, mx) }
    NLab : LongInt;
    Val, Min, Max, Vis, Total : LongInt;
    LList : LongInt;              { liste (exec List) d'un LISTVIEW }
    LTop, LSel : LongInt;
    Txt : LongInt;
    Depth : LongInt;
    Border : Boolean;
    Place : LongInt;
    Title : String[63];
    Mem : LongInt;                { bloc a liberer avec le gadget }
    Ctx : LongInt;
  End;

Var
  Gt : Array[0..MaxGt - 1] Of TGt;
  GtN : LongInt;
  GtFree : LongInt;

Function GtIndex(G : LongInt) : LongInt;
Var I : LongInt;
Begin
  GtIndex := -1;
  If G = 0 Then Exit;
  For I := 0 To GtN - 1 Do
    If Gt[I].Used And (Gt[I].G = G) Then
    Begin
      GtIndex := I;
      Exit;
    End;
End;

Function GtNew : LongInt;
Var I : LongInt;
Begin
  For I := 0 To GtN - 1 Do
    If Not Gt[I].Used Then
    Begin
      FillChar(Gt[I], SizeOf(TGt), 0);
      GtNew := I;
      Exit;
    End;
  If GtN >= MaxGt Then
  Begin
    GtNew := -1;
    Exit;
  End;
  I := GtN;
  Inc(GtN);
  FillChar(Gt[I], SizeOf(TGt), 0);
  GtNew := I;
End;

Function StrArrN(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If A <> 0 Then
    While (N < 64) And (SRL(A + N * 4) <> 0) Do Inc(N);
  StrArrN := N;
End;

Function ListN(L : LongInt) : LongInt;
Var N, A : LongInt;
Begin
  N := 0;
  If (L <> 0) And (L <> -1) Then
  Begin
    A := SRL(L);
    While (A <> 0) And (SRL(A) <> 0) And (N < 4000) Do
    Begin
      Inc(N);
      A := SRL(A);
    End;
  End;
  ListN := N;
End;

Function ListNth(L, K : LongInt) : LongInt;
Var A, N : LongInt;
Begin
  ListNth := 0;
  If (L = 0) Or (L = -1) Then Exit;
  A := SRL(L); N := 0;
  While (A <> 0) And (SRL(A) <> 0) And (N < 4000) Do
  Begin
    If N = K Then
    Begin
      ListNth := A;
      Exit;
    End;
    Inc(N);
    A := SRL(A);
  End;
End;

Function NoUnder(S : String) : String;
Var K : LongInt;
Begin
  K := Pos('_', S);
  If K > 0 Then Delete(S, K, 1);
  NoUnder := S;
End;

{ ---------------------------------------------------------- dessin }

Procedure GtLabel(Wi, I, X, Y, W, H : LongInt);
Var S, Lx, Ly : LongInt; T : String;
Begin
  T := Gt[I].Title;
  If T = '' Then Exit;
  S := Wn[Wi].S;
  Case Gt[I].Place Of
    PLACETEXT_RIGHT : Begin Lx := X + W + 8; Ly := Y + (H - 8) Div 2; End;
    PLACETEXT_ABOVE : Begin Lx := X + (W - Length(T) * 8) Div 2; Ly := Y - 10; End;
    PLACETEXT_BELOW : Begin Lx := X + (W - Length(T) * 8) Div 2; Ly := Y + H + 2; End;
    PLACETEXT_IN : Begin Lx := X + (W - Length(T) * 8) Div 2; Ly := Y + (H - 8) Div 2; End;
  Else
    Begin Lx := X - Length(T) * 8 - 8; Ly := Y + (H - 8) Div 2; End;
  End;
  WText(Wi, Lx, Ly, T, Sc[S].Pens[P_TEXT], 0, False);
End;

Procedure GtCheckMark(Wi, X, Y, Pen : LongInt);
Begin
  WFill(Wi, X + 0, Y + 3, X + 1, Y + 4, Pen);
  WFill(Wi, X + 2, Y + 4, X + 3, Y + 5, Pen);
  WFill(Wi, X + 4, Y + 3, X + 5, Y + 4, Pen);
  WFill(Wi, X + 6, Y + 1, X + 7, Y + 2, Pen);
  WFill(Wi, X + 8, Y + 0, X + 9, Y + 1, Pen);
  WFill(Wi, X + 5, Y + 2, X + 6, Y + 3, Pen);
  WFill(Wi, X + 3, Y + 5, X + 4, Y + 6, Pen);
End;

Function LvItemH : LongInt;
Begin
  LvItemH := 10;
End;

Procedure GtRender(Wi, G, Gi : LongInt);
Var X, Y, W, H, S, I, N, Tx, Ty, Pf, Pb, Pt, Ih, Lines, A, C, Cw, Bx : LongInt; T : String;
Begin
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  S := Wn[Wi].S;
  GadBox(Wi, G, X, Y, W, H);
  Gt[Gi].Wi := Wi;
  Pt := Sc[S].Pens[P_TEXT]; Pf := Sc[S].Pens[P_FILL]; Pb := Sc[S].Pens[P_BACK];
  Case Gt[Gi].Kind Of
    CHECKBOX_KIND :
      Begin
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Pb);
        WBevel(Wi, X, Y, X + W - 1, Y + H - 1, True);
        If Gt[Gi].Val <> 0 Then GtCheckMark(Wi, X + (W - 10) Div 2, Y + (H - 7) Div 2, Pt);
        GtLabel(Wi, Gi, X, Y, W, H);
      End;
    CYCLE_KIND :
      Begin
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Pb);
        WBevel(Wi, X, Y, X + W - 1, Y + H - 1, True);
        { glyphe du cycle : fleche circulaire }
        Tx := X + 6; Ty := Y + (H - 8) Div 2;
        WFill(Wi, Tx + 1, Ty, Tx + 6, Ty, Pt);
        WFill(Wi, Tx, Ty + 1, Tx, Ty + 6, Pt);
        WFill(Wi, Tx + 1, Ty + 7, Tx + 6, Ty + 7, Pt);
        WFill(Wi, Tx + 7, Ty + 1, Tx + 7, Ty + 2, Pt);
        WFill(Wi, Tx + 5, Ty + 3, Tx + 9, Ty + 3, Pt);
        WFill(Wi, Tx + 6, Ty + 4, Tx + 8, Ty + 4, Pt);
        WFill(Wi, Tx + 7, Ty + 5, Tx + 7, Ty + 5, Pt);
        WFill(Wi, X + 18, Y + 2, X + 18, Y + H - 3, Sc[S].Pens[P_SHADOW]);
        WFill(Wi, X + 19, Y + 2, X + 19, Y + H - 3, Sc[S].Pens[P_SHINE]);
        T := '';
        If (Gt[Gi].Val >= 0) And (Gt[Gi].Val < Gt[Gi].NLab) Then
          T := SGetZ(SRL(Gt[Gi].Lab + Gt[Gi].Val * 4), 80);
        N := (W - 24) Div 8;
        T := Copy(T, 1, N);
        WText(Wi, X + 20 + ((W - 22) - Length(T) * 8) Div 2, Y + (H - 8) Div 2, T, Pt, 0, False);
        GtLabel(Wi, Gi, X, Y, W, H);
      End;
    MX_KIND :
      Begin
        N := Gt[Gi].NLab;
        If Gt[Gi].Vis > 0 Then H := Gt[Gi].Vis;
        Ih := MaxL(H, 9) + 2;
        For I := 0 To N - 1 Do
        Begin
          Ty := Y + I * Ih;
          WFill(Wi, X, Ty, X + W - 1, Ty + H - 1, Pb);
          WBevel(Wi, X, Ty, X + W - 1, Ty + H - 1, I <> Gt[Gi].Val);
          If I = Gt[Gi].Val Then WFill(Wi, X + 3, Ty + 2, X + W - 4, Ty + H - 3, Pf);
          T := SGetZ(SRL(Gt[Gi].Lab + I * 4), 80);
          If Gt[Gi].Place = PLACETEXT_LEFT Then WText(Wi, X - Length(T) * 8 - 8, Ty + (H - 8) Div 2, T, Pt, 0, False)
          Else WText(Wi, X + W + 8, Ty + (H - 8) Div 2, T, Pt, 0, False);
        End;
      End;
    LISTVIEW_KIND :
      Begin
        Ih := LvItemH;
        Cw := W - 18;
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Pb);
        WBevel(Wi, X, Y, X + Cw - 1, Y + H - 1, False);
        Lines := MaxL(1, (H - 4) Div Ih);
        Gt[Gi].Vis := Lines;
        N := ListN(Gt[Gi].LList);
        Gt[Gi].Total := N;
        If Gt[Gi].LTop > N - Lines Then Gt[Gi].LTop := MaxL(0, N - Lines);
        If Gt[Gi].LTop < 0 Then Gt[Gi].LTop := 0;
        For I := 0 To Lines - 1 Do
        Begin
          A := ListNth(Gt[Gi].LList, Gt[Gi].LTop + I);
          If A = 0 Then Break;
          T := Copy(SGetZ(SRL(A + 10), 120), 1, (Cw - 8) Div 8);
          Ty := Y + 2 + I * Ih;
          If Gt[Gi].LTop + I = Gt[Gi].LSel Then
          Begin
            WFill(Wi, X + 2, Ty, X + Cw - 3, Ty + Ih - 1, Pf);
            WText(Wi, X + 4, Ty + 1, T, Sc[S].Pens[P_FILLTEXT], 0, False);
          End
          Else WText(Wi, X + 4, Ty + 1, T, Pt, 0, False);
        End;
        { fleches et barre }
        Bx := X + Cw + 2;
        WBevel(Wi, Bx, Y, X + W - 1, Y + 9, True);
        WFill(Wi, Bx + 7, Y + 2, Bx + 8, Y + 2, Pt); WFill(Wi, Bx + 5, Y + 3, Bx + 10, Y + 4, Pt);
        WFill(Wi, Bx + 3, Y + 5, Bx + 12, Y + 6, Pt);
        WBevel(Wi, Bx, Y + H - 10, X + W - 1, Y + H - 1, True);
        WFill(Wi, Bx + 3, Y + H - 8, Bx + 12, Y + H - 7, Pt); WFill(Wi, Bx + 5, Y + H - 6, Bx + 10, Y + H - 5, Pt);
        WFill(Wi, Bx + 7, Y + H - 4, Bx + 8, Y + H - 4, Pt);
        C := H - 22;
        If C > 4 Then
        Begin
          WBevel(Wi, Bx, Y + 11, X + W - 1, Y + H - 12, False);
          WGhost(Wi, Bx + 1, Y + 12, X + W - 2, Y + H - 13);
          If N > Lines Then
          Begin
            A := MaxL(4, (C - 2) * Lines Div N);
            Ty := Y + 12 + ((C - 2 - A) * Gt[Gi].LTop) Div MaxL(1, N - Lines);
          End
          Else
          Begin
            A := C - 2; Ty := Y + 12;
          End;
          WFill(Wi, Bx + 2, Ty, X + W - 3, Ty + A - 1, Pb);
          WBevel(Wi, Bx + 2, Ty, X + W - 3, Ty + A - 1, True);
        End;
        GtLabel(Wi, Gi, X, Y, W, H);
      End;
    PALETTE_KIND :
      Begin
        N := 1 Shl MaxL(1, MinL(5, Gt[Gi].Depth));
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Pb);
        WBevel(Wi, X, Y, X + W - 1, Y + H - 1, True);
        Cw := MaxL(4, (W - 4) Div N);
        For I := 0 To N - 1 Do
        Begin
          Tx := X + 2 + I * Cw;
          WFill(Wi, Tx + 1, Y + 3, Tx + Cw - 2, Y + H - 4, I);
          If I = Gt[Gi].Val Then
          Begin
            WFill(Wi, Tx, Y + 1, Tx + Cw - 1, Y + 2, Pt);
            WFill(Wi, Tx, Y + H - 3, Tx + Cw - 1, Y + H - 2, Pt);
          End;
        End;
        GtLabel(Wi, Gi, X, Y, W, H);
      End;
    TEXT_KIND, NUMBER_KIND :
      Begin
        WFill(Wi, X, Y, X + W - 1, Y + H - 1, Pb);
        If Gt[Gi].Border Then WBevel(Wi, X, Y, X + W - 1, Y + H - 1, False);
        If Gt[Gi].Kind = NUMBER_KIND Then T := IStr(Gt[Gi].Val)
        Else If Gt[Gi].Txt <> 0 Then T := SGetZ(Gt[Gi].Txt, 120)
        Else T := '';
        T := Copy(T, 1, MaxL(0, (W - 8) Div 8));
        WText(Wi, X + 4, Y + (H - 8) Div 2, T, Pt, 0, False);
        GtLabel(Wi, Gi, X, Y, W, H);
      End;
    SLIDER_KIND, SCROLLER_KIND, STRING_KIND, INTEGER_KIND :
      GtLabel(Wi, Gi, X, Y, W, H);
  End;
  If (SRW(G + 12) And GFLG_DISABLED) <> 0 Then WGhost(Wi, X, Y, X + W - 1, Y + H - 1);
End;

{ ---------------------------------------------------------- PROP <-> valeurs }

Procedure GtPropSet(I : LongInt);
Var Pi, Rg, Body, Pot : LongInt;
Begin
  Pi := SRL(Gt[I].G + 34);
  If Pi = 0 Then Exit;
  If Gt[I].Kind = SLIDER_KIND Then
  Begin
    Rg := Gt[I].Max - Gt[I].Min;
    If Rg <= 0 Then Begin Body := $FFFF; Pot := 0; End
    Else
    Begin
      Body := $FFFF Div (Rg + 1);
      Pot := ((Gt[I].Val - Gt[I].Min) * $FFFF) Div Rg;
    End;
  End
  Else
  Begin
    Rg := Gt[I].Total - Gt[I].Vis;
    If (Gt[I].Total <= 0) Or (Rg <= 0) Then Begin Body := $FFFF; Pot := 0; End
    Else
    Begin
      Body := (Gt[I].Vis * $FFFF) Div Gt[I].Total;
      Pot := (MinL(Gt[I].Val, Rg) * $FFFF) Div Rg;
    End;
  End;
  If (SRW(Pi) And 2) <> 0 Then Begin SWW(Pi + 2, Pot); SWW(Pi + 6, MaxL(1, Body)); End
  Else Begin SWW(Pi + 4, Pot); SWW(Pi + 8, MaxL(1, Body)); End;
End;

Function GtCode(G, Gi : LongInt) : LongInt;
Var Pi, Pot, Rg : LongInt;
Begin
  GtCode := 0;
  If Gi < 0 Then Exit;
  Case Gt[Gi].Kind Of
    SLIDER_KIND, SCROLLER_KIND :
      Begin
        Pi := SRL(G + 34);
        If Pi = 0 Then Exit;
        If (SRW(Pi) And 2) <> 0 Then Pot := SRW(Pi + 2) Else Pot := SRW(Pi + 4);
        If Gt[Gi].Kind = SLIDER_KIND Then
        Begin
          Rg := Gt[Gi].Max - Gt[Gi].Min;
          Gt[Gi].Val := Gt[Gi].Min + (Pot * Rg + $7FFF) Div $FFFF;
        End
        Else
        Begin
          Rg := MaxL(0, Gt[Gi].Total - Gt[Gi].Vis);
          Gt[Gi].Val := (Pot * Rg + $7FFF) Div $FFFF;
        End;
        GtCode := Gt[Gi].Val And $FFFF;
      End;
    LISTVIEW_KIND : GtCode := Gt[Gi].LSel;
  Else
    GtCode := Gt[Gi].Val;
  End;
End;

{ clic : Cls = 0 bouton enfonce, 1 relache ; renvoie la classe a envoyer }
Function GtClickX(Wi, G, Gi, Mx, My : LongInt; Var Code, Cls : LongInt) : Boolean;
Var X, Y, W, H, I, N, Ih, Cw, Up : LongInt;
Begin
  GtClickX := False;
  Up := Cls;
  Cls := 0;
  If (SRW(G + 12) And GFLG_DISABLED) <> 0 Then Exit;
  GadBox(Wi, G, X, Y, W, H);
  Case Gt[Gi].Kind Of
    CHECKBOX_KIND :
      If Up = 1 Then
      Begin
        Gt[Gi].Val := 1 - Ord(Gt[Gi].Val <> 0);
        If Gt[Gi].Val <> 0 Then SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED)
        Else SWW(G + 12, SRW(G + 12) And Not GFLG_SELECTED);
        GtRender(Wi, G, Gi);
        Code := Gt[Gi].Val; Cls := IDCMP_GADGETUP;
        GtClickX := True;
      End;
    CYCLE_KIND :
      If Up = 1 Then
      Begin
        N := MaxL(1, Gt[Gi].NLab);
        If (Qual And 3) <> 0 Then Gt[Gi].Val := (Gt[Gi].Val + N - 1) Mod N
        Else Gt[Gi].Val := (Gt[Gi].Val + 1) Mod N;
        GtRender(Wi, G, Gi);
        Code := Gt[Gi].Val; Cls := IDCMP_GADGETUP;
        GtClickX := True;
      End;
    MX_KIND :
      If Up = 0 Then
      Begin
        If Gt[Gi].Vis > 0 Then H := Gt[Gi].Vis;
        Ih := MaxL(H, 9) + 2;
        I := (My - Y) Div Ih;
        If (I >= 0) And (I < Gt[Gi].NLab) And (I <> Gt[Gi].Val) Then
        Begin
          Gt[Gi].Val := I;
          GtRender(Wi, G, Gi);
          Code := I; Cls := IDCMP_GADGETDOWN;
          GtClickX := True;
        End;
      End;
    LISTVIEW_KIND :
      If Up = 0 Then
      Begin
        Cw := W - 18;
        If Mx >= X + Cw Then
        Begin
          If My < Y + H Div 2 Then Dec(Gt[Gi].LTop) Else Inc(Gt[Gi].LTop);
          GtRender(Wi, G, Gi);
          Exit;
        End;
        I := Gt[Gi].LTop + (My - Y - 2) Div LvItemH;
        If (I >= 0) And (I < ListN(Gt[Gi].LList)) Then
        Begin
          Gt[Gi].LSel := I;
          GtRender(Wi, G, Gi);
          Code := I; Cls := IDCMP_GADGETUP;
          GtClickX := True;
        End;
      End;
    PALETTE_KIND :
      If Up = 1 Then
      Begin
        N := 1 Shl MaxL(1, MinL(5, Gt[Gi].Depth));
        Cw := MaxL(4, (W - 4) Div N);
        I := (Mx - X - 2) Div Cw;
        If (I >= 0) And (I < N) Then
        Begin
          Gt[Gi].Val := I;
          GtRender(Wi, G, Gi);
          Code := I; Cls := IDCMP_GADGETUP;
          GtClickX := True;
        End;
      End;
  End;
End;

{ ---------------------------------------------------------- creation }

{ bouton, chaine, etc. : Kind, boite, titre (Latin-1), numero }
Function GtMake(Kind, Prev, X, Y, W, H : LongInt; Title : String; Id, Place, S : LongInt) : LongInt;
Var G, I, M, Pi, Si, Buf, It, Sz : LongInt;
Begin
  GtMake := 0;
  I := GtNew;
  If I < 0 Then Exit;
  Sz := 44 + 72 + 24 + 40 + 512;
  M := AllocMemX(Sz, MEMF_PUBLIC Or MEMF_CLEAR);
  If M = 0 Then Exit;
  G := M;
  Gt[I].Used := True; Gt[I].G := G; Gt[I].Kind := Kind; Gt[I].S := S;
  Gt[I].Mem := M; Gt[I].Title := NoUnder(Title); Gt[I].LSel := -1;
  Gt[I].Place := Place;
  If Place = 0 Then
  Begin
    Case Kind Of
      BUTTON_KIND : Gt[I].Place := PLACETEXT_IN;
      MX_KIND : Gt[I].Place := PLACETEXT_RIGHT;
      LISTVIEW_KIND : Gt[I].Place := PLACETEXT_ABOVE;
    Else
      Gt[I].Place := PLACETEXT_LEFT;
    End;
  End;
  SWW(G + 4, X); SWW(G + 6, Y); SWW(G + 8, W); SWW(G + 10, H);
  SWW(G + 38, Id);
  SWW(G + 16, GTYP_BOOL);
  SWW(G + 12, GFLG_GADGHNONE);
  SWW(G + 14, GACT_RELVERIFY Or GACT_IMMEDIATE);
  Case Kind Of
    BUTTON_KIND :
      Begin
        SWW(G + 12, GFLG_GADGHCOMP);
        SWW(G + 14, GACT_RELVERIFY);
        MakeBevel(M + 44, W, H, True, Sc[S].Pens[P_SHINE], Sc[S].Pens[P_SHADOW]);
        SWL(G + 18, M + 44);
        It := M + 116;
        SWB(It, Sc[S].Pens[P_TEXT]); SWB(It + 2, JAM1);
        SWW(It + 4, (W - Length(Gt[I].Title) * 8) Div 2); SWW(It + 6, (H - 8) Div 2);
        SWL(It + 12, M + 180);
        SPutZ(M + 180, Gt[I].Title);
        SWL(G + 26, It);
        Gt[I].Title := '';
        Gt[I].Used := False;          { bouton : gadget ordinaire }
      End;
    STRING_KIND, INTEGER_KIND :
      Begin
        SWW(G + 4, X + 6); SWW(G + 6, Y + 3); SWW(G + 8, W - 12); SWW(G + 10, H - 6);
        SWW(G + 16, GTYP_STR);
        SWW(G + 12, GFLG_GADGHCOMP);
        SWW(G + 14, GACT_RELVERIFY);
        If Kind = INTEGER_KIND Then SWW(G + 14, GACT_RELVERIFY Or GACT_LONGINT);
        MakeBevel(M + 44, W, H, True, Sc[S].Pens[P_SHINE], Sc[S].Pens[P_SHADOW]);
        SWW(M + 44, -6); SWW(M + 46, -3);
        SWW(M + 44 + 16, -6); SWW(M + 44 + 18, -3);
        SWL(G + 18, M + 44);
        Si := M + 140;
        Buf := M + 180;
        SWL(Si, Buf); SWL(Si + 4, Buf + 256); SWW(Si + 10, 255);
        SWL(G + 34, Si);
      End;
    SLIDER_KIND, SCROLLER_KIND :
      Begin
        SWW(G + 16, GTYP_PROP);
        SWW(G + 12, GFLG_GADGHNONE);
        SWW(G + 14, GACT_RELVERIFY Or GACT_IMMEDIATE Or GACT_FOLLOWMOUSE);
        Pi := M + 44;
        SWW(Pi, 1 Or 2);
        SWW(Pi + 6, $FFFF); SWW(Pi + 8, $FFFF);
        SWL(G + 34, Pi);
        SWL(G + 18, M + 70);
        Gt[I].Max := 15;
      End;
    CHECKBOX_KIND, CYCLE_KIND, MX_KIND, LISTVIEW_KIND, PALETTE_KIND, TEXT_KIND, NUMBER_KIND :
      Begin
        SWW(G + 12, GFLG_GADGHNONE);
        Gt[I].Depth := 2;
      End;
  End;
  If Prev <> 0 Then SWL(Prev, G);
  GtMake := G;
End;

{ choix exclusif : la boite du gadget couvre tous les articles (Vis garde
  la hauteur d'un article) }
Procedure GtMxFix(I : LongInt);
Var G, H : LongInt;
Begin
  If Gt[I].Kind <> MX_KIND Then Exit;
  G := Gt[I].G;
  If G = 0 Then Exit;
  If Gt[I].Vis <= 0 Then Gt[I].Vis := SRW(G + 10);
  H := Gt[I].Vis;
  SWW(G + 10, MaxL(1, Gt[I].NLab) * (MaxL(H, 9) + 2) - 2);
End;

{ etiquettes d'un cycle ou d'un choix exclusif depuis l'hote : "a|b|c" }
Procedure GtSetLabels(G : LongInt; L : String);
Var I, N, K, A : LongInt; P : String;
Begin
  I := GtIndex(G);
  If I < 0 Then Exit;
  A := AllocMemX(4 * 33, MEMF_PUBLIC Or MEMF_CLEAR);
  N := 0;
  While (L <> '') And (N < 32) Do
  Begin
    K := Pos('|', L);
    If K = 0 Then Begin P := L; L := ''; End
    Else Begin P := Copy(L, 1, K - 1); L := Copy(L, K + 1, 255); End;
    SWL(A + N * 4, NewStr(P));
    Inc(N);
  End;
  Gt[I].Lab := A; Gt[I].NLab := N;
  GtMxFix(I);
End;

Procedure GtFreeAll(G : LongInt);
Var I, N : LongInt;
Begin
  N := 0;
  While (G <> 0) And (N < 500) Do
  Begin
    Inc(N);
    I := GtIndex(G);
    If I >= 0 Then Gt[I].Used := False;
    G := SRL(G);
  End;
End;

{ ---------------------------------------------------------- etiquettes (tags) }

Procedure GtApplyTags(I, Tags, Wi : LongInt);
Var T, P, D, G, N : LongInt; Changed : Boolean;
Begin
  If I < 0 Then Exit;
  G := Gt[I].G;
  P := Tags; N := 0;
  Changed := False;
  While (P <> 0) And (N < 200) Do
  Begin
    Inc(N);
    T := SRL(P);
    If T = 0 Then Break;
    If T = 1 Then Begin P := P + 8; Continue; End;
    If T = 2 Then Begin P := SRL(P + 4); Continue; End;
    D := SRL(P + 4);
    Changed := True;
    If T = LongInt($8003000E) Then
    Begin
      If D <> 0 Then SWW(G + 12, SRW(G + 12) Or GFLG_DISABLED)
      Else SWW(G + 12, SRW(G + 12) And Not GFLG_DISABLED);
    End
    Else If T = GTB + 4 Then Gt[I].Val := Ord(D <> 0)
    Else If T = GTB + 5 Then Gt[I].LTop := D
    Else If T = GTB + 6 Then Begin Gt[I].LList := D; If D = -1 Then Gt[I].LList := 0; End
    Else If (T = GTB + 9) Or (T = GTB + $E) Then Begin Gt[I].Lab := D; Gt[I].NLab := StrArrN(D); GtMxFix(I); End
    Else If (T = GTB + $A) Or (T = GTB + $F) Or (T = GTB + $11) Then Gt[I].Val := D
    Else If T = GTB + $B Then Gt[I].Txt := D
    Else If T = GTB + $D Then Gt[I].Val := D
    Else If T = GTB + $10 Then Gt[I].Depth := D
    Else If T = GTB + $15 Then Gt[I].Val := D
    Else If T = GTB + $16 Then Gt[I].Total := D
    Else If T = GTB + $17 Then Gt[I].Vis := D
    Else If T = GTB + $26 Then Gt[I].Min := D
    Else If T = GTB + $27 Then Gt[I].Max := D
    Else If T = GTB + $28 Then Gt[I].Val := D
    Else If T = GTB + $36 Then Gt[I].LSel := D
    Else If (T = GTB + $39) Or (T = GTB + $3A) Then Gt[I].Border := D <> 0
    Else If T = GTB + $2D Then Begin If (D <> 0) And (SRL(G + 34) <> 0) Then SPutZ(SRL(SRL(G + 34)), SGetZ(D, 255)); End
    Else If T = GTB + $2F Then Begin If SRL(G + 34) <> 0 Then Begin SWL(SRL(G + 34) + 28, D); SPutZ(SRL(SRL(G + 34)), IStr(D)); End; End
    Else If T = GTB + $2E Then Begin If SRL(G + 34) <> 0 Then SWW(SRL(G + 34) + 10, MinL(255, D)); End
    Else If T = GTB + $3F Then Gt[I].Val := D;     { GTLV_MakeVisible ignore }
    P := P + 8;
  End;
  If Changed And ((Gt[I].Kind = SLIDER_KIND) Or (Gt[I].Kind = SCROLLER_KIND)) Then GtPropSet(I);
  If (Gt[I].Kind = CHECKBOX_KIND) And (Gt[I].Val <> 0) Then SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED);
  If (Wi > 0) And Changed Then GadDraw(Wi, G);
End;

Function GtGetAttr(I, Tag : LongInt; Var V : LongInt) : Boolean;
Var G : LongInt;
Begin
  GtGetAttr := True;
  G := Gt[I].G;
  If Tag = LongInt($8003000E) Then V := Ord((SRW(G + 12) And GFLG_DISABLED) <> 0)
  Else If Tag = GTB + 4 Then V := Gt[I].Val
  Else If Tag = GTB + 5 Then V := Gt[I].LTop
  Else If Tag = GTB + 6 Then V := Gt[I].LList
  Else If (Tag = GTB + $A) Or (Tag = GTB + $F) Or (Tag = GTB + $11) Or (Tag = GTB + $D) Then V := Gt[I].Val
  Else If Tag = GTB + $15 Then V := Gt[I].Val
  Else If Tag = GTB + $16 Then V := Gt[I].Total
  Else If Tag = GTB + $17 Then V := Gt[I].Vis
  Else If Tag = GTB + $26 Then V := Gt[I].Min
  Else If Tag = GTB + $27 Then V := Gt[I].Max
  Else If Tag = GTB + $28 Then V := Gt[I].Val
  Else If Tag = GTB + $36 Then V := Gt[I].LSel
  Else If Tag = GTB + $2D Then Begin If SRL(G + 34) <> 0 Then V := SRL(SRL(G + 34)) Else V := 0; End
  Else If Tag = GTB + $2F Then Begin If SRL(G + 34) <> 0 Then V := SRL(SRL(G + 34) + 28) Else V := 0; End
  Else If Tag = GTB + $B Then V := Gt[I].Txt
  Else GtGetAttr := False;
End;

{ ---------------------------------------------------------- menus de GadTools }

Function MenuIText(Txt : String; Pen, Lx : LongInt) : LongInt;
Var It : LongInt;
Begin
  It := AllocMemX(20 + Length(Txt) + 1, MEMF_PUBLIC Or MEMF_CLEAR);
  SWB(It, Pen); SWB(It + 1, 1); SWB(It + 2, JAM1);
  SWW(It + 4, Lx); SWW(It + 6, 1);
  SWL(It + 12, It + 20);
  SPutZ(It + 20, Txt);
  MenuIText := It;
End;

Function CreateMenusX(Nm : LongInt) : LongInt;
Var First, CurM, CurI, LastM, LastI, LastS, Ty, A, Lb, Fl, Kc, N : LongInt; T : String;
Begin
  First := 0; CurM := 0; CurI := 0; LastM := 0; LastI := 0; LastS := 0;
  N := 0;
  While N < 400 Do
  Begin
    Ty := SRB(Nm) And $7F;
    If Ty = 0 Then Break;
    Lb := SRL(Nm + 2); Fl := SRW(Nm + 10);
    If Ty = 1 Then
    Begin
      A := AllocMemX(34, MEMF_PUBLIC Or MEMF_CLEAR);
      T := '';
      If Lb <> 0 Then T := SGetZ(Lb, 80);
      SWL(A + 14, NewStr(T));
      If (Fl And 1) = 0 Then SWW(A + 12, 1);
      SWL(A + 30, SRL(Nm + 16));
      If LastM <> 0 Then SWL(LastM, A) Else First := A;
      LastM := A; CurM := A; LastI := 0;
    End
    Else If (Ty = 2) Or (Ty = 3) Then
    Begin
      A := AllocMemX(38, MEMF_PUBLIC Or MEMF_CLEAR);
      If Lb = -1 Then
      Begin
        Kc := AllocMemX(20, MEMF_PUBLIC Or MEMF_CLEAR);
        SWW(Kc, 2); SWW(Kc + 2, 2); SWW(Kc + 4, 100); SWW(Kc + 6, 2);
        SWW(Kc + 8, 0); SWB(Kc + 14, 0); SWB(Kc + 15, 1);
        SWL(A + 18, Kc);
        SWW(A + 12, $40);
        SWW(A + 10, 6);
      End
      Else
      Begin
        T := '';
        If (Lb <> 0) And ((SRB(Nm) And $80) = 0) Then T := SGetZ(Lb, 80);
        If (Fl And 1) <> 0 Then SWL(A + 18, MenuIText(T, 1, 19)) Else SWL(A + 18, MenuIText(T, 1, 2));
        SWW(A + 12, 2 Or $40 Or (Fl And ($1 Or $8 Or $100)));
        If (Fl And $10) = 0 Then SWW(A + 12, SRW(A + 12) Or $10);
        If SRL(Nm + 6) <> 0 Then
        Begin
          SWB(A + 26, SRB(SRL(Nm + 6)));
          SWW(A + 12, SRW(A + 12) Or 4);
        End;
        SWW(A + 10, 10);
      End;
      SWL(A + 14, SRL(Nm + 12));
      SWL(A + 34, SRL(Nm + 16));
      If Ty = 2 Then
      Begin
        If CurM <> 0 Then
        Begin
          If LastI <> 0 Then SWL(LastI, A) Else SWL(CurM + 18, A);
        End;
        LastI := A; CurI := A; LastS := 0;
      End
      Else If CurI <> 0 Then
      Begin
        If LastS <> 0 Then SWL(LastS, A) Else SWL(CurI + 28, A);
        LastS := A;
      End;
    End;
    Nm := Nm + 20;
    Inc(N);
  End;
  CreateMenusX := First;
End;

Function ItemTextW(It : LongInt) : LongInt;
Var W, F : LongInt;
Begin
  W := 0;
  F := SRW(It + 12);
  If ((F And 2) <> 0) And (SRL(It + 18) <> 0) Then W := ITextLen(SRL(It + 18)) + SRWs(SRL(It + 18) + 4);
  If (F And 4) <> 0 Then W := W + 36;
  If SRL(It + 28) <> 0 Then W := W + 16;
  ItemTextW := W + 6;
End;

Procedure LayoutItems(It, Fh, Left : LongInt);
Var I, W, Y, N : LongInt;
Begin
  W := 40; I := It; N := 0;
  While (I <> 0) And (N < 100) Do
  Begin
    W := MaxL(W, ItemTextW(I));
    I := SRL(I); Inc(N);
  End;
  Y := 0; I := It; N := 0;
  While (I <> 0) And (N < 100) Do
  Begin
    SWW(I + 4, Left); SWW(I + 6, Y); SWW(I + 8, W);
    If SRL(I + 18) <> 0 Then
    Begin
      If (SRW(I + 12) And 2) <> 0 Then
      Begin
        SWW(I + 10, Fh + 2);
        SWW(SRL(I + 18) + 6, 1);
      End
      Else SWW(SRL(I + 18) + 4, W - 4);
    End;
    Y := Y + SRWs(I + 10);
    If SRL(I + 28) <> 0 Then LayoutItems(SRL(I + 28), Fh, W - 12);
    I := SRL(I); Inc(N);
  End;
End;

Procedure LayoutMenusX(M, S : LongInt);
Var X, N, Fh : LongInt;
Begin
  X := 4; N := 0;
  If S > 0 Then Fh := FontH(Sc[S].Font) Else Fh := 8;
  While (M <> 0) And (N < 32) Do
  Begin
    SWW(M + 4, X); SWW(M + 6, 0);
    SWW(M + 8, Length(SGetZ(SRL(M + 14), 80)) * 8 + 8);
    SWW(M + 10, Fh + 2);
    X := X + SRWs(M + 8) + 8;
    If SRL(M + 18) <> 0 Then LayoutItems(SRL(M + 18), Fh, 0);
    M := SRL(M); Inc(N);
  End;
End;

{ ---------------------------------------------------------- relief (DrawBevelBox) }

Procedure BevelRp(Rp, X, Y, W, H : LongInt; Recessed : Boolean; S : LongInt);
Var A, B, T : LongInt;
Begin
  If (W <= 0) Or (H <= 0) Then Exit;
  If S <= 0 Then S := WbScr;
  If S > 0 Then Begin A := Sc[S].Pens[P_SHINE]; B := Sc[S].Pens[P_SHADOW]; End
  Else Begin A := 2; B := 1; End;
  If Recessed Then Begin T := A; A := B; B := T; End;
  RpSet(Rp);
  If Not GOk Then Exit;
  GRect(X, Y, X + W - 1, Y, A); GRect(X, Y, X, Y + H - 1, A);
  GRect(X + 1, Y + H - 1, X + W - 1, Y + H - 1, B); GRect(X + W - 1, Y + 1, X + W - 1, Y + H - 1, B);
  GDone;
End;

{ ---------------------------------------------------------- gadtools.library }

Procedure GadToolsFn(K : LongInt);
Var Ng, S, G, I, T, V, N, Wi, A : LongInt; Tl : String;
Begin
  Case K Of
    5 : Begin                                                 { CreateGadgetA }
          Ng := R[9];
          R[0] := 0;
          If (R[8] = 0) Or (Ng = 0) Then Exit;
          S := 0;
          If SRL(Ng + 22) <> 0 Then S := ScrOf(SRL(SRL(Ng + 22)));
          If S = 0 Then S := WbScr;
          Tl := '';
          If SRL(Ng + 8) <> 0 Then Tl := SGetZ(SRL(Ng + 8), 80);
          V := SRL(Ng + 18) And $1F;
          G := GtMake(R[0], R[8], SRWs(Ng), SRWs(Ng + 2), SRWs(Ng + 4), SRWs(Ng + 6), Tl,
                      SRW(Ng + 16), V, S);
          If G = 0 Then Exit;
          SWL(G + 40, SRL(Ng + 26));
          I := GtIndex(G);
          If I >= 0 Then
          Begin
            GtApplyTags(I, R[10], 0);
            If R[0] = SCROLLER_KIND Then
            Begin
              If TagData(R[10], LongInt($80030025), 0) = 2 Then SWW(SRL(G + 34), 1 Or 4)
              Else If TagData(R[10], GTB + $38, 2) = 2 Then SWW(SRL(G + 34), 1 Or 4);
              If TagData(R[10], LongInt($80030025), 1) = 1 Then SWW(SRL(G + 34), 1 Or 2);
            End
            Else If R[0] = SLIDER_KIND Then
            Begin
              If TagData(R[10], LongInt($80030025), 1) = 2 Then SWW(SRL(G + 34), 1 Or 4);
            End;
            If (R[0] = SLIDER_KIND) Or (R[0] = SCROLLER_KIND) Then GtPropSet(I);
          End
          Else If TagData(R[10], LongInt($8003000E), 0) <> 0 Then SWW(G + 12, SRW(G + 12) Or GFLG_DISABLED);
          R[0] := G;
        End;
    6 : GtFreeAll(R[8]);                                     { FreeGadgets }
    7 : Begin                                                 { GT_SetGadgetAttrsA }
          I := GtIndex(R[8]);
          Wi := WinOf(R[9]);
          If I >= 0 Then GtApplyTags(I, R[11], Wi)
          Else If (R[8] <> 0) And HasTag(R[11], LongInt($8003000E)) Then
          Begin
            If TagData(R[11], LongInt($8003000E), 0) <> 0 Then SWW(R[8] + 12, SRW(R[8] + 12) Or GFLG_DISABLED)
            Else SWW(R[8] + 12, SRW(R[8] + 12) And Not GFLG_DISABLED);
            If Wi > 0 Then
            Begin
              WFill(Wi, SRWs(R[8] + 4), SRWs(R[8] + 6), SRWs(R[8] + 4) + SRWs(R[8] + 8) - 1,
                    SRWs(R[8] + 6) + SRWs(R[8] + 10) - 1, Sc[Wn[Wi].S].Pens[P_BACK]);
              GadDraw(Wi, R[8]);
            End;
          End;
        End;
    8 : R[0] := CreateMenusX(R[8]);                          { CreateMenusA }
    9 : ;                                                     { FreeMenus }
    10 : Begin LayoutItems(R[8], 8, 0); R[0] := 1; End;      { LayoutMenuItemsA }
    11 : Begin                                                { LayoutMenusA }
           S := 0;
           If R[9] <> 0 Then S := ScrOf(SRL(R[9]));
           LayoutMenusX(R[8], S);
           R[0] := 1;
         End;
    12 : R[0] := RemHeadL(R[8] + 20);                         { GT_GetIMsg }
    13 : If R[9] <> 0 Then Begin                              { GT_ReplyIMsg }
           A := SRL(R[9] + 14);
           If A = 0 Then SWB(R[9] + 8, NT_FREEMSG) Else PutMsgX(A, R[9], NT_REPLYMSG);
         End;
    14 : Begin                                                { GT_RefreshWindow }
           Wi := WinOf(R[8]);
           If Wi > 0 Then RefreshGads(Wi, SRL(R[8] + 62), -1);
         End;
    15, 16 : ;                                                { GT_Begin/EndRefresh }
    17, 18 : R[0] := R[9];                                    { GT_FilterIMsg, GT_PostFilterIMsg }
    19 : Begin                                                { CreateContext }
           G := AllocMemX(44, MEMF_PUBLIC Or MEMF_CLEAR);
           SWW(G + 12, GFLG_GADGHNONE); SWW(G + 16, GTYP_BOOL);
           SWL(R[8], G);
           R[0] := G;
         End;
    20 : Begin                                                { DrawBevelBoxA }
           BevelRp(R[8], R[0], R[1], R[2], R[3], TagData(R[9], GTB + $33, 0) <> 0, ScrOf(0));
         End;
    21 : Begin                                                { GetVisualInfoA }
           A := AllocMemX(16, MEMF_PUBLIC Or MEMF_CLEAR);
           SWL(A, R[8]);
           R[0] := A;
         End;
    22 : If R[8] <> 0 Then FreeMemX(R[8], 16);
    29 : Begin                                                { GT_GetGadgetAttrsA }
           I := GtIndex(R[8]);
           N := 0;
           T := R[11];
           If I >= 0 Then
             While (T <> 0) And (SRL(T) <> 0) And (N < 64) Do
             Begin
               If GtGetAttr(I, SRL(T), V) Then
               Begin
                 If SRL(T + 4) <> 0 Then SWL(SRL(T + 4), V);
                 Inc(N);
               End;
               T := T + 8;
             End;
           R[0] := N;
         End;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- asl.library }

Const
  ASL_FILE = 0; ASL_FONT = 1; ASL_SMODE = 2;
  ASLB = LongInt($80080000);

Var
  FrqDone, FrqOk : Boolean;
  FrqFile, FrqDrawer, FrqPat : String;
  FrqApp, FrqTag, FrqTask : LongInt;

Function FreqOpen(Title, Drawer, FileN, Pat : String; Save, DirsOnly : Boolean; App, Tag, Task : LongInt) : Boolean; Forward;

Function AslNew(Typ, Tags : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := AllocMemX(128 + 256 + 256 + 64, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(A + 124, Typ);
  If Typ = ASL_FILE Then
  Begin
    SWL(A + 4, A + 128); SWL(A + 8, A + 384); SWL(A + 52, A + 640);
    SPutZ(A + 640, '#?');
    If Tags <> 0 Then
    Begin
      If TagData(Tags, ASLB + 8, 0) <> 0 Then SPutZ(A + 128, SGetZ(TagData(Tags, ASLB + 8, 0), 250));
      If TagData(Tags, ASLB + 9, 0) <> 0 Then SPutZ(A + 384, SGetZ(TagData(Tags, ASLB + 9, 0), 250));
      If TagData(Tags, ASLB + 10, 0) <> 0 Then SPutZ(A + 640, SGetZ(TagData(Tags, ASLB + 10, 0), 60));
    End;
  End
  Else If Typ = ASL_FONT Then
  Begin
    SWL(A + 8, NewStr('topaz.font')); SWW(A + 12, 8);
  End
  Else
  Begin
    SWL(A, $29000); SWL(A + 4, 640); SWL(A + 8, 256); SWW(A + 12, 2);
  End;
  AslNew := A;
End;

Procedure AslRequestX(A, Tags : LongInt);
Var T, Typ, Res : LongInt; Title : String; Save, Dirs : Boolean;
Begin
  R[0] := 0;
  If A = 0 Then Exit;
  Typ := SRL(A + 124);
  T := CurT;
  Title := '';
  If TagData(Tags, ASLB + 1, 0) <> 0 Then Title := SGetZ(TagData(Tags, ASLB + 1, 0), 80);
  If Typ = ASL_FONT Then
  Begin
    { choix simple : topaz 8 ou Plaque 16 }
    If Title = '' Then Title := 'Choisir une police';
    ReqBlocking(WbScr, L1(Title), 'Police du syst'#138'me :', 'topaz 8|Plaque 16|Annuler', False);
    If R[0] = 1 Then Begin SWL(A + 8, NewStr('topaz.font')); SWW(A + 12, 8); R[0] := 1; End
    Else If R[0] = 2 Then Begin SWL(A + 8, NewStr('Plaque.font')); SWW(A + 12, 16); R[0] := 1; End
    Else If R[0] = 0 Then R[0] := 0;
    Exit;
  End;
  If Typ = ASL_SMODE Then
  Begin
    If Title = '' Then Title := 'Mode d''affichage';
    ReqBlocking(WbScr, L1(Title), 'Choisir le mode de l'''#130'cran :',
      'PAL 640x256|NTSC 640x200|640x480|Annuler', False);
    Res := R[0];
    Case Res Of
      1 : Begin SWL(A, $29000); SWL(A + 4, 640); SWL(A + 8, 256); End;
      2 : Begin SWL(A, $19000); SWL(A + 4, 640); SWL(A + 8, 200); End;
      3 : Begin SWL(A, $39024); SWL(A + 4, 640); SWL(A + 8, 480); End;
    End;
    If Res = 0 Then R[0] := 0 Else R[0] := 1;
    Exit;
  End;
  { requete de fichiers : bloquante }
  If (T < 0) Or (RunLevel <> 0) Or (SrS <> 0) Then Exit;
  If (Pend[T].Op = 9) Then
  Begin
    If Pend[T].Done Then
    Begin
      Pend[T].Op := 0;
      If FrqOk Then
      Begin
        SPutZ(SRL(A + 4), FrqFile);
        SPutZ(SRL(A + 8), FrqDrawer);
        R[0] := 1;
      End;
      Exit;
    End;
    If BlockRetry(TK_BLOCK, 0) Then ;
    Exit;
  End;
  If TagData(Tags, ASLB + 8, 0) <> 0 Then SPutZ(SRL(A + 4), SGetZ(TagData(Tags, ASLB + 8, 0), 250));
  If TagData(Tags, ASLB + 9, 0) <> 0 Then SPutZ(SRL(A + 8), SGetZ(TagData(Tags, ASLB + 9, 0), 250));
  Save := (TagData(Tags, ASLB + 41, 0) And $20) <> 0;
  If TagData(Tags, ASLB + 42, 0) <> 0 Then Save := True;
  Dirs := (TagData(Tags, ASLB + 41, 0) And 8) <> 0;
  If TagData(Tags, ASLB + 44, 0) <> 0 Then Dirs := True;
  If Title = '' Then Title := 'Choisir un fichier';
  If Not FreqOpen(L1(Title), SGetZ(SRL(A + 8), 250), SGetZ(SRL(A + 4), 250), SGetZ(SRL(A + 52), 60),
                  Save, Dirs, 0, 0, T) Then Exit;
  Pend[T].Op := 9; Pend[T].Done := False;
  If BlockRetry(TK_BLOCK, 0) Then ;
End;

Procedure AslFn(K : LongInt);
Begin
  Case K Of
    5 : R[0] := AslNew(ASL_FILE, 0);                          { AllocFileRequest }
    6, 9 : If R[8] <> 0 Then FreeMemX(R[8], 128 + 256 + 256 + 64);
    7 : AslRequestX(R[8], 0);                                 { RequestFile }
    8 : R[0] := AslNew(R[0], R[8]);                           { AllocAslRequest }
    10 : AslRequestX(R[8], R[9]);                             { AslRequest }
  Else
    R[0] := 0;
  End;
End;

{ fin de la requete de fichiers : reveil de la tache qui attend }
Procedure FreqFinished(Ok : Boolean; Drawer, FileN : String; Task : LongInt);
Begin
  FrqOk := Ok; FrqDrawer := Drawer; FrqFile := FileN;
  If (Task >= 0) And (Task < MaxTask) And (Pend[Task].Op = 9) Then
  Begin
    Pend[Task].Done := True;
    WakeTask(Task);
  End;
End;
{ ==================================================================== }
{ Appels de l'hote, ports de l'hote, demarrage de la machine            }
{ ==================================================================== }

Var
  WbPort : LongInt;                 { port de reponse des messages WBStartup }
  ResetWanted, InFrame : Boolean;
  BootCount : LongInt;

Procedure FrontFrame; Forward;
Procedure AppsTick; Forward;
Procedure WbFn(K : LongInt); Forward;

{ ---------------------------------------------------------- appels }

Procedure HostCall(N : LongInt);
Var L, K, T : LongInt; S : String;
Begin
  If N = HC_RET Then
  Begin
    EndLvl[RunLevel] := True;
    Exit;
  End;
  If N = HC_EXIT Then
  Begin
    { fin du code d'une tache (retour de son point d'entree) }
    If CurT >= 0 Then KillTask(CurT, R[0])
    Else
    Begin
      IdleCtx;
      SwitchNow := True;
    End;
    Exit;
  End;
  If (N >= HC_IRQ + 1) And (N <= HC_IRQ + 7) Then
  Begin
    IrqDispatch(N - HC_IRQ);
    Exit;
  End;
  If (N >= HC_EXC + 2) And (N <= HC_EXC + 47) Then
  Begin
    CrashTask(N - HC_EXC);
    Exit;
  End;
  If (N >= HC_BUILTIN) And (N < HC_BUILTIN + $100) Then
  Begin
    { commande integree lancee comme un processus }
    S := '';
    If R[8] <> 0 Then S := SGetZ(R[8], 255);
    While (S <> '') And ((S[Length(S)] = Chr(10)) Or (S[Length(S)] = Chr(13))) Do S := Copy(S, 1, Length(S) - 1);
    R[0] := BuiltinCmd(N - HC_BUILTIN, Trim(S), InputFh, OutputFh);
    Exit;
  End;
  If (N >= $FC00) And (N < $FD00) Then
  Begin
    S := '';
    If R[8] <> 0 Then S := Trim(SGetZ(R[8], 255));
    ToolRun(N - $FC00, S, '');
    R[0] := 0;
    Exit;
  End;
  L := (N Shr 8) And $3F;
  K := N And $FF;
  If (L >= 3) And (L < 32) And (K <= 4) And (L <> LB_GFX) And (L <> LB_INT) Then
  Begin
    Case K Of
      1 : Begin
            R[0] := LibBase[L];
            SWW(LibBase[L] + 32, SRW(LibBase[L] + 32) + 1);
          End;
      2 : Begin
            SWW(LibBase[L] + 32, MaxL(0, SRW(LibBase[L] + 32) - 1));
            R[0] := 0;
          End;
    Else
      R[0] := 0;
    End;
    Exit;
  End;
  Case L Of
    LB_EXEC : ExecFn(K);
    LB_DOS : DosFn(K);
    LB_GFX : If K = 2 Then R[0] := 0 Else GfxFn(K);
    LB_INT : If K = 2 Then R[0] := 0 Else IntuitionFn(K);
    LB_LAYERS : LayersFn(K);
    LB_GT : GadToolsFn(K);
    LB_ASL : AslFn(K);
    LB_ICON : IconFn(K);
    LB_WB : WbFn(K);
    LB_UTIL : UtilFn(K);
    LB_DFONT : DFontFn(K);
    LB_KEYMAP : KeymapFn(K);
    LB_FFP : FfpFn(K);
    LB_FFPT : FfptFn(K);
    LB_DBAS : DBasFn(K);
    LB_DTRANS : DTransFn(K);
    LB_SBAS : SBasFn(K);
    LB_STRANS : STransFn(K);
    LB_LOCALE : LocaleFn(K);
    LB_LOWLEVEL : LowLevelFn(K);
    32..47 : DevFn(L, K);
    48..63 : ResFn(L, K);
  Else
    R[0] := 0;
  End;
  If T = 0 Then ;
End;

{ ---------------------------------------------------------- paquets DOS }

Procedure PktReply(Msg, Pkt, Port, R1, R2 : LongInt);
Var Rp : LongInt;
Begin
  SWL(Pkt + 12, R1); SWL(Pkt + 16, R2);
  Rp := SRL(Pkt + 4);
  SWL(Pkt + 4, Port);
  If Rp <> 0 Then PutMsgX(Rp, Msg, NT_REPLYMSG);
End;

Procedure DosPacket(Port, Msg : LongInt);
Var Pkt, Ty, A1, V, N, C, Info : LongInt;
Begin
  Pkt := SRL(Msg + 10);
  If Pkt = 0 Then Exit;
  Ty := SRL(Pkt + 8); A1 := SRL(Pkt + 20);
  C := ConOfPort(Port);
  Case Ty Of
    82, 87 :                                          { ACTION_READ, ACTION_WRITE }
      Begin
        V := A1;
        If (V >= 1) And (V <= MaxVF) And (VF[V].Kind <> 0) Then
        Begin
          If Ty = 87 Then
          Begin
            If VF[V].Kind = VF_CON Then Begin ConWrite(VF[V].Con, SRL(Pkt + 24), SRL(Pkt + 28)); N := SRL(Pkt + 28); End
            Else N := VWrite(V, SRL(Pkt + 24), SRL(Pkt + 28));
          End
          Else
          Begin
            If VF[V].Kind = VF_CON Then
            Begin
              N := ConRead(VF[V].Con, SRL(Pkt + 24), SRL(Pkt + 28));
              If N = -2 Then N := 0;
            End
            Else N := VRead(V, SRL(Pkt + 24), SRL(Pkt + 28));
          End;
          PktReply(Msg, Pkt, Port, N, 0);
        End
        Else PktReply(Msg, Pkt, Port, -1, ERR_INVLOCK);
      End;
    994 :                                              { ACTION_SCREEN_MODE }
      Begin
        If C > 0 Then ConSetRaw(C, A1 <> 0);
        PktReply(Msg, Pkt, Port, DOSTRUE, 0);
      End;
    20 :                                               { ACTION_WAIT_CHAR }
      If (C > 0) And ConCharReady(C) Then PktReply(Msg, Pkt, Port, DOSTRUE, 0)
      Else PktReply(Msg, Pkt, Port, 0, 0);
    25, 26 :                                           { ACTION_DISK_INFO, ACTION_INFO }
      Begin
        If Ty = 25 Then Info := A1 Shl 2 Else Info := SRL(Pkt + 24) Shl 2;
        If C > 0 Then
        Begin
          SFill(Info, 36, 0);
          SWL(Info + 28, ConWindow(C));
        End
        Else FillInfo('WB:', Info);
        PktReply(Msg, Pkt, Port, DOSTRUE, 0);
      End;
    1027 : PktReply(Msg, Pkt, Port, Ord(C = 0) * DOSTRUE, 0);   { ACTION_IS_FILESYSTEM }
  Else
    PktReply(Msg, Pkt, Port, 0, 209);
  End;
End;

Procedure WbStartupDone(Msg : LongInt); Forward;

Procedure HostPortMsg(Id, Port, Msg : LongInt);
Begin
  If Port = IReplyPort Then
  Begin
    IntuiReplied(Msg);
    Exit;
  End;
  If (Port = WbPort) And (WbPort <> 0) Then
  Begin
    WbStartupDone(Msg);
    Exit;
  End;
  If (Port = FsPort) Or (ConOfPort(Port) > 0) Then
  Begin
    DosPacket(Port, Msg);
    Exit;
  End;
End;

{ ---------------------------------------------------------- alertes, remise a zero }

Procedure ColdResetReq;
Begin
  ResetWanted := True;
  AbortAll := True;
End;

Procedure SysAlert(Code : LongInt; S : String);
Var T, R0 : LongInt;
Begin
  Log('Alerte ' + HexL(Code) + ' ' + S);
  If WbScr = 0 Then Exit;
  If S = '' Then S := 'Alerte du syst'#232'me n'#176' ' + HexL(Code);
  R0 := R[0];
  If (Code And LongInt($80000000)) <> 0 Then
  Begin
    T := EasyOpen(WbScr, 'Alerte du syst'#232'me', S + Chr(10) + 'Erreur fatale : la machine va red'#233'marrer.', 'Red'#233'marrer', 0, -1);
    ResetWanted := True;
  End
  Else T := EasyOpen(WbScr, 'Alerte du syst'#232'me', S, 'Continuer', 0, -1);
  R[0] := R0;
  If T = 0 Then ;
End;

{ ---------------------------------------------------------- trame }

Procedure FrameHook;
Var I : LongInt;
Begin
  If InFrame Then Exit;
  InFrame := True;
  IntuiFrame;
  TimTick;
  PendTick;
  KbdPoll;
  GpPoll;
  For I := 1 To MaxCon Do If Cn[I].Used Then ConDevPoll(I);
  AppsTick;
  If DfIn And DfDirty And (NowMs - DfSaveT > 5000) Then
  Begin
    If DfSave Then ;
    DfSaveT := NowMs;
  End;
  FrontFrame;
  InFrame := False;
End;

{ ---------------------------------------------------------- demarrage }

Const
  NV_EXEC = 140; NV_DOS = 170; NV_GFX = 180; NV_INT = 140;

Var
  ChipKb, FastKb : LongInt;
  CpuWant : LongInt;
  PalWant : Boolean;

Procedure MemSetup;
Var Need : LongInt;
Begin
  If ChipKb < 512 Then ChipKb := 512;
  If ChipKb > 2048 Then ChipKb := 2048;
  If FastKb < 0 Then FastKb := 0;
  If FastKb > 8192 Then FastKb := 8192;
  If (Mem <> Nil) Then BigFree(Mem, MemTop + 16);
  ChipSize := ChipKb * 1024;
  ChipMask := ChipSize - 1;
  FastSize := FastKb * 1024;
  If FastSize > 0 Then MemTop := FastBase + FastSize Else MemTop := ChipSize;
  Need := MemTop + 16;
  Mem := BigMem(Need);
  FillChar(Mem^, Need, 0);
  FlInit(FreeChip, $1000, ChipSize);
  If FastSize > 0 Then FlInit(FreeFast, FastBase, FastBase + FastSize)
  Else FlInit(FreeFast, 0, 0);
End;

Procedure MakeLibs;
Var Root, Di, A, I : LongInt;
Begin
  { exec }
  EB := 0;
  EB := MakeHostLib(LB_EXEC, 'exec.library', NV_EXEC, 700, 40, NT_LIBRARY);
  SWL(4, EB);
  NewList(EB + 322); NewList(EB + 336); NewList(EB + 350); NewList(EB + 364);
  NewList(EB + 378); NewList(EB + 392); NewList(EB + 406); NewList(EB + 420);
  NewList(EB + 532);
  For I := 0 To 4 Do NewList(EB + 434 + I * 16);
  AddTailL(EB + 378, EB);
  SWW(EB + 34, 40);
  SWL(EB + 62, ChipSize);
  SWL(EB + 78, FastBase + FastSize);
  If CpuModel >= 2 Then SWW(EB + 296, 3) Else SWW(EB + 296, 0);
  SWW(EB + 288, 4);
  If PalWant Then SWB(EB + 530, 50) Else SWB(EB + 530, 60);
  SWB(EB + 531, 50);
  SWB(EB + 294, $FF); SWB(EB + 295, $FF);
  { dos }
  DOSBase := MakeHostLib(LB_DOS, 'dos.library', NV_DOS, 300, 40, NT_LIBRARY);
  Root := AllocMemX(64, MEMF_PUBLIC Or MEMF_CLEAR);
  Di := AllocMemX(48, MEMF_PUBLIC Or MEMF_CLEAR);
  SWL(DOSBase + 34, Root);
  SWL(Root + 24, Di Shr 2);
  { graphics, intuition, layers }
  GfxBase := MakeHostLib(LB_GFX, 'graphics.library', NV_GFX, 600, 40, NT_LIBRARY);
  If PalWant Then SWW(GfxBase + 206, 4) Else SWW(GfxBase + 206, 1);
  SWW(GfxBase + 216, 256); SWW(GfxBase + 218, 640);
  SWB(GfxBase + 236, 3);
  SWL(GfxBase + 154, Topaz8);
  IntBase := MakeHostLib(LB_INT, 'intuition.library', NV_INT, 320, 40, NT_LIBRARY);
  NewList(IntBase + 200);
  LayersBase := MakeHostLib(LB_LAYERS, 'layers.library', 40, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_GT, 'gadtools.library', 35, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_ASL, 'asl.library', 16, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_ICON, 'icon.library', 30, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_WB, 'workbench.library', 24, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_UTIL, 'utility.library', 50, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_DFONT, 'diskfont.library', 16, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_KEYMAP, 'keymap.library', 10, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_FFP, 'mathffp.library', 20, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_FFPT, 'mathtrans.library', 24, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_DBAS, 'mathieeedoubbas.library', 20, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_DTRANS, 'mathieeedoubtrans.library', 24, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_SBAS, 'mathieeesingbas.library', 20, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_STRANS, 'mathieeesingtrans.library', 24, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_LOCALE, 'locale.library', 34, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_CX, 'commodities.library', 40, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_EXPANS, 'expansion.library', 30, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_IFF, 'iffparse.library', 50, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_REXX, 'rexxsyslib.library', 30, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_DT, 'datatypes.library', 50, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_TRANSL, 'translator.library', 10, 64, 40, NT_LIBRARY);
  A := MakeHostLib(LB_LOWLEVEL, 'lowlevel.library', 30, 64, 40, NT_LIBRARY);
  { peripheriques }
  A := MakeHostLib(DV_TIMER, 'timer.device', 12, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_CON, 'console.device', 10, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_INPUT, 'input.device', 10, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_KBD, 'keyboard.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_GAME, 'gameport.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_TD, 'trackdisk.device', 10, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_AUDIO, 'audio.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_SERIAL, 'serial.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_PAR, 'parallel.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_PRT, 'printer.device', 10, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_CLIP, 'clipboard.device', 8, 64, 40, NT_DEVICE);
  A := MakeHostLib(DV_NARR, 'narrator.device', 8, 64, 40, NT_DEVICE);
  { ressources }
  A := MakeHostLib(RS_CIAA, 'ciaa.resource', 6, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_CIAB, 'ciab.resource', 6, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_POTGO, 'potgo.resource', 6, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_MISC, 'misc.resource', 6, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_DISK, 'disk.resource', 10, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_FS, 'FileSystem.resource', 2, 64, 40, NT_RESOURCE);
  A := MakeHostLib(RS_BATT, 'battclock.resource', 6, 64, 40, NT_RESOURCE);
  If A = 0 Then ;
End;

Procedure ResetHostState; Forward;
Procedure BootShells; Forward;

Procedure HeapInit; Forward;

Procedure MachineBoot;
Var A, I : LongInt; S : String;
Begin
  HeapInit;
  Inc(BootCount);
  AbortAll := False; ResetWanted := False;
  If Rom = Nil Then Rom := BigMem(RomSize + 16);
  If OpTab = Nil Then CpuInitTable;
  MemSetup;
  If CpuWant >= 2 Then CpuModel := 2 Else CpuModel := 0;
  FillChar(Tk, SizeOf(Tk), 0);
  FillChar(Pend, SizeOf(Pend), 0);
  FillChar(DoIoWait, SizeOf(DoIoWait), 0);
  CurT := -1; RunLevel := 0; Resched := False; SwitchNow := False;
  HostPortN := 0; PoolsN := 0;
  FillChar(LibBase, SizeOf(LibBase), 0);
  FillChar(IntSrvN, SizeOf(IntSrvN), 0);
  FillChar(IntHand, SizeOf(IntHand), 0);
  RomBuild;
  VectorsInit;
  { pile du superviseur }
  A := AllocMemX(8192, MEMF_PUBLIC Or MEMF_CLEAR);
  SspTop := A + 8192 - 16;
  { circuits }
  VideoInit;
  FontsInit;
  MakeLibs;
  { Copper de depart, lutins }
  CopInit := AllocMemX(64, MEMF_CHIP Or MEMF_CLEAR);
  SWL(CopInit, $01000200);
  SWL(CopInit + 12, $008A0000);
  SWL(CopInit + 16, LongInt($FFFFFFFE));
  SWL(CopInit + 32, $01000200);
  SWL(CopInit + 36, LongInt($FFFFFFFE));
  SprBlank := AllocMemX(16, MEMF_CHIP Or MEMF_CLEAR);
  For I := 0 To 7 Do Begin SprData[I] := 0; SprOwned[I] := False; End;
  PtrSpr := AllocMemX(4 + 64 * 4 + 8, MEMF_CHIP Or MEMF_CLEAR);
  PtrSetImage(False);
  SprData[0] := PtrSpr; SprOwned[0] := True;
  SprStartLine := 25;
  If PalWant Then BeamWant := 1 Else BeamWant := 0;
  If PalWant Then CustWW($1DC, $20) Else CustWW($1DC, 0);
  LoadViewX(0);
  Cop1Lc := CopInit;
  CustWW($96, $8000 Or $0200 Or $0100 Or $0080 Or $0040 Or $0020);
  CustWW($9A, $7FFF);
  CustWW($9A, $C000 Or $2000 Or $0780 Or $0040 Or $0020 Or $0008 Or $0004);
  { Intuition et peripheriques }
  IRp := AllocMemX(100, MEMF_PUBLIC Or MEMF_CLEAR);
  InitRpX(IRp);
  ITmpBm := AllocMemX(40, MEMF_PUBLIC Or MEMF_CLEAR);
  GhostPat := AllocMemX(8, MEMF_CHIP Or MEMF_CLEAR);
  SWW(GhostPat, $AAAA); SWW(GhostPat + 2, $5555);
  IReplyPort := MakeHostPort;
  WbPort := MakeHostPort;
  UnitMem := AllocMemX(64 * 32, MEMF_PUBLIC Or MEMF_CLEAR);
  InEvBuf := AllocMemX(32, MEMF_PUBLIC Or MEMF_CLEAR);
  KeyPrev := 0;
  IconsInit;
  { systeme de fichiers et dos }
  TmpBuf := AllocMemX(4096, MEMF_PUBLIC Or MEMF_CLEAR);
  FsPort := MakeHostPort;
  BootPath := 'WB:';
  ResetHostState;
  S := '';
  If DfIn Then S := DfPath;
  If DfIn Then DfEject;
  FsInit;
  If S <> '' Then
    If DfInsert(S) Then ;
  DosListBuild;
  IdleCtx;
  CpuStop := True;
  BootShells;
End;
{ ==================================================================== }
{ Programmes integres : cadre commun                                    }
{ ==================================================================== }
{ Les programmes integres (Workbench, Shell, Preferences, utilitaires)
  sont des automates de l'hote : une entree Ap[] par instance, une ou
  deux fenetres d'Intuition sur l'ecran du Workbench, des gadgets faits
  par GtMake, des menus faits par CreateMenusX. Leurs evenements arrivent
  par AppEvent ; AppsTick est appele a chaque trame. Les textes de
  l'Amiga sont en Latin-1 (#233 e aigu...). }

Const
  MaxApp = 40;
  AK_WB = 1; AK_SHELL = 2; AK_FREQ = 3; AK_ASK = 4; AK_INFO = 5;
  AK_PREFS = 10;                  { 10..22 : un panneau par Id }
  AK_CLOCK = 30; AK_VIEW = 31; AK_NOTE = 32; AK_CALC = 33; AK_MORE = 34;
  AK_ICONED = 35; AK_MEM = 36; AK_KEYS = 37; AK_JOY = 38;
  AK_FORMAT = 41; AK_DCOPY = 42; AK_PIC = 50;
  REQ_DONE2 = LongInt($7FFF0001);
  FRQ_DONE = LongInt($7FFF0003);
  ASK_DONE = LongInt($7FFF0004);
  WIN_STD = WFLG_DRAGBAR Or WFLG_DEPTHGADGET Or WFLG_CLOSEGADGET Or WFLG_ACTIVATE;

Type
  TApp = Record
    Used : Boolean;
    Kind, Wi, W2, C : LongInt;
    St, Sel, Top, N, Tag, Owner : LongInt;
    V : Array[0..39] Of LongInt;
    G : Array[0..39] Of LongInt;
    GFirst, GLast : LongInt;
    Menu : LongInt;
    Path, FileN : String[160];
    S1, S2 : String;
    Txt : PBytes;
    TxtLen, TxtCap : LongInt;
    Dirty : Boolean;
    LastClk, LastSel : LongInt;
  End;

Var
  Ap : Array[1..MaxApp] Of TApp;
  DblMs : LongInt;                       { delai du double clic (Prefs/Input) }

Procedure AppFreeTxt(A : LongInt);
Begin
  If Ap[A].Txt <> Nil Then BigFree(Ap[A].Txt, Ap[A].TxtCap + 16);
  Ap[A].Txt := Nil; Ap[A].TxtLen := 0; Ap[A].TxtCap := 0;
End;

Function AppNew(Kind : LongInt) : LongInt;
Var I : LongInt;
Begin
  AppNew := 0;
  For I := 1 To MaxApp Do
    If Not Ap[I].Used Then
    Begin
      FillChar(Ap[I], SizeOf(TApp), 0);
      Ap[I].Used := True;
      Ap[I].Kind := Kind;
      Ap[I].Sel := -1;
      Ap[I].Owner := -1;
      AppNew := I;
      Exit;
    End;
End;

Function AppFind(Kind : LongInt) : LongInt;
Var I : LongInt;
Begin
  AppFind := 0;
  For I := 1 To MaxApp Do
    If Ap[I].Used And (Ap[I].Kind = Kind) Then
    Begin
      AppFind := I;
      Exit;
    End;
End;

Procedure AppCloseWin(Var Wi : LongInt);
Var T : LongInt;
Begin
  If (Wi > 0) And Wn[Wi].Used Then
  Begin
    T := SRL(Wn[Wi].A + 32);
    CloseWinX(Wi);
    If T <> 0 Then FreeVecX(T);
  End;
  Wi := 0;
End;

Procedure AppFree(A : LongInt);
Begin
  If (A < 1) Or (A > MaxApp) Or Not Ap[A].Used Then Exit;
  AppCloseWin(Ap[A].W2);
  AppCloseWin(Ap[A].Wi);
  If Ap[A].GFirst <> 0 Then GtFreeAll(Ap[A].GFirst);
  AppFreeTxt(A);
  Ap[A].Used := False;
End;

{ fenetre d'un programme ; Fl : drapeaux en plus de WIN_STD }
Function AppWin(A, X, Y, W, H : LongInt; Title : String; Fl : LongInt) : LongInt;
Var Nw : TNewWin; S, Wi : LongInt;
Begin
  AppWin := 0;
  S := WbScr;
  If S = 0 Then
  Begin
    WbOpenReq;
    S := WbScr;
  End;
  If S = 0 Then Exit;
  NwDefaults(Nw);
  If X < 0 Then X := (Sc[S].W - W) Div 2;
  If Y < 0 Then Y := Sc[S].BarH + 1 + (Sc[S].H - Sc[S].BarH - 1 - H) Div 2;
  If Y < Sc[S].BarH + 1 Then Y := Sc[S].BarH + 1;
  If W > Sc[S].W Then W := Sc[S].W;
  If Y + H > Sc[S].H Then H := Sc[S].H - Y;
  Nw.L := X; Nw.T := Y; Nw.W := W; Nw.H := H;
  Nw.Flags := WIN_STD Or Fl;
  Nw.Title := NewStr(Title);
  Nw.Scr := Sc[S].A;
  Nw.App := A;
  Nw.MinW := 120; Nw.MinH := 50; Nw.MaxW := -1; Nw.MaxH := -1;
  Wi := OpenWinX(Nw);
  If Wi > 0 Then SWL(Wn[Wi].A + 32, Nw.Title);
  AppWin := Wi;
End;

Function WIx(Wi : LongInt) : LongInt; Begin WIx := Wn[Wi].Bl; End;
Function WIy(Wi : LongInt) : LongInt; Begin WIy := Wn[Wi].Bt; End;
Function WIw(Wi : LongInt) : LongInt; Begin WIw := Wn[Wi].W - Wn[Wi].Bl - Wn[Wi].Br; End;
Function WIh(Wi : LongInt) : LongInt; Begin WIh := Wn[Wi].H - Wn[Wi].Bt - Wn[Wi].Bb; End;

Function WPen(Wi, P : LongInt) : LongInt;
Begin
  WPen := Sc[Wn[Wi].S].Pens[P];
End;

Procedure WClear(Wi : LongInt);
Begin
  WFill(Wi, WIx(Wi), WIy(Wi), WIx(Wi) + WIw(Wi) - 1, WIy(Wi) + WIh(Wi) - 1, WPen(Wi, P_BACK));
End;

{ gadgets : coordonnees dans la fenetre, a partir du coin interieur }
Function AGad(A, Wi, Kind, X, Y, W, H : LongInt; Title : String; Id : LongInt) : LongInt;
Var G, P : LongInt;
Begin
  If Ap[A].GLast <> 0 Then P := Ap[A].GLast Else P := 0;
  G := GtMake(Kind, P, WIx(Wi) + X, WIy(Wi) + Y, W, H, Title, Id, 0, Wn[Wi].S);
  If G <> 0 Then
  Begin
    If Ap[A].GFirst = 0 Then Ap[A].GFirst := G;
    Ap[A].GLast := G;
    If (Id >= 0) And (Id < 40) Then Ap[A].G[Id] := G;
  End;
  AGad := G;
End;

Function ABtn(A, Wi, X, Y, W : LongInt; Title : String; Id : LongInt) : LongInt;
Begin
  ABtn := AGad(A, Wi, BUTTON_KIND, X, Y, W, 14, Title, Id);
End;

Function AStrG(A, Wi, X, Y, W : LongInt; Title, Init : String; Id : LongInt) : LongInt;
Var G : LongInt;
Begin
  G := AGad(A, Wi, STRING_KIND, X, Y, W, 14, Title, Id);
  If (G <> 0) And (SRL(G + 34) <> 0) Then SPutZ(SRL(SRL(G + 34)), Init);
  AStrG := G;
End;

Function ACycle(A, Wi, X, Y, W : LongInt; Title, Labs : String; Val, Id : LongInt) : LongInt;
Var G, I : LongInt;
Begin
  G := AGad(A, Wi, CYCLE_KIND, X, Y, W, 14, Title, Id);
  GtSetLabels(G, Labs);
  I := GtIndex(G);
  If I >= 0 Then Gt[I].Val := Val;
  ACycle := G;
End;

Function ACheck(A, Wi, X, Y : LongInt; Title : String; Val, Id : LongInt) : LongInt;
Var G, I : LongInt;
Begin
  G := AGad(A, Wi, CHECKBOX_KIND, X, Y, 26, 11, Title, Id);
  I := GtIndex(G);
  If I >= 0 Then Gt[I].Val := Ord(Val <> 0);
  If Val <> 0 Then SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED);
  ACheck := G;
End;

Function ASlider(A, Wi, X, Y, W : LongInt; Title : String; Min, Max, Val, Id : LongInt) : LongInt;
Var G, I : LongInt;
Begin
  G := AGad(A, Wi, SLIDER_KIND, X, Y, W, 11, Title, Id);
  I := GtIndex(G);
  If I >= 0 Then
  Begin
    Gt[I].Min := Min; Gt[I].Max := Max; Gt[I].Val := Val;
    GtPropSet(I);
  End;
  ASlider := G;
End;

Function AMx(A, Wi, X, Y : LongInt; Labs : String; Val, Id : LongInt) : LongInt;
Var G, I : LongInt;
Begin
  G := AGad(A, Wi, MX_KIND, X, Y, 17, 9, '', Id);
  GtSetLabels(G, Labs);
  I := GtIndex(G);
  If I >= 0 Then Gt[I].Val := Val;
  AMx := G;
End;

Procedure AGadsDone(A, Wi : LongInt);
Begin
  If Ap[A].GFirst = 0 Then Exit;
  AddGList(Wi, Ap[A].GFirst, -1, -1);
  RefreshGads(Wi, Ap[A].GFirst, -1);
End;

Function GVal(G : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := GtIndex(G);
  If I >= 0 Then GVal := Gt[I].Val Else GVal := 0;
End;

Procedure GSetVal(Wi, G, V : LongInt);
Var I : LongInt;
Begin
  I := GtIndex(G);
  If I < 0 Then Exit;
  Gt[I].Val := V;
  If (Gt[I].Kind = SLIDER_KIND) Or (Gt[I].Kind = SCROLLER_KIND) Then GtPropSet(I);
  If (Gt[I].Kind = CHECKBOX_KIND) Then
  Begin
    If V <> 0 Then SWW(G + 12, SRW(G + 12) Or GFLG_SELECTED) Else SWW(G + 12, SRW(G + 12) And Not GFLG_SELECTED);
  End;
  If Wi > 0 Then GadDraw(Wi, G);
End;

Function GStr(G : LongInt) : String;
Begin
  If (G <> 0) And (SRL(G + 34) <> 0) Then GStr := SGetZ(SRL(SRL(G + 34)), 255) Else GStr := '';
End;

Procedure GSetStr(Wi, G : LongInt; S : String);
Begin
  If (G = 0) Or (SRL(G + 34) = 0) Then Exit;
  SPutZ(SRL(SRL(G + 34)), Copy(S, 1, 250));
  SWW(SRL(G + 34) + 8, Length(S)); SWW(SRL(G + 34) + 12, 0);
  If Wi > 0 Then GadDraw(Wi, G);
End;

{ ---------------------------------------------------------- menus }

{ "Titre|Article,K|-|!Coche|!*Coche active|>Sous-article;Titre2|..." :
  MenuBegin, puis MenuPart (une ou plusieurs chaines), puis MenuDone }
Var
  NmBuf, NmP, NmN : LongInt;

Procedure MenuBegin;
Begin
  NmBuf := AllocMemX(20 * 160, MEMF_PUBLIC Or MEMF_CLEAR);
  NmP := NmBuf; NmN := 0;
End;

Procedure MenuPart(Spec : String);
Var K, Ty : LongInt; Part, It, Key : String; Fl : LongInt; First : Boolean;
Begin
  While (Spec <> '') And (NmN < 150) Do
  Begin
    K := Pos(';', Spec);
    If K = 0 Then Begin Part := Spec; Spec := ''; End
    Else Begin Part := Copy(Spec, 1, K - 1); Spec := Copy(Spec, K + 1, 255); End;
    First := True;
    While (Part <> '') And (NmN < 150) Do
    Begin
      K := Pos('|', Part);
      If K = 0 Then Begin It := Part; Part := ''; End
      Else Begin It := Copy(Part, 1, K - 1); Part := Copy(Part, K + 1, 255); End;
      Fl := 0; Key := '';
      If First Then
      Begin
        Ty := 1;
        First := False;
      End
      Else
      Begin
        Ty := 2;
        If (It <> '') And (It[1] = '>') Then Begin Ty := 3; It := Copy(It, 2, 255); End;
        If (It <> '') And (It[1] = '!') Then
        Begin
          Fl := Fl Or 1 Or 8;
          It := Copy(It, 2, 255);
          If (It <> '') And (It[1] = '*') Then Begin Fl := Fl Or $100; It := Copy(It, 2, 255); End;
        End;
        If (It <> '') And (It[1] = '~') Then Begin Fl := Fl Or $10; It := Copy(It, 2, 255); End;
        K := Pos(',', It);
        If (K > 0) And (K = Length(It) - 1) Then
        Begin
          Key := Copy(It, K + 1, 1);
          It := Copy(It, 1, K - 1);
        End;
      End;
      SWB(NmP, Ty);
      If It = '-' Then SWL(NmP + 2, -1) Else SWL(NmP + 2, NewStr(It));
      If Key <> '' Then SWL(NmP + 6, NewStr(Key));
      SWW(NmP + 10, Fl);
      SWL(NmP + 16, NmN);
      NmP := NmP + 20; Inc(NmN);
    End;
  End;
End;

Function MenuDone(S : LongInt) : LongInt;
Var K : LongInt;
Begin
  SWB(NmP, 0);
  K := CreateMenusX(NmBuf);
  LayoutMenusX(K, S);
  FreeMemX(NmBuf, 20 * 160);
  MenuDone := K;
End;

Function MenuFrom(Spec : String; S : LongInt) : LongInt;
Begin
  MenuBegin;
  MenuPart(Spec);
  MenuFrom := MenuDone(S);
End;

Procedure AppMenu(A, Wi : LongInt; Spec : String);
Begin
  Ap[A].Menu := MenuFrom(Spec, Wn[Wi].S);
  SWL(Wn[Wi].A + 28, Ap[A].Menu);
End;

{ numero (menu, article, sous-article) d'un code MENUPICK }
Procedure MenuNum(Code : LongInt; Var M, I, S : LongInt);
Begin
  M := Code And $1F; I := (Code Shr 5) And $3F; S := (Code Shr 11) And $1F;
End;

{ article coche ? }
Function MenuChecked(A, Code : LongInt) : Boolean;
Var It : LongInt;
Begin
  It := ItemAddr(Ap[A].Menu, Code);
  MenuChecked := (It <> 0) And ((SRW(It + 12) And $100) <> 0);
End;

Procedure MenuCheck(A, Code : LongInt; On : Boolean);
Var It : LongInt;
Begin
  It := ItemAddr(Ap[A].Menu, Code);
  If It = 0 Then Exit;
  If On Then SWW(It + 12, SRW(It + 12) Or $100) Else SWW(It + 12, SRW(It + 12) And Not $100);
End;

Function MCode(M, I, S : LongInt) : LongInt;
Begin
  MCode := M Or (I Shl 5) Or (S Shl 11);
End;

{ ---------------------------------------------------------- requetes simples }

Function Notice(Title, Body : String) : LongInt;
Begin
  Notice := EasyOpen(WbScr, Title, Body, 'Compris', 0, -1);
End;

{ requete d'une chaine : AK_ASK ; resultat ASK_DONE a l'application App }
Function AskString(Title, Prompt, Init : String; App, Tag : LongInt) : LongInt;
Var A, Wi, W : LongInt;
Begin
  AskString := 0;
  A := AppNew(AK_ASK);
  If A = 0 Then Exit;
  W := MaxL(300, Length(Prompt) * 8 + 40);
  Wi := AppWin(A, -1, -1, W, 80, Title, 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi; Ap[A].Owner := App; Ap[A].Tag := Tag;
  WText(Wi, WIx(Wi) + 12, WIy(Wi) + 6, Prompt, WPen(Wi, P_TEXT), 0, False);
  AStrG(A, Wi, 12, 20, W - 32, '', Init, 1);
  ABtn(A, Wi, 12, WIh(Wi) - 20, 80, 'OK', 2);
  ABtn(A, Wi, WIw(Wi) - 92, WIh(Wi) - 20, 80, 'Annuler', 3);
  AGadsDone(A, Wi);
  StrActivate(Wi, Ap[A].G[1], 9999);
  AskString := A;
End;

Procedure AskEvent(A, Cls, Code, IAdr : LongInt);
Var Ok, Fin : Boolean; S : String; O : LongInt;
Begin
  Ok := False; Fin := False;
  If Cls = IDCMP_GADGETUP Then
  Begin
    Case SRW(IAdr + 38) Of
      1, 2 : Begin Ok := True; Fin := True; End;
      3 : Fin := True;
    End;
  End
  Else If Cls = IDCMP_CLOSEWINDOW Then Fin := True
  Else If (Cls = IDCMP_RAWKEY) And (Code = $45) Then Fin := True;
  If Not Fin Then Exit;
  S := GStr(Ap[A].G[1]);
  O := Ap[A].Owner;
  Ap[A].S1 := S;
  If Ok Then HEvPush(O, 0, ASK_DONE, 1, 0, A, Ap[A].Tag, 0)
  Else HEvPush(O, 0, ASK_DONE, 0, 0, A, Ap[A].Tag, 0);
  AppCloseWin(Ap[A].Wi);
  { l'entree reste lisible (S1) jusqu'au traitement de ASK_DONE }
  Ap[A].Kind := 0;
  Ap[A].St := 1;
End;

Function AskResult(A : LongInt) : String;
Begin
  AskResult := '';
  If (A >= 1) And (A <= MaxApp) Then
  Begin
    AskResult := Ap[A].S1;
    If Ap[A].Kind = 0 Then AppFree(A);
  End;
End;

{ ---------------------------------------------------------- requete de fichiers }

Const
  FR_LIST = 30;

Procedure FreqList(A : LongInt);
Var I, J, N : LongInt; P : String; E : TEnt; Ok : Boolean;
Begin
  Ap[A].N := 0;
  AppFreeTxt(A);
  Ap[A].TxtCap := 64 * 200;
  Ap[A].Txt := BigMem(Ap[A].TxtCap + 16);
  P := Ap[A].Path;
  If Ap[A].V[5] <> 0 Then
  Begin
    { liste des volumes et des assignations }
    For I := 0 To 2 + AsgN Do
    Begin
      Case I Of
        0 : P := 'Workbench:';
        1 : P := 'Ram Disk:';
        2 : If DfIn Then P := DfName + ':' Else P := '';
      Else
        P := AsgName[I - 3] + ':';
      End;
      If (P <> '') And (Ap[A].N < 200) Then
      Begin
        Move(P[0], Ap[A].Txt^[Ap[A].N * 64], MinL(64, Length(P) + 1));
        Ap[A].Txt^[Ap[A].N * 64] := MinL(63, Length(P));
        Inc(Ap[A].N);
      End;
    End;
    Exit;
  End;
  P := Resolve(Ap[A].Path, 'WB:');
  If (P = '') Or Not VList(P) Then Exit;
  { tiroirs d'abord, puis fichiers ; pas de .info }
  For J := 0 To 1 Do
    For I := 0 To EntN - 1 Do
    Begin
      E := Ent^[I];
      Ok := (J = 0) = E.IsDir;
      If Ok And (LowStr(Copy(E.Name, Length(E.Name) - 4, 5)) = '.info') Then Ok := False;
      If Ok And (J = 1) And (Ap[A].S2 <> '') And Not WildMatch(Ap[A].S2, E.Name) Then Ok := False;
      If Ok And (J = 1) And (Ap[A].V[6] <> 0) Then Ok := False;
      If Ok And (Ap[A].N < 200) Then
      Begin
        If E.IsDir Then P := E.Name + ' (tir)' Else P := E.Name;
        P := Copy(P, 1, 63);
        Move(P[0], Ap[A].Txt^[Ap[A].N * 64], Length(P) + 1);
        Inc(Ap[A].N);
      End;
    End;
End;

Function FreqItem(A, K : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (K >= 0) And (K < Ap[A].N) Then Move(Ap[A].Txt^[K * 64], S[0], Ap[A].Txt^[K * 64] + 1);
  FreqItem := S;
End;

Procedure FreqDraw(A : LongInt);
Var Wi, X, Y, W, H, I, Lines, K : LongInt; S : String;
Begin
  Wi := Ap[A].Wi;
  If Wi = 0 Then Exit;
  X := WIx(Wi) + 8; Y := WIy(Wi) + 6; W := WIw(Wi) - 16 - 18; H := WIh(Wi) - 70;
  Lines := (H - 4) Div 9;
  Ap[A].V[1] := Lines;
  WFill(Wi, X, Y, X + W - 1, Y + H - 1, WPen(Wi, P_BACK));
  WBevel(Wi, X, Y, X + W - 1, Y + H - 1, False);
  If Ap[A].Top > Ap[A].N - Lines Then Ap[A].Top := MaxL(0, Ap[A].N - Lines);
  If Ap[A].Top < 0 Then Ap[A].Top := 0;
  For I := 0 To Lines - 1 Do
  Begin
    K := Ap[A].Top + I;
    If K >= Ap[A].N Then Break;
    S := Copy(FreqItem(A, K), 1, (W - 8) Div 8);
    If K = Ap[A].Sel Then
    Begin
      WFill(Wi, X + 2, Y + 2 + I * 9, X + W - 3, Y + 2 + I * 9 + 8, WPen(Wi, P_FILL));
      WText(Wi, X + 4, Y + 2 + I * 9, S, WPen(Wi, P_FILLTEXT), 0, False);
    End
    Else If Pos(' (tir)', S) > 0 Then WText(Wi, X + 4, Y + 2 + I * 9, S, WPen(Wi, P_SHINE), 0, False)
    Else WText(Wi, X + 4, Y + 2 + I * 9, S, WPen(Wi, P_TEXT), 0, False);
  End;
  { defilement }
  X := X + W + 2;
  WFill(Wi, X, Y, X + 15, Y + H - 1, WPen(Wi, P_BACK));
  WBevel(Wi, X, Y, X + 15, Y + H Div 2 - 1, True);
  WBevel(Wi, X, Y + H Div 2, X + 15, Y + H - 1, True);
  WText(Wi, X + 4, Y + H Div 4 - 4, '^', WPen(Wi, P_TEXT), 0, False);
  WText(Wi, X + 4, Y + (3 * H) Div 4 - 4, 'v', WPen(Wi, P_TEXT), 0, False);
End;

Function FreqOpen(Title, Drawer, FileN, Pat : String; Save, DirsOnly : Boolean; App, Tag, Task : LongInt) : Boolean;
Var A, Wi, W, H : LongInt;
Begin
  FreqOpen := False;
  A := AppNew(AK_FREQ);
  If A = 0 Then Exit;
  W := 320; H := 190;
  If (WbScr > 0) And (Sc[WbScr].H < 230) Then H := Sc[WbScr].H - Sc[WbScr].BarH - 4;
  Wi := AppWin(A, -1, -1, W, H, Title, 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi; Ap[A].Owner := App; Ap[A].Tag := Tag; Ap[A].V[0] := Task;
  If Drawer = '' Then Drawer := 'Workbench:';
  Ap[A].Path := Drawer; Ap[A].FileN := FileN;
  If (Pat = '#?') Or (Pat = '*') Then Pat := '';
  Ap[A].S2 := Pat;
  Ap[A].V[6] := Ord(DirsOnly);
  Ap[A].V[7] := Ord(Save);
  AStrG(A, Wi, 70, WIh(Wi) - 60, WIw(Wi) - 78, 'Tiroir', Drawer, 1);
  AStrG(A, Wi, 70, WIh(Wi) - 42, WIw(Wi) - 78, 'Fichier', FileN, 2);
  If Save Then ABtn(A, Wi, 8, WIh(Wi) - 20, 70, 'Enregistrer', 3)
  Else ABtn(A, Wi, 8, WIh(Wi) - 20, 70, 'Ouvrir', 3);
  ABtn(A, Wi, 84, WIh(Wi) - 20, 70, 'Volumes', 4);
  ABtn(A, Wi, 160, WIh(Wi) - 20, 70, 'Parent', 5);
  ABtn(A, Wi, WIw(Wi) - 78, WIh(Wi) - 20, 70, 'Annuler', 6);
  AGadsDone(A, Wi);
  FreqList(A);
  FreqDraw(A);
  FreqOpen := True;
End;

Function FreqJoin(D, F : String) : String;
Begin
  If D = '' Then FreqJoin := F
  Else If (D[Length(D)] = ':') Or (D[Length(D)] = '/') Then FreqJoin := D + F
  Else FreqJoin := D + '/' + F;
End;

Procedure FreqEnd(A : LongInt; Ok : Boolean);
Var D, F : String; O, T : LongInt;
Begin
  D := GStr(Ap[A].G[1]); F := GStr(Ap[A].G[2]);
  O := Ap[A].Owner; T := Ap[A].V[0];
  Ap[A].S1 := FreqJoin(D, F);
  If O > 0 Then
  Begin
    HEvPush(O, 0, FRQ_DONE, Ord(Ok), 0, A, Ap[A].Tag, 0);
    AppCloseWin(Ap[A].Wi);
    Ap[A].Kind := 0;
  End
  Else
  Begin
    FreqFinished(Ok, D, F, T);
    AppFree(A);
  End;
End;

Function FreqResult(A : LongInt) : String;
Begin
  FreqResult := AskResult(A);
End;

Procedure FreqEvent(A, Cls, Code, IAdr, Mx, My : LongInt);
Var Wi, X, Y, W, H, K : LongInt; S, P : String;
Begin
  Wi := Ap[A].Wi;
  Case Cls Of
    IDCMP_CLOSEWINDOW : FreqEnd(A, False);
    IDCMP_RAWKEY :
      Case Code Of
        $45 : FreqEnd(A, False);
        $4C : Begin Dec(Ap[A].Top); FreqDraw(A); End;
        $4D : Begin Inc(Ap[A].Top); FreqDraw(A); End;
      End;
    IDCMP_GADGETUP :
      Case SRW(IAdr + 38) Of
        1 : Begin
              Ap[A].Path := GStr(Ap[A].G[1]); Ap[A].V[5] := 0; Ap[A].Sel := -1; Ap[A].Top := 0;
              FreqList(A); FreqDraw(A);
            End;
        2, 3 : If GStr(Ap[A].G[2]) <> '' Then FreqEnd(A, True)
               Else If Ap[A].V[6] <> 0 Then FreqEnd(A, True);
        4 : Begin Ap[A].V[5] := 1; Ap[A].Sel := -1; Ap[A].Top := 0; FreqList(A); FreqDraw(A); End;
        5 : Begin
              P := Resolve(Ap[A].Path, 'WB:');
              S := AmigaPath(ParentPath(P));
              Ap[A].Path := S; Ap[A].V[5] := 0; Ap[A].Sel := -1; Ap[A].Top := 0;
              GSetStr(Wi, Ap[A].G[1], S);
              FreqList(A); FreqDraw(A);
            End;
        6 : FreqEnd(A, False);
      End;
    IDCMP_MOUSEBUTTONS :
      If Code = $68 Then
      Begin
        X := WIx(Wi) + 8; Y := WIy(Wi) + 6; W := WIw(Wi) - 16 - 18; H := WIh(Wi) - 70;
        If (Mx >= X + W + 2) And (Mx < X + W + 18) And (My >= Y) And (My < Y + H) Then
        Begin
          If My < Y + H Div 2 Then Ap[A].Top := Ap[A].Top - MaxL(1, Ap[A].V[1] - 1)
          Else Ap[A].Top := Ap[A].Top + MaxL(1, Ap[A].V[1] - 1);
          FreqDraw(A);
          Exit;
        End;
        If (Mx < X) Or (Mx >= X + W) Or (My < Y + 2) Or (My >= Y + H - 2) Then Exit;
        K := Ap[A].Top + (My - Y - 2) Div 9;
        If K >= Ap[A].N Then Exit;
        S := FreqItem(A, K);
        If (K = Ap[A].Sel) And (NowMs - Ap[A].LastClk < DblMs) Then
        Begin
          { double clic : entrer dans le tiroir ou choisir le fichier }
          If Ap[A].V[5] <> 0 Then
          Begin
            Ap[A].Path := S; Ap[A].V[5] := 0;
          End
          Else If Pos(' (tir)', S) > 0 Then
            Ap[A].Path := FreqJoin(Ap[A].Path, Copy(S, 1, Pos(' (tir)', S) - 1))
          Else
          Begin
            FreqEnd(A, True);
            Exit;
          End;
          GSetStr(Wi, Ap[A].G[1], Ap[A].Path);
          Ap[A].Sel := -1; Ap[A].Top := 0;
          FreqList(A); FreqDraw(A);
          Exit;
        End;
        Ap[A].Sel := K; Ap[A].LastClk := NowMs;
        If (Ap[A].V[5] = 0) And (Pos(' (tir)', S) = 0) Then GSetStr(Wi, Ap[A].G[2], S);
        FreqDraw(A);
      End;
  End;
End;
{ ==================================================================== }
{ Workbench                                                             }
{ ==================================================================== }
{ L'ecran du Workbench, la fenetre de fond (icones des volumes) et les
  fenetres des tiroirs. Une icone : son DiskObject (le .info, ou une
  icone par defaut), sa place dans le tiroir, son etat (choisie). On
  ouvre par double clic, on deplace en glissant (dans le meme tiroir :
  nouvelle place ; vers un autre tiroir, un tiroir ou un disque :
  deplacement ou copie du fichier ; vers la poubelle : rangement dans
  Trashcan). Menus Workbench, Fenetre, Icones, Outils. }

Const
  MaxDr = 16;
  MaxIc = 500;
  IC_SLOTW = 76;
  WB_MENU = 'Workbench|!*Fond d'''#233'cran|Ex'#233'cuter une commande...,E|Redessiner tout|Mettre '#224' jour tout|' +
            'Dernier message|'#192' propos...|Quitter...,Q;';
  WB_MENU2 = 'Fen'#234'tre|Nouveau tiroir,N|Ouvrir le parent|Fermer,K|Mettre '#224' jour|Tout s'#233'lectionner,A|' +
             'Nettoyer,.|Instantan'#233'|>Fen'#234'tre|>Tout|Afficher|>!*Seulement les ic'#244'nes|>!Tous les fichiers|' +
             'Afficher par|>!*Ic'#244'ne|>!Nom;';
  WB_MENU3 = 'Ic'#244'nes|Ouvrir,O|Copier,C|Renommer...,R|Informations...,I|Instantan'#233',S|Supprimer...|' +
             'Formater la disquette...|Vider la poubelle;Outils|ResetWB|AmigaShell|Horloge|Calculatrice|Bloc-notes|Pr'#233'f'#233'rences';

Type
  TDr = Record
    Used, ShowAll, ByName : Boolean;
    Wi : LongInt;
    Path : String[160];
    Top, VH : LongInt;
    Scr : LongInt;
  End;
  TIc = Record
    Used, Sel, IsDir : Boolean;
    Dr : LongInt;
    Name : String[60];
    Path : String[160];
    D, X, Y, W, H, Bw, Typ, Kind, Id, Size : LongInt;
  End;

Var
  Dr : Array[0..MaxDr - 1] Of TDr;
  Ic : Array[0..MaxIc - 1] Of TIc;
  WbApp : LongInt;
  WbBackdrop : Boolean;
  WbMode, WbDepth : LongInt;
  WbFontBig : Boolean;
  WbColors : Array[0..7] Of LongInt;
  WbLastMsg : String;
  DragI, DragSt, DragX0, DragY0, DragOx, DragOy, DragDx, DragDy, DragDr : LongInt;
  LastClkI, LastClkT : LongInt;
  WbEnts : PEntArr;
  WbAskOp, WbAskIc : LongInt;
  WbReqOp, WbReqIc : LongInt;
  { demande de fin de l'Amiga (Workbench -> Quitter..., commande Quit tapee
    dans l'AmigaShell, Alt+F4 en plein ecran) : le fil de l'emulateur la
    voit apres l'instruction en cours et ferme la fenetre de PM ou termine
    la session plein ecran (retour au bureau d'OS2-Zero) }
  UserQuit : Boolean;

Procedure ShellCmdWindow(Cmd : String; Wait : Boolean); Forward;
Procedure PrefsLoad; Forward;

Const
  WbDefCol : Array[0..7] Of LongInt = ($AAA, $000, $FFF, $68B, $999, $BBB, $BA9, $FBA);
  { motifs du fond du Workbench (Prefs/WBPattern) : 16 rangees de 16 points }
  WbPats : Array[1..6, 0..15] Of Word = (
    ($8080, 0, $0808, 0, $8080, 0, $0808, 0, $8080, 0, $0808, 0, $8080, 0, $0808, 0),
    ($8888, $4444, $2222, $1111, $8888, $4444, $2222, $1111, $8888, $4444, $2222, $1111, $8888, $4444, $2222, $1111),
    ($FF00, $FF00, $FF00, $FF00, $FF00, $FF00, $FF00, $FF00, $00FF, $00FF, $00FF, $00FF, $00FF, $00FF, $00FF, $00FF),
    ($FFFF, $8080, $8080, $8080, $FFFF, $0808, $0808, $0808, $FFFF, $8080, $8080, $8080, $FFFF, $0808, $0808, $0808),
    ($AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555, $AAAA, $5555),
    ($0000, $0000, $1818, $2424, $C3C3, $0000, $0000, $0000, $0000, $0000, $8181, $4242, $3C3C, $0000, $0000, $0000));

Var
  WbPatN, WbPatFg, WbPatBg, WbPatMem : LongInt;

{ reglages par defaut du Workbench (avant la lecture de AMIGA.CFG) }
Procedure PrefsDefaults;
Var I : LongInt;
Begin
  WbMode := 0; WbDepth := 2; WbBackdrop := True; WbFontBig := False;
  DblMs := 500;
  For I := 0 To 7 Do WbColors[I] := WbDefCol[I];
  For I := 0 To 3 Do WbCols[I] := WbDefCol[I];
  WbPatN := 0; WbPatFg := 3; WbPatBg := 0; WbPatOn := False;
  WbPatMem := AllocMemX(32, MEMF_PUBLIC Or MEMF_CLEAR);
  PtrCols[0] := $D22; PtrCols[1] := $000; PtrCols[2] := $FCA;
End;
Function RunHunkWb(Path, Proj : String) : Boolean; Forward;
Procedure InfoOpen(I : LongInt); Forward;

Function DrOfWin(Wi : LongInt) : LongInt;
Var I : LongInt;
Begin
  DrOfWin := -1;
  For I := 0 To MaxDr - 1 Do
    If Dr[I].Used And (Dr[I].Wi = Wi) Then DrOfWin := I;
End;

Function DrOfPath(P : String) : LongInt;
Var I : LongInt;
Begin
  DrOfPath := -1;
  For I := 1 To MaxDr - 1 Do
    If Dr[I].Used And (UpStr(Dr[I].Path) = UpStr(P)) Then DrOfPath := I;
End;

Procedure IcFreeDr(D : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then
    Begin
      FreeDObj(Ic[I].D);
      Ic[I].Used := False;
    End;
End;

Function IcNew : LongInt;
Var I : LongInt;
Begin
  IcNew := -1;
  For I := 0 To MaxIc - 1 Do
    If Not Ic[I].Used Then
    Begin
      FillChar(Ic[I], SizeOf(TIc), 0);
      Ic[I].Used := True;
      IcNew := I;
      Exit;
    End;
End;

Procedure IcFromDobj(I : LongInt);
Var Img, Tw : LongInt;
Begin
  Img := SRL(Ic[I].D + 22);
  If Img <> 0 Then Begin Ic[I].W := SRWs(Img + 4); Ic[I].H := SRWs(Img + 6); End
  Else Begin Ic[I].W := 32; Ic[I].H := 16; End;
  Tw := MinL(Length(Ic[I].Name), 12) * 8;
  Ic[I].Bw := MaxL(Ic[I].W, Tw);
  Ic[I].Typ := SRB(Ic[I].D + 48);
  If SRL(Ic[I].D + 58) <> NO_ICON_POS Then
  Begin
    Ic[I].X := SRL(Ic[I].D + 58); Ic[I].Y := SRL(Ic[I].D + 62);
  End
  Else Begin Ic[I].X := -1; Ic[I].Y := -1; End;
End;

{ objets visibles d'un tiroir }
Function WbVisible(D : LongInt; Var E : TEnt) : Boolean;
Var U, P : String;
Begin
  WbVisible := False;
  If LowStr(Copy(E.Name, Length(E.Name) - 4, 5)) = '.info' Then Exit;
  If Dr[D].ShowAll Then Begin WbVisible := True; Exit; End;
  P := UpStr(Dr[D].Path);
  U := UpStr(E.Name);
  If P = 'WB:' Then
  Begin
    If (U = 'C') Or (U = 'DEVS') Or (U = 'S') Or (U = 'L') Or (U = 'LIBS') Or (U = 'FONTS') Or (U = 'LOCALE') Or
       (U = 'ENV') Or (U = 'T') Or (U = 'CLIPBOARDS') Or (Copy(U, Length(U) - 3, 4) = '.IDX') Then Exit;
  End;
  If (P = 'WB:PREFS') And ((U = 'ENV-ARCHIVE') Or (U = 'PRESETS')) Then Exit;
  If (P = 'RAM:') And ((U = 'T') Or (U = 'ENV') Or (U = 'CLIPBOARDS')) Then Exit;
  WbVisible := True;
End;

Procedure WbLayout(D : LongInt);
Var I, X, Y, W, Rh, Cols : LongInt;
Begin
  If Dr[D].Wi = 0 Then Exit;
  W := WIw(Dr[D].Wi) - 4;
  If D = 0 Then
  Begin
    { volumes : a droite, de haut en bas }
    Y := 6;
    For I := 0 To MaxIc - 1 Do
      If Ic[I].Used And (Ic[I].Dr = 0) Then
      Begin
        Ic[I].X := W - IC_SLOTW + (IC_SLOTW - Ic[I].Bw) Div 2;
        Ic[I].Y := Y;
        Y := Y + Ic[I].H + 18;
      End;
    Exit;
  End;
  Rh := 0;
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then Rh := MaxL(Rh, Ic[I].H + 14);
  If Rh = 0 Then Rh := 30;
  { chaque icone prend la largeur de son nom (12 caracteres au plus) :
    les noms longs ne se chevauchent pas }
  X := 0; Y := 4;
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) And (Ic[I].X < 0) Then
    Begin
      Cols := MaxL(IC_SLOTW, MaxL(Ic[I].Bw, MinL(Length(Ic[I].Name), 12) * 8) + 10);
      If (X > 0) And (X + Cols > W) Then Begin X := 0; Y := Y + Rh; End;
      Ic[I].X := X + 6 + (Cols - 8 - Ic[I].Bw) Div 2;
      Ic[I].Y := Y;
      X := X + Cols;
    End;
End;

Procedure WbCleanUp(D : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then Ic[I].X := -1;
  WbLayout(D);
End;

Procedure WbScan(D : LongInt);
Var I, K, J : LongInt; P : String; E : TEnt; Names : Array[0..2] Of String[40];
Begin
  IcFreeDr(D);
  If D = 0 Then
  Begin
    For J := 0 To 2 Do
    Begin
      Case J Of
        0 : P := 'WB:';
        1 : P := 'RAM:';
      Else
        If DfIn Then P := 'DF0:' Else P := '';
      End;
      If P = '' Then Continue;
      I := IcNew;
      If I < 0 Then Exit;
      FillChar(E, SizeOf(E), 0);
      E.IsDir := True;
      Ic[I].Dr := 0; Ic[I].Path := P; Ic[I].IsDir := True;
      Ic[I].Name := VolDisplay(Copy(P, 1, Length(P) - 1));
      Ic[I].D := IconFor(P, E);
      IcFromDobj(I);
      Ic[I].X := -1;
    End;
    WbLayout(0);
    If Names[0] = '' Then ;
    Exit;
  End;
  P := Dr[D].Path;
  If Not VList(P) Then Exit;
  { IconFor peut rappeler VList : copie de la liste }
  K := EntN;
  For J := 0 To K - 1 Do WbEnts^[J] := Ent^[J];
  For J := 0 To K - 1 Do
  Begin
    E := WbEnts^[J];
    If Not WbVisible(D, E) Then Continue;
    I := IcNew;
    If I < 0 Then Break;
    Ic[I].Dr := D; Ic[I].Name := Copy(E.Name, 1, 60); Ic[I].Path := JoinPath(P, E.Name);
    Ic[I].IsDir := E.IsDir; Ic[I].Kind := E.Kind; Ic[I].Id := E.Id; Ic[I].Size := E.Size;
    Ic[I].D := IconFor(Ic[I].Path, E);
    IcFromDobj(I);
  End;
  WbLayout(D);
End;

Procedure WbDrawIcon(I : LongInt);
Var D, Wi, X, Y, Rp, Img, Tx, N : LongInt; S : String;
Begin
  D := Ic[I].Dr;
  Wi := Dr[D].Wi;
  If (Wi = 0) Or Not Wn[Wi].Used Then Exit;
  X := WIx(Wi) + Ic[I].X; Y := WIy(Wi) + Ic[I].Y - Dr[D].Top;
  If (Y + Ic[I].H + 10 < WIy(Wi)) Or (Y > WIy(Wi) + WIh(Wi)) Then Exit;
  Rp := WRp(Wi);
  If Ic[I].Sel And (SRL(Ic[I].D + 26) <> 0) Then Img := SRL(Ic[I].D + 26) Else Img := SRL(Ic[I].D + 22);
  If Img <> 0 Then DrawImageRp(Rp, Img, X + (Ic[I].Bw - Ic[I].W) Div 2 - SRWs(Img), Y - SRWs(Img + 2));
  S := Ic[I].Name;
  N := MinL(Length(S), 12);
  S := Copy(S, 1, N);
  Tx := X + (Ic[I].Bw - N * 8) Div 2;
  If Ic[I].Sel Then WText(Wi, Tx, Y + Ic[I].H + 2, S, WPen(Wi, P_SHINE), WPen(Wi, P_TEXT), True)
  Else WText(Wi, Tx, Y + Ic[I].H + 2, S, WPen(Wi, P_TEXT), 0, False);
End;

Procedure WbDrawList(D : LongInt);
Var Wi, I, Y, K : LongInt; S : String;
Begin
  Wi := Dr[D].Wi;
  K := 0;
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then
    Begin
      Y := WIy(Wi) + 2 + K * 9 - Dr[D].Top;
      Ic[I].X := 2; Ic[I].Y := 2 + K * 9; Ic[I].Bw := WIw(Wi) - 8; Ic[I].H := 0;
      Inc(K);
      If (Y < WIy(Wi)) Or (Y + 8 > WIy(Wi) + WIh(Wi)) Then Continue;
      S := PadR(Copy(Ic[I].Name, 1, 24), 25);
      If Ic[I].IsDir Then S := S + '   Tiroir' Else S := S + PadL(IStr(Ic[I].Size), 9);
      S := Copy(S, 1, MaxL(1, (WIw(Wi) - 8) Div 8));
      If Ic[I].Sel Then WText(Wi, WIx(Wi) + 4, Y, S, WPen(Wi, P_FILLTEXT), WPen(Wi, P_FILL), True)
      Else WText(Wi, WIx(Wi) + 4, Y, S, WPen(Wi, P_TEXT), 0, False);
    End;
  Dr[D].VH := K * 9 + 4;
End;

Procedure WbDraw(D : LongInt);
Var Wi, I, Pen, R : LongInt;
Begin
  Wi := Dr[D].Wi;
  If (Wi = 0) Or Not Wn[Wi].Used Then Exit;
  Pen := WPen(Wi, P_BACK);
  WFill(Wi, WIx(Wi), WIy(Wi), WIx(Wi) + WIw(Wi) - 1, WIy(Wi) + WIh(Wi) - 1, Pen);
  If (D = 0) And WbPatOn And (WbPatN >= 1) And (WbPatN <= 6) And (WbPatMem <> 0) Then
  Begin
    { motif du fond (Prefs/WBPattern) : remplissage a motif de la RastPort }
    For I := 0 To 15 Do SWW(WbPatMem + I * 2, WbPats[WbPatN, I]);
    R := WRp(Wi);
    WSetPen(R, WbPatFg, WbPatBg, JAM2);
    SWL(R + 8, WbPatMem); SWB(R + 29, 4);
    RpSet(R);
    If GOk Then
    Begin
      GRect(WIx(Wi), WIy(Wi), WIx(Wi) + WIw(Wi) - 1, WIy(Wi) + WIh(Wi) - 1, WbPatFg);
      GDone;
    End;
    SWL(R + 8, 0); SWB(R + 29, 0);
  End;
  If Dr[D].ByName And (D > 0) Then
  Begin
    WbDrawList(D);
    Exit;
  End;
  Dr[D].VH := 0;
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then
    Begin
      WbDrawIcon(I);
      Dr[D].VH := MaxL(Dr[D].VH, Ic[I].Y + Ic[I].H + 14);
    End;
End;

Procedure WbRedrawAll;
Var D : LongInt;
Begin
  For D := 0 To MaxDr - 1 Do If Dr[D].Used Then WbDraw(D);
End;

Function WbIconAt(D, Mx, My : LongInt) : LongInt;
Var I, Wi, X, Y, H : LongInt;
Begin
  WbIconAt := -1;
  Wi := Dr[D].Wi;
  For I := MaxIc - 1 DownTo 0 Do
    If Ic[I].Used And (Ic[I].Dr = D) Then
    Begin
      X := WIx(Wi) + Ic[I].X; Y := WIy(Wi) + Ic[I].Y - Dr[D].Top;
      If Dr[D].ByName And (D > 0) Then H := 9 Else H := Ic[I].H + 11;
      If (Mx >= X) And (Mx < X + Ic[I].Bw) And (My >= Y) And (My < Y + H) Then
      Begin
        WbIconAt := I;
        Exit;
      End;
    End;
End;

Procedure WbDeselect(Except : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And Ic[I].Sel And (I <> Except) Then
    Begin
      Ic[I].Sel := False;
      If Dr[Ic[I].Dr].ByName Then WbDraw(Ic[I].Dr) Else
      Begin
        WFill(Dr[Ic[I].Dr].Wi, WIx(Dr[Ic[I].Dr].Wi) + Ic[I].X, WIy(Dr[Ic[I].Dr].Wi) + Ic[I].Y - Dr[Ic[I].Dr].Top,
              WIx(Dr[Ic[I].Dr].Wi) + Ic[I].X + Ic[I].Bw - 1, WIy(Dr[Ic[I].Dr].Wi) + Ic[I].Y - Dr[Ic[I].Dr].Top + Ic[I].H + 10,
              WPen(Dr[Ic[I].Dr].Wi, P_BACK));
        WbDrawIcon(I);
      End;
    End;
End;

Function WbSelected : LongInt;
Var I : LongInt;
Begin
  WbSelected := -1;
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And Ic[I].Sel Then
    Begin
      WbSelected := I;
      Exit;
    End;
End;

{ ---------------------------------------------------------- fenetres }

Procedure WbScrollUpdate(D : LongInt);
Var G, I : LongInt;
Begin
  G := Dr[D].Scr;
  If G = 0 Then Exit;
  I := GtIndex(G);
  If I < 0 Then Exit;
  Gt[I].Total := MaxL(Dr[D].VH, 1); Gt[I].Vis := MaxL(1, WIh(Dr[D].Wi)); Gt[I].Val := Dr[D].Top;
  GtPropSet(I);
  GadDraw(Dr[D].Wi, G);
End;

Function WbDrawerOpen(P : String) : LongInt;
Var D, I, Wi, G, X, Y, W, H, Ii : LongInt; T : String; E : TEnt;
Begin
  WbDrawerOpen := -1;
  D := DrOfPath(P);
  If D > 0 Then
  Begin
    WinToFront(Dr[D].Wi);
    ActivateWin(Dr[D].Wi);
    WbDrawerOpen := D;
    Exit;
  End;
  D := -1;
  For I := 1 To MaxDr - 1 Do If (D < 0) And Not Dr[I].Used Then D := I;
  If D < 0 Then Exit;
  FillChar(Dr[D], SizeOf(TDr), 0);
  { position du tiroir : DrawerData du .info }
  X := 20 + D * 16; Y := Sc[WbScr].BarH + 12 + D * 10; W := 380; H := MinL(150, Sc[WbScr].H - Y - 4);
  FillChar(E, SizeOf(E), 0);
  E.IsDir := True;
  Ii := IconLoad(P);
  If (Ii <> 0) And (SRL(Ii + 66) <> 0) Then
  Begin
    X := SRWs(SRL(Ii + 66)); Y := SRWs(SRL(Ii + 66) + 2);
    W := SRWs(SRL(Ii + 66) + 4); H := SRWs(SRL(Ii + 66) + 6);
    If (W < 120) Or (W > Sc[WbScr].W) Then W := 380;
    If (H < 50) Or (H > Sc[WbScr].H) Then H := 150;
    If X + W > Sc[WbScr].W Then X := Sc[WbScr].W - W;
    If Y + H > Sc[WbScr].H Then Y := MaxL(Sc[WbScr].BarH + 1, Sc[WbScr].H - H);
  End;
  If Ii <> 0 Then FreeDObj(Ii);
  T := AmigaPath(P);
  If Copy(T, Length(T), 1) = ':' Then T := Copy(T, 1, Length(T) - 1) Else T := BaseName(T);
  Wi := AppWin(WbApp, X, Y, W, H, T, WFLG_SIZEGADGET Or WFLG_SIZEBRIGHT);
  If Wi = 0 Then Exit;
  Wn[Wi].MinW := 100; Wn[Wi].MinH := 40;
  Dr[D].Used := True; Dr[D].Wi := Wi; Dr[D].Path := P;
  SWL(Wn[Wi].A + 28, Ap[WbApp].Menu);
  { barre de defilement verticale dans la bordure droite }
  G := GtMake(SCROLLER_KIND, 0, -14, WIy(Wi) + 1, 10, -WIy(Wi) - 12, '', 99, 0, WbScr);
  If G <> 0 Then
  Begin
    SWW(G + 12, GFLG_GADGHNONE Or GFLG_RELRIGHT Or GFLG_RELHEIGHT);
    SWW(G + 14, SRW(G + 14) Or GACT_RIGHTBORDER);
    SWW(SRL(G + 34), 1 Or 4 Or 8);
    I := GtIndex(G);
    If I >= 0 Then Gt[I].Title := '';
    AddGList(Wi, G, -1, 1);
    Dr[D].Scr := G;
  End;
  WbScan(D);
  WbDraw(D);
  WbScrollUpdate(D);
  RefreshGads(Wi, SRL(Wn[Wi].A + 62), -1);
  WbDrawerOpen := D;
End;

Procedure WbDrawerClose(D : LongInt);
Begin
  If (D <= 0) Or Not Dr[D].Used Then Exit;
  IcFreeDr(D);
  If Dr[D].Scr <> 0 Then GtFreeAll(Dr[D].Scr);
  AppCloseWin(Dr[D].Wi);
  Dr[D].Used := False;
End;

Procedure WbRescan(D : LongInt);
Begin
  If (D < 0) Or Not Dr[D].Used Then Exit;
  WbScan(D);
  WbDraw(D);
  If D > 0 Then WbScrollUpdate(D);
End;

Procedure WbRescanPath(P : String);
Var D : LongInt;
Begin
  D := DrOfPath(P);
  If D > 0 Then WbRescan(D);
End;

Function WbFreeText : String;
Var C, F : LongInt;
Begin
  C := AvailMemX(MEMF_CHIP) Div 1024;
  F := AvailMemX(MEMF_FAST) Div 1024;
  WbFreeText := 'AMIGA Workbench    ' + IStr(C) + ' Ko Chip libres    ' + IStr(F) + ' Ko Fast libres';
End;

Procedure WbTitle;
Var A : LongInt;
Begin
  If WbScr = 0 Then Exit;
  A := Sc[WbScr].A;
  If SRL(A + 26) <> 0 Then SPutZ(SRL(A + 26), WbFreeText);
  BarRefresh(WbScr);
End;

Procedure WbRootOpen;
Var Nw : TNewWin; Wi, S : LongInt;
Begin
  S := WbScr;
  NwDefaults(Nw);
  Nw.Scr := Sc[S].A;
  Nw.App := WbApp;
  If WbBackdrop Then
  Begin
    Nw.L := 0; Nw.T := Sc[S].BarH + 1; Nw.W := Sc[S].W; Nw.H := Sc[S].H - Sc[S].BarH - 1;
    Nw.Flags := WFLG_BACKDROP Or WFLG_BORDERLESS Or WFLG_ACTIVATE Or WFLG_WBENCHWINDOW;
  End
  Else
  Begin
    Nw.L := 0; Nw.T := Sc[S].BarH + 1; Nw.W := Sc[S].W; Nw.H := MinL(Sc[S].H - Sc[S].BarH - 1, 180);
    Nw.Flags := WIN_STD And Not WFLG_CLOSEGADGET Or WFLG_SIZEGADGET Or WFLG_WBENCHWINDOW;
    Nw.Title := NewStr('Workbench');
  End;
  Wi := OpenWinX(Nw);
  If Wi = 0 Then Exit;
  Dr[0].Used := True; Dr[0].Wi := Wi; Dr[0].Path := ''; Dr[0].Top := 0;
  SWL(Wn[Wi].A + 28, Ap[WbApp].Menu);
  WbScan(0);
  WbDraw(0);
End;

Procedure WbOpenReq;
Var N : TNewScr; I, Vp : LongInt;
Begin
  If WbScr <> 0 Then Exit;
  If (WbApp = 0) Or Not Ap[WbApp].Used Then WbApp := AppNew(AK_WB);
  If WbApp = 0 Then Exit;
  NsDefaults(N);
  N.Dep := MaxL(1, MinL(3, WbDepth));
  N.IsWB := True; N.Pub := 'Workbench';
  Case WbMode Of
    1 : Begin N.W := 640; N.H := 200; N.Modes := $8000; End;
    2 : Begin N.W := 640; N.H := 480; N.Prod := True; N.DispId := $39024; End;
    3 : Begin N.W := 640; N.H := 512; N.Modes := $8004; End;
  Else
    Begin N.W := 640; N.H := 256; N.Modes := $8000; End;
  End;
  If (WbMode = 1) Then BeamWant := 0 Else If WbMode <> 2 Then BeamWant := 1;
  N.Title := AllocMemX(100, MEMF_PUBLIC Or MEMF_CLEAR);
  WbScr := OpenScrX(N);
  If WbScr = 0 Then Exit;
  Vp := Sc[WbScr].Vp;
  For I := 0 To (1 Shl N.Dep) - 1 Do
    If I < 8 Then SetRGB4X(Vp, I, WbColors[I]);
  VpColorsChanged(Vp);
  For I := 1 To MaxDr - 1 Do Dr[I].Used := False;
  MenuBegin;
  MenuPart(WB_MENU); MenuPart(WB_MENU2); MenuPart(WB_MENU3);
  Ap[WbApp].Menu := MenuDone(WbScr);
  MenuCheck(WbApp, MCode(0, 0, 0), WbBackdrop);
  WbTitle;
  WbRootOpen;
End;

Function WbCloseReq : Boolean;
Var I, N : LongInt;
Begin
  WbCloseReq := False;
  If WbScr = 0 Then Begin WbCloseReq := True; Exit; End;
  N := 0;
  For I := 1 To MaxWin - 1 Do
    If Wn[I].Used And (Wn[I].S = WbScr) And (Wn[I].App <> WbApp) Then Inc(N);
  If N > 0 Then
  Begin
    I := Notice('Workbench', 'Fermez d''abord les fen'#234'tres' + Chr(10) + 'des programmes.');
    Exit;
  End;
  For I := 1 To MaxDr - 1 Do WbDrawerClose(I);
  IcFreeDr(0);
  AppCloseWin(Dr[0].Wi);
  Dr[0].Used := False;
  CloseScrX(WbScr);
  WbScr := 0;
  WbCloseReq := True;
End;

{ ---------------------------------------------------------- ouvrir }

Function WbToolPath(T, Base : String) : String;
Var P : String; E : TEnt;
Begin
  WbToolPath := '';
  If T = '' Then Exit;
  P := Resolve(T, Base);
  If (P <> '') And VStat(P, E) Then Begin WbToolPath := P; Exit; End;
  P := Resolve('SYS:Utilities/' + BaseName(T), 'WB:');
  If VStat(P, E) Then Begin WbToolPath := P; Exit; End;
  P := Resolve('SYS:Tools/' + BaseName(T), 'WB:');
  If VStat(P, E) Then Begin WbToolPath := P; Exit; End;
  P := Resolve('C:' + BaseName(T), 'WB:');
  If VStat(P, E) Then WbToolPath := P;
End;

Procedure WbRunPath(P, Proj : String);
Var E : TEnt;
Begin
  If Not VStat(P, E) Then
  Begin
    WbLastMsg := 'Impossible de trouver ' + AmigaPath(P);
    Notice('Workbench', WbLastMsg);
    Exit;
  End;
  If E.Kind = VK_TOOL Then ToolRun(E.Id, Proj, P)
  Else If E.Kind = VK_CMD Then ShellCmdWindow(AmigaPath(P), True)
  Else If E.Kind = VK_TEXT Then ToolRun(31, P, '')
  Else If Not RunHunkWb(P, Proj) Then
  Begin
    WbLastMsg := 'Impossible d''ouvrir ' + BaseName(AmigaPath(P));
    Notice('Workbench', WbLastMsg + Chr(10) + 'Ce n''est pas un programme.');
  End;
End;

Procedure WbOpenIcon(I : LongInt);
Var T, P, U : String; D : LongInt;
Begin
  If (I < 0) Or Not Ic[I].Used Then Exit;
  P := Ic[I].Path;
  If Ic[I].IsDir Or (Ic[I].Typ = WBDISK) Or (Ic[I].Typ = WBDRAWER) Or (Ic[I].Typ = WBGARBAGE) Then
  Begin
    D := WbDrawerOpen(P);
    Exit;
  End;
  If (Ic[I].Typ = WBTOOL) Or (Ic[I].Kind = VK_TOOL) Or (Ic[I].Kind = VK_CMD) Then
  Begin
    WbRunPath(P, '');
    Exit;
  End;
  { projet : outil par defaut }
  T := '';
  If SRL(Ic[I].D + 50) <> 0 Then T := SGetZ(SRL(Ic[I].D + 50), 200);
  U := WbToolPath(T, ParentPath(P));
  If U <> '' Then WbRunPath(U, P)
  Else If IsHunkFile(P) Then WbRunPath(P, '')
  Else ToolRun(31, P, '');
End;

{ ---------------------------------------------------------- copier, deplacer }

Function VCopyFile(Src, Dst : String) : Boolean;
Var B : PBytes; Len : LongInt;
Begin
  VCopyFile := False;
  If Not VLoad(Src, B, Len) Then Exit;
  VCopyFile := VSave(Dst, B, Len);
  BigFree(B, Len + 16);
End;

Function VolOf(P : String) : String;
Begin
  VolOf := UpStr(Copy(P, 1, Pos(':', P)));
End;

Function WbMoveInto(I : LongInt; Dest : String; Var Msg : String) : Boolean;
Var Src, Dst : String; E : TEnt;
Begin
  WbMoveInto := False;
  Src := Ic[I].Path;
  Dst := JoinPath(Dest, BaseName(Src));
  Msg := '';
  If (UpStr(Dst) = UpStr(Src)) Or (UpStr(Copy(Dest, 1, Length(Src))) = UpStr(Src)) Then Exit;
  If VStat(Dst, E) Then
  Begin
    Msg := BaseName(Src) + ' existe d'#233'j'#224' dans ce tiroir.';
    Exit;
  End;
  If VolOf(Src) = VolOf(Dest) Then
  Begin
    If Not VRename(Src, Dst) Then Begin Msg := 'Impossible de d'#233'placer ' + BaseName(Src); Exit; End;
    If VStat(Src + '.info', E) Then If VRename(Src + '.info', Dst + '.info') Then ;
  End
  Else
  Begin
    If Ic[I].IsDir Then
    Begin
      If Not VMkDir(Dst) Then Begin Msg := 'Impossible de cr'#233'er ' + BaseName(Dst); Exit; End;
    End
    Else If Not VCopyFile(Src, Dst) Then Begin Msg := 'Impossible de copier ' + BaseName(Src); Exit; End;
    If VStat(Src + '.info', E) Then If VCopyFile(Src + '.info', Dst + '.info') Then ;
  End;
  WbMoveInto := True;
End;

Procedure WbDrop(Mx, My : LongInt);
Var S, O, Wi, D, T, I, Sx, Sy : LongInt; Dest, Msg : String;
Begin
  I := DragI;
  If (I < 0) Or Not Ic[I].Used Then Exit;
  S := WbScr;
  If (MouX < 0) Or (MouY < 0) Or (MouX >= Sc[S].W) Or (MouY >= Sc[S].H) Then Exit;
  O := Sc[S].Own^[MouY * Sc[S].W + MouX];
  If (O < 1) Or (O >= MaxWin) Then Exit;
  Wi := O;
  D := DrOfWin(Wi);
  If D < 0 Then Exit;
  Sx := MouX - Wn[Wi].X; Sy := MouY - Wn[Wi].Y;
  T := WbIconAt(D, Sx, Sy);
  If T = I Then T := -1;
  Dest := '';
  If (T >= 0) And (Ic[T].IsDir Or (Ic[T].Typ = WBGARBAGE)) Then Dest := Ic[T].Path
  Else If (D <> Ic[I].Dr) And (D > 0) Then Dest := Dr[D].Path;
  If Dest = '' Then
  Begin
    If (D = Ic[I].Dr) And Not Dr[D].ByName Then
    Begin
      { nouvelle place dans le meme tiroir }
      Ic[I].X := MaxL(0, Ic[I].X + MouX - DragX0);
      Ic[I].Y := MaxL(0, Ic[I].Y + MouY - DragY0);
      WbDraw(D);
    End;
    Exit;
  End;
  If Ic[I].Dr = 0 Then Exit;
  If WbMoveInto(I, Dest, Msg) Then
  Begin
    WbRescan(Ic[I].Dr);
    If D <> 0 Then WbRescan(D);
    WbRescanPath(Dest);
  End
  Else If Msg <> '' Then
  Begin
    WbLastMsg := Msg;
    Notice('Workbench', Msg);
  End;
End;

{ ---------------------------------------------------------- operations des menus }

Function VDeleteAll(P : String) : Boolean;
Var E : TEnt; Names : Array[0..63] Of String[60]; N, I : LongInt; Ok : Boolean;
Begin
  VDeleteAll := False;
  If Not VStat(P, E) Then Exit;
  If E.IsDir Then
  Begin
    Ok := True;
    While Ok Do
    Begin
      If Not VList(P) Then Break;
      N := MinL(EntN, 64);
      If N = 0 Then Break;
      For I := 0 To N - 1 Do Names[I] := Ent^[I].Name;
      For I := 0 To N - 1 Do
        If Not VDeleteAll(JoinPath(P, Names[I])) Then Ok := False;
    End;
  End;
  VDeleteAll := VDelete(P);
End;

Procedure WbDoDelete(I : LongInt);
Var P, D : String; E : TEnt;
Begin
  P := Ic[I].Path;
  D := ParentPath(P);
  If VDeleteAll(P) Then
  Begin
    If VStat(P + '.info', E) Then If VDelete(P + '.info') Then ;
    WbRescanPath(D);
    WbRescanPath(P);
  End
  Else
  Begin
    WbLastMsg := 'Impossible de supprimer ' + Ic[I].Name;
    Notice('Workbench', WbLastMsg);
  End;
End;

Procedure WbCopyIcon(I : LongInt);
Var Src, Dst, N : String; E : TEnt; K : LongInt;
Begin
  Src := Ic[I].Path;
  N := BumpRev(BaseName(Src));
  Dst := JoinPath(ParentPath(Src), N);
  K := 0;
  While VStat(Dst, E) And (K < 20) Do
  Begin
    N := BumpRev(N);
    Dst := JoinPath(ParentPath(Src), N);
    Inc(K);
  End;
  If Ic[I].IsDir Then
  Begin
    If Not VMkDir(Dst) Then Exit;
  End
  Else If Not VCopyFile(Src, Dst) Then
  Begin
    Notice('Workbench', 'Impossible de copier ' + Ic[I].Name);
    Exit;
  End;
  If VStat(Src + '.info', E) Then If VCopyFile(Src + '.info', Dst + '.info') Then ;
  WbRescanPath(ParentPath(Src));
End;

Procedure WbSnapshot(D : LongInt; All : Boolean);
Var I, Dd, Wi : LongInt;
Begin
  For I := 0 To MaxIc - 1 Do
    If Ic[I].Used And (Ic[I].Dr = D) And (All Or Ic[I].Sel) And (D > 0) Then
    Begin
      SWL(Ic[I].D + 58, Ic[I].X); SWL(Ic[I].D + 62, Ic[I].Y);
      If IconWrite(Ic[I].Path, Ic[I].D) Then ;
    End;
  If All And (D > 0) Then
  Begin
    { taille et place de la fenetre dans le .info du tiroir }
    Dd := IconLoad(Dr[D].Path);
    If Dd = 0 Then
    Begin
      If Copy(Dr[D].Path, Length(Dr[D].Path), 1) = ':' Then Dd := NewDObj(WBDISK, IC_DISK)
      Else Dd := NewDObj(WBDRAWER, IC_DRAWER);
    End;
    Wi := Dr[D].Wi;
    If SRL(Dd + 66) = 0 Then SWL(Dd + 66, Dd + 78);
    SWW(SRL(Dd + 66), Wn[Wi].X); SWW(SRL(Dd + 66) + 2, Wn[Wi].Y);
    SWW(SRL(Dd + 66) + 4, Wn[Wi].W); SWW(SRL(Dd + 66) + 6, Wn[Wi].H);
    If IconWrite(Dr[D].Path, Dd) Then ;
    FreeDObj(Dd);
  End;
End;

Procedure WbEmptyTrash;
Var P : String; N, I : LongInt; Names : Array[0..63] Of String[60];
Begin
  P := 'WB:Trashcan';
  If Not VList(P) Then Exit;
  N := MinL(EntN, 64);
  For I := 0 To N - 1 Do Names[I] := Ent^[I].Name;
  For I := 0 To N - 1 Do If VDeleteAll(JoinPath(P, Names[I])) Then ;
  WbRescanPath(P);
End;

Procedure WbMenu(Wi, Code : LongInt);
Var M, It, Sb, D, I, R0 : LongInt; P : String;
Begin
  MenuNum(Code, M, It, Sb);
  D := DrOfWin(Wi);
  If D < 0 Then D := 0;
  I := WbSelected;
  Case M Of
    0 : Case It Of
          0 : Begin
                WbBackdrop := MenuChecked(WbApp, MCode(0, 0, 0));
                IcFreeDr(0);
                AppCloseWin(Dr[0].Wi);
                WbRootOpen;
              End;
          1 : AskString('Ex'#233'cuter une commande', 'Commande et arguments :', '', WbApp, 1);
          2 : WbRedrawAll;
          3 : For D := 0 To MaxDr - 1 Do If Dr[D].Used Then WbRescan(D);
          4 : If WbLastMsg <> '' Then Notice('Workbench', WbLastMsg) Else Notice('Workbench', 'Aucun message.');
          5 : Notice(#192' propos du Workbench',
                'AMIGA Workbench pour OS2-Zero' + Chr(10) + 'Version 40.1 (20.12.2026)' + Chr(10) + Chr(10) +
                'AmigaOS et AmigaDOS refaits en Pascal ;' + Chr(10) + 'aucune ROM Kickstart n''est utilis'#233'e.' + Chr(10) +
                'M'#233'moire Chip libre : ' + IStr(AvailMemX(MEMF_CHIP) Div 1024) + ' Ko' + Chr(10) +
                'M'#233'moire Fast libre : ' + IStr(AvailMemX(MEMF_FAST) Div 1024) + ' Ko');
          6 : Begin
                WbReqOp := 1;
                R0 := EasyOpen(WbScr, 'Workbench', 'Voulez-vous vraiment' + Chr(10) + 'quitter l''Amiga ?', 'Oui|Non', WbApp, -1);
              End;
        End;
    1 : Case It Of
          0 : If D > 0 Then AskString('Nouveau tiroir', 'Nom du nouveau tiroir :', 'Sans nom', WbApp, 2 + D * 16);
          1 : If D > 0 Then
              Begin
                P := ParentPath(Dr[D].Path);
                If UpStr(P) <> UpStr(Dr[D].Path) Then WbDrawerOpen(P);
              End;
          2 : If D > 0 Then WbDrawerClose(D);
          3 : WbRescan(D);
          4 : Begin
                For I := 0 To MaxIc - 1 Do If Ic[I].Used And (Ic[I].Dr = D) Then Ic[I].Sel := True;
                WbDraw(D);
              End;
          5 : Begin WbCleanUp(D); WbDraw(D); End;
          6 : WbSnapshot(D, Sb = 1);
          7 : If D > 0 Then
              Begin
                Dr[D].ShowAll := Sb = 1;
                MenuCheck(WbApp, MCode(1, 7, 0), Sb = 0); MenuCheck(WbApp, MCode(1, 7, 1), Sb = 1);
                WbRescan(D);
              End;
          8 : If D > 0 Then
              Begin
                Dr[D].ByName := Sb = 1; Dr[D].Top := 0;
                MenuCheck(WbApp, MCode(1, 8, 0), Sb = 0); MenuCheck(WbApp, MCode(1, 8, 1), Sb = 1);
                If Sb = 0 Then WbCleanUp(D);
                WbDraw(D); WbScrollUpdate(D);
              End;
        End;
    2 : Case It Of
          0 : If I >= 0 Then WbOpenIcon(I);
          1 : If (I >= 0) And (Ic[I].Dr > 0) Then WbCopyIcon(I);
          2 : If (I >= 0) And (Ic[I].Dr > 0) Then
              Begin
                WbAskIc := I;
                AskString('Renommer', 'Nouveau nom :', Ic[I].Name, WbApp, 3);
              End;
          3 : If I >= 0 Then InfoOpen(I);
          4 : If I >= 0 Then WbSnapshot(Ic[I].Dr, False);
          5 : If (I >= 0) And (Ic[I].Dr > 0) Then
              Begin
                WbReqOp := 2; WbReqIc := I;
                R0 := EasyOpen(WbScr, 'Workbench', 'Voulez-vous vraiment supprimer' + Chr(10) + Ic[I].Name + ' ?',
                               'Supprimer|Annuler', WbApp, -1);
              End;
          6 : ToolRun(41, '', '');
          7 : WbEmptyTrash;
        End;
    3 : Case It Of
          0 : WbRedrawAll;
          1 : ToolRun(40, '', '');
          2 : ToolRun(30, '', '');
          3 : ToolRun(33, '', '');
          4 : ToolRun(32, '', '');
          5 : WbDrawerOpen('WB:Prefs');
        End;
  End;
End;

{ ---------------------------------------------------------- evenements }

Procedure WbEvent(Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Var D, I, S, R0 : LongInt; P, Q : String;
Begin
  D := DrOfWin(Wi);
  Case Cls Of
    IDCMP_CLOSEWINDOW : If D > 0 Then WbDrawerClose(D);
    IDCMP_NEWSIZE, IDCMP_REFRESHWINDOW :
      If D >= 0 Then
      Begin
        If Not Dr[D].ByName Then WbLayout(D);
        WbDraw(D);
        If D > 0 Then WbScrollUpdate(D);
        RefreshGads(Wi, SRL(Wn[Wi].A + 62), -1);
      End;
    IDCMP_MENUPICK :
      If Code <> $FFFF Then WbMenu(Wi, Code);
    IDCMP_GADGETUP, IDCMP_MOUSEMOVE :
      If (Cls = IDCMP_GADGETUP) Or (IAdr <> 0) Then
      Begin
        If (D > 0) And (IAdr = Dr[D].Scr) And (IAdr <> 0) Then
        Begin
          I := GtIndex(IAdr);
          If I >= 0 Then
          Begin
            Dr[D].Top := GtCode(IAdr, I);
            WbDraw(D);
          End;
        End;
      End
      Else If (DragSt > 0) And (DragDr = D) Then
      Begin
        If (DragSt = 1) And ((Abs(MouX - DragX0) > 3) Or (Abs(MouY - DragY0) > 3)) Then
        Begin
          DragSt := 2;
          S := WbScr;
          DragOx := Wn[Wi].X + WIx(Wi) + Ic[DragI].X + MouX - DragX0;
          DragOy := Wn[Wi].Y + WIy(Wi) + Ic[DragI].Y - Dr[D].Top + MouY - DragY0;
          OutlineXor(S, DragOx, DragOy, DragOx + Ic[DragI].Bw - 1, DragOy + Ic[DragI].H + 10);
        End
        Else If DragSt = 2 Then
        Begin
          S := WbScr;
          OutlineXor(S, DragOx, DragOy, DragOx + Ic[DragI].Bw - 1, DragOy + Ic[DragI].H + 10);
          DragOx := Wn[Wi].X + WIx(Wi) + Ic[DragI].X + MouX - DragX0;
          DragOy := Wn[Wi].Y + WIy(Wi) + Ic[DragI].Y - Dr[D].Top + MouY - DragY0;
          OutlineXor(S, DragOx, DragOy, DragOx + Ic[DragI].Bw - 1, DragOy + Ic[DragI].H + 10);
        End;
      End;
    IDCMP_MOUSEBUTTONS :
      Begin
        If D < 0 Then Exit;
        If Code = $68 Then
        Begin
          I := WbIconAt(D, Mx, My);
          If I < 0 Then
          Begin
            WbDeselect(-1);
            Exit;
          End;
          If (Qu And 3) = 0 Then WbDeselect(I);
          If (I = LastClkI) And (NowMs - LastClkT < DblMs) Then
          Begin
            LastClkI := -1;
            DragSt := 0;
            WbOpenIcon(I);
            Exit;
          End;
          LastClkI := I; LastClkT := NowMs;
          If Not Ic[I].Sel Then
          Begin
            Ic[I].Sel := True;
            If Dr[D].ByName Then WbDraw(D) Else WbDrawIcon(I);
          End;
          DragI := I; DragSt := 1; DragDr := D; DragX0 := MouX; DragY0 := MouY;
        End
        Else If Code = $E8 Then
        Begin
          If DragSt = 2 Then
          Begin
            OutlineXor(WbScr, DragOx, DragOy, DragOx + Ic[DragI].Bw - 1, DragOy + Ic[DragI].H + 10);
            CompositeDirty;
            DragSt := 0;
            WbDrop(Mx, My);
          End;
          DragSt := 0;
        End;
      End;
    IDCMP_RAWKEY :
      Case Code Of
        $44 : Begin I := WbSelected; If I >= 0 Then WbOpenIcon(I); End;
        $4C : If D > 0 Then Begin Dr[D].Top := MaxL(0, Dr[D].Top - 20); WbDraw(D); WbScrollUpdate(D); End;
        $4D : If D > 0 Then Begin Dr[D].Top := MinL(MaxL(0, Dr[D].VH - WIh(Wi)), Dr[D].Top + 20); WbDraw(D); WbScrollUpdate(D); End;
      End;
    ASK_DONE :
      Begin
        Q := AskResult(IAdr);
        If Code = 0 Then Exit;
        Case Mx And 15 Of
          1 : If Q <> '' Then ShellCmdWindow(Q, True);
          2 : Begin
                D := Mx Div 16;
                If (D > 0) And Dr[D].Used And (Q <> '') Then
                Begin
                  P := JoinPath(Dr[D].Path, Q);
                  If VMkDir(P) Then
                  Begin
                    S := NewDObj(WBDRAWER, IC_DRAWER);
                    If IconWrite(P, S) Then ;
                    FreeDObj(S);
                    WbRescan(D);
                  End
                  Else Notice('Workbench', 'Impossible de cr'#233'er le tiroir ' + Q);
                End;
              End;
          3 : Begin
                I := WbAskIc;
                If (I >= 0) And Ic[I].Used And (Q <> '') And (Q <> Ic[I].Name) Then
                Begin
                  P := JoinPath(ParentPath(Ic[I].Path), Q);
                  If VRename(Ic[I].Path, P) Then
                  Begin
                    If VRename(Ic[I].Path + '.info', P + '.info') Then ;
                    WbRescan(Ic[I].Dr);
                  End
                  Else Notice('Workbench', 'Impossible de renommer ' + Ic[I].Name);
                End;
              End;
        End;
      End;
    REQ_DONE2 :
      Begin
        R0 := Code;
        Case WbReqOp Of
          1 : If R0 = 1 Then UserQuit := True;
          2 : If (R0 = 1) And (WbReqIc >= 0) And Ic[WbReqIc].Used Then WbDoDelete(WbReqIc);
        End;
        WbReqOp := 0;
      End;
  End;
End;

Procedure WbTick;
Begin
  If (WbScr <> 0) And (FrameCount Mod 100 = 0) Then WbTitle;
End;

{ disquette inseree ou ejectee }
Procedure WbDiskChanged;
Var D : LongInt;
Begin
  If WbScr = 0 Then Exit;
  For D := 1 To MaxDr - 1 Do
    If Dr[D].Used And (UpStr(Copy(Dr[D].Path, 1, 4)) = 'DF0:') Then WbDrawerClose(D);
  WbScan(0);
  WbDraw(0);
End;

{ ---------------------------------------------------------- Informations }

Procedure InfoOpen(I : LongInt);
Var A, Wi, Y, Pr, K : LongInt; S, T : String; E : TEnt;
Begin
  A := AppNew(AK_INFO);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 420, 190, 'Informations : ' + Copy(Ic[I].Name, 1, 30), 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi; Ap[A].Path := Ic[I].Path; Ap[A].Sel := I;
  Ap[A].V[0] := Ic[I].D;
  DrawImageRp(WRp(Wi), SRL(Ic[I].D + 22), WIx(Wi) + 12, WIy(Wi) + 6);
  Y := WIy(Wi) + 6;
  WText(Wi, WIx(Wi) + 70, Y, 'Nom : ' + Copy(Ic[I].Name, 1, 36), WPen(Wi, P_TEXT), 0, False);
  If Not VStat(Ic[I].Path, E) Then FillChar(E, SizeOf(E), 0);
  If E.IsDir Then S := 'Tiroir' Else S := IStr(E.Size) + ' octets, ' + IStr((E.Size + 487) Div 488) + ' blocs';
  Case Ic[I].Typ Of
    WBDISK : T := 'Disque';
    WBDRAWER : T := 'Tiroir';
    WBTOOL : T := 'Outil';
    WBGARBAGE : T := 'Poubelle';
  Else
    T := 'Projet';
  End;
  WText(Wi, WIx(Wi) + 70, Y + 12, 'Type : ' + T, WPen(Wi, P_TEXT), 0, False);
  WText(Wi, WIx(Wi) + 70, Y + 24, 'Taille : ' + S, WPen(Wi, P_TEXT), 0, False);
  WText(Wi, WIx(Wi) + 70, Y + 36, 'Modifi'#233' : ' + DateStr(E.Days) + ' ' + TimeStr(E.Mins, E.Ticks), WPen(Wi, P_TEXT), 0, False);
  Pr := E.Prot;
  ACheck(A, Wi, 80, 56, 'Script', Ord((Pr And $40) <> 0), 10);
  ACheck(A, Wi, 180, 56, 'Archiv'#233, Ord((Pr And $10) <> 0), 11);
  ACheck(A, Wi, 80, 70, 'Lecture', Ord((Pr And 8) = 0), 12);
  ACheck(A, Wi, 180, 70, #201'criture', Ord((Pr And 4) = 0), 13);
  ACheck(A, Wi, 300, 70, 'Ex'#233'cution', Ord((Pr And 2) = 0), 14);
  ACheck(A, Wi, 300, 56, 'Effacement', Ord((Pr And 1) = 0), 15);
  AStrG(A, Wi, 110, 88, 290, 'Commentaire', E.Comment, 16);
  S := '';
  If SRL(Ic[I].D + 50) <> 0 Then S := SGetZ(SRL(Ic[I].D + 50), 200);
  AStrG(A, Wi, 110, 106, 290, 'Outil par d'#233'faut', S, 17);
  S := '';
  K := SRL(Ic[I].D + 54);
  If K <> 0 Then
    While (SRL(K) <> 0) And (Length(S) < 200) Do
    Begin
      If S <> '' Then S := S + ' ; ';
      S := S + SGetZ(SRL(K), 80);
      K := K + 4;
    End;
  AStrG(A, Wi, 110, 124, 290, 'Types d''outil', S, 18);
  ABtn(A, Wi, 8, WIh(Wi) - 20, 100, 'Enregistrer', 1);
  ABtn(A, Wi, WIw(Wi) - 108, WIh(Wi) - 20, 100, 'Annuler', 2);
  AGadsDone(A, Wi);
End;

Procedure InfoEvent(A, Cls, Code, IAdr : LongInt);
Var Pr, D, Arr, N, K : LongInt; S, T : String;
Begin
  If Cls = IDCMP_CLOSEWINDOW Then Begin AppFree(A); Exit; End;
  If Cls <> IDCMP_GADGETUP Then Exit;
  Case SRW(IAdr + 38) Of
    1 : Begin
          Pr := 0;
          If GVal(Ap[A].G[10]) <> 0 Then Pr := Pr Or $40;
          If GVal(Ap[A].G[11]) <> 0 Then Pr := Pr Or $10;
          If GVal(Ap[A].G[12]) = 0 Then Pr := Pr Or 8;
          If GVal(Ap[A].G[13]) = 0 Then Pr := Pr Or 4;
          If GVal(Ap[A].G[14]) = 0 Then Pr := Pr Or 2;
          If GVal(Ap[A].G[15]) = 0 Then Pr := Pr Or 1;
          If VSetProt(Ap[A].Path, Pr) Then ;
          If VSetComment(Ap[A].Path, GStr(Ap[A].G[16])) Then ;
          D := IconLoad(Ap[A].Path);
          If D <> 0 Then
          Begin
            SWL(D + 50, NewStr(GStr(Ap[A].G[17])));
            S := GStr(Ap[A].G[18]);
            Arr := AllocMemX(4 * 33, MEMF_PUBLIC Or MEMF_CLEAR);
            N := 0;
            While (S <> '') And (N < 32) Do
            Begin
              K := Pos(';', S);
              If K = 0 Then Begin T := S; S := ''; End Else Begin T := Copy(S, 1, K - 1); S := Copy(S, K + 1, 255); End;
              T := Trim(T);
              If T <> '' Then Begin SWL(Arr + N * 4, NewStr(T)); Inc(N); End;
            End;
            SWL(D + 54, Arr);
            If IconWrite(Ap[A].Path, D) Then ;
          End;
          AppFree(A);
        End;
    2 : AppFree(A);
  End;
End;
{ ==================================================================== }
{ AmigaShell : interpreteur de commandes de l'hote                      }
{ ==================================================================== }
{ Chaque Shell est une entree Ap[] (AK_SHELL) et une console CON:. Il
  lit une ligne quand la console en a une (AppsTick), la developpe
  (variables $nom, alias, redirections > >> <), puis :
  - execute lui-meme les commandes qui touchent l'etat du Shell (CD,
    EndCLI, Execute, If/Else/EndIf, Skip/Lab, Quit, FailAt, Wait, Ask,
    Prompt, Alias, Run, NewShell, Why, History, Stack, Cls) ;
  - appelle BuiltinCmd pour les autres commandes du tiroir C ;
  - lance les programmes integres (ToolRun) ;
  - charge un vrai programme HUNK du 68000 dans un processus CLI dont
    l'entree et la sortie sont la console : le Shell attend sa fin
    (ChildDone) avant d'afficher l'invite.
  Un Shell sans console (Mode 1) execute S:Startup-Sequence au
  demarrage. Les scripts (Execute) ont leur pile : 4 niveaux, avec les
  arguments de .KEY et les directives .BRA .KET .DOL .DEF. }

Const
  SM_CON = 0; SM_BACK = 1; SM_ONCE = 2;
  MaxLvl2 = 4;
  MaxAlias = 32;

Type
  TSkKeyArr = Array[1..MaxApp, 1..MaxLvl2, 0..7] Of String[24];
  PSkKeyArr = ^TSkKeyArr;
  TSkValArr = Array[1..MaxApp, 1..MaxLvl2, 0..7] Of String[100];
  PSkValArr = ^TSkValArr;

Var
  ShNum, ShMode, ShFail, ShRc, ShRes2, ShFh, ShChild, ShStack, ShWaitT : Array[1..MaxApp] Of LongInt;
  ShDir : Array[1..MaxApp] Of String[160];
  ShPrompt : Array[1..MaxApp] Of String[60];
  ShNeedPr, ShOut0 : Array[1..MaxApp] Of Boolean;
  ShLastCmd : Array[1..MaxApp] Of String[60];
  { pile des scripts }
  SkN : Array[1..MaxApp] Of LongInt;
  SkBuf : Array[1..MaxApp, 1..MaxLvl2] Of PBytes;
  SkLen, SkPos, SkIfD, SkSkip : Array[1..MaxApp, 1..MaxLvl2] Of LongInt;
  SkLab : Array[1..MaxApp, 1..MaxLvl2] Of String[40];
  SkKeyN : Array[1..MaxApp, 1..MaxLvl2] Of LongInt;
  SkKey : PSkKeyArr;
  SkVal : PSkValArr;
  SkBra, SkKet, SkDol : Array[1..MaxApp, 1..MaxLvl2] Of Char;
  { alias, chemins de recherche }
  AlName : Array[0..MaxAlias - 1] Of String[24];
  AlVal : Array[0..MaxAlias - 1] Of String[160];
  AlN : LongInt;
  PathL : Array[0..15] Of String[120];
  PathN : LongInt;
  CliCount : LongInt;
  ShCur : LongInt;                       { Shell qui execute une commande integree }
  ShA : TArgs;                           { arguments des commandes du Shell }

Procedure ShellPut(A : LongInt; S : String);
Begin
  If ShFh[A] <> 0 Then WriteS(ShFh[A], S);
End;

Function ShCon(A : LongInt) : LongInt;
Begin
  ShCon := Ap[A].C;
End;

Function ShPromptStr(A : LongInt) : String;
Var S, P : String; I : LongInt;
Begin
  S := ''; P := ShPrompt[A]; I := 1;
  While I <= Length(P) Do
  Begin
    If (P[I] = '%') And (I < Length(P)) Then
    Begin
      Inc(I);
      Case UpCase(P[I]) Of
        'N' : S := S + IStr(ShNum[A]);
        'S' : S := S + AmigaPath(ShDir[A]);
        'R' : S := S + IStr(ShRc[A]);
        '%' : S := S + '%';
      Else
        S := S + '%' + P[I];
      End;
    End
    Else S := S + P[I];
    Inc(I);
  End;
  ShPromptStr := S;
End;

Procedure ShPromptOut(A : LongInt);
Begin
  If ShMode[A] <> SM_CON Then Exit;
  ShellPut(A, ShPromptStr(A));
  ShNeedPr[A] := False;
End;

{ ---------------------------------------------------------- scripts }

Procedure SkPop(A : LongInt);
Var L : LongInt;
Begin
  L := SkN[A];
  If L < 1 Then Exit;
  If SkBuf[A, L] <> Nil Then BigFree(SkBuf[A, L], SkLen[A, L] + 16);
  SkBuf[A, L] := Nil;
  Dec(SkN[A]);
End;

Procedure SkAbortAll(A : LongInt);
Begin
  While SkN[A] > 0 Do SkPop(A);
End;

{ ligne suivante du script du niveau le plus haut ; False : fin }
Function SkNext(A : LongInt; Var S : String) : Boolean;
Var L, P : LongInt; B : PBytes;
Begin
  SkNext := False;
  S := '';
  L := SkN[A];
  If L < 1 Then Exit;
  B := SkBuf[A, L];
  P := SkPos[A, L];
  If P >= SkLen[A, L] Then Exit;
  While (P < SkLen[A, L]) And (B^[P] <> 10) Do
  Begin
    If (B^[P] <> 13) And (Length(S) < 255) Then S := S + Chr(B^[P]);
    Inc(P);
  End;
  SkPos[A, L] := P + 1;
  SkNext := True;
End;

{ <cle>, <cle$defaut> : arguments du script }
Function SkSubst(A : LongInt; S : String) : String;
Var L, I, J, K : LongInt; R, Nm, Df : String; Br, Kt, Dl : Char; Found : Boolean;
Begin
  L := SkN[A];
  SkSubst := S;
  If L < 1 Then Exit;
  Br := SkBra[A, L]; Kt := SkKet[A, L]; Dl := SkDol[A, L];
  R := ''; I := 1;
  While I <= Length(S) Do
  Begin
    If S[I] = Br Then
    Begin
      J := I + 1;
      While (J <= Length(S)) And (S[J] <> Kt) Do Inc(J);
      If J > Length(S) Then
      Begin
        R := R + Copy(S, I, 255);
        Break;
      End;
      Nm := Copy(S, I + 1, J - I - 1);
      Df := '';
      K := Pos(Dl, Nm);
      If K = 0 Then K := Pos('|', Nm);
      If K > 0 Then
      Begin
        Df := Copy(Nm, K + 1, 255);
        Nm := Copy(Nm, 1, K - 1);
      End;
      Found := False;
      For K := 0 To SkKeyN[A, L] - 1 Do
        If UpStr(SkKey^[A, L, K]) = UpStr(Nm) Then
        Begin
          If SkVal^[A, L, K] <> '' Then R := R + SkVal^[A, L, K] Else R := R + Df;
          Found := True;
        End;
      If Not Found Then
      Begin
        If (Nm <> '') And (Pos(' ', Nm) = 0) And (Pos(':', Nm) = 0) Then R := R + Df
        Else R := R + Copy(S, I, J - I + 1);
      End;
      I := J + 1;
    End
    Else
    Begin
      R := R + S[I];
      Inc(I);
    End;
  End;
  SkSubst := R;
End;

{ lance un script : True si charge }
Function SkPush(A : LongInt; Path, Args : String) : Boolean;
Var L, I, K, P : LongInt; B : PBytes; Len : LongInt; Tpl, Ln, U : String; Ok : Boolean;
Begin
  SkPush := False;
  If SkN[A] >= MaxLvl2 Then Exit;
  If Not VLoad(Path, B, Len) Then Exit;
  Inc(SkN[A]);
  L := SkN[A];
  SkBuf[A, L] := B; SkLen[A, L] := Len; SkPos[A, L] := 0;
  SkIfD[A, L] := 0; SkSkip[A, L] := 0; SkLab[A, L] := '';
  SkKeyN[A, L] := 0;
  SkBra[A, L] := '<'; SkKet[A, L] := '>'; SkDol[A, L] := '$';
  { directives en tete }
  Tpl := '';
  P := 0;
  While P < Len Do
  Begin
    Ln := '';
    While (P < Len) And (B^[P] <> 10) Do
    Begin
      If (B^[P] <> 13) And (Length(Ln) < 250) Then Ln := Ln + Chr(B^[P]);
      Inc(P);
    End;
    Inc(P);
    Ln := Trim(Ln);
    If (Ln = '') Or (Ln[1] = ';') Then Continue;
    If Ln[1] <> '.' Then Break;
    K := Pos(' ', Ln);
    If K = 0 Then K := Length(Ln) + 1;
    U := UpStr(Copy(Ln, 1, K - 1));
    If (U = '.KEY') Or (U = '.K') Then Tpl := Trim(Copy(Ln, K + 1, 255))
    Else If (U = '.BRA') And (K < Length(Ln)) Then SkBra[A, L] := Trim(Copy(Ln, K + 1, 9))[1]
    Else If (U = '.KET') And (K < Length(Ln)) Then SkKet[A, L] := Trim(Copy(Ln, K + 1, 9))[1]
    Else If ((U = '.DOL') Or (U = '.DOLLAR')) And (K < Length(Ln)) Then SkDol[A, L] := Trim(Copy(Ln, K + 1, 9))[1];
  End;
  Ok := True;
  If Tpl <> '' Then
  Begin
    If ArgParse(Tpl, Args, ShA) <> 0 Then
    Begin
      ShellPut(A, 'Execute : arguments incorrects pour le mod'#232'le ' + Tpl + Chr(10));
      Ok := False;
    End
    Else
      For I := 0 To ShA.N - 1 Do
        If I < 8 Then
        Begin
          SkKey^[A, L, I] := ShA.Key[I];
          K := Pos('=', SkKey^[A, L, I]);
          If K > 0 Then SkKey^[A, L, I] := Copy(SkKey^[A, L, I], 1, K - 1);
          If (Pos('/M', ShA.Fl[I]) > 0) And (ShA.MCount[I] > 0) Then
          Begin
            SkVal^[A, L, I] := '';
            For K := ShA.MFirst[I] To ShA.MFirst[I] + ShA.MCount[I] - 1 Do
            Begin
              If SkVal^[A, L, I] <> '' Then SkVal^[A, L, I] := SkVal^[A, L, I] + ' ';
              SkVal^[A, L, I] := SkVal^[A, L, I] + ShA.Multi[K];
            End;
          End
          Else If (Pos('/S', ShA.Fl[I]) > 0) And ShA.Has[I] Then SkVal^[A, L, I] := SkKey^[A, L, I]
          Else SkVal^[A, L, I] := ShA.Str[I];
          SkKeyN[A, L] := I + 1;
        End;
  End;
  If Not Ok Then
  Begin
    SkPop(A);
    Exit;
  End;
  SkPush := True;
End;

{ ---------------------------------------------------------- developpement }

{ $nom et $(accolade)nom : variables locales puis globales }
Function ShVars(S : String) : String;
Var R, Nm, V : String; I, J : LongInt; Q : Boolean;
Begin
  If Pos('$', S) = 0 Then
  Begin
    ShVars := S;
    Exit;
  End;
  R := ''; I := 1; Q := False;
  While I <= Length(S) Do
  Begin
    If (S[I] = '*') And (I < Length(S)) Then
    Begin
      R := R + S[I] + S[I + 1];
      Inc(I, 2);
      Continue;
    End;
    If (S[I] = '$') And (I < Length(S)) Then
    Begin
      J := I + 1;
      If S[J] = '{' Then
      Begin
        While (J <= Length(S)) And (S[J] <> '}') Do Inc(J);
        Nm := Copy(S, I + 2, J - I - 2);
        Inc(J);
      End
      Else
      Begin
        While (J <= Length(S)) And (UpCase(S[J]) In ['A'..'Z', '0'..'9', '_', '.']) Do Inc(J);
        Nm := Copy(S, I + 1, J - I - 1);
      End;
      If (Nm <> '') And GetVarS(Nm, V) Then
      Begin
        R := R + V;
        I := J;
        Continue;
      End;
    End;
    R := R + S[I];
    Inc(I);
  End;
  If Q Then ;
  ShVars := Copy(R, 1, 255);
End;

{ commentaire ";" hors des guillemets }
Function ShStripComment(S : String) : String;
Var I : LongInt; Q : Boolean;
Begin
  Q := False;
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '"' Then Q := Not Q;
    If (S[I] = ';') And Not Q Then
    Begin
      ShStripComment := Trim(Copy(S, 1, I - 1));
      Exit;
    End;
  End;
  ShStripComment := Trim(S);
End;

Function AliasFind(N : String) : LongInt;
Var I : LongInt;
Begin
  AliasFind := -1;
  For I := 0 To AlN - 1 Do
    If UpStr(AlName[I]) = UpStr(N) Then
    Begin
      AliasFind := I;
      Exit;
    End;
End;

Procedure AliasSet(N, V : String);
Var I : LongInt;
Begin
  I := AliasFind(N);
  If V = '' Then
  Begin
    If I >= 0 Then
    Begin
      AlName[I] := AlName[AlN - 1]; AlVal[I] := AlVal[AlN - 1];
      Dec(AlN);
    End;
    Exit;
  End;
  If I < 0 Then
  Begin
    If AlN >= MaxAlias Then Exit;
    I := AlN; Inc(AlN);
  End;
  AlName[I] := N; AlVal[I] := V;
End;

{ premier mot et reste }
Procedure SplitCmd(L : String; Var Cmd, Rest : String);
Var K : LongInt;
Begin
  L := Trim(L);
  If (L <> '') And (L[1] = '"') Then
  Begin
    K := Pos('"', Copy(L, 2, 255));
    If K = 0 Then K := Length(L);
    Cmd := Copy(L, 2, K - 1);
    Rest := Trim(Copy(L, K + 2, 255));
    Exit;
  End;
  K := 1;
  While (K <= Length(L)) And (L[K] <> ' ') And (L[K] <> #9) Do Inc(K);
  Cmd := Copy(L, 1, K - 1);
  Rest := Trim(Copy(L, K + 1, 255));
End;

{ recherche d'une commande : repertoire courant, chemins, C: }
Function ShFind(A : LongInt; Cmd : String; Var Path : String; Var E : TEnt) : Boolean;
Var I : LongInt; P : String;
Begin
  ShFind := False;
  If Cmd = '' Then Exit;
  If (Pos(':', Cmd) > 0) Or (Pos('/', Cmd) > 0) Then
  Begin
    P := Resolve(Cmd, ShDir[A]);
    If (P <> '') And VStat(P, E) Then
    Begin
      Path := P;
      ShFind := True;
    End;
    Exit;
  End;
  P := Resolve(Cmd, ShDir[A]);
  If (P <> '') And VStat(P, E) And Not E.IsDir Then
  Begin
    Path := P; ShFind := True;
    Exit;
  End;
  For I := 0 To PathN - 1 Do
  Begin
    P := Resolve(JoinPath(PathL[I], Cmd), ShDir[A]);
    If (P <> '') And VStat(P, E) And Not E.IsDir Then
    Begin
      Path := P; ShFind := True;
      Exit;
    End;
  End;
  P := Resolve('C:' + Cmd, ShDir[A]);
  If (P <> '') And VStat(P, E) And Not E.IsDir Then
  Begin
    Path := P; ShFind := True;
    Exit;
  End;
  { un tiroir du repertoire courant (CD implicite) }
  P := Resolve(Cmd, ShDir[A]);
  If (P <> '') And VStat(P, E) Then
  Begin
    Path := P; ShFind := True;
  End;
End;

{ ---------------------------------------------------------- commandes internes }

Procedure ShFinish(A : LongInt); Forward;

Function ShIf(A : LongInt; Args : String) : Boolean;
Var Neg, R : Boolean; I, X, Y : LongInt; E : TEnt; Op, L, Rt : String; Code : Integer; Va : Boolean;
Begin
  Tokenize(Args);
  Neg := False; R := False; Va := False;
  Op := ''; L := ''; Rt := '';
  I := 0;
  While I < TokN Do
  Begin
    If TokQ[I] Then
    Begin
      If Op = '' Then L := Tok[I] Else Rt := Tok[I];
    End
    Else If UpStr(Tok[I]) = 'NOT' Then Neg := True
    Else If UpStr(Tok[I]) = 'WARN' Then R := ShRc[A] >= 5
    Else If UpStr(Tok[I]) = 'ERROR' Then R := ShRc[A] >= 10
    Else If UpStr(Tok[I]) = 'FAIL' Then R := ShRc[A] >= 20
    Else If UpStr(Tok[I]) = 'VAL' Then Va := True
    Else If UpStr(Tok[I]) = 'EXISTS' Then
    Begin
      Inc(I);
      If I < TokN Then R := VStat(Resolve(Tok[I], ShDir[A]), E);
      Op := 'X';
    End
    Else If (UpStr(Tok[I]) = 'EQ') Or (UpStr(Tok[I]) = 'GT') Or (UpStr(Tok[I]) = 'GE') Then Op := UpStr(Tok[I])
    Else If Op = '' Then L := Tok[I]
    Else Rt := Tok[I];
    Inc(I);
  End;
  If (Op = 'EQ') Or (Op = 'GT') Or (Op = 'GE') Then
  Begin
    Val(L, X, Code);
    If Code <> 0 Then Va := Va And False;
    Val(Rt, Y, Code);
    If Va Or ((Code = 0) And (L <> '') And (L[1] In ['0'..'9', '-'])) Then
    Begin
      Val(L, X, Code); Val(Rt, Y, Code);
      If Op = 'EQ' Then R := X = Y Else If Op = 'GT' Then R := X > Y Else R := X >= Y;
    End
    Else
    Begin
      L := UpStr(L); Rt := UpStr(Rt);
      If Op = 'EQ' Then R := L = Rt Else If Op = 'GT' Then R := L > Rt Else R := L >= Rt;
    End;
  End;
  ShIf := R Xor Neg;
End;

{ CD : change le repertoire du Shell }
Function ShCd(A : LongInt; Args : String) : LongInt;
Var P : String; E : TEnt;
Begin
  ShCd := 0;
  Args := Trim(Args);
  If (Args <> '') And (Args[1] = '"') Then Args := Copy(Args, 2, Length(Args) - 2);
  If Args = '' Then
  Begin
    ShellPut(A, AmigaPath(ShDir[A]) + Chr(10));
    Exit;
  End;
  P := Resolve(Args, ShDir[A]);
  If (P = '') Or Not VStat(P, E) Then
  Begin
    ShellPut(A, 'Impossible de trouver ' + Args + Chr(10));
    ShRes2[A] := 205;
    ShCd := 20;
    Exit;
  End;
  If Not E.IsDir Then
  Begin
    ShellPut(A, Args + ' n''est pas un r'#233'pertoire' + Chr(10));
    ShRes2[A] := 212;
    ShCd := 10;
    Exit;
  End;
  ShDir[A] := P;
End;

{ ---------------------------------------------------------- lancement }

Function ShRunHunk(A : LongInt; Path, Cmd, Args : String; Fin, Fout : LongInt; CloseIn, CloseOut, Detach : Boolean) : Boolean;
Var Seg, P, T : LongInt; Pa : TProcArgs;
Begin
  ShRunHunk := False;
  Seg := LoadSegX(Path);
  If Seg = 0 Then
  Begin
    ShellPut(A, Cmd + ' : ' + FaultS(121) + Chr(10));
    ShRc[A] := 20; ShRes2[A] := 121;
    Exit;
  End;
  ProcDefaults(Pa);
  Pa.Name := BaseName(Path); Pa.Seg := Seg; Pa.FreeSeg := True;
  Pa.Fin := Fin; Pa.Fout := Fout; Pa.Ferr := Fout;
  Pa.CloseIn := CloseIn; Pa.CloseOut := CloseOut;
  Pa.Cli := True; Pa.Args := Args;
  HostActive := True; HostCur := ShDir[A];
  Pa.Dir := LockNew(ShDir[A], -2);
  Pa.HomeDir := LockNew(ParentPath(Path), -2);
  Pa.ConPort := ConPortOf(ShCon(A));
  Pa.Stack := MaxL(ShStack[A], 8192);
  If Detach Then Begin Pa.Owner := 4; Pa.OwnerId := A; End
  Else Begin Pa.Owner := 1; Pa.OwnerId := A; End;
  P := MakeProcess(Pa);
  HostActive := False;
  If P = 0 Then
  Begin
    ShellPut(A, Cmd + ' : ' + FaultS(103) + Chr(10));
    ShRc[A] := 20;
    Exit;
  End;
  T := TaskOf(P);
  If Not Detach Then
  Begin
    ShChild[A] := T;
    Ap[A].St := 1;
    If ShCon(A) > 0 Then Cn[ShCon(A)].Task := T;
  End;
  ShRunHunk := True;
End;

Procedure ShLine(A : LongInt; Line : String); Forward;

{ commande avec redirections ; Fin/Fout de la commande }
Procedure ShExec(A : LongInt; Cmd, Args : String);
Var Path, U, Rest, W, RIn, ROut : String; E : TEnt; Id, Fin, Fout, K, I, Rc : LongInt; App2, Q : Boolean;
Begin
  { redirections dans les arguments (hors guillemets) }
  RIn := ''; ROut := ''; App2 := False;
  Rest := ''; Q := False; I := 1;
  While I <= Length(Args) Do
  Begin
    If Args[I] = '"' Then Q := Not Q;
    If Not Q And ((Args[I] = '>') Or (Args[I] = '<')) And ((I = 1) Or (Args[I - 1] = ' ')) Then
    Begin
      W := Args[I];
      Inc(I);
      If (W = '>') And (I <= Length(Args)) And (Args[I] = '>') Then Begin App2 := True; Inc(I); End;
      K := I;
      While (I <= Length(Args)) And (Args[I] <> ' ') Do Inc(I);
      If W = '>' Then ROut := Copy(Args, K, I - K) Else RIn := Copy(Args, K, I - K);
      Continue;
    End;
    Rest := Rest + Args[I];
    Inc(I);
  End;
  Args := Trim(Rest);
  { la commande elle-meme peut etre une redirection : "> fichier cmd" }
  ShLastCmd[A] := Copy(Cmd, 1, 60);
  ShRes2[A] := 0;
  If Not ShFind(A, Cmd, Path, E) Then
  Begin
    ShellPut(A, Cmd + ' : commande introuvable' + Chr(10));
    ShRc[A] := 10; ShRes2[A] := 205;
    Exit;
  End;
  { tiroir : CD implicite }
  If E.IsDir Then
  Begin
    If Args = '' Then ShDir[A] := Path
    Else
    Begin
      ShellPut(A, Cmd + ' : ' + FaultS(212) + Chr(10));
      ShRc[A] := 10;
    End;
    Exit;
  End;
  U := UpStr(BaseName(Cmd));
  Id := 0;
  If E.Kind = VK_CMD Then Id := E.Id;
  { commandes du Shell }
  Case Id Of
    4 : Begin ShRc[A] := ShCd(A, Args); Exit; End;
    14, 16 : Begin
               If ShMode[A] = SM_CON Then ShellPut(A, 'Fin du processus ' + IStr(ShNum[A]) + Chr(10));
               SkAbortAll(A);
               Ap[A].St := 9;
               Exit;
             End;
    18 : Begin                                          { Execute }
           SplitCmd(Args, W, Rest);
           If W = '' Then
           Begin
             ShellPut(A, 'Execute : argument obligatoire absent' + Chr(10));
             ShRc[A] := 20; Exit;
           End;
           Path := Resolve(W, ShDir[A]);
           If (Path = '') Or Not VStat(Path, E) Then
           Begin
             Path := Resolve('S:' + W, ShDir[A]);
             If (Path = '') Or Not VStat(Path, E) Then
             Begin
               ShellPut(A, 'Execute : impossible d''ouvrir ' + W + Chr(10));
               ShRc[A] := 20; ShRes2[A] := 205;
               Exit;
             End;
           End;
           If Not SkPush(A, Path, Rest) Then ShRc[A] := 20 Else ShRc[A] := 0;
           Exit;
         End;
    54 : Begin                                          { Wait }
           If ArgParse('N/N,SEC=SECS/S,MIN=MINS/S,UNTIL/K', Args, ShA) <> 0 Then
           Begin
             ShellPut(A, 'Wait : arguments incorrects' + Chr(10));
             ShRc[A] := 10; Exit;
           End;
           K := 1;
           If ShA.Has[0] Then K := ShA.Num[0];
           If ShA.Has[2] Then K := K * 60;
           ShWaitT[A] := NowMs + K * 1000;
           Ap[A].St := 2;
           ShRc[A] := 0;
           Exit;
         End;
    58 : Begin                                          { Ask }
           Tokenize(Args);
           If TokN > 0 Then W := Tok[0] Else W := '?';
           ShellPut(A, W + ' ');
           Ap[A].St := 3;
           Exit;
         End;
    34 : Begin                                          { Prompt }
           Tokenize(Args);
           If TokN > 0 Then ShPrompt[A] := Copy(Tok[0], 1, 60) Else ShPrompt[A] := '%N.%S> ';
           ShRc[A] := 0;
           Exit;
         End;
    57 : Begin                                          { Alias }
           SplitCmd(Args, W, Rest);
           If W = '' Then
           Begin
             For I := 0 To AlN - 1 Do ShellPut(A, PadR(AlName[I], 16) + AlVal[I] + Chr(10));
           End
           Else If Rest = '' Then
           Begin
             I := AliasFind(W);
             If I >= 0 Then ShellPut(A, AlVal[I] + Chr(10));
           End
           Else
           Begin
             If (Rest[1] = '"') And (Rest[Length(Rest)] = '"') Then Rest := Copy(Rest, 2, Length(Rest) - 2);
             AliasSet(W, Rest);
           End;
           ShRc[A] := 0;
           Exit;
         End;
    40 : Begin                                          { Run }
           SplitCmd(Args, W, Rest);
           If W = '' Then Begin ShRc[A] := 0; Exit; End;
           Inc(CliCount);
           ShellPut(A, '[CLI ' + IStr(CliCount) + ']' + Chr(10));
           If ShFind(A, W, Path, E) And (E.Kind = VK_HOST) And IsHunkFile(Path) Then
           Begin
             If ShRunHunk(A, Path, W, Rest, OpenX('NIL:', 1005), ShFh[A], True, False, True) Then ;
           End
           Else ShLine(A, Args);
           ShRc[A] := 0;
           Exit;
         End;
    31, 32 : Begin                                      { NewCLI, NewShell }
               HostActive := True; HostCur := ShDir[A];
               ToolRun(40, Args, '');
               HostActive := False;
               ShRc[A] := 0;
               Exit;
             End;
    56 : Begin                                          { Why }
           If ShRes2[A] = 0 Then ShellPut(A, 'La derni'#232're commande n''a pas indiqu'#233' d''erreur.' + Chr(10))
           Else ShellPut(A, 'La derni'#232're commande a '#233'chou'#233' : ' + FaultS(ShRes2[A]) + Chr(10));
           ShRc[A] := 0;
           Exit;
         End;
    62 : Begin                                          { History }
           K := ShCon(A);
           If K > 0 Then
             For I := 0 To Cn[K].HistN - 1 Do ShellPut(A, PadL(IStr(I + 1), 3) + ' ' + Cn[K].Hist[I] + Chr(10));
           ShRc[A] := 0;
           Exit;
         End;
    48 : Begin                                          { Stack }
           Tokenize(Args);
           If TokN > 0 Then ShStack[A] := MaxL(1600, SVal(Tok[0], ShStack[A]))
           Else ShellPut(A, 'Taille actuelle de la pile : ' + IStr(ShStack[A]) + ' octets' + Chr(10));
           ShRc[A] := 0;
           Exit;
         End;
    19 : Begin                                          { FailAt }
           Tokenize(Args);
           If TokN > 0 Then ShFail[A] := SVal(Tok[0], 10)
           Else ShellPut(A, 'Limite d'''#233'chec : ' + IStr(ShFail[A]) + Chr(10));
           ShRc[A] := 0;
           Exit;
         End;
    36 : Begin                                          { Quit }
           { tapee dans le Shell (hors d'un script) : quitte l'Amiga ;
             dans un script : fin du script avec son code de retour }
           If (SkN[A] = 0) And (ShMode[A] = SM_CON) Then
           Begin
             ShellPut(A, 'Fin de l''Amiga...' + Chr(10));
             UserQuit := True;
             ShRc[A] := 0;
             Exit;
           End;
           Tokenize(Args);
           Rc := 0;
           If TokN > 0 Then Rc := SVal(Tok[0], 0);
           If SkN[A] > 0 Then SkPop(A);
           ShRc[A] := Rc;
           Exit;
         End;
    61 : Begin ShellPut(A, Chr(12)); ShRc[A] := 0; Exit; End;
  End;
  { entree, sortie }
  Fin := ShFh[A]; Fout := ShFh[A];
  If ROut <> '' Then
  Begin
    HostActive := True; HostCur := ShDir[A];
    If App2 Then
    Begin
      Fout := OpenX(ROut, 1004);
      If Fout = 0 Then Fout := OpenX(ROut, 1006)
      Else
      Begin
        K := FhIdx(Fout);
        If K > 0 Then If VSeek(K, 0, 1) >= 0 Then ;
      End;
    End
    Else Fout := OpenX(ROut, 1006);
    HostActive := False;
    If Fout = 0 Then
    Begin
      ShellPut(A, 'Impossible d''ouvrir ' + ROut + ' pour la sortie' + Chr(10));
      ShRc[A] := 20;
      Exit;
    End;
  End;
  If RIn <> '' Then
  Begin
    HostActive := True; HostCur := ShDir[A];
    Fin := OpenX(RIn, 1005);
    HostActive := False;
    If Fin = 0 Then
    Begin
      ShellPut(A, 'Impossible d''ouvrir ' + RIn + ' pour l''entr'#233'e' + Chr(10));
      If Fout <> ShFh[A] Then CloseX(Fout);
      ShRc[A] := 20;
      Exit;
    End;
  End;
  If E.Kind = VK_CMD Then
  Begin
    HostActive := True; HostCur := ShDir[A];
    ShCur := A;
    Rc := BuiltinCmd(E.Id, Args, Fin, Fout);
    ShCur := 0;
    HostActive := False;
    ShRc[A] := Rc;
  End
  Else If E.Kind = VK_TOOL Then
  Begin
    { le fichier donne au programme est relatif au repertoire du Shell }
    HostActive := True; HostCur := ShDir[A];
    ToolRun(E.Id, Args, Path);
    HostActive := False;
    ShRc[A] := 0;
  End
  Else If (E.Kind = VK_TEXT) Or ((E.Kind = VK_HOST) Or (E.Kind = VK_MEM)) And Not IsHunkFile(Path) Then
  Begin
    { un script (bit S) s'execute ; un autre fichier n'est pas executable }
    If (E.Prot And $40) <> 0 Then
    Begin
      If SkPush(A, Path, Args) Then ShRc[A] := 0 Else ShRc[A] := 20;
    End
    Else
    Begin
      ShellPut(A, Cmd + ' : ' + FaultS(121) + Chr(10));
      ShRc[A] := 10; ShRes2[A] := 121;
    End;
  End
  Else
  Begin
    { programme du 68000 : la console reste a lui jusqu'a sa fin }
    If ShRunHunk(A, Path, Cmd, Args, Fin, Fout, Fin <> ShFh[A], Fout <> ShFh[A], False) Then
    Begin
      Exit;
    End;
  End;
  If (Fout <> ShFh[A]) And (Fout <> 0) Then CloseX(Fout);
  If (Fin <> ShFh[A]) And (Fin <> 0) Then CloseX(Fin);
  If U = '' Then ;
End;

{ une ligne : controle des scripts, developpement, execution }
Procedure ShLine(A : LongInt; Line : String);
Var Cmd, Args, U : String; L, I : LongInt; E : TEnt; P : String;
Begin
  Line := Trim(Line);
  L := SkN[A];
  If (L > 0) Then Line := SkSubst(A, Line);
  If (Line = '') Or (Line[1] = ';') Then Exit;
  If (L > 0) And (Line[1] = '.') Then Exit;
  SplitCmd(Line, Cmd, Args);
  U := UpStr(BaseName(Cmd));
  If Copy(UpStr(Cmd), 1, 2) = 'C:' Then U := UpStr(Copy(Cmd, 3, 60));
  { controle des scripts }
  If L > 0 Then
  Begin
    If SkLab[A, L] <> '' Then
    Begin
      If (U = 'LAB') And (UpStr(Trim(Args)) = UpStr(SkLab[A, L])) Then SkLab[A, L] := '';
      Exit;
    End;
    If SkSkip[A, L] > 0 Then
    Begin
      If U = 'IF' Then Inc(SkIfD[A, L])
      Else If U = 'ELSE' Then
      Begin
        If SkSkip[A, L] = SkIfD[A, L] Then SkSkip[A, L] := 0;
      End
      Else If U = 'ENDIF' Then
      Begin
        If SkSkip[A, L] = SkIfD[A, L] Then SkSkip[A, L] := 0;
        If SkIfD[A, L] > 0 Then Dec(SkIfD[A, L]);
      End;
      Exit;
    End;
    If U = 'IF' Then
    Begin
      Inc(SkIfD[A, L]);
      If Not ShIf(A, ShVars(Args)) Then SkSkip[A, L] := SkIfD[A, L];
      Exit;
    End;
    If U = 'ELSE' Then
    Begin
      If SkIfD[A, L] > 0 Then SkSkip[A, L] := SkIfD[A, L];
      Exit;
    End;
    If U = 'ENDIF' Then
    Begin
      If SkIfD[A, L] > 0 Then Dec(SkIfD[A, L]);
      Exit;
    End;
    If U = 'LAB' Then Exit;
    If U = 'SKIP' Then
    Begin
      Tokenize(Args);
      SkLab[A, L] := '';
      For I := 0 To TokN - 1 Do
        If UpStr(Tok[I]) = 'BACK' Then SkPos[A, L] := 0
        Else SkLab[A, L] := Copy(Tok[I], 1, 40);
      If SkLab[A, L] = '' Then SkLab[A, L] := #1;
      Exit;
    End;
  End
  Else If (U = 'IF') Or (U = 'ELSE') Or (U = 'ENDIF') Or (U = 'SKIP') Or (U = 'LAB') Then
  Begin
    ShellPut(A, Cmd + ' : seulement dans un script' + Chr(10));
    ShRc[A] := 10;
    Exit;
  End;
  Line := ShStripComment(ShVars(Line));
  If Line = '' Then Exit;
  SplitCmd(Line, Cmd, Args);
  { alias : [] recoit les arguments }
  I := AliasFind(Cmd);
  If I >= 0 Then
  Begin
    P := AlVal[I];
    If Pos('[]', P) > 0 Then
      Line := Copy(P, 1, Pos('[]', P) - 1) + Args + Copy(P, Pos('[]', P) + 2, 255)
    Else Line := P + ' ' + Args;
    SplitCmd(Line, Cmd, Args);
  End;
  { "> fichier commande" : redirection en tete }
  If (Cmd <> '') And ((Cmd[1] = '>') Or (Cmd[1] = '<')) Then
  Begin
    SplitCmd(Args, U, P);
    Args := P + ' ' + Cmd;
    Cmd := U;
  End;
  ShExec(A, Cmd, Args);
  { code de retour : abandon du script au-dela de FailAt }
  If (SkN[A] > 0) And (ShRc[A] >= ShFail[A]) And (Ap[A].St <> 1) Then
  Begin
    ShellPut(A, Cmd + ' a '#233'chou'#233' : code de retour ' + IStr(ShRc[A]) + Chr(10));
    SkAbortAll(A);
  End;
  If E.IsDir Then ;
End;

{ ---------------------------------------------------------- vie du Shell }

{ Mode : SM_CON (fenetre), SM_BACK (sans fenetre), SM_ONCE (une commande) }
Function ShellOpen(Mode : LongInt; Script, Cmd, Spec : String) : LongInt;
Var A, C, V : LongInt;
Begin
  ShellOpen := 0;
  A := AppNew(AK_SHELL);
  If A = 0 Then Exit;
  Inc(CliCount);
  ShNum[A] := CliCount; ShMode[A] := Mode;
  ShFail[A] := 10; ShRc[A] := 0; ShRes2[A] := 0; ShChild[A] := -1; ShStack[A] := 8192;
  ShDir[A] := 'WB:'; ShPrompt[A] := '%N.%S> ';
  ShNeedPr[A] := False; ShLastCmd[A] := '';
  SkN[A] := 0;
  C := 0;
  If Mode = SM_BACK Then ShFh[A] := OpenX('NIL:', 1005)
  Else
  Begin
    If Spec = '' Then Spec := '0/' + IStr(20 + 12 * (ShNum[A] Mod 6)) + '/640/160/AmigaShell/CLOSE';
    C := ConOpen(Spec, False);
    If C <= 0 Then
    Begin
      AppFree(A);
      Exit;
    End;
    Cn[C].App := A;
    Ap[A].Wi := Cn[C].Wi;
    Ap[A].C := C;
    V := VFNew;
    VF[V].Kind := VF_CON; VF[V].Con := C;
    ConRef(C, 1);
    ShFh[A] := FhNew(V, True);
    If Mode = SM_CON Then
      ShellPut(A, 'Nouveau Shell : processus ' + IStr(ShNum[A]) + Chr(10));
  End;
  Ap[A].St := 0;
  If Script <> '' Then If SkPush(A, Script, '') Then ;
  If Cmd <> '' Then ShLine(A, Cmd);
  If (Mode = SM_CON) And (Ap[A].St = 0) And (SkN[A] = 0) Then ShNeedPr[A] := True;
  ShellOpen := A;
End;

Procedure ShFinish(A : LongInt);
Var C : LongInt;
Begin
  If (A < 1) Or Not Ap[A].Used Or (Ap[A].Kind <> AK_SHELL) Then Exit;
  SkAbortAll(A);
  C := Ap[A].C;
  If (C > 0) And Cn[C].Used Then
  Begin
    Cn[C].App := 0;
    Cn[C].Task := -1;
    If ShMode[A] = SM_ONCE Then Cn[C].Wait := Cn[C].CY > 0;
  End;
  If ShFh[A] <> 0 Then CloseX(ShFh[A]);
  ShFh[A] := 0;
  Ap[A].Wi := 0;          { la fenetre appartient a la console }
  Ap[A].C := 0;
  AppFree(A);
End;

{ une trame : ligne de la console ou du script }
Procedure ShTick(A : LongInt);
Var S : String; N, C, T : LongInt;
Begin
  C := Ap[A].C;
  Case Ap[A].St Of
    1 : Begin
          T := ShChild[A];
          If (T < 0) Or (Tk[T].State = TK_FREE) Then Ap[A].St := 0
          Else Exit;
        End;
    2 : Begin
          If NowMs < ShWaitT[A] Then Exit;
          Ap[A].St := 0;
        End;
    3 : Begin
          If (C = 0) Or Not ConLineReady(C) Then Exit;
          S := UpStr(Trim(ConGetLine(C)));
          If (S <> '') And ((S[1] = 'O') Or (S[1] = 'Y')) Then ShRc[A] := 5 Else ShRc[A] := 0;
          Ap[A].St := 0;
        End;
    9 : Begin
          ShFinish(A);
          Exit;
        End;
  End;
  N := 0;
  While (Ap[A].St = 0) And (N < 40) Do
  Begin
    Inc(N);
    If SkN[A] > 0 Then
    Begin
      If Not SkNext(A, S) Then
      Begin
        If SkLab[A, SkN[A]] <> '' Then
        Begin
          ShellPut(A, 'Skip : '#233'tiquette introuvable' + Chr(10));
          ShRc[A] := 10;
        End;
        SkPop(A);
        If (SkN[A] = 0) And (ShMode[A] <> SM_CON) Then Ap[A].St := 9;
        If (SkN[A] = 0) And (ShMode[A] = SM_CON) Then ShNeedPr[A] := True;
        Continue;
      End;
      ShLine(A, S);
      Continue;
    End;
    If ShMode[A] <> SM_CON Then
    Begin
      Ap[A].St := 9;
      Break;
    End;
    If ShNeedPr[A] Then ShPromptOut(A);
    If (C = 0) Or Not ConLineReady(C) Then Break;
    If Cn[C].Eof Then
    Begin
      Cn[C].Eof := False;
      ShellPut(A, 'EndCLI' + Chr(10));
      Ap[A].St := 9;
      Break;
    End;
    S := ConGetLine(C);
    ShLine(A, S);
    ShNeedPr[A] := True;
    Break;
  End;
  If Ap[A].St = 9 Then ShFinish(A);
End;

{ fin d'un programme lance par le Shell }
Procedure ShChildDone(A, Code : LongInt);
Begin
  If (A < 1) Or (A > MaxApp) Or Not Ap[A].Used Or (Ap[A].Kind <> AK_SHELL) Then Exit;
  If Ap[A].St <> 1 Then Exit;
  ShRc[A] := Code;
  ShChild[A] := -1;
  If Ap[A].C > 0 Then Cn[Ap[A].C].Task := -1;
  Ap[A].St := 0;
  If (SkN[A] > 0) And (Code >= ShFail[A]) Then
  Begin
    ShellPut(A, ShLastCmd[A] + ' a '#233'chou'#233' : code de retour ' + IStr(Code) + Chr(10));
    SkAbortAll(A);
  End;
  If ShMode[A] = SM_CON Then ShNeedPr[A] := True;
  If (SkN[A] = 0) And (ShMode[A] <> SM_CON) Then Ap[A].St := 9;
End;

{ evenements de la fenetre du Shell (fermeture, Ctrl-C) }
Procedure ShEvent(A, Cls, Code : LongInt);
Begin
  If Cls = IDCMP_CLOSEWINDOW Then
  Begin
    If Ap[A].St = 1 Then Exit;
    SkAbortAll(A);
    Ap[A].St := 9;
    ShFinish(A);
    Exit;
  End;
  If Cls = $7FFF0002 Then
  Begin
    If (Code = 3) Or (Code = 4) Then
    Begin
      If SkN[A] > 0 Then
      Begin
        ShellPut(A, Chr(10) + '***Interruption' + Chr(10));
        SkAbortAll(A);
        ShRc[A] := 20;
        If ShMode[A] = SM_CON Then ShNeedPr[A] := True;
      End;
      If Ap[A].St = 2 Then
      Begin
        Ap[A].St := 0;
        ShNeedPr[A] := True;
      End;
    End;
  End;
End;

{ fenetre de sortie d'une commande du Workbench ("Executer une commande", IconX) }
Procedure ShellCmdWindow(Cmd : String; Wait : Boolean);
Var A : LongInt;
Begin
  A := ShellOpen(SM_ONCE, '', '', '0/40/640/120/Sortie de la commande/CLOSE');
  If A = 0 Then Exit;
  If Wait Then ;
  ShLine(A, Cmd);
  If (Ap[A].St = 0) And (SkN[A] = 0) Then Ap[A].St := 9;
End;

{ demarrage : S:Startup-Sequence dans un Shell sans fenetre }
Procedure BootShells;
Begin
  AlN := 0; PathN := 0; CliCount := 0;
  PrefsDefaults;
  PrefsLoad;
  If ShellOpen(SM_BACK, 'WB:S/Startup-Sequence', '', '') = 0 Then WbOpenReq;
End;
{ ==================================================================== }
{ Commandes du tiroir C (BuiltinCmd)                                    }
{ ==================================================================== }
{ Chaque commande du tiroir C est ecrite ici en Pascal ; ses arguments
  suivent le modele de ReadArgs de l'Amiga (ArgParse), ses messages
  sont en francais. BuiltinCmd est appele par le Shell de l'hote (avec
  HostActive : CurDir est le repertoire du Shell) ou par un processus du
  68000 qui a charge la commande (LoadSeg de C:Dir...). Le resultat est
  le code de retour (0, 5, 10, 20). }

Function AsmCmd(Args : String; Fin, Fout : LongInt) : LongInt; Forward;

Type
  TSortArr = Array[0..1499] Of String[200];
  PSortArr = ^TSortArr;

Var
  BOut, BIn : LongInt;
  BA : TArgs;
  BName : String[30];
  CpN : LongInt;                          { fichiers copies }
  SortL : PSortArr;

Procedure Pr(S : String);
Begin
  WriteS(BOut, S);
End;

Procedure Prn(S : String);
Begin
  WriteS(BOut, S + Chr(10));
End;

Function BErr(Code : LongInt) : LongInt;
Begin
  Prn(BName + ' : ' + FaultS(Code));
  SetIoErr(Code);
  BErr := 10;
  If Code >= 200 Then BErr := 20;
  If (Code = 205) Or (Code = 204) Then BErr := 20;
End;

Function BArgs(Tpl, Args : String) : Boolean;
Var R : LongInt;
Begin
  BArgs := False;
  If Trim(Args) = '?' Then
  Begin
    Prn(Tpl);
    Exit;
  End;
  R := ArgParse(Tpl, Args, BA);
  If R <> 0 Then
  Begin
    Prn(BName + ' : ' + FaultS(R));
    SetIoErr(R);
    Exit;
  End;
  BArgs := True;
End;

Function BMulti(K, I : LongInt) : String;
Begin
  BMulti := BA.Multi[BA.MFirst[K] + I];
End;

Const
  JourNoms : Array[0..6] Of String[8] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');

Function ProtStr(P : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (P And $80) <> 0 Then S := S + 'h' Else S := S + '-';
  If (P And $40) <> 0 Then S := S + 's' Else S := S + '-';
  If (P And $20) <> 0 Then S := S + 'p' Else S := S + '-';
  If (P And $10) <> 0 Then S := S + 'a' Else S := S + '-';
  If (P And 8) = 0 Then S := S + 'r' Else S := S + '-';
  If (P And 4) = 0 Then S := S + 'w' Else S := S + '-';
  If (P And 2) = 0 Then S := S + 'e' Else S := S + '-';
  If (P And 1) = 0 Then S := S + 'd' Else S := S + '-';
  ProtStr := S;
End;

Function TrimRight(S : String) : String;
Begin
  While (S <> '') And (S[Length(S)] = ' ') Do S := Copy(S, 1, Length(S) - 1);
  TrimRight := S;
End;

Function NowDays : LongInt;
Var D, M, T : LongInt;
Begin
  NowStamp(D, M, T);
  NowDays := D;
End;

Function DayDate(Days : LongInt) : String;
Begin
  If Days = NowDays Then DayDate := 'aujourd''hui' Else If Days = NowDays - 1 Then DayDate := 'hier'
  Else DayDate := DateStr(Days);
End;

{ chemin d'un argument (repertoire courant du Shell ou du processus) }
Function BPath(N : String) : String;
Begin
  BPath := Resolve(N, CurDir);
End;

{ ---------------------------------------------------------- liste des noms (motifs) }

Var
  MatN : LongInt;
  MatP : Array[0..299] Of String[160];

{ ajoute les objets qui correspondent a un nom (avec ou sans motif) }
Function MatAdd(N : String) : Boolean;
Var P, Dir, Pat : String; I : LongInt; E : TEnt;
Begin
  MatAdd := False;
  If Not HasWild(BaseName(N)) Then
  Begin
    P := BPath(N);
    If (P <> '') And VStat(P, E) Then
    Begin
      If MatN < 300 Then Begin MatP[MatN] := P; Inc(MatN); End;
      MatAdd := True;
    End;
    Exit;
  End;
  Pat := BaseName(N);
  Dir := Copy(N, 1, Length(N) - Length(Pat));
  If (Dir <> '') And (Dir[Length(Dir)] = '/') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
  P := BPath(Dir);
  If (P = '') Or Not VList(P) Then Exit;
  For I := 0 To EntN - 1 Do
    If WildMatch(Pat, Ent^[I].Name) And (MatN < 300) Then
    Begin
      MatP[MatN] := JoinPath(P, Ent^[I].Name);
      Inc(MatN);
      MatAdd := True;
    End;
End;

{ ---------------------------------------------------------- Dir, List }

Procedure DirOne(P : String; Opt, Indent : LongInt);
Var I, J, N, K : LongInt; Ds, Fs : Array[0..199] Of String[60]; Nd, Nf : LongInt; S : String;
Begin
  If Not VList(P) Then Exit;
  Nd := 0; Nf := 0;
  For I := 0 To EntN - 1 Do
    If Ent^[I].IsDir Then Begin If Nd < 200 Then Begin Ds[Nd] := Ent^[I].Name; Inc(Nd); End; End
    Else If Nf < 200 Then Begin Fs[Nf] := Ent^[I].Name; Inc(Nf); End;
  { tri alphabetique }
  For I := 1 To Nd - 1 Do
  Begin
    S := Ds[I]; J := I - 1;
    While (J >= 0) And (UpStr(Ds[J]) > UpStr(S)) Do Begin Ds[J + 1] := Ds[J]; Dec(J); End;
    Ds[J + 1] := S;
  End;
  For I := 1 To Nf - 1 Do
  Begin
    S := Fs[I]; J := I - 1;
    While (J >= 0) And (UpStr(Fs[J]) > UpStr(S)) Do Begin Fs[J + 1] := Fs[J]; Dec(J); End;
    Fs[J + 1] := S;
  End;
  If (Opt And 2) = 0 Then
    For I := 0 To Nd - 1 Do
    Begin
      Prn(PadR('', Indent) + '     ' + Ds[I] + ' (r'#233'p)');
      If (Opt And 1) <> 0 Then DirOne(JoinPath(P, Ds[I]), Opt, Indent + 5);
    End;
  If (Opt And 4) = 0 Then
  Begin
    N := (Nf + 1) Div 2;
    For K := 0 To N - 1 Do
    Begin
      S := PadR('', Indent) + '  ' + PadR(Fs[K], 32);
      If K + N < Nf Then S := S + Fs[K + N];
      Prn(TrimRight(S));
    End;
  End;
End;

Function CmdDir(Args : String) : LongInt;
Var P : String; Opt : LongInt; E : TEnt;
Begin
  CmdDir := 0;
  If Not BArgs('DIR,OPT/K,ALL/S,DIRS/S,FILES/S,INTER/S', Args) Then Begin CmdDir := 10; Exit; End;
  If BA.Has[0] Then P := BPath(BA.Str[0]) Else P := CurDir;
  If (P = '') Or Not VStat(P, E) Then Begin CmdDir := BErr(205); Exit; End;
  Opt := 0;
  If BA.Has[2] Or (Pos('A', UpStr(BA.Str[1])) > 0) Then Opt := Opt Or 1;
  If BA.Has[3] Or (Pos('D', UpStr(BA.Str[1])) > 0) Then Opt := Opt Or 4;
  If BA.Has[4] Or (Pos('F', UpStr(BA.Str[1])) > 0) Then Opt := Opt Or 2;
  If Not E.IsDir Then
  Begin
    Prn('  ' + BaseName(P));
    Exit;
  End;
  DirOne(P, Opt, 0);
End;

Function ListLine(Var E : TEnt; Lf : String; P : String) : String;
Var S, R : String; I : LongInt;
Begin
  If Lf <> '' Then
  Begin
    R := ''; I := 1;
    While I <= Length(Lf) Do
    Begin
      If (Lf[I] = '%') And (I < Length(Lf)) Then
      Begin
        Inc(I);
        Case UpCase(Lf[I]) Of
          'S', 'N' : R := R + E.Name;
          'F' : R := R + AmigaPath(JoinPath(P, E.Name));
          'P' : R := R + AmigaPath(P);
          'L' : If E.IsDir Then R := R + 'R'#233'p' Else R := R + IStr(E.Size);
          'D' : R := R + DateStr(E.Days);
          'T' : R := R + TimeStr(E.Mins, E.Ticks);
          'A' : R := R + ProtStr(E.Prot);
          'C' : R := R + E.Comment;
          'B' : R := R + IStr((E.Size + 487) Div 488);
        Else
          R := R + '%' + Lf[I];
        End;
      End
      Else R := R + Lf[I];
      Inc(I);
    End;
    ListLine := R;
    Exit;
  End;
  S := PadR(E.Name, 25);
  If Length(E.Name) > 24 Then S := E.Name + ' ';
  If E.IsDir Then S := S + PadL('R'#233'p', 7) Else S := S + PadL(IStr(E.Size), 7);
  S := S + ' ' + ProtStr(E.Prot) + ' ' + PadR(DayDate(E.Days), 12) + TimeStr(E.Mins, E.Ticks);
  ListLine := S;
End;

Function CmdList(Args : String) : LongInt;
Var P, Pat, Lf : String; I, K, Nf, Nd, Bl, Np : LongInt; E : TEnt; Ok, Quick, NoHead : Boolean;
Begin
  CmdList := 0;
  If Not BArgs('DIR/M,P=PAT/K,KEYS/S,DATES/S,NODATES/S,TO/K,SUB/K,SINCE/K,UPTO/K,QUICK/S,BLOCK/S,NOHEAD/S,FILES/S,DIRS/S,LFORMAT/K,ALL/S', Args) Then
  Begin
    CmdList := 10; Exit;
  End;
  Pat := BA.Str[1]; Lf := BA.Str[14];
  Quick := BA.Has[9]; NoHead := BA.Has[11] Or (Lf <> '');
  Np := BA.MCount[0];
  If Np = 0 Then Np := 1;
  For K := 0 To Np - 1 Do
  Begin
    If BA.MCount[0] > 0 Then P := BMulti(0, K) Else P := '';
    If (P <> '') And HasWild(BaseName(P)) Then
    Begin
      Pat := BaseName(P);
      P := Copy(P, 1, Length(P) - Length(Pat));
      If (P <> '') And (P[Length(P)] = '/') Then P := Copy(P, 1, Length(P) - 1);
    End;
    If P = '' Then P := CurDir Else P := BPath(P);
    If (P = '') Or Not VStat(P, E) Then Begin CmdList := BErr(205); Exit; End;
    If Not E.IsDir Then
    Begin
      Prn(ListLine(E, Lf, ParentPath(P)));
      Continue;
    End;
    If Not VList(P) Then Continue;
    If Not NoHead Then Prn('R'#233'pertoire "' + AmigaPath(P) + '" le ' + JourNoms[NowDays Mod 7] + ' ' + DateStr(NowDays));
    Nf := 0; Nd := 0; Bl := 0;
    For I := 0 To EntN - 1 Do
    Begin
      E := Ent^[I];
      Ok := True;
      If (Pat <> '') And Not WildMatch(Pat, E.Name) Then Ok := False;
      If (BA.Str[6] <> '') And (Pos(UpStr(BA.Str[6]), UpStr(E.Name)) = 0) Then Ok := False;
      If BA.Has[12] And E.IsDir Then Ok := False;
      If BA.Has[13] And Not E.IsDir Then Ok := False;
      If Not Ok Then Continue;
      If Quick Then Prn(E.Name) Else Prn(ListLine(E, Lf, P));
      If (E.Comment <> '') And (Lf = '') Then Prn(': ' + E.Comment);
      If E.IsDir Then Inc(Nd) Else Inc(Nf);
      Bl := Bl + 1 + (E.Size + 487) Div 488;
    End;
    If Not NoHead Then
    Begin
      If (Nf = 0) And (Nd = 0) Then Prn('R'#233'pertoire "' + AmigaPath(P) + '" vide')
      Else Prn(IStr(Nf) + ' fichier(s) - ' + IStr(Nd) + ' r'#233'pertoire(s) - ' + IStr(Bl) + ' blocs utilis'#233's');
    End;
  End;
End;

{ ---------------------------------------------------------- copier, effacer }

Function CopyTree(Src, Dst : String; All, Quiet : Boolean) : Boolean;
Var E : TEnt; Names : Array[0..63] Of String[60]; N, I : LongInt; Ok : Boolean;
Begin
  CopyTree := False;
  If Not VStat(Src, E) Then Exit;
  If Not E.IsDir Then
  Begin
    If Not VCopyFile(Src, Dst) Then
    Begin
      Prn('  ' + BaseName(Src) + ' : impossible de copier (' + FaultS(MaxL(FsErr, 205)) + ')');
      Exit;
    End;
    If E.Comment <> '' Then If VSetComment(Dst, E.Comment) Then ;
    Inc(CpN);
    If Not Quiet Then Prn('  ' + BaseName(Src) + '..copi'#233);
    CopyTree := True;
    Exit;
  End;
  If Not VStat(Dst, E) Then
    If Not VMkDir(Dst) Then
    Begin
      Prn('  ' + BaseName(Dst) + ' : impossible de cr'#233'er le r'#233'pertoire');
      Exit;
    End
    Else If Not Quiet Then Prn(BaseName(Dst) + ' (r'#233'p) [cr'#233#233']');
  If Not VList(Src) Then Exit;
  N := MinL(EntN, 64);
  For I := 0 To N - 1 Do Names[I] := Ent^[I].Name;
  Ok := True;
  For I := 0 To N - 1 Do
  Begin
    If VStat(JoinPath(Src, Names[I]), E) And E.IsDir And Not All Then Continue;
    If Not CopyTree(JoinPath(Src, Names[I]), JoinPath(Dst, Names[I]), All, Quiet) Then Ok := False;
  End;
  CopyTree := Ok;
End;

Function CmdCopy(Args : String) : LongInt;
Var I : LongInt; D, S : String; E : TEnt; IntoDir, Ok : Boolean;
Begin
  CmdCopy := 0;
  If Not BArgs('FROM/M,TO/A,ALL/S,QUIET/S,BUF=BUFFER/K/N,CLONE/S,DATES/S,NOPRO/S,COM/S,NOREQ/S', Args) Then
  Begin
    CmdCopy := 10; Exit;
  End;
  MatN := 0;
  For I := 0 To BA.MCount[0] - 1 Do
    If Not MatAdd(BMulti(0, I)) Then
    Begin
      Prn(BName + ' : ' + BMulti(0, I) + ' : ' + FaultS(205));
      CmdCopy := 20;
      Exit;
    End;
  If MatN = 0 Then Begin CmdCopy := BErr(116); Exit; End;
  D := BPath(BA.Str[1]);
  If D = '' Then Begin CmdCopy := BErr(218); Exit; End;
  IntoDir := VStat(D, E) And E.IsDir;
  If (MatN > 1) And Not IntoDir Then
  Begin
    If Not VMkDir(D) Then Begin CmdCopy := BErr(204); Exit; End;
    IntoDir := True;
  End;
  CpN := 0; Ok := True;
  For I := 0 To MatN - 1 Do
  Begin
    S := MatP[I];
    If VStat(S, E) And E.IsDir And IntoDir And (MatN = 1) Then
    Begin
      { Copy tiroir TO autre : le contenu }
      If Not CopyTree(S, D, BA.Has[2], BA.Has[3]) Then Ok := False;
    End
    Else If IntoDir Then
    Begin
      If Not CopyTree(S, JoinPath(D, BaseName(S)), BA.Has[2], BA.Has[3]) Then Ok := False;
    End
    Else If Not CopyTree(S, D, BA.Has[2], BA.Has[3]) Then Ok := False;
  End;
  If Not Ok Then CmdCopy := 10;
End;

Function DelTree(P : String; All, Quiet : Boolean) : Boolean;
Var E : TEnt; Names : Array[0..63] Of String[60]; N, I : LongInt;
Begin
  DelTree := False;
  If Not VStat(P, E) Then Exit;
  If E.IsDir And All Then
    While VList(P) And (EntN > 0) Do
    Begin
      N := MinL(EntN, 64);
      For I := 0 To N - 1 Do Names[I] := Ent^[I].Name;
      For I := 0 To N - 1 Do If Not DelTree(JoinPath(P, Names[I]), All, Quiet) Then Exit;
    End;
  If Not VDelete(P) Then
  Begin
    Prn('  ' + BaseName(P) + ' : ' + FaultS(MaxL(FsErr, 222)));
    Exit;
  End;
  If Not Quiet Then Prn('  ' + BaseName(P) + '  supprim'#233);
  DelTree := True;
End;

Function CmdDelete(Args : String) : LongInt;
Var I : LongInt; Ok : Boolean;
Begin
  CmdDelete := 0;
  If Not BArgs('FILE/M/A,ALL/S,QUIET/S,FORCE/S', Args) Then Begin CmdDelete := 10; Exit; End;
  MatN := 0;
  For I := 0 To BA.MCount[0] - 1 Do
    If Not MatAdd(BMulti(0, I)) Then Prn(BName + ' : ' + BMulti(0, I) + ' : ' + FaultS(205));
  If MatN = 0 Then Begin CmdDelete := 20; Exit; End;
  Ok := True;
  For I := 0 To MatN - 1 Do If Not DelTree(MatP[I], BA.Has[1], BA.Has[2]) Then Ok := False;
  If Not Ok Then CmdDelete := 10;
End;

Function CmdRename(Args : String) : LongInt;
Var A, B : String; E : TEnt;
Begin
  CmdRename := 0;
  If Not BArgs('FROM/A,TO=AS/A,QUIET/S', Args) Then Begin CmdRename := 10; Exit; End;
  A := BPath(BA.Str[0]); B := BPath(BA.Str[1]);
  If (A = '') Or Not VStat(A, E) Then Begin CmdRename := BErr(205); Exit; End;
  If VStat(B, E) And E.IsDir Then B := JoinPath(B, BaseName(A));
  If Not VRename(A, B) Then Begin CmdRename := BErr(MaxL(FsErr, 202)); Exit; End;
  If Not BA.Has[2] Then ;
End;

Function CmdMakeDir(Args : String) : LongInt;
Var I : LongInt; P : String;
Begin
  CmdMakeDir := 0;
  If Not BArgs('NAME/M/A', Args) Then Begin CmdMakeDir := 10; Exit; End;
  For I := 0 To BA.MCount[0] - 1 Do
  Begin
    P := BPath(BMulti(0, I));
    If (P = '') Or Not VMkDir(P) Then
    Begin
      Prn(BName + ' : impossible de cr'#233'er ' + BMulti(0, I) + ' (' + FaultS(MaxL(FsErr, 203)) + ')');
      CmdMakeDir := 20;
    End;
  End;
End;

Function CmdProtect(Args : String) : LongInt;
Var P, F : String; E : TEnt; I, Pr0, M, B : LongInt; Add, Sub : Boolean;
Begin
  CmdProtect := 0;
  If Not BArgs('FILE/A,FLAGS,ADD/S,SUB/S,ALL/S,QUIET/S', Args) Then Begin CmdProtect := 10; Exit; End;
  MatN := 0;
  If Not MatAdd(BA.Str[0]) Then Begin CmdProtect := BErr(205); Exit; End;
  F := LowStr(BA.Str[1]);
  Add := BA.Has[2]; Sub := BA.Has[3];
  If (F <> '') And (F[1] = '+') Then Begin Add := True; F := Copy(F, 2, 20); End;
  If (F <> '') And (F[1] = '-') Then Begin Sub := True; F := Copy(F, 2, 20); End;
  M := 0;
  For I := 1 To Length(F) Do
  Begin
    Case F[I] Of
      'h' : B := $80; 's' : B := $40; 'p' : B := $20; 'a' : B := $10;
      'r' : B := 8; 'w' : B := 4; 'e' : B := 2; 'd' : B := 1;
    Else
      B := 0;
    End;
    M := M Or B;
  End;
  For I := 0 To MatN - 1 Do
  Begin
    P := MatP[I];
    If Not VStat(P, E) Then Continue;
    Pr0 := E.Prot Xor $0F;               { bits rwed positifs }
    If Add Then Pr0 := Pr0 Or M
    Else If Sub Then Pr0 := Pr0 And Not M
    Else If BA.Has[1] Then Pr0 := M
    Else Pr0 := $0F;
    If Not VSetProt(P, Pr0 Xor $0F) Then
    Begin
      Prn(BName + ' : ' + BaseName(P) + ' : ' + FaultS(MaxL(FsErr, 214)));
      CmdProtect := 10;
    End;
  End;
End;

{ ---------------------------------------------------------- Type, Search, Sort, Join }

Procedure WriteBuf(Fh : LongInt; B : PBytes; Len : LongInt);
Var P, N, I : LongInt;
Begin
  P := 0;
  While P < Len Do
  Begin
    N := MinL(4096, Len - P);
    For I := 0 To N - 1 Do SWB(TmpBuf + I, B^[P + I]);
    If WriteX(Fh, TmpBuf, N) < 0 Then Exit;
    P := P + N;
  End;
End;

Function CmdType(Args : String) : LongInt;
Var I, K, P, N, Ln : LongInt; B : PBytes; Len : LongInt; S, T : String; Fo : LongInt;
Begin
  CmdType := 0;
  If Not BArgs('FROM/A/M,TO/K,OPT/K,HEX/S,NUMBER/S', Args) Then Begin CmdType := 10; Exit; End;
  Fo := BOut;
  If BA.Has[1] Then
  Begin
    Fo := OpenX(BA.Str[1], 1006);
    If Fo = 0 Then Begin CmdType := BErr(205); Exit; End;
  End;
  For K := 0 To BA.MCount[0] - 1 Do
  Begin
    If Not VLoad(BPath(BMulti(0, K)), B, Len) Then
    Begin
      Prn(BName + ' : impossible d''ouvrir ' + BMulti(0, K));
      CmdType := 20;
      Continue;
    End;
    If BA.Has[3] Or (UpStr(BA.Str[2]) = 'H') Then
    Begin
      P := 0;
      While P < Len Do
      Begin
        S := HexN(P, 4) + ': '; T := '';
        For I := 0 To 15 Do
        Begin
          If P + I < Len Then
          Begin
            S := S + HexN(B^[P + I], 2);
            If (B^[P + I] >= 32) And (B^[P + I] < 127) Then T := T + Chr(B^[P + I]) Else T := T + '.';
          End
          Else S := S + '  ';
          If (I And 3) = 3 Then S := S + ' ';
        End;
        WriteS(Fo, S + ' ' + T + Chr(10));
        P := P + 16;
      End;
    End
    Else If BA.Has[4] Or (UpStr(BA.Str[2]) = 'N') Then
    Begin
      P := 0; Ln := 1;
      While P < Len Do
      Begin
        S := '';
        While (P < Len) And (B^[P] <> 10) Do
        Begin
          If Length(S) < 240 Then S := S + Chr(B^[P]);
          Inc(P);
        End;
        Inc(P);
        WriteS(Fo, PadL(IStr(Ln), 5) + ' ' + S + Chr(10));
        Inc(Ln);
      End;
    End
    Else
    Begin
      WriteBuf(Fo, B, Len);
      If (Len > 0) And (B^[Len - 1] <> 10) And (Fo = BOut) Then WriteS(Fo, Chr(10));
    End;
    BigFree(B, Len + 16);
  End;
  If Fo <> BOut Then CloseX(Fo);
  If N = 0 Then ;
End;

Function SearchFile(P, Pat : String; NoNum, Quiet : Boolean) : Boolean;
Var B : PBytes; Len, Q, Ln : LongInt; S : String; Head : Boolean;
Begin
  SearchFile := False;
  If Not VLoad(P, B, Len) Then Exit;
  Head := False; Q := 0; Ln := 1;
  While Q < Len Do
  Begin
    S := '';
    While (Q < Len) And (B^[Q] <> 10) Do
    Begin
      If Length(S) < 240 Then S := S + Chr(B^[Q]);
      Inc(Q);
    End;
    Inc(Q);
    If Pos(Pat, UpStr(S)) > 0 Then
    Begin
      If Not Head Then
      Begin
        Prn(AmigaPath(P) + '..');
        Head := True;
      End;
      If Not Quiet Then
        If NoNum Then Prn(S) Else Prn(PadL(IStr(Ln), 6) + ' ' + S);
      SearchFile := True;
    End;
    Inc(Ln);
  End;
  BigFree(B, Len + 16);
End;

Function SearchTree(P, Pat : String; All, NoNum, Quiet : Boolean) : Boolean;
Var E : TEnt; Names : Array[0..63] Of String[60]; Dirs : Array[0..63] Of Boolean; N, I : LongInt; F : Boolean;
Begin
  SearchTree := False;
  If Not VStat(P, E) Then Exit;
  If Not E.IsDir Then
  Begin
    SearchTree := SearchFile(P, Pat, NoNum, Quiet);
    Exit;
  End;
  If Not VList(P) Then Exit;
  N := MinL(EntN, 64);
  For I := 0 To N - 1 Do Begin Names[I] := Ent^[I].Name; Dirs[I] := Ent^[I].IsDir; End;
  F := False;
  For I := 0 To N - 1 Do
    If Not Dirs[I] Or All Then
      If SearchTree(JoinPath(P, Names[I]), Pat, All, NoNum, Quiet) Then F := True;
  SearchTree := F;
End;

Function CmdSearch(Args : String) : LongInt;
Var I : LongInt; F : Boolean; Pat : String;
Begin
  CmdSearch := 5;
  If Not BArgs('FROM/M,SEARCH/A,ALL/S,NONUM/S,QUIET/S,QUICK/S,FILE/S,PATTERN/S', Args) Then Begin CmdSearch := 10; Exit; End;
  Pat := UpStr(BA.Str[1]);
  MatN := 0;
  If BA.MCount[0] = 0 Then MatAdd(CurDir)
  Else For I := 0 To BA.MCount[0] - 1 Do If MatAdd(BMulti(0, I)) Then ;
  F := False;
  For I := 0 To MatN - 1 Do
    If BA.Has[6] Then
    Begin
      If Pos(Pat, UpStr(BaseName(MatP[I]))) > 0 Then Begin Prn(AmigaPath(MatP[I])); F := True; End;
    End
    Else If SearchTree(MatP[I], Pat, BA.Has[2], BA.Has[3], BA.Has[4]) Then F := True;
  If F Then CmdSearch := 0;
End;

Function SortLess(A, B : String; Col : LongInt; Cs, Num : Boolean) : Boolean;
Var X, Y : LongInt; Code : Integer;
Begin
  A := Copy(A, Col, 200); B := Copy(B, Col, 200);
  If Num Then
  Begin
    Val(Trim(A), X, Code); If Code <> 0 Then X := 0;
    Val(Trim(B), Y, Code); If Code <> 0 Then Y := 0;
    SortLess := X < Y;
    Exit;
  End;
  If Not Cs Then Begin A := UpStr(A); B := UpStr(B); End;
  SortLess := A < B;
End;

Function CmdSort(Args : String) : LongInt;
Var B : PBytes; Len, N, P, I, J, Col, Fo : LongInt; S : String;
Begin
  CmdSort := 0;
  If Not BArgs('FROM/A,TO/A,COLSTART/K/N,CASE/S,NUMERIC/S', Args) Then Begin CmdSort := 10; Exit; End;
  If Not VLoad(BPath(BA.Str[0]), B, Len) Then Begin CmdSort := BErr(205); Exit; End;
  N := 0; P := 0;
  While (P < Len) And (N < 1500) Do
  Begin
    S := '';
    While (P < Len) And (B^[P] <> 10) Do
    Begin
      If Length(S) < 200 Then S := S + Chr(B^[P]);
      Inc(P);
    End;
    Inc(P);
    SortL^[N] := S; Inc(N);
  End;
  BigFree(B, Len + 16);
  Col := 1;
  If BA.Has[2] Then Col := MaxL(1, BA.Num[2]);
  For I := 1 To N - 1 Do
  Begin
    S := SortL^[I]; J := I - 1;
    While (J >= 0) And SortLess(S, SortL^[J], Col, BA.Has[3], BA.Has[4]) Do
    Begin
      SortL^[J + 1] := SortL^[J];
      Dec(J);
    End;
    SortL^[J + 1] := S;
  End;
  Fo := OpenX(BA.Str[1], 1006);
  If Fo = 0 Then Begin CmdSort := BErr(205); Exit; End;
  For I := 0 To N - 1 Do WriteS(Fo, SortL^[I] + Chr(10));
  CloseX(Fo);
End;

Function CmdJoin(Args : String) : LongInt;
Var I, Fo : LongInt; B : PBytes; Len : LongInt;
Begin
  CmdJoin := 0;
  If Not BArgs('FILE/M/A,AS=TO/K/A', Args) Then Begin CmdJoin := 10; Exit; End;
  Fo := OpenX(BA.Str[1], 1006);
  If Fo = 0 Then Begin CmdJoin := BErr(205); Exit; End;
  For I := 0 To BA.MCount[0] - 1 Do
    If VLoad(BPath(BMulti(0, I)), B, Len) Then
    Begin
      WriteBuf(Fo, B, Len);
      BigFree(B, Len + 16);
    End
    Else
    Begin
      Prn(BName + ' : impossible d''ouvrir ' + BMulti(0, I));
      CmdJoin := 20;
    End;
  CloseX(Fo);
End;

{ ---------------------------------------------------------- Eval }

Var
  EvS : String;
  EvP : LongInt;
  EvErr : Boolean;

Procedure EvSkip;
Begin
  While (EvP <= Length(EvS)) And (EvS[EvP] = ' ') Do Inc(EvP);
End;

Function EvWord : String;
Var S : String;
Begin
  EvSkip;
  S := '';
  While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['A'..'Z']) Do
  Begin
    S := S + UpCase(EvS[EvP]);
    Inc(EvP);
  End;
  EvWord := S;
End;

Function EvExpr : LongInt; Forward;

Function EvFactor : LongInt;
Var V, B : LongInt; C : Char;
Begin
  EvSkip;
  V := 0;
  If EvP > Length(EvS) Then Begin EvErr := True; EvFactor := 0; Exit; End;
  C := EvS[EvP];
  If C = '(' Then
  Begin
    Inc(EvP);
    V := EvExpr;
    EvSkip;
    If (EvP <= Length(EvS)) And (EvS[EvP] = ')') Then Inc(EvP) Else EvErr := True;
  End
  Else If C = '-' Then Begin Inc(EvP); V := -EvFactor; End
  Else If C = '~' Then Begin Inc(EvP); V := Not EvFactor; End
  Else If C = '''' Then
  Begin
    Inc(EvP);
    If EvP <= Length(EvS) Then Begin V := Ord(EvS[EvP]); Inc(EvP); End;
  End
  Else If (C = '$') Or ((C = '0') And (EvP < Length(EvS)) And (UpCase(EvS[EvP + 1]) = 'X')) Or (C = '#') Then
  Begin
    B := 16;
    If C = '0' Then Inc(EvP, 2)
    Else If C = '#' Then
    Begin
      Inc(EvP);
      B := 8;
      If (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) = 'X') Then Begin B := 16; Inc(EvP); End;
    End
    Else Inc(EvP);
    While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F']) Do
    Begin
      C := UpCase(EvS[EvP]);
      If C <= '9' Then V := V * B + Ord(C) - 48 Else V := V * B + Ord(C) - 55;
      Inc(EvP);
    End;
  End
  Else If C In ['0'..'9'] Then
  Begin
    While (EvP <= Length(EvS)) And (EvS[EvP] In ['0'..'9']) Do
    Begin
      V := V * 10 + Ord(EvS[EvP]) - 48;
      Inc(EvP);
    End;
  End
  Else EvErr := True;
  EvFactor := V;
End;

Function EvTerm : LongInt;
Var V, W, P0 : LongInt; Op : String;
Begin
  V := EvFactor;
  While Not EvErr Do
  Begin
    EvSkip;
    If EvP > Length(EvS) Then Break;
    P0 := EvP;
    Op := '';
    If EvS[EvP] In ['*', '/', '%'] Then Begin Op := EvS[EvP]; Inc(EvP); End
    Else
    Begin
      Op := EvWord;
      If (Op <> 'MOD') And (Op <> 'LSH') And (Op <> 'RSH') Then Begin EvP := P0; Break; End;
    End;
    W := EvFactor;
    If (Op = '*') Then V := V * W
    Else If (Op = '/') Then Begin If W = 0 Then EvErr := True Else V := V Div W; End
    Else If (Op = '%') Or (Op = 'MOD') Then Begin If W = 0 Then EvErr := True Else V := V Mod W; End
    Else If Op = 'LSH' Then V := V Shl W
    Else If Op = 'RSH' Then V := V Shr W;
  End;
  EvTerm := V;
End;

Function EvExpr : LongInt;
Var V, W, P0 : LongInt; Op : String;
Begin
  V := EvTerm;
  While Not EvErr Do
  Begin
    EvSkip;
    If EvP > Length(EvS) Then Break;
    P0 := EvP;
    If EvS[EvP] In ['+', '-', '&', '|', '^'] Then Begin Op := EvS[EvP]; Inc(EvP); End
    Else
    Begin
      Op := EvWord;
      If (Op <> 'AND') And (Op <> 'OR') And (Op <> 'XOR') Then Begin EvP := P0; Break; End;
    End;
    W := EvTerm;
    If Op = '+' Then V := V + W
    Else If Op = '-' Then V := V - W
    Else If (Op = '&') Or (Op = 'AND') Then V := V And W
    Else If (Op = '|') Or (Op = 'OR') Then V := V Or W
    Else V := V Xor W;
  End;
  EvExpr := V;
End;

Function CmdEval(Args : String) : LongInt;
Var V, I, Fo : LongInt; S, R : String;
Begin
  CmdEval := 0;
  If Not BArgs('VALUE1/A,OP,VALUE2/M,TO/K,LFORMAT/K', Args) Then Begin CmdEval := 10; Exit; End;
  EvS := BA.Str[0] + ' ' + BA.Str[1];
  For I := 0 To BA.MCount[2] - 1 Do EvS := EvS + ' ' + BMulti(2, I);
  EvP := 1; EvErr := False;
  V := EvExpr;
  EvSkip;
  If EvErr Or (EvP <= Length(EvS)) Then
  Begin
    Prn(BName + ' : expression incorrecte');
    CmdEval := 10;
    Exit;
  End;
  R := IStr(V);
  If BA.Str[4] <> '' Then
  Begin
    S := BA.Str[4]; R := ''; I := 1;
    While I <= Length(S) Do
    Begin
      If (S[I] = '%') And (I < Length(S)) Then
      Begin
        Inc(I);
        Case UpCase(S[I]) Of
          'N' : R := R + IStr(V);
          'X' : R := R + HexL(V);
          'C' : R := R + Chr(V And 255);
        Else
          R := R + S[I];
        End;
      End
      Else If (S[I] = '*') And (I < Length(S)) And (UpCase(S[I + 1]) = 'N') Then
      Begin
        R := R + Chr(10);
        Inc(I);
      End
      Else R := R + S[I];
      Inc(I);
    End;
  End
  Else R := R + Chr(10);
  If BA.Has[3] Then
  Begin
    Fo := OpenX(BA.Str[3], 1006);
    If Fo <> 0 Then Begin WriteS(Fo, R); CloseX(Fo); End;
  End
  Else Pr(R);
End;

{ ---------------------------------------------------------- volumes, memoire, systeme }

Function UsedOf(P : String; Depth : LongInt) : LongInt;
Var Names : Array[0..63] Of String[60]; Dirs : Array[0..63] Of Boolean; N, I, T : LongInt;
Begin
  UsedOf := 0;
  If (Depth > 6) Or Not VList(P) Then Exit;
  T := 0;
  N := MinL(EntN, 64);
  For I := 0 To N - 1 Do
  Begin
    Names[I] := Ent^[I].Name; Dirs[I] := Ent^[I].IsDir;
    If Not Ent^[I].IsDir Then T := T + 1 + (Ent^[I].Size + 487) Div 488;
  End;
  For I := 0 To N - 1 Do If Dirs[I] Then T := T + 1 + UsedOf(JoinPath(P, Names[I]), Depth + 1);
  UsedOf := T;
End;

Function KStr(Blocks : LongInt) : String;
Var K : LongInt;
Begin
  K := (Blocks * 512 + 1023) Div 1024;
  If K >= 10240 Then KStr := IStr(K Div 1024) + 'M' Else KStr := IStr(K) + 'K';
End;

Function CmdInfo(Args : String) : LongInt;
Var U, T : LongInt; Ok : Boolean; D : String;
Begin
  CmdInfo := 0;
  If Not BArgs('DEVICE', Args) Then Begin CmdInfo := 10; Exit; End;
  D := UpStr(BA.Str[0]);
  If (D <> '') And (D[Length(D)] = ':') Then D := Copy(D, 1, Length(D) - 1);
  Prn('');
  Prn('Volumes mont'#233's :');
  Prn('Unit'#233'      Taille   Utilis'#233'    Libre Plein Err. '#201'tat             Nom');
  Ok := False;
  If (D = '') Or (D = 'DF0') Or (DfIn And (D = UpStr(DfName))) Then
  Begin
    If DfIn Then
    Begin
      U := UsedOf('DF0:', 0) + 2;
      T := 1758;
      Prn(PadR('DF0:', 9) + PadL(KStr(T), 7) + PadL(IStr(U), 10) + PadL(IStr(MaxL(0, T - U)), 9) +
          PadL(IStr(MinL(100, U * 100 Div T)) + '%', 6) + PadL('0', 5) + '  ' +
          PadR(Copy('Lecture/'#233'critureLecture seule   ', 1 + 16 * Ord(DfProt), 16), 17) + DfName);
    End
    Else If D <> '' Then Prn('DF0:     aucun disque dans le lecteur');
    Ok := True;
  End;
  If (D = '') Or (D = 'RAM') Or (D = 'RAM DISK') Then
  Begin
    U := UsedOf('RAM:', 0) + 1;
    Prn(PadR('RAM:', 9) + PadL(KStr(U), 7) + PadL(IStr(U), 10) + PadL('0', 9) + PadL('100%', 6) + PadL('0', 5) + '  ' +
        PadR('Lecture/'#233'criture', 17) + 'Ram Disk');
    Ok := True;
  End;
  If (D = '') Or (D = 'DH0') Or (D = 'SYS') Or (D = 'WORKBENCH') Then
  Begin
    U := UsedOf('WB:', 0) + 2;
    Prn(PadR('DH0:', 9) + PadL(KStr(U), 7) + PadL(IStr(U), 10) + PadL('-', 9) + PadL('-', 6) + PadL('0', 5) + '  ' +
        PadR('Lecture/'#233'criture', 17) + 'Workbench');
    Ok := True;
  End;
  If Not Ok Then Begin CmdInfo := BErr(218); Exit; End;
  Prn('');
  Prn('(DH0: est le r'#233'pertoire C:\AMIGA d''OS2-Zero ; un bloc fait 512 octets)');
End;

Function CmdAvail(Args : String) : LongInt;
Var Ca, Fa, Ct, Ft, Cl, Fl : LongInt;
Begin
  CmdAvail := 0;
  If Not BArgs('CHIP/S,FAST/S,TOTAL/S,FLUSH/S', Args) Then Begin CmdAvail := 10; Exit; End;
  Ca := AvailMemX(MEMF_CHIP); Fa := AvailMemX(MEMF_FAST);
  Ct := AvailMemX(MEMF_CHIP Or MEMF_TOTAL); Ft := AvailMemX(MEMF_FAST Or MEMF_TOTAL);
  Cl := AvailMemX(MEMF_CHIP Or MEMF_LARGEST); Fl := AvailMemX(MEMF_FAST Or MEMF_LARGEST);
  If BA.Has[0] Then Begin Prn(IStr(Ca)); Exit; End;
  If BA.Has[1] Then Begin Prn(IStr(Fa)); Exit; End;
  If BA.Has[2] Then Begin Prn(IStr(Ca + Fa)); Exit; End;
  Prn('Type    Disponible   Utilis'#233'e    Maximum  Plus grand');
  Prn('chip  ' + PadL(IStr(Ca), 12) + PadL(IStr(Ct - Ca), 11) + PadL(IStr(Ct), 11) + PadL(IStr(Cl), 12));
  Prn('fast  ' + PadL(IStr(Fa), 12) + PadL(IStr(Ft - Fa), 11) + PadL(IStr(Ft), 11) + PadL(IStr(Fl), 12));
  Prn('total ' + PadL(IStr(Ca + Fa), 12) + PadL(IStr(Ct + Ft - Ca - Fa), 11) + PadL(IStr(Ct + Ft), 11) + PadL(IStr(MaxL(Cl, Fl)), 12));
End;

Function CmdAssign(Args : String) : LongInt;
Var I : LongInt; N, P, T : String; E : TEnt;
Begin
  CmdAssign := 0;
  If Not BArgs('NAME,TARGET/M,LIST/S,EXISTS/S,DISMOUNT/S,DEFER/S,PATH/S,ADD/S,REMOVE/S,VOLS/S,DIRS/S,DEVICES/S', Args) Then
  Begin
    CmdAssign := 10; Exit;
  End;
  N := BA.Str[0];
  If (N <> '') And (N[Length(N)] = ':') Then N := Copy(N, 1, Length(N) - 1);
  If (N = '') Or BA.Has[2] Then
  Begin
    If Not BA.Has[10] And Not BA.Has[11] Then
    Begin
      Prn('Volumes :');
      Prn('Ram Disk [mont'#233']');
      Prn('Workbench [mont'#233']');
      If DfIn Then Prn(DfName + ' [mont'#233']');
      Prn('');
    End;
    If Not BA.Has[9] And Not BA.Has[11] Then
    Begin
      Prn('R'#233'pertoires :');
      For I := 0 To AsgN - 1 Do Prn(PadR(AsgName[I], 15) + AmigaPath(AsgPath[I]));
      Prn('');
    End;
    If Not BA.Has[9] And Not BA.Has[10] Then
    Begin
      Prn('P'#233'riph'#233'riques :');
      Prn(' DF0 DH0 RAM CON RAW NIL PRT PAR SER');
    End;
    Exit;
  End;
  If BA.Has[3] Then
  Begin
    I := AsgFind(N);
    If I < 0 Then Begin CmdAssign := 5; Exit; End;
    Prn(PadR(AsgName[I], 15) + AmigaPath(AsgPath[I]));
    Exit;
  End;
  If (BA.MCount[0] = 0) Or BA.Has[8] Then
  Begin
    If AsgFind(N) < 0 Then Begin Prn(BName + ' : ' + N + ' n''est pas assign'#233); CmdAssign := 5; Exit; End;
    AsgSet(N, '');
    DosListBuild;
    Exit;
  End;
  T := BMulti(0, 0);
  P := BPath(T);
  If (P = '') Or Not VStat(P, E) Or Not E.IsDir Then
  Begin
    Prn(BName + ' : impossible de trouver ' + T);
    CmdAssign := 20;
    Exit;
  End;
  AsgSet(N, P);
  DosListBuild;
End;

Function CmdDate(Args : String) : LongInt;
Var Days, Mins, Ticks, D, M, Y, H, Mi, S, K, I : LongInt; Ds, Ts, U : String; Code : Integer; HD, HM, HT : LongInt;
Begin
  CmdDate := 0;
  If Not BArgs('DATE,TIME,TO=VER/K', Args) Then Begin CmdDate := 10; Exit; End;
  NowStamp(Days, Mins, Ticks);
  If Not BA.Has[0] And Not BA.Has[1] Then
  Begin
    Prn(JourNoms[Days Mod 7] + ' ' + DateStr(Days) + ' ' + TimeStr(Mins, Ticks));
    Exit;
  End;
  Ds := BA.Str[0]; Ts := BA.Str[1];
  If (Pos(':', Ds) > 0) And (Ts = '') Then Begin Ts := Ds; Ds := ''; End;
  If Ds <> '' Then
  Begin
    { jj-mmm-aa ou jj-mm-aa }
    K := Pos('-', Ds);
    Val(Copy(Ds, 1, K - 1), D, Code);
    Ds := Copy(Ds, K + 1, 20);
    K := Pos('-', Ds);
    U := LowStr(Copy(Ds, 1, K - 1));
    M := 0;
    For I := 1 To 12 Do If LowStr(MonNames[I]) = U Then M := I;
    If M = 0 Then Val(U, M, Code);
    Val(Copy(Ds, K + 1, 4), Y, Code);
    If Y < 78 Then Y := Y + 2000 Else If Y < 100 Then Y := Y + 1900;
    If (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Begin Prn(BName + ' : date incorrecte'); CmdDate := 10; Exit; End;
    Days := DaysOf(Y, M, D);
  End;
  If Ts <> '' Then
  Begin
    H := SVal(Copy(Ts, 1, 2), 0);
    K := Pos(':', Ts);
    Mi := SVal(Copy(Ts, K + 1, 2), 0);
    S := 0;
    If Pos(':', Copy(Ts, K + 1, 20)) > 0 Then S := SVal(Copy(Ts, K + 4, 2), 0);
    Mins := H * 60 + Mi; Ticks := S * 50;
  End;
  { l'horloge de l'hote n'est pas changee : un decalage seulement }
  ClockOfs := 0;
  NowStamp(HD, HM, HT);
  ClockOfs := (Days - HD) * 86400 + (Mins * 60 + Ticks Div 50) - (HM * 60 + HT Div 50);
End;

Function CmdVersion(Args : String) : LongInt;
Var N, P, S : String; L, B, I, K : LongInt; E : TEnt; Bf : PBytes; Len : LongInt;
Begin
  CmdVersion := 0;
  If Not BArgs('NAME,VERSION/N,REVISION/N,FILE/S,FULL/S,RES/S', Args) Then Begin CmdVersion := 10; Exit; End;
  N := BA.Str[0];
  If N = '' Then
  Begin
    Prn('AMIGA (OS2-Zero) version 40.1');
    Prn('Workbench version 40.1');
    If BA.Has[1] And (BA.Num[1] > 40) Then CmdVersion := 5;
    Exit;
  End;
  { bibliotheque ou peripherique ouvert }
  If Not BA.Has[3] Then
  Begin
    For L := 0 To 63 Do
      If (LibBase[L] <> 0) And ((UpStr(LibNameS[L]) = UpStr(N)) Or (UpStr(LibNameS[L]) = UpStr(N) + '.LIBRARY') Or
         (UpStr(LibNameS[L]) = UpStr(N) + '.DEVICE')) Then
      Begin
        B := LibBase[L];
        Prn(LibNameS[L] + ' ' + IStr(SRW(B + 20)) + '.' + IStr(SRW(B + 22)));
        If BA.Has[1] And (SRW(B + 20) < BA.Num[1]) Then CmdVersion := 5;
        Exit;
      End;
    B := FindNameL(EB + 378, N);
    If B = 0 Then B := FindNameL(EB + 378, N + '.library');
    If B <> 0 Then
    Begin
      Prn(SGetZ(SRL(B + 10), 60) + ' ' + IStr(SRW(B + 20)) + '.' + IStr(SRW(B + 22)));
      Exit;
    End;
  End;
  { fichier : chaine $VER: }
  P := BPath(N);
  If (P = '') Or Not VStat(P, E) Then
  Begin
    P := BPath('C:' + N);
    If (P = '') Or Not VStat(P, E) Then Begin Prn(BName + ' : objet introuvable'); CmdVersion := 20; Exit; End;
  End;
  If (E.Kind = VK_CMD) Or (E.Kind = VK_TOOL) Or (E.Kind = VK_LIB) Then
  Begin
    Prn(E.Name + ' 40.1 (20.12.26)');
    Exit;
  End;
  If Not VLoad(P, Bf, Len) Then Begin CmdVersion := 20; Exit; End;
  S := '';
  For I := 0 To Len - 6 Do
    If (Bf^[I] = Ord('$')) And (Bf^[I + 1] = Ord('V')) And (Bf^[I + 2] = Ord('E')) And (Bf^[I + 3] = Ord('R')) And (Bf^[I + 4] = Ord(':')) Then
    Begin
      K := I + 5;
      While (K < Len) And (Bf^[K] = 32) Do Inc(K);
      While (K < Len) And (Bf^[K] <> 0) And (Bf^[K] <> 10) And (Length(S) < 120) Do
      Begin
        S := S + Chr(Bf^[K]);
        Inc(K);
      End;
      Break;
    End;
  BigFree(Bf, Len + 16);
  If S = '' Then Begin Prn(BName + ' : aucune version trouv'#233'e dans ' + N); CmdVersion := 5; Exit; End;
  Prn(S);
End;

Function CmdStatus(Args : String) : LongInt;
Var I, T, N : LongInt; S : String;
Begin
  CmdStatus := 0;
  If Not BArgs('PROCESS/N,FULL/S,TCB/S,CLI=ALL/S,COM=COMMAND/K', Args) Then Begin CmdStatus := 10; Exit; End;
  N := 0;
  For I := 1 To MaxApp Do
    If Ap[I].Used And (Ap[I].Kind = AK_SHELL) Then
    Begin
      If BA.Has[0] And (BA.Num[0] <> ShNum[I]) Then Continue;
      T := ShChild[I];
      If I = ShCur Then S := 'commande charg'#233'e : ' + BName
      Else If (T >= 0) And (Tk[T].State <> TK_FREE) Then S := 'commande charg'#233'e : ' + Tk[T].Name
      Else S := 'aucune commande charg'#233'e';
      If (BA.Str[4] <> '') Then
      Begin
        If Pos(UpStr(BA.Str[4]), UpStr(S)) > 0 Then Prn(IStr(ShNum[I]));
      End
      Else Prn('Processus ' + PadL(IStr(ShNum[I]), 2) + ' : ' + S);
      Inc(N);
    End;
  If BA.Str[4] = '' Then
    For T := 0 To MaxTask - 1 Do
      If (Tk[T].State <> TK_FREE) And Tk[T].IsProc And (Tk[T].Owner = 4) Then
        Prn('Processus ' + PadL(IStr(T + 20), 2) + ' : en arri'#232're-plan : ' + Tk[T].Name);
  If N = 0 Then ;
End;

Function CmdWhich(Args : String) : LongInt;
Var P : String; E : TEnt; I : LongInt;
Begin
  CmdWhich := 0;
  If Not BArgs('FILE/A,NORES/S,RES/S,ALL/S', Args) Then Begin CmdWhich := 10; Exit; End;
  If (ShCur > 0) And ShFind(ShCur, BA.Str[0], P, E) Then
  Begin
    Prn(AmigaPath(P));
    Exit;
  End;
  P := BPath(BA.Str[0]);
  If (P <> '') And VStat(P, E) Then Begin Prn(AmigaPath(P)); Exit; End;
  For I := 0 To PathN - 1 Do
  Begin
    P := BPath(JoinPath(PathL[I], BA.Str[0]));
    If (P <> '') And VStat(P, E) Then Begin Prn(AmigaPath(P)); Exit; End;
  End;
  P := BPath('C:' + BA.Str[0]);
  If (P <> '') And VStat(P, E) Then Begin Prn(AmigaPath(P)); Exit; End;
  CmdWhich := 5;
End;

Function CmdPath(Args : String) : LongInt;
Var I, J : LongInt; P : String;
Begin
  CmdPath := 0;
  If Not BArgs('PATH/M,ADD/S,SHOW/S,RESET/S,REMOVE/S,QUIET/S', Args) Then Begin CmdPath := 10; Exit; End;
  If BA.Has[3] Then PathN := 0;
  For I := 0 To BA.MCount[0] - 1 Do
  Begin
    P := BPath(BMulti(0, I));
    If P = '' Then
    Begin
      If Not BA.Has[5] Then Prn(BName + ' : ' + BMulti(0, I) + ' introuvable');
      CmdPath := 10;
      Continue;
    End;
    If BA.Has[4] Then
    Begin
      For J := 0 To PathN - 1 Do
        If UpStr(PathL[J]) = UpStr(P) Then
        Begin
          PathL[J] := PathL[PathN - 1];
          Dec(PathN);
          Break;
        End;
    End
    Else If PathN < 16 Then
    Begin
      PathL[PathN] := P;
      Inc(PathN);
    End;
  End;
  If (BA.MCount[0] = 0) Or BA.Has[2] Then
  Begin
    Prn('R'#233'pertoire courant');
    For I := 0 To PathN - 1 Do Prn(AmigaPath(PathL[I]));
    Prn('C:');
  End;
End;

Function CmdSet(Args : String; Global : Boolean) : LongInt;
Var V, S : String; I : LongInt;
Begin
  CmdSet := 0;
  If Not BArgs('NAME,STRING/F,SAVE/S', Args) Then Begin CmdSet := 10; Exit; End;
  If BA.Str[0] = '' Then
  Begin
    If Global Then
    Begin
      If VList('RAM:Env') Then
        For I := 0 To EntN - 1 Do
          If Not Ent^[I].IsDir Then
          Begin
            S := Ent^[I].Name;
            If GetVarS(S, V) Then Prn(PadR(S, 16) + V);
            If Not VList('RAM:Env') Then Break;
          End;
    End
    Else For I := 0 To VarN - 1 Do Prn(PadR(VarName[I], 16) + VarVal[I]);
    Exit;
  End;
  If Not BA.Has[1] Then
  Begin
    If GetVarS(BA.Str[0], V) Then Prn(V) Else CmdSet := 5;
    Exit;
  End;
  S := Trim(BA.Str[1]);
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then S := Copy(S, 2, Length(S) - 2);
  SetVarS(BA.Str[0], S, Global);
  If Global And BA.Has[2] Then
  Begin
    { ENVARC: n'est pas modifiable (disque systeme en lecture) : ignore }
  End;
End;

Function CmdGet(Args : String) : LongInt;
Var V : String;
Begin
  CmdGet := 0;
  If Not BArgs('NAME/A', Args) Then Begin CmdGet := 10; Exit; End;
  If GetVarS(BA.Str[0], V) Then Prn(V) Else CmdGet := 5;
End;

Function CmdEcho(Args : String) : LongInt;
Var S : String; I, Fo : LongInt;
Begin
  CmdEcho := 0;
  If Not BArgs('/M,NOLINE/S,FIRST/K/N,LEN/K/N,TO/K', Args) Then Begin CmdEcho := 10; Exit; End;
  S := '';
  For I := 0 To BA.MCount[0] - 1 Do
  Begin
    If I > 0 Then S := S + ' ';
    S := S + BMulti(0, I);
  End;
  If BA.Has[2] Then S := Copy(S, MaxL(1, BA.Num[2]), 255);
  If BA.Has[3] Then S := Copy(S, 1, MaxL(0, BA.Num[3]));
  If Not BA.Has[1] Then S := S + Chr(10);
  If BA.Has[4] Then
  Begin
    Fo := OpenX(BA.Str[4], 1006);
    If Fo = 0 Then Begin CmdEcho := BErr(205); Exit; End;
    WriteS(Fo, S);
    CloseX(Fo);
  End
  Else Pr(S);
End;

Function CmdResident(Args : String) : LongInt;
Var I : LongInt; S : String;
Begin
  CmdResident := 0;
  If Not BArgs('NAME,FILE,REMOVE/S,ADD/S,REPLACE/S,PURE=FORCE/S,SYSTEM/S', Args) Then Begin CmdResident := 10; Exit; End;
  If BA.Str[0] <> '' Then
  Begin
    Prn(BName + ' : les commandes int'#233'gr'#233'es sont toujours r'#233'sidentes');
    Exit;
  End;
  Prn('Nom                 Utilisation');
  S := '';
  For I := 1 To NBuiltin Do
    If Builtins[I].Kind = VK_CMD Then
      Prn(PadR(Builtins[I].Name, 20) + 'INTERNE');
End;

Function CmdCpu(Args : String) : LongInt;
Var F : LongInt; S : String;
Begin
  CmdCpu := 0;
  F := SRW(EB + 296);
  If (F And 2) <> 0 Then S := 'Syst'#232'me : 68020' Else S := 'Syst'#232'me : 68000';
  S := S + ' (sans FPU, sans MMU)  Fr'#233'quence : ';
  If (F And 2) <> 0 Then S := S + '14 MHz' Else S := S + '7 MHz';
  Prn(S);
  If Args = '' Then ;
End;

Function CmdFormat(Args : String) : LongInt;
Var D, Path : String;
Begin
  CmdFormat := 0;
  If Not BArgs('DRIVE/K/A,NAME/K/A,OFS/S,FFS/S,NOICONS/S,QUICK/S,INTL/S,NOINTL/S', Args) Then Begin CmdFormat := 10; Exit; End;
  D := UpStr(BA.Str[0]);
  If (D <> 'DF0:') And (D <> 'DF0') Then
  Begin
    Prn(BName + ' : seul le lecteur DF0: peut '#234'tre format'#233);
    CmdFormat := 20;
    Exit;
  End;
  If DfIn And DfProt Then Begin CmdFormat := BErr(214); Exit; End;
  If DfIn Then Path := DfPath Else Path := HostRoot + HSep + 'VIERGE.ADF';
  Prn('Formatage du disque en DF0: (' + BA.Str[1] + ')...');
  If Not DfFormat(Path, Copy(BA.Str[1], 1, 30)) Then Begin CmdFormat := BErr(221); Exit; End;
  If Not BA.Has[4] Then ;
  Prn('Initialisation du disque... termin'#233'.');
  DosListBuild;
  WbDiskChanged;
End;

Function CmdRelabel(Args : String) : LongInt;
Var D : String;
Begin
  CmdRelabel := 0;
  If Not BArgs('DRIVE/A,NAME/A', Args) Then Begin CmdRelabel := 10; Exit; End;
  D := UpStr(BA.Str[0]);
  If (D <> '') And (D[Length(D)] = ':') Then D := Copy(D, 1, Length(D) - 1);
  If (D = 'DF0') Or (DfIn And (D = UpStr(DfName))) Then
  Begin
    If Not DfIn Then Begin CmdRelabel := BErr(226); Exit; End;
    If DfProt Then Begin CmdRelabel := BErr(214); Exit; End;
    DfName := Copy(BA.Str[1], 1, 30);
    DfDirty := True;
    DosListBuild;
    WbDiskChanged;
    Exit;
  End;
  CmdRelabel := BErr(214);
End;

Function CmdLock(Args : String) : LongInt;
Var D : String;
Begin
  CmdLock := 0;
  If Not BArgs('DRIVE/A,ON/S,OFF/S,PASSKEY', Args) Then Begin CmdLock := 10; Exit; End;
  D := UpStr(BA.Str[0]);
  If (D = 'DF0:') Or (D = 'DF0') Then
  Begin
    If Not DfIn Then Begin CmdLock := BErr(226); Exit; End;
    If BA.Has[2] Then DfProt := False Else DfProt := True;
    Exit;
  End;
  Prn(BName + ' : seul DF0: peut '#234'tre verrouill'#233);
  CmdLock := 10;
End;

Function CmdBreak(Args : String) : LongInt;
Var I, Sig, T, Ch : LongInt;
Begin
  CmdBreak := 0;
  If Not BArgs('PROCESS/A/N,ALL/S,C/S,D/S,E/S,F/S', Args) Then Begin CmdBreak := 10; Exit; End;
  Sig := 0;
  If BA.Has[2] Then Sig := Sig Or $1000;
  If BA.Has[3] Then Sig := Sig Or $2000;
  If BA.Has[4] Then Sig := Sig Or $4000;
  If BA.Has[5] Then Sig := Sig Or $8000;
  If BA.Has[1] Then Sig := $F000;
  If Sig = 0 Then Sig := $1000;
  For I := 1 To MaxApp Do
    If Ap[I].Used And (Ap[I].Kind = AK_SHELL) And (ShNum[I] = BA.Num[0]) Then
    Begin
      T := ShChild[I];
      If (T >= 0) And (Tk[T].State <> TK_FREE) Then SignalTask(Tk[T].Adr, Sig);
      If (Sig And $1000) <> 0 Then Ch := 3 Else Ch := 4;
      HEvPush(I, 0, $7FFF0002, Ch, 0, 0, 0, 0);
      Exit;
    End;
  T := BA.Num[0] - 20;
  If (T >= 0) And (T < MaxTask) And (Tk[T].State <> TK_FREE) Then
  Begin
    SignalTask(Tk[T].Adr, Sig);
    Exit;
  End;
  Prn(BName + ' : le processus ' + IStr(BA.Num[0]) + ' n''existe pas');
  CmdBreak := 10;
End;

Function CmdCd(Args : String) : LongInt;
Var P : String; E : TEnt; Pt, L : LongInt;
Begin
  CmdCd := 0;
  If Not BArgs('DIR', Args) Then Begin CmdCd := 10; Exit; End;
  If BA.Str[0] = '' Then Begin Prn(AmigaPath(CurDir)); Exit; End;
  P := BPath(BA.Str[0]);
  If (P = '') Or Not VStat(P, E) Or Not E.IsDir Then Begin CmdCd := BErr(205); Exit; End;
  Pt := CurTaskAdr;
  If (Pt <> 0) And (SRB(Pt + 8) = NT_PROCESS) Then
  Begin
    L := SRL(Pt + 152);
    SWL(Pt + 152, LockNew(P, -2));
    If L <> 0 Then LockFree(L);
  End;
End;

Function CmdWait(Args : String) : LongInt;
Var T, K : LongInt;
Begin
  CmdWait := 0;
  T := CurT;
  If T < 0 Then Exit;
  If (Pend[T].Op = 1) And Pend[T].Done Then
  Begin
    Pend[T].Op := 0;
    Exit;
  End;
  If Not BArgs('N/N,SEC=SECS/S,MIN=MINS/S,UNTIL/K', Args) Then Begin CmdWait := 10; Exit; End;
  K := 1;
  If BA.Has[0] Then K := BA.Num[0];
  If BA.Has[2] Then K := K * 60;
  Pend[T].Op := 1; Pend[T].Done := False;
  Pend[T].Val := NowMs + K * 1000;
  Tk[T].WaitFrames := K * 50;
  If Not BlockRetry(TK_BLOCK, 0) Then Exit;
  While NowMs < Pend[T].Val Do SpinLine;
  Pend[T].Op := 0;
End;

{ ---------------------------------------------------------- aiguillage }

Function BuiltinCmd(Id : LongInt; Args : String; Fin, Fout : LongInt) : LongInt;
Var I, Rc, OldOut, OldIn : LongInt; OldName : String; St : Boolean;
Begin
  OldOut := BOut; OldIn := BIn; OldName := BName;
  BOut := Fout; BIn := Fin;
  BName := '';
  For I := 1 To NBuiltin Do
    If (Builtins[I].Kind = VK_CMD) And (Builtins[I].Id = Id) Then BName := Builtins[I].Name;
  SetIoErr(0);
  Rc := 0;
  Case Id Of
    1 : Rc := CmdAssign(Args);
    2 : Rc := CmdAvail(Args);
    3 : Rc := CmdBreak(Args);
    4 : Rc := CmdCd(Args);
    5 : If BArgs('PRI/A/N,PROCESS/K/N', Args) Then
        Begin
          If (CurT >= 0) Then SWB(Tk[CurT].Adr + 9, BA.Num[0]);
        End
        Else Rc := 10;
    6 : Rc := CmdCopy(Args);
    7 : Rc := CmdDate(Args);
    8 : Rc := CmdDelete(Args);
    9 : Rc := CmdDir(Args);
    10 : Begin
           If BArgs('DRIVE/A', Args) Then WbDiskChanged Else Rc := 10;
         End;
    11 : Rc := CmdEcho(Args);
    12 : If BArgs('FILE/A,SIZE/N,WITH/K,WINDOW/K,TABS/N,WIDTH=COLS/N,HEIGHT=ROWS/N', Args) Then
           ToolRun(32, BA.Str[0], '')
         Else Rc := 10;
    13, 14, 15, 16, 19, 23, 26, 34, 36, 46, 56, 57, 62 : ;
    17 : Rc := CmdEval(Args);
    18 : If BArgs('FILE/A,ARGS/F', Args) Then
         Begin
           I := ShellOpen(SM_BACK, '', '', '');
           If I > 0 Then ShLine(I, 'Execute ' + Args);
         End
         Else Rc := 10;
    20 : Rc := CmdFormat(Args);
    21, 22 : Rc := CmdGet(Args);
    24 : Rc := CmdInfo(Args);
    25 : Rc := CmdJoin(Args);
    27 : Rc := CmdList(Args);
    28 : Rc := CmdMakeDir(Args);
    29 : Begin Prn(BName + ' : les liens ne sont pas g'#233'r'#233's par ce syst'#232'me de fichiers'); Rc := 10; End;
    30 : If BArgs('DEVICE/M,FROM/K', Args) Then
         Begin
           For I := 0 To BA.MCount[0] - 1 Do
             If Pos(UpStr(BMulti(0, I)), 'DF0: DH0: RAM: CON: RAW: NIL: DF0 DH0 RAM') > 0 Then
               Prn(BName + ' : ' + BMulti(0, I) + ' est d'#233'j'#224' mont'#233)
             Else
             Begin
               Prn(BName + ' : ' + BMulti(0, I) + ' : p'#233'riph'#233'rique inconnu (pas de DEVS:DOSDrivers)');
               Rc := 10;
             End;
         End
         Else Rc := 10;
    31, 32 : ToolRun(40, Args, '');
    33 : Rc := CmdPath(Args);
    35 : Rc := CmdProtect(Args);
    37 : Rc := CmdRelabel(Args);
    38 : Rc := CmdRename(Args);
    39 : Rc := CmdResident(Args);
    40 : Begin
           If RunCmdLine(Args, OpenX('NIL:', 1005), Fout, True, St) = 0 Then ;
         End;
    41 : Rc := CmdSearch(Args);
    42 : Rc := CmdSet(Args, False);
    43 : If BArgs('LOAD/S,SAVE/S,RESET/S', Args) Then
         Begin
           If BA.Has[0] Or BA.Has[2] Then ClockOfs := 0;
           If BA.Has[1] Then Prn(BName + ' : l''horloge de l''Amiga suit celle d''OS2-Zero');
         End
         Else Rc := 10;
    44 : If BArgs('FILE/A,DATE,TIME', Args) Then
         Begin
           Prn(BName + ' : les dates des fichiers suivent celles d''OS2-Zero');
           Rc := 5;
         End
         Else Rc := 10;
    45 : Rc := CmdSet(Args, True);
    47 : Rc := CmdSort(Args);
    48 : If BArgs('SIZE/N', Args) Then
         Begin
           If Not BA.Has[0] Then Prn('Taille actuelle de la pile : 8192 octets');
         End
         Else Rc := 10;
    49 : Rc := CmdStatus(Args);
    50 : Rc := CmdType(Args);
    51 : If BArgs('NAME', Args) Then DelVarS(BA.Str[0], False) Else Rc := 10;
    52 : If BArgs('NAME', Args) Then DelVarS(BA.Str[0], True) Else Rc := 10;
    53 : Rc := CmdVersion(Args);
    54 : Rc := CmdWait(Args);
    55 : Rc := CmdWhich(Args);
    58 : Rc := 0;
    59 : Rc := CmdCpu(Args);
    60 : Rc := AsmCmd(Args, Fin, Fout);
    61 : Pr(Chr(12));
    63 : If WbScr <> 0 Then Prn(BName + ' : le Workbench est d'#233'j'#224' ouvert') Else WbOpenReq;
    64 : Rc := CmdLock(Args);
    65 : If BArgs('FILE/A', Args) Then ShellCmdWindow('Execute "' + BA.Str[0] + '"', True) Else Rc := 10;
    66 : BeepN := 6;
    67 : If BArgs('QUIET/S,NOCACHE/S,REVERSE/S', Args) Then
         Begin
           If Not BA.Has[0] Then Prn('SetPatch 40.16 : aucune correction n'#233'cessaire');
         End
         Else Rc := 10;
  Else
    Begin
      Prn(BName + ' : commande inconnue');
      Rc := 20;
    End;
  End;
  BOut := OldOut; BIn := OldIn; BName := OldName;
  BuiltinCmd := Rc;
End;
{ ==================================================================== }
{ Aiguillage des programmes integres, demarrage depuis le Workbench     }
{ ==================================================================== }

Procedure ToolOpen(Id : LongInt; Args, Path : String); Forward;
Procedure ToolEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt); Forward;
Procedure ToolTick(A : LongInt); Forward;

{ programme integre (Id du tableau Builtins) ; Path : son fichier }
Procedure ToolRun(Id : LongInt; Args, Path : String);
Var A : LongInt; W, F, C : String;
Begin
  If Id = 40 Then
  Begin
    C := CurDir;
    { Shell, NewShell [WINDOW] [FROM] }
    W := ''; F := '';
    If (Args <> '') And (ArgParse('WINDOW,FROM', Args, ShA) = 0) Then
    Begin
      W := ShA.Str[0]; F := ShA.Str[1];
    End;
    If Copy(UpStr(W), 1, 4) = 'CON:' Then W := Copy(W, 5, 200);
    If F = '' Then F := 'WB:S/Shell-Startup' Else F := Resolve(F, C);
    A := ShellOpen(SM_CON, F, '', W);
    If (A > 0) And (C <> '') Then ShDir[A] := C;
    If A = 0 Then Notice('AmigaShell', 'Impossible d''ouvrir la fen'#234'tre du Shell.');
    Exit;
  End;
  ToolOpen(Id, Args, Path);
End;

{ fin d'un processus (TaskEnded) }
Procedure ChildDone(Owner, Id, Code : LongInt);
Begin
  Case Owner Of
    1 : ShChildDone(Id, Code);
    3 : ParentWake(Id, Code);
  End;
End;

{ evenements des fenetres de l'hote }
Procedure AppEvent(App, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Begin
  If App >= APP_CON Then
  Begin
    If App - APP_CON <= MaxCon Then ConEvent(App - APP_CON, Cls, Code, IAdr);
    Exit;
  End;
  If (App < 1) Or (App > MaxApp) Or Not Ap[App].Used Then Exit;
  Case Ap[App].Kind Of
    0 : ;
    AK_WB : WbEvent(Wi, Cls, Code, Qu, IAdr, Mx, My);
    AK_SHELL : ShEvent(App, Cls, Code);
    AK_FREQ : FreqEvent(App, Cls, Code, IAdr, Mx, My);
    AK_ASK : AskEvent(App, Cls, Code, IAdr);
    AK_INFO : InfoEvent(App, Cls, Code, IAdr);
  Else
    ToolEvent(App, Wi, Cls, Code, Qu, IAdr, Mx, My);
  End;
End;

Procedure BeepTick; Forward;

{ les grands tableaux sont sur le tas : l'image du programme (SizeOfImage)
  doit rester sous 4 Mo, la fenetre d'un processus d'OS2-Zero }
Procedure HeapInit;
Begin
  If Nd = Nil Then Nd := BigMem(SizeOf(TNdArr));
  If Ent = Nil Then Ent := BigMem(SizeOf(TEntArr));
  If WbEnts = Nil Then WbEnts := BigMem(SizeOf(TEntArr));
  If MatchList = Nil Then MatchList := BigMem(SizeOf(TMatchArr));
  If SortL = Nil Then SortL := BigMem(SizeOf(TSortArr));
  If SkKey = Nil Then SkKey := BigMem(SizeOf(TSkKeyArr));
  If SkVal = Nil Then SkVal := BigMem(SizeOf(TSkValArr));
End;

Procedure AppsTick;
Var A : LongInt;
Begin
  BeepTick;
  For A := 1 To MaxApp Do
    If Ap[A].Used Then
      Case Ap[A].Kind Of
        AK_SHELL : ShTick(A);
        AK_WB : WbTick;
        AK_ASK, AK_INFO, AK_FREQ, 0 : ;
      Else
        ToolTick(A);
      End;
End;

{ ---------------------------------------------------------- WBStartup }

{ lance un programme HUNK depuis le Workbench (message WBStartup) }
Function RunHunkWb(Path, Proj : String) : Boolean;
Var Seg, P, M, Al, N, St : LongInt; Pa : TProcArgs; D : LongInt;
Begin
  RunHunkWb := False;
  Seg := LoadSegX(Path);
  If Seg = 0 Then Exit;
  St := 16384;
  D := IconLoad(Path);
  If D <> 0 Then
  Begin
    If SRL(D + 74) >= 4096 Then St := MinL(SRL(D + 74), 262144);
    FreeDObj(D);
  End;
  ProcDefaults(Pa);
  Pa.Name := BaseName(Path); Pa.Seg := Seg; Pa.FreeSeg := True;
  Pa.Stack := St;
  Pa.Dir := LockNew(ParentPath(Path), -2);
  Pa.HomeDir := LockNew(ParentPath(Path), -2);
  Pa.Owner := 2; Pa.OwnerId := 0;
  P := MakeProcess(Pa);
  If P = 0 Then Exit;
  If Proj <> '' Then N := 2 Else N := 1;
  M := AllocMemX(40, MEMF_PUBLIC Or MEMF_CLEAR);
  Al := AllocMemX(8 * N, MEMF_PUBLIC Or MEMF_CLEAR);
  SWB(M + 8, 5);
  SWL(M + 14, WbPort);
  SWW(M + 18, 40);
  SWL(M + 20, P + 92);
  SWL(M + 24, Seg);
  SWL(M + 28, N);
  SWL(M + 32, 0);
  SWL(M + 36, Al);
  SWL(Al, LockNew(ParentPath(Path), -2));
  SWL(Al + 4, NewStr(BaseName(Path)));
  If N = 2 Then
  Begin
    SWL(Al + 8, LockNew(ParentPath(Proj), -2));
    SWL(Al + 12, NewStr(BaseName(Proj)));
  End;
  PutMsgX(P + 92, M, 5);
  RunHunkWb := True;
End;

{ le programme a rendu son message WBStartup }
Procedure WbStartupDone(Msg : LongInt);
Var N, Al, I : LongInt;
Begin
  If Msg = 0 Then Exit;
  N := SRL(Msg + 28); Al := SRL(Msg + 36);
  If (N < 0) Or (N > 16) Then Exit;
  For I := 0 To N - 1 Do
  Begin
    If SRL(Al + I * 8) <> 0 Then LockFree(SRL(Al + I * 8));
    If SRL(Al + I * 8 + 4) <> 0 Then FreeVecX(SRL(Al + I * 8 + 4));
  End;
  If Al <> 0 Then FreeMemX(Al, 8 * N);
  FreeMemX(Msg, 40);
End;

{ workbench.library : AppWindow, AppIcon, AppMenuItem (acceptes) }
Var
  WbAppN : LongInt;

Procedure WbFn(K : LongInt);
Begin
  Case K Of
    8, 10, 12 : Begin Inc(WbAppN); R[0] := $00F00000 + WbAppN; End;   { AddApp... : poignee }
    9, 11, 13 : R[0] := DOSTRUE;
    15 : R[0] := 0;                                                   { WBInfo }
    16 : R[0] := 0;
  Else
    R[0] := 0;
  End;
End;

{ ---------------------------------------------------------- remise a zero }

Procedure ResetHostState;
Var I, L : LongInt;
Begin
  { memoire de l'hote tenue par les programmes integres }
  For I := 1 To MaxApp Do
  Begin
    If Ap[I].Used And (Ap[I].Txt <> Nil) Then BigFree(Ap[I].Txt, Ap[I].TxtCap + 16);
    For L := 1 To MaxLvl2 Do
      If (L <= SkN[I]) And (SkBuf[I, L] <> Nil) Then BigFree(SkBuf[I, L], SkLen[I, L] + 16);
  End;
  For I := 1 To MaxScr Do
    If (Sc[I].A <> 0) And (Sc[I].Own <> Nil) Then BigFree(Sc[I].Own, Sc[I].W * Sc[I].H + 16);
  For I := 1 To MaxVF Do
  Begin
    If VF[I].Kind = VF_HOST Then HClose(VF[I].H);
    If (VF[I].Kind = VF_TEXT) And (VF[I].Txt <> Nil) Then BigFree(VF[I].Txt, VF[I].TxtLen + 16);
  End;
  FillChar(VF, SizeOf(VF), 0);
  FillChar(LockA, SizeOf(LockA), 0);
  FillChar(Ap, SizeOf(Ap), 0);
  FillChar(SkN, SizeOf(SkN), 0);
  FillChar(SkBuf, SizeOf(SkBuf), 0);
  FillChar(Sc, SizeOf(Sc), 0);
  FillChar(Wn, SizeOf(Wn), 0);
  FillChar(Cn, SizeOf(Cn), 0);
  FillChar(Rq, SizeOf(Rq), 0);
  FillChar(Gt, SizeOf(Gt), 0);
  FillChar(Dr, SizeOf(Dr), 0);
  FillChar(Ic, SizeOf(Ic), 0);
  ScN := 0; WbScr := 0; ActW := 0; HEvN := 0;
  WbApp := 0; WbAppN := 0;
  ShCur := 0; HostActive := False;
  VarN := 0; AlN := 0; PathN := 0; CliCount := 0;
  DragI := -1; DragSt := 0;
End;
{ ==================================================================== }
{ Preferences (tiroir Prefs) : treize editeurs                          }
{ ==================================================================== }
{ Les reglages sont des paires CLE=valeur (entiers) gardees dans CfgK /
  CfgV et ecrites dans C:\AMIGA\AMIGA.CFG (fichier cache du Workbench).
  Chaque editeur copie les valeurs qui le concernent dans Ap[A].V (PnGet),
  les montre par des gadgets GadTools, puis les remet dans la table
  (PnPut) quand on choisit Enregistrer (table + fichier) ou Utiliser
  (table seule). PrefsApply applique la table au systeme : couleurs du
  Workbench et du pointeur, mode et profondeur de l'ecran (le Workbench
  est rouvert), motif du fond, delai du double clic, boutons de la
  souris, bip, police des editeurs de texte. Annuler rend l'etat d'avant
  (les editeurs Palette et Pointer montrent les couleurs en direct). }

Const
  MaxCfg = 80;
  PG_SAVE = 37; PG_USE = 38; PG_CANCEL = 39;
  PREFS_MENU = 'Projet|Ouvrir...,O|Enregistrer sous...,A|-|Quitter,Q;' +
    #201'dition|Valeurs par d'#233'faut,D|Derni'#232'res valeurs enregistr'#233'es,L|R'#233'tablir,R';
  MoisNoms : Array[1..12] Of String[10] = ('Janvier', 'F'#233'vrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Ao'#251't', 'Septembre', 'Octobre', 'Novembre', 'D'#233'cembre');
  PalPresets : Array[0..4, 0..7] Of LongInt = (
    ($AAA, $000, $FFF, $68B, $999, $BBB, $BA9, $FBA),
    ($05A, $FFF, $002, $F80, $38C, $7AE, $FC6, $C40),
    ($999, $000, $FFF, $666, $777, $BBB, $CCC, $444),
    ($CB9, $310, $FFE, $963, $A86, $DCA, $EDB, $742),
    ($000, $FFF, $888, $0C0, $333, $AAA, $0F0, $060));

Type
  TCfgK = Array[0..MaxCfg - 1] Of String[15];
  TCfgV = Array[0..MaxCfg - 1] Of LongInt;

Var
  CfgK : TCfgK;
  CfgV : TCfgV;
  CfgN : LongInt;
  TxtBig : Boolean;                         { police des editeurs : plaque 16 }
  BeepVol, BeepHz, BeepLen, BeepT, BeepMem : LongInt;
  CfgBakK : TCfgK;
  CfgBakV : TCfgV;
  CfgBakN : LongInt;

Function CfgIdx(K : String) : LongInt;
Var I : LongInt;
Begin
  CfgIdx := -1;
  For I := 0 To CfgN - 1 Do
    If CfgK[I] = K Then
    Begin
      CfgIdx := I;
      Exit;
    End;
End;

Function CfgGet(K : String; D : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := CfgIdx(K);
  If I >= 0 Then CfgGet := CfgV[I] Else CfgGet := D;
End;

Procedure CfgSet(K : String; V : LongInt);
Var I : LongInt;
Begin
  I := CfgIdx(K);
  If I < 0 Then
  Begin
    If CfgN >= MaxCfg Then Exit;
    I := CfgN; Inc(CfgN);
    CfgK[I] := K;
  End;
  CfgV[I] := V;
End;

Procedure CfgBackup;
Begin
  CfgBakK := CfgK; CfgBakV := CfgV; CfgBakN := CfgN;
End;

Procedure CfgRestore;
Begin
  CfgK := CfgBakK; CfgV := CfgBakV; CfgN := CfgBakN;
End;

{ lignes CLE=valeur d'un tampon (fusionnees dans la table) }
Procedure CfgParse(B : PBytes; Len : LongInt);
Var I, P : LongInt; L : String;
Begin
  L := '';
  For I := 0 To Len Do
    If (I = Len) Or (B^[I] = 10) Or (B^[I] = 13) Then
    Begin
      P := Pos('=', L);
      If (P > 1) And (L[1] <> ';') Then CfgSet(UpStr(Trim(Copy(L, 1, P - 1))), SVal(Trim(Copy(L, P + 1, 40)), 0));
      L := '';
    End
    Else If Length(L) < 80 Then L := L + Chr(B^[I]);
End;

Function CfgText(Var Len : LongInt) : PBytes;
Var B : PBytes; I, K : LongInt; L : String;
Begin
  B := BigMem(CfgN * 32 + 128);
  Len := 0;
  L := '; Reglages de l''Amiga d''OS2-Zero (Prefs)' + Chr(10);
  For K := 1 To Length(L) Do Begin B^[Len] := Ord(L[K]); Inc(Len); End;
  For I := 0 To CfgN - 1 Do
  Begin
    L := CfgK[I] + '=' + IStr(CfgV[I]) + Chr(10);
    For K := 1 To Length(L) Do Begin B^[Len] := Ord(L[K]); Inc(Len); End;
  End;
  CfgText := B;
End;

Function CfgLoadHost : Boolean;
Var B : PBytes; Len : LongInt;
Begin
  CfgLoadHost := False;
  If Not HLoad(HostRoot + HSep + 'AMIGA.CFG', B, Len) Then Exit;
  CfgParse(B, Len);
  BigFree(B, Len + 16);
  CfgLoadHost := True;
End;

Function CfgSaveHost : Boolean;
Var B : PBytes; Len, H : LongInt;
Begin
  CfgSaveHost := False;
  B := CfgText(Len);
  H := HCreate(HostRoot + HSep + 'AMIGA.CFG');
  If H <> -1 Then
  Begin
    CfgSaveHost := HWrite(H, B^, Len) = Len;
    HClose(H);
  End;
  BigFree(B, CfgN * 32 + 128);
End;

{ ---------------------------------------------------------- application }

{ bip sonore : un carre de 16 echantillons sur la voix 0 de Paula }
Procedure BeepSound;
Var I, Per : LongInt;
Begin
  If BeepMem = 0 Then Exit;
  For I := 0 To 15 Do
    If I < 8 Then SWB(BeepMem + I, 100) Else SWB(BeepMem + I, 156);
  Per := 3546895 Div (MaxL(100, BeepHz) * 16);
  If Per < 124 Then Per := 124;
  CustWW($A0, (BeepMem Shr 16) And $FFFF);
  CustWW($A2, BeepMem And $FFFF);
  CustWW($A4, 8);
  CustWW($A6, Per);
  CustWW($A8, MinL(64, MaxL(0, BeepVol)));
  CustWW($96, $8201);
  BeepT := MaxL(1, BeepLen);
End;

Procedure BeepTick;
Begin
  If BeepT > 0 Then
  Begin
    Dec(BeepT);
    If BeepT = 0 Then CustWW($96, $0001);
  End;
End;

Procedure WbReopen;
Begin
  If WbScr = 0 Then Exit;
  If WbCloseReq Then WbOpenReq;
End;

Procedure ScrColorsLive;
Var S, I, N : LongInt;
Begin
  For S := 1 To MaxScr Do
    If Sc[S].A <> 0 Then
    Begin
      For I := 0 To 2 Do SetRGB4X(Sc[S].Vp, 17 + I, PtrCols[I]);
      If S = WbScr Then
      Begin
        N := 1 Shl MinL(3, Sc[S].Dep);
        For I := 0 To N - 1 Do SetRGB4X(Sc[S].Vp, I, WbColors[I]);
      End;
      VpColorsChanged(Sc[S].Vp);
    End;
End;

Procedure PrefsApply(Live : Boolean);
Var I, M, D : LongInt;
Begin
  For I := 0 To 7 Do WbColors[I] := CfgGet('COL' + IStr(I), WbDefCol[I]);
  For I := 0 To 3 Do WbCols[I] := WbColors[I];
  PtrCols[0] := CfgGet('PTR0', $D22); PtrCols[1] := CfgGet('PTR1', $000); PtrCols[2] := CfgGet('PTR2', $FCA);
  WbPatN := CfgGet('WBPAT', 0); WbPatFg := CfgGet('WBPATFG', 3); WbPatBg := CfgGet('WBPATBG', 0);
  WbPatOn := WbPatN > 0;
  DblMs := CfgGet('DBLMS', 500);
  MouseSwap := CfgGet('MSWAP', 0) <> 0;
  BeepMode := CfgGet('BEEPMODE', 0); BeepVol := CfgGet('BEEPVOL', 40);
  BeepHz := CfgGet('BEEPHZ', 880); BeepLen := CfgGet('BEEPLEN', 8);
  TxtBig := CfgGet('TXTFONT', 0) = 1;
  M := MinL(3, MaxL(0, CfgGet('WBMODE', 0)));
  D := MinL(3, MaxL(1, CfgGet('WBDEPTH', 2)));
  If Not Live Then
  Begin
    WbMode := M; WbDepth := D;
    Exit;
  End;
  ScrColorsLive;
  If (M <> WbMode) Or (D <> WbDepth) Then
  Begin
    WbMode := M; WbDepth := D;
    WbReopen;
  End
  Else WbRedrawAll;
End;

Procedure PrefsLoad;
Begin
  CfgN := 0;
  If CfgLoadHost Then ;
  PrefsApply(False);
  ClockOfs := CfgGet('CLOCKOFS', 0);
  BeepMem := AllocMemX(16, MEMF_CHIP Or MEMF_CLEAR);
  BeepT := 0;
End;

{ demande du frontal (menu Machine -> Resolution du Workbench) }
Procedure WbChangeMode(M : LongInt);
Begin
  If (M < 0) Or (M > 3) Then Exit;
  CfgSet('WBMODE', M);
  If M = WbMode Then Exit;
  WbMode := M;
  WbReopen;
End;

{ ---------------------------------------------------------- dessin }

Procedure PT(A, X, Y : LongInt; S : String);
Var Wi : LongInt;
Begin
  Wi := Ap[A].Wi;
  WText(Wi, WIx(Wi) + X, WIy(Wi) + Y, S, WPen(Wi, P_TEXT), WPen(Wi, P_BACK), True);
End;

Procedure PBox(A, X1, Y1, X2, Y2, Pen : LongInt);
Var Wi : LongInt;
Begin
  Wi := Ap[A].Wi;
  WFill(Wi, WIx(Wi) + X1, WIy(Wi) + Y1, WIx(Wi) + X2, WIy(Wi) + Y2, Pen);
End;

Procedure PBev(A, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var Wi : LongInt;
Begin
  Wi := Ap[A].Wi;
  WBevel(Wi, WIx(Wi) + X1, WIy(Wi) + Y1, WIx(Wi) + X2, WIy(Wi) + Y2, Up);
End;

Procedure PLine(A, X1, Y1, X2, Y2, Pen : LongInt);
Var Wi, R : LongInt;
Begin
  Wi := Ap[A].Wi;
  R := WRp(Wi);
  WSetPen(R, Pen, 0, JAM1);
  RpSet(R);
  If GOk Then
  Begin
    GLine(WIx(Wi) + X1, WIy(Wi) + Y1, WIx(Wi) + X2, WIy(Wi) + Y2);
    GDone;
  End;
End;

Function Hex3(C : LongInt) : String;
Begin
  Hex3 := '$' + HexN(C And $FFF, 3);
End;

{ ---------------------------------------------------------- editeurs }

Function PrefsTitle(K : LongInt) : String;
Begin
  Case K Of
    10 : PrefsTitle := 'Heure';
    11 : PrefsTitle := 'Palette';
    12 : PrefsTitle := 'Mode de l'''#233'cran';
    13 : PrefsTitle := 'Pays et langue';
    14 : PrefsTitle := 'Pointeur';
    15 : PrefsTitle := 'Motif du Workbench';
    16 : PrefsTitle := 'Souris et clavier';
    17 : PrefsTitle := 'Polices';
    18 : PrefsTitle := 'Son';
    19 : PrefsTitle := 'Port s'#233'rie';
    20 : PrefsTitle := 'Imprimante';
    21 : PrefsTitle := 'Intuition';
    22 : PrefsTitle := 'Surbalayage';
  Else
    PrefsTitle := 'Pr'#233'f'#233'rences';
  End;
End;

Function MonthLen(Y, M : LongInt) : LongInt;
Begin
  MonthLen := DaysOf(Y + Ord(M = 12), (M Mod 12) + 1, 1) - DaysOf(Y, M, 1);
End;

{ valeurs de la table -> Ap[A].V }
Procedure PnGet(A : LongInt);
Var K, I, D, Mi, T : LongInt;
Begin
  K := Ap[A].Kind;
  FillChar(Ap[A].V, SizeOf(Ap[A].V), 0);
  Case K Of
    10 : Begin
           NowStamp(D, Mi, T);
           YmdOf(D, Ap[A].V[0], Ap[A].V[1], Ap[A].V[2]);
           Ap[A].V[3] := Mi Div 60; Ap[A].V[4] := Mi Mod 60;
         End;
    11 : Begin
           For I := 0 To 7 Do Ap[A].V[I] := CfgGet('COL' + IStr(I), WbDefCol[I]);
           Ap[A].V[9] := 1 Shl WbDepth;
           Ap[A].V[8] := MinL(Ap[A].V[8], Ap[A].V[9] - 1);
         End;
    12 : Begin Ap[A].V[0] := CfgGet('WBMODE', 0); Ap[A].V[1] := CfgGet('WBDEPTH', 2); End;
    13 : Begin Ap[A].V[0] := CfgGet('COUNTRY', 0); Ap[A].V[1] := CfgGet('LANG', 0); Ap[A].V[2] := CfgGet('TZ', 1) + 12; End;
    14 : Begin
           Ap[A].V[0] := CfgGet('PTR0', $D22); Ap[A].V[1] := CfgGet('PTR1', $000); Ap[A].V[2] := CfgGet('PTR2', $FCA);
         End;
    15 : Begin Ap[A].V[0] := CfgGet('WBPAT', 0); Ap[A].V[1] := CfgGet('WBPATFG', 3); Ap[A].V[2] := CfgGet('WBPATBG', 0); End;
    16 : Begin Ap[A].V[0] := CfgGet('DBLMS', 500) Div 100; Ap[A].V[1] := CfgGet('MSWAP', 0); End;
    17 : Ap[A].V[0] := CfgGet('TXTFONT', 0);
    18 : Begin
           Ap[A].V[0] := CfgGet('BEEPMODE', 0); Ap[A].V[1] := CfgGet('BEEPVOL', 40);
           Ap[A].V[2] := CfgGet('BEEPHZ', 880) Div 10; Ap[A].V[3] := CfgGet('BEEPLEN', 8);
         End;
    19 : Begin
           Ap[A].V[0] := CfgGet('SERBAUD', 3); Ap[A].V[1] := CfgGet('SERBITS', 1); Ap[A].V[2] := CfgGet('SERPAR', 0);
           Ap[A].V[3] := CfgGet('SERSTOP', 0); Ap[A].V[4] := CfgGet('SERHS', 1);
         End;
    20 : Begin
           Ap[A].V[0] := CfgGet('PRTYPE', 0); Ap[A].V[1] := CfgGet('PRPORT', 0); Ap[A].V[2] := CfgGet('PRPAPER', 0);
           Ap[A].V[3] := CfgGet('PRQUAL', 1); Ap[A].V[4] := CfgGet('PRLM', 5);
         End;
    21 : Begin
           Ap[A].V[0] := CfgGet('ICSCRKEY', 1); Ap[A].V[1] := CfgGet('ICMENUPTR', 0);
           Ap[A].V[2] := CfgGet('ICDRAG', 1); Ap[A].V[3] := CfgGet('ICCOERCE', 1);
         End;
    22 : Begin Ap[A].V[0] := CfgGet('OVTXTW', 0); Ap[A].V[1] := CfgGet('OVTXTH', 0); End;
  End;
End;

{ Ap[A].V -> table }
Procedure PnPut(A : LongInt);
Var K, I, Tg, Hs, Hd, Hm, Ht : LongInt;
Begin
  K := Ap[A].Kind;
  Case K Of
    10 : Begin
           Tg := DaysOf(Ap[A].V[0], Ap[A].V[1], Ap[A].V[2]) * 86400 + Ap[A].V[3] * 3600 + Ap[A].V[4] * 60;
           I := ClockOfs; ClockOfs := 0;
           NowStamp(Hd, Hm, Ht);
           ClockOfs := I;
           Hs := Hd * 86400 + Hm * 60 + Ht Div 50;
           ClockOfs := Tg - Hs;
           CfgSet('CLOCKOFS', ClockOfs);
         End;
    11 : For I := 0 To 7 Do CfgSet('COL' + IStr(I), Ap[A].V[I]);
    12 : Begin CfgSet('WBMODE', Ap[A].V[0]); CfgSet('WBDEPTH', Ap[A].V[1]); End;
    13 : Begin CfgSet('COUNTRY', Ap[A].V[0]); CfgSet('LANG', Ap[A].V[1]); CfgSet('TZ', Ap[A].V[2] - 12); End;
    14 : For I := 0 To 2 Do CfgSet('PTR' + IStr(I), Ap[A].V[I]);
    15 : Begin CfgSet('WBPAT', Ap[A].V[0]); CfgSet('WBPATFG', Ap[A].V[1]); CfgSet('WBPATBG', Ap[A].V[2]); End;
    16 : Begin CfgSet('DBLMS', Ap[A].V[0] * 100); CfgSet('MSWAP', Ap[A].V[1]); End;
    17 : CfgSet('TXTFONT', Ap[A].V[0]);
    18 : Begin
           CfgSet('BEEPMODE', Ap[A].V[0]); CfgSet('BEEPVOL', Ap[A].V[1]);
           CfgSet('BEEPHZ', Ap[A].V[2] * 10); CfgSet('BEEPLEN', Ap[A].V[3]);
         End;
    19 : Begin
           CfgSet('SERBAUD', Ap[A].V[0]); CfgSet('SERBITS', Ap[A].V[1]); CfgSet('SERPAR', Ap[A].V[2]);
           CfgSet('SERSTOP', Ap[A].V[3]); CfgSet('SERHS', Ap[A].V[4]);
         End;
    20 : Begin
           CfgSet('PRTYPE', Ap[A].V[0]); CfgSet('PRPORT', Ap[A].V[1]); CfgSet('PRPAPER', Ap[A].V[2]);
           CfgSet('PRQUAL', Ap[A].V[3]); CfgSet('PRLM', Ap[A].V[4]);
         End;
    21 : Begin
           CfgSet('ICSCRKEY', Ap[A].V[0]); CfgSet('ICMENUPTR', Ap[A].V[1]);
           CfgSet('ICDRAG', Ap[A].V[2]); CfgSet('ICCOERCE', Ap[A].V[3]);
         End;
    22 : Begin CfgSet('OVTXTW', Ap[A].V[0]); CfgSet('OVTXTH', Ap[A].V[1]); End;
  End;
End;

Procedure PalSliders(A : LongInt);
Var C, Wi : LongInt;
Begin
  Wi := Ap[A].Wi;
  If Ap[A].Kind = 11 Then C := Ap[A].V[Ap[A].V[8]] Else C := Ap[A].V[Ap[A].V[3]];
  GSetVal(Wi, Ap[A].G[1], (C Shr 8) And 15);
  GSetVal(Wi, Ap[A].G[2], (C Shr 4) And 15);
  GSetVal(Wi, Ap[A].G[3], C And 15);
End;

{ dessin propre a chaque editeur }
Procedure PnDraw(A : LongInt);
Var K, I, X, Y, D0, N, Wd, L, R, Wi : LongInt; S : String;
Begin
  K := Ap[A].Kind; Wi := Ap[A].Wi;
  Case K Of
    10 : Begin
           PBox(A, 8, 20, 186, 112, WPen(Wi, P_BACK));
           PBev(A, 8, 22, 186, 112, False);
           S := 'Lu Ma Me Je Ve Sa Di';
           PT(A, 14, 26, S);
           D0 := (DaysOf(Ap[A].V[0], Ap[A].V[1], 1) + 6) Mod 7;    { 0 = lundi }
           N := MonthLen(Ap[A].V[0], Ap[A].V[1]);
           For I := 1 To N Do
           Begin
             X := 12 + ((D0 + I - 1) Mod 7) * 24;
             Y := 38 + ((D0 + I - 1) Div 7) * 12;
             S := IStr(I);
             If I < 10 Then S := ' ' + S;
             If I = Ap[A].V[2] Then
             Begin
               PBox(A, X, Y - 1, X + 19, Y + 8, WPen(Wi, P_FILL));
               WText(Wi, WIx(Wi) + X + 2, WIy(Wi) + Y, S, WPen(Wi, P_FILLTEXT), WPen(Wi, P_FILL), True);
             End
             Else PT(A, X + 2, Y, S);
           End;
           S := PadL(IStr(Ap[A].V[3]), 2) + ':';
           If Ap[A].V[4] < 10 Then S := S + '0';
           S := S + IStr(Ap[A].V[4]);
           PBox(A, 270, 82, 340, 94, WPen(Wi, P_BACK));
           PT(A, 280, 84, S);
         End;
    11 : Begin
           N := Ap[A].V[9];
           Wd := MinL(40, 330 Div N);
           For I := 0 To N - 1 Do
           Begin
             X := 10 + I * Wd;
             PBox(A, X - 2, 4, X + Wd - 4, 24, WPen(Wi, P_BACK));
             If I = Ap[A].V[8] Then PBox(A, X - 2, 4, X + Wd - 4, 24, WPen(Wi, P_TEXT))
             Else PBev(A, X - 1, 5, X + Wd - 5, 23, False);
             PBox(A, X, 6, X + Wd - 6, 22, I);
           End;
           PBox(A, 230, 34, 340, 44, WPen(Wi, P_BACK));
           PT(A, 230, 34, 'Couleur ' + IStr(Ap[A].V[8]) + ' ' + Hex3(Ap[A].V[Ap[A].V[8]]));
         End;
    12 : Begin
           PBox(A, 10, 86, 360, 108, WPen(Wi, P_BACK));
           Case Ap[A].V[0] Of
             1 : S := '640 x 200, 60 Hz (NTSC)';
             2 : S := '640 x 480, 31 kHz (productivit'#233')';
             3 : S := '640 x 512, entrelac'#233', 50 Hz';
           Else S := '640 x 256, 50 Hz (PAL)';
           End;
           PT(A, 10, 88, 'Dimensions : ' + S);
           PT(A, 10, 98, 'Couleurs : ' + IStr(1 Shl Ap[A].V[1]));
         End;
    13 : Begin
           PBox(A, 10, 60, 360, 80, WPen(Wi, P_BACK));
           I := Ap[A].V[2] - 12;
           S := 'UTC';
           If I >= 0 Then S := S + '+';
           PT(A, 10, 62, 'Fuseau horaire : ' + S + IStr(I));
           PT(A, 10, 72, 'Exemple de date : ' + DateStr(NowDays));
         End;
    14 : Begin
           For I := 0 To 2 Do
           Begin
             X := 10 + I * 116;
             PBox(A, X - 2, 4, X + 104, 14, WPen(Wi, P_BACK));
             S := 'Coul. ' + IStr(I + 1) + ' ' + Hex3(Ap[A].V[I]);
             If I = Ap[A].V[3] Then
               WText(Wi, WIx(Wi) + X, WIy(Wi) + 5, S, WPen(Wi, P_FILLTEXT), WPen(Wi, P_FILL), True)
             Else PT(A, X, 5, S);
           End;
         End;
    15 : Begin
           PBev(A, 244, 6, 370, 90, False);
           L := WbPatN; X := WbPatFg; Y := WbPatBg;
           WbPatN := Ap[A].V[0]; WbPatFg := Ap[A].V[1]; WbPatBg := Ap[A].V[2];
           R := WRp(Wi);
           PBox(A, 246, 7, 368, 89, WbPatBg);
           If (WbPatN >= 1) And (WbPatN <= 6) And (WbPatMem <> 0) Then
           Begin
             For I := 0 To 15 Do SWW(WbPatMem + I * 2, WbPats[WbPatN, I]);
             WSetPen(R, WbPatFg, WbPatBg, JAM2);
             SWL(R + 8, WbPatMem); SWB(R + 29, 4);
             RpSet(R);
             If GOk Then
             Begin
               GRect(WIx(Wi) + 246, WIy(Wi) + 7, WIx(Wi) + 368, WIy(Wi) + 89, WbPatFg);
               GDone;
             End;
             SWL(R + 8, 0); SWB(R + 29, 0);
           End;
           WbPatN := L; WbPatFg := X; WbPatBg := Y;
         End;
    16 : Begin
           PBev(A, 10, 60, 200, 84, True);
           PBox(A, 12, 61, 198, 83, WPen(Wi, P_BACK));
           If Ap[A].V[5] = 0 Then PT(A, 18, 68, 'Double-cliquez ici')
           Else If Ap[A].V[5] = 1 Then PT(A, 18, 68, 'Simple clic')
           Else PT(A, 18, 68, 'Double clic !');
         End;
    17 : Begin
           PBev(A, 10, 40, 360, 80, False);
           PBox(A, 12, 41, 358, 79, WPen(Wi, P_BACK));
           R := WRp(Wi);
           If Ap[A].V[0] = 1 Then SetFontRp(R, Plaque16);
           WText(Wi, WIx(Wi) + 18, WIy(Wi) + 48, 'Portez ce vieux whisky au juge blond', WPen(Wi, P_TEXT), WPen(Wi, P_BACK), True);
           SetFontRp(R, Topaz8);
         End;
    22 : Begin
           PBox(A, 200, 4, 360, 100, WPen(Wi, P_BACK));
           PBev(A, 210, 6, 350, 96, True);
           X := 220 - Ap[A].V[0] Div 8; Y := 14 - Ap[A].V[1] Div 8;
           PBox(A, X, Y, 340 + Ap[A].V[0] Div 8, 88 + Ap[A].V[1] Div 8, 3);
           PT(A, 236, 46, IStr(640 + Ap[A].V[0]) + ' x ' + IStr(256 + Ap[A].V[1]));
         End;
  End;
End;

Procedure PnGadgets(A : LongInt);
Var K, Wi, H : LongInt;
Begin
  K := Ap[A].Kind; Wi := Ap[A].Wi;
  Case K Of
    10 : Begin
           ACycle(A, Wi, 260, 22, 110, 'Mois', 'Janvier|F'#233'vrier|Mars|Avril|Mai|Juin|Juillet|Ao'#251't|Septembre|Octobre|Novembre|D'#233'cembre', Ap[A].V[1] - 1, 1);
           AStrG(A, Wi, 260, 40, 110, 'Ann'#233'e', IStr(Ap[A].V[0]), 2);
           ASlider(A, Wi, 260, 58, 110, 'Heure', 0, 23, Ap[A].V[3], 3);
           ASlider(A, Wi, 260, 70, 110, 'Minutes', 0, 59, Ap[A].V[4], 4);
         End;
    11 : Begin
           ASlider(A, Wi, 80, 34, 140, 'Rouge', 0, 15, 0, 1);
           ASlider(A, Wi, 80, 48, 140, 'Vert', 0, 15, 0, 2);
           ASlider(A, Wi, 80, 62, 140, 'Bleu', 0, 15, 0, 3);
           ACycle(A, Wi, 230, 62, 120, '', 'Normale|Mer|Gris|S'#233'pia|Contraste', 0, 4);
           ABtn(A, Wi, 230, 78, 120, 'Pr'#233'r'#233'glage', 5);
         End;
    12 : Begin
           AMx(A, Wi, 10, 6, 'PAL : haute r'#233'solution|NTSC : haute r'#233'solution|Productivit'#233'|PAL : haute r'#233's. entrelac'#233'e', Ap[A].V[0], 1);
           ACycle(A, Wi, 90, 62, 80, 'Couleurs', '2|4|8', Ap[A].V[1] - 1, 2);
         End;
    13 : Begin
           ACycle(A, Wi, 140, 6, 160, 'Pays', 'France|Belgique|Canada|Suisse|Luxembourg|Monaco', Ap[A].V[0], 1);
           ACycle(A, Wi, 140, 24, 160, 'Langue', 'Fran'#231'ais|English|Deutsch|Italiano', Ap[A].V[1], 2);
           ASlider(A, Wi, 140, 42, 160, 'Fuseau horaire', 0, 24, Ap[A].V[2], 3);
         End;
    14 : Begin
           ASlider(A, Wi, 80, 24, 140, 'Rouge', 0, 15, 0, 1);
           ASlider(A, Wi, 80, 38, 140, 'Vert', 0, 15, 0, 2);
           ASlider(A, Wi, 80, 52, 140, 'Bleu', 0, 15, 0, 3);
           ACycle(A, Wi, 240, 24, 110, '', 'Couleur 1|Couleur 2|Couleur 3', Ap[A].V[3], 4);
           ACheck(A, Wi, 310, 42, 'Occup'#233, 0, 5);
         End;
    15 : Begin
           AMx(A, Wi, 10, 6, 'Aucun|Points|Diagonales|Damier|Briques|Trame|Vagues', Ap[A].V[0], 1);
           ACycle(A, Wi, 160, 6, 74, 'Avant', 'Gris|Noir|Blanc|Bleu', Ap[A].V[1], 2);
           ACycle(A, Wi, 160, 24, 74, 'Fond', 'Gris|Noir|Blanc|Bleu', Ap[A].V[2], 3);
         End;
    16 : Begin
           ASlider(A, Wi, 170, 8, 150, 'D'#233'lai du double clic', 2, 20, Ap[A].V[0], 1);
           ACheck(A, Wi, 170, 26, 'Inverser les boutons', Ap[A].V[1], 2);
         End;
    17 : AMx(A, Wi, 10, 6, 'Topaz 8 points|Plaque 16 points', Ap[A].V[0], 1);
    18 : Begin
           AMx(A, Wi, 10, 6, 'Clignoter l'''#233'cran|'#201'mettre un son|Les deux', Ap[A].V[0], 1);
           ASlider(A, Wi, 230, 6, 120, 'Volume', 0, 64, Ap[A].V[1], 2);
           ASlider(A, Wi, 230, 20, 120, 'Hauteur', 10, 200, Ap[A].V[2], 3);
           ASlider(A, Wi, 230, 34, 120, 'Dur'#233'e', 1, 50, Ap[A].V[3], 4);
           ABtn(A, Wi, 230, 52, 120, 'Essayer', 5);
         End;
    19 : Begin
           ACycle(A, Wi, 170, 6, 110, 'D'#233'bit (bauds)', '1200|2400|4800|9600|19200|38400|57600|115200', Ap[A].V[0], 1);
           ACycle(A, Wi, 170, 22, 110, 'Bits de donn'#233'es', '7|8', Ap[A].V[1], 2);
           ACycle(A, Wi, 170, 38, 110, 'Parit'#233, 'Aucune|Paire|Impaire', Ap[A].V[2], 3);
           ACycle(A, Wi, 170, 54, 110, 'Bits d''arr'#234't', '1|2', Ap[A].V[3], 4);
           ACycle(A, Wi, 170, 70, 110, 'Protocole', 'Aucun|RTS/CTS|XON/XOFF', Ap[A].V[4], 5);
         End;
    20 : Begin
           ACycle(A, Wi, 150, 6, 170, 'Imprimante', 'G'#233'n'#233'rique|Matricielle 9 aiguilles|PostScript|Laser PCL', Ap[A].V[0], 1);
           ACycle(A, Wi, 150, 22, 170, 'Port', 'Parall'#232'le|S'#233'rie|Fichier', Ap[A].V[1], 2);
           ACycle(A, Wi, 150, 38, 170, 'Papier', 'A4|Lettre|L'#233'gal|Continu', Ap[A].V[2], 3);
           ACycle(A, Wi, 150, 54, 170, 'Qualit'#233, 'Brouillon|Lettre', Ap[A].V[3], 4);
           ASlider(A, Wi, 150, 70, 170, 'Marge gauche', 0, 20, Ap[A].V[4], 5);
         End;
    21 : Begin
           ACheck(A, Wi, 300, 6, 'Amiga gauche + M / N : '#233'crans', Ap[A].V[0], 1);
           ACheck(A, Wi, 300, 22, 'Menus sous le pointeur', Ap[A].V[1], 2);
           ACheck(A, Wi, 300, 38, 'Glisser les '#233'crans (Amiga gauche)', Ap[A].V[2], 3);
           ACheck(A, Wi, 300, 54, 'Adapter les modes '#233'trangers', Ap[A].V[3], 4);
         End;
    22 : Begin
           ASlider(A, Wi, 80, 20, 100, 'Largeur', 0, 64, Ap[A].V[0], 1);
           ASlider(A, Wi, 80, 36, 100, 'Hauteur', 0, 32, Ap[A].V[1], 2);
         End;
  End;
  H := WIh(Wi);
  ABtn(A, Wi, 8, H - 18, 100, 'Enregistrer', PG_SAVE);
  ABtn(A, Wi, (WIw(Wi) - 100) Div 2, H - 18, 100, 'Utiliser', PG_USE);
  ABtn(A, Wi, WIw(Wi) - 108, H - 18, 100, 'Annuler', PG_CANCEL);
End;

Procedure PrefsRedraw(A : LongInt);
Begin
  If Ap[A].Kind = 11 Then PalSliders(A);
  If Ap[A].Kind = 14 Then PalSliders(A);
  PnDraw(A);
End;

Procedure PrefsRefreshGads(A : LongInt);
Var Wi, K : LongInt;
Begin
  Wi := Ap[A].Wi; K := Ap[A].Kind;
  Case K Of
    10 : Begin
           GSetVal(Wi, Ap[A].G[1], Ap[A].V[1] - 1); GSetStr(Wi, Ap[A].G[2], IStr(Ap[A].V[0]));
           GSetVal(Wi, Ap[A].G[3], Ap[A].V[3]); GSetVal(Wi, Ap[A].G[4], Ap[A].V[4]);
         End;
    12, 13, 15, 16, 18, 19, 20, 21, 22 :
         For K := 1 To 5 Do
           If Ap[A].G[K] <> 0 Then
           Begin
             If (Ap[A].Kind = 12) And (K = 2) Then GSetVal(Wi, Ap[A].G[2], Ap[A].V[1] - 1)
             Else If (Ap[A].Kind = 18) And (K = 5) Then
             Else GSetVal(Wi, Ap[A].G[K], Ap[A].V[K - 1]);
           End;
    17 : GSetVal(Wi, Ap[A].G[1], Ap[A].V[0]);
  End;
  PrefsRedraw(A);
End;

Function PrefsH(K : LongInt) : LongInt;
Begin
  Case K Of
    10 : PrefsH := 150;
    12 : PrefsH := 150;
    15 : PrefsH := 132;
    19, 20 : PrefsH := 124;
  Else PrefsH := 128;
  End;
End;

Procedure PrefsOpen(K : LongInt);
Var A, Wi : LongInt;
Begin
  A := AppFind(K);
  If A > 0 Then
  Begin
    WinToFront(Ap[A].Wi);
    Exit;
  End;
  A := AppNew(K);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 400, PrefsH(K), PrefsTitle(K), 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  PnGet(A);
  PnGadgets(A);
  AGadsDone(A, Wi);
  AppMenu(A, Wi, PREFS_MENU);
  PrefsRedraw(A);
End;

Procedure PrefsClose(A : LongInt);
Begin
  If Ap[A].Kind = 14 Then PtrSetImage(False);
  AppCloseWin(Ap[A].Wi);
  AppFree(A);
End;

{ changement d'une valeur par un gadget }
Procedure PnGadget(A, Id : LongInt);
Var K, V, C, Sh, Wi, I : LongInt;
Begin
  K := Ap[A].Kind; Wi := Ap[A].Wi;
  V := GVal(Ap[A].G[Id]);
  Case K Of
    10 : Case Id Of
           1 : Ap[A].V[1] := V + 1;
           2 : Ap[A].V[0] := MinL(2077, MaxL(1978, SVal(GStr(Ap[A].G[2]), Ap[A].V[0])));
           3 : Ap[A].V[3] := V;
           4 : Ap[A].V[4] := V;
         End;
    11, 14 :
         If (Id >= 1) And (Id <= 3) Then
         Begin
           If K = 11 Then I := Ap[A].V[8] Else I := Ap[A].V[3];
           C := Ap[A].V[I];
           Sh := (3 - Id) * 4;
           C := (C And Not (15 Shl Sh)) Or (V Shl Sh);
           Ap[A].V[I] := C;
           If K = 11 Then
           Begin
             If (WbScr > 0) And (I < (1 Shl Sc[WbScr].Dep)) Then
             Begin
               SetRGB4X(Sc[WbScr].Vp, I, C);
               VpColorsChanged(Sc[WbScr].Vp);
             End;
           End
           Else
           Begin
             PtrCols[I] := C;
             ScrColorsLive;
           End;
         End
         Else If (K = 11) And (Id = 5) Then
         Begin
           C := GVal(Ap[A].G[4]);
           For I := 0 To 7 Do Ap[A].V[I] := PalPresets[C, I];
           If WbScr > 0 Then
           Begin
             For I := 0 To (1 Shl MinL(3, Sc[WbScr].Dep)) - 1 Do SetRGB4X(Sc[WbScr].Vp, I, Ap[A].V[I]);
             VpColorsChanged(Sc[WbScr].Vp);
           End;
         End
         Else If (K = 14) And (Id = 4) Then Ap[A].V[3] := V
         Else If (K = 14) And (Id = 5) Then PtrSetImage(V <> 0);
    12 : If Id = 1 Then Ap[A].V[0] := V Else Ap[A].V[1] := V + 1;
    18 : If Id = 5 Then
         Begin
           I := BeepVol; C := BeepHz; Sh := BeepLen;
           BeepVol := Ap[A].V[1]; BeepHz := Ap[A].V[2] * 10; BeepLen := Ap[A].V[3];
           If Ap[A].V[0] <> 1 Then BeepN := 6;
           BeepSound;
           BeepVol := I; BeepHz := C; BeepLen := Sh;
         End
         Else Ap[A].V[Id - 1] := V;
  Else
    If (Id >= 1) And (Id <= 10) Then Ap[A].V[Id - 1] := V;
  End;
  PrefsRedraw(A);
End;

Procedure PnClick(A, X, Y : LongInt);
Var K, I, D0, N, C, R, Wi : LongInt;
Begin
  K := Ap[A].Kind; Wi := Ap[A].Wi;
  X := X - WIx(Wi); Y := Y - WIy(Wi);
  Case K Of
    10 : If (X >= 12) And (X < 180) And (Y >= 37) And (Y < 110) Then
         Begin
           C := (X - 12) Div 24; R := (Y - 37) Div 12;
           D0 := (DaysOf(Ap[A].V[0], Ap[A].V[1], 1) + 6) Mod 7;
           I := R * 7 + C - D0 + 1;
           N := MonthLen(Ap[A].V[0], Ap[A].V[1]);
           If (I >= 1) And (I <= N) Then
           Begin
             Ap[A].V[2] := I;
             PnDraw(A);
           End;
         End;
    11 : If (Y >= 4) And (Y <= 24) Then
         Begin
           I := (X - 8) Div MinL(40, 330 Div Ap[A].V[9]);
           If (I >= 0) And (I < Ap[A].V[9]) Then
           Begin
             Ap[A].V[8] := I;
             PrefsRedraw(A);
           End;
         End;
    16 : If (X >= 10) And (X <= 200) And (Y >= 60) And (Y <= 84) Then
         Begin
           If (Ap[A].V[6] <> 0) And (NowMs - Ap[A].V[6] < Ap[A].V[0] * 100) Then
           Begin
             Ap[A].V[5] := 2; Ap[A].V[6] := 0;
           End
           Else
           Begin
             Ap[A].V[5] := 1; Ap[A].V[6] := NowMs;
           End;
           PnDraw(A);
         End;
  End;
End;

Procedure PrefsFinish(A : LongInt; How : LongInt);
Begin
  { How : 1 enregistrer, 2 utiliser, 3 annuler }
  If How <= 2 Then PnPut(A);
  If How = 1 Then
    If Not CfgSaveHost Then Notice(PrefsTitle(Ap[A].Kind), 'Impossible d'''#233'crire AMIGA.CFG');
  PrefsClose(A);
  PrefsApply(True);
End;

Procedure PrefsMenu(A, Code : LongInt);
Var M, I, S : LongInt;
Begin
  MenuNum(Code, M, I, S);
  If M = 0 Then
    Case I Of
      0 : If FreqOpen('Ouvrir des pr'#233'f'#233'rences', 'SYS:Prefs', '', '', False, False, A, 1, -1) Then ;
      1 : If FreqOpen('Enregistrer sous', 'RAM:', 'Reglages.prefs', '', True, False, A, 2, -1) Then ;
      3 : PrefsFinish(A, 3);
    End
  Else If M = 1 Then
  Begin
    CfgBackup;
    Case I Of
      0 : CfgN := 0;
      1 : Begin CfgN := 0; If CfgLoadHost Then ; End;
    End;
    PnGet(A);
    CfgRestore;
    PrefsRefreshGads(A);
  End;
End;

Procedure PrefsFrq(A, Ok, IAdr, Tag : LongInt);
Var P : String; B : PBytes; Len : LongInt;
Begin
  P := FreqResult(IAdr);
  If Ok = 0 Then Exit;
  P := Resolve(P, 'WB:');
  If P = '' Then Exit;
  If Tag = 1 Then
  Begin
    If Not VLoad(P, B, Len) Then
    Begin
      Notice(PrefsTitle(Ap[A].Kind), 'Impossible de lire ' + AmigaPath(P));
      Exit;
    End;
    CfgBackup;
    CfgN := 0;
    CfgParse(B, Len);
    BigFree(B, Len + 16);
    PnGet(A);
    CfgRestore;
    PrefsRefreshGads(A);
  End
  Else
  Begin
    CfgBackup;
    PnPut(A);
    B := CfgText(Len);
    If Not VSave(P, B, Len) Then Notice(PrefsTitle(Ap[A].Kind), 'Impossible d'''#233'crire ' + AmigaPath(P));
    BigFree(B, CfgN * 32 + 128);
    CfgRestore;
  End;
End;

Procedure PrefsEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Var Id : LongInt;
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : PrefsFinish(A, 3);
    IDCMP_GADGETUP, IDCMP_GADGETDOWN, IDCMP_MOUSEMOVE :
      If IAdr <> 0 Then
      Begin
        Id := SRW(IAdr + 38);
        Case Id Of
          PG_SAVE : PrefsFinish(A, 1);
          PG_USE : PrefsFinish(A, 2);
          PG_CANCEL : PrefsFinish(A, 3);
        Else
          If (Id >= 1) And (Id < 37) Then PnGadget(A, Id);
        End;
      End;
    IDCMP_MOUSEBUTTONS : If Code = $68 Then PnClick(A, Mx, My);
    IDCMP_MENUPICK : If Code <> $FFFF Then PrefsMenu(A, Code);
    IDCMP_RAWKEY : If Code = $45 Then PrefsFinish(A, 3);
    IDCMP_REFRESHWINDOW : PrefsRedraw(A);
    FRQ_DONE : PrefsFrq(A, Code, IAdr, Mx);
  End;
End;
{ ==================================================================== }
{ Utilitaires : Clock, Calculator, NotePad (et Ed), More, MultiView     }
{ ==================================================================== }

Var
  ClipS : String;                          { presse-papiers des editeurs }
  CalcAcc : Array[1..MaxApp] Of Double;
  CalcCur : Array[1..MaxApp] Of String[24];
  SinT : Array[0..59] Of LongInt;          { sinus * 1000, par minute }
  SinOk : Boolean;

Procedure TxtSetFont(A : LongInt);
Var R : LongInt;
Begin
  R := WRp(Ap[A].Wi);
  If Ap[A].V[8] = 1 Then SetFontRp(R, Plaque16) Else SetFontRp(R, Topaz8);
End;

Procedure TxtEndFont(A : LongInt);
Begin
  SetFontRp(WRp(Ap[A].Wi), Topaz8);
End;

Function TxtRowH(A : LongInt) : LongInt;
Begin
  If Ap[A].V[8] = 1 Then TxtRowH := 16 Else TxtRowH := 9;
End;

Procedure ToolTitle(A : LongInt; S : String);
Var Wi, T : LongInt;
Begin
  Wi := Ap[A].Wi;
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  T := SRL(Wn[Wi].A + 32);
  If T = 0 Then Exit;
  SPutZ(T, Copy(S, 1, 70));
  DrawFrame(Wi);
End;

{ ---------------------------------------------------------- tampon de texte }

Procedure TxtNeed(A, N : LongInt);
Var B : PBytes; C : LongInt;
Begin
  If Ap[A].TxtLen + N <= Ap[A].TxtCap Then Exit;
  C := MaxL(4096, (Ap[A].TxtLen + N) * 2);
  B := BigMem(C + 16);
  If Ap[A].Txt <> Nil Then
  Begin
    If Ap[A].TxtLen > 0 Then Move(Ap[A].Txt^, B^, Ap[A].TxtLen);
    BigFree(Ap[A].Txt, Ap[A].TxtCap + 16);
  End;
  Ap[A].Txt := B; Ap[A].TxtCap := C;
End;

Function TxtCh(A, P : LongInt) : LongInt;
Begin
  If (P < 0) Or (P >= Ap[A].TxtLen) Then TxtCh := -1 Else TxtCh := Ap[A].Txt^[P];
End;

Function TxtBol(A, P : LongInt) : LongInt;
Begin
  While (P > 0) And (Ap[A].Txt^[P - 1] <> 10) Do Dec(P);
  TxtBol := P;
End;

Function TxtEol(A, P : LongInt) : LongInt;
Begin
  While (P < Ap[A].TxtLen) And (Ap[A].Txt^[P] <> 10) Do Inc(P);
  TxtEol := P;
End;

Function TxtLineOf(A, P : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To MinL(P, Ap[A].TxtLen) - 1 Do If Ap[A].Txt^[I] = 10 Then Inc(N);
  TxtLineOf := N;
End;

Function TxtLinePos(A, L : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  While (L > 0) And (P < Ap[A].TxtLen) Do
  Begin
    If Ap[A].Txt^[P] = 10 Then Dec(L);
    Inc(P);
  End;
  TxtLinePos := P;
End;

Function TxtLines(A : LongInt) : LongInt;
Begin
  TxtLines := TxtLineOf(A, Ap[A].TxtLen) + 1;
End;

Procedure TxtInsert(A, P : LongInt; S : String);
Var N : LongInt;
Begin
  N := Length(S);
  If N = 0 Then Exit;
  TxtNeed(A, N);
  If P < Ap[A].TxtLen Then Move(Ap[A].Txt^[P], Ap[A].Txt^[P + N], Ap[A].TxtLen - P);
  Move(S[1], Ap[A].Txt^[P], N);
  Ap[A].TxtLen := Ap[A].TxtLen + N;
  Ap[A].Dirty := True;
End;

Procedure TxtDelete(A, P, N : LongInt);
Begin
  If (P < 0) Or (P >= Ap[A].TxtLen) Then Exit;
  If P + N > Ap[A].TxtLen Then N := Ap[A].TxtLen - P;
  If P + N < Ap[A].TxtLen Then Move(Ap[A].Txt^[P + N], Ap[A].Txt^[P], Ap[A].TxtLen - P - N);
  Ap[A].TxtLen := Ap[A].TxtLen - N;
  Ap[A].Dirty := True;
End;

Function TxtLoad(A : LongInt; P : String) : Boolean;
Var B : PBytes; Len, I, K : LongInt;
Begin
  TxtLoad := False;
  If Not VLoad(P, B, Len) Then Exit;
  AppFreeTxt(A);
  { fins de ligne CR LF -> LF }
  K := 0;
  For I := 0 To Len - 1 Do
    If Not ((B^[I] = 13) And (I + 1 < Len) And (B^[I + 1] = 10)) Then
    Begin
      B^[K] := B^[I];
      Inc(K);
    End;
  Ap[A].Txt := B; Ap[A].TxtCap := Len; Ap[A].TxtLen := K;
  Ap[A].Dirty := False;
  TxtLoad := True;
End;

{ ---------------------------------------------------------- affichage d'un texte }
{ V[0] curseur (octets), V[1] premiere ligne, V[2] premiere colonne,
  V[3] 1 = editeur (curseur visible), V[8] police }

Function TxtVis(A : LongInt) : LongInt;
Begin
  TxtVis := MaxL(1, (WIh(Ap[A].Wi) - 4) Div TxtRowH(A));
End;

Procedure TxtDraw(A : LongInt);
Var Wi, P, Y, Row, Vis, Cols, C, K, Cx, Cy, Rh, X0, Fg, Bg : LongInt; S : String;
Begin
  Wi := Ap[A].Wi;
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  Rh := TxtRowH(A);
  Vis := TxtVis(A);
  Cols := MaxL(1, (WIw(Wi) - 8) Div 8);
  Fg := WPen(Wi, P_TEXT); Bg := WPen(Wi, P_BACK);
  P := TxtLinePos(A, Ap[A].V[1]);
  Cx := -1; Cy := -1;
  TxtSetFont(A);
  For Row := 0 To Vis - 1 Do
  Begin
    Y := WIy(Wi) + 2 + Row * Rh;
    S := ''; C := 0; X0 := Ap[A].V[2];
    If P <= Ap[A].TxtLen Then
    Begin
      K := P;
      While (K < Ap[A].TxtLen) And (Ap[A].Txt^[K] <> 10) Do
      Begin
        If K = Ap[A].V[0] Then Begin Cx := C; Cy := Row; End;
        If Ap[A].Txt^[K] = 9 Then
        Begin
          Repeat
            If (C >= X0) And (C < X0 + Cols) Then S := S + ' ';
            Inc(C);
          Until (C Mod 8) = 0;
        End
        Else
        Begin
          If (C >= X0) And (C < X0 + Cols) Then
          Begin
            If Ap[A].Txt^[K] < 32 Then S := S + '.' Else S := S + Chr(Ap[A].Txt^[K]);
          End;
          Inc(C);
        End;
        Inc(K);
      End;
      If K = Ap[A].V[0] Then Begin Cx := C; Cy := Row; End;
      P := K + 1;
    End;
    While Length(S) < Cols Do S := S + ' ';
    WText(Wi, WIx(Wi) + 4, Y, S, Fg, Bg, True);
  End;
  TxtEndFont(A);
  WFill(Wi, WIx(Wi), WIy(Wi) + 2 + Vis * Rh, WIx(Wi) + WIw(Wi) - 1, WIy(Wi) + WIh(Wi) - 1, Bg);
  If (Ap[A].V[3] = 1) And (Cy >= 0) And (Cx >= X0) And (Cx < X0 + Cols) Then
    WCompl(Wi, WIx(Wi) + 4 + (Cx - X0) * 8, WIy(Wi) + 2 + Cy * Rh, WIx(Wi) + 11 + (Cx - X0) * 8, WIy(Wi) + 1 + Cy * Rh + Rh - 1);
End;

{ colonne d'affichage d'une position }
Function TxtCol(A, P : LongInt) : LongInt;
Var K, C : LongInt;
Begin
  C := 0;
  K := TxtBol(A, P);
  While K < P Do
  Begin
    If Ap[A].Txt^[K] = 9 Then C := (C Div 8 + 1) * 8 Else Inc(C);
    Inc(K);
  End;
  TxtCol := C;
End;

Function TxtAtCol(A, B, Col : LongInt) : LongInt;
Var K, C : LongInt;
Begin
  K := B; C := 0;
  While (K < Ap[A].TxtLen) And (Ap[A].Txt^[K] <> 10) And (C < Col) Do
  Begin
    If Ap[A].Txt^[K] = 9 Then C := (C Div 8 + 1) * 8 Else Inc(C);
    Inc(K);
  End;
  TxtAtCol := K;
End;

{ le curseur reste visible }
Procedure TxtFollow(A : LongInt);
Var L, Vis, C, Cols : LongInt;
Begin
  L := TxtLineOf(A, Ap[A].V[0]);
  Vis := TxtVis(A);
  If L < Ap[A].V[1] Then Ap[A].V[1] := L;
  If L >= Ap[A].V[1] + Vis Then Ap[A].V[1] := L - Vis + 1;
  C := TxtCol(A, Ap[A].V[0]);
  Cols := MaxL(1, (WIw(Ap[A].Wi) - 8) Div 8);
  If C < Ap[A].V[2] Then Ap[A].V[2] := MaxL(0, C - 8);
  If C >= Ap[A].V[2] + Cols Then Ap[A].V[2] := C - Cols + 8;
End;

{ deplacements communs (editeur et visionneuse) ; True si traite }
Function TxtMove(A, Raw : LongInt) : Boolean;
Var P, B, C, L, Vis, Sh : LongInt;
Begin
  TxtMove := True;
  P := Ap[A].V[0];
  Sh := Qual And 3;
  Vis := TxtVis(A);
  If Ap[A].V[3] = 0 Then
  Begin
    { visionneuse : on fait defiler }
    L := Ap[A].V[1];
    Case Raw Of
      $4C : If Sh <> 0 Then L := L - Vis Else Dec(L);
      $4D, $44 : If Sh <> 0 Then L := L + Vis Else Inc(L);
      $40 : L := L + Vis - 1;
      $41 : L := L - Vis + 1;
      $4E : Ap[A].V[2] := Ap[A].V[2] + 8;
      $4F : Ap[A].V[2] := MaxL(0, Ap[A].V[2] - 8);
    Else
      TxtMove := False;
      Exit;
    End;
    Ap[A].V[1] := MaxL(0, MinL(L, TxtLines(A) - Vis));
    TxtDraw(A);
    Exit;
  End;
  Case Raw Of
    $4F : If P > 0 Then Dec(P);
    $4E : If P < Ap[A].TxtLen Then Inc(P);
    $4C, $4D :
      Begin
        C := TxtCol(A, P);
        B := TxtBol(A, P);
        If Sh <> 0 Then L := Vis Else L := 1;
        While L > 0 Do
        Begin
          If Raw = $4C Then
          Begin
            If B = 0 Then Break;
            B := TxtBol(A, B - 1);
          End
          Else
          Begin
            B := TxtEol(A, B);
            If B >= Ap[A].TxtLen Then Begin B := TxtBol(A, B); Break; End;
            Inc(B);
          End;
          Dec(L);
        End;
        P := TxtAtCol(A, B, C);
      End;
  Else
    TxtMove := False;
    Exit;
  End;
  Ap[A].V[0] := P;
  TxtFollow(A);
  TxtDraw(A);
End;

{ ---------------------------------------------------------- NotePad, Ed }

Const
  NOTE_MENU = 'Projet|Nouveau,N|Ouvrir...,O|Enregistrer,S|Enregistrer sous...,A|-|'#192' propos...|Quitter,Q;' +
    #201'dition|Copier la ligne,C|Couper la ligne,X|Coller,V|-|Aller au d'#233'but|Aller '#224' la fin|Tout effacer;' +
    'Police|!Topaz 8 points|!Plaque 16 points';

Procedure NoteTitle(A : LongInt);
Var S : String;
Begin
  If Ap[A].FileN = '' Then S := 'Sans titre' Else S := BaseName(Ap[A].FileN);
  If Ap[A].Dirty Then S := S + ' (modifi'#233')';
  If Ap[A].Kind = AK_MORE Then ToolTitle(A, 'More : ' + S)
  Else If Ap[A].Kind = AK_VIEW Then ToolTitle(A, 'MultiView : ' + S)
  Else ToolTitle(A, 'NotePad : ' + S);
End;

Procedure NoteFontMenu(A : LongInt);
Begin
  MenuCheck(A, MCode(2, 0, 0), Ap[A].V[8] = 0);
  MenuCheck(A, MCode(2, 1, 0), Ap[A].V[8] = 1);
End;

Function TextOpen(Kind : LongInt; Path : String) : LongInt;
Var A, Wi, W, H : LongInt; P : String;
Begin
  TextOpen := 0;
  A := AppNew(Kind);
  If A = 0 Then Exit;
  TextOpen := A;
  W := 520; H := 170;
  If (WbScr > 0) And (Sc[WbScr].H >= 400) Then H := 300;
  Wi := AppWin(A, 40 + 16 * (A Mod 5), -1, W, H, 'NotePad', WFLG_SIZEGADGET);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  Ap[A].V[8] := Ord(TxtBig);
  If Kind = AK_NOTE Then Ap[A].V[3] := 1;
  If Kind = AK_NOTE Then AppMenu(A, Wi, NOTE_MENU)
  Else AppMenu(A, Wi, 'Projet|Ouvrir...,O|-|Quitter,Q;Police|!Topaz 8 points|!Plaque 16 points');
  If Kind = AK_NOTE Then NoteFontMenu(A)
  Else
  Begin
    MenuCheck(A, MCode(1, 0, 0), Ap[A].V[8] = 0);
    MenuCheck(A, MCode(1, 1, 0), Ap[A].V[8] = 1);
  End;
  TxtNeed(A, 16);
  If Path <> '' Then
  Begin
    P := Resolve(Path, CurDir);
    If (P <> '') And TxtLoad(A, P) Then Ap[A].FileN := P
    Else If Kind = AK_NOTE Then Ap[A].FileN := P
    Else Notice('More', 'Impossible d''ouvrir ' + Path);
  End;
  NoteTitle(A);
  TxtDraw(A);
End;

Procedure NoteSave(A : LongInt; P : String);
Begin
  If Ap[A].Txt = Nil Then TxtNeed(A, 16);
  If VSave(P, Ap[A].Txt, Ap[A].TxtLen) Then
  Begin
    Ap[A].FileN := P;
    Ap[A].Dirty := False;
    NoteTitle(A);
  End
  Else Notice('NotePad', 'Impossible d'''#233'crire ' + AmigaPath(P));
End;

Function CurLine(A : LongInt) : String;
Var B, E, K : LongInt; S : String;
Begin
  B := TxtBol(A, Ap[A].V[0]); E := TxtEol(A, Ap[A].V[0]);
  S := '';
  For K := B To E - 1 Do If Length(S) < 250 Then S := S + Chr(Ap[A].Txt^[K]);
  CurLine := S;
End;

Procedure NoteMenu(A, Code : LongInt);
Var M, I, S, B : LongInt;
Begin
  MenuNum(Code, M, I, S);
  If (Ap[A].Kind <> AK_NOTE) And (M = 1) Then M := 2;
  If (Ap[A].Kind <> AK_NOTE) And (M = 0) And (I = 2) Then I := 6;
  Case M Of
    0 : Case I Of
          0 : Begin AppFreeTxt(A); TxtNeed(A, 16); Ap[A].FileN := ''; Ap[A].V[0] := 0; Ap[A].V[1] := 0; Ap[A].Dirty := False; NoteTitle(A); TxtDraw(A); End;
          1 : If FreqOpen('Ouvrir un texte', ParentPath(Ap[A].FileN), '', '', False, False, A, 1, -1) Then ;
          2 : If Ap[A].FileN <> '' Then NoteSave(A, Ap[A].FileN)
              Else If FreqOpen('Enregistrer sous', 'RAM:', 'Sans titre', '', True, False, A, 2, -1) Then ;
          3 : If FreqOpen('Enregistrer sous', ParentPath(Ap[A].FileN), BaseName(Ap[A].FileN), '', True, False, A, 2, -1) Then ;
          5 : Notice('NotePad', 'NotePad 40.1' + Chr(10) + 'Petit '#233'diteur de texte de l''Amiga' + Chr(10) + 'd''OS2-Zero.');
          6 : If Ap[A].Dirty And (Ap[A].V[9] = 0) Then
              Begin
                Ap[A].V[9] := 1;
                Notice('NotePad', 'Le texte a '#233't'#233' modifi'#233'.' + Chr(10) + 'Choisissez de nouveau Quitter pour' + Chr(10) + 'abandonner les changements.');
              End
              Else AppFree(A);
        End;
    1 : Begin
          Case I Of
            0 : ClipS := CurLine(A);
            1 : Begin
                  ClipS := CurLine(A);
                  B := TxtBol(A, Ap[A].V[0]);
                  TxtDelete(A, B, TxtEol(A, B) - B + 1);
                  Ap[A].V[0] := MinL(B, Ap[A].TxtLen);
                End;
            2 : Begin
                  B := TxtBol(A, Ap[A].V[0]);
                  TxtInsert(A, B, ClipS + Chr(10));
                End;
            4 : Ap[A].V[0] := 0;
            5 : Ap[A].V[0] := Ap[A].TxtLen;
            6 : Begin Ap[A].TxtLen := 0; Ap[A].V[0] := 0; Ap[A].Dirty := True; End;
          End;
          TxtFollow(A);
          NoteTitle(A);
          TxtDraw(A);
        End;
    2 : Begin
          Ap[A].V[8] := I;
          If Ap[A].Kind = AK_NOTE Then NoteFontMenu(A)
          Else
          Begin
            MenuCheck(A, MCode(1, 0, 0), I = 0);
            MenuCheck(A, MCode(1, 1, 0), I = 1);
          End;
          TxtFollow(A);
          TxtDraw(A);
        End;
  End;
End;

Procedure NoteKey(A, Raw, Ch : LongInt);
Var P : LongInt; S : String;
Begin
  If (Raw And $80) <> 0 Then Exit;
  If (Ap[A].Kind <> AK_NOTE) And ((Raw = $45) Or (Ch = Ord('q'))) Then
  Begin
    AppFree(A);
    Exit;
  End;
  If TxtMove(A, Raw) Then Exit;
  If Ap[A].Kind <> AK_NOTE Then Exit;
  Ap[A].V[9] := 0;
  P := Ap[A].V[0];
  Case Raw Of
    $41 : If P > 0 Then Begin TxtDelete(A, P - 1, 1); Dec(P); End;
    $46 : TxtDelete(A, P, 1);
    $44, $43 : Begin TxtInsert(A, P, Chr(10)); Inc(P); End;
    $42 : Begin TxtInsert(A, P, Chr(9)); Inc(P); End;
  Else
    If (Ch >= 32) And (Ch <> 127) And ((Qual And IEQ_RCMD) = 0) Then
    Begin
      S := Chr(Ch);
      TxtInsert(A, P, S);
      Inc(P);
    End
    Else Exit;
  End;
  Ap[A].V[0] := P;
  TxtFollow(A);
  If Ap[A].Dirty And (Ap[A].V[7] = 0) Then Begin Ap[A].V[7] := 1; NoteTitle(A); End;
  TxtDraw(A);
End;

Procedure NoteClick(A, Mx, My : LongInt);
Var Wi, L, C, B : LongInt;
Begin
  Wi := Ap[A].Wi;
  If Ap[A].V[3] = 0 Then Exit;
  L := Ap[A].V[1] + (My - WIy(Wi) - 2) Div TxtRowH(A);
  C := Ap[A].V[2] + (Mx - WIx(Wi) - 4) Div 8;
  If (L < 0) Or (C < 0) Then Exit;
  L := MinL(L, TxtLines(A) - 1);
  B := TxtLinePos(A, L);
  Ap[A].V[0] := TxtAtCol(A, B, C);
  TxtDraw(A);
End;

{ ---------------------------------------------------------- MultiView : images IFF ILBM, sons 8SVX }

Function BeL(B : PBytes; P : LongInt) : LongInt;
Begin
  BeL := (LongInt(B^[P]) Shl 24) Or (LongInt(B^[P + 1]) Shl 16) Or (LongInt(B^[P + 2]) Shl 8) Or B^[P + 3];
End;

Function BeW(B : PBytes; P : LongInt) : LongInt;
Begin
  BeW := (LongInt(B^[P]) Shl 8) Or B^[P + 1];
End;

Function IffKind(B : PBytes; Len : LongInt) : String;
Begin
  IffKind := '';
  If Len < 12 Then Exit;
  If (B^[0] = Ord('F')) And (B^[1] = Ord('O')) And (B^[2] = Ord('R')) And (B^[3] = Ord('M')) Then
    IffKind := Chr(B^[8]) + Chr(B^[9]) + Chr(B^[10]) + Chr(B^[11]);
End;

{ cherche un bloc ; renvoie sa position (donnees) et sa taille }
Function IffChunk(B : PBytes; Len : LongInt; Id : String; Var Sz : LongInt) : LongInt;
Var P : LongInt; S : String;
Begin
  IffChunk := -1;
  P := 12;
  While P + 8 <= Len Do
  Begin
    S := Chr(B^[P]) + Chr(B^[P + 1]) + Chr(B^[P + 2]) + Chr(B^[P + 3]);
    Sz := BeL(B, P + 4);
    If (Sz < 0) Or (P + 8 + Sz > Len) Then Sz := Len - P - 8;
    If S = Id Then
    Begin
      IffChunk := P + 8;
      Exit;
    End;
    P := P + 8 + Sz + (Sz And 1);
  End;
End;

Procedure PicClose(A : LongInt);
Var S : LongInt;
Begin
  S := Ap[A].V[0];
  AppCloseWin(Ap[A].Wi);
  If (S > 0) And (Sc[S].A <> 0) Then CloseScrX(S);
  AppFree(A);
End;

Function PicShow(Path : String; B : PBytes; Len : LongInt) : Boolean;
Var Hd, Sz, Cm, Cs, Bd, Bs, W, H, Np, Msk, Cmp, Camg, A, S, Wi, Rb, Y, P, I, K, N, C, Dst, Np2 : LongInt;
    Ns : TNewScr; Nw : TNewWin; Row : Array[0..255] Of Byte;
Begin
  PicShow := False;
  Hd := IffChunk(B, Len, 'BMHD', Sz);
  Bd := IffChunk(B, Len, 'BODY', Bs);
  If (Hd < 0) Or (Bd < 0) Then Exit;
  W := BeW(B, Hd); H := BeW(B, Hd + 2); Np := B^[Hd + 8]; Msk := B^[Hd + 9]; Cmp := B^[Hd + 10];
  If (W < 1) Or (W > 1024) Or (H < 1) Or (H > 1024) Or (Np < 1) Or (Np > 8) Then Exit;
  Camg := 0;
  I := IffChunk(B, Len, 'CAMG', Sz);
  If I >= 0 Then Camg := BeL(B, I);
  If (W > 400) And ((Camg And $8000) = 0) Then Camg := Camg Or $8000;
  If (H > 300) And ((Camg And 4) = 0) Then Camg := Camg Or 4;
  A := AppNew(AK_PIC);
  If A = 0 Then Exit;
  NsDefaults(Ns);
  Ns.W := MaxL(W, 320); Ns.H := MaxL(H, 200);
  Np2 := MinL(Np, 6);
  Ns.Dep := Np2;
  Ns.Modes := Camg And ($8000 Or $800 Or $80 Or 4);
  Ns.ShowTitle := False; Ns.Quiet := True;
  S := OpenScrX(Ns);
  If S = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].V[0] := S;
  Cm := IffChunk(B, Len, 'CMAP', Cs);
  If Cm >= 0 Then
    For I := 0 To MinL(Cs Div 3, 32) - 1 Do
      SetRGB4X(Sc[S].Vp, I, ((B^[Cm + I * 3] Shr 4) Shl 8) Or ((B^[Cm + I * 3 + 1] Shr 4) Shl 4) Or (B^[Cm + I * 3 + 2] Shr 4));
  VpColorsChanged(Sc[S].Vp);
  NwDefaults(Nw);
  Nw.Scr := Sc[S].A; Nw.App := A;
  Nw.L := 0; Nw.T := 0; Nw.W := Ns.W; Nw.H := Ns.H;
  Nw.Flags := WFLG_BACKDROP Or WFLG_BORDERLESS Or WFLG_ACTIVATE Or WFLG_RMBTRAP;
  Wi := OpenWinX(Nw);
  If Wi = 0 Then Begin CloseScrX(S); AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  Ap[A].FileN := Path;
  { decompression ByteRun1, rangee par rangee, plan par plan }
  RpSet(WRp(Wi));
  If Not GOk Then Begin PicClose(A); Exit; End;
  Rb := ((W + 15) Div 16) * 2;
  P := Bd;
  For Y := 0 To H - 1 Do
  Begin
    For K := 0 To Np + Ord(Msk = 1) - 1 Do
    Begin
      If Cmp = 1 Then
      Begin
        I := 0;
        While (I < Rb) And (P < Bd + Bs) Do
        Begin
          N := B^[P]; Inc(P);
          If N < 128 Then
          Begin
            For C := 0 To N Do
            Begin
              If (I < 256) And (P < Len) Then Row[I] := B^[P];
              Inc(I); Inc(P);
            End;
          End
          Else If N > 128 Then
          Begin
            For C := 0 To 256 - N Do
            Begin
              If (I < 256) And (P < Len) Then Row[I] := B^[P];
              Inc(I);
            End;
            Inc(P);
          End;
        End;
      End
      Else
      Begin
        For I := 0 To Rb - 1 Do
        Begin
          If (I < 256) And (P < Len) Then Row[I] := B^[P];
          Inc(P);
        End;
      End;
      If (K < Np2) And (Y + GOy < GRows) And PlaneOk(GPl[K]) Then
      Begin
        Dst := GPl[K] + (Y + GOy) * GBpr + (GOx Shr 3);
        For I := 0 To MinL(Rb, GBpr) - 1 Do Mem^[Dst + I] := Row[I];
      End;
    End;
  End;
  GTouch(GOx, GOy, GOx + W - 1, GOy + H - 1);
  GDone;
  ScrToFront(S);
  PicShow := True;
End;

Procedure SvxStop(A : LongInt);
Begin
  CustWW($96, $0003);
  If Ap[A].V[4] <> 0 Then FreeMemX(Ap[A].V[4], Ap[A].V[5]);
  Ap[A].V[4] := 0; Ap[A].V[6] := 0;
End;

Procedure SvxPlay(A : LongInt);
Var B : PBytes; Len, Vh, Sz, Bd, Bs, Rate, Per, Vol, M, N : LongInt;
Begin
  SvxStop(A);
  If Not VLoad(Ap[A].FileN, B, Len) Then Exit;
  Vh := IffChunk(B, Len, 'VHDR', Sz);
  Bd := IffChunk(B, Len, 'BODY', Bs);
  If (Vh >= 0) And (Bd >= 0) Then
  Begin
    Rate := MaxL(2000, BeW(B, Vh + 12));
    Vol := MinL(64, MaxL(1, BeL(B, Vh + 16) Div 1024));
    N := MinL(Bs, 131000) And Not 1;
    M := AllocMemX(N + 2, MEMF_CHIP);
    If M <> 0 Then
    Begin
      Move(B^[Bd], Mem^[M], N);
      Per := MaxL(124, 3546895 Div Rate);
      CustWW($A0, (M Shr 16) And $FFFF); CustWW($A2, M And $FFFF); CustWW($A4, N Div 2); CustWW($A6, Per); CustWW($A8, Vol);
      CustWW($B0, (M Shr 16) And $FFFF); CustWW($B2, M And $FFFF); CustWW($B4, N Div 2); CustWW($B6, Per); CustWW($B8, Vol);
      CustWW($96, $8203);
      Ap[A].V[4] := M; Ap[A].V[5] := N + 2;
      Ap[A].V[6] := (N * 50) Div Rate + 2;
      Ap[A].V[1] := Rate; Ap[A].V[2] := N;
    End;
  End;
  BigFree(B, Len + 16);
End;

Procedure SvxOpen(Path : String);
Var A, Wi : LongInt;
Begin
  A := AppNew(AK_PIC);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 300, 80, 'MultiView : ' + BaseName(Path), 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi; Ap[A].FileN := Path; Ap[A].V[0] := -1;
  ABtn(A, Wi, 10, WIh(Wi) - 20, 100, 'Rejouer', 1);
  ABtn(A, Wi, WIw(Wi) - 110, WIh(Wi) - 20, 100, 'Arr'#234'ter', 2);
  AGadsDone(A, Wi);
  SvxPlay(A);
  WText(Wi, WIx(Wi) + 10, WIy(Wi) + 6, 'Son IFF 8SVX', WPen(Wi, P_TEXT), 0, False);
  WText(Wi, WIx(Wi) + 10, WIy(Wi) + 18, IStr(Ap[A].V[2]) + ' octets, ' + IStr(Ap[A].V[1]) + ' Hz', WPen(Wi, P_TEXT), 0, False);
End;

{ MultiView : choisit l'affichage selon le contenu }
Procedure ViewPath(P : String);
Var B : PBytes; Len : LongInt; K : String;
Begin
  If Not VLoad(P, B, Len) Then
  Begin
    Notice('MultiView', 'Impossible d''ouvrir ' + AmigaPath(P));
    Exit;
  End;
  K := IffKind(B, Len);
  If K = 'ILBM' Then
  Begin
    If Not PicShow(P, B, Len) Then Notice('MultiView', 'Image IFF illisible : ' + AmigaPath(P));
  End
  Else If K = '8SVX' Then SvxOpen(P)
  Else If TextOpen(AK_VIEW, AmigaPath(P)) = 0 Then ;
  BigFree(B, Len + 16);
End;

Procedure ViewOpen(Path : String);
Var P : String; A : LongInt;
Begin
  If Path = '' Then
  Begin
    A := TextOpen(AK_VIEW, '');
    If A > 0 Then
      If FreqOpen('MultiView : ouvrir', 'Workbench:', '', '', False, False, A, 1, -1) Then ;
    Exit;
  End;
  P := Resolve(Path, CurDir);
  If P = '' Then P := Path;
  ViewPath(P);
End;

{ fichier choisi dans la requete d'un editeur }
Procedure TextFrq(A, Ok, IAdr, Tag : LongInt);
Var P : String;
Begin
  P := FreqResult(IAdr);
  If (Ok = 0) And (Ap[A].Kind = AK_VIEW) And (Ap[A].FileN = '') Then AppFree(A);
  If Ok = 0 Then Exit;
  P := Resolve(P, 'WB:');
  If P = '' Then Exit;
  If Tag = 1 Then
  Begin
    If Ap[A].Kind = AK_VIEW Then
    Begin
      AppFree(A);
      ViewPath(P);
      Exit;
    End;
    If TxtLoad(A, P) Then
    Begin
      Ap[A].FileN := P; Ap[A].V[0] := 0; Ap[A].V[1] := 0; Ap[A].V[2] := 0;
    End
    Else Notice('NotePad', 'Impossible d''ouvrir ' + AmigaPath(P));
    NoteTitle(A);
    TxtDraw(A);
  End
  Else NoteSave(A, P);
End;

Procedure TextEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW :
      If (Ap[A].Kind = AK_NOTE) And Ap[A].Dirty And (Ap[A].V[9] = 0) Then NoteMenu(A, MCode(0, 6, 0))
      Else AppFree(A);
    IDCMP_RAWKEY : NoteKey(A, Code, IAdr);
    IDCMP_MENUPICK : If Code <> $FFFF Then NoteMenu(A, Code);
    IDCMP_NEWSIZE, IDCMP_REFRESHWINDOW : TxtDraw(A);
    IDCMP_MOUSEBUTTONS : If Code = $68 Then NoteClick(A, Mx, My);
    FRQ_DONE : TextFrq(A, Code, IAdr, Mx);
  End;
End;

Procedure PicEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Begin
  If Ap[A].V[0] = -1 Then
  Begin
    { son }
    Case Cls Of
      IDCMP_CLOSEWINDOW : Begin SvxStop(A); AppFree(A); End;
      IDCMP_GADGETUP : If SRW(IAdr + 38) = 1 Then SvxPlay(A) Else SvxStop(A);
    End;
    Exit;
  End;
  If ((Cls = IDCMP_MOUSEBUTTONS) And ((Code = $68) Or (Code = $69))) Or
     ((Cls = IDCMP_RAWKEY) And ((Code = $45) Or (Code = $40) Or (Code = $44))) Then PicClose(A);
End;

Procedure PicTick(A : LongInt);
Begin
  If (Ap[A].V[0] = -1) And (Ap[A].V[6] > 0) Then
  Begin
    Dec(Ap[A].V[6]);
    If Ap[A].V[6] = 0 Then SvxStop(A);
  End;
End;

{ ---------------------------------------------------------- Clock }
{ V[0] 0 analogique / 1 numerique, V[1] secondes affichees, V[2] date,
  V[5] derniere seconde dessinee }

Procedure ClockHand(A, Cx, Cy, Rx, Ry, M, Pen : LongInt);
Begin
  PLine(A, Cx, Cy, Cx + (SinT[M Mod 60] * Rx) Div 1000, Cy - (SinT[(M + 15) Mod 60] * Ry) Div 1000, Pen);
End;

Procedure R2Text(A : LongInt; S : String);
Var Wi, R : LongInt;
Begin
  Wi := Ap[A].Wi;
  R := WRp(Wi);
  SetFontRp(R, Plaque16);
  WText(Wi, WIx(Wi) + MaxL(0, (WIw(Wi) - Length(S) * 8) Div 2), WIy(Wi) + MaxL(0, (WIh(Wi) - 16) Div 2 - 4), S, WPen(Wi, P_TEXT), WPen(Wi, P_BACK), True);
  SetFontRp(R, Topaz8);
End;

Procedure ClockDraw(A : LongInt);
Var Wi, D, Mi, T, Sec, Cx, Cy, Rx, Ry, I, H, Y, Mo, Dd : LongInt; S : String;
Begin
  Wi := Ap[A].Wi;
  If (Wi < 1) Or Not Wn[Wi].Used Then Exit;
  NowStamp(D, Mi, T);
  Sec := T Div 50;
  PBox(A, 0, 0, WIw(Wi) - 1, WIh(Wi) - 1, WPen(Wi, P_BACK));
  If Ap[A].V[0] = 1 Then
  Begin
    S := PadL(IStr(Mi Div 60), 2) + ':' + Copy(IStr(100 + Mi Mod 60), 2, 2);
    If Ap[A].V[1] = 1 Then S := S + ':' + Copy(IStr(100 + Sec), 2, 2);
    R2Text(A, S);
  End
  Else
  Begin
    Cx := WIw(Wi) Div 2; Cy := WIh(Wi) Div 2;
    Rx := Cx - 8; Ry := Cy - 4;
    If Ap[A].V[2] = 1 Then Ry := Ry - 6;
    If Ap[A].V[2] = 1 Then Cy := Cy - 6;
    For I := 0 To 59 Do
    Begin
      If I Mod 5 = 0 Then H := 3 Else H := 1;
      PBox(A, Cx + (SinT[I] * Rx) Div 1000 - H Div 2, Cy - (SinT[(I + 15) Mod 60] * Ry) Div 1000 - H Div 3,
              Cx + (SinT[I] * Rx) Div 1000 + H Div 2, Cy - (SinT[(I + 15) Mod 60] * Ry) Div 1000 + H Div 3, WPen(Wi, P_TEXT));
    End;
    I := ((Mi Div 60) Mod 12) * 5 + (Mi Mod 60) Div 12;
    ClockHand(A, Cx, Cy, Rx * 5 Div 10, Ry * 5 Div 10, I, WPen(Wi, P_TEXT));
    ClockHand(A, Cx + 1, Cy, Rx * 5 Div 10, Ry * 5 Div 10, I, WPen(Wi, P_TEXT));
    ClockHand(A, Cx, Cy, Rx * 8 Div 10, Ry * 8 Div 10, Mi Mod 60, WPen(Wi, P_TEXT));
    ClockHand(A, Cx + 1, Cy, Rx * 8 Div 10, Ry * 8 Div 10, Mi Mod 60, WPen(Wi, P_TEXT));
    If Ap[A].V[1] = 1 Then ClockHand(A, Cx, Cy, Rx * 9 Div 10, Ry * 9 Div 10, Sec, WPen(Wi, P_FILL));
  End;
  If Ap[A].V[2] = 1 Then
  Begin
    YmdOf(D, Y, Mo, Dd);
    S := JourNoms[(D + 0) Mod 7] + ' ' + IStr(Dd) + ' ' + MoisNoms[Mo] + ' ' + IStr(Y);
    PT(A, MaxL(0, (WIw(Wi) - Length(S) * 8) Div 2), WIh(Wi) - 10, S);
  End;
  Ap[A].V[5] := Mi * 60 + Sec;
End;

Procedure ClockOpen;
Var A, Wi, I : LongInt;
Begin
  If Not SinOk Then
  Begin
    For I := 0 To 59 Do SinT[I] := Round(Sin(I * 6.0 * Pi / 180.0) * 1000.0);
    SinOk := True;
  End;
  A := AppNew(AK_CLOCK);
  If A = 0 Then Exit;
  Wi := AppWin(A, 400, 30, 200, 120, 'Horloge', WFLG_SIZEGADGET);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  Ap[A].V[1] := 1;
  AppMenu(A, Wi, 'Projet|Analogique|Num'#233'rique|-|Quitter,Q;R'#233'glages|!*Secondes|!Date');
  ClockDraw(A);
End;

Procedure ClockEvent(A, Wi, Cls, Code : LongInt);
Var M, I, S : LongInt;
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : AppFree(A);
    IDCMP_NEWSIZE, IDCMP_REFRESHWINDOW : ClockDraw(A);
    IDCMP_MENUPICK :
      If Code <> $FFFF Then
      Begin
        MenuNum(Code, M, I, S);
        If M = 0 Then
        Begin
          If I = 3 Then Begin AppFree(A); Exit; End;
          If I <= 1 Then Ap[A].V[0] := I;
        End
        Else If M = 1 Then
        Begin
          If I = 0 Then Ap[A].V[1] := Ord(MenuChecked(A, Code));
          If I = 1 Then Ap[A].V[2] := Ord(MenuChecked(A, Code));
        End;
        ClockDraw(A);
      End;
  End;
End;

Procedure ClockTick(A : LongInt);
Var D, Mi, T, K : LongInt;
Begin
  NowStamp(D, Mi, T);
  K := Mi * 60 + T Div 50;
  If (Ap[A].V[1] = 0) And (K Div 60 = Ap[A].V[5] Div 60) Then Exit;
  If K <> Ap[A].V[5] Then ClockDraw(A);
End;

{ ---------------------------------------------------------- Calculator }

Const
  CalcKeys : Array[1..20] Of String[3] = ('7', '8', '9', #247, '4', '5', '6', #215, '1', '2', '3', '-',
    '0', '.', '=', '+', 'C', 'CE', #177, '%');

Function CalcFmt(R : Double) : String;
Var S : String; K : LongInt;
Begin
  If (R > 1.0E12) Or (R < -1.0E12) Then
  Begin
    CalcFmt := 'Erreur';
    Exit;
  End;
  Str(R : 0 : 8, S);
  If Pos('.', S) > 0 Then
  Begin
    K := Length(S);
    While S[K] = '0' Do Dec(K);
    If S[K] = '.' Then Dec(K);
    S := Copy(S, 1, K);
  End;
  If S = '-0' Then S := '0';
  CalcFmt := S;
End;

Function CalcVal(S : String) : Double;
Var R : Double; C : Integer;
Begin
  If (S = '') Or (S = 'Erreur') Or (S = '-') Then S := '0';
  If S[1] = '.' Then S := '0' + S;
  If S[Length(S)] = '.' Then S := S + '0';
  Val(S, R, C);
  If C <> 0 Then R := 0;
  CalcVal := R;
End;

Procedure CalcShow(A : LongInt);
Var Wi : LongInt; S : String;
Begin
  Wi := Ap[A].Wi;
  S := CalcCur[A];
  If S = '' Then S := '0';
  PBox(A, 10, 6, WIw(Wi) - 11, 20, WPen(Wi, P_BACK));
  PBev(A, 8, 4, WIw(Wi) - 9, 22, False);
  PT(A, WIw(Wi) - 16 - Length(S) * 8, 9, S);
End;

{ operation en attente : V[0] (0 aucune), V[1] 1 = nouveau nombre a saisir }
Procedure CalcApply(A : LongInt);
Var B : Double; Err : Boolean;
Begin
  B := CalcVal(CalcCur[A]);
  Err := False;
  Case Ap[A].V[0] Of
    1 : CalcAcc[A] := CalcAcc[A] + B;
    2 : CalcAcc[A] := CalcAcc[A] - B;
    3 : If (CalcAcc[A] < 1.0E12) And (CalcAcc[A] > -1.0E12) And (B < 1.0E12) And (B > -1.0E12) Then CalcAcc[A] := CalcAcc[A] * B Else Err := True;
    4 : If (B > 1.0E-12) Or (B < -1.0E-12) Then CalcAcc[A] := CalcAcc[A] / B Else Err := True;
  Else
    CalcAcc[A] := B;
  End;
  If Err Then CalcCur[A] := 'Erreur' Else CalcCur[A] := CalcFmt(CalcAcc[A]);
  If Err Then CalcAcc[A] := 0;
End;

Procedure CalcKey(A : LongInt; K : String);
Var Op : LongInt;
Begin
  If ((K >= '0') And (K <= '9')) Or (K = '.') Then
  Begin
    If (Ap[A].V[1] = 1) Or (CalcCur[A] = '0') Or (CalcCur[A] = 'Erreur') Then CalcCur[A] := '';
    Ap[A].V[1] := 0;
    If (K = '.') And (Pos('.', CalcCur[A]) > 0) Then Exit;
    If Length(CalcCur[A]) < 14 Then CalcCur[A] := CalcCur[A] + K;
  End
  Else If K = 'C' Then
  Begin
    CalcCur[A] := '0'; CalcAcc[A] := 0; Ap[A].V[0] := 0; Ap[A].V[1] := 0;
  End
  Else If K = 'CE' Then CalcCur[A] := '0'
  Else If K = #177 Then
  Begin
    If (CalcCur[A] <> '') And (CalcCur[A][1] = '-') Then CalcCur[A] := Copy(CalcCur[A], 2, 30)
    Else If (CalcCur[A] <> '0') And (CalcCur[A] <> 'Erreur') Then CalcCur[A] := '-' + CalcCur[A];
  End
  Else If K = '%' Then CalcCur[A] := CalcFmt(CalcAcc[A] * CalcVal(CalcCur[A]) / 100.0)
  Else If K = #8 Then
  Begin
    If Ap[A].V[1] = 0 Then CalcCur[A] := Copy(CalcCur[A], 1, Length(CalcCur[A]) - 1);
  End
  Else
  Begin
    Op := 0;
    If K = '+' Then Op := 1 Else If K = '-' Then Op := 2 Else If K = #215 Then Op := 3 Else If K = #247 Then Op := 4;
    If Ap[A].V[1] = 0 Then CalcApply(A);
    Ap[A].V[0] := Op;
    Ap[A].V[1] := 1;
  End;
  CalcShow(A);
End;

Procedure CalcOpen;
Var A, Wi, I, X, Y : LongInt;
Begin
  A := AppNew(AK_CALC);
  If A = 0 Then Exit;
  Wi := AppWin(A, 420, 40, 180, 130, 'Calculatrice', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  CalcCur[A] := '0'; CalcAcc[A] := 0;
  For I := 1 To 20 Do
  Begin
    X := 8 + ((I - 1) Mod 4) * 40;
    Y := 28 + ((I - 1) Div 4) * 17;
    ABtn(A, Wi, X, Y, 36, CalcKeys[I], I);
  End;
  AGadsDone(A, Wi);
  AppMenu(A, Wi, 'Projet|Quitter,Q;'#201'dition|Copier,C|Coller,V');
  CalcShow(A);
End;

Procedure CalcEvent(A, Wi, Cls, Code, IAdr : LongInt);
Var M, I, S : LongInt; K : String;
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : AppFree(A);
    IDCMP_GADGETUP : Begin I := SRW(IAdr + 38); If (I >= 1) And (I <= 20) Then CalcKey(A, CalcKeys[I]); End;
    IDCMP_REFRESHWINDOW : CalcShow(A);
    IDCMP_MENUPICK :
      If Code <> $FFFF Then
      Begin
        MenuNum(Code, M, I, S);
        If M = 0 Then AppFree(A)
        Else If I = 0 Then ClipS := CalcCur[A]
        Else
        Begin
          CalcCur[A] := CalcFmt(CalcVal(ClipS));
          Ap[A].V[1] := 0;
          CalcShow(A);
        End;
      End;
    IDCMP_RAWKEY :
      If (Code And $80) = 0 Then
      Begin
        K := '';
        Case IAdr Of
          48..57, 46 : K := Chr(IAdr);
          44 : K := '.';
          43 : K := '+';
          45 : K := '-';
          42 : K := #215;
          47 : K := #247;
          37 : K := '%';
          61, 13 : K := '=';
          8 : K := #8;
          27 : K := 'C';
          127 : K := 'CE';
        End;
        If Code = $43 Then K := '=';
        If Code = $44 Then K := '=';
        If K <> '' Then CalcKey(A, K);
      End;
  End;
End;
{ ==================================================================== }
{ Outils : IconEdit, Memoire, KeyShow, Joystick ; Systeme : Format,      }
{ DiskCopy, FixFonts, NoFastMem, RexxMast                                }
{ ==================================================================== }

{ ---------------------------------------------------------- IconEdit }
{ V[0] stylo, V[1] DiskObject, V[2] image modifiable, V[3] largeur,
  V[4] hauteur, V[5] profondeur, V[6] 1 = trace en cours, V[7] taille
  de l'image copiee, V[9] 1 = icone chargee (a liberer) }

Const
  IE_X = 8; IE_Y = 6;

Function IeCw(A : LongInt) : LongInt;
Begin
  IeCw := MaxL(3, MinL(9, 320 Div MaxL(1, Ap[A].V[3])));
End;

Function IeCh(A : LongInt) : LongInt;
Begin
  IeCh := MaxL(2, MinL(5, 150 Div MaxL(1, Ap[A].V[4])));
End;

Function IePix(A, X, Y : LongInt) : LongInt;
Var Img, Rb, P, V, D : LongInt;
Begin
  Img := Ap[A].V[2];
  Rb := ((Ap[A].V[3] + 15) Div 16) * 2;
  D := SRL(Img + 10);
  V := 0;
  For P := 0 To Ap[A].V[5] - 1 Do
    If (SRB(D + P * Rb * Ap[A].V[4] + Y * Rb + X Div 8) And ($80 Shr (X And 7))) <> 0 Then V := V Or (1 Shl P);
  IePix := V;
End;

Procedure IeSet(A, X, Y, Pen : LongInt);
Var Img, Rb, P, D, Ad, B : LongInt;
Begin
  Img := Ap[A].V[2];
  Rb := ((Ap[A].V[3] + 15) Div 16) * 2;
  D := SRL(Img + 10);
  B := $80 Shr (X And 7);
  For P := 0 To Ap[A].V[5] - 1 Do
  Begin
    Ad := D + P * Rb * Ap[A].V[4] + Y * Rb + X Div 8;
    If ((Pen Shr P) And 1) <> 0 Then SWB(Ad, SRB(Ad) Or B) Else SWB(Ad, SRB(Ad) And Not B);
  End;
End;

Procedure IeCell(A, X, Y : LongInt);
Var Wi, Px, Py, C : LongInt;
Begin
  Wi := Ap[A].Wi;
  C := IePix(A, X, Y);
  Px := WIx(Wi) + IE_X + X * IeCw(A); Py := WIy(Wi) + IE_Y + Y * IeCh(A);
  WFill(Wi, Px, Py, Px + IeCw(A) - 2, Py + IeCh(A) - 2, C);
  WFill(Wi, WIx(Wi) + 340 + X, WIy(Wi) + 10 + Y, WIx(Wi) + 340 + X, WIy(Wi) + 10 + Y, C);
End;

Procedure IeDraw(A : LongInt);
Var Wi, X, Y, I, Bx : LongInt;
Begin
  Wi := Ap[A].Wi;
  WClear(Wi);
  For Y := 0 To Ap[A].V[4] - 1 Do
    For X := 0 To Ap[A].V[3] - 1 Do IeCell(A, X, Y);
  PBev(A, 338, 8, 341 + Ap[A].V[3], 11 + Ap[A].V[4], False);
  For I := 0 To 3 Do
  Begin
    Bx := 338 + I * 14;
    PBox(A, Bx - 1, 60, Bx + 12, 74, WPen(Wi, P_BACK));
    If I = Ap[A].V[0] Then PBox(A, Bx - 1, 60, Bx + 12, 74, WPen(Wi, P_TEXT));
    PBox(A, Bx + 1, 62, Bx + 10, 72, I);
  End;
  PT(A, 338, 80, IStr(Ap[A].V[3]) + ' x ' + IStr(Ap[A].V[4]));
End;

Procedure IeFree(A : LongInt);
Begin
  If Ap[A].V[2] <> 0 Then FreeVecX(Ap[A].V[2]);
  Ap[A].V[2] := 0;
  If (Ap[A].V[1] <> 0) And (Ap[A].V[9] = 1) Then FreeDObj(Ap[A].V[1]);
  Ap[A].V[1] := 0;
End;

{ copie modifiable de l'image normale de l'icone D }
Function IeUse(A, D : LongInt; Loaded : Boolean) : Boolean;
Var Img, W, H, Dp, Sz, N : LongInt;
Begin
  IeUse := False;
  Img := SRL(D + 22);
  If Img = 0 Then Exit;
  W := MinL(64, SRWs(Img + 4)); H := MinL(48, SRWs(Img + 6)); Dp := MinL(2, MaxL(1, SRWs(Img + 8)));
  If (W < 1) Or (H < 1) Then Exit;
  Sz := ((W + 15) Div 16) * 2 * H * Dp;
  N := AllocVecX(20 + Sz, MEMF_PUBLIC Or MEMF_CLEAR);
  If N = 0 Then Exit;
  IeFree(A);
  SWW(N + 4, W); SWW(N + 6, H); SWW(N + 8, Dp); SWL(N + 10, N + 20);
  SWB(N + 14, (1 Shl Dp) - 1); SWB(N + 15, 0);
  If (SRL(Img + 10) <> 0) And (SRWs(Img + 4) = W) And (SRWs(Img + 6) = H) Then
    SCopy(SRL(Img + 10), N + 20, MinL(Sz, ((W + 15) Div 16) * 2 * H * SRWs(Img + 8)));
  SWL(D + 22, N);
  SWW(D + 12, W); SWW(D + 14, H + 1);
  Ap[A].V[1] := D; Ap[A].V[2] := N; Ap[A].V[3] := W; Ap[A].V[4] := H; Ap[A].V[5] := Dp;
  If Loaded Then Ap[A].V[9] := 1 Else Ap[A].V[9] := 1;
  IeUse := True;
End;

Procedure IeNew(A : LongInt);
Var D : LongInt;
Begin
  D := NewDObj(WBPROJECT, IC_PROJECT);
  If D = 0 Then Exit;
  If IeUse(A, D, False) Then ;
  Ap[A].FileN := '';
  ToolTitle(A, 'IconEdit : sans titre');
End;

Procedure IconEditOpen(Path : String);
Var A, Wi, D : LongInt; P : String;
Begin
  A := AppNew(AK_ICONED);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 420, 190, 'IconEdit', WFLG_REPORTMOUSE);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  Ap[A].V[0] := 1;
  AppMenu(A, Wi, 'Projet|Nouveau,N|Ouvrir...,O|Enregistrer,S|Enregistrer sous...,A|-|Quitter,Q;' +
    #201'dition|Effacer|Remplir avec le stylo|Inverser les couleurs');
  D := 0;
  If Path <> '' Then
  Begin
    P := Resolve(Path, CurDir);
    If (Length(P) > 5) And (UpStr(Copy(P, Length(P) - 4, 5)) = '.INFO') Then P := Copy(P, 1, Length(P) - 5);
    D := IconLoad(P);
    If (D <> 0) And IeUse(A, D, True) Then
    Begin
      Ap[A].FileN := P;
      ToolTitle(A, 'IconEdit : ' + BaseName(P));
    End
    Else D := 0;
  End;
  If D = 0 Then IeNew(A);
  IeDraw(A);
End;

Procedure IeClick(A, Mx, My : LongInt; Down : Boolean);
Var Wi, X, Y, I : LongInt;
Begin
  Wi := Ap[A].Wi;
  X := (Mx - WIx(Wi) - IE_X) Div IeCw(A); Y := (My - WIy(Wi) - IE_Y) Div IeCh(A);
  If (Mx - WIx(Wi) >= IE_X) And (My - WIy(Wi) >= IE_Y) And (X < Ap[A].V[3]) And (Y < Ap[A].V[4]) Then
  Begin
    If Down Then Ap[A].V[6] := 1;
    If Ap[A].V[6] = 1 Then
    Begin
      IeSet(A, X, Y, Ap[A].V[0]);
      IeCell(A, X, Y);
      Ap[A].Dirty := True;
    End;
    Exit;
  End;
  If Down And (My - WIy(Wi) >= 60) And (My - WIy(Wi) <= 74) Then
  Begin
    I := (Mx - WIx(Wi) - 337) Div 14;
    If (I >= 0) And (I <= 3) Then
    Begin
      Ap[A].V[0] := I;
      IeDraw(A);
    End;
  End;
End;

Procedure IeSave(A : LongInt; P : String);
Begin
  If IconWrite(P, Ap[A].V[1]) Then
  Begin
    Ap[A].FileN := P;
    Ap[A].Dirty := False;
    ToolTitle(A, 'IconEdit : ' + BaseName(P));
    WbDiskChanged;
  End
  Else Notice('IconEdit', 'Impossible d'''#233'crire ' + AmigaPath(P) + '.info');
End;

Procedure IeEvent(A, Wi, Cls, Code, IAdr, Mx, My : LongInt);
Var M, I, S, X, Y, D : LongInt; P : String;
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : Begin IeFree(A); AppFree(A); End;
    IDCMP_REFRESHWINDOW : IeDraw(A);
    IDCMP_MOUSEBUTTONS :
      If Code = $68 Then IeClick(A, Mx, My, True)
      Else If Code = $E8 Then Ap[A].V[6] := 0;
    IDCMP_MOUSEMOVE : If (Ap[A].V[6] = 1) And MouseBtnL Then IeClick(A, Mx, My, False);
    IDCMP_MENUPICK :
      If Code <> $FFFF Then
      Begin
        MenuNum(Code, M, I, S);
        If M = 0 Then
          Case I Of
            0 : Begin IeNew(A); IeDraw(A); End;
            1 : If FreqOpen('Ouvrir une ic'#244'ne', 'Workbench:', '', '#?.info', False, False, A, 1, -1) Then ;
            2 : If Ap[A].FileN <> '' Then IeSave(A, Ap[A].FileN)
                Else If FreqOpen('Enregistrer l''ic'#244'ne', 'RAM:', 'Sans titre', '', True, False, A, 2, -1) Then ;
            3 : If FreqOpen('Enregistrer l''ic'#244'ne', 'RAM:', BaseName(Ap[A].FileN), '', True, False, A, 2, -1) Then ;
            5 : Begin IeFree(A); AppFree(A); End;
          End
        Else
        Begin
          For Y := 0 To Ap[A].V[4] - 1 Do
            For X := 0 To Ap[A].V[3] - 1 Do
              Case I Of
                0 : IeSet(A, X, Y, 0);
                1 : IeSet(A, X, Y, Ap[A].V[0]);
                2 : IeSet(A, X, Y, IePix(A, X, Y) Xor ((1 Shl Ap[A].V[5]) - 1));
              End;
          Ap[A].Dirty := True;
          IeDraw(A);
        End;
      End;
    FRQ_DONE :
      Begin
        P := FreqResult(IAdr);
        If Code = 0 Then Exit;
        P := Resolve(P, 'WB:');
        If P = '' Then Exit;
        If (Length(P) > 5) And (UpStr(Copy(P, Length(P) - 4, 5)) = '.INFO') Then P := Copy(P, 1, Length(P) - 5);
        If Mx = 1 Then
        Begin
          D := IconLoad(P);
          If (D <> 0) And IeUse(A, D, True) Then
          Begin
            Ap[A].FileN := P;
            ToolTitle(A, 'IconEdit : ' + BaseName(P));
            IeDraw(A);
          End
          Else Notice('IconEdit', 'Ic'#244'ne illisible : ' + AmigaPath(P));
        End
        Else IeSave(A, P);
      End;
  End;
End;

{ ---------------------------------------------------------- Memoire }

Procedure MemDraw(A : LongInt);
Var Wi, Cf, Ct, Ff, Ft, Y, W : LongInt;
Begin
  Wi := Ap[A].Wi;
  Cf := AvailMemX(MEMF_CHIP); Ct := AvailMemX(MEMF_CHIP Or MEMF_TOTAL);
  Ff := AvailMemX(MEMF_FAST); Ft := AvailMemX(MEMF_FAST Or MEMF_TOTAL);
  If (Cf = Ap[A].V[0]) And (Ff = Ap[A].V[1]) And (Ap[A].V[2] = 1) Then Exit;
  Ap[A].V[0] := Cf; Ap[A].V[1] := Ff; Ap[A].V[2] := 1;
  W := WIw(Wi) - 20;
  For Y := 0 To 1 Do
  Begin
    PBox(A, 10, 4 + Y * 34, 10 + W, 34 + Y * 34, WPen(Wi, P_BACK));
    If Y = 0 Then PT(A, 10, 4, 'Chip : ' + IStr(Cf Div 1024) + ' Ko libres sur ' + IStr(Ct Div 1024))
    Else PT(A, 10, 38, 'Fast : ' + IStr(Ff Div 1024) + ' Ko libres sur ' + IStr(Ft Div 1024));
    PBev(A, 10, 16 + Y * 34, 10 + W, 28 + Y * 34, False);
    If Y = 0 Then
    Begin
      If Ct > 0 Then PBox(A, 12, 18, 12 + ((W - 4) * ((Ct - Cf) Div 1024)) Div MaxL(1, Ct Div 1024), 26, 3);
    End
    Else If Ft > 0 Then PBox(A, 12, 52, 12 + ((W - 4) * ((Ft - Ff) Div 1024)) Div MaxL(1, Ft Div 1024), 60, 3);
  End;
  PBox(A, 10, 72, 10 + W, 82, WPen(Wi, P_BACK));
  PT(A, 10, 72, 'Plus grand bloc : ' + IStr(AvailMemX(MEMF_LARGEST) Div 1024) + ' Ko');
End;

Procedure MemOpen;
Var A, Wi : LongInt;
Begin
  A := AppNew(AK_MEM);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, 40, 300, 100, 'M'#233'moire', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  MemDraw(A);
End;

{ ---------------------------------------------------------- KeyShow }

Const
  KsRows = 6;
  KsCodes : Array[0..KsRows - 1] Of String[60] = (
    #$45#$50#$51#$52#$53#$54#$55#$56#$57#$58#$59,
    #$00#$01#$02#$03#$04#$05#$06#$07#$08#$09#$0A#$0B#$0C#$0D#$41,
    #$42#$10#$11#$12#$13#$14#$15#$16#$17#$18#$19#$1A#$1B#$44,
    #$63#$62#$20#$21#$22#$23#$24#$25#$26#$27#$28#$29#$2A,
    #$60#$30#$31#$32#$33#$34#$35#$36#$37#$38#$39#$3A#$61,
    #$64#$66#$40#$67#$65#$46#$5F#$4F#$4C#$4D#$4E);
  KsLabs : Array[0..KsRows - 1] Of String[90] = (
    'Esc|F1|F2|F3|F4|F5|F6|F7|F8|F9|F10',
    '`|1|2|3|4|5|6|7|8|9|0|-|=|\|<-',
    'Tab|Q|W|E|R|T|Y|U|I|O|P|[|]|Ret',
    'Ctl|Cap|A|S|D|F|G|H|J|K|L|;|''',
    'Maj|<|Z|X|C|V|B|N|M|,|.|/|Maj',
    'Alt|A|Espace|A|Alt|Del|Hlp|<|^|v|>');

Function KsLab(R, I : LongInt) : String;
Var S : String; K, N : LongInt;
Begin
  S := KsLabs[R] + '|';
  N := 0;
  While N < I Do
  Begin
    K := Pos('|', S);
    S := Copy(S, K + 1, 255);
    Inc(N);
  End;
  KsLab := Copy(S, 1, Pos('|', S) - 1);
End;

Function KsW(R, I : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ord(KsCodes[R][I + 1]);
  Case C Of
    $40 : KsW := 120;
    $41, $42, $44, $60, $61, $62, $63 : KsW := 36;
  Else
    KsW := 28;
  End;
End;

Procedure KsKey(A, R, I : LongInt; On : Boolean);
Var Wi, X, K, Y, W, Fg, Bg : LongInt; S : String;
Begin
  Wi := Ap[A].Wi;
  X := 8;
  If R = 5 Then X := 40;
  For K := 0 To I - 1 Do X := X + KsW(R, K) + 2;
  Y := 6 + R * 15;
  W := KsW(R, I);
  If On Then Begin Bg := WPen(Wi, P_FILL); Fg := WPen(Wi, P_FILLTEXT); End
  Else Begin Bg := WPen(Wi, P_BACK); Fg := WPen(Wi, P_TEXT); End;
  PBox(A, X, Y, X + W - 1, Y + 12, Bg);
  PBev(A, X, Y, X + W - 1, Y + 12, Not On);
  S := KsLab(R, I);
  WText(Wi, WIx(Wi) + X + (W - Length(S) * 8) Div 2, WIy(Wi) + Y + 3, S, Fg, Bg, True);
End;

Procedure KsDraw(A : LongInt);
Var R, I : LongInt;
Begin
  WClear(Ap[A].Wi);
  For R := 0 To KsRows - 1 Do
    For I := 0 To Length(KsCodes[R]) - 1 Do KsKey(A, R, I, False);
  PT(A, 8, 100, 'Appuyez sur une touche...');
End;

Procedure KsEvent(A, Cls, Code, IAdr : LongInt);
Var R, I : LongInt; S : String;
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : AppFree(A);
    IDCMP_REFRESHWINDOW : KsDraw(A);
    IDCMP_RAWKEY :
      Begin
        For R := 0 To KsRows - 1 Do
          For I := 0 To Length(KsCodes[R]) - 1 Do
            If Ord(KsCodes[R][I + 1]) = (Code And $7F) Then KsKey(A, R, I, (Code And $80) = 0);
        If (Code And $80) = 0 Then
        Begin
          S := 'Code brut $' + HexN(Code And $7F, 2);
          If (IAdr >= 32) And (IAdr < 256) And (IAdr <> 127) Then S := S + '  caract'#232're ' + Chr(IAdr) + ' (' + IStr(IAdr) + ')';
          S := S + '  qualificatif $' + HexN(Qual And $FF, 2);
          PBox(A, 8, 100, WIw(Ap[A].Wi) - 8, 110, WPen(Ap[A].Wi, P_BACK));
          PT(A, 8, 100, S);
        End;
      End;
  End;
End;

Procedure KsOpen;
Var A, Wi : LongInt;
Begin
  A := AppNew(AK_KEYS);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 500, 130, 'KeyShow', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  KsDraw(A);
End;

{ ---------------------------------------------------------- Joystick }

Procedure JoyDraw(A : LongInt; Force : Boolean);
Var Wi, J, Cx, Cy, B, Pf, Pb : LongInt;
Begin
  Wi := Ap[A].Wi;
  J := JoyPort2 And $CF;
  If MouseBtnL Then J := J Or $100;
  If MouseBtnR Then J := J Or $200;
  If (J = Ap[A].V[0]) And Not Force Then Exit;
  Ap[A].V[0] := J;
  Pf := WPen(Wi, P_FILL); Pb := WPen(Wi, P_BACK);
  Cx := 70; Cy := 44;
  { haut, bas, gauche, droite }
  If (J And 1) <> 0 Then B := Pf Else B := Pb;
  PBox(A, Cx - 10, Cy - 34, Cx + 10, Cy - 14, B); PBev(A, Cx - 10, Cy - 34, Cx + 10, Cy - 14, (J And 1) = 0);
  If (J And 2) <> 0 Then B := Pf Else B := Pb;
  PBox(A, Cx - 10, Cy + 14, Cx + 10, Cy + 34, B); PBev(A, Cx - 10, Cy + 14, Cx + 10, Cy + 34, (J And 2) = 0);
  If (J And 4) <> 0 Then B := Pf Else B := Pb;
  PBox(A, Cx - 44, Cy - 10, Cx - 14, Cy + 10, B); PBev(A, Cx - 44, Cy - 10, Cx - 14, Cy + 10, (J And 4) = 0);
  If (J And 8) <> 0 Then B := Pf Else B := Pb;
  PBox(A, Cx + 14, Cy - 10, Cx + 44, Cy + 10, B); PBev(A, Cx + 14, Cy - 10, Cx + 44, Cy + 10, (J And 8) = 0);
  If (J And $80) <> 0 Then B := Pf Else B := Pb;
  PBox(A, 150, 20, 210, 40, B); PBev(A, 150, 20, 210, 40, (J And $80) = 0);
  PT(A, 164, 26, 'Tir');
  If (J And $40) <> 0 Then B := Pf Else B := Pb;
  PBox(A, 150, 50, 210, 70, B); PBev(A, 150, 50, 210, 70, (J And $40) = 0);
  PT(A, 156, 56, 'Tir 2');
  PBox(A, 8, 86, 250, 96, Pb);
  PT(A, 8, 86, 'Port 2 : $' + HexN(J And $FF, 2) + '  souris : ' + IStr(Ord(MouseBtnL)) + IStr(Ord(MouseBtnR)));
End;

Procedure JoyOpen;
Var A, Wi : LongInt;
Begin
  A := AppNew(AK_JOY);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 270, 120, 'Manette (port 2)', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  JoyDraw(A, True);
End;

{ ---------------------------------------------------------- Format }
{ St : 0 reglages, 1 formatage en cours (V[0] cylindre) }

Procedure FmtDraw(A : LongInt);
Var Wi, W : LongInt;
Begin
  Wi := Ap[A].Wi;
  W := WIw(Wi) - 20;
  PBox(A, 10, 76, 10 + W, 100, WPen(Wi, P_BACK));
  If Ap[A].St = 1 Then
  Begin
    PT(A, 10, 76, 'Formatage du cylindre ' + IStr(Ap[A].V[0]) + ' sur 79');
    PBev(A, 10, 88, 10 + W, 100, False);
    PBox(A, 12, 90, 12 + ((W - 4) * (Ap[A].V[0] + 1)) Div 80, 98, 3);
  End
  Else If DfIn Then PT(A, 10, 76, 'DF0: ' + DfName + ' (880 Ko)')
  Else PT(A, 10, 76, 'Aucune disquette dans DF0:');
End;

Procedure FormatOpen;
Var A, Wi : LongInt;
Begin
  A := AppFind(AK_FORMAT);
  If A > 0 Then Begin WinToFront(Ap[A].Wi); Exit; End;
  A := AppNew(AK_FORMAT);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 360, 140, 'Formater une disquette', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  ACycle(A, Wi, 130, 6, 100, 'Lecteur', 'DF0:', 0, 1);
  AStrG(A, Wi, 130, 22, 200, 'Nom', 'Vide', 2);
  ACheck(A, Wi, 200, 40, 'Mettre une corbeille', 1, 3);
  ACheck(A, Wi, 200, 56, 'Formatage rapide', 0, 4);
  ABtn(A, Wi, 8, WIh(Wi) - 18, 100, 'Formater', 5);
  ABtn(A, Wi, WIw(Wi) - 108, WIh(Wi) - 18, 100, 'Annuler', 6);
  AGadsDone(A, Wi);
  FmtDraw(A);
End;

Procedure FmtEnd(A : LongInt);
Var N : String; Ok : Boolean;
Begin
  N := Trim(GStr(Ap[A].G[2]));
  If N = '' Then N := 'Vide';
  Ok := DfFormat(DfPath, N);
  If Ok And (GVal(Ap[A].G[3]) <> 0) Then
  Begin
    If VMkDir('DF0:Trashcan') Then ;
  End;
  DosListBuild;
  WbDiskChanged;
  AppFree(A);
  If Ok Then Notice('Format', 'La disquette DF0: (' + N + ') est format'#233'e.')
  Else Notice('Format', 'Le formatage de DF0: a '#233'chou'#233'.');
End;

Procedure FmtEvent(A, Cls, Code, IAdr : LongInt);
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : If Ap[A].St = 0 Then AppFree(A);
    IDCMP_REFRESHWINDOW : FmtDraw(A);
    IDCMP_GADGETUP :
      Case SRW(IAdr + 38) Of
        5 : If Ap[A].St = 0 Then
            Begin
              If Not DfIn Then
                Notice('Format', 'Aucune disquette dans DF0:.' + Chr(10) + 'Menu Fichier de la fen'#234'tre Amiga :' + Chr(10) +
                  'Ins'#233'rer une disquette ou Nouvelle disquette vierge.')
              Else If GVal(Ap[A].G[4]) <> 0 Then FmtEnd(A)
              Else
              Begin
                Ap[A].St := 1; Ap[A].V[0] := 0;
                FmtDraw(A);
              End;
            End;
        6 : AppFree(A);
      End;
  End;
End;

Procedure FmtTick(A : LongInt);
Begin
  If Ap[A].St <> 1 Then Exit;
  Inc(Ap[A].V[0]);
  If Ap[A].V[0] >= 80 Then FmtEnd(A) Else If (Ap[A].V[0] Mod 2) = 0 Then FmtDraw(A);
End;

{ ---------------------------------------------------------- DiskCopy }
{ un seul lecteur : DF0: est copiee dans un fichier image (.adf) }

Procedure DcDraw(A : LongInt);
Var Wi, W : LongInt;
Begin
  Wi := Ap[A].Wi;
  W := WIw(Wi) - 20;
  PBox(A, 10, 44, 10 + W, 68, WPen(Wi, P_BACK));
  If Ap[A].St = 1 Then
  Begin
    PT(A, 10, 44, 'Lecture du cylindre ' + IStr(Ap[A].V[0]) + ' sur 79');
    PBev(A, 10, 56, 10 + W, 68, False);
    PBox(A, 12, 58, 12 + ((W - 4) * (Ap[A].V[0] + 1)) Div 80, 66, 3);
  End
  Else If DfIn Then PT(A, 10, 44, 'Source : DF0: ' + DfName)
  Else PT(A, 10, 44, 'Aucune disquette dans DF0:');
End;

Procedure DiskCopyOpen;
Var A, Wi : LongInt;
Begin
  A := AppNew(AK_DCOPY);
  If A = 0 Then Exit;
  Wi := AppWin(A, -1, -1, 380, 110, 'DiskCopy', 0);
  If Wi = 0 Then Begin AppFree(A); Exit; End;
  Ap[A].Wi := Wi;
  ACycle(A, Wi, 110, 6, 80, 'De', 'DF0:', 0, 1);
  AStrG(A, Wi, 110, 22, 250, 'Vers', 'RAM:Copie.adf', 2);
  ABtn(A, Wi, 8, WIh(Wi) - 18, 100, 'Copier', 3);
  ABtn(A, Wi, WIw(Wi) - 108, WIh(Wi) - 18, 100, 'Annuler', 4);
  AGadsDone(A, Wi);
  DcDraw(A);
End;

Procedure DcEnd(A : LongInt);
Var P, Q : String; Ok : Boolean;
Begin
  Q := Trim(GStr(Ap[A].G[2]));
  P := Resolve(Q, 'WB:');
  Ok := (P <> '') And DfIn And (Adf <> Nil) And VSave(P, Adf, 901120);
  AppFree(A);
  If Ok Then Notice('DiskCopy', 'DF0: est copi'#233'e dans ' + Q + Chr(10) + '(image de 901 120 octets).')
  Else Notice('DiskCopy', 'La copie a '#233'chou'#233'.');
  WbDiskChanged;
End;

Procedure DcEvent(A, Cls, IAdr : LongInt);
Begin
  Case Cls Of
    IDCMP_CLOSEWINDOW : If Ap[A].St = 0 Then AppFree(A);
    IDCMP_REFRESHWINDOW : DcDraw(A);
    IDCMP_GADGETUP :
      Case SRW(IAdr + 38) Of
        3 : If Ap[A].St = 0 Then
            Begin
              If Not DfIn Then Notice('DiskCopy', 'Aucune disquette dans DF0:.')
              Else Begin Ap[A].St := 1; Ap[A].V[0] := 0; DcDraw(A); End;
            End;
        4 : AppFree(A);
      End;
  End;
End;

Procedure DcTick(A : LongInt);
Begin
  If Ap[A].St <> 1 Then Exit;
  Ap[A].V[0] := Ap[A].V[0] + 2;
  If Ap[A].V[0] >= 80 Then DcEnd(A) Else DcDraw(A);
End;
{ ==================================================================== }
{ Assembleur 68000 : commande Asm et AMIGA /ASM                          }
{ ==================================================================== }
{ Deux passes ; la taille de chaque instruction ne depend pas des
  valeurs (Bcc sans taille = .W, adresse d'une etiquette = absolue
  longue relogee, sauf "etiquette(pc)"), donc les adresses de la
  premiere passe restent justes. Un seul bloc de code (HUNK_CODE), un
  HUNK_RELOC32 pour les adresses longues des etiquettes, HUNK_END.
  Syntaxe : etiquette[:] instruction[.b/.w/.l/.s] operandes ; commentaire
  (ou "*" en premiere colonne). Etiquettes locales : ".x" ou "x$".
  Directives : EQU, =, SET, DC.B/W/L (chaines entre apostrophes ou
  guillemets), DS.B/W/L, EVEN, CNOP, SECTION, XDEF, XREF, END. }

Const
  MaxAsSym = 1500;
  MaxAsRel = 4000;
  AsMax = 262144;
  AsCond : Array[0..15] Of String[2] = ('T', 'F', 'HI', 'LS', 'CC', 'CS', 'NE', 'EQ', 'VC', 'VS', 'PL', 'MI', 'GE', 'LT', 'GT', 'LE');

Type
  TAsParts = Array[0..63] Of String;
  TEA = Record
    Mode, Reg : LongInt;           { mode 0..7 ; 8 SR, 9 CCR, 10 USP }
    Val, Disp : LongInt;
    Rel : Boolean;                 { valeur relogeable (adresse d'etiquette) }
    Xr, XL : LongInt;              { registre d'index (0..15), taille .L }
    Pcr : Boolean;                 { relatif au PC }
  End;
  TAsSNArr = Array[0..MaxAsSym - 1] Of String[32];
  PAsSNArr = ^TAsSNArr;

Var
  AsSN : PAsSNArr;
  AsSV : Array[0..MaxAsSym - 1] Of LongInt;
  AsSR : Array[0..MaxAsSym - 1] Of Boolean;
  AsSP : Array[0..MaxAsSym - 1] Of Byte;  { passe de la definition }
  AsSymN : LongInt;
  AsOut : PBytes;
  AsPc, AsPass, AsErrN, AsLine, AsRelN, AsMsgN : LongInt;
  AsRel : Array[0..MaxAsRel - 1] Of LongInt;
  AsMsgs : Array[0..23] Of String[120];
  AsLastG : String[32];
  AsE : String;
  AsP : LongInt;
  AsUnk : Boolean;
  AsRlc : LongInt;                  { nombre d'etiquettes (+1 / -1) de l'expression }
  AsEnd : Boolean;
  AsOp, AsIt, AsDOp : TAsParts;

Procedure AsErr(S : String);
Begin
  If AsPass <> 2 Then Exit;
  Inc(AsErrN);
  If AsMsgN <= 23 Then
  Begin
    AsMsgs[AsMsgN] := 'Ligne ' + IStr(AsLine) + ' : ' + S;
    Inc(AsMsgN);
  End;
End;

Function AsKey(S : String) : String;
Begin
  S := UpStr(S);
  If (S <> '') And ((S[1] = '.') Or (S[Length(S)] = '$')) Then S := AsLastG + S;
  AsKey := Copy(S, 1, 32);
End;

Function AsFind(S : String) : LongInt;
Var I : LongInt; K : String;
Begin
  K := AsKey(S);
  AsFind := -1;
  For I := 0 To AsSymN - 1 Do
    If AsSN^[I] = K Then
    Begin
      AsFind := I;
      Exit;
    End;
End;

Procedure AsDefine(S : String; V : LongInt; Rel, Redef : Boolean);
Var I : LongInt;
Begin
  I := AsFind(S);
  If I < 0 Then
  Begin
    If AsSymN >= MaxAsSym Then Begin AsErr('trop de symboles'); Exit; End;
    I := AsSymN; Inc(AsSymN);
    AsSN^[I] := AsKey(S); AsSP[I] := 0;
  End
  Else If (AsSP[I] = AsPass) And Not Redef Then
  Begin
    AsErr('symbole d'#233'fini deux fois : ' + S);
    Exit;
  End;
  AsSV[I] := V; AsSR[I] := Rel; AsSP[I] := AsPass;
End;

{ ---------------------------------------------------------- expressions }

Procedure AsSkip;
Begin
  While (AsP <= Length(AsE)) And ((AsE[AsP] = ' ') Or (AsE[AsP] = #9)) Do Inc(AsP);
End;

Function AsIdCh(C : Char) : Boolean;
Begin
  AsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
            (C = '_') Or (C = '.') Or (C = '$');
End;

Function AsExpr : LongInt; Forward;

Function AsPrim : LongInt;
Var V, D, I : LongInt; C : Char; S : String;
Begin
  AsPrim := 0;
  AsSkip;
  If AsP > Length(AsE) Then Begin AsErr('expression attendue'); Exit; End;
  C := AsE[AsP];
  If C = '(' Then
  Begin
    Inc(AsP);
    V := AsExpr;
    AsSkip;
    If (AsP <= Length(AsE)) And (AsE[AsP] = ')') Then Inc(AsP) Else AsErr(''')'' attendue');
    AsPrim := V;
    Exit;
  End;
  If C = '-' Then Begin Inc(AsP); V := AsPrim; AsRlc := -AsRlc; AsPrim := -V; Exit; End;
  If C = '+' Then Begin Inc(AsP); AsPrim := AsPrim; Exit; End;
  If C = '~' Then Begin Inc(AsP); AsPrim := Not AsPrim; Exit; End;
  If C = '*' Then Begin Inc(AsP); AsRlc := 1; AsPrim := AsPc; Exit; End;
  V := 0;
  If C = '$' Then
  Begin
    Inc(AsP);
    While (AsP <= Length(AsE)) And (Pos(UpCase(AsE[AsP]), '0123456789ABCDEF') > 0) Do
    Begin
      V := V * 16 + Pos(UpCase(AsE[AsP]), '0123456789ABCDEF') - 1;
      Inc(AsP);
    End;
    AsRlc := 0; AsPrim := V;
    Exit;
  End;
  If C = '%' Then
  Begin
    Inc(AsP);
    While (AsP <= Length(AsE)) And ((AsE[AsP] = '0') Or (AsE[AsP] = '1')) Do
    Begin
      V := V * 2 + Ord(AsE[AsP]) - 48;
      Inc(AsP);
    End;
    AsRlc := 0; AsPrim := V;
    Exit;
  End;
  If (C = '''') Or (C = '"') Then
  Begin
    Inc(AsP);
    While (AsP <= Length(AsE)) And (AsE[AsP] <> C) Do
    Begin
      V := (V Shl 8) Or Ord(AsE[AsP]);
      Inc(AsP);
    End;
    Inc(AsP);
    AsRlc := 0; AsPrim := V;
    Exit;
  End;
  If (C >= '0') And (C <= '9') Then
  Begin
    While (AsP <= Length(AsE)) And (AsE[AsP] >= '0') And (AsE[AsP] <= '9') Do
    Begin
      V := V * 10 + Ord(AsE[AsP]) - 48;
      Inc(AsP);
    End;
    AsRlc := 0; AsPrim := V;
    Exit;
  End;
  If AsIdCh(C) Then
  Begin
    S := '';
    While (AsP <= Length(AsE)) And AsIdCh(AsE[AsP]) Do
    Begin
      S := S + AsE[AsP];
      Inc(AsP);
    End;
    I := AsFind(S);
    If I < 0 Then
    Begin
      AsUnk := True;
      AsErr('symbole inconnu : ' + S);
      AsRlc := 1;
      AsPrim := AsPc;
      Exit;
    End;
    If AsSR[I] Then AsRlc := 1 Else AsRlc := 0;
    AsPrim := AsSV[I];
    Exit;
  End;
  AsErr('expression incorrecte');
  D := 0;
  AsPrim := D;
End;

Function AsTerm : LongInt;
Var V, W, R0, R1 : LongInt; C : Char;
Begin
  V := AsPrim;
  R0 := AsRlc;
  While True Do
  Begin
    AsSkip;
    If AsP > Length(AsE) Then Break;
    C := AsE[AsP];
    If (C = '*') Or (C = '/') Or (C = '&') Or (C = '!') Or (C = '|') Or (C = '^') Then
    Begin
      Inc(AsP);
      W := AsPrim; R1 := AsRlc;
      Case C Of
        '*' : V := V * W;
        '/' : If W <> 0 Then V := V Div W Else AsErr('division par z'#233'ro');
        '&' : V := V And W;
        '!', '|' : V := V Or W;
        '^' : V := V Xor W;
      End;
      If (R0 <> 0) Or (R1 <> 0) Then R0 := 0;
    End
    Else If (C = '<') And (AsP < Length(AsE)) And (AsE[AsP + 1] = '<') Then
    Begin
      AsP := AsP + 2; W := AsPrim; V := V Shl (W And 31); R0 := 0;
    End
    Else If (C = '>') And (AsP < Length(AsE)) And (AsE[AsP + 1] = '>') Then
    Begin
      AsP := AsP + 2; W := AsPrim; V := V Shr (W And 31); R0 := 0;
    End
    Else Break;
  End;
  AsRlc := R0;
  AsTerm := V;
End;

Function AsExpr : LongInt;
Var V, W, R : LongInt; C : Char;
Begin
  V := AsTerm;
  R := AsRlc;
  While True Do
  Begin
    AsSkip;
    If AsP > Length(AsE) Then Break;
    C := AsE[AsP];
    If (C <> '+') And (C <> '-') Then Break;
    Inc(AsP);
    W := AsTerm;
    If C = '+' Then Begin V := V + W; R := R + AsRlc; End
    Else Begin V := V - W; R := R - AsRlc; End;
  End;
  AsRlc := R;
  AsExpr := V;
End;

{ evalue une chaine entiere ; Rel : adresse relogeable }
Function AsEval(S : String; Var Rel : Boolean) : LongInt;
Begin
  AsE := S; AsP := 1; AsRlc := 0;
  AsEval := AsExpr;
  AsSkip;
  If AsP <= Length(AsE) Then AsErr('caract'#232're en trop : ' + Copy(AsE, AsP, 20));
  Rel := AsRlc = 1;
End;

{ ---------------------------------------------------------- operandes }

Function AsRegNum(S : String) : LongInt;
Begin
  S := UpStr(Trim(S));
  AsRegNum := -1;
  If S = 'SP' Then Begin AsRegNum := 15; Exit; End;
  If (Length(S) = 2) And (S[2] >= '0') And (S[2] <= '7') Then
  Begin
    If S[1] = 'D' Then AsRegNum := Ord(S[2]) - 48
    Else If S[1] = 'A' Then AsRegNum := Ord(S[2]) - 40;
  End;
End;

{ separe aux virgules hors parentheses et apostrophes }
Function AsSplit(S : String; Var Part : TAsParts) : LongInt;
Var I, D, N : LongInt; Q : Char; Cur : String;
Begin
  N := 0; D := 0; Q := #0; Cur := '';
  For I := 1 To Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      If S[I] = Q Then Q := #0;
      Cur := Cur + S[I];
    End
    Else If (S[I] = '''') Or (S[I] = '"') Then Begin Q := S[I]; Cur := Cur + S[I]; End
    Else If S[I] = '(' Then Begin Inc(D); Cur := Cur + S[I]; End
    Else If S[I] = ')' Then Begin Dec(D); Cur := Cur + S[I]; End
    Else If (S[I] = ',') And (D = 0) Then
    Begin
      If N <= 63 Then Part[N] := Trim(Cur);
      Inc(N); Cur := '';
    End
    Else Cur := Cur + S[I];
  End;
  If (Trim(Cur) <> '') Or (N > 0) Then
  Begin
    If N <= 63 Then Part[N] := Trim(Cur);
    Inc(N);
  End;
  AsSplit := N;
End;

Function AsIndex(S : String; Var E : TEA) : Boolean;
Var U : String; R : LongInt;
Begin
  AsIndex := False;
  U := UpStr(Trim(S));
  E.XL := 0;
  If (Length(U) > 2) And (Copy(U, Length(U) - 1, 2) = '.L') Then Begin E.XL := 1; U := Copy(U, 1, Length(U) - 2); End
  Else If (Length(U) > 2) And (Copy(U, Length(U) - 1, 2) = '.W') Then U := Copy(U, 1, Length(U) - 2);
  R := AsRegNum(U);
  If R < 0 Then Exit;
  E.Xr := R;
  AsIndex := True;
End;

Function AsParseEA(S : String; Var E : TEA) : Boolean;
Var U, D, Inner : String; R, I, K, N : LongInt; Rel : Boolean;
Begin
  AsParseEA := True;
  FillChar(E, SizeOf(E), 0);
  S := Trim(S); U := UpStr(S);
  If U = '' Then Begin AsErr('op'#233'rande manquante'); AsParseEA := False; Exit; End;
  If U = 'SR' Then Begin E.Mode := 8; Exit; End;
  If U = 'CCR' Then Begin E.Mode := 9; Exit; End;
  If U = 'USP' Then Begin E.Mode := 10; Exit; End;
  R := AsRegNum(U);
  If R >= 0 Then
  Begin
    If R < 8 Then E.Mode := 0 Else E.Mode := 1;
    E.Reg := R And 7;
    Exit;
  End;
  If S[1] = '#' Then
  Begin
    E.Mode := 7; E.Reg := 4;
    E.Val := AsEval(Copy(S, 2, 255), Rel); E.Rel := Rel;
    Exit;
  End;
  If (Copy(U, 1, 2) = '-(') And (U[Length(U)] = ')') Then
  Begin
    R := AsRegNum(Copy(U, 3, Length(U) - 3));
    If (R >= 8) Then Begin E.Mode := 4; E.Reg := R And 7; Exit; End;
  End;
  If (U[1] = '(') And (Copy(U, Length(U) - 1, 2) = ')+') Then
  Begin
    R := AsRegNum(Copy(U, 2, Length(U) - 3));
    If (R >= 8) Then Begin E.Mode := 3; E.Reg := R And 7; Exit; End;
  End;
  { forme avec parentheses finales : d(An), (d,An,Xn), d(PC,Xn)... }
  If U[Length(U)] = ')' Then
  Begin
    K := Length(U); N := 0;
    I := K;
    While I >= 1 Do
    Begin
      If U[I] = ')' Then Inc(N);
      If U[I] = '(' Then Begin Dec(N); If N = 0 Then Break; End;
      Dec(I);
    End;
    If I >= 1 Then
    Begin
      D := Trim(Copy(S, 1, I - 1));
      Inner := Copy(S, I + 1, K - I - 1);
      N := AsSplit(Inner, AsIt);
      If (N >= 1) And (N <= 3) Then
      Begin
        { premier element : deplacement ou base }
        K := 0;
        If (AsRegNum(AsIt[0]) < 8) And (UpStr(AsIt[0]) <> 'PC') Then
        Begin
          If D <> '' Then K := -1
          Else Begin D := AsIt[0]; K := 1; End;
        End;
        If (K >= 0) And (N > K) Then
        Begin
          R := AsRegNum(AsIt[K]);
          If (UpStr(Trim(AsIt[K])) = 'PC') Or (R >= 8) Then
          Begin
            If D <> '' Then E.Disp := AsEval(D, Rel) Else Begin E.Disp := 0; Rel := False; End;
            E.Rel := Rel;
            If UpStr(Trim(AsIt[K])) = 'PC' Then E.Pcr := True Else E.Reg := R And 7;
            If N = K + 2 Then
            Begin
              If Not AsIndex(AsIt[K + 1], E) Then Begin AsErr('registre d''index attendu'); Exit; End;
              If E.Pcr Then Begin E.Mode := 7; E.Reg := 3; End Else E.Mode := 6;
            End
            Else If N = K + 1 Then
            Begin
              If E.Pcr Then Begin E.Mode := 7; E.Reg := 2; End
              Else If (D = '') Then E.Mode := 2
              Else E.Mode := 5;
            End
            Else AsErr('adressage incorrect');
            Exit;
          End;
        End;
      End;
    End;
  End;
  { adresse absolue }
  K := 0;
  If (Length(U) > 2) And (Copy(U, Length(U) - 1, 2) = '.W') Then Begin K := 1; S := Copy(S, 1, Length(S) - 2); End
  Else If (Length(U) > 2) And (Copy(U, Length(U) - 1, 2) = '.L') Then Begin K := 2; S := Copy(S, 1, Length(S) - 2); End;
  AsUnk := False;
  E.Val := AsEval(S, Rel); E.Rel := Rel;
  E.Mode := 7;
  If K = 1 Then E.Reg := 0
  Else If (K = 0) And Not Rel And Not AsUnk And (Pos('(', S) = 0) And (E.Val >= -32768) And (E.Val <= 32767) And
          (Pos(UpCase(S[1]), '$%0123456789-') > 0) Then E.Reg := 0
  Else E.Reg := 1;
End;

Function AsEaField(Var E : TEA) : LongInt;
Begin
  AsEaField := (E.Mode Shl 3) Or E.Reg;
End;

{ ---------------------------------------------------------- sortie }

Procedure AsW(V : LongInt);
Begin
  If AsPass = 2 Then
    If AsPc + 1 < AsMax Then
    Begin
      AsOut^[AsPc] := (V Shr 8) And 255; AsOut^[AsPc + 1] := V And 255;
    End;
  AsPc := AsPc + 2;
End;

Procedure AsB(V : LongInt);
Begin
  If (AsPass = 2) And (AsPc < AsMax) Then AsOut^[AsPc] := V And 255;
  Inc(AsPc);
End;

Procedure AsRelHere;
Begin
  If AsPass <> 2 Then Exit;
  If AsRelN < MaxAsRel Then Begin AsRel[AsRelN] := AsPc; Inc(AsRelN); End
  Else AsErr('trop de relogements');
End;

Procedure AsL(V : LongInt; Rel : Boolean);
Begin
  If Rel Then AsRelHere;
  AsW((V Shr 16) And $FFFF); AsW(V And $FFFF);
End;

{ extension de l'adresse effective ; Sz : 0 .B, 1 .W, 2 .L (immediat) }
Procedure AsExt(Var E : TEA; Sz : LongInt);
Var D : LongInt;
Begin
  Case E.Mode Of
    5 : Begin
          If (AsPass = 2) And ((E.Disp < -32768) Or (E.Disp > 32767)) Then AsErr('d'#233'placement trop grand');
          AsW(E.Disp);
        End;
    6 : Begin
          If (AsPass = 2) And ((E.Disp < -128) Or (E.Disp > 127)) Then AsErr('d'#233'placement trop grand');
          AsW((E.Xr Shl 12) Or (E.XL Shl 11) Or (E.Disp And $FF));
        End;
    7 : Case E.Reg Of
          0 : AsW(E.Val);
          1 : AsL(E.Val, E.Rel);
          2 : Begin
                { etiquette : distance depuis le PC ; nombre : deplacement }
                If E.Rel Then D := E.Disp - AsPc Else D := E.Disp;
                If (AsPass = 2) And ((D < -32768) Or (D > 32767)) Then AsErr('cible trop loin');
                AsW(D);
              End;
          3 : Begin
                If E.Rel Then D := E.Disp - AsPc Else D := E.Disp;
                If (AsPass = 2) And ((D < -128) Or (D > 127)) Then AsErr('cible trop loin');
                AsW((E.Xr Shl 12) Or (E.XL Shl 11) Or (D And $FF));
              End;
          4 : If Sz = 2 Then AsL(E.Val, E.Rel)
              Else If Sz = 1 Then AsW(E.Val)
              Else AsW(E.Val And $FF);
        End;
  End;
End;

Function AsSzc(Sz : Char) : LongInt;
Begin
  Case Sz Of
    'B' : AsSzc := 0;
    'L' : AsSzc := 2;
  Else
    AsSzc := 1;
  End;
End;

Function AsCondOf(S : String) : LongInt;
Var I : LongInt;
Begin
  AsCondOf := -1;
  If S = 'HS' Then S := 'CC';
  If S = 'LO' Then S := 'CS';
  If S = 'RA' Then S := 'T';
  For I := 0 To 15 Do
    If AsCond[I] = S Then
    Begin
      AsCondOf := I;
      Exit;
    End;
End;

{ liste de registres de MOVEM : d0-d3/a0/a2-a6 -> masque (bit 0 = D0) }
Function AsRegList(S : String; Var M : LongInt) : Boolean;
Var P, A, B, K : LongInt; T, X : String;
Begin
  AsRegList := False;
  M := 0;
  S := S + '/';
  While S <> '' Do
  Begin
    P := Pos('/', S);
    T := Trim(Copy(S, 1, P - 1)); S := Copy(S, P + 1, 255);
    If T = '' Then Continue;
    K := Pos('-', T);
    If K > 0 Then
    Begin
      X := Copy(T, 1, K - 1); A := AsRegNum(X); B := AsRegNum(Copy(T, K + 1, 9));
    End
    Else Begin A := AsRegNum(T); B := A; End;
    If (A < 0) Or (B < 0) Or (B < A) Then Exit;
    For K := A To B Do M := M Or (1 Shl K);
  End;
  AsRegList := True;
End;

Function AsRev16(M : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := 0;
  For I := 0 To 15 Do If ((M Shr I) And 1) <> 0 Then R := R Or (1 Shl (15 - I));
  AsRev16 := R;
End;

{ ---------------------------------------------------------- instructions }

Procedure AsBranch(Op : LongInt; Sz : Char; Arg : String);
Var T, D : LongInt; Rel : Boolean;
Begin
  T := AsEval(Arg, Rel);
  If (Sz = 'S') Or (Sz = 'B') Then
  Begin
    D := T - (AsPc + 2);
    If (AsPass = 2) And ((D < -128) Or (D > 127) Or (D = 0)) Then AsErr('branchement court impossible');
    AsW(Op Or (D And $FF));
  End
  Else
  Begin
    AsW(Op);
    D := T - AsPc;
    If (AsPass = 2) And ((D < -32768) Or (D > 32767)) Then AsErr('cible trop loin');
    AsW(D);
  End;
End;

Procedure AsInstr(Mn : String; Sz : Char; Ops : String);
Var N, C, R, V, M, Sc, Ty, Dir : LongInt; E1, E2 : TEA; Rel : Boolean; B : String;
Begin
  N := AsSplit(Ops, AsOp);
  Sc := AsSzc(Sz);
  { sans operande }
  If Mn = 'RTS' Then Begin AsW($4E75); Exit; End;
  If Mn = 'NOP' Then Begin AsW($4E71); Exit; End;
  If Mn = 'RTE' Then Begin AsW($4E73); Exit; End;
  If Mn = 'RTR' Then Begin AsW($4E77); Exit; End;
  If Mn = 'RESET' Then Begin AsW($4E70); Exit; End;
  If Mn = 'ILLEGAL' Then Begin AsW($4AFC); Exit; End;
  If Mn = 'TRAPV' Then Begin AsW($4E76); Exit; End;
  { branchements }
  If (Mn[1] = 'B') And (Length(Mn) <= 3) And (AsCondOf(Copy(Mn, 2, 2)) >= 0) Or (Mn = 'BSR') Or (Mn = 'BRA') Then
  Begin
    If Mn = 'BSR' Then C := 1 Else C := AsCondOf(Copy(Mn, 2, 2));
    If (Mn <> 'BSR') And (C = 1) Then Begin AsErr('condition incorrecte'); Exit; End;
    AsBranch($6000 Or (C Shl 8), Sz, AsOp[0]);
    Exit;
  End;
  If (Mn[1] = 'D') And (Mn[2] = 'B') And (AsCondOf(Copy(Mn, 3, 2)) >= 0) Or (Mn = 'DBRA') Then
  Begin
    If Mn = 'DBRA' Then C := 1 Else C := AsCondOf(Copy(Mn, 3, 2));
    R := AsRegNum(AsOp[0]);
    If (R < 0) Or (R > 7) Then Begin AsErr('registre de donn'#233'es attendu'); Exit; End;
    AsW($50C8 Or (C Shl 8) Or R);
    V := AsEval(AsOp[1], Rel) - AsPc;
    If (AsPass = 2) And ((V < -32768) Or (V > 32767)) Then AsErr('cible trop loin');
    AsW(V);
    Exit;
  End;
  If (Mn[1] = 'S') And (Length(Mn) <= 3) And (AsCondOf(Copy(Mn, 2, 2)) >= 0) And (Mn <> 'SUB') Then
  Begin
    C := AsCondOf(Copy(Mn, 2, 2));
    If AsParseEA(AsOp[0], E1) Then Begin AsW($50C0 Or (C Shl 8) Or AsEaField(E1)); AsExt(E1, 0); End;
    Exit;
  End;
  If (N >= 1) And (Mn <> 'MOVEM') Then If Not AsParseEA(AsOp[0], E1) Then Exit;
  If (N >= 2) And (Mn <> 'MOVEM') Then If Not AsParseEA(AsOp[1], E2) Then Exit;
  If Mn = 'MOVEQ' Then
  Begin
    If (E1.Mode <> 7) Or (E1.Reg <> 4) Or (E2.Mode <> 0) Then Begin AsErr('MOVEQ #n,Dn attendu'); Exit; End;
    If (AsPass = 2) And ((E1.Val < -128) Or (E1.Val > 127)) Then AsErr('valeur hors limites (-128 a 127)');
    AsW($7000 Or (E2.Reg Shl 9) Or (E1.Val And $FF));
    Exit;
  End;
  If (Mn = 'MOVE') Or (Mn = 'MOVEA') Then
  Begin
    If E2.Mode = 9 Then Begin AsW($44C0 Or AsEaField(E1)); AsExt(E1, 1); Exit; End;
    If E2.Mode = 8 Then Begin AsW($46C0 Or AsEaField(E1)); AsExt(E1, 1); Exit; End;
    If E1.Mode = 8 Then Begin AsW($40C0 Or AsEaField(E2)); AsExt(E2, 1); Exit; End;
    If (E1.Mode = 1) And (E2.Mode = 10) Then Begin AsW($4E60 Or E1.Reg); Exit; End;
    If (E1.Mode = 10) And (E2.Mode = 1) Then Begin AsW($4E68 Or E2.Reg); Exit; End;
    Case Sz Of
      'B' : C := 1;
      'L' : C := 2;
    Else C := 3;
    End;
    AsW((C Shl 12) Or (E2.Reg Shl 9) Or (E2.Mode Shl 6) Or AsEaField(E1));
    AsExt(E1, Sc); AsExt(E2, Sc);
    Exit;
  End;
  If Mn = 'MOVEM' Then
  Begin
    If Sz = 'L' Then C := $40 Else C := 0;
    If (Pos('(', AsOp[0]) = 0) And AsRegList(AsOp[0], M) Then
    Begin
      If Not AsParseEA(AsOp[1], E2) Then Exit;
      If E2.Mode = 4 Then M := AsRev16(M);
      AsW($4880 Or C Or AsEaField(E2)); AsW(M); AsExt(E2, 1);
    End
    Else If AsRegList(AsOp[1], M) Then
    Begin
      If Not AsParseEA(AsOp[0], E1) Then Exit;
      AsW($4C80 Or C Or AsEaField(E1)); AsW(M); AsExt(E1, 1);
    End
    Else AsErr('liste de registres incorrecte');
    Exit;
  End;
  If Mn = 'LEA' Then Begin AsW($41C0 Or (E2.Reg Shl 9) Or AsEaField(E1)); AsExt(E1, 2); Exit; End;
  If Mn = 'PEA' Then Begin AsW($4840 Or AsEaField(E1)); AsExt(E1, 2); Exit; End;
  If (Mn = 'JMP') Or (Mn = 'JSR') Then
  Begin
    If Mn = 'JMP' Then AsW($4EC0 Or AsEaField(E1)) Else AsW($4E80 Or AsEaField(E1));
    AsExt(E1, 2);
    Exit;
  End;
  If (Mn = 'CLR') Or (Mn = 'NEG') Or (Mn = 'NEGX') Or (Mn = 'NOT') Or (Mn = 'TST') Then
  Begin
    If Mn = 'CLR' Then C := $4200 Else If Mn = 'NEG' Then C := $4400 Else If Mn = 'NEGX' Then C := $4000
    Else If Mn = 'NOT' Then C := $4600 Else C := $4A00;
    AsW(C Or (Sc Shl 6) Or AsEaField(E1)); AsExt(E1, Sc);
    Exit;
  End;
  If Mn = 'EXT' Then Begin If Sz = 'L' Then AsW($48C0 Or E1.Reg) Else AsW($4880 Or E1.Reg); Exit; End;
  If Mn = 'SWAP' Then Begin AsW($4840 Or E1.Reg); Exit; End;
  If Mn = 'TAS' Then Begin AsW($4AC0 Or AsEaField(E1)); AsExt(E1, 0); Exit; End;
  If Mn = 'NBCD' Then Begin AsW($4800 Or AsEaField(E1)); AsExt(E1, 0); Exit; End;
  If Mn = 'TRAP' Then Begin AsW($4E40 Or (E1.Val And 15)); Exit; End;
  If Mn = 'STOP' Then Begin AsW($4E72); AsW(E1.Val); Exit; End;
  If Mn = 'UNLK' Then Begin AsW($4E58 Or E1.Reg); Exit; End;
  If Mn = 'LINK' Then Begin AsW($4E50 Or E1.Reg); AsW(E2.Val); Exit; End;
  If Mn = 'CHK' Then Begin AsW($4180 Or (E2.Reg Shl 9) Or AsEaField(E1)); AsExt(E1, 1); Exit; End;
  If (Mn = 'MULU') Or (Mn = 'MULS') Or (Mn = 'DIVU') Or (Mn = 'DIVS') Then
  Begin
    If Mn = 'MULU' Then C := $C0C0 Else If Mn = 'MULS' Then C := $C1C0 Else If Mn = 'DIVU' Then C := $80C0 Else C := $81C0;
    AsW(C Or (E2.Reg Shl 9) Or AsEaField(E1)); AsExt(E1, 1);
    Exit;
  End;
  If Mn = 'EXG' Then
  Begin
    If (E1.Mode = 0) And (E2.Mode = 0) Then AsW($C140 Or (E1.Reg Shl 9) Or E2.Reg)
    Else If (E1.Mode = 1) And (E2.Mode = 1) Then AsW($C148 Or (E1.Reg Shl 9) Or E2.Reg)
    Else If (E1.Mode = 0) Then AsW($C188 Or (E1.Reg Shl 9) Or E2.Reg)
    Else AsW($C188 Or (E2.Reg Shl 9) Or E1.Reg);
    Exit;
  End;
  If (Mn = 'ADDQ') Or (Mn = 'SUBQ') Then
  Begin
    If (AsPass = 2) And ((E1.Val < 1) Or (E1.Val > 8)) Then AsErr('valeur hors limites (1 a 8)');
    If Mn = 'ADDQ' Then C := $5000 Else C := $5100;
    AsW(C Or ((E1.Val And 7) Shl 9) Or (Sc Shl 6) Or AsEaField(E2)); AsExt(E2, Sc);
    Exit;
  End;
  If (Mn = 'ADDX') Or (Mn = 'SUBX') Or (Mn = 'ABCD') Or (Mn = 'SBCD') Then
  Begin
    If Mn = 'ADDX' Then C := $D100 Else If Mn = 'SUBX' Then C := $9100 Else If Mn = 'ABCD' Then C := $C100 Else C := $8100;
    If (Mn = 'ADDX') Or (Mn = 'SUBX') Then C := C Or (Sc Shl 6);
    If E1.Mode = 4 Then C := C Or 8;
    AsW(C Or (E2.Reg Shl 9) Or E1.Reg);
    Exit;
  End;
  If Mn = 'CMPM' Then Begin AsW($B108 Or (E2.Reg Shl 9) Or (Sc Shl 6) Or E1.Reg); Exit; End;
  If (Mn = 'BTST') Or (Mn = 'BCHG') Or (Mn = 'BCLR') Or (Mn = 'BSET') Then
  Begin
    If Mn = 'BTST' Then C := 0 Else If Mn = 'BCHG' Then C := $40 Else If Mn = 'BCLR' Then C := $80 Else C := $C0;
    If E1.Mode = 0 Then Begin AsW($0100 Or C Or (E1.Reg Shl 9) Or AsEaField(E2)); AsExt(E2, 0); End
    Else Begin AsW($0800 Or C Or AsEaField(E2)); AsW(E1.Val And $FF); AsExt(E2, 0); End;
    Exit;
  End;
  { decalages et rotations }
  Ty := -1;
  B := Copy(Mn, 1, Length(Mn) - 1);
  If B = 'AS' Then Ty := 0 Else If B = 'LS' Then Ty := 1 Else If B = 'ROX' Then Ty := 2 Else If B = 'RO' Then Ty := 3;
  If (Ty >= 0) And ((Mn[Length(Mn)] = 'L') Or (Mn[Length(Mn)] = 'R')) Then
  Begin
    If Mn[Length(Mn)] = 'L' Then Dir := 1 Else Dir := 0;
    If N = 1 Then
    Begin
      AsW($E0C0 Or (Ty Shl 9) Or (Dir Shl 8) Or AsEaField(E1)); AsExt(E1, 1);
    End
    Else If E1.Mode = 0 Then AsW($E020 Or (E1.Reg Shl 9) Or (Dir Shl 8) Or (Sc Shl 6) Or (Ty Shl 3) Or E2.Reg)
    Else
    Begin
      If (AsPass = 2) And ((E1.Val < 1) Or (E1.Val > 8)) Then AsErr('valeur hors limites (1 a 8)');
      AsW($E000 Or ((E1.Val And 7) Shl 9) Or (Dir Shl 8) Or (Sc Shl 6) Or (Ty Shl 3) Or E2.Reg);
    End;
    Exit;
  End;
  { operations a deux operandes }
  If (Mn = 'ADD') Or (Mn = 'SUB') Or (Mn = 'AND') Or (Mn = 'OR') Or (Mn = 'EOR') Or (Mn = 'CMP') Or
     (Mn = 'ADDA') Or (Mn = 'SUBA') Or (Mn = 'CMPA') Or (Mn = 'ADDI') Or (Mn = 'SUBI') Or (Mn = 'ANDI') Or
     (Mn = 'ORI') Or (Mn = 'EORI') Or (Mn = 'CMPI') Then
  Begin
    B := Mn;
    If (B[Length(B)] = 'I') Or (B[Length(B)] = 'A') Then B := Copy(B, 1, Length(B) - 1);
    { vers un registre d'adresse }
    If E2.Mode = 1 Then
    Begin
      If B = 'ADD' Then C := $D0C0 Else If B = 'SUB' Then C := $90C0 Else If B = 'CMP' Then C := $B0C0
      Else Begin AsErr('registre d''adresse impossible ici'); Exit; End;
      If Sz = 'L' Then C := C Or $100;
      AsW(C Or (E2.Reg Shl 9) Or AsEaField(E1));
      If Sz = 'L' Then AsExt(E1, 2) Else AsExt(E1, 1);
      Exit;
    End;
    { immediat }
    If (E1.Mode = 7) And (E1.Reg = 4) And ((E2.Mode <> 0) Or (Mn[Length(Mn)] = 'I') Or (B = 'EOR') Or (B = 'CMP')) Then
    Begin
      If B = 'OR' Then C := $0000 Else If B = 'AND' Then C := $0200 Else If B = 'SUB' Then C := $0400
      Else If B = 'ADD' Then C := $0600 Else If B = 'EOR' Then C := $0A00 Else C := $0C00;
      If (E2.Mode = 9) Or (E2.Mode = 8) Then
      Begin
        If E2.Mode = 9 Then AsW(C Or $3C) Else AsW(C Or $7C);
        AsW(E1.Val And $FFFF);
        Exit;
      End;
      AsW(C Or (Sc Shl 6) Or AsEaField(E2));
      AsExt(E1, Sc); AsExt(E2, Sc);
      Exit;
    End;
    If B = 'ADD' Then C := $D000 Else If B = 'SUB' Then C := $9000 Else If B = 'AND' Then C := $C000
    Else If B = 'OR' Then C := $8000 Else If B = 'EOR' Then C := $B100 Else C := $B000;
    If B = 'EOR' Then
    Begin
      AsW(C Or (E1.Reg Shl 9) Or (Sc Shl 6) Or AsEaField(E2)); AsExt(E2, Sc);
    End
    Else If E2.Mode = 0 Then
    Begin
      AsW(C Or (E2.Reg Shl 9) Or (Sc Shl 6) Or AsEaField(E1)); AsExt(E1, Sc);
    End
    Else If (E1.Mode = 0) And (B <> 'CMP') Then
    Begin
      AsW(C Or $100 Or (E1.Reg Shl 9) Or (Sc Shl 6) Or AsEaField(E2)); AsExt(E2, Sc);
    End
    Else AsErr('combinaison d''op'#233'randes impossible');
    Exit;
  End;
  AsErr('instruction inconnue : ' + Mn);
End;

{ ---------------------------------------------------------- directives et lignes }

Procedure AsData(Sz : Char; Ops : String);
Var N, I, K, V : LongInt; S : String; Rel : Boolean; Q : Char;
Begin
  N := AsSplit(Ops, AsDOp);
  For I := 0 To MinL(N, 64) - 1 Do
  Begin
    S := AsDOp[I];
    If (Sz = 'B') And (Length(S) >= 2) And ((S[1] = '''') Or (S[1] = '"')) And (S[Length(S)] = S[1]) Then
    Begin
      Q := S[1];
      K := 2;
      While K < Length(S) Do
      Begin
        AsB(Ord(S[K]));
        If (S[K] = Q) And (K + 1 < Length(S)) And (S[K + 1] = Q) Then Inc(K);
        Inc(K);
      End;
      Continue;
    End;
    V := AsEval(S, Rel);
    Case Sz Of
      'B' : AsB(V);
      'L' : AsL(V, Rel);
    Else
      AsW(V);
    End;
  End;
End;

Procedure AsLineDo(L : String);
Var I, K, V : LongInt; Lab, Mn, Ops, U : String; Sz : Char; Rel : Boolean; Q : Char;
Begin
  { commentaires }
  If (L = '') Or (L[1] = '*') Or (L[1] = ';') Then Exit;
  Q := #0;
  For I := 1 To Length(L) Do
  Begin
    If Q <> #0 Then Begin If L[I] = Q Then Q := #0; End
    Else If (L[I] = '''') Or (L[I] = '"') Then Q := L[I]
    Else If L[I] = ';' Then Begin L := Copy(L, 1, I - 1); Break; End;
  End;
  For I := 1 To Length(L) Do If L[I] = #9 Then L[I] := ' ';
  Lab := '';
  If (L <> '') And (L[1] <> ' ') Then
  Begin
    K := 1;
    While (K <= Length(L)) And (L[K] <> ' ') And (L[K] <> ':') And (L[K] <> '=') Do Inc(K);
    Lab := Copy(L, 1, K - 1);
    If (K <= Length(L)) And (L[K] = ':') Then Inc(K);
    L := Copy(L, K, 255);
  End;
  L := Trim(L);
  { "etiquette: instruction" sur une ligne commencant par un blanc }
  K := Pos(':', L);
  If (Lab = '') And (K > 1) And (Pos(' ', Copy(L, 1, K)) = 0) And (Pos('''', Copy(L, 1, K)) = 0) Then
  Begin
    Lab := Copy(L, 1, K - 1);
    L := Trim(Copy(L, K + 1, 255));
  End;
  K := Pos(' ', L);
  If K > 0 Then Begin Mn := Copy(L, 1, K - 1); Ops := Trim(Copy(L, K + 1, 255)); End
  Else Begin Mn := L; Ops := ''; End;
  If (Mn <> '') And (Mn[1] = '=') Then Begin Ops := Trim(Copy(L, 2, 255)); Mn := 'EQU'; End;
  U := UpStr(Mn);
  Sz := ' ';
  K := Pos('.', U);
  If (K > 1) And (K = Length(U) - 1) Then
  Begin
    Sz := U[Length(U)];
    U := Copy(U, 1, K - 1);
  End;
  If (U = 'EQU') Or (U = 'SET') Then
  Begin
    If Lab = '' Then Begin AsErr('nom attendu avant EQU'); Exit; End;
    V := AsEval(Ops, Rel);
    AsDefine(Lab, V, Rel, U = 'SET');
    Exit;
  End;
  If Lab <> '' Then
  Begin
    If (Lab[1] <> '.') And (Lab[Length(Lab)] <> '$') Then AsLastG := UpStr(Copy(Lab, 1, 32));
    AsDefine(Lab, AsPc, True, False);
  End;
  If U = '' Then Exit;
  If (U = 'SECTION') Or (U = 'XDEF') Or (U = 'XREF') Or (U = 'IDNT') Or (U = 'OPT') Or (U = 'MACHINE') Then Exit;
  If U = 'END' Then Begin AsEnd := True; Exit; End;
  If U = 'EVEN' Then Begin If Odd(AsPc) Then AsB(0); Exit; End;
  If U = 'CNOP' Then
  Begin
    K := Pos(',', Ops);
    If K > 0 Then V := AsEval(Copy(Ops, K + 1, 40), Rel) Else V := 2;
    If V < 1 Then V := 2;
    If Odd(AsPc) Then AsB(0);
    While (AsPc Mod V) <> 0 Do AsW($4E71);
    Exit;
  End;
  If U = 'DC' Then Begin AsData(Sz, Ops); Exit; End;
  If U = 'DS' Then
  Begin
    V := AsEval(Ops, Rel);
    If Sz = 'L' Then V := V * 4 Else If Sz <> 'B' Then V := V * 2;
    If (Sz <> 'B') And Odd(AsPc) Then AsB(0);
    If (V < 0) Or (V > 65536) Then Begin AsErr('taille incorrecte'); Exit; End;
    For K := 1 To V Do AsB(0);
    Exit;
  End;
  If (U = 'INCLUDE') Or (U = 'INCBIN') Or (U = 'MACRO') Or (U = 'INCDIR') Then
  Begin
    AsErr(U + ' n''est pas pris en charge');
    Exit;
  End;
  If Odd(AsPc) Then AsErr('instruction '#224' une adresse impaire (EVEN ?)');
  AsInstr(U, Sz, Ops);
End;

{ assemble le texte B ; renvoie la taille du code (-1 si erreurs) }
Function AsRun(B : PBytes; Len : LongInt) : LongInt;
Var I, P : LongInt; L : String;
Begin
  AsRun := -1;
  If AsOut = Nil Then AsOut := BigMem(AsMax + 16);
  If AsSN = Nil Then AsSN := BigMem(SizeOf(TAsSNArr));
  FillChar(AsOut^, AsMax, 0);
  AsSymN := 0; AsErrN := 0; AsMsgN := 0; AsRelN := 0;
  For P := 1 To 2 Do
  Begin
    AsPass := P; AsPc := 0; AsLine := 0; AsLastG := ''; AsEnd := False;
    L := '';
    I := 0;
    While (I <= Len) And Not AsEnd Do
    Begin
      If (I = Len) Or (B^[I] = 10) Then
      Begin
        Inc(AsLine);
        If (L <> '') And (L[Length(L)] = #13) Then L := Copy(L, 1, Length(L) - 1);
        AsLineDo(L);
        L := '';
        If (AsErrN > 20) Then Exit;
      End
      Else If Length(L) < 250 Then L := L + Chr(B^[I]);
      Inc(I);
    End;
    If AsPc > AsMax - 8 Then Begin AsErr('programme trop grand'); Exit; End;
  End;
  If AsErrN = 0 Then AsRun := AsPc;
End;

{ fichier HUNK : en-tete, code, relogements, fin }
Procedure AsPutL(O : PBytes; Var N : LongInt; V : LongInt);
Begin
  O^[N] := (V Shr 24) And 255; O^[N + 1] := (V Shr 16) And 255; O^[N + 2] := (V Shr 8) And 255; O^[N + 3] := V And 255;
  N := N + 4;
End;

Function AsHunk(Var Len : LongInt) : PBytes;
Var O : PBytes; N, Lw, I, K : LongInt;
Begin
  Lw := (AsPc + 3) Div 4;
  O := BigMem(Lw * 4 + AsRelN * 4 + 64 + 16);
  N := 0;
  AsPutL(O, N, $3F3); AsPutL(O, N, 0); AsPutL(O, N, 1); AsPutL(O, N, 0); AsPutL(O, N, 0); AsPutL(O, N, Lw);
  AsPutL(O, N, $3E9); AsPutL(O, N, Lw);
  For I := 0 To Lw * 4 - 1 Do
  Begin
    If I < AsPc Then O^[N] := AsOut^[I] Else O^[N] := 0;
    Inc(N);
  End;
  If AsRelN > 0 Then
  Begin
    AsPutL(O, N, $3EC); AsPutL(O, N, AsRelN); AsPutL(O, N, 0);
    For K := 0 To AsRelN - 1 Do AsPutL(O, N, AsRel[K]);
    AsPutL(O, N, 0);
  End;
  AsPutL(O, N, $3F2);
  Len := N;
  AsHunk := O;
End;

{ commande Asm de l'AmigaShell : Asm FROM/A,TO }
Function AsmCmd(Args : String; Fin, Fout : LongInt) : LongInt;
Var Src, Dst : String; B, O : PBytes; Len, N, I, K, Sz : LongInt;
Begin
  AsmCmd := 10;
  If Not BArgs('FROM/A,TO', Args) Then Exit;
  Src := BA.Str[0];
  Dst := BA.Str[1];
  If Dst = '' Then
  Begin
    Dst := Src;
    K := Length(Dst);
    While (K > 0) And (Dst[K] <> '.') And (Dst[K] <> '/') And (Dst[K] <> ':') Do Dec(K);
    If (K > 0) And (Dst[K] = '.') Then Dst := Copy(Dst, 1, K - 1) Else Dst := Dst + '.exe';
  End;
  If Not VLoad(BPath(Src), B, Len) Then
  Begin
    AsmCmd := BErr(205);
    Exit;
  End;
  N := AsRun(B, Len);
  BigFree(B, Len + 16);
  For I := 0 To AsMsgN - 1 Do Prn(AsMsgs[I]);
  If N < 0 Then
  Begin
    Prn('Asm : ' + IStr(AsErrN) + ' erreur(s), aucun programme '#233'crit');
    Exit;
  End;
  O := AsHunk(Len);
  Sz := (AsPc + 3) Div 4 * 4 + AsRelN * 4 + 80;
  If Not VSave(BPath(Dst), O, Len) Then
  Begin
    BigFree(O, Sz);
    Prn('Asm : impossible d'''#233'crire ' + Dst);
    AsmCmd := 20;
    Exit;
  End;
  BigFree(O, Sz);
  Prn('Asm : ' + IStr(AsLine) + ' lignes, ' + IStr(N) + ' octets de code, ' + IStr(AsRelN) +
    ' relogement(s) -> ' + Dst);
  AsmCmd := 0;
End;

{ AMIGA /ASM source destination : fichiers de l'hote }
Procedure AsmHost(Src, Dst : String);
Var B, O : PBytes; Len, N, I, H : LongInt;
Begin
  If Not HLoad(Src, B, Len) Then
  Begin
    ComOut('AMIGA /ASM : impossible de lire ' + Src);
    Exit;
  End;
  N := AsRun(B, Len);
  BigFree(B, Len + 16);
  For I := 0 To AsMsgN - 1 Do ComOut(AsMsgs[I]);
  If N < 0 Then
  Begin
    ComOut('AMIGA /ASM : ' + IStr(AsErrN) + ' erreur(s)');
    Exit;
  End;
  O := AsHunk(Len);
  I := (AsPc + 3) Div 4 * 4 + AsRelN * 4 + 80;
  H := HCreate(Dst);
  If H = -1 Then ComOut('AMIGA /ASM : impossible d''ecrire ' + Dst)
  Else
  Begin
    If HWrite(H, O^, Len) <> Len Then ComOut('AMIGA /ASM : erreur d''ecriture');
    HClose(H);
    ComOut('AMIGA /ASM : ' + IStr(AsLine) + ' lignes, ' + IStr(N) + ' octets de code, ' + IStr(AsRelN) + ' relogement(s) -> ' + Dst);
  End;
  BigFree(O, I);
End;
{ ---------------------------------------------------------- aiguillage des programmes integres }

{ fichier donne au programme : premier argument (Path est le chemin du
  programme lui-meme), relatif au repertoire courant du Shell }
Function ToolArg(Args, Path : String) : String;
Var S : String;
Begin
  S := Trim(Args);
  If (S <> '') And (S[1] = '"') Then
  Begin
    S := Copy(S, 2, 255);
    If Pos('"', S) > 0 Then S := Copy(S, 1, Pos('"', S) - 1);
  End
  Else If Pos(' ', S) > 0 Then S := Copy(S, 1, Pos(' ', S) - 1);
  If S <> '' Then S := Resolve(S, CurDir);
  ToolArg := S;
End;

Procedure ToolOpen(Id : LongInt; Args, Path : String);
Var F : String;
Begin
  F := ToolArg(Args, Path);
  Case Id Of
    10..22 : PrefsOpen(Id);
    30 : ClockOpen;
    31 : ViewOpen(F);
    32 : If TextOpen(AK_NOTE, F) = 0 Then ;
    33 : CalcOpen;
    34 : If F = '' Then Notice('More', 'Usage : More <fichier>')
         Else If TextOpen(AK_MORE, F) = 0 Then ;
    35 : IconEditOpen(F);
    36 : MemOpen;
    37 : KsOpen;
    38 : JoyOpen;
    41 : FormatOpen;
    42 : DiskCopyOpen;
    43 : Notice('FixFonts', 'Les polices du syst'#232'me sont '#224' jour :' + Chr(10) + 'topaz 8 points et plaque 16 points.');
    44 : Notice('NoFastMem', 'La m'#233'moire Fast se r'#232'gle dans la fen'#234'tre' + Chr(10) +
           'Amiga d''OS2-Zero : menu Machine,' + Chr(10) + 'M'#233'moire Fast (Aucune pour l''enlever).');
    45 : Notice('RexxMast', 'ARexx n''est pas disponible' + Chr(10) + 'dans cette version.');
  End;
End;

Procedure ToolEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My : LongInt);
Begin
  Case Ap[A].Kind Of
    10..22 : PrefsEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My);
    AK_CLOCK : ClockEvent(A, Wi, Cls, Code);
    AK_NOTE, AK_MORE, AK_VIEW : TextEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My);
    AK_PIC : PicEvent(A, Wi, Cls, Code, Qu, IAdr, Mx, My);
    AK_CALC : CalcEvent(A, Wi, Cls, Code, IAdr);
    AK_ICONED : IeEvent(A, Wi, Cls, Code, IAdr, Mx, My);
    AK_MEM : If Cls = IDCMP_CLOSEWINDOW Then AppFree(A) Else If Cls = IDCMP_REFRESHWINDOW Then Begin Ap[A].V[2] := 0; MemDraw(A); End;
    AK_KEYS : KsEvent(A, Cls, Code, IAdr);
    AK_JOY : If Cls = IDCMP_CLOSEWINDOW Then AppFree(A) Else If Cls = IDCMP_REFRESHWINDOW Then JoyDraw(A, True);
    AK_FORMAT : FmtEvent(A, Cls, Code, IAdr);
    AK_DCOPY : DcEvent(A, Cls, IAdr);
  End;
End;

Procedure ToolTick(A : LongInt);
Begin
  Case Ap[A].Kind Of
    AK_CLOCK : ClockTick(A);
    AK_PIC : PicTick(A);
    AK_MEM : If (FrameCount Mod 25) = 0 Then MemDraw(A);
    AK_JOY : JoyDraw(A, False);
    AK_FORMAT : FmtTick(A);
    AK_DCOPY : DcTick(A);
  End;
End;
{ ==================================================================== }
{ Interface de l'hote : fenetre de Presentation Manager, plein ecran,  }
{ son (MDM.DLL), manette (GAMEPAD.DLL), mode /TEST                      }
{ ==================================================================== }

{$IFDEF OS2PC}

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
  idFile = 100; idIns = 101; idEj = 102; idNewDisk = 103; idExit = 106;
  idMach = 200; idReset = 201; idPause = 202; idCpuM = 203; idChipM = 204; idFastM = 205; idSpdM = 206;
  idVidM = 207; idResM = 208;
  idCpu0 = 210;                        { 210, 211 : 68000, 68020 }
  idChip0 = 215;                       { 215 a 217 : 512 Ko, 1 Mo, 2 Mo }
  idFast0 = 220;                       { 220 a 224 : aucune, 1, 2, 4, 8 Mo }
  idSpd0 = 230;                        { 230 a 232 : normale, 200 %, maximale }
  idVid0 = 235;                        { 235, 236 : PAL, NTSC }
  idRes0 = 240;                        { 240 a 243 : modes du Workbench }
  idOpt = 300; idPad = 301; idSound = 302; idKeyPad = 303; idFilter = 304;
  idHelpM = 400; idUsage = 401; idKeys = 402; idAbout = 403;
  TimerId = 1;
  PmW = 640; PmH = 480;
  SpeedTab : Array[0..2] Of LongInt = (100, 200, 0);
  ChipTab : Array[0..2] Of LongInt = (512, 1024, 2048);
  FastTab : Array[0..4] Of LongInt = (0, 1024, 2048, 4096, 8192);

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
  PNameZ, PNameZ2 : Array[0..511] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  LBuf : Array[0..2047] Of Byte;
  LLen : LongInt;
  { reglages }
  SpeedSel, WantChip, WantFast, WantCpu, WantRes : LongInt;
  WantPal : Boolean;
  SndOn, PadOn, KeyPadJoy, FsMode, FsNoVbe : Boolean;
  DiskPath : String;
  StartArg : String;
  { fil de l'emulation }
  EmuTid : LongInt;
  EmuQuit, EmuGone, Paused : Boolean;
  EmuFrames : LongInt;
  ReqOp : LongInt;                     { 1 inserer ReqPath, 2 ejecter, 3 disquette vierge ReqPath }
  ReqPath : String;
  ResReq : LongInt;                    { mode du Workbench demande (-1 : aucun) }
  { entrees }
  HostCx, HostCy, HostBtn, LastCx, LastCy, LastBtn : LongInt;
  HostIn : Boolean;
  KeyDn : Array[0..127] Of Boolean;
  JoyKeys : LongInt;
  { image }
  DrawPend : Boolean;
  DrawY1, DrawY2 : LongInt;
  { fenetre : hauteur de la zone client (PmH, ou moins quand le bureau est
    trop bas pour la fenetre entiere : l'image est alors reduite) }
  ClH : LongInt;
  SmBuf : PBytes;
  { cadence }
  PaceT0, PaceAcc : LongInt;
  PaceReset : Boolean;
  FpsT, FpsN, FpsVal : LongInt;
  { /TEST }
  TestCmd : String;
  TestSt, TestT, TestShell, TestMs : LongInt;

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
  LLen := 0; LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 2040 Then
    Begin
      If S[K] = '|' Then LBuf[LLen] := 10 Else LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function PrfGet(Key : String) : String;
Var B : Array[0..299] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := PrfQueryProfileString(-1, PZ('AMIGA'), PZ2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, PZ('AMIGA'), PZ2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  PrfInt := SVal(S, Def);
End;

Procedure SaveSettings;
Begin
  PrfPut('CHIP', IStr(WantChip));
  PrfPut('FAST', IStr(WantFast));
  PrfPut('CPU', IStr(WantCpu));
  PrfPut('PAL', IStr(Ord(WantPal)));
  PrfPut('SPEED', IStr(SpeedSel));
  PrfPut('SOUND', IStr(Ord(SndOn)));
  PrfPut('FILTER', IStr(Ord(SndFilter)));
  PrfPut('PAD', IStr(Ord(PadOn)));
  PrfPut('KEYPAD', IStr(Ord(KeyPadJoy)));
  PrfPut('DF0', DiskPath);
End;

Procedure LoadSettings;
Begin
  WantChip := PrfInt('CHIP', 1024);
  If (WantChip <> 512) And (WantChip <> 1024) And (WantChip <> 2048) Then WantChip := 1024;
  WantFast := PrfInt('FAST', 2048);
  If (WantFast <> 0) And (WantFast <> 1024) And (WantFast <> 2048) And (WantFast <> 4096) And (WantFast <> 8192) Then WantFast := 2048;
  WantCpu := PrfInt('CPU', 0);
  If WantCpu <> 2 Then WantCpu := 0;
  WantPal := PrfInt('PAL', 1) <> 0;
  SpeedSel := MinL(2, MaxL(0, PrfInt('SPEED', 0)));
  SndOn := PrfInt('SOUND', 1) <> 0;
  SndFilter := PrfInt('FILTER', 1) <> 0;
  PadOn := PrfInt('PAD', 1) <> 0;
  KeyPadJoy := PrfInt('KEYPAD', 0) <> 0;
  DiskPath := PrfGet('DF0');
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

{ ---------------------------------------------------------- son : MDM.DLL }

Var
  MdmMod, FnStream, FnFeed, FnStop : LongInt;
  StreamOn : Boolean;
  Fed, SndT0, SndF0 : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;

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

Procedure SndPut(L, R : LongInt);
Var P : LongInt;
Begin
  If L > 32000 Then L := 32000; If L < -32000 Then L := -32000;
  If R > 32000 Then R := 32000; If R < -32000 Then R := -32000;
  P := (Fed Mod RingS) * 4;
  PokeL(LongInt(@Ring) + P, (L And $FFFF) Or (R Shl 16));
  Inc(Fed);
End;

Procedure SndStart;
Var K : LongInt;
Begin
  StreamOn := False; Fed := 0;
  If FnStream = 0 Then Exit;
  FillChar(Ring, RingBytes, 0);
  For K := 1 To 2600 Do SndPut(0, 0);
  SndT0 := NowMs; SndF0 := 0;
  If DllCall(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := True;
    Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
  End;
End;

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

{ echantillons de la trame (SndBufL/R de Paula) vers l'anneau de MDM }
Procedure SoundFrame;
Var I, T : LongInt;
Begin
  If Not StreamOn Then
  Begin
    SndN := 0;
    Exit;
  End;
  T := SndTarget;
  If Fed > T + 4410 Then SndN := 0;
  If Fed < T - 4410 Then
    While Fed < T - 2205 Do SndPut(0, 0);
  For I := 0 To SndN - 1 Do SndPut(SndBufL[I] * 4, SndBufR[I] * 4);
  SndN := 0;
  If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := False;
  If Fed > 400000000 Then
  Begin
    SndStop;
    SndStart;
  End;
End;

{ ---------------------------------------------------------- manette : GAMEPAD.DLL }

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

{ etat de la manette : 0 haut, 1 bas, 2 gauche, 3 droite, 7 tir, 6 tir 2 }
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
  If (B And $05) <> 0 Then N := N Or $80;
  If (B And $0A) <> 0 Then N := N Or $40;
  If (N And 3) = 3 Then N := N And Not 3;
  If (N And 12) = 12 Then N := N And Not 12;
  PadByte := N;
End;

Procedure PostQuit; Forward;

{ ---------------------------------------------------------- clavier }

{ code de balayage du PC (jeu 1) -> code brut de l'Amiga ; -1 : aucune }
Function PcToAmiga(Sc : LongInt; Ext : Boolean) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If Ext Then
  Begin
    Case Sc Of
      $48 : R := $4C; $50 : R := $4D; $4D : R := $4E; $4B : R := $4F;
      $53 : R := $46;                     { Suppr -> Del }
      $1C : R := $43;                     { Entree du pave }
      $35 : R := $5C;                     { / du pave }
      $1D : R := $63;                     { Ctrl droit }
      $38 : R := $65;                     { Alt Gr -> Alt droit }
      $5B : R := $66; $5C : R := $67;     { touches Windows -> Amiga }
      $49, $52 : R := $5F;                { PgPrec, Inser -> Help }
      $47 : R := $66;                     { Debut -> Amiga gauche }
      $4F, $51 : R := $67;                { Fin, PgSuiv -> Amiga droite }
    End;
    PcToAmiga := R;
    Exit;
  End;
  Case Sc Of
    $01 : R := $45;
    $02..$0B : R := Sc - 1;
    $0C : R := $0B; $0D : R := $0C; $0E : R := $41; $0F : R := $42;
    $10..$19 : R := Sc;
    $1A : R := $1A; $1B : R := $1B; $1C : R := $44; $1D : R := $63;
    $1E..$26 : R := Sc + 2;
    $27 : R := $29; $28 : R := $2A; $29 : R := $00; $2A : R := $60; $2B : R := $0D;
    $2C..$32 : R := Sc + 5;
    $33 : R := $38; $34 : R := $39; $35 : R := $3A; $36 : R := $61; $37 : R := $5D;
    $38 : R := $64; $39 : R := $40; $3A : R := $62;
    $3B..$44 : R := Sc + $15;
    $47 : R := $3D; $48 : R := $3E; $49 : R := $3F; $4A : R := $4A;
    $4B : R := $2D; $4C : R := $2E; $4D : R := $2F; $4E : R := $5E;
    $4F : R := $1D; $50 : R := $1E; $51 : R := $1F; $52 : R := $0F; $53 : R := $3C;
    $56 : R := $30;
    $57 : R := $66;                       { F11 -> Amiga gauche }
    $58 : R := $67;                       { F12 -> Amiga droite }
  End;
  PcToAmiga := R;
End;

{ touche de l'hote : (code shl 8) or caractere, drapeaux du noyau
  ($10000 etendue, $20000 relachee, $40000/$60000 touche d'etat) }
Procedure HostKey(ScCh, Xt : LongInt);
Var Sc, Ch, Am, N : LongInt; Down, Ext : Boolean;
Begin
  Sc := (ScCh Shr 8) And $7F; Ch := ScCh And $FF;
  If Ch = $E0 Then Ch := 0;
  Ext := (Xt And $10000) <> 0;
  Down := ((Xt And $20000) = 0) And ((Xt And $60000) <> $60000);
  If Down And (Sc = $3E) And ((Xt And 8) <> 0) Then
  Begin
    { Alt+F4 : ferme la fenetre ; en plein ecran, termine la session }
    If FsMode Then UserQuit := True Else PostQuit;
    Exit;
  End;
  Am := PcToAmiga(Sc, Ext);
  If Am < 0 Then Exit;
  { pave numerique comme manette (port 2) : 8 4 6 2, 0 = tir }
  If KeyPadJoy And Not Ext Then
  Begin
    N := 0;
    Case Am Of
      $3E : N := 1; $1E : N := 2; $2D : N := 4; $2F : N := 8; $0F : N := $80;
    End;
    If N <> 0 Then
    Begin
      If Down Then JoyKeys := JoyKeys Or N Else JoyKeys := JoyKeys And Not N;
      Exit;
    End;
  End;
  If Down And KeyDn[Am] And ((Xt And $40000) = 0) Then
  Begin
    { repetition : touche enfoncee a nouveau (les editeurs l'attendent) }
    If Am >= $60 Then Exit;
  End;
  If (Xt And $40000) <> 0 Then
    If KeyDn[Am] = Down Then Exit;
  KeyDn[Am] := Down;
  If Ch >= 128 Then Ch := Cp850Lat[Ch];
  If Not Down Then Ch := 0;
  InPush(3, Am, Ord(Not Down), Ch);
End;

Procedure KeysUp;
Var K : LongInt;
Begin
  For K := 0 To 127 Do
    If KeyDn[K] Then
    Begin
      KeyDn[K] := False;
      InPush(3, K, 1, 0);
    End;
  JoyKeys := 0;
End;

{ ---------------------------------------------------------- trame }

Procedure JoySet(J : LongInt);
Var V : LongInt; R, L, U, D : Boolean;
Begin
  JoyPort2 := J;
  R := (J And 8) <> 0; L := (J And 4) <> 0; U := (J And 1) <> 0; D := (J And 2) <> 0;
  V := 0;
  If R Then V := V Or 2;
  If L Then V := V Or $200;
  If U Xor L Then V := V Or $100;
  If D Xor R Then V := V Or 1;
  Joy1Dat := V;
End;

Procedure HostRequests;
Begin
  If ReqOp <> 0 Then
  Begin
    Case ReqOp Of
      1 : Begin
            If DfIn Then DfEject;
            If Not DfInsert(ReqPath) Then ComOut('AMIGA : image illisible ' + ReqPath);
          End;
      2 : If DfIn Then DfEject;
      3 : Begin
            If DfFormat(ReqPath, 'Vierge') Then ;
          End;
    End;
    ReqOp := 0;
    DosListBuild;
    WbDiskChanged;
  End;
  If ResReq >= 0 Then
  Begin
    WbChangeMode(ResReq);
    ResReq := -1;
  End;
End;

{ /TEST : commande executee apres le demarrage, sortie sur COM1 }
Procedure TestFrame;
Var B : PBytes; Len, I : LongInt; S : String;
Begin
  Case TestSt Of
    0 : If (WbScr <> 0) And (EmuFrames > 100) Then
        Begin
          ComOut('AMIGA /TEST : Workbench ouvert (trame ' + IStr(EmuFrames) + ')');
          { sans commande : mesure de la vitesse de l'emulation (500
            trames sans fenetre ni attente) puis fin }
          If TestCmd = '' Then Begin TestSt := 4; TestT := EmuFrames; TestMs := NowMs; Exit; End;
          TestShell := ShellOpen(SM_BACK, '', TestCmd + ' >RAM:T/Test.out', '');
          TestSt := 1; TestT := EmuFrames; TestMs := NowMs;
        End;
    1 : If (TestShell <= 0) Or Not Ap[TestShell].Used Or (Ap[TestShell].Kind <> AK_SHELL) Or (EmuFrames - TestT > 3000) Then
        Begin
          If VLoad('RAM:T/Test.out', B, Len) Then
          Begin
            S := '';
            For I := 0 To Len - 1 Do
              If B^[I] = 10 Then Begin ComOut(S); S := ''; End
              Else If B^[I] >= 160 Then
              Begin
                { Latin-1 de l'Amiga -> UTF-8 de la console serie }
                If Length(S) < 249 Then S := S + Chr($C0 Or (B^[I] Shr 6)) + Chr($80 Or (B^[I] And $3F));
              End
              Else If Length(S) < 250 Then S := S + Chr(B^[I]);
            If S <> '' Then ComOut(S);
            BigFree(B, Len + 16);
          End;
          ComOut('AMIGA /TEST : fin, trames ' + IStr(EmuFrames) + ' (commande : ' + IStr(EmuFrames - TestT) + ' trames en ' + IStr(NowMs - TestMs) + ' ms)');
          TestSt := 2; TestT := EmuFrames;
        End;
    2 : If EmuFrames - TestT > 50 Then Begin TestSt := 3; EmuQuit := True; AbortAll := True; End;
    4 : If EmuFrames - TestT >= 500 Then
        Begin
          TestMs := MaxL(1, NowMs - TestMs);
          ComOut('AMIGA /TEST : 500 trames en ' + IStr(TestMs) + ' ms (' + IStr(500000 Div TestMs) + ' trames/s)');
          TestSt := 3; EmuQuit := True; AbortAll := True;
        End;
  End;
End;

{ Programme de l'Amiga a lancer apres le demarrage (AMIGA prog.HNK, double
  clic sur un .HNK dans l'Explorateur, le bureau ou North Commander) :
  chemin de l'hote relatif a HostRoot ("BONJOUR.HNK", "DEMOS\X.HNK").
  Quand le Workbench est ouvert, il est lance comme par un double clic
  sur son icone (WbRunPath), sous son nom long d'AMIGA.IDX s'il en a un. }
Var StartHnk : String;

Procedure StartHnkRun;
Var I : LongInt; Rs, P : String;
Begin
  Rs := StartHnk; StartHnk := '';
  P := '';
  For I := 0 To IdxN - 1 Do
    If (P = '') And (UpStr(IdxH[I]) = UpStr(Rs)) Then P := 'WB:' + IdxV[I];
  If P = '' Then
  Begin
    For I := 1 To Length(Rs) Do If Rs[I] = '\' Then Rs[I] := '/';
    P := 'WB:' + Rs;
  End;
  Log('Lancement : ' + AmigaPath(P));
  WbRunPath(P, '');
End;

Procedure FrontFrame;
Var FrUs, Spd, Now, Due : LongInt;
Begin
  Inc(EmuFrames);
  HostRequests;
  JoySet(PadByte(0) Or JoyKeys);
  If TestMode Then TestFrame;
  If (StartHnk <> '') And (WbScr <> 0) And (EmuFrames > 100) Then StartHnkRun;
  { image : rangees changees remises au fil de la fenetre }
  If DirtyY2 >= DirtyY1 Then
  Begin
    If DrawPend Then
    Begin
      If DirtyY1 < DrawY1 Then DrawY1 := DirtyY1;
      If DirtyY2 > DrawY2 Then DrawY2 := DirtyY2;
    End
    Else
    Begin
      DrawY1 := DirtyY1; DrawY2 := DirtyY2;
      DrawPend := True;
    End;
    DirtyY1 := 9999; DirtyY2 := -1;
  End;
  FrUs := LinesPerFrame * 1000000 Div MaxL(1, LineRate);
  Spd := SpeedTab[SpeedSel];
  If SndOn And (Spd = 100) And Not Paused And Not TestMode And Not StreamOn And (FnStream <> 0) Then SndStart;
  If (Not SndOn Or (Spd <> 100) Or Paused) And StreamOn Then SndStop;
  SoundFrame;
  While Paused And Not AbortAll And Not EmuQuit Do
  Begin
    SleepMs(20);
    PaceReset := True;
  End;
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
Begin
  Dummy := KTaskCtl(37, 1, 0, 0);
  While Not EmuQuit Do
  Begin
    ChipKb := WantChip; FastKb := WantFast; CpuWant := WantCpu; PalWant := WantPal;
    MachineBoot;
    PaceReset := True; ForceFull := True;
    If (DiskPath <> '') And Not DfIn Then
    Begin
      If DfInsert(DiskPath) Then DosListBuild Else DiskPath := '';
    End;
    While Not EmuQuit And Not ResetWanted Do
    Begin
      RunLine;
      If UserQuit Then
      Begin
        { Quitter : en plein ecran, la fin du fil termine FsRun (retour
          au bureau) ; en fenetre, WM_CLOSE passe par PmShutdown }
        UserQuit := False;
        If FsMode Then EmuQuit := True Else PostQuit;
      End;
    End;
  End;
  If DfIn And DfDirty Then If DfSave Then ;
  SndStop;
  EmuGone := True;
  EmuThread := 0;
End;

Procedure EmuStart;
Begin
  EmuQuit := False; EmuGone := False; Paused := False;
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
  Paused := False;
  ColdResetReq;
End;

{ ==================================================================== }
{ Fenetre de Presentation Manager                                       }
{ ==================================================================== }

Var
  Hab, Hmq, Frame, Client, MenuHw : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DeskCx, DeskCy : LongInt;
  MenuOn, Active, PtrHidden, Captured : Boolean;
  InDlg : LongInt;
  MonOn, MonBusy : Boolean;
  MonPk : Array[0..3] Of LongInt;
  TitleS : String;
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
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, PZ(T), PZ2('Amiga'), 0, Fl Or MB_MOVEABLE);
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

Procedure PmItem(Style, Attr, Id : LongInt; S : String);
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
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idIns, '~Ins'#130'rer une disquette dans DF0:...');
  PmItem(MIS_TEXT, 0, idEj, #144'~jecter la disquette DF0:');
  PmItem(MIS_TEXT, 0, idNewDisk, '~Nouvelle disquette vierge (880 Ko)...');
  PmItem(MIS_SEPARATOR, 0, 0, '');
  PmItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'Alt+F4');
  PmMnClose(H1, 5);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idMach, '~Machine');
  H1 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idReset, '~R'#130'initialiser');
  PmItem(MIS_TEXT, 0, idPause, '~Pause');
  PmItem(MIS_SEPARATOR, 0, 0, '');
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idResM, 'R'#130'~solution du Workbench');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idRes0, 'PAL ~haute r'#130'solution (640 x 256)');
  PmItem(MIS_TEXT, 0, idRes0 + 1, '~NTSC haute r'#130'solution (640 x 200)');
  PmItem(MIS_TEXT, 0, idRes0 + 2, '~Productivit'#130' (640 x 480)');
  PmItem(MIS_TEXT, 0, idRes0 + 3, 'PAL ~entrelac'#130' (640 x 512)');
  PmMnClose(H2, 4);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idCpuM, 'P~rocesseur');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idCpu0, '68~000 (7 MHz)');
  PmItem(MIS_TEXT, 0, idCpu0 + 1, '680~20 (14 MHz)');
  PmMnClose(H2, 2);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idChipM, 'M'#130'moire ~Chip');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idChip0, '~512 Ko');
  PmItem(MIS_TEXT, 0, idChip0 + 1, '~1 Mo');
  PmItem(MIS_TEXT, 0, idChip0 + 2, '~2 Mo');
  PmMnClose(H2, 3);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idFastM, 'M'#130'moire ~Fast');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idFast0, '~Aucune');
  PmItem(MIS_TEXT, 0, idFast0 + 1, '~1 Mo');
  PmItem(MIS_TEXT, 0, idFast0 + 2, '~2 Mo');
  PmItem(MIS_TEXT, 0, idFast0 + 3, '~4 Mo');
  PmItem(MIS_TEXT, 0, idFast0 + 4, '~8 Mo');
  PmMnClose(H2, 5);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idVidM, '~Vid'#130'o');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idVid0, '~PAL (50 Hz)');
  PmItem(MIS_TEXT, 0, idVid0 + 1, '~NTSC (60 Hz)');
  PmMnClose(H2, 2);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpdM, 'Vi~tesse');
  H2 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idSpd0, '~Normale');
  PmItem(MIS_TEXT, 0, idSpd0 + 1, '~Double (200 %)');
  PmItem(MIS_TEXT, 0, idSpd0 + 2, '~Maximale');
  PmMnClose(H2, 3);
  PmMnClose(H1, 9);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idPad, '~Manette de jeu (port 2)');
  PmItem(MIS_TEXT, 0, idKeyPad, '~Pav'#130' num'#130'rique comme manette');
  PmItem(MIS_TEXT, 0, idSound, '~Son');
  PmItem(MIS_TEXT, 0, idFilter, '~Filtre audio');
  PmMnClose(H1, 4);
  PmItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := PmMnOpen;
  PmItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  PmItem(MIS_TEXT, 0, idKeys, '~Clavier et manette');
  PmItem(MIS_SEPARATOR, 0, 0, '');
  PmItem(MIS_TEXT, 0, idAbout, '~A propos d''Amiga...');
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
  For K := 0 To 3 Do MenuAttr(idRes0 + K, MIA_CHECKED, K = WbMode);
  MenuAttr(idCpu0, MIA_CHECKED, WantCpu = 0);
  MenuAttr(idCpu0 + 1, MIA_CHECKED, WantCpu = 2);
  For K := 0 To 2 Do MenuAttr(idChip0 + K, MIA_CHECKED, ChipTab[K] = WantChip);
  For K := 0 To 4 Do MenuAttr(idFast0 + K, MIA_CHECKED, FastTab[K] = WantFast);
  MenuAttr(idVid0, MIA_CHECKED, WantPal);
  MenuAttr(idVid0 + 1, MIA_CHECKED, Not WantPal);
  For K := 0 To 2 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedSel);
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idPad, MIA_CHECKED, PadOn);
  MenuAttr(idPad, MIA_DISABLED, Not PadOk);
  MenuAttr(idKeyPad, MIA_CHECKED, KeyPadJoy);
  MenuAttr(idSound, MIA_CHECKED, SndOn);
  MenuAttr(idSound, MIA_DISABLED, FnStream = 0);
  MenuAttr(idFilter, MIA_CHECKED, SndFilter);
  MenuAttr(idEj, MIA_DISABLED, DiskPath = '');
End;

{ ------------------------------------------- boites de dialogue }

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('AMIGADLG'), PZ2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  If FdDir = '' Then FdDir := 'C:\AMIGA\';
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

Procedure ChooseDisk;
Var N : String;
Begin
  N := DiskPath;
  If N = '' Then N := 'C:\AMIGA\';
  If Not FileDialog('Ins'#130'rer une disquette dans DF0:', '*.ADF', 'Ins'#130'rer', N) Then Exit;
  If Not PmFileExists(N) Then
  Begin
    Dummy := MsgBox('Fichier introuvable :|' + N, MB_OK Or MB_ERROR);
    Exit;
  End;
  DiskPath := N;
  ReqPath := N;
  ReqOp := 1;
End;

Procedure NewDisk;
Var N : String;
Begin
  N := 'C:\AMIGA\VIERGE.ADF';
  If Not FileDialog('Nouvelle disquette vierge (880 Ko)', '*.ADF', 'Cr'#130'er', N) Then Exit;
  If Pos('.', FeBase(N)) = 0 Then N := N + '.ADF';
  If PmFileExists(N) Then
    If MsgBox('Le fichier ' + N + ' existe d'#130'j'#133'.|Le remplacer par une disquette vierge ?',
              MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  DiskPath := N;
  ReqPath := N;
  ReqOp := 3;
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('Le Workbench s''ouvre au d'#130'marrage. Le disque Workbench (DH0:) est le r'#130'pertoire ');
  LAdd('C:\AMIGA d''OS2-Zero ; Ram Disk est en m'#130'moire ; DF0: est une image de disquette .ADF ');
  LAdd('choisie par le menu Fichier.||');
  LAdd('Double-cliquez sur un tiroir pour l''ouvrir, sur un programme pour le lancer (les vrais ');
  LAdd('programmes 68000 du tiroir Demos aussi). Le bouton droit de la souris ouvre les menus ');
  LAdd('de l''Amiga (Workbench, Fen'#136'tre, Ic'#147'nes, Outils).||');
  LAdd('System -> Shell ouvre l''AmigaShell (dir, list, cd, copy, type, info, version, asm...).||');
  LAdd('AMIGA /FS : plein '#130'cran (Ctrl+Echap revient au bureau d''OS2-Zero).||');
  LAdd('Quitter l''Amiga : Workbench -> Quitter..., la commande Quit tap'#130'e dans l''AmigaShell, ');
  LAdd('ou Alt+F4 (en fen'#136'tre et en plein '#130'cran).');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure HelpKeys;
Begin
  LClr;
  LAdd('Le clavier de l''Amiga suit la disposition du clavier d''OS2-Zero (KEYB).||');
  LAdd('F11 ou D'#130'but : touche Amiga gauche|F12, Fin ou Page suivante : touche Amiga droite|');
  LAdd('Page pr'#130'c'#130'dente ou Inser : Help|Alt : Alt de l''Amiga||');
  LAdd('Amiga droite + lettre : raccourci d''un menu ; Amiga gauche + M / N : '#130'crans.||');
  LAdd('Manette de jeu (GAMEPAD.DLL) : port 2 de l''Amiga ; croix, chapeau ou manche gauche, ');
  LAdd('boutons A ou X = tir.||');
  LAdd('Options -> Pav'#130' num'#130'rique comme manette : 8, 4, 6, 2 et 0 (tir).||');
  LAdd('Alt+F4 ferme l'''#130'mulateur.');
  Dummy := LMsgBox('Clavier et manette', MB_OK Or MB_INFORMATION);
End;

Procedure AboutBox;
Begin
  LClr;
  LAdd('Amiga pour OS2-Zero||');
  LAdd('Processeur 68000 ou 68020, Agnus (DMA, Copper, Blitter), Denise, Paula (son, disquette), ');
  LAdd('CIA.||');
  LAdd('Exec, AmigaDOS, Intuition, la graphics.library, le Workbench, l''AmigaShell et les ');
  LAdd('programmes du syst'#138'me sont r'#130#130'crits en Pascal : aucune ROM Kickstart ');
  LAdd('n''est utilis'#130'e.||');
  LAdd('Son : ');
  If FnStream <> 0 Then LAdd('MDM.DLL') Else LAdd('aucun (MDM.DLL absente)');
  LAdd(' ; manette : ');
  If PadOk Then LAdd('GAMEPAD.DLL') Else LAdd('aucune');
  LAdd('|Gladir.com - OS2-Zero');
  Dummy := LMsgBox('A propos', MB_OK Or MB_INFORMATION);
End;

Function AskReset(S : String) : Boolean;
Begin
  AskReset := MsgBox(S + '|L''Amiga va '#136'tre r'#130'initialis'#130'. Continuer ?', MB_YESNO Or MB_ICONQUESTION) = MBID_YES;
End;

Procedure PmCommand(Id : LongInt);
Var K : LongInt;
Begin
  Case Id Of
    idIns : ChooseDisk;
    idEj : Begin DiskPath := ''; ReqOp := 2; End;
    idNewDisk : NewDisk;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idReset : MachineReset;
    idPause : Paused := Not Paused;
    idPad : PadOn := Not PadOn;
    idKeyPad : KeyPadJoy := Not KeyPadJoy;
    idSound : SndOn := Not SndOn;
    idFilter : SndFilter := Not SndFilter;
    idUsage : HelpUsage;
    idKeys : HelpKeys;
    idAbout : AboutBox;
  Else
    If (Id >= idRes0) And (Id <= idRes0 + 3) Then ResReq := Id - idRes0
    Else If (Id >= idCpu0) And (Id <= idCpu0 + 1) Then
    Begin
      K := (Id - idCpu0) * 2;
      If (K <> WantCpu) And AskReset('Processeur chang'#130'.') Then
      Begin
        WantCpu := K;
        MachineReset;
      End;
    End
    Else If (Id >= idChip0) And (Id <= idChip0 + 2) Then
    Begin
      K := ChipTab[Id - idChip0];
      If (K <> WantChip) And AskReset('M'#130'moire Chip chang'#130'e.') Then
      Begin
        WantChip := K;
        MachineReset;
      End;
    End
    Else If (Id >= idFast0) And (Id <= idFast0 + 4) Then
    Begin
      K := FastTab[Id - idFast0];
      If (K <> WantFast) And AskReset('M'#130'moire Fast chang'#130'e.') Then
      Begin
        WantFast := K;
        MachineReset;
      End;
    End
    Else If (Id >= idVid0) And (Id <= idVid0 + 1) Then
    Begin
      If (WantPal <> (Id = idVid0)) And AskReset('Norme vid'#130'o chang'#130'e.') Then
      Begin
        WantPal := Id = idVid0;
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
  PokeL(LongInt(@Bmi) + 8, ClH);
  PokeW(LongInt(@Bmi) + 12, 1);
  PokeW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 255 Do
  Begin
    C := OutRgb[I];
    A := LongInt(@Bmi) + 16 + I * 4;
    PokeB(A, C And 255); PokeB(A + 1, (C Shr 8) And 255); PokeB(A + 2, (C Shr 16) And 255); PokeB(A + 3, 0);
  End;
End;

{ rangee de l'image de l'hote montree par la rangee D de la zone client
  reduite : en PAL sans entrelacement, la premiere rangee de la ligne de
  l'Amiga (aucune ligne n'est perdue) }
Function SrcRow(D : LongInt) : LongInt;
Var R : LongInt;
Begin
  If (BeamMode = 1) And ((BplCon0 And 4) = 0) Then R := ((D * 272 Div ClH) * 480) Div 272
  Else R := (D * PmH) Div ClH;
  If R > PmH - 1 Then R := PmH - 1;
  SrcRow := R;
End;

Function ClToHost(Y : LongInt) : LongInt;
Begin
  If ClH = PmH Then ClToHost := Y Else ClToHost := SrcRow(Y);
End;

Procedure Blit(Hps, R1, R2 : LongInt);
Var P : Array[0..7] Of LongInt; D, D1, D2 : LongInt;
Begin
  If OutBuf = Nil Then Exit;
  If ClH < PmH Then
  Begin
    If SmBuf = Nil Then SmBuf := BigMem(PmW * PmH + 64);
    If SmBuf = Nil Then Exit;
    D1 := (R1 * ClH) Div PmH - 2; D2 := ((R2 + 1) * ClH) Div PmH + 2;
    If D1 < 0 Then D1 := 0;
    If D2 > ClH - 1 Then D2 := ClH - 1;
    For D := D1 To D2 Do
      Move(OutBuf^[(PmH - 1 - SrcRow(D)) * PmW], SmBuf^[(ClH - 1 - D) * PmW], PmW);
    P[0] := 0; P[1] := ClH - 1 - D2; P[2] := PmW; P[3] := ClH - D1;
    P[4] := 0; P[5] := ClH - 1 - D2; P[6] := PmW; P[7] := ClH - D1;
    Dummy := GpiDrawBits(Hps, LongInt(SmBuf), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
    Exit;
  End;
  P[0] := 0; P[1] := PmH - 1 - R2; P[2] := PmW; P[3] := PmH - R1;
  P[4] := 0; P[5] := PmH - 1 - R2; P[6] := PmW; P[7] := PmH - R1;
  Dummy := GpiDrawBits(Hps, LongInt(OutBuf), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure SetTitle;
Var S : String;
Begin
  S := 'Amiga';
  If Paused Then S := S + ' (pause)'
  Else If SpeedSel <> 0 Then S := S + ' - ' + IStr(FpsVal) + ' im/s';
  If S <> TitleS Then
  Begin
    TitleS := S;
    Dummy := WinSetWindowText(Frame, PZ(S));
  End;
End;

Procedure Tick;
Var Hps, Now, Y1, Y2 : LongInt; Pt : Array[0..1] Of LongInt; Inside : Boolean;
Begin
  Active := WinQueryActiveWindow(HWND_DESKTOP) = Frame;
  MonSet(Active And Not MenuOn And (InDlg = 0) And Not EmuGone);
  If MonOn Then MonPoll;
  Pt[0] := 0; Pt[1] := 0;
  Dummy := WinQueryPointerPos(HWND_DESKTOP, LongInt(@Pt));
  Dummy := WinMapWindowPoints(HWND_DESKTOP, Client, LongInt(@Pt), 1);
  Inside := (Pt[0] >= 0) And (Pt[0] < PmW) And (Pt[1] >= 0) And (Pt[1] < ClH);
  If (Inside Or Captured) And (Active Or Captured) Then
  Begin
    HostCx := MaxL(0, MinL(PmW - 1, Pt[0]));
    HostCy := ClToHost(ClH - 1 - MaxL(0, MinL(ClH - 1, Pt[1])));
    If (HostCx <> LastCx) Or (HostCy <> LastCy) Then
    Begin
      LastCx := HostCx; LastCy := HostCy;
      InPush(1, HostCx, HostCy, 0);
    End;
  End;
  Inside := Inside And Active And Not MenuOn And (InDlg = 0);
  If Inside <> PtrHidden Then
  Begin
    PtrHidden := Inside;
    Dummy := WinShowPointer(HWND_DESKTOP, Ord(Not Inside));
  End;
  If DrawPend Then
  Begin
    Y1 := DrawY1; Y2 := DrawY2;
    DrawPend := False;
    If Y1 < 0 Then Y1 := 0;
    If Y2 > PmH - 1 Then Y2 := PmH - 1;
    Hps := WinGetPS(Client);
    If PalOut Then
    Begin
      PalOut := False;
      BmiSet;
      Y1 := 0; Y2 := PmH - 1;
    End;
    If Y2 >= Y1 Then Blit(Hps, Y1, Y2);
    Dummy := WinReleasePS(Hps);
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

Procedure BtnEvent(B, Down : LongInt);
Begin
  InPush(1, HostCx, HostCy, 0);
  LastCx := HostCx; LastCy := HostCy;
  InPush(2, B, Down, 0);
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
        HostCy := ClToHost(ClH - 1 - MaxL(0, MinL(ClH - 1, Sx16(Mp1 Shr 16))));
        If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then BtnEvent(0, 1) Else BtnEvent(1, 1);
        If Not Captured Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, H);
          Captured := True;
        End;
        ClientProc := 1;
      End;
    WM_BUTTON1UP, WM_BUTTON2UP :
      Begin
        HostCx := MaxL(0, MinL(PmW - 1, Sx16(Mp1 And $FFFF)));
        HostCy := ClToHost(ClH - 1 - MaxL(0, MinL(ClH - 1, Sx16(Mp1 Shr 16))));
        If Msg = WM_BUTTON1UP Then BtnEvent(0, 0) Else BtnEvent(1, 0);
        If Captured Then
        Begin
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          Captured := False;
        End;
        ClientProc := 1;
      End;
    WM_MOUSEMOVE : ClientProc := 1;
    WM_CHAR :
      Begin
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
  Dummy := WinRegisterClass(Hab, PZ('AMIGA'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, PZ('AMIGADLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_BORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), PZ('AMIGA'), PZ2('Amiga'), 0, 0, 0, LongInt(@Client));
  PmBuildMenu;
  DeskCx := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); DeskCy := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := PmW; Rc[3] := PmH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  { bureau trop bas (640 x 480) : la zone client est reduite pour que la
    barre de titre et le menu restent visibles }
  ClH := PmH;
  If (DeskCy > 0) And (H > DeskCy) Then
  Begin
    ClH := MaxL(300, PmH - (H - DeskCy));
    H := H - (PmH - ClH);
  End;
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
{ Plein ecran : AMIGA /FS dans sa propre session                         }
{ ==================================================================== }
{ VESA 640 x 480 en 256 couleurs a memoire lineaire (KrnVideo 2 et 3),
  sinon VGA 12h (16 couleurs en quatre plans : les 16 premieres couleurs
  de l'image, les autres a la plus proche). Clavier par KrnKbdRead (mode
  3), souris par KrnMouRead (ou la souris absolue de VirtualBox ou de
  VMware). Ctrl+Echap (noyau) revient au bureau d'OS2-Zero. }

Type
  TFsShad = Array[0..3, 0..9599] Of LongInt;

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsMask : LongInt;
  FsShadOk : Boolean;
  FsTab : Array[0..15] Of LongInt;
  FsMap : Array[0..255] Of Byte;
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
  For C := 0 To 15 Do
  Begin
    FsTab[C] := 0;
    If (C And 1) <> 0 Then FsTab[C] := FsTab[C] Or $00000001;
    If (C And 2) <> 0 Then FsTab[C] := FsTab[C] Or $00000100;
    If (C And 4) <> 0 Then FsTab[C] := FsTab[C] Or $00010000;
    If (C And 8) <> 0 Then FsTab[C] := FsTab[C] Or $01000000;
  End;
End;

Procedure FsPalette;
Const AttrMap : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var I, J, N, D, Bd, Best, X, Y : LongInt;
Begin
  If FsLfb <> 0 Then N := 256 Else N := 16;
  For I := 0 To N - 1 Do
  Begin
    If FsLfb <> 0 Then OutB($3C8, I) Else OutB($3C8, AttrMap[I]);
    OutB($3C9, ((OutRgb[I] Shr 16) And $FF) Shr 2);
    OutB($3C9, ((OutRgb[I] Shr 8) And $FF) Shr 2);
    OutB($3C9, (OutRgb[I] And $FF) Shr 2);
  End;
  If FsLfb <> 0 Then Exit;
  For I := 0 To 255 Do
  Begin
    If I < 16 Then Best := I
    Else
    Begin
      Best := 0; Bd := $7FFFFFFF;
      For J := 0 To 15 Do
      Begin
        X := OutRgb[I]; Y := OutRgb[J];
        D := Sqr(((X Shr 16) And 255) - ((Y Shr 16) And 255)) + Sqr(((X Shr 8) And 255) - ((Y Shr 8) And 255)) +
             Sqr((X And 255) - (Y And 255));
        If D < Bd Then Begin Bd := D; Best := J; End;
      End;
    End;
    FsMap[I] := Best;
  End;
  FsShadOk := False;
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
  FsPalette;
End;

Procedure FsFlush(R1, R2 : LongInt);
Var R, A, S, X, D, G, K, P, Acc, W : LongInt; Dif : Boolean;
Begin
  If FsLfb <> 0 Then
  Begin
    For R := R1 To R2 Do
    Begin
      A := FsLfb + R * FsPitch;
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
    S := (PmH - 1 - R) * PmW;
    For D := 0 To 19 Do
    Begin
      For P := 0 To 3 Do FsPl[P, D] := 0;
      For G := 0 To 3 Do
      Begin
        Acc := 0;
        X := S + D * 32 + G * 8;
        For K := 0 To 7 Do Acc := (Acc Shl 1) Or FsTab[FsMap[OutBuf^[X + K]]];
        For P := 0 To 3 Do
          FsPl[P, D] := FsPl[P, D] Or (((Acc Shr (P * 8)) And $FF) Shl (G * 8));
      End;
    End;
    A := $A0000 + R * 80;
    W := R * 20;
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
  HostCy := MaxL(0, MinL(PmH - 1, (Ay * 480) Div 65536));
End;

Procedure FsButtons(B : LongInt);
Begin
  If (B And 1) <> (HostBtn And 1) Then InPush(2, 0, B And 1, 0);
  If (B And 2) <> (HostBtn And 2) Then InPush(2, 1, (B Shr 1) And 1, 0);
  HostBtn := B And 3;
End;

Procedure FsRun;
Var Mine : Boolean; Ep, E, K, B, Ax, Ay, OldMode, Y1, Y2 : LongInt;
    Kb : Array[0..3] Of LongInt; Mo : Array[0..3] Of LongInt;
Begin
  Dummy := KSes(8, 1, 0);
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
        DrawY1 := 0; DrawY2 := PmH - 1; DrawPend := True;
        While KMouRead(LongInt(@Mo)) = 1 Do ;
        InPush(1, HostCx, HostCy, 0);
        If FsLfb <> 0 Then ComOut('AMIGA /FS : VESA 640 x 480 x 8 (mode ' + IStr(FsVbe) + ')')
        Else ComOut('AMIGA /FS : VGA 640 x 480 x 16 (plans)');
      End;
      While KKbdRead(LongInt(@Kb), 0) = 1 Do HostKey(Kb[0], Kb[1]);
      K := 0;
      While (K < 64) And (KMouRead(LongInt(@Mo)) = 1) Do
      Begin
        B := Mo[2];
        If (B And $10000) <> 0 Then FsAbsPos(Mo[0], Mo[1])
        Else If FsAbs(Ax, Ay, B) Then FsAbsPos(Ax, Ay)
        Else
        Begin
          HostCx := MaxL(0, MinL(PmW - 1, HostCx + Mo[0]));
          HostCy := MaxL(0, MinL(PmH - 1, HostCy + Mo[1]));
        End;
        InPush(1, HostCx, HostCy, 0);
        FsButtons(B);
        Inc(K);
      End;
      If K = 0 Then
      Begin
        B := HostBtn;
        If FsAbs(Ax, Ay, B) Then
        Begin
          FsAbsPos(Ax, Ay);
          If (HostCx <> LastCx) Or (HostCy <> LastCy) Then InPush(1, HostCx, HostCy, 0);
          LastCx := HostCx; LastCy := HostCy;
          FsButtons(B);
        End;
      End;
      If DrawPend Then
      Begin
        Y1 := DrawY1; Y2 := DrawY2;
        DrawPend := False;
        If PalOut Then
        Begin
          PalOut := False;
          FsPalette;
          Y1 := 0; Y2 := PmH - 1;
        End;
        If Y1 < 0 Then Y1 := 0;
        If Y2 > PmH - 1 Then Y2 := PmH - 1;
        If Y2 >= Y1 Then FsFlush(Y1, Y2);
      End;
      Dummy := DosSleep(10);
    End
    Else
    Begin
      If Mine Then
      Begin
        KeysUp;
        FsButtons(0);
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

{ AMIGA prog.HNK : chemin relatif a C:\AMIGA du programme a lancer. Un
  programme range hors de C:\AMIGA (le disque Workbench de l'Amiga, seul
  repertoire d'OS2-Zero qu'il voit) y est d'abord copie, avec ses fichiers
  de meme nom (.info, .s...). '' si la copie echoue. }
Function StartHnkPath(Host : String) : String;
Var U, Dir, Base, Nm, Dst : String; I, Hs, Hd, N, K, At : LongInt; F : THFind; Ok : Boolean;
  Buf : Array[0..4095] Of Byte;
Begin
  StartHnkPath := '';
  U := UpStr(Host);
  For I := 1 To Length(U) Do If U[I] = '/' Then U[I] := '\';
  If Copy(U, 1, 9) = 'C:\AMIGA\' Then
  Begin
    StartHnkPath := Copy(U, 10, 255);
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
      Hs := HOpen(Dir + F.Name, 0);
      If Hs >= 0 Then
      Begin
        Dst := 'C:\AMIGA\' + UpStr(F.Name);
        { une copie precedente venue du CD peut etre en lecture seule }
        At := HGetAttr(Dst);
        If (At >= 0) And ((At And 1) <> 0) And ((At And $10) = 0) Then HSetAttr(Dst, At And Not 1);
        Hd := HCreate(Dst);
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
  If Ok Then StartHnkPath := Nm;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

{ AMIGA /? : syntaxe de la commande (sur la console, avant PM) }
Procedure ShowCmdHelp;
Begin
  WriteLn('AMIGA - Emulateur Amiga (68000/68020, Workbench, AmigaShell)');
  WriteLn;
  WriteLn('Syntaxe : AMIGA [/FS [/VGA]] [disque.ADF | programme.HNK]');
  WriteLn('          AMIGA /ASM source destination');
  WriteLn('          AMIGA /TEST [commande]');
  WriteLn;
  WriteLn('  (rien)         Amiga dans une fen'#136'tre de Presentation Manager.');
  WriteLn('  /FS            Plein '#130'cran, dans sa propre session (VESA 640 x 480 en');
  WriteLn('                 256 couleurs) ; Ctrl+Echap revient au bureau d''OS2-Zero.');
  WriteLn('  /VGA           Avec /FS : VGA 16 couleurs au lieu de VESA.');
  WriteLn('  disque.ADF     D'#130'marre avec l''image de disquette dans DF0:.');
  WriteLn('  programme.HNK  Ouvre le Workbench puis lance le programme (fichier HUNK) ;');
  WriteLn('                 un programme d''ailleurs est d''abord copi'#130' dans C:\AMIGA.');
  WriteLn('  /ASM           Assemble un source 68000 en programme HUNK.');
  WriteLn('  /TEST          Essai : la commande de l''AmigaShell est ex'#130'cut'#130'e apr'#138's le');
  WriteLn('                 d'#130'marrage, r'#130'sultat sur COM1.');
  WriteLn('  /?             Affiche cette aide (aussi /H et -h).');
  WriteLn;
  WriteLn('Le disque Workbench (DH0:) est le r'#130'pertoire C:\AMIGA d''OS2-Zero.');
  WriteLn('Quitter : Workbench -> Quitter..., la commande Quit ou Alt+F4.');
End;

Var
  ArgI : LongInt;
  Arg, UArg, ASrc, ADst : String;
  OptTest, OptAsm : Boolean;

Begin
  ClH := PmH; SmBuf := Nil;
  FsMode := False; FsNoVbe := False; OptTest := False; OptAsm := False; StartArg := ''; TestCmd := '';
  ArgI := 1;
  While ArgI <= ParamCount Do
  Begin
    Arg := ParamStr(ArgI);
    UArg := UpStr(Arg);
    If (UArg = '/?') Or (UArg = '-?') Or (UArg = '/H') Or (UArg = '-H') Or (UArg = '/HELP') Or (UArg = '--HELP') Then
    Begin
      ShowCmdHelp;
      Halt(0);
    End
    Else If (UArg = '/FS') Or (UArg = '-FS') Then FsMode := True
    Else If (UArg = '/VGA') Or (UArg = '-VGA') Then FsNoVbe := True
    Else If (UArg = '/TEST') Or (UArg = '-TEST') Then OptTest := True
    Else If (UArg = '/ASM') Or (UArg = '-ASM') Then
    Begin
      OptAsm := True;
      ASrc := ParamStr(ArgI + 1); ADst := ParamStr(ArgI + 2);
      ArgI := ArgI + 2;
    End
    Else If OptTest Then
    Begin
      If TestCmd <> '' Then TestCmd := TestCmd + ' ';
      TestCmd := TestCmd + Arg;
    End
    Else StartArg := Arg;
    Inc(ArgI);
  End;
  HostRoot := 'C:\AMIGA'; HSep := '\';
  Dummy := DosCreateDir(Z('C:\AMIGA'), 0);
  If OptAsm Then
  Begin
    AsmHost(ASrc, ADst);
    Halt(0);
  End;
  LoadSettings;
  ResReq := -1; ReqOp := 0;
  If (StartArg <> '') And (Pos('.ADF', UpStr(StartArg)) > 0) Then DiskPath := StartArg;
  { programme de l'Amiga (executable hunk) : lance apres le demarrage }
  StartHnk := '';
  If (StartArg <> '') And (UpStr(Copy(StartArg, Length(StartArg) - 3, 4)) = '.HNK') Then
  Begin
    StartHnk := StartHnkPath(StartArg);
    If StartHnk = '' Then ComOut('AMIGA : impossible de copier ' + StartArg + ' dans C:\AMIGA');
  End;
  If OptTest Then
  Begin
    TestMode := True;
    SpeedSel := 2;
    ComOut('AMIGA /TEST : demarrage');
    EmuStart;
    While Not EmuGone Do Dummy := DosSleep(50);
    Halt(0);
  End;
  MdmLoad;
  PadLoad;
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
{ ==================================================================== }
{ Banc d'essai (Free Pascal, Linux) : script d'entrees, images PPM      }
{ ==================================================================== }

Var
  Scr : Array[0..999] Of String;
  ScrN0, ScrI, ScrWait, FrameNo : LongInt;
  BenchQuit : Boolean;
  SpeedSel, ResReq : LongInt;

Procedure JoyBench(J : LongInt);
Var V : LongInt; R, L, U, D : Boolean;
Begin
  JoyPort2 := J;
  R := (J And 8) <> 0; L := (J And 4) <> 0; U := (J And 1) <> 0; D := (J And 2) <> 0;
  V := 0;
  If R Then V := V Or 2;
  If L Then V := V Or $200;
  If U Xor L Then V := V Or $100;
  If D Xor R Then V := V Or 1;
  Joy1Dat := V;
End;

Procedure DumpPpm(N : String);
Var F : File; X, Y, C : LongInt; B : Array[0..1919] Of Byte; Hd : String;
Begin
  Assign(F, N); Rewrite(F, 1);
  Hd := 'P6 640 480 255'#10;
  BlockWrite(F, Hd[1], Length(Hd));
  For Y := 0 To 479 Do
  Begin
    For X := 0 To 639 Do
    Begin
      C := OutRgb[OutBuf^[(479 - Y) * 640 + X]];
      B[X * 3] := (C Shr 16) And 255; B[X * 3 + 1] := (C Shr 8) And 255; B[X * 3 + 2] := C And 255;
    End;
    BlockWrite(F, B, 1920);
  End;
  Close(F);
End;

Const
  RawOf : String[64] = '`1234567890-=\ 0qwertyuiop[] 123asdfghjkl;''  456 zxcvbnm,./ .789';

Function CharRaw(C : Char) : LongInt;
Var I : LongInt;
Begin
  CharRaw := $40;
  C := LowerCase(C);
  If C = ':' Then C := ';';
  If C = '"' Then C := '''';
  If C = '>' Then C := '.';
  If C = '<' Then C := ',';
  If C = '?' Then C := '/';
  If C = '_' Then C := '-';
  If C = '*' Then C := '8';
  If C = '(' Then C := '9';
  If C = ')' Then C := '0';
  If C = '#' Then C := '3';
  If C = '$' Then C := '4';
  For I := 1 To Length(RawOf) Do
    If (RawOf[I] = C) And (C <> ' ') Then
    Begin
      CharRaw := I - 1;
      Exit;
    End;
End;

Procedure FrontFrame;
Var L, Cmd : String; A, B, P : LongInt;
Begin
  Inc(FrameNo);
  If ResReq >= 0 Then Begin WbChangeMode(ResReq); ResReq := -1; End;
  If ScrWait > 0 Then Begin Dec(ScrWait); Exit; End;
  While (ScrI < ScrN0) And (ScrWait = 0) Do
  Begin
    L := Scr[ScrI]; Inc(ScrI);
    P := Pos(' ', L);
    If P > 0 Then Begin Cmd := Copy(L, 1, P - 1); L := Copy(L, P + 1, 255); End Else Begin Cmd := L; L := ''; End;
    If Cmd = 'w' Then ScrWait := SVal(L, 1)
    Else If Cmd = 'm' Then
    Begin
      P := Pos(' ', L); A := SVal(Copy(L, 1, P - 1), 0); B := SVal(Copy(L, P + 1, 20), 0);
      InPush(1, A, B, 0);
    End
    Else If Cmd = 'd' Then InPush(2, 0, 1, 0)
    Else If Cmd = 'u' Then InPush(2, 0, 0, 0)
    Else If Cmd = 'rd' Then InPush(2, 1, 1, 0)
    Else If Cmd = 'ru' Then InPush(2, 1, 0, 0)
    Else If Cmd = 'k' Then
    Begin
      A := SVal('$' + L, 0);
      InPush(3, A, 0, 0); InPush(3, A, 1, 0);
    End
    Else If Cmd = 'kd' Then InPush(3, SVal('$' + L, 0), 0, 0)
    Else If Cmd = 'ku' Then InPush(3, SVal('$' + L, 0), 1, 0)
    Else If Cmd = 't' Then
    Begin
      For P := 1 To Length(L) Do
      Begin
        InPush(3, CharRaw(L[P]), 0, Ord(L[P]));
        InPush(3, CharRaw(L[P]), 1, 0);
      End;
    End
    Else If Cmd = 'r' Then Begin InPush(3, $44, 0, 13); InPush(3, $44, 1, 0); End
    Else If Cmd = 's' Then DumpPpm(L)
    Else If Cmd = 'j' Then JoyBench(SVal(L, 0))
    Else If Cmd = 'res' Then ResReq := SVal(L, 0)
    Else If Cmd = 'o' Then ToolRun(SVal(L, 0), '', '')
    Else If Cmd = 'df' Then Begin If DfInsert(L) Then Begin DosListBuild; WbDiskChanged; End; End
    Else If Cmd = 'x' Then
    Begin
      ComOut('WbScr=' + IStr(WbScr) + ' ScN=' + IStr(ScN) + ' CpuStop=' + IStr(Ord(CpuStop)) + ' CurT=' + IStr(CurT) + ' Halt=' + IStr(Ord(CpuHalt)) + ' ' + CpuMsg + ' IC=' + IStr(InstrCount) + ' F=' + IStr(Fault) + ' Lvl=' + IStr(RunLevel) + ' Irq=' + IStr(IrqLvl) + '/' + IStr(SrIpl) + ' SR=' + HexL(GetSR) + ' IR=' + HexL(IntReq) + '/' + HexL(IntEna) + ' PC=' + HexL(PC) + ' op=' + HexL(MRW(PC)) + ' A6=' + HexL(R[14]) + ' D0=' + HexL(R[0]) + ' A7=' + HexL(R[15]));
      ComOut(' bplcon0=' + HexL(BplCon0) + ' dma=' + HexL(DmaCon) + ' diw=' + HexL(DiwStrt) + '/' + HexL(DiwStop) + ' cop1=' + HexL(Cop1Lc) + ' bpl0=' + HexL(BplPt[0]) + ' fc=' + IStr(FrameCount) + ' lpf=' + IStr(LinesPerFrame) + ' col0=' + HexL(ColorReg[0]) + ' beam=' + IStr(BeamMode));
      L := ' cop:'; For P := 0 To 23 Do L := L + ' ' + HexN(SRW(Cop1Lc + P * 2), 4); ComOut(L); A := (SRW(Cop1Lc+6) Shl 16) Or SRW(Cop1Lc+10); For B := 0 To 5 Do Begin L := ' cop2:'; For P := 0 To 31 Do L := L + ' ' + HexN(SRW(A + B * 64 + P * 2), 4); ComOut(L); End;
      If WbScr > 0 Then ComOut(' scrH=' + IStr(Sc[WbScr].H) + ' rootH=' + IStr(Wn[Dr[0].Wi].H) + ' bmrows=' + IStr(SRW(Sc[WbScr].Bm + 2)) + ' r100=' + HexL(SRL(SRL(Sc[WbScr].Bm + 8) + 100 * 80)) + ' r230=' + HexL(SRL(SRL(Sc[WbScr].Bm + 8) + 230 * 80)) + ' r250=' + HexL(SRL(SRL(Sc[WbScr].Bm + 8) + 250 * 80)));
      For P := 1 To 40 Do If Ap[P].Used Then ComOut(' app ' + IStr(P) + ' kind ' + IStr(Ap[P].Kind) + ' st ' + IStr(Ap[P].St) + ' sk ' + IStr(SkN[P]));
      For P := 0 To MaxTask - 1 Do If Tk[P].State <> 0 Then ComOut(' task ' + IStr(P) + ' st ' + IStr(Tk[P].State) + ' ' + Tk[P].Name);
    End
    Else If Cmd = 'q' Then BenchQuit := True;
  End;
End;

Var Tf : Text;
Begin
  TestMode := False;
  HostRoot := 'amroot'; HSep := '/';
  ChipKb := 1024; FastKb := 2048; CpuWant := 0; PalWant := True;
  ResReq := -1;
  If (ParamStr(1) = '/ASM') Then Begin AsmHost(ParamStr(2), ParamStr(3)); Halt(0); End;
  If ParamStr(1) <> '' Then
  Begin
    Assign(Tf, ParamStr(1)); Reset(Tf);
    While Not Eof(Tf) And (ScrN0 < 1000) Do Begin ReadLn(Tf, Scr[ScrN0]); Inc(ScrN0); End;
    Close(Tf);
  End;
  LogOn := ParamStr(2) = 'LOG';
  MachineBoot;
  While Not BenchQuit And (FrameNo < 200000) Do
  Begin
    RunLine;
    If ResetWanted Then MachineBoot;
    If UserQuit Then Begin ComOut('banc : Quitter demande'); BenchQuit := True; End;
  End;
  ComOut('fin du banc, trames ' + IStr(FrameNo));
End.
{$ENDIF}

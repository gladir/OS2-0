{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WINOS2 - WIN-OS/2 d'OS2-Zero : environnement Windows 3.1
                qui execute les programmes Windows 16 bits (format NE)
                dans des sessions isolees, en fenetre ou en plein ecran.
}

Program WINOS2;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\WINOS2.PAS   (produit WINOS2.EXE)

  WIN-OS/2 est, comme dans OS/2 Warp 3, un Windows 3.1 qui fonctionne
  sous OS/2 : les programmes ecrits pour Windows 3.0 et 3.1 (executables
  NE, systeme cible 2 ; DLL NE) s'executent en mode protege 16 bits, a
  l'anneau 3, avec l'apparence de Windows 3.1 a l'interieur de la
  session. Tout est ecrit ici en Pascal, sans aucun fichier ni ressource
  de Microsoft : les modules KERNEL, USER, GDI, KEYBOARD, SOUND, SYSTEM,
  WIN87EM, COMMDLG, SHELL, TOOLHELP, VER, LZEXPAND et MMSYSTEM sont des
  fonctions Pascal 32 bits de ce programme.

  Sessions isolees : une session WIN-OS/2 est un processus WINOS2.EXE.
  Ses programmes Windows partagent sa memoire (comme sous Windows 3.1),
  mais une autre session est un autre processus, avec sa fenetre de
  memoire et ses selecteurs : un programme Windows qui plante ne fait
  tomber que sa propre tache (boite "Erreur d'application"), au pire sa
  session, jamais le bureau ni les autres sessions.

    WINOS2.EXE                       session en fenetre (fenetre de PM ;
                                     le bureau Windows est une image en
                                     memoire recopiee par GpiDrawBits)
    WINOS2.EXE /FS                   session plein ecran (sa propre
                                     session du noyau, VGA 640 x 480 x 16 ;
                                     Ctrl+Echap ou Alt+Echap revient au
                                     bureau)
    WINOS2.EXE C:\APP\PROG.EXE args  lancer un programme Windows : dans
                                     la session WIN-OS/2 commune si elle
                                     existe (session en fenetre deja
                                     ouverte), sinon dans une nouvelle
    WINOS2.EXE /SEP PROG.EXE         toujours dans une nouvelle session
                                     (session distincte)
    WINOS2.EXE /TEST PROG.EXE        essai : journal sur le port COM1
    WINOS2.EXE /FS /VGA              plein ecran en VGA 16 couleurs (plans)
                                     meme si un mode VESA 640 x 480 x 8 a
                                     memoire lineaire existe

  Le noyau (partie 13g, KrnTaskCtl 220 a 227) ne donne que le mecanisme :
  selecteurs de la LDT dans la fenetre du processus, porte d'appel des
  API, appel de code 16 bits a l'anneau 3 avec rappels imbriques, fautes
  de l'anneau 3 renvoyees ici. Un programme Windows lance depuis CMD.EXE,
  l'Explorateur ou le bureau (un .EXE au format NE de Windows) est
  confie par le noyau a WINOS2.EXE.

  Organisation de ce fichier :

    Partie 1 - Constantes, appels du systeme, utilitaires
    Partie 2 - Memoire 16 bits : arene, selecteurs, tas global et local
    Partie 3 - Modules NE (EXE et DLL Windows) : segments, corrections,
               importations, points d'entree, ressources
    Partie 4 - Taches Windows : fils, verrou, appels 16 bits, rappels,
               INT 21h (DOS3Call), INT 2Fh, INT 31h (DPMI), fautes
    Partie 5 - Graphisme : ecran 640 x 480 en 16 couleurs, carte des
               fenetres (decoupage), police, pointeur
    Partie 6 - USER : fenetres, classes, messages, entrees, minuteries,
               menus, barres de defilement, controles, boites de
               dialogue, MessageBox ; apparence de Windows 3.1
    Partie 7 - GDI : contextes, stylos, pinceaux, polices, bitmaps,
               regions, dessin, DIB
    Partie 8 - Table des fonctions Win16 (modules et ordinaux) et appel
    Partie 9 - Affichage : fenetre de PM ou plein ecran ; programme
               principal
    Partie 10 - Gestionnaire de programmes (groupes Principal,
               Accessoires, Jeux, Applications ; PROGMAN.INI), Liste
               des taches, Executer, Bloc-notes, Horloge, Calculatrice,
               Taquin, Gestionnaire de fichiers : fenetres natives (en
               Pascal, sans code 16 bits) de la tache 0 ; initialisation

  Le Gestionnaire de programmes s'ouvre au demarrage de la session
  (reduit en icone si la session a ete ouverte pour un programme). Un
  double clic sur le fond du bureau Windows ouvre la Liste des taches
  (Basculer vers, Fin de tache, Cascade, Mosaique). WINOS2 NOTEPAD,
  CLOCK, CALC, TAQUIN, WINFILE, PROGMAN, TASKMAN et README ouvrent ces
  accessoires (sauf si un vrai programme Windows de ce nom existe).
  Les programmes Windows trouves dans C:\WINOS2 et C:\ (format NE)
  vont dans le groupe Applications ; les elements ajoutes par Fichier ->
  Nouveau sont gardes dans C:\WINOS2\PROGMAN.INI.

  Clavier : dans une session en fenetre, Alt+F4 va au programme Windows
  actif (PM le change en SC_CLOSE pour le cadre : il est rendu a la
  session) ; le menu systeme de la fenetre de PM ferme la session.

  Modele d'execution : chaque tache Windows est un fil du processus
  (sa pile de l'anneau 0 garde les appels imbriques : API -> rappel ->
  API...) ; un verrou unique fait qu'une seule tache execute du code
  Windows a la fois, comme le multitache cooperatif de Windows 3.1 : une
  tache cede la main dans GetMessage, PeekMessage, Yield et WaitMessage.
  Un SendMessage vers une fenetre d'une autre tache est confie au fil de
  cette tache (qui l'execute dans son GetMessage). Les procedures de
  fenetre des controles (BUTTON, EDIT, LISTBOX...) sont ecrites en
  Pascal et appelees directement ; leur adresse 16:16 est une souche
  qui revient ici, ce qui permet la sous-classe.

  Code repris : la structure du sous-systeme Win16 (souches, chargeur NE,
  tas local, appels de DOS) suit la partie 14 de VMM32.PAS du depot
  Pasdows95 du meme auteur, adaptee a OS2-Zero (noyau, fils, une session
  par processus) et a l'apparence de Windows 3.1. }

Type
  PB = ^Byte;
  PW = ^Word;
  PL = ^LongInt;

Const
  { appels du noyau (KrnTaskCtl) }
  KT_THREAD = 1;
  KT_W16INIT = 220; KT_SELALLOC = 221; KT_SELFREE = 222; KT_SELSET = 223;
  KT_CALL16 = 224; KT_MARK = 225; KT_UNWIND = 226; KT_COMMON = 227;
  KT_PREOK = 37;

  ScrMaxW = 640; ScrMaxH = 480;

Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KVideo(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';
Function KMouRead(P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMouRead';
Function KMouInfo(P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMouInfo';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KThreadId : LongInt; External 'DOSCALLS' Name 'GetCurrentThreadId';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'DosSleep';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS' Name 'DosBeep';
Function DosOpen(PName, PHf, PAction, CbFile, Attr, Flags, Mode, PEaop2 : LongInt) : LongInt; External 'DOSCALLS' Name 'DosOpen';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS' Name 'DosClose';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS' Name 'DosRead';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS' Name 'DosWrite';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS' Name 'DosSetFilePtr';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosSetFileSize';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'DosDelete';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS' Name 'DosMove';
Function DosCreateDir(PName, PEaop2 : LongInt) : LongInt; External 'DOSCALLS' Name 'DosCreateDir';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS' Name 'DosDeleteDir';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS' Name 'DosFindFirst';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS' Name 'DosFindNext';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS' Name 'DosFindClose';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryPathInfo';
Function DosQueryFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryFileInfo';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosSetFileInfo';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'DosSetPathInfo';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryFSInfo';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS' Name 'DosGetDateTime';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS' Name 'DosExecPgm';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS' Name 'DosCreateThread';
Function DosScanEnv(PName, PPVal : LongInt) : LongInt; External 'DOSCALLS' Name 'DosScanEnv';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryCurrentDisk';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS' Name 'DosLoadModule';
Function DosQueryProcAddr(HMod, Ordinal, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS' Name 'DosQueryProcAddr';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy : LongInt;
  TestMode : Boolean;
  NameZ, NameZ2 : Array[0..511] Of Byte;

{ ==================================================================== }
{ Partie 1 - Utilitaires                                               }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Begin
  RdB := PB(A)^;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := PW(A)^;
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := PL(A)^;
End;

Procedure WrB(A, V : LongInt);
Begin
  PB(A)^ := V And $FF;
End;

Procedure WrW(A, V : LongInt);
Begin
  PW(A)^ := V And $FFFF;
End;

Procedure WrL(A, V : LongInt);
Begin
  PL(A)^ := V;
End;

Procedure MemFill(A, N, V : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,A
    mov ecx,N
    mov eax,V
    cld
    rep stosb
    pop edi
  end;
End;

Procedure MemCopy(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  If (Dst > Src) And (Dst < Src + N) Then
  Begin
    asm
      push esi
      push edi
      mov esi,Src
      mov edi,Dst
      mov ecx,N
      add esi,ecx
      add edi,ecx
      dec esi
      dec edi
      std
      rep movsb
      cld
      pop edi
      pop esi
    end;
  End
  Else
  Begin
    asm
      push esi
      push edi
      mov esi,Src
      mov edi,Dst
      mov ecx,N
      cld
      rep movsb
      pop edi
      pop esi
    end;
  End;
End;

{ entier 16 bits signe }
Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then S16 := V - $10000 Else S16 := V;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function MkLong(Lo, Hi : LongInt) : LongInt;
Begin
  MkLong := (Lo And $FFFF) Or ((Hi And $FFFF) Shl 16);
End;

Function Min(A, B : LongInt) : LongInt;
Begin
  If A < B Then Min := A Else Min := B;
End;

Function Max(A, B : LongInt) : LongInt;
Begin
  If A > B Then Max := A Else Max := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function HexN(V, N : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String;
Begin
  S := '';
  While N > 0 Do
  Begin
    S := H[(V And 15) + 1] + S;
    V := V Shr 4;
    Dec(N);
  End;
  HexN := S;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32)
    Else If S[I] = #130 Then S[I] := 'E'
    Else If S[I] = #138 Then S[I] := 'E'
    Else If S[I] = #133 Then S[I] := 'A'
    Else If S[I] = #135 Then S[I] := 'C';
  UpStr := S;
End;

Function UpCh(C : LongInt) : LongInt;
Begin
  If (C >= 97) And (C <= 122) Then UpCh := C - 32 Else UpCh := C;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do S := Copy(S, 2, 255);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do S := Copy(S, 1, Length(S) - 1);
  Trim := S;
End;

Function ValInt(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  S := Trim(S);
  Val(S, V, E);
  If E <> 0 Then ValInt := Def Else ValInt := V;
End;

{ chaine ASCIIZ (adresse lineaire) -> chaine Pascal }
Function GetZ(A : LongInt) : String;
Var S : String; N : LongInt;
Begin
  S := '';
  N := 0;
  If A <> 0 Then
    While (N < 255) And (PB(A + N)^ <> 0) Do
    Begin
      S := S + Chr(PB(A + N)^);
      Inc(N);
    End;
  GetZ := S;
End;

Function StrLenZ(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If A <> 0 Then
    While (N < 65535) And (PB(A + N)^ <> 0) Do Inc(N);
  StrLenZ := N;
End;

{ chaine Pascal -> ASCIIZ en A (au plus Max octets, NUL compris) }
Procedure PutZ(A : LongInt; S : String; MaxLen : LongInt);
Var I, N : LongInt;
Begin
  If (A = 0) Or (MaxLen <= 0) Then Exit;
  N := Length(S);
  If N > MaxLen - 1 Then N := MaxLen - 1;
  For I := 1 To N Do PB(A + I - 1)^ := Ord(S[I]);
  PB(A + N)^ := 0;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S, 512);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S, 512);
  Z2 := LongInt(@NameZ2);
End;

{ journal : port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  S := 'WINOS2: ' + S + Chr(13) + Chr(10);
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

{ echange atomique (verrous) }
Function XchgL(A, V : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    mov edx,A
    mov eax,V
    xchg eax,[edx]
    mov R,eax
  end;
  XchgL := R;
End;

Function BaseName(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> ':') And (S[I] <> '/') Do Dec(I);
  BaseName := Copy(S, I + 1, 255);
End;

Function DirName(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> ':') Do Dec(I);
  DirName := Copy(S, 1, I);
End;

Function NoExt(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '.') And (S[I] <> '\') Do Dec(I);
  If (I > 0) And (S[I] = '.') Then NoExt := Copy(S, 1, I - 1) Else NoExt := S;
End;

Function FileExistsZ(S : String) : Boolean;
Var Info : Array[0..15] Of LongInt;
Begin
  FileExistsZ := (DosQueryPathInfo(Z(S), 1, LongInt(@Info), 24) = 0) And ((Info[5] And $10) = 0);
End;

{ lire un fichier entier dans un bloc du tas du programme ; 0 si erreur }
Function ReadFileAll(Path : String; Var Size : LongInt) : LongInt;
Var H, Act, Buf, Got, Info : Array[0..15] Of LongInt; P : Pointer; Rc : LongInt;
Begin
  ReadFileAll := 0;
  Size := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0);
  If Rc <> 0 Then Exit;
  If DosQueryFileInfo(H[0], 1, LongInt(@Info), 24) <> 0 Then
  Begin
    Dummy := DosClose(H[0]);
    Exit;
  End;
  Size := Info[3];
  If (Size <= 0) Or (Size > 16 * 1024 * 1024) Then
  Begin
    Dummy := DosClose(H[0]);
    Exit;
  End;
  GetMem(P, Size + 16);
  If P = Nil Then
  Begin
    Dummy := DosClose(H[0]);
    Exit;
  End;
  Got[0] := 0;
  Rc := DosRead(H[0], LongInt(P), Size, LongInt(@Got));
  Dummy := DosClose(H[0]);
  If (Rc <> 0) Or (Got[0] <> Size) Then
  Begin
    FreeMem(P, Size + 16);
    Exit;
  End;
  MemFill(LongInt(P) + Size, 16, 0);
  ReadFileAll := LongInt(P);
End;
Const
  W16SigN = 1706;
  W16SigCode : Array[0..W16SigN - 1] Of LongInt = (
    $3000104, $3000208, $3000300, $300040E, $3000508, $3000608, $3000702, $3000962, $3000A62,
    $3000B62, $3000C62, $3000D62, $3000E62, $3006402, $3008002, $3008102, $3008202, $3008304,
    $3008400, $300850A, $300860A, $300870A, $7000104, $7000204, $7000504, $700060A, $700070A,
    $700080A, $7000B04, $7000C04, $7000D0A, $7000E0A, $7000F04, $700100A, $700120E, $700130E,
    $7001404, $700150A, $700160A, $7001A00, $7001B0A, $6000100, $6000306, $6000406, $6000506,
    $2000106, $2000204, $2000304, $2000404, $2000504, $2000604, $2000704, $2000804, $2000906,
    $2000A06, $2000B06, $2000C06, $2000D06, $2000E06, $2000F06, $200100A, $2001106, $200120A,
    $2001306, $2001406, $200150A, $200160A, $2001712, $200180A, $200190A, $2001A12, $2001B0A,
    $2001C0E, $2001D0E, $2001E02, $2001F0A, $2002006, $200210C, $2002214, $2002318, $2002408,
    $2002508, $200260E, $2002704, $2002806, $200290A, $2002A04, $2002B04, $2002C04, $2002D04,
    $2002E62, $2002F08, $200300C, $2003104, $2003204, $2003306, $2003402, $2003510, $2003608,
    $2003704, $200381E, $2003904, $2003A06, $2003C02, $2003D08, $2003E04, $2003F08, $2004008,
    $2004104, $2004204, $2004308, $2004402, $2004502, $200460E, $200470C, $2004804, $200490A,
    $2004A0A, $2004B02, $2004C02, $2004D06, $2004E02, $2004F02, $2005004, $2005102, $2005208,
    $2005306, $2005402, $2005502, $2005602, $2005702, $2005802, $2005902, $2005A02, $2005B08,
    $2005C08, $2005D06, $2005E02, $2005F02, $2006002, $2006102, $200620A, $2006308, $2006410,
    $2006506, $2006606, $2006706, $2006806, $2006904, $2006A0A, $2007506, $2007662, $2007704,
    $2007862, $2007902, $2007A0E, $2007B04, $2007C04, $2007D04, $2007E02, $2007F02, $2008006,
    $2008102, $2008202, $2008302, $200840A, $200850A, $2008606, $2008804, $2008962, $2008A62,
    $2008B62, $2008C62, $2008D62, $2008E62, $2008F62, $2009062, $2009162, $2009262, $2009362,
    $2009406, $2009502, $2009602, $2009706, $2009862, $2009910, $2009A06, $2009B04, $2009C06,
    $2009D62, $2009E62, $2009F02, $200A002, $200A106, $200A202, $200A306, $200A462, $200A962,
    $200AA62, $200AB62, $200AC0A, $200AD02, $200AE62, $200AF0C, $200B00C, $200B162, $200B262,
    $200B302, $200B404, $200B506, $200B662, $200B762, $200B862, $200B962, $200BA62, $200BC62,
    $200BE0A, $200BF06, $200C004, $200C108, $200C208, $200C362, $200C402, $200C962, $200CA62,
    $200CE62, $200CF62, $200D062, $200D162, $200D262, $200D362, $200D462, $200D562, $200D662,
    $200D762, $200D862, $200D962, $200DA62, $200DB62, $200DC62, $200E602, $200E702, $200E802,
    $200E906, $200EA04, $200EB02, $200F00A, $200F108, $200F208, $200F302, $200F404, $200F506,
    $200F602, $200F702, $200F862, $200FA0A, $200FD62, $200FE62, $2010B62, $2010C62, $2010D62,
    $2010E62, $2010F62, $2011062, $2011262, $2011862, $2011914, $2011A18, $2012B62, $2012C0C,
    $2012D04, $2012E0C, $2012F0C, $2013006, $2013116, $201320A, $201330A, $2013408, $2013516,
    $201360E, $2013712, $2013862, $2013906, $2013A62, $2013B10, $2013C62, $2013D62, $2014A0E,
    $2014C08, $2015902, $2015A04, $2015B62, $2015C12, $2015D06, $2015E0A, $2015F16, $2016062,
    $2016162, $2016262, $2016362, $2016804, $2016906, $2016A02, $2016B0A, $2016C0A, $2016D02,
    $2016E02, $2016F0A, $2017004, $2017206, $201740C, $2017504, $2017602, $201770A, $2017806,
    $2017906, $2017A02, $2017B02, $2017C02, $2017D06, $2017E02, $201900E, $2019162, $2019262,
    $2019304, $2019462, $2019502, $2019662, $201970C, $2019862, $2019906, $2019A02, $2019B02,
    $2019C02, $201B720, $201B812, $201B912, $201BA14, $201BB1C, $201BC0C, $201BD04, $201C162,
    $201C20C, $201C30C, $201C408, $201CC62, $201CD04, $201CE02, $201CF04, $201D062, $201D106,
    $201D206, $201D362, $201D406, $201D506, $201D606, $201D70C, $201D806, $201D906, $201DA06,
    $201DB06, $201DC0A, $201DD0A, $201DE0A, $201DF0A, $201E00A, $201E10A, $201E20A, $201E30A,
    $201E40E, $201E50E, $201E606, $201E914, $201EA62, $201EB62, $201EC62, $201ED62, $201EF62,
    $201F062, $201F162, $201F262, $201F362, $201F562, $201F608, $201F708, $201F862, $201F962,
    $201FA62, $201FC06, $201FF02, $2020002, $2020102, $2020202, $2020302, $2020402, $202050C,
    $2020602, $2020704, $2020802, $2020902, $2020A02, $2020B62, $2020C02, $2020D04, $2020E62,
    $2020F62, $2021062, $2021102, $2021200, $2021300, $2021408, $2021800, $2021A00, $2021C00,
    $2021F00, $2022B00, $2022C00, $2022E00, $2023000, $2023100, $2023400, $2023500, $2023600,
    $2023900, $2023B00, $2023C00, $2023D00, $2025A0A, $2025B0A, $2025C06, $2025D02, $2025E08,
    $2025F0A, $2026062, $2026104, $202620E, $2026362, $2026402, $2026512, $2026662, $2026762,
    $2026802, $2028A62, $202BD62, $202BE62, $202BF62, $202C062, $2033462, $2033562, $2033662,
    $2033762, $2033862, $800010C, $800020C, $8000304, $8000408, $8000514, $8000610, $8000710,
    $8000904, $8000B0A, $8000C02, $8000D06, $8001414, $800150C, $800160C, $800210A, $8002208,
    $800240A, $8002506, $8002604, $800270A, $8002810, $8006510, $8006604, $8006708, $8009D62,
    $8010604, $8019162, $162, $200, $300, $406, $504, $606, $702, $802, $902, $A02, $B02, $C02,
    $D02, $E04, $F06, $1008, $1102, $1202, $1302, $1402, $1502, $1602, $1702, $1802, $1904, $1A02,
    $1B08, $1C00, $1D00, $1E02, $1F02, $2004, $2102, $2204, $2302, $2400, $2500, $2606, $2762,
    $2862, $2900, $2A00, $2B62, $2C62, $2D08, $2E02, $2F04, $3002, $3108, $3206, $3306, $3404,
    $3562, $3606, $3704, $3806, $390A, $3A12, $3B0C, $3C0A, $3D04, $3E02, $3F02, $4004, $4104,
    $4208, $430A, $4402, $4504, $4604, $4702, $4808, $4902, $4A0A, $4B62, $4C62, $4D04, $4E08,
    $4F04, $5004, $5102, $5208, $5306, $5408, $5506, $5608, $5708, $5808, $5908, $5A04, $5B00,
    $5C02, $5D04, $5E02, $5F04, $6002, $610C, $6200, $6300, $6400, $6562, $6600, $6700, $6808,
    $6900, $6A02, $6B02, $6C06, $6D00, $6E02, $6F02, $7002, $7163, $7263, $7304, $7462, $7500,
    $7600, $7700, $7862, $7904, $7A00, $7B00, $7C00, $7D00, $7E62, $7F0E, $8016, $8110, $8204,
    $8300, $8400, $8502, $8606, $8706, $8802, $8906, $8A02, $8B62, $8C10, $8D62, $8E06, $8F0A,
    $9008, $9104, $9204, $9304, $9400, $9504, $9602, $9762, $9800, $9A04, $9B00, $9C04, $9D04,
    $9E02, $9F02, $A062, $A100, $A200, $A302, $A402, $A502, $A606, $A702, $A806, $A902, $AA02,
    $AB02, $AC02, $AD63, $AE63, $AF02, $B002, $B104, $B263, $B363, $B408, $B563, $B663, $B763,
    $B804, $B902, $BA02, $BB06, $BC02, $BD06, $BE63, $BF02, $C002, $C163, $C263, $C363, $C406,
    $C502, $C602, $C702, $C800, $C962, $CA62, $CB00, $CC62, $CD62, $CE02, $CF02, $D00E, $D10E,
    $D212, $D30A, $D50C, $D60A, $D706, $D810, $D90C, $DA0C, $DB08, $DC04, $DD14, $DE08, $DF20,
    $E010, $E118, $E218, $E304, $E402, $E504, $E602, $E702, $E862, $E962, $EA62, $EB62, $EC62,
    $ED00, $10662, $10762, $11162, $1120A, $13602, $13704, $13A62, $13B00, $13C00, $13E62, $13F62,
    $14002, $14302, $14406, $1450A, $14602, $14700, $14906, $14C61, $14E06, $14F06, $15004, $15106,
    $15204, $15300, $15404, $15504, $15661, $15762, $15862, $15902, $15A08, $15B08, $15C0C, $15D0A,
    $15E0A, $15F00, $1600A, $1610A, $16202, $16306, $16404, $16504, $16604, $16704, $1680A, $16900,
    $16A62, $16D04, $19304, $19402, $19612, $19712, $19862, $19962, $19A62, $19B08, $19C04, $19D08,
    $19E06, $19F02, $1A00C, $1A108, $1A20E, $1A30A, $1A404, $1A508, $1A614, $1A704, $1AF06, $1B062,
    $1B20A, $1B362, $1B404, $1B504, $1B608, $1B704, $1B804, $1B918, $1BA00, $1BB04, $1BC06, $1BD06,
    $1BE04, $1BF00, $1C062, $1C100, $1C204, $1C304, $1C404, $1C508, $1C663, $1C763, $1C806, $1C908,
    $1CA04, $1CB04, $1CC08, $1CD10, $1CE00, $1CF06, $1D004, $1D162, $1D202, $1D362, $1D462, $1D562,
    $1D662, $1D700, $1D800, $1D900, $1DA04, $1DB00, $1DC04, $1DD62, $1DE62, $1DF04, $1E000, $1E100,
    $1E204, $1E304, $1E40A, $1E506, $1E604, $1E70A, $1E804, $1E962, $1EA02, $1EB08, $1EC62, $1ED10,
    $1EE62, $1EF14, $1F562, $1F662, $1F762, $1F862, $1F962, $1FA62, $1FB62, $1FC62, $1FF62, $20062,
    $2010C, $20204, $20308, $20406, $20762, $20863, $20963, $20A63, $20B63, $20C63, $20D63, $20E63,
    $20F63, $21063, $21163, $21263, $21363, $21463, $21562, $21662, $21708, $21808, $21962, $21A62,
    $21C62, $21D62, $21E62, $21F62, $22062, $23008, $23108, $23208, $23308, $23408, $23662, $2370A,
    $2380A, $25862, $25962, $25A00, $25B62, $25C00, $25D08, $25E08, $25F0C, $2600C, $26108, $26208,
    $26308, $26404, $26562, $26662, $2670C, $2680C, $26904, $26A04, $26B0A, $26C00, $26D00, $26E0A,
    $26F04, $27008, $27100, $27262, $2730A, $27600, $27700, $28B18, $28C62, $28D62, $29A10, $29B04,
    $29C06, $29D10, $2BC00, $2BD62, $2BE62, $2BF62, $2C000, $38500, $38900, $38D00, $38E00, $39000,
    $39200, $39B00, $3A500, $3AA00, $3AB00, $3B100, $3B700, $3BB00, $B000104, $B00020A, $B000302,
    $B000408, $B000508, $B000602, $B000700, $B000804, $B000900, $B000A08, $C00010A, $C000206,
    $C00030A, $C000410, $C000500, $C000610, $C000800, $C001E04, $C001F16, $C002000, $C002100,
    $C002262, $C006500, $C006608, $C006706, $C006806, $C006902, $C006A08, $C006B04, $C006D02,
    $C006E06, $C006F62, $C00C900, $C00CA08, $C00CB08, $C00CC12, $C00CD02, $C00CE08, $C00CF08,
    $C00D006, $C00D108, $C00D202, $C00D306, $C00D406, $C00D50A, $C00D60A, $C00D706, $C00D80C,
    $C00FA0A, $C00FB18, $C00FC02, $C00FD08, $C00FE08, $C00FF02, $C010002, $C010102, $C012D00,
    $C012E08, $C012F08, $C013012, $C013102, $C013208, $C013308, $C013408, $C013502, $C013602,
    $C013702, $C013806, $C01390C, $C015E00, $C015F08, $C016006, $C016106, $C01620C, $C019100,
    $C019208, $C019308, $C019416, $C019502, $C019608, $C019708, $C019808, $C019902, $C019A02,
    $C019B02, $C019C08, $C019D06, $C019E06, $C019F06, $C01A006, $C01A106, $C01A206, $C01A302,
    $C01A406, $C01A50C, $C01F500, $C01F608, $C01F708, $C01F816, $C01F902, $C01FA08, $C01FB08,
    $C01FC08, $C01FD02, $C01FE02, $C01FF02, $C020008, $C020106, $C02020C, $C025906, $C025A0E,
    $C025B02, $C025C06, $C025D02, $C025E02, $C025F00, $C02BD0C, $C02BE0C, $C02BF04, $C02C108,
    $C02C20A, $C02C306, $C02C402, $C02C602, $C02C706, $C02C804, $C02C902, $C02CA0A, $C02CB08,
    $C02CC06, $C02CD02, $C032000, $C032108, $C032212, $C032302, $C03240C, $C03250A, $C03260A,
    $C03270A, $C03280A, $C03290A, $C03840C, $C038602, $C038702, $C038800, $C038900, $4000100,
    $4000200, $4000304, $4000408, $400050A, $4000606, $4000704, $4000808, $4000900, $4000A00,
    $4000B02, $4000C00, $4000D02, $4000E00, $4000F00, $4001004, $4001100, $4001262, $9003202,
    $9003306, $9003406, $9003504, $9003606, $9003708, $9003806, $9003906, $9003A04, $9003B04,
    $9003C04, $9003D08, $9003E06, $9003F04, $9004004, $9004106, $9004206, $900430C, $9004404,
    $9004562, $9004662, $9004704, $9004804, $9004908, $9004A02, $9004B06, $9004C02, $9004D04,
    $9004E0E, $9004F0E, $9005004, $9005162, $9005262, $9005362, $9005406, $9005506, $9005604,
    $100010C, $1000200, $1000362, $1000462, $1000502, $1000602, $1000706, $1000A0A, $1000B0A,
    $1000C04, $1000D00, $1000E00, $1000F00, $1001004, $1001104, $1001202, $1001300, $1001402,
    $1001500, $1001602, $1001700, $1001806, $1001906, $1001A08, $1001B06, $1001C06, $1001D06,
    $1001E04, $1001F02, $1002006, $1002106, $1002204, $1002302, $1002408, $1002506, $1002602,
    $1002706, $1002806, $100291E, $1002A04, $1002B02, $1002C02, $1002D02, $1002E02, $1002F02,
    $1003004, $1003102, $1003208, $1003362, $1003400, $1003502, $1003608, $100370A, $100380C,
    $1003904, $1003A08, $1003B02, $1003C00, $1003D0E, $1003E08, $1003F04, $100400A, $100410C,
    $1004202, $1004302, $1004404, $1004502, $1004604, $1004702, $100480C, $1004904, $1004A08,
    $1004B04, $1004C08, $1004D08, $1004E08, $1004F0C, $100500C, $1005108, $1005206, $1005308,
    $1005408, $100550E, $1005600, $100570C, $1005804, $100590C, $1005A06, $1005B04, $1005C08,
    $1005D0A, $1005E08, $1005F0A, $1006008, $1006106, $1006204, $1006308, $100640C, $100650C,
    $100660A, $1006706, $1006802, $1006904, $1006A02, $1006B0A, $1006C0A, $1006D0C, $1006E0A,
    $1006F0A, $1007000, $1007104, $1007204, $1007304, $100740A, $1007502, $1007604, $1007700,
    $1007800, $1007906, $1007A0E, $1007B06, $1007C02, $1007D08, $1007E06, $1007F06, $1008004,
    $1008104, $1008206, $1008304, $1008408, $1008504, $1008606, $1008704, $1008808, $1008902,
    $1008A00, $1008B00, $1008C00, $1008D04, $1008E02, $1008F00, $1009002, $1009104, $1009208,
    $1009302, $1009400, $1009504, $1009606, $1009700, $1009802, $100990C, $1009A06, $1009B06,
    $1009C04, $1009D02, $1009E04, $1009F04, $100A002, $100A10C, $100A208, $100A308, $100A400,
    $100A504, $100A602, $100A702, $100A802, $100A900, $100AA02, $100AB0C, $100AC04, $100AD06,
    $100AE06, $100AF06, $100B00A, $100B106, $100B208, $100B302, $100B402, $100B50A, $100B604,
    $100B704, $100B862, $100B916, $100BA02, $100BB00, $100BC02, $100BD00, $100BE08, $100BF06,
    $100C000, $100C102, $100C208, $100C30C, $100C414, $100C50E, $100C604, $100C704, $100C808,
    $100C904, $100CA06, $100CB06, $100CC08, $100CD08, $100CE04, $100CF02, $100D004, $100D104,
    $100D202, $100D302, $100D404, $100D508, $100D604, $100D704, $100D808, $100D904, $100DA0A,
    $100DB0C, $100DC04, $100DD14, $100DE04, $100DF04, $100E002, $100E10A, $100E262, $100E306,
    $100E406, $100E502, $100E604, $100E700, $100E80E, $100E904, $100EA06, $100EB0C, $100EC00,
    $100ED06, $100EE04, $100EF10, $100F00E, $100F110, $100F210, $100F300, $100F408, $100F508,
    $100F608, $100F700, $100F800, $100F902, $100FA06, $100FB0C, $100FC0C, $100FD0A, $100FE02,
    $100FF10, $1010006, $1010106, $101020A, $1010302, $1010410, $1010502, $1010604, $1010702,
    $1010804, $1010904, $1010A02, $1010B06, $1010C04, $1010D02, $1010E04, $1010F08, $1011002,
    $1011108, $1011262, $1011362, $1011462, $1011502, $1011600, $1011700, $1011804, $1011902,
    $1011A06, $1011B02, $1011C02, $1011D04, $1011E00, $1011F02, $1012000, $1012100, $101220A,
    $101230A, $1012404, $101250C, $1012602, $1012B00, $1012C62, $1012D62, $1012E62, $1012F62,
    $1013062, $1013162, $1013262, $1013362, $101340A, $1013504, $1013A0A, $1013F16, $1014062,
    $1014104, $1014262, $1014362, $1014408, $101450C, $1014606, $1014B02, $1014C00, $1014D00,
    $1014E02, $1014F00, $1015006, $1015100, $1015262, $1015762, $1015862, $1015962, $1016406,
    $1016506, $1016602, $1016708, $1016A0C, $1016C0C, $1017004, $1017104, $1017206, $1017306,
    $1017462, $101750C, $1017610, $1017762, $1017862, $1017A62, $1017B62, $1017C62, $1017E62,
    $1017F62, $1018004, $1018102, $101850E, $101860A, $101870E, $1018A12, $1018B06, $1018D04,
    $1018E0A, $1018F08, $1019000, $1019206, $1019306, $101940A, $1019612, $1019712, $101980E,
    $1019904, $1019A0C, $1019B0A, $1019C06, $1019D06, $1019E0C, $1019F00, $101A010, $101A100,
    $101A20A, $101A50C, $101A60A, $101A70A, $101AB0C, $101AC62, $101AD62, $101AE08, $101AF04,
    $101B004, $101B102, $101B202, $101B302, $101B402, $101B506, $101B606, $101B90A, $101BB62,
    $101BD0C, $101BE62, $101BF0A, $101C00C, $101C118, $101C214, $101C306, $101C422, $101C60E,
    $101C706, $101C804, $101C902, $101CA02, $101CB10, $101CC0A, $101CD0C, $101CE04, $101CF0A,
    $101D00C, $101D106, $101D206, $101D662, $101D708, $101D804, $101D908, $101DB0A, $101DC08,
    $101DD04, $101DE62, $101DF62, $101E062, $101E206, $101E30A, $101E900, $101EA00, $101EC00,
    $101F000, $101F262, $101F308, $101F462, $101F50E, $101F60A, $101F706, $101F806, $101F906,
    $101FA06, $101FB08, $101FC0C, $101FD04, $101FE0C, $101FF04, $102000C, $1020102, $1020202,
    $1020308, $1020408, $102050C, $1020606, $1020704, $102080A, $1020962, $1020A62, $1020B06,
    $1020C0A, $1020D04, $1020E04, $1020F04, $1021006, $102110C, $1021208, $1021308, $1021410,
    $1021562, $1021662, $1021762, $1021962, $1021A62, $1025362, $1025800, $1025962, $1025A62,
    $1025C62, $1025D62, $1025E16, $1026000, $1026102, $1026204, $1026C08, $1026D0C, $1028014,
    $1028A62, $1028B62, $1028C62, $1028E62, $1028F62, $102900A, $1029112, $1029262, $102930A,
    $102940A, $1029562, $1029662, $1029762, $1029862, $102990A, $1029A0A, $1029B62, $1029C06,
    $1029D62, $1032062, $1032162, $1032262, $1032362, $1032462, $103330E, $103340C, $1033506,
    $1033606, $1033708, $1033962, $1033A62, $1033B04, $1035362, $1035562, $1035662, $1035762,
    $1037A62, $1037B62, $103860C, $1038900, $1038A00, $1038B0A, $1038D08, $1038E00, $1038F0A,
    $1039004, $1039104, $103920A, $1039302, $103941A, $1039618, $103970C, $1039808, $1039A00,
    $1039B0C, $1039C04, $103A20E, $A000210, $A000318, $A000608, $A000710, $A00081E, $A00091E,
    $A000A08, $A000B10, $A001462, $5000104, $5000206, $5000302, $5000400, $5000500, $5000600,
    $5000700, $5000804, $5000904, $5000D62, $5001402, $101A461, $0014861);
  W16SigPackN = 103;
  W16SigPack : Array[0..W16SigPackN - 1] Of String = (
    'Inquire|Enable|Disable|ToAscii|AnsiToOem|OemToAnsi|SetSpeed|INQUIREEX|TOASCIIEX|VKKEYSCANEX|MAPVIRTUALKEYEX|NEWTABLEEX|__EXPORTEDSTUB|ScreenSwitchEnable|OemKeyScan|VkKeyScan|GetKeyboardType|MapVirtualKey|GetKBCodePage|GetKeyNameText|AnsiToOemBuff|',
    'OemToAnsiBuff|GetOpenFileName|GetSaveFileName|ChooseColor|FileOpenDlgProc|FileSaveDlgProc|ColorDlgProc|FindText|ReplaceText|FindTextDlgProc|ReplaceTextDlgProc|ChooseFont|FormatCharDlgProc|FontStyleEnumProc|FontFamilyEnumProc|PrintDlg|PrintDlgProc|',
    'PrintSetupDlgProc|CommDlgExtendedError|GetFileTitle|__fpMath|__WinEm87Info|__WinEm87Restore|__WinEm87Save|SetBkColor|SetBkMode|SetMapMode|SetROP2|SetRelAbs|SetPolyFillMode|SetStretchBltMode|SetTextCharacterExtra|SetTextColor|SetTextJustification|',
    'SetWindowOrg|SetWindowExt|SetViewportOrg|SetViewportExt|OffsetWindowOrg|ScaleWindowExt|OffsetViewportOrg|ScaleViewportExt|LineTo|MoveTo|ExcludeClipRect|IntersectClipRect|Arc|Ellipse|FloodFill|Pie|Rectangle|RoundRect|PatBlt|SaveDC|SetPixel|',
    'OffsetClipRgn|TextOut|BitBlt|StretchBlt|Polygon|Polyline|Escape|RestoreDC|FillRgn|FrameRgn|InvertRgn|PaintRgn|SelectClipRgn|SelectObject|BITMAPBITS|CombineRgn|CreateBitmap|CreateBitmapIndirect|CreateBrushIndirect|CreateCompatibleBitmap|',
    'CreateCompatibleDC|CreateDC|CreateEllipticRgn|CreateEllipticRgnIndirec|CreateFont|CreateFontIndirect|CreateHatchBrush|CreatePatternBrush|CreatePen|CreatePenIndirect|CreatePolygonRgn|CreateRectRgn|CreateRectRgnIndirect|CreateSolidBrush|DPtoLP|',
    'DeleteDC|DeleteObject|EnumFonts|EnumObjects|EqualRgn|ExcludeVisRect|GetBitmapBits|GetBkColor|GetBkMode|GetClipBox|GetCurrentPosition|GetDCOrg|GetDeviceCaps|GetMapMode|GetObject|GetPixel|GetPolyFillMode|GetROP2|GetRelAbs|GetStockObject|',
    'GetStretchBltMode|GetTextCharacterExtra|GetTextColor|GetTextExtent|GetTextFace|GetTextMetrics|GetViewportExt|GetViewportOrg|GetWindowExt|GetWindowOrg|IntersectVisRect|LPtoDP|LineDDA|OffsetRgn|OffsetVisRgn|PtVisible|RectVisibleOld|SelectVisRgn|',
    'SetBitmapBits|SetDCOrg|InternalCreateDC|AddFontResource|GetContinuingTextExtent|Death|Resurrection|PlayMetaFile|GetMetaFile|CreateMetaFile|CloseMetaFile|DeleteMetaFile|MulDiv|SaveVisRgn|RestoreVisRgn|InquireVisRgn|SetEnvironment|GetEnvironment|',
    'GetRgnBox|RemoveFontResource|GSV|DPXlate|SetWinViewExt|ScaleExt|WordSet|RectStuff|OffsetOrg|LockDC|UnlockDC|LockUnlock|GDI_FarFrame|SetBrushOrg|GetBrushOrg|UnrealizeObject|CopyMetaFile|GDIInitApp|CreateIC|GetNearestColor|QueryAbort|',
    'CreateDiscardableBitmap|CompatibleBitmap|EnumCallback|GetMetaFileBits|SetMetaFileBits|PtInRegion|GetBitmapDimension|SetBitmapDimension|PixToLine|IsDCDirty|SetDCStatus|LVBUNION|SetRectRgn|GetClipRgn|BLOAT|EnumMetaFile|PlayMetaFileRecord|RCOS|RSIN|',
    'GetDCState|SetDCState|RectInRegionOld|REQUESTSEM|CLEARSEM|STUFFVISIBLE|STUFFINREGION|DELETEABOVELINEFONTS|GetTextExtentEx|SetDCHook|GetDCHook|SetHookFlags|SetBoundsRect|GetBoundsRect|SelectBitmap|SetMetaFileBitsBetter|DMBITBLT|DMCOLORINFO|',
    'dmEnumDFonts|DMENUMOBJ|DMOUTPUT|DMPIXEL|dmRealizeObject|DMSTRBLT|DMSCANLR|BRUTE|DMEXTTEXTOUT|DMGETCHARWIDTH|DMSTRETCHBLT|DMDIBBITS|DMSTRETCHDIBITS|DMSETDIBTODEV|DMTRANSPOSE|CreatePQ|MinPQ|ExtractPQ|InsertPQ|SizePQ|DeletePQ|OpenJob|WriteSpool|',
    'WriteDialog|CloseJob|DeleteJob|GetSpoolJob|StartSpoolPage|EndSpoolPage|QueryJob|Copy|DeleteSpoolPage|SpoolFile|StartDocPrintEra|StartPagePrinter|WritePrinter|EndPagePrinter|AbortPrinter|EndDocPrinter|ClosePrinter|GetRealDriverInfo|DrvSetPrinterData|',
    'DrvGetPrinterData|ENGINEGETCHARWIDTHEX|EngineEnumerateFont|EngineDeleteFont|EngineRealizeFont|EngineGetCharWidth|EngineSetFontContext|EngineGetGlyphBMP|EngineMakeFontDir|GetCharABCWidths|GetOutlineTextMetrics|GetGlyphOutline|CreateScalableFontResour|',
    'GetFontData|ConvertOutLineFontFile|GetRasterizerCaps|EngineExtTextOut|EngineRealizeFontExt|EngineGetCharWidthStr|EngineGetGlyphBmpExt|EnumFontFamilies|GetKerningPairs|GetTextAlign|SetTextAlign|MFDRAWTEXT|Chord|SetMapperFlags|GetCharWidth|ExtTextOut|',
    'GetPhysicalFontHandle|GetAspectRatioFilter|ShrinkGDIHeap|FTrapping0|CreatePalette|GDISelectPalette|GDIRealizePalette|GetPaletteEntries|SetPaletteEntries|RealizeDefaultPalette|UpdateColors|AnimatePalette|ResizePalette|GetNearestPaletteIndex|',
    'ExtFloodFill|SetSystemPaletteUse|GetSystemPaletteUse|GetSystemPaletteEntries|ResetDC|StartDoc|EndDoc|StartPage|EndPage|SetAbortProc|AbortDoc|FastWindowFrame|GDIMOVEBITMAP|GDIGETBITSGLOBAL|GdiInit2|GetTTGlyphIndexMap|FinalGdiInit|',
    'CREATEREALBITMAPINDIRECT|CreateUserBitmap|CREATEREALBITMAP|CreateUserDiscardableBit|IsValidMetaFile|GetCurLogFont|IsDCCurrentPalette|StretchDIBits|SetDIBits|GetDIBits|CreateDIBitmap|SetDIBitsToDevice|CreateRoundRectRgn|CreateDIBPatternBrush|',
    'DEVICECOLORMATCH|PolyPolygon|CreatePolyPolygonRgn|GdiSeeGdiDo|GDITASKTERMINATION|SetObjectOwner|IsGDIObject|MakeObjectPrivate|FIXUPBOGUSPUBLISHERMETAF|RectVisible|RectInRegion|UNICODETOANSI|GetBitmapDimensionEx|GetBrushOrgEx|GetCurrentPositionEx|',
    'GetTextExtentPoint|GetViewportExtEx|GetViewportOrgEx|GetWindowExtEx|GetWindowOrgEx|OffsetViewportOrgEx|OffsetWindowOrgEx|SetBitmapDimensionEx|SetViewportExtEx|SetViewportOrgEx|SetWindowExtEx|SetWindowOrgEx|MoveToEx|ScaleViewportExtEx|',
    'ScaleWindowExtEx|GetAspectRatioFilterEx|CreateDIBSection|CloseEnhMetafile|CopyEnhMetafile|CreateEnhMetafile|DeleteEnhMetafile|GDIComment|GetEnhMetafile|GetEnhMetafileBits|GetEnhMetafileDescriptio|GetEnhMetafileHeader|GetEnhMetafilePaletteEnt|',
    'PolyBezier|PolyBezierTo|PlayEnhMetafileRecord|SetEnhMetafileBits|SetMetaRgn|ExtSelectClipRgn|AbortPath|BeginPath|CloseFigure|EndPath|FillPath|FlattenPath|GetPath|PathToRegion|SelectClipPath|StrokeAndFillPath|StrokePath|WidenPath|ExtCreatePen|',
    'GetArcDirection|SetArcDirection|GetMiterLimit|SetMiterLimit|GDIParametersInfo|CreateHalftonePalette|RawTextOut|RawExtTextOut|RawGetTextExtent|BiDiLayout|BiDiCreateTabString|BiDiGlyphOut|BiDiGetStringExtent|BiDiDeleteString|BiDiSetDefaults|',
    'BiDiGetDefaults|BiDiShape|BiDiFontComplement|BiDiSetKashida|BiDiKExtTextOut|BiDiShapeEx|BiDiCreateStringEx|GetTextExtentRtoL|GetHDCCharSet|BiDiLayoutEx|SetDIBColorTable|GetDIBColorTable|SetSolidBrush|SysDeleteObject|SetMagicColors|GetRegionData|',
    'ExtCreateRegion|GdiFreeResources|GdiSignalProc32|GetRandomRgn|GetTextCharset|EnumFontFamiliesEx|AddLpkToGDI|GetCharacterPlacement|GetFontLanguageInfo|BuildInverseTableDIB|GDITHKCONNECTIONDATALS|FT_GDIFTHKTHKCONNECTIOND|FDTHKCONNECTIONDATASL|',
    'ICMTHKCONNECTIONDATASL|ICMCreateTransform|ICMDeleteTransform|ICMTranslateRGB|ICMTranslateRGBs|ICMCheckColorsInGamut|RegOpenKey|RegCreateKey|RegCloseKey|RegDeleteKey|RegSetValue|RegQueryValue|RegEnumKey|DragAcceptFiles|DragQueryFile|DragFinish|',
    'DragQueryPoint|ShellExecute|FindExecutable|ShellAbout|AboutDlgProc|ExtractIcon|ExtractAssociatedIcon|DoEnvironmentSubst|FindEnvironmentString|InternalExtractIcon|ExtractIconEx|DllEntryPoint|RegisterShellHook|ShellHookProc|RESTARTDIALOG|DriveType|',
    'SHCHECKDRIVE|FatalExit|ExitKernel|GetVersion|LocalInit|LocalAlloc|LocalReAlloc|LocalFree|LocalLock|LocalUnlock|LocalSize|LocalHandle|LocalFlags|LocalCompact|LocalNotify|GlobalAlloc|GlobalReAlloc|GlobalFree|GlobalLock|GlobalUnlock|GlobalSize|',
    'GlobalHandle|GlobalFlags|LockSegment|UnlockSegment|GlobalCompact|GlobalFreeAll|GetModuleName|GlobalMasterHandle|Yield|WaitEvent|PostEvent|SetPriority|LockCurrentTask|SetTaskQueue|GetTaskQueue|GetCurrentTask|GetCurrentPDB|SetTaskSignalProc|',
    'SetTaskSwitchProc|SetTaskInterchange|EnableDos|DisableDos|IsScreenGrab|BuildPDB|LoadModule|FreeModule|GetModuleHandle|GetModuleUsage|GetModuleFileName|GetProcAddress|MakeProcInstance|FreeProcInstance|CallProcInstance|GetInstanceData|Catch|Throw|',
    'GetProfileInt|GetProfileString|WriteProfileString|FindResource|LoadResource|LockResource|FreeResource|AccessResource|SizeofResource|AllocResource|SetResourceHandler|InitAtomTable|FindAtom|AddAtom|DeleteAtom|GetAtomName|GetAtomHandle|OpenFile|',
    'OpenPathName|DeletePathName|Reserved1|Reserved2|Reserved3|Reserved4|_lclose|_lread|_lcreat|_llseek|_lopen|_lwrite|Reserved5|lstrcpy|lstrcat|lstrlen|InitTask|GetTempDrive|GetCodeHandle|DefineHandleTable|LoadLibrary|FreeLibrary|GetTempFileName|',
    'GetLastDiskChange|GetLPErrMode|ValidateCodeSegments|NoHookDosCall|DOS3Call|NetBIOSCall|GetCodeInfo|GetExeVersion|SetSwapAreaSize|SetErrorMode|SwitchStackTo|SwitchStackBack|PatchCodeHandle|GlobalWire|GlobalUnWire|__AHSHIFT=3|__AHINCR=8|',
    'OutputDebugString|InitLib|OldYield|GetTaskQueueDS|GetTaskQueueES|UndefDynLink|LocalShrink|IsTaskLocked|KbdRst|EnableKernel|DisableKernel|MemoryFreed|GetPrivateProfileInt|GetPrivateProfileString|WritePrivateProfileStrin|FileCDR|GetDOSEnvironment|',
    'GetWinFlags|GetExePtr|GetWindowsDirectory|GetSystemDirectory|GetDriveType|FatalAppExit|GetHeapSpaces|DoSignal|SetSigHandler|InitTask1|GetProfileSectionNames|GetPrivateProfileSection|CreateDirectory|RemoveDirectory|DeleteFile|SetLastError|',
    'GetLastError|GetVersionEx|DirectedYield|WinOldApCall|GetNumTasks|GlobalNotify|GetTaskDS|LimitEMSPages|GetCurPID|IsWinOldApTask|GlobalHandleNoRIP|EMSCopy|LocalCountFree|LocalHeapSize|GlobalLRUOldest|GlobalLRUNewest|A20Proc|WinExec|GetExpWinVer|',
    'DirectResAlloc|GetFreeSpace|AllocCStoDSAlias|AllocDStoCSAlias|AllocAlias|__ROMBIOS=0|__A000H=0|AllocSelector|FreeSelector|PrestoChangoSelector|__WINFLAGS=0x413|__D000H=0|LongPtrAdd|__B000H=0|__B800H=0|__0000H=0|GlobalDOSAlloc|GlobalDOSFree|',
    'GetSelectorBase|SetSelectorBase|GetSelectorLimit|SetSelectorLimit|__E000H=0|GlobalPageLock|GlobalPageUnlock|__0040H=0|__F000H=0|__C000H=0|SelectorAccessRights|GlobalFix|GlobalUnfix|SetHandleCount|ValidateFreeSpaces|ReplaceInst|RegisterPtrace|',
    'DebugBreak|SwapRecording|CVWBreak|AllocSelectorArray|IsDBCSLeadByte|K208|K209|K210|K211|K213|K214|K215|RegEnumKey|RegOpenKey|RegCreateKey|RegDeleteKey|RegCloseKey|RegSetValue|RegDeleteValue|RegEnumValue|RegQueryValue|RegQueryValueEx|RegSetValueEx|',
    'RegFlushKey|K228|K229|GlobalSmartPageLock|GlobalSmartPageUnlock|RegLoadKey|RegUnloadKey|RegSaveKey|InvalidateNlsCache|GetProductName|K237|WOWWaitForMsgAndEvent|WOWMsgBox|K273|GetShortPathName|LocalHandleDelta|GetSetKernelDOSProc|DebugDefineSegment|',
    'WriteOutProfiles|GetFreeMemInfo|FatalExitHook|FlushCachedFileHandle|IsTask|IsRomModule|LogError|LogParamError|IsRomFile|K327|K329|THHOOK(0|IsBadReadPtr|IsBadWritePtr|IsBadCodePtr|IsBadStringPtr|HasGPHandler|DiagQuery|DiagOutput|ToolHelpHook|__GP(0|',
    'RegisterWinOldApHook|GetWinOldApHooks|IsSharedSelector|IsBadHugeReadPtr|IsBadHugeWritePtr|hmemcpy|_hread|_hwrite|BUNNY_351|lstrcatn|lstrcpyn|GetAppCompatFlags|GetWinDebugInfo|SetWinDebugInfo|MapSL|MapLS|UnMapLS|OpenFileEx|PIGLET_361|',
    'ThunkTerminateProcess|GlobalChangeLockCount|FarSetOwner|FarGetOwner|WritePrivateProfileStruc|GetPrivateProfileStruct|KERNEL_408|KERNEL_409|CreateProcessFromWinExec|GetCurrentDirectory|SetCurrentDirectory|FindFirstFile|FindNextFile|FindClose|',
    'WritePrivateProfileSecti|WriteProfileSection|GetPrivateProfileSection|GetProfileSection|GetFileAttributes|SetFileAttributes|GetDiskFreeSpace|LogApiThk|IsPeFormat|FileTimeToLocalFileTime|UnicodeToAnsi|GetTaskFlags|_ConfirmSysLevel|_CheckNotSysLevel|',
    '_CreateSysLevel|_EnterSysLevel|_LeaveSysLevel|CreateThread16|VWin32_EventCreate|VWin32_EventDestroy|Local32Info|Local32First|Local32Next|WIN32_OldYield|KERNEL_448|GetpWin16Lock|VWin32_EventWait|VWin32_EventSet|LoadLibrary32|GetProcAddress32|',
    '__FLATCS=0|__FLATDS=0|DefResourceHandler|CreateW32Event|SetW32Event|ResetW32Event|WaitForSingleObject|WaitForMultipleObjects|GetCurrentThreadId|SetThreadQueue|GetThreadQueue|NukeProcess|ExitProcess|WOACreateConsole|WOASpawnConApp|WOAGimmeTitle|',
    'WOADestroyConsole|GetCurrentProcessId|MapHInstLS|MapHInstSL|CloseW32Handle|GetTEBSelectorFS|ConvertToGlobalHandle|WOAFullScreen|WOATerminateProcess|KERNEL_479|_EnterWin16Lock|_LeaveWin16Lock|LoadSystemLibrary32|MapProcessHandle|SetProcessDword|',
    'GetProcessDword|FreeLibrary32|GetModuleFileName32|GetModuleHandle32|KERNEL_489|KERNEL_490|RegisterServiceProcess|WOAAbort|UTInit|KERNEL_494|WaitForMultipleObjectsEx|KDDBGOUT|WOWGETNEXTVDMCOMMAND|WOWREGISTERSHELLWINDOWHA|WOWLOADMODULE|',
    'WOWQUERYPERFORMANCECOUNT|WOWCURSORICONOP|WOWFAILEDEXEC|WOWCLOSECOMPORT|WOWKILLREMOTETASK|WOWQUERYDEBUG|LoadLibraryEx32W|FreeLibrary32W|GetProcAddress32W|GetVDMPointer32W|EXITKERNELTHUNK|__MOD_KERNEL=4200|__MOD_DKERNEL=4201|__MOD_USER=4203|',
    '__MOD_DUSER=4204|__MOD_GDI=4205|__MOD_DGDI=4206|__MOD_KEYBOARD=4207|__MOD_SOUND=4208|__MOD_SHELL=4209|__MOD_WINSOCK=4210|__MOD_TOOLHELP=4211|__MOD_MMEDIA=4212|__MOD_COMMDLG=4213|ConvertDDEHandleLS|ConvertDDEHandleSL|VWin32_BoostThreadGroup|',
    'VWin32_BoostThreadStatic|KERNEL_537|ThunkTheTemplateHandle|KERNEL_540|WOWSETEXITONLASTAPP|KERNEL_542|KERNEL_543|WOWSETCOMPATHANDLE|SetThunkletCallbackGlue|AllocLSThunkletCallback|AllocSLThunkletCallback|FindLSThunkletCallback|FindSLThunkletCallback|',
    'KERNEL_566|AllocLSThunkletCallbackE|AllocSLThunkletCallbackE|AllocCodeAlias|FreeCodeAlias|GetDummyModuleHandleDS|KERNEL_603|CBClientGlueSL|AllocSLThunkletCallback_|AllocLSThunkletCallback_|AllocLSThunkletSysthunk|AllocSLThunkletSysthunk|',
    'FindLSThunkletCallback_d|FindSLThunkletCallback_d|FreeThunklet|IsSLThunklet|HugeMapLS|HugeUnMapLS|ConvertDialog32To16|ConvertMenu32To16|GetMenu32Size|GetDialog32Size|RegisterCBClient|CBClientThunkSL|CBClientThunkSLEx|UnRegisterCBClient|InitCBClient|',
    'SetFastQueue|GetFastQueue|SmashEnvironment|IsBadFlatReadWritePtr|C16ThkSL|C16ThkSL01|ThunkConnect16|IsThreadId|OkWithKernelToChangeUser|UTGlue16|EntryAddrProc|MyAlloc|DllEntryPoint|SSInit|SSOnBigStack|SSCall|CallProc32WFix|SSConfirmSmallStack|',
    '__wine_vxd_vmm|__wine_vxd_timer|__wine_vxd_reboot|__wine_vxd_vdd|__wine_vxd_vmd|__wine_vxd_comm|__wine_vxd_shell|__wine_vxd_pagefile|__wine_vxd_apm|__wine_vxd_vxdloader|__wine_vxd_win32s|__wine_vxd_configmg|__wine_vxd_enable|LZCopy|LZOpenFile|LZInit|',
    'LZSeek|LZRead|LZClose|LZStart|CopyLZFile|LZDone|GetExpandedName|WEP|sndPlaySound|PlaySound|DllEntryPoint|mmsystemGetVersion|DriverProc|WMMMidiRunOnce|OutputDebugStr|DriverCallback|StackEnter|StackLeave|MMDRVINSTALL|joyGetNumDevs|joyGetDevCaps|',
    'joyGetPos|joyGetThreshold|joyReleaseCapture|joySetCapture|joySetThreshold|joySetCalibration|joyGetPosEx|JOYCONFIGCHANGED|midiOutGetNumDevs|midiOutGetDevCaps|midiOutGetErrorText|midiOutOpen|midiOutClose|midiOutPrepareHeader|midiOutUnprepareHeader|',
    'midiOutShortMsg|midiOutLongMsg|midiOutReset|midiOutGetVolume|midiOutSetVolume|midiOutCachePatches|midiOutCacheDrumPatches|midiOutGetID|midiOutMessage|midiStreamProperty|midiStreamOpen|midiStreamClose|midiStreamPosition|midiStreamOut|midiStreamPause|',
    'midiStreamRestart|midiStreamStop|midiInGetNumDevs|midiInGetDevCaps|midiInGetErrorText|midiInOpen|midiInClose|midiInPrepareHeader|midiInUnprepareHeader|midiInAddBuffer|midiInStart|midiInStop|midiInReset|midiInGetID|midiInMessage|auxGetNumDevs|',
    'auxGetDevCaps|auxGetVolume|auxSetVolume|auxOutMessage|waveOutGetNumDevs|waveOutGetDevCaps|waveOutGetErrorText|waveOutOpen|waveOutClose|waveOutPrepareHeader|waveOutUnprepareHeader|waveOutWrite|waveOutPause|waveOutRestart|waveOutReset|',
    'waveOutGetPosition|waveOutGetPitch|waveOutSetPitch|waveOutGetVolume|waveOutSetVolume|waveOutGetPlaybackRate|waveOutSetPlaybackRate|waveOutBreakLoop|waveOutGetID|waveOutMessage|waveInGetNumDevs|waveInGetDevCaps|waveInGetErrorText|waveInOpen|',
    'waveInClose|waveInPrepareHeader|waveInUnprepareHeader|waveInAddBuffer|waveInStart|waveInStop|waveInReset|waveInGetPosition|waveInGetID|waveInMessage|timeGetSystemTime|timeSetEvent|timeKillEvent|timeGetDevCaps|timeBeginPeriod|timeEndPeriod|',
    'timeGetTime|mciSendCommand|mciSendString|mciGetDeviceID|mciLoadCommandResource|mciGetErrorString|mciSetDriverData|mciGetDriverData|mciDriverYield|mciDriverNotify|mciExecute|mciFreeCommandResource|mciSetYieldProc|mciGetDeviceIDFromElemen|',
    'mciGetYieldProc|mciGetCreatorTask|mixerGetNumDevs|mixerGetDevCaps|mixerOpen|mixerClose|mixerMessage|mixerGetLineInfo|mixerGetID|mixerGetLineControls|mixerGetControlDetails|mixerSetControlDetails|mmTaskCreate|mmTaskBlock|mmTaskSignal|mmGetCurrentTask|',
    'mmTaskYield|OpenSound|CloseSound|SetVoiceQueueSize|SetVoiceNote|SetVoiceAccent|SetVoiceEnvelope|SetSoundNoise|SetVoiceSound|StartSound|StopSound|WaitSoundState|SyncAllVoices|CountVoiceNotes|GetThresholdEvent|GetThresholdStatus|SetVoiceThreshold|',
    'DoBeep|MYOPENSOUND|GlobalHandleToSel|GlobalFirst|GlobalNext|GlobalInfo|GlobalEntryHandle|GlobalEntryModule|LocalInfo|LocalFirst|LocalNext|ModuleFirst|ModuleNext|ModuleFindName|ModuleFindHandle|TaskFirst|TaskNext|TaskFindHandle|StackTraceFirst|',
    'StackTraceCSIPFirst|StackTraceNext|ClassFirst|ClassNext|SystemHeapInfo|MemManInfo|NotifyRegister|NotifyUnregister|InterruptRegister|InterruptUnRegister|TerminateApp|MemoryRead|MemoryWrite|TimerCount|TASKSETCSIP|TASKGETCSIP|TASKSWITCH|Local32Info|',
    'Local32First|Local32Next|MessageBox|OldExitWindows|EnableOEMLayer|DisableOEMLayer|InitApp|PostQuitMessage|ExitWindows|SetTimer|SetSystemTimer|KillTimer|GetTickCount|GetTimerResolution|GetCurrentTime|ClipCursor|GetCursorPos|SetCapture|ReleaseCapture|',
    'SetDoubleClickTime|GetDoubleClickTime|SetFocus|GetFocus|RemoveProp|GetProp|SetProp|EnumProps|ClientToScreen|ScreenToClient|WindowFromPoint|IsIconic|GetWindowRect|GetClientRect|EnableWindow|IsWindowEnabled|GetWindowText|SetWindowText|',
    'GetWindowTextLength|BeginPaint|EndPaint|CreateWindow|ShowWindow|CloseWindow|OpenIcon|BringWindowToTop|GetParent|IsWindow|IsChild|IsWindowVisible|FindWindow|BEAR51|AnyPopup|DestroyWindow|EnumWindows|EnumChildWindows|MoveWindow|RegisterClass|',
    'GetClassName|SetActiveWindow|GetActiveWindow|ScrollWindow|SetScrollPos|GetScrollPos|SetScrollRange|GetScrollRange|GetDC|GetWindowDC|ReleaseDC|SetCursor|SetCursorPos|ShowCursor|SetRect|SetRectEmpty|CopyRect|IsRectEmpty|PtInRect|OffsetRect|InflateRect|',
    'IntersectRect|UnionRect|FillRect|InvertRect|FrameRect|DrawIcon|DrawText|IconSize|DialogBox|EndDialog|CreateDialog|IsDialogMessage|GetDlgItem|SetDlgItemText|GetDlgItemText|SetDlgItemInt|GetDlgItemInt|CheckRadioButton|CheckDlgButton|IsDlgButtonChecked|',
    'DlgDirSelect|DlgDirList|SendDlgItemMessage|AdjustWindowRect|MapDialogRect|MessageBeep|FlashWindow|GetKeyState|DefWindowProc|GetMessage|PeekMessage|PostMessage|SendMessage|WaitMessage|TranslateMessage|DispatchMessage|ReplyMessage|PostAppMessage|',
    'WindowFromDC|RegisterWindowMessage|GetMessagePos|GetMessageTime|SetWindowsHook|CallWindowProc|CallMsgFilter|UpdateWindow|InvalidateRect|InvalidateRgn|ValidateRect|ValidateRgn|GetClassWord|SetClassWord|GetClassLong|SetClassLong|GetWindowWord|',
    'SetWindowWord|GetWindowLong|SetWindowLong|OpenClipboard|CloseClipboard|EmptyClipboard|GetClipboardOwner|SetClipboardData|GetClipboardData|CountClipboardFormats|EnumClipboardFormats|RegisterClipboardFormat|GetClipboardFormatName|SetClipboardViewer|',
    'GetClipboardViewer|ChangeClipboardChain|LoadMenu|CreateMenu|DestroyMenu|ChangeMenu|CheckMenuItem|EnableMenuItem|GetSystemMenu|GetMenu|SetMenu|GetSubMenu|DrawMenuBar|GetMenuString|HiliteMenuItem|CreateCaret|DestroyCaret|SetCaretPos|HideCaret|',
    'ShowCaret|SetCaretBlinkTime|GetCaretBlinkTime|ArrangeIconicWindows|WinHelp|SwitchToThisWindow|LoadCursor|LoadIcon|LoadBitmap|LoadString|LoadAccelerators|TranslateAccelerator|GetSystemMetrics|GetSysColor|SetSysColors|KillSystemTimer|GetCaretPos|',
    'QuerySendMessage|GrayString|SwapMouseButton|EndMenu|SetSysModalWindow|GetSysModalWindow|GetUpdateRect|ChildWindowFromPoint|InSendMessage|IsClipboardFormatAvailab|DlgDirSelectComboBox|DlgDirListComboBox|TabbedTextOut|GetTabbedTextExtent|',
    'CascadeChildWindows|TileChildWindows|OpenComm|SetCommState|GetCommState|GetCommError|ReadComm|WriteComm|TransmitCommChar|CloseComm|SetCommEventMask|GetCommEventMask|SetCommBreak|ClearCommBreak|UngetCommChar|BuildCommDCB|EscapeCommFunction|FlushComm|',
    'UserSeeUserDo|LookupMenuHandle|DialogBoxIndirect|CreateDialogIndirect|LoadMenuIndirect|ScrollDC|GetKeyboardState|SetKeyboardState|GetWindowTask|EnumTaskWindows|LockInput|GetNextDlgGroupItem|GetNextDlgTabItem|GetTopWindow|GetNextWindow|',
    'GetSystemDebugState|SetWindowPos|SetParent|UnhookWindowsHook|DefHookProc|GetCapture|GetUpdateRgn|ExcludeUpdateRgn|DialogBoxParam|DialogBoxIndirectParam|CreateDialogParam|CreateDialogIndirectPara|GetDialogBaseUnits|EqualRect|EnableCommNotification|',
    'ExitWindowsExec|GetCursor|GetOpenClipboardWindow|GetAsyncKeyState|GetMenuState|SendDriverMessage|OpenDriver|CloseDriver|GetDriverModuleHandle|DefDriverProc|GetDriverInfo|GetNextDriver|MapWindowPoints|BeginDeferWindowPos|DeferWindowPos|',
    'EndDeferWindowPos|GetWindow|GetMenuItemCount|GetMenuItemID|ShowOwnedPopups|SetMessageQueue|ShowScrollBar|GlobalAddAtom|GlobalDeleteAtom|GlobalFindAtom|GlobalGetAtomName|IsZoomed|ControlPanelInfo|GetNextQueueWindow|RepaintScreen|LockMyTask|',
    'GetDlgCtrlID|GetDesktopHwnd|OldSetDeskPattern|SetSystemMenu|GetSysColorBrush|SelectPalette|RealizePalette|GetFreeSystemResources|SetDeskWallpaper|GetDesktopWindow|GetLastActivePopup|GetMessageExtraInfo|keybd_event|RedrawWindow|SetWindowsHookEx|',
    'UnhookWindowsHookEx|CallNextHookEx|LockWindowUpdate|mouse_event|UnloadInstalledDrivers|EDITWNDPROC|STATICWNDPROC|BUTTONWNDPROC|SBWNDPROC|DESKTOPWNDPROC|MENUWNDPROC|LBOXCTLWNDPROC|DefDlgProc|GetClipCursor|SignalProc|ScrollWindowEx|SysErrorBox|',
    'SetEventHook|WinOldAppHackOMatic|GetMessage2|FillWindow|PaintRect|GetControlBrush|EnableHardwareInput|UserYield|IsUserIdle|GetQueueStatus|GetInputState|LoadCursorIconHandler|GetMouseEventProc|ECGETDS|GetFilePortName|COMBOBOXCTLWNDPROC|BEAR345|',
    'LoadDIBCursorHandler|LoadDIBIconHandler|IsMenu|GetDCEx|DCHook|LookupIconIdFromDirector|CopyIcon|CopyCursor|GetWindowPlacement|SetWindowPlacement|GetInternalIconHeader|SubtractRect|DllEntryPoint|DrawTextEx|SetMessageExtraInfo|SetPropEx|GetPropEx|',
    'RemovePropEx|SetWindowContextHelpID|GetWindowContextHelpID|SetMenuContextHelpId|GetMenuContextHelpId|LoadImage|CopyImage|SignalProc32|DrawIconEx|GetIconInfo|RegisterClassEx|GetClassInfoEx|ChildWindowFromPointEx|FinalUserInit|GetPriorityClipboardForm|',
    'UnregisterClass|GetClassInfo|CreateCursor|CreateIcon|CreateCursorIconIndirect|InitThreadInput|InsertMenu|AppendMenu|RemoveMenu|DeleteMenu|ModifyMenu|CreatePopupMenu|TrackPopupMenu|GetMenuCheckMarkDimensio|SetMenuItemBitmaps|wvsprintf|DlgDirSelectEx|',
    'DlgDirSelectComboBoxEx|FindWindowEx|TileWindows|CascadeWindows|lstrcmp|AnsiUpper|AnsiLower|IsCharAlpha|IsCharAlphaNumeric|IsCharUpper|IsCharLower|AnsiUpperBuff|AnsiLowerBuff|InsertMenuItem|GetMenuItemInfo|DefFrameProc|SetMenuItemInfo|DefMDIChildProc|',
    'DrawAnimatedRects|DrawState|CreateIconFromResourceEx|TranslateMDISysAccel|CreateWindowEx|AdjustWindowRectEx|GetIconID|LoadIconHandler|DestroyIcon|DestroyCursor|DumpIcon|GetInternalWindowPos|SetInternalWindowPos|CalcChildScroll|ScrollChildren|',
    'DragObject|DragDetect|DrawFocusRect|StringFunc|lstrcmpi|AnsiNext|AnsiPrev|SetScrollInfo|GetScrollInfo|GetKeyboardLayoutName|LoadKeyboardLayout|MenuItemFromPoint|GetUserLocalObjType|EnableScrollBar|SystemParametersInfo|USER_489|USER_490|USER_492|',
    'USER_496|BEAR498|WNetErrorText|FARCALLNETDRIVER|WNetOpenJob|WNetCloseJob|WNetAbortJob|WNetHoldJob|WNetReleaseJob|WNetCancelJob|WNetSetJobCopies|WNetWatchQueue|WNetUnwatchQueue|WNetLockQueueData|WNetUnlockQueueData|WNetGetConnection|WNetGetCaps|',
    'WNetDeviceMode|WNetBrowseDialog|WNetGetUser|WNetAddConnection|WNetCancelConnection|WNetGetError|WNetGetErrorText|WNetEnable|WNetDisable|WNetRestoreConnection|WNetWriteJob|WNetConnectDialog|WNetDisconnectDialog|WNetConnectionDialog|',
    'WNetViewQueueDialog|WNetPropertyDialog|WNetGetDirectoryType|WNetDirectoryNotify|WNetGetPropertyText|WNetInitialize|WNetLogon|WOWWORDBREAKPROC|MOUSEEVENT|KEYBDEVENT|OLDEXITWINDOWS|GetShellWindow|DoHotkeyStuff|SetCheckCursorTimer|',
    'BroadcastSystemMessage|HackTaskMonitor|FormatMessage|GetForegroundWindow|SetForegroundWindow|DestroyIcon32|ChangeDisplaySettings|EnumDisplaySettings|MsgWaitForMultipleObject|ActivateKeyboardLayout|GetKeyboardLayout|GetKeyboardLayoutList|',
    'UnloadKeyboardLayout|PostPostedMessages|DrawFrameControl|DrawCaptionTemp|DispatchInput|DrawEdge|DrawCaption|SetSysColorsTemp|DrawMenubarTemp|GetMenuDefaultItem|SetMenuDefaultItem|GetMenuItemRect|CheckMenuRadioItem|TrackPopupMenuEx|SetWindowRgn|',
    'GetWindowRgn|CHOOSEFONT_CALLBACK16|FINDREPLACE_CALLBACK16|OPENFILENAME_CALLBACK16|PRINTDLG_CALLBACK16|CHOOSECOLOR_CALLBACK16|PeekMessage32|GetMessage32|TranslateMessage32|DispatchMessage32|CallMsgFilter32|PostMessage32|PostThreadMessage32|',
    'MessageBoxIndirect|MsgThkConnectionDataLS|FT_USRFTHKTHKCONNECTIOND|FT__USRF2THKTHKCONNECTIO|Usr32ThkConnectionDataSL|InstallIMT|UninstallIMT|LoadSystemLanguageString|ChangeDialogTemplate|GetNumLanguages|GetLanguageName|SetWindowTextEx|',
    'BiDiMessageBoxEx|SetDlgItemTextEx|ChangeKeyboardLanguage|GetCodePageSystemFont|QueryCodePage|GetAppCodePage|CreateDialogIndirectPara|DialogBoxIndirectParamML|LoadLanguageString|SetAppCodePage|GetBaseCodePage|FindLanguageResource|',
    'ChangeKeyboardCodePage|MessageBoxEx|GetFileResourceSize|GetFileResource|GetFileVersionInfoSize|GetFileVersionInfo|VerFindFile|VerInstallFile|VerLanguageName|VerQueryValue|GETFILEVERSIONINFORAW|InquireSystem|CreateSystemTimer|KillSystemTimer|',
    'EnableSystemTimers|DisableSystemTimers|GetSystemMSecCount|Get80x87SaveSize|Save80x87State|Restore80x87State|INQUIRELONGINTS|A20_Proc|_wsprintf|_DebugOutput|');

{ ==================================================================== }
{ Partie 2 - Memoire 16 bits : arene, selecteurs, tas global et local  }
{ ==================================================================== }

{ Toute la memoire vue par le code 16 bits est dans l'arene, un grand
  tableau de ce programme (donc dans la fenetre de memoire du processus,
  la seule que le noyau accepte comme base d'un selecteur). Un bloc du
  tas global (GlobalAlloc, segment d'un module, PSP...) a un ou plusieurs
  selecteurs consecutifs de la LDT (8 d'ecart : __AHINCR) ; un bloc qui
  change de taille garde ses selecteurs, seule leur base change. Le
  "handle" global d'un bloc est son premier selecteur. }

Const
  ArenaSize = 1792 * 1024;
  MaxBlk = 1200;
  GMEM_FIXED = 0; GMEM_MOVEABLE = 2; GMEM_ZEROINIT = $40; GMEM_DDESHARE = $2000;
  BK_DATA = 0; BK_CODE = 1;

Var
  Arena : Array[0..ArenaSize + 15] Of Byte;
  ArBase, ArEnd : LongInt;
  BlkUsed : Array[0..MaxBlk - 1] Of Boolean;
  BlkBase, BlkSize, BlkSel, BlkNSel, BlkFlags, BlkLock, BlkOwner, BlkKind : Array[0..MaxBlk - 1] Of LongInt;
  BlkOrd : Array[0..MaxBlk - 1] Of SmallInt;     { blocs tries par adresse }
  BlkN : LongInt;
  SelBlk : Array[0..2047] Of SmallInt;           { indice LDT -> bloc + 1 }
  SelBase : Array[0..2047] Of LongInt;           { base de chaque selecteur a nous }
  SelLimit : Array[0..2047] Of LongInt;
  SelAcc : Array[0..2047] Of Byte;
  ArenaUsed : LongInt;

{ adresse lineaire d'un pointeur 16:16 (0 si le selecteur n'est pas a nous) }
Function Lin(FP : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := (FP Shr 19) And $1FFF;
  If (FP And $40000) = 0 Then
  Begin
    Lin := 0;
    Exit;
  End;
  If SelBase[I] = 0 Then Lin := 0
  Else Lin := SelBase[I] + (FP And $FFFF);
End;

Function SegLin(Sel, Ofs : LongInt) : LongInt;
Begin
  SegLin := Lin(((Sel And $FFFF) Shl 16) Or (Ofs And $FFFF));
End;

Function FarStr(FP : LongInt) : String;
Begin
  If (FP And LongInt($FFFF0000)) = 0 Then FarStr := ''
  Else FarStr := GetZ(Lin(FP));
End;

Procedure SelDesc(Sel, Base, Limit, Acc : LongInt);
Var I : LongInt;
Begin
  I := (Sel Shr 3) And $1FFF;
  SelBase[I] := Base;
  SelLimit[I] := Limit;
  SelAcc[I] := Acc;
  If KTask(KT_SELSET, Sel, Base, (Acc Shl 24) Or (Limit And $FFFFFF)) = 0 Then
    Log('SelSet refuse ' + HexN(Sel, 4) + ' base ' + HexN(Base, 8));
End;

Function NewSels(N : LongInt) : LongInt;
Var S, I : LongInt;
Begin
  S := KTask(KT_SELALLOC, N, 0, 0);
  If S <> 0 Then
    For I := 0 To N - 1 Do
    Begin
      SelBlk[((S Shr 3) And $1FFF) + I] := 0;
      SelBase[((S Shr 3) And $1FFF) + I] := 0;
    End;
  NewSels := S;
End;

Procedure FreeSels(S, N : LongInt);
Var I : LongInt;
Begin
  If S = 0 Then Exit;
  For I := 0 To N - 1 Do
  Begin
    SelBlk[((S Shr 3) And $1FFF) + I] := 0;
    SelBase[((S Shr 3) And $1FFF) + I] := 0;
  End;
  Dummy := KTask(KT_SELFREE, S, N, 0);
End;

{ place libre dans l'arene (premier trou assez grand) ; -1 si aucune }
Function ArFind(Size : LongInt) : LongInt;
Var I, P, B : LongInt;
Begin
  P := ArBase;
  For I := 0 To BlkN - 1 Do
  Begin
    B := BlkOrd[I];
    If BlkBase[B] - P >= Size Then
    Begin
      ArFind := P;
      Exit;
    End;
    P := BlkBase[B] + ((BlkSize[B] + 15) And Not 15);
  End;
  If ArEnd - P >= Size Then ArFind := P Else ArFind := -1;
End;

Procedure OrdInsert(B : LongInt);
Var I, J : LongInt;
Begin
  I := 0;
  While (I < BlkN) And (BlkBase[BlkOrd[I]] < BlkBase[B]) Do Inc(I);
  For J := BlkN Downto I + 1 Do BlkOrd[J] := BlkOrd[J - 1];
  BlkOrd[I] := B;
  Inc(BlkN);
End;

Procedure OrdRemove(B : LongInt);
Var I, J : LongInt;
Begin
  For I := 0 To BlkN - 1 Do
    If BlkOrd[I] = B Then
    Begin
      For J := I To BlkN - 2 Do BlkOrd[J] := BlkOrd[J + 1];
      Dec(BlkN);
      Exit;
    End;
End;

{ descripteurs d'un bloc (un par tranche de 64 Ko) }
Procedure BlkSetDesc(B : LongInt);
Var I, Sz, Acc : LongInt;
Begin
  If BlkKind[B] = BK_CODE Then Acc := $FA Else Acc := $F2;
  For I := 0 To BlkNSel[B] - 1 Do
  Begin
    Sz := BlkSize[B] - I * 65536;
    If Sz > 65536 Then Sz := 65536;
    If Sz < 1 Then Sz := 1;
    SelDesc(BlkSel[B] + I * 8, BlkBase[B] + I * 65536, Sz - 1, Acc);
    SelBlk[((BlkSel[B] Shr 3) And $1FFF) + I] := B + 1;
  End;
End;

Function BlkOfSel(Sel : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := (Sel Shr 3) And $1FFF;
  If ((Sel And 4) = 0) Or (I = 0) Then BlkOfSel := -1
  Else BlkOfSel := SelBlk[I] - 1;
End;

Var
  GCurOwner : LongInt;     { tache proprietaire des nouveaux blocs }

{ nouveau bloc global ; rend son selecteur (0 si plus de memoire) }
Function GAlloc(Flags, Size, Kind : LongInt) : LongInt;
Var B, I, A, N, S : LongInt;
Begin
  GAlloc := 0;
  If Size <= 0 Then Size := 16;
  If Size > 1024 * 1024 Then Exit;
  Size := (Size + 15) And Not 15;
  B := -1;
  For I := 0 To MaxBlk - 1 Do
    If (B < 0) And Not BlkUsed[I] Then B := I;
  If B < 0 Then Exit;
  A := ArFind(Size);
  If A < 0 Then
  Begin
    Log('GlobalAlloc : arene pleine (' + IStr(Size) + ')');
    Exit;
  End;
  N := (Size + 65535) Div 65536;
  S := NewSels(N);
  If S = 0 Then Exit;
  BlkUsed[B] := True;
  BlkBase[B] := A; BlkSize[B] := Size; BlkSel[B] := S; BlkNSel[B] := N;
  BlkFlags[B] := Flags; BlkLock[B] := 0; BlkOwner[B] := GCurOwner; BlkKind[B] := Kind;
  OrdInsert(B);
  ArenaUsed := ArenaUsed + Size;
  MemFill(A, Size, 0);
  BlkSetDesc(B);
  GAlloc := S;
End;

Procedure GFree(Sel : LongInt);
Var B : LongInt;
Begin
  B := BlkOfSel(Sel);
  If B < 0 Then Exit;
  OrdRemove(B);
  FreeSels(BlkSel[B], BlkNSel[B]);
  ArenaUsed := ArenaUsed - BlkSize[B];
  BlkUsed[B] := False;
End;

{ nouvelle taille ; garde le selecteur ; rend 0 si impossible }
Function GReAlloc(Sel, Size, Flags : LongInt) : LongInt;
Var B, A, N, S, Old, I, Lim : LongInt;
Begin
  GReAlloc := 0;
  B := BlkOfSel(Sel);
  If B < 0 Then Exit;
  If Size <= 0 Then Size := 16;
  Size := (Size + 15) And Not 15;
  If Size > 1024 * 1024 Then Exit;
  Old := BlkSize[B];
  N := (Size + 65535) Div 65536;
  If N > BlkNSel[B] Then
  Begin
    { plus de selecteurs : en prendre de nouveaux consecutifs }
    S := NewSels(N);
    If S = 0 Then Exit;
    FreeSels(BlkSel[B], BlkNSel[B]);
    BlkSel[B] := S;
    BlkNSel[B] := N;
  End;
  If Size <= Old Then
  Begin
    BlkSize[B] := Size;
    ArenaUsed := ArenaUsed - Old + Size;
    BlkSetDesc(B);
    GReAlloc := BlkSel[B];
    Exit;
  End;
  { place apres le bloc ? }
  Lim := ArEnd;
  For I := 0 To BlkN - 1 Do
    If (BlkBase[BlkOrd[I]] > BlkBase[B]) And (BlkBase[BlkOrd[I]] < Lim) Then Lim := BlkBase[BlkOrd[I]];
  If BlkBase[B] + Size <= Lim Then
  Begin
    MemFill(BlkBase[B] + Old, Size - Old, 0);
    BlkSize[B] := Size;
  End
  Else
  Begin
    OrdRemove(B);
    A := ArFind(Size);
    If A < 0 Then
    Begin
      OrdInsert(B);
      Log('GlobalReAlloc : arene pleine (' + IStr(Size) + ')');
      Exit;
    End;
    MemCopy(BlkBase[B], A, Old);
    MemFill(A + Old, Size - Old, 0);
    BlkBase[B] := A;
    BlkSize[B] := Size;
    OrdInsert(B);
  End;
  ArenaUsed := ArenaUsed - Old + Size;
  BlkSetDesc(B);
  GReAlloc := BlkSel[B];
End;

Function GSize(Sel : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := BlkOfSel(Sel);
  If B < 0 Then GSize := 0 Else GSize := BlkSize[B] - ((Sel - BlkSel[B]) Div 8) * 65536;
End;

{ selecteur alias (code <-> donnees) a la meme base : petit bloc sans
  memoire propre }
Function AliasSel(Sel, Acc : LongInt) : LongInt;
Var S, I : LongInt;
Begin
  AliasSel := 0;
  I := (Sel Shr 3) And $1FFF;
  If SelBase[I] = 0 Then Exit;
  S := NewSels(1);
  If S = 0 Then Exit;
  SelDesc(S, SelBase[I], SelLimit[I], Acc);
  AliasSel := S;
End;

Procedure MemInit;
Begin
  ArBase := (LongInt(@Arena) + 15) And Not 15;
  ArEnd := ArBase + ArenaSize;
  BlkN := 0;
  ArenaUsed := 0;
End;

{ ---- tas local (LocalAlloc) dans un segment de donnees ----
  En-tete a l'offset du mot 6 du segment (pLocalHeap) : +0 'LH',
  +2 debut, +4 fin. Bloc : mot taille (en-tete compris, pair), mot
  etat (0 libre, 1 occupe), puis les donnees ; le handle local est
  l'offset des donnees. }

Function LHeap(Seg : LongInt) : LongInt;
Var A, H : LongInt;
Begin
  LHeap := 0;
  A := SegLin(Seg, 0);
  If A = 0 Then Exit;
  H := RdW(A + 6);
  If (H = 0) Or (H > SelLimit[(Seg Shr 3) And $1FFF]) Then Exit;
  If RdW(A + H) <> $484C Then Exit;
  LHeap := A + H;
End;

Function LInit(Seg, Start, Stop : LongInt) : LongInt;
Var A, H : LongInt;
Begin
  LInit := 0;
  A := SegLin(Seg, 0);
  If A = 0 Then Exit;
  If Stop > SelLimit[(Seg Shr 3) And $1FFF] Then Stop := SelLimit[(Seg Shr 3) And $1FFF] And $FFFE;
  Start := (Start + 1) And $FFFE;
  Stop := Stop And $FFFE;
  If Stop - Start < 32 Then Exit;
  H := Start;
  WrW(A + H, $484C);
  WrW(A + H + 2, H + 8);
  WrW(A + H + 4, Stop);
  WrW(A + H + 6, 0);
  WrW(A + 6, H);
  { un seul bloc libre }
  WrW(A + H + 8, Stop - (H + 8));
  WrW(A + H + 10, 0);
  LInit := 1;
End;

Function LAlloc(Seg, Flags, Size : LongInt) : LongInt;
Var A, H, P, Stop, Sz, Need : LongInt;
Begin
  LAlloc := 0;
  H := LHeap(Seg);
  If H = 0 Then Exit;
  A := SegLin(Seg, 0);
  If Size < 0 Then Exit;
  Need := (Size + 4 + 1) And $FFFE;
  If Need < 8 Then Need := 8;
  P := RdW(H + 2);
  Stop := RdW(H + 4);
  While P + 4 <= Stop Do
  Begin
    Sz := RdW(A + P);
    If Sz < 4 Then Exit;
    If RdW(A + P + 2) = 0 Then
    Begin
      { fusion avec les libres suivants }
      While (P + Sz + 4 <= Stop) And (RdW(A + P + Sz + 2) = 0) And (RdW(A + P + Sz) >= 4) Do
      Begin
        Sz := Sz + RdW(A + P + Sz);
        WrW(A + P, Sz);
      End;
      If Sz >= Need Then
      Begin
        If Sz - Need >= 8 Then
        Begin
          WrW(A + P + Need, Sz - Need);
          WrW(A + P + Need + 2, 0);
          WrW(A + P, Need);
        End;
        WrW(A + P + 2, 1);
        If (Flags And $40) <> 0 Then MemFill(A + P + 4, RdW(A + P) - 4, 0);
        LAlloc := P + 4;
        Exit;
      End;
    End;
    P := P + Sz;
  End;
End;

Function LFree(Seg, Hd : LongInt) : LongInt;
Var A, H : LongInt;
Begin
  LFree := Hd;
  H := LHeap(Seg);
  If (H = 0) Or (Hd < 4) Then Exit;
  A := SegLin(Seg, 0);
  If RdW(A + Hd - 2) <> 1 Then Exit;
  WrW(A + Hd - 2, 0);
  LFree := 0;
End;

Function LSize(Seg, Hd : LongInt) : LongInt;
Var A : LongInt;
Begin
  LSize := 0;
  If (LHeap(Seg) = 0) Or (Hd < 4) Then Exit;
  A := SegLin(Seg, 0);
  LSize := RdW(A + Hd - 4) - 4;
End;

Function LReAlloc(Seg, Hd, Size, Flags : LongInt) : LongInt;
Var A, Old, N : LongInt;
Begin
  LReAlloc := 0;
  If Hd = 0 Then
  Begin
    LReAlloc := LAlloc(Seg, Flags, Size);
    Exit;
  End;
  A := SegLin(Seg, 0);
  If A = 0 Then Exit;
  Old := LSize(Seg, Hd);
  If Size <= Old Then
  Begin
    LReAlloc := Hd;
    Exit;
  End;
  N := LAlloc(Seg, Flags And $40, Size);
  If N = 0 Then Exit;
  MemCopy(A + Hd, A + N, Old);
  Dummy := LFree(Seg, Hd);
  LReAlloc := N;
End;

{ place libre totale (LocalCompact) }
Function LFreeSpace(Seg : LongInt) : LongInt;
Var A, H, P, Stop, Sz, T : LongInt;
Begin
  LFreeSpace := 0;
  H := LHeap(Seg);
  If H = 0 Then Exit;
  A := SegLin(Seg, 0);
  P := RdW(H + 2); Stop := RdW(H + 4); T := 0;
  While P + 4 <= Stop Do
  Begin
    Sz := RdW(A + P);
    If Sz < 4 Then Break;
    If RdW(A + P + 2) = 0 Then If Sz - 4 > T Then T := Sz - 4;
    P := P + Sz;
  End;
  LFreeSpace := T;
End;

{ ==================================================================== }
{ Partie 3 - Modules NE : segments, corrections, importations          }
{ ==================================================================== }

{ Un module est un EXE ou une DLL de Windows charge depuis son fichier,
  ou un module integre (KERNEL, USER, GDI... : des fonctions Pascal de
  ce programme). Chaque lancement d'un EXE charge un nouveau module (une
  nouvelle instance a son propre code et son DGROUP : hPrevInstance vaut
  toujours 0, ce que Windows 3.1 accepte). Les fonctions importees d'un
  module integre pointent sur une souche 16 bits du segment des souches :

    PUSH DWORD numero ; CALL FAR porte:0 ; RETF taille

  qui entre dans ApiEntry (partie 4) par la porte d'appel du noyau. }

Const
  MaxMod = 48;
  MaxSegs = 640;
  NBuiltin = 14;
  BuiltinNames : Array[0..NBuiltin - 1] Of String[8] = ('KERNEL', 'USER', 'GDI', 'KEYBOARD', 'SOUND', 'SYSTEM',
    'WIN87EM', 'COMMDLG', 'SHELL', 'TOOLHELP', 'VER', 'LZEXPAND', 'MMSYSTEM', 'DISPLAY');
  BuiltinLetters : String[14] = 'KUGBSYECHTVLMD';
  MaxThunk = 4000;
  NativeBase = $C00;          { souches des procedures natives (controles) }

Var
  ModUsed : Array[0..MaxMod - 1] Of Boolean;
  ModName : Array[0..MaxMod - 1] Of String[12];
  ModPath : Array[0..MaxMod - 1] Of String[79];
  ModFile, ModSize, ModNe : Array[0..MaxMod - 1] Of LongInt;
  ModDll : Array[0..MaxMod - 1] Of Boolean;
  ModBuiltin : Array[0..MaxMod - 1] Of LongInt;     { -1 ou indice du module integre }
  ModNSeg, ModSeg0, ModDGroup, ModHandle, ModRef : Array[0..MaxMod - 1] Of LongInt;
  ModInitDone : Array[0..MaxMod - 1] Of Boolean;
  ModDeps : Array[0..MaxMod - 1, 0..15] Of SmallInt;
  ModNDeps : Array[0..MaxMod - 1] Of LongInt;
  ModTask : Array[0..MaxMod - 1] Of LongInt;        { tache d'un EXE }
  ModStackTop, ModHeap : Array[0..MaxMod - 1] Of LongInt;
  MSegSel : Array[0..MaxSegs - 1] Of LongInt;
  MSegUsed : LongInt;
  ThunkSel, ThunkSel2 : LongInt;   { segment des souches (code) et son alias de donnees }
  ThunkN : LongInt;
  ThkMod, ThkOrd, ThkArgs : Array[0..MaxThunk - 1] Of SmallInt;
  ThkOf : Array[0..NBuiltin * 1024 - 1] Of SmallInt;
  SigOf : Array[0..NBuiltin * 1024 - 1] Of SmallInt;
  ApiGate, RetGate : LongInt;
  RetThunk : LongInt;              { adresse 16:16 de la souche de retour des rappels }
  UnkThunk : LongInt;              { fonction inconnue : rend 0 }
  NeErr : String;

{ ---- table des signatures (modules integres) ----
  W16SigCode : module (indice dans BuiltinLetters) shl 24, ordinal shl 8,
  octets d'arguments (97 variable, 98 non ecrite, 99 constante : la
  valeur suit '=' dans le nom) ; les noms sont dans W16SigPack, separes
  par '|' (meme ordre). }

Var
  SigNm : Array[0..W16SigN - 1] Of LongInt;   { paquet shl 16, debut shl 8, longueur }

Function SigName(I : LongInt) : String;
Begin
  If (I < 0) Or (I >= W16SigN) Then SigName := '?'
  Else SigName := Copy(W16SigPack[SigNm[I] Shr 16], (SigNm[I] Shr 8) And $FF, SigNm[I] And $FF);
End;

Procedure SigInit;
Var I, M, O, P, K, St : LongInt;
Begin
  For I := 0 To NBuiltin * 1024 - 1 Do
  Begin
    SigOf[I] := -1;
    ThkOf[I] := 0;
  End;
  P := 0; K := 1;
  For I := 0 To W16SigN - 1 Do
  Begin
    St := K;
    While (P < W16SigPackN) And (K <= Length(W16SigPack[P])) And (W16SigPack[P][K] <> '|') Do Inc(K);
    SigNm[I] := (P Shl 16) Or (St Shl 8) Or (K - St);
    Inc(K);
    If (P < W16SigPackN) And (K > Length(W16SigPack[P])) Then
    Begin
      Inc(P);
      K := 1;
    End;
    M := (W16SigCode[I] Shr 24) And $FF;
    O := (W16SigCode[I] Shr 8) And $FFFF;
    If (M < NBuiltin) And (O < 1024) Then SigOf[M * 1024 + O] := I;
  End;
End;

Function SigArgs(I : LongInt) : LongInt;
Var N : LongInt;
Begin
  If I < 0 Then
  Begin
    SigArgs := 0;
    Exit;
  End;
  N := W16SigCode[I] And $FF;
  If N >= 90 Then N := 0;
  SigArgs := N;
End;

{ valeur d'une constante (__AHINCR...) : -1 si ce n'en est pas une }
Function SigEquate(I : LongInt) : LongInt;
Var S : String; K : LongInt;
Begin
  SigEquate := -1;
  If I < 0 Then Exit;
  If (W16SigCode[I] And $FF) <> 99 Then Exit;
  S := SigName(I);
  K := Pos('=', S);
  If K = 0 Then Exit;
  S := Copy(S, K + 1, 20);
  If Copy(S, 1, 2) = '0x' Then
  Begin
    K := 0;
    S := Copy(S, 3, 20);
    While Length(S) > 0 Do
    Begin
      If S[1] In ['0'..'9'] Then K := K * 16 + Ord(S[1]) - 48
      Else If UpCase(S[1]) In ['A'..'F'] Then K := K * 16 + Ord(UpCase(S[1])) - 55;
      S := Copy(S, 2, 20);
    End;
    SigEquate := K;
  End
  Else SigEquate := ValInt(S, 0);
End;

{ ordinal d'une fonction d'un module integre par son nom }
Function SigByName(M : LongInt; N : String) : LongInt;
Var I : LongInt;
Begin
  SigByName := -1;
  N := Copy(UpStr(N), 1, 24);
  For I := 0 To W16SigN - 1 Do
    If ((W16SigCode[I] Shr 24) = M) And (UpStr(SigName(I)) = N) Then
    Begin
      SigByName := (W16SigCode[I] Shr 8) And $FFFF;
      Exit;
    End;
End;

{ souche d'une fonction integree : adresse 16:16 }
Function ThunkAt(Slot : LongInt) : LongInt;
Begin
  ThunkAt := ((ThunkSel + (Slot Div 4096) * 8) Shl 16) Or ((Slot Mod 4096) * 16);
End;

Procedure ThunkWrite(Slot, Idx, ArgB : LongInt);
Var A : LongInt;
Begin
  A := SelBase[(ThunkSel Shr 3) And $1FFF] + Slot * 16;
  WrB(A, $66); WrB(A + 1, $68); WrL(A + 2, Idx);       { push dword idx }
  WrB(A + 6, $9A); WrW(A + 7, 0); WrW(A + 9, ApiGate);  { call far porte:0 (retire le numero) }
  If ArgB = 0 Then WrB(A + 11, $CB)
  Else
  Begin
    WrB(A + 11, $CA); WrW(A + 12, ArgB);               { retf n }
  End;
End;

Function BuiltinThunk(M, O : LongInt) : LongInt;
Var K, S, I : LongInt;
Begin
  K := M * 1024 + O;
  If (O < 0) Or (O > 1023) Then
  Begin
    BuiltinThunk := UnkThunk;
    Exit;
  End;
  If ThkOf[K] = 0 Then
  Begin
    If ThunkN >= NativeBase Then
    Begin
      BuiltinThunk := UnkThunk;
      Exit;
    End;
    S := ThunkN;
    Inc(ThunkN);
    I := SigOf[K];
    ThkMod[S] := M; ThkOrd[S] := O; ThkArgs[S] := SigArgs(I);
    ThunkWrite(S, S, ThkArgs[S]);
    ThkOf[K] := S;
  End;
  BuiltinThunk := ThunkAt(ThkOf[K]);
End;

Procedure ThunkInit;
Var A, G : LongInt;
Begin
  ThunkSel := GAlloc(0, 65536, BK_CODE);
  A := SelBase[(ThunkSel Shr 3) And $1FFF];
  { souche 0 : fonction inconnue (rend 0) ; souche 1 : retour des rappels }
  ThunkN := 2;
  ThkMod[0] := -1; ThkOrd[0] := 0; ThkArgs[0] := 0;
  ThunkWrite(0, 0, 0);
  UnkThunk := ThunkAt(0);
  WrB(A + 16, $9A); WrW(A + 17, 0); WrW(A + 19, RetGate);  { call far porte_retour:0 }
  WrB(A + 21, $F4);
  RetThunk := ThunkAt(1);
  G := 0;
End;

{ ---- modules ---- }

Function FindModule(N : String) : LongInt;
Var I : LongInt;
Begin
  FindModule := -1;
  N := UpStr(N);
  For I := 0 To MaxMod - 1 Do
    If ModUsed[I] And ModDll[I] And (ModName[I] = N) Then
    Begin
      FindModule := I;
      Exit;
    End;
End;

Function ModOfHandle(H : LongInt) : LongInt;
Var I, J : LongInt;
Begin
  ModOfHandle := -1;
  H := H And $FFFF;
  If H = 0 Then Exit;
  For I := 0 To MaxMod - 1 Do
    If ModUsed[I] Then
    Begin
      If (ModHandle[I] = H) Or (ModDGroup[I] = H) Then
      Begin
        ModOfHandle := I;
        Exit;
      End;
      For J := 0 To ModNSeg[I] - 1 Do
        If MSegSel[ModSeg0[I] + J] = H Then
        Begin
          ModOfHandle := I;
          Exit;
        End;
    End;
End;

Function NeW(M, Ofs : LongInt) : LongInt;
Begin
  NeW := RdW(ModFile[M] + ModNe[M] + Ofs);
End;

Function NeB(M, Ofs : LongInt) : LongInt;
Begin
  NeB := RdB(ModFile[M] + ModNe[M] + Ofs);
End;

{ chaine prefixee par sa longueur }
Function PStrAt(A : LongInt) : String;
Var S : String; N, I : LongInt;
Begin
  N := RdB(A);
  S := '';
  For I := 1 To N Do S := S + Chr(RdB(A + I));
  PStrAt := S;
End;

{ point d'entree d'un ordinal : seg (1..n) shl 16 or offset ; 0 si absent }
Function NeEntry(M, O : LongInt) : LongInt;
Var A, Stop, N, T, I, K : LongInt;
Begin
  NeEntry := 0;
  If (M < 0) Or (ModBuiltin[M] >= 0) Then Exit;
  A := ModFile[M] + ModNe[M] + NeW(M, 4);
  Stop := A + NeW(M, 6);
  K := 1;
  While A < Stop Do
  Begin
    N := RdB(A);
    If N = 0 Then Exit;
    T := RdB(A + 1);
    A := A + 2;
    If T = 0 Then K := K + N
    Else
    Begin
      For I := 0 To N - 1 Do
      Begin
        If K = O Then
        Begin
          If T = $FF Then NeEntry := (RdB(A + 3) Shl 16) Or RdW(A + 4)
          Else NeEntry := (T Shl 16) Or RdW(A + 1);
          Exit;
        End;
        Inc(K);
        If T = $FF Then A := A + 6 Else A := A + 3;
      End;
    End;
  End;
End;

{ adresse 16:16 d'un point d'entree }
Function EntryFar(M, O : LongInt) : LongInt;
Var E, S : LongInt;
Begin
  EntryFar := 0;
  E := NeEntry(M, O);
  If E = 0 Then Exit;
  S := (E Shr 16) And $FF;
  If (S < 1) Or (S > ModNSeg[M]) Then Exit;
  EntryFar := (MSegSel[ModSeg0[M] + S - 1] Shl 16) Or (E And $FFFF);
End;

{ ordinal d'un nom exporte (tables des noms residents et non residents) }
Function NeOrdByName(M : LongInt; N : String) : LongInt;
Var A, L, I : LongInt; S : String;
Begin
  NeOrdByName := -1;
  N := UpStr(N);
  For I := 0 To 1 Do
  Begin
    If I = 0 Then A := ModFile[M] + ModNe[M] + NeW(M, $26)
    Else
    Begin
      A := RdL(ModFile[M] + ModNe[M] + $2C);
      If (A <= 0) Or (A >= ModSize[M]) Then Exit;
      A := ModFile[M] + A;
    End;
    A := A + RdB(A) + 3;          { le premier nom est celui du module }
    While RdB(A) <> 0 Do
    Begin
      L := RdB(A);
      S := PStrAt(A);
      If UpStr(S) = N Then
      Begin
        NeOrdByName := RdW(A + L + 1);
        Exit;
      End;
      A := A + L + 3;
    End;
  End;
End;

Function ProcAddr(M : LongInt; Name : String; Ord_ : LongInt) : LongInt;
Var O, B : LongInt;
Begin
  ProcAddr := 0;
  If (M < 0) Or Not ModUsed[M] Then Exit;
  B := ModBuiltin[M];
  If B >= 0 Then
  Begin
    If Name <> '' Then O := SigByName(B, Name) Else O := Ord_;
    If O < 0 Then Exit;
    If SigOf[B * 1024 + O] < 0 Then Exit;
    ProcAddr := BuiltinThunk(B, O);
    Exit;
  End;
  If Name <> '' Then O := NeOrdByName(M, Name) Else O := Ord_;
  If O <= 0 Then Exit;
  ProcAddr := EntryFar(M, O);
End;

Function LoadModule16(Path : String; IsExe : Boolean) : LongInt; Forward;
Function FindDllFile(N, ExeDir : String) : String; Forward;

{ module importe numero K (1..n) de M : indice de module (charge au besoin) }
Function ImportModule(M, K : LongInt; Var Name : String) : LongInt;
Var A, I, R : LongInt; P : String;
Begin
  ImportModule := -1;
  A := ModFile[M] + ModNe[M];
  Name := UpStr(PStrAt(A + RdW(A + $2A) + RdW(A + RdW(A + $28) + (K - 1) * 2)));
  R := FindModule(Name);
  If R < 0 Then
    For I := 0 To NBuiltin - 1 Do
      If BuiltinNames[I] = Name Then R := FindModule(Name);
  If R < 0 Then
  Begin
    P := FindDllFile(Name, DirName(ModPath[M]));
    If P <> '' Then R := LoadModule16(P, False);
  End;
  If R >= 0 Then
  Begin
    If ModNDeps[M] < 16 Then
    Begin
      ModDeps[M, ModNDeps[M]] := R;
      Inc(ModNDeps[M]);
    End;
  End;
  ImportModule := R;
End;

Function NewModule : LongInt;
Var I : LongInt;
Begin
  NewModule := -1;
  For I := 0 To MaxMod - 1 Do
    If Not ModUsed[I] Then
    Begin
      ModUsed[I] := True;
      ModName[I] := ''; ModPath[I] := ''; ModFile[I] := 0; ModSize[I] := 0; ModNe[I] := 0;
      ModDll[I] := True; ModBuiltin[I] := -1; ModNSeg[I] := 0; ModSeg0[I] := 0;
      ModDGroup[I] := 0; ModHandle[I] := 0; ModRef[I] := 1; ModInitDone[I] := False;
      ModNDeps[I] := 0; ModTask[I] := -1; ModStackTop[I] := 0; ModHeap[I] := 0;
      NewModule := I;
      Exit;
    End;
End;

Procedure BuiltinModules;
Var I, M, A : LongInt;
Begin
  For I := 0 To NBuiltin - 1 Do
  Begin
    M := NewModule;
    ModName[M] := BuiltinNames[I];
    ModPath[M] := 'C:\WINOS2\SYSTEM\' + BuiltinNames[I] + '.EXE';
    ModBuiltin[M] := I;
    ModInitDone[M] := True;
    ModRef[M] := 1000;
    ModHandle[M] := GAlloc(0, 64, BK_DATA);
    A := SegLin(ModHandle[M], 0);
    WrW(A, $454E);                 { 'NE' }
    ModDGroup[M] := ModHandle[M];
  End;
End;

{ corrections (relocations) d'un segment }
Function NeFixSeg(M, Si, SegA, FilePos : LongInt) : Boolean;
Var N, I, R, SrcT, Fl, Ofs, T1, T2, Tgt, Mi, P, Nxt, Guard, Add, Ent : LongInt;
    Nm : String; MN : String;
Begin
  NeFixSeg := True;
  N := RdW(FilePos);
  R := FilePos + 2;
  For I := 0 To N - 1 Do
  Begin
    SrcT := RdB(R); Fl := RdB(R + 1); Ofs := RdW(R + 2);
    T1 := RdW(R + 4); T2 := RdW(R + 6);
    R := R + 8;
    Tgt := 0;
    Case Fl And 3 Of
      0 : Begin
            If (T1 And $FF) = $FF Then Tgt := EntryFar(M, T2)
            Else If ((T1 And $FF) >= 1) And ((T1 And $FF) <= ModNSeg[M]) Then
              Tgt := (MSegSel[ModSeg0[M] + (T1 And $FF) - 1] Shl 16) Or T2;
          End;
      1, 2 :
          Begin
            Mi := ImportModule(M, T1, MN);
            Nm := '';
            If (Fl And 3) = 2 Then Nm := PStrAt(ModFile[M] + ModNe[M] + NeW(M, $2A) + T2);
            If Mi >= 0 Then
            Begin
              If (ModBuiltin[Mi] >= 0) And (Nm = '') Then
              Begin
                Ent := SigEquate(SigOf[ModBuiltin[Mi] * 1024 + T2]);
                If Ent >= 0 Then Tgt := Ent Or LongInt($80000000)
                Else Tgt := ProcAddr(Mi, '', T2);
              End
              Else Tgt := ProcAddr(Mi, Nm, T2);
            End;
            If Tgt = 0 Then
            Begin
              If Nm = '' Then Nm := IStr(T2);
              Log('Importation absente : ' + MN + '.' + Nm + ' (' + ModName[M] + ')');
              If Mi < 0 Then NeErr := 'Module ' + MN + ' introuvable';
              Tgt := UnkThunk;
            End;
          End;
      3 : Continue;     { OSFIXUP (virgule flottante) : INT 34h-3Dh traites a l'execution }
    End;
    Add := Fl And 4;
    If (Tgt And LongInt($80000000)) <> 0 Then
    Begin
      { constante : se place comme un offset (ou un selecteur) }
      Tgt := Tgt And $FFFF;
      Tgt := (Tgt Shl 16) Or Tgt;
    End;
    P := Ofs;
    Guard := 0;
    Repeat
      If P + 4 > 65536 Then Break;
      Nxt := RdW(SegA + P);
      Case SrcT Of
        0 : WrB(SegA + P, Tgt);
        2 : If Add <> 0 Then WrW(SegA + P, RdW(SegA + P) + (Tgt Shr 16)) Else WrW(SegA + P, Tgt Shr 16);
        3 : If Add <> 0 Then
            Begin
              WrW(SegA + P, RdW(SegA + P) + (Tgt And $FFFF));
              WrW(SegA + P + 2, RdW(SegA + P + 2) + (Tgt Shr 16));
            End
            Else
            Begin
              WrW(SegA + P, Tgt And $FFFF);
              WrW(SegA + P + 2, Tgt Shr 16);
            End;
        5 : If Add <> 0 Then WrW(SegA + P, RdW(SegA + P) + (Tgt And $FFFF)) Else WrW(SegA + P, Tgt And $FFFF);
        11 : Begin
               WrL(SegA + P, Tgt And $FFFF);
               WrW(SegA + P + 4, Tgt Shr 16);
             End;
        13 : WrL(SegA + P, Tgt And $FFFF);
      End;
      If Add <> 0 Then Break;
      If (SrcT <> 2) And (SrcT <> 3) And (SrcT <> 5) Then Break;
      P := Nxt;
      Inc(Guard);
    Until (P = $FFFF) Or (Guard > 8192);
  End;
End;

{ trouver un fichier DLL : repertoire de l'EXE, C:\WINOS2, C:\WINOS2\SYSTEM, C:\ }
Function FindDllFile(N, ExeDir : String) : String;
Var S : String; I : LongInt;
Begin
  FindDllFile := '';
  If Pos('.', N) = 0 Then N := N + '.DLL';
  For I := 0 To 4 Do
  Begin
    Case I Of
      0 : S := ExeDir;
      1 : S := 'C:\WINOS2\';
      2 : S := 'C:\WINOS2\SYSTEM\';
      3 : S := 'C:\';
    Else
      S := 'D:\WINOS2\';
    End;
    If (S <> '') And FileExistsZ(S + N) Then
    Begin
      FindDllFile := S + N;
      Exit;
    End;
    If (S <> '') And (Pos('.DLL', N) > 0) And FileExistsZ(S + Copy(N, 1, Pos('.', N)) + 'EXE') Then
    Begin
      FindDllFile := S + Copy(N, 1, Pos('.', N)) + 'EXE';
      Exit;
    End;
  End;
End;

{ patch des prologues des fonctions exportees }
Procedure NePatchExports(M : LongInt);
Var A, Stop, N, T, I, Fl, S, O, C, K : LongInt;
Begin
  A := ModFile[M] + ModNe[M] + NeW(M, 4);
  Stop := A + NeW(M, 6);
  K := 1;
  While A < Stop Do
  Begin
    N := RdB(A);
    If N = 0 Then Exit;
    T := RdB(A + 1);
    A := A + 2;
    If T = 0 Then K := K + N
    Else
      For I := 0 To N - 1 Do
      Begin
        Fl := RdB(A);
        If T = $FF Then
        Begin
          S := RdB(A + 3); O := RdW(A + 4); A := A + 6;
        End
        Else
        Begin
          S := T; O := RdW(A + 1); A := A + 3;
        End;
        Inc(K);
        If ((Fl And 1) <> 0) And (S >= 1) And (S <= ModNSeg[M]) Then
        Begin
          C := SegLin(MSegSel[ModSeg0[M] + S - 1], O);
          If (C <> 0) And (O + 3 <= SelLimit[(MSegSel[ModSeg0[M] + S - 1] Shr 3) And $1FFF]) Then
            If ((RdB(C) = $1E) And (RdB(C + 1) = $58) And (RdB(C + 2) = $90)) Or
               ((RdB(C) = $8C) And (RdB(C + 1) = $D8) And (RdB(C + 2) = $90)) Then
            Begin
              If ModDll[M] And (ModDGroup[M] <> 0) Then
              Begin
                WrB(C, $B8); WrW(C + 1, ModDGroup[M]);
              End
              Else
              Begin
                WrB(C, $90); WrB(C + 1, $90); WrB(C + 2, $90);
              End;
            End;
        End;
      End;
  End;
End;

Procedure UnloadModule(M : LongInt);
Var I : LongInt;
Begin
  If (M < 0) Or Not ModUsed[M] Or (ModBuiltin[M] >= 0) Then Exit;
  Dec(ModRef[M]);
  If ModRef[M] > 0 Then Exit;
  For I := 0 To ModNSeg[M] - 1 Do
    If MSegSel[ModSeg0[M] + I] <> 0 Then GFree(MSegSel[ModSeg0[M] + I]);
  If ModHandle[M] <> 0 Then GFree(ModHandle[M]);
  If ModFile[M] <> 0 Then FreeMem(Pointer(ModFile[M]), ModSize[M] + 16);
  ModUsed[M] := False;
  For I := 0 To ModNDeps[M] - 1 Do UnloadModule(ModDeps[M, I]);
End;

{ charger un EXE ou une DLL ; rend l'indice du module, -1 si erreur (NeErr) }
Function LoadModule16(Path : String; IsExe : Boolean) : LongInt;
Var M, F, Sz, Ne, I, NSeg, St, A, Shift, Off, Len, Fl, MinA, Sel, Kind, Ds, Need, Stk, Hp : LongInt;
    S : String;
Begin
  LoadModule16 := -1;
  NeErr := '';
  If Not IsExe Then
  Begin
    S := UpStr(NoExt(BaseName(Path)));
    M := FindModule(S);
    If M >= 0 Then
    Begin
      Inc(ModRef[M]);
      LoadModule16 := M;
      Exit;
    End;
  End;
  F := ReadFileAll(Path, Sz);
  If F = 0 Then
  Begin
    NeErr := 'Fichier introuvable : ' + Path;
    Exit;
  End;
  If (RdW(F) <> $5A4D) Or (RdL(F + $3C) + 64 > Sz) Or (RdW(F + RdL(F + $3C)) <> $454E) Then
  Begin
    NeErr := Path + ' n''est pas un programme Windows (NE)';
    FreeMem(Pointer(F), Sz + 16);
    Exit;
  End;
  M := NewModule;
  If M < 0 Then
  Begin
    NeErr := 'Trop de modules';
    FreeMem(Pointer(F), Sz + 16);
    Exit;
  End;
  Ne := RdL(F + $3C);
  ModFile[M] := F; ModSize[M] := Sz; ModNe[M] := Ne;
  ModPath[M] := UpStr(Path);
  ModName[M] := UpStr(PStrAt(F + Ne + NeW(M, $26)));
  ModDll[M] := (NeW(M, $0C) And $8000) <> 0;
  If IsExe Then ModDll[M] := False;
  NSeg := NeW(M, $1C);
  If MSegUsed + NSeg > MaxSegs Then
  Begin
    NeErr := 'Trop de segments';
    ModUsed[M] := False;
    FreeMem(Pointer(F), Sz + 16);
    Exit;
  End;
  ModNSeg[M] := NSeg;
  ModSeg0[M] := MSegUsed;
  MSegUsed := MSegUsed + NSeg;
  Shift := NeW(M, $32);
  If Shift = 0 Then Shift := 9;
  St := F + Ne + NeW(M, $22);
  Ds := NeW(M, $0E);
  { 1 : les segments }
  For I := 0 To NSeg - 1 Do
  Begin
    A := St + I * 8;
    Off := RdW(A) Shl Shift;
    Len := RdW(A + 2);
    Fl := RdW(A + 4);
    MinA := RdW(A + 6);
    If (Len = 0) And (Off <> 0) Then Len := 65536;
    If MinA = 0 Then MinA := 65536;
    If MinA < Len Then MinA := Len;
    If (Fl And 1) <> 0 Then Kind := BK_DATA Else Kind := BK_CODE;
    Need := MinA;
    If (I + 1 = Ds) And ((Fl And 1) <> 0) Then
    Begin
      Stk := NeW(M, $12); Hp := NeW(M, $10);
      If (NeW(M, $1A) = Ds) And (NeW(M, $18) <> 0) Then Need := MinA + Hp + 4096
      Else Need := MinA + Stk + Hp + 8192;
      If Need > 65536 Then Need := 65536;
      If (NeW(M, $1A) = Ds) And (NeW(M, $18) = 0) Then ModStackTop[M] := (MinA + Stk) And $FFFE
      Else ModStackTop[M] := NeW(M, $18);
      If ModStackTop[M] > 65534 Then ModStackTop[M] := 65534;
      If ModStackTop[M] = 0 Then ModStackTop[M] := 65534;
      ModHeap[M] := Hp;
    End;
    Sel := GAlloc(0, Need, Kind);
    If Sel = 0 Then
    Begin
      NeErr := 'Memoire insuffisante (segment ' + IStr(I + 1) + ')';
      ModRef[M] := 1;
      UnloadModule(M);
      Exit;
    End;
    MSegSel[ModSeg0[M] + I] := Sel;
    If (Off <> 0) And (Off + Len <= Sz) Then MemCopy(F + Off, SelBase[(Sel Shr 3) And $1FFF], Len);
    If (I + 1 = Ds) And ((Fl And 1) <> 0) Then ModDGroup[M] := Sel;
  End;
  { module (hModule) : copie de l'en-tete NE }
  ModHandle[M] := GAlloc(0, 64, BK_DATA);
  MemCopy(F + Ne, SegLin(ModHandle[M], 0), 64);
  { 2 : les corrections }
  For I := 0 To NSeg - 1 Do
  Begin
    A := St + I * 8;
    Off := RdW(A) Shl Shift;
    Len := RdW(A + 2);
    Fl := RdW(A + 4);
    If (Len = 0) And (Off <> 0) Then Len := 65536;
    If ((Fl And $100) <> 0) And (Off <> 0) And (Off + Len + 2 <= Sz) Then
      If Not NeFixSeg(M, I, SelBase[(MSegSel[ModSeg0[M] + I] Shr 3) And $1FFF], F + Off + Len) Then
      Begin
        ModRef[M] := 1;
        UnloadModule(M);
        Exit;
      End;
  End;
  NePatchExports(M);
  Log('Module ' + ModName[M] + ' charge (' + IStr(NSeg) + ' segments, DGROUP ' + HexN(ModDGroup[M], 4) + ')');
  LoadModule16 := M;
End;

{ ---- ressources ---- }

Const
  RT_CURSOR = 1; RT_BITMAP = 2; RT_ICON = 3; RT_MENU = 4; RT_DIALOG = 5; RT_STRING = 6;
  RT_FONTDIR = 7; RT_FONT = 8; RT_ACCELERATOR = 9; RT_RCDATA = 10;
  RT_GROUP_CURSOR = 12; RT_GROUP_ICON = 14;
  MaxRes = 256;

Var
  ResMod, ResAddr, ResLen, ResType : Array[0..MaxRes - 1] Of LongInt;
  ResN : LongInt;

{ comparer un identificateur de ressource (16:16 ou entier) a une entree }
Function ResIdMatch(M, Tab, Id, Want : LongInt) : Boolean;
Var S : String;
Begin
  ResIdMatch := False;
  If (Want And LongInt($FFFF0000)) = 0 Then
  Begin
    ResIdMatch := ((Id And $8000) <> 0) And ((Id And $7FFF) = (Want And $FFFF));
    Exit;
  End;
  S := FarStr(Want);
  If (Length(S) > 1) And (S[1] = '#') Then
  Begin
    ResIdMatch := ((Id And $8000) <> 0) And ((Id And $7FFF) = ValInt(Copy(S, 2, 10), -1));
    Exit;
  End;
  If (Id And $8000) <> 0 Then Exit;
  ResIdMatch := UpStr(PStrAt(Tab + Id)) = UpStr(S);
End;

{ chercher une ressource : rend son numero (1..) ou 0 ; Want/WantT :
  nom et type (16:16, ou entier dans le mot bas) }
Function FindRes(M, Want, WantT : LongInt) : LongInt;
Var Tab, A, Shift, T, N, I, J : LongInt;
Begin
  FindRes := 0;
  If (M < 0) Or (ModBuiltin[M] >= 0) Or (ModFile[M] = 0) Then Exit;
  If NeW(M, $24) = NeW(M, $26) Then Exit;
  Tab := ModFile[M] + ModNe[M] + NeW(M, $24);
  Shift := RdW(Tab);
  A := Tab + 2;
  While RdW(A) <> 0 Do
  Begin
    T := RdW(A);
    N := RdW(A + 2);
    A := A + 8;
    If ResIdMatch(M, Tab, T, WantT) Then
    Begin
      For I := 0 To N - 1 Do
      Begin
        If ResIdMatch(M, Tab, RdW(A + I * 12 + 6), Want) Then
        Begin
          For J := 0 To ResN - 1 Do
            If (ResMod[J] = M) And (ResAddr[J] = ModFile[M] + (RdW(A + I * 12) Shl Shift)) Then
            Begin
              FindRes := J + 1;
              Exit;
            End;
          If ResN >= MaxRes Then ResN := 0;
          ResMod[ResN] := M;
          ResAddr[ResN] := ModFile[M] + (RdW(A + I * 12) Shl Shift);
          ResLen[ResN] := RdW(A + I * 12 + 2) Shl Shift;
          ResType[ResN] := T;
          Inc(ResN);
          FindRes := ResN;
          Exit;
        End;
      End;
    End;
    A := A + N * 12;
  End;
End;

{ chaine de la table des chaines (RT_STRING : 16 chaines par bloc) }
Function LoadStr(M, Id : LongInt) : String;
Var R, A, I, L : LongInt;
Begin
  LoadStr := '';
  R := FindRes(M, (Id Shr 4) + 1, RT_STRING);
  If R = 0 Then Exit;
  A := ResAddr[R - 1];
  For I := 0 To (Id And 15) - 1 Do
  Begin
    L := RdB(A);
    A := A + L + 1;
  End;
  LoadStr := PStrAt(A);
End;

{ ==================================================================== }
{ Partie 4 - Taches Windows : fils, verrou, appels 16 bits, DOS, fautes }
{ ==================================================================== }

Const
  MaxTask = 24;
  QLen = 96;
  MaxDosH = 48;

Var
  TkUsed : Array[0..MaxTask - 1] Of Boolean;
  TkMod, TkInst, TkPsp, TkEnv, TkTdb, TkTid, TkSS, TkSP, TkOuter, TkCmdShow : Array[0..MaxTask - 1] Of LongInt;
  TkQuit, TkStarted, TkDying : Array[0..MaxTask - 1] Of Boolean;
  TkKill : Array[0..MaxTask - 1] Of Boolean;    { fin demandee par la liste des taches }
  TkQuitCode, TkXSeg, TkXTop, TkDta, TkExitCode, TkErrMode : Array[0..MaxTask - 1] Of LongInt;
  TkCmd : Array[0..MaxTask - 1] Of String[127];
  TkWaitT : Array[0..MaxTask - 1] Of LongInt;
  { file des messages postes de chaque tache }
  QH, QM, QW, QL, QT, QP : Array[0..MaxTask - 1, 0..QLen - 1] Of LongInt;
  QHead, QTail : Array[0..MaxTask - 1] Of LongInt;
  LockV : LongInt;
  CurT : LongInt;
  CArg : Array[0..31] Of LongInt;
  CBX, CCX, CDX, CSI, CDI, CES : LongInt;   { registres du prochain Call16 }
  ApiF : LongInt;                       { cadre de l'appel d'API en cours }
  CurDir : String;
  DosHnd : Array[0..MaxDosH - 1] Of LongInt;    { handle DOS -> handle OS/2 + 1 }
  FindH : Array[0..MaxTask - 1] Of LongInt;
  FindSpec : Array[0..MaxTask - 1] Of String[79];
  TaskCount : LongInt;
  SessionEnd : Boolean;
  DpmiVec : Array[0..255] Of LongInt;

Procedure ApiDispatch(Slot, Ab, F : LongInt); Forward;
Procedure TaskCleanup(T : LongInt); Forward;
Procedure AppError(T : LongInt; Msg : String); Forward;

{ ---- verrou de WIN-OS/2 (une tache Windows a la fois) ---- }

Function MyTask : LongInt;
Var I, Id : LongInt;
Begin
  MyTask := -1;
  Id := KThreadId;
  For I := 0 To MaxTask - 1 Do
    If TkUsed[I] And (TkTid[I] = Id) Then
    Begin
      MyTask := I;
      Exit;
    End;
End;

Procedure W16Lock(T : LongInt);
Begin
  While XchgL(LongInt(@LockV), 1) <> 0 Do Dummy := DosSleep(1);
  CurT := T;
  GCurOwner := T;
End;

Procedure W16Unlock;
Begin
  CurT := -1;
  Dummy := XchgL(LongInt(@LockV), 0);
End;

{ ceder la main aux autres taches }
Procedure TaskYield(Ms : LongInt);
Var T : LongInt;
Begin
  T := CurT;
  W16Unlock;
  Dummy := DosSleep(Ms);
  W16Lock(T);
End;

{ ---- appel de code 16 bits ---- }

{ appelle Fp (16:16) avec N mots de CArg (CArg[0] pousse en premier),
  DS = AX = Ds ; rend DX:AX }
Function Call16(Fp, Ds, N : LongInt) : LongInt;
Var Blk : Array[0..19] Of LongInt; T, SP, A, I, OldSP, R : LongInt; Outer : Boolean;
Begin
  Call16 := 0;
  T := CurT;
  If (T < 0) Or (Fp = 0) Or ((Fp Shr 16) = 0) Then Exit;
  SP := (TkSP[T] - 16) And $FFFE;
  SP := SP - N * 2 - 4;
  If SP < 64 Then
  Begin
    Log('Pile 16 bits epuisee');
    Exit;
  End;
  A := SegLin(TkSS[T], SP);
  If A = 0 Then Exit;
  For I := 0 To N - 1 Do WrW(A + 4 + (N - 1 - I) * 2, CArg[I]);
  WrW(A, RetThunk And $FFFF);
  WrW(A + 2, RetThunk Shr 16);
  For I := 0 To 19 Do Blk[I] := 0;
  Blk[0] := (Fp Shr 16) And $FFFF;
  Blk[1] := Fp And $FFFF;
  Blk[2] := TkSS[T];
  Blk[3] := SP;
  Blk[4] := Ds And $FFFF;
  If CES <> 0 Then Blk[5] := CES Else Blk[5] := Ds And $FFFF;
  Blk[6] := Ds And $FFFF;
  Blk[7] := CBX; Blk[8] := CCX; Blk[9] := CDX; Blk[10] := CSI; Blk[11] := CDI;
  CBX := 0; CCX := 0; CDX := 0; CSI := 0; CDI := 0; CES := 0;
  OldSP := TkSP[T];
  TkSP[T] := SP;
  Outer := TkOuter[T] = 0;
  If Outer Then TkOuter[T] := LongInt(@Blk);
  R := KTask(KT_CALL16, LongInt(@Blk), 0, 0);
  If Outer Then TkOuter[T] := 0;
  TkSP[T] := OldSP;
  Call16 := R;
End;

{ espace de travail 16 bits de la tache (structures passees aux
  procedures de fenetre) : XAlloc / XRelease }
Function XAlloc(N : LongInt) : LongInt;
Var T, P : LongInt;
Begin
  XAlloc := 0;
  T := CurT;
  If T < 0 Then Exit;
  N := (N + 3) And Not 3;
  If TkXTop[T] + N > 16384 Then
  Begin
    Log('Espace de travail epuise');
    TkXTop[T] := 0;
  End;
  P := TkXTop[T];
  TkXTop[T] := TkXTop[T] + N;
  MemFill(SegLin(TkXSeg[T], P), N, 0);
  XAlloc := (TkXSeg[T] Shl 16) Or P;
End;

Function XMark : LongInt;
Begin
  If CurT >= 0 Then XMark := TkXTop[CurT] Else XMark := 0;
End;

Procedure XRelease(M : LongInt);
Begin
  If CurT >= 0 Then TkXTop[CurT] := M;
End;

{ chaine dans l'espace de travail : rend 16:16 }
Function XStr(S : String) : LongInt;
Var P : LongInt;
Begin
  P := XAlloc(Length(S) + 1);
  If P <> 0 Then PutZ(Lin(P), S, Length(S) + 1);
  XStr := P;
End;

{ ---- registres du cadre (porte d'API ou faute) ---- }

Function RgAX(F : LongInt) : LongInt; Begin RgAX := RdW(F + 28); End;
Function RgBX(F : LongInt) : LongInt; Begin RgBX := RdW(F + 16); End;
Function RgCX(F : LongInt) : LongInt; Begin RgCX := RdW(F + 24); End;
Function RgDX(F : LongInt) : LongInt; Begin RgDX := RdW(F + 20); End;
Function RgSI(F : LongInt) : LongInt; Begin RgSI := RdW(F + 4); End;
Function RgDI(F : LongInt) : LongInt; Begin RgDI := RdW(F); End;
Function RgDS(F : LongInt) : LongInt; Begin RgDS := RdW(F + 36); End;
Function RgES(F : LongInt) : LongInt; Begin RgES := RdW(F + 32); End;
Procedure SetAX(F, V : LongInt); Begin WrW(F + 28, V); End;
Procedure SetBX(F, V : LongInt); Begin WrW(F + 16, V); End;
Procedure SetCX(F, V : LongInt); Begin WrW(F + 24, V); End;
Procedure SetDX(F, V : LongInt); Begin WrW(F + 20, V); End;
Procedure SetSI(F, V : LongInt); Begin WrW(F + 4, V); End;
Procedure SetDI(F, V : LongInt); Begin WrW(F, V); End;
Procedure SetES(F, V : LongInt); Begin WrL(F + 32, V And $FFFF); End;
Procedure SetDS(F, V : LongInt); Begin WrL(F + 36, V And $FFFF); End;

Var
  DosGate : Boolean;      { DOS3Call (porte) ou INT 21h (faute) }

Procedure SetCF(F : LongInt; On : Boolean);
Begin
  If DosGate Then
  Begin
    If On Then WrL(F + 12, RdL(F + 12) Or 1) Else WrL(F + 12, RdL(F + 12) And Not 1);
  End
  Else
  Begin
    If On Then WrL(F + 48, RdL(F + 48) Or 1) Else WrL(F + 48, RdL(F + 48) And Not 1);
  End;
End;

Procedure DosFail(F, Code : LongInt);
Begin
  SetAX(F, Code);
  SetCF(F, True);
End;

{ ---- chemins ---- }

Function FullPath(S : String) : String;
Begin
  S := UpStr(Trim(S));
  While Pos('/', S) > 0 Do S[Pos('/', S)] := '\';
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then
    Begin
      If (Length(CurDir) > 0) And (CurDir[1] = S[1]) Then
      Begin
        If CurDir[Length(CurDir)] = '\' Then S := CurDir + Copy(S, 3, 255)
        Else S := CurDir + '\' + Copy(S, 3, 255);
      End
      Else S := Copy(S, 1, 2) + '\' + Copy(S, 3, 255);
    End;
  End
  Else If (Length(S) > 0) And (S[1] = '\') Then S := Copy(CurDir, 1, 2) + S
  Else
  Begin
    If (Length(CurDir) > 0) And (CurDir[Length(CurDir)] = '\') Then S := CurDir + S
    Else S := CurDir + '\' + S;
  End;
  FullPath := S;
End;

Function NewDosH(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  NewDosH := -1;
  For I := 5 To MaxDosH - 1 Do
    If DosHnd[I] = 0 Then
    Begin
      DosHnd[I] := H + 1;
      NewDosH := I;
      Exit;
    End;
  Dummy := DosClose(H);
End;

Function OsH(D : LongInt) : LongInt;
Begin
  If (D >= 5) And (D < MaxDosH) And (DosHnd[D] <> 0) Then OsH := DosHnd[D] - 1 Else OsH := -1;
End;

{ ouvrir (Mode : 0 lecture, 1 ecriture, 2 les deux ; Create : 0 existant,
  1 creer/remplacer, 2 creer si absent) ; rend le handle DOS ou -erreur }
Function DosOpenFile(Path : String; Mode, Create : LongInt) : LongInt;
Var H, Act : LongInt; Fl, Rc : LongInt;
Begin
  Case Create Of
    1 : Fl := $12;
    2 : Fl := $11;
  Else
    Fl := $01;
  End;
  Rc := DosOpen(Z(FullPath(Path)), LongInt(@H), LongInt(@Act), 0, 0, Fl, $40 Or (Mode And 3), 0);
  If Rc <> 0 Then
  Begin
    If Rc = 110 Then Rc := 2;
    DosOpenFile := -Rc;
    Exit;
  End;
  DosOpenFile := NewDosH(H);
End;

Function DosDateTime(Var D, T : LongInt) : LongInt;
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  { heures, minutes, secondes, centiemes, jour, mois, annee (mot), ... }
  T := (B[0] Shl 11) Or (B[1] Shl 5) Or (B[2] Div 2);
  D := ((B[6] + B[7] * 256 - 1980) Shl 9) Or (B[5] Shl 5) Or B[4];
  DosDateTime := 0;
End;

{ remplir la DTA (recherche) }
Function DosFindFill(T, Buf : LongInt; Var Rc : LongInt) : Boolean;
Var D, I, L : LongInt; S : String;
Begin
  DosFindFill := False;
  D := Lin(TkDta[T]);
  If D = 0 Then Exit;
  WrB(D + 21, RdB(Buf + 24));
  WrW(D + 22, RdW(Buf + 14));
  WrW(D + 24, RdW(Buf + 12));
  WrL(D + 26, RdL(Buf + 16));
  L := RdB(Buf + 28);
  S := '';
  For I := 0 To L - 1 Do S := S + Chr(RdB(Buf + 29 + I));
  S := UpStr(S);
  If Length(S) > 12 Then S := Copy(S, 1, 12);
  PutZ(D + 30, S, 13);
  DosFindFill := True;
End;

{ ---- INT 21h (et DOS3Call) ---- }

Procedure Int21(F : LongInt);
Var AH, AL, A, H, N, Got, Rc, T, I, D, Tm, P : LongInt;
    Buf : Array[0..79] Of LongInt; S : String;
Begin
  AH := (RgAX(F) Shr 8) And $FF;
  AL := RgAX(F) And $FF;
  T := CurT;
  SetCF(F, False);
  Case AH Of
    $02, $06 : ;
    $09 : Log('DOS : ' + GetZ(SegLin(RgDS(F), RgDX(F))));
    $0E : Begin
            D := RgDX(F) And $FF;
            If D < 26 Then CurDir := Chr(65 + D) + ':\';
            SetAX(F, (RgAX(F) And $FF00) Or 26);
          End;
    $19 : SetAX(F, (RgAX(F) And $FF00) Or (Ord(CurDir[1]) - 65));
    $1A : If T >= 0 Then TkDta[T] := (RgDS(F) Shl 16) Or RgDX(F);
    $2F : If T >= 0 Then
          Begin
            SetES(F, TkDta[T] Shr 16);
            SetBX(F, TkDta[T] And $FFFF);
          End;
    $25 : DpmiVec[AL] := (RgDS(F) Shl 16) Or RgDX(F);
    $35 : Begin
            SetES(F, DpmiVec[AL] Shr 16);
            SetBX(F, DpmiVec[AL] And $FFFF);
          End;
    $2A : Begin
            Dummy := DosGetDateTime(LongInt(@Buf));
            A := LongInt(@Buf);
            SetCX(F, RdW(A + 6));
            SetDX(F, (RdB(A + 5) Shl 8) Or RdB(A + 4));
            SetAX(F, (RgAX(F) And $FF00) Or RdB(A + 10));
          End;
    $2C : Begin
            Dummy := DosGetDateTime(LongInt(@Buf));
            A := LongInt(@Buf);
            SetCX(F, (RdB(A) Shl 8) Or RdB(A + 1));
            SetDX(F, (RdB(A + 2) Shl 8) Or RdB(A + 3));
          End;
    $30 : Begin
            SetAX(F, $0005);       { DOS 5.00 }
            SetBX(F, $FF00);
            SetCX(F, 0);
          End;
    $33 : SetDX(F, RgDX(F) And $FF00);
    $36 : Begin
            SetAX(F, 64); SetBX(F, 16000); SetCX(F, 512); SetDX(F, 32000);
          End;
    $39, $3A :
          Begin
            S := FullPath(GetZ(SegLin(RgDS(F), RgDX(F))));
            If AH = $39 Then Rc := DosCreateDir(Z(S), 0) Else Rc := DosDeleteDir(Z(S));
            If Rc <> 0 Then DosFail(F, 5);
          End;
    $3B : Begin
            S := FullPath(GetZ(SegLin(RgDS(F), RgDX(F))));
            If (Length(S) > 3) And (S[Length(S)] = '\') Then S := Copy(S, 1, Length(S) - 1);
            If DosQueryPathInfo(Z(S), 1, LongInt(@Buf), 24) <> 0 Then DosFail(F, 3)
            Else CurDir := S;
          End;
    $3C, $3D, $5B :
          Begin
            S := GetZ(SegLin(RgDS(F), RgDX(F)));
            If AH = $3C Then H := DosOpenFile(S, 2, 1)
            Else If AH = $5B Then H := DosOpenFile(S, 2, 2)
            Else H := DosOpenFile(S, AL And 3, 0);
            If H < 0 Then DosFail(F, -H) Else SetAX(F, H);
          End;
    $3E : Begin
            H := OsH(RgBX(F));
            If H >= 0 Then
            Begin
              Dummy := DosClose(H);
              DosHnd[RgBX(F)] := 0;
            End
            Else If RgBX(F) > 4 Then DosFail(F, 6);
          End;
    $3F : Begin
            H := OsH(RgBX(F));
            If H < 0 Then
            Begin
              If RgBX(F) <= 4 Then SetAX(F, 0) Else DosFail(F, 6);
            End
            Else
            Begin
              Got := 0;
              Rc := DosRead(H, SegLin(RgDS(F), RgDX(F)), RgCX(F), LongInt(@Got));
              If Rc <> 0 Then DosFail(F, 5) Else SetAX(F, Got);
            End;
          End;
    $40 : Begin
            H := OsH(RgBX(F));
            If H < 0 Then
            Begin
              If RgBX(F) <= 4 Then SetAX(F, RgCX(F)) Else DosFail(F, 6);
            End
            Else
            Begin
              Got := 0;
              If RgCX(F) = 0 Then
              Begin
                Rc := DosSetFilePtr(H, 0, 1, LongInt(@P));
                Rc := DosSetFileSize(H, P);
              End
              Else Rc := DosWrite(H, SegLin(RgDS(F), RgDX(F)), RgCX(F), LongInt(@Got));
              If Rc <> 0 Then DosFail(F, 5) Else SetAX(F, Got);
            End;
          End;
    $41 : If DosDelete(Z(FullPath(GetZ(SegLin(RgDS(F), RgDX(F)))))) <> 0 Then DosFail(F, 2);
    $42 : Begin
            H := OsH(RgBX(F));
            If H < 0 Then DosFail(F, 6)
            Else
            Begin
              P := 0;
              Rc := DosSetFilePtr(H, (RgCX(F) Shl 16) Or RgDX(F), AL, LongInt(@P));
              If Rc <> 0 Then DosFail(F, 25)
              Else
              Begin
                SetAX(F, P And $FFFF);
                SetDX(F, P Shr 16);
              End;
            End;
          End;
    $43 : Begin
            S := FullPath(GetZ(SegLin(RgDS(F), RgDX(F))));
            If AL = 0 Then
            Begin
              If DosQueryPathInfo(Z(S), 1, LongInt(@Buf), 24) <> 0 Then DosFail(F, 2)
              Else SetCX(F, Buf[5] And $FF);
            End;
          End;
    $44 : Begin
            If AL = 0 Then
            Begin
              If RgBX(F) <= 4 Then SetDX(F, $80D3) Else SetDX(F, 0);
            End
            Else If AL = 8 Then SetAX(F, 1)
            Else If AL = 9 Then SetDX(F, 0)
            Else SetAX(F, 0);
          End;
    $45 : SetAX(F, RgBX(F));
    $47 : Begin
            A := SegLin(RgDS(F), RgSI(F));
            If Length(CurDir) > 3 Then PutZ(A, Copy(CurDir, 4, 64), 64) Else PutZ(A, '', 64);
          End;
    $48 : Begin
            SetBX(F, 0);
            DosFail(F, 8);
          End;
    $49, $4A : ;
    $4C : Begin
            If T >= 0 Then
            Begin
              TkExitCode[T] := AL;
              Dummy := KTask(KT_UNWIND, TkOuter[T], AL, 0);
            End;
          End;
    $4E, $4F :
          Begin
            If AH = $4E Then
            Begin
              If FindH[T] <> 0 Then Dummy := DosFindClose(FindH[T]);
              FindH[T] := -1;
              N := 1;
              S := FullPath(GetZ(SegLin(RgDS(F), RgDX(F))));
              Rc := DosFindFirst(Z(S), LongInt(@FindH[T]), RgCX(F) And $37, LongInt(@Buf), 300, LongInt(@N), 1);
            End
            Else
            Begin
              N := 1;
              If FindH[T] = 0 Then Rc := 18
              Else Rc := DosFindNext(FindH[T], LongInt(@Buf), 300, LongInt(@N));
            End;
            If (Rc <> 0) Or (N = 0) Then
            Begin
              If FindH[T] <> 0 Then Dummy := DosFindClose(FindH[T]);
              FindH[T] := 0;
              DosFail(F, 18);
            End
            Else Dummy := Ord(DosFindFill(T, LongInt(@Buf), Rc));
          End;
    $50, $51, $62 :
          If AH <> $50 Then SetBX(F, TkPsp[T]);
    $56 : If DosMove(Z(FullPath(GetZ(SegLin(RgDS(F), RgDX(F))))),
                     Z2(FullPath(GetZ(SegLin(RgES(F), RgDI(F)))))) <> 0 Then DosFail(F, 5);
    $57 : If AL = 0 Then
          Begin
            Dummy := DosDateTime(D, Tm);
            SetCX(F, Tm); SetDX(F, D);
          End;
    $59 : Begin
            SetAX(F, 0); SetBX(F, 0); SetCX(F, 0);
          End;
    $6C : Begin
            S := GetZ(SegLin(RgDS(F), RgSI(F)));
            N := RgDX(F);
            If (N And $10) <> 0 Then
            Begin
              If (N And 2) <> 0 Then H := DosOpenFile(S, RgBX(F) And 3, 1)
              Else
              Begin
                H := DosOpenFile(S, RgBX(F) And 3, 0);
                If H < 0 Then H := DosOpenFile(S, RgBX(F) And 3, 2);
              End;
            End
            Else If (N And 2) <> 0 Then H := DosOpenFile(S, RgBX(F) And 3, 1)
            Else H := DosOpenFile(S, RgBX(F) And 3, 0);
            If H < 0 Then DosFail(F, -H)
            Else
            Begin
              SetAX(F, H);
              SetCX(F, 1);
            End;
          End;
  Else
    Log('INT 21h AH=' + HexN(AH, 2) + ' non prise en charge');
    DosFail(F, 1);
  End;
End;

{ ---- INT 31h (DPMI) : selecteurs ---- }

Procedure Int31(F : LongInt);
Var AX, S, I, B, L, Acc, N : LongInt;
Begin
  AX := RgAX(F);
  SetCF(F, False);
  Case AX Of
    $0000 : Begin
              N := RgCX(F);
              If N < 1 Then N := 1;
              S := NewSels(N);
              If S = 0 Then DosFail(F, $8011)
              Else
              Begin
                For I := 0 To N - 1 Do SelDesc(S + I * 8, ArBase, 0, $F2);
                SetAX(F, S);
              End;
            End;
    $0001 : FreeSels(RgBX(F), 1);
    $0003 : SetAX(F, 8);
    $0006 : Begin
              B := SelBase[(RgBX(F) Shr 3) And $1FFF];
              SetCX(F, B Shr 16); SetDX(F, B And $FFFF);
            End;
    $0007 : Begin
              I := (RgBX(F) Shr 3) And $1FFF;
              B := (RgCX(F) Shl 16) Or RgDX(F);
              If (B < ArBase) Or (B >= ArEnd) Then DosFail(F, $8025)
              Else SelDesc(RgBX(F), B, SelLimit[I], SelAcc[I]);
            End;
    $0008 : Begin
              I := (RgBX(F) Shr 3) And $1FFF;
              L := (RgCX(F) Shl 16) Or RgDX(F);
              If L > $FFFF Then L := $FFFF;
              If SelBase[I] + L >= ArEnd Then L := ArEnd - SelBase[I] - 1;
              SelDesc(RgBX(F), SelBase[I], L, SelAcc[I]);
            End;
    $0009 : Begin
              I := (RgBX(F) Shr 3) And $1FFF;
              Acc := (RgCX(F) And $FF) Or $70;
              SelDesc(RgBX(F), SelBase[I], SelLimit[I], Acc);
            End;
    $000A : Begin
              S := AliasSel(RgBX(F), $F2);
              If S = 0 Then DosFail(F, $8011) Else SetAX(F, S);
            End;
    $000B : Begin
              I := (RgBX(F) Shr 3) And $1FFF;
              B := SelBase[I]; L := SelLimit[I];
              S := SegLin(RgES(F), RgDI(F));
              If S <> 0 Then
              Begin
                WrW(S, L And $FFFF);
                WrW(S + 2, B And $FFFF);
                WrB(S + 4, (B Shr 16) And $FF);
                WrB(S + 5, SelAcc[I]);
                WrB(S + 6, (L Shr 16) And $0F);
                WrB(S + 7, (B Shr 24) And $FF);
              End;
            End;
    $000C : Begin
              S := SegLin(RgES(F), RgDI(F));
              If S <> 0 Then
              Begin
                B := RdW(S + 2) Or (RdB(S + 4) Shl 16) Or (RdB(S + 7) Shl 24);
                L := RdW(S) Or ((RdB(S + 6) And $0F) Shl 16);
                If (B >= ArBase) And (B + L < ArEnd) Then SelDesc(RgBX(F), B, L, RdB(S + 5) Or $70)
                Else DosFail(F, $8025);
              End;
            End;
    $0200 : Begin
              SetCX(F, 0); SetDX(F, 0);
            End;
    $0204 : Begin
              SetCX(F, DpmiVec[RgBX(F) And $FF] Shr 16);
              SetDX(F, DpmiVec[RgBX(F) And $FF] And $FFFF);
            End;
    $0205 : DpmiVec[RgBX(F) And $FF] := (RgCX(F) Shl 16) Or RgDX(F);
    $0400 : Begin
              SetAX(F, $005A); SetBX(F, 1); SetCX(F, 3); SetDX(F, $0870);
            End;
    $0500 : Begin
              S := SegLin(RgES(F), RgDI(F));
              If S <> 0 Then
              Begin
                MemFill(S, 48, $FF);
                WrL(S, ArenaSize - ArenaUsed);
              End;
            End;
    $0600, $0601, $0702, $0703 : ;
  Else
    DosFail(F, $8001);
  End;
End;

{ ---- fautes du code 16 bits (souche du noyau) ---- }

Function TrapEntry(T : LongInt) : LongInt;
Var F, V, E, Cs, Ip, A, Op, N : LongInt; Nm, Kd : String;
Begin
  TrapEntry := 0;
  F := RdL(T); V := RdL(T + 4); E := RdL(T + 8);
  Cs := RdW(F + 44); Ip := RdW(F + 40);
  A := SegLin(Cs, Ip);
  If (V = 13) And (A <> 0) Then
  Begin
    Op := RdB(A);
    If ((E And 7) = 2) And (Op = $CD) Then
    Begin
      N := RdB(A + 1);
      DosGate := False;
      Case N Of
        $21 : Begin
                WrW(F + 40, Ip + 2);
                Int21(F);
                TrapEntry := 1;
                Exit;
              End;
        $31 : Begin
                WrW(F + 40, Ip + 2);
                Int31(F);
                TrapEntry := 1;
                Exit;
              End;
        $2F : Begin
                If RgAX(F) = $1600 Then SetAX(F, $0A03)
                Else If RgAX(F) = $1686 Then SetAX(F, 0);
                WrW(F + 40, Ip + 2);
                TrapEntry := 1;
                Exit;
              End;
        $34..$3B :
              Begin
                { emulateur de virgule flottante : vraie instruction x87 }
                WrB(A, $9B);
                WrB(A + 1, $D8 + N - $34);
                TrapEntry := 1;
                Exit;
              End;
        $3D : Begin
                WrB(A, $90); WrB(A + 1, $9B);
                TrapEntry := 1;
                Exit;
              End;
        $1A, $16, $10, $11, $12, $15, $33, $4B, $2A, $28, $5C, $67 :
              Begin
                If N = $1A Then
                Begin
                  SetCX(F, (KTicks Div 55) Shr 16);
                  SetDX(F, (KTicks Div 55) And $FFFF);
                  SetAX(F, 0);
                End
                Else If N = $33 Then SetAX(F, 0);
                WrW(F + 40, Ip + 2);
                TrapEntry := 1;
                Exit;
              End;
        $03 : Begin
                WrW(F + 40, Ip + 2);
                TrapEntry := 1;
                Exit;
              End;
      End;
    End;
    If E = 0 Then
      Case Op Of
        $FA, $FB, $F4 :
          Begin
            WrW(F + 40, Ip + 1);
            TrapEntry := 1;
            Exit;
          End;
        $E4, $E5, $E6, $E7 :
          Begin
            If Op = $E4 Then SetAX(F, RgAX(F) Or $FF);
            If Op = $E5 Then SetAX(F, $FFFF);
            WrW(F + 40, Ip + 2);
            TrapEntry := 1;
            Exit;
          End;
        $EC, $ED, $EE, $EF :
          Begin
            If Op = $EC Then SetAX(F, RgAX(F) Or $FF);
            If Op = $ED Then SetAX(F, $FFFF);
            WrW(F + 40, Ip + 1);
            TrapEntry := 1;
            Exit;
          End;
        $CC : Begin
                WrW(F + 40, Ip + 1);
                TrapEntry := 1;
                Exit;
              End;
      End;
    If (Op = $CC) And ((E And 7) = 2) Then
    Begin
      WrW(F + 40, Ip + 1);
      TrapEntry := 1;
      Exit;
    End;
  End;
  { vraie faute : la tache Windows s'arrete (boite d'erreur d'application) }
  If (CurT >= 0) And Not TkDying[CurT] Then
  Begin
    TkDying[CurT] := True;
    If TkMod[CurT] >= 0 Then Nm := ModName[TkMod[CurT]] Else Nm := 'WIN-OS/2';
    Case V Of
      0 : Kd := 'une division par z'#130'ro';
      6 : Kd := 'une instruction invalide';
      12 : Kd := 'une faute de pile';
      13 : Kd := 'une faute de protection g'#130'n'#130'rale';
      14 : Kd := 'une faute de page (adresse invalide)';
    Else
      Kd := 'une exception du processeur';
    End;
    AppError(CurT, 'Erreur d''application : ' + Nm + ' a provoqu'#130' ' + Kd + ' ' +
      '(exception ' + IStr(V) + ', code ' + HexN(E, 4) + ') ' + #13 + 'en ' + HexN(Cs, 4) + ':' + HexN(Ip, 4) + '.');
    Log('Faute ' + IStr(V) + ' err ' + HexN(E, 4) + ' en ' + HexN(Cs, 4) + ':' + HexN(Ip, 4) + ' tache ' + Nm);
    Dummy := KTask(KT_UNWIND, TkOuter[CurT], -1, 0);
  End;
End;

{ ---- entree des appels d'API (porte du noyau) ---- }

Function ApiEntry(F : LongInt) : LongInt;
Var Idx, SS3, SP3, OldSS, OldSP, OldF, T : LongInt;
Begin
  Idx := RdW(F + 48);
  SP3 := RdW(F + 52);
  SS3 := RdW(F + 56);
  T := CurT;
  ApiEntry := 0;
  If T < 0 Then Exit;
  OldSS := TkSS[T]; OldSP := TkSP[T]; OldF := ApiF;
  TkSS[T] := SS3; TkSP[T] := SP3;
  ApiF := F;
  ApiDispatch(Idx, SegLin(SS3, SP3 + 8), F);
  TkSS[T] := OldSS; TkSP[T] := OldSP; ApiF := OldF;
End;

{ ---- taches ---- }

Procedure InitDlls(M : LongInt);
Var I, D, E, Sel : LongInt;
Begin
  For I := 0 To ModNDeps[M] - 1 Do InitDlls(ModDeps[M, I]);
  If ModInitDone[M] Or Not ModDll[M] Then Exit;
  ModInitDone[M] := True;
  E := (NeW(M, $16) Shl 16) Or NeW(M, $14);
  If (E Shr 16) = 0 Then Exit;
  Sel := MSegSel[ModSeg0[M] + (E Shr 16) - 1];
  D := ModDGroup[M];
  If D = 0 Then D := ModHandle[M];
  { LibEntry : DI = hInstance, DS = DGROUP, CX = taille du tas, ES:SI = ligne de commande }
  Log('Initialisation de ' + ModName[M]);
  CDI := D; CCX := NeW(M, $10); CES := D; CSI := 0;
  E := Call16((Sel Shl 16) Or (E And $FFFF), D, 0);
  If (E And $FFFF) = 0 Then Log('LibMain de ' + ModName[M] + ' a rendu 0');
End;

{ ==================================================================== }
{ Partie 5 - Graphisme : ecran en memoire, couleurs, police, carte      }
{ ==================================================================== }

{ L'ecran de la session est une image de ScrW x ScrH points, un octet
  par point (couleurs 0 a 15 de la VGA), rangee de bas en haut pour etre
  recopiee telle quelle par GpiDrawBits (fenetre de PM) ou ecrite plan
  par plan dans la memoire VGA (plein ecran). La carte des fenetres
  (OwnMap) donne pour chaque point la fenetre qui le possede : c'est le
  decoupage de toutes les fenetres (une fenetre ne dessine que sur ses
  points). }

Type
  TBytes = Array[0..ScrMaxW * ScrMaxH - 1] Of Byte;
  PBytes = ^TBytes;

Const
  VgaRGB : Array[0..15] Of LongInt = (
    $000000, $800000, $008000, $808000, $000080, $800080, $008080, $C0C0C0,
    $808080, $FF0000, $00FF00, $FFFF00, $0000FF, $FF00FF, $00FFFF, $FFFFFF);
  { (valeurs COLORREF de Windows : $00BBGGRR) }
  C_BLACK = 0; C_NAVY = 1; C_GREEN = 2; C_TEAL = 3; C_MAROON = 4; C_PURPLE = 5;
  C_OLIVE = 6; C_LTGRAY = 7; C_GRAY = 8; C_BLUE = 9; C_LIME = 10; C_AQUA = 11;
  C_RED = 12; C_FUCHSIA = 13; C_YELLOW = 14; C_WHITE = 15;

Var
  Fb, OwnMap : PBytes;
  ScrW, ScrH : LongInt;
  DirtyOn : Boolean;
  DX1, DY1, DX2, DY2 : LongInt;
  Font : Array[0..4095] Of Byte;
  NearCache : Array[0..511] Of LongInt;    { couleur -> indice (petite memoire) }
  GlyphMap : Array[0..255] Of Byte;        { caractere -> dessin de la police (ANSI -> 850) }

Function PixIdx(X, Y : LongInt) : LongInt;
Begin
  PixIdx := (ScrH - 1 - Y) * ScrW + X;
End;

Procedure Dirty(X1, Y1, X2, Y2 : LongInt);
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  If Not DirtyOn Then
  Begin
    DX1 := X1; DY1 := Y1; DX2 := X2; DY2 := Y2;
    DirtyOn := True;
  End
  Else
  Begin
    If X1 < DX1 Then DX1 := X1;
    If Y1 < DY1 Then DY1 := Y1;
    If X2 > DX2 Then DX2 := X2;
    If Y2 > DY2 Then DY2 := Y2;
  End;
End;

{ couleur la plus proche (COLORREF) ; les indices de palette
  (01000000h Or n) et les couleurs systemes sont admis }
Function Nearest(C : LongInt) : LongInt;
Var I, B, D, Bd, R, G, Bl, K : LongInt;
Begin
  If (C And LongInt($FF000000)) = $01000000 Then
  Begin
    Nearest := C And 15;
    Exit;
  End;
  C := C And $FFFFFF;
  K := ((C Shr 5) And 7) Or ((C Shr 10) And $38) Or ((C Shr 15) And $1C0);
  If (NearCache[K] And LongInt($80000000)) <> 0 Then
    If (NearCache[K] And $FFFFFF) = C Then
    Begin
      Nearest := (NearCache[K] Shr 24) And 15;
      Exit;
    End;
  R := C And $FF; G := (C Shr 8) And $FF; Bl := (C Shr 16) And $FF;
  B := 0; Bd := $7FFFFFFF;
  For I := 0 To 15 Do
  Begin
    D := Sqr(R - (VgaRGB[I] And $FF)) + Sqr(G - ((VgaRGB[I] Shr 8) And $FF)) + Sqr(Bl - ((VgaRGB[I] Shr 16) And $FF));
    If D < Bd Then
    Begin
      Bd := D; B := I;
    End;
  End;
  NearCache[K] := LongInt($80000000) Or (B Shl 24) Or C;
  Nearest := B;
End;

{ ---- dessin direct dans l'image (sans decoupage par fenetre) ---- }

Procedure FbFill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(Fb^[PixIdx(X1, Y)], X2 - X1, C);
  Dirty(X1, Y1, X2, Y2);
End;

{ ---- dessin limite aux points d'une fenetre (W) et a un rectangle ---- }

Var
  CW, CX1, CY1, CX2, CY2 : LongInt;     { fenetre et rectangle de decoupage courants }

Procedure ClipSet(W, X1, Y1, X2, Y2 : LongInt);
Begin
  CW := W;
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  CX1 := X1; CY1 := Y1; CX2 := X2; CY2 := Y2;
End;

Procedure CPix(X, Y, C : LongInt);
Var I : LongInt;
Begin
  If (X < CX1) Or (Y < CY1) Or (X >= CX2) Or (Y >= CY2) Then Exit;
  I := PixIdx(X, Y);
  If (CW <> 0) And (OwnMap^[I] <> CW) Then Exit;
  Fb^[I] := C;
End;

Procedure CFill(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, I : LongInt;
Begin
  If X1 < CX1 Then X1 := CX1;
  If Y1 < CY1 Then Y1 := CY1;
  If X2 > CX2 Then X2 := CX2;
  If Y2 > CY2 Then Y2 := CY2;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  For Y := Y1 To Y2 - 1 Do
  Begin
    I := PixIdx(X1, Y);
    If CW = 0 Then FillChar(Fb^[I], X2 - X1, C)
    Else
      For X := X1 To X2 - 1 Do
      Begin
        If OwnMap^[I] = CW Then Fb^[I] := C;
        Inc(I);
      End;
  End;
  Dirty(X1, Y1, X2, Y2);
End;

Procedure CHLine(X1, X2, Y, C : LongInt);
Begin
  CFill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure CVLine(X, Y1, Y2, C : LongInt);
Begin
  CFill(X, Y1, X + 1, Y2 + 1, C);
End;

Procedure CRect(X1, Y1, X2, Y2, C : LongInt);
Begin
  { X2, Y2 exclus }
  CHLine(X1, X2 - 1, Y1, C);
  CHLine(X1, X2 - 1, Y2 - 1, C);
  CVLine(X1, Y1, Y2 - 1, C);
  CVLine(X2 - 1, Y1, Y2 - 1, C);
End;

{ relief : clair en haut et a gauche, sombre en bas et a droite }
Procedure CBevel(X1, Y1, X2, Y2, Hi, Lo, N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    CHLine(X1 + I, X2 - 1 - I, Y1 + I, Hi);
    CVLine(X1 + I, Y1 + I, Y2 - 1 - I, Hi);
    CHLine(X1 + I, X2 - 1 - I, Y2 - 1 - I, Lo);
    CVLine(X2 - 1 - I, Y1 + I, Y2 - 1 - I, Lo);
  End;
End;

{ caractere de la police 8 x 16 ; Bg < 0 : fond transparent }
Procedure CChar(X, Y, Ch, Fg, Bg : LongInt);
Var R, B, I, Bits : LongInt;
Begin
  If (X + 8 <= CX1) Or (X >= CX2) Or (Y + 16 <= CY1) Or (Y >= CY2) Then Exit;
  For R := 0 To 15 Do
  Begin
    Bits := Font[GlyphMap[Ch And 255] * 16 + R];
    For B := 0 To 7 Do
      If (Bits And ($80 Shr B)) <> 0 Then CPix(X + B, Y + R, Fg)
      Else If Bg >= 0 Then CPix(X + B, Y + R, Bg);
  End;
  Dirty(X, Y, X + 8, Y + 16);
End;

{ texte (les & soulignent la lettre suivante si Amp) ; rend la largeur }
Function CText(X, Y : LongInt; S : String; Fg, Bg : LongInt; Amp : Boolean) : LongInt;
Var I, X0 : LongInt; U : Boolean;
Begin
  X0 := X;
  I := 1;
  While I <= Length(S) Do
  Begin
    U := False;
    If Amp And (S[I] = '&') And (I < Length(S)) Then
    Begin
      Inc(I);
      U := S[I] <> '&';
    End;
    If S[I] = #9 Then
    Begin
      If Bg >= 0 Then CFill(X, Y, X + 16, Y + 16, Bg);
      X := X + 16;
    End
    Else
    Begin
      CChar(X, Y, Ord(S[I]), Fg, Bg);
      If U Then CHLine(X, X + 7, Y + 15, Fg);
      X := X + 8;
    End;
    Inc(I);
  End;
  CText := X - X0;
End;

Function TextW(S : String; Amp : Boolean) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  I := 1;
  While I <= Length(S) Do
  Begin
    If Amp And (S[I] = '&') And (I < Length(S)) Then Inc(I);
    If S[I] = #9 Then N := N + 16 Else N := N + 8;
    Inc(I);
  End;
  TextW := N;
End;

{ rectangle pointille (focus) }
Procedure CFocus(X1, Y1, X2, Y2 : LongInt);
Var X, Y, I : LongInt;
Begin
  For X := X1 To X2 - 1 Do
    If ((X - X1) And 1) = 0 Then
    Begin
      If (X >= CX1) And (X < CX2) And (Y1 >= CY1) And (Y1 < CY2) Then
      Begin
        I := PixIdx(X, Y1);
        If (CW = 0) Or (OwnMap^[I] = CW) Then Fb^[I] := Fb^[I] Xor 15;
      End;
      If (X >= CX1) And (X < CX2) And (Y2 - 1 >= CY1) And (Y2 - 1 < CY2) Then
      Begin
        I := PixIdx(X, Y2 - 1);
        If (CW = 0) Or (OwnMap^[I] = CW) Then Fb^[I] := Fb^[I] Xor 15;
      End;
    End;
  For Y := Y1 + 1 To Y2 - 2 Do
    If ((Y - Y1) And 1) = 0 Then
    Begin
      If (X1 >= CX1) And (X1 < CX2) And (Y >= CY1) And (Y < CY2) Then
      Begin
        I := PixIdx(X1, Y);
        If (CW = 0) Or (OwnMap^[I] = CW) Then Fb^[I] := Fb^[I] Xor 15;
      End;
      If (X2 - 1 >= CX1) And (X2 - 1 < CX2) And (Y >= CY1) And (Y < CY2) Then
      Begin
        I := PixIdx(X2 - 1, Y);
        If (CW = 0) Or (OwnMap^[I] = CW) Then Fb^[I] := Fb^[I] Xor 15;
      End;
    End;
  Dirty(X1, Y1, X2, Y2);
End;

{ inverser un rectangle (InvertRect, selection) }
Procedure CInvert(X1, Y1, X2, Y2 : LongInt);
Var X, Y, I : LongInt;
Begin
  If X1 < CX1 Then X1 := CX1;
  If Y1 < CY1 Then Y1 := CY1;
  If X2 > CX2 Then X2 := CX2;
  If Y2 > CY2 Then Y2 := CY2;
  For Y := Y1 To Y2 - 1 Do
  Begin
    I := PixIdx(X1, Y);
    For X := X1 To X2 - 1 Do
    Begin
      If (CW = 0) Or (OwnMap^[I] = CW) Then Fb^[I] := Fb^[I] Xor 15;
      Inc(I);
    End;
  End;
  Dirty(X1, Y1, X2, Y2);
End;

{ petit dessin en chaine : une ligne par 'L', points '.'=transparent,
  '0'..'9','A'..'F' couleurs (icones et fleches de l'interface) }
Procedure CGlyph(X, Y, W : LongInt; S : String);
Var I, C, K : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    K := I - 1;
    If S[I] <> '.' Then
    Begin
      If S[I] <= '9' Then C := Ord(S[I]) - 48 Else C := Ord(S[I]) - 55;
      CPix(X + K Mod W, Y + K Div W, C);
    End;
  End;
  Dirty(X, Y, X + W, Y + (Length(S) + W - 1) Div W);
End;

Procedure FontInit;
Var Inf : Array[0..15] Of LongInt; P, I, H : LongInt;
Begin
  FillChar(Inf, SizeOf(Inf), 0);
  PW(LongInt(@Inf))^ := 14;
  PW(LongInt(@Inf) + 2)^ := 1;
  H := 0;
  If VioGetFont(LongInt(@Inf), 0) = 0 Then
  Begin
    P := PL(LongInt(@Inf) + 8)^;
    H := PW(LongInt(@Inf) + 6)^;
    If (P <> 0) And (H = 16) Then
    Begin
      For I := 0 To 4095 Do Font[I] := PB(P + I)^;
      Exit;
    End;
  End;
  Log('Police 8 x 16 introuvable (hauteur ' + IStr(H) + ')');
End;

{ ==================================================================== }
{ Partie 6 - USER : fenetres (donnees, geometrie, carte, bordures)     }
{ ==================================================================== }

Const
  MaxWin = 250;
  HWBase = $4000;                { HWND = HWBase + numero de fenetre }
  WS_POPUP = LongInt($80000000); WS_CHILD = $40000000; WS_MINIMIZE = $20000000;
  WS_VISIBLE = $10000000; WS_DISABLED = $08000000; WS_CLIPSIBLINGS = $04000000;
  WS_CLIPCHILDREN = $02000000; WS_MAXIMIZE = $01000000; WS_CAPTION = $00C00000;
  WS_BORDER = $00800000; WS_DLGFRAME = $00400000; WS_VSCROLL = $00200000;
  WS_HSCROLL = $00100000; WS_SYSMENU = $00080000; WS_THICKFRAME = $00040000;
  WS_GROUP = $00020000; WS_TABSTOP = $00010000; WS_MINIMIZEBOX = $00020000;
  WS_MAXIMIZEBOX = $00010000;
  WS_EX_DLGMODALFRAME = 1; WS_EX_TOPMOST = 8;
  DS_MODALFRAME = $80; DS_SETFONT = $40; DS_SYSMODAL = 2; DS_CENTER = $800;

  CapH = 20;                     { barre de titre, trait du bas compris }
  MenuH = 19;                    { barre de menus, trait du bas compris }
  SbW = 17;                      { barres de defilement }

  { messages }
  WM_NULL = 0; WM_CREATE = 1; WM_DESTROY = 2; WM_MOVE = 3; WM_SIZE = 5; WM_ACTIVATE = 6;
  WM_SETFOCUS = 7; WM_KILLFOCUS = 8; WM_ENABLE = $0A; WM_SETREDRAW = $0B; WM_SETTEXT = $0C;
  WM_GETTEXT = $0D; WM_GETTEXTLENGTH = $0E; WM_PAINT = $0F; WM_CLOSE = $10;
  WM_QUERYENDSESSION = $11; WM_QUIT = $12; WM_QUERYOPEN = $13; WM_ERASEBKGND = $14;
  WM_SYSCOLORCHANGE = $15; WM_ENDSESSION = $16; WM_SHOWWINDOW = $18; WM_CTLCOLOR = $19;
  WM_WININICHANGE = $1A; WM_ACTIVATEAPP = $1C; WM_FONTCHANGE = $1D; WM_TIMECHANGE = $1E;
  WM_CANCELMODE = $1F; WM_SETCURSOR = $20; WM_MOUSEACTIVATE = $21; WM_CHILDACTIVATE = $22;
  WM_GETMINMAXINFO = $24; WM_PAINTICON = $26; WM_ICONERASEBKGND = $27; WM_NEXTDLGCTL = $28;
  WM_DRAWITEM = $2B; WM_MEASUREITEM = $2C; WM_DELETEITEM = $2D; WM_VKEYTOITEM = $2E;
  WM_CHARTOITEM = $2F; WM_SETFONT = $30; WM_GETFONT = $31; WM_QUERYDRAGICON = $37;
  WM_COMPAREITEM = $39; WM_WINDOWPOSCHANGING = $46; WM_WINDOWPOSCHANGED = $47;
  WM_NCCREATE = $81; WM_NCDESTROY = $82; WM_NCCALCSIZE = $83; WM_NCHITTEST = $84;
  WM_NCPAINT = $85; WM_NCACTIVATE = $86; WM_GETDLGCODE = $87;
  WM_NCMOUSEMOVE = $A0; WM_NCLBUTTONDOWN = $A1; WM_NCLBUTTONUP = $A2; WM_NCLBUTTONDBLCLK = $A3;
  WM_NCRBUTTONDOWN = $A4; WM_NCRBUTTONUP = $A5;
  WM_KEYDOWN = $100; WM_KEYUP = $101; WM_CHAR = $102; WM_DEADCHAR = $103;
  WM_SYSKEYDOWN = $104; WM_SYSKEYUP = $105; WM_SYSCHAR = $106;
  WM_INITDIALOG = $110; WM_COMMAND = $111; WM_SYSCOMMAND = $112; WM_TIMER = $113;
  WM_HSCROLL = $114; WM_VSCROLL = $115; WM_INITMENU = $116; WM_INITMENUPOPUP = $117;
  WM_MENUSELECT = $11F; WM_MENUCHAR = $120; WM_ENTERIDLE = $121;
  WM_MOUSEMOVE = $200; WM_LBUTTONDOWN = $201; WM_LBUTTONUP = $202; WM_LBUTTONDBLCLK = $203;
  WM_RBUTTONDOWN = $204; WM_RBUTTONUP = $205; WM_RBUTTONDBLCLK = $206;
  WM_MBUTTONDOWN = $207; WM_MBUTTONUP = $208;
  WM_PARENTNOTIFY = $210; WM_MDICREATE = $220; WM_MDIDESTROY = $221; WM_MDIACTIVATE = $222;
  WM_MDIGETACTIVE = $229; WM_CUT = $300; WM_COPY = $301; WM_PASTE = $302; WM_CLEAR = $303;
  WM_UNDO = $304; WM_USER = $400;

  HTERROR = -2; HTTRANSPARENT = -1; HTNOWHERE = 0; HTCLIENT = 1; HTCAPTION = 2; HTSYSMENU = 3;
  HTMENU = 5; HTHSCROLL = 6; HTVSCROLL = 7; HTREDUCE = 8; HTZOOM = 9; HTLEFT = 10; HTRIGHT = 11;
  HTTOP = 12; HTTOPLEFT = 13; HTTOPRIGHT = 14; HTBOTTOM = 15; HTBOTTOMLEFT = 16;
  HTBOTTOMRIGHT = 17; HTBORDER = 18;

  SC_SIZE = $F000; SC_MOVE = $F010; SC_MINIMIZE = $F020; SC_MAXIMIZE = $F030;
  SC_NEXTWINDOW = $F040; SC_CLOSE = $F060; SC_KEYMENU = $F100; SC_RESTORE = $F120;
  SC_TASKLIST = $F130;

  { couleurs systemes (indices de GetSysColor) }
  COLOR_SCROLLBAR = 0; COLOR_BACKGROUND = 1; COLOR_ACTIVECAPTION = 2; COLOR_INACTIVECAPTION = 3;
  COLOR_MENU = 4; COLOR_WINDOW = 5; COLOR_WINDOWFRAME = 6; COLOR_MENUTEXT = 7;
  COLOR_WINDOWTEXT = 8; COLOR_CAPTIONTEXT = 9; COLOR_ACTIVEBORDER = 10; COLOR_INACTIVEBORDER = 11;
  COLOR_APPWORKSPACE = 12; COLOR_HIGHLIGHT = 13; COLOR_HIGHLIGHTTEXT = 14; COLOR_BTNFACE = 15;
  COLOR_BTNSHADOW = 16; COLOR_GRAYTEXT = 17; COLOR_BTNTEXT = 18; COLOR_INACTIVECAPTIONTEXT = 19;
  COLOR_BTNHIGHLIGHT = 20;

Var
  WUsed : Array[0..MaxWin] Of Boolean;
  WParent, WOwner, WChild, WNext, WStyle, WExStyle : Array[0..MaxWin] Of LongInt;
  WX1, WY1, WX2, WY2, WCX1, WCY1, WCX2, WCY2 : Array[0..MaxWin] Of LongInt;
  WClass, WProc, WInst, WIdM, WMenu, WTask : Array[0..MaxWin] Of LongInt;
  WTxt, WTxtLen, WTxtCap : Array[0..MaxWin] Of LongInt;
  WUpd, WErase : Array[0..MaxWin] Of Boolean;
  WUx1, WUy1, WUx2, WUy2 : Array[0..MaxWin] Of LongInt;
  WExtra : Array[0..MaxWin] Of LongInt;       { 64 octets (memoire de l'hote) }
  WCD : Array[0..MaxWin] Of LongInt;          { donnees d'un controle natif (hote, 64 octets) }
  WSbMin, WSbMax, WSbPos : Array[0..MaxWin, 0..1] Of LongInt;
  WRx1, WRy1, WRx2, WRy2 : Array[0..MaxWin] Of LongInt;   { position normale }
  WUser, WUser2, WUser3, WState, WFont, WCtl : Array[0..MaxWin] Of LongInt;
  WPropA, WPropV : Array[0..MaxWin, 0..3] Of LongInt;
  WDestroying : Array[0..MaxWin] Of Boolean;
  SysColor : Array[0..20] Of LongInt;
  MapDirty : Boolean;
  ActiveW, FocusW, CaptureW : LongInt;
  DeskColor : LongInt;

Function HW(W : LongInt) : LongInt;
Begin
  If W <= 0 Then HW := 0 Else HW := HWBase + W;
End;

{ numero de fenetre d'un HWND (0 si invalide) }
Function WOf(H : LongInt) : LongInt;
Begin
  H := H And $FFFF;
  If (H > HWBase) And (H <= HWBase + MaxWin) And WUsed[H - HWBase] Then WOf := H - HWBase
  Else WOf := 0;
End;

Function SysC(I : LongInt) : LongInt;
Begin
  SysC := Nearest(SysColor[I]);
End;

Function IsChild_(W : LongInt) : Boolean;
Begin
  IsChild_ := (WStyle[W] And WS_CHILD) <> 0;
End;

Function WVisible(W : LongInt) : Boolean;
Begin
  WVisible := False;
  While W > 1 Do
  Begin
    If (WStyle[W] And WS_VISIBLE) = 0 Then Exit;
    W := WParent[W];
    { les enfants d'une fenetre reduite ne sont pas visibles }
    If (W > 1) And ((WStyle[W] And WS_MINIMIZE) <> 0) Then Exit;
  End;
  WVisible := W = 1;
End;

{ fenetre de premier niveau d'une fenetre }
Function TopOf(W : LongInt) : LongInt;
Begin
  While (W > 1) And IsChild_(W) And (WParent[W] > 1) Do W := WParent[W];
  TopOf := W;
End;

Function FrameW(W : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := WStyle[W];
  If W = 1 Then FrameW := 0
  Else If (S And WS_MINIMIZE) <> 0 Then FrameW := 0
  Else If (S And WS_THICKFRAME) <> 0 Then FrameW := 4
  Else If ((S And WS_CAPTION) = WS_DLGFRAME) Or ((WExStyle[W] And WS_EX_DLGMODALFRAME) <> 0) Then FrameW := 4
  Else If (S And WS_BORDER) <> 0 Then FrameW := 1
  Else FrameW := 0;
End;

Function HasCaption(W : LongInt) : Boolean;
Begin
  HasCaption := (W > 1) And ((WStyle[W] And WS_CAPTION) = WS_CAPTION) And ((WStyle[W] And WS_MINIMIZE) = 0);
End;

Function HasMenuBar(W : LongInt) : Boolean;
Begin
  HasMenuBar := (W > 1) And Not IsChild_(W) And (WMenu[W] <> 0) And ((WStyle[W] And WS_MINIMIZE) = 0);
End;

{ zone cliente a partir du rectangle de la fenetre }
Procedure CalcClient(W : LongInt);
Var F : LongInt;
Begin
  F := FrameW(W);
  WCX1[W] := WX1[W] + F; WCY1[W] := WY1[W] + F;
  WCX2[W] := WX2[W] - F; WCY2[W] := WY2[W] - F;
  If (F = 4) And HasCaption(W) Then WCY1[W] := WCY1[W] - 1;
  If HasCaption(W) Then WCY1[W] := WCY1[W] + CapH;
  If HasMenuBar(W) Then WCY1[W] := WCY1[W] + MenuH;
  If (WStyle[W] And WS_VSCROLL) <> 0 Then WCX2[W] := WCX2[W] - SbW + 1;
  If (WStyle[W] And WS_HSCROLL) <> 0 Then WCY2[W] := WCY2[W] - SbW + 1;
  If (WStyle[W] And WS_MINIMIZE) <> 0 Then
  Begin
    WCX1[W] := WX1[W]; WCY1[W] := WY1[W]; WCX2[W] := WX2[W]; WCY2[W] := WY2[W];
  End;
  If WCX2[W] < WCX1[W] Then WCX2[W] := WCX1[W];
  If WCY2[W] < WCY1[W] Then WCY2[W] := WCY1[W];
End;

{ taille de fenetre pour une zone cliente (AdjustWindowRect) }
Procedure AdjustRect(Style, ExSt : LongInt; Menu : Boolean; Var X1, Y1, X2, Y2 : LongInt);
Var F : LongInt;
Begin
  If (Style And WS_THICKFRAME) <> 0 Then F := 4
  Else If ((Style And WS_CAPTION) = WS_DLGFRAME) Or ((ExSt And WS_EX_DLGMODALFRAME) <> 0) Then F := 4
  Else If (Style And WS_BORDER) <> 0 Then F := 1
  Else F := 0;
  X1 := X1 - F; X2 := X2 + F; Y1 := Y1 - F; Y2 := Y2 + F;
  If (Style And WS_CAPTION) = WS_CAPTION Then
  Begin
    Y1 := Y1 - CapH;
    If F = 4 Then Y1 := Y1 + 1;
  End;
  If Menu Then Y1 := Y1 - MenuH;
End;

{ ---- liste des enfants (ordre Z : WChild = le plus haut) ---- }

Procedure Unlink(W : LongInt);
Var P, C : LongInt;
Begin
  P := WParent[W];
  If (P < 0) Or (P > MaxWin) Then Exit;
  If WChild[P] = W Then WChild[P] := WNext[W]
  Else
  Begin
    C := WChild[P];
    While (C <> 0) And (WNext[C] <> W) Do C := WNext[C];
    If C <> 0 Then WNext[C] := WNext[W];
  End;
  WNext[W] := 0;
End;

{ placer W en haut (Top) ou en bas de ses freres }
Procedure LinkAt(W, P : LongInt; Top : Boolean);
Var C : LongInt;
Begin
  WParent[W] := P;
  WNext[W] := 0;
  If Top Or (WChild[P] = 0) Then
  Begin
    { les fenetres "toujours devant" restent au-dessus }
    If Top And ((WExStyle[W] And WS_EX_TOPMOST) = 0) And (WChild[P] <> 0) And ((WExStyle[WChild[P]] And WS_EX_TOPMOST) <> 0) Then
    Begin
      C := WChild[P];
      While (WNext[C] <> 0) And ((WExStyle[WNext[C]] And WS_EX_TOPMOST) <> 0) Do C := WNext[C];
      WNext[W] := WNext[C];
      WNext[C] := W;
      Exit;
    End;
    WNext[W] := WChild[P];
    WChild[P] := W;
  End
  Else
  Begin
    C := WChild[P];
    While WNext[C] <> 0 Do C := WNext[C];
    WNext[C] := W;
  End;
End;

{ placer W juste apres (sous) After }
Procedure LinkAfter(W, After : LongInt);
Begin
  WNext[W] := WNext[After];
  WNext[After] := W;
  WParent[W] := WParent[After];
End;

{ ---- carte des fenetres ---- }

Var
  MapStack : Array[0..63] Of LongInt;

Function IsGroupBox(W : LongInt) : Boolean; Forward;

Procedure MapFill(W, X1, Y1, X2, Y2 : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(OwnMap^[PixIdx(X1, Y)], X2 - X1, W);
End;

{ peint W et ses enfants dans la carte, limite a (X1,Y1)-(X2,Y2) }
Procedure MapWin(W, X1, Y1, X2, Y2 : LongInt);
Var C, N, I, Pass : LongInt; Lst : Array[0..MaxWin] Of Byte;
Begin
  If (WStyle[W] And WS_VISIBLE) = 0 Then Exit;
  If WX1[W] > X1 Then X1 := WX1[W];
  If WY1[W] > Y1 Then Y1 := WY1[W];
  If WX2[W] < X2 Then X2 := WX2[W];
  If WY2[W] < Y2 Then Y2 := WY2[W];
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  MapFill(W, X1, Y1, X2, Y2);
  If (WStyle[W] And WS_MINIMIZE) <> 0 Then Exit;
  If WCX1[W] > X1 Then X1 := WCX1[W];
  If WCY1[W] > Y1 Then Y1 := WCY1[W];
  If WCX2[W] < X2 Then X2 := WCX2[W];
  If WCY2[W] < Y2 Then Y2 := WCY2[W];
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  { enfants du bas vers le haut ; les cadres de groupe d'abord }
  N := 0;
  C := WChild[W];
  While (C <> 0) And (N <= MaxWin) Do
  Begin
    Lst[N] := C;
    Inc(N);
    C := WNext[C];
  End;
  For Pass := 0 To 1 Do
    For I := N - 1 Downto 0 Do
      If IsGroupBox(Lst[I]) = (Pass = 0) Then MapWin(Lst[I], X1, Y1, X2, Y2);
End;

Procedure RebuildMap;
Begin
  MapFill(1, 0, 0, ScrW, ScrH);
  MapWin(1, 0, 0, ScrW, ScrH);
  MapDirty := False;
End;

Procedure MapCheck;
Begin
  If MapDirty Then RebuildMap;
End;

{ fenetre sous un point (selon la carte) }
Function WinAt(X, Y : LongInt) : LongInt;
Begin
  MapCheck;
  If (X < 0) Or (Y < 0) Or (X >= ScrW) Or (Y >= ScrH) Then WinAt := 0
  Else WinAt := OwnMap^[PixIdx(X, Y)];
End;

{ ---- zone a repeindre ---- }

Function ClassIcon(W : LongInt) : LongInt; Forward;

{ fenetre reduite dont la classe a une icone : pas de zone cliente a peindre }
Function IconOnly(W : LongInt) : Boolean;
Begin
  IconOnly := (W > 1) And ((WStyle[W] And WS_MINIMIZE) <> 0) And (ClassIcon(W) <> 0);
End;

Procedure InvalW(W, X1, Y1, X2, Y2 : LongInt; Erase : Boolean);
Begin
  If (W < 1) Or Not WUsed[W] Then Exit;
  If IconOnly(W) Then Exit;
  If X1 < WCX1[W] Then X1 := WCX1[W];
  If Y1 < WCY1[W] Then Y1 := WCY1[W];
  If X2 > WCX2[W] Then X2 := WCX2[W];
  If Y2 > WCY2[W] Then Y2 := WCY2[W];
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  If Not WUpd[W] Then
  Begin
    WUx1[W] := X1; WUy1[W] := Y1; WUx2[W] := X2; WUy2[W] := Y2;
    WUpd[W] := True;
    WErase[W] := Erase;
  End
  Else
  Begin
    If X1 < WUx1[W] Then WUx1[W] := X1;
    If Y1 < WUy1[W] Then WUy1[W] := Y1;
    If X2 > WUx2[W] Then WUx2[W] := X2;
    If Y2 > WUy2[W] Then WUy2[W] := Y2;
    If Erase Then WErase[W] := True;
  End;
End;

Procedure DrawNC(W : LongInt); Forward;
Procedure DeskPaint(X1, Y1, X2, Y2 : LongInt); Forward;

{ repeindre tout ce qui est visible dans un rectangle de l'ecran : bords
  tout de suite, zones clientes par WM_PAINT }
Procedure ExposeTree(W, X1, Y1, X2, Y2 : LongInt);
Var C : LongInt;
Begin
  If (WStyle[W] And WS_VISIBLE) = 0 Then Exit;
  If (WX1[W] >= X2) Or (WX2[W] <= X1) Or (WY1[W] >= Y2) Or (WY2[W] <= Y1) Then Exit;
  If W > 1 Then
  Begin
    DrawNC(W);
    If IconOnly(W) Then Exit;
    InvalW(W, X1, Y1, X2, Y2, True);
  End;
  C := WChild[W];
  While C <> 0 Do
  Begin
    ExposeTree(C, X1, Y1, X2, Y2);
    C := WNext[C];
  End;
End;

Procedure Expose(X1, Y1, X2, Y2 : LongInt);
Begin
  MapCheck;
  DeskPaint(X1, Y1, X2, Y2);
  ExposeTree(1, X1, Y1, X2, Y2);
End;

{ ---- dessin des bords (apparence de Windows 3.1) ---- }

Function WinActive(W : LongInt) : Boolean;
Begin
  WinActive := (ActiveW <> 0) And (TopOf(ActiveW) = W);
End;

{ boite 3D (boutons de la barre de titre, fleches) }
Procedure Box3D(X1, Y1, X2, Y2 : LongInt; Pressed : Boolean);
Begin
  CFill(X1, Y1, X2, Y2, C_LTGRAY);
  If Pressed Then
  Begin
    CHLine(X1, X2 - 1, Y1, C_GRAY);
    CVLine(X1, Y1, Y2 - 1, C_GRAY);
  End
  Else
  Begin
    CBevel(X1, Y1, X2, Y2, C_WHITE, C_GRAY, 1);
    CHLine(X1 + 1, X2 - 2, Y2 - 2, C_GRAY);
    CVLine(X2 - 2, Y1 + 1, Y2 - 2, C_GRAY);
  End;
End;

{ triangle vers le haut (Up) ou vers le bas, centre dans la boite }
Procedure Tri(X1, Y1, X2, Y2 : LongInt; Up : Boolean; C : LongInt);
Var Cx, Cy, I : LongInt;
Begin
  Cx := (X1 + X2) Div 2;
  Cy := (Y1 + Y2) Div 2;
  For I := 0 To 3 Do
    If Up Then CHLine(Cx - I, Cx + I, Cy - 2 + I, C)
    Else CHLine(Cx - I, Cx + I, Cy + 1 - I, C);
End;

Procedure TriLR(X1, Y1, X2, Y2 : LongInt; Left : Boolean; C : LongInt);
Var Cx, Cy, I : LongInt;
Begin
  Cx := (X1 + X2) Div 2;
  Cy := (Y1 + Y2) Div 2;
  For I := 0 To 3 Do
    If Left Then CVLine(Cx - 2 + I, Cy - I, Cy + I, C)
    Else CVLine(Cx + 1 - I, Cy - I, Cy + I, C);
End;

Procedure DrawScrollBar(W, Bar : LongInt); Forward;
Procedure DrawMenuBar(W : LongInt); Forward;
Procedure DrawIconAt(X, Y, Icon : LongInt); Forward;
Function WText(W : LongInt) : String; Forward;

Procedure DrawNC(W : LongInt);
Var F, X1, Y1, X2, Y2, Cy, Cc, Tc, Bx, S, Tw, Tx, L, R : LongInt; T : String; Act : Boolean;
Begin
  If (W <= 1) Or Not WUsed[W] Or Not WVisible(W) Then Exit;
  MapCheck;
  ClipSet(W, WX1[W], WY1[W], WX2[W], WY2[W]);
  S := WStyle[W];
  X1 := WX1[W]; Y1 := WY1[W]; X2 := WX2[W]; Y2 := WY2[W];
  If (S And WS_MINIMIZE) <> 0 Then
  Begin
    If IsChild_(W) Then CFill(X1, Y1, X2, Y2, SysC(COLOR_APPWORKSPACE))
    Else CFill(X1, Y1, X2, Y2, SysC(COLOR_BACKGROUND));
    DrawIconAt(X1, Y1, ClassIcon(W));
    Exit;
  End;
  Act := WinActive(W);
  { enfant MDI : actif s'il est l'enfant actif de sa zone cliente }
  If IsChild_(W) And ((WExStyle[W] And $40) <> 0) Then
    Act := WinActive(TopOf(W)) And (WCD[WParent[W]] <> 0) And (RdL(WCD[WParent[W]]) = W);
  F := FrameW(W);
  If Act Then
  Begin
    Cc := SysC(COLOR_ACTIVECAPTION); Tc := SysC(COLOR_CAPTIONTEXT);
  End
  Else
  Begin
    Cc := SysC(COLOR_INACTIVECAPTION); Tc := SysC(COLOR_INACTIVECAPTIONTEXT);
  End;
  If F = 1 Then CRect(X1, Y1, X2, Y2, SysC(COLOR_WINDOWFRAME))
  Else If F = 4 Then
  Begin
    CRect(X1, Y1, X2, Y2, C_BLACK);
    If (S And WS_THICKFRAME) <> 0 Then
    Begin
      If Act Then Bx := SysC(COLOR_ACTIVEBORDER) Else Bx := SysC(COLOR_INACTIVEBORDER);
      CRect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, Bx);
      CRect(X1 + 2, Y1 + 2, X2 - 2, Y2 - 2, Bx);
      CRect(X1 + 3, Y1 + 3, X2 - 3, Y2 - 3, C_BLACK);
      { encoches des coins (zones de redimensionnement) }
      L := CapH + 3;
      CHLine(X1, X1 + 3, Y1 + L, C_BLACK); CHLine(X2 - 4, X2 - 1, Y1 + L, C_BLACK);
      CHLine(X1, X1 + 3, Y2 - 1 - L, C_BLACK); CHLine(X2 - 4, X2 - 1, Y2 - 1 - L, C_BLACK);
      CVLine(X1 + L, Y1, Y1 + 3, C_BLACK); CVLine(X2 - 1 - L, Y1, Y1 + 3, C_BLACK);
      CVLine(X1 + L, Y2 - 4, Y2 - 1, C_BLACK); CVLine(X2 - 1 - L, Y2 - 4, Y2 - 1, C_BLACK);
    End
    Else
    Begin
      { cadre de boite de dialogue : couleur de la barre de titre }
      CRect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, Cc);
      CRect(X1 + 2, Y1 + 2, X2 - 2, Y2 - 2, Cc);
      CRect(X1 + 3, Y1 + 3, X2 - 3, Y2 - 3, C_BLACK);
    End;
  End;
  Cy := Y1 + F;
  If F = 4 Then Cy := Cy - 1;
  If HasCaption(W) Then
  Begin
    L := X1 + F; R := X2 - F;
    If F = 4 Then
    Begin
      L := L - 1; R := R + 1;
    End;
    CFill(L, Cy, R, Cy + CapH - 1, Cc);
    CHLine(L, R - 1, Cy + CapH - 1, C_BLACK);
    If F = 4 Then
    Begin
      CVLine(L, Cy, Cy + CapH - 1, C_BLACK);
      CVLine(R - 1, Cy, Cy + CapH - 1, C_BLACK);
      L := L + 1; R := R - 1;
    End;
    { case du menu systeme }
    If (S And WS_SYSMENU) <> 0 Then
    Begin
      CFill(L, Cy, L + CapH - 1, Cy + CapH - 1, C_LTGRAY);
      If (S And WS_CHILD) <> 0 Then
      Begin
        CFill(L + 4, Cy + 8, L + 15, Cy + 11, C_WHITE);
        CRect(L + 3, Cy + 7, L + 16, Cy + 12, C_BLACK);
      End
      Else
      Begin
        CFill(L + 3, Cy + 8, L + 16, Cy + 11, C_WHITE);
        CRect(L + 2, Cy + 7, L + 17, Cy + 12, C_BLACK);
        CHLine(L + 4, L + 17, Cy + 12, C_GRAY);
        CVLine(L + 17, Cy + 8, Cy + 12, C_GRAY);
      End;
      CVLine(L + CapH - 1, Cy, Cy + CapH - 2, C_BLACK);
      L := L + CapH;
    End;
    If (S And WS_MAXIMIZEBOX) <> 0 Then
    Begin
      Box3D(R - CapH + 1, Cy, R, Cy + CapH - 1, False);
      If (S And WS_MAXIMIZE) <> 0 Then
      Begin
        Tri(R - CapH + 1, Cy - 3, R, Cy + CapH - 4, True, C_BLACK);
        Tri(R - CapH + 1, Cy + 3, R, Cy + CapH + 2, False, C_BLACK);
      End
      Else Tri(R - CapH + 1, Cy, R, Cy + CapH - 1, True, C_BLACK);
      CVLine(R - CapH, Cy, Cy + CapH - 2, C_BLACK);
      R := R - CapH;
    End;
    If (S And WS_MINIMIZEBOX) <> 0 Then
    Begin
      Box3D(R - CapH + 1, Cy, R, Cy + CapH - 1, False);
      Tri(R - CapH + 1, Cy, R, Cy + CapH - 1, False, C_BLACK);
      CVLine(R - CapH, Cy, Cy + CapH - 2, C_BLACK);
      R := R - CapH;
    End;
    T := WText(W);
    Tw := TextW(T, False);
    While (Tw > R - L - 4) And (Length(T) > 0) Do
    Begin
      T := Copy(T, 1, Length(T) - 1);
      Tw := TextW(T, False);
    End;
    Tx := L + (R - L - Tw) Div 2;
    ClipSet(W, L, Cy, R, Cy + CapH - 1);
    Dummy := CText(Tx, Cy + 1, T, Tc, -1, False);
    ClipSet(W, WX1[W], WY1[W], WX2[W], WY2[W]);
    Cy := Cy + CapH;
  End;
  If HasMenuBar(W) Then DrawMenuBar(W);
  If (S And WS_VSCROLL) <> 0 Then DrawScrollBar(W, 1);
  If (S And WS_HSCROLL) <> 0 Then DrawScrollBar(W, 0);
  If ((S And WS_VSCROLL) <> 0) And ((S And WS_HSCROLL) <> 0) Then
  Begin
    ClipSet(W, WX1[W], WY1[W], WX2[W], WY2[W]);
    CFill(WCX2[W], WCY2[W], WX2[W] - F, WY2[W] - F, C_LTGRAY);
  End;
End;

{ position de la barre de titre (Y) ; -1 si aucune }
Function CaptionY(W : LongInt) : LongInt;
Begin
  If Not HasCaption(W) Then CaptionY := -1
  Else If FrameW(W) = 4 Then CaptionY := WY1[W] + 3
  Else CaptionY := WY1[W] + FrameW(W);
End;

Function MenuBarY(W : LongInt) : LongInt;
Begin
  If HasCaption(W) Then MenuBarY := CaptionY(W) + CapH
  Else MenuBarY := WY1[W] + FrameW(W);
End;

{ WM_NCHITTEST par defaut }
Function NcHit(W, X, Y : LongInt) : LongInt;
Var F, Cy, L, R, S : LongInt;
Begin
  NcHit := HTNOWHERE;
  If (X < WX1[W]) Or (X >= WX2[W]) Or (Y < WY1[W]) Or (Y >= WY2[W]) Then Exit;
  S := WStyle[W];
  If (S And WS_MINIMIZE) <> 0 Then
  Begin
    NcHit := HTCAPTION;
    Exit;
  End;
  If (X >= WCX1[W]) And (X < WCX2[W]) And (Y >= WCY1[W]) And (Y < WCY2[W]) Then
  Begin
    NcHit := HTCLIENT;
    Exit;
  End;
  F := FrameW(W);
  If ((S And WS_THICKFRAME) <> 0) And ((S And WS_MAXIMIZE) = 0) Then
  Begin
    If (X < WX1[W] + F) Or (X >= WX2[W] - F) Or (Y < WY1[W] + F) Or (Y >= WY2[W] - F) Then
    Begin
      If Y < WY1[W] + CapH + 3 Then
      Begin
        If X < WX1[W] + CapH + 3 Then NcHit := HTTOPLEFT
        Else If X >= WX2[W] - CapH - 3 Then NcHit := HTTOPRIGHT
        Else NcHit := HTTOP;
      End
      Else If Y >= WY2[W] - CapH - 3 Then
      Begin
        If X < WX1[W] + CapH + 3 Then NcHit := HTBOTTOMLEFT
        Else If X >= WX2[W] - CapH - 3 Then NcHit := HTBOTTOMRIGHT
        Else NcHit := HTBOTTOM;
      End
      Else If X < WX1[W] + F Then NcHit := HTLEFT
      Else NcHit := HTRIGHT;
      Exit;
    End;
  End;
  If (X < WX1[W] + F) Or (X >= WX2[W] - F) Or (Y < WY1[W] + F) Or (Y >= WY2[W] - F) Then
  Begin
    NcHit := HTBORDER;
    Exit;
  End;
  Cy := CaptionY(W);
  If (Cy >= 0) And (Y >= Cy) And (Y < Cy + CapH) Then
  Begin
    L := WX1[W] + F; R := WX2[W] - F;
    If ((S And WS_SYSMENU) <> 0) And (X < L + CapH) Then NcHit := HTSYSMENU
    Else If ((S And WS_MAXIMIZEBOX) <> 0) And (X >= R - CapH) Then NcHit := HTZOOM
    Else If ((S And WS_MINIMIZEBOX) <> 0) And (X >= R - CapH - Ord((S And WS_MAXIMIZEBOX) <> 0) * CapH) And
            (X < R - Ord((S And WS_MAXIMIZEBOX) <> 0) * CapH) Then NcHit := HTREDUCE
    Else NcHit := HTCAPTION;
    Exit;
  End;
  If HasMenuBar(W) And (Y >= MenuBarY(W)) And (Y < MenuBarY(W) + MenuH) Then
  Begin
    NcHit := HTMENU;
    Exit;
  End;
  If ((S And WS_VSCROLL) <> 0) And (X >= WCX2[W]) Then NcHit := HTVSCROLL
  Else If ((S And WS_HSCROLL) <> 0) And (Y >= WCY2[W]) Then NcHit := HTHSCROLL
  Else NcHit := HTBORDER;
End;

{ ==================================================================== }
{ Partie 7 - GDI : contextes, objets, dessin                            }
{ ==================================================================== }

{ Un contexte (HDC) dessine soit dans l'ecran de la session (zone
  cliente ou fenetre entiere d'une fenetre, decoupee par la carte), soit
  dans un bitmap (contexte en memoire). Les objets (stylos, pinceaux,
  polices, bitmaps, regions, palettes) sont dans une table ; un bitmap
  est garde a un octet par point (indice de couleur 0 a 15), meme s'il
  se dit monochrome (indices 0 et 15). Les regions sont des rectangles
  (le rectangle englobant d'une region plus compliquee). }

Const
  MaxDC = 48;
  DCBase = $5000;
  MaxGdi = 1400;
  GdiBase = $6000;
  OB_PEN = 1; OB_BRUSH = 2; OB_FONT = 3; OB_BITMAP = 4; OB_RGN = 5; OB_PAL = 6; OB_ICON = 7;
  IconBase = GdiBase;

Var
  GUsed : Array[0..MaxGdi - 1] Of Boolean;
  GKind, GColor, GStyle, GWidth, GA, GB, GC, GD, GBits, GStock, GOwner : Array[0..MaxGdi - 1] Of LongInt;
  GNm : Array[0..MaxGdi - 1, 0..15] Of Byte;
  { bitmaps : GA = largeur, GB = hauteur, GC = bits par point annonces,
    GBits = points (memoire de l'hote) ; icones : GBits = 32x32 points,
    GC = masque (32x32 octets, 1 = transparent), GA/GB = point chaud ;
    polices : GA = hauteur, GB = graisse, GC = italique/souligne/barre ;
    pinceaux : GStyle = BS_*, GA = hachure, GBits = bitmap du motif ;
    regions : GA..GD = rectangle }
  DcUsed : Array[0..MaxDC - 1] Of Boolean;
  DcWin, DcBmp, DcPen, DcBrush, DcFont, DcTxtC, DcBkC, DcBkMode, DcRop2, DcX, DcY : Array[0..MaxDC - 1] Of LongInt;
  DcMap, DcWOx, DcWOy, DcWEx, DcWEy, DcVOx, DcVOy, DcVEx, DcVEy, DcAlign : Array[0..MaxDC - 1] Of LongInt;
  DcClipOn : Array[0..MaxDC - 1] Of Boolean;
  DcCx1, DcCy1, DcCx2, DcCy2 : Array[0..MaxDC - 1] Of LongInt;   { decoupage (points du contexte) }
  DcWhole, DcPaintDC : Array[0..MaxDC - 1] Of Boolean;
  DcPx1, DcPy1, DcPx2, DcPy2 : Array[0..MaxDC - 1] Of LongInt;   { zone a repeindre (ecran) }
  DcTask, DcPoly, DcStretch, DcBrOx, DcBrOy, DcExtra : Array[0..MaxDC - 1] Of LongInt;
  DcSave : Array[0..MaxDC - 1, 0..3, 0..15] Of LongInt;
  DcSaveN : Array[0..MaxDC - 1] Of LongInt;
  StockObj : Array[0..17] Of LongInt;
  { decoupage courant d'un contexte (ecran) ou bitmap cible }
  TBits, TW, TH : LongInt;
  TOx, TOy : LongInt;          { origine du contexte (ecran) }
  TMono : Boolean;

Function GName(I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To GNm[I, 0] Do S := S + Chr(GNm[I, K]);
  GName := S;
End;

Procedure GNameSet(I : LongInt; S : String);
Var K : LongInt;
Begin
  If Length(S) > 15 Then S := Copy(S, 1, 15);
  GNm[I, 0] := Length(S);
  For K := 1 To Length(S) Do GNm[I, K] := Ord(S[K]);
End;

Function GOf(H : LongInt) : LongInt;
Begin
  H := H And $FFFF;
  If (H >= GdiBase) And (H < GdiBase + MaxGdi) And GUsed[H - GdiBase] Then GOf := H - GdiBase
  Else GOf := -1;
End;

Function DcOf(H : LongInt) : LongInt;
Begin
  H := H And $FFFF;
  If (H >= DCBase) And (H < DCBase + MaxDC) And DcUsed[H - DCBase] Then DcOf := H - DCBase
  Else DcOf := -1;
End;

Function NewGdi(K : LongInt) : LongInt;
Var I : LongInt;
Begin
  NewGdi := -1;
  For I := 1 To MaxGdi - 1 Do
    If Not GUsed[I] Then
    Begin
      GUsed[I] := True;
      GKind[I] := K; GColor[I] := 0; GStyle[I] := 0; GWidth[I] := 0;
      GA[I] := 0; GB[I] := 0; GC[I] := 0; GD[I] := 0; GBits[I] := 0; GStock[I] := 0;
      GOwner[I] := CurT; GNm[I, 0] := 0;
      NewGdi := I;
      Exit;
    End;
  Log('Table des objets GDI pleine');
End;

Procedure DelGdi(I : LongInt);
Begin
  If (I < 0) Or Not GUsed[I] Or (GStock[I] <> 0) Then Exit;
  If (GKind[I] = OB_BITMAP) And (GBits[I] <> 0) Then FreeMem(Pointer(GBits[I]), GA[I] * GB[I] + 4);
  If (GKind[I] = OB_ICON) And (GBits[I] <> 0) Then
  Begin
    FreeMem(Pointer(GBits[I]), 1024);
    If GC[I] <> 0 Then FreeMem(Pointer(GC[I]), 1024);
  End;
  GUsed[I] := False;
End;

Function NewBitmap(W, H, Bpp : LongInt) : LongInt;
Var I : LongInt; P : Pointer;
Begin
  NewBitmap := -1;
  If (W <= 0) Or (H <= 0) Or (W > 4096) Or (H > 4096) Or (W * H > 4 * 1024 * 1024) Then Exit;
  I := NewGdi(OB_BITMAP);
  If I < 0 Then Exit;
  GetMem(P, W * H + 4);
  If P = Nil Then
  Begin
    GUsed[I] := False;
    Exit;
  End;
  FillChar(P^, W * H + 4, 0);
  GA[I] := W; GB[I] := H; GC[I] := Bpp; GBits[I] := LongInt(P);
  NewBitmap := I;
End;

{ ---- coordonnees logiques -> points du contexte ---- }

Function LPX(D, X : LongInt) : LongInt;
Begin
  If DcMap[D] = 1 Then LPX := X - DcWOx[D] + DcVOx[D]
  Else If DcWEx[D] = 0 Then LPX := DcVOx[D]
  Else LPX := (X - DcWOx[D]) * DcVEx[D] Div DcWEx[D] + DcVOx[D];
End;

Function LPY(D, Y : LongInt) : LongInt;
Begin
  If DcMap[D] = 1 Then LPY := Y - DcWOy[D] + DcVOy[D]
  Else If DcWEy[D] = 0 Then LPY := DcVOy[D]
  Else LPY := (Y - DcWOy[D]) * DcVEy[D] Div DcWEy[D] + DcVOy[D];
End;

Function LenX(D, N : LongInt) : LongInt;
Begin
  If (DcMap[D] = 1) Or (DcWEx[D] = 0) Then LenX := N Else LenX := Abs(N * DcVEx[D] Div DcWEx[D]);
End;

Function LenY(D, N : LongInt) : LongInt;
Begin
  If (DcMap[D] = 1) Or (DcWEy[D] = 0) Then LenY := N Else LenY := Abs(N * DcVEy[D] Div DcWEy[D]);
End;

Function DPX(D, X : LongInt) : LongInt;
Begin
  If (DcMap[D] = 1) Or (DcVEx[D] = 0) Then DPX := X - DcVOx[D] + DcWOx[D]
  Else DPX := (X - DcVOx[D]) * DcWEx[D] Div DcVEx[D] + DcWOx[D];
End;

Function DPY(D, Y : LongInt) : LongInt;
Begin
  If (DcMap[D] = 1) Or (DcVEy[D] = 0) Then DPY := Y - DcVOy[D] + DcWOy[D]
  Else DPY := (Y - DcVOy[D]) * DcWEy[D] Div DcVEy[D] + DcWOy[D];
End;

{ ---- cible du dessin ---- }

Var
  ZX1, ZY1, ZX2, ZY2 : LongInt;    { decoupage en points du contexte }

{ prepare le dessin dans le contexte D ; False si rien n'est visible }
Function DcBegin(D : LongInt) : Boolean;
Var W, B : LongInt;
Begin
  DcBegin := False;
  If DcBmp[D] <> 0 Then
  Begin
    B := GOf(DcBmp[D]);
    If B < 0 Then Exit;
    TBits := GBits[B]; TW := GA[B]; TH := GB[B]; TMono := GC[B] = 1;
    TOx := 0; TOy := 0;
    ZX1 := 0; ZY1 := 0; ZX2 := TW; ZY2 := TH;
  End
  Else
  Begin
    TBits := 0; TMono := False;
    W := DcWin[D];
    MapCheck;
    If W <= 1 Then
    Begin
      TOx := 0; TOy := 0;
      ZX1 := 0; ZY1 := 0; ZX2 := ScrW; ZY2 := ScrH;
      CW := 0;
    End
    Else
    Begin
      If Not WUsed[W] Or Not WVisible(W) Then Exit;
      If DcWhole[D] Then
      Begin
        TOx := WX1[W]; TOy := WY1[W];
        ZX1 := 0; ZY1 := 0; ZX2 := WX2[W] - WX1[W]; ZY2 := WY2[W] - WY1[W];
      End
      Else
      Begin
        TOx := WCX1[W]; TOy := WCY1[W];
        ZX1 := 0; ZY1 := 0; ZX2 := WCX2[W] - WCX1[W]; ZY2 := WCY2[W] - WCY1[W];
      End;
      CW := W;
    End;
    If DcPaintDC[D] Then
    Begin
      If DcPx1[D] - TOx > ZX1 Then ZX1 := DcPx1[D] - TOx;
      If DcPy1[D] - TOy > ZY1 Then ZY1 := DcPy1[D] - TOy;
      If DcPx2[D] - TOx < ZX2 Then ZX2 := DcPx2[D] - TOx;
      If DcPy2[D] - TOy < ZY2 Then ZY2 := DcPy2[D] - TOy;
    End;
  End;
  If DcClipOn[D] Then
  Begin
    If DcCx1[D] > ZX1 Then ZX1 := DcCx1[D];
    If DcCy1[D] > ZY1 Then ZY1 := DcCy1[D];
    If DcCx2[D] < ZX2 Then ZX2 := DcCx2[D];
    If DcCy2[D] < ZY2 Then ZY2 := DcCy2[D];
  End;
  If TBits = 0 Then
  Begin
    { jamais hors de l'image de l'ecran }
    If ZX1 + TOx < 0 Then ZX1 := -TOx;
    If ZY1 + TOy < 0 Then ZY1 := -TOy;
    If ZX2 + TOx > ScrW Then ZX2 := ScrW - TOx;
    If ZY2 + TOy > ScrH Then ZY2 := ScrH - TOy;
    CX1 := ZX1 + TOx; CY1 := ZY1 + TOy; CX2 := ZX2 + TOx; CY2 := ZY2 + TOy;
    If CX1 < 0 Then CX1 := 0;
    If CY1 < 0 Then CY1 := 0;
    If CX2 > ScrW Then CX2 := ScrW;
    If CY2 > ScrH Then CY2 := ScrH;
  End;
  DcBegin := (ZX1 < ZX2) And (ZY1 < ZY2);
End;

Var
  CurRop : LongInt;

Function Rop2C(Dst, Src : LongInt) : LongInt;
Begin
  Case CurRop Of
    1 : Rop2C := 0;
    2 : Rop2C := (Not (Dst Or Src)) And 15;
    3 : Rop2C := Dst And (Not Src) And 15;
    4 : Rop2C := (Not Src) And 15;
    5 : Rop2C := (Not Dst) And Src And 15;
    6 : Rop2C := (Not Dst) And 15;
    7 : Rop2C := Dst Xor Src;
    8 : Rop2C := (Not (Dst And Src)) And 15;
    9 : Rop2C := Dst And Src;
    10 : Rop2C := (Not (Dst Xor Src)) And 15;
    11 : Rop2C := Dst;
    12 : Rop2C := (Dst Or (Not Src)) And 15;
    14 : Rop2C := ((Not Dst) Or Src) And 15;
    15 : Rop2C := Dst Or Src;
    16 : Rop2C := 15;
  Else
    Rop2C := Src;
  End;
End;

{ un point (coordonnees du contexte) }
Procedure TPix(X, Y, C : LongInt);
Var I : LongInt;
Begin
  If (X < ZX1) Or (Y < ZY1) Or (X >= ZX2) Or (Y >= ZY2) Then Exit;
  If TBits <> 0 Then
  Begin
    I := TBits + Y * TW + X;
    If CurRop = 13 Then PB(I)^ := C Else PB(I)^ := Rop2C(PB(I)^, C);
    If TMono Then
    Begin
      If PB(I)^ >= 8 Then PB(I)^ := 15 Else PB(I)^ := 0;
    End;
  End
  Else
  Begin
    X := X + TOx; Y := Y + TOy;
    I := PixIdx(X, Y);
    If (CW <> 0) And (OwnMap^[I] <> CW) Then Exit;
    If CurRop = 13 Then Fb^[I] := C Else Fb^[I] := Rop2C(Fb^[I], C);
  End;
End;

Function TGet(X, Y : LongInt) : LongInt;
Begin
  TGet := 0;
  If TBits <> 0 Then
  Begin
    If (X >= 0) And (Y >= 0) And (X < TW) And (Y < TH) Then TGet := PB(TBits + Y * TW + X)^;
  End
  Else
  Begin
    X := X + TOx; Y := Y + TOy;
    If (X >= 0) And (Y >= 0) And (X < ScrW) And (Y < ScrH) Then TGet := Fb^[PixIdx(X, Y)];
  End;
End;

Procedure TDone(X1, Y1, X2, Y2 : LongInt);
Begin
  If TBits = 0 Then Dirty(X1 + TOx, Y1 + TOy, X2 + TOx, Y2 + TOy);
End;

{ ---- pinceaux ---- }

Const
  HatchPat : Array[0..5, 0..7] Of Byte = (
    ($00, $00, $00, $00, $FF, $00, $00, $00),    { HS_HORIZONTAL }
    ($08, $08, $08, $08, $08, $08, $08, $08),    { HS_VERTICAL }
    ($80, $40, $20, $10, $08, $04, $02, $01),    { HS_FDIAGONAL }
    ($01, $02, $04, $08, $10, $20, $40, $80),    { HS_BDIAGONAL }
    ($08, $08, $08, $08, $FF, $08, $08, $08),    { HS_CROSS }
    ($81, $42, $24, $18, $18, $24, $42, $81));   { HS_DIAGCROSS }

Var
  BrKind, BrCol, BrHatch, BrBits, BrBk : LongInt;
  BrBmW, BrBmH, BrStride : LongInt;
  BrNull : Boolean;

{ prepare le pinceau G (indice) pour le contexte D }
Procedure BrushSet(D, G : LongInt);
Var B : LongInt;
Begin
  BrNull := True;
  If G < 0 Then Exit;
  If GKind[G] <> OB_BRUSH Then Exit;
  BrKind := GStyle[G];
  If BrKind = 1 Then Exit;                       { BS_NULL }
  BrNull := False;
  BrCol := Nearest(GColor[G]);
  BrHatch := GA[G];
  If D >= 0 Then BrBk := Nearest(DcBkC[D]) Else BrBk := C_WHITE;
  If (BrKind = 3) Or (BrKind = 5) Then
  Begin
    B := GOf(GBits[G]);
    If B < 0 Then
    Begin
      BrKind := 0;
      Exit;
    End;
    BrBits := GBits[B]; BrBmW := GA[B]; BrBmH := GB[B]; BrStride := GA[B];
    If BrBmW > 8 Then BrBmW := 8;
    If BrBmH > 8 Then BrBmH := 8;
  End;
End;

{ couleur du pinceau au point (ecran ou bitmap) }
Function BrAt(X, Y : LongInt) : LongInt;
Begin
  Case BrKind Of
    2 : If (HatchPat[BrHatch Mod 6, Y And 7] And ($80 Shr (X And 7))) <> 0 Then BrAt := BrCol Else BrAt := BrBk;
    3, 5 : BrAt := PB(BrBits + (Y Mod BrBmH) * BrStride + (X Mod BrBmW))^;
  Else
    BrAt := BrCol;
  End;
End;

{ remplir un rectangle (points du contexte, X2/Y2 exclus) avec le pinceau }
Procedure TFillBr(X1, Y1, X2, Y2 : LongInt);
Var X, Y, I : LongInt;
Begin
  If BrNull Then Exit;
  If X1 < ZX1 Then X1 := ZX1;
  If Y1 < ZY1 Then Y1 := ZY1;
  If X2 > ZX2 Then X2 := ZX2;
  If Y2 > ZY2 Then Y2 := ZY2;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  If (BrKind = 0) And (CurRop = 13) Then
  Begin
    If TBits <> 0 Then
    Begin
      For Y := Y1 To Y2 - 1 Do FillChar(PB(TBits + Y * TW + X1)^, X2 - X1, BrCol);
      If TMono Then
        For Y := Y1 To Y2 - 1 Do
          For X := X1 To X2 - 1 Do
            If PB(TBits + Y * TW + X)^ >= 8 Then PB(TBits + Y * TW + X)^ := 15 Else PB(TBits + Y * TW + X)^ := 0;
    End
    Else If CW = 0 Then
    Begin
      For Y := Y1 To Y2 - 1 Do FillChar(Fb^[PixIdx(X1 + TOx, Y + TOy)], X2 - X1, BrCol);
    End
    Else
      For Y := Y1 To Y2 - 1 Do
      Begin
        I := PixIdx(X1 + TOx, Y + TOy);
        For X := X1 To X2 - 1 Do
        Begin
          If OwnMap^[I] = CW Then Fb^[I] := BrCol;
          Inc(I);
        End;
      End;
  End
  Else
    For Y := Y1 To Y2 - 1 Do
      For X := X1 To X2 - 1 Do TPix(X, Y, BrAt(X + TOx, Y + TOy));
  TDone(X1, Y1, X2, Y2);
End;

{ ---- stylos et lignes ---- }

Var
  PnCol, PnW, PnStyle, PnCount : LongInt;
  PnNull : Boolean;

Procedure PenSet(G : LongInt);
Begin
  PnNull := True;
  If (G < 0) Or (GKind[G] <> OB_PEN) Then Exit;
  PnStyle := GStyle[G];
  If PnStyle = 5 Then Exit;
  PnNull := False;
  PnCol := Nearest(GColor[G]);
  PnW := GWidth[G];
  If PnW < 1 Then PnW := 1;
  PnCount := 0;
End;

Procedure PenDot(X, Y : LongInt);
Var On : Boolean; I, J, H : LongInt;
Begin
  Inc(PnCount);
  Case PnStyle Of
    1 : On := (PnCount Mod 24) < 18;
    2 : On := (PnCount Mod 6) < 3;
    3 : On := ((PnCount Mod 30) < 18) Or (((PnCount Mod 30) >= 21) And ((PnCount Mod 30) < 24));
    4 : On := ((PnCount Mod 36) < 18) Or (((PnCount Mod 36) >= 21) And ((PnCount Mod 36) < 24)) Or
              (((PnCount Mod 36) >= 27) And ((PnCount Mod 36) < 30));
  Else
    On := True;
  End;
  If Not On Then Exit;
  If PnW = 1 Then TPix(X, Y, PnCol)
  Else
  Begin
    H := PnW Div 2;
    For J := -H To PnW - H - 1 Do
      For I := -H To PnW - H - 1 Do TPix(X + I, Y + J, PnCol);
  End;
End;

{ ligne (points du contexte), le dernier point exclu comme Windows }
Procedure TLine(X1, Y1, X2, Y2 : LongInt; Last : Boolean);
Var Dx, Dy, Sx, Sy, E, E2, Mx1, My1, Mx2, My2 : LongInt;
Begin
  If PnNull Then Exit;
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  Mx1 := Min(X1, X2) - PnW; My1 := Min(Y1, Y2) - PnW;
  Mx2 := Max(X1, X2) + PnW + 1; My2 := Max(Y1, Y2) + PnW + 1;
  While True Do
  Begin
    If (X1 = X2) And (Y1 = Y2) Then
    Begin
      If Last Then PenDot(X1, Y1);
      Break;
    End;
    PenDot(X1, Y1);
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy; X1 := X1 + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx; Y1 := Y1 + Sy;
    End;
  End;
  TDone(Mx1, My1, Mx2, My2);
End;

{ ---- polygones (remplissage par lignes de balayage) ---- }

Const
  MaxPts = 1024;

Var
  PtX, PtY : Array[0..MaxPts] Of LongInt;
  PtN : LongInt;
  Xs : Array[0..MaxPts] Of LongInt;

Procedure PolyFill(Winding : Boolean);
Var Y, Ymin, Ymax, I, J, N, X1, Y1, X2, Y2, T, K : LongInt; Dir : Array[0..MaxPts] Of LongInt;
Begin
  If (PtN < 3) Or BrNull Then Exit;
  Ymin := PtY[0]; Ymax := PtY[0];
  For I := 1 To PtN - 1 Do
  Begin
    If PtY[I] < Ymin Then Ymin := PtY[I];
    If PtY[I] > Ymax Then Ymax := PtY[I];
  End;
  If Ymin < ZY1 Then Ymin := ZY1;
  If Ymax > ZY2 - 1 Then Ymax := ZY2 - 1;
  For Y := Ymin To Ymax Do
  Begin
    N := 0;
    For I := 0 To PtN - 1 Do
    Begin
      J := (I + 1) Mod PtN;
      X1 := PtX[I]; Y1 := PtY[I]; X2 := PtX[J]; Y2 := PtY[J];
      If Y1 = Y2 Then Continue;
      K := 1;
      If Y1 > Y2 Then
      Begin
        T := X1; X1 := X2; X2 := T;
        T := Y1; Y1 := Y2; Y2 := T;
        K := -1;
      End;
      If (Y >= Y1) And (Y < Y2) And (N < MaxPts) Then
      Begin
        Xs[N] := X1 + (Y - Y1) * (X2 - X1) Div (Y2 - Y1);
        Dir[N] := K;
        Inc(N);
      End;
    End;
    { tri }
    For I := 1 To N - 1 Do
    Begin
      T := Xs[I]; K := Dir[I]; J := I - 1;
      While (J >= 0) And (Xs[J] > T) Do
      Begin
        Xs[J + 1] := Xs[J]; Dir[J + 1] := Dir[J];
        Dec(J);
      End;
      Xs[J + 1] := T; Dir[J + 1] := K;
    End;
    If Winding Then
    Begin
      K := 0;
      For I := 0 To N - 2 Do
      Begin
        K := K + Dir[I];
        If K <> 0 Then TFillBr(Xs[I], Y, Xs[I + 1], Y + 1);
      End;
    End
    Else
    Begin
      I := 0;
      While I + 1 < N Do
      Begin
        TFillBr(Xs[I], Y, Xs[I + 1], Y + 1);
        I := I + 2;
      End;
    End;
  End;
End;

Procedure PolyOutline(Closed : Boolean);
Var I : LongInt;
Begin
  If PnNull Or (PtN < 2) Then Exit;
  For I := 0 To PtN - 2 Do TLine(PtX[I], PtY[I], PtX[I + 1], PtY[I + 1], False);
  If Closed Then TLine(PtX[PtN - 1], PtY[PtN - 1], PtX[0], PtY[0], False)
  Else TLine(PtX[PtN - 2], PtY[PtN - 2], PtX[PtN - 1], PtY[PtN - 1], True);
End;

{ points d'une ellipse inscrite dans le rectangle (X1,Y1)-(X2,Y2) }
Procedure EllipsePts(X1, Y1, X2, Y2 : LongInt);
Var I, Cx, Cy, Rx, Ry : LongInt; A : Real;
Begin
  PtN := 0;
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  Rx := (X2 - X1) Div 2; Ry := (Y2 - Y1) Div 2;
  If (Rx > 2000) Or (Ry > 2000) Then Exit;
  For I := 0 To 71 Do
  Begin
    A := I * 2 * Pi / 72;
    PtX[PtN] := Cx + Round(Rx * Cos(A));
    PtY[PtN] := Cy + Round(Ry * Sin(A));
    Inc(PtN);
  End;
End;

Function ArcTan2Safe(Y, X : Real) : Real;
Var A : Real;
Begin
  If Abs(X) < 1.0E-9 Then
  Begin
    If Y >= 0 Then A := Pi / 2 Else A := -Pi / 2;
  End
  Else
  Begin
    A := ArcTan(Y / X);
    If X < 0 Then A := A + Pi;
  End;
  If A < 0 Then A := A + 2 * Pi;
  ArcTan2Safe := A;
End;

{ points d'un arc (de l'angle du point 1 a celui du point 2, sens trigo) }
Procedure ArcPts(X1, Y1, X2, Y2, Xa, Ya, Xb, Yb : LongInt; AddCenter : Boolean);
Var Cx, Cy, Rx, Ry, I, N : LongInt; A1, A2, A : Real;
Begin
  PtN := 0;
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  Rx := (X2 - X1) Div 2; Ry := (Y2 - Y1) Div 2;
  If (Rx <= 0) Or (Ry <= 0) Or (Rx > 2000) Or (Ry > 2000) Then Exit;
  If (Xa = Cx) And (Ya = Cy) Then A1 := 0 Else A1 := ArcTan2Safe(-(Ya - Cy) / Ry, (Xa - Cx) / Rx);
  If (Xb = Cx) And (Yb = Cy) Then A2 := 0 Else A2 := ArcTan2Safe(-(Yb - Cy) / Ry, (Xb - Cx) / Rx);
  If A2 <= A1 Then A2 := A2 + 2 * Pi;
  N := Round((A2 - A1) * 12) + 2;
  If N > 200 Then N := 200;
  For I := 0 To N Do
  Begin
    A := A1 + (A2 - A1) * I / N;
    PtX[PtN] := Cx + Round(Rx * Cos(A));
    PtY[PtN] := Cy - Round(Ry * Sin(A));
    Inc(PtN);
  End;
  If AddCenter Then
  Begin
    PtX[PtN] := Cx; PtY[PtN] := Cy;
    Inc(PtN);
  End;
End;

{ ---- texte ---- }

Var
  FtScale, FtBold, FtItal, FtUnder, FtStrike, FtCw, FtCh : LongInt;

Procedure FontSet(G : LongInt);
Var H : LongInt;
Begin
  FtScale := 1; FtBold := 0; FtItal := 0; FtUnder := 0; FtStrike := 0;
  If (G >= 0) And (GKind[G] = OB_FONT) Then
  Begin
    H := Abs(GA[G]);
    If H >= 44 Then FtScale := 3
    Else If H >= 26 Then FtScale := 2;
    If GB[G] >= 600 Then FtBold := 1;
    FtItal := GC[G] And 1;
    FtUnder := (GC[G] Shr 1) And 1;
    FtStrike := (GC[G] Shr 2) And 1;
  End;
  FtCw := 8 * FtScale;
  FtCh := 16 * FtScale;
End;

{ un caractere a (X,Y) en points du contexte }
Procedure TChar(X, Y, Ch, Fg : LongInt);
Var R, B, Bits, Sx, Sy, Ox : LongInt;
Begin
  If (X + FtCw + 1 <= ZX1) Or (X >= ZX2) Or (Y + FtCh <= ZY1) Or (Y >= ZY2) Then Exit;
  For R := 0 To 15 Do
  Begin
    Bits := Font[GlyphMap[Ch And 255] * 16 + R];
    If Bits <> 0 Then
      For B := 0 To 7 Do
        If (Bits And ($80 Shr B)) <> 0 Then
          For Sy := 0 To FtScale - 1 Do
            For Sx := 0 To FtScale - 1 Do
            Begin
              Ox := 0;
              If FtItal <> 0 Then Ox := (15 - R) Div 4;
              TPix(X + B * FtScale + Sx + Ox, Y + R * FtScale + Sy, Fg);
              If FtBold <> 0 Then TPix(X + B * FtScale + Sx + Ox + 1, Y + R * FtScale + Sy, Fg);
            End;
  End;
End;

Function DcTextW(S : String) : LongInt;
Begin
  DcTextW := TextW(S, False) * FtScale;
End;

{ texte en points du contexte ; Bg < 0 : transparent }
Procedure TText(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var I, W : LongInt;
Begin
  W := Length(S) * FtCw;
  If Bg >= 0 Then
  Begin
    BrKind := 0; BrCol := Bg; BrNull := False;
    TFillBr(X, Y, X + W, Y + FtCh);
  End;
  For I := 1 To Length(S) Do
    If S[I] <> #9 Then TChar(X + (I - 1) * FtCw, Y, Ord(S[I]), Fg);
  If FtUnder <> 0 Then
    For I := 0 To W - 1 Do TPix(X + I, Y + FtCh - 2, Fg);
  If FtStrike <> 0 Then
    For I := 0 To W - 1 Do TPix(X + I, Y + FtCh Div 2, Fg);
  TDone(X, Y, X + W + 2, Y + FtCh);
End;

{ ---- bitmaps : copie avec operation raster ---- }

{ operation ternaire (ROP3, octet haut) sur les 4 bits d'un indice }
Function Rop3(R, P, S, D : LongInt) : LongInt;
Var B, V, K : LongInt;
Begin
  Case R Of
    $CC : Rop3 := S;
    $F0 : Rop3 := P;
    $66 : Rop3 := S Xor D;
    $88 : Rop3 := S And D;
    $EE : Rop3 := S Or D;
    $00 : Rop3 := 0;
    $FF : Rop3 := 15;
    $55 : Rop3 := (Not D) And 15;
    $33 : Rop3 := (Not S) And 15;
    $5A : Rop3 := P Xor D;
    $AA : Rop3 := D;
  Else
    V := 0;
    For B := 0 To 3 Do
    Begin
      K := (((P Shr B) And 1) Shl 2) Or (((S Shr B) And 1) Shl 1) Or ((D Shr B) And 1);
      If ((R Shr K) And 1) <> 0 Then V := V Or (1 Shl B);
    End;
    Rop3 := V;
  End;
End;

Function RopUsesSrc(R : LongInt) : Boolean;
Begin
  RopUsesSrc := ((R Shr 2) And $33) <> (R And $33);
End;

Function RopUsesPat(R : LongInt) : Boolean;
Begin
  RopUsesPat := ((R Shr 4) And $0F) <> (R And $0F);
End;

{ ==================================================================== }
{ Partie 6 (suite) - USER : classes, creation, messages, entrees       }
{ ==================================================================== }

Const
  MaxCls = 64;
  CS_VREDRAW = 1; CS_HREDRAW = 2; CS_DBLCLKS = 8; CS_OWNDC = $20; CS_GLOBALCLASS = $4000; CS_PARENTDC = $80; CS_SAVEBITS = $800;
  NP_BUTTON = 1; NP_EDIT = 2; NP_STATIC = 3; NP_LISTBOX = 4; NP_SCROLLBAR = 5; NP_COMBOBOX = 6;
  NP_DIALOG = 7; NP_MDICLIENT = 8; NP_MENU = 9; NP_COMBOLBOX = 10; NP_DESKTOP = 11;
  { gestionnaire de programmes et accessoires (partie 16) }
  NP_PROGMAN = 12; NP_PMGROUP = 13; NP_NOTEPAD = 14; NP_CLOCK = 15; NP_CALC = 16; NP_TAQUIN = 17;
  NP_FILEMAN = 18;
  NNative = 19;
  SqLen = 128;
  MaxTimer = 64;
  VK_LBUTTON = 1; VK_RBUTTON = 2; VK_CANCEL = 3; VK_MBUTTON = 4; VK_BACK = 8; VK_TAB = 9;
  VK_RETURN = $0D; VK_SHIFT = $10; VK_CONTROL = $11; VK_MENU = $12; VK_PAUSE = $13;
  VK_CAPITAL = $14; VK_ESCAPE = $1B; VK_SPACE = $20; VK_PRIOR = $21; VK_NEXT = $22;
  VK_END = $23; VK_HOME = $24; VK_LEFT = $25; VK_UP = $26; VK_RIGHT = $27; VK_DOWN = $28;
  VK_INSERT = $2D; VK_DELETE = $2E; VK_F1 = $70; VK_F4 = $73; VK_F10 = $79;

Var
  ClsUsed : Array[0..MaxCls - 1] Of Boolean;
  ClsName : Array[0..MaxCls - 1] Of String[31];
  ClsStyle, ClsProc, ClsCbCls, ClsCbWnd, ClsInst, ClsIcon, ClsCursor, ClsBrush, ClsMenu, ClsExtra : Array[0..MaxCls - 1] Of LongInt;
  ClsGlobal : Array[0..MaxCls - 1] Of Boolean;
  NativeFp : Array[0..NNative - 1] Of LongInt;    { adresse 16:16 des procedures natives }
  { file des entrees (souris, clavier) : remplie par le fil de l'affichage }
  SqK, SqA, SqB, SqC, SqT : Array[0..SqLen - 1] Of LongInt;
  SqHead, SqTail : LongInt;
  MouseX, MouseY, MouseBtn, KeyShift : LongInt;
  KeyDown : Array[0..255] Of Boolean;
  HostReq : LongInt;         { demande au fil de l'hote (3 : liste des taches) }
  DeskClkT : LongInt;
  LastClkT, LastClkX, LastClkY, LastClkW, LastClkMsg : LongInt;
  LastKeyChar, LastKeyLp : Array[0..MaxTask - 1] Of LongInt;
  TmUsed : Array[0..MaxTimer - 1] Of Boolean;
  TmWnd, TmId, TmMs, TmNext, TmProc, TmTask : Array[0..MaxTimer - 1] Of LongInt;
  CaretW, CaretX, CaretY, CaretCW, CaretCH, CaretShow, CaretOn, CaretT : LongInt;
  NextDefX, NextDefY : LongInt;
  MenuLoopOn : Boolean;
  ModalOwner : LongInt;

Function NativeProcCall(K, W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Procedure FreeCtlData(W : LongInt); Forward;
Function DefWnd(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function SendMsg(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Procedure DestroyWin(W : LongInt); Forward;
Procedure SetActive(W : LongInt; Click : Boolean); Forward;
Procedure SetFocusW(W : LongInt); Forward;
Function LoadMenuRes(M, Name : LongInt) : LongInt; Forward;
Procedure FreeMenu(H : LongInt); Forward;

{ ---- texte des fenetres (memoire de l'hote) ---- }

Procedure SetWText(W : LongInt; A, N : LongInt);
Var P : Pointer; Cap : LongInt;
Begin
  If N < 0 Then N := 0;
  If N > 32000 Then N := 32000;
  If (WTxt[W] = 0) Or (WTxtCap[W] < N + 1) Then
  Begin
    If WTxt[W] <> 0 Then FreeMem(Pointer(WTxt[W]), WTxtCap[W]);
    Cap := (N + 64) And Not 63;
    GetMem(P, Cap);
    WTxt[W] := LongInt(P);
    WTxtCap[W] := Cap;
  End;
  If (N > 0) And (A <> 0) Then MemCopy(A, WTxt[W], N);
  PB(WTxt[W] + N)^ := 0;
  WTxtLen[W] := N;
End;

Procedure SetWStr(W : LongInt; S : String);
Var B : Array[0..255] Of Byte;
Begin
  PutZ(LongInt(@B), S, 256);
  SetWText(W, LongInt(@B), Length(S));
End;

Function WText(W : LongInt) : String;
Var S : String; I, N : LongInt;
Begin
  S := '';
  If (W > 0) And (WTxt[W] <> 0) Then
  Begin
    N := WTxtLen[W];
    If N > 255 Then N := 255;
    For I := 0 To N - 1 Do S := S + Chr(PB(WTxt[W] + I)^);
  End;
  WText := S;
End;

{ ---- classes ---- }

Function ClassName_(Fp : LongInt) : String;
Begin
  If (Fp And LongInt($FFFF0000)) = 0 Then ClassName_ := '#' + IStr(Fp And $FFFF)
  Else ClassName_ := UpStr(FarStr(Fp));
End;

Function FindClass(N : String; Inst : LongInt) : LongInt;
Var I, M1, M2 : LongInt;
Begin
  FindClass := -1;
  N := UpStr(N);
  M1 := ModOfHandle(Inst);
  For I := 0 To MaxCls - 1 Do
    If ClsUsed[I] And (ClsName[I] = N) And Not ClsGlobal[I] Then
    Begin
      M2 := ModOfHandle(ClsInst[I]);
      If (ClsInst[I] = Inst) Or ((M1 >= 0) And (M1 = M2)) Then
      Begin
        FindClass := I;
        Exit;
      End;
    End;
  For I := 0 To MaxCls - 1 Do
    If ClsUsed[I] And (ClsName[I] = N) And ClsGlobal[I] Then
    Begin
      FindClass := I;
      Exit;
    End;
  { classe privee d'une autre instance (dernier recours) }
  For I := 0 To MaxCls - 1 Do
    If ClsUsed[I] And (ClsName[I] = N) Then
    Begin
      FindClass := I;
      Exit;
    End;
End;

Function AddClass(N : String; Style, Proc, CbC, CbW, Inst, Icon, Cur, Br, Menu : LongInt; Glob : Boolean) : LongInt;
Var I : LongInt; P : Pointer;
Begin
  AddClass := -1;
  N := UpStr(N);
  For I := 0 To MaxCls - 1 Do
    If ClsUsed[I] And (ClsName[I] = N) And (ClsInst[I] = Inst) Then Exit;
  For I := 0 To MaxCls - 1 Do
    If Not ClsUsed[I] Then
    Begin
      ClsUsed[I] := True;
      ClsName[I] := N; ClsStyle[I] := Style; ClsProc[I] := Proc;
      ClsCbCls[I] := CbC; ClsCbWnd[I] := CbW; ClsInst[I] := Inst; ClsIcon[I] := Icon;
      ClsCursor[I] := Cur; ClsBrush[I] := Br; ClsMenu[I] := Menu; ClsGlobal[I] := Glob;
      GetMem(P, 64);
      FillChar(P^, 64, 0);
      ClsExtra[I] := LongInt(P);
      AddClass := I;
      Exit;
    End;
End;

Function ClassIcon(W : LongInt) : LongInt;
Begin
  If (WClass[W] >= 0) And ClsUsed[WClass[W]] Then ClassIcon := ClsIcon[WClass[W]] Else ClassIcon := 0;
End;

{ ---- procedure d'une fenetre ---- }

Function NativeOf(Fp : LongInt) : LongInt;
Var S : LongInt;
Begin
  NativeOf := -1;
  If ((Fp Shr 16) And $FFFF) <> ThunkSel Then Exit;
  S := (Fp And $FFFF) Div 16;
  If (S >= NativeBase) And (S < NativeBase + NNative) Then NativeOf := S - NativeBase;
End;

Function CallProc(Fp, W, Msg, Wp, Lp : LongInt) : LongInt;
Var K, Ds : LongInt;
Begin
  K := NativeOf(Fp);
  If K >= 0 Then
  Begin
    CallProc := NativeProcCall(K, W, Msg, Wp, Lp);
    Exit;
  End;
  If (W > 0) And (WTask[W] >= 0) And TkDying[WTask[W]] Then
  Begin
    CallProc := DefWnd(W, Msg, Wp, Lp);
    Exit;
  End;
  CArg[0] := HW(W); CArg[1] := Msg And $FFFF; CArg[2] := Wp And $FFFF;
  CArg[3] := (Lp Shr 16) And $FFFF; CArg[4] := Lp And $FFFF;
  Ds := 0;
  If W > 0 Then Ds := WInst[W];
  If (Ds = 0) And (CurT >= 0) Then Ds := TkInst[CurT];
  CallProc := Call16(Fp, Ds, 5);
End;

Function SendMsg(W, Msg, Wp, Lp : LongInt) : LongInt;
Begin
  SendMsg := 0;
  If (W <= 0) Or Not WUsed[W] Then Exit;
  If W = 1 Then
  Begin
    SendMsg := NativeProcCall(NP_DESKTOP, W, Msg, Wp, Lp);
    Exit;
  End;
  SendMsg := CallProc(WProc[W], W, Msg, Wp, Lp);
End;

Function PostMsgT(T, H, Msg, Wp, Lp : LongInt) : Boolean;
Var N : LongInt;
Begin
  PostMsgT := False;
  If (T < 0) Or (T >= MaxTask) Or Not TkUsed[T] Then Exit;
  N := (QTail[T] + 1) Mod QLen;
  If N = QHead[T] Then Exit;
  QH[T, QTail[T]] := H; QM[T, QTail[T]] := Msg; QW[T, QTail[T]] := Wp And $FFFF; QL[T, QTail[T]] := Lp;
  QT[T, QTail[T]] := KTicks; QP[T, QTail[T]] := MkLong(MouseX, MouseY);
  QTail[T] := N;
  PostMsgT := True;
End;

Function PostMsg(W, Msg, Wp, Lp : LongInt) : Boolean;
Begin
  PostMsg := False;
  If (W <= 1) Or Not WUsed[W] Then Exit;
  PostMsg := PostMsgT(WTask[W], HW(W), Msg, Wp, Lp);
End;

{ ---- creation et destruction ---- }

Procedure OffsetTree(W, Dx, Dy : LongInt);
Var C : LongInt;
Begin
  WX1[W] := WX1[W] + Dx; WX2[W] := WX2[W] + Dx; WY1[W] := WY1[W] + Dy; WY2[W] := WY2[W] + Dy;
  WCX1[W] := WCX1[W] + Dx; WCX2[W] := WCX2[W] + Dx; WCY1[W] := WCY1[W] + Dy; WCY2[W] := WCY2[W] + Dy;
  If WUpd[W] Then
  Begin
    WUx1[W] := WUx1[W] + Dx; WUx2[W] := WUx2[W] + Dx; WUy1[W] := WUy1[W] + Dy; WUy2[W] := WUy2[W] + Dy;
  End;
  C := WChild[W];
  While C <> 0 Do
  Begin
    OffsetTree(C, Dx, Dy);
    C := WNext[C];
  End;
End;

Function NewWin : LongInt;
Var I, J : LongInt; P : Pointer;
Begin
  NewWin := 0;
  For I := 2 To MaxWin Do
    If Not WUsed[I] Then
    Begin
      WUsed[I] := True;
      WParent[I] := 0; WOwner[I] := 0; WChild[I] := 0; WNext[I] := 0; WStyle[I] := 0; WExStyle[I] := 0;
      WClass[I] := -1; WProc[I] := 0; WInst[I] := 0; WIdM[I] := 0; WMenu[I] := 0; WTask[I] := CurT;
      WTxtLen[I] := 0; WUpd[I] := False; WErase[I] := False;
      WUser[I] := 0; WUser2[I] := 0; WUser3[I] := 0; WState[I] := 0; WFont[I] := 0; WCtl[I] := 0;
      WDestroying[I] := False;
      For J := 0 To 1 Do
      Begin
        WSbMin[I, J] := 0; WSbMax[I, J] := 100; WSbPos[I, J] := 0;
      End;
      For J := 0 To 3 Do
      Begin
        WPropA[I, J] := 0; WPropV[I, J] := 0;
      End;
      If WExtra[I] = 0 Then
      Begin
        GetMem(P, 64);
        WExtra[I] := LongInt(P);
      End;
      FillChar(PB(WExtra[I])^, 64, 0);
      NewWin := I;
      Exit;
    End;
  Log('Table des fenetres pleine');
End;

{ CREATESTRUCT dans l'espace de travail }
Function MakeCS(W, Param, Cls, Name : LongInt) : LongInt;
Var P, A : LongInt;
Begin
  P := XAlloc(34);
  A := Lin(P);
  WrL(A, Param);
  WrW(A + 4, WInst[W]);
  WrW(A + 6, WIdM[W]);
  If WMenu[W] <> 0 Then WrW(A + 6, WMenu[W]);
  WrW(A + 8, HW(WParent[W]));
  If Not IsChild_(W) Then WrW(A + 8, HW(WOwner[W]));
  WrW(A + 10, WY2[W] - WY1[W]);
  WrW(A + 12, WX2[W] - WX1[W]);
  If IsChild_(W) Then
  Begin
    WrW(A + 14, WY1[W] - WCY1[WParent[W]]);
    WrW(A + 16, WX1[W] - WCX1[WParent[W]]);
  End
  Else
  Begin
    WrW(A + 14, WY1[W]);
    WrW(A + 16, WX1[W]);
  End;
  WrL(A + 18, WStyle[W]);
  WrL(A + 22, Name);
  WrL(A + 26, Cls);
  WrL(A + 30, WExStyle[W]);
  MakeCS := P;
End;

Procedure SendSizeMove(W : LongInt);
Var K : LongInt;
Begin
  K := 0;
  If (WStyle[W] And WS_MINIMIZE) <> 0 Then K := 1
  Else If (WStyle[W] And WS_MAXIMIZE) <> 0 Then K := 2;
  Dummy := SendMsg(W, WM_SIZE, K, MkLong(WCX2[W] - WCX1[W], WCY2[W] - WCY1[W]));
  If IsChild_(W) Then Dummy := SendMsg(W, WM_MOVE, 0, MkLong(WCX1[W] - WCX1[WParent[W]], WCY1[W] - WCY1[WParent[W]]))
  Else Dummy := SendMsg(W, WM_MOVE, 0, MkLong(WCX1[W], WCY1[W]));
End;

Procedure ShowWin(W, Cmd : LongInt); Forward;

{ CreateWindowEx ; rend le numero de fenetre (0 si echec) }
Function CreateWin(ExSt, ClsFp, NameFp, Style, X, Y, Cx, Cy, Parent, Menu, Inst, Param : LongInt) : LongInt;
Var C, W, P, M, Mk, Cs, Pw, R : LongInt; Vis : Boolean; Nm : String;
Begin
  CreateWin := 0;
  Nm := ClassName_(ClsFp);
  C := FindClass(Nm, Inst);
  If C < 0 Then
  Begin
    Log('CreateWindow : classe inconnue ' + Nm);
    Exit;
  End;
  W := NewWin;
  If W = 0 Then Exit;
  Pw := WOf(Parent);
  If ((Style And WS_CHILD) <> 0) And (Pw = 0) Then
  Begin
    WUsed[W] := False;
    Exit;
  End;
  Vis := (Style And WS_VISIBLE) <> 0;
  WStyle[W] := Style And Not WS_VISIBLE;
  WExStyle[W] := ExSt;
  WClass[W] := C;
  WProc[W] := ClsProc[C];
  If Inst = 0 Then Inst := ClsInst[C];
  WInst[W] := Inst;
  If CurT >= 0 Then WTask[W] := CurT;
  If (Style And WS_CHILD) <> 0 Then
  Begin
    WIdM[W] := Menu And $FFFF;
    P := Pw;
    If WTask[P] >= 0 Then WTask[W] := WTask[P];
    If X = -32768 Then X := 0;
    If Y = -32768 Then Y := 0;
    If Cx = -32768 Then Cx := 100;
    If Cy = -32768 Then Cy := 100;
    WX1[W] := WCX1[P] + X; WY1[W] := WCY1[P] + Y;
  End
  Else
  Begin
    P := 1;
    If Pw > 0 Then WOwner[W] := TopOf(Pw);
    If (Menu And $FFFF) <> 0 Then WMenu[W] := Menu And $FFFF
    Else If (ClsMenu[C] <> 0) And ((Style And WS_POPUP) = 0) Then
    Begin
      M := ModOfHandle(Inst);
      If M >= 0 Then WMenu[W] := LoadMenuRes(M, ClsMenu[C]);
    End;
    If (X = -32768) Or ((Style And WS_POPUP) = 0) And (X = -32768) Then
    Begin
      X := NextDefX; Y := NextDefY;
      NextDefX := NextDefX + 24; NextDefY := NextDefY + 24;
      If NextDefY > ScrH Div 3 Then
      Begin
        NextDefX := 16; NextDefY := 16;
      End;
    End;
    If (Cx = -32768) Or (Cx = 0) And (Cy = 0) And ((Style And WS_POPUP) = 0) Then
    Begin
      Cx := ScrW * 3 Div 4; Cy := ScrH * 3 Div 4;
      If X + Cx > ScrW Then Cx := ScrW - X;
      If Y + Cy > ScrH Then Cy := ScrH - Y;
    End;
    If Y = -32768 Then Y := NextDefY;
    WX1[W] := X; WY1[W] := Y;
  End;
  If Cx < 0 Then Cx := 0;
  If Cy < 0 Then Cy := 0;
  WX2[W] := WX1[W] + Cx; WY2[W] := WY1[W] + Cy;
  WRx1[W] := WX1[W]; WRy1[W] := WY1[W]; WRx2[W] := WX2[W]; WRy2[W] := WY2[W];
  CalcClient(W);
  LinkAt(W, P, True);
  If (NameFp And LongInt($FFFF0000)) <> 0 Then SetWText(W, Lin(NameFp), StrLenZ(Lin(NameFp)))
  Else SetWStr(W, '');
  { creation : WM_NCCREATE, WM_CREATE }
  Mk := XMark;
  Cs := MakeCS(W, Param, ClsFp, NameFp);
  R := SendMsg(W, WM_NCCREATE, 0, Cs);
  If WUsed[W] And (R <> 0) Then R := SendMsg(W, WM_CREATE, 0, Cs) Else R := -1;
  XRelease(Mk);
  If Not WUsed[W] Then Exit;
  If S16(R) = -1 Then
  Begin
    DestroyWin(W);
    Exit;
  End;
  SendSizeMove(W);
  If Not WUsed[W] Then Exit;
  If IsChild_(W) And ((ExSt And 4) = 0) Then
    Dummy := SendMsg(P, WM_PARENTNOTIFY, WM_CREATE, MkLong(HW(W), WIdM[W]));
  If Not WUsed[W] Then Exit;
  If Vis Then
  Begin
    If (Style And WS_MAXIMIZE) <> 0 Then ShowWin(W, 3)
    Else If (Style And WS_MINIMIZE) <> 0 Then ShowWin(W, 2)
    Else ShowWin(W, 1);
  End;
  CreateWin := W;
End;

Procedure KillTimersOf(W : LongInt);
Var I : LongInt;
Begin
  For I := 0 To MaxTimer - 1 Do
    If TmUsed[I] And (TmWnd[I] = W) Then TmUsed[I] := False;
End;

Procedure HideCaretNow; Forward;

Procedure DestroyRec(W : LongInt);
Var C, N, I : LongInt;
Begin
  If Not WUsed[W] Or WDestroying[W] Then Exit;
  WDestroying[W] := True;
  Dummy := SendMsg(W, WM_DESTROY, 0, 0);
  C := WChild[W];
  While C <> 0 Do
  Begin
    N := WNext[C];
    DestroyRec(C);
    C := N;
  End;
  Dummy := SendMsg(W, WM_NCDESTROY, 0, 0);
  FreeCtlData(W);
  KillTimersOf(W);
  If CaretW = W Then
  Begin
    HideCaretNow;
    CaretW := 0;
  End;
  If CaptureW = W Then CaptureW := 0;
  If FocusW = W Then FocusW := 0;
  If ActiveW = W Then ActiveW := 0;
  If (WMenu[W] <> 0) And Not IsChild_(W) Then FreeMenu(WMenu[W]);
  If WTxt[W] <> 0 Then
  Begin
    FreeMem(Pointer(WTxt[W]), WTxtCap[W]);
    WTxt[W] := 0;
  End;
  Unlink(W);
  WUsed[W] := False;
  For I := 2 To MaxWin Do
    If WUsed[I] And (WOwner[I] = W) Then WOwner[I] := 0;
End;

{ prochaine fenetre a activer apres W }
Function NextActive(W : LongInt) : LongInt;
Var C : LongInt;
Begin
  NextActive := 0;
  If (WOwner[W] > 1) And WUsed[WOwner[W]] And WVisible(WOwner[W]) And ((WStyle[WOwner[W]] And WS_DISABLED) = 0) Then
  Begin
    NextActive := WOwner[W];
    Exit;
  End;
  C := WChild[1];
  While C <> 0 Do
  Begin
    If (C <> W) And ((WStyle[C] And WS_VISIBLE) <> 0) And ((WStyle[C] And WS_DISABLED) = 0) And
       ((WStyle[C] And WS_MINIMIZE) = 0) And (WClass[C] >= 0) And (WCtl[C] <> NP_MENU) Then
    Begin
      NextActive := C;
      Exit;
    End;
    C := WNext[C];
  End;
End;

Procedure DestroyWin(W : LongInt);
Var X1, Y1, X2, Y2, I, A, Top : LongInt; WasVis, WasAct : Boolean;
Begin
  If (W <= 1) Or Not WUsed[W] Or WDestroying[W] Then Exit;
  { les fenetres possedees d'abord }
  For I := 2 To MaxWin Do
    If WUsed[I] And (WOwner[I] = W) And Not IsChild_(I) And (I <> W) Then DestroyWin(I);
  If Not WUsed[W] Then Exit;
  WasVis := WVisible(W);
  X1 := WX1[W]; Y1 := WY1[W]; X2 := WX2[W]; Y2 := WY2[W];
  Top := TopOf(W);
  WasAct := (Not IsChild_(W)) And (ActiveW = W);
  A := 0;
  If WasAct Then A := NextActive(W);
  If IsChild_(W) And ((WExStyle[W] And 4) = 0) And WUsed[WParent[W]] Then
    Dummy := SendMsg(WParent[W], WM_PARENTNOTIFY, WM_DESTROY, MkLong(HW(W), WIdM[W]));
  If (FocusW <> 0) And WUsed[FocusW] Then
  Begin
    I := FocusW;
    While (I > 1) And (I <> W) Do I := WParent[I];
    If I = W Then
    Begin
      If IsChild_(W) Then SetFocusW(0) Else FocusW := 0;
    End;
  End;
  If WasVis Then WStyle[W] := WStyle[W] And Not WS_VISIBLE;
  MapDirty := True;
  DestroyRec(W);
  If WasVis Then Expose(X1, Y1, X2, Y2);
  If WasAct Then
  Begin
    ActiveW := 0;
    If A <> 0 Then SetActive(A, False);
  End;
End;

{ ---- position, affichage ---- }

Procedure MoveWin(W, X1, Y1, X2, Y2 : LongInt; Repaint : Boolean);
Var Ox1, Oy1, Ox2, Oy2, Ow, Oh : LongInt; Vis : Boolean;
Begin
  If (W <= 1) Or Not WUsed[W] Then Exit;
  Ox1 := WX1[W]; Oy1 := WY1[W]; Ox2 := WX2[W]; Oy2 := WY2[W];
  Ow := WCX2[W] - WCX1[W]; Oh := WCY2[W] - WCY1[W];
  If X2 < X1 Then X2 := X1;
  If Y2 < Y1 Then Y2 := Y1;
  If (Ox1 = X1) And (Oy1 = Y1) And (Ox2 = X2) And (Oy2 = Y2) Then Exit;
  Vis := WVisible(W);
  OffsetTree(W, X1 - Ox1, Y1 - Oy1);
  WX2[W] := X2; WY2[W] := Y2;
  CalcClient(W);
  If Vis Then
  Begin
    MapDirty := True;
    Expose(Min(X1, Ox1), Min(Y1, Oy1), Max(X2, Ox2), Max(Y2, Oy2));
  End;
  If (Ox1 <> X1) Or (Oy1 <> Y1) Or (Ow <> WCX2[W] - WCX1[W]) Or (Oh <> WCY2[W] - WCY1[W]) Then
  Begin
    If (Ow <> WCX2[W] - WCX1[W]) Or (Oh <> WCY2[W] - WCY1[W]) Then
      If (WClass[W] >= 0) And ((ClsStyle[WClass[W]] And (CS_HREDRAW Or CS_VREDRAW)) <> 0) Then
        InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
    SendSizeMove(W);
  End;
End;

Procedure ZTop(W : LongInt);
Var P : LongInt;
Begin
  If (W <= 1) Or Not WUsed[W] Then Exit;
  P := WParent[W];
  If WChild[P] = W Then Exit;
  Unlink(W);
  LinkAt(W, P, True);
  MapDirty := True;
  If WVisible(W) Then Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
End;

{ position d'une icone (fenetre reduite) }
Procedure IconSlot(W : LongInt; Var X, Y : LongInt);
Var N, P, X0, Y0, Wd, Per : LongInt; Used : Boolean; C : LongInt;
Begin
  { fenetre enfant (MDI) : icones en bas de la zone cliente du parent }
  P := 1;
  If IsChild_(W) And WUsed[WParent[W]] Then P := WParent[W];
  X0 := WCX1[P]; Y0 := WCY2[P]; Wd := WCX2[P] - WCX1[P];
  Per := (Wd - 16) Div 76;
  If Per < 1 Then Per := 1;
  N := 0;
  Repeat
    X := X0 + 8 + (N Mod Per) * 76 + 22;
    Y := Y0 - 56 - (N Div Per) * 64;
    Used := False;
    C := WChild[P];
    While C <> 0 Do
    Begin
      If (C <> W) And ((WStyle[C] And WS_MINIMIZE) <> 0) And ((WStyle[C] And WS_VISIBLE) <> 0) And
         (WX1[C] = X) And (WY1[C] = Y) Then Used := True;
      C := WNext[C];
    End;
    Inc(N);
  Until Not Used Or (N > 40);
End;

Procedure ShowWin(W, Cmd : LongInt);
Var WasVis, Act : Boolean; X, Y, F : LongInt;
Begin
  If (W <= 1) Or Not WUsed[W] Then Exit;
  WasVis := (WStyle[W] And WS_VISIBLE) <> 0;
  Case Cmd Of
    0 : Begin
          If Not WasVis Then Exit;
          Dummy := SendMsg(W, WM_SHOWWINDOW, 0, 0);
          WStyle[W] := WStyle[W] And Not WS_VISIBLE;
          MapDirty := True;
          Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
          If ActiveW = W Then
          Begin
            ActiveW := 0;
            X := NextActive(W);
            If X <> 0 Then SetActive(X, False);
          End;
          If (FocusW <> 0) And (TopOf(FocusW) = W) Then FocusW := 0;
          Exit;
        End;
    2, 6, 7 :
        If (WStyle[W] And WS_MINIMIZE) = 0 Then
        Begin
          If (WStyle[W] And WS_MAXIMIZE) = 0 Then
          Begin
            WRx1[W] := WX1[W]; WRy1[W] := WY1[W]; WRx2[W] := WX2[W]; WRy2[W] := WY2[W];
          End;
          WStyle[W] := (WStyle[W] Or WS_MINIMIZE) And Not WS_MAXIMIZE;
          IconSlot(W, X, Y);
          MoveWin(W, X, Y, X + 32, Y + 32, True);
          CalcClient(W);
          { titre sous l'icone d'une fenetre MDI : dessine par la zone cliente }
          If IsChild_(W) Then InvalW(WParent[W], X - 48, Y + 32, X + 80, Y + 52, True)
          Else DeskPaint(X - 48, Y + 32, X + 80, Y + 52);
          If ActiveW = W Then
          Begin
            X := NextActive(W);
            If X <> 0 Then SetActive(X, False);
          End;
          If (FocusW <> 0) And (TopOf(FocusW) = W) Then FocusW := 0;
        End;
    3 : If (WStyle[W] And WS_MAXIMIZE) = 0 Then
        Begin
          If (WStyle[W] And WS_MINIMIZE) = 0 Then
          Begin
            WRx1[W] := WX1[W]; WRy1[W] := WY1[W]; WRx2[W] := WX2[W]; WRy2[W] := WY2[W];
          End;
          WStyle[W] := (WStyle[W] Or WS_MAXIMIZE) And Not WS_MINIMIZE;
          F := FrameW(W);
          If IsChild_(W) Then MoveWin(W, WCX1[WParent[W]] - F, WCY1[WParent[W]] - F, WCX2[WParent[W]] + F, WCY2[WParent[W]] + F, True)
          Else MoveWin(W, -F, -F, ScrW + F, ScrH + F, True);
          CalcClient(W);
        End;
    1, 9 :
        If (WStyle[W] And (WS_MINIMIZE Or WS_MAXIMIZE)) <> 0 Then
        Begin
          If ((WStyle[W] And WS_MINIMIZE) <> 0) And IsChild_(W) Then
            InvalW(WParent[W], WX1[W] - 48, WY1[W] + 32, WX1[W] + 80, WY1[W] + 52, True);
          WStyle[W] := WStyle[W] And Not (WS_MINIMIZE Or WS_MAXIMIZE);
          MoveWin(W, WRx1[W], WRy1[W], WRx2[W], WRy2[W], True);
          CalcClient(W);
        End;
  End;
  If Not WasVis Then
  Begin
    Dummy := SendMsg(W, WM_SHOWWINDOW, 1, 0);
    If Not WUsed[W] Then Exit;
    WStyle[W] := WStyle[W] Or WS_VISIBLE;
    MapDirty := True;
    Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
  End
  Else
  Begin
    MapDirty := True;
    If WVisible(W) Then Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
  End;
  Act := (Cmd In [1, 3, 5, 9]) And Not IsChild_(W) And ((WStyle[W] And WS_MINIMIZE) = 0);
  If Act Then SetActive(W, False)
  Else If (Cmd In [1, 3, 5, 9]) And IsChild_(W) Then ZTop(W);
End;

{ ---- activation et clavier ---- }

Procedure SetFocusW(W : LongInt);
Var Old : LongInt;
Begin
  If (W <> 0) And (Not WUsed[W]) Then Exit;
  Old := FocusW;
  If Old = W Then Exit;
  If (W > 1) And (TopOf(W) <> ActiveW) And Not IsChild_(TopOf(W)) Then SetActive(TopOf(W), False);
  FocusW := W;
  If (Old > 0) And WUsed[Old] Then Dummy := SendMsg(Old, WM_KILLFOCUS, HW(W), 0);
  If (W > 0) And WUsed[W] And (FocusW = W) Then Dummy := SendMsg(W, WM_SETFOCUS, HW(Old), 0);
End;

Procedure SetActive(W : LongInt; Click : Boolean);
Var Old, T1, T2 : LongInt;
Begin
  If W > 1 Then W := TopOf(W);
  If (W <= 1) Or Not WUsed[W] Then Exit;
  If ActiveW = W Then
  Begin
    ZTop(W);
    Exit;
  End;
  Old := ActiveW;
  ActiveW := W;
  If (Old > 1) And WUsed[Old] Then
  Begin
    Dummy := SendMsg(Old, WM_NCACTIVATE, 0, 0);
    If WUsed[Old] Then DrawNC(Old);
    Dummy := SendMsg(Old, WM_ACTIVATE, 0, MkLong(HW(W), 0));
    T1 := WTask[Old]; T2 := WTask[W];
    If (T1 <> T2) And WUsed[Old] Then Dummy := SendMsg(Old, WM_ACTIVATEAPP, 0, 0);
    If (T1 <> T2) Then Dummy := SendMsg(W, WM_ACTIVATEAPP, 1, 0);
  End;
  If ActiveW <> W Then Exit;
  ZTop(W);
  Dummy := SendMsg(W, WM_NCACTIVATE, 1, 0);
  DrawNC(W);
  If Click Then Dummy := SendMsg(W, WM_ACTIVATE, 2, MkLong(HW(Old), Ord((WStyle[W] And WS_MINIMIZE) <> 0)))
  Else Dummy := SendMsg(W, WM_ACTIVATE, 1, MkLong(HW(Old), Ord((WStyle[W] And WS_MINIMIZE) <> 0)));
End;

{ ---- curseur de texte (caret) ---- }

Procedure CaretXor;
Var X, Y, I, X0, Y0 : LongInt;
Begin
  If (CaretW <= 1) Or Not WUsed[CaretW] Or Not WVisible(CaretW) Then Exit;
  MapCheck;
  X0 := WCX1[CaretW] + CaretX; Y0 := WCY1[CaretW] + CaretY;
  For Y := Y0 To Y0 + CaretCH - 1 Do
    For X := X0 To X0 + CaretCW - 1 Do
      If (X >= WCX1[CaretW]) And (X < WCX2[CaretW]) And (Y >= WCY1[CaretW]) And (Y < WCY2[CaretW]) And
         (X >= 0) And (Y >= 0) And (X < ScrW) And (Y < ScrH) Then
      Begin
        I := PixIdx(X, Y);
        If OwnMap^[I] = CaretW Then Fb^[I] := Fb^[I] Xor 15;
      End;
  Dirty(X0, Y0, X0 + CaretCW, Y0 + CaretCH);
  CaretOn := 1 - CaretOn;
End;

Procedure HideCaretNow;
Begin
  If CaretOn <> 0 Then CaretXor;
End;

Procedure CaretTick;
Begin
  If (CaretW = 0) Or (CaretShow <= 0) Then Exit;
  If KTicks - CaretT >= 500 Then
  Begin
    CaretT := KTicks;
    CaretXor;
  End;
End;

{ ---- minuteries ---- }

Function SetTimer_(W, Id, Ms, Proc : LongInt) : LongInt;
Var I, F : LongInt;
Begin
  SetTimer_ := 0;
  If Ms < 10 Then Ms := 10;
  F := -1;
  For I := 0 To MaxTimer - 1 Do
    If TmUsed[I] And (W <> 0) And (TmWnd[I] = W) And (TmId[I] = Id) Then F := I;
  If F < 0 Then
    For I := 0 To MaxTimer - 1 Do
      If (F < 0) And Not TmUsed[I] Then F := I;
  If F < 0 Then Exit;
  TmUsed[F] := True;
  TmWnd[F] := W;
  If W = 0 Then Id := F + 1;
  TmId[F] := Id;
  TmMs[F] := Ms;
  TmNext[F] := KTicks + Ms;
  TmProc[F] := Proc;
  TmTask[F] := CurT;
  If W > 0 Then TmTask[F] := WTask[W];
  SetTimer_ := Id;
End;

Function KillTimer_(W, Id : LongInt) : Boolean;
Var I : LongInt;
Begin
  KillTimer_ := False;
  For I := 0 To MaxTimer - 1 Do
    If TmUsed[I] And (TmWnd[I] = W) And (TmId[I] = Id) Then
    Begin
      TmUsed[I] := False;
      KillTimer_ := True;
    End;
End;

{ ---- entrees : file systeme ---- }

Procedure SqPut(K, A, B, C : LongInt);
Var N : LongInt;
Begin
  N := (SqTail + 1) Mod SqLen;
  If N = SqHead Then Exit;
  SqK[SqTail] := K; SqA[SqTail] := A; SqB[SqTail] := B; SqC[SqTail] := C; SqT[SqTail] := KTicks;
  SqTail := N;
End;

Function KeyStateWp : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If (MouseBtn And 1) <> 0 Then R := R Or 1;
  If (MouseBtn And 2) <> 0 Then R := R Or 2;
  If (MouseBtn And 4) <> 0 Then R := R Or $10;
  If KeyDown[VK_SHIFT] Then R := R Or 4;
  If KeyDown[VK_CONTROL] Then R := R Or 8;
  KeyStateWp := R;
End;

Var
  MsgW, MsgM, MsgWp, MsgLp, MsgTime, MsgPt : LongInt;    { message rendu par GetMsg }

Function WinDisabled(W : LongInt) : Boolean;
Begin
  WinDisabled := False;
  While W > 1 Do
  Begin
    If (WStyle[W] And WS_DISABLED) <> 0 Then
    Begin
      WinDisabled := True;
      Exit;
    End;
    If Not IsChild_(W) Then Exit;
    W := WParent[W];
  End;
End;

{ fenetre visee par un evenement de la souris }
Function MouseTarget(X, Y : LongInt; Var Ht : LongInt) : LongInt;
Var W : LongInt;
Begin
  Ht := HTCLIENT;
  If (CaptureW > 1) And WUsed[CaptureW] Then
  Begin
    MouseTarget := CaptureW;
    Exit;
  End;
  W := WinAt(X, Y);
  MouseTarget := W;
End;

{ prend dans la file systeme l'evenement de tete s'il est pour la tache
  T ; rend True et remplit Msg* }
Function TakeInput(T : LongInt) : Boolean;
Var K, A, B, C, W, Ht, Top, Ma, M, Wt : LongInt;
Begin
  TakeInput := False;
  While SqHead <> SqTail Do
  Begin
    K := SqK[SqHead]; A := SqA[SqHead]; B := SqB[SqHead]; C := SqC[SqHead];
    If (K >= WM_MOUSEMOVE) And (K <= WM_MBUTTONUP) Then
    Begin
      { deplacements consecutifs : seul le dernier compte }
      If (K = WM_MOUSEMOVE) And (((SqHead + 1) Mod SqLen) <> SqTail) And (SqK[(SqHead + 1) Mod SqLen] = WM_MOUSEMOVE) Then
      Begin
        SqHead := (SqHead + 1) Mod SqLen;
        Continue;
      End;
      W := MouseTarget(A, B, Ht);
      { double clic sur le fond du bureau : liste des taches (fil de l'hote) }
      If (W = 1) And (K = WM_LBUTTONDOWN) Then
      Begin
        If (DeskClkT <> 0) And (SqT[SqHead] - DeskClkT < 500) Then
        Begin
          HostReq := 3;
          DeskClkT := 0;
        End
        Else DeskClkT := SqT[SqHead];
      End;
      If (W <= 1) Or Not WUsed[W] Then
      Begin
        SqHead := (SqHead + 1) Mod SqLen;
        Continue;
      End;
      Wt := WTask[W];
      If (Wt < 0) Or (Wt >= MaxTask) Or Not TkUsed[Wt] Then
      Begin
        SqHead := (SqHead + 1) Mod SqLen;
        Continue;
      End;
      If Wt <> T Then Exit;
      SqHead := (SqHead + 1) Mod SqLen;
      If CaptureW = 0 Then
      Begin
        Ht := S16(SendMsg(W, WM_NCHITTEST, 0, MkLong(A, B)));
        If Not WUsed[W] Then Continue;
      End;
      If (K = WM_LBUTTONDOWN) Or (K = WM_RBUTTONDOWN) Or (K = WM_MBUTTONDOWN) Then
      Begin
        If WinDisabled(W) Then
        Begin
          Dummy := DosBeep(880, 40);
          If (ModalOwner > 1) And WUsed[ModalOwner] Then SetActive(ModalOwner, False);
          Continue;
        End;
        Top := TopOf(W);
        If (Top <> ActiveW) And Not IsChild_(Top) And (WCtl[Top] <> NP_MENU) Then
        Begin
          Ma := SendMsg(W, WM_MOUSEACTIVATE, HW(Top), MkLong(Ht, K));
          If (Ma <> 3) And (Ma <> 4) Then SetActive(Top, True);
          If (Ma = 2) Or (Ma = 4) Then Continue;
        End;
        If Not WUsed[W] Then Continue;
      End;
      If Ht = HTCLIENT Then
      Begin
        Dummy := SendMsg(W, WM_SETCURSOR, HW(W), MkLong(Ht, K));
        If Not WUsed[W] Then Continue;
      End;
      M := K;
      If (K = WM_LBUTTONDOWN) Or (K = WM_RBUTTONDOWN) Then
      Begin
        If (LastClkW = W) And (LastClkMsg = K) And (SqT[(SqHead + SqLen - 1) Mod SqLen] - LastClkT < 500) And
           (Abs(A - LastClkX) <= 4) And (Abs(B - LastClkY) <= 4) And
           ((Ht <> HTCLIENT) Or ((WClass[W] >= 0) And ((ClsStyle[WClass[W]] And CS_DBLCLKS) <> 0))) Then
        Begin
          M := K + 2;
          LastClkW := 0;
        End
        Else
        Begin
          LastClkW := W; LastClkMsg := K; LastClkT := SqT[(SqHead + SqLen - 1) Mod SqLen]; LastClkX := A; LastClkY := B;
        End;
      End;
      MsgW := HW(W);
      MsgTime := SqT[(SqHead + SqLen - 1) Mod SqLen];
      MsgPt := MkLong(A, B);
      If Ht = HTCLIENT Then
      Begin
        MsgM := M;
        MsgWp := KeyStateWp;
        MsgLp := MkLong(A - WCX1[W], B - WCY1[W]);
      End
      Else
      Begin
        MsgM := M - $160;
        MsgWp := Ht And $FFFF;
        MsgLp := MkLong(A, B);
      End;
      TakeInput := True;
      Exit;
    End
    Else
    Begin
      { clavier : A = touche virtuelle, B = code de balayage, C = caractere }
      W := FocusW;
      If (W <= 1) Or Not WUsed[W] Then W := ActiveW;
      If (W <= 1) Or Not WUsed[W] Then
      Begin
        SqHead := (SqHead + 1) Mod SqLen;
        Continue;
      End;
      Wt := WTask[W];
      If (Wt < 0) Or (Wt >= MaxTask) Or Not TkUsed[Wt] Then
      Begin
        SqHead := (SqHead + 1) Mod SqLen;
        Continue;
      End;
      If Wt <> T Then Exit;
      SqHead := (SqHead + 1) Mod SqLen;
      { etat des touches de controle joint a la touche (C : bit 24) }
      If (C And $1000000) <> 0 Then
      Begin
        KeyDown[VK_SHIFT] := (C And $10000) <> 0;
        KeyDown[VK_CONTROL] := (C And $20000) <> 0;
        KeyDown[VK_MENU] := (C And $40000) <> 0;
        C := C And $FF;
      End;
      If K = WM_KEYDOWN Then KeyDown[A And 255] := True;
      If K = WM_KEYUP Then KeyDown[A And 255] := False;
      M := K;
      If KeyDown[VK_MENU] Or (A = VK_MENU) Or (A = VK_F10) Or (FocusW = 0) Then
      Begin
        If (K = WM_KEYDOWN) And Not KeyDown[VK_CONTROL] Then M := WM_SYSKEYDOWN;
        If (K = WM_KEYUP) And Not KeyDown[VK_CONTROL] Then M := WM_SYSKEYUP;
      End;
      MsgW := HW(W);
      MsgM := M;
      MsgWp := A;
      MsgLp := 1 Or ((B And $FF) Shl 16);
      If (B And $100) <> 0 Then MsgLp := MsgLp Or $1000000;
      If KeyDown[VK_MENU] Then MsgLp := MsgLp Or $20000000;
      If (K = WM_KEYUP) Then MsgLp := MsgLp Or LongInt($C0000000);
      MsgTime := SqT[(SqHead + SqLen - 1) Mod SqLen];
      MsgPt := MkLong(MouseX, MouseY);
      LastKeyChar[T] := C;
      LastKeyLp[T] := MsgLp;
      TakeInput := True;
      Exit;
    End;
  End;
End;

Function MsgMatch(M, Lo, Hi : LongInt) : Boolean;
Begin
  If (Lo = 0) And (Hi = 0) Then MsgMatch := True
  Else MsgMatch := (M >= Lo) And (M <= Hi);
End;

Function WinOfOrChild(H, Filter : LongInt) : Boolean;
Var W : LongInt;
Begin
  If Filter = 0 Then
  Begin
    WinOfOrChild := True;
    Exit;
  End;
  W := WOf(H);
  While (W > 1) And (HW(W) <> Filter) Do
  Begin
    If Not IsChild_(W) Then W := 0 Else W := WParent[W];
  End;
  WinOfOrChild := (W > 1);
End;

{ un message pour la tache T (sans attendre) ; Remove : le retirer }
Function GetMsgOnce(T, FW, Lo, Hi : LongInt; Remove : Boolean) : Boolean;
Var I, J, W, Now : LongInt;
Begin
  GetMsgOnce := True;
  { messages postes }
  I := QHead[T];
  While I <> QTail[T] Do
  Begin
    If WinOfOrChild(QH[T, I], FW) And MsgMatch(QM[T, I], Lo, Hi) Then
    Begin
      MsgW := QH[T, I]; MsgM := QM[T, I]; MsgWp := QW[T, I]; MsgLp := QL[T, I];
      MsgTime := QT[T, I]; MsgPt := QP[T, I];
      If Remove Then
      Begin
        { retirer l'element I (decaler) }
        J := I;
        While ((J + 1) Mod QLen) <> QTail[T] Do
        Begin
          QH[T, J] := QH[T, (J + 1) Mod QLen]; QM[T, J] := QM[T, (J + 1) Mod QLen];
          QW[T, J] := QW[T, (J + 1) Mod QLen]; QL[T, J] := QL[T, (J + 1) Mod QLen];
          QT[T, J] := QT[T, (J + 1) Mod QLen]; QP[T, J] := QP[T, (J + 1) Mod QLen];
          J := (J + 1) Mod QLen;
        End;
        QTail[T] := J;
      End;
      Exit;
    End;
    I := (I + 1) Mod QLen;
  End;
  If TkQuit[T] And MsgMatch(WM_QUIT, Lo, Hi) Then
  Begin
    MsgW := 0; MsgM := WM_QUIT; MsgWp := TkQuitCode[T]; MsgLp := 0; MsgTime := KTicks; MsgPt := 0;
    If Remove Then TkQuit[T] := False;
    Exit;
  End;
  { entrees }
  If (FW = 0) And (Lo = 0) And (Hi = 0) Or MsgMatch(WM_MOUSEMOVE, Lo, Hi) Or MsgMatch(WM_KEYDOWN, Lo, Hi) Then
    If (SqHead <> SqTail) And Not MenuLoopOn Then
    Begin
      I := SqHead;
      If Remove Then
      Begin
        If TakeInput(T) Then Exit;
      End
      Else If TakeInput(T) Then
      Begin
        SqHead := I;
        Exit;
      End;
    End;
  { WM_PAINT }
  If MsgMatch(WM_PAINT, Lo, Hi) Then
  Begin
    MapCheck;
    For W := 2 To MaxWin Do
      If WUsed[W] And WUpd[W] And (WTask[W] = T) And WinOfOrChild(HW(W), FW) Then
      Begin
        If Not WVisible(W) Then WUpd[W] := False
        Else
        Begin
          MsgW := HW(W); MsgM := WM_PAINT; MsgWp := 0; MsgLp := 0; MsgTime := KTicks; MsgPt := 0;
          Exit;
        End;
      End;
  End;
  { WM_TIMER }
  If MsgMatch(WM_TIMER, Lo, Hi) Then
  Begin
    Now := KTicks;
    For I := 0 To MaxTimer - 1 Do
      If TmUsed[I] And (TmTask[I] = T) And (Now - TmNext[I] >= 0) And WinOfOrChild(HW(TmWnd[I]), FW) Then
      Begin
        MsgW := HW(TmWnd[I]); MsgM := WM_TIMER; MsgWp := TmId[I]; MsgLp := TmProc[I];
        MsgTime := Now; MsgPt := 0;
        If Remove Then TmNext[I] := Now + TmMs[I];
        Exit;
      End;
  End;
  GetMsgOnce := False;
End;

{ attendre un message ; False si WM_QUIT }
Function GetMsg(FW, Lo, Hi : LongInt) : Boolean;
Var T : LongInt;
Begin
  T := CurT;
  While Not GetMsgOnce(T, FW, Lo, Hi, True) Do
  Begin
    If (CaretW <> 0) And WUsed[CaretW] And (WTask[CaretW] = T) Then CaretTick;
    If SessionEnd Then
    Begin
      MsgW := 0; MsgM := WM_QUIT; MsgWp := 0; MsgLp := 0;
      GetMsg := False;
      Exit;
    End;
    If (T > 0) And TkKill[T] Then AppError(T, '');
    TaskYield(10);
  End;
  GetMsg := MsgM <> WM_QUIT;
End;

Procedure PutMsgStruct(A : LongInt);
Begin
  If A = 0 Then Exit;
  WrW(A, MsgW); WrW(A + 2, MsgM); WrW(A + 4, MsgWp); WrL(A + 6, MsgLp);
  WrL(A + 10, MsgTime); WrL(A + 14, MsgPt);
End;

Procedure GetMsgStruct(A : LongInt);
Begin
  MsgW := RdW(A); MsgM := RdW(A + 2); MsgWp := RdW(A + 4); MsgLp := RdL(A + 6);
  MsgTime := RdL(A + 10); MsgPt := RdL(A + 14);
End;

{ DispatchMessage }
Function DispatchMsg(H, M, Wp, Lp, Tm : LongInt) : LongInt;
Var W : LongInt;
Begin
  DispatchMsg := 0;
  W := WOf(H);
  If (M = WM_TIMER) And (Lp <> 0) Then
  Begin
    CArg[0] := H; CArg[1] := M; CArg[2] := Wp; CArg[3] := (Tm Shr 16) And $FFFF; CArg[4] := Tm And $FFFF;
    If W > 0 Then DispatchMsg := Call16(Lp, WInst[W], 5)
    Else DispatchMsg := Call16(Lp, TkInst[CurT], 5);
    Exit;
  End;
  If W = 0 Then Exit;
  DispatchMsg := SendMsg(W, M, Wp, Lp);
  If (M = WM_PAINT) And WUsed[W] And WUpd[W] Then
  Begin
    { la procedure n'a pas appele BeginPaint : comme DefWindowProc }
    WUpd[W] := False;
  End;
End;

{ TranslateMessage }
Function TranslateMsg(H, M, Wp, Lp : LongInt) : Boolean;
Var T, C : LongInt;
Begin
  TranslateMsg := False;
  T := CurT;
  If (M <> WM_KEYDOWN) And (M <> WM_SYSKEYDOWN) Then Exit;
  If Lp <> LastKeyLp[T] Then Exit;
  C := LastKeyChar[T];
  If C = 0 Then Exit;
  If M = WM_KEYDOWN Then Dummy := Ord(PostMsgT(T, H, WM_CHAR, C, Lp))
  Else Dummy := Ord(PostMsgT(T, H, WM_SYSCHAR, C, Lp));
  TranslateMsg := True;
End;

{ boucle de messages de l'hote (boites modales) : Ends = drapeau de fin }
Function PumpOnce : Boolean;
Begin
  PumpOnce := True;
  If Not GetMsg(0, 0, 0) Then
  Begin
    { WM_QUIT : le remettre pour la boucle de l'application }
    TkQuit[CurT] := True;
    TkQuitCode[CurT] := MsgWp;
    PumpOnce := False;
    Exit;
  End;
End;

{ ==================================================================== }
{ Partie 6 (suite) - contextes, menus, defilement, DefWindowProc       }
{ ==================================================================== }

Const
  MaxMenu = 96;
  MaxMItem = 1200;
  MenuBase = $4800;
  MF_GRAYED = 1; MF_DISABLED = 2; MF_BITMAP = 4; MF_CHECKED = 8; MF_POPUP = $10;
  MF_MENUBARBREAK = $20; MF_MENUBREAK = $40; MF_END = $80; MF_OWNERDRAW = $100;
  MF_BYPOSITION = $400; MF_SEPARATOR = $800; MF_HELP = $4000;

Var
  MnUsed : Array[0..MaxMenu - 1] Of Boolean;
  MnN : Array[0..MaxMenu - 1] Of LongInt;
  MnItem : Array[0..MaxMenu - 1, 0..47] Of SmallInt;
  MnSys : Array[0..MaxMenu - 1] Of Boolean;
  MiUsed : Array[0..MaxMItem - 1] Of Boolean;
  MiFlags, MiId, MiX1, MiX2 : Array[0..MaxMItem - 1] Of LongInt;
  MiTx : Array[0..MaxMItem - 1, 0..47] Of Byte;
  SysMenuH : LongInt;

{ textes des elements de menu (au plus 47 caracteres, octet de longueur) }
Function MiTxt(I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To MiTx[I, 0] Do S := S + Chr(MiTx[I, K]);
  MiTxt := S;
End;

Procedure MiSet(I : LongInt; S : String);
Var K : LongInt;
Begin
  If Length(S) > 47 Then S := Copy(S, 1, 47);
  MiTx[I, 0] := Length(S);
  For K := 1 To Length(S) Do MiTx[I, K] := Ord(S[K]);
End;

{ ---- contextes ---- }

Function NewDC(W : LongInt; Whole : Boolean) : LongInt;
Var I : LongInt;
Begin
  NewDC := -1;
  For I := 0 To MaxDC - 1 Do
    If Not DcUsed[I] Then
    Begin
      DcUsed[I] := True;
      DcWin[I] := W; DcBmp[I] := 0; DcWhole[I] := Whole; DcPaintDC[I] := False;
      DcPen[I] := StockObj[7]; DcBrush[I] := StockObj[0]; DcFont[I] := StockObj[13];
      DcTxtC[I] := 0; DcBkC[I] := $FFFFFF; DcBkMode[I] := 2; DcRop2[I] := 13;
      DcX[I] := 0; DcY[I] := 0; DcMap[I] := 1;
      DcWOx[I] := 0; DcWOy[I] := 0; DcWEx[I] := 1; DcWEy[I] := 1;
      DcVOx[I] := 0; DcVOy[I] := 0; DcVEx[I] := 1; DcVEy[I] := 1;
      DcAlign[I] := 0; DcClipOn[I] := False; DcTask[I] := CurT; DcPoly[I] := 1; DcStretch[I] := 1;
      DcBrOx[I] := 0; DcBrOy[I] := 0; DcSaveN[I] := 0; DcExtra[I] := 0;
      NewDC := I;
      Exit;
    End;
  Log('Plus de contexte libre');
End;

Procedure FreeDC(D : LongInt);
Begin
  If (D >= 0) And (D < MaxDC) Then DcUsed[D] := False;
End;

{ fond d'une fenetre (pinceau de la classe) dans un contexte }
Function ClassBrush(W : LongInt) : LongInt;
Var B : LongInt;
Begin
  ClassBrush := 0;
  If (WClass[W] < 0) Or Not ClsUsed[WClass[W]] Then Exit;
  ClassBrush := ClsBrush[WClass[W]];
End;

Function SysBrush(I : LongInt) : LongInt; Forward;

{ remplir un rectangle (points du contexte) avec un pinceau (handle) ;
  1..21 : couleur systeme + 1 }
Procedure FillWithBrush(D, X1, Y1, X2, Y2, Br : LongInt);
Var G : LongInt;
Begin
  If (Br > 0) And (Br <= 21) Then Br := SysBrush(Br - 1);
  G := GOf(Br);
  If G < 0 Then Exit;
  If Not DcBegin(D) Then Exit;
  CurRop := 13;
  BrushSet(D, G);
  TFillBr(X1, Y1, X2, Y2);
End;

Function BeginPaintW(W, Ps : LongInt) : LongInt;
Var D, A, X1, Y1, X2, Y2 : LongInt; Er : Boolean;
Begin
  BeginPaintW := 0;
  If (CaretW = W) And (CaretOn <> 0) Then CaretXor;
  D := NewDC(W, False);
  If D < 0 Then Exit;
  If WUpd[W] Then
  Begin
    X1 := WUx1[W]; Y1 := WUy1[W]; X2 := WUx2[W]; Y2 := WUy2[W];
    Er := WErase[W];
  End
  Else
  Begin
    X1 := WCX1[W]; Y1 := WCY1[W]; X2 := X1; Y2 := Y1;
    Er := False;
  End;
  WUpd[W] := False;
  DcPaintDC[D] := True;
  DcPx1[D] := X1; DcPy1[D] := Y1; DcPx2[D] := X2; DcPy2[D] := Y2;
  If Er Then
  Begin
    If SendMsg(W, WM_ERASEBKGND, DCBase + D, 0) <> 0 Then Er := False;
  End;
  A := Lin(Ps);
  If A <> 0 Then
  Begin
    MemFill(A, 32, 0);
    WrW(A, DCBase + D);
    WrW(A + 2, Ord(Er));
    WrW(A + 4, X1 - WCX1[W]); WrW(A + 6, Y1 - WCY1[W]);
    WrW(A + 8, X2 - WCX1[W]); WrW(A + 10, Y2 - WCY1[W]);
  End;
  BeginPaintW := DCBase + D;
End;

Procedure EndPaintW(W, Ps : LongInt);
Var A : LongInt;
Begin
  A := Lin(Ps);
  If A <> 0 Then FreeDC(DcOf(RdW(A)));
  If (CaretW = W) And (CaretShow > 0) And (CaretOn = 0) Then CaretXor;
End;

{ ---- bureau ---- }

Procedure DeskPaint(X1, Y1, X2, Y2 : LongInt);
Var C, Tw, Tx : LongInt; T : String;
Begin
  MapCheck;
  ClipSet(1, X1, Y1, X2, Y2);
  CFill(X1, Y1, X2, Y2, Nearest(DeskColor));
  { titres des fenetres reduites }
  C := WChild[1];
  While C <> 0 Do
  Begin
    If ((WStyle[C] And WS_MINIMIZE) <> 0) And ((WStyle[C] And WS_VISIBLE) <> 0) Then
    Begin
      T := WText(C);
      If Length(T) > 11 Then T := Copy(T, 1, 10) + '.';
      Tw := TextW(T, False);
      Tx := WX1[C] + 16 - Tw Div 2;
      If (Tx < X2) And (Tx + Tw > X1) And (WY2[C] + 2 < Y2) And (WY2[C] + 18 > Y1) Then
      Begin
        If C = ActiveW Then Dummy := CText(Tx, WY2[C] + 2, T, C_WHITE, C_NAVY, False)
        Else Dummy := CText(Tx, WY2[C] + 2, T, C_WHITE, -1, False);
      End;
    End;
    C := WNext[C];
  End;
End;

{ ---- menus ---- }

Function MnOf(H : LongInt) : LongInt;
Begin
  H := H And $FFFF;
  If (H >= MenuBase) And (H < MenuBase + MaxMenu) And MnUsed[H - MenuBase] Then MnOf := H - MenuBase
  Else MnOf := -1;
End;

Function NewMenu : LongInt;
Var I : LongInt;
Begin
  NewMenu := 0;
  For I := 1 To MaxMenu - 1 Do
    If Not MnUsed[I] Then
    Begin
      MnUsed[I] := True;
      MnN[I] := 0;
      MnSys[I] := False;
      NewMenu := MenuBase + I;
      Exit;
    End;
End;

Function NewMItem : LongInt;
Var I : LongInt;
Begin
  NewMItem := -1;
  For I := 0 To MaxMItem - 1 Do
    If Not MiUsed[I] Then
    Begin
      MiUsed[I] := True;
      MiFlags[I] := 0; MiId[I] := 0; MiSet(I, ''); MiX1[I] := 0; MiX2[I] := 0;
      NewMItem := I;
      Exit;
    End;
End;

{ inserer un element a la position P (-1 : a la fin) }
Function MenuInsert(H, P, Flags, Id : LongInt; S : String) : Boolean;
Var M, I, J : LongInt;
Begin
  MenuInsert := False;
  M := MnOf(H);
  If (M < 0) Or (MnN[M] >= 48) Then Exit;
  I := NewMItem;
  If I < 0 Then Exit;
  MiFlags[I] := Flags And Not (MF_END Or MF_BYPOSITION);
  MiId[I] := Id;
  MiSet(I, S);
  If (P < 0) Or (P > MnN[M]) Then P := MnN[M];
  For J := MnN[M] Downto P + 1 Do MnItem[M, J] := MnItem[M, J - 1];
  MnItem[M, P] := I;
  Inc(MnN[M]);
  MenuInsert := True;
End;

Procedure FreeMenu(H : LongInt);
Var M, I, K : LongInt;
Begin
  M := MnOf(H);
  If (M < 0) Or (H = SysMenuH) Then Exit;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If (MiFlags[K] And MF_POPUP) <> 0 Then FreeMenu(MiId[K]);
    MiUsed[K] := False;
  End;
  MnUsed[M] := False;
End;

{ element d'un menu : par position ou par identificateur (cherche aussi
  dans les sous-menus) ; rend l'indice d'element et le menu trouve }
Function MenuFind(H, Id, Flags : LongInt; Var InMenu, Pos_ : LongInt) : LongInt;
Var M, I, K, R : LongInt;
Begin
  MenuFind := -1;
  M := MnOf(H);
  If M < 0 Then Exit;
  If (Flags And MF_BYPOSITION) <> 0 Then
  Begin
    If (Id >= 0) And (Id < MnN[M]) Then
    Begin
      MenuFind := MnItem[M, Id];
      InMenu := H; Pos_ := Id;
    End;
    Exit;
  End;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If ((MiFlags[K] And MF_POPUP) = 0) And (MiId[K] = Id) Then
    Begin
      MenuFind := K;
      InMenu := H; Pos_ := I;
      Exit;
    End;
  End;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If (MiFlags[K] And MF_POPUP) <> 0 Then
    Begin
      R := MenuFind(MiId[K], Id, Flags, InMenu, Pos_);
      If R >= 0 Then
      Begin
        MenuFind := R;
        Exit;
      End;
    End;
  End;
End;

Procedure MenuRemove(H, Pos_ : LongInt);
Var M, J : LongInt;
Begin
  M := MnOf(H);
  If (M < 0) Or (Pos_ < 0) Or (Pos_ >= MnN[M]) Then Exit;
  MiUsed[MnItem[M, Pos_]] := False;
  For J := Pos_ To MnN[M] - 2 Do MnItem[M, J] := MnItem[M, J + 1];
  Dec(MnN[M]);
End;

Function ParseMenu(Var A : LongInt; H : LongInt; Ext : Boolean) : Boolean;
Var Fl, Id, Sub, N : LongInt; S : String;
Begin
  ParseMenu := True;
  N := 0;
  Repeat
    Fl := RdW(A);
    A := A + 2;
    If (Fl And MF_POPUP) <> 0 Then
    Begin
      S := GetZ(A);
      A := A + StrLenZ(A) + 1;
      Sub := NewMenu;
      If Sub = 0 Then
      Begin
        ParseMenu := False;
        Exit;
      End;
      If Not ParseMenu(A, Sub, Ext) Then Exit;
      Dummy := Ord(MenuInsert(H, -1, Fl, Sub, S));
    End
    Else
    Begin
      Id := RdW(A);
      A := A + 2;
      S := GetZ(A);
      A := A + StrLenZ(A) + 1;
      If (S = '') And (Id = 0) Then Fl := Fl Or MF_SEPARATOR;
      Dummy := Ord(MenuInsert(H, -1, Fl, Id, S));
    End;
    Inc(N);
  Until ((Fl And MF_END) <> 0) Or (N > 60);
End;

{ menu depuis une adresse lineaire (MENUITEMTEMPLATE) }
Function MenuFromMem(A : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := NewMenu;
  MenuFromMem := H;
  If H = 0 Then Exit;
  A := A + 4 + RdW(A + 2);
  Dummy := Ord(ParseMenu(A, H, False));
End;

Function LoadMenuRes(M, Name : LongInt) : LongInt;
Var R : LongInt;
Begin
  LoadMenuRes := 0;
  R := FindRes(M, Name, RT_MENU);
  If R = 0 Then Exit;
  LoadMenuRes := MenuFromMem(ResAddr[R - 1]);
End;

Function MenuLabel(S : String) : String;
Begin
  If Pos(#9, S) > 0 Then MenuLabel := Copy(S, 1, Pos(#9, S) - 1)
  Else If Pos(#8, S) > 0 Then MenuLabel := Copy(S, 1, Pos(#8, S) - 1)
  Else MenuLabel := S;
End;

Function MenuAccel(S : String) : String;
Begin
  If Pos(#9, S) > 0 Then MenuAccel := Copy(S, Pos(#9, S) + 1, 47)
  Else If Pos(#8, S) > 0 Then MenuAccel := Copy(S, Pos(#8, S) + 1, 47)
  Else MenuAccel := '';
End;

Var
  BarSel : LongInt;      { element choisi de la barre de menus pendant le suivi }
  BarWin : LongInt;

Procedure DrawMenuBar(W : LongInt);
Var M, I, K, X, Y, Fg, Bg, R, Tw : LongInt;
Begin
  M := MnOf(WMenu[W]);
  If M < 0 Then Exit;
  Y := MenuBarY(W);
  ClipSet(W, WX1[W] + FrameW(W), Y, WX2[W] - FrameW(W), Y + MenuH);
  CFill(WX1[W], Y, WX2[W], Y + MenuH - 1, SysC(COLOR_MENU));
  CHLine(WX1[W], WX2[W], Y + MenuH - 1, C_BLACK);
  X := WX1[W] + FrameW(W);
  R := WX2[W] - FrameW(W);
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    Tw := TextW(MiTxt(K), True) + 16;
    If (MiFlags[K] And MF_HELP) <> 0 Then
    Begin
      If R - Tw > X Then X := R - Tw;
    End;
    MiX1[K] := X; MiX2[K] := X + Tw;
    Fg := SysC(COLOR_MENUTEXT); Bg := -1;
    If (MiFlags[K] And (MF_GRAYED Or MF_DISABLED)) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
    If (BarWin = W) And (BarSel = I) Then
    Begin
      Bg := SysC(COLOR_HIGHLIGHT);
      Fg := SysC(COLOR_HIGHLIGHTTEXT);
      CFill(X, Y, X + Tw, Y + MenuH - 1, Bg);
    End;
    Dummy := CText(X + 8, Y + 1, MiTxt(K), Fg, -1, True);
    X := X + Tw;
  End;
End;

{ ---- defilement ---- }

{ dessiner une barre de defilement dans le rectangle donne (ecran) }
Procedure DrawSB(W, X1, Y1, X2, Y2 : LongInt; Vert : Boolean; Mn, Mx, Ps, Press : LongInt);
Var A, L, T, Th : LongInt;
Begin
  ClipSet(W, X1, Y1, X2, Y2);
  If Vert Then
  Begin
    A := X2 - X1;
    If A * 2 > Y2 - Y1 Then A := (Y2 - Y1) Div 2;
    CFill(X1, Y1, X2, Y2, SysC(COLOR_SCROLLBAR));
    CRect(X1, Y1, X2, Y2, C_BLACK);
    Box3D(X1 + 1, Y1 + 1, X2 - 1, Y1 + A - 1, Press = 1);
    CHLine(X1, X2 - 1, Y1 + A - 1, C_BLACK);
    Tri(X1 + 1, Y1 + 1, X2 - 1, Y1 + A - 1, True, C_BLACK);
    Box3D(X1 + 1, Y2 - A + 1, X2 - 1, Y2 - 1, Press = 2);
    CHLine(X1, X2 - 1, Y2 - A, C_BLACK);
    Tri(X1 + 1, Y2 - A + 1, X2 - 1, Y2 - 1, False, C_BLACK);
    L := Y2 - Y1 - 3 * A;
    If (Mx > Mn) And (L > 0) Then
    Begin
      Th := Y1 + A + Integer((Ps - Mn) * L Div (Mx - Mn));
      If Th < Y1 + A Then Th := Y1 + A;
      If Th > Y2 - 2 * A Then Th := Y2 - 2 * A;
      Box3D(X1 + 1, Th, X2 - 1, Th + A - 1, False);
      CHLine(X1, X2 - 1, Th - 1, C_BLACK);
      CHLine(X1, X2 - 1, Th + A - 1, C_BLACK);
    End;
  End
  Else
  Begin
    A := Y2 - Y1;
    If A * 2 > X2 - X1 Then A := (X2 - X1) Div 2;
    CFill(X1, Y1, X2, Y2, SysC(COLOR_SCROLLBAR));
    CRect(X1, Y1, X2, Y2, C_BLACK);
    Box3D(X1 + 1, Y1 + 1, X1 + A - 1, Y2 - 1, Press = 1);
    CVLine(X1 + A - 1, Y1, Y2 - 1, C_BLACK);
    TriLR(X1 + 1, Y1 + 1, X1 + A - 1, Y2 - 1, True, C_BLACK);
    Box3D(X2 - A + 1, Y1 + 1, X2 - 1, Y2 - 1, Press = 2);
    CVLine(X2 - A, Y1, Y2 - 1, C_BLACK);
    TriLR(X2 - A + 1, Y1 + 1, X2 - 1, Y2 - 1, False, C_BLACK);
    L := X2 - X1 - 3 * A;
    If (Mx > Mn) And (L > 0) Then
    Begin
      Th := X1 + A + Integer((Ps - Mn) * L Div (Mx - Mn));
      If Th < X1 + A Then Th := X1 + A;
      If Th > X2 - 2 * A Then Th := X2 - 2 * A;
      Box3D(Th, Y1 + 1, Th + A - 1, Y2 - 1, False);
      CVLine(Th - 1, Y1, Y2 - 1, C_BLACK);
      CVLine(Th + A - 1, Y1, Y2 - 1, C_BLACK);
    End;
  End;
  T := 0;
End;

{ rectangle de la barre (0 horizontale, 1 verticale) d'une fenetre }
Procedure SBRect(W, Bar : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var F : LongInt;
Begin
  F := FrameW(W);
  If Bar = 1 Then
  Begin
    X1 := WCX2[W]; X2 := WX2[W] - F + Ord(F > 0); Y1 := WCY1[W] - Ord(F > 0); Y2 := WCY2[W] + 1;
    If (WStyle[W] And WS_HSCROLL) = 0 Then Y2 := WY2[W] - F + Ord(F > 0);
  End
  Else
  Begin
    Y1 := WCY2[W]; Y2 := WY2[W] - F + Ord(F > 0); X1 := WCX1[W] - Ord(F > 0); X2 := WCX2[W] + 1;
    If (WStyle[W] And WS_VSCROLL) = 0 Then X2 := WX2[W] - F + Ord(F > 0);
  End;
End;

Procedure DrawScrollBar(W, Bar : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  SBRect(W, Bar, X1, Y1, X2, Y2);
  DrawSB(W, X1, Y1, X2, Y2, Bar = 1, WSbMin[W, Bar], WSbMax[W, Bar], WSbPos[W, Bar], 0);
End;

{ ---- entrees brutes (boucles modales de l'hote) ---- }

Function RawInput(Var K, A, B, C : LongInt) : Boolean;
Begin
  RawInput := False;
  If SqHead = SqTail Then Exit;
  K := SqK[SqHead]; A := SqA[SqHead]; B := SqB[SqHead]; C := SqC[SqHead];
  SqHead := (SqHead + 1) Mod SqLen;
  RawInput := True;
End;

Function RawWait(Var K, A, B, C : LongInt; Ms : LongInt) : Boolean;
Var T0 : LongInt;
Begin
  T0 := KTicks;
  RawWait := True;
  While Not RawInput(K, A, B, C) Do
  Begin
    If SessionEnd Or (KTicks - T0 >= Ms) Then
    Begin
      RawWait := False;
      Exit;
    End;
    TaskYield(10);
  End;
End;

{ suivi d'une barre de defilement : W fenetre, Bar 0/1, ou controle
  (Ctl <> 0 : Ctl est la barre, ses messages vont au parent) }
Procedure TrackSB(W, Bar, X1, Y1, X2, Y2, Ctl, Mx, My : LongInt);
Var Vert : Boolean; A, Part, Code, K, Ma, Mb, Mc, Mn, Mxv, Ps, Dest, Msg, L, Th, Np, T0, Rep : LongInt;
    Done : Boolean;
Begin
  Vert := Bar = 1;
  If Vert Then A := Min(X2 - X1, (Y2 - Y1) Div 2) Else A := Min(Y2 - Y1, (X2 - X1) Div 2);
  If Ctl <> 0 Then
  Begin
    Dest := WParent[Ctl];
    If Vert Then Msg := WM_VSCROLL Else Msg := WM_HSCROLL;
    Mn := WSbMin[Ctl, 0]; Mxv := WSbMax[Ctl, 0]; Ps := WSbPos[Ctl, 0];
  End
  Else
  Begin
    Dest := W;
    If Vert Then Msg := WM_VSCROLL Else Msg := WM_HSCROLL;
    Mn := WSbMin[W, Bar]; Mxv := WSbMax[W, Bar]; Ps := WSbPos[W, Bar];
  End;
  If Vert Then
  Begin
    L := Y2 - Y1 - 3 * A;
    If (Mxv > Mn) And (L > 0) Then Th := Y1 + A + (Ps - Mn) * L Div (Mxv - Mn) Else Th := -1000;
    If My < Y1 + A Then Part := 0
    Else If My >= Y2 - A Then Part := 1
    Else If (My >= Th) And (My < Th + A) Then Part := 5
    Else If My < Th Then Part := 2
    Else Part := 3;
  End
  Else
  Begin
    L := X2 - X1 - 3 * A;
    If (Mxv > Mn) And (L > 0) Then Th := X1 + A + (Ps - Mn) * L Div (Mxv - Mn) Else Th := -1000;
    If Mx < X1 + A Then Part := 0
    Else If Mx >= X2 - A Then Part := 1
    Else If (Mx >= Th) And (Mx < Th + A) Then Part := 5
    Else If Mx < Th Then Part := 2
    Else Part := 3;
  End;
  If (Part = 5) And (L <= 0) Then Exit;
  If Part <> 5 Then
  Begin
    If Part <= 1 Then DrawSB(W, X1, Y1, X2, Y2, Vert, Mn, Mxv, Ps, Part + 1);
    Dummy := SendMsg(Dest, Msg, Part, MkLong(Ps, HW(Ctl)));
  End;
  T0 := KTicks;
  Rep := 350;
  Done := False;
  Np := Ps;
  Repeat
    If RawWait(K, Ma, Mb, Mc, 20) Then
    Begin
      If K = WM_MOUSEMOVE Then
      Begin
        MouseX := Ma; MouseY := Mb;
        If Part = 5 Then
        Begin
          If Vert Then Np := Mn + (Mb - Y1 - A - A Div 2) * (Mxv - Mn) Div L
          Else Np := Mn + (Ma - X1 - A - A Div 2) * (Mxv - Mn) Div L;
          If Np < Mn Then Np := Mn;
          If Np > Mxv Then Np := Mxv;
          DrawSB(W, X1, Y1, X2, Y2, Vert, Mn, Mxv, Np, 0);
          Dummy := SendMsg(Dest, Msg, 5, MkLong(Np, HW(Ctl)));
        End;
      End
      Else If K = WM_LBUTTONUP Then Done := True;
    End
    Else If (Part <> 5) And (KTicks - T0 >= Rep) Then
    Begin
      Rep := 60;
      T0 := KTicks;
      Dummy := SendMsg(Dest, Msg, Part, MkLong(Ps, HW(Ctl)));
    End;
    If Not WUsed[W] Or Not WUsed[Dest] Then Exit;
  Until Done Or SessionEnd;
  If Part = 5 Then Dummy := SendMsg(Dest, Msg, 4, MkLong(Np, HW(Ctl)));
  If WUsed[Dest] Then Dummy := SendMsg(Dest, Msg, 8, MkLong(0, HW(Ctl)));
  If WUsed[W] Then
  Begin
    If Ctl <> 0 Then DrawSB(W, X1, Y1, X2, Y2, Vert, WSbMin[Ctl, 0], WSbMax[Ctl, 0], WSbPos[Ctl, 0], 0)
    Else DrawScrollBar(W, Bar);
  End;
End;

{ ---- menus deroulants (fenetres #32768) ---- }

Const
  MaxLev = 5;

Var
  PopMenu, PopWin, PopSel : Array[0..MaxLev - 1] Of LongInt;
  PopN : LongInt;
  MenuCls : LongInt;

Function ItemH(K : LongInt) : LongInt;
Begin
  If (MiFlags[K] And MF_SEPARATOR) <> 0 Then ItemH := 9 Else ItemH := 18;
End;

Procedure DrawPopup(L : LongInt);
Var W, M, I, K, Y, Fg, Bg, X2 : LongInt; Ac : String;
Begin
  W := PopWin[L];
  M := MnOf(PopMenu[L]);
  If (W = 0) Or (M < 0) Or Not WUsed[W] Then Exit;
  MapCheck;
  ClipSet(W, WX1[W], WY1[W], WX2[W], WY2[W]);
  CFill(WX1[W], WY1[W], WX2[W], WY2[W], SysC(COLOR_MENU));
  CRect(WX1[W], WY1[W], WX2[W] - 2, WY2[W] - 2, C_BLACK);
  CFill(WX2[W] - 2, WY1[W] + 2, WX2[W], WY2[W], C_GRAY);
  CFill(WX1[W] + 2, WY2[W] - 2, WX2[W], WY2[W], C_GRAY);
  Y := WY1[W] + 1;
  X2 := WX2[W] - 3;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If (MiFlags[K] And MF_SEPARATOR) <> 0 Then
    Begin
      CHLine(WX1[W] + 1, X2 - 1, Y + 4, C_BLACK);
      Y := Y + 9;
      Continue;
    End;
    Fg := SysC(COLOR_MENUTEXT); Bg := -1;
    If (MiFlags[K] And (MF_GRAYED Or MF_DISABLED)) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
    If PopSel[L] = I Then
    Begin
      Bg := SysC(COLOR_HIGHLIGHT);
      If (MiFlags[K] And MF_GRAYED) = 0 Then Fg := SysC(COLOR_HIGHLIGHTTEXT);
      CFill(WX1[W] + 1, Y, X2, Y + 18, Bg);
    End;
    If (MiFlags[K] And MF_CHECKED) <> 0 Then CGlyph(WX1[W] + 4, Y + 5, 8, StrCheck(Fg));
    Dummy := CText(WX1[W] + 16, Y + 1, MenuLabel(MiTxt(K)), Fg, -1, True);
    Ac := MenuAccel(MiTxt(K));
    If Ac <> '' Then Dummy := CText(X2 - 12 - TextW(Ac, False), Y + 1, Ac, Fg, -1, False);
    If (MiFlags[K] And MF_POPUP) <> 0 Then TriLR(X2 - 12, Y, X2 - 4, Y + 18, False, Fg);
    Y := Y + 18;
  End;
End;

Function HexCh(C : LongInt) : Char;
Begin
  If C < 10 Then HexCh := Chr(48 + C) Else HexCh := Chr(55 + C);
End;

Function StrCheck(C : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '.......X......XXX....XX.XX..XX...XXXX.....XX....';
  For I := 1 To Length(S) Do
    If S[I] = 'X' Then S[I] := HexCh(C);
  StrCheck := S;
End;

{ ouvrir le sous-menu H au niveau L, a la position (X, Y) de l'ecran }
Procedure OpenPopup(L, H, X, Y, Owner : LongInt);
Var M, I, K, Wd, Ht, Tw, W : LongInt;
Begin
  M := MnOf(H);
  If (M < 0) Or (L >= MaxLev) Then Exit;
  Dummy := SendMsg(Owner, WM_INITMENUPOPUP, H, MkLong(L, Ord(MnSys[M])));
  Wd := 80; Ht := 2;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    Tw := TextW(MenuLabel(MiTxt(K)), True) + 40;
    If MenuAccel(MiTxt(K)) <> '' Then Tw := Tw + TextW(MenuAccel(MiTxt(K)), False) + 24;
    If Tw > Wd Then Wd := Tw;
    Ht := Ht + ItemH(K);
  End;
  Wd := Wd + 2; Ht := Ht + 2;
  If X + Wd > ScrW Then X := ScrW - Wd;
  If Y + Ht > ScrH Then Y := ScrH - Ht;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  W := NewWin;
  If W = 0 Then Exit;
  WStyle[W] := WS_POPUP Or WS_VISIBLE;
  WExStyle[W] := WS_EX_TOPMOST;
  WClass[W] := MenuCls;
  WProc[W] := NativeFp[NP_MENU];
  WCtl[W] := NP_MENU;
  WTask[W] := CurT;
  WX1[W] := X; WY1[W] := Y; WX2[W] := X + Wd; WY2[W] := Y + Ht;
  CalcClient(W);
  LinkAt(W, 1, True);
  WParent[W] := 1;
  PopMenu[L] := H; PopWin[L] := W; PopSel[L] := -1;
  PopN := L + 1;
  MapDirty := True;
  MapCheck;
  DrawPopup(L);
End;

Procedure ClosePopups(FromL : LongInt);
Var L, W, X1, Y1, X2, Y2 : LongInt;
Begin
  For L := PopN - 1 Downto FromL Do
  Begin
    W := PopWin[L];
    If (W > 0) And WUsed[W] Then
    Begin
      X1 := WX1[W]; Y1 := WY1[W]; X2 := WX2[W]; Y2 := WY2[W];
      Unlink(W);
      WUsed[W] := False;
      MapDirty := True;
      Expose(X1, Y1, X2, Y2);
    End;
    PopWin[L] := 0;
  End;
  If FromL < PopN Then PopN := FromL;
End;

{ element sous un point d'un menu deroulant : -1 si aucun }
Function PopItemAt(L, X, Y : LongInt) : LongInt;
Var W, M, I, K, Yy : LongInt;
Begin
  PopItemAt := -1;
  W := PopWin[L];
  M := MnOf(PopMenu[L]);
  If (W = 0) Or (M < 0) Then Exit;
  If (X < WX1[W]) Or (X >= WX2[W]) Or (Y < WY1[W]) Or (Y >= WY2[W]) Then Exit;
  Yy := WY1[W] + 1;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If (Y >= Yy) And (Y < Yy + ItemH(K)) Then
    Begin
      If (MiFlags[K] And MF_SEPARATOR) = 0 Then PopItemAt := I;
      Exit;
    End;
    Yy := Yy + ItemH(K);
  End;
End;

Function PopItemY(L, Idx : LongInt) : LongInt;
Var M, I, Yy : LongInt;
Begin
  M := MnOf(PopMenu[L]);
  Yy := WY1[PopWin[L]] + 1;
  For I := 0 To Idx - 1 Do Yy := Yy + ItemH(MnItem[M, I]);
  PopItemY := Yy;
End;

Function BarItemAt(W, X, Y : LongInt) : LongInt;
Var M, I, K : LongInt;
Begin
  BarItemAt := -1;
  M := MnOf(WMenu[W]);
  If (M < 0) Or Not HasMenuBar(W) Then Exit;
  If (Y < MenuBarY(W)) Or (Y >= MenuBarY(W) + MenuH) Then Exit;
  For I := 0 To MnN[M] - 1 Do
  Begin
    K := MnItem[M, I];
    If (X >= MiX1[K]) And (X < MiX2[K]) Then
    Begin
      BarItemAt := I;
      Exit;
    End;
  End;
End;

Procedure SelectPop(L, I, Owner : LongInt);
Var M, K : LongInt;
Begin
  If PopSel[L] = I Then Exit;
  PopSel[L] := I;
  DrawPopup(L);
  M := MnOf(PopMenu[L]);
  If (M >= 0) And (I >= 0) And (I < MnN[M]) Then
  Begin
    K := MnItem[M, I];
    If (MiFlags[K] And MF_POPUP) <> 0 Then Dummy := SendMsg(Owner, WM_MENUSELECT, MiId[K], MkLong(MiFlags[K] And $FFFF, PopMenu[L]))
    Else Dummy := SendMsg(Owner, WM_MENUSELECT, MiId[K], MkLong(MiFlags[K] And $FFFF, PopMenu[L]));
  End;
End;

{ ouvrir le sous-menu de l'element choisi du niveau L (s'il en a un) }
Procedure OpenSub(L, Owner : LongInt);
Var M, K : LongInt;
Begin
  ClosePopups(L + 1);
  M := MnOf(PopMenu[L]);
  If (M < 0) Or (PopSel[L] < 0) Then Exit;
  K := MnItem[M, PopSel[L]];
  If ((MiFlags[K] And MF_POPUP) <> 0) And ((MiFlags[K] And (MF_GRAYED Or MF_DISABLED)) = 0) Then
    OpenPopup(L + 1, MiId[K], WX2[PopWin[L]] - 4, PopItemY(L, PopSel[L]), Owner);
End;

Procedure SetBarSel(W, I, Owner : LongInt; Open : Boolean);
Var M, K : LongInt;
Begin
  M := MnOf(WMenu[W]);
  ClosePopups(0);
  BarSel := I;
  DrawMenuBar(W);
  If (M < 0) Or (I < 0) Or (I >= MnN[M]) Then Exit;
  K := MnItem[M, I];
  Dummy := SendMsg(Owner, WM_MENUSELECT, MiId[K], MkLong(MiFlags[K] And $FFFF, WMenu[W]));
  If Open And ((MiFlags[K] And MF_POPUP) <> 0) And ((MiFlags[K] And (MF_GRAYED Or MF_DISABLED)) = 0) Then
    OpenPopup(0, MiId[K], MiX1[K], MenuBarY(W) + MenuH - 1, Owner);
End;

{ suivi d'un menu : barre de W (Bar >= 0 : element de depart ; Keys :
  au clavier) ou menu flottant H (W = proprietaire) ; rend la commande
  choisie (0 : rien) }
Function TrackMenu(W, H, Bar, X, Y : LongInt; Keys : Boolean) : LongInt;
Var K, Ma, Mb, Mc, L, I, J, M, It, Cmd, Owner, N : LongInt; Done, BarMode, Down, Moved : Boolean;
    S : String;
Begin
  TrackMenu := 0;
  Owner := W;
  Cmd := 0;
  BarMode := H = 0;
  PopN := 0;
  MenuLoopOn := True;
  If BarMode Then
  Begin
    Dummy := SendMsg(Owner, WM_INITMENU, WMenu[W], 0);
    BarWin := W;
    SetBarSel(W, Bar, Owner, Not Keys);
  End
  Else
  Begin
    Dummy := SendMsg(Owner, WM_INITMENU, H, 0);
    OpenPopup(0, H, X, Y, Owner);
    If Keys Then SelectPop(0, 0, Owner);
  End;
  Done := False;
  Down := Not Keys;
  Moved := False;
  While Not Done And Not SessionEnd Do
  Begin
    If Not RawWait(K, Ma, Mb, Mc, 50) Then Continue;
    If Not WUsed[Owner] Then Break;
    If (K = WM_MOUSEMOVE) Or (K = WM_LBUTTONDOWN) Or (K = WM_LBUTTONUP) Or (K = WM_RBUTTONUP) Then
    Begin
      MouseX := Ma; MouseY := Mb;
      If K = WM_MOUSEMOVE Then Moved := True;
      If K = WM_LBUTTONDOWN Then Down := True;
      { quel niveau ? }
      L := -1;
      For I := PopN - 1 Downto 0 Do
        If (L < 0) And (PopWin[I] <> 0) And (Ma >= WX1[PopWin[I]]) And (Ma < WX2[PopWin[I]]) And
           (Mb >= WY1[PopWin[I]]) And (Mb < WY2[PopWin[I]]) Then L := I;
      If L >= 0 Then
      Begin
        It := PopItemAt(L, Ma, Mb);
        If (K = WM_MOUSEMOVE) Or (K = WM_LBUTTONDOWN) Then
        Begin
          If It <> PopSel[L] Then
          Begin
            SelectPop(L, It, Owner);
            OpenSub(L, Owner);
          End
          Else If PopN > L + 1 Then ClosePopups(L + 1);
          If (It >= 0) And (PopN = L + 1) Then OpenSub(L, Owner);
        End
        Else If (It >= 0) And (Down Or Moved) Then
        Begin
          M := MnOf(PopMenu[L]);
          J := MnItem[M, It];
          If ((MiFlags[J] And MF_POPUP) = 0) And ((MiFlags[J] And (MF_GRAYED Or MF_DISABLED)) = 0) Then
          Begin
            Cmd := MiId[J];
            If Cmd = 0 Then Cmd := -1;
            Done := True;
          End;
        End;
      End
      Else If BarMode And (BarItemAt(W, Ma, Mb) >= 0) Then
      Begin
        It := BarItemAt(W, Ma, Mb);
        If (K <> WM_LBUTTONUP) And (It <> BarSel) Then SetBarSel(W, It, Owner, True)
        Else If (K = WM_LBUTTONDOWN) And (It = BarSel) And (PopN = 0) Then SetBarSel(W, It, Owner, True)
        Else If (K = WM_LBUTTONUP) And (PopN = 0) Then
        Begin
          M := MnOf(WMenu[W]);
          J := MnItem[M, It];
          If ((MiFlags[J] And MF_POPUP) = 0) And ((MiFlags[J] And (MF_GRAYED Or MF_DISABLED)) = 0) Then
          Begin
            Cmd := MiId[J];
            Done := True;
          End;
        End;
      End
      Else If K = WM_LBUTTONDOWN Then Done := True
      Else If (K = WM_LBUTTONUP) And Moved And Not BarMode Then Done := True;
    End
    Else If K = WM_KEYDOWN Then
    Begin
      KeyDown[Ma And 255] := True;
      L := PopN - 1;
      Case Ma Of
        VK_ESCAPE :
          Begin
            If L >= 1 Then ClosePopups(L)
            Else If (L = 0) And BarMode Then ClosePopups(0)
            Else Done := True;
          End;
        VK_MENU, VK_F10 : Done := True;
        VK_UP, VK_DOWN :
          If L >= 0 Then
          Begin
            M := MnOf(PopMenu[L]);
            I := PopSel[L];
            N := 0;
            Repeat
              If Ma = VK_DOWN Then I := (I + 1) Mod MnN[M] Else I := (I + MnN[M] - 1) Mod MnN[M];
              Inc(N);
            Until ((MiFlags[MnItem[M, I]] And MF_SEPARATOR) = 0) Or (N > MnN[M]);
            SelectPop(L, I, Owner);
          End
          Else If BarMode And (Ma = VK_DOWN) Then SetBarSel(W, BarSel, Owner, True);
        VK_LEFT, VK_RIGHT :
          If BarMode And ((L <= 0) Or (Ma = VK_LEFT) And (L = 0)) Then
          Begin
            M := MnOf(WMenu[W]);
            If (M >= 0) And (MnN[M] > 0) Then
            Begin
              If (Ma = VK_RIGHT) And (L >= 0) And (PopSel[L] >= 0) And
                 ((MiFlags[MnItem[MnOf(PopMenu[L]), PopSel[L]]] And MF_POPUP) <> 0) Then OpenSub(L, Owner)
              Else
              Begin
                If Ma = VK_RIGHT Then I := (BarSel + 1) Mod MnN[M] Else I := (BarSel + MnN[M] - 1) Mod MnN[M];
                SetBarSel(W, I, Owner, L >= 0);
                If PopN > 0 Then SelectPop(0, 0, Owner);
              End;
            End;
          End
          Else If (Ma = VK_LEFT) And (L >= 1) Then ClosePopups(L)
          Else If (Ma = VK_RIGHT) And (L >= 0) Then
          Begin
            OpenSub(L, Owner);
            If PopN > L + 1 Then SelectPop(L + 1, 0, Owner);
          End;
        VK_RETURN :
          If (L >= 0) And (PopSel[L] >= 0) Then
          Begin
            M := MnOf(PopMenu[L]);
            J := MnItem[M, PopSel[L]];
            If (MiFlags[J] And MF_POPUP) <> 0 Then
            Begin
              OpenSub(L, Owner);
              If PopN > L + 1 Then SelectPop(L + 1, 0, Owner);
            End
            Else If (MiFlags[J] And (MF_GRAYED Or MF_DISABLED)) = 0 Then
            Begin
              Cmd := MiId[J];
              Done := True;
            End;
          End
          Else If BarMode And (BarSel >= 0) Then
          Begin
            SetBarSel(W, BarSel, Owner, True);
            If PopN > 0 Then SelectPop(0, 0, Owner)
            Else
            Begin
              M := MnOf(WMenu[W]);
              J := MnItem[M, BarSel];
              If (MiFlags[J] And (MF_GRAYED Or MF_DISABLED)) = 0 Then
              Begin
                Cmd := MiId[J];
                Done := True;
              End;
            End;
          End;
      Else
        { lettre soulignee }
        If Mc > 32 Then
        Begin
          If L >= 0 Then M := MnOf(PopMenu[L]) Else M := MnOf(WMenu[W]);
          If M >= 0 Then
            For I := 0 To MnN[M] - 1 Do
            Begin
              S := MiTxt(MnItem[M, I)];
              J := Pos('&', S);
              If (J > 0) And (J < Length(S)) And (UpCh(Ord(S[J + 1])) = UpCh(Mc)) Then
              Begin
                If L >= 0 Then
                Begin
                  SelectPop(L, I, Owner);
                  J := MnItem[M, I];
                  If (MiFlags[J] And MF_POPUP) <> 0 Then
                  Begin
                    OpenSub(L, Owner);
                    If PopN > L + 1 Then SelectPop(L + 1, 0, Owner);
                  End
                  Else If (MiFlags[J] And (MF_GRAYED Or MF_DISABLED)) = 0 Then
                  Begin
                    Cmd := MiId[J];
                    Done := True;
                  End;
                End
                Else
                Begin
                  SetBarSel(W, I, Owner, True);
                  If PopN > 0 Then SelectPop(0, 0, Owner)
                  Else
                  Begin
                    J := MnItem[M, I];
                    Cmd := MiId[J];
                    Done := True;
                  End;
                End;
                Break;
              End;
            End;
        End;
      End;
    End
    Else If K = WM_KEYUP Then KeyDown[Ma And 255] := False;
    If BarMode And (PopN = 0) And Not Keys And Not Done And (K = WM_LBUTTONUP) Then Done := True;
  End;
  ClosePopups(0);
  MenuLoopOn := False;
  If BarMode Then
  Begin
    BarSel := -1;
    BarWin := 0;
    If WUsed[W] Then DrawMenuBar(W);
  End;
  If WUsed[Owner] Then Dummy := SendMsg(Owner, WM_MENUSELECT, 0, MkLong($FFFF, 0));
  If Cmd = -1 Then Cmd := 0;
  TrackMenu := Cmd;
End;

{ menu systeme (Restaurer, Deplacer, Taille, Reduire, Agrandir, Fermer) }
Procedure SysMenuInit;
Begin
  SysMenuH := NewMenu;
  MnSys[MnOf(SysMenuH)] := True;
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_RESTORE, '&Restaurer'));
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_MOVE, '&D'#130'placer'));
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_SIZE, '&Taille'));
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_MINIMIZE, 'R'#130'd&uire'));
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_MAXIMIZE, 'A&grandir'));
  Dummy := Ord(MenuInsert(SysMenuH, -1, MF_SEPARATOR, 0, ''));
  Dummy := Ord(MenuInsert(SysMenuH, -1, 0, SC_CLOSE, '&Fermer'#9'Alt+F4'));
End;

Procedure SetSysItem(Id : LongInt; On : Boolean);
Var K, Mi, P : LongInt;
Begin
  K := MenuFind(SysMenuH, Id, 0, Mi, P);
  If K < 0 Then Exit;
  If On Then MiFlags[K] := MiFlags[K] And Not MF_GRAYED Else MiFlags[K] := MiFlags[K] Or MF_GRAYED;
End;

Procedure ShowSysMenu(W : LongInt; Keys : Boolean);
Var S, C, X, Y : LongInt;
Begin
  S := WStyle[W];
  SetSysItem(SC_RESTORE, (S And (WS_MINIMIZE Or WS_MAXIMIZE)) <> 0);
  SetSysItem(SC_MOVE, (S And WS_MAXIMIZE) = 0);
  SetSysItem(SC_SIZE, ((S And WS_THICKFRAME) <> 0) And ((S And (WS_MINIMIZE Or WS_MAXIMIZE)) = 0));
  SetSysItem(SC_MINIMIZE, ((S And WS_MINIMIZEBOX) <> 0) And ((S And WS_MINIMIZE) = 0));
  SetSysItem(SC_MAXIMIZE, ((S And WS_MAXIMIZEBOX) <> 0) And ((S And WS_MAXIMIZE) = 0));
  If (S And WS_MINIMIZE) <> 0 Then
  Begin
    X := WX1[W]; Y := WY1[W] - 120;
  End
  Else
  Begin
    X := WX1[W] + FrameW(W); Y := CaptionY(W) + CapH;
  End;
  C := TrackMenu(W, SysMenuH, -1, X, Y, Keys);
  If (C <> 0) And WUsed[W] Then Dummy := Ord(PostMsg(W, WM_SYSCOMMAND, C, 0));
End;

{ ---- deplacement et taille a la souris (contour en ou exclusif) ---- }

Procedure XorFrame(X1, Y1, X2, Y2 : LongInt);
Var I : LongInt;
Begin
  ClipSet(0, 0, 0, ScrW, ScrH);
  For I := 0 To 2 Do
  Begin
    CW := 0;
    CInvert(X1 + I, Y1 + I, X2 - I, Y1 + I + 1);
    CInvert(X1 + I, Y2 - I - 1, X2 - I, Y2 - I);
    CInvert(X1 + I, Y1 + I + 1, X1 + I + 1, Y2 - I - 1);
    CInvert(X2 - I - 1, Y1 + I + 1, X2 - I, Y2 - I - 1);
  End;
End;

Procedure DragFrame(W, Ht, Mx, My : LongInt);
Var X1, Y1, X2, Y2, Nx1, Ny1, Nx2, Ny2, K, A, B, C, Dx, Dy, Px, Py : LongInt; Done, Cancel, Moved : Boolean;
Begin
  X1 := WX1[W]; Y1 := WY1[W]; X2 := WX2[W]; Y2 := WY2[W];
  Nx1 := X1; Ny1 := Y1; Nx2 := X2; Ny2 := Y2;
  Px := 0; Py := 0;
  If IsChild_(W) Then
  Begin
    Px := WCX1[WParent[W]]; Py := WCY1[WParent[W]];
  End;
  Done := False; Cancel := False; Moved := False;
  MenuLoopOn := True;
  Repeat
    If RawWait(K, A, B, C, 50) Then
    Begin
      If K = WM_MOUSEMOVE Then
      Begin
        MouseX := A; MouseY := B;
        Dx := A - Mx; Dy := B - My;
        If Moved Then XorFrame(Nx1, Ny1, Nx2, Ny2);
        Nx1 := X1; Ny1 := Y1; Nx2 := X2; Ny2 := Y2;
        Case Ht Of
          HTCAPTION : Begin
                        Nx1 := X1 + Dx; Nx2 := X2 + Dx; Ny1 := Y1 + Dy; Ny2 := Y2 + Dy;
                      End;
          HTLEFT : Nx1 := X1 + Dx;
          HTRIGHT : Nx2 := X2 + Dx;
          HTTOP : Ny1 := Y1 + Dy;
          HTBOTTOM : Ny2 := Y2 + Dy;
          HTTOPLEFT : Begin Nx1 := X1 + Dx; Ny1 := Y1 + Dy; End;
          HTTOPRIGHT : Begin Nx2 := X2 + Dx; Ny1 := Y1 + Dy; End;
          HTBOTTOMLEFT : Begin Nx1 := X1 + Dx; Ny2 := Y2 + Dy; End;
          HTBOTTOMRIGHT : Begin Nx2 := X2 + Dx; Ny2 := Y2 + Dy; End;
        End;
        If Nx2 - Nx1 < 80 Then
        Begin
          If Nx1 <> X1 Then Nx1 := Nx2 - 80 Else Nx2 := Nx1 + 80;
        End;
        If Ny2 - Ny1 < 30 Then
        Begin
          If Ny1 <> Y1 Then Ny1 := Ny2 - 30 Else Ny2 := Ny1 + 30;
        End;
        XorFrame(Nx1, Ny1, Nx2, Ny2);
        Moved := True;
      End
      Else If K = WM_LBUTTONUP Then Done := True
      Else If (K = WM_KEYDOWN) And (A = VK_ESCAPE) Then
      Begin
        Done := True; Cancel := True;
      End;
    End;
    If Not WUsed[W] Then
    Begin
      MenuLoopOn := False;
      Exit;
    End;
  Until Done Or SessionEnd;
  If Moved Then XorFrame(Nx1, Ny1, Nx2, Ny2);
  MenuLoopOn := False;
  If Moved And Not Cancel Then
  Begin
    MoveWin(W, Nx1, Ny1, Nx2, Ny2, True);
    WRx1[W] := WX1[W]; WRy1[W] := WY1[W]; WRx2[W] := WX2[W]; WRy2[W] := WY2[W];
  End;
End;

{ bouton de la barre de titre (reduire, agrandir) : enfonce tant que le
  bouton de la souris est tenu ; True s'il est relache dessus }
Function TrackCapBtn(W, Ht : LongInt) : Boolean;
Var K, A, B, C : LongInt; Done, Inside : Boolean;
Begin
  TrackCapBtn := True;
  Inside := True;
  Done := False;
  MenuLoopOn := True;
  Repeat
    If RawWait(K, A, B, C, 50) Then
    Begin
      If K = WM_MOUSEMOVE Then
      Begin
        MouseX := A; MouseY := B;
        Inside := NcHit(W, A, B) = Ht;
      End
      Else If K = WM_LBUTTONUP Then
      Begin
        Inside := NcHit(W, A, B) = Ht;
        Done := True;
      End;
    End;
  Until Done Or SessionEnd Or Not WUsed[W];
  MenuLoopOn := False;
  TrackCapBtn := Inside;
End;

Procedure SBRectTrack(W, Bar, X, Y : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  SBRect(W, Bar, X1, Y1, X2, Y2);
  MenuLoopOn := True;
  TrackSB(W, Bar, X1, Y1, X2, Y2, 0, X, Y);
  MenuLoopOn := False;
End;

Procedure NcLButton(W, Ht, X, Y : LongInt);
Var Top : LongInt;
Begin
  Top := TopOf(W);
  Case Ht Of
    HTCAPTION :
      If (WStyle[W] And WS_MAXIMIZE) = 0 Then DragFrame(W, HTCAPTION, X, Y);
    HTSYSMENU : ShowSysMenu(W, False);
    HTMENU : Begin
               Top := TrackMenu(W, 0, BarItemAt(W, X, Y), 0, 0, False);
               If (Top <> 0) And WUsed[W] Then Dummy := Ord(PostMsg(W, WM_COMMAND, Top, 0));
             End;
    HTREDUCE : If TrackCapBtn(W, Ht) Then Dummy := SendMsg(W, WM_SYSCOMMAND, SC_MINIMIZE, 0);
    HTZOOM : If TrackCapBtn(W, Ht) Then
             Begin
               If (WStyle[W] And WS_MAXIMIZE) <> 0 Then Dummy := SendMsg(W, WM_SYSCOMMAND, SC_RESTORE, 0)
               Else Dummy := SendMsg(W, WM_SYSCOMMAND, SC_MAXIMIZE, 0);
             End;
    HTVSCROLL, HTHSCROLL :
      Begin
        If Ht = HTVSCROLL Then SBRectTrack(W, 1, X, Y)
        Else SBRectTrack(W, 0, X, Y);
      End;
    HTLEFT..HTBOTTOMRIGHT :
      If (WStyle[W] And WS_MAXIMIZE) = 0 Then DragFrame(W, Ht, X, Y);
  End;
End;

{ ==================================================================== }
{ Partie 6 (suite) - DefWindowProc, controles, boites de dialogue       }
{ ==================================================================== }

Const
  BN_CLICKED = 0; IDOK = 1; IDCANCEL = 2; IDABORT = 3; IDRETRY = 4; IDIGNORE = 5; IDYES = 6; IDNO = 7;
  DLGC_WANTARROWS = 1; DLGC_WANTTAB = 2; DLGC_WANTALLKEYS = 4; DLGC_HASSETSEL = 8;
  DLGC_DEFPUSHBUTTON = $10; DLGC_UNDEFPUSHBUTTON = $20; DLGC_RADIOBUTTON = $40;
  DLGC_WANTCHARS = $80; DLGC_STATIC = $100; DLGC_BUTTON = $2000;
  CTLCOLOR_MSGBOX = 0; CTLCOLOR_EDIT = 1; CTLCOLOR_LISTBOX = 2; CTLCOLOR_BTN = 3;
  CTLCOLOR_DLG = 4; CTLCOLOR_SCROLLBAR = 5; CTLCOLOR_STATIC = 6;

Var
  SysBr : Array[0..20] Of LongInt;
  Clip : String;                          { presse-papiers (texte) }
  ClipLong, ClipLongN : LongInt;

Function SysBrush(I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I > 20) Then SysBrush := StockObj[0] Else SysBrush := SysBr[I];
End;

Function CD(W, Ofs : LongInt) : LongInt;
Begin
  If WCD[W] = 0 Then CD := 0 Else CD := RdL(WCD[W] + Ofs);
End;

Procedure SetCD(W, Ofs, V : LongInt);
Var P : Pointer;
Begin
  If WCD[W] = 0 Then
  Begin
    GetMem(P, 64);
    FillChar(P^, 64, 0);
    WCD[W] := LongInt(P);
  End;
  WrL(WCD[W] + Ofs, V);
End;

Function ParentNotify(W, Code : LongInt) : LongInt;
Begin
  ParentNotify := 0;
  If IsChild_(W) And WUsed[WParent[W]] Then
    ParentNotify := SendMsg(WParent[W], WM_COMMAND, WIdM[W], MkLong(HW(W), Code));
End;

{ couleurs d'un controle (WM_CTLCOLOR au parent) : rend le pinceau et
  regle CtlFg / CtlBg }
Var
  CtlFg, CtlBg, CtlBgMode : LongInt;

Function CtlColor(W, Kind : LongInt) : LongInt;
Var D, Br, P : LongInt;
Begin
  D := NewDC(W, False);
  CtlColor := SysBrush(COLOR_WINDOW);
  CtlFg := SysC(COLOR_WINDOWTEXT);
  CtlBg := SysC(COLOR_WINDOW);
  CtlBgMode := 2;
  If D < 0 Then Exit;
  DcTxtC[D] := SysColor[COLOR_WINDOWTEXT];
  DcBkC[D] := SysColor[COLOR_WINDOW];
  P := W;
  If IsChild_(W) Then P := WParent[W];
  Br := SendMsg(P, WM_CTLCOLOR, DCBase + D, MkLong(HW(W), Kind)) And $FFFF;
  If Br <> 0 Then CtlColor := Br;
  CtlFg := Nearest(DcTxtC[D]);
  CtlBg := Nearest(DcBkC[D]);
  CtlBgMode := DcBkMode[D];
  FreeDC(D);
End;

{ remplir la zone cliente (ecran) avec un pinceau }
Procedure FillClient(W, X1, Y1, X2, Y2, Br : LongInt);
Var D : LongInt;
Begin
  D := NewDC(W, False);
  If D < 0 Then Exit;
  FillWithBrush(D, X1 - WCX1[W], Y1 - WCY1[W], X2 - WCX1[W], Y2 - WCY1[W], Br);
  FreeDC(D);
End;


{ ---- DefWindowProc ---- }

Var
  AltDown : Boolean;

Function DefWnd(W, Msg, Wp, Lp : LongInt) : LongInt;
Var A, N, X, Y, Br, M, I, K : LongInt; S : String;
Begin
  DefWnd := 0;
  If (W <= 1) Or Not WUsed[W] Then Exit;
  Case Msg Of
    WM_NCCREATE : DefWnd := 1;
    WM_NCHITTEST : DefWnd := NcHit(W, S16(Lp), S16(Lp Shr 16));
    WM_NCPAINT : DrawNC(W);
    WM_NCACTIVATE : Begin
                      DrawNC(W);
                      DefWnd := 1;
                    End;
    WM_NCLBUTTONDOWN : NcLButton(W, Wp, S16(Lp), S16(Lp Shr 16));
    WM_NCLBUTTONDBLCLK :
      If (Wp = HTCAPTION) And ((WStyle[W] And WS_MAXIMIZEBOX) <> 0) Then
      Begin
        If (WStyle[W] And (WS_MAXIMIZE Or WS_MINIMIZE)) <> 0 Then Dummy := SendMsg(W, WM_SYSCOMMAND, SC_RESTORE, 0)
        Else Dummy := SendMsg(W, WM_SYSCOMMAND, SC_MAXIMIZE, 0);
      End
      Else If (Wp = HTCAPTION) And ((WStyle[W] And WS_MINIMIZE) <> 0) Then Dummy := SendMsg(W, WM_SYSCOMMAND, SC_RESTORE, 0)
      Else If Wp = HTSYSMENU Then Dummy := SendMsg(W, WM_SYSCOMMAND, SC_CLOSE, 0);
    WM_SETTEXT : Begin
                   If (Lp And LongInt($FFFF0000)) <> 0 Then SetWText(W, Lin(Lp), StrLenZ(Lin(Lp))) Else SetWStr(W, '');
                   If HasCaption(W) Or ((WStyle[W] And WS_MINIMIZE) <> 0) Then
                   Begin
                     DrawNC(W);
                     If (WStyle[W] And WS_MINIMIZE) <> 0 Then DeskPaint(WX1[W] - 40, WY2[W], WX2[W] + 40, WY2[W] + 20);
                   End;
                   DefWnd := 1;
                 End;
    WM_GETTEXT : Begin
                   A := Lin(Lp);
                   N := WTxtLen[W];
                   If N > Wp - 1 Then N := Wp - 1;
                   If (A <> 0) And (Wp > 0) Then
                   Begin
                     If N > 0 Then MemCopy(WTxt[W], A, N);
                     WrB(A + Max(N, 0), 0);
                     DefWnd := Max(N, 0);
                   End;
                 End;
    WM_GETTEXTLENGTH : DefWnd := WTxtLen[W];
    WM_PAINT : Begin
                 A := XAlloc(32);
                 Dummy := BeginPaintW(W, A);
                 EndPaintW(W, A);
               End;
    WM_ERASEBKGND :
      Begin
        Br := ClassBrush(W);
        If Br <> 0 Then
        Begin
          A := DcOf(Wp);
          If A >= 0 Then
          Begin
            FillWithBrush(A, -10000, -10000, 10000, 10000, Br);
            DefWnd := 1;
          End;
        End;
      End;
    WM_ICONERASEBKGND : DefWnd := 1;
    WM_CLOSE : DestroyWin(W);
    WM_SYSCOMMAND :
      Case Wp And $FFF0 Of
        SC_CLOSE : Dummy := SendMsg(W, WM_CLOSE, 0, 0);
        SC_MINIMIZE : ShowWin(W, 6);
        SC_MAXIMIZE : ShowWin(W, 3);
        SC_RESTORE : ShowWin(W, 9);
        SC_MOVE : DragFrame(W, HTCAPTION, MouseX, MouseY);
        SC_SIZE : DragFrame(W, HTBOTTOMRIGHT, MouseX, MouseY);
        SC_KEYMENU :
          Begin
            K := Lp And $FFFF;
            If K = 32 Then ShowSysMenu(W, True)
            Else If HasMenuBar(W) Then
            Begin
              I := 0;
              If K <> 0 Then
              Begin
                M := MnOf(WMenu[W]);
                I := -1;
                For N := 0 To MnN[M] - 1 Do
                Begin
                  S := MiTxt(MnItem[M, N)];
                  X := Pos('&', S);
                  If (I < 0) And (X > 0) And (X < Length(S)) And (UpCh(Ord(S[X + 1])) = UpCh(K)) Then I := N;
                End;
                If I < 0 Then
                Begin
                  Dummy := DosBeep(880, 30);
                  Exit;
                End;
              End;
              X := TrackMenu(W, 0, I, 0, 0, K = 0);
              If X <> 0 Then
              Begin
                If WUsed[W] Then Dummy := Ord(PostMsg(W, WM_COMMAND, X, 0));
              End;
            End
            Else If (WStyle[W] And WS_SYSMENU) <> 0 Then ShowSysMenu(W, True);
          End;
      End;
    WM_SYSKEYDOWN :
      Begin
        If (Wp = VK_F4) And ((Lp And $20000000) <> 0) Then Dummy := Ord(PostMsg(TopOf(W), WM_SYSCOMMAND, SC_CLOSE, 0))
        Else If (Wp = VK_MENU) Or (Wp = VK_F10) Then AltDown := True
        Else AltDown := False;
      End;
    WM_SYSKEYUP :
      If ((Wp = VK_MENU) Or (Wp = VK_F10)) And AltDown Then
      Begin
        AltDown := False;
        Dummy := SendMsg(TopOf(W), WM_SYSCOMMAND, SC_KEYMENU, 0);
      End;
    WM_SYSCHAR :
      Begin
        AltDown := False;
        If (Lp And $20000000) <> 0 Then
        Begin
          If Wp = 32 Then ShowSysMenu(TopOf(W), True)
          Else Dummy := SendMsg(TopOf(W), WM_SYSCOMMAND, SC_KEYMENU, Wp);
        End;
      End;
    WM_CTLCOLOR :
      Begin
        A := DcOf(Wp);
        If A >= 0 Then
        Begin
          DcTxtC[A] := SysColor[COLOR_WINDOWTEXT];
          DcBkC[A] := SysColor[COLOR_WINDOW];
        End;
        If (Lp Shr 16) = CTLCOLOR_SCROLLBAR Then DefWnd := SysBrush(COLOR_SCROLLBAR)
        Else DefWnd := SysBrush(COLOR_WINDOW);
      End;
    WM_MOUSEACTIVATE : DefWnd := 1;
    WM_ACTIVATE : If (Wp <> 0) And ((WStyle[W] And WS_MINIMIZE) = 0) And Not IsChild_(W) Then
                  Begin
                    If (FocusW = 0) Or (TopOf(FocusW) <> W) Then SetFocusW(W);
                  End;
    WM_QUERYENDSESSION, WM_QUERYOPEN : DefWnd := 1;
    WM_SETCURSOR : DefWnd := 0;
    WM_GETFONT : DefWnd := WFont[W];
    WM_SETFONT : WFont[W] := Wp;
    WM_VKEYTOITEM, WM_CHARTOITEM : DefWnd := -1;
    WM_CANCELMODE : If CaptureW = W Then CaptureW := 0;
    WM_RBUTTONUP : ;
    WM_SHOWWINDOW : ;
  End;
End;

{ ---- texte multi-ligne dans un rectangle (DrawText simplifie) ---- }

Function WrapLine(Var S : String; MaxW : LongInt) : String;
Var I, Last : LongInt; R : String;
Begin
  I := Pos(#13, S);
  If (I > 0) And (I * 8 <= MaxW + 8) Then
  Begin
    R := Copy(S, 1, I - 1);
    S := Copy(S, I + 1, 255);
    If (Length(S) > 0) And (S[1] = #10) Then S := Copy(S, 2, 255);
    WrapLine := R;
    Exit;
  End;
  I := Pos(#10, S);
  If (I > 0) And (I * 8 <= MaxW + 8) Then
  Begin
    R := Copy(S, 1, I - 1);
    S := Copy(S, I + 1, 255);
    WrapLine := R;
    Exit;
  End;
  If TextW(S, True) <= MaxW Then
  Begin
    R := S;
    S := '';
    WrapLine := R;
    Exit;
  End;
  Last := 0;
  For I := 1 To Length(S) Do
  Begin
    If TextW(Copy(S, 1, I), True) > MaxW Then Break;
    If S[I] = ' ' Then Last := I;
  End;
  If Last = 0 Then
  Begin
    Last := I - 1;
    If Last < 1 Then Last := 1;
    R := Copy(S, 1, Last);
    S := Copy(S, Last + 1, 255);
  End
  Else
  Begin
    R := Copy(S, 1, Last - 1);
    S := Copy(S, Last + 1, 255);
  End;
  WrapLine := R;
End;

{ ---- BUTTON ---- }

Procedure RadioGlyph(Sx, Sy : LongInt; Ck, Pr : Boolean);
Var X, Y, D : LongInt;
Begin
  For Y := 0 To 11 Do
    For X := 0 To 11 Do
    Begin
      D := Sqr(2 * X - 11) + Sqr(2 * Y - 11);
      If D <= 81 Then
      Begin
        If Ck And (D <= 25) Then CPix(Sx + X, Sy + Y, C_BLACK)
        Else If Pr And (D > 49) Then CPix(Sx + X, Sy + Y, C_BLACK)
        Else CPix(Sx + X, Sy + Y, C_WHITE);
      End
      Else If D <= 130 Then CPix(Sx + X, Sy + Y, C_BLACK);
    End;
  Dirty(Sx, Sy, Sx + 12, Sy + 12);
End;

Procedure PaintButton(W : LongInt);
Var T, St, X1, Y1, X2, Y2, Fg, Br, D, Ck, Sx, Sy, Tw, Ps : LongInt; S, L : String; Foc : Boolean;
Begin
  If Not WVisible(W) Then Exit;
  MapCheck;
  T := WStyle[W] And $F;
  S := WText(W);
  X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY2[W];
  Foc := FocusW = W;
  Ps := WUser2[W];
  If T = $B Then Exit;
  If (T = 0) Or (T = 1) Or (T = 8) Then
  Begin
    Dummy := CtlColor(W, CTLCOLOR_BTN);
    ClipSet(W, X1, Y1, X2, Y2);
    CFill(X1, Y1, X2, Y2, SysC(COLOR_BTNFACE));
    { bord noir arrondi ; plus epais pour le bouton par defaut }
    CHLine(X1 + 1, X2 - 2, Y1, C_BLACK); CHLine(X1 + 1, X2 - 2, Y2 - 1, C_BLACK);
    CVLine(X1, Y1 + 1, Y2 - 2, C_BLACK); CVLine(X2 - 1, Y1 + 1, Y2 - 2, C_BLACK);
    Fg := SysC(COLOR_BTNTEXT);
    If (WStyle[W] And WS_DISABLED) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
    D := 1;
    If (T = 1) Or ((WState[W] And 1) <> 0) Then
    Begin
      CRect(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BLACK);
      D := 2;
    End;
    If (Ps And 4) <> 0 Then
    Begin
      CHLine(X1 + D, X2 - D - 1, Y1 + D, C_GRAY);
      CVLine(X1 + D, Y1 + D, Y2 - D - 1, C_GRAY);
      Sx := 1; Sy := 1;
    End
    Else
    Begin
      CBevel(X1 + D, Y1 + D, X2 - D, Y2 - D, C_WHITE, C_GRAY, 1);
      CBevel(X1 + D + 1, Y1 + D + 1, X2 - D - 1, Y2 - D - 1, C_WHITE, C_GRAY, 1);
      CHLine(X1 + D + 1, X2 - D - 2, Y1 + D + 1, SysC(COLOR_BTNHIGHLIGHT));
      Sx := 0; Sy := 0;
    End;
    Tw := TextW(S, True);
    ClipSet(W, X1 + 3, Y1 + 3, X2 - 3, Y2 - 3);
    Dummy := CText((X1 + X2 - Tw) Div 2 + Sx, (Y1 + Y2 - 16) Div 2 + Sy, S, Fg, -1, True);
    If Foc Then
    Begin
      ClipSet(W, X1, Y1, X2, Y2);
      CFocus((X1 + X2 - Tw) Div 2 - 2 + Sx, (Y1 + Y2 - 16) Div 2 + Sy, (X1 + X2 + Tw) Div 2 + 2 + Sx, (Y1 + Y2 + 16) Div 2 + Sy);
    End;
    Exit;
  End;
  Br := CtlColor(W, CTLCOLOR_BTN);
  FillClient(W, X1, Y1, X2, Y2, Br);
  ClipSet(W, X1, Y1, X2, Y2);
  Fg := CtlFg;
  If (WStyle[W] And WS_DISABLED) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
  If T = 7 Then
  Begin
    { cadre de groupe }
    CRect(X1, Y1 + 7, X2, Y2, C_BLACK);
    If S <> '' Then
    Begin
      If CtlBgMode = 1 Then Dummy := CText(X1 + 8, Y1, ' ' + S + ' ', Fg, -1, True)
      Else Dummy := CText(X1 + 8, Y1, ' ' + S + ' ', Fg, CtlBg, True);
    End;
    Exit;
  End;
  { case a cocher, bouton radio }
  Ck := WUser[W];
  Sy := (Y1 + Y2) Div 2 - 6;
  If (WStyle[W] And $20) <> 0 Then Sx := X2 - 13 Else Sx := X1;
  If (T = 4) Or (T = 9) Then RadioGlyph(Sx, Sy, Ck <> 0, (Ps And 4) <> 0)
  Else
  Begin
    CFill(Sx, Sy, Sx + 12, Sy + 12, C_WHITE);
    CRect(Sx, Sy, Sx + 12, Sy + 12, C_BLACK);
    If (Ps And 4) <> 0 Then CRect(Sx + 1, Sy + 1, Sx + 11, Sy + 11, C_BLACK);
    If Ck = 1 Then
      For X1 := 2 To 9 Do
      Begin
        CPix(Sx + X1, Sy + X1, C_BLACK);
        CPix(Sx + 11 - X1, Sy + X1, C_BLACK);
      End
    Else If Ck = 2 Then CFill(Sx + 2, Sy + 2, Sx + 10, Sy + 10, C_GRAY);
    Dirty(Sx, Sy, Sx + 12, Sy + 12);
  End;
  If (WStyle[W] And $20) <> 0 Then
  Begin
    L := S;
    Tw := TextW(L, True);
    Dummy := CText(Sx - 4 - Tw, (Y1 + Y2 - 16) Div 2, L, Fg, -1, True);
    If Foc Then CFocus(Sx - 6 - Tw, (Y1 + Y2 - 16) Div 2, Sx - 2, (Y1 + Y2 + 16) Div 2);
  End
  Else
  Begin
    Tw := TextW(S, True);
    Dummy := CText(Sx + 18, (Y1 + Y2 - 16) Div 2, S, Fg, -1, True);
    If Foc And (S <> '') Then CFocus(Sx + 16, (Y1 + Y2 - 16) Div 2, Sx + 20 + Tw, (Y1 + Y2 + 16) Div 2);
  End;
End;

Procedure ButtonClick(W : LongInt);
Var T, C, P : LongInt;
Begin
  T := WStyle[W] And $F;
  If T = 3 Then WUser[W] := 1 - Ord(WUser[W] <> 0)
  Else If T = 6 Then WUser[W] := (WUser[W] + 1) Mod 3
  Else If T = 9 Then
  Begin
    { decocher les autres boutons radio automatiques du groupe }
    P := WParent[W];
    C := WChild[P];
    While C <> 0 Do
    Begin
      If (C <> W) And (WCtl[C] = NP_BUTTON) And ((WStyle[C] And $F) = 9) And (WUser[C] <> 0) Then
      Begin
        WUser[C] := 0;
        PaintButton(C);
      End;
      C := WNext[C];
    End;
    WUser[W] := 1;
  End;
  PaintButton(W);
  Dummy := ParentNotify(W, BN_CLICKED);
End;

Function ButtonProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var T, X, Y : LongInt; Inside : Boolean;
Begin
  ButtonProc := 0;
  T := WStyle[W] And $F;
  Case Msg Of
    WM_CREATE : WUser[W] := 0;
    WM_PAINT : Begin
                 ButtonProc := DefWnd(W, Msg, Wp, Lp);
                 If T = $B Then
                 Begin
                   ButtonProc := 0;
                   Exit;
                 End;
                 PaintButton(W);
               End;
    WM_ERASEBKGND : ButtonProc := 1;
    WM_NCHITTEST : If T = 7 Then ButtonProc := HTTRANSPARENT Else ButtonProc := DefWnd(W, Msg, Wp, Lp);
    WM_GETDLGCODE : Case T Of
                      0 : If (WState[W] And 1) <> 0 Then ButtonProc := DLGC_BUTTON Or DLGC_DEFPUSHBUTTON
                          Else ButtonProc := DLGC_BUTTON Or DLGC_UNDEFPUSHBUTTON;
                      1 : ButtonProc := DLGC_BUTTON Or DLGC_DEFPUSHBUTTON;
                      4, 9 : ButtonProc := DLGC_BUTTON Or DLGC_RADIOBUTTON;
                      7 : ButtonProc := DLGC_STATIC;
                    Else
                      ButtonProc := DLGC_BUTTON;
                    End;
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK :
      If T <> 7 Then
      Begin
        CaptureW := W;
        WUser2[W] := WUser2[W] Or 4 Or 16;
        If FocusW <> W Then SetFocusW(W);
        PaintButton(W);
      End;
    WM_MOUSEMOVE :
      If (CaptureW = W) And ((WUser2[W] And 16) <> 0) Then
      Begin
        X := S16(Lp); Y := S16(Lp Shr 16);
        Inside := (X >= 0) And (Y >= 0) And (X < WCX2[W] - WCX1[W]) And (Y < WCY2[W] - WCY1[W]);
        If Inside <> ((WUser2[W] And 4) <> 0) Then
        Begin
          If Inside Then WUser2[W] := WUser2[W] Or 4 Else WUser2[W] := WUser2[W] And Not 4;
          PaintButton(W);
        End;
      End;
    WM_LBUTTONUP :
      If CaptureW = W Then
      Begin
        CaptureW := 0;
        Inside := (WUser2[W] And 4) <> 0;
        WUser2[W] := WUser2[W] And Not (4 Or 16);
        PaintButton(W);
        If Inside Then ButtonClick(W);
      End;
    WM_KEYDOWN : If (Wp = VK_SPACE) And (T <> 7) Then
                 Begin
                   WUser2[W] := WUser2[W] Or 4;
                   PaintButton(W);
                 End;
    WM_KEYUP : If (Wp = VK_SPACE) And ((WUser2[W] And 4) <> 0) Then
               Begin
                 WUser2[W] := WUser2[W] And Not 4;
                 ButtonClick(W);
               End;
    WM_SETFOCUS, WM_KILLFOCUS :
      Begin
        PaintButton(W);
        If T = $B Then ButtonProc := 0;
        If Msg = WM_KILLFOCUS Then
        Begin
          WUser2[W] := WUser2[W] And Not 4;
          If CaptureW = W Then CaptureW := 0;
        End;
      End;
    WM_ENABLE : PaintButton(W);
    WM_SETTEXT : Begin
                   ButtonProc := DefWnd(W, Msg, Wp, Lp);
                   PaintButton(W);
                 End;
    $400 : ButtonProc := WUser[W];                           { BM_GETCHECK }
    $401 : Begin                                             { BM_SETCHECK }
             WUser[W] := Wp;
             PaintButton(W);
           End;
    $402 : ButtonProc := WUser[W] Or (WUser2[W] And 4) Or (Ord(FocusW = W) * 8);   { BM_GETSTATE }
    $403 : Begin                                             { BM_SETSTATE }
             If Wp <> 0 Then WUser2[W] := WUser2[W] Or 4 Else WUser2[W] := WUser2[W] And Not 4;
             PaintButton(W);
           End;
    $404 : Begin                                             { BM_SETSTYLE }
             WStyle[W] := (WStyle[W] And Not $FF) Or (Wp And $FF);
             If Lp <> 0 Then PaintButton(W);
           End;
  Else
    ButtonProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ ---- STATIC ---- }

Function LoadIconFor(Inst, Name : LongInt) : LongInt; Forward;

Function StaticProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var T, X1, Y1, X2, Y2, Br, Y, Fg, Tw : LongInt; S, L : String; Ps : Array[0..7] Of LongInt;
Begin
  StaticProc := 0;
  T := WStyle[W] And $F;
  Case Msg Of
    WM_CREATE : If T = 3 Then
                Begin
                  WUser[W] := LoadIconFor(WInst[W], RdL(Lin(Lp) + 22));
                  If (WCX2[W] - WCX1[W] < 32) Or (WCY2[W] - WCY1[W] < 32) Then
                    MoveWin(W, WX1[W], WY1[W], WX1[W] + 32, WY1[W] + 32, False);
                End;
    WM_NCHITTEST : StaticProc := HTTRANSPARENT;
    WM_PAINT :
      Begin
        Dummy := DefWnd(W, Msg, Wp, Lp);
        If Not WVisible(W) Then Exit;
        MapCheck;
        X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY2[W];
        Case T Of
          4..9 :
            Begin
              ClipSet(W, X1, Y1, X2, Y2);
              Case T Of
                4 : CFill(X1, Y1, X2, Y2, SysC(COLOR_WINDOWFRAME));
                5 : CFill(X1, Y1, X2, Y2, SysC(COLOR_BACKGROUND));
                6 : CFill(X1, Y1, X2, Y2, SysC(COLOR_WINDOW));
                7 : CRect(X1, Y1, X2, Y2, SysC(COLOR_WINDOWFRAME));
                8 : CRect(X1, Y1, X2, Y2, SysC(COLOR_BACKGROUND));
                9 : CRect(X1, Y1, X2, Y2, SysC(COLOR_WINDOW));
              End;
            End;
          3 : Begin
                Br := CtlColor(W, CTLCOLOR_STATIC);
                FillClient(W, X1, Y1, X2, Y2, Br);
                ClipSet(W, X1, Y1, X2, Y2);
                DrawIconAt(X1, Y1, WUser[W]);
              End;
        Else
          Br := CtlColor(W, CTLCOLOR_STATIC);
          If T <> $B Then FillClient(W, X1, Y1, X2, Y2, Br);
          ClipSet(W, X1, Y1, X2, Y2);
          Fg := CtlFg;
          If (WStyle[W] And WS_DISABLED) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
          S := WText(W);
          Y := Y1;
          While (S <> '') And (Y < Y2) Do
          Begin
            If (T = $B) Or (T = $C) Then
            Begin
              L := S;
              S := '';
            End
            Else L := WrapLine(S, X2 - X1);
            Tw := TextW(L, (WStyle[W] And $80) = 0);
            Case T Of
              1 : Dummy := CText(X1 + (X2 - X1 - Tw) Div 2, Y, L, Fg, -1, (WStyle[W] And $80) = 0);
              2 : Dummy := CText(X2 - Tw, Y, L, Fg, -1, (WStyle[W] And $80) = 0);
            Else
              Dummy := CText(X1, Y, L, Fg, -1, (WStyle[W] And $80) = 0);
            End;
            Y := Y + 16;
          End;
        End;
      End;
    WM_ERASEBKGND : StaticProc := 1;
    WM_SETTEXT : Begin
                   StaticProc := DefWnd(W, Msg, Wp, Lp);
                   InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
                 End;
    WM_GETDLGCODE : StaticProc := DLGC_STATIC;
    $400, $401 : Begin                                       { STM_SETICON / STM_GETICON }
                   If Msg = $400 Then
                   Begin
                     StaticProc := WUser[W];
                     WUser[W] := Wp;
                     InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
                   End
                   Else StaticProc := WUser[W];
                 End;
  Else
    StaticProc := DefWnd(W, Msg, Wp, Lp);
  End;
  Ps[0] := 0;
End;

{ ---- EDIT : zone de saisie (une ou plusieurs lignes) ----
  Texte : celui de la fenetre (WTxt) ; WUser = ancre de la selection,
  WUser2 = position du curseur, WUser3 = premiere ligne visible ;
  CD +0 = premiere colonne visible, +4 = limite, +8 = modifie,
  +12 = caractere de mot de passe. }

Const
  ES_CENTER = 1; ES_RIGHT = 2; ES_MULTILINE = 4; ES_UPPERCASE = 8; ES_LOWERCASE = $10;
  ES_PASSWORD = $20; ES_AUTOVSCROLL = $40; ES_AUTOHSCROLL = $80; ES_READONLY = $800;
  ES_WANTRETURN = $1000;
  EN_SETFOCUS = $100; EN_KILLFOCUS = $200; EN_CHANGE = $300; EN_UPDATE = $400; EN_MAXTEXT = $501;

Function EdCh(W, P : LongInt) : LongInt;
Begin
  If (P < 0) Or (P >= WTxtLen[W]) Then EdCh := 0 Else EdCh := PB(WTxt[W] + P)^;
End;

Function EdMulti(W : LongInt) : Boolean;
Begin
  EdMulti := (WStyle[W] And ES_MULTILINE) <> 0;
End;

{ debut de la ligne qui contient P }
Function EdLineStart(W, P : LongInt) : LongInt;
Begin
  If Not EdMulti(W) Then
  Begin
    EdLineStart := 0;
    Exit;
  End;
  While (P > 0) And (EdCh(W, P - 1) <> 10) Do Dec(P);
  EdLineStart := P;
End;

{ fin de la ligne (avant CR LF) }
Function EdLineEnd(W, P : LongInt) : LongInt;
Begin
  If Not EdMulti(W) Then
  Begin
    EdLineEnd := WTxtLen[W];
    Exit;
  End;
  While (P < WTxtLen[W]) And (EdCh(W, P) <> 10) And (EdCh(W, P) <> 13) Do Inc(P);
  EdLineEnd := P;
End;

Function EdLineOf(W, P : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  If EdMulti(W) Then
    For I := 0 To P - 1 Do
      If EdCh(W, I) = 10 Then Inc(N);
  EdLineOf := N;
End;

Function EdLineIndex(W, L : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  EdLineIndex := -1;
  If L = 0 Then
  Begin
    EdLineIndex := 0;
    Exit;
  End;
  N := 0;
  For I := 0 To WTxtLen[W] - 1 Do
    If EdCh(W, I) = 10 Then
    Begin
      Inc(N);
      If N = L Then
      Begin
        EdLineIndex := I + 1;
        Exit;
      End;
    End;
End;

Function EdLineCount(W : LongInt) : LongInt;
Begin
  EdLineCount := EdLineOf(W, WTxtLen[W]) + 1;
End;

Function EdVisLines(W : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := (WCY2[W] - WCY1[W] - 2) Div 16;
  If N < 1 Then N := 1;
  EdVisLines := N;
End;

Function EdVisCols(W : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := (WCX2[W] - WCX1[W] - 4) Div 8;
  If N < 1 Then N := 1;
  EdVisCols := N;
End;

Procedure EdCaret(W : LongInt);
Var P, L, C : LongInt;
Begin
  If (FocusW <> W) Or (CaretW <> W) Then Exit;
  HideCaretNow;
  P := WUser2[W];
  L := EdLineOf(W, P) - WUser3[W];
  C := P - EdLineStart(W, P) - CD(W, 0);
  CaretX := 2 + C * 8;
  CaretY := 1 + L * 16;
  If Not EdMulti(W) Then CaretY := (WCY2[W] - WCY1[W] - 16) Div 2;
  If CaretShow > 0 Then CaretXor;
  CaretT := KTicks;
End;

{ faire voir le curseur (defilement) }
Procedure EdScrollTo(W : LongInt);
Var P, L, C, Vl, Vc : LongInt;
Begin
  P := WUser2[W];
  Vc := EdVisCols(W);
  C := P - EdLineStart(W, P);
  If C < CD(W, 0) Then SetCD(W, 0, Max(0, C - Vc Div 4));
  If C >= CD(W, 0) + Vc Then SetCD(W, 0, C - Vc + 1 + Vc Div 4);
  If EdMulti(W) Then
  Begin
    L := EdLineOf(W, P);
    Vl := EdVisLines(W);
    If L < WUser3[W] Then WUser3[W] := L;
    If L >= WUser3[W] + Vl Then WUser3[W] := L - Vl + 1;
  End;
End;

Procedure EdPaint(W : LongInt);
Var X1, Y1, X2, Y2, Br, Fg, Bg, L, P, E, C, X, Y, S1, S2, Ch, Hf, Hb, Pw : LongInt; Ro : Boolean;
Begin
  If Not WVisible(W) Then Exit;
  MapCheck;
  If (CaretW = W) And (CaretOn <> 0) Then CaretXor;
  X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY2[W];
  Br := CtlColor(W, CTLCOLOR_EDIT);
  FillClient(W, X1, Y1, X2, Y2, Br);
  ClipSet(W, X1, Y1, X2, Y2);
  Fg := CtlFg; Bg := -1;
  If (WStyle[W] And WS_DISABLED) <> 0 Then Fg := SysC(COLOR_GRAYTEXT);
  S1 := Min(WUser[W], WUser2[W]); S2 := Max(WUser[W], WUser2[W]);
  If (FocusW <> W) And ((WStyle[W] And $100) = 0) Then S2 := S1;
  Hf := SysC(COLOR_HIGHLIGHTTEXT); Hb := SysC(COLOR_HIGHLIGHT);
  Pw := CD(W, 12);
  If ((WStyle[W] And ES_PASSWORD) <> 0) And (Pw = 0) Then Pw := Ord('*');
  If EdMulti(W) Then
  Begin
    P := EdLineIndex(W, WUser3[W]);
    Y := Y1 + 1;
  End
  Else
  Begin
    P := 0;
    Y := (Y1 + Y2 - 16) Div 2;
  End;
  While (P >= 0) And (Y < Y2) Do
  Begin
    E := EdLineEnd(W, P);
    X := X1 + 2;
    C := P + CD(W, 0);
    While (C < E) And (X < X2) Do
    Begin
      Ch := EdCh(W, C);
      If Pw <> 0 Then Ch := Pw;
      If (C >= S1) And (C < S2) Then CChar(X, Y, Ch, Hf, Hb)
      Else CChar(X, Y, Ch, Fg, -1);
      X := X + 8;
      Inc(C);
    End;
    If Not EdMulti(W) Then Break;
    If E >= WTxtLen[W] Then Break;
    P := E;
    If EdCh(W, P) = 13 Then Inc(P);
    If EdCh(W, P) = 10 Then Inc(P);
    Y := Y + 16;
  End;
  If (CaretW = W) And (CaretShow > 0) Then
  Begin
    CaretOn := 0;
    EdCaret(W);
  End;
  Ro := False;
End;

Procedure EdSbUpdate(W : LongInt);
Begin
  If (WStyle[W] And WS_VSCROLL) <> 0 Then
  Begin
    WSbMin[W, 1] := 0;
    WSbMax[W, 1] := Max(0, EdLineCount(W) - 1);
    WSbPos[W, 1] := WUser3[W];
    DrawScrollBar(W, 1);
  End;
End;

Procedure EdRefresh(W : LongInt);
Begin
  EdScrollTo(W);
  EdPaint(W);
  EdSbUpdate(W);
End;

{ remplacer la selection par N octets en A (hote) }
Procedure EdReplace(W, A, N : LongInt; Notify : Boolean);
Var S1, S2, L, NewLen, Lim, B : LongInt; Tmp : Pointer;
Begin
  S1 := Min(WUser[W], WUser2[W]); S2 := Max(WUser[W], WUser2[W]);
  If S1 < 0 Then S1 := 0;
  If S2 > WTxtLen[W] Then S2 := WTxtLen[W];
  L := WTxtLen[W];
  Lim := CD(W, 4);
  If Lim = 0 Then Lim := 30000;
  If L - (S2 - S1) + N > Lim Then
  Begin
    N := Lim - (L - (S2 - S1));
    If N < 0 Then N := 0;
    Dummy := ParentNotify(W, EN_MAXTEXT);
  End;
  NewLen := L - (S2 - S1) + N;
  GetMem(Tmp, NewLen + 2);
  B := LongInt(Tmp);
  If S1 > 0 Then MemCopy(WTxt[W], B, S1);
  If N > 0 Then MemCopy(A, B + S1, N);
  If L - S2 > 0 Then MemCopy(WTxt[W] + S2, B + S1 + N, L - S2);
  SetWText(W, B, NewLen);
  FreeMem(Tmp, NewLen + 2);
  WUser[W] := S1 + N;
  WUser2[W] := S1 + N;
  SetCD(W, 8, 1);
  If Notify Then
  Begin
    Dummy := ParentNotify(W, EN_UPDATE);
    EdRefresh(W);
    Dummy := ParentNotify(W, EN_CHANGE);
  End;
End;

Procedure EdInsertStr(W : LongInt; S : String);
Var B : Array[0..255] Of Byte; I : LongInt;
Begin
  For I := 1 To Length(S) Do B[I - 1] := Ord(S[I]);
  EdReplace(W, LongInt(@B), Length(S), True);
End;

Function EdSelText(W : LongInt) : String;
Var S : String; I, S1, S2 : LongInt;
Begin
  S := '';
  S1 := Min(WUser[W], WUser2[W]); S2 := Max(WUser[W], WUser2[W]);
  For I := S1 To Min(S2, S1 + 254) - 1 Do S := S + Chr(EdCh(W, I));
  EdSelText := S;
End;

{ position du texte sous un point (coordonnees clientes) }
Function EdPosAt(W, X, Y : LongInt) : LongInt;
Var L, P, E, C : LongInt;
Begin
  If EdMulti(W) Then
  Begin
    L := WUser3[W] + (Y - 1) Div 16;
    If Y < 1 Then L := WUser3[W] - 1;
    If L < 0 Then L := 0;
    If L >= EdLineCount(W) Then L := EdLineCount(W) - 1;
    P := EdLineIndex(W, L);
  End
  Else P := 0;
  E := EdLineEnd(W, P);
  C := (X - 2 + 4) Div 8 + CD(W, 0);
  If C < 0 Then C := 0;
  If P + C > E Then EdPosAt := E Else EdPosAt := P + C;
End;

Procedure EdMoveTo(W, P : LongInt; Ext : Boolean);
Begin
  If P < 0 Then P := 0;
  If P > WTxtLen[W] Then P := WTxtLen[W];
  WUser2[W] := P;
  If Not Ext Then WUser[W] := P;
  EdRefresh(W);
End;

Function EditProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var P, L, C, A, N, I, K, Lc : LongInt; Ext, Ctl : Boolean; S : String; B : Array[0..255] Of Byte;
Begin
  EditProc := 0;
  Case Msg Of
    WM_CREATE : Begin
                  WUser[W] := 0; WUser2[W] := 0; WUser3[W] := 0;
                  SetCD(W, 0, 0);
                  If Not EdMulti(W) Then
                  Begin
                    WUser[W] := 0;
                    WUser2[W] := 0;
                  End;
                End;
    WM_PAINT : Begin
                 EditProc := DefWnd(W, Msg, Wp, Lp);
                 EdPaint(W);
               End;
    WM_ERASEBKGND : EditProc := 1;
    WM_GETDLGCODE : Begin
                      EditProc := DLGC_WANTCHARS Or DLGC_HASSETSEL Or DLGC_WANTARROWS;
                      If EdMulti(W) Then EditProc := DLGC_WANTCHARS Or DLGC_HASSETSEL Or DLGC_WANTARROWS Or DLGC_WANTALLKEYS;
                    End;
    WM_SETFOCUS :
      Begin
        If (CaretW <> 0) And (CaretOn <> 0) Then CaretXor;
        CaretW := W; CaretCW := 2; CaretCH := 16; CaretShow := 1; CaretOn := 0;
        If Not EdMulti(W) Then
        Begin
          WUser[W] := 0;
          WUser2[W] := WTxtLen[W];
        End;
        EdRefresh(W);
        Dummy := ParentNotify(W, EN_SETFOCUS);
      End;
    WM_KILLFOCUS :
      Begin
        If CaretW = W Then
        Begin
          HideCaretNow;
          CaretW := 0;
          CaretShow := 0;
        End;
        If Not EdMulti(W) Then WUser[W] := WUser2[W];
        EdPaint(W);
        Dummy := ParentNotify(W, EN_KILLFOCUS);
      End;
    WM_SETTEXT :
      Begin
        EditProc := DefWnd(W, Msg, Wp, Lp);
        WUser[W] := 0; WUser2[W] := 0; WUser3[W] := 0;
        SetCD(W, 0, 0);
        SetCD(W, 8, 0);
        EdRefresh(W);
        Dummy := ParentNotify(W, EN_CHANGE);
      End;
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK :
      Begin
        If FocusW <> W Then SetFocusW(W);
        P := EdPosAt(W, S16(Lp), S16(Lp Shr 16));
        If Msg = WM_LBUTTONDBLCLK Then
        Begin
          A := P;
          While (A > 0) And (EdCh(W, A - 1) > 32) Do Dec(A);
          While (P < WTxtLen[W]) And (EdCh(W, P) > 32) Do Inc(P);
          WUser[W] := A;
          WUser2[W] := P;
          EdRefresh(W);
        End
        Else
        Begin
          CaptureW := W;
          EdMoveTo(W, P, KeyDown[VK_SHIFT]);
        End;
      End;
    WM_MOUSEMOVE :
      If (CaptureW = W) And ((Wp And 1) <> 0) Then
      Begin
        P := EdPosAt(W, S16(Lp), S16(Lp Shr 16));
        If P <> WUser2[W] Then EdMoveTo(W, P, True);
      End;
    WM_LBUTTONUP : If CaptureW = W Then CaptureW := 0;
    WM_KEYDOWN :
      Begin
        Ext := KeyDown[VK_SHIFT];
        Ctl := KeyDown[VK_CONTROL];
        P := WUser2[W];
        Case Wp Of
          VK_LEFT : If Ctl Then
                    Begin
                      While (P > 0) And (EdCh(W, P - 1) <= 32) Do Dec(P);
                      While (P > 0) And (EdCh(W, P - 1) > 32) Do Dec(P);
                      EdMoveTo(W, P, Ext);
                    End
                    Else
                    Begin
                      If (P > 0) And (EdCh(W, P - 1) = 10) And (EdCh(W, P - 2) = 13) Then Dec(P);
                      EdMoveTo(W, P - 1, Ext);
                    End;
          VK_RIGHT : If Ctl Then
                     Begin
                       While (P < WTxtLen[W]) And (EdCh(W, P) > 32) Do Inc(P);
                       While (P < WTxtLen[W]) And (EdCh(W, P) <= 32) Do Inc(P);
                       EdMoveTo(W, P, Ext);
                     End
                     Else
                     Begin
                       If (EdCh(W, P) = 13) And (EdCh(W, P + 1) = 10) Then Inc(P);
                       EdMoveTo(W, P + 1, Ext);
                     End;
          VK_HOME : If Ctl Then EdMoveTo(W, 0, Ext) Else EdMoveTo(W, EdLineStart(W, P), Ext);
          VK_END : If Ctl Then EdMoveTo(W, WTxtLen[W], Ext) Else EdMoveTo(W, EdLineEnd(W, P), Ext);
          VK_UP, VK_DOWN, VK_PRIOR, VK_NEXT :
            If EdMulti(W) Then
            Begin
              L := EdLineOf(W, P);
              C := P - EdLineStart(W, P);
              Case Wp Of
                VK_UP : Dec(L);
                VK_DOWN : Inc(L);
                VK_PRIOR : L := L - EdVisLines(W);
                VK_NEXT : L := L + EdVisLines(W);
              End;
              Lc := EdLineCount(W);
              If L < 0 Then L := 0;
              If L >= Lc Then L := Lc - 1;
              A := EdLineIndex(W, L);
              If A + C > EdLineEnd(W, A) Then EdMoveTo(W, EdLineEnd(W, A), Ext) Else EdMoveTo(W, A + C, Ext);
            End;
          VK_DELETE :
            If (WStyle[W] And ES_READONLY) = 0 Then
            Begin
              If Ext Then
              Begin
                Clip := EdSelText(W);
                EdReplace(W, 0, 0, True);
              End
              Else
              Begin
                If WUser[W] = WUser2[W] Then
                Begin
                  If (EdCh(W, P) = 13) And (EdCh(W, P + 1) = 10) Then WUser2[W] := P + 2
                  Else WUser2[W] := Min(P + 1, WTxtLen[W]);
                End;
                EdReplace(W, 0, 0, True);
              End;
            End;
          VK_INSERT :
            If Ext And ((WStyle[W] And ES_READONLY) = 0) Then EdInsertStr(W, Clip)
            Else If Ctl Then Clip := EdSelText(W);
        End;
      End;
    WM_CHAR :
      Begin
        If (WStyle[W] And ES_READONLY) <> 0 Then
        Begin
          If Wp = 3 Then Clip := EdSelText(W);
          Exit;
        End;
        Case Wp Of
          8 : Begin
                P := WUser2[W];
                If WUser[W] = WUser2[W] Then
                Begin
                  If (P >= 2) And (EdCh(W, P - 1) = 10) And (EdCh(W, P - 2) = 13) Then WUser[W] := P - 2
                  Else WUser[W] := Max(P - 1, 0);
                End;
                EdReplace(W, 0, 0, True);
              End;
          3 : Clip := EdSelText(W);
          24 : Begin
                 Clip := EdSelText(W);
                 EdReplace(W, 0, 0, True);
               End;
          22 : EdInsertStr(W, Clip);
          1 : Begin
                WUser[W] := 0;
                WUser2[W] := WTxtLen[W];
                EdRefresh(W);
              End;
          13 : If EdMulti(W) Then EdInsertStr(W, #13#10);
          9 : If EdMulti(W) Then EdInsertStr(W, #9);
        Else
          If Wp >= 32 Then
          Begin
            C := Wp;
            If (WStyle[W] And ES_UPPERCASE) <> 0 Then C := UpCh(C);
            If ((WStyle[W] And ES_LOWERCASE) <> 0) And (C >= 65) And (C <= 90) Then C := C + 32;
            EdInsertStr(W, Chr(C));
          End;
        End;
      End;
    WM_VSCROLL :
      Begin
        L := WUser3[W];
        Case Wp Of
          0 : Dec(L);
          1 : Inc(L);
          2 : L := L - EdVisLines(W);
          3 : L := L + EdVisLines(W);
          4, 5 : L := S16(Lp);
        End;
        If L > EdLineCount(W) - 1 Then L := EdLineCount(W) - 1;
        If L < 0 Then L := 0;
        If L <> WUser3[W] Then
        Begin
          WUser3[W] := L;
          EdPaint(W);
          EdSbUpdate(W);
        End;
      End;
    WM_CUT : Begin
               Clip := EdSelText(W);
               EdReplace(W, 0, 0, True);
             End;
    WM_COPY : Clip := EdSelText(W);
    WM_PASTE : EdInsertStr(W, Clip);
    WM_CLEAR : EdReplace(W, 0, 0, True);
    $400 : EditProc := MkLong(Min(WUser[W], WUser2[W]), Max(WUser[W], WUser2[W]));     { EM_GETSEL }
    $401 : Begin                                                                      { EM_SETSEL }
             A := Lp And $FFFF; C := (Lp Shr 16) And $FFFF;
             If A = $FFFF Then A := WUser2[W];
             If C = $FFFF Then C := WTxtLen[W];
             If (C = 0) And (A = 0) And ((Lp Shr 16) = $7FFF) Then C := WTxtLen[W];
             If A > WTxtLen[W] Then A := WTxtLen[W];
             If C > WTxtLen[W] Then C := WTxtLen[W];
             WUser[W] := A; WUser2[W] := C;
             EdRefresh(W);
           End;
    $402 : Begin                                                                      { EM_GETRECT }
             A := Lin(Lp);
             If A <> 0 Then
             Begin
               WrW(A, 2); WrW(A + 2, 1); WrW(A + 4, WCX2[W] - WCX1[W] - 2); WrW(A + 6, WCY2[W] - WCY1[W] - 1);
             End;
           End;
    $406 : Begin                                                                      { EM_LINESCROLL }
             WUser3[W] := Max(0, Min(EdLineCount(W) - 1, WUser3[W] + S16(Lp)));
             EdPaint(W);
             EdSbUpdate(W);
             EditProc := 1;
           End;
    $408 : EditProc := CD(W, 8);                                                      { EM_GETMODIFY }
    $409 : SetCD(W, 8, Wp);                                                           { EM_SETMODIFY }
    $40A : EditProc := EdLineCount(W);                                                { EM_GETLINECOUNT }
    $40B : Begin                                                                      { EM_LINEINDEX }
             If S16(Wp) = -1 Then EditProc := EdLineStart(W, WUser2[W])
             Else EditProc := EdLineIndex(W, Wp);
           End;
    $411 : Begin                                                                      { EM_LINELENGTH }
             If S16(Wp) = -1 Then P := WUser2[W] Else P := Wp;
             P := EdLineStart(W, P);
             EditProc := EdLineEnd(W, P) - P;
           End;
    $412 : Begin                                                                      { EM_REPLACESEL }
             A := Lin(Lp);
             If A <> 0 Then EdReplace(W, A, StrLenZ(A), True);
           End;
    $414 : Begin                                                                      { EM_GETLINE }
             A := Lin(Lp);
             P := EdLineIndex(W, Wp);
             If (A = 0) Or (P < 0) Then Exit;
             N := RdW(A);
             C := EdLineEnd(W, P) - P;
             If C > N Then C := N;
             If C > 0 Then MemCopy(WTxt[W] + P, A, C);
             EditProc := C;
           End;
    $415 : SetCD(W, 4, Wp);                                                           { EM_LIMITTEXT }
    $416 : EditProc := 0;                                                             { EM_CANUNDO }
    $417 : EditProc := 0;
    $418 : EditProc := 1;
    $419 : Begin                                                                      { EM_LINEFROMCHAR }
             If S16(Wp) = -1 Then P := WUser2[W] Else P := Wp;
             EditProc := EdLineOf(W, P);
           End;
    $41C : SetCD(W, 12, Wp);
    $41E : EditProc := WUser3[W];                                                     { EM_GETFIRSTVISIBLELINE }
    $41F : Begin                                                                      { EM_SETREADONLY }
             If Wp <> 0 Then WStyle[W] := WStyle[W] Or ES_READONLY Else WStyle[W] := WStyle[W] And Not ES_READONLY;
             EditProc := 1;
           End;
    $40C, $40D : EditProc := 0;                                                       { EM_SETHANDLE / EM_GETHANDLE }
  Else
    EditProc := DefWnd(W, Msg, Wp, Lp);
  End;
  B[0] := 0; I := 0; K := 0; S := '';
End;

{ ---- LISTBOX : liste ----
  CD +0 elements (hote : 12 octets chacun : chaine, donnee, choisi),
  +4 nombre, +8 capacite, +12 premier visible, +16 element courant,
  +20 hauteur d'un element, +24 ancre, +28 boite combinee proprietaire. }

Const
  LBS_NOTIFY = 1; LBS_SORT = 2; LBS_MULTIPLESEL = 8; LBS_OWNERDRAWFIXED = $10;
  LBS_HASSTRINGS = $40; LBS_EXTENDEDSEL = $800;
  LBN_SELCHANGE = 1; LBN_DBLCLK = 2; LBN_SETFOCUS = 4; LBN_KILLFOCUS = 5;
  LB_ERR = -1;

Function LbN(W : LongInt) : LongInt;
Begin
  LbN := CD(W, 4);
End;

Function LbItemA(W, I : LongInt) : LongInt;
Begin
  LbItemA := CD(W, 0) + I * 12;
End;

Function LbStr(W, I : LongInt) : String;
Var P : LongInt; S : String; K : LongInt;
Begin
  LbStr := '';
  If (I < 0) Or (I >= LbN(W)) Then Exit;
  P := RdL(LbItemA(W, I));
  If P = 0 Then Exit;
  S := '';
  For K := 1 To RdB(P) Do S := S + Chr(RdB(P + K));
  LbStr := S;
End;

Function LbHasStr(W : LongInt) : Boolean;
Begin
  LbHasStr := ((WStyle[W] And LBS_OWNERDRAWFIXED) = 0) Or ((WStyle[W] And LBS_HASSTRINGS) <> 0);
End;

Procedure PutStrMem(A : LongInt; S : String);
Var K : LongInt;
Begin
  WrB(A, Length(S));
  For K := 1 To Length(S) Do WrB(A + K, Ord(S[K]));
End;

Function LbInsert(W, I : LongInt; S : String; Data : LongInt) : LongInt;
Var N, Cap, A, J : LongInt; P, Q : Pointer;
Begin
  N := LbN(W);
  Cap := CD(W, 8);
  If N >= Cap Then
  Begin
    Cap := Cap * 2 + 16;
    GetMem(P, Cap * 12);
    FillChar(P^, Cap * 12, 0);
    If CD(W, 0) <> 0 Then
    Begin
      MemCopy(CD(W, 0), LongInt(P), N * 12);
      FreeMem(Pointer(CD(W, 0)), CD(W, 8) * 12);
    End;
    SetCD(W, 0, LongInt(P));
    SetCD(W, 8, Cap);
  End;
  If (I < 0) Or (I > N) Then
  Begin
    I := N;
    If (WStyle[W] And LBS_SORT) <> 0 Then
    Begin
      I := 0;
      While (I < N) And (UpStr(LbStr(W, I)) <= UpStr(S)) Do Inc(I);
    End;
  End;
  A := CD(W, 0);
  For J := N Downto I + 1 Do MemCopy(A + (J - 1) * 12, A + J * 12, 12);
  If LbHasStr(W) Then
  Begin
    GetMem(Q, Length(S) + 1);
    PutStrMem(LongInt(Q), S);
    WrL(A + I * 12, LongInt(Q));
    WrL(A + I * 12 + 4, Data);
  End
  Else
  Begin
    WrL(A + I * 12, 0);
    WrL(A + I * 12 + 4, Data);
  End;
  WrL(A + I * 12 + 8, 0);
  SetCD(W, 4, N + 1);
  If CD(W, 16) >= I Then If CD(W, 16) >= 0 Then If N > 0 Then SetCD(W, 16, CD(W, 16) + 1);
  LbInsert := I;
End;

Procedure LbDelete(W, I : LongInt);
Var N, A, J, P : LongInt;
Begin
  N := LbN(W);
  If (I < 0) Or (I >= N) Then Exit;
  A := CD(W, 0);
  P := RdL(A + I * 12);
  If P <> 0 Then FreeMem(Pointer(P), RdB(P) + 1);
  For J := I To N - 2 Do MemCopy(A + (J + 1) * 12, A + J * 12, 12);
  SetCD(W, 4, N - 1);
  If CD(W, 16) = I Then SetCD(W, 16, -1)
  Else If CD(W, 16) > I Then SetCD(W, 16, CD(W, 16) - 1);
End;

Procedure LbClear(W : LongInt);
Begin
  While LbN(W) > 0 Do LbDelete(W, LbN(W) - 1);
  SetCD(W, 12, 0);
  SetCD(W, 16, -1);
End;

Function LbVis(W : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := (WCY2[W] - WCY1[W]) Div CD(W, 20);
  If N < 1 Then N := 1;
  LbVis := N;
End;

Procedure LbSb(W : LongInt);
Begin
  If (WStyle[W] And WS_VSCROLL) <> 0 Then
  Begin
    WSbMin[W, 1] := 0;
    WSbMax[W, 1] := Max(0, LbN(W) - LbVis(W));
    WSbPos[W, 1] := CD(W, 12);
    DrawScrollBar(W, 1);
  End;
End;

Function LbMulti(W : LongInt) : Boolean;
Begin
  LbMulti := (WStyle[W] And (LBS_MULTIPLESEL Or LBS_EXTENDEDSEL)) <> 0;
End;

Function LbSel(W, I : LongInt) : Boolean;
Begin
  If LbMulti(W) Then LbSel := RdL(LbItemA(W, I) + 8) <> 0
  Else LbSel := I = CD(W, 16);
End;

Procedure LbPaint(W : LongInt);
Var X1, Y1, X2, Y2, Br, I, Y, H, Fg, Bg, D, A, M : LongInt;
Begin
  If Not WVisible(W) Then Exit;
  MapCheck;
  X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY2[W];
  Br := CtlColor(W, CTLCOLOR_LISTBOX);
  FillClient(W, X1, Y1, X2, Y2, Br);
  H := CD(W, 20);
  I := CD(W, 12);
  Y := Y1;
  While (I < LbN(W)) And (Y < Y2) Do
  Begin
    If (WStyle[W] And LBS_OWNERDRAWFIXED) <> 0 Then
    Begin
      D := NewDC(W, False);
      If D >= 0 Then
      Begin
        M := XMark;
        A := XAlloc(26);
        WrW(Lin(A), 2); WrW(Lin(A) + 2, WIdM[W]); WrW(Lin(A) + 4, I); WrW(Lin(A) + 6, 1);
        WrW(Lin(A) + 8, Ord(LbSel(W, I)) Or (Ord((FocusW = W) And (I = CD(W, 16))) * $10));
        WrW(Lin(A) + 10, HW(W)); WrW(Lin(A) + 12, DCBase + D);
        WrW(Lin(A) + 14, 0); WrW(Lin(A) + 16, Y - Y1); WrW(Lin(A) + 18, X2 - X1); WrW(Lin(A) + 20, Y - Y1 + H);
        WrL(Lin(A) + 22, RdL(LbItemA(W, I) + 4));
        If CD(W, 28) <> 0 Then Dummy := SendMsg(WParent[CD(W, 28)], WM_DRAWITEM, WIdM[CD(W, 28)], A)
        Else Dummy := SendMsg(WParent[W], WM_DRAWITEM, WIdM[W], A);
        XRelease(M);
        FreeDC(D);
      End;
    End
    Else
    Begin
      ClipSet(W, X1, Y1, X2, Y2);
      Fg := CtlFg; Bg := -1;
      If LbSel(W, I) Then
      Begin
        Fg := SysC(COLOR_HIGHLIGHTTEXT);
        Bg := SysC(COLOR_HIGHLIGHT);
        CFill(X1, Y, X2, Y + H, Bg);
      End;
      Dummy := CText(X1 + 2, Y + (H - 16) Div 2, LbStr(W, I), Fg, -1, False);
      If (FocusW = W) And (I = CD(W, 16)) Then CFocus(X1, Y, X2, Y + H);
    End;
    Inc(I);
    Y := Y + H;
  End;
End;

Procedure LbNotify(W, Code : LongInt);
Begin
  If CD(W, 28) <> 0 Then
  Begin
    Dummy := SendMsg(CD(W, 28), WM_USER + $100, Code, 0);
    Exit;
  End;
  If (WStyle[W] And LBS_NOTIFY) <> 0 Then Dummy := ParentNotify(W, Code);
End;

Procedure LbEnsure(W : LongInt);
Var C : LongInt;
Begin
  C := CD(W, 16);
  If C < 0 Then Exit;
  If C < CD(W, 12) Then SetCD(W, 12, C);
  If C >= CD(W, 12) + LbVis(W) Then SetCD(W, 12, C - LbVis(W) + 1);
End;

Procedure LbSetCur(W, I : LongInt; Notify : Boolean);
Begin
  If I >= LbN(W) Then I := LbN(W) - 1;
  If I < -1 Then I := -1;
  If (I = CD(W, 16)) And Not LbMulti(W) Then Exit;
  SetCD(W, 16, I);
  If LbMulti(W) And (I >= 0) And Not KeyDown[VK_SHIFT] And ((WStyle[W] And LBS_EXTENDEDSEL) <> 0) Then
  Begin
  End;
  LbEnsure(W);
  LbPaint(W);
  LbSb(W);
  If Notify Then LbNotify(W, LBN_SELCHANGE);
End;

{ LB_DIR : fichiers d'un gabarit ; DDL_DIRECTORY $10 -> [nom], DDL_DRIVES $4000 -> [-c-] }
Function LbDir(W, Attr : LongInt; Spec : String) : LongInt;
Var H, N, Rc, Last, D, I, A : LongInt; Buf : Array[0..299] Of Byte; Nm : String; DrvMap : LongInt;
Begin
  Last := LB_ERR;
  If Spec = '' Then Spec := '*.*';
  Spec := FullPath(Spec);
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Spec), LongInt(@H), (Attr And $37) Or $10, LongInt(@Buf), 300, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    A := Buf[24];
    Nm := '';
    For I := 0 To Buf[28] - 1 Do Nm := Nm + Chr(Buf[29 + I]);
    If (A And $10) <> 0 Then
    Begin
      If ((Attr And $10) <> 0) And (Nm <> '.') Then Last := LbInsert(W, -1, '[' + Nm + ']', 0);
    End
    Else If (Attr And $8000) = 0 Then Last := LbInsert(W, -1, UpStr(Nm), 0)
    Else If (A And Attr And 7) <> 0 Then Last := LbInsert(W, -1, UpStr(Nm), 0);
    N := 1;
    Rc := DosFindNext(H, LongInt(@Buf), 300, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  If (Attr And $4000) <> 0 Then
  Begin
    D := 0; DrvMap := 0;
    Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@DrvMap));
    For I := 0 To 25 Do
      If (DrvMap And (1 Shl I)) <> 0 Then Last := LbInsert(W, -1, '[-' + Chr(97 + I) + '-]', 0);
  End;
  LbDir := Last;
End;

Function ListProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var I, N, A, Y, K, M, J : LongInt; S : String;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE : Begin
                  SetCD(W, 0, 0); SetCD(W, 4, 0); SetCD(W, 8, 0); SetCD(W, 12, 0); SetCD(W, 16, -1);
                  SetCD(W, 20, 16);
                  If (WStyle[W] And LBS_OWNERDRAWFIXED) <> 0 Then
                  Begin
                    M := XMark;
                    A := XAlloc(14);
                    WrW(Lin(A), 2); WrW(Lin(A) + 2, WIdM[W]); WrW(Lin(A) + 4, 0); WrW(Lin(A) + 6, 0); WrW(Lin(A) + 8, 16);
                    If IsChild_(W) Then Dummy := SendMsg(WParent[W], WM_MEASUREITEM, WIdM[W], A);
                    If RdW(Lin(A) + 8) > 0 Then SetCD(W, 20, RdW(Lin(A) + 8));
                    XRelease(M);
                  End;
                End;
    WM_DESTROY : LbClear(W);
    WM_PAINT : Begin
                 ListProc := DefWnd(W, Msg, Wp, Lp);
                 LbPaint(W);
                 LbSb(W);
               End;
    WM_ERASEBKGND : ListProc := 1;
    WM_SIZE : LbSb(W);
    WM_GETDLGCODE : ListProc := DLGC_WANTARROWS Or DLGC_WANTCHARS;
    WM_SETFOCUS, WM_KILLFOCUS :
      Begin
        LbPaint(W);
        If Msg = WM_SETFOCUS Then LbNotify(W, LBN_SETFOCUS) Else LbNotify(W, LBN_KILLFOCUS);
      End;
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK, WM_MOUSEMOVE, WM_LBUTTONUP :
      Begin
        If (Msg = WM_MOUSEMOVE) And ((Wp And 1) = 0) Then Exit;
        If (Msg = WM_LBUTTONDOWN) And (FocusW <> W) And (CD(W, 28) = 0) Then SetFocusW(W);
        Y := S16(Lp Shr 16);
        If Msg = WM_LBUTTONDOWN Then CaptureW := W;
        If Msg = WM_LBUTTONUP Then
        Begin
          If CaptureW = W Then CaptureW := 0;
          If CD(W, 28) <> 0 Then LbNotify(W, LBN_DBLCLK + 100);
          Exit;
        End;
        If Y < 0 Then I := CD(W, 12) - 1
        Else I := CD(W, 12) + Y Div CD(W, 20);
        If (Y >= WCY2[W] - WCY1[W]) Then I := CD(W, 12) + LbVis(W);
        If I >= LbN(W) Then I := LbN(W) - 1;
        If I < 0 Then I := 0;
        If LbN(W) = 0 Then Exit;
        If LbMulti(W) And (Msg = WM_LBUTTONDOWN) Then
        Begin
          A := LbItemA(W, I);
          If ((WStyle[W] And LBS_EXTENDEDSEL) <> 0) And Not KeyDown[VK_CONTROL] Then
            For J := 0 To LbN(W) - 1 Do WrL(LbItemA(W, J) + 8, 0);
          WrL(A + 8, 1 - Ord(RdL(A + 8) <> 0));
          SetCD(W, 16, I);
          LbPaint(W);
          LbNotify(W, LBN_SELCHANGE);
        End
        Else If Not LbMulti(W) Then LbSetCur(W, I, True);
        If Msg = WM_LBUTTONDBLCLK Then LbNotify(W, LBN_DBLCLK);
      End;
    WM_KEYDOWN :
      Begin
        I := CD(W, 16);
        N := LbN(W);
        Case Wp Of
          VK_UP : Dec(I);
          VK_DOWN : Inc(I);
          VK_PRIOR : I := I - LbVis(W);
          VK_NEXT : I := I + LbVis(W);
          VK_HOME : I := 0;
          VK_END : I := N - 1;
          VK_SPACE : If LbMulti(W) And (I >= 0) Then
                     Begin
                       A := LbItemA(W, I);
                       WrL(A + 8, 1 - Ord(RdL(A + 8) <> 0));
                       LbPaint(W);
                       LbNotify(W, LBN_SELCHANGE);
                       Exit;
                     End;
          VK_RETURN : Begin
                        If CD(W, 28) <> 0 Then LbNotify(W, LBN_DBLCLK + 100);
                        Exit;
                      End;
        Else
          Exit;
        End;
        If I < 0 Then I := 0;
        If I >= N Then I := N - 1;
        LbSetCur(W, I, True);
      End;
    WM_CHAR :
      If Wp > 32 Then
      Begin
        N := LbN(W);
        For K := 1 To N Do
        Begin
          I := (CD(W, 16) + K) Mod N;
          S := LbStr(W, I);
          If (S <> '') And (UpCh(Ord(S[1])) = UpCh(Wp)) Then
          Begin
            LbSetCur(W, I, True);
            Exit;
          End;
        End;
      End;
    WM_VSCROLL :
      Begin
        I := CD(W, 12);
        Case Wp Of
          0 : Dec(I);
          1 : Inc(I);
          2 : I := I - LbVis(W);
          3 : I := I + LbVis(W);
          4, 5 : I := S16(Lp);
        End;
        If I > LbN(W) - LbVis(W) Then I := LbN(W) - LbVis(W);
        If I < 0 Then I := 0;
        If I <> CD(W, 12) Then
        Begin
          SetCD(W, 12, I);
          LbPaint(W);
          LbSb(W);
        End;
      End;
    $401, $402 :                                                        { LB_ADDSTRING, LB_INSERTSTRING }
      Begin
        If LbHasStr(W) Then S := FarStr(Lp) Else S := '';
        If Msg = $401 Then I := -1 Else I := S16(Wp);
        If (Msg = $402) And (I = -1) Then I := LbN(W);
        If (Msg = $402) Then
        Begin
          A := WStyle[W];
          WStyle[W] := WStyle[W] And Not LBS_SORT;
          ListProc := LbInsert(W, I, S, Lp);
          WStyle[W] := A;
        End
        Else ListProc := LbInsert(W, I, S, Lp);
        InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], False);
      End;
    $403 : Begin                                                        { LB_DELETESTRING }
             LbDelete(W, Wp);
             ListProc := LbN(W);
             InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], False);
           End;
    $405 : Begin                                                        { LB_RESETCONTENT }
             LbClear(W);
             InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], False);
           End;
    $406 : Begin                                                        { LB_SETSEL }
             I := S16(Lp);
             If LbMulti(W) Then
             Begin
               If I = -1 Then
               Begin
                 For J := 0 To LbN(W) - 1 Do WrL(LbItemA(W, J) + 8, Wp);
               End
               Else If (I >= 0) And (I < LbN(W)) Then WrL(LbItemA(W, I) + 8, Wp);
               LbPaint(W);
             End
             Else ListProc := LB_ERR;
           End;
    $407 : Begin                                                        { LB_SETCURSEL }
             LbSetCur(W, S16(Wp), False);
             If S16(Wp) = -1 Then ListProc := LB_ERR Else ListProc := CD(W, 16);
           End;
    $408 : If (S16(Wp) >= 0) And (S16(Wp) < LbN(W)) Then ListProc := Ord(LbSel(W, Wp)) Else ListProc := LB_ERR;
    $409 : ListProc := CD(W, 16);                                       { LB_GETCURSEL }
    $40A : Begin                                                        { LB_GETTEXT }
             I := Wp;
             If (I < 0) Or (I >= LbN(W)) Then
             Begin
               ListProc := LB_ERR;
               Exit;
             End;
             A := Lin(Lp);
             If LbHasStr(W) Then
             Begin
               S := LbStr(W, I);
               PutZ(A, S, 256);
               ListProc := Length(S);
             End
             Else
             Begin
               WrL(A, RdL(LbItemA(W, I) + 4));
               ListProc := 4;
             End;
           End;
    $40B : If (Wp >= 0) And (Wp < LbN(W)) Then ListProc := Length(LbStr(W, Wp)) Else ListProc := LB_ERR;
    $40C : ListProc := LbN(W);                                          { LB_GETCOUNT }
    $40D, $410, $423 :                                                  { LB_SELECTSTRING, LB_FINDSTRING, LB_FINDSTRINGEXACT }
      Begin
        S := UpStr(FarStr(Lp));
        N := LbN(W);
        ListProc := LB_ERR;
        For K := 1 To N Do
        Begin
          I := (S16(Wp) + K) Mod N;
          If I < 0 Then I := I + N;
          If ((Msg = $423) And (UpStr(LbStr(W, I)) = S)) Or ((Msg <> $423) And (Copy(UpStr(LbStr(W, I)), 1, Length(S)) = S)) Then
          Begin
            ListProc := I;
            If Msg = $40D Then LbSetCur(W, I, False);
            Exit;
          End;
        End;
      End;
    $40E : Begin                                                        { LB_DIR }
             ListProc := LbDir(W, Wp, FarStr(Lp));
             InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], False);
           End;
    $40F : ListProc := CD(W, 12);                                       { LB_GETTOPINDEX }
    $411 : Begin                                                        { LB_GETSELCOUNT }
             N := 0;
             For I := 0 To LbN(W) - 1 Do If LbSel(W, I) Then Inc(N);
             ListProc := N;
           End;
    $412 : Begin                                                        { LB_GETSELITEMS }
             N := 0;
             A := Lin(Lp);
             For I := 0 To LbN(W) - 1 Do
               If LbSel(W, I) And (N < Wp) Then
               Begin
                 WrW(A + N * 2, I);
                 Inc(N);
               End;
             ListProc := N;
           End;
    $418 : Begin                                                        { LB_SETTOPINDEX }
             SetCD(W, 12, Max(0, Min(Wp, LbN(W) - 1)));
             LbPaint(W);
             LbSb(W);
           End;
    $419 : Begin                                                        { LB_GETITEMRECT }
             A := Lin(Lp);
             If A <> 0 Then
             Begin
               WrW(A, 0); WrW(A + 2, (Wp - CD(W, 12)) * CD(W, 20));
               WrW(A + 4, WCX2[W] - WCX1[W]); WrW(A + 6, (Wp - CD(W, 12) + 1) * CD(W, 20));
             End;
           End;
    $41A : If (Wp >= 0) And (Wp < LbN(W)) Then ListProc := RdL(LbItemA(W, Wp) + 4) Else ListProc := LB_ERR;
    $41B : If (Wp >= 0) And (Wp < LbN(W)) Then WrL(LbItemA(W, Wp) + 4, Lp) Else ListProc := LB_ERR;
    $41F : SetCD(W, 16, Wp);
    $420 : ListProc := CD(W, 16);
    $421 : SetCD(W, 20, Max(1, Lp And $FFFF));
    $422 : ListProc := CD(W, 20);
    $413, $414, $415, $416 : ListProc := 0;
  Else
    ListProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ ---- COMBOBOX : boite combinee ----
  CD +0 liste (fenetre LISTBOX deroulante), +4 zone de saisie (ou 0),
  +32 hauteur deroulee, +36 deroulee (1/0). }

Const
  CBS_SIMPLE = 1; CBS_DROPDOWN = 2; CBS_DROPDOWNLIST = 3; CBS_SORT = $100;
  CBN_SELCHANGE = 1; CBN_DBLCLK = 2; CBN_SETFOCUS = 3; CBN_KILLFOCUS = 4; CBN_EDITCHANGE = 5;
  CBN_EDITUPDATE = 6; CBN_DROPDOWN = 7; CBN_CLOSEUP = 8; CBN_SELENDOK = 9; CBN_SELENDCANCEL = 10;
  ComboH = 22;

Procedure CbPaint(W : LongInt);
Var X1, Y1, X2, Y2, Br, Lb, I, Fg, Bx : LongInt; S : String;
Begin
  If Not WVisible(W) Then Exit;
  MapCheck;
  X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY1[W] + ComboH;
  Bx := X2 - 17;
  ClipSet(W, X1, Y1, X2, Y2);
  Lb := CD(W, 0);
  If (WStyle[W] And 3) = CBS_DROPDOWNLIST Then
  Begin
    Br := CtlColor(W, CTLCOLOR_EDIT);
    FillClient(W, X1, Y1, Bx, Y2, Br);
    ClipSet(W, X1, Y1, X2, Y2);
    CRect(X1, Y1, Bx + 1, Y2, C_BLACK);
    I := -1;
    If Lb <> 0 Then I := CD(Lb, 16);
    S := '';
    If I >= 0 Then S := LbStr(Lb, I);
    Fg := CtlFg;
    If FocusW = W Then
    Begin
      CFill(X1 + 2, Y1 + 2, Bx - 2, Y2 - 2, SysC(COLOR_HIGHLIGHT));
      Fg := SysC(COLOR_HIGHLIGHTTEXT);
    End;
    ClipSet(W, X1 + 2, Y1 + 2, Bx - 2, Y2 - 2);
    Dummy := CText(X1 + 4, Y1 + 3, S, Fg, -1, False);
    ClipSet(W, X1, Y1, X2, Y2);
  End;
  { bouton de deroulement : fleche et trait }
  CRect(Bx, Y1, X2, Y2, C_BLACK);
  Box3D(Bx + 1, Y1 + 1, X2 - 1, Y2 - 1, CD(W, 36) <> 0);
  Tri(Bx + 1, Y1 - 2, X2 - 1, Y2 - 3, False, C_BLACK);
  CHLine(Bx + 5, X2 - 6, Y2 - 6, C_BLACK);
End;

Procedure CbSyncEdit(W : LongInt);
Var Lb, E, I : LongInt; S : String;
Begin
  Lb := CD(W, 0); E := CD(W, 4);
  If (Lb = 0) Then Exit;
  I := CD(Lb, 16);
  If (E <> 0) And (I >= 0) Then
  Begin
    S := LbStr(Lb, I);
    SetWStr(E, S);
    WUser[E] := 0; WUser2[E] := Length(S);
    EdRefresh(E);
  End;
  CbPaint(W);
End;

Procedure CbNotify(W, Code : LongInt);
Begin
  Dummy := ParentNotify(W, Code);
End;

{ liste deroulee : boucle modale (souris et clavier) }
Procedure CbDrop(W : LongInt);
Var Lb, H, N, K, A, B, C, I, Old : LongInt; Done, Ok : Boolean;
Begin
  Lb := CD(W, 0);
  If (Lb = 0) Or (CD(W, 36) <> 0) Then Exit;
  CbNotify(W, CBN_DROPDOWN);
  N := LbN(Lb);
  H := CD(W, 32) - ComboH;
  If H > N * 16 + 2 Then H := N * 16 + 2;
  If H < 18 Then H := 18;
  If WCY1[W] + ComboH + H > ScrH Then
    MoveWin(Lb, WX1[W], WCY1[W] - H, WX2[W], WCY1[W], False)
  Else MoveWin(Lb, WX1[W], WCY1[W] + ComboH, WX2[W], WCY1[W] + ComboH + H, False);
  If N * 16 + 2 > H Then WStyle[Lb] := WStyle[Lb] Or WS_VSCROLL Else WStyle[Lb] := WStyle[Lb] And Not WS_VSCROLL;
  CalcClient(Lb);
  LbEnsure(Lb);
  WStyle[Lb] := WStyle[Lb] Or WS_VISIBLE;
  Unlink(Lb);
  LinkAt(Lb, 1, True);
  MapDirty := True;
  MapCheck;
  DrawNC(Lb);
  LbPaint(Lb);
  LbSb(Lb);
  SetCD(W, 36, 1);
  CbPaint(W);
  Old := CD(Lb, 16);
  Done := False; Ok := False;
  MenuLoopOn := True;
  Repeat
    If RawWait(K, A, B, C, 50) Then
    Begin
      If (K = WM_MOUSEMOVE) Or (K = WM_LBUTTONDOWN) Or (K = WM_LBUTTONUP) Then
      Begin
        MouseX := A; MouseY := B;
        If (A >= WX1[Lb]) And (A < WX2[Lb]) And (B >= WY1[Lb]) And (B < WY2[Lb]) Then
        Begin
          If (A >= WCX2[Lb]) And (K = WM_LBUTTONDOWN) Then
          Begin
            TrackSB(Lb, 1, WCX2[Lb], WCY1[Lb], WX2[Lb] - 1, WCY2[Lb], 0, A, B);
          End
          Else If A < WCX2[Lb] Then
          Begin
            I := CD(Lb, 12) + (B - WCY1[Lb]) Div 16;
            If (I >= 0) And (I < LbN(Lb)) And (I <> CD(Lb, 16)) Then
            Begin
              SetCD(Lb, 16, I);
              LbPaint(Lb);
            End;
            If K = WM_LBUTTONUP Then
            Begin
              Done := True; Ok := True;
            End;
          End;
        End
        Else If K = WM_LBUTTONDOWN Then
        Begin
          If (A >= WX1[W]) And (A < WX2[W]) And (B >= WY1[W]) And (B < WY1[W] + ComboH) Then
          Begin
            Done := True; Ok := False;
          End
          Else
          Begin
            Done := True; Ok := False;
          End;
        End;
      End
      Else If K = WM_KEYDOWN Then
      Begin
        KeyDown[A And 255] := True;
        I := CD(Lb, 16);
        Case A Of
          VK_UP : Dec(I);
          VK_DOWN : Inc(I);
          VK_PRIOR : I := I - LbVis(Lb);
          VK_NEXT : I := I + LbVis(Lb);
          VK_RETURN : Begin Done := True; Ok := True; End;
          VK_ESCAPE, VK_F4 : Begin Done := True; Ok := False; End;
        End;
        If I < 0 Then I := 0;
        If I >= LbN(Lb) Then I := LbN(Lb) - 1;
        If (I <> CD(Lb, 16)) And Not Done Then
        Begin
          SetCD(Lb, 16, I);
          LbEnsure(Lb);
          LbPaint(Lb);
          LbSb(Lb);
        End;
      End
      Else If K = WM_KEYUP Then KeyDown[A And 255] := False;
    End;
  Until Done Or SessionEnd Or Not WUsed[W];
  MenuLoopOn := False;
  If Not WUsed[W] Then Exit;
  WStyle[Lb] := WStyle[Lb] And Not WS_VISIBLE;
  MapDirty := True;
  Expose(WX1[Lb], WY1[Lb], WX2[Lb], WY2[Lb]);
  SetCD(W, 36, 0);
  If Not Ok Then SetCD(Lb, 16, Old);
  CbSyncEdit(W);
  CbNotify(W, CBN_CLOSEUP);
  If Ok Then
  Begin
    CbNotify(W, CBN_SELENDOK);
    If CD(Lb, 16) <> Old Then CbNotify(W, CBN_SELCHANGE);
  End
  Else CbNotify(W, CBN_SELENDCANCEL);
End;

Function ComboProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var Lb, E, St, X, M, R : LongInt;
Begin
  ComboProc := 0;
  Lb := CD(W, 0); E := CD(W, 4);
  St := WStyle[W] And 3;
  Case Msg Of
    WM_CREATE :
      Begin
        SetCD(W, 32, Max(WY2[W] - WY1[W], ComboH + 40));
        M := XMark;
        X := $00200000 Or WS_POPUP Or WS_BORDER;
        If (WStyle[W] And CBS_SORT) <> 0 Then X := X Or LBS_SORT;
        Lb := CreateWin(WS_EX_TOPMOST, XStr('LISTBOX'), 0, X, 0, 0, WX2[W] - WX1[W], 100, 0, 0, WInst[W], 0);
        If Lb <> 0 Then
        Begin
          SetCD(W, 0, Lb);
          SetCD(Lb, 28, W);
          WOwner[Lb] := TopOf(W);
        End;
        If St <> CBS_DROPDOWNLIST Then
        Begin
          E := CreateWin(0, XStr('EDIT'), 0, WS_CHILD Or WS_VISIBLE Or WS_BORDER Or ES_AUTOHSCROLL, 0, 0,
                         WX2[W] - WX1[W] - 16, ComboH, HW(W), 1001, WInst[W], 0);
          SetCD(W, 4, E);
        End;
        XRelease(M);
        If St <> CBS_SIMPLE Then MoveWin(W, WX1[W], WY1[W], WX2[W], WY1[W] + ComboH, False);
      End;
    WM_DESTROY : If (Lb <> 0) And WUsed[Lb] Then DestroyWin(Lb);
    WM_PAINT : Begin
                 ComboProc := DefWnd(W, Msg, Wp, Lp);
                 CbPaint(W);
               End;
    WM_ERASEBKGND : ComboProc := 1;
    WM_GETDLGCODE : ComboProc := DLGC_WANTARROWS Or DLGC_WANTCHARS;
    WM_SETFOCUS : If E <> 0 Then SetFocusW(E)
                  Else
                  Begin
                    CbPaint(W);
                    CbNotify(W, CBN_SETFOCUS);
                  End;
    WM_KILLFOCUS : Begin
                     CbPaint(W);
                     CbNotify(W, CBN_KILLFOCUS);
                   End;
    WM_LBUTTONDOWN : Begin
                       If (E = 0) And (FocusW <> W) Then SetFocusW(W);
                       If (St = CBS_DROPDOWNLIST) Or (S16(Lp) >= WCX2[W] - WCX1[W] - 17) Then CbDrop(W);
                     End;
    WM_KEYDOWN :
      If Lb <> 0 Then
      Begin
        If (Wp = VK_F4) Or ((Wp = VK_DOWN) And KeyDown[VK_MENU]) Then CbDrop(W)
        Else If (Wp = VK_UP) Or (Wp = VK_DOWN) Then
        Begin
          X := CD(Lb, 16);
          If Wp = VK_UP Then Dec(X) Else Inc(X);
          If (X >= 0) And (X < LbN(Lb)) Then
          Begin
            SetCD(Lb, 16, X);
            CbSyncEdit(W);
            CbNotify(W, CBN_SELCHANGE);
          End;
        End;
      End;
    WM_CHAR : If (Lb <> 0) And (E = 0) Then
              Begin
                X := CD(Lb, 16);
                Dummy := ListProc(Lb, WM_CHAR, Wp, Lp);
                If CD(Lb, 16) <> X Then
                Begin
                  CbSyncEdit(W);
                  CbNotify(W, CBN_SELCHANGE);
                End;
              End;
    WM_COMMAND : If (Wp = 1001) And (E <> 0) Then
                 Begin
                   If (Lp Shr 16) = EN_CHANGE Then CbNotify(W, CBN_EDITCHANGE);
                   If (Lp Shr 16) = EN_UPDATE Then CbNotify(W, CBN_EDITUPDATE);
                 End;
    WM_SETTEXT, WM_GETTEXT, WM_GETTEXTLENGTH :
      If E <> 0 Then ComboProc := EditProc(E, Msg, Wp, Lp)
      Else If (Msg <> WM_SETTEXT) And (Lb <> 0) And (CD(Lb, 16) >= 0) Then
      Begin
        If Msg = WM_GETTEXTLENGTH Then ComboProc := Length(LbStr(Lb, CD(Lb, 16)))
        Else
        Begin
          PutZ(Lin(Lp), LbStr(Lb, CD(Lb, 16)), Wp);
          ComboProc := Min(Length(LbStr(Lb, CD(Lb, 16))), Wp - 1);
        End;
      End;
    WM_ENABLE : CbPaint(W);
    $400 : If E <> 0 Then ComboProc := EditProc(E, $400, 0, 0);                            { CB_GETEDITSEL }
    $401 : If E <> 0 Then Dummy := EditProc(E, $415, Wp, 0);                               { CB_LIMITTEXT }
    $402 : If E <> 0 Then Dummy := EditProc(E, $401, 0, Lp);                               { CB_SETEDITSEL }
    $403 : ComboProc := ListProc(Lb, $401, Wp, Lp);                                        { CB_ADDSTRING }
    $404 : ComboProc := ListProc(Lb, $403, Wp, Lp);
    $405 : ComboProc := ListProc(Lb, $40E, Wp, Lp);
    $406 : ComboProc := LbN(Lb);
    $407 : ComboProc := CD(Lb, 16);
    $408 : ComboProc := ListProc(Lb, $40A, Wp, Lp);
    $409 : ComboProc := ListProc(Lb, $40B, Wp, Lp);
    $40A : ComboProc := ListProc(Lb, $402, Wp, Lp);
    $40B : Begin
             Dummy := ListProc(Lb, $405, 0, 0);
             If E <> 0 Then SetWStr(E, '');
             CbPaint(W);
           End;
    $40C, $418 : If Msg = $40C Then ComboProc := ListProc(Lb, $410, Wp, Lp) Else ComboProc := ListProc(Lb, $423, Wp, Lp);
    $40D : Begin
             R := ListProc(Lb, $40D, Wp, Lp);
             ComboProc := R;
             CbSyncEdit(W);
           End;
    $40E : Begin                                                                           { CB_SETCURSEL }
             SetCD(Lb, 16, S16(Wp));
             If S16(Wp) >= LbN(Lb) Then SetCD(Lb, 16, -1);
             CbSyncEdit(W);
             If CD(Lb, 16) < 0 Then ComboProc := -1 Else ComboProc := CD(Lb, 16);
           End;
    $40F : If Wp <> 0 Then CbDrop(W);
    $410 : ComboProc := ListProc(Lb, $41A, Wp, Lp);
    $411 : ComboProc := ListProc(Lb, $41B, Wp, Lp);
    $417 : ComboProc := CD(W, 36);
    $413, $414, $415, $416, $412 : ComboProc := 0;
    WM_USER + $100 : ;
  Else
    ComboProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ ---- SCROLLBAR (controle) ---- }

Function ScrollProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Begin
  ScrollProc := 0;
  Case Msg Of
    WM_CREATE : Begin
                  WSbMin[W, 0] := 0; WSbMax[W, 0] := 100; WSbPos[W, 0] := 0;
                End;
    WM_PAINT : Begin
                 ScrollProc := DefWnd(W, Msg, Wp, Lp);
                 If WVisible(W) Then
                 Begin
                   MapCheck;
                   DrawSB(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], (WStyle[W] And 1) <> 0, WSbMin[W, 0], WSbMax[W, 0], WSbPos[W, 0], 0);
                 End;
               End;
    WM_ERASEBKGND : ScrollProc := 1;
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK :
      Begin
        MenuLoopOn := True;
        TrackSB(W, Ord((WStyle[W] And 1) <> 0), WCX1[W], WCY1[W], WCX2[W], WCY2[W], W, WCX1[W] + S16(Lp), WCY1[W] + S16(Lp Shr 16));
        MenuLoopOn := False;
      End;
    WM_GETDLGCODE : ScrollProc := DLGC_WANTARROWS;
    WM_KEYDOWN : Case Wp Of
                   VK_UP, VK_LEFT : Dummy := SendMsg(WParent[W], WM_VSCROLL + Ord((WStyle[W] And 1) = 0) * (-1), 0, MkLong(WSbPos[W, 0], HW(W)));
                   VK_DOWN, VK_RIGHT : Dummy := SendMsg(WParent[W], WM_VSCROLL + Ord((WStyle[W] And 1) = 0) * (-1), 1, MkLong(WSbPos[W, 0], HW(W)));
                   VK_PRIOR : Dummy := SendMsg(WParent[W], WM_VSCROLL + Ord((WStyle[W] And 1) = 0) * (-1), 2, MkLong(WSbPos[W, 0], HW(W)));
                   VK_NEXT : Dummy := SendMsg(WParent[W], WM_VSCROLL + Ord((WStyle[W] And 1) = 0) * (-1), 3, MkLong(WSbPos[W, 0], HW(W)));
                 End;
  Else
    ScrollProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ ---- boites de dialogue ---- }

Function DlgProcOf(W : LongInt) : LongInt;
Begin
  DlgProcOf := RdL(WExtra[W] + 4);
End;

Function FirstTab(D : LongInt) : LongInt;
Var C, Last : LongInt;
Begin
  FirstTab := 0;
  { les enfants sont du plus haut au plus bas : le premier cree est le dernier }
  C := WChild[D];
  Last := 0;
  While C <> 0 Do
  Begin
    If ((WStyle[C] And WS_TABSTOP) <> 0) And ((WStyle[C] And WS_VISIBLE) <> 0) And ((WStyle[C] And WS_DISABLED) = 0) Then Last := C;
    C := WNext[C];
  End;
  FirstTab := Last;
End;

{ ordre de creation des controles : liste du plus ancien au plus recent }
Var
  DOrd : Array[0..MaxWin] Of Byte;
  DOrdN : LongInt;

Procedure DlgOrder(D : LongInt);
Var C, I, T : LongInt;
Begin
  DOrdN := 0;
  C := WChild[D];
  While (C <> 0) And (DOrdN <= MaxWin) Do
  Begin
    DOrd[DOrdN] := C;
    Inc(DOrdN);
    C := WNext[C];
  End;
  For I := 0 To DOrdN Div 2 - 1 Do
  Begin
    T := DOrd[I]; DOrd[I] := DOrd[DOrdN - 1 - I]; DOrd[DOrdN - 1 - I] := T;
  End;
End;

Function DOrdIdx(C : LongInt) : LongInt;
Var I : LongInt;
Begin
  DOrdIdx := -1;
  For I := 0 To DOrdN - 1 Do
    If DOrd[I] = C Then DOrdIdx := I;
End;

Function CanFocus(C : LongInt) : Boolean;
Begin
  CanFocus := ((WStyle[C] And WS_VISIBLE) <> 0) And ((WStyle[C] And WS_DISABLED) = 0);
End;

{ controle suivant (Tab) ou suivant dans le groupe }
Function NextTabCtl(D, C : LongInt; Prev, Group : Boolean) : LongInt;
Var I, K, N, J, G0, G1 : LongInt;
Begin
  NextTabCtl := C;
  DlgOrder(D);
  N := DOrdN;
  If N = 0 Then Exit;
  I := DOrdIdx(C);
  If Group Then
  Begin
    If I < 0 Then Exit;
    G0 := I;
    While (G0 > 0) And ((WStyle[DOrd[G0]] And WS_GROUP) = 0) Do Dec(G0);
    G1 := I + 1;
    While (G1 < N) And ((WStyle[DOrd[G1]] And WS_GROUP) = 0) Do Inc(G1);
    For K := 1 To G1 - G0 Do
    Begin
      If Prev Then J := G0 + ((I - G0 - K) Mod (G1 - G0) + (G1 - G0)) Mod (G1 - G0)
      Else J := G0 + (I - G0 + K) Mod (G1 - G0);
      If CanFocus(DOrd[J]) And (WCtl[DOrd[J]] <> NP_STATIC) And Not IsGroupBox(DOrd[J]) Then
      Begin
        NextTabCtl := DOrd[J];
        Exit;
      End;
    End;
    Exit;
  End;
  If I < 0 Then I := -1;
  For K := 1 To N Do
  Begin
    If Prev Then J := ((I - K) Mod N + N) Mod N Else J := (I + K) Mod N;
    If CanFocus(DOrd[J]) And ((WStyle[DOrd[J]] And WS_TABSTOP) <> 0) Then
    Begin
      { un bouton radio : celui qui est coche dans son groupe }
      NextTabCtl := DOrd[J];
      Exit;
    End;
  End;
End;

Function DlgItem(D, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  DlgItem := 0;
  C := WChild[D];
  While C <> 0 Do
  Begin
    If (WIdM[C] And $FFFF) = (Id And $FFFF) Then
    Begin
      DlgItem := C;
      Exit;
    End;
    C := WNext[C];
  End;
End;

Function DefId(D : LongInt) : LongInt;
Var C : LongInt;
Begin
  DefId := IDOK;
  If CD(D, 0) <> 0 Then
  Begin
    DefId := CD(D, 0);
    Exit;
  End;
  C := WChild[D];
  While C <> 0 Do
  Begin
    If (WCtl[C] = NP_BUTTON) And ((WStyle[C] And $F) = 1) Then
    Begin
      DefId := WIdM[C];
      Exit;
    End;
    C := WNext[C];
  End;
End;

Procedure DlgSetFocus(D, C : LongInt);
Begin
  If C = 0 Then Exit;
  SetFocusW(C);
  If (WCtl[C] = NP_EDIT) And Not EdMulti(C) Then
  Begin
    WUser[C] := 0; WUser2[C] := WTxtLen[C];
    EdRefresh(C);
  End;
End;

Procedure EndDlg(D, R : LongInt);
Begin
  If (D <= 1) Or Not WUsed[D] Then Exit;
  SetCD(D, 8, 1);
  SetCD(D, 12, R);
End;

Procedure PressButton(B : LongInt);
Begin
  If (B = 0) Or Not CanFocus(B) Then Exit;
  If WCtl[B] = NP_BUTTON Then ButtonClick(B)
  Else Dummy := ParentNotify(B, BN_CLICKED);
End;

Function DialogProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var Dp, R, C, Br, D : LongInt;
Begin
  DialogProc := 0;
  Dp := DlgProcOf(W);
  If Dp <> 0 Then
  Begin
    WrL(WExtra[W], 0);
    R := CallProc(Dp, W, Msg, Wp, Lp) And $FFFF;
    If Not WUsed[W] Then Exit;
    If R <> 0 Then
    Begin
      Case Msg Of
        WM_CTLCOLOR, WM_COMPAREITEM, WM_VKEYTOITEM, WM_CHARTOITEM, WM_QUERYDRAGICON, WM_INITDIALOG :
          DialogProc := R;
      Else
        DialogProc := RdL(WExtra[W]);
      End;
      Exit;
    End;
  End;
  Case Msg Of
    WM_ERASEBKGND :
      Begin
        Br := CtlColor(W, CTLCOLOR_DLG);
        D := DcOf(Wp);
        If D >= 0 Then FillWithBrush(D, -10000, -10000, 10000, 10000, Br);
        DialogProc := 1;
      End;
    WM_CLOSE : Begin
                 C := DlgItem(W, IDCANCEL);
                 If (C = 0) Or CanFocus(C) Then Dummy := Ord(PostMsg(W, WM_COMMAND, IDCANCEL, MkLong(HW(C), 0)));
               End;
    WM_COMMAND :
      If CD(W, 16) = 2 Then
      Begin
        { boite de dialogue de l'hote (HostDlgWait) : commande retenue }
        SetCD(W, 28, Wp); SetCD(W, 32, (Lp Shr 16) And $FFFF); SetCD(W, 36, 1);
      End
      Else If (CD(W, 16) <> 0) And (Wp >= IDOK) And (Wp <= IDNO) Then EndDlg(W, Wp);
    WM_SETFOCUS : Begin
                    C := CD(W, 4);
                    If (C = 0) Or Not WUsed[C] Or (WParent[C] <> W) Then C := FirstTab(W);
                    DlgSetFocus(W, C);
                  End;
    WM_ACTIVATE : If Wp = 0 Then
                  Begin
                    If (FocusW <> 0) And (TopOf(FocusW) = W) And (FocusW <> W) Then SetCD(W, 4, FocusW);
                  End
                  Else
                  Begin
                    C := CD(W, 4);
                    If (C = 0) Or Not WUsed[C] Or (WParent[C] <> W) Then C := FirstTab(W);
                    If C <> 0 Then SetFocusW(C) Else SetFocusW(W);
                  End;
    WM_NEXTDLGCTL : If Lp <> 0 Then DlgSetFocus(W, WOf(Wp))
                    Else DlgSetFocus(W, NextTabCtl(W, FocusW, Wp <> 0, False));
    $400 : DialogProc := MkLong(DefId(W), $534B);                    { DM_GETDEFID }
    $401 : Begin                                                     { DM_SETDEFID }
             SetCD(W, 0, Wp);
             DialogProc := 1;
           End;
    WM_GETDLGCODE : DialogProc := 0;
    WM_INITDIALOG : DialogProc := 1;
  Else
    DialogProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ IsDialogMessage : rend True si le message a ete traite }
Function IsDlgMsg(D : LongInt) : Boolean;
Var W, Code, C, K, I, J : LongInt; S : String; Prev : Boolean;
Begin
  IsDlgMsg := False;
  W := WOf(MsgW);
  If (D <= 1) Or Not WUsed[D] Or (W = 0) Then Exit;
  K := W;
  While (K > 1) And (K <> D) And IsChild_(K) Do K := WParent[K];
  If K <> D Then Exit;
  IsDlgMsg := True;
  Code := 0;
  If FocusW > 1 Then Code := SendMsg(FocusW, WM_GETDLGCODE, MsgWp, 0);
  If MsgM = WM_KEYDOWN Then
  Begin
    Case MsgWp Of
      VK_TAB : If (Code And (DLGC_WANTTAB Or DLGC_WANTALLKEYS)) = 0 Then
               Begin
                 DlgSetFocus(D, NextTabCtl(D, FocusW, KeyDown[VK_SHIFT], False));
                 Exit;
               End;
      VK_LEFT, VK_RIGHT, VK_UP, VK_DOWN :
               If (Code And (DLGC_WANTARROWS Or DLGC_WANTALLKEYS)) = 0 Then
               Begin
                 Prev := (MsgWp = VK_LEFT) Or (MsgWp = VK_UP);
                 C := NextTabCtl(D, FocusW, Prev, True);
                 If (C <> 0) And (C <> FocusW) Then
                 Begin
                   DlgSetFocus(D, C);
                   If (WCtl[C] = NP_BUTTON) And ((WStyle[C] And $F) = 9) Then ButtonClick(C);
                 End;
                 Exit;
               End;
      VK_RETURN : If (Code And DLGC_WANTALLKEYS) = 0 Then
                  Begin
                    If (FocusW > 1) And (WCtl[FocusW] = NP_BUTTON) And ((WStyle[FocusW] And $F) <= 1) Then C := FocusW
                    Else C := DlgItem(D, DefId(D));
                    If (C <> 0) And Not CanFocus(C) Then Exit;
                    If C <> 0 Then Dummy := SendMsg(D, WM_COMMAND, WIdM[C], MkLong(HW(C), BN_CLICKED))
                    Else Dummy := SendMsg(D, WM_COMMAND, DefId(D), 0);
                    Exit;
                  End;
      VK_ESCAPE : If (Code And DLGC_WANTALLKEYS) = 0 Then
                  Begin
                    C := DlgItem(D, IDCANCEL);
                    If (C = 0) Or CanFocus(C) Then Dummy := SendMsg(D, WM_COMMAND, IDCANCEL, MkLong(HW(C), BN_CLICKED));
                    Exit;
                  End;
    End;
  End;
  If ((MsgM = WM_CHAR) And ((Code And (DLGC_WANTCHARS Or DLGC_WANTALLKEYS)) = 0) And (MsgWp > 32)) Or (MsgM = WM_SYSCHAR) Then
  Begin
    { lettre soulignee d'un controle }
    DlgOrder(D);
    For I := 0 To DOrdN - 1 Do
    Begin
      C := DOrd[I];
      S := WText(C);
      J := Pos('&', S);
      If (J > 0) And (J < Length(S)) And (UpCh(Ord(S[J + 1])) = UpCh(MsgWp)) And CanFocus(C) Then
      Begin
        If WCtl[C] = NP_STATIC Then
        Begin
          If I + 1 < DOrdN Then DlgSetFocus(D, DOrd[I + 1]);
        End
        Else If WCtl[C] = NP_BUTTON Then
        Begin
          If (WStyle[C] And $F) <> 7 Then
          Begin
            DlgSetFocus(D, C);
            PressButton(C);
          End
          Else If I + 1 < DOrdN Then DlgSetFocus(D, DOrd[I + 1]);
        End
        Else DlgSetFocus(D, C);
        Exit;
      End;
    End;
    If MsgM = WM_SYSCHAR Then
    Begin
      Dummy := DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime);
      Exit;
    End;
  End;
  Dummy := Ord(TranslateMsg(MsgW, MsgM, MsgWp, MsgLp));
  Dummy := DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime);
End;

Function DlgClassFp : LongInt; Forward;

{ creer une boite de dialogue depuis un modele (adresse lineaire A) }
Function CreateDlg(Inst, A, Owner, DlgProc, Param : LongInt) : LongInt;
Var Style, N, X, Y, Cx, Cy, I, D, Cls, Capt, Id, CSt, M, Ow, Mn, Mk, C, Fc, Px, Py, MenuFp : LongInt;
    X1, Y1, X2, Y2 : LongInt; ClsN : String;
Begin
  CreateDlg := 0;
  If A = 0 Then Exit;
  Mk := XMark;
  Style := RdL(A); N := RdB(A + 4);
  X := S16(RdW(A + 5)) * 2; Y := S16(RdW(A + 7)) * 2; Cx := RdW(A + 9) * 2; Cy := RdW(A + 11) * 2;
  A := A + 13;
  MenuFp := 0;
  If RdB(A) = $FF Then
  Begin
    MenuFp := RdW(A + 1);
    A := A + 3;
  End
  Else
  Begin
    If RdB(A) <> 0 Then MenuFp := XStr(GetZ(A));
    A := A + StrLenZ(A) + 1;
  End;
  If RdB(A) <> 0 Then Cls := XStr(GetZ(A)) Else Cls := DlgClassFp;
  A := A + StrLenZ(A) + 1;
  Capt := XStr(GetZ(A));
  A := A + StrLenZ(A) + 1;
  If (Style And DS_SETFONT) <> 0 Then
  Begin
    A := A + 2;
    A := A + StrLenZ(A) + 1;
  End;
  X1 := 0; Y1 := 0; X2 := Cx; Y2 := Cy;
  AdjustRect(Style, Ord((Style And DS_MODALFRAME) <> 0), MenuFp <> 0, X1, Y1, X2, Y2);
  Ow := WOf(Owner);
  If (Ow > 1) And ((Style And WS_CHILD) = 0) And ((Style And 1) = 0) Then
  Begin
    Px := WCX1[Ow]; Py := WCY1[Ow];
  End
  Else
  Begin
    Px := 0; Py := 0;
  End;
  If (Style And WS_CHILD) <> 0 Then
  Begin
    Px := 0; Py := 0;
  End;
  X := X + Px + X1; Y := Y + Py + Y1;
  If (Style And DS_CENTER) <> 0 Then
  Begin
    X := (ScrW - (X2 - X1)) Div 2; Y := (ScrH - (Y2 - Y1)) Div 2;
  End;
  If (Style And WS_CHILD) = 0 Then
  Begin
    If X + (X2 - X1) > ScrW Then X := ScrW - (X2 - X1);
    If Y + (Y2 - Y1) > ScrH Then Y := ScrH - (Y2 - Y1);
    If X < 0 Then X := 0;
    If Y < 0 Then Y := 0;
  End;
  Mn := 0;
  If MenuFp <> 0 Then
  Begin
    M := ModOfHandle(Inst);
    If M >= 0 Then Mn := LoadMenuRes(M, MenuFp);
  End;
  D := CreateWin(Ord((Style And DS_MODALFRAME) <> 0), Cls, Capt, Style And Not WS_VISIBLE, X, Y, X2 - X1, Y2 - Y1, Owner, Mn, Inst, 0);
  If D = 0 Then
  Begin
    XRelease(Mk);
    Exit;
  End;
  WrL(WExtra[D] + 4, DlgProc);
  If ClsName[WClass[D]] = '#32770' Then
  Begin
  End;
  { controles }
  Fc := 0;
  For I := 0 To N - 1 Do
  Begin
    X := RdW(A) * 2; Y := RdW(A + 2) * 2; Cx := RdW(A + 4) * 2; Cy := RdW(A + 6) * 2;
    Id := RdW(A + 8); CSt := RdL(A + 10);
    A := A + 14;
    If RdB(A) >= $80 Then
    Begin
      Case RdB(A) Of
        $80 : ClsN := 'BUTTON';
        $81 : ClsN := 'EDIT';
        $82 : ClsN := 'STATIC';
        $83 : ClsN := 'LISTBOX';
        $84 : ClsN := 'SCROLLBAR';
        $85 : ClsN := 'COMBOBOX';
      Else
        ClsN := 'STATIC';
      End;
      A := A + 1;
    End
    Else
    Begin
      ClsN := GetZ(A);
      A := A + StrLenZ(A) + 1;
    End;
    If RdB(A) = $FF Then
    Begin
      Capt := RdW(A + 1);
      A := A + 3;
    End
    Else
    Begin
      Capt := XStr(GetZ(A));
      A := A + StrLenZ(A) + 1;
    End;
    A := A + RdB(A) + 1;
    C := CreateWin(4, XStr(ClsN), Capt, CSt Or WS_CHILD, X, Y, Cx, Cy, HW(D), Id, Inst, 0);
    If (C <> 0) And (UpStr(ClsN) = 'EDIT') And ((CSt And WS_BORDER) <> 0) Then
    Begin
    End;
  End;
  XRelease(Mk);
  { WM_INITDIALOG }
  Fc := FirstTab(D);
  If SendMsg(D, WM_INITDIALOG, HW(Fc), Param) <> 0 Then
    If WUsed[D] And (Fc <> 0) And WUsed[Fc] Then SetCD(D, 4, Fc);
  If Not WUsed[D] Then Exit;
  If (Style And WS_VISIBLE) <> 0 Then
  Begin
    ShowWin(D, 1);
    If WUsed[D] And (CD(D, 4) <> 0) Then DlgSetFocus(D, CD(D, 4));
  End;
  CreateDlg := D;
End;

{ boucle modale d'une boite de dialogue ; rend le resultat }
Function RunModal(D, Owner : LongInt) : LongInt;
Var Ow, R, OldModal : LongInt; OwEn : Boolean;
Begin
  RunModal := -1;
  If D = 0 Then Exit;
  Ow := Owner;
  OwEn := False;
  If (Ow > 1) And WUsed[Ow] And ((WStyle[Ow] And WS_DISABLED) = 0) Then
  Begin
    WStyle[Ow] := WStyle[Ow] Or WS_DISABLED;
    OwEn := True;
  End;
  OldModal := ModalOwner;
  ModalOwner := D;
  If (WStyle[D] And WS_VISIBLE) = 0 Then ShowWin(D, 1);
  If WUsed[D] Then SetActive(D, False);
  If WUsed[D] And (CD(D, 4) <> 0) And WUsed[CD(D, 4)] Then DlgSetFocus(D, CD(D, 4));
  While WUsed[D] And (CD(D, 8) = 0) Do
  Begin
    If Not PumpOnce Then Break;
    If Not IsDlgMsg(D) Then
    Begin
      Dummy := Ord(TranslateMsg(MsgW, MsgM, MsgWp, MsgLp));
      Dummy := DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime);
    End;
  End;
  R := -1;
  If WUsed[D] Then R := CD(D, 12);
  ModalOwner := OldModal;
  If OwEn And WUsed[Ow] Then WStyle[Ow] := WStyle[Ow] And Not WS_DISABLED;
  If WUsed[D] Then DestroyWin(D);
  If OwEn And WUsed[Ow] Then SetActive(Ow, False);
  RunModal := R;
End;

{ ---- MessageBox ---- }

Function SysIcon(N : LongInt) : LongInt; Forward;

Function MsgBox(Owner : LongInt; Text, Caption : String; TypeF : LongInt) : LongInt;
Var D, Ow, I, NB, Bw, Bh, Gap, Tw, Th, Cw, Ch, Ix, Tx, X, Y, Def, Ic, Mk, Fl, C, Lines : LongInt;
    Ids : Array[0..2] Of LongInt; L, S : String;
Begin
  MsgBox := IDOK;
  Ow := WOf(Owner);
  Case TypeF And $F Of
    1 : Begin NB := 2; Ids[0] := IDOK; Ids[1] := IDCANCEL; End;
    2 : Begin NB := 3; Ids[0] := IDABORT; Ids[1] := IDRETRY; Ids[2] := IDIGNORE; End;
    3 : Begin NB := 3; Ids[0] := IDYES; Ids[1] := IDNO; Ids[2] := IDCANCEL; End;
    4 : Begin NB := 2; Ids[0] := IDYES; Ids[1] := IDNO; End;
    5 : Begin NB := 2; Ids[0] := IDRETRY; Ids[1] := IDCANCEL; End;
  Else
    NB := 1; Ids[0] := IDOK;
  End;
  Case TypeF And $F0 Of
    $10 : Ic := SysIcon(32513);
    $20 : Ic := SysIcon(32514);
    $30 : Ic := SysIcon(32515);
    $40 : Ic := SysIcon(32516);
  Else
    Ic := 0;
  End;
  Def := (TypeF Shr 8) And 3;
  If Def >= NB Then Def := 0;
  { mesure du texte }
  S := Text;
  Tw := 0; Lines := 0;
  While S <> '' Do
  Begin
    L := WrapLine(S, 440);
    If TextW(L, False) > Tw Then Tw := TextW(L, False);
    Inc(Lines);
  End;
  If Lines = 0 Then Lines := 1;
  Th := Lines * 16;
  Bw := 80; Bh := 28; Gap := 12;
  If Ic <> 0 Then Ix := 52 Else Ix := 16;
  Cw := Max(Ix + Tw + 24, NB * Bw + (NB - 1) * Gap + 32);
  If Cw < 180 Then Cw := 180;
  Ch := Max(Th, 32 * Ord(Ic <> 0)) + 24 + Bh + 20;
  X := 0; Y := 0; Tx := Cw; C := Ch;
  AdjustRect(WS_POPUP Or WS_CAPTION Or WS_SYSMENU, 1, False, X, Y, Tx, C);
  Mk := XMark;
  Fl := WS_POPUP Or WS_CAPTION Or WS_SYSMENU Or DS_MODALFRAME;
  D := CreateWin(1, DlgClassFp, XStr(Caption), Fl, (ScrW - (Tx - X)) Div 2, (ScrH - (C - Y)) Div 2, Tx - X, C - Y, HW(Ow), 0, 0, 0);
  If D = 0 Then
  Begin
    XRelease(Mk);
    Exit;
  End;
  SetCD(D, 16, 1);
  If Ic <> 0 Then
  Begin
    C := CreateWin(4, XStr('STATIC'), 0, WS_CHILD Or WS_VISIBLE Or 3, 16, 16, 32, 32, HW(D), $FFFF, 0, 0);
    If C <> 0 Then WUser[C] := Ic;
  End;
  Y := 16;
  If (Ic <> 0) And (Th < 32) Then Y := 16 + (32 - Th) Div 2;
  C := CreateWin(4, XStr('STATIC'), XStr(Text), WS_CHILD Or WS_VISIBLE Or $80, Ix, Y, Tw + 8, Th, HW(D), $FFFF, 0, 0);
  X := (Cw - (NB * Bw + (NB - 1) * Gap)) Div 2;
  Y := Ch - Bh - 14;
  For I := 0 To NB - 1 Do
  Begin
    Case Ids[I] Of
      IDOK : S := 'OK';
      IDCANCEL : S := 'Annuler';
      IDABORT : S := '&Abandonner';
      IDRETRY : S := '&R'#130'essayer';
      IDIGNORE : S := '&Ignorer';
      IDYES : S := '&Oui';
      IDNO : S := '&Non';
    End;
    Fl := WS_CHILD Or WS_VISIBLE Or WS_TABSTOP;
    If I = Def Then Fl := Fl Or 1;
    If I = 0 Then Fl := Fl Or WS_GROUP;
    C := CreateWin(4, XStr('BUTTON'), XStr(S), Fl, X + I * (Bw + Gap), Y, Bw, Bh, HW(D), Ids[I], 0, 0);
    If I = Def Then SetCD(D, 4, C);
  End;
  { Echap : Annuler s'il existe, sinon le seul bouton }
  XRelease(Mk);
  If NB = 1 Then
  Begin
    C := DlgItem(D, Ids[0]);
    If C <> 0 Then WIdM[C] := Ids[0];
  End;
  SetCD(D, 0, Ids[Def]);
  If (TypeF And $F) = 0 Then SetCD(D, 20, 1);
  MsgBox := RunModal(D, Ow);
  If (TypeF And $F) = 0 Then MsgBox := IDOK;
End;

{ ---- icones ----
  Les icones du systeme sont dessinees ici (dessins propres a OS2-Zero) ;
  celles des programmes viennent de leurs ressources (RT_GROUP_ICON +
  RT_ICON, format DIB), ramenees a 32 x 32 points en 16 couleurs. }

Const
  MaxIcoCache = 96;

Var
  SysIc : Array[0..8] Of LongInt;
  IcoCM, IcoCN, IcoCH : Array[0..MaxIcoCache - 1] Of LongInt;
  IcoCNum : LongInt;

Function IsGroupBox(W : LongInt) : Boolean;
Begin
  IsGroupBox := (WCtl[W] = NP_BUTTON) And ((WStyle[W] And $F) = 7);
End;

Function IcoNew : LongInt;
Var I : LongInt; P, Q : Pointer;
Begin
  IcoNew := -1;
  I := NewGdi(OB_ICON);
  If I < 0 Then Exit;
  GetMem(P, 1024);
  GetMem(Q, 1024);
  FillChar(P^, 1024, 0);
  FillChar(Q^, 1024, 1);
  GBits[I] := LongInt(P);
  GC[I] := LongInt(Q);
  GA[I] := 16; GB[I] := 16;
  IcoNew := I;
End;

Procedure IcoPix(I, X, Y, C : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X > 31) Or (Y > 31) Then Exit;
  WrB(GBits[I] + Y * 32 + X, C);
  WrB(GC[I] + Y * 32 + X, 0);
End;

Procedure IcoDisk(I, Cx, Cy, R, C, Edge : LongInt);
Var X, Y, D : LongInt;
Begin
  For Y := 0 To 31 Do
    For X := 0 To 31 Do
    Begin
      D := (2 * X + 1 - 2 * Cx) * (2 * X + 1 - 2 * Cx) + (2 * Y + 1 - 2 * Cy) * (2 * Y + 1 - 2 * Cy);
      If D <= 4 * R * R Then
      Begin
        If D >= 4 * (R - 1) * (R - 1) Then IcoPix(I, X, Y, Edge) Else IcoPix(I, X, Y, C);
      End;
    End;
End;

{ caractere de la police, agrandi deux fois }
Procedure IcoChar(I, X, Y : LongInt; Ch : Char; C : LongInt);
Var R, B, K : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    B := Font[Ord(Ch) * 16 + R];
    For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then
      Begin
        IcoPix(I, X + K * 2, Y + R * 2, C);
        IcoPix(I, X + K * 2 + 1, Y + R * 2, C);
        IcoPix(I, X + K * 2, Y + R * 2 + 1, C);
        IcoPix(I, X + K * 2 + 1, Y + R * 2 + 1, C);
      End;
  End;
End;

Procedure IcoRect(I, X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do IcoPix(I, X, Y, C);
End;

Procedure IcoFrame(I, X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For X := X1 To X2 Do
  Begin
    IcoPix(I, X, Y1, C); IcoPix(I, X, Y2, C);
  End;
  For Y := Y1 To Y2 Do
  Begin
    IcoPix(I, X1, Y, C); IcoPix(I, X2, Y, C);
  End;
End;

{ icones du systeme : 0 application, 1 arret, 2 question, 3 attention,
  4 information, 5 WIN-OS/2 (groupe), 6 programme DOS, 7 dossier }
Procedure MakeSysIcons;
Var I, K, X, Y : LongInt;
Begin
  For K := 0 To 7 Do
  Begin
    I := IcoNew;
    SysIc[K] := I;
    If I < 0 Then Continue;
    GStock[I] := 1;
    Case K Of
      0 : Begin
            IcoRect(I, 2, 4, 29, 27, C_WHITE);
            IcoRect(I, 3, 5, 28, 9, C_NAVY);
            IcoFrame(I, 2, 4, 29, 27, C_BLACK);
            IcoRect(I, 4, 6, 6, 8, C_LTGRAY);
            IcoRect(I, 6, 13, 18, 14, C_GRAY);
            IcoRect(I, 6, 17, 24, 18, C_GRAY);
            IcoRect(I, 6, 21, 14, 22, C_GRAY);
          End;
      1 : Begin
            IcoDisk(I, 16, 16, 15, C_RED, C_MAROON);
            For X := 0 To 13 Do
            Begin
              IcoRect(I, 8 + X, 8 + X, 10 + X, 9 + X, C_WHITE);
              IcoRect(I, 21 - X, 8 + X, 23 - X, 9 + X, C_WHITE);
            End;
          End;
      2 : Begin
            IcoDisk(I, 16, 15, 14, C_WHITE, C_BLACK);
            For X := 0 To 5 Do IcoRect(I, 6 + X, 26 + X Div 2, 8 + X, 27 + X Div 2, C_BLACK);
            IcoChar(I, 8, 0, '?', C_BLUE);
          End;
      3 : Begin
            For Y := 2 To 29 Do
            Begin
              X := (Y - 2) * 14 Div 27;
              IcoRect(I, 16 - X - 1, Y, 15 + X + 1, Y, C_YELLOW);
              IcoPix(I, 16 - X - 2, Y, C_BLACK);
              IcoPix(I, 16 + X + 1, Y, C_BLACK);
            End;
            IcoRect(I, 1, 30, 30, 30, C_BLACK);
            IcoRect(I, 14, 9, 17, 22, C_BLACK);
            IcoRect(I, 14, 25, 17, 27, C_BLACK);
          End;
      4 : Begin
            IcoDisk(I, 16, 16, 15, C_BLUE, C_NAVY);
            IcoRect(I, 14, 6, 17, 9, C_WHITE);
            IcoRect(I, 14, 12, 17, 24, C_WHITE);
            IcoRect(I, 12, 12, 17, 13, C_WHITE);
            IcoRect(I, 12, 24, 19, 25, C_WHITE);
          End;
      5 : Begin
            { fenetre bleue sur ecran gris : symbole de WIN-OS/2 }
            IcoRect(I, 1, 3, 30, 24, C_LTGRAY);
            IcoFrame(I, 1, 3, 30, 24, C_BLACK);
            IcoRect(I, 4, 6, 27, 21, C_TEAL);
            IcoRect(I, 7, 8, 22, 18, C_WHITE);
            IcoRect(I, 7, 8, 22, 10, C_NAVY);
            IcoFrame(I, 7, 8, 22, 18, C_BLACK);
            IcoRect(I, 10, 25, 21, 27, C_GRAY);
            IcoRect(I, 6, 28, 25, 29, C_BLACK);
          End;
      6 : Begin
            IcoRect(I, 1, 4, 30, 27, C_BLACK);
            IcoFrame(I, 1, 4, 30, 27, C_LTGRAY);
            IcoChar(I, 3, -2, 'C', C_LTGRAY);
            IcoRect(I, 20, 21, 27, 22, C_LTGRAY);
          End;
      7 : Begin
            IcoRect(I, 2, 6, 13, 9, C_YELLOW);
            IcoRect(I, 2, 9, 29, 26, C_YELLOW);
            IcoFrame(I, 2, 9, 29, 26, C_BLACK);
            IcoRect(I, 2, 6, 13, 6, C_BLACK);
            IcoRect(I, 2, 6, 2, 9, C_BLACK);
            IcoRect(I, 13, 6, 13, 9, C_BLACK);
          End;
    End;
  End;
End;

{ icone du systeme : IDI_* (32512..32516) ou numero 0..7 ; rend un HICON }
Function SysIcon(N : LongInt) : LongInt;
Var K : LongInt;
Begin
  Case N Of
    32512 : K := 0;
    32513 : K := 1;
    32514 : K := 2;
    32515 : K := 3;
    32516 : K := 4;
    32517 : K := 0;
  Else
    If (N >= 0) And (N <= 7) Then K := N Else K := 0;
  End;
  If SysIc[K] < 0 Then SysIcon := 0 Else SysIcon := GdiBase + SysIc[K];
End;

{ couleur d'un point d'un DIB : A = BITMAPINFOHEADER, Bits = points ; rend un COLORREF }
Function DibPal(A, Bpp : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := RdL(A + 32);
  If (N = 0) And (Bpp <= 8) Then N := 1 Shl Bpp;
  If Bpp > 8 Then N := 0;
  DibPal := N;
End;

Function DibColor(A, Bits, W, H, Bpp, X, Y : LongInt; Var Idx : LongInt) : LongInt;
Var Stride, P, B, Pal : LongInt;
Begin
  Stride := ((W * Bpp + 31) Div 32) * 4;
  P := Bits + (H - 1 - Y) * Stride;
  Pal := A + RdL(A);
  Idx := -1;
  Case Bpp Of
    1 : Begin
          B := (RdB(P + X Shr 3) Shr (7 - (X And 7))) And 1;
          Idx := B;
        End;
    4 : Begin
          B := RdB(P + X Shr 1);
          If (X And 1) = 0 Then B := B Shr 4 Else B := B And 15;
          Idx := B;
        End;
    8 : Idx := RdB(P + X);
    24 : Begin
           P := P + X * 3;
           DibColor := RdB(P + 2) Or (RdB(P + 1) Shl 8) Or (RdB(P) Shl 16);
           Exit;
         End;
  Else
    DibColor := 0;
    Exit;
  End;
  B := Pal + Idx * 4;
  DibColor := RdB(B + 2) Or (RdB(B + 1) Shl 8) Or (RdB(B) Shl 16);
End;

{ icone a partir d'une ressource RT_ICON (adresse, longueur) }
Function IconFromDib(A : LongInt) : LongInt;
Var I, W, H, Bpp, Bits, Mask, MStride, X, Y, Sx, Sy, Dummy2, C : LongInt;
Begin
  IconFromDib := 0;
  If RdL(A) <> 40 Then Exit;
  W := RdL(A + 4); H := RdL(A + 8) Div 2; Bpp := RdW(A + 14);
  If (W <= 0) Or (H <= 0) Or (W > 256) Or (H > 256) Then Exit;
  I := IcoNew;
  If I < 0 Then Exit;
  Bits := A + 40 + DibPal(A, Bpp) * 4;
  Mask := Bits + ((W * Bpp + 31) Div 32) * 4 * H;
  MStride := ((W + 31) Div 32) * 4;
  For Y := 0 To 31 Do
    For X := 0 To 31 Do
    Begin
      Sx := X * W Div 32; Sy := Y * H Div 32;
      If ((RdB(Mask + (H - 1 - Sy) * MStride + Sx Shr 3) Shr (7 - (Sx And 7))) And 1) = 0 Then
      Begin
        C := DibColor(A, Bits, W, H, Bpp, Sx, Sy, Dummy2);
        IcoPix(I, X, Y, Nearest(C));
      End;
    End;
  IconFromDib := GdiBase + I;
End;

Function IconFromRes(M, Name : LongInt) : LongInt;
Var R, A, N, K, Best, BestSc, Sc, E, Id, W, Cc : LongInt;
Begin
  IconFromRes := 0;
  R := FindRes(M, Name, RT_GROUP_ICON);
  If R = 0 Then Exit;
  A := ResAddr[R - 1];
  N := RdW(A + 4);
  Best := -1; BestSc := -1;
  For K := 0 To N - 1 Do
  Begin
    E := A + 6 + K * 14;
    W := RdB(E); Cc := RdB(E + 2);
    Sc := 0;
    If W = 32 Then Sc := Sc + 100;
    If Cc = 16 Then Sc := Sc + 50 Else If Cc = 2 Then Sc := Sc + 20 Else Sc := Sc + 10;
    If Sc > BestSc Then
    Begin
      BestSc := Sc; Best := K;
    End;
  End;
  If Best < 0 Then Exit;
  Id := RdW(A + 6 + Best * 14 + 12);
  R := FindRes(M, Id, RT_ICON);
  If R = 0 Then Exit;
  IconFromRes := IconFromDib(ResAddr[R - 1]);
End;

Function LoadIconFor(Inst, Name : LongInt) : LongInt;
Var M, I, H : LongInt;
Begin
  LoadIconFor := 0;
  If (Inst = 0) Or (((Name Shr 16) = 0) And ((Name And $FFFF) >= 32512) And ((Name And $FFFF) <= 32517)) Then
  Begin
    LoadIconFor := SysIcon(Name And $FFFF);
    Exit;
  End;
  M := ModOfHandle(Inst);
  If M < 0 Then Exit;
  If (Name Shr 16) = 0 Then
    For I := 0 To IcoCNum - 1 Do
      If (IcoCM[I] = M) And (IcoCN[I] = Name) And (GOf(IcoCH[I]) >= 0) Then
      Begin
        LoadIconFor := IcoCH[I];
        Exit;
      End;
  H := IconFromRes(M, Name);
  If (H <> 0) And ((Name Shr 16) = 0) And (IcoCNum < MaxIcoCache) Then
  Begin
    IcoCM[IcoCNum] := M; IcoCN[IcoCNum] := Name; IcoCH[IcoCNum] := H;
    Inc(IcoCNum);
  End;
  LoadIconFor := H;
End;

{ oublier les icones d'un module decharge }
Procedure IconForget(M : LongInt);
Var I, J : LongInt;
Begin
  J := 0;
  For I := 0 To IcoCNum - 1 Do
    If IcoCM[I] <> M Then
    Begin
      IcoCM[J] := IcoCM[I]; IcoCN[J] := IcoCN[I]; IcoCH[J] := IcoCH[I];
      Inc(J);
    End
    Else DelGdi(GOf(IcoCH[I]));
  IcoCNum := J;
End;

Procedure DrawIconAt(X, Y, Icon : LongInt);
Var G, I, J, B, Mk : LongInt;
Begin
  G := GOf(Icon);
  If G < 0 Then G := SysIc[0];
  If (G < 0) Or (GKind[G] <> OB_ICON) Then Exit;
  B := GBits[G]; Mk := GC[G];
  For J := 0 To 31 Do
    For I := 0 To 31 Do
      If RdB(Mk + J * 32 + I) = 0 Then CPix(X + I, Y + J, RdB(B + J * 32 + I));
  Dirty(X, Y, X + 32, Y + 32);
End;

{ ---- procedures natives diverses ---- }

Function MenuProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var L : LongInt;
Begin
  MenuProc := 0;
  Case Msg Of
    WM_PAINT : Begin
                 MenuProc := DefWnd(W, Msg, Wp, Lp);
                 For L := 0 To PopN - 1 Do
                   If PopWin[L] = W Then DrawPopup(L);
               End;
    WM_ERASEBKGND : MenuProc := 1;
    WM_MOUSEACTIVATE : MenuProc := 3;
  Else
    MenuProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ ---- MDI (minimal) : CD +0 enfant actif, +4 menu Fenetre, +8 premier id ---- }

Const
  WM_MDIRESTORE = $223;
  WM_MDINEXT = $224; WM_MDIMAXIMIZE = $225; WM_MDITILE = $226; WM_MDICASCADE = $227;
  WM_MDIICONARRANGE = $228; WM_MDISETMENU = $230;
  WS_EX_MDICHILD = $40;

Procedure MdiActivate(Cl, C : LongInt);
Var Old : LongInt;
Begin
  Old := CD(Cl, 0);
  If Old = C Then Exit;
  SetCD(Cl, 0, C);
  If (Old > 0) And WUsed[Old] Then
  Begin
    Dummy := SendMsg(Old, WM_NCACTIVATE, 0, 0);
    Dummy := SendMsg(Old, WM_MDIACTIVATE, 0, MkLong(HW(C), HW(Old)));
  End;
  If (C > 0) And WUsed[C] Then
  Begin
    Unlink(C);
    LinkAt(C, Cl, True);
    MapDirty := True;
    InvalW(C, WCX1[C], WCY1[C], WCX2[C], WCY2[C], True);
    Dummy := SendMsg(C, WM_NCACTIVATE, 1, 0);
    Dummy := SendMsg(C, WM_MDIACTIVATE, 1, MkLong(HW(C), HW(Old)));
    If (FocusW = 0) Or (TopOf(FocusW) = TopOf(Cl)) Then SetFocusW(C);
  End;
End;

Procedure MdiIconTitle(Cl, C : LongInt);
Var T : String; Tw, Tx : LongInt;
Begin
  T := WText(C);
  If Length(T) > 13 Then T := Copy(T, 1, 12) + '.';
  Tw := TextW(T, False);
  Tx := WX1[C] + 16 - Tw Div 2;
  If CD(Cl, 0) = C Then Dummy := CText(Tx, WY2[C] + 2, T, SysC(COLOR_HIGHLIGHTTEXT), SysC(COLOR_HIGHLIGHT), False)
  Else Dummy := CText(Tx, WY2[C] + 2, T, SysC(COLOR_WINDOWTEXT), -1, False);
End;

Function MdiChildCount(Cl : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  C := WChild[Cl];
  While C <> 0 Do
  Begin
    Inc(N);
    C := WNext[C];
  End;
  MdiChildCount := N;
End;

Function MdiProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var A, C, N, X, Y, Cx, Cy, K, Mk, St : LongInt;
Begin
  MdiProc := 0;
  Case Msg Of
    WM_CREATE : Begin
                  A := Lin(RdL(Lin(Lp)));
                  If A <> 0 Then
                  Begin
                    SetCD(W, 4, RdW(A));
                    SetCD(W, 8, RdW(A + 2));
                  End;
                End;
    WM_MDICREATE :
      Begin
        A := Lin(Lp);
        N := MdiChildCount(W);
        X := S16(RdW(A + 10)); Y := S16(RdW(A + 12)); Cx := S16(RdW(A + 14)); Cy := S16(RdW(A + 16));
        If X = -32768 Then
        Begin
          X := (N Mod 8) * 20; Y := (N Mod 8) * 20;
        End;
        If Cx = -32768 Then
        Begin
          Cx := (WCX2[W] - WCX1[W]) * 3 Div 4; Cy := (WCY2[W] - WCY1[W]) * 3 Div 4;
        End;
        St := RdL(A + 18) Or WS_CHILD Or WS_CLIPSIBLINGS Or WS_CAPTION Or WS_SYSMENU Or WS_THICKFRAME Or WS_MINIMIZEBOX Or WS_MAXIMIZEBOX Or WS_VISIBLE;
        C := CreateWin(WS_EX_MDICHILD, RdL(A), RdL(A + 4), St, X, Y, Cx, Cy, HW(W), CD(W, 8) + N, RdW(A + 8), Lp);
        If C <> 0 Then MdiActivate(W, C);
        MdiProc := HW(C);
      End;
    WM_MDIDESTROY : Begin
                      C := WOf(Wp);
                      If (C > 0) And (WParent[C] = W) Then
                      Begin
                        DestroyWin(C);
                        If CD(W, 0) = C Then
                        Begin
                          SetCD(W, 0, 0);
                          If WChild[W] <> 0 Then MdiActivate(W, WChild[W]);
                        End;
                      End;
                    End;
    WM_MDIACTIVATE : MdiActivate(W, WOf(Wp));
    WM_MDIRESTORE : If WOf(Wp) > 0 Then ShowWin(WOf(Wp), 9);
    WM_MDIMAXIMIZE : If WOf(Wp) > 0 Then ShowWin(WOf(Wp), 3);
    WM_MDINEXT : Begin
                   C := WChild[W];
                   K := 0;
                   While C <> 0 Do
                   Begin
                     K := C;
                     C := WNext[C];
                   End;
                   If (K <> 0) And (K <> CD(W, 0)) Then MdiActivate(W, K);
                 End;
    WM_MDIGETACTIVE : Begin
                        C := CD(W, 0);
                        If (C > 0) And WUsed[C] Then MdiProc := MkLong(HW(C), Ord((WStyle[C] And WS_MAXIMIZE) <> 0))
                        Else MdiProc := 0;
                      End;
    WM_MDISETMENU : MdiProc := 0;
    WM_MDICASCADE, WM_MDITILE, WM_MDIICONARRANGE :
      Begin
        N := MdiChildCount(W);
        If N = 0 Then Exit;
        C := WChild[W];
        K := N - 1;
        Cx := WCX2[W] - WCX1[W]; Cy := WCY2[W] - WCY1[W];
        While C <> 0 Do
        Begin
          If (WStyle[C] And WS_MINIMIZE) = 0 Then
          Begin
            If Msg = WM_MDITILE Then
              MoveWin(C, WCX1[W], WCY1[W] + K * Cy Div N, WCX2[W], WCY1[W] + (K + 1) * Cy Div N, True)
            Else If Msg = WM_MDICASCADE Then
              MoveWin(C, WCX1[W] + K * 20, WCY1[W] + K * 20, WCX1[W] + K * 20 + Cx * 3 Div 4, WCY1[W] + K * 20 + Cy * 3 Div 4, True);
          End;
          Dec(K);
          C := WNext[C];
        End;
        Mk := 0;
      End;
    WM_SIZE : MdiProc := DefWnd(W, Msg, Wp, Lp);
    WM_PAINT :
      Begin
        MdiProc := DefWnd(W, Msg, Wp, Lp);
        { titres des fenetres enfants reduites (sous leur icone) }
        If Not WVisible(W) Then Exit;
        MapCheck;
        ClipSet(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W]);
        C := WChild[W];
        While C <> 0 Do
        Begin
          If ((WStyle[C] And WS_MINIMIZE) <> 0) And ((WStyle[C] And WS_VISIBLE) <> 0) Then
            MdiIconTitle(W, C);
          C := WNext[C];
        End;
      End;
  Else
    MdiProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Function DesktopProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Begin
  { double clic sur le fond du bureau : liste des taches, comme Windows 3.1 }
  If (W = 1) And (Msg = WM_LBUTTONDBLCLK) Then HostReq := 3;
  DesktopProc := DefWnd(W, Msg, Wp, Lp);
End;

Function ProgmanProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function GroupProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function NotepadProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function ClockProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function CalcProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function TaquinProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;
Function FilemanProc(W, Msg, Wp, Lp : LongInt) : LongInt; Forward;

Function NativeProcCall(K, W, Msg, Wp, Lp : LongInt) : LongInt;
Begin
  NativeProcCall := 0;
  If (W <= 0) Or (W > MaxWin) Or Not WUsed[W] Then Exit;
  Wp := Wp And $FFFF;
  Case K Of
    NP_BUTTON : NativeProcCall := ButtonProc(W, Msg, Wp, Lp);
    NP_EDIT : NativeProcCall := EditProc(W, Msg, Wp, Lp);
    NP_STATIC : NativeProcCall := StaticProc(W, Msg, Wp, Lp);
    NP_LISTBOX, NP_COMBOLBOX : NativeProcCall := ListProc(W, Msg, Wp, Lp);
    NP_SCROLLBAR : NativeProcCall := ScrollProc(W, Msg, Wp, Lp);
    NP_COMBOBOX : NativeProcCall := ComboProc(W, Msg, Wp, Lp);
    NP_DIALOG : NativeProcCall := DialogProc(W, Msg, Wp, Lp);
    NP_MDICLIENT : NativeProcCall := MdiProc(W, Msg, Wp, Lp);
    NP_MENU : NativeProcCall := MenuProc(W, Msg, Wp, Lp);
    NP_DESKTOP : NativeProcCall := DesktopProc(W, Msg, Wp, Lp);
    NP_PROGMAN : NativeProcCall := ProgmanProc(W, Msg, Wp, Lp);
    NP_PMGROUP : NativeProcCall := GroupProc(W, Msg, Wp, Lp);
    NP_NOTEPAD : NativeProcCall := NotepadProc(W, Msg, Wp, Lp);
    NP_CLOCK : NativeProcCall := ClockProc(W, Msg, Wp, Lp);
    NP_CALC : NativeProcCall := CalcProc(W, Msg, Wp, Lp);
    NP_TAQUIN : NativeProcCall := TaquinProc(W, Msg, Wp, Lp);
    NP_FILEMAN : NativeProcCall := FilemanProc(W, Msg, Wp, Lp);
  Else
    NativeProcCall := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure FreeCtlData(W : LongInt);
Var N, I, P : LongInt;
Begin
  If WCD[W] = 0 Then Exit;
  If (WCtl[W] = NP_LISTBOX) Or (WCtl[W] = NP_COMBOLBOX) Then
  Begin
    N := LbN(W);
    For I := 0 To N - 1 Do
    Begin
      P := RdL(LbItemA(W, I));
      If P <> 0 Then FreeMem(Pointer(P), RdB(P) + 1);
    End;
    If CD(W, 0) <> 0 Then FreeMem(Pointer(CD(W, 0)), CD(W, 8) * 12);
  End;
  FreeMem(Pointer(WCD[W]), 64);
  WCD[W] := 0;
End;

Var
  DlgClsIdx : LongInt;

Function DlgClassFp : LongInt;
Begin
  DlgClassFp := XStr('#32770');
End;

{ enregistrer les classes natives et preparer leurs souches }
Procedure NativeInit;
Var K : LongInt;
Begin
  For K := 0 To NNative - 1 Do
  Begin
    ThunkWrite(NativeBase + K, NativeBase + K, 10);
    NativeFp[K] := (ThunkSel Shl 16) Or ((NativeBase + K) * 16);
  End;
  K := AddClass('BUTTON', CS_GLOBALCLASS Or CS_DBLCLKS Or CS_PARENTDC, NativeFp[NP_BUTTON], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('EDIT', CS_GLOBALCLASS Or CS_DBLCLKS Or CS_PARENTDC, NativeFp[NP_EDIT], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('STATIC', CS_GLOBALCLASS Or CS_PARENTDC, NativeFp[NP_STATIC], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('LISTBOX', CS_GLOBALCLASS Or CS_DBLCLKS Or CS_PARENTDC, NativeFp[NP_LISTBOX], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('SCROLLBAR', CS_GLOBALCLASS Or CS_DBLCLKS Or CS_PARENTDC, NativeFp[NP_SCROLLBAR], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('COMBOBOX', CS_GLOBALCLASS Or CS_DBLCLKS Or CS_PARENTDC, NativeFp[NP_COMBOBOX], 0, 0, 0, 0, 0, 0, 0, True);
  DlgClsIdx := AddClass('#32770', CS_GLOBALCLASS Or CS_SAVEBITS, NativeFp[NP_DIALOG], 0, 30, 0, 0, 0, SysBrush(COLOR_WINDOW), 0, True);
  K := AddClass('MDICLIENT', CS_GLOBALCLASS, NativeFp[NP_MDICLIENT], 0, 0, 0, 0, 0, SysBrush(COLOR_APPWORKSPACE), 0, True);
  MenuCls := AddClass('#32768', CS_GLOBALCLASS Or CS_SAVEBITS, NativeFp[NP_MENU], 0, 0, 0, 0, 0, 0, 0, True);
  K := AddClass('COMBOLBOX', CS_GLOBALCLASS Or CS_SAVEBITS, NativeFp[NP_COMBOLBOX], 0, 0, 0, 0, 0, SysBrush(COLOR_WINDOW), 0, True);
  K := AddClass('#32769', CS_GLOBALCLASS Or CS_DBLCLKS, NativeFp[NP_DESKTOP], 0, 0, 0, 0, 0, 0, 0, True);
End;

{ ==================================================================== }
{ Partie 8 - Interface de programmation Win16 : KERNEL                  }
{ ==================================================================== }

{ Les arguments d'une fonction PASCAL sont empiles de gauche a droite :
  le premier est a l'adresse la plus haute, le dernier a l'adresse la
  plus basse. AP part du debut de la zone des arguments (le dernier
  argument) et monte : AW / AI / AL lisent les arguments du dernier au
  premier. }

Var
  AP, RF : LongInt;          { curseur des arguments ; cadre de l'appel }
  WinDir, SysDir : String[63];

Function AW : LongInt;
Begin
  AW := RdW(AP);
  AP := AP + 2;
End;

Function AI : LongInt;
Begin
  AI := S16(RdW(AP));
  AP := AP + 2;
End;

Function AL : LongInt;
Begin
  AL := RdL(AP);
  AP := AP + 4;
End;

Procedure Ret(V : LongInt);
Begin
  SetAX(RF, V And $FFFF);
  SetDX(RF, (V Shr 16) And $FFFF);
End;

{ copie de chaines ASCIIZ (longueur quelconque) }
Function ZLen(FP : LongInt) : LongInt;
Begin
  If Lin(FP) = 0 Then ZLen := 0 Else ZLen := StrLenZ(Lin(FP));
End;

Procedure ZCopy(Dst, Src, Max : LongInt);
Var A, B, N : LongInt;
Begin
  A := Lin(Dst); B := Lin(Src);
  If (A = 0) Or (Max <= 0) Then Exit;
  N := 0;
  If B <> 0 Then
    While (N < Max - 1) And (RdB(B + N) <> 0) Do
    Begin
      WrB(A + N, RdB(B + N));
      Inc(N);
    End;
  WrB(A + N, 0);
End;

Procedure RetStr(Buf, Max : LongInt; S : String);
Begin
  PutZ(Lin(Buf), S, Max);
  If Max <= 0 Then Ret(0) Else Ret(Min(Length(S), Max - 1));
End;

{ ---- fichiers .INI ---- }

Function IniPath(F : String) : String;
Begin
  If Pos('\', F) = 0 Then
  Begin
    If Pos(':', F) = 0 Then F := WinDir + '\' + F;
  End;
  IniPath := FullPath(F);
End;

Var
  IniBuf, IniLen, IniCap : LongInt;
  IniName : String[79];

Procedure IniLoad(F : String);
Var P, Sz : LongInt;
Begin
  F := UpStr(IniPath(F));
  If IniBuf = 0 Then
  Begin
    IniCap := 65536;
    GetMem(Pointer(IniBuf), IniCap);
  End;
  IniName := F;
  IniLen := 0;
  P := ReadFileAll(F, Sz);
  If P <> 0 Then
  Begin
    If Sz > IniCap - 512 Then Sz := IniCap - 512;
    MemCopy(P, IniBuf, Sz);
    FreeMem(Pointer(P), Sz + 16);
    IniLen := Sz;
  End;
End;

Procedure IniSave;
Var H, Act, Got : LongInt;
Begin
  If DosOpen(Z(IniName), LongInt(@H), LongInt(@Act), 0, 0, $12, $42, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, IniBuf, IniLen, LongInt(@Got));
  Dummy := DosClose(H);
End;

{ ligne a la position P ; avance P }
Function IniLine(Var P : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While P < IniLen Do
  Begin
    C := RdB(IniBuf + P);
    Inc(P);
    If C = 10 Then Break;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  End;
  IniLine := S;
End;

Function IsSect(S : String; Var N : String) : Boolean;
Var I : LongInt;
Begin
  S := Trim(S);
  IsSect := False;
  If (Length(S) > 1) And (S[1] = '[') Then
  Begin
    I := Pos(']', S);
    If I = 0 Then I := Length(S) + 1;
    N := UpStr(Trim(Copy(S, 2, I - 2)));
    IsSect := True;
  End;
End;

{ cherche Sec/Key ; rend la valeur ; Ls/Le : debut et fin de la ligne,
  SecEnd : fin de la section (ou -1) }
Function IniFind(Sec, Key : String; Var Found : Boolean; Var Ls, Le, SecEnd : LongInt) : String;
Var P, Q, I : LongInt; S, N : String; InSec : Boolean;
Begin
  IniFind := '';
  Found := False; Ls := -1; Le := -1; SecEnd := -1;
  Sec := UpStr(Sec); Key := UpStr(Key);
  P := 0; InSec := False;
  While P < IniLen Do
  Begin
    Q := P;
    S := IniLine(P);
    If IsSect(S, N) Then
    Begin
      If InSec Then Exit;
      InSec := N = Sec;
      If InSec Then SecEnd := P;
    End
    Else If InSec Then
    Begin
      If Trim(S) <> '' Then SecEnd := P;
      I := Pos('=', S);
      If (I > 0) And (UpStr(Trim(Copy(S, 1, I - 1))) = Key) And (Copy(Trim(S), 1, 1) <> ';') Then
      Begin
        Found := True; Ls := Q; Le := P;
        IniFind := Trim(Copy(S, I + 1, 255));
        Exit;
      End;
    End;
  End;
End;

Function IniGet(F, Sec, Key, Def : String) : String;
Var Fd : Boolean; A, B, C : LongInt; S : String;
Begin
  IniLoad(F);
  S := IniFind(Sec, Key, Fd, A, B, C);
  If Not Fd Then S := Def;
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then S := Copy(S, 2, Length(S) - 2);
  IniGet := S;
End;

Procedure IniReplace(A, B : LongInt; S : String);
Var D, I : LongInt;
Begin
  D := Length(S) - (B - A);
  If IniLen + D > IniCap - 16 Then Exit;
  If D > 0 Then
  Begin
    For I := IniLen - 1 Downto B Do WrB(IniBuf + I + D, RdB(IniBuf + I));
  End
  Else If D < 0 Then
  Begin
    For I := B To IniLen - 1 Do WrB(IniBuf + I + D, RdB(IniBuf + I));
  End;
  For I := 1 To Length(S) Do WrB(IniBuf + A + I - 1, Ord(S[I]));
  IniLen := IniLen + D;
End;

{ Key = '' : effacer la section ; Del : effacer la cle }
Procedure IniPut(F, Sec, Key, Val : String; DelKey, DelSec : Boolean);
Var Fd : Boolean; A, B, C, P, Q : LongInt; S, N : String; InSec : Boolean;
Begin
  IniLoad(F);
  If DelSec Then
  Begin
    P := 0; A := -1; B := -1;
    While P < IniLen Do
    Begin
      Q := P;
      S := IniLine(P);
      If IsSect(S, N) Then
      Begin
        If A >= 0 Then
        Begin
          B := Q;
          Break;
        End;
        If N = UpStr(Sec) Then A := Q;
      End;
    End;
    If A >= 0 Then
    Begin
      If B < 0 Then B := IniLen;
      IniReplace(A, B, '');
      IniSave;
    End;
    Exit;
  End;
  S := IniFind(Sec, Key, Fd, A, B, C);
  If Fd Then
  Begin
    If DelKey Then IniReplace(A, B, '') Else IniReplace(A, B, Key + '=' + Val + #13#10);
  End
  Else If Not DelKey Then
  Begin
    If C >= 0 Then IniReplace(C, C, Key + '=' + Val + #13#10)
    Else
    Begin
      S := '';
      If (IniLen > 0) And (RdB(IniBuf + IniLen - 1) <> 10) Then S := #13#10;
      IniReplace(IniLen, IniLen, S + '[' + Sec + ']' + #13#10 + Key + '=' + Val + #13#10);
    End;
  End;
  IniSave;
End;

{ liste des cles d'une section (Sec <> '') ou des sections, separees par NUL }
Function IniList(F, Sec : String; Buf, Max : LongInt) : LongInt;
Var P, N, I, A : LongInt; S, Nm : String; InSec : Boolean;
Procedure Add(T : String);
Var K : LongInt;
Begin
  For K := 1 To Length(T) Do
    If N < Max - 2 Then
    Begin
      WrB(A + N, Ord(T[K]));
      Inc(N);
    End;
  If N < Max - 1 Then
  Begin
    WrB(A + N, 0);
    Inc(N);
  End;
End;
Begin
  IniList := 0;
  A := Lin(Buf);
  If (A = 0) Or (Max < 2) Then Exit;
  IniLoad(F);
  N := 0; P := 0; InSec := False;
  While P < IniLen Do
  Begin
    S := IniLine(P);
    If IsSect(S, Nm) Then
    Begin
      If Sec = '' Then Add(Trim(Copy(Trim(S), 2, Pos(']', Trim(S)) - 2)));
      InSec := Nm = UpStr(Sec);
    End
    Else If InSec And (Sec <> '') Then
    Begin
      I := Pos('=', S);
      If (I > 0) And (Copy(Trim(S), 1, 1) <> ';') Then Add(Trim(Copy(S, 1, I - 1)));
    End;
  End;
  WrB(A + N, 0);
  If N > 0 Then IniList := N - 1 Else IniList := 0;
End;

Procedure ProfString(F : String; App, Key, Def, Buf, Max : LongInt);
Var S : String;
Begin
  If App = 0 Then Ret(IniList(F, '', Buf, Max))
  Else If Key = 0 Then Ret(IniList(F, FarStr(App), Buf, Max))
  Else
  Begin
    S := IniGet(F, FarStr(App), FarStr(Key), FarStr(Def));
    RetStr(Buf, Max, S);
  End;
End;

Procedure ProfWrite(F : String; App, Key, Val : LongInt);
Begin
  If App = 0 Then
  Begin
    Ret(0);
    Exit;
  End;
  If Key = 0 Then IniPut(F, FarStr(App), '', '', False, True)
  Else If Val = 0 Then IniPut(F, FarStr(App), FarStr(Key), '', True, False)
  Else IniPut(F, FarStr(App), FarStr(Key), FarStr(Val), False, False);
  Ret(1);
End;

{ ---- atomes ---- }

Const
  MaxAtom = 192;

Var
  AtomS : Array[0..MaxAtom - 1] Of String[63];
  AtomRef : Array[0..MaxAtom - 1] Of LongInt;

Function AtomFind(S : String) : LongInt;
Var I : LongInt;
Begin
  AtomFind := 0;
  If (Length(S) > 1) And (S[1] = '#') Then
  Begin
    AtomFind := ValInt(Copy(S, 2, 10), 0);
    Exit;
  End;
  S := UpStr(S);
  For I := 0 To MaxAtom - 1 Do
    If (AtomRef[I] > 0) And (UpStr(AtomS[I]) = S) Then
    Begin
      AtomFind := $C000 + I;
      Exit;
    End;
End;

Function AtomAdd(S : String) : LongInt;
Var I : LongInt;
Begin
  I := AtomFind(S);
  AtomAdd := I;
  If I >= $C000 Then
  Begin
    Inc(AtomRef[I - $C000]);
    Exit;
  End;
  If I <> 0 Then Exit;
  For I := 0 To MaxAtom - 1 Do
    If AtomRef[I] = 0 Then
    Begin
      AtomS[I] := S;
      AtomRef[I] := 1;
      AtomAdd := $C000 + I;
      Exit;
    End;
End;

Function AtomArg(FP : LongInt) : String;
Begin
  If (FP Shr 16) = 0 Then AtomArg := '#' + IStr(FP And $FFFF) Else AtomArg := FarStr(FP);
End;

Function AtomName(A : LongInt) : String;
Begin
  AtomName := '';
  If (A >= $C000) And (A < $C000 + MaxAtom) Then
  Begin
    If AtomRef[A - $C000] > 0 Then AtomName := AtomS[A - $C000];
  End
  Else If A <> 0 Then AtomName := '#' + IStr(A);
End;

{ ---- taches : lancement ---- }

Function TaskThread(Arg : LongInt) : LongInt; Forward;

Function TaskOfTdb(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  TaskOfTdb := -1;
  For I := 0 To MaxTask - 1 Do
    If TkUsed[I] And ((TkTdb[I] = H) Or (TkInst[I] = H)) Then
    Begin
      TaskOfTdb := I;
      Exit;
    End;
End;

Function NewTaskSlot : LongInt;
Var I : LongInt;
Begin
  NewTaskSlot := -1;
  For I := 1 To MaxTask - 1 Do
    If Not TkUsed[I] Then
    Begin
      NewTaskSlot := I;
      Exit;
    End;
End;

Procedure TaskRecInit(T : LongInt);
Begin
  TkUsed[T] := True; TkStarted[T] := False; TkDying[T] := False; TkQuit[T] := False; TkKill[T] := False;
  TkMod[T] := -1; TkInst[T] := 0; TkPsp[T] := 0; TkEnv[T] := 0; TkTdb[T] := 0; TkTid[T] := 0;
  TkSS[T] := 0; TkSP[T] := 0; TkOuter[T] := 0; TkCmdShow[T] := 1; TkQuitCode[T] := 0;
  TkXTop[T] := 0; TkDta[T] := 0; TkExitCode[T] := 0; TkErrMode[T] := 0; TkCmd[T] := '';
  QHead[T] := 0; QTail[T] := 0; FindH[T] := 0;
  TkXSeg[T] := GAlloc(0, 16384, BK_DATA);
  TkTdb[T] := GAlloc(0, 256, BK_DATA);
  If TkTdb[T] <> 0 Then
  Begin
    WrW(SegLin(TkTdb[T], $FA), $4454);     { 'TD' }
  End;
End;

Function MakeEnv(Prog : String) : LongInt;
Var S, A, N : LongInt; T : String;
Procedure Put(X : String);
Var K : LongInt;
Begin
  For K := 1 To Length(X) Do
  Begin
    WrB(A + N, Ord(X[K]));
    Inc(N);
  End;
  WrB(A + N, 0);
  Inc(N);
End;
Begin
  S := GAlloc(0, 1024, BK_DATA);
  MakeEnv := S;
  If S = 0 Then Exit;
  A := SegLin(S, 0);
  N := 0;
  Put('PATH=' + WinDir + ';' + SysDir + ';C:\');
  Put('COMSPEC=C:\CMD.EXE');
  Put('TEMP=' + Copy(WinDir, 1, 2) + '\');
  Put('windir=' + WinDir);
  WrB(A + N, 0);
  Inc(N);
  WrW(A + N, 1);
  N := N + 2;
  T := UpStr(Prog);
  Put(T);
End;

Function MakePsp(Env : LongInt; Cmd : String) : LongInt;
Var S, A, I : LongInt;
Begin
  S := GAlloc(0, 256, BK_DATA);
  MakePsp := S;
  If S = 0 Then Exit;
  A := SegLin(S, 0);
  WrW(A, $20CD);
  WrW(A + 2, $A000);
  WrW(A + $2C, Env);
  If Length(Cmd) > 125 Then Cmd := Copy(Cmd, 1, 125);
  If (Cmd <> '') And (Cmd[1] <> ' ') Then Cmd := ' ' + Cmd;
  WrB(A + $80, Length(Cmd));
  For I := 1 To Length(Cmd) Do WrB(A + $80 + I, Ord(Cmd[I]));
  WrB(A + $81 + Length(Cmd), 13);
End;

{ chercher un programme : chemin donne, repertoire courant, WINOS2, C:\ }
Function FindProgram(N : String) : String;
Var S : String;
Begin
  FindProgram := '';
  If Pos('.', BaseName(N)) = 0 Then N := N + '.EXE';
  S := FullPath(N);
  If FileExistsZ(S) Then
  Begin
    FindProgram := S;
    Exit;
  End;
  If Pos('\', N) > 0 Then Exit;
  If FileExistsZ(WinDir + '\' + N) Then FindProgram := WinDir + '\' + N
  Else If FileExistsZ(SysDir + '\' + N) Then FindProgram := SysDir + '\' + N
  Else If FileExistsZ('C:\' + N) Then FindProgram := 'C:\' + N
  Else If FileExistsZ('D:\' + N) Then FindProgram := 'D:\' + N;
End;

{ demarrer un programme Windows ; rend hInstance (> 32) ou une erreur }
Function StartTask(CmdLine : String; Show : LongInt) : LongInt;
Var P, Args, Path : String; I, M, T, Tid, Rc, OldOwner : LongInt;
Begin
  StartTask := 2;
  CmdLine := Trim(CmdLine);
  If (CmdLine <> '') And (CmdLine[1] = '"') Then
  Begin
    I := Pos('"', Copy(CmdLine, 2, 255));
    If I = 0 Then I := Length(CmdLine);
    P := Copy(CmdLine, 2, I - 1);
    Args := Trim(Copy(CmdLine, I + 2, 255));
  End
  Else
  Begin
    I := Pos(' ', CmdLine);
    If I = 0 Then I := Length(CmdLine) + 1;
    P := Copy(CmdLine, 1, I - 1);
    Args := Trim(Copy(CmdLine, I + 1, 255));
  End;
  Path := FindProgram(P);
  If Path = '' Then
  Begin
    Log('Programme introuvable : ' + P);
    Exit;
  End;
  T := NewTaskSlot;
  If T < 0 Then
  Begin
    StartTask := 8;
    Exit;
  End;
  OldOwner := GCurOwner;
  GCurOwner := T;
  M := LoadModule16(Path, True);
  If M < 0 Then
  Begin
    GCurOwner := OldOwner;
    Log('Chargement impossible : ' + Path + ' ' + NeErr);
    If Pos('(NE)', NeErr) > 0 Then StartTask := 11 Else StartTask := 2;
    Exit;
  End;
  TaskRecInit(T);
  GCurOwner := OldOwner;
  TkMod[T] := M;
  ModTask[M] := T;
  TkInst[T] := ModDGroup[M];
  If TkInst[T] = 0 Then TkInst[T] := ModHandle[M];
  TkEnv[T] := MakeEnv(Path);
  TkPsp[T] := MakePsp(TkEnv[T], Args);
  TkCmd[T] := Args;
  TkDta[T] := (TkPsp[T] Shl 16) Or $80;
  TkCmdShow[T] := Show;
  Inc(TaskCount);
  Log('Tache ' + IStr(T) + ' : ' + Path);
  Tid := 0;
  Rc := DosCreateThread(LongInt(@Tid), LongInt(@TaskThread), T, 0, 262144);
  If Rc <> 0 Then
  Begin
    Log('DosCreateThread : ' + IStr(Rc));
    TkUsed[T] := False;
    Dec(TaskCount);
    UnloadModule(M);
    StartTask := 8;
    Exit;
  End;
  StartTask := TkInst[T];
End;

Function TaskThread(Arg : LongInt) : LongInt;
Var T, M, E, Sel, R : LongInt;
Begin
  T := Arg;
  TkTid[T] := KThreadId;
  Dummy := KTask(KT_MARK, 1, 0, 0);
  W16Lock(T);
  TkStarted[T] := True;
  M := TkMod[T];
  InitDlls(M);
  E := (NeW(M, $16) Shl 16) Or NeW(M, $14);
  R := 0;
  If ((E Shr 16) > 0) And ((E Shr 16) <= ModNSeg[M]) And Not TkDying[T] Then
  Begin
    Sel := MSegSel[ModSeg0[M] + (E Shr 16) - 1];
    TkSS[T] := ModDGroup[M];
    TkSP[T] := ModStackTop[M];
    CBX := NeW(M, $12); CCX := NeW(M, $10); CDI := TkInst[T]; CSI := 0; CES := TkPsp[T];
    R := Call16((Sel Shl 16) Or (E And $FFFF), TkInst[T], 0);
  End;
  TkExitCode[T] := R;
  Log('Fin de la tache ' + IStr(T) + ' (' + IStr(R And $FFFF) + ')');
  TaskCleanup(T);
  W16Unlock;
  TaskThread := 0;
End;

{ ---- KERNEL ---- }

Procedure OpenFileApi;
Var Name, Ofs, Style, A, H, Mode, Cr : LongInt; P : String;
Begin
  Style := AW; Ofs := AL; Name := AL;
  A := Lin(Ofs);
  P := FullPath(FarStr(Name));
  If (Style And $8000) <> 0 Then P := GetZ(A + 8);
  If A <> 0 Then
  Begin
    WrB(A, 136); WrB(A + 1, 1); WrW(A + 2, 0);
    PutZ(A + 8, UpStr(P), 128);
  End;
  If (Style And $100) <> 0 Then
  Begin
    Ret(0);
    Exit;
  End;
  If (Style And $200) <> 0 Then
  Begin
    If DosDelete(Z(P)) = 0 Then Ret(1)
    Else
    Begin
      If A <> 0 Then WrW(A + 2, 2);
      Ret(-1);
    End;
    Exit;
  End;
  Mode := Style And 3;
  Cr := 0;
  If (Style And $1000) <> 0 Then
  Begin
    Cr := 1;
    Mode := 2;
  End;
  H := DosOpenFile(P, Mode, Cr);
  If H < 0 Then
  Begin
    If A <> 0 Then WrW(A + 2, -H);
    Ret(-1);
    Exit;
  End;
  If (Style And $4000) <> 0 Then
  Begin
    Dummy := DosClose(OsH(H));
    DosHnd[H] := 0;
  End;
  Ret(H);
End;

Function LRead(H, Buf, N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  LRead := -1;
  If (OsH(H) < 0) Or (Lin(Buf) = 0) Then Exit;
  Got := 0;
  If DosRead(OsH(H), Lin(Buf), N, LongInt(@Got)) <> 0 Then Exit;
  LRead := Got;
End;

Function LWrite(H, Buf, N : LongInt) : LongInt;
Var Got, P : LongInt;
Begin
  LWrite := -1;
  If OsH(H) < 0 Then Exit;
  If N = 0 Then
  Begin
    P := 0;
    Dummy := DosSetFilePtr(OsH(H), 0, 1, LongInt(@P));
    Dummy := DosSetFileSize(OsH(H), P);
    LWrite := 0;
    Exit;
  End;
  If Lin(Buf) = 0 Then Exit;
  Got := 0;
  If DosWrite(OsH(H), Lin(Buf), N, LongInt(@Got)) <> 0 Then Exit;
  LWrite := Got;
End;

Function ResHandle(R : LongInt) : LongInt;
Begin
  ResHandle := R;
End;

Procedure KernelApi(O : LongInt);
Var A, B, C, D, E, T, M, S, I, N : LongInt; St : String;
Begin
  Case O Of
    1 : Begin                                                   { FatalExit }
          A := AI;
          AppError(CurT, 'Le programme a demand'#130' son arr'#136't (FatalExit ' + IStr(A) + ').');
        End;
    3 : Ret($05000A03);                                         { GetVersion }
    4 : Begin                                                   { LocalInit }
          C := AW; B := AW; A := AW;
          If A = 0 Then A := RgDS(RF);
          M := ModOfHandle(A);
          If (B = 0) And (M >= 0) Then B := ModStackTop[M];
          If C = 0 Then C := SelLimit[(A Shr 3) And $1FFF];
          Ret(LInit(A, B, C));
        End;
    5 : Begin B := AW; A := AW; Ret(LAlloc(RgDS(RF), A, B)); End;           { LocalAlloc }
    6 : Begin C := AW; B := AW; A := AW; Ret(LReAlloc(RgDS(RF), A, B, C)); End;
    7 : Begin A := AW; If LFree(RgDS(RF), A) = 0 Then Ret(0) Else Ret(A); End;
    8 : Ret(AW);                                                { LocalLock }
    9 : Begin A := AW; Ret(0); End;                             { LocalUnlock }
    10 : Ret(LSize(RgDS(RF), AW));                              { LocalSize }
    11 : Ret(AW);                                               { LocalHandle }
    12 : Begin A := AW; Ret(0); End;                            { LocalFlags }
    13 : Begin A := AW; Ret(LFreeSpace(RgDS(RF))); End;         { LocalCompact }
    14 : Begin A := AL; Ret(0); End;
    15 : Begin                                                  { GlobalAlloc }
           B := AL; A := AW;
           Ret(GAlloc(A, B, BK_DATA));
         End;
    16 : Begin C := AW; B := AL; A := AW;                       { GlobalReAlloc }
           If (C And 2) <> 0 Then Ret(A) Else Ret(GReAlloc(A, B, C));
         End;
    17 : Begin A := AW; GFree(A); Ret(0); End;                  { GlobalFree }
    18 : Begin A := AW; If BlkOfSel(A) >= 0 Then Ret(A Shl 16) Else Ret(0); End;  { GlobalLock }
    19 : Begin A := AW; Ret(0); End;
    20 : Ret(GSize(AW));
    21 : Begin A := AW; Ret((A Shl 16) Or A); End;              { GlobalHandle }
    22 : Begin A := AW; Ret(0); End;
    23 : Ret(AW);                                               { LockSegment }
    24 : Ret(AW);
    25 : Begin A := AL; Ret(ArenaSize - ArenaUsed); End;        { GlobalCompact }
    26, 31, 32, 34, 38, 39, 40, 41, 42, 94, 98, 106, 112, 116, 120, 124, 125, 126, 139, 140, 154, 156,
    160, 163, 164, 191, 192, 197, 198, 202, 203, 204, 205, 315, 319, 324, 325, 328, 343, 355, 356 :
      Ret(0);
    28 : Ret(0);
    29, 117 : Begin TaskYield(1); Ret(0); End;                  { Yield }
    30 : Begin A := AW; TaskYield(1); Ret(0); End;              { WaitEvent }
    33 : Begin A := AW; Ret(0); End;
    35 : Begin A := AW; Ret(TkTdb[CurT]); End;                  { GetTaskQueue }
    36 : Ret(TkTdb[CurT]);                                      { GetCurrentTask }
    37 : Ret(TkPsp[CurT]);                                      { GetCurrentPDB }
    45 : Begin                                                  { LoadModule }
           B := AL; A := AL;
           St := FarStr(A);
           C := Lin(B);
           If C <> 0 Then
           Begin
             D := Lin(RdL(C + 2));
             If D <> 0 Then St := St + ' ' + Copy(GetZ(D + 1), 1, RdB(D));
           End;
           Ret(StartTask(St, 1));
         End;
    46, 96 : Begin                                              { FreeModule, FreeLibrary }
               A := AW;
               M := ModOfHandle(A);
               If (M >= 0) And ModDll[M] And (ModBuiltin[M] < 0) Then UnloadModule(M);
               Ret(1);
             End;
    47 : Begin                                                  { GetModuleHandle }
           A := AL;
           If (A Shr 16) = 0 Then M := ModOfHandle(A And $FFFF)
           Else
           Begin
             St := UpStr(NoExt(BaseName(FarStr(A))));
             M := FindModule(St);
             If M < 0 Then
               For I := 0 To MaxMod - 1 Do
                 If (M < 0) And ModUsed[I] And (ModName[I] = St) Then M := I;
           End;
           If M >= 0 Then Ret(ModHandle[M]) Else Ret(0);
         End;
    48 : Begin                                                  { GetModuleUsage }
           M := ModOfHandle(AW);
           If M >= 0 Then Ret(ModRef[M]) Else Ret(0);
         End;
    49 : Begin                                                  { GetModuleFileName }
           C := AW; B := AL; A := AW;
           M := ModOfHandle(A);
           If (M < 0) And (CurT >= 0) Then M := TkMod[CurT];
           If M >= 0 Then RetStr(B, C, UpStr(ModPath[M])) Else Ret(0);
         End;
    50 : Begin                                                  { GetProcAddress }
           B := AL; A := AW;
           M := ModOfHandle(A);
           If M < 0 Then
           Begin
             Ret(0);
             Exit;
           End;
           If (B Shr 16) = 0 Then Ret(ProcAddr(M, '', B And $FFFF))
           Else Ret(ProcAddr(M, FarStr(B), 0));
         End;
    51 : Begin B := AW; A := AL; Ret(A); End;                   { MakeProcInstance }
    52 : Begin A := AL; Ret(0); End;
    54 : Begin                                                  { GetInstanceData }
           C := AW; B := AW; A := AW;
           If (SegLin(A, B) <> 0) And (SegLin(RgDS(RF), B) <> 0) Then MemCopy(SegLin(A, B), SegLin(RgDS(RF), B), C);
           Ret(C);
         End;
    55 : Begin                                                  { Catch }
           A := Lin(AL);
           If A <> 0 Then
           Begin
             D := RdW(RF + 52);
             E := SegLin(RdW(RF + 56), D + 4);
             WrW(A, RdW(E)); WrW(A + 2, RdW(E + 2));
             WrW(A + 4, D + 12);
             WrW(A + 6, RdW(RF + 8)); WrW(A + 8, RdW(RF + 4)); WrW(A + 10, RdW(RF));
             WrW(A + 12, RgDS(RF)); WrW(A + 14, RdW(RF + 56));
           End;
           Ret(0);
         End;
    56 : Begin                                                  { Throw }
           B := AW; A := Lin(AL);
           If A <> 0 Then
           Begin
             WrL(RF + 40, RdW(A)); WrL(RF + 44, RdW(A + 2));
             WrL(RF + 52, (RdW(A + 4) - 4) And $FFFF);
             WrL(RF + 56, RdW(A + 14));
             WrL(RF + 8, RdW(A + 6)); WrL(RF + 4, RdW(A + 8)); WrL(RF, RdW(A + 10));
             SetDS(RF, RdW(A + 12));
             TkSS[CurT] := RdW(A + 14); TkSP[CurT] := RdW(A + 4) - 4;
           End;
           Ret(B);
         End;
    57 : Begin C := AI; B := AL; A := AL; Ret(ValInt(IniGet('WIN.INI', FarStr(A), FarStr(B), ''), C)); End;
    58 : Begin E := AW; D := AL; C := AL; B := AL; A := AL; ProfString('WIN.INI', A, B, C, D, E); End;
    59 : Begin C := AL; B := AL; A := AL; ProfWrite('WIN.INI', A, B, C); End;
    127 : Begin St := FarStr(AL); C := AI; B := AL; A := AL; Ret(ValInt(IniGet(St, FarStr(A), FarStr(B), ''), C)); End;
    128 : Begin St := FarStr(AL); E := AW; D := AL; C := AL; B := AL; A := AL; ProfString(St, A, B, C, D, E); End;
    129 : Begin St := FarStr(AL); C := AL; B := AL; A := AL; ProfWrite(St, A, B, C); End;
    60 : Begin                                                  { FindResource }
           C := AL; B := AL; A := AW;
           M := ModOfHandle(A);
           If M < 0 Then Ret(0) Else Ret(FindRes(M, B, C));
         End;
    61 : Begin                                                  { LoadResource }
           B := AW; A := AW;
           If (B <= 0) Or (B > MaxRes) Or (ResAddr[B - 1] = 0) Then
           Begin
             Ret(0);
             Exit;
           End;
           S := GAlloc(0, ResLen[B - 1] + 2, BK_DATA);
           If S <> 0 Then MemCopy(ResAddr[B - 1], SegLin(S, 0), ResLen[B - 1]);
           Ret(S);
         End;
    62 : Begin A := AW; If A <> 0 Then Ret(A Shl 16) Else Ret(0); End;      { LockResource }
    63 : Begin A := AW; GFree(A); Ret(0); End;
    64 : Begin B := AW; A := AW; Ret(-1); End;
    65 : Begin                                                  { SizeofResource }
           B := AW; A := AW;
           If (B > 0) And (B <= MaxRes) Then Ret(ResLen[B - 1]) Else Ret(0);
         End;
    66 : Begin C := AW; B := AW; A := AW; Ret(GAlloc(0, C, BK_DATA)); End;
    67 : Begin C := AL; B := AL; A := AW; Ret(0); End;
    68 : Begin A := AW; Ret(1); End;
    69 : Ret(AtomFind(AtomArg(AL)));
    70 : Ret(AtomAdd(AtomArg(AL)));
    71 : Begin                                                  { DeleteAtom }
           A := AW;
           If (A >= $C000) And (A < $C000 + MaxAtom) And (AtomRef[A - $C000] > 0) Then Dec(AtomRef[A - $C000]);
           Ret(0);
         End;
    72 : Begin C := AW; B := AL; A := AW; RetStr(B, C, AtomName(A)); End;
    73 : Begin A := AW; Ret(0); End;
    74 : OpenFileApi;
    81 : Begin                                                  { _lclose }
           A := AW;
           If OsH(A) >= 0 Then
           Begin
             Dummy := DosClose(OsH(A));
             DosHnd[A] := 0;
             Ret(0);
           End
           Else Ret(-1);
         End;
    82 : Begin C := AW; B := AL; A := AW; Ret(LRead(A, B, C)); End;
    349 : Begin C := AL; B := AL; A := AW; Ret(LRead(A, B, C)); End;
    86 : Begin C := AW; B := AL; A := AW; Ret(LWrite(A, B, C)); End;
    350 : Begin C := AL; B := AL; A := AW; Ret(LWrite(A, B, C)); End;
    83 : Begin B := AW; A := AL;                                { _lcreat }
           A := DosOpenFile(FarStr(A), 2, 1);
           If A < 0 Then Ret(-1) Else Ret(A);
         End;
    84 : Begin                                                  { _llseek }
           C := AW; B := AL; A := AW;
           D := 0;
           If (OsH(A) < 0) Or (DosSetFilePtr(OsH(A), B, C, LongInt(@D)) <> 0) Then Ret(-1) Else Ret(D);
         End;
    85 : Begin B := AW; A := AL;                                { _lopen }
           A := DosOpenFile(FarStr(A), B And 3, 0);
           If A < 0 Then Ret(-1) Else Ret(A);
         End;
    88 : Begin B := AL; A := AL; ZCopy(A, B, 65535); Ret(A); End;          { lstrcpy }
    89 : Begin B := AL; A := AL; ZCopy(A + ZLen(A), B, 65535); Ret(A); End;
    90 : Ret(ZLen(AL));
    353 : Begin C := AI; B := AL; A := AL; ZCopy(A, B, C); Ret(A); End;    { lstrcpyn }
    91 : Begin                                                  { InitTask }
           T := CurT;
           M := TkMod[T];
           If M >= 0 Then
           Begin
             A := TkInst[T];
             If (LHeap(A) = 0) And (NeW(M, $10) > 0) Then
               Dummy := LInit(A, ModStackTop[M] + 2, SelLimit[(A Shr 3) And $1FFF]);
             D := SegLin(A, 0);
             If D <> 0 Then
             Begin
               { pStackTop (bas de la pile + 150, comme Windows), pStackMin, pStackBottom }
               WrW(D + $0A, Max(ModStackTop[M] - NeW(M, $12), 0) + 150);
               WrW(D + $0C, ModStackTop[M]);
               WrW(D + $0E, ModStackTop[M]);
             End;
           End;
           { CX : limite de la pile (le C la retient comme plus petit SP) }
           SetAX(RF, 1); SetBX(RF, $81); SetCX(RF, Max(ModStackTop[M] - NeW(M, $12), 0) + 150); SetDX(RF, TkCmdShow[T]);
           SetSI(RF, 0); SetDI(RF, TkInst[T]); SetES(RF, TkPsp[T]);
         End;
    92 : Begin A := AW; Ret(Ord('C') Or $8000); End;            { GetTempDrive }
    93 : Begin A := AL; Ret(A Shr 16); End;                     { GetCodeHandle }
    95 : Begin                                                  { LoadLibrary }
           A := AL;
           St := FarStr(A);
           M := FindModule(UpStr(NoExt(BaseName(St))));
           If M >= 0 Then
           Begin
             Inc(ModRef[M]);
             If ModDGroup[M] <> 0 Then Ret(ModDGroup[M]) Else Ret(ModHandle[M]);
             Exit;
           End;
           If Pos('.', BaseName(St)) = 0 Then St := St + '.DLL';
           T := CurT;
           St := FindDllFile(St, DirName(ModPath[TkMod[T]]));
           If St = '' Then
           Begin
             Ret(2);
             Exit;
           End;
           M := LoadModule16(St, False);
           If M < 0 Then
           Begin
             Ret(2);
             Exit;
           End;
           InitDlls(M);
           If ModDGroup[M] <> 0 Then Ret(ModDGroup[M]) Else Ret(ModHandle[M]);
         End;
    97 : Begin                                                  { GetTempFileName }
           D := AL; C := AW; B := AL; A := AW;
           If C = 0 Then C := (KTicks And $FFFF) Or 1;
           St := 'C:\~' + Copy(UpStr(FarStr(B)), 1, 3) + HexN(C, 4) + '.TMP';
           PutZ(Lin(D), St, 144);
           Ret(C);
         End;
    99 : Ret(0);
    102 : Begin                                                 { DOS3Call }
            DosGate := True;
            Int21(RF);
          End;
    105 : Begin A := AW; Ret($030A); End;                        { GetExeVersion }
    107 : Begin A := AW; Ret(TkErrMode[CurT]); TkErrMode[CurT] := A; End;
    111 : Begin A := AW; Ret(A Shl 16); End;
    115 : Log('Debug : ' + FarStr(AL));
    118, 119 : Ret(0);
    121 : Begin A := AW; Ret(0); End;
    122 : Begin A := AW; Ret(0); End;
    131 : Ret(TkEnv[CurT] Shl 16);                               { GetDOSEnvironment }
    132 : Ret($0429);                                            { GetWinFlags }
    134 : Begin B := AW; A := AL; RetStr(A, B, WinDir); End;     { GetWindowsDirectory }
    135 : Begin B := AW; A := AL; RetStr(A, B, SysDir); End;     { GetSystemDirectory }
    136 : Begin                                                   { GetDriveType }
            A := AW;
            D := 0; E := 0;
            Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@E));
            If (A > 25) Or ((E And (1 Shl A)) = 0) Then Ret(0)
            Else If A < 2 Then Ret(2)
            Else Ret(3);
          End;
    137 : Begin                                                   { FatalAppExit }
            B := AL; A := AW;
            AppError(CurT, FarStr(B));
          End;
    138 : Begin A := AW; Ret(MkLong(LFreeSpace(RgDS(RF)), 65535)); End;
    150 : Begin A := AW; TaskYield(1); Ret(0); End;
    152 : Ret(TaskCount);
    155 : Begin A := AW; T := TaskOfTdb(A); If T >= 0 Then Ret(TkInst[T]) Else Ret(0); End;
    157 : Ret(TkPsp[CurT]);
    158 : Begin A := AW; Ret(0); End;
    161 : Begin A := AW; Ret(LFreeSpace(RgDS(RF))); End;
    162 : Begin A := AW; Ret(65535); End;
    166 : Begin                                                   { WinExec }
            B := AW; A := AL;
            T := CurT;
            C := StartTask(FarStr(A), B);
            If C > 32 Then
            Begin
              TaskYield(10);
            End;
            Ret(C);
          End;
    167 : Ret($030A);
    169 : Begin A := AW; Ret(ArenaSize - ArenaUsed); End;         { GetFreeSpace }
    170 : Ret(AliasSel(AW, $F2));
    171 : Ret(AliasSel(AW, $FA));
    172 : Ret(AliasSel(AW, $F2));
    175 : Begin                                                   { AllocSelector }
            A := AW;
            S := NewSels(1);
            If (S <> 0) And (A <> 0) And (SelBase[(A Shr 3) And $1FFF] <> 0) Then
              SelDesc(S, SelBase[(A Shr 3) And $1FFF], SelLimit[(A Shr 3) And $1FFF], SelAcc[(A Shr 3) And $1FFF]);
            Ret(S);
          End;
    176 : Begin A := AW; FreeSels(A, 1); Ret(0); End;
    177 : Begin                                                   { PrestoChangoSelector }
            B := AW; A := AW;
            I := (A Shr 3) And $1FFF;
            C := SelAcc[I];
            If (C And 8) <> 0 Then C := $F2 Else C := $FA;
            SelDesc(B, SelBase[I], SelLimit[I], C);
            Ret(B);
          End;
    180 : Begin B := AL; A := AL; Ret(A); End;
    184 : Begin                                                   { GlobalDOSAlloc }
            A := AL;
            S := GAlloc(0, A, BK_DATA);
            Ret((S Shl 16) Or S);
          End;
    185 : Begin A := AW; GFree(A); Ret(0); End;
    186 : Begin A := AW; Ret(SelBase[(A Shr 3) And $1FFF]); End;
    187 : Begin B := AL; A := AW; I := (A Shr 3) And $1FFF; SelDesc(A, B, SelLimit[I], SelAcc[I]); Ret(A); End;
    188 : Begin A := AW; Ret(SelLimit[(A Shr 3) And $1FFF]); End;
    189 : Begin B := AL; A := AW; I := (A Shr 3) And $1FFF; SelDesc(A, SelBase[I], B, SelAcc[I]); Ret(0); End;
    196 : Begin C := AW; B := AW; A := AW; Ret(SelAcc[(A Shr 3) And $1FFF]); End;
    199 : Ret(AW);
    206 : Begin B := AW; A := AW; Ret(NewSels(1)); End;
    207 : Begin A := AW; Ret(0); End;
    310 : Begin A := AW; Ret(32); End;
    316 : Begin A := AL; Ret(0); End;
    320 : Begin A := AW; If TaskOfTdb(A) >= 0 Then Ret(1) Else Ret(0); End;
    334, 335, 336, 337 : Begin                                    { IsBad*Ptr }
                           If O < 336 Then B := AW Else If O = 337 Then B := AW Else B := 0;
                           A := AL;
                           If Lin(A) = 0 Then Ret(1) Else Ret(0);
                         End;
    345 : Begin A := AW; Ret(0); End;
    346, 347 : Begin B := AL; A := AL; If Lin(A) = 0 Then Ret(1) Else Ret(0); End;
    348 : Begin                                                   { hmemcpy }
            C := AL; B := AL; A := AL;
            If (Lin(A) <> 0) And (Lin(B) <> 0) And (C > 0) Then MemCopy(Lin(B), Lin(A), C);
            Ret(0);
          End;
    354 : Begin A := AW; Ret(0); End;
  Else
    Ret(0);
    Log('KERNEL.' + IStr(O) + ' non implant'#130'e');
  End;
End;

{ ==================================================================== }
{ Partie 8 (suite) - GDI : objets, contextes, dessin, bitmaps, DIB      }
{ ==================================================================== }

Const
  ETO_OPAQUE = 2; ETO_CLIPPED = 4;
  DT_CENTER = 1; DT_RIGHT = 2; DT_VCENTER = 4; DT_BOTTOM = 8; DT_WORDBREAK = $10;
  DT_SINGLELINE = $20; DT_EXPANDTABS = $40; DT_NOCLIP = $100; DT_CALCRECT = $400; DT_NOPREFIX = $800;

Var
  MonoBmp1 : LongInt;          { bitmap 1 x 1 monochrome des contextes en memoire }
  Lut : Array[0..255] Of Byte; { table des couleurs d'un DIB -> indices VGA }

{ ---- initialisation : objets de reserve ---- }

Function StockNew(K, St, Col, W : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := NewGdi(K);
  StockNew := 0;
  If I < 0 Then Exit;
  GStyle[I] := St; GColor[I] := Col; GWidth[I] := W; GStock[I] := 1; GOwner[I] := -1;
  StockNew := GdiBase + I;
End;

Procedure GdiInit;
Var I, G : LongInt;
Begin
  StockObj[0] := StockNew(OB_BRUSH, 0, $FFFFFF, 0);
  StockObj[1] := StockNew(OB_BRUSH, 0, $C0C0C0, 0);
  StockObj[2] := StockNew(OB_BRUSH, 0, $808080, 0);
  StockObj[3] := StockNew(OB_BRUSH, 0, $404040, 0);
  StockObj[4] := StockNew(OB_BRUSH, 0, 0, 0);
  StockObj[5] := StockNew(OB_BRUSH, 1, 0, 0);
  StockObj[6] := StockNew(OB_PEN, 0, $FFFFFF, 1);
  StockObj[7] := StockNew(OB_PEN, 0, 0, 1);
  StockObj[8] := StockNew(OB_PEN, 5, 0, 1);
  StockObj[9] := StockObj[5];
  For I := 10 To 16 Do
  Begin
    StockObj[I] := StockNew(OB_FONT, 0, 0, 0);
    G := GOf(StockObj[I]);
    GA[G] := 16; GB[G] := 400;
    If (I = 12) Or (I = 13) Then GNameSet(G, 'System') Else GNameSet(G, 'Fixedsys');
  End;
  StockObj[15] := StockNew(OB_PAL, 0, 0, 0);
  StockObj[17] := StockObj[13];
  I := NewBitmap(1, 1, 1);
  If I >= 0 Then
  Begin
    GStock[I] := 1; GOwner[I] := -1;
    WrB(GBits[I], 15);
    MonoBmp1 := GdiBase + I;
  End;
  For I := 0 To 20 Do
  Begin
    SysBr[I] := StockNew(OB_BRUSH, 0, SysColor[I], 0);
  End;
End;

Procedure SysBrushRefresh;
Var I : LongInt;
Begin
  For I := 0 To 20 Do
    If GOf(SysBr[I]) >= 0 Then GColor[GOf(SysBr[I])] := SysColor[I];
End;

{ ---- preparation du dessin ---- }

Function DcPrep(D : LongInt) : Boolean;
Begin
  DcPrep := False;
  If D < 0 Then Exit;
  If Not DcBegin(D) Then Exit;
  CurRop := DcRop2[D];
  PenSet(GOf(DcPen[D]));
  BrushSet(D, GOf(DcBrush[D]));
  FontSet(GOf(DcFont[D]));
  DcPrep := True;
End;

Procedure NormRect(Var X1, Y1, X2, Y2 : LongInt);
Var T : LongInt;
Begin
  If X1 > X2 Then
  Begin
    T := X1; X1 := X2; X2 := T;
  End;
  If Y1 > Y2 Then
  Begin
    T := Y1; Y1 := Y2; Y2 := T;
  End;
End;

Procedure LRect(D, A : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := LPX(D, S16(RdW(A))); Y1 := LPY(D, S16(RdW(A + 2)));
  X2 := LPX(D, S16(RdW(A + 4))); Y2 := LPY(D, S16(RdW(A + 6)));
  NormRect(X1, Y1, X2, Y2);
End;

Procedure GFillRect(D, A, Br : LongInt);
Var X1, Y1, X2, Y2, G : LongInt;
Begin
  If (D < 0) Or (A = 0) Then Exit;
  If (Br > 0) And (Br <= 21) Then Br := SysBrush(Br - 1);
  G := GOf(Br);
  If G < 0 Then Exit;
  If Not DcBegin(D) Then Exit;
  LRect(D, A, X1, Y1, X2, Y2);
  CurRop := 13;
  BrushSet(D, G);
  TFillBr(X1, Y1, X2, Y2);
End;

Procedure GInvertRect(D, A : LongInt);
Var X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  If (D < 0) Or (A = 0) Then Exit;
  If Not DcBegin(D) Then Exit;
  LRect(D, A, X1, Y1, X2, Y2);
  CurRop := 13;
  For Y := Y1 To Y2 - 1 Do
    For X := X1 To X2 - 1 Do TPix(X, Y, TGet(X, Y) Xor 15);
  TDone(X1, Y1, X2, Y2);
End;

Procedure GFrameRect(D, A, Br : LongInt);
Var X1, Y1, X2, Y2, G : LongInt;
Begin
  If (D < 0) Or (A = 0) Then Exit;
  G := GOf(Br);
  If G < 0 Then Exit;
  If Not DcBegin(D) Then Exit;
  LRect(D, A, X1, Y1, X2, Y2);
  CurRop := 13;
  BrushSet(D, G);
  TFillBr(X1, Y1, X2, Y1 + 1);
  TFillBr(X1, Y2 - 1, X2, Y2);
  TFillBr(X1, Y1, X1 + 1, Y2);
  TFillBr(X2 - 1, Y1, X2, Y2);
End;

Procedure GFocusRect(D, A : LongInt);
Var X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  If (D < 0) Or (A = 0) Then Exit;
  If Not DcBegin(D) Then Exit;
  LRect(D, A, X1, Y1, X2, Y2);
  CurRop := 13;
  X := X1;
  While X < X2 Do
  Begin
    TPix(X, Y1, TGet(X, Y1) Xor 15);
    TPix(X, Y2 - 1, TGet(X, Y2 - 1) Xor 15);
    X := X + 2;
  End;
  Y := Y1 + 2;
  While Y < Y2 - 1 Do
  Begin
    TPix(X1, Y, TGet(X1, Y) Xor 15);
    TPix(X2 - 1, Y, TGet(X2 - 1, Y) Xor 15);
    Y := Y + 2;
  End;
  TDone(X1, Y1, X2, Y2);
End;

Procedure GDrawIcon(D, X, Y, Icon : LongInt);
Var G, I, J, B, Mk : LongInt;
Begin
  If D < 0 Then Exit;
  G := GOf(Icon);
  If (G < 0) Or (GKind[G] <> OB_ICON) Then Exit;
  If Not DcBegin(D) Then Exit;
  CurRop := 13;
  X := LPX(D, X); Y := LPY(D, Y);
  B := GBits[G]; Mk := GC[G];
  For J := 0 To 31 Do
    For I := 0 To 31 Do
      If RdB(Mk + J * 32 + I) = 0 Then TPix(X + I, Y + J, RdB(B + J * 32 + I));
  TDone(X, Y, X + 32, Y + 32);
End;

{ ---- texte ---- }

Function TxtFg(D : LongInt) : LongInt;
Begin
  TxtFg := Nearest(DcTxtC[D]);
End;

Function TxtBg(D : LongInt) : LongInt;
Begin
  If DcBkMode[D] = 2 Then TxtBg := Nearest(DcBkC[D]) Else TxtBg := -1;
End;

{ chaine d'une adresse lineaire (N octets, au plus 255) }
Function MemStr(A, N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  If N > 255 Then N := 255;
  If A <> 0 Then
    For I := 0 To N - 1 Do S := S + Chr(RdB(A + I));
  MemStr := S;
End;

Function StrArg(FP, N : LongInt) : String;
Begin
  If N < 0 Then N := ZLen(FP);
  StrArg := MemStr(Lin(FP), N);
End;

{ TextOut : X, Y logiques ; tient compte de l'alignement et de CP }
Procedure GTextOut(D, X, Y : LongInt; S : String);
Var W, Al : LongInt;
Begin
  If D < 0 Then Exit;
  Al := DcAlign[D];
  If (Al And 1) <> 0 Then
  Begin
    X := DcX[D]; Y := DcY[D];
  End;
  If Not DcPrep(D) Then
  Begin
    If (Al And 1) <> 0 Then DcX[D] := DcX[D] + Length(S) * 8;
    Exit;
  End;
  X := LPX(D, X); Y := LPY(D, Y);
  W := DcTextW(S);
  If (Al And 6) = 6 Then X := X - W Div 2
  Else If (Al And 6) = 2 Then X := X - W;
  If (Al And 24) = 24 Then Y := Y - 12 * FtScale
  Else If (Al And 24) = 8 Then Y := Y - FtCh;
  CurRop := 13;
  TText(X, Y, S, TxtFg(D), TxtBg(D));
  If (Al And 1) <> 0 Then DcX[D] := DcX[D] + LenX(D, W);
End;

{ tabulations : 8 caracteres }
Function ExpandTabs(S : String; TabW : LongInt) : String;
Var R : String; I, K : LongInt;
Begin
  R := '';
  For I := 1 To Length(S) Do
    If S[I] = #9 Then
    Begin
      K := TabW - (Length(R) Mod TabW);
      While (K > 0) And (Length(R) < 255) Do
      Begin
        R := R + ' ';
        Dec(K);
      End;
    End
    Else If Length(R) < 255 Then R := R + S[I];
  ExpandTabs := R;
End;

{ ligne de DrawText : texte avec & ; Amp : souligner }
Procedure DtLine(D, X, Y : LongInt; S : String; Amp : Boolean);
Var I, Cx, Fg, Bg, K : LongInt; Under : Boolean;
Begin
  Fg := TxtFg(D); Bg := TxtBg(D);
  Cx := X;
  I := 1;
  Under := False;
  While I <= Length(S) Do
  Begin
    If Amp And (S[I] = '&') And (I < Length(S)) Then
    Begin
      Inc(I);
      If S[I] <> '&' Then Under := True;
    End;
    If Bg >= 0 Then
    Begin
      BrKind := 0; BrCol := Bg; BrNull := False;
      TFillBr(Cx, Y, Cx + FtCw, Y + FtCh);
    End;
    TChar(Cx, Y, Ord(S[I]), Fg);
    If Under Then
    Begin
      For K := 0 To FtCw - 1 Do TPix(Cx + K, Y + FtCh - 2, Fg);
      Under := False;
    End;
    Cx := Cx + FtCw;
    Inc(I);
  End;
  TDone(X, Y, Cx + 1, Y + FtCh);
End;

Function VisLen(S : String; Amp : Boolean) : LongInt;
Var I, N : LongInt;
Begin
  N := 0; I := 1;
  While I <= Length(S) Do
  Begin
    If Amp And (S[I] = '&') And (I < Length(S)) Then Inc(I);
    Inc(N);
    Inc(I);
  End;
  VisLen := N;
End;

{ DrawText ; rend la hauteur du texte (logique) }
Function GDrawText(D, A, N, R, Fmt : LongInt) : LongInt;
Var X1, Y1, X2, Y2, Wd, Y, Lh, I, J, K, Lines, Px, Tw, Cw : LongInt;
    Ln : Array[0..63] Of String[160];
    S, Cur, Word_ : String; Amp, Calc : Boolean; C : Char;
Begin
  GDrawText := 0;
  If (D < 0) Or (R = 0) Then Exit;
  If N < 0 Then N := StrLenZ(A);
  If N > 4000 Then N := 4000;
  Amp := (Fmt And DT_NOPREFIX) = 0;
  Calc := (Fmt And DT_CALCRECT) <> 0;
  FontSet(GOf(DcFont[D]));
  Cw := FtCw; Lh := FtCh;
  X1 := LPX(D, S16(RdW(R))); Y1 := LPY(D, S16(RdW(R + 2)));
  X2 := LPX(D, S16(RdW(R + 4))); Y2 := LPY(D, S16(RdW(R + 6)));
  Wd := X2 - X1;
  If Wd < Cw Then Wd := Cw;
  { decouper en lignes }
  Lines := 0; Cur := '';
  I := 0;
  While (I < N) And (Lines < 64) Do
  Begin
    C := Chr(RdB(A + I));
    Inc(I);
    If (C = #13) And ((Fmt And DT_SINGLELINE) = 0) Then
    Begin
      If (I < N) And (RdB(A + I) = 10) Then Inc(I);
      Ln[Lines] := Cur; Inc(Lines); Cur := '';
      Continue;
    End;
    If (C = #10) And ((Fmt And DT_SINGLELINE) = 0) Then
    Begin
      Ln[Lines] := Cur; Inc(Lines); Cur := '';
      Continue;
    End;
    If (C = #13) Or (C = #10) Then C := ' ';
    If C = #9 Then
    Begin
      If (Fmt And DT_EXPANDTABS) <> 0 Then
      Begin
        Repeat
          Cur := Cur + ' ';
        Until (Length(Cur) Mod 8) = 0;
      End
      Else Cur := Cur + ' ';
    End
    Else If Length(Cur) < 160 Then Cur := Cur + C;
    If ((Fmt And DT_WORDBREAK) <> 0) And ((Fmt And DT_SINGLELINE) = 0) And (VisLen(Cur, Amp) * Cw > Wd) Then
    Begin
      J := Length(Cur);
      While (J > 1) And (Cur[J] <> ' ') Do Dec(J);
      If J > 1 Then
      Begin
        Ln[Lines] := Copy(Cur, 1, J - 1);
        Cur := Copy(Cur, J + 1, 160);
      End
      Else
      Begin
        Ln[Lines] := Copy(Cur, 1, Length(Cur) - 1);
        Cur := Cur[Length(Cur)];
      End;
      Inc(Lines);
    End;
  End;
  If (Lines < 64) And ((Cur <> '') Or (Lines = 0)) Then
  Begin
    Ln[Lines] := Cur;
    Inc(Lines);
  End;
  If Calc Then
  Begin
    Tw := 0;
    For K := 0 To Lines - 1 Do
      If VisLen(Ln[K], Amp) * Cw > Tw Then Tw := VisLen(Ln[K], Amp) * Cw;
    If (Fmt And DT_WORDBREAK) = 0 Then WrW(R + 4, RdW(R) + LenX(D, Tw))
    Else If Lines = 1 Then WrW(R + 4, RdW(R) + LenX(D, Tw));
    WrW(R + 6, RdW(R + 2) + LenY(D, Lines * Lh));
    GDrawText := LenY(D, Lines * Lh);
    Exit;
  End;
  If Not DcPrep(D) Then
  Begin
    GDrawText := LenY(D, Lines * Lh);
    Exit;
  End;
  If (Fmt And DT_NOCLIP) = 0 Then
  Begin
    If X1 > ZX1 Then ZX1 := X1;
    If Y1 > ZY1 Then ZY1 := Y1;
    If X2 < ZX2 Then ZX2 := X2;
    If Y2 < ZY2 Then ZY2 := Y2;
  End;
  CurRop := 13;
  Y := Y1;
  If (Fmt And DT_SINGLELINE) <> 0 Then
  Begin
    If (Fmt And DT_VCENTER) <> 0 Then Y := Y1 + (Y2 - Y1 - Lh) Div 2
    Else If (Fmt And DT_BOTTOM) <> 0 Then Y := Y2 - Lh;
  End;
  For K := 0 To Lines - 1 Do
  Begin
    Tw := VisLen(Ln[K], Amp) * Cw;
    If (Fmt And DT_CENTER) <> 0 Then Px := X1 + (X2 - X1 - Tw) Div 2
    Else If (Fmt And DT_RIGHT) <> 0 Then Px := X2 - Tw
    Else Px := X1;
    DtLine(D, Px, Y, Ln[K], Amp);
    Y := Y + Lh;
  End;
  GDrawText := LenY(D, Lines * Lh);
End;

{ ---- bitmaps ---- }

Function BmpOf(D : LongInt) : LongInt;
Begin
  BmpOf := -1;
  If (D >= 0) And (DcBmp[D] <> 0) Then BmpOf := GOf(DcBmp[D]);
End;

{ table des couleurs d'un DIB -> indices VGA (Lut) }
Procedure DibLut(Hdr, Usage : LongInt);
Var N, I, P, C, Pal, G : LongInt;
Begin
  N := DibPal(Hdr, RdW(Hdr + 14));
  If N > 256 Then N := 256;
  P := Hdr + RdL(Hdr);
  For I := 0 To 255 Do Lut[I] := I And 15;
  For I := 0 To N - 1 Do
  Begin
    If Usage = 1 Then
    Begin
      C := RdW(P + I * 2);
      Lut[I] := Nearest($01000000 Or C);
    End
    Else Lut[I] := Nearest(RdB(P + I * 4 + 2) Or (RdB(P + I * 4 + 1) Shl 8) Or (RdB(P + I * 4) Shl 16));
  End;
End;

Function DibBits(Hdr, Usage : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := DibPal(Hdr, RdW(Hdr + 14));
  If Usage = 1 Then DibBits := Hdr + RdL(Hdr) + N * 2 Else DibBits := Hdr + RdL(Hdr) + N * 4;
End;

{ indice VGA du point (X, Y) d'un DIB (Y = 0 en haut) }
Function DibIdx(Bits, W, H, Bpp, X, Y : LongInt) : LongInt;
Var Stride, P, B : LongInt;
Begin
  Stride := ((W * Bpp + 31) Div 32) * 4;
  If H > 0 Then P := Bits + (H - 1 - Y) * Stride Else P := Bits + Y * Stride;
  Case Bpp Of
    1 : DibIdx := Lut[(RdB(P + X Shr 3) Shr (7 - (X And 7))) And 1];
    4 : Begin
          B := RdB(P + X Shr 1);
          If (X And 1) = 0 Then DibIdx := Lut[B Shr 4] Else DibIdx := Lut[B And 15];
        End;
    8 : DibIdx := Lut[RdB(P + X)];
    24 : Begin
           P := P + X * 3;
           DibIdx := Nearest(RdB(P + 2) Or (RdB(P + 1) Shl 8) Or (RdB(P) Shl 16));
         End;
  Else
    DibIdx := 0;
  End;
End;

{ remplir le bitmap G (indice) a partir d'un DIB ; lignes Start.. }
Procedure DibToBmp(G, Hdr, Bits, Usage, Start, NLines : LongInt);
Var W, H, Bpp, X, Y, Ty, V : LongInt;
Begin
  If RdL(Hdr) = 12 Then Exit;
  W := RdL(Hdr + 4); H := RdL(Hdr + 8); Bpp := RdW(Hdr + 14);
  If (W <= 0) Or (H = 0) Then Exit;
  DibLut(Hdr, Usage);
  If Bits = 0 Then Bits := DibBits(Hdr, Usage);
  If NLines <= 0 Then NLines := Abs(H);
  For Y := 0 To Abs(H) - 1 Do
  Begin
    { Y : ligne du DIB comptee depuis le haut }
    If H > 0 Then
    Begin
      If (H - 1 - Y < Start) Or (H - 1 - Y >= Start + NLines) Then Continue;
    End;
    Ty := Y;
    If Ty >= GB[G] Then Continue;
    For X := 0 To Min(W, GA[G]) - 1 Do
    Begin
      If H > 0 Then V := DibIdx(Bits + 0, W, H, Bpp, X, Y)
      Else V := DibIdx(Bits, W, H, Bpp, X, Y);
      If GC[G] = 1 Then
      Begin
        If V >= 8 Then V := 15 Else V := 0;
      End;
      WrB(GBits[G] + Ty * GA[G] + X, V);
    End;
  End;
End;

Function BmpFromDib(Hdr, Bits, Usage : LongInt) : LongInt;
Var G, W, H, Bpp : LongInt;
Begin
  BmpFromDib := 0;
  If RdL(Hdr) <> 40 Then Exit;
  W := RdL(Hdr + 4); H := Abs(RdL(Hdr + 8)); Bpp := RdW(Hdr + 14);
  If Bpp = 1 Then G := NewBitmap(W, H, 1) Else G := NewBitmap(W, H, 4);
  If G < 0 Then Exit;
  DibToBmp(G, Hdr, Bits, Usage, 0, 0);
  BmpFromDib := GdiBase + G;
End;

Function BitmapFromRes(M, Name : LongInt) : LongInt;
Var R : LongInt;
Begin
  BitmapFromRes := 0;
  R := FindRes(M, Name, RT_BITMAP);
  If R = 0 Then Exit;
  BitmapFromRes := BmpFromDib(ResAddr[R - 1], 0, 0);
End;

{ bitmap de remplacement pour LoadBitmap(NULL, OBM_*) }
Function SysBitmap(Id : LongInt) : LongInt;
Var G, X, Y : LongInt;
Begin
  G := NewBitmap(16, 16, 4);
  SysBitmap := 0;
  If G < 0 Then Exit;
  For Y := 0 To 15 Do
    For X := 0 To 15 Do WrB(GBits[G] + Y * 16 + X, C_LTGRAY);
  If (Id = 32760) Or (Id = 32761) Then
    For X := 3 To 12 Do WrB(GBits[G] + (8 + Abs(X - 6) - 3) * 16 + X, C_BLACK);
  SysBitmap := GdiBase + G;
End;

{ lire les points d'un rectangle du contexte D dans Buf (W x H indices) }
Procedure ReadDc(D, X, Y, W, H, Buf : LongInt; ToMono : Boolean; MonoBk : LongInt);
Var I, J, V : LongInt;
Begin
  MemFill(Buf, W * H, 0);
  If Not DcBegin(D) Then Exit;
  For J := 0 To H - 1 Do
    For I := 0 To W - 1 Do
    Begin
      V := TGet(X + I, Y + J);
      If ToMono Then
      Begin
        If V = MonoBk Then V := 15 Else V := 0;
      End;
      WrB(Buf + J * W + I, V);
    End;
End;

{ BitBlt / StretchBlt general }
Function GBlt(Dd, Xd, Yd, Wd, Hd, Ds, Xs, Ys, Ws, Hs, Rop : LongInt) : Boolean;
Var Buf, R, I, J, Sx, Sy, Sv, Dv, P, Fg, Bk, Bs : LongInt; P0 : Pointer; UseS, UseP, SMono, DMono : Boolean;
Begin
  GBlt := False;
  If (Dd < 0) Or (Wd = 0) Or (Hd = 0) Then Exit;
  R := (Rop Shr 16) And $FF;
  UseS := RopUsesSrc(R);
  UseP := RopUsesPat(R);
  { coordonnees en points }
  Xd := LPX(Dd, Xd); Yd := LPY(Dd, Yd);
  If Wd < 0 Then
  Begin
    Xd := Xd + LenX(Dd, Wd); Wd := -Wd;
  End;
  Wd := LenX(Dd, Wd); Hd := LenY(Dd, Hd);
  If Hd < 0 Then Hd := -Hd;
  Buf := 0;
  Bs := 0;
  If UseS Then
  Begin
    If Ds < 0 Then Exit;
    Xs := LPX(Ds, Xs); Ys := LPY(Ds, Ys);
    Ws := LenX(Ds, Abs(Ws)); Hs := LenY(Ds, Abs(Hs));
    If (Ws <= 0) Or (Hs <= 0) Or (Ws * Hs > 1200000) Then Exit;
    Bs := Ws * Hs;
    GetMem(P0, Bs);
    Buf := LongInt(P0);
    SMono := (BmpOf(Ds) >= 0) And (GC[BmpOf(Ds)] = 1);
    DMono := (BmpOf(Dd) >= 0) And (GC[BmpOf(Dd)] = 1);
    ReadDc(Ds, Xs, Ys, Ws, Hs, Buf, DMono And Not SMono, Nearest(DcBkC[Ds]));
    If SMono And Not DMono Then
    Begin
      Fg := Nearest(DcTxtC[Dd]); Bk := Nearest(DcBkC[Dd]);
      For I := 0 To Bs - 1 Do
        If RdB(Buf + I) <> 0 Then WrB(Buf + I, Bk) Else WrB(Buf + I, Fg);
    End;
  End;
  If DcBegin(Dd) Then
  Begin
    CurRop := 13;
    If UseP Then BrushSet(Dd, GOf(DcBrush[Dd]));
    For J := 0 To Hd - 1 Do
    Begin
      If (Yd + J < ZY1) Or (Yd + J >= ZY2) Then Continue;
      If UseS Then
      Begin
        Sy := J * Hs Div Hd;
        If Hs = Hd Then Sy := J;
      End;
      For I := 0 To Wd - 1 Do
      Begin
        If (Xd + I < ZX1) Or (Xd + I >= ZX2) Then Continue;
        Sv := 0; Dv := 0; P := 0;
        If UseS Then
        Begin
          If Ws = Wd Then Sx := I Else Sx := I * Ws Div Wd;
          Sv := RdB(Buf + Sy * Ws + Sx);
        End;
        If R = $CC Then
        Begin
          TPix(Xd + I, Yd + J, Sv);
          Continue;
        End;
        If UseP Then
        Begin
          If BrNull Then P := 0 Else P := BrAt(Xd + I + TOx, Yd + J + TOy);
        End;
        If ((R Shr 1) And $55) <> (R And $55) Then Dv := TGet(Xd + I, Yd + J);
        TPix(Xd + I, Yd + J, Rop3(R, P, Sv, Dv));
      End;
    End;
    TDone(Xd, Yd, Xd + Wd, Yd + Hd);
    GBlt := True;
  End;
  If Buf <> 0 Then FreeMem(Pointer(Buf), Bs);
End;

{ dessiner un DIB (StretchDIBits / SetDIBitsToDevice) }
Function GDibDraw(D, Xd, Yd, Wd, Hd, Xs, Ys, Ws, Hs, Bits, Hdr, Usage, Rop, StartScan, NScans : LongInt) : LongInt;
Var I, J, W, H, Bpp, Sx, Sy, V, R, Dv, Yrow : LongInt;
Begin
  GDibDraw := 0;
  If (D < 0) Or (Hdr = 0) Or (Bits = 0) Then Exit;
  If RdL(Hdr) <> 40 Then Exit;
  W := RdL(Hdr + 4); H := RdL(Hdr + 8); Bpp := RdW(Hdr + 14);
  If (W <= 0) Or (H = 0) Or (Wd = 0) Or (Hd = 0) Or (Ws <= 0) Or (Hs <= 0) Then Exit;
  DibLut(Hdr, Usage);
  Xd := LPX(D, Xd); Yd := LPY(D, Yd);
  Wd := LenX(D, Wd); Hd := LenY(D, Hd);
  If Not DcBegin(D) Then
  Begin
    GDibDraw := Hs;
    Exit;
  End;
  CurRop := 13;
  R := (Rop Shr 16) And $FF;
  For J := 0 To Hd - 1 Do
  Begin
    If (Yd + J < ZY1) Or (Yd + J >= ZY2) Then Continue;
    Sy := Ys + J * Hs Div Hd;
    { Sy : ligne comptee depuis le haut de l'image source }
    If H > 0 Then
    Begin
      Yrow := H - 1 - Sy;
      If (NScans > 0) And ((Yrow < StartScan) Or (Yrow >= StartScan + NScans)) Then Continue;
      If NScans > 0 Then Yrow := Yrow - StartScan;
    End
    Else Yrow := Sy;
    If (Yrow < 0) Or (Yrow >= Abs(H)) Then Continue;
    For I := 0 To Wd - 1 Do
    Begin
      If (Xd + I < ZX1) Or (Xd + I >= ZX2) Then Continue;
      Sx := Xs + I * Ws Div Wd;
      If (Sx < 0) Or (Sx >= W) Then Continue;
      If H > 0 Then V := DibIdx(Bits, W, Abs(H), Bpp, Sx, Abs(H) - 1 - Yrow)
      Else V := DibIdx(Bits, W, H, Bpp, Sx, Yrow);
      If R <> $CC Then
      Begin
        Dv := TGet(Xd + I, Yd + J);
        V := Rop3(R, 0, V, Dv);
      End;
      TPix(Xd + I, Yd + J, V);
    End;
  End;
  TDone(Xd, Yd, Xd + Wd, Yd + Hd);
  GDibDraw := Hs;
End;

{ GetDIBits : ecrire le bitmap G en DIB (1, 4, 8 ou 24 bits) }
Function GGetDib(G, Start, N, Bits, Hdr : LongInt) : LongInt;
Var W, H, Bpp, Stride, X, Y, P, V, K, Nc : LongInt;
Begin
  GGetDib := 0;
  If (G < 0) Or (Hdr = 0) Then Exit;
  W := GA[G]; H := GB[G];
  If RdL(Hdr) <> 40 Then Exit;
  Bpp := RdW(Hdr + 14);
  If (Bpp <> 1) And (Bpp <> 4) And (Bpp <> 8) And (Bpp <> 24) Then
  Begin
    If GC[G] = 1 Then Bpp := 1 Else Bpp := 4;
    WrW(Hdr + 14, Bpp);
  End;
  WrL(Hdr + 4, W); WrL(Hdr + 8, H); WrW(Hdr + 12, 1);
  Stride := ((W * Bpp + 31) Div 32) * 4;
  WrL(Hdr + 20, Stride * H);
  { table des couleurs }
  If Bpp <= 8 Then
  Begin
    Nc := 1 Shl Bpp;
    For K := 0 To Nc - 1 Do
    Begin
      If Bpp = 1 Then
      Begin
        If K = 0 Then V := 0 Else V := $FFFFFF;
      End
      Else V := VgaRGB[K And 15];
      WrB(Hdr + 40 + K * 4, (V Shr 16) And $FF);
      WrB(Hdr + 40 + K * 4 + 1, (V Shr 8) And $FF);
      WrB(Hdr + 40 + K * 4 + 2, V And $FF);
      WrB(Hdr + 40 + K * 4 + 3, 0);
    End;
  End;
  If Bits = 0 Then
  Begin
    GGetDib := H;
    Exit;
  End;
  If N > H - Start Then N := H - Start;
  For Y := 0 To N - 1 Do
  Begin
    P := Bits + Y * Stride;
    MemFill(P, Stride, 0);
    { ligne Y du DIB (bas en haut) = ligne H-1-(Start+Y) du bitmap }
    For X := 0 To W - 1 Do
    Begin
      V := RdB(GBits[G] + (H - 1 - (Start + Y)) * W + X);
      Case Bpp Of
        1 : If V >= 8 Then WrB(P + X Shr 3, RdB(P + X Shr 3) Or ($80 Shr (X And 7)));
        4 : If (X And 1) = 0 Then WrB(P + X Shr 1, RdB(P + X Shr 1) Or (V Shl 4))
            Else WrB(P + X Shr 1, RdB(P + X Shr 1) Or V);
        8 : WrB(P + X, V);
        24 : Begin
               WrB(P + X * 3, (VgaRGB[V] Shr 16) And $FF);
               WrB(P + X * 3 + 1, (VgaRGB[V] Shr 8) And $FF);
               WrB(P + X * 3 + 2, VgaRGB[V] And $FF);
             End;
      End;
    End;
  End;
  GGetDib := N;
End;

{ bits d'un bitmap (format DDB : monochrome en lignes de mots, sinon 1 octet par point) }
Procedure BmpSetBits(G, A, N : LongInt);
Var W, H, Stride, X, Y, B : LongInt;
Begin
  W := GA[G]; H := GB[G];
  If GC[G] = 1 Then
  Begin
    Stride := ((W + 15) Div 16) * 2;
    For Y := 0 To H - 1 Do
      For X := 0 To W - 1 Do
      Begin
        If Y * Stride + (X Shr 3) >= N Then Exit;
        B := (RdB(A + Y * Stride + X Shr 3) Shr (7 - (X And 7))) And 1;
        WrB(GBits[G] + Y * W + X, B * 15);
      End;
  End
  Else
  Begin
    For Y := 0 To H - 1 Do
      For X := 0 To W - 1 Do
      Begin
        If Y * W + X >= N Then Exit;
        WrB(GBits[G] + Y * W + X, RdB(A + Y * W + X) And 15);
      End;
  End;
End;

Function BmpGetBits(G, A, N : LongInt) : LongInt;
Var W, H, Stride, X, Y, K : LongInt;
Begin
  W := GA[G]; H := GB[G];
  If GC[G] = 1 Then
  Begin
    Stride := ((W + 15) Div 16) * 2;
    If N > Stride * H Then N := Stride * H;
    MemFill(A, N, 0);
    For Y := 0 To H - 1 Do
      For X := 0 To W - 1 Do
      Begin
        K := Y * Stride + X Shr 3;
        If K >= N Then Break;
        If RdB(GBits[G] + Y * W + X) >= 8 Then WrB(A + K, RdB(A + K) Or ($80 Shr (X And 7)));
      End;
  End
  Else
  Begin
    If N > W * H Then N := W * H;
    MemCopy(GBits[G], A, N);
  End;
  BmpGetBits := N;
End;

{ ---- formes ---- }

Procedure ShapeRect(D, X1, Y1, X2, Y2 : LongInt);
Begin
  If Not DcPrep(D) Then Exit;
  X1 := LPX(D, X1); Y1 := LPY(D, Y1); X2 := LPX(D, X2); Y2 := LPY(D, Y2);
  NormRect(X1, Y1, X2, Y2);
  If PnNull Then TFillBr(X1, Y1, X2, Y2)
  Else
  Begin
    TFillBr(X1 + PnW, Y1 + PnW, X2 - PnW, Y2 - PnW);
    PtN := 4;
    PtX[0] := X1; PtY[0] := Y1; PtX[1] := X2 - 1; PtY[1] := Y1;
    PtX[2] := X2 - 1; PtY[2] := Y2 - 1; PtX[3] := X1; PtY[3] := Y2 - 1;
    PolyOutline(True);
  End;
End;

Procedure ShapePoly(D : LongInt; Closed : Boolean);
Begin
  If Closed Then PolyFill(DcPoly[D] = 2);
  PolyOutline(Closed);
End;

Procedure RoundPts(X1, Y1, X2, Y2, Rw, Rh : LongInt);
Var I, K, Cx, Cy : LongInt; A : Real;
Begin
  PtN := 0;
  Rw := Rw Div 2; Rh := Rh Div 2;
  If Rw > (X2 - X1) Div 2 Then Rw := (X2 - X1) Div 2;
  If Rh > (Y2 - Y1) Div 2 Then Rh := (Y2 - Y1) Div 2;
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : Begin Cx := X2 - 1 - Rw; Cy := Y1 + Rh; End;
      1 : Begin Cx := X1 + Rw; Cy := Y1 + Rh; End;
      2 : Begin Cx := X1 + Rw; Cy := Y2 - 1 - Rh; End;
    Else
      Cx := X2 - 1 - Rw; Cy := Y2 - 1 - Rh;
    End;
    For I := 0 To 6 Do
    Begin
      A := (K * 6 + I) * Pi / 12;
      PtX[PtN] := Cx + Round(Rw * Cos(A));
      PtY[PtN] := Cy - Round(Rh * Sin(A));
      Inc(PtN);
    End;
  End;
End;

{ points (16 bits) -> PtX/PtY en points du contexte }
Procedure LoadPts(D, A, N : LongInt);
Var I : LongInt;
Begin
  PtN := 0;
  If N > MaxPts Then N := MaxPts;
  For I := 0 To N - 1 Do
  Begin
    PtX[I] := LPX(D, S16(RdW(A + I * 4)));
    PtY[I] := LPY(D, S16(RdW(A + I * 4 + 2)));
  End;
  PtN := N;
End;

{ remplissage par diffusion }
Procedure GFlood(D, X, Y, C : LongInt; Surface : Boolean);
Var Q : Pointer; Qn, Qcap, Px, Py, X1, X2, Old, K : LongInt;
Function Match(I, J : LongInt) : Boolean;
Var V : LongInt;
Begin
  If (I < ZX1) Or (J < ZY1) Or (I >= ZX2) Or (J >= ZY2) Then
  Begin
    Match := False;
    Exit;
  End;
  V := TGet(I, J);
  If Surface Then Match := V = C Else Match := (V <> C) And (V <> BrCol);
End;
Begin
  If Not DcPrep(D) Then Exit;
  If BrNull Then Exit;
  X := LPX(D, X); Y := LPY(D, Y);
  C := Nearest(C);
  If Not Match(X, Y) Then Exit;
  Qcap := 16384;
  GetMem(Q, Qcap * 8);
  Qn := 0;
  PL(LongInt(Q))^ := X; PL(LongInt(Q) + 4)^ := Y; Qn := 1;
  CurRop := 13;
  K := 0;
  While (Qn > 0) And (K < 400000) Do
  Begin
    Dec(Qn);
    Px := PL(LongInt(Q) + Qn * 8)^; Py := PL(LongInt(Q) + Qn * 8 + 4)^;
    If Not Match(Px, Py) Then Continue;
    X1 := Px;
    While Match(X1 - 1, Py) Do Dec(X1);
    X2 := Px;
    While Match(X2 + 1, Py) Do Inc(X2);
    For Px := X1 To X2 Do
    Begin
      TPix(Px, Py, BrAt(Px + TOx, Py + TOy));
      Inc(K);
      If Qn < Qcap - 2 Then
      Begin
        If Match(Px, Py - 1) Then
        Begin
          PL(LongInt(Q) + Qn * 8)^ := Px; PL(LongInt(Q) + Qn * 8 + 4)^ := Py - 1; Inc(Qn);
        End;
        If Match(Px, Py + 1) Then
        Begin
          PL(LongInt(Q) + Qn * 8)^ := Px; PL(LongInt(Q) + Qn * 8 + 4)^ := Py + 1; Inc(Qn);
        End;
      End;
    End;
  End;
  FreeMem(Q, Qcap * 8);
  TDone(ZX1, ZY1, ZX2, ZY2);
End;

{ ---- objets ---- }

Function SelectObj(D, H : LongInt) : LongInt;
Var G, Old : LongInt;
Begin
  SelectObj := 0;
  G := GOf(H);
  If (D < 0) Or (G < 0) Then Exit;
  Case GKind[G] Of
    OB_PEN : Begin Old := DcPen[D]; DcPen[D] := H; End;
    OB_BRUSH : Begin Old := DcBrush[D]; DcBrush[D] := H; End;
    OB_FONT : Begin Old := DcFont[D]; DcFont[D] := H; End;
    OB_BITMAP : Begin
                  If DcBmp[D] = 0 Then
                  Begin
                    Exit;
                  End;
                  Old := DcBmp[D]; DcBmp[D] := H;
                  DcClipOn[D] := False;
                End;
    OB_RGN : Begin
               DcClipOn[D] := True;
               DcCx1[D] := GA[G]; DcCy1[D] := GB[G]; DcCx2[D] := GC[G]; DcCy2[D] := GD[G];
               Old := 2;
             End;
    OB_PAL : Begin Old := DcExtra[D]; DcExtra[D] := H; If Old = 0 Then Old := StockObj[15]; End;
  Else
    Old := 0;
  End;
  SelectObj := Old;
End;

Function GetObj(H, N, A : LongInt) : LongInt;
Var G, I : LongInt; S : String;
Begin
  GetObj := 0;
  G := GOf(H);
  If (G < 0) Or (A = 0) Then Exit;
  Case GKind[G] Of
    OB_PEN : Begin
               If N > 10 Then N := 10;
               MemFill(A, N, 0);
               If N >= 2 Then WrW(A, GStyle[G]);
               If N >= 4 Then WrW(A + 2, GWidth[G]);
               If N >= 10 Then WrL(A + 6, GColor[G]);
               GetObj := N;
             End;
    OB_BRUSH : Begin
                 If N > 8 Then N := 8;
                 MemFill(A, N, 0);
                 If N >= 2 Then WrW(A, GStyle[G]);
                 If N >= 6 Then WrL(A + 2, GColor[G]);
                 If N >= 8 Then WrW(A + 6, GA[G]);
                 GetObj := N;
               End;
    OB_BITMAP : Begin
                  If N > 14 Then N := 14;
                  MemFill(A, N, 0);
                  If N >= 14 Then
                  Begin
                    WrW(A + 2, GA[G]); WrW(A + 4, GB[G]);
                    If GC[G] = 1 Then
                    Begin
                      WrW(A + 6, ((GA[G] + 15) Div 16) * 2); WrB(A + 8, 1); WrB(A + 9, 1);
                    End
                    Else
                    Begin
                      WrW(A + 6, GA[G]); WrB(A + 8, 1); WrB(A + 9, 8);
                    End;
                  End;
                  GetObj := N;
                End;
    OB_FONT : Begin
                If N > 50 Then N := 50;
                MemFill(A, N, 0);
                If N >= 18 Then
                Begin
                  WrW(A, GA[G]); WrW(A + 2, 8); WrW(A + 8, GB[G]);
                  WrB(A + 10, GC[G] And 1); WrB(A + 11, (GC[G] Shr 1) And 1); WrB(A + 12, (GC[G] Shr 2) And 1);
                  S := GName(G);
                  If N >= 50 Then PutZ(A + 18, S, 32);
                End;
                GetObj := N;
              End;
    OB_PAL : Begin
               If N >= 2 Then WrW(A, GA[G]);
               GetObj := 2;
             End;
  End;
End;

Function RgnNew(X1, Y1, X2, Y2 : LongInt) : LongInt;
Var G : LongInt;
Begin
  RgnNew := 0;
  G := NewGdi(OB_RGN);
  If G < 0 Then Exit;
  NormRect(X1, Y1, X2, Y2);
  GA[G] := X1; GB[G] := Y1; GC[G] := X2; GD[G] := Y2;
  RgnNew := GdiBase + G;
End;

Function RgnType(G : LongInt) : LongInt;
Begin
  If (GA[G] >= GC[G]) Or (GB[G] >= GD[G]) Then RgnType := 1 Else RgnType := 2;
End;

Function CombineR(Dst, S1, S2, Mode : LongInt) : LongInt;
Var A, B, C : LongInt;
Begin
  CombineR := 0;
  A := GOf(Dst); B := GOf(S1); C := GOf(S2);
  If (A < 0) Or (B < 0) Then Exit;
  If (Mode = 5) Or (C < 0) Then
  Begin
    GA[A] := GA[B]; GB[A] := GB[B]; GC[A] := GC[B]; GD[A] := GD[B];
  End
  Else If Mode = 1 Then
  Begin
    GA[A] := Max(GA[B], GA[C]); GB[A] := Max(GB[B], GB[C]);
    GC[A] := Min(GC[B], GC[C]); GD[A] := Min(GD[B], GD[C]);
  End
  Else If (Mode = 2) Or (Mode = 3) Then
  Begin
    If RgnType(B) = 1 Then
    Begin
      GA[A] := GA[C]; GB[A] := GB[C]; GC[A] := GC[C]; GD[A] := GD[C];
    End
    Else If RgnType(C) = 1 Then
    Begin
      GA[A] := GA[B]; GB[A] := GB[B]; GC[A] := GC[B]; GD[A] := GD[B];
    End
    Else
    Begin
      GA[A] := Min(GA[B], GA[C]); GB[A] := Min(GB[B], GB[C]);
      GC[A] := Max(GC[B], GC[C]); GD[A] := Max(GD[B], GD[C]);
    End;
  End
  Else
  Begin
    GA[A] := GA[B]; GB[A] := GB[B]; GC[A] := GC[B]; GD[A] := GD[B];
  End;
  CombineR := RgnType(A);
End;

Procedure SaveDc_(D : LongInt);
Var N : LongInt;
Begin
  N := DcSaveN[D];
  If N > 3 Then N := 3;
  DcSave[D, N, 0] := DcPen[D]; DcSave[D, N, 1] := DcBrush[D]; DcSave[D, N, 2] := DcFont[D];
  DcSave[D, N, 3] := DcTxtC[D]; DcSave[D, N, 4] := DcBkC[D]; DcSave[D, N, 5] := DcBkMode[D];
  DcSave[D, N, 6] := DcRop2[D]; DcSave[D, N, 7] := DcX[D]; DcSave[D, N, 8] := DcY[D];
  DcSave[D, N, 9] := DcMap[D]; DcSave[D, N, 10] := DcWOx[D]; DcSave[D, N, 11] := DcWOy[D];
  DcSave[D, N, 12] := DcVOx[D]; DcSave[D, N, 13] := DcVOy[D]; DcSave[D, N, 14] := DcAlign[D];
  DcSave[D, N, 15] := DcBmp[D];
  If DcSaveN[D] < 4 Then Inc(DcSaveN[D]);
End;

Procedure RestoreDc_(D, Lev : LongInt);
Var N : LongInt;
Begin
  If DcSaveN[D] = 0 Then Exit;
  If Lev < 0 Then N := DcSaveN[D] + Lev Else N := Lev - 1;
  If N < 0 Then N := 0;
  If N >= DcSaveN[D] Then N := DcSaveN[D] - 1;
  DcPen[D] := DcSave[D, N, 0]; DcBrush[D] := DcSave[D, N, 1]; DcFont[D] := DcSave[D, N, 2];
  DcTxtC[D] := DcSave[D, N, 3]; DcBkC[D] := DcSave[D, N, 4]; DcBkMode[D] := DcSave[D, N, 5];
  DcRop2[D] := DcSave[D, N, 6]; DcX[D] := DcSave[D, N, 7]; DcY[D] := DcSave[D, N, 8];
  DcMap[D] := DcSave[D, N, 9]; DcWOx[D] := DcSave[D, N, 10]; DcWOy[D] := DcSave[D, N, 11];
  DcVOx[D] := DcSave[D, N, 12]; DcVOy[D] := DcSave[D, N, 13]; DcAlign[D] := DcSave[D, N, 14];
  If DcBmp[D] <> 0 Then DcBmp[D] := DcSave[D, N, 15];
  DcSaveN[D] := N;
End;

Procedure SetMapMode_(D, M : LongInt);
Begin
  DcMap[D] := M;
  Case M Of
    2 : Begin DcWEx[D] := 254; DcWEy[D] := 254; DcVEx[D] := 96; DcVEy[D] := -96; End;
    3 : Begin DcWEx[D] := 2540; DcWEy[D] := 2540; DcVEx[D] := 96; DcVEy[D] := -96; End;
    4 : Begin DcWEx[D] := 100; DcWEy[D] := 100; DcVEx[D] := 96; DcVEy[D] := -96; End;
    5 : Begin DcWEx[D] := 1000; DcWEy[D] := 1000; DcVEx[D] := 96; DcVEy[D] := -96; End;
    6 : Begin DcWEx[D] := 1440; DcWEy[D] := 1440; DcVEx[D] := 96; DcVEy[D] := -96; End;
  Else
    DcWEx[D] := 1; DcWEy[D] := 1; DcVEx[D] := 1; DcVEy[D] := 1;
  End;
End;

Procedure IsoAdjust(D : LongInt);
Var Sx, Sy : Real;
Begin
  If (DcMap[D] <> 7) Or (DcWEx[D] = 0) Or (DcWEy[D] = 0) Then Exit;
  Sx := Abs(DcVEx[D] / DcWEx[D]); Sy := Abs(DcVEy[D] / DcWEy[D]);
  If Sx > Sy Then
  Begin
    If DcVEx[D] < 0 Then DcVEx[D] := -Round(Abs(DcWEx[D]) * Sy) Else DcVEx[D] := Round(Abs(DcWEx[D]) * Sy);
    If DcWEx[D] < 0 Then DcVEx[D] := -DcVEx[D];
  End
  Else If Sy > Sx Then
  Begin
    If DcVEy[D] < 0 Then DcVEy[D] := -Round(Abs(DcWEy[D]) * Sx) Else DcVEy[D] := Round(Abs(DcWEy[D]) * Sx);
    If DcWEy[D] < 0 Then DcVEy[D] := -DcVEy[D];
  End;
  If DcVEx[D] = 0 Then DcVEx[D] := 1;
  If DcVEy[D] = 0 Then DcVEy[D] := 1;
End;

Procedure PutPt(A, X, Y : LongInt);
Begin
  If A = 0 Then Exit;
  WrW(A, X); WrW(A + 2, Y);
End;

Function NewFont(H, Weight, Ital, Und, Strk : LongInt; Face : String) : LongInt;
Var G : LongInt;
Begin
  NewFont := 0;
  G := NewGdi(OB_FONT);
  If G < 0 Then Exit;
  If H = 0 Then H := 16;
  GA[G] := H; GB[G] := Weight;
  GC[G] := Ord(Ital <> 0) Or (Ord(Und <> 0) Shl 1) Or (Ord(Strk <> 0) Shl 2);
  If Face = '' Then Face := 'System';
  GNameSet(G, Face);
  NewFont := GdiBase + G;
End;

Procedure PutTm(D, A : LongInt);
Begin
  If A = 0 Then Exit;
  FontSet(GOf(DcFont[D]));
  MemFill(A, 31, 0);
  WrW(A, LenY(D, FtCh)); WrW(A + 2, LenY(D, 12 * FtScale)); WrW(A + 4, LenY(D, 4 * FtScale));
  WrW(A + 6, 0); WrW(A + 8, 0);
  WrW(A + 10, LenX(D, FtCw)); WrW(A + 12, LenX(D, FtCw));
  If FtBold <> 0 Then WrW(A + 14, 700) Else WrW(A + 14, 400);
  WrB(A + 16, FtItal); WrB(A + 17, FtUnder); WrB(A + 18, FtStrike);
  WrB(A + 19, 32); WrB(A + 20, 255); WrB(A + 21, 32); WrB(A + 22, 32);
  WrB(A + 23, $30); WrB(A + 24, 0);
  WrW(A + 27, 96); WrW(A + 29, 96);
End;

{ EnumFonts : une police "System" et une "Fixedsys" }
Procedure EnumFontsCall(Proc, Data : LongInt; Fam : Boolean);
Var K, Lf, Tm, Mk, R : LongInt; S : String;
Begin
  Ret(1);
  If Proc = 0 Then Exit;
  For K := 0 To 1 Do
  Begin
    Mk := XMark;
    Lf := XAlloc(60);
    Tm := XAlloc(60);
    If K = 0 Then S := 'System' Else S := 'Fixedsys';
    WrW(Lin(Lf), 16); WrW(Lin(Lf) + 2, 8); WrW(Lin(Lf) + 8, 400); WrB(Lin(Lf) + 17, $30);
    PutZ(Lin(Lf) + 18, S, 32);
    WrW(Lin(Tm), 16); WrW(Lin(Tm) + 2, 12); WrW(Lin(Tm) + 4, 4); WrW(Lin(Tm) + 10, 8); WrW(Lin(Tm) + 12, 8);
    WrW(Lin(Tm) + 14, 400); WrB(Lin(Tm) + 19, 32); WrB(Lin(Tm) + 20, 255); WrB(Lin(Tm) + 23, $30);
    CArg[0] := Lf Shr 16; CArg[1] := Lf And $FFFF; CArg[2] := Tm Shr 16; CArg[3] := Tm And $FFFF;
    CArg[4] := 1; CArg[5] := Data Shr 16; CArg[6] := Data And $FFFF;
    R := Call16(Proc, TkInst[CurT], 7) And $FFFF;
    XRelease(Mk);
    Ret(R);
    If R = 0 Then Exit;
  End;
End;

Procedure GdiApi(O : LongInt);
Var A, B, C, Dd, E, F2, G, H, I, J, K, X, Y, X1, Y1, X2, Y2, D, R, N : LongInt; S : String;
    Rb : Array[0..7] Of Byte;
Begin
  Case O Of
    1 : Begin B := AL; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcBkC[D]); DcBkC[D] := B; End; End;
    2 : Begin B := AW; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcBkMode[D]); DcBkMode[D] := B; End; End;
    3 : Begin B := AW; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcMap[D]); SetMapMode_(D, B); End; End;
    4 : Begin B := AW; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcRop2[D]); DcRop2[D] := B; End; End;
    6 : Begin B := AW; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcPoly[D]); DcPoly[D] := B; End; End;
    7 : Begin B := AW; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcStretch[D]); DcStretch[D] := B; End; End;
    8, 10, 349 : Begin If O = 349 Then B := AL Else B := AW; If O = 10 Then C := AW; A := AW; Ret(0); End;
    9 : Begin B := AL; A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin Ret(DcTxtC[D]); DcTxtC[D] := B; End; End;
    11, 13, 15, 17 :
      Begin
        Y := AI; X := AI; A := AW; D := DcOf(A);
        If D < 0 Then Begin Ret(0); Exit; End;
        Case O Of
          11 : Begin Ret(MkLong(DcWOx[D], DcWOy[D])); DcWOx[D] := X; DcWOy[D] := Y; End;
          13 : Begin Ret(MkLong(DcVOx[D], DcVOy[D])); DcVOx[D] := X; DcVOy[D] := Y; End;
          15 : Begin Ret(MkLong(DcWOx[D], DcWOy[D])); DcWOx[D] := DcWOx[D] + X; DcWOy[D] := DcWOy[D] + Y; End;
          17 : Begin Ret(MkLong(DcVOx[D], DcVOy[D])); DcVOx[D] := DcVOx[D] + X; DcVOy[D] := DcVOy[D] + Y; End;
        End;
      End;
    12, 14 :
      Begin
        Y := AI; X := AI; A := AW; D := DcOf(A);
        If D < 0 Then Begin Ret(0); Exit; End;
        If O = 12 Then
        Begin
          Ret(MkLong(DcWEx[D], DcWEy[D]));
          If (DcMap[D] >= 7) And (X <> 0) And (Y <> 0) Then Begin DcWEx[D] := X; DcWEy[D] := Y; End;
        End
        Else
        Begin
          Ret(MkLong(DcVEx[D], DcVEy[D]));
          If (DcMap[D] >= 7) And (X <> 0) And (Y <> 0) Then Begin DcVEx[D] := X; DcVEy[D] := Y; End;
        End;
        IsoAdjust(D);
      End;
    16, 18 :
      Begin
        Y2 := AI; Y1 := AI; X2 := AI; X1 := AI; A := AW; D := DcOf(A);
        If (D < 0) Or (X2 = 0) Or (Y2 = 0) Then Begin Ret(0); Exit; End;
        If O = 16 Then
        Begin
          Ret(MkLong(DcWEx[D], DcWEy[D]));
          DcWEx[D] := DcWEx[D] * X1 Div X2; DcWEy[D] := DcWEy[D] * Y1 Div Y2;
        End
        Else
        Begin
          Ret(MkLong(DcVEx[D], DcVEy[D]));
          DcVEx[D] := DcVEx[D] * X1 Div X2; DcVEy[D] := DcVEy[D] * Y1 Div Y2;
        End;
      End;
    19 : Begin                                                   { LineTo }
           Y := AI; X := AI; A := AW; D := DcOf(A);
           If D < 0 Then Begin Ret(0); Exit; End;
           If DcPrep(D) Then TLine(LPX(D, DcX[D]), LPY(D, DcY[D]), LPX(D, X), LPY(D, Y), False);
           DcX[D] := X; DcY[D] := Y;
           Ret(1);
         End;
    20 : Begin                                                   { MoveTo }
           Y := AI; X := AI; A := AW; D := DcOf(A);
           If D < 0 Then Begin Ret(0); Exit; End;
           Ret(MkLong(DcX[D], DcY[D]));
           DcX[D] := X; DcY[D] := Y;
         End;
    483 : Begin
            E := AL; Y := AI; X := AI; A := AW; D := DcOf(A);
            If D < 0 Then Begin Ret(0); Exit; End;
            PutPt(Lin(E), DcX[D], DcY[D]);
            DcX[D] := X; DcY[D] := Y;
            Ret(1);
          End;
    21, 22 :
      Begin                                                      { Exclude/IntersectClipRect }
        Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; D := DcOf(A);
        If D < 0 Then Begin Ret(0); Exit; End;
        X1 := LPX(D, X1); Y1 := LPY(D, Y1); X2 := LPX(D, X2); Y2 := LPY(D, Y2);
        NormRect(X1, Y1, X2, Y2);
        If O = 22 Then
        Begin
          If DcClipOn[D] Then
          Begin
            DcCx1[D] := Max(DcCx1[D], X1); DcCy1[D] := Max(DcCy1[D], Y1);
            DcCx2[D] := Min(DcCx2[D], X2); DcCy2[D] := Min(DcCy2[D], Y2);
          End
          Else
          Begin
            DcClipOn[D] := True;
            DcCx1[D] := X1; DcCy1[D] := Y1; DcCx2[D] := X2; DcCy2[D] := Y2;
          End;
        End;
        Ret(2);
      End;
    23, 26, 348 :
      Begin                                                      { Arc, Pie, Chord }
        Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; Dd := AI; C := AI; B := AI; A := AI; H := AW;
        D := DcOf(H);
        If (D < 0) Or Not DcPrep(D) Then Begin Ret(1); Exit; End;
        A := LPX(D, A); B := LPY(D, B); C := LPX(D, C); Dd := LPY(D, Dd);
        NormRect(A, B, C, Dd);
        ArcPts(A, B, C, Dd, LPX(D, X1), LPY(D, Y1), LPX(D, X2), LPY(D, Y2), O = 26);
        If O = 23 Then PolyOutline(False) Else ShapePoly(D, True);
        Ret(1);
      End;
    24 : Begin                                                   { Ellipse }
           Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; D := DcOf(A);
           If (D >= 0) And DcPrep(D) Then
           Begin
             X1 := LPX(D, X1); Y1 := LPY(D, Y1); X2 := LPX(D, X2); Y2 := LPY(D, Y2);
             NormRect(X1, Y1, X2, Y2);
             EllipsePts(X1, Y1, X2 - 1, Y2 - 1);
             ShapePoly(D, True);
           End;
           Ret(1);
         End;
    25, 372 :
      Begin                                                      { FloodFill, ExtFloodFill }
        If O = 372 Then E := AW Else E := 0;
        C := AL; Y := AI; X := AI; A := AW; D := DcOf(A);
        If D >= 0 Then GFlood(D, X, Y, C, E = 1);
        Ret(1);
      End;
    27 : Begin                                                   { Rectangle }
           Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; D := DcOf(A);
           If D >= 0 Then ShapeRect(D, X1, Y1, X2, Y2);
           Ret(1);
         End;
    28 : Begin                                                   { RoundRect }
           H := AI; E := AI; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; D := DcOf(A);
           If (D >= 0) And DcPrep(D) Then
           Begin
             X1 := LPX(D, X1); Y1 := LPY(D, Y1); X2 := LPX(D, X2); Y2 := LPY(D, Y2);
             NormRect(X1, Y1, X2, Y2);
             RoundPts(X1, Y1, X2, Y2, LenX(D, E), LenY(D, H));
             ShapePoly(D, True);
           End;
           Ret(1);
         End;
    29 : Begin                                                   { PatBlt }
           R := AL; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; D := DcOf(A);
           Ret(Ord(GBlt(D, X1, Y1, X2, Y2, -1, 0, 0, 0, 0, R)));
         End;
    30 : Begin A := AW; D := DcOf(A); If D < 0 Then Ret(0) Else Begin SaveDc_(D); Ret(DcSaveN[D]); End; End;
    31 : Begin                                                   { SetPixel }
           C := AL; Y := AI; X := AI; A := AW; D := DcOf(A);
           If (D >= 0) And DcBegin(D) Then
           Begin
             CurRop := 13;
             X := LPX(D, X); Y := LPY(D, Y);
             TPix(X, Y, Nearest(C));
             TDone(X, Y, X + 1, Y + 1);
           End;
           Ret(VgaRGB[Nearest(C)]);
         End;
    32 : Begin Y := AI; X := AI; A := AW; G := GOf(A);
           If G >= 0 Then Begin GA[G] := GA[G] + X; GC[G] := GC[G] + X; GB[G] := GB[G] + Y; GD[G] := GD[G] + Y; End;
           Ret(2);
         End;
    33 : Begin                                                   { TextOut }
           N := AI; B := AL; Y := AI; X := AI; A := AW; D := DcOf(A);
           If D >= 0 Then
           Begin
             If N > 255 Then N := 255;
             GTextOut(D, X, Y, StrArg(B, N));
           End;
           Ret(1);
         End;
    34 : Begin                                                   { BitBlt }
           R := AL; Y1 := AI; X1 := AI; C := AW; Dd := AI; E := AI; Y := AI; X := AI; A := AW;
           Ret(Ord(GBlt(DcOf(A), X, Y, E, Dd, DcOf(C), X1, Y1, E, Dd, R)));
         End;
    35 : Begin                                                   { StretchBlt }
           R := AL; H := AI; F2 := AI; Y1 := AI; X1 := AI; C := AW; Dd := AI; E := AI; Y := AI; X := AI; A := AW;
           Ret(Ord(GBlt(DcOf(A), X, Y, E, Dd, DcOf(C), X1, Y1, F2, H, R)));
         End;
    36, 37 :
      Begin                                                      { Polygon, Polyline }
        N := AI; B := AL; A := AW; D := DcOf(A);
        If (D >= 0) And DcPrep(D) And (Lin(B) <> 0) Then
        Begin
          LoadPts(D, Lin(B), N);
          ShapePoly(D, O = 36);
        End;
        Ret(1);
      End;
    450 : Begin                                                  { PolyPolygon }
            N := AI; C := Lin(AL); B := Lin(AL); A := AW; D := DcOf(A);
            If (D >= 0) And (B <> 0) And (C <> 0) And DcPrep(D) Then
              For I := 0 To N - 1 Do
              Begin
                K := S16(RdW(C + I * 2));
                LoadPts(D, B, K);
                ShapePoly(D, True);
                B := B + K * 4;
              End;
            Ret(1);
          End;
    38 : Begin                                                   { Escape }
           E := AL; Dd := AL; C := AI; B := AI; A := AW;
           Ret(0);
         End;
    39 : Begin B := AI; A := AW; D := DcOf(A); If D >= 0 Then RestoreDc_(D, B); Ret(1); End;
    40, 41, 42, 43 :
      Begin                                                      { FillRgn, FrameRgn, InvertRgn, PaintRgn }
        If O = 41 Then Begin Y := AI; X := AI; End;
        If (O = 40) Or (O = 41) Then C := AW Else C := 0;
        B := AW; A := AW; D := DcOf(A); G := GOf(B);
        If (D >= 0) And (G >= 0) Then
        Begin
          E := LongInt(@Rb);
          WrW(E, GA[G]); WrW(E + 2, GB[G]); WrW(E + 4, GC[G]); WrW(E + 6, GD[G]);
          Case O Of
            40 : GFillRect(D, E, C);
            41 : GFrameRect(D, E, C);
            42 : GInvertRect(D, E);
            43 : GFillRect(D, E, DcBrush[D]);
          End;
        End;
        Ret(1);
      End;
    44 : Begin                                                   { SelectClipRgn }
           B := AW; A := AW; D := DcOf(A);
           If D >= 0 Then
           Begin
             If B = 0 Then DcClipOn[D] := False Else Dummy := SelectObj(D, B);
           End;
           Ret(2);
         End;
    45 : Begin B := AW; A := AW; Ret(SelectObj(DcOf(A), B)); End;      { SelectObject }
    47 : Begin E := AW; C := AW; B := AW; A := AW; Ret(CombineR(A, B, C, E)); End;
    48 : Begin                                                   { CreateBitmap }
           E := AL; Dd := AW; C := AW; B := AI; A := AI;
           If C * Dd = 1 Then G := NewBitmap(A, B, 1) Else G := NewBitmap(A, B, 4);
           If G < 0 Then Begin Ret(0); Exit; End;
           If Lin(E) <> 0 Then BmpSetBits(G, Lin(E), 1000000);
           Ret(GdiBase + G);
         End;
    49 : Begin                                                   { CreateBitmapIndirect }
           A := Lin(AL);
           If A = 0 Then Begin Ret(0); Exit; End;
           If RdB(A + 8) * RdB(A + 9) = 1 Then G := NewBitmap(RdW(A + 2), RdW(A + 4), 1)
           Else G := NewBitmap(RdW(A + 2), RdW(A + 4), 4);
           If G < 0 Then Begin Ret(0); Exit; End;
           If Lin(RdL(A + 10)) <> 0 Then BmpSetBits(G, Lin(RdL(A + 10)), 1000000);
           Ret(GdiBase + G);
         End;
    50 : Begin                                                   { CreateBrushIndirect }
           A := Lin(AL);
           G := NewGdi(OB_BRUSH);
           If (G < 0) Or (A = 0) Then Begin Ret(0); Exit; End;
           GStyle[G] := RdW(A); GColor[G] := RdL(A + 2); GA[G] := RdW(A + 6);
           If GStyle[G] = 3 Then GBits[G] := RdW(A + 6);
           Ret(GdiBase + G);
         End;
    51, 156 :
      Begin                                                      { CreateCompatibleBitmap }
        C := AI; B := AI; A := AW; D := DcOf(A);
        If (D >= 0) And (BmpOf(D) >= 0) And (GC[BmpOf(D)] = 1) Then G := NewBitmap(B, C, 1)
        Else G := NewBitmap(B, C, 4);
        If G < 0 Then Ret(0) Else Ret(GdiBase + G);
      End;
    52 : Begin                                                   { CreateCompatibleDC }
           A := AW;
           D := NewDC(0, False);
           If D < 0 Then Begin Ret(0); Exit; End;
           DcBmp[D] := MonoBmp1;
           DcWin[D] := -1;
           Ret(DCBase + D);
         End;
    53, 153 :
      Begin                                                      { CreateDC, CreateIC }
        E := AL; Dd := AL; C := AL; B := AL;
        S := UpStr(FarStr(B));
        If S = 'DISPLAY' Then
        Begin
          D := NewDC(1, False);
          If D < 0 Then Ret(0) Else Ret(DCBase + D);
        End
        Else Ret(0);
      End;
    54 : Begin Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; Ret(RgnNew(X1, Y1, X2, Y2)); End;
    55, 65 : Begin A := Lin(AL); If A = 0 Then Ret(0) Else Ret(RgnNew(S16(RdW(A)), S16(RdW(A + 2)), S16(RdW(A + 4)), S16(RdW(A + 6)))); End;
    64 : Begin Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; Ret(RgnNew(X1, Y1, X2, Y2)); End;
    444 : Begin E := AI; E := AI; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; Ret(RgnNew(X1, Y1, X2, Y2)); End;
    63, 451 :
      Begin                                                      { CreatePolygonRgn, CreatePolyPolygonRgn }
        E := AI;
        If O = 451 Then Begin N := AI; C := AL; End;
        If O = 63 Then N := AI;
        A := Lin(AL);
        If O = 451 Then
        Begin
          K := 0;
          For I := 0 To N - 1 Do K := K + RdW(Lin(C) + I * 2);
          N := K;
        End;
        X1 := 32767; Y1 := 32767; X2 := -32768; Y2 := -32768;
        For I := 0 To N - 1 Do
          If A <> 0 Then
          Begin
            X1 := Min(X1, S16(RdW(A + I * 4))); Y1 := Min(Y1, S16(RdW(A + I * 4 + 2)));
            X2 := Max(X2, S16(RdW(A + I * 4))); Y2 := Max(Y2, S16(RdW(A + I * 4 + 2)));
          End;
        If X1 > X2 Then Ret(RgnNew(0, 0, 0, 0)) Else Ret(RgnNew(X1, Y1, X2, Y2));
      End;
    56 : Begin                                                   { CreateFont }
           F2 := AL; E := AW; E := AW; E := AW; E := AW; E := AW;
           K := AW; J := AW; I := AW; C := AI; B := AI; B := AI; B := AI; A := AI;
           Ret(NewFont(Abs(A), C, I, J, K, FarStr(F2)));
         End;
    57 : Begin                                                   { CreateFontIndirect }
           A := Lin(AL);
           If A = 0 Then Begin Ret(0); Exit; End;
           Ret(NewFont(Abs(S16(RdW(A))), RdW(A + 8), RdB(A + 10), RdB(A + 11), RdB(A + 12), GetZ(A + 18)));
         End;
    58 : Begin                                                   { CreateHatchBrush }
           B := AL; A := AW;
           G := NewGdi(OB_BRUSH);
           If G < 0 Then Begin Ret(0); Exit; End;
           GStyle[G] := 2; GColor[G] := B; GA[G] := A;
           Ret(GdiBase + G);
         End;
    60 : Begin                                                   { CreatePatternBrush }
           A := AW;
           G := NewGdi(OB_BRUSH);
           If G < 0 Then Begin Ret(0); Exit; End;
           GStyle[G] := 3; GBits[G] := A;
           Ret(GdiBase + G);
         End;
    445 : Begin                                                  { CreateDIBPatternBrush }
            B := AW; A := AW;
            G := NewGdi(OB_BRUSH);
            If G < 0 Then Begin Ret(0); Exit; End;
            GStyle[G] := 3;
            If SegLin(A, 0) <> 0 Then GBits[G] := BmpFromDib(SegLin(A, 0), 0, B);
            Ret(GdiBase + G);
          End;
    61 : Begin                                                   { CreatePen }
           C := AL; B := AI; A := AI;
           G := NewGdi(OB_PEN);
           If G < 0 Then Begin Ret(0); Exit; End;
           GStyle[G] := A; GWidth[G] := B; GColor[G] := C;
           Ret(GdiBase + G);
         End;
    62 : Begin                                                   { CreatePenIndirect }
           A := Lin(AL);
           G := NewGdi(OB_PEN);
           If (G < 0) Or (A = 0) Then Begin Ret(0); Exit; End;
           GStyle[G] := RdW(A); GWidth[G] := S16(RdW(A + 2)); GColor[G] := RdL(A + 6);
           Ret(GdiBase + G);
         End;
    66 : Begin                                                   { CreateSolidBrush }
           A := AL;
           G := NewGdi(OB_BRUSH);
           If G < 0 Then Begin Ret(0); Exit; End;
           GStyle[G] := 0; GColor[G] := A;
           Ret(GdiBase + G);
         End;
    67, 99 :
      Begin                                                      { DPtoLP, LPtoDP }
        N := AI; B := Lin(AL); A := AW; D := DcOf(A);
        If (D >= 0) And (B <> 0) Then
          For I := 0 To N - 1 Do
          Begin
            X := S16(RdW(B + I * 4)); Y := S16(RdW(B + I * 4 + 2));
            If O = 67 Then PutPt(B + I * 4, DPX(D, X), DPY(D, Y)) Else PutPt(B + I * 4, LPX(D, X), LPY(D, Y));
          End;
        Ret(1);
      End;
    68 : Begin A := AW; D := DcOf(A); If D >= 0 Then FreeDC(D); Ret(1); End;     { DeleteDC }
    69 : Begin                                                   { DeleteObject }
           A := AW; G := GOf(A);
           If (G >= 0) And (GStock[G] = 0) Then
           Begin
             DelGdi(G);
             Ret(1);
           End
           Else Ret(Ord(G >= 0));
         End;
    70, 330 : Begin                                              { EnumFonts, EnumFontFamilies }
                E := AL; C := AL; B := AL; A := AW;
                EnumFontsCall(C, E, O = 330);
              End;
    71 : Begin E := AL; C := AL; B := AW; A := AW; Ret(0); End;
    72 : Begin B := GOf(AW); A := GOf(AW);
           If (A >= 0) And (B >= 0) And (GA[A] = GA[B]) And (GB[A] = GB[B]) And (GC[A] = GC[B]) And (GD[A] = GD[B]) Then Ret(1) Else Ret(0);
         End;
    74 : Begin                                                   { GetBitmapBits }
           C := AL; B := AL; A := AW; G := GOf(A);
           If (G >= 0) And (Lin(C) <> 0) Then Ret(BmpGetBits(G, Lin(C), B)) Else Ret(0);
         End;
    106 : Begin                                                  { SetBitmapBits }
            C := AL; B := AL; A := AW; G := GOf(A);
            If (G >= 0) And (Lin(C) <> 0) Then
            Begin
              BmpSetBits(G, Lin(C), B);
              Ret(B);
            End
            Else Ret(0);
          End;
    75 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcBkC[D]) Else Ret(0); End;
    76 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcBkMode[D]) Else Ret(0); End;
    77 : Begin                                                   { GetClipBox }
           B := Lin(AL); A := AW; D := DcOf(A);
           If (D < 0) Or (B = 0) Then Begin Ret(0); Exit; End;
           If DcBegin(D) Then
           Begin
             WrW(B, DPX(D, ZX1)); WrW(B + 2, DPY(D, ZY1)); WrW(B + 4, DPX(D, ZX2)); WrW(B + 6, DPY(D, ZY2));
             Ret(2);
           End
           Else
           Begin
             MemFill(B, 8, 0);
             Ret(1);
           End;
         End;
    78 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcX[D], DcY[D])) Else Ret(0); End;
    470 : Begin B := Lin(AL); A := AW; D := DcOf(A); If D >= 0 Then PutPt(B, DcX[D], DcY[D]); Ret(1); End;
    79 : Begin A := AW; D := DcOf(A);
           If (D >= 0) And (DcWin[D] > 1) And WUsed[DcWin[D]] Then Ret(MkLong(WCX1[DcWin[D]], WCY1[DcWin[D]])) Else Ret(0);
         End;
    80 : Begin                                                   { GetDeviceCaps }
           B := AW; A := AW;
           Case B Of
             0 : Ret($30A);
             2 : Ret(1);
             4 : Ret(208);
             6 : Ret(156);
             8 : Ret(ScrW);
             10 : Ret(ScrH);
             12 : Ret(1);
             14 : Ret(4);
             16 : Ret(-1);
             18 : Ret(80);
             20 : Ret(0);
             22 : Ret(0);
             24 : Ret(16);
             26 : Ret(35);
             28 : Ret(0);
             30 : Ret($22);
             32 : Ret($08);
             34 : Ret($2234);
             36 : Ret(1);
             38 : Ret($0699);
             40 : Ret(36);
             42 : Ret(36);
             44 : Ret(51);
             88, 90 : Ret(96);
             104, 106 : Ret(0);
             108 : Ret(18);
           Else
             Ret(0);
           End;
         End;
    81 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcMap[D]) Else Ret(0); End;
    82 : Begin C := AL; B := AI; A := AW; Ret(GetObj(A, B, Lin(C))); End;    { GetObject }
    83 : Begin                                                   { GetPixel }
           Y := AI; X := AI; A := AW; D := DcOf(A);
           If (D >= 0) And DcBegin(D) Then Ret(VgaRGB[TGet(LPX(D, X), LPY(D, Y)) And 15]) Else Ret(-1);
         End;
    84 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcPoly[D]) Else Ret(0); End;
    85 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcRop2[D]) Else Ret(0); End;
    86, 89 : Begin A := AW; Ret(0); End;
    87 : Begin A := AW; If (A >= 0) And (A <= 17) Then Ret(StockObj[A]) Else Ret(0); End;
    88 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcStretch[D]) Else Ret(0); End;
    90 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcTxtC[D]) Else Ret(0); End;
    91 : Begin                                                   { GetTextExtent }
           N := AI; B := AL; A := AW; D := DcOf(A);
           If D < 0 Then Begin Ret(0); Exit; End;
           FontSet(GOf(DcFont[D]));
           Ret(MkLong(LenX(D, N * FtCw), LenY(D, FtCh)));
         End;
    471 : Begin                                                  { GetTextExtentPoint }
            C := Lin(AL); N := AI; B := AL; A := AW; D := DcOf(A);
            If D < 0 Then Begin Ret(0); Exit; End;
            FontSet(GOf(DcFont[D]));
            PutPt(C, LenX(D, N * FtCw), LenY(D, FtCh));
            Ret(1);
          End;
    350 : Begin                                                  { GetCharWidth }
            C := Lin(AL); B := AW; A := AW; Dd := AW; D := DcOf(Dd);
            If D >= 0 Then FontSet(GOf(DcFont[D]));
            If C <> 0 Then
              For I := A To B Do WrW(C + (I - A) * 2, FtCw);
            Ret(1);
          End;
    92 : Begin                                                   { GetTextFace }
           C := AL; B := AI; A := AW; D := DcOf(A);
           If D < 0 Then Begin Ret(0); Exit; End;
           G := GOf(DcFont[D]);
           If G >= 0 Then S := GName(G) Else S := 'System';
           RetStr(C, B, S);
         End;
    93 : Begin B := AL; A := AW; D := DcOf(A); If D >= 0 Then PutTm(D, Lin(B)); Ret(Ord(D >= 0)); End;
    94 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcVEx[D], DcVEy[D])) Else Ret(0); End;
    95 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcVOx[D], DcVOy[D])) Else Ret(0); End;
    96 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcWEx[D], DcWEy[D])) Else Ret(0); End;
    97 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcWOx[D], DcWOy[D])) Else Ret(0); End;
    472, 473, 474, 475 :
      Begin
        B := Lin(AL); A := AW; D := DcOf(A);
        If D >= 0 Then
          Case O Of
            472 : PutPt(B, DcVEx[D], DcVEy[D]);
            473 : PutPt(B, DcVOx[D], DcVOy[D]);
            474 : PutPt(B, DcWEx[D], DcWEy[D]);
            475 : PutPt(B, DcWOx[D], DcWOy[D]);
          End;
        Ret(1);
      End;
    476, 477, 480, 482, 479, 481 :
      Begin
        E := Lin(AL); Y := AI; X := AI; A := AW; D := DcOf(A);
        If D < 0 Then Begin Ret(0); Exit; End;
        Case O Of
          476 : Begin PutPt(E, DcVOx[D], DcVOy[D]); DcVOx[D] := DcVOx[D] + X; DcVOy[D] := DcVOy[D] + Y; End;
          477 : Begin PutPt(E, DcWOx[D], DcWOy[D]); DcWOx[D] := DcWOx[D] + X; DcWOy[D] := DcWOy[D] + Y; End;
          480 : Begin PutPt(E, DcVOx[D], DcVOy[D]); DcVOx[D] := X; DcVOy[D] := Y; End;
          482 : Begin PutPt(E, DcWOx[D], DcWOy[D]); DcWOx[D] := X; DcWOy[D] := Y; End;
          479 : Begin PutPt(E, DcVEx[D], DcVEy[D]); If (DcMap[D] >= 7) And (X <> 0) And (Y <> 0) Then Begin DcVEx[D] := X; DcVEy[D] := Y; End; IsoAdjust(D); End;
          481 : Begin PutPt(E, DcWEx[D], DcWEy[D]); If (DcMap[D] >= 7) And (X <> 0) And (Y <> 0) Then Begin DcWEx[D] := X; DcWEy[D] := Y; End; IsoAdjust(D); End;
        End;
        Ret(1);
      End;
    100 : Begin                                                  { LineDDA }
            E := AL; C := AL; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI;
            N := Max(Abs(X2 - X1), Abs(Y2 - Y1));
            For I := 0 To N - 1 Do
            Begin
              CArg[0] := X1 + (X2 - X1) * I Div N; CArg[1] := Y1 + (Y2 - Y1) * I Div N;
              CArg[2] := E Shr 16; CArg[3] := E And $FFFF;
              Dummy := Call16(C, TkInst[CurT], 4);
            End;
          End;
    101 : Begin Y := AI; X := AI; A := AW; G := GOf(A);
            If G >= 0 Then Begin GA[G] := GA[G] + X; GC[G] := GC[G] + X; GB[G] := GB[G] + Y; GD[G] := GD[G] + Y; Ret(RgnType(G)); End
            Else Ret(0);
          End;
    103 : Begin Y := AI; X := AI; A := AW; D := DcOf(A);
            If (D >= 0) And DcBegin(D) Then
            Begin
              X := LPX(D, X); Y := LPY(D, Y);
              Ret(Ord((X >= ZX1) And (X < ZX2) And (Y >= ZY1) And (Y < ZY2)));
            End
            Else Ret(0);
          End;
    104 : Begin B := Lin(AL); A := AW; D := DcOf(A);
            If (D >= 0) And (B <> 0) And DcBegin(D) Then
            Begin
              LRect(D, B, X1, Y1, X2, Y2);
              Ret(Ord((X2 > ZX1) And (X1 < ZX2) And (Y2 > ZY1) And (Y1 < ZY2)));
            End
            Else Ret(0);
          End;
    128 : Begin                                                  { MulDiv }
            C := AI; B := AI; A := AI;
            If C = 0 Then Ret(-1)
            Else Ret(Round(A * 1.0 * B / C));
          End;
    134 : Begin B := Lin(AL); A := AW; G := GOf(A);
            If (G >= 0) And (B <> 0) Then
            Begin
              WrW(B, GA[G]); WrW(B + 2, GB[G]); WrW(B + 4, GC[G]); WrW(B + 6, GD[G]);
              Ret(RgnType(G));
            End
            Else Ret(0);
          End;
    148 : Begin Y := AI; X := AI; A := AW; D := DcOf(A); If D >= 0 Then Begin Ret(MkLong(DcBrOx[D], DcBrOy[D])); DcBrOx[D] := X; DcBrOy[D] := Y; End; End;
    149 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(MkLong(DcBrOx[D], DcBrOy[D])) Else Ret(0); End;
    469 : Begin B := Lin(AL); A := AW; D := DcOf(A); If D >= 0 Then PutPt(B, DcBrOx[D], DcBrOy[D]); Ret(1); End;
    150 : Begin A := AW; Ret(1); End;
    154 : Begin B := AL; A := AW; Ret(VgaRGB[Nearest(B)]); End;
    161 : Begin Y := AI; X := AI; A := AW; G := GOf(A);
            If G >= 0 Then Ret(Ord((X >= GA[G]) And (X < GC[G]) And (Y >= GB[G]) And (Y < GD[G]))) Else Ret(0);
          End;
    162 : Begin A := AW; Ret(0); End;
    468 : Begin B := Lin(AL); A := AW; PutPt(B, 0, 0); Ret(1); End;
    163, 478 : Begin If O = 478 Then E := AL; C := AI; B := AI; A := AW; Ret(0); End;
    172 : Begin Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; G := GOf(A);
            If G >= 0 Then Begin GA[G] := X1; GB[G] := Y1; GC[G] := X2; GD[G] := Y2; End;
          End;
    181 : Begin B := Lin(AL); A := AW; G := GOf(A);
            If (G >= 0) And (B <> 0) Then
              Ret(Ord((S16(RdW(B + 4)) > GA[G]) And (S16(RdW(B)) < GC[G]) And (S16(RdW(B + 6)) > GB[G]) And (S16(RdW(B + 2)) < GD[G])))
            Else Ret(0);
          End;
    345 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcAlign[D]) Else Ret(0); End;
    346 : Begin B := AW; A := AW; D := DcOf(A); If D >= 0 Then Begin Ret(DcAlign[D]); DcAlign[D] := B; End Else Ret(0); End;
    351 : Begin                                                  { ExtTextOut }
            E := AL; N := AI; B := AL; C := Lin(AL); F2 := AW; Y := AI; X := AI; A := AW; D := DcOf(A);
            If D < 0 Then Begin Ret(0); Exit; End;
            If ((F2 And ETO_OPAQUE) <> 0) And (C <> 0) And DcBegin(D) Then
            Begin
              LRect(D, C, X1, Y1, X2, Y2);
              CurRop := 13;
              BrKind := 0; BrCol := Nearest(DcBkC[D]); BrNull := False;
              TFillBr(X1, Y1, X2, Y2);
            End;
            If N > 255 Then N := 255;
            If (N > 0) And (B <> 0) Then
            Begin
              If ((F2 And ETO_CLIPPED) <> 0) And (C <> 0) Then
              Begin
                LRect(D, C, X1, Y1, X2, Y2);
                K := Ord(DcClipOn[D]);
                H := DcBkMode[D];
                If DcClipOn[D] Then
                Begin
                  I := DcCx1[D]; J := DcCy1[D]; Dd := DcCx2[D]; R := DcCy2[D];
                  DcCx1[D] := Max(I, X1); DcCy1[D] := Max(J, Y1); DcCx2[D] := Min(Dd, X2); DcCy2[D] := Min(R, Y2);
                End
                Else
                Begin
                  DcClipOn[D] := True;
                  DcCx1[D] := X1; DcCy1[D] := Y1; DcCx2[D] := X2; DcCy2[D] := Y2;
                End;
                If (F2 And ETO_OPAQUE) <> 0 Then DcBkMode[D] := 1;
                GTextOut(D, X, Y, StrArg(B, N));
                If K = 0 Then DcClipOn[D] := False
                Else
                Begin
                  DcCx1[D] := I; DcCy1[D] := J; DcCx2[D] := Dd; DcCy2[D] := R;
                End;
                DcBkMode[D] := H;
              End
              Else
              Begin
                If (F2 And ETO_OPAQUE) <> 0 Then
                Begin
                  K := DcBkMode[D];
                  DcBkMode[D] := 1;
                  GTextOut(D, X, Y, StrArg(B, N));
                  DcBkMode[D] := K;
                End
                Else GTextOut(D, X, Y, StrArg(B, N));
              End;
            End;
            Ret(1);
          End;
    360 : Begin                                                  { CreatePalette }
            A := Lin(AL);
            G := NewGdi(OB_PAL);
            If (G < 0) Or (A = 0) Then Begin Ret(0); Exit; End;
            N := RdW(A + 2);
            If N > 256 Then N := 256;
            GA[G] := N;
            GetMem(Pointer(GBits[G]), 1024);
            MemCopy(A + 4, GBits[G], N * 4);
            Ret(GdiBase + G);
          End;
    363, 364 : Begin                                             { Get/SetPaletteEntries }
                 E := Lin(AL); C := AW; B := AW; A := AW; G := GOf(A);
                 If (G < 0) Or (E = 0) Or (GBits[G] = 0) Then Begin Ret(0); Exit; End;
                 If B + C > GA[G] Then C := GA[G] - B;
                 If C < 0 Then C := 0;
                 If O = 363 Then MemCopy(GBits[G] + B * 4, E, C * 4) Else MemCopy(E, GBits[G] + B * 4, C * 4);
                 Ret(C);
               End;
    361 : Begin C := AW; B := AW; A := AW; Ret(SelectObj(DcOf(A), B)); End;
    362, 365, 366 : Begin A := AW; Ret(0); End;
    367 : Begin E := AL; C := AW; B := AW; A := AW; Ret(0); End;
    368 : Begin B := AW; A := AW; Ret(1); End;
    370 : Begin                                                  { GetNearestPaletteIndex }
            B := AL; A := AW; G := GOf(A);
            If (G < 0) Or (GBits[G] = 0) Then Begin Ret(Nearest(B)); Exit; End;
            K := 0; E := $7FFFFFFF;
            For I := 0 To GA[G] - 1 Do
            Begin
              X := Abs(RdB(GBits[G] + I * 4) - (B And $FF)) + Abs(RdB(GBits[G] + I * 4 + 1) - ((B Shr 8) And $FF)) +
                   Abs(RdB(GBits[G] + I * 4 + 2) - ((B Shr 16) And $FF));
              If X < E Then Begin E := X; K := I; End;
            End;
            Ret(K);
          End;
    373, 374 : Begin If O = 373 Then B := AW; A := AW; Ret(1); End;
    375 : Begin E := AL; C := AW; B := AW; A := AW; Ret(0); End;
    377, 379, 380, 378, 382 : Begin
                                If O = 377 Then E := AL;
                                A := AW;
                                Ret(-1);
                              End;
    381 : Begin B := AL; A := AW; Ret(-1); End;
    439 : Begin                                                  { StretchDIBits }
            R := AL; K := AW; E := AL; C := AL; H := AI; F2 := AI; Y1 := AI; X1 := AI; Dd := AI; I := AI; Y := AI; X := AI; A := AW;
            If Lin(E) <> 0 Then J := Abs(RdL(Lin(E) + 8)) Else J := 0;
            Ret(GDibDraw(DcOf(A), X, Y, I, Dd, X1, J - Y1 - H, F2, H, Lin(C), Lin(E), K, R, 0, 0));
          End;
    443 : Begin                                                  { SetDIBitsToDevice }
            K := AW; E := AL; C := AL; N := AW; J := AW; Y1 := AI; X1 := AI; Dd := AI; I := AI; Y := AI; X := AI; A := AW;
            { Y1 est compte depuis le bas de l'image }
            B := Lin(E);
            If B <> 0 Then H := Abs(RdL(B + 8)) Else H := 0;
            Ret(GDibDraw(DcOf(A), X, Y, I, Dd, X1, H - Y1 - Dd, I, Dd, Lin(C), B, K, $CC0020, J, N));
          End;
    440 : Begin                                                  { SetDIBits }
            K := AW; E := AL; C := AL; N := AW; J := AW; B := AW; A := AW; G := GOf(B);
            If (G >= 0) And (Lin(E) <> 0) Then
            Begin
              DibToBmp(G, Lin(E), Lin(C), K, J, N);
              Ret(N);
            End
            Else Ret(0);
          End;
    441 : Begin                                                  { GetDIBits }
            K := AW; E := AL; C := AL; N := AW; J := AW; B := AW; A := AW; G := GOf(B);
            Ret(GGetDib(G, J, N, Lin(C), Lin(E)));
          End;
    442 : Begin                                                  { CreateDIBitmap }
            K := AW; E := AL; C := AL; B := AL; F2 := AL; A := AW;
            X := Lin(F2);
            If X = 0 Then Begin Ret(0); Exit; End;
            If RdW(X + 14) = 1 Then G := NewBitmap(RdL(X + 4), Abs(RdL(X + 8)), 1)
            Else G := NewBitmap(RdL(X + 4), Abs(RdL(X + 8)), 4);
            If G < 0 Then Begin Ret(0); Exit; End;
            If ((B And 4) <> 0) And (Lin(E) <> 0) And (Lin(C) <> 0) Then DibToBmp(G, Lin(E), Lin(C), K, 0, 0);
            Ret(GdiBase + G);
          End;
    411 : Begin A := AW; D := DcOf(A); If D >= 0 Then Ret(DcFont[D]) Else Ret(0); End;
    461 : Begin B := AW; A := AW; Ret(1); End;
    462 : Begin A := AW; G := GOf(A); If G >= 0 Then Ret(GKind[G]) Else Ret(0); End;
    484, 485 : Begin
                 E := Lin(AL); Y2 := AI; Y1 := AI; X2 := AI; X1 := AI; A := AW; D := DcOf(A);
                 If (D >= 0) And (X2 <> 0) And (Y2 <> 0) Then
                 Begin
                   If O = 484 Then
                   Begin
                     PutPt(E, DcVEx[D], DcVEy[D]);
                     DcVEx[D] := DcVEx[D] * X1 Div X2; DcVEy[D] := DcVEy[D] * Y1 Div Y2;
                   End
                   Else
                   Begin
                     PutPt(E, DcWEx[D], DcWEy[D]);
                     DcWEx[D] := DcWEx[D] * X1 Div X2; DcWEy[D] := DcWEy[D] * Y1 Div Y2;
                   End;
                 End;
                 Ret(1);
               End;
  Else
    Ret(0);
    Log('GDI.' + IStr(O) + ' non implant'#130'e');
  End;
End;

{ ==================================================================== }
{ Partie 8 (suite) - USER : fenetres, messages, menus, dialogues        }
{ ==================================================================== }

Var
  CursorCount, CurCursor, DblClickMs : LongInt;
  ClipOpen : Boolean;
  ClipH : Array[0..15] Of LongInt;     { autres formats du presse-papiers (handle global) }
  ClipF : Array[0..15] Of LongInt;
  HookN : LongInt;

Procedure WRect(A, X1, Y1, X2, Y2 : LongInt);
Begin
  If A = 0 Then Exit;
  WrW(A, X1); WrW(A + 2, Y1); WrW(A + 4, X2); WrW(A + 6, Y2);
End;

Function RL(A : LongInt) : LongInt; Begin RL := S16(RdW(A)); End;
Function RT(A : LongInt) : LongInt; Begin RT := S16(RdW(A + 2)); End;
Function RR(A : LongInt) : LongInt; Begin RR := S16(RdW(A + 4)); End;
Function RB(A : LongInt) : LongInt; Begin RB := S16(RdW(A + 6)); End;

Function OrgX(W : LongInt) : LongInt;
Begin
  If W > 1 Then OrgX := WCX1[W] Else OrgX := 0;
End;

Function OrgY(W : LongInt) : LongInt;
Begin
  If W > 1 Then OrgY := WCY1[W] Else OrgY := 0;
End;

{ ---- appels de rappel ---- }

Function CallEnum(Proc, H, Lp : LongInt) : LongInt;
Begin
  CArg[0] := H; CArg[1] := Lp Shr 16; CArg[2] := Lp And $FFFF;
  CallEnum := Call16(Proc, TkInst[CurT], 3) And $FFFF;
End;

Procedure EnumList(Parent, Proc, Lp, Task : LongInt);
Var L : Array[0..MaxWin] Of LongInt; N, C, I : LongInt;
Begin
  N := 0;
  C := WChild[Parent];
  While (C <> 0) And (N <= MaxWin) Do
  Begin
    L[N] := HW(C);
    Inc(N);
    C := WNext[C];
  End;
  Ret(1);
  For I := 0 To N - 1 Do
    If WOf(L[I]) > 0 Then
      If (Task < 0) Or (WTask[WOf(L[I])] = Task) Then
        If CallEnum(Proc, L[I], Lp) = 0 Then Exit;
End;

Function EnumKids(Parent, Proc, Lp : LongInt) : Boolean;
Var L : Array[0..63] Of LongInt; N, C, I : LongInt;
Begin
  EnumKids := True;
  N := 0;
  C := WChild[Parent];
  While (C <> 0) And (N < 64) Do
  Begin
    L[N] := HW(C);
    Inc(N);
    C := WNext[C];
  End;
  For I := 0 To N - 1 Do
    If WOf(L[I]) > 0 Then
    Begin
      If CallEnum(Proc, L[I], Lp) = 0 Then
      Begin
        EnumKids := False;
        Exit;
      End;
      If WOf(L[I]) > 0 Then
        If Not EnumKids(WOf(L[I]), Proc, Lp) Then
        Begin
          EnumKids := False;
          Exit;
        End;
    End;
End;

{ ---- defilement ---- }

Procedure SbSet(W, Bar, Mn, Mx, Ps : LongInt; Redraw : Boolean);
Var B, Had, Has : Boolean;
Begin
  If Bar = 2 Then
  Begin
    WSbMin[W, 0] := Mn; WSbMax[W, 0] := Mx; WSbPos[W, 0] := Ps;
    If Redraw Then InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
    Exit;
  End;
  If (Bar < 0) Or (Bar > 1) Then Exit;
  WSbMin[W, Bar] := Mn; WSbMax[W, Bar] := Mx;
  If Ps < Mn Then Ps := Mn;
  If Ps > Mx Then Ps := Mx;
  WSbPos[W, Bar] := Ps;
  B := Bar = 1;
  If B Then Had := (WStyle[W] And WS_VSCROLL) <> 0 Else Had := (WStyle[W] And WS_HSCROLL) <> 0;
  Has := Mx > Mn;
  If Had <> Has Then
  Begin
    If B Then
    Begin
      If Has Then WStyle[W] := WStyle[W] Or WS_VSCROLL Else WStyle[W] := WStyle[W] And Not WS_VSCROLL;
    End
    Else
    Begin
      If Has Then WStyle[W] := WStyle[W] Or WS_HSCROLL Else WStyle[W] := WStyle[W] And Not WS_HSCROLL;
    End;
    MoveWin(W, WX1[W], WY1[W], WX2[W], WY2[W], True);
    Exit;
  End;
  If Redraw And WVisible(W) Then
  Begin
    MapCheck;
    DrawScrollBar(W, Bar);
  End;
End;

Procedure ScrollWin(W, Dx, Dy : LongInt; MoveKids : Boolean);
Var C : LongInt;
Begin
  If W <= 1 Then Exit;
  If MoveKids Then
  Begin
    C := WChild[W];
    While C <> 0 Do
    Begin
      MoveWin(C, WX1[C] + Dx, WY1[C] + Dy, WX2[C] + Dx, WY2[C] + Dy, False);
      C := WNext[C];
    End;
  End;
  If CaretW = W Then
  Begin
    HideCaretNow;
    CaretX := CaretX + Dx; CaretY := CaretY + Dy;
  End;
  InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
End;

{ ---- presse-papiers ---- }

Function ClipSlot(F : LongInt; Make : Boolean) : LongInt;
Var I : LongInt;
Begin
  ClipSlot := -1;
  For I := 0 To 15 Do
    If (ClipF[I] = F) And (ClipH[I] <> 0) Then
    Begin
      ClipSlot := I;
      Exit;
    End;
  If Make Then
    For I := 0 To 15 Do
      If ClipH[I] = 0 Then
      Begin
        ClipF[I] := F;
        ClipSlot := I;
        Exit;
      End;
End;

{ ---- accelerateurs ---- }

Function TransAccel(W, Acc : LongInt) : Boolean;
Var A, K, Fl, Ev, Id, Sh : LongInt; Virt : Boolean;
Begin
  TransAccel := False;
  If (Acc <= 0) Or (Acc > MaxRes) Or (W <= 0) Then Exit;
  A := ResAddr[Acc - 1];
  If A = 0 Then Exit;
  If (MsgM <> WM_KEYDOWN) And (MsgM <> WM_SYSKEYDOWN) And (MsgM <> WM_CHAR) And (MsgM <> WM_SYSCHAR) Then Exit;
  For K := 0 To 255 Do
  Begin
    Fl := RdB(A + K * 5); Ev := RdW(A + K * 5 + 1); Id := RdW(A + K * 5 + 3);
    Virt := (Fl And 1) <> 0;
    If Virt And ((MsgM = WM_KEYDOWN) Or (MsgM = WM_SYSKEYDOWN)) And (Ev = MsgWp) Then
    Begin
      Sh := 0;
      If KeyDown[VK_SHIFT] Then Sh := Sh Or 4;
      If KeyDown[VK_CONTROL] Then Sh := Sh Or 8;
      If KeyDown[VK_MENU] Then Sh := Sh Or $10;
      If (Fl And $1C) = Sh Then
      Begin
        Dummy := SendMsg(W, WM_COMMAND, Id, MkLong(0, 1));
        TransAccel := True;
        Exit;
      End;
    End
    Else If Not Virt And ((MsgM = WM_CHAR) Or (MsgM = WM_SYSCHAR)) And (Ev = MsgWp) Then
    Begin
      If ((Fl And $10) <> 0) = (MsgM = WM_SYSCHAR) Then
      Begin
        Dummy := SendMsg(W, WM_COMMAND, Id, MkLong(0, 1));
        TransAccel := True;
        Exit;
      End;
    End;
    If (Fl And $80) <> 0 Then Exit;
  End;
End;

{ ---- wsprintf ---- }

Function FmtNum(V, Base : LongInt; Upper, Uns : Boolean) : String;
Var S : String; Neg : Boolean; D, U : LongInt;
Begin
  S := '';
  Neg := False;
  If Not Uns And (V < 0) Then
  Begin
    Neg := True;
    V := -V;
  End;
  Repeat
    If Uns Then
    Begin
      U := V;
      If Base = 10 Then
      Begin
        D := (((U Shr 1) Mod 5) * 2 + (U And 1)) Mod 10;
        V := ((U Shr 1) - ((U Shr 1) Mod 5)) Div 5 + Ord(((U Shr 1) Mod 5) * 2 + (U And 1) >= 10);
        V := (U Shr 1) Div 5;
        If ((U Shr 1) Mod 5) * 2 + (U And 1) >= 10 Then Inc(V);
      End
      Else
      Begin
        D := U And (Base - 1);
        If Base = 16 Then V := U Shr 4 Else V := U Shr 3;
      End;
    End
    Else
    Begin
      D := V Mod Base;
      V := V Div Base;
    End;
    If D < 10 Then S := Chr(48 + D) + S
    Else If Upper Then S := Chr(55 + D) + S
    Else S := Chr(87 + D) + S;
  Until V = 0;
  If Neg Then S := '-' + S;
  FmtNum := S;
End;

Var
  WsO, WsN : LongInt;

Procedure WsPut(Ch : LongInt);
Begin
  If WsN < 1023 Then
  Begin
    WrB(WsO + WsN, Ch);
    Inc(WsN);
  End;
End;

Procedure WsPutS(T : String);
Var K : LongInt;
Begin
  For K := 1 To Length(T) Do WsPut(Ord(T[K]));
End;

{ Out, Fmt : 16:16 ; Args : adresse lineaire des arguments }
Function WsPrintf(Out, Fmt, Args : LongInt) : LongInt;
Var A, C, W, Pr, V : LongInt; S : String; Left, Zero, Long : Boolean; Pad : Char;
Begin
  WsPrintf := 0;
  A := Lin(Fmt); WsO := Lin(Out);
  If (A = 0) Or (WsO = 0) Then Exit;
  WsN := 0;
  While RdB(A) <> 0 Do
  Begin
    C := RdB(A);
    Inc(A);
    If C <> Ord('%') Then
    Begin
      WsPut(C);
      Continue;
    End;
    Left := False; Zero := False; Long := False; W := 0; Pr := -1;
    If RdB(A) = Ord('-') Then Begin Left := True; Inc(A); End;
    If RdB(A) = Ord('#') Then Inc(A);
    If RdB(A) = Ord('0') Then Begin Zero := True; Inc(A); End;
    While (RdB(A) >= 48) And (RdB(A) <= 57) Do
    Begin
      W := W * 10 + RdB(A) - 48;
      Inc(A);
    End;
    If RdB(A) = Ord('.') Then
    Begin
      Inc(A);
      Pr := 0;
      While (RdB(A) >= 48) And (RdB(A) <= 57) Do
      Begin
        Pr := Pr * 10 + RdB(A) - 48;
        Inc(A);
      End;
    End;
    If (RdB(A) = Ord('l')) Or (RdB(A) = Ord('L')) Then Begin Long := True; Inc(A); End;
    C := RdB(A);
    Inc(A);
    S := '';
    Case Chr(C) Of
      'd', 'i', 'u', 'x', 'X' :
        Begin
          If Long Then
          Begin
            V := RdL(Args); Args := Args + 4;
          End
          Else
          Begin
            V := RdW(Args); Args := Args + 2;
            If (Chr(C) = 'd') Or (Chr(C) = 'i') Then V := S16(V);
          End;
          Case Chr(C) Of
            'd', 'i' : S := FmtNum(V, 10, False, False);
            'u' : S := FmtNum(V, 10, False, Long);
            'x' : S := FmtNum(V, 16, False, True);
            'X' : S := FmtNum(V, 16, True, True);
          End;
        End;
      'c' : Begin S := Chr(RdW(Args) And 255); Args := Args + 2; End;
      's' : Begin
              S := FarStr(RdL(Args)); Args := Args + 4;
              If (Pr >= 0) And (Length(S) > Pr) Then S := Copy(S, 1, Pr);
            End;
      '%' : S := '%';
    Else
      S := Chr(C);
    End;
    If Zero And Not Left Then Pad := '0' Else Pad := ' ';
    If Left Then
    Begin
      WsPutS(S);
      While W > Length(S) Do
      Begin
        WsPut(32);
        Dec(W);
      End;
    End
    Else
    Begin
      If (Pad = '0') And (Length(S) > 0) And (S[1] = '-') And (W > Length(S)) Then
      Begin
        WsPut(Ord('-'));
        S := Copy(S, 2, 255);
        Dec(W);
      End;
      While W > Length(S) Do
      Begin
        WsPut(Ord(Pad));
        Dec(W);
      End;
      WsPutS(S);
    End;
  End;
  WrB(WsO + WsN, 0);
  WsPrintf := WsN;
End;

{ ---- messages ---- }

Procedure GetMessageApi;
Var A, H, Lo, Hi : LongInt;
Begin
  Hi := AW; Lo := AW; H := AW; A := AL;
  If GetMsg(H, Lo, Hi) Then Ret(1) Else Ret(0);
  PutMsgStruct(Lin(A));
End;

Procedure PeekMessageApi;
Var A, H, Lo, Hi, Fl, T : LongInt;
Begin
  Fl := AW; Hi := AW; Lo := AW; H := AW; A := AL;
  T := CurT;
  If (CaretW <> 0) And WUsed[CaretW] And (WTask[CaretW] = T) Then CaretTick;
  If GetMsgOnce(T, H, Lo, Hi, (Fl And 1) <> 0) Then
  Begin
    PutMsgStruct(Lin(A));
    Ret(1);
  End
  Else
  Begin
    If (Fl And 2) = 0 Then TaskYield(1);
    Ret(0);
  End;
End;

Function MapPtsApi(From, To_, A, N : LongInt) : LongInt;
Var Dx, Dy, I : LongInt;
Begin
  Dx := OrgX(From) - OrgX(To_); Dy := OrgY(From) - OrgY(To_);
  For I := 0 To N - 1 Do
  Begin
    WrW(A + I * 4, S16(RdW(A + I * 4)) + Dx);
    WrW(A + I * 4 + 2, S16(RdW(A + I * 4 + 2)) + Dy);
  End;
  MapPtsApi := MkLong(Dx, Dy);
End;

Procedure SetWinPos(W, After, X, Y, Cx, Cy, Fl : LongInt);
Var Px, Py, A : LongInt;
Begin
  If W <= 1 Then Exit;
  If IsChild_(W) Then
  Begin
    Px := OrgX(WParent[W]); Py := OrgY(WParent[W]);
  End
  Else
  Begin
    Px := 0; Py := 0;
  End;
  If (Fl And 2) <> 0 Then
  Begin
    X := WX1[W] - Px; Y := WY1[W] - Py;
  End;
  If (Fl And 1) <> 0 Then
  Begin
    Cx := WX2[W] - WX1[W]; Cy := WY2[W] - WY1[W];
  End;
  If (Fl And 3) <> 3 Then MoveWin(W, X + Px, Y + Py, X + Px + Cx, Y + Py + Cy, (Fl And 8) = 0);
  If (Fl And 4) = 0 Then
  Begin
    A := WOf(After);
    If (After = 0) Or (After = $FFFF) Then ZTop(W)
    Else If After = 1 Then
    Begin
      Unlink(W);
      LinkAt(W, WParent[W], False);
      MapDirty := True;
      Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
    End
    Else If A > 0 Then
    Begin
      Unlink(W);
      LinkAfter(W, A);
      MapDirty := True;
      Expose(WX1[W], WY1[W], WX2[W], WY2[W]);
    End;
  End;
  If (Fl And $40) <> 0 Then ShowWin(W, 5);
  If (Fl And $80) <> 0 Then ShowWin(W, 0);
  If ((Fl And $10) = 0) And Not IsChild_(W) And ((WStyle[W] And WS_VISIBLE) <> 0) Then SetActive(W, False);
End;

Function DlgFromRes(Inst, Name, Owner, Proc, Param : LongInt; Modal : Boolean) : LongInt;
Var M, R, D : LongInt;
Begin
  DlgFromRes := -1;
  M := ModOfHandle(Inst);
  If M < 0 Then Exit;
  R := FindRes(M, Name, RT_DIALOG);
  If R = 0 Then
  Begin
    Log('Boite de dialogue introuvable');
    Exit;
  End;
  D := CreateDlg(Inst, ResAddr[R - 1], Owner, Proc, Param);
  If Modal Then DlgFromRes := RunModal(D, WOf(Owner))
  Else DlgFromRes := HW(D);
End;

Procedure CheckRadio(D, First, Last, Id : LongInt);
Var I, C : LongInt;
Begin
  For I := First To Last Do
  Begin
    C := DlgItem(D, I);
    If C <> 0 Then Dummy := SendMsg(C, $401, Ord(I = Id), 0);
  End;
End;

Function MenuState(H, Id, Fl : LongInt) : LongInt;
Var K, Im, P : LongInt;
Begin
  K := MenuFind(H, Id, Fl, Im, P);
  If K < 0 Then MenuState := -1
  Else If (MiFlags[K] And MF_POPUP) <> 0 Then MenuState := (MnN[MnOf(MiId[K])] Shl 8) Or (MiFlags[K] And $FF)
  Else MenuState := MiFlags[K] And $FFFF;
End;

Function MenuTextArg(Fl, P : LongInt) : String;
Begin
  If (Fl And (MF_BITMAP Or MF_OWNERDRAW Or MF_SEPARATOR)) <> 0 Then MenuTextArg := ''
  Else MenuTextArg := FarStr(P);
End;

Procedure MenuChanged(H : LongInt);
Var W : LongInt;
Begin
  For W := 2 To MaxWin Do
    If WUsed[W] And (WMenu[W] = H) And Not IsChild_(W) And WVisible(W) Then
    Begin
      MapCheck;
      DrawMenuBar(W);
    End;
End;

Procedure InvalApi(W, A : LongInt; Erase : Boolean);
Begin
  If W = 0 Then
  Begin
    For W := 2 To MaxWin Do
      If WUsed[W] Then InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], Erase);
    Exit;
  End;
  If W <= 1 Then Exit;
  If A = 0 Then InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], Erase)
  Else InvalW(W, WCX1[W] + RL(A), WCY1[W] + RT(A), WCX1[W] + RR(A), WCY1[W] + RB(A), Erase);
End;

Procedure ValidApi(W, A : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If (W <= 1) Or Not WUpd[W] Then Exit;
  If A = 0 Then
  Begin
    WUpd[W] := False;
    Exit;
  End;
  X1 := WCX1[W] + RL(A); Y1 := WCY1[W] + RT(A); X2 := WCX1[W] + RR(A); Y2 := WCY1[W] + RB(A);
  If (X1 <= WUx1[W]) And (Y1 <= WUy1[W]) And (X2 >= WUx2[W]) And (Y2 >= WUy2[W]) Then WUpd[W] := False;
End;

Procedure UpdateWin(W : LongInt);
Var C, N : LongInt;
Begin
  If (W <= 1) Or Not WUsed[W] Then Exit;
  If WUpd[W] And WVisible(W) Then Dummy := SendMsg(W, WM_PAINT, 0, 0);
  If Not WUsed[W] Then Exit;
  C := WChild[W];
  While C <> 0 Do
  Begin
    N := WNext[C];
    UpdateWin(C);
    C := N;
  End;
End;

Function WinLong(W, I : LongInt; Long : Boolean) : LongInt;
Begin
  WinLong := 0;
  If W <= 0 Then Exit;
  If I >= 0 Then
  Begin
    If I > 60 Then Exit;
    If Long Then WinLong := RdL(WExtra[W] + I) Else WinLong := RdW(WExtra[W] + I);
    Exit;
  End;
  Case I Of
    -4 : WinLong := WProc[W];
    -6 : WinLong := WInst[W];
    -8 : If IsChild_(W) Then WinLong := HW(WParent[W]) Else WinLong := HW(WOwner[W]);
    -12 : WinLong := WIdM[W];
    -16 : WinLong := WStyle[W];
    -20 : WinLong := WExStyle[W];
  End;
End;

Function SetWinLong(W, I, V : LongInt; Long : Boolean) : LongInt;
Begin
  SetWinLong := WinLong(W, I, Long);
  If W <= 1 Then Exit;
  If I >= 0 Then
  Begin
    If I > 60 Then Exit;
    If Long Then WrL(WExtra[W] + I, V) Else WrW(WExtra[W] + I, V);
    Exit;
  End;
  Case I Of
    -4 : WProc[W] := V;
    -6 : WInst[W] := V And $FFFF;
    -8 : If Not IsChild_(W) Then WOwner[W] := WOf(V);
    -12 : WIdM[W] := V And $FFFF;
    -16 : Begin
            If Long Then WStyle[W] := V Else WStyle[W] := (WStyle[W] And LongInt($FFFF0000)) Or (V And $FFFF);
            CalcClient(W);
          End;
    -20 : WExStyle[W] := V;
  End;
End;

Function ClassLong(C, I : LongInt; Long : Boolean) : LongInt;
Begin
  ClassLong := 0;
  If (C < 0) Or Not ClsUsed[C] Then Exit;
  If I >= 0 Then
  Begin
    If I > 60 Then Exit;
    If Long Then ClassLong := RdL(ClsExtra[C] + I) Else ClassLong := RdW(ClsExtra[C] + I);
    Exit;
  End;
  Case I Of
    -8 : ClassLong := ClsMenu[C];
    -10 : ClassLong := ClsBrush[C];
    -12 : ClassLong := ClsCursor[C];
    -14 : ClassLong := ClsIcon[C];
    -16 : ClassLong := ClsInst[C];
    -18 : ClassLong := ClsCbWnd[C];
    -20 : ClassLong := ClsCbCls[C];
    -24 : ClassLong := ClsProc[C];
    -26 : ClassLong := ClsStyle[C];
    -32 : ClassLong := $C000 + C;
  End;
End;

Function SetClassLong_(C, I, V : LongInt; Long : Boolean) : LongInt;
Begin
  SetClassLong_ := ClassLong(C, I, Long);
  If (C < 0) Or Not ClsUsed[C] Then Exit;
  If I >= 0 Then
  Begin
    If I > 60 Then Exit;
    If Long Then WrL(ClsExtra[C] + I, V) Else WrW(ClsExtra[C] + I, V);
    Exit;
  End;
  Case I Of
    -8 : ClsMenu[C] := V;
    -10 : ClsBrush[C] := V And $FFFF;
    -12 : ClsCursor[C] := V And $FFFF;
    -14 : ClsIcon[C] := V And $FFFF;
    -24 : ClsProc[C] := V;
    -26 : ClsStyle[C] := V And $FFFF;
  End;
End;

Function ClassOfW(W : LongInt) : LongInt;
Begin
  If W > 0 Then ClassOfW := WClass[W] Else ClassOfW := -1;
End;

Function SysMetric(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : SysMetric := ScrW;
    1 : SysMetric := ScrH;
    2, 3, 20, 21 : SysMetric := SbW;
    4 : SysMetric := CapH;
    5, 6 : SysMetric := 1;
    7, 8 : SysMetric := 4;
    9, 10 : SysMetric := SbW;
    11, 12, 13, 14 : SysMetric := 32;
    15 : SysMetric := MenuH;
    16 : SysMetric := ScrW;
    17 : SysMetric := ScrH - CapH;
    19 : SysMetric := 1;
    28, 29 : SysMetric := 100;
    30, 31 : SysMetric := 18;
    32, 33 : SysMetric := 4;
    34 : SysMetric := 100;
    35 : SysMetric := 26;
    36, 37 : SysMetric := 4;
    38, 39 : SysMetric := 76;
    41 : SysMetric := 1;
    43 : SysMetric := 3;
  Else
    SysMetric := 0;
  End;
End;

Function KeyStateOf(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  V := V And 255;
  If KeyDown[V] Then R := R Or $8000;
  If (V = 1) And ((MouseBtn And 1) <> 0) Then R := R Or $8000;
  If (V = 2) And ((MouseBtn And 2) <> 0) Then R := R Or $8000;
  If (V = 4) And ((MouseBtn And 4) <> 0) Then R := R Or $8000;
  If (V = $14) And ((KeyShift And $40) <> 0) Then R := R Or 1;
  If (V = $90) And ((KeyShift And $20) <> 0) Then R := R Or 1;
  KeyStateOf := R;
End;

Procedure UserApi(O : LongInt);
Var A, B, C, Dd, E, F2, G, I, K, X, Y, W, D, N, R, M, X1, Y1, X2, Y2 : LongInt; S : String;
Begin
  Case O Of
    1 : Begin                                                    { MessageBox }
          E := AW; C := AL; B := AL; A := AW;
          S := FarStr(C);
          If S = '' Then S := 'Erreur';
          Ret(MsgBox(A, FarStr(B), S, E));
        End;
    2 : Begin A := AW; SessionEnd := True; Ret(1); End;
    7 : Begin B := AW; A := AL; SessionEnd := True; Ret(1); End;     { ExitWindows }
    5 : Begin A := AW; Ret(1); End;                              { InitApp }
    6 : Begin A := AI; TkQuit[CurT] := True; TkQuitCode[CurT] := A; End;   { PostQuitMessage }
    10 : Begin E := AL; C := AW; B := AW; A := AW; Ret(SetTimer_(WOf(A), B, C, E)); End;
    12 : Begin B := AW; A := AW; Ret(Ord(KillTimer_(WOf(A), B))); End;
    13, 15 : Ret(KTicks);
    14 : Ret(1000);
    16 : Begin A := AL; Ret(0); End;
    17 : Begin A := Lin(AL); If A <> 0 Then Begin WrW(A, MouseX); WrW(A + 2, MouseY); End; Ret(0); End;
    18 : Begin A := AW; Ret(HW(CaptureW)); CaptureW := WOf(A); End;
    19 : Begin CaptureW := 0; Ret(0); End;
    20 : Begin DblClickMs := AW; Ret(0); End;
    21 : Ret(DblClickMs);
    22 : Begin A := AW; Ret(HW(FocusW)); If A = 0 Then SetFocusW(0) Else If WOf(A) > 0 Then SetFocusW(WOf(A)); End;
    23 : Ret(HW(FocusW));
    24, 25, 26 :
      Begin                                                     { RemoveProp, GetProp, SetProp }
        C := 0;
        If O = 26 Then C := AW;
        B := AL; A := AW;
        W := WOf(A);
        If W <= 0 Then Begin Ret(0); Exit; End;
        If (B Shr 16) = 0 Then K := B And $FFFF Else K := AtomAdd(FarStr(B));
        N := -1;
        For I := 0 To 3 Do
          If (N < 0) And (WPropA[W, I] = K) Then N := I;
        Case O Of
          24 : If N >= 0 Then Begin Ret(WPropV[W, N]); WPropA[W, N] := 0; End Else Ret(0);
          25 : If N >= 0 Then Ret(WPropV[W, N]) Else Ret(0);
          26 : Begin
                 If N < 0 Then
                   For I := 0 To 3 Do
                     If (N < 0) And (WPropA[W, I] = 0) Then N := I;
                 If N < 0 Then Ret(0)
                 Else
                 Begin
                   WPropA[W, N] := K; WPropV[W, N] := C;
                   Ret(1);
                 End;
               End;
        End;
      End;
    27 : Begin B := AL; A := AW; Ret(-1); End;
    28, 29 :
      Begin                                                     { ClientToScreen, ScreenToClient }
        B := Lin(AL); A := AW; W := WOf(A);
        If (B <> 0) And (W > 0) Then
        Begin
          If O = 28 Then K := 1 Else K := -1;
          WrW(B, S16(RdW(B)) + K * OrgX(W)); WrW(B + 2, S16(RdW(B + 2)) + K * OrgY(W));
        End;
      End;
    30 : Begin A := AL; Ret(HW(WinAt(S16(A), S16(A Shr 16)))); End;
    191 : Begin                                                 { ChildWindowFromPoint }
            B := AL; A := AW; W := WOf(A);
            X := S16(B) + OrgX(W); Y := S16(B Shr 16) + OrgY(W);
            K := WinAt(X, Y);
            While (K > 1) And IsChild_(K) And (WParent[K] <> W) Do K := WParent[K];
            If (K > 1) And (WParent[K] = W) Then Ret(HW(K)) Else Ret(A);
          End;
    31 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(Ord((WStyle[W] And WS_MINIMIZE) <> 0)) Else Ret(0); End;
    272 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(Ord((WStyle[W] And WS_MAXIMIZE) <> 0)) Else Ret(0); End;
    32 : Begin B := Lin(AL); A := AW; W := WOf(A); If W > 0 Then WRect(B, WX1[W], WY1[W], WX2[W], WY2[W]); End;
    33 : Begin B := Lin(AL); A := AW; W := WOf(A); If W > 0 Then WRect(B, 0, 0, WCX2[W] - WCX1[W], WCY2[W] - WCY1[W]); End;
    34 : Begin                                                  { EnableWindow }
           B := AW; A := AW; W := WOf(A);
           If W <= 1 Then Begin Ret(0); Exit; End;
           Ret(Ord((WStyle[W] And WS_DISABLED) <> 0));
           If (B <> 0) = ((WStyle[W] And WS_DISABLED) <> 0) Then
           Begin
             If B <> 0 Then WStyle[W] := WStyle[W] And Not WS_DISABLED Else WStyle[W] := WStyle[W] Or WS_DISABLED;
             If (B = 0) And (FocusW = W) Then SetFocusW(0);
             Dummy := SendMsg(W, WM_ENABLE, Ord(B <> 0), 0);
             If WUsed[W] Then InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
           End;
         End;
    35 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(Ord((WStyle[W] And WS_DISABLED) = 0)) Else Ret(0); End;
    36 : Begin C := AI; B := AL; A := AW; W := WOf(A); If W > 0 Then Ret(SendMsg(W, WM_GETTEXT, C, B)) Else Ret(0); End;
    37 : Begin B := AL; A := AW; W := WOf(A); If W > 0 Then Dummy := SendMsg(W, WM_SETTEXT, 0, B); End;
    38 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(SendMsg(W, WM_GETTEXTLENGTH, 0, 0)) Else Ret(0); End;
    39 : Begin B := AL; A := AW; W := WOf(A); If W > 0 Then Ret(BeginPaintW(W, B)) Else Ret(0); End;
    40 : Begin B := AL; A := AW; W := WOf(A); If W > 0 Then EndPaintW(W, B); End;
    41, 452 :
      Begin                                                     { CreateWindow(Ex) }
        F2 := AL; E := AW; Dd := AW; C := AW; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI;
        R := AL; B := AL; A := AL;
        If O = 452 Then K := AL Else K := 0;
        W := CreateWin(K, A, B, R, X1, Y1, X2, Y2, C, Dd, E, F2);
        Ret(HW(W));
      End;
    42 : Begin                                                  { ShowWindow }
           B := AW; A := AW; W := WOf(A);
           If W <= 1 Then Begin Ret(0); Exit; End;
           Ret(Ord((WStyle[W] And WS_VISIBLE) <> 0));
           ShowWin(W, B);
         End;
    43 : Begin A := AW; W := WOf(A); If W > 1 Then ShowWin(W, 6); End;
    44 : Begin A := AW; W := WOf(A); If W > 1 Then ShowWin(W, 9); Ret(1); End;
    45 : Begin A := AW; W := WOf(A); If W > 1 Then ZTop(W); Ret(1); End;
    46 : Begin                                                  { GetParent }
           A := AW; W := WOf(A);
           If W <= 1 Then Ret(0)
           Else If IsChild_(W) Then Ret(HW(WParent[W]))
           Else Ret(HW(WOwner[W]));
         End;
    47 : Begin A := AW; Ret(Ord(WOf(A) > 0)); End;
    48 : Begin                                                  { IsChild }
           B := AW; A := AW; W := WOf(B); K := WOf(A);
           R := 0;
           While (W > 1) And IsChild_(W) Do
           Begin
             W := WParent[W];
             If W = K Then R := 1;
           End;
           Ret(R);
         End;
    49 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(Ord(WVisible(W))) Else Ret(0); End;
    50 : Begin                                                  { FindWindow }
           B := AL; A := AL;
           R := 0;
           W := WChild[1];
           While (W <> 0) And (R = 0) Do
           Begin
             If ((A = 0) Or (UpStr(ClassName_(A)) = ClsName[WClass[W]])) And ((B = 0) Or (FarStr(B) = WText(W))) Then R := HW(W);
             W := WNext[W];
           End;
           Ret(R);
         End;
    52 : Begin
           R := 0;
           W := WChild[1];
           While W <> 0 Do
           Begin
             If ((WStyle[W] And WS_POPUP) <> 0) And ((WStyle[W] And WS_VISIBLE) <> 0) And (WOwner[W] <> 0) Then R := 1;
             W := WNext[W];
           End;
           Ret(R);
         End;
    53 : Begin A := AW; W := WOf(A); If W > 1 Then Begin DestroyWin(W); Ret(1); End Else Ret(0); End;
    54 : Begin B := AL; A := AL; EnumList(1, A, B, -1); End;
    55 : Begin C := AL; B := AL; A := AW; W := WOf(A); If W > 0 Then Ret(Ord(EnumKids(W, B, C))) Else Ret(0); End;
    225 : Begin C := AL; B := AL; A := AW; EnumList(1, B, C, TaskOfTdb(A)); End;
    56 : Begin                                                  { MoveWindow }
           R := AW; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := AW; W := WOf(A);
           If W > 1 Then SetWinPos(W, 0, X1, Y1, X2, Y2, $14 Or Ord(R = 0) * 8);
           Ret(1);
         End;
    57 : Begin                                                  { RegisterClass }
           A := Lin(AL);
           If A = 0 Then Begin Ret(0); Exit; End;
           S := ClassName_(RdL(A + 22));
           K := FindClass(S, RdW(A + 10));
           If (K >= 0) And Not ClsGlobal[K] Then
           Begin
             Ret(0);
             Exit;
           End;
           K := AddClass(S, RdW(A), RdL(A + 2), S16(RdW(A + 6)), S16(RdW(A + 8)), RdW(A + 10), RdW(A + 12), RdW(A + 14),
                         RdW(A + 16), RdL(A + 18), (RdW(A) And CS_GLOBALCLASS) <> 0);
           If K >= 0 Then Ret($C000 + K) Else Ret(0);
         End;
    403 : Begin                                                 { UnregisterClass }
            B := AW; A := AL;
            K := FindClass(ClassName_(A), B);
            If (K >= 0) And Not ClsGlobal[K] Then
            Begin
              ClsUsed[K] := False;
              Ret(1);
            End
            Else Ret(0);
          End;
    404 : Begin                                                 { GetClassInfo }
            C := Lin(AL); B := AL; A := AW;
            K := FindClass(ClassName_(B), A);
            If K < 0 Then K := FindClass(ClassName_(B), 0);
            If (K < 0) Or (C = 0) Then Begin Ret(0); Exit; End;
            WrW(C, ClsStyle[K]); WrL(C + 2, ClsProc[K]); WrW(C + 6, ClsCbCls[K]); WrW(C + 8, ClsCbWnd[K]);
            WrW(C + 10, ClsInst[K]); WrW(C + 12, ClsIcon[K]); WrW(C + 14, ClsCursor[K]); WrW(C + 16, ClsBrush[K]);
            WrL(C + 18, ClsMenu[K]); WrL(C + 22, B);
            Ret(1);
          End;
    58 : Begin C := AI; B := AL; A := AW; W := WOf(A); If W > 0 Then RetStr(B, C, ClsName[WClass[W]]) Else Ret(0); End;
    59 : Begin A := AW; Ret(HW(ActiveW)); If WOf(A) > 1 Then SetActive(WOf(A), False); End;
    60 : Ret(HW(ActiveW));
    61 : Begin                                                  { ScrollWindow }
           E := AL; Dd := AL; C := AI; B := AI; A := AW; W := WOf(A);
           If W > 1 Then ScrollWin(W, B, C, Dd = 0);
         End;
    319 : Begin                                                 { ScrollWindowEx }
            F2 := AW; E := AL; G := AW; G := AL; Dd := AL; C := AI; B := AI; A := AW; W := WOf(A);
            If W > 1 Then ScrollWin(W, B, C, (F2 And 1) <> 0);
            Ret(2);
          End;
    221 : Begin E := AL; Dd := AW; C := AL; B := AL; Y := AI; X := AI; A := AW; Ret(1); End;
    62 : Begin                                                  { SetScrollPos }
           R := AW; C := AI; B := AW; A := AW; W := WOf(A);
           If W <= 0 Then Begin Ret(0); Exit; End;
           If B = 2 Then K := 0 Else K := B And 1;
           Ret(WSbPos[W, K]);
           SbSet(W, B, WSbMin[W, K], WSbMax[W, K], C, R <> 0);
         End;
    63 : Begin B := AW; A := AW; W := WOf(A); If W > 0 Then Begin If B = 2 Then B := 0; Ret(WSbPos[W, B And 1]); End Else Ret(0); End;
    64 : Begin                                                  { SetScrollRange }
           R := AW; Dd := AI; C := AI; B := AW; A := AW; W := WOf(A);
           If W > 0 Then
           Begin
             If B = 2 Then K := 0 Else K := B And 1;
             SbSet(W, B, C, Dd, WSbPos[W, K], R <> 0);
           End;
         End;
    65 : Begin                                                  { GetScrollRange }
           Dd := Lin(AL); C := Lin(AL); B := AW; A := AW; W := WOf(A);
           If W > 0 Then
           Begin
             If B = 2 Then K := 0 Else K := B And 1;
             If C <> 0 Then WrW(C, WSbMin[W, K]);
             If Dd <> 0 Then WrW(Dd, WSbMax[W, K]);
           End;
         End;
    267 : Begin                                                 { ShowScrollBar }
            C := AW; B := AW; A := AW; W := WOf(A);
            If W > 1 Then
            Begin
              If (B = 1) Or (B = 3) Then
              Begin
                If C <> 0 Then WStyle[W] := WStyle[W] Or WS_VSCROLL Else WStyle[W] := WStyle[W] And Not WS_VSCROLL;
              End;
              If (B = 0) Or (B = 3) Then
              Begin
                If C <> 0 Then WStyle[W] := WStyle[W] Or WS_HSCROLL Else WStyle[W] := WStyle[W] And Not WS_HSCROLL;
              End;
              If B = 2 Then ShowWin(W, Ord(C <> 0) * 5)
              Else MoveWin(W, WX1[W], WY1[W], WX2[W], WY2[W], True);
            End;
          End;
    482 : Begin C := AW; B := AW; A := AW; Ret(1); End;
    66, 67 :
      Begin                                                     { GetDC, GetWindowDC }
        A := AW; W := WOf(A);
        If A = 0 Then W := 1;
        If W <= 0 Then Begin Ret(0); Exit; End;
        D := NewDC(W, O = 67);
        If D < 0 Then Ret(0) Else Ret(DCBase + D);
      End;
    359 : Begin                                                 { GetDCEx }
            C := AL; B := AW; A := AW; W := WOf(A);
            If A = 0 Then W := 1;
            D := NewDC(W, (C And 1) <> 0);
            If D < 0 Then Ret(0) Else Ret(DCBase + D);
          End;
    68 : Begin B := AW; A := AW; D := DcOf(B); If (D >= 0) And Not DcPaintDC[D] And (DcBmp[D] = 0) Then Begin FreeDC(D); Ret(1); End Else Ret(0); End;
    69 : Begin A := AW; Ret(CurCursor); CurCursor := A; End;
    70 : Begin Y := AI; X := AI; MouseX := X; MouseY := Y; End;
    71 : Begin A := AW; If A <> 0 Then Inc(CursorCount) Else Dec(CursorCount); Ret(CursorCount); End;
    247 : Ret(CurCursor);
    72 : Begin Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; A := Lin(AL); WRect(A, X1, Y1, X2, Y2); End;
    73 : Begin A := Lin(AL); WRect(A, 0, 0, 0, 0); End;
    74 : Begin B := Lin(AL); A := Lin(AL); If (A <> 0) And (B <> 0) Then MemCopy(B, A, 8); End;
    75 : Begin A := Lin(AL); If A = 0 Then Ret(1) Else Ret(Ord((RR(A) <= RL(A)) Or (RB(A) <= RT(A)))); End;
    76 : Begin B := AL; A := Lin(AL);
           X := S16(B); Y := S16(B Shr 16);
           If A = 0 Then Ret(0) Else Ret(Ord((X >= RL(A)) And (X < RR(A)) And (Y >= RT(A)) And (Y < RB(A))));
         End;
    77, 78 :
      Begin                                                     { OffsetRect, InflateRect }
        Y := AI; X := AI; A := Lin(AL);
        If A <> 0 Then
        Begin
          If O = 77 Then WRect(A, RL(A) + X, RT(A) + Y, RR(A) + X, RB(A) + Y)
          Else WRect(A, RL(A) - X, RT(A) - Y, RR(A) + X, RB(A) + Y);
        End;
      End;
    79, 80, 373 :
      Begin                                                     { IntersectRect, UnionRect, SubtractRect }
        C := Lin(AL); B := Lin(AL); A := Lin(AL);
        If (A = 0) Or (B = 0) Or (C = 0) Then Begin Ret(0); Exit; End;
        If O = 79 Then
        Begin
          X1 := Max(RL(B), RL(C)); Y1 := Max(RT(B), RT(C)); X2 := Min(RR(B), RR(C)); Y2 := Min(RB(B), RB(C));
          If (X1 >= X2) Or (Y1 >= Y2) Then Begin WRect(A, 0, 0, 0, 0); Ret(0); End
          Else Begin WRect(A, X1, Y1, X2, Y2); Ret(1); End;
        End
        Else If O = 80 Then
        Begin
          If (RR(B) <= RL(B)) Or (RB(B) <= RT(B)) Then MemCopy(C, A, 8)
          Else If (RR(C) <= RL(C)) Or (RB(C) <= RT(C)) Then MemCopy(B, A, 8)
          Else WRect(A, Min(RL(B), RL(C)), Min(RT(B), RT(C)), Max(RR(B), RR(C)), Max(RB(B), RB(C)));
          Ret(Ord((RR(A) > RL(A)) And (RB(A) > RT(A))));
        End
        Else
        Begin
          MemCopy(B, A, 8);
          Ret(1);
        End;
      End;
    244 : Begin B := Lin(AL); A := Lin(AL); If (A <> 0) And (B <> 0) Then Ret(Ord((RdL(A) = RdL(B)) And (RdL(A + 4) = RdL(B + 4)))) Else Ret(0); End;
    81 : Begin C := AW; B := Lin(AL); A := AW; GFillRect(DcOf(A), B, C); Ret(1); End;
    82 : Begin B := Lin(AL); A := AW; GInvertRect(DcOf(A), B); End;
    83 : Begin C := AW; B := Lin(AL); A := AW; GFrameRect(DcOf(A), B, C); Ret(1); End;
    466 : Begin B := Lin(AL); A := AW; GFocusRect(DcOf(A), B); End;
    84 : Begin Dd := AW; C := AI; B := AI; A := AW; GDrawIcon(DcOf(A), B, C, Dd); Ret(1); End;
    85 : Begin                                                  { DrawText }
           E := AW; Dd := Lin(AL); C := AI; B := AL; A := AW;
           Ret(GDrawText(DcOf(A), Lin(B), C, Dd, E));
         End;
    87, 239 :
      Begin                                                     { DialogBox(Param) }
        If O = 239 Then E := AL Else E := 0;
        Dd := AL; C := AW; B := AL; A := AW;
        Ret(DlgFromRes(A, B, C, Dd, E, True));
      End;
    218, 240 :
      Begin                                                     { DialogBoxIndirect(Param) }
        If O = 240 Then E := AL Else E := 0;
        Dd := AL; C := AW; B := AW; A := AW;
        W := CreateDlg(A, SegLin(B, 0), C, Dd, E);
        Ret(RunModal(W, WOf(C)));
      End;
    89, 241 :
      Begin                                                     { CreateDialog(Param) }
        If O = 241 Then E := AL Else E := 0;
        Dd := AL; C := AW; B := AL; A := AW;
        Ret(DlgFromRes(A, B, C, Dd, E, False));
      End;
    219, 242 :
      Begin                                                     { CreateDialogIndirect(Param) }
        If O = 242 Then E := AL Else E := 0;
        Dd := AL; C := AW; B := AL; A := AW;
        Ret(HW(CreateDlg(A, Lin(B), C, Dd, E)));
      End;
    88 : Begin B := AI; A := AW; EndDlg(WOf(A), B); Ret(1); End;
    90 : Begin                                                  { IsDialogMessage }
           B := Lin(AL); A := AW;
           If B = 0 Then Begin Ret(0); Exit; End;
           GetMsgStruct(B);
           Ret(Ord(IsDlgMsg(WOf(A))));
         End;
    91 : Begin B := AW; A := AW; W := WOf(A); If W > 0 Then Ret(HW(DlgItem(W, B))) Else Ret(0); End;
    92 : Begin C := AL; B := AW; A := AW; K := DlgItem(WOf(A), B); If K > 0 Then Dummy := SendMsg(K, WM_SETTEXT, 0, C); End;
    93 : Begin Dd := AI; C := AL; B := AW; A := AW; K := DlgItem(WOf(A), B); If K > 0 Then Ret(SendMsg(K, WM_GETTEXT, Dd, C)) Else Ret(0); End;
    94 : Begin                                                  { SetDlgItemInt }
           Dd := AW; C := AW; B := AW; A := AW; K := DlgItem(WOf(A), B);
           If Dd <> 0 Then S := IStr(S16(C)) Else S := IStr(C);
           If K > 0 Then
           Begin
             E := XMark;
             Dummy := SendMsg(K, WM_SETTEXT, 0, XStr(S));
             XRelease(E);
           End;
         End;
    95 : Begin                                                  { GetDlgItemInt }
           Dd := AW; C := Lin(AL); B := AW; A := AW; K := DlgItem(WOf(A), B);
           If K > 0 Then S := Trim(WText(K)) Else S := '';
           R := ValInt(S, -99999999);
           If (R = -99999999) Or ((Dd = 0) And (R < 0)) Or (R > 65535) Or (R < -32768) Then
           Begin
             If C <> 0 Then WrW(C, 0);
             Ret(0);
           End
           Else
           Begin
             If C <> 0 Then WrW(C, 1);
             Ret(R);
           End;
         End;
    96 : Begin Dd := AW; C := AW; B := AW; A := AW; CheckRadio(WOf(A), B, C, Dd); Ret(1); End;
    97 : Begin C := AW; B := AW; A := AW; K := DlgItem(WOf(A), B); If K > 0 Then Dummy := SendMsg(K, $401, C, 0); End;
    98 : Begin B := AW; A := AW; K := DlgItem(WOf(A), B); If K > 0 Then Ret(SendMsg(K, $400, 0, 0)) Else Ret(0); End;
    99, 422 : Begin                                             { DlgDirSelect(Ex) }
                If O = 422 Then Begin C := AW; B := AI; End Else Begin C := AW; B := 128; End;
                Dd := AL; A := AW;
                K := DlgItem(WOf(A), C);
                S := '';
                If K > 0 Then S := LbStr(K, CD(K, 16));
                If (Length(S) > 2) And (S[1] = '[') Then
                Begin
                  S := Copy(S, 2, Length(S) - 2);
                  If (Length(S) = 3) And (S[1] = '-') Then S := Chr(Ord(S[2]) - 32) + ':'
                  Else S := S + '\';
                  PutZ(Lin(Dd), S, B);
                  Ret(1);
                End
                Else
                Begin
                  PutZ(Lin(Dd), S, B);
                  Ret(0);
                End;
              End;
    100 : Begin                                                 { DlgDirList }
            E := AW; Dd := AW; C := AW; B := AL; A := AW;
            W := WOf(A);
            S := FarStr(B);
            If S = '' Then S := '*.*';
            K := DlgItem(W, C);
            If K > 0 Then
            Begin
              Dummy := ListProc(K, $405, 0, 0);
              Dummy := LbDir(K, E, S);
              InvalW(K, WCX1[K], WCY1[K], WCX2[K], WCY2[K], True);
            End;
            X := DlgItem(W, Dd);
            If X > 0 Then
            Begin
              S := FullPath(S);
              SetWStr(X, UpStr(DirName(S)));
              InvalW(X, WCX1[X], WCY1[X], WCX2[X], WCY2[X], True);
            End;
            Ret(1);
          End;
    101 : Begin                                                 { SendDlgItemMessage }
            E := AL; Dd := AW; C := AW; B := AW; A := AW;
            K := DlgItem(WOf(A), B);
            If K > 0 Then Ret(SendMsg(K, C, Dd, E)) Else Ret(0);
          End;
    102, 454 :
      Begin                                                     { AdjustWindowRect(Ex) }
        If O = 454 Then E := AL Else E := 0;
        C := AW; B := AL; A := Lin(AL);
        If A <> 0 Then
        Begin
          X1 := RL(A); Y1 := RT(A); X2 := RR(A); Y2 := RB(A);
          AdjustRect(B, E, C <> 0, X1, Y1, X2, Y2);
          WRect(A, X1, Y1, X2, Y2);
        End;
      End;
    103 : Begin B := Lin(AL); A := AW; If B <> 0 Then WRect(B, RL(B) * 2, RT(B) * 2, RR(B) * 2, RB(B) * 2); End;
    104 : Begin A := AW; Dummy := DosBeep(880, 60); End;
    105 : Begin B := AW; A := AW; Ret(0); End;
    106, 249 : Begin A := AW; Ret(KeyStateOf(A)); End;
    107 : Begin E := AL; C := AW; B := AW; A := AW; W := WOf(A); If W > 0 Then Ret(DefWnd(W, B, C, E)) Else Ret(0); End;
    108 : GetMessageApi;
    109 : PeekMessageApi;
    110 : Begin                                                 { PostMessage }
            E := AL; C := AW; B := AW; A := AW;
            If A = $FFFF Then
            Begin
              W := WChild[1];
              While W <> 0 Do
              Begin
                Dummy := Ord(PostMsg(W, B, C, E));
                W := WNext[W];
              End;
              Ret(1);
            End
            Else If A = 0 Then Ret(Ord(PostMsgT(CurT, 0, B, C, E)))
            Else Ret(Ord(PostMsg(WOf(A), B, C, E)));
          End;
    116 : Begin E := AL; C := AW; B := AW; A := AW; Ret(Ord(PostMsgT(TaskOfTdb(A), 0, B, C, E))); End;
    111 : Begin                                                 { SendMessage }
            E := AL; C := AW; B := AW; A := AW;
            If A = $FFFF Then
            Begin
              W := WChild[1];
              While W <> 0 Do
              Begin
                K := WNext[W];
                Dummy := SendMsg(W, B, C, E);
                W := K;
              End;
              Ret(0);
            End
            Else
            Begin
              W := WOf(A);
              If W > 0 Then Ret(SendMsg(W, B, C, E)) Else Ret(0);
            End;
          End;
    112 : Begin TaskYield(10); Ret(1); End;                     { WaitMessage }
    113 : Begin A := Lin(AL); If A <> 0 Then Begin GetMsgStruct(A); Ret(Ord(TranslateMsg(MsgW, MsgM, MsgWp, MsgLp))); End; End;
    114 : Begin A := Lin(AL); If A <> 0 Then Begin GetMsgStruct(A); Ret(DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime)); End; End;
    115 : Begin A := AL; End;
    118, 145 : Begin A := AL; Ret(AtomAdd(FarStr(A))); End;     { RegisterWindowMessage }
    146 : Begin C := AI; B := AL; A := AW; RetStr(B, C, AtomName(A)); End;
    119 : Ret(MsgPt);
    120 : Ret(MsgTime);
    121 : Begin B := AL; A := AI; Inc(HookN); Ret(MkLong(HookN, $7FFF)); End;
    234 : Begin B := AL; A := AI; Ret(1); End;
    235 : Begin E := AL; C := AW; B := AI; A := AL; Ret(0); End;
    291 : Begin E := AW; C := AW; B := AL; A := AI; Inc(HookN); Ret(MkLong(HookN, $7FFF)); End;
    292 : Begin A := AL; Ret(1); End;
    293 : Begin E := AL; C := AW; B := AI; A := AL; Ret(0); End;
    122 : Begin                                                 { CallWindowProc }
            E := AL; C := AW; B := AW; A := AW; F2 := AL;
            Ret(CallProc(F2, WOf(A), B, C, E));
          End;
    123 : Begin B := AI; A := AL; Ret(0); End;
    124 : Begin A := AW; UpdateWin(WOf(A)); End;
    125 : Begin C := AW; B := AL; A := AW; InvalApi(WOf(A), Lin(B), C <> 0); End;
    126 : Begin
            C := AW; B := AW; A := AW; G := GOf(B);
            W := WOf(A);
            If (G >= 0) And (W > 1) Then InvalW(W, WCX1[W] + GA[G], WCY1[W] + GB[G], WCX1[W] + GC[G], WCY1[W] + GD[G], C <> 0)
            Else InvalApi(W, 0, C <> 0);
          End;
    127 : Begin B := AL; A := AW; ValidApi(WOf(A), Lin(B)); End;
    128 : Begin B := AW; A := AW; ValidApi(WOf(A), 0); End;
    290 : Begin                                                 { RedrawWindow }
            Dd := AW; C := AW; B := AL; A := AW; W := WOf(A);
            If A = 0 Then W := 0;
            If (Dd And 1) <> 0 Then InvalApi(W, Lin(B), (Dd And 4) <> 0);
            If (Dd And $100) <> 0 Then UpdateWin(W);
            Ret(1);
          End;
    129 : Begin B := AI; A := AW; Ret(ClassLong(ClassOfW(WOf(A)), B, False)); End;
    130 : Begin C := AW; B := AI; A := AW; Ret(SetClassLong_(ClassOfW(WOf(A)), B, C, False)); End;
    131 : Begin B := AI; A := AW; Ret(ClassLong(ClassOfW(WOf(A)), B, True)); End;
    132 : Begin C := AL; B := AI; A := AW; Ret(SetClassLong_(ClassOfW(WOf(A)), B, C, True)); End;
    133 : Begin B := AI; A := AW; Ret(WinLong(WOf(A), B, False)); End;
    134 : Begin C := AW; B := AI; A := AW; Ret(SetWinLong(WOf(A), B, C, False)); End;
    135 : Begin B := AI; A := AW; Ret(WinLong(WOf(A), B, True)); End;
    136 : Begin C := AL; B := AI; A := AW; Ret(SetWinLong(WOf(A), B, C, True)); End;
    137 : Begin A := AW; ClipOpen := True; Ret(1); End;
    138 : Begin ClipOpen := False; Ret(1); End;
    139 : Begin
            Clip := '';
            For I := 0 To 15 Do
              If ClipH[I] <> 0 Then
              Begin
                GFree(ClipH[I]);
                ClipH[I] := 0;
              End;
            Ret(1);
          End;
    140, 148, 248 : Ret(0);
    141 : Begin                                                 { SetClipboardData }
            B := AW; A := AW;
            If A = 1 Then
            Begin
              Clip := FarStr(B Shl 16);
              GFree(B);
            End
            Else
            Begin
              I := ClipSlot(A, True);
              If I >= 0 Then
              Begin
                If (ClipH[I] <> 0) And (ClipH[I] <> B) Then GFree(ClipH[I]);
                ClipH[I] := B;
                If BlkOfSel(B) >= 0 Then BlkOwner[BlkOfSel(B)] := -1;
              End;
            End;
            Ret(B);
          End;
    142 : Begin                                                 { GetClipboardData }
            A := AW;
            If (A = 1) Or (A = 7) Then
            Begin
              If Clip = '' Then Begin Ret(0); Exit; End;
              K := GAlloc(0, Length(Clip) + 1, BK_DATA);
              If K <> 0 Then PutZ(SegLin(K, 0), Clip, Length(Clip) + 1);
              Ret(K);
            End
            Else
            Begin
              I := ClipSlot(A, False);
              If I >= 0 Then Ret(ClipH[I]) Else Ret(0);
            End;
          End;
    143 : Begin
            N := Ord(Clip <> '');
            For I := 0 To 15 Do If ClipH[I] <> 0 Then Inc(N);
            Ret(N);
          End;
    144 : Begin
            A := AW;
            R := 0;
            If (A = 0) And (Clip <> '') Then R := 1
            Else
            Begin
              K := 0;
              If (A = 1) Or ((A = 0) And (Clip = '')) Then K := 1;
              For I := 0 To 15 Do
                If (R = 0) And (ClipH[I] <> 0) Then
                Begin
                  If K = 1 Then R := ClipF[I];
                  If ClipF[I] = A Then K := 1;
                End;
            End;
            Ret(R);
          End;
    193 : Begin A := AW; If A = 1 Then Ret(Ord(Clip <> '')) Else Ret(Ord(ClipSlot(A, False) >= 0)); End;
    147 : Begin A := AW; Ret(0); End;
    149 : Begin B := AW; A := AW; Ret(0); End;
    150 : Begin B := AL; A := AW; M := ModOfHandle(A); If M >= 0 Then Ret(LoadMenuRes(M, B)) Else Ret(0); End;
    220 : Begin A := AL; Ret(MenuFromMem(Lin(A))); End;
    151, 415 : Ret(NewMenu);
    152 : Begin A := AW; FreeMenu(A); Ret(1); End;
    358 : Begin A := AW; Ret(Ord(MnOf(A) >= 0)); End;
    153 : Begin                                                 { ChangeMenu }
            E := AW; Dd := AW; C := AL; B := AW; A := AW;
            If (E And $100) <> 0 Then Ret(Ord(MenuInsert(A, -1, E And Not $100, Dd, MenuTextArg(E, C))))
            Else Ret(0);
          End;
    154 : Begin                                                 { CheckMenuItem }
            C := AW; B := AW; A := AW;
            K := MenuFind(A, B, C, X, Y);
            If K < 0 Then Begin Ret(-1); Exit; End;
            Ret(MiFlags[K] And MF_CHECKED);
            If (C And MF_CHECKED) <> 0 Then MiFlags[K] := MiFlags[K] Or MF_CHECKED Else MiFlags[K] := MiFlags[K] And Not MF_CHECKED;
          End;
    155 : Begin                                                 { EnableMenuItem }
            C := AW; B := AW; A := AW;
            K := MenuFind(A, B, C, X, Y);
            If K < 0 Then Begin Ret(-1); Exit; End;
            Ret(MiFlags[K] And 3);
            MiFlags[K] := (MiFlags[K] And Not 3) Or (C And 3);
            If A <> SysMenuH Then MenuChanged(X);
          End;
    156 : Begin B := AW; A := AW; Ret(SysMenuH); End;
    157 : Begin A := AW; W := WOf(A); If (W > 1) And Not IsChild_(W) Then Ret(WMenu[W]) Else Ret(0); End;
    158 : Begin                                                 { SetMenu }
            B := AW; A := AW; W := WOf(A);
            If (W > 1) And Not IsChild_(W) Then
            Begin
              WMenu[W] := B;
              MoveWin(W, WX1[W], WY1[W], WX2[W], WY2[W], True);
              Ret(1);
            End
            Else Ret(0);
          End;
    159 : Begin                                                 { GetSubMenu }
            B := AI; A := AW;
            K := MenuFind(A, B, MF_BYPOSITION, X, Y);
            If (K >= 0) And ((MiFlags[K] And MF_POPUP) <> 0) Then Ret(MiId[K]) Else Ret(0);
          End;
    160 : Begin A := AW; W := WOf(A); If (W > 1) And WVisible(W) Then Begin MapCheck; DrawMenuBar(W); End; End;
    161 : Begin                                                 { GetMenuString }
            E := AW; Dd := AI; C := AL; B := AW; A := AW;
            K := MenuFind(A, B, E, X, Y);
            If K >= 0 Then RetStr(C, Dd, MiTxt(K)) Else RetStr(C, Dd, '');
          End;
    162 : Begin Dd := AW; C := AW; B := AW; A := AW; Ret(1); End;
    163 : Begin                                                 { CreateCaret }
            Dd := AI; C := AI; B := AW; A := AW;
            HideCaretNow;
            CaretW := WOf(A); CaretShow := 0; CaretOn := 0;
            If C <= 0 Then C := 2;
            If Dd <= 0 Then Dd := 16;
            CaretCW := C; CaretCH := Dd;
          End;
    164 : Begin HideCaretNow; CaretW := 0; End;
    165 : Begin Y := AI; X := AI; If CaretOn <> 0 Then CaretXor; CaretX := X; CaretY := Y; End;
    166 : Begin A := AW; If (CaretW <> 0) And ((A = 0) Or (WOf(A) = CaretW)) Then Begin Dec(CaretShow); HideCaretNow; End; End;
    167 : Begin A := AW; If (CaretW <> 0) And ((A = 0) Or (WOf(A) = CaretW)) Then Begin Inc(CaretShow); If CaretShow > 1 Then CaretShow := 1; End; End;
    168 : Begin A := AW; End;
    169 : Ret(530);
    183 : Begin A := Lin(AL); If A <> 0 Then Begin WrW(A, CaretX); WrW(A + 2, CaretY); End; End;
    170 : Begin A := AW; Ret(0); End;
    171 : Begin                                                 { WinHelp }
            E := AL; C := AW; B := AL; A := AW;
            If C <> 2 Then Dummy := MsgBox(A, 'Le syst'#138'me d''aide de Windows (WINHELP) n''est pas disponible dans WIN-OS/2.',
                                          'Aide', $40);
            Ret(1);
          End;
    172 : Begin B := AW; A := AW; If WOf(A) > 1 Then SetActive(WOf(A), False); End;
    173 : Begin B := AL; A := AW; Ret(SysIcon(0)); End;           { LoadCursor }
    174 : Begin B := AL; A := AW; Ret(LoadIconFor(A, B)); End;    { LoadIcon }
    175 : Begin                                                 { LoadBitmap }
            B := AL; A := AW;
            If A = 0 Then Ret(SysBitmap(B And $FFFF))
            Else
            Begin
              M := ModOfHandle(A);
              If M >= 0 Then Ret(BitmapFromRes(M, B)) Else Ret(0);
            End;
          End;
    176 : Begin                                                 { LoadString }
            Dd := AI; C := AL; B := AW; A := AW;
            M := ModOfHandle(A);
            If M >= 0 Then S := LoadStr(M, B) Else S := '';
            RetStr(C, Dd, S);
          End;
    177 : Begin B := AL; A := AW; M := ModOfHandle(A); If M >= 0 Then Ret(FindRes(M, B, RT_ACCELERATOR)) Else Ret(0); End;
    178 : Begin                                                 { TranslateAccelerator }
            C := Lin(AL); B := AW; A := AW;
            If C = 0 Then Begin Ret(0); Exit; End;
            GetMsgStruct(C);
            Ret(Ord(TransAccel(WOf(A), B)));
          End;
    179 : Begin A := AI; Ret(SysMetric(A)); End;
    180 : Begin A := AW; If A <= 20 Then Ret(SysColor[A]) Else Ret(0); End;
    181 : Begin                                                 { SetSysColors }
            C := Lin(AL); B := Lin(AL); A := AI;
            For I := 0 To A - 1 Do
              If (B <> 0) And (C <> 0) And (RdW(B + I * 2) <= 20) Then SysColor[RdW(B + I * 2)] := RdL(C + I * 4);
            SysBrushRefresh;
            MapDirty := True;
            Expose(0, 0, ScrW, ScrH);
            Ret(1);
          End;
    185 : Begin                                                 { GrayString }
            Y2 := AI; X2 := AI; Y := AI; X := AI; N := AI; E := AL; Dd := AL; C := AW; A := AW;
            D := DcOf(A);
            If (D >= 0) And (Dd = 0) And (E <> 0) Then
            Begin
              K := DcTxtC[D];
              DcTxtC[D] := $808080;
              GTextOut(D, X, Y, StrArg(E, N));
              DcTxtC[D] := K;
            End;
            Ret(1);
          End;
    186 : Begin A := AW; Ret(0); End;
    187 : Ret(0);
    188 : Begin A := AW; Ret(0); End;
    189 : Ret(0);
    190 : Begin                                                 { GetUpdateRect }
            C := AW; B := Lin(AL); A := AW; W := WOf(A);
            If (W > 1) And WUpd[W] Then
            Begin
              WRect(B, WUx1[W] - WCX1[W], WUy1[W] - WCY1[W], WUx2[W] - WCX1[W], WUy2[W] - WCY1[W]);
              Ret(1);
            End
            Else
            Begin
              WRect(B, 0, 0, 0, 0);
              Ret(0);
            End;
          End;
    237 : Begin C := AW; B := AW; A := AW; W := WOf(A); If (W > 1) And WUpd[W] Then Ret(2) Else Ret(1); End;
    192 : Ret(0);
    194, 423 : Begin                                            { DlgDirSelectComboBox }
                 If O = 423 Then Begin C := AW; B := AI; End Else Begin C := AW; B := 128; End;
                 Dd := AL; A := AW;
                 K := DlgItem(WOf(A), C);
                 S := '';
                 If (K > 0) And (CD(K, 0) > 0) Then S := LbStr(CD(K, 0), CD(CD(K, 0), 16));
                 PutZ(Lin(Dd), S, B);
                 Ret(0);
               End;
    195 : Begin                                                 { DlgDirListComboBox }
            E := AW; Dd := AW; C := AW; B := AL; A := AW;
            K := DlgItem(WOf(A), C);
            If (K > 0) And (CD(K, 0) > 0) Then
            Begin
              Dummy := ListProc(CD(K, 0), $405, 0, 0);
              Dummy := LbDir(CD(K, 0), E, FarStr(B));
            End;
            Ret(1);
          End;
    196 : Begin                                                 { TabbedTextOut }
            G := AI; F2 := AL; E := AI; N := AI; B := AL; Y := AI; X := AI; A := AW; D := DcOf(A);
            S := ExpandTabs(StrArg(B, N), 8);
            If D >= 0 Then GTextOut(D, X, Y, S);
            Ret(MkLong(Length(S) * 8, 16));
          End;
    197 : Begin
            F2 := AL; E := AI; N := AI; B := AL; A := AW;
            S := ExpandTabs(StrArg(B, N), 8);
            Ret(MkLong(Length(S) * 8, 16));
          End;
    222 : Begin A := Lin(AL); If A <> 0 Then For I := 0 To 255 Do WrB(A + I, KeyStateOf(I) Shr 8); End;
    223 : Begin A := AL; End;
    224 : Begin A := AW; W := WOf(A); If (W > 0) And (WTask[W] >= 0) Then Ret(TkTdb[WTask[W]]) Else Ret(0); End;
    227, 228 :
      Begin                                                     { GetNextDlgGroupItem / TabItem }
        C := AW; B := AW; A := AW;
        W := WOf(A); K := WOf(B);
        If W <= 0 Then Begin Ret(0); Exit; End;
        Ret(HW(NextTabCtl(W, K, C <> 0, O = 227)));
      End;
    229 : Begin A := AW; If A = 0 Then W := 1 Else W := WOf(A); If W > 0 Then Ret(HW(WChild[W])) Else Ret(0); End;
    230, 262 :
      Begin                                                     { GetNextWindow, GetWindow }
        B := AW; A := AW; W := WOf(A);
        If W <= 0 Then Begin Ret(0); Exit; End;
        R := 0;
        Case B Of
          0 : If W > 1 Then R := WChild[WParent[W]];
          1 : If W > 1 Then
              Begin
                R := WChild[WParent[W]];
                While (R <> 0) And (WNext[R] <> 0) Do R := WNext[R];
              End;
          2 : R := WNext[W];
          3 : If W > 1 Then
              Begin
                K := WChild[WParent[W]];
                R := 0;
                While (K <> 0) And (K <> W) Do
                Begin
                  R := K;
                  K := WNext[K];
                End;
              End;
          4 : If Not IsChild_(W) Then R := WOwner[W];
          5 : R := WChild[W];
        End;
        Ret(HW(R));
      End;
    232 : Begin                                                 { SetWindowPos }
            F2 := AW; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; B := AW; A := AW;
            SetWinPos(WOf(A), B, X1, Y1, X2, Y2, F2);
            Ret(1);
          End;
    259 : Begin A := AI; Ret($7777); End;
    260 : Begin
            F2 := AW; Y2 := AI; X2 := AI; Y1 := AI; X1 := AI; C := AW; B := AW; A := AW;
            SetWinPos(WOf(B), C, X1, Y1, X2, Y2, F2);
            Ret(A);
          End;
    261 : Begin A := AW; Ret(1); End;
    233 : Begin                                                 { SetParent }
            B := AW; A := AW; W := WOf(A); K := WOf(B);
            If W <= 1 Then Begin Ret(0); Exit; End;
            If IsChild_(W) Then Ret(HW(WParent[W])) Else Ret(0);
            If K <= 0 Then K := 1;
            X := WX1[W] - OrgX(WParent[W]); Y := WY1[W] - OrgY(WParent[W]);
            Unlink(W);
            LinkAt(W, K, True);
            WParent[W] := K;
            MoveWin(W, OrgX(K) + X, OrgY(K) + Y, OrgX(K) + X + WX2[W] - WX1[W], OrgY(K) + Y + WY2[W] - WY1[W], True);
            MapDirty := True;
            Expose(0, 0, ScrW, ScrH);
          End;
    236 : Ret(HW(CaptureW));
    243 : Ret(MkLong(8, 16));
    258 : Begin                                                 { MapWindowPoints }
            Dd := AW; C := Lin(AL); B := AW; A := AW;
            X := WOf(A); Y := WOf(B);
            If A = 0 Then X := 1;
            If B = 0 Then Y := 1;
            If C <> 0 Then Ret(MapPtsApi(X, Y, C, Dd)) Else Ret(0);
          End;
    263 : Begin A := AW; M := MnOf(A); If M >= 0 Then Ret(MnN[M]) Else Ret(-1); End;
    264 : Begin                                                 { GetMenuItemID }
            B := AI; A := AW;
            K := MenuFind(A, B, MF_BYPOSITION, X, Y);
            If K < 0 Then Ret(-1)
            Else If (MiFlags[K] And MF_POPUP) <> 0 Then Ret(-1)
            Else Ret(MiId[K]);
          End;
    250 : Begin C := AW; B := AW; A := AW; Ret(MenuState(A, B, C)); End;
    265 : Begin B := AW; A := AW; End;
    266 : Begin A := AW; Ret(1); End;
    268 : Begin A := AL; Ret(AtomAdd(AtomArg(A))); End;
    269 : Begin A := AW; If (A >= $C000) And (A < $C000 + MaxAtom) And (AtomRef[A - $C000] > 0) Then Dec(AtomRef[A - $C000]); Ret(0); End;
    270 : Begin A := AL; Ret(AtomFind(AtomArg(A))); End;
    271 : Begin C := AI; B := AL; A := AW; RetStr(B, C, AtomName(A)); End;
    277 : Begin A := AW; W := WOf(A); If W > 0 Then Ret(WIdM[W]) Else Ret(0); End;
    278, 286 : Ret(HW(1));
    282 : Begin C := AW; B := AW; A := AW; Ret(SelectObj(DcOf(A), B)); End;
    283 : Begin A := AW; Ret(0); End;
    284 : Begin A := AW; Ret(80); End;
    287 : Ret(AW);
    294 : Begin A := AW; Ret(1); End;
    308 : Begin E := AL; C := AW; B := AW; A := AW; W := WOf(A); If W > 0 Then Ret(DialogProc(W, B, C, E)) Else Ret(0); End;
    320 : Begin                                                 { SysErrorBox }
            Y := AI; X := AI; C := AI; B := AL; A := AL;
            Ret(MsgBox(0, FarStr(A), FarStr(B), $10));
          End;
    324 : Begin C := AW; B := AW; A := AW; Ret(0); End;
    325 : Begin E := AW; C := AW; B := AW; A := AW; Ret(0); End;
    332 : Begin TaskYield(1); Ret(0); End;
    333 : Ret(Ord(SqHead = SqTail));
    334 : Begin A := AW; If GetMsgOnce(CurT, 0, 0, 0, False) Then Ret($00FF00FF) Else Ret(0); End;
    335 : Ret(Ord(SqHead <> SqTail));
    368, 369 : Begin B := AW; A := AW; Ret(B); End;
    370 : Begin                                                 { GetWindowPlacement }
            B := Lin(AL); A := AW; W := WOf(A);
            If (W > 1) And (B <> 0) Then
            Begin
              WrW(B, 22); WrW(B + 2, 0);
              If (WStyle[W] And WS_MINIMIZE) <> 0 Then WrW(B + 4, 2)
              Else If (WStyle[W] And WS_MAXIMIZE) <> 0 Then WrW(B + 4, 3)
              Else WrW(B + 4, 1);
              WRect(B + 14, WX1[W], WY1[W], WX2[W], WY2[W]);
              Ret(1);
            End
            Else Ret(0);
          End;
    371 : Begin B := Lin(AL); A := AW; W := WOf(A);
            If (W > 1) And (B <> 0) Then
            Begin
              SetWinPos(W, 0, RL(B + 14), RT(B + 14), RR(B + 14) - RL(B + 14), RB(B + 14) - RT(B + 14), $14);
              ShowWin(W, RdW(B + 4));
            End;
            Ret(1);
          End;
    407 : Begin G := AL; F2 := AL; E := AW; Dd := AW; C := AI; B := AI; A := AW; Ret(SysIcon(0)); End;
    410, 414 :
      Begin                                                     { InsertMenu, ModifyMenu }
        E := AL; Dd := AW; C := AW; B := AW; A := AW;
        If O = 410 Then
        Begin
          If (C And MF_BYPOSITION) <> 0 Then K := S16(B)
          Else
          Begin
            K := MenuFind(A, B, 0, X, Y);
            If K >= 0 Then
            Begin
              A := X; K := Y;
            End
            Else K := -1;
          End;
          Ret(Ord(MenuInsert(A, K, C, Dd, MenuTextArg(C, E))));
        End
        Else
        Begin
          K := MenuFind(A, B, C, X, Y);
          If K < 0 Then Begin Ret(0); Exit; End;
          MiFlags[K] := C And Not (MF_END Or MF_BYPOSITION);
          MiId[K] := Dd;
          MiSet(K, MenuTextArg(C, E));
          MenuChanged(X);
          Ret(1);
        End;
      End;
    411 : Begin                                                 { AppendMenu }
            E := AL; Dd := AW; C := AW; A := AW;
            Ret(Ord(MenuInsert(A, -1, C, Dd, MenuTextArg(C, E))));
          End;
    412, 413 :
      Begin                                                     { RemoveMenu, DeleteMenu }
        C := AW; B := AW; A := AW;
        K := MenuFind(A, B, C, X, Y);
        If K < 0 Then Begin Ret(0); Exit; End;
        If (O = 413) And ((MiFlags[K] And MF_POPUP) <> 0) Then FreeMenu(MiId[K]);
        MenuRemove(X, Y);
        MenuChanged(X);
        Ret(1);
      End;
    416 : Begin                                                 { TrackPopupMenu }
            G := AL; F2 := AW; E := AI; Y := AI; X := AI; C := AW; A := AW;
            W := WOf(F2);
            If W <= 1 Then Begin Ret(0); Exit; End;
            K := TrackMenu(W, A, -1, X, Y, False);
            If K > 0 Then Dummy := Ord(PostMsg(W, WM_COMMAND, K, 0));
            Ret(1);
          End;
    417 : Ret(MkLong(8, 8));
    418 : Begin E := AW; Dd := AW; C := AW; B := AW; A := AW; Ret(1); End;
    420 : Begin                                                 { _wsprintf (cdecl) }
            A := RdL(AP); B := RdL(AP + 4);
            Ret(WsPrintf(A, B, AP + 8));
          End;
    421 : Begin C := AL; B := AL; A := AL; Ret(WsPrintf(A, B, Lin(C))); End;
    430, 471 :
      Begin                                                     { lstrcmp, lstrcmpi }
        B := Lin(AL); A := Lin(AL);
        R := 0;
        If (A <> 0) And (B <> 0) Then
        Begin
          I := 0;
          Repeat
            X := RdB(A + I); Y := RdB(B + I);
            If O = 471 Then Begin X := UpCh(X); Y := UpCh(Y); End;
            If X <> Y Then
            Begin
              If X < Y Then R := -1 Else R := 1;
            End;
            Inc(I);
          Until (R <> 0) Or (X = 0) Or (I > 65000);
        End;
        Ret(R);
      End;
    431, 432 :
      Begin                                                     { AnsiUpper, AnsiLower }
        A := AL;
        If (A Shr 16) = 0 Then
        Begin
          If O = 431 Then Ret(UpCh(A And 255))
          Else If (A >= 65) And (A <= 90) Then Ret(A + 32) Else Ret(A);
        End
        Else
        Begin
          B := Lin(A);
          I := 0;
          While (B <> 0) And (RdB(B + I) <> 0) Do
          Begin
            X := RdB(B + I);
            If O = 431 Then WrB(B + I, UpCh(X)) Else If (X >= 65) And (X <= 90) Then WrB(B + I, X + 32);
            Inc(I);
          End;
          Ret(A);
        End;
      End;
    437, 438 :
      Begin
        C := AW; A := AL; B := Lin(A);
        If B <> 0 Then
          For I := 0 To C - 1 Do
          Begin
            X := RdB(B + I);
            If O = 437 Then WrB(B + I, UpCh(X)) Else If (X >= 65) And (X <= 90) Then WrB(B + I, X + 32);
          End;
        Ret(C);
      End;
    433 : Begin A := AW And 255; Ret(Ord(((A >= 65) And (A <= 90)) Or ((A >= 97) And (A <= 122)) Or (A >= 128))); End;
    434 : Begin A := AW And 255; Ret(Ord(((A >= 65) And (A <= 90)) Or ((A >= 97) And (A <= 122)) Or ((A >= 48) And (A <= 57)) Or (A >= 128))); End;
    435 : Begin A := AW And 255; Ret(Ord((A >= 65) And (A <= 90))); End;
    436 : Begin A := AW And 255; Ret(Ord((A >= 97) And (A <= 122))); End;
    472 : Begin A := AL; If RdB(Lin(A)) <> 0 Then Ret(A + 1) Else Ret(A); End;
    473 : Begin B := AL; A := AL; If (B And $FFFF) > (A And $FFFF) Then Ret(B - 1) Else Ret(A); End;
    445 : Begin                                                 { DefFrameProc }
            E := AL; C := AW; B := AW; F2 := AW; A := AW;
            W := WOf(A); K := WOf(F2);
            If W <= 0 Then Begin Ret(0); Exit; End;
            If (B = WM_SIZE) And (K > 0) Then
            Begin
              MoveWin(K, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
              Ret(0);
            End
            Else If (B = WM_COMMAND) And (K > 0) And (CD(K, 8) > 0) And (C >= CD(K, 8)) And (C < CD(K, 8) + 100) Then
            Begin
              X := WChild[K];
              While X <> 0 Do
              Begin
                If WIdM[X] = C Then MdiActivate(K, X);
                X := WNext[X];
              End;
              Ret(0);
            End
            Else Ret(DefWnd(W, B, C, E));
          End;
    447 : Begin                                                 { DefMDIChildProc }
            E := AL; C := AW; B := AW; A := AW;
            W := WOf(A);
            If W <= 0 Then Begin Ret(0); Exit; End;
            If B = WM_MOUSEACTIVATE Then
            Begin
              If IsChild_(W) Then MdiActivate(WParent[W], W);
              Ret(DefWnd(W, B, C, E));
            End
            Else If (B = WM_SYSCOMMAND) And ((C And $FFF0) = $F060) Then
            Begin
              Dummy := SendMsg(W, WM_CLOSE, 0, 0);
              Ret(0);
            End
            Else Ret(DefWnd(W, B, C, E));
          End;
    451 : Begin B := AL; A := AW; Ret(0); End;
    455 : Begin A := AW; Ret(0); End;
    457, 458 : Begin A := AW; Ret(1); End;
    483 : Begin E := AW; C := AL; B := AW; A := AW; Ret(0); End;
  Else
    Ret(0);
    Log('USER.' + IStr(O) + ' non implant'#130'e');
  End;
End;

{ ==================================================================== }
{ Partie 8 (fin) - KEYBOARD, SOUND, SYSTEM, WIN87EM, COMMDLG, SHELL,   }
{ TOOLHELP, VER, LZEXPAND, MMSYSTEM ; repartition des appels ; fin     }
{ d'une tache                                                          }
{ ==================================================================== }

{ ---- jeux de caracteres : Windows (ANSI, page 1252) et police du
  systeme (page 850). Les chaines de l'hote sont ecrites en page 850
  (caracteres < A0h) ; celles des programmes Windows en ANSI : un
  caractere >= A0h est un caractere ANSI, traduit pour la police. ---- }

Const
  AnsiOemTab : Array[0..95] Of Byte = (
    $FF, $AD, $BD, $9C, $CF, $BE, $DD, $F5, $F9, $B8, $A6, $AE, $AA, $F0, $A9, $EE,
    $F8, $F1, $FD, $FC, $EF, $E6, $F4, $FA, $F7, $FB, $A7, $AF, $AC, $AB, $F3, $A8,
    $B7, $B5, $B6, $C7, $8E, $8F, $92, $80, $D4, $90, $D2, $D3, $DE, $D6, $D7, $D8,
    $D1, $A5, $E3, $E0, $E2, $E5, $99, $9E, $9D, $EB, $E9, $EA, $9A, $ED, $E8, $E1,
    $85, $A0, $83, $C6, $84, $86, $91, $87, $8A, $82, $88, $89, $8D, $A1, $8C, $8B,
    $D0, $A4, $95, $A2, $93, $E4, $94, $F6, $9B, $97, $A3, $96, $81, $EC, $E7, $98);

Var
  OemAnsiTab : Array[0..127] Of Byte;

Procedure CharsetInit;
Var I : LongInt;
Begin
  For I := 0 To 127 Do OemAnsiTab[I] := Ord('_');
  For I := 0 To 95 Do OemAnsiTab[AnsiOemTab[I] - 128] := I + $A0;
  For I := 0 To 255 Do
    If I >= $A0 Then GlyphMap[I] := AnsiOemTab[I - $A0] Else GlyphMap[I] := I;
End;

Function AnsiToOemCh(C : LongInt) : LongInt;
Begin
  C := C And 255;
  If C >= $A0 Then AnsiToOemCh := AnsiOemTab[C - $A0]
  Else If C >= $80 Then AnsiToOemCh := Ord('_')
  Else AnsiToOemCh := C;
End;

Function OemToAnsiCh(C : LongInt) : LongInt;
Begin
  C := C And 255;
  If C >= $80 Then OemToAnsiCh := OemAnsiTab[C - $80] Else OemToAnsiCh := C;
End;

{ ---- boites de dialogue de l'hote (COMMDLG, Gestionnaire de
  programmes) : les commandes des controles sont retenues dans la boite
  (DialogProc, CD+16 = 2) et lues par HostDlgWait ---- }

Function HostDlgBegin(D, Owner : LongInt) : Boolean;
Begin
  HostDlgBegin := False;
  If D = 0 Then Exit;
  SetCD(D, 16, 2);
  If (Owner > 1) And WUsed[Owner] And ((WStyle[Owner] And WS_DISABLED) = 0) Then
  Begin
    WStyle[Owner] := WStyle[Owner] Or WS_DISABLED;
    SetCD(D, 40, Owner);
  End;
  SetCD(D, 44, ModalOwner);
  ModalOwner := D;
  ShowWin(D, 1);
  SetActive(D, False);
  If (CD(D, 4) <> 0) And WUsed[CD(D, 4)] Then DlgSetFocus(D, CD(D, 4));
  HostDlgBegin := True;
End;

{ attendre une commande : rend son identificateur (code de
  notification en CD+32), ou -1 si la boite est fermee }
Function HostDlgWait(D : LongInt) : LongInt;
Begin
  HostDlgWait := -1;
  While WUsed[D] And (CD(D, 36) = 0) Do
  Begin
    If Not PumpOnce Then Exit;
    If Not IsDlgMsg(D) Then
    Begin
      Dummy := Ord(TranslateMsg(MsgW, MsgM, MsgWp, MsgLp));
      Dummy := DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime);
    End;
  End;
  If Not WUsed[D] Then Exit;
  SetCD(D, 36, 0);
  HostDlgWait := CD(D, 28);
End;

Procedure HostDlgEnd(D : LongInt);
Var Ow : LongInt;
Begin
  If Not WUsed[D] Then Exit;
  Ow := CD(D, 40);
  ModalOwner := CD(D, 44);
  If (Ow > 1) And WUsed[Ow] Then WStyle[Ow] := WStyle[Ow] And Not WS_DISABLED;
  DestroyWin(D);
  If (Ow > 1) And WUsed[Ow] Then SetActive(Ow, False);
End;

{ fenetre de dialogue de l'hote ; X, Y < 0 : centree }
Function HostDlgNew(Owner : LongInt; Title : String; Cw, Ch : LongInt) : LongInt;
Var X1, Y1, X2, Y2, M : LongInt;
Begin
  X1 := 0; Y1 := 0; X2 := Cw; Y2 := Ch;
  AdjustRect(WS_POPUP Or WS_CAPTION Or WS_SYSMENU, 1, False, X1, Y1, X2, Y2);
  M := XMark;
  HostDlgNew := CreateWin(1, DlgClassFp, XStr(Title), WS_POPUP Or WS_CAPTION Or WS_SYSMENU Or DS_MODALFRAME,
                          (ScrW - (X2 - X1)) Div 2, (ScrH - (Y2 - Y1)) Div 2, X2 - X1, Y2 - Y1, HW(Owner), 0, 0, 0);
  XRelease(M);
End;

Function HostCtl(D : LongInt; Cls, Txt : String; Style, X, Y, Cx, Cy, Id : LongInt) : LongInt;
Var M, T : LongInt;
Begin
  M := XMark;
  If Txt = '' Then T := 0 Else T := XStr(Txt);
  HostCtl := CreateWin(4, XStr(Cls), T, WS_CHILD Or WS_VISIBLE Or Style, X, Y, Cx, Cy, HW(D), Id, 0, 0);
  XRelease(M);
End;

Procedure CtlText(C : LongInt; S : String);
Begin
  If C = 0 Then Exit;
  SetWStr(C, S);
  InvalW(C, WX1[C], WY1[C], WX2[C], WY2[C], True);
End;

Procedure CbAdd(C : LongInt; S : String);
Var M : LongInt;
Begin
  M := XMark;
  Dummy := SendMsg(C, $403, 0, XStr(S));
  XRelease(M);
End;

{ chemin sans . ni .. }
Function NormPath(S : String) : String;
Var K, J : LongInt;
Begin
  S := FullPath(S);
  K := Pos('\.\', S);
  While K > 0 Do
  Begin
    Delete(S, K, 2);
    K := Pos('\.\', S);
  End;
  If (Length(S) > 3) And (Copy(S, Length(S) - 1, 2) = '\.') Then S := Copy(S, 1, Length(S) - 2);
  K := Pos('\..', S);
  While K > 0 Do
  Begin
    J := K - 1;
    While (J > 0) And (S[J] <> '\') Do Dec(J);
    If J < 3 Then J := 3;
    Delete(S, J, K + 3 - J);
    If (Length(S) < 3) Then S := Copy(S + '\', 1, 3);
    K := Pos('\..', S);
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  NormPath := S;
End;

Function DirExistsZ(S : String) : Boolean;
Var Buf : Array[0..63] Of Byte;
Begin
  If (Length(S) = 3) And (S[2] = ':') Then
  Begin
    DirExistsZ := True;
    Exit;
  End;
  DirExistsZ := (DosQueryPathInfo(Z(S), 1, LongInt(@Buf), 64) = 0) And ((Buf[20] And $10) <> 0);
End;

{ ---- COMMDLG : ouvrir / enregistrer ---- }

Function FilterItem(F, N : LongInt; Var Desc, Spec : String) : Boolean;
Var A, I : LongInt;
Begin
  FilterItem := False;
  A := Lin(F);
  If A = 0 Then Exit;
  For I := 0 To N * 2 - 1 Do
  Begin
    If RdB(A) = 0 Then Exit;
    A := A + StrLenZ(A) + 1;
  End;
  If RdB(A) = 0 Then Exit;
  Desc := GetZ(A);
  A := A + StrLenZ(A) + 1;
  Spec := GetZ(A);
  If Spec = '' Then Spec := '*.*';
  FilterItem := True;
End;

Function FileDlg(Ofn : LongInt; Save : Boolean) : LongInt;
Var D, Ow, Ed, LbF, LbD, Cb, StP, Id, Code, K, Fl, Fi, N : LongInt;
    Dir, Spec, S, Ds, Sp, Title, Res : String; Done : Boolean;

  Procedure Refresh;
  Var K2 : LongInt;
  Begin
    LbClear(LbF); LbClear(LbD);
    K2 := Pos(';', Spec);
    If K2 > 0 Then
    Begin
      Dummy := LbDir(LbF, 0, Dir + '\' + Copy(Spec, 1, K2 - 1));
      Dummy := LbDir(LbF, 0, Dir + '\' + Copy(Spec, K2 + 1, 255));
    End
    Else Dummy := LbDir(LbF, 0, Dir + '\' + Spec);
    Dummy := LbDir(LbD, $C010 Or $8000, Dir + '\*.*');
    SetCD(LbF, 16, -1); SetCD(LbD, 16, -1);
    CtlText(StP, Dir);
    InvalW(LbF, WX1[LbF], WY1[LbF], WX2[LbF], WY2[LbF], True);
    InvalW(LbD, WX1[LbD], WY1[LbD], WX2[LbD], WY2[LbD], True);
  End;

Begin
  FileDlg := 0;
  If Ofn = 0 Then Exit;
  Ow := WOf(RdW(Ofn + 4));
  Fl := RdL(Ofn + 48);
  If RdL(Ofn + 44) <> 0 Then Title := FarStr(RdL(Ofn + 44))
  Else If Save Then Title := 'Enregistrer sous'
  Else Title := 'Ouvrir';
  Dir := '';
  If RdL(Ofn + 40) <> 0 Then Dir := FarStr(RdL(Ofn + 40));
  If Dir = '' Then Dir := CurDir;
  Dir := NormPath(Dir);
  If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
  If (Length(Dir) = 3) Then Dir := Copy(Dir, 1, 2);
  Fi := RdL(Ofn + 20);
  If Fi < 1 Then Fi := 1;
  Spec := '*.*';
  If FilterItem(RdL(Ofn + 8), Fi - 1, Ds, Sp) Then Spec := Sp
  Else If FilterItem(RdL(Ofn + 8), 0, Ds, Sp) Then
  Begin
    Spec := Sp;
    Fi := 1;
  End;
  D := HostDlgNew(Ow, Title, 424, 268);
  If D = 0 Then Exit;
  Dummy := HostCtl(D, 'STATIC', 'Nom du &fichier :', 0, 12, 8, 180, 16, $FFFF);
  Ed := HostCtl(D, 'EDIT', '', WS_BORDER Or WS_TABSTOP Or WS_GROUP Or ES_AUTOHSCROLL, 12, 26, 180, 22, 1152);
  LbF := HostCtl(D, 'LISTBOX', '', WS_BORDER Or WS_VSCROLL Or WS_TABSTOP Or LBS_NOTIFY Or LBS_SORT, 12, 54, 180, 148, 1120);
  Dummy := HostCtl(D, 'STATIC', '&R'#130'pertoires :', 0, 204, 8, 130, 16, $FFFF);
  StP := HostCtl(D, 'STATIC', Dir, 0, 204, 28, 210, 16, 1088);
  LbD := HostCtl(D, 'LISTBOX', '', WS_BORDER Or WS_VSCROLL Or WS_TABSTOP Or LBS_NOTIFY Or LBS_SORT, 204, 54, 130, 148, 1121);
  Dummy := HostCtl(D, 'STATIC', '&Type de fichier :', 0, 12, 208, 180, 16, $FFFF);
  Cb := HostCtl(D, 'COMBOBOX', '', WS_TABSTOP Or WS_VSCROLL Or CBS_DROPDOWNLIST, 12, 226, 180, 120, 1136);
  Dummy := HostCtl(D, 'BUTTON', 'OK', WS_TABSTOP Or WS_GROUP Or 1, 346, 26, 68, 26, IDOK);
  Dummy := HostCtl(D, 'BUTTON', 'Annuler', WS_TABSTOP, 346, 58, 68, 26, IDCANCEL);
  N := 0;
  While FilterItem(RdL(Ofn + 8), N, Ds, Sp) And (N < 32) Do
  Begin
    CbAdd(Cb, Ds);
    Inc(N);
  End;
  If N = 0 Then CbAdd(Cb, 'Tous les fichiers (*.*)');
  Dummy := SendMsg(Cb, $40E, Fi - 1, 0);
  S := '';
  If RdL(Ofn + 24) <> 0 Then S := FarStr(RdL(Ofn + 24));
  If S = '' Then S := Spec;
  CtlText(Ed, S);
  SetCD(D, 0, IDOK);
  SetCD(D, 4, Ed);
  Refresh;
  If Not HostDlgBegin(D, Ow) Then Exit;
  Done := False;
  Res := '';
  While Not Done Do
  Begin
    Id := HostDlgWait(D);
    Code := CD(D, 32);
    If Id < 0 Then
    Begin
      Res := '';
      Break;
    End;
    Case Id Of
      IDCANCEL : Begin Res := ''; Done := True; End;
      1120 : If (Code = 1) Or (Code = 2) Then
             Begin
               K := CD(LbF, 16);
               If K >= 0 Then CtlText(Ed, LbStr(LbF, K));
               If Code = 2 Then Id := IDOK;
             End;
      1121 : If Code = 2 Then
             Begin
               K := CD(LbD, 16);
               If K >= 0 Then
               Begin
                 S := LbStr(LbD, K);
                 If (Length(S) = 5) And (S[2] = '-') Then Dir := Chr(Ord(S[3]) - 32) + ':'
                 Else If (Length(S) > 2) And (S[1] = '[') Then Dir := NormPath(Dir + '\' + Copy(S, 2, Length(S) - 2));
                 If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
                 If Length(Dir) = 3 Then Dir := Copy(Dir, 1, 2);
                 Refresh;
               End;
             End;
      1136 : If Code = 1 Then
             Begin
               Fi := SendMsg(Cb, $407, 0, 0) + 1;
               If FilterItem(RdL(Ofn + 8), Fi - 1, Ds, Sp) Then Spec := Sp;
               CtlText(Ed, Spec);
               Refresh;
             End;
    End;
    If Id = IDOK Then
    Begin
      S := Trim(WText(Ed));
      If S = '' Then Continue;
      If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
      Begin
        K := Length(S);
        While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
        If K > 0 Then
        Begin
          Dir := NormPath(Copy(S, 1, K));
          If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
          If Length(Dir) = 3 Then Dir := Copy(Dir, 1, 2);
        End;
        Spec := Copy(S, K + 1, 255);
        CtlText(Ed, Spec);
        Refresh;
        Continue;
      End;
      If (Pos(':', S) = 0) And (S[1] <> '\') Then S := Dir + '\' + S;
      S := NormPath(S);
      If DirExistsZ(S) Then
      Begin
        Dir := S;
        If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
        If Length(Dir) = 3 Then Dir := Copy(Dir, 1, 2);
        CtlText(Ed, Spec);
        Refresh;
        Continue;
      End;
      If (Pos('.', BaseName(S)) = 0) And (RdL(Ofn + 56) <> 0) Then S := S + '.' + FarStr(RdL(Ofn + 56));
      If Not Save And ((Fl And $1000) <> 0) And Not FileExistsZ(S) Then
      Begin
        Dummy := MsgBox(HW(D), S + #13 + 'Ce fichier n''existe pas.' + #13 +
          'V'#130'rifiez que le nom du fichier est correct.', Title, $30);
        Continue;
      End;
      If Save And ((Fl And 2) <> 0) And FileExistsZ(S) Then
        If MsgBox(HW(D), S + ' existe d'#130'j'#133'.' + #13 + 'Voulez-vous le remplacer ?', Title, $34) <> IDYES Then Continue;
      Res := S;
      Done := True;
    End;
  End;
  HostDlgEnd(D);
  If Res = '' Then Exit;
  If RdL(Ofn + 24) <> 0 Then PutZ(Lin(RdL(Ofn + 24)), Res, RdL(Ofn + 28));
  If RdL(Ofn + 32) <> 0 Then PutZ(Lin(RdL(Ofn + 32)), BaseName(Res), RdL(Ofn + 36));
  K := Length(Res);
  While (K > 0) And (Res[K] <> '\') Do Dec(K);
  WrW(Ofn + 52, K);
  N := Pos('.', BaseName(Res));
  If N > 0 Then WrW(Ofn + 54, K + N) Else WrW(Ofn + 54, Length(Res));
  WrL(Ofn + 20, Fi);
  CurDir := Dir;
  FileDlg := 1;
End;

{ ---- modules secondaires ---- }

Function VkOfChar(C : LongInt) : LongInt;
Begin
  If (C >= 97) And (C <= 122) Then VkOfChar := C - 32
  Else If ((C >= 65) And (C <= 90)) Or ((C >= 48) And (C <= 57)) Or (C = 32) Then VkOfChar := C
  Else
    Case Chr(C) Of
      ';', ':' : VkOfChar := $BA;
      '=', '+' : VkOfChar := $BB;
      ',', '<' : VkOfChar := $BC;
      '-', '_' : VkOfChar := $BD;
      '.', '>' : VkOfChar := $BE;
      '/', '?' : VkOfChar := $BF;
      '`', '~' : VkOfChar := $C0;
      '[', '{' : VkOfChar := $DB;
      '\', '|' : VkOfChar := $DC;
      ']', '}' : VkOfChar := $DD;
      '''', '"' : VkOfChar := $DE;
      #13 : VkOfChar := $0D;
      #8 : VkOfChar := 8;
      #9 : VkOfChar := 9;
      #27 : VkOfChar := $1B;
    Else
      VkOfChar := $DE;
    End;
End;

Procedure ConvBuf(Src, Dst, N : LongInt; ToOem : Boolean);
Var I, C : LongInt;
Begin
  If (Src = 0) Or (Dst = 0) Then Exit;
  I := 0;
  While (N < 0) Or (I < N) Do
  Begin
    C := RdB(Src + I);
    If ToOem Then WrB(Dst + I, AnsiToOemCh(C)) Else WrB(Dst + I, OemToAnsiCh(C));
    If (N < 0) And (C = 0) Then Exit;
    Inc(I);
    If I > 65000 Then Exit;
  End;
End;

Procedure KeyboardApi(O : LongInt);
Var A, B, C, D, E : LongInt; S : String;
Begin
  Case O Of
    1 : Begin A := Lin(AL); If A <> 0 Then Begin WrB(A, 4); WrB(A + 1, 0); WrW(A + 2, 12); End; Ret(6); End;
    4 : Begin                                                   { ToAscii }
          E := AW; D := Lin(AL); C := AL; B := AW; A := AW;
          If (A >= 65) And (A <= 90) And Not KeyDown[VK_SHIFT] Then A := A + 32;
          If ((A >= 32) And (A < 127)) Or (A = 13) Or (A = 8) Or (A = 9) Or (A = 27) Then
          Begin
            If D <> 0 Then WrW(D, A);
            Ret(1);
          End
          Else Ret(0);
        End;
    5, 6 : Begin B := Lin(AL); A := Lin(AL); ConvBuf(A, B, -1, O = 5); Ret(-1); End;
    129 : Begin A := AW And 255; B := VkOfChar(A); If (A >= 65) And (A <= 90) Then B := B Or $100; Ret(B); End;
    130 : Begin A := AW; If A = 0 Then Ret(4) Else If A = 1 Then Ret(0) Else Ret(12); End;
    131 : Begin                                                 { MapVirtualKey }
            B := AW; A := AW;
            If B = 2 Then Ret(A And $FF) Else Ret(A And $FF);
          End;
    132 : Ret(1252);
    133 : Begin                                                 { GetKeyNameText }
            C := AI; B := AL; A := AL;
            S := 'Touche ' + IStr((A Shr 16) And $FF);
            RetStr(B, C, S);
          End;
    134, 135 : Begin C := AW; B := Lin(AL); A := Lin(AL); ConvBuf(A, B, C, O = 134); Ret(-1); End;
    128 : Begin A := AW; Ret(A); End;
  Else
    Ret(0);
  End;
End;

Procedure SoundApi(O : LongInt);
Begin
  Case O Of
    1 : Ret(1);
    17 : Begin Dummy := DosBeep(880, 80); Ret(0); End;
  Else
    Ret(0);
  End;
End;

Procedure SystemApi(O : LongInt);
Var A : LongInt;
Begin
  Case O Of
    1 : Ret(55000);                                            { InquireSystem }
    6 : Ret(KTicks);                                           { GetSystemMSecCount }
  Else
    Ret(0);
  End;
  A := 0;
End;

Procedure Win87Api(O : LongInt);
Begin
  { __fpMath : BX = fonction ; tout reussit (le x87 est present) }
  Case O Of
    1 : Begin SetAX(RF, 0); SetDX(RF, 0); End;
  Else
    Ret(0);
  End;
End;

Procedure CommdlgApi(O : LongInt);
Var A, B, C : LongInt; S : String;
Begin
  Case O Of
    1, 2 : Begin A := Lin(AL); Ret(FileDlg(A, O = 2)); End;
    5 : Begin A := Lin(AL); Ret(0); End;
    15 : Begin A := Lin(AL); Ret(0); End;
    20 : Begin                                                  { PrintDlg }
           A := Lin(AL);
           If A <> 0 Then Dummy := MsgBox(RdW(A + 4), 'Aucune imprimante n''est install'#130'e dans WIN-OS/2.', 'Imprimer', $30);
           Ret(0);
         End;
    11, 12 : Begin A := AL; Ret(0); End;
    26 : Ret(0);
    27 : Begin                                                  { GetFileTitle }
           C := AW; B := AL; A := AL;
           S := BaseName(FarStr(A));
           If (Lin(B) = 0) Or (C < Length(S) + 1) Then Ret(Length(S) + 1)
           Else
           Begin
             PutZ(Lin(B), S, C);
             Ret(0);
           End;
         End;
  Else
    Ret(0);
  End;
End;

Procedure ShellApi(O : LongInt);
Var A, B, C, D, E, F2, R : LongInt; S : String;
Begin
  Case O Of
    1, 2 : Begin B := Lin(AL); C := AL; A := AL; If B <> 0 Then WrL(B, 1); Ret(0); End;
    3 : Begin A := AL; Ret(0); End;
    4 : Begin B := AL; A := AL; Ret(0); End;
    5 : Begin E := AL; D := AL; C := AL; B := AL; A := AL; Ret(0); End;
    6 : Begin D := AL; C := AL; B := AL; A := AL; Ret(2); End;
    7 : Begin D := AL; C := AL; B := AL; A := AL; Ret(259); End;
    9 : Begin B := AW; A := AW; End;
    11 : Begin D := AW; C := AL; B := AW; A := AW; Ret(0); End;
    12 : Begin A := AW; End;
    13 : Begin B := AL; A := AW; Ret(0); End;
    20 : Begin                                                  { ShellExecute }
           F2 := AW; E := AL; D := AL; C := AL; B := AL; A := AW;
           S := FarStr(C);
           If FarStr(D) <> '' Then S := S + ' ' + FarStr(D);
           R := StartTask(S, F2);
           Ret(R);
         End;
    21 : Begin C := AL; B := AL; A := AL; S := FarStr(A); If Lin(C) <> 0 Then PutZ(Lin(C), FullPath(S), 128); Ret(42); End;
    22 : Begin                                                  { ShellAbout }
           D := AW; C := AL; B := AL; A := AW;
           S := FarStr(B);
           If Pos('#', S) > 0 Then S := Copy(S, Pos('#', S) + 1, 255);
           If S = '' Then S := 'Windows';
           Dummy := MsgBox(A, S + #13 + 'WIN-OS/2 d''OS2-Zero' + #13 + 'Mode 386 '#130'tendu (Windows 3.1)' + #13 + FarStr(C),
                           'A propos de ' + S, $40);
           Ret(1);
         End;
    34 : Begin                                                  { ExtractIcon }
           C := AI; B := AL; A := AW;
           If C = -1 Then Ret(1) Else Ret(SysIcon(0));
         End;
    36 : Begin C := AL; B := AL; A := AW; Ret(SysIcon(0)); End;
    37 : Begin B := AW; A := AL; Ret(MkLong(StrLenZ(Lin(A)), 1)); End;
  Else
    Ret(0);
  End;
End;

Procedure ToolhelpApi(O : LongInt);
Var A, B, C, T : LongInt;
Begin
  Case O Of
    80 : Begin                                                  { TimerCount }
           A := Lin(AL);
           If A <> 0 Then Begin WrL(A + 4, KTicks); WrL(A + 8, KTicks); End;
           Ret(1);
         End;
    72 : Begin                                                  { MemManInfo }
           A := Lin(AL);
           If A <> 0 Then
           Begin
             WrL(A + 4, ArenaSize); WrL(A + 8, ArenaSize Div 4096); WrL(A + 12, (ArenaSize - ArenaUsed) Div 4096);
             WrL(A + 16, (ArenaSize - ArenaUsed) Div 4096); WrL(A + 20, ArenaSize Div 4096);
             WrL(A + 24, (ArenaSize - ArenaUsed) Div 4096); WrL(A + 28, ArenaUsed Div 4096);
             WrL(A + 32, 0); WrL(A + 36, 0); WrW(A + 40, 4096);
           End;
           Ret(1);
         End;
    71 : Begin                                                  { SystemHeapInfo }
           A := Lin(AL);
           If A <> 0 Then Begin WrW(A + 4, 80); WrW(A + 6, 80); WrW(A + 8, TkInst[0]); WrW(A + 10, TkInst[0]); End;
           Ret(1);
         End;
    73, 75 : Begin
               If O = 73 Then Begin C := AW; B := AL; A := AW; End Else Begin B := AL; A := AW; End;
               Ret(1);
             End;
    74, 76 : Begin A := AW; Ret(1); End;
    77 : Begin                                                  { TerminateApp }
           B := AW; A := AW;
           If A = 0 Then T := CurT Else T := TaskOfTdb(A);
           If (T > 0) And (T = CurT) Then AppError(T, '');
           Ret(0);
         End;
    50 : Begin A := AW; Ret(A); End;
  Else
    Ret(0);
  End;
End;

Procedure VerApi(O : LongInt);
Var A, B, C : LongInt;
Begin
  Case O Of
    10 : Begin C := AW; B := AL; A := AW; RetStr(B, C, 'Fran'#135'ais'); End;
  Else
    Ret(0);
  End;
End;

Procedure LzApi(O : LongInt);
Var A, B, C, N, Got, Tot, Buf : LongInt; Blk : Array[0..4095] Of Byte;
Begin
  Case O Of
    1, 8 : Begin                                                { LZCopy }
             B := AW; A := AW;
             Tot := 0;
             If (OsH(A) < 0) Or (OsH(B) < 0) Then
             Begin
               Ret(-2);
               Exit;
             End;
             Repeat
               Got := 0;
               If DosRead(OsH(A), LongInt(@Blk), 4096, LongInt(@Got)) <> 0 Then Got := 0;
               If Got > 0 Then
               Begin
                 N := 0;
                 Dummy := DosWrite(OsH(B), LongInt(@Blk), Got, LongInt(@N));
                 Tot := Tot + Got;
               End;
             Until Got < 4096;
             Ret(Tot);
           End;
    2 : OpenFileApi;
    3 : Begin A := AW; Ret(A); End;
    4 : Begin                                                   { LZSeek }
          C := AW; B := AL; A := AW;
          N := 0;
          If (OsH(A) >= 0) And (DosSetFilePtr(OsH(A), B, C, LongInt(@N)) = 0) Then Ret(N) Else Ret(-1);
        End;
    5 : Begin C := AW; B := AL; A := AW; Ret(LRead(A, B, C)); End;
    6 : Begin
          A := AW;
          If OsH(A) >= 0 Then
          Begin
            Dummy := DosClose(OsH(A));
            DosHnd[A] := 0;
          End;
        End;
    7 : Ret(1);
    10 : Begin B := AL; A := AL; ZCopy(B, A, 128); Ret(1); End;
  Else
    Ret(0);
  End;
  Buf := 0;
End;

Var
  MmTimerN : LongInt;

Procedure MmApi(O : LongInt);
Var A, B, C : LongInt;
Begin
  Case O Of
    2 : Begin                                                   { sndPlaySound }
          B := AW; A := AL;
          Dummy := DosBeep(660, 60);
          Ret(1);
        End;
    5 : Ret($030A);
    601 : Begin B := AW; A := Lin(AL); If A <> 0 Then Begin WrW(A, 1); WrL(A + 2, KTicks); End; Ret(0); End;
    604 : Begin B := AW; A := Lin(AL); If A <> 0 Then Begin WrW(A, 1); WrW(A + 2, 65535); End; Ret(0); End;
    605, 606 : Begin A := AW; Ret(0); End;
    607 : Ret(KTicks);
    602 : Begin Inc(MmTimerN); Ret(MmTimerN); End;
    603 : Begin A := AW; Ret(0); End;
    101, 201, 301, 350, 401, 501 : Ret(0);
    701 : Ret(MkLong(274, 0));
    702 : Ret(MkLong(274, 0));
    706 : Begin C := AW; B := AL; A := AL; RetStr(B, C, 'Le multim'#130'dia n''est pas disponible dans WIN-OS/2.'); Ret(1); End;
  Else
    Ret(MkLong(1, 0));
  End;
End;

{ ---- repartition d'un appel : souche -> module integre ---- }

Var
  ApiTraceN : LongInt;

Procedure ApiDispatch0(Slot, Ab, F : LongInt);
Var M, O : LongInt;
Begin
  RF := F;
  If (Slot >= NativeBase) And (Slot < NativeBase + NNative) Then
  Begin
    { procedure de fenetre native appelee par du code 16 bits (sous-classe) }
    Ret(NativeProcCall(Slot - NativeBase, WOf(RdW(Ab + 8)), RdW(Ab + 6), RdW(Ab + 4), RdL(Ab)));
    Exit;
  End;
  If (Slot <= 0) Or (Slot >= MaxThunk) Then
  Begin
    Ret(0);
    Exit;
  End;
  M := ThkMod[Slot]; O := ThkOrd[Slot];
  AP := Ab;
  { fin de tache demandee (liste des taches) : la tache s'arrete ici }
  If (CurT > 0) And TkKill[CurT] And Not TkDying[CurT] Then
  Begin
    Ret(0);
    AppError(CurT, '');
    Exit;
  End;
  If TestMode And (ApiTraceN < 3000) Then
  Begin
    Inc(ApiTraceN);
    Log('api ' + BuiltinNames[M] + '.' + IStr(O) + ' t' + IStr(CurT));
  End;
  Case M Of
    0 : KernelApi(O);
    1 : UserApi(O);
    2 : GdiApi(O);
    3 : KeyboardApi(O);
    4 : SoundApi(O);
    5 : SystemApi(O);
    6 : Win87Api(O);
    7 : CommdlgApi(O);
    8 : ShellApi(O);
    9 : ToolhelpApi(O);
    10 : VerApi(O);
    11 : LzApi(O);
    12 : MmApi(O);
  Else
    Ret(0);
  End;
End;

{ les appels peuvent s'imbriquer (rappel 16 bits pendant un appel) :
  RF et AP sont sauvegardes et restaures }
Procedure ApiDispatch(Slot, Ab, F : LongInt);
Var SRF, SAP : LongInt;
Begin
  SRF := RF; SAP := AP;
  ApiDispatch0(Slot, Ab, F);
  RF := SRF; AP := SAP;
End;

{ ---- fin d'une tache ---- }

Var
  TkErr : Array[0..MaxTask - 1] Of String;

Procedure AppError(T : LongInt; Msg : String);
Var Was : Boolean;
Begin
  If (T < 0) Or (T >= MaxTask) Or Not TkUsed[T] Then Exit;
  Was := TkDying[T];
  TkDying[T] := True;
  If (Msg <> '') And (TkErr[T] = '') Then TkErr[T] := Msg;
  If Not Was And (T = CurT) And (TkOuter[T] <> 0) Then Dummy := KTask(KT_UNWIND, TkOuter[T], -1, 0);
End;

Procedure TaskCleanup(T : LongInt);
Var I, M, Mk : LongInt; S : String;
Begin
  If (T < 0) Or (T >= MaxTask) Or Not TkUsed[T] Then Exit;
  TkDying[T] := True;
  { fenetres de la tache }
  For I := MaxWin Downto 2 Do
    If WUsed[I] And (WTask[I] = T) And Not IsChild_(I) Then DestroyWin(I);
  For I := MaxWin Downto 2 Do
    If WUsed[I] And (WTask[I] = T) Then DestroyWin(I);
  If (CaptureW > 0) And Not WUsed[CaptureW] Then CaptureW := 0;
  { boite "Erreur d'application" }
  If TkErr[T] <> '' Then
  Begin
    S := TkErr[T];
    TkErr[T] := '';
    Log(S);
    If TkMod[T] >= 0 Then
      Dummy := MsgBox(0, S + #13#13 + 'Le programme ' + ModName[TkMod[T]] + ' va '#136'tre ferm'#130'. Les autres programmes de ' +
                      'la session WIN-OS/2 continuent.', 'Erreur d''application', $10)
    Else Dummy := MsgBox(0, S, 'Erreur d''application', $10);
    For I := MaxWin Downto 2 Do
      If WUsed[I] And (WTask[I] = T) Then DestroyWin(I);
  End;
  For I := 0 To MaxTimer - 1 Do
    If TmUsed[I] And (TmTask[I] = T) Then TmUsed[I] := False;
  For I := 0 To MaxDC - 1 Do
    If DcUsed[I] And (DcTask[I] = T) Then FreeDC(I);
  For I := 0 To MaxGdi - 1 Do
    If GUsed[I] And (GOwner[I] = T) And (GStock[I] = 0) Then DelGdi(I);
  If FindH[T] <> 0 Then
  Begin
    Dummy := DosFindClose(FindH[T]);
    FindH[T] := 0;
  End;
  M := TkMod[T];
  If M >= 0 Then
  Begin
    IconForget(M);
    ModTask[M] := -1;
    UnloadModule(M);
  End;
  For I := 0 To MaxBlk - 1 Do
    If BlkUsed[I] And (BlkOwner[I] = T) And (ModOfHandle(BlkSel[I]) < 0) Then GFree(BlkSel[I]);
  TkUsed[T] := False;
  If TaskCount > 0 Then Dec(TaskCount);
  Mk := 0;
End;

{ ==================================================================== }
{ Partie 9 - Affichage (fenetre de PM ou plein ecran) et programme      }
{ principal                                                            }
{ ==================================================================== }

{ Deux facons de montrer l'ecran de la session :

  - en fenetre : le fil principal est un programme de PM (fenetre a
    cadre, menus d'OS/2 ~Fichier et A~ide) ; une minuterie de 30 ms
    recopie la partie modifiee de l'image (Fb) par GpiDrawBits ; la
    souris et le clavier de PM sont deposes dans la file systeme de
    WIN-OS/2 (SqPut). Le fil principal ne prend jamais le verrou de
    WIN-OS/2 : PM reste fluide meme si un programme Windows boucle.
  - en plein ecran : la session du noyau passe en mode graphique (VGA
    12h, 640 x 480 en 16 couleurs) quand elle est au premier plan ;
    l'image est ecrite plan par plan dans la memoire VGA, le pointeur de
    la souris est dessine ici ; Ctrl+Echap et Alt+Echap (traites par le
    noyau) ramenent au bureau, et le retour redessine tout l'ecran.

  Le fil de l'hote (tache 0 de la session) execute le Gestionnaire de
  programmes et les accessoires (fenetres natives) et lance les
  programmes Windows (ligne de commande, session commune). }

Const
  PWM_CREATE = $0001; PWM_SIZE = $0007; PWM_COMMAND = $0020; PWM_PAINT = $0023; PWM_TIMER = $0024;
  PWM_SYSCOMMAND = $0021; PSC_CLOSE = $8004; PCMDSRC_ACCELERATOR = 3;
  PWM_CLOSE = $0029; PWM_QUIT = $002A; PWM_ERASEBACKGROUND = $004F; PWM_CHAR = $007A;
  PWM_MOUSEMOVE = $0070; PWM_BUTTON1DOWN = $0071; PWM_BUTTON1UP = $0072; PWM_BUTTON1DBLCLK = $0073;
  PWM_BUTTON2DOWN = $0074; PWM_BUTTON2UP = $0075; PWM_BUTTON2DBLCLK = $0076;
  PWM_BUTTON3DOWN = $0077; PWM_BUTTON3UP = $0078; PWM_BUTTON3DBLCLK = $0079;
  PWM_SETFOCUS = $000F;
  PFCF_TITLEBAR = 1; PFCF_SYSMENU = 2; PFCF_MINBUTTON = $10; PFCF_DLGBORDER = $100; PFCF_TASKLIST = $800;
  PFCF_ICON = $4000;
  PHWND_DESKTOP = 1; PHWND_TOP = 3;
  PSWP_SIZE = 1; PSWP_MOVE = 2; PSWP_ZORDER = 4; PSWP_SHOW = 8; PSWP_ACTIVATE = $80;
  PMIS_TEXT = 1; PMIS_SUBMENU = $10; PMIS_SEPARATOR = 4;
  PSV_CXSCREEN = 20; PSV_CYSCREEN = 21;
  PMB_OK = 0; PMB_YESNO = 4; PMB_ICONQUESTION = $10; PMB_ICONINFO = $30; PMB_MOVEABLE = $4000; PMB_MBIDYES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  cmRun = 100; cmProgman = 101; cmQuit = 102; cmAbout = 103; cmTasks = 104;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, MainFr, MainCl, PmMenu : LongInt;
  Bmi : Array[0..16 + 16 * 4 - 1] Of Byte;
  PQmsg : Array[0..7] Of LongInt;
  MnTpl : Array[0..1023] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  FullScr, SepSes, ComSes : Boolean;
  StartCmd : String;
  HostCmd : LongInt;                 { commande du fil de PM pour l'hote }
  HostRunning : Boolean;
  LastFull, FullAt : LongInt;
  PmBtn : LongInt;

{ ---- image -> fenetre de PM ---- }

Procedure BmiInit;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, ScrW); WrL(LongInt(@Bmi) + 8, ScrH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 15 Do
  Begin
    { RGB2 : bleu, vert, rouge ; VgaRGB est un COLORREF (BBGGRR) }
    Bmi[16 + I * 4] := (VgaRGB[I] Shr 16) And 255;
    Bmi[17 + I * 4] := (VgaRGB[I] Shr 8) And 255;
    Bmi[18 + I * 4] := VgaRGB[I] And 255;
  End;
End;

Procedure PmBlit(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  P[0] := X1; P[1] := ScrH - Y2; P[2] := X2; P[3] := ScrH - Y1;
  P[4] := X1; P[5] := ScrH - Y2; P[6] := X2; P[7] := ScrH - Y1;
  Dummy := GpiDrawBits(Hps, LongInt(Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure PmFlush(Full : Boolean);
Var X1, Y1, X2, Y2, Hps : LongInt;
Begin
  If Full Then
  Begin
    X1 := 0; Y1 := 0; X2 := ScrW; Y2 := ScrH;
    DirtyOn := False;
  End
  Else
  Begin
    If Not DirtyOn Then Exit;
    X1 := DX1; Y1 := DY1; X2 := DX2; Y2 := DY2;
    DirtyOn := False;
  End;
  Hps := WinGetPS(MainCl);
  If Hps = 0 Then Exit;
  PmBlit(Hps, X1, Y1, X2, Y2);
  Dummy := WinReleasePS(Hps);
End;

{ ---- clavier ---- }

Const
  ScanVkTab : Array[0..88] Of Byte = (
    0, $1B, $31, $32, $33, $34, $35, $36, $37, $38, $39, $30, $BD, $BB, 8, 9,
    $51, $57, $45, $52, $54, $59, $55, $49, $4F, $50, $DB, $DD, $0D, $11, $41, $53,
    $44, $46, $47, $48, $4A, $4B, $4C, $BA, $DE, $C0, $10, $DC, $5A, $58, $43, $56,
    $42, $4E, $4D, $BC, $BE, $BF, $10, $6A, $12, $20, $14, $70, $71, $72, $73, $74,
    $75, $76, $77, $78, $79, $90, $91, $24, $26, $21, $6D, $25, $0C, $27, $6B, $23,
    $28, $22, $2D, $2E, 0, 0, $E2, $7A, $7B);

{ touche : code de balayage, caractere (page 850), etat (1 Maj, 2 Ctrl,
  4 Alt), touche virtuelle de PM (0 si aucune) }
Procedure KeyIn(Sc, Ch, Mods, PmVk : LongInt);
Var Vk, C : LongInt;
Begin
  Vk := 0;
  Case PmVk Of
    $05 : Vk := 8;  $06, $07 : Vk := 9;  $08, $1E : Vk := $0D;  $0D : Vk := $13;  $0F : Vk := $1B;
    $10 : Vk := $20;  $11 : Vk := $21;  $12 : Vk := $22;  $13 : Vk := $23;  $14 : Vk := $24;
    $15 : Vk := $25;  $16 : Vk := $26;  $17 : Vk := $27;  $18 : Vk := $28;  $1A : Vk := $2D;
    $1B : Vk := $2E;  $20..$2B : Vk := $70 + PmVk - $20;
    $09, $0A, $0B, $0C, $0E, $1C, $1D : Exit;   { touches de controle seules }
  End;
  If (Vk = 0) And (Ch <> 0) And (((Ch >= 65) And (Ch <= 90)) Or ((Ch >= 97) And (Ch <= 122)) Or ((Ch >= 48) And (Ch <= 57))) Then
    Vk := VkOfChar(Ch);
  If (Vk = 0) And (Sc > 0) And (Sc <= 88) Then Vk := ScanVkTab[Sc];
  If (Vk = 0) And (Ch <> 0) Then Vk := VkOfChar(Ch);
  If Vk = 0 Then Exit;
  C := 0;
  If (Ch <> 0) And (Ch <> $E0) Then C := OemToAnsiCh(Ch);
  If ((Mods And 2) <> 0) And (C >= 97) And (C <= 122) Then C := C - 96
  Else If ((Mods And 2) <> 0) And (C >= 65) And (C <= 90) Then C := C - 64;
  If (Vk = $0D) Then C := 13;
  If (Vk = 8) Then C := 8;
  If (Vk = $1B) Then C := 27;
  If (Vk = 9) Then C := 9;
  SqPut(WM_KEYDOWN, Vk, Sc, C Or $1000000 Or ((Mods And 7) Shl 16));
  SqPut(WM_KEYUP, Vk, Sc, $1000000 Or ((Mods And 7) Shl 16));
End;

{ ---- souris ---- }

Procedure MouseIn(X, Y, Btn : LongInt);
Var Old : LongInt;
Begin
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  If X >= ScrW Then X := ScrW - 1;
  If Y >= ScrH Then Y := ScrH - 1;
  Old := MouseBtn;
  If (X <> MouseX) Or (Y <> MouseY) Then
  Begin
    MouseX := X; MouseY := Y;
    SqPut(WM_MOUSEMOVE, X, Y, 0);
  End;
  MouseBtn := Btn;
  If ((Old And 1) = 0) And ((Btn And 1) <> 0) Then SqPut(WM_LBUTTONDOWN, X, Y, 0);
  If ((Old And 1) <> 0) And ((Btn And 1) = 0) Then SqPut(WM_LBUTTONUP, X, Y, 0);
  If ((Old And 2) = 0) And ((Btn And 2) <> 0) Then SqPut(WM_RBUTTONDOWN, X, Y, 0);
  If ((Old And 2) <> 0) And ((Btn And 2) = 0) Then SqPut(WM_RBUTTONUP, X, Y, 0);
  If ((Old And 4) = 0) And ((Btn And 4) <> 0) Then SqPut(WM_MBUTTONDOWN, X, Y, 0);
  If ((Old And 4) <> 0) And ((Btn And 4) = 0) Then SqPut(WM_MBUTTONUP, X, Y, 0);
End;

{ ---- fenetre de PM ---- }

Procedure PMAdd(Id : LongInt; S : String);
Var A : LongInt;
Begin
  A := LongInt(@MnTpl);
  If Id = 0 Then WrW(A + MnLen, PMIS_SEPARATOR) Else WrW(A + MnLen, PMIS_TEXT);
  WrW(A + MnLen + 2, 0);
  WrW(A + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(A + MnLen, S, 80);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure PMSubBegin(Id : LongInt; S : String);
Var A : LongInt;
Begin
  A := LongInt(@MnTpl);
  WrW(A + MnLen, PMIS_TEXT Or PMIS_SUBMENU);
  WrW(A + MnLen + 2, 0);
  WrW(A + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(A + MnLen, S, 80);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure PMSubEnd;
Var A : LongInt;
Begin
  A := LongInt(@MnTpl);
  WrW(A + MnSubHdr, MnLen - MnSubHdr);
  WrW(A + MnSubHdr + 2, 0);
  WrW(A + MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure PmBuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  PMSubBegin(300, '~Fichier');
  PMAdd(cmRun, '~Ex'#130'cuter un programme Windows...');
  PMAdd(cmProgman, '~Gestionnaire de programmes');
  PMAdd(cmTasks, '~Liste des t'#131'ches Windows...');
  PMAdd(0, '');
  PMAdd(cmQuit, '~Quitter WIN-OS/2');
  PMSubEnd;
  PMSubBegin(301, 'A~ide');
  PMAdd(cmAbout, '~A propos de WIN-OS/2...');
  PMSubEnd;
  WrW(LongInt(@MnTpl), MnLen); WrW(LongInt(@MnTpl) + 2, 0); WrW(LongInt(@MnTpl) + 4, MnCnt);
  PmMenu := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

Function PmBox(Text, Title : String; Fl : LongInt) : LongInt;
Begin
  PmBox := WinMessageBox(PHWND_DESKTOP, MainFr, Z(Text), Z2(Title), 0, Fl Or PMB_MOVEABLE);
End;

Procedure PmQuit;
Begin
  If TaskCount > 0 Then
  Begin
    If PmBox('Des programmes Windows sont ouverts dans cette session (' + IStr(TaskCount) + ').' + #10 +
             'Quitter WIN-OS/2 les ferme sans enregistrer leurs donn'#130'es.' + #10#10 + 'Quitter quand m'#136'me ?',
             'WIN-OS/2', PMB_YESNO Or PMB_ICONQUESTION) <> PMB_MBIDYES Then Exit;
  End
  Else If PmBox('Cette op'#130'ration met fin '#133' la session WIN-OS/2 ' +
                '(les documents non enregistr'#130's des accessoires sont perdus).' + #10#10 + 'Quitter WIN-OS/2 ?',
                'WIN-OS/2', PMB_YESNO Or PMB_ICONQUESTION) <> PMB_MBIDYES Then Exit;
  SessionEnd := True;
  Dummy := WinPostMsg(MainCl, PWM_QUIT, 0, 0);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Ch, Vk, Sc, Mods, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    PWM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, LongInt(@Rc));
        PmBlit(Hps, 0, 0, ScrW, ScrH);
        Dummy := WinEndPaint(Hps);
      End;
    PWM_ERASEBACKGROUND : MainProc := 0;
    PWM_TIMER :
      Begin
        If SessionEnd Then
        Begin
          Dummy := WinPostMsg(H, PWM_QUIT, 0, 0);
          Exit;
        End;
        { le fil de la session marque les zones a recopier pendant que ce
          fil-ci les recopie : une zone marquee entre la lecture et la
          remise a zero peut se perdre ; une recopie complete suit donc
          chaque rafale de dessin (250 ms apres), et une toutes les 3 s }
        If (KTicks - LastFull > 3000) Or ((FullAt <> 0) And (KTicks - FullAt >= 0)) Then
        Begin
          LastFull := KTicks;
          FullAt := 0;
          PmFlush(True);
        End
        Else If DirtyOn Then
        Begin
          PmFlush(False);
          If FullAt = 0 Then FullAt := KTicks + 250;
          If FullAt = 0 Then FullAt := 1;
        End;
      End;
    PWM_COMMAND :
      Case Mp1 And $FFFF Of
        cmRun : HostCmd := 1;
        cmProgman : HostCmd := 2;
        cmTasks : HostCmd := 3;
        cmQuit : PmQuit;
        cmAbout : Dummy := PmBox('WIN-OS/2 d''OS2-Zero' + #10 +
                    'Environnement Windows 3.1 (mode 386 '#130'tendu) pour les programmes Windows 16 bits.' + #10#10 +
                    'Chaque session WIN-OS/2 est un processus isol'#130' : un programme Windows qui plante ne ' +
                    'ferme que sa propre t'#131'che.' + #10#10 + 'Programmes Windows dans cette session : ' + IStr(TaskCount),
                    'A propos de WIN-OS/2', PMB_OK Or PMB_ICONINFO);
      End;
    PWM_CHAR :
      Begin
        Fl := Mp1 And $FFFF;
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := 1;
          Exit;
        End;
        Sc := (Mp1 Shr 24) And $FF;
        Ch := Mp2 And $FFFF;
        If (Fl And KC_CHAR) = 0 Then Ch := 0;
        Vk := 0;
        If (Fl And KC_VIRTUALKEY) <> 0 Then Vk := (Mp2 Shr 16) And $FFFF;
        Mods := 0;
        If (Fl And KC_SHIFT) <> 0 Then Mods := Mods Or 1;
        If (Fl And KC_CTRL) <> 0 Then Mods := Mods Or 2;
        If (Fl And KC_ALT) <> 0 Then Mods := Mods Or 4;
        KeyIn(Sc, Ch, Mods, Vk);
        MainProc := 1;
      End;
    PWM_MOUSEMOVE, PWM_BUTTON1DOWN, PWM_BUTTON1UP, PWM_BUTTON1DBLCLK, PWM_BUTTON2DOWN, PWM_BUTTON2UP,
    PWM_BUTTON2DBLCLK, PWM_BUTTON3DOWN, PWM_BUTTON3UP, PWM_BUTTON3DBLCLK :
      Begin
        X := S16(Mp1); Y := ScrH - 1 - S16(Mp1 Shr 16);
        Case Msg Of
          PWM_BUTTON1DOWN, PWM_BUTTON1DBLCLK : PmBtn := PmBtn Or 1;
          PWM_BUTTON1UP : PmBtn := PmBtn And Not 1;
          PWM_BUTTON2DOWN, PWM_BUTTON2DBLCLK : PmBtn := PmBtn Or 2;
          PWM_BUTTON2UP : PmBtn := PmBtn And Not 2;
          PWM_BUTTON3DOWN, PWM_BUTTON3DBLCLK : PmBtn := PmBtn Or 4;
          PWM_BUTTON3UP : PmBtn := PmBtn And Not 4;
        End;
        If (Msg = PWM_BUTTON1DOWN) Or (Msg = PWM_BUTTON2DOWN) Or (Msg = PWM_BUTTON3DOWN) Or
           (Msg = PWM_BUTTON1DBLCLK) Or (Msg = PWM_BUTTON2DBLCLK) Or (Msg = PWM_BUTTON3DBLCLK) Then
        Begin
          Dummy := WinSetFocus(PHWND_DESKTOP, H);
          Dummy := WinSetCapture(PHWND_DESKTOP, H);
        End;
        If (PmBtn = 0) And (Msg <> PWM_MOUSEMOVE) Then Dummy := WinSetCapture(PHWND_DESKTOP, 0);
        MouseIn(X, Y, PmBtn);
        MainProc := 1;
      End;
    PWM_CLOSE : PmQuit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure PmRun;
Var Fl, Cx, Cy, Dw, Dh, X, Y : LongInt; Rc : Array[0..3] Of LongInt; Ttl : String;
Begin
  { session distincte : son titre la distingue de la session commune }
  Ttl := 'WIN-OS/2';
  If SepSes Then Ttl := 'WIN-OS/2 (session distincte)';
  Dummy := WinRegisterClass(Hab, Z('WinOs2Screen'), LongInt(@MainProc), 0, 0);
  Fl := PFCF_TITLEBAR Or PFCF_SYSMENU Or PFCF_MINBUTTON Or PFCF_DLGBORDER Or PFCF_TASKLIST;
  MainCl := 0;
  MainFr := WinCreateStdWindow(PHWND_DESKTOP, 0, LongInt(@Fl), Z('WinOs2Screen'), Z2(Ttl), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then
  Begin
    Log('Fenetre de PM impossible');
    Exit;
  End;
  PmBuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  Dw := Rc[2] - Rc[0]; Dh := Rc[3] - Rc[1];
  Cx := WinQuerySysValue(PHWND_DESKTOP, PSV_CXSCREEN); Cy := WinQuerySysValue(PHWND_DESKTOP, PSV_CYSCREEN);
  X := (Cx - Dw) Div 2; Y := (Cy - Dh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(MainFr, PHWND_TOP, X, Y, Dw, Dh, PSWP_SIZE Or PSWP_MOVE Or PSWP_ZORDER Or PSWP_SHOW Or PSWP_ACTIVATE);
  Dummy := WinSetFocus(PHWND_DESKTOP, MainCl);
  Dummy := WinStartTimer(Hab, MainCl, 1, 30);
  While WinGetMsg(Hab, LongInt(@PQmsg), 0, 0, 0) <> 0 Do
  Begin
    { Alt+F4 : PM le change en WM_SYSCOMMAND SC_CLOSE pour le cadre ; il
      revient au programme Windows actif de la session (comme dans
      Windows 3.1), pas a la fenetre de PM }
    If (PQmsg[1] = PWM_SYSCOMMAND) And ((PQmsg[2] And $FFFF) = PSC_CLOSE) And
       ((PQmsg[3] And $FFFF) = PCMDSRC_ACCELERATOR) Then KeyIn($3E, 0, 4, $23)
    Else Dummy := WinDispatchMsg(Hab, LongInt(@PQmsg));
  End;
  SessionEnd := True;
  Dummy := WinDestroyWindow(MainFr);
End;

{ taille de l'ecran de la session en fenetre : 640 x 480 si le bureau de
  PM le permet, sinon ce qui tient avec le cadre et le menu }
Procedure PmScreenSize;
Var Cx, Cy, W, H : LongInt;
Begin
  ScrW := 640; ScrH := 480;
  Cx := WinQuerySysValue(PHWND_DESKTOP, PSV_CXSCREEN); Cy := WinQuerySysValue(PHWND_DESKTOP, PSV_CYSCREEN);
  W := Cx - 8; H := Cy - 8 - 20 - 20 - 20;
  If W < ScrW Then ScrW := W And Not 7;
  If H < ScrH Then ScrH := H And Not 7;
  If ScrW < 320 Then ScrW := 320;
  If ScrH < 200 Then ScrH := 200;
End;

{ ---- plein ecran (VGA 12h) ---- }

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Const
  CurMask : Array[0..18] Of Word = (
    $8000, $C000, $E000, $F000, $F800, $FC00, $FE00, $FF00, $FF80, $FFC0, $FE00, $EF00, $CF00, $8780, $0780, $0380,
    $0000, $0000, $0000);
  CurImg : Array[0..18] Of Word = (
    $0000, $4000, $6000, $7000, $7800, $7C00, $7E00, $7F00, $7F80, $7C00, $6C00, $4600, $0600, $0300, $0300, $0000,
    $0000, $0000, $0000);

Var
  FsCurX, FsCurY : LongInt;
  FsLine : Array[0..639] Of Byte;

Procedure FsPalette;
Const AttrMap : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var I : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    OutB($3C8, AttrMap[I]);
    OutB($3C9, (VgaRGB[I] And $FF) Shr 2);
    OutB($3C9, ((VgaRGB[I] Shr 8) And $FF) Shr 2);
    OutB($3C9, ((VgaRGB[I] Shr 16) And $FF) Shr 2);
  End;
End;

{ ---- affichage plein ecran ----
  Deux facons d'ecrire l'image de WIN-OS/2 (Fb, 8 bits par pel, couleurs
  0 a 15) dans l'ecran :
  - mode VESA 640 x 480 en 256 couleurs a memoire lineaire (KrnVideo 2 et
    3, comme PM) : chaque ligne est recopiee telle quelle, quatre pels a
    la fois ; la palette (DAC) recoit les 16 couleurs du VGA. C'est le
    cas de VirtualBox, de QEMU et de la plupart des cartes ;
  - sinon VGA 12h (640 x 480, 16 couleurs en quatre plans) : les pels
    sont convertis en plans par une table (FsTab : 8 decalages pour 8
    pels et les 4 plans a la fois), compares a une copie de l'ecran
    (FsShad) et seuls les mots de 32 bits changes sont ecrits ; le
    registre de masque des plans n'est reecrit que s'il change.
  Avant, chaque ligne etait reecrite octet par octet dans les 4 plans,
  avec 8 ecritures de ports par ligne : sous VirtualBox, ou chaque acces
  a la memoire du VGA est emule, l'ecran se dessinait tres lentement. }

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsMask : LongInt;
  FsShadOk, FsNoVbe : Boolean;
  FsTab : Array[0..255] Of LongInt;
  FsShad : Array[0..3, 0..9599] Of LongInt;
  FsPl : Array[0..3, 0..19] Of LongInt;

{ un mode VESA 640 x 480 x 8 a memoire lineaire ; 0 s'il n'y en a pas }
Procedure FsFindVbe;
Var I, N : LongInt; E : Array[0..12] Of LongInt;
Begin
  FsVbe := 0; FsLfb := 0; FsVbeLfb := 0; FsPitch := 0;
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

{ table de conversion : bit P de la couleur -> bit 0 de l'octet P }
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

{ mettre la session en mode graphique : VESA 8 bits, sinon VGA 12h }
Procedure FsSetMode;
Var I : LongInt;
Begin
  FsShadOk := False; FsMask := -1;
  If (FsVbe <> 0) And (KVideo(3, FsVbe, 0) = 0) Then
  Begin
    FsLfb := FsVbeLfb;
    { 256 couleurs : la valeur du pel est l'entree du DAC }
    OutB($3C8, 0);
    For I := 0 To 15 Do
    Begin
      OutB($3C9, (VgaRGB[I] And $FF) Shr 2);
      OutB($3C9, ((VgaRGB[I] Shr 8) And $FF) Shr 2);
      OutB($3C9, ((VgaRGB[I] Shr 16) And $FF) Shr 2);
    End;
    Exit;
  End;
  FsLfb := 0;
  Dummy := KVideo(4, $12, 0);
  FsPalette;
End;

{ la ligne Y de l'image, pointeur compris, dans FsLine[Xa..Xb-1] }
Procedure FsBuildLine(Y, Xa, Xb : LongInt);
Var X, Src, Cy, Cx, K, M : LongInt;
Begin
  Src := PixIdx(0, Y);
  For X := Xa To Xb - 1 Do FsLine[X] := Fb^[Src + X];
  Cy := Y - FsCurY;
  If (Cy >= 0) And (Cy < 19) And (CursorCount >= 0) Then
    For K := 0 To 15 Do
    Begin
      Cx := FsCurX + K;
      If (Cx >= Xa) And (Cx < Xb) And (Cx < ScrW) Then
      Begin
        M := $8000 Shr K;
        If (CurImg[Cy] And M) <> 0 Then FsLine[Cx] := 15
        Else If (CurMask[Cy] And M) <> 0 Then FsLine[Cx] := 0;
      End;
    End;
End;

Procedure FsFlushRect(X1, Y1, X2, Y2 : LongInt);
Var Y, X, P, Xd1, Xd2, D, G, K, A, Acc, W : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X1 >= X2) Or (Y1 >= Y2) Then Exit;
  { mots de 32 bits : 4 pels (VESA) ou 32 pels (plans du VGA) }
  If FsLfb <> 0 Then
  Begin
    Xd1 := X1 And Not 3; Xd2 := (X2 + 3) And Not 3;
    For Y := Y1 To Y2 - 1 Do
    Begin
      FsBuildLine(Y, Xd1, Xd2);
      A := FsLfb + Y * FsPitch;
      X := Xd1;
      While X < Xd2 Do
      Begin
        PL(A + X)^ := PL(LongInt(@FsLine[X]))^;
        Inc(X, 4);
      End;
    End;
    Exit;
  End;
  Xd1 := X1 Shr 5; Xd2 := (X2 + 31) Shr 5;
  If Xd2 > 20 Then Xd2 := 20;
  OutB($3CE, 5); OutB($3CF, 0);      { mode d'ecriture 0 }
  OutB($3CE, 1); OutB($3CF, 0);      { pas de set/reset }
  OutB($3CE, 3); OutB($3CF, 0);
  OutB($3CE, 8); OutB($3CF, $FF);    { tous les bits }
  For Y := Y1 To Y2 - 1 Do
  Begin
    FsBuildLine(Y, Xd1 * 32, Xd2 * 32);
    { 8 pels -> un octet de chacun des 4 plans }
    For D := Xd1 To Xd2 - 1 Do
    Begin
      For P := 0 To 3 Do FsPl[P, D] := 0;
      For G := 0 To 3 Do
      Begin
        Acc := 0;
        X := D * 32 + G * 8;
        For K := 0 To 7 Do Acc := (Acc Shl 1) Or FsTab[FsLine[X + K]];
        For P := 0 To 3 Do
          FsPl[P, D] := FsPl[P, D] Or (((Acc Shr (P * 8)) And $FF) Shl (G * 8));
      End;
    End;
    A := $A0000 + Y * 80;
    W := Y * 20;
    For P := 0 To 3 Do
      For D := Xd1 To Xd2 - 1 Do
        If Not FsShadOk Or (FsShad[P, W + D] <> FsPl[P, D]) Then
        Begin
          If FsMask <> P Then
          Begin
            OutB($3C4, 2); OutB($3C5, 1 Shl P);
            FsMask := P;
          End;
          PL(A + D * 4)^ := FsPl[P, D];
          FsShad[P, W + D] := FsPl[P, D];
        End;
  End;
  If (X1 = 0) And (Y1 = 0) And (X2 = ScrW) And (Y2 = ScrH) Then FsShadOk := True;
End;

{ ---- souris integree de VirtualBox et de VMware (plein ecran) ----
  Sous VirtualBox avec l'integration de la souris (et sous VMware avec
  les VMware Tools), le pointeur de l'hote est cache par VBOXGST.DLL et
  les paquets PS/2 ne portent plus de deplacement : la position est
  absolue (0..65535) et se lit par la fonction 1 de VBOXGST.DLL (ou
  VMWTOOLS.DLL), commande 2, comme le fait MOUCALLS.DLL pour les
  sessions en mode texte. Sans cela, le pointeur de WIN-OS/2 plein ecran
  restait immobile au centre (ou semblait disparaitre). Les paquets du
  Serveur Bureau a distance (bit 16) sont aussi absolus. }

Var
  FsAbFn : LongInt;
  FsAbPk : Array[0..7] Of LongInt;
  FsAbName : Array[0..15] Of Byte;
  FsAbFail : Array[0..63] Of Byte;

Function FsCallPtr1(F, A1 : LongInt) : LongInt;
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
  FsCallPtr1 := R;
End;

{ lecture d'un mot de configuration PCI (bus 0, fonction 0) }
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

{ le VMMDev de VirtualBox (PCI 80EEh:CAFEh) est-il present ? }
Function FsVmmDev : Boolean;
Var D : LongInt;
Begin
  FsVmmDev := False;
  For D := 0 To 31 Do
    If FsPciId(D) = LongInt($CAFE80EE) Then FsVmmDev := True;
End;

{ porte derobee de VMware (port 5658h) et carte VMware SVGA II
  (PCI 15ADh:0405h) ; QEMU repond aussi a la porte derobee }
Function FsVmware : Boolean;
Var A, B, D : LongInt; R : Boolean;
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
  R := (B = 1447909480) And (A <> -1);
  If R Then
  Begin
    R := False;
    For D := 0 To 31 Do
      If FsPciId(D) = $040515AD Then R := True;
  End;
  FsVmware := R;
End;

{ position absolue (0..65535) ; faux si la souris n'est pas integree
  (machine reelle, QEMU, ou souris capturee par l'hote) }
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
    If DosLoadModule(LongInt(@FsAbFail), 64, LongInt(@FsAbName), LongInt(@H)) = 0 Then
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
  { VMware : les boutons viennent aussi de la souris absolue }
  If FsAbPk[4] <> 0 Then Bt := FsAbPk[3] And 7;
  FsAbs := True;
End;

Procedure FsRun;
Var Mine : Boolean; Ep, E, Sa, K, Sc, Ch, St, Mods, Bt, X, Y, B, Ax, Ay, T0 : LongInt;
    Kb : Array[0..3] Of LongInt; Mo : Array[0..3] Of LongInt; Sx : Array[0..15] Of LongInt;
Begin
  Dummy := KSes(8, 1, 0);           { la session est graphique }
  FsInitTab;
  FsFindVbe;
  Sa := KSes(15, 0, 0);
  Mine := False; Ep := -1;
  FsCurX := ScrW Div 2; FsCurY := ScrH Div 2;
  MouseX := FsCurX; MouseY := FsCurY;
  While Not SessionEnd Do
  Begin
    If KSes(9, 0, 0) = 1 Then
    Begin
      E := KSes(2, 0, 0);
      If Not Mine Or (E <> Ep) Then
      Begin
        Mine := True; Ep := E;
        FsSetMode;
        DirtyOn := False;
        FullAt := 0;
        T0 := KTicks;
        FsFlushRect(0, 0, ScrW, ScrH);
        If FsLfb <> 0 Then
          Log('Plein ecran : VESA 640 x 480 x 8 (mode ' + IStr(FsVbe) + '), recopie de l''ecran ' + IStr(KTicks - T0) + ' ms')
        Else
          Log('Plein ecran : VGA 640 x 480 x 16 (plans), recopie de l''ecran ' + IStr(KTicks - T0) + ' ms');
        While KMouRead(LongInt(@Mo)) = 1 Do ;
      End;
      { clavier }
      While KKbdRead(LongInt(@Kb), 0) = 1 Do
      Begin
        Sc := (Kb[0] Shr 8) And $FF; Ch := Kb[0] And $FF; St := Kb[1];
        Mods := 0;
        If (St And 3) <> 0 Then Mods := Mods Or 1;
        If (St And 4) <> 0 Then Mods := Mods Or 2;
        If (St And 8) <> 0 Then Mods := Mods Or 4;
        If Ch = $E0 Then Ch := 0;
        KeyIn(Sc, Ch, Mods, 0);
      End;
      { souris }
      X := FsCurX; Y := FsCurY; Bt := MouseBtn;
      K := 0;
      While (K < 64) And (KMouRead(LongInt(@Mo)) = 1) Do
      Begin
        B := Mo[2];
        If (B And $10000) <> 0 Then
        Begin
          { paquet absolu du Serveur Bureau a distance }
          X := (Mo[0] * ScrW) Div 65536; Y := (Mo[1] * ScrH) Div 65536;
        End
        Else If FsAbs(Ax, Ay, B) Then
        Begin
          { souris integree : le paquet PS/2 ne porte que les boutons }
          X := (Ax * ScrW) Div 65536; Y := (Ay * ScrH) Div 65536;
        End
        Else
        Begin
          X := X + Mo[0]; Y := Y + Mo[1];
        End;
        B := B And 7;
        If X < 0 Then X := 0;
        If Y < 0 Then Y := 0;
        If X >= ScrW Then X := ScrW - 1;
        If Y >= ScrH Then Y := ScrH - 1;
        If B <> Bt Then
        Begin
          MouseIn(X, Y, B);
          Bt := B;
        End;
        Inc(K);
      End;
      { souris integree : la position peut changer sans paquet PS/2 }
      If K = 0 Then
      Begin
        B := Bt;
        If FsAbs(Ax, Ay, B) Then
        Begin
          X := (Ax * ScrW) Div 65536; Y := (Ay * ScrH) Div 65536;
          If X >= ScrW Then X := ScrW - 1;
          If Y >= ScrH Then Y := ScrH - 1;
          If B <> Bt Then
          Begin
            MouseIn(X, Y, B);
            Bt := B;
          End;
        End;
      End;
      If (X <> FsCurX) Or (Y <> FsCurY) Then
      Begin
        Dirty(FsCurX, FsCurY, FsCurX + 16, FsCurY + 19);
        FsCurX := X; FsCurY := Y;
        Dirty(X, Y, X + 16, Y + 19);
        MouseIn(X, Y, Bt);
      End;
      { meme rattrapage qu'en fenetre (zone perdue entre les deux fils) }
      If (FullAt <> 0) And (KTicks - FullAt >= 0) Then
      Begin
        FullAt := 0;
        DirtyOn := False;
        FsFlushRect(0, 0, ScrW, ScrH);
      End
      Else If DirtyOn Then
      Begin
        DirtyOn := False;
        FsFlushRect(DX1, DY1, DX2, DY2);
        If FullAt = 0 Then FullAt := KTicks + 300;
        If FullAt = 0 Then FullAt := 1;
      End;
    End
    Else Mine := False;
    Dummy := DosSleep(20);
  End;
  Dummy := KVideo(4, 3, 0);
  Sx[0] := Sa;
End;

{ ---- fil de l'hote (tache 0) ---- }

Procedure ProgmanInit; Forward;
Procedure ProgmanShow; Forward;
Procedure RunDialog; Forward;
Procedure TaskListDialog; Forward;

Function RunBuiltin(Cmd : String) : Boolean; Forward;

Procedure StartError(Cmd : String; R : LongInt);
Var S : String;
Begin
  Case R Of
    2, 3 : S := 'Impossible de trouver le programme ' + Cmd + '.';
    8 : S := 'M'#130'moire insuffisante pour lancer ' + Cmd + '.';
    11 : S := Cmd + ' n''est pas un programme Windows valide.';
  Else
    S := 'Impossible de lancer ' + Cmd + ' (erreur ' + IStr(R) + ').' + #13 + NeErr;
  End;
  Dummy := MsgBox(0, S, 'WIN-OS/2', $10);
End;

Procedure RunCmd(Cmd : String);
Var R, K : LongInt; P : String;
Begin
  Cmd := Trim(Cmd);
  If Cmd = '' Then Exit;
  { accessoires integres (Bloc-notes, Horloge...) et documents }
  If RunBuiltin(Cmd) Then Exit;
  P := Cmd;
  K := Pos(' ', P);
  If K > 0 Then P := Copy(P, 1, K - 1);
  P := FindProgram(P);
  If (P <> '') And (Pos('\', P) > 0) Then CurDir := DirName(P);
  R := StartTask(Cmd, 1);
  If (R >= 0) And (R < 32) Then StartError(Cmd, R);
End;

Function HostThread(Arg : LongInt) : LongInt;
Var Buf : Array[0..259] Of Byte; Last : LongInt;
Begin
  TkTid[0] := KThreadId;
  W16Lock(0);
  HostRunning := True;
  ProgmanInit;
  If StartCmd <> '' Then RunCmd(StartCmd);
  Last := 0;
  While Not SessionEnd Do
  Begin
    If ComSes And (KTicks - Last > 250) Then
    Begin
      Last := KTicks;
      If KTask(KT_COMMON, 3, LongInt(@Buf), 0) = 1 Then
      Begin
        RunCmd(GetZ(LongInt(@Buf)));
        If FullScr Then Dummy := 0;
      End;
    End;
    If HostReq <> 0 Then
    Begin
      HostCmd := HostReq;
      HostReq := 0;
    End;
    Case HostCmd Of
      1 : Begin HostCmd := 0; RunDialog; End;
      2 : Begin HostCmd := 0; ProgmanShow; End;
      3 : Begin HostCmd := 0; TaskListDialog; End;
    End;
    If GetMsgOnce(0, 0, 0, 0, True) Then
    Begin
      If MsgM = WM_QUIT Then Continue;
      Dummy := Ord(TranslateMsg(MsgW, MsgM, MsgWp, MsgLp));
      Dummy := DispatchMsg(MsgW, MsgM, MsgWp, MsgLp, MsgTime);
    End
    Else
    Begin
      If (CaretW <> 0) And WUsed[CaretW] And (WTask[CaretW] = 0) Then CaretTick;
      TaskYield(10);
    End;
  End;
  W16Unlock;
  HostThread := 0;
End;

{ ==================================================================== }
{ Partie 10 - Gestionnaire de programmes et accessoires (fenetres       }
{ natives de la tache 0 : elles ne passent pas par du code 16 bits)    }
{ ==================================================================== }

Const
  MaxGrp = 8;
  MaxItem = 96;
  MaxNp = 8;
  { commandes du gestionnaire de programmes }
  cPmNew = 200; cPmOpen = 201; cPmDelete = 202; cPmProps = 203; cPmRun = 204; cPmExit = 205;
  cPmMinRun = 210; cPmCascade = 220; cPmTile = 221; cPmArrange = 222; cPmHelp = 230; cPmAbout = 231;
  cPmGroup0 = 300;
  { bloc-notes }
  cNpNew = 1; cNpOpen = 2; cNpSave = 3; cNpSaveAs = 4; cNpExit = 5; cNpCut = 10; cNpCopy = 11; cNpPaste = 12;
  cNpDel = 13; cNpAll = 14; cNpTime = 15; cNpFind = 20; cNpFindNext = 21; cNpAbout = 30;
  { horloge }
  cCkAnalog = 1; cCkDigital = 2; cCkSeconds = 3; cCkDate = 4; cCkAbout = 5;
  { taquin }
  cTqNew = 1; cTqExit = 2; cTqAbout = 3;
  { gestionnaire de fichiers }
  cFmOpen = 1; cFmRun = 2; cFmCopy = 3; cFmRename = 4; cFmDelete = 5; cFmMkDir = 6; cFmExit = 7; cFmRefresh = 8;
  cFmAbout = 9;

Var
  PmWin, PmClient, PmMenuH, PmWinMenu : LongInt;
  GrpN : LongInt;
  GrpName : Array[0..MaxGrp - 1] Of String[39];
  GrpWin, GrpSel : Array[0..MaxGrp - 1] Of LongInt;
  ItN : LongInt;
  ItGrp, ItIcon : Array[0..MaxItem - 1] Of LongInt;
  ItUser : Array[0..MaxItem - 1] Of Boolean;
  ItTitle : Array[0..MaxItem - 1] Of String[39];
  ItCmd : Array[0..MaxItem - 1] Of String[127];
  IcPm, IcGroup, IcNote, IcClock, IcCalc, IcTaquin, IcFile, IcTasks, IcRead, IcRun : LongInt;
  PmMinOnRun : Boolean;
  LastRun : String;
  PmIniName : String;
  NpUsed : Array[0..MaxNp - 1] Of Boolean;
  NpEd : Array[0..MaxNp - 1] Of LongInt;
  NpFile : Array[0..MaxNp - 1] Of String[79];
  NpFind : String;
  NpLastW : LongInt;
  CkMode, CkSec, CkDate : Boolean;
  ClockN : LongInt;

{ ---- utilitaires ---- }

Function NewIcon : LongInt;
Var I : LongInt;
Begin
  I := IcoNew;
  If I >= 0 Then GStock[I] := 1;
  NewIcon := I;
End;

Function HIcon(I : LongInt) : LongInt;
Begin
  If I < 0 Then HIcon := 0 Else HIcon := GdiBase + I;
End;

Procedure IcoLine(I, X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    IcoPix(I, X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  End;
End;

{ petite fenetre dessinee dans une icone }
Procedure IcoWin(I, X1, Y1, X2, Y2, Cap : LongInt);
Begin
  IcoRect(I, X1, Y1, X2, Y2, C_WHITE);
  IcoRect(I, X1, Y1, X2, Y1 + 3, Cap);
  IcoFrame(I, X1, Y1, X2, Y2, C_BLACK);
End;

{ icones propres de WIN-OS/2 (dessinees ici, aucune image reprise) }
Procedure MakePmIcons;
Var I, K, X, Y : LongInt;
Begin
  { gestionnaire de programmes : fenetre et quatre petits programmes }
  I := NewIcon; IcPm := HIcon(I);
  If I >= 0 Then
  Begin
    IcoWin(I, 1, 3, 30, 28, C_NAVY);
    IcoRect(I, 2, 7, 29, 27, C_TEAL);
    IcoRect(I, 5, 10, 12, 16, C_YELLOW); IcoFrame(I, 5, 10, 12, 16, C_BLACK);
    IcoRect(I, 18, 10, 25, 16, C_RED); IcoFrame(I, 18, 10, 25, 16, C_BLACK);
    IcoRect(I, 5, 19, 12, 25, C_LIME); IcoFrame(I, 5, 19, 12, 25, C_BLACK);
    IcoRect(I, 18, 19, 25, 25, C_WHITE); IcoFrame(I, 18, 19, 25, 25, C_BLACK);
  End;
  { groupe : fenetre avec six petites icones }
  I := NewIcon; IcGroup := HIcon(I);
  If I >= 0 Then
  Begin
    IcoWin(I, 2, 4, 29, 27, C_NAVY);
    For K := 0 To 5 Do
    Begin
      X := 5 + (K Mod 3) * 8; Y := 10 + (K Div 3) * 8;
      IcoRect(I, X, Y, X + 5, Y + 5, C_TEAL + (K Mod 2) * (C_BLUE - C_TEAL));
      IcoFrame(I, X, Y, X + 5, Y + 5, C_BLACK);
    End;
  End;
  { bloc-notes : feuille ligneee, reliure en spirale }
  I := NewIcon; IcNote := HIcon(I);
  If I >= 0 Then
  Begin
    IcoRect(I, 5, 4, 26, 30, C_WHITE);
    IcoFrame(I, 5, 4, 26, 30, C_BLACK);
    IcoRect(I, 5, 4, 26, 8, C_AQUA);
    IcoFrame(I, 5, 4, 26, 8, C_BLACK);
    For K := 0 To 4 Do IcoRect(I, 8 + K * 4, 2, 9 + K * 4, 6, C_GRAY);
    For K := 0 To 4 Do IcoLine(I, 8, 12 + K * 4, 23 - (K Mod 2) * 5, 12 + K * 4, C_NAVY);
  End;
  { horloge : cadran rond }
  I := NewIcon; IcClock := HIcon(I);
  If I >= 0 Then
  Begin
    IcoDisk(I, 16, 16, 15, C_WHITE, C_NAVY);
    IcoDisk(I, 16, 16, 13, C_WHITE, C_TEAL);
    For K := 0 To 11 Do
      IcoPix(I, 16 + Round(11 * Sin(K * Pi / 6)), 16 - Round(11 * Cos(K * Pi / 6)), C_BLACK);
    IcoLine(I, 16, 16, 16, 7, C_BLACK);
    IcoLine(I, 15, 16, 15, 7, C_BLACK);
    IcoLine(I, 16, 16, 22, 19, C_BLACK);
    IcoLine(I, 16, 16, 10, 24, C_RED);
  End;
  { calculatrice }
  I := NewIcon; IcCalc := HIcon(I);
  If I >= 0 Then
  Begin
    IcoRect(I, 5, 1, 26, 30, C_LTGRAY);
    IcoFrame(I, 5, 1, 26, 30, C_BLACK);
    IcoRect(I, 8, 4, 23, 9, C_LIME);
    IcoFrame(I, 8, 4, 23, 9, C_BLACK);
    For K := 0 To 11 Do
    Begin
      X := 8 + (K Mod 3) * 6; Y := 12 + (K Div 3) * 5;
      If (K Mod 3) = 2 Then IcoRect(I, X, Y, X + 3, Y + 2, C_RED) Else IcoRect(I, X, Y, X + 3, Y + 2, C_GRAY);
    End;
  End;
  { taquin : quatre fois quatre carreaux }
  I := NewIcon; IcTaquin := HIcon(I);
  If I >= 0 Then
  Begin
    IcoRect(I, 1, 1, 30, 30, C_GRAY);
    IcoFrame(I, 1, 1, 30, 30, C_BLACK);
    For K := 0 To 14 Do
    Begin
      X := 3 + (K Mod 4) * 7; Y := 3 + (K Div 4) * 7;
      If ((K + K Div 4) Mod 2) = 0 Then IcoRect(I, X, Y, X + 5, Y + 5, C_YELLOW)
      Else IcoRect(I, X, Y, X + 5, Y + 5, C_RED);
      IcoLine(I, X, Y + 5, X + 5, Y + 5, C_BLACK);
      IcoLine(I, X + 5, Y, X + 5, Y + 5, C_BLACK);
    End;
  End;
  { gestionnaire de fichiers : classeur et dossier }
  I := NewIcon; IcFile := HIcon(I);
  If I >= 0 Then
  Begin
    IcoRect(I, 3, 3, 24, 29, C_LTGRAY);
    IcoFrame(I, 3, 3, 24, 29, C_BLACK);
    IcoFrame(I, 5, 5, 22, 15, C_BLACK);
    IcoFrame(I, 5, 17, 22, 27, C_BLACK);
    IcoRect(I, 11, 9, 16, 10, C_BLACK);
    IcoRect(I, 11, 21, 16, 22, C_BLACK);
    IcoRect(I, 15, 14, 30, 27, C_YELLOW);
    IcoRect(I, 15, 12, 21, 14, C_YELLOW);
    IcoFrame(I, 15, 14, 30, 27, C_BLACK);
  End;
  { liste des taches : fenetres empilees }
  I := NewIcon; IcTasks := HIcon(I);
  If I >= 0 Then
  Begin
    IcoWin(I, 1, 2, 18, 14, C_GRAY);
    IcoWin(I, 7, 9, 24, 21, C_GRAY);
    IcoWin(I, 13, 16, 30, 29, C_NAVY);
  End;
  { lisez-moi : page et lettre i }
  I := NewIcon; IcRead := HIcon(I);
  If I >= 0 Then
  Begin
    IcoRect(I, 6, 2, 25, 29, C_WHITE);
    IcoFrame(I, 6, 2, 25, 29, C_BLACK);
    IcoDisk(I, 16, 15, 8, C_BLUE, C_NAVY);
    IcoRect(I, 15, 10, 16, 11, C_WHITE);
    IcoRect(I, 15, 13, 16, 20, C_WHITE);
  End;
  { executer : fleche vers une fenetre }
  I := NewIcon; IcRun := HIcon(I);
  If I >= 0 Then
  Begin
    IcoWin(I, 10, 8, 30, 27, C_NAVY);
    For K := 0 To 5 Do IcoLine(I, 1, 14 + K, 12, 14 + K, C_GREEN);
    For K := 0 To 6 Do IcoLine(I, 12 + K, 10 + K, 12 + K, 23 - K, C_GREEN);
  End;
End;

Procedure MAdd(H, Id : LongInt; S : String);
Begin
  Dummy := Ord(MenuInsert(H, -1, 0, Id, S));
End;

Procedure MSep(H : LongInt);
Begin
  Dummy := Ord(MenuInsert(H, -1, MF_SEPARATOR, 0, ''));
End;

Procedure MPop(Bar, Sub : LongInt; S : String);
Begin
  Dummy := Ord(MenuInsert(Bar, -1, MF_POPUP, Sub, S));
End;

Procedure MCheck(H, Id : LongInt; On : Boolean);
Var K, InM, Ps : LongInt;
Begin
  K := MenuFind(H, Id, 0, InM, Ps);
  If K < 0 Then Exit;
  If On Then MiFlags[K] := MiFlags[K] Or MF_CHECKED Else MiFlags[K] := MiFlags[K] And Not MF_CHECKED;
End;

{ fenetre native de premier niveau (cachee : ShowWin ensuite) }
Function NatWin(Cls, Title : String; Style, X, Y, Cx, Cy, Menu : LongInt) : LongInt;
Var M : LongInt;
Begin
  M := XMark;
  NatWin := CreateWin(0, XStr(Cls), XStr(Title), Style And Not WS_VISIBLE, X, Y, Cx, Cy, 0, Menu, 0, 0);
  XRelease(M);
End;

Function NatChild(P : LongInt; Cls, Txt : String; Style, X, Y, Cx, Cy, Id : LongInt) : LongInt;
Var M, T : LongInt;
Begin
  M := XMark;
  If Txt = '' Then T := 0 Else T := XStr(Txt);
  NatChild := CreateWin(0, XStr(Cls), T, WS_CHILD Or WS_VISIBLE Or Style, X, Y, Cx, Cy, HW(P), Id, 0, 0);
  XRelease(M);
End;

Procedure InvalClient(W : LongInt);
Begin
  If (W > 1) And WUsed[W] Then InvalW(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
End;

{ ligne avec decoupage courant }
Procedure CLine(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    CPix(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  End;
  Dirty(Min(X1, X2), Min(Y1, Y2), Max(X1, X2) + 1, Max(Y1, Y2) + 1);
End;

{ caractere agrandi N fois }
Procedure BigChar(X, Y, Ch, N, C : LongInt);
Var R, B, Bits : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    Bits := Font[GlyphMap[Ch And 255] * 16 + R];
    For B := 0 To 7 Do
      If (Bits And ($80 Shr B)) <> 0 Then CFill(X + B * N, Y + R * N, X + B * N + N, Y + R * N + N, C);
  End;
End;

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Procedure NowTime(Var H, M, S, D, Mo, Y, Wd : LongInt);
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  H := B[0]; M := B[1]; S := B[2]; D := B[4]; Mo := B[5]; Y := B[6] + B[7] * 256; Wd := B[10];
End;

Function DayName(Wd : LongInt) : String;
Begin
  Case Wd Of
    0 : DayName := 'dimanche';
    1 : DayName := 'lundi';
    2 : DayName := 'mardi';
    3 : DayName := 'mercredi';
    4 : DayName := 'jeudi';
    5 : DayName := 'vendredi';
  Else
    DayName := 'samedi';
  End;
End;

Function WriteFileAll(Path : String; A, N : LongInt) : Boolean;
Var H, Act, Got : Array[0..3] Of LongInt; Rc : LongInt;
Begin
  WriteFileAll := False;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, $12, $42, 0);
  If Rc <> 0 Then Exit;
  Got[0] := 0;
  Rc := 0;
  If N > 0 Then Rc := DosWrite(H[0], A, N, LongInt(@Got));
  Dummy := DosSetFileSize(H[0], N);
  Dummy := DosClose(H[0]);
  WriteFileAll := (Rc = 0) And (Got[0] = N);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  S := BaseName(S);
  K := Pos('.', S);
  If K = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, K + 1, 3));
End;

{ ---- boites de dialogue de l'hote ---- }

Function HostInput(Owner : LongInt; Title, Prompt : String; Var S : String) : Boolean;
Var D, Ed, Id : LongInt;
Begin
  HostInput := False;
  D := HostDlgNew(Owner, Title, 380, 92);
  If D = 0 Then Exit;
  Dummy := HostCtl(D, 'STATIC', Prompt, 0, 12, 10, 250, 16, $FFFF);
  Ed := HostCtl(D, 'EDIT', S, WS_BORDER Or WS_TABSTOP Or ES_AUTOHSCROLL, 12, 30, 250, 22, 100);
  Dummy := HostCtl(D, 'BUTTON', 'OK', WS_TABSTOP Or 1, 276, 8, 92, 26, IDOK);
  Dummy := HostCtl(D, 'BUTTON', 'Annuler', WS_TABSTOP, 276, 40, 92, 26, IDCANCEL);
  SetCD(D, 0, IDOK);
  SetCD(D, 4, Ed);
  If Not HostDlgBegin(D, Owner) Then Exit;
  Dummy := SendMsg(Ed, $401, 0, MkLong(0, $7FFF));
  Repeat
    Id := HostDlgWait(D);
  Until (Id = IDOK) Or (Id = IDCANCEL) Or (Id < 0);
  If Id = IDOK Then
  Begin
    S := WText(Ed);
    HostInput := True;
  End;
  HostDlgEnd(D);
End;

{ boite Ouvrir / Enregistrer sous de COMMDLG pour l'hote ; Filter :
  'Description|*.EXT|...' }
Function HostFileName(Owner : LongInt; Save : Boolean; Title, Filter : String; Var Name : String) : Boolean;
Var M, Ofn, L, F, Fl, Buf, I, K : LongInt;
Begin
  HostFileName := False;
  M := XMark;
  Ofn := XAlloc(80);
  L := Lin(Ofn);
  F := XAlloc(Length(Filter) + 2);
  Fl := Lin(F);
  K := 0;
  For I := 1 To Length(Filter) Do
  Begin
    If Filter[I] = '|' Then WrB(Fl + K, 0) Else WrB(Fl + K, Ord(Filter[I]));
    Inc(K);
  End;
  WrB(Fl + K, 0); WrB(Fl + K + 1, 0);
  Buf := XAlloc(260);
  PutZ(Lin(Buf), Name, 260);
  WrL(L, 76);
  WrW(L + 4, HW(Owner));
  WrL(L + 8, F);
  WrL(L + 20, 1);
  WrL(L + 24, Buf);
  WrL(L + 28, 260);
  WrL(L + 44, XStr(Title));
  If Save Then WrL(L + 48, 2) Else WrL(L + 48, $1000);
  If FileDlg(L, Save) <> 0 Then
  Begin
    Name := GetZ(Lin(Buf));
    HostFileName := True;
  End;
  XRelease(M);
End;

{ ---- groupes et elements ---- }

Function AddGroup(N : String) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To GrpN - 1 Do
    If UpStr(GrpName[I]) = UpStr(N) Then
    Begin
      AddGroup := I;
      Exit;
    End;
  AddGroup := -1;
  If GrpN >= MaxGrp Then Exit;
  GrpName[GrpN] := N;
  GrpWin[GrpN] := 0;
  GrpSel[GrpN] := -1;
  AddGroup := GrpN;
  Inc(GrpN);
End;

Function AddItem(G : LongInt; Title, Cmd : String; Icon : LongInt; User : Boolean) : LongInt;
Begin
  AddItem := -1;
  If (ItN >= MaxItem) Or (G < 0) Then Exit;
  ItGrp[ItN] := G; ItTitle[ItN] := Title; ItCmd[ItN] := Cmd; ItIcon[ItN] := Icon; ItUser[ItN] := User;
  AddItem := ItN;
  Inc(ItN);
End;

Procedure DelItem(K : LongInt);
Var I : LongInt;
Begin
  If (K < 0) Or (K >= ItN) Then Exit;
  For I := K To ItN - 2 Do
  Begin
    ItGrp[I] := ItGrp[I + 1]; ItTitle[I] := ItTitle[I + 1]; ItCmd[I] := ItCmd[I + 1];
    ItIcon[I] := ItIcon[I + 1]; ItUser[I] := ItUser[I + 1];
  End;
  Dec(ItN);
End;

{ K-ieme element du groupe G (indice global, -1 si absent) }
Function GrpItem(G, K : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  GrpItem := -1;
  N := 0;
  For I := 0 To ItN - 1 Do
    If ItGrp[I] = G Then
    Begin
      If N = K Then
      Begin
        GrpItem := I;
        Exit;
      End;
      Inc(N);
    End;
End;

Function GrpCount(G : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To ItN - 1 Do
    If ItGrp[I] = G Then Inc(N);
  GrpCount := N;
End;

{ programme Windows (NE, systeme cible Windows) ? }
Function IsWinExe(Path : String) : Boolean;
Var H, Act, Got, NewP : Array[0..3] Of LongInt; B : Array[0..63] Of Byte; Rc, Ofs : LongInt;
Begin
  IsWinExe := False;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0);
  If Rc <> 0 Then Exit;
  Got[0] := 0;
  If (DosRead(H[0], LongInt(@B), 64, LongInt(@Got)) = 0) And (Got[0] = 64) And (B[0] = $4D) And (B[1] = $5A) And
     (B[$18] >= $40) Then
  Begin
    Ofs := B[$3C] + B[$3D] * 256 + B[$3E] * 65536;
    If DosSetFilePtr(H[0], Ofs, 0, LongInt(@NewP)) = 0 Then
      If (DosRead(H[0], LongInt(@B), 64, LongInt(@Got)) = 0) And (Got[0] >= $38) And (B[0] = $4E) And (B[1] = $45) Then
        IsWinExe := (B[$36] = 2) Or (B[$36] = 0) And ((B[$0C] And $8000) = 0);
  End;
  Dummy := DosClose(H[0]);
End;

{ programmes Windows d'un repertoire -> groupe G }
Procedure ScanWinApps(Dir : String; G : LongInt);
Var H, N, Rc, I : LongInt; Buf : Array[0..299] Of Byte; Nm, P : String;
Begin
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Dir + '\*.EXE'), LongInt(@H), 1 Or 2 Or 4 Or $20, LongInt(@Buf), 300, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) And (ItN < MaxItem - 4) Do
  Begin
    Nm := '';
    For I := 0 To Buf[28] - 1 Do Nm := Nm + Chr(Buf[29 + I]);
    Nm := UpStr(Nm);
    P := Dir + '\' + Nm;
    If (Nm <> 'WINOS2.EXE') And IsWinExe(P) Then
    Begin
      Nm := NoExt(Nm);
      For I := 2 To Length(Nm) Do
        If (Nm[I] >= 'A') And (Nm[I] <= 'Z') Then Nm[I] := Chr(Ord(Nm[I]) + 32);
      Dummy := AddItem(G, Nm, P, SysIcon(0), False);
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Buf), 300, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
End;

{ PROGMAN.INI : elements ajoutes par l'utilisateur (Groupe|Titre|Commande) }
Procedure PmLoadIni;
Var P, Size, I, K, G : LongInt; L, S, Gn, Tt : String;
Begin
  P := ReadFileAll(PmIniName, Size);
  If P = 0 Then Exit;
  L := '';
  For I := 0 To Size Do
  Begin
    If (I = Size) Or (RdB(P + I) = 10) Or (RdB(P + I) = 13) Then
    Begin
      L := Trim(L);
      If UpStr(L) = 'REDUIRE=1' Then PmMinOnRun := True;
      K := Pos('|', L);
      If (K > 1) And (L[1] <> ';') Then
      Begin
        Gn := Copy(L, 1, K - 1);
        S := Copy(L, K + 1, 255);
        K := Pos('|', S);
        If K > 1 Then
        Begin
          Tt := Copy(S, 1, K - 1);
          S := Copy(S, K + 1, 255);
          G := AddGroup(Gn);
          If (G >= 0) And (Trim(S) <> '') Then Dummy := AddItem(G, Tt, Trim(S), SysIcon(0), True);
        End;
      End;
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(RdB(P + I));
  End;
  FreeMem(Pointer(P), Size + 16);
End;

Procedure PmSaveIni;
Var B : Array[0..8191] Of Byte; N, I : LongInt; S : String;

  Procedure Put(S : String);
  Var K : LongInt;
  Begin
    For K := 1 To Length(S) Do
      If N < 8190 Then
      Begin
        B[N] := Ord(S[K]);
        Inc(N);
      End;
  End;

Begin
  N := 0;
  Put('; Gestionnaire de programmes de WIN-OS/2 (OS2-Zero)' + #13#10);
  Put('; Groupe|Titre|Ligne de commande' + #13#10);
  If PmMinOnRun Then Put('Reduire=1' + #13#10) Else Put('Reduire=0' + #13#10);
  For I := 0 To ItN - 1 Do
    If ItUser[I] Then
    Begin
      S := GrpName[ItGrp[I]] + '|' + ItTitle[I] + '|' + ItCmd[I] + #13#10;
      Put(S);
    End;
  Dummy := Ord(WriteFileAll(PmIniName, LongInt(@B), N));
End;

{ ---- disposition des icones d'un groupe ---- }

Function GrpCols(W : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := (WCX2[W] - WCX1[W]) Div 88;
  If C < 1 Then C := 1;
  GrpCols := C;
End;

Procedure GrpCell(W, K : LongInt; Var X, Y : LongInt);
Var C : LongInt;
Begin
  C := GrpCols(W);
  X := WCX1[W] + 4 + (K Mod C) * 88;
  Y := WCY1[W] + 4 + (K Div C) * 68;
End;

Function GrpOf(W : LongInt) : LongInt;
Begin
  GrpOf := CD(W, 0) - 1;
End;

Function GrpHit(W, X, Y : LongInt) : LongInt;
Var G, K, N, Cx, Cy : LongInt;
Begin
  GrpHit := -1;
  G := GrpOf(W);
  If G < 0 Then Exit;
  N := GrpCount(G);
  For K := 0 To N - 1 Do
  Begin
    GrpCell(W, K, Cx, Cy);
    If (X >= Cx + 8) And (X < Cx + 80) And (Y >= Cy) And (Y < Cy + 66) Then
    Begin
      GrpHit := K;
      Exit;
    End;
  End;
End;

Procedure GrpPaint(W : LongInt);
Var G, K, N, X, Y, I, J, Tw, Fg, Bg : LongInt; T, L1, L2 : String;
Begin
  G := GrpOf(W);
  If (G < 0) Or Not WVisible(W) Then Exit;
  MapCheck;
  ClipSet(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W]);
  N := GrpCount(G);
  For K := 0 To N - 1 Do
  Begin
    I := GrpItem(G, K);
    GrpCell(W, K, X, Y);
    DrawIconAt(X + 28, Y + 2, ItIcon[I]);
    T := ItTitle[I];
    L2 := '';
    If Length(T) > 12 Then
    Begin
      { coupure au dernier espace des 12 premiers caracteres }
      J := 12;
      While (J > 0) And (T[J] <> ' ') Do Dec(J);
      If J = 0 Then
      Begin
        J := Pos(' ', T);
        If (J = 0) Or (J > 14) Then J := 12;
      End;
      L1 := Trim(Copy(T, 1, J));
      L2 := Trim(Copy(T, J + 1, 255));
      If Length(L2) > 12 Then L2 := Copy(L2, 1, 11) + '.';
    End
    Else L1 := T;
    If (K = GrpSel[G]) And (RdL(WCD[PmClient]) = W) Then
    Begin
      Fg := SysC(COLOR_HIGHLIGHTTEXT); Bg := SysC(COLOR_HIGHLIGHT);
    End
    Else
    Begin
      Fg := SysC(COLOR_WINDOWTEXT); Bg := -1;
    End;
    Tw := TextW(L1, False);
    Dummy := CText(X + 44 - Tw Div 2, Y + 36, L1, Fg, Bg, False);
    If L2 <> '' Then
    Begin
      Tw := TextW(L2, False);
      Dummy := CText(X + 44 - Tw Div 2, Y + 52, L2, Fg, Bg, False);
    End;
  End;
End;

Procedure RunItem(I : LongInt);
Begin
  If (I < 0) Or (I >= ItN) Then Exit;
  If PmMinOnRun And (PmWin > 0) And WUsed[PmWin] And (Copy(ItCmd[I], 1, 1) <> '*') Then ShowWin(PmWin, 6);
  RunCmd(ItCmd[I]);
End;

Function GroupProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var G, K, N, C : LongInt;
Begin
  GroupProc := 0;
  G := GrpOf(W);
  Case Msg Of
    WM_PAINT :
      Begin
        GroupProc := DefWnd(W, Msg, Wp, Lp);
        GrpPaint(W);
      End;
    WM_MOUSEACTIVATE :
      Begin
        If IsChild_(W) Then MdiActivate(WParent[W], W);
        GroupProc := 1;
      End;
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK :
      If G >= 0 Then
      Begin
        K := GrpHit(W, WCX1[W] + S16(Lp), WCY1[W] + S16(Lp Shr 16));
        If K <> GrpSel[G] Then
        Begin
          GrpSel[G] := K;
          InvalClient(W);
        End;
        If (Msg = WM_LBUTTONDBLCLK) And (K >= 0) Then RunItem(GrpItem(G, K));
      End;
    WM_KEYDOWN :
      If G >= 0 Then
      Begin
        N := GrpCount(G);
        C := GrpCols(W);
        K := GrpSel[G];
        Case Wp Of
          VK_LEFT : K := K - 1;
          VK_RIGHT : K := K + 1;
          VK_UP : K := K - C;
          VK_DOWN : K := K + C;
          VK_HOME : K := 0;
          VK_END : K := N - 1;
          VK_RETURN : If K >= 0 Then RunItem(GrpItem(G, K));
          VK_DELETE : Dummy := Ord(PostMsg(PmWin, WM_COMMAND, cPmDelete, 0));
        End;
        If K < 0 Then K := 0;
        If K >= N Then K := N - 1;
        If K <> GrpSel[G] Then
        Begin
          GrpSel[G] := K;
          InvalClient(W);
        End;
      End;
    WM_SETFOCUS, WM_KILLFOCUS : InvalClient(W);
    WM_CLOSE : ShowWin(W, 6);
    WM_SYSCOMMAND :
      If (Wp And $FFF0) = SC_CLOSE Then ShowWin(W, 6)
      Else
      Begin
        GroupProc := DefWnd(W, Msg, Wp, Lp);
        If WUsed[W] And IsChild_(W) And ((WStyle[W] And WS_MINIMIZE) = 0) Then MdiActivate(WParent[W], W);
      End;
  Else
    GroupProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

{ fenetre de groupe (enfant MDI) }
Function NewGroupWin(G, X, Y, Cx, Cy : LongInt; Iconic : Boolean) : LongInt;
Var M, A, L, R, W : LongInt;
Begin
  M := XMark;
  A := XAlloc(28);
  L := Lin(A);
  WrL(L, XStr('PMGROUP'));
  WrL(L + 4, XStr(GrpName[G]));
  WrW(L + 8, 0);
  WrW(L + 10, X); WrW(L + 12, Y); WrW(L + 14, Cx); WrW(L + 16, Cy);
  WrL(L + 18, 0);
  WrL(L + 22, 0);
  R := SendMsg(PmClient, WM_MDICREATE, 0, A);
  XRelease(M);
  W := WOf(R);
  NewGroupWin := W;
  If W <= 0 Then Exit;
  SetCD(W, 0, G + 1);
  GrpWin[G] := W;
  If Iconic Then ShowWin(W, 7);
End;

Procedure ArrangeIcons(P : LongInt);
Var C, N, Per, X, Y : LongInt;
Begin
  If (P <= 0) Or Not WUsed[P] Then Exit;
  Per := (WCX2[P] - WCX1[P] - 16) Div 76;
  If Per < 1 Then Per := 1;
  N := 0;
  C := WChild[P];
  While C <> 0 Do
  Begin
    If ((WStyle[C] And WS_MINIMIZE) <> 0) And ((WStyle[C] And WS_VISIBLE) <> 0) Then
    Begin
      X := WCX1[P] + 8 + (N Mod Per) * 76 + 22;
      Y := WCY2[P] - 56 - (N Div Per) * 64;
      MoveWin(C, X, Y, X + 32, Y + 32, True);
      Inc(N);
    End;
    C := WNext[C];
  End;
  If P = 1 Then Expose(0, 0, ScrW, ScrH) Else InvalClient(P);
End;

{ groupe et element selectionnes (indice global, -1) }
Function SelItem : LongInt;
Var C, G : LongInt;
Begin
  SelItem := -1;
  If (PmClient <= 0) Or Not WUsed[PmClient] Then Exit;
  C := RdL(WCD[PmClient]);
  If (C <= 0) Or Not WUsed[C] Or ((WStyle[C] And WS_MINIMIZE) <> 0) Then Exit;
  G := GrpOf(C);
  If (G < 0) Or (GrpSel[G] < 0) Then Exit;
  SelItem := GrpItem(G, GrpSel[G]);
End;

Function ActiveGroup : LongInt;
Var C : LongInt;
Begin
  ActiveGroup := -1;
  If (PmClient <= 0) Or Not WUsed[PmClient] Then Exit;
  C := RdL(WCD[PmClient]);
  If (C > 0) And WUsed[C] Then ActiveGroup := GrpOf(C);
End;

{ Nouvel element / Proprietes : Description, Ligne de commande, Groupe }
Function ItemDialog(Title : String; Var T, Cmd : String; Var G : LongInt) : Boolean;
Var D, Et, Ec, Cb, Id, I : LongInt; S : String;
Begin
  ItemDialog := False;
  D := HostDlgNew(PmWin, Title, 440, 150);
  If D = 0 Then Exit;
  Dummy := HostCtl(D, 'STATIC', '&Description :', 0, 12, 14, 150, 16, $FFFF);
  Et := HostCtl(D, 'EDIT', T, WS_BORDER Or WS_TABSTOP Or ES_AUTOHSCROLL, 172, 10, 150, 22, 100);
  Dummy := HostCtl(D, 'STATIC', '&Ligne de commande :', 0, 12, 46, 158, 16, $FFFF);
  Ec := HostCtl(D, 'EDIT', Cmd, WS_BORDER Or WS_TABSTOP Or ES_AUTOHSCROLL, 172, 42, 150, 22, 101);
  Dummy := HostCtl(D, 'STATIC', '&Groupe :', 0, 12, 78, 150, 16, $FFFF);
  Cb := HostCtl(D, 'COMBOBOX', '', WS_TABSTOP Or WS_VSCROLL Or CBS_DROPDOWNLIST, 172, 74, 150, 120, 102);
  For I := 0 To GrpN - 1 Do CbAdd(Cb, GrpName[I]);
  If G < 0 Then G := 0;
  Dummy := SendMsg(Cb, $40E, G, 0);
  Dummy := HostCtl(D, 'BUTTON', 'OK', WS_TABSTOP Or WS_GROUP Or 1, 336, 8, 92, 26, IDOK);
  Dummy := HostCtl(D, 'BUTTON', 'Annuler', WS_TABSTOP, 336, 40, 92, 26, IDCANCEL);
  Dummy := HostCtl(D, 'BUTTON', '&Parcourir...', WS_TABSTOP, 336, 72, 92, 26, 103);
  SetCD(D, 0, IDOK);
  SetCD(D, 4, Et);
  If Not HostDlgBegin(D, PmWin) Then Exit;
  Repeat
    Id := HostDlgWait(D);
    If Id = 103 Then
    Begin
      S := '';
      If HostFileName(D, False, 'Parcourir', 'Programmes (*.EXE)|*.EXE|Tous les fichiers (*.*)|*.*|', S) Then
      Begin
        CtlText(Ec, S);
        If Trim(WText(Et)) = '' Then CtlText(Et, NoExt(BaseName(S)));
      End;
    End;
    If (Id = IDOK) And (Trim(WText(Ec)) = '') Then
    Begin
      Dummy := MsgBox(HW(D), 'Indiquez la ligne de commande du programme.', Title, $30);
      Id := 0;
    End;
  Until (Id = IDOK) Or (Id = IDCANCEL) Or (Id < 0);
  If Id = IDOK Then
  Begin
    Cmd := Trim(WText(Ec));
    T := Trim(WText(Et));
    If T = '' Then T := NoExt(BaseName(Cmd));
    G := SendMsg(Cb, $407, 0, 0);
    If (G < 0) Or (G >= GrpN) Then G := 0;
    ItemDialog := True;
  End;
  HostDlgEnd(D);
End;

Procedure RefreshGroup(G : LongInt);
Begin
  If (G >= 0) And (G < GrpN) And (GrpWin[G] > 0) And WUsed[GrpWin[G]] Then InvalClient(GrpWin[G]);
End;

Procedure PmNewItem;
Var T, C : String; G, K : LongInt;
Begin
  T := ''; C := '';
  G := ActiveGroup;
  If Not ItemDialog('Nouvel '#130'l'#130'ment de programme', T, C, G) Then Exit;
  K := AddItem(G, T, C, SysIcon(0), True);
  If K < 0 Then
  Begin
    Dummy := MsgBox(HW(PmWin), 'Le nombre maximal d'''#130'l'#130'ments est atteint.', 'Gestionnaire de programmes', $30);
    Exit;
  End;
  PmSaveIni;
  RefreshGroup(G);
End;

Procedure PmProps;
Var I, G, Og : LongInt; T, C : String;
Begin
  I := SelItem;
  If I < 0 Then
  Begin
    Dummy := MsgBox(HW(PmWin), 'S'#130'lectionnez d''abord un '#130'l'#130'ment de programme.', 'Propri'#130't'#130's', $40);
    Exit;
  End;
  If Not ItUser[I] Then
  Begin
    Dummy := MsgBox(HW(PmWin), ItTitle[I] + #13 + 'Ligne de commande : ' + ItCmd[I] + #13#13 +
      'Cet '#130'l'#130'ment est fourni par WIN-OS/2 et ne peut pas '#136'tre modifi'#130'.', 'Propri'#130't'#130's', $40);
    Exit;
  End;
  T := ItTitle[I]; C := ItCmd[I]; G := ItGrp[I]; Og := G;
  If Not ItemDialog('Propri'#130't'#130's de l'''#130'l'#130'ment', T, C, G) Then Exit;
  ItTitle[I] := T; ItCmd[I] := C; ItGrp[I] := G;
  If G <> Og Then GrpSel[Og] := -1;
  PmSaveIni;
  RefreshGroup(Og);
  RefreshGroup(G);
End;

Procedure PmDelete;
Var I, G : LongInt;
Begin
  I := SelItem;
  If I < 0 Then Exit;
  If Not ItUser[I] Then
  Begin
    Dummy := MsgBox(HW(PmWin), 'L'''#130'l'#130'ment ' + ItTitle[I] + ' est fourni par WIN-OS/2 et ne peut pas '#136'tre supprim'#130'.',
      'Supprimer', $40);
    Exit;
  End;
  If MsgBox(HW(PmWin), 'Voulez-vous vraiment supprimer l'''#130'l'#130'ment ' + ItTitle[I] + ' ?', 'Supprimer', $24) <> IDYES Then Exit;
  G := ItGrp[I];
  DelItem(I);
  GrpSel[G] := -1;
  PmSaveIni;
  RefreshGroup(G);
End;

Procedure PmAbout;
Var Free : LongInt;
Begin
  Free := (ArenaSize - ArenaUsed) Div 1024;
  Dummy := MsgBox(HW(PmWin), 'Gestionnaire de programmes' + #13 + 'WIN-OS/2 d''OS2-Zero, compatible Windows 3.1' + #13#13 +
    'Mode 386 '#130'tendu (session isol'#130'e)' + #13 + 'M'#130'moire libre : ' + IStr(Free) + ' Ko' + #13 +
    'Programmes Windows en cours : ' + IStr(TaskCount), 'A propos du Gestionnaire de programmes', $40);
End;

Procedure PmHelp;
Begin
  Dummy := MsgBox(HW(PmWin), 'Double-cliquez sur une ic'#147'ne pour lancer le programme.' + #13 +
    'Fichier > Ex'#130'cuter lance un programme Windows par sa ligne de commande.' + #13 +
    'Fichier > Nouveau ajoute un programme '#133' un groupe (enregistr'#130' dans PROGMAN.INI).' + #13 +
    'Un double-clic sur le fond du bureau ouvre la Liste des t'#131'ches.' + #13 +
    'Fichier > Quitter Windows ferme la session WIN-OS/2.', 'Aide du Gestionnaire de programmes', $40);
End;

Procedure PmExitWindows;
Var S : String;
Begin
  S := 'Cette op'#130'ration met fin '#133' votre session WIN-OS/2.';
  If TaskCount > 0 Then S := S + #13 + IStr(TaskCount) + ' programme(s) Windows sont ouverts : leurs donn'#130'es non enregistr'#130'es seront perdues.';
  If MsgBox(HW(PmWin), S, 'Quitter Windows', $31) <> IDOK Then Exit;
  SessionEnd := True;
End;

Procedure PmLayout(W : LongInt);
Begin
  If (PmClient > 0) And WUsed[PmClient] And ((WStyle[W] And WS_MINIMIZE) = 0) Then
    MoveWin(PmClient, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
End;

Function ProgmanProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var G, C : LongInt;
Begin
  ProgmanProc := 0;
  Case Msg Of
    WM_SIZE : PmLayout(W);
    WM_COMMAND :
      Case Wp Of
        cPmNew : PmNewItem;
        cPmOpen : RunItem(SelItem);
        cPmDelete : PmDelete;
        cPmProps : PmProps;
        cPmRun : RunDialog;
        cPmExit : PmExitWindows;
        cPmMinRun : Begin
                     PmMinOnRun := Not PmMinOnRun;
                     MCheck(PmMenuH, cPmMinRun, PmMinOnRun);
                     PmSaveIni;
                   End;
        cPmCascade : Dummy := SendMsg(PmClient, WM_MDICASCADE, 0, 0);
        cPmTile : Dummy := SendMsg(PmClient, WM_MDITILE, 0, 0);
        cPmArrange : ArrangeIcons(PmClient);
        cPmHelp : PmHelp;
        cPmAbout : PmAbout;
      Else
        If (Wp >= cPmGroup0) And (Wp < cPmGroup0 + MaxGrp) Then
        Begin
          G := Wp - cPmGroup0;
          C := GrpWin[G];
          If (G < GrpN) And (C > 0) And WUsed[C] Then
          Begin
            If (WStyle[C] And WS_MINIMIZE) <> 0 Then ShowWin(C, 9);
            MdiActivate(PmClient, C);
          End;
        End;
      End;
    WM_CLOSE : PmExitWindows;
    WM_NCACTIVATE :
      Begin
        ProgmanProc := DefWnd(W, Msg, Wp, Lp);
        { titre du groupe actif : meme etat que la fenetre principale }
        C := 0;
        If (PmClient > 0) And WUsed[PmClient] Then C := RdL(WCD[PmClient]);
        If (C > 0) And WUsed[C] Then DrawNC(C);
      End;
    WM_ACTIVATE :
      Begin
        ProgmanProc := DefWnd(W, Msg, Wp, Lp);
        C := 0;
        If (PmClient > 0) And WUsed[PmClient] Then C := RdL(WCD[PmClient]);
        If (C > 0) And WUsed[C] Then DrawNC(C);
      End;
    WM_SETFOCUS : Begin
                    C := 0;
                    If (PmClient > 0) And WUsed[PmClient] Then C := RdL(WCD[PmClient]);
                    If (C > 0) And WUsed[C] Then SetFocusW(C);
                  End;
    WM_DESTROY : Begin PmWin := 0; PmClient := 0; End;
  Else
    ProgmanProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure ProgmanCreate(Iconic : Boolean);
Var M, Mf, Mo, Mw, Ma, A, L, Mk, G, Cx, Cy, I : LongInt;
Begin
  M := NewMenu;
  Mf := NewMenu;
  MAdd(Mf, cPmNew, '&Nouveau...');
  MAdd(Mf, cPmOpen, '&Ouvrir'#9'Entr'#130'e');
  MAdd(Mf, cPmDelete, '&Supprimer'#9'Suppr');
  MAdd(Mf, cPmProps, '&Propri'#130't'#130's...');
  MSep(Mf);
  MAdd(Mf, cPmRun, '&Ex'#130'cuter...');
  MSep(Mf);
  MAdd(Mf, cPmExit, '&Quitter Windows...');
  MPop(M, Mf, '&Fichier');
  Mo := NewMenu;
  MAdd(Mo, cPmMinRun, '&R'#130'duire '#133' l''utilisation');
  MPop(M, Mo, '&Options');
  Mw := NewMenu;
  MAdd(Mw, cPmCascade, '&Cascade');
  MAdd(Mw, cPmTile, '&Mosa'#139'que');
  MAdd(Mw, cPmArrange, '&R'#130'organiser les ic'#147'nes');
  MSep(Mw);
  For I := 0 To GrpN - 1 Do MAdd(Mw, cPmGroup0 + I, '&' + IStr(I + 1) + ' ' + GrpName[I]);
  MPop(M, Mw, 'Fe&n'#136'tre');
  Ma := NewMenu;
  MAdd(Ma, cPmHelp, '&Sommaire');
  MSep(Ma);
  MAdd(Ma, cPmAbout, '&A propos du Gestionnaire de programmes...');
  MPop(M, Ma, '&Aide');
  PmMenuH := M;
  PmWinMenu := Mw;
  MCheck(M, cPmMinRun, PmMinOnRun);
  PmWin := NatWin('PROGMAN', 'Gestionnaire de programmes', WS_CAPTION Or WS_SYSMENU Or WS_THICKFRAME Or WS_MINIMIZEBOX Or
                  WS_MAXIMIZEBOX Or WS_CLIPCHILDREN, 8, 6, ScrW - 16, ScrH - 84, M);
  If PmWin <= 0 Then Exit;
  { zone MDI }
  Mk := XMark;
  A := XAlloc(4);
  L := Lin(A);
  WrW(L, 0); WrW(L + 2, 500);
  PmClient := CreateWin(0, XStr('MDICLIENT'), 0, WS_CHILD Or WS_CLIPCHILDREN Or WS_VISIBLE, 0, 0,
                        WCX2[PmWin] - WCX1[PmWin], WCY2[PmWin] - WCY1[PmWin], HW(PmWin), 1, 0, A);
  XRelease(Mk);
  Cx := WCX2[PmWin] - WCX1[PmWin]; Cy := WCY2[PmWin] - WCY1[PmWin];
  For G := GrpN - 1 Downto 0 Do
  Begin
    If G = 0 Then Dummy := NewGroupWin(G, 8, 8, Min(Cx - 24, 440), Min(Cy - 90, 160), False)
    Else Dummy := NewGroupWin(G, 30 + G * 20, 30 + G * 16, Min(Cx - 60, 400), Min(Cy - 100, 150), True);
  End;
  ArrangeIcons(PmClient);
  If (GrpWin[0] > 0) And WUsed[GrpWin[0]] Then MdiActivate(PmClient, GrpWin[0]);
  ShowWin(PmWin, 1);
  If Iconic Then ShowWin(PmWin, 6);
End;

Procedure ProgmanShow;
Begin
  If (PmWin > 0) And WUsed[PmWin] Then
  Begin
    If (WStyle[PmWin] And WS_MINIMIZE) <> 0 Then ShowWin(PmWin, 9) Else ShowWin(PmWin, 5);
    SetActive(PmWin, False);
  End
  Else ProgmanCreate(False);
End;

{ ---- Executer ---- }

Procedure RunDialog;
Var D, Ed, Ck, Id, Ow : LongInt; S : String;
Begin
  Ow := 0;
  If (PmWin > 0) And WUsed[PmWin] And ((WStyle[PmWin] And WS_MINIMIZE) = 0) Then Ow := PmWin;
  D := HostDlgNew(Ow, 'Ex'#130'cuter', 384, 104);
  If D = 0 Then Exit;
  Dummy := HostCtl(D, 'STATIC', '&Ligne de commande :', 0, 12, 10, 240, 16, $FFFF);
  Ed := HostCtl(D, 'EDIT', LastRun, WS_BORDER Or WS_TABSTOP Or ES_AUTOHSCROLL, 12, 30, 248, 22, 100);
  Ck := HostCtl(D, 'BUTTON', 'Ex'#130'cuter en &r'#130'duit', WS_TABSTOP Or 3, 12, 66, 220, 18, 101);
  Dummy := HostCtl(D, 'BUTTON', 'OK', WS_TABSTOP Or WS_GROUP Or 1, 276, 8, 100, 26, IDOK);
  Dummy := HostCtl(D, 'BUTTON', 'Annuler', WS_TABSTOP, 276, 40, 100, 26, IDCANCEL);
  Dummy := HostCtl(D, 'BUTTON', '&Parcourir...', WS_TABSTOP, 276, 72, 100, 26, 102);
  SetCD(D, 0, IDOK);
  SetCD(D, 4, Ed);
  If Not HostDlgBegin(D, Ow) Then Exit;
  Dummy := SendMsg(Ed, $401, 0, MkLong(0, $7FFF));
  Repeat
    Id := HostDlgWait(D);
    If Id = 102 Then
    Begin
      S := '';
      If HostFileName(D, False, 'Parcourir', 'Programmes (*.EXE)|*.EXE|Tous les fichiers (*.*)|*.*|', S) Then CtlText(Ed, S);
    End;
  Until (Id = IDOK) Or (Id = IDCANCEL) Or (Id < 0);
  S := '';
  If Id = IDOK Then S := Trim(WText(Ed));
  If (Id = IDOK) And (SendMsg(Ck, $400, 0, 0) <> 0) Then Id := -2;
  HostDlgEnd(D);
  If S = '' Then Exit;
  LastRun := S;
  RunCmd(S);
  If Id = -2 Then
  Begin
    { executer en reduit : la nouvelle fenetre active est reduite }
    If (ActiveW > 1) And WUsed[ActiveW] And (ActiveW <> PmWin) Then ShowWin(ActiveW, 7);
  End;
End;

{ ---- liste des taches ---- }

Procedure TileDesk(Cascade : Boolean);
Var C, N, K, Cx, Cy, Cols, Rows : LongInt; L : Array[0..63] Of LongInt;
Begin
  N := 0;
  C := WChild[1];
  While (C <> 0) And (N < 64) Do
  Begin
    If ((WStyle[C] And WS_VISIBLE) <> 0) And ((WStyle[C] And WS_MINIMIZE) = 0) And (WCtl[C] <> NP_MENU) And
       ((WStyle[C] And WS_CAPTION) = WS_CAPTION) And ((WStyle[C] And WS_THICKFRAME) <> 0) Then
    Begin
      L[N] := C;
      Inc(N);
    End;
    C := WNext[C];
  End;
  If N = 0 Then Exit;
  If Cascade Then
  Begin
    Cx := ScrW * 3 Div 4; Cy := (ScrH - 64) * 3 Div 4;
    For K := 0 To N - 1 Do
    Begin
      C := L[N - 1 - K];
      If (WStyle[C] And WS_MAXIMIZE) <> 0 Then ShowWin(C, 9);
      MoveWin(C, K * 22, K * 22, K * 22 + Cx, K * 22 + Cy, True);
    End;
  End
  Else
  Begin
    Cols := 1;
    While Cols * Cols < N Do Inc(Cols);
    Rows := (N + Cols - 1) Div Cols;
    Cx := ScrW Div Cols; Cy := (ScrH - 64) Div Rows;
    For K := 0 To N - 1 Do
    Begin
      C := L[K];
      If (WStyle[C] And WS_MAXIMIZE) <> 0 Then ShowWin(C, 9);
      MoveWin(C, (K Mod Cols) * Cx, (K Div Cols) * Cy, (K Mod Cols + 1) * Cx, (K Div Cols + 1) * Cy, True);
    End;
  End;
End;

Procedure TaskListDialog;
Var D, Lb, Id, K, N, C, T, Code : LongInt; L : Array[0..63] Of LongInt; S : String; Done : Boolean;

  Procedure Fill;
  Var C2 : LongInt; S2 : String;
  Begin
    LbClear(Lb);
    N := 0;
    C2 := WChild[1];
    While (C2 <> 0) And (N < 64) Do
    Begin
      If (C2 <> D) And ((WStyle[C2] And WS_VISIBLE) <> 0) And (WCtl[C2] <> NP_MENU) And
         ((WStyle[C2] And WS_CAPTION) = WS_CAPTION) Then
      Begin
        S2 := WText(C2);
        If S2 = '' Then S2 := '(sans titre)';
        If (WTask[C2] > 0) And (WTask[C2] < MaxTask) And (TkMod[WTask[C2]] >= 0) Then
          S2 := S2 + '  [' + ModName[TkMod[WTask[C2]]] + ']';
        L[N] := C2;
        Dummy := LbInsert(Lb, -1, S2, 0);
        Inc(N);
      End;
      C2 := WNext[C2];
    End;
    If N > 0 Then LbSetCur(Lb, 0, False);
    InvalClient(Lb);
  End;

Begin
  D := HostDlgNew(0, 'Liste des t'#131'ches', 392, 236);
  If D = 0 Then Exit;
  Lb := HostCtl(D, 'LISTBOX', '', WS_BORDER Or WS_VSCROLL Or WS_TABSTOP Or LBS_NOTIFY, 12, 10, 368, 130, 100);
  Dummy := HostCtl(D, 'BUTTON', '&Basculer vers', WS_TABSTOP Or WS_GROUP Or 1, 12, 152, 116, 26, 101);
  Dummy := HostCtl(D, 'BUTTON', '&Fin de t'#131'che', WS_TABSTOP, 138, 152, 116, 26, 102);
  Dummy := HostCtl(D, 'BUTTON', 'Annuler', WS_TABSTOP, 264, 152, 116, 26, IDCANCEL);
  Dummy := HostCtl(D, 'BUTTON', '&Cascade', WS_TABSTOP, 12, 196, 116, 26, 103);
  Dummy := HostCtl(D, 'BUTTON', '&Mosa'#139'que', WS_TABSTOP, 138, 196, 116, 26, 104);
  Dummy := HostCtl(D, 'BUTTON', '&R'#130'organiser', WS_TABSTOP, 264, 196, 116, 26, 105);
  Fill;
  SetCD(D, 0, 101);
  SetCD(D, 4, Lb);
  If Not HostDlgBegin(D, 0) Then Exit;
  Done := False;
  While Not Done Do
  Begin
    Id := HostDlgWait(D);
    Code := CD(D, 32);
    If Id < 0 Then Exit;
    K := CD(Lb, 16);
    C := 0;
    If (K >= 0) And (K < N) Then C := L[K];
    If (C > 0) And Not WUsed[C] Then C := 0;
    Case Id Of
      IDCANCEL : Done := True;
      IDOK, 101 : Begin
                    If C > 0 Then
                    Begin
                      HostDlgEnd(D);
                      If (WStyle[C] And WS_MINIMIZE) <> 0 Then ShowWin(C, 9);
                      SetActive(C, False);
                      Exit;
                    End;
                  End;
      100 : If (Code = LBN_DBLCLK) And (C > 0) Then
            Begin
              HostDlgEnd(D);
              If (WStyle[C] And WS_MINIMIZE) <> 0 Then ShowWin(C, 9);
              SetActive(C, False);
              Exit;
            End;
      102 : If C > 0 Then
            Begin
              T := WTask[C];
              HostDlgEnd(D);
              If (T > 0) And (T < MaxTask) And TkUsed[T] Then
              Begin
                { fin de la tache : elle s'arrete a son prochain appel ; ses
                  fenetres sont detruites, les autres taches continuent }
                TkKill[T] := True;
                Log('Fin de tache demandee : ' + IStr(T));
              End
              Else Dummy := SendMsg(C, WM_CLOSE, 0, 0);
              Exit;
            End;
      103, 104 : Begin
                   HostDlgEnd(D);
                   TileDesk(Id = 103);
                   Exit;
                 End;
      105 : Begin
              HostDlgEnd(D);
              ArrangeIcons(1);
              Exit;
            End;
    End;
  End;
  HostDlgEnd(D);
  S := '';
End;

{ ==================================================================== }
{ Bloc-notes                                                            }
{ ==================================================================== }

Function NpSlot(W : LongInt) : LongInt;
Begin
  NpSlot := CD(W, 0) - 1;
End;

Procedure NpTitle(W : LongInt);
Var K : LongInt; S : String;
Begin
  K := NpSlot(W);
  If K < 0 Then Exit;
  If NpFile[K] = '' Then S := '(Sans titre)' Else S := BaseName(NpFile[K]);
  SetWStr(W, 'Bloc-notes - ' + S);
  DrawNC(W);
End;

Function NpLoad(W : LongInt; F : String) : Boolean;
Var K, P, Size, I, Ed : LongInt;
Begin
  NpLoad := False;
  K := NpSlot(W);
  If K < 0 Then Exit;
  Ed := NpEd[K];
  P := ReadFileAll(F, Size);
  If (P = 0) And Not FileExistsZ(F) Then
  Begin
    Dummy := MsgBox(HW(W), 'Impossible de trouver le fichier ' + F + '.', 'Bloc-notes', $30);
    Exit;
  End;
  If Size > 32000 Then
  Begin
    Dummy := MsgBox(HW(W), 'Le fichier ' + BaseName(F) + ' est trop grand pour le Bloc-notes (32 000 caract'#138'res au plus).' + #13 +
      'Seul le d'#130'but est affich'#130'.', 'Bloc-notes', $30);
    Size := 32000;
  End;
  If P <> 0 Then
  Begin
    For I := 0 To Size - 1 Do WrB(P + I, OemToAnsiCh(RdB(P + I)));
    SetWText(Ed, P, Size);
    FreeMem(Pointer(P), Size + 16);
  End
  Else SetWText(Ed, 0, 0);
  WUser[Ed] := 0; WUser2[Ed] := 0; WUser3[Ed] := 0;
  SetCD(Ed, 0, 0);
  SetCD(Ed, 8, 0);
  EdRefresh(Ed);
  InvalClient(Ed);
  NpFile[K] := F;
  NpTitle(W);
  NpLoad := True;
End;

Function NpSave(W : LongInt; AskName : Boolean) : Boolean;
Var K, Ed, N, I : LongInt; P : Pointer; F : String;
Begin
  NpSave := False;
  K := NpSlot(W);
  If K < 0 Then Exit;
  Ed := NpEd[K];
  F := NpFile[K];
  If AskName Or (F = '') Then
  Begin
    If F = '' Then F := '*.TXT';
    If Not HostFileName(W, True, 'Enregistrer sous', 'Fichiers texte (*.TXT)|*.TXT|Tous les fichiers (*.*)|*.*|', F) Then Exit;
  End;
  N := WTxtLen[Ed];
  GetMem(P, N + 4);
  For I := 0 To N - 1 Do WrB(LongInt(P) + I, AnsiToOemCh(RdB(WTxt[Ed] + I)));
  If Not WriteFileAll(F, LongInt(P), N) Then
  Begin
    FreeMem(P, N + 4);
    Dummy := MsgBox(HW(W), 'Impossible d''enregistrer le fichier ' + F + '.', 'Bloc-notes', $10);
    Exit;
  End;
  FreeMem(P, N + 4);
  NpFile[K] := F;
  SetCD(Ed, 8, 0);
  NpTitle(W);
  NpSave := True;
End;

{ True si on peut continuer (enregistre ou abandonne) }
Function NpQuerySave(W : LongInt) : Boolean;
Var K, R : LongInt; S : String;
Begin
  NpQuerySave := True;
  K := NpSlot(W);
  If (K < 0) Or (CD(NpEd[K], 8) = 0) Then Exit;
  If NpFile[K] = '' Then S := '(Sans titre)' Else S := NpFile[K];
  R := MsgBox(HW(W), 'Le fichier ' + S + ' a '#130't'#130' modifi'#130'.' + #13#13 + 'Voulez-vous enregistrer les modifications ?',
              'Bloc-notes', $33);
  If R = IDCANCEL Then NpQuerySave := False
  Else If R = IDYES Then NpQuerySave := NpSave(W, False);
End;

Procedure NpFindNext(W : LongInt);
Var K, Ed, I, J, L, St : LongInt; Ok : Boolean;
Begin
  K := NpSlot(W);
  If (K < 0) Or (NpFind = '') Then Exit;
  Ed := NpEd[K];
  L := Length(NpFind);
  St := Max(WUser[Ed], WUser2[Ed]);
  For I := St To WTxtLen[Ed] - L Do
  Begin
    Ok := True;
    J := 1;
    While Ok And (J <= L) Do
    Begin
      If UpCh(RdB(WTxt[Ed] + I + J - 1)) <> UpCh(Ord(NpFind[J])) Then Ok := False;
      Inc(J);
    End;
    If Ok Then
    Begin
      Dummy := SendMsg(Ed, $401, 0, MkLong(I, I + L));
      EdRefresh(Ed);
      Exit;
    End;
  End;
  Dummy := MsgBox(HW(W), 'Impossible de trouver "' + NpFind + '".', 'Bloc-notes', $40);
End;

Function NotepadProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var K, Ed, H, Mi, S, D, Mo, Y, Wd : LongInt; F : String;
Begin
  NotepadProc := 0;
  K := NpSlot(W);
  If K >= 0 Then Ed := NpEd[K] Else Ed := 0;
  Case Msg Of
    WM_SIZE : If (Ed > 0) And WUsed[Ed] And ((WStyle[W] And WS_MINIMIZE) = 0) Then
                MoveWin(Ed, WCX1[W], WCY1[W], WCX2[W], WCY2[W], True);
    WM_SETFOCUS : If (Ed > 0) And WUsed[Ed] Then SetFocusW(Ed);
    WM_COMMAND :
      If Lp = 0 Then
      Case Wp Of
        cNpNew : If NpQuerySave(W) Then
                Begin
                  SetWText(Ed, 0, 0);
                  WUser[Ed] := 0; WUser2[Ed] := 0; WUser3[Ed] := 0;
                  SetCD(Ed, 0, 0); SetCD(Ed, 8, 0);
                  EdRefresh(Ed);
                  InvalClient(Ed);
                  NpFile[K] := '';
                  NpTitle(W);
                End;
        cNpOpen : If NpQuerySave(W) Then
                 Begin
                   F := '*.TXT';
                   If HostFileName(W, False, 'Ouvrir', 'Fichiers texte (*.TXT)|*.TXT|Tous les fichiers (*.*)|*.*|', F) Then
                     Dummy := Ord(NpLoad(W, F));
                 End;
        cNpSave : Dummy := Ord(NpSave(W, False));
        cNpSaveAs : Dummy := Ord(NpSave(W, True));
        cNpExit : Dummy := SendMsg(W, WM_CLOSE, 0, 0);
        cNpCut : Dummy := SendMsg(Ed, WM_CUT, 0, 0);
        cNpCopy : Dummy := SendMsg(Ed, WM_COPY, 0, 0);
        cNpPaste : Dummy := SendMsg(Ed, WM_PASTE, 0, 0);
        cNpDel : Dummy := SendMsg(Ed, WM_CLEAR, 0, 0);
        cNpAll : Begin
                  Dummy := SendMsg(Ed, $401, 0, MkLong(0, $7FFF));
                  EdRefresh(Ed);
                End;
        cNpTime : Begin
                   NowTime(H, Mi, S, D, Mo, Y, Wd);
                   EdInsertStr(Ed, Pad2(H) + ':' + Pad2(Mi) + ' ' + Pad2(D) + '/' + Pad2(Mo) + '/' + IStr(Y));
                 End;
        cNpFind : Begin
                   F := NpFind;
                   If HostInput(W, 'Rechercher', '&Rechercher :', F) And (F <> '') Then
                   Begin
                     NpFind := F;
                     NpFindNext(W);
                   End;
                 End;
        cNpFindNext : If NpFind = '' Then Dummy := SendMsg(W, WM_COMMAND, cNpFind, 0) Else NpFindNext(W);
        cNpAbout : Dummy := MsgBox(HW(W), 'Bloc-notes' + #13 + 'Accessoire de WIN-OS/2 d''OS2-Zero' + #13#13 +
                    'Fichiers texte jusqu'''#133' 32 000 caract'#138'res.', 'A propos du Bloc-notes', $40);
      End;
    WM_CLOSE : If NpQuerySave(W) Then DestroyWin(W);
    WM_DESTROY : If K >= 0 Then NpUsed[K] := False;
  Else
    NotepadProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure NotepadOpen(F : String);
Var K, W, M, Mf, Me, Ms, Ma, Ed, I : LongInt;
Begin
  K := -1;
  For I := MaxNp - 1 Downto 0 Do
    If Not NpUsed[I] Then K := I;
  If K < 0 Then
  Begin
    Dummy := MsgBox(0, 'Trop de fen'#136'tres du Bloc-notes sont ouvertes.', 'Bloc-notes', $30);
    Exit;
  End;
  M := NewMenu;
  Mf := NewMenu;
  MAdd(Mf, cNpNew, '&Nouveau');
  MAdd(Mf, cNpOpen, '&Ouvrir...');
  MAdd(Mf, cNpSave, '&Enregistrer');
  MAdd(Mf, cNpSaveAs, 'Enregistrer &sous...');
  MSep(Mf);
  MAdd(Mf, cNpExit, '&Quitter');
  MPop(M, Mf, '&Fichier');
  Me := NewMenu;
  MAdd(Me, cNpCut, 'Co&uper'#9'Ctrl+X');
  MAdd(Me, cNpCopy, '&Copier'#9'Ctrl+C');
  MAdd(Me, cNpPaste, 'C&oller'#9'Ctrl+V');
  MAdd(Me, cNpDel, '&Supprimer'#9'Suppr');
  MSep(Me);
  MAdd(Me, cNpAll, 'S'#130'lectionner &tout');
  MAdd(Me, cNpTime, '&Heure/Date');
  MPop(M, Me, '&Edition');
  Ms := NewMenu;
  MAdd(Ms, cNpFind, '&Rechercher...');
  MAdd(Ms, cNpFindNext, 'Rechercher le &suivant');
  MPop(M, Ms, '&Recherche');
  Ma := NewMenu;
  MAdd(Ma, cNpAbout, '&A propos du Bloc-notes...');
  MPop(M, Ma, '&Aide');
  W := NatWin('NOTEPAD', 'Bloc-notes', WS_CAPTION Or WS_SYSMENU Or WS_THICKFRAME Or WS_MINIMIZEBOX Or WS_MAXIMIZEBOX Or
              WS_CLIPCHILDREN, 30 + K * 20, 30 + K * 20, Min(ScrW - 60, 520), Min(ScrH - 100, 320), M);
  If W <= 0 Then Exit;
  NpUsed[K] := True;
  NpFile[K] := '';
  NpLastW := W;
  SetCD(W, 0, K + 1);
  Ed := NatChild(W, 'EDIT', '', ES_MULTILINE Or ES_AUTOVSCROLL Or ES_AUTOHSCROLL Or WS_VSCROLL Or WS_HSCROLL Or ES_WANTRETURN,
                 0, 0, WCX2[W] - WCX1[W], WCY2[W] - WCY1[W], 1000);
  NpEd[K] := Ed;
  If Ed > 0 Then SetCD(Ed, 4, 32000);
  ShowWin(W, 1);
  If F <> '' Then Dummy := Ord(NpLoad(W, F)) Else NpTitle(W);
  If Ed > 0 Then SetFocusW(Ed);
End;

{ ---- lisez-moi de WIN-OS/2 ---- }

Procedure ShowReadme;
Var B : Array[0..4095] Of Byte; N, Ed : LongInt;

  Procedure Put(S : String);
  Var K : LongInt;
  Begin
    For K := 1 To Length(S) Do
      If N < 4090 Then
      Begin
        B[N] := Ord(S[K]);
        Inc(N);
      End;
    B[N] := 13; B[N + 1] := 10;
    N := N + 2;
  End;

Begin
  N := 0;
  Put('WIN-OS/2 d''OS2-Zero');
  Put('===================');
  Put('');
  Put('WIN-OS/2 ex'#130'cute les programmes Windows 3.0 et 3.1 (16 bits, format NE)');
  Put('dans une session isol'#130'e : chaque session WIN-OS/2 est un processus');
  Put('d''OS2-Zero. Un programme Windows qui plante ne ferme que sa propre t'#131'che ;');
  Put('les autres programmes de la session continuent, et les autres sessions');
  Put('(Presentation Manager, DOS, autres WIN-OS/2) ne sont pas touch'#130'es.');
  Put('');
  Put('Lancement');
  Put('---------');
  Put('  WINOS2                  session en fen'#136'tre avec le Gestionnaire de programmes');
  Put('  WINOS2 /FS              session plein '#130'cran');
  Put('  WINOS2 PROG.EXE         lance PROG.EXE dans la session commune');
  Put('  WINOS2 /SEP PROG.EXE    lance PROG.EXE dans une session distincte');
  Put('');
  Put('Accessoires int'#130'gr'#130's : Bloc-notes, Horloge, Calculatrice, Gestionnaire');
  Put('de fichiers et le jeu du Taquin. Les programmes Windows trouv'#130's dans');
  Put(WinDir + ' et ' + 'C:\ sont ajout'#130's au groupe Applications.');
  Put('');
  Put('Fichiers : ' + WinDir + '\WIN.INI, SYSTEM.INI, PROGMAN.INI.');
  Put('Double-clic sur le fond du bureau : Liste des t'#131'ches.');
  { texte montre dans un Bloc-notes (sans fichier : le CD est en lecture seule) }
  NotepadOpen('');
  If (NpLastW <= 0) Or Not WUsed[NpLastW] Then Exit;
  Ed := NpEd[NpSlot(NpLastW)];
  For Ed := 0 To N - 1 Do B[Ed] := OemToAnsiCh(B[Ed]);
  Ed := NpEd[NpSlot(NpLastW)];
  SetWText(Ed, LongInt(@B), N);
  WUser[Ed] := 0; WUser2[Ed] := 0; WUser3[Ed] := 0;
  SetCD(Ed, 0, 0); SetCD(Ed, 8, 0);
  EdRefresh(Ed);
  InvalClient(Ed);
  SetWStr(NpLastW, 'Bloc-notes - Lisez-moi WIN-OS/2');
  DrawNC(NpLastW);
End;



{ ==================================================================== }
{ Horloge                                                               }
{ ==================================================================== }

Procedure Hand(Cx, Cy : LongInt; A : Real; Len, Thick, C : LongInt);
Var X, Y, K : LongInt;
Begin
  X := Cx + Round(Len * Sin(A));
  Y := Cy - Round(Len * Cos(A));
  For K := -Thick To Thick Do
  Begin
    CLine(Cx + K, Cy, X, Y, C);
    CLine(Cx, Cy + K, X, Y, C);
  End;
End;

Procedure ClockPaint(W : LongInt);
Var X1, Y1, X2, Y2, Cx, Cy, R, K, H, M, S, D, Mo, Y, Wd, Px, Py, Tw, N : LongInt; T : String; A : Real;
Begin
  If Not WVisible(W) Or ((WStyle[W] And WS_MINIMIZE) <> 0) Then Exit;
  MapCheck;
  X1 := WCX1[W]; Y1 := WCY1[W]; X2 := WCX2[W]; Y2 := WCY2[W];
  ClipSet(W, X1, Y1, X2, Y2);
  CFill(X1, Y1, X2, Y2, C_LTGRAY);
  NowTime(H, M, S, D, Mo, Y, Wd);
  If CkMode Then
  Begin
    { analogique }
    Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
    If CkDate Then Cy := Cy - 8;
    R := Min(X2 - X1, Y2 - Y1 - Ord(CkDate) * 16) Div 2 - 8;
    If R < 16 Then R := 16;
    For K := 0 To 59 Do
    Begin
      A := K * Pi / 30;
      Px := Cx + Round(R * Sin(A)); Py := Cy - Round(R * Cos(A));
      If (K Mod 5) = 0 Then
      Begin
        CFill(Px - 2, Py - 2, Px + 3, Py + 3, C_TEAL);
        CRect(Px - 2, Py - 2, Px + 3, Py + 3, C_BLACK);
      End
      Else CFill(Px, Py, Px + 2, Py + 2, C_NAVY);
    End;
    A := ((H Mod 12) + M / 60) * Pi / 6;
    Hand(Cx, Cy, A, R * 5 Div 10, 2, C_NAVY);
    A := (M + S / 60) * Pi / 30;
    Hand(Cx, Cy, A, R * 8 Div 10, 1, C_NAVY);
    If CkSec Then
    Begin
      A := S * Pi / 30;
      Hand(Cx, Cy, A, R * 9 Div 10, 0, C_RED);
    End;
    CFill(Cx - 2, Cy - 2, Cx + 3, Cy + 3, C_BLACK);
    If CkDate Then
    Begin
      T := Pad2(D) + '/' + Pad2(Mo) + '/' + IStr(Y);
      Tw := TextW(T, False);
      Dummy := CText((X1 + X2 - Tw) Div 2, Y2 - 20, T, C_BLACK, -1, False);
    End;
  End
  Else
  Begin
    { numerique : chiffres agrandis }
    T := Pad2(H) + ':' + Pad2(M);
    If CkSec Then T := T + ':' + Pad2(S);
    N := 3;
    While (N > 1) And (Length(T) * 8 * N > X2 - X1 - 8) Do Dec(N);
    Tw := Length(T) * 8 * N;
    Px := (X1 + X2 - Tw) Div 2;
    Py := (Y1 + Y2 - 16 * N) Div 2;
    If CkDate Then Py := Py - 12;
    For K := 1 To Length(T) Do BigChar(Px + (K - 1) * 8 * N, Py, Ord(T[K]), N, C_NAVY);
    If CkDate Then
    Begin
      T := DayName(Wd) + ' ' + IStr(D) + '/' + Pad2(Mo) + '/' + IStr(Y);
      Tw := TextW(T, False);
      Dummy := CText((X1 + X2 - Tw) Div 2, Py + 16 * N + 8, T, C_BLACK, -1, False);
    End;
  End;
  Dirty(X1, Y1, X2, Y2);
End;

Procedure ClockMenu(W : LongInt);
Begin
  MCheck(WMenu[W], cCkAnalog, CkMode);
  MCheck(WMenu[W], cCkDigital, Not CkMode);
  MCheck(WMenu[W], cCkSeconds, CkSec);
  MCheck(WMenu[W], cCkDate, CkDate);
End;

Function ClockProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var H, M, S, D, Mo, Y, Wd : LongInt;
Begin
  ClockProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        ClockProc := DefWnd(W, Msg, Wp, Lp);
        ClockPaint(W);
      End;
    WM_ERASEBKGND : ClockProc := 1;
    WM_TIMER :
      Begin
        If (WStyle[W] And WS_MINIMIZE) <> 0 Then
        Begin
          NowTime(H, M, S, D, Mo, Y, Wd);
          SetWStr(W, Pad2(H) + ':' + Pad2(M));
          DrawNC(W);
          DeskPaint(WX1[W] - 40, WY2[W], WX2[W] + 40, WY2[W] + 20);
        End
        Else ClockPaint(W);
      End;
    WM_SIZE : Begin
                If (WStyle[W] And WS_MINIMIZE) = 0 Then SetWStr(W, 'Horloge');
                InvalClient(W);
              End;
    WM_COMMAND :
      Begin
        Case Wp Of
          cCkAnalog : CkMode := True;
          cCkDigital : CkMode := False;
          cCkSeconds : CkSec := Not CkSec;
          cCkDate : CkDate := Not CkDate;
          cCkAbout : Dummy := MsgBox(HW(W), 'Horloge' + #13 + 'Accessoire de WIN-OS/2 d''OS2-Zero' + #13#13 +
                      'L''heure est celle d''OS2-Zero.', 'A propos de l''Horloge', $40);
        End;
        ClockMenu(W);
        InvalClient(W);
      End;
    WM_DESTROY : Dec(ClockN);
  Else
    ClockProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure ClockOpen;
Var W, M, Mp : LongInt;
Begin
  M := NewMenu;
  Mp := NewMenu;
  MAdd(Mp, cCkAnalog, '&Analogique');
  MAdd(Mp, cCkDigital, '&Num'#130'rique');
  MSep(Mp);
  MAdd(Mp, cCkSeconds, '&Secondes');
  MAdd(Mp, cCkDate, '&Date');
  MSep(Mp);
  MAdd(Mp, cCkAbout, '&A propos de l''Horloge...');
  MPop(M, Mp, '&Param'#138'tres');
  W := NatWin('CLOCK', 'Horloge', WS_CAPTION Or WS_SYSMENU Or WS_THICKFRAME Or WS_MINIMIZEBOX Or WS_MAXIMIZEBOX,
              ScrW - 236 - ClockN * 16, 12 + ClockN * 16, 224, 252, M);
  If W <= 0 Then Exit;
  Inc(ClockN);
  ClockMenu(W);
  Dummy := SetTimer_(W, 1, 1000, 0);
  ShowWin(W, 1);
End;

{ ==================================================================== }
{ Calculatrice                                                          }
{ ==================================================================== }

Var
  CaVal, CaAcc, CaMem : Real;
  CaOp : Char;
  CaNew, CaErr : Boolean;
  CaTxt : String[40];

Const
  CaKeys : String[32] = 'CE<M789/SR456*%Q123-IA0N.+=';

Function CaFmt(R : Real) : String;
Var S : String; K : LongInt;
Begin
  If (R > 1.0E15) Or (R < -1.0E15) Then
  Begin
    CaFmt := 'E';
    Exit;
  End;
  Str(R:0:10, S);
  K := Pos('.', S);
  If K > 0 Then
  Begin
    While S[Length(S)] = '0' Do S := Copy(S, 1, Length(S) - 1);
    If S[Length(S)] = '.' Then S := Copy(S, 1, Length(S) - 1);
  End;
  If S = '-0' Then S := '0';
  K := Pos('.', S);
  If K > 0 Then S[K] := ',';
  If Length(S) > 18 Then S := Copy(S, 1, 18);
  CaFmt := S;
End;

Function CaParse(S : String) : Real;
Var R : Real; C, K : Integer;
Begin
  K := Pos(',', S);
  If K > 0 Then S[K] := '.';
  If (S = '') Or (S = '-') Then S := '0';
  Val(S, R, C);
  If C <> 0 Then R := 0;
  CaParse := R;
End;

Procedure CaShow(W : LongInt);
Var X1, Y1, X2, Tw : LongInt; T : String;
Begin
  If Not WVisible(W) Or ((WStyle[W] And WS_MINIMIZE) <> 0) Then Exit;
  MapCheck;
  X1 := WCX1[W] + 10; Y1 := WCY1[W] + 8; X2 := WCX2[W] - 10;
  ClipSet(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W]);
  CBevel(X1, Y1, X2, Y1 + 26, SysC(COLOR_BTNSHADOW), C_WHITE, 1);
  CFill(X1 + 1, Y1 + 1, X2 - 1, Y1 + 25, C_WHITE);
  If CaErr Then T := 'Erreur' Else T := CaTxt;
  Tw := TextW(T, False);
  Dummy := CText(X2 - 6 - Tw, Y1 + 5, T, C_BLACK, -1, False);
  If CaMem <> 0 Then Dummy := CText(X1 + 4, Y1 + 5, 'M', C_NAVY, -1, False);
End;

Procedure CaApply;
Begin
  CaVal := CaParse(CaTxt);
  Case CaOp Of
    '+' : CaAcc := CaAcc + CaVal;
    '-' : CaAcc := CaAcc - CaVal;
    '*' : If (Abs(CaAcc) < 1.0E150) And (Abs(CaVal) < 1.0E150) Then CaAcc := CaAcc * CaVal Else CaErr := True;
    '/' : If CaVal = 0 Then CaErr := True Else CaAcc := CaAcc / CaVal;
  Else
    CaAcc := CaVal;
  End;
  If (CaAcc > 1.0E15) Or (CaAcc < -1.0E15) Then CaErr := True;
  If Not CaErr Then CaTxt := CaFmt(CaAcc);
End;

Procedure CaKey(W : LongInt; K : Char);
Var R : Real;
Begin
  If CaErr And (K <> 'C') And (K <> 'E') Then Exit;
  Case K Of
    '0'..'9' :
      Begin
        If CaNew Then
        Begin
          CaTxt := '';
          CaNew := False;
        End;
        If CaTxt = '0' Then CaTxt := '';
        If Length(CaTxt) < 15 Then CaTxt := CaTxt + K;
      End;
    '.' : Begin
            If CaNew Then
            Begin
              CaTxt := '0';
              CaNew := False;
            End;
            If Pos(',', CaTxt) = 0 Then CaTxt := CaTxt + ',';
          End;
    '+', '-', '*', '/', '=' :
      Begin
        If Not CaNew Or (K = '=') Then CaApply;
        If K = '=' Then CaOp := ' ' Else CaOp := K;
        CaNew := True;
      End;
    'C' : Begin CaAcc := 0; CaOp := ' '; CaTxt := '0'; CaNew := True; CaErr := False; End;
    'E' : Begin CaTxt := '0'; CaNew := True; CaErr := False; End;
    '<' : If Not CaNew Then
          Begin
            CaTxt := Copy(CaTxt, 1, Length(CaTxt) - 1);
            If (CaTxt = '') Or (CaTxt = '-') Then CaTxt := '0';
          End;
    'N' : If CaTxt <> '0' Then
          Begin
            If CaTxt[1] = '-' Then CaTxt := Copy(CaTxt, 2, 255) Else CaTxt := '-' + CaTxt;
          End;
    'S' : Begin
            R := CaParse(CaTxt);
            If R < 0 Then CaErr := True Else CaTxt := CaFmt(Sqrt(R));
            CaNew := True;
          End;
    'I' : Begin
            R := CaParse(CaTxt);
            If R = 0 Then CaErr := True Else CaTxt := CaFmt(1 / R);
            CaNew := True;
          End;
    '%' : Begin
            R := CaParse(CaTxt);
            CaTxt := CaFmt(CaAcc * R / 100);
            CaNew := True;
          End;
    'M' : CaMem := 0;
    'R' : Begin CaTxt := CaFmt(CaMem); CaNew := True; End;
    'Q' : Begin CaMem := CaParse(CaTxt); CaNew := True; End;
    'A' : Begin CaMem := CaMem + CaParse(CaTxt); CaNew := True; End;
  End;
  CaShow(W);
End;

Function CalcProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var C : LongInt; Ch : Char;
Begin
  CalcProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        CalcProc := DefWnd(W, Msg, Wp, Lp);
        CaShow(W);
      End;
    WM_COMMAND :
      Begin
        Case Wp Of
          900 : Clip := CaTxt;
          901 : Begin
                  CaTxt := CaFmt(CaParse(Trim(Clip)));
                  CaNew := True;
                End;
          902 : Dummy := MsgBox(HW(W), 'Calculatrice' + #13 + 'Accessoire de WIN-OS/2 d''OS2-Zero' + #13#13 +
                  'Clavier : chiffres, + - * / = (Entr'#130'e), '#130'chap (C), retour arri'#138're.', 'A propos de la Calculatrice', $40);
        Else
          If (Wp >= 100) And (Wp < 100 + Length(CaKeys)) Then CaKey(W, CaKeys[Wp - 99]);
        End;
        If Wp < 900 Then CaShow(W);
        SetFocusW(W);
      End;
    WM_CHAR :
      Begin
        Ch := Chr(Wp And 255);
        Case Ch Of
          '0'..'9', '+', '-', '*', '/', '=', '%' : CaKey(W, Ch);
          ',', '.' : CaKey(W, '.');
          #13 : CaKey(W, '=');
          #27 : CaKey(W, 'C');
          #8 : CaKey(W, '<');
        End;
      End;
    WM_SETFOCUS : ;
  Else
    CalcProc := DefWnd(W, Msg, Wp, Lp);
  End;
  C := 0;
End;

Procedure CalcOpen;
Var W, M, Me, Ma, K, X, Y, Bw, Bh, Cw, Ch : LongInt; L : String;
Begin
  M := NewMenu;
  Me := NewMenu;
  MAdd(Me, 900, '&Copier'#9'Ctrl+C');
  MAdd(Me, 901, 'C&oller'#9'Ctrl+V');
  MPop(M, Me, '&Edition');
  Ma := NewMenu;
  MAdd(Ma, 902, '&A propos de la Calculatrice...');
  MPop(M, Ma, '&Aide');
  Bw := 38; Bh := 28;
  Cw := 20 + 6 * (Bw + 4) - 4; Ch := 44 + 5 * (Bh + 4) + 6;
  X := 0; Y := 0;
  AdjustRect(WS_CAPTION Or WS_SYSMENU, 0, True, X, Y, Cw, Ch);
  W := NatWin('CALC', 'Calculatrice', WS_CAPTION Or WS_SYSMENU Or WS_MINIMIZEBOX Or WS_CLIPCHILDREN, 60, 40, Cw - X, Ch - Y, M);
  If W <= 0 Then Exit;
  CaAcc := 0; CaMem := 0; CaOp := ' '; CaTxt := '0'; CaNew := True; CaErr := False;
  For K := 0 To Length(CaKeys) - 1 Do
  Begin
    Case CaKeys[K + 1] Of
      'C' : L := 'C';
      'E' : L := 'CE';
      '<' : L := 'Ret';
      'M' : L := 'MC';
      'R' : L := 'MR';
      'Q' : L := 'MS';
      'A' : L := 'M+';
      'S' : L := 'Rac';
      'I' : L := '1/x';
      'N' : L := '+/-';
      '.' : L := ',';
    Else
      L := CaKeys[K + 1];
    End;
    If K < 3 Then
    Begin
      { premiere ligne : C, CE, retour arriere (trois boutons larges) }
      X := (6 * (Bw + 4) - 4 - 8) Div 3;
      Dummy := NatChild(W, 'BUTTON', L, WS_TABSTOP, 10 + K * (X + 4), 42, X, Bh, 100 + K);
    End
    Else
    Begin
      X := 10 + ((K - 3) Mod 6) * (Bw + 4);
      Y := 42 + (1 + (K - 3) Div 6) * (Bh + 4);
      Dummy := NatChild(W, 'BUTTON', L, WS_TABSTOP, X, Y, Bw, Bh, 100 + K);
    End;
  End;
  ShowWin(W, 1);
  SetFocusW(W);
End;

{ ==================================================================== }
{ Taquin (jeu)                                                          }
{ ==================================================================== }

Var
  TqB : Array[0..15] Of LongInt;
  TqMoves : LongInt;
  TqWon : Boolean;

Procedure TqShuffle;
Var I, E, K, N, Nb : LongInt; Cand : Array[0..3] Of LongInt;
Begin
  For I := 0 To 14 Do TqB[I] := I + 1;
  TqB[15] := 0;
  E := 15;
  For I := 1 To 300 Do
  Begin
    N := 0;
    If (E Mod 4) > 0 Then Begin Cand[N] := E - 1; Inc(N); End;
    If (E Mod 4) < 3 Then Begin Cand[N] := E + 1; Inc(N); End;
    If E > 3 Then Begin Cand[N] := E - 4; Inc(N); End;
    If E < 12 Then Begin Cand[N] := E + 4; Inc(N); End;
    K := Cand[Random(N)];
    Nb := TqB[K]; TqB[K] := 0; TqB[E] := Nb;
    E := K;
  End;
  TqMoves := 0;
  TqWon := False;
End;

Procedure TqPaint(W : LongInt);
Var X0, Y0, I, X, Y, Tw : LongInt; T : String;
Begin
  If Not WVisible(W) Or ((WStyle[W] And WS_MINIMIZE) <> 0) Then Exit;
  MapCheck;
  ClipSet(W, WCX1[W], WCY1[W], WCX2[W], WCY2[W]);
  CFill(WCX1[W], WCY1[W], WCX2[W], WCY2[W], C_GRAY);
  X0 := WCX1[W] + 8; Y0 := WCY1[W] + 8;
  CBevel(X0 - 2, Y0 - 2, X0 + 194, Y0 + 194, C_BLACK, C_WHITE, 2);
  For I := 0 To 15 Do
  Begin
    X := X0 + (I Mod 4) * 48; Y := Y0 + (I Div 4) * 48;
    If TqB[I] = 0 Then CFill(X, Y, X + 48, Y + 48, C_TEAL)
    Else
    Begin
      If TqB[I] = I + 1 Then CFill(X, Y, X + 48, Y + 48, C_YELLOW) Else CFill(X, Y, X + 48, Y + 48, C_LTGRAY);
      CBevel(X, Y, X + 48, Y + 48, C_WHITE, C_GRAY, 2);
      CRect(X, Y, X + 48, Y + 48, C_BLACK);
      T := IStr(TqB[I]);
      Tw := Length(T) * 16;
      For Tw := 1 To Length(T) Do BigChar(X + 24 - Length(T) * 8 + (Tw - 1) * 16, Y + 8, Ord(T[Tw]), 2, C_NAVY);
    End;
  End;
  T := 'Coups : ' + IStr(TqMoves);
  If TqWon Then T := 'Bravo ! R'#130'solu en ' + IStr(TqMoves) + ' coups.';
  CFill(WCX1[W], Y0 + 198, WCX2[W], WCY2[W], C_GRAY);
  Dummy := CText(X0, Y0 + 200, T, C_WHITE, -1, False);
  Dirty(WCX1[W], WCY1[W], WCX2[W], WCY2[W]);
End;

Procedure TqMove(W, I : LongInt);
Var E, K : LongInt;
Begin
  If TqWon Or (I < 0) Or (I > 15) Or (TqB[I] = 0) Then Exit;
  E := -1;
  For K := 0 To 15 Do
    If TqB[K] = 0 Then E := K;
  If Not (((Abs(E - I) = 1) And ((E Div 4) = (I Div 4))) Or (Abs(E - I) = 4)) Then Exit;
  TqB[E] := TqB[I]; TqB[I] := 0;
  Inc(TqMoves);
  TqWon := True;
  For K := 0 To 14 Do
    If TqB[K] <> K + 1 Then TqWon := False;
  TqPaint(W);
  If TqWon Then Dummy := MsgBox(HW(W), 'Bravo ! Le taquin est r'#130'solu en ' + IStr(TqMoves) + ' coups.', 'Taquin', $40);
End;

Function TaquinProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var X, Y, E, K : LongInt;
Begin
  TaquinProc := 0;
  Case Msg Of
    WM_PAINT : Begin TaquinProc := DefWnd(W, Msg, Wp, Lp); TqPaint(W); End;
    WM_ERASEBKGND : TaquinProc := 1;
    WM_LBUTTONDOWN :
      Begin
        X := (S16(Lp) - 8) Div 48; Y := (S16(Lp Shr 16) - 8) Div 48;
        If (S16(Lp) >= 8) And (S16(Lp Shr 16) >= 8) And (X < 4) And (Y < 4) Then TqMove(W, Y * 4 + X);
      End;
    WM_KEYDOWN :
      Begin
        E := -1;
        For K := 0 To 15 Do
          If TqB[K] = 0 Then E := K;
        Case Wp Of
          VK_LEFT : If (E Mod 4) < 3 Then TqMove(W, E + 1);
          VK_RIGHT : If (E Mod 4) > 0 Then TqMove(W, E - 1);
          VK_UP : If E < 12 Then TqMove(W, E + 4);
          VK_DOWN : If E > 3 Then TqMove(W, E - 4);
          VK_F1 + 1 : Begin TqShuffle; TqPaint(W); End;
        End;
      End;
    WM_COMMAND :
      Case Wp Of
        cTqNew : Begin TqShuffle; TqPaint(W); End;
        cTqExit : DestroyWin(W);
        cTqAbout : Dummy := MsgBox(HW(W), 'Taquin' + #13 + 'Jeu de WIN-OS/2 d''OS2-Zero' + #13#13 +
                    'Remettez les carreaux dans l''ordre de 1 '#133' 15 en les faisant glisser (souris ou fl'#138'ches).',
                    'A propos du Taquin', $40);
      End;
  Else
    TaquinProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure TaquinOpen;
Var W, M, Mp, Ma, X, Y, Cw, Ch : LongInt;
Begin
  M := NewMenu;
  Mp := NewMenu;
  MAdd(Mp, cTqNew, '&Nouvelle partie'#9'F2');
  MSep(Mp);
  MAdd(Mp, cTqExit, '&Quitter');
  MPop(M, Mp, '&Partie');
  Ma := NewMenu;
  MAdd(Ma, cTqAbout, '&A propos du Taquin...');
  MPop(M, Ma, '&Aide');
  Cw := 208; Ch := 230;
  X := 0; Y := 0;
  AdjustRect(WS_CAPTION Or WS_SYSMENU, 0, True, X, Y, Cw, Ch);
  W := NatWin('TAQUIN', 'Taquin', WS_CAPTION Or WS_SYSMENU Or WS_MINIMIZEBOX, 120, 50, Cw - X, Ch - Y, M);
  If W <= 0 Then Exit;
  TqShuffle;
  ShowWin(W, 1);
End;

{ ==================================================================== }
{ Gestionnaire de fichiers                                              }
{ ==================================================================== }

Var
  FmDir : String;
  FmWin : LongInt;

Function FmDirLb(W : LongInt) : LongInt; Begin FmDirLb := DlgItem(W, 10); End;
Function FmFileLb(W : LongInt) : LongInt; Begin FmFileLb := DlgItem(W, 11); End;

Function FmPath(W : LongInt) : String;
Begin
  FmPath := FmDir;
End;

Procedure FmFill(W : LongInt);
Var Ld, Lf, H, N, Rc, I, A, Sz, Dt, Nf, Tot : LongInt; Buf : Array[0..299] Of Byte; Nm, S, Dir : String;
Begin
  Ld := FmDirLb(W); Lf := FmFileLb(W);
  If (Ld = 0) Or (Lf = 0) Then Exit;
  Dir := FmPath(W);
  LbClear(Ld); LbClear(Lf);
  Dummy := LbDir(Ld, $C010 Or $8000, Dir + '\*.*');
  H := -1; N := 1; Nf := 0; Tot := 0;
  Rc := DosFindFirst(Z(Dir + '\*.*'), LongInt(@H), 1 Or 2 Or 4 Or $20, LongInt(@Buf), 300, LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    A := Buf[24];
    Nm := '';
    For I := 0 To Buf[28] - 1 Do Nm := Nm + Chr(Buf[29 + I]);
    If (A And $10) = 0 Then
    Begin
      Sz := Buf[16] + Buf[17] * 256 + Buf[18] * 65536 + Buf[19] * 16777216;
      Dt := Buf[12] + Buf[13] * 256;
      S := UpStr(Nm);
      While Length(S) < 13 Do S := S + ' ';
      Nm := IStr(Sz);
      While Length(Nm) < 10 Do Nm := ' ' + Nm;
      S := S + Nm + '  ' + Pad2(Dt And 31) + '/' + Pad2((Dt Shr 5) And 15) + '/' + IStr(1980 + (Dt Shr 9));
      Dummy := LbInsert(Lf, -1, S, 0);
      Inc(Nf);
      Tot := Tot + Sz;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@Buf), 300, LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  SetCD(Ld, 16, -1); SetCD(Lf, 16, -1);
  CtlText(DlgItem(W, 12), Dir + '\    ' + IStr(Nf) + ' fichier(s), ' + IStr(Tot) + ' octets');
  InvalClient(Ld);
  InvalClient(Lf);
End;

Function FmSelName(W : LongInt) : String;
Var Lf, K : LongInt; S : String;
Begin
  FmSelName := '';
  Lf := FmFileLb(W);
  K := CD(Lf, 16);
  If K < 0 Then Exit;
  S := LbStr(Lf, K);
  K := Pos(' ', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  If S = '' Then Exit;
  FmSelName := FmPath(W) + '\' + S;
End;

Procedure OpenFile(F : String);
Var E : String;
Begin
  E := ExtOf(F);
  If (E = 'TXT') Or (E = 'INI') Or (E = 'LOG') Or (E = 'BAT') Or (E = 'CMD') Or (E = 'SYS') Or (E = 'DOC') Or
     (E = 'PAS') Or (E = 'C') Or (E = 'H') Or (E = 'ME') Then NotepadOpen(F)
  Else RunCmd(F);
End;

Function CopyFileZ(Src, Dst : String) : Boolean;
Var P, Size : LongInt;
Begin
  CopyFileZ := False;
  P := ReadFileAll(Src, Size);
  If P = 0 Then
  Begin
    If FileExistsZ(Src) Then CopyFileZ := WriteFileAll(Dst, 0, 0);
    Exit;
  End;
  CopyFileZ := WriteFileAll(Dst, P, Size);
  FreeMem(Pointer(P), Size + 16);
End;

Function FilemanProc(W, Msg, Wp, Lp : LongInt) : LongInt;
Var Code, Ld, Lf, K, Cw, Ch : LongInt; S, F, D : String;
Begin
  FilemanProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Ld := FmDirLb(W); Lf := FmFileLb(W);
        If (Ld = 0) Or ((WStyle[W] And WS_MINIMIZE) <> 0) Then Exit;
        Cw := WCX2[W] - WCX1[W]; Ch := WCY2[W] - WCY1[W];
        MoveWin(DlgItem(W, 12), WCX1[W] + 4, WCY1[W] + 4, WCX2[W] - 4, WCY1[W] + 20, True);
        MoveWin(Ld, WCX1[W] + 4, WCY1[W] + 24, WCX1[W] + 4 + Cw * 3 Div 10, WCY2[W] - 4, True);
        MoveWin(Lf, WCX1[W] + 8 + Cw * 3 Div 10, WCY1[W] + 24, WCX2[W] - 4, WCY2[W] - 4, True);
        K := Ch;
      End;
    WM_SETFOCUS : If FmFileLb(W) > 0 Then SetFocusW(FmFileLb(W));
    WM_DESTROY : FmWin := 0;
    WM_COMMAND :
      Begin
        Code := (Lp Shr 16) And $FFFF;
        Case Wp Of
          10 : If Code = LBN_DBLCLK Then
               Begin
                 Ld := FmDirLb(W);
                 K := CD(Ld, 16);
                 If K >= 0 Then
                 Begin
                   S := LbStr(Ld, K);
                   D := FmPath(W);
                   If (Length(S) = 5) And (S[2] = '-') Then D := Chr(Ord(S[3]) - 32) + ':'
                   Else If (Length(S) > 2) And (S[1] = '[') Then D := NormPath(D + '\' + Copy(S, 2, Length(S) - 2));
                   If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
                   If Length(D) = 3 Then D := Copy(D, 1, 2);
                   FmDir := D;
                   FmFill(W);
                 End;
               End;
          11 : If Code = LBN_DBLCLK Then
               Begin
                 F := FmSelName(W);
                 If F <> '' Then OpenFile(F);
               End;
          cFmOpen : Begin
                     F := FmSelName(W);
                     If F <> '' Then OpenFile(F);
                   End;
          cFmRun : RunDialog;
          cFmCopy, cFmRename :
            Begin
              F := FmSelName(W);
              If F = '' Then Exit;
              S := FmPath(W) + '\';
              If Wp = cFmCopy Then
              Begin
                If HostInput(W, 'Copier', 'Copier ' + BaseName(F) + ' vers :', S) And (Trim(S) <> '') Then
                Begin
                  S := NormPath(Trim(S));
                  If DirExistsZ(S) Then S := S + '\' + BaseName(F);
                  If Not CopyFileZ(F, S) Then Dummy := MsgBox(HW(W), 'Impossible de copier ' + F + ' vers ' + S + '.', 'Copier', $10);
                  FmFill(W);
                End;
              End
              Else
              Begin
                S := BaseName(F);
                If HostInput(W, 'Renommer', 'Nouveau nom de ' + BaseName(F) + ' :', S) And (Trim(S) <> '') Then
                Begin
                  S := Trim(S);
                  If Pos('\', S) = 0 Then S := FmPath(W) + '\' + S;
                  If DosMove(Z(F), Z2(S)) <> 0 Then Dummy := MsgBox(HW(W), 'Impossible de renommer ' + F + '.', 'Renommer', $10);
                  FmFill(W);
                End;
              End;
            End;
          cFmDelete :
            Begin
              F := FmSelName(W);
              If F = '' Then Exit;
              If MsgBox(HW(W), 'Supprimer le fichier ' + F + ' ?', 'Confirmation de la suppression', $34) = IDYES Then
              Begin
                If DosDelete(Z(F)) <> 0 Then Dummy := MsgBox(HW(W), 'Impossible de supprimer ' + F + '.', 'Supprimer', $10);
                FmFill(W);
              End;
            End;
          cFmMkDir :
            Begin
              S := '';
              If HostInput(W, 'Cr'#130'er un r'#130'pertoire', 'Nom du r'#130'pertoire :', S) And (Trim(S) <> '') Then
              Begin
                S := Trim(S);
                If Pos('\', S) = 0 Then S := FmPath(W) + '\' + S;
                If DosCreateDir(Z(S), 0) <> 0 Then Dummy := MsgBox(HW(W), 'Impossible de cr'#130'er ' + S + '.', 'Cr'#130'er un r'#130'pertoire', $10);
                FmFill(W);
              End;
            End;
          cFmExit : DestroyWin(W);
          cFmRefresh : FmFill(W);
          cFmAbout : Dummy := MsgBox(HW(W), 'Gestionnaire de fichiers' + #13 + 'Accessoire de WIN-OS/2 d''OS2-Zero' + #13#13 +
                      'Double-cliquez sur un r'#130'pertoire pour l''ouvrir, sur un programme Windows pour le lancer, sur un ' +
                      'fichier texte pour l''ouvrir dans le Bloc-notes.', 'A propos du Gestionnaire de fichiers', $40);
        End;
      End;
  Else
    FilemanProc := DefWnd(W, Msg, Wp, Lp);
  End;
End;

Procedure FilemanOpen;
Var W, M, Mf, Mv, Ma, Cw, Ch : LongInt;
Begin
  If (FmWin > 0) And WUsed[FmWin] And (WCtl[FmWin] = NP_FILEMAN) Then
  Begin
    If (WStyle[FmWin] And WS_MINIMIZE) <> 0 Then ShowWin(FmWin, 9);
    SetActive(FmWin, False);
    Exit;
  End;
  M := NewMenu;
  Mf := NewMenu;
  MAdd(Mf, cFmOpen, '&Ouvrir'#9'Entr'#130'e');
  MAdd(Mf, cFmRun, '&Ex'#130'cuter...');
  MSep(Mf);
  MAdd(Mf, cFmCopy, '&Copier...');
  MAdd(Mf, cFmRename, '&Renommer...');
  MAdd(Mf, cFmDelete, '&Supprimer...');
  MSep(Mf);
  MAdd(Mf, cFmMkDir, 'Cr'#130'er un r'#130'&pertoire...');
  MSep(Mf);
  MAdd(Mf, cFmExit, '&Quitter');
  MPop(M, Mf, '&Fichier');
  Mv := NewMenu;
  MAdd(Mv, cFmRefresh, '&Actualiser');
  MPop(M, Mv, '&Affichage');
  Ma := NewMenu;
  MAdd(Ma, cFmAbout, '&A propos du Gestionnaire de fichiers...');
  MPop(M, Ma, '&Aide');
  W := NatWin('FILEMAN', 'Gestionnaire de fichiers', WS_CAPTION Or WS_SYSMENU Or WS_THICKFRAME Or WS_MINIMIZEBOX Or
              WS_MAXIMIZEBOX Or WS_CLIPCHILDREN, 20, 20, Min(ScrW - 40, 600), Min(ScrH - 90, 340), M);
  If W <= 0 Then Exit;
  Cw := WCX2[W] - WCX1[W]; Ch := WCY2[W] - WCY1[W];
  FmWin := W;
  FmDir := NormPath(CurDir);
  If (Length(FmDir) > 3) And (FmDir[Length(FmDir)] = '\') Then FmDir := Copy(FmDir, 1, Length(FmDir) - 1);
  If Length(FmDir) = 3 Then FmDir := Copy(FmDir, 1, 2);
  Dummy := NatChild(W, 'STATIC', '', 0, 4, 4, Cw - 8, 16, 12);
  Dummy := NatChild(W, 'LISTBOX', '', WS_BORDER Or WS_VSCROLL Or WS_TABSTOP Or LBS_NOTIFY Or LBS_SORT, 4, 24, Cw * 3 Div 10, Ch - 28, 10);
  Dummy := NatChild(W, 'LISTBOX', '', WS_BORDER Or WS_VSCROLL Or WS_TABSTOP Or LBS_NOTIFY Or LBS_SORT, 8 + Cw * 3 Div 10, 24,
                    Cw - 12 - Cw * 3 Div 10, Ch - 28, 11);
  FmFill(W);
  ShowWin(W, 1);
  SetFocusW(FmFileLb(W));
End;

{ ==================================================================== }
{ Commandes integrees et demarrage                                      }
{ ==================================================================== }

{ programmes integres : '*NOTEPAD fichier', '*CLOCK'... ; aussi par le nom
  du programme Windows equivalent quand aucun fichier ne le fournit }
Function RunBuiltin(Cmd : String) : Boolean;
Var P, A, A2 : String; K : LongInt;
Begin
  RunBuiltin := True;
  Cmd := Trim(Cmd);
  If Cmd = '' Then
  Begin
    RunBuiltin := False;
    Exit;
  End;
  { document : fichier texte -> Bloc-notes }
  If (Cmd[1] <> '*') And (Pos(' ', Cmd) = 0) And (ExtOf(Cmd) <> 'EXE') And (ExtOf(Cmd) <> '') And (ExtOf(Cmd) <> 'COM') And
     FileExistsZ(FullPath(Cmd)) Then
  Begin
    NotepadOpen(FullPath(Cmd));
    Exit;
  End;
  K := Pos(' ', Cmd);
  If K > 0 Then
  Begin
    P := UpStr(Copy(Cmd, 1, K - 1));
    A := Trim(Copy(Cmd, K + 1, 255));
  End
  Else
  Begin
    P := UpStr(Cmd);
    A := '';
  End;
  If P[1] = '*' Then P := Copy(P, 2, 255)
  Else
  Begin
    { un vrai programme Windows de ce nom passe avant l'accessoire integre }
    A2 := FindProgram(P);
    If (A2 <> '') And IsWinExe(A2) Then
    Begin
      RunBuiltin := False;
      Exit;
    End;
  End;
  P := NoExt(BaseName(P));
  If (P = 'NOTEPAD') Or (P = 'BLOCNOTE') Then NotepadOpen(A)
  Else If (P = 'CLOCK') Or (P = 'HORLOGE') Then ClockOpen
  Else If (P = 'CALC') Or (P = 'CALCUL') Then CalcOpen
  Else If P = 'TAQUIN' Then TaquinOpen
  Else If (P = 'WINFILE') Or (P = 'FICHIERS') Then FilemanOpen
  Else If (P = 'PROGMAN') Then ProgmanShow
  Else If (P = 'TASKMAN') Or (P = 'TASKS') Then TaskListDialog
  Else If P = 'RUN' Then RunDialog
  Else If P = 'README' Then
  Begin
    ShowReadme;
  End
  Else RunBuiltin := False;
End;

Procedure ProgmanInit;
Var G, K : LongInt; Iconic : Boolean;
Begin
  MakePmIcons;
  CkMode := True; CkSec := True; CkDate := False;
  Randomize;
  K := AddClass('PROGMAN', CS_DBLCLKS, NativeFp[NP_PROGMAN], 0, 0, 0, IcPm, 0, SysBrush(COLOR_APPWORKSPACE), 0, True);
  K := AddClass('PMGROUP', CS_DBLCLKS, NativeFp[NP_PMGROUP], 0, 0, 0, IcGroup, 0, SysBrush(COLOR_WINDOW), 0, True);
  K := AddClass('NOTEPAD', 0, NativeFp[NP_NOTEPAD], 0, 0, 0, IcNote, 0, SysBrush(COLOR_WINDOW), 0, True);
  K := AddClass('CLOCK', CS_HREDRAW Or CS_VREDRAW, NativeFp[NP_CLOCK], 0, 0, 0, IcClock, 0, SysBrush(COLOR_BTNFACE), 0, True);
  K := AddClass('CALC', 0, NativeFp[NP_CALC], 0, 0, 0, IcCalc, 0, SysBrush(COLOR_BTNFACE), 0, True);
  K := AddClass('TAQUIN', 0, NativeFp[NP_TAQUIN], 0, 0, 0, IcTaquin, 0, SysBrush(COLOR_BTNFACE), 0, True);
  K := AddClass('FILEMAN', 0, NativeFp[NP_FILEMAN], 0, 0, 0, IcFile, 0, SysBrush(COLOR_BTNFACE), 0, True);
  PmIniName := WinDir + '\PROGMAN.INI';
  GrpN := 0; ItN := 0;
  G := AddGroup('Principal');
  Dummy := AddItem(G, 'Gestionnaire de fichiers', '*WINFILE', IcFile, False);
  Dummy := AddItem(G, 'Liste des t'#131'ches', '*TASKMAN', IcTasks, False);
  Dummy := AddItem(G, 'Ex'#130'cuter...', '*RUN', IcRun, False);
  Dummy := AddItem(G, 'Lisez-moi WIN-OS/2', '*README', IcRead, False);
  G := AddGroup('Accessoires');
  Dummy := AddItem(G, 'Bloc-notes', '*NOTEPAD', IcNote, False);
  Dummy := AddItem(G, 'Horloge', '*CLOCK', IcClock, False);
  Dummy := AddItem(G, 'Calculatrice', '*CALC', IcCalc, False);
  G := AddGroup('Jeux');
  Dummy := AddItem(G, 'Taquin', '*TAQUIN', IcTaquin, False);
  G := AddGroup('Applications');
  ScanWinApps(WinDir, G);
  ScanWinApps('C:', G);
  PmLoadIni;
  { session lancee pour un programme : gestionnaire reduit }
  Iconic := (StartCmd <> '') And Not FullScr;
  ProgmanCreate(Iconic);
End;
{ ---- initialisation ---- }

Procedure SysColorInit;
Const Def : Array[0..20] Of LongInt = (
  $C0C0C0, $808000, $800000, $FFFFFF, $FFFFFF, $FFFFFF, $000000, $000000, $000000, $FFFFFF, $C0C0C0,
  $C0C0C0, $C0C0C0, $800000, $FFFFFF, $C0C0C0, $808080, $808080, $000000, $000000, $FFFFFF);
Var I : LongInt;
Begin
  For I := 0 To 20 Do SysColor[I] := Def[I];
  DeskColor := SysColor[COLOR_BACKGROUND];
End;

Procedure DesktopInit;
Var P : Pointer;
Begin
  WUsed[1] := True;
  WParent[1] := 0; WOwner[1] := 0; WChild[1] := 0; WNext[1] := 0;
  WStyle[1] := WS_VISIBLE Or WS_CLIPCHILDREN; WExStyle[1] := 0;
  WX1[1] := 0; WY1[1] := 0; WX2[1] := ScrW; WY2[1] := ScrH;
  WCX1[1] := 0; WCY1[1] := 0; WCX2[1] := ScrW; WCY2[1] := ScrH;
  WClass[1] := FindClass('#32769', 0);
  WProc[1] := NativeFp[NP_DESKTOP];
  WCtl[1] := NP_DESKTOP;
  WTask[1] := 0;
  GetMem(P, 64);
  WExtra[1] := LongInt(P);
  FillChar(PB(WExtra[1])^, 64, 0);
  MapDirty := True;
End;

Procedure ParseArgs;
Var I : LongInt; S, U : String;
Begin
  FullScr := False; SepSes := False; StartCmd := '';
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    U := UpStr(S);
    If StartCmd = '' Then
    Begin
      If (U = '/FS') Or (U = '-FS') Then
      Begin
        FullScr := True;
        Continue;
      End;
      If (U = '/SEP') Or (U = '-SEP') Then
      Begin
        SepSes := True;
        Continue;
      End;
      If (U = '/TEST') Or (U = '-TEST') Then
      Begin
        TestMode := True;
        Continue;
      End;
      If (U = '/VGA') Or (U = '-VGA') Then
      Begin
        { plein ecran : VGA 16 couleurs en plans meme si un mode VESA
          a memoire lineaire existe (essais, cartes a VESA defectueux) }
        FsNoVbe := True;
        Continue;
      End;
      If (U = '/WIN') Or (U = '-WIN') Then Continue;
    End;
    If StartCmd <> '' Then StartCmd := StartCmd + ' ';
    If Pos(' ', S) > 0 Then StartCmd := StartCmd + '"' + S + '"' Else StartCmd := StartCmd + S;
  End;
End;

Var
  MainTid, R, Gates : LongInt;
  CmdZ : Array[0..259] Of Byte;
  Pt : Pointer;

Begin
  ParseArgs;
  { programme pour la session commune : il y est confie s'il en existe une }
  If (StartCmd <> '') And Not SepSes And Not FullScr Then
  Begin
    PutZ(LongInt(@CmdZ), StartCmd, 256);
    If KTask(KT_COMMON, 2, LongInt(@CmdZ), 0) = 1 Then
    Begin
      Log('Confie a la session commune : ' + StartCmd);
      Halt(0);
    End;
  End;
  Gates := KTask(KT_W16INIT, LongInt(@ApiEntry), LongInt(@TrapEntry), 0);
  If Gates = 0 Then
  Begin
    Log('KrnTaskCtl 220 refuse : noyau sans WIN-OS/2');
    Halt(1);
  End;
  ApiGate := Gates And $FFFF;
  RetGate := (Gates Shr 16) And $FFFF;
  CharsetInit;
  If FullScr Then
  Begin
    ScrW := 640; ScrH := 480;
  End
  Else
  Begin
    Hab := WinInitialize(0);
    Hmq := WinCreateMsgQueue(Hab, 0);
    PmScreenSize;
  End;
  GetMem(Pt, ScrW * ScrH);
  Fb := Pt;
  GetMem(Pt, ScrW * ScrH);
  OwnMap := Pt;
  FillChar(Fb^, ScrW * ScrH, 0);
  FillChar(OwnMap^, ScrW * ScrH, 0);
  WinDir := 'C:\WINOS2';
  SysDir := 'C:\WINOS2\SYSTEM';
  Dummy := DosCreateDir(Z(WinDir), 0);
  Dummy := DosCreateDir(Z(SysDir), 0);
  CurDir := 'C:\';
  MemInit;
  SigInit;
  ThunkInit;
  BuiltinModules;
  FontInit;
  SysColorInit;
  { la tache 0 est l'hote (Gestionnaire de programmes, accessoires) }
  TaskRecInit(0);
  TkTid[0] := KThreadId;
  W16Lock(0);
  GdiInit;
  MakeSysIcons;
  NativeInit;
  SysMenuInit;
  DesktopInit;
  Expose(0, 0, ScrW, ScrH);
  W16Unlock;
  If Not SepSes And Not FullScr Then
    ComSes := KTask(KT_COMMON, 1, 0, 0) = 1;
  Log('Session ' + IStr(ScrW) + ' x ' + IStr(ScrH) + ' prete');
  MainTid := 0;
  R := DosCreateThread(LongInt(@MainTid), LongInt(@HostThread), 0, 0, 262144);
  If R <> 0 Then
  Begin
    Log('Fil de l''hote : erreur ' + IStr(R));
    Halt(1);
  End;
  If FullScr Then FsRun Else
  Begin
    BmiInit;
    PmRun;
  End;
  SessionEnd := True;
  Dummy := DosSleep(100);
  Halt(0);
End.

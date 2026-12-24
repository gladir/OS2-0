{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: OS9 - Terminal OS-9 Level I pour OS2-Zero : shell OS-9,
                emulateur du 68B09E (6809), noyau OS-9 Level I et systeme
                de fichiers RBF (images de disquettes .OS9, .DSK, .VDK) ;
                avec /L2, OS-9 Level II du CoCo 3 et Multi-Vue (gshell)
                recrit en Pascal.
}

{ Compilation : OS2PC -Q APPS\OS9.PAS OS9.EXE
  Banc d'essai sous Linux : fpc -Mtp -O1 -oos9 APPS/OS9.PAS
    (sans Presentation Manager : le terminal est la console ;
     os9 /TEST "commandes" execute les commandes separees par | et
     ecrit l'ecran du terminal sur la sortie standard)

  Origine : le terminal OS-9 de l'environnement de developpement
  DEVENV.PAS du depot DEV-COOLS de l'auteur (shell "OS-9 (CoCo 3)",
  emulateur Motorola 6809 M6809_*, appels systeme OS-9 par SWI2
  M6809_DoOS9Syscall, lecture des images RBF OS9_*). Le coeur du 6809
  (modes d'adressage, operations de l'UAL, pile, TFR/EXG, pages 2 et 3)
  et le CRC-24 des modules OS-9 en sont repris et completes (toutes les
  instructions du 6809/68B09E, drapeaux H et V exacts, DAA, CWAI, modes
  indexes indirects) ; le reste est reecrit pour OS2-Zero en un seul
  programme de Presentation Manager.

  Utilisation :
    OS9                        terminal OS-9 Level I dans une fenetre de PM
    OS9 /PLEIN                 terminal plein ecran (session texte 80 x 25 ;
                               Alt+F4 ou la commande bye quitte, Ctrl+Echap
                               revient au bureau d'OS2-Zero)
    OS9 image.OS9              monte l'image RBF sur /D1 (aussi .DSK, .VDK)
    OS9 module                 charge le module OS-9 (fichier d'OS2-Zero
                               commencant par 87CDh) et l'execute
    OS9 /32 ou /80             terminal de 32 colonnes (ecran VDG du CoCo,
                               32 x 16) ou de 80 colonnes (80 x 24)
    OS9 /VERT ou /BLANC        Level I : caracteres noirs sur fond vert
                               (ecran du VDG du CoCo, par defaut) ou texte
                               blanc sur fond noir ; Level II : texte vert
                               ou blanc de l'invite OS9: de 80 colonnes
    OS9 /L2                    OS-9 Level II du CoCo 3 : control -e puis
                               gshell sont tapes d'office, l'ecran passe a
                               Multi-Vue (fenetre de PM de 640 x 400)
    OS9 /L2 /PLEIN             OS-9 Level II en plein ecran graphique (VESA
                               640 x 480 en 256 couleurs ou VGA 16 couleurs)
    OS9 /TEST "c1|c2|..."      essai sans fenetre : execute les commandes
                               et ecrit l'ecran sur COM1
    OS9 /?                     aide

  Ce que fait le programme
  ------------------------
  OS-9 Level I est le systeme d'exploitation multitache de Microware pour
  le Motorola 6809, livre avec le Color Computer (CoCo) de Tandy/Radio
  Shack ; c'est la version en ligne de commande (OS-9 Level II, pour le
  CoCo 3, ajoutait les fenetres). Ce programme reproduit son terminal :

  - le shell : invite "OS9: ", lignes de commandes avec ; (a la suite),
    & (en arriere-plan), < > >> (redirections de l'entree, de la sortie
    et des erreurs), #nK (memoire du processus), fichiers de procedure
    (fichier texte execute ligne par ligne, comme /D0/startup au
    demarrage), commandes du shell (chd, chx, ex, kill, setpr, w, p, -p,
    t, -t, x, -x, *) et utilitaires d'OS-9 ecrits en Pascal (attr, build,
    cmp, copy, date, del, deldir, dir, display, dump, echo, free, ident,
    link, list, load, makdir, mdir, merge, printerr, procs, pwd, pxd,
    rename, setime, sleep, tmode, unlink), plus mount, help, cls et bye
    propres a OS2-Zero ; messages d'erreur d'OS-9 (ERROR #216...) ;
  - un emulateur du 68B09E (jeu d'instructions du 6809) : 64 Ko de
    memoire, pages de 256 octets attribuees aux processus et aux modules ;
  - un noyau OS-9 Level I de haut niveau : les appels systeme SWI2 (F$Link,
    F$Load, F$UnLink, F$Fork, F$Wait, F$Chain, F$Exit, F$Mem, F$Send,
    F$Icpt, F$Sleep, F$ID, F$SPrior, F$SSWI, F$PErr, F$PrsNam, F$CmpNam,
    F$SchBit, F$AllBit, F$DelBit, F$Time, F$STime, F$CRC, F$SRqMem,
    F$SRtMem ; I$Attach, I$Detach, I$Dup, I$Create, I$Open, I$MakDir,
    I$ChgDir, I$Delete, I$Seek, I$Read, I$Write, I$ReadLn, I$WritLn,
    I$GetStt, I$SetStt, I$Close, I$DeletX) sont executes par l'hote ; le
    repertoire des modules (en-tete 87CDh, parite de l'en-tete, CRC-24),
    les processus (numeros, pere, signaux, interception, sommeil, attente
    d'un fils) avec un ordonnanceur a tranches de temps, les chemins
    (/TERM, /NIL, fichiers et repertoires RBF) ;
  - le gestionnaire de fichiers RBF : une image de disque OS-9 (secteurs
    logiques de 256 octets : LSN0 avec la description du disque, table
    d'allocation, descripteurs de fichiers et listes de segments,
    repertoires de 32 octets par entree) est lue en memoire et ecrite
    sur le disque d'OS2-Zero apres chaque changement ;
  - le terminal : ecran de 32 x 16 (le VDG du CoCo) ou de 80 x 24, codes
    de commande de l'ecran du CoCo (01h debut, 02h position, 03h effacer
    la ligne, 04h fin de ligne, 05h curseur, 06h droite, 07h sonnerie,
    08h gauche, 09h haut, 0Ah bas, 0Bh fin de l'ecran, 0Ch effacer,
    0Dh retour), edition de ligne de SCF (retour arriere, Ctrl+X efface
    la ligne, Ctrl+A repete la derniere ligne, Echap = fin de fichier,
    Ctrl+C et Ctrl+E interrompent le programme).

  Le disque /D0 est l'image C:\OS9\D0.OS9, creee au premier lancement
  (1440 secteurs, 360 Ko) avec ses repertoires CMDS, SRC, SYS et DEFS, le
  fichier startup, un fichier LisezMoi et des programmes d'exemple pour le
  6809 (bonjour, compte, table, heure, devine, majus, lanceur) ; leurs
  sources en assembleur OS-9 sont dans /D0/SRC. Les modules d'exemple ont
  ete assembles par l'assembleur OS-9 du depot DEV-COOLS (ASM.PAS) et
  sont ecrits ici octet par octet. /D1 a /D3 recoivent d'autres images
  (Fichier - Monter une image disque, ou la commande mount).

  Aucun logiciel de Microware ni de Tandy n'est inclus : le noyau, le
  shell et les utilitaires sont reecrits ; seuls les programmes 6809 de
  l'utilisateur (sur ses propres images de disques) sont executes tels
  quels. Un programme qui pilote directement le materiel du CoCo (VDG,
  PIA, controleur de disquettes, cartouches) ne trouve pas ce materiel.

  Frontal d'OS2-Zero (fin du fichier) : fenetre de PM (menus Fichier,
  Affichage, Aide ; image du terminal recopiee par GpiDrawBits avec la
  police 8 x 16 du VGA, minuterie qui fait tourner le 6809 par tranches de
  quelques millisecondes) ou, avec /PLEIN, une session plein ecran en
  mode texte (VIOCALLS et KBDCALLS).

  OS-9 Level II (/L2)
  -------------------
  Meme emulateur, meme noyau et meme shell ; le disque /D0 est
  C:\OS9\D0L2.OS9 (CMDS contient aussi un module par utilitaire du shell
  et le repertoire CMDS/ICONS avec les icones de Multi-Vue). L'ecran est
  celui du CoCo 3 en 80 colonnes (80 x 25, image de 640 x 400). Au
  demarrage, le shell recoit les lignes "control -e" et "gshell" comme si
  elles etaient tapees : gshell donne l'ecran au frontal Multi-Vue, ecrit
  ici en Pascal (pas le gshell de Tandy) : barre de menus (menu OS9 :
  a propos, horloge, calendrier, couleurs ; case x qui quitte Multi-Vue ;
  Fichiers, Disque, Affichage), icones des lecteurs /d0 a /d3, fenetre de
  repertoire (icones de dossiers, de programmes et de fichiers, ou liste
  detaillee ; case de fermeture = repertoire precedent). Un double clic
  ouvre un dossier, lance un programme par le shell dans une fenetre de
  texte (80 x 21 ; a la fin, un clic ou une touche revient aux icones) ou
  liste un fichier. Copier, renommer, supprimer, creer un repertoire,
  monter, demonter, creer une disquette passent aussi par les commandes
  du shell (copy, rename, del, makdir, mount). Quitter Multi-Vue rend
  l'invite OS9: ; gshell y revient. Quitter OS-9 Level II : Fichier -
  Quitter et la case de fermeture de la fenetre, Fichiers - Quitter OS-9
  Level II dans Multi-Vue, bye a l'invite, Alt+F4 (plein ecran : comme
  dans ATARIST.PAS, KrnVideo, KrnKbdRead et KrnMouRead ; la fleche de la
  souris est dessinee dans l'image).

  Copier-coller (fenetre de PM, Level I et II) : menu Edition relie au
  presse-papiers de PM (CF_TEXT). Coller (Maj+Inser) range le texte dans
  PasteBuf ; PasteStep (a chaque tour de la minuterie) en tape une ligne
  quand la file du clavier est vide et qu'aucun processus du 6809 n'est
  actif (Os9Busy) : un bloc de commandes s'execute une commande apres
  l'autre ; Echap arrete le collage. Copier (Ctrl+Inser) prend la
  selection (glisser, double clic = mot, Tout selectionner ; SelA..SelB
  en ordre de lecture, dessinee en video inverse par RenderRows) ou tout
  l'ecran, lignes sans espaces de fin separees par CR LF.

  Plein ecran de Level II sous VirtualBox ou VMware (souris integree) :
  la position absolue est lue par VBOXGST.DLL ou VMWTOOLS.DLL (FsAbs,
  comme WINOS2.PAS) ; sinon la fleche restait immobile. }

Program OS9;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{$IFNDEF OS2PC}
Uses Dos;

{ banc d'essai 64 bits : les adresses (LongInt(@X)) tiennent sur 64 bits }
Type
  LongInt = Int64;
{$ENDIF}

{ ==================================================================== }
{ Types, appels au systeme et utilitaires                               }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  PByte = ^Byte;
  PLong = ^LongInt;

Const
  HexD : String[16] = '0123456789ABCDEF';

{$IFDEF OS2PC}
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(F, D : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Var
  Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  TestMode : Boolean;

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

Procedure PokeW(A, V : LongInt);
Begin
  PokeB(A, V And 255);
  PokeB(A + 1, (V Shr 8) And 255);
End;

Procedure PokeL(A, V : LongInt);
Begin
  PokeW(A, V And $FFFF);
  PokeW(A + 2, (V Shr 16) And $FFFF);
End;

Function PeekW(A : LongInt) : LongInt;
Begin
  PeekW := PeekB(A) Or (PeekB(A + 1) Shl 8);
End;

Function PeekL(A : LongInt) : LongInt;
Begin
  PeekL := PeekW(A) Or (PeekW(A + 2) Shl 16);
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

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

{ nombre cadre a droite sur W caracteres }
Function RStr(N, W : LongInt) : String;
Var S : String;
Begin
  S := IStr(N);
  While Length(S) < W Do S := ' ' + S;
  RStr := S;
End;

{ nombre sur 2 chiffres (00 a 99) }
Function Z2Str(N : LongInt) : String;
Begin
  N := N Mod 100;
  If N < 0 Then N := N + 100;
  Z2Str := Chr(48 + N Div 10) + Chr(48 + N Mod 10);
End;

Function HexN(V, N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While N > 0 Do
  Begin
    S := HexD[(V And 15) + 1] + S;
    V := V Shr 4;
    Dec(N);
  End;
  HexN := S;
End;

{ nombre avec des virgules par milliers (1,440) comme les utilitaires
  d'OS-9 }
Function CStr(N : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  S := IStr(N);
  R := '';
  K := 0;
  While Length(S) > 0 Do
  Begin
    If (K > 0) And (K Mod 3 = 0) Then R := ',' + R;
    R := S[Length(S)] + R;
    S := Copy(S, 1, Length(S) - 1);
    Inc(K);
  End;
  CStr := R;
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

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function PadR(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := S + ' ';
  PadR := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ valeur d'un nombre decimal ou hexadecimal ($...) ; Def si invalide }
Function SVal(S : String; Def : LongInt) : LongInt;
Var V, K, C : LongInt; Hx : Boolean;
Begin
  S := TrimS(S);
  SVal := Def;
  If S = '' Then Exit;
  Hx := False;
  If S[1] = '$' Then
  Begin
    Hx := True;
    Delete(S, 1, 1);
  End;
  If S = '' Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(UpCase(S[K]));
    If (C >= 48) And (C <= 57) Then C := C - 48
    Else If Hx And (C >= 65) And (C <= 70) Then C := C - 55
    Else Exit;
    If Hx Then V := V * 16 + C Else V := V * 10 + C;
  End;
  SVal := V;
End;

Function HexVal(S : String; Var V : LongInt) : Boolean;
Var K, C : LongInt;
Begin
  HexVal := False;
  S := TrimS(S);
  If S = '' Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(UpCase(S[K]));
    If (C >= 48) And (C <= 57) Then C := C - 48
    Else If (C >= 65) And (C <= 70) Then C := C - 55
    Else Exit;
    V := V * 16 + C;
  End;
  HexVal := True;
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

{ date et heure de l'hote : Y (annee complete), Mo, D, H, Mi, S }
Procedure HostTime(Var Y, Mo, D, H, Mi, S : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  H := B[0]; Mi := B[1]; S := B[2];
  D := B[4]; Mo := B[5]; Y := B[6] Or (B[7] Shl 8);
End;
{$ELSE}
Var A1, A2, A3, A4 : Word;
Begin
  GetDate(A1, A2, A3, A4);
  Y := A1; Mo := A2; D := A3;
  GetTime(A1, A2, A3, A4);
  H := A1; Mi := A2; S := A3;
End;
{$ENDIF}

{ ---------------------------------------------- fichiers de l'hote }

{$IFDEF OS2PC}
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

Function HReadAt(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, LongInt(@Buf), N, LongInt(@A)) <> 0 Then A := -1;
  HReadAt := A;
End;

Function HWriteAt(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosWrite(H, LongInt(@Buf), N, LongInt(@A)) <> 0 Then A := -1;
  HWriteAt := A;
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

Procedure HMkDir(N : String);
Begin
  Dummy := DosCreateDir(Z(N), 0);
End;
{$ELSE}
Const
  HMax = 8;

Var
  HF : Array[0..HMax - 1] Of File;
  HUsed : Array[0..HMax - 1] Of Boolean;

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

Function HReadAt(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  Got := 0;
  BlockRead(HF[H - 5], Buf, N, Got);
  If IOResult <> 0 Then Got := -1;
  HReadAt := Got;
End;

Function HWriteAt(H : LongInt; Var Buf; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  Got := 0;
  BlockWrite(HF[H - 5], Buf, N, Got);
  If IOResult <> 0 Then Got := -1;
  HWriteAt := Got;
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

Procedure HMkDir(N : String);
Begin
  MkDir(N);
  If IOResult <> 0 Then ;
End;
{$ENDIF}

{ ---------------------------------------------------- journal (COM1) }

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

{ ==================================================================== }
{ Terminal : ecran du CoCo (32 x 16 ou 80 x 24) et clavier              }
{ ==================================================================== }

Const
  MaxCols = 80; MaxRows = 25;

Var
  TCols, TRows : LongInt;                 { taille du terminal }
  Scr : Array[0..MaxCols * MaxRows - 1] Of Byte;
  CurX, CurY : LongInt;
  CurOn : Boolean;                        { curseur visible (05h 20h / 21h) }
  RowDirty : Array[0..MaxRows - 1] Of Boolean;
  ScrDirty : Boolean;
  BellReq : Boolean;
  TermOutN : LongInt;                     { caracteres ecrits (Multi-Vue) }
  TermEsc, TermEscN, TermEscX : LongInt;  { 02h X Y et 05h n en cours }
  { transcription (mode /TEST) }
  TrOn : Boolean;
  TrLine : String;
  { file du clavier (codes de l'OS-9) }
  KQ : Array[0..511] Of Byte;
  KQH, KQT : LongInt;

Procedure TermDirtyAll;
Var I : LongInt;
Begin
  For I := 0 To MaxRows - 1 Do RowDirty[I] := True;
  ScrDirty := True;
End;

Procedure TermClear;
Begin
  FillChar(Scr, SizeOf(Scr), 32);
  CurX := 0; CurY := 0;
  TermDirtyAll;
End;

Procedure TermSetSize(C, R : LongInt);
Begin
  TCols := C; TRows := R;
  TermEsc := 0;
  TermClear;
End;

Procedure TermScroll;
Var I : LongInt;
Begin
  Move(Scr[TCols], Scr[0], TCols * (TRows - 1));
  FillChar(Scr[TCols * (TRows - 1)], TCols, 32);
  TermDirtyAll;
End;

Procedure TrFlush;
Begin
  If TrOn Then
  Begin
    ComOut(TrLine);
    TrLine := '';
  End;
End;

Procedure TermLF;
Begin
  If TrOn Then TrFlush;
  Inc(CurY);
  If CurY >= TRows Then
  Begin
    CurY := TRows - 1;
    TermScroll;
  End;
End;

Procedure TermSetCell(X, Y, C : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= TCols) Or (Y >= TRows) Then Exit;
  Scr[Y * TCols + X] := C;
  RowDirty[Y] := True;
  ScrDirty := True;
End;

{ un octet ecrit sur /TERM (codes de commande de l'ecran du CoCo) }
Procedure TermPut(C : LongInt);
Var I : LongInt;
Begin
  C := C And $FF;
  Inc(TermOutN);
  RowDirty[CurY] := True;
  ScrDirty := True;
  If TermEsc = 2 Then
  Begin
    { 02h colonne+20h ligne+20h : position du curseur }
    If TermEscN = 0 Then
    Begin
      TermEscX := C - 32;
      TermEscN := 1;
    End
    Else
    Begin
      TermEsc := 0;
      CurX := MaxL(0, MinL(TCols - 1, TermEscX));
      CurY := MaxL(0, MinL(TRows - 1, C - 32));
      RowDirty[CurY] := True;
    End;
    Exit;
  End;
  If TermEsc = 5 Then
  Begin
    { 05h 20h : curseur cache ; 05h 21h : curseur visible }
    TermEsc := 0;
    CurOn := C <> $20;
    Exit;
  End;
  Case C Of
    $00 : ;
    $01 : Begin CurX := 0; CurY := 0; End;
    $02 : Begin TermEsc := 2; TermEscN := 0; End;
    $03 :
      Begin
        For I := 0 To TCols - 1 Do Scr[CurY * TCols + I] := 32;
        CurX := 0;
      End;
    $04 : For I := CurX To TCols - 1 Do Scr[CurY * TCols + I] := 32;
    $05 : TermEsc := 5;
    $06 : If CurX < TCols - 1 Then Inc(CurX);
    $07 : BellReq := True;
    $08 : If CurX > 0 Then Dec(CurX)
          Else If CurY > 0 Then
          Begin
            Dec(CurY);
            CurX := TCols - 1;
          End;
    $09 : If CurY > 0 Then Dec(CurY);
    $0A : TermLF;
    $0B :
      Begin
        For I := CurY * TCols + CurX To TCols * TRows - 1 Do Scr[I] := 32;
        TermDirtyAll;
      End;
    $0C : TermClear;
    $0D : CurX := 0;
  Else
    If C >= 32 Then
    Begin
      If C = $7F Then C := 32;
      If TrOn Then TrLine := TrLine + Chr(C);
      Scr[CurY * TCols + CurX] := C;
      Inc(CurX);
      If CurX >= TCols Then
      Begin
        CurX := 0;
        TermLF;
      End;
    End;
  End;
  RowDirty[CurY] := True;
End;

Procedure TermStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TermPut(Ord(S[K]));
End;

{ ligne de texte : retour et saut de ligne }
Procedure TermLn(S : String);
Begin
  TermStr(S);
  TermPut(13);
  TermPut(10);
End;

Procedure KeyPut(C : LongInt);
Var N : LongInt;
Begin
  N := (KQT + 1) And 511;
  If N = KQH Then Exit;
  KQ[KQT] := C And $FF;
  KQT := N;
End;

Function KeyCount : LongInt;
Begin
  KeyCount := (KQT - KQH) And 511;
End;

Function KeyGet : LongInt;
Begin
  If KQH = KQT Then
  Begin
    KeyGet := -1;
    Exit;
  End;
  KeyGet := KQ[KQH];
  KQH := (KQH + 1) And 511;
End;

Function KeyPeek : LongInt;
Begin
  If KQH = KQT Then KeyPeek := -1 Else KeyPeek := KQ[KQH];
End;

{ ==================================================================== }
{ Codes d'erreur d'OS-9                                                 }
{ ==================================================================== }

Const
  E_PthFul = 200; E_BPNum = 201; E_BMode = 203; E_BMID = 205; E_DirFul = 206;
  E_MemFul = 207; E_UnkSvc = 208; E_ModBsy = 209; E_EOF = 211; E_NES = 213;
  E_FNA = 214; E_BPNam = 215; E_PNNF = 216; E_SLF = 217; E_CEF = 218;
  E_MNF = 221; E_DelSP = 223; E_IPrcID = 224; E_NoChld = 226; E_ISWI = 227;
  E_PrcAbt = 228; E_PrcFul = 229; E_IForkP = 230; E_KwnMod = 231;
  E_BMCRC = 232; E_NEMod = 234; E_BNam = 235; E_BMHP = 236; E_DNE = 239;
  E_Unit = 240; E_Sect = 241; E_WP = 242; E_Read = 244; E_Write = 245;
  E_NotRdy = 246; E_Full = 248; E_BTyp = 249; E_Share = 253;

{ texte du message d'erreur (printerr) }
Function ErrText(E : LongInt) : String;
Var S : String;
Begin
  Case E Of
    1 : S := 'Process killed';
    2 : S := 'Keyboard abort';
    3 : S := 'Keyboard interrupt';
    200 : S := 'Path table full';
    201 : S := 'Bad path number';
    202 : S := 'Interrupt polling table full';
    203 : S := 'Bad mode';
    204 : S := 'Device table full';
    205 : S := 'Bad module ID';
    206 : S := 'Module directory full';
    207 : S := 'Memory full';
    208 : S := 'Unknown service code';
    209 : S := 'Module busy';
    210 : S := 'Bad page address';
    211 : S := 'End of file';
    213 : S := 'Non-existing segment';
    214 : S := 'File not accessible';
    215 : S := 'Bad pathname';
    216 : S := 'Path name not found';
    217 : S := 'Segment list full';
    218 : S := 'File already exists';
    219 : S := 'Illegal block address';
    221 : S := 'Module not found';
    223 : S := 'Suicide attempt';
    224 : S := 'Illegal process number';
    226 : S := 'No children';
    227 : S := 'Illegal SWI code';
    228 : S := 'Process aborted';
    229 : S := 'Process table full';
    230 : S := 'Illegal parameter area';
    231 : S := 'Known module';
    232 : S := 'Incorrect module CRC';
    233 : S := 'Signal error';
    234 : S := 'Non-existent module';
    235 : S := 'Bad name';
    236 : S := 'Bad module header';
    237 : S := 'RAM full';
    239 : S := 'Directory not empty';
    240 : S := 'Unit error';
    241 : S := 'Sector error';
    242 : S := 'Write protect';
    243 : S := 'CRC error';
    244 : S := 'Read error';
    245 : S := 'Write error';
    246 : S := 'Not ready';
    247 : S := 'Seek error';
    248 : S := 'Media full';
    249 : S := 'Wrong type';
    250 : S := 'Device busy';
    251 : S := 'Disk ID change';
    252 : S := 'Record is locked out';
    253 : S := 'Non-sharable file busy';
    254 : S := 'I/O deadlock';
  Else
    S := '';
  End;
  ErrText := S;
End;

{ ==================================================================== }
{ RBF : images de disques OS-9                                          }
{ ==================================================================== }

{ Une image RBF est une suite de secteurs logiques (LSN) de 256 octets.
  LSN0 decrit le disque (DD.TOT 3 octets : nombre de secteurs, DD.TKS,
  DD.MAP 2 octets : taille de la table d'allocation, DD.BIT : secteurs
  par grappe, DD.DIR 3 octets : descripteur de la racine, DD.OWN, DD.ATT,
  DD.DSK : numero du disque, DD.FMT, DD.SPT, DD.BT/DD.BSZ : amorce,
  DD.DAT : date de creation, DD.NAM : nom, dernier caractere avec le bit
  7). La table d'allocation commence a LSN1 (un bit par grappe, 1 =
  occupee). Chaque fichier a un descripteur (FD) d'un secteur : FD.ATT
  (attributs d s pe pw pr e w r), FD.OWN, FD.DAT (aa mm jj hh mm), FD.LNK,
  FD.SIZ (4 octets), FD.Creat (aa mm jj) et 48 segments (LSN 3 octets,
  nombre de secteurs 2 octets). Un repertoire est un fichier d'entrees de
  32 octets : nom de 29 octets au plus (bit 7 sur le dernier caractere ;
  premier octet nul : entree libre) et LSN du descripteur (3 octets) ;
  les deux premieres entrees sont .. et . }

Const
  NDrv = 4;
  MaxImg = 64 * 1024 * 1024;

Type
  TDrive = Record
    Mounted, RdOnly : Boolean;
    Host : String;
    Img : PBytes;
    Bytes, TotSec, Bit, MapSz, RootFD : LongInt;
    DirtyLo, DirtyHi : LongInt;
    { en-tete d'une image .VDK ("dk", longueur en 2-3) : les secteurs
      commencent apres lui dans le fichier de l'hote }
    HdrLen, ImgSz : LongInt;
  End;

Var
  Drv : Array[0..NDrv - 1] Of TDrive;
  { decalage de l'horloge d'OS-9 par rapport a celle de l'hote (setime),
    en secondes }
  ClkOfs : LongInt;
  IoBuf : Array[0..65535] Of Byte;

Function DB(D, Ofs : LongInt) : LongInt;
Begin
  If (Ofs < 0) Or (Ofs >= Drv[D].Bytes) Then DB := 0
  Else DB := Drv[D].Img^[Ofs];
End;

Procedure DSet(D, Ofs, V : LongInt);
Var L : LongInt;
Begin
  If (Ofs < 0) Or (Ofs >= Drv[D].Bytes) Then Exit;
  Drv[D].Img^[Ofs] := V And $FF;
  L := Ofs Shr 8;
  If (Drv[D].DirtyLo < 0) Or (L < Drv[D].DirtyLo) Then Drv[D].DirtyLo := L;
  If L > Drv[D].DirtyHi Then Drv[D].DirtyHi := L;
End;

Function D16(D, Ofs : LongInt) : LongInt;
Begin
  D16 := (DB(D, Ofs) Shl 8) Or DB(D, Ofs + 1);
End;

Function D24(D, Ofs : LongInt) : LongInt;
Begin
  D24 := (DB(D, Ofs) Shl 16) Or (DB(D, Ofs + 1) Shl 8) Or DB(D, Ofs + 2);
End;

Function D32(D, Ofs : LongInt) : LongInt;
Begin
  D32 := (DB(D, Ofs) Shl 24) Or (DB(D, Ofs + 1) Shl 16) Or (DB(D, Ofs + 2) Shl 8) Or DB(D, Ofs + 3);
End;

Procedure DSet16(D, Ofs, V : LongInt);
Begin
  DSet(D, Ofs, V Shr 8); DSet(D, Ofs + 1, V);
End;

Procedure DSet24(D, Ofs, V : LongInt);
Begin
  DSet(D, Ofs, V Shr 16); DSet(D, Ofs + 1, V Shr 8); DSet(D, Ofs + 2, V);
End;

Procedure DSet32(D, Ofs, V : LongInt);
Begin
  DSet(D, Ofs, V Shr 24); DSet(D, Ofs + 1, V Shr 16); DSet(D, Ofs + 2, V Shr 8); DSet(D, Ofs + 3, V);
End;

{ nom OS-9 (bit 7 sur le dernier caractere) a l'octet Ofs de l'image }
Function DName(D, Ofs, Max : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  For K := 0 To Max - 1 Do
  Begin
    C := DB(D, Ofs + K);
    If C = 0 Then Break;
    S := S + Chr(C And $7F);
    If (C And $80) <> 0 Then Break;
  End;
  DName := S;
End;

{ heure d'OS-9 : celle de l'hote plus le decalage de setime }
Procedure Os9Clock(Var Y, Mo, D, H, Mi, S : LongInt);
Var T, Dm : LongInt;
Const DaysIn : Array[1..12] Of Byte = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
Begin
  HostTime(Y, Mo, D, H, Mi, S);
  If ClkOfs = 0 Then Exit;
  T := ((H * 60 + Mi) * 60 + S) + ClkOfs;
  While T < 0 Do
  Begin
    T := T + 86400;
    Dec(D);
    If D < 1 Then
    Begin
      Dec(Mo);
      If Mo < 1 Then Begin Mo := 12; Dec(Y); End;
      D := DaysIn[Mo];
      If (Mo = 2) And (Y Mod 4 = 0) Then D := 29;
    End;
  End;
  While T >= 86400 Do
  Begin
    T := T - 86400;
    Inc(D);
    Dm := DaysIn[Mo];
    If (Mo = 2) And (Y Mod 4 = 0) Then Dm := 29;
    If D > Dm Then
    Begin
      D := 1;
      Inc(Mo);
      If Mo > 12 Then Begin Mo := 1; Inc(Y); End;
    End;
  End;
  H := T Div 3600; Mi := (T Div 60) Mod 60; S := T Mod 60;
End;

{ numero du jour (depuis le 1er janvier 1900) }
Function DayNum(Y, Mo, D : LongInt) : LongInt;
Const Cum : Array[1..12] Of Word = (0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334);
Var N : LongInt;
Begin
  If (Mo < 1) Or (Mo > 12) Then Mo := 1;
  Y := Y - 1900;
  N := Y * 365 + (Y + 3) Div 4 + Cum[Mo] + D - 1;
  If (Mo > 2) And (((Y + 1900) Mod 4) = 0) Then Inc(N);
  DayNum := N;
End;

{ fixe l'heure d'OS-9 (annee complete) : decalage par rapport a l'hote }
Procedure SetOs9Clock(Y, Mo, D, H, Mi, S : LongInt);
Var Y0, Mo0, D0, H0, Mi0, S0 : LongInt;
Begin
  HostTime(Y0, Mo0, D0, H0, Mi0, S0);
  ClkOfs := (DayNum(Y, Mo, D) - DayNum(Y0, Mo0, D0)) * 86400 + ((H * 60 + Mi) * 60 + S) - ((H0 * 60 + Mi0) * 60 + S0);
End;

{ ecrit les secteurs modifies dans le fichier de l'hote }
Procedure DrvFlush(D : LongInt);
Var H, A, N : LongInt;
Begin
  If Not Drv[D].Mounted Or (Drv[D].DirtyLo < 0) Then Exit;
  If Drv[D].RdOnly Then
  Begin
    Drv[D].DirtyLo := -1; Drv[D].DirtyHi := -1;
    Exit;
  End;
  H := HOpen(Drv[D].Host, 2);
  If H < 0 Then H := HCreate(Drv[D].Host);
  If H >= 0 Then
  Begin
    A := Drv[D].DirtyLo * 256;
    N := (Drv[D].DirtyHi - Drv[D].DirtyLo + 1) * 256;
    If A + N > Drv[D].Bytes Then N := Drv[D].Bytes - A;
    If (HSeek(H, A + Drv[D].HdrLen, 0) = A + Drv[D].HdrLen) And (N > 0) Then
      Dummy := HWriteAt(H, Drv[D].Img^[A], N);
    HClose(H);
  End;
  Drv[D].DirtyLo := -1; Drv[D].DirtyHi := -1;
End;

Procedure FlushAll;
Var D : LongInt;
Begin
  For D := 0 To NDrv - 1 Do DrvFlush(D);
End;

Procedure DrvUnmount(D : LongInt);
Begin
  If Not Drv[D].Mounted Then Exit;
  DrvFlush(D);
  BigFree(Drv[D].Img, Drv[D].ImgSz);
  Drv[D].Img := Nil;
  Drv[D].Mounted := False;
  Drv[D].Host := '';
End;

Procedure DrvReadLsn0(D : LongInt);
Begin
  Drv[D].TotSec := D24(D, 0);
  Drv[D].MapSz := D16(D, 4);
  Drv[D].Bit := D16(D, 6);
  If Drv[D].Bit < 1 Then Drv[D].Bit := 1;
  Drv[D].RootFD := D24(D, 8);
End;

{ monte l'image Path sur le lecteur D ; rend 0 ou un code d'erreur }
Function DrvMount(D : LongInt; Path : String) : LongInt;
Var H, Sz, Rd : LongInt; Ro : Boolean;
Begin
  DrvMount := E_PNNF;
  Ro := False;
  H := HOpen(Path, 2);
  If H < 0 Then
  Begin
    H := HOpen(Path, 0);
    Ro := True;
  End;
  If H < 0 Then Exit;
  Sz := HSeek(H, 0, 2);
  Dummy := HSeek(H, 0, 0);
  If (Sz < 512) Or (Sz > MaxImg) Then
  Begin
    HClose(H);
    DrvMount := E_BTyp;
    Exit;
  End;
  DrvUnmount(D);
  Drv[D].Img := BigMem(Sz + 256);
  If Drv[D].Img = Nil Then
  Begin
    HClose(H);
    DrvMount := E_MemFul;
    Exit;
  End;
  Rd := HReadAt(H, Drv[D].Img^[0], Sz);
  HClose(H);
  Drv[D].ImgSz := Sz + 256;
  Drv[D].HdrLen := 0;
  If (Rd = Sz) And (Sz > 512) And (Drv[D].Img^[0] = Ord('d')) And (Drv[D].Img^[1] = Ord('k')) Then
  Begin
    { image .VDK : on retire l'en-tete (12 octets ou plus) }
    Drv[D].HdrLen := Drv[D].Img^[2] Or (Drv[D].Img^[3] Shl 8);
    If (Drv[D].HdrLen < 12) Or (Drv[D].HdrLen > 256) Then Drv[D].HdrLen := 12;
    Move(Drv[D].Img^[Drv[D].HdrLen], Drv[D].Img^[0], Sz - Drv[D].HdrLen);
    Sz := Sz - Drv[D].HdrLen;
    Rd := Sz;
  End;
  Drv[D].Bytes := Sz;
  Drv[D].Mounted := True;
  Drv[D].RdOnly := Ro;
  Drv[D].Host := Path;
  Drv[D].DirtyLo := -1; Drv[D].DirtyHi := -1;
  DrvReadLsn0(D);
  If (Rd <> Sz) Or (Drv[D].TotSec < 3) Or (Drv[D].RootFD < 1) Or (Drv[D].RootFD * 256 >= Sz) Or
     (Drv[D].MapSz < 1) Or ((DB(D, Drv[D].RootFD * 256) And $80) = 0) Then
  Begin
    { ce n'est pas une image RBF : le lecteur reste demonte }
    Drv[D].Mounted := False;
    BigFree(Drv[D].Img, Drv[D].ImgSz);
    Drv[D].Img := Nil;
    DrvMount := E_BTyp;
    Exit;
  End;
  DrvMount := 0;
End;

{ --------------------------------------------- table d'allocation }

Function MapBit(D, C : LongInt) : Boolean;
Begin
  MapBit := (DB(D, 256 + (C Shr 3)) And ($80 Shr (C And 7))) <> 0;
End;

Procedure MapSetBit(D, C : LongInt; On : Boolean);
Var O, V : LongInt;
Begin
  O := 256 + (C Shr 3);
  V := DB(D, O);
  If On Then V := V Or ($80 Shr (C And 7)) Else V := V And Not ($80 Shr (C And 7));
  DSet(D, O, V);
End;

Function Clusters(D : LongInt) : LongInt;
Begin
  Clusters := MinL(Drv[D].TotSec Div Drv[D].Bit, Drv[D].MapSz * 8);
End;

Function FreeSectors(D : LongInt; Var Largest : LongInt) : LongInt;
Var C, N, Run, F : LongInt;
Begin
  F := 0; Largest := 0; Run := 0;
  N := Clusters(D);
  For C := 0 To N - 1 Do
    If Not MapBit(D, C) Then
    Begin
      Inc(F); Inc(Run);
      If Run > Largest Then Largest := Run;
    End
    Else Run := 0;
  FreeSectors := F * Drv[D].Bit;
  Largest := Largest * Drv[D].Bit;
End;

{ alloue Want secteurs (contigus si possible) : rend le premier LSN et
  le nombre de secteurs obtenus (Got), -1 si le disque est plein }
Function AllocRun(D, Want : LongInt; Var Got : LongInt) : LongInt;
Var C, N, Bc, Best, BestN, Run, Start, K : LongInt;
Begin
  AllocRun := -1; Got := 0;
  Bc := Drv[D].Bit;
  Want := (Want + Bc - 1) Div Bc;
  N := Clusters(D);
  Best := -1; BestN := 0; Run := 0; Start := 0;
  For C := 0 To N - 1 Do
  Begin
    If Not MapBit(D, C) Then
    Begin
      If Run = 0 Then Start := C;
      Inc(Run);
      If Run > BestN Then
      Begin
        Best := Start; BestN := Run;
      End;
      If Run >= Want Then Break;
    End
    Else Run := 0;
  End;
  If Best < 0 Then Exit;
  If BestN > Want Then BestN := Want;
  For K := Best To Best + BestN - 1 Do MapSetBit(D, K, True);
  Got := BestN * Bc;
  AllocRun := Best * Bc;
End;

Procedure FreeRun(D, Lsn, N : LongInt);
Var C : LongInt;
Begin
  If N <= 0 Then Exit;
  For C := Lsn Div Drv[D].Bit To (Lsn + N - 1) Div Drv[D].Bit Do MapSetBit(D, C, False);
End;

{ ------------------------------------------ descripteurs de fichier }

Function FdAtt(D, Fd : LongInt) : LongInt;
Begin
  FdAtt := DB(D, Fd * 256);
End;

Function FdSize(D, Fd : LongInt) : LongInt;
Begin
  FdSize := D32(D, Fd * 256 + 9);
End;

Function IsDirFd(D, Fd : LongInt) : Boolean;
Begin
  IsDirFd := (FdAtt(D, Fd) And $80) <> 0;
End;

{ capacite allouee (octets) }
Function FdCap(D, Fd : LongInt) : LongInt;
Var K, N, C : LongInt;
Begin
  N := 0;
  For K := 0 To 47 Do
  Begin
    C := D16(D, Fd * 256 + $10 + K * 5 + 3);
    If C = 0 Then Break;
    N := N + C;
  End;
  FdCap := N * 256;
End;

{ LSN du secteur qui contient l'octet Pos du fichier, -1 au-dela }
Function FileLsn(D, Fd, Pos : LongInt) : LongInt;
Var K, L, C, S : LongInt;
Begin
  FileLsn := -1;
  S := Pos Shr 8;
  For K := 0 To 47 Do
  Begin
    L := D24(D, Fd * 256 + $10 + K * 5);
    C := D16(D, Fd * 256 + $10 + K * 5 + 3);
    If C = 0 Then Exit;
    If S < C Then
    Begin
      FileLsn := L + S;
      Exit;
    End;
    S := S - C;
  End;
End;

Procedure FdStamp(D, Fd : LongInt);
Var Y, Mo, Dd, H, Mi, S : LongInt;
Begin
  Os9Clock(Y, Mo, Dd, H, Mi, S);
  DSet(D, Fd * 256 + 3, Y - 1900); DSet(D, Fd * 256 + 4, Mo); DSet(D, Fd * 256 + 5, Dd);
  DSet(D, Fd * 256 + 6, H); DSet(D, Fd * 256 + 7, Mi);
End;

{ agrandit l'espace alloue au fichier jusqu'a NewSize octets }
Function FdExtend(D, Fd, NewSize : LongInt) : LongInt;
Var Cap, Need, K, L, C, Last, Lsn, Got, Z : LongInt;
Begin
  FdExtend := 0;
  Cap := FdCap(D, Fd);
  While Cap < NewSize Do
  Begin
    Need := (NewSize - Cap + 255) Div 256;
    { dernier segment }
    Last := -1;
    For K := 0 To 47 Do
    Begin
      If D16(D, Fd * 256 + $10 + K * 5 + 3) = 0 Then Break;
      Last := K;
    End;
    { essaie de prolonger le dernier segment }
    If Last >= 0 Then
    Begin
      L := D24(D, Fd * 256 + $10 + Last * 5);
      C := D16(D, Fd * 256 + $10 + Last * 5 + 3);
      If ((L + C) Mod Drv[D].Bit = 0) And ((L + C) Div Drv[D].Bit < Clusters(D)) And
         Not MapBit(D, (L + C) Div Drv[D].Bit) And (C + Drv[D].Bit < $10000) Then
      Begin
        For Z := 0 To Drv[D].Bit * 256 - 1 Do DSet(D, (L + C) * 256 + Z, 0);
        MapSetBit(D, (L + C) Div Drv[D].Bit, True);
        DSet16(D, Fd * 256 + $10 + Last * 5 + 3, C + Drv[D].Bit);
        Cap := Cap + Drv[D].Bit * 256;
        Continue;
      End;
    End;
    If Last >= 47 Then
    Begin
      FdExtend := E_SLF;
      Exit;
    End;
    Lsn := AllocRun(D, MinL(Need, $FF00), Got);
    If Lsn < 0 Then
    Begin
      FdExtend := E_Full;
      Exit;
    End;
    For Z := 0 To Got * 256 - 1 Do DSet(D, Lsn * 256 + Z, 0);
    DSet24(D, Fd * 256 + $10 + (Last + 1) * 5, Lsn);
    DSet16(D, Fd * 256 + $10 + (Last + 1) * 5 + 3, Got);
    Cap := Cap + Got * 256;
  End;
End;

{ libere tout l'espace du fichier (segments) }
Procedure FdFreeAll(D, Fd : LongInt);
Var K, L, C : LongInt;
Begin
  For K := 0 To 47 Do
  Begin
    L := D24(D, Fd * 256 + $10 + K * 5);
    C := D16(D, Fd * 256 + $10 + K * 5 + 3);
    If C = 0 Then Break;
    FreeRun(D, L, C);
    DSet24(D, Fd * 256 + $10 + K * 5, 0);
    DSet16(D, Fd * 256 + $10 + K * 5 + 3, 0);
  End;
End;

{ lit Count octets du fichier a partir de Pos vers l'adresse Dst de
  l'hote ; rend le nombre d'octets lus }
Function FileRead(D, Fd, Pos, Count, Dst : LongInt) : LongInt;
Var Sz, N, L, Off, Chunk : LongInt;
Begin
  Sz := FdSize(D, Fd);
  If Pos + Count > Sz Then Count := Sz - Pos;
  If Count < 0 Then Count := 0;
  N := 0;
  While N < Count Do
  Begin
    L := FileLsn(D, Fd, Pos + N);
    If L < 0 Then Break;
    Off := (Pos + N) And 255;
    Chunk := MinL(256 - Off, Count - N);
    If L * 256 + Off + Chunk > Drv[D].Bytes Then Break;
    Move(Drv[D].Img^[L * 256 + Off], Pointer(Dst + N)^, Chunk);
    N := N + Chunk;
  End;
  FileRead := N;
End;

{ ecrit Count octets de l'adresse Src de l'hote dans le fichier a Pos }
Function FileWrite(D, Fd, Pos, Count, Src : LongInt) : LongInt;
Var N, L, Off, Chunk, E, K : LongInt;
Begin
  FileWrite := 0;
  If Drv[D].RdOnly Then
  Begin
    FileWrite := E_WP;
    Exit;
  End;
  If Count <= 0 Then Exit;
  E := FdExtend(D, Fd, Pos + Count);
  If E <> 0 Then
  Begin
    FileWrite := E;
    Exit;
  End;
  N := 0;
  While N < Count Do
  Begin
    L := FileLsn(D, Fd, Pos + N);
    If L < 0 Then Break;
    Off := (Pos + N) And 255;
    Chunk := MinL(256 - Off, Count - N);
    For K := 0 To Chunk - 1 Do DSet(D, L * 256 + Off + K, PeekB(Src + N + K));
    N := N + Chunk;
  End;
  If Pos + Count > FdSize(D, Fd) Then DSet32(D, Fd * 256 + 9, Pos + Count);
  FdStamp(D, Fd);
End;

{ ------------------------------------------------------ repertoires }

{ compare deux noms d'OS-9 (sans tenir compte de la casse) }
Function NameEq(A, B : String) : Boolean;
Begin
  NameEq := UpStr(A) = UpStr(B);
End;

{ cherche Name dans le repertoire DirFd : rend le LSN du descripteur (ou
  -1) et la position de l'entree }
Function DirFind(D, DirFd : LongInt; Name : String; Var EntPos : LongInt) : LongInt;
Var Sz, P, L, Fb : LongInt; E : Array[0..31] Of Byte; N : String; K : LongInt;
Begin
  DirFind := -1; EntPos := -1;
  Sz := FdSize(D, DirFd);
  P := 0;
  While P + 32 <= Sz Do
  Begin
    If FileRead(D, DirFd, P, 32, LongInt(@E)) < 32 Then Exit;
    Fb := E[0];
    If Fb <> 0 Then
    Begin
      N := '';
      For K := 0 To 28 Do
      Begin
        If E[K] = 0 Then Break;
        N := N + Chr(E[K] And $7F);
        If (E[K] And $80) <> 0 Then Break;
      End;
      If NameEq(N, Name) Then
      Begin
        L := (LongInt(E[29]) Shl 16) Or (LongInt(E[30]) Shl 8) Or E[31];
        DirFind := L; EntPos := P;
        Exit;
      End;
    End;
    P := P + 32;
  End;
End;

{ entree numero I (0, 1...) du repertoire : nom et LSN ; False a la fin }
Function DirEntry(D, DirFd, I : LongInt; Var Name : String; Var Lsn : LongInt) : Boolean;
Var E : Array[0..31] Of Byte; K : LongInt;
Begin
  DirEntry := False;
  Name := ''; Lsn := 0;
  If (I + 1) * 32 > FdSize(D, DirFd) Then Exit;
  If FileRead(D, DirFd, I * 32, 32, LongInt(@E)) < 32 Then Exit;
  DirEntry := True;
  If E[0] = 0 Then Exit;
  For K := 0 To 28 Do
  Begin
    If E[K] = 0 Then Break;
    Name := Name + Chr(E[K] And $7F);
    If (E[K] And $80) <> 0 Then Break;
  End;
  Lsn := (LongInt(E[29]) Shl 16) Or (LongInt(E[30]) Shl 8) Or E[31];
End;

Function DirAdd(D, DirFd : LongInt; Name : String; Fd : LongInt) : LongInt;
Var Sz, P, K : LongInt; E : Array[0..31] Of Byte;
Begin
  Sz := FdSize(D, DirFd);
  P := 0;
  While P + 32 <= Sz Do
  Begin
    If FileRead(D, DirFd, P, 1, LongInt(@E)) < 1 Then Break;
    If E[0] = 0 Then Break;
    P := P + 32;
  End;
  FillChar(E, SizeOf(E), 0);
  For K := 1 To MinL(Length(Name), 29) Do E[K - 1] := Ord(Name[K]);
  K := MinL(Length(Name), 29);
  E[K - 1] := E[K - 1] Or $80;
  E[29] := (Fd Shr 16) And 255; E[30] := (Fd Shr 8) And 255; E[31] := Fd And 255;
  DirAdd := FileWrite(D, DirFd, P, 32, LongInt(@E));
End;

Function DirIsEmpty(D, DirFd : LongInt) : Boolean;
Var I, L : LongInt; N : String;
Begin
  DirIsEmpty := True;
  I := 0;
  While DirEntry(D, DirFd, I, N, L) Do
  Begin
    If (N <> '') And (N <> '.') And (N <> '..') Then
    Begin
      DirIsEmpty := False;
      Exit;
    End;
    Inc(I);
  End;
End;

{ nom valide pour OS-9 : lettres, chiffres, . _ $ (29 caracteres) }
Function GoodName(N : String) : Boolean;
Var K : LongInt; C : Char;
Begin
  GoodName := False;
  If (N = '') Or (Length(N) > 29) Then Exit;
  For K := 1 To Length(N) Do
  Begin
    C := N[K];
    If Not (((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
            (C = '.') Or (C = '_') Or (C = '$')) Then Exit;
  End;
  GoodName := True;
End;

{ cree un fichier (Att) ou un repertoire (Att avec le bit 7) dans DirFd ;
  rend le LSN du descripteur ou -(code d'erreur) }
Function DirCreate(D, DirFd : LongInt; Name : String; Att : LongInt) : LongInt;
Var Fd, Got, E, Y, Mo, Dd, H, Mi, S : LongInt; En : Array[0..63] Of Byte;
Begin
  If Drv[D].RdOnly Then
  Begin
    DirCreate := -E_WP;
    Exit;
  End;
  Fd := AllocRun(D, 1, Got);
  If Fd < 0 Then
  Begin
    DirCreate := -E_Full;
    Exit;
  End;
  If Got > 1 Then FreeRun(D, Fd + 1, Got - 1);
  For E := 0 To 255 Do DSet(D, Fd * 256 + E, 0);
  DSet(D, Fd * 256, Att);
  Os9Clock(Y, Mo, Dd, H, Mi, S);
  FdStamp(D, Fd);
  DSet(D, Fd * 256 + 8, 1);
  DSet(D, Fd * 256 + $0D, Y - 1900); DSet(D, Fd * 256 + $0E, Mo); DSet(D, Fd * 256 + $0F, Dd);
  If (Att And $80) <> 0 Then
  Begin
    FillChar(En, SizeOf(En), 0);
    En[0] := $2E; En[1] := $AE;
    En[29] := (DirFd Shr 16) And 255; En[30] := (DirFd Shr 8) And 255; En[31] := DirFd And 255;
    En[32] := $AE;
    En[61] := (Fd Shr 16) And 255; En[62] := (Fd Shr 8) And 255; En[63] := Fd And 255;
    E := FileWrite(D, Fd, 0, 64, LongInt(@En));
    If E <> 0 Then
    Begin
      FreeRun(D, Fd, 1);
      DirCreate := -E;
      Exit;
    End;
  End;
  E := DirAdd(D, DirFd, Name, Fd);
  If E <> 0 Then
  Begin
    FdFreeAll(D, Fd);
    FreeRun(D, Fd, 1);
    DirCreate := -E;
    Exit;
  End;
  DirCreate := Fd;
End;

{ supprime l'entree EntPos de DirFd et libere le fichier Fd }
Function DirDelete(D, DirFd, EntPos, Fd : LongInt) : LongInt;
Begin
  If Drv[D].RdOnly Then
  Begin
    DirDelete := E_WP;
    Exit;
  End;
  FdFreeAll(D, Fd);
  FreeRun(D, Fd, 1);
  { OS-9 met a zero le premier octet du nom }
  DSet(D, FileLsn(D, DirFd, EntPos) * 256 + (EntPos And 255), 0);
  DirDelete := 0;
End;

{ cree une image vide formatee de N secteurs (18 par piste) }
Function DrvFormat(D, N : LongInt; Nam, Host : String) : LongInt;
Var Map, MapSec, Root, K, Y, Mo, Dd, H, Mi, S : LongInt; En : Array[0..63] Of Byte;
Begin
  DrvUnmount(D);
  Drv[D].Img := BigMem(N * 256 + 256);
  If Drv[D].Img = Nil Then
  Begin
    DrvFormat := E_MemFul;
    Exit;
  End;
  Drv[D].Bytes := N * 256;
  Drv[D].ImgSz := N * 256 + 256;
  Drv[D].HdrLen := 0;
  Drv[D].Mounted := True;
  Drv[D].RdOnly := False;
  Drv[D].Host := Host;
  Drv[D].DirtyLo := -1; Drv[D].DirtyHi := -1;
  Map := (N + 7) Div 8;
  MapSec := (Map + 255) Div 256;
  Root := 1 + MapSec;
  Os9Clock(Y, Mo, Dd, H, Mi, S);
  DSet24(D, 0, N);
  DSet(D, 3, 18);
  DSet16(D, 4, Map);
  DSet16(D, 6, 1);
  DSet24(D, 8, Root);
  DSet16(D, $0B, 0);
  DSet(D, $0D, $FF);
  DSet16(D, $0E, (NowMs And $7FFF) Or 1);
  DSet(D, $10, 1);
  DSet16(D, $11, 18);
  DSet(D, $1A, Y - 1900); DSet(D, $1B, Mo); DSet(D, $1C, Dd); DSet(D, $1D, H); DSet(D, $1E, Mi);
  For K := 1 To MinL(Length(Nam), 31) Do DSet(D, $1E + K, Ord(Nam[K]));
  DSet(D, $1E + MinL(Length(Nam), 31), Ord(Nam[MinL(Length(Nam), 31)]) Or $80);
  DrvReadLsn0(D);
  { secteurs au-dela du disque : occupes dans la table }
  For K := 0 To Map * 8 - 1 Do MapSetBit(D, K, (K <= Root + 1) Or (K >= N));
  { racine : descripteur en Root, donnees en Root + 1 }
  DSet(D, Root * 256, $BF);
  DSet(D, Root * 256 + 3, Y - 1900); DSet(D, Root * 256 + 4, Mo); DSet(D, Root * 256 + 5, Dd);
  DSet(D, Root * 256 + 6, H); DSet(D, Root * 256 + 7, Mi);
  DSet(D, Root * 256 + 8, 1);
  DSet32(D, Root * 256 + 9, 64);
  DSet(D, Root * 256 + $0D, Y - 1900); DSet(D, Root * 256 + $0E, Mo); DSet(D, Root * 256 + $0F, Dd);
  DSet24(D, Root * 256 + $10, Root + 1);
  DSet16(D, Root * 256 + $13, 1);
  FillChar(En, SizeOf(En), 0);
  En[0] := $2E; En[1] := $AE; En[31] := Root;
  En[32] := $AE; En[63] := Root;
  For K := 0 To 63 Do DSet(D, (Root + 1) * 256 + K, En[K]);
  Drv[D].DirtyLo := 0; Drv[D].DirtyHi := N - 1;
  DrvFormat := 0;
End;

{ ==================================================================== }
{ Le processeur 68B09E (jeu d'instructions du 6809)                      }
{ ==================================================================== }

{ Repris de M6809_* de DEVENV.PAS (DEV-COOLS) et complete : toutes les
  instructions des pages 1, 2 (10h) et 3 (11h), alias non documentes
  01h/02h/05h/0Bh, drapeaux H (demi-retenue) et V exacts, DAA, CWAI,
  SYNC, modes indexes indirects [ ] et TFR/EXG entre registres de tailles
  differentes (comme le 6809 : 8 -> 16 bits met FFh en poids fort).
  Drapeaux de CC : E=80h F=40h H=20h I=10h N=08h Z=04h V=02h C=01h.
  SWI2 (10h 3Fh) suivi d'un octet est l'appel au systeme d'OS-9 : il est
  execute par l'hote (Os9Call). }

Const
  CF_C = 1; CF_V = 2; CF_Z = 4; CF_N = 8; CF_I = $10; CF_H = $20; CF_F = $40; CF_E = $80;

Var
  M9 : Array[0..65535] Of Byte;
  RA, RB, RDP, RCC, RX, RY, RU, RS, RPC : LongInt;
  CpuStop : Boolean;              { fin de la tranche (appel bloquant...) }
  CpuIllegal : LongInt;           { opcode illegal rencontre (-1 sinon) }
  OpPc : LongInt;                 { adresse de l'instruction en cours }

Procedure Os9Call(Code : LongInt); Forward;
Procedure CpuSwi(N : LongInt); Forward;

Function RdM(A : LongInt) : LongInt;
Begin
  RdM := M9[A And $FFFF];
End;

Procedure WrM(A, V : LongInt);
Begin
  M9[A And $FFFF] := V And $FF;
End;

Function Rd16(A : LongInt) : LongInt;
Begin
  Rd16 := (LongInt(M9[A And $FFFF]) Shl 8) Or M9[(A + 1) And $FFFF];
End;

Procedure Wr16(A, V : LongInt);
Begin
  M9[A And $FFFF] := (V Shr 8) And $FF;
  M9[(A + 1) And $FFFF] := V And $FF;
End;

Function Fetch : LongInt;
Begin
  Fetch := M9[RPC];
  RPC := (RPC + 1) And $FFFF;
End;

Function Fetch16 : LongInt;
Var H : LongInt;
Begin
  H := M9[RPC];
  RPC := (RPC + 1) And $FFFF;
  Fetch16 := (H Shl 8) Or M9[RPC];
  RPC := (RPC + 1) And $FFFF;
End;

Function GetD : LongInt;
Begin
  GetD := (RA Shl 8) Or RB;
End;

Procedure SetD(V : LongInt);
Begin
  RA := (V Shr 8) And $FF;
  RB := V And $FF;
End;

Function S8(V : LongInt) : LongInt;
Begin
  V := V And $FF;
  If V >= $80 Then V := V - $100;
  S8 := V;
End;

Procedure NZ8(V : LongInt);
Begin
  RCC := RCC And Not (CF_N Or CF_Z);
  If (V And $FF) = 0 Then RCC := RCC Or CF_Z;
  If (V And $80) <> 0 Then RCC := RCC Or CF_N;
End;

Procedure NZ16(V : LongInt);
Begin
  RCC := RCC And Not (CF_N Or CF_Z);
  If (V And $FFFF) = 0 Then RCC := RCC Or CF_Z;
  If (V And $8000) <> 0 Then RCC := RCC Or CF_N;
End;

{ chargement / rangement : N Z, V = 0 }
Procedure LdFlags8(V : LongInt);
Begin
  NZ8(V);
  RCC := RCC And Not CF_V;
End;

Procedure LdFlags16(V : LongInt);
Begin
  NZ16(V);
  RCC := RCC And Not CF_V;
End;

Procedure PushS(V : LongInt);
Begin
  RS := (RS - 1) And $FFFF;
  M9[RS] := V And $FF;
End;

Function PullS : LongInt;
Begin
  PullS := M9[RS];
  RS := (RS + 1) And $FFFF;
End;

Procedure PushS16(V : LongInt);
Begin
  PushS(V);
  PushS(V Shr 8);
End;

Function PullS16 : LongInt;
Var H : LongInt;
Begin
  H := PullS;
  PullS16 := (H Shl 8) Or PullS;
End;

Procedure PushU(V : LongInt);
Begin
  RU := (RU - 1) And $FFFF;
  M9[RU] := V And $FF;
End;

Function PullU : LongInt;
Begin
  PullU := M9[RU];
  RU := (RU + 1) And $FFFF;
End;

Procedure PushU16(V : LongInt);
Begin
  PushU(V);
  PushU(V Shr 8);
End;

Function PullU16 : LongInt;
Var H : LongInt;
Begin
  H := PullU;
  PullU16 := (H Shl 8) Or PullU;
End;

{ empile tout l'etat (E = 1), comme SWI et les interruptions }
Procedure PushAll;
Begin
  RCC := RCC Or CF_E;
  PushS16(RPC); PushS16(RU); PushS16(RY); PushS16(RX);
  PushS(RDP); PushS(RB); PushS(RA); PushS(RCC);
End;

Function IdxReg(N : LongInt) : LongInt;
Begin
  Case N Of
    0 : IdxReg := RX;
    1 : IdxReg := RY;
    2 : IdxReg := RU;
  Else
    IdxReg := RS;
  End;
End;

Procedure SetIdxReg(N, V : LongInt);
Begin
  V := V And $FFFF;
  Case N Of
    0 : RX := V;
    1 : RY := V;
    2 : RU := V;
  Else
    RS := V;
  End;
End;

{ adresse effective en mode indexe (octet de post-code) }
Function EaIdx : LongInt;
Var Pb, R, Ea, V : LongInt;
Begin
  Pb := Fetch;
  R := (Pb Shr 5) And 3;
  If (Pb And $80) = 0 Then
  Begin
    V := Pb And $1F;
    If V >= $10 Then V := V - $20;
    EaIdx := (IdxReg(R) + V) And $FFFF;
    Exit;
  End;
  Case Pb And $0F Of
    $0 : Begin Ea := IdxReg(R); SetIdxReg(R, Ea + 1); End;
    $1 : Begin Ea := IdxReg(R); SetIdxReg(R, Ea + 2); End;
    $2 : Begin SetIdxReg(R, IdxReg(R) - 1); Ea := IdxReg(R); End;
    $3 : Begin SetIdxReg(R, IdxReg(R) - 2); Ea := IdxReg(R); End;
    $4 : Ea := IdxReg(R);
    $5 : Ea := IdxReg(R) + S8(RB);
    $6 : Ea := IdxReg(R) + S8(RA);
    $8 : Begin V := S8(Fetch); Ea := IdxReg(R) + V; End;
    $9 : Begin V := Fetch16; Ea := IdxReg(R) + V; End;
    $B : Ea := IdxReg(R) + GetD;
    $C : Begin V := S8(Fetch); Ea := RPC + V; End;
    $D : Begin V := Fetch16; Ea := RPC + V; End;
    $F : Ea := Fetch16;
  Else
    Ea := IdxReg(R);
  End;
  Ea := Ea And $FFFF;
  If (Pb And $10) <> 0 Then Ea := Rd16(Ea);
  EaIdx := Ea;
End;

Function EaDir : LongInt;
Begin
  EaDir := (RDP Shl 8) Or Fetch;
End;

{ adresse effective selon le mode (1 direct, 2 indexe, 3 etendu) }
Function EaMode(M : LongInt) : LongInt;
Begin
  Case M Of
    1 : EaMode := EaDir;
    2 : EaMode := EaIdx;
  Else
    EaMode := Fetch16;
  End;
End;

{ -------------------------------------------------- UAL 8 et 16 bits }

Function Add8(A, B, C : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := A + B + C;
  RCC := RCC And Not (CF_H Or CF_N Or CF_Z Or CF_V Or CF_C);
  If ((A Xor B Xor R) And $10) <> 0 Then RCC := RCC Or CF_H;
  If ((A Xor R) And (B Xor R) And $80) <> 0 Then RCC := RCC Or CF_V;
  If R > $FF Then RCC := RCC Or CF_C;
  R := R And $FF;
  NZ8(R);
  Add8 := R;
End;

Function Sub8(A, B, C : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := A - B - C;
  RCC := RCC And Not (CF_N Or CF_Z Or CF_V Or CF_C);
  If ((A Xor B) And (A Xor R) And $80) <> 0 Then RCC := RCC Or CF_V;
  If R < 0 Then RCC := RCC Or CF_C;
  R := R And $FF;
  NZ8(R);
  Sub8 := R;
End;

Function Add16(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := A + B;
  RCC := RCC And Not (CF_N Or CF_Z Or CF_V Or CF_C);
  If ((A Xor R) And (B Xor R) And $8000) <> 0 Then RCC := RCC Or CF_V;
  If R > $FFFF Then RCC := RCC Or CF_C;
  R := R And $FFFF;
  NZ16(R);
  Add16 := R;
End;

Function Sub16(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := A - B;
  RCC := RCC And Not (CF_N Or CF_Z Or CF_V Or CF_C);
  If ((A Xor B) And (A Xor R) And $8000) <> 0 Then RCC := RCC Or CF_V;
  If R < 0 Then RCC := RCC Or CF_C;
  R := R And $FFFF;
  NZ16(R);
  Sub16 := R;
End;

Function CarryIn : LongInt;
Begin
  CarryIn := RCC And CF_C;
End;

{ operations sur un octet : NEG COM LSR ROR ASR ASL ROL DEC INC TST CLR }
Function MemOp(Sub, V : LongInt) : LongInt;
Var R, Ci : LongInt;
Begin
  R := V;
  Ci := RCC And CF_C;
  Case Sub Of
    $0, $1, $2 :
      Begin
        R := (-V) And $FF;
        RCC := RCC And Not (CF_V Or CF_C);
        If V = $80 Then RCC := RCC Or CF_V;
        If V <> 0 Then RCC := RCC Or CF_C;
        NZ8(R);
      End;
    $3 :
      Begin
        R := V Xor $FF;
        RCC := (RCC And Not CF_V) Or CF_C;
        NZ8(R);
      End;
    $4, $5 :
      Begin
        RCC := RCC And Not CF_C;
        If (V And 1) <> 0 Then RCC := RCC Or CF_C;
        R := V Shr 1;
        NZ8(R);
      End;
    $6 :
      Begin
        RCC := RCC And Not CF_C;
        If (V And 1) <> 0 Then RCC := RCC Or CF_C;
        R := (V Shr 1) Or (Ci Shl 7);
        NZ8(R);
      End;
    $7 :
      Begin
        RCC := RCC And Not CF_C;
        If (V And 1) <> 0 Then RCC := RCC Or CF_C;
        R := (V Shr 1) Or (V And $80);
        NZ8(R);
      End;
    $8 :
      Begin
        RCC := RCC And Not (CF_C Or CF_V);
        If (V And $80) <> 0 Then RCC := RCC Or CF_C;
        If ((V Xor (V Shl 1)) And $80) <> 0 Then RCC := RCC Or CF_V;
        R := (V Shl 1) And $FF;
        NZ8(R);
      End;
    $9 :
      Begin
        RCC := RCC And Not (CF_C Or CF_V);
        If (V And $80) <> 0 Then RCC := RCC Or CF_C;
        If ((V Xor (V Shl 1)) And $80) <> 0 Then RCC := RCC Or CF_V;
        R := ((V Shl 1) Or Ci) And $FF;
        NZ8(R);
      End;
    $A, $B :
      Begin
        R := (V - 1) And $FF;
        RCC := RCC And Not CF_V;
        If V = $80 Then RCC := RCC Or CF_V;
        NZ8(R);
      End;
    $C :
      Begin
        R := (V + 1) And $FF;
        RCC := RCC And Not CF_V;
        If V = $7F Then RCC := RCC Or CF_V;
        NZ8(R);
      End;
    $D :
      Begin
        RCC := RCC And Not CF_V;
        NZ8(V);
      End;
    $F :
      Begin
        R := 0;
        RCC := (RCC And Not (CF_N Or CF_V Or CF_C)) Or CF_Z;
      End;
  End;
  MemOp := R;
End;

Function BranchOk(N : LongInt) : Boolean;
Var Nf, Zf, Vf, Cf : Boolean;
Begin
  Nf := (RCC And CF_N) <> 0;
  Zf := (RCC And CF_Z) <> 0;
  Vf := (RCC And CF_V) <> 0;
  Cf := (RCC And CF_C) <> 0;
  Case N And 15 Of
    $0 : BranchOk := True;
    $1 : BranchOk := False;
    $2 : BranchOk := Not (Cf Or Zf);
    $3 : BranchOk := Cf Or Zf;
    $4 : BranchOk := Not Cf;
    $5 : BranchOk := Cf;
    $6 : BranchOk := Not Zf;
    $7 : BranchOk := Zf;
    $8 : BranchOk := Not Vf;
    $9 : BranchOk := Vf;
    $A : BranchOk := Not Nf;
    $B : BranchOk := Nf;
    $C : BranchOk := Nf = Vf;
    $D : BranchOk := Nf <> Vf;
    $E : BranchOk := (Not Zf) And (Nf = Vf);
  Else
    BranchOk := Zf Or (Nf <> Vf);
  End;
End;

{ registres de TFR/EXG : 0 D, 1 X, 2 Y, 3 U, 4 S, 5 PC, 8 A, 9 B, A CC, B DP }
Function RegGet(N : LongInt) : LongInt;
Begin
  Case N Of
    0 : RegGet := GetD;
    1 : RegGet := RX;
    2 : RegGet := RY;
    3 : RegGet := RU;
    4 : RegGet := RS;
    5 : RegGet := RPC;
    8 : RegGet := RA Or $FF00;
    9 : RegGet := RB Or $FF00;
    10 : RegGet := RCC Or $FF00;
    11 : RegGet := RDP Or $FF00;
  Else
    RegGet := $FFFF;
  End;
End;

Procedure RegPut(N, V : LongInt);
Begin
  Case N Of
    0 : SetD(V And $FFFF);
    1 : RX := V And $FFFF;
    2 : RY := V And $FFFF;
    3 : RU := V And $FFFF;
    4 : RS := V And $FFFF;
    5 : RPC := V And $FFFF;
    8 : RA := V And $FF;
    9 : RB := V And $FF;
    10 : RCC := V And $FF;
    11 : RDP := V And $FF;
  End;
End;

Procedure DoDaa;
Var Cf, Lo, Hi, Corr, R : LongInt;
Begin
  Corr := 0;
  Cf := RCC And CF_C;
  Lo := RA And $0F; Hi := RA Shr 4;
  If ((RCC And CF_H) <> 0) Or (Lo > 9) Then Corr := Corr Or $06;
  If (Cf <> 0) Or (Hi > 9) Or ((Hi > 8) And (Lo > 9)) Then Corr := Corr Or $60;
  R := RA + Corr;
  RCC := RCC And Not (CF_N Or CF_Z Or CF_V);
  If (R > $FF) Or (Cf <> 0) Then RCC := RCC Or CF_C;
  RA := R And $FF;
  NZ8(RA);
End;

Procedure Illegal;
Begin
  CpuIllegal := M9[OpPc];
  CpuStop := True;
End;

{ pages 2 (10h) et 3 (11h) }
Procedure StepPage(Pg : LongInt);
Var Op, Md, Ea, V, Rg : LongInt;
Begin
  Op := Fetch;
  If (Pg = 2) And (Op >= $21) And (Op <= $2F) Then
  Begin
    V := Fetch16;
    If BranchOk(Op) Then RPC := (RPC + V) And $FFFF;
    Exit;
  End;
  If Op = $3F Then
  Begin
    If Pg = 2 Then Os9Call(Fetch) Else CpuSwi(3);
    Exit;
  End;
  If Op < $80 Then
  Begin
    Illegal;
    Exit;
  End;
  Md := (Op Shr 4) And 3;
  Rg := Op And $CF;
  If Pg = 3 Then
  Begin
    { CMPU (83) et CMPS (8C) }
    If (Op And $CF) = $83 Then Rg := 1 Else If (Op And $CF) = $8C Then Rg := 2 Else Rg := 0;
    If (Rg = 0) Or (Op >= $C0) Then
    Begin
      Illegal;
      Exit;
    End;
    If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md));
    If Rg = 1 Then Dummy := Sub16(RU, V) Else Dummy := Sub16(RS, V);
    Exit;
  End;
  Case Rg Of
    $83 : Begin If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md)); Dummy := Sub16(GetD, V); End;
    $8C : Begin If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md)); Dummy := Sub16(RY, V); End;
    $8E : Begin If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md)); RY := V; LdFlags16(V); End;
    $8F : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); Wr16(Ea, RY); LdFlags16(RY); End;
    $CE : Begin If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md)); RS := V; LdFlags16(V); End;
    $CF : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); Wr16(Ea, RS); LdFlags16(RS); End;
  Else
    Illegal;
  End;
End;

{ une instruction }
Procedure CpuStep;
Var Op, Hi, Lo, Md, Ea, V, W, R, K : LongInt;
Begin
  OpPc := RPC;
  Op := Fetch;
  Hi := Op Shr 4; Lo := Op And 15;
  Case Hi Of
    $0, $6, $7 :
      Begin
        If Hi = 0 Then Ea := EaDir Else If Hi = 6 Then Ea := EaIdx Else Ea := Fetch16;
        If Lo = $E Then RPC := Ea
        Else
        Begin
          V := MemOp(Lo, M9[Ea]);
          If Lo <> $D Then M9[Ea] := V;
        End;
      End;
    $4 : If Lo = $E Then Illegal Else RA := MemOp(Lo, RA);
    $5 : If Lo = $E Then Illegal Else RB := MemOp(Lo, RB);
    $1 :
      Case Lo Of
        $0 : StepPage(2);
        $1 : StepPage(3);
        $2 : ;                                        { NOP }
        $3 : ;                                        { SYNC }
        $6 : Begin V := Fetch16; RPC := (RPC + V) And $FFFF; End;
        $7 : Begin V := Fetch16; PushS16(RPC); RPC := (RPC + V) And $FFFF; End;
        $9 : DoDaa;
        $A : RCC := RCC Or Fetch;
        $C : RCC := RCC And Fetch;
        $D :
          Begin
            If (RB And $80) <> 0 Then RA := $FF Else RA := 0;
            NZ16(GetD);
            RCC := RCC And Not CF_V;
          End;
        $E :
          Begin
            V := Fetch;
            W := RegGet(V Shr 4);
            R := RegGet(V And 15);
            RegPut(V Shr 4, R);
            RegPut(V And 15, W);
          End;
        $F :
          Begin
            V := Fetch;
            RegPut(V And 15, RegGet(V Shr 4));
          End;
      Else
        Illegal;
      End;
    $2 :
      Begin
        V := S8(Fetch);
        If BranchOk(Lo) Then RPC := (RPC + V) And $FFFF;
      End;
    $3 :
      Case Lo Of
        $0 : Begin RX := EaIdx; RCC := RCC And Not CF_Z; If RX = 0 Then RCC := RCC Or CF_Z; End;
        $1 : Begin RY := EaIdx; RCC := RCC And Not CF_Z; If RY = 0 Then RCC := RCC Or CF_Z; End;
        $2 : RS := EaIdx;
        $3 : RU := EaIdx;
        $4 :
          Begin
            V := Fetch;
            If (V And $80) <> 0 Then PushS16(RPC);
            If (V And $40) <> 0 Then PushS16(RU);
            If (V And $20) <> 0 Then PushS16(RY);
            If (V And $10) <> 0 Then PushS16(RX);
            If (V And $08) <> 0 Then PushS(RDP);
            If (V And $04) <> 0 Then PushS(RB);
            If (V And $02) <> 0 Then PushS(RA);
            If (V And $01) <> 0 Then PushS(RCC);
          End;
        $5 :
          Begin
            V := Fetch;
            If (V And $01) <> 0 Then RCC := PullS;
            If (V And $02) <> 0 Then RA := PullS;
            If (V And $04) <> 0 Then RB := PullS;
            If (V And $08) <> 0 Then RDP := PullS;
            If (V And $10) <> 0 Then RX := PullS16;
            If (V And $20) <> 0 Then RY := PullS16;
            If (V And $40) <> 0 Then RU := PullS16;
            If (V And $80) <> 0 Then RPC := PullS16;
          End;
        $6 :
          Begin
            V := Fetch;
            If (V And $80) <> 0 Then PushU16(RPC);
            If (V And $40) <> 0 Then PushU16(RS);
            If (V And $20) <> 0 Then PushU16(RY);
            If (V And $10) <> 0 Then PushU16(RX);
            If (V And $08) <> 0 Then PushU(RDP);
            If (V And $04) <> 0 Then PushU(RB);
            If (V And $02) <> 0 Then PushU(RA);
            If (V And $01) <> 0 Then PushU(RCC);
          End;
        $7 :
          Begin
            V := Fetch;
            If (V And $01) <> 0 Then RCC := PullU;
            If (V And $02) <> 0 Then RA := PullU;
            If (V And $04) <> 0 Then RB := PullU;
            If (V And $08) <> 0 Then RDP := PullU;
            If (V And $10) <> 0 Then RX := PullU16;
            If (V And $20) <> 0 Then RY := PullU16;
            If (V And $40) <> 0 Then RS := PullU16;
            If (V And $80) <> 0 Then RPC := PullU16;
          End;
        $9 : RPC := PullS16;
        $A : RX := (RX + RB) And $FFFF;
        $B :
          Begin
            RCC := PullS;
            If (RCC And CF_E) <> 0 Then
            Begin
              RA := PullS; RB := PullS; RDP := PullS;
              RX := PullS16; RY := PullS16; RU := PullS16;
            End;
            RPC := PullS16;
          End;
        $C :
          Begin
            RCC := RCC And Fetch;
            PushAll;
          End;
        $D :
          Begin
            V := RA * RB;
            SetD(V);
            RCC := RCC And Not (CF_Z Or CF_C);
            If V = 0 Then RCC := RCC Or CF_Z;
            If (V And $80) <> 0 Then RCC := RCC Or CF_C;
          End;
        $F : CpuSwi(1);
      Else
        Illegal;
      End;
    $8, $9, $A, $B, $C, $D, $E, $F :
      Begin
        Md := Hi And 3;
        If Hi < $C Then
        Begin
          { cote A : SUBA CMPA SBCA SUBD ANDA BITA LDA STA EORA ADCA ORA ADDA
            CMPX BSR/JSR LDX STX }
          Case Lo Of
            $0, $1, $2, $4, $5, $6, $8, $9, $A, $B :
              Begin
                If Md = 0 Then V := Fetch Else V := M9[EaMode(Md)];
                Case Lo Of
                  $0 : RA := Sub8(RA, V, 0);
                  $1 : Dummy := Sub8(RA, V, 0);
                  $2 : RA := Sub8(RA, V, CarryIn);
                  $4 : Begin RA := RA And V; LdFlags8(RA); End;
                  $5 : LdFlags8(RA And V);
                  $6 : Begin RA := V; LdFlags8(RA); End;
                  $8 : Begin RA := RA Xor V; LdFlags8(RA); End;
                  $9 : RA := Add8(RA, V, CarryIn);
                  $A : Begin RA := RA Or V; LdFlags8(RA); End;
                  $B : RA := Add8(RA, V, 0);
                End;
              End;
            $7 : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); M9[Ea] := RA; LdFlags8(RA); End;
            $3, $C, $E :
              Begin
                If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md));
                Case Lo Of
                  $3 : SetD(Sub16(GetD, V));
                  $C : Dummy := Sub16(RX, V);
                  $E : Begin RX := V; LdFlags16(V); End;
                End;
              End;
            $D :
              If Md = 0 Then
              Begin
                V := S8(Fetch);
                PushS16(RPC);
                RPC := (RPC + V) And $FFFF;
              End
              Else
              Begin
                Ea := EaMode(Md);
                PushS16(RPC);
                RPC := Ea;
              End;
            $F : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); Wr16(Ea, RX); LdFlags16(RX); End;
          End;
        End
        Else
        Begin
          { cote B : SUBB CMPB SBCB ADDD ANDB BITB LDB STB EORB ADCB ORB ADDB
            LDD STD LDU STU }
          Case Lo Of
            $0, $1, $2, $4, $5, $6, $8, $9, $A, $B :
              Begin
                If Md = 0 Then V := Fetch Else V := M9[EaMode(Md)];
                Case Lo Of
                  $0 : RB := Sub8(RB, V, 0);
                  $1 : Dummy := Sub8(RB, V, 0);
                  $2 : RB := Sub8(RB, V, CarryIn);
                  $4 : Begin RB := RB And V; LdFlags8(RB); End;
                  $5 : LdFlags8(RB And V);
                  $6 : Begin RB := V; LdFlags8(RB); End;
                  $8 : Begin RB := RB Xor V; LdFlags8(RB); End;
                  $9 : RB := Add8(RB, V, CarryIn);
                  $A : Begin RB := RB Or V; LdFlags8(RB); End;
                  $B : RB := Add8(RB, V, 0);
                End;
              End;
            $7 : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); M9[Ea] := RB; LdFlags8(RB); End;
            $3, $C, $E :
              Begin
                If Md = 0 Then V := Fetch16 Else V := Rd16(EaMode(Md));
                Case Lo Of
                  $3 : SetD(Add16(GetD, V));
                  $C : Begin SetD(V); LdFlags16(V); End;
                  $E : Begin RU := V; LdFlags16(V); End;
                End;
              End;
            $D : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); K := GetD; Wr16(Ea, K); LdFlags16(K); End;
            $F : If Md = 0 Then Illegal Else Begin Ea := EaMode(Md); Wr16(Ea, RU); LdFlags16(RU); End;
          End;
        End;
      End;
  End;
End;

{ ==================================================================== }
{ Noyau OS-9 Level I : memoire, modules, chemins, processus             }
{ ==================================================================== }

Const
  MaxProc = 32; MaxSPath = 64; MaxMod = 64; MaxLocPath = 16;
  { etats des processus }
  PS_FREE = 0; PS_ACTIVE = 1; PS_WAIT = 2; PS_SLEEP = 3; PS_INPUT = 4; PS_DEAD = 5; PS_HOST = 6;
  PS_PIPEW = 7;
  { sortes de chemins }
  PK_TERM = 1; PK_NIL = 2; PK_FILE = 3; PK_DIR = 4; PK_PIPE = 5;
  { proprietaires des pages de memoire }
  PG_FREE = 0; PG_MOD = $FE; PG_SYS = $FF;
  { numeros des processus de l'hote }
  PID_SYSGO = 1; PID_SHELL = 2;
  PipeSz = 8192;

Type
  TProc = Record
    State, Parent, ExitCode, Prio, Uid : LongInt;
    A, B, DP, CC, X, Y, U, S, PC : LongInt;
    MemLo, MemPg, ModIx : LongInt;
    Paths : Array[0..MaxLocPath - 1] Of LongInt;
    DDrv, DFd, XDrv, XFd : LongInt;
    DName, XName : String[80];
    Sig, IcptPc, IcptU, WakeAt, WaitKind : LongInt;
    Name : String[29];
  End;
  TPath = Record
    Used : Boolean;
    Kind, Refs, Mode, Drv, Fd, Pos : LongInt;
    Opt : Array[0..31] Of Byte;
    Name : String[40];
    { tube (!) : tampon circulaire }
    PBuf : PBytes;
    PHead, PCount, PWriters : LongInt;
  End;
  TMod = Record
    Used, Sys : Boolean;
    Name : String[29];
    Addr, Size, TyLa, AtRv, Links : LongInt;
  End;

Var
  Pr : Array[0..MaxProc - 1] Of TProc;
  SP : Array[0..MaxSPath - 1] Of TPath;
  Md : Array[0..MaxMod - 1] Of TMod;
  PgOwn : Array[0..255] Of Byte;
  Cur : LongInt;                       { processus en cours (0 : aucun) }
  RrNext : LongInt;                    { tourniquet de l'ordonnanceur }
  PrintErr : Boolean;                  { messages d'erreur en clair }
  LastTermPid : LongInt;               { dernier processus qui a lu /TERM }
  DefOpt : Array[0..31] Of Byte;       { options de /TERM (SS.Opt) }
  SysErr : String;                     { message de diagnostic du 6809 }
  { edition de ligne de SCF (shell ou processus) }
  LeBuf, LeLast : String;
  LeDone, LeEof : Boolean;
  LeOwner, LeNeed : LongInt;           { lecteur de /TERM (PID_SHELL : shell) }
  LeOpt : LongInt;                     { chemin du systeme dont on suit les options }

{ ------------------------------------------------------------ pages }

Function PgAlloc(N, Owner : LongInt; High : Boolean) : LongInt;
Var P, K, Run : LongInt;
Begin
  PgAlloc := -1;
  If N <= 0 Then N := 1;
  If High Then
  Begin
    Run := 0;
    For P := $FE DownTo 4 Do
    Begin
      If PgOwn[P] = PG_FREE Then Inc(Run) Else Run := 0;
      If Run = N Then
      Begin
        For K := P To P + N - 1 Do PgOwn[K] := Owner;
        PgAlloc := P;
        Exit;
      End;
    End;
  End
  Else
  Begin
    Run := 0;
    For P := 4 To $FE Do
    Begin
      If PgOwn[P] = PG_FREE Then Inc(Run) Else Run := 0;
      If Run = N Then
      Begin
        For K := P - N + 1 To P Do PgOwn[K] := Owner;
        PgAlloc := P - N + 1;
        Exit;
      End;
    End;
  End;
End;

Procedure PgFree(P, N : LongInt);
Var K : LongInt;
Begin
  For K := P To P + N - 1 Do
    If (K >= 0) And (K <= 255) And (PgOwn[K] <> PG_SYS) Then PgOwn[K] := PG_FREE;
End;

Function FreePages : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To 255 Do
    If PgOwn[P] = PG_FREE Then Inc(N);
  FreePages := N;
End;

{ ---------------------------------------------------------- modules }

Function CrcStep(Acc, B : LongInt) : LongInt;
Var K : LongInt;
Begin
  Acc := Acc Xor (B Shl 16);
  For K := 1 To 8 Do
    If (Acc And $800000) <> 0 Then Acc := ((Acc Shl 1) And $FFFFFF) Xor $800063
    Else Acc := (Acc Shl 1) And $FFFFFF;
  CrcStep := Acc;
End;

{ nom OS-9 dans la memoire du 6809 (bit 7 sur le dernier caractere) }
Function MName(A : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  For K := 0 To 28 Do
  Begin
    C := M9[(A + K) And $FFFF];
    If (C And $7F) < 32 Then Break;
    S := S + Chr(C And $7F);
    If (C And $80) <> 0 Then Break;
  End;
  MName := S;
End;

{ verifie le module a l'adresse A du tampon Buf de l'hote : 0 ou erreur }
Function ModCheck(Buf, Len : LongInt; Var Size : LongInt) : LongInt;
Var K, P, Crc : LongInt;
Begin
  ModCheck := E_BMID;
  Size := 0;
  If Len < 13 Then Exit;
  If (PeekB(Buf) <> $87) Or (PeekB(Buf + 1) <> $CD) Then Exit;
  P := 0;
  For K := 0 To 8 Do P := P Xor PeekB(Buf + K);
  If P <> $FF Then
  Begin
    ModCheck := E_BMHP;
    Exit;
  End;
  Size := (PeekB(Buf + 2) Shl 8) Or PeekB(Buf + 3);
  If (Size < 13) Or (Size > Len) Then
  Begin
    ModCheck := E_BMID;
    Exit;
  End;
  Crc := $FFFFFF;
  For K := 0 To Size - 1 Do Crc := CrcStep(Crc, PeekB(Buf + K));
  If Crc <> $800FE3 Then
  Begin
    ModCheck := E_BMCRC;
    Exit;
  End;
  ModCheck := 0;
End;

Function ModFind(N : String) : LongInt;
Var I : LongInt;
Begin
  ModFind := -1;
  For I := 0 To MaxMod - 1 Do
    If Md[I].Used And NameEq(Md[I].Name, N) Then
    Begin
      ModFind := I;
      Exit;
    End;
End;

Function ModByAddr(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  ModByAddr := -1;
  For I := 0 To MaxMod - 1 Do
    If Md[I].Used And (Md[I].Addr = A) Then
    Begin
      ModByAddr := I;
      Exit;
    End;
End;

Procedure ModRemove(I : LongInt);
Begin
  If (I < 0) Or Not Md[I].Used Or Md[I].Sys Then Exit;
  PgFree(Md[I].Addr Shr 8, (Md[I].Size + 255) Div 256);
  Md[I].Used := False;
End;

Procedure ModUnlink(I : LongInt);
Begin
  If (I < 0) Or Not Md[I].Used Then Exit;
  If Md[I].Links > 0 Then Dec(Md[I].Links);
  If (Md[I].Links = 0) And Not Md[I].Sys Then ModRemove(I);
End;

{ charge tous les modules du tampon Buf (Len octets) dans la memoire du
  6809 ; First rend l'index du premier ; chaque module est lie une fois }
Function ModLoadBuf(Buf, Len : LongInt; Var First : LongInt) : LongInt;
Var Ofs, Sz, E, Pg, I, J, K : LongInt; N : String;
Begin
  ModLoadBuf := 0;
  First := -1;
  Ofs := 0;
  While Ofs + 13 <= Len Do
  Begin
    If (PeekB(Buf + Ofs) = 0) And (First >= 0) Then Break;
    E := ModCheck(Buf + Ofs, Len - Ofs, Sz);
    If E <> 0 Then
    Begin
      If First < 0 Then ModLoadBuf := E;
      Exit;
    End;
    N := '';
    K := (PeekB(Buf + Ofs + 4) Shl 8) Or PeekB(Buf + Ofs + 5);
    For J := 0 To 28 Do
    Begin
      If K + J >= Sz Then Break;
      If (PeekB(Buf + Ofs + K + J) And $7F) < 32 Then Break;
      N := N + Chr(PeekB(Buf + Ofs + K + J) And $7F);
      If (PeekB(Buf + Ofs + K + J) And $80) <> 0 Then Break;
    End;
    I := ModFind(N);
    If (I >= 0) And ((Md[I].AtRv And 15) >= (PeekB(Buf + Ofs + 7) And 15)) Then
    Begin
      { module deja en memoire, de meme revision ou plus recent : lie }
      Inc(Md[I].Links);
    End
    Else
    Begin
      If (I >= 0) And (Md[I].Links = 0) Then ModRemove(I);
      I := -1;
      For J := 0 To MaxMod - 1 Do
        If Not Md[J].Used Then
        Begin
          I := J;
          Break;
        End;
      If I < 0 Then
      Begin
        ModLoadBuf := E_DirFul;
        Exit;
      End;
      Pg := PgAlloc((Sz + 255) Div 256, PG_MOD, True);
      If Pg < 0 Then
      Begin
        ModLoadBuf := E_MemFul;
        Exit;
      End;
      For K := 0 To Sz - 1 Do M9[Pg * 256 + K] := PeekB(Buf + Ofs + K);
      Md[I].Used := True; Md[I].Sys := False;
      Md[I].Name := N; Md[I].Addr := Pg * 256; Md[I].Size := Sz;
      Md[I].TyLa := PeekB(Buf + Ofs + 6); Md[I].AtRv := PeekB(Buf + Ofs + 7);
      Md[I].Links := 1;
    End;
    If First < 0 Then First := I;
    Ofs := Ofs + Sz;
  End;
End;

{ cree dans la memoire un petit module du systeme (OS9, SCF...) : en-tete,
  nom, code (clrb ; os9 F$Exit) et CRC }
Procedure ModSystem(N : String; TyLa, AtRv : LongInt);
Var I, Sz, Pg, A, K, Crc, P : LongInt;
Begin
  I := 0;
  While (I < MaxMod) And Md[I].Used Do Inc(I);
  If I >= MaxMod Then Exit;
  Sz := 13 + Length(N) + 1 + 4 + 3;
  Pg := PgAlloc(1, PG_SYS, True);
  If Pg < 0 Then Exit;
  A := Pg * 256;
  FillChar(M9[A], 256, 0);
  M9[A] := $87; M9[A + 1] := $CD;
  M9[A + 2] := Sz Shr 8; M9[A + 3] := Sz And 255;
  M9[A + 4] := 0; M9[A + 5] := 13;
  M9[A + 6] := TyLa; M9[A + 7] := AtRv;
  P := 0;
  For K := 0 To 7 Do P := P Xor M9[A + K];
  M9[A + 8] := P Xor $FF;
  K := 14 + Length(N);
  M9[A + 9] := K Shr 8; M9[A + 10] := K And 255;   { M$Exec }
  M9[A + 11] := 0; M9[A + 12] := $40;               { M$Mem }
  For K := 1 To Length(N) Do M9[A + 12 + K] := Ord(N[K]);
  M9[A + 12 + Length(N)] := M9[A + 12 + Length(N)] Or $80;
  M9[A + 13 + Length(N)] := 1;                      { edition }
  K := A + 14 + Length(N);
  M9[K] := $5F; M9[K + 1] := $10; M9[K + 2] := $3F; M9[K + 3] := $06;
  Crc := $FFFFFF;
  For K := 0 To Sz - 4 Do Crc := CrcStep(Crc, M9[A + K]);
  Crc := Crc Xor $FFFFFF;
  M9[A + Sz - 3] := Crc Shr 16; M9[A + Sz - 2] := (Crc Shr 8) And 255; M9[A + Sz - 1] := Crc And 255;
  Md[I].Used := True; Md[I].Sys := True; Md[I].Name := N; Md[I].Addr := A; Md[I].Size := Sz;
  Md[I].TyLa := TyLa; Md[I].AtRv := AtRv; Md[I].Links := 1;
End;

{ ---------------------------------------------------------- chemins }

Procedure OptDefault(Var O : Array Of Byte);
Var K : LongInt;
Begin
  For K := 0 To 31 Do O[K] := DefOpt[K];
End;

Function SPNew(Kind : LongInt) : LongInt;
Var I : LongInt;
Begin
  SPNew := -1;
  For I := 0 To MaxSPath - 1 Do
    If Not SP[I].Used Then
    Begin
      FillChar(SP[I], SizeOf(TPath), 0);
      SP[I].Used := True;
      SP[I].Kind := Kind;
      SP[I].Refs := 1;
      If Kind = PK_TERM Then
      Begin
        OptDefault(SP[I].Opt);
        SP[I].Name := 'Term';
      End;
      SPNew := I;
      Exit;
    End;
End;

Procedure SPClose(I : LongInt);
Begin
  If (I < 0) Or (I >= MaxSPath) Or Not SP[I].Used Then Exit;
  Dec(SP[I].Refs);
  If SP[I].Refs > 0 Then Exit;
  If SP[I].Kind = PK_PIPE Then
  Begin
    BigFree(SP[I].PBuf, PipeSz);
    SP[I].PBuf := Nil;
  End;
  If (SP[I].Kind = PK_FILE) Or (SP[I].Kind = PK_DIR) Then DrvFlush(SP[I].Drv);
  SP[I].Used := False;
End;

Procedure SPDup(I : LongInt);
Begin
  If (I >= 0) And (I < MaxSPath) And SP[I].Used Then Inc(SP[I].Refs);
End;

{ resolution d'une liste de chemin d'OS-9 (/D0/CMDS/dir, CMDS/dir, ..) a
  partir du repertoire (BD, BFd) : rend 0 et le descripteur Fd, ou
  E_PNNF avec le repertoire parent PFd et le dernier nom Last (pour
  creer), ou une autre erreur }
Function PathFind(P : String; BD, BFd : LongInt; Var D, Fd, PFd, EntPos : LongInt; Var Last : String) : LongInt;
Var Cp, Dev : String; K : LongInt;
Begin
  PathFind := E_BPNam;
  D := BD; Fd := BFd; PFd := BFd; EntPos := -1; Last := '';
  If P = '' Then Exit;
  If P[1] = '/' Then
  Begin
    Delete(P, 1, 1);
    K := Pos('/', P);
    If K = 0 Then K := Length(P) + 1;
    Dev := UpStr(Copy(P, 1, K - 1));
    Delete(P, 1, K);
    If Dev = 'DD' Then D := 0
    Else If (Length(Dev) = 2) And (Dev[1] = 'D') And (Dev[2] >= '0') And (Dev[2] < Chr(48 + NDrv)) Then
      D := Ord(Dev[2]) - 48
    Else
    Begin
      PathFind := E_MNF;
      Exit;
    End;
    If Not Drv[D].Mounted Then
    Begin
      PathFind := E_NotRdy;
      Exit;
    End;
    Fd := Drv[D].RootFD; PFd := Fd;
    If P = '' Then
    Begin
      PathFind := 0;
      Exit;
    End;
  End
  Else
  Begin
    If (D < 0) Or (D >= NDrv) Or Not Drv[D].Mounted Then
    Begin
      PathFind := E_NotRdy;
      Exit;
    End;
  End;
  While P <> '' Do
  Begin
    K := Pos('/', P);
    If K = 0 Then K := Length(P) + 1;
    Cp := Copy(P, 1, K - 1);
    Delete(P, 1, K);
    If Not GoodName(Cp) Then
    Begin
      PathFind := E_BPNam;
      Exit;
    End;
    If Not IsDirFd(D, Fd) Then
    Begin
      PathFind := E_PNNF;
      Exit;
    End;
    PFd := Fd;
    Fd := DirFind(D, PFd, Cp, EntPos);
    If Fd < 0 Then
    Begin
      If P = '' Then Last := Cp;
      PathFind := E_PNNF;
      Exit;
    End;
    Last := Cp;
  End;
  PathFind := 0;
End;

{ ouvre un chemin par son nom : rend le chemin du systeme ou -(erreur) }
Function SPOpenName(N : String; Mode, BD, BFd : LongInt; Create : Boolean; Att : LongInt) : LongInt;
Var I, E, D, Fd, PFd, Ep : LongInt; Last, U : String;
Begin
  U := UpStr(N);
  If (U = '/TERM') Or (U = '/T1') Then
  Begin
    I := SPNew(PK_TERM);
    If I < 0 Then SPOpenName := -E_PthFul Else SPOpenName := I;
    Exit;
  End;
  If U = '/NIL' Then
  Begin
    I := SPNew(PK_NIL);
    If I < 0 Then SPOpenName := -E_PthFul Else SPOpenName := I;
    Exit;
  End;
  If (U = '/P') Or (U = '/T2') Then
  Begin
    SPOpenName := -E_NotRdy;
    Exit;
  End;
  E := PathFind(N, BD, BFd, D, Fd, PFd, Ep, Last);
  If Create Then
  Begin
    If E = 0 Then
    Begin
      SPOpenName := -E_CEF;
      Exit;
    End;
    If (E <> E_PNNF) Or (Last = '') Then
    Begin
      SPOpenName := -E;
      Exit;
    End;
    Fd := DirCreate(D, PFd, Last, Att And $7F);
    If Fd < 0 Then
    Begin
      SPOpenName := Fd;
      Exit;
    End;
  End
  Else If E <> 0 Then
  Begin
    SPOpenName := -E;
    Exit;
  End;
  If IsDirFd(D, Fd) And ((Mode And $80) = 0) Then
  Begin
    SPOpenName := -E_FNA;
    Exit;
  End;
  If ((Mode And 2) <> 0) And Drv[D].RdOnly Then
  Begin
    SPOpenName := -E_WP;
    Exit;
  End;
  If IsDirFd(D, Fd) Then I := SPNew(PK_DIR) Else I := SPNew(PK_FILE);
  If I < 0 Then
  Begin
    SPOpenName := -E_PthFul;
    Exit;
  End;
  SP[I].Drv := D; SP[I].Fd := Fd; SP[I].Pos := 0; SP[I].Mode := Mode;
  If Last = '' Then SP[I].Name := '/D' + Chr(48 + D) Else SP[I].Name := Copy(Last, 1, 40);
  SPOpenName := I;
End;

{ ecrit N octets de l'adresse Src de l'hote sur le chemin I ; Line :
  I$WritLn (s'arrete apres le CR, saut de ligne automatique sur /TERM) }
Function SPWrite(I, Src, N : LongInt; Line : Boolean; Var Done : LongInt) : LongInt;
Var K, C, E : LongInt;
Begin
  SPWrite := 0; Done := 0;
  If (I < 0) Or (I >= MaxSPath) Or Not SP[I].Used Then
  Begin
    SPWrite := E_BPNum;
    Exit;
  End;
  If Line Then
  Begin
    K := 0;
    While (K < N) And (PeekB(Src + K) <> 13) Do Inc(K);
    If K < N Then N := K + 1;
  End;
  Case SP[I].Kind Of
    PK_TERM :
      Begin
        For K := 0 To N - 1 Do
        Begin
          C := PeekB(Src + K);
          If Line And (SP[I].Opt[1] <> 0) And (C >= $61) And (C <= $7A) Then C := C - 32;
          TermPut(C);
          If Line And (C = 13) And (SP[I].Opt[5] <> 0) Then TermPut(10);
        End;
        Done := N;
      End;
    PK_NIL : Done := N;
    PK_FILE :
      Begin
        If (SP[I].Mode And 2) = 0 Then
        Begin
          SPWrite := E_BMode;
          Exit;
        End;
        E := FileWrite(SP[I].Drv, SP[I].Fd, SP[I].Pos, N, Src);
        If E <> 0 Then
        Begin
          SPWrite := E;
          Exit;
        End;
        SP[I].Pos := SP[I].Pos + N;
        Done := N;
      End;
    PK_PIPE :
      Begin
        K := 0;
        While (K < N) And (SP[I].PCount < PipeSz) Do
        Begin
          SP[I].PBuf^[(SP[I].PHead + SP[I].PCount) Mod PipeSz] := PeekB(Src + K);
          Inc(SP[I].PCount);
          Inc(K);
        End;
        Done := K;
      End;
  Else
    SPWrite := E_BMode;
  End;
End;

{ ecriture d'une chaine de l'hote (utilitaires en Pascal) }
Procedure SPStr(I : LongInt; S : String);
Var Bf : Array[0..259] Of Byte; K, Dn : LongInt;
Begin
  For K := 1 To Length(S) Do Bf[K - 1] := Ord(S[K]);
  If (I >= 0) And (I < MaxSPath) And SP[I].Used And (SP[I].Kind = PK_PIPE) Then
  Begin
    { tube : ce qui ne tient pas est perdu (utilitaires de l'hote) }
    Dummy := SPWrite(I, LongInt(@Bf), Length(S), False, Dn);
    Exit;
  End;
  Dummy := SPWrite(I, LongInt(@Bf), Length(S), False, Dn);
End;

Procedure SPLine(I : LongInt; S : String);
Var Bf : Array[0..259] Of Byte; K, Dn : LongInt;
Begin
  For K := 1 To Length(S) Do Bf[K - 1] := Ord(S[K]);
  Bf[Length(S)] := 13;
  Dummy := SPWrite(I, LongInt(@Bf), Length(S) + 1, True, Dn);
End;

{ lecture d'un fichier, repertoire ou tube (pas /TERM) ; Line : I$ReadLn }
Function SPReadFile(I, Dst, N : LongInt; Line : Boolean; Var Done : LongInt) : LongInt;
Var Sz, K : LongInt;
Begin
  SPReadFile := 0; Done := 0;
  Case SP[I].Kind Of
    PK_NIL : SPReadFile := E_EOF;
    PK_FILE, PK_DIR :
      Begin
        Sz := FdSize(SP[I].Drv, SP[I].Fd);
        If SP[I].Pos >= Sz Then
        Begin
          SPReadFile := E_EOF;
          Exit;
        End;
        If N > Sz - SP[I].Pos Then N := Sz - SP[I].Pos;
        Done := FileRead(SP[I].Drv, SP[I].Fd, SP[I].Pos, N, Dst);
        If Line Then
        Begin
          K := 0;
          While (K < Done) And (PeekB(Dst + K) <> 13) Do Inc(K);
          If K < Done Then Done := K + 1;
        End;
        SP[I].Pos := SP[I].Pos + Done;
      End;
    PK_PIPE :
      Begin
        If SP[I].PCount = 0 Then
        Begin
          SPReadFile := E_EOF;
          Exit;
        End;
        K := 0;
        While (K < N) And (SP[I].PCount > 0) Do
        Begin
          PokeB(Dst + K, SP[I].PBuf^[SP[I].PHead]);
          SP[I].PHead := (SP[I].PHead + 1) Mod PipeSz;
          Dec(SP[I].PCount);
          Inc(K);
          If Line And (PeekB(Dst + K - 1) = 13) Then Break;
        End;
        Done := K;
      End;
  Else
    SPReadFile := E_BMode;
  End;
End;

{ ----------------------------------------------------- processus }

Function ProcAlloc : LongInt;
Var I, K : LongInt;
Begin
  ProcAlloc := -1;
  For I := 3 To MaxProc - 1 Do
    If Pr[I].State = PS_FREE Then
    Begin
      FillChar(Pr[I], SizeOf(TProc), 0);
      For K := 0 To MaxLocPath - 1 Do Pr[I].Paths[K] := -1;
      ProcAlloc := I;
      Exit;
    End;
End;

Procedure SaveRegs(P : LongInt);
Begin
  Pr[P].A := RA; Pr[P].B := RB; Pr[P].DP := RDP; Pr[P].CC := RCC;
  Pr[P].X := RX; Pr[P].Y := RY; Pr[P].U := RU; Pr[P].S := RS; Pr[P].PC := RPC;
End;

Procedure LoadRegs(P : LongInt);
Begin
  RA := Pr[P].A; RB := Pr[P].B; RDP := Pr[P].DP; RCC := Pr[P].CC;
  RX := Pr[P].X; RY := Pr[P].Y; RU := Pr[P].U; RS := Pr[P].S; RPC := Pr[P].PC;
End;

{ un pere a-t-il un fils mort (rend son numero) ou des fils (-1 / 0) }
Function DeadChild(P : LongInt; Var Any : Boolean) : LongInt;
Var I : LongInt;
Begin
  DeadChild := 0; Any := False;
  For I := 3 To MaxProc - 1 Do
    If (Pr[I].State <> PS_FREE) And (Pr[I].Parent = P) Then
    Begin
      Any := True;
      If Pr[I].State = PS_DEAD Then
      Begin
        DeadChild := I;
        Exit;
      End;
    End;
End;

{ fin d'un processus : chemins fermes, memoire rendue, module delie }
Procedure ProcKill(P, Code : LongInt);
Var K, Pa : LongInt;
Begin
  If (P < 3) Or (Pr[P].State = PS_FREE) Or (Pr[P].State = PS_DEAD) Then Exit;
  For K := 0 To MaxLocPath - 1 Do
    If Pr[P].Paths[K] >= 0 Then
    Begin
      SPClose(Pr[P].Paths[K]);
      Pr[P].Paths[K] := -1;
    End;
  PgFree(Pr[P].MemLo, Pr[P].MemPg);
  For K := 0 To 255 Do
    If PgOwn[K] = P Then PgOwn[K] := PG_FREE;
  Pr[P].MemPg := 0;
  ModUnlink(Pr[P].ModIx);
  Pr[P].ModIx := -1;
  Pr[P].ExitCode := Code And 255;
  Pr[P].State := PS_DEAD;
  If LastTermPid = P Then LastTermPid := 0;
  { les fils orphelins morts sont liberes }
  For K := 3 To MaxProc - 1 Do
    If (Pr[K].State <> PS_FREE) And (Pr[K].Parent = P) Then
    Begin
      Pr[K].Parent := 0;
      If Pr[K].State = PS_DEAD Then Pr[K].State := PS_FREE;
    End;
  Pa := Pr[P].Parent;
  If (Pa = 0) Or ((Pa >= 3) And ((Pr[Pa].State = PS_FREE) Or (Pr[Pa].State = PS_DEAD))) Then
    Pr[P].State := PS_FREE;
  If P = Cur Then CpuStop := True;
  If LeOwner = P Then
  Begin
    LeOwner := 0;
    LeDone := False;
    LeBuf := '';
  End;
  FlushAll;
End;

{ demarre un processus fils de Parent : module Mi, parametres (Prm, PLen
  octets de la memoire de l'hote), Extra pages de donnees en plus ; les
  chemins 0, 1 et 2 sont In, Out et Err (deja dupliques pour le fils) ;
  rend le numero du processus ou -(erreur) }
Function ProcStart(Parent, Mi, Prm, PLen, Extra, PIn, POut, PErr : LongInt) : LongInt;
Var P, Mem, Pg, Lo, Hi, K, A : LongInt;
Begin
  If (Mi < 0) Or Not Md[Mi].Used Then
  Begin
    ProcStart := -E_MNF;
    Exit;
  End;
  If ((Md[Mi].TyLa And $F0) <> $10) Or ((Md[Mi].TyLa And $0F) <> 1) Then
  Begin
    ProcStart := -E_NEMod;
    Exit;
  End;
  P := ProcAlloc;
  If P < 0 Then
  Begin
    ProcStart := -E_PrcFul;
    Exit;
  End;
  A := Md[Mi].Addr;
  Mem := (M9[A + 11] Shl 8) Or M9[A + 12];
  If PLen < 1 Then PLen := 1;
  Pg := (Mem + PLen + 255) Div 256 + Extra;
  If Pg < 1 Then Pg := 1;
  Lo := PgAlloc(Pg, P, False);
  If Lo < 0 Then
  Begin
    ProcStart := -E_MemFul;
    Exit;
  End;
  For K := Lo * 256 To (Lo + Pg) * 256 - 1 Do M9[K] := 0;
  Hi := (Lo + Pg) * 256;
  For K := 0 To PLen - 1 Do M9[Hi - PLen + K] := PeekB(Prm + K);
  Pr[P].State := PS_ACTIVE;
  Pr[P].Parent := Parent;
  Pr[P].Prio := 128;
  Pr[P].MemLo := Lo; Pr[P].MemPg := Pg;
  Pr[P].ModIx := Mi;
  Inc(Md[Mi].Links);
  Pr[P].Name := Md[Mi].Name;
  Pr[P].Paths[0] := PIn; Pr[P].Paths[1] := POut; Pr[P].Paths[2] := PErr;
  If (Parent > 0) And (Parent < MaxProc) Then
  Begin
    Pr[P].DDrv := Pr[Parent].DDrv; Pr[P].DFd := Pr[Parent].DFd; Pr[P].DName := Pr[Parent].DName;
    Pr[P].XDrv := Pr[Parent].XDrv; Pr[P].XFd := Pr[Parent].XFd; Pr[P].XName := Pr[Parent].XName;
    Pr[P].Uid := Pr[Parent].Uid;
  End;
  { registres au lancement : U = DP = bas des donnees, X = S = parametres,
    Y = haut, D = taille des parametres, PC = point d'entree }
  Pr[P].U := Lo * 256; Pr[P].DP := Lo;
  Pr[P].X := Hi - PLen; Pr[P].S := Hi - PLen; Pr[P].Y := Hi;
  Pr[P].A := (PLen Shr 8) And 255; Pr[P].B := PLen And 255;
  Pr[P].PC := (A + ((M9[A + 9] Shl 8) Or M9[A + 10])) And $FFFF;
  Pr[P].CC := $80;
  ProcStart := P;
End;

{ envoie un signal ; S$Kill (0) termine le processus }
Procedure ProcSignal(P, Sig : LongInt);
Begin
  If (P < 3) Or (P >= MaxProc) Then Exit;
  If (Pr[P].State = PS_FREE) Or (Pr[P].State = PS_DEAD) Then Exit;
  If Sig = 0 Then
  Begin
    ProcKill(P, 0);
    Exit;
  End;
  Pr[P].Sig := Sig;
End;

{ ==================================================================== }
{ Edition de ligne de SCF                                               }
{ ==================================================================== }

Procedure LeEcho(C : LongInt);
Begin
  If (LeOpt >= 0) And SP[LeOpt].Used And (SP[LeOpt].Opt[4] = 0) Then Exit;
  TermPut(C);
End;

Procedure LeEchoStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do LeEcho(Ord(S[K]));
End;

Procedure LeErase(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do
  Begin
    LeEcho(8); LeEcho(32); LeEcho(8);
  End;
End;

{ commence la lecture d'une ligne pour Owner (PID_SHELL ou un processus) }
Procedure LeStart(Owner, OptPath : LongInt);
Begin
  LeOwner := Owner;
  LeOpt := OptPath;
  LeBuf := '';
  LeDone := False;
  LeEof := False;
End;

{ une touche pour la ligne en cours }
Procedure LeKey(C : LongInt);
Var Upc : Boolean;
Begin
  If LeDone Then Exit;
  Upc := (LeOpt >= 0) And SP[LeOpt].Used And (SP[LeOpt].Opt[1] <> 0);
  If C = 13 Then
  Begin
    LeDone := True;
    If LeBuf <> '' Then LeLast := LeBuf;
    LeEcho(13);
    If (LeOpt < 0) Or Not SP[LeOpt].Used Or (SP[LeOpt].Opt[5] <> 0) Then LeEcho(10);
  End
  Else If (C = 8) Or (C = $7F) Then
  Begin
    If LeBuf <> '' Then
    Begin
      Delete(LeBuf, Length(LeBuf), 1);
      LeErase(1);
    End;
  End
  Else If C = $18 Then
  Begin
    LeErase(Length(LeBuf));
    LeBuf := '';
  End
  Else If C = $01 Then
  Begin
    LeErase(Length(LeBuf));
    LeBuf := LeLast;
    LeEchoStr(LeBuf);
  End
  Else If C = $04 Then
  Begin
    LeEcho(13); LeEcho(10);
    LeEchoStr(LeBuf);
  End
  Else If C = $1B Then
  Begin
    If (LeBuf = '') And (LeOwner <> PID_SHELL) Then
    Begin
      LeEof := True;
      LeDone := True;
    End;
  End
  Else If (C >= 32) And (C < $7F) Then
  Begin
    If Length(LeBuf) < 250 Then
    Begin
      If Upc And (C >= $61) And (C <= $7A) Then C := C - 32;
      LeBuf := LeBuf + Chr(C);
      LeEcho(C);
    End
    Else LeEcho(7);
  End;
End;

{ remplace la ligne en cours (historique du shell) }
Procedure LeSet(S : String);
Begin
  LeErase(Length(LeBuf));
  LeBuf := S;
  LeEchoStr(S);
End;

{ envoie les touches en attente a la ligne en cours }
Procedure LePump;
Var C : LongInt;
Begin
  While (LeOwner <> 0) And Not LeDone And (KeyCount > 0) Do
  Begin
    C := KeyGet;
    LeKey(C);
  End;
End;

{ ==================================================================== }
{ Appels au systeme (SWI2)                                              }
{ ==================================================================== }

Var
  SwiVec : Array[1..3] Of LongInt;    { F$SSWI (SWI et SWI3), par processus courant }
  Blocked : Boolean;

Function IsPathChar(C : LongInt) : Boolean;
Begin
  IsPathChar := ((C >= $41) And (C <= $5A)) Or ((C >= $61) And (C <= $7A)) Or ((C >= $30) And (C <= $39)) Or
                (C = $2E) Or (C = $5F) Or (C = $24) Or (C = $2F) Or (C = $40);
End;

{ liste de chemin en memoire a l'adresse X (avance X apres le chemin et
  les espaces qui le suivent) }
Function GetPathArg(Var X : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While M9[X And $FFFF] = 32 Do X := (X + 1) And $FFFF;
  C := M9[X And $FFFF];
  While IsPathChar(C And $7F) And (Length(S) < 200) Do
  Begin
    S := S + Chr(C And $7F);
    X := (X + 1) And $FFFF;
    If (C And $80) <> 0 Then Break;
    C := M9[X And $FFFF];
  End;
  While M9[X And $FFFF] = 32 Do X := (X + 1) And $FFFF;
  GetPathArg := S;
End;

{ nom de module en memoire a l'adresse X (avance X apres le nom) }
Function GetModArg(Var X : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While M9[X And $FFFF] = 32 Do X := (X + 1) And $FFFF;
  C := M9[X And $FFFF];
  While IsPathChar(C And $7F) And ((C And $7F) <> $2F) And (Length(S) < 29) Do
  Begin
    S := S + Chr(C And $7F);
    X := (X + 1) And $FFFF;
    If (C And $80) <> 0 Then Break;
    C := M9[X And $FFFF];
  End;
  GetModArg := S;
End;

Function LocPath(N : LongInt) : LongInt;
Begin
  If (N < 0) Or (N >= MaxLocPath) Or (Cur <= 0) Then LocPath := -1 Else LocPath := Pr[Cur].Paths[N];
End;

Function LocAlloc(S : LongInt) : LongInt;
Var K : LongInt;
Begin
  LocAlloc := -1;
  For K := 0 To MaxLocPath - 1 Do
    If Pr[Cur].Paths[K] < 0 Then
    Begin
      Pr[Cur].Paths[K] := S;
      LocAlloc := K;
      Exit;
    End;
End;

{ charge les modules d'un fichier RBF (repertoire de base D, Fd) }
Function ModLoadFile(Path : String; D, Fd : LongInt; Var First : LongInt) : LongInt;
Var E, F, PFd, Ep, Sz : LongInt; Last : String;
Begin
  First := -1;
  E := PathFind(Path, D, Fd, D, F, PFd, Ep, Last);
  If E <> 0 Then
  Begin
    ModLoadFile := E;
    Exit;
  End;
  If IsDirFd(D, F) Then
  Begin
    ModLoadFile := E_FNA;
    Exit;
  End;
  Sz := FdSize(D, F);
  If Sz > SizeOf(IoBuf) Then Sz := SizeOf(IoBuf);
  Sz := FileRead(D, F, 0, Sz, LongInt(@IoBuf));
  ModLoadFile := ModLoadBuf(LongInt(@IoBuf), Sz, First);
End;

{ cherche un module par son nom : en memoire, sinon dans le repertoire
  d'execution de P (Loaded : charge par cet appel) }
Function ModGet(N : String; P : LongInt; Var Loaded : Boolean; Var E : LongInt) : LongInt;
Var I : LongInt;
Begin
  Loaded := False;
  E := 0;
  I := -1;
  If Pos('/', N) = 0 Then I := ModFind(N);
  If (I >= 0) And Md[I].Sys And ((Md[I].TyLa And $F0) = $10) Then I := -1;
  If I < 0 Then
  Begin
    E := ModLoadFile(N, Pr[P].XDrv, Pr[P].XFd, I);
    If E <> 0 Then I := -1 Else Loaded := True;
  End;
  ModGet := I;
End;

Procedure SetErr(E : LongInt);
Begin
  If E = 0 Then RCC := RCC And Not CF_C
  Else
  Begin
    RCC := RCC Or CF_C;
    RB := E And 255;
  End;
End;

{ met le processus en attente et fait reprendre l'appel plus tard }
Procedure BlockOn(St, Kind : LongInt);
Begin
  Pr[Cur].State := St;
  Pr[Cur].WaitKind := Kind;
  RPC := OpPc;
  Blocked := True;
  CpuStop := True;
End;

Procedure WriteErr(Path, E : LongInt);
Var S : String;
Begin
  S := 'ERROR #' + Chr(48 + (E Div 100) Mod 10) + Chr(48 + (E Div 10) Mod 10) + Chr(48 + E Mod 10);
  If PrintErr And (ErrText(E) <> '') Then S := S + ' - ' + ErrText(E);
  SPLine(Path, S);
End;

{ lecture sur un chemin (I$Read / I$ReadLn) }
Procedure DoRead(Line : Boolean);
Var S, N, K, C, Done, E : LongInt;
Begin
  S := LocPath(RA);
  If (S < 0) Or Not SP[S].Used Then
  Begin
    SetErr(E_BPNum);
    Exit;
  End;
  N := RY;
  If SP[S].Kind = PK_TERM Then
  Begin
    LastTermPid := Cur;
    If Line Then
    Begin
      If LeOwner <> Cur Then
      Begin
        If LeOwner <> 0 Then
        Begin
          BlockOn(PS_INPUT, 2);
          Exit;
        End;
        LeStart(Cur, S);
      End;
      If Not LeDone Then
      Begin
        BlockOn(PS_INPUT, 1);
        Exit;
      End;
      LeOwner := 0;
      LeDone := False;
      If LeEof Then
      Begin
        RY := 0;
        SetErr(E_EOF);
        Exit;
      End;
      K := 0;
      While (K < Length(LeBuf)) And (K < N - 1) Do
      Begin
        M9[(RX + K) And $FFFF] := Ord(LeBuf[K + 1]);
        Inc(K);
      End;
      If N > 0 Then
      Begin
        M9[(RX + K) And $FFFF] := 13;
        Inc(K);
      End;
      RY := K;
      SetErr(0);
    End
    Else
    Begin
      If N = 0 Then
      Begin
        SetErr(0);
        Exit;
      End;
      If (LeOwner <> 0) Or (KeyCount < MinL(N, 256)) Then
      Begin
        Pr[Cur].WakeAt := MinL(N, 256);
        BlockOn(PS_INPUT, 3);
        Exit;
      End;
      K := 0;
      While (K < N) And (KeyCount > 0) Do
      Begin
        C := KeyGet;
        If (SP[S].Opt[1] <> 0) And (C >= $61) And (C <= $7A) Then C := C - 32;
        M9[(RX + K) And $FFFF] := C;
        If SP[S].Opt[4] <> 0 Then TermPut(C);
        Inc(K);
      End;
      RY := K;
      SetErr(0);
    End;
    Exit;
  End;
  If (SP[S].Kind = PK_PIPE) And (SP[S].PCount = 0) And (SP[S].Refs > 1) Then
  Begin
    BlockOn(PS_INPUT, 4);
    Pr[Cur].WakeAt := S;
    Exit;
  End;
  If (SP[S].Kind = PK_FILE) And ((SP[S].Mode And 1) = 0) And ((SP[S].Mode And 4) = 0) Then
  Begin
    SetErr(E_BMode);
    Exit;
  End;
  If N > SizeOf(IoBuf) Then N := SizeOf(IoBuf);
  E := SPReadFile(S, LongInt(@IoBuf), N, Line, Done);
  For K := 0 To Done - 1 Do M9[(RX + K) And $FFFF] := IoBuf[K];
  RY := Done;
  SetErr(E);
End;

Procedure DoWrite(Line : Boolean);
Var S, N, K, Done, E : LongInt;
Begin
  S := LocPath(RA);
  If (S < 0) Or Not SP[S].Used Then
  Begin
    SetErr(E_BPNum);
    Exit;
  End;
  N := RY;
  If N > SizeOf(IoBuf) Then N := SizeOf(IoBuf);
  For K := 0 To N - 1 Do IoBuf[K] := M9[(RX + K) And $FFFF];
  If SP[S].Kind = PK_TERM Then LastTermPid := Cur;
  If (SP[S].Kind = PK_PIPE) And (SP[S].PCount + N > PipeSz) And (SP[S].Refs > 1) Then
  Begin
    If SP[S].PCount < PipeSz Then
    Begin
      { ecrit ce qui tient, puis attend }
      E := SPWrite(S, LongInt(@IoBuf), PipeSz - SP[S].PCount, False, Done);
      RX := (RX + Done) And $FFFF;
      RY := RY - Done;
    End;
    Pr[Cur].WakeAt := S;
    BlockOn(PS_PIPEW, 0);
    Exit;
  End;
  E := SPWrite(S, LongInt(@IoBuf), N, Line, Done);
  RY := Done;
  SetErr(E);
End;

Procedure DoGetStt;
Var S, K, D, Sz : LongInt; N : String;
Begin
  S := LocPath(RA);
  If (S < 0) Or Not SP[S].Used Then
  Begin
    SetErr(E_BPNum);
    Exit;
  End;
  SetErr(0);
  Case RB Of
    0 :
      Begin
        If SP[S].Kind = PK_TERM Then
          For K := 0 To 31 Do M9[(RX + K) And $FFFF] := SP[S].Opt[K]
        Else
        Begin
          For K := 0 To 31 Do M9[(RX + K) And $FFFF] := 0;
          If (SP[S].Kind = PK_FILE) Or (SP[S].Kind = PK_DIR) Then
          Begin
            D := SP[S].Drv;
            M9[RX] := 1;
            M9[(RX + 1) And $FFFF] := D;
            M9[(RX + $13) And $FFFF] := FdAtt(D, SP[S].Fd);
            M9[(RX + $14) And $FFFF] := (SP[S].Fd Shr 16) And 255;
            M9[(RX + $15) And $FFFF] := (SP[S].Fd Shr 8) And 255;
            M9[(RX + $16) And $FFFF] := SP[S].Fd And 255;
          End
          Else If SP[S].Kind = PK_PIPE Then M9[RX] := 2;
        End;
      End;
    1 :
      If SP[S].Kind = PK_TERM Then
      Begin
        If (KeyCount = 0) Or (LeOwner <> 0) Then SetErr(E_NotRdy) Else RB := MinL(KeyCount, 255);
      End
      Else If SP[S].Kind = PK_PIPE Then
      Begin
        If SP[S].PCount = 0 Then SetErr(E_NotRdy) Else RB := MinL(SP[S].PCount, 255);
      End;
    2, 5 :
      If (SP[S].Kind = PK_FILE) Or (SP[S].Kind = PK_DIR) Then
      Begin
        If RB = 2 Then Sz := FdSize(SP[S].Drv, SP[S].Fd) Else Sz := SP[S].Pos;
        RX := (Sz Shr 16) And $FFFF;
        RU := Sz And $FFFF;
      End
      Else SetErr(E_UnkSvc);
    6 :
      If (SP[S].Kind = PK_FILE) Or (SP[S].Kind = PK_DIR) Then
      Begin
        If SP[S].Pos >= FdSize(SP[S].Drv, SP[S].Fd) Then SetErr(E_EOF);
      End
      Else If SP[S].Kind = PK_NIL Then SetErr(E_EOF);
    $0E :
      Begin
        Case SP[S].Kind Of
          PK_TERM : N := 'Term';
          PK_NIL : N := 'Nil';
          PK_PIPE : N := 'Pipe';
        Else
          N := 'D' + Chr(48 + SP[S].Drv);
        End;
        For K := 1 To Length(N) Do M9[(RX + K - 1) And $FFFF] := Ord(N[K]);
        M9[(RX + Length(N) - 1) And $FFFF] := Ord(N[Length(N)]) Or $80;
      End;
    $0F :
      If (SP[S].Kind = PK_FILE) Or (SP[S].Kind = PK_DIR) Then
      Begin
        For K := 0 To MinL(RY, 256) - 1 Do M9[(RX + K) And $FFFF] := DB(SP[S].Drv, SP[S].Fd * 256 + K);
      End
      Else SetErr(E_UnkSvc);
    $26 :
      Begin
        RX := TCols;
        RY := TRows;
      End;
  Else
    SetErr(E_UnkSvc);
  End;
End;

Procedure DoSetStt;
Var S, K, Sz, E : LongInt;
Begin
  S := LocPath(RA);
  If (S < 0) Or Not SP[S].Used Then
  Begin
    SetErr(E_BPNum);
    Exit;
  End;
  SetErr(0);
  Case RB Of
    0 :
      If SP[S].Kind = PK_TERM Then
        For K := 1 To 31 Do SP[S].Opt[K] := M9[(RX + K) And $FFFF];
    2 :
      If SP[S].Kind = PK_FILE Then
      Begin
        Sz := (RX Shl 16) Or RU;
        If Sz > FdSize(SP[S].Drv, SP[S].Fd) Then
        Begin
          E := FdExtend(SP[S].Drv, SP[S].Fd, Sz);
          If E <> 0 Then
          Begin
            SetErr(E);
            Exit;
          End;
        End;
        If Drv[SP[S].Drv].RdOnly Then SetErr(E_WP)
        Else DSet32(SP[S].Drv, SP[S].Fd * 256 + 9, Sz);
      End
      Else SetErr(E_UnkSvc);
    $0F :
      If SP[S].Kind = PK_FILE Then
      Begin
        For K := 1 To MinL(RY, 16) - 1 Do
          If (K <= 7) Or ((K >= $0D) And (K <= $0F)) Then
            DSet(SP[S].Drv, SP[S].Fd * 256 + K, M9[(RX + K) And $FFFF]);
      End;
  Else
    SetErr(E_UnkSvc);
  End;
End;

{ F$Fork et F$Chain }
Procedure DoFork(Chain : Boolean);
Var N : String; X, I, E, P, K, PLen, Prm, Pg, Lo, Hi, Mem, A, Old : LongInt; Loaded : Boolean;
    Bf : Array[0..255] Of Byte;
Begin
  X := RX;
  N := GetModArg(X);
  I := ModGet(N, Cur, Loaded, E);
  If I < 0 Then
  Begin
    SetErr(E);
    Exit;
  End;
  PLen := RY;
  If PLen > 256 Then PLen := 256;
  For K := 0 To PLen - 1 Do Bf[K] := M9[(RU + K) And $FFFF];
  If Not Chain Then
  Begin
    For K := 0 To 2 Do SPDup(Pr[Cur].Paths[K]);
    P := ProcStart(Cur, I, LongInt(@Bf), PLen, RB, Pr[Cur].Paths[0], Pr[Cur].Paths[1], Pr[Cur].Paths[2]);
    If Loaded Then ModUnlink(I);
    If P < 0 Then
    Begin
      For K := 0 To 2 Do SPClose(Pr[Cur].Paths[K]);
      SetErr(-P);
      Exit;
    End;
    Pr[P].Prio := Pr[Cur].Prio;
    RA := P;
    RX := X;
    SetErr(0);
    Exit;
  End;
  { F$Chain : le processus courant execute le nouveau module }
  If ((Md[I].TyLa And $F0) <> $10) Or ((Md[I].TyLa And $0F) <> 1) Then
  Begin
    If Loaded Then ModUnlink(I);
    SetErr(E_NEMod);
    Exit;
  End;
  A := Md[I].Addr;
  Mem := (M9[A + 11] Shl 8) Or M9[A + 12];
  If PLen < 1 Then PLen := 1;
  Pg := (Mem + PLen + 255) Div 256 + RB;
  Old := Pr[Cur].ModIx;
  PgFree(Pr[Cur].MemLo, Pr[Cur].MemPg);
  Lo := PgAlloc(Pg, Cur, False);
  If Lo < 0 Then
  Begin
    ProcKill(Cur, E_MemFul);
    Exit;
  End;
  Hi := (Lo + Pg) * 256;
  For K := Lo * 256 To Hi - 1 Do M9[K] := 0;
  For K := 0 To PLen - 1 Do M9[Hi - PLen + K] := Bf[K];
  Pr[Cur].MemLo := Lo; Pr[Cur].MemPg := Pg;
  Inc(Md[I].Links);
  If Loaded Then ModUnlink(I);
  Pr[Cur].ModIx := I;
  Pr[Cur].Name := Md[I].Name;
  ModUnlink(Old);
  RU := Lo * 256; RDP := Lo;
  RX := Hi - PLen; RS := Hi - PLen; RY := Hi;
  RA := (PLen Shr 8) And 255; RB := PLen And 255;
  RPC := (A + ((M9[A + 9] Shl 8) Or M9[A + 10])) And $FFFF;
  RCC := $80;
  Pr[Cur].IcptPc := 0;
End;

Procedure DoMem;
Var Want, Pg, K, Top : LongInt;
Begin
  Want := GetD;
  If Want = 0 Then
  Begin
    SetD((Pr[Cur].MemPg * 256) And $FFFF);
    RY := ((Pr[Cur].MemLo + Pr[Cur].MemPg) * 256) And $FFFF;
    SetErr(0);
    Exit;
  End;
  Pg := (Want + 255) Div 256;
  If Pg > Pr[Cur].MemPg Then
  Begin
    For K := Pr[Cur].MemLo + Pr[Cur].MemPg To Pr[Cur].MemLo + Pg - 1 Do
      If (K > $FE) Or (PgOwn[K] <> PG_FREE) Then
      Begin
        SetErr(E_MemFul);
        Exit;
      End;
    For K := Pr[Cur].MemLo + Pr[Cur].MemPg To Pr[Cur].MemLo + Pg - 1 Do
    Begin
      PgOwn[K] := Cur;
      FillChar(M9[K * 256], 256, 0);
    End;
  End
  Else If Pg < Pr[Cur].MemPg Then
  Begin
    Top := (Pr[Cur].MemLo + Pg) * 256;
    If RS >= Top Then
    Begin
      SetErr(E_DelSP);
      Exit;
    End;
    PgFree(Pr[Cur].MemLo + Pg, Pr[Cur].MemPg - Pg);
  End;
  Pr[Cur].MemPg := Pg;
  SetD((Pg * 256) And $FFFF);
  RY := ((Pr[Cur].MemLo + Pg) * 256) And $FFFF;
  SetErr(0);
End;

{ F$PrsNam : analyse un nom a l'adresse X }
Procedure DoPrsNam;
Var X, Y, N, C : LongInt;
Begin
  X := RX;
  While M9[X] = 32 Do X := (X + 1) And $FFFF;
  If M9[X] = $2F Then X := (X + 1) And $FFFF;
  Y := X; N := 0;
  Repeat
    C := M9[Y];
    If Not IsPathChar(C And $7F) Or ((C And $7F) = $2F) Or ((C And $7F) = $40) Then Break;
    Y := (Y + 1) And $FFFF;
    Inc(N);
    If (C And $80) <> 0 Then Break;
  Until N >= 255;
  RX := X;
  If N = 0 Then
  Begin
    RB := 0;
    SetErr(E_BNam);
    RY := Y;
    Exit;
  End;
  RA := M9[Y]; RB := N; RY := Y;
  SetErr(0);
End;

Procedure DoCmpNam;
Var K, A, B : LongInt; Ok : Boolean;
Begin
  Ok := True;
  For K := 0 To RB - 1 Do
  Begin
    A := M9[(RX + K) And $FFFF] And $7F;
    B := M9[(RY + K) And $FFFF];
    If UpCase(Chr(A)) <> UpCase(Chr(B And $7F)) Then
    Begin
      Ok := False;
      Break;
    End;
    If ((B And $80) <> 0) <> (K = RB - 1) Then
    Begin
      Ok := False;
      Break;
    End;
  End;
  If RB = 0 Then Ok := False;
  If Ok Then RCC := RCC And Not CF_C Else RCC := RCC Or CF_C;
End;

Function BitGet(Map, N : LongInt) : Boolean;
Begin
  BitGet := (M9[(Map + N Shr 3) And $FFFF] And ($80 Shr (N And 7))) <> 0;
End;

Procedure BitPut(Map, N : LongInt; On : Boolean);
Var A : LongInt;
Begin
  A := (Map + N Shr 3) And $FFFF;
  If On Then M9[A] := M9[A] Or ($80 Shr (N And 7)) Else M9[A] := M9[A] And Not ($80 Shr (N And 7));
End;

Procedure DoSchBit;
Var Start, Want, Last, N, Run, RunSt, Best, BestN : LongInt;
Begin
  Start := GetD; Want := RY;
  Last := (RU - RX) * 8;
  Run := 0; RunSt := Start; Best := Start; BestN := 0;
  N := Start;
  While N < Last Do
  Begin
    If Not BitGet(RX, N) Then
    Begin
      If Run = 0 Then RunSt := N;
      Inc(Run);
      If Run > BestN Then
      Begin
        BestN := Run; Best := RunSt;
      End;
      If Run >= Want Then Break;
    End
    Else Run := 0;
    Inc(N);
  End;
  SetD(Best);
  RY := BestN;
  If BestN >= Want Then SetErr(0) Else SetErr(E_Full);
End;

Procedure DoTime(SetIt : Boolean);
Var Y, Mo, D, H, Mi, S, Y2, Mo2, D2, H2, Mi2, S2 : LongInt;
Begin
  If SetIt Then
  Begin
    Y2 := M9[RX] + 1900; Mo2 := M9[(RX + 1) And $FFFF]; D2 := M9[(RX + 2) And $FFFF];
    H2 := M9[(RX + 3) And $FFFF]; Mi2 := M9[(RX + 4) And $FFFF]; S2 := M9[(RX + 5) And $FFFF];
    If Y2 < 1950 Then Y2 := Y2 + 100;
    SetOs9Clock(Y2, Mo2, D2, H2, Mi2, S2);
  End
  Else
  Begin
    Os9Clock(Y, Mo, D, H, Mi, S);
    M9[RX] := (Y - 1900) And 255;
    M9[(RX + 1) And $FFFF] := Mo; M9[(RX + 2) And $FFFF] := D;
    M9[(RX + 3) And $FFFF] := H; M9[(RX + 4) And $FFFF] := Mi; M9[(RX + 5) And $FFFF] := S;
  End;
  SetErr(0);
End;

{ commande I$ et F$ d'un processus 6809 }
Procedure Os9Call(Code : LongInt);
Var X, I, E, K, S, L, D, Fd, PFd, Ep, P, Acc : LongInt; N, Last : String; Loaded, Any : Boolean;
Begin
  If Cur <= 0 Then
  Begin
    CpuStop := True;
    Exit;
  End;
  Blocked := False;
  Case Code Of
    $00, $01 :
      Begin
        X := RX;
        If Code = 0 Then
        Begin
          N := GetModArg(X);
          I := ModFind(N);
          E := E_MNF;
          If (I >= 0) And (RA <> 0) And (Md[I].TyLa <> RA) And ((RA And $F0) <> 0) And
             ((Md[I].TyLa And $F0) <> (RA And $F0)) Then I := -1;
          If I >= 0 Then Inc(Md[I].Links);
        End
        Else
        Begin
          N := GetPathArg(X);
          E := ModLoadFile(N, Pr[Cur].XDrv, Pr[Cur].XFd, I);
        End;
        If I < 0 Then SetErr(E)
        Else
        Begin
          RA := Md[I].TyLa; RB := Md[I].AtRv;
          RX := X;
          RU := Md[I].Addr;
          RY := (Md[I].Addr + ((M9[Md[I].Addr + 9] Shl 8) Or M9[Md[I].Addr + 10])) And $FFFF;
          RCC := RCC And Not CF_C;
        End;
      End;
    $02 :
      Begin
        I := ModByAddr(RU);
        If I >= 0 Then ModUnlink(I);
        SetErr(0);
      End;
    $03 : DoFork(False);
    $04 :
      Begin
        P := DeadChild(Cur, Any);
        If P > 0 Then
        Begin
          RA := P;
          RB := Pr[P].ExitCode;
          Pr[P].State := PS_FREE;
          RCC := RCC And Not CF_C;
        End
        Else If Not Any Then SetErr(E_NoChld)
        Else BlockOn(PS_WAIT, 0);
      End;
    $05 : DoFork(True);
    $06 : ProcKill(Cur, RB);
    $07 : DoMem;
    $08 :
      Begin
        If (RA < 3) Or (RA >= MaxProc) Or (Pr[RA].State = PS_FREE) Or (Pr[RA].State = PS_DEAD) Then
          SetErr(E_IPrcID)
        Else
        Begin
          ProcSignal(RA, RB);
          SetErr(0);
        End;
      End;
    $09 :
      Begin
        Pr[Cur].IcptPc := RX;
        Pr[Cur].IcptU := RU;
        SetErr(0);
      End;
    $0A :
      Begin
        SetErr(0);
        If RX = 1 Then CpuStop := True
        Else
        Begin
          If RX = 0 Then Pr[Cur].WakeAt := 0 Else Pr[Cur].WakeAt := NowMs + (RX * 1000) Div 60 + 1;
          Pr[Cur].State := PS_SLEEP;
          CpuStop := True;
        End;
      End;
    $0B : SetErr(0);
    $0C :
      Begin
        RA := Cur;
        RY := Pr[Cur].Uid;
        SetErr(0);
      End;
    $0D :
      Begin
        If (RA >= 3) And (RA < MaxProc) And (Pr[RA].State <> PS_FREE) Then
        Begin
          Pr[RA].Prio := RB;
          SetErr(0);
        End
        Else SetErr(E_IPrcID);
      End;
    $0E :
      Begin
        If (RA = 1) Or (RA = 3) Then
        Begin
          SwiVec[RA] := RX;
          SetErr(0);
        End
        Else SetErr(E_ISWI);
      End;
    $0F :
      Begin
        S := LocPath(RA);
        If S < 0 Then S := LocPath(2);
        WriteErr(S, RB);
        SetErr(0);
      End;
    $10 : DoPrsNam;
    $11 : DoCmpNam;
    $12 : DoSchBit;
    $13, $14 :
      Begin
        For K := 0 To RY - 1 Do BitPut(RX, GetD + K, Code = $13);
        SetErr(0);
      End;
    $15 : DoTime(False);
    $16 : DoTime(True);
    $17 :
      Begin
        Acc := (M9[RU] Shl 16) Or (M9[(RU + 1) And $FFFF] Shl 8) Or M9[(RU + 2) And $FFFF];
        For K := 0 To RY - 1 Do Acc := CrcStep(Acc, M9[(RX + K) And $FFFF]);
        M9[RU] := Acc Shr 16; M9[(RU + 1) And $FFFF] := (Acc Shr 8) And 255; M9[(RU + 2) And $FFFF] := Acc And 255;
        SetErr(0);
      End;
    $28 :
      Begin
        K := (GetD + 255) Div 256;
        P := PgAlloc(K, Cur, True);
        If P < 0 Then SetErr(E_MemFul)
        Else
        Begin
          FillChar(M9[P * 256], K * 256, 0);
          RU := P * 256;
          SetD((K * 256) And $FFFF);
          SetErr(0);
        End;
      End;
    $29 :
      Begin
        PgFree(RU Shr 8, (GetD + 255) Div 256);
        SetErr(0);
      End;
    $80 :
      Begin
        RU := $0100;
        SetErr(0);
      End;
    $81 : SetErr(0);
    $82 :
      Begin
        S := LocPath(RA);
        If S < 0 Then SetErr(E_BPNum)
        Else
        Begin
          K := LocAlloc(S);
          If K < 0 Then SetErr(E_PthFul)
          Else
          Begin
            SPDup(S);
            RA := K;
            SetErr(0);
          End;
        End;
      End;
    $83, $84 :
      Begin
        X := RX;
        N := GetPathArg(X);
        If (RA And 4) <> 0 Then
          S := SPOpenName(N, RA, Pr[Cur].XDrv, Pr[Cur].XFd, Code = $83, RB)
        Else
          S := SPOpenName(N, RA, Pr[Cur].DDrv, Pr[Cur].DFd, Code = $83, RB Or 3);
        If S < 0 Then SetErr(-S)
        Else
        Begin
          K := LocAlloc(S);
          If K < 0 Then
          Begin
            SPClose(S);
            SetErr(E_PthFul);
          End
          Else
          Begin
            RA := K;
            RX := X;
            SetErr(0);
          End;
        End;
      End;
    $85 :
      Begin
        X := RX;
        N := GetPathArg(X);
        E := PathFind(N, Pr[Cur].DDrv, Pr[Cur].DFd, D, Fd, PFd, Ep, Last);
        If E = 0 Then SetErr(E_CEF)
        Else If (E <> E_PNNF) Or (Last = '') Then SetErr(E)
        Else
        Begin
          Fd := DirCreate(D, PFd, Last, $BF);
          If Fd < 0 Then SetErr(-Fd)
          Else
          Begin
            RX := X;
            DrvFlush(D);
            SetErr(0);
          End;
        End;
      End;
    $86 :
      Begin
        X := RX;
        N := GetPathArg(X);
        If (RA And 4) <> 0 Then E := PathFind(N, Pr[Cur].XDrv, Pr[Cur].XFd, D, Fd, PFd, Ep, Last)
        Else E := PathFind(N, Pr[Cur].DDrv, Pr[Cur].DFd, D, Fd, PFd, Ep, Last);
        If E <> 0 Then SetErr(E)
        Else If Not IsDirFd(D, Fd) Then SetErr(E_BPNam)
        Else
        Begin
          If (RA And 4) <> 0 Then
          Begin
            Pr[Cur].XDrv := D; Pr[Cur].XFd := Fd;
          End;
          If ((RA And 3) <> 0) Or ((RA And 4) = 0) Then
          Begin
            Pr[Cur].DDrv := D; Pr[Cur].DFd := Fd;
          End;
          RX := X;
          SetErr(0);
        End;
      End;
    $87, $90 :
      Begin
        X := RX;
        N := GetPathArg(X);
        If Code = $90 Then E := PathFind(N, Pr[Cur].XDrv, Pr[Cur].XFd, D, Fd, PFd, Ep, Last)
        Else E := PathFind(N, Pr[Cur].DDrv, Pr[Cur].DFd, D, Fd, PFd, Ep, Last);
        If E <> 0 Then SetErr(E)
        Else If IsDirFd(D, Fd) Then SetErr(E_FNA)
        Else
        Begin
          E := DirDelete(D, PFd, Ep, Fd);
          If E = 0 Then
          Begin
            RX := X;
            DrvFlush(D);
          End;
          SetErr(E);
        End;
      End;
    $88 :
      Begin
        S := LocPath(RA);
        If S < 0 Then SetErr(E_BPNum)
        Else
        Begin
          SP[S].Pos := (RX Shl 16) Or RU;
          SetErr(0);
        End;
      End;
    $89 : DoRead(False);
    $8A : DoWrite(False);
    $8B : DoRead(True);
    $8C : DoWrite(True);
    $8D : DoGetStt;
    $8E : DoSetStt;
    $8F :
      Begin
        S := LocPath(RA);
        If S < 0 Then SetErr(E_BPNum)
        Else
        Begin
          SPClose(S);
          Pr[Cur].Paths[RA] := -1;
          SetErr(0);
        End;
      End;
  Else
    SetErr(E_UnkSvc);
  End;
End;

{ SWI et SWI3 : vecteur de F$SSWI, sinon fin du processus }
Procedure CpuSwi(N : LongInt);
Begin
  If (Cur > 0) And (SwiVec[N] <> 0) Then
  Begin
    PushAll;
    RCC := RCC Or CF_I Or CF_F;
    RPC := SwiVec[N];
  End
  Else If Cur > 0 Then
  Begin
    SysErr := 'SWI' + Chr(48 + N) + ' en $' + HexN(OpPc, 4);
    ProcKill(Cur, E_ISWI);
  End;
End;

{ ==================================================================== }
{ Ordonnanceur                                                          }
{ ==================================================================== }

Var
  ProcOut : LongInt;      { chemin pour les messages du 6809 (erreurs) }

Function ProcReady(P : LongInt) : Boolean;
Var Any : Boolean; S : LongInt;
Begin
  ProcReady := False;
  Case Pr[P].State Of
    PS_ACTIVE : ProcReady := True;
    PS_SLEEP :
      If (Pr[P].Sig <> 0) Or ((Pr[P].WakeAt <> 0) And (NowMs - Pr[P].WakeAt >= 0)) Then
      Begin
        Pr[P].State := PS_ACTIVE;
        Pr[P].X := 0;
        ProcReady := True;
      End;
    PS_WAIT :
      If (Pr[P].Sig <> 0) Or (DeadChild(P, Any) > 0) Or Not Any Then
      Begin
        Pr[P].State := PS_ACTIVE;
        ProcReady := True;
      End;
    PS_INPUT :
      Begin
        Case Pr[P].WaitKind Of
          1 : Any := (LeOwner = P) And LeDone;
          2 : Any := LeOwner = 0;
          3 : Any := (LeOwner = 0) And (KeyCount >= Pr[P].WakeAt);
          4 :
            Begin
              S := Pr[P].WakeAt;
              Any := (Not SP[S].Used) Or (SP[S].PCount > 0) Or (SP[S].Refs <= 1);
            End;
        Else
          Any := True;
        End;
        If Any Or (Pr[P].Sig <> 0) Then
        Begin
          Pr[P].State := PS_ACTIVE;
          ProcReady := True;
        End;
      End;
    PS_PIPEW :
      Begin
        S := Pr[P].WakeAt;
        If (Pr[P].Sig <> 0) Or (Not SP[S].Used) Or (SP[S].PCount < PipeSz) Or (SP[S].Refs <= 1) Then
        Begin
          Pr[P].State := PS_ACTIVE;
          ProcReady := True;
        End;
      End;
  End;
End;

{ fait tourner les processus du 6809 pendant Ms millisecondes au plus ;
  rend False si aucun processus n'est pret }
Function RunProcs(Ms : LongInt) : Boolean;
Var T0, K, P, N, Sig : LongInt; Found : Boolean;
Begin
  RunProcs := False;
  T0 := NowMs;
  Repeat
    Found := False;
    P := 0;
    For K := 1 To MaxProc Do
    Begin
      P := (RrNext + K) Mod MaxProc;
      If (P >= 3) And ProcReady(P) Then
      Begin
        Found := True;
        Break;
      End;
    End;
    If Not Found Then Exit;
    RunProcs := True;
    RrNext := P;
    Cur := P;
    LoadRegs(P);
    SwiVec[1] := 0; SwiVec[3] := 0;
    { signal en attente : routine d'interception ou fin du processus }
    Sig := Pr[P].Sig;
    If Sig <> 0 Then
    Begin
      Pr[P].Sig := 0;
      If Pr[P].IcptPc <> 0 Then
      Begin
        PushAll;
        RPC := Pr[P].IcptPc;
        RU := Pr[P].IcptU;
        RB := Sig;
      End
      Else If Sig <> 1 Then
      Begin
        ProcKill(P, Sig);
        Cur := 0;
        Continue;
      End;
    End;
    CpuStop := False;
    CpuIllegal := -1;
    N := 0;
    While (N < 4000) And Not CpuStop Do
    Begin
      CpuStep;
      Inc(N);
    End;
    If CpuIllegal >= 0 Then
    Begin
      SysErr := 'Instruction 6809 illegale $' + HexN(CpuIllegal, 2) + ' en $' + HexN(OpPc, 4) + ' (' + Pr[P].Name + ')';
      ProcKill(P, E_ISWI);
    End;
    If (Pr[P].State <> PS_FREE) And (Pr[P].State <> PS_DEAD) Then SaveRegs(P);
    Cur := 0;
  Until NowMs - T0 >= Ms;
End;

{ ==================================================================== }
{ Le shell d'OS-9 et ses utilitaires (ecrits en Pascal)                 }
{ ==================================================================== }

Const
  SH_PROMPT = 0; SH_READ = 1; SH_WAIT = 2; SH_BUILD = 3; SH_SLEEP = 4; SH_WAITANY = 5; SH_SETIME = 6;
  MaxPf = 8; MaxHist = 16; MaxArg = 24;

Var
  ShState : LongInt;
  ShTerm : LongInt;                     { chemin du systeme de /TERM du shell }
  ShLine : String;                      { reste de la ligne de commandes }
  ShFg : Array[0..7] Of LongInt;
  ShFgN : LongInt;
  PfD, PfFd, PfPos : Array[0..MaxPf - 1] Of LongInt;
  PfN : LongInt;
  ShPrompt, ShEcho, ShAbort : Boolean;
  Hist : Array[0..MaxHist - 1] Of String;
  HistN, HistPos : LongInt;
  ShUntil : LongInt;
  ShBuild : LongInt;                    { chemin du fichier de build }
  ShSaveOpt : Array[0..31] Of Byte;
  QuitReq : Boolean;
  PendCmd : String;                     { commande a lancer apres startup }
  { commandes tapees d'office apres startup (Level II : control -e puis
    gshell), separees par CR ; affichees apres l'invite comme si elles
    etaient tapees }
  PendTyped : String;
  { OS-9 Level II (OS9 /L2) et Multi-Vue (gshell, ecrit en Pascal dans
    le frontal) : le shell attend tant que GuiOn ; GuiCmd = commande
    lancee par un double clic ; GuiRun = elle tourne ; GuiDone = elle a
    fini (le frontal attend une touche) ; GuiEnter / GuiLeave : demandes
    au frontal (entrer dans Multi-Vue, en sortir) }
  Level2, GuiOn, GuiRun, GuiDone, GuiEnter : Boolean;
  GuiCmd : String;
  EnvLoaded : Boolean;                  { control -e }
  ShExQuit : Boolean;                   { ex commande : quitter apres }
  { utilitaires : chemins et arguments }
  UIn, UOut, UErr : LongInt;
  ArgN : LongInt;
  Arg : Array[1..MaxArg] Of String;

Procedure Say(S : String);
Begin
  SPLine(UOut, S);
End;

Procedure SplitArgs(P : String);
Var K : LongInt; W : String;
Begin
  ArgN := 0;
  W := '';
  For K := 1 To Length(P) + 1 Do
  Begin
    If (K > Length(P)) Or (P[K] = ' ') Or (P[K] = ',') Then
    Begin
      If (W <> '') And (ArgN < MaxArg) Then
      Begin
        Inc(ArgN);
        Arg[ArgN] := W;
      End;
      W := '';
    End
    Else W := W + P[K];
  End;
End;

Function AttrStr(A : LongInt) : String;
Const L : String[8] = 'dsewrewr';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do
    If (A And (1 Shl K)) <> 0 Then S := S + L[8 - K] Else S := S + '-';
  AttrStr := S;
End;

{ hexadecimal sans zeros en tete }
Function HexS(V : LongInt) : String;
Var S : String;
Begin
  S := '';
  Repeat
    S := HexD[(V And 15) + 1] + S;
    V := V Shr 4;
  Until V = 0;
  HexS := S;
End;

Function RStrS(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := ' ' + S;
  RStrS := S;
End;

Function Hex2(V : LongInt) : String;
Begin
  Hex2 := HexN(V And 255, 2);
End;

{ cherche un chemin depuis le repertoire de donnees (ou d'execution) du shell }
Function UFind(N : String; Exec : Boolean; Var D, Fd, PFd, Ep : LongInt; Var Last : String) : LongInt;
Begin
  If Exec Then UFind := PathFind(N, Pr[PID_SHELL].XDrv, Pr[PID_SHELL].XFd, D, Fd, PFd, Ep, Last)
  Else UFind := PathFind(N, Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, D, Fd, PFd, Ep, Last);
End;

{ nouveau nom de repertoire courant apres chd P }
Function NewDirName(Old, P : String) : String;
Var K : LongInt; C : String;
Begin
  If (P <> '') And (P[1] = '/') Then
  Begin
    Delete(P, 1, 1);
    K := Pos('/', P);
    If K = 0 Then K := Length(P) + 1;
    Old := '/' + UpStr(Copy(P, 1, K - 1));
    Delete(P, 1, K);
  End;
  While P <> '' Do
  Begin
    K := Pos('/', P);
    If K = 0 Then K := Length(P) + 1;
    C := Copy(P, 1, K - 1);
    Delete(P, 1, K);
    If C = '..' Then
    Begin
      K := Length(Old);
      While (K > 1) And (Old[K] <> '/') Do Dec(K);
      If K > 1 Then Old := Copy(Old, 1, K - 1);
    End
    Else If (C <> '.') And (C <> '') Then Old := Old + '/' + C;
  End;
  NewDirName := Old;
End;

{ ---------------------------------------------------- les utilitaires }

Function UDir : LongInt;
Var I, E, D, Fd, PFd, Ep, L, Col, Per, Y, Mo, Dd, H, Mi, S : LongInt; Ext, Ex : Boolean;
    N, Last, Ln, P : String;
Begin
  UDir := 0;
  Ext := False; Ex := False; P := '';
  For I := 1 To ArgN Do
    If LoStr(Arg[I]) = 'e' Then Ext := True
    Else If LoStr(Arg[I]) = 'x' Then Ex := True
    Else P := Arg[I];
  If P = '' Then
  Begin
    If Ex Then
    Begin
      D := Pr[PID_SHELL].XDrv; Fd := Pr[PID_SHELL].XFd; P := Pr[PID_SHELL].XName;
    End
    Else
    Begin
      D := Pr[PID_SHELL].DDrv; Fd := Pr[PID_SHELL].DFd; P := '.';
    End;
    If (D < 0) Or Not Drv[D].Mounted Then
    Begin
      UDir := E_NotRdy;
      Exit;
    End;
  End
  Else
  Begin
    E := UFind(P, Ex, D, Fd, PFd, Ep, Last);
    If E <> 0 Then
    Begin
      UDir := E;
      Exit;
    End;
    If Not IsDirFd(D, Fd) Then
    Begin
      UDir := E_BPNam;
      Exit;
    End;
  End;
  Os9Clock(Y, Mo, Dd, H, Mi, S);
  Say('');
  Say('   Directory of ' + P + '  ' + Z2Str(H) + ':' + Z2Str(Mi) + ':' + Z2Str(S));
  If Ext Then
  Begin
    If TCols >= 64 Then
    Begin
      Say(' Owner    Last modified    Attributes Sector Bytecount Name');
      Say('-------  ---------------  ---------- ------ --------- ----');
    End
    Else
    Begin
      Say('Modified    Attr     Size Name');
      Say('----------- -------- ---- ----');
    End;
  End;
  Per := MaxL(1, TCols Div 16);
  Ln := ''; Col := 0;
  I := 0;
  While DirEntry(D, Fd, I, N, L) Do
  Begin
    Inc(I);
    If (N = '') Or (N = '.') Or (N = '..') Then Continue;
    If Ext Then
    Begin
      If TCols >= 64 Then
        Say(RStr(D16(D, L * 256 + 1), 6) + '    ' + Z2Str(DB(D, L * 256 + 3) Mod 100) + '/' + Z2Str(DB(D, L * 256 + 4)) + '/' +
            Z2Str(DB(D, L * 256 + 5)) + ' ' + Z2Str(DB(D, L * 256 + 6)) + Z2Str(DB(D, L * 256 + 7)) + '     ' +
            AttrStr(DB(D, L * 256)) + '  ' + RStrS(HexS(L), 6) + '  ' + RStr(FdSize(D, L), 8) + '  ' + N)
      Else
        Say(Z2Str(DB(D, L * 256 + 3) Mod 100) + Z2Str(DB(D, L * 256 + 4)) + Z2Str(DB(D, L * 256 + 5)) + ' ' +
            Z2Str(DB(D, L * 256 + 6)) + Z2Str(DB(D, L * 256 + 7)) + ' ' + AttrStr(DB(D, L * 256)) + RStr(FdSize(D, L), 5) + ' ' + N);
    End
    Else
    Begin
      If Length(N) > 15 Then
      Begin
        If Ln <> '' Then Say(TrimS(Ln));
        Ln := ''; Col := 0;
        Say(N);
        Continue;
      End;
      Inc(Col);
      If Col >= Per Then
      Begin
        Say(Ln + N);
        Ln := ''; Col := 0;
      End
      Else Ln := Ln + PadR(N, 16);
    End;
  End;
  If Ln <> '' Then Say(TrimS(Ln));
End;

Function UList : LongInt;
Var I, E, D, Fd, PFd, Ep, Sz, Pos0, N, K : LongInt; Last, Ln : String; C : Byte;
Begin
  UList := 0;
  If ArgN = 0 Then
  Begin
    UList := E_BPNam;
    Exit;
  End;
  For I := 1 To ArgN Do
  Begin
    E := UFind(Arg[I], False, D, Fd, PFd, Ep, Last);
    If E = 0 Then If IsDirFd(D, Fd) Then E := E_FNA;
    If E <> 0 Then
    Begin
      UList := E;
      Exit;
    End;
    Sz := FdSize(D, Fd);
    Pos0 := 0; Ln := '';
    While Pos0 < Sz Do
    Begin
      N := FileRead(D, Fd, Pos0, MinL(SizeOf(IoBuf), Sz - Pos0), LongInt(@IoBuf));
      If N <= 0 Then Break;
      For K := 0 To N - 1 Do
      Begin
        C := IoBuf[K];
        If C = 13 Then
        Begin
          Say(Ln);
          Ln := '';
        End
        Else If C = 10 Then
        Begin
          { fin de ligne LF (fichier venu de l'hote) ; CR LF = une ligne }
          If (K = 0) Or (IoBuf[K - 1] <> 13) Then
          Begin
            Say(Ln);
            Ln := '';
          End;
        End
        Else If Length(Ln) < 250 Then Ln := Ln + Chr(C)
        Else
        Begin
          SPStr(UOut, Ln);
          Ln := Chr(C);
        End;
      End;
      Pos0 := Pos0 + N;
    End;
    If Ln <> '' Then Say(Ln);
  End;
End;

{ lit tout un fichier dans IoBuf (64 Ko au plus) ; rend la taille ou -erreur }
Function ReadWhole(N : String; Exec : Boolean) : LongInt;
Var E, D, Fd, PFd, Ep, Sz : LongInt; Last : String;
Begin
  E := UFind(N, Exec, D, Fd, PFd, Ep, Last);
  If E = 0 Then If IsDirFd(D, Fd) Then E := E_FNA;
  If E <> 0 Then
  Begin
    ReadWhole := -E;
    Exit;
  End;
  Sz := MinL(FdSize(D, Fd), SizeOf(IoBuf));
  ReadWhole := FileRead(D, Fd, 0, Sz, LongInt(@IoBuf));
End;

{ cree un fichier (remplace un fichier existant si Replace) ; rend D et Fd }
Function UCreate(N : String; Replace : Boolean; Var D, Fd : LongInt) : LongInt;
Var E, PFd, Ep : LongInt; Last : String;
Begin
  E := UFind(N, False, D, Fd, PFd, Ep, Last);
  If E = 0 Then
  Begin
    If IsDirFd(D, Fd) Or Not Replace Then
    Begin
      UCreate := E_CEF;
      Exit;
    End;
    E := DirDelete(D, PFd, Ep, Fd);
    If E <> 0 Then
    Begin
      UCreate := E;
      Exit;
    End;
    E := UFind(N, False, D, Fd, PFd, Ep, Last);
  End;
  If (E <> E_PNNF) Or (Last = '') Then
  Begin
    If E = 0 Then E := E_CEF;
    UCreate := E;
    Exit;
  End;
  Fd := DirCreate(D, PFd, Last, $0B);
  If Fd < 0 Then
  Begin
    UCreate := -Fd;
    Exit;
  End;
  UCreate := 0;
End;

Function UCopy : LongInt;
Var E, D1, F1, PFd, Ep, D2, F2, Sz, Pos0, N : LongInt; Last : String;
Begin
  UCopy := 0;
  If ArgN < 2 Then
  Begin
    UCopy := E_BPNam;
    Exit;
  End;
  E := UFind(Arg[1], False, D1, F1, PFd, Ep, Last);
  If E = 0 Then If IsDirFd(D1, F1) Then E := E_FNA;
  If E <> 0 Then
  Begin
    UCopy := E;
    Exit;
  End;
  E := UCreate(Arg[2], False, D2, F2);
  If E <> 0 Then
  Begin
    UCopy := E;
    Exit;
  End;
  Sz := FdSize(D1, F1);
  Pos0 := 0;
  While Pos0 < Sz Do
  Begin
    N := FileRead(D1, F1, Pos0, MinL(SizeOf(IoBuf), Sz - Pos0), LongInt(@IoBuf));
    If N <= 0 Then Break;
    E := FileWrite(D2, F2, Pos0, N, LongInt(@IoBuf));
    If E <> 0 Then
    Begin
      UCopy := E;
      Break;
    End;
    Pos0 := Pos0 + N;
  End;
  DSet(D2, F2 * 256, DB(D1, F1 * 256) And $7F);
  DrvFlush(D2);
End;

Function UDel : LongInt;
Var I, E, D, Fd, PFd, Ep : LongInt; Ex : Boolean; Last : String;
Begin
  UDel := 0;
  Ex := False;
  For I := 1 To ArgN Do
  Begin
    If LoStr(Arg[I]) = '-x' Then
    Begin
      Ex := True;
      Continue;
    End;
    E := UFind(Arg[I], Ex, D, Fd, PFd, Ep, Last);
    If E = 0 Then If IsDirFd(D, Fd) Then E := E_FNA;
    If E = 0 Then E := DirDelete(D, PFd, Ep, Fd);
    If E <> 0 Then
    Begin
      UDel := E;
      Exit;
    End;
    DrvFlush(D);
  End;
End;

{ supprime le contenu d'un repertoire, recursivement }
Function KillTree(D, Fd, Depth : LongInt) : LongInt;
Var I, L, E : LongInt; N : String;
Begin
  KillTree := 0;
  If Depth > 16 Then Exit;
  I := 0;
  While DirEntry(D, Fd, I, N, L) Do
  Begin
    If (N <> '') And (N <> '.') And (N <> '..') Then
    Begin
      If IsDirFd(D, L) Then
      Begin
        E := KillTree(D, L, Depth + 1);
        If E <> 0 Then
        Begin
          KillTree := E;
          Exit;
        End;
      End;
      E := DirDelete(D, Fd, I * 32, L);
      If E <> 0 Then
      Begin
        KillTree := E;
        Exit;
      End;
    End;
    Inc(I);
  End;
End;

Function UDelDir : LongInt;
Var E, D, Fd, PFd, Ep : LongInt; Last : String;
Begin
  If ArgN < 1 Then
  Begin
    UDelDir := E_BPNam;
    Exit;
  End;
  E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
  If E = 0 Then If Not IsDirFd(D, Fd) Or (Ep < 0) Then E := E_BPNam;
  If E = 0 Then
  Begin
    Say('Deleting directory file: ' + Arg[1]);
    E := KillTree(D, Fd, 0);
  End;
  If E = 0 Then E := DirDelete(D, PFd, Ep, Fd);
  DrvFlush(D);
  UDelDir := E;
End;

Function UMakDir : LongInt;
Var E, D, Fd, PFd, Ep : LongInt; Last : String;
Begin
  If ArgN < 1 Then
  Begin
    UMakDir := E_BPNam;
    Exit;
  End;
  E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
  If E = 0 Then
  Begin
    UMakDir := E_CEF;
    Exit;
  End;
  If (E <> E_PNNF) Or (Last = '') Then
  Begin
    UMakDir := E;
    Exit;
  End;
  Fd := DirCreate(D, PFd, Last, $BF);
  DrvFlush(D);
  If Fd < 0 Then UMakDir := -Fd Else UMakDir := 0;
End;

Function URename : LongInt;
Var E, D, Fd, PFd, Ep, K, E2 : LongInt; Last : String; Nm : Array[0..28] Of Byte;
Begin
  If ArgN < 2 Then
  Begin
    URename := E_BPNam;
    Exit;
  End;
  E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
  If (E = 0) And (Ep < 0) Then E := E_BPNam;
  If E = 0 Then If Not GoodName(Arg[2]) Then E := E_BNam;
  If E = 0 Then If DirFind(D, PFd, Arg[2], E2) >= 0 Then E := E_CEF;
  If E = 0 Then If Drv[D].RdOnly Then E := E_WP;
  If E <> 0 Then
  Begin
    URename := E;
    Exit;
  End;
  FillChar(Nm, SizeOf(Nm), 0);
  For K := 1 To Length(Arg[2]) Do Nm[K - 1] := Ord(Arg[2][K]);
  Nm[Length(Arg[2]) - 1] := Nm[Length(Arg[2]) - 1] Or $80;
  E := FileWrite(D, PFd, Ep, 29, LongInt(@Nm));
  DrvFlush(D);
  URename := E;
End;

Function UAttr : LongInt;
Var I, E, D, Fd, PFd, Ep, A, B : LongInt; Last, O : String; Neg, Quiet : Boolean;
Begin
  If ArgN < 1 Then
  Begin
    UAttr := E_BPNam;
    Exit;
  End;
  E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
  If E <> 0 Then
  Begin
    UAttr := E;
    Exit;
  End;
  A := DB(D, Fd * 256);
  Quiet := False;
  For I := 2 To ArgN Do
  Begin
    O := LoStr(Arg[I]);
    Neg := (O <> '') And (O[1] = '-');
    If Neg Then Delete(O, 1, 1);
    If O = 'a' Then
    Begin
      Quiet := True;
      Continue;
    End;
    If O = 'r' Then B := 1 Else If O = 'w' Then B := 2 Else If O = 'e' Then B := 4
    Else If O = 'pr' Then B := 8 Else If O = 'pw' Then B := $10 Else If O = 'pe' Then B := $20
    Else If O = 's' Then B := $40 Else B := 0;
    If B = 0 Then
    Begin
      UAttr := E_BPNam;
      Exit;
    End;
    If Neg Then A := A And Not B Else A := A Or B;
  End;
  If A <> DB(D, Fd * 256) Then
  Begin
    If Drv[D].RdOnly Then
    Begin
      UAttr := E_WP;
      Exit;
    End;
    DSet(D, Fd * 256, A);
    DrvFlush(D);
  End;
  If Not Quiet Then Say(AttrStr(A));
  UAttr := 0;
End;

Function UFree : LongInt;
Var D, Fd, PFd, Ep, E, Lg, F : LongInt; Last, N : String;
Begin
  D := Pr[PID_SHELL].DDrv;
  If ArgN >= 1 Then
  Begin
    E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
    If E <> 0 Then
    Begin
      UFree := E;
      Exit;
    End;
  End;
  If (D < 0) Or Not Drv[D].Mounted Then
  Begin
    UFree := E_NotRdy;
    Exit;
  End;
  N := DName(D, $1F, 32);
  Say('');
  If (DB(D, $1A) = 0) And (DB(D, $1B) = 0) Then
    Say('"' + N + '" created on: 00/00/00')
  Else
    Say('"' + N + '" created on: ' + IStr(1900 + DB(D, $1A)) + '/' + Z2Str(DB(D, $1B)) + '/' + Z2Str(DB(D, $1C)));
  Say('Capacity: ' + CStr(Drv[D].TotSec) + ' sectors (' + IStr(Drv[D].Bit) + '-sector clusters)');
  F := FreeSectors(D, Lg);
  Say(CStr(F) + ' free sectors, largest block ' + CStr(Lg) + ' sectors');
  UFree := 0;
End;

Procedure ModTypeText(T, A : LongInt);
Var S : String;
Begin
  Case T Shr 4 Of
    1 : S := 'Prog mod';
    2 : S := 'Subr mod';
    3 : S := 'Multi mod';
    4 : S := 'Data mod';
    $C : S := 'System mod';
    $D : S := 'File man';
    $E : S := 'Dev drvr';
    $F : S := 'Dev desc';
  Else
    S := 'Type $' + HexN(T Shr 4, 1);
  End;
  Case T And 15 Of
    0 : S := S + ', data';
    1 : S := S + ', 6809 obj';
    2 : S := S + ', BASIC09 I-code';
    3 : S := S + ', Pascal P-code';
  Else
    S := S + ', lang ' + IStr(T And 15);
  End;
  If (A And $80) <> 0 Then S := S + ', re-ent' Else S := S + ', non-share';
  S := S + ', R/O';
  Say(S);
End;

{ affiche l'en-tete du module a l'adresse Buf de l'hote }
Procedure IdentOne(Buf, Len : LongInt; Short : Boolean);
Var Sz, E, K, Crc, NOfs, T, A, Mem, Ex : LongInt; N, Mk : String;
Begin
  E := ModCheck(Buf, Len, Sz);
  Sz := (PeekB(Buf + 2) Shl 8) Or PeekB(Buf + 3);
  NOfs := (PeekB(Buf + 4) Shl 8) Or PeekB(Buf + 5);
  N := '';
  For K := 0 To 28 Do
  Begin
    If (NOfs + K >= Len) Or ((PeekB(Buf + NOfs + K) And $7F) < 32) Then Break;
    N := N + Chr(PeekB(Buf + NOfs + K) And $7F);
    If (PeekB(Buf + NOfs + K) And $80) <> 0 Then Break;
  End;
  T := PeekB(Buf + 6); A := PeekB(Buf + 7);
  Ex := (PeekB(Buf + 9) Shl 8) Or PeekB(Buf + 10);
  Mem := (PeekB(Buf + 11) Shl 8) Or PeekB(Buf + 12);
  If Sz <= Len Then Crc := (PeekB(Buf + Sz - 3) Shl 16) Or (PeekB(Buf + Sz - 2) Shl 8) Or PeekB(Buf + Sz - 1) Else Crc := 0;
  If Short Then
  Begin
    If E = 0 Then Mk := ' . ' Else Mk := ' ? ';
    Say(RStr(PeekB(Buf + NOfs + Length(N)), 4) + ' $' + Hex2(T) + ' $' + Hex2(A) + ' $' + HexN(Crc, 6) + Mk + N);
    Exit;
  End;
  Say('');
  Say('Header for:  ' + N);
  Say('Module size: $' + HexN(Sz, 4) + '  #' + IStr(Sz));
  If E = 0 Then Say('Module CRC:  $' + HexN(Crc, 6) + ' (Good)')
  Else If E = E_BMCRC Then Say('Module CRC:  $' + HexN(Crc, 6) + ' (Bad)')
  Else Say('Module CRC:  $' + HexN(Crc, 6) + ' (' + ErrText(E) + ')');
  Say('Hdr parity:  $' + Hex2(PeekB(Buf + 8)));
  If ((T Shr 4) = 1) Or ((T Shr 4) = 2) Or ((T Shr 4) >= $C) Then
  Begin
    Say('Exec. off:   $' + HexN(Ex, 4) + '  #' + IStr(Ex));
    Say('Data Size:   $' + HexN(Mem, 4) + '  #' + IStr(Mem));
  End;
  K := PeekB(Buf + NOfs + Length(N));
  Say('Edition:     $' + Hex2(K) + '    #' + IStr(K));
  Say('Ty/La At/Rv: $' + Hex2(T) + ' $' + Hex2(A));
  ModTypeText(T, A);
End;

Function UIdent : LongInt;
Var I, N, Ofs, Sz, Mi : LongInt; Mm, Short : Boolean; F : String;
Begin
  UIdent := 0;
  Mm := False; Short := False; F := '';
  For I := 1 To ArgN Do
    If LoStr(Arg[I]) = '-m' Then Mm := True
    Else If LoStr(Arg[I]) = '-s' Then Short := True
    Else F := Arg[I];
  If F = '' Then
  Begin
    UIdent := E_BPNam;
    Exit;
  End;
  If Mm Then
  Begin
    Mi := ModFind(F);
    If Mi < 0 Then
    Begin
      UIdent := E_MNF;
      Exit;
    End;
    For I := 0 To Md[Mi].Size - 1 Do IoBuf[I] := M9[Md[Mi].Addr + I];
    IdentOne(LongInt(@IoBuf), Md[Mi].Size, Short);
    Exit;
  End;
  N := ReadWhole(F, False);
  If N < 0 Then N := ReadWhole(F, True);
  If N < 0 Then
  Begin
    UIdent := -N;
    Exit;
  End;
  Ofs := 0;
  While Ofs + 13 <= N Do
  Begin
    If (IoBuf[Ofs] <> $87) Or (IoBuf[Ofs + 1] <> $CD) Then
    Begin
      If Ofs = 0 Then UIdent := E_BMID;
      Exit;
    End;
    IdentOne(LongInt(@IoBuf) + Ofs, N - Ofs, Short);
    Sz := (IoBuf[Ofs + 2] Shl 8) Or IoBuf[Ofs + 3];
    If Sz < 13 Then Exit;
    Ofs := Ofs + Sz;
  End;
End;

Function UMdir : LongInt;
Var I, Per, Col : LongInt; Ln : String; Ext : Boolean; Y, Mo, D, H, Mi, S : LongInt;
Begin
  Ext := (ArgN >= 1) And (LoStr(Arg[1]) = 'e');
  Os9Clock(Y, Mo, D, H, Mi, S);
  Say('');
  Say('  Module Directory at ' + Z2Str(H) + ':' + Z2Str(Mi) + ':' + Z2Str(S));
  If Ext Then
  Begin
    Say('');
    Say('Addr Size Typ Rev Use Module Name');
    Say('---- ---- --- --- --- ------------');
    For I := 0 To MaxMod - 1 Do
      If Md[I].Used Then
        Say(HexN(Md[I].Addr, 4) + ' ' + HexN(Md[I].Size, 4) + '  ' + Hex2(Md[I].TyLa) + '  ' + Hex2(Md[I].AtRv) + ' ' +
            RStr(Md[I].Links, 3) + ' ' + Md[I].Name);
    UMdir := 0;
    Exit;
  End;
  Per := MaxL(1, TCols Div 12);
  Ln := ''; Col := 0;
  For I := 0 To MaxMod - 1 Do
    If Md[I].Used Then
    Begin
      Inc(Col);
      If Col >= Per Then
      Begin
        Say(Ln + Md[I].Name);
        Ln := ''; Col := 0;
      End
      Else Ln := Ln + PadR(Md[I].Name, 12);
    End;
  If Ln <> '' Then Say(TrimS(Ln));
  UMdir := 0;
End;

Function StateText(P : LongInt) : String;
Begin
  Case Pr[P].State Of
    PS_ACTIVE : StateText := 'actv';
    PS_WAIT : StateText := 'wait';
    PS_SLEEP : StateText := 'slep';
    PS_INPUT, PS_PIPEW : StateText := 'i/o ';
    PS_DEAD : StateText := 'dead';
    PS_HOST : If P = PID_SHELL Then StateText := 'actv' Else StateText := 'wait';
  Else
    StateText := '    ';
  End;
End;

Function UProcs : LongInt;
Var P, M : LongInt;
Begin
  If TCols >= 64 Then
  Begin
    Say(' User #  Id  PId  Pty  State  Mem  Primary Module');
    Say('------- ---  ---  ---  -----  ---  --------------');
  End
  Else
  Begin
    Say(' Id PId Pty Stat Mem Module');
    Say('--- --- --- ---- --- ------');
  End;
  For P := 1 To MaxProc - 1 Do
    If Pr[P].State <> PS_FREE Then
    Begin
      M := Pr[P].MemPg;
      If TCols >= 64 Then
        Say(RStr(Pr[P].Uid, 7) + RStr(P, 4) + RStr(Pr[P].Parent, 5) + RStr(Pr[P].Prio, 5) + '  ' + StateText(P) + ' ' +
            RStr(M, 4) + '  ' + Pr[P].Name)
      Else
        Say(RStr(P, 3) + RStr(Pr[P].Parent, 4) + RStr(Pr[P].Prio, 4) + ' ' + StateText(P) + RStr(M, 4) + ' ' + Pr[P].Name);
    End;
  UProcs := 0;
End;

Function MonthName(M : LongInt) : String;
Begin
  Case M Of
    1 : MonthName := 'January';
    2 : MonthName := 'February';
    3 : MonthName := 'March';
    4 : MonthName := 'April';
    5 : MonthName := 'May';
    6 : MonthName := 'June';
    7 : MonthName := 'July';
    8 : MonthName := 'August';
    9 : MonthName := 'September';
    10 : MonthName := 'October';
    11 : MonthName := 'November';
    12 : MonthName := 'December';
  Else
    MonthName := '?';
  End;
End;

Function UDate : LongInt;
Var Y, Mo, D, H, Mi, S : LongInt; L : String;
Begin
  Os9Clock(Y, Mo, D, H, Mi, S);
  L := MonthName(Mo) + ' ' + IStr(D) + ', ' + IStr(Y);
  If (ArgN >= 1) And (LoStr(Arg[1]) = 't') Then L := L + '  ' + Z2Str(H) + ':' + Z2Str(Mi) + ':' + Z2Str(S);
  Say(L);
  UDate := 0;
End;

Function UDump : LongInt;
Var N, A, K, Per : LongInt; L, R : String;
Begin
  If ArgN < 1 Then
  Begin
    UDump := E_BPNam;
    Exit;
  End;
  N := ReadWhole(Arg[1], False);
  If N < 0 Then N := ReadWhole(Arg[1], True);
  If N < 0 Then
  Begin
    UDump := -N;
    Exit;
  End;
  If TCols >= 64 Then Per := 16 Else Per := 8;
  If Per = 16 Then
  Begin
    Say('');
    Say('Addr   0 1  2 3  4 5  6 7  8 9  A B  C D  E F  0 2 4 6 8 A C E');
    Say('----  ---- ---- ---- ---- ---- ---- ---- ----  ----------------');
  End;
  A := 0;
  While A < N Do
  Begin
    L := HexN(A, 4) + '  ';
    R := '';
    For K := 0 To Per - 1 Do
    Begin
      If A + K < N Then
      Begin
        L := L + Hex2(IoBuf[A + K]);
        If (IoBuf[A + K] >= 32) And (IoBuf[A + K] < 127) Then R := R + Chr(IoBuf[A + K]) Else R := R + '.';
      End
      Else L := L + '  ';
      If Odd(K) Then L := L + ' ';
    End;
    Say(L + ' ' + R);
    A := A + Per;
  End;
  UDump := 0;
End;

Function UCmp : LongInt;
Var N1, N2, K, Diff, M : LongInt; B1 : PBytes;
Begin
  If ArgN < 2 Then
  Begin
    UCmp := E_BPNam;
    Exit;
  End;
  N1 := ReadWhole(Arg[1], False);
  If N1 < 0 Then
  Begin
    UCmp := -N1;
    Exit;
  End;
  B1 := BigMem(65536);
  If B1 = Nil Then
  Begin
    UCmp := E_MemFul;
    Exit;
  End;
  Move(IoBuf, B1^[0], N1);
  N2 := ReadWhole(Arg[2], False);
  If N2 < 0 Then
  Begin
    BigFree(B1, 65536);
    UCmp := -N2;
    Exit;
  End;
  Say('');
  Say(' Differences');
  Say('(hex)   (dec)    #1 #2');
  Say('======= ======== == ==');
  M := MinL(N1, N2);
  Diff := 0;
  For K := 0 To M - 1 Do
    If B1^[K] <> IoBuf[K] Then
    Begin
      Inc(Diff);
      If Diff <= 40 Then Say(HexN(K, 7) + RStr(K, 9) + ' ' + Hex2(B1^[K]) + ' ' + Hex2(IoBuf[K]));
    End;
  BigFree(B1, 65536);
  Say('');
  Say('Bytes compared:   ' + HexN(M, 8));
  Say('Bytes different:  ' + HexN(Diff, 8));
  If N1 > N2 Then Say(Arg[1] + ' is longer')
  Else If N2 > N1 Then Say(Arg[2] + ' is longer');
  UCmp := 0;
End;

Function UMerge : LongInt;
Var I, N, Dn : LongInt;
Begin
  UMerge := 0;
  For I := 1 To ArgN Do
  Begin
    N := ReadWhole(Arg[I], False);
    If N < 0 Then
    Begin
      UMerge := -N;
      Exit;
    End;
    UMerge := SPWrite(UOut, LongInt(@IoBuf), N, False, Dn);
  End;
End;

Function UDisplay : LongInt;
Var I, V, Dn : LongInt; Bf : Array[0..31] Of Byte;
Begin
  For I := 1 To MinL(ArgN, 32) Do
  Begin
    If Not HexVal(Arg[I], V) Then
    Begin
      UDisplay := E_BPNam;
      Exit;
    End;
    Bf[I - 1] := V And 255;
  End;
  UDisplay := SPWrite(UOut, LongInt(@Bf), MinL(ArgN, 32), False, Dn);
End;

Function TmName(K : LongInt) : String;
Begin
  Case K Of
    1 : TmName := 'upc';
    2 : TmName := 'bso';
    3 : TmName := 'dlo';
    4 : TmName := 'eko';
    5 : TmName := 'alf';
    6 : TmName := 'nul';
    7 : TmName := 'pau';
    8 : TmName := 'pag';
    9 : TmName := 'bsp';
    10 : TmName := 'del';
    11 : TmName := 'eor';
    12 : TmName := 'eof';
    13 : TmName := 'reprint';
    14 : TmName := 'dup';
    15 : TmName := 'psc';
    16 : TmName := 'abort';
    17 : TmName := 'quit';
    18 : TmName := 'bse';
    19 : TmName := 'bell';
  Else
    TmName := '';
  End;
End;

Function UTmode : LongInt;
Var I, K, V, P, S : LongInt; L, O, Nm : String; Found : Boolean;
Begin
  S := ShTerm;
  If ArgN = 0 Then
  Begin
    L := '';
    For K := 1 To 19 Do
    Begin
      If K <= 8 Then O := TmName(K) + '=' + IStr(SP[S].Opt[K]) Else O := TmName(K) + '=' + Hex2(SP[S].Opt[K]);
      If Length(L) + Length(O) + 1 > TCols - 1 Then
      Begin
        Say(L);
        L := '';
      End;
      If L <> '' Then L := L + ' ';
      L := L + O;
    End;
    If L <> '' Then Say(L);
    UTmode := 0;
    Exit;
  End;
  For I := 1 To ArgN Do
  Begin
    O := LoStr(Arg[I]);
    P := Pos('=', O);
    If P = 0 Then
    Begin
      V := 1;
      If (O <> '') And (O[1] = '-') Then
      Begin
        V := 0;
        Delete(O, 1, 1);
      End;
      Nm := O;
    End
    Else
    Begin
      Nm := Copy(O, 1, P - 1);
      If Not HexVal(Copy(O, P + 1, 9), V) Then V := 0;
      If (Nm = 'pag') Or (Nm = 'upc') Or (Nm = 'bso') Or (Nm = 'eko') Or (Nm = 'alf') Or (Nm = 'pau') Or
         (Nm = 'nul') Or (Nm = 'dlo') Then V := SVal(Copy(O, P + 1, 9), 0);
    End;
    { noms longs de tmode (OS-9) : pause, echo, lf, null, bsb, bsl, int, qut }
    If Nm = 'pause' Then Nm := 'pau'
    Else If Nm = 'echo' Then Nm := 'eko'
    Else If Nm = 'lf' Then Nm := 'alf'
    Else If Nm = 'null' Then Nm := 'nul'
    Else If Nm = 'bsb' Then Nm := 'bso'
    Else If Nm = 'bsl' Then Nm := 'dlo'
    Else If Nm = 'int' Then Nm := 'abort'
    Else If Nm = 'qut' Then Nm := 'quit';
    Found := False;
    For K := 1 To 19 Do
      If TmName(K) = Nm Then
      Begin
        SP[S].Opt[K] := V And 255;
        Found := True;
      End;
    If Not Found Then
    Begin
      UTmode := E_BPNam;
      Exit;
    End;
  End;
  UTmode := 0;
End;

{ setime aa/mm/jj hh:mm:ss (ou aa mm jj hh mm ss) }
Function SetimeText(T : String) : LongInt;
Var V : Array[0..5] Of LongInt; N, K : LongInt; W : String;
Begin
  N := 0; W := '';
  For K := 1 To Length(T) + 1 Do
    If (K <= Length(T)) And (T[K] >= '0') And (T[K] <= '9') Then W := W + T[K]
    Else If W <> '' Then
    Begin
      If N < 6 Then V[N] := SVal(W, 0);
      Inc(N);
      W := '';
    End;
  If N < 5 Then
  Begin
    SetimeText := E_BPNam;
    Exit;
  End;
  If N = 5 Then V[5] := 0;
  If V[0] >= 1900 Then V[0] := V[0] - 1900 Else If V[0] < 50 Then V[0] := V[0] + 100;
  SetOs9Clock(V[0] + 1900, V[1], V[2], V[3], V[4], V[5]);
  SetimeText := 0;
End;

Procedure Help;
Begin
  Say('Commandes du shell :');
  Say(' chd chx ex kill setpr w p -p t -t');
  Say(' x -x * (commentaire)');
  Say('Utilitaires :');
  Say(' attr build cmp copy date del');
  Say(' deldir dir display dump echo free');
  Say(' ident link list load makdir mdir');
  Say(' merge printerr procs pwd pxd');
  Say(' rename setime sleep tmode unlink');
  Say('OS2-Zero : mount help cls bye');
  If Level2 Then
  Begin
    Say('Level II : gshell (Multi-Vue),');
    Say(' control -e (environnement)');
  End;
  Say('Syntaxe : cmd params <entr'#130'e');
  Say(' >sortie >>erreurs #8K ; & !');
  Say('Programmes 6809 : /D0/CMDS');
  Say(' (bonjour compte table heure');
  Say('  devine majus lanceur)');
  Say('mount /D1 C:\CHEMIN\IMAGE.OS9');
  Say('mount -n /D2 C:\NOUVEAU.OS9');
  Say('mount -u /D1');
End;

Function UMount : LongInt;
Var D, E, I : LongInt; Nw : Boolean; Dv, F : String;
Begin
  UMount := 0;
  If ArgN = 0 Then
  Begin
    For D := 0 To NDrv - 1 Do
      If Drv[D].Mounted Then
      Begin
        If Drv[D].RdOnly Then F := ' (lecture seule)' Else F := '';
        If Drv[D].Host = '' Then Say('/D' + Chr(48 + D) + ' (en m'#130'moire)' + F)
        Else Say('/D' + Chr(48 + D) + ' ' + Drv[D].Host + F);
      End
      Else Say('/D' + Chr(48 + D) + ' -');
    Exit;
  End;
  Nw := False; Dv := ''; F := '';
  For I := 1 To ArgN Do
    If LoStr(Arg[I]) = '-n' Then Nw := True
    Else If LoStr(Arg[I]) = '-u' Then F := '-'
    Else If Dv = '' Then Dv := UpStr(Arg[I])
    Else F := Arg[I];
  If (Length(Dv) <> 3) Or (Dv[1] <> '/') Or (Dv[2] <> 'D') Or (Dv[3] < '0') Or (Dv[3] > Chr(47 + NDrv)) Then
  Begin
    UMount := E_Unit;
    Exit;
  End;
  D := Ord(Dv[3]) - 48;
  If F = '-' Then
  Begin
    If D = 0 Then UMount := E_ModBsy Else DrvUnmount(D);
    Exit;
  End;
  If F = '' Then
  Begin
    UMount := E_BPNam;
    Exit;
  End;
  If D = 0 Then
  Begin
    UMount := E_ModBsy;
    Exit;
  End;
  If Nw Then
  Begin
    E := DrvFormat(D, 1440, 'Disque OS2-Zero', F);
    If E = 0 Then DrvFlush(D);
  End
  Else E := DrvMount(D, F);
  If (E = 0) And (Pr[PID_SHELL].DDrv = D) Then
  Begin
    Pr[PID_SHELL].DFd := Drv[D].RootFD;
    Pr[PID_SHELL].DName := '/D' + Chr(48 + D);
  End;
  UMount := E;
End;

{ ---------------------------------------------- execution des commandes }

Procedure ShCloseCmd(PIn, POut, PErr : LongInt);
Begin
  SPClose(PIn); SPClose(POut); SPClose(PErr);
End;

{ commence un fichier de procedure }
Function PfPush(D, Fd : LongInt) : LongInt;
Begin
  If PfN >= MaxPf Then
  Begin
    PfPush := E_PthFul;
    Exit;
  End;
  PfD[PfN] := D; PfFd[PfN] := Fd; PfPos[PfN] := 0;
  Inc(PfN);
  PfPush := 0;
End;

{ ligne suivante du fichier de procedure en cours ; False a la fin }
Function PfNext(Var L : String) : Boolean;
Var N, K, Sz : LongInt; Bf : Array[0..255] Of Byte;
Begin
  PfNext := False;
  L := '';
  If PfN = 0 Then Exit;
  Sz := FdSize(PfD[PfN - 1], PfFd[PfN - 1]);
  If PfPos[PfN - 1] >= Sz Then Exit;
  N := FileRead(PfD[PfN - 1], PfFd[PfN - 1], PfPos[PfN - 1], MinL(256, Sz - PfPos[PfN - 1]), LongInt(@Bf));
  K := 0;
  While (K < N) And (Bf[K] <> 13) And (Bf[K] <> 10) Do
  Begin
    If Bf[K] >= 32 Then L := L + Chr(Bf[K]);
    Inc(K);
  End;
  If (K < N) And (Bf[K] = 13) And (K + 1 < N) And (Bf[K + 1] = 10) Then Inc(K);
  PfPos[PfN - 1] := PfPos[PfN - 1] + K + 1;
  PfNext := True;
End;

{ lance un module (index Mi) comme fils du shell }
Function ShFork(Mi : LongInt; Params : String; PIn, POut, PErr, MemK : LongInt) : LongInt;
Var Bf : Array[0..259] Of Byte; K, Extra, A, Base : LongInt;
Begin
  For K := 1 To Length(Params) Do Bf[K - 1] := Ord(Params[K]);
  Bf[Length(Params)] := 13;
  Extra := 0;
  If MemK > 0 Then
  Begin
    A := Md[Mi].Addr;
    Base := (((M9[A + 11] Shl 8) Or M9[A + 12]) + Length(Params) + 1 + 255) Div 256;
    Extra := MaxL(0, MemK * 4 - Base);
  End;
  ShFork := ProcStart(PID_SHELL, Mi, LongInt(@Bf), Length(Params) + 1, Extra, PIn, POut, PErr);
End;

{ execute une commande : rend le numero du processus lance (> 0), 0 si
  elle est terminee, ou -(code d'erreur) }
Function ShExec(Name, Params : String; PIn, POut, PErr, MemK : LongInt) : LongInt;
Var L, Last, T : String; E, I, P, D, Fd, PFd, Ep : LongInt;
Begin
  ShExec := 0;
  L := LoStr(Name);
  UIn := PIn; UOut := POut; UErr := PErr;
  SplitArgs(Params);
  E := -1;
  { commandes du shell }
  If L = 'chd' Then
  Begin
    If ArgN < 1 Then E := E_BPNam
    Else
    Begin
      E := UFind(Arg[1], False, D, Fd, PFd, Ep, Last);
      If E = 0 Then If Not IsDirFd(D, Fd) Then E := E_BPNam;
      If E = 0 Then
      Begin
        Pr[PID_SHELL].DDrv := D; Pr[PID_SHELL].DFd := Fd;
        Pr[PID_SHELL].DName := NewDirName(Pr[PID_SHELL].DName, Arg[1]);
      End;
    End;
  End
  Else If L = 'chx' Then
  Begin
    If ArgN < 1 Then E := E_BPNam
    Else
    Begin
      E := UFind(Arg[1], True, D, Fd, PFd, Ep, Last);
      If E = 0 Then If Not IsDirFd(D, Fd) Then E := E_BPNam;
      If E = 0 Then
      Begin
        Pr[PID_SHELL].XDrv := D; Pr[PID_SHELL].XFd := Fd;
        Pr[PID_SHELL].XName := NewDirName(Pr[PID_SHELL].XName, Arg[1]);
      End;
    End;
  End
  Else If (L = 'bye') Or ((L = 'ex') And (ArgN = 0)) Then
  Begin
    QuitReq := True;
    E := 0;
  End
  Else If L = 'ex' Then
  Begin
    ShExQuit := True;
    T := TrimS(Params);
    P := Pos(' ', T);
    If P = 0 Then ShExec := ShExec(T, '', PIn, POut, PErr, MemK)
    Else ShExec := ShExec(Copy(T, 1, P - 1), Copy(T, P + 1, 255), PIn, POut, PErr, MemK);
    Exit;
  End
  Else If L = 'kill' Then
  Begin
    If ArgN < 1 Then E := E_BPNam
    Else
    Begin
      P := SVal(Arg[1], -1);
      If (P < 3) Or (P >= MaxProc) Then E := E_IPrcID
      Else If (Pr[P].State = PS_FREE) Or (Pr[P].State = PS_DEAD) Then E := E_IPrcID
      Else
      Begin
        ProcSignal(P, 0);
        E := 0;
      End;
    End;
  End
  Else If L = 'setpr' Then
  Begin
    P := -1;
    If ArgN >= 2 Then P := SVal(Arg[1], -1);
    If (P < 3) Or (P >= MaxProc) Then E := E_IPrcID
    Else If Pr[P].State = PS_FREE Then E := E_IPrcID
    Else
    Begin
      Pr[P].Prio := MaxL(1, MinL(255, SVal(Arg[2], 128)));
      E := 0;
    End;
  End
  Else If (L = 'w') Or (L = 'wait') Then
  Begin
    ShState := SH_WAITANY;
    E := 0;
  End
  Else If L = 'p' Then Begin ShPrompt := True; E := 0; End
  Else If L = '-p' Then Begin ShPrompt := False; E := 0; End
  Else If L = 't' Then Begin ShEcho := True; E := 0; End
  Else If L = '-t' Then Begin ShEcho := False; E := 0; End
  Else If L = 'x' Then Begin ShAbort := True; E := 0; End
  Else If L = '-x' Then Begin ShAbort := False; E := 0; End
  Else If L = 'cls' Then Begin SPStr(UOut, Chr(12)); E := 0; End
  Else If L = 'mount' Then E := UMount
  Else If (L = 'gshell') And Level2 Then
  Begin
    { Multi-Vue : le frontal prend l'ecran ; le shell attend }
    GuiEnter := True;
    E := 0;
  End
  Else If (L = 'control') And Level2 Then
  Begin
    { control -e : reglages de l'environnement (couleurs, souris) ;
      sans -e : le panneau de controle est dans le menu OS-9 de
      Multi-Vue }
    If (ArgN >= 1) And (LoStr(Arg[1]) = '-e') Then EnvLoaded := True
    Else Say('control : panneau de contr'#147'le de Multi-Vue (gshell, menu OS-9) ; control -e : environnement');
    E := 0;
  End
  Else If (L = 'help') Or (L = 'aide') Then Begin Help; E := 0; End;
  If E >= 0 Then
  Begin
    ShCloseCmd(PIn, POut, PErr);
    ShExec := -E;
    Exit;
  End;
  { module deja en memoire }
  If Pos('/', Name) = 0 Then
  Begin
    I := ModFind(Name);
    If I >= 0 Then
      If Not Md[I].Sys And ((Md[I].TyLa And $F0) = $10) Then
      Begin
        P := ShFork(I, Params, PIn, POut, PErr, MemK);
        If P < 0 Then ShCloseCmd(PIn, POut, PErr);
        ShExec := P;
        Exit;
      End;
  End;
  { utilitaires ecrits en Pascal }
  E := -1;
  If L = 'dir' Then E := UDir
  Else If L = 'list' Then E := UList
  Else If L = 'copy' Then E := UCopy
  Else If L = 'del' Then E := UDel
  Else If L = 'deldir' Then E := UDelDir
  Else If L = 'makdir' Then E := UMakDir
  Else If L = 'rename' Then E := URename
  Else If L = 'attr' Then E := UAttr
  Else If L = 'free' Then E := UFree
  Else If L = 'ident' Then E := UIdent
  Else If L = 'mdir' Then E := UMdir
  Else If L = 'procs' Then E := UProcs
  Else If L = 'date' Then E := UDate
  Else If L = 'dump' Then E := UDump
  Else If L = 'cmp' Then E := UCmp
  Else If L = 'merge' Then E := UMerge
  Else If L = 'display' Then E := UDisplay
  Else If L = 'tmode' Then E := UTmode
  Else If L = 'echo' Then Begin Say(TrimS(Params)); E := 0; End
  Else If L = 'pwd' Then Begin Say(Pr[PID_SHELL].DName); E := 0; End
  Else If L = 'pxd' Then Begin Say(Pr[PID_SHELL].XName); E := 0; End
  Else If L = 'printerr' Then Begin PrintErr := True; E := 0; End
  Else If L = 'load' Then
  Begin
    If ArgN < 1 Then E := E_BPNam
    Else
    Begin
      E := ModLoadFile(Arg[1], Pr[PID_SHELL].XDrv, Pr[PID_SHELL].XFd, I);
      If E = E_PNNF Then E := ModLoadFile(Arg[1], Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, I);
    End;
  End
  Else If L = 'link' Then
  Begin
    E := 0;
    For P := 1 To ArgN Do
    Begin
      I := ModFind(Arg[P]);
      If I < 0 Then E := E_MNF Else Inc(Md[I].Links);
    End;
  End
  Else If L = 'unlink' Then
  Begin
    E := 0;
    For P := 1 To ArgN Do
    Begin
      I := ModFind(Arg[P]);
      If I < 0 Then E := E_MNF Else ModUnlink(I);
    End;
  End
  Else If L = 'setime' Then
  Begin
    If ArgN = 0 Then
    Begin
      SPStr(UOut, 'yy/mm/dd hh:mm:ss  Time ? ');
      ShState := SH_SETIME;
      E := 0;
    End
    Else E := SetimeText(Params);
  End
  Else If L = 'sleep' Then
  Begin
    ShUntil := NowMs + (SVal(TrimS(Params), 0) * 1000) Div 60;
    ShState := SH_SLEEP;
    E := 0;
  End
  Else If L = 'build' Then
  Begin
    If ArgN < 1 Then E := E_BPNam
    Else
    Begin
      ShBuild := SPOpenName(Arg[1], 2, Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, True, $0B);
      If ShBuild < 0 Then E := -ShBuild
      Else
      Begin
        SPStr(UOut, '? ');
        ShState := SH_BUILD;
        E := 0;
      End;
    End;
  End;
  If E >= 0 Then
  Begin
    ShCloseCmd(PIn, POut, PErr);
    ShExec := -E;
    Exit;
  End;
  { fichier du repertoire d'execution (ou chemin), sinon du repertoire
    de donnees : module ou fichier de procedure }
  E := ModLoadFile(Name, Pr[PID_SHELL].XDrv, Pr[PID_SHELL].XFd, I);
  D := Pr[PID_SHELL].XDrv; Fd := Pr[PID_SHELL].XFd;
  If (E = E_PNNF) Or (E = E_NotRdy) Then
  Begin
    E := ModLoadFile(Name, Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, I);
    D := Pr[PID_SHELL].DDrv; Fd := Pr[PID_SHELL].DFd;
  End;
  { en dernier recours (propre a OS2-Zero) : /D0/CMDS, ou sont les
    exemples, quand le repertoire d'execution est sur une autre image }
  If ((E = E_PNNF) Or (E = E_NotRdy)) And (Pos('/', Name) = 0) And (Pr[PID_SHELL].XDrv <> 0) Then
  Begin
    E := ModLoadFile('/D0/CMDS/' + Name, 0, Drv[0].RootFD, I);
    If E <> 0 Then E := E_PNNF;
  End;
  If E = 0 Then
  Begin
    P := ShFork(I, Params, PIn, POut, PErr, MemK);
    ModUnlink(I);
    If P < 0 Then ShCloseCmd(PIn, POut, PErr);
    ShExec := P;
    Exit;
  End;
  If (E = E_BMID) Or (E = E_BMHP) Then
  Begin
    { fichier texte : fichier de procedure }
    If PathFind(Name, D, Fd, D, Fd, PFd, Ep, Last) = 0 Then E := PfPush(D, Fd);
  End;
  ShCloseCmd(PIn, POut, PErr);
  ShExec := -E;
End;

{ ouvre la redirection N (Kind 0 entree, 1 sortie, 2 erreurs) }
Function ShRedir(N : String; Kind : LongInt) : LongInt;
Var D, Fd, E : LongInt;
Begin
  If (UpStr(N) = '/TERM') Or (UpStr(N) = '/NIL') Or (UpStr(N) = '/T1') Then
  Begin
    ShRedir := SPOpenName(N, 3, 0, 0, False, 0);
    Exit;
  End;
  If Kind = 0 Then
  Begin
    ShRedir := SPOpenName(N, 1, Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, False, 0);
    Exit;
  End;
  E := UCreate(N, True, D, Fd);
  If E <> 0 Then
  Begin
    ShRedir := -E;
    Exit;
  End;
  ShRedir := SPOpenName(N, 2, Pr[PID_SHELL].DDrv, Pr[PID_SHELL].DFd, False, 0);
End;

Procedure ShError(E : LongInt);
Begin
  If (E = 0) Or (E = 2) Or (E = 3) Then Exit;
  WriteErr(ShTerm, E);
  If (PfN > 0) And ShAbort Then
  Begin
    PfN := 0;
    ShLine := '';
  End;
End;

Function Pid3(P : LongInt) : String;
Begin
  Pid3 := Chr(48 + P Div 100) + Chr(48 + (P Div 10) Mod 10) + Chr(48 + P Mod 10);
End;

{ une commande de la ligne (elements separes par !) }
Procedure ShPipeline(Seg : String; Bg : Boolean);
Var Elem : Array[0..7] Of String; NE, K, I, PIn, POut, PErr, Prev, MemK, R : LongInt;
    W, Name, Params, S, RIn, ROut, RErr : String; Started : Array[0..7] Of LongInt; NS : LongInt;
Begin
  NE := 0; W := '';
  For K := 1 To Length(Seg) + 1 Do
    If (K > Length(Seg)) Or (Seg[K] = '!') Then
    Begin
      If NE < 8 Then
      Begin
        Elem[NE] := TrimS(W);
        Inc(NE);
      End;
      W := '';
    End
    Else W := W + Seg[K];
  Prev := -1; NS := 0;
  For I := 0 To NE - 1 Do
  Begin
    { mots : nom, parametres et redirections }
    S := Elem[I];
    Name := ''; Params := ''; RIn := ''; ROut := ''; RErr := ''; MemK := 0;
    While S <> '' Do
    Begin
      While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
      If S = '' Then Break;
      K := Pos(' ', S);
      If K = 0 Then K := Length(S) + 1;
      W := Copy(S, 1, K - 1);
      Delete(S, 1, K);
      If (W = '<') Or (W = '>') Or (W = '>>') Then
      Begin
        While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
        K := Pos(' ', S);
        If K = 0 Then K := Length(S) + 1;
        W := W + Copy(S, 1, K - 1);
        Delete(S, 1, K);
      End;
      If Copy(W, 1, 2) = '>>' Then RErr := Copy(W, 3, 200)
      Else If W[1] = '>' Then ROut := Copy(W, 2, 200)
      Else If W[1] = '<' Then RIn := Copy(W, 2, 200)
      Else If (W[1] = '#') And (Length(W) > 1) Then
      Begin
        If UpCase(W[Length(W)]) = 'K' Then MemK := SVal(Copy(W, 2, Length(W) - 2), 0)
        Else MemK := (SVal(Copy(W, 2, 10), 0) + 3) Div 4;
      End
      Else If Name = '' Then Name := W
      Else If Params = '' Then Params := W
      Else Params := Params + ' ' + W;
    End;
    If Name = '' Then Continue;
    { chemins de la commande }
    If RIn <> '' Then
    Begin
      PIn := ShRedir(RIn, 0);
      If Prev >= 0 Then SPClose(Prev);
      Prev := -1;
      If PIn < 0 Then
      Begin
        ShError(-PIn);
        Exit;
      End;
    End
    Else If Prev >= 0 Then PIn := Prev
    Else
    Begin
      PIn := ShTerm;
      SPDup(PIn);
    End;
    Prev := -1;
    If ROut <> '' Then POut := ShRedir(ROut, 1)
    Else If I < NE - 1 Then
    Begin
      POut := SPNew(PK_PIPE);
      If POut >= 0 Then
      Begin
        SP[POut].PBuf := BigMem(PipeSz);
        SP[POut].Name := 'Pipe';
        Prev := POut;
        SPDup(POut);
      End
      Else POut := -E_PthFul;
    End
    Else
    Begin
      POut := ShTerm;
      SPDup(POut);
    End;
    If POut < 0 Then
    Begin
      SPClose(PIn);
      ShError(-POut);
      Exit;
    End;
    If RErr <> '' Then PErr := ShRedir(RErr, 2)
    Else
    Begin
      PErr := ShTerm;
      SPDup(PErr);
    End;
    If PErr < 0 Then
    Begin
      SPClose(PIn); SPClose(POut);
      If Prev >= 0 Then SPClose(Prev);
      ShError(-PErr);
      Exit;
    End;
    R := ShExec(Name, Params, PIn, POut, PErr, MemK);
    If R > 0 Then
    Begin
      If NS < 8 Then
      Begin
        Started[NS] := R;
        Inc(NS);
      End;
    End
    Else If R < 0 Then
    Begin
      ShError(-R);
      Break;
    End;
  End;
  If Prev >= 0 Then SPClose(Prev);
  If NS = 0 Then Exit;
  If Bg Then
  Begin
    SPLine(ShTerm, '&' + Pid3(Started[NS - 1]));
    Exit;
  End;
  For K := 0 To NS - 1 Do ShFg[K] := Started[K];
  ShFgN := NS;
  For K := 0 To 31 Do ShSaveOpt[K] := SP[ShTerm].Opt[K];
  ShState := SH_WAIT;
End;

{ commande suivante de ShLine (separateurs ; et &) }
Procedure ShRunNext;
Var K : LongInt; Seg : String; Bg : Boolean;
Begin
  K := 1;
  While (K <= Length(ShLine)) And (ShLine[K] <> ';') And (ShLine[K] <> '&') Do Inc(K);
  Seg := TrimS(Copy(ShLine, 1, K - 1));
  Bg := False;
  If K <= Length(ShLine) Then Bg := ShLine[K] = '&';
  Delete(ShLine, 1, K);
  If Seg = '' Then Exit;
  If Seg[1] = '*' Then Exit;
  ShPipeline(Seg, Bg);
End;

{ recupere les fils morts du shell (en arriere-plan) }
Procedure ShReap;
Var P, K : LongInt; Fg : Boolean;
Begin
  For P := 3 To MaxProc - 1 Do
    If (Pr[P].State = PS_DEAD) And (Pr[P].Parent = PID_SHELL) Then
    Begin
      Fg := False;
      For K := 0 To ShFgN - 1 Do
        If ShFg[K] = P Then Fg := True;
      If Not Fg And (ShState <> SH_WAITANY) Then Pr[P].State := PS_FREE;
    End;
End;

Function ShChildren : Boolean;
Var P : LongInt;
Begin
  ShChildren := False;
  For P := 3 To MaxProc - 1 Do
    If (Pr[P].State <> PS_FREE) And (Pr[P].State <> PS_DEAD) And (Pr[P].Parent = PID_SHELL) Then
    Begin
      ShChildren := True;
      Exit;
    End;
End;

Procedure HistAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If HistN > 0 Then
    If Hist[HistN - 1] = S Then
    Begin
      HistPos := HistN;
      Exit;
    End;
  If HistN = MaxHist Then
  Begin
    For K := 1 To MaxHist - 1 Do Hist[K - 1] := Hist[K];
    Dec(HistN);
  End;
  Hist[HistN] := S;
  Inc(HistN);
  HistPos := HistN;
End;

{ fleches haut et bas a l'invite du shell }
Procedure ShHistory(Dir : LongInt);
Begin
  If (LeOwner <> PID_SHELL) Or LeDone Or (HistN = 0) Or (ShState <> SH_READ) Then Exit;
  HistPos := HistPos + Dir;
  If HistPos < 0 Then HistPos := 0;
  If HistPos >= HistN Then
  Begin
    HistPos := HistN;
    LeSet('');
  End
  Else LeSet(Hist[HistPos]);
End;

{ Ctrl+C / Ctrl+E : signal au dernier utilisateur du terminal }
Procedure TermSignal(Sig : LongInt);
Var P, K : LongInt;
Begin
  P := LastTermPid;
  If (P >= 3) And (P < MaxProc) Then
    If (Pr[P].State <> PS_FREE) And (Pr[P].State <> PS_DEAD) Then
    Begin
      Pr[P].Sig := Sig;
      Exit;
    End;
  If ShState = SH_WAIT Then
  Begin
    For K := 0 To ShFgN - 1 Do ProcSignal(ShFg[K], Sig);
    Exit;
  End;
  If (ShState = SH_SLEEP) Or (ShState = SH_WAITANY) Or (PfN > 0) Then
  Begin
    PfN := 0;
    ShLine := '';
    ShState := SH_PROMPT;
    TermLn('');
  End;
End;

{ un pas du shell (appele a chaque tour de la boucle) }
Procedure ShellStep;
Var G, K, P, Code, Dn : LongInt; L : String; Alive, Any : Boolean; Bf : Array[0..259] Of Byte;
Begin
  For G := 1 To 64 Do
  Begin
    If QuitReq Then Exit;
    ShReap;
    Case ShState Of
      SH_PROMPT :
        Begin
          If ShLine <> '' Then
          Begin
            ShRunNext;
            Continue;
          End;
          If ShExQuit Then
          Begin
            QuitReq := True;
            Exit;
          End;
          If PfN > 0 Then
          Begin
            If PfNext(L) Then
            Begin
              If ShEcho Then TermLn(L);
              ShLine := L;
              If ShLine = '' Then ShLine := ' ';
            End
            Else Dec(PfN);
            Continue;
          End;
          If PendCmd <> '' Then
          Begin
            ShLine := PendCmd;
            PendCmd := '';
            Continue;
          End;
          If GuiEnter Then Exit;
          If GuiOn Then
          Begin
            { Multi-Vue : commande lancee par un double clic }
            If GuiCmd <> '' Then
            Begin
              ShLine := GuiCmd;
              GuiCmd := '';
              GuiRun := True;
              GuiDone := False;
              Continue;
            End;
            If GuiRun Then
            Begin
              GuiRun := False;
              GuiDone := True;
            End;
            Exit;
          End;
          If PendTyped <> '' Then
          Begin
            K := Pos(#13, PendTyped);
            If K = 0 Then K := Length(PendTyped) + 1;
            L := Copy(PendTyped, 1, K - 1);
            Delete(PendTyped, 1, K);
            If CurX <> 0 Then TermLn('');
            If ShPrompt Then SPStr(ShTerm, 'OS9: ');
            TermLn(L);
            HistAdd(L);
            ShLine := L;
            If ShLine = '' Then ShLine := ' ';
            Continue;
          End;
          If CurX <> 0 Then TermLn('');
          If ShPrompt Then SPStr(ShTerm, 'OS9: ');
          LeStart(PID_SHELL, ShTerm);
          ShState := SH_READ;
          HistPos := HistN;
        End;
      SH_READ, SH_BUILD, SH_SETIME :
        Begin
          If LeOwner = 0 Then LeStart(PID_SHELL, ShTerm);
          If LeOwner <> PID_SHELL Then Exit;
          LePump;
          If Not LeDone Then Exit;
          L := LeBuf;
          LeOwner := 0;
          LeDone := False;
          If ShState = SH_READ Then
          Begin
            HistAdd(TrimS(L));
            ShLine := L;
            ShState := SH_PROMPT;
          End
          Else If ShState = SH_SETIME Then
          Begin
            ShState := SH_PROMPT;
            If TrimS(L) <> '' Then ShError(SetimeText(L));
          End
          Else If L = '' Then
          Begin
            SPClose(ShBuild);
            ShState := SH_PROMPT;
          End
          Else
          Begin
            For K := 1 To Length(L) Do Bf[K - 1] := Ord(L[K]);
            Bf[Length(L)] := 13;
            Code := SPWrite(ShBuild, LongInt(@Bf), Length(L) + 1, False, Dn);
            If Code <> 0 Then
            Begin
              SPClose(ShBuild);
              ShState := SH_PROMPT;
              ShError(Code);
            End
            Else
            Begin
              SPStr(ShTerm, '? ');
              LeStart(PID_SHELL, ShTerm);
            End;
          End;
        End;
      SH_WAIT :
        Begin
          Alive := False;
          For K := 0 To ShFgN - 1 Do
          Begin
            P := ShFg[K];
            If (Pr[P].State <> PS_FREE) And (Pr[P].State <> PS_DEAD) Then Alive := True;
          End;
          If Alive Then Exit;
          Code := 0;
          For K := 0 To ShFgN - 1 Do
          Begin
            P := ShFg[K];
            If Pr[P].State = PS_DEAD Then
            Begin
              If Pr[P].ExitCode <> 0 Then Code := Pr[P].ExitCode;
              Pr[P].State := PS_FREE;
            End;
          End;
          ShFgN := 0;
          For K := 0 To 31 Do SP[ShTerm].Opt[K] := ShSaveOpt[K];
          If LeOwner >= 3 Then
          Begin
            LeOwner := 0;
            LeDone := False;
          End;
          If SysErr <> '' Then
          Begin
            If CurX <> 0 Then TermLn('');
            TermLn(SysErr);
            SysErr := '';
          End;
          ShState := SH_PROMPT;
          ShError(Code);
        End;
      SH_SLEEP :
        If NowMs - ShUntil >= 0 Then ShState := SH_PROMPT Else Exit;
      SH_WAITANY :
        Begin
          Any := False;
          For P := 3 To MaxProc - 1 Do
            If (Pr[P].Parent = PID_SHELL) And (Pr[P].State = PS_DEAD) Then
            Begin
              Any := True;
              Pr[P].State := PS_FREE;
            End;
          If Any Or Not ShChildren Then ShState := SH_PROMPT Else Exit;
        End;
    End;
  End;
End;

{ ==================================================================== }
{ Disque /D0 : programmes d'exemple (modules 6809) et leurs sources    }
{ ==================================================================== }

{ modules assembles par l'assembleur OS-9 de DEV-COOLS (ASM.PAS) a
  partir des sources ecrites plus bas (fichiers /D0/SRC/*.a) }
Const
  SmpN = 7;
  SmpBytes : Array[0..2166] Of Byte = (
    $87, $CD, $00, $FB, $00, $0D, $11, $81, $D3, $00, $4A, $00, $CC, $62, $6F, $6E, $6A, $6F,
    $75, $F2, $01, $42, $6F, $6E, $6A, $6F, $75, $72, $20, $21, $20, $4F, $53, $2D, $39, $20,
    $74, $6F, $75, $72, $6E, $65, $20, $65, $6E, $20, $50, $61, $73, $63, $61, $6C, $0D, $73,
    $75, $72, $20, $6C, $65, $20, $36, $38, $42, $30, $39, $45, $20, $65, $6D, $75, $6C, $65,
    $2E, $0D, $30, $8D, $FF, $C7, $17, $00, $8E, $30, $8D, $FF, $E0, $17, $00, $87, $5F, $10,
    $3F, $06, $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6, $CC, $00, $00, $ED, $40, $E6,
    $84, $C0, $30, $25, $1C, $C1, $09, $22, $18, $30, $01, $34, $04, $EC, $40, $58, $49, $ED,
    $40, $58, $49, $58, $49, $E3, $40, $EB, $E0, $89, $00, $ED, $40, $20, $DE, $EC, $40, $39,
    $34, $20, $31, $8D, $00, $3F, $6F, $42, $6F, $43, $10, $A3, $A4, $25, $06, $A3, $A4, $6C,
    $43, $20, $F5, $6D, $43, $26, $10, $6D, $42, $26, $0C, $34, $06, $EC, $A4, $10, $83, $00,
    $01, $35, $06, $26, $0C, $34, $02, $A6, $43, $8B, $30, $A7, $80, $A7, $42, $35, $02, $31,
    $22, $34, $06, $EC, $3E, $10, $83, $00, $01, $35, $06, $26, $C5, $35, $A0, $27, $10, $03,
    $E8, $00, $64, $00, $0A, $00, $01, $34, $30, $10, $8E, $00, $78, $86, $01, $10, $3F, $8C,
    $35, $B0, $34, $30, $4F, $1F, $02, $86, $01, $10, $3F, $8A, $35, $B0, $B5, $E2, $96, $87,
    $CD, $00, $E8, $00, $0D, $11, $81, $C0, $00, $14, $00, $DA, $63, $6F, $6D, $70, $74, $E5,
    $01, $17, $00, $32, $10, $83, $00, $00, $26, $03, $CC, $00, $0A, $ED, $44, $CC, $00, $01,
    $ED, $46, $30, $48, $EC, $46, $17, $00, $4F, $86, $0D, $A7, $84, $30, $48, $17, $00, $95,
    $25, $0D, $EC, $46, $C3, $00, $01, $ED, $46, $10, $A3, $44, $23, $E2, $5F, $10, $3F, $06,
    $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6, $CC, $00, $00, $ED, $40, $E6, $84, $C0,
    $30, $25, $1C, $C1, $09, $22, $18, $30, $01, $34, $04, $EC, $40, $58, $49, $ED, $40, $58,
    $49, $58, $49, $E3, $40, $EB, $E0, $89, $00, $ED, $40, $20, $DE, $EC, $40, $39, $34, $20,
    $31, $8D, $00, $3F, $6F, $42, $6F, $43, $10, $A3, $A4, $25, $06, $A3, $A4, $6C, $43, $20,
    $F5, $6D, $43, $26, $10, $6D, $42, $26, $0C, $34, $06, $EC, $A4, $10, $83, $00, $01, $35,
    $06, $26, $0C, $34, $02, $A6, $43, $8B, $30, $A7, $80, $A7, $42, $35, $02, $31, $22, $34,
    $06, $EC, $3E, $10, $83, $00, $01, $35, $06, $26, $C5, $35, $A0, $27, $10, $03, $E8, $00,
    $64, $00, $0A, $00, $01, $34, $30, $10, $8E, $00, $78, $86, $01, $10, $3F, $8C, $35, $B0,
    $34, $30, $4F, $1F, $02, $86, $01, $10, $3F, $8A, $35, $B0, $CA, $5D, $D4, $87, $CD, $01,
    $4C, $00, $0D, $11, $81, $65, $00, $50, $00, $F6, $74, $61, $62, $6C, $E5, $01, $54, $61,
    $62, $6C, $65, $20, $64, $65, $20, $6D, $75, $6C, $74, $69, $70, $6C, $69, $63, $61, $74,
    $69, $6F, $6E, $0D, $55, $74, $69, $6C, $69, $73, $61, $74, $69, $6F, $6E, $20, $3A, $20,
    $74, $61, $62, $6C, $65, $20, $6E, $6F, $6D, $62, $72, $65, $20, $28, $31, $20, $61, $20,
    $32, $35, $35, $29, $0D, $17, $00, $5A, $4D, $26, $4C, $5D, $27, $49, $E7, $44, $30, $8D,
    $FF, $B4, $17, $00, $CE, $86, $01, $A7, $45, $30, $46, $4F, $E6, $44, $17, $00, $73, $CC,
    $20, $78, $ED, $81, $86, $20, $A7, $80, $4F, $E6, $45, $17, $00, $64, $CC, $20, $3D, $ED,
    $81, $86, $20, $A7, $80, $A6, $44, $E6, $45, $3D, $17, $00, $53, $86, $0D, $A7, $84, $30,
    $46, $17, $00, $99, $6C, $45, $A6, $45, $81, $0C, $23, $C7, $5F, $20, $08, $30, $8D, $FF,
    $85, $17, $00, $87, $5F, $10, $3F, $06, $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6,
    $CC, $00, $00, $ED, $40, $E6, $84, $C0, $30, $25, $1C, $C1, $09, $22, $18, $30, $01, $34,
    $04, $EC, $40, $58, $49, $ED, $40, $58, $49, $58, $49, $E3, $40, $EB, $E0, $89, $00, $ED,
    $40, $20, $DE, $EC, $40, $39, $34, $20, $31, $8D, $00, $3F, $6F, $42, $6F, $43, $10, $A3,
    $A4, $25, $06, $A3, $A4, $6C, $43, $20, $F5, $6D, $43, $26, $10, $6D, $42, $26, $0C, $34,
    $06, $EC, $A4, $10, $83, $00, $01, $35, $06, $26, $0C, $34, $02, $A6, $43, $8B, $30, $A7,
    $80, $A7, $42, $35, $02, $31, $22, $34, $06, $EC, $3E, $10, $83, $00, $01, $35, $06, $26,
    $C5, $35, $A0, $27, $10, $03, $E8, $00, $64, $00, $0A, $00, $01, $34, $30, $10, $8E, $00,
    $78, $86, $01, $10, $3F, $8C, $35, $B0, $34, $30, $4F, $1F, $02, $86, $01, $10, $3F, $8A,
    $35, $B0, $EA, $CB, $4F, $87, $CD, $01, $38, $00, $0D, $11, $81, $11, $00, $2B, $00, $FA,
    $68, $65, $75, $72, $E5, $01, $49, $6C, $20, $65, $73, $74, $20, $2C, $20, $6E, $6F, $75,
    $73, $20, $73, $6F, $6D, $6D, $65, $73, $20, $6C, $65, $20, $30, $44, $10, $3F, $15, $25,
    $4E, $30, $4A, $31, $8D, $FF, $DB, $C6, $07, $8D, $47, $A6, $47, $8D, $4B, $86, $3A, $A7,
    $80, $A6, $48, $8D, $43, $86, $3A, $A7, $80, $A6, $49, $8D, $3B, $31, $8D, $FF, $C6, $C6,
    $11, $8D, $2B, $A6, $46, $8D, $2F, $86, $2F, $A7, $80, $A6, $45, $8D, $27, $86, $2F, $A7,
    $80, $CC, $07, $6C, $EB, $44, $89, $00, $17, $00, $5B, $86, $2E, $A7, $80, $86, $0D, $A7,
    $84, $30, $4A, $17, $00, $9D, $5F, $10, $3F, $06, $A6, $A0, $A7, $80, $5A, $26, $F9, $39,
    $C6, $2F, $5C, $80, $0A, $24, $FB, $8B, $3A, $E7, $80, $A7, $80, $39, $A6, $84, $81, $20,
    $26, $04, $30, $01, $20, $F6, $CC, $00, $00, $ED, $40, $E6, $84, $C0, $30, $25, $1C, $C1,
    $09, $22, $18, $30, $01, $34, $04, $EC, $40, $58, $49, $ED, $40, $58, $49, $58, $49, $E3,
    $40, $EB, $E0, $89, $00, $ED, $40, $20, $DE, $EC, $40, $39, $34, $20, $31, $8D, $00, $3F,
    $6F, $42, $6F, $43, $10, $A3, $A4, $25, $06, $A3, $A4, $6C, $43, $20, $F5, $6D, $43, $26,
    $10, $6D, $42, $26, $0C, $34, $06, $EC, $A4, $10, $83, $00, $01, $35, $06, $26, $0C, $34,
    $02, $A6, $43, $8B, $30, $A7, $80, $A7, $42, $35, $02, $31, $22, $34, $06, $EC, $3E, $10,
    $83, $00, $01, $35, $06, $26, $C5, $35, $A0, $27, $10, $03, $E8, $00, $64, $00, $0A, $00,
    $01, $34, $30, $10, $8E, $00, $78, $86, $01, $10, $3F, $8C, $35, $B0, $34, $30, $4F, $1F,
    $02, $86, $01, $10, $3F, $8A, $35, $B0, $21, $76, $ED, $87, $CD, $01, $A5, $00, $0D, $11,
    $81, $8C, $00, $78, $01, $26, $64, $65, $76, $69, $6E, $E5, $01, $4A, $27, $61, $69, $20,
    $63, $68, $6F, $69, $73, $69, $20, $75, $6E, $20, $6E, $6F, $6D, $62, $72, $65, $20, $64,
    $65, $20, $31, $20, $61, $20, $31, $30, $30, $2E, $0D, $56, $6F, $74, $72, $65, $20, $65,
    $73, $73, $61, $69, $20, $3F, $20, $43, $27, $65, $73, $74, $20, $6D, $6F, $69, $6E, $73,
    $2E, $0D, $43, $27, $65, $73, $74, $20, $70, $6C, $75, $73, $2E, $0D, $42, $72, $61, $76,
    $6F, $20, $21, $20, $54, $72, $6F, $75, $76, $65, $20, $65, $6E, $20, $20, $65, $73, $73,
    $61, $69, $73, $2E, $0D, $30, $48, $10, $3F, $15, $A6, $4D, $C6, $07, $3D, $EB, $4C, $89,
    $00, $10, $83, $00, $64, $25, $05, $83, $00, $64, $20, $F5, $C3, $00, $01, $ED, $44, $CC,
    $00, $00, $ED, $46, $30, $8D, $FF, $75, $17, $00, $E7, $30, $8D, $FF, $90, $C6, $0E, $17,
    $00, $EB, $30, $4E, $10, $8E, $00, $4F, $4F, $10, $3F, $8B, $25, $4B, $EC, $46, $C3, $00,
    $01, $ED, $46, $30, $4E, $17, $00, $43, $10, $A3, $44, $27, $14, $25, $09, $30, $8D, $FF,
    $76, $17, $00, $B8, $20, $CF, $30, $8D, $FF, $7A, $17, $00, $AF, $20, $C6, $30, $4E, $31,
    $8D, $FF, $7B, $C6, $12, $A6, $A0, $A7, $80, $5A, $26, $F9, $EC, $46, $17, $00, $4A, $31,
    $8D, $FF, $7B, $C6, $09, $A6, $A0, $A7, $80, $5A, $26, $F9, $30, $4E, $17, $00, $87, $5F,
    $10, $3F, $06, $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6, $CC, $00, $00, $ED, $40,
    $E6, $84, $C0, $30, $25, $1C, $C1, $09, $22, $18, $30, $01, $34, $04, $EC, $40, $58, $49,
    $ED, $40, $58, $49, $58, $49, $E3, $40, $EB, $E0, $89, $00, $ED, $40, $20, $DE, $EC, $40,
    $39, $34, $20, $31, $8D, $00, $3F, $6F, $42, $6F, $43, $10, $A3, $A4, $25, $06, $A3, $A4,
    $6C, $43, $20, $F5, $6D, $43, $26, $10, $6D, $42, $26, $0C, $34, $06, $EC, $A4, $10, $83,
    $00, $01, $35, $06, $26, $0C, $34, $02, $A6, $43, $8B, $30, $A7, $80, $A7, $42, $35, $02,
    $31, $22, $34, $06, $EC, $3E, $10, $83, $00, $01, $35, $06, $26, $C5, $35, $A0, $27, $10,
    $03, $E8, $00, $64, $00, $0A, $00, $01, $34, $30, $10, $8E, $00, $78, $86, $01, $10, $3F,
    $8C, $35, $B0, $34, $30, $4F, $1F, $02, $86, $01, $10, $3F, $8A, $35, $B0, $2F, $4C, $60,
    $87, $CD, $00, $E9, $00, $0D, $11, $81, $C1, $00, $13, $01, $CC, $6D, $61, $6A, $75, $F3,
    $01, $30, $44, $10, $8E, $01, $00, $4F, $10, $3F, $8B, $25, $23, $34, $20, $A6, $84, $81,
    $61, $25, $08, $81, $7A, $22, $04, $80, $20, $A7, $84, $30, $01, $31, $3F, $26, $EC, $35,
    $20, $30, $44, $86, $01, $10, $3F, $8C, $24, $D3, $20, $05, $C1, $D3, $26, $01, $5F, $10,
    $3F, $06, $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6, $CC, $00, $00, $ED, $40, $E6,
    $84, $C0, $30, $25, $1C, $C1, $09, $22, $18, $30, $01, $34, $04, $EC, $40, $58, $49, $ED,
    $40, $58, $49, $58, $49, $E3, $40, $EB, $E0, $89, $00, $ED, $40, $20, $DE, $EC, $40, $39,
    $34, $20, $31, $8D, $00, $3F, $6F, $42, $6F, $43, $10, $A3, $A4, $25, $06, $A3, $A4, $6C,
    $43, $20, $F5, $6D, $43, $26, $10, $6D, $42, $26, $0C, $34, $06, $EC, $A4, $10, $83, $00,
    $01, $35, $06, $26, $0C, $34, $02, $A6, $43, $8B, $30, $A7, $80, $A7, $42, $35, $02, $31,
    $22, $34, $06, $EC, $3E, $10, $83, $00, $01, $35, $06, $26, $C5, $35, $A0, $27, $10, $03,
    $E8, $00, $64, $00, $0A, $00, $01, $34, $30, $10, $8E, $00, $78, $86, $01, $10, $3F, $8C,
    $35, $B0, $34, $30, $4F, $1F, $02, $86, $01, $10, $3F, $8A, $35, $B0, $7F, $E2, $12, $87,
    $CD, $01, $82, $00, $0D, $11, $81, $AB, $00, $5E, $01, $0B, $6C, $61, $6E, $63, $65, $75,
    $F2, $01, $62, $6F, $6E, $6A, $6F, $75, $72, $0D, $4C, $61, $6E, $63, $65, $75, $72, $20,
    $3A, $20, $70, $72, $6F, $63, $65, $73, $73, $75, $73, $20, $66, $69, $6C, $73, $20, $6E,
    $75, $6D, $65, $72, $6F, $20, $4C, $61, $6E, $63, $65, $75, $72, $20, $3A, $20, $6C, $65,
    $20, $66, $69, $6C, $73, $20, $61, $20, $66, $69, $6E, $69, $2C, $20, $73, $74, $61, $74,
    $75, $74, $20, $A6, $84, $81, $20, $26, $04, $30, $01, $20, $F6, $81, $0D, $26, $04, $30,
    $8D, $FF, $A5, $34, $10, $A6, $80, $81, $20, $27, $06, $81, $0D, $26, $F6, $30, $1F, $AF,
    $44, $10, $8E, $00, $00, $A6, $80, $31, $21, $81, $0D, $26, $F8, $35, $10, $34, $40, $EE,
    $44, $86, $11, $5F, $10, $3F, $03, $35, $40, $25, $3C, $A7, $46, $30, $47, $31, $8D, $FF,
    $79, $C6, $20, $8D, $33, $4F, $E6, $46, $17, $00, $69, $86, $0D, $A7, $84, $30, $47, $17,
    $00, $AF, $10, $3F, $04, $25, $1C, $34, $04, $30, $47, $31, $8D, $FF, $79, $C6, $21, $8D,
    $13, $35, $04, $4F, $17, $00, $49, $86, $0D, $A7, $84, $30, $47, $17, $00, $8F, $5F, $10,
    $3F, $06, $A6, $A0, $A7, $80, $5A, $26, $F9, $39, $A6, $84, $81, $20, $26, $04, $30, $01,
    $20, $F6, $CC, $00, $00, $ED, $40, $E6, $84, $C0, $30, $25, $1C, $C1, $09, $22, $18, $30,
    $01, $34, $04, $EC, $40, $58, $49, $ED, $40, $58, $49, $58, $49, $E3, $40, $EB, $E0, $89,
    $00, $ED, $40, $20, $DE, $EC, $40, $39, $34, $20, $31, $8D, $00, $3F, $6F, $42, $6F, $43,
    $10, $A3, $A4, $25, $06, $A3, $A4, $6C, $43, $20, $F5, $6D, $43, $26, $10, $6D, $42, $26,
    $0C, $34, $06, $EC, $A4, $10, $83, $00, $01, $35, $06, $26, $0C, $34, $02, $A6, $43, $8B,
    $30, $A7, $80, $A7, $42, $35, $02, $31, $22, $34, $06, $EC, $3E, $10, $83, $00, $01, $35,
    $06, $26, $C5, $35, $A0, $27, $10, $03, $E8, $00, $64, $00, $0A, $00, $01, $34, $30, $10,
    $8E, $00, $78, $86, $01, $10, $3F, $8C, $35, $B0, $34, $30, $4F, $1F, $02, $86, $01, $10,
    $3F, $8A, $35, $B0, $82, $D3, $E3);

Function SmpInfo(I : LongInt; Var Ofs, Len : LongInt) : String;
Begin
  Case I Of
    1 : Begin Ofs := 0; Len := 251; SmpInfo := 'bonjour'; End;
    2 : Begin Ofs := 251; Len := 232; SmpInfo := 'compte'; End;
    3 : Begin Ofs := 483; Len := 332; SmpInfo := 'table'; End;
    4 : Begin Ofs := 815; Len := 312; SmpInfo := 'heure'; End;
    5 : Begin Ofs := 1127; Len := 421; SmpInfo := 'devine'; End;
    6 : Begin Ofs := 1548; Len := 233; SmpInfo := 'majus'; End;
    7 : Begin Ofs := 1781; Len := 386; SmpInfo := 'lanceur'; End;
  Else
    Begin Ofs := 0; Len := 0; SmpInfo := ''; End;
  End;
End;

Var
  TxBuf : Array[0..16383] Of Byte;
  TxLen : LongInt;

Procedure TL(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If TxLen < SizeOf(TxBuf) Then
    Begin
      TxBuf[TxLen] := Ord(S[K]);
      Inc(TxLen);
    End;
  If TxLen < SizeOf(TxBuf) Then
  Begin
    TxBuf[TxLen] := 13;
    Inc(TxLen);
  End;
End;

Procedure Src1;
Begin
  TxLen := 0;
  TL('* bonjour - premier programme OS-9 d''OS2-Zero');
  TL('*');
  TL('* Affiche un message de bienvenue sur la sortie standard');
  TL('* (chemin 1) avec I$WritLn, puis se termine par F$Exit.');
  TL('*');
  TL('         nam   bonjour');
  TL('         ttl   Programme de bienvenue');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /bonjour/');
  TL('         fcb   edition');
  TL('');
  TL('msg1     fcc   /Bonjour ! OS-9 tourne en Pascal/');
  TL('         fcb   C$CR');
  TL('msg2     fcc   /sur le 68B09E emule./');
  TL('         fcb   C$CR');
  TL('');
  TL('start    leax  msg1,pcr');
  TL('         lbsr  ecrit');
  TL('         leax  msg2,pcr');
  TL('         lbsr  ecrit');
  TL('         clrb');
  TL('         os9   F$Exit');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src2;
Begin
  TxLen := 0;
  TL('* compte - compte de 1 a N (10 par defaut)');
  TL('*');
  TL('* Exemple : compte 25');
  TL('* Le nombre est lu dans la zone des parametres (X pointe');
  TL('* dessus au lancement du programme).');
  TL('*');
  TL('         nam   compte');
  TL('         ttl   Compter de 1 a N');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('limite   rmb   2');
  TL('cpt      rmb   2');
  TL('tampon   rmb   10');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /compte/');
  TL('         fcb   edition');
  TL('');
  TL('start    lbsr  lirenb');
  TL('         cmpd  #0');
  TL('         bne   oklim');
  TL('         ldd   #10');
  TL('oklim    std   limite,u');
  TL('         ldd   #1');
  TL('         std   cpt,u');
  TL('boucle   leax  tampon,u');
  TL('         ldd   cpt,u');
  TL('         lbsr  cvnb');
  TL('         lda   #C$CR');
  TL('         sta   ,x');
  TL('         leax  tampon,u');
  TL('         lbsr  ecrit');
  TL('         bcs   fin');
  TL('         ldd   cpt,u');
  TL('         addd  #1');
  TL('         std   cpt,u');
  TL('         cmpd  limite,u');
  TL('         bls   boucle');
  TL('         clrb');
  TL('fin      os9   F$Exit');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src3;
Begin
  TxLen := 0;
  TL('* table - table de multiplication');
  TL('*');
  TL('* Exemple : table 7');
  TL('* Affiche N x 1 a N x 12 (N lu dans les parametres, 1 a 255).');
  TL('*');
  TL('         nam   table');
  TL('         ttl   Table de multiplication');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('facteur  rmb   1');
  TL('indice   rmb   1');
  TL('ligne    rmb   40');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /table/');
  TL('         fcb   edition');
  TL('');
  TL('titre    fcc   /Table de multiplication/');
  TL('         fcb   C$CR');
  TL('usage    fcc   /Utilisation : table nombre (1 a 255)/');
  TL('         fcb   C$CR');
  TL('');
  TL('start    lbsr  lirenb');
  TL('         tsta');
  TL('         bne   erreur');
  TL('         tstb');
  TL('         beq   erreur');
  TL('         stb   facteur,u');
  TL('         leax  titre,pcr');
  TL('         lbsr  ecrit');
  TL('         lda   #1');
  TL('         sta   indice,u');
  TL('tb1      leax  ligne,u');
  TL('         clra');
  TL('         ldb   facteur,u');
  TL('         lbsr  cvnb');
  TL('         ldd   #$2078');
  TL('         std   ,x++');
  TL('         lda   #$20');
  TL('         sta   ,x+');
  TL('         clra');
  TL('         ldb   indice,u');
  TL('         lbsr  cvnb');
  TL('         ldd   #$203D');
  TL('         std   ,x++');
  TL('         lda   #$20');
  TL('         sta   ,x+');
  TL('         lda   facteur,u');
  TL('         ldb   indice,u');
  TL('         mul');
  TL('         lbsr  cvnb');
  TL('         lda   #C$CR');
  TL('         sta   ,x');
  TL('         leax  ligne,u');
  TL('         lbsr  ecrit');
  TL('         inc   indice,u');
  TL('         lda   indice,u');
  TL('         cmpa  #12');
  TL('         bls   tb1');
  TL('         clrb');
  TL('         bra   fin');
  TL('erreur   leax  usage,pcr');
  TL('         lbsr  ecrit');
  TL('         clrb');
  TL('fin      os9   F$Exit');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src4;
Begin
  TxLen := 0;
  TL('* heure - affiche la date et l''heure d''OS-9 (F$Time)');
  TL('*');
  TL('         nam   heure');
  TL('         ttl   Date et heure');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('temps    rmb   6');
  TL('ligne    rmb   40');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /heure/');
  TL('         fcb   edition');
  TL('');
  TL('txt1     fcc   /Il est /');
  TL('txt2     fcc   /, nous sommes le /');
  TL('');
  TL('start    leax  temps,u');
  TL('         os9   F$Time');
  TL('         bcs   fin');
  TL('         leax  ligne,u');
  TL('         leay  txt1,pcr');
  TL('         ldb   #7');
  TL('         bsr   copie');
  TL('         lda   temps+3,u');
  TL('         bsr   deux');
  TL('         lda   #'':');
  TL('         sta   ,x+');
  TL('         lda   temps+4,u');
  TL('         bsr   deux');
  TL('         lda   #'':');
  TL('         sta   ,x+');
  TL('         lda   temps+5,u');
  TL('         bsr   deux');
  TL('         leay  txt2,pcr');
  TL('         ldb   #17');
  TL('         bsr   copie');
  TL('         lda   temps+2,u');
  TL('         bsr   deux');
  TL('         lda   #''/');
  TL('         sta   ,x+');
  TL('         lda   temps+1,u');
  TL('         bsr   deux');
  TL('         lda   #''/');
  TL('         sta   ,x+');
  TL('         ldd   #1900');
  TL('         addb  temps,u');
  TL('         adca  #0');
  TL('         lbsr  cvnb');
  TL('         lda   #''.');
  TL('         sta   ,x+');
  TL('         lda   #C$CR');
  TL('         sta   ,x');
  TL('         leax  ligne,u');
  TL('         lbsr  ecrit');
  TL('         clrb');
  TL('fin      os9   F$Exit');
  TL('');
  TL('* copie B octets de Y vers X');
  TL('copie    lda   ,y+');
  TL('         sta   ,x+');
  TL('         decb');
  TL('         bne   copie');
  TL('         rts');
  TL('');
  TL('* deux : ecrit A sur deux chiffres a l''adresse X');
  TL('deux     ldb   #''0-1');
  TL('de1      incb');
  TL('         suba  #10');
  TL('         bcc   de1');
  TL('         adda  #''0+10');
  TL('         stb   ,x+');
  TL('         sta   ,x+');
  TL('         rts');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src5;
Begin
  TxLen := 0;
  TL('* devine - jeu : deviner un nombre de 1 a 100');
  TL('*');
  TL('* Le nombre secret est tire de l''horloge (F$Time) ; les');
  TL('* essais sont lus au clavier par I$ReadLn (chemin 0).');
  TL('*');
  TL('         nam   devine');
  TL('         ttl   Deviner un nombre');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('secret   rmb   2');
  TL('essais   rmb   2');
  TL('temps    rmb   6');
  TL('ligne    rmb   80');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /devine/');
  TL('         fcb   edition');
  TL('');
  TL('titre    fcc   /J''ai choisi un nombre de 1 a 100./');
  TL('         fcb   C$CR');
  TL('quest    fcc   /Votre essai ? /');
  TL('grand    fcc   /C''est moins./');
  TL('         fcb   C$CR');
  TL('petit    fcc   /C''est plus./');
  TL('         fcb   C$CR');
  TL('bravo1   fcc   /Bravo ! Trouve en /');
  TL('bravo2   fcc   / essais./');
  TL('         fcb   C$CR');
  TL('');
  TL('start    leax  temps,u');
  TL('         os9   F$Time');
  TL('         lda   temps+5,u');
  TL('         ldb   #7');
  TL('         mul');
  TL('         addb  temps+4,u');
  TL('         adca  #0');
  TL('md1      cmpd  #100');
  TL('         blo   md2');
  TL('         subd  #100');
  TL('         bra   md1');
  TL('md2      addd  #1');
  TL('         std   secret,u');
  TL('         ldd   #0');
  TL('         std   essais,u');
  TL('         leax  titre,pcr');
  TL('         lbsr  ecrit');
  TL('tour     leax  quest,pcr');
  TL('         ldb   #14');
  TL('         lbsr  ecrch');
  TL('         leax  ligne,u');
  TL('         ldy   #79');
  TL('         clra');
  TL('         os9   I$ReadLn');
  TL('         bcs   eof');
  TL('         ldd   essais,u');
  TL('         addd  #1');
  TL('         std   essais,u');
  TL('         leax  ligne,u');
  TL('         lbsr  lirenb');
  TL('         cmpd  secret,u');
  TL('         beq   gagne');
  TL('         blo   plus');
  TL('         leax  grand,pcr');
  TL('         lbsr  ecrit');
  TL('         bra   tour');
  TL('plus     leax  petit,pcr');
  TL('         lbsr  ecrit');
  TL('         bra   tour');
  TL('gagne    leax  ligne,u');
  TL('         leay  bravo1,pcr');
  TL('         ldb   #18');
  TL('gg1      lda   ,y+');
  TL('         sta   ,x+');
  TL('         decb');
  TL('         bne   gg1');
  TL('         ldd   essais,u');
  TL('         lbsr  cvnb');
  TL('         leay  bravo2,pcr');
  TL('         ldb   #9');
  TL('gg2      lda   ,y+');
  TL('         sta   ,x+');
  TL('         decb');
  TL('         bne   gg2');
  TL('         leax  ligne,u');
  TL('         lbsr  ecrit');
  TL('eof      clrb');
  TL('         os9   F$Exit');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src6;
Begin
  TxLen := 0;
  TL('* majus - filtre : recopie l''entree standard en majuscules');
  TL('*');
  TL('* Exemples : majus <LisezMoi');
  TL('*            majus          (tapez du texte, Echap pour finir)');
  TL('*');
  TL('         nam   majus');
  TL('         ttl   Filtre majuscules');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('ligne    rmb   256');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /majus/');
  TL('         fcb   edition');
  TL('');
  TL('start    leax  ligne,u');
  TL('         ldy   #256');
  TL('         clra');
  TL('         os9   I$ReadLn');
  TL('         bcs   finfic');
  TL('         pshs  y');
  TL('mj1      lda   ,x');
  TL('         cmpa  #''a');
  TL('         blo   mj2');
  TL('         cmpa  #''z');
  TL('         bhi   mj2');
  TL('         suba  #$20');
  TL('         sta   ,x');
  TL('mj2      leax  1,x');
  TL('         leay  -1,y');
  TL('         bne   mj1');
  TL('         puls  y');
  TL('         leax  ligne,u');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         bcc   start');
  TL('         bra   fin');
  TL('finfic   cmpb  #E$EOF');
  TL('         bne   fin');
  TL('         clrb');
  TL('fin      os9   F$Exit');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure Src7;
Begin
  TxLen := 0;
  TL('* lanceur - lance un autre programme (F$Fork) et l''attend');
  TL('*');
  TL('* Exemple : lanceur table 9');
  TL('* Sans parametre, lance "bonjour".');
  TL('*');
  TL('         nam   lanceur');
  TL('         ttl   Lancer un processus fils');
  TL('');
  TL('tylg     set   Prgrm+Objct');
  TL('atrv     set   ReEnt+rev');
  TL('rev      set   $01');
  TL('edition  set   1');
  TL('');
  TL('         mod   eom,name,tylg,atrv,start,size');
  TL('');
  TL('         org   0');
  TL('nombre   rmb   2');
  TL('debut    rmb   1');
  TL('chif     rmb   1');
  TL('params   rmb   2');
  TL('fils     rmb   1');
  TL('ligne    rmb   60');
  TL('         rmb   200');
  TL('size     equ   .');
  TL('');
  TL('name     fcs   /lanceur/');
  TL('         fcb   edition');
  TL('');
  TL('defaut   fcc   /bonjour/');
  TL('         fcb   C$CR');
  TL('txt1     fcc   /Lanceur : processus fils numero /');
  TL('txt2     fcc   /Lanceur : le fils a fini, statut /');
  TL('');
  TL('start    lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   ln1');
  TL('         leax  1,x');
  TL('         bra   start');
  TL('ln1      cmpa  #C$CR');
  TL('         bne   ln2');
  TL('         leax  defaut,pcr');
  TL('* cherche la fin du nom -> parametres');
  TL('ln2      pshs  x');
  TL('ln3      lda   ,x+');
  TL('         cmpa  #C$SPAC');
  TL('         beq   ln4');
  TL('         cmpa  #C$CR');
  TL('         bne   ln3');
  TL('         leax  -1,x');
  TL('ln4      stx   params,u');
  TL('* longueur des parametres jusqu''au CR inclus');
  TL('         ldy   #0');
  TL('ln5      lda   ,x+');
  TL('         leay  1,y');
  TL('         cmpa  #C$CR');
  TL('         bne   ln5');
  TL('         puls  x');
  TL('         pshs  u');
  TL('         ldu   params,u');
  TL('         lda   #Prgrm+Objct');
  TL('         clrb');
  TL('         os9   F$Fork');
  TL('         puls  u');
  TL('         bcs   fin');
  TL('         sta   fils,u');
  TL('         leax  ligne,u');
  TL('         leay  txt1,pcr');
  TL('         ldb   #32');
  TL('         bsr   copie');
  TL('         clra');
  TL('         ldb   fils,u');
  TL('         lbsr  cvnb');
  TL('         lda   #C$CR');
  TL('         sta   ,x');
  TL('         leax  ligne,u');
  TL('         lbsr  ecrit');
  TL('         os9   F$Wait');
  TL('         bcs   fin');
  TL('         pshs  b');
  TL('         leax  ligne,u');
  TL('         leay  txt2,pcr');
  TL('         ldb   #33');
  TL('         bsr   copie');
  TL('         puls  b');
  TL('         clra');
  TL('         lbsr  cvnb');
  TL('         lda   #C$CR');
  TL('         sta   ,x');
  TL('         leax  ligne,u');
  TL('         lbsr  ecrit');
  TL('         clrb');
  TL('fin      os9   F$Exit');
  TL('');
  TL('copie    lda   ,y+');
  TL('         sta   ,x+');
  TL('         decb');
  TL('         bne   copie');
  TL('         rts');
  TL('');
  TL('* --- routines communes (copiees dans chaque programme) ---');
  TL('* lirenb : lit un nombre decimal pointe par X -> D');
  TL('lirenb   lda   ,x');
  TL('         cmpa  #C$SPAC');
  TL('         bne   li1');
  TL('         leax  1,x');
  TL('         bra   lirenb');
  TL('li1      ldd   #0');
  TL('         std   nombre,u');
  TL('li2      ldb   ,x');
  TL('         subb  #''0');
  TL('         bcs   li3');
  TL('         cmpb  #9');
  TL('         bhi   li3');
  TL('         leax  1,x');
  TL('         pshs  b');
  TL('         ldd   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         std   nombre,u');
  TL('         lslb');
  TL('         rola');
  TL('         lslb');
  TL('         rola');
  TL('         addd  nombre,u');
  TL('         addb  ,s+');
  TL('         adca  #0');
  TL('         std   nombre,u');
  TL('         bra   li2');
  TL('li3      ldd   nombre,u');
  TL('         rts');
  TL('');
  TL('* cvnb : ecrit D en decimal a l''adresse X (X avance)');
  TL('cvnb     pshs  y');
  TL('         leay  puiss,pcr');
  TL('         clr   debut,u');
  TL('cv1      clr   chif,u');
  TL('cv2      cmpd  ,y');
  TL('         blo   cv3');
  TL('         subd  ,y');
  TL('         inc   chif,u');
  TL('         bra   cv2');
  TL('cv3      tst   chif,u');
  TL('         bne   cv4');
  TL('         tst   debut,u');
  TL('         bne   cv4');
  TL('         pshs  d');
  TL('         ldd   ,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv5');
  TL('cv4      pshs  a');
  TL('         lda   chif,u');
  TL('         adda  #''0');
  TL('         sta   ,x+');
  TL('         sta   debut,u');
  TL('         puls  a');
  TL('cv5      leay  2,y');
  TL('         pshs  d');
  TL('         ldd   -2,y');
  TL('         cmpd  #1');
  TL('         puls  d');
  TL('         bne   cv1');
  TL('         puls  y,pc');
  TL('puiss    fdb   10000,1000,100,10,1');
  TL('');
  TL('* ecrit : ecrit la ligne pointee par X (terminee par CR)');
  TL('ecrit    pshs  x,y');
  TL('         ldy   #120');
  TL('         lda   #1');
  TL('         os9   I$WritLn');
  TL('         puls  x,y,pc');
  TL('');
  TL('* ecrch : ecrit la chaine X de B caracteres (sans CR)');
  TL('ecrch    pshs  x,y');
  TL('         clra');
  TL('         tfr   d,y');
  TL('         lda   #1');
  TL('         os9   I$Write');
  TL('         puls  x,y,pc');
  TL('         emod');
  TL('eom      equ   *');
  TL('         end');
End;

Procedure SrcDefs;
Begin
  TxLen := 0;
  TL('* os9defs - definitions OS-9 pour les sources de /D0/SRC');
  TL('* (reecrites pour OS2-Zero : seulement ce que les exemples utilisent)');
  TL('*');
  TL('F$Link equ $00');
  TL('F$Load equ $01');
  TL('F$UnLink equ $02');
  TL('F$Fork equ $03');
  TL('F$Wait equ $04');
  TL('F$Chain equ $05');
  TL('F$Exit equ $06');
  TL('F$Mem equ $07');
  TL('F$Send equ $08');
  TL('F$Icpt equ $09');
  TL('F$Sleep equ $0A');
  TL('F$SSpd equ $0B');
  TL('F$ID equ $0C');
  TL('F$SPrior equ $0D');
  TL('F$SSWI equ $0E');
  TL('F$PErr equ $0F');
  TL('F$PrsNam equ $10');
  TL('F$CmpNam equ $11');
  TL('F$SchBit equ $12');
  TL('F$AllBit equ $13');
  TL('F$DelBit equ $14');
  TL('F$Time equ $15');
  TL('F$STime equ $16');
  TL('F$CRC equ $17');
  TL('I$Attach equ $80');
  TL('I$Detach equ $81');
  TL('I$Dup equ $82');
  TL('I$Create equ $83');
  TL('I$Open equ $84');
  TL('I$MakDir equ $85');
  TL('I$ChgDir equ $86');
  TL('I$Delete equ $87');
  TL('I$Seek equ $88');
  TL('I$Read equ $89');
  TL('I$Write equ $8A');
  TL('I$ReadLn equ $8B');
  TL('I$WritLn equ $8C');
  TL('I$GetStt equ $8D');
  TL('I$SetStt equ $8E');
  TL('I$Close equ $8F');
  TL('I$DeletX equ $90');
  TL('Prgrm equ $10');
  TL('Sbrtn equ $20');
  TL('Data equ $40');
  TL('Systm equ $C0');
  TL('Objct equ 1');
  TL('ReEnt equ $80');
  TL('C$CR equ $0D');
  TL('C$LF equ $0A');
  TL('C$SPAC equ $20');
  TL('E$EOF equ 211');
  TL('READ. equ 1');
  TL('WRITE. equ 2');
  TL('UPDAT. equ 3');
  TL('EXEC. equ 4');
  TL('SS.Opt equ 0');
  TL('SS.Ready equ 1');
  TL('SS.Size equ 2');
  TL('PD.EKO equ $24');
End;

{ ==================================================================== }
{ Demarrage d'OS-9 : modules du systeme, disque /D0, shell              }
{ ==================================================================== }

Var
  D0Path : String;
  LastFlush : LongInt;

{ cree un fichier sur le disque D dans le repertoire DirFd }
Procedure MakeFile(D, DirFd : LongInt; Name : String; Buf, Len, Att : LongInt);
Var Fd : LongInt;
Begin
  Fd := DirCreate(D, DirFd, Name, Att);
  If Fd < 0 Then Exit;
  If Len > 0 Then Dummy := FileWrite(D, Fd, 0, Len, Buf);
End;

Procedure TxtStartup;
Begin
  TxLen := 0;
  TL('* startup - lu par le shell au d'#130'marrage d''OS-9');
  TL('printerr');
  TL('echo');
  If Level2 Then
  Begin
    TL('echo Bienvenue dans OS-9 Level II (CoCo 3).');
    TL('echo Tapez help pour l''aide, gshell pour Multi-Vue.');
  End
  Else
  Begin
    TL('echo Bienvenue dans OS-9 Level I.');
    TL('echo Tapez help pour l''aide et');
    TL('echo dir CMDS : programmes 6809.');
  End;
End;

{ Level II : petit module 6809 pour un utilitaire integre au shell (il
  est liste dans /D0/CMDS comme sur une disquette d'OS-9 et Multi-Vue
  l'affiche ; tape sans chemin, c'est l'utilitaire en Pascal qui
  s'execute ; lance par son chemin complet, le module affiche Msg) :
    leax msg,pcr ; ldy #long ; lda #1 ; os9 I$WritLn ; clrb ; os9 F$Exit }
Function MakeStub(N, Msg : String) : LongInt;
Var Sz, K, P, Crc, Ex, Mo, Ml : LongInt;
Begin
  Ml := Length(Msg) + 1;
  Ex := 14 + Length(N);
  Mo := Ex + 17;
  Sz := Mo + Ml + 3;
  FillChar(IoBuf, Sz, 0);
  IoBuf[0] := $87; IoBuf[1] := $CD;
  IoBuf[2] := Sz Shr 8; IoBuf[3] := Sz And 255;
  IoBuf[4] := 0; IoBuf[5] := 13;
  IoBuf[6] := $11; IoBuf[7] := $81;
  P := 0;
  For K := 0 To 7 Do P := P Xor IoBuf[K];
  IoBuf[8] := P Xor $FF;
  IoBuf[9] := Ex Shr 8; IoBuf[10] := Ex And 255;
  IoBuf[11] := 0; IoBuf[12] := $80;
  For K := 1 To Length(N) Do IoBuf[12 + K] := Ord(N[K]);
  IoBuf[12 + Length(N)] := IoBuf[12 + Length(N)] Or $80;
  IoBuf[13 + Length(N)] := 1;
  K := Ex;
  P := Mo - (Ex + 4);                                 { leax msg,pcr }
  IoBuf[K] := $30; IoBuf[K + 1] := $8D; IoBuf[K + 2] := (P Shr 8) And 255; IoBuf[K + 3] := P And 255;
  IoBuf[K + 4] := $10; IoBuf[K + 5] := $8E; IoBuf[K + 6] := Ml Shr 8; IoBuf[K + 7] := Ml And 255;
  IoBuf[K + 8] := $86; IoBuf[K + 9] := 1;
  IoBuf[K + 10] := $10; IoBuf[K + 11] := $3F; IoBuf[K + 12] := $8C;
  IoBuf[K + 13] := $5F;
  IoBuf[K + 14] := $10; IoBuf[K + 15] := $3F; IoBuf[K + 16] := $06;
  For K := 1 To Length(Msg) Do IoBuf[Mo + K - 1] := Ord(Msg[K]);
  IoBuf[Mo + Length(Msg)] := 13;
  Crc := $FFFFFF;
  For K := 0 To Sz - 4 Do Crc := CrcStep(Crc, IoBuf[K]);
  Crc := Crc Xor $FFFFFF;
  IoBuf[Sz - 3] := Crc Shr 16; IoBuf[Sz - 2] := (Crc Shr 8) And 255; IoBuf[Sz - 1] := Crc And 255;
  MakeStub := Sz;
End;

{ utilitaires integres au shell, listes dans /D0/CMDS en Level II }
Function StubName(I : LongInt) : String;
Begin
  Case I Of
    1 : StubName := 'attr'; 2 : StubName := 'build'; 3 : StubName := 'cmp'; 4 : StubName := 'control';
    5 : StubName := 'copy'; 6 : StubName := 'date'; 7 : StubName := 'del'; 8 : StubName := 'deldir';
    9 : StubName := 'dir'; 10 : StubName := 'display'; 11 : StubName := 'dump'; 12 : StubName := 'echo';
    13 : StubName := 'free'; 14 : StubName := 'gshell'; 15 : StubName := 'ident'; 16 : StubName := 'link';
    17 : StubName := 'list'; 18 : StubName := 'load'; 19 : StubName := 'makdir'; 20 : StubName := 'mdir';
    21 : StubName := 'merge'; 22 : StubName := 'printerr'; 23 : StubName := 'procs'; 24 : StubName := 'pwd';
    25 : StubName := 'pxd'; 26 : StubName := 'rename'; 27 : StubName := 'setime'; 28 : StubName := 'sleep';
    29 : StubName := 'tmode'; 30 : StubName := 'unlink';
  Else
    StubName := '';
  End;
End;

Procedure TxtLisez;
Begin
  TxLen := 0;
  TL('OS-9 Level I pour OS2-Zero');
  TL('==========================');
  TL('');
  TL('Ce disque (/D0) est l''image C:\OS9\D0.OS9 : un disque');
  TL('RBF d''OS-9 de 360 Ko (1440 secteurs de 256 octets).');
  TL('');
  TL('/D0/CMDS : programmes d''exemple pour le 6809 :');
  TL('  bonjour            message de bienvenue');
  TL('  compte [n]         compte de 1 a n (10)');
  TL('  table [n]          table de multiplication');
  TL('  heure              date et heure (F$Time)');
  TL('  devine             devinez un nombre (1 a 100)');
  TL('  majus              recopie l''entree en majuscules');
  TL('                     (essai : list LisezMoi ! majus)');
  TL('  lanceur [cmd]      lance un processus fils (F$Fork)');
  TL('/D0/SRC  : leurs sources en assembleur OS-9');
  TL('/D0/DEFS : os9defs, les definitions utilisees');
  TL('/D0/SYS  : errmsg, les messages d''erreur');
  TL('');
  TL('Les commandes du shell et les utilitaires (dir, list,');
  TL('copy, del, makdir, free, mdir, procs, ident, dump...)');
  TL('sont dans le programme OS9.EXE. help les enumere.');
  TL('');
  TL('Pour monter une autre disquette OS-9 (.OS9, .DSK) :');
  TL('menu Fichier - Monter une image disque, ou');
  TL('  mount /D1 C:\CHEMIN\IMAGE.OS9');
  TL('puis dir /D1, chd /D1, chx /D1/CMDS...');
End;

Procedure TxtErrMsg;
Var E : LongInt;
Begin
  TxLen := 0;
  For E := 1 To 254 Do
    If ErrText(E) <> '' Then TL(Chr(48 + E Div 100) + Chr(48 + (E Div 10) Mod 10) + Chr(48 + E Mod 10) + ' - ' + ErrText(E));
End;

{ icones de Multi-Vue, 32 x 24 points, une rangee par chaine :
  '.' transparent, k noir, w blanc, b bleu, g gris clair, G gris,
  D gris fonce, r rouge, y jaune, o ocre, p jaune pale (voir IcoCode) }
Function IconRow(I, R : LongInt) : String;
Begin
  IconRow := '';
  Case I * 100 + R Of
    100 : IconRow := '................................';
    101 : IconRow := '................................';
    102 : IconRow := '................................';
    103 : IconRow := '..kkkkkkkkkkk...................';
    104 : IconRow := '..kpppppppppk...................';
    105 : IconRow := '..kyyyyyyyyyk...................';
    106 : IconRow := '.kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.';
    107 : IconRow := '.kppppppppppppppppppppppppppppk.';
    108 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    109 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    110 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    111 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    112 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    113 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    114 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    115 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    116 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    117 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    118 : IconRow := '.kyyyyyyyyyyyyyyyyyyyyyyyyyyyyk.';
    119 : IconRow := '.kooooooooooooooooooooooooooook.';
    120 : IconRow := '.kooooooooooooooooooooooooooook.';
    121 : IconRow := '.kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.';
    122 : IconRow := '................................';
    123 : IconRow := '................................';
    200 : IconRow := '................................';
    201 : IconRow := '...kkkkkkkkkkkkkkkkkkkkkkkkkk...';
    202 : IconRow := '...kbbbbbbbbbbbbbbbbbbbbbbbbkD..';
    203 : IconRow := '...kbwwwbbbbbbbbbbbbbbbbbbbbkD..';
    204 : IconRow := '...kbwwwbbbbbbbbbbbbbbbbbbbbkD..';
    205 : IconRow := '...kbbbbbbbbbbbbbbbbbbbbbbbbkD..';
    206 : IconRow := '...kkkkkkkkkkkkkkkkkkkkkkkkkkD..';
    207 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    208 : IconRow := '...kwwkkkkkkkkkkkkkkkwwwwwwwkD..';
    209 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    210 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    211 : IconRow := '...kwwwwkkkkkkkkkkkkkkkkkwwwkD..';
    212 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    213 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    214 : IconRow := '...kwwwwkkkkkkkkkkkwwwwwwwwwkD..';
    215 : IconRow := '...kwwwwwwwwwwwwwwwwwwkkkkwwkD..';
    216 : IconRow := '...kwwwwwwwwwwwwwwwwwwkrrkwwkD..';
    217 : IconRow := '...kwwkkkkkkkkkkkkkkkkkrrkwwkD..';
    218 : IconRow := '...kwwwwwwwwwwwwwwwwwwkkkkwwkD..';
    219 : IconRow := '...kwwwwwwwwwwwwwwwwwwwwwwwwkD..';
    220 : IconRow := '...kwwwwkkkkkkkkkwwwwwwwwwwwkD..';
    221 : IconRow := '...kkkkkkkkkkkkkkkkkkkkkkkkkkD..';
    222 : IconRow := '.....DDDDDDDDDDDDDDDDDDDDDDD.D..';
    223 : IconRow := '................................';
    300 : IconRow := '................................';
    301 : IconRow := '.......kkkkkkkkkkkkk............';
    302 : IconRow := '.......kwwwwwwwwwwwkk...........';
    303 : IconRow := '.......kwwwwwwwwwwwkgk..........';
    304 : IconRow := '.......kwwwwwwwwwwwkggk.........';
    305 : IconRow := '.......kwwwwwwwwwwwkgggk........';
    306 : IconRow := '.......kwwwwwwwwwwwkggggk.......';
    307 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    308 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    309 : IconRow := '.......kwbbbbbbbbbbbbbwwk.......';
    310 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    311 : IconRow := '.......kwbbbbbbbbbbwwwwwk.......';
    312 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    313 : IconRow := '.......kwbbbbbbbbbbbbbwwk.......';
    314 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    315 : IconRow := '.......kwbbbbbbbbbbwwwwwk.......';
    316 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    317 : IconRow := '.......kwbbbbbbbbbbbbbwwk.......';
    318 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    319 : IconRow := '.......kwbbbbbbbbbbwwwwwk.......';
    320 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    321 : IconRow := '.......kwwwwwwwwwwwwwwwwk.......';
    322 : IconRow := '.......kkkkkkkkkkkkkkkkkk.......';
    323 : IconRow := '................................';
    400 : IconRow := '................................';
    401 : IconRow := '................................';
    402 : IconRow := '................................';
    403 : IconRow := '................................';
    404 : IconRow := '................................';
    405 : IconRow := '.kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.';
    406 : IconRow := '.kwwwwwwwwwwwwwwwwwwwwwwwwwwwwk.';
    407 : IconRow := '.kggggggggggggggggggggggggggggk.';
    408 : IconRow := '.kggggggggggggggggggggggggggggk.';
    409 : IconRow := '.kggggggggggggggggggggggggggggk.';
    410 : IconRow := '.kggkkkkkkkkkkkkkkkkkkkkkgggggk.';
    411 : IconRow := '.kggkDDDDDDDDDDDDDDDDDDDkgggggk.';
    412 : IconRow := '.kggkkkkkkkkkkkkkkkkkkkkkgggggk.';
    413 : IconRow := '.kgggggggggggkkkkgggggggggggggk.';
    414 : IconRow := '.kgggggggggggkGGkgggggggggggggk.';
    415 : IconRow := '.kgggggggggggkGGkgggggggggrrrgk.';
    416 : IconRow := '.kgggggggggggkkkkgggggggggrrrgk.';
    417 : IconRow := '.kggggggggggggggggggggggggggggk.';
    418 : IconRow := '.kggggggggggggggggggggggggggggk.';
    419 : IconRow := '.kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.';
    420 : IconRow := '..DDDDDDDDDDDDDDDDDDDDDDDDDDDD..';
    421 : IconRow := '...DDDDDDDDDDDDDDDDDDDDDDDDDD...';
    422 : IconRow := '................................';
    423 : IconRow := '................................';
  End;
End;

Function IcoCode(C : Char) : LongInt;
Begin
  Case C Of
    'k' : IcoCode := 0; 'w' : IcoCode := 2; 'b' : IcoCode := 3; 'l' : IcoCode := 4;
    'd' : IcoCode := 5; 'g' : IcoCode := 6; 'G' : IcoCode := 7; 'D' : IcoCode := 8;
    'r' : IcoCode := 9; 'y' : IcoCode := 10; 'v' : IcoCode := 11; 'c' : IcoCode := 12;
    'o' : IcoCode := 13; 'p' : IcoCode := 14; 'm' : IcoCode := 15;
  Else
    IcoCode := 255;
  End;
End;

Function IconFile(I : LongInt) : String;
Begin
  Case I Of
    1 : IconFile := 'icon.dir';
    2 : IconFile := 'icon.exe';
    3 : IconFile := 'icon.txt';
    4 : IconFile := 'icon.drv';
  Else
    IconFile := '';
  End;
End;

{ fichier d'icone de /D0/CMDS/ICONS : 'I' 'C' largeur hauteur, puis un
  octet par point (couleur 0 a 15, 255 = transparent) ; rend sa taille }
Function IconData(I, A : LongInt) : LongInt;
Var R, X : LongInt; S : String;
Begin
  IconData := 0;
  If IconFile(I) = '' Then Exit;
  PokeB(A, Ord('I')); PokeB(A + 1, Ord('C')); PokeB(A + 2, 32); PokeB(A + 3, 24);
  For R := 0 To 23 Do
  Begin
    S := IconRow(I, R);
    For X := 0 To 31 Do
      If X < Length(S) Then PokeB(A + 4 + R * 32 + X, IcoCode(S[X + 1])) Else PokeB(A + 4 + R * 32 + X, 255);
  End;
  IconData := 4 + 32 * 24;
End;

{ cree le disque /D0 (image vide de 1440 secteurs et ses fichiers) }
Procedure BuildD0(Path : String);
Var Root, Cmds, Src, Sys, Defs, I, Ofs, Len, K : LongInt; N : String;
Begin
  If Level2 Then N := 'OS2-Zero OS-9 Level II' Else N := 'OS2-Zero OS-9 Level I';
  If DrvFormat(0, 1440, N, Path) <> 0 Then Exit;
  Root := Drv[0].RootFD;
  Cmds := DirCreate(0, Root, 'CMDS', $BF);
  Src := DirCreate(0, Root, 'SRC', $BF);
  Defs := DirCreate(0, Root, 'DEFS', $BF);
  Sys := DirCreate(0, Root, 'SYS', $BF);
  For I := 1 To SmpN Do
  Begin
    N := SmpInfo(I, Ofs, Len);
    For K := 0 To Len - 1 Do IoBuf[K] := SmpBytes[Ofs + K];
    If Cmds > 0 Then MakeFile(0, Cmds, N, LongInt(@IoBuf), Len, $3F);
    Case I Of
      1 : Src1;
      2 : Src2;
      3 : Src3;
      4 : Src4;
      5 : Src5;
      6 : Src6;
      7 : Src7;
    End;
    If Src > 0 Then MakeFile(0, Src, N + '.a', LongInt(@TxBuf), TxLen, $0B);
  End;
  SrcDefs;
  If Defs > 0 Then MakeFile(0, Defs, 'os9defs', LongInt(@TxBuf), TxLen, $0B);
  TxtErrMsg;
  If Sys > 0 Then MakeFile(0, Sys, 'errmsg', LongInt(@TxBuf), TxLen, $0B);
  TxtStartup;
  MakeFile(0, Root, 'startup', LongInt(@TxBuf), TxLen, $0B);
  TxtLisez;
  MakeFile(0, Root, 'LisezMoi', LongInt(@TxBuf), TxLen, $0B);
  If Level2 And (Cmds > 0) Then
  Begin
    For I := 1 To 30 Do
    Begin
      N := StubName(I);
      Len := MakeStub(N, N + ' : utilitaire du shell d''OS2-Zero (tapez ' + N + ' sans chemin)');
      MakeFile(0, Cmds, N, LongInt(@IoBuf), Len, $3F);
    End;
    { CMDS/ICONS : les icones de Multi-Vue (32 x 24, un octet par point,
      couleurs 0 a 15 ; voir GuiIcon dans le frontal) }
    K := DirCreate(0, Cmds, 'ICONS', $BF);
    If K > 0 Then
      For I := 1 To 4 Do
      Begin
        Len := IconData(I, LongInt(@IoBuf));
        If Len > 0 Then MakeFile(0, K, IconFile(I), LongInt(@IoBuf), Len, $0B);
      End;
  End;
  DrvFlush(0);
End;

Procedure TermNote(S : String);
Begin
  If CurX <> 0 Then TermLn('');
  TermLn(S);
  If (ShState = SH_READ) And (LeOwner = PID_SHELL) Then TermStr('OS9: ' + LeBuf);
End;

Procedure SetDefOpt;
Var K : LongInt;
Begin
  For K := 0 To 31 Do DefOpt[K] := 0;
  DefOpt[2] := 1; DefOpt[4] := 1; DefOpt[5] := 1; DefOpt[7] := 1; DefOpt[8] := TRows;
  DefOpt[9] := 8; DefOpt[10] := $18; DefOpt[11] := $0D; DefOpt[12] := $1B; DefOpt[13] := 4;
  DefOpt[14] := 1; DefOpt[15] := $17; DefOpt[16] := 3; DefOpt[17] := 5; DefOpt[18] := 8;
  DefOpt[19] := 7; DefOpt[24] := $11; DefOpt[25] := $13;
End;

{ libere tout (avant un nouveau demarrage) }
Procedure Os9Halt;
Var I : LongInt;
Begin
  FlushAll;
  For I := 0 To MaxSPath - 1 Do
    If SP[I].Used And (SP[I].PBuf <> Nil) Then BigFree(SP[I].PBuf, PipeSz);
  For I := 0 To NDrv - 1 Do DrvUnmount(I);
End;

{ demarrage : Arg = image a monter sur /D1 ou module a lancer }
Procedure Os9Boot(Arg : String);
Var I, H, Fd, Ep, First, N : LongInt; B : Array[0..1] Of Byte;
Begin
  FillChar(Pr, SizeOf(Pr), 0);
  FillChar(SP, SizeOf(SP), 0);
  FillChar(Md, SizeOf(Md), 0);
  FillChar(PgOwn, SizeOf(PgOwn), 0);
  FillChar(M9, SizeOf(M9), 0);
  For I := 0 To 3 Do PgOwn[I] := PG_SYS;
  PgOwn[$FF] := PG_SYS;
  For I := 0 To MaxProc - 1 Do
    For N := 0 To MaxLocPath - 1 Do Pr[I].Paths[N] := -1;
  Cur := 0; RrNext := 0; PrintErr := False; LastTermPid := 0; SysErr := '';
  LeBuf := ''; LeLast := ''; LeDone := False; LeEof := False; LeOwner := 0; LeOpt := -1;
  ShState := SH_PROMPT; ShLine := ''; ShFgN := 0; PfN := 0; HistN := 0; HistPos := 0;
  ShPrompt := True; ShEcho := False; ShAbort := True; QuitReq := False; ShExQuit := False; PendCmd := '';
  PendTyped := ''; GuiOn := False; GuiRun := False; GuiDone := False; GuiEnter := False; GuiCmd := '';
  EnvLoaded := False;
  ClkOfs := 0; KQH := 0; KQT := 0; LastFlush := NowMs;
  SetDefOpt;
  { modules du systeme (en-tetes valides, code : clrb ; os9 F$Exit) }
  If Level2 Then
  Begin
    { Level II du CoCo 3 : fenetres (WindInt, GrfDrv), Multi-Vue }
    ModSystem('OS9p1', $C1, $81);
    ModSystem('OS9p2', $C1, $81);
    ModSystem('Init', $C0, $81);
    ModSystem('IOMan', $C1, $81);
    ModSystem('RBF', $D1, $81);
    ModSystem('SCF', $D1, $81);
    ModSystem('PipeMan', $D1, $81);
    ModSystem('CC3Disk', $E1, $81);
    ModSystem('D0', $F1, $81);
    ModSystem('D1', $F1, $81);
    ModSystem('CC3IO', $E1, $81);
    ModSystem('WindInt', $C1, $81);
    ModSystem('GrfDrv', $C1, $81);
    ModSystem('Term', $F1, $81);
    ModSystem('W', $F1, $81);
    ModSystem('W1', $F1, $81);
    ModSystem('Pipe', $F1, $81);
    ModSystem('Nil', $F1, $81);
    ModSystem('Clock', $C1, $81);
    ModSystem('SysGo', $C1, $81);
    ModSystem('Shell', $11, $81);
    ModSystem('GShell', $11, $81);
  End
  Else
  Begin
    ModSystem('OS9', $C1, $81);
    ModSystem('OS9p2', $C1, $81);
    ModSystem('Init', $C0, $81);
    ModSystem('IOMan', $C1, $81);
    ModSystem('RBF', $D1, $81);
    ModSystem('SCF', $D1, $81);
    ModSystem('PipeMan', $D1, $81);
    ModSystem('CCDisk', $E1, $81);
    ModSystem('D0', $F1, $81);
    ModSystem('D1', $F1, $81);
    ModSystem('CCIO', $E1, $81);
    ModSystem('Term', $F1, $81);
    ModSystem('Pipe', $F1, $81);
    ModSystem('Nil', $F1, $81);
    ModSystem('Clock', $C1, $81);
    ModSystem('SysGo', $C1, $81);
    ModSystem('Shell', $11, $81);
  End;
  { processus de l'hote : SysGo (1) et Shell (2) }
  Pr[1].State := PS_HOST; Pr[1].Name := 'SysGo'; Pr[1].Prio := 128; Pr[1].ModIx := -1;
  Pr[2].State := PS_HOST; Pr[2].Name := 'Shell'; Pr[2].Parent := 1; Pr[2].Prio := 128; Pr[2].ModIx := -1;
  Pr[1].MemPg := 1; Pr[2].MemPg := 4;
  ShTerm := SPNew(PK_TERM);
  SP[ShTerm].Refs := 3;
  For I := 0 To 2 Do Pr[2].Paths[I] := ShTerm;
  { /D0 }
  If DrvMount(0, D0Path) <> 0 Then BuildD0(D0Path);
  If Not Drv[0].Mounted Then BuildD0('');
  Pr[2].DDrv := 0; Pr[2].DFd := Drv[0].RootFD; Pr[2].DName := '/D0';
  Pr[2].XDrv := 0; Pr[2].XFd := Drv[0].RootFD; Pr[2].XName := '/D0';
  Fd := DirFind(0, Drv[0].RootFD, 'CMDS', Ep);
  If Fd > 0 Then
  Begin
    Pr[2].XFd := Fd; Pr[2].XName := '/D0/CMDS';
  End;
  TermClear;
  CurOn := True;
  If Level2 Then
  Begin
    TermLn('OS-9 Level II - OS2-Zero');
    TermLn('68B09E, noyau, shell et Multi-Vue r'#130'crits en Pascal');
  End
  Else
  Begin
    TermLn('OS-9 Level I - OS2-Zero');
    TermLn('68B09E, noyau et shell');
    TermLn('r'#130'crits en Pascal');
  End;
  { fichier donne sur la ligne de commande }
  If Arg <> '' Then
  Begin
    B[0] := 0; B[1] := 0;
    H := HOpen(Arg, 0);
    If H >= 0 Then
    Begin
      Dummy := HReadAt(H, B, 2);
      HClose(H);
    End;
    If (B[0] = $87) And (B[1] = $CD) Then
    Begin
      H := HOpen(Arg, 0);
      N := HReadAt(H, IoBuf, SizeOf(IoBuf));
      HClose(H);
      I := ModLoadBuf(LongInt(@IoBuf), N, First);
      If (I = 0) And (First >= 0) Then PendCmd := Md[First].Name
      Else TermLn('Module refus'#130' : ' + ErrText(I));
    End
    Else
    Begin
      I := DrvMount(1, Arg);
      If I = 0 Then
      Begin
        TermLn('/D1 = ' + Arg);
        Pr[2].DDrv := 1; Pr[2].DFd := Drv[1].RootFD; Pr[2].DName := '/D1';
        Fd := DirFind(1, Drv[1].RootFD, 'CMDS', Ep);
        If Fd > 0 Then
        Begin
          Pr[2].XDrv := 1; Pr[2].XFd := Fd; Pr[2].XName := '/D1/CMDS';
        End;
      End
      Else TermLn('Image refus'#130'e (' + Arg + ') : ' + ErrText(I));
    End;
  End;
  { startup }
  Fd := DirFind(0, Drv[0].RootFD, 'startup', Ep);
  If Fd > 0 Then Dummy := PfPush(0, Fd);
  { Level II : environnement puis Multi-Vue, tapes d'office }
  If Level2 And (PendCmd = '') Then PendTyped := 'control -e'#13'gshell';
End;

{ un tour de l'emulateur : shell, processus du 6809 (Ms millisecondes au plus) }
Procedure Os9Tick(Ms : LongInt);
Begin
  LePump;
  ShellStep;
  Dummy := Ord(RunProcs(Ms));
  LePump;
  ShellStep;
  If NowMs - LastFlush > 1500 Then
  Begin
    FlushAll;
    LastFlush := NowMs;
  End;
End;

{ le 6809 a-t-il du travail en cours ? }
Function Os9Busy : Boolean;
Var P : LongInt;
Begin
  Os9Busy := False;
  For P := 3 To MaxProc - 1 Do
    If Pr[P].State = PS_ACTIVE Then
    Begin
      Os9Busy := True;
      Exit;
    End;
End;

{ touche du clavier de l'hote (code d'OS-9) }
Procedure HostKey(C : LongInt);
Begin
  If (C = 3) Or (C = 5) Then
  Begin
    If C = 3 Then TermSignal(3) Else TermSignal(2);
    Exit;
  End;
  KeyPut(C);
End;

Procedure HostUp;
Begin
  If (ShState = SH_READ) And (LeOwner = PID_SHELL) Then ShHistory(-1) Else KeyPut($0C);
End;

Procedure HostDown;
Begin
  If (ShState = SH_READ) And (LeOwner = PID_SHELL) Then ShHistory(1) Else KeyPut($0A);
End;

{ ==================================================================== }
{ Mode /TEST : commandes separees par | ; ecran ecrit sur COM1          }
{ ==================================================================== }

Var
  TKeys : Array[0..4095] Of Byte;     { commandes de /TEST }
  TKN : LongInt;

Procedure TestAdd(S : String);
Var K : LongInt;
Begin
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  If (S <> '') And (S[Length(S)] = '"') Then Delete(S, Length(S), 1);
  If TKN > 0 Then
  Begin
    TKeys[TKN] := 13;
    Inc(TKN);
  End;
  For K := 1 To Length(S) Do
    If TKN < SizeOf(TKeys) - 2 Then
    Begin
      If S[K] = '|' Then TKeys[TKN] := 13 Else TKeys[TKN] := Ord(S[K]);
      Inc(TKN);
    End;
End;

Procedure TestRun(Arg : String);
Var K, T0, Idle : LongInt;
Begin
  TrOn := True; TrLine := '';
  TermSetSize(80, 24);
  Os9Boot(Arg);
  If TKN > 0 Then
  Begin
    TKeys[TKN] := 13;
    Inc(TKN);
  End;
  K := 0;
  T0 := NowMs; Idle := 0;
  Repeat
    While (K < TKN) And (KeyCount < 400) Do
    Begin
      KeyPut(TKeys[K]);
      Inc(K);
    End;
    Os9Tick(30);
    If GuiEnter Then
    Begin
      { gshell : pas d'interface graphique en mode /TEST }
      GuiEnter := False;
      TermLn('(gshell : Multi-Vue est graphique, absent en mode /TEST)');
    End;
    If (K >= TKN) And (KeyCount = 0) And (ShState = SH_READ) And (ShLine = '') And (PfN = 0) And Not Os9Busy Then Inc(Idle)
    Else Idle := 0;
  Until (Idle > 20) Or QuitReq Or (NowMs - T0 > 30000) Or (NowMs - T0 < 0);
  TrFlush;
  FlushAll;
  ComOut('OS9 /TEST : fin');
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Frontal d'OS2-Zero : fenetre de Presentation Manager                  }
{ ==================================================================== }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DBLCLK = $0073; WM_BUTTON1UP = $0072;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_ICONWARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BREAK = $04; VK_BACKSPACE = $05; VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F4 = $23;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_INSERT = $1A;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  CM_MOUNT = 101; CM_UNMOUNT = 102; CM_RESET = 103; CM_QUIT = 104;
  CM_COL32 = 201; CM_COL80 = 202; CM_GREEN = 203; CM_WHITE = 204; CM_MV = 205; CM_PROMPT = 206;
  CM_HELP = 301; CM_ABOUT = 302;
  CM_COPY = 401; CM_PASTE = 402; CM_SELALL = 403;
  FbMaxW = 640; FbMaxH = 400;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';
Function VioSetState(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetState';
Function VioSetCurType(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KVideo(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';
Function KMouRead(P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMouRead';
Function DosLoadModule(PFail, CbFail, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(Hmod, Ordinal, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';

Var
  Hab, Hmq, Frame, Client, InDlg : LongInt;
  Fb : Array[0..FbMaxW * FbMaxH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  FbW, FbH, CellW, CellH : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  MenuT : Array[0..2047] Of Byte;
  MenuLen, HMenu : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..1023] Of Byte;
  Cols80, TxtWhite, BlinkOn : Boolean;
  BlinkT, DrawnCx, DrawnCy : LongInt;
  { curseur du VDG en 32 colonnes : un pave qui change de couleur chaque
    seconde (couleurs du VDG du CoCo, sauf le vert du fond) }
  CurCol, CurColT : LongInt;
  CfgPath, LastDir : String;
  NeedFull : Boolean;
  { selection a la souris (ecran texte) : cellules SelA a SelB (indice
    Y * TCols + X, dans l'ordre de lecture) }
  SelOn, SelDrag : Boolean;
  SelA, SelB : LongInt;
  { texte colle (presse-papiers) en attente d'etre tape }
  PasteBuf : Array[0..32767] Of Byte;
  PasteN, PasteP : LongInt;
  ClipBuf : Array[0..4095] Of Byte;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  PokeW(LongInt(@Inf), 14); PokeW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := PeekL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := PeekB(P + K);
End;

{ reglages : C:\OS9\OS9.CFG (colonnes, couleur) }
Procedure LoadCfg;
Var H : LongInt; B : Array[0..1] Of Byte;
Begin
  H := HOpen(CfgPath, 0);
  If H < 0 Then Exit;
  If HReadAt(H, B, 2) = 2 Then
  Begin
    Cols80 := B[0] = 80;
    TxtWhite := B[1] = 1;
  End;
  HClose(H);
End;

Procedure SaveCfg;
Var H : LongInt; B : Array[0..1] Of Byte;
Begin
  If Cols80 Then B[0] := 80 Else B[0] := 32;
  B[1] := Ord(TxtWhite);
  H := HCreate(CfgPath);
  If H < 0 Then Exit;
  Dummy := HWriteAt(H, B, 2);
  HClose(H);
End;

Function L2Rgb(I : LongInt) : LongInt; Forward;

{ couleurs du curseur du VDG (jaune, bleu, rouge, chamois, cyan, magenta,
  orange) : une par seconde, comme le pave du curseur du CoCo }
Const
  VDGCURN = 7;

Function VdgCurRgb(I : LongInt) : LongInt;
Begin
  Case I Mod VDGCURN Of
    0 : VdgCurRgb := $FFFF40;
    1 : VdgCurRgb := $2020FF;
    2 : VdgCurRgb := $FF2020;
    3 : VdgCurRgb := $F0F0D0;
    4 : VdgCurRgb := $20E0E0;
    5 : VdgCurRgb := $FF20FF;
  Else
    VdgCurRgb := $FF8020;
  End;
End;

{ curseur du VDG : Level I en 32 colonnes (pave de couleur, sans
  clignotement) }
Function VdgCursor : Boolean;
Begin
  VdgCursor := Not Level2 And Not Cols80;
End;

Procedure SetPal;
Var A, C : LongInt;
Begin
  A := LongInt(@Bmi) + 16;
  If Level2 Then
  Begin
    For C := 0 To 15 Do PokeL(A + C * 4, L2Rgb(C));
    Exit;
  End;
  { Level I : ecran du VDG du CoCo, caracteres noirs sur fond vert
    (index 0 = fond, 1 = caracteres) ; ou texte blanc sur noir }
  If TxtWhite Then
  Begin
    PokeL(A, 0);
    PokeL(A + 4, $E8E8E8);
  End
  Else
  Begin
    PokeL(A, $40FF40);
    PokeL(A + 4, 0);
  End;
  PokeL(A + 8, VdgCurRgb(CurCol));
  PokeL(A + 12, 0);
End;

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  PokeL(LongInt(@Bmi), 16);
  PokeL(LongInt(@Bmi) + 4, FbW);
  PokeL(LongInt(@Bmi) + 8, FbH);
  PokeW(LongInt(@Bmi) + 12, 1);
  PokeW(LongInt(@Bmi) + 14, 8);
  SetPal;
End;

{ la cellule (X, Y) est-elle dans la selection ? }
Function InSel(X, Y : LongInt) : Boolean;
Var I, A, B : LongInt;
Begin
  InSel := False;
  If Not SelOn Then Exit;
  I := Y * TCols + X;
  If SelA <= SelB Then Begin A := SelA; B := SelB; End Else Begin A := SelB; B := SelA; End;
  InSel := (I >= A) And (I <= B);
End;

{ dessine la cellule (X, Y) de l'ecran dans l'image }
Procedure DrawCell(X, Y : LongInt; Inv, Cur : Boolean);
Var Ch, Py, Px, Fy, Bits, Base, C, R : LongInt;
Begin
  Ch := Scr[Y * TCols + X];
  For Py := 0 To CellH - 1 Do
  Begin
    If FontH > 0 Then
    Begin
      Fy := (Py * FontH) Div CellH;
      Bits := Font[Ch * FontH + Fy];
    End
    Else Bits := 0;
    R := Y * CellH + Py;
    Base := (FbH - 1 - R) * FbW + X * CellW;
    For Px := 0 To CellW - 1 Do
    Begin
      C := Ord((Bits And ($80 Shr ((Px * 8) Div CellW))) <> 0);
      If Cur Then C := 2 + C
      Else If Inv Then C := C Xor 1;
      Fb[Base + Px] := C;
    End;
  End;
End;

{ met a jour l'image ; rend les rangees changees (R1..R2) }
Function RenderRows(Var R1, R2 : LongInt) : Boolean;
Var Y, X : LongInt; Cv, Vc : Boolean;
Begin
  R1 := TRows; R2 := -1;
  Vc := VdgCursor;
  If Vc Then Cv := CurOn Else Cv := CurOn And BlinkOn;
  If (DrawnCx <> CurX) Or (DrawnCy <> CurY) Or Cv Or True Then
  Begin
    If (DrawnCy >= 0) And (DrawnCy < TRows) Then RowDirty[DrawnCy] := True;
    RowDirty[CurY] := True;
  End;
  For Y := 0 To TRows - 1 Do
    If RowDirty[Y] Then
    Begin
      For X := 0 To TCols - 1 Do
        If Vc And Cv And (X = CurX) And (Y = CurY) Then DrawCell(X, Y, False, True)
        Else DrawCell(X, Y, (Cv And Not Vc And (X = CurX) And (Y = CurY)) <> InSel(X, Y), False);
      RowDirty[Y] := False;
      If Y < R1 Then R1 := Y;
      If Y > R2 Then R2 := Y;
    End;
  DrawnCx := CurX; DrawnCy := CurY;
  ScrDirty := False;
  RenderRows := R2 >= R1;
End;

Procedure BlitRows(Hps, R1, R2 : LongInt);
Var P : Array[0..7] Of LongInt; Y1, Y2 : LongInt;
Begin
  Y1 := R1 * CellH; Y2 := (R2 + 1) * CellH - 1;
  P[0] := 0; P[1] := FbH - 1 - Y2; P[2] := FbW; P[3] := FbH - Y1;
  P[4] := 0; P[5] := FbH - 1 - Y2; P[6] := FbW; P[7] := FbH - Y1;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ OS-9 Level II : ecran du CoCo 3 et Multi-Vue (gshell) recrit en Pascal }
{ ==================================================================== }
{ En Level II (OS9 /L2), l'image fait 640 x 400 points (80 colonnes sur
  25 lignes en mode texte, comme la fenetre de 80 colonnes du CoCo 3).
  La commande gshell (tapee d'office au demarrage, apres control -e)
  donne l'ecran a Multi-Vue, ecrit ici : barre de menus (menu OS-9,
  case de fermeture, Fichiers, Disque, Affichage), icones des lecteurs
  /d0 a /d3 et une fenetre de repertoire (icones de dossiers, de
  programmes et de fichiers). Un double clic sur un programme le lance
  par le shell dans une fenetre de texte ; quand il a fini, un clic ou
  une touche revient aux icones. Quitter Multi-Vue rend l'invite OS9:
  (gshell y revient). Le meme code sert a la fenetre de PM et au plein
  ecran (VESA 640 x 480 ou VGA 16 couleurs) ; en plein ecran, la fleche
  de la souris est dessinee dans l'image. }

Const
  GW = 640; GH = 400;
  GMenuH = 18;
  GC_BLACK = 0; GC_WHITE = 2; GC_BLUE = 3; GC_LBLUE = 4; GC_DESK = 5; GC_LGRAY = 6; GC_GRAY = 7;
  GC_DGRAY = 8; GC_RED = 9; GC_YELLOW = 10;
  { fenetre de repertoire et sa zone d'icones }
  GWX1 = 72; GWY1 = 26; GWX2 = 631; GWY2 = 391;
  GCX1 = 73; GCY1 = 45; GCX2 = 615; GCY2 = 390;
  GCellW = 76; GCellH = 46;
  GMaxItem = 160; GMaxStack = 12;
  { fenetre de texte (programme lance par Multi-Vue) }
  GTxtRows = 21; GTxtY = 36;
  { touches (L2Key) }
  K_UP = 1; K_DOWN = 2; K_LEFT = 3; K_RIGHT = 4; K_ENTER = 5; K_ESC = 6; K_BS = 7; K_DEL = 8;
  K_PGUP = 9; K_PGDN = 10;
  { operations des boites de dialogue }
  GO_NONE = 0; GO_PARAMS = 1; GO_COPY = 2; GO_RENAME = 3; GO_DELETE = 4; GO_MAKDIR = 5;
  GO_MOUNT = 6; GO_NEWDISK = 7; GO_QUITMV = 8; GO_QUITL2 = 9;

Type
  TGItem = Record
    Name : String[29];
    Kind : Byte;                        { 1 repertoire, 2 programme, 3 fichier }
    Fd : LongInt;
  End;

Var
  GIco : Array[1..4, 0..767] Of Byte;
  GIt : Array[0..GMaxItem - 1] Of TGItem;
  GItN, GSel, GTop, GDrvSel : LongInt;
  GWinOn : Boolean;
  GWinD, GWinFd : LongInt;
  GWinPath : String;
  GStD, GStFd : Array[0..GMaxStack - 1] Of LongInt;
  GStPath : Array[0..GMaxStack - 1] Of String[60];
  GStN : LongInt;
  GListView, GSortName : Boolean;
  GMenu, GHover : LongInt;              { menu deroule (-1 aucun), article survole }
  GTxt, GQuiet : Boolean;               { fenetre de texte, commande sans sortie }
  GTxtTitle : String;
  GOut0, GAfter : LongInt;
  GDlg, GDlgOp, GDlgN : LongInt;        { 0 aucune, 1 message, 2 saisie, 3 confirmation }
  GDlgT, GDlgIn, GDlgArg : String;
  GDlgL : Array[1..10] Of String[76];
  GNeed : Boolean;
  GDY1, GDY2 : LongInt;
  GLastT, GLastObj, GClockMin, GScheme : LongInt;
  GSvD, GSvFd : LongInt;
  GSvName : String;
  GPx, GPy : LongInt;                   { souris (plein ecran : fleche dessinee) }
  GPtrOn, GPtrDrawn : Boolean;
  GPtrSx, GPtrSy : LongInt;
  GPtrSave : Array[0..16 * 12 - 1] Of Byte;
  GDblMsg, GDoneShown : Boolean;
  GShad : Array[0..GW * GH - 1] Of Byte;   { image deja montree (fenetre) }
  GShadOk : Boolean;

{ ------------------------------------------------------------ dessin }

Procedure GDirty(Y1, Y2 : LongInt);
Begin
  If Y1 < 0 Then Y1 := 0;
  If Y2 > GH - 1 Then Y2 := GH - 1;
  If Y1 > Y2 Then Exit;
  If GDY2 < GDY1 Then
  Begin
    GDY1 := Y1; GDY2 := Y2;
  End
  Else
  Begin
    If Y1 < GDY1 Then GDY1 := Y1;
    If Y2 > GDY2 Then GDY2 := Y2;
  End;
End;

{ tout redessiner (l'image est refaite en memoire, les rangees Y1..Y2
  sont recopiees a l'ecran) }
Procedure GInval(Y1, Y2 : LongInt);
Begin
  GNeed := True;
  GDirty(Y1, Y2);
End;

Procedure GInvalAll;
Begin
  GInval(0, GH - 1);
End;

Procedure GPix(X, Y, C : LongInt);
Begin
  If (X < 0) Or (Y < 0) Or (X >= GW) Or (Y >= GH) Then Exit;
  Fb[(GH - 1 - Y) * GW + X] := C;
End;

Procedure GFill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > GW - 1 Then X2 := GW - 1;
  If Y2 > GH - 1 Then Y2 := GH - 1;
  If (X1 > X2) Or (Y1 > Y2) Then Exit;
  For Y := Y1 To Y2 Do FillChar(Fb[(GH - 1 - Y) * GW + X1], X2 - X1 + 1, C);
End;

Procedure GFrame(X1, Y1, X2, Y2, C : LongInt);
Begin
  GFill(X1, Y1, X2, Y1, C);
  GFill(X1, Y2, X2, Y2, C);
  GFill(X1, Y1, X1, Y2, C);
  GFill(X2, Y1, X2, Y2, C);
End;

{ caractere de la police 8 x 16 ; Bg = 255 : fond transparent }
Procedure GChar(X, Y, Ch, Fg, Bg : LongInt);
Var R, Bits, Px, Fy : LongInt;
Begin
  For R := 0 To 15 Do
  Begin
    If FontH > 0 Then
    Begin
      Fy := (R * FontH) Div 16;
      Bits := Font[(Ch And 255) * FontH + Fy];
    End
    Else Bits := 0;
    For Px := 0 To 7 Do
      If (Bits And ($80 Shr Px)) <> 0 Then GPix(X + Px, Y + R, Fg)
      Else If Bg <> 255 Then GPix(X + Px, Y + R, Bg);
  End;
End;

Procedure GText(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do GChar(X + (K - 1) * 8, Y, Ord(S[K]), Fg, Bg);
End;

Procedure GIcon(X, Y, I : LongInt);
Var R, C, V : LongInt;
Begin
  If (I < 1) Or (I > 4) Then Exit;
  For R := 0 To 23 Do
    For C := 0 To 31 Do
    Begin
      V := GIco[I, R * 32 + C];
      If V <> 255 Then GPix(X + C, Y + R, V);
    End;
End;

{ icones : /D0/CMDS/ICONS (fichiers ecrits par BuildD0), sinon celles
  du programme }
Procedure GLoadIcons;
Var I, Fd, Ep, K, Ok : LongInt; Buf : Array[0..799] Of Byte;
Begin
  Fd := DirFind(0, Drv[0].RootFD, 'CMDS', Ep);
  If Fd > 0 Then Fd := DirFind(0, Fd, 'ICONS', Ep);
  For I := 1 To 4 Do
  Begin
    Ok := 0;
    If Fd > 0 Then
    Begin
      K := DirFind(0, Fd, IconFile(I), Ep);
      If K > 0 Then
        If FileRead(0, K, 0, 772, LongInt(@Buf)) = 772 Then
          If (Buf[0] = Ord('I')) And (Buf[1] = Ord('C')) And (Buf[2] = 32) And (Buf[3] = 24) Then Ok := 1;
    End;
    If Ok = 0 Then Dummy := IconData(I, LongInt(@Buf));
    For K := 0 To 767 Do GIco[I, K] := Buf[4 + K];
  End;
End;

{ ----------------------------------------------------------- menus }

Function GMenuTitle(M : LongInt) : String;
Begin
  Case M Of
    1 : GMenuTitle := 'Fichiers';
    2 : GMenuTitle := 'Disque';
    3 : GMenuTitle := 'Affichage';
  Else
    GMenuTitle := 'OS9';
  End;
End;

Function GMenuX(M : LongInt) : LongInt;
Begin
  Case M Of
    0 : GMenuX := 4;
    1 : GMenuX := 68;
    2 : GMenuX := 68 + 8 * 8 + 16;
    3 : GMenuX := 68 + 8 * 8 + 16 + 6 * 8 + 16;
  Else
    GMenuX := 0;
  End;
End;

Function GMenuW(M : LongInt) : LongInt;
Begin
  If M = 0 Then GMenuW := 34 Else GMenuW := Length(GMenuTitle(M)) * 8 + 16;
End;

Function GMenuN(M : LongInt) : LongInt;
Begin
  Case M Of
    0 : GMenuN := 7;
    1 : GMenuN := 12;
    2 : GMenuN := 7;
    3 : GMenuN := 5;
  Else
    GMenuN := 0;
  End;
End;

{ articles ('-' : separateur) }
Function GItem(M, K : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case M * 100 + K Of
    1 : S := 'A propos de Multi-Vue...';
    2 : S := 'Horloge...';
    3 : S := 'Calendrier...';
    4 : S := '-';
    5 : S := 'Couleurs bleues';
    6 : S := 'Couleurs grises';
    7 : S := 'Couleurs vertes';
    101 : S := 'Ouvrir';
    102 : S := 'Ex'#130'cuter avec param'#138'tres...';
    103 : S := 'Lister';
    104 : S := 'Infos...';
    105 : S := '-';
    106 : S := 'Copier...';
    107 : S := 'Renommer...';
    108 : S := 'Supprimer';
    109 : S := 'Nouveau r'#130'pertoire...';
    110 : S := '-';
    111 : S := 'Quitter Multi-Vue';
    112 : S := 'Quitter OS-9 Level II';
    201 : S := 'Monter une image...';
    202 : S := 'Nouvelle disquette...';
    203 : S := 'D'#130'monter';
    204 : S := '-';
    205 : S := 'Espace libre (free)';
    206 : S := 'Modules (mdir)';
    207 : S := 'Processus (procs)';
    301 : S := 'Ic'#147'nes';
    302 : S := 'Liste d'#130'taill'#130'e';
    303 : S := '-';
    304 : S := 'Trier par nom';
    305 : S := 'Actualiser';
  End;
  GItem := S;
End;

Function GDropW(M : LongInt) : LongInt;
Var K, W : LongInt;
Begin
  W := 0;
  For K := 1 To GMenuN(M) Do
    If Length(GItem(M, K)) > W Then W := Length(GItem(M, K));
  GDropW := W * 8 + 32;
End;

Function GItemY(M, K : LongInt) : LongInt;
Var I, Y : LongInt;
Begin
  Y := GMenuH + 3;
  For I := 1 To K - 1 Do
    If GItem(M, I) = '-' Then Y := Y + 8 Else Y := Y + 16;
  GItemY := Y;
End;

Function GDropH(M : LongInt) : LongInt;
Begin
  GDropH := GItemY(M, GMenuN(M) + 1) - GMenuH + 3;
End;

Function GChecked(M, K : LongInt) : Boolean;
Begin
  GChecked := False;
  If M = 0 Then GChecked := (K >= 5) And (K - 5 = GScheme)
  Else If M = 3 Then
    Case K Of
      1 : GChecked := Not GListView;
      2 : GChecked := GListView;
      4 : GChecked := GSortName;
    End;
End;

{ ------------------------------------------------- repertoire ouvert }

Function GKindOf(D, Fd : LongInt) : LongInt;
Var B : Array[0..1] Of Byte;
Begin
  If IsDirFd(D, Fd) Then
  Begin
    GKindOf := 1;
    Exit;
  End;
  GKindOf := 3;
  If (FdAtt(D, Fd) And $04) <> 0 Then
    If FileRead(D, Fd, 0, 2, LongInt(@B)) = 2 Then
      If (B[0] = $87) And (B[1] = $CD) Then GKindOf := 2;
End;

Procedure GLoadDir;
Var I, Lsn, K, J : LongInt; N : String; T : TGItem;
Begin
  GItN := 0; GSel := -1; GTop := 0;
  If Not GWinOn Then Exit;
  If Not Drv[GWinD].Mounted Then
  Begin
    GWinOn := False;
    Exit;
  End;
  I := 0;
  While DirEntry(GWinD, GWinFd, I, N, Lsn) Do
  Begin
    If (N <> '') And (N[1] <> '.') And (Lsn > 0) And (GItN < GMaxItem) Then
    Begin
      GIt[GItN].Name := N;
      GIt[GItN].Fd := Lsn;
      GIt[GItN].Kind := GKindOf(GWinD, Lsn);
      Inc(GItN);
    End;
    Inc(I);
  End;
  If GSortName Then
    For K := 1 To GItN - 1 Do
    Begin
      T := GIt[K];
      J := K - 1;
      While (J >= 0) And (LoStr(GIt[J].Name) > LoStr(T.Name)) Do
      Begin
        GIt[J + 1] := GIt[J];
        Dec(J);
      End;
      GIt[J + 1] := T;
    End;
End;

Procedure GOpenDir(D, Fd : LongInt; Path : String; Push : Boolean);
Begin
  If Push And GWinOn And (GStN < GMaxStack) Then
  Begin
    GStD[GStN] := GWinD; GStFd[GStN] := GWinFd; GStPath[GStN] := GWinPath;
    Inc(GStN);
  End;
  If Not Push Then GStN := 0;
  GWinOn := True;
  GWinD := D; GWinFd := Fd; GWinPath := Path;
  GLoadDir;
  GInvalAll;
End;

{ case de fermeture : repertoire parent (celui d'ou on venait), sinon
  la fenetre se ferme }
Procedure GWinBack;
Begin
  If GStN > 0 Then
  Begin
    Dec(GStN);
    GWinD := GStD[GStN]; GWinFd := GStFd[GStN]; GWinPath := GStPath[GStN];
    GLoadDir;
  End
  Else GWinOn := False;
  GInvalAll;
End;

Function GDrvName(D : LongInt) : String;
Begin
  GDrvName := '/d' + Chr(48 + D);
End;

Function GDrvShown(D : LongInt) : Boolean;
Begin
  GDrvShown := (D <= 1) Or Drv[D].Mounted;
End;

Function GDrvY(D : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To D - 1 Do
    If GDrvShown(I) Then Inc(N);
  GDrvY := 30 + N * 58;
End;

Function GCols : LongInt;
Begin
  If GListView Then GCols := 1 Else GCols := (GCX2 - GCX1 - 3) Div GCellW;
End;

Function GVisRows : LongInt;
Begin
  If GListView Then GVisRows := (GCY2 - GCY1 - 4) Div 16 Else GVisRows := (GCY2 - GCY1 - 4) Div GCellH;
End;

Function GRows : LongInt;
Begin
  GRows := (GItN + GCols - 1) Div GCols;
End;

Function GFullPath(N : String) : String;
Begin
  GFullPath := GWinPath + '/' + N;
End;

{ ---------------------------------------------------------- dessins }

Procedure GDrawMenuBar;
Var M, X : LongInt; Y, Mo, D, H, Mi, S : LongInt; T : String;
Begin
  GFill(0, 0, GW - 1, GMenuH - 2, GC_WHITE);
  GFill(0, GMenuH - 1, GW - 1, GMenuH - 1, GC_BLACK);
  { menu OS-9 (logo) }
  If GMenu = 0 Then GFill(2, 0, 38, GMenuH - 2, GC_BLUE);
  GFill(5, 2, 35, 14, GC_BLUE);
  GFrame(5, 2, 35, 14, GC_BLACK);
  GText(8, 0, 'OS9', GC_WHITE, 255);
  { case de fermeture de Multi-Vue }
  GFrame(44, 2, 58, 14, GC_BLACK);
  GChar(47, 0, Ord('x'), GC_BLACK, 255);
  For M := 1 To 3 Do
  Begin
    X := GMenuX(M);
    If GMenu = M Then
    Begin
      GFill(X, 0, X + GMenuW(M) - 1, GMenuH - 2, GC_BLUE);
      GText(X + 8, 1, GMenuTitle(M), GC_WHITE, 255);
    End
    Else GText(X + 8, 1, GMenuTitle(M), GC_BLUE, 255);
  End;
  Os9Clock(Y, Mo, D, H, Mi, S);
  T := Z2Str(H) + ':' + Z2Str(Mi);
  GText(GW - 8 - Length(T) * 8, 1, T, GC_BLUE, 255);
  GClockMin := H * 60 + Mi;
End;

Procedure GDrawDrop;
Var X, W, K, Y : LongInt; S : String;
Begin
  If GMenu < 0 Then Exit;
  X := GMenuX(GMenu);
  W := GDropW(GMenu);
  If X + W > GW - 4 Then X := GW - 4 - W;
  GFill(X + 4, GMenuH + 4, X + W + 3, GMenuH + GDropH(GMenu) + 3, GC_DGRAY);
  GFill(X, GMenuH, X + W - 1, GMenuH + GDropH(GMenu) - 1, GC_WHITE);
  GFrame(X, GMenuH - 1, X + W - 1, GMenuH + GDropH(GMenu) - 1, GC_BLACK);
  For K := 1 To GMenuN(GMenu) Do
  Begin
    S := GItem(GMenu, K);
    Y := GItemY(GMenu, K);
    If S = '-' Then GFill(X + 4, Y + 3, X + W - 5, Y + 3, GC_GRAY)
    Else
    Begin
      If K = GHover Then
      Begin
        GFill(X + 2, Y, X + W - 3, Y + 15, GC_BLUE);
        GText(X + 20, Y, S, GC_WHITE, 255);
        If GChecked(GMenu, K) Then GChar(X + 6, Y, 251, GC_WHITE, 255);
      End
      Else
      Begin
        GText(X + 20, Y, S, GC_BLUE, 255);
        If GChecked(GMenu, K) Then GChar(X + 6, Y, 251, GC_BLUE, 255);
      End;
    End;
  End;
End;

Procedure GDrawDrives;
Var D, Y : LongInt; S : String;
Begin
  For D := 0 To NDrv - 1 Do
    If GDrvShown(D) Then
    Begin
      Y := GDrvY(D);
      GIcon(16, Y, 4);
      S := GDrvName(D);
      If GDrvSel = D Then
      Begin
        GFill(18, Y + 26, 18 + Length(S) * 8 + 3, Y + 41, GC_WHITE);
        GText(20, Y + 26, S, GC_BLUE, 255);
      End
      Else GText(20, Y + 26, S, GC_WHITE, 255);
      If Not Drv[D].Mounted Then GFill(16, Y + 23, 47, Y + 23, GC_RED);
    End;
End;

Function GShort(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N - 1) + '~';
  GShort := S;
End;

Procedure GDrawItem(I : LongInt);
Var C, R, X, Y, Fg, Bg, A, Fd : LongInt; S, T : String;
Begin
  If GListView Then
  Begin
    R := I - GTop;
    If (R < 0) Or (R >= GVisRows) Then Exit;
    Y := GCY1 + 2 + R * 16;
    X := GCX1 + 4;
    If I = GSel Then
    Begin
      GFill(GCX1 + 1, Y, GCX2 - 1, Y + 15, GC_BLUE);
      Fg := GC_WHITE;
    End
    Else Fg := GC_BLACK;
    Fd := GIt[I].Fd;
    Case GIt[I].Kind Of
      1 : T := '<r'#130'p>';
      2 : T := 'prog';
    Else
      T := '';
    End;
    S := PadR(GIt[I].Name, 16) + ' ' + PadR(T, 6) + RStr(FdSize(GWinD, Fd), 7) + '  ' + AttrStr(FdAtt(GWinD, Fd));
    A := Fd * 256;
    S := S + '  ' + Z2Str(DB(GWinD, A + 3) Mod 100) + '/' + Z2Str(DB(GWinD, A + 4)) + '/' + Z2Str(DB(GWinD, A + 5)) +
         ' ' + Z2Str(DB(GWinD, A + 6)) + ':' + Z2Str(DB(GWinD, A + 7));
    GText(X, Y, Copy(S, 1, (GCX2 - X) Div 8), Fg, 255);
    Exit;
  End;
  C := I Mod GCols;
  R := I Div GCols - GTop;
  If (R < 0) Or (R >= GVisRows) Then Exit;
  X := GCX1 + 4 + C * GCellW;
  Y := GCY1 + 4 + R * GCellH;
  GIcon(X + (GCellW - 32) Div 2, Y, GIt[I].Kind);
  S := GShort(GIt[I].Name, 9);
  If I = GSel Then
  Begin
    Fg := GC_WHITE; Bg := GC_BLUE;
    GFill(X + (GCellW - Length(S) * 8) Div 2 - 2, Y + 26, X + (GCellW + Length(S) * 8) Div 2 + 1, Y + 41, Bg);
  End
  Else Fg := GC_BLUE;
  GText(X + (GCellW - Length(S) * 8) Div 2, Y + 26, S, Fg, 255);
End;

Procedure GDrawWindow;
Var I, T, H, Y : LongInt; S : String;
Begin
  If Not GWinOn Then Exit;
  GFill(GWX1 + 4, GWY1 + 4, GWX2 + 4, GWY2 + 4, GC_BLACK);
  GFill(GWX1, GWY1, GWX2, GWY2, GC_WHITE);
  GFrame(GWX1, GWY1, GWX2, GWY2, GC_BLACK);
  { titre : chemin du repertoire, case de fermeture }
  GFill(GWX1 + 1, GWY1 + 1, GWX2 - 1, GWY1 + 17, GC_BLUE);
  GFill(GWX1 + 4, GWY1 + 3, GWX1 + 17, GWY1 + 15, GC_WHITE);
  GFrame(GWX1 + 4, GWY1 + 3, GWX1 + 17, GWY1 + 15, GC_BLACK);
  GChar(GWX1 + 7, GWY1 + 1, Ord('x'), GC_BLACK, 255);
  S := LoStr(GWinPath);
  GText((GWX1 + GWX2) Div 2 - Length(S) * 4, GWY1 + 1, S, GC_WHITE, 255);
  GFill(GWX1 + 1, GWY1 + 18, GWX2 - 1, GWY1 + 18, GC_BLACK);
  { barre de defilement }
  GFill(GCX2 + 1, GCY1, GCX2 + 1, GCY2, GC_BLACK);
  GFill(GCX2 + 2, GCY1, GWX2 - 1, GCY2, GC_LGRAY);
  GFrame(GCX2 + 2, GCY1, GWX2 - 1, GCY1 + 15, GC_BLACK);
  GChar(GCX2 + 4, GCY1, 24, GC_BLACK, 255);
  GFrame(GCX2 + 2, GCY2 - 15, GWX2 - 1, GCY2, GC_BLACK);
  GChar(GCX2 + 4, GCY2 - 15, 25, GC_BLACK, 255);
  T := GRows;
  If T > GVisRows Then
  Begin
    H := GCY2 - GCY1 - 33;
    Y := GCY1 + 16 + (H * GTop) Div T;
    GFill(GCX2 + 4, Y, GWX2 - 3, Y + MaxL(8, (H * GVisRows) Div T), GC_BLUE);
  End;
  For I := 0 To GItN - 1 Do GDrawItem(I);
  If GItN = 0 Then GText(GCX1 + 16, GCY1 + 16, '(r'#130'pertoire vide)', GC_GRAY, 255);
End;

Procedure GDrawDialog;
Var W, H, X, Y, K : LongInt;
Begin
  If GDlg = 0 Then Exit;
  W := 480;
  H := 18 + GDlgN * 16 + 44;
  If GDlg = 2 Then H := H + 24;
  X := (GW - W) Div 2; Y := (GH - H) Div 2;
  GFill(X + 5, Y + 5, X + W + 4, Y + H + 4, GC_BLACK);
  GFill(X, Y, X + W - 1, Y + H - 1, GC_WHITE);
  GFrame(X, Y, X + W - 1, Y + H - 1, GC_BLACK);
  GFill(X + 1, Y + 1, X + W - 2, Y + 17, GC_BLUE);
  GText(X + (W - Length(GDlgT) * 8) Div 2, Y + 1, GDlgT, GC_WHITE, 255);
  For K := 1 To GDlgN Do GText(X + 12, Y + 22 + (K - 1) * 16, GDlgL[K], GC_BLACK, 255);
  K := Y + 22 + GDlgN * 16;
  If GDlg = 2 Then
  Begin
    GFrame(X + 12, K + 2, X + W - 13, K + 21, GC_BLACK);
    GText(X + 16, K + 4, Copy(GDlgIn, MaxL(1, Length(GDlgIn) - 54), 55) + '_', GC_BLUE, 255);
    K := K + 24;
  End;
  { boutons }
  GFrame(X + W Div 2 - 110, K + 6, X + W Div 2 - 20, K + 29, GC_BLACK);
  GText(X + W Div 2 - 73, K + 10, 'OK', GC_BLUE, 255);
  If GDlg <> 1 Then
  Begin
    GFrame(X + W Div 2 + 20, K + 6, X + W Div 2 + 110, K + 29, GC_BLACK);
    GText(X + W Div 2 + 33, K + 10, 'Annuler', GC_BLUE, 255);
  End;
End;

{ cellule du terminal dans la fenetre de texte (noir sur blanc) }
Procedure GCell(X, Y : LongInt; Inv : Boolean);
Var Ch, Py, Px, Fy, Bits, Base, Fg, Bg : LongInt;
Begin
  Ch := Scr[Y * TCols + X];
  If Inv Then Begin Fg := GC_WHITE; Bg := GC_BLACK; End Else Begin Fg := GC_BLACK; Bg := GC_WHITE; End;
  For Py := 0 To 15 Do
  Begin
    If FontH > 0 Then
    Begin
      Fy := (Py * FontH) Div 16;
      Bits := Font[Ch * FontH + Fy];
    End
    Else Bits := 0;
    Base := (GH - 1 - (GTxtY + Y * 16 + Py)) * GW + X * 8;
    For Px := 0 To 7 Do
      If (Bits And ($80 Shr Px)) <> 0 Then Fb[Base + Px] := Fg Else Fb[Base + Px] := Bg;
  End;
End;

Procedure GTxtRow(Y : LongInt);
Var X : LongInt; Cv : Boolean;
Begin
  If (Y < 0) Or (Y >= TRows) Or (Y >= GTxtRows) Then Exit;
  Cv := CurOn And BlinkOn And Not GuiDone;
  For X := 0 To TCols - 1 Do GCell(X, Y, Cv And (X = CurX) And (Y = CurY));
End;

Procedure GDrawTxtWin;
Var Y : LongInt; S : String;
Begin
  GFill(0, GMenuH, GW - 1, GTxtY - 1, GC_BLUE);
  GText((GW - Length(GTxtTitle) * 8) Div 2, GMenuH, GTxtTitle, GC_WHITE, 255);
  For Y := 0 To GTxtRows - 1 Do GTxtRow(Y);
  GFill(0, GTxtY + GTxtRows * 16, GW - 1, GH - 1, GC_LGRAY);
  GFill(0, GTxtY + GTxtRows * 16, GW - 1, GTxtY + GTxtRows * 16, GC_BLACK);
  If GuiDone Then S := 'Termin'#130' : cliquez ou appuyez sur une touche pour revenir '#133' Multi-Vue'
  Else S := 'Programme en cours (Ctrl+C interrompt, Ctrl+E arr'#136'te)';
  GText(8, GTxtY + GTxtRows * 16 + 6, S, GC_BLACK, 255);
  For Y := 0 To TRows - 1 Do RowDirty[Y] := False;
  ScrDirty := False;
End;

Procedure GDrawAll;
Begin
  If GTxt Then
  Begin
    GDrawTxtWin;
    GDrawMenuBar;
  End
  Else
  Begin
    GFill(0, GMenuH, GW - 1, GH - 1, GC_DESK);
    GDrawDrives;
    GDrawWindow;
    GDrawMenuBar;
    GDrawDrop;
  End;
  GDrawDialog;
  GNeed := False;
End;

{ ----------------------------------------------------- dialogues }

Procedure GMsg(T : String);
Begin
  GDlg := 1; GDlgT := T; GDlgN := 0; GDlgOp := GO_NONE;
  GInvalAll;
End;

Procedure GLine(S : String);
Begin
  If GDlgN < 10 Then
  Begin
    Inc(GDlgN);
    GDlgL[GDlgN] := S;
  End;
End;

Procedure GAsk(T, L, Def : String; Op : LongInt; A : String);
Begin
  GDlg := 2; GDlgT := T; GDlgN := 0; GLine(L); GDlgIn := Def; GDlgOp := Op; GDlgArg := A;
  GInvalAll;
End;

Procedure GConfirm(T, L : String; Op : LongInt; A : String);
Begin
  GDlg := 3; GDlgT := T; GDlgN := 0; GLine(L); GDlgOp := Op; GDlgArg := A;
  GInvalAll;
End;

{ ----------------------------------------- commandes par le shell }

Procedure GTermRows(N : LongInt);
Begin
  TermSetSize(80, N);
  DefOpt[8] := N;
  If ShTerm >= 0 Then If SP[ShTerm].Used Then SP[ShTerm].Opt[8] := N;
  CurOn := True;
End;

{ lance une ligne de commande par le shell, dans la fenetre de texte ;
  Quiet : sans sortie, on revient tout de suite aux icones }
Procedure GRun(Cmd, Title : String; Quiet : Boolean);
Begin
  If GWinOn Then
  Begin
    Pr[PID_SHELL].DDrv := GWinD; Pr[PID_SHELL].DFd := GWinFd; Pr[PID_SHELL].DName := GWinPath;
  End;
  GMenu := -1;
  GTxt := True; GQuiet := Quiet;
  GTermRows(GTxtRows);
  GOut0 := TermOutN;
  GTxtTitle := Title;
  GuiDone := False; GDoneShown := False;
  GuiCmd := Cmd;
  GInvalAll;
End;

Function GSelName : String;
Begin
  If (GSel >= 0) And (GSel < GItN) Then GSelName := GIt[GSel].Name Else GSelName := '';
End;

Function GCmdFor(I : LongInt) : String;
Begin
  If (GWinD = Pr[PID_SHELL].XDrv) And (GWinFd = Pr[PID_SHELL].XFd) Then GCmdFor := GIt[I].Name
  Else GCmdFor := GFullPath(GIt[I].Name);
End;

Procedure GOpenItem(I : LongInt);
Begin
  If (I < 0) Or (I >= GItN) Then Exit;
  Case GIt[I].Kind Of
    1 : GOpenDir(GWinD, GIt[I].Fd, GFullPath(GIt[I].Name), True);
    2 : GRun(GCmdFor(I), GIt[I].Name + ' - ' + LoStr(GWinPath), False);
  Else
    GRun('list ' + GFullPath(GIt[I].Name), 'list ' + GIt[I].Name, False);
  End;
End;

Function GFreeDrive : LongInt;
Var D, R : LongInt;
Begin
  R := -1;
  For D := 1 To NDrv - 1 Do
    If (R < 0) And Not Drv[D].Mounted Then R := D;
  GFreeDrive := R;
End;

{ lecteur vise par Disque : le lecteur choisi, sinon celui de la
  fenetre ouverte }
Function GTargetDrive : LongInt;
Begin
  If GDrvSel >= 0 Then GTargetDrive := GDrvSel
  Else If GWinOn Then GTargetDrive := GWinD
  Else GTargetDrive := 0;
End;

Procedure GInfos;
Var Fd, A : LongInt; N : String;
Begin
  N := GSelName;
  If N = '' Then
  Begin
    GMsg('Infos');
    GLine('Choisissez d''abord une ic'#147'ne (un clic).');
    Exit;
  End;
  Fd := GIt[GSel].Fd;
  A := Fd * 256;
  GMsg('Infos : ' + N);
  GLine('Chemin : ' + LoStr(GFullPath(N)));
  Case GIt[GSel].Kind Of
    1 : GLine('Genre : r'#130'pertoire');
    2 : GLine('Genre : programme (module OS-9 du 6809)');
  Else
    GLine('Genre : fichier');
  End;
  GLine('Taille : ' + IStr(FdSize(GWinD, Fd)) + ' octets');
  GLine('Attributs : ' + AttrStr(FdAtt(GWinD, Fd)));
  GLine('Modifi'#130' : ' + IStr(1900 + DB(GWinD, A + 3)) + '/' + Z2Str(DB(GWinD, A + 4)) + '/' + Z2Str(DB(GWinD, A + 5)) +
        ' ' + Z2Str(DB(GWinD, A + 6)) + ':' + Z2Str(DB(GWinD, A + 7)));
  GLine('Descripteur : secteur ' + IStr(Fd));
End;

Function MonthFr(M : LongInt) : String;
Begin
  Case M Of
    1 : MonthFr := 'janvier'; 2 : MonthFr := 'f'#130'vrier'; 3 : MonthFr := 'mars'; 4 : MonthFr := 'avril';
    5 : MonthFr := 'mai'; 6 : MonthFr := 'juin'; 7 : MonthFr := 'juillet'; 8 : MonthFr := 'ao'#150't';
    9 : MonthFr := 'septembre'; 10 : MonthFr := 'octobre'; 11 : MonthFr := 'novembre'; 12 : MonthFr := 'd'#130'cembre';
  Else
    MonthFr := '';
  End;
End;

Procedure GCalendar;
Var Y, Mo, D, H, Mi, S, W, N, K : LongInt; L : String;
Begin
  Os9Clock(Y, Mo, D, H, Mi, S);
  GMsg('Calendrier');
  GLine('        ' + MonthFr(Mo) + ' ' + IStr(Y));
  GLine(' lu  ma  me  je  ve  sa  di');
  { DayNum compte 1900 comme bissextile : le 2 janvier 1900 est son lundi }
  W := (DayNum(Y, Mo, 1) - 1) Mod 7;
  If Mo = 12 Then N := 31 Else N := DayNum(Y, Mo + 1, 1) - DayNum(Y, Mo, 1);
  L := '';
  For K := 1 To W Do L := L + '    ';
  For K := 1 To N Do
  Begin
    If K = D Then L := L + '[' + Z2Str(K) + ']' Else L := L + ' ' + Z2Str(K) + ' ';
    If ((W + K) Mod 7) = 0 Then
    Begin
      GLine(L);
      L := '';
    End;
  End;
  If L <> '' Then GLine(L);
End;

Procedure GLeaveTxt;
Begin
  GTxt := False;
  GuiDone := False;
  Pr[PID_SHELL].DDrv := GSvD; Pr[PID_SHELL].DFd := GSvFd; Pr[PID_SHELL].DName := GSvName;
  If GAfter > 0 Then
  Begin
    If Drv[GAfter].Mounted Then GOpenDir(GAfter, Drv[GAfter].RootFD, '/D' + Chr(48 + GAfter), False);
    GAfter := 0;
  End;
  If GWinOn Then
    If Not Drv[GWinD].Mounted Then
    Begin
      GWinOn := False;
      GStN := 0;
    End;
  If GWinOn Then GLoadDir;
  If (GDrvSel >= 0) And Not GDrvShown(GDrvSel) Then GDrvSel := -1;
  GInvalAll;
End;

{ quitter Multi-Vue : retour a l'invite OS9: (80 x 25) }
Procedure GuiLeave;
Begin
  GuiOn := False; GTxt := False; GMenu := -1; GDlg := 0; GuiCmd := ''; GuiRun := False; GuiDone := False;
  Pr[PID_SHELL].DDrv := GSvD; Pr[PID_SHELL].DFd := GSvFd; Pr[PID_SHELL].DName := GSvName;
  GTermRows(25);
  TermLn('Multi-Vue est ferm'#130' : tapez gshell pour y revenir, bye pour quitter OS-9.');
  TermDirtyAll;
  GDY1 := 0; GDY2 := GH - 1;
End;

Procedure GuiStart;
Begin
  GuiEnter := False;
  GuiOn := True; GTxt := False; GMenu := -1; GHover := -1; GDlg := 0; GDrvSel := -1; GAfter := 0;
  GSvD := Pr[PID_SHELL].DDrv; GSvFd := Pr[PID_SHELL].DFd; GSvName := Pr[PID_SHELL].DName;
  GLoadIcons;
  GStN := 0;
  GWinOn := False;
  { fenetre du repertoire d'execution (/D0/CMDS), comme au demarrage de
    Multi-Vue }
  GOpenDir(Pr[PID_SHELL].XDrv, Pr[PID_SHELL].XFd, Pr[PID_SHELL].XName, False);
  GInvalAll;
End;

Procedure GDlgOk;
Var Op, D : LongInt; S, A : String;
Begin
  Op := GDlgOp; S := TrimS(GDlgIn); A := GDlgArg;
  GDlg := 0; GDlgOp := GO_NONE;
  GInvalAll;
  Case Op Of
    GO_PARAMS : GRun(A + ' ' + S, A + ' ' + S, False);
    GO_COPY :
      If S <> '' Then
      Begin
        If S[1] <> '/' Then S := GFullPath(S);
        GRun('copy ' + GFullPath(A) + ' ' + S, 'copy ' + A, True);
      End;
    GO_RENAME : If S <> '' Then GRun('rename ' + GFullPath(A) + ' ' + S, 'rename ' + A, True);
    GO_DELETE : GRun('del ' + GFullPath(A), 'del ' + A, True);
    GO_MAKDIR : If S <> '' Then GRun('makdir ' + GFullPath(S), 'makdir ' + S, True);
    GO_MOUNT, GO_NEWDISK :
      If S <> '' Then
      Begin
        D := GFreeDrive;
        If D < 0 Then
        Begin
          GMsg('Disque');
          GLine('Les lecteurs /d1 '#133' /d3 sont d'#130'j'#133' pris : d'#130'montez-en un.');
        End
        Else
        Begin
          GAfter := D;
          If Op = GO_MOUNT Then GRun('mount /D' + Chr(48 + D) + ' ' + S, 'mount', True)
          Else GRun('mount -n /D' + Chr(48 + D) + ' ' + S, 'mount -n', True);
        End;
      End;
    GO_QUITMV : GuiLeave;
    GO_QUITL2 : QuitReq := True;
  End;
End;

Procedure GDlgCancel;
Begin
  GDlg := 0; GDlgOp := GO_NONE;
  GInvalAll;
End;

Procedure GSetScheme(N : LongInt); Forward;

{ article K du menu M }
Procedure GAct(M, K : LongInt);
Var N : String; D, Y, Mo, Dd, H, Mi, S : LongInt;
Begin
  GMenu := -1;
  GInvalAll;
  N := GSelName;
  Case M * 100 + K Of
    1 :
      Begin
        GMsg('A propos de Multi-Vue');
        GLine('Multi-Vue pour OS-9 Level II - OS2-Zero');
        GLine('Interface graphique du CoCo 3 r'#130#130'crite en Pascal :');
        GLine('lecteurs, fen'#136'tre de r'#130'pertoire, programmes lanc'#130's');
        GLine('par un double clic dans une fen'#136'tre de texte.');
        GLine('Quitter Multi-Vue : la case x ou Fichiers ; gshell revient.');
      End;
    2 :
      Begin
        Os9Clock(Y, Mo, Dd, H, Mi, S);
        GMsg('Horloge');
        GLine('Il est ' + Z2Str(H) + ':' + Z2Str(Mi) + ':' + Z2Str(S) + ', le ' + IStr(Dd) + ' ' + MonthFr(Mo) + ' ' + IStr(Y) + '.');
        GLine('(setime, dans le shell, change l''heure d''OS-9)');
      End;
    3 : GCalendar;
    5, 6, 7 : GSetScheme(K - 5);
    101 : If GSel >= 0 Then GOpenItem(GSel) Else If GDrvSel >= 0 Then
            If Drv[GDrvSel].Mounted Then GOpenDir(GDrvSel, Drv[GDrvSel].RootFD, '/D' + Chr(48 + GDrvSel), False);
    102 :
      If (GSel >= 0) And (GIt[GSel].Kind = 2) Then GAsk('Ex'#130'cuter ' + N, 'Param'#138'tres de ' + N + ' :', '', GO_PARAMS, GCmdFor(GSel))
      Else
      Begin
        GMsg('Ex'#130'cuter');
        GLine('Choisissez d''abord un programme (un clic sur son ic'#147'ne).');
      End;
    103 : If (GSel >= 0) And (GIt[GSel].Kind <> 1) Then GRun('list ' + GFullPath(N), 'list ' + N, False);
    104 : GInfos;
    106 : If (GSel >= 0) And (GIt[GSel].Kind <> 1) Then GAsk('Copier ' + N, 'Copier vers (nom ou chemin OS-9) :', N, GO_COPY, N);
    107 : If GSel >= 0 Then GAsk('Renommer ' + N, 'Nouveau nom :', N, GO_RENAME, N);
    108 :
      If GSel >= 0 Then
      Begin
        If GIt[GSel].Kind = 1 Then
        Begin
          GMsg('Supprimer');
          GLine('Un r'#130'pertoire se supprime par deldir, dans le shell.');
        End
        Else GConfirm('Supprimer', 'Supprimer ' + LoStr(GFullPath(N)) + ' ?', GO_DELETE, N);
      End;
    109 : If GWinOn Then GAsk('Nouveau r'#130'pertoire', 'Nom du r'#130'pertoire :', '', GO_MAKDIR, '');
    111 : GuiLeave;
    112 : GConfirm('Quitter', 'Quitter OS-9 Level II ?', GO_QUITL2, '');
    201 : GAsk('Monter une image', 'Image de disquette OS-9 (.OS9, .DSK, .VDK) :', 'C:\', GO_MOUNT, '');
    202 : GAsk('Nouvelle disquette', 'Fichier de la nouvelle disquette (360 Ko) :', 'C:\OS9\DISQUE.OS9', GO_NEWDISK, '');
    203 :
      Begin
        D := GTargetDrive;
        If D <= 0 Then
        Begin
          GMsg('D'#130'monter');
          GLine('Choisissez /d1, /d2 ou /d3 (un clic sur le lecteur).');
        End
        Else GRun('mount -u /D' + Chr(48 + D), 'mount -u', True);
      End;
    205 : GRun('free /D' + Chr(48 + GTargetDrive), 'free', False);
    206 : GRun('mdir e', 'mdir', False);
    207 : GRun('procs', 'procs', False);
    301 : Begin GListView := False; GTop := 0; End;
    302 : Begin GListView := True; GTop := 0; End;
    304 : Begin GSortName := Not GSortName; GLoadDir; End;
    305 : GLoadDir;
  End;
End;

{ --------------------------------------------------------- souris }

Function GDropAt(X, Y : LongInt) : LongInt;
Var Xm, W, K, Iy : LongInt;
Begin
  GDropAt := -1;
  If GMenu < 0 Then Exit;
  Xm := GMenuX(GMenu);
  W := GDropW(GMenu);
  If Xm + W > GW - 4 Then Xm := GW - 4 - W;
  If (X < Xm) Or (X >= Xm + W) Then Exit;
  For K := 1 To GMenuN(GMenu) Do
  Begin
    Iy := GItemY(GMenu, K);
    If (GItem(GMenu, K) <> '-') And (Y >= Iy) And (Y < Iy + 16) Then GDropAt := K;
  End;
End;

Function GTitleAt(X, Y : LongInt) : LongInt;
Var M : LongInt;
Begin
  GTitleAt := -1;
  If Y >= GMenuH Then Exit;
  For M := 0 To 3 Do
    If (X >= GMenuX(M)) And (X < GMenuX(M) + GMenuW(M)) Then GTitleAt := M;
End;

Function GItemAt(X, Y : LongInt) : LongInt;
Var C, R, I : LongInt;
Begin
  GItemAt := -1;
  If Not GWinOn Then Exit;
  If (X < GCX1) Or (X > GCX2) Or (Y < GCY1) Or (Y > GCY2) Then Exit;
  If GListView Then
  Begin
    I := GTop + (Y - GCY1 - 2) Div 16;
    If (Y >= GCY1 + 2) And (I >= 0) And (I < GItN) Then GItemAt := I;
    Exit;
  End;
  C := (X - GCX1 - 4) Div GCellW;
  R := (Y - GCY1 - 4) Div GCellH;
  If (X < GCX1 + 4) Or (Y < GCY1 + 4) Or (C >= GCols) Or (R >= GVisRows) Then Exit;
  I := (GTop + R) * GCols + C;
  If I < GItN Then GItemAt := I;
End;

Function GDriveAt(X, Y : LongInt) : LongInt;
Var D, Yd : LongInt;
Begin
  GDriveAt := -1;
  For D := 0 To NDrv - 1 Do
    If GDrvShown(D) Then
    Begin
      Yd := GDrvY(D);
      If (X >= 10) And (X < 56) And (Y >= Yd) And (Y < Yd + 44) Then GDriveAt := D;
    End;
End;

Procedure GScroll(N : LongInt);
Var Mx : LongInt;
Begin
  Mx := MaxL(0, GRows - GVisRows);
  GTop := MaxL(0, MinL(Mx, GTop + N));
  GInvalAll;
End;

{ double clic : message WM_BUTTON1DBLCLK de PM (GDblMsg), sinon deux
  clics sur le meme objet a moins de 600 ms (plein ecran) }
Function GDouble(Obj : LongInt) : Boolean;
Var T : LongInt; R : Boolean;
Begin
  T := NowMs;
  If GDblMsg Then R := Obj = GLastObj
  Else R := (Obj = GLastObj) And (T - GLastT < 600) And (T - GLastT >= 0);
  GLastObj := Obj; GLastT := T;
  If R Then GLastObj := -1;
  GDouble := R;
End;

{ clic du bouton gauche }
Procedure GuiClick(X, Y : LongInt);
Var M, K, W, H, Dx, Dy, Bx : LongInt;
Begin
  If Not GuiOn Then Exit;
  If GDlg <> 0 Then
  Begin
    W := 480;
    H := 18 + GDlgN * 16 + 44;
    If GDlg = 2 Then H := H + 24;
    Dx := (GW - W) Div 2; Dy := (GH - H) Div 2;
    K := Dy + 22 + GDlgN * 16;
    If GDlg = 2 Then K := K + 24;
    If (Y >= K + 6) And (Y <= K + 29) Then
    Begin
      Bx := Dx + W Div 2;
      If (X >= Bx - 110) And (X <= Bx - 20) Then
      Begin
        If GDlg = 1 Then GDlgCancel Else GDlgOk;
      End
      Else If (GDlg <> 1) And (X >= Bx + 20) And (X <= Bx + 110) Then GDlgCancel;
    End;
    Exit;
  End;
  If GTxt Then
  Begin
    If GuiDone Then GLeaveTxt;
    Exit;
  End;
  If GMenu >= 0 Then
  Begin
    K := GDropAt(X, Y);
    If K > 0 Then
    Begin
      GAct(GMenu, K);
      Exit;
    End;
    M := GTitleAt(X, Y);
    If (M >= 0) And (M <> GMenu) Then
    Begin
      GMenu := M; GHover := -1;
    End
    Else GMenu := -1;
    GInvalAll;
    Exit;
  End;
  If Y < GMenuH Then
  Begin
    If (X >= 44) And (X <= 58) Then
    Begin
      GuiLeave;
      Exit;
    End;
    M := GTitleAt(X, Y);
    If M >= 0 Then
    Begin
      GMenu := M; GHover := -1;
      GInvalAll;
    End;
    Exit;
  End;
  If GWinOn And (X >= GWX1) And (X <= GWX2) And (Y >= GWY1) And (Y <= GWY2) Then
  Begin
    GDrvSel := -1;
    If (Y <= GWY1 + 17) Then
    Begin
      If (X >= GWX1 + 4) And (X <= GWX1 + 17) Then GWinBack;
      Exit;
    End;
    If X > GCX2 Then
    Begin
      If Y <= GCY1 + 15 Then GScroll(-1)
      Else If Y >= GCY2 - 15 Then GScroll(1)
      Else If Y < (GCY1 + GCY2) Div 2 Then GScroll(-GVisRows)
      Else GScroll(GVisRows);
      Exit;
    End;
    K := GItemAt(X, Y);
    GSel := K;
    GInvalAll;
    If (K >= 0) And GDouble(K) Then GOpenItem(K);
    Exit;
  End;
  K := GDriveAt(X, Y);
  If K >= 0 Then
  Begin
    GDrvSel := K; GSel := -1;
    GInvalAll;
    If GDouble(1000 + K) Then
    Begin
      If Drv[K].Mounted Then GOpenDir(K, Drv[K].RootFD, '/D' + Chr(48 + K), False)
      Else
      Begin
        GMsg(GDrvName(K));
        GLine('Pas de disquette dans ' + GDrvName(K) + ' : Disque - Monter une image...');
      End;
    End;
    Exit;
  End;
  GDrvSel := -1; GSel := -1;
  GInvalAll;
End;

{ deplacement : article survole d'un menu deroule }
Procedure GuiMove(X, Y : LongInt);
Var K, M : LongInt;
Begin
  GPx := X; GPy := Y;
  If Not GuiOn Or (GMenu < 0) Or (GDlg <> 0) Then Exit;
  K := GDropAt(X, Y);
  If K <> GHover Then
  Begin
    GHover := K;
    GInval(GMenuH, GMenuH + GDropH(GMenu) + 4);
  End;
  M := GTitleAt(X, Y);
  If (M >= 0) And (M <> GMenu) Then
  Begin
    GMenu := M; GHover := -1;
    GInvalAll;
  End;
End;

{ -------------------------------------------------------- clavier }

{ touche pour OS-9 (invite OS9: ou programme dans la fenetre de texte) }
Procedure Os9Key(Ch, K : LongInt);
Begin
  Case K Of
    K_UP : HostUp;
    K_DOWN : HostDown;
    K_LEFT, K_BS : KeyPut(8);
    K_RIGHT : KeyPut(9);
    K_DEL : KeyPut($18);
    K_ENTER : KeyPut(13);
    K_ESC : KeyPut($1B);
  Else
    If Ch > 0 Then HostKey(Ch);
  End;
End;

Procedure GuiKey(Ch, K : LongInt);
Var N : LongInt;
Begin
  If GDlg <> 0 Then
  Begin
    If K = K_ENTER Then
    Begin
      If GDlg = 1 Then GDlgCancel Else GDlgOk;
    End
    Else If K = K_ESC Then GDlgCancel
    Else If GDlg = 2 Then
    Begin
      If K = K_BS Then
      Begin
        If GDlgIn <> '' Then Delete(GDlgIn, Length(GDlgIn), 1);
      End
      Else If (K = 0) And (Ch >= 32) And (Ch < 255) And (Length(GDlgIn) < 120) Then GDlgIn := GDlgIn + Chr(Ch);
      GInvalAll;
    End;
    Exit;
  End;
  If GTxt Then
  Begin
    If GuiDone Then GLeaveTxt Else Os9Key(Ch, K);
    Exit;
  End;
  If GMenu >= 0 Then
  Begin
    Case K Of
      K_ESC : GMenu := -1;
      K_UP, K_DOWN :
        Begin
          N := GHover;
          If N < 1 Then
          Begin
            If K = K_UP Then N := GMenuN(GMenu) + 1 Else N := 0;
          End;
          Repeat
            If K = K_UP Then Dec(N) Else Inc(N);
            If N < 1 Then N := GMenuN(GMenu);
            If N > GMenuN(GMenu) Then N := 1;
          Until GItem(GMenu, N) <> '-';
          GHover := N;
        End;
      K_LEFT : Begin GMenu := (GMenu + 3) Mod 4; GHover := -1; End;
      K_RIGHT : Begin GMenu := (GMenu + 1) Mod 4; GHover := -1; End;
      K_ENTER : If GHover > 0 Then GAct(GMenu, GHover);
    End;
    GInvalAll;
    Exit;
  End;
  Case K Of
    K_ENTER : If GSel >= 0 Then GOpenItem(GSel)
              Else If (GDrvSel >= 0) And Drv[GDrvSel].Mounted Then GOpenDir(GDrvSel, Drv[GDrvSel].RootFD, '/D' + Chr(48 + GDrvSel), False);
    K_ESC : If GWinOn Then GWinBack;
    K_LEFT : Begin If GSel > 0 Then Dec(GSel) Else GSel := 0; End;
    K_RIGHT : Begin If GSel < GItN - 1 Then Inc(GSel); End;
    K_UP : Begin If GSel >= GCols Then GSel := GSel - GCols Else If GSel < 0 Then GSel := 0; End;
    K_DOWN : Begin If GSel + GCols < GItN Then GSel := GSel + GCols Else If GSel < 0 Then GSel := 0; End;
    K_PGUP : GScroll(-GVisRows);
    K_PGDN : GScroll(GVisRows);
    K_DEL : GAct(1, 8);
  Else
    If Ch = 6 Then Begin GMenu := 1; GHover := -1; End;     { Ctrl+F : Fichiers }
  End;
  If GItN = 0 Then GSel := -1;
  If GSel >= 0 Then
  Begin
    N := GSel Div GCols;
    If N < GTop Then GTop := N;
    If N >= GTop + GVisRows Then GTop := N - GVisRows + 1;
  End;
  GInvalAll;
End;

{ touche en Level II (fenetre ou plein ecran) }
Procedure L2Key(Ch, K : LongInt);
Begin
  If GuiOn Then GuiKey(Ch, K) Else Os9Key(Ch, K);
End;

{ ----------------------------------------------------------- tour }

{ appelee a chaque tour : entree dans Multi-Vue, fin d'une commande,
  horloge de la barre de menus }
Procedure GuiPoll;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  If GuiEnter Then GuiStart;
  If Not GuiOn Then Exit;
  If GTxt And GuiDone And Not GDoneShown Then
  Begin
    GDoneShown := True;
    If GQuiet And (TermOutN = GOut0) Then GLeaveTxt
    Else
    Begin
      GQuiet := False;
      GInvalAll;                          { barre d'etat : Termine }
    End;
  End;
  Os9Clock(Y, Mo, D, H, Mi, S);
  If H * 60 + Mi <> GClockMin Then GInval(0, GMenuH);
End;

{ met a jour l'image en Level II ; rend les rangees de points changees }
Function L2Render(Var Y1, Y2 : LongInt) : Boolean;
Var R, R1, R2 : LongInt; Was : Boolean;
Begin
  If Not GuiOn Then
  Begin
    If RenderRows(R1, R2) Then GDirty(R1 * 16, (R2 + 1) * 16 - 1);
  End
  Else
  Begin
    If GNeed Then GDrawAll;
    If GTxt And ScrDirty Then
    Begin
      Was := False;
      For R := 0 To TRows - 1 Do
        If RowDirty[R] Then
        Begin
          GTxtRow(R);
          RowDirty[R] := False;
          GDirty(GTxtY + R * 16, GTxtY + R * 16 + 15);
          Was := True;
        End;
      { le curseur a bouge : effacer l'ancien }
      If (DrawnCy >= 0) And (DrawnCy < GTxtRows) And ((DrawnCy <> CurY) Or (DrawnCx <> CurX)) Then
      Begin
        GTxtRow(DrawnCy);
        GDirty(GTxtY + DrawnCy * 16, GTxtY + DrawnCy * 16 + 15);
      End;
      DrawnCx := CurX; DrawnCy := CurY;
      ScrDirty := False;
    End;
  End;
  Y1 := GDY1; Y2 := GDY2;
  GDY1 := GH; GDY2 := -1;
  L2Render := Y2 >= Y1;
End;

{ fleche de la souris (plein ecran), dessinee dans l'image }
Function PtrRow(R : LongInt) : String;
Begin
  Case R Of
    0 : PtrRow := 'k...........';
    1 : PtrRow := 'kk..........';
    2 : PtrRow := 'kwk.........';
    3 : PtrRow := 'kwwk........';
    4 : PtrRow := 'kwwwk.......';
    5 : PtrRow := 'kwwwwk......';
    6 : PtrRow := 'kwwwwwk.....';
    7 : PtrRow := 'kwwwwwwk....';
    8 : PtrRow := 'kwwwwwwwk...';
    9 : PtrRow := 'kwwwwwkkkk..';
    10 : PtrRow := 'kwwkwwk.....';
    11 : PtrRow := 'kwk.kwwk....';
    12 : PtrRow := 'kk..kwwk....';
    13 : PtrRow := 'k....kwwk...';
    14 : PtrRow := '.....kwwk...';
    15 : PtrRow := '......kk....';
  Else
    PtrRow := '';
  End;
End;

Procedure GPtrHide;
Var R, C, X, Y : LongInt;
Begin
  If Not GPtrDrawn Then Exit;
  For R := 0 To 15 Do
    For C := 0 To 11 Do
    Begin
      X := GPtrSx + C; Y := GPtrSy + R;
      If (X >= 0) And (X < GW) And (Y >= 0) And (Y < GH) Then Fb[(GH - 1 - Y) * GW + X] := GPtrSave[R * 12 + C];
    End;
  GDirty(GPtrSy, GPtrSy + 15);
  GPtrDrawn := False;
End;

Procedure GPtrShow;
Var R, C, X, Y : LongInt; S : String;
Begin
  If GPtrDrawn Or Not GPtrOn Then Exit;
  GPtrSx := GPx; GPtrSy := GPy;
  For R := 0 To 15 Do
  Begin
    S := PtrRow(R);
    For C := 0 To 11 Do
    Begin
      X := GPtrSx + C; Y := GPtrSy + R;
      If (X >= 0) And (X < GW) And (Y >= 0) And (Y < GH) Then
      Begin
        GPtrSave[R * 12 + C] := Fb[(GH - 1 - Y) * GW + X];
        If S[C + 1] = 'k' Then Fb[(GH - 1 - Y) * GW + X] := GC_BLACK
        Else If S[C + 1] = 'w' Then Fb[(GH - 1 - Y) * GW + X] := GC_WHITE;
      End;
    End;
  End;
  GDirty(GPtrSy, GPtrSy + 15);
  GPtrDrawn := True;
End;

{ couleurs de Level II (index 0 a 15 de l'image) ; 1 = texte de l'invite }
Var
  L2PalReq : Boolean;

Function L2Rgb(I : LongInt) : LongInt;
Begin
  Case I Of
    0 : L2Rgb := $000000;
    1 : If TxtWhite Then L2Rgb := $E8E8E8 Else L2Rgb := $40FF40;
    2 : L2Rgb := $FFFFFF;
    3 : If GScheme = 2 Then L2Rgb := $006000 Else If GScheme = 1 Then L2Rgb := $303060 Else L2Rgb := $0000AA;
    4 : L2Rgb := $5555FF;
    5 : If GScheme = 2 Then L2Rgb := $208040 Else If GScheme = 1 Then L2Rgb := $808080 Else L2Rgb := $2850B0;
    6 : L2Rgb := $C0C0C0;
    7 : L2Rgb := $808080;
    8 : L2Rgb := $404040;
    9 : L2Rgb := $E00000;
    10 : L2Rgb := $FFE040;
    11 : L2Rgb := $00C000;
    12 : L2Rgb := $00C0C0;
    13 : L2Rgb := $C08000;
    14 : L2Rgb := $FFF4B0;
    15 : L2Rgb := $C000C0;
  Else
    L2Rgb := 0;
  End;
End;

Procedure GSetScheme(N : LongInt);
Begin
  GScheme := N;
  L2PalReq := True;
  GInvalAll;
End;

{ rangees de points Y1 a Y2 (de haut en bas) vers la fenetre }
Procedure BlitPix(Hps, Y1, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := FbH - 1 - Y2; P[2] := FbW; P[3] := FbH - Y1;
  P[4] := 0; P[5] := FbH - 1 - Y2; P[6] := FbW; P[7] := FbH - Y1;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ la rangee qui commence en A differe-t-elle de l'image deja montree ? }
Function CompareRow(A : LongInt) : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := False;
  K := 0;
  While (K < FbW) And Not R Do
  Begin
    If PeekL(LongInt(@Fb) + A + K) <> PeekL(LongInt(@GShad) + A + K) Then R := True;
    K := K + 4;
  End;
  CompareRow := R;
End;

Procedure ShowL2;
Var Y1, Y2, Hps : LongInt;
Begin
  GuiPoll;
  If L2PalReq Then
  Begin
    L2PalReq := False;
    SetPal;
    GShadOk := False;
    If GuiOn Then GInvalAll Else TermDirtyAll;
  End;
  If Not L2Render(Y1, Y2) Then Exit;
  { seules les rangees vraiment changees vont a l'ecran }
  If GShadOk Then
  Begin
    While (Y1 <= Y2) And Not CompareRow((FbH - 1 - Y1) * FbW) Do Inc(Y1);
    While (Y2 >= Y1) And Not CompareRow((FbH - 1 - Y2) * FbW) Do Dec(Y2);
    If Y1 > Y2 Then Exit;
  End;
  Move(Fb[(FbH - 1 - Y2) * FbW], GShad[(FbH - 1 - Y2) * FbW], (Y2 - Y1 + 1) * FbW);
  If (Y1 = 0) And (Y2 = FbH - 1) Then GShadOk := True;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitPix(Hps, Y1, Y2);
  Dummy := WinReleasePS(Hps);
End;

Procedure ShowChanges;
Var R1, R2, Hps : LongInt;
Begin
  If Client = 0 Then Exit;
  If Level2 Then
  Begin
    ShowL2;
    Exit;
  End;
  If Not RenderRows(R1, R2) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitRows(Hps, R1, R2);
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Hps, R1, R2 : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Level2 Then
  Begin
    If GuiOn Then GInvalAll Else TermDirtyAll;
    Dummy := Ord(L2Render(R1, R2));
    BlitPix(Hps, 0, FbH - 1);
    Move(Fb, GShad, FbW * FbH);
    GShadOk := True;
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  TermDirtyAll;
  Dummy := Ord(RenderRows(R1, R2));
  BlitRows(Hps, 0, TRows - 1);
  Dummy := WinEndPaint(Hps);
End;

Procedure MarkMenus;
Begin
  If HMenu = 0 Then Exit;
  If Level2 Then
  Begin
    Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_MV, 1), Mk2(MIA_CHECKED, Ord(GuiOn) * MIA_CHECKED));
    Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_PROMPT, 1), Mk2(MIA_CHECKED, Ord(Not GuiOn) * MIA_CHECKED));
  End;
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_COPY, 1), Mk2(MIA_DISABLED, Ord(Level2 And GuiOn) * MIA_DISABLED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_SELALL, 1), Mk2(MIA_DISABLED, Ord(Level2 And GuiOn) * MIA_DISABLED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_COL32, 1), Mk2(MIA_CHECKED, Ord(Not Cols80) * MIA_CHECKED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_COL80, 1), Mk2(MIA_CHECKED, Ord(Cols80) * MIA_CHECKED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_GREEN, 1), Mk2(MIA_CHECKED, Ord(Not TxtWhite) * MIA_CHECKED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_WHITE, 1), Mk2(MIA_CHECKED, Ord(TxtWhite) * MIA_CHECKED));
End;

{ taille du terminal et de la fenetre }
Procedure SetGeometry(Resize : Boolean);
Var Rc : Array[0..3] Of LongInt; Fw, Fh, Sw, Sh : LongInt;
Begin
  If Level2 Then
  Begin
    { CoCo 3 : 80 colonnes sur 25 lignes, image de 640 x 400 }
    CellW := 8; CellH := 16;
    TermSetSize(80, 25);
  End
  Else If Cols80 Then
  Begin
    CellW := 8; CellH := 16;
    TermSetSize(80, 24);
  End
  Else
  Begin
    CellW := 16; CellH := 24;
    TermSetSize(32, 16);
  End;
  FbW := TCols * CellW; FbH := TRows * CellH;
  DefOpt[8] := TRows;
  If ShTerm >= 0 Then If SP[ShTerm].Used Then SP[ShTerm].Opt[8] := TRows;
  InitBmi;
  DrawnCx := -1; DrawnCy := -1;
  If Not Resize Or (Frame = 0) Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxL(0, (Sw - Fw) Div 2), MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW);
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure ChangeCols(Want80 : Boolean);
Begin
  If Want80 = Cols80 Then Exit;
  Cols80 := Want80;
  SetGeometry(True);
  If (ShState = SH_READ) And (LeOwner = PID_SHELL) Then TermStr('OS9: ' + LeBuf);
  MarkMenus;
  SaveCfg;
End;

{ --- choix d'un fichier (boite de GEIGER.PAS : WinFileDlg ne rend que
  DID_CANCEL dans OS2-Zero) --- }

Const
  FbBoxW = 460; FbBoxH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH, FbDirL : LongInt;
  FbDone, FbOk, FbFilt : Boolean;
  FbDir, FbMask, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  FillChar(B, SizeOf(B), 0);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.OS9') Or FbMatch(N, '*.DSK') Or FbMatch(N, '*.VDK')
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbDirL <> 0 Then Dummy := WinSetWindowText(FbDirL, Z('Dossier : ' + Copy(FbDir, 1, 44)));
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := TrimS(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If Sz < 0 Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2('OS-9'), 0,
                               MB_OK Or MB_ICONWARNING Or MB_MOVEABLE)
      Else
      Begin
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := FbBoxW; Rc[3] := FbBoxH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(P, LongInt(@Rc), CLR_PALEGRAY);
          Dummy := WinEndPaint(P);
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then Dummy := WinSetWindowText(FbName, Z(FbItem[I]));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If TrimS(CtlText(FbName)) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; FbDone := True;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
          End;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then FbDone := True
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function FileBox(Title : String; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  Path := TrimS(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If PathSize(Copy(FbDir, 1, MaxL(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  FbMask := '*.*';
  FbFilt := True;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('Os9FDlg'), Z2(Title), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  Gray(WinCreateWindow(FbClient, WC_STATIC, Z('Nom du fichier :'), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                       10, FbBoxH - 26, FbBoxW - 20, 20, FbClient, HWND_TOP, 0, 0, 0));
  FbDirL := WinCreateWindow(FbClient, WC_STATIC, Z(''), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                            10, FbBoxH - 80, FbBoxW - 20, 20, FbClient, HWND_TOP, 0, 0, 0);
  Gray(FbDirL);
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbBoxH - 52, FbBoxW - 20, 22, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 76, FbBoxW - 20, FbBoxH - 162,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les images *.OS9, *.DSK, *.VDK'),
                            WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 46, FbBoxW - 20, 20, FbClient, HWND_TOP,
                            103, 0, 0);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Monter'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           10, 10, 110, 28, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           128, 10, 90, 28, FbClient, HWND_TOP, 2, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbBoxW; Rc[3] := FbBoxH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxL(0, (Sw - Fw) Div 2), MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  Dummy := WinEnableWindow(Frame, 0);
  Inc(InDlg);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(InDlg);
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0; FbDirL := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ------------------------------------------------- commandes des menus }

Procedure DoMount;
Var P : String; D, E : LongInt;
Begin
  P := '';
  If Not FileBox('Monter une image disque OS-9', P) Then Exit;
  D := 1;
  While (D < NDrv - 1) And Drv[D].Mounted Do Inc(D);
  E := DrvMount(D, P);
  If Level2 And GuiOn Then
  Begin
    { Multi-Vue : la fenetre montre la disquette montee }
    If E = 0 Then
    Begin
      If Not GTxt Then GOpenDir(D, Drv[D].RootFD, '/D' + Chr(48 + D), False);
    End
    Else
    Begin
      GMsg('Monter une image');
      GLine('ERROR #' + IStr(E) + ' - ' + ErrText(E));
    End;
    GInvalAll;
    Exit;
  End;
  If E = 0 Then TermNote('/D' + Chr(48 + D) + ' = ' + P)
  Else TermNote('ERROR #' + IStr(E) + ' - ' + ErrText(E));
End;

Procedure DoHelp;
Var N : LongInt;
  Procedure Add(S : String);
  Var K : LongInt;
  Begin
    For K := 1 To Length(S) Do
      If N < 1020 Then
      Begin
        TxtBuf[N] := Ord(S[K]);
        Inc(N);
      End;
    TxtBuf[N] := 0;
  End;
Begin
  N := 0;
  Add('Commandes du shell : chd chx ex kill setpr w p -p t -t x -x' + Chr(10));
  Add('Utilitaires : attr build cmp copy date del deldir dir display dump echo free ident link list load ');
  Add('makdir mdir merge printerr procs pwd pxd rename setime sleep tmode unlink' + Chr(10));
  Add('OS2-Zero : mount, help, cls, bye (quitter)' + Chr(10));
  If Level2 Then Add('Level II : gshell (Multi-Vue), control -e ; dans Multi-Vue, la case x revient ' + #133 + ' l''invite OS9:' + Chr(10));
  Add('Exemples 6809 dans /D0/CMDS : bonjour, compte, table, heure, devine, majus, lanceur' + Chr(10));
  Add('Ctrl+C interrompt, Ctrl+E arr' + #136 + 'te le programme.');
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@TxtBuf), Z2('Commandes d''OS-9'), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ ------------------------------------------------- presse-papiers }

{ redessiner les rangees des cellules I1 a I2 }
Procedure DirtyCells(I1, I2 : LongInt);
Var Y, T : LongInt;
Begin
  If I1 > I2 Then Begin T := I1; I1 := I2; I2 := T; End;
  If I1 < 0 Then I1 := 0;
  For Y := I1 Div TCols To I2 Div TCols Do
    If (Y >= 0) And (Y < TRows) Then RowDirty[Y] := True;
  ScrDirty := True;
End;

Procedure ClearSel;
Begin
  SelDrag := False;
  If Not SelOn Then Exit;
  SelOn := False;
  DirtyCells(SelA, SelB);
End;

{ cellule sous la souris (coordonnees de PM, origine en bas a gauche) }
Function MouseCell(Mp1 : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  X := Lo16(Mp1); Y := Hi16(Mp1);
  If X >= $8000 Then X := X - $10000;
  If Y >= $8000 Then Y := Y - $10000;
  Y := FbH - 1 - Y;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  X := X Div CellW; Y := Y Div CellH;
  If X >= TCols Then X := TCols - 1;
  If Y >= TRows Then Y := TRows - 1;
  MouseCell := Y * TCols + X;
End;

{ double clic : le mot sous la souris }
Procedure SelWord(I : LongInt);
Var A, B, Y0 : LongInt;
Begin
  ClearSel;
  If Scr[I] = 32 Then Exit;
  Y0 := I Div TCols;
  A := I; B := I;
  While ((A - 1) Div TCols = Y0) And (A > 0) And (Scr[A - 1] <> 32) Do Dec(A);
  While ((B + 1) Div TCols = Y0) And (B + 1 < TCols * TRows) And (Scr[B + 1] <> 32) Do Inc(B);
  SelA := A; SelB := B; SelOn := True;
  DirtyCells(A, B);
End;

Procedure SelectAll;
Begin
  If Level2 And GuiOn Then Exit;
  SelA := 0; SelB := TCols * TRows - 1; SelOn := True;
  TermDirtyAll;
  ShowChanges;
End;

{ Copier : la selection, sinon tout l'ecran ; lignes sans leurs blancs de
  fin, separees par CR LF (texte CF_TEXT de PM, partage avec le reste du
  systeme et, sous VirtualBox, avec l'hote) }
Procedure CopyScreen;
Var A, B, Y, X, X1, X2, Last, N, K : LongInt;
Begin
  If Level2 And GuiOn Then Exit;
  If SelOn Then
  Begin
    If SelA <= SelB Then Begin A := SelA; B := SelB; End Else Begin A := SelB; B := SelA; End;
  End
  Else
  Begin
    A := 0; B := TCols * TRows - 1;
  End;
  N := 0;
  For Y := A Div TCols To B Div TCols Do
  Begin
    If Y = A Div TCols Then X1 := A Mod TCols Else X1 := 0;
    If Y = B Div TCols Then X2 := B Mod TCols Else X2 := TCols - 1;
    Last := X1 - 1;
    For X := X1 To X2 Do
      If Scr[Y * TCols + X] <> 32 Then Last := X;
    For X := X1 To Last Do
    Begin
      K := Scr[Y * TCols + X];
      If (K < 32) Or (K = 127) Then K := 32;
      ClipBuf[N] := K;
      Inc(N);
    End;
    If Y < B Div TCols Then
    Begin
      ClipBuf[N] := 13; ClipBuf[N + 1] := 10;
      Inc(N, 2);
    End;
  End;
  While (N >= 2) And (ClipBuf[N - 2] = 13) And (ClipBuf[N - 1] = 10) Do Dec(N, 2);
  ClipBuf[N] := 0;
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  Dummy := WinEmptyClipbrd(Hab);
  { CF_TEXT, CFI_POINTER : PM garde sa propre copie du texte }
  Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
  Dummy := WinCloseClipbrd(Hab);
End;

{ tape la suite du texte colle : une ligne a la fois, seulement quand la
  file du clavier est vide et qu'aucun processus du 6809 ne calcule ; une
  commande collee ne commence donc qu'a la fin de la precedente (comme si
  on les tapait) et un programme qui lit le clavier recoit ses lignes }
Procedure PasteStep;
Var C, N : LongInt;
Begin
  If PasteP >= PasteN Then Exit;
  If (KeyCount > 0) Or Os9Busy Then Exit;
  N := 0;
  While (PasteP < PasteN) And (N < 250) Do
  Begin
    C := PasteBuf[PasteP];
    Inc(PasteP); Inc(N);
    If Level2 Then
    Begin
      If C = 13 Then L2Key(13, K_ENTER) Else L2Key(C, 0);
    End
    Else KeyPut(C);
    If C = 13 Then Break;
  End;
  If PasteP >= PasteN Then
  Begin
    PasteN := 0; PasteP := 0;
  End;
End;

{ Coller : le texte du presse-papiers est tape au clavier d'OS-9 ; fins de
  ligne CR LF, LF ou CR -> retour (0Dh), tabulation -> espace, autres
  caracteres de controle ignores }
Procedure PasteClip;
Var A, C, Prev, K : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    If PasteP >= PasteN Then
    Begin
      PasteN := 0; PasteP := 0;
    End;
    Prev := 0; K := 0;
    While PasteN < 32767 Do
    Begin
      C := PeekB(A + K);
      Inc(K);
      If C = 0 Then Break;
      If C = 10 Then
      Begin
        If Prev <> 13 Then
        Begin
          PasteBuf[PasteN] := 13; Inc(PasteN);
        End;
      End
      Else If C = 13 Then
      Begin
        PasteBuf[PasteN] := 13; Inc(PasteN);
      End
      Else If C = 9 Then
      Begin
        PasteBuf[PasteN] := 32; Inc(PasteN);
      End
      Else If (C >= 32) And (C <> 127) Then
      Begin
        PasteBuf[PasteN] := C; Inc(PasteN);
      End;
      Prev := C;
    End;
  End;
  Dummy := WinCloseClipbrd(Hab);
  ClearSel;
  PasteStep;
  ShowChanges;
End;

Procedure Command(C : LongInt);
Var D : LongInt;
Begin
  Case C Of
    CM_MOUNT : DoMount;
    CM_UNMOUNT :
      Begin
        For D := 1 To NDrv - 1 Do DrvUnmount(D);
        If Pr[PID_SHELL].DDrv <> 0 Then
        Begin
          Pr[PID_SHELL].DDrv := 0; Pr[PID_SHELL].DFd := Drv[0].RootFD; Pr[PID_SHELL].DName := '/D0';
        End;
        If Pr[PID_SHELL].XDrv <> 0 Then
        Begin
          Pr[PID_SHELL].XDrv := 0; Pr[PID_SHELL].XFd := Drv[0].RootFD; Pr[PID_SHELL].XName := '/D0';
        End;
        If Level2 And GuiOn Then
        Begin
          If GWinOn And (GWinD <> 0) Then
          Begin
            GWinOn := False;
            GStN := 0;
          End;
          GDrvSel := -1;
          GInvalAll;
        End
        Else TermNote('/D1 a /D3 d'#130'mont'#130's');
      End;
    CM_RESET :
      Begin
        Os9Halt;
        SetGeometry(False);
        Os9Boot('');
        Dummy := WinInvalidateRect(Client, 0, 0);
      End;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_COL32 : ChangeCols(False);
    CM_COL80 : ChangeCols(True);
    CM_GREEN, CM_WHITE :
      Begin
        TxtWhite := C = CM_WHITE;
        SetPal;
        MarkMenus;
        SaveCfg;
        Dummy := WinInvalidateRect(Client, 0, 0);
      End;
    CM_MV :
      If Not GuiOn Then
      Begin
        { comme si l'on tapait gshell a l'invite }
        If (ShState = SH_READ) And (LeOwner = PID_SHELL) And (LeBuf = '') Then
        Begin
          HostKey(Ord('g')); HostKey(Ord('s')); HostKey(Ord('h')); HostKey(Ord('e')); HostKey(Ord('l'));
          HostKey(Ord('l')); HostKey(13);
        End
        Else Dummy := Ask('Le shell est occup'#130' : attendez l''invite OS9: (vide), puis tapez gshell.',
                          'OS-9 Level II', MB_OK Or MB_INFORMATION);
      End;
    CM_PROMPT :
      If GuiOn Then
      Begin
        If GTxt And Not GuiDone Then
          Dummy := Ask('Un programme tourne dans Multi-Vue : attendez qu''il finisse (Ctrl+E l''arr'#136'te).',
                       'OS-9 Level II', MB_OK Or MB_INFORMATION)
        Else GuiLeave;
      End;
    CM_COPY : CopyScreen;
    CM_PASTE : PasteClip;
    CM_SELALL : SelectAll;
    CM_HELP : DoHelp;
    CM_ABOUT :
      If Level2 Then
        Dummy := Ask('OS-9 Level II pour OS2-Zero' + Chr(10) +
                     'Ecran 80 colonnes du CoCo 3 et Multi-Vue (gshell) r'#130#130'crits en Pascal, sur l'''#130'mulateur ' +
                     'du 68B09E et le noyau OS-9 d''OS-9 Level I.' + Chr(10) +
                     'Au d'#130'marrage : control -e puis gshell.' + Chr(10) +
                     'Programme '#130'crit en Pascal et compil'#130' par OS2PC.', 'A propos d''OS-9 Level II',
                     MB_OK Or MB_INFORMATION)
      Else
      Dummy := Ask('OS-9 Level I pour OS2-Zero' + Chr(10) +
                   'Terminal OS-9, '#130'mulateur du 68B09E, noyau OS-9 Level I et syst'#138'me de fichiers RBF.' +
                   Chr(10) + 'D''apr'#138's le terminal OS-9 de DEVENV.PAS (DEV-COOLS).' + Chr(10) +
                   'Programme '#130'crit en Pascal et compil'#130' par OS2PC.', 'A propos d''OS-9 Level I',
                   MB_OK Or MB_INFORMATION);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F4) Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0)
    Else KeyChar := False;
    Exit;
  End;
  { Ctrl+Inser : Copier ; Maj+Inser : Coller (comme dans les fenetres
    OS/2 ; Ctrl+C reste l'interruption d'OS-9) }
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_INSERT) And ((Fl And (KC_CTRL Or KC_SHIFT)) <> 0) Then
  Begin
    If (Fl And KC_CTRL) <> 0 Then CopyScreen Else PasteClip;
    Exit;
  End;
  { Echap arrete un collage en cours }
  If (PasteP < PasteN) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
  Begin
    PasteN := 0; PasteP := 0;
    Exit;
  End;
  If SelOn Then
  Begin
    ClearSel;
    ShowChanges;
  End;
  If Level2 And GuiOn Then
  Begin
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_BREAK : Begin TermSignal(2); Exit; End;
        VK_BACKSPACE : Begin L2Key(0, K_BS); Exit; End;
        VK_ENTER, VK_NEWLINE : Begin L2Key(13, K_ENTER); Exit; End;
        VK_ESC : Begin L2Key(27, K_ESC); Exit; End;
        VK_UP : Begin L2Key(0, K_UP); Exit; End;
        VK_DOWN : Begin L2Key(0, K_DOWN); Exit; End;
        VK_LEFT : Begin L2Key(0, K_LEFT); Exit; End;
        VK_RIGHT : Begin L2Key(0, K_RIGHT); Exit; End;
        VK_DELETE : Begin L2Key(0, K_DEL); Exit; End;
        VK_PAGEUP : Begin L2Key(0, K_PGUP); Exit; End;
        VK_PAGEDOWN : Begin L2Key(0, K_PGDN); Exit; End;
        VK_TAB : Begin L2Key(9, 0); Exit; End;
      End;
    If (Fl And KC_CTRL) <> 0 Then
    Begin
      If (Ch >= $40) And (Ch < $80) Then L2Key(Ch And $1F, 0)
      Else If (Ch > 0) And (Ch < 32) Then L2Key(Ch, 0)
      Else KeyChar := False;
      Exit;
    End;
    If ((Fl And KC_CHAR) <> 0) And (Ch > 0) Then
    Begin
      L2Key(Ch, 0);
      Exit;
    End;
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_BREAK : Begin TermSignal(2); Exit; End;
      VK_BACKSPACE : Begin KeyPut(8); Exit; End;
      VK_TAB : Begin KeyPut(9); Exit; End;
      VK_ENTER, VK_NEWLINE : Begin KeyPut(13); Exit; End;
      VK_ESC : Begin KeyPut($1B); Exit; End;
      VK_UP : Begin HostUp; Exit; End;
      VK_DOWN : Begin HostDown; Exit; End;
      VK_LEFT : Begin KeyPut(8); Exit; End;
      VK_RIGHT : Begin KeyPut(9); Exit; End;
      VK_DELETE : Begin KeyPut($18); Exit; End;
    End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch >= $40) And (Ch < $80) Then HostKey(Ch And $1F)
    Else If (Ch > 0) And (Ch < 32) Then HostKey(Ch)
    Else KeyChar := False;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And (Ch > 0) Then
  Begin
    HostKey(Ch);
    Exit;
  End;
  KeyChar := False;
End;

Var
  MenuGui : Boolean;

Procedure TimerTick;
Begin
  If InDlg > 0 Then Exit;
  Os9Tick(15);
  PasteStep;
  If VdgCursor Then
  Begin
    { 32 colonnes : le pave du curseur change de couleur chaque seconde }
    If NowMs - CurColT >= 1000 Then
    Begin
      CurColT := NowMs;
      CurCol := (CurCol + 1) Mod VDGCURN;
      SetPal;
      RowDirty[CurY] := True;
      ScrDirty := True;
    End;
  End
  Else If NowMs - BlinkT >= 400 Then
  Begin
    BlinkT := NowMs;
    BlinkOn := Not BlinkOn;
    RowDirty[CurY] := True;
    ScrDirty := True;
  End;
  If BellReq Then
  Begin
    BellReq := False;
    Dummy := DosBeep(880, 40);
  End;
  If ScrDirty Or Level2 Then ShowChanges;
  If Level2 And (GuiOn <> MenuGui) Then
  Begin
    MenuGui := GuiOn;
    SelOn := False; SelDrag := False;
    MarkMenus;
  End;
  If QuitReq Then
  Begin
    QuitReq := False;
    Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 1;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If Level2 And GuiOn And (InDlg = 0) Then
        Begin
          GDblMsg := Msg0 = WM_BUTTON1DBLCLK;
          GuiClick(Lo16(Mp1), FbH - 1 - Hi16(Mp1));
          GDblMsg := False;
          ShowChanges;
        End
        Else If Not (Level2 And GuiOn) And (InDlg = 0) Then
        Begin
          { ecran texte : selection a la souris (glisser ; double clic : mot) }
          If Msg0 = WM_BUTTON1DBLCLK Then SelWord(MouseCell(Mp1))
          Else
          Begin
            ClearSel;
            SelA := MouseCell(Mp1); SelB := SelA;
            SelDrag := True;
            Dummy := WinSetCapture(HWND_DESKTOP, H);
          End;
          ShowChanges;
        End;
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If SelDrag Then
        Begin
          SelDrag := False;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
        End;
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If Level2 And GuiOn And (InDlg = 0) Then
        Begin
          GuiMove(Lo16(Mp1), FbH - 1 - Hi16(Mp1));
          If GNeed Then ShowChanges;
        End
        Else If SelDrag Then
        Begin
          If MouseCell(Mp1) <> SelB Then
          Begin
            If Not SelOn Then DirtyCells(SelA, SelA);
            DirtyCells(SelB, MouseCell(Mp1));
            SelB := MouseCell(Mp1);
            SelOn := True;
            ShowChanges;
          End;
        End;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  PokeW(LongInt(@MenuT) + H, MenuLen - H);
  PokeW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure PmMain(Arg : String);
Var Flg, H0, H1, H2, H3, H4 : LongInt; S : String;
Begin
  InDlg := 0; Client := 0; Frame := 0; HMenu := 0; BlinkOn := True; BlinkT := 0; CurCol := 0; CurColT := 0; LastDir := ''; MenuGui := False;
  GDY1 := 0; GDY2 := -1; GScheme := 0; GListView := False; GSortName := True; L2PalReq := False; GPtrOn := False;
  GShadOk := False; GDblMsg := False;
  SelOn := False; SelDrag := False; PasteN := 0; PasteP := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  ShTerm := -1;
  Dummy := WinRegisterClass(Hab, Z('OS9TERM'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('Os9FDlg'), LongInt(@FbProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  If Level2 Then S := 'OS-9 Level II' Else S := 'OS-9 Level I';
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('OS9TERM'), Z2(S), 0, 0, 0,
                              LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_MOUNT, '~Monter une image disque...');
  MItem(MIS_TEXT, 0, CM_UNMOUNT, '~D'#130'monter /D1 '#133' /D3');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_RESET, '~R'#130'initialiser OS-9');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter' + Chr(9) + 'Alt+F4');
  MenuClose(H1, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 150, #144'~dition');
  H4 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COPY, '~Copier' + Chr(9) + 'Ctrl+Inser');
  MItem(MIS_TEXT, 0, CM_PASTE, 'C~oller' + Chr(9) + 'Maj+Inser');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SELALL, '~Tout s'#130'lectionner');
  MenuClose(H4, 4);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Affichage');
  H2 := MenuOpen;
  If Level2 Then
  Begin
    MItem(MIS_TEXT, 0, CM_MV, '~Multi-Vue (gshell)');
    MItem(MIS_TEXT, 0, CM_PROMPT, '~Invite OS9: (80 colonnes)');
  End
  Else
  Begin
    MItem(MIS_TEXT, 0, CM_COL32, '~32 colonnes (CoCo)');
    MItem(MIS_TEXT, 0, CM_COL80, '~80 colonnes');
  End;
  MItem(MIS_SEPARATOR, 0, 0, '');
  If Level2 Then
  Begin
    MItem(MIS_TEXT, 0, CM_GREEN, 'Texte ~vert');
    MItem(MIS_TEXT, 0, CM_WHITE, 'Texte ~blanc');
  End
  Else
  Begin
    MItem(MIS_TEXT, 0, CM_GREEN, #144'cran ~vert du VDG (texte noir)');
    MItem(MIS_TEXT, 0, CM_WHITE, 'Texte ~blanc sur noir');
  End;
  MenuClose(H2, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, '~Commandes d''OS-9');
  If Level2 Then MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''OS-9 Level II')
  Else MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''OS-9 Level I');
  MenuClose(H3, 2);
  MenuClose(H0, 4);
  HMenu := WinCreateMenu(Frame, LongInt(@MenuT));
  MarkMenus;
  SetGeometry(True);
  Os9Boot(Arg);
  Dummy := WinStartTimer(Hab, Client, 1, 20);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Os9Halt;
  Dummy := WinDestroyWindow(Frame);
End;

{ ==================================================================== }
{ Plein ecran : session texte de 80 x 25 (VIOCALLS et KBDCALLS)         }
{ ==================================================================== }

Procedure FsMain(Arg : String);
Var Ki : Array[0..15] Of Byte; Cells : Array[0..159] Of Byte; Y, X, Attr, Ch, Sc, OldX, OldY : LongInt; Got : Boolean;
    VSt : Array[0..3] Of Word;
Begin
  TermSetSize(80, 25);
  Os9Boot(Arg);
  { ecran du VDG : caracteres noirs sur fond vert clair (fond intense au
    lieu du clignotement : VioSetState, VIOINTENSITY) ; curseur plein }
  If TxtWhite Then Attr := $0F
  Else
  Begin
    VSt[0] := 6; VSt[1] := 2; VSt[2] := 1;
    Dummy := VioSetState(LongInt(@VSt), 0);
    Attr := $A0;
  End;
  VSt[0] := 0; VSt[1] := $FF9C; VSt[2] := 1; VSt[3] := 0;
  Dummy := VioSetCurType(LongInt(@VSt), 0);
  OldX := -1; OldY := -1;
  TermDirtyAll;
  While Not QuitReq Do
  Begin
    Got := False;
    Repeat
      FillChar(Ki, SizeOf(Ki), 0);
      Dummy := KbdCharIn(LongInt(@Ki), 1, 0);
      If (Ki[2] And $40) <> 0 Then
      Begin
        Got := True;
        Ch := Ki[0]; Sc := Ki[1];
        If (Ch = 0) Or (Ch = $E0) Then
        Begin
          Case Sc Of
            $6B : QuitReq := True;            { Alt+F4 }
            $48 : HostUp;
            $50 : HostDown;
            $4B : KeyPut(8);
            $4D : KeyPut(9);
            $53 : KeyPut($18);
          End;
        End
        Else If Ch = $7F Then KeyPut(8)
        Else HostKey(Ch);
      End;
    Until (Ki[2] And $40) = 0;
    Os9Tick(20);
    If BellReq Then
    Begin
      BellReq := False;
      Dummy := DosBeep(880, 40);
    End;
    If ScrDirty Then
    Begin
      For Y := 0 To TRows - 1 Do
        If RowDirty[Y] Then
        Begin
          For X := 0 To TCols - 1 Do
          Begin
            Cells[X * 2] := Scr[Y * TCols + X];
            Cells[X * 2 + 1] := Attr;
          End;
          Dummy := VioWrtCellStr(LongInt(@Cells), TCols * 2, Y, 0, 0);
          RowDirty[Y] := False;
        End;
      ScrDirty := False;
    End;
    If (CurX <> OldX) Or (CurY <> OldY) Then
    Begin
      Dummy := VioSetCurPos(CurY, CurX, 0);
      OldX := CurX; OldY := CurY;
    End;
    If Not Got And Not Os9Busy Then Dummy := DosSleep(15);
  End;
  Os9Halt;
End;

{ ==================================================================== }
{ Plein ecran de Level II : session graphique (d'apres ATARIST.PAS)     }
{ ==================================================================== }
{ VESA 640 x 480 en 256 couleurs a memoire lineaire (KrnVideo 2 et 3),
  sinon VGA 12h (16 couleurs en quatre plans, ecrits par mots de 32 bits
  compares a une copie). L'image de 640 x 400 est centree (40 lignes
  noires en haut et en bas). Clavier par KrnKbdRead, souris par
  KrnMouRead ; la fleche est dessinee dans l'image. Alt+F4, bye ou
  Fichiers - Quitter OS-9 Level II ferment la session. }

Type
  TFsShad = Array[0..3, 0..9599] Of LongInt;

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsMask : LongInt;
  FsShadOk : Boolean;
  FsTab : Array[0..255] Of LongInt;
  FsShad : TFsShad;
  FsPl : Array[0..3, 0..19] Of LongInt;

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

Procedure FsPalette;
Const AttrMap : Array[0..15] Of Byte = (0, 1, 2, 3, 4, 5, $14, 7, $38, $39, $3A, $3B, $3C, $3D, $3E, $3F);
Var I, C : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    C := L2Rgb(I);
    If FsLfb <> 0 Then OutB($3C8, I) Else OutB($3C8, AttrMap[I]);
    OutB($3C9, ((C Shr 16) And $FF) Shr 2);
    OutB($3C9, ((C Shr 8) And $FF) Shr 2);
    OutB($3C9, (C And $FF) Shr 2);
  End;
End;

Procedure FsSetMode;
Var I : LongInt;
Begin
  FsShadOk := False; FsMask := -1;
  If (FsVbe <> 0) And (KVideo(3, FsVbe, 0) = 0) Then
  Begin
    FsLfb := FsVbeLfb;
    For I := 0 To 479 Do FillChar(Pointer(FsLfb + I * FsPitch)^, 640, 0);
  End
  Else
  Begin
    FsLfb := 0;
    Dummy := KVideo(4, $12, 0);
  End;
  FsPalette;
End;

{ rangees R1 a R2 de l'image (de haut en bas) vers l'ecran, ligne 40 + R }
Procedure FsFlush(R1, R2 : LongInt);
Var R, Y, A, S, X, D, G, K, P, Acc, W : LongInt; Dif : Boolean;
Begin
  If R1 < 0 Then R1 := 0;
  If R2 > FbH - 1 Then R2 := FbH - 1;
  If FsLfb <> 0 Then
  Begin
    For R := R1 To R2 Do
    Begin
      A := FsLfb + (40 + R) * FsPitch;
      S := LongInt(@Fb) + (FbH - 1 - R) * FbW;
      Move(Pointer(S)^, Pointer(A)^, FbW);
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
    S := (FbH - 1 - R) * FbW;
    For D := 0 To 19 Do
    Begin
      For P := 0 To 3 Do FsPl[P, D] := 0;
      For G := 0 To 3 Do
      Begin
        Acc := 0;
        X := S + D * 32 + G * 8;
        For K := 0 To 7 Do Acc := (Acc Shl 1) Or FsTab[Fb[X + K]];
        For P := 0 To 3 Do
          FsPl[P, D] := FsPl[P, D] Or (((Acc Shr (P * 8)) And $FF) Shl (G * 8));
      End;
    End;
    A := $A0000 + Y * 80;
    W := Y * 20;
    For P := 0 To 3 Do
      For D := 0 To 19 Do
      Begin
        If Not FsShadOk Then Dif := True Else Dif := FsShad[P, W + D] <> FsPl[P, D];
        If Dif Then
        Begin
          If FsMask <> P Then
          Begin
            OutB($3C4, 2); OutB($3C5, 1 Shl P);
            FsMask := P;
          End;
          PokeL(A + D * 4, FsPl[P, D]);
          FsShad[P, W + D] := FsPl[P, D];
        End;
      End;
  End;
  If (R1 = 0) And (R2 = FbH - 1) Then FsShadOk := True;
End;

{ touche lue par KrnKbdRead : V = (balayage shl 8) or caractere }
Procedure FsKey(V, Xt : LongInt);
Var Asc, Sc : LongInt;
Begin
  If (Xt And $60000) <> 0 Then Exit;
  Asc := V And 255; Sc := (V Shr 8) And 255;
  If ((Xt And 8) <> 0) And ((Sc = $3E) Or (Sc = $6B)) Then
  Begin
    QuitReq := True;
    Exit;
  End;
  If (Xt And 8) <> 0 Then Exit;
  If (Asc = 0) Or (Asc = $E0) Then
  Begin
    Case Sc Of
      $48 : L2Key(0, K_UP);
      $50 : L2Key(0, K_DOWN);
      $4B : L2Key(0, K_LEFT);
      $4D : L2Key(0, K_RIGHT);
      $53 : L2Key(0, K_DEL);
      $49 : L2Key(0, K_PGUP);
      $51 : L2Key(0, K_PGDN);
      $6B : QuitReq := True;
    End;
    Exit;
  End;
  Case Asc Of
    13 : L2Key(13, K_ENTER);
    27 : L2Key(27, K_ESC);
    8, $7F : L2Key(0, K_BS);
  Else
    L2Key(Asc, 0);
  End;
End;

{ ---- souris integree de VirtualBox et de VMware (plein ecran) ----
  Sous VirtualBox avec l'integration de la souris (et sous VMware avec
  les VMware Tools), le pointeur de l'hote est cache par VBOXGST.DLL et
  les paquets PS/2 ne portent plus de deplacement : la position est
  absolue (0..65535) et se lit par la fonction 1 de VBOXGST.DLL (ou
  VMWTOOLS.DLL), commande 2, comme dans WINOS2.PAS et MOUCALLS.DLL.
  Sans cela, la fleche de Multi-Vue plein ecran restait immobile (ou
  semblait perdue) sous VirtualBox. }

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

{ position absolue (0..65535) -> point de l'image de 640 x 400, centree
  verticalement dans l'ecran de 640 x 480 }
Procedure FsAbsPos(Ax, Ay : LongInt);
Begin
  GPx := MaxL(0, MinL(FbW - 1, (Ax * 640) Div 65536));
  GPy := MaxL(0, MinL(FbH - 1, (Ay * 480) Div 65536 - 40));
End;

Procedure FsMain2(Arg : String);
Var Mine, Moved, Pend : Boolean; Ep, E, K, B, Btn, OldMode, Y1, Y2, Ax, Ay : LongInt;
    Kb : Array[0..3] Of LongInt; Mo : Array[0..3] Of LongInt;
Begin
  LoadFont;
  CellW := 8; CellH := 16;
  TermSetSize(80, 25);
  FbW := 640; FbH := 400;
  DefOpt[8] := 25;
  GDY1 := 0; GDY2 := -1; GScheme := 0; GListView := False; GSortName := True; L2PalReq := False;
  GPx := 320; GPy := 200; GPtrDrawn := False; GPtrOn := False; Btn := 0; FsAbFn := 0;
  BlinkOn := True; BlinkT := 0; DrawnCx := -1; DrawnCy := -1;
  Dummy := KSes(8, 1, 0);           { la session est graphique }
  FsInitTab;
  FsFindVbe;
  Mine := False; Ep := -1; OldMode := 0;
  Os9Boot(Arg);
  While Not QuitReq Do
  Begin
    If KSes(9, 0, 0) = 1 Then
    Begin
      E := KSes(2, 0, 0);
      If Not Mine Or (E <> Ep) Then
      Begin
        Mine := True; Ep := E;
        OldMode := KKbdCtl(2, 0);
        FsSetMode;
        GPtrDrawn := False;
        If GuiOn Then GInvalAll Else TermDirtyAll;
        GDY1 := 0; GDY2 := FbH - 1;
        While KMouRead(LongInt(@Mo)) = 1 Do ;
        If FsLfb <> 0 Then ComOut('OS9 /L2 /PLEIN : VESA 640 x 480 x 8 (mode ' + IStr(FsVbe) + ')')
        Else ComOut('OS9 /L2 /PLEIN : VGA 640 x 480 x 16 (plans)');
      End;
      While KKbdRead(LongInt(@Kb), 0) = 1 Do FsKey(Kb[0], Kb[1]);
      K := 0;
      While (K < 64) And (KMouRead(LongInt(@Mo)) = 1) Do
      Begin
        B := Mo[2];
        If (B And $10000) <> 0 Then FsAbsPos(Mo[0], Mo[1])     { Bureau a distance }
        Else If FsAbs(Ax, Ay, B) Then FsAbsPos(Ax, Ay)         { souris integree }
        Else
        Begin
          GPx := MaxL(0, MinL(FbW - 1, GPx + Mo[0]));
          GPy := MaxL(0, MinL(FbH - 1, GPy + Mo[1]));
        End;
        If GuiOn Then GuiMove(GPx, GPy);
        If ((B And 1) <> 0) And ((Btn And 1) = 0) And GuiOn Then GuiClick(GPx, GPy);
        Btn := B And 3;
        Inc(K);
      End;
      { souris integree : la position change sans paquet PS/2 }
      If K = 0 Then
      Begin
        B := Btn;
        If FsAbs(Ax, Ay, B) Then
        Begin
          FsAbsPos(Ax, Ay);
          If GuiOn Then GuiMove(GPx, GPy);
          If ((B And 1) <> 0) And ((Btn And 1) = 0) And GuiOn Then GuiClick(GPx, GPy);
          Btn := B And 3;
        End;
      End;
      Os9Tick(20);
      If NowMs - BlinkT >= 400 Then
      Begin
        BlinkT := NowMs;
        BlinkOn := Not BlinkOn;
        RowDirty[CurY] := True;
        ScrDirty := True;
      End;
      If BellReq Then
      Begin
        BellReq := False;
        Dummy := DosBeep(880, 40);
      End;
      GuiPoll;
      If L2PalReq Then
      Begin
        L2PalReq := False;
        FsPalette;
        If GuiOn Then GInvalAll Else TermDirtyAll;
      End;
      GPtrOn := GuiOn;
      Moved := (GPtrDrawn <> GPtrOn) Or (GPtrDrawn And ((GPx <> GPtrSx) Or (GPy <> GPtrSy)));
      Pend := Moved Or GNeed Or ScrDirty Or (GDY2 >= GDY1);
      If Pend Then
      Begin
        GPtrHide;
        If L2Render(Y1, Y2) Then GDirty(Y1, Y2);
        GPtrShow;
        If GDY2 >= GDY1 Then FsFlush(GDY1, GDY2);
        GDY1 := FbH; GDY2 := -1;
      End;
      If Not Os9Busy Then Dummy := DosSleep(10);
    End
    Else
    Begin
      If Mine Then Dummy := KKbdCtl(2, OldMode);
      Mine := False;
      Os9Tick(20);
      Dummy := DosSleep(30);
    End;
  End;
  If Mine Then Dummy := KKbdCtl(2, OldMode);
  Os9Halt;
  Dummy := KVideo(4, 3, 0);
End;
{$ENDIF}

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

{ aide /? : sur la sortie standard (la console) }
Procedure HelpOut(S : String);
{$IFDEF OS2PC}
Var A : LongInt; T : String;
Begin
  T := S + #13#10;
  A := 0;
  Dummy := DosWrite(1, LongInt(@T[1]), Length(T), LongInt(@A));
End;
{$ELSE}
Begin
  WriteLn(S);
End;
{$ENDIF}

Var
  K : LongInt;
  S, U, StartArg : String;
  FsMode, TstMode, Help1 : Boolean;

BEGIN
  {$IFDEF OS2PC}
  D0Path := 'C:\OS9\D0.OS9';
  CfgPath := 'C:\OS9\OS9.CFG';
  HMkDir('C:\OS9');
  Cols80 := False; TxtWhite := False;
  LoadCfg;
  {$ELSE}
  D0Path := 'D0.OS9';
  {$ENDIF}
  FsMode := False; TstMode := False; Help1 := False; StartArg := ''; TKN := 0; Level2 := False;
  K := 1;
  While K <= ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If TstMode Then TestAdd(S)
    Else If (U = '/PLEIN') Or (U = '/FS') Then FsMode := True
    Else If (U = '/L2') Or (U = '/LEVEL2') Then Level2 := True
    Else If U = '/TEST' Then TstMode := True
    Else If (Copy(U, 1, 5) = '/IMG:') Then StartArg := Copy(S, 6, 255)
    {$IFDEF OS2PC}
    Else If U = '/32' Then Cols80 := False
    Else If U = '/80' Then Cols80 := True
    Else If U = '/VERT' Then TxtWhite := False
    Else If U = '/BLANC' Then TxtWhite := True
    {$ENDIF}
    Else If (U = '/?') Or (U = '-?') Or (U = '/H') Then Help1 := True
    Else If (U <> '') And (U[1] <> '/') Then StartArg := S;
    Inc(K);
  End;
  If Help1 Then
  Begin
    HelpOut('OS9 - terminal OS-9 Level I et II (68B09E et noyau OS-9 r'#130'crits en Pascal)');
    HelpOut('');
    HelpOut('OS9 [image.OS9 | module] [/L2] [/PLEIN] [/32 | /80] [/VERT | /BLANC]');
    HelpOut('OS9 /IMG:image.OS9 /TEST "commande" "commande|commande"...');
    HelpOut('');
    HelpOut('  image.OS9  disquette OS-9 (.OS9, .DSK, .VDK) mont'#130'e en /D1');
    HelpOut('  module     module OS-9 (6809) ex'#130'cut'#130' au d'#130'marrage');
    HelpOut('  /L2        OS-9 Level II du CoCo 3 : control -e et gshell (Multi-Vue)');
    HelpOut('  /PLEIN     plein '#130'cran (Level I : texte 80 x 25 ; Level II : graphique)');
    HelpOut('  /32 /80    32 colonnes (CoCo) ou 80 colonnes (fen'#136'tre)');
    HelpOut('  /VERT      Level I : texte noir sur fond vert (VDG du CoCo, par d'#130'faut)');
    HelpOut('  /BLANC     texte blanc sur noir');
    HelpOut('  /TEST      ex'#130'cute les commandes, sortie sur COM1');
    HelpOut('');
    HelpOut('Disque syst'#138'me /D0 : C:\OS9\D0.OS9 (Level II : D0L2.OS9), cr'#130#130' au premier lancement.');
    HelpOut('Quitter : bye (ou ex), Alt+F4, ou Fichier - Quitter.');
    Halt(0);
  End;
  { Level II : son propre disque systeme (CMDS/ICONS de Multi-Vue) }
  If Level2 Then
  Begin
    {$IFDEF OS2PC}
    D0Path := 'C:\OS9\D0L2.OS9';
    {$ELSE}
    D0Path := 'D0L2.OS9';
    {$ENDIF}
  End;
  If TstMode Then
  Begin
    TestRun(StartArg);
    Halt(0);
  End;
  {$IFDEF OS2PC}
  If FsMode And Level2 Then FsMain2(StartArg)
  Else If FsMode Then FsMain(StartArg) Else PmMain(StartArg);
  {$ELSE}
  ComOut('Sans OS2PC, seul le mode /TEST est disponible : os9 /TEST "dir|free"');
  {$ENDIF}
END.

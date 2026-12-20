{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PS1 - Emulateur de la console PlayStation (PS1) de Sony
  pour Presentation Manager.
}

{ PS1.EXE - Emulateur PS1 d'OS2-Zero (dossier Systeme OS2-Zero)
  =============================================================

  Programme ecrit pour OS2-Zero, dans l'esprit de l'Emulateur NES
  (NES.PAS) : un seul fichier Pascal, compile par OS2PC, avec les menus
  et les boites de dialogue grises d'OS/2 Warp 3. Aucun fichier de Sony
  n'est fourni ni necessaire : le BIOS est simule en Pascal (HLE) ;
  l'utilisateur peut donner le BIOS de sa propre console.

  Un seul fichier, deux cibles : avec OS2PC (symbole OS2PC),
  l'application de PM ; avec Free Pascal (fpc -Mtp PS1.PAS, sous
  Linux), un banc d'essai en ligne de commande qui partage exactement le
  meme coeur :
    ps1 gte GTETEST.BIN          vecteurs d'essai du GTE
    ps1 tri vram.ppm             essai gpu/triangle (VRAM complete)
    ps1 run FICHIER N BASE [BIOS] [pal]
                                 N images d'un EXE ou d'une image de CD :
                                 BASE.ppm (image), BASE_vram.ppm, BASE.wav

  La console emulee
  -----------------
  - Processeur MIPS R3000A (33,8688 MHz) : toutes les instructions du
    jeu MIPS I, delais de chargement et de branchement, exceptions
    (adresse, debordement, syscall, break, instruction reservee,
    coprocesseur absent), coprocesseur 0 (SR, CAUSE, EPC, BadVaddr),
    bloc-notes de 1 Ko, isolement du cache. Une instruction compte pour
    un cycle et un acces a la memoire en ajoute quelques-uns : le temps
    est celui de la console a la ligne pres, pas au cycle pres.
  - GTE (coprocesseur 2) : les 22 commandes (RTPS, RTPT, NCLIP, OP,
    DPCS, INTPL, MVMVA, NCDS, CDP, NCDT, NCCS, CC, NCS, NCT, SQR, DCPL,
    DPCT, AVSZ3, AVSZ4, GPF, GPL, NCCT), saturations, drapeaux et
    division par la table UNR, en entiers.
  - GPU : VRAM de 1024 x 512 en 15 bits ; triangles et quadrilateres
    plats, ombres (Gouraud) et textures 4, 8 et 15 bits avec CLUT et
    fenetre de texture ; rectangles et sprites de toutes tailles ;
    lignes et lignes brisees ; quatre modes de transparence, bit de
    masque, tramage 4 x 4 ; remplissages et copies de VRAM, transferts
    CPU <-> VRAM ; zone de dessin, decalage ; affichage 15 et 24 bits,
    largeurs 256 a 640, entrelace ou non, NTSC (60 Hz) et PAL (50 Hz).
    Le remplissage suit la regle du materiel (sommet haut-gauche) : la
    VRAM de l'essai gpu/triangle est identique au point pres.
  - DMA (7 canaux, modes bloc, liste chainee et effacement d'ordonnancement
    OTC), compteurs 0 a 2 (horloge systeme, point, ligne, synchros),
    interruptions (I_STAT, I_MASK).
  - CD-ROM : controleur complet (commandes Getstat, Setloc, ReadN/ReadS,
    SeekL/SeekP, Play, Pause, Stop, Init, Mute, Setfilter, Setmode,
    GetlocL/P, GetTN, GetTD, GetID, ReadTOC, Test...), secteurs de 2048
    et 2340 octets, XA-ADPCM (37,8 et 18,9 kHz, mono et stereo, filtre
    fichier/canal), CD audio (CD-DA) avec rapports ; images .CUE (pistes
    et fichiers multiples), .BIN, .ISO, et le lecteur de CD-ROM de la
    machine (commandes MMC par KrnDiskCtl).
  - SPU : 24 voix ADPCM, enveloppes ADSR, balayages de volume, bruit,
    modulation de hauteur, boucles, interruption d'adresse, reverberation
    (algorithme du materiel), son du CD ; sortie a 44 100 Hz par MDM.DLL.
  - MDEC : decodage RLE, quantification, IDCT en entiers, conversion YUV
    en 15 ou 24 bits (videos des jeux).
  - SIO0 : deux manettes (numerique, ou analogique type DualShock) et
    deux cartes memoire de 128 Ko (fichiers .MCR, format brut standard,
    dans C:\PS1 par defaut).

  BIOS simule (HLE)
  -----------------
  Au lieu du BIOS de Sony, le programme place dans la ROM de petits
  points d'entree (instruction 3Fh reservee a l'emulateur) et execute en
  Pascal les fonctions des tables A0h, B0h et C0h : memoire et chaines
  (memcpy, strcmp, malloc...), fichiers "cdrom:" (ISO 9660) et "bu00:" /
  "bu10:" (cartes memoire), evenements et compteurs (OpenEvent,
  TestEvent, VSync), manettes (InitPad, StartPad), exceptions et retour
  d'interruption (ReturnFromException, HookEntryInt, SetDefaultExitFromException),
  Exec et Load, ainsi que le demarrage du disque : lecture de SYSTEM.CNF
  (BOOT, TCB, EVENT, STACK), chargement de l'executable PS-X. Les
  programmes qui gerent eux-memes leurs interruptions (la plupart des
  jeux, avec la bibliotheque de Sony) passent par le meme mecanisme.
  Avec le BIOS de l'utilisateur (Options - BIOS, fichier de 512 Ko), la
  console demarre exactement comme la vraie ; un EXE PS-X est alors
  charge quand le BIOS atteint le lancement du shell (80030000h).

  L'application de PM
  -------------------
  Le travail lourd tourne dans un fil a part (DosCreateThread, rendu
  preemptible par KrnTaskCtl 37) : le fil de la fenetre ne fait que
  lire le clavier et la manette USB, dessiner la derniere image (double
  tampon DispBuf) et repondre aux menus. Avant toute action sur l'etat de
  la console (sauvegarde, chargement, BIOS, reinitialisation, boites de
  dialogue), la fenetre arrete le fil (EmuHold) et attend qu'il ait fini
  son image (EmuIdle). Le son (MDM.DLL) et l'ecriture des cartes memoire
  (toutes les 5 secondes) se font dans le fil de l'emulation.
  Image : 15/24 bits convertis en 32 bits, puis en 24 bits, en 256
  couleurs (3-3-2) ou en 16 couleurs tramees selon l'ecran, mise a
  l'echelle x1, x1,5, x2 ou plein ecran (Alt+Entree), lissage facultatif.

  Limites connues
  ---------------
  - Vitesse : l'interpretation d'un MIPS a 33 MHz demande beaucoup ;
    sous QEMU sans KVM les jeux tournent nettement plus lentement que la
    vraie console (voir "Vitesse" dans le wiki).
  - Pas de cache d'instructions ni de temps d'acces exact : les jeux qui
    en dependent au cycle pres peuvent se comporter autrement.
  - BIOS simule : il couvre les fonctions usuelles ; un jeu qui appelle
    une fonction absente s'arrete avec un message (fonction et adresse) :
    il faut alors le BIOS de la console.
  - Pas de manette multiple (multitap), de pistolet ni de souris.

  Essais
  ------
  PS1 /TEST [fichier [journal]] (sur COM1, sans fenetre) : essai
  gpu/triangle (signature de la VRAM), vecteurs du GTE (GTETEST.BIN),
  N images d'un EXE ou d'une image avec mesure de la vitesse, et
  verification de la sauvegarde d'etat (etat recharge = meme suite).

  Demonstration : C:\PS1\OS2DEMO.EXE et OS2DEMO.ISO, programme PS-X
  original produit par TOOLS\MKPS1DEM.PAS (cube en 3D par le GTE,
  textures, transparence, texte, musique par le SPU, manette).
}

Program Ps1;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{ ==================================================================== }
{ Types et etat de la console                                           }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TWords = Array[0..$1FFFFFF] Of Word;
  PWords = ^TWords;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TOpProc = Procedure;

Const
  RamSize = 2097152;
  BiosSize = 524288;
  SpuRamSize = 524288;
  VramSize = 1048576;                  { 1024 x 512 points de 16 bits }
  CpuHz = 33868800;
  { cycles du processeur par ligne et lignes par image }
  LineCycN = 2153; LinesN = 263;       { NTSC : 59,8 images par seconde }
  LineCycP = 2168; LinesP = 314;       { PAL : 49,8 images par seconde }
  CyclesPerOp = 2;                     { cycles comptes par instruction }
  Never = $3FFFFFFF;
  { adresses du BIOS simule (HLE) }
  HleRetPc = LongInt($BFC0FF00);                { retour d'un appel de fonction MIPS }
  HleKernBase = $00007000;             { structures du noyau simule (RAM) }

  { exceptions du R3000A (champ ExcCode de CAUSE) }
  EX_INT = 0; EX_ADEL = 4; EX_ADES = 5; EX_IBE = 6; EX_DBE = 7; EX_SYS = 8;
  EX_BP = 9; EX_RI = 10; EX_CPU = 11; EX_OV = 12;

  { boutons de la manette (bits du mot de 16 bits, actifs a 0 sur le bus) }
  PB_SELECT = 0; PB_L3 = 1; PB_R3 = 2; PB_START = 3; PB_UP = 4; PB_RIGHT = 5;
  PB_DOWN = 6; PB_LEFT = 7; PB_L2 = 8; PB_R2 = 9; PB_L1 = 10; PB_R1 = 11;
  PB_TRI = 12; PB_CIRCLE = 13; PB_CROSS = 14; PB_SQUARE = 15;

Var
  { --- memoire --- }
  RamB : PBytes; RamW : PWords; RamL : PLongs;
  BiosB : PBytes; BiosW : PWords; BiosL : PLongs;
  ScrL : Array[0..255] Of LongInt;     { bloc-notes (scratchpad) de 1 Ko }
  ScrB : PBytes; ScrPW : PWords;
  Vram : PWords;
  SpuRam : PWords;
  BiosOk : Boolean;                    { BIOS de l'utilisateur charge }
  Hle : Boolean;                       { BIOS simule (HLE) }
  MemCtl : Array[0..15] Of LongInt;    { controle de la memoire 1F801000h-1F801020h, 1F801060h }
  CacheCtl : LongInt;                  { FFFE0130h }

  { --- processeur R3000A --- }
  Gpr : Array[0..31] Of LongInt;
  RHi, RLo, RPc, RNpc, CurPc, Op : LongInt;
  InSlot, NxSlot : Boolean;
  DReg, DVal, NReg, NVal : LongInt;    { chargement en cours (delai) }
  C0Sr, C0Cause, C0Epc, C0Bad : LongInt;
  C0R : Array[0..15] Of LongInt;       { registres de deverminage (3, 5, 6, 7, 9, 11) }
  IrqPend : Boolean;
  IsoC : Boolean;                      { SR.IsC : cache isole, ecritures ignorees }
  Cyc, CyTil : LongInt;                { cycle dans l'image, fin de la tranche }
  OpTab, SpTab : Array[0..63] Of TOpProc;
  CpuHalt : Boolean;                   { erreur fatale (BIOS simule) }
  HaltMsg : String[80];
  OpCount : LongInt;

  { --- interruptions --- }
  IStat, IMask : LongInt;

  { --- region et cadence --- }
  PalMode : Boolean;
  LineCyc, LinesF, FrameCyc : LongInt;
  FrameNo : LongInt;
  CurLine : LongInt;

  { --- evenements (cycles absolus dans l'image) --- }
  SioEvt, CdEvt, TmrEvt, DmaEvt : LongInt;

  BreakPc : LongInt;                   { BIOS reel + EXE : arret en 80030000h }
  BreakHit : Boolean;
  TtyLine : String;                    { sortie du port de deverminage / putchar }
  TtyLog : Boolean;

{ ==================================================================== }
{ Aides                                                                 }
{ ==================================================================== }

Function Sx16(V : LongInt) : LongInt;
Begin
  Sx16 := ((V And $FFFF) Xor $8000) - $8000;
End;

Function Sx8(V : LongInt) : LongInt;
Begin
  Sx8 := ((V And $FF) Xor $80) - $80;
End;

Function Sx11(V : LongInt) : LongInt;
Begin
  Sx11 := ((V And $7FF) Xor $400) - $400;
End;

{ decalage arithmetique (Shr est logique avec OS2PC comme avec FPC) }
Function Sar(V, S : LongInt) : LongInt;
Begin
  If V < 0 Then Sar := Not ((Not V) Shr S) Else Sar := V Shr S;
End;

Function Sar64(V : Int64; S : LongInt) : Int64;
Begin
  If V < 0 Then Sar64 := Not ((Not V) Shr S) Else Sar64 := V Shr S;
End;

{ comparaison non signee A < B }
Function ULt(A, B : LongInt) : Boolean;
Begin
  ULt := (A Xor LongInt($80000000)) < (B Xor LongInt($80000000));
End;

Function U64(V : LongInt) : Int64;
Var X : Int64;
Begin
  X := 0;
  PLongs(@X)^[0] := V;
  U64 := X;
End;

Function Hx(V, N : LongInt) : String;
Const D : String[16] = '0123456789ABCDEF';
Var S : String;
Begin
  S := '';
  While N > 0 Do
  Begin
    S := D[(V And 15) + 1] + S;
    V := V Shr 4;
    Dec(N);
  End;
  Hx := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

{$IFDEF OS2PC}
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Procedure Log(S : String); Forward;

Procedure TtyChar(C : LongInt);
Begin
  C := C And 255;
  If C = 13 Then Exit;
  If C = 10 Then
  Begin
    If TtyLog Then Log('TTY: ' + TtyLine);
    TtyLine := '';
  End
  Else If Length(TtyLine) < 200 Then TtyLine := TtyLine + Chr(C);
End;

{ ==================================================================== }
{ Interruptions                                                         }
{ ==================================================================== }

Procedure IrqCheck;
Begin
  If (IStat And IMask) <> 0 Then C0Cause := C0Cause Or $400 Else C0Cause := C0Cause And Not $400;
  IrqPend := ((C0Sr And 1) <> 0) And ((C0Sr And C0Cause And $FF00) <> 0);
End;

Procedure IrqRaise(N : LongInt);
Begin
  IStat := IStat Or (1 Shl N);
  IrqCheck;
  If IrqPend Then CyTil := Cyc;
End;

Procedure EvtSet(Var E : LongInt; T : LongInt);
Begin
  E := T;
  If T < CyTil Then CyTil := T;
End;

{ ==================================================================== }
{ Peripheriques (declares plus loin)                                    }
{ ==================================================================== }

Function IoRd(A, W : LongInt) : LongInt; Forward;
Procedure IoWr(A, V, W : LongInt); Forward;
Procedure Exception(Code : LongInt); Forward;
Procedure HleTrap(N : LongInt); Forward;
Procedure GteCmd(C : LongInt); Forward;

{ ==================================================================== }
{ Bus : lectures et ecritures de 8, 16 et 32 bits                       }
{ ==================================================================== }

Function BusRd(A, W : LongInt) : LongInt;
Var P, V : LongInt;
Begin
  P := A And $1FFFFFFF;
  If (A And LongInt($E0000000)) = LongInt($C0000000) Then P := A;   { KSEG2 }
  V := 0;
  If P < $00800000 Then
  Begin
    P := P And $1FFFFF;
    If W = 4 Then V := RamL^[P Shr 2]
    Else If W = 2 Then V := RamW^[P Shr 1]
    Else V := RamB^[P];
  End
  Else If (P >= $1F800000) And (P < $1F800400) Then
  Begin
    P := P And $3FF;
    If W = 4 Then V := ScrL[P Shr 2]
    Else If W = 2 Then V := ScrPW^[P Shr 1]
    Else V := ScrB^[P];
  End
  Else If (P >= $1F801000) And (P < $1F803000) Then V := IoRd(P, W)
  Else If (P >= $1FC00000) And (P < $1FC80000) Then
  Begin
    P := P And $7FFFF;
    If W = 4 Then V := BiosL^[P Shr 2]
    Else If W = 2 Then V := BiosW^[P Shr 1]
    Else V := BiosB^[P];
  End
  Else If (P >= $1F000000) And (P < $1F800000) Then
  Begin
    { extension 1 (port parallele) : rien de branche }
    If W = 4 Then V := -1 Else If W = 2 Then V := $FFFF Else V := $FF;
  End
  Else If A = LongInt($FFFE0130) Then V := CacheCtl;
  BusRd := V;
End;

Procedure BusWr(A, V, W : LongInt);
Var P : LongInt;
Begin
  If A = LongInt($FFFE0130) Then
  Begin
    CacheCtl := V;
    Exit;
  End;
  If IsoC Then Exit;
  P := A And $1FFFFFFF;
  If P < $00800000 Then
  Begin
    P := P And $1FFFFF;
    If W = 4 Then RamL^[P Shr 2] := V
    Else If W = 2 Then RamW^[P Shr 1] := V
    Else RamB^[P] := V;
  End
  Else If (P >= $1F800000) And (P < $1F800400) Then
  Begin
    P := P And $3FF;
    If W = 4 Then ScrL[P Shr 2] := V
    Else If W = 2 Then ScrPW^[P Shr 1] := V
    Else ScrB^[P] := V;
  End
  Else If (P >= $1F801000) And (P < $1F803000) Then IoWr(P, V, W);
End;

{ acces du programme avec controle de l'alignement }
Function LoadW(A : LongInt) : LongInt;
Begin
  If (A And 3) <> 0 Then
  Begin
    C0Bad := A;
    Exception(EX_ADEL);
    LoadW := 0;
  End
  Else LoadW := BusRd(A, 4);
End;

Function LoadH(A : LongInt) : LongInt;
Begin
  If (A And 1) <> 0 Then
  Begin
    C0Bad := A;
    Exception(EX_ADEL);
    LoadH := 0;
  End
  Else LoadH := BusRd(A, 2);
End;

Function StoreOk(A, M : LongInt) : Boolean;
Begin
  StoreOk := True;
  If (A And M) <> 0 Then
  Begin
    C0Bad := A;
    Exception(EX_ADES);
    StoreOk := False;
  End;
End;

{ ==================================================================== }
{ Processeur MIPS R3000A                                                }
{ ==================================================================== }

Procedure Exception(Code : LongInt);
Var Pc : LongInt;
Begin
  C0Cause := (C0Cause And $300) Or (Code Shl 2) Or (C0Cause And $400);
  Pc := CurPc;
  If InSlot Then
  Begin
    Pc := CurPc - 4;
    C0Cause := C0Cause Or LongInt($80000000);
  End;
  { coprocesseur absent : numero dans les bits 28-29 }
  If Code = EX_CPU Then C0Cause := C0Cause Or (((Op Shr 26) And 3) Shl 28);
  C0Epc := Pc;
  C0Sr := (C0Sr And Not $3F) Or ((C0Sr Shl 2) And $3F);
  If (C0Sr And $400000) <> 0 Then RPc := LongInt($BFC00180) Else RPc := LongInt($80000080);
  RNpc := RPc + 4;
  NxSlot := False;
  IrqCheck;
End;

Procedure SetRd(D, V : LongInt);
Begin
  Gpr[D] := V;
  If D = DReg Then DReg := 0;
End;

Procedure Branch(Target : LongInt);
Begin
  RNpc := Target;
  NxSlot := True;
End;

Procedure BrRel;
Begin
  RNpc := RPc + (Sx16(Op) Shl 2);
End;

{ --- SPECIAL --- }
Procedure ISll; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 16) And 31] Shl ((Op Shr 6) And 31)); End;
Procedure ISrl; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 16) And 31] Shr ((Op Shr 6) And 31)); End;
Procedure ISra; Begin SetRd((Op Shr 11) And 31, Sar(Gpr[(Op Shr 16) And 31], (Op Shr 6) And 31)); End;
Procedure ISllv; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 16) And 31] Shl (Gpr[(Op Shr 21) And 31] And 31)); End;
Procedure ISrlv; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 16) And 31] Shr (Gpr[(Op Shr 21) And 31] And 31)); End;
Procedure ISrav; Begin SetRd((Op Shr 11) And 31, Sar(Gpr[(Op Shr 16) And 31], Gpr[(Op Shr 21) And 31] And 31)); End;
Procedure IJr; Begin Branch(Gpr[(Op Shr 21) And 31]); End;
Procedure IJalr;
Var T : LongInt;
Begin
  T := Gpr[(Op Shr 21) And 31];
  SetRd((Op Shr 11) And 31, RNpc);
  Branch(T);
End;
Procedure ISyscall; Begin Exception(EX_SYS); End;
Procedure IBreak; Begin Exception(EX_BP); End;
Procedure IMfhi; Begin SetRd((Op Shr 11) And 31, RHi); End;
Procedure IMthi; Begin RHi := Gpr[(Op Shr 21) And 31]; End;
Procedure IMflo; Begin SetRd((Op Shr 11) And 31, RLo); End;
Procedure IMtlo; Begin RLo := Gpr[(Op Shr 21) And 31]; End;
Procedure IMult;
Var X : Int64;
Begin
  X := Int64(Gpr[(Op Shr 21) And 31]) * Int64(Gpr[(Op Shr 16) And 31]);
  RLo := LongInt(X);
  RHi := LongInt(X Shr 32);
End;
Procedure IMultu;
Var X : Int64;
Begin
  X := U64(Gpr[(Op Shr 21) And 31]) * U64(Gpr[(Op Shr 16) And 31]);
  RLo := LongInt(X);
  RHi := LongInt(X Shr 32);
End;
Procedure IDiv;
Var A, B : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31]; B := Gpr[(Op Shr 16) And 31];
  If B = 0 Then
  Begin
    RHi := A;
    If A >= 0 Then RLo := -1 Else RLo := 1;
  End
  Else If (A = LongInt($80000000)) And (B = -1) Then
  Begin
    RLo := A; RHi := 0;
  End
  Else
  Begin
    RLo := A Div B; RHi := A Mod B;
  End;
End;
Procedure IDivu;
Var A, B : Int64;
Begin
  A := U64(Gpr[(Op Shr 21) And 31]); B := U64(Gpr[(Op Shr 16) And 31]);
  If B = 0 Then
  Begin
    RHi := LongInt(A); RLo := -1;
  End
  Else
  Begin
    RLo := LongInt(A Div B); RHi := LongInt(A Mod B);
  End;
End;
Procedure IAdd;
Var A, B, S : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31]; B := Gpr[(Op Shr 16) And 31];
  S := A + B;
  If ((A Xor S) And (B Xor S)) < 0 Then Exception(EX_OV) Else SetRd((Op Shr 11) And 31, S);
End;
Procedure IAddu; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 21) And 31] + Gpr[(Op Shr 16) And 31]); End;
Procedure ISub;
Var A, B, S : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31]; B := Gpr[(Op Shr 16) And 31];
  S := A - B;
  If ((A Xor B) And (A Xor S)) < 0 Then Exception(EX_OV) Else SetRd((Op Shr 11) And 31, S);
End;
Procedure ISubu; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 21) And 31] - Gpr[(Op Shr 16) And 31]); End;
Procedure IAnd; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 21) And 31] And Gpr[(Op Shr 16) And 31]); End;
Procedure IOr; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 21) And 31] Or Gpr[(Op Shr 16) And 31]); End;
Procedure IXor; Begin SetRd((Op Shr 11) And 31, Gpr[(Op Shr 21) And 31] Xor Gpr[(Op Shr 16) And 31]); End;
Procedure INor; Begin SetRd((Op Shr 11) And 31, Not (Gpr[(Op Shr 21) And 31] Or Gpr[(Op Shr 16) And 31])); End;
Procedure ISlt; Begin SetRd((Op Shr 11) And 31, Ord(Gpr[(Op Shr 21) And 31] < Gpr[(Op Shr 16) And 31])); End;
Procedure ISltu; Begin SetRd((Op Shr 11) And 31, Ord(ULt(Gpr[(Op Shr 21) And 31], Gpr[(Op Shr 16) And 31]))); End;
Procedure IIll; Begin Exception(EX_RI); End;

Procedure ISpecial;
Var F : TOpProc;
Begin
  F := SpTab[Op And 63];
  F;
End;

{ --- REGIMM : BLTZ, BGEZ, BLTZAL, BGEZAL (et leurs doubles) --- }
Procedure IBcond;
Var Rt, V : LongInt; Take : Boolean;
Begin
  Rt := (Op Shr 16) And 31;
  V := Gpr[(Op Shr 21) And 31];
  If (Rt And 1) <> 0 Then Take := V >= 0 Else Take := V < 0;
  If (Rt And $1E) = $10 Then SetRd(31, RNpc);
  NxSlot := True;
  If Take Then BrRel;
End;

Procedure IJ; Begin Branch((RPc And LongInt($F0000000)) Or ((Op And $3FFFFFF) Shl 2)); End;
Procedure IJal; Begin SetRd(31, RNpc); IJ; End;
Procedure IBeq; Begin NxSlot := True; If Gpr[(Op Shr 21) And 31] = Gpr[(Op Shr 16) And 31] Then BrRel; End;
Procedure IBne; Begin NxSlot := True; If Gpr[(Op Shr 21) And 31] <> Gpr[(Op Shr 16) And 31] Then BrRel; End;
Procedure IBlez; Begin NxSlot := True; If Gpr[(Op Shr 21) And 31] <= 0 Then BrRel; End;
Procedure IBgtz; Begin NxSlot := True; If Gpr[(Op Shr 21) And 31] > 0 Then BrRel; End;
Procedure IAddi;
Var A, B, S : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31]; B := Sx16(Op);
  S := A + B;
  If ((A Xor S) And (B Xor S)) < 0 Then Exception(EX_OV) Else SetRd((Op Shr 16) And 31, S);
End;
Procedure IAddiu; Begin SetRd((Op Shr 16) And 31, Gpr[(Op Shr 21) And 31] + Sx16(Op)); End;
Procedure ISlti; Begin SetRd((Op Shr 16) And 31, Ord(Gpr[(Op Shr 21) And 31] < Sx16(Op))); End;
Procedure ISltiu; Begin SetRd((Op Shr 16) And 31, Ord(ULt(Gpr[(Op Shr 21) And 31], Sx16(Op)))); End;
Procedure IAndi; Begin SetRd((Op Shr 16) And 31, Gpr[(Op Shr 21) And 31] And (Op And $FFFF)); End;
Procedure IOri; Begin SetRd((Op Shr 16) And 31, Gpr[(Op Shr 21) And 31] Or (Op And $FFFF)); End;
Procedure IXori; Begin SetRd((Op Shr 16) And 31, Gpr[(Op Shr 21) And 31] Xor (Op And $FFFF)); End;
Procedure ILui; Begin SetRd((Op Shr 16) And 31, Op Shl 16); End;

{ --- coprocesseur 0 --- }
Function C0Read(R : LongInt) : LongInt;
Begin
  Case R Of
    12 : C0Read := C0Sr;
    13 : C0Read := C0Cause;
    14 : C0Read := C0Epc;
    8 : C0Read := C0Bad;
    15 : C0Read := 2;                  { PRId : R3000A }
  Else
    C0Read := C0R[R And 15];
  End;
End;

Procedure ICop0;
Var Rs, Rt, Rd : LongInt;
Begin
  Rs := (Op Shr 21) And 31; Rt := (Op Shr 16) And 31; Rd := (Op Shr 11) And 31;
  If (Rs = 0) Or (Rs = 2) Then
  Begin
    { MFC0 (CFC0) : resultat apres le delai, comme un chargement }
    NReg := Rt; NVal := C0Read(Rd);
    If Rt = DReg Then DReg := 0;
  End
  Else If (Rs = 4) Or (Rs = 6) Then
  Begin
    Case Rd Of
      12 :
        Begin
          C0Sr := Gpr[Rt];
          IsoC := (C0Sr And $10000) <> 0;
          IrqCheck;
          If IrqPend Then CyTil := Cyc;
        End;
      13 :
        Begin
          C0Cause := (C0Cause And Not $300) Or (Gpr[Rt] And $300);
          IrqCheck;
          If IrqPend Then CyTil := Cyc;
        End;
      14 : ;
    Else
      C0R[Rd And 15] := Gpr[Rt];
    End;
  End
  Else If (Rs = 16) And ((Op And 63) = 16) Then
  Begin
    { RFE }
    C0Sr := (C0Sr And Not $F) Or ((C0Sr Shr 2) And $F);
    IrqCheck;
    If IrqPend Then CyTil := Cyc;
  End
  Else Exception(EX_RI);
End;

Procedure ICopX;
Begin
  Exception(EX_CPU);
End;

{ --- coprocesseur 2 (GTE) : transferts --- }
Function GteRd(R : LongInt) : LongInt; Forward;
Procedure GteWr(R, V : LongInt); Forward;

Procedure ICop2;
Var Rs, Rt, Rd : LongInt;
Begin
  If (C0Sr And $40000000) = 0 Then
  Begin
    Exception(EX_CPU);
    Exit;
  End;
  Rs := (Op Shr 21) And 31; Rt := (Op Shr 16) And 31; Rd := (Op Shr 11) And 31;
  If (Rs And 16) <> 0 Then GteCmd(Op)
  Else If (Rs = 0) Or (Rs = 2) Then
  Begin
    If Rs = 0 Then NVal := GteRd(Rd) Else NVal := GteRd(Rd + 32);
    NReg := Rt;
    If Rt = DReg Then DReg := 0;
  End
  Else If Rs = 4 Then GteWr(Rd, Gpr[Rt])
  Else If Rs = 6 Then GteWr(Rd + 32, Gpr[Rt])
  Else Exception(EX_RI);
End;

{ --- chargements --- }
Procedure SetLoad(T, V : LongInt);
Begin
  NReg := T; NVal := V;
End;

Procedure ILb;
Var A : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If (A And $1F800000) = 0 Then SetLoad((Op Shr 16) And 31, Sx8(RamB^[A And $1FFFFF]))
  Else SetLoad((Op Shr 16) And 31, Sx8(BusRd(A, 1)));
End;
Procedure ILbu;
Var A : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If (A And $1F800000) = 0 Then SetLoad((Op Shr 16) And 31, RamB^[A And $1FFFFF])
  Else SetLoad((Op Shr 16) And 31, BusRd(A, 1) And $FF);
End;
Procedure ILh;
Var A, V : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If (A And $1F800001) = 0 Then SetLoad((Op Shr 16) And 31, Sx16(RamW^[(A And $1FFFFF) Shr 1]))
  Else
  Begin
    V := LoadH(A);
    If (A And 1) = 0 Then SetLoad((Op Shr 16) And 31, Sx16(V));
  End;
End;
Procedure ILhu;
Var A, V : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If (A And $1F800001) = 0 Then SetLoad((Op Shr 16) And 31, RamW^[(A And $1FFFFF) Shr 1])
  Else
  Begin
    V := LoadH(A);
    If (A And 1) = 0 Then SetLoad((Op Shr 16) And 31, V And $FFFF);
  End;
End;
Procedure ILw;
Var A, V : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If (A And $1F800003) = 0 Then SetLoad((Op Shr 16) And 31, RamL^[(A And $1FFFFF) Shr 2])
  Else
  Begin
    V := LoadW(A);
    If (A And 3) = 0 Then SetLoad((Op Shr 16) And 31, V);
  End;
End;
Procedure ILwl;
Var A, T, Cur, M : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  T := (Op Shr 16) And 31;
  If T = DReg Then Cur := DVal Else Cur := Gpr[T];
  M := BusRd(A And Not 3, 4);
  Case A And 3 Of
    0 : Cur := (Cur And $00FFFFFF) Or (M Shl 24);
    1 : Cur := (Cur And $0000FFFF) Or (M Shl 16);
    2 : Cur := (Cur And $000000FF) Or (M Shl 8);
    3 : Cur := M;
  End;
  SetLoad(T, Cur);
End;
Procedure ILwr;
Var A, T, Cur, M : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  T := (Op Shr 16) And 31;
  If T = DReg Then Cur := DVal Else Cur := Gpr[T];
  M := BusRd(A And Not 3, 4);
  Case A And 3 Of
    0 : Cur := M;
    1 : Cur := (Cur And LongInt($FF000000)) Or (M Shr 8);
    2 : Cur := (Cur And LongInt($FFFF0000)) Or (M Shr 16);
    3 : Cur := (Cur And LongInt($FFFFFF00)) Or (M Shr 24);
  End;
  SetLoad(T, Cur);
End;

{ --- ecritures --- }
Procedure ISb;
Var A : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If ((A And $1F800000) = 0) And Not IsoC Then RamB^[A And $1FFFFF] := Gpr[(Op Shr 16) And 31]
  Else BusWr(A, Gpr[(Op Shr 16) And 31] And $FF, 1);
End;
Procedure ISh;
Var A : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If ((A And $1F800001) = 0) And Not IsoC Then RamW^[(A And $1FFFFF) Shr 1] := Gpr[(Op Shr 16) And 31]
  Else If StoreOk(A, 1) Then BusWr(A, Gpr[(Op Shr 16) And 31] And $FFFF, 2);
End;
Procedure ISw;
Var A : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If ((A And $1F800003) = 0) And Not IsoC Then RamL^[(A And $1FFFFF) Shr 2] := Gpr[(Op Shr 16) And 31]
  Else If StoreOk(A, 3) Then BusWr(A, Gpr[(Op Shr 16) And 31], 4);
End;
Procedure ISwl;
Var A, V, M : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  V := Gpr[(Op Shr 16) And 31];
  M := BusRd(A And Not 3, 4);
  Case A And 3 Of
    0 : M := (M And LongInt($FFFFFF00)) Or (V Shr 24);
    1 : M := (M And LongInt($FFFF0000)) Or (V Shr 16);
    2 : M := (M And LongInt($FF000000)) Or (V Shr 8);
    3 : M := V;
  End;
  BusWr(A And Not 3, M, 4);
End;
Procedure ISwr;
Var A, V, M : LongInt;
Begin
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  V := Gpr[(Op Shr 16) And 31];
  M := BusRd(A And Not 3, 4);
  Case A And 3 Of
    0 : M := V;
    1 : M := (M And $000000FF) Or (V Shl 8);
    2 : M := (M And $0000FFFF) Or (V Shl 16);
    3 : M := (M And $00FFFFFF) Or (V Shl 24);
  End;
  BusWr(A And Not 3, M, 4);
End;
Procedure ILwc2;
Var A, V : LongInt;
Begin
  If (C0Sr And $40000000) = 0 Then
  Begin
    Exception(EX_CPU);
    Exit;
  End;
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  V := LoadW(A);
  If (A And 3) = 0 Then GteWr((Op Shr 16) And 31, V);
End;
Procedure ISwc2;
Var A : LongInt;
Begin
  If (C0Sr And $40000000) = 0 Then
  Begin
    Exception(EX_CPU);
    Exit;
  End;
  A := Gpr[(Op Shr 21) And 31] + Sx16(Op);
  If StoreOk(A, 3) Then BusWr(A, GteRd((Op Shr 16) And 31), 4);
End;

{ code 3Fh (reserve sur le R3000A) : appel du BIOS simule }
Procedure IHle;
Begin
  If Hle Then HleTrap(Op And $FFFF) Else Exception(EX_RI);
End;

Procedure InitOps;
Var I : LongInt;
Begin
  For I := 0 To 63 Do
  Begin
    OpTab[I] := IIll;
    SpTab[I] := IIll;
  End;
  SpTab[0] := ISll; SpTab[2] := ISrl; SpTab[3] := ISra; SpTab[4] := ISllv; SpTab[6] := ISrlv;
  SpTab[7] := ISrav; SpTab[8] := IJr; SpTab[9] := IJalr; SpTab[12] := ISyscall; SpTab[13] := IBreak;
  SpTab[16] := IMfhi; SpTab[17] := IMthi; SpTab[18] := IMflo; SpTab[19] := IMtlo;
  SpTab[24] := IMult; SpTab[25] := IMultu; SpTab[26] := IDiv; SpTab[27] := IDivu;
  SpTab[32] := IAdd; SpTab[33] := IAddu; SpTab[34] := ISub; SpTab[35] := ISubu;
  SpTab[36] := IAnd; SpTab[37] := IOr; SpTab[38] := IXor; SpTab[39] := INor;
  SpTab[42] := ISlt; SpTab[43] := ISltu;
  OpTab[0] := ISpecial; OpTab[1] := IBcond; OpTab[2] := IJ; OpTab[3] := IJal;
  OpTab[4] := IBeq; OpTab[5] := IBne; OpTab[6] := IBlez; OpTab[7] := IBgtz;
  OpTab[8] := IAddi; OpTab[9] := IAddiu; OpTab[10] := ISlti; OpTab[11] := ISltiu;
  OpTab[12] := IAndi; OpTab[13] := IOri; OpTab[14] := IXori; OpTab[15] := ILui;
  OpTab[16] := ICop0; OpTab[17] := ICopX; OpTab[18] := ICop2; OpTab[19] := ICopX;
  OpTab[32] := ILb; OpTab[33] := ILh; OpTab[34] := ILwl; OpTab[35] := ILw;
  OpTab[36] := ILbu; OpTab[37] := ILhu; OpTab[38] := ILwr;
  OpTab[40] := ISb; OpTab[41] := ISh; OpTab[42] := ISwl; OpTab[43] := ISw; OpTab[46] := ISwr;
  OpTab[48] := ICopX; OpTab[49] := ICopX; OpTab[50] := ILwc2; OpTab[51] := ICopX;
  OpTab[56] := ICopX; OpTab[57] := ICopX; OpTab[58] := ISwc2; OpTab[59] := ICopX;
  OpTab[63] := IHle;
End;

{ interruption : prise avant l'instruction en RPc. Une commande de la
  GTE a cet endroit est executee d'abord (le materiel le fait ; le
  gestionnaire du BIOS saute alors l'instruction). }
Procedure TakeIrq;
Var W : LongInt;
Begin
  CurPc := RPc;
  InSlot := NxSlot;
  If (RPc And $1F800003) = 0 Then W := RamL^[(RPc And $1FFFFF) Shr 2] Else W := BusRd(RPc, 4);
  If ((W Shr 25) And $7F) = $25 Then
    If (C0Sr And $40000000) <> 0 Then GteCmd(W);
  Exception(EX_INT);
End;

{ execute des instructions jusqu'au cycle CyTil }
Procedure CpuRun;
Var F : TOpProc; P : LongInt;
Begin
  While Cyc < CyTil Do
  Begin
    If IrqPend Then TakeIrq;
    If RPc = BreakPc Then
    Begin
      BreakHit := True;
      Exit;
    End;
    CurPc := RPc;
    If (CurPc And $1F800003) = 0 Then Op := RamL^[(CurPc And $1FFFFC) Shr 2]
    Else
    Begin
      P := CurPc And $1FFFFFFF;
      If (CurPc And 3) <> 0 Then
      Begin
        C0Bad := CurPc;
        InSlot := False;
        Exception(EX_ADEL);
        Op := 0;
        CurPc := RPc;
        If (CurPc And $1F800003) = 0 Then Op := RamL^[(CurPc And $1FFFFC) Shr 2] Else Op := BusRd(CurPc, 4);
      End
      Else If (P >= $1FC00000) And (P < $1FC80000) Then Op := BiosL^[(P And $7FFFC) Shr 2]
      Else Op := BusRd(CurPc, 4);
    End;
    RPc := RNpc;
    RNpc := RNpc + 4;
    InSlot := NxSlot;
    NxSlot := False;
    F := OpTab[(Op Shr 26) And 63];
    F;
    If DReg <> 0 Then Gpr[DReg] := DVal;
    DReg := NReg; DVal := NVal; NReg := 0;
    Gpr[0] := 0;
    Inc(Cyc, CyclesPerOp);
  End;
End;

Procedure CpuReset;
Var I : LongInt;
Begin
  For I := 0 To 31 Do Gpr[I] := 0;
  RHi := 0; RLo := 0;
  RPc := LongInt($BFC00000); RNpc := RPc + 4;
  InSlot := False; NxSlot := False;
  DReg := 0; NReg := 0; DVal := 0; NVal := 0;
  C0Sr := $400000; C0Cause := 0; C0Epc := 0; C0Bad := 0;
  For I := 0 To 15 Do C0R[I] := 0;
  IsoC := False;
  IrqPend := False;
  CpuHalt := False;
  HaltMsg := '';
End;

{ ==================================================================== }
{ GTE (coprocesseur 2) : calculs en entiers, resultats et drapeaux      }
{ exacts (division UNR par table, saturations, debordements sur 44     }
{ bits a chaque addition)                                               }
{ ==================================================================== }

Var
  GV : Array[0..3, 0..2] Of LongInt;   { V0, V1, V2 (x, y, z) ; [3] : IR1-IR3 }
  GRgbc, GOtz, GRes1, GLzcs, GLzcr : LongInt;
  GIr : Array[0..3] Of LongInt;
  GSx, GSy : Array[0..2] Of LongInt;
  GSz : Array[0..3] Of LongInt;
  GRgb : Array[0..2] Of LongInt;
  GMac : Array[0..3] Of LongInt;
  GMat : Array[0..3, 0..2, 0..2] Of LongInt;   { 0 RT, 1 LLM, 2 LCM, 3 (matrice "poubelle") }
  GTr, GBk, GFc, GZero : Array[0..2] Of LongInt;
  GOfx, GOfy, GH, GDqa, GDqb, GZsf3, GZsf4 : LongInt;
  GFlag : LongInt;
  UnrTab : Array[0..256] Of LongInt;
  GSf, GLm : LongInt;                  { decalage (0 ou 12) et limite basse de IR }

Procedure GteInit;
Var I, V : LongInt;
Begin
  For I := 0 To 256 Do
  Begin
    V := ($40000 Div (I + $100) + 1) Div 2 - $101;
    If V < 0 Then V := 0;
    UnrTab[I] := V;
  End;
  For I := 0 To 2 Do GZero[I] := 0;
End;

Procedure GteReset;
Var I, J, K : LongInt;
Begin
  For I := 0 To 3 Do For J := 0 To 2 Do GV[I, J] := 0;
  For I := 0 To 3 Do For J := 0 To 2 Do For K := 0 To 2 Do GMat[I, J, K] := 0;
  For I := 0 To 3 Do Begin GIr[I] := 0; GMac[I] := 0; GSz[I] := 0; End;
  For I := 0 To 2 Do Begin GSx[I] := 0; GSy[I] := 0; GRgb[I] := 0; GTr[I] := 0; GBk[I] := 0; GFc[I] := 0; End;
  GRgbc := 0; GOtz := 0; GRes1 := 0; GLzcs := 0; GLzcr := 32;
  GOfx := 0; GOfy := 0; GH := 0; GDqa := 0; GDqb := 0; GZsf3 := 0; GZsf4 := 0; GFlag := 0;
End;

Function Sat(V, Lo, Hi : LongInt) : LongInt;
Begin
  If V < Lo Then Sat := Lo Else If V > Hi Then Sat := Hi Else Sat := V;
End;

{ debordement de MACi (i = 1 a 3) : 44 bits. Les comparaisons se font
  sur le mot haut (32 bits) : OS2PC ne traite pas bien les grandes
  constantes de 64 bits }
Function MacChk(I : LongInt; V : Int64) : Int64;
Var H : LongInt;
Begin
  H := PLongs(@V)^[1];
  If H >= 2048 Then GFlag := GFlag Or (1 Shl (31 - I))
  Else If H < -2048 Then GFlag := GFlag Or (1 Shl (28 - I));
  MacChk := V;
End;

{ debordement puis extension du signe sur 44 bits }
Function MacSx(I : LongInt; V : Int64) : Int64;
Var R : Int64;
Begin
  V := MacChk(I, V);
  R := V;
  PLongs(@R)^[1] := Sar(PLongs(@V)^[1] Shl 20, 20);
  MacSx := R;
End;

Procedure Mac0Chk(V : Int64);
Var H, L : LongInt;
Begin
  H := PLongs(@V)^[1]; L := PLongs(@V)^[0];
  If (H > 0) Or ((H = 0) And (L < 0)) Then GFlag := GFlag Or $10000
  Else If (H < -1) Or ((H = -1) And (L >= 0)) Then GFlag := GFlag Or $8000;
End;

Procedure SetIr(I, V, Lm : LongInt);
Var Lo : LongInt;
Begin
  If Lm <> 0 Then Lo := 0 Else Lo := -$8000;
  If V < Lo Then
  Begin
    V := Lo;
    GFlag := GFlag Or (1 Shl (25 - I));
  End
  Else If V > $7FFF Then
  Begin
    V := $7FFF;
    GFlag := GFlag Or (1 Shl (25 - I));
  End;
  GIr[I] := V;
End;

{ MACi = valeur SAR sf, IRi = MACi sature }
Procedure SetMacIr(I : LongInt; V : Int64; Sh, Lm : LongInt);
Begin
  V := MacChk(I, V);
  GMac[I] := LongInt(Sar64(V, Sh));
  SetIr(I, GMac[I], Lm);
End;

Procedure SetMac(I : LongInt; V : Int64; Sh : LongInt);
Begin
  V := MacChk(I, V);
  GMac[I] := LongInt(Sar64(V, Sh));
End;

{ produit matrice x vecteur (+ translation << 12), resultats dans MAC et IR }
Procedure MatVec(Mx : LongInt; Var T : Array Of LongInt; V0, V1, V2, Sh, Lm : LongInt);
Var I : LongInt; S : Int64;
Begin
  For I := 0 To 2 Do
  Begin
    S := MacSx(I + 1, Int64(T[I]) * 4096 + Int64(GMat[Mx, I, 0]) * V0);
    S := MacSx(I + 1, S + Int64(GMat[Mx, I, 1]) * V1);
    S := S + Int64(GMat[Mx, I, 2]) * V2;
    SetMacIr(I + 1, S, Sh, Lm);
  End;
End;

Procedure PushRgb;
Var R, G, B : LongInt;
Begin
  R := Sar(GMac[1], 4); G := Sar(GMac[2], 4); B := Sar(GMac[3], 4);
  If (R < 0) Or (R > 255) Then Begin R := Sat(R, 0, 255); GFlag := GFlag Or $200000; End;
  If (G < 0) Or (G > 255) Then Begin G := Sat(G, 0, 255); GFlag := GFlag Or $100000; End;
  If (B < 0) Or (B > 255) Then Begin B := Sat(B, 0, 255); GFlag := GFlag Or $80000; End;
  GRgb[0] := GRgb[1]; GRgb[1] := GRgb[2];
  GRgb[2] := R Or (G Shl 8) Or (B Shl 16) Or (GRgbc And LongInt($FF000000));
End;

Procedure PushSz(Z : LongInt);
Begin
  If (Z < 0) Or (Z > $FFFF) Then
  Begin
    Z := Sat(Z, 0, $FFFF);
    GFlag := GFlag Or $40000;
  End;
  GSz[0] := GSz[1]; GSz[1] := GSz[2]; GSz[2] := GSz[3]; GSz[3] := Z;
End;

Procedure PushSxy(X, Y : LongInt);
Begin
  If (X < -$400) Or (X > $3FF) Then Begin X := Sat(X, -$400, $3FF); GFlag := GFlag Or $4000; End;
  If (Y < -$400) Or (Y > $3FF) Then Begin Y := Sat(Y, -$400, $3FF); GFlag := GFlag Or $2000; End;
  GSx[0] := GSx[1]; GSy[0] := GSy[1];
  GSx[1] := GSx[2]; GSy[1] := GSy[2];
  GSx[2] := X; GSy[2] := Y;
End;

{ division UNR (Unsigned Newton-Raphson) de la GTE }
Function UnrDiv(Lhs, Rhs : LongInt) : LongInt;
Var Sh, D, X, Dd, Rc : LongInt; R : Int64;
Begin
  If Rhs * 2 <= Lhs Then
  Begin
    GFlag := GFlag Or $20000;
    UnrDiv := $1FFFF;
    Exit;
  End;
  Sh := 0;
  If Rhs = 0 Then Sh := 16
  Else
    While (Sh < 16) And ((Rhs And ($8000 Shr Sh)) = 0) Do Inc(Sh);
  Lhs := Lhs Shl Sh; Rhs := Rhs Shl Sh;
  D := Rhs Or $8000;
  X := $101 + UnrTab[((D And $7FFF) + $40) Shr 7];
  Dd := Sar(D * (-X) + $80, 8);
  Rc := Sar(X * ($20000 + Dd) + $80, 8);
  R := (U64(Lhs) * U64(Rc) + $8000) Shr 16;
  If R > $1FFFF Then R := $1FFFF;
  UnrDiv := LongInt(R);
End;

Procedure Rtp(V, Last : LongInt);
Var I, Q, T : LongInt; S : Array[0..2] Of Int64; Sxx, Syy, Z : Int64;
Begin
  For I := 0 To 2 Do
  Begin
    S[I] := MacSx(I + 1, Int64(GTr[I]) * 4096 + Int64(GMat[0, I, 0]) * GV[V, 0]);
    S[I] := MacSx(I + 1, S[I] + Int64(GMat[0, I, 1]) * GV[V, 1]);
    S[I] := S[I] + Int64(GMat[0, I, 2]) * GV[V, 2];
    SetMac(I + 1, S[I], GSf);
  End;
  SetIr(1, GMac[1], GLm);
  SetIr(2, GMac[2], GLm);
  If GSf = 0 Then
  Begin
    Z := Sar64(S[2], 12);
    If (Z < -$8000) Or (Z > $7FFF) Then GFlag := GFlag Or $400000;
    If GLm <> 0 Then T := 0 Else T := -$8000;
    GIr[3] := Sat(GMac[3], T, $7FFF);
  End
  Else SetIr(3, GMac[3], GLm);
  PushSz(LongInt(Sar64(S[2], 12)));
  Q := UnrDiv(GH And $FFFF, GSz[3]);
  Sxx := Int64(Q) * GIr[1] + GOfx;
  Syy := Int64(Q) * GIr[2] + GOfy;
  Mac0Chk(Sxx);
  Mac0Chk(Syy);
  PushSxy(LongInt(Sar64(Sxx, 16)), LongInt(Sar64(Syy, 16)));
  If Last <> 0 Then
  Begin
    Z := Int64(Q) * GDqa + GDqb;
    Mac0Chk(Z);
    GMac[0] := LongInt(Z);
    T := LongInt(Sar64(Z, 12));
    If (T < 0) Or (T > $1000) Then
    Begin
      T := Sat(T, 0, $1000);
      GFlag := GFlag Or $1000;
    End;
    GIr[0] := T;
  End;
End;

{ interpolation vers la couleur lointaine (FC) avec IR0 }
Procedure Interp(M1, M2, M3 : Int64);
Var M : Array[1..3] Of Int64; I : LongInt;
Begin
  M[1] := M1; M[2] := M2; M[3] := M3;
  For I := 1 To 3 Do SetMacIr(I, Int64(GFc[I - 1]) * 4096 - M[I], GSf, 0);
  For I := 1 To 3 Do SetMacIr(I, Int64(GIr[I]) * GIr[0] + M[I], GSf, GLm);
End;

Function ColR : LongInt; Begin ColR := GRgbc And $FF; End;
Function ColG : LongInt; Begin ColG := (GRgbc Shr 8) And $FF; End;
Function ColB : LongInt; Begin ColB := (GRgbc Shr 16) And $FF; End;

Procedure DoNcs(V : LongInt);
Begin
  MatVec(1, GZero, GV[V, 0], GV[V, 1], GV[V, 2], GSf, GLm);
  MatVec(2, GBk, GIr[1], GIr[2], GIr[3], GSf, GLm);
  PushRgb;
End;

Procedure DoNcc(V : LongInt);
Begin
  MatVec(1, GZero, GV[V, 0], GV[V, 1], GV[V, 2], GSf, GLm);
  MatVec(2, GBk, GIr[1], GIr[2], GIr[3], GSf, GLm);
  SetMacIr(1, Int64(ColR * GIr[1]) * 16, GSf, GLm);
  SetMacIr(2, Int64(ColG * GIr[2]) * 16, GSf, GLm);
  SetMacIr(3, Int64(ColB * GIr[3]) * 16, GSf, GLm);
  PushRgb;
End;

Procedure DoNcd(V : LongInt);
Begin
  MatVec(1, GZero, GV[V, 0], GV[V, 1], GV[V, 2], GSf, GLm);
  MatVec(2, GBk, GIr[1], GIr[2], GIr[3], GSf, GLm);
  Interp(Int64(ColR * GIr[1]) * 16, Int64(ColG * GIr[2]) * 16, Int64(ColB * GIr[3]) * 16);
  PushRgb;
End;

Procedure DoDpcs(C : LongInt);
Begin
  Interp(Int64(C And $FF) * 65536, Int64((C Shr 8) And $FF) * 65536, Int64((C Shr 16) And $FF) * 65536);
  PushRgb;
End;

Procedure DoMvmva;
Var Mx, Vv, Cv, I, V0, V1, V2, R : LongInt; S : Int64;
Begin
  Mx := (Op Shr 17) And 3; Vv := (Op Shr 15) And 3; Cv := (Op Shr 13) And 3;
  If Vv = 3 Then Begin V0 := GIr[1]; V1 := GIr[2]; V2 := GIr[3]; End
  Else Begin V0 := GV[Vv, 0]; V1 := GV[Vv, 1]; V2 := GV[Vv, 2]; End;
  If Mx = 3 Then
  Begin
    R := (GRgbc And $FF) Shl 4;
    GMat[3, 0, 0] := -R; GMat[3, 0, 1] := R; GMat[3, 0, 2] := GIr[0];
    GMat[3, 1, 0] := GMat[0, 0, 2]; GMat[3, 1, 1] := GMat[0, 0, 2]; GMat[3, 1, 2] := GMat[0, 0, 2];
    GMat[3, 2, 0] := GMat[0, 1, 1]; GMat[3, 2, 1] := GMat[0, 1, 1]; GMat[3, 2, 2] := GMat[0, 1, 1];
  End;
  Case Cv Of
    0 : MatVec(Mx, GTr, V0, V1, V2, GSf, GLm);
    1 : MatVec(Mx, GBk, V0, V1, V2, GSf, GLm);
    2 :
      For I := 0 To 2 Do
      Begin
        { couleur lointaine : la premiere etape ne compte que pour les
          drapeaux (defaut du materiel) }
        S := MacSx(I + 1, Int64(GFc[I]) * 4096 + Int64(GMat[Mx, I, 0]) * V0);
        SetIr(I + 1, LongInt(Sar64(S, GSf)), 0);
        S := MacSx(I + 1, Int64(GMat[Mx, I, 1]) * V1) + Int64(GMat[Mx, I, 2]) * V2;
        SetMacIr(I + 1, S, GSf, GLm);
      End;
  Else
    MatVec(Mx, GZero, V0, V1, V2, GSf, GLm);
  End;
End;

Procedure GteCmd(C : LongInt);
Var Sv, I : LongInt; X : Int64;
Begin
  Sv := Op;
  Op := C;
  GFlag := 0;
  If (C And $80000) <> 0 Then GSf := 12 Else GSf := 0;
  If (C And $400) <> 0 Then GLm := 1 Else GLm := 0;
  Case C And 63 Of
    $01 : Rtp(0, 1);
    $30 : Begin Rtp(0, 0); Rtp(1, 0); Rtp(2, 1); End;
    $06 :
      Begin
        X := Int64(GSx[0]) * GSy[1] + Int64(GSx[1]) * GSy[2] + Int64(GSx[2]) * GSy[0] -
             Int64(GSx[0]) * GSy[2] - Int64(GSx[1]) * GSy[0] - Int64(GSx[2]) * GSy[1];
        Mac0Chk(X);
        GMac[0] := LongInt(X);
      End;
    $0C :
      Begin
        { les trois produits utilisent les anciennes valeurs de IR1..IR3 }
        X := Int64(GIr[2]) * GMat[0, 0, 0] - Int64(GIr[1]) * GMat[0, 1, 1];
        I := GIr[1];
        SetMacIr(1, Int64(GIr[3]) * GMat[0, 1, 1] - Int64(GIr[2]) * GMat[0, 2, 2], GSf, GLm);
        SetMacIr(2, Int64(I) * GMat[0, 2, 2] - Int64(GIr[3]) * GMat[0, 0, 0], GSf, GLm);
        SetMacIr(3, X, GSf, GLm);
      End;
    $10 : DoDpcs(GRgbc);
    $11 :
      Begin
        Interp(Int64(GIr[1]) * 4096, Int64(GIr[2]) * 4096, Int64(GIr[3]) * 4096);
        PushRgb;
      End;
    $12 : DoMvmva;
    $13 : DoNcd(0);
    $14 :
      Begin
        MatVec(2, GBk, GIr[1], GIr[2], GIr[3], GSf, GLm);
        Interp(Int64(ColR * GIr[1]) * 16, Int64(ColG * GIr[2]) * 16, Int64(ColB * GIr[3]) * 16);
        PushRgb;
      End;
    $16 : Begin DoNcd(0); DoNcd(1); DoNcd(2); End;
    $1B : DoNcc(0);
    $1C :
      Begin
        MatVec(2, GBk, GIr[1], GIr[2], GIr[3], GSf, GLm);
        SetMacIr(1, Int64(ColR * GIr[1]) * 16, GSf, GLm);
        SetMacIr(2, Int64(ColG * GIr[2]) * 16, GSf, GLm);
        SetMacIr(3, Int64(ColB * GIr[3]) * 16, GSf, GLm);
        PushRgb;
      End;
    $1E : DoNcs(0);
    $20 : Begin DoNcs(0); DoNcs(1); DoNcs(2); End;
    $28 :
      For I := 1 To 3 Do SetMacIr(I, Int64(GIr[I]) * GIr[I], GSf, GLm);
    $29 :
      Begin
        Interp(Int64(ColR * GIr[1]) * 16, Int64(ColG * GIr[2]) * 16, Int64(ColB * GIr[3]) * 16);
        PushRgb;
      End;
    $2A : For I := 0 To 2 Do DoDpcs(GRgb[0]);
    $2D :
      Begin
        X := Int64(GZsf3) * (GSz[1] + GSz[2] + GSz[3]);
        Mac0Chk(X);
        GMac[0] := LongInt(X);
        X := Sar64(X, 12);
        If (X < 0) Or (X > $FFFF) Then
        Begin
          GFlag := GFlag Or $40000;
          If X < 0 Then X := 0 Else X := $FFFF;
        End;
        GOtz := LongInt(X);
      End;
    $2E :
      Begin
        X := Int64(GZsf4) * (GSz[0] + GSz[1] + GSz[2] + GSz[3]);
        Mac0Chk(X);
        GMac[0] := LongInt(X);
        X := Sar64(X, 12);
        If (X < 0) Or (X > $FFFF) Then
        Begin
          GFlag := GFlag Or $40000;
          If X < 0 Then X := 0 Else X := $FFFF;
        End;
        GOtz := LongInt(X);
      End;
    $3D :
      Begin
        For I := 1 To 3 Do SetMacIr(I, Int64(GIr[I]) * GIr[0], GSf, GLm);
        PushRgb;
      End;
    $3E :
      Begin
        For I := 1 To 3 Do SetMacIr(I, Int64(GIr[I]) * GIr[0] + MacSx(I, Int64(GMac[I]) Shl GSf), GSf, GLm);
        PushRgb;
      End;
    $3F : Begin DoNcc(0); DoNcc(1); DoNcc(2); End;
  End;
  If (GFlag And $7F87E000) <> 0 Then GFlag := GFlag Or LongInt($80000000);
  Op := Sv;
End;

Function Pk(A, B : LongInt) : LongInt;
Begin
  Pk := (A And $FFFF) Or (B Shl 16);
End;

Function GteRd(R : LongInt) : LongInt;
Var V, I : LongInt;
Begin
  V := 0;
  Case R Of
    0 : V := Pk(GV[0, 0], GV[0, 1]);
    1 : V := GV[0, 2];
    2 : V := Pk(GV[1, 0], GV[1, 1]);
    3 : V := GV[1, 2];
    4 : V := Pk(GV[2, 0], GV[2, 1]);
    5 : V := GV[2, 2];
    6 : V := GRgbc;
    7 : V := GOtz;
    8 : V := GIr[0];
    9 : V := GIr[1];
    10 : V := GIr[2];
    11 : V := GIr[3];
    12 : V := Pk(GSx[0], GSy[0]);
    13 : V := Pk(GSx[1], GSy[1]);
    14, 15 : V := Pk(GSx[2], GSy[2]);
    16 : V := GSz[0];
    17 : V := GSz[1];
    18 : V := GSz[2];
    19 : V := GSz[3];
    20 : V := GRgb[0];
    21 : V := GRgb[1];
    22 : V := GRgb[2];
    23 : V := GRes1;
    24 : V := GMac[0];
    25 : V := GMac[1];
    26 : V := GMac[2];
    27 : V := GMac[3];
    28, 29 :
      For I := 1 To 3 Do V := V Or (Sat(Sar(GIr[I], 7), 0, 31) Shl ((I - 1) * 5));
    30 : V := GLzcs;
    31 : V := GLzcr;
    32 : V := Pk(GMat[0, 0, 0], GMat[0, 0, 1]);
    33 : V := Pk(GMat[0, 0, 2], GMat[0, 1, 0]);
    34 : V := Pk(GMat[0, 1, 1], GMat[0, 1, 2]);
    35 : V := Pk(GMat[0, 2, 0], GMat[0, 2, 1]);
    36 : V := GMat[0, 2, 2];
    37 : V := GTr[0];
    38 : V := GTr[1];
    39 : V := GTr[2];
    40 : V := Pk(GMat[1, 0, 0], GMat[1, 0, 1]);
    41 : V := Pk(GMat[1, 0, 2], GMat[1, 1, 0]);
    42 : V := Pk(GMat[1, 1, 1], GMat[1, 1, 2]);
    43 : V := Pk(GMat[1, 2, 0], GMat[1, 2, 1]);
    44 : V := GMat[1, 2, 2];
    45 : V := GBk[0];
    46 : V := GBk[1];
    47 : V := GBk[2];
    48 : V := Pk(GMat[2, 0, 0], GMat[2, 0, 1]);
    49 : V := Pk(GMat[2, 0, 2], GMat[2, 1, 0]);
    50 : V := Pk(GMat[2, 1, 1], GMat[2, 1, 2]);
    51 : V := Pk(GMat[2, 2, 0], GMat[2, 2, 1]);
    52 : V := GMat[2, 2, 2];
    53 : V := GFc[0];
    54 : V := GFc[1];
    55 : V := GFc[2];
    56 : V := GOfx;
    57 : V := GOfy;
    58 : V := Sx16(GH);                { lu avec extension du signe (defaut du materiel) }
    59 : V := GDqa;
    60 : V := GDqb;
    61 : V := GZsf3;
    62 : V := GZsf4;
    63 : V := GFlag;
  End;
  GteRd := V;
End;

Procedure SetPair(Mx, I, J, V : LongInt);
Begin
  GMat[Mx, I Div 3, I Mod 3] := Sx16(V);
  GMat[Mx, J Div 3, J Mod 3] := Sx16(V Shr 16);
End;

Procedure GteWr(R, V : LongInt);
Var N, T : LongInt;
Begin
  Case R Of
    0 : Begin GV[0, 0] := Sx16(V); GV[0, 1] := Sx16(V Shr 16); End;
    1 : GV[0, 2] := Sx16(V);
    2 : Begin GV[1, 0] := Sx16(V); GV[1, 1] := Sx16(V Shr 16); End;
    3 : GV[1, 2] := Sx16(V);
    4 : Begin GV[2, 0] := Sx16(V); GV[2, 1] := Sx16(V Shr 16); End;
    5 : GV[2, 2] := Sx16(V);
    6 : GRgbc := V;
    7 : GOtz := V And $FFFF;
    8 : GIr[0] := Sx16(V);
    9 : GIr[1] := Sx16(V);
    10 : GIr[2] := Sx16(V);
    11 : GIr[3] := Sx16(V);
    12 : Begin GSx[0] := Sx16(V); GSy[0] := Sx16(V Shr 16); End;
    13 : Begin GSx[1] := Sx16(V); GSy[1] := Sx16(V Shr 16); End;
    14 : Begin GSx[2] := Sx16(V); GSy[2] := Sx16(V Shr 16); End;
    15 :
      Begin
        GSx[0] := GSx[1]; GSy[0] := GSy[1];
        GSx[1] := GSx[2]; GSy[1] := GSy[2];
        GSx[2] := Sx16(V); GSy[2] := Sx16(V Shr 16);
      End;
    16 : GSz[0] := V And $FFFF;
    17 : GSz[1] := V And $FFFF;
    18 : GSz[2] := V And $FFFF;
    19 : GSz[3] := V And $FFFF;
    20 : GRgb[0] := V;
    21 : GRgb[1] := V;
    22 : GRgb[2] := V;
    23 : GRes1 := V;
    24 : GMac[0] := V;
    25 : GMac[1] := V;
    26 : GMac[2] := V;
    27 : GMac[3] := V;
    28 :
      Begin
        GIr[1] := (V And $1F) Shl 7;
        GIr[2] := ((V Shr 5) And $1F) Shl 7;
        GIr[3] := ((V Shr 10) And $1F) Shl 7;
      End;
    29 : ;
    30 :
      Begin
        GLzcs := V;
        N := 0;
        If V < 0 Then T := Not V Else T := V;
        While (N < 32) And ((T And LongInt($80000000)) = 0) Do
        Begin
          Inc(N);
          T := T Shl 1;
        End;
        GLzcr := N;
      End;
    31 : ;
    32 : SetPair(0, 0, 1, V);
    33 : SetPair(0, 2, 3, V);
    34 : SetPair(0, 4, 5, V);
    35 : SetPair(0, 6, 7, V);
    36 : GMat[0, 2, 2] := Sx16(V);
    37 : GTr[0] := V;
    38 : GTr[1] := V;
    39 : GTr[2] := V;
    40 : SetPair(1, 0, 1, V);
    41 : SetPair(1, 2, 3, V);
    42 : SetPair(1, 4, 5, V);
    43 : SetPair(1, 6, 7, V);
    44 : GMat[1, 2, 2] := Sx16(V);
    45 : GBk[0] := V;
    46 : GBk[1] := V;
    47 : GBk[2] := V;
    48 : SetPair(2, 0, 1, V);
    49 : SetPair(2, 2, 3, V);
    50 : SetPair(2, 4, 5, V);
    51 : SetPair(2, 6, 7, V);
    52 : GMat[2, 2, 2] := Sx16(V);
    53 : GFc[0] := V;
    54 : GFc[1] := V;
    55 : GFc[2] := V;
    56 : GOfx := V;
    57 : GOfy := V;
    58 : GH := V And $FFFF;
    59 : GDqa := Sx16(V);
    60 : GDqb := V;
    61 : GZsf3 := Sx16(V);
    62 : GZsf4 := Sx16(V);
    63 :
      Begin
        GFlag := V And $7FFFF000;
        If (GFlag And $7F87E000) <> 0 Then GFlag := GFlag Or LongInt($80000000);
      End;
  End;
End;

{ ==================================================================== }
{ GPU : VRAM de 1024 x 512 points de 15 bits, commandes GP0 et GP1,     }
{ rasteriseur logiciel en entiers (meme regle de remplissage et memes  }
{ pas d'interpolation que le materiel), tramage, transparence, masque  }
{ ==================================================================== }

Const
  DitherT : Array[0..15] Of LongInt = (-4, 0, -3, 1, 2, -2, 3, -1, -3, 1, -4, 0, 3, -1, 2, -2);

Var
  Fp32, Fp31 : Int64;                 { 2^32 et 2^31 (calcules : grands litteraux evites) }
  DitherLut : Array[0..16 * 512 - 1] Of Byte;  { [(y and 3)*4 + (x and 3)][valeur 0-511] -> 0-31 }
  GStat : LongInt;                     { GPUSTAT (bits gardes) }
  GTexPage, GTexWin : LongInt;         { E1, E2 }
  ClipX0, ClipY0, ClipX1, ClipY1, OffX, OffY : LongInt;
  MaskSet, MaskChk : LongInt;
  TexFlipX, TexFlipY : Boolean;
  TwAndX, TwAddX, TwAndY, TwAddY : LongInt;
  DispX, DispY, DispX1, DispX2, DispY1, DispY2, DispMode : LongInt;
  DispOff : Boolean;
  DmaDir : LongInt;
  GpuRead : LongInt;
  GIrq : Boolean;
  { file des commandes GP0 }
  GBuf : Array[0..15] Of LongInt;
  GN, GNeed : LongInt;
  GPoly : Boolean;                     { ligne brisee en cours }
  { transferts CPU -> VRAM et VRAM -> CPU }
  WrX, WrY, WrWd, WrH, WrI, WrN : LongInt;
  WrOn : Boolean;
  RdX, RdY, RdW, RdH, RdI, RdN : LongInt;
  RdOn : Boolean;
  GOddLine : Boolean;
  GField : Boolean;
  { etat du dessin en cours }
  PBlend : LongInt;                    { -1 : opaque ; 0 a 3 : mode de transparence }
  PTexMode, PClutX, PClutY, PPageX, PPageY : LongInt;
  PDither, PRaw, PTex, PGour : Boolean;
  PixCount : LongInt;

Procedure GpuInitLut;
Var Y, X, V, T : LongInt;
Begin
  Fp32 := 65536; Fp32 := Fp32 * 65536; Fp31 := Fp32 Div 2;
  For Y := 0 To 3 Do
    For X := 0 To 3 Do
      For V := 0 To 511 Do
      Begin
        T := Sar(V + DitherT[Y * 4 + X], 3);
        If T < 0 Then T := 0;
        If T > 31 Then T := 31;
        DitherLut[(Y * 4 + X) * 512 + V] := T;
      End;
End;

Procedure GpuTexWin;
Var Mx, My, Ox, Oy : LongInt;
Begin
  Mx := GTexWin And 31; My := (GTexWin Shr 5) And 31;
  Ox := (GTexWin Shr 10) And 31; Oy := (GTexWin Shr 15) And 31;
  TwAndX := (Not (Mx * 8)) And $FF; TwAddX := (Ox And Mx) * 8;
  TwAndY := (Not (My * 8)) And $FF; TwAddY := (Oy And My) * 8;
End;

Procedure GpuSetPage(V : LongInt);
Begin
  GTexPage := V And $3FFF;
  GStat := (GStat And Not $87FF) Or (V And $7FF) Or ((V And $800) Shl 4);
End;

Procedure GpuReset;
Begin
  GStat := $14802000;
  GTexPage := 0; GTexWin := 0; GpuTexWin;
  ClipX0 := 0; ClipY0 := 0; ClipX1 := 0; ClipY1 := 0; OffX := 0; OffY := 0;
  MaskSet := 0; MaskChk := 0; TexFlipX := False; TexFlipY := False;
  DispX := 0; DispY := 0; DispX1 := $200; DispX2 := $200 + 256 * 10; DispY1 := $10; DispY2 := $10 + 240;
  DispMode := 0; DispOff := True; DmaDir := 0; GpuRead := 0; GIrq := False;
  GN := 0; GNeed := 0; GPoly := False; WrOn := False; RdOn := False;
End;

Function GpuStat : LongInt;
Var V : LongInt;
Begin
  V := GStat And $87FF;
  V := V Or ((MaskSet Shr 15) Shl 11) Or (MaskChk Shl 12) Or ((DispMode And $80) Shl 7);
  V := V Or ((DispMode And 1) Shl 17) Or ((DispMode And 2) Shl 17) Or ((DispMode And $40) Shl 10);
  V := V Or ((DispMode And 4) Shl 17) Or ((DispMode And 8) Shl 17) Or ((DispMode And $10) Shl 17);
  V := V Or ((DispMode And $20) Shl 17);
  If DispOff Then V := V Or $800000;
  If GIrq Then V := V Or $1000000;
  V := V Or $1C000000;                 { pret : commande, VRAM vers CPU, DMA }
  V := V Or (DmaDir Shl 29);
  If DmaDir <> 0 Then V := V Or $2000000;
  If GField Then V := V Or $2000;
  If (DispMode And $24) = $24 Then
  Begin
    If GField Then V := V Or LongInt($80000000);
  End
  Else If GOddLine Then V := V Or LongInt($80000000);
  GpuStat := V;
End;

{ --- point avec transparence et masque --- }
Procedure Plot(X, Y, Pix : LongInt; Textured : Boolean);
Var A, Bg, P, S, C : LongInt;
Begin
  A := ((Y And 511) Shl 10) Or (X And 1023);
  Bg := Vram^[A];
  If (MaskChk <> 0) And ((Bg And $8000) <> 0) Then Exit;
  If (PBlend >= 0) And ((Pix And $8000) <> 0) Then
  Begin
    Case PBlend Of
      0 :
        Begin
          Bg := Bg Or $8000;
          P := ((Pix + Bg) - ((Pix Xor Bg) And $0421)) Shr 1;
        End;
      1 :
        Begin
          Bg := Bg And $7FFF;
          S := Pix + Bg;
          C := (S - ((Pix Xor Bg) And $8421)) And $8420;
          P := (S - C) Or (C - (C Shr 5));
        End;
      2 :
        Begin
          Bg := Bg Or $8000;
          Pix := Pix And $7FFF;
          S := Bg - Pix + $108420;
          C := (S - ((Bg Xor Pix) And $108420)) And $108420;
          P := (S - C) And (C - (C Shr 5));
        End;
    Else
      Begin
        Bg := Bg And $7FFF;
        Pix := ((Pix Shr 2) And $1CE7) Or $8000;
        S := Pix + Bg;
        C := (S - ((Pix Xor Bg) And $8421)) And $8420;
        P := (S - C) Or (C - (C Shr 5));
      End;
    End;
    Pix := P And $FFFF;
  End;
  If Not Textured Then Pix := Pix And $7FFF;
  Vram^[A] := Pix Or MaskSet;
End;

{ texel (0 : transparent) }
Function Texel(U, V : LongInt) : LongInt;
Var Ux, Ty, W : LongInt;
Begin
  U := (U And TwAndX) + TwAddX;
  V := (V And TwAndY) + TwAddY;
  Ty := (PPageY + (V And $FF)) And 511;
  Case PTexMode Of
    0 :
      Begin
        Ux := (PPageX + ((U And $FF) Shr 2)) And 1023;
        W := Vram^[(Ty Shl 10) Or Ux];
        W := (W Shr ((U And 3) * 4)) And 15;
        Texel := Vram^[(PClutY Shl 10) Or ((PClutX + W) And 1023)];
      End;
    1 :
      Begin
        Ux := (PPageX + ((U And $FF) Shr 1)) And 1023;
        W := Vram^[(Ty Shl 10) Or Ux];
        W := (W Shr ((U And 1) * 8)) And 255;
        Texel := Vram^[(PClutY Shl 10) Or ((PClutX + W) And 1023)];
      End;
  Else
    Texel := Vram^[(Ty Shl 10) Or ((PPageX + (U And $FF)) And 1023)];
  End;
End;

Function ModTexel(T, R, G, B, Di : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := T And $8000;
  V := V Or DitherLut[Di + (((T And $1F) * R) Shr 4)];
  V := V Or (DitherLut[Di + ((((T Shr 5) And $1F) * G) Shr 4)] Shl 5);
  V := V Or (DitherLut[Di + ((((T Shr 10) And $1F) * B) Shr 4)] Shl 10);
  ModTexel := V;
End;

{ --- triangles --- }
Type
  TVtx = Record
    X, Y, R, G, B, U, V : LongInt;
  End;

Var
  Vt : Array[0..3] Of TVtx;
  DrDx, DrDy, DgDx, DgDy, DbDx, DbDy, DuDx, DuDy, DvDx, DvDy : LongInt;
  IgR, IgG, IgB, IgU, IgV : LongInt;   { valeurs a l'origine (0, 0), 8.24 }

Procedure DrawSpan(Y, Xs, Xb : LongInt);
Var X, R, G, B, U, V, Pix, Di, T, A : LongInt;
Begin
  If Xs < ClipX0 Then Xs := ClipX0;
  If Xb > ClipX1 + 1 Then Xb := ClipX1 + 1;
  If Xs >= Xb Then Exit;
  Inc(PixCount, Xb - Xs);
  R := IgR + Xs * DrDx + Y * DrDy;
  G := IgG + Xs * DgDx + Y * DgDy;
  B := IgB + Xs * DbDx + Y * DbDy;
  U := IgU + Xs * DuDx + Y * DuDy;
  V := IgV + Xs * DvDx + Y * DvDy;
  { cas le plus courant : sans texture, opaque, sans masque }
  If (Not PTex) And (PBlend < 0) And (MaskChk = 0) Then
  Begin
    A := (Y And 511) Shl 10;
    If Not PGour Then
    Begin
      Pix := (((R Shr 27) And 31) Or (((G Shr 27) And 31) Shl 5) Or (((B Shr 27) And 31) Shl 10)) Or MaskSet;
      For X := Xs To Xb - 1 Do Vram^[A Or (X And 1023)] := Pix;
    End
    Else If PDither Then
      For X := Xs To Xb - 1 Do
      Begin
        Di := ((Y And 3) * 4 + (X And 3)) * 512;
        Vram^[A Or (X And 1023)] := DitherLut[Di + (R Shr 24)] Or (DitherLut[Di + (G Shr 24)] Shl 5) Or
                                    (DitherLut[Di + (B Shr 24)] Shl 10) Or MaskSet;
        Inc(R, DrDx); Inc(G, DgDx); Inc(B, DbDx);
      End
    Else
      For X := Xs To Xb - 1 Do
      Begin
        Vram^[A Or (X And 1023)] := ((R Shr 27) And 31) Or (((G Shr 27) And 31) Shl 5) Or (((B Shr 27) And 31) Shl 10) Or MaskSet;
        Inc(R, DrDx); Inc(G, DgDx); Inc(B, DbDx);
      End;
    Exit;
  End;
  For X := Xs To Xb - 1 Do
  Begin
    If PDither Then Di := ((Y And 3) * 4 + (X And 3)) * 512 Else Di := 11 * 512;
    If PTex Then
    Begin
      T := Texel(U Shr 24, V Shr 24);
      If T <> 0 Then
      Begin
        If Not PRaw Then T := ModTexel(T, R Shr 24, G Shr 24, B Shr 24, Di);
        Plot(X, Y, T, True);
      End;
    End
    Else
    Begin
      If PGour And PDither Then
        Pix := $8000 Or DitherLut[Di + (R Shr 24)] Or (DitherLut[Di + (G Shr 24)] Shl 5) Or (DitherLut[Di + (B Shr 24)] Shl 10)
      Else
        Pix := $8000 Or ((R Shr 27) And 31) Or (((G Shr 27) And 31) Shl 5) Or (((B Shr 27) And 31) Shl 10);
      Plot(X, Y, Pix, False);
    End;
    Inc(R, DrDx); Inc(G, DgDx); Inc(B, DbDx); Inc(U, DuDx); Inc(V, DvDx);
  End;
End;

Function XFp(X : LongInt) : Int64;
Begin
  XFp := Int64(X) * Fp32 + (Fp32 - 2048);
End;

Function XFpStep(Dx, Dy : LongInt) : Int64;
Var E : Int64;
Begin
  E := Int64(Dx) * Fp32;
  If E < 0 Then E := E - (Dy - 1);
  If E > 0 Then E := E + (Dy - 1);
  XFpStep := E Div Dy;
End;

Function XInt(X : Int64) : LongInt;
Begin
  XInt := LongInt(X Shr 32);
End;

Procedure SwapV(A, B : LongInt);
Var T : TVtx;
Begin
  T := Vt[A]; Vt[A] := Vt[B]; Vt[B] := T;
End;

Var
  Den : LongInt;

Function CalcIs(Ax, Ay, Bx, By, Cx, Cy : LongInt) : LongInt;
Begin
  CalcIs := (Bx - Ax) * (Cy - By) - (Cx - Bx) * (By - Ay);
End;

Function Grad(N : LongInt) : LongInt;
Begin
  Grad := ((N * 4096) Div Den) Shl 12;
End;

Procedure Tri(I0, I1, I2 : LongInt);
Var
  Cv, Core, Vo, Vp, I, Yi, Yb, K : LongInt;
  BaseC, BaseS, BUs, BLs : Int64;
  Right, Dec : Boolean;
  Yc, Ybd : Array[0..1] Of LongInt;
  Xc, Xs : Array[0..1, 0..1] Of Int64;
  Dm : Array[0..1] Of Boolean;
  Lc, Ls, Rc, Rs : Int64;
  Sv : Array[0..2] Of TVtx;

Begin
  Sv[0] := Vt[I0]; Sv[1] := Vt[I1]; Sv[2] := Vt[I2];
  Vt[0] := Sv[0]; Vt[1] := Sv[1]; Vt[2] := Sv[2];
  { sommet "coeur" (le plus a gauche) et tri par y }
  If Vt[1].X <= Vt[0].X Then
  Begin
    If Vt[2].X <= Vt[1].X Then Cv := 4 Else Cv := 2;
  End
  Else If Vt[2].X < Vt[0].X Then Cv := 4
  Else Cv := 1;
  If Vt[2].Y < Vt[1].Y Then
  Begin
    SwapV(2, 1);
    Cv := ((Cv Shr 1) And 2) Or ((Cv Shl 1) And 4) Or (Cv And 1);
  End;
  If Vt[1].Y < Vt[0].Y Then
  Begin
    SwapV(1, 0);
    Cv := ((Cv Shr 1) And 1) Or ((Cv Shl 1) And 2) Or (Cv And 4);
  End;
  If Vt[2].Y < Vt[1].Y Then
  Begin
    SwapV(2, 1);
    Cv := ((Cv Shr 1) And 2) Or ((Cv Shl 1) And 4) Or (Cv And 1);
  End;
  Core := Cv Shr 1;
  If Vt[0].Y = Vt[2].Y Then Exit;
  If Vt[2].Y - Vt[0].Y >= 512 Then Exit;
  If (Abs(Vt[2].X - Vt[0].X) >= 1024) Or (Abs(Vt[2].X - Vt[1].X) >= 1024) Or (Abs(Vt[1].X - Vt[0].X) >= 1024) Then Exit;
  Den := CalcIs(Vt[0].X, Vt[0].Y, Vt[1].X, Vt[1].Y, Vt[2].X, Vt[2].Y);
  If Den = 0 Then Exit;
  DrDx := 0; DrDy := 0; DgDx := 0; DgDy := 0; DbDx := 0; DbDy := 0;
  DuDx := 0; DuDy := 0; DvDx := 0; DvDy := 0;
  If PGour Then
  Begin
    DrDx := Grad(CalcIs(Vt[0].R, Vt[0].Y, Vt[1].R, Vt[1].Y, Vt[2].R, Vt[2].Y));
    DrDy := Grad(CalcIs(Vt[0].X, Vt[0].R, Vt[1].X, Vt[1].R, Vt[2].X, Vt[2].R));
    DgDx := Grad(CalcIs(Vt[0].G, Vt[0].Y, Vt[1].G, Vt[1].Y, Vt[2].G, Vt[2].Y));
    DgDy := Grad(CalcIs(Vt[0].X, Vt[0].G, Vt[1].X, Vt[1].G, Vt[2].X, Vt[2].G));
    DbDx := Grad(CalcIs(Vt[0].B, Vt[0].Y, Vt[1].B, Vt[1].Y, Vt[2].B, Vt[2].Y));
    DbDy := Grad(CalcIs(Vt[0].X, Vt[0].B, Vt[1].X, Vt[1].B, Vt[2].X, Vt[2].B));
  End;
  If PTex Then
  Begin
    DuDx := Grad(CalcIs(Vt[0].U, Vt[0].Y, Vt[1].U, Vt[1].Y, Vt[2].U, Vt[2].Y));
    DuDy := Grad(CalcIs(Vt[0].X, Vt[0].U, Vt[1].X, Vt[1].U, Vt[2].X, Vt[2].U));
    DvDx := Grad(CalcIs(Vt[0].V, Vt[0].Y, Vt[1].V, Vt[1].Y, Vt[2].V, Vt[2].Y));
    DvDy := Grad(CalcIs(Vt[0].X, Vt[0].V, Vt[1].X, Vt[1].V, Vt[2].X, Vt[2].V));
  End;
  BaseC := XFp(Vt[0].X);
  BaseS := XFpStep(Vt[2].X - Vt[0].X, Vt[2].Y - Vt[0].Y);
  If Vt[1].Y = Vt[0].Y Then
  Begin
    BUs := 0;
    Right := Vt[1].X > Vt[0].X;
  End
  Else
  Begin
    BUs := XFpStep(Vt[1].X - Vt[0].X, Vt[1].Y - Vt[0].Y);
    Right := BUs > BaseS;
  End;
  If Vt[2].Y = Vt[1].Y Then BLs := 0 Else BLs := XFpStep(Vt[2].X - Vt[1].X, Vt[2].Y - Vt[1].Y);
  { valeurs au sommet coeur, ramenees a l'origine }
  IgR := ((Vt[Core].R Shl 12) + $800) Shl 12;
  IgG := ((Vt[Core].G Shl 12) + $800) Shl 12;
  IgB := ((Vt[Core].B Shl 12) + $800) Shl 12;
  IgU := ((Vt[Core].U Shl 12) + $800) Shl 12;
  IgV := ((Vt[Core].V Shl 12) + $800) Shl 12;
  IgR := IgR - Vt[Core].X * DrDx - Vt[Core].Y * DrDy;
  IgG := IgG - Vt[Core].X * DgDx - Vt[Core].Y * DgDy;
  IgB := IgB - Vt[Core].X * DbDx - Vt[Core].Y * DbDy;
  IgU := IgU - Vt[Core].X * DuDx - Vt[Core].Y * DuDy;
  IgV := IgV - Vt[Core].X * DvDx - Vt[Core].Y * DvDy;
  Vo := 0; Vp := 0;
  If Core <> 0 Then Vo := 1;
  If Core = 2 Then Vp := 3;
  K := Ord(Right);
  I := Vo;
  Yc[I] := Vt[0 Xor Vo].Y; Ybd[I] := Vt[1 Xor Vo].Y;
  Xc[I, K] := XFp(Vt[0 Xor Vo].X); Xs[I, K] := BUs;
  Xc[I, 1 - K] := BaseC + Int64(Vt[Vo].Y - Vt[0].Y) * BaseS; Xs[I, 1 - K] := BaseS;
  Dm[I] := Vo <> 0;
  I := Vo Xor 1;
  Yc[I] := Vt[1 Xor Vp].Y; Ybd[I] := Vt[2 Xor Vp].Y;
  Xc[I, K] := XFp(Vt[1 Xor Vp].X); Xs[I, K] := BLs;
  Xc[I, 1 - K] := BaseC + Int64(Vt[1 Xor Vp].Y - Vt[0].Y) * BaseS; Xs[I, 1 - K] := BaseS;
  Dm[I] := Vp <> 0;
  For I := 0 To 1 Do
  Begin
    Yi := Yc[I]; Yb := Ybd[I];
    Lc := Xc[I, 0]; Ls := Xs[I, 0]; Rc := Xc[I, 1]; Rs := Xs[I, 1];
    Dec := Dm[I];
    If Dec Then
    Begin
      While Yi > Yb Do
      Begin
        Yi := Yi - 1;
        Lc := Lc - Ls; Rc := Rc - Rs;
        If Sx11(Yi) < ClipY0 Then Break;
        If Sx11(Yi) <= ClipY1 Then DrawSpan(Yi, XInt(Lc), XInt(Rc));
      End;
    End
    Else
    Begin
      While Yi < Yb Do
      Begin
        If Sx11(Yi) > ClipY1 Then Break;
        If Sx11(Yi) >= ClipY0 Then DrawSpan(Yi, XInt(Lc), XInt(Rc));
        Yi := Yi + 1;
        Lc := Lc + Ls; Rc := Rc + Rs;
      End;
    End;
  End;
End;

{ --- reglages du dessin pour une commande --- }
Procedure PrimSetup(Cmd : LongInt; Tex : Boolean; ClutW, PageW : LongInt);
Var Pg : LongInt;
Begin
  PTex := Tex And ((GTexPage And $800) = 0);
  PRaw := (Cmd And 1) <> 0;
  If (Cmd And 2) <> 0 Then PBlend := (GTexPage Shr 5) And 3 Else PBlend := -1;
  If Tex Then
  Begin
    Pg := GTexPage;
    If PageW >= 0 Then
    Begin
      Pg := PageW;
      GpuSetPage((GTexPage And Not $9FF) Or (PageW And $9FF));
      If (Cmd And 2) <> 0 Then PBlend := (PageW Shr 5) And 3;
    End;
    PTexMode := (Pg Shr 7) And 3;
    PPageX := (Pg And 15) * 64; PPageY := ((Pg Shr 4) And 1) * 256;
    PClutX := (ClutW And $3F) * 16; PClutY := (ClutW Shr 6) And $1FF;
  End;
End;

Procedure SetVtx(I, Xy, Col, Uv : LongInt);
Begin
  Vt[I].X := Sx11(Sx11(Xy) + OffX);
  Vt[I].Y := Sx11(Sx11(Xy Shr 16) + OffY);
  Vt[I].R := Col And $FF; Vt[I].G := (Col Shr 8) And $FF; Vt[I].B := (Col Shr 16) And $FF;
  Vt[I].U := Uv And $FF; Vt[I].V := (Uv Shr 8) And $FF;
End;

{ les sommets sont tries par Tri : on garde une copie pour le second triangle }
Var
  VSave : Array[0..3] Of TVtx;

Procedure CmdPoly2;
Var Cmd, N, I, P, Col, Clut, Page : LongInt; Gour, Tex : Boolean;
Begin
  Cmd := GBuf[0] Shr 24;
  Gour := (Cmd And $10) <> 0; Tex := (Cmd And 4) <> 0;
  If (Cmd And 8) <> 0 Then N := 4 Else N := 3;
  P := 1; Col := GBuf[0]; Clut := 0; Page := -1;
  For I := 0 To N - 1 Do
  Begin
    If Gour And (I > 0) Then
    Begin
      Col := GBuf[P]; Inc(P);
    End;
    SetVtx(I, GBuf[P], Col, 0);
    Inc(P);
    If Tex Then
    Begin
      Vt[I].U := GBuf[P] And $FF; Vt[I].V := (GBuf[P] Shr 8) And $FF;
      If I = 0 Then Clut := (GBuf[P] Shr 16) And $FFFF;
      If I = 1 Then Page := (GBuf[P] Shr 16) And $FFFF;
      Inc(P);
    End;
  End;
  PrimSetup(Cmd, Tex, Clut, Page);
  PGour := True;
  PDither := ((GTexPage And $200) <> 0) And (Gour Or (Tex And Not PRaw));
  If Tex And PRaw Then
    For I := 0 To N - 1 Do Begin Vt[I].R := 128; Vt[I].G := 128; Vt[I].B := 128; End;
  For I := 0 To N - 1 Do VSave[I] := Vt[I];
  Tri(0, 1, 2);
  If N = 4 Then
  Begin
    For I := 0 To 3 Do Vt[I] := VSave[I];
    Tri(1, 2, 3);
  End;
End;

{ --- lignes --- }
Procedure DrawLine(X0, Y0, C0, X1, Y1, C1 : LongInt; Gour : Boolean);
Var
  Dx, Dy, K, I, X, Y, R, G, B, Dr, Dg, Db, Pix, Di, T : LongInt;
  Cx, Cy, Sx, Sy : Int64;

  Function LDiv(D : LongInt) : Int64;
  Var E : Int64;
  Begin
    E := Int64(D) * Fp32;
    If E < 0 Then E := E - (K - 1);
    If E > 0 Then E := E + (K - 1);
    LDiv := E Div K;
  End;

Begin
  Dx := Abs(X1 - X0); Dy := Abs(Y1 - Y0);
  If Dx > Dy Then K := Dx Else K := Dy;
  If (Dx >= 1024) Or (Dy >= 512) Then Exit;
  If (X0 >= X1) And (K > 0) Then
  Begin
    T := X0; X0 := X1; X1 := T;
    T := Y0; Y0 := Y1; Y1 := T;
    T := C0; C0 := C1; C1 := T;
  End;
  Cx := Int64(X0) * Fp32 + Fp31 - 1024;
  Cy := Int64(Y0) * Fp32 + Fp31;
  If Y1 < Y0 Then Cy := Cy - 1024;
  R := ((C0 And $FF) Shl 12) Or $800; G := (((C0 Shr 8) And $FF) Shl 12) Or $800; B := (((C0 Shr 16) And $FF) Shl 12) Or $800;
  If K > 0 Then
  Begin
    Sx := LDiv(X1 - X0); Sy := LDiv(Y1 - Y0);
    Dr := ((C1 And $FF) - (C0 And $FF)) * 4096 Div K;
    Dg := (((C1 Shr 8) And $FF) - ((C0 Shr 8) And $FF)) * 4096 Div K;
    Db := (((C1 Shr 16) And $FF) - ((C0 Shr 16) And $FF)) * 4096 Div K;
  End
  Else
  Begin
    Sx := 0; Sy := 0; Dr := 0; Dg := 0; Db := 0;
  End;
  If Not Gour Then Begin Dr := 0; Dg := 0; Db := 0; End;
  For I := 0 To K Do
  Begin
    X := LongInt(Cx Shr 32) And 2047;
    Y := LongInt(Cy Shr 32) And 2047;
    If (GTexPage And $200) <> 0 Then
    Begin
      Di := ((Y And 3) * 4 + (X And 3)) * 512;
      Pix := $8000 Or DitherLut[Di + ((R Shr 12) And 255)] Or (DitherLut[Di + ((G Shr 12) And 255)] Shl 5) Or
             (DitherLut[Di + ((B Shr 12) And 255)] Shl 10);
    End
    Else
      Pix := $8000 Or ((R Shr 15) And 31) Or (((G Shr 15) And 31) Shl 5) Or (((B Shr 15) And 31) Shl 10);
    If (X >= ClipX0) And (X <= ClipX1) And (Y >= ClipY0) And (Y <= ClipY1) Then Plot(X, Y, Pix, False);
    Cx := Cx + Sx; Cy := Cy + Sy;
    Inc(R, Dr); Inc(G, Dg); Inc(B, Db);
  End;
End;

Var
  LnX, LnY, LnC : LongInt;             { dernier point d'une ligne brisee }

Procedure LinePoint(Xy, C : LongInt; First : Boolean);
Var X, Y : LongInt;
Begin
  X := Sx11(Sx11(Xy) + OffX); Y := Sx11(Sx11(Xy Shr 16) + OffY);
  If Not First Then DrawLine(LnX, LnY, LnC, X, Y, C, (GBuf[0] And $10000000) <> 0);
  LnX := X; LnY := Y; LnC := C;
End;

Procedure CmdLine;
Var Cmd : LongInt;
Begin
  Cmd := GBuf[0] Shr 24;
  If (Cmd And 2) <> 0 Then PBlend := (GTexPage Shr 5) And 3 Else PBlend := -1;
  If (Cmd And $10) <> 0 Then
  Begin
    LinePoint(GBuf[1], GBuf[0], True);
    LinePoint(GBuf[3], GBuf[2], False);
  End
  Else
  Begin
    LinePoint(GBuf[1], GBuf[0], True);
    LinePoint(GBuf[2], GBuf[0], False);
  End;
End;

{ --- rectangles et sprites --- }
Procedure CmdRect;
Var Cmd, X0, Y0, W, H, P, U0, V0, X, Y, U, V, T, R, G, B, Clut, Xs, Xe, Ys, Ye : LongInt; Tex : Boolean;
Begin
  Cmd := GBuf[0] Shr 24;
  Tex := (Cmd And 4) <> 0;
  X0 := Sx11(Sx11(GBuf[1]) + OffX); Y0 := Sx11(Sx11(GBuf[1] Shr 16) + OffY);
  P := 2; U0 := 0; V0 := 0; Clut := 0;
  If Tex Then
  Begin
    U0 := GBuf[2] And $FF; V0 := (GBuf[2] Shr 8) And $FF; Clut := (GBuf[2] Shr 16) And $FFFF;
    P := 3;
  End;
  Case (Cmd Shr 3) And 3 Of
    0 : Begin W := GBuf[P] And $3FF; H := (GBuf[P] Shr 16) And $1FF; End;
    1 : Begin W := 1; H := 1; End;
    2 : Begin W := 8; H := 8; End;
  Else
    Begin W := 16; H := 16; End;
  End;
  PrimSetup(Cmd, Tex, Clut, -1);
  R := GBuf[0] And $FF; G := (GBuf[0] Shr 8) And $FF; B := (GBuf[0] Shr 16) And $FF;
  Xs := X0; Xe := X0 + W; Ys := Y0; Ye := Y0 + H;
  If Xs < ClipX0 Then Xs := ClipX0;
  If Xe > ClipX1 + 1 Then Xe := ClipX1 + 1;
  If Ys < ClipY0 Then Ys := ClipY0;
  If Ye > ClipY1 + 1 Then Ye := ClipY1 + 1;
  For Y := Ys To Ye - 1 Do
  Begin
    If TexFlipY Then V := (V0 - (Y - Y0)) And $FF Else V := (V0 + (Y - Y0)) And $FF;
    Inc(PixCount, Xe - Xs);
    For X := Xs To Xe - 1 Do
    Begin
      If PTex Then
      Begin
        If TexFlipX Then U := (U0 - (X - X0)) And $FF Else U := (U0 + (X - X0)) And $FF;
        T := Texel(U, V);
        If T <> 0 Then
        Begin
          If Not PRaw Then T := ModTexel(T, R, G, B, 11 * 512);
          Plot(X, Y, T, True);
        End;
      End
      Else Plot(X, Y, $8000 Or (R Shr 3) Or ((G Shr 3) Shl 5) Or ((B Shr 3) Shl 10), False);
    End;
  End;
End;

{ --- copies et remplissage --- }
Procedure CmdFill;
Var X0, Y0, W, H, X, Y, C : LongInt;
Begin
  C := GBuf[0];
  C := ((C And $FF) Shr 3) Or ((((C Shr 8) And $FF) Shr 3) Shl 5) Or ((((C Shr 16) And $FF) Shr 3) Shl 10);
  X0 := GBuf[1] And $3F0; Y0 := (GBuf[1] Shr 16) And $1FF;
  W := ((GBuf[2] And $3FF) + 15) And Not 15; H := (GBuf[2] Shr 16) And $1FF;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do Vram^[(((Y0 + Y) And 511) Shl 10) Or ((X0 + X) And 1023)] := C;
  Inc(PixCount, W * H Div 2);
End;

Procedure CmdCopy;
Var Sx0, Sy0, Dx0, Dy0, W, H, X, Y, V, D : LongInt;
Begin
  Sx0 := GBuf[1] And $3FF; Sy0 := (GBuf[1] Shr 16) And $1FF;
  Dx0 := GBuf[2] And $3FF; Dy0 := (GBuf[2] Shr 16) And $1FF;
  W := ((GBuf[3] - 1) And $3FF) + 1; H := (((GBuf[3] Shr 16) - 1) And $1FF) + 1;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      V := Vram^[(((Sy0 + Y) And 511) Shl 10) Or ((Sx0 + X) And 1023)];
      D := (((Dy0 + Y) And 511) Shl 10) Or ((Dx0 + X) And 1023);
      If (MaskChk = 0) Or ((Vram^[D] And $8000) = 0) Then Vram^[D] := V Or MaskSet;
    End;
  Inc(PixCount, W * H);
End;

Procedure VramPut(V : LongInt);
Var A : LongInt;
Begin
  A := (((WrY + WrI Div WrWd) And 511) Shl 10) Or ((WrX + WrI Mod WrWd) And 1023);
  If (MaskChk = 0) Or ((Vram^[A] And $8000) = 0) Then Vram^[A] := (V And $FFFF) Or MaskSet;
  Inc(WrI);
End;

{ --- commandes GP0 --- }
Function GpuLen(C : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 1;
  Case C Shr 5 Of
    1 :
      Begin
        If (C And 8) <> 0 Then N := 4 Else N := 3;
        If (C And $10) <> 0 Then
        Begin
          If (C And 4) <> 0 Then N := N * 3 Else N := N * 2;
        End
        Else If (C And 4) <> 0 Then N := 1 + N * 2
        Else N := 1 + N;
      End;
    2 : If (C And $10) <> 0 Then N := 4 Else N := 3;
    3 :
      Begin
        N := 2;
        If (C And 4) <> 0 Then Inc(N);
        If ((C Shr 3) And 3) = 0 Then Inc(N);
      End;
    4 : N := 4;
    5, 6 : N := 3;
  Else
    If C = 2 Then N := 3;
  End;
  GpuLen := N;
End;

Procedure GpuExec;
Var C : LongInt;
Begin
  C := (GBuf[0] Shr 24) And $FF;
  Case C Shr 5 Of
    1 : CmdPoly2;
    2 : CmdLine;
    3 : CmdRect;
    4 : CmdCopy;
    5 :
      Begin
        WrX := GBuf[1] And $3FF; WrY := (GBuf[1] Shr 16) And $1FF;
        WrWd := ((GBuf[2] - 1) And $3FF) + 1; WrH := (((GBuf[2] Shr 16) - 1) And $1FF) + 1;
        WrI := 0; WrN := WrWd * WrH;
        WrOn := True;
      End;
    6 :
      Begin
        RdX := GBuf[1] And $3FF; RdY := (GBuf[1] Shr 16) And $1FF;
        RdW := ((GBuf[2] - 1) And $3FF) + 1; RdH := (((GBuf[2] Shr 16) - 1) And $1FF) + 1;
        RdI := 0; RdN := RdW * RdH;
        RdOn := True;
      End;
  Else
    Case C Of
      $02 : CmdFill;
      $1F : Begin GIrq := True; IrqRaise(1); End;
      $E1 :
        Begin
          GpuSetPage(GBuf[0]);
          TexFlipX := (GBuf[0] And $1000) <> 0; TexFlipY := (GBuf[0] And $2000) <> 0;
        End;
      $E2 : Begin GTexWin := GBuf[0] And $FFFFF; GpuTexWin; End;
      $E3 : Begin ClipX0 := GBuf[0] And $3FF; ClipY0 := (GBuf[0] Shr 10) And $1FF; End;
      $E4 : Begin ClipX1 := GBuf[0] And $3FF; ClipY1 := (GBuf[0] Shr 10) And $1FF; End;
      $E5 : Begin OffX := Sx11(GBuf[0]); OffY := Sx11(GBuf[0] Shr 11); End;
      $E6 : Begin MaskSet := (GBuf[0] And 1) Shl 15; MaskChk := (GBuf[0] Shr 1) And 1; End;
    End;
  End;
End;

Procedure Gp0(V : LongInt);
Var C : LongInt;
Begin
  If WrOn Then
  Begin
    VramPut(V);
    If WrI < WrN Then VramPut(V Shr 16);
    If WrI >= WrN Then WrOn := False;
    Exit;
  End;
  If GPoly Then
  Begin
    { ligne brisee : sommets jusqu'au mot 5xxx5xxxh }
    If (V And LongInt($F000F000)) = $50005000 Then
    Begin
      GPoly := False;
      GN := 0;
      Exit;
    End;
    If (GBuf[0] And $10000000) <> 0 Then
    Begin
      If GN = 0 Then
      Begin
        GBuf[1] := V; GN := 1;
      End
      Else
      Begin
        LinePoint(V, GBuf[1], False);
        GN := 0;
      End;
    End
    Else LinePoint(V, GBuf[0], False);
    Exit;
  End;
  If GN = 0 Then
  Begin
    C := (V Shr 24) And $FF;
    GNeed := GpuLen(C);
  End;
  GBuf[GN] := V;
  Inc(GN);
  If GN >= GNeed Then
  Begin
    GN := 0;
    C := (GBuf[0] Shr 24) And $FF;
    If ((C Shr 5) = 2) And ((C And 8) <> 0) Then
    Begin
      { ligne brisee : premier segment puis la suite }
      CmdLine;
      GPoly := True;
      GN := 0;
    End
    Else GpuExec;
  End;
End;

Function GpuReadW : LongInt;
Var V, I, A : LongInt;
Begin
  If RdOn Then
  Begin
    V := 0;
    For I := 0 To 1 Do
      If RdI < RdN Then
      Begin
        A := (((RdY + RdI Div RdW) And 511) Shl 10) Or ((RdX + RdI Mod RdW) And 1023);
        V := V Or (Vram^[A] Shl (16 * I));
        Inc(RdI);
      End;
    If RdI >= RdN Then RdOn := False;
    GpuRead := V;
  End;
  GpuReadW := GpuRead;
End;

Procedure Gp1(V : LongInt);
Begin
  Case (V Shr 24) And $3F Of
    0 : GpuReset;
    1 : Begin GN := 0; GPoly := False; WrOn := False; End;
    2 : GIrq := False;
    3 : DispOff := (V And 1) <> 0;
    4 : DmaDir := V And 3;
    5 : Begin DispX := V And $3FE; DispY := (V Shr 10) And $1FF; End;
    6 : Begin DispX1 := V And $FFF; DispX2 := (V Shr 12) And $FFF; End;
    7 : Begin DispY1 := V And $3FF; DispY2 := (V Shr 10) And $3FF; End;
    8 : DispMode := V And $FF;
    $10..$1F :
      Case V And 7 Of
        2 : GpuRead := GTexWin;
        3 : GpuRead := ClipX0 Or (ClipY0 Shl 10);
        4 : GpuRead := ClipX1 Or (ClipY1 Shl 10);
        5 : GpuRead := (OffX And $7FF) Or ((OffY And $7FF) Shl 11);
        7 : GpuRead := 2;
      End;
  End;
End;

{ largeur et hauteur de l'image affichee }
Function DispWidth : LongInt;
Begin
  If (DispMode And $40) <> 0 Then DispWidth := 368
  Else
    Case DispMode And 3 Of
      0 : DispWidth := 256;
      1 : DispWidth := 320;
      2 : DispWidth := 512;
    Else
      DispWidth := 640;
    End;
End;

Function DispHeight : LongInt;
Var H : LongInt;
Begin
  H := DispY2 - DispY1;
  If PalMode Then
  Begin
    If (H <= 0) Or (H > 288) Then H := 256;
  End
  Else If (H <= 0) Or (H > 240) Then H := 240;
  If (DispMode And $24) = $24 Then H := H * 2;
  DispHeight := H;
End;

{ ==================================================================== }
{ DMA (7 canaux), compteurs (timers 0 a 2), port serie SIO0 :          }
{ manettes et cartes memoire                                            }
{ ==================================================================== }

Procedure CdDmaRead(Addr, Words : LongInt); Forward;
Procedure SpuDma(Addr, Words : LongInt; ToSpu : Boolean); Forward;
Procedure MdecDmaIn(Addr, Words : LongInt); Forward;
Procedure MdecDmaOut(Addr, Words : LongInt); Forward;

Var
  DMadr, DBcr, DChcr : Array[0..7] Of LongInt;
  DPcr, DIcr : LongInt;
  DmaWords : LongInt;                  { mots transferes (statistique) }

Procedure DmaIrqUpd(Ch : LongInt);
Var Old : Boolean;
Begin
  Old := (DIcr And LongInt($80000000)) <> 0;
  If (Ch >= 0) And ((DIcr And ($10000 Shl Ch)) <> 0) Then DIcr := DIcr Or ($1000000 Shl Ch);
  If ((DIcr And $8000) <> 0) Or (((DIcr And $800000) <> 0) And (((DIcr Shr 24) And (DIcr Shr 16) And $7F) <> 0)) Then
    DIcr := DIcr Or LongInt($80000000)
  Else DIcr := DIcr And $7FFFFFFF;
  If (Not Old) And ((DIcr And LongInt($80000000)) <> 0) Then IrqRaise(3);
End;

Procedure DmaGpuList(Addr : LongInt);
Var N, H, I, Guard : LongInt;
Begin
  Guard := 0;
  Addr := Addr And $1FFFFC;
  Repeat
    H := RamL^[Addr Shr 2];
    N := (H Shr 24) And $FF;
    For I := 1 To N Do Gp0(RamL^[((Addr + I * 4) And $1FFFFC) Shr 2]);
    Inc(DmaWords, N + 1);
    If (H And $800000) <> 0 Then Break;
    If (H And $1FFFFC) = Addr Then Break;
    Addr := H And $1FFFFC;
    Inc(Guard);
  Until Guard > 200000;
End;

Procedure DmaRun(Ch : LongInt);
Var Addr, Words, I, Step, Mode, V : LongInt; FromRam : Boolean;
Begin
  Mode := (DChcr[Ch] Shr 9) And 3;
  Addr := DMadr[Ch] And $1FFFFC;
  If (DChcr[Ch] And 2) <> 0 Then Step := -4 Else Step := 4;
  FromRam := (DChcr[Ch] And 1) <> 0;
  If Mode = 0 Then
  Begin
    Words := DBcr[Ch] And $FFFF;
    If Words = 0 Then Words := $10000;
  End
  Else Words := (DBcr[Ch] And $FFFF) * ((DBcr[Ch] Shr 16) And $FFFF);
  Inc(DmaWords, Words);
  Case Ch Of
    0 : MdecDmaIn(Addr, Words);
    1 : MdecDmaOut(Addr, Words);
    2 :
      If Mode = 2 Then DmaGpuList(Addr)
      Else If FromRam Then
        For I := 0 To Words - 1 Do
        Begin
          Gp0(RamL^[(Addr And $1FFFFC) Shr 2]);
          Addr := Addr + Step;
        End
      Else
        For I := 0 To Words - 1 Do
        Begin
          RamL^[(Addr And $1FFFFC) Shr 2] := GpuReadW;
          Addr := Addr + Step;
        End;
    3 : CdDmaRead(Addr, Words);
    4 : SpuDma(Addr, Words, FromRam);
    6 :
      Begin
        For I := 0 To Words - 1 Do
        Begin
          If I = Words - 1 Then V := $FFFFFF Else V := (Addr - 4) And $1FFFFF;
          RamL^[(Addr And $1FFFFC) Shr 2] := V;
          Addr := Addr - 4;
        End;
      End;
  End;
  If Mode = 1 Then
  Begin
    DMadr[Ch] := (DMadr[Ch] + Step * Words) And $FFFFFF;
    DBcr[Ch] := DBcr[Ch] And $FFFF;
  End
  Else If Mode = 2 Then DMadr[Ch] := $FFFFFF;
  DChcr[Ch] := DChcr[Ch] And Not $11000000;
  DmaIrqUpd(Ch);
End;

Procedure DmaWr(A, V : LongInt);
Var Ch, R : LongInt;
Begin
  Ch := (A Shr 4) And 7;
  R := A And $C;
  If Ch = 7 Then
  Begin
    If R = 0 Then DPcr := V
    Else If R = 4 Then
    Begin
      DIcr := (DIcr And LongInt($FF000000)) And Not (V And $7F000000);
      DIcr := DIcr Or (V And $FF803F);
      DmaIrqUpd(-1);
    End;
    Exit;
  End;
  Case R Of
    0 : DMadr[Ch] := V And $FFFFFF;
    4 : DBcr[Ch] := V;
    8 :
      Begin
        If Ch = 6 Then DChcr[Ch] := (V And $51000000) Or 2 Else DChcr[Ch] := V And $71770703;
        If (DChcr[Ch] And $1000000) <> 0 Then
        Begin
          If ((DChcr[Ch] Shr 9) And 3) = 0 Then
          Begin
            If ((DChcr[Ch] And $10000000) <> 0) Or (Ch = 3) Or (Ch = 6) Then DmaRun(Ch);
          End
          Else DmaRun(Ch);
        End;
      End;
  End;
End;

Function DmaRd(A : LongInt) : LongInt;
Var Ch, R : LongInt;
Begin
  Ch := (A Shr 4) And 7;
  R := A And $C;
  If Ch = 7 Then
  Begin
    If R = 0 Then DmaRd := DPcr Else If R = 4 Then DmaRd := DIcr Else DmaRd := 0;
    Exit;
  End;
  Case R Of
    0 : DmaRd := DMadr[Ch];
    4 : DmaRd := DBcr[Ch];
    8 : DmaRd := DChcr[Ch];
  Else
    DmaRd := 0;
  End;
End;

Procedure DmaReset;
Var I : LongInt;
Begin
  For I := 0 To 7 Do Begin DMadr[I] := 0; DBcr[I] := 0; DChcr[I] := 0; End;
  DPcr := $07654321; DIcr := 0;
End;

{ ---------------------------------------------------------------- }
{ Compteurs                                                         }
{ ---------------------------------------------------------------- }

Var
  TCnt, TMode, TTgt : Array[0..2] Of LongInt;
  TLast : Array[0..2] Of LongInt;      { cycle de la derniere mise a jour }
  TFrac : Array[0..2] Of LongInt;      { reste (horloge des points, /8) }
  TIrqDone : Array[0..2] Of Boolean;   { interruption unique deja donnee }
  TPaused : Array[0..2] Of Boolean;

Procedure TmrIrq(I : LongInt);
Begin
  If (TMode[I] And $40) = 0 Then
  Begin
    If TIrqDone[I] Then Exit;
    TIrqDone[I] := True;
  End;
  If (TMode[I] And $80) <> 0 Then TMode[I] := TMode[I] Xor $400
  Else TMode[I] := TMode[I] And Not $400;
  If (TMode[I] And $400) = 0 Then IrqRaise(4 + I);
  If (TMode[I] And $80) = 0 Then TMode[I] := TMode[I] Or $400;
End;

{ avance le compteur I de N tops }
Procedure TmrAdd(I, N : LongInt);
Var T, C, Lim : LongInt;
Begin
  If N <= 0 Then Exit;
  T := TTgt[I]; If T = 0 Then T := $10000;
  C := TCnt[I];
  While N > 0 Do
  Begin
    If ((TMode[I] And 8) <> 0) And (C < T) Then Lim := T Else If C < $FFFF Then Lim := $FFFF Else Lim := $10000;
    If (TMode[I] And 8) = 0 Then Lim := $10000;
    If ((TMode[I] And 8) <> 0) Then
    Begin
      If C + N < T Then Begin C := C + N; N := 0; End
      Else
      Begin
        N := N - (T - C);
        C := 0;
        TMode[I] := TMode[I] Or $800;
        If (TMode[I] And $10) <> 0 Then TmrIrq(I);
        If N > T * 4 Then N := N Mod T;
      End;
    End
    Else
    Begin
      If (C < TTgt[I]) And (C + N >= TTgt[I]) Then
      Begin
        TMode[I] := TMode[I] Or $800;
        If (TMode[I] And $10) <> 0 Then TmrIrq(I);
      End;
      If C + N < $10000 Then Begin C := C + N; N := 0; End
      Else
      Begin
        N := N - ($10000 - C);
        C := 0;
        TMode[I] := TMode[I] Or $1000;
        If (TMode[I] And $20) <> 0 Then TmrIrq(I);
        If N > $40000 Then N := N And $FFFF;
      End;
    End;
  End;
  If Lim = 0 Then;
  TCnt[I] := C And $FFFF;
End;

Function DotDiv : LongInt;
Begin
  If (DispMode And $40) <> 0 Then DotDiv := 7
  Else
    Case DispMode And 3 Of
      0 : DotDiv := 10;
      1 : DotDiv := 8;
      2 : DotDiv := 5;
    Else
      DotDiv := 4;
    End;
End;

{ rattrape le compteur I jusqu'au cycle courant }
Procedure TmrSync(I : LongInt);
Var D, Src, N : LongInt;
Begin
  D := Cyc - TLast[I];
  TLast[I] := Cyc;
  If D <= 0 Then Exit;
  If TPaused[I] Then Exit;
  Src := (TMode[I] Shr 8) And 3;
  Case I Of
    0 :
      If (Src And 1) <> 0 Then
      Begin
        N := D * 11 + TFrac[0];
        TFrac[0] := N Mod (7 * DotDiv);
        TmrAdd(0, N Div (7 * DotDiv));
      End
      Else TmrAdd(0, D);
    1 :
      If (Src And 1) = 0 Then TmrAdd(1, D);    { sinon : lignes, voir TmrLine }
    2 :
      If Src >= 2 Then
      Begin
        N := D + TFrac[2];
        TFrac[2] := N And 7;
        TmrAdd(2, N Shr 3);
      End
      Else TmrAdd(2, D);
  End;
End;

Procedure TmrSyncAll;
Begin
  TmrSync(0); TmrSync(1); TmrSync(2);
End;

{ fin d'une ligne (balayage horizontal) }
Procedure TmrLine;
Begin
  TmrSyncAll;
  If ((TMode[1] Shr 8) And 1) <> 0 Then
    If Not TPaused[1] Then TmrAdd(1, 1);
  { compteur 0 synchronise sur le retour de ligne }
  If (TMode[0] And 1) <> 0 Then
    Case (TMode[0] Shr 1) And 3 Of
      1, 2 : TCnt[0] := 0;
      3 : Begin TPaused[0] := False; TMode[0] := TMode[0] And Not 1; End;
    End;
End;

{ debut et fin du retour vertical }
Procedure TmrVBlank(Start : Boolean);
Begin
  TmrSync(1);
  If (TMode[1] And 1) = 0 Then Exit;
  Case (TMode[1] Shr 1) And 3 Of
    0 : TPaused[1] := Start;
    1 : If Start Then TCnt[1] := 0;
    2 : If Start Then Begin TCnt[1] := 0; TPaused[1] := False; End Else TPaused[1] := True;
    3 : If Start Then Begin TPaused[1] := False; TMode[1] := TMode[1] And Not 1; End;
  End;
End;

Procedure TmrWr(A, V : LongInt);
Var I : LongInt;
Begin
  I := (A Shr 4) And 3;
  If I > 2 Then Exit;
  TmrSync(I);
  Case A And $C Of
    0 : TCnt[I] := V And $FFFF;
    4 :
      Begin
        TMode[I] := (V And $3FF) Or $400;
        TCnt[I] := 0;
        TIrqDone[I] := False;
        TFrac[I] := 0;
        TPaused[I] := False;
        If (V And 1) <> 0 Then
        Begin
          If (I = 2) And (((V Shr 1) And 3) In [0, 3]) Then TPaused[2] := True;
          If (I = 0) And (((V Shr 1) And 3) = 3) Then TPaused[0] := True;
          If (I = 1) And (((V Shr 1) And 3) = 3) Then TPaused[1] := True;
        End;
      End;
    8 : TTgt[I] := V And $FFFF;
  End;
End;

Function TmrRd(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := (A Shr 4) And 3;
  TmrRd := 0;
  If I > 2 Then Exit;
  TmrSync(I);
  Case A And $C Of
    0 : TmrRd := TCnt[I];
    4 :
      Begin
        TmrRd := TMode[I];
        TMode[I] := TMode[I] And Not $1800;
      End;
    8 : TmrRd := TTgt[I];
  End;
End;

Procedure TmrReset;
Var I : LongInt;
Begin
  For I := 0 To 2 Do
  Begin
    TCnt[I] := 0; TMode[I] := $400; TTgt[I] := 0; TLast[I] := 0; TFrac[I] := 0;
    TIrqDone[I] := False; TPaused[I] := False;
  End;
End;

{ ---------------------------------------------------------------- }
{ SIO0 : manettes et cartes memoire                                 }
{ ---------------------------------------------------------------- }

Const
  CardSize = 131072;

Var
  PadBtn : Array[0..1] Of LongInt;     { boutons appuyes (bit a 1) }
  PadAx : Array[0..1, 0..3] Of LongInt;{ RX, RY, LX, LY (0 a 255) }
  PadType : Array[0..1] Of LongInt;    { 0 : rien, 1 : numerique, 2 : analogique (DualShock) }
  PadAnalog : Array[0..1] Of Boolean;  { mode analogique en marche }
  PadCfg : Array[0..1] Of Boolean;     { mode configuration }
  PadLock : Array[0..1] Of Boolean;
  CardB : Array[0..1] Of PBytes;
  CardOn : Array[0..1] Of Boolean;
  CardDirty : Array[0..1] Of Boolean;
  CardFlag : Array[0..1] Of LongInt;
  SioCtrl, SioMode, SioBaud, SioStat : LongInt;
  SioRx : LongInt;
  SioRxFull : Boolean;
  SioDev : LongInt;                    { 0 : aucun, 1 : manette, 2 : carte, 3 : sans reponse }
  SioStep : LongInt;
  SioCmd : LongInt;
  SioAck : Boolean;
  SioPend : LongInt;                   { octet recu au prochain evenement }
  SioBuf : Array[0..7] Of LongInt;     { reponse d'une commande de configuration }
  CardSec, CardChk, CardPrev : LongInt;

Procedure CardFormat(N : LongInt);
Var I, F, K, C : LongInt; P : PBytes;
Begin
  P := CardB[N];
  For I := 0 To CardSize - 1 Do P^[I] := 0;
  P^[0] := Ord('M'); P^[1] := Ord('C'); P^[127] := Ord('M') Xor Ord('C');
  For F := 1 To 15 Do
  Begin
    K := F * 128;
    P^[K] := $A0; P^[K + 8] := $FF; P^[K + 9] := $FF;
    C := 0;
    For I := 0 To 126 Do C := C Xor P^[K + I];
    P^[K + 127] := C;
  End;
  For F := 16 To 35 Do
  Begin
    K := F * 128;
    For I := 0 To 3 Do P^[K + I] := $FF;
    P^[K + 8] := $FF; P^[K + 9] := $FF;
    P^[K + 127] := 0;
  End;
  K := 63 * 128;
  P^[K] := Ord('M'); P^[K + 1] := Ord('C'); P^[K + 127] := Ord('M') Xor Ord('C');
  CardFlag[N] := 8;
End;

Function PadWord(N : LongInt) : LongInt;
Begin
  PadWord := (Not PadBtn[N]) And $FFFF;
End;

Function PadId(N : LongInt) : LongInt;
Begin
  If PadCfg[N] Then PadId := $F3
  Else If PadAnalog[N] Then PadId := $73
  Else PadId := $41;
End;

Function PadLen(N : LongInt) : LongInt;
Begin
  If PadCfg[N] Or PadAnalog[N] Then PadLen := 9 Else PadLen := 5;
End;

{ octet suivant de la manette N ; Ack : le peripherique repond }
Function PadByte(N, Tx : LongInt; Var Ack : Boolean) : LongInt;
Var R, I : LongInt;
Begin
  R := $FF;
  Ack := True;
  Case SioStep Of
    1 :
      Begin
        SioCmd := Tx;
        R := PadId(N);
        For I := 0 To 7 Do SioBuf[I] := 0;
        If PadCfg[N] Then
          Case Tx Of
            $45 :
              Begin
                SioBuf[0] := 1; SioBuf[1] := 2; SioBuf[2] := Ord(PadAnalog[N]); SioBuf[3] := 2; SioBuf[4] := 1; SioBuf[5] := 0;
              End;
            $46 : Begin SioBuf[2] := 1; SioBuf[3] := 2; SioBuf[5] := $0A; End;
            $47 : Begin SioBuf[2] := 2; SioBuf[4] := 1; End;
            $4C : SioBuf[3] := 4;
            $4D : For I := 0 To 5 Do SioBuf[I] := $FF;
          End;
      End;
    2 : R := $5A;
  Else
    Begin
      I := SioStep - 3;
      If (Not PadCfg[N]) Or (SioCmd = $42) Or ((SioCmd = $43) And Not PadCfg[N]) Then
      Begin
        Case I Of
          0 : R := PadWord(N) And $FF;
          1 : R := PadWord(N) Shr 8;
          2 : R := PadAx[N, 0];
          3 : R := PadAx[N, 1];
          4 : R := PadAx[N, 2];
          5 : R := PadAx[N, 3];
        End;
        If (SioCmd = $43) And (I = 0) Then
          If PadType[N] = 2 Then PadCfg[N] := Tx = 1;
      End
      Else
      Begin
        If (I >= 0) And (I < 6) Then R := SioBuf[I];
        Case SioCmd Of
          $43 : If I = 0 Then PadCfg[N] := Tx = 1;
          $44 :
            Begin
              If I = 0 Then PadAnalog[N] := Tx = 1;
              If I = 1 Then PadLock[N] := Tx = 3;
            End;
          $46 : If (I = 0) And (Tx = 1) Then Begin SioBuf[2] := 1; SioBuf[3] := 1; SioBuf[4] := 1; SioBuf[5] := $14; End;
          $4C : If (I = 0) And (Tx = 1) Then SioBuf[3] := 7;
        End;
      End;
      { une DualShock passe en mode configuration par 43h meme en numerique }
      If SioStep >= PadLen(N) - 1 Then Ack := False;
      If (SioCmd = $43) And (PadType[N] = 2) And (SioStep >= 4) And Not PadAnalog[N] And Not PadCfg[N] Then Ack := False;
    End;
  End;
  PadByte := R;
End;

Function CardByte(N, Tx : LongInt; Var Ack : Boolean) : LongInt;
Var R, I : LongInt;
Begin
  R := $FF; Ack := True;
  If SioStep = 1 Then
  Begin
    SioCmd := Tx;
    R := CardFlag[N];
    CardPrev := Tx;
    CardByte := R;
    Exit;
  End;
  Case SioCmd Of
    $52 :
      Case SioStep Of
        2 : R := $5A;
        3 : R := $5D;
        4 : Begin R := 0; CardSec := (Tx And 3) Shl 8; End;
        5 : Begin R := CardPrev; CardSec := CardSec Or Tx; End;
        6 : R := $5C;
        7 : R := $5D;
        8 : Begin R := (CardSec Shr 8) And $FF; CardChk := R; End;
        9 : Begin R := CardSec And $FF; CardChk := CardChk Xor R; End;
        10..137 :
          Begin
            R := CardB[N]^[CardSec * 128 + SioStep - 10];
            CardChk := CardChk Xor R;
          End;
        138 : R := CardChk;
        139 : Begin R := $47; Ack := False; End;
      Else
        Ack := False;
      End;
    $57 :
      Case SioStep Of
        2 : R := $5A;
        3 : R := $5D;
        4 : Begin R := 0; CardSec := (Tx And 3) Shl 8; CardChk := Tx; End;
        5 : Begin R := CardPrev; CardSec := CardSec Or Tx; CardChk := CardChk Xor Tx; End;
        6..133 :
          Begin
            R := CardPrev;
            CardB[N]^[CardSec * 128 + SioStep - 6] := Tx;
            CardChk := CardChk Xor Tx;
          End;
        134 : Begin R := CardPrev; If Tx <> CardChk Then CardChk := -1 Else CardChk := 0; End;
        135 : R := $5C;
        136 : R := $5D;
        137 :
          Begin
            If CardChk = 0 Then R := $47 Else R := $4E;
            Ack := False;
            CardFlag[N] := 0;
            CardDirty[N] := True;
          End;
      Else
        Ack := False;
      End;
    $53 :
      Case SioStep Of
        2 : R := $5A;
        3 : R := $5D;
        4 : R := $5C;
        5 : R := $5D;
        6 : R := $04;
        7 : R := $00;
        8 : R := $00;
        9 : Begin R := $80; Ack := False; End;
      Else
        Ack := False;
      End;
  Else
    Begin
      R := $FF; Ack := False;
    End;
  End;
  CardPrev := Tx;
  If I = 0 Then;
  CardByte := R;
End;

Procedure SioTx(V : LongInt);
Var N : LongInt; Ack : Boolean;
Begin
  V := V And $FF;
  N := (SioCtrl Shr 13) And 1;
  Ack := False;
  If (SioCtrl And 2) = 0 Then
  Begin
    SioPend := $FF;
  End
  Else
  Begin
    If SioStep = 0 Then
    Begin
      SioDev := 3;
      If (V = 1) And (PadType[N] <> 0) Then SioDev := 1
      Else If (V = $81) And CardOn[N] Then SioDev := 2;
      SioPend := $FF;
      Ack := SioDev <> 3;
    End
    Else If SioDev = 1 Then SioPend := PadByte(N, V, Ack)
    Else If SioDev = 2 Then SioPend := CardByte(N, V, Ack)
    Else SioPend := $FF;
    Inc(SioStep);
  End;
  SioAck := Ack;
  SioStat := SioStat And Not 5;        { emission en cours }
  EvtSet(SioEvt, Cyc + 1100);
End;

Procedure SioEvent;
Begin
  SioEvt := Never;
  SioRx := SioPend;
  SioRxFull := True;
  SioStat := SioStat Or 5;
  If SioAck Then
  Begin
    SioStat := SioStat Or $80;
    If (SioCtrl And $1000) <> 0 Then
    Begin
      SioStat := SioStat Or $200;
      IrqRaise(7);
    End;
  End
  Else
  Begin
    SioStat := SioStat And Not $80;
    SioStep := 0;
    SioDev := 0;
  End;
End;

Function SioRd(A, W : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Case A And $F Of
    0 :
      Begin
        If SioRxFull Then V := SioRx Else V := $FF;
        SioRxFull := False;
        If W > 1 Then V := V Or LongInt($FFFFFF00);
      End;
    4 :
      Begin
        V := SioStat Or Ord(SioRxFull) * 2;
        SioStat := SioStat And Not $80;
      End;
    8 : V := SioMode;
    $A : V := SioCtrl;
    $E : V := SioBaud;
  End;
  SioRd := V;
End;

Procedure SioWr(A, V, W : LongInt);
Begin
  Case A And $F Of
    0 : SioTx(V);
    8 : SioMode := V And $FFFF;
    $A :
      Begin
        SioCtrl := V And $FFFF;
        If (V And $40) <> 0 Then
        Begin
          SioCtrl := 0; SioStat := 5; SioStep := 0; SioDev := 0; SioRxFull := False;
        End;
        If (V And $10) <> 0 Then SioStat := SioStat And Not $200;
        If (V And 2) = 0 Then
        Begin
          SioStep := 0; SioDev := 0;
        End;
      End;
    $E : SioBaud := V And $FFFF;
  End;
End;

Procedure SioReset;
Var I : LongInt;
Begin
  SioCtrl := 0; SioMode := 0; SioBaud := $88; SioStat := 5; SioRxFull := False;
  SioStep := 0; SioDev := 0; SioEvt := Never;
  For I := 0 To 1 Do
  Begin
    PadCfg[I] := False;
    If Not PadLock[I] Then PadAnalog[I] := False;
  End;
End;

{ ==================================================================== }
{ Disque : images .CUE/.BIN (plusieurs pistes et fichiers), .ISO,     }
{ lecteur reel (commandes MMC par KrnDiskCtl 24)                      }
{ ==================================================================== }

{$IFDEF OS2PC}
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
{$ENDIF}

Const
  MaxTrk = 99;
  MaxDf = 16;
  ReadAhead = 16;                      { secteurs lus d'un coup sur un lecteur reel }

Type
  TSector = Array[0..2351] Of Byte;

Var
  DiscKind : LongInt;                  { 0 : aucun, 1 : fichier image, 2 : lecteur reel }
  DiscName : String;
  DiscF : Array[0..MaxDf - 1] Of File;
  DiscFOpen : Array[0..MaxDf - 1] Of Boolean;
  DiscFSecs : Array[0..MaxDf - 1] Of LongInt;
  DiscFn : LongInt;
  TrkN : LongInt;
  TrkLba : Array[1..MaxTrk] Of LongInt;   { debut (INDEX 01), adresse logique }
  TrkAudio : Array[1..MaxTrk] Of Boolean;
  TrkFile : Array[1..MaxTrk] Of LongInt;
  TrkFSec : Array[1..MaxTrk] Of LongInt;  { secteur du fichier qui correspond a TrkLba }
  TrkSecSz : Array[1..MaxTrk] Of LongInt; { 2352 ou 2048 }
  DiscEnd : LongInt;                   { premier secteur apres le disque }
  DiscErr : String;
  RealDrv : LongInt;
  RaBuf : PBytes;                      { lecture anticipee du lecteur reel }
  RaLba, RaN : LongInt;

Function Bcd(V : LongInt) : LongInt;
Begin
  Bcd := (V Div 10) * 16 + V Mod 10;
End;

Function UnBcd(V : LongInt) : LongInt;
Begin
  UnBcd := (V Shr 4) * 10 + (V And 15);
End;

Function TrackOf(Lba : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := 1;
  While (T < TrkN) And (Lba >= TrkLba[T + 1]) Do Inc(T);
  TrackOf := T;
End;

Procedure DiscClose;
Var I : LongInt;
Begin
  For I := 0 To MaxDf - 1 Do
    If DiscFOpen[I] Then
    Begin
      Close(DiscF[I]);
      DiscFOpen[I] := False;
    End;
  DiscFn := 0; TrkN := 0; DiscKind := 0; DiscEnd := 0; RaN := 0;
  DiscName := '';
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  UpStr := S;
End;

Function ExtOf(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '.') And (S[I] <> '\') And (S[I] <> '/') Do Dec(I);
  If (I > 0) And (S[I] = '.') Then ExtOf := UpStr(Copy(S, I + 1, 10)) Else ExtOf := '';
End;

Function DirOf(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
  DirOf := Copy(S, 1, I);
End;

Function OpenDf(Name : String) : LongInt;
Var Sz : LongInt;
Begin
  OpenDf := -1;
  If DiscFn >= MaxDf Then Exit;
  FileMode := 0;
  Assign(DiscF[DiscFn], Name);
  Reset(DiscF[DiscFn], 1);
  If IOResult <> 0 Then Exit;
  DiscFOpen[DiscFn] := True;
  Sz := FileSize(DiscF[DiscFn]);
  DiscFSecs[DiscFn] := Sz;
  OpenDf := DiscFn;
  Inc(DiscFn);
End;

Function Msf(S : String) : LongInt;
Var M, Sc, F, C : LongInt;
Begin
  Val(Copy(S, 1, 2), M, C);
  Val(Copy(S, 4, 2), Sc, C);
  Val(Copy(S, 7, 2), F, C);
  Msf := (M * 60 + Sc) * 75 + F;
End;

{ lecture d'un fichier .CUE }
Function LoadCue(Name : String) : Boolean;
Var
  T : Text;
  L, W, Fn, Arg : String;
  I, P, CurF, Base, Pregap, Tn, SecSz : LongInt;
  Line : String;

  Function Word1(Var S : String) : String;
  Var R : String;
  Begin
    While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
    R := '';
    If (Length(S) > 0) And (S[1] = '"') Then
    Begin
      Delete(S, 1, 1);
      While (Length(S) > 0) And (S[1] <> '"') Do Begin R := R + S[1]; Delete(S, 1, 1); End;
      If Length(S) > 0 Then Delete(S, 1, 1);
    End
    Else
      While (Length(S) > 0) And (S[1] <> ' ') Do Begin R := R + S[1]; Delete(S, 1, 1); End;
    Word1 := R;
  End;

Begin
  LoadCue := False;
  FileMode := 0;
  Assign(T, Name);
  Reset(T);
  If IOResult <> 0 Then
  Begin
    DiscErr := 'Impossible d''ouvrir le fichier CUE.';
    Exit;
  End;
  CurF := -1; Base := 0; Pregap := 0; Tn := 0; SecSz := 2352;
  While Not Eof(T) Do
  Begin
    ReadLn(T, Line);
    For I := 1 To Length(Line) Do If Line[I] = #9 Then Line[I] := ' ';
    L := Line;
    W := UpStr(Word1(L));
    If W = 'FILE' Then
    Begin
      Fn := Word1(L);
      If CurF >= 0 Then Base := Base + DiscFSecs[CurF] Div SecSz;
      P := OpenDf(Fn);
      If P < 0 Then P := OpenDf(DirOf(Name) + Fn);
      If P < 0 Then
      Begin
        { nom sans chemin, ou en 8.3 }
        I := Length(Fn);
        While (I > 0) And (Fn[I] <> '\') And (Fn[I] <> '/') Do Dec(I);
        P := OpenDf(DirOf(Name) + Copy(Fn, I + 1, 255));
      End;
      If P < 0 Then
      Begin
        Close(T);
        DiscErr := 'Fichier de donn'#130'es introuvable : ' + Fn;
        Exit;
      End;
      CurF := P;
    End
    Else If W = 'TRACK' Then
    Begin
      Val(Word1(L), Tn, I);
      Arg := UpStr(Word1(L));
      If (Tn >= 1) And (Tn <= MaxTrk) Then
      Begin
        If Tn > TrkN Then TrkN := Tn;
        TrkAudio[Tn] := Arg = 'AUDIO';
        If Pos('/2048', Arg) > 0 Then TrkSecSz[Tn] := 2048
        Else If Pos('/2336', Arg) > 0 Then TrkSecSz[Tn] := 2336
        Else TrkSecSz[Tn] := 2352;
        SecSz := TrkSecSz[Tn];
        TrkFile[Tn] := CurF;
        TrkLba[Tn] := -1;
      End;
    End
    Else If W = 'PREGAP' Then Pregap := Pregap + Msf(Word1(L))
    Else If W = 'INDEX' Then
    Begin
      Val(Word1(L), P, I);
      Arg := Word1(L);
      If (P = 1) And (Tn >= 1) And (Tn <= MaxTrk) And (CurF >= 0) Then
      Begin
        TrkFSec[Tn] := Msf(Arg);
        TrkLba[Tn] := Base + Pregap + Msf(Arg);
      End;
    End;
  End;
  Close(T);
  If (TrkN = 0) Or (CurF < 0) Then
  Begin
    DiscErr := 'Aucune piste dans le fichier CUE.';
    Exit;
  End;
  For I := 1 To TrkN Do
    If TrkLba[I] < 0 Then
    Begin
      DiscErr := 'Piste sans INDEX 01 dans le fichier CUE.';
      Exit;
    End;
  DiscEnd := Base + Pregap + DiscFSecs[CurF] Div SecSz;
  LoadCue := True;
End;

Function DiscOpenFile(Name : String) : Boolean;
Var E : String; F : LongInt;
Begin
  DiscOpenFile := False;
  DiscClose;
  DiscErr := '';
  E := ExtOf(Name);
  If E = 'CUE' Then
  Begin
    If Not LoadCue(Name) Then
    Begin
      DiscClose;
      Exit;
    End;
  End
  Else
  Begin
    F := OpenDf(Name);
    If F < 0 Then
    Begin
      DiscErr := 'Impossible d''ouvrir l''image.';
      Exit;
    End;
    TrkN := 1; TrkFile[1] := F; TrkFSec[1] := 0; TrkLba[1] := 0; TrkAudio[1] := False;
    If (E = 'ISO') Or ((DiscFSecs[F] Mod 2352) <> 0) And ((DiscFSecs[F] Mod 2048) = 0) Then TrkSecSz[1] := 2048
    Else TrkSecSz[1] := 2352;
    DiscEnd := DiscFSecs[F] Div TrkSecSz[1];
  End;
  DiscKind := 1;
  DiscName := Name;
  DiscOpenFile := True;
End;

{ en-tete de secteur fabrique pour une image de 2048 octets }
Procedure FakeHeader(Lba : LongInt; Var S : TSector);
Var I, A : LongInt;
Begin
  S[0] := 0;
  For I := 1 To 10 Do S[I] := $FF;
  S[11] := 0;
  A := Lba + 150;
  S[12] := Bcd(A Div 4500); S[13] := Bcd((A Div 75) Mod 60); S[14] := Bcd(A Mod 75);
  S[15] := 2;
  { mode 2 forme 1 : sous-en-tete "donnees" }
  S[16] := 0; S[17] := 0; S[18] := 8; S[19] := 0;
  S[20] := 0; S[21] := 0; S[22] := 8; S[23] := 0;
End;

{ lecteur reel : commandes MMC }
Var
  MCdb : Array[0..11] Of Byte;
  MSense : Array[0..31] Of Byte;
  MBlk : Array[0..7] Of LongInt;

Function MmcCmd(Buf, Len, Ms : LongInt) : Boolean;
Begin
  MmcCmd := False;
  {$IFDEF OS2PC}
  FillChar(MSense, SizeOf(MSense), 0);
  MBlk[0] := LongInt(@MCdb); MBlk[1] := 1; MBlk[2] := Buf; MBlk[3] := Len;
  MBlk[4] := LongInt(@MSense); MBlk[5] := Ms; MBlk[6] := 0;
  If KDisk(24, RealDrv, LongInt(@MBlk)) = 0 Then MmcCmd := True
  Else If (MSense[2] And 15) = 6 Then
  Begin
    MBlk[6] := 0;
    MmcCmd := KDisk(24, RealDrv, LongInt(@MBlk)) = 0;
  End;
  {$ENDIF}
End;

Function RealCount : LongInt;
Var R : LongInt;
Begin
  RealCount := 0;
  {$IFDEF OS2PC}
  R := KDisk(23, -1, 0);
  If (R And LongInt($FFFFFF00)) = $4D4D4300 Then RealCount := R And 255;
  {$ENDIF}
End;

Function DiscOpenReal(D : LongInt) : Boolean;
Var B : Array[0..803] Of Byte; N, I, K, T, Lb : LongInt;
Begin
  DiscOpenReal := False;
  DiscClose;
  DiscErr := 'Lecteur de CD-ROM inaccessible.';
  If D >= RealCount Then Exit;
  RealDrv := D;
  FillChar(MCdb, 12, 0);
  MCdb[0] := $43; MCdb[7] := 3; MCdb[8] := $24;
  FillChar(B, SizeOf(B), 0);
  If Not MmcCmd(LongInt(@B), 804, 10000) Then
  Begin
    DiscErr := 'Pas de disque dans le lecteur (ou table des mati'#138'res illisible).';
    Exit;
  End;
  N := (B[0] * 256 + B[1] - 2) Div 8;
  TrkN := 0;
  For I := 0 To N - 1 Do
  Begin
    K := 4 + I * 8;
    T := B[K + 2];
    Lb := (B[K + 4] Shl 24) Or (B[K + 5] Shl 16) Or (B[K + 6] Shl 8) Or B[K + 7];
    If T = $AA Then DiscEnd := Lb
    Else If (T >= 1) And (T <= MaxTrk) Then
    Begin
      TrkLba[T] := Lb; TrkAudio[T] := (B[K + 1] And 4) = 0;
      TrkFile[T] := -1; TrkFSec[T] := 0; TrkSecSz[T] := 2352;
      If T > TrkN Then TrkN := T;
    End;
  End;
  If TrkN = 0 Then Exit;
  DiscKind := 2;
  DiscName := 'CD-ROM';
  RaN := 0;
  DiscOpenReal := True;
End;

Function ReadReal(Lba : LongInt; Var S : TSector) : Boolean;
Var N : LongInt;
Begin
  ReadReal := False;
  If (RaN = 0) Or (Lba < RaLba) Or (Lba >= RaLba + RaN) Then
  Begin
    N := ReadAhead;
    If Lba + N > DiscEnd Then N := DiscEnd - Lba;
    If N <= 0 Then Exit;
    FillChar(MCdb, 12, 0);
    MCdb[0] := $BE;
    MCdb[2] := (Lba Shr 24) And $FF; MCdb[3] := (Lba Shr 16) And $FF;
    MCdb[4] := (Lba Shr 8) And $FF; MCdb[5] := Lba And $FF;
    MCdb[8] := N;
    If TrkAudio[TrackOf(Lba)] Then MCdb[9] := $10 Else MCdb[9] := $F8;
    If Not MmcCmd(LongInt(RaBuf), N * 2352, 8000) Then
    Begin
      RaN := 0;
      Exit;
    End;
    RaLba := Lba; RaN := N;
  End;
  Move(RaBuf^[(Lba - RaLba) * 2352], S, 2352);
  ReadReal := True;
End;

{ lit le secteur Lba (adresse logique, 0 = 00:02:00) ; faux hors du disque }
Function ReadSector(Lba : LongInt; Var S : TSector) : Boolean;
Var T, F, Fs, Got, Sz : LongInt; Pos0 : LongInt;
Begin
  ReadSector := False;
  If (DiscKind = 0) Or (Lba < 0) Or (Lba >= DiscEnd) Then Exit;
  If DiscKind = 2 Then
  Begin
    ReadSector := ReadReal(Lba, S);
    Exit;
  End;
  T := TrackOf(Lba);
  F := TrkFile[T];
  Sz := TrkSecSz[T];
  Fs := TrkFSec[T] + (Lba - TrkLba[T]);
  If (F < 0) Or (Fs < 0) Then Exit;
  Pos0 := Fs * Sz;
  If Pos0 + Sz > DiscFSecs[F] Then Exit;
  Seek(DiscF[F], Pos0);
  Got := 0;
  If Sz = 2352 Then BlockRead(DiscF[F], S, 2352, Got)
  Else If Sz = 2336 Then
  Begin
    FakeHeader(Lba, S);
    BlockRead(DiscF[F], S[16], 2336, Got);
    Got := 2352;
  End
  Else
  Begin
    FakeHeader(Lba, S);
    BlockRead(DiscF[F], S[24], 2048, Got);
    Got := 2352;
  End;
  If IOResult <> 0 Then Got := 0;
  ReadSector := Got = 2352;
End;

{ ==================================================================== }
{ Controleur de CD-ROM (1F801800h-1F801803h)                            }
{ ==================================================================== }

Const
  CdSecCyc = 451584;                   { cycles par secteur en vitesse simple }
  CdIrqDelay = 25000;                  { premiere reponse d'une commande }

Type
  TCdResp = Record
    Int, N : LongInt;
    B : Array[0..15] Of Byte;
  End;

Var
  CdIdx, CdIE, CdIF : LongInt;
  CdParam : Array[0..15] Of Byte;
  CdParN : LongInt;
  CdResp : Array[0..15] Of Byte;
  CdRespN, CdRespI : LongInt;
  CdQ : Array[0..7] Of TCdResp;
  CdQN : LongInt;
  CdCmdNo : LongInt;                   { commande en cours (pour la 2e reponse) }
  CdCmdEvt, CdReadEvt, CdAckEvt, CdSecondEvt : LongInt;
  CdSecond : TCdResp;
  CdMode, CdStat : LongInt;
  CdSeekLba, CdLba, CdPlayEnd : LongInt;
  CdReading, CdPlaying, CdMuted, CdShellOpen : Boolean;
  CdFile, CdChan : LongInt;
  CdSec : TSector;                     { dernier secteur lu }
  CdLastHdr : Array[0..7] Of Byte;
  CdData : Array[0..2351] Of Byte;     { tampon de donnees offert au processeur }
  CdDataN, CdDataI : LongInt;
  CdDataReady : Boolean;
  CdReq : LongInt;
  CdVolLL, CdVolLR, CdVolRR, CdVolRL : LongInt;
  CdNVolLL, CdNVolLR, CdNVolRR, CdNVolRL : LongInt;
  CdAdpMute : Boolean;
  CdSectors : LongInt;
  CdLog : Boolean;
  CdRegion : LongInt;                  { 0 : Amerique, 1 : Europe, 2 : Japon }
  { sortie audio du CD : file circulaire stereo a 44100 Hz }
  CdAuL, CdAuR : Array[0..16383] Of SmallInt;
  CdAuW, CdAuRd : LongInt;
  { XA-ADPCM }
  XaHist : Array[0..1, 0..1] Of LongInt;
  XaPhase : LongInt;
  XaLastL, XaLastR : LongInt;
  XaSm : Array[0..4031] Of SmallInt;

Procedure CdAuPush(L, R : LongInt);
Var N : LongInt;
Begin
  N := (CdAuW - CdAuRd) And 16383;
  If N >= 16000 Then Exit;
  CdAuL[CdAuW] := L; CdAuR[CdAuW] := R;
  CdAuW := (CdAuW + 1) And 16383;
End;

Procedure CdQueue(Int, N : LongInt; Var B : Array Of Byte);
Var I : LongInt;
Begin
  If CdQN >= 8 Then Exit;
  CdQ[CdQN].Int := Int; CdQ[CdQN].N := N;
  For I := 0 To N - 1 Do CdQ[CdQN].B[I] := B[I];
  Inc(CdQN);
  If CdIF = 0 Then EvtSet(CdAckEvt, Cyc + 300);
End;

Procedure CdQ1(Int, B0 : LongInt);
Var B : Array[0..0] Of Byte;
Begin
  B[0] := B0;
  CdQueue(Int, 1, B);
End;

Procedure CdDeliver;
Var I : LongInt;
Begin
  While (CdQN > 0) And (CdQ[0].Int = 0) Do
  Begin
    For I := 1 To CdQN - 1 Do CdQ[I - 1] := CdQ[I];
    Dec(CdQN);
  End;
  If (CdIF <> 0) Or (CdQN = 0) Then Exit;
  CdIF := CdQ[0].Int;
  CdRespN := CdQ[0].N; CdRespI := 0;
  For I := 0 To CdRespN - 1 Do CdResp[I] := CdQ[0].B[I];
  For I := 1 To CdQN - 1 Do CdQ[I - 1] := CdQ[I];
  Dec(CdQN);
  If (CdIF And CdIE And 31) <> 0 Then IrqRaise(2);
End;

Function CdStatByte : LongInt;
Var S : LongInt;
Begin
  S := CdStat And Not $E0;
  If CdReading Then S := S Or $20;
  If CdPlaying Then S := S Or $80;
  If CdShellOpen Then S := S Or $10;
  CdStatByte := S;
End;

Procedure CdSetSecond(Int, Delay : LongInt; N : LongInt; Var B : Array Of Byte);
Var I : LongInt;
Begin
  CdSecond.Int := Int; CdSecond.N := N;
  For I := 0 To N - 1 Do CdSecond.B[I] := B[I];
  EvtSet(CdSecondEvt, Cyc + Delay);
End;

Function SecPeriod : LongInt;
Begin
  If (CdMode And $80) <> 0 Then SecPeriod := CdSecCyc Div 2 Else SecPeriod := CdSecCyc;
End;

Procedure CdError(Code : LongInt);
Var B : Array[0..1] Of Byte;
Begin
  B[0] := CdStatByte Or 1; B[1] := Code;
  CdQueue(5, 2, B);
End;

Procedure CdExec(C : LongInt);
Var B : Array[0..15] Of Byte; I, T, L, Need : LongInt;
Begin
  If CdLog Then Log('CD : commande ' + Hx(C, 2) + ' (' + IStr(CdParN) + ' param.)');
  Need := 0;
  Case C Of
    2 : Need := 3;
    $D : Need := 2;
    $E, $14 : Need := 1;
  End;
  If (Need > 0) And (CdParN < Need) Then
  Begin
    CdError($20);
    CdParN := 0;
    Exit;
  End;
  If (DiscKind = 0) And Not (C In [1, $A, $19, $1A, $1C, $E, $C, $B, $F]) Then
  Begin
    CdError($80);
    CdParN := 0;
    Exit;
  End;
  CdCmdNo := C;
  B[0] := CdStatByte;
  Case C Of
    $01 :
      Begin
        CdQueue(3, 1, B);
        CdStat := CdStat And Not $10;
      End;
    $02 :
      Begin
        CdSeekLba := (UnBcd(CdParam[0]) * 60 + UnBcd(CdParam[1])) * 75 + UnBcd(CdParam[2]) - 150;
        CdQueue(3, 1, B);
      End;
    $03 :
      Begin
        CdReading := False;
        If (CdParN > 0) And (CdParam[0] <> 0) Then
        Begin
          T := UnBcd(CdParam[0]);
          If (T >= 1) And (T <= TrkN) Then CdSeekLba := TrkLba[T];
        End;
        CdLba := CdSeekLba;
        CdPlaying := True;
        CdStat := CdStat Or 2;
        B[0] := CdStatByte;
        CdQueue(3, 1, B);
        EvtSet(CdReadEvt, Cyc + SecPeriod);
      End;
    $04, $05 : CdQueue(3, 1, B);
    $06, $1B :
      Begin
        CdPlaying := False;
        CdLba := CdSeekLba;
        CdReading := True;
        CdStat := CdStat Or 2;
        CdDataReady := False;
        CdQueue(3, 1, B);
        EvtSet(CdReadEvt, Cyc + SecPeriod + 20000);
      End;
    $07 :
      Begin
        CdStat := CdStat Or 2;
        CdQueue(3, 1, B);
        B[0] := CdStatByte;
        CdSetSecond(2, 50000, 1, B);
      End;
    $08 :
      Begin
        CdReading := False; CdPlaying := False;
        CdQueue(3, 1, B);
        CdStat := CdStat And Not 2;
        B[0] := CdStatByte;
        CdSetSecond(2, 100000, 1, B);
      End;
    $09 :
      Begin
        CdQueue(3, 1, B);
        CdReading := False; CdPlaying := False;
        CdReadEvt := Never;
        B[0] := CdStatByte;
        If B[0] = 0 Then CdSetSecond(2, 9000, 1, B) Else CdSetSecond(2, 70000, 1, B);
      End;
    $0A :
      Begin
        CdQueue(3, 1, B);
        CdMode := $20; CdReading := False; CdPlaying := False; CdReadEvt := Never;
        CdStat := 2;
        B[0] := CdStatByte;
        CdSetSecond(2, 70000, 1, B);
      End;
    $0B : Begin CdMuted := True; CdQueue(3, 1, B); End;
    $0C : Begin CdMuted := False; CdQueue(3, 1, B); End;
    $0D : Begin CdFile := CdParam[0]; CdChan := CdParam[1]; CdQueue(3, 1, B); End;
    $0E : Begin CdMode := CdParam[0]; CdQueue(3, 1, B); End;
    $0F :
      Begin
        B[1] := CdMode; B[2] := 0; B[3] := CdFile; B[4] := CdChan;
        CdQueue(3, 5, B);
      End;
    $10 :
      Begin
        For I := 0 To 7 Do B[I] := CdLastHdr[I];
        CdQueue(3, 8, B);
      End;
    $11 :
      Begin
        T := TrackOf(CdLba);
        L := CdLba - TrkLba[T];
        If L < 0 Then L := -L;
        B[0] := Bcd(T); B[1] := 1;
        B[2] := Bcd(L Div 4500); B[3] := Bcd((L Div 75) Mod 60); B[4] := Bcd(L Mod 75);
        L := CdLba + 150;
        B[5] := Bcd(L Div 4500); B[6] := Bcd((L Div 75) Mod 60); B[7] := Bcd(L Mod 75);
        CdQueue(3, 8, B);
      End;
    $12 :
      Begin
        CdQueue(3, 1, B);
        CdSetSecond(2, 100000, 1, B);
      End;
    $13 :
      Begin
        B[1] := 1; B[2] := Bcd(TrkN);
        CdQueue(3, 3, B);
      End;
    $14 :
      Begin
        T := UnBcd(CdParam[0]);
        If T = 0 Then L := DiscEnd + 150
        Else If T <= TrkN Then L := TrkLba[T] + 150
        Else
        Begin
          CdError($10);
          CdParN := 0;
          Exit;
        End;
        B[1] := Bcd(L Div 4500); B[2] := Bcd((L Div 75) Mod 60);
        CdQueue(3, 3, B);
      End;
    $15, $16 :
      Begin
        CdReading := False; CdPlaying := False; CdReadEvt := Never;
        CdStat := (CdStat Or 2) Or $40;
        B[0] := CdStatByte;
        CdQueue(3, 1, B);
        CdLba := CdSeekLba;
        CdStat := CdStat And Not $40;
        B[0] := CdStatByte;
        CdSetSecond(2, 100000, 1, B);
      End;
    $19 :
      Begin
        If (CdParN > 0) And (CdParam[0] = $20) Then
        Begin
          B[0] := $94; B[1] := $09; B[2] := $19; B[3] := $C0;
          CdQueue(3, 4, B);
        End
        Else If (CdParN > 0) And (CdParam[0] = $22) Then
        Begin
          B[0] := Ord('f'); B[1] := Ord('o'); B[2] := Ord('r'); B[3] := Ord(' ');
          Case CdRegion Of
            1 : Begin B[4] := Ord('E'); B[5] := Ord('u'); B[6] := Ord('r'); B[7] := Ord('o'); B[8] := Ord('p'); B[9] := Ord('e'); I := 10; End;
            2 : Begin B[4] := Ord('J'); B[5] := Ord('a'); B[6] := Ord('p'); B[7] := Ord('a'); B[8] := Ord('n'); I := 9; End;
          Else
            Begin B[4] := Ord('U'); B[5] := Ord('/'); B[6] := Ord('C'); I := 7; End;
          End;
          CdQueue(3, I, B);
        End
        Else CdError($10);
      End;
    $1A :
      Begin
        CdQueue(3, 1, B);
        If DiscKind = 0 Then
        Begin
          B[0] := $08; B[1] := $40;
          For I := 2 To 7 Do B[I] := 0;
          CdSetSecond(5, 30000, 8, B);
        End
        Else If TrkAudio[1] Then
        Begin
          B[0] := CdStatByte Or 8; B[1] := $90;
          For I := 2 To 7 Do B[I] := 0;
          CdSetSecond(5, 30000, 8, B);
        End
        Else
        Begin
          B[0] := CdStatByte; B[1] := 0; B[2] := $20; B[3] := 0;
          B[4] := Ord('S'); B[5] := Ord('C'); B[6] := Ord('E');
          Case CdRegion Of
            1 : B[7] := Ord('E');
            2 : B[7] := Ord('I');
          Else
            B[7] := Ord('A');
          End;
          CdSetSecond(2, 30000, 8, B);
        End;
      End;
    $1C :
      Begin
        CdQueue(3, 1, B);
        CdMode := 0; CdReading := False; CdPlaying := False;
      End;
    $1E :
      Begin
        CdQueue(3, 1, B);
        CdSetSecond(2, 500000, 1, B);
      End;
  Else
    CdError($40);
  End;
  CdParN := 0;
End;

{ decodage d'un secteur XA-ADPCM (18 groupes de 128 octets) }
Procedure XaDecode;
Const
  K0 : Array[0..3] Of LongInt = (0, 60, 115, 98);
  K1 : Array[0..3] Of LongInt = (0, 0, -52, -55);
Var
  Ci, Stereo, Rate18, Bits8 : Boolean;
  G, U, J, Gb, Hd, Sh, Fl, D, S, Ch, N, Nu, Ns, Step, I, L, R, Pos0 : LongInt;
Begin
  Ci := True;
  Stereo := (CdSec[19] And 1) <> 0;
  Rate18 := (CdSec[19] And 4) <> 0;
  Bits8 := (CdSec[19] And $10) <> 0;
  N := 0;
  If Bits8 Then Nu := 4 Else Nu := 8;
  For G := 0 To 17 Do
  Begin
    Gb := 24 + G * 128;
    For U := 0 To Nu - 1 Do
    Begin
      If Bits8 Then Hd := CdSec[Gb + 4 + U] Else Hd := CdSec[Gb + 4 + U];
      Sh := Hd And 15; If Sh > 12 Then Sh := 9;
      Fl := (Hd Shr 4) And 3;
      If Stereo Then Ch := U And 1 Else Ch := 0;
      For J := 0 To 27 Do
      Begin
        If Bits8 Then
        Begin
          D := CdSec[Gb + 16 + J * 4 + U];
          S := Sar(Sx16(D Shl 8), Sh);
        End
        Else
        Begin
          D := CdSec[Gb + 16 + J * 4 + (U Shr 1)];
          If (U And 1) <> 0 Then D := D Shr 4;
          S := Sar(Sx16((D And 15) Shl 12), Sh);
        End;
        S := S + Sar(XaHist[Ch, 0] * K0[Fl] + XaHist[Ch, 1] * K1[Fl] + 32, 6);
        If S > 32767 Then S := 32767;
        If S < -32768 Then S := -32768;
        XaHist[Ch, 1] := XaHist[Ch, 0]; XaHist[Ch, 0] := S;
        If Stereo Then
          XaSm[(G * (Nu Div 2) + (U Shr 1)) * 56 + J * 2 + (U And 1)] := S
        Else
          XaSm[(G * Nu + U) * 28 + J] := S;
      End;
    End;
  End;
  If Stereo Then Ns := 18 * Nu * 14 Else Ns := 18 * Nu * 28;
  { reechantillonnage vers 44100 Hz (pas en 1/65536) }
  If Rate18 Then Step := (18900 * 65536) Div 44100 Else Step := (37800 * 65536) Div 44100;
  If CdMuted Or CdAdpMute Then Exit;
  I := 0;
  Pos0 := XaPhase;
  While (Pos0 Shr 16) < Ns Do
  Begin
    I := Pos0 Shr 16;
    If Stereo Then
    Begin
      L := XaSm[I * 2]; R := XaSm[I * 2 + 1];
    End
    Else
    Begin
      L := XaSm[I]; R := L;
    End;
    CdAuPush(L, R);
    Pos0 := Pos0 + Step;
  End;
  XaPhase := Pos0 - (Ns Shl 16);
  If Ci Then;
End;

{ un secteur arrive sous la tete }
Procedure CdSectorEvent;
Var Ok, Audio : Boolean; I, Sm, B0, Off : LongInt; B : Array[0..7] Of Byte;
Begin
  CdReadEvt := Never;
  If Not (CdReading Or CdPlaying) Then Exit;
  Ok := ReadSector(CdLba, CdSec);
  Inc(CdSectors);
  If Not Ok Then
  Begin
    CdReading := False; CdPlaying := False;
    If CdLba >= DiscEnd Then
    Begin
      B[0] := CdStatByte;
      CdQueue(4, 1, B);
    End
    Else CdError($04);
    Exit;
  End;
  If CdPlaying Then
  Begin
    Audio := TrkAudio[TrackOf(CdLba)];
    If Audio And Not CdMuted Then
      For I := 0 To 587 Do
        CdAuPush(Sx16(CdSec[I * 4] Or (CdSec[I * 4 + 1] Shl 8)), Sx16(CdSec[I * 4 + 2] Or (CdSec[I * 4 + 3] Shl 8)));
    If ((CdMode And 4) <> 0) And ((CdSectors Mod 10) = 0) Then
    Begin
      I := TrackOf(CdLba);
      B[0] := CdStatByte; B[1] := Bcd(I); B[2] := 1;
      Off := CdLba + 150;
      B[3] := Bcd(Off Div 4500); B[4] := Bcd((Off Div 75) Mod 60); B[5] := Bcd(Off Mod 75);
      B[6] := 0; B[7] := 0;
      CdQueue(1, 8, B);
    End;
    Inc(CdLba);
    If CdLba >= DiscEnd Then
    Begin
      CdPlaying := False;
      B[0] := CdStatByte;
      CdQueue(4, 1, B);
      Exit;
    End;
    If ((CdMode And 2) <> 0) And (TrackOf(CdLba) <> TrackOf(CdLba - 1)) Then
    Begin
      CdPlaying := False;
      B[0] := CdStatByte;
      CdQueue(4, 1, B);
      Exit;
    End;
    EvtSet(CdReadEvt, Cyc + SecPeriod);
    Exit;
  End;
  For I := 0 To 3 Do CdLastHdr[I] := CdSec[12 + I];
  For I := 0 To 3 Do CdLastHdr[4 + I] := CdSec[16 + I];
  Inc(CdLba);
  EvtSet(CdReadEvt, Cyc + SecPeriod);
  Sm := CdSec[18];
  { secteur de son XA : au decodeur, pas au processeur }
  If (CdSec[15] = 2) And ((CdMode And $40) <> 0) And ((Sm And 4) <> 0) Then
  Begin
    If ((CdMode And 8) = 0) Or ((CdSec[16] = CdFile) And (CdSec[17] = CdChan)) Then XaDecode;
    Exit;
  End;
  If ((CdMode And 8) <> 0) And (CdSec[15] = 2) And ((Sm And 4) <> 0) Then Exit;
  { donnees : 2048 ou 2340 octets }
  If (CdMode And $20) <> 0 Then
  Begin
    CdDataN := 2340; Off := 12;
  End
  Else
  Begin
    CdDataN := 2048;
    If CdSec[15] = 1 Then Off := 16 Else Off := 24;
  End;
  For I := 0 To CdDataN - 1 Do CdData[I] := CdSec[Off + I];
  CdDataI := 0;
  CdDataReady := False;
  { une seule interruption de donnees en attente : la plus recente gagne }
  For I := 0 To CdQN - 1 Do
    If CdQ[I].Int = 1 Then CdQ[I].Int := 0;
  B0 := CdStatByte;
  B[0] := B0;
  CdQueue(1, 1, B);
End;

{ evenements du lecteur : appele quand Cyc atteint CdEvt }
Procedure CdEvents;
Begin
  If Cyc >= CdAckEvt Then
  Begin
    CdAckEvt := Never;
    CdDeliver;
  End;
  If Cyc >= CdCmdEvt Then
  Begin
    CdCmdEvt := Never;
  End;
  If Cyc >= CdSecondEvt Then
  Begin
    CdSecondEvt := Never;
    CdQueue(CdSecond.Int, CdSecond.N, CdSecond.B);
  End;
  If Cyc >= CdReadEvt Then CdSectorEvent;
  CdEvt := CdAckEvt;
  If CdSecondEvt < CdEvt Then CdEvt := CdSecondEvt;
  If CdReadEvt < CdEvt Then CdEvt := CdReadEvt;
End;

Procedure CdEvtUpd;
Begin
  CdEvt := CdAckEvt;
  If CdSecondEvt < CdEvt Then CdEvt := CdSecondEvt;
  If CdReadEvt < CdEvt Then CdEvt := CdReadEvt;
  If CdEvt < CyTil Then CyTil := CdEvt;
End;

Function CdDataByte : LongInt;
Begin
  If CdDataReady And (CdDataI < CdDataN) Then
  Begin
    CdDataByte := CdData[CdDataI];
    Inc(CdDataI);
  End
  Else If CdDataN > 0 Then CdDataByte := CdData[CdDataN - 1]
  Else CdDataByte := 0;
End;

Function CdRd(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Case A And 3 Of
    0 :
      Begin
        V := CdIdx;
        If CdParN = 0 Then V := V Or 8;
        If CdParN < 16 Then V := V Or $10;
        If CdRespI < CdRespN Then V := V Or $20;
        If CdDataReady And (CdDataI < CdDataN) Then V := V Or $40;
      End;
    1 :
      Begin
        If CdRespI < CdRespN Then
        Begin
          V := CdResp[CdRespI];
          Inc(CdRespI);
        End
        Else V := 0;
      End;
    2 : V := CdDataByte;
    3 :
      If (CdIdx And 1) = 0 Then V := CdIE Or $E0
      Else V := CdIF Or $E0;
  End;
  CdRd := V;
End;

Procedure CdWr(A, V : LongInt);
Begin
  V := V And $FF;
  Case ((A And 3) Shl 2) Or CdIdx Of
    0, 1, 2, 3 : CdIdx := V And 3;
    4 :                                { commande }
      Begin
        CdRespN := 0; CdRespI := 0;
        CdExec(V);
        CdEvtUpd;
      End;
    7 : CdNVolRR := V;
    8 : If CdParN < 16 Then Begin CdParam[CdParN] := V; Inc(CdParN); End;
    9 : CdIE := V And 31;
    10 : CdNVolLL := V;
    11 : CdNVolRL := V;
    12 :
      Begin
        CdReq := V;
        If (V And $80) <> 0 Then
        Begin
          If Not CdDataReady Then Begin CdDataReady := True; CdDataI := 0; End;
        End
        Else CdDataReady := False;
      End;
    13 :
      Begin
        CdIF := CdIF And Not (V And 31);
        If (V And $40) <> 0 Then CdParN := 0;
        If (CdIF = 0) And (CdQN > 0) Then EvtSet(CdAckEvt, Cyc + 1000);
        CdEvtUpd;
      End;
    14 : CdNVolLR := V;
  End;
  { 1F801803h, index 3 : appliquer les volumes }
  If ((A And 3) = 3) And (CdIdx = 3) Then
  Begin
    CdAdpMute := (V And 1) <> 0;
    If (V And $20) <> 0 Then
    Begin
      CdVolLL := CdNVolLL; CdVolLR := CdNVolLR; CdVolRR := CdNVolRR; CdVolRL := CdNVolRL;
    End;
  End;
End;

Procedure CdDmaRead(Addr, Words : LongInt);
Var I, V : LongInt;
Begin
  For I := 0 To Words - 1 Do
  Begin
    V := CdDataByte;
    V := V Or (CdDataByte Shl 8);
    V := V Or (CdDataByte Shl 16);
    V := V Or (CdDataByte Shl 24);
    RamL^[(Addr And $1FFFFC) Shr 2] := V;
    Addr := Addr + 4;
  End;
End;

Procedure CdReset;
Begin
  CdIdx := 0; CdIE := 0; CdIF := 0; CdParN := 0; CdRespN := 0; CdRespI := 0; CdQN := 0;
  CdCmdEvt := Never; CdReadEvt := Never; CdAckEvt := Never; CdSecondEvt := Never; CdEvt := Never;
  CdMode := 0; CdStat := 2; CdSeekLba := 0; CdLba := 0;
  CdReading := False; CdPlaying := False; CdMuted := False; CdShellOpen := False;
  CdFile := 0; CdChan := 0; CdDataN := 0; CdDataI := 0; CdDataReady := False;
  CdVolLL := $80; CdVolRR := $80; CdVolLR := 0; CdVolRL := 0;
  CdNVolLL := $80; CdNVolRR := $80; CdNVolLR := 0; CdNVolRL := 0;
  CdAdpMute := False; CdAuW := 0; CdAuRd := 0;
  XaHist[0, 0] := 0; XaHist[0, 1] := 0; XaHist[1, 0] := 0; XaHist[1, 1] := 0; XaPhase := 0;
  CdSectors := 0;
End;

{ ==================================================================== }
{ Systeme de fichiers ISO 9660 du disque (BIOS simule, SYSTEM.CNF)      }
{ ==================================================================== }

Var
  IsoBuf : TSector;

Function IsoRead(Lba : LongInt; Var B : Array Of Byte) : Boolean;
Var I, Off : LongInt;
Begin
  IsoRead := False;
  If Not ReadSector(Lba, IsoBuf) Then Exit;
  If IsoBuf[15] = 1 Then Off := 16 Else Off := 24;
  For I := 0 To 2047 Do B[I] := IsoBuf[Off + I];
  IsoRead := True;
End;

Function Le32(Var B : Array Of Byte; I : LongInt) : LongInt;
Begin
  Le32 := B[I] Or (B[I + 1] Shl 8) Or (B[I + 2] Shl 16) Or (B[I + 3] Shl 24);
End;

{ cherche un fichier (chemin "\DIR\NOM.EXT;1") ; Lba et taille }
Function IsoFind(Path : String; Var Lba, Size : LongInt) : Boolean;
Var
  B : Array[0..2047] Of Byte;
  DirLba, DirSz, P, L, I, K, N : LongInt;
  Part, Nm : String;
  Found, IsDir : Boolean;
Begin
  IsoFind := False;
  If Not IsoRead(16, B) Then Exit;
  If (B[1] <> Ord('C')) Or (B[2] <> Ord('D')) Then Exit;
  DirLba := Le32(B, 156 + 2); DirSz := Le32(B, 156 + 10);
  Path := UpStr(Path);
  While (Length(Path) > 0) And ((Path[1] = '\') Or (Path[1] = '/')) Do Delete(Path, 1, 1);
  I := Pos(';', Path);
  If I > 0 Then Path := Copy(Path, 1, I - 1);
  While Path <> '' Do
  Begin
    I := 1;
    While (I <= Length(Path)) And (Path[I] <> '\') And (Path[I] <> '/') Do Inc(I);
    Part := Copy(Path, 1, I - 1);
    Delete(Path, 1, I);
    Found := False;
    N := 0;
    While (N * 2048 < DirSz) And Not Found Do
    Begin
      If Not IsoRead(DirLba + N, B) Then Exit;
      P := 0;
      While (P < 2048) And (B[P] <> 0) And Not Found Do
      Begin
        L := B[P];
        Nm := '';
        For K := 0 To B[P + 32] - 1 Do Nm := Nm + Chr(B[P + 33 + K]);
        K := Pos(';', Nm);
        If K > 0 Then Nm := Copy(Nm, 1, K - 1);
        If (Length(Nm) > 0) And (Nm[Length(Nm)] = '.') Then Nm := Copy(Nm, 1, Length(Nm) - 1);
        If UpStr(Nm) = Part Then
        Begin
          Found := True;
          IsDir := (B[P + 25] And 2) <> 0;
          Lba := Le32(B, P + 2); Size := Le32(B, P + 10);
          If IsDir And (Path <> '') Then
          Begin
            DirLba := Lba; DirSz := Size;
          End;
        End;
        P := P + L;
      End;
      Inc(N);
    End;
    If Not Found Then Exit;
  End;
  IsoFind := True;
End;

{ ==================================================================== }
{ SPU : 24 voix ADPCM, enveloppes ADSR, balayages de volume, bruit,     }
{ modulation de hauteur, reverberation, son du CD, interruption         }
{ ==================================================================== }

Const
  SpuCycPerSample = 768;               { 33868800 / 44100 }
  SpuOutSize = 16384;                  { file de sortie (echantillons stereo) }

Type
  TVoice = Record
    VolL, VolR, Pitch, Start, AdsrLo, AdsrHi, Rep : LongInt;
    Cur : LongInt;                     { adresse du bloc en cours (octets) }
    Cnt : LongInt;                     { compteur de hauteur : echantillon * 4096 + fraction }
    Smp : Array[0..31] Of LongInt;     { 3 anciens + 28 echantillons du bloc }
    H1, H2 : LongInt;                  { historique ADPCM }
    Phase : LongInt;                   { 0 : attaque, 1 : declin, 2 : maintien, 3 : relachement, 4 : arret }
    Lvl : LongInt;                     { niveau de l'enveloppe 0 a 7FFFh }
    EnvCnt : LongInt;
    Out : LongInt;                     { derniere sortie (modulation de la voix suivante) }
    Flags : LongInt;                   { drapeaux du bloc en cours }
    SwL, SwR : LongInt;                { volumes courants (balayages) }
    SwCntL, SwCntR : LongInt;
  End;

Var
  Voice : Array[0..23] Of TVoice;
  SpuReg : Array[0..511] Of LongInt;   { copie des registres (demi-mots) }
  SpuCnt, SpuStatV, SpuIrqAddr, SpuTrAddr, SpuTrCtl : LongInt;
  SpuKon, SpuKoff, SpuPmon, SpuNon, SpuEon, SpuEndx : LongInt;
  SpuMainL, SpuMainR, SpuCdL, SpuCdR, SpuRvL, SpuRvR : LongInt;
  SpuMainCurL, SpuMainCurR, SpuMainCntL, SpuMainCntR : LongInt;
  SpuLast : LongInt;                   { cycle de la derniere mise a jour }
  SpuFrac : LongInt;
  NoiseLvl, NoiseTmr : LongInt;
  RvBase, RvCur : LongInt;
  RvReg : Array[0..31] Of LongInt;
  RvOutL, RvOutR : LongInt;
  RvOdd : Boolean;
  CapPos : LongInt;
  SpuOutL, SpuOutR : Array[0..SpuOutSize - 1] Of SmallInt;
  SpuOutW, SpuOutRd : LongInt;
  SpuMute : Boolean;
  SpuRevOff, SpuCdOff : Boolean;      { reglages de l'utilisateur : sans reverberation, sans son du CD }
  SpuSamples : LongInt;
  BSpl : Array[0..255, 0..3] Of LongInt;   { poids d'interpolation (somme 32768) }

Procedure SpuInitTab;
Var I, W0, W1, W3 : LongInt;
Begin
  { B-spline cubique : tres proche de la table gaussienne du materiel }
  For I := 0 To 255 Do
  Begin
    W0 := ((256 - I) * (256 - I) * (256 - I)) Div 3072;
    W3 := (I * I * I) Div 3072;
    W1 := (3 * I * I * I - 6 * 256 * I * I + 4 * 16777216) Div 3072;
    BSpl[I, 0] := W0; BSpl[I, 1] := W1; BSpl[I, 3] := W3;
    BSpl[I, 2] := 32768 - W0 - W1 - W3;
  End;
End;

Function Clamp16(V : LongInt) : LongInt;
Begin
  If V > 32767 Then V := 32767 Else If V < -32768 Then V := -32768;
  Clamp16 := V;
End;

Procedure SpuIrqHit;
Begin
  If ((SpuCnt And $40) <> 0) And ((SpuStatV And $40) = 0) Then
  Begin
    SpuStatV := SpuStatV Or $40;
    IrqRaise(9);
  End;
End;

Procedure SpuCheckIrq(A, Len : LongInt);
Var I : LongInt;
Begin
  If (SpuCnt And $40) = 0 Then Exit;
  I := SpuIrqAddr * 8;
  If (I >= A) And (I < A + Len) Then SpuIrqHit;
End;

Procedure DecodeBlock(V : LongInt);
Const
  FP : Array[0..7] Of LongInt = (0, 60, 115, 98, 122, 0, 0, 0);
  FN : Array[0..7] Of LongInt = (0, 0, -52, -55, -60, 0, 0, 0);
Var A, Sh, F, I, D, S : LongInt;
Begin
  With Voice[V] Do
  Begin
    A := Cur And $7FFF0;
    SpuCheckIrq(A, 16);
    D := SpuRam^[A Shr 1];
    Sh := D And 15; If Sh > 12 Then Sh := 9;
    F := (D Shr 4) And 7;
    Flags := (D Shr 8) And 255;
    Smp[0] := Smp[28]; Smp[1] := Smp[29]; Smp[2] := Smp[30];
    For I := 0 To 27 Do
    Begin
      D := SpuRam^[(A Shr 1) + 1 + (I Shr 2)];
      D := (D Shr ((I And 3) * 4)) And 15;
      S := Sar(Sx16(D Shl 12), Sh);
      S := S + Sar(H1 * FP[F] + H2 * FN[F] + 32, 6);
      S := Clamp16(S);
      H2 := H1; H1 := S;
      Smp[3 + I] := S;
    End;
    If (Flags And 4) <> 0 Then Rep := A;
  End;
End;

Procedure KeyOn(V : LongInt);
Begin
  With Voice[V] Do
  Begin
    Cur := Start;
    Cnt := 0;
    H1 := 0; H2 := 0;
    Smp[28] := 0; Smp[29] := 0; Smp[30] := 0;
    Phase := 0; Lvl := 0; EnvCnt := 0;
    DecodeBlock(V);
  End;
  SpuEndx := SpuEndx And Not (1 Shl V);
End;

Procedure KeyOff(V : LongInt);
Begin
  If Voice[V].Phase < 3 Then
  Begin
    Voice[V].Phase := 3;
    Voice[V].EnvCnt := 0;
  End;
End;

{ un pas d'enveloppe : Shift, Step (-8..+7), Exp, Dec ; vrai a chaque fin de periode }
Procedure EnvStep(Var Lvl, Cnt : LongInt; Shift, Step : LongInt; Ex, Dc : Boolean);
Var Cy, St : LongInt;
Begin
  If Shift > 11 Then Cy := 1 Shl (Shift - 11) Else Cy := 1;
  If Shift < 11 Then St := Step Shl (11 - Shift) Else St := Step;
  If Ex And Not Dc And (Lvl > $6000) Then Cy := Cy * 4;
  If Ex And Dc Then St := Sar(St * Lvl, 15);
  Inc(Cnt);
  If Cnt < Cy Then Exit;
  Cnt := 0;
  Lvl := Lvl + St;
  If Lvl > $7FFF Then Lvl := $7FFF;
  If Lvl < 0 Then Lvl := 0;
End;

Procedure AdsrTick(V : LongInt);
Var Sl, Sh, St : LongInt;
Begin
  With Voice[V] Do
    Case Phase Of
      0 :
        Begin
          EnvStep(Lvl, EnvCnt, (AdsrLo Shr 10) And 31, 7 - ((AdsrLo Shr 8) And 3), (AdsrLo And $8000) <> 0, False);
          If Lvl >= $7FFF Then Begin Phase := 1; EnvCnt := 0; End;
        End;
      1 :
        Begin
          EnvStep(Lvl, EnvCnt, (AdsrLo Shr 4) And 15, -8, True, True);
          Sl := ((AdsrLo And 15) + 1) * $800;
          If Lvl <= Sl Then Begin Phase := 2; EnvCnt := 0; End;
        End;
      2 :
        Begin
          Sh := (AdsrHi Shr 8) And 31;
          St := (AdsrHi Shr 6) And 3;
          If (AdsrHi And $4000) <> 0 Then
            EnvStep(Lvl, EnvCnt, Sh, -8 + St, (AdsrHi And $8000) <> 0, True)
          Else
            EnvStep(Lvl, EnvCnt, Sh, 7 - St, (AdsrHi And $8000) <> 0, False);
        End;
      3 :
        Begin
          EnvStep(Lvl, EnvCnt, AdsrHi And 31, -8, (AdsrHi And $20) <> 0, True);
          If Lvl = 0 Then Phase := 4;
        End;
    End;
End;

{ volume avec balayage eventuel }
Function SweepVol(R : LongInt; Var Cur, Cnt : LongInt) : LongInt;
Var Lv : LongInt; Dc, Ex : Boolean;
Begin
  If (R And $8000) = 0 Then
  Begin
    Cur := Sx16(R Shl 1);
    SweepVol := Cur;
    Exit;
  End;
  Ex := (R And $4000) <> 0;
  Dc := (R And $2000) <> 0;
  Lv := Abs(Cur);
  If Dc Then EnvStep(Lv, Cnt, (R Shr 2) And 31, -8 + (R And 3), Ex, True)
  Else EnvStep(Lv, Cnt, (R Shr 2) And 31, 7 - (R And 3), Ex, False);
  If (R And $1000) <> 0 Then Cur := -Lv Else Cur := Lv;
  SweepVol := Cur;
End;

{ reverberation : memoire de travail }
Function RvAddr(Ofs : LongInt) : LongInt;
Var A, Sz : LongInt;
Begin
  Sz := $80000 - RvBase;
  If Sz <= 0 Then Begin RvAddr := 0; Exit; End;
  A := RvCur + Ofs - RvBase;
  A := A Mod Sz;
  If A < 0 Then A := A + Sz;
  RvAddr := (RvBase + A) And $7FFFE;
End;

Function RvRd(Ofs : LongInt) : LongInt;
Begin
  RvRd := Sx16(SpuRam^[RvAddr(Ofs) Shr 1]);
End;

Procedure RvWr(Ofs, V : LongInt);
Begin
  If (SpuCnt And $80) = 0 Then Exit;
  SpuRam^[RvAddr(Ofs) Shr 1] := Clamp16(V) And $FFFF;
End;

Function Mul15(A, B : LongInt) : LongInt;
Begin
  Mul15 := Sar(A * B, 15);
End;

Procedure ReverbStep(InL, InR : LongInt);
Var
  dAPF1, dAPF2, vIIR, vC1, vC2, vC3, vC4, vWALL, vAPF1, vAPF2 : LongInt;
  mLS, mRS, mLC1, mRC1, mLC2, mRC2, dLS, dRS, mLD, mRD, mLC3, mRC3, mLC4, mRC4 : LongInt;
  dLD, dRD, mLA1, mRA1, mLA2, mRA2, vLIN, vRIN : LongInt;
  Lin, Rin, L, R, T : LongInt;
Begin
  dAPF1 := RvReg[0] * 8; dAPF2 := RvReg[1] * 8;
  vIIR := Sx16(RvReg[2]); vC1 := Sx16(RvReg[3]); vC2 := Sx16(RvReg[4]); vC3 := Sx16(RvReg[5]);
  vC4 := Sx16(RvReg[6]); vWALL := Sx16(RvReg[7]); vAPF1 := Sx16(RvReg[8]); vAPF2 := Sx16(RvReg[9]);
  mLS := RvReg[10] * 8; mRS := RvReg[11] * 8; mLC1 := RvReg[12] * 8; mRC1 := RvReg[13] * 8;
  mLC2 := RvReg[14] * 8; mRC2 := RvReg[15] * 8; dLS := RvReg[16] * 8; dRS := RvReg[17] * 8;
  mLD := RvReg[18] * 8; mRD := RvReg[19] * 8; mLC3 := RvReg[20] * 8; mRC3 := RvReg[21] * 8;
  mLC4 := RvReg[22] * 8; mRC4 := RvReg[23] * 8; dLD := RvReg[24] * 8; dRD := RvReg[25] * 8;
  mLA1 := RvReg[26] * 8; mRA1 := RvReg[27] * 8; mLA2 := RvReg[28] * 8; mRA2 := RvReg[29] * 8;
  vLIN := Sx16(RvReg[30]); vRIN := Sx16(RvReg[31]);
  Lin := Mul15(InL, vLIN); Rin := Mul15(InR, vRIN);
  T := RvRd(mLS - 2);
  RvWr(mLS, Mul15(Clamp16(Lin + Mul15(RvRd(dLS), vWALL) - T), vIIR) + T);
  T := RvRd(mRS - 2);
  RvWr(mRS, Mul15(Clamp16(Rin + Mul15(RvRd(dRS), vWALL) - T), vIIR) + T);
  T := RvRd(mLD - 2);
  RvWr(mLD, Mul15(Clamp16(Lin + Mul15(RvRd(dRD), vWALL) - T), vIIR) + T);
  T := RvRd(mRD - 2);
  RvWr(mRD, Mul15(Clamp16(Rin + Mul15(RvRd(dLD), vWALL) - T), vIIR) + T);
  L := Mul15(vC1, RvRd(mLC1)) + Mul15(vC2, RvRd(mLC2)) + Mul15(vC3, RvRd(mLC3)) + Mul15(vC4, RvRd(mLC4));
  R := Mul15(vC1, RvRd(mRC1)) + Mul15(vC2, RvRd(mRC2)) + Mul15(vC3, RvRd(mRC3)) + Mul15(vC4, RvRd(mRC4));
  L := Clamp16(L); R := Clamp16(R);
  T := RvRd(mLA1 - dAPF1);
  L := Clamp16(L - Mul15(vAPF1, T)); RvWr(mLA1, L); L := Clamp16(Mul15(L, vAPF1) + T);
  T := RvRd(mRA1 - dAPF1);
  R := Clamp16(R - Mul15(vAPF1, T)); RvWr(mRA1, R); R := Clamp16(Mul15(R, vAPF1) + T);
  T := RvRd(mLA2 - dAPF2);
  L := Clamp16(L - Mul15(vAPF2, T)); RvWr(mLA2, L); L := Clamp16(Mul15(L, vAPF2) + T);
  T := RvRd(mRA2 - dAPF2);
  R := Clamp16(R - Mul15(vAPF2, T)); RvWr(mRA2, R); R := Clamp16(Mul15(R, vAPF2) + T);
  RvOutL := Mul15(L, Sx16(SpuRvL)); RvOutR := Mul15(R, Sx16(SpuRvR));
  RvCur := RvCur + 2;
  If RvCur > $7FFFE Then RvCur := RvBase;
  If RvCur < RvBase Then RvCur := RvBase;
End;

{ un echantillon de sortie }
Procedure SpuSample;
Var
  V, S, Step, I, L, R, RvL, RvR, Ns, Par, Cl, Cr, N : LongInt;
Begin
  L := 0; R := 0; RvL := 0; RvR := 0;
  { bruit }
  Ns := ((SpuCnt Shr 8) And 3) + 4;
  NoiseTmr := NoiseTmr - Ns;
  Par := ((NoiseLvl Shr 15) Xor (NoiseLvl Shr 12) Xor (NoiseLvl Shr 11) Xor (NoiseLvl Shr 10) Xor 1) And 1;
  If NoiseTmr < 0 Then NoiseLvl := ((NoiseLvl Shl 1) Or Par) And $FFFF;
  If NoiseTmr < 0 Then NoiseTmr := NoiseTmr + ($20000 Shr ((SpuCnt Shr 10) And 15));
  If NoiseTmr < 0 Then NoiseTmr := NoiseTmr + ($20000 Shr ((SpuCnt Shr 10) And 15));
  For V := 0 To 23 Do
    With Voice[V] Do
    Begin
      If Phase = 4 Then
      Begin
        Out := 0;
        Continue;
      End;
      I := (Cnt Shr 4) And 255;
      N := Cnt Shr 12;
      If (SpuNon And (1 Shl V)) <> 0 Then S := Sx16(NoiseLvl)
      Else S := Sar(BSpl[I, 0] * Smp[N] + BSpl[I, 1] * Smp[N + 1] + BSpl[I, 2] * Smp[N + 2] + BSpl[I, 3] * Smp[N + 3], 15);
      S := Sar(S * Lvl, 15);
      Out := S;
      L := L + Sar(S * SweepVol(VolL, SwL, SwCntL), 15);
      R := R + Sar(S * SweepVol(VolR, SwR, SwCntR), 15);
      If (SpuEon And (1 Shl V)) <> 0 Then
      Begin
        RvL := RvL + Sar(S * SwL, 15);
        RvR := RvR + Sar(S * SwR, 15);
      End;
      If V = 1 Then SpuRam^[($800 + CapPos * 2) Shr 1] := S And $FFFF;
      If V = 3 Then SpuRam^[($C00 + CapPos * 2) Shr 1] := S And $FFFF;
      { hauteur, modulee par la voix precedente }
      Step := Pitch;
      If (V > 0) And ((SpuPmon And (1 Shl V)) <> 0) Then
      Begin
        Step := Sar(Sx16(Step) * (Voice[V - 1].Out + $8000), 15) And $FFFF;
      End;
      If Step > $4000 Then Step := $4000;
      Cnt := Cnt + Step;
      While (Cnt Shr 12) >= 28 Do
      Begin
        Cnt := Cnt - 28 * 4096;
        { fin du bloc : drapeaux de boucle }
        If (Flags And 1) <> 0 Then
        Begin
          SpuEndx := SpuEndx Or (1 Shl V);
          Cur := Rep;
          If (Flags And 2) = 0 Then
          Begin
            Phase := 4; Lvl := 0;
          End;
        End
        Else Cur := (Cur + 16) And $7FFF0;
        DecodeBlock(V);
      End;
      AdsrTick(V);
    End;
  { son du CD }
  Cl := 0; Cr := 0;
  If CdAuRd <> CdAuW Then
  Begin
    Cl := CdAuL[CdAuRd]; Cr := CdAuR[CdAuRd];
    CdAuRd := (CdAuRd + 1) And 16383;
    I := Sar(Cl * CdVolLL + Cr * CdVolRL, 7);
    Cr := Sar(Cl * CdVolLR + Cr * CdVolRR, 7);
    Cl := Clamp16(I); Cr := Clamp16(Cr);
  End;
  SpuRam^[(CapPos * 2) Shr 1] := Cl And $FFFF;
  SpuRam^[($400 + CapPos * 2) Shr 1] := Cr And $FFFF;
  CapPos := (CapPos + 1) And $1FF;
  If ((SpuCnt And 1) <> 0) And Not SpuCdOff Then
  Begin
    L := L + Sar(Cl * Sx16(SpuCdL), 15);
    R := R + Sar(Cr * Sx16(SpuCdR), 15);
    If (SpuCnt And 4) <> 0 Then
    Begin
      RvL := RvL + Sar(Cl * Sx16(SpuCdL), 15);
      RvR := RvR + Sar(Cr * Sx16(SpuCdR), 15);
    End;
  End;
  { reverberation a 22050 Hz }
  RvOdd := Not RvOdd;
  If RvOdd Then ReverbStep(Clamp16(RvL), Clamp16(RvR));
  If Not SpuRevOff Then Begin L := L + RvOutL; R := R + RvOutR; End;
  L := Clamp16(Sar(Clamp16(L) * SweepVol(SpuMainL, SpuMainCurL, SpuMainCntL), 15));
  R := Clamp16(Sar(Clamp16(R) * SweepVol(SpuMainR, SpuMainCurR, SpuMainCntR), 15));
  If ((SpuCnt And $4000) = 0) Or ((SpuCnt And $8000) = 0) Or SpuMute Then
  Begin
    L := 0; R := 0;
  End;
  If ((SpuOutW - SpuOutRd) And (SpuOutSize - 1)) < SpuOutSize - 2 Then
  Begin
    SpuOutL[SpuOutW] := L; SpuOutR[SpuOutW] := R;
    SpuOutW := (SpuOutW + 1) And (SpuOutSize - 1);
  End;
  Inc(SpuSamples);
End;

{ rattrape la production du son jusqu'au cycle courant }
Procedure SpuSync;
Var D : LongInt;
Begin
  D := Cyc - SpuLast + SpuFrac;
  SpuLast := Cyc;
  While D >= SpuCycPerSample Do
  Begin
    SpuSample;
    D := D - SpuCycPerSample;
  End;
  SpuFrac := D;
End;

Function SpuRd(A : LongInt) : LongInt;
Var R, V, N : LongInt;
Begin
  SpuSync;
  R := (A - $1F801C00) Shr 1;
  If R < 192 Then
  Begin
    V := R Shr 3;
    Case R And 7 Of
      6 : SpuRd := Voice[V].Lvl;
      7 : SpuRd := Voice[V].Rep Shr 3;
    Else
      SpuRd := SpuReg[R];
    End;
    Exit;
  End;
  N := R And 511;
  Case A And $3FE Of
    $188 : SpuRd := SpuKon And $FFFF;
    $18A : SpuRd := SpuKon Shr 16;
    $18C : SpuRd := SpuKoff And $FFFF;
    $18E : SpuRd := SpuKoff Shr 16;
    $19C : SpuRd := SpuEndx And $FFFF;
    $19E : SpuRd := (SpuEndx Shr 16) And $FF;
    $1A6 : SpuRd := SpuTrAddr Shr 3;
    $1AA : SpuRd := SpuCnt;
    $1AC : SpuRd := SpuTrCtl;
    $1AE : SpuRd := (SpuCnt And $3F) Or (SpuStatV And $40) Or ((SpuCnt And $20) Shl 2) Or ((CapPos And $100) Shl 3);
    $1B8 : SpuRd := SpuMainCurL And $FFFF;
    $1BA : SpuRd := SpuMainCurR And $FFFF;
  Else
    If (A And $3FF) >= $200 Then
    Begin
      V := ((A And $3FF) - $200) Shr 2;
      If V < 24 Then
      Begin
        If (A And 2) = 0 Then SpuRd := Voice[V].SwL And $FFFF Else SpuRd := Voice[V].SwR And $FFFF;
      End
      Else SpuRd := 0;
    End
    Else SpuRd := SpuReg[N];
  End;
End;

Procedure SpuWr(A, V : LongInt);
Var R, Vc, I : LongInt;
Begin
  SpuSync;
  V := V And $FFFF;
  R := (A - $1F801C00) Shr 1;
  If (R >= 0) And (R < 512) Then SpuReg[R] := V;
  If R < 192 Then
  Begin
    Vc := R Shr 3;
    With Voice[Vc] Do
      Case R And 7 Of
        0 : VolL := V;
        1 : VolR := V;
        2 : Pitch := V;
        3 : Start := (V * 8) And $7FFF8;
        4 : AdsrLo := V;
        5 : AdsrHi := V;
        6 : Lvl := V And $7FFF;
        7 : Rep := (V * 8) And $7FFF8;
      End;
    Exit;
  End;
  If (A And $3FF) >= $1C0 Then
  Begin
    If (A And $3FF) < $200 Then RvReg[((A And $3FF) - $1C0) Shr 1] := V;
    Exit;
  End;
  Case A And $3FE Of
    $180 : SpuMainL := V;
    $182 : SpuMainR := V;
    $184 : SpuRvL := V;
    $186 : SpuRvR := V;
    $188 : For I := 0 To 15 Do If (V And (1 Shl I)) <> 0 Then KeyOn(I);
    $18A : For I := 0 To 7 Do If (V And (1 Shl I)) <> 0 Then KeyOn(16 + I);
    $18C : For I := 0 To 15 Do If (V And (1 Shl I)) <> 0 Then KeyOff(I);
    $18E : For I := 0 To 7 Do If (V And (1 Shl I)) <> 0 Then KeyOff(16 + I);
    $190 : SpuPmon := (SpuPmon And $FF0000) Or (V And $FFFE);
    $192 : SpuPmon := (SpuPmon And $FFFF) Or ((V And $FF) Shl 16);
    $194 : SpuNon := (SpuNon And $FF0000) Or V;
    $196 : SpuNon := (SpuNon And $FFFF) Or ((V And $FF) Shl 16);
    $198 : SpuEon := (SpuEon And $FF0000) Or V;
    $19A : SpuEon := (SpuEon And $FFFF) Or ((V And $FF) Shl 16);
    $19C, $19E : ;
    $1A2 :
      Begin
        RvBase := (V * 8) And $7FFF8;
        RvCur := RvBase;
      End;
    $1A4 : SpuIrqAddr := V;
    $1A6 : SpuTrAddr := (V * 8) And $7FFF8;
    $1A8 :
      Begin
        SpuCheckIrq(SpuTrAddr, 2);
        SpuRam^[(SpuTrAddr And $7FFFE) Shr 1] := V;
        SpuTrAddr := (SpuTrAddr + 2) And $7FFFE;
      End;
    $1AA :
      Begin
        SpuCnt := V;
        If (V And $40) = 0 Then SpuStatV := SpuStatV And Not $40;
      End;
    $1AC : SpuTrCtl := V;
    $1B0 : SpuCdL := V;
    $1B2 : SpuCdR := V;
  End;
End;

Procedure SpuDma(Addr, Words : LongInt; ToSpu : Boolean);
Var I, V : LongInt;
Begin
  SpuSync;
  For I := 0 To Words - 1 Do
  Begin
    If ToSpu Then
    Begin
      V := RamL^[(Addr And $1FFFFC) Shr 2];
      SpuCheckIrq(SpuTrAddr, 4);
      SpuRam^[(SpuTrAddr And $7FFFE) Shr 1] := V And $FFFF;
      SpuRam^[((SpuTrAddr + 2) And $7FFFE) Shr 1] := (V Shr 16) And $FFFF;
    End
    Else
    Begin
      V := SpuRam^[(SpuTrAddr And $7FFFE) Shr 1] Or (SpuRam^[((SpuTrAddr + 2) And $7FFFE) Shr 1] Shl 16);
      RamL^[(Addr And $1FFFFC) Shr 2] := V;
    End;
    SpuTrAddr := (SpuTrAddr + 4) And $7FFFE;
    Addr := Addr + 4;
  End;
End;

Procedure SpuReset;
Var I, J : LongInt;
Begin
  For I := 0 To 23 Do
    With Voice[I] Do
    Begin
      VolL := 0; VolR := 0; Pitch := 0; Start := 0; AdsrLo := 0; AdsrHi := 0; Rep := 0;
      Cur := 0; Cnt := 0; H1 := 0; H2 := 0; Phase := 4; Lvl := 0; EnvCnt := 0; Out := 0; Flags := 0;
      SwL := 0; SwR := 0; SwCntL := 0; SwCntR := 0;
      For J := 0 To 31 Do Smp[J] := 0;
    End;
  For I := 0 To 511 Do SpuReg[I] := 0;
  For I := 0 To 31 Do RvReg[I] := 0;
  SpuCnt := 0; SpuStatV := 0; SpuIrqAddr := 0; SpuTrAddr := 0; SpuTrCtl := 4;
  SpuKon := 0; SpuKoff := 0; SpuPmon := 0; SpuNon := 0; SpuEon := 0; SpuEndx := $FFFFFF;
  SpuMainL := 0; SpuMainR := 0; SpuCdL := 0; SpuCdR := 0; SpuRvL := 0; SpuRvR := 0;
  SpuMainCurL := 0; SpuMainCurR := 0; SpuMainCntL := 0; SpuMainCntR := 0;
  SpuLast := 0; SpuFrac := 0; NoiseLvl := 1; NoiseTmr := 0;
  RvBase := 0; RvCur := 0; RvOutL := 0; RvOutR := 0; RvOdd := False; CapPos := 0;
  SpuOutW := 0; SpuOutRd := 0;
End;

{ ==================================================================== }
{ MDEC : decompression des images (video) : decodage RLE, quantif.,    }
{ IDCT en entiers, conversion YUV -> RVB (24 ou 15 bits, 8 ou 4 bits)   }
{ ==================================================================== }

Const
  ZigZag : Array[0..63] Of Byte = (
    0, 1, 5, 6, 14, 15, 27, 28, 2, 4, 7, 13, 16, 26, 29, 42,
    3, 8, 12, 17, 25, 30, 41, 43, 9, 11, 18, 24, 31, 40, 44, 53,
    10, 19, 23, 32, 39, 45, 52, 54, 20, 22, 33, 38, 46, 51, 55, 60,
    21, 34, 37, 47, 50, 56, 59, 61, 35, 36, 48, 49, 57, 58, 62, 63);
  MdecInMax = 131072;                  { demi-mots de parametres }

Var
  ZagZig : Array[0..63] Of Byte;
  MdQY, MdQC : Array[0..63] Of LongInt;
  MdScale : Array[0..63] Of LongInt;
  MdIn : PWords;                       { donnees compressees (demi-mots) }
  MdInN, MdInPos : LongInt;
  MdCmd, MdParLeft, MdParKind, MdParI : LongInt;
  MdOut : Array[0..191] Of LongInt;    { un macrobloc decode }
  MdOutN, MdOutPos : LongInt;
  MdCtl : LongInt;
  MdBlk : Array[0..5, 0..63] Of LongInt;
  MdTmp : Array[0..63] Of LongInt;
  MdCurBlk : LongInt;
  MdBlocks : LongInt;

Procedure MdecInit;
Var I : LongInt;
Begin
  For I := 0 To 63 Do ZagZig[ZigZag[I]] := I;
  MdInN := 0; MdInPos := 0; MdCmd := 0; MdParLeft := 0; MdParKind := 0;
  MdOutN := 0; MdOutPos := 0; MdCtl := 0; MdCurBlk := 4;
End;

Function S10(V : LongInt) : LongInt;
Begin
  S10 := ((V And $3FF) Xor $200) - $200;
End;

{ decode un bloc 8 x 8 ; faux s'il n'y a plus de donnees }
Function RlBlock(B : LongInt; Color : Boolean) : Boolean;
Var N, K, Q, V, I : LongInt; U, X, Y : LongInt; Sum : Int64; Lo : LongInt;
Begin
  RlBlock := False;
  For I := 0 To 63 Do MdBlk[B, I] := 0;
  Repeat
    If MdInPos >= MdInN Then Exit;
    N := MdIn^[MdInPos]; Inc(MdInPos);
  Until N <> $FE00;
  K := 0;
  Q := (N Shr 10) And $3F;
  If Color Then V := S10(N) * MdQC[0] Else V := S10(N) * MdQY[0];
  While K <= 63 Do
  Begin
    If Q = 0 Then V := S10(N) * 2;
    If V > $3FF Then V := $3FF;
    If V < -$400 Then V := -$400;
    If Q > 0 Then MdBlk[B, ZagZig[K]] := V Else MdBlk[B, K] := V;
    If MdInPos >= MdInN Then Break;
    N := MdIn^[MdInPos]; Inc(MdInPos);
    K := K + ((N Shr 10) And $3F) + 1;
    If K <= 63 Then
    Begin
      If Color Then V := MdQC[K] Else V := MdQY[K];
      V := Sar(S10(N) * V * Q + 4, 3);
    End;
  End;
  { IDCT en deux passes (resultat sur 9 bits, borne a -128..127) }
  For X := 0 To 7 Do
    For Y := 0 To 7 Do
    Begin
      Lo := 0;
      For U := 0 To 7 Do Lo := Lo + MdBlk[B, U * 8 + X] * MdScale[U * 8 + Y];
      MdTmp[X + Y * 8] := Lo;
    End;
  For X := 0 To 7 Do
    For Y := 0 To 7 Do
    Begin
      Sum := 0;
      For U := 0 To 7 Do Sum := Sum + Int64(MdTmp[U + Y * 8]) * MdScale[U * 8 + X];
      Lo := LongInt(Sar64(Sum, 32)) + LongInt((Sum Shr 31) And 1);
      Lo := ((Lo And $1FF) Xor $100) - $100;
      If Lo > 127 Then Lo := 127;
      If Lo < -128 Then Lo := -128;
      MdBlk[B, X + Y * 8] := Lo;
    End;
  RlBlock := True;
End;

{ decode le macrobloc suivant dans MdOut }
Function MdecNext : Boolean;
Var
  Depth, X, Y, Q, Xx, Yy, Cr, Cb, R, G, B, Yv, I, P : LongInt;
  Px : Array[0..255] Of LongInt;
  Sg, B15 : Boolean;
Begin
  MdecNext := False;
  MdOutN := 0; MdOutPos := 0;
  Depth := (MdCmd Shr 27) And 3;
  Sg := (MdCmd And $4000000) <> 0;
  B15 := (MdCmd And $2000000) <> 0;
  If Depth >= 2 Then
  Begin
    If Not RlBlock(4, True) Then Exit;
    If Not RlBlock(5, True) Then Exit;
    For Q := 0 To 3 Do If Not RlBlock(Q, False) Then Exit;
    For Q := 0 To 3 Do
    Begin
      Xx := (Q And 1) * 8; Yy := (Q Shr 1) * 8;
      For Y := 0 To 7 Do
        For X := 0 To 7 Do
        Begin
          I := ((X + Xx) Shr 1) + ((Y + Yy) Shr 1) * 8;
          Cr := MdBlk[4, I]; Cb := MdBlk[5, I];
          R := Sar(359 * Cr + 128, 8);
          G := Sar(-88 * Cb - 183 * Cr + 128, 8);
          B := Sar(454 * Cb + 128, 8);
          Yv := MdBlk[Q, X + Y * 8];
          R := R + Yv; G := G + Yv; B := B + Yv;
          If R > 127 Then R := 127 Else If R < -128 Then R := -128;
          If G > 127 Then G := 127 Else If G < -128 Then G := -128;
          If B > 127 Then B := 127 Else If B < -128 Then B := -128;
          If Not Sg Then Begin R := R Xor $80; G := G Xor $80; B := B Xor $80; End;
          Px[(X + Xx) + (Y + Yy) * 16] := (R And $FF) Or ((G And $FF) Shl 8) Or ((B And $FF) Shl 16);
        End;
    End;
    If Depth = 2 Then
    Begin
      { 24 bits : 768 octets }
      For I := 0 To 191 Do MdOut[I] := 0;
      For I := 0 To 255 Do
      Begin
        For Q := 0 To 2 Do
        Begin
          P := I * 3 + Q;
          MdOut[P Shr 2] := MdOut[P Shr 2] Or (((Px[I] Shr (Q * 8)) And $FF) Shl ((P And 3) * 8));
        End;
      End;
      MdOutN := 192;
    End
    Else
    Begin
      For I := 0 To 127 Do
      Begin
        P := Px[I * 2];
        R := ((P And $FF) Shr 3) Or ((((P Shr 8) And $FF) Shr 3) Shl 5) Or ((((P Shr 16) And $FF) Shr 3) Shl 10);
        If B15 Then R := R Or $8000;
        P := Px[I * 2 + 1];
        G := ((P And $FF) Shr 3) Or ((((P Shr 8) And $FF) Shr 3) Shl 5) Or ((((P Shr 16) And $FF) Shr 3) Shl 10);
        If B15 Then G := G Or $8000;
        MdOut[I] := R Or (G Shl 16);
      End;
      MdOutN := 128;
    End;
  End
  Else
  Begin
    If Not RlBlock(0, False) Then Exit;
    For I := 0 To 63 Do
    Begin
      Yv := MdBlk[0, I];
      If Not Sg Then Yv := Yv Xor $80;
      Px[I] := Yv And $FF;
    End;
    If Depth = 1 Then
    Begin
      For I := 0 To 15 Do
        MdOut[I] := Px[I * 4] Or (Px[I * 4 + 1] Shl 8) Or (Px[I * 4 + 2] Shl 16) Or (Px[I * 4 + 3] Shl 24);
      MdOutN := 16;
    End
    Else
    Begin
      For I := 0 To 7 Do
      Begin
        P := 0;
        For Q := 0 To 7 Do P := P Or ((Px[I * 8 + Q] Shr 4) Shl (Q * 4));
        MdOut[I] := P;
      End;
      MdOutN := 8;
    End;
  End;
  Inc(MdBlocks);
  MdecNext := True;
End;

Procedure MdecWord(V : LongInt);
Var I : LongInt;
Begin
  If MdParLeft > 0 Then
  Begin
    Case MdParKind Of
      1 :
        Begin
          If MdInN < MdecInMax - 1 Then
          Begin
            MdIn^[MdInN] := V And $FFFF; MdIn^[MdInN + 1] := (V Shr 16) And $FFFF;
            Inc(MdInN, 2);
          End;
        End;
      2 :
        For I := 0 To 3 Do
        Begin
          If MdParI < 64 Then MdQY[MdParI] := (V Shr (I * 8)) And $FF
          Else MdQC[MdParI - 64] := (V Shr (I * 8)) And $FF;
          Inc(MdParI);
        End;
      3 :
        For I := 0 To 1 Do
        Begin
          MdScale[MdParI] := Sx16(V Shr (I * 16));
          Inc(MdParI);
        End;
    End;
    Dec(MdParLeft);
    Exit;
  End;
  MdParI := 0;
  Case (V Shr 29) And 7 Of
    1 :
      Begin
        MdCmd := V;
        MdParKind := 1;
        MdParLeft := V And $FFFF;
        MdInN := 0; MdInPos := 0; MdOutN := 0; MdOutPos := 0;
      End;
    2 :
      Begin
        MdParKind := 2;
        If (V And 1) <> 0 Then MdParLeft := 32 Else MdParLeft := 16;
      End;
    3 :
      Begin
        MdParKind := 3;
        MdParLeft := 32;
      End;
  Else
    MdParKind := 0;
  End;
End;

Function MdecOutWord : LongInt;
Begin
  If MdOutPos >= MdOutN Then
    If Not MdecNext Then
    Begin
      MdecOutWord := 0;
      Exit;
    End;
  MdecOutWord := MdOut[MdOutPos];
  Inc(MdOutPos);
End;

Function MdecStat : LongInt;
Var V : LongInt;
Begin
  V := (MdCmd And $1E000000) Shr 2;
  V := (((MdCmd Shr 27) And 3) Shl 25) Or (((MdCmd Shr 26) And 1) Shl 24) Or (((MdCmd Shr 25) And 1) Shl 23);
  If (MdOutPos >= MdOutN) And (MdInPos >= MdInN) Then V := V Or LongInt($80000000);
  If MdParLeft > 0 Then V := V Or $20000000;
  If (MdCtl And $40000000) <> 0 Then V := V Or $10000000;
  If ((MdCtl And $20000000) <> 0) And ((MdOutPos < MdOutN) Or (MdInPos < MdInN)) Then V := V Or $8000000;
  V := V Or ((MdCurBlk And 7) Shl 16) Or ((MdParLeft - 1) And $FFFF);
  MdecStat := V;
End;

Procedure MdecCtl(V : LongInt);
Begin
  If (V And LongInt($80000000)) <> 0 Then
  Begin
    MdCmd := 0; MdParLeft := 0; MdInN := 0; MdInPos := 0; MdOutN := 0; MdOutPos := 0; MdCurBlk := 4;
  End;
  MdCtl := V;
End;

Procedure MdecDmaIn(Addr, Words : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Words - 1 Do
  Begin
    MdecWord(RamL^[(Addr And $1FFFFC) Shr 2]);
    Addr := Addr + 4;
  End;
End;

Procedure MdecDmaOut(Addr, Words : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Words - 1 Do
  Begin
    RamL^[(Addr And $1FFFFC) Shr 2] := MdecOutWord;
    Addr := Addr + 4;
  End;
End;

{ ==================================================================== }
{ BIOS simule (HLE) : fonctions A0h, B0h et C0h, exceptions,            }
{ evenements, manettes, cartes memoire, fichiers "cdrom:" et "bu00:",   }
{ demarrage du CD (SYSTEM.CNF) et des executables PS-X                  }
{ ==================================================================== }

Const
  KA0Tab = $200; KC0Tab = $674; KB0Tab = $874;     { tables de sauts (comme le BIOS) }
  KStubA = $1000; KStubB = $1300; KStubC = $1480;  { une instruction 3Fh par fonction }
  KExecRet = $1500;                    { retour d'un programme lance par Exec }
  KExCB = HleKernBase;                 { 4 chaines d'interruption }
  KPCB = HleKernBase + $20;
  KTCB = HleKernBase + $30;            { 4 fils de 0C0h octets }
  KEvCB = HleKernBase + $400;          { 32 evenements de 1Ch octets }
  KDirBuf = HleKernBase + $800;
  KStack = LongInt($8000DF00);                  { pile du noyau (appels imbriques) }
  KMemLo = LongInt($8000A000); KMemHi = LongInt($8000D000);
  NEv = 32; NTcb = 4; NFd = 16;

  EV_FREE = 0; EV_DIS = $1000; EV_BUSY = $2000; EV_READY = $4000;

Var
  HleDepth : LongInt;
  HleRet : Boolean;
  HookEntryInt : LongInt;
  ClearRCnt : Array[0..3] Of Boolean;
  ClearPad, PadsOn, OldPad : Boolean;
  PadBuf, PadBufSz : Array[0..1] Of LongInt;
  OldPadDst : LongInt;
  CardPend : LongInt;                  { evenement de carte a livrer (0 : aucun) }
  CardPendN : LongInt;
  KMemPtr : LongInt;
  HeapLo, HeapHi : LongInt;
  RandSeed : LongInt;
  ExecHdr : LongInt;
  ExecSave : Array[0..4] Of LongInt;
  HleWarn : Array[0..767] Of Boolean;
  BootPath : String;
  BootStack : LongInt;
  ExeBuf : PBytes;                     { executable PS-X a lancer directement }
  ExeLen : LongInt;
  ExeWait : Boolean;                   { BIOS reel : attendre 80030000h }
  BootDone : Boolean;
  { descripteurs de fichiers }
  FdKind, FdPos, FdSize, FdLba, FdPort, FdMode : Array[0..NFd - 1] Of LongInt;
  DirPat : String;
  DirNext, DirPort : LongInt;

Function KRd(A : LongInt) : LongInt;
Begin
  KRd := BusRd(A And LongInt($FFFFFFFC), 4);
End;

Procedure KWr(A, V : LongInt);
Begin
  BusWr(A And LongInt($FFFFFFFC), V, 4);
End;

Function KRdB(A : LongInt) : LongInt;
Begin
  KRdB := BusRd(A, 1) And $FF;
End;

Procedure KWrB(A, V : LongInt);
Begin
  BusWr(A, V And $FF, 1);
End;

Function KStr(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A = 0 Then Begin KStr := ''; Exit; End;
  Repeat
    C := KRdB(A);
    Inc(A);
    If C <> 0 Then S := S + Chr(C);
  Until (C = 0) Or (Length(S) >= 250);
  KStr := S;
End;

Function Arg(N : LongInt) : LongInt;
Begin
  If N < 4 Then Arg := Gpr[4 + N] Else Arg := KRd(Gpr[29] + 16 + (N - 4) * 4);
End;

Procedure Ret(V : LongInt);
Begin
  SetRd(2, V);
  RPc := Gpr[31]; RNpc := RPc + 4;
End;

{ ---------------------------------------------------------------- }
{ appel d'une routine MIPS depuis le BIOS simule                    }
{ ---------------------------------------------------------------- }

Procedure MipsRun;
Var F : TOpProc; Guard : LongInt;
Begin
  Guard := 0;
  While (Not HleRet) And (Not CpuHalt) Do
  Begin
    CurPc := RPc;
    If (CurPc And $1F800003) = 0 Then Op := RamL^[(CurPc And $1FFFFC) Shr 2]
    Else Op := BusRd(CurPc, 4);
    RPc := RNpc;
    RNpc := RNpc + 4;
    InSlot := NxSlot;
    NxSlot := False;
    F := OpTab[(Op Shr 26) And 63];
    F;
    If DReg <> 0 Then Gpr[DReg] := DVal;
    DReg := NReg; DVal := NVal; NReg := 0;
    Gpr[0] := 0;
    Inc(Cyc, CyclesPerOp);
    Inc(Guard);
    If Guard > 20000000 Then
    Begin
      CpuHalt := True;
      HaltMsg := 'Rappel MIPS sans fin (BIOS simul'#130')';
      Log('PS1 : ' + HaltMsg);
    End;
  End;
  HleRet := False;
End;

Function MipsCall(Addr, A0, A1, A2, A3 : LongInt) : LongInt;
Var
  G : Array[0..31] Of LongInt;
  I, SPc, SNpc, SHi, SLo, SOp, SCur, SDr, SDv : LongInt;
  SIn, SNx : Boolean;
Begin
  For I := 0 To 31 Do G[I] := Gpr[I];
  SPc := RPc; SNpc := RNpc; SHi := RHi; SLo := RLo; SOp := Op; SCur := CurPc;
  SDr := DReg; SDv := DVal; SIn := InSlot; SNx := NxSlot;
  If DReg <> 0 Then Gpr[DReg] := DVal;
  DReg := 0; NReg := 0;
  Gpr[4] := A0; Gpr[5] := A1; Gpr[6] := A2; Gpr[7] := A3;
  Gpr[31] := HleRetPc;
  If HleDepth = 0 Then Gpr[29] := KStack Else Gpr[29] := Gpr[29] - $100;
  RPc := Addr; RNpc := Addr + 4; InSlot := False; NxSlot := False;
  Inc(HleDepth);
  HleRet := False;
  MipsRun;
  Dec(HleDepth);
  MipsCall := Gpr[2];
  For I := 0 To 31 Do Gpr[I] := G[I];
  RPc := SPc; RNpc := SNpc; RHi := SHi; RLo := SLo; Op := SOp; CurPc := SCur;
  DReg := SDr; DVal := SDv; InSlot := SIn; NxSlot := SNx;
End;

{ ---------------------------------------------------------------- }
{ evenements                                                        }
{ ---------------------------------------------------------------- }

Function EvA(I : LongInt) : LongInt;
Begin
  EvA := LongInt($80000000) Or (KEvCB + I * $1C);
End;

Function OpenEvent(Cl, Spec, Mode, Func : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To NEv - 1 Do
    If KRd(EvA(I) + 4) = EV_FREE Then
    Begin
      KWr(EvA(I), Cl); KWr(EvA(I) + 4, EV_DIS); KWr(EvA(I) + 8, Spec);
      KWr(EvA(I) + $C, Mode); KWr(EvA(I) + $10, Func);
      OpenEvent := LongInt($F1000000) Or I;
      Exit;
    End;
  OpenEvent := -1;
End;

Procedure DeliverEvent(Cl, Spec : LongInt);
Var I, A, F : LongInt;
Begin
  For I := 0 To NEv - 1 Do
  Begin
    A := EvA(I);
    If (KRd(A + 4) = EV_BUSY) And (KRd(A) = Cl) And (KRd(A + 8) = Spec) Then
    Begin
      If KRd(A + $C) = $2000 Then KWr(A + 4, EV_READY)
      Else If KRd(A + $C) = $1000 Then
      Begin
        F := KRd(A + $10);
        If F <> 0 Then MipsCall(F, 0, 0, 0, 0);
      End;
    End;
  End;
End;

Procedure UnDeliverEvent(Cl, Spec : LongInt);
Var I, A : LongInt;
Begin
  For I := 0 To NEv - 1 Do
  Begin
    A := EvA(I);
    If (KRd(A + 4) = EV_READY) And (KRd(A) = Cl) And (KRd(A + 8) = Spec) And (KRd(A + $C) = $2000) Then
      KWr(A + 4, EV_BUSY);
  End;
End;

Function EvIdx(H : LongInt) : LongInt;
Begin
  EvIdx := H And $FFFF;
  If (H And $FFFF) >= NEv Then EvIdx := 0;
End;

{ ---------------------------------------------------------------- }
{ cartes memoire (systeme de fichiers du BIOS)                      }
{ ---------------------------------------------------------------- }

Procedure CardEvent(Spec : LongInt);
Begin
  CardPend := Spec;
  CardPendN := 2;
End;

Function DirName(P, F : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To 19 Do
    If CardB[P]^[F * 128 + $A + I] <> 0 Then S := S + Chr(CardB[P]^[F * 128 + $A + I])
    Else Break;
  DirName := S;
End;

Procedure DirSum(P, F : LongInt);
Var I, C : LongInt;
Begin
  C := 0;
  For I := 0 To 126 Do C := C Xor CardB[P]^[F * 128 + I];
  CardB[P]^[F * 128 + 127] := C;
  CardDirty[P] := True;
End;

Function Wild(Pat, S : String) : Boolean;
Var I : LongInt;
Begin
  Wild := False;
  I := 1;
  While I <= Length(Pat) Do
  Begin
    If Pat[I] = '*' Then Begin Wild := True; Exit; End;
    If I > Length(S) Then Exit;
    If (Pat[I] <> '?') And (UpCase(Pat[I]) <> UpCase(S[I])) Then Exit;
    Inc(I);
  End;
  Wild := Length(S) = Length(Pat);
End;

Function CardFind(P : LongInt; Name : String) : LongInt;
Var F : LongInt;
Begin
  CardFind := -1;
  For F := 1 To 15 Do
    If (CardB[P]^[F * 128] = $51) And (UpStr(DirName(P, F)) = UpStr(Name)) Then
    Begin
      CardFind := F;
      Exit;
    End;
End;

{ separe "bu10:NOM" : port et nom ; "cdrom:\NOM;1" : port -1 }
Function DevSplit(S : String; Var Port : LongInt; Var Name : String) : LongInt;
Var I : LongInt; D : String;
Begin
  DevSplit := 0;
  I := Pos(':', S);
  If I = 0 Then
  Begin
    Name := S; Port := 0;
    Exit;
  End;
  D := UpStr(Copy(S, 1, I - 1));
  Name := Copy(S, I + 1, 255);
  If Copy(D, 1, 5) = 'CDROM' Then DevSplit := 1
  Else If Copy(D, 1, 2) = 'BU' Then
  Begin
    DevSplit := 2;
    Port := 0;
    If (Length(D) >= 3) And (D[3] = '1') Then Port := 1;
  End;
End;

Function FdNew : LongInt;
Var I : LongInt;
Begin
  FdNew := -1;
  For I := 0 To NFd - 1 Do
    If FdKind[I] = 0 Then
    Begin
      FdNew := I;
      Exit;
    End;
End;

Function FOpen(S : String; Mode : LongInt) : LongInt;
Var K, P, Fd, Lba, Sz, F, N, I, Nb, Prev : LongInt; Nm : String;
Begin
  FOpen := -1;
  K := DevSplit(S, P, Nm);
  Fd := FdNew;
  If Fd < 0 Then Exit;
  If K = 1 Then
  Begin
    If Not IsoFind(Nm, Lba, Sz) Then Exit;
    FdKind[Fd] := 1; FdLba[Fd] := Lba; FdSize[Fd] := Sz; FdPos[Fd] := 0; FdMode[Fd] := Mode;
    FOpen := Fd;
  End
  Else If K = 2 Then
  Begin
    If Not CardOn[P] Then Exit;
    F := CardFind(P, Nm);
    If (F < 0) And ((Mode And $200) <> 0) Then
    Begin
      { creation : Mode bits 16-31 = nombre de blocs }
      Nb := (Mode Shr 16) And $FFFF;
      If Nb = 0 Then Nb := 1;
      N := 0;
      For I := 1 To 15 Do If CardB[P]^[I * 128] In [$A0, $A1, $A2, $A3] Then Inc(N);
      If N < Nb Then Exit;
      Prev := -1; F := -1;
      For I := 1 To 15 Do
        If (Nb > 0) And (CardB[P]^[I * 128] In [$A0, $A1, $A2, $A3]) Then
        Begin
          FillChar(CardB[P]^[I * 128], 128, 0);
          If Prev < 0 Then
          Begin
            F := I;
            CardB[P]^[I * 128] := $51;
            Sz := ((Mode Shr 16) And $FFFF) * 8192;
            If Sz = 0 Then Sz := 8192;
            CardB[P]^[I * 128 + 4] := Sz And $FF; CardB[P]^[I * 128 + 5] := (Sz Shr 8) And $FF;
            CardB[P]^[I * 128 + 6] := (Sz Shr 16) And $FF;
            For N := 1 To Length(Nm) Do If N <= 20 Then CardB[P]^[I * 128 + 9 + N] := Ord(Nm[N]);
          End
          Else
          Begin
            CardB[P]^[I * 128] := $52;
            CardB[P]^[Prev * 128 + 8] := I - 1; CardB[P]^[Prev * 128 + 9] := 0;
            DirSum(P, Prev);
          End;
          CardB[P]^[I * 128 + 8] := $FF; CardB[P]^[I * 128 + 9] := $FF;
          Prev := I;
          Dec(Nb);
          DirSum(P, I);
        End;
      If (Prev > 0) And (Prev <> F) Then
      Begin
        CardB[P]^[Prev * 128] := $53;
        DirSum(P, Prev);
      End;
      FdKind[Fd] := 2; FdLba[Fd] := F; FdSize[Fd] := Sz; FdPos[Fd] := 0; FdPort[Fd] := P; FdMode[Fd] := Mode;
      CardEvent(4);
      FOpen := Fd;
      Exit;
    End;
    If F < 0 Then Exit;
    FdKind[Fd] := 2; FdLba[Fd] := F; FdPort[Fd] := P; FdPos[Fd] := 0; FdMode[Fd] := Mode;
    FdSize[Fd] := CardB[P]^[F * 128 + 4] Or (CardB[P]^[F * 128 + 5] Shl 8) Or (CardB[P]^[F * 128 + 6] Shl 16);
    CardEvent(4);
    FOpen := Fd;
  End;
End;

{ adresse dans la carte de l'octet Pos du fichier de premier bloc F }
Function CardOff(P, F, Pos0 : LongInt) : LongInt;
Var B, N : LongInt;
Begin
  B := F;
  N := Pos0 Div 8192;
  While (N > 0) And (B >= 1) And (B <= 15) Do
  Begin
    B := CardB[P]^[B * 128 + 8] + 1;
    Dec(N);
  End;
  If (B < 1) Or (B > 15) Then CardOff := -1
  Else CardOff := B * 8192 + Pos0 Mod 8192;
End;

Function FRead(Fd, Dst, Len : LongInt; Wr : Boolean) : LongInt;
Var N, Lba, O, I, A : LongInt; B : Array[0..2047] Of Byte;
Begin
  FRead := -1;
  If (Fd < 0) Or (Fd >= NFd) Or (FdKind[Fd] = 0) Then Exit;
  If FdPos[Fd] + Len > FdSize[Fd] Then Len := FdSize[Fd] - FdPos[Fd];
  If Len < 0 Then Len := 0;
  N := 0;
  If FdKind[Fd] = 1 Then
  Begin
    If Wr Then Exit;
    Lba := -1;
    While N < Len Do
    Begin
      O := (FdPos[Fd] + N) Div 2048;
      If O <> Lba Then
      Begin
        Lba := O;
        If Not IsoRead(FdLba[Fd] + Lba, B) Then Break;
      End;
      I := (FdPos[Fd] + N) Mod 2048;
      While (I < 2048) And (N < Len) Do
      Begin
        KWrB(Dst + N, B[I]);
        Inc(I); Inc(N);
      End;
    End;
  End
  Else
  Begin
    While N < Len Do
    Begin
      A := CardOff(FdPort[Fd], FdLba[Fd], FdPos[Fd] + N);
      If A < 0 Then Break;
      If Wr Then
      Begin
        CardB[FdPort[Fd]]^[A] := KRdB(Dst + N);
        CardDirty[FdPort[Fd]] := True;
      End
      Else KWrB(Dst + N, CardB[FdPort[Fd]]^[A]);
      Inc(N);
    End;
    CardEvent(4);
  End;
  FdPos[Fd] := FdPos[Fd] + N;
  FRead := N;
End;

{ entree de repertoire (structure DIRENTRY de 40 octets) }
Function DirFill(Dst : LongInt) : LongInt;
Var F, I, Sz : LongInt; S : String;
Begin
  DirFill := 0;
  While DirNext <= 15 Do
  Begin
    F := DirNext;
    Inc(DirNext);
    If CardB[DirPort]^[F * 128] = $51 Then
    Begin
      S := DirName(DirPort, F);
      If Wild(DirPat, S) Then
      Begin
        For I := 0 To 39 Do KWrB(Dst + I, 0);
        For I := 1 To Length(S) Do If I <= 20 Then KWrB(Dst + I - 1, Ord(S[I]));
        KWr(Dst + 20, $50);
        Sz := CardB[DirPort]^[F * 128 + 4] Or (CardB[DirPort]^[F * 128 + 5] Shl 8) Or (CardB[DirPort]^[F * 128 + 6] Shl 16);
        KWr(Dst + 24, Sz);
        KWr(Dst + 32, F);
        DirFill := Dst;
        Exit;
      End;
    End;
  End;
End;

{ ---------------------------------------------------------------- }
{ printf                                                            }
{ ---------------------------------------------------------------- }

Procedure TtyStr(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do TtyChar(Ord(S[I]));
End;

Function UHex(V : LongInt; Up : Boolean) : String;
Var S : String; D : LongInt;
Begin
  S := '';
  Repeat
    D := V And 15;
    If D < 10 Then S := Chr(48 + D) + S
    Else If Up Then S := Chr(55 + D) + S Else S := Chr(87 + D) + S;
    V := V Shr 4;
  Until V = 0;
  UHex := S;
End;

Function UDec(V : LongInt) : String;
Var X : Int64; S : String;
Begin
  X := U64(V);
  S := '';
  If X = 0 Then S := '0';
  While X > 0 Do
  Begin
    S := Chr(48 + LongInt(X Mod 10)) + S;
    X := X Div 10;
  End;
  UDec := S;
End;

Procedure HlePrintf;
Var Fmt, Out, S : String; I, N, W, V : LongInt; Zero, Left : Boolean;
Begin
  Fmt := KStr(Gpr[4]);
  N := 1;
  Out := '';
  I := 1;
  While I <= Length(Fmt) Do
  Begin
    If (Fmt[I] = '%') And (I < Length(Fmt)) Then
    Begin
      Inc(I);
      Zero := False; Left := False; W := 0;
      While (I <= Length(Fmt)) And (Fmt[I] In ['-', '0', '+', ' ', '#']) Do
      Begin
        If Fmt[I] = '0' Then Zero := True;
        If Fmt[I] = '-' Then Left := True;
        Inc(I);
      End;
      While (I <= Length(Fmt)) And (Fmt[I] In ['0'..'9']) Do
      Begin
        W := W * 10 + Ord(Fmt[I]) - 48;
        Inc(I);
      End;
      While (I <= Length(Fmt)) And (Fmt[I] In ['l', 'h', '.']) Do Inc(I);
      If I > Length(Fmt) Then Break;
      S := '';
      Case Fmt[I] Of
        'd', 'i' :
          Begin
            V := Arg(N); Inc(N);
            S := IStr(V);
          End;
        'u' : Begin S := UDec(Arg(N)); Inc(N); End;
        'x' : Begin S := UHex(Arg(N), False); Inc(N); End;
        'X', 'p' : Begin S := UHex(Arg(N), True); Inc(N); End;
        'c' : Begin S := Chr(Arg(N) And 255); Inc(N); End;
        's' : Begin S := KStr(Arg(N)); Inc(N); End;
        '%' : S := '%';
      Else
        S := Fmt[I];
      End;
      While Length(S) < W Do
        If Left Then S := S + ' '
        Else If Zero Then S := '0' + S
        Else S := ' ' + S;
      Out := Out + S;
    End
    Else Out := Out + Fmt[I];
    Inc(I);
    If Length(Out) > 200 Then
    Begin
      TtyStr(Out);
      Out := '';
    End;
  End;
  TtyStr(Out);
End;

{ ---------------------------------------------------------------- }
{ tas (malloc)                                                      }
{ ---------------------------------------------------------------- }

Function HMalloc(Sz : LongInt) : LongInt;
Var P, S, U : LongInt;
Begin
  HMalloc := 0;
  If (HeapLo = 0) Or (Sz <= 0) Then Exit;
  Sz := (Sz + 7) And Not 7;
  P := HeapLo;
  While P + 8 <= HeapHi Do
  Begin
    S := KRd(P); U := KRd(P + 4);
    If S <= 0 Then Exit;
    If (U = 0) And (S >= Sz + 8) Then
    Begin
      If S >= Sz + 24 Then
      Begin
        KWr(P + Sz + 8, S - Sz - 8); KWr(P + Sz + 12, 0);
        KWr(P, Sz + 8);
      End;
      KWr(P + 4, 1);
      HMalloc := P + 8;
      Exit;
    End;
    P := P + S;
  End;
End;

Procedure HFree(A : LongInt);
Var P, S, N : LongInt;
Begin
  If (A < HeapLo + 8) Or (A >= HeapHi) Then Exit;
  P := A - 8;
  KWr(P + 4, 0);
  { fusion avec les blocs libres suivants }
  P := HeapLo;
  While P + 8 <= HeapHi Do
  Begin
    S := KRd(P);
    If S <= 0 Then Exit;
    If KRd(P + 4) = 0 Then
    Begin
      N := P + S;
      While (N + 8 <= HeapHi) And (KRd(N + 4) = 0) And (KRd(N) > 0) Do
      Begin
        S := S + KRd(N);
        KWr(P, S);
        N := P + S;
      End;
    End;
    P := P + S;
  End;
End;

Procedure HInit(A, Sz : LongInt);
Begin
  HeapLo := (A + 7) And Not 7;
  HeapHi := A + Sz;
  If HeapHi - HeapLo < 16 Then Begin HeapLo := 0; Exit; End;
  KWr(HeapLo, (HeapHi - HeapLo) And Not 7);
  KWr(HeapLo + 4, 0);
End;

{ ---------------------------------------------------------------- }
{ executables                                                       }
{ ---------------------------------------------------------------- }

Procedure ExecHeader(Hdr, A0, A1 : LongInt);
Var I, B, Bs, S : LongInt;
Begin
  B := KRd(Hdr + $18); Bs := KRd(Hdr + $1C);
  I := 0;
  While I < Bs Do
  Begin
    KWr(B + I, 0);
    Inc(I, 4);
  End;
  ExecHdr := Hdr;
  ExecSave[0] := Gpr[31]; ExecSave[1] := Gpr[29]; ExecSave[2] := Gpr[30]; ExecSave[3] := Gpr[28]; ExecSave[4] := Gpr[16];
  S := KRd(Hdr + $20);
  If S <> 0 Then
  Begin
    Gpr[29] := S + KRd(Hdr + $24);
    Gpr[30] := Gpr[29];
  End;
  Gpr[28] := KRd(Hdr + 4);
  Gpr[31] := LongInt($80000000) Or KExecRet;
  Gpr[4] := A0; Gpr[5] := A1;
  RPc := KRd(Hdr); RNpc := RPc + 4;
  DReg := 0; NReg := 0;
End;

{ charge un fichier PS-X EXE du disque ; Hdr recoit l'en-tete (exec) }
Function LoadFromCd(Path : String; Hdr : LongInt) : Boolean;
Var Fd, I, Dst, Sz : LongInt; B : Array[0..2047] Of Byte; P : LongInt; Nm : String;
Begin
  LoadFromCd := False;
  If DevSplit(Path, P, Nm) <> 1 Then Nm := Path;
  Fd := FOpen('cdrom:' + Nm, 1);
  If Fd < 0 Then
  Begin
    Log('PS1 : fichier introuvable sur le disque : ' + Path);
    Exit;
  End;
  If Not IsoRead(FdLba[Fd], B) Then Begin FdKind[Fd] := 0; Exit; End;
  If (B[0] <> Ord('P')) Or (B[1] <> Ord('S')) Or (B[3] <> Ord('X')) Then
  Begin
    Log('PS1 : ce n''est pas un executable PS-X : ' + Path);
    FdKind[Fd] := 0;
    Exit;
  End;
  For I := 0 To $3B Do KWrB(Hdr + I, B[$10 + I]);
  Dst := Le32(B, $18); Sz := Le32(B, $1C);
  FdPos[Fd] := 2048;
  FRead(Fd, Dst, Sz, False);
  FdKind[Fd] := 0;
  Log('PS1 : charge ' + Path + ' (' + IStr(Sz) + ' octets en ' + Hx(Dst, 8) + ', d'#130'part ' + Hx(Le32(B, $10), 8) + ')');
  LoadFromCd := True;
End;

{ copie un executable deja en memoire (ExeBuf) dans la RAM }
Function LoadExeBuf(Hdr : LongInt) : Boolean;
Var I, Dst, Sz : LongInt;
Begin
  LoadExeBuf := False;
  If (ExeBuf = Nil) Or (ExeLen < $800) Then Exit;
  For I := 0 To $3B Do KWrB(Hdr + I, ExeBuf^[$10 + I]);
  Dst := Le32(ExeBuf^, $18); Sz := Le32(ExeBuf^, $1C);
  If Sz > ExeLen - $800 Then Sz := ExeLen - $800;
  For I := 0 To Sz - 1 Do RamB^[(Dst + I) And $1FFFFF] := ExeBuf^[$800 + I];
  LoadExeBuf := True;
End;

{ ---------------------------------------------------------------- }
{ structures du noyau                                               }
{ ---------------------------------------------------------------- }

Procedure HleInitKernel;
Var I : LongInt;
Begin
  For I := 0 To 191 Do
  Begin
    RamL^[(KA0Tab + I * 4) Shr 2] := LongInt($80000000) Or (KStubA + I * 4);
    RamL^[(KStubA + I * 4) Shr 2] := LongInt($FC000000) Or ($100 + I);
  End;
  For I := 0 To 95 Do
  Begin
    RamL^[(KB0Tab + I * 4) Shr 2] := LongInt($80000000) Or (KStubB + I * 4);
    RamL^[(KStubB + I * 4) Shr 2] := LongInt($FC000000) Or ($200 + I);
  End;
  For I := 0 To 31 Do
  Begin
    RamL^[(KC0Tab + I * 4) Shr 2] := LongInt($80000000) Or (KStubC + I * 4);
    RamL^[(KStubC + I * 4) Shr 2] := LongInt($FC000000) Or ($300 + I);
  End;
  RamL^[KExecRet Shr 2] := LongInt($FC000006);
  { vecteurs }
  For I := $80 To $BC Do If (I And 3) = 0 Then RamL^[I Shr 2] := 0;
  RamL^[$80 Shr 2] := LongInt($FC000003);
  RamL^[$A0 Shr 2] := LongInt($FC000000);
  RamL^[$B0 Shr 2] := LongInt($FC000001);
  RamL^[$C0 Shr 2] := LongInt($FC000002);
  { table des tables (100h) }
  For I := 0 To 31 Do RamL^[($100 Shr 2) + I] := 0;
  RamL^[$100 Shr 2] := LongInt($80000000) Or KExCB; RamL^[$104 Shr 2] := $20;
  RamL^[$108 Shr 2] := LongInt($80000000) Or KPCB; RamL^[$10C Shr 2] := 4;
  RamL^[$110 Shr 2] := LongInt($80000000) Or KTCB; RamL^[$114 Shr 2] := NTcb * $C0;
  RamL^[$120 Shr 2] := LongInt($80000000) Or KEvCB; RamL^[$124 Shr 2] := NEv * $1C;
  For I := 0 To ($800 Shr 2) - 1 Do RamL^[(HleKernBase Shr 2) + I] := 0;
  RamL^[KPCB Shr 2] := LongInt($80000000) Or KTCB;
  RamL^[KTCB Shr 2] := $4000;
  For I := 1 To NTcb - 1 Do RamL^[(KTCB + I * $C0) Shr 2] := $1000;
  For I := 0 To NFd - 1 Do FdKind[I] := 0;
  HookEntryInt := 0;
  For I := 0 To 3 Do ClearRCnt[I] := True;
  ClearPad := True; PadsOn := False; OldPad := False;
  CardPend := 0; CardPendN := 0;
  KMemPtr := KMemLo;
  HeapLo := 0; HeapHi := 0;
  RandSeed := 1;
  HleDepth := 0; HleRet := False;
  For I := 0 To 767 Do HleWarn[I] := False;
  { BIOS simule : vecteurs de la ROM }
  For I := 0 To (BiosSize Shr 2) - 1 Do BiosL^[I] := 0;
  BiosL^[0] := LongInt($FC000005);
  BiosL^[$180 Shr 2] := LongInt($FC000003);
  BiosL^[(HleRetPc And $7FFFF) Shr 2] := LongInt($FC000004);
End;

Function CurTcb : LongInt;
Begin
  CurTcb := RamL^[KPCB Shr 2];
End;

Procedure SaveRegs(T : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 31 Do KWr(T + 8 + I * 4, Gpr[I]);
  KWr(T + $88, C0Epc); KWr(T + $8C, RHi); KWr(T + $90, RLo); KWr(T + $94, C0Sr); KWr(T + $98, C0Cause);
End;

Procedure RestoreRegs(T : LongInt);
Var I : LongInt;
Begin
  For I := 1 To 31 Do Gpr[I] := KRd(T + 8 + I * 4);
  RHi := KRd(T + $8C); RLo := KRd(T + $90);
  C0Sr := KRd(T + $94);
  C0Sr := (C0Sr And Not $F) Or ((C0Sr Shr 2) And $F);
  RPc := KRd(T + $88); RNpc := RPc + 4;
  DReg := 0; NReg := 0;
  InSlot := False; NxSlot := False;
  IsoC := (C0Sr And $10000) <> 0;
  IrqCheck;
End;

Procedure ReturnFromException;
Begin
  RestoreRegs(CurTcb);
End;

{ lecture des manettes au retour vertical (StartPad) }
Procedure HlePadRead;
Var P, B, I : LongInt;
Begin
  For P := 0 To 1 Do
  Begin
    B := PadBuf[P];
    If B = 0 Then Continue;
    If PadType[P] = 0 Then
    Begin
      KWrB(B, $FF);
      Continue;
    End;
    KWrB(B, 0);
    KWrB(B + 1, PadId(P));
    KWrB(B + 2, PadWord(P) And $FF);
    KWrB(B + 3, PadWord(P) Shr 8);
    If PadAnalog[P] And (PadBufSz[P] >= 8) Then
      For I := 0 To 3 Do KWrB(B + 4 + I, PadAx[P, I]);
  End;
  If OldPad And (OldPadDst <> 0) Then
    KWr(OldPadDst, (PadBtn[0] And $FFFF) Or ((PadBtn[1] And $FFFF) Shl 16));
End;

{ ---------------------------------------------------------------- }
{ gestionnaire d'exceptions (vecteur 80000080h)                     }
{ ---------------------------------------------------------------- }

Procedure HleException;
Var Code, T, Pr, E, F1, F2, V, I, W, Pend : LongInt;
Begin
  Code := (C0Cause Shr 2) And 31;
  If Code = EX_SYS Then
  Begin
    Case Gpr[4] Of
      1 :
        Begin
          { EnterCriticalSection : interruptions coupees }
          If (C0Sr And $404) = $404 Then Gpr[2] := 1 Else Gpr[2] := 0;
          C0Sr := C0Sr And Not $404;
        End;
      2 : C0Sr := C0Sr Or $404;
    End;
    T := C0Epc + 4;
    If (C0Cause And LongInt($80000000)) <> 0 Then T := C0Epc + 8;
    C0Sr := (C0Sr And Not $F) Or ((C0Sr Shr 2) And $F);
    RPc := T; RNpc := T + 4;
    InSlot := False; NxSlot := False;
    IsoC := (C0Sr And $10000) <> 0;
    IrqCheck;
    Exit;
  End;
  If Code <> EX_INT Then
  Begin
    CpuHalt := True;
    HaltMsg := 'Exception ' + IStr(Code) + ' non g'#130'r'#130'e en ' + Hx(C0Epc, 8) + ' (BadVaddr ' + Hx(C0Bad, 8) + ')';
    Log('PS1 : ' + HaltMsg);
    Exit;
  End;
  T := CurTcb;
  SaveRegs(T);
  { commande de la GTE deja executee : ne pas la refaire }
  W := KRd(C0Epc);
  If ((W Shr 25) And $7F) = $25 Then KWr(T + $88, C0Epc + 4);
  { chaines installees par SysEnqIntRP }
  For Pr := 0 To 3 Do
  Begin
    E := KRd(LongInt($80000000) Or (KExCB + Pr * 8));
    I := 0;
    While (E <> 0) And (I < 32) And Not CpuHalt Do
    Begin
      F1 := KRd(E + 8); F2 := KRd(E + 4);
      V := 0;
      If F1 <> 0 Then V := MipsCall(F1, 0, 0, 0, 0);
      If (V <> 0) And (F2 <> 0) Then MipsCall(F2, V, 0, 0, 0);
      E := KRd(E);
      Inc(I);
    End;
  End;
  { gestionnaires internes : compteurs et retour vertical }
  Pend := IStat And IMask;
  If (Pend And 1) <> 0 Then
  Begin
    If PadsOn Then HlePadRead;
    If CardPendN > 0 Then
    Begin
      Dec(CardPendN);
      If CardPendN = 0 Then
      Begin
        DeliverEvent(LongInt($F4000001), CardPend);
        DeliverEvent(LongInt($F0000011), CardPend);
        CardPend := 0;
      End;
    End;
    DeliverEvent(LongInt($F2000003), 2);
    If ClearRCnt[3] Or (PadsOn And ClearPad) Then IStat := IStat And Not 1;
  End;
  For I := 0 To 2 Do
    If (Pend And ($10 Shl I)) <> 0 Then
    Begin
      DeliverEvent(LongInt($F2000000) + I, 2);
      If ClearRCnt[I] Then IStat := IStat And Not ($10 Shl I);
    End;
  IrqCheck;
  If CpuHalt Then Exit;
  If HookEntryInt <> 0 Then
  Begin
    { sortie personnalisee : longjmp vers le tampon de SetCustomExitFromException }
    E := HookEntryInt;
    Gpr[31] := KRd(E); Gpr[29] := KRd(E + 4); Gpr[30] := KRd(E + 8);
    For I := 0 To 7 Do Gpr[16 + I] := KRd(E + 12 + I * 4);
    Gpr[28] := KRd(E + 44);
    Gpr[2] := 1;
    RPc := Gpr[31]; RNpc := RPc + 4;
    DReg := 0; NReg := 0; InSlot := False; NxSlot := False;
  End
  Else ReturnFromException;
End;

{ ---------------------------------------------------------------- }
{ demarrage                                                         }
{ ---------------------------------------------------------------- }

Procedure HleHalt(S : String);
Begin
  CpuHalt := True;
  HaltMsg := S;
  Log('PS1 : ' + S);
End;

Function ParseCnf(Var Path : String; Var Stack : LongInt) : Boolean;
Var Lba, Sz, I, P, C : LongInt; B : Array[0..2047] Of Byte; S, L, K, V : String;
Begin
  ParseCnf := False;
  Path := ''; Stack := LongInt($801FFF00);
  If Not IsoFind('SYSTEM.CNF', Lba, Sz) Then
  Begin
    If IsoFind('PSX.EXE', Lba, Sz) Then
    Begin
      Path := 'cdrom:\PSX.EXE;1';
      ParseCnf := True;
    End;
    Exit;
  End;
  If Not IsoRead(Lba, B) Then Exit;
  If Sz > 2047 Then Sz := 2047;
  S := '';
  For I := 0 To Sz Do
  Begin
    If (I = Sz) Or (B[I] = 10) Or (B[I] = 13) Then
    Begin
      P := Pos('=', S);
      If P > 0 Then
      Begin
        K := UpStr(Copy(S, 1, P - 1)); V := Copy(S, P + 1, 255);
        While (Length(K) > 0) And (K[Length(K)] = ' ') Do Delete(K, Length(K), 1);
        While (Length(K) > 0) And (K[1] = ' ') Do Delete(K, 1, 1);
        While (Length(V) > 0) And (V[1] = ' ') Do Delete(V, 1, 1);
        While (Length(V) > 0) And (V[Length(V)] = ' ') Do Delete(V, Length(V), 1);
        If K = 'BOOT' Then Path := V
        Else If K = 'STACK' Then
        Begin
          C := 0;
          For P := 1 To Length(V) Do
            Case UpCase(V[P]) Of
              '0'..'9' : C := C * 16 + Ord(V[P]) - 48;
              'A'..'F' : C := C * 16 + Ord(UpCase(V[P])) - 55;
            End;
          If C <> 0 Then Stack := C;
        End;
      End;
      S := '';
    End
    Else If B[I] >= 32 Then S := S + Chr(B[I]);
  End;
  L := Path;
  ParseCnf := Path <> '';
  If L = '' Then;
End;

Procedure HleBoot;
Var Hdr : LongInt;
Begin
  HleInitKernel;
  IStat := 0; IMask := 0;
  C0Sr := $40000401;
  IsoC := False;
  IrqCheck;
  Hdr := LongInt($80000000) Or (KDirBuf + $100);
  CdStat := 2;
  If (ExeBuf <> Nil) And (ExeLen > 0) Then
  Begin
    If Not LoadExeBuf(Hdr) Then
    Begin
      HleHalt('Ex'#130'cutable PS-X invalide.');
      Exit;
    End;
    ExecHeader(Hdr, 0, 0);
    If KRd(Hdr + $20) = 0 Then Begin Gpr[29] := LongInt($801FFF00); Gpr[30] := Gpr[29]; End;
    Log('PS1 : BIOS simul'#130' : lancement de l''ex'#130'cutable en ' + Hx(RPc, 8));
    BootDone := True;
    Exit;
  End;
  If DiscKind = 0 Then
  Begin
    HleHalt('Aucun disque ni ex'#130'cutable : ouvrez une image de CD.');
    Exit;
  End;
  If Not ParseCnf(BootPath, BootStack) Then
  Begin
    HleHalt('Disque sans SYSTEM.CNF ni PSX.EXE (pas un disque de PS1 ?)');
    Exit;
  End;
  Log('PS1 : SYSTEM.CNF : BOOT = ' + BootPath + ', STACK = ' + Hx(BootStack, 8));
  If Not LoadFromCd(BootPath, Hdr) Then
  Begin
    HleHalt('Impossible de charger ' + BootPath);
    Exit;
  End;
  KWr(Hdr + $20, BootStack); KWr(Hdr + $24, 0);
  ExecHeader(Hdr, 1, 0);
  BootDone := True;
End;

{ ---------------------------------------------------------------- }
{ fonctions A0h                                                     }
{ ---------------------------------------------------------------- }

Procedure Unimpl(N : LongInt);
Begin
  If Not HleWarn[N] Then
  Begin
    HleWarn[N] := True;
    Log('PS1 : BIOS simul'#130' : fonction ' + Chr(64 + (N Shr 8)) + '0:' + Hx(N And 255, 2) + 'h non prise en charge');
  End;
  Ret(0);
End;

Function KStrLen(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  If A <> 0 Then
    While (KRdB(A + N) <> 0) And (N < $100000) Do Inc(N);
  KStrLen := N;
End;

Function StrToL(A, Base : LongInt; Var EndP : LongInt) : LongInt;
Var V, D, C : LongInt; Neg : Boolean;
Begin
  V := 0; Neg := False;
  While KRdB(A) In [32, 9, 10, 13] Do Inc(A);
  If KRdB(A) = Ord('-') Then Begin Neg := True; Inc(A); End
  Else If KRdB(A) = Ord('+') Then Inc(A);
  If (Base = 0) Or (Base = 16) Then
    If (KRdB(A) = Ord('0')) And (KRdB(A + 1) In [Ord('x'), Ord('X')]) Then
    Begin
      Base := 16; Inc(A, 2);
    End;
  If Base = 0 Then
  Begin
    If KRdB(A) = Ord('0') Then Base := 8 Else Base := 10;
  End;
  Repeat
    C := KRdB(A);
    If (C >= 48) And (C <= 57) Then D := C - 48
    Else If (C >= 97) And (C <= 122) Then D := C - 87
    Else If (C >= 65) And (C <= 90) Then D := C - 55
    Else D := 99;
    If D < Base Then
    Begin
      V := V * Base + D;
      Inc(A);
    End;
  Until D >= Base;
  EndP := A;
  If Neg Then V := -V;
  StrToL := V;
End;

Procedure HleA0(N : LongInt);
Var A, B, C, I, V, E, X : LongInt; S : String;
Begin
  A := Gpr[4]; B := Gpr[5]; C := Gpr[6];
  Case N Of
    $00 : Ret(FOpen(KStr(A), B));
    $01 :
      Begin
        If (A >= 0) And (A < NFd) And (FdKind[A] <> 0) Then
        Begin
          Case C Of
            0 : FdPos[A] := B;
            1 : FdPos[A] := FdPos[A] + B;
            2 : FdPos[A] := FdSize[A] + B;
          End;
          Ret(FdPos[A]);
        End
        Else Ret(-1);
      End;
    $02 : Ret(FRead(A, B, C, False));
    $03 :
      If (A = 1) Or (A = 0) Then
      Begin
        For I := 0 To C - 1 Do TtyChar(KRdB(B + I));
        Ret(C);
      End
      Else Ret(FRead(A, B, C, True));
    $04 :
      Begin
        If (A >= 0) And (A < NFd) Then FdKind[A] := 0;
        Ret(A);
      End;
    $05 : Ret(0);
    $06, $3A : HleHalt('Le programme s''est termin'#130' (exit ' + IStr(A) + ').');
    $07 : Ret(Ord(A < 2));
    $08, $3B : Ret(-1);
    $09 : Begin TtyChar(A); Ret(A); End;
    $3C : Begin TtyChar(A); Ret(A); End;
    $0A :
      Begin
        If (A >= 48) And (A <= 57) Then Ret(A - 48)
        Else If (A >= 97) And (A <= 122) Then Ret(A - 87)
        Else If (A >= 65) And (A <= 90) Then Ret(A - 55)
        Else Ret(9999999);
      End;
    $0C, $0D :
      Begin
        V := StrToL(A, C, E);
        If B <> 0 Then KWr(B, E);
        Ret(V);
      End;
    $0E, $0F : Ret(Abs(A));
    $10, $11 : Ret(StrToL(A, 10, E));
    $12 :
      Begin
        V := StrToL(A, 10, E);
        KWr(B, V);
        Ret(E);
      End;
    $13 :
      Begin
        KWr(A, Gpr[31]); KWr(A + 4, Gpr[29]); KWr(A + 8, Gpr[30]);
        For I := 0 To 7 Do KWr(A + 12 + I * 4, Gpr[16 + I]);
        KWr(A + 44, Gpr[28]);
        Ret(0);
      End;
    $14 :
      Begin
        Gpr[31] := KRd(A); Gpr[29] := KRd(A + 4); Gpr[30] := KRd(A + 8);
        For I := 0 To 7 Do Gpr[16 + I] := KRd(A + 12 + I * 4);
        Gpr[28] := KRd(A + 44);
        Ret(B);
      End;
    $15, $16 :
      Begin
        I := KStrLen(A); V := 0;
        While (KRdB(B + V) <> 0) And ((N = $15) Or (V < C)) Do
        Begin
          KWrB(A + I + V, KRdB(B + V));
          Inc(V);
        End;
        KWrB(A + I + V, 0);
        Ret(A);
      End;
    $17, $18 :
      Begin
        I := 0; V := 0;
        If (A = 0) Or (B = 0) Then V := Ord(A <> 0) - Ord(B <> 0)
        Else
          Repeat
            If (N = $18) And (I >= C) Then Break;
            V := KRdB(A + I) - KRdB(B + I);
            If (V <> 0) Or (KRdB(A + I) = 0) Then Break;
            Inc(I);
          Until False;
        Ret(V);
      End;
    $19 :
      Begin
        I := 0;
        If (A <> 0) And (B <> 0) Then
          Repeat
            V := KRdB(B + I);
            KWrB(A + I, V);
            Inc(I);
          Until V = 0;
        Ret(A);
      End;
    $1A :
      Begin
        V := 1;
        For I := 0 To C - 1 Do
        Begin
          If V <> 0 Then V := KRdB(B + I);
          KWrB(A + I, V);
        End;
        Ret(A);
      End;
    $1B : Ret(KStrLen(A));
    $1C, $1E :
      Begin
        I := 0; V := 0;
        Repeat
          E := KRdB(A + I);
          If E = (B And 255) Then Begin V := A + I; Break; End;
          Inc(I);
        Until E = 0;
        Ret(V);
      End;
    $1D, $1F :
      Begin
        I := 0; V := 0;
        Repeat
          E := KRdB(A + I);
          If E = (B And 255) Then V := A + I;
          Inc(I);
        Until E = 0;
        Ret(V);
      End;
    $24 :
      Begin
        S := KStr(B);
        I := 0; V := 0;
        While (V = 0) And (KRdB(A + I) <> 0) Do
        Begin
          X := 1;
          For E := 1 To Length(S) Do If KRdB(A + I + E - 1) <> Ord(S[E]) Then X := 0;
          If X = 1 Then V := A + I;
          Inc(I);
        End;
        Ret(V);
      End;
    $25 : If (A >= 97) And (A <= 122) Then Ret(A - 32) Else Ret(A);
    $26 : If (A >= 65) And (A <= 90) Then Ret(A + 32) Else Ret(A);
    $27 :
      Begin
        For I := 0 To C - 1 Do KWrB(B + I, KRdB(A + I));
        Ret(B);
      End;
    $28 :
      Begin
        For I := 0 To B - 1 Do KWrB(A + I, 0);
        Ret(A);
      End;
    $29, $2D :
      Begin
        V := 0;
        For I := 0 To C - 1 Do
        Begin
          V := KRdB(A + I) - KRdB(B + I);
          If V <> 0 Then Break;
        End;
        Ret(V);
      End;
    $2A :
      Begin
        If ((A Or B Or C) And 3) = 0 Then
        Begin
          I := 0;
          While I < C Do Begin KWr(A + I, KRd(B + I)); Inc(I, 4); End;
        End
        Else For I := 0 To C - 1 Do KWrB(A + I, KRdB(B + I));
        Ret(A);
      End;
    $2B :
      Begin
        For I := 0 To C - 1 Do KWrB(A + I, B);
        Ret(A);
      End;
    $2C :
      Begin
        If ULt(A, B) Then For I := 0 To C - 1 Do KWrB(A + I, KRdB(B + I))
        Else For I := C - 1 DownTo 0 Do KWrB(A + I, KRdB(B + I));
        Ret(A);
      End;
    $2E :
      Begin
        V := 0;
        For I := 0 To C - 1 Do If KRdB(A + I) = (B And 255) Then Begin V := A + I; Break; End;
        Ret(V);
      End;
    $2F :
      Begin
        RandSeed := RandSeed * $41C64E6D + $3039;
        Ret((RandSeed Shr 16) And $7FFF);
      End;
    $30 : Begin RandSeed := A; Ret(0); End;
    $31 :
      Begin
        { qsort(base, n, size, cmp) : tri par insertion }
        For I := 1 To B - 1 Do
        Begin
          V := I;
          While (V > 0) And (MipsCall(Gpr[7], A + (V - 1) * C, A + V * C, 0, 0) > 0) Do
          Begin
            For E := 0 To C - 1 Do
            Begin
              X := KRdB(A + (V - 1) * C + E);
              KWrB(A + (V - 1) * C + E, KRdB(A + V * C + E));
              KWrB(A + V * C + E, X);
            End;
            Dec(V);
          End;
        End;
        Ret(0);
      End;
    $33 : Ret(HMalloc(A));
    $34 : Begin HFree(A); Ret(0); End;
    $37 :
      Begin
        V := HMalloc(A * B);
        If V <> 0 Then For I := 0 To A * B - 1 Do KWrB(V + I, 0);
        Ret(V);
      End;
    $38 :
      Begin
        V := HMalloc(B);
        If (V <> 0) And (A <> 0) Then
        Begin
          E := KRd(A - 8) - 8;
          If E > B Then E := B;
          For I := 0 To E - 1 Do KWrB(V + I, KRdB(A + I));
          HFree(A);
        End;
        Ret(V);
      End;
    $39 : Begin HInit(A, B); Ret(0); End;
    $3D :
      Begin
        KWrB(A, 0);
        Ret(A);
      End;
    $3E : Begin TtyStr(KStr(A)); TtyChar(10); Ret(1); End;
    $3F : Begin HlePrintf; Ret(1); End;
    $40 : HleHalt('Exception non r'#130'solue (BIOS simul'#130').');
    $41 : Ret(0);
    $42 : Ret(Ord(LoadFromCd(KStr(A), B)));
    $43 : ExecHeader(A, B, C);
    $44 : Ret(0);
    $45 : Ret(0);
    $46, $47 :
      Begin
        V := Arg(4);
        Gp0(LongInt($A0000000));
        Gp0((A And $FFFF) Or (B Shl 16));
        Gp0((C And $FFFF) Or (Gpr[7] Shl 16));
        I := (C * Gpr[7] + 1) Div 2;
        For E := 0 To I - 1 Do Gp0(KRd(V + E * 4));
        Ret(0);
      End;
    $48 : Begin Gp1(A); Ret(0); End;
    $49 : Begin Gp0(A); Ret(0); End;
    $4A :
      Begin
        For I := 0 To B - 1 Do Gp0(KRd(A + I * 4));
        Ret(0);
      End;
    $4B : Begin DmaGpuList(A); Ret(0); End;
    $4C : Ret(0);
    $4D : Ret(GpuStat);
    $4E : Ret(0);
    $51 :
      Begin
        V := LongInt($80000000) Or (KDirBuf + $180);
        If LoadFromCd(KStr(A), V) Then
        Begin
          KWr(V + $20, B); KWr(V + $24, C);
          ExecHeader(V, 1, 0);
        End
        Else Ret(0);
      End;
    $52 : Ret(KStack);
    $54, $71 : Ret(1);
    $55, $70 : Ret(1);
    $56, $72 : Ret(0);
    $9C : Ret(0);
    $9D : Ret(0);
    $9F : Ret(0);
    $A0 : HleBoot;
    $A1 : HleHalt('SystemError (BIOS simul'#130')');
    $A4 :
      Begin
        If IsoFind(KStr(A), V, E) Then Ret(V) Else Ret(0);
      End;
    $A5 :
      Begin
        For I := 0 To A - 1 Do
        Begin
          V := (C + I * 2048);
          FdKind[NFd - 1] := 1; FdLba[NFd - 1] := B; FdSize[NFd - 1] := A * 2048; FdPos[NFd - 1] := I * 2048;
          FRead(NFd - 1, V, 2048, False);
          FdKind[NFd - 1] := 0;
        End;
        Ret(A);
      End;
    $A6 : Ret(CdStatByte);
    $AB :
      Begin
        If CardOn[A Shr 4 And 1] Then CardEvent(4) Else CardEvent($100);
        Ret(1);
      End;
    $AC : Begin CardEvent(4); Ret(1); End;
    $AD : Ret(0);
    $B4 : If A = 2 Then Ret(2) Else Ret(0);
  Else
    Unimpl($100 + N);
  End;
End;

{ ---------------------------------------------------------------- }
{ fonctions B0h                                                     }
{ ---------------------------------------------------------------- }

Procedure HleB0(N : LongInt);
Var A, B, C, I, V, E, P : LongInt; S : String;
Begin
  A := Gpr[4]; B := Gpr[5]; C := Gpr[6];
  Case N Of
    $00 :
      Begin
        V := KMemPtr;
        If KMemPtr + ((A + 3) And Not 3) > KMemHi Then Ret(0)
        Else
        Begin
          KMemPtr := KMemPtr + ((A + 3) And Not 3);
          Ret(V);
        End;
      End;
    $01 : Ret(0);
    $02 :
      If (A >= 0) And (A <= 2) Then
      Begin
        V := $48;
        If (C And $10) <> 0 Then V := $49;
        If (C And 1) = 0 Then V := V Or $100;
        If (C And $1000) <> 0 Then V := V Or $10;
        IoWr($1F801104 + A * 16, 0, 2);
        IoWr($1F801108 + A * 16, B, 2);
        IoWr($1F801104 + A * 16, V, 2);
        Ret(1);
      End
      Else Ret(0);
    $03 :
      If (A >= 0) And (A <= 2) Then Ret(IoRd($1F801100 + A * 16, 2) And $FFFF) Else Ret(0);
    $04 :
      Begin
        If (A >= 0) And (A <= 2) Then IMask := IMask Or ($10 Shl A)
        Else If A = 3 Then IMask := IMask Or 1;
        IrqCheck;
        Ret(1);
      End;
    $05 :
      Begin
        If (A >= 0) And (A <= 2) Then IMask := IMask And Not ($10 Shl A)
        Else If A = 3 Then IMask := IMask And Not 1;
        IrqCheck;
        Ret(1);
      End;
    $06 :
      Begin
        If (A >= 0) And (A <= 2) Then IoWr($1F801100 + A * 16, 0, 2);
        Ret(1);
      End;
    $07 : Begin DeliverEvent(A, B); Ret(1); End;
    $08 : Ret(OpenEvent(A, B, C, Gpr[7]));
    $09 :
      Begin
        KWr(EvA(EvIdx(A)) + 4, EV_FREE);
        Ret(1);
      End;
    $0A :
      Begin
        E := EvA(EvIdx(A)) + 4;
        V := KRd(E);
        If V = EV_READY Then
        Begin
          KWr(E, EV_BUSY);
          Ret(1);
        End
        Else If V = EV_BUSY Then
        Begin
          { attente : on refait l'appel ; le temps passe jusqu'a la fin
            de la ligne (rien d'autre ne peut arriver d'ici la) }
          RPc := CurPc; RNpc := RPc + 4;
          If Cyc < CyTil Then Cyc := CyTil;
        End
        Else Ret(0);
      End;
    $0B :
      Begin
        E := EvA(EvIdx(A)) + 4;
        If KRd(E) = EV_READY Then
        Begin
          KWr(E, EV_BUSY);
          Ret(1);
        End
        Else
        Begin
          Ret(0);
          { boucle d'attente (VSync...) : on saute au bout de la ligne
            au lieu d'imiter chaque appel }
          If Cyc < CyTil Then Cyc := CyTil;
        End;
      End;
    $0C :
      Begin
        E := EvA(EvIdx(A)) + 4;
        If KRd(E) <> EV_FREE Then KWr(E, EV_BUSY);
        Ret(1);
      End;
    $0D :
      Begin
        E := EvA(EvIdx(A)) + 4;
        If KRd(E) <> EV_FREE Then KWr(E, EV_DIS);
        Ret(1);
      End;
    $0E :
      Begin
        V := -1;
        For I := 1 To NTcb - 1 Do
          If (V < 0) And (KRd(LongInt($80000000) Or (KTCB + I * $C0)) <> $4000) Then
          Begin
            E := LongInt($80000000) Or (KTCB + I * $C0);
            KWr(E, $4000);
            KWr(E + $88, A); KWr(E + 8 + 29 * 4, B); KWr(E + 8 + 30 * 4, B); KWr(E + 8 + 28 * 4, C);
            KWr(E + $94, $40000404);
            V := LongInt($FF000000) Or I;
          End;
        Ret(V);
      End;
    $0F :
      Begin
        KWr(LongInt($80000000) Or (KTCB + (A And 3) * $C0), $1000);
        Ret(1);
      End;
    $10 :
      Begin
        { ChangeThread : sauvegarde du fil courant, reprise de l'autre }
        E := LongInt($80000000) Or (KTCB + (A And 3) * $C0);
        Gpr[2] := 1;
        P := CurTcb;
        For I := 0 To 31 Do KWr(P + 8 + I * 4, Gpr[I]);
        KWr(P + $88, Gpr[31]); KWr(P + $8C, RHi); KWr(P + $90, RLo); KWr(P + $94, C0Sr);
        RamL^[KPCB Shr 2] := E;
        For I := 1 To 31 Do Gpr[I] := KRd(E + 8 + I * 4);
        RHi := KRd(E + $8C); RLo := KRd(E + $90);
        C0Sr := KRd(E + $94);
        RPc := KRd(E + $88); RNpc := RPc + 4;
        DReg := 0; NReg := 0;
        IrqCheck;
      End;
    $11 : Begin RPc := 0; RNpc := 4; End;
    $12 :
      Begin
        PadBuf[0] := A; PadBufSz[0] := B; PadBuf[1] := C; PadBufSz[1] := Gpr[7];
        For I := 0 To B - 1 Do KWrB(A + I, $FF);
        For I := 0 To Gpr[7] - 1 Do KWrB(C + I, $FF);
        Ret(1);
      End;
    $13 :
      Begin
        PadsOn := True;
        IMask := IMask Or 1;
        IrqCheck;
        Ret(1);
      End;
    $14 : Begin PadsOn := False; Ret(1); End;
    $15 :
      Begin
        OldPad := True; OldPadDst := B; PadsOn := True;
        IMask := IMask Or 1;
        IrqCheck;
        Ret(1);
      End;
    $16 : Ret((PadBtn[0] And $FFFF) Or ((PadBtn[1] And $FFFF) Shl 16));
    $17 : ReturnFromException;
    $18 : Begin HookEntryInt := 0; Ret(0); End;
    $19 : Begin HookEntryInt := A; Ret(0); End;
    $20 : Begin UnDeliverEvent(A, B); Ret(1); End;
    $32 : Ret(FOpen(KStr(A), B));
    $33 : Begin Gpr[4] := A; HleA0($01); End;
    $34 : Ret(FRead(A, B, C, False));
    $35 :
      If (A = 1) Or (A = 0) Then
      Begin
        For I := 0 To C - 1 Do TtyChar(KRdB(B + I));
        Ret(C);
      End
      Else Ret(FRead(A, B, C, True));
    $36 : Begin If (A >= 0) And (A < NFd) Then FdKind[A] := 0; Ret(A); End;
    $37 : Ret(0);
    $38 : HleHalt('Le programme s''est termin'#130'.');
    $39 : Ret(Ord(A < 2));
    $3A, $3C : Ret(-1);
    $3B, $3D : Begin TtyChar(A); Ret(A); End;
    $3E : Begin KWrB(A, 0); Ret(A); End;
    $3F : Begin TtyStr(KStr(A)); TtyChar(10); Ret(1); End;
    $40 : Ret(1);
    $41 :
      Begin
        If DevSplit(KStr(A), P, S) = 2 Then
        Begin
          CardFormat(P); CardDirty[P] := True;
          Ret(1);
        End
        Else Ret(0);
      End;
    $42 :
      Begin
        If DevSplit(KStr(A), DirPort, DirPat) = 2 Then
        Begin
          If DirPat = '' Then DirPat := '*';
          DirNext := 1;
          If CardOn[DirPort] Then Ret(DirFill(B)) Else Ret(0);
        End
        Else Ret(0);
      End;
    $43 : Ret(DirFill(A));
    $44 : Ret(0);
    $45 :
      Begin
        V := 0;
        If DevSplit(KStr(A), P, S) = 2 Then
        Begin
          E := CardFind(P, S);
          While (E >= 1) And (E <= 15) Do
          Begin
            I := CardB[P]^[E * 128];
            If I In [$51, $52, $53] Then CardB[P]^[E * 128] := I + $50;
            DirSum(P, E);
            V := 1;
            If CardB[P]^[E * 128 + 8] = $FF Then Break;
            E := CardB[P]^[E * 128 + 8] + 1;
          End;
        End;
        Ret(V);
      End;
    $46, $47, $48, $49 : Ret(0);
    $4A : Begin CardPend := 0; Ret(1); End;
    $4B, $4C : Ret(1);
    $4D : Begin CardEvent(4); Ret(1); End;
    $4E, $4F :
      Begin
        { write_card_sector(port, sector, src) / read_card_sector(port, sector, dst) }
        P := (A Shr 4) And 1;
        If CardOn[P] And (B >= 0) And (B < 1024) Then
        Begin
          For I := 0 To 127 Do
            If N = $4E Then CardB[P]^[B * 128 + I] := KRdB(C + I)
            Else KWrB(C + I, CardB[P]^[B * 128 + I]);
          If N = $4E Then Begin CardDirty[P] := True; CardFlag[P] := 0; End;
          CardEvent(4);
          Ret(1);
        End
        Else
        Begin
          CardEvent($100);
          Ret(0);
        End;
      End;
    $50 : Ret(0);
    $54, $55 : Ret(0);
    $56 : Ret(LongInt($80000000) Or KC0Tab);
    $57 : Ret(LongInt($80000000) Or KB0Tab);
    $58 : Ret(0);
    $5B : Begin V := Ord(ClearPad); ClearPad := A <> 0; Ret(V); End;
    $5C : Ret(1);
    $5D : Ret(1);
  Else
    Unimpl($200 + N);
  End;
  If S = '' Then;
End;

{ ---------------------------------------------------------------- }
{ fonctions C0h                                                     }
{ ---------------------------------------------------------------- }

Procedure HleC0(N : LongInt);
Var A, B, E, P, V : LongInt;
Begin
  A := Gpr[4]; B := Gpr[5];
  Case N Of
    $02 :
      Begin
        E := LongInt($80000000) Or (KExCB + (A And 3) * 8);
        KWr(B, KRd(E));
        KWr(E, B);
        Ret(0);
      End;
    $03 :
      Begin
        E := LongInt($80000000) Or (KExCB + (A And 3) * 8);
        P := KRd(E); V := 0;
        If P = B Then KWr(E, KRd(B))
        Else
          While (P <> 0) And (V < 64) Do
          Begin
            If KRd(P) = B Then
            Begin
              KWr(P, KRd(B));
              Break;
            End;
            P := KRd(P);
            Inc(V);
          End;
        Ret(0);
      End;
    $0A :
      Begin
        V := Ord(ClearRCnt[A And 3]);
        ClearRCnt[A And 3] := B <> 0;
        Ret(V);
      End;
    $0B : HleHalt('SystemPanic (BIOS simul'#130')');
    $00, $01, $07, $08, $09, $0C, $0D, $12, $13, $1C : Ret(0);
  Else
    Unimpl($300 + N);
  End;
End;

Procedure HleTrap(N : LongInt);
Var T : LongInt;
Begin
  Case N Of
    0 :
      Begin
        T := KRd(LongInt($80000000) Or (KA0Tab + (Gpr[9] And $FF) * 4));
        If (Gpr[9] And $FF) > 191 Then Unimpl($100 + (Gpr[9] And $FF))
        Else Begin RPc := T; RNpc := T + 4; End;
      End;
    1 :
      Begin
        If (Gpr[9] And $FF) > 95 Then Unimpl($200 + (Gpr[9] And $FF))
        Else
        Begin
          T := KRd(LongInt($80000000) Or (KB0Tab + (Gpr[9] And $FF) * 4));
          RPc := T; RNpc := T + 4;
        End;
      End;
    2 :
      Begin
        If (Gpr[9] And $FF) > 31 Then Unimpl($300 + (Gpr[9] And $FF))
        Else
        Begin
          T := KRd(LongInt($80000000) Or (KC0Tab + (Gpr[9] And $FF) * 4));
          RPc := T; RNpc := T + 4;
        End;
      End;
    3 : HleException;
    4 : HleRet := True;
    5 : HleBoot;
    6 :
      Begin
        Gpr[31] := ExecSave[0]; Gpr[29] := ExecSave[1]; Gpr[30] := ExecSave[2]; Gpr[28] := ExecSave[3];
        Gpr[16] := ExecSave[4];
        If Gpr[31] = 0 Then HleHalt('Le programme s''est termin'#130'.')
        Else Ret(1);
      End;
    $100..$1FF : HleA0(N - $100);
    $200..$2FF : HleB0(N - $200);
    $300..$3FF : HleC0(N - $300);
  Else
    Exception(EX_RI);
  End;
End;

{ ==================================================================== }
{ Systeme : decodage des adresses d'entree-sortie, deroulement d'une    }
{ image, remise a zero, BIOS, executables, sauvegardes d'etat, image    }
{ affichee                                                              }
{ ==================================================================== }

Var
  VBlankLine : LongInt;
  BiosPath : String;
  FrameRGB : PLongs;                   { image affichee (00RRGGBBh), 640 x 576 au plus }
  FrameW, FrameH : LongInt;
  FrameReady : Boolean;
  Post : LongInt;

Function IoRd(A, W : LongInt) : LongInt;
Var V, Sh : LongInt;
Begin
  V := 0;
  Sh := (A And 3) * 8;
  If (A >= $1F801C00) And (A < $1F802000) Then
  Begin
    If W = 4 Then V := (SpuRd(A And Not 3) And $FFFF) Or (SpuRd((A And Not 3) + 2) Shl 16)
    Else
    Begin
      V := SpuRd(A And Not 1);
      If W = 1 Then V := (V Shr ((A And 1) * 8)) And $FF;
    End;
    IoRd := V;
    Exit;
  End;
  If (A >= $1F801800) And (A < $1F801804) Then
  Begin
    V := CdRd(A);
    If W = 2 Then V := V Or (CdRd(A) Shl 8)
    Else If W = 4 Then V := V Or (CdRd(A) Shl 8) Or (CdRd(A) Shl 16) Or (CdRd(A) Shl 24);
    IoRd := V;
    Exit;
  End;
  If (A >= $1F801040) And (A < $1F801050) Then
  Begin
    IoRd := SioRd(A, W);
    Exit;
  End;
  Case A And LongInt($FFFFFFFC) Of
    $1F801000..$1F801020 : V := MemCtl[(A Shr 2) And 15];
    $1F801060 : V := MemCtl[8];
    $1F801050..$1F80105C : If (A And $F) = 4 Then V := 5 Else V := 0;
    $1F801070 : V := IStat;
    $1F801074 : V := IMask;
    $1F801080..$1F8010FC : V := DmaRd(A);
    $1F801100..$1F80112C : V := TmrRd(A);
    $1F801810 : V := GpuReadW;
    $1F801814 : V := GpuStat;
    $1F801820 : V := MdecOutWord;
    $1F801824 : V := MdecStat;
  Else
    V := 0;
  End;
  If W < 4 Then
  Begin
    V := V Shr Sh;
    If W = 1 Then V := V And $FF Else V := V And $FFFF;
  End;
  IoRd := V;
End;

Procedure IoWr(A, V, W : LongInt);
Var Sh : LongInt;
Begin
  If (A >= $1F801C00) And (A < $1F802000) Then
  Begin
    If W = 4 Then
    Begin
      SpuWr(A And Not 3, V And $FFFF);
      SpuWr((A And Not 3) + 2, (V Shr 16) And $FFFF);
    End
    Else SpuWr(A And Not 1, V);
    Exit;
  End;
  If (A >= $1F801800) And (A < $1F801804) Then
  Begin
    CdWr(A, V);
    Exit;
  End;
  If (A >= $1F801040) And (A < $1F801050) Then
  Begin
    SioWr(A, V, W);
    Exit;
  End;
  If (A >= $1F802000) And (A < $1F803000) Then
  Begin
    { port de deverminage (DUART) et code POST }
    If (A = $1F802023) Or (A = $1F802080) Then TtyChar(V)
    Else If A = $1F802041 Then Post := V And 15;
    Exit;
  End;
  Sh := (A And 3) * 8;
  If W < 4 Then V := V Shl Sh;
  Case A And LongInt($FFFFFFFC) Of
    $1F801000..$1F801020 : MemCtl[(A Shr 2) And 15] := V;
    $1F801060 : MemCtl[8] := V;
    $1F801070 :
      Begin
        IStat := IStat And V;
        IrqCheck;
      End;
    $1F801074 :
      Begin
        IMask := V And $7FF;
        IrqCheck;
        If IrqPend Then CyTil := Cyc;
      End;
    $1F801080..$1F8010FC : DmaWr(A And Not 3, V);
    $1F801100..$1F80112C : TmrWr(A And Not 3, V);
    $1F801810 : Gp0(V);
    $1F801814 : Gp1(V);
    $1F801820 : MdecWord(V);
    $1F801824 : MdecCtl(V);
  End;
End;

{ ---------------------------------------------------------------- }
{ image affichee : zone de la VRAM decrite par GP1(05h..08h)        }
{ ---------------------------------------------------------------- }

{ composantes de 5 bits -> 8 bits ; 0 et 255 sont evites (1 et 254) : une
  couleur egale a une couleur par defaut de PM ne doit pas etre prise pour
  un indice de la palette par GpiDrawBits }
Var
  Exp5 : Array[0..31] Of LongInt;
  Clip8 : Array[0..255] Of LongInt;

Procedure FrameInit;
Var I, V : LongInt;
Begin
  For I := 0 To 31 Do
  Begin
    V := (I * 527 + 23) Shr 6;
    If V < 1 Then V := 1;
    If V > 254 Then V := 254;
    Exp5[I] := V;
  End;
  For I := 0 To 255 Do
  Begin
    V := I;
    If V < 1 Then V := 1;
    If V > 254 Then V := 254;
    Clip8[I] := V;
  End;
End;

Procedure FrameOut;
Var W, H, X, Y, Sy, P, B, R, G, Bl, Row : LongInt; Rgb24 : Boolean;
Begin
  W := DispWidth; H := DispHeight;
  If H > 576 Then H := 576;
  If W > 640 Then W := 640;
  FrameW := W; FrameH := H;
  Rgb24 := (DispMode And $10) <> 0;
  For Y := 0 To H - 1 Do
  Begin
    Sy := (DispY + Y) And 511;
    Row := Sy Shl 10;
    If DispOff Then
    Begin
      For X := 0 To W - 1 Do FrameRGB^[Y * W + X] := $010101;
      Continue;
    End;
    If Rgb24 Then
    Begin
      For X := 0 To W - 1 Do
      Begin
        B := DispX * 2 + X * 3;
        R := (Vram^[Row Or ((B Shr 1) And 1023)] Shr ((B And 1) * 8)) And $FF;
        Inc(B);
        G := (Vram^[Row Or ((B Shr 1) And 1023)] Shr ((B And 1) * 8)) And $FF;
        Inc(B);
        Bl := (Vram^[Row Or ((B Shr 1) And 1023)] Shr ((B And 1) * 8)) And $FF;
        FrameRGB^[Y * W + X] := (Clip8[R] Shl 16) Or (Clip8[G] Shl 8) Or Clip8[Bl];
      End;
    End
    Else
      For X := 0 To W - 1 Do
      Begin
        P := Vram^[Row Or ((DispX + X) And 1023)];
        FrameRGB^[Y * W + X] := (Exp5[P And $1F] Shl 16) Or (Exp5[(P Shr 5) And $1F] Shl 8) Or Exp5[(P Shr 10) And $1F];
      End;
  End;
  FrameReady := True;
End;

{ ---------------------------------------------------------------- }
{ une image complete                                                }
{ ---------------------------------------------------------------- }

Procedure SideLoad;
Var Hdr, Sp : LongInt;
Begin
  BreakPc := 1;
  If (ExeBuf = Nil) Or (ExeLen < $800) Then Exit;
  Hdr := LongInt($80000000) Or (KDirBuf + $100);
  If Not LoadExeBuf(Hdr) Then Exit;
  RPc := KRd(Hdr); RNpc := RPc + 4;
  Gpr[28] := KRd(Hdr + 4);
  Sp := KRd(Hdr + $20);
  If Sp <> 0 Then Begin Gpr[29] := Sp + KRd(Hdr + $24); Gpr[30] := Gpr[29]; End;
  Gpr[4] := 0; Gpr[5] := 0;
  Log('PS1 : ex'#130'cutable charg'#130' par-dessus le BIOS, d'#130'part en ' + Hx(RPc, 8));
End;

Procedure ShiftEvt(Var E : LongInt);
Begin
  If E <> Never Then E := E - FrameCyc;
End;

Procedure RunFrame;
Var L, LineEnd, T, I : LongInt;
Begin
  FrameReady := False;
  For L := 0 To LinesF - 1 Do
  Begin
    CurLine := L;
    LineEnd := (L + 1) * LineCyc;
    While Cyc < LineEnd Do
    Begin
      T := LineEnd;
      If SioEvt < T Then T := SioEvt;
      If CdEvt < T Then T := CdEvt;
      CyTil := T;
      CpuRun;
      If CpuHalt Then Exit;
      If BreakHit Then
      Begin
        BreakHit := False;
        SideLoad;
      End;
      If Cyc >= SioEvt Then SioEvent;
      If Cyc >= CdEvt Then CdEvents;
    End;
    GOddLine := Not GOddLine;
    TmrLine;
    SpuSync;
    If L = VBlankLine Then
    Begin
      IrqRaise(0);
      TmrVBlank(True);
      If (DispMode And $24) = $24 Then GField := Not GField Else GField := False;
      FrameOut;
    End;
  End;
  TmrVBlank(False);
  TmrSyncAll;
  SpuSync;
  { reporte les evenements sur l'image suivante }
  Cyc := Cyc - FrameCyc;
  ShiftEvt(SioEvt); ShiftEvt(CdAckEvt); ShiftEvt(CdSecondEvt); ShiftEvt(CdReadEvt); ShiftEvt(CdCmdEvt);
  For I := 0 To 2 Do TLast[I] := TLast[I] - FrameCyc;
  SpuLast := SpuLast - FrameCyc;
  CdEvt := CdAckEvt;
  If CdSecondEvt < CdEvt Then CdEvt := CdSecondEvt;
  If CdReadEvt < CdEvt Then CdEvt := CdReadEvt;
  Inc(FrameNo);
End;

Procedure SetRegion(Pal : Boolean);
Begin
  PalMode := Pal;
  If Pal Then
  Begin
    LineCyc := LineCycP; LinesF := LinesP; VBlankLine := 288;
  End
  Else
  Begin
    LineCyc := LineCycN; LinesF := LinesN; VBlankLine := 240;
  End;
  FrameCyc := LineCyc * LinesF;
End;

{ ---------------------------------------------------------------- }
{ memoire, remise a zero                                            }
{ ---------------------------------------------------------------- }

Function AllocBig(N : LongInt) : Pointer;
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
  AllocBig := P;
End;

Function PsxInit : Boolean;
Begin
  PsxInit := False;
  RamB := AllocBig(RamSize); BiosB := AllocBig(BiosSize);
  Vram := AllocBig(VramSize); SpuRam := AllocBig(SpuRamSize);
  FrameRGB := AllocBig(640 * 576 * 4);
  MdIn := AllocBig(MdecInMax * 2);
  RaBuf := AllocBig(ReadAhead * 2352);
  CardB[0] := AllocBig(CardSize); CardB[1] := AllocBig(CardSize);
  ExeBuf := Nil; ExeLen := 0;
  If (RamB = Nil) Or (BiosB = Nil) Or (Vram = Nil) Or (SpuRam = Nil) Or (FrameRGB = Nil) Or (MdIn = Nil) Or
     (RaBuf = Nil) Or (CardB[0] = Nil) Or (CardB[1] = Nil) Then Exit;
  RamW := PWords(RamB); RamL := PLongs(RamB);
  BiosW := PWords(BiosB); BiosL := PLongs(BiosB);
  ScrB := PBytes(@ScrL); ScrPW := PWords(@ScrL);
  InitOps;
  FrameInit;
  GteInit;
  GpuInitLut;
  SpuInitTab;
  MdecInit;
  CardFormat(0); CardFormat(1);
  CardOn[0] := True; CardOn[1] := False;
  PadType[0] := 1; PadType[1] := 0;
  PadLock[0] := False; PadLock[1] := False;
  SetRegion(False);
  DiscKind := 0;
  BreakPc := 1;
  PsxInit := True;
End;

Procedure PsxReset;
Var I : LongInt;
Begin
  For I := 0 To (RamSize Shr 2) - 1 Do RamL^[I] := 0;
  For I := 0 To 255 Do ScrL[I] := 0;
  For I := 0 To (VramSize Shr 1) - 1 Do Vram^[I] := 0;
  For I := 0 To (SpuRamSize Shr 1) - 1 Do SpuRam^[I] := 0;
  For I := 0 To 15 Do MemCtl[I] := 0;
  MemCtl[8] := $B88;
  CacheCtl := 0;
  IStat := 0; IMask := 0;
  Cyc := 0; CyTil := 0; FrameNo := 0; OpCount := 0;
  SioEvt := Never; CdEvt := Never; TmrEvt := Never; DmaEvt := Never;
  TtyLine := '';
  CpuReset;
  GteReset;
  GpuReset;
  DmaReset;
  TmrReset;
  SioReset;
  CdReset;
  SpuReset;
  MdecInit;
  For I := 0 To 1 Do
    If PadType[I] = 2 Then PadAnalog[I] := PadLock[I] Or PadAnalog[I];
  BootDone := False;
  BreakPc := 1; BreakHit := False;
  If Hle Or Not BiosOk Then
  Begin
    Hle := True;
    HleInitKernel;
  End
  Else If (ExeBuf <> Nil) And (ExeLen > 0) Then BreakPc := LongInt($80030000);
  Post := 0;
End;

Function LoadBios(Name : String) : Boolean;
Var F : File; Got : LongInt;
Begin
  LoadBios := False;
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  If FileSize(F) <> BiosSize Then
  Begin
    Close(F);
    Exit;
  End;
  Got := 0;
  BlockRead(F, BiosB^, BiosSize, Got);
  Close(F);
  If Got <> BiosSize Then Exit;
  BiosOk := True;
  BiosPath := Name;
  LoadBios := True;
End;

{ lit un executable PS-X en memoire (lance par PsxReset) }
Function LoadExe(Name : String) : Boolean;
Var F : File; Got, N : LongInt; H : Array[0..15] Of Byte;
Begin
  LoadExe := False;
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  N := FileSize(F);
  Got := 0;
  BlockRead(F, H, 16, Got);
  If (N < $800) Or (N > RamSize + $800) Or (Got <> 16) Or (H[0] <> Ord('P')) Or (H[1] <> Ord('S')) Or
     (H[2] <> Ord('-')) Or (H[3] <> Ord('X')) Then
  Begin
    Close(F);
    Exit;
  End;
  If ExeBuf = Nil Then ExeBuf := AllocBig(RamSize + $800);
  If ExeBuf = Nil Then Begin Close(F); Exit; End;
  Seek(F, 0);
  BlockRead(F, ExeBuf^, N, Got);
  Close(F);
  If Got <> N Then Exit;
  ExeLen := N;
  LoadExe := True;
End;

{ ---------------------------------------------------------------- }
{ sauvegardes d'etat                                                }
{ ---------------------------------------------------------------- }

Const
  StMagic = $31535350;                 { "PSS1" }
  StVersion = 1;

Var
  StF : File;
  StSave, StOk : Boolean;

Procedure SX(P : Pointer; N : LongInt);
Var Got : LongInt;
Begin
  If Not StOk Then Exit;
  Got := 0;
  If StSave Then BlockWrite(StF, P^, N, Got) Else BlockRead(StF, P^, N, Got);
  If (Got <> N) Or (IOResult <> 0) Then StOk := False;
End;

Procedure StateBody;
Var M, V : LongInt;
Begin
  M := StMagic; V := StVersion;
  SX(@M, 4); SX(@V, 4);
  If (M <> StMagic) Or (V <> StVersion) Then Begin StOk := False; Exit; End;
  SX(RamB, RamSize); SX(@ScrL, SizeOf(ScrL)); SX(Vram, VramSize); SX(SpuRam, SpuRamSize);
  SX(@MemCtl, SizeOf(MemCtl)); SX(@CacheCtl, 4);
  { processeur }
  SX(@Gpr, SizeOf(Gpr)); SX(@RHi, 4); SX(@RLo, 4); SX(@RPc, 4); SX(@RNpc, 4);
  SX(@InSlot, SizeOf(InSlot)); SX(@NxSlot, SizeOf(NxSlot));
  SX(@DReg, 4); SX(@DVal, 4); SX(@NReg, 4); SX(@NVal, 4);
  SX(@C0Sr, 4); SX(@C0Cause, 4); SX(@C0Epc, 4); SX(@C0Bad, 4); SX(@C0R, SizeOf(C0R));
  SX(@IStat, 4); SX(@IMask, 4); SX(@Cyc, 4); SX(@FrameNo, 4); SX(@PalMode, SizeOf(PalMode));
  SX(@SioEvt, 4); SX(@CdEvt, 4);
  { GTE }
  SX(@GV, SizeOf(GV)); SX(@GRgbc, 4); SX(@GOtz, 4); SX(@GRes1, 4); SX(@GLzcs, 4); SX(@GLzcr, 4);
  SX(@GIr, SizeOf(GIr)); SX(@GSx, SizeOf(GSx)); SX(@GSy, SizeOf(GSy)); SX(@GSz, SizeOf(GSz));
  SX(@GRgb, SizeOf(GRgb)); SX(@GMac, SizeOf(GMac)); SX(@GMat, SizeOf(GMat));
  SX(@GTr, SizeOf(GTr)); SX(@GBk, SizeOf(GBk)); SX(@GFc, SizeOf(GFc));
  SX(@GOfx, 4); SX(@GOfy, 4); SX(@GH, 4); SX(@GDqa, 4); SX(@GDqb, 4); SX(@GZsf3, 4); SX(@GZsf4, 4); SX(@GFlag, 4);
  { GPU }
  SX(@GStat, 4); SX(@GTexPage, 4); SX(@GTexWin, 4); SX(@ClipX0, 4); SX(@ClipY0, 4); SX(@ClipX1, 4); SX(@ClipY1, 4);
  SX(@OffX, 4); SX(@OffY, 4); SX(@MaskSet, 4); SX(@MaskChk, 4); SX(@TexFlipX, SizeOf(TexFlipX)); SX(@TexFlipY, SizeOf(TexFlipY));
  SX(@DispX, 4); SX(@DispY, 4); SX(@DispX1, 4); SX(@DispX2, 4); SX(@DispY1, 4); SX(@DispY2, 4); SX(@DispMode, 4);
  SX(@DispOff, SizeOf(DispOff)); SX(@DmaDir, 4); SX(@GpuRead, 4); SX(@GIrq, SizeOf(GIrq));
  SX(@GBuf, SizeOf(GBuf)); SX(@GN, 4); SX(@GNeed, 4); SX(@GPoly, SizeOf(GPoly));
  SX(@WrX, 4); SX(@WrY, 4); SX(@WrWd, 4); SX(@WrH, 4); SX(@WrI, 4); SX(@WrN, 4); SX(@WrOn, SizeOf(WrOn));
  SX(@RdX, 4); SX(@RdY, 4); SX(@RdW, 4); SX(@RdH, 4); SX(@RdI, 4); SX(@RdN, 4); SX(@RdOn, SizeOf(RdOn));
  SX(@LnX, 4); SX(@LnY, 4); SX(@LnC, 4); SX(@PBlend, 4);
  { DMA, compteurs, SIO }
  SX(@DMadr, SizeOf(DMadr)); SX(@DBcr, SizeOf(DBcr)); SX(@DChcr, SizeOf(DChcr)); SX(@DPcr, 4); SX(@DIcr, 4);
  SX(@TCnt, SizeOf(TCnt)); SX(@TMode, SizeOf(TMode)); SX(@TTgt, SizeOf(TTgt)); SX(@TLast, SizeOf(TLast));
  SX(@TFrac, SizeOf(TFrac)); SX(@TIrqDone, SizeOf(TIrqDone)); SX(@TPaused, SizeOf(TPaused));
  SX(@SioCtrl, 4); SX(@SioMode, 4); SX(@SioBaud, 4); SX(@SioStat, 4); SX(@SioRx, 4);
  SX(@SioRxFull, SizeOf(SioRxFull)); SX(@SioDev, 4); SX(@SioStep, 4); SX(@SioCmd, 4); SX(@SioAck, SizeOf(SioAck));
  SX(@SioPend, 4); SX(@PadAnalog, SizeOf(PadAnalog)); SX(@PadCfg, SizeOf(PadCfg));
  { CD }
  SX(@CdIdx, 4); SX(@CdIE, 4); SX(@CdIF, 4); SX(@CdParam, SizeOf(CdParam)); SX(@CdParN, 4);
  SX(@CdResp, SizeOf(CdResp)); SX(@CdRespN, 4); SX(@CdRespI, 4); SX(@CdQ, SizeOf(CdQ)); SX(@CdQN, 4);
  SX(@CdCmdEvt, 4); SX(@CdReadEvt, 4); SX(@CdAckEvt, 4); SX(@CdSecondEvt, 4); SX(@CdSecond, SizeOf(CdSecond));
  SX(@CdMode, 4); SX(@CdStat, 4); SX(@CdSeekLba, 4); SX(@CdLba, 4);
  SX(@CdReading, SizeOf(CdReading)); SX(@CdPlaying, SizeOf(CdPlaying)); SX(@CdMuted, SizeOf(CdMuted));
  SX(@CdFile, 4); SX(@CdChan, 4); SX(@CdLastHdr, SizeOf(CdLastHdr)); SX(@CdData, SizeOf(CdData));
  SX(@CdDataN, 4); SX(@CdDataI, 4); SX(@CdDataReady, SizeOf(CdDataReady));
  SX(@CdVolLL, 4); SX(@CdVolLR, 4); SX(@CdVolRR, 4); SX(@CdVolRL, 4); SX(@XaHist, SizeOf(XaHist));
  { SPU }
  SX(@Voice, SizeOf(Voice)); SX(@SpuReg, SizeOf(SpuReg)); SX(@SpuCnt, 4); SX(@SpuStatV, 4);
  SX(@SpuIrqAddr, 4); SX(@SpuTrAddr, 4); SX(@SpuPmon, 4); SX(@SpuNon, 4); SX(@SpuEon, 4); SX(@SpuEndx, 4);
  SX(@SpuMainL, 4); SX(@SpuMainR, 4); SX(@SpuCdL, 4); SX(@SpuCdR, 4); SX(@SpuRvL, 4); SX(@SpuRvR, 4);
  SX(@SpuLast, 4); SX(@SpuFrac, 4); SX(@NoiseLvl, 4); SX(@NoiseTmr, 4); SX(@RvBase, 4); SX(@RvCur, 4);
  SX(@RvReg, SizeOf(RvReg));
  { MDEC }
  SX(@MdQY, SizeOf(MdQY)); SX(@MdQC, SizeOf(MdQC)); SX(@MdScale, SizeOf(MdScale)); SX(@MdCtl, 4);
  { BIOS simule }
  SX(@HookEntryInt, 4); SX(@ClearRCnt, SizeOf(ClearRCnt)); SX(@ClearPad, SizeOf(ClearPad));
  SX(@PadsOn, SizeOf(PadsOn)); SX(@PadBuf, SizeOf(PadBuf)); SX(@PadBufSz, SizeOf(PadBufSz));
  SX(@HeapLo, 4); SX(@HeapHi, 4); SX(@KMemPtr, 4); SX(@RandSeed, 4); SX(@ExecSave, SizeOf(ExecSave));
  SX(@FdKind, SizeOf(FdKind)); SX(@FdPos, SizeOf(FdPos)); SX(@FdSize, SizeOf(FdSize)); SX(@FdLba, SizeOf(FdLba));
  SX(@FdPort, SizeOf(FdPort)); SX(@Hle, SizeOf(Hle));
End;

Function StateIO(Name : String; Save : Boolean) : Boolean;
Begin
  StateIO := False;
  StSave := Save;
  StOk := True;
  Assign(StF, Name);
  If Save Then
  Begin
    FileMode := 2;
    Rewrite(StF, 1);
  End
  Else
  Begin
    FileMode := 0;
    Reset(StF, 1);
  End;
  If IOResult <> 0 Then Exit;
  StateBody;
  Close(StF);
  If IOResult <> 0 Then StOk := False;
  If (Not Save) And StOk Then
  Begin
    IsoC := (C0Sr And $10000) <> 0;
    SetRegion(PalMode);
    GpuTexWin;
    IrqCheck;
    CdAuW := 0; CdAuRd := 0;
    CyTil := Cyc;
  End;
  StateIO := StOk;
End;

{ cartes memoire : fichiers .MCR (128 Ko bruts) }
Function CardLoad(N : LongInt; Name : String) : Boolean;
Var F : File; Got : LongInt;
Begin
  CardLoad := False;
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  Got := 0;
  If FileSize(F) = CardSize Then BlockRead(F, CardB[N]^, CardSize, Got);
  Close(F);
  If IOResult <> 0 Then;
  If Got = CardSize Then
  Begin
    CardLoad := True;
    CardFlag[N] := 8;
    CardDirty[N] := False;
  End
  Else CardFormat(N);
End;

Function CardSave(N : LongInt; Name : String) : Boolean;
Var F : File; Got : LongInt;
Begin
  CardSave := False;
  FileMode := 2;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  Got := 0;
  BlockWrite(F, CardB[N]^, CardSize, Got);
  Close(F);
  If IOResult <> 0 Then Got := 0;
  CardSave := Got = CardSize;
  If Got = CardSize Then CardDirty[N] := False;
End;

{ ==================================================================== }
{ Essais communs (mode /TEST d'OS2-Zero et banc d'essai Free Pascal)    }
{ ==================================================================== }

Var
  CrcTab : Array[0..255] Of LongInt;
  CrcOk : Boolean;

Function Crc32(P : PBytes; N, Crc : LongInt) : LongInt;
Var I, J, C : LongInt;
Begin
  If Not CrcOk Then
  Begin
    For I := 0 To 255 Do
    Begin
      C := I;
      For J := 0 To 7 Do
        If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
      CrcTab[I] := C;
    End;
    CrcOk := True;
  End;
  C := Not Crc;
  For I := 0 To N - 1 Do C := CrcTab[(C Xor P^[I]) And $FF] Xor (C Shr 8);
  Crc32 := Not C;
End;

{ signature de l'image affichee }
Function FrameCrc : LongInt;
Begin
  FrameCrc := Crc32(PBytes(FrameRGB), FrameW * FrameH * 4, 0);
End;

{ signature de la VRAM complete }
Function VramCrc : LongInt;
Begin
  VramCrc := Crc32(PBytes(Vram), VramSize, 0);
End;

{ ---------------------------------------------------------------- }
{ vecteurs d'essai du GTE (GTETEST.BIN, tires de ps1-tests,         }
{ gte/test-all : 1150 essais releves sur une vraie console)          }
{ format : 'GTET', nombre, puis par essai : commande, 64 registres  }
{ en entree, 64 registres attendus                                  }
{ ---------------------------------------------------------------- }

Function GteTestFile(Name : String) : LongInt;
Type TVec = Array[0..128] Of LongInt;
Var F : File; Got, N, I, R, Bad, Shown : LongInt; V : TVec; Hd : Array[0..1] Of LongInt;
    Ok : Boolean; S : String;
Begin
  GteTestFile := -1;
  FileMode := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    Log('GTE : fichier ' + Name + ' introuvable');
    Exit;
  End;
  Got := 0;
  BlockRead(F, Hd, 8, Got);
  If (Got <> 8) Or (Hd[0] <> $54455447) Then
  Begin
    Close(F);
    Log('GTE : ' + Name + ' n''est pas un fichier GTET');
    Exit;
  End;
  N := Hd[1];
  Bad := 0; Shown := 0;
  For I := 0 To N - 1 Do
  Begin
    BlockRead(F, V, 129 * 4, Got);
    If Got <> 129 * 4 Then Begin Bad := Bad + (N - I); Break; End;
    GteReset;
    For R := 0 To 63 Do GteWr(R, 0);
    For R := 0 To 63 Do GteWr(R, V[1 + R]);
    If V[0] <> -1 Then GteCmd(V[0]);
    Ok := True;
    S := '';
    For R := 0 To 63 Do
      If GteRd(R) <> V[65 + R] Then
      Begin
        Ok := False;
        If Length(S) < 200 Then
          S := S + ' r' + IStr(R) + '=' + Hx(GteRd(R), 8) + '/' + Hx(V[65 + R], 8);
      End;
    If Not Ok Then
    Begin
      Inc(Bad);
      If Shown < 12 Then
      Begin
        Log('GTE : essai ' + IStr(I) + ' (commande ' + Hx(V[0], 8) + ') :' + S);
        Inc(Shown);
      End;
    End;
  End;
  Close(F);
  Log('GTE : ' + IStr(N) + ' essais, ' + IStr(N - Bad) + ' OK, ' + IStr(Bad) + ' ECHEC');
  GteReset;
  GteTestFile := Bad;
End;

{ ---------------------------------------------------------------- }
{ essai du GPU : reprend gpu/triangle de ps1-tests (memes commandes) }
{ ---------------------------------------------------------------- }

Procedure GpuFill(X, Y, W, H, Rgb : LongInt);
Begin
  Gp0($02000000 Or Rgb); Gp0((Y Shl 16) Or X); Gp0((H Shl 16) Or W);
End;

Procedure GpuTri(Cx, Cy, A : LongInt);
Var X0, X1, Y0, Y2 : LongInt; T : Int64;
Begin
  { h = a * 0,866025 ; y = cy +/- h/2, tronque comme en C (valeurs > 0) }
  X0 := Cx - A Div 2; X1 := Cx + A Div 2;
  T := Int64(Cy) * 2000000 + Int64(A) * 866025; Y0 := T Div 2000000;
  T := Int64(Cy) * 2000000 - Int64(A) * 866025; Y2 := T Div 2000000;
  Gp0($300000FF); Gp0(((Y0 And $7FF) Shl 16) Or (X0 And $7FF));
  Gp0($0000FF00); Gp0(((Y0 And $7FF) Shl 16) Or (X1 And $7FF));
  Gp0($00FF0000); Gp0(((Y2 And $7FF) Shl 16) Or (Cx And $7FF));
End;

Procedure GpuTriangleTest;
Begin
  GpuReset;
  Gp1($00000000);
  Gp0(LongInt($E3000000)); Gp0(LongInt($E4000000) Or (511 Shl 10) Or 1023); Gp0(LongInt($E5000000));
  Gp0(LongInt($E1000400));
  GpuFill(0, 0, 512, 256, $FFFFFF); GpuFill(512, 0, 512, 256, $FFFFFF);
  GpuFill(0, 256, 512, 256, $FFFFFF); GpuFill(512, 256, $3F1, 256, $FFFFFF);
  Gp0(LongInt($E1000400));
  GpuTri(160, 120, 240);
  GpuTri(768, 256, 500);
  Gp0(LongInt($E1000600));
  GpuTri(160, 360, 240);
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Presentation Manager : constantes et fonctions des DLL du systeme     }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_ACTIVATE = $000D;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071;
  WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SWP_MINIMIZE = $400; SWP_MAXIMIZE = $800; SWP_RESTORE = $1000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  WS_VISIBLE = LongInt($80000000); WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = LongInt($FFFF0002); WC_BUTTON = LongInt($FFFF0003); WC_STATIC = LongInt($FFFF0005);
  WC_ENTRYFIELD = LongInt($FFFF0006); WC_LISTBOX = LongInt($FFFF0007);
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_RADIOBUTTON = 3; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  DT_LEFT = 0; DT_CENTER = $0100; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  CBS_DROPDOWNLIST = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166;
  LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20;
  KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_PALEGRAY = 15;
  ID_OK = 1; ID_CANCEL = 2;
  { menus }
  idFile = 100; idOpenCd = 101; idOpenExe = 102; idDrive = 103; idRecentM = 104; idInfo = 105;
  idCloseDisc = 106; idExit = 107;
  idRecent0 = 110; idRecentNone = 119;
  idEmu = 200; idPause = 201; idReset = 202; idSpeedM = 203; idRegionM = 204; idSave = 205;
  idLoad = 206; idSlotM = 207;
  idSpd0 = 210;                        { 210 a 213 : 50, 100, 200 %, maximum }
  idReg0 = 215;                        { 215 a 217 : automatique, NTSC, PAL }
  idSlot0 = 220;                       { 220 a 229 : emplacements 0 a 9 }
  idOpt = 400; idPads = 401; idCards = 402; idBios = 403; idSound = 404; idSoundOn = 405;
  idViewM = 406; idFull = 413; idSmooth = 414; idFps = 415;
  idZoom0 = 410;                       { 410 a 412 : x1, x1,5, x2 }
  idHelpM = 500; idUsage = 501; idKeysHelp = 502; idAbout = 503;
  StatH = 22;
  TimerId = 1;
  MaxRecent = 6;
  RingS = 16384;                       { trames de l'anneau du son (44 100 Hz, stereo) }
  RingBytes = RingS * 4;
  OutRate = 44100;
  NBtn = 14;                           { boutons de la manette reglables }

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
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, MenuHw, Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;       { textes de plus de 255 caracteres }
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;
  TestMode : Boolean;
  JrnOn : Boolean;                     { /TEST : copie du journal dans un fichier }
  Jrn : Text;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgW, DlgH : LongInt;
  DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;

{ ------------------------------------------------------- utilitaires }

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

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure PutZ(A : LongInt; S : String);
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
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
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
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  SVal := V;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Function AppName : String;
Begin
  AppName := #144'mulateur PS1';
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function NoExt(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then NoExt := Copy(S, 1, K - 1) Else NoExt := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ milliseconde du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;

{ journal : port serie COM1 (et fichier du mode /TEST) }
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

Procedure Log(S : String);
Begin
  ComOut(S);
  If JrnOn Then WriteLn(Jrn, S);
End;

Function BigMem(N : LongInt) : Pointer;
Begin
  BigMem := AllocBig(N);
End;

{ repertoire courant (X:\...\) }
Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

{ nom complet d'un nom donne sur la ligne de commande }
Function FullName(S : String) : String;
Begin
  If S = '' Then
  Begin
    FullName := '';
    Exit;
  End;
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then
    Begin
      If UpStr(Copy(S, 1, 1)) = Copy(CurDir, 1, 1) Then S := CurDir + Copy(S, 3, 255)
      Else S := Copy(S, 1, 2) + '\' + Copy(S, 3, 255);
    End;
  End
  Else If S[1] = '\' Then S := Copy(CurDir, 1, 2) + S
  Else S := CurDir + S;
  FullName := S;
End;

Function FileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := False;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  FileExists := True;
End;

Function DirExists(D : String) : Boolean;
Var H, N, A : LongInt;
Begin
  DirExists := False;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    DirExists := True;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(Z(D), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    DirExists := (A And $10) <> 0;
  End;
End;

{ ------------------------------------------- boites de message longues }

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 4094 Then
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
  Dummy := PrfQueryProfileString(-1, Z('PS1'), Z2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, Z('PS1'), Z2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  If S = '' Then PrfInt := Def Else PrfInt := SVal(S, Def);
End;

{ appel d'une fonction d'une DLL par son adresse : cinq parametres
  sont toujours empiles (une fonction qui en prend moins ignore les
  derniers) et ESP est remis en place apres l'appel }
Function DllCall(F, P1, P2, P3, P4, P5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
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
      mov R,eax
    end;
  DllCall := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ ==================================================================== }
{ Etat de l'application                                                 }
{ ==================================================================== }

Const
  { vitesses (pour cent ; 0 = maximum) }
  SpeedTab : Array[0..3] Of LongInt = (50, 100, 200, 0);
  { tailles : base de 320 x 240 (proportions 4/3), facteur x 2 }
  ZoomTab : Array[0..2] Of LongInt = (2, 3, 4);
  DefTab : Array[0..15] Of LongInt = (
    $FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000,
    $808080, $000080, $800000, $800080, $008000, $008080, $808000, $CCCCCC);
  PmVga : Array[0..15] Of LongInt = (15, 9, 12, 13, 10, 11, 14, 0, 8, 1, 4, 5, 2, 3, 6, 7);
  Vga16 : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
  { boutons reglables : bit de la manette (PB_*) }
  BtnBit : Array[0..NBtn - 1] Of LongInt = (PB_UP, PB_DOWN, PB_LEFT, PB_RIGHT, PB_CROSS, PB_CIRCLE, PB_SQUARE,
    PB_TRI, PB_L1, PB_R1, PB_L2, PB_R2, PB_SELECT, PB_START);
  { touches par defaut (codes de balayage) ; les lettres sont cherchees
    dans la disposition du clavier (KEYB) }
  DefKey1 : Array[0..NBtn - 1] Of LongInt = ($48, $50, $4B, $4D, $2D, $2E, $2C, $1F, $10, $11, $02, $04, $36, $1C);
  DefChr1 : String[NBtn] = '    xczsqw    ';
  DefKey2 : Array[0..NBtn - 1] Of LongInt = ($17, $25, $24, $26, $22, $23, $21, $14, $13, $18, $07, $09, $16, $15);
  DefChr2 : String[NBtn] = 'ikjlghftro  uy';

Var
  { reglages (OS2.INI, application PS1) }
  Recent : Array[0..MaxRecent - 1] Of String;
  NRecent : LongInt;
  Zoom, SpeedIdx, Slot, RegionSel : LongInt;
  FullScr, ShowFps, Smooth : Boolean;
  SndOn, RevOn, CdAudOn : Boolean;
  SndVol : LongInt;
  KeyMap : Array[0..1, 0..NBtn - 1] Of LongInt;
  PadUse : Boolean;
  BiosMode : LongInt;                  { 0 : BIOS simule, 1 : fichier de l'utilisateur }
  BiosFile : String;
  BiosMsg : String;
  CardPath : Array[0..1] Of String;
  LastDir : String;
  { disque ou executable charge }
  Loaded : Boolean;
  MediaFile : String;
  MediaKind : LongInt;                 { 0 : image de CD, 1 : EXE PS-X, 2 : lecteur reel }
  { marche de l'emulation }
  Paused, MenuOn : Boolean;
  InDlg : LongInt;
  FpsT, FpsN, FpsVal : LongInt;
  LastErr : String;
  HaltShown : Boolean;
  { fenetre }
  CliW, CliH, ScrW, ScrH, ScrBpp : LongInt;
  SavX, SavY, SavW, SavH : LongInt;    { position avant le plein ecran }
  StatTxt : Array[0..4] Of String[80];
  StatDirty : Boolean;
  OsdT : LongInt;                      { message bref sur la ligne d'etat }
  OsdMsg : String[80];

{ ==================================================================== }
{ Fil de l'emulation : variables partagees avec le fil de la fenetre    }
{ ==================================================================== }

Var
  EmuTid : LongInt;
  EmuRun : Boolean;                    { la fenetre veut que l'emulation tourne }
  EmuIdle : Boolean;                   { le fil ne fait pas d'image }
  EmuQuit, EmuGone : Boolean;
  HoldN : LongInt;                     { emulation retenue (commande en cours) }
  EmuReset : Boolean;                  { horloge a remettre a zero }
  EmuFrames : LongInt;                 { images faites (compteur des images par seconde) }
  { images pour l'affichage : deux tampons, DispSeq pair/impair }
  DispBuf : Array[0..1] Of PLongs;
  DispW, DispH : Array[0..1] Of LongInt;
  DispSeq, ShownSeq : LongInt;
  CardT : LongInt;

{ ==================================================================== }
{ Son : flux de MDM.DLL (chargee par DosLoadModule ; sans elle ou sans  }
{ carte, l'emulateur est muet). Le fil de l'emulation verse le son du   }
{ SPU (44 100 Hz, stereo) dans l'anneau de MDM.                          }
{ ==================================================================== }

Var
  MdmMod, FnStream, FnFeed, FnStop, FnInfo : LongInt;
  StreamOn, SndErr : LongInt;
  Fed : LongInt;                       { trames ecrites (44 100 Hz) }
  SndT0, SndF0 : LongInt;
  Ring : Array[0..RingBytes - 1] Of Byte;
  SndCard : String;

Procedure MdmLoad;
Var B : Array[0..255] Of Byte;
Begin
  MdmMod := 0; FnStream := 0; FnFeed := 0; FnStop := 0; FnInfo := 0;
  SndCard := 'MDM.DLL absente : pas de son';
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@MdmMod)) <> 0 Then
  Begin
    MdmMod := 0;
    Exit;
  End;
  FnStream := ProcOf(MdmMod, 'MDMSTREAM'); FnFeed := ProcOf(MdmMod, 'MDMFEED');
  FnStop := ProcOf(MdmMod, 'MDMSTOP'); FnInfo := ProcOf(MdmMod, 'MDMAUDIOINFO');
  If (FnStream = 0) Or (FnFeed = 0) Then
  Begin
    FnStream := 0; FnFeed := 0;
    Exit;
  End;
  SndCard := 'Carte son inconnue';
  If FnInfo <> 0 Then
  Begin
    B[0] := 0;
    Dummy := DllCall(FnInfo, LongInt(@B), 200, 0, 0, 0);
    SndCard := GetZ(LongInt(@B));
  End;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall(FnStop, 0, 0, 0, 0, 0);
  StreamOn := 0;
End;

{ ecrit N trames de silence }
Procedure SndPad(N : LongInt);
Var K, P : LongInt;
Begin
  For K := 1 To N Do
  Begin
    P := (Fed Mod RingS) * 4;
    WrL(LongInt(@Ring) + P, 0);
    Inc(Fed);
  End;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0;
  If (Not SndOn) Or TestMode Or (FnStream = 0) Then Exit;
  FillChar(Ring, RingBytes, 0);
  SndPad(2600);
  SndT0 := NowMs; SndF0 := 0;
  SndErr := DllCall(FnStream, LongInt(@Ring), RingBytes, OutRate, 16, 2);
  If SndErr = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall(FnFeed, Fed * 4, 0, 0, 0, 0);
  End;
End;

{ position que devrait avoir l'ecriture d'apres l'horloge du systeme
  (0,2 s d'avance), comme dans NES.PAS }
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

{ son produit par le SPU depuis l'appel precedent -> anneau de MDM ;
  trop en avance, il est laisse de cote ; en retard, du silence comble }
Procedure SndFeedSpu;
Var T, P, L, R, V : LongInt;
Begin
  If StreamOn = 0 Then
  Begin
    SpuOutRd := SpuOutW;
    Exit;
  End;
  T := SndTarget;
  If Fed > T + 4410 Then
  Begin
    SpuOutRd := SpuOutW;
    Exit;
  End;
  If Fed < T - 4410 Then SndPad(MinL(T - Fed, RingS Div 2));
  V := SndVol * 256 Div 100;
  While SpuOutRd <> SpuOutW Do
  Begin
    L := (SpuOutL[SpuOutRd] * V) Div 256;
    R := (SpuOutR[SpuOutRd] * V) Div 256;
    SpuOutRd := (SpuOutRd + 1) And (SpuOutSize - 1);
    P := (Fed Mod RingS) * 4;
    WrL(LongInt(@Ring) + P, (L And $FFFF) Or (R Shl 16));
    Inc(Fed);
  End;
  If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := 0;
  If Fed > 400000000 Then
  Begin
    SndStop;
    SndStart;
  End;
End;

Procedure SndPump;
Begin
  If StreamOn <> 0 Then
    If DllCall(FnFeed, Fed * 4, 0, 0, 0, 0) < 0 Then StreamOn := 0;
End;

{ ==================================================================== }
{ Manettes de jeu : GAMEPAD.DLL chargee si elle est la                  }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnGpInfo : LongInt;
  PadOk : LongInt;
  GpBits : Array[0..1] Of LongInt;     { boutons donnes par la manette de jeu }
  GpAx : Array[0..1, 0..3] Of LongInt; { RX, RY, LX, LY (0 a 255) }
  GpGuide : Array[0..1] Of Boolean;
  PadConn : Array[0..1] Of Boolean;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

Procedure PadLoad;
Var R : LongInt;
Begin
  PadOk := 0; GpMod := 0;
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnGpInfo := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := ProcOf(GpMod, 'GpOpen'); FnClose := ProcOf(GpMod, 'GpClose'); FnCount := ProcOf(GpMod, 'GpCount');
  FnPoll := ProcOf(GpMod, 'GpPoll'); FnGpInfo := ProcOf(GpMod, 'GpInfo');
  If (FnOpen = 0) Or (FnPoll = 0) Then Exit;
  R := DllCall(FnOpen, 0, 0, 0, 0, 0);
  If R < 0 Then Exit;
  PadOk := 1;
End;

Procedure PadClose;
Begin
  If (PadOk <> 0) And (FnClose <> 0) Then Dummy := DllCall(FnClose, 0, 0, 0, 0, 0);
  PadOk := 0;
End;

Function PadName(I : LongInt) : String;
Var S : String;
Begin
  PadName := '';
  If (PadOk = 0) Or (FnGpInfo = 0) Then Exit;
  FillChar(GpInf, SizeOf(GpInf), 0);
  If DllCall(FnGpInfo, I, LongInt(@GpInf), 0, 0, 0) <> 0 Then Exit;
  S := GetZ(LongInt(@GpInf) + 192);
  If S = '' Then S := GetZ(LongInt(@GpInf) + 128);
  If S = '' Then S := 'Manette ' + IStr(I + 1);
  PadName := S;
End;

{ axe de la manette de jeu (-32767 a 32767) -> 0 a 255 }
Function AxByte(V : LongInt) : LongInt;
Begin
  V := 128 + V Div 256;
  If V < 0 Then V := 0;
  If V > 255 Then V := 255;
  AxByte := V;
End;

{ manettes de jeu 1 et 2 : A = Croix, B = Rond, X = Carre, Y = Triangle,
  LB/RB = L1/R1, gachettes = L2/R2, Affichage = Select, Menu = Start,
  clic des manches = L3/R3, bouton central = mode analogique }
Procedure PadPoll;
Var I, B, N, Hat, Lx, Ly : LongInt; G : Boolean;
Begin
  For I := 0 To 1 Do
  Begin
    GpBits[I] := 0;
    PadConn[I] := False;
    GpAx[I, 0] := 128; GpAx[I, 1] := 128; GpAx[I, 2] := 128; GpAx[I, 3] := 128;
    G := False;
    If (PadOk <> 0) And PadUse Then
    Begin
      FillChar(GpSt, SizeOf(GpSt), 0);
      If (DllCall(FnPoll, I, LongInt(@GpSt), 0, 0, 0) = 0) And (GpSt[0] <> 0) Then
      Begin
        PadConn[I] := True;
        B := GpSt[1];
        N := 0;
        If (B And 1) <> 0 Then N := N Or (1 Shl PB_CROSS);
        If (B And 2) <> 0 Then N := N Or (1 Shl PB_CIRCLE);
        If (B And 4) <> 0 Then N := N Or (1 Shl PB_SQUARE);
        If (B And 8) <> 0 Then N := N Or (1 Shl PB_TRI);
        If (B And $10) <> 0 Then N := N Or (1 Shl PB_L1);
        If (B And $20) <> 0 Then N := N Or (1 Shl PB_R1);
        If (B And $40) <> 0 Then N := N Or (1 Shl PB_SELECT);
        If (B And $80) <> 0 Then N := N Or (1 Shl PB_START);
        If (B And $100) <> 0 Then N := N Or (1 Shl PB_L3);
        If (B And $200) <> 0 Then N := N Or (1 Shl PB_R3);
        G := (B And $400) <> 0;
        If (B And $800) <> 0 Then N := N Or (1 Shl PB_UP);
        If (B And $1000) <> 0 Then N := N Or (1 Shl PB_DOWN);
        If (B And $2000) <> 0 Then N := N Or (1 Shl PB_LEFT);
        If (B And $4000) <> 0 Then N := N Or (1 Shl PB_RIGHT);
        If GpSt[6] > 64 Then N := N Or (1 Shl PB_L2);
        If GpSt[7] > 64 Then N := N Or (1 Shl PB_R2);
        Hat := GpSt[10];
        If (Hat = 0) Or (Hat = 1) Or (Hat = 7) Then N := N Or (1 Shl PB_UP);
        If (Hat >= 3) And (Hat <= 5) Then N := N Or (1 Shl PB_DOWN);
        If (Hat >= 5) And (Hat <= 7) Then N := N Or (1 Shl PB_LEFT);
        If (Hat >= 1) And (Hat <= 3) Then N := N Or (1 Shl PB_RIGHT);
        Lx := GpSt[2]; Ly := GpSt[3];
        GpAx[I, 2] := AxByte(Lx); GpAx[I, 3] := AxByte(-Ly);
        GpAx[I, 0] := AxByte(GpSt[4]); GpAx[I, 1] := AxByte(-GpSt[5]);
        { manette numerique : le manche gauche donne aussi la croix }
        If PadType[I] <> 2 Then
        Begin
          If Ly > 12000 Then N := N Or (1 Shl PB_UP);
          If Ly < -12000 Then N := N Or (1 Shl PB_DOWN);
          If Lx < -12000 Then N := N Or (1 Shl PB_LEFT);
          If Lx > 12000 Then N := N Or (1 Shl PB_RIGHT);
        End;
        GpBits[I] := N;
      End;
    End;
    { bouton central : bascule du mode analogique (bouton ANALOG) }
    If G And Not GpGuide[I] And (PadType[I] = 2) And Not PadLock[I] Then PadAnalog[I] := Not PadAnalog[I];
    GpGuide[I] := G;
  End;
End;

{ ==================================================================== }
{ Clavier : moniteur KBD$ du noyau (KrnMonIo) pour savoir quand une     }
{ touche est relachee ; sans lui, la repetition de PM (WM_CHAR)         }
{ ==================================================================== }

Var
  MonOn, MonBusy : Boolean;
  KeyDown : Array[0..127] Of Boolean;
  KeyT : Array[0..127] Of LongInt;
  MonPk : Array[0..3] Of LongInt;
  CapSc : LongInt;

Procedure KeysClear;
Var K : LongInt;
Begin
  For K := 0 To 127 Do
  Begin
    KeyDown[K] := False;
    KeyT[K] := 0;
  End;
End;

Procedure MonPoll(Keep : Boolean);
Var Sc, Xt, N : LongInt;
Begin
  N := 0;
  While (N < 64) And (KMonIo(0, 1, LongInt(@MonPk)) = 1) Do
  Begin
    Inc(N);
    Sc := (MonPk[0] Shr 8) And 127;
    Xt := MonPk[1];
    If Sc <> 0 Then
    Begin
      If (Xt And $20000) <> 0 Then KeyDown[Sc] := False
      Else
      Begin
        If Keep And (CapSc < 0) And Not KeyDown[Sc] Then CapSc := Sc;
        KeyDown[Sc] := True;
      End;
    End;
    If (Not Keep) And ((Xt And $60000) = 0) Then Dummy := KMonIo(0, 2, LongInt(@MonPk));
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
    KeysClear;
  End
  Else
  Begin
    MonPoll(False);
    Dummy := KMonIo(0, 0, 0);
    MonOn := False;
    KeysClear;
  End;
End;

Procedure KeyTyped(Sc : LongInt);
Var Now : LongInt;
Begin
  If (Sc <= 0) Or (Sc > 127) Then Exit;
  Now := NowMs;
  If KeyT[Sc] > Now Then KeyT[Sc] := Now + 120 Else KeyT[Sc] := Now + 560;
End;

Function KeyHeld(Sc : LongInt) : Boolean;
Begin
  If MonOn Then KeyHeld := KeyDown[Sc And 127]
  Else KeyHeld := KeyT[Sc And 127] > NowMs;
End;

{ etat des deux manettes de la console (clavier + manettes de jeu) }
Procedure UpdateInput;
Var P, B, N, K : LongInt;
Begin
  For P := 0 To 1 Do
  Begin
    N := GpBits[P];
    For B := 0 To NBtn - 1 Do
      If (KeyMap[P, B] > 0) And KeyHeld(KeyMap[P, B]) Then N := N Or (1 Shl BtnBit[B]);
    If (N And ((1 Shl PB_UP) Or (1 Shl PB_DOWN))) = ((1 Shl PB_UP) Or (1 Shl PB_DOWN)) Then
      N := N And Not ((1 Shl PB_UP) Or (1 Shl PB_DOWN));
    If (N And ((1 Shl PB_LEFT) Or (1 Shl PB_RIGHT))) = ((1 Shl PB_LEFT) Or (1 Shl PB_RIGHT)) Then
      N := N And Not ((1 Shl PB_LEFT) Or (1 Shl PB_RIGHT));
    PadBtn[P] := N;
    For K := 0 To 3 Do PadAx[P, K] := GpAx[P, K];
  End;
End;

Function ScanOf(C : Char; Def : LongInt) : LongInt;
Var Sc, V : LongInt;
Begin
  ScanOf := Def;
  If C = ' ' Then Exit;
  For Sc := 2 To 53 Do
  Begin
    V := KKbdCtl(8, Sc);
    If (V = Ord(C)) Or (V = Ord(C) - 32) Then
    Begin
      ScanOf := Sc;
      Exit;
    End;
  End;
End;

Procedure DefaultKeys(P : LongInt);
Var B : LongInt;
Begin
  For B := 0 To NBtn - 1 Do
    If P = 0 Then KeyMap[0, B] := ScanOf(DefChr1[B + 1], DefKey1[B])
    Else KeyMap[1, B] := ScanOf(DefChr2[B + 1], DefKey2[B]);
End;

Function KeyName(Sc : LongInt) : String;
Var S : String; V : LongInt;
Begin
  S := '';
  Case Sc Of
    0 : S := '(aucune)';
    $01 : S := #144'chap';
    $0E : S := 'Retour arri'#138're';
    $0F : S := 'Tab';
    $1C : S := 'Entr'#130'e';
    $1D : S := 'Ctrl';
    $2A : S := 'Maj gauche';
    $36 : S := 'Maj droite';
    $38 : S := 'Alt';
    $39 : S := 'Espace';
    $3A : S := 'Verr Maj';
    $45 : S := 'Verr Num';
    $46 : S := 'Arr'#136't d'#130'fil';
    $47 : S := 'Origine';
    $48 : S := 'Fl'#138'che haut';
    $49 : S := 'Page pr'#130'c.';
    $4A : S := '- (pav'#130')';
    $4B : S := 'Fl'#138'che gauche';
    $4C : S := '5 (pav'#130')';
    $4D : S := 'Fl'#138'che droite';
    $4E : S := '+ (pav'#130')';
    $4F : S := 'Fin';
    $50 : S := 'Fl'#138'che bas';
    $51 : S := 'Page suiv.';
    $52 : S := 'Inser';
    $53 : S := 'Suppr';
    $57 : S := 'F11';
    $58 : S := 'F12';
  End;
  If (S = '') And (Sc >= $3B) And (Sc <= $44) Then S := 'F' + IStr(Sc - $3A);
  If S = '' Then
  Begin
    V := KKbdCtl(8, Sc);
    If (V > 32) And (V < 256) Then
    Begin
      If (V >= Ord('a')) And (V <= Ord('z')) Then V := V - 32;
      S := Chr(V);
    End
    Else S := 'Touche ' + IStr(Sc);
  End;
  KeyName := S;
End;

Function BtnName(B : LongInt) : String;
Begin
  Case B Of
    0 : BtnName := 'Haut';
    1 : BtnName := 'Bas';
    2 : BtnName := 'Gauche';
    3 : BtnName := 'Droite';
    4 : BtnName := 'Croix';
    5 : BtnName := 'Rond';
    6 : BtnName := 'Carr'#130;
    7 : BtnName := 'Triangle';
    8 : BtnName := 'L1';
    9 : BtnName := 'R1';
    10 : BtnName := 'L2';
    11 : BtnName := 'R2';
    12 : BtnName := 'Select';
  Else
    BtnName := 'Start';
  End;
End;

{ ==================================================================== }
{ Image : recopie de l'image de la console (00RRGGBBh, taille variable) }
{ dans une image de la taille de la fenetre, puis GpiDrawBits           }
{ ==================================================================== }

Var
  OutMode : LongInt;                   { 0 : 24 bits ; 1 : 256 couleurs (3-3-2) ; 2 : 16 couleurs tramees }
  OutBuf : PBytes;
  OutMax : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  DitA, DitB, DitT : Array[0..511] Of Byte;
  XMap, YMap : Array[0..2047] Of LongInt;
  AreaW, AreaH, ImgX, ImgY, ImgW, ImgH, OutStride : LongInt;
  SrcW, SrcH : LongInt;                { taille de l'image de la console mise en page }

Function Dist(A, B : LongInt) : LongInt;
Var R, G, Bl : LongInt;
Begin
  R := ((A Shr 16) And 255) - ((B Shr 16) And 255);
  G := ((A Shr 8) And 255) - ((B Shr 8) And 255);
  Bl := (A And 255) - (B And 255);
  Dist := R * R * 3 + G * G * 4 + Bl * Bl * 2;
End;

{ ecran de 16 couleurs : chaque couleur (3 bits par composante) devient
  un melange tramee (Bayer 4 x 4) de deux couleurs du VGA }
Procedure InitDither;
Var I, A, B, T, C, M, D, Best, R, G, Bl, Want : LongInt;
Begin
  For I := 0 To 511 Do
  Begin
    Want := ((((I Shr 6) And 7) * 255 Div 7) Shl 16) Or ((((I Shr 3) And 7) * 255 Div 7) Shl 8) Or ((I And 7) * 255 Div 7);
    Best := $7FFFFFFF;
    DitA[I] := 7; DitB[I] := 7; DitT[I] := 0;
    For A := 0 To 15 Do
      For B := A To 15 Do
      Begin
        C := Vga16[PmVga[A]]; M := Vga16[PmVga[B]];
        If (A <> B) And (Dist(C, M) > 3 * 170 * 170 * 4) Then Continue;
        For T := 0 To 16 Do
        Begin
          If (A = B) And (T > 0) Then Break;
          R := (((C Shr 16) And 255) * (16 - T) + ((M Shr 16) And 255) * T) Div 16;
          G := (((C Shr 8) And 255) * (16 - T) + ((M Shr 8) And 255) * T) Div 16;
          Bl := ((C And 255) * (16 - T) + (M And 255) * T) Div 16;
          D := Dist((R Shl 16) Or (G Shl 8) Or Bl, Want);
          If (T > 0) And (T < 16) Then D := D + Dist(C, M) Div 12;
          If D < Best Then
          Begin
            Best := D;
            DitA[I] := A; DitB[I] := B; DitT[I] := T;
          End;
        End;
      End;
  End;
End;

Procedure SetBmi(W, H : LongInt);
Var I, A, C : LongInt;
Begin
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, W);
  WrL(LongInt(@Bmi) + 8, H);
  WrW(LongInt(@Bmi) + 12, 1);
  If OutMode = 0 Then WrW(LongInt(@Bmi) + 14, 24) Else WrW(LongInt(@Bmi) + 14, 8);
  For I := 0 To 255 Do
  Begin
    C := 0;
    If OutMode = 1 Then
    Begin
      { 3-3-2 ; composantes 0 et 255 evitees comme pour FrameOut }
      C := (((I Shr 5) * 36 + 1) Shl 16) Or ((((I Shr 2) And 7) * 36 + 1) Shl 8) Or ((I And 3) * 84 + 1);
    End
    Else If (OutMode = 2) And (I < 16) Then C := DefTab[I];
    A := LongInt(@Bmi) + 16 + I * 4;
    WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255); WrB(A + 3, 0);
  End;
End;

{ place de l'image dans la zone : la plus grande en 4/3 }
Procedure Layout;
Var W, H, K : LongInt;
Begin
  If FullScr Then
  Begin
    AreaW := CliW; AreaH := CliH;
  End
  Else
  Begin
    AreaW := CliW; AreaH := MaxL(1, CliH - StatH);
  End;
  If SrcW < 1 Then SrcW := 320;
  If SrcH < 1 Then SrcH := 240;
  H := AreaH;
  W := H * 4 Div 3;
  If W > AreaW Then
  Begin
    W := AreaW;
    H := W * 3 Div 4;
  End;
  If W > 2048 Then W := 2048;
  If H > 2048 Then H := 2048;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  ImgW := W; ImgH := H;
  ImgX := (AreaW - W) Div 2;
  If FullScr Then ImgY := (AreaH - H) Div 2 Else ImgY := StatH + (AreaH - H) Div 2;
  For K := 0 To W - 1 Do XMap[K] := K * SrcW Div W;
  For K := 0 To H - 1 Do YMap[K] := K * SrcH Div H;
  If OutMode = 0 Then OutStride := (W * 3 + 3) And Not 3 Else OutStride := (W + 3) And Not 3;
  If OutStride * H + 8 > OutMax Then
  Begin
    ImgH := (OutMax - 8) Div OutStride;
    H := ImgH;
  End;
  SetBmi(W, H);
End;

{ point (Sx, Sy) de l'image, moyenne de quatre points si Lissage }
Function SrcPix(P : PLongs; Sx, Sy : LongInt) : LongInt;
Var A, B, C, D, X1, Y1 : LongInt;
Begin
  A := P^[Sy * SrcW + Sx];
  If Not Smooth Then
  Begin
    SrcPix := A;
    Exit;
  End;
  X1 := Sx + 1; If X1 >= SrcW Then X1 := Sx;
  Y1 := Sy + 1; If Y1 >= SrcH Then Y1 := Sy;
  B := P^[Sy * SrcW + X1]; C := P^[Y1 * SrcW + Sx]; D := P^[Y1 * SrcW + X1];
  SrcPix := ((((A And $FCFCFC) Shr 2) + ((B And $FCFCFC) Shr 2) + ((C And $FCFCFC) Shr 2) + ((D And $FCFCFC) Shr 2))
             And $FFFFFF) Or $010101;
End;

{ image de sortie depuis le tampon d'affichage ; rangees du bas vers le
  haut (bitmap de PM), une rangee identique a la precedente est recopiee }
Procedure RenderOut(P : PLongs);
Var Y, X, R, Sy, A, Prev, C, I : LongInt; PL : PLong;
Begin
  If (OutBuf = Nil) Or (P = Nil) Then Exit;
  Prev := -1;
  For R := 0 To ImgH - 1 Do
  Begin
    Y := ImgH - 1 - R;
    Sy := YMap[Y];
    A := LongInt(OutBuf) + R * OutStride;
    If (Sy = Prev) And (OutMode <> 2) And Not Smooth Then
      Move(Pointer(A - OutStride)^, Pointer(A)^, OutStride)
    Else If OutMode = 0 Then
    Begin
      For X := 0 To ImgW - 1 Do
      Begin
        PL := Pointer(A);
        PL^ := SrcPix(P, XMap[X], Sy);
        Inc(A, 3);
      End;
    End
    Else If OutMode = 1 Then
    Begin
      For X := 0 To ImgW - 1 Do
      Begin
        C := SrcPix(P, XMap[X], Sy);
        WrB(A, ((C Shr 16) And $E0) Or (((C Shr 8) And $E0) Shr 3) Or ((C And $C0) Shr 6));
        Inc(A);
      End;
    End
    Else
    Begin
      For X := 0 To ImgW - 1 Do
      Begin
        C := SrcPix(P, XMap[X], Sy);
        I := (((C Shr 21) And 7) Shl 6) Or (((C Shr 13) And 7) Shl 3) Or ((C Shr 5) And 7);
        If Bayer[(Y And 3) * 4 + (X And 3)] < DitT[I] Then WrB(A, DitB[I]) Else WrB(A, DitA[I]);
        Inc(A);
      End;
    End;
    Prev := Sy;
  End;
End;

Procedure Blit(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If OutBuf = Nil Then Exit;
  P[0] := ImgX; P[1] := ImgY; P[2] := ImgX + ImgW; P[3] := ImgY + ImgH;
  P[4] := 0; P[5] := 0; P[6] := ImgW; P[7] := ImgH;
  Dummy := GpiDrawBits(Hps, LongInt(OutBuf), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure TextAt(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt; B : Array[0..259] Of Byte;
Begin
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  PutZ(LongInt(@B), S);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@B), LongInt(@Rc), Fg, Bg, Fl);
End;

Procedure DrawBorders(Hps : LongInt);
Var Y0 : LongInt;
Begin
  If FullScr Then Y0 := 0 Else Y0 := StatH;
  FillR(Hps, 0, Y0, CliW, ImgY, CLR_BLACK);
  FillR(Hps, 0, ImgY + ImgH, CliW, CliH, CLR_BLACK);
  FillR(Hps, 0, ImgY, ImgX, ImgY + ImgH, CLR_BLACK);
  FillR(Hps, ImgX + ImgW, ImgY, CliW, ImgY + ImgH, CLR_BLACK);
End;

Procedure StatBox(Hps, X1, X2 : LongInt; S : String);
Begin
  FillR(Hps, X1, 3, X2, 4, CLR_WHITE);
  FillR(Hps, X2 - 1, 3, X2, StatH - 3, CLR_WHITE);
  FillR(Hps, X1, StatH - 4, X2, StatH - 3, CLR_DARKGRAY);
  FillR(Hps, X1, 3, X1 + 1, StatH - 3, CLR_DARKGRAY);
  FillR(Hps, X1 + 1, 4, X2 - 1, StatH - 4, CLR_PALEGRAY);
  TextAt(Hps, X1 + 5, 4, X2 - 3, StatH - 4, S, CLR_BLACK, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
End;

Procedure DrawStatus(Hps : LongInt);
Var W1, W3, W4, X : LongInt;
Begin
  If FullScr Then Exit;
  FillR(Hps, 0, 0, CliW, StatH, CLR_PALEGRAY);
  FillR(Hps, 0, StatH - 1, CliW, StatH, CLR_WHITE);
  W1 := 104; W3 := 72; W4 := 112;
  If CliW < 440 Then W4 := 0;
  StatBox(Hps, 2, 2 + W1, StatTxt[0]);
  X := CliW - 2 - W3 - W4;
  StatBox(Hps, 4 + W1, X - 2, StatTxt[1]);
  StatBox(Hps, X, X + W3, StatTxt[2]);
  If W4 > 0 Then StatBox(Hps, X + W3 + 2, CliW - 2, StatTxt[3]);
  StatDirty := False;
End;

{ ecran sans disque : titre et rappel de la commande Ouvrir }
Procedure DrawIdle(Hps : LongInt);
Var Cy, X, Y : LongInt;
Begin
  FillR(Hps, ImgX, ImgY, ImgX + ImgW, ImgY + ImgH, CLR_DARKBLUE);
  Cy := ImgY + ImgH Div 2;
  { petite console dessinee : boitier gris, couvercle, disque }
  X := ImgX + ImgW Div 2 - 60; Y := Cy + 44;
  If Y + 60 < ImgY + ImgH Then
  Begin
    FillR(Hps, X, Y, X + 120, Y + 44, CLR_BLACK);
    FillR(Hps, X + 2, Y + 2, X + 118, Y + 42, CLR_DARKGRAY);
    FillR(Hps, X + 4, Y + 4, X + 116, Y + 40, CLR_PALEGRAY);
    FillR(Hps, X + 30, Y + 14, X + 90, Y + 38, CLR_DARKGRAY);
    FillR(Hps, X + 46, Y + 20, X + 74, Y + 32, CLR_WHITE);
    FillR(Hps, X + 57, Y + 24, X + 63, Y + 28, CLR_DARKGRAY);
    FillR(Hps, X + 8, Y + 8, X + 20, Y + 12, CLR_DARKGREEN);
    FillR(Hps, X + 98, Y + 8, X + 110, Y + 12, CLR_DARKGRAY);
  End;
  TextAt(Hps, ImgX, Cy + 12, ImgX + ImgW, Cy + 36, AppName, CLR_WHITE, CLR_DARKBLUE, DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 12, ImgX + ImgW, Cy + 8, 'Aucun disque n''est charg'#130'.', CLR_PALEGRAY, CLR_DARKBLUE,
         DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 34, ImgX + ImgW, Cy - 14, 'Fichier - Ouvrir une image CD (Ctrl+O)', CLR_PALEGRAY,
         CLR_DARKBLUE, DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 56, ImgX + ImgW, Cy - 36, 'D'#130'monstration : C:\PS1\OS2DEMO.EXE', CLR_PALEGRAY,
         CLR_DARKBLUE, DT_CENTER Or DT_VCENTER);
End;

Procedure DrawOsd(Hps : LongInt);
Begin
  If FullScr And ShowFps And Loaded Then
    TextAt(Hps, 4, CliH - 20, 100, CliH - 2, IStr(FpsVal) + ' im/s', CLR_WHITE, CLR_BLACK, DT_LEFT Or DT_VCENTER);
End;

{ ==================================================================== }
{ Boites de dialogue (fenetres de PM grises, comme les autres            }
{ applications d'OS2-Zero)                                              }
{ ==================================================================== }

Const
  DK_FILE = 1; DK_KEYS = 2; DK_SOUND = 3; DK_CARDS = 4; DK_ABOUT = 5; DK_BIOS = 6;
  ID_EF = 20; ID_LIST = 21; ID_DEF = 22;
  ID_P1 = 30; ID_P2 = 31; ID_CHANGE = 32; ID_CLEAR = 33; ID_KDEF = 34; ID_PADUSE = 35; ID_PROMPT = 36;
  ID_PAD1 = 37; ID_PAD2 = 38; ID_PTYPE = 39;
  ID_SNDON = 40; ID_VOL = 41; ID_REV = 42; ID_CDA = 43;
  ID_C1ON = 50; ID_C2ON = 51; ID_C1EF = 52; ID_C2EF = 53; ID_C1FMT = 54; ID_C2FMT = 55; ID_CLIST = 56;
  ID_BHLE = 60; ID_BFILE = 61; ID_BEF = 62; ID_BBROWSE = 63;

Var
  DlgKind : LongInt;
  DlgTitle : String[80];
  { boite Manettes et clavier }
  KdMap : Array[0..1, 0..NBtn - 1] Of LongInt;
  KdType : Array[0..1] Of LongInt;
  KdPl, KdCap, KdCapBtn : LongInt;
  KdCapMon : Boolean;
  KdRadio : Array[0..1] Of LongInt;
  KdSave : Array[0..NBtn - 1] Of LongInt;
  KdPrompt, KdUse, KdCombo : LongInt;
  { boite Cartes memoire }
  CdOn, CdEf : Array[0..1] Of LongInt;
  CdFmt : Array[0..1] Of Boolean;
  { boite BIOS }
  BdHle, BdFile : LongInt;

Function DlgOpen(Kind : LongInt; Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgKind := Kind;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('PS1DLG'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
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
  DlgFr := 0; DlgKind := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Lbl(S : String; X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, H, Id);
  Gray(C);
  Lbl := C;
End;

Function GroupBox(S : String; X, Y, W, H : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, Z(S), SS_GROUPBOX, X, Y, W, H, 0);
  Gray(C);
  GroupBox := C;
End;

Function Btn(S : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or Style, X, Y, W, H, Id);
  If (Style And 15) <> 0 Then Gray(C);
  Btn := C;
End;

Function Entry(S : String; X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, H, Id);
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 250, 0);
  Dummy := WinSetWindowText(C, Z(S));
  Entry := C;
End;

Procedure OkCancel;
Begin
  Dummy := Btn('OK', BS_PUSHBUTTON Or BS_DEFAULT, DlgW - 208, 8, 96, 26, ID_OK);
  Dummy := Btn('Annuler', BS_PUSHBUTTON, DlgW - 104, 8, 96, 26, ID_CANCEL);
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function IsChecked(H : LongInt) : Boolean;
Begin
  IsChecked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

{ manette dessinee (boite A propos) : une manette generique grise a
  deux poignees, croix, quatre boutons ronds et deux manches }
Procedure DrawPad(Hps, X, Y : LongInt);
Begin
  FillR(Hps, X, Y + 14, X + 140, Y + 58, CLR_BLACK);
  FillR(Hps, X + 2, Y + 16, X + 138, Y + 56, CLR_DARKGRAY);
  FillR(Hps, X + 4, Y + 18, X + 136, Y + 54, CLR_PALEGRAY);
  { poignees }
  FillR(Hps, X + 6, Y, X + 36, Y + 20, CLR_BLACK);
  FillR(Hps, X + 8, Y + 2, X + 34, Y + 20, CLR_PALEGRAY);
  FillR(Hps, X + 104, Y, X + 134, Y + 20, CLR_BLACK);
  FillR(Hps, X + 106, Y + 2, X + 132, Y + 20, CLR_PALEGRAY);
  { croix }
  FillR(Hps, X + 12, Y + 34, X + 36, Y + 42, CLR_DARKGRAY);
  FillR(Hps, X + 20, Y + 26, X + 28, Y + 50, CLR_DARKGRAY);
  { boutons }
  FillR(Hps, X + 112, Y + 44, X + 120, Y + 52, CLR_DARKGREEN);
  FillR(Hps, X + 122, Y + 34, X + 130, Y + 42, CLR_RED);
  FillR(Hps, X + 112, Y + 24, X + 120, Y + 32, CLR_BLUE);
  FillR(Hps, X + 102, Y + 34, X + 110, Y + 42, CLR_DARKRED);
  { Select, Start }
  FillR(Hps, X + 52, Y + 40, X + 64, Y + 44, CLR_BLACK);
  FillR(Hps, X + 76, Y + 40, X + 88, Y + 44, CLR_BLACK);
  { manches }
  FillR(Hps, X + 44, Y + 20, X + 60, Y + 34, CLR_BLACK);
  FillR(Hps, X + 80, Y + 20, X + 96, Y + 34, CLR_BLACK);
  { cordon }
  FillR(Hps, X + 68, Y + 58, X + 72, Y + 80, CLR_DARKGRAY);
End;

Procedure DlgPaint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  If DlgKind = DK_ABOUT Then DrawPad(Hps, 12, DlgH - 120);
  Dummy := WinEndPaint(Hps);
End;

{ ------------------------------------------- Ouvrir un fichier }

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
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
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
    Rc := DosFindFirst(Z(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := RdB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
        End;
        Dec(N);
        K := RdB(LongInt(@FindBuf) + Off) Or (RdB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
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
  If DirExists(S) Then
  Begin
    FdDir := S + '\'; FdFill;
    Exit;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileDialog(Title, Mask : String; Var Name : String) : Boolean;
Var W, H : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen(DK_FILE, Title, W, H) Then Exit;
  Dummy := Lbl('Nom du fichier :', 10, H - 28, W - 20, 20, 10);
  DlgEf := Entry('', 10, H - 52, W - 20, 20, ID_EF);
  Dummy := Lbl('R'#130'pertoire :', 10, H - 78, 100, 20, 11);
  DlgDl := Lbl('', 110, H - 78, W - 120, 20, 12);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := Btn('Ouvrir', BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Btn('Annuler', BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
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
    If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
End;

{ ---------------------------------------- Manettes et clavier }

Function KdLine(B : LongInt) : String;
Var S : String;
Begin
  S := BtnName(B);
  While Length(S) < 10 Do S := S + ' ';
  KdLine := S + ': ' + KeyName(KdMap[KdPl, B]);
End;

Procedure KdFill;
Var B : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  For B := 0 To NBtn - 1 Do
    Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(KdLine(B)));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  SetCheck(KdRadio[0], KdPl = 0);
  SetCheck(KdRadio[1], KdPl = 1);
  Dummy := WinSendMsg(KdCombo, LM_SELECTITEM, KdType[KdPl], 1);
End;

Procedure KdRefresh(Sel : LongInt);
Begin
  Dummy := WinSendMsg(DlgLb, LM_SETITEMTEXT, Sel, Z(KdLine(Sel)));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, Sel, 1);
End;

Procedure KdCapEnd(Sc : LongInt);
Begin
  If KdCapMon Then
  Begin
    Dummy := KMonIo(0, 0, 0);
    KdCapMon := False;
  End;
  Dummy := WinStopTimer(Hab, DlgCl, 2);
  KdCap := 0;
  If (Sc > 0) And (Sc <> 1) Then
  Begin
    KdMap[KdPl, KdCapBtn] := Sc;
    KdRefresh(KdCapBtn);
  End;
  Dummy := WinSetWindowText(KdPrompt, Z('Choisissez un bouton puis Changer.'));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure KdCapStart;
Var I : LongInt;
Begin
  I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= NBtn) Then Exit;
  KdCapBtn := I;
  KdCap := 1;
  CapSc := -1;
  KeysClear;
  Dummy := WinSetWindowText(KdPrompt, Z('Appuyez sur la touche (' + BtnName(I) + ')... '#144'chap : annuler'));
  KdCapMon := False;
  If Not MonBusy Then
    If KMonIo(0, 0, 1) = 0 Then KdCapMon := True;
  Dummy := WinStartTimer(Hab, DlgCl, 2, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgCl);
End;

Procedure KdTypeSync;
Var I : LongInt;
Begin
  I := WinSendMsg(KdCombo, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I <= 2) Then KdType[KdPl] := I;
End;

Procedure KeysCommand(Id : LongInt);
Var I : LongInt;
Begin
  Case Id Of
    ID_OK : DlgEnd := ID_OK;
    ID_CANCEL : DlgEnd := ID_CANCEL;
    ID_CHANGE : KdCapStart;
    ID_CLEAR :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < NBtn) Then
        Begin
          KdMap[KdPl, I] := 0;
          KdRefresh(I);
        End;
      End;
    ID_KDEF :
      Begin
        For I := 0 To NBtn - 1 Do KdSave[I] := KeyMap[KdPl, I];
        DefaultKeys(KdPl);
        For I := 0 To NBtn - 1 Do
        Begin
          KdMap[KdPl, I] := KeyMap[KdPl, I];
          KeyMap[KdPl, I] := KdSave[I];
        End;
        KdFill;
      End;
  End;
End;

Procedure KeysControl(Mp1 : LongInt);
Var Id : LongInt;
Begin
  Id := Lo16(Mp1);
  If ((Id = ID_P1) Or (Id = ID_P2)) And (Hi16(Mp1) = BN_CLICKED) Then
  Begin
    KdTypeSync;
    KdPl := Id - ID_P1;
    KdFill;
  End
  Else If (Id = ID_LIST) And (Hi16(Mp1) = LN_ENTER) Then KdCapStart
  Else If (Id = ID_PTYPE) And (Hi16(Mp1) = LN_SELECT) Then KdTypeSync;
End;

Function PadLine(I : LongInt) : String;
Var S : String;
Begin
  If PadOk = 0 Then
  Begin
    If GpMod = 0 Then S := 'GAMEPAD.DLL absente' Else S := 'pilote de manettes indisponible';
  End
  Else
  Begin
    S := PadName(I);
    PadPoll;
    If (S = '') Or Not PadConn[I] Then
    Begin
      If PadUse Then S := 'non branch'#130'e' Else S := 'non utilis'#130'e';
    End;
  End;
  PadLine := 'Manette de jeu ' + IStr(I + 1) + ' : ' + S;
End;

Procedure KeysDialog;
Var W, H, P, B : LongInt; S : String;
Begin
  W := 470; H := 400;
  For P := 0 To 1 Do
  Begin
    For B := 0 To NBtn - 1 Do KdMap[P, B] := KeyMap[P, B];
    KdType[P] := PadType[P];
  End;
  KdPl := 0; KdCap := 0; KdCapMon := False;
  If Not DlgOpen(DK_KEYS, 'Manettes et clavier', W, H) Then Exit;
  Dummy := GroupBox('Manette de la console et clavier', 8, 128, W - 16, H - 134);
  KdRadio[0] := Btn('Joueur ~1', BS_RADIOBUTTON, 20, H - 50, 100, 20, ID_P1);
  KdRadio[1] := Btn('Joueur ~2', BS_RADIOBUTTON, 130, H - 50, 100, 20, ID_P2);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 20, 138, 250, H - 194, ID_LIST);
  Dummy := Lbl('Manette :', 284, H - 52, 120, 20, 0);
  KdCombo := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 284, H - 76, 170, 22, ID_PTYPE);
  Dummy := WinSendMsg(KdCombo, LM_INSERTITEM, -1, Z('Aucune'));
  Dummy := WinSendMsg(KdCombo, LM_INSERTITEM, -1, Z('Num'#130'rique'));
  Dummy := WinSendMsg(KdCombo, LM_INSERTITEM, -1, Z('Analogique (DualShock)'));
  Dummy := Btn('~Changer...', BS_PUSHBUTTON, 284, H - 116, 150, 26, ID_CHANGE);
  Dummy := Btn('~Effacer', BS_PUSHBUTTON, 284, H - 148, 150, 26, ID_CLEAR);
  Dummy := Btn('~Par d'#130'faut', BS_PUSHBUTTON, 284, H - 180, 150, 26, ID_KDEF);
  KdPrompt := Ctl(WC_STATIC, Z('Choisissez un bouton puis Changer.'), SS_TEXT Or $4000, 284, 140, 170, 60, ID_PROMPT);
  Gray(KdPrompt);
  Dummy := GroupBox('Manettes de jeu (USB)', 8, 40, W - 16, 84);
  KdUse := Btn('~Utiliser les manettes de jeu (GAMEPAD.DLL)', BS_AUTOCHECKBOX, 20, 94, W - 40, 20, ID_PADUSE);
  SetCheck(KdUse, PadUse);
  Dummy := Lbl(PadLine(0), 20, 72, W - 40, 20, ID_PAD1);
  Dummy := Lbl(PadLine(1), 20, 50, W - 40, 20, ID_PAD2);
  OkCancel;
  KdFill;
  If DlgRun(DlgLb) = ID_OK Then
  Begin
    KdTypeSync;
    For P := 0 To 1 Do
    Begin
      For B := 0 To NBtn - 1 Do KeyMap[P, B] := KdMap[P, B];
      If PadType[P] <> KdType[P] Then
      Begin
        PadType[P] := KdType[P];
        PadAnalog[P] := False; PadCfg[P] := False;
      End;
      PrfPut('PADTYPE' + IStr(P + 1), IStr(PadType[P]));
    End;
    PadUse := IsChecked(KdUse);
    For P := 0 To 1 Do
    Begin
      S := '';
      For B := 0 To NBtn - 1 Do S := S + IStr(KeyMap[P, B]) + ' ';
      PrfPut('KEYS' + IStr(P + 1), S);
    End;
    PrfPut('PAD', IStr(Ord(PadUse)));
  End;
  If KdCap <> 0 Then KdCapEnd(0);
  DlgClose;
End;

Function KeysChar(H, Msg, Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Sc : LongInt;
Begin
  KeysChar := False;
  If KdCap = 0 Then Exit;
  KeysChar := True;
  Fl := Lo16(Mp1);
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  If KdCapMon Then Exit;
  Sc := (Mp1 Shr 24) And 255;
  If Sc > 0 Then KdCapEnd(Sc);
End;

Procedure KeysTimer;
Begin
  If (KdCap = 0) Or Not KdCapMon Then Exit;
  MonPoll(True);
  If CapSc > 0 Then KdCapEnd(CapSc);
End;

{ ------------------------------------------------- Cartes memoire }

{ sauvegardes d'une carte (repertoire : blocs 1 a 15) }
Procedure CardsFill;
Var P, F, N, Used : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  For P := 0 To 1 Do
  Begin
    N := 0; Used := 0;
    For F := 1 To 15 Do
    Begin
      If (CardB[P]^[F * 128] And $F0) = $50 Then Inc(Used);
      If CardB[P]^[F * 128] = $51 Then
      Begin
        S := DirName(P, F);
        Inc(N);
        Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z('Carte ' + IStr(P + 1) + ', bloc ' + IStr(F) + ' : ' + S +
                 ' (' + IStr((CardB[P]^[F * 128 + 4] Or (CardB[P]^[F * 128 + 5] Shl 8) Or
                 (CardB[P]^[F * 128 + 6] Shl 16)) Div 8192) + ' bloc(s))'));
      End;
    End;
    If N = 0 Then Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z('Carte ' + IStr(P + 1) + ' : vide (15 blocs libres)'))
    Else Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z('Carte ' + IStr(P + 1) + ' : ' + IStr(15 - Used) +
                  ' bloc(s) libre(s)'));
  End;
End;

Procedure CardsCommand(Id : LongInt);
Var P : LongInt;
Begin
  Case Id Of
    ID_OK : DlgEnd := ID_OK;
    ID_CANCEL : DlgEnd := ID_CANCEL;
    ID_C1FMT, ID_C2FMT :
      Begin
        P := Id - ID_C1FMT;
        If WinMessageBox(HWND_DESKTOP, DlgFr, Z('Effacer toutes les sauvegardes de la carte ' + IStr(P + 1) + ' ?'),
                         Z2('Cartes m'#130'moire'), 0, MB_YESNO Or MB_ICONQUESTION Or MB_MOVEABLE) = MBID_YES Then
        Begin
          CardFormat(P);
          CardDirty[P] := True;
          CdFmt[P] := True;
          CardsFill;
        End;
      End;
  End;
End;

Procedure CardsDialog;
Var W, H, P, Y : LongInt; S : String;
Begin
  W := 470; H := 360;
  CdFmt[0] := False; CdFmt[1] := False;
  If Not DlgOpen(DK_CARDS, 'Cartes m'#130'moire', W, H) Then Exit;
  For P := 0 To 1 Do
  Begin
    Y := H - 92 - P * 90;
    Dummy := GroupBox('Carte ' + IStr(P + 1) + ' (fente ' + IStr(P + 1) + ')', 8, Y, W - 16, 86);
    CdOn[P] := Btn('~Ins'#130'r'#130'e', BS_AUTOCHECKBOX, 20, Y + 50, 120, 20, ID_C1ON + P);
    SetCheck(CdOn[P], CardOn[P]);
    Dummy := Btn('~Formater...', BS_PUSHBUTTON, W - 140, Y + 46, 120, 26, ID_C1FMT + P);
    Dummy := Lbl('Fichier :', 20, Y + 14, 70, 20, 0);
    CdEf[P] := Entry(CardPath[P], 90, Y + 14, W - 112, 20, ID_C1EF + P);
  End;
  Dummy := Lbl('Sauvegardes :', 12, 160, W - 24, 18, 0);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 42, W - 20, 116, ID_CLIST);
  CardsFill;
  OkCancel;
  If DlgRun(CdOn[0]) = ID_OK Then
  Begin
    For P := 0 To 1 Do
    Begin
      CardOn[P] := IsChecked(CdOn[P]);
      S := Trim(CtlText(CdEf[P]));
      If S = '' Then S := 'C:\PS1\CARTE' + IStr(P + 1) + '.MCR';
      If UpStr(S) <> UpStr(CardPath[P]) Then
      Begin
        If CardDirty[P] Then Dummy := CardSave(P, CardPath[P]);
        CardPath[P] := S;
        If Not CardLoad(P, S) Then CardDirty[P] := True;
      End;
      If CdFmt[P] Then Dummy := CardSave(P, CardPath[P]);
      PrfPut('CARD' + IStr(P + 1), CardPath[P]);
      PrfPut('CARD' + IStr(P + 1) + 'ON', IStr(Ord(CardOn[P])));
    End;
  End
  Else
    For P := 0 To 1 Do
      If CdFmt[P] Then Dummy := CardLoad(P, CardPath[P]);
  DlgClose;
End;

{ ------------------------------------------------------------- BIOS }

{ region d'un BIOS : texte de licence de sa zone (SCEA, SCEE, SCEI) }
Function BiosRegion : LongInt;
Var I : LongInt;
Begin
  BiosRegion := -1;
  For I := 0 To BiosSize - 5 Do
    If (BiosB^[I] = Ord('S')) And (BiosB^[I + 1] = Ord('C')) And (BiosB^[I + 2] = Ord('E')) Then
      Case Chr(BiosB^[I + 3]) Of
        'A' : Begin BiosRegion := 0; Exit; End;
        'E' : Begin BiosRegion := 1; Exit; End;
        'I' : Begin BiosRegion := 2; Exit; End;
      End;
End;

Function RegionName(R : LongInt) : String;
Begin
  Case R Of
    0 : RegionName := 'Am'#130'rique du Nord';
    1 : RegionName := 'Europe';
    2 : RegionName := 'Japon';
  Else
    RegionName := 'inconnue';
  End;
End;

{ applique le choix du BIOS (BiosMode, BiosFile) ; rend False si le
  fichier ne convient pas (le BIOS simule est alors pris) }
Function ApplyBios : Boolean;
Var R : LongInt;
Begin
  ApplyBios := True;
  If BiosMode = 0 Then
  Begin
    Hle := True; BiosOk := False;
    BiosMsg := 'BIOS simul'#130' (HLE) : aucun fichier n'#130'cessaire.';
    Exit;
  End;
  BiosOk := False;
  If (BiosFile <> '') And LoadBios(BiosFile) Then
  Begin
    Hle := False;
    R := BiosRegion;
    If R >= 0 Then CdRegion := R;
    BiosMsg := 'BIOS charg'#130' (512 Ko), r'#130'gion : ' + RegionName(R) + '.';
  End
  Else
  Begin
    Hle := True; BiosOk := False;
    BiosMsg := 'Fichier illisible ou pas de 512 Ko : BIOS simul'#130'.';
    ApplyBios := False;
  End;
End;

Function BiosDialog(Var Path : String; Var Mode : LongInt) : LongInt;
Var W, H, R : LongInt;
Begin
  BiosDialog := ID_CANCEL;
  W := 480; H := 236;
  If Not DlgOpen(DK_BIOS, 'BIOS', W, H) Then Exit;
  Dummy := GroupBox('BIOS de la console', 8, 76, W - 16, H - 82);
  BdHle := Btn('BIOS ~simul'#130' (HLE, '#130'crit en Pascal)', BS_RADIOBUTTON, 20, H - 44, W - 40, 20, ID_BHLE);
  BdFile := Btn('BIOS de ~la console (fichier de 512 Ko)', BS_RADIOBUTTON, 20, H - 68, W - 40, 20,
                ID_BFILE);
  SetCheck(BdHle, Mode = 0); SetCheck(BdFile, Mode = 1);
  Dummy := Lbl('Fichier :', 36, H - 98, 70, 20, 0);
  DlgEf := Entry(Path, 106, H - 98, W - 230, 20, ID_BEF);
  Dummy := Btn('~Parcourir...', BS_PUSHBUTTON, W - 118, H - 102, 100, 26, ID_BBROWSE);
  Dummy := Lbl(BiosMsg, 20, H - 128, W - 40, 20, 0);
  Dummy := Lbl('Aucun BIOS de Sony n''est fourni avec OS2-Zero.', 20, H - 150, W - 40, 20, 0);
  Dummy := Lbl('Un changement de BIOS r'#130'initialise la console.', 12, 46, W - 24, 20, 0);
  OkCancel;
  R := DlgRun(BdHle);
  Path := Trim(CtlText(DlgEf));
  If IsChecked(BdFile) Then Mode := 1 Else Mode := 0;
  BiosDialog := R;
  DlgClose;
End;

Procedure BiosCommand(Id : LongInt);
Begin
  Case Id Of
    ID_OK : DlgEnd := ID_OK;
    ID_CANCEL : DlgEnd := ID_CANCEL;
    ID_BBROWSE : DlgEnd := ID_BBROWSE;
  End;
End;

Procedure BiosControl(Mp1 : LongInt);
Begin
  If Hi16(Mp1) <> BN_CLICKED Then Exit;
  If Lo16(Mp1) = ID_BHLE Then Begin SetCheck(BdHle, True); SetCheck(BdFile, False); End;
  If Lo16(Mp1) = ID_BFILE Then Begin SetCheck(BdHle, False); SetCheck(BdFile, True); End;
End;

{ ------------------------------------------------------------- Son }

Procedure SoundDialog;
Var W, H, K, Hs, Hv, Hr, Hc : LongInt;
Begin
  W := 480; H := 232;
  If Not DlgOpen(DK_SOUND, 'Son', W, H) Then Exit;
  Hs := Btn('~Activer le son', BS_AUTOCHECKBOX, 16, H - 36, 220, 20, ID_SNDON);
  SetCheck(Hs, SndOn);
  Dummy := Lbl('Volume :', 16, H - 68, 80, 20, 0);
  Hv := Ctl(WC_COMBOBOX, 0, WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, 100, H - 70, 120, 22, ID_VOL);
  For K := 0 To 10 Do Dummy := WinSendMsg(Hv, LM_INSERTITEM, -1, Z(IStr(K * 10) + ' %'));
  Dummy := WinSendMsg(Hv, LM_SELECTITEM, MinL(10, MaxL(0, (SndVol + 5) Div 10)), 1);
  Dummy := GroupBox('Processeur de son (SPU)', 8, 72, W - 16, H - 152);
  Hr := Btn('~R'#130'verb'#130'ration', BS_AUTOCHECKBOX, 20, H - 122, W - 40, 20, ID_REV);
  SetCheck(Hr, RevOn);
  Hc := Btn('Son du ~CD (pistes audio, XA-ADPCM)', BS_AUTOCHECKBOX, 20, H - 146, W - 40, 20, ID_CDA);
  SetCheck(Hc, CdAudOn);
  If Length(SndCard) > 48 Then Dummy := Lbl('Carte : ' + Copy(SndCard, 1, 46) + '...', 12, 42, W - 24, 20, 0)
  Else Dummy := Lbl('Carte : ' + SndCard, 12, 42, W - 24, 20, 0);
  OkCancel;
  If DlgRun(Hs) = ID_OK Then
  Begin
    SndOn := IsChecked(Hs);
    K := WinSendMsg(Hv, LM_QUERYSELECTION, -1, 0);
    If (K >= 0) And (K <= 10) Then SndVol := K * 10;
    RevOn := IsChecked(Hr); CdAudOn := IsChecked(Hc);
    SpuRevOff := Not RevOn; SpuCdOff := Not CdAudOn;
    PrfPut('SOUND', IStr(Ord(SndOn)));
    PrfPut('VOLUME', IStr(SndVol));
    PrfPut('REVERB', IStr(Ord(RevOn)));
    PrfPut('CDAUDIO', IStr(Ord(CdAudOn)));
  End;
  DlgClose;
End;

{ ------------------------------------------------------- A propos }

Procedure AboutDialog;
Var W, H : LongInt;
Begin
  W := 584; H := 236;
  If Not DlgOpen(DK_ABOUT, 'A propos de l'''#130'mulateur PS1', W, H) Then Exit;
  Dummy := Lbl(AppName + ' pour OS2-Zero', 170, H - 34, W - 180, 20, 0);
  Dummy := Lbl('Presentation Manager, '#130'crit en Pascal (OS2PC)', 170, H - 56, W - 180, 20, 0);
  Dummy := Lbl('R3000A, GTE, GPU, SPU, MDEC, CD-ROM, DMA', 170, H - 84, W - 180, 20, 0);
  Dummy := Lbl('BIOS simul'#130' (HLE) ou BIOS de l''utilisateur', 170, H - 104, W - 180, 20, 0);
  Dummy := Lbl('Images .CUE/.BIN/.ISO, EXE PS-X, cartes .MCR', 170, H - 124, W - 180, 20, 0);
  Dummy := Lbl('Copyright (C) 2026 Gladir.com', 170, H - 152, W - 180, 20, 0);
  Dummy := Lbl('PlayStation est une marque de Sony ; ce programme n''est pas de Sony.', 12, 46, W - 24, 20, 0);
  Dummy := Btn('OK', BS_PUSHBUTTON Or BS_DEFAULT, (W - 96) Div 2, 8, 96, 26, ID_OK);
  Dummy := DlgRun(0);
  DlgClose;
End;

{ -------------------------------------- fenetre de toutes les boites }

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_TIMER : If DlgKind = DK_KEYS Then KeysTimer;
    WM_CONTROL :
      If DlgKind = DK_FILE Then FileControl(Mp1)
      Else If DlgKind = DK_KEYS Then KeysControl(Mp1)
      Else If DlgKind = DK_BIOS Then BiosControl(Mp1);
    WM_COMMAND :
      Begin
        If DlgKind = DK_KEYS Then KeysCommand(Lo16(Mp1))
        Else If DlgKind = DK_CARDS Then CardsCommand(Lo16(Mp1))
        Else If DlgKind = DK_BIOS Then BiosCommand(Lo16(Mp1))
        Else If (DlgKind = DK_FILE) And (Lo16(Mp1) = ID_OK) Then
        Begin
          If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
        End
        Else If Lo16(Mp1) = ID_OK Then DlgEnd := ID_OK
        Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
      End;
    WM_CHAR :
      Begin
        If (DlgKind = DK_KEYS) And KeysChar(H, Msg, Mp1, Mp2) Then
        Begin
          DlgProc := 1;
          Exit;
        End;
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

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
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

Function RecentText(I : LongInt) : String;
Begin
  RecentText := '~' + IStr(I + 1) + ' ' + BaseName(Recent[I]);
End;

Procedure BuildMenu;
Var H0, H1, H2, K : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOpenCd, '~Ouvrir une image CD...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, idOpenExe, 'Ouvrir un ~EXE PS-X...' + Chr(9) + 'Ctrl+E');
  MItem(MIS_TEXT, 0, idDrive, '~Lecteur de CD-ROM');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idRecentM, 'Fichiers ~r'#130'cents');
  H2 := MenuOpen;
  If NRecent = 0 Then MItem(MIS_TEXT, MIA_DISABLED, idRecentNone, '(aucun)')
  Else
    For K := 0 To NRecent - 1 Do MItem(MIS_TEXT, 0, idRecent0 + K, RecentText(K));
  MenuClose(H2, MaxL(1, NRecent));
  MItem(MIS_TEXT, 0, idInfo, '~Informations...');
  MItem(MIS_TEXT, 0, idCloseDisc, '~Fermer');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'F3');
  MenuClose(H1, 8);
  { Emulation }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEmu, #144'~mulation');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idReset, '~R'#130'initialiser' + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, idPause, '~Pause' + Chr(9) + 'Pause');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSave, '~Sauvegarde rapide' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, idLoad, '~Chargement rapide' + Chr(9) + 'F7');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSlotM, '~Emplacement' + Chr(9) + 'F6');
  H2 := MenuOpen;
  For K := 0 To 9 Do MItem(MIS_TEXT, 0, idSlot0 + K, 'Emplacement ~' + IStr(K));
  MenuClose(H2, 10);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpeedM, '~Vitesse');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idSpd0, '~50 %');
  MItem(MIS_TEXT, 0, idSpd0 + 1, '~Normale (100 %)');
  MItem(MIS_TEXT, 0, idSpd0 + 2, '~200 %');
  MItem(MIS_TEXT, 0, idSpd0 + 3, '~Maximale');
  MenuClose(H2, 4);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idRegionM, 'R'#130'~gion');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idReg0, '~Automatique (selon le disque)');
  MItem(MIS_TEXT, 0, idReg0 + 1, '~NTSC (60 Hz)');
  MItem(MIS_TEXT, 0, idReg0 + 2, '~PAL (50 Hz)');
  MenuClose(H2, 3);
  MenuClose(H1, 9);
  { Options }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idPads, '~Manettes et clavier...');
  MItem(MIS_TEXT, 0, idCards, '~Cartes m'#130'moire...');
  MItem(MIS_TEXT, 0, idBios, '~BIOS...');
  MItem(MIS_TEXT, 0, idSound, '~Son...');
  MItem(MIS_TEXT, 0, idSoundOn, 'Son ~activ'#130 + Chr(9) + 'Ctrl+S');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idViewM, '~Affichage');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idZoom0, 'x ~1 (320 x 240)');
  MItem(MIS_TEXT, 0, idZoom0 + 1, 'x 1~,5 (480 x 360)');
  MItem(MIS_TEXT, 0, idZoom0 + 2, 'x ~2 (640 x 480)');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idFull, '~Plein '#130'cran' + Chr(9) + 'Alt+Entr'#130'e');
  MItem(MIS_TEXT, 0, idSmooth, '~Lissage');
  MItem(MIS_TEXT, 0, idFps, 'Afficher les ~images par seconde');
  MenuClose(H2, 7);
  MenuClose(H1, 7);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  MItem(MIS_TEXT, 0, idKeysHelp, '~Touches');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de l'''#130'mulateur PS1...');
  MenuClose(H1, 4);
  MenuClose(H0, 4);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure RecentMenu;
Var K, Sub : LongInt; Mi : Array[0..3] Of LongInt;
Begin
  If MenuHw = 0 Then Exit;
  FillChar(Mi, SizeOf(Mi), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, idRecentM Or $10000, LongInt(@Mi)) = 0 Then Exit;
  Sub := Mi[2];
  If Sub = 0 Then Exit;
  Dummy := WinSendMsg(MenuHw, MM_DELETEITEM, idRecentNone Or $10000, 0);
  For K := 0 To MaxRecent - 1 Do Dummy := WinSendMsg(MenuHw, MM_DELETEITEM, (idRecent0 + K) Or $10000, 0);
  If NRecent = 0 Then
  Begin
    WrW(LongInt(@Mi), $FFFF); WrW(LongInt(@Mi) + 2, MIS_TEXT); WrW(LongInt(@Mi) + 4, MIA_DISABLED);
    WrW(LongInt(@Mi) + 6, idRecentNone); Mi[2] := 0; Mi[3] := 0;
    Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z('(aucun)'));
  End;
  For K := 0 To NRecent - 1 Do
  Begin
    WrW(LongInt(@Mi), $FFFF); WrW(LongInt(@Mi) + 2, MIS_TEXT); WrW(LongInt(@Mi) + 4, 0);
    WrW(LongInt(@Mi) + 6, idRecent0 + K); Mi[2] := 0; Mi[3] := 0;
    Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@Mi), Z(RecentText(K)));
  End;
End;

Procedure RecentAdd(Path : String);
Var K, J : LongInt;
Begin
  J := -1;
  For K := 0 To NRecent - 1 Do
    If UpStr(Recent[K]) = UpStr(Path) Then J := K;
  If J < 0 Then
  Begin
    If NRecent < MaxRecent Then Inc(NRecent);
    J := NRecent - 1;
  End;
  For K := J DownTo 1 Do Recent[K] := Recent[K - 1];
  Recent[0] := Path;
  For K := 0 To MaxRecent - 1 Do
    If K < NRecent Then PrfPut('RECENT' + IStr(K), Recent[K]) Else PrfPut('RECENT' + IStr(K), '');
  RecentMenu;
End;

{ ==================================================================== }
{ Fil de l'emulation (preempte par la minuterie du noyau : KrnTaskCtl   }
{ 37). Il ne touche jamais aux fenetres ; la fenetre lit ses images     }
{ dans DispBuf et lui donne l'etat des manettes (PadBtn, PadAx).        }
{ ==================================================================== }

Function EmuThread(Arg0 : LongInt) : LongInt;
Var T0, Done, Now, Due, Spd, Num, K, I, N : LongInt; D : Int64; WantSnd : Boolean;
Begin
  Dummy := KTaskCtl(37, 1, 0, 0);
  T0 := NowMs; Done := 0;
  While Not EmuQuit Do
  Begin
    EmuIdle := False;
    If Not EmuRun Then
    Begin
      EmuIdle := True;
      If StreamOn <> 0 Then SndStop;
      EmuReset := True;
      Dummy := DosSleep(10);
      Continue;
    End;
    Spd := SpeedTab[SpeedIdx];
    WantSnd := SndOn And (Spd = 100);
    If WantSnd And (StreamOn = 0) And (FnStream <> 0) Then SndStart;
    If (Not WantSnd) And (StreamOn <> 0) Then SndStop;
    If EmuReset Or (Done >= 3600) Then
    Begin
      EmuReset := False;
      T0 := NowMs; Done := 0;
    End;
    If Spd <> 0 Then
    Begin
      Now := NowMs;
      If PalMode Then Num := 49761 Else Num := 59814;      { images par 1000 s }
      D := Int64(Now - T0) * Num * Spd Div 100000000;
      Due := D;
      If Due <= Done Then
      Begin
        SndPump;
        Dummy := DosSleep(2);
        Continue;
      End;
      { machine trop lente : on ne rattrape pas plus de 4 images }
      If Due - Done > 4 Then Done := Due - 1;
    End;
    RunFrame;
    Inc(Done);
    Inc(EmuFrames);
    If FrameReady And (FrameW > 0) And (FrameH > 0) Then
    Begin
      I := (DispSeq + 1) And 1;
      N := FrameW * FrameH;
      Move(FrameRGB^, DispBuf[I]^, N * 4);
      DispW[I] := FrameW; DispH[I] := FrameH;
      Inc(DispSeq);
    End;
    If StreamOn <> 0 Then SndFeedSpu Else SpuOutRd := SpuOutW;
    { cartes memoire ecrites toutes les 5 secondes si elles ont change }
    Inc(CardT);
    If CardT >= 300 Then
    Begin
      CardT := 0;
      For K := 0 To 1 Do
        If CardDirty[K] Then Dummy := CardSave(K, CardPath[K]);
    End;
    If CpuHalt Then EmuRun := False;
  End;
  SndStop;
  EmuIdle := True;
  EmuGone := True;
  EmuThread := 0;
End;

{ la fenetre prend la main sur l'etat de la console : le fil termine son
  image et attend }
Procedure EmuHold;
Var T : LongInt;
Begin
  Inc(HoldN);
  EmuRun := False;
  T := NowMs;
  While (Not EmuIdle) And (NowMs - T < 5000) Do Dummy := DosSleep(1);
End;

Procedure EmuRelease;
Begin
  If HoldN > 0 Then Dec(HoldN);
  EmuReset := True;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(InDlg);
  MonSet(False);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppName), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  MonSet(False);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure Osd(S : String);
Begin
  OsdMsg := S;
  OsdT := NowMs + 2500;
  StatDirty := True;
End;

Procedure SetTitle;
Var S : String;
Begin
  S := AppName;
  If Loaded Then S := S + ' - ' + BaseName(MediaFile);
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Function TempDir : String;
Var S : String;
Begin
  S := GetEnvS('TEMP');
  If S = '' Then S := GetEnvS('TMP');
  If S = '' Then S := 'C:\';
  If S[Length(S)] <> '\' Then S := S + '\';
  TempDir := S;
End;

{ dossier C:\PS1 (cartes, sauvegardes) }
Function DataDir : String;
Begin
  If Not DirExists('C:\PS1') Then Dummy := DosCreateDir(Z('C:\PS1'), 0);
  If DirExists('C:\PS1') Then DataDir := 'C:\PS1\' Else DataDir := TempDir;
End;

Procedure SaveCards;
Var K : LongInt;
Begin
  For K := 0 To 1 Do
    If CardDirty[K] Then
      If Not CardSave(K, CardPath[K]) Then
        If CardSave(K, TempDir + BaseName(CardPath[K])) Then
          Osd('Carte ' + IStr(K + 1) + ' '#130'crite dans ' + TempDir);
End;

Function StateName : String;
Begin
  StateName := DataDir + UpStr(NoExt(BaseName(MediaFile))) + '.SS' + IStr(Slot);
End;

Procedure QuickSave;
Begin
  If Not Loaded Then Exit;
  EmuHold;
  If StateIO(StateName, True) Then Osd(#144'tat ' + IStr(Slot) + ' sauvegard'#130)
  Else Osd('Sauvegarde impossible');
  EmuRelease;
End;

Procedure QuickLoad;
Begin
  If Not Loaded Then Exit;
  If Not FileExists(StateName) Then
  Begin
    Osd('Emplacement ' + IStr(Slot) + ' vide');
    Exit;
  End;
  EmuHold;
  If StateIO(StateName, False) Then Osd(#144'tat ' + IStr(Slot) + ' charg'#130)
  Else
  Begin
    Osd('Sauvegarde illisible (autre version ?)');
    PsxReset;
  End;
  HaltShown := False;
  EmuRelease;
  Redraw;
End;

{ region : automatique d'apres le nom de l'executable de SYSTEM.CNF
  (SCES, SLES... : Europe ; SCPS, SLPS, SLPM : Japon) }
Procedure DecideRegion;
Var P : String; St, R : LongInt; Pal : Boolean;
Begin
  Pal := False;
  R := -1;
  If (MediaKind <> 1) And (DiscKind <> 0) Then
    If ParseCnf(P, St) Then
    Begin
      P := UpStr(P);
      If (Pos('SCES', P) > 0) Or (Pos('SLES', P) > 0) Or (Pos('SCED', P) > 0) Or (Pos('SLED', P) > 0) Then R := 1
      Else If (Pos('SCPS', P) > 0) Or (Pos('SLPS', P) > 0) Or (Pos('SLPM', P) > 0) Or (Pos('SCPM', P) > 0) Then R := 2
      Else If (Pos('SCUS', P) > 0) Or (Pos('SLUS', P) > 0) Then R := 0;
    End;
  Case RegionSel Of
    1 : Pal := False;
    2 : Pal := True;
  Else
    Pal := R = 1;
  End;
  If Hle And (R >= 0) Then CdRegion := R;
  SetRegion(Pal);
End;

Procedure CloseMedia;
Begin
  EmuHold;
  SaveCards;
  DiscClose;
  ExeLen := 0;
  Loaded := False;
  Paused := False;
  EmuRelease;
  ShownSeq := DispSeq;
  SetTitle;
  Redraw;
End;

{ Kind : 0 image de CD, 1 EXE PS-X, 2 lecteur de CD-ROM }
Procedure OpenMedia(Path : String; Kind : LongInt);
Var Ok : Boolean; Err : String;
Begin
  EmuHold;
  SaveCards;
  Ok := False; Err := '';
  If Kind = 1 Then
  Begin
    DiscClose;
    Ok := LoadExe(Path);
    If Not Ok Then Err := 'Ce n''est pas un ex'#130'cutable PS-X (en-t'#136'te "PS-X EXE").';
  End
  Else
  Begin
    ExeLen := 0;
    If Kind = 2 Then Ok := DiscOpenReal(0) Else Ok := DiscOpenFile(Path);
    If Not Ok Then Err := DiscErr;
  End;
  If Not Ok Then
  Begin
    Loaded := False;
    EmuRelease;
    SetTitle;
    Redraw;
    Dummy := MsgBox('Impossible d''ouvrir :|' + Path + '||' + Err, MB_OK Or MB_ERROR);
    Exit;
  End;
  Loaded := True; MediaFile := Path; MediaKind := Kind;
  Dummy := ApplyBios;
  DecideRegion;
  PsxReset;
  HaltShown := False;
  Paused := False;
  ShownSeq := DispSeq;
  EmuRelease;
  If Kind <> 2 Then RecentAdd(Path);
  LastDir := DirOf(Path);
  PrfPut('LASTDIR', LastDir);
  SetTitle;
  Redraw;
End;

Procedure DoOpen(Kind : LongInt);
Var S : String;
Begin
  If Loaded And (MediaKind <> 2) Then S := DirOf(MediaFile)
  Else If (LastDir <> '') And DirExists(LastDir) Then S := LastDir
  Else If DirExists('C:\PS1') Then S := 'C:\PS1\'
  Else S := CurDir;
  Inc(InDlg);
  MonSet(False);
  If Kind = 1 Then
  Begin
    If FileDialog('Ouvrir un EXE PS-X', '*.EXE;*.PSX', S) Then Begin Dec(InDlg); OpenMedia(S, 1); End
    Else Dec(InDlg);
  End
  Else
  Begin
    If FileDialog('Ouvrir une image CD', '*.CUE;*.BIN;*.ISO;*.IMG', S) Then Begin Dec(InDlg); OpenMedia(S, 0); End
    Else Dec(InDlg);
  End;
End;

Procedure DoBios;
Var P : String; M, R : LongInt; Done : Boolean;
Begin
  P := BiosFile; M := BiosMode;
  Inc(InDlg);
  MonSet(False);
  EmuHold;
  Done := False;
  Repeat
    R := BiosDialog(P, M);
    If R = ID_BBROWSE Then
    Begin
      If P = '' Then P := DataDir;
      If FileDialog('Choisir le fichier du BIOS', '*.BIN;*.ROM', P) Then M := 1;
    End
    Else Done := True;
  Until Done;
  If R = ID_OK Then
  Begin
    BiosMode := M; BiosFile := P;
    If Not ApplyBios Then
    Begin
      Dummy := MsgBox('BIOS non charg'#130' :|' + P + '||Le fichier doit faire exactement 512 Ko (524 288 octets). ' +
                      'Le BIOS simul'#130' est utilis'#130'.', MB_OK Or MB_WARNING);
      BiosMode := 0;
    End;
    PrfPut('BIOSMODE', IStr(BiosMode));
    PrfPut('BIOS', BiosFile);
    If Loaded Then
    Begin
      DecideRegion;
      PsxReset;
      HaltShown := False;
      Osd('Console r'#130'initialis'#130'e');
    End;
  End;
  EmuRelease;
  Dec(InDlg);
End;

Procedure MediaInfo;
Var S : String;
Begin
  If Not Loaded Then
  Begin
    Dummy := MsgBox('Aucun disque ni ex'#130'cutable n''est charg'#130'.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  EmuHold;
  LClr;
  Case MediaKind Of
    0 : LAdd('Image de CD : ' + MediaFile + '|');
    1 : LAdd('Ex'#130'cutable PS-X : ' + MediaFile + ' (' + IStr(ExeLen) + ' octets)|');
  Else
    LAdd('Lecteur de CD-ROM de l''ordinateur|');
  End;
  If (MediaKind <> 1) And (DiscKind <> 0) Then
  Begin
    LAdd('Pistes : ' + IStr(TrkN) + ' ; fin du disque : secteur ' + IStr(DiscEnd) + '|');
    If ParseCnf(S, Dummy) Then LAdd('D'#130'marrage (SYSTEM.CNF) : ' + S + '|')
    Else LAdd('Pas de SYSTEM.CNF (disque audio ou pas un disque de PS1)|');
  End;
  If PalMode Then LAdd('Vid'#130'o : PAL (50 Hz)') Else LAdd('Vid'#130'o : NTSC (60 Hz)');
  LAdd(', image de ' + IStr(DispWidth) + ' x ' + IStr(DispHeight));
  If (DispMode And $10) <> 0 Then LAdd(' en 24 bits|') Else LAdd(' en 15 bits|');
  If Hle Then LAdd('BIOS : simul'#130' (HLE)|') Else LAdd('BIOS : ' + BiosFile + '|');
  LAdd('R'#130'gion du lecteur : ' + RegionName(CdRegion) + '|');
  LAdd('Images : ' + IStr(FrameNo) + ' ; PC = ' + Hx(RPc, 8));
  EmuRelease;
  Dummy := LMsgBox('Informations', MB_OK Or MB_INFORMATION);
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('L'''#130'mulateur fait tourner les programmes et les jeux de la console PlayStation (PS1) de Sony : ');
  LAdd('images de CD (.CUE avec .BIN, .BIN, .ISO), lecteur de CD-ROM, ex'#130'cutables PS-X (.EXE).||');
  LAdd('Aucun BIOS de Sony n''est fourni : le BIOS simul'#130' (HLE, '#130'crit en Pascal) d'#130'marre les ');
  LAdd('disques et les EXE. Options - BIOS permet d''utiliser le BIOS de votre console (fichier de 512 Ko).||');
  LAdd('D'#130'monstration : C:\PS1\OS2DEMO.EXE (ou OS2DEMO.ISO). Cartes m'#130'moire : C:\PS1\CARTE1.MCR et ');
  LAdd('CARTE2.MCR (128 Ko). F5 / F7 : sauvegarde et chargement rapides (F6 : emplacement).||');
  LAdd('Alt+Entr'#130'e ou un double clic : plein '#130'cran (Echap pour en sortir). La vitesse d'#130'pend ');
  LAdd('de la machine : la console est imit'#130'e instruction par instruction.');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure HelpKeys;
Var P, B : LongInt;
Begin
  LClr;
  For P := 0 To 1 Do
  Begin
    LAdd('Joueur ' + IStr(P + 1) + ' : ');
    For B := 0 To NBtn - 1 Do
    Begin
      LAdd(BtnName(B) + ' = ' + KeyName(KeyMap[P, B]));
      If B < NBtn - 1 Then LAdd(', ');
    End;
    LAdd('||');
  End;
  LAdd('Manette de jeu USB : A = Croix, B = Rond, X = Carr'#130', Y = Triangle, LB/RB = L1/R1, ');
  LAdd('g'#131'chettes = L2/R2, Affichage = Select, Menu = Start, bouton central = mode analogique.||');
  LAdd('Ctrl+O image CD, Ctrl+E EXE, Pause ou Ctrl+P pause, Ctrl+R r'#130'initialiser, Ctrl+S son, ');
  LAdd('F5 sauvegarder, F6 emplacement suivant, F7 charger, Alt+Entr'#130'e plein '#130'cran, F3 quitter.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

Procedure ApplyZoom;
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt; W, H, X, Y, Top : LongInt;
Begin
  If FullScr Then Exit;
  W := 320 * ZoomTab[Zoom] Div 2;
  H := 240 * ZoomTab[Zoom] Div 2 + StatH;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  FillChar(Swp, SizeOf(Swp), 0);
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  X := Swp[4]; Top := Swp[3] + Swp[1];
  If (Swp[1] = 0) Or (Swp[2] = 0) Then
  Begin
    X := (ScrW - W) Div 2; Top := ScrH - (ScrH - H) Div 2;
  End;
  If X + W > ScrW Then X := ScrW - W;
  If X < 0 Then X := 0;
  Y := Top - H;
  If Y < 0 Then Y := 0;
  If Y + H > ScrH Then Y := MaxL(0, ScrH - H);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_RESTORE);
End;

Function ZoomFits(Z0 : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 320 * ZoomTab[Z0] Div 2;
  Rc[3] := 240 * ZoomTab[Z0] Div 2 + StatH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  ZoomFits := (Rc[2] - Rc[0] <= ScrW) And (Rc[3] - Rc[1] <= ScrH);
End;

Procedure SetFull(On : Boolean);
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If On = FullScr Then Exit;
  If On Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
    SavX := Swp[4]; SavY := Swp[3]; SavW := Swp[2]; SavH := Swp[1];
    FullScr := True;
    Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
    Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
    Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Rc[2] - Rc[0], Rc[3] - Rc[1],
                             SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_RESTORE);
  End
  Else
  Begin
    FullScr := False;
    If (SavW > 0) And (SavH > 0) Then
      Dummy := WinSetWindowPos(Frame, HWND_TOP, SavX, SavY, SavW, SavH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW)
    Else ApplyZoom;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Redraw;
End;

Procedure SetPause(P : Boolean);
Begin
  If Not Loaded Then P := False;
  Paused := P;
  StatDirty := True;
End;

Procedure ToggleSound;
Begin
  SndOn := Not SndOn;
  PrfPut('SOUND', IStr(Ord(SndOn)));
  If SndOn Then Osd('Son activ'#130) Else Osd('Son coup'#130);
End;

Procedure NextSlot;
Begin
  Slot := (Slot + 1) Mod 10;
  PrfPut('SLOT', IStr(Slot));
  Osd('Emplacement ' + IStr(Slot));
End;

Procedure DoReset;
Begin
  If Not Loaded Then Exit;
  EmuHold;
  SaveCards;
  Dummy := ApplyBios;
  DecideRegion;
  PsxReset;
  HaltShown := False;
  Paused := False;
  EmuRelease;
  Osd('R'#130'initialis'#130'e');
End;

Procedure Dialog(Id : LongInt);
Begin
  Inc(InDlg);
  MonSet(False);
  EmuHold;
  Case Id Of
    idPads : KeysDialog;
    idCards : CardsDialog;
    idSound : SoundDialog;
    idAbout : AboutDialog;
  End;
  EmuRelease;
  Dec(InDlg);
End;

Procedure Command(Id : LongInt);
Begin
  MenuOn := False;
  Case Id Of
    idOpenCd : DoOpen(0);
    idOpenExe : DoOpen(1);
    idDrive :
      Begin
        If RealCount <= 0 Then
          Dummy := MsgBox('Aucun lecteur de CD-ROM n''a '#130't'#130' trouv'#130'.', MB_OK Or MB_INFORMATION)
        Else OpenMedia('Lecteur de CD-ROM', 2);
      End;
    idInfo : MediaInfo;
    idCloseDisc : CloseMedia;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idPause : SetPause(Not Paused);
    idReset : DoReset;
    idSave : QuickSave;
    idLoad : QuickLoad;
    idFull : SetFull(Not FullScr);
    idSmooth : Begin Smooth := Not Smooth; PrfPut('SMOOTH', IStr(Ord(Smooth))); Redraw; End;
    idFps : Begin ShowFps := Not ShowFps; PrfPut('FPS', IStr(Ord(ShowFps))); StatDirty := True; Redraw; End;
    idPads, idCards, idSound, idAbout : Dialog(Id);
    idBios : DoBios;
    idSoundOn : ToggleSound;
    idUsage : HelpUsage;
    idKeysHelp : HelpKeys;
  Else
    If (Id >= idRecent0) And (Id < idRecent0 + NRecent) Then
    Begin
      If (UpStr(ExtOf(Recent[Id - idRecent0])) = 'EXE') Or (UpStr(ExtOf(Recent[Id - idRecent0])) = 'PSX') Then
        OpenMedia(Recent[Id - idRecent0], 1)
      Else OpenMedia(Recent[Id - idRecent0], 0);
    End
    Else If (Id >= idSpd0) And (Id <= idSpd0 + 3) Then
    Begin
      SpeedIdx := Id - idSpd0;
      PrfPut('SPEED', IStr(SpeedIdx));
      EmuReset := True;
    End
    Else If (Id >= idReg0) And (Id <= idReg0 + 2) Then
    Begin
      RegionSel := Id - idReg0;
      PrfPut('REGION', IStr(RegionSel));
      If Loaded Then DoReset;
    End
    Else If (Id >= idSlot0) And (Id <= idSlot0 + 9) Then
    Begin
      Slot := Id - idSlot0;
      PrfPut('SLOT', IStr(Slot));
    End
    Else If (Id >= idZoom0) And (Id <= idZoom0 + 2) Then
    Begin
      Zoom := Id - idZoom0;
      PrfPut('ZOOM', IStr(Zoom));
      If FullScr Then SetFull(False);
      ApplyZoom;
    End;
  End;
  StatDirty := True;
End;

Procedure InitMenu;
Var K : LongInt;
Begin
  MenuAttr(idInfo, MIA_DISABLED, Not Loaded);
  MenuAttr(idCloseDisc, MIA_DISABLED, Not Loaded);
  MenuAttr(idPause, MIA_DISABLED, Not Loaded);
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idReset, MIA_DISABLED, Not Loaded);
  MenuAttr(idSave, MIA_DISABLED, Not Loaded);
  MenuAttr(idLoad, MIA_DISABLED, Not Loaded);
  For K := 0 To 3 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedIdx);
  For K := 0 To 2 Do MenuAttr(idReg0 + K, MIA_CHECKED, K = RegionSel);
  For K := 0 To 9 Do MenuAttr(idSlot0 + K, MIA_CHECKED, K = Slot);
  For K := 0 To 2 Do
  Begin
    MenuAttr(idZoom0 + K, MIA_CHECKED, (K = Zoom) And Not FullScr);
    MenuAttr(idZoom0 + K, MIA_DISABLED, Not ZoomFits(K));
  End;
  MenuAttr(idFull, MIA_CHECKED, FullScr);
  MenuAttr(idSmooth, MIA_CHECKED, Smooth);
  MenuAttr(idFps, MIA_CHECKED, ShowFps);
  MenuAttr(idSoundOn, MIA_CHECKED, SndOn);
  MenuAttr(idSoundOn, MIA_DISABLED, FnStream = 0);
End;

{ ==================================================================== }
{ Fenetre principale (minuterie de 10 ms)                               }
{ ==================================================================== }

Procedure SetStat(I : LongInt; S : String);
Begin
  If StatTxt[I] <> S Then
  Begin
    StatTxt[I] := S;
    StatDirty := True;
  End;
End;

Function CdText : String;
Begin
  If DiscKind = 0 Then CdText := ''
  Else If (CdStat And $80) <> 0 Then CdText := 'CD audio'
  Else If (CdStat And $40) <> 0 Then CdText := 'CD en recherche'
  Else If (CdStat And $20) <> 0 Then CdText := 'CD en lecture'
  Else If (CdStat And 2) <> 0 Then CdText := 'CD pr'#136't'
  Else CdText := 'CD arr'#136't'#130;
End;

Procedure UpdateStatus;
Var S : String;
Begin
  If Not Loaded Then S := 'Aucun disque'
  Else If CpuHalt Then S := 'Arr'#136't'
  Else If Paused Then S := 'En pause'
  Else S := 'En marche';
  SetStat(0, S);
  If (OsdMsg <> '') And (NowMs < OsdT) Then S := OsdMsg
  Else
  Begin
    OsdMsg := '';
    If Loaded Then
    Begin
      S := BaseName(MediaFile);
      If CdText <> '' Then S := S + ', ' + CdText;
    End
    Else S := 'Ctrl+O : image CD';
  End;
  SetStat(1, S);
  If Loaded And (ShowFps Or (SpeedIdx <> 1)) Then S := IStr(FpsVal) + ' im/s'
  Else If StreamOn <> 0 Then S := 'Son'
  Else S := 'Muet';
  SetStat(2, S);
  If PalMode Then S := 'PAL' Else S := 'NTSC';
  If Hle Then S := S + ', HLE' Else S := S + ', BIOS';
  If PadConn[0] Then S := S + ', USB';
  SetStat(3, S);
End;

Procedure ShowFrame(Hps : LongInt);
Var I : LongInt;
Begin
  I := ShownSeq And 1;
  If (DispW[I] <> SrcW) Or (DispH[I] <> SrcH) Then
  Begin
    SrcW := DispW[I]; SrcH := DispH[I];
    Layout;
  End;
  RenderOut(DispBuf[I]);
  Blit(Hps);
  DrawOsd(Hps);
End;

Procedure Tick;
Var Now, Hps, Seq : LongInt; Go : Boolean;
Begin
  Now := NowMs;
  Go := Loaded And Not Paused And Not MenuOn And (InDlg = 0) And (DlgFr = 0) And (HoldN = 0) And Not CpuHalt;
  MonSet(Go And (WinQueryActiveWindow(HWND_DESKTOP) = Frame));
  If MonOn Then MonPoll(False);
  PadPoll;
  UpdateInput;
  EmuRun := Go;
  If Now - FpsT >= 1000 Then
  Begin
    FpsVal := ((EmuFrames - FpsN) * 1000 + (Now - FpsT) Div 2) Div (Now - FpsT);
    FpsN := EmuFrames; FpsT := Now;
    StatDirty := StatDirty Or ShowFps Or (SpeedIdx <> 1);
  End;
  UpdateStatus;
  Seq := DispSeq;
  If Loaded And (Seq <> ShownSeq) Then
  Begin
    ShownSeq := Seq;
    Hps := WinGetPS(Client);
    ShowFrame(Hps);
    If StatDirty Then DrawStatus(Hps);
    Dummy := WinReleasePS(Hps);
  End
  Else If StatDirty And Not FullScr Then
  Begin
    Hps := WinGetPS(Client);
    DrawStatus(Hps);
    Dummy := WinReleasePS(Hps);
  End;
  If CpuHalt And Loaded And Not HaltShown Then
  Begin
    HaltShown := True;
    If Hle And (Pos('SYSTEM.CNF', HaltMsg) = 0) Then
      Dummy := MsgBox('La console s''est arr'#136't'#130'e :|' + HaltMsg + '||Le BIOS simul'#130' ne sait pas tout faire ; ' +
                      'essayez avec le BIOS de la console (Options - BIOS).', MB_OK Or MB_WARNING)
    Else Dummy := MsgBox('La console s''est arr'#136't'#130'e :|' + HaltMsg, MB_OK Or MB_WARNING);
  End;
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawBorders(Hps);
  If Loaded And (DispSeq > 0) And (DispW[ShownSeq And 1] > 0) Then ShowFrame(Hps)
  Else DrawIdle(Hps);
  StatDirty := True;
  DrawStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

Function DoKey(Fl, Ch, Vk, Sc : LongInt) : Boolean;
Var C : LongInt;
Begin
  DoKey := True;
  C := Ch;
  If (C >= 1) And (C <= 26) Then C := C + 96;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then C := C + 32;
  If ((Fl And KC_ALT) <> 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    SetFull(Not FullScr)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('o')) Then DoOpen(0)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('e')) Then DoOpen(1)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('p')) Then SetPause(Not Paused)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('r')) Then DoReset
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('s')) Then ToggleSound
  Else If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_PAUSE Then SetPause(Not Paused)
    Else If (Vk = VK_ESC) And FullScr Then SetFull(False)
    Else If Vk = VK_F1 + 2 Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0)
    Else If Vk = VK_F1 + 4 Then QuickSave
    Else If Vk = VK_F1 + 5 Then NextSlot
    Else If Vk = VK_F1 + 6 Then QuickLoad
    Else If Vk = VK_F1 + 10 Then SetFull(Not FullScr)
    Else DoKey := False;
  End
  Else DoKey := False;
End;

Procedure Shutdown;
Var Swp : Array[0..8] Of LongInt; T : LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, TimerId);
  EmuRun := False;
  EmuQuit := True;
  T := NowMs;
  While (EmuTid <> 0) And Not EmuGone And (NowMs - T < 3000) Do Dummy := DosSleep(5);
  MonSet(False);
  SndStop;
  SaveCards;
  PadClose;
  If Not FullScr Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    If WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0 Then
      If (Swp[0] And (SWP_MINIMIZE Or SWP_MAXIMIZE)) = 0 Then
        PrfPut('POS', IStr(Swp[4]) + ' ' + IStr(Swp[3] + Swp[1]));
  End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Sc : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CliW := MaxL(1, Rc[2]); CliH := MaxL(1, Rc[3]);
        Layout;
        Redraw;
      End;
    WM_TIMER : If Lo16(Mp1) = TimerId Then Tick;
    WM_BUTTON1DOWN :
      Begin
        MenuOn := False;
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ClientProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        SetFull(Not FullScr);
        ClientProc := 1;
      End;
    WM_CHAR :
      Begin
        MenuOn := False;
        Fl := Lo16(Mp1);
        If (Fl And KC_KEYUP) = 0 Then
        Begin
          Sc := (Mp1 Shr 24) And 255;
          If Not DoKey(Fl, Lo16(Mp2) And 255, Hi16(Mp2), Sc) Then
          Begin
            If (Fl And KC_ALT) <> 0 Then
            Begin
              ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
              Exit;
            End;
            If Not MonOn Then KeyTyped(Sc);
          End;
        End;
        ClientProc := 1;
      End;
    WM_INITMENU :
      Begin
        MenuOn := True;
        EmuRun := False;
        MonSet(False);
        InitMenu;
      End;
    WM_MENUEND : MenuOn := False;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE :
      Begin
        Shutdown;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Mode /TEST : essais sur COM1 (et dans un journal), sans fenetre       }
{ ==================================================================== }

Const
  TriCrc = LongInt($B4B38F8C);         { signature de la VRAM de l'essai gpu/triangle (banc Free Pascal) }

Procedure TestRun(Path : String; Frames : LongInt);
Var I, T, Peak, V, Crc1, Crc2, Kind : LongInt; Ext, St : String; Ok : Boolean;
Begin
  Ext := UpStr(ExtOf(Path));
  If (Ext = 'EXE') Or (Ext = 'PSX') Then Kind := 1 Else Kind := 0;
  ExeLen := 0;
  DiscClose;
  If Kind = 1 Then Ok := LoadExe(Path) Else Ok := DiscOpenFile(Path);
  If Not Ok Then
  Begin
    If Kind = 1 Then Log(BaseName(Path) + ' : pas un EXE PS-X') Else Log(BaseName(Path) + ' : ' + DiscErr);
    Exit;
  End;
  MediaKind := Kind; Hle := True; BiosOk := False; RegionSel := 0;
  DecideRegion;
  PsxReset;
  Peak := 0;
  T := NowMs;
  For I := 1 To Frames Do
  Begin
    { manette simulee : droite puis Croix, Rond une fois }
    If (I Mod 240) < 120 Then PadBtn[0] := 1 Shl PB_RIGHT Else PadBtn[0] := 0;
    If (I > 300) And (I < 306) Then PadBtn[0] := 1 Shl PB_CIRCLE;
    RunFrame;
    While SpuOutRd <> SpuOutW Do
    Begin
      V := Abs(SpuOutL[SpuOutRd]);
      If V > Peak Then Peak := V;
      SpuOutRd := (SpuOutRd + 1) And (SpuOutSize - 1);
    End;
    If CpuHalt Then Break;
  End;
  T := NowMs - T;
  If T < 1 Then T := 1;
  Log(BaseName(Path) + ' : ' + IStr(FrameNo) + ' images en ' + IStr(T) + ' ms (' + IStr(FrameNo * 1000 Div T) +
      ' im/s), image ' + IStr(FrameW) + 'x' + IStr(FrameH) + ' ' + Hx(FrameCrc, 8) + ', VRAM ' + Hx(VramCrc, 8) +
      ', son ' + IStr(Peak) + ', PC=' + Hx(RPc, 8));
  If CpuHalt Then
  Begin
    Log('  ARRET : ' + HaltMsg);
    Exit;
  End;
  { sauvegarde d'etat : l'etat recharge doit donner la meme suite }
  St := TempDir + 'PS1TEST.SS0';
  If Not StateIO(St, True) Then
  Begin
    Log('  etat : ecriture impossible (' + St + ')');
    Exit;
  End;
  For I := 1 To 30 Do RunFrame;
  Crc1 := FrameCrc;
  If Not StateIO(St, False) Then Log('  etat : lecture impossible');
  For I := 1 To 30 Do RunFrame;
  Crc2 := FrameCrc;
  If Crc1 = Crc2 Then Log('  etat : rechargement identique (' + Hx(Crc1, 8) + ')')
  Else Log('  etat : DIFFERENT apres rechargement');
End;

Procedure TestMain(A1, A2 : String);
Var F : File; M : Array[0..3] Of Byte; Got, C : LongInt;
Begin
  JrnOn := False;
  If A2 <> '' Then
  Begin
    Assign(Jrn, A2);
    Rewrite(Jrn);
    JrnOn := IOResult = 0;
  End;
  TtyLog := True;
  Log('PS1 /TEST : emulateur PS1 d''OS2-Zero');
  { GPU : essai gpu/triangle de ps1-tests (VRAM comparee au banc d'essai) }
  GpuTriangleTest;
  C := VramCrc;
  If C = TriCrc Then Log('GPU (gpu/triangle) : VRAM ' + Hx(C, 8) + ' REUSSI')
  Else Log('GPU (gpu/triangle) : VRAM ' + Hx(C, 8) + ' ECHEC (attendu ' + Hx(TriCrc, 8) + ')');
  If A1 = '' Then
  Begin
    If FileExists('C:\PS1\OS2DEMO.EXE') Then TestRun('C:\PS1\OS2DEMO.EXE', 600);
    If FileExists('C:\PS1\OS2DEMO.ISO') Then TestRun('C:\PS1\OS2DEMO.ISO', 600);
  End
  Else
  Begin
    { GTETEST.BIN : vecteurs d'essai du GTE }
    FillChar(M, 4, 0);
    FileMode := 0;
    Assign(F, A1);
    Reset(F, 1);
    If IOResult = 0 Then
    Begin
      Got := 0;
      BlockRead(F, M, 4, Got);
      Close(F);
    End;
    If (M[0] = Ord('G')) And (M[1] = Ord('T')) And (M[2] = Ord('E')) And (M[3] = Ord('T')) Then
      Dummy := GteTestFile(A1)
    Else TestRun(A1, 600);
  End;
  Log('PS1 /TEST : fin');
  If JrnOn Then
  Begin
    Close(Jrn);
    JrnOn := False;
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, I, X, Y, Hdc, P, B : LongInt;
  CmdArg, A1, A2, S : String;
  OptTest, OptHelp, MemOk : Boolean;

BEGIN
  MemOk := PsxInit;
  DispBuf[0] := BigMem(640 * 576 * 4); DispBuf[1] := BigMem(640 * 576 * 4);
  If (DispBuf[0] = Nil) Or (DispBuf[1] = Nil) Then MemOk := False;
  CmdArg := ''; A1 := ''; A2 := ''; OptTest := False; OptHelp := False;
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    If UpStr(S) = '/TEST' Then OptTest := True
    Else If (S = '/?') Or (S = '-?') Or (UpStr(S) = '/H') Then OptHelp := True
    Else If OptTest Then
    Begin
      If A1 = '' Then A1 := FullName(S) Else A2 := FullName(S);
    End
    Else
    Begin
      If CmdArg <> '' Then CmdArg := CmdArg + ' ';
      CmdArg := CmdArg + S;
    End;
  End;
  TestMode := OptTest;
  JrnOn := False;
  For P := 0 To 1 Do For B := 0 To 3 Do PadAx[P, B] := 128;
  If OptTest Then
  Begin
    If Not MemOk Then Log('PS1 /TEST : memoire insuffisante')
    Else TestMain(A1, A2);
    Halt(0);
  End;
  If (Length(CmdArg) >= 2) And (CmdArg[1] = '"') And (CmdArg[Length(CmdArg)] = '"') Then
    CmdArg := Copy(CmdArg, 2, Length(CmdArg) - 2);
  CmdArg := FullName(CmdArg);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; Client := 0; DlgFr := 0; MenuHw := 0;
  If OptHelp Then
  Begin
    LClr;
    LAdd('Syntaxe : PS1 [image.cue | image.bin | image.iso | programme.exe]||');
    LAdd('PS1 /TEST [fichier [journal]] : essais sur COM1 (GPU, d'#130'monstration de C:\PS1, ');
    LAdd('ou le fichier donn'#130' : image, EXE PS-X ou GTETEST.BIN)|');
    LAdd('PS1 /? : cette aide');
    Dummy := WinMessageBox(HWND_DESKTOP, 0, LongInt(@LBuf), Z2(AppName), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Halt(0);
  End;
  If Not MemOk Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, 0, Z('M'#130'moire insuffisante.'), Z2(AppName), 0, MB_OK Or MB_ERROR);
    Halt(1);
  End;
  { reglages }
  NRecent := 0;
  For I := 0 To MaxRecent - 1 Do
  Begin
    S := PrfGet('RECENT' + IStr(I));
    If S <> '' Then
    Begin
      Recent[NRecent] := S;
      Inc(NRecent);
    End;
  End;
  Zoom := MinL(2, MaxL(0, PrfInt('ZOOM', 1)));
  SpeedIdx := MinL(3, MaxL(0, PrfInt('SPEED', 1)));
  Slot := MinL(9, MaxL(0, PrfInt('SLOT', 0)));
  RegionSel := MinL(2, MaxL(0, PrfInt('REGION', 0)));
  ShowFps := PrfInt('FPS', 1) <> 0;
  Smooth := PrfInt('SMOOTH', 0) <> 0;
  SndOn := PrfInt('SOUND', 1) <> 0;
  SndVol := MinL(100, MaxL(0, PrfInt('VOLUME', 80)));
  RevOn := PrfInt('REVERB', 1) <> 0;
  CdAudOn := PrfInt('CDAUDIO', 1) <> 0;
  SpuRevOff := Not RevOn; SpuCdOff := Not CdAudOn;
  PadUse := PrfInt('PAD', 1) <> 0;
  PadType[0] := MinL(2, MaxL(0, PrfInt('PADTYPE1', 1)));
  PadType[1] := MinL(2, MaxL(0, PrfInt('PADTYPE2', 0)));
  LastDir := PrfGet('LASTDIR');
  BiosMode := MinL(1, MaxL(0, PrfInt('BIOSMODE', 0)));
  BiosFile := PrfGet('BIOS');
  DefaultKeys(0); DefaultKeys(1);
  For P := 0 To 1 Do
  Begin
    S := PrfGet('KEYS' + IStr(P + 1)) + ' ';
    X := 0;
    While (X < NBtn) And (Pos(' ', S) > 1) Do
    Begin
      Y := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
      If (Y >= 0) And (Y < 128) Then KeyMap[P, X] := Y;
      Delete(S, 1, Pos(' ', S));
      Inc(X);
    End;
  End;
  For P := 0 To 1 Do
  Begin
    CardPath[P] := PrfGet('CARD' + IStr(P + 1));
    If CardPath[P] = '' Then CardPath[P] := DataDir + 'CARTE' + IStr(P + 1) + '.MCR';
    CardOn[P] := PrfInt('CARD' + IStr(P + 1) + 'ON', Ord(P = 0)) <> 0;
    If Not CardLoad(P, CardPath[P]) Then CardDirty[P] := False;
  End;
  If Not ApplyBios Then BiosMode := 0;
  Loaded := False; MediaFile := ''; MediaKind := 0;
  Paused := False; MenuOn := False; InDlg := 0; HaltShown := False;
  MonOn := False; MonBusy := False; KeysClear;
  StreamOn := 0; FullScr := False; SavW := 0; SavH := 0;
  OsdMsg := ''; OsdT := 0; FpsT := NowMs; FpsN := 0; FpsVal := 0; LastErr := '';
  For I := 0 To 4 Do StatTxt[I] := '';
  StatDirty := True;
  DispSeq := 0; ShownSeq := 0; DispW[0] := 0; DispW[1] := 0; DispH[0] := 0; DispH[1] := 0;
  SrcW := 320; SrcH := 240;
  EmuRun := False; EmuIdle := True; EmuQuit := False; EmuGone := False; HoldN := 0; EmuReset := True;
  EmuFrames := 0; CardT := 0;
  MdmLoad;
  PadLoad;
  Dummy := WinRegisterClass(Hab, Z('PS1EMU'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PS1DLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('PS1EMU'), Z2(AppName), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  ScrW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  ScrBpp := 4;
  Hdc := WinOpenWindowDC(Client);
  If Hdc <> 0 Then
    If DevQueryCaps(Hdc, 16, 1, LongInt(@ScrBpp)) = 0 Then ScrBpp := 4;
  If ScrBpp >= 15 Then OutMode := 0
  Else If ScrBpp = 8 Then OutMode := 1
  Else
  Begin
    OutMode := 2;
    InitDither;
  End;
  OutMax := MaxL(ScrW, 640) * MaxL(ScrH, 480) * 3 + 4 * MaxL(ScrH, 480) + 64;
  OutBuf := BigMem(OutMax);
  CliW := 480; CliH := 360 + StatH;
  Layout;
  If Not ZoomFits(Zoom) Then Zoom := 1;
  If Not ZoomFits(Zoom) Then Zoom := 0;
  S := PrfGet('POS') + ' ';
  X := -1; Y := -1;
  If Pos(' ', S) > 1 Then
  Begin
    X := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
    Delete(S, 1, Pos(' ', S));
    If Pos(' ', S) > 1 Then Y := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
  End;
  If (X >= 0) And (Y >= 100) And (X < ScrW - 64) And (Y <= ScrH) Then
    Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y - 100, 100, 100, SWP_SIZE Or SWP_MOVE)
  Else
    Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_SIZE Or SWP_MOVE);
  ApplyZoom;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  { fil de l'emulation }
  EmuTid := 0;
  If DosCreateThread(LongInt(@EmuTid), LongInt(@EmuThread), 0, 0, 4 * 1048576) <> 0 Then
  Begin
    EmuTid := 0;
    Dummy := MsgBox('Impossible de cr'#130'er le fil de l'''#130'mulation.', MB_OK Or MB_ERROR);
  End;
  If CmdArg <> '' Then
  Begin
    If (UpStr(ExtOf(CmdArg)) = 'EXE') Or (UpStr(ExtOf(CmdArg)) = 'PSX') Then OpenMedia(CmdArg, 1)
    Else OpenMedia(CmdArg, 0);
  End;
  Dummy := WinStartTimer(Hab, Client, TimerId, 10);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.

{$ELSE}

{ ==================================================================== }
{ Banc d'essai sous Linux (Free Pascal) : sans fenetre                  }
{   ps1 gte GTETEST.BIN                                                 }
{   ps1 tri vram.ppm                 (essai gpu/triangle)               }
{   ps1 run fichier images sortie    (EXE PS-X, .CUE, .BIN ou .ISO ;    }
{                                     ecrit sortie.ppm, sortie_vram.ppm }
{                                     et sortie.wav)                    }
{ ==================================================================== }

Procedure Log(S : String);
Begin
  WriteLn(S);
End;

Procedure WriteVramPpm(Name : String);
Var F : File; Y, X, P : LongInt; Row : Array[0..3071] Of Byte; H : String;
Begin
  Assign(F, Name); Rewrite(F, 1);
  H := 'P6'#10'1024 512'#10'255'#10;
  BlockWrite(F, H[1], Length(H));
  For Y := 0 To 511 Do
  Begin
    For X := 0 To 1023 Do
    Begin
      P := Vram^[Y * 1024 + X];
      Row[X * 3] := (P And 31) Shl 3;
      Row[X * 3 + 1] := ((P Shr 5) And 31) Shl 3;
      Row[X * 3 + 2] := ((P Shr 10) And 31) Shl 3;
    End;
    BlockWrite(F, Row, 3072);
  End;
  Close(F);
End;

Procedure WriteFramePpm(Name : String);
Var F : File; Y, X, P : LongInt; Row : Array[0..2047] Of Byte; H : String;
Begin
  If (FrameW <= 0) Or (FrameH <= 0) Then Exit;
  Assign(F, Name); Rewrite(F, 1);
  H := 'P6'#10 + IStr(FrameW) + ' ' + IStr(FrameH) + #10'255'#10;
  BlockWrite(F, H[1], Length(H));
  For Y := 0 To FrameH - 1 Do
  Begin
    For X := 0 To FrameW - 1 Do
    Begin
      P := FrameRGB^[Y * FrameW + X];
      Row[X * 3] := (P Shr 16) And 255;
      Row[X * 3 + 1] := (P Shr 8) And 255;
      Row[X * 3 + 2] := P And 255;
    End;
    BlockWrite(F, Row, FrameW * 3);
  End;
  Close(F);
End;

Var
  WavF : File;
  WavN : LongInt;

Procedure WavLong(V : LongInt);
Begin
  BlockWrite(WavF, V, 4);
End;

Procedure WavOpen(Name : String);
Begin
  Assign(WavF, Name); Rewrite(WavF, 1);
  BlockWrite(WavF, 'RIFF', 4); WavLong(0); BlockWrite(WavF, 'WAVEfmt ', 8);
  WavLong(16); WavLong($00020001); WavLong(44100); WavLong(44100 * 4); WavLong($00100004);
  BlockWrite(WavF, 'data', 4); WavLong(0);
  WavN := 0;
End;

Procedure WavPump;
Var S : Array[0..1] Of SmallInt;
Begin
  While SpuOutRd <> SpuOutW Do
  Begin
    S[0] := SpuOutL[SpuOutRd]; S[1] := SpuOutR[SpuOutRd];
    SpuOutRd := (SpuOutRd + 1) And (SpuOutSize - 1);
    BlockWrite(WavF, S, 4);
    Inc(WavN);
  End;
End;

Procedure WavClose;
Begin
  Seek(WavF, 4); WavLong(36 + WavN * 4);
  Seek(WavF, 40); WavLong(WavN * 4);
  Close(WavF);
End;

Var
  Mode, AName, Base, Ext : String;
  N, I, Pv, Peak : LongInt;

Begin
  If Not PsxInit Then Begin WriteLn('memoire insuffisante'); Halt(1); End;
  TtyLog := True;
  Mode := ParamStr(1);
  If Mode = 'gte' Then
  Begin
    If GteTestFile(ParamStr(2)) <> 0 Then Halt(1);
    Halt(0);
  End;
  If Mode = 'tri' Then
  Begin
    GpuTriangleTest;
    WriteVramPpm(ParamStr(2));
    WriteLn('VRAM ', Hx(VramCrc, 8));
    Halt(0);
  End;
  If Mode = 'run' Then
  Begin
    AName := ParamStr(2);
    Val(ParamStr(3), N, I);
    Base := ParamStr(4);
    If ParamStr(5) <> '' Then
    Begin
      If Not LoadBios(ParamStr(5)) Then WriteLn('BIOS illisible');
      Hle := Not BiosOk;
    End
    Else Hle := True;
    Ext := UpStr(ExtOf(AName));
    If (Ext = 'EXE') Or (Ext = 'PSX') Then
    Begin
      If Not LoadExe(AName) Then Begin WriteLn('EXE PS-X invalide'); Halt(1); End;
    End
    Else If Not DiscOpenFile(AName) Then Begin WriteLn('image de CD illisible : ', DiscErr); Halt(1); End;
    If (ParamStr(6) = 'pal') Then SetRegion(True);
    PsxReset;
    WavOpen(Base + '.wav');
    Peak := 0;
    For I := 1 To N Do
    Begin
      { manette simulee, comme PS1 /TEST }
      If (I Mod 240) < 120 Then PadBtn[0] := 1 Shl PB_RIGHT Else PadBtn[0] := 0;
      If (I > 300) And (I < 306) Then PadBtn[0] := 1 Shl PB_CIRCLE;
      RunFrame;
      While SpuOutRd <> SpuOutW Do
      Begin
        Pv := Abs(SpuOutL[SpuOutRd]);
        If Pv > Peak Then Peak := Pv;
        WavPump;
      End;
      If CpuHalt Then
      Begin
        WriteLn('ARRET image ', I, ' : ', HaltMsg);
        Break;
      End;
    End;
    WavClose;
    WriteFramePpm(Base + '.ppm');
    WriteVramPpm(Base + '_vram.ppm');
    WriteLn('images ', FrameNo, ' ; PC=', Hx(RPc, 8), ' ; image ', FrameW, 'x', FrameH,
            ' crc ', Hx(FrameCrc, 8), ' VRAM ', Hx(VramCrc, 8), ' ; son crete ', Peak);
    Halt(0);
  End;
  WriteLn('ps1 gte FICHIER | tri SORTIE.PPM | run FICHIER IMAGES BASE [BIOS] [pal]');
End.
{$ENDIF}

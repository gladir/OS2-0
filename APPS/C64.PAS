{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: C64 - emulateur C64 (Commodore 64) d'OS2-Zero, demarre sur
  une ROM maison ecrite en Pascal (APPS/C64ROM.PAS).
}

{ Compilation : OS2PC C64.PAS (produit C64.EXE)
  Essais sous Linux : fpc -Mtp -O1 C64.PAS (banc d'essai en mode texte)

  L'emulateur C64 du dossier Systeme OS2-Zero imite l'ordinateur 8 bits
  de 1982 : processeur 6510, VIC-II (video), SID (son), deux CIA 6526,
  64 Ko de memoire vive et le lecteur de disquettes 8. Il a deux objets
  sur le bureau : Fenetre C64 (fenetre de Presentation Manager, menus
  Fichier, Machine, Options et Aide comme les autres applications) et
  C64 plein ecran (C64 /FS : sa propre session, VESA 640 x 480).

  ROM maison. Par defaut, aucune ROM d'origine n'est utilisee : le
  KERNAL, le BASIC V2 et la police de caracteres sont ceux de
  C:\C64ROM.BIN, une image de 45 056 octets que OS2PC produit avec
  l'option -CC64ROM a partir de APPS/C64ROM.PAS (code 6502 natif,
  ecrit en Pascal). Le KERNAL garde la table de sauts officielle
  ($FF81-$FFF3), les vecteurs de $0314-$0333 et les variables de la
  page zero aux adresses du C64 : les programmes qui appellent CHROUT,
  GETIN, LOAD, SAVE... ou qui lisent $C5, $D3, $0277 marchent. Le BASIC
  range ses lignes a $0801 dans le format du C64 (mots-cles codes $80 a
  $CB), si bien que les programmes .PRG en BASIC s'y chargent et s'y
  listent. Le BASIC est trop gros pour les 8 Ko de $A000-$BFFF : il
  occupe quatre banques de 8 Ko, choisies par le registre $DF0E (zone
  d'extension $DE00-$DFFF, libre sur un C64 sans cartouche).
  Disposition de l'image : 0 KERNAL ($E000), 8192 BASIC banque 0
  ($A000), 16384 police (4 Ko), 20480, 28672 et 36864 BASIC banques 1
  a 3. Memoire privee de la ROM maison : $DE00-$DEFF et $DF10-$DFFF.

  Interface du disque de l'hote ($DF00-$DF0F, ROM maison seulement) :
  $DF00 commande (1 LOAD, 2 VERIFY, 3 SAVE, 4 OPEN, 5 CLOSE, 6 CHKIN,
  7 CHKOUT, 8 CLRCHN), $DF01 resultat (code d'erreur du KERNAL),
  $DF02/03 adresse (de chargement, puis de fin), $DF04/05 fin du SAVE,
  $DF06 adresse secondaire, $DF07 unite, $DF08 longueur du nom, $DF09/0A
  adresse du nom, $DF0B fichier logique, $DF0C octet lu ou ecrit, $DF0D
  etat (ST), $DF0E banque du BASIC, $DF0F signature 'Z'. Les unites 8 a
  11 sont le repertoire C:\C64 (NOM.PRG, NOM.SEQ ; LOAD"$",8 donne le
  catalogue en programme BASIC, avec les jokers * et ?), ou l'image .D64
  ouverte (lue et ecrite) ; l'unite 4 (imprimante) ecrit C:\C64\IMPRIM.TXT.
  Le canal 15 accepte S:NOM (effacer), R:NOUVEAU=ANCIEN, C:COPIE=NOM,
  N:NOM,ID, V, I, UJ et rend le message d'etat (lu une fois, puis 00, OK).

  Images .D64 en ecriture (demande 151). Le lecteur suit le DOS du 1541 :
  BAM en 18/0, repertoire en 18/1 puis entrelacement 3 sur la piste 18,
  fichiers commences sur la piste la plus proche du repertoire (17, 19,
  16, 20...) avec un entrelacement de 10 secteurs, chainage piste/secteur
  (les chaines sont celles que donne c1541 de VICE pour les memes
  fichiers) ; images de 35 pistes (174848 octets, 175531 avec les octets
  d'erreur, gardes tels quels) et de 40 pistes (196608, 197376 ; pistes 36
  a 40 dans la BAM en $C0, comme SpeedDOS). SAVE, OPEN ...,S,W / ,P,W /
  ,A (ajout) et @ (remplacement) ecrivent le fichier a sa fermeture, puis
  l'image entiere est recopiee dans le fichier de l'hote (fichier
  temporaire NOM.D6$, puis remplacement : un arret d'OS2-Zero ne laisse
  pas d'image a moitie ecrite). Erreurs du lecteur : 26 WRITE PROTECT ON
  (Fichier - Proteger la disquette, ou image sur CD-ROM), 62 FILE NOT
  FOUND, 63 FILE EXISTS, 72 DISK FULL (plus de blocs, ou 144 fichiers),
  25 WRITE ERROR, 30 a 34 SYNTAX ERROR ; comme sur le C64 elles n'arretent
  pas le programme et se lisent sur le canal 15 (la fenetre les affiche
  aussi). Fichier - Nouvelle image .D64 cree et formate une image vide.

  ROM d'origine. Fichier - Charger une autre ROM accepte une image de
  20 480 octets (BASIC, KERNAL, caracteres) ou de 16 384 (BASIC, KERNAL :
  la police de la ROM maison reste). Ces ROM ne sont pas fournies. Avec
  elles, LOAD et SAVE sur les unites 8 a 11 sont pris au vol (pieges en
  $F4A5 et $F5ED) et servis par le meme lecteur.

  Machine emulee :
  - 6510 : les 151 instructions officielles et les instructions non
    documentees (LAX, SAX, DCP, ISC, SLO, RLA, SRE, RRA, ANC, ALR, ARR,
    SBX, LAS, SHA, SHX, SHY, TAS, NOP etendus, KIL), le mode decimal,
    le nombre de cycles de chaque instruction (+1 en traversee de page,
    branchements), IRQ et NMI ; le port $00/$01 choisit la memoire
    (BASIC, KERNAL, caracteres, entrees-sorties, toute la RAM).
  - VIC-II : ligne par ligne (PAL 312 lignes de 63 cycles, NTSC 263 de
    65) ; texte, texte multicolore, couleur de fond etendue, image haute
    resolution et multicolore ; bordure (24/25 lignes, 38/40 colonnes),
    defilement fin, banques du VIC (CIA 2), police en $1000/$9000 ;
    lignes chargees (40 cycles voles) ; huit sprites (agrandis,
    multicolores, priorite, collisions $D01E/$D01F) ; interruption de
    ligne ($D012), de collisions ; image de 384 x 272 points.
  - CIA 1 : clavier (matrice 8 x 8), manettes, minuteries A et B (une
    fois ou en continu, B qui compte A), horloge TOD, IRQ. CIA 2 : banque
    du VIC, minuteries, NMI ; RESTORE donne une NMI.
  - SID : trois voix (triangle, dent de scie, impulsion, bruit,
    synchronisation, modulation en anneau), enveloppes ADSR, volume ;
    oscillateur 3 et enveloppe 3 lisibles. Le filtre n'est pas imite. Le
    son sort par MDM.DLL (flux de 44 100 Hz, comme l'emulateur NES).

  Programmes : Fichier - Ouvrir (Ctrl+O), la ligne de commande ou un
  fichier depose sur l'objet du bureau : .PRG (charge a son adresse puis
  RUN, ou SYS pour un programme en langage machine), .D64 (disquette
  placee dans le lecteur 8, puis LOAD"*",8,1 et RUN), .T64 (premier
  programme de la bande), .BAS (listing en texte tape au clavier). Les
  exemples sont dans C:\C64 (BONJOUR.PRG fait par OS2PC -CC64,
  DEMO.PRG fait par OS2PC -CC64ROM, des listings .BAS).

  Clavier : symbolique (par defaut : les caracteres du PC, Maj+lettre
  donne un caractere graphique) ou positionnel (la touche du PC a la
  place de celle du C64, par le moniteur du clavier). Echap = RUN/STOP,
  Origine = CLR/HOME, Retour arriere = DEL, Inser = INST, Page prec. =
  RESTORE, Tab = CTRL, Ctrl = touche Commodore, F1 a F8. Manette sur le
  pave numerique (port 2 ou 1). Maj+Inser tape le texte du presse-papiers.

  /TEST : sans fenetre, sur COM1 : demarre la ROM maison, verifie
  l'ecran d'accueil et READY., tape des programmes BASIC (calculs,
  chaines, tableaux, GOSUB), lance C:\C64\BONJOUR.PRG (ou le programme
  donne), puis SAVE, LOAD"$",8 et LOAD sur le lecteur 8.

  Sous Linux (Free Pascal), le meme source donne un banc d'essai en mode
  texte : c64 -rom c64rom.bin -n images -type texte -cr -prg fichier
  -ppm image.ppm -wav son.raw (ecran du C64 affiche en ASCII). }

Program C64;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
Uses Dos;
{$ENDIF}
{ ==================================================================== }
{ Types et etat de la machine                                           }
{ ==================================================================== }

Type
  TOpProc = Procedure;
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;

Const
  { cycles de base des 256 instructions du 6510 }
  CycTab : Array[0..255] Of Byte = (
    7,6,2,8,3,3,5,5,3,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,3,2,2,2,3,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    6,6,2,8,3,3,5,5,4,2,2,2,5,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,6,2,6,4,4,4,4,2,5,2,5,5,5,5,5,
    2,6,2,6,3,3,3,3,2,2,2,2,4,4,4,4,  2,5,2,5,4,4,4,4,2,4,2,4,4,4,4,4,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7,
    2,6,2,8,3,3,5,5,2,2,2,2,4,4,6,6,  2,5,2,8,4,4,6,6,2,4,2,7,4,4,7,7);

  { palette du VIC-II (16 couleurs, valeurs RVB mesurees courantes) }
  VicRgb : Array[0..15] Of LongInt = (
    $000000, $FFFFFF, $883932, $67B6BD, $8B3F96, $55A049, $40318D, $BFCE72,
    $8B5429, $574200, $B86962, $505050, $787878, $94E089, $7869C4, $9F9F9F);

  { image : 384 x 272 points (40 colonnes de texte + bordure) }
  ScrW = 384;
  ScrH = 272;
  FirstLine = 15;          { premiere ligne de balayage affichee }

  { touches de la matrice : numero = colonne (PA) * 8 + ligne (PB) }
  KM_DEL = 0; KM_RETURN = 1; KM_RIGHT = 2; KM_F7 = 3; KM_F1 = 4; KM_F3 = 5;
  KM_F5 = 6; KM_DOWN = 7; KM_LSHIFT = 15; KM_HOME = 51; KM_RSHIFT = 52;
  KM_CTRL = 58; KM_SPACE = 60; KM_CBM = 61; KM_STOP = 63; KM_RESTORE = 64;

Var
  { --- processeur 6510 --- }
  RA, RX, RY, RS, RPC : LongInt;
  FN, FZ, FC, FV, FI, FD : LongInt;
  Cyc : LongInt;                       { cycles depuis le debut de la ligne }
  CycTotal : LongInt;                  { cycles depuis le debut de l'image }
  CpuJam : Boolean;
  JamPC : LongInt;
  NmiLine, NmiOld : Boolean;
  OpTab : Array[0..255] Of TOpProc;

  { --- memoire --- }
  Ram : Array[0..65535] Of Byte;
  BasicRom : Array[0..32767] Of Byte;     { 4 banques de 8 Ko (ROM maison) }
  KernalRom : Array[0..8191] Of Byte;
  CharRom : Array[0..4095] Of Byte;
  ColorRam : Array[0..1023] Of Byte;
  MapR : Array[0..255] Of Byte;
  BasBank : LongInt;                   { banque du BASIC de la ROM maison ($DF0E) }        { 0 RAM, 1 BASIC, 2 KERNAL, 3 caracteres, 4 E/S }
  HouseRom : Boolean;                  { ROM maison d'OS2-Zero (sinon ROM chargee) }
  RomName : String;

  { --- VIC-II --- }
  VReg : Array[0..63] Of Byte;
  RasterLine : LongInt;
  RasterCmp : LongInt;
  VicIrq : LongInt;                    { $D019 (bits 0-3) }
  VicBank : LongInt;                   { 0, $4000, $8000, $C000 }
  LinesPerFrame, CyclesPerLine : LongInt;
  PalMode : Boolean;
  FrameBuf : Array[0..ScrW * ScrH - 1] Of Byte;
  LineBuf : Array[0..ScrW + 63] Of Byte;
  LineFg : Array[0..ScrW + 63] Of Byte;    { 1 : point d'avant-plan (collisions, priorite) }
  SprLine : Array[0..ScrW + 63] Of Byte;   { sprites deja poses (bits) }
  VcBase, RcCount, VcCount : LongInt;
  DispLineOn : Boolean;
  FrameNo : LongInt;
  FrameDone : Boolean;
  SprColl, SprBgColl : LongInt;

  { --- CIA 1 et 2 --- }
  CiaPra, CiaPrb, CiaDdra, CiaDdrb : Array[0..1] Of LongInt;
  CiaTa, CiaTb, CiaLa, CiaLb : Array[0..1] Of LongInt;
  CiaCra, CiaCrb : Array[0..1] Of LongInt;
  CiaIcr, CiaMask : Array[0..1] Of LongInt;
  CiaTod : Array[0..1, 0..3] Of LongInt;   { dixiemes, s, min, h (BCD) }
  CiaTodLatch : Array[0..1, 0..3] Of LongInt;
  CiaTodLatched, CiaTodStop : Array[0..1] Of Boolean;
  CiaAlarm : Array[0..1, 0..3] Of LongInt;
  CiaTodDiv : Array[0..1] Of LongInt;
  CiaSdr : Array[0..1] Of LongInt;
  IrqCia : Boolean;

  { --- clavier et manettes --- }
  KeyMat : Array[0..71] Of Boolean;        { touches enfoncees }
  Joy1, Joy2 : LongInt;                     { bits 0 haut, 1 bas, 2 gauche, 3 droite, 4 tir }
  TypeArr : Array[0..65535] Of Byte;         { frappe simulee (texte du presse-papiers) }
  TypeLen, TypePos, TypeWait, TypeKey : LongInt;
  TypeShift : Boolean;

  { --- SID --- }
  SReg : Array[0..31] Of Byte;
  SidFreq, SidPw, SidCtl, SidAd, SidSr : Array[0..2] Of LongInt;
  SidAcc, SidNoise, SidEnv, SidStage, SidRateCnt, SidExpCnt : Array[0..2] Of LongInt;
  SidVol : LongInt;
  SidOsc3, SidEnv3 : LongInt;

  { --- interface disque de l'hote ($DF00) --- }
  HdCmd, HdAddr, HdLen, HdEnd, HdSa, HdRes, HdData, HdDev : LongInt;
  HdDir : String;                            { repertoire du lecteur 8 (C:\C64) }
  HdD64 : String;                            { image .D64 montee (lecture) }
  HdTrace : Boolean;

{ ==================================================================== }
{ Memoire                                                               }
{ ==================================================================== }

Procedure IoWrite(A, V : LongInt); Forward;
Function IoRead(A : LongInt) : LongInt; Forward;

{ configuration de la memoire selon le port du 6510 ($01) }
Procedure UpdateMap;
Var P, I, LoR, HiR, ChR : LongInt;
Begin
  P := (Ram[1] And Ram[0]) Or ($17 And Not Ram[0]);
  LoR := P And 1; HiR := (P Shr 1) And 1; ChR := (P Shr 2) And 1;
  For I := 0 To 255 Do MapR[I] := 0;
  If (LoR = 1) And (HiR = 1) Then For I := $A0 To $BF Do MapR[I] := 1;
  If HiR = 1 Then For I := $E0 To $FF Do MapR[I] := 2;
  If (LoR = 1) Or (HiR = 1) Then
  Begin
    If ChR = 1 Then For I := $D0 To $DF Do MapR[I] := 4
    Else For I := $D0 To $DF Do MapR[I] := 3;
  End;
End;

Function Rd(A : LongInt) : LongInt;
Begin
  Case MapR[A Shr 8] Of
    0 : Rd := Ram[A];
    1 : Rd := BasicRom[BasBank * 8192 + A - $A000];
    2 : Rd := KernalRom[A - $E000];
    3 : Rd := CharRom[A - $D000];
  Else
    Rd := IoRead(A);
  End;
End;

Procedure Wr(A, V : LongInt);
Begin
  If MapR[A Shr 8] = 4 Then IoWrite(A, V)
  Else
  Begin
    Ram[A] := V;
    If A < 2 Then UpdateMap;
  End;
End;

Procedure WrZ(A, V : LongInt);
Begin
  Ram[A] := V;
  If A < 2 Then UpdateMap;
End;

{ ==================================================================== }
{ Processeur 6510                                                       }
{ ==================================================================== }

Function Fetch : LongInt;
Var A : LongInt;
Begin
  A := RPC;
  RPC := (A + 1) And $FFFF;
  Case MapR[A Shr 8] Of
    0 : Fetch := Ram[A];
    1 : Fetch := BasicRom[BasBank * 8192 + A - $A000];
    2 : Fetch := KernalRom[A - $E000];
  Else
    Fetch := Rd(A);
  End;
End;

Function GetP : LongInt;
Var P : LongInt;
Begin
  P := $20 Or FC Or (FI Shl 2) Or (FD Shl 3);
  If FZ = 0 Then P := P Or 2;
  If FV <> 0 Then P := P Or $40;
  If (FN And $80) <> 0 Then P := P Or $80;
  GetP := P;
End;

Procedure SetP(P : LongInt);
Begin
  FC := P And 1;
  If (P And 2) <> 0 Then FZ := 0 Else FZ := 1;
  FI := (P Shr 2) And 1;
  FD := (P Shr 3) And 1;
  FV := (P Shr 6) And 1;
  FN := P And $80;
End;

Procedure Push(V : LongInt);
Begin
  Ram[$100 + RS] := V;
  RS := (RS - 1) And $FF;
End;

Function Pull : LongInt;
Begin
  RS := (RS + 1) And $FF;
  Pull := Ram[$100 + RS];
End;

Procedure DoInt(Vec, BFlag : LongInt);
Var L : LongInt;
Begin
  Push(RPC Shr 8);
  Push(RPC And $FF);
  Push(GetP Or BFlag);
  FI := 1;
  L := Rd(Vec);
  RPC := L Or (Rd(Vec + 1) Shl 8);
  Inc(Cyc, 7);
End;

Function AdZp : LongInt;
Begin
  AdZp := Fetch;
End;

Function AdZpX : LongInt;
Begin
  AdZpX := (Fetch + RX) And $FF;
End;

Function AdZpY : LongInt;
Begin
  AdZpY := (Fetch + RY) And $FF;
End;

Function AdAbs : LongInt;
Var L : LongInt;
Begin
  L := Fetch;
  AdAbs := L Or (Fetch Shl 8);
End;

Function AdAbX(P : Boolean) : LongInt;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RX) And $FFFF;
  If P And (((A Xor B) And $FF00) <> 0) Then Inc(Cyc);
  AdAbX := A;
End;

Function AdAbY(P : Boolean) : LongInt;
Var B, A : LongInt;
Begin
  B := AdAbs;
  A := (B + RY) And $FFFF;
  If P And (((A Xor B) And $FF00) <> 0) Then Inc(Cyc);
  AdAbY := A;
End;

Function AdIzX : LongInt;
Var Z : LongInt;
Begin
  Z := (Fetch + RX) And $FF;
  AdIzX := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
End;

Function AdIzY(P : Boolean) : LongInt;
Var Z, B, A : LongInt;
Begin
  Z := Fetch;
  B := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
  A := (B + RY) And $FFFF;
  If P And (((A Xor B) And $FF00) <> 0) Then Inc(Cyc);
  AdIzY := A;
End;

{ ADC et SBC avec le mode decimal du 6510 (drapeaux comme le NMOS) }
Procedure DoADC(M : LongInt);
Var S, Lo, Hi : LongInt;
Begin
  If FD = 0 Then
  Begin
    S := RA + M + FC;
    FV := ((Not (RA Xor M)) And (RA Xor S)) And $80;
    FC := (S Shr 8) And 1;
    RA := S And $FF;
    FN := RA; FZ := RA;
    Exit;
  End;
  Lo := (RA And $0F) + (M And $0F) + FC;
  Hi := (RA And $F0) + (M And $F0);
  FZ := (RA + M + FC) And $FF;
  If Lo > 9 Then Begin Lo := Lo + 6; Hi := Hi + $10; End;
  FN := Hi And $FF;
  FV := ((Not (RA Xor M)) And (RA Xor Hi)) And $80;
  If Hi > $90 Then Hi := Hi + $60;
  If Hi > $FF Then FC := 1 Else FC := 0;
  RA := ((Lo And $0F) Or Hi) And $FF;
End;

Procedure DoSBC(M : LongInt);
Var S, Lo, Hi, B : LongInt;
Begin
  If FD = 0 Then
  Begin
    S := RA + (M Xor $FF) + FC;
    FV := ((RA Xor M) And (RA Xor S)) And $80;
    FC := (S Shr 8) And 1;
    RA := S And $FF;
    FN := RA; FZ := RA;
    Exit;
  End;
  B := 1 - FC;
  S := RA - M - B;
  Lo := (RA And $0F) - (M And $0F) - B;
  Hi := (RA And $F0) - (M And $F0);
  If (Lo And $10) <> 0 Then Begin Lo := Lo - 6; Hi := Hi - $10; End;
  If (Hi And $100) <> 0 Then Hi := Hi - $60;
  FV := ((RA Xor M) And (RA Xor S)) And $80;
  If S >= 0 Then FC := 1 Else FC := 0;
  FN := S And $FF; FZ := S And $FF;
  RA := ((Lo And $0F) Or Hi) And $FF;
End;

Procedure DoCmp(R, M : LongInt);
Var T : LongInt;
Begin
  T := R - M;
  If T >= 0 Then FC := 1 Else FC := 0;
  FN := T And $FF; FZ := FN;
End;

Procedure DoORA(M : LongInt);
Begin
  RA := RA Or M; FN := RA; FZ := RA;
End;

Procedure DoAND(M : LongInt);
Begin
  RA := RA And M; FN := RA; FZ := RA;
End;

Procedure DoEOR(M : LongInt);
Begin
  RA := RA Xor M; FN := RA; FZ := RA;
End;

Procedure DoLDA(M : LongInt);
Begin
  RA := M; FN := M; FZ := M;
End;

Procedure DoLDX(M : LongInt);
Begin
  RX := M; FN := M; FZ := M;
End;

Procedure DoLDY(M : LongInt);
Begin
  RY := M; FN := M; FZ := M;
End;

Procedure DoBIT(M : LongInt);
Begin
  FN := M; FV := M And $40; FZ := RA And M;
End;

Function DoASL(M : LongInt) : LongInt;
Begin
  FC := (M Shr 7) And 1;
  M := (M Shl 1) And $FF;
  FN := M; FZ := M;
  DoASL := M;
End;

Function DoLSR(M : LongInt) : LongInt;
Begin
  FC := M And 1;
  M := M Shr 1;
  FN := M; FZ := M;
  DoLSR := M;
End;

Function DoROL(M : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := FC;
  FC := (M Shr 7) And 1;
  M := ((M Shl 1) Or C) And $FF;
  FN := M; FZ := M;
  DoROL := M;
End;

Function DoROR(M : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := FC;
  FC := M And 1;
  M := (M Shr 1) Or (C Shl 7);
  FN := M; FZ := M;
  DoROR := M;
End;

Procedure Branch(Cond : Boolean);
Var D, T : LongInt;
Begin
  D := Fetch;
  If Cond Then
  Begin
    If D >= 128 Then D := D - 256;
    T := (RPC + D) And $FFFF;
    Inc(Cyc);
    If ((T Xor RPC) And $FF00) <> 0 Then Inc(Cyc);
    RPC := T;
  End;
End;

{ lecture-modification-ecriture : F = 0 ASL, 1 LSR, 2 ROL, 3 ROR, 4 INC,
  5 DEC, 6 SLO, 7 SRE, 8 RLA, 9 RRA, 10 DCP, 11 ISB }
Procedure Rmw(A, F : LongInt);
Var M : LongInt;
Begin
  M := Rd(A);
  If MapR[A Shr 8] = 4 Then IoWrite(A, M);     { double ecriture du 6510 }
  Case F Of
    0 : M := DoASL(M);
    1 : M := DoLSR(M);
    2 : M := DoROL(M);
    3 : M := DoROR(M);
    4 : Begin M := (M + 1) And $FF; FN := M; FZ := M; End;
    5 : Begin M := (M - 1) And $FF; FN := M; FZ := M; End;
    6 : Begin M := DoASL(M); DoORA(M); End;
    7 : Begin M := DoLSR(M); DoEOR(M); End;
    8 : Begin M := DoROL(M); DoAND(M); End;
    9 : Begin M := DoROR(M); DoADC(M); End;
    10 : Begin M := (M - 1) And $FF; DoCmp(RA, M); End;
    11 : Begin M := (M + 1) And $FF; DoSBC(M); End;
  End;
  Wr(A, M);
End;

Procedure DoSH(B, Idx, V : LongInt);
Var A, H : LongInt;
Begin
  A := (B + Idx) And $FFFF;
  H := (B Shr 8) + 1;
  V := V And H And $FF;
  If ((A Xor B) And $FF00) <> 0 Then A := (A And $FF) Or (V Shl 8);
  Wr(A, V);
End;
{ --- les 256 instructions (reprises de NES.PAS ; ecritures en page zero par WrZ) --- }
Procedure O00; Begin RPC := (RPC + 1) And $FFFF; DoInt($FFFE, $10); Dec(Cyc, 7); End;
Procedure O01; Begin DoORA(Rd(AdIzX)); End;
Procedure OKil; Begin CpuJam := True; JamPC := (RPC - 1) And $FFFF; RPC := JamPC; End;
Procedure O03; Begin Rmw(AdIzX, 6); End;
Procedure ONopZ; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O05; Begin DoORA(Ram[AdZp]); End;
Procedure O06; Begin Rmw(AdZp, 0); End;
Procedure O07; Begin Rmw(AdZp, 6); End;
Procedure O08; Begin Push(GetP Or $10); End;
Procedure O09; Begin DoORA(Fetch); End;
Procedure O0A; Begin RA := DoASL(RA); End;
Procedure OANC; Begin DoAND(Fetch); FC := (RA Shr 7) And 1; End;
Procedure ONopA; Begin RPC := (RPC + 2) And $FFFF; End;
Procedure O0D; Begin DoORA(Rd(AdAbs)); End;
Procedure O0E; Begin Rmw(AdAbs, 0); End;
Procedure O0F; Begin Rmw(AdAbs, 6); End;
Procedure O10; Begin Branch((FN And $80) = 0); End;
Procedure O11; Begin DoORA(Rd(AdIzY(True))); End;
Procedure O13; Begin Rmw(AdIzY(False), 6); End;
Procedure ONopZX; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O15; Begin DoORA(Ram[AdZpX]); End;
Procedure O16; Begin Rmw(AdZpX, 0); End;
Procedure O17; Begin Rmw(AdZpX, 6); End;
Procedure O18; Begin FC := 0; End;
Procedure O19; Begin DoORA(Rd(AdAbY(True))); End;
Procedure ONop; Begin End;
Procedure O1B; Begin Rmw(AdAbY(False), 6); End;
Procedure ONopAX; Var A : LongInt; Begin A := AdAbX(True); End;
Procedure O1D; Begin DoORA(Rd(AdAbX(True))); End;
Procedure O1E; Begin Rmw(AdAbX(False), 0); End;
Procedure O1F; Begin Rmw(AdAbX(False), 6); End;
Procedure O20;
Var L, H : LongInt;
Begin
  L := Fetch;
  Push(RPC Shr 8);
  Push(RPC And $FF);
  H := Fetch;
  RPC := L Or (H Shl 8);
End;
Procedure O21; Begin DoAND(Rd(AdIzX)); End;
Procedure O23; Begin Rmw(AdIzX, 8); End;
Procedure O24; Begin DoBIT(Ram[AdZp]); End;
Procedure O25; Begin DoAND(Ram[AdZp]); End;
Procedure O26; Begin Rmw(AdZp, 2); End;
Procedure O27; Begin Rmw(AdZp, 8); End;
Procedure O28; Begin SetP(Pull); End;
Procedure O29; Begin DoAND(Fetch); End;
Procedure O2A; Begin RA := DoROL(RA); End;
Procedure O2C; Begin DoBIT(Rd(AdAbs)); End;
Procedure O2D; Begin DoAND(Rd(AdAbs)); End;
Procedure O2E; Begin Rmw(AdAbs, 2); End;
Procedure O2F; Begin Rmw(AdAbs, 8); End;
Procedure O30; Begin Branch((FN And $80) <> 0); End;
Procedure O31; Begin DoAND(Rd(AdIzY(True))); End;
Procedure O33; Begin Rmw(AdIzY(False), 8); End;
Procedure O35; Begin DoAND(Ram[AdZpX]); End;
Procedure O36; Begin Rmw(AdZpX, 2); End;
Procedure O37; Begin Rmw(AdZpX, 8); End;
Procedure O38; Begin FC := 1; End;
Procedure O39; Begin DoAND(Rd(AdAbY(True))); End;
Procedure O3B; Begin Rmw(AdAbY(False), 8); End;
Procedure O3D; Begin DoAND(Rd(AdAbX(True))); End;
Procedure O3E; Begin Rmw(AdAbX(False), 2); End;
Procedure O3F; Begin Rmw(AdAbX(False), 8); End;
Procedure O40;
Var L : LongInt;
Begin
  SetP(Pull);
  L := Pull;
  RPC := L Or (Pull Shl 8);
End;
Procedure O41; Begin DoEOR(Rd(AdIzX)); End;
Procedure O43; Begin Rmw(AdIzX, 7); End;
Procedure O45; Begin DoEOR(Ram[AdZp]); End;
Procedure O46; Begin Rmw(AdZp, 1); End;
Procedure O47; Begin Rmw(AdZp, 7); End;
Procedure O48; Begin Push(RA); End;
Procedure O49; Begin DoEOR(Fetch); End;
Procedure O4A; Begin RA := DoLSR(RA); End;
Procedure O4B; Begin RA := RA And Fetch; RA := DoLSR(RA); End;
Procedure O4C; Begin RPC := AdAbs; End;
Procedure O4D; Begin DoEOR(Rd(AdAbs)); End;
Procedure O4E; Begin Rmw(AdAbs, 1); End;
Procedure O4F; Begin Rmw(AdAbs, 7); End;
Procedure O50; Begin Branch(FV = 0); End;
Procedure O51; Begin DoEOR(Rd(AdIzY(True))); End;
Procedure O53; Begin Rmw(AdIzY(False), 7); End;
Procedure O55; Begin DoEOR(Ram[AdZpX]); End;
Procedure O56; Begin Rmw(AdZpX, 1); End;
Procedure O57; Begin Rmw(AdZpX, 7); End;
Procedure O58; Begin FI := 0; End;
Procedure O59; Begin DoEOR(Rd(AdAbY(True))); End;
Procedure O5B; Begin Rmw(AdAbY(False), 7); End;
Procedure O5D; Begin DoEOR(Rd(AdAbX(True))); End;
Procedure O5E; Begin Rmw(AdAbX(False), 1); End;
Procedure O5F; Begin Rmw(AdAbX(False), 7); End;
Procedure O60;
Var L : LongInt;
Begin
  L := Pull;
  RPC := ((L Or (Pull Shl 8)) + 1) And $FFFF;
End;
Procedure O61; Begin DoADC(Rd(AdIzX)); End;
Procedure O63; Begin Rmw(AdIzX, 9); End;
Procedure O65; Begin DoADC(Ram[AdZp]); End;
Procedure O66; Begin Rmw(AdZp, 3); End;
Procedure O67; Begin Rmw(AdZp, 9); End;
Procedure O68; Begin RA := Pull; FN := RA; FZ := RA; End;
Procedure O69; Begin DoADC(Fetch); End;
Procedure O6A; Begin RA := DoROR(RA); End;
Procedure O6B;
Var B6, B5 : LongInt;
Begin
  RA := ((RA And Fetch) Shr 1) Or (FC Shl 7);
  FN := RA; FZ := RA;
  B6 := (RA Shr 6) And 1; B5 := (RA Shr 5) And 1;
  FC := B6;
  FV := B6 Xor B5;
End;
Procedure O6C;
Var P, L, H : LongInt;
Begin
  P := AdAbs;
  L := Rd(P);
  H := Rd((P And $FF00) Or ((P + 1) And $FF));
  RPC := L Or (H Shl 8);
End;
Procedure O6D; Begin DoADC(Rd(AdAbs)); End;
Procedure O6E; Begin Rmw(AdAbs, 3); End;
Procedure O6F; Begin Rmw(AdAbs, 9); End;
Procedure O70; Begin Branch(FV <> 0); End;
Procedure O71; Begin DoADC(Rd(AdIzY(True))); End;
Procedure O73; Begin Rmw(AdIzY(False), 9); End;
Procedure O75; Begin DoADC(Ram[AdZpX]); End;
Procedure O76; Begin Rmw(AdZpX, 3); End;
Procedure O77; Begin Rmw(AdZpX, 9); End;
Procedure O78; Begin FI := 1; End;
Procedure O79; Begin DoADC(Rd(AdAbY(True))); End;
Procedure O7B; Begin Rmw(AdAbY(False), 9); End;
Procedure O7D; Begin DoADC(Rd(AdAbX(True))); End;
Procedure O7E; Begin Rmw(AdAbX(False), 3); End;
Procedure O7F; Begin Rmw(AdAbX(False), 9); End;
Procedure ONopI; Begin RPC := (RPC + 1) And $FFFF; End;
Procedure O81; Begin Wr(AdIzX, RA); End;
Procedure O83; Begin Wr(AdIzX, RA And RX); End;
Procedure O84; Begin WrZ(AdZp, RY); End;
Procedure O85; Begin WrZ(AdZp, RA); End;
Procedure O86; Begin WrZ(AdZp, RX); End;
Procedure O87; Begin WrZ(AdZp, RA And RX); End;
Procedure O88; Begin RY := (RY - 1) And $FF; FN := RY; FZ := RY; End;
Procedure O8A; Begin RA := RX; FN := RA; FZ := RA; End;
Procedure O8B; Begin RA := (RA Or $EE) And RX And Fetch; FN := RA; FZ := RA; End;
Procedure O8C; Begin Wr(AdAbs, RY); End;
Procedure O8D; Begin Wr(AdAbs, RA); End;
Procedure O8E; Begin Wr(AdAbs, RX); End;
Procedure O8F; Begin Wr(AdAbs, RA And RX); End;
Procedure O90; Begin Branch(FC = 0); End;
Procedure O91; Begin Wr(AdIzY(False), RA); End;
Procedure O93;
Var Z, B : LongInt;
Begin
  Z := Fetch;
  B := Ram[Z] Or (Ram[(Z + 1) And $FF] Shl 8);
  DoSH(B, RY, RA And RX);
End;
Procedure O94; Begin WrZ(AdZpX, RY); End;
Procedure O95; Begin WrZ(AdZpX, RA); End;
Procedure O96; Begin WrZ(AdZpY, RX); End;
Procedure O97; Begin WrZ(AdZpY, RA And RX); End;
Procedure O98; Begin RA := RY; FN := RA; FZ := RA; End;
Procedure O99; Begin Wr(AdAbY(False), RA); End;
Procedure O9A; Begin RS := RX; End;
Procedure O9B; Begin RS := RA And RX; DoSH(AdAbs, RY, RS); End;
Procedure O9C; Begin DoSH(AdAbs, RX, RY); End;
Procedure O9D; Begin Wr(AdAbX(False), RA); End;
Procedure O9E; Begin DoSH(AdAbs, RY, RX); End;
Procedure O9F; Begin DoSH(AdAbs, RY, RA And RX); End;
Procedure OA0; Begin DoLDY(Fetch); End;
Procedure OA1; Begin DoLDA(Rd(AdIzX)); End;
Procedure OA2; Begin DoLDX(Fetch); End;
Procedure OA3; Begin DoLDA(Rd(AdIzX)); RX := RA; End;
Procedure OA4; Begin DoLDY(Ram[AdZp]); End;
Procedure OA5; Begin DoLDA(Ram[AdZp]); End;
Procedure OA6; Begin DoLDX(Ram[AdZp]); End;
Procedure OA7; Begin DoLDA(Ram[AdZp]); RX := RA; End;
Procedure OA8; Begin RY := RA; FN := RA; FZ := RA; End;
Procedure OA9; Begin DoLDA(Fetch); End;
Procedure OAA; Begin RX := RA; FN := RA; FZ := RA; End;
Procedure OAB; Begin DoLDA(Fetch); RX := RA; End;
Procedure OAC; Begin DoLDY(Rd(AdAbs)); End;
Procedure OAD; Begin DoLDA(Rd(AdAbs)); End;
Procedure OAE; Begin DoLDX(Rd(AdAbs)); End;
Procedure OAF; Begin DoLDA(Rd(AdAbs)); RX := RA; End;
Procedure OB0; Begin Branch(FC <> 0); End;
Procedure OB1; Begin DoLDA(Rd(AdIzY(True))); End;
Procedure OB3; Begin DoLDA(Rd(AdIzY(True))); RX := RA; End;
Procedure OB4; Begin DoLDY(Ram[AdZpX]); End;
Procedure OB5; Begin DoLDA(Ram[AdZpX]); End;
Procedure OB6; Begin DoLDX(Ram[AdZpY]); End;
Procedure OB7; Begin DoLDA(Ram[AdZpY]); RX := RA; End;
Procedure OB8; Begin FV := 0; End;
Procedure OB9; Begin DoLDA(Rd(AdAbY(True))); End;
Procedure OBA; Begin RX := RS; FN := RX; FZ := RX; End;
Procedure OBB; Begin RS := Rd(AdAbY(True)) And RS; RA := RS; RX := RS; FN := RS; FZ := RS; End;
Procedure OBC; Begin DoLDY(Rd(AdAbX(True))); End;
Procedure OBD; Begin DoLDA(Rd(AdAbX(True))); End;
Procedure OBE; Begin DoLDX(Rd(AdAbY(True))); End;
Procedure OBF; Begin DoLDA(Rd(AdAbY(True))); RX := RA; End;
Procedure OC0; Begin DoCmp(RY, Fetch); End;
Procedure OC1; Begin DoCmp(RA, Rd(AdIzX)); End;
Procedure OC3; Begin Rmw(AdIzX, 10); End;
Procedure OC4; Begin DoCmp(RY, Ram[AdZp]); End;
Procedure OC5; Begin DoCmp(RA, Ram[AdZp]); End;
Procedure OC6; Begin Rmw(AdZp, 5); End;
Procedure OC7; Begin Rmw(AdZp, 10); End;
Procedure OC8; Begin RY := (RY + 1) And $FF; FN := RY; FZ := RY; End;
Procedure OC9; Begin DoCmp(RA, Fetch); End;
Procedure OCA; Begin RX := (RX - 1) And $FF; FN := RX; FZ := RX; End;
Procedure OCB;
Var T : LongInt;
Begin
  T := (RA And RX) - Fetch;
  If T >= 0 Then FC := 1 Else FC := 0;
  RX := T And $FF; FN := RX; FZ := RX;
End;
Procedure OCC; Begin DoCmp(RY, Rd(AdAbs)); End;
Procedure OCD; Begin DoCmp(RA, Rd(AdAbs)); End;
Procedure OCE; Begin Rmw(AdAbs, 5); End;
Procedure OCF; Begin Rmw(AdAbs, 10); End;
Procedure OD0; Begin Branch(FZ <> 0); End;
Procedure OD1; Begin DoCmp(RA, Rd(AdIzY(True))); End;
Procedure OD3; Begin Rmw(AdIzY(False), 10); End;
Procedure OD5; Begin DoCmp(RA, Ram[AdZpX]); End;
Procedure OD6; Begin Rmw(AdZpX, 5); End;
Procedure OD7; Begin Rmw(AdZpX, 10); End;
Procedure OD8; Begin FD := 0; End;
Procedure OD9; Begin DoCmp(RA, Rd(AdAbY(True))); End;
Procedure ODB; Begin Rmw(AdAbY(False), 10); End;
Procedure ODD; Begin DoCmp(RA, Rd(AdAbX(True))); End;
Procedure ODE; Begin Rmw(AdAbX(False), 5); End;
Procedure ODF; Begin Rmw(AdAbX(False), 10); End;
Procedure OE0; Begin DoCmp(RX, Fetch); End;
Procedure OE1; Begin DoSBC(Rd(AdIzX)); End;
Procedure OE3; Begin Rmw(AdIzX, 11); End;
Procedure OE4; Begin DoCmp(RX, Ram[AdZp]); End;
Procedure OE5; Begin DoSBC(Ram[AdZp]); End;
Procedure OE6; Begin Rmw(AdZp, 4); End;
Procedure OE7; Begin Rmw(AdZp, 11); End;
Procedure OE8; Begin RX := (RX + 1) And $FF; FN := RX; FZ := RX; End;
Procedure OE9; Begin DoSBC(Fetch); End;
Procedure OEC; Begin DoCmp(RX, Rd(AdAbs)); End;
Procedure OED; Begin DoSBC(Rd(AdAbs)); End;
Procedure OEE; Begin Rmw(AdAbs, 4); End;
Procedure OEF; Begin Rmw(AdAbs, 11); End;
Procedure OF0; Begin Branch(FZ = 0); End;
Procedure OF1; Begin DoSBC(Rd(AdIzY(True))); End;
Procedure OF3; Begin Rmw(AdIzY(False), 11); End;
Procedure OF5; Begin DoSBC(Ram[AdZpX]); End;
Procedure OF6; Begin Rmw(AdZpX, 4); End;
Procedure OF7; Begin Rmw(AdZpX, 11); End;
Procedure OF8; Begin FD := 1; End;
Procedure OF9; Begin DoSBC(Rd(AdAbY(True))); End;
Procedure OFB; Begin Rmw(AdAbY(False), 11); End;
Procedure OFD; Begin DoSBC(Rd(AdAbX(True))); End;
Procedure OFE; Begin Rmw(AdAbX(False), 4); End;
Procedure OFF; Begin Rmw(AdAbX(False), 11); End;

Procedure InitOps;
Var I : LongInt;
Begin
  For I := 0 To 255 Do OpTab[I] := ONop;
  OpTab[$00] := O00; OpTab[$01] := O01; OpTab[$03] := O03; OpTab[$04] := ONopZ; OpTab[$05] := O05;
  OpTab[$06] := O06; OpTab[$07] := O07; OpTab[$08] := O08; OpTab[$09] := O09; OpTab[$0A] := O0A;
  OpTab[$0B] := OANC; OpTab[$0C] := ONopA; OpTab[$0D] := O0D; OpTab[$0E] := O0E; OpTab[$0F] := O0F;
  OpTab[$10] := O10; OpTab[$11] := O11; OpTab[$13] := O13; OpTab[$14] := ONopZX; OpTab[$15] := O15;
  OpTab[$16] := O16; OpTab[$17] := O17; OpTab[$18] := O18; OpTab[$19] := O19; OpTab[$1A] := ONop;
  OpTab[$1B] := O1B; OpTab[$1C] := ONopAX; OpTab[$1D] := O1D; OpTab[$1E] := O1E; OpTab[$1F] := O1F;
  OpTab[$20] := O20; OpTab[$21] := O21; OpTab[$23] := O23; OpTab[$24] := O24; OpTab[$25] := O25;
  OpTab[$26] := O26; OpTab[$27] := O27; OpTab[$28] := O28; OpTab[$29] := O29; OpTab[$2A] := O2A;
  OpTab[$2B] := OANC; OpTab[$2C] := O2C; OpTab[$2D] := O2D; OpTab[$2E] := O2E; OpTab[$2F] := O2F;
  OpTab[$30] := O30; OpTab[$31] := O31; OpTab[$33] := O33; OpTab[$34] := ONopZX; OpTab[$35] := O35;
  OpTab[$36] := O36; OpTab[$37] := O37; OpTab[$38] := O38; OpTab[$39] := O39; OpTab[$3A] := ONop;
  OpTab[$3B] := O3B; OpTab[$3C] := ONopAX; OpTab[$3D] := O3D; OpTab[$3E] := O3E; OpTab[$3F] := O3F;
  OpTab[$40] := O40; OpTab[$41] := O41; OpTab[$43] := O43; OpTab[$44] := ONopZ; OpTab[$45] := O45;
  OpTab[$46] := O46; OpTab[$47] := O47; OpTab[$48] := O48; OpTab[$49] := O49; OpTab[$4A] := O4A;
  OpTab[$4B] := O4B; OpTab[$4C] := O4C; OpTab[$4D] := O4D; OpTab[$4E] := O4E; OpTab[$4F] := O4F;
  OpTab[$50] := O50; OpTab[$51] := O51; OpTab[$53] := O53; OpTab[$54] := ONopZX; OpTab[$55] := O55;
  OpTab[$56] := O56; OpTab[$57] := O57; OpTab[$58] := O58; OpTab[$59] := O59; OpTab[$5A] := ONop;
  OpTab[$5B] := O5B; OpTab[$5C] := ONopAX; OpTab[$5D] := O5D; OpTab[$5E] := O5E; OpTab[$5F] := O5F;
  OpTab[$60] := O60; OpTab[$61] := O61; OpTab[$63] := O63; OpTab[$64] := ONopZ; OpTab[$65] := O65;
  OpTab[$66] := O66; OpTab[$67] := O67; OpTab[$68] := O68; OpTab[$69] := O69; OpTab[$6A] := O6A;
  OpTab[$6B] := O6B; OpTab[$6C] := O6C; OpTab[$6D] := O6D; OpTab[$6E] := O6E; OpTab[$6F] := O6F;
  OpTab[$70] := O70; OpTab[$71] := O71; OpTab[$73] := O73; OpTab[$74] := ONopZX; OpTab[$75] := O75;
  OpTab[$76] := O76; OpTab[$77] := O77; OpTab[$78] := O78; OpTab[$79] := O79; OpTab[$7A] := ONop;
  OpTab[$7B] := O7B; OpTab[$7C] := ONopAX; OpTab[$7D] := O7D; OpTab[$7E] := O7E; OpTab[$7F] := O7F;
  OpTab[$80] := ONopI; OpTab[$81] := O81; OpTab[$82] := ONopI; OpTab[$83] := O83; OpTab[$84] := O84;
  OpTab[$85] := O85; OpTab[$86] := O86; OpTab[$87] := O87; OpTab[$88] := O88; OpTab[$89] := ONopI;
  OpTab[$8A] := O8A; OpTab[$8B] := O8B; OpTab[$8C] := O8C; OpTab[$8D] := O8D; OpTab[$8E] := O8E;
  OpTab[$8F] := O8F; OpTab[$90] := O90; OpTab[$91] := O91; OpTab[$93] := O93; OpTab[$94] := O94;
  OpTab[$95] := O95; OpTab[$96] := O96; OpTab[$97] := O97; OpTab[$98] := O98; OpTab[$99] := O99;
  OpTab[$9A] := O9A; OpTab[$9B] := O9B; OpTab[$9C] := O9C; OpTab[$9D] := O9D; OpTab[$9E] := O9E;
  OpTab[$9F] := O9F; OpTab[$A0] := OA0; OpTab[$A1] := OA1; OpTab[$A2] := OA2; OpTab[$A3] := OA3;
  OpTab[$A4] := OA4; OpTab[$A5] := OA5; OpTab[$A6] := OA6; OpTab[$A7] := OA7; OpTab[$A8] := OA8;
  OpTab[$A9] := OA9; OpTab[$AA] := OAA; OpTab[$AB] := OAB; OpTab[$AC] := OAC; OpTab[$AD] := OAD;
  OpTab[$AE] := OAE; OpTab[$AF] := OAF; OpTab[$B0] := OB0; OpTab[$B1] := OB1; OpTab[$B3] := OB3;
  OpTab[$B4] := OB4; OpTab[$B5] := OB5; OpTab[$B6] := OB6; OpTab[$B7] := OB7; OpTab[$B8] := OB8;
  OpTab[$B9] := OB9; OpTab[$BA] := OBA; OpTab[$BB] := OBB; OpTab[$BC] := OBC; OpTab[$BD] := OBD;
  OpTab[$BE] := OBE; OpTab[$BF] := OBF; OpTab[$C0] := OC0; OpTab[$C1] := OC1; OpTab[$C2] := ONopI;
  OpTab[$C3] := OC3; OpTab[$C4] := OC4; OpTab[$C5] := OC5; OpTab[$C6] := OC6; OpTab[$C7] := OC7;
  OpTab[$C8] := OC8; OpTab[$C9] := OC9; OpTab[$CA] := OCA; OpTab[$CB] := OCB; OpTab[$CC] := OCC;
  OpTab[$CD] := OCD; OpTab[$CE] := OCE; OpTab[$CF] := OCF; OpTab[$D0] := OD0; OpTab[$D1] := OD1;
  OpTab[$D3] := OD3; OpTab[$D4] := ONopZX; OpTab[$D5] := OD5; OpTab[$D6] := OD6; OpTab[$D7] := OD7;
  OpTab[$D8] := OD8; OpTab[$D9] := OD9; OpTab[$DA] := ONop; OpTab[$DB] := ODB; OpTab[$DC] := ONopAX;
  OpTab[$DD] := ODD; OpTab[$DE] := ODE; OpTab[$DF] := ODF; OpTab[$E0] := OE0; OpTab[$E1] := OE1;
  OpTab[$E2] := ONopI; OpTab[$E3] := OE3; OpTab[$E4] := OE4; OpTab[$E5] := OE5; OpTab[$E6] := OE6;
  OpTab[$E7] := OE7; OpTab[$E8] := OE8; OpTab[$E9] := OE9; OpTab[$EA] := ONop; OpTab[$EB] := OE9;
  OpTab[$EC] := OEC; OpTab[$ED] := OED; OpTab[$EE] := OEE; OpTab[$EF] := OEF; OpTab[$F0] := OF0;
  OpTab[$F1] := OF1; OpTab[$F3] := OF3; OpTab[$F4] := ONopZX; OpTab[$F5] := OF5; OpTab[$F6] := OF6;
  OpTab[$F7] := OF7; OpTab[$F8] := OF8; OpTab[$F9] := OF9; OpTab[$FA] := ONop; OpTab[$FB] := OFB;
  OpTab[$FC] := ONopAX; OpTab[$FD] := OFD; OpTab[$FE] := OFE; OpTab[$FF] := OFF;
  For I := 0 To 15 Do
    If (I <> 8) And (I <> 10) And (I <> 12) And (I <> 14) Then OpTab[I * 16 + 2] := OKil;
End;

{ ==================================================================== }
{ Outils communs                                                        }
{ ==================================================================== }

Var
  Dummy : LongInt;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

{ fichiers de l'hote (ecrits pour chaque cible a la fin) : lecture dans
  FileBuf, ecriture depuis FileBuf ; rendent le nombre d'octets ou -1 }
Function HostReadFile(Path : String) : LongInt; Forward;
Function HostWriteFile(Path : String; N : LongInt) : LongInt; Forward;
Procedure HostAppendFile(Path : String; N : LongInt); Forward;
Procedure HostDelete(Path : String); Forward;
{ ecriture de N octets depuis l'adresse Adr ; renommage ; fichier existant
  qui peut etre modifie (image .D64) }
Function HostWriteMem(Path : String; Adr, N : LongInt) : LongInt; Forward;
Function HostRename(Old, New : String) : Boolean; Forward;
Function HostWritable(Path : String) : Boolean; Forward;

{ ==================================================================== }
{ Interface disque de l'hote (ROM maison, $DF00-$DF0F) et lecteur 8     }
{ simule pour les ROM d'origine (pieges du KERNAL en $F4A5 et $F5ED)    }
{ ==================================================================== }

Const
  MaxFile = 200000;
  HC_LOAD = 1; HC_VERIFY = 2; HC_SAVE = 3; HC_OPEN = 4; HC_CLOSE = 5;
  HC_CHKIN = 6; HC_CHKOUT = 7; HC_CLRCHN = 8;

Type
  TChan = Record
    Used : Boolean;
    Lfn, Dev, Sa : LongInt;
    Mode : LongInt;           { 0 lecture, 1 ecriture, 2 canal de commande,
                                3 ecriture refusee (erreur du lecteur) }
    Typ : LongInt;            { ecriture dans une image : $81 SEQ, $82 PRG, $83 USR }
    Repl : Boolean;           { @ (remplacer) ou ,A (ajouter) }
    Name : String;
    Buf : PBytes;
    Len, Pos, Cap : LongInt;
  End;

Var
  HReg : Array[0..15] Of Byte;
  Chan : Array[0..9] Of TChan;
  ChIn, ChOut : LongInt;           { canaux CHKIN et CHKOUT (-1 : aucun) }
  FileBuf : Array[0..MaxFile - 1] Of Byte;
  D64 : PBytes;
  D64Len : LongInt;
  D64Img : Array[0..197375] Of Byte;  { image montee (40 pistes et erreurs au plus) }
  D64Name : String;                   { son fichier sur l'hote }
  D64Tracks : LongInt;                { 35 ou 40 }
  D64WP : Boolean;                    { Fichier, Proteger en ecriture }
  D64HostRo : Boolean;                { fichier de l'hote non modifiable }
  D64Kind : LongInt;                  { type (1 SEQ, 2 PRG, 3 USR) du dernier lu }
  CmdStr : String;                    { commande en cours sur le canal 15 }
  DiskErr : Boolean;                  { erreur a signaler (voyant du lecteur) }
  DiskErrMsg : String[40];
  DiskStatus : String;
  DirNames : Array[0..143] Of String[16];
  DirSizes : Array[0..143] Of LongInt;
  DirKind : Array[0..143] Of Byte;    { 0 PRG, 1 SEQ, 2 USR, 3 REL }
  DirCnt : LongInt;

{ le message du lecteur est une erreur (20 et plus, sauf 73) }
Function DiskBad : Boolean;
Var C : LongInt;
Begin
  C := 0;
  If (Length(DiskStatus) >= 2) And (DiskStatus[1] In ['0'..'9']) And (DiskStatus[2] In ['0'..'9']) Then
    C := (Ord(DiskStatus[1]) - 48) * 10 + Ord(DiskStatus[2]) - 48;
  DiskBad := (C >= 20) And (C <> 73);
End;

{ erreur du lecteur : la fenetre l'affiche (le voyant du 1541 clignote) }
Procedure DiskErrSet;
Begin
  DiskErr := True;
  DiskErrMsg := DiskStatus;
End;

Function HexB(V : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Begin
  HexB := H[((V Shr 4) And 15) + 1] + H[(V And 15) + 1];
End;

{ nom de la machine (PETSCII) -> nom de fichier 8.3 de l'hote }
Function HostName(S : String; Kind : LongInt) : String;
Var R : String; I : LongInt; C : Char;
Begin
  R := '';
  For I := 1 To Length(S) Do
  Begin
    C := S[I];
    If (C >= 'a') And (C <= 'z') Then C := Chr(Ord(C) - 32);
    If ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (C = '-') Then
    Begin
      If Length(R) < 8 Then R := R + C;
    End
    Else If (C = ' ') Or (C = '_') Or (C = '.') Then
    Begin
      If (Length(R) < 8) And (R <> '') Then R := R + '_';
    End;
  End;
  If R = '' Then R := 'SANSNOM';
  If Kind = 1 Then HostName := R + '.SEQ' Else HostName := R + '.PRG';
End;

{ correspondance d'un nom avec un motif ( * et ? ) }
Function NameMatch(Pat, N : String) : Boolean;
Var I : LongInt;
Begin
  NameMatch := False;
  For I := 1 To Length(Pat) Do
  Begin
    If Pat[I] = '*' Then
    Begin
      NameMatch := True;
      Exit;
    End;
    If I > Length(N) Then Exit;
    If (Pat[I] <> '?') And (UpCase(Pat[I]) <> UpCase(N[I])) Then Exit;
  End;
  NameMatch := Length(N) = Length(Pat);
End;

{ --- image .D64 : lecture et ecriture (format du lecteur 1541) ---
  Pistes 1 a 17 : 21 secteurs, 18 a 24 : 19, 25 a 30 : 18, 31 a 40 : 17.
  Image de 35 pistes : 174848 octets (175531 avec un octet d'erreur par
  secteur) ; 40 pistes : 196608 (197376). BAM en 18/0 : octets 0-1 lien
  vers le repertoire (18/1), 2 'A', 4 + 4 * (piste - 1) : nombre de
  secteurs libres puis 3 octets (bit a 1 = libre) ; pistes 36 a 40 en
  $C0 (extension SpeedDOS) ; $90 nom du disque (16 octets, $A0 de
  remplissage), $A2-$A3 identificateur, $A5-$A6 '2A'. Repertoire : 18/1,
  puis entrelacement 3 sur la piste 18 ; 8 entrees de 32 octets par
  secteur (+2 type, +3/+4 premier secteur, +5 nom, +30/+31 blocs).
  Fichiers : premier secteur pris sur la piste 17, 19, 16, 20... (la plus
  proche du repertoire), les suivants a 10 secteurs d'ecart sur la meme
  piste, puis sur les pistes voisines en s'eloignant du repertoire,
  comme le DOS du 1541 ; chaque secteur : piste et secteur suivants (0
  et l'indice du dernier octet pour le dernier), puis 254 octets.
  Toute modification est recopiee aussitot dans le fichier de l'hote
  (D64Flush : fichier temporaire puis remplacement). }

Function SecCount(T : LongInt) : LongInt;
Begin
  If T <= 17 Then SecCount := 21
  Else If T <= 24 Then SecCount := 19
  Else If T <= 30 Then SecCount := 18
  Else SecCount := 17;
End;

Function D64Ofs(T, S : LongInt) : LongInt;
Var O, I : LongInt;
Begin
  O := 0;
  For I := 1 To T - 1 Do Inc(O, SecCount(I));
  D64Ofs := (O + S) * 256;
End;

Function D64Ok(T, S : LongInt) : Boolean;
Begin
  D64Ok := (D64 <> Nil) And (T >= 1) And (T <= D64Tracks) And (S >= 0) And
           (S < SecCount(T)) And (D64Ofs(T, S) + 256 <= D64Len);
End;

{ liste du repertoire de l'image ou du dossier de l'hote }
Procedure HostList(Pat : String); Forward;

{ entrees du repertoire de l'image : EntOfs (decalage de l'entree dans
  l'image), EntCnt ; Free : aussi les entrees libres }
Var
  EntOfs : Array[0..161] Of LongInt;
  EntCnt : LongInt;

Procedure D64Entries(Free : Boolean);
Var T, S, O, I, K, N : LongInt;
Begin
  EntCnt := 0;
  T := 18; S := 1; N := 0;
  While D64Ok(T, S) And (N < 19) Do
  Begin
    O := D64Ofs(T, S);
    For I := 0 To 7 Do
    Begin
      K := O + I * 32;
      If (Free Or (D64^[K + 2] <> 0)) And (EntCnt < 162) Then
      Begin
        EntOfs[EntCnt] := K;
        Inc(EntCnt);
      End;
    End;
    T := D64^[O]; S := D64^[O + 1];
    If T = 0 Then Break;
    Inc(N);
  End;
End;

Function EntName(K : LongInt) : String;
Var J : LongInt; Nm : String;
Begin
  Nm := '';
  For J := 0 To 15 Do
    If D64^[K + 5 + J] <> $A0 Then Nm := Nm + Chr(D64^[K + 5 + J]);
  EntName := Nm;
End;

Procedure D64List;
Var I, K, Ty : LongInt;
Begin
  DirCnt := 0;
  D64Entries(False);
  For I := 0 To EntCnt - 1 Do
  Begin
    K := EntOfs[I];
    If ((D64^[K + 2] And $07) <> 0) And (DirCnt < 144) Then
    Begin
      DirNames[DirCnt] := EntName(K);
      DirSizes[DirCnt] := D64^[K + 30] + D64^[K + 31] * 256;
      Ty := D64^[K + 2] And 7;
      If Ty = 1 Then DirKind[DirCnt] := 1
      Else If Ty = 3 Then DirKind[DirCnt] := 2
      Else If Ty = 4 Then DirKind[DirCnt] := 3
      Else DirKind[DirCnt] := 0;
      Inc(DirCnt);
    End;
  End;
End;

{ entree d'un fichier ferme dont le nom correspond au motif (-1 : aucune) }
Function D64Find(Pat : String) : LongInt;
Var I, K : LongInt;
Begin
  D64Find := -1;
  D64Entries(False);
  For I := 0 To EntCnt - 1 Do
  Begin
    K := EntOfs[I];
    If ((D64^[K + 2] And $07) <> 0) And NameMatch(Pat, EntName(K)) Then
    Begin
      D64Find := K;
      Exit;
    End;
  End;
End;

{ lit le fichier de l'entree K dans FileBuf ; rend la taille }
Function D64ReadEnt(K : LongInt) : LongInt;
Var T, S, O, I, M, L, N : LongInt;
Begin
  L := 0; N := 0;
  T := D64^[K + 3]; S := D64^[K + 4];
  While D64Ok(T, S) And (N < 800) Do
  Begin
    O := D64Ofs(T, S);
    If D64^[O] = 0 Then M := D64^[O + 1] - 1 Else M := 254;
    If M > 254 Then M := 254;
    For I := 0 To M - 1 Do
      If L < MaxFile Then
      Begin
        FileBuf[L] := D64^[O + 2 + I];
        Inc(L);
      End;
    If D64^[O] = 0 Then Break;
    T := D64^[O]; S := D64^[O + 1];
    Inc(N);
  End;
  D64ReadEnt := L;
End;

{ lit le fichier Pat de l'image dans FileBuf ; rend la taille ou -1 }
Function D64Read(Pat : String) : LongInt;
Var K : LongInt;
Begin
  D64Read := -1;
  K := D64Find(Pat);
  If K < 0 Then Exit;
  D64Kind := D64^[K + 2] And 7;
  D64Read := D64ReadEnt(K);
End;

{ --- BAM --- }

Function BamPos(T : LongInt) : LongInt;
Begin
  If T <= 35 Then BamPos := D64Ofs(18, 0) + 4 * T
  Else BamPos := D64Ofs(18, 0) + $C0 + 4 * (T - 36);
End;

Function BamIsFree(T, S : LongInt) : Boolean;
Begin
  BamIsFree := (D64^[BamPos(T) + 1 + S Shr 3] And (1 Shl (S And 7))) <> 0;
End;

Procedure BamCount(T : LongInt);
Var S, N : LongInt;
Begin
  N := 0;
  For S := 0 To SecCount(T) - 1 Do
    If BamIsFree(T, S) Then Inc(N);
  D64^[BamPos(T)] := N;
End;

Procedure BamSet(T, S : LongInt; Free : Boolean);
Var P : LongInt;
Begin
  P := BamPos(T) + 1 + S Shr 3;
  If Free Then D64^[P] := D64^[P] Or (1 Shl (S And 7))
  Else D64^[P] := D64^[P] And Not (1 Shl (S And 7));
  BamCount(T);
End;

{ blocs libres (hors piste 18), comme la ligne BLOCKS FREE du 1541 }
Function D64FreeBlocks : LongInt;
Var T, N : LongInt;
Begin
  N := 0;
  For T := 1 To D64Tracks Do
    If T <> 18 Then Inc(N, D64^[BamPos(T)]);
  D64FreeBlocks := N;
End;

{ prend le premier secteur libre de la piste T a partir de S (en tournant) }
Function AllocIn(T : LongInt; Var S : LongInt) : Boolean;
Var D, M : LongInt;
Begin
  AllocIn := False;
  M := SecCount(T);
  If S >= M Then S := 0;
  For D := 0 To M - 1 Do
  Begin
    If BamIsFree(T, S) Then
    Begin
      BamSet(T, S, False);
      AllocIn := True;
      Exit;
    End;
    Inc(S);
    If S >= M Then S := 0;
  End;
End;

{ premier secteur d'un fichier : piste la plus proche du repertoire }
Function AllocFirst(Var T, S : LongInt) : Boolean;
Var D : LongInt;
Begin
  AllocFirst := True;
  For D := 1 To D64Tracks Do
  Begin
    T := 18 - D; S := 0;
    If T >= 1 Then
      If AllocIn(T, S) Then Exit;
    T := 18 + D; S := 0;
    If T <= D64Tracks Then
      If AllocIn(T, S) Then Exit;
  End;
  AllocFirst := False;
End;

{ secteur a 10 de distance du precedent sur la piste T (au tour suivant,
  un de moins, comme le DOS du 1541) }
Function Interl(S, T : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := S + 10;
  If N >= SecCount(T) Then
  Begin
    N := N - SecCount(T);
    If N <> 0 Then Dec(N);
  End;
  Interl := N;
End;

{ secteur suivant : sur la meme piste, puis sur les pistes en s'eloignant
  du repertoire, puis sur l'autre moitie du disque ; le secteur de depart
  est calcule pour chaque piste (resultat identique a c1541 de VICE) }
Function AllocNext(Var T, S : LongInt) : Boolean;
Var N, Tr, P : LongInt;
Begin
  AllocNext := True;
  P := S;
  N := Interl(P, T);
  If AllocIn(T, N) Then
  Begin
    S := N;
    Exit;
  End;
  If T < 18 Then
  Begin
    For Tr := T - 1 DownTo 1 Do
    Begin
      S := Interl(P, Tr);
      If AllocIn(Tr, S) Then Begin T := Tr; Exit; End;
    End;
    For Tr := 19 To D64Tracks Do
    Begin
      S := Interl(P, Tr);
      If AllocIn(Tr, S) Then Begin T := Tr; Exit; End;
    End;
  End
  Else
  Begin
    For Tr := T + 1 To D64Tracks Do
    Begin
      S := Interl(P, Tr);
      If AllocIn(Tr, S) Then Begin T := Tr; Exit; End;
    End;
    For Tr := 17 DownTo 1 Do
    Begin
      S := Interl(P, Tr);
      If AllocIn(Tr, S) Then Begin T := Tr; Exit; End;
    End;
  End;
  AllocNext := False;
End;

{ libere la chaine de secteurs qui commence en T/S }
Procedure FreeChain(T, S : LongInt);
Var O, N : LongInt;
Begin
  N := 0;
  While D64Ok(T, S) And (T <> 18) And (N < 800) Do
  Begin
    If BamIsFree(T, S) Then Exit;
    BamSet(T, S, True);
    O := D64Ofs(T, S);
    T := D64^[O]; S := D64^[O + 1];
    Inc(N);
  End;
End;

{ ecriture de l'image dans le fichier de l'hote ; Faux si impossible }
Function D64Flush : Boolean;
Var Tmp : String;
Begin
  D64Flush := False;
  If D64Name = '' Then Exit;
  Tmp := Copy(D64Name, 1, Length(D64Name) - 1) + '$';
  If HostWriteMem(Tmp, LongInt(D64), D64Len) <> D64Len Then
  Begin
    HostDelete(Tmp);
    D64HostRo := True;
    Exit;
  End;
  HostDelete(D64Name);
  If Not HostRename(Tmp, D64Name) Then
  Begin
    { renommage refuse : ecriture directe }
    If HostWriteMem(D64Name, LongInt(D64), D64Len) <> D64Len Then Exit;
    HostDelete(Tmp);
  End;
  D64Flush := True;
End;

{ l'image peut-elle etre modifiee ? (sinon 26, WRITE PROTECT ON) }
Function D64CanWrite : Boolean;
Begin
  D64CanWrite := (D64 <> Nil) And Not D64WP And Not D64HostRo;
  If D64WP Or D64HostRo Then DiskStatus := '26,WRITE PROTECT ON,18,00';
End;

{ fin d'une modification : recopie dans le fichier de l'hote }
Procedure D64Done;
Begin
  If Not D64Flush Then DiskStatus := '25,WRITE ERROR,18,00';
End;

{ entree libre du repertoire (un secteur de plus sur la piste 18 au
  besoin, entrelacement 3) ; -1 : repertoire plein }
Function DirSlot : LongInt;
Var T, S, O, I, K, N, Ns : LongInt;
Begin
  DirSlot := -1;
  T := 18; S := 1; N := 0; O := 0;
  While D64Ok(T, S) And (N < 19) Do
  Begin
    O := D64Ofs(T, S);
    For I := 0 To 7 Do
    Begin
      K := O + I * 32;
      If D64^[K + 2] = 0 Then
      Begin
        DirSlot := K;
        Exit;
      End;
    End;
    If D64^[O] = 0 Then Break;
    T := D64^[O]; S := D64^[O + 1];
    Inc(N);
  End;
  If (N >= 18) Or (T <> 18) Then Exit;
  Ns := S + 3;
  If Ns >= 19 Then
  Begin
    Ns := Ns - 19;
    If Ns <> 0 Then Dec(Ns);
  End;
  If Not AllocIn(18, Ns) Then Exit;
  D64^[O] := 18; D64^[O + 1] := Ns;
  K := D64Ofs(18, Ns);
  For I := 0 To 255 Do D64^[K + I] := 0;
  D64^[K + 1] := $FF;
  DirSlot := K;
End;

{ nom d'un fichier dans l'entree K (16 caracteres, $A0 de remplissage) }
Procedure PutName(K : LongInt; Nm : String);
Var J : LongInt;
Begin
  For J := 0 To 15 Do
    If J < Length(Nm) Then D64^[K + J] := Ord(Nm[J + 1]) Else D64^[K + J] := $A0;
End;

{ ecrit FileBuf[0..N-1] dans l'image sous le nom Nm (type $81 SEQ, $82
  PRG, $83 USR) ; Faux et DiskStatus en cas d'erreur }
Function D64Write(Nm : String; Typ, N : LongInt) : Boolean;
Var Blocks, K, T, S, Ft, Fs, P, O, M, I, Nt, Ns, Cnt : LongInt;
Begin
  D64Write := False;
  If Nm = '' Then
  Begin
    DiskStatus := '34,SYNTAX ERROR,00,00';
    Exit;
  End;
  If Length(Nm) > 16 Then Nm := Copy(Nm, 1, 16);
  Blocks := (N + 253) Div 254;
  If Blocks = 0 Then Blocks := 1;
  If Blocks > D64FreeBlocks Then
  Begin
    DiskStatus := '72,DISK FULL,00,00';
    Exit;
  End;
  K := DirSlot;
  If K < 0 Then
  Begin
    DiskStatus := '72,DISK FULL,00,00';
    Exit;
  End;
  If Not AllocFirst(T, S) Then
  Begin
    DiskStatus := '72,DISK FULL,00,00';
    Exit;
  End;
  Ft := T; Fs := S; P := 0; Cnt := 1;
  Repeat
    O := D64Ofs(T, S);
    M := N - P;
    If M > 254 Then M := 254;
    For I := 0 To 253 Do
      If I < M Then D64^[O + 2 + I] := FileBuf[P + I] Else D64^[O + 2 + I] := 0;
    Inc(P, M);
    If P >= N Then
    Begin
      D64^[O] := 0;
      D64^[O + 1] := M + 1;
    End
    Else
    Begin
      Nt := T; Ns := S;
      If Not AllocNext(Nt, Ns) Then
      Begin
        { ne devrait pas arriver (place verifiee) }
        D64^[O] := 0; D64^[O + 1] := M + 1;
        FreeChain(Ft, Fs);
        DiskStatus := '72,DISK FULL,00,00';
        Exit;
      End;
      D64^[O] := Nt; D64^[O + 1] := Ns;
      T := Nt; S := Ns;
      Inc(Cnt);
    End;
  Until P >= N;
  D64^[K + 2] := Typ;
  D64^[K + 3] := Ft; D64^[K + 4] := Fs;
  PutName(K + 5, Nm);
  For I := 21 To 29 Do D64^[K + I] := 0;
  D64^[K + 30] := Cnt And $FF; D64^[K + 31] := Cnt Shr 8;
  DiskStatus := '00, OK,00,00';
  D64Write := True;
End;

{ efface l'entree K (blocs rendus a la BAM) }
Procedure D64Scratch(K : LongInt);
Begin
  FreeChain(D64^[K + 3], D64^[K + 4]);
  D64^[K + 2] := 0;
End;

{ BAM et repertoire neufs ; Id = '' : garde l'identificateur (N:NOM) }
Procedure D64Format(Nm, Id : String);
Var T, S, B, I, Err : LongInt; OldId : String[2];
Begin
  B := D64Ofs(18, 0);
  OldId := Chr(D64^[B + $A2]) + Chr(D64^[B + $A3]);
  If Id <> '' Then
  Begin
    { formatage complet : toutes les pistes remises a zero }
    For I := 0 To D64Ofs(D64Tracks + 1, 0) - 1 Do D64^[I] := 0;
    Err := D64Ofs(D64Tracks + 1, 0);
    For I := Err To D64Len - 1 Do D64^[I] := 1;
  End
  Else Id := OldId;
  While Length(Id) < 2 Do Id := Id + ' ';
  For I := 0 To 255 Do D64^[B + I] := 0;
  D64^[B] := 18; D64^[B + 1] := 1; D64^[B + 2] := $41;
  For T := 1 To D64Tracks Do
  Begin
    For S := 0 To SecCount(T) - 1 Do BamSet(T, S, True);
  End;
  BamSet(18, 0, False);
  BamSet(18, 1, False);
  PutName(B + $90, Nm);
  D64^[B + $A0] := $A0; D64^[B + $A1] := $A0;
  D64^[B + $A2] := Ord(Id[1]); D64^[B + $A3] := Ord(Id[2]);
  D64^[B + $A4] := $A0; D64^[B + $A5] := Ord('2'); D64^[B + $A6] := Ord('A');
  For I := $A7 To $AA Do D64^[B + I] := $A0;
  I := D64Ofs(18, 1);
  For S := 0 To 255 Do D64^[I + S] := 0;
  D64^[I + 1] := $FF;
End;

{ V : BAM refaite d'apres le repertoire, fichiers non fermes effaces }
Procedure D64Validate;
Var T, S, I, K, O, N : LongInt;
Begin
  For T := 1 To D64Tracks Do
    For S := 0 To SecCount(T) - 1 Do BamSet(T, S, True);
  BamSet(18, 0, False);
  T := 18; S := 1; N := 0;
  While D64Ok(T, S) And (N < 19) Do
  Begin
    BamSet(T, S, False);
    O := D64Ofs(T, S);
    T := D64^[O]; S := D64^[O + 1];
    If T <> 18 Then Break;
    Inc(N);
  End;
  D64Entries(False);
  For I := 0 To EntCnt - 1 Do
  Begin
    K := EntOfs[I];
    If (D64^[K + 2] And $80) = 0 Then D64^[K + 2] := 0
    Else
    Begin
      T := D64^[K + 3]; S := D64^[K + 4]; N := 0;
      While D64Ok(T, S) And (N < 800) Do
      Begin
        If Not BamIsFree(T, S) Then Break;
        BamSet(T, S, False);
        O := D64Ofs(T, S);
        T := D64^[O]; S := D64^[O + 1];
        Inc(N);
      End;
    End;
  End;
End;

{ analyseur de l'image (C64 /TEST) : repertoire, chaines de secteurs,
  nombre de blocs, BAM ; rend '' si l'image est coherente }
Function D64Check : String;
Var Used : Array[0..767] Of Byte;
    T, S, O, K, I, N, Cnt, Idx, Nd : LongInt; E : String;

  Function SecIdx(Tr, Se : LongInt) : LongInt;
  Begin
    SecIdx := D64Ofs(Tr, Se) Div 256;
  End;

Begin
  E := '';
  For I := 0 To 767 Do Used[I] := 0;
  Used[SecIdx(18, 0)] := 1;
  T := 18; S := 1; Nd := 0;
  While (T <> 0) And (E = '') Do
  Begin
    If Not D64Ok(T, S) Or (T <> 18) Or (Nd > 18) Then E := 'repertoire ' + IStr(T) + '/' + IStr(S)
    Else
    Begin
      Idx := SecIdx(T, S);
      If Used[Idx] <> 0 Then E := 'repertoire en boucle';
      Used[Idx] := 1;
      O := D64Ofs(T, S);
      For I := 0 To 7 Do
      Begin
        K := O + I * 32;
        If (E = '') And (D64^[K + 2] <> 0) Then
        Begin
          If (D64^[K + 2] And $80) = 0 Then E := EntName(K) + ' non ferme';
          T := D64^[K + 3]; S := D64^[K + 4]; Cnt := 0;
          While E = '' Do
          Begin
            If Not D64Ok(T, S) Or (T = 18) Then
            Begin
              E := EntName(K) + ' : secteur ' + IStr(T) + '/' + IStr(S);
              Break;
            End;
            Idx := SecIdx(T, S);
            If Used[Idx] <> 0 Then
            Begin
              E := EntName(K) + ' : ' + IStr(T) + '/' + IStr(S) + ' deja pris';
              Break;
            End;
            Used[Idx] := 2;
            Inc(Cnt);
            N := D64Ofs(T, S);
            If D64^[N] = 0 Then Break;
            T := D64^[N]; S := D64^[N + 1];
          End;
          If (E = '') And (Cnt <> D64^[K + 30] + D64^[K + 31] * 256) Then
            E := EntName(K) + ' : ' + IStr(Cnt) + ' blocs';
        End;
      End;
      T := D64^[O]; S := D64^[O + 1];
      Inc(Nd);
    End;
  End;
  { BAM : un secteur est libre si et seulement s'il n'est pas utilise }
  If E = '' Then
    For T := 1 To D64Tracks Do
    Begin
      N := 0;
      For S := 0 To SecCount(T) - 1 Do
      Begin
        If BamIsFree(T, S) Then Inc(N);
        If (E = '') And (BamIsFree(T, S) = (Used[SecIdx(T, S)] <> 0)) Then
          E := 'BAM ' + IStr(T) + '/' + IStr(S);
      End;
      If (E = '') And (N <> D64^[BamPos(T)]) Then E := 'compte de la piste ' + IStr(T);
    End;
  D64Check := E;
End;

{ image vide neuve (35 pistes) dans D64Img : pour Fichier, Nouvelle image }
Procedure D64Blank(Nm, Id : String);
Begin
  D64 := @D64Img;
  D64Len := 174848;
  D64Tracks := 35;
  D64Format(Nm, Id);
End;

{ --- canal de commande du lecteur (15) --- }

Function Two(N : LongInt) : String;
Begin
  If N < 10 Then Two := '0' + IStr(N) Else Two := IStr(N);
End;

{ retire le numero de lecteur d'un nom ("0:NOM" -> "NOM") }
Function NoDrive(S : String) : String;
Begin
  If (Length(S) >= 2) And (S[2] = ':') And (S[1] In ['0', '1']) Then S := Copy(S, 3, 255);
  If (S <> '') And (S[1] = ':') Then S := Copy(S, 2, 255);
  NoDrive := S;
End;

{ fichier du dossier de l'hote : 0 PRG, 1 SEQ, -1 absent }
Function HostKind(Nm : String) : LongInt;
Begin
  HostKind := -1;
  If HostReadFile(HdDir + HostName(Nm, 0)) >= 0 Then HostKind := 0
  Else If HostReadFile(HdDir + HostName(Nm, 1)) >= 0 Then HostKind := 1;
End;

{ S:NOM1,NOM2... : effacer (jokers * et ?) }
Procedure CmdScratch(Arg : String);
Var N, K, I, E, Ty : LongInt; A : String;
Begin
  If Arg = '' Then
  Begin
    DiskStatus := '34,SYNTAX ERROR,00,00';
    Exit;
  End;
  If (D64 <> Nil) And Not D64CanWrite Then Exit;
  N := 0;
  Repeat
    K := Pos(',', Arg);
    If K > 0 Then
    Begin
      A := Copy(Arg, 1, K - 1);
      Arg := Copy(Arg, K + 1, 255);
    End
    Else
    Begin
      A := Arg;
      Arg := '';
    End;
    A := NoDrive(A);
    If A <> '' Then
    Begin
      If D64 <> Nil Then
      Begin
        D64Entries(False);
        For I := 0 To EntCnt - 1 Do
        Begin
          E := EntOfs[I];
          Ty := D64^[E + 2];
          { les fichiers proteges (bit 6) ne sont pas effaces }
          If (Ty <> 0) And ((Ty And $40) = 0) And NameMatch(A, EntName(E)) Then
          Begin
            D64Scratch(E);
            Inc(N);
          End;
        End;
      End
      Else
      Begin
        HostList(A);
        For I := 0 To DirCnt - 1 Do
        Begin
          HostDelete(HdDir + HostName(DirNames[I], DirKind[I]));
          Inc(N);
        End;
      End;
    End;
  Until Arg = '';
  DiskStatus := '01, FILES SCRATCHED,' + Two(N) + ',00';
  If (D64 <> Nil) And (N > 0) Then D64Done;
End;

{ R:NOUVEAU=ANCIEN et C:NOUVEAU=ANCIEN (copie) }
Procedure CmdRename(Arg : String; Copie : Boolean);
Var Q, K, N, Ty : LongInt; A, B : String;
Begin
  Q := Pos('=', Arg);
  If Q = 0 Then
  Begin
    DiskStatus := '34,SYNTAX ERROR,00,00';
    Exit;
  End;
  A := NoDrive(Copy(Arg, 1, Q - 1));
  B := NoDrive(Copy(Arg, Q + 1, 255));
  If (A = '') Or (B = '') Or (Pos('*', A) > 0) Or (Pos('?', A) > 0) Then
  Begin
    DiskStatus := '33,SYNTAX ERROR,00,00';
    Exit;
  End;
  If D64 <> Nil Then
  Begin
    If Not D64CanWrite Then Exit;
    If D64Find(A) >= 0 Then
    Begin
      DiskStatus := '63,FILE EXISTS,00,00';
      Exit;
    End;
    K := D64Find(B);
    If K < 0 Then
    Begin
      DiskStatus := '62,FILE NOT FOUND,00,00';
      Exit;
    End;
    If Copie Then
    Begin
      Ty := D64^[K + 2] And $87;
      N := D64ReadEnt(K);
      If Not D64Write(A, Ty, N) Then Exit;
    End
    Else
    Begin
      If Length(A) > 16 Then A := Copy(A, 1, 16);
      PutName(K + 5, A);
    End;
    DiskStatus := '00, OK,00,00';
    D64Done;
  End
  Else
  Begin
    If HostKind(A) >= 0 Then
    Begin
      DiskStatus := '63,FILE EXISTS,00,00';
      Exit;
    End;
    Ty := HostKind(B);
    If Ty < 0 Then
    Begin
      DiskStatus := '62,FILE NOT FOUND,00,00';
      Exit;
    End;
    If Copie Then
    Begin
      N := HostReadFile(HdDir + HostName(B, Ty));
      If HostWriteFile(HdDir + HostName(A, Ty), N) <> N Then DiskStatus := '25,WRITE ERROR,00,00';
    End
    Else If Not HostRename(HdDir + HostName(B, Ty), HdDir + HostName(A, Ty)) Then
      DiskStatus := '25,WRITE ERROR,00,00';
  End;
End;

{ execute une commande du lecteur (OPEN 15,8,15,"..." ou PRINT#15) }
Procedure DiskCommand(C : String);
Var P, K : LongInt; Arg, Nm, Id : String;
Begin
  While (C <> '') And ((C[Length(C)] = #13) Or (C[Length(C)] = ' ')) Do Delete(C, Length(C), 1);
  If C = '' Then Exit;
  DiskStatus := '00, OK,00,00';
  P := Pos(':', C);
  If P > 0 Then Arg := Copy(C, P + 1, 255) Else Arg := '';
  Case UpCase(C[1]) Of
    'S' : CmdScratch(Arg);
    'R' : CmdRename(Arg, False);
    'C' : CmdRename(Arg, True);
    'N' :
    Begin
      K := Pos(',', Arg);
      If K > 0 Then
      Begin
        Nm := Copy(Arg, 1, K - 1);
        Id := Copy(Arg, K + 1, 2);
        If Id = '' Then Id := '  ';
      End
      Else
      Begin
        Nm := Arg;
        Id := '';
      End;
      If Nm = '' Then DiskStatus := '34,SYNTAX ERROR,00,00'
      Else If D64 <> Nil Then
      Begin
        If D64CanWrite Then
        Begin
          D64Format(Nm, Id);
          D64Done;
        End;
      End;
      { le dossier de l'hote (sans image) n'est jamais efface }
    End;
    'V' :
      If D64 <> Nil Then
        If D64CanWrite Then
        Begin
          D64Validate;
          D64Done;
        End;
    'I' : ;
    'U' :
      If (Length(C) >= 2) And (UpCase(C[2]) In ['J', 'I', ':', ';']) Then
        DiskStatus := '73,OS2-ZERO DOS V2.6 1541,00,00'
      Else DiskStatus := '31,SYNTAX ERROR,00,00';
  Else
    DiskStatus := '31,SYNTAX ERROR,00,00';
  End;
End;

{ --- repertoire "$" en programme BASIC --- }

Procedure DirLine(Var P : LongInt; Num : LongInt; S : String);
Var I : LongInt;
Begin
  FileBuf[P] := 1; FileBuf[P + 1] := 1;
  FileBuf[P + 2] := Num And $FF; FileBuf[P + 3] := Num Shr 8;
  Inc(P, 4);
  For I := 1 To Length(S) Do
  Begin
    FileBuf[P] := Ord(S[I]);
    Inc(P);
  End;
  FileBuf[P] := 0;
  Inc(P);
End;

Function DirProgram : LongInt;
Var P, I, Free, Used : LongInt; S, Hd, Id : String; Q : String[3];
Begin
  If D64 <> Nil Then
  Begin
    D64List;
    Hd := '';
    I := D64Ofs(18, 0);
    For P := 0 To 15 Do
      If D64^[I + $90 + P] <> $A0 Then Hd := Hd + Chr(D64^[I + $90 + P]);
    Id := Chr(D64^[I + $A2]) + Chr(D64^[I + $A3]) + ' ' + Chr(D64^[I + $A5]) + Chr(D64^[I + $A6]);
  End
  Else
  Begin
    HostList('*');
    Hd := 'OS2-ZERO C64';
    Id := '00 2A';
  End;
  While Length(Hd) < 16 Do Hd := Hd + ' ';
  FileBuf[0] := $01; FileBuf[1] := $04;
  P := 2;
  DirLine(P, 0, #18'"' + Hd + '" ' + Id);
  Used := 0;
  For I := 0 To DirCnt - 1 Do
  Begin
    Str(DirSizes[I], S);
    Inc(Used, DirSizes[I]);
    S := '';
    While Length(S) + Length(IStr(DirSizes[I])) < 4 Do S := S + ' ';
    Case DirKind[I] Of
      1 : Q := 'SEQ';
      2 : Q := 'USR';
      3 : Q := 'REL';
    Else
      Q := 'PRG';
    End;
    S := S + '"' + DirNames[I] + '"';
    While Length(S) < 21 Do S := S + ' ';
    DirLine(P, DirSizes[I], S + Q);
    If P > MaxFile - 200 Then Break;
  End;
  { image : blocs libres de la BAM ; dossier : 664 moins les blocs pris }
  If D64 <> Nil Then Free := D64FreeBlocks
  Else Free := 664 - Used;
  If Free < 0 Then Free := 0;
  DirLine(P, Free, 'BLOCKS FREE.');
  FileBuf[P] := 0; FileBuf[P + 1] := 0;
  DirProgram := P + 2;
End;

{ fichier de nom (PETSCII) Nm : dans l'image montee, sinon le dossier }
Function FindRead(Nm : String; Var Kind : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  FindRead := -1;
  Kind := 0;
  If Nm = '' Then Exit;
  If (Length(Nm) >= 2) And (Nm[2] = ':') Then Nm := Copy(Nm, 3, 255);
  If (Length(Nm) >= 3) And (Nm[1] In ['0'..'9']) And (Nm[2] = ':') Then Nm := Copy(Nm, 3, 255);
  I := Pos(',', Nm);
  If I > 0 Then Nm := Copy(Nm, 1, I - 1);
  If Nm = '$' Then
  Begin
    FindRead := DirProgram;
    Exit;
  End;
  If D64 <> Nil Then
  Begin
    N := D64Read(Nm);
    If (N >= 0) And (D64Kind = 1) Then Kind := 1;
    FindRead := N;
    Exit;
  End;
  If (Pos('*', Nm) = 0) And (Pos('?', Nm) = 0) Then
  Begin
    N := HostReadFile(HdDir + HostName(Nm, 0));
    If N < 0 Then
    Begin
      N := HostReadFile(HdDir + HostName(Nm, 1));
      Kind := 1;
    End;
    FindRead := N;
    Exit;
  End;
  HostList(Nm);
  For I := 0 To DirCnt - 1 Do
  Begin
    N := HostReadFile(HdDir + HostName(DirNames[I], DirKind[I]));
    If N >= 0 Then
    Begin
      Kind := DirKind[I];
      FindRead := N;
      Exit;
    End;
  End;
End;

Function FName : String;
Var S : String; I, N, A : LongInt;
Begin
  N := HReg[8];
  A := HReg[9] + HReg[10] * 256;
  S := '';
  For I := 0 To N - 1 Do S := S + Chr(Rd((A + I) And $FFFF));
  FName := S;
End;

Procedure SetSt(V : LongInt);
Begin
  HReg[13] := V;
End;

{ LOAD et VERIFY : N octets dans FileBuf (adresse en tete) }
Function DoHostLoad(N, Sa, Adr, Verify : LongInt; Var EndA : LongInt) : LongInt;
Var A, I : LongInt;
Begin
  DoHostLoad := 0;
  If N < 2 Then
  Begin
    DoHostLoad := 4;
    Exit;
  End;
  If Sa = 0 Then A := Adr Else A := FileBuf[0] + FileBuf[1] * 256;
  SetSt($40);
  For I := 2 To N - 1 Do
  Begin
    If Verify <> 0 Then
    Begin
      If Rd(A) <> FileBuf[I] Then SetSt($50);
    End
    Else Ram[A] := FileBuf[I];
    A := (A + 1) And $FFFF;
  End;
  EndA := A;
  DiskStatus := '00, OK,00,00';
End;

Function DoHostSave(Nm : String; A, E : LongInt) : LongInt;
Var N, K, Old : LongInt; Repl : Boolean;
Begin
  DoHostSave := 0;
  Repl := False;
  If (Length(Nm) > 1) And (Nm[1] = '@') Then
  Begin
    Nm := Copy(Nm, 2, 255);
    Repl := True;
  End;
  Nm := NoDrive(Nm);
  K := Pos(',', Nm);
  If K > 0 Then Nm := Copy(Nm, 1, K - 1);
  { dossier de l'hote : NOM.PRG existe deja (avant de remplir FileBuf) }
  If (D64 = Nil) And (Not Repl) And (HostKind(Nm) = 0) Then
  Begin
    DiskStatus := '63,FILE EXISTS,00,00';
    DiskErrSet;
    Exit;
  End;
  FileBuf[0] := A And $FF; FileBuf[1] := A Shr 8;
  N := 2;
  While (A <> E) And (N < MaxFile) Do
  Begin
    FileBuf[N] := Rd(A);
    A := (A + 1) And $FFFF;
    Inc(N);
  End;
  If D64 <> Nil Then
  Begin
    { comme sur le C64, une erreur du lecteur n'arrete pas SAVE : elle se
      lit sur le canal 15 (et le voyant du lecteur clignote) }
    If Not D64CanWrite Then Begin DiskErrSet; Exit; End;
    Old := D64Find(Nm);
    If (Old >= 0) And Not Repl Then
    Begin
      DiskStatus := '63,FILE EXISTS,00,00';
      DiskErrSet;
      Exit;
    End;
    If Old >= 0 Then
    Begin
      If (N + 253) Div 254 > D64FreeBlocks + D64^[Old + 30] + D64^[Old + 31] * 256 Then
      Begin
        DiskStatus := '72,DISK FULL,00,00';
        DiskErrSet;
        Exit;
      End;
      D64Scratch(Old);
    End;
    If D64Write(Nm, $82, N) Then D64Done Else DiskErrSet;
    If DiskBad Then DiskErrSet;
    Exit;
  End;
  If HostWriteFile(HdDir + HostName(Nm, 0), N) <> N Then
  Begin
    DiskStatus := '25,WRITE ERROR,00,00';
    DiskErrSet;
  End
  Else DiskStatus := '00, OK,00,00';
End;

{ --- canaux (OPEN, CHKIN, CHKOUT, octets) --- }

Function ChanOf(L : LongInt) : LongInt;
Var I : LongInt;
Begin
  ChanOf := -1;
  For I := 0 To 9 Do
    If Chan[I].Used And (Chan[I].Lfn = L) Then ChanOf := I;
End;

Procedure ChanAlloc(I, N : LongInt);
Begin
  If Chan[I].Buf <> Nil Then FreeMem(Chan[I].Buf, Chan[I].Cap);
  If N < 256 Then N := 256;
  GetMem(Chan[I].Buf, N);
  Chan[I].Cap := N;
End;

Procedure StatusText(I : LongInt);
Var K : LongInt;
Begin
  ChanAlloc(I, 64);
  For K := 1 To Length(DiskStatus) Do Chan[I].Buf^[K - 1] := Ord(DiskStatus[K]);
  Chan[I].Buf^[Length(DiskStatus)] := 13;
  Chan[I].Len := Length(DiskStatus) + 1;
  Chan[I].Pos := 0;
End;

{ le message des canaux de commande sera relu (etat courant) }
Procedure StatusStale;
Var I : LongInt;
Begin
  For I := 0 To 9 Do
    If Chan[I].Used And (Chan[I].Mode = 2) Then Chan[I].Pos := Chan[I].Len;
End;

{ commande du canal 15 recue en entier }
Procedure CmdFlush;
Begin
  If CmdStr = '' Then Exit;
  DiskCommand(CmdStr);
  CmdStr := '';
  If DiskBad Then DiskErrSet;
  StatusStale;
End;

Function HostOpen : LongInt;
Var I, N, Kind, K, Old : LongInt; Nm, Md, Opt : String;
Begin
  HostOpen := 0;
  I := 0;
  While (I < 10) And Chan[I].Used Do Inc(I);
  If I >= 10 Then
  Begin
    HostOpen := 1;
    Exit;
  End;
  Chan[I].Used := True;
  Chan[I].Lfn := HReg[11];
  Chan[I].Dev := HReg[7];
  Chan[I].Sa := HReg[6] And $0F;
  Chan[I].Pos := 0;
  Chan[I].Len := 0;
  Chan[I].Typ := $81;
  Chan[I].Repl := False;
  Nm := FName;
  Chan[I].Name := Nm;
  If Chan[I].Dev = 4 Then
  Begin
    Chan[I].Mode := 1;
    ChanAlloc(I, 4096);
    Exit;
  End;
  If (Chan[I].Sa = 15) Or (HReg[6] = $FF) And (Nm = '') Then
  Begin
    Chan[I].Mode := 2;
    ChanAlloc(I, 64);
    CmdStr := Nm;
    CmdFlush;
    Chan[I].Pos := 0;
    Chan[I].Len := 0;
    Exit;
  End;
  { NOM,type,mode : type S, P, U ; mode R, W, A }
  Md := 'R';
  If Chan[I].Sa = 1 Then
  Begin
    Md := 'W';
    Chan[I].Typ := $82;
  End;
  K := Pos(',', Nm);
  If K > 0 Then
  Begin
    Opt := Copy(Nm, K, 255);
    Nm := Copy(Nm, 1, K - 1);
    If Pos(',P', Opt) > 0 Then Chan[I].Typ := $82;
    If Pos(',U', Opt) > 0 Then Chan[I].Typ := $83;
    If Pos(',S', Opt) > 0 Then Chan[I].Typ := $81;
    If Pos(',W', Opt) > 0 Then Md := 'W';
    If Pos(',A', Opt) > 0 Then Md := 'A';
    If Pos(',R', Opt) > 0 Then Md := 'R';
  End;
  If (Length(Nm) > 1) And (Nm[1] = '@') Then
  Begin
    Nm := Copy(Nm, 2, 255);
    If Md = 'W' Then Chan[I].Repl := True;
  End;
  Nm := NoDrive(Nm);
  Chan[I].Name := Nm;
  If Md = 'R' Then
  Begin
    Chan[I].Mode := 0;
    N := FindRead(Nm, Kind);
    If N < 0 Then
    Begin
      Chan[I].Used := False;
      DiskStatus := '62,FILE NOT FOUND,00,00';
      DiskErrSet;
      HostOpen := 4;
      Exit;
    End;
    ChanAlloc(I, N);
    For K := 0 To N - 1 Do Chan[I].Buf^[K] := FileBuf[K];
    Chan[I].Len := N;
    DiskStatus := '00, OK,00,00';
    Exit;
  End;
  { ecriture : les erreurs du lecteur laissent le canal ouvert, mais ce
    qui y est ecrit est perdu (comme sur le C64) }
  Chan[I].Mode := 1;
  ChanAlloc(I, 4096);
  DiskStatus := '00, OK,00,00';
  If D64 <> Nil Then
  Begin
    If Not D64CanWrite Then
    Begin
      Chan[I].Mode := 3;
      DiskErrSet;
      Exit;
    End;
    Old := D64Find(Nm);
  End
  Else
  Begin
    Old := HostKind(Nm);
    If (Old >= 0) And (Old <> Ord(Chan[I].Typ = $81)) And (Md = 'A') Then Old := -1;
  End;
  If Md = 'A' Then
  Begin
    If Old < 0 Then
    Begin
      Chan[I].Mode := 3;
      DiskStatus := '62,FILE NOT FOUND,00,00';
      DiskErrSet;
      Exit;
    End;
    If D64 <> Nil Then
    Begin
      Chan[I].Typ := D64^[Old + 2] And $87;
      N := D64ReadEnt(Old);
    End
    Else N := HostReadFile(HdDir + HostName(Nm, Old));
    If N > 0 Then
    Begin
      ChanAlloc(I, N + 4096);
      For K := 0 To N - 1 Do Chan[I].Buf^[K] := FileBuf[K];
      Chan[I].Len := N;
    End;
    Chan[I].Repl := True;
  End
  Else If (Old >= 0) And Not Chan[I].Repl Then
  Begin
    Chan[I].Mode := 3;
    DiskStatus := '63,FILE EXISTS,00,00';
    DiskErrSet;
  End;
End;

Procedure HostClose;
Var I, K, Kind, Old : LongInt; Path : String;
Begin
  I := ChanOf(HReg[11]);
  If I < 0 Then Exit;
  If Chan[I].Mode = 2 Then CmdFlush;
  If Chan[I].Mode = 1 Then
  Begin
    For K := 0 To Chan[I].Len - 1 Do
      If K < MaxFile Then FileBuf[K] := Chan[I].Buf^[K];
    If Chan[I].Dev = 4 Then
    Begin
      { imprimante : le texte s'ajoute a IMPRIM.TXT }
      For K := 0 To Chan[I].Len - 1 Do
        If FileBuf[K] = 13 Then FileBuf[K] := 10;
      HostAppendFile(HdDir + 'IMPRIM.TXT', Chan[I].Len);
    End
    Else If D64 <> Nil Then
    Begin
      { image : le fichier est ecrit a la fermeture, puis l'image est
        recopiee dans le fichier de l'hote }
      If D64CanWrite Then
      Begin
        DiskStatus := '00, OK,00,00';
        Old := D64Find(Chan[I].Name);
        If (Old >= 0) And Chan[I].Repl Then
        Begin
          If (Chan[I].Len + 253) Div 254 > D64FreeBlocks + D64^[Old + 30] + D64^[Old + 31] * 256 Then
            DiskStatus := '72,DISK FULL,00,00'
          Else
          Begin
            D64Scratch(Old);
            Old := -1;
          End;
        End;
        If Old >= 0 Then
        Begin
          If Not DiskBad Then DiskStatus := '63,FILE EXISTS,00,00';
        End
        Else If D64Write(Chan[I].Name, Chan[I].Typ, Chan[I].Len) Then D64Done;
      End;
      If DiskBad Then DiskErrSet;
    End
    Else
    Begin
      If Chan[I].Typ = $81 Then Kind := 1 Else Kind := 0;
      Path := HdDir + HostName(Chan[I].Name, Kind);
      If HostWriteFile(Path, Chan[I].Len) <> Chan[I].Len Then
      Begin
        DiskStatus := '25,WRITE ERROR,00,00';
        DiskErrSet;
      End;
    End;
  End;
  If ChIn = I Then ChIn := -1;
  If ChOut = I Then ChOut := -1;
  Chan[I].Used := False;
End;

Function HostByteIn : LongInt;
Var I : LongInt;
Begin
  HostByteIn := 13;
  SetSt(0);
  I := ChIn;
  If (I < 0) Or Not Chan[I].Used Then
  Begin
    SetSt($42);
    Exit;
  End;
  If (Chan[I].Mode = 2) And (Chan[I].Pos >= Chan[I].Len) Then
  Begin
    { canal 15 : le message du lecteur, puis 00, OK }
    StatusText(I);
    DiskStatus := '00, OK,00,00';
  End;
  If Chan[I].Pos >= Chan[I].Len Then
  Begin
    SetSt($42);
    Exit;
  End;
  HostByteIn := Chan[I].Buf^[Chan[I].Pos];
  Inc(Chan[I].Pos);
  If Chan[I].Pos >= Chan[I].Len Then SetSt($40);
End;

Procedure HostByteOut(V : LongInt);
Var I, K : LongInt; P : PBytes;
Begin
  SetSt(0);
  I := ChOut;
  If (I < 0) Or Not Chan[I].Used Then Exit;
  If Chan[I].Mode = 3 Then Exit;
  If Chan[I].Mode = 2 Then
  Begin
    { PRINT#15,"commande" : executee au retour chariot }
    If V = 13 Then CmdFlush
    Else If Length(CmdStr) < 250 Then CmdStr := CmdStr + Chr(V);
    Exit;
  End;
  If Chan[I].Len >= Chan[I].Cap Then
  Begin
    GetMem(P, Chan[I].Cap * 2);
    For K := 0 To Chan[I].Len - 1 Do P^[K] := Chan[I].Buf^[K];
    FreeMem(Chan[I].Buf, Chan[I].Cap);
    Chan[I].Buf := P;
    Chan[I].Cap := Chan[I].Cap * 2;
  End;
  Chan[I].Buf^[Chan[I].Len] := V;
  Inc(Chan[I].Len);
End;

Procedure HostCloseAll;
Var I : LongInt;
Begin
  For I := 0 To 9 Do
    If Chan[I].Used Then
    Begin
      HReg[11] := Chan[I].Lfn;
      HostClose;
    End;
  ChIn := -1;
  ChOut := -1;
End;

{ ecriture du registre de commande $DF00 }
Procedure HostCmd(C : LongInt);
Var N, Kind, E, A, I : LongInt;
Begin
  HReg[1] := 0;
  Case C Of
    HC_LOAD, HC_VERIFY :
    Begin
      N := FindRead(FName, Kind);
      If N < 0 Then
      Begin
        HReg[1] := 4;
        DiskStatus := '62,FILE NOT FOUND,00,00';
        Exit;
      End;
      E := 0;
      HReg[1] := DoHostLoad(N, HReg[6], HReg[2] + HReg[3] * 256, Ord(C = HC_VERIFY), E);
      HReg[2] := E And $FF;
      HReg[3] := E Shr 8;
    End;
    HC_SAVE :
    Begin
      A := HReg[2] + HReg[3] * 256;
      E := HReg[4] + HReg[5] * 256;
      HReg[1] := DoHostSave(FName, A, E);
    End;
    HC_OPEN : HReg[1] := HostOpen;
    HC_CLOSE : HostClose;
    HC_CHKIN :
    Begin
      I := ChanOf(HReg[11]);
      If I < 0 Then HReg[1] := 3
      Else If Chan[I].Mode = 1 Then HReg[1] := 6
      Else ChIn := I;
    End;
    HC_CHKOUT :
    Begin
      I := ChanOf(HReg[11]);
      If I < 0 Then HReg[1] := 3
      Else If Chan[I].Mode = 0 Then HReg[1] := 7
      Else ChOut := I;
    End;
    HC_CLRCHN :
    Begin
      CmdFlush;
      ChIn := -1;
      ChOut := -1;
    End;
  End;
End;

{ piege du KERNAL d'origine : LOAD ($F4A5) et SAVE ($F5ED) vers le
  lecteur 8 a 11 ; rend Vrai si l'appel a ete traite }
Function KernalTrap : Boolean;
Var N, Kind, E, Fa, I, Res : LongInt; Nm : String;
Begin
  KernalTrap := False;
  Fa := Ram[$BA];
  If (Fa < 8) Or (Fa > 11) Then Exit;
  Nm := '';
  For I := 0 To Ram[$B7] - 1 Do Nm := Nm + Chr(Rd((Ram[$BB] + Ram[$BC] * 256 + I) And $FFFF));
  If RPC = $F4A5 Then
  Begin
    Ram[$93] := RA;
    N := FindRead(Nm, Kind);
    If N < 0 Then Res := 4
    Else Res := DoHostLoad(N, Ram[$B9], RX + RY * 256, RA, E);
    If Res = 0 Then
    Begin
      Ram[$90] := HReg[13];
      Ram[$AE] := E And $FF; Ram[$AF] := E Shr 8;
      RX := E And $FF; RY := E Shr 8;
      FC := 0;
    End
    Else
    Begin
      RA := Res;
      FC := 1;
    End;
  End
  Else
  Begin
    Res := DoHostSave(Nm, Ram[$C1] + Ram[$C2] * 256, Ram[$AE] + Ram[$AF] * 256);
    If Res = 0 Then FC := 0 Else Begin RA := Res; FC := 1; End;
  End;
  { retour (RTS) }
  RPC := Pull;
  RPC := (RPC Or (Pull Shl 8)) + 1;
  KernalTrap := True;
End;

{ ==================================================================== }
{ SID 6581 : trois voix (triangle, dent de scie, impulsion, bruit),     }
{ enveloppes ADSR et volume ; le filtre n'est pas imite. Le son d'une   }
{ image est calcule a la fin de l'image (22 050 echantillons par        }
{ seconde, mono) dans AudBuf.                                           }
{ ==================================================================== }

Const
  AudRate = 22050;
  { durees de l'attaque (ms) ; la chute et le relachement durent trois
    fois plus }
  SidAtk : Array[0..15] Of LongInt = (2, 8, 16, 24, 38, 56, 68, 80, 100, 250, 500, 800, 1000, 3000, 5000, 8000);

Var
  AudBuf : Array[0..1023] Of Integer;
  AudN : LongInt;
  AudFrac : LongInt;                   { reste des echantillons par image (NTSC) }
  AudOn : Boolean;
  AudVol : LongInt;                    { 0 a 100 }
  SidLevel : Array[0..2] Of LongInt;   { enveloppe en 1/65536 (0 a 255 * 65536) }
  SidLast19 : Array[0..2] Of LongInt;
  SidWrite : Boolean;                  { une ecriture du SID depuis la derniere image }

{ pas de l'enveloppe par echantillon pour une duree de Ms millisecondes
  de 0 a 255 }
Function SidStep(Ms : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := Ms * (AudRate Div 50) Div 20;
  If N < 1 Then N := 1;
  SidStep := (255 * 65536) Div N;
End;

{ forme d'onde de la voix V (12 bits) }
Function SidWave(V : LongInt) : LongInt;
Var Ctl, Acc, W, R, T : LongInt;
Begin
  Ctl := SidCtl[V];
  Acc := SidAcc[V];
  R := $FFF;
  T := 0;
  If (Ctl And $10) <> 0 Then
  Begin
    { triangle (modulation en anneau par la voix precedente) }
    W := Acc;
    If (Ctl And 4) <> 0 Then W := W Xor (SidAcc[(V + 2) Mod 3] And $800000);
    If (W And $800000) <> 0 Then W := (Not Acc Shr 11) And $FFF
    Else W := (Acc Shr 11) And $FFF;
    R := R And W;
    Inc(T);
  End;
  If (Ctl And $20) <> 0 Then
  Begin
    R := R And (Acc Shr 12);
    Inc(T);
  End;
  If (Ctl And $40) <> 0 Then
  Begin
    If (Acc Shr 12) >= SidPw[V] Then R := R And $FFF Else R := 0;
    Inc(T);
  End;
  If (Ctl And $80) <> 0 Then
  Begin
    W := SidNoise[V];
    R := R And ((((W Shr 22) And 1) Shl 11) Or (((W Shr 20) And 1) Shl 10) Or
                (((W Shr 16) And 1) Shl 9) Or (((W Shr 13) And 1) Shl 8) Or
                (((W Shr 11) And 1) Shl 7) Or (((W Shr 7) And 1) Shl 6) Or
                (((W Shr 4) And 1) Shl 5) Or (((W Shr 2) And 1) Shl 4));
    Inc(T);
  End;
  If T = 0 Then R := 0;
  SidWave := R;
End;

Procedure SidRender;
Var I, V, N, Inc0, Clk, S, Smp, W, B : LongInt;
    Incs : Array[0..2] Of LongInt;
Begin
  If PalMode Then Clk := 985248 Else Clk := 1022727;
  N := AudRate Div 50;
  If Not PalMode Then
  Begin
    { 22 050 / 59,826 : 368,6 echantillons }
    AudFrac := AudFrac + 6;
    N := 368;
    If AudFrac >= 10 Then Begin AudFrac := AudFrac - 10; N := 369; End;
  End;
  AudN := N;
  For V := 0 To 2 Do
    Incs[V] := Round(SidFreq[V] * (Clk / AudRate));
  For I := 0 To N - 1 Do
  Begin
    Smp := 0;
    For V := 0 To 2 Do
    Begin
      { oscillateur }
      If (SidCtl[V] And 8) = 0 Then
      Begin
        SidAcc[V] := (SidAcc[V] + Incs[V]) And $FFFFFF;
        { synchronisation par la voix precedente }
        If (SidCtl[V] And 2) <> 0 Then
          If ((SidAcc[(V + 2) Mod 3] And $800000) = 0) And (SidLast19[(V + 2) Mod 3] <> 0) Then SidAcc[V] := 0;
        B := (SidAcc[V] Shr 19) And 1;
        If (B = 1) And (SidLast19[V] = 0) Then
        Begin
          W := SidNoise[V];
          W := ((W Shl 1) Or (((W Shr 22) Xor (W Shr 17)) And 1)) And $7FFFFF;
          SidNoise[V] := W;
        End;
        SidLast19[V] := B;
      End;
      { enveloppe }
      Case SidStage[V] Of
        1 :
        Begin
          SidLevel[V] := SidLevel[V] + SidStep(SidAtk[SidAd[V] Shr 4]);
          If SidLevel[V] >= 255 * 65536 Then
          Begin
            SidLevel[V] := 255 * 65536;
            SidStage[V] := 2;
          End;
        End;
        2 :
        Begin
          S := (SidSr[V] Shr 4) * 17 * 65536;
          If SidLevel[V] > S Then
          Begin
            SidLevel[V] := SidLevel[V] - SidStep(SidAtk[SidAd[V] And 15] * 3);
            If SidLevel[V] < S Then SidLevel[V] := S;
          End;
        End;
        3 :
        Begin
          If SidLevel[V] > 0 Then
          Begin
            SidLevel[V] := SidLevel[V] - SidStep(SidAtk[SidSr[V] And 15] * 3);
            If SidLevel[V] < 0 Then SidLevel[V] := 0;
          End;
        End;
      End;
      SidEnv[V] := SidLevel[V] Shr 16;
      If (V = 2) And ((SReg[24] And $80) <> 0) Then Continue;
      W := SidWave(V);
      If V = 2 Then SidOsc3 := W Shr 4;
      Smp := Smp + (W - 2048) * SidEnv[V] Div 256;
    End;
    Smp := Smp * SidVol * 4 Div 15;
    Smp := Smp * AudVol Div 100;
    If Smp > 32767 Then Smp := 32767;
    If Smp < -32767 Then Smp := -32767;
    AudBuf[I] := Smp;
  End;
  SidWrite := False;
End;

{ ==================================================================== }
{ Entrees-sorties : VIC-II, SID, CIA 1 et 2, memoire privee de la ROM   }
{ maison ($DE00-$DEFF, $DF10-$DFFF) et sa banque du BASIC ($DF0E)       }
{ ==================================================================== }

Var
  PrivRam : Array[0..511] Of Byte;
  IrqVic : Boolean;
  BadLine : Boolean;
  DenLatch : Boolean;

Procedure CheckIrq;
Begin
  IrqVic := (VicIrq And VReg[$1A] And $0F) <> 0;
End;

Procedure SetBasBank(B : LongInt);
Begin
  BasBank := B And 3;
End;

{ --- CIA --- }

Procedure CiaIrqUpd(N : LongInt);
Begin
  If N = 0 Then IrqCia := (CiaIcr[0] And CiaMask[0]) <> 0
  Else NmiLine := (CiaIcr[1] And CiaMask[1]) <> 0;
End;

{ avance les deux CIA de C cycles }
Procedure CiaRun(C : LongInt);
Var N, U, T : LongInt;
Begin
  For N := 0 To 1 Do
  Begin
    U := 0;
    If (CiaCra[N] And 1) <> 0 Then
    Begin
      T := CiaTa[N] - C;
      While T < 0 Do
      Begin
        Inc(U);
        If (CiaCra[N] And 8) <> 0 Then
        Begin
          CiaCra[N] := CiaCra[N] And $FE;
          T := CiaLa[N];
          Break;
        End;
        T := T + CiaLa[N] + 1;
        If CiaLa[N] = 0 Then Break;
      End;
      If T < 0 Then T := 0;
      CiaTa[N] := T;
      If U > 0 Then
      Begin
        CiaIcr[N] := CiaIcr[N] Or 1;
        CiaIrqUpd(N);
      End;
    End;
    If (CiaCrb[N] And 1) <> 0 Then
    Begin
      If (CiaCrb[N] And $60) = $40 Then T := CiaTb[N] - U
      Else If (CiaCrb[N] And $60) = 0 Then T := CiaTb[N] - C
      Else T := CiaTb[N];
      If T < 0 Then
      Begin
        If (CiaCrb[N] And 8) <> 0 Then
        Begin
          CiaCrb[N] := CiaCrb[N] And $FE;
          T := CiaLb[N];
        End
        Else
        Begin
          While T < 0 Do
          Begin
            T := T + CiaLb[N] + 1;
            If CiaLb[N] = 0 Then Begin T := 0; Break; End;
          End;
        End;
        CiaIcr[N] := CiaIcr[N] Or 2;
        CiaIrqUpd(N);
      End;
      CiaTb[N] := T;
    End;
  End;
End;

Function BcdInc(V, Max : LongInt) : LongInt;
Begin
  V := V + 1;
  If (V And $0F) > 9 Then V := (V And $F0) + $10;
  If V > Max Then V := 0;
  BcdInc := V;
End;

{ horloges TOD : un dixieme toutes les 5 ou 6 images }
Procedure TodTick;
Var N, H : LongInt;
Begin
  For N := 0 To 1 Do
  Begin
    If CiaTodStop[N] Then Continue;
    Inc(CiaTodDiv[N]);
    If (PalMode And (CiaTodDiv[N] < 5)) Or ((Not PalMode) And (CiaTodDiv[N] < 6)) Then Continue;
    CiaTodDiv[N] := 0;
    CiaTod[N, 0] := CiaTod[N, 0] + 1;
    If CiaTod[N, 0] > 9 Then
    Begin
      CiaTod[N, 0] := 0;
      CiaTod[N, 1] := BcdInc(CiaTod[N, 1], $59);
      If CiaTod[N, 1] = 0 Then
      Begin
        CiaTod[N, 2] := BcdInc(CiaTod[N, 2], $59);
        If CiaTod[N, 2] = 0 Then
        Begin
          H := CiaTod[N, 3];
          If (H And $1F) = $11 Then H := H Xor $80 Or $12
          Else If (H And $1F) = $12 Then H := (H And $80) Or 1
          Else H := (H And $80) Or BcdInc(H And $1F, $12);
          CiaTod[N, 3] := H;
        End;
      End;
    End;
    If (CiaTod[N, 0] = CiaAlarm[N, 0]) And (CiaTod[N, 1] = CiaAlarm[N, 1]) And
       (CiaTod[N, 2] = CiaAlarm[N, 2]) And (CiaTod[N, 3] = CiaAlarm[N, 3]) Then
    Begin
      CiaIcr[N] := CiaIcr[N] Or 4;
      CiaIrqUpd(N);
    End;
  End;
End;

{ lignes de la matrice du clavier lues avec les colonnes Cols (bits a 0) }
Function KbdRows(Cols : LongInt) : LongInt;
Var C, R, V : LongInt;
Begin
  V := $FF;
  For C := 0 To 7 Do
    If (Cols And (1 Shl C)) = 0 Then
      For R := 0 To 7 Do
        If KeyMat[C * 8 + R] Then V := V And Not (1 Shl R);
  KbdRows := V;
End;

Function KbdCols(Rows : LongInt) : LongInt;
Var C, R, V : LongInt;
Begin
  V := $FF;
  For C := 0 To 7 Do
    For R := 0 To 7 Do
      If ((Rows And (1 Shl R)) = 0) And KeyMat[C * 8 + R] Then V := V And Not (1 Shl C);
  KbdCols := V;
End;

Function CiaRead(N, R : LongInt) : LongInt;
Var V : LongInt;
Begin
  CiaRead := $FF;
  Case R Of
    0 :
    Begin
      V := CiaPra[N] Or Not CiaDdra[N];
      If N = 0 Then
      Begin
        V := V And KbdCols(CiaPrb[0] Or Not CiaDdrb[0]);
        V := V And (Not Joy2 Or $E0);
      End
      Else V := (V And $3F) Or $C0;
      CiaRead := V And $FF;
    End;
    1 :
    Begin
      V := CiaPrb[N] Or Not CiaDdrb[N];
      If N = 0 Then
      Begin
        V := V And KbdRows(CiaPra[0] Or Not CiaDdra[0]);
        V := V And (Not Joy1 Or $E0);
      End;
      CiaRead := V And $FF;
    End;
    2 : CiaRead := CiaDdra[N];
    3 : CiaRead := CiaDdrb[N];
    4 : CiaRead := CiaTa[N] And $FF;
    5 : CiaRead := CiaTa[N] Shr 8;
    6 : CiaRead := CiaTb[N] And $FF;
    7 : CiaRead := CiaTb[N] Shr 8;
    8 :
    Begin
      If CiaTodLatched[N] Then V := CiaTodLatch[N, 0] Else V := CiaTod[N, 0];
      CiaTodLatched[N] := False;
      CiaRead := V;
    End;
    9 : If CiaTodLatched[N] Then CiaRead := CiaTodLatch[N, 1] Else CiaRead := CiaTod[N, 1];
    10 : If CiaTodLatched[N] Then CiaRead := CiaTodLatch[N, 2] Else CiaRead := CiaTod[N, 2];
    11 :
    Begin
      For V := 0 To 3 Do CiaTodLatch[N, V] := CiaTod[N, V];
      CiaTodLatched[N] := True;
      CiaRead := CiaTod[N, 3];
    End;
    12 : CiaRead := CiaSdr[N];
    13 :
    Begin
      V := CiaIcr[N];
      If (V And CiaMask[N]) <> 0 Then V := V Or $80;
      CiaIcr[N] := 0;
      CiaIrqUpd(N);
      CiaRead := V;
    End;
    14 : CiaRead := CiaCra[N] And $EF;
    15 : CiaRead := CiaCrb[N] And $EF;
  End;
End;

Procedure CiaWrite(N, R, V : LongInt);
Var K : LongInt;
Begin
  Case R Of
    0 :
    Begin
      CiaPra[N] := V;
      If N = 1 Then VicBank := (3 - ((V Or Not CiaDdra[1]) And 3)) * $4000;
    End;
    1 : CiaPrb[N] := V;
    2 :
    Begin
      CiaDdra[N] := V;
      If N = 1 Then VicBank := (3 - ((CiaPra[1] Or Not V) And 3)) * $4000;
    End;
    3 : CiaDdrb[N] := V;
    4 : CiaLa[N] := (CiaLa[N] And $FF00) Or V;
    5 :
    Begin
      CiaLa[N] := (CiaLa[N] And $FF) Or (V Shl 8);
      If (CiaCra[N] And 1) = 0 Then CiaTa[N] := CiaLa[N];
    End;
    6 : CiaLb[N] := (CiaLb[N] And $FF00) Or V;
    7 :
    Begin
      CiaLb[N] := (CiaLb[N] And $FF) Or (V Shl 8);
      If (CiaCrb[N] And 1) = 0 Then CiaTb[N] := CiaLb[N];
    End;
    8..11 :
    Begin
      K := R - 8;
      If (CiaCrb[N] And $80) <> 0 Then CiaAlarm[N, K] := V
      Else
      Begin
        If K = 3 Then CiaTodStop[N] := True;
        If K = 0 Then CiaTodStop[N] := False;
        CiaTod[N, K] := V;
      End;
    End;
    12 : CiaSdr[N] := V;
    13 :
    Begin
      If (V And $80) <> 0 Then CiaMask[N] := CiaMask[N] Or (V And $1F)
      Else CiaMask[N] := CiaMask[N] And Not (V And $1F);
      CiaIrqUpd(N);
    End;
    14 :
    Begin
      If (V And $10) <> 0 Then CiaTa[N] := CiaLa[N];
      CiaCra[N] := V And $EF;
    End;
    15 :
    Begin
      If (V And $10) <> 0 Then CiaTb[N] := CiaLb[N];
      CiaCrb[N] := V And $EF;
    End;
  End;
End;

{ --- SID : registres (le son est fait par l'interface) --- }

Procedure SidWr(R, V : LongInt);
Var N : LongInt;
Begin
  SReg[R] := V;
  SidWrite := True;
  If R < 21 Then
  Begin
    N := R Div 7;
    Case R Mod 7 Of
      0 : SidFreq[N] := (SidFreq[N] And $FF00) Or V;
      1 : SidFreq[N] := (SidFreq[N] And $FF) Or (V Shl 8);
      2 : SidPw[N] := (SidPw[N] And $F00) Or V;
      3 : SidPw[N] := (SidPw[N] And $FF) Or ((V And 15) Shl 8);
      4 :
      Begin
        If ((V And 1) <> 0) And ((SidCtl[N] And 1) = 0) Then SidStage[N] := 1;
        If ((V And 1) = 0) And ((SidCtl[N] And 1) <> 0) Then SidStage[N] := 3;
        If (V And 8) <> 0 Then SidAcc[N] := 0;
        SidCtl[N] := V;
      End;
      5 : SidAd[N] := V;
      6 : SidSr[N] := V;
    End;
  End
  Else If R = 24 Then SidVol := V And 15;
End;

{ --- VIC-II --- }

Procedure VicWr(R, V : LongInt);
Begin
  Case R Of
    $11 :
    Begin
      VReg[$11] := V;
      RasterCmp := (RasterCmp And $FF) Or ((V And $80) Shl 1);
    End;
    $12 :
    Begin
      VReg[$12] := V;
      RasterCmp := (RasterCmp And $100) Or V;
    End;
    $19 :
    Begin
      VicIrq := VicIrq And Not (V And $0F);
      CheckIrq;
    End;
    $1A :
    Begin
      VReg[$1A] := V And $0F;
      CheckIrq;
    End;
    $1E, $1F : ;
  Else
    If R < $2F Then VReg[R] := V;
  End;
End;

Function VicRd(R : LongInt) : LongInt;
Begin
  Case R Of
    $11 : VicRd := (VReg[$11] And $7F) Or ((RasterLine And $100) Shr 1);
    $12 : VicRd := RasterLine And $FF;
    $16 : VicRd := VReg[$16] Or $C0;
    $18 : VicRd := VReg[$18] Or 1;
    $19 :
    Begin
      If IrqVic Then VicRd := VicIrq Or $F0 Else VicRd := VicIrq Or $70;
    End;
    $1A : VicRd := VReg[$1A] Or $F0;
    $1E :
    Begin
      VicRd := SprColl;
      SprColl := 0;
    End;
    $1F :
    Begin
      VicRd := SprBgColl;
      SprBgColl := 0;
    End;
    $20..$2E : VicRd := VReg[R] Or $F0;
  Else
    If R < $2F Then VicRd := VReg[R] Else VicRd := $FF;
  End;
End;

Function IoRead(A : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := A Shr 8;
  If P <= $D3 Then IoRead := VicRd(A And $3F)
  Else If P <= $D7 Then
  Begin
    Case A And $1F Of
      $19, $1A : IoRead := $FF;
      $1B :
      Begin
        { oscillateur 3 (souvent lu comme nombre au hasard avec le bruit) }
        If (SidCtl[2] And $80) <> 0 Then
          SidNoise[2] := ((SidNoise[2] Shl 1) Or (((SidNoise[2] Shr 22) Xor (SidNoise[2] Shr 17)) And 1)) And $7FFFFF;
        IoRead := SidWave(2) Shr 4;
      End;
      $1C : IoRead := SidEnv[2] And $FF;
    Else
      IoRead := 0;
    End;
  End
  Else If P <= $DB Then IoRead := (ColorRam[A And $3FF] And $0F) Or $F0
  Else If P = $DC Then IoRead := CiaRead(0, A And 15)
  Else If P = $DD Then IoRead := CiaRead(1, A And 15)
  Else If HouseRom Then
  Begin
    If (A >= $DF00) And (A <= $DF0F) Then
    Begin
      Case A And 15 Of
        12 : IoRead := HostByteIn;
        14 : IoRead := BasBank;
        15 : IoRead := Ord('Z');
      Else
        IoRead := HReg[A And 15];
      End;
    End
    Else IoRead := PrivRam[A - $DE00];
  End
  Else IoRead := $FF;
End;

Procedure IoWrite(A, V : LongInt);
Var P : LongInt;
Begin
  P := A Shr 8;
  If P <= $D3 Then VicWr(A And $3F, V)
  Else If P <= $D7 Then SidWr(A And $1F, V)
  Else If P <= $DB Then ColorRam[A And $3FF] := V And $0F
  Else If P = $DC Then CiaWrite(0, A And 15, V)
  Else If P = $DD Then CiaWrite(1, A And 15, V)
  Else If HouseRom Then
  Begin
    If (A >= $DF00) And (A <= $DF0F) Then
    Begin
      Case A And 15 Of
        0 : HostCmd(V);
        12 : HostByteOut(V);
        14 : SetBasBank(V);
      Else
        HReg[A And 15] := V;
      End;
    End
    Else PrivRam[A - $DE00] := V;
  End;
End;

{ --- dessin d'une ligne --- }

Function VicMem(A : LongInt) : LongInt;
Begin
  A := A And $3FFF;
  If ((VicBank = 0) Or (VicBank = $8000)) And ((A And $F000) = $1000) Then
    VicMem := CharRom[A And $FFF]
  Else VicMem := Ram[VicBank + A];
End;

Procedure DrawSprites(Y : LongInt);
Var N, SY, L, D, X, I, B, C, W, Px, Bits, Bit, Col : LongInt; Mc, Xe : Boolean;
Begin
  For I := 0 To ScrW + 63 Do SprLine[I] := 0;
  For N := 7 DownTo 0 Do
  Begin
    If (VReg[$15] And (1 Shl N)) = 0 Then Continue;
    SY := VReg[1 + N * 2];
    L := RasterLine - SY - 1;
    If (VReg[$17] And (1 Shl N)) <> 0 Then L := L Div 2;
    If (RasterLine - SY - 1 < 0) Then Continue;
    If L > 20 Then Continue;
    D := VicMem(((VReg[$18] Shr 4) * $400) + $3F8 + N) * 64 + L * 3;
    Bits := (VicMem(D) Shl 16) Or (VicMem(D + 1) Shl 8) Or VicMem(D + 2);
    X := VReg[N * 2];
    If (VReg[$10] And (1 Shl N)) <> 0 Then X := X + 256;
    Px := X + 8;
    Mc := (VReg[$1C] And (1 Shl N)) <> 0;
    Xe := (VReg[$1D] And (1 Shl N)) <> 0;
    If Xe Then W := 2 Else W := 1;
    I := 0;
    While I < 24 Do
    Begin
      If Mc Then
      Begin
        B := (Bits Shr (22 - I)) And 3;
        Case B Of
          1 : Col := VReg[$25];
          2 : Col := VReg[$27 + N];
          3 : Col := VReg[$26];
        Else
          Col := -1;
        End;
        For C := 0 To 2 * W - 1 Do
        Begin
          X := Px + I * W + C;
          If (Col >= 0) And (X >= 0) And (X < ScrW) Then
          Begin
            If SprLine[X] <> 0 Then SprColl := SprColl Or SprLine[X] Or (1 Shl N);
            SprLine[X] := SprLine[X] Or (1 Shl N);
            If LineFg[X] <> 0 Then SprBgColl := SprBgColl Or (1 Shl N);
            If ((VReg[$1B] And (1 Shl N)) = 0) Or (LineFg[X] = 0) Then LineBuf[X] := Col And 15;
          End;
        End;
        Inc(I, 2);
      End
      Else
      Begin
        Bit := (Bits Shr (23 - I)) And 1;
        If Bit <> 0 Then
          For C := 0 To W - 1 Do
          Begin
            X := Px + I * W + C;
            If (X >= 0) And (X < ScrW) Then
            Begin
              If SprLine[X] <> 0 Then SprColl := SprColl Or SprLine[X] Or (1 Shl N);
              SprLine[X] := SprLine[X] Or (1 Shl N);
              If LineFg[X] <> 0 Then SprBgColl := SprBgColl Or (1 Shl N);
              If ((VReg[$1B] And (1 Shl N)) = 0) Or (LineFg[X] = 0) Then LineBuf[X] := VReg[$27 + N] And 15;
            End;
          End;
        Inc(I);
      End;
    End;
  End;
  If SprColl <> 0 Then
    If (VicIrq And 4) = 0 Then Begin VicIrq := VicIrq Or 4; CheckIrq; End;
  If SprBgColl <> 0 Then
    If (VicIrq And 2) = 0 Then Begin VicIrq := VicIrq Or 2; CheckIrq; End;
End;

{ ligne de balayage RasterLine : fond, texte ou image, sprites, bordure }
Procedure DrawLine;
Var Y, I, X, Xs, C, Col, Pat, B, K, Bg0, Md, ScrB, ChrB, Bmp, Top, Bot, L, R0, Cl : LongInt;
    Disp : Boolean;
Begin
  Y := RasterLine - FirstLine;
  If (Y < 0) Or (Y >= ScrH) Then Exit;
  Bg0 := VReg[$21] And 15;
  If (VReg[$11] And 8) <> 0 Then Begin Top := $33; Bot := $FB; End
  Else Begin Top := $37; Bot := $F7; End;
  Disp := DispLineOn And (RasterLine >= $30) And (RasterLine <= $F7);
  For I := 0 To ScrW + 15 Do
  Begin
    LineBuf[I] := Bg0;
    LineFg[I] := 0;
  End;
  If Disp Then
  Begin
    Md := ((VReg[$11] Shr 4) And 6) Or ((VReg[$16] Shr 4) And 1);
    ScrB := (VReg[$18] Shr 4) * $400;
    ChrB := ((VReg[$18] Shr 1) And 7) * $800;
    Bmp := (VReg[$18] And 8) * $400;
    Xs := 32 + (VReg[$16] And 7);
    For I := 0 To 39 Do
    Begin
      C := VicMem(ScrB + VcBase + I);
      Cl := ColorRam[(VcBase + I) And $3FF] And 15;
      X := Xs + I * 8;
      Case Md Of
        0, 1, 4 :
        Begin
          { texte : normal, multicolore, couleur de fond etendue }
          If Md = 4 Then
          Begin
            Pat := VicMem(ChrB + (C And 63) * 8 + RcCount);
            Bg0 := VReg[$21 + (C Shr 6)] And 15;
          End
          Else Pat := VicMem(ChrB + C * 8 + RcCount);
          If (Md = 1) And ((Cl And 8) <> 0) Then
          Begin
            For K := 0 To 3 Do
            Begin
              B := (Pat Shr (6 - K * 2)) And 3;
              Case B Of
                0 : Col := VReg[$21] And 15;
                1 : Col := VReg[$22] And 15;
                2 : Col := VReg[$23] And 15;
              Else
                Col := Cl And 7;
              End;
              LineBuf[X + K * 2] := Col; LineBuf[X + K * 2 + 1] := Col;
              If B >= 2 Then Begin LineFg[X + K * 2] := 1; LineFg[X + K * 2 + 1] := 1; End;
            End;
          End
          Else
            For K := 0 To 7 Do
              If (Pat And ($80 Shr K)) <> 0 Then
              Begin
                LineBuf[X + K] := Cl;
                LineFg[X + K] := 1;
              End
              Else If Md = 4 Then LineBuf[X + K] := Bg0;
          If Md = 4 Then Bg0 := VReg[$21] And 15;
        End;
        2, 3 :
        Begin
          { image haute resolution ou multicolore }
          Pat := VicMem(Bmp + (VcBase + I) * 8 + RcCount);
          If Md = 2 Then
          Begin
            For K := 0 To 7 Do
              If (Pat And ($80 Shr K)) <> 0 Then
              Begin
                LineBuf[X + K] := C Shr 4;
                LineFg[X + K] := 1;
              End
              Else LineBuf[X + K] := C And 15;
          End
          Else
            For K := 0 To 3 Do
            Begin
              B := (Pat Shr (6 - K * 2)) And 3;
              Case B Of
                0 : Col := VReg[$21] And 15;
                1 : Col := C Shr 4;
                2 : Col := C And 15;
              Else
                Col := Cl;
              End;
              LineBuf[X + K * 2] := Col; LineBuf[X + K * 2 + 1] := Col;
              If B >= 2 Then Begin LineFg[X + K * 2] := 1; LineFg[X + K * 2 + 1] := 1; End;
            End;
        End;
      Else
        For K := 0 To 7 Do LineBuf[X + K] := 0;
      End;
    End;
  End;
  If VReg[$15] <> 0 Then DrawSprites(Y);
  { bordure }
  Col := VReg[$20] And 15;
  If (RasterLine < Top) Or (RasterLine >= Bot) Or ((VReg[$11] And $10) = 0) Then
  Begin
    For I := 0 To ScrW - 1 Do LineBuf[I] := Col;
  End
  Else
  Begin
    If (VReg[$16] And 8) <> 0 Then Begin L := 32; R0 := 352; End
    Else Begin L := 39; R0 := 343; End;
    For I := 0 To L - 1 Do LineBuf[I] := Col;
    For I := R0 To ScrW - 1 Do LineBuf[I] := Col;
  End;
  Move(LineBuf[0], FrameBuf[Y * ScrW], ScrW);
End;

{ fin d'une ligne de balayage ; debut de la suivante }
Procedure EndLine;
Begin
  If RasterLine = $30 Then DenLatch := (VReg[$11] And $10) <> 0;
  If BadLine Then
  Begin
    RcCount := 0;
    DispLineOn := True;
  End;
  DrawLine;
  If DispLineOn Then
  Begin
    If RcCount = 7 Then
    Begin
      VcBase := VcBase + 40;
      DispLineOn := False;
    End
    Else Inc(RcCount);
  End;
  Inc(RasterLine);
  If RasterLine >= LinesPerFrame Then
  Begin
    RasterLine := 0;
    VcBase := 0;
    RcCount := 0;
    DispLineOn := False;
    FrameDone := True;
    Inc(FrameNo);
  End;
  BadLine := DenLatch And (RasterLine >= $30) And (RasterLine <= $F7) And
             ((RasterLine And 7) = (VReg[$11] And 7));
  If BadLine Then Inc(Cyc, 40);
  If RasterLine = RasterCmp Then
  Begin
    VicIrq := VicIrq Or 1;
    CheckIrq;
  End;
End;

{ ==================================================================== }
{ La machine : ROM, mise sous tension, une image, frappe, programmes    }
{ ==================================================================== }

Var
  RestoreNmi : Boolean;
  PressArr : Array[0..255] Of LongInt;
  PressLen, PressPos, PressPhase : LongInt;
  KeyPos : Array[0..71] Of Boolean;     { clavier positionnel (touches tenues) }
  KeySym : Array[0..71] Of Boolean;     { file de frappe (clavier symbolique) }
  HouseImg : Array[0..45055] Of Byte;     { image de la ROM maison }
  HouseOk : Boolean;
  SpeedMul : LongInt;                     { 1 normale, 2 double, 0 maximale }
  AutoRun : String;                       { texte frappe apres le demarrage }
  AutoWait : LongInt;
  TraceLeft : LongInt;

Procedure TraceOut(Pc : LongInt); Forward;

{ ROM maison : KERNAL (8 Ko), BASIC banque 0 (8 Ko), caracteres (4 Ko),
  BASIC banques 1 a 3 (3 x 8 Ko) }
Procedure UseHouseRom;
Var I : LongInt;
Begin
  HouseRom := True;
  For I := 0 To 8191 Do KernalRom[I] := HouseImg[I];
  For I := 0 To 8191 Do BasicRom[I] := HouseImg[8192 + I];
  For I := 0 To 4095 Do CharRom[I] := HouseImg[16384 + I];
  For I := 0 To 24575 Do BasicRom[8192 + I] := HouseImg[20480 + I];
  RomName := 'ROM maison';
End;

{ ROM chargee : 20480 octets (BASIC, KERNAL, caracteres) ou 16384
  (BASIC, KERNAL : la police de la ROM maison reste) }
Function UseRomImage(P : PBytes; N : LongInt) : Boolean;
Var I : LongInt;
Begin
  UseRomImage := False;
  If (N <> 20480) And (N <> 16384) Then Exit;
  HouseRom := False;
  For I := 0 To 8191 Do BasicRom[I] := P^[I];
  For I := 0 To 8191 Do KernalRom[I] := P^[8192 + I];
  If N = 20480 Then For I := 0 To 4095 Do CharRom[I] := P^[16384 + I];
  UseRomImage := True;
End;

Procedure SetVideo(Pal : Boolean);
Begin
  PalMode := Pal;
  If Pal Then
  Begin
    LinesPerFrame := 312;
    CyclesPerLine := 63;
  End
  Else
  Begin
    LinesPerFrame := 263;
    CyclesPerLine := 65;
  End;
End;

Procedure ResetMachine(Cold : Boolean);
Var I, N : LongInt;
Begin
  If Cold Then
  Begin
    For I := 0 To 65535 Do
      If (I And 64) = 0 Then Ram[I] := 0 Else Ram[I] := $FF;
    For I := 0 To 1023 Do ColorRam[I] := 14;
    For I := 0 To 511 Do PrivRam[I] := 0;
  End;
  Ram[0] := $2F;
  Ram[1] := $37;
  BasBank := 0;
  UpdateMap;
  For I := 0 To 63 Do VReg[I] := 0;
  VicIrq := 0; IrqVic := False;
  RasterLine := 0; RasterCmp := 0;
  VcBase := 0; RcCount := 0; DispLineOn := False; BadLine := False; DenLatch := False;
  SprColl := 0; SprBgColl := 0;
  For N := 0 To 1 Do
  Begin
    CiaPra[N] := $FF; CiaPrb[N] := $FF; CiaDdra[N] := 0; CiaDdrb[N] := 0;
    CiaTa[N] := $FFFF; CiaTb[N] := $FFFF; CiaLa[N] := $FFFF; CiaLb[N] := $FFFF;
    CiaCra[N] := 0; CiaCrb[N] := 0; CiaIcr[N] := 0; CiaMask[N] := 0;
    CiaTodStop[N] := False; CiaTodLatched[N] := False; CiaTodDiv[N] := 0;
    For I := 0 To 3 Do Begin CiaTod[N, I] := 0; CiaAlarm[N, I] := 0; End;
    CiaTod[N, 3] := 1;
  End;
  IrqCia := False; NmiLine := False; NmiOld := False;
  VicBank := 0;
  For I := 0 To 31 Do SReg[I] := 0;
  For I := 0 To 2 Do
  Begin
    SidFreq[I] := 0; SidPw[I] := 0; SidCtl[I] := 0; SidAd[I] := 0; SidSr[I] := 0;
    SidAcc[I] := 0; SidNoise[I] := $7FFFF8; SidEnv[I] := 0; SidStage[I] := 0; SidLevel[I] := 0;
  End;
  SidVol := 0;
  For I := 0 To 15 Do HReg[I] := 0;
  HostCloseAll;
  For I := 0 To 71 Do Begin KeyMat[I] := False; KeyPos[I] := False; KeySym[I] := False; End;
  PressLen := 0; PressPos := 0; PressPhase := 0;
  Joy1 := 0; Joy2 := 0;
  TypeLen := 0; TypePos := 0;
  RestoreNmi := False;
  CpuJam := False;
  FI := 1; FD := 0; RS := $FF;
  Cyc := 0;
  RA := 0; RX := 0; RY := 0;
  SetP($24);
  RPC := Rd($FFFC) Or (Rd($FFFD) Shl 8);
End;

{ texte (ASCII) frappe par le tampon du clavier du KERNAL ($0277, $C6) }
Procedure TypeChar(C : LongInt);
Begin
  If TypePos >= TypeLen Then
  Begin
    TypeLen := 0;
    TypePos := 0;
  End;
  If TypeLen < 65536 Then
  Begin
    TypeArr[TypeLen] := C;
    Inc(TypeLen);
  End;
End;

Procedure TypeText(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do TypeChar(Ord(S[I]));
End;

Function AscToPet(C : LongInt) : LongInt;
Begin
  If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32
  Else If C = 10 Then C := 13;
  AscToPet := C;
End;

Procedure TypeStep;
Var N, C : LongInt;
Begin
  If TypePos >= TypeLen Then Exit;
  If Ram[$C6] <> 0 Then Exit;
  N := 0;
  While (TypePos < TypeLen) And (N < 8) Do
  Begin
    C := TypeArr[TypePos];
    Inc(TypePos);
    If C = 10 Then Continue;
    Ram[$0277 + N] := AscToPet(C);
    Inc(N);
    If C = 13 Then Break;
  End;
  Ram[$C6] := N;
End;

{ matrice du clavier : position (colonne * 8 + ligne) de chaque touche,
  dans l'ordre des colonnes PA0..PA7 et des lignes PB0..PB7 ; les
  touches speciales sont des caracteres de controle :
  #8 DEL, #13 RETURN, #29 droite, #17 bas, #19 HOME, #1 Maj gauche,
  #2 Maj droite, #3 STOP, #4 CTRL, #5 Commodore, #135..#140 F1/F3/F5/F7 }
Const
  KeyTab : String[64] =
    #8#13#29#140#133#134#135#17 +
    '3WA4ZSE'#1 +
    '5RD6CFTX' +
    '7YG8BHUV' +
    '9IJ0MKON' +
    '+PL-.:@,' +
    #156'*;'#19#2'='#94'/' +
    '1'#95#4'2 '#5'Q'#3;

Function KeyCode(C : LongInt) : LongInt;
Var I : LongInt;
Begin
  KeyCode := -1;
  For I := 1 To 64 Do
    If Ord(KeyTab[I]) = C Then
    Begin
      KeyCode := I - 1;
      Exit;
    End;
End;

{ touche et majuscule pour un caractere ASCII (clavier symbolique) }
Function CharKey(C : LongInt; Var Sh : Boolean) : LongInt;
Const ShFrom : String[16] = '!"#$%&''()[]<>?';
      ShTo : String[16] = '123456789:;,./';
Var K : LongInt;
Begin
  Sh := False;
  If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32
  Else If (C >= Ord('A')) And (C <= Ord('Z')) Then Sh := True
  Else
  Begin
    K := Pos(Chr(C), ShFrom);
    If K > 0 Then
    Begin
      C := Ord(ShTo[K]);
      Sh := True;
    End;
  End;
  CharKey := KeyCode(C);
End;

{ frappe par la matrice : chaque touche est tenue 2 images puis lachee
  2 images (pour les programmes qui lisent le clavier eux-memes). Une
  entree de la file : numero de la touche, + 256 avec Maj. }
Procedure PressKey(Code : LongInt);
Begin
  If Code < 0 Then Exit;
  If PressPos >= PressLen Then Begin PressLen := 0; PressPos := 0; PressPhase := 0; End;
  If PressLen < 256 Then
  Begin
    PressArr[PressLen] := Code;
    Inc(PressLen);
  End;
End;

Procedure PressChar(C : LongInt);
Var K : LongInt; Sh : Boolean;
Begin
  K := CharKey(C, Sh);
  If K < 0 Then Exit;
  If Sh Then K := K + 256;
  PressKey(K);
End;

Procedure PressText(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do PressChar(Ord(S[I]));
End;

Procedure MergeKeys;
Var I : LongInt;
Begin
  For I := 0 To 71 Do KeyMat[I] := KeyPos[I] Or KeySym[I];
End;

Procedure PressStep;
Var C : LongInt;
Begin
  If PressPos >= PressLen Then Exit;
  Inc(PressPhase);
  C := PressArr[PressPos];
  If PressPhase = 1 Then
  Begin
    KeySym[C And 255] := True;
    If C >= 256 Then KeySym[KM_LSHIFT] := True;
    If (C And 255) = KM_RESTORE Then RestoreNmi := True;
  End
  Else If PressPhase = 3 Then
  Begin
    KeySym[C And 255] := False;
    KeySym[KM_LSHIFT] := False;
  End
  Else If PressPhase >= 5 Then
  Begin
    PressPhase := 0;
    Inc(PressPos);
  End;
End;

{ une image : instructions jusqu'a la fin de la derniere ligne }
Procedure RunFrame;
Var Op, C0 : LongInt; F : TOpProc;
Begin
  FrameDone := False;
  SprColl := SprColl;
  Repeat
    C0 := Cyc;
    If RestoreNmi Then
    Begin
      RestoreNmi := False;
      DoInt($FFFA, 0);
    End;
    If NmiLine And Not NmiOld Then DoInt($FFFA, 0);
    NmiOld := NmiLine;
    If (FI = 0) And (IrqVic Or IrqCia) Then DoInt($FFFE, 0);
    If CpuJam Then Inc(Cyc, 2)
    Else
    Begin
      If (Not HouseRom) And ((RPC = $F4A5) Or (RPC = $F5ED)) And (MapR[$F4] = 2) Then
      Begin
        If KernalTrap Then
        Begin
          Inc(Cyc, 6);
          CiaRun(Cyc - C0);
          Continue;
        End;
      End;
      If TraceLeft > 0 Then
      Begin
        Dec(TraceLeft);
        TraceOut(RPC);
      End;
      Op := Fetch;
      { appel par une variable, comme NES.PAS : OS2PC ne compile pas
        l'appel direct OpTab[Op]; }
      F := OpTab[Op];
      F;
      Inc(Cyc, CycTab[Op]);
    End;
    CiaRun(Cyc - C0);
    While Cyc >= CyclesPerLine Do
    Begin
      Dec(Cyc, CyclesPerLine);
      EndLine;
    End;
  Until FrameDone;
  TodTick;
  If AudOn Then SidRender;
  If AutoWait > 0 Then
  Begin
    Dec(AutoWait);
    If AutoWait = 0 Then TypeText(AutoRun);
  End;
  TypeStep;
  PressStep;
  MergeKeys;
End;

{ programme .PRG (N octets dans FileBuf) : charge en memoire ; un
  programme BASIC (adresse $0801) est lance par RUN, un programme en
  langage machine par SYS a son adresse }
Function LoadPrg(N : LongInt; Run : Boolean) : Boolean;
Var A, I, E : LongInt;
Begin
  LoadPrg := False;
  If N < 3 Then Exit;
  A := FileBuf[0] + FileBuf[1] * 256;
  For I := 2 To N - 1 Do Ram[(A + I - 2) And $FFFF] := FileBuf[I];
  E := (A + N - 2) And $FFFF;
  If A = $0801 Then
  Begin
    Ram[$2D] := E And $FF; Ram[$2E] := E Shr 8;
    Ram[$2F] := E And $FF; Ram[$30] := E Shr 8;
    Ram[$31] := E And $FF; Ram[$32] := E Shr 8;
    Ram[$AE] := E And $FF; Ram[$AF] := E Shr 8;
    If Run Then TypeText('RUN'#13);
  End
  Else If Run Then TypeText('SYS' + IStr(A) + #13);
  LoadPrg := True;
End;

{ texte de l'ecran ($0400 ou celui de $D018) en ASCII, pour les essais }
Function ScreenLine(R : LongInt) : String;
Var S : String; I, C, B : LongInt;
Begin
  S := '';
  B := VicBank + (VReg[$18] Shr 4) * $400;
  For I := 0 To 39 Do
  Begin
    C := Ram[(B + R * 40 + I) And $FFFF] And $7F;
    If C < 32 Then C := C + 64
    Else If C >= 64 Then C := Ord('#');
    S := S + Chr(C);
  End;
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do S := Copy(S, 1, Length(S) - 1);
  ScreenLine := S;
End;

Function ScreenHas(T : String) : Boolean;
Var R : LongInt;
Begin
  ScreenHas := False;
  For R := 0 To 24 Do
    If Pos(T, ScreenLine(R)) > 0 Then ScreenHas := True;
End;

{ ==================================================================== }
{ Programmes ouverts depuis l'hote : .PRG, .D64, .T64, .BAS (texte)     }
{ ==================================================================== }

Var
  PendKind : LongInt;      { 0 rien, 1 .PRG dans FileBuf (PendLen), 2 texte a taper }
  PendLen : LongInt;
  PendText : Array[0..65599] Of Byte;
  PendTLen : LongInt;
  OpenErr : String;
  ProgName : String;

{ la machine a fini de demarrer (curseur du BASIC ou d'un programme) }
Function BootDone : Boolean;
Begin
  BootDone := FrameNo >= 120;
End;

Function MountD64(N : LongInt) : Boolean;
Var I : LongInt;
Begin
  MountD64 := False;
  If (N < 174848) Or (N > 197376) Then
  Begin
    OpenErr := 'taille d''image .D64 inconnue (' + IStr(N) + ' octets)';
    Exit;
  End;
  For I := 0 To N - 1 Do D64Img[I] := FileBuf[I];
  D64 := @D64Img;
  D64Len := N;
  { 35 pistes (174848 octets, 175531 avec les octets d'erreur) ou 40
    (196608, 197376) }
  If N >= 196608 Then D64Tracks := 40 Else D64Tracks := 35;
  D64WP := False;
  D64HostRo := False;
  MountD64 := True;
End;

Procedure EjectD64;
Begin
  D64 := Nil;
  D64Len := 0;
  D64Name := '';
End;

{ premier programme d'une bande .T64 : remis dans FileBuf en .PRG }
Function T64ToPrg(N : LongInt) : LongInt;
Var E, I, K, A, Z, O, L : LongInt;
Begin
  T64ToPrg := -1;
  If (N < 96) Or (FileBuf[0] <> Ord('C')) Or (FileBuf[1] <> Ord('6')) Or (FileBuf[2] <> Ord('4')) Then
  Begin
    OpenErr := 'ce n''est pas une bande .T64';
    Exit;
  End;
  K := FileBuf[$22] + FileBuf[$23] * 256;
  If K = 0 Then K := 1;
  For E := 0 To K - 1 Do
  Begin
    I := $40 + E * 32;
    If I + 32 > N Then Break;
    If FileBuf[I] = 1 Then
    Begin
      A := FileBuf[I + 2] + FileBuf[I + 3] * 256;
      Z := FileBuf[I + 4] + FileBuf[I + 5] * 256;
      O := FileBuf[I + 8] + FileBuf[I + 9] * 256 + FileBuf[I + 10] * 65536;
      L := Z - A;
      If (L <= 0) Or (O + L > N) Then L := N - O;
      If L <= 0 Then Break;
      For I := 0 To L - 1 Do FileBuf[2 + I] := FileBuf[O + I];
      FileBuf[0] := A And 255; FileBuf[1] := A Shr 8;
      T64ToPrg := L + 2;
      Exit;
    End;
  End;
  OpenErr := 'aucun programme dans la bande';
End;

Procedure PendAdd(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If PendTLen < 65590 Then
    Begin
      PendText[PendTLen] := Ord(S[I]);
      Inc(PendTLen);
    End;
End;

{ ouvre un fichier de l'hote : rend False (OpenErr) s'il est illisible ;
  le programme est charge et lance des que le BASIC est pret (Pending) }
Function OpenHostFile(Path, Ext : String) : Boolean;
Var N, I : LongInt;
Begin
  OpenHostFile := False;
  OpenErr := '';
  N := HostReadFile(Path);
  If N < 0 Then
  Begin
    OpenErr := 'fichier illisible';
    Exit;
  End;
  If Ext = 'D64' Then
  Begin
    If Not MountD64(N) Then Exit;
    D64Name := Path;
    { image sur un CD-ROM ou en lecture seule : protegee en ecriture }
    D64HostRo := Not HostWritable(Path);
    { premier programme de la disquette, puis RUN }
    PendTLen := 0;
    PendAdd('LOAD"*",8,1'#13'RUN'#13);
    PendKind := 2;
  End
  Else If Ext = 'BAS' Then
  Begin
    { programme BASIC en texte : NEW, les lignes, RUN }
    PendTLen := 0;
    PendAdd('NEW'#13);
    For I := 0 To N - 1 Do
      If (PendTLen < 65500) And (FileBuf[I] <> 10) Then
      Begin
        PendText[PendTLen] := FileBuf[I];
        If PendText[PendTLen] = 9 Then PendText[PendTLen] := 32;
        Inc(PendTLen);
      End
      Else If (FileBuf[I] = 10) And (I > 0) And (FileBuf[I - 1] <> 13) And (PendTLen < 65500) Then
      Begin
        PendText[PendTLen] := 13;
        Inc(PendTLen);
      End;
    PendAdd('RUN'#13);
    PendKind := 2;
  End
  Else
  Begin
    If Ext = 'T64' Then
    Begin
      N := T64ToPrg(N);
      If N < 0 Then Exit;
    End;
    If N < 3 Then
    Begin
      OpenErr := 'programme vide';
      Exit;
    End;
    If N > 65538 Then N := 65538;
    For I := 0 To N - 1 Do PendText[I] := FileBuf[I];
    PendLen := N;
    PendKind := 1;
  End;
  ProgName := Path;
  OpenHostFile := True;
End;

{ a chaque image : le programme en attente est lance quand le BASIC est
  pret (FileBuf ne doit pas servir entre-temps : le lecteur 8 l'utilise
  aussi, d'ou la copie dans PendText pour un .PRG) }
Procedure PendingStep;
Var I : LongInt;
Begin
  If PendKind = 0 Then Exit;
  If Not BootDone Then Exit;
  If PendKind = 1 Then
  Begin
    For I := 0 To PendLen - 1 Do FileBuf[I] := PendText[I];
    Dummy := Ord(LoadPrg(PendLen, True));
  End
  Else
    For I := 0 To PendTLen - 1 Do TypeChar(PendText[I]);
  PendKind := 0;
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
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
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
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_ERROR = $40; MB_WARNING = $20; MB_INFORMATION = $30; MB_ICONQUESTION = $10;
  MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20;
  KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_NEWLINE = $08; VK_PAUSE = $0D; VK_ESC = $0F; VK_PAGEUP = $11;
  VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKRED = 10; CLR_PALEGRAY = 15; CLR_BROWN = 14;
  ID_OK = 1; ID_CANCEL = 2;
  { menus }
  idFile = 100; idOpen = 101; idRom = 102; idHouseRom = 103; idFReset = 104; idExit = 105;
  idPaste = 106; idNewD64 = 107; idWProt = 108;
  idMach = 200; idPause = 201; idReset = 202; idPower = 203; idSpeedM = 204; idRestore = 205;
  idVideoM = 206; idFull = 207; idEject = 208;
  idSpd0 = 210;                        { 210 a 212 : normale, double, maximale }
  idPal = 220; idNtsc = 221;
  idOpt = 300; idKbdM = 301; idKbdPos = 302; idKbdSym = 303; idJoyM = 304; idSoundOn = 308;
  idZoomM = 309; idDiskDir = 315;
  idJoy0 = 305;                        { 305 a 307 : aucune, port 2, port 1 }
  idZoom0 = 310;                       { 310 a 312 : x1, x1,5, x2 }
  idHelpM = 400; idUsage = 401; idKeysHelp = 402; idAbout = 403;
  StatH = 22;
  TimerId = 1;
  RingS = 16384;
  RingBytes = RingS * 4;
  OutRate = 44100;

Type
  PByte = ^Byte;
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
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KVideo(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVideo';
Function KKbdRead(P, Flags : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdRead';

Var
  Hab, Hmq, Frame, Client, MenuHw : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;
  TestMode : Boolean;
  DlgEnd, DlgFr, DlgCl, DlgW, DlgH : LongInt;
  DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes, FdTitle : String;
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
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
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
  AppName := #144'mulateur C64';
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K + 1, 255)) Else ExtOf := '';
End;

{ milliseconde du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;

{ journal : port serie COM1 (mode /TEST) }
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

Procedure Out(S : String);
Begin
  Log(S);
End;

{ grand bloc de memoire (hors de la fenetre de 4 Mo du programme) }
Function BigMem(N : LongInt) : Pointer;
Var A : LongInt;
Begin
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  BigMem := Pointer(A);
End;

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

{ fichiers de l'hote pour le lecteur 8 et les programmes ouverts }
Function HostReadFile(Path : String) : LongInt;
Var H, A, Got : LongInt;
Begin
  HostReadFile := -1;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Got := 0;
  If DosRead(H, LongInt(@FileBuf), MaxFile, LongInt(@Got)) <> 0 Then Got := -1;
  Dummy := DosClose(H);
  HostReadFile := Got;
End;

Function HostWriteFile(Path : String; N : LongInt) : LongInt;
Var H, A, Put : LongInt;
Begin
  HostWriteFile := -1;
  H := 0; A := 0;
  { creer ou remplacer (12h), ecriture seule, partage permis (41h) }
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Put := 0;
  If DosWrite(H, LongInt(@FileBuf), N, LongInt(@Put)) <> 0 Then Put := -1;
  Dummy := DosClose(H);
  HostWriteFile := Put;
End;

Procedure HostAppendFile(Path : String; N : LongInt);
Var H, A, Put : LongInt;
Begin
  H := 0; A := 0;
  { ouvrir ou creer (11h), ecriture seule }
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then Exit;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@A));
  Put := 0;
  Dummy := DosWrite(H, LongInt(@FileBuf), N, LongInt(@Put));
  Dummy := DosClose(H);
End;

Procedure HostDelete(Path : String);
Begin
  Dummy := DosDelete(Z(Path));
End;

Function HostWriteMem(Path : String; Adr, N : LongInt) : LongInt;
Var H, A, Put : LongInt;
Begin
  HostWriteMem := -1;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Put := 0;
  If DosWrite(H, Adr, N, LongInt(@Put)) <> 0 Then Put := -1;
  If DosClose(H) <> 0 Then Put := -1;
  HostWriteMem := Put;
End;

Function HostRename(Old, New : String) : Boolean;
Begin
  HostRename := DosMove(Z(Old), Z2(New)) = 0;
End;

{ ouverture d'un fichier existant en lecture et ecriture (42h : partage
  permis) : refusee sur un CD-ROM ou un fichier en lecture seule }
Function HostWritable(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  HostWritable := False;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $42, 0) <> 0 Then Exit;
  Dummy := DosClose(H);
  HostWritable := True;
End;

{ fichiers .PRG et .SEQ du repertoire du lecteur 8 (FILEFINDBUF3 :
  +12 taille, +24 attributs, +28 longueur du nom, +29 nom) }
Procedure HostList(Pat : String);
Var H, N, Rc, Off, K, I, Sz : LongInt; S, B, E, Disp : String;
Begin
  DirCnt := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z(HdDir + '*.*'), LongInt(@H), $27, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      S := '';
      For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
      { FILEFINDBUF3 : taille du fichier (cbFile) en +16 }
      Sz := RdB(LongInt(@FindBuf) + Off + 16) Or (RdB(LongInt(@FindBuf) + Off + 17) Shl 8) Or
            (RdB(LongInt(@FindBuf) + Off + 18) Shl 16);
      B := UpStr(S);
      I := Pos('.', B);
      E := '';
      If I > 0 Then
      Begin
        E := Copy(B, I + 1, 3);
        B := Copy(B, 1, I - 1);
      End;
      If ((E = 'PRG') Or (E = 'SEQ')) And (DirCnt < 144) Then
      Begin
        Disp := B;
        For I := 1 To Length(Disp) Do If Disp[I] = '_' Then Disp[I] := ' ';
        If (Pat = '*') Or NameMatch(Pat, Disp) Then
        Begin
          DirNames[DirCnt] := Disp;
          DirSizes[DirCnt] := (Sz + 253) Div 254;
          If E = 'SEQ' Then DirKind[DirCnt] := 1 Else DirKind[DirCnt] := 0;
          Inc(DirCnt);
        End;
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
  Dummy := PrfQueryProfileString(-1, Z('C64'), Z2(Key), 0, LongInt(@B), 290);
  PrfGet := GetZ(LongInt(@B));
End;

Procedure PrfPut(Key, Value : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), Value);
  Dummy := PrfWriteProfileString(-1, Z('C64'), Z2(Key), LongInt(@B));
End;

Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var S : String;
Begin
  S := PrfGet(Key);
  If S = '' Then PrfInt := Def Else PrfInt := SVal(S, Def);
End;

{ appel d'une fonction d'une DLL par son adresse (cinq parametres) }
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

{ trace des instructions : seulement dans le banc d'essai de Linux }
Function HexW(V : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 3 DownTo 0 Do S := S + H[((V Shr (I * 4)) And 15) + 1];
  HexW := S;
End;

Procedure TraceOut(Pc : LongInt);
Begin
  Out('PC=' + HexW(Pc) + ' OP=' + HexW(Rd(Pc)) + ' A=' + HexW(RA) + ' X=' + HexW(RX) + ' Y=' + HexW(RY) +
      ' S=' + HexW(RS) + ' C=' + IStr(FC) + ' Z=' + IStr(FZ) + ' N=' + IStr(FN));
End;

{ ==================================================================== }
{ Etat de l'application                                                 }
{ ==================================================================== }

Const
  ZoomTab : Array[0..2] Of LongInt = (2, 3, 4);     { x1, x1,5, x2 (en demis) }
  DefTab : Array[0..15] Of LongInt = (
    $FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000,
    $808080, $000080, $800000, $800080, $008000, $008080, $808000, $CCCCCC);
  PmVga : Array[0..15] Of LongInt = (15, 9, 12, 13, 10, 11, 14, 0, 8, 1, 4, 5, 2, 3, 6, 7);
  Vga16 : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

Var
  { reglages (OS2.INI, application C64) }
  RomPath : String;                    { ROM chargee ('' : ROM maison) }
  Zoom, SpeedIdx, JoyMode : LongInt;   { JoyMode : 0 aucune, 1 pave -> port 2, 2 pave -> port 1 }
  KbdPositional : Boolean;
  FullScr, FsMode : Boolean;
  SndOn : Boolean;
  { marche }
  Paused, MenuOn : Boolean;
  InDlg : LongInt;
  T0, FramesDone : LongInt;
  FrameRate : Real;
  FpsT, FpsN, FpsVal : LongInt;
  LastErr : String;
  RomOk : Boolean;
  { fenetre }
  CliW, CliH, ScrPW, ScrPH, ScrBpp : LongInt;
  SavX, SavY, SavW, SavH : LongInt;
  StatTxt : Array[0..3] Of String[80];
  StatDirty : Boolean;
  OsdT : LongInt;
  OsdMsg : String[80];

{ ==================================================================== }
{ Son : flux de MDM.DLL (sans elle ou sans carte, l'emulateur est muet) }
{ ==================================================================== }

Var
  MdmMod, FnStream, FnFeed, FnStop, FnInfo : LongInt;
  StreamOn, SndErr : LongInt;
  Fed : LongInt;
  LastSmp : LongInt;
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

Procedure SndPad(N : LongInt);
Var K, P : LongInt;
Begin
  For K := 1 To N Do
  Begin
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, LastSmp); WrW(LongInt(@Ring) + P + 2, LastSmp);
    Inc(Fed);
  End;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0; LastSmp := 0;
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

{ position que devrait avoir l'ecriture d'apres l'horloge (0,2 s
  d'avance) }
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

{ son d'une image (AudBuf, 22 050 Hz mono) vers l'anneau (44 100 Hz
  stereo, chaque echantillon donne deux trames) }
Procedure SndFrame;
Var K, P, T, V, M : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  T := SndTarget;
  If Fed > T + 4410 Then Exit;
  If Fed < T - 4410 Then SndPad(MinL(T - Fed, RingS Div 2));
  For K := 0 To AudN - 1 Do
  Begin
    V := AudBuf[K];
    M := (V + LastSmp) Div 2;
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, M); WrW(LongInt(@Ring) + P + 2, M);
    Inc(Fed);
    P := (Fed Mod RingS) * 4;
    WrW(LongInt(@Ring) + P, V); WrW(LongInt(@Ring) + P + 2, V);
    Inc(Fed);
    LastSmp := V;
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
{ Clavier : moniteur du clavier (touches tenues et relachees) pour le   }
{ clavier positionnel et la manette du pave numerique                   }
{ ==================================================================== }

Var
  MonOn, MonBusy : Boolean;
  KeyDown : Array[0..255] Of Boolean;  { code de balayage (+ 128 : prefixe E0h) }
  KeyLatch : Array[0..255] Of Byte;    { images ou la touche reste tenue au moins }
  KeyRel : Array[0..255] Of Boolean;   { relachement venu pendant ce temps }
  KeyT : Array[0..255] Of LongInt;     { sans moniteur : fin de l'appui (ms) }
  MonPk : Array[0..3] Of LongInt;
  PosMap : Array[0..255] Of LongInt;   { touche du C64 (+ 256 : avec Maj), -1 : aucune }

Procedure KeysClear;
Var K : LongInt;
Begin
  For K := 0 To 255 Do
  Begin
    KeyDown[K] := False;
    KeyT[K] := 0;
    KeyLatch[K] := 0;
    KeyRel[K] := False;
  End;
End;

Procedure PosSet(Sc : LongInt; C : Char; Sh : Boolean);
Var K : LongInt;
Begin
  K := KeyCode(Ord(C));
  If (K >= 0) And Sh Then K := K + 256;
  PosMap[Sc] := K;
End;

{ disposition positionnelle : la touche du PC a la place de celle du C64
  (rangee des chiffres, QWERTY, ASDF, ZXCV) }
Procedure InitPosMap;
Const
  R1 : String[12] = '1234567890+-';
  R2 : String[12] = 'QWERTYUIOP@*';
  R3 : String[12] = 'ASDFGHJKL:;';
  R4 : String[12] = 'ZXCVBNM,./';
Var I : LongInt;
Begin
  For I := 0 To 255 Do PosMap[I] := -1;
  For I := 1 To Length(R1) Do PosSet(1 + I, R1[I], False);
  For I := 1 To Length(R2) Do PosSet($0F + I, R2[I], False);
  For I := 1 To Length(R3) Do PosSet($1D + I, R3[I], False);
  For I := 1 To Length(R4) Do PosSet($2B + I, R4[I], False);
  PosMap[$01] := KM_STOP;                 { Echap : RUN/STOP }
  PosMap[$0E] := KM_DEL;                  { retour arriere : INST/DEL }
  PosMap[$0F] := KM_CTRL;                 { Tab : CTRL }
  PosMap[$1C] := KM_RETURN;
  PosMap[$1D] := KM_CBM;                  { Ctrl : touche Commodore }
  PosSet($29, #95, False);                { ` : fleche gauche }
  PosSet($2B, '=', False);                { \ : = }
  PosMap[$2A] := KM_LSHIFT;
  PosMap[$36] := KM_RSHIFT;
  PosMap[$39] := KM_SPACE;
  PosMap[$3B] := KM_F1; PosMap[$3C] := KM_F1 + 256;
  PosMap[$3D] := KM_F3; PosMap[$3E] := KM_F3 + 256;
  PosMap[$3F] := KM_F5; PosMap[$40] := KM_F5 + 256;
  PosMap[$41] := KM_F7; PosMap[$42] := KM_F7 + 256;
  PosMap[128 + $47] := KM_HOME;           { Origine : CLR/HOME }
  PosSet(128 + $4F, #156, False);         { Fin : livre }
  PosSet(128 + $51, #94, False);          { Page suivante : fleche haut }
  PosMap[128 + $49] := KM_RESTORE;        { Page precedente : RESTORE }
  PosMap[128 + $52] := KM_DEL + 256;      { Inser : INST }
  PosMap[128 + $53] := KM_DEL;            { Suppr : DEL }
  PosMap[128 + $48] := KM_DOWN + 256;     { fleches }
  PosMap[128 + $50] := KM_DOWN;
  PosMap[128 + $4B] := KM_RIGHT + 256;
  PosMap[128 + $4D] := KM_RIGHT;
  PosMap[128 + $1C] := KM_RETURN;
  PosMap[128 + $1D] := KM_CBM;
End;

{ lit les paquets du moniteur ; rend au systeme les frappes (pas les
  relachements ni les changements d'etat) }
{ appui ou relachement lu par le moniteur (ou en plein ecran) : une touche
  frappee vite (appui et relachement dans la meme lecture) reste tenue
  trois images, pour que le KERNAL la voie dans sa lecture du clavier }
Procedure KeySet(Sc : LongInt; Down : Boolean);
Begin
  Sc := Sc And 255;
  If Down Then
  Begin
    KeyDown[Sc] := True;
    KeyLatch[Sc] := 3;
    KeyRel[Sc] := False;
  End
  Else If KeyLatch[Sc] > 0 Then KeyRel[Sc] := True
  Else KeyDown[Sc] := False;
End;

Procedure MonPoll;
Var Sc, Xt, N : LongInt;
Begin
  N := 0;
  While (N < 64) And (KMonIo(0, 1, LongInt(@MonPk)) = 1) Do
  Begin
    Inc(N);
    Sc := (MonPk[0] Shr 8) And 127;
    Xt := MonPk[1];
    If (Xt And $10000) <> 0 Then Sc := Sc + 128;
    If (Sc And 127) <> 0 Then
    Begin
      KeySet(Sc, (Xt And $20000) = 0);
      If (PosMap[Sc] = KM_RESTORE) And ((Xt And $20000) = 0) And KbdPositional Then RestoreNmi := True;
    End;
    If (Xt And $60000) = 0 Then Dummy := KMonIo(0, 2, LongInt(@MonPk));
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
    MonPoll;
    Dummy := KMonIo(0, 0, 0);
    MonOn := False;
    KeysClear;
  End;
End;

{ sans moniteur : une frappe (WM_CHAR) tient la touche un moment }
Procedure KeyTyped(Sc : LongInt);
Var Now : LongInt;
Begin
  If (Sc <= 0) Or (Sc > 255) Then Exit;
  Now := NowMs;
  If KeyT[Sc] > Now Then KeyT[Sc] := Now + 120 Else KeyT[Sc] := Now + 560;
End;

Function KeyHeld(Sc : LongInt) : Boolean;
Begin
  If MonOn Then KeyHeld := KeyDown[Sc And 255]
  Else KeyHeld := KeyT[Sc And 255] > NowMs;
End;

{ manette sur le pave numerique : 8 2 4 6 (et 7 9 1 3), 0 ou 5 = tir }
Function PadJoy : LongInt;
Var J : LongInt;
Begin
  J := 0;
  If KeyHeld($48) Or KeyHeld($47) Or KeyHeld($49) Then J := J Or 1;
  If KeyHeld($50) Or KeyHeld($4F) Or KeyHeld($51) Then J := J Or 2;
  If KeyHeld($4B) Or KeyHeld($47) Or KeyHeld($4F) Then J := J Or 4;
  If KeyHeld($4D) Or KeyHeld($49) Or KeyHeld($51) Then J := J Or 8;
  If KeyHeld($52) Or KeyHeld($4C) Then J := J Or 16;
  PadJoy := J;
End;

{ etat du clavier positionnel et de la manette avant une image }
Procedure UpdateInput;
Var I, K : LongInt; Sh : Boolean;
Begin
  For I := 0 To 71 Do KeyPos[I] := False;
  { Alt n'est pas une touche du C64 : Alt+lettre sert aux menus de PM }
  If KbdPositional And MonOn And Not (KeyDown[$38] Or KeyDown[$B8]) Then
  Begin
    Sh := False;
    For I := 0 To 255 Do
      If KeyDown[I] Then
      Begin
        If (JoyMode <> 0) And (I >= $47) And (I <= $53) Then Continue;
        K := PosMap[I];
        If (K >= 0) And ((K And 255) <> KM_RESTORE) Then
        Begin
          KeyPos[K And 255] := True;
          If K >= 256 Then Sh := True;
        End;
      End;
    If Sh Then KeyPos[KM_LSHIFT] := True;
  End;
  Joy1 := 0; Joy2 := 0;
  If JoyMode = 1 Then Joy2 := PadJoy
  Else If JoyMode = 2 Then Joy1 := PadJoy;
  MergeKeys;
  For I := 0 To 255 Do
    If KeyLatch[I] > 0 Then
    Begin
      Dec(KeyLatch[I]);
      If (KeyLatch[I] = 0) And KeyRel[I] Then
      Begin
        KeyDown[I] := False;
        KeyRel[I] := False;
      End;
    End;
End;

{ clavier symbolique : caractere ou touche virtuelle de PM }
Procedure SymKey(Fl, Ch, Vk : LongInt);
Var K : LongInt;
Begin
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    K := -1;
    Case Vk Of
      VK_BACKSPACE, VK_DELETE : K := KM_DEL;
      VK_INSERT : K := KM_DEL + 256;
      VK_NEWLINE, VK_ENTER : K := KM_RETURN;
      VK_ESC : K := KM_STOP;
      VK_HOME : If (Fl And KC_SHIFT) <> 0 Then K := KM_HOME + 256 Else K := KM_HOME;
      VK_LEFT : K := KM_RIGHT + 256;
      VK_RIGHT : K := KM_RIGHT;
      VK_UP : K := KM_DOWN + 256;
      VK_DOWN : K := KM_DOWN;
      VK_PAGEUP : K := KM_RESTORE;
      VK_TAB : K := -1;
    End;
    If (Vk >= VK_F1) And (Vk <= VK_F1 + 7) Then
    Begin
      Case (Vk - VK_F1) Div 2 Of
        0 : K := KM_F1;
        1 : K := KM_F3;
        2 : K := KM_F5;
      Else
        K := KM_F7;
      End;
      If Odd(Vk - VK_F1) Then K := K + 256;
    End;
    If K >= 0 Then
    Begin
      PressKey(K);
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Ch < 256) Then
  Begin
    { quelques caracteres de la page 850 : livre, accents sans accent }
    If Ch = 156 Then Begin PressKey(KeyCode(156)); Exit; End;
    If (Ch = 130) Or (Ch = 136) Or (Ch = 137) Or (Ch = 138) Then Ch := Ord('e')
    Else If (Ch = 133) Or (Ch = 131) Then Ch := Ord('a')
    Else If Ch = 135 Then Ch := Ord('c')
    Else If (Ch = 151) Or (Ch = 150) Then Ch := Ord('u')
    Else If Ch = 147 Then Ch := Ord('o')
    Else If (Ch = 139) Or (Ch = 140) Then Ch := Ord('i');
    PressChar(Ch);
  End;
End;

{ ==================================================================== }
{ Image : 384 x 272 points vers la fenetre (24 bits, 256 couleurs ou    }
{ 16 couleurs tramees)                                                  }
{ ==================================================================== }

Var
  OutMode : LongInt;
  OutBuf : PBytes;
  OutMax : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Pal24 : Array[0..15] Of LongInt;
  DitA, DitB, DitT : Array[0..15] Of LongInt;
  XMap, YMap : Array[0..2047] Of LongInt;
  AreaW, AreaH, ImgX, ImgY, ImgW, ImgH, OutStride : LongInt;

Procedure InitPal;
Var I, C, R : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    C := VicRgb[I];
    { une couleur par defaut de PM serait changee en couleur du VGA }
    For R := 0 To 15 Do
      If C = DefTab[R] Then C := C Xor 1;
    If C = 0 Then C := $010101;
    Pal24[I] := C;
  End;
End;

Function Dist(A, B : LongInt) : LongInt;
Var R, G, Bl : LongInt;
Begin
  R := ((A Shr 16) And 255) - ((B Shr 16) And 255);
  G := ((A Shr 8) And 255) - ((B Shr 8) And 255);
  Bl := (A And 255) - (B And 255);
  Dist := R * R * 3 + G * G * 4 + Bl * Bl * 2;
End;

Procedure InitDither;
Var I, A, B, T, C, M, D, Best, R, G, Bl : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    Best := $7FFFFFFF;
    DitA[I] := 7; DitB[I] := 7; DitT[I] := 0;
    For A := 0 To 15 Do
      For B := A To 15 Do
        For T := 0 To 16 Do
        Begin
          C := Vga16[PmVga[A]]; M := Vga16[PmVga[B]];
          R := (((C Shr 16) And 255) * (16 - T) + ((M Shr 16) And 255) * T) Div 16;
          G := (((C Shr 8) And 255) * (16 - T) + ((M Shr 8) And 255) * T) Div 16;
          Bl := ((C And 255) * (16 - T) + (M And 255) * T) Div 16;
          D := Dist((R Shl 16) Or (G Shl 8) Or Bl, VicRgb[I]);
          If (T > 0) And (T < 16) Then D := D + Dist(C, M) Div 12;
          If D < Best Then
          Begin
            Best := D;
            DitA[I] := A; DitB[I] := B; DitT[I] := T;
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
    If (OutMode = 1) And (I < 16) Then C := Pal24[I]
    Else If (OutMode = 2) And (I < 16) Then C := DefTab[I];
    A := LongInt(@Bmi) + 16 + I * 4;
    WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255); WrB(A + 3, 0);
  End;
End;

Procedure Layout;
Var W, H, K : LongInt;
Begin
  AreaW := CliW;
  If FullScr Then AreaH := CliH Else AreaH := MaxL(1, CliH - StatH);
  H := AreaH;
  W := H * ScrW Div ScrH;
  If W > AreaW Then
  Begin
    W := AreaW;
    H := W * ScrH Div ScrW;
  End;
  If FullScr And (H >= ScrH) Then
  Begin
    K := H Div ScrH;
    If ScrW * K <= AreaW Then
    Begin
      H := ScrH * K; W := ScrW * K;
    End;
  End;
  If W > 2048 Then W := 2048;
  If H > 2048 Then H := 2048;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  ImgW := W; ImgH := H;
  ImgX := (AreaW - W) Div 2;
  If FullScr Then ImgY := (AreaH - H) Div 2 Else ImgY := StatH + (AreaH - H) Div 2;
  For K := 0 To W - 1 Do XMap[K] := K * ScrW Div W;
  For K := 0 To H - 1 Do YMap[K] := K * ScrH Div H;
  If OutMode = 0 Then OutStride := (W * 3 + 3) And Not 3 Else OutStride := (W + 3) And Not 3;
  If OutStride * H + 8 > OutMax Then
  Begin
    ImgH := (OutMax - 8) Div OutStride;
    H := ImgH;
  End;
  SetBmi(W, H);
End;

Procedure RenderOut;
Var Y, X, R, Sy, Src, A, Prev, C : LongInt; PL : PLong;
Begin
  If OutBuf = Nil Then Exit;
  Prev := -1;
  For R := 0 To ImgH - 1 Do
  Begin
    Y := ImgH - 1 - R;
    Sy := YMap[Y];
    A := LongInt(OutBuf) + R * OutStride;
    If (Sy = Prev) And (OutMode <> 2) Then
      Move(Pointer(A - OutStride)^, Pointer(A)^, OutStride)
    Else
    Begin
      Src := Sy * ScrW;
      If OutMode = 0 Then
      Begin
        For X := 0 To ImgW - 1 Do
        Begin
          PL := Pointer(A);
          PL^ := Pal24[FrameBuf[Src + XMap[X]] And 15];
          Inc(A, 3);
        End;
      End
      Else If OutMode = 1 Then
      Begin
        For X := 0 To ImgW - 1 Do
        Begin
          WrB(A, FrameBuf[Src + XMap[X]] And 15);
          Inc(A);
        End;
      End
      Else
      Begin
        For X := 0 To ImgW - 1 Do
        Begin
          C := FrameBuf[Src + XMap[X]] And 15;
          If Bayer[(Y And 3) * 4 + (X And 3)] < DitT[C] Then WrB(A, DitB[C]) Else WrB(A, DitA[C]);
          Inc(A);
        End;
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
  W1 := 84; W3 := 66; W4 := 106;
  If CliW < 370 Then W4 := 0;
  StatBox(Hps, 2, 2 + W1, StatTxt[0]);
  X := CliW - 2 - W3 - W4;
  StatBox(Hps, 4 + W1, X - 2, StatTxt[1]);
  StatBox(Hps, X, X + W3, StatTxt[2]);
  If W4 > 0 Then StatBox(Hps, X + W3 + 2, CliW - 2, StatTxt[3]);
  StatDirty := False;
End;

{ ecran sans ROM utilisable }
Procedure DrawIdle(Hps : LongInt);
Var Cy : LongInt;
Begin
  FillR(Hps, ImgX, ImgY, ImgX + ImgW, ImgY + ImgH, CLR_DARKBLUE);
  Cy := ImgY + ImgH Div 2;
  TextAt(Hps, ImgX, Cy + 12, ImgX + ImgW, Cy + 36, AppName, CLR_WHITE, CLR_DARKBLUE, DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 12, ImgX + ImgW, Cy + 8, 'Aucune ROM utilisable : ' + LastErr, CLR_PALEGRAY, CLR_DARKBLUE,
         DT_CENTER Or DT_VCENTER);
  TextAt(Hps, ImgX, Cy - 34, ImgX + ImgW, Cy - 14, 'Fichier - ROM maison d''OS2-Zero', CLR_PALEGRAY, CLR_DARKBLUE,
         DT_CENTER Or DT_VCENTER);
End;

{ ==================================================================== }
{ ROM : maison (C:\C64ROM.BIN, compilee par OS2PC -CC64ROM) ou chargee  }
{ ==================================================================== }

Function ExeDir : String;
Begin
  ExeDir := DirOf(FullName(ParamStr(0)));
End;

Function HouseRomFile : String;
Begin
  If FileExists(ExeDir + 'C64ROM.BIN') Then HouseRomFile := ExeDir + 'C64ROM.BIN'
  Else HouseRomFile := 'C:\C64ROM.BIN';
End;

Function LoadHouseRom : Boolean;
Var N, I : LongInt;
Begin
  LoadHouseRom := False;
  N := HostReadFile(HouseRomFile);
  If N <> 45056 Then
  Begin
    LastErr := 'C64ROM.BIN introuvable ou abim'#130'e';
    Exit;
  End;
  For I := 0 To N - 1 Do HouseImg[I] := FileBuf[I];
  UseHouseRom;
  LoadHouseRom := True;
End;

{ ROM d'origine : un fichier de 20 480 octets (BASIC, KERNAL,
  caracteres) ou de 16 384 (BASIC, KERNAL) }
Function LoadRomFile(Path : String) : Boolean;
Var N : LongInt;
Begin
  LoadRomFile := False;
  { la police de la ROM maison sert aux ROM de 16 384 octets }
  If Not HouseOk Then HouseOk := LoadHouseRom;
  N := HostReadFile(Path);
  If N < 0 Then
  Begin
    LastErr := 'fichier illisible';
    Exit;
  End;
  If Not UseRomImage(@FileBuf, N) Then
  Begin
    LastErr := 'il faut 20 480 octets (BASIC, KERNAL, caract'#138'res) ou 16 384 (BASIC, KERNAL)';
    Exit;
  End;
  RomName := BaseName(Path);
  LoadRomFile := True;
End;

Procedure ChooseRom;
Begin
  RomOk := False;
  HouseOk := LoadHouseRom;
  If RomPath <> '' Then
  Begin
    RomOk := LoadRomFile(RomPath);
    If Not RomOk Then RomPath := '';
  End;
  If Not RomOk Then RomOk := HouseOk;
  If RomOk And (RomPath = '') And HouseOk Then UseHouseRom;
End;

{ ==================================================================== }
{ Boites de dialogue (fenetres de PM grises)                            }
{ ==================================================================== }

Const
  DK_FILE = 1; DK_ABOUT = 2;
  ID_EF = 20; ID_LIST = 21;

Var
  DlgKind : LongInt;

Function DlgOpen(Kind : LongInt; Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgKind := Kind;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0; DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('C64DLG'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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

Function Btn(S : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or Style, X, Y, W, H, Id);
  If (Style And 15) <> 0 Then Gray(C);
  Btn := C;
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

{ dessin de la boite A propos : la machine (clavier brun et touches) }
Procedure DlgPaint(H : LongInt);
Var Hps, X, Y, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  If DlgKind = DK_ABOUT Then
  Begin
    X := 14; Y := DlgH - 104;
    FillR(Hps, X, Y, X + 132, Y + 50, CLR_BLACK);
    FillR(Hps, X + 2, Y + 2, X + 130, Y + 48, CLR_BROWN);
    For I := 0 To 9 Do FillR(Hps, X + 8 + I * 12, Y + 32, X + 17 + I * 12, Y + 40, CLR_PALEGRAY);
    For I := 0 To 9 Do FillR(Hps, X + 12 + I * 12, Y + 21, X + 21 + I * 12, Y + 29, CLR_PALEGRAY);
    For I := 0 To 8 Do FillR(Hps, X + 16 + I * 12, Y + 10, X + 25 + I * 12, Y + 18, CLR_PALEGRAY);
    FillR(Hps, X + 36, Y + 3, X + 96, Y + 8, CLR_PALEGRAY);
    FillR(Hps, X + 112, Y + 10, X + 124, Y + 18, CLR_RED);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ---------------------------------------------- boite Ouvrir }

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
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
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

Var
  FdOkLbl : String[20];         { texte du bouton (Ouvrir, ou Creer) }

Function FileDialog(Title, Mask : String; Var Name : String) : Boolean;
Var W, H : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen(DK_FILE, Title, W, H) Then Exit;
  Dummy := Lbl('Nom du fichier :', 10, H - 28, W - 20, 20, 10);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  Dummy := Lbl('R'#130'pertoire :', 10, H - 78, 100, 20, 11);
  DlgDl := Lbl('', 110, H - 78, W - 120, 20, 12);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  Dummy := Btn(FdOkLbl, BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  FdOkLbl := 'Ouvrir';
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

{ ------------------------------------------------------- A propos }

Procedure AboutDialog;
Var W, H : LongInt;
Begin
  W := 470; H := 214;
  If Not DlgOpen(DK_ABOUT, 'A propos de l'''#130'mulateur C64', W, H) Then Exit;
  Dummy := Lbl(AppName, 160, H - 34, W - 170, 20, 0);
  Dummy := Lbl('OS2-Zero (Presentation Manager)', 160, H - 56, W - 170, 20, 0);
  Dummy := Lbl('6510, VIC-II, SID, 2 CIA, lecteur 8', 160, H - 80, W - 170, 20, 0);
  Dummy := Lbl('ROM maison en Pascal (OS2PC -CC64ROM)', 160, H - 100, W - 170, 20, 0);
  Dummy := Lbl('ROM : ' + RomName, 160, H - 120, W - 170, 20, 0);
  Dummy := Lbl('Copyright (C) 2026 Gladir.com', 160, H - 148, W - 170, 20, 0);
  Dummy := Btn('OK', BS_PUSHBUTTON Or BS_DEFAULT, (W - 96) Div 2, 8, 96, 26, ID_OK);
  Dummy := DlgRun(0);
  DlgClose;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL : If DlgKind = DK_FILE Then FileControl(Mp1);
    WM_COMMAND :
      Begin
        If (DlgKind = DK_FILE) And (Lo16(Mp1) = ID_OK) Then
        Begin
          If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
        End
        Else If Lo16(Mp1) = ID_OK Then DlgEnd := ID_OK
        Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
      End;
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

Procedure BuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOpen, '~Ouvrir un programme (.PRG, .D64)...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, idEject, '~Ejecter la disquette .D64');
  MItem(MIS_TEXT, 0, idNewD64, '~Nouvelle image .D64...');
  MItem(MIS_TEXT, 0, idWProt, 'Pro~t'#130'ger la disquette en '#130'criture');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idPaste, '~Taper le texte du presse-papiers' + Chr(9) + 'Maj+Inser');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idRom, '~Charger une autre ROM...');
  MItem(MIS_TEXT, 0, idHouseRom, 'ROM ~maison d''OS2-Zero');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idFReset, '~R'#130'initialiser' + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, idExit, '~Quitter' + Chr(9) + 'Alt+F4');
  MenuClose(H1, 12);
  { Machine }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idMach, '~Machine');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idPause, '~Pause' + Chr(9) + 'Pause');
  MItem(MIS_TEXT, 0, idReset, '~R'#130'initialisation' + Chr(9) + 'Ctrl+R');
  MItem(MIS_TEXT, 0, idPower, '~Mise sous tension' + Chr(9) + 'Ctrl+T');
  MItem(MIS_TEXT, 0, idRestore, 'Touche R~ESTORE' + Chr(9) + 'Page pr'#130'c.');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSpeedM, '~Vitesse');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idSpd0, '~Normale');
  MItem(MIS_TEXT, 0, idSpd0 + 1, '~Double');
  MItem(MIS_TEXT, 0, idSpd0 + 2, '~Maximale');
  MenuClose(H2, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idVideoM, 'Vi~d'#130'o');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idPal, '~PAL (50 images par seconde)');
  MItem(MIS_TEXT, 0, idNtsc, '~NTSC (60 images par seconde)');
  MenuClose(H2, 2);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idFull, 'Plein '#130'~cran' + Chr(9) + 'Alt+Entr'#130'e');
  MenuClose(H1, 9);
  { Options }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idKbdM, '~Clavier');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idKbdPos, '~Positionnel (touches '#133' la place de celles du C64)');
  MItem(MIS_TEXT, 0, idKbdSym, '~Symbolique (caract'#138'res du clavier du PC)');
  MenuClose(H2, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idJoyM, '~Manette');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idJoy0, '~Aucune');
  MItem(MIS_TEXT, 0, idJoy0 + 1, 'Pav'#130' num'#130'rique sur le port ~2');
  MItem(MIS_TEXT, 0, idJoy0 + 2, 'Pav'#130' num'#130'rique sur le port ~1');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, idSoundOn, '~Son' + Chr(9) + 'Ctrl+S');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idZoomM, '~Taille de l''image');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idZoom0, 'x ~1');
  MItem(MIS_TEXT, 0, idZoom0 + 1, 'x 1~,5');
  MItem(MIS_TEXT, 0, idZoom0 + 2, 'x ~2');
  MenuClose(H2, 3);
  MenuClose(H1, 4);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idUsage, '~Utilisation');
  MItem(MIS_TEXT, 0, idKeysHelp, '~Touches');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de l'''#130'mulateur C64...');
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
End;

Procedure SetTitle;
Var S : String;
Begin
  S := AppName;
  If ProgName <> '' Then S := S + ' - ' + BaseName(ProgName);
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure ResetClock;
Begin
  T0 := NowMs;
  FramesDone := 0;
  If PalMode Then FrameRate := 50.1245 / 1000.0 Else FrameRate := 59.826 / 1000.0;
  If SpeedIdx = 1 Then FrameRate := FrameRate * 2.0;
End;

Procedure PowerOn;
Begin
  ResetMachine(True);
  Paused := False;
  ResetClock;
End;

Procedure OpenProgram(Path : String);
Var E : String;
Begin
  E := ExtOf(Path);
  If Not OpenHostFile(Path, E) Then
  Begin
    Dummy := MsgBox('Impossible d''ouvrir :|' + Path + '||' + OpenErr, MB_OK Or MB_ERROR);
    Exit;
  End;
  { un programme se lance dans une machine fraiche (sauf une disquette
    ouverte alors que le BASIC attend) }
  If (E <> 'D64') Or Not BootDone Then PowerOn;
  Paused := False;
  SetTitle;
  If E = 'D64' Then Osd('Disquette ' + BaseName(Path) + ' dans le lecteur 8')
  Else Osd(BaseName(Path) + ' charg'#130);
  ResetClock;
  Redraw;
End;

Procedure DoOpen;
Var S : String;
Begin
  If ProgName <> '' Then S := DirOf(ProgName)
  Else If DirExists('C:\C64') Then S := 'C:\C64\'
  Else S := CurDir;
  Inc(InDlg);
  MonSet(False);
  If FileDialog('Ouvrir un programme', '*.PRG;*.D64;*.T64;*.BAS', S) Then
  Begin
    Dec(InDlg);
    OpenProgram(S);
  End
  Else Dec(InDlg);
  ResetClock;
End;

{ Fichier, Nouvelle image .D64 : 35 pistes formatees (BAM et repertoire
  neufs, 664 blocs libres), mise dans le lecteur 8 }
Procedure DoNewD64;
Var S, Nm : String; I : LongInt; Go : Boolean;
Begin
  If DirExists('C:\C64') Then S := 'C:\C64\NOUVEAU.D64' Else S := CurDir + 'NOUVEAU.D64';
  Inc(InDlg);
  MonSet(False);
  FdOkLbl := 'Cr'#130'er';
  Go := FileDialog('Nouvelle image .D64', '*.D64', S);
  If Go And (ExtOf(S) = '') Then S := S + '.D64';
  If Go And FileExists(S) Then
    Go := MsgBox('Remplacer l''image existante ?|' + S, MB_YESNO Or MB_WARNING) = MBID_YES;
  If Go Then
  Begin
    { nom du disque : le nom du fichier, sans extension }
    Nm := UpStr(BaseName(S));
    I := Pos('.', Nm);
    If I > 0 Then Nm := Copy(Nm, 1, I - 1);
    If Length(Nm) > 16 Then Nm := Copy(Nm, 1, 16);
    HostCloseAll;
    D64Blank(Nm, '01');
    D64Name := S;
    D64WP := False;
    D64HostRo := False;
    If D64Flush Then Osd('Disquette ' + BaseName(S) + ' format'#130'e dans le lecteur 8')
    Else
    Begin
      EjectD64;
      Dummy := MsgBox('Impossible d'''#130'crire :|' + S, MB_OK Or MB_ERROR);
    End;
  End;
  Dec(InDlg);
  ResetClock;
End;

Procedure DoRom;
Var S : String;
Begin
  If RomPath <> '' Then S := RomPath Else S := 'C:\';
  Inc(InDlg);
  MonSet(False);
  If FileDialog('Charger une autre ROM', '*.BIN;*.ROM;*.*', S) Then
  Begin
    If LoadRomFile(S) Then
    Begin
      RomPath := S;
      RomOk := True;
      PrfPut('ROM', RomPath);
      PowerOn;
      Osd('ROM ' + BaseName(S));
    End
    Else Dummy := MsgBox('ROM refus'#130'e :|' + S + '||' + LastErr, MB_OK Or MB_ERROR);
  End;
  Dec(InDlg);
  ResetClock;
  Redraw;
End;

Procedure DoHouseRom;
Begin
  If LoadHouseRom Then
  Begin
    HouseOk := True;
    RomOk := True;
    RomPath := '';
    PrfPut('ROM', '');
    PowerOn;
    Osd('ROM maison d''OS2-Zero');
  End
  Else Dummy := MsgBox('ROM maison introuvable : ' + HouseRomFile, MB_OK Or MB_ERROR);
  Redraw;
End;

{ texte du presse-papiers tape au clavier (tampon du KERNAL) }
Procedure DoPaste;
Var A, I, C : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    I := 0;
    C := RdB(A);
    While (C <> 0) And (I < 60000) Do
    Begin
      If C <> 10 Then TypeChar(C);
      Inc(I);
      C := RdB(A + I);
    End;
  End;
  Dummy := WinCloseClipbrd(Hab);
  If A <> 0 Then Osd('Texte tap'#130' (' + IStr(I) + ' caract'#138'res)');
End;

Procedure HelpUsage;
Begin
  LClr;
  LAdd('L'''#130'mulateur fait tourner les programmes du C64 (ordinateur 8 bits de 1982) : ');
  LAdd('processeur 6510, VIC-II, SID, deux CIA. Par d'#130'faut il d'#130'marre sur la ROM maison d''OS2-Zero ');
  LAdd('(BASIC V2 et KERNAL '#130'crits en Pascal, compil'#130's par OS2PC -CC64ROM).||');
  LAdd('Fichier - Ouvrir un programme : .PRG (charg'#130' et lanc'#130'), .D64 (disquette mise dans le lecteur 8), ');
  LAdd('.T64 (bande), .BAS (listing tap'#130'). On peut aussi d'#130'poser un fichier sur l''objet Fen'#136'tre C64 du bureau.||');
  LAdd('Le lecteur 8 est le r'#130'pertoire C:\C64 : LOAD"$",8 liste les programmes, LOAD"NOM",8 et ');
  LAdd('SAVE"NOM",8 lisent et '#130'crivent NOM.PRG. L''imprimante (4) '#130'crit IMPRIM.TXT.||');
  LAdd('Une image .D64 mise dans le lecteur 8 se lit et s'''#130'crit comme une disquette du 1541 : SAVE, ');
  LAdd('OPEN 2,8,2,"NOM,S,W" (et ,A), canal 15 : S:NOM (effacer), R:NOUVEAU=ANCIEN, C:COPIE=NOM, ');
  LAdd('N:NOM,ID (formater), V (valider). Chaque fichier ferm'#130' est recopi'#130' aussit'#147't dans l''image. ');
  LAdd('Fichier - Nouvelle image .D64 en cr'#130'e une vide (664 blocs) ; Prot'#130'ger la disquette en '#130'criture ');
  LAdd('rend l''erreur 26, WRITE PROTECT ON (de m'#136'me pour une image sur CD-ROM).||');
  LAdd('Fichier - Charger une autre ROM accepte une image de 20 480 octets (BASIC, KERNAL, caract'#138'res).');
  Dummy := LMsgBox('Utilisation', MB_OK Or MB_INFORMATION);
End;

Procedure HelpKeys;
Begin
  LClr;
  LAdd('Clavier symbolique : on tape les caract'#138'res du PC (Maj+lettre : caract'#138're graphique). ');
  LAdd('Clavier positionnel : les touches du PC '#133' la place de celles du C64.||');
  LAdd('Echap = RUN/STOP, Origine = CLR/HOME, Retour arri'#138're = DEL, Inser = INST, ');
  LAdd('fl'#138'ches = curseur, F1 a F8 = F1 a F8, Page pr'#130'c. = RESTORE, Tab = CTRL, Ctrl = touche Commodore.||');
  LAdd('Manette (Options) : pav'#130' num'#130'rique 8 2 4 6 (et 7 9 1 3), 0 ou 5 = tir.||');
  LAdd('Ctrl+O ouvrir, Maj+Inser taper le presse-papiers, Pause ou Ctrl+P pause, Ctrl+R r'#130'initialiser, ');
  LAdd('Ctrl+T mise sous tension, Ctrl+S son, Alt+Entr'#130'e plein '#130'cran (Maj+Echap pour en sortir), Alt+F4 quitter.');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ taille de la fenetre pour le facteur Zoom }
Procedure ApplyZoom;
Var Rc : Array[0..3] Of LongInt; Swp : Array[0..8] Of LongInt; W, H, X, Y, Top : LongInt;
Begin
  If FullScr Then Exit;
  W := ScrW * ZoomTab[Zoom] Div 2;
  H := ScrH * ZoomTab[Zoom] Div 2 + StatH;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  FillChar(Swp, SizeOf(Swp), 0);
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  X := Swp[4]; Top := Swp[3] + Swp[1];
  If (Swp[1] = 0) Or (Swp[2] = 0) Then
  Begin
    X := (ScrPW - W) Div 2; Top := ScrPH - (ScrPH - H) Div 2;
  End;
  If X + W > ScrPW Then X := ScrPW - W;
  If X < 0 Then X := 0;
  Y := Top - H;
  If Y < 0 Then Y := 0;
  If Y + H > ScrPH Then Y := MaxL(0, ScrPH - H);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_RESTORE);
End;

Function ZoomFits(Z0 : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW * ZoomTab[Z0] Div 2;
  Rc[3] := ScrH * ZoomTab[Z0] Div 2 + StatH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  ZoomFits := (Rc[2] - Rc[0] <= ScrPW) And (Rc[3] - Rc[1] <= ScrPH);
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
    Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrPW; Rc[3] := ScrPH;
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
  If Not RomOk Then P := False;
  Paused := P;
  ResetClock;
  StatDirty := True;
End;

Procedure ToggleSound;
Begin
  SndOn := Not SndOn;
  PrfPut('SOUND', IStr(Ord(SndOn)));
  If SndOn Then Osd('Son activ'#130) Else Osd('Son coup'#130);
End;

Procedure Command(Id : LongInt);
Begin
  MenuOn := False;
  Case Id Of
    idOpen : DoOpen;
    idEject : Begin EjectD64; Osd('Lecteur 8 : C:\C64'); End;
    idNewD64 : DoNewD64;
    idWProt :
      If (D64 <> Nil) And Not D64HostRo Then
      Begin
        D64WP := Not D64WP;
        If D64WP Then Osd('Disquette prot'#130'g'#130'e en '#130'criture')
        Else Osd('Disquette accessible en '#130'criture');
      End;
    idPaste : DoPaste;
    idRom : DoRom;
    idHouseRom : DoHouseRom;
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idPause : SetPause(Not Paused);
    idFReset, idReset :
      If RomOk Then
      Begin
        { comme le bouton de remise a zero : la memoire reste }
        ResetMachine(False);
        SetPause(False);
        Osd('R'#130'initialis'#130);
      End;
    idPower : If RomOk Then Begin PowerOn; Osd('Mise sous tension'); End;
    idRestore : RestoreNmi := True;
    idFull : SetFull(Not FullScr);
    idPal, idNtsc :
      Begin
        SetVideo(Id = idPal);
        PrfPut('VIDEO', IStr(Ord(PalMode)));
        PowerOn;
      End;
    idKbdPos, idKbdSym :
      Begin
        KbdPositional := Id = idKbdPos;
        PrfPut('KEYBOARD', IStr(Ord(KbdPositional)));
      End;
    idSoundOn : ToggleSound;
    idUsage : HelpUsage;
    idKeysHelp : HelpKeys;
    idAbout : Begin Inc(InDlg); MonSet(False); AboutDialog; Dec(InDlg); End;
  Else
    If (Id >= idSpd0) And (Id <= idSpd0 + 2) Then
    Begin
      SpeedIdx := Id - idSpd0;
      PrfPut('SPEED', IStr(SpeedIdx));
    End
    Else If (Id >= idJoy0) And (Id <= idJoy0 + 2) Then
    Begin
      JoyMode := Id - idJoy0;
      PrfPut('JOYSTICK', IStr(JoyMode));
    End
    Else If (Id >= idZoom0) And (Id <= idZoom0 + 2) Then
    Begin
      Zoom := Id - idZoom0;
      PrfPut('ZOOM', IStr(Zoom));
      If FullScr Then SetFull(False);
      ApplyZoom;
    End;
  End;
  ResetClock;
  StatDirty := True;
End;

Procedure InitMenu;
Var K : LongInt;
Begin
  MenuAttr(idPause, MIA_CHECKED, Paused);
  MenuAttr(idEject, MIA_DISABLED, D64 = Nil);
  { protection : cochee pour une image protegee, grisee sans image ou
    pour une image que l'hote ne laisse pas modifier (CD-ROM) }
  MenuAttr(idWProt, MIA_CHECKED, (D64 <> Nil) And (D64WP Or D64HostRo));
  MenuAttr(idWProt, MIA_DISABLED, (D64 = Nil) Or D64HostRo);
  MenuAttr(idHouseRom, MIA_CHECKED, HouseRom And RomOk);
  For K := 0 To 2 Do MenuAttr(idSpd0 + K, MIA_CHECKED, K = SpeedIdx);
  MenuAttr(idPal, MIA_CHECKED, PalMode);
  MenuAttr(idNtsc, MIA_CHECKED, Not PalMode);
  MenuAttr(idKbdPos, MIA_CHECKED, KbdPositional);
  MenuAttr(idKbdSym, MIA_CHECKED, Not KbdPositional);
  For K := 0 To 2 Do MenuAttr(idJoy0 + K, MIA_CHECKED, K = JoyMode);
  For K := 0 To 2 Do
  Begin
    MenuAttr(idZoom0 + K, MIA_CHECKED, (K = Zoom) And Not FullScr);
    MenuAttr(idZoom0 + K, MIA_DISABLED, Not ZoomFits(K));
  End;
  MenuAttr(idFull, MIA_CHECKED, FullScr);
  MenuAttr(idSoundOn, MIA_CHECKED, SndOn);
  MenuAttr(idSoundOn, MIA_DISABLED, FnStream = 0);
End;

{ ==================================================================== }
{ Marche de l'emulation (minuterie de 10 ms)                            }
{ ==================================================================== }

Procedure SetStat(I : LongInt; S : String);
Begin
  If StatTxt[I] <> S Then
  Begin
    StatTxt[I] := S;
    StatDirty := True;
  End;
End;

Procedure UpdateStatus;
Var S : String;
Begin
  If Not RomOk Then S := 'Sans ROM'
  Else If Paused Then S := 'En pause'
  Else S := 'En marche';
  SetStat(0, S);
  If (OsdMsg <> '') And (NowMs < OsdT) Then S := OsdMsg
  Else
  Begin
    OsdMsg := '';
    If ProgName <> '' Then S := BaseName(ProgName) Else S := RomName;
  End;
  SetStat(1, S);
  If SpeedIdx = 2 Then S := IStr(FpsVal) + ' im/s'
  Else If SpeedIdx = 1 Then S := 'x 2'
  Else If StreamOn <> 0 Then S := 'Son'
  Else S := 'Muet';
  SetStat(2, S);
  If D64 <> Nil Then S := '8 : ' + BaseName(D64Name) Else S := '8 : C:\C64';
  SetStat(3, S);
End;

Procedure ShowFrame;
Var Hps : LongInt;
Begin
  Hps := WinGetPS(Client);
  RenderOut;
  Blit(Hps);
  If StatDirty Then DrawStatus(Hps);
  Dummy := WinReleasePS(Hps);
End;

Procedure OneFrame;
Begin
  UpdateInput;
  RunFrame;
  PendingStep;
End;

Procedure Tick;
Var Now, Due, N, I, Lim, Hps : LongInt; Want, Go, Snd : Boolean; S : String;
Begin
  Now := NowMs;
  If DiskErr Then
  Begin
    DiskErr := False;
    { le texte du message (WRITE PROTECT ON, DISK FULL...), qui tient
      dans la ligne d'etat ; le code se lit sur le canal 15 }
    I := Pos(',', DiskErrMsg);
    S := Copy(DiskErrMsg, I + 1, 255);
    I := Pos(',', S);
    If I > 0 Then S := Copy(S, 1, I - 1);
    Osd(S);
  End;
  Go := RomOk And Not Paused And Not MenuOn And (InDlg = 0) And (DlgFr = 0);
  Want := Go And (WinQueryActiveWindow(HWND_DESKTOP) = Frame) And (KbdPositional Or (JoyMode <> 0));
  MonSet(Want);
  If MonOn Then MonPoll;
  Snd := Go And SndOn And (SpeedIdx = 0);
  If Snd And (StreamOn = 0) And (FnStream <> 0) Then SndStart;
  If (Not Snd) And (StreamOn <> 0) Then SndStop;
  AudOn := StreamOn <> 0;
  If Now - FpsT >= 1000 Then
  Begin
    FpsVal := (FpsN * 1000 + (Now - FpsT) Div 2) Div (Now - FpsT);
    FpsN := 0; FpsT := Now;
  End;
  UpdateStatus;
  If Not Go Then
  Begin
    ResetClock;
    If StatDirty And Not FullScr Then
    Begin
      Hps := WinGetPS(Client);
      DrawStatus(Hps);
      Dummy := WinReleasePS(Hps);
    End;
    Exit;
  End;
  If SpeedIdx = 2 Then
  Begin
    N := 0;
    Repeat
      OneFrame;
      Inc(N);
    Until (NowMs - Now >= 40) Or (N >= 50);
    Inc(FpsN, N);
  End
  Else
  Begin
    Due := Trunc((Now - T0) * FrameRate);
    N := Due - FramesDone;
    If N <= 0 Then
    Begin
      SndPump;
      Exit;
    End;
    Lim := 4;
    If N > Lim Then
    Begin
      FramesDone := Due - Lim;
      N := Lim;
    End;
    For I := 1 To N Do
    Begin
      OneFrame;
      If AudOn Then SndFrame;
      Inc(FramesDone);
    End;
    Inc(FpsN, N);
    If FramesDone >= 3000 Then
    Begin
      T0 := T0 + Round(FramesDone / FrameRate);
      FramesDone := 0;
    End;
  End;
  ShowFrame;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawBorders(Hps);
  If RomOk Then
  Begin
    RenderOut;
    Blit(Hps);
  End
  Else DrawIdle(Hps);
  StatDirty := True;
  DrawStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ touches de commande ; True si la touche a ete prise }
Function DoKey(Fl, Ch, Vk : LongInt) : Boolean;
Var C : LongInt;
Begin
  DoKey := True;
  C := Ch;
  If (C >= 1) And (C <= 26) Then C := C + 96;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then C := C + 32;
  If ((Fl And KC_ALT) <> 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    SetFull(Not FullScr)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('o')) Then DoOpen
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('p')) Then SetPause(Not Paused)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('r')) Then Command(idReset)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('t')) Then Command(idPower)
  Else If ((Fl And KC_CTRL) <> 0) And (C = Ord('s')) Then ToggleSound
  Else If ((Fl And KC_SHIFT) <> 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_INSERT) Then DoPaste
  Else If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_PAUSE Then SetPause(Not Paused)
    Else If (Vk = VK_ESC) And FullScr And ((Fl And KC_SHIFT) <> 0) Then SetFull(False)
    Else If (Vk = VK_F1 + 10) Then SetFull(Not FullScr)
    Else DoKey := False;
  End
  Else DoKey := False;
End;

Procedure Shutdown;
Var Swp : Array[0..8] Of LongInt;
Begin
  Dummy := WinStopTimer(Hab, Client, TimerId);
  MonSet(False);
  SndStop;
  HostCloseAll;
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
          If Not DoKey(Fl, Lo16(Mp2) And 255, Hi16(Mp2)) Then
          Begin
            If (Fl And KC_ALT) <> 0 Then
            Begin
              ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
              Exit;
            End;
            If Not MonOn Then KeyTyped(Sc);
            If Not ((JoyMode <> 0) And (Sc >= $47) And (Sc <= $53) And ((Fl And KC_VIRTUALKEY) <> 0)) Then
              If Not (KbdPositional And MonOn) Then SymKey(Fl, Lo16(Mp2) And 255, Hi16(Mp2));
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
    WM_MENUEND : Begin MenuOn := False; ResetClock; End;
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
{ Plein ecran : C64 /FS dans sa propre session (VESA 640 x 480 en 256   }
{ couleurs a memoire lineaire, sinon VGA 320 x 200 : la partie utile de }
{ l'ecran du C64 sans la bordure). Clavier par KrnKbdRead (touches      }
{ tenues et relachees). Ctrl+Echap (noyau) revient au bureau ; F12      }
{ ferme la session.                                                     }
{ ==================================================================== }

Var
  FsLfb, FsPitch, FsVbe, FsVbeLfb, FsW, FsH : LongInt;
  FsQuit : Boolean;
  FsXMap : Array[0..639] Of LongInt;
  FsYMap : Array[0..479] Of LongInt;
  FsLine : Array[0..639] Of Byte;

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

Procedure FsPalette;
Var I : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    OutB($3C8, I);
    OutB($3C9, ((VicRgb[I] Shr 16) And $FF) Shr 2);
    OutB($3C9, ((VicRgb[I] Shr 8) And $FF) Shr 2);
    OutB($3C9, (VicRgb[I] And $FF) Shr 2);
  End;
End;

Procedure FsSetMode;
Var I : LongInt;
Begin
  If (FsVbe <> 0) And (KVideo(3, FsVbe, 0) = 0) Then
  Begin
    FsLfb := FsVbeLfb;
    FsW := 640; FsH := 480;
    For I := 0 To FsW - 1 Do FsXMap[I] := I * ScrW Div FsW;
    For I := 0 To FsH - 1 Do FsYMap[I] := I * ScrH Div FsH;
  End
  Else
  Begin
    { VGA 13h : 320 x 200, la fenetre d'affichage du C64 (points 32 a
      351, lignes 51 a 250) }
    Dummy := KVideo(4, $13, 0);
    FsLfb := $A0000; FsPitch := 320;
    FsW := 320; FsH := 200;
    For I := 0 To FsW - 1 Do FsXMap[I] := 32 + I;
    For I := 0 To FsH - 1 Do FsYMap[I] := 51 - FirstLine + I;
  End;
  For I := 0 To FsH - 1 Do FillChar(Pointer(FsLfb + I * FsPitch)^, FsW, 0);
  FsPalette;
End;

Procedure FsFlush;
Var X, Y, Src : LongInt;
Begin
  For Y := 0 To FsH - 1 Do
  Begin
    Src := FsYMap[Y] * ScrW;
    For X := 0 To FsW - 1 Do FsLine[X] := FrameBuf[Src + FsXMap[X]];
    Move(FsLine, Pointer(FsLfb + Y * FsPitch)^, FsW);
  End;
End;

{ une touche de KrnKbdRead : (balayage shl 8) or caractere, et l'etat }
Procedure FsKey(ScCh, Xt : LongInt);
Var Sc, Ch : LongInt; Down : Boolean;
Begin
  Sc := (ScCh Shr 8) And $7F; Ch := ScCh And $FF;
  If Ch = $E0 Then Ch := 0;
  If (Xt And $10000) <> 0 Then Sc := Sc + 128;
  If (Xt And $40000) <> 0 Then Exit;        { changement d'etat seul }
  Down := (Xt And $20000) = 0;
  If Down And (Sc = $58) Then
  Begin
    FsQuit := True;                         { F12 : fin de la session }
    Exit;
  End;
  If (JoyMode <> 0) And (Sc >= $47) And (Sc <= $53) Then
  Begin
    KeySet(Sc, Down);
    Exit;
  End;
  If KbdPositional Then
  Begin
    KeySet(Sc, Down);
    If Down And (PosMap[Sc] = KM_RESTORE) Then RestoreNmi := True;
    Exit;
  End;
  { symbolique : caracteres frappes ; les autres touches comme en
    positionnel, frappees }
  If Not Down Then Exit;
  If (Ch >= 32) And (Ch < 255) And (Sc < 128) And ((Xt And 4) = 0) Then PressChar(Ch)
  Else If PosMap[Sc] >= 0 Then PressKey(PosMap[Sc]);
End;

Procedure FsRun;
Var Mine : Boolean; Ep, E, N, Due, Now : LongInt;
    Kb : Array[0..3] Of LongInt;
Begin
  Dummy := KSes(8, 1, 0);           { la session est graphique }
  FsFindVbe;
  Mine := False; Ep := -1;
  FsQuit := False;
  MonOn := True;                    { KeyHeld lit KeyDown }
  KeysClear;
  ResetClock;
  While Not FsQuit Do
  Begin
    If KSes(9, 0, 0) = 1 Then
    Begin
      E := KSes(2, 0, 0);
      If Not Mine Or (E <> Ep) Then
      Begin
        Mine := True; Ep := E;
        Dummy := KKbdCtl(2, 3);
        FsSetMode;
        KeysClear;
        ResetClock;
      End;
      While KKbdRead(LongInt(@Kb), 0) = 1 Do FsKey(Kb[0], Kb[1]);
      If SndOn And (StreamOn = 0) And (FnStream <> 0) And (SpeedIdx = 0) Then SndStart;
      AudOn := StreamOn <> 0;
      Now := NowMs;
      Due := Trunc((Now - T0) * FrameRate);
      N := Due - FramesDone;
      If N > 4 Then
      Begin
        FramesDone := Due - 4;
        N := 4;
      End;
      If SpeedIdx = 2 Then N := 4;
      If N > 0 Then
      Begin
        While N > 0 Do
        Begin
          OneFrame;
          If AudOn Then SndFrame;
          Inc(FramesDone);
          Dec(N);
        End;
        FsFlush;
      End
      Else SndPump;
      Dummy := DosSleep(5);
    End
    Else
    Begin
      If Mine Then
      Begin
        KeysClear;
        SndStop;
      End;
      Mine := False;
      Dummy := DosSleep(30);
    End;
  End;
  SndStop;
  Dummy := KVideo(4, 3, 0);
End;

{ ==================================================================== }
{ Mode /TEST : essais sur COM1, sans fenetre                            }
{ ==================================================================== }

Var
  TestOk, TestBad, TraceN : LongInt;

Procedure TestScreen;
Var R : LongInt; S : String;
Begin
  For R := 0 To 24 Do
  Begin
    S := ScreenLine(R);
    If S <> '' Then Out('  |' + S);
  End;
End;

Procedure TestRun(N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do
  Begin
    UpdateInput;
    RunFrame;
    PendingStep;
  End;
End;

{ tape le texte et attend que le BASIC ait tout lu }
Procedure TestType(S : String; Frames : LongInt);
Begin
  TypeText(S);
  TestRun(Frames);
End;

Procedure TestCheck(Name, Want : String);
Begin
  If ScreenHas(Want) Then
  Begin
    Out('C64 /TEST : ' + Name + ' : REUSSI (' + Want + ')');
    Inc(TestOk);
  End
  Else
  Begin
    Out('C64 /TEST : ' + Name + ' : ECHEC (attendu : ' + Want + ')');
    Inc(TestBad);
    TestScreen;
  End;
End;

Procedure TestClear;
Begin
  TestType(Chr(147), 5);
End;

{ image .D64 vide (que des zeros) de N octets, mise dans le lecteur 8 }
Function TestMount(Path : String; N : LongInt) : Boolean;
Var I : LongInt;
Begin
  TestMount := False;
  HostCloseAll;
  For I := 0 To N - 1 Do D64Img[I] := 0;
  If HostWriteMem(Path, LongInt(@D64Img), N) <> N Then Exit;
  N := HostReadFile(Path);
  If Not MountD64(N) Then Exit;
  D64Name := Path;
  D64HostRo := Not HostWritable(Path);
  TestMount := True;
End;

{ l'image en memoire est coherente et identique au fichier de l'hote }
Procedure TestImage(Name, Path : String);
Var E : String; N, I : LongInt;
Begin
  E := D64Check;
  If E = '' Then
  Begin
    N := HostReadFile(Path);
    If N <> D64Len Then E := 'fichier de ' + IStr(N) + ' octets'
    Else
      For I := 0 To N - 1 Do
        If (E = '') And (FileBuf[I] <> D64Img[I]) Then E := 'fichier different (octet ' + IStr(I) + ')';
  End;
  If E = '' Then
  Begin
    Out('C64 /TEST : ' + Name + ' : REUSSI (image valide, ' + IStr(D64FreeBlocks) + ' blocs libres)');
    Inc(TestOk);
  End
  Else
  Begin
    Out('C64 /TEST : ' + Name + ' : ECHEC (' + E + ')');
    Inc(TestBad);
  End;
End;

Procedure TestD64(Path : String; Size : LongInt);
Var Pre, Free : String; I, Sum, Sum2 : LongInt; Same : Boolean;
Begin
  If Size > 174848 Then Pre := '.D64 40 pistes : ' Else Pre := '.D64 : ';
  If Not TestMount(Path, Size) Then
  Begin
    Out('C64 /TEST : ' + Pre + 'ECHEC (image ' + Path + ' non creee)');
    Inc(TestBad);
    Exit;
  End;
  ResetMachine(True);
  TestRun(150);
  If Size > 174848 Then Free := '749 BLOCKS FREE.' Else Free := '664 BLOCKS FREE.';
  { sous-programme : message du canal 15 }
  TestType('900 INPUT#15,E,E$,T,S:PRINT "ETAT";E;E$;T:RETURN'#13, 60);
  TestType('10 OPEN 15,8,15,"N:ESSAI OS2,ZZ":GOSUB 900:CLOSE 15:END'#13'RUN'#13, 120);
  TestType('NEW'#13'LOAD"$",8'#13, 120);
  TestClear;
  TestType('LIST'#13, 120);
  TestCheck(Pre + 'formatage (N:)', '"ESSAI OS2       " ZZ 2A');
  TestCheck(Pre + 'blocs libres', Free);
  TestImage(Pre + 'BAM du formatage', Path);
  TestClear;
  TestType('NEW'#13'10 PRINT "DANS L''IMAGE"'#13'SAVE"PROG",8'#13, 150);
  TestType('NEW'#13'LOAD"PROG",8'#13, 150);
  TestType('RUN'#13, 60);
  TestCheck(Pre + 'SAVE et LOAD', 'DANS L''IMAGE');
  TestClear;
  TestType('NEW'#13'900 INPUT#15,E,E$,T,S:PRINT "ETAT";E;E$;T:RETURN'#13, 60);
  TestType('10 OPEN 15,8,15:OPEN 2,8,2,"DONNEES,S,W"'#13, 30);
  TestType('20 FOR I=1 TO 300:PRINT#2,"LIGNE";I:NEXT:CLOSE 2:GOSUB 900'#13, 30);
  TestType('30 OPEN 2,8,2,"DONNEES,S,A":PRINT#2,"FIN":CLOSE 2'#13, 30);
  TestType('40 OPEN 2,8,2,"DONNEES,S,R":FOR I=1 TO 301:INPUT#2,A$:NEXT'#13, 30);
  TestType('50 PRINT "LU ";A$:CLOSE 2:SAVE"PROG",8:GOSUB 900:CLOSE 15:END'#13'RUN'#13, 700);
  TestCheck(Pre + 'fichier SEQ (W, A, R)', 'LU FIN');
  TestCheck(Pre + 'SAVE sur un nom pris', 'ETAT 63 FILE EXISTS');
  TestClear;
  TestType('NEW'#13'900 INPUT#15,E,E$,T,S:PRINT "ETAT";E;E$;T:RETURN'#13, 60);
  TestType('10 OPEN 15,8,15,"S:PROG":GOSUB 900'#13, 30);
  TestType('20 PRINT#15,"R:NOUVEAU=DONNEES":GOSUB 900'#13, 30);
  TestType('30 PRINT#15,"V":GOSUB 900:CLOSE 15:END'#13'RUN'#13, 200);
  TestCheck(Pre + 'effacement (S:)', 'ETAT 1 FILES SCRATCHED 1');
  TestCheck(Pre + 'renommage (R:)', 'ETAT 0 OK 0');
  TestType('NEW'#13'LOAD"$",8'#13, 120);
  TestClear;
  TestType('LIST'#13, 120);
  TestCheck(Pre + 'catalogue apres renommage', '"NOUVEAU"');
  TestImage(Pre + 'image apres SEQ, effacement et renommage', Path);
  { disque plein : cinq SAVE de 154 blocs ($0801-$A000, pointeur de fin
    du programme force a $A000), le cinquieme ne tient plus }
  TestClear;
  TestType('NEW'#13'POKE 46,160:SAVE"A1",8:SAVE"A2",8:SAVE"A3",8'#13, 300);
  TestType('SAVE"A4",8:SAVE"A5",8'#13, 300);
  TestType('NEW'#13'10 OPEN 15,8,15:INPUT#15,E,E$:PRINT "ETAT";E;E$:CLOSE 15'#13'RUN'#13, 100);
  TestCheck(Pre + 'disque plein', 'ETAT 72 DISK FULL');
  TestImage(Pre + 'image apres DISK FULL', Path);
  { protection en ecriture : l'image ne change pas }
  D64WP := True;
  { somme de controle de l'image (FileBuf sert au SAVE) }
  Sum := 0;
  For I := 0 To D64Len - 1 Do Sum := (Sum * 31 + D64Img[I]) And $FFFFFF;
  TestClear;
  TestType('NEW'#13'10 SAVE"X",8:OPEN 15,8,15:INPUT#15,E,E$:PRINT "ETAT";E;E$:CLOSE 15'#13'RUN'#13, 150);
  TestCheck(Pre + 'protection en ecriture', 'ETAT 26 WRITE PROTECT ON');
  Sum2 := 0;
  For I := 0 To D64Len - 1 Do Sum2 := (Sum2 * 31 + D64Img[I]) And $FFFFFF;
  Same := Sum = Sum2;
  D64WP := False;
  If Same Then TestImage(Pre + 'image protegee inchangee', Path)
  Else
  Begin
    Out('C64 /TEST : ' + Pre + 'image protegee inchangee : ECHEC');
    Inc(TestBad);
  End;
  EjectD64;
  HostDelete(Path);
End;

Procedure TestMain(Arg : String);
Var T, I : LongInt; S : String;
Begin
  TestOk := 0; TestBad := 0;
  Out('C64 /TEST : emulateur C64 d''OS2-Zero');
  HdDir := 'C:\C64\';
  ChooseRom;
  If Not RomOk Then
  Begin
    Out('C64 /TEST : ROM introuvable (' + LastErr + ')');
    Exit;
  End;
  Out('C64 /TEST : ROM ' + RomName);
  ResetMachine(True);
  Out('C64 /TEST : PC=' + HexW(RPC) + ' vecteur=' + HexW(Rd($FFFC) + Rd($FFFD) * 256) + ' $E000=' + HexW(Rd($E000)) +
      ' $A000=' + HexW(Rd($A000)) + ' carte=' + IStr(MapR[$E0]) + IStr(MapR[$A0]) + IStr(MapR[$D0]));
  If TraceN > 0 Then
  Begin
    TraceLeft := TraceN;
    TestRun(1);
    TraceLeft := 0;
  End;
  T := NowMs;
  TestRun(150);
  T := NowMs - T;
  If T < 1 Then T := 1;
  Out('C64 /TEST : 150 images en ' + IStr(T) + ' ms (' + IStr(150000 Div T) + ' im/s)');
  TestScreen;
  If HouseRom Then TestCheck('demarrage', 'OS2-ZERO 64 BASIC V2');
  TestCheck('invite', 'READY.');
  TestClear;
  TestType('10 FOR I=1 TO 5:S=S+I*I:NEXT'#13'20 PRINT "SOMME";S'#13'RUN'#13, 150);
  TestCheck('programme BASIC', 'SOMME 55');
  TestClear;
  TestType('PRINT SQR(2);INT(-3.5);2^10'#13, 60);
  TestCheck('calcul', '1.41421356 -4  1024');
  TestClear;
  TestType('A$="OS2"+"-ZERO":PRINT MID$(A$,4,4);LEN(A$);ASC(A$)'#13, 60);
  TestCheck('chaines', '-ZER 8  79');
  TestClear;
  TestType('NEW'#13'100 PRINT "TABLEAU";T(7):RETURN'#13'DIM T(10):FOR I=0 TO 10:T(I)=I*3:NEXT:GOSUB 100'#13, 100);
  TestCheck('tableaux et GOSUB', 'TABLEAU 21');
  { programme .PRG fait par OS2PC -CC64 }
  If Arg = '' Then Arg := 'C:\C64\BONJOUR.PRG';
  If FileExists(Arg) Then
  Begin
    ResetMachine(True);
    TestRun(10);
    If OpenHostFile(Arg, ExtOf(Arg)) Then
    Begin
      TestRun(300);
      If UpStr(BaseName(Arg)) = 'BONJOUR.PRG' Then
      Begin
        TestCheck('BONJOUR.PRG (OS2PC -CC64)', 'BONJOUR DE OS2PC');
        TestCheck('BONJOUR.PRG (OS2PC -CC64)', '1 4 9 16 25');
      End
      Else
      Begin
        TestScreen;
        Out('C64 /TEST : ' + BaseName(Arg) + ' charge et lance');
        Inc(TestOk);
      End;
    End
    Else
    Begin
      Out('C64 /TEST : ' + Arg + ' : ' + OpenErr);
      Inc(TestBad);
    End;
  End
  Else Out('C64 /TEST : ' + Arg + ' absent');
  { DEMO.PRG (OS2PC -CC64ROM) : texte, sprite 0 allume, une touche rend
    la main au BASIC }
  If FileExists('C:\C64\DEMO.PRG') Then
  Begin
    ResetMachine(True);
    TestRun(10);
    If OpenHostFile('C:\C64\DEMO.PRG', 'PRG') Then
    Begin
      TestRun(300);
      TestCheck('DEMO.PRG (OS2PC -CC64ROM)', 'OS2PC -CC64ROM : 6502 NATIF');
      If (VReg[$15] And 1) <> 0 Then Out('C64 /TEST : sprite 0 allume') Else Out('C64 /TEST : sprite 0 eteint');
      TypeText(' ');
      TestRun(60);
      TestCheck('retour au BASIC', 'READY.');
    End;
  End;
  { lecteur 8 : SAVE, catalogue, LOAD }
  ResetMachine(True);
  TestRun(150);
  HostDelete('C:\C64\ESSAI64.PRG');
  TestType('10 PRINT "LU DU DISQUE"'#13'SAVE"ESSAI64",8'#13, 120);
  TestType('NEW'#13'LOAD"$",8'#13, 120);
  TestType('LIST'#13, 120);
  TestCheck('catalogue du lecteur 8', '"ESSAI64"');
  TestClear;
  TestType('LOAD"ESSAI64",8'#13, 120);
  TestType('RUN'#13, 60);
  TestCheck('SAVE et LOAD', 'LU DU DISQUE');
  HostDelete('C:\C64\ESSAI64.PRG');
  { image .D64 en ecriture : formatage, SAVE et LOAD, fichier SEQ,
    effacement, renommage, disque plein, protection ; l'analyseur
    D64Check controle le repertoire, les chaines et la BAM, et l'image
    est relue dans le fichier }
  TestD64('C:\C64\ESSAI.D64', 174848);
  TestD64('C:\C64\ESSAI40.D64', 196608);
  Out('C64 /TEST : ' + IStr(TestOk) + ' reussis, ' + IStr(TestBad) + ' echecs');
  Out('C64 /TEST : fin');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, I, X, Y, Hdc : LongInt;
  Arg, A1, S : String;
  OptTest, OptHelp : Boolean;

BEGIN
  InitOps;
  InitPosMap;
  InitPal;
  D64 := Nil; D64Len := 0; D64Name := ''; D64WP := False; D64HostRo := False;
  FdOkLbl := 'Ouvrir';
  D64Tracks := 35; CmdStr := ''; DiskErr := False; DiskStatus := '73,OS2-ZERO DOS V2.6 1541,00,00';
  PendKind := 0; ProgName := '';
  AudOn := False; AudVol := 100;
  TraceN := 0;
  Arg := ''; A1 := ''; OptTest := False; OptHelp := False; FsMode := False;
  For I := 1 To ParamCount Do
  Begin
    S := ParamStr(I);
    If UpStr(S) = '/TEST' Then OptTest := True
    Else If Copy(UpStr(S), 1, 7) = '/TRACE:' Then TraceN := SVal(Copy(S, 8, 9), 0)
    Else If (UpStr(S) = '/FS') Or (UpStr(S) = '-FS') Then FsMode := True
    Else If (S = '/?') Or (S = '-?') Or (UpStr(S) = '/H') Then OptHelp := True
    Else If OptTest Then A1 := FullName(S)
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + S;
    End;
  End;
  TestMode := OptTest;
  HdDir := 'C:\C64\';
  If Not DirExists('C:\C64') Then Dummy := DosCreateDir(Z('C:\C64'), 0);
  SetVideo(PrfInt('VIDEO', 1) <> 0);
  RomPath := PrfGet('ROM');
  SpeedIdx := MinL(2, MaxL(0, PrfInt('SPEED', 0)));
  JoyMode := MinL(2, MaxL(0, PrfInt('JOYSTICK', 1)));
  KbdPositional := PrfInt('KEYBOARD', 0) <> 0;
  SndOn := PrfInt('SOUND', 1) <> 0;
  Zoom := MinL(2, MaxL(0, PrfInt('ZOOM', 0)));
  If OptTest Then
  Begin
    RomPath := '';
    SetVideo(True);
    TestMain(A1);
    Halt(0);
  End;
  If (Length(Arg) >= 2) And (Arg[1] = '"') And (Arg[Length(Arg)] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  Arg := FullName(Arg);
  Paused := False; MenuOn := False; InDlg := 0;
  MonOn := False; MonBusy := False; KeysClear;
  StreamOn := 0; FullScr := False; SavW := 0; SavH := 0;
  OsdMsg := ''; OsdT := 0; FpsT := NowMs; FpsN := 0; FpsVal := 0; LastErr := '';
  For I := 0 To 3 Do StatTxt[I] := '';
  StatDirty := True;
  ChooseRom;
  If RomOk Then ResetMachine(True);
  If (Arg <> '') And RomOk Then
    If Not OpenHostFile(Arg, ExtOf(Arg)) Then LastErr := OpenErr;
  MdmLoad;
  ResetClock;
  If FsMode And Not OptHelp Then
  Begin
    If RomOk Then FsRun;
    SndStop;
    HostCloseAll;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; Client := 0; DlgFr := 0; MenuHw := 0;
  If OptHelp Then
  Begin
    LClr;
    LAdd('Syntaxe : C64 [/FS] [unit'#130':][chemin]programme||');
    LAdd('programme : .PRG (charg'#130' et lanc'#130'), .D64 (disquette du lecteur 8), .T64 (bande), ');
    LAdd('.BAS (listing BASIC tap'#130' au clavier)||');
    LAdd('C64 /FS : plein '#130'cran dans sa propre session (F12 pour finir)|');
    LAdd('C64 /TEST [programme.prg] : essais sur COM1 (ROM maison, BASIC, lecteur 8)|');
    LAdd('C64 /? : cette aide');
    Dummy := WinMessageBox(HWND_DESKTOP, 0, LongInt(@LBuf), Z2(AppName), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Halt(0);
  End;
  Dummy := WinRegisterClass(Hab, Z('C64EMU'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('C64DLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('C64EMU'), Z2(AppName), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  SetTitle;
  ScrPW := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); ScrPH := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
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
  OutMax := MaxL(ScrPW, 640) * MaxL(ScrPH, 480) * 3 + 4 * MaxL(ScrPH, 480) + 64;
  OutBuf := BigMem(OutMax);
  CliW := ScrW; CliH := ScrH + StatH;
  Layout;
  If Not ZoomFits(Zoom) Then Zoom := 0;
  S := PrfGet('POS') + ' ';
  X := -1; Y := -1;
  If Pos(' ', S) > 1 Then
  Begin
    X := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
    Delete(S, 1, Pos(' ', S));
    If Pos(' ', S) > 1 Then Y := SVal(Copy(S, 1, Pos(' ', S) - 1), -1);
  End;
  If (X >= 0) And (Y >= 100) And (X < ScrPW - 64) And (Y <= ScrPH) Then
    Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y - 100, 100, 100, SWP_SIZE Or SWP_MOVE)
  Else
    Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_SIZE Or SWP_MOVE);
  ApplyZoom;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If (Arg <> '') And RomOk And (LastErr <> '') Then
    Dummy := MsgBox('Impossible d''ouvrir :|' + Arg + '||' + LastErr, MB_OK Or MB_ERROR);
  Dummy := WinStartTimer(Hab, Client, TimerId, 10);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
{$ELSE}
{ ==================================================================== }
{ Banc d'essai sous Linux (Free Pascal)                                 }
{ ==================================================================== }

Function HostReadFile(Path : String) : LongInt;
Var F : File; N : LongInt;
Begin
  HostReadFile := -1;
  Assign(F, Path);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  N := 0;
  BlockRead(F, FileBuf, MaxFile, N);
  Close(F);
  HostReadFile := N;
End;

Function HostWriteFile(Path : String; N : LongInt) : LongInt;
Var F : File; W : LongInt;
Begin
  HostWriteFile := -1;
  Assign(F, Path);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  W := 0;
  BlockWrite(F, FileBuf, N, W);
  Close(F);
  HostWriteFile := W;
End;

Procedure HostAppendFile(Path : String; N : LongInt);
Var F : File; W : LongInt;
Begin
  Assign(F, Path);
  Reset(F, 1);
  If IOResult <> 0 Then Rewrite(F, 1) Else Seek(F, FileSize(F));
  If IOResult <> 0 Then Exit;
  BlockWrite(F, FileBuf, N, W);
  Close(F);
End;

Procedure HostDelete(Path : String);
Var F : File;
Begin
  Assign(F, Path);
  Erase(F);
  If IOResult <> 0 Then ;
End;

Function HostWriteMem(Path : String; Adr, N : LongInt) : LongInt;
Var F : File; W : LongInt;
Begin
  HostWriteMem := -1;
  Assign(F, Path);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  W := 0;
  BlockWrite(F, Pointer(Adr)^, N, W);
  Close(F);
  If IOResult <> 0 Then W := -1;
  HostWriteMem := W;
End;

Function HostRename(Old, New : String) : Boolean;
Var F : File;
Begin
  Assign(F, Old);
  Rename(F, New);
  HostRename := IOResult = 0;
End;

Function HostWritable(Path : String) : Boolean;
Var F : File; M : Byte;
Begin
  M := FileMode;
  FileMode := 2;
  Assign(F, Path);
  Reset(F, 1);
  HostWritable := IOResult = 0;
  Close(F);
  If IOResult <> 0 Then ;
  FileMode := M;
End;

Procedure HostList(Pat : String);
Var SR : SearchRec; B, E, Disp : String; K, I : LongInt;
Begin
  DirCnt := 0;
  FindFirst(HdDir + '*', AnyFile, SR);
  While (DosError = 0) And (DirCnt < 144) Do
  Begin
    B := SR.Name;
    For I := 1 To Length(B) Do B[I] := UpCase(B[I]);
    K := Pos('.', B);
    E := '';
    If K > 0 Then Begin E := Copy(B, K + 1, 3); B := Copy(B, 1, K - 1); End;
    If (E = 'PRG') Or (E = 'SEQ') Then
    Begin
      Disp := B;
      For I := 1 To Length(Disp) Do If Disp[I] = '_' Then Disp[I] := ' ';
      If NameMatch(Pat, Disp) Or (Pat = '*') Then
      Begin
        DirNames[DirCnt] := Disp;
        DirSizes[DirCnt] := (SR.Size + 253) Div 254;
        If E = 'SEQ' Then DirKind[DirCnt] := 1 Else DirKind[DirCnt] := 0;
        Inc(DirCnt);
      End;
    End;
    FindNext(SR);
  End;
  FindClose(SR);
End;

Var TraceF : Text;

Procedure TraceOut(Pc : LongInt);
Begin
  WriteLn(TraceF, HexB(Pc Shr 8), HexB(Pc), ' ', BasBank, ' A=', HexB(RA), ' X=', HexB(RX), ' Y=', HexB(RY), ' S=', HexB(RS));
End;

Procedure DumpScreen;
Var R : LongInt;
Begin
  WriteLn('+----------------------------------------+');
  For R := 0 To 24 Do WriteLn('|', ScreenLine(R), '':40 - Length(ScreenLine(R)), '|');
  WriteLn('+----------------------------------------+');
End;

{ image PPM de l'ecran }
Procedure SavePpm(Fn : String);
Var F : File; Hd : String; I, C, W : LongInt; B : Array[0..2] Of Byte;
Begin
  Assign(F, Fn);
  Rewrite(F, 1);
  Hd := 'P6 ' + IStr(ScrW) + ' ' + IStr(ScrH) + ' 255'#10;
  BlockWrite(F, Hd[1], Length(Hd), W);
  For I := 0 To ScrW * ScrH - 1 Do
  Begin
    C := VicRgb[FrameBuf[I] And 15];
    B[0] := C Shr 16; B[1] := (C Shr 8) And $FF; B[2] := C And $FF;
    BlockWrite(F, B, 3, W);
  End;
  Close(F);
End;

Var
  WavF : String; WavFile : File; WavN, WavW : LongInt;
  Ks : String; TrF : Text; TrN, MemA, MemN, KAt : LongInt; TyF : String; Ch : Char; TF : Text;
  Arg, RomF, Ty, Ppm, Prg, MntF : String; WpOn : Boolean;
  Frames, I, N, K, MinSp : LongInt;
Begin
  InitOps;
  RomF := 'c64rom.bin';
  Frames := 200;
  Ty := '';
  Ppm := '';
  Prg := ''; KAt := 0; MntF := ''; WpOn := False;
  DiskStatus := '73,OS2-ZERO DOS V2.6 1541,00,00';
  HdDir := './disk/';
  SetVideo(True);
  I := 1;
  While I <= ParamCount Do
  Begin
    Arg := ParamStr(I);
    If Arg = '-rom' Then Begin Inc(I); RomF := ParamStr(I); End
    Else If Arg = '-n' Then Begin Inc(I); Val(ParamStr(I), Frames, K); End
    Else If Arg = '-type' Then Begin Inc(I); Ty := Ty + ParamStr(I); End
    Else If Arg = '-cr' Then Ty := Ty + #13
    Else If Arg = '-keys' Then Begin Inc(I); Ks := Ks + ParamStr(I); End
    Else If Arg = '-kcr' Then Ks := Ks + #13
    Else If Arg = '-kat' Then Begin Inc(I); Val(ParamStr(I), KAt, K); End
    Else If Arg = '-typef' Then Begin Inc(I); TyF := ParamStr(I); End
    Else If Arg = '-ppm' Then Begin Inc(I); Ppm := ParamStr(I); End
    Else If Arg = '-prg' Then Begin Inc(I); Prg := ParamStr(I); End
    Else If Arg = '-mem' Then Begin Inc(I); Val(ParamStr(I), MemA, K); Inc(I); Val(ParamStr(I), MemN, K); End
    Else If Arg = '-wav' Then Begin Inc(I); WavF := ParamStr(I); End
    Else If Arg = '-mount' Then Begin Inc(I); MntF := ParamStr(I); End
    Else If Arg = '-wp' Then WpOn := True
    Else If Arg = '-ntsc' Then SetVideo(False)
    Else If Arg = '-trace' Then Begin Inc(I); Val(ParamStr(I), TrN, K); End;
    Inc(I);
  End;
  N := HostReadFile(RomF);
  If N = 45056 Then
  Begin
    For I := 0 To N - 1 Do HouseImg[I] := FileBuf[I];
    UseHouseRom;
  End
  Else If Not UseRomImage(@FileBuf, N) Then
  Begin
    WriteLn('ROM illisible : ', RomF, ' (', N, ')');
    Halt(1);
  End;
  ResetMachine(True);
  If MntF <> '' Then
  Begin
    { image .D64 dans le lecteur 8, sans lancer de programme }
    N := HostReadFile(MntF);
    If Not MountD64(N) Then WriteLn('image : ', OpenErr);
    D64Name := MntF;
    D64HostRo := Not HostWritable(MntF);
    D64WP := WpOn;
  End;
  If TrN > 0 Then Begin Assign(TraceF, 'trace.txt'); Rewrite(TraceF); TraceLeft := TrN; End;
  MinSp := 255;
  WavN := 0;
  If WavF <> '' Then
  Begin
    AudOn := True; AudVol := 100;
    Assign(WavFile, WavF); Rewrite(WavFile, 1);
  End;
  For I := 1 To Frames Do
  Begin
    RunFrame;
    If I = 130 Then
    Begin
      If Prg <> '' Then
      Begin
        K := Length(Prg);
        If Not OpenHostFile(Prg, UpCase(Prg[K - 2]) + UpCase(Prg[K - 1]) + UpCase(Prg[K])) Then
          WriteLn('ouverture : ', OpenErr);
      End;
      If Ty <> '' Then TypeText(Ty);
      If (Ks <> '') And (KAt = 0) Then PressText(Ks);
      If TyF <> '' Then
      Begin
        Assign(TF, TyF); Reset(TF);
        While Not Eof(TF) Do
        Begin
          Read(TF, Ch);
          If Ch = #10 Then TypeChar(13) Else TypeChar(Ord(Ch));
        End;
        Close(TF);
      End;
    End;
    If (Ks <> '') And (I = KAt) Then PressText(Ks);
    PendingStep;
    If CpuJam Then Begin WriteLn('JAM a ', JamPC); Break; End;
    If WavF <> '' Then
    Begin
      BlockWrite(WavFile, AudBuf, AudN * 2, WavW);
      WavN := WavN + AudN;
    End;
  End;
  If TrN > 0 Then Close(TraceF);
  If WavF <> '' Then Begin Close(WavFile); WriteLn('echantillons : ', WavN); End;
  DumpScreen;
  WriteLn('PC=$', HexB(RPC Shr 8), HexB(RPC), ' SP=$', HexB(RS), ' banque=', BasBank, ' images=', FrameNo);
  If D64 <> Nil Then WriteLn('analyse de l''image : ', D64Check, ' (', D64FreeBlocks, ' blocs libres)');
  If Ppm <> '' Then SavePpm(Ppm);
  For I := 0 To MemN - 1 Do
  Begin
    If I Mod 16 = 0 Then Begin WriteLn; Write(HexB((MemA + I) Shr 8), HexB(MemA + I), ':'); End;
    Write(' ', HexB(Ram[MemA + I]));
  End;
  WriteLn;
End.
{$ENDIF}

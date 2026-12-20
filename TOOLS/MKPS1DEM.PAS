{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Free Pascal 3.2 (outil hote))
  @description: MKPS1DEM - fabrique la demonstration de l'Emulateur PS1
                d'OS2-Zero (IMAGE/PS1/OS2DEMO.EXE et OS2DEMO.ISO).
}

Program MKPS1DEM;

{ Syntaxe :
    MKPS1DEM dossier

  Ecrit dans le dossier :
   - OS2DEMO.EXE : un executable PS-X (format des programmes de la
     PlayStation : en-tete de 2048 octets "PS-X EXE", puis le code MIPS
     charge en 80010000h) ;
   - OS2DEMO.ISO : une petite image de CD (ISO 9660, secteurs de 2048
     octets) avec SYSTEM.CNF et OS2DEMO.EXE, pour essayer le demarrage
     depuis un CD avec le BIOS simule de l'emulateur.

  La demonstration est une realisation propre d'OS2-Zero : aucun octet ne
  vient d'un BIOS, d'un jeu ou d'un outil de Sony. Ce programme contient un
  petit assembleur MIPS R3000A (procedures qui emettent les instructions,
  etiquettes et corrections des branchements), et produit aussi les
  donnees : 256 matrices de rotation (4.12) pour le GTE, une texture de
  64 x 64 en 4 bits (un "Z" dans un anneau, sur un degrade bleu), une
  police 5 x 7 agrandie en 16 x 16 (4 bits), un son code en ADPCM de la
  PlayStation (4 blocs de 28 echantillons, en boucle) et une melodie.

  Ce que fait la demonstration (le programme MIPS) :
   - affichage de 320 x 240 en 15 bits, deux tampons (double tampon) ;
   - fond en degrade (quadrilatere de Gouraud, tramage actif) ;
   - un cube tourne : ses 8 sommets passent par le GTE (RTPS : rotation,
     translation, perspective), les faces cachees sont eliminees par
     NCLIP ; trois faces sont texturees (texture modulee), trois sont en
     degrade de Gouraud ;
   - texte "OS2-ZERO" et "PASCAL - OS2PC" en sprites de 16 x 16 ;
   - melodie jouee par le SPU (4 voix, ADSR), l'echantillon etant copie
     dans la memoire du SPU par le canal 4 du DMA ;
   - manette lue par les fonctions du BIOS (InitPad / StartPad) ;
     synchronisation sur le retour de trame par un evenement du BIOS
     (OpenEvent / EnableEvent / TestEvent sur RCnt3).
  Commandes : gauche / droite = vitesse de rotation, haut / bas = distance,
  Croix = musique, Rond = transparence, Start = pause, Triangle = remise a
  zero.

  Le disque OS2DEMO.ISO n'a pas l'en-tete de licence des disques du
  commerce : il demarre avec le BIOS simule de l'emulateur, pas avec un
  BIOS de console. }

{$IFDEF FPC}
  {$MODE TP}
{$ENDIF}
{$R-}

Const
  Org = LongInt($80010000);                     { adresse de chargement }
  MaxCode = 16384;                     { mots }
  MaxLab = 400;
  MaxFix = 3000;

  { registres }
  ZR = 0; AT = 1; V0 = 2; V1 = 3; A0 = 4; A1 = 5; A2 = 6; A3 = 7;
  T0 = 8; T1 = 9; T2 = 10; T3 = 11; T4 = 12; T5 = 13; T6 = 14; T7 = 15;
  S0 = 16; S1 = 17; S2 = 18; S3 = 19; S4 = 20; S5 = 21; S6 = 22; S7 = 23;
  T8 = 24; T9 = 25; GP = 28; SP = 29; FP = 30; RA = 31;

  { textures en VRAM }
  LogoX = 640; FontX = 704;
  LogoPage = 10; FontPage = 11;
  LogoClut = (LogoX Shr 4) Or (256 Shl 6);
  FontClut = (LogoX Shr 4) Or (257 Shl 6);

  Glyphs = ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-.!:';
  Font57 : Array[0..40, 0..6] Of Byte = (
    ($00,$00,$00,$00,$00,$00,$00),
    ($0E,$11,$11,$11,$1F,$11,$11), ($1E,$11,$11,$1E,$11,$11,$1E), ($0E,$11,$10,$10,$10,$11,$0E),
    ($1C,$12,$11,$11,$11,$12,$1C), ($1F,$10,$10,$1E,$10,$10,$1F), ($1F,$10,$10,$1E,$10,$10,$10),
    ($0E,$11,$10,$17,$11,$11,$0F), ($11,$11,$11,$1F,$11,$11,$11), ($0E,$04,$04,$04,$04,$04,$0E),
    ($07,$02,$02,$02,$02,$12,$0C), ($11,$12,$14,$18,$14,$12,$11), ($10,$10,$10,$10,$10,$10,$1F),
    ($11,$1B,$15,$15,$11,$11,$11), ($11,$11,$19,$15,$13,$11,$11), ($0E,$11,$11,$11,$11,$11,$0E),
    ($1E,$11,$11,$1E,$10,$10,$10), ($0E,$11,$11,$11,$15,$12,$0D), ($1E,$11,$11,$1E,$14,$12,$11),
    ($0F,$10,$10,$0E,$01,$01,$1E), ($1F,$04,$04,$04,$04,$04,$04), ($11,$11,$11,$11,$11,$11,$0E),
    ($11,$11,$11,$11,$11,$0A,$04), ($11,$11,$11,$15,$15,$15,$0A), ($11,$11,$0A,$04,$0A,$11,$11),
    ($11,$11,$11,$0A,$04,$04,$04), ($1F,$01,$02,$04,$08,$10,$1F),
    ($0E,$11,$13,$15,$19,$11,$0E), ($04,$0C,$04,$04,$04,$04,$0E), ($0E,$11,$01,$02,$04,$08,$1F),
    ($1F,$02,$04,$02,$01,$11,$0E), ($02,$06,$0A,$12,$1F,$02,$02), ($1F,$10,$1E,$01,$01,$11,$0E),
    ($06,$08,$10,$1E,$11,$11,$0E), ($1F,$01,$02,$04,$08,$08,$08), ($0E,$11,$11,$0E,$11,$11,$0E),
    ($0E,$11,$11,$0F,$01,$02,$0C),
    ($00,$00,$00,$1F,$00,$00,$00), ($00,$00,$00,$00,$00,$0C,$0C), ($04,$04,$04,$04,$04,$00,$04),
    ($00,$0C,$0C,$00,$0C,$0C,$00));

  { faces du cube : sommets dans l'ordre des quadrilateres du GPU }
  Faces : Array[0..5, 0..3] Of Byte = ((0, 1, 2, 3), (5, 4, 7, 6), (4, 0, 6, 2), (1, 5, 3, 7), (4, 5, 0, 1), (2, 3, 6, 7));
  VCol : Array[0..7] Of LongInt = ($2020F0, $20F020, $F02020, $20F0F0, $F0F020, $F020F0, $F0F0F0, $3070F0);
  { melodie : frequences en Hz (0 = silence) }
  Melody : Array[0..15] Of LongInt = (523, 659, 784, 659, 587, 659, 523, 0, 440, 523, 659, 587, 523, 392, 440, 0);

Type
  TFix = Record Pos, Lab, Kind : LongInt; End;

Var
  Code : Array[0..MaxCode - 1] Of LongInt;
  N : LongInt;                         { mots emis }
  Lab : Array[0..MaxLab] Of LongInt;
  NLab : LongInt;
  Fix : Array[0..MaxFix] Of TFix;
  NFix : LongInt;

{ ---------------------------------------------------------------- }
{ assembleur                                                        }
{ ---------------------------------------------------------------- }

Procedure Emit(W : LongInt);
Begin
  If N >= MaxCode Then Begin WriteLn('programme trop gros'); Halt(1); End;
  Code[N] := W; Inc(N);
End;

Function NewLab : LongInt;
Begin
  Inc(NLab); Lab[NLab] := -1; NewLab := NLab;
End;

Procedure Here(L : LongInt);
Begin
  Lab[L] := N;
End;

Procedure AddFix(L, Kind : LongInt);
Begin
  Fix[NFix].Pos := N; Fix[NFix].Lab := L; Fix[NFix].Kind := Kind; Inc(NFix);
End;

Function Addr(L : LongInt) : LongInt;
Begin
  Addr := Org + Lab[L] * 4;
End;

Procedure RType(Fn, Rd, Rs, Rt, Sa : LongInt);
Begin
  Emit((Rs Shl 21) Or (Rt Shl 16) Or (Rd Shl 11) Or (Sa Shl 6) Or Fn);
End;

Procedure IType(Op, Rt, Rs, Imm : LongInt);
Begin
  Emit((Op Shl 26) Or (Rs Shl 21) Or (Rt Shl 16) Or (Imm And $FFFF));
End;

Procedure Nop; Begin Emit(0); End;
Procedure Addu(Rd, Rs, Rt : LongInt); Begin RType($21, Rd, Rs, Rt, 0); End;
Procedure Subu(Rd, Rs, Rt : LongInt); Begin RType($23, Rd, Rs, Rt, 0); End;
Procedure AndR(Rd, Rs, Rt : LongInt); Begin RType($24, Rd, Rs, Rt, 0); End;
Procedure OrR(Rd, Rs, Rt : LongInt); Begin RType($25, Rd, Rs, Rt, 0); End;
Procedure XorR(Rd, Rs, Rt : LongInt); Begin RType($26, Rd, Rs, Rt, 0); End;
Procedure NorR(Rd, Rs, Rt : LongInt); Begin RType($27, Rd, Rs, Rt, 0); End;
Procedure Slt(Rd, Rs, Rt : LongInt); Begin RType($2A, Rd, Rs, Rt, 0); End;
Procedure Sll(Rd, Rt, Sa : LongInt); Begin RType($00, Rd, 0, Rt, Sa); End;
Procedure Srl(Rd, Rt, Sa : LongInt); Begin RType($02, Rd, 0, Rt, Sa); End;
Procedure Sra(Rd, Rt, Sa : LongInt); Begin RType($03, Rd, 0, Rt, Sa); End;
Procedure Sllv(Rd, Rt, Rs : LongInt); Begin RType($04, Rd, Rs, Rt, 0); End;
Procedure Move(Rd, Rs : LongInt); Begin Addu(Rd, Rs, ZR); End;
Procedure Jr(Rs : LongInt); Begin RType($08, 0, Rs, 0, 0); Nop; End;
Procedure Addiu(Rt, Rs, Imm : LongInt); Begin IType($09, Rt, Rs, Imm); End;
Procedure Slti(Rt, Rs, Imm : LongInt); Begin IType($0A, Rt, Rs, Imm); End;
Procedure Andi(Rt, Rs, Imm : LongInt); Begin IType($0C, Rt, Rs, Imm); End;
Procedure Ori(Rt, Rs, Imm : LongInt); Begin IType($0D, Rt, Rs, Imm); End;
Procedure Xori(Rt, Rs, Imm : LongInt); Begin IType($0E, Rt, Rs, Imm); End;
Procedure Lui(Rt, Imm : LongInt); Begin IType($0F, Rt, 0, Imm); End;
{ chargements : suivis d'un NOP (delai de chargement du R3000A) }
Procedure Lw(Rt, Off, Rs : LongInt); Begin IType($23, Rt, Rs, Off); Nop; End;
Procedure Lhu(Rt, Off, Rs : LongInt); Begin IType($25, Rt, Rs, Off); Nop; End;
Procedure Lbu(Rt, Off, Rs : LongInt); Begin IType($24, Rt, Rs, Off); Nop; End;
Procedure Sw(Rt, Off, Rs : LongInt); Begin IType($2B, Rt, Rs, Off); End;
Procedure Sh(Rt, Off, Rs : LongInt); Begin IType($29, Rt, Rs, Off); End;

Procedure Li(R, V : LongInt);
Begin
  If (V >= -32768) And (V <= 32767) Then Addiu(R, ZR, V)
  Else
  Begin
    Lui(R, (V Shr 16) And $FFFF);
    If (V And $FFFF) <> 0 Then Ori(R, R, V And $FFFF);
  End;
End;

Procedure La(R, L : LongInt);
Begin
  AddFix(L, 3); Lui(R, 0);
  AddFix(L, 4); Addiu(R, R, 0);
End;

{ branchements : le NOP du delai est ajoute }
Procedure Beq(Rs, Rt, L : LongInt); Begin AddFix(L, 1); IType($04, Rt, Rs, 0); Nop; End;
Procedure Bne(Rs, Rt, L : LongInt); Begin AddFix(L, 1); IType($05, Rt, Rs, 0); Nop; End;
Procedure Blez(Rs, L : LongInt); Begin AddFix(L, 1); IType($06, 0, Rs, 0); Nop; End;
Procedure Bgtz(Rs, L : LongInt); Begin AddFix(L, 1); IType($07, 0, Rs, 0); Nop; End;
Procedure Jmp(L : LongInt); Begin AddFix(L, 2); Emit($02 Shl 26); Nop; End;
Procedure Jal(L : LongInt); Begin AddFix(L, 2); Emit($03 Shl 26); Nop; End;

{ coprocesseurs }
Procedure Mtc0(Rt, Rd : LongInt); Begin Emit($40800000 Or (Rt Shl 16) Or (Rd Shl 11)); End;
Procedure Mfc0(Rt, Rd : LongInt); Begin Emit($40000000 Or (Rt Shl 16) Or (Rd Shl 11)); Nop; End;
Procedure Mtc2(Rt, Rd : LongInt); Begin Emit($48800000 Or (Rt Shl 16) Or (Rd Shl 11)); End;
Procedure Mfc2(Rt, Rd : LongInt); Begin Emit($48000000 Or (Rt Shl 16) Or (Rd Shl 11)); Nop; End;
Procedure Ctc2(Rt, Rd : LongInt); Begin Emit($48C00000 Or (Rt Shl 16) Or (Rd Shl 11)); End;
Procedure Cop2(Cmd : LongInt); Begin Nop; Nop; Emit($4A000000 Or Cmd); End;

{ appel d'une fonction du BIOS (tables A0h, B0h, C0h) }
Procedure Bios(Tab, Fn : LongInt);
Begin
  Li(T2, Tab);
  RType($09, RA, T2, 0, 0);            { jalr t2 }
  Addiu(T1, ZR, Fn);                   { delai : numero de la fonction }
End;

{ ---------------------------------------------------------------- }
{ macros du GPU (t8 = 1F800000h)                                    }
{ ---------------------------------------------------------------- }

Procedure IoBase; Begin Lui(T8, $1F80); End;

Procedure GpuWait;
Var L : LongInt;
Begin
  L := NewLab; Here(L);
  Lw(T9, $1814, T8);
  Srl(T9, T9, 26); Andi(T9, T9, 1);
  Beq(T9, ZR, L);
End;

Procedure Gp0R(R : LongInt); Begin Sw(R, $1810, T8); End;
Procedure Gp0I(V : LongInt); Begin Li(AT, V); Sw(AT, $1810, T8); End;
Procedure Gp1I(V : LongInt); Begin Li(AT, V); Sw(AT, $1814, T8); End;

{ ---------------------------------------------------------------- }
{ donnees                                                           }
{ ---------------------------------------------------------------- }

Var
  Logo : Array[0..63, 0..63] Of Byte;
  Fnt : Array[0..47, 0..255] Of Byte;
  LogoPal, FontPal : Array[0..15] Of LongInt;

Function Rgb15(R, G, B : LongInt) : LongInt;
Begin
  Rgb15 := (R Shr 3) Or ((G Shr 3) Shl 5) Or ((B Shr 3) Shl 10);
End;

Procedure MakeLogo;
Var X, Y, D, I, K : LongInt; Dx, Dy : Real;
Begin
  For I := 1 To 6 Do LogoPal[I] := Rgb15(20 + I * 18, 40 + I * 22, 120 + I * 20) Or $8000;
  LogoPal[0] := $8000;
  LogoPal[7] := Rgb15(10, 16, 60) Or $8000;
  LogoPal[12] := Rgb15(250, 200, 40) Or $8000;
  LogoPal[13] := Rgb15(150, 100, 10) Or $8000;
  LogoPal[15] := Rgb15(248, 248, 248) Or $8000;
  For I := 8 To 11 Do LogoPal[I] := LogoPal[7];
  LogoPal[14] := LogoPal[15];
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      Dx := X - 31.5; Dy := Y - 31.5;
      D := Round(Sqrt(Dx * Dx + Dy * Dy));
      K := 6 - D Div 6;
      If K < 1 Then K := 1;
      Logo[Y, X] := K;
      If (D >= 25) And (D <= 29) Then Logo[Y, X] := 15;
      If (X < 2) Or (Y < 2) Or (X > 61) Or (Y > 61) Then Logo[Y, X] := 7;
    End;
  { la lettre Z }
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      If ((Y >= 17) And (Y <= 22) And (X >= 19) And (X <= 45)) Or
         ((Y >= 41) And (Y <= 46) And (X >= 19) And (X <= 45)) Then Logo[Y, X] := 12;
      { diagonale de (45,22) a (19,41) }
      If (Y > 22) And (Y < 41) Then
      Begin
        D := 45 - ((Y - 22) * 26) Div 19;
        If (X >= D - 5) And (X <= D + 1) Then Logo[Y, X] := 12;
      End;
    End;
  { ombre de la lettre }
  For Y := 62 DownTo 1 Do
    For X := 62 DownTo 1 Do
      If (Logo[Y, X] <> 12) And (Logo[Y - 1, X - 1] = 12) Then Logo[Y, X] := 13;
End;

Procedure MakeFont;
Var G, R, C, X, Y, Bx, By : LongInt;
Begin
  FontPal[0] := 0;
  FontPal[1] := Rgb15(255, 255, 255);
  FontPal[2] := Rgb15(16, 16, 40) Or $8000;
  For G := 3 To 15 Do FontPal[G] := FontPal[1];
  FillChar(Fnt, SizeOf(Fnt), 0);
  For G := 1 To 40 Do
  Begin
    Bx := (G Mod 16) * 16 + 3; By := (G Div 16) * 16 + 1;
    { ombre puis lettre (chaque point de la police 5 x 7 devient 2 x 2) }
    For C := 0 To 1 Do
      For R := 0 To 6 Do
        For X := 0 To 4 Do
          If (Font57[G, R] And ($10 Shr X)) <> 0 Then
            For Y := 0 To 3 Do
              Fnt[By + R * 2 + (Y Shr 1) + 1 - C, Bx + X * 2 + (Y And 1) + 1 - C] := 2 - C;
  End;
End;

{ codage ADPCM de la PlayStation (blocs de 16 octets, 28 echantillons) }
Const
  FPos : Array[0..4] Of LongInt = (0, 60, 115, 98, 122);
  FNeg : Array[0..4] Of LongInt = (0, 0, -52, -55, -60);

Var
  Adpcm : Array[0..63] Of Byte;

Procedure MakeSample;
Var Smp : Array[0..111] Of LongInt; I, Blk, F, Sh, K, P1, P2, Best, Err, D, Q, V, Bf, Bs : LongInt;
    S1, S2, B1, B2 : LongInt; Nib : Array[0..27] Of LongInt; BestNib : Array[0..27] Of LongInt;
Begin
  { 4 periodes : fondamentale + harmoniques douces }
  For I := 0 To 111 Do
    Smp[I] := Round(9000.0 * Sin(2 * Pi * I / 28) + 3000.0 * Sin(4 * Pi * I / 28) + 1200.0 * Sin(6 * Pi * I / 28));
  P1 := 0; P2 := 0;
  For Blk := 0 To 3 Do
  Begin
    Best := MaxLongInt; Bf := 0; Bs := 0; B1 := 0; B2 := 0;
    For F := 0 To 3 Do
      For Sh := 0 To 12 Do
      Begin
        S1 := P1; S2 := P2; Err := 0;
        For K := 0 To 27 Do
        Begin
          V := Smp[Blk * 28 + K];
          D := V - ((S1 * FPos[F] + S2 * FNeg[F] + 32) Div 64);
          { quantification : valeur sur 4 bits decalee de (12 - shift) }
          Q := D;
          If 12 - Sh > 0 Then
          Begin
            If Q >= 0 Then Q := (Q + (1 Shl (11 - Sh))) Div (1 Shl (12 - Sh))
            Else Q := -((-Q + (1 Shl (11 - Sh))) Div (1 Shl (12 - Sh)));
          End;
          If Q > 7 Then Q := 7;
          If Q < -8 Then Q := -8;
          Nib[K] := Q;
          V := (Q Shl (12 - Sh));
          V := V + ((S1 * FPos[F] + S2 * FNeg[F] + 32) Div 64);
          If V > 32767 Then V := 32767;
          If V < -32768 Then V := -32768;
          Err := Err + Abs(V - Smp[Blk * 28 + K]);
          S2 := S1; S1 := V;
        End;
        If Err < Best Then
        Begin
          Best := Err; Bf := F; Bs := Sh; B1 := S1; B2 := S2;
          For K := 0 To 27 Do BestNib[K] := Nib[K];
        End;
      End;
    P1 := B1; P2 := B2;
    Adpcm[Blk * 16] := Bs Or (Bf Shl 4);
    Case Blk Of
      0 : Adpcm[Blk * 16 + 1] := 4;      { debut de boucle }
      3 : Adpcm[Blk * 16 + 1] := 3;      { fin, on reprend au debut de boucle }
    Else Adpcm[Blk * 16 + 1] := 0;
    End;
    For K := 0 To 13 Do
      Adpcm[Blk * 16 + 2 + K] := (BestNib[K * 2] And 15) Or ((BestNib[K * 2 + 1] And 15) Shl 4);
  End;
End;

Procedure EmitAscii(S : String);
Var I, W : LongInt; B : Array[0..3] Of Byte;
Begin
  S := S + #0;
  While (Length(S) And 3) <> 0 Do S := S + #0;
  I := 1;
  While I <= Length(S) Do
  Begin
    B[0] := Ord(S[I]); B[1] := Ord(S[I + 1]); B[2] := Ord(S[I + 2]); B[3] := Ord(S[I + 3]);
    W := B[0] Or (B[1] Shl 8) Or (B[2] Shl 16) Or (LongInt(B[3]) Shl 24);
    Emit(W);
    Inc(I, 4);
  End;
End;

{ ---------------------------------------------------------------- }
{ le programme MIPS                                                 }
{ ---------------------------------------------------------------- }

Var
  LMats, LVerts, LSxy, LPad1, LPad2, LLogo, LFont, LLogoPal, LFontPal, LSample, LCharTab,
  LNotes, LStr1, LStr2, LText, LMusCnt, LNoteIdx, LTxtCol, LUpload : LongInt;

Procedure EmitUpload(L, X, Y, W, H : LongInt);
Begin
  La(A0, L);
  Li(A1, (Y Shl 16) Or X);
  Li(A2, (H Shl 16) Or W);
  Li(A3, (W * H) Div 2);
  Jal(LUpload);
End;

Procedure Program1;
Var LMain, LWait, LSkip, LNoPad, LDone, LL, I, V, F, Ok : LongInt;
Begin
  LMain := NewLab; LWait := NewLab;
  LMats := NewLab; LVerts := NewLab; LSxy := NewLab; LPad1 := NewLab; LPad2 := NewLab;
  LLogo := NewLab; LFont := NewLab; LLogoPal := NewLab; LFontPal := NewLab; LSample := NewLab;
  LCharTab := NewLab; LNotes := NewLab; LStr1 := NewLab; LStr2 := NewLab; LText := NewLab;
  LMusCnt := NewLab; LNoteIdx := NewLab; LTxtCol := NewLab; LUpload := NewLab;

  { --- demarrage : pile, coprocesseur 2 (GTE) --- }
  Li(SP, LongInt($801FFF00));
  Mfc0(T0, 12);
  Lui(T1, $4000); OrR(T0, T0, T1);
  Mtc0(T0, 12);
  Nop; Nop;
  Li(T0, 160 Shl 16); Ctc2(T0, 24);    { OFX }
  Li(T0, 120 Shl 16); Ctc2(T0, 25);    { OFY }
  Li(T0, 300); Ctc2(T0, 26);           { H : distance de projection }
  Ctc2(ZR, 5); Ctc2(ZR, 6);

  { --- GPU --- }
  IoBase;
  Gp1I($00000000);
  Gp1I($01000000);
  Gp1I($08000001);                     { 320 x 240, NTSC, 15 bits }
  Gp1I($06C60260);
  Gp1I($07040010);
  Gp1I($05000000);
  Gp1I($03000000);                     { affichage actif }
  GpuWait;
  Gp0I(LongInt($E100060A)); Gp0I(LongInt($E2000000)); Gp0I(LongInt($E3000000));
  Gp0I(LongInt($E4000000) Or (479 Shl 10) Or 319); Gp0I(LongInt($E5000000)); Gp0I(LongInt($E6000000));
  { efface les deux tampons }
  GpuWait;
  Gp0I($02000000); Gp0I(0); Gp0I((480 Shl 16) Or 320);
  EmitUpload(LLogo, LogoX, 0, 16, 64);
  EmitUpload(LFont, FontX, 0, 64, 48);
  EmitUpload(LLogoPal, LogoX, 256, 16, 1);
  EmitUpload(LFontPal, LogoX, 257, 16, 1);

  { --- SPU : echantillon copie par le DMA (canal 4) --- }
  IoBase;
  Sh(ZR, $1DAA, T8);
  Li(AT, $3FFF); Sh(AT, $1D80, T8); Sh(AT, $1D82, T8);
  Sh(ZR, $1D84, T8); Sh(ZR, $1D86, T8); Sh(ZR, $1DB0, T8); Sh(ZR, $1DB2, T8);
  Sh(ZR, $1D90, T8); Sh(ZR, $1D92, T8); Sh(ZR, $1D94, T8); Sh(ZR, $1D96, T8);
  Sh(ZR, $1D98, T8); Sh(ZR, $1D9A, T8);
  Li(AT, 4); Sh(AT, $1DAC, T8);
  Li(AT, $200); Sh(AT, $1DA6, T8);     { adresse de transfert : 1000h }
  Li(AT, $C020); Sh(AT, $1DAA, T8);    { SPU actif, transfert par DMA }
  Lw(AT, $10F0, T8);
  Lui(T0, $0008); OrR(AT, AT, T0); Sw(AT, $10F0, T8);
  La(T0, LSample); Sw(T0, $10C0, T8);
  Li(AT, $00010010); Sw(AT, $10C4, T8);
  Li(AT, $01000201); Sw(AT, $10C8, T8);
  Li(T1, 100000);
  LL := NewLab; Here(LL);
  Addiu(T1, T1, -1);
  LDone := NewLab;
  Blez(T1, LDone);
  Lw(AT, $10C8, T8);
  Lui(T0, $0100); AndR(AT, AT, T0);
  Bne(AT, ZR, LL);
  Here(LDone);
  Li(AT, $C000); Sh(AT, $1DAA, T8);
  For V := 0 To 3 Do
  Begin
    Li(AT, $2C00); Sh(AT, $1C00 + V * 16, T8); Sh(AT, $1C02 + V * 16, T8);
    Sh(ZR, $1C04 + V * 16, T8);
    Li(AT, $200); Sh(AT, $1C06 + V * 16, T8);
    Li(AT, $0068); Sh(AT, $1C08 + V * 16, T8);   { ADSR : attaque rapide, decroissance }
    Li(AT, $CC28); Sh(AT, $1C0A + V * 16, T8);   { maintien decroissant, relachement }
  End;

  { --- manettes et evenement du retour de trame --- }
  La(A0, LPad1); Li(A1, 34); La(A2, LPad2); Li(A3, 34);
  Bios($B0, $12);                      { InitPad }
  Bios($B0, $13);                      { StartPad }
  Li(A0, LongInt($F2000003)); Li(A1, 2); Li(A2, $2000); Move(A3, ZR);
  Bios($B0, $08);                      { OpenEvent(RCnt3, EvSpINT, EvMdNOINTR) }
  Move(S6, V0);
  Move(A0, S6);
  Bios($B0, $0C);                      { EnableEvent }
  IoBase;
  Lw(AT, $1074, T8); Ori(AT, AT, 1); Sw(AT, $1074, T8);

  { etat : s0 image, s1 angle (8.8), s2 vitesse, s3 distance, s4 tampon,
    s5 options (1 musique, 2 transparence, 4 pause), s7 boutons }
  Move(S0, ZR); Move(S1, ZR); Li(S2, 320); Li(S3, 560); Move(S4, ZR); Li(S5, 1); Move(S7, ZR);

  { ================= boucle principale ================= }
  Here(LMain);
  Here(LWait);
  Move(A0, S6);
  Bios($B0, $0B);                      { TestEvent }
  Beq(V0, ZR, LWait);
  Addiu(S0, S0, 1);

  { manette 1 : octet 0 = 0 si branchee, octets 2-3 = boutons (actifs a 0) }
  La(T0, LPad1);
  Lbu(T1, 0, T0);
  Lhu(T2, 2, T0);
  LNoPad := NewLab; LSkip := NewLab;
  Bne(T1, ZR, LNoPad);
  NorR(T2, T2, ZR); Andi(T2, T2, $FFFF);
  Jmp(LSkip);
  Here(LNoPad);
  Move(T2, ZR);
  Here(LSkip);
  NorR(T3, S7, ZR); AndR(T3, T3, T2); Move(S7, T2);   { t3 = nouvelles pressions }
  { gauche / droite : vitesse }
  LL := NewLab; Andi(T4, T2, $80); Beq(T4, ZR, LL); Addiu(S2, S2, -8); Here(LL);
  LL := NewLab; Andi(T4, T2, $20); Beq(T4, ZR, LL); Addiu(S2, S2, 8); Here(LL);
  { haut / bas : distance (300 a 1500) }
  LL := NewLab; Andi(T4, T2, $10); Beq(T4, ZR, LL); Addiu(S3, S3, -8); Here(LL);
  LL := NewLab; Andi(T4, T2, $40); Beq(T4, ZR, LL); Addiu(S3, S3, 8); Here(LL);
  LL := NewLab; Slti(T4, S3, 300); Beq(T4, ZR, LL); Li(S3, 300); Here(LL);
  LL := NewLab; Slti(T4, S3, 1501); Bne(T4, ZR, LL); Li(S3, 1500); Here(LL);
  { croix, rond, start, triangle }
  LL := NewLab; Andi(T4, T3, $4000); Beq(T4, ZR, LL); Xori(S5, S5, 1); Here(LL);
  LL := NewLab; Andi(T4, T3, $2000); Beq(T4, ZR, LL); Xori(S5, S5, 2); Here(LL);
  LL := NewLab; Andi(T4, T3, $0008); Beq(T4, ZR, LL); Xori(S5, S5, 4); Here(LL);
  LL := NewLab; Andi(T4, T3, $1000); Beq(T4, ZR, LL); Move(S1, ZR); Li(S2, 320); Li(S3, 560); Here(LL);
  { rotation }
  LL := NewLab; Andi(T4, S5, 4); Bne(T4, ZR, LL); Addu(S1, S1, S2); Here(LL);

  { double tampon : on dessine dans s4, on affiche l'autre }
  Xori(S4, S4, 1);
  Sll(T0, S4, 8); Sll(T1, S4, 4); Subu(T0, T0, T1);  { t0 = s4 * 240 }
  Li(T1, 240); Subu(T1, T1, T0);
  IoBase;
  Sll(T1, T1, 10); Lui(AT, $0500); OrR(AT, AT, T1); Sw(AT, $1814, T8);
  GpuWait;
  Sll(T1, T0, 10); Lui(AT, $E300); OrR(AT, AT, T1); Gp0R(AT);
  Addiu(T1, T0, 239); Sll(T1, T1, 10); Ori(T1, T1, 319); Lui(AT, $E400); OrR(AT, AT, T1); Gp0R(AT);
  Sll(T1, T0, 11); Lui(AT, $E500); OrR(AT, AT, T1); Gp0R(AT);
  Gp0I(LongInt($E100060A));
  { fond : quadrilatere de Gouraud }
  GpuWait;
  Gp0I($38602010); Gp0I(0);
  Gp0I($00603010); Gp0I(320);
  Gp0I($00806000); Gp0I(240 Shl 16);
  Gp0I($00A08000); Gp0I((240 Shl 16) Or 320);

  { transparence : t5 = 02000000h si active }
  Andi(T5, S5, 2); Sll(T5, T5, 24);

  { --- cube : matrice de rotation, puis RTPS sur les 8 sommets --- }
  Srl(T0, S1, 8); Andi(T0, T0, 255);
  Sll(T1, T0, 4); Sll(T0, T0, 2); Addu(T0, T0, T1);
  La(T1, LMats); Addu(T0, T0, T1);
  For I := 0 To 4 Do Begin Lw(T1, I * 4, T0); Ctc2(T1, I); End;
  Ctc2(S3, 7);
  La(T7, LVerts); La(T6, LSxy);
  For I := 0 To 7 Do
  Begin
    Lw(T1, I * 8, T7); Lw(T2, I * 8 + 4, T7);
    Mtc2(T1, 0); Mtc2(T2, 1);
    Cop2($0180001);                    { RTPS }
    Mfc2(T3, 14);
    Sw(T3, I * 4, T6);
  End;
  { faces : NCLIP pour eliminer les faces cachees }
  For F := 0 To 5 Do
  Begin
    Ok := NewLab;
    Lw(T0, Faces[F, 0] * 4, T6); Lw(T1, Faces[F, 1] * 4, T6);
    Lw(T2, Faces[F, 2] * 4, T6); Lw(T3, Faces[F, 3] * 4, T6);
    Mtc2(T0, 12); Mtc2(T1, 13); Mtc2(T2, 14);
    Cop2($1400006);                    { NCLIP }
    Mfc2(T4, 24);
    Blez(T4, Ok);
    GpuWait;
    If (F And 1) = 0 Then
    Begin
      Li(AT, $2C808080); OrR(AT, AT, T5); Gp0R(AT);
      Gp0R(T0); Gp0I((LogoClut Shl 16) Or 0);
      Gp0R(T1); Gp0I((LogoPage Shl 16) Or 63);
      Gp0R(T2); Gp0I(63 Shl 8);
      Gp0R(T3); Gp0I((63 Shl 8) Or 63);
    End
    Else
    Begin
      Li(AT, $38000000 Or VCol[Faces[F, 0]]); OrR(AT, AT, T5); Gp0R(AT); Gp0R(T0);
      Gp0I(VCol[Faces[F, 1]]); Gp0R(T1);
      Gp0I(VCol[Faces[F, 2]]); Gp0R(T2);
      Gp0I(VCol[Faces[F, 3]]); Gp0R(T3);
    End;
    Here(Ok);
  End;

  { --- textes --- }
  GpuWait;
  Gp0I(LongInt($E100060B));
  Srl(T0, S0, 3); Andi(T0, T0, 7); Sll(T0, T0, 2);
  La(T1, LTxtCol); Addu(T0, T0, T1); Lw(A3, 0, T0);
  La(A0, LStr1); Li(A1, 96); Li(A2, 12);
  Jal(LText);
  La(A0, LStr2); Li(A1, 48); Li(A2, 212); Li(A3, $808080);
  Jal(LText);

  { --- musique : une note toutes les 12 images --- }
  LSkip := NewLab;
  Andi(T0, S5, 1); Beq(T0, ZR, LSkip);
  La(T6, LMusCnt); Lw(T0, 0, T6);
  Addiu(T0, T0, 1);
  Slti(T1, T0, 12);
  Sw(T0, 0, T6);
  Bne(T1, ZR, LSkip);
  Sw(ZR, 0, T6);
  La(T6, LNoteIdx); Lw(T0, 0, T6);
  Addiu(T1, T0, 1); Andi(T1, T1, 15); Sw(T1, 0, T6);
  Sll(T1, T0, 1); La(T2, LNotes); Addu(T1, T1, T2); Lhu(T1, 0, T1);
  Beq(T1, ZR, LSkip);
  IoBase;
  Andi(T2, T0, 3); Sll(T3, T2, 4); Addu(T3, T3, T8);
  Sh(T1, $1C04, T3);
  Li(T4, 1); Sllv(T4, T4, T2);
  Sh(T4, $1D88, T8);
  Here(LSkip);

  Jmp(LMain);

  { ================= sous-programmes ================= }
  { copie vers la VRAM : a0 donnees, a1 y:x, a2 h:w, a3 nombre de mots }
  Here(LUpload);
  IoBase;
  GpuWait;
  Gp0I($01000000);
  Gp0I(LongInt($A0000000)); Gp0R(A1); Gp0R(A2);
  LL := NewLab; Here(LL);
  Lw(T0, 0, A0);
  Gp0R(T0);
  Addiu(A0, A0, 4); Addiu(A3, A3, -1);
  Bgtz(A3, LL);
  Jr(RA);

  { texte : a0 chaine, a1 x, a2 y, a3 couleur }
  Here(LText);
  IoBase;
  La(T7, LCharTab);
  LL := NewLab; LDone := NewLab; LSkip := NewLab;
  Here(LL);
  Lbu(T0, 0, A0);
  Beq(T0, ZR, LDone);
  Addiu(A0, A0, 1);
  Addu(T1, T7, T0); Lbu(T1, 0, T1);
  Beq(T1, ZR, LSkip);
  Andi(T2, T1, 15); Sll(T2, T2, 4);
  Srl(T3, T1, 4); Sll(T3, T3, 12); OrR(T2, T2, T3);
  Lui(T3, FontClut); OrR(T2, T2, T3);
  GpuWait;
  Lui(AT, $7C00); OrR(AT, AT, A3); Gp0R(AT);
  Sll(T3, A2, 16); OrR(T3, T3, A1); Gp0R(T3);
  Gp0R(T2);
  Here(LSkip);
  Addiu(A1, A1, 16);
  Jmp(LL);
  Here(LDone);
  Jr(RA);
End;

Procedure Data1;
Var A, I, X, Y, W, C : LongInt; Ax, Ay, Cx, Sx, Cy, Sy : Real;
    M : Array[0..2, 0..2] Of LongInt; Ch : Array[0..127] Of Byte;
Begin
  { matrices de rotation : R = Rx(3a) * Ry(a) }
  Here(LMats);
  For A := 0 To 255 Do
  Begin
    Ay := 2 * Pi * A / 256; Ax := 2 * Pi * ((A * 3) Mod 256) / 256;
    Cx := Cos(Ax); Sx := Sin(Ax); Cy := Cos(Ay); Sy := Sin(Ay);
    M[0, 0] := Round(4096 * Cy); M[0, 1] := 0; M[0, 2] := Round(4096 * Sy);
    M[1, 0] := Round(4096 * Sx * Sy); M[1, 1] := Round(4096 * Cx); M[1, 2] := Round(-4096 * Sx * Cy);
    M[2, 0] := Round(-4096 * Cx * Sy); M[2, 1] := Round(4096 * Sx); M[2, 2] := Round(4096 * Cx * Cy);
    Emit((M[0, 0] And $FFFF) Or (M[0, 1] Shl 16));
    Emit((M[0, 2] And $FFFF) Or (M[1, 0] Shl 16));
    Emit((M[1, 1] And $FFFF) Or (M[1, 2] Shl 16));
    Emit((M[2, 0] And $FFFF) Or (M[2, 1] Shl 16));
    Emit(M[2, 2] And $FFFF);
  End;
  { sommets du cube (SVECTOR : x, y puis z) }
  Here(LVerts);
  For I := 0 To 7 Do
  Begin
    If (I And 1) <> 0 Then X := 100 Else X := -100;
    If (I And 2) <> 0 Then Y := 100 Else Y := -100;
    If (I And 4) <> 0 Then W := 100 Else W := -100;
    Emit((X And $FFFF) Or (Y Shl 16));
    Emit(W And $FFFF);
  End;
  Here(LSxy); For I := 0 To 7 Do Emit(0);
  Here(LPad1); For I := 0 To 9 Do Emit(-1);
  Here(LPad2); For I := 0 To 9 Do Emit(-1);
  Here(LMusCnt); Emit(0);
  Here(LNoteIdx); Emit(0);
  Here(LTxtCol);
  Emit($8080FF); Emit($80C0FF); Emit($80FFFF); Emit($80FFC0); Emit($A0FF80); Emit($FFC080); Emit($FF80A0); Emit($C080FF);
  { texture du logo (4 bits : deux points par octet, quatre par demi-mot) }
  Here(LLogo);
  For Y := 0 To 63 Do
    For X := 0 To 7 Do
    Begin
      W := 0;
      For I := 0 To 7 Do W := W Or (LongInt(Logo[Y, X * 8 + I]) Shl (I * 4));
      Emit(W);
    End;
  Here(LFont);
  For Y := 0 To 47 Do
    For X := 0 To 31 Do
    Begin
      W := 0;
      For I := 0 To 7 Do W := W Or (LongInt(Fnt[Y, X * 8 + I]) Shl (I * 4));
      Emit(W);
    End;
  Here(LLogoPal); For I := 0 To 7 Do Emit(LogoPal[I * 2] Or (LogoPal[I * 2 + 1] Shl 16));
  Here(LFontPal); For I := 0 To 7 Do Emit(FontPal[I * 2] Or (FontPal[I * 2 + 1] Shl 16));
  Here(LSample);
  For I := 0 To 15 Do
    Emit(Adpcm[I * 4] Or (Adpcm[I * 4 + 1] Shl 8) Or (Adpcm[I * 4 + 2] Shl 16) Or (LongInt(Adpcm[I * 4 + 3]) Shl 24));
  Here(LNotes);
  For I := 0 To 7 Do
  Begin
    { hauteur : f * 28 / 44100 * 4096 (1 periode par bloc de 28) }
    X := Round(Melody[I * 2] * 28.0 * 4096.0 / 44100.0);
    Y := Round(Melody[I * 2 + 1] * 28.0 * 4096.0 / 44100.0);
    Emit(X Or (Y Shl 16));
  End;
  { table des caracteres -> numero de glyphe }
  Here(LCharTab);
  FillChar(Ch, SizeOf(Ch), 0);
  For I := 1 To Length(Glyphs) Do Ch[Ord(Glyphs[I])] := I - 1;
  For I := 0 To 31 Do
    Emit(Ch[I * 4] Or (Ch[I * 4 + 1] Shl 8) Or (Ch[I * 4 + 2] Shl 16) Or (LongInt(Ch[I * 4 + 3]) Shl 24));
  Here(LStr1); EmitAscii('OS2-ZERO');
  Here(LStr2); EmitAscii('PASCAL - OS2PC');
  C := 0;
  If C = 0 Then ;
End;

Procedure Resolve;
Var I, P, T, W : LongInt;
Begin
  For I := 0 To NFix - 1 Do
  Begin
    P := Fix[I].Pos;
    If Lab[Fix[I].Lab] < 0 Then Begin WriteLn('etiquette non definie ', Fix[I].Lab); Halt(1); End;
    T := Addr(Fix[I].Lab);
    W := Code[P];
    Case Fix[I].Kind Of
      1 : W := (W And LongInt($FFFF0000)) Or ((Lab[Fix[I].Lab] - (P + 1)) And $FFFF);
      2 : W := (W And LongInt($FC000000)) Or ((T Shr 2) And $3FFFFFF);
      3 : W := (W And LongInt($FFFF0000)) Or (((T + $8000) Shr 16) And $FFFF);
      4 : W := (W And LongInt($FFFF0000)) Or (T And $FFFF);
    End;
    Code[P] := W;
  End;
End;

{ ---------------------------------------------------------------- }
{ fichiers                                                          }
{ ---------------------------------------------------------------- }

Var
  Exe : Array[0..131071] Of Byte;
  ExeSize : LongInt;
  Dir : String;

Procedure Put32(Var B : Array Of Byte; P, V : LongInt);
Begin
  B[P] := V And $FF; B[P + 1] := (V Shr 8) And $FF; B[P + 2] := (V Shr 16) And $FF; B[P + 3] := (V Shr 24) And $FF;
End;

Procedure Put32B(Var B : Array Of Byte; P, V : LongInt);
Begin
  B[P + 3] := V And $FF; B[P + 2] := (V Shr 8) And $FF; B[P + 1] := (V Shr 16) And $FF; B[P] := (V Shr 24) And $FF;
End;

Procedure PutBoth32(Var B : Array Of Byte; P, V : LongInt);
Begin
  Put32(B, P, V); Put32B(B, P + 4, V);
End;

Procedure PutBoth16(Var B : Array Of Byte; P, V : LongInt);
Begin
  B[P] := V And $FF; B[P + 1] := (V Shr 8) And $FF; B[P + 2] := (V Shr 8) And $FF; B[P + 3] := V And $FF;
End;

Procedure PutStr(Var B : Array Of Byte; P : LongInt; S : String; Len : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Len - 1 Do
    If I < Length(S) Then B[P + I] := Ord(S[I + 1]) Else B[P + I] := 32;
End;

Procedure BuildExe;
Var TSize, I : LongInt;
Begin
  FillChar(Exe, SizeOf(Exe), 0);
  TSize := ((N * 4) + 2047) And Not 2047;
  ExeSize := 2048 + TSize;
  If ExeSize > SizeOf(Exe) Then Begin WriteLn('EXE trop gros'); Halt(1); End;
  PutStr(Exe, 0, 'PS-X EXE', 8);
  Put32(Exe, $10, Org);                { pc0 }
  Put32(Exe, $14, 0);                  { gp0 }
  Put32(Exe, $18, Org);                { adresse du texte }
  Put32(Exe, $1C, TSize);
  Put32(Exe, $30, LongInt($801FFF00)); { pile }
  Put32(Exe, $34, 0);
  PutStr(Exe, $4C, 'OS2-Zero : demonstration de l''Emulateur PS1 (MKPS1DEM)', 56);
  For I := 0 To N - 1 Do Put32(Exe, 2048 + I * 4, Code[I]);
End;

Procedure WriteFile(Name : String; Var B; Len : LongInt);
Var F : File;
Begin
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Begin WriteLn('ecriture impossible : ', Name); Halt(1); End;
  BlockWrite(F, B, Len);
  Close(F);
  WriteLn(Name, ' : ', Len, ' octets');
End;

{ image ISO 9660 minimale : SYSTEM.CNF et OS2DEMO.EXE a la racine }
Var
  Iso : Array[0..200 * 2048 - 1] Of Byte;

Procedure DirRec(P, Lba, Size, Flags : LongInt; Name : String; Var Len : LongInt);
Var L : LongInt;
Begin
  L := 33 + Length(Name);
  If Odd(L) Then Inc(L);
  Iso[P] := L;
  PutBoth32(Iso, P + 2, Lba);
  PutBoth32(Iso, P + 10, Size);
  Iso[P + 18] := 126; Iso[P + 19] := 1; Iso[P + 20] := 1; { 2026-01-01 }
  Iso[P + 25] := Flags;
  PutBoth16(Iso, P + 28, 1);
  Iso[P + 32] := Length(Name);
  PutStr(Iso, P + 33, Name, Length(Name));
  Len := L;
End;

Procedure BuildIso;
Const RootLba = 20; CnfLba = 21; ExeLba = 22;
Var Cnf : String; Total, P, L, I : LongInt;
Begin
  FillChar(Iso, SizeOf(Iso), 0);
  Cnf := 'BOOT = cdrom:\OS2DEMO.EXE;1'#13#10'TCB = 4'#13#10'EVENT = 10'#13#10'STACK = 801FFF00'#13#10;
  Total := ExeLba + ExeSize Div 2048;
  { descripteur primaire }
  P := 16 * 2048;
  Iso[P] := 1; PutStr(Iso, P + 1, 'CD001', 5); Iso[P + 6] := 1;
  PutStr(Iso, P + 8, 'PLAYSTATION', 32);
  PutStr(Iso, P + 40, 'OS2DEMO', 32);
  PutBoth32(Iso, P + 80, Total);
  PutBoth16(Iso, P + 120, 1); PutBoth16(Iso, P + 124, 1); PutBoth16(Iso, P + 128, 2048);
  PutBoth32(Iso, P + 132, 10);
  Put32(Iso, P + 140, 18); Put32B(Iso, P + 148, 19);
  DirRec(P + 156, RootLba, 2048, 2, #0, L);
  PutStr(Iso, P + 190, '', 128); PutStr(Iso, P + 318, 'OS2-ZERO', 128);
  PutStr(Iso, P + 446, 'MKPS1DEM', 128); PutStr(Iso, P + 574, 'MKPS1DEM', 128);
  PutStr(Iso, P + 702, '', 37); PutStr(Iso, P + 739, '', 37); PutStr(Iso, P + 776, '', 37);
  For I := 0 To 3 Do PutStr(Iso, P + 813 + I * 17, '2026010100000000', 16);
  Iso[P + 881] := 1;
  { terminateur }
  P := 17 * 2048;
  Iso[P] := 255; PutStr(Iso, P + 1, 'CD001', 5); Iso[P + 6] := 1;
  { tables des chemins (L puis M) }
  P := 18 * 2048; Iso[P] := 1; Put32(Iso, P + 2, RootLba); Iso[P + 6] := 1;
  P := 19 * 2048; Iso[P] := 1; Put32B(Iso, P + 2, RootLba); Iso[P + 7] := 1;
  { racine }
  P := RootLba * 2048;
  DirRec(P, RootLba, 2048, 2, #0, L); Inc(P, L);
  DirRec(P, RootLba, 2048, 2, #1, L); Inc(P, L);
  DirRec(P, ExeLba, ExeSize, 0, 'OS2DEMO.EXE;1', L); Inc(P, L);
  DirRec(P, CnfLba, Length(Cnf), 0, 'SYSTEM.CNF;1', L); Inc(P, L);
  { fichiers }
  PutStr(Iso, CnfLba * 2048, Cnf, Length(Cnf));
  System.Move(Exe, Iso[ExeLba * 2048], ExeSize);
  WriteFile(Dir + 'OS2DEMO.ISO', Iso, Total * 2048);
End;

Begin
  If ParamCount < 1 Then
  Begin
    WriteLn('MKPS1DEM dossier : ecrit OS2DEMO.EXE et OS2DEMO.ISO (demonstration de l''Emulateur PS1)');
    Halt(1);
  End;
  Dir := ParamStr(1);
  If (Dir <> '') And Not (Dir[Length(Dir)] In ['/', '\']) Then Dir := Dir + '/';
  N := 0; NLab := 0; NFix := 0;
  MakeLogo;
  MakeFont;
  MakeSample;
  Program1;
  Data1;
  Resolve;
  BuildExe;
  WriteFile(Dir + 'OS2DEMO.EXE', Exe, ExeSize);
  BuildIso;
End.

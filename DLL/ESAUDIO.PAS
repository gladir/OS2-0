{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote audio ESAUDIO.DLL de OS/2-0 : Ensoniq AudioPCI
                (ES1370) et Creative Sound Blaster PCI 64/128 (ES1370).
}

Library ESAUDIO;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC ESAUDIO.PAS   (produit ESAUDIO.DLL)

  Pilote de l'Ensoniq AudioPCI ES1370 (aussi vendu comme Creative Sound
  Blaster PCI 64), bus PCI (fabricant 1274h, modele 5000h), pour
  MDM.DLL. Meme interface que SBAUDIO.DLL : point d'entree AUDIOSTRATEGY
  (ordinal 1) et paquet de requete.

  La puce lit la memoire elle-meme (bus maitre) : lecture par le canal
  DAC2, enregistrement par le canal ADC, en mode boucle sur un tampon
  circulaire de 64 Ko (registres de trame des pages memoire 0Ch et 0Dh :
  adresse, puis taille en mots de 32 bits - 1 ; le mot haut donne la
  position courante). 8 ou 16 bits, mono ou stereo (registre de controle
  serie) ; frequence : diviseur PCLKDIV du registre de controle,
  1 411 200 / (diviseur + 2) Hz (commun a DAC2 et a l'ADC). Le codec
  AK4531 (volumes, melangeur) est programme par le registre 10h. Source
  de l'enregistrement : entree ligne, ou micro par la commande 8 ENTREE
  (+8 : 0 micro, 1 ligne ; interrupteurs d'entree 12h a 15h de l'AK4531,
  niveau du micro 0Eh, gain +30 dB 19h).

  Melangeur (commande 9 MELANGEUR, demande 174 : objet Son) : +8 voie
  (0 general, registres 00h/01h, de 0 a -62 dB ; 1 voix (DAC2), 02h/03h ;
  2 synthe FM, 04h/05h ; 3 CD, 06h/07h ; 4 ligne, 08h/09h ; 5 micro,
  0Eh), +12 gauche, +16 droite (0 a 100), +20 coupe. Les entrees vont
  de 0 dB a -50 dB (pas de 2 dB) ; la coupure est le bit 7, et les
  interrupteurs de sortie 10h (FM, ligne, CD, micro) suivent les voies
  2 a 5. Le micro n'est coupe qu'a la sortie (l'enregistrement le garde).
  Voie -1 : rend en +12 les voies reglables (bit n : voie n). }

Const
  RING = 65536;
  CTRL = $00; STATUS = $04; MEMPAGE = $0C; CODEC = $10; SCTRL = $20;
  DAC2CNT = $28; ADCCNT = $2C;
  CTRL_ADC_EN = $10; CTRL_DAC2_EN = $20; CTRL_CDC_EN = $02;

Var
  Io, PciAddr, Found : LongInt;
  RingMem, RingAddr : LongInt;
  CurDir, CurRate, CurBits, CurCh, Running, CtrlV : LongInt;
  NameBuf : Array[0..63] Of Byte;
  InSrc : LongInt;                     { source de l'enregistrement : -1 ligne (defaut), 0 micro, 1 ligne }
  OutSw : LongInt;                     { interrupteurs de sortie 10h de l'AK4531 (ecriture seule) }
  Dummy0 : LongInt;

Function HeapAlloc(Heap, Flags, Size : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Ports                                                                 }
{ ==================================================================== }

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Procedure OutW(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,ax
  end;
End;

Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
End;

Function InB(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    xor eax,eax
    in al,dx
    mov R,eax
  end;
  InB := R;
End;

Function InW(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    xor eax,eax
    in ax,dx
    mov R,eax
  end;
  InW := R;
End;

Function InL(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    in eax,dx
    mov R,eax
  end;
  InL := R;
End;

Function PciRead(A, Reg : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (Reg And $FC));
  PciRead := InL($CFC);
End;

Procedure PciWrite(A, Reg, V : LongInt);
Begin
  OutL($CF8, A Or (Reg And $FC));
  OutL($CFC, V);
End;

Function RdL(A : LongInt) : LongInt;
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt);
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure PutName(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameBuf[K - 1] := Ord(S[K]);
  NameBuf[Length(S)] := 0;
End;

{ ==================================================================== }
{ Codec AK4531                                                          }
{ ==================================================================== }

Procedure CodecW(R, V : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While ((InL(Io + STATUS) And $200) <> 0) And (K < 10000) Do Inc(K);
  OutW(Io + CODEC, ((R And 255) Shl 8) Or (V And 255));
End;

{ ==================================================================== }
{ Detection                                                             }
{ ==================================================================== }

Function FindCtl : Boolean;
Var Bus, Dev, Fn, A, Id : LongInt;
Begin
  FindCtl := False;
  For Bus := 0 To 7 Do
    For Dev := 0 To 31 Do
      For Fn := 0 To 7 Do
      Begin
        A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8);
        Id := PciRead(A, 0);
        If (Id = $50001274) And (PciAddr = 0) Then PciAddr := A;
      End;
  FindCtl := PciAddr <> 0;
End;

Function EsDetect : Boolean;
Begin
  EsDetect := False;
  PciAddr := 0;
  If Not FindCtl Then Exit;
  Io := PciRead(PciAddr, $10) And $FFFC;
  If Io = 0 Then Exit;
  PciWrite(PciAddr, 4, PciRead(PciAddr, 4) Or 5);
  { interface du codec, puis AK4531 : remise a zero, volumes au maximum,
    melangeur de sortie (voix, DAC2) et entree d'enregistrement (ligne) }
  CtrlV := CTRL_CDC_EN;
  OutL(Io + CTRL, CtrlV);
  OutL(Io + SCTRL, 0);
  CodecW($16, $02);
  Dummy0 := DosSleep(5);
  CodecW($16, $03);
  CodecW($17, $00);
  CodecW($00, $00); CodecW($01, $00);            { volume general }
  CodecW($02, $00); CodecW($03, $00);            { volume de la voix }
  OutSw := 0;
  CodecW($10, OutSw); CodecW($11, $0C);          { sortie : voix G et D }
  CodecW($12, $10); CodecW($13, $08);            { enregistrement : ligne }
  CodecW($14, $10); CodecW($15, $08);
  If RingMem = 0 Then RingMem := HeapAlloc(2, 8, RING + 4096);
  If RingMem = 0 Then Exit;
  RingAddr := (RingMem + 4095) And Not 4095;
  PutName('Ensoniq AudioPCI ES1370');
  Found := 1;
  EsDetect := True;
End;

{ ==================================================================== }
{ Transfert                                                             }
{ ==================================================================== }

Procedure OpenFmt(P : LongInt);
Var Rate, Bits, Ch, Dv : LongInt;
Begin
  CurDir := RdL(P + 8); Rate := RdL(P + 12); Bits := RdL(P + 16); Ch := RdL(P + 20);
  If (Bits <> 8) And (Bits <> 16) Then Bits := 16;
  If (Ch <> 1) And (Ch <> 2) Then Ch := 1;
  If Rate < 4000 Then Rate := 4000;
  If Rate > 48000 Then Rate := 48000;
  Dv := 1411200 Div Rate - 2;
  CurRate := 1411200 Div (Dv + 2);
  CtrlV := (CtrlV And Not $1FFF0000) Or ((Dv And $1FFF) Shl 16);
  OutL(Io + CTRL, CtrlV);
  CurBits := Bits; CurCh := Ch;
  WrL(P + 24, CurRate); WrL(P + 28, Bits); WrL(P + 32, Ch);
  WrL(P + 36, RingAddr); WrL(P + 40, RING);
End;

Procedure StartIo;
Var Fmt, Sc, Smp : LongInt;
Begin
  Fmt := 0;
  If CurBits = 16 Then Fmt := Fmt Or 2;
  If CurCh = 2 Then Fmt := Fmt Or 1;
  Smp := RING Div ((CurBits Div 8) * CurCh);
  Sc := InL(Io + SCTRL);
  If CurDir = 0 Then
  Begin
    { DAC2 : page 0Ch, adresse 38h, taille 3Ch ; format bits 2-3 }
    OutL(Io + MEMPAGE, $0C);
    OutL(Io + $38, RingAddr);
    OutL(Io + $3C, RING Div 4 - 1);
    Sc := (Sc And Not ($0C Or $1000 Or $4000)) Or (Fmt Shl 2);
    OutL(Io + SCTRL, Sc);
    OutL(Io + DAC2CNT, Smp Div 2 - 1);
    CtrlV := CtrlV Or CTRL_DAC2_EN;
  End
  Else
  Begin
    { ADC : page 0Dh, adresse 30h, taille 34h ; format bits 4-5 }
    OutL(Io + MEMPAGE, $0D);
    OutL(Io + $30, RingAddr);
    OutL(Io + $34, RING Div 4 - 1);
    Sc := (Sc And Not ($30 Or $8000)) Or (Fmt Shl 4);
    OutL(Io + SCTRL, Sc);
    OutL(Io + ADCCNT, Smp Div 2 - 1);
    CtrlV := CtrlV Or CTRL_ADC_EN;
  End;
  OutL(Io + CTRL, CtrlV);
  Running := 1;
End;

Procedure StopIo;
Begin
  If Running = 0 Then Exit;
  CtrlV := CtrlV And Not (CTRL_DAC2_EN Or CTRL_ADC_EN);
  OutL(Io + CTRL, CtrlV);
  Running := 0;
End;

Function Position : LongInt;
Var V : LongInt;
Begin
  If CurDir = 0 Then
  Begin
    OutL(Io + MEMPAGE, $0C);
    V := InL(Io + $3C);
  End
  Else
  Begin
    OutL(Io + MEMPAGE, $0D);
    V := InL(Io + $34);
  End;
  Position := (((V Shr 16) And $FFFF) * 4) Mod RING;
End;

Procedure SetVolume(V : LongInt);
Var A : LongInt;
Begin
  If V < 0 Then V := 0;
  If V > 100 Then V := 100;
  If V = 0 Then A := $80 Else A := ((100 - V) * 31) Div 100;
  CodecW($00, A); CodecW($01, A);
End;

{ interrupteurs d'entree de l'AK4531 : 12h/13h ligne G (bit 4) et D
  (bit 3), 14h/15h micro (bit 0) }
Procedure SetInput(S : LongInt);
Begin
  If S = 0 Then
  Begin
    CodecW($0E, $00);                            { niveau du micro }
    CodecW($19, $01);                            { gain du micro +30 dB }
    CodecW($12, $00); CodecW($13, $00);
    CodecW($14, $01); CodecW($15, $01);
  End
  Else
  Begin
    CodecW($12, $10); CodecW($13, $08);
    CodecW($14, $10); CodecW($15, $08);
  End;
End;

{ melangeur (commande 9) : niveau 0 a 100 -> attenuation (N pas) }
Function Att(V, N : LongInt) : LongInt;
Begin
  If V < 0 Then V := 0;
  If V > 100 Then V := 100;
  Att := ((100 - V) * N) Div 100;
End;

Function SetMix(Voie, L, R, Mute : LongInt) : Boolean;
Var Ra, VL, VR, B : LongInt;
Begin
  SetMix := True;
  If (L <= 0) And (R <= 0) Then Mute := 1;
  Case Voie Of
    0, 1 :
      Begin
        VL := Att(L, 31); VR := Att(R, 31);
        If Mute <> 0 Then
        Begin
          VL := VL Or $80; VR := VR Or $80;
        End;
        Ra := Voie * 2;
        CodecW(Ra, VL); CodecW(Ra + 1, VR);
      End;
    2, 3, 4 :
      Begin
        { entrees : 6 = 0 dB, 31 = -50 dB }
        VL := 6 + Att(L, 25); VR := 6 + Att(R, 25);
        If Mute <> 0 Then
        Begin
          VL := VL Or $80; VR := VR Or $80;
        End;
        Ra := 2 + Voie * 2;
        CodecW(Ra, VL); CodecW(Ra + 1, VR);
        Case Voie Of
          2 : B := $60;
          3 : B := $06;
        Else
          B := $18;
        End;
        If Mute <> 0 Then OutSw := OutSw And Not B Else OutSw := OutSw Or B;
        CodecW($10, OutSw);
      End;
    5 :
      Begin
        If Mute = 0 Then CodecW($0E, 6 + Att((L + R) Div 2, 25));
        If Mute <> 0 Then OutSw := OutSw And Not 1 Else OutSw := OutSw Or 1;
        CodecW($10, OutSw);
      End;
  Else
    SetMix := False;
  End;
End;

Function AudioStrategy(P : LongInt) : LongInt;
Var Cmd : LongInt; Ok : Boolean;
Begin
  Cmd := RdL(P);
  WrL(P + 4, 0);
  If (Cmd <> 1) And (Found = 0) Then
  Begin
    WrL(P + 4, 19);
    AudioStrategy := 19;
    Exit;
  End;
  Case Cmd Of
    1 :
      Begin
        Ok := EsDetect;
        If Ok Then
        Begin
          WrL(P + 12, 3);
          WrL(P + 16, LongInt(@NameBuf));
        End;
        If Not Ok Then WrL(P + 4, 20);
      End;
    2 :
      Begin
        StopIo;
        OpenFmt(P);
        If (CurDir = 1) And (InSrc >= 0) Then SetInput(InSrc);
      End;
    3 : StartIo;
    4 :
      Begin
        If Running <> 0 Then WrL(P + 8, Position) Else WrL(P + 8, 0);
      End;
    5, 7 : StopIo;
    6 : SetVolume(RdL(P + 8));
    8 :
      If (RdL(P + 8) = 0) Or (RdL(P + 8) = 1) Then
      Begin
        InSrc := RdL(P + 8);
        SetInput(InSrc);
      End
      Else WrL(P + 4, 3);
    9 :
      If RdL(P + 8) = -1 Then WrL(P + 12, $3F)
      Else If Not SetMix(RdL(P + 8), RdL(P + 12), RdL(P + 16), RdL(P + 20)) Then WrL(P + 4, 3);
  Else
    WrL(P + 4, 3);
  End;
  AudioStrategy := RdL(P + 4);
End;

Exports
  AudioStrategy Index 1 Name 'AUDIOSTRATEGY';

BEGIN
  Found := 0; RingMem := 0; Running := 0; PciAddr := 0; CtrlV := 0; InSrc := -1; OutSw := 0;
  PutName('AudioPCI');
END.

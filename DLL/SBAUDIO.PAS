{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote audio SBAUDIO.DLL de OS/2-0 : cartes Sound Blaster
                (1.x, 2.0, Pro, 16, AWE32/64 et compatibles).
}

Library SBAUDIO;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC SBAUDIO.PAS   (produit SBAUDIO.DLL)

  Pilote des cartes Creative Sound Blaster et compatibles (bus ISA), pour
  MDM.DLL (la couche multimedia, MMPM/2). Comme un pilote de
  peripherique d'OS/2, il a un seul point d'entree, AUDIOSTRATEGY
  (ordinal 1), qui recoit un paquet de requete (tableau de LongInt) :

    +0  commande          +4  etat rendu (0 : bon, sinon code d'erreur)
    1 DETECTER   +8 parametres (chaine ASCIIZ comme la variable BLASTER :
                 "A220 I5 D1 H5 T6", ou 0) ; rend +12 possibilites (1
                 lecture, 2 enregistrement), +16 adresse du nom de la carte
    2 OUVRIR     +8 sens (0 lecture, 1 enregistrement), +12 frequence,
                 +16 bits, +20 canaux ; rend le format de la carte
                 (+24 frequence, +28 bits, +32 canaux), +36 adresse et +40
                 taille du tampon circulaire
    3 DEMARRER   le transfert (DMA en boucle sur le tampon circulaire)
    4 POSITION   rend +8 : octet du tampon que la carte lit (ou ecrit)
    5 ARRETER    6 VOLUME +8 : 0 a 100 (melangeur de la carte)
    7 FERMER
    8 ENTREE     +8 source de l'enregistrement : 0 micro, 1 entree ligne
                 (melangeur : registres 3Dh et 3Eh du Sound Blaster 16,
                 0Ch du Sound Blaster Pro ; le Sound Blaster 1.x/2.0 n'a
                 que le micro : etat 3 pour la ligne) ; gardee pour les
                 enregistrements suivants
    9 MELANGEUR  +8 voie (0 general, 1 son numerique, 2 synthe FM,
                 3 CD, 4 ligne, 5 micro), +12 gauche, +16 droite (0 a
                 100), +20 coupe (demande 174 : objet Son) ; voie -1 :
                 rend en +12 les voies reglables (bit n : voie n).
                 Sound Blaster 16 : registres 30h a 3Ah (5 bits, pas de
                 2 dB) et interrupteurs de sortie 3Ch (CD, ligne,
                 micro) ; Sound Blaster Pro : 22h, 04h, 26h, 28h, 2Eh
                 (4 bits), 0Ah (micro, 2 bits) ; Sound Blaster 1.x/2.0 :
                 pas de melangeur (etat 3)

  Detection : remise a zero du DSP (port base + 6) aux adresses 220h,
  240h, 260h, 280h (ou celle de BLASTER), version du DSP (commande E1h) :
    1.x et 2.0x : Sound Blaster, 8 bits mono (4 000 a 22 050 Hz, 44 100 Hz
                  en grande vitesse a partir du DSP 2.01) ;
    3.x : Sound Blaster Pro, 8 bits, stereo jusqu'a 22 050 Hz (melangeur,
          registre 0Eh) ;
    4.x : Sound Blaster 16 (et AWE32/64), 8 ou 16 bits, mono ou stereo,
          5 000 a 44 100 Hz (commandes 41h/42h, B6h/C6h/BEh/CEh).
  Le DMA 8 bits utilise le canal D (defaut 1), le DMA 16 bits le canal H
  (defaut 5) du controleur 8237, en mode auto-initialise sur un tampon de
  64 Ko du tas du noyau (memoire basse : sous 16 Mo, sans traverser de
  frontiere de 64 Ko). La position est lue dans le compteur du 8237 : le
  pilote n'a pas besoin de l'interruption de la carte.

  Remise a zero tolerante : un DSP emule (VirtualBox, QEMU) peut repondre
  AAh plus tard qu'une vraie carte ; le pilote l'attend jusqu'a 60 ms et
  refait la remise a zero 3 fois. En cas d'echec, DETECTER rend en +16 la
  raison (DSP muet et octets lus, tas du noyau plein...), que MDM.DLL
  transmet au Gestionnaire de peripheriques. }

Const
  RING = 65536;
  SbPorts : Array[0..3] Of LongInt = ($220, $240, $260, $280);
  { registres de page du 8237, canaux 0 a 7 }
  PageP : Array[0..7] Of LongInt = ($87, $83, $81, $82, $8F, $8B, $89, $8A);

Var
  Base, DmaLo, DmaHi, Irq, DspMaj, DspMin : LongInt;
  Found : LongInt;
  InSrc : LongInt;                     { source de l'enregistrement : -1 celle de la carte, 0 micro, 1 ligne }
  RingMem, RingAddr : LongInt;
  CurDir, CurBits, CurChans, CurRate, CurDma, Running : LongInt;
  NameBuf : Array[0..199] Of Byte;     { nom de la carte, ou raison d'un echec }
  LastSt, LastDt : LongInt;            { derniers octets lus en base + Eh et + Ah }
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

{ courte attente (lecture d'un port sans effet : environ 1 us) }
Procedure IoDelay(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Dummy0 := InB($80);
End;

Procedure PutName(S : String);
Var K : LongInt;
Begin
  If Length(S) > 199 Then S := Copy(S, 1, 199);
  For K := 1 To Length(S) Do NameBuf[K - 1] := Ord(S[K]);
  NameBuf[Length(S)] := 0;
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

{ ==================================================================== }
{ DSP                                                                   }
{ ==================================================================== }

{ AAh lu au port de donnees (base + Ah) pendant que base + Eh annonce
  des donnees (bit 7) ; quelques octets restes d'avant sont sautes }
Function DspAck(B : LongInt) : Boolean;
Var N : LongInt;
Begin
  DspAck := False;
  N := 0;
  LastSt := InB(B + $E);
  While ((LastSt And $80) <> 0) And (N < 16) Do
  Begin
    LastDt := InB(B + $A);
    If LastDt = $AA Then
    Begin
      DspAck := True;
      Exit;
    End;
    Inc(N);
    LastSt := InB(B + $E);
  End;
End;

{ Remise a zero du DSP : 1 puis 0 sur base + 6 ; le DSP repond AAh en
  100 us sur une vraie carte. Un DSP emule (VirtualBox, QEMU) peut
  repondre plus tard, quand chaque acces a un port coute une sortie de la
  machine virtuelle : on attend d'abord par lectures du port, puis par
  pauses de 5 ms (60 ms en tout), et on refait la remise a zero 3 fois.
  Un port sans carte rend FFh partout : abandon tout de suite. }
Function DspReset(B : LongInt) : Boolean;
Var K, T : LongInt;
Begin
  DspReset := False;
  LastSt := -1; LastDt := -1;
  For T := 1 To 3 Do
  Begin
    OutB(B + 6, 1);
    IoDelay(10);
    OutB(B + 6, 0);
    K := 0;
    While K < 20000 Do
    Begin
      Inc(K);
      If (InB(B + $E) And $80) <> 0 Then
      Begin
        If DspAck(B) Then
        Begin
          DspReset := True;
          Exit;
        End;
        { FFh au port d'etat et au port de donnees : aucune carte ici }
        If (LastSt = $FF) And (LastDt = $FF) Then Exit;
        K := 20000;
      End;
    End;
    For K := 1 To 12 Do
    Begin
      Dummy0 := DosSleep(5);
      If DspAck(B) Then
      Begin
        DspReset := True;
        Exit;
      End;
    End;
  End;
End;

Function Hx2(V : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Begin
  If V < 0 Then Hx2 := '--' Else Hx2 := Dg[((V Shr 4) And 15) + 1] + Dg[(V And 15) + 1];
End;

Function Hx3(V : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Begin
  Hx3 := Dg[((V Shr 8) And 15) + 1] + Hx2(V And 255);
End;

Procedure DspWrite(V : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While ((InB(Base + $C) And $80) <> 0) And (K < 100000) Do Inc(K);
  OutB(Base + $C, V);
End;

Function DspRead : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While ((InB(Base + $E) And $80) = 0) And (K < 100000) Do Inc(K);
  DspRead := InB(Base + $A);
End;

Procedure MixW(R, V : LongInt);
Begin
  OutB(Base + 4, R);
  OutB(Base + 5, V);
End;

Function MixR(R : LongInt) : LongInt;
Begin
  OutB(Base + 4, R);
  MixR := InB(Base + 5);
End;

{ ==================================================================== }
{ Controleur DMA 8237                                                   }
{ ==================================================================== }

{ canal C, adresse physique A, Len octets, Mode (58h lecture de la memoire,
  54h ecriture, auto-initialise) }
Procedure DmaSetup(C, A, Len, Mode : LongInt);
Var Ad, Cnt : LongInt;
Begin
  If C < 4 Then
  Begin
    OutB($0A, $04 Or C);                      { masquer }
    OutB($0C, 0);                             { bascule }
    OutB($0B, Mode Or C);
    OutB(C * 2, A And $FF);
    OutB(C * 2, (A Shr 8) And $FF);
    OutB(PageP[C], (A Shr 16) And $FF);
    Cnt := Len - 1;
    OutB(C * 2 + 1, Cnt And $FF);
    OutB(C * 2 + 1, (Cnt Shr 8) And $FF);
    OutB($0A, C);                             { demasquer }
  End
  Else
  Begin
    OutB($D4, $04 Or (C - 4));
    OutB($D8, 0);
    OutB($D6, Mode Or (C - 4));
    Ad := A Shr 1;
    OutB($C0 + (C - 4) * 4, Ad And $FF);
    OutB($C0 + (C - 4) * 4, (Ad Shr 8) And $FF);
    OutB(PageP[C], (A Shr 16) And $FE);
    Cnt := Len Div 2 - 1;
    OutB($C2 + (C - 4) * 4, Cnt And $FF);
    OutB($C2 + (C - 4) * 4, (Cnt Shr 8) And $FF);
    OutB($D4, C - 4);
  End;
End;

Procedure DmaMask(C : LongInt);
Begin
  If C < 4 Then OutB($0A, $04 Or C) Else OutB($D4, $04 Or (C - 4));
End;

{ octets restant a transferer dans le cycle courant }
Function DmaLeft(C : LongInt) : LongInt;
Var Lo, Hi, Lo2, Hi2, P : LongInt;
Begin
  If C < 4 Then P := C * 2 + 1 Else P := $C2 + (C - 4) * 4;
  Repeat
    If C < 4 Then OutB($0C, 0) Else OutB($D8, 0);
    Lo := InB(P); Hi := InB(P);
    If C < 4 Then OutB($0C, 0) Else OutB($D8, 0);
    Lo2 := InB(P); Hi2 := InB(P);
  Until (Hi = Hi2) And (Abs(Lo - Lo2) < 16);
  P := ((Hi Shl 8) Or Lo) + 1;
  If P > 65536 Then P := 0;
  If C >= 4 Then P := P * 2;
  DmaLeft := P And $1FFFF;
End;

{ ==================================================================== }
{ Requetes                                                              }
{ ==================================================================== }

Procedure ParseBlaster(PS : LongInt);
Var S : String; K, V : LongInt; C : Char;
Begin
  If PS = 0 Then Exit;
  S := '';
  K := 0;
  While (K < 200) And (RdL(PS + K) And 255 <> 0) Do
  Begin
    S := S + Chr(RdL(PS + K) And 255);
    Inc(K);
  End;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := UpCase(S[K]);
    Inc(K);
    V := 0;
    If C = 'A' Then
    Begin
      While (K <= Length(S)) And (UpCase(S[K]) In ['0'..'9', 'A'..'F']) Do
      Begin
        If S[K] <= '9' Then V := V * 16 + Ord(S[K]) - 48 Else V := V * 16 + Ord(UpCase(S[K])) - 55;
        Inc(K);
      End;
      Base := V;
    End
    Else If C In ['I', 'D', 'H'] Then
    Begin
      While (K <= Length(S)) And (S[K] In ['0'..'9']) Do
      Begin
        V := V * 10 + Ord(S[K]) - 48;
        Inc(K);
      End;
      If C = 'I' Then Irq := V Else If C = 'D' Then DmaLo := V Else DmaHi := V;
    End;
  End;
End;

Function SbDetect(PS : LongInt) : Boolean;
Var K, B0, St0, Dt0 : LongInt;
Begin
  SbDetect := False;
  Base := 0; DmaLo := 1; DmaHi := 5; Irq := 5;
  ParseBlaster(PS);
  B0 := Base; St0 := -1; Dt0 := -1;
  If (Base <> 0) And Not DspReset(Base) Then
  Begin
    St0 := LastSt; Dt0 := LastDt;
    Base := 0;
  End;
  If Base = 0 Then
    For K := 0 To 3 Do
      If (Base = 0) And (SbPorts[K] <> B0) Then
      Begin
        If DspReset(SbPorts[K]) Then Base := SbPorts[K]
        Else If (K = 0) And (B0 = 0) Then
        Begin
          St0 := LastSt; Dt0 := LastDt;
        End;
      End;
  If Base = 0 Then
  Begin
    { raison rendue a MDM.DLL (Gestionnaire de peripheriques) }
    If B0 = 0 Then B0 := $220;
    PutName('DSP muet aux ports 220h-280h (' + Hx3(B0 + $E) + 'h=' + Hx2(St0) + ', ' + Hx3(B0 + $A) + 'h=' +
            Hx2(Dt0) + ')');
    Exit;
  End;
  DspWrite($E1);
  DspMaj := DspRead; DspMin := DspRead;
  { tampon circulaire : 64 Ko alignes sur 64 Ko, dans le tas du noyau }
  If RingMem = 0 Then RingMem := HeapAlloc(2, 8, 2 * RING);
  If RingMem = 0 Then
  Begin
    PutName('DSP ' + Hx3(Base) + 'h : tas du noyau plein (tampon DMA de 128 Ko)');
    Exit;
  End;
  RingAddr := (RingMem + RING - 1) And Not (RING - 1);
  If RingAddr + RING > $1000000 Then
  Begin
    PutName('DSP ' + Hx3(Base) + 'h : tampon DMA au-dela de 16 Mo');
    Exit;
  End;
  If DspMaj >= 4 Then PutName('Sound Blaster 16')
  Else If DspMaj = 3 Then PutName('Sound Blaster Pro')
  Else If (DspMaj = 2) And (DspMin > 0) Then PutName('Sound Blaster 2.0')
  Else PutName('Sound Blaster');
  { melangeur : volume maximal, haut-parleur }
  If DspMaj >= 4 Then
  Begin
    MixW($30, $F8); MixW($31, $F8); MixW($32, $F8); MixW($33, $F8);
  End
  Else If DspMaj = 3 Then
  Begin
    MixW($22, $FF); MixW($04, $FF);
  End;
  Found := 1;
  SbDetect := True;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

{ format de la carte le plus proche de celui demande }
Procedure OpenFmt(P : LongInt);
Var Dir, Rate, Bits, Ch : LongInt;
Begin
  Dir := RdL(P + 8); Rate := RdL(P + 12); Bits := RdL(P + 16); Ch := RdL(P + 20);
  If (Bits <> 8) And (Bits <> 16) Then Bits := 16;
  If (Ch <> 1) And (Ch <> 2) Then Ch := 1;
  If DspMaj >= 4 Then Rate := Clamp(Rate, 5000, 44100)
  Else
  Begin
    Bits := 8;
    If DspMaj = 3 Then
    Begin
      If Ch = 2 Then Rate := Clamp(Rate, 4000, 22050) Else Rate := Clamp(Rate, 4000, 44100);
    End
    Else
    Begin
      Ch := 1;
      If (DspMaj = 2) And (DspMin > 0) Then Rate := Clamp(Rate, 4000, 44100) Else Rate := Clamp(Rate, 4000, 22050);
    End;
    { enregistrement : 8 bits mono avant le Sound Blaster 16 }
    If (Dir = 1) And (DspMaj < 4) Then
    Begin
      Ch := 1; Rate := Clamp(Rate, 4000, 22050);
    End;
  End;
  CurDir := Dir; CurRate := Rate; CurBits := Bits; CurChans := Ch;
  WrL(P + 24, Rate); WrL(P + 28, Bits); WrL(P + 32, Ch);
  WrL(P + 36, RingAddr); WrL(P + 40, RING);
End;

Procedure StartIo;
Var Half, Tc, Cmd, Mode : LongInt;
Begin
  If CurBits = 16 Then CurDma := DmaHi Else CurDma := DmaLo;
  If CurDir = 0 Then DmaSetup(CurDma, RingAddr, RING, $58) Else DmaSetup(CurDma, RingAddr, RING, $54);
  If DspMaj >= 4 Then
  Begin
    { Sound Blaster 16 : frequence, puis transfert auto-initialise }
    If CurDir = 0 Then DspWrite($41) Else DspWrite($42);
    DspWrite((CurRate Shr 8) And 255);
    DspWrite(CurRate And 255);
    If CurBits = 16 Then
    Begin
      If CurDir = 0 Then Cmd := $B6 Else Cmd := $BE;
      Mode := $10;                                   { signe }
      Half := RING Div 4;                            { demi-tampon en mots }
    End
    Else
    Begin
      If CurDir = 0 Then Cmd := $C6 Else Cmd := $CE;
      Mode := $00;                                   { non signe }
      Half := RING Div 2;
    End;
    If CurChans = 2 Then Mode := Mode Or $20;
    DspWrite(Cmd);
    DspWrite(Mode);
    DspWrite((Half - 1) And 255);
    DspWrite(((Half - 1) Shr 8) And 255);
  End
  Else
  Begin
    { DSP 2.x et 3.x : constante de temps, taille du bloc, 8 bits }
    If CurDir = 0 Then DspWrite($D1);                { haut-parleur }
    If DspMaj = 3 Then
    Begin
      If CurChans = 2 Then MixW($0E, MixR($0E) Or 2) Else MixW($0E, MixR($0E) And Not 2);
    End;
    Tc := 65536 - (256000000 Div (CurRate * CurChans));
    DspWrite($40);
    DspWrite((Tc Shr 8) And 255);
    Half := RING Div 2;
    DspWrite($48);
    DspWrite((Half - 1) And 255);
    DspWrite(((Half - 1) Shr 8) And 255);
    If (CurRate * CurChans > 22050) And (DspMaj >= 2) Then
    Begin
      If CurDir = 0 Then DspWrite($90) Else DspWrite($98);   { grande vitesse }
    End
    Else
    Begin
      If CurDir = 0 Then DspWrite($1C) Else DspWrite($2C);
    End;
  End;
  Running := 1;
End;

Procedure StopIo;
Begin
  If Running = 0 Then Exit;
  If DspMaj >= 4 Then
  Begin
    If CurBits = 16 Then
    Begin
      DspWrite($D5); DspWrite($D9);
    End
    Else
    Begin
      DspWrite($D0); DspWrite($DA);
    End;
  End
  Else
  Begin
    { arret d'un transfert (grande vitesse : remise a zero du DSP) }
    DspWrite($D0);
    Dummy0 := Ord(DspReset(Base));
    If CurDir = 0 Then DspWrite($D3);
  End;
  DmaMask(CurDma);
  { accuser une interruption eventuellement en attente }
  Dummy0 := InB(Base + $E);
  If DspMaj >= 4 Then Dummy0 := InB(Base + $F);
  Running := 0;
End;

Procedure SetVolume(V : LongInt);
Var X : LongInt;
Begin
  V := Clamp(V, 0, 100);
  If DspMaj >= 4 Then
  Begin
    X := (V * 31) Div 100;
    MixW($30, X Shl 3); MixW($31, X Shl 3);
  End
  Else If DspMaj = 3 Then
  Begin
    X := (V * 15) Div 100;
    MixW($22, (X Shl 4) Or X);
  End;
End;

{ source de l'enregistrement (0 micro, 1 entree ligne) dans le melangeur ;
  faux si la carte ne sait pas la choisir }
Function SetInput(S : LongInt) : Boolean;
Begin
  SetInput := True;
  If DspMaj >= 4 Then
  Begin
    { Sound Blaster 16 : interrupteurs d'entree G (3Dh) et D (3Eh) : bit 0
      micro, bits 4 et 3 ligne G et D ; niveaux du micro (3Ah) et de la
      ligne (38h, 39h) ; le micro n'est pas envoye a la sortie (3Ch) }
    If S = 0 Then
    Begin
      MixW($3D, $01); MixW($3E, $01);
      MixW($3A, $C0);
      MixW($3C, MixR($3C) And Not 1);
    End
    Else
    Begin
      MixW($3D, $10); MixW($3E, $08);
      MixW($38, $C0); MixW($39, $C0);
    End;
  End
  Else If DspMaj = 3 Then
  Begin
    { Sound Blaster Pro : registre 0Ch, bits 2-1 (00 micro, 11 ligne) }
    If S = 0 Then MixW($0C, MixR($0C) And Not 6) Else MixW($0C, MixR($0C) Or 6);
  End
  Else SetInput := S = 0;
End;

{ melangeur (commande 9) : niveau 0 a 100 -> N + 1 crans }
Function Lvl(V, N : LongInt) : LongInt;
Begin
  V := Clamp(V, 0, 100);
  Lvl := (V * N + 50) Div 100;
End;

{ commande 9 : voie, gauche, droite, coupe ; faux si la carte n'a pas
  de melangeur ou pas cette voie }
Function SetMix(Voie, L, R, Mute : LongInt) : Boolean;
Var Ra, Sw : LongInt;
Begin
  SetMix := False;
  If (Voie < 0) Or (Voie > 5) Then Exit;
  If Mute <> 0 Then
  Begin
    L := 0; R := 0;
  End;
  If DspMaj >= 4 Then
  Begin
    { Sound Blaster 16 : paires G/D 30h (general), 32h (voix), 34h (MIDI),
      36h (CD), 38h (ligne) ; 3Ah : micro (mono) ; bits 7-3 }
    If Voie = 5 Then MixW($3A, Lvl((L + R) Div 2, 31) Shl 3)
    Else
    Begin
      Ra := $30 + Voie * 2;
      MixW(Ra, Lvl(L, 31) Shl 3); MixW(Ra + 1, Lvl(R, 31) Shl 3);
    End;
    { interrupteurs de sortie (3Ch) : 0 micro, 1-2 CD D/G, 3-4 ligne D/G }
    If Voie >= 3 Then
    Begin
      Sw := MixR($3C);
      Case Voie Of
        3 : If (L > 0) Or (R > 0) Then Sw := Sw Or 6 Else Sw := Sw And Not 6;
        4 : If (L > 0) Or (R > 0) Then Sw := Sw Or $18 Else Sw := Sw And Not $18;
        5 : If (L > 0) Or (R > 0) Then Sw := Sw Or 1 Else Sw := Sw And Not 1;
      End;
      MixW($3C, Sw);
    End;
    SetMix := True;
  End
  Else If DspMaj = 3 Then
  Begin
    { Sound Blaster Pro : G dans les bits 7-4, D dans les bits 3-0 }
    Case Voie Of
      0 : Ra := $22;
      1 : Ra := $04;
      2 : Ra := $26;
      3 : Ra := $28;
      4 : Ra := $2E;
    Else
      Ra := $0A;
    End;
    If Voie = 5 Then MixW($0A, Lvl((L + R) Div 2, 3) Shl 1)
    Else MixW(Ra, (Lvl(L, 15) Shl 4) Or Lvl(R, 15));
    SetMix := True;
  End;
End;

Function AudioStrategy(P : LongInt) : LongInt;
Var Cmd, Left : LongInt; Ok : Boolean;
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
        Ok := SbDetect(RdL(P + 8));
        If Ok Then WrL(P + 12, 3);             { lecture et enregistrement }
        { +16 : nom de la carte, ou raison de l'echec }
        WrL(P + 16, LongInt(@NameBuf));
        If Not Ok Then WrL(P + 4, 20);
      End;
    2 :
      Begin
        StopIo;
        OpenFmt(P);
        If (CurDir = 1) And (InSrc >= 0) Then Ok := SetInput(InSrc);
      End;
    3 : StartIo;
    4 :
      Begin
        If Running <> 0 Then
        Begin
          Left := DmaLeft(CurDma);
          WrL(P + 8, (RING - Left) Mod RING);
        End
        Else WrL(P + 8, 0);
      End;
    5, 7 : StopIo;
    6 : SetVolume(RdL(P + 8));
    8 :
      If ((RdL(P + 8) = 0) Or (RdL(P + 8) = 1)) And SetInput(RdL(P + 8)) Then InSrc := RdL(P + 8)
      Else WrL(P + 4, 3);
    9 :
      If RdL(P + 8) = -1 Then
      Begin
        If DspMaj >= 3 Then WrL(P + 12, $3F) Else WrL(P + 12, 0);
      End
      Else If Not SetMix(RdL(P + 8), RdL(P + 12), RdL(P + 16), RdL(P + 20)) Then WrL(P + 4, 3);
  Else
    WrL(P + 4, 3);
  End;
  AudioStrategy := RdL(P + 4);
End;

Exports
  AudioStrategy Index 1 Name 'AUDIOSTRATEGY';

BEGIN
  Found := 0; RingMem := 0; Running := 0; Base := 0; InSrc := -1;
  PutName('Sound Blaster');
END.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote reseau ENA.DLL de OS/2-0 : Amazon Elastic Network
                Adapter (instances Nitro d'AWS EC2 : t3, m5, c5...).
}

{$IFDEF OS2PC}
Library ENA;

{$IMAGEBASE $00800000}
{$ELSE}
Program EnaSim;
{$ENDIF}
{$R-,S-,I-}

{ Compilation : OS2PC ENA.PAS   (produit ENA.DLL)
  Essais sous Linux : fpc -Mtp ENA.PAS (programme EnaSim : le meme pilote
  devant un simulateur de la carte ENA, voir la fin du fichier).

  Pilote de la carte reseau des instances Nitro d'Amazon EC2 (PCI
  1D0F:EC20, EC21, 0EC2, 1EC2), ecrit d'apres la description publique de
  l'interface ENA (registres, files d'administration, descripteurs). Pour la
  pile TCP/IP (TCPIP32.DLL) : point d'entree unique NETREQUEST (ordinal 1),
  comme E1000.DLL et PCNET.DLL :
    +0 commande, +4 etat rendu (0 bon)
    1 DETECTER  : rend +8 adresse de l'adresse MAC (6 octets), +12 nom
                  de la carte (ASCIIZ), +16 lien (1 actif)
    2 ENVOYER   : +8 adresse de la trame Ethernet, +12 longueur
    3 RECEVOIR  : +8 tampon, +12 taille ; rend +16 longueur (0 : rien)
    4 LIEN      : rend +8 (1 actif)
    5 DESCRIPTION : +8 tampon, +12 taille (gestionnaire de peripheriques)
    6 ARRETER

  La carte :
    - registres dans la BAR0 (memoire) ; lecture des registres par la carte
      elle-meme quand le bit 0 de la revision PCI est mis ("readless" :
      la demande est ecrite dans MMIO_REG_READ et la carte ecrit la valeur
      en memoire, a l'adresse donnee dans MMIO_RESP_LO/HI) ;
    - remise a zero (DEV_CTL, DEV_STS), puis file d'administration : AQ
      (32 commandes de 64 octets), ACQ (32 reponses), AENQ (16 evenements :
      changement de lien, alerte, maintien en vie), par interrogation
      (interruption d'administration masquee) ;
    - GET_FEATURE attributs de la carte (adresse MAC, MTU maximal),
      SET_FEATURE evenements AENQ et MTU 1500 ;
    - CREATE_CQ puis CREATE_SQ pour l'emission et la reception, en memoire
      de l'ordinateur (placement "host", sans LLQ : repli prevu par la
      carte) ; files de completion sans interruption (sinon, mode
      interruption demande et jamais demasque) ;
    - emission : un descripteur par trame (premier, dernier, completion
      demandee), sonnette de la file ; reception : tampons de 2 Ko,
      completions lues par leur bit de phase, tampon rendu a la file.
  Sans interruption : la pile interroge les files (comme pour E1000). }

Const
  AQD = 32; AENQD = 16; TXD = 32; RXD = 32; BUFSZ = 2048;
  { registres }
  R_VERSION = $00; R_CTRL_VERSION = $04; R_CAPS = $08;
  R_AQ_BASE_LO = $10; R_AQ_BASE_HI = $14; R_AQ_CAPS = $18;
  R_ACQ_BASE_LO = $20; R_ACQ_BASE_HI = $24; R_ACQ_CAPS = $28; R_AQ_DB = $2C;
  R_AENQ_CAPS = $34; R_AENQ_BASE_LO = $38; R_AENQ_BASE_HI = $3C; R_AENQ_HEAD_DB = $40;
  R_INTR_MASK = $4C; R_DEV_CTL = $54; R_DEV_STS = $58;
  R_MMIO_REG_READ = $5C; R_MMIO_RESP_LO = $60; R_MMIO_RESP_HI = $64;
  { commandes d'administration }
  OP_CREATE_SQ = 1; OP_DESTROY_SQ = 2; OP_CREATE_CQ = 3; OP_DESTROY_CQ = 4; OP_GET_FEATURE = 8;
  OP_SET_FEATURE = 9;
  F_DEVICE_ATTR = 1; F_MTU = 14; F_AENQ = 26;
  NIds = 4;
  Ids : Array[0..NIds - 1] Of LongInt = ($EC201D0F, $EC211D0F, $0EC21D0F, $1EC21D0F);

Var
  Mmio, PciAddr, Irq, Found, DevId, PciRev : LongInt;
  Readless : Boolean;
  MemBlk, Base, Aq, Acq, Aenq, Resp, TxSq, TxCq, RxSq, RxCq, TxBuf, RxBuf : LongInt;
  AqTail, AqPhase, AcqHead, AcqPhase, AenqHead, AenqPhase, ReadSeq : LongInt;
  TxCqIdx, TxSqIdx, RxCqIdx, RxSqIdx : LongInt;
  TxDb, RxDb, TxCqDb, RxCqDb : LongInt;
  TxTail, TxPhase, TxCqHead, TxCqPhase, TxBusy : LongInt;
  RxTail, RxPhase, RxCqHead, RxCqPhase : LongInt;
  RxSkip : Boolean;
  Link, MaxMtu, DevVer, CtlVer, Features, LastErr : LongInt;
  Mac : Array[0..7] Of Byte;
  NameBuf : Array[0..63] Of Byte;
  ErrBuf : Array[0..127] Of Byte;
  Cmd, Rsp : Array[0..15] Of LongInt;
  CmdA, RspA, MacA, NameA, ErrA : LongInt;   { adresses (memoire des essais) }
  RxCount, TxCount, RxDrop : LongInt;
  Dummy0 : LongInt;

{$IFDEF OS2PC}
Function HeapAlloc(Heap, Flags, Size : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

{ ==================================================================== }
{ Acces a la memoire et aux ports                                       }
{ ==================================================================== }

{$IFDEF OS2PC}
Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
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

Function RdB(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Procedure MoveMem(S, D, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,S
    mov edi,D
    mov ecx,N
    cld
    rep movsb
    pop edi
    pop esi
  end;
End;

Function Reg(R : LongInt) : LongInt;
Begin
  Reg := RdL(Mmio + R);
End;

Procedure SetReg(R, V : LongInt);
Begin
  WrL(Mmio + R, V);
End;

Procedure Pause;
Begin
  Dummy0 := InL($80);
End;

{$ELSE}
{ --- version d'essai : memoire "physique" dans un tableau, carte simulee --- }
Const
  ArenaBase = $00100000; ArenaSize = 1048576;
Var
  Arena : Array[0..ArenaSize - 1] Of Byte;
  ArenaTop : LongInt;

Procedure SimFault(S : String); Forward;
Function SimRead(R : LongInt) : LongInt; Forward;
Procedure SimWrite(R, V : LongInt); Forward;
Procedure SimTick; Forward;

Function Ix(A, N : LongInt) : LongInt;
Begin
  If (A < ArenaBase) Or (A + N > ArenaBase + ArenaSize) Then
  Begin
    SimFault('acces hors memoire : ' + HexStr(A, 8));
    Ix := 0;
  End
  Else Ix := A - ArenaBase;
End;

Function RdL(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  Move(Arena[Ix(A, 4)], V, 4);
  RdL := V;
End;

Procedure WrL(A, V : LongInt);
Begin
  Move(V, Arena[Ix(A, 4)], 4);
End;

Function RdB(A : LongInt) : LongInt;
Begin
  RdB := Arena[Ix(A, 1)];
End;

Procedure WrB(A, V : LongInt);
Begin
  Arena[Ix(A, 1)] := V And 255;
End;

Procedure MoveMem(S, D, N : LongInt);
Begin
  If N <= 0 Then Exit;
  Move(Arena[Ix(S, N)], Arena[Ix(D, N)], N);
End;

Function HeapAlloc(Heap, Flags, Size : LongInt) : LongInt;
Begin
  If ArenaTop + Size > ArenaBase + ArenaSize Then HeapAlloc := 0
  Else
  Begin
    HeapAlloc := ArenaTop + 16;           { comme un tas : pas aligne sur une page }
    ArenaTop := ArenaTop + Size + 64;
  End;
End;

Function Reg(R : LongInt) : LongInt;
Begin
  Reg := SimRead(R);
End;

Procedure SetReg(R, V : LongInt);
Begin
  SimWrite(R, V);
End;

Procedure Pause;
Begin
  SimTick;
End;
{$ENDIF}

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V); WrB(A + 1, V Shr 8);
End;

Procedure FillMem(A, N, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, V);
End;

Procedure PutStr(A : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max - 1 Then S := Copy(S, 1, Max - 1);
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function HexN(V, N : LongInt) : String;
Var S : String; K, D : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do
  Begin
    D := (V Shr (K * 4)) And 15;
    If D < 10 Then S := S + Chr(48 + D) Else S := S + Chr(55 + D);
  End;
  HexN := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Procedure Fail(S : String);
Begin
  PutStr(ErrA, S, 128);
End;

{ ==================================================================== }
{ Bus PCI                                                               }
{ ==================================================================== }

{$IFDEF OS2PC}
Function PciRead(A, R : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (R And $FC));
  PciRead := InL($CFC);
End;

Procedure PciWrite(A, R, V : LongInt);
Begin
  OutL($CF8, A Or (R And $FC));
  OutL($CFC, V);
End;

Function FindCard : Boolean;
Var Bus, Dev, Fn, A, Id, K, B0, B1 : LongInt;
Begin
  FindCard := False;
  PciAddr := 0;
  For Bus := 0 To 15 Do
    For Dev := 0 To 31 Do
      For Fn := 0 To 7 Do
        If PciAddr = 0 Then
        Begin
          A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8);
          Id := PciRead(A, 0);
          If Id <> -1 Then
            For K := 0 To NIds - 1 Do
              If Id = Ids[K] Then
              Begin
                PciAddr := A;
                DevId := (Id Shr 16) And $FFFF;
              End;
        End;
  If PciAddr = 0 Then Exit;
  PciRev := PciRead(PciAddr, 8) And 255;
  Irq := PciRead(PciAddr, $3C) And 255;
  B0 := PciRead(PciAddr, $10);
  B1 := 0;
  If (B0 And 6) = 4 Then B1 := PciRead(PciAddr, $14);
  If (B0 And 1) <> 0 Then
  Begin
    Fail('BAR0 de la carte ENA en E/S (memoire attendue)');
    Exit;
  End;
  If B1 <> 0 Then
  Begin
    Fail('registres de la carte ENA au-dessus de 4 Go (BAR0 ' + HexN(B1, 8) + HexN(B0, 8) + 'h)');
    Exit;
  End;
  Mmio := B0 And $FFFFFFF0;
  { memoire et bus maitre }
  PciWrite(PciAddr, 4, PciRead(PciAddr, 4) Or 6);
  FindCard := Mmio <> 0;
End;
{$ELSE}
Var
  SimRev : LongInt;

Function FindCard : Boolean;
Begin
  PciAddr := $80001800; DevId := $EC20; PciRev := SimRev; Irq := 11;
  Mmio := $FEBF0000;
  FindCard := True;
End;
{$ENDIF}

{ ==================================================================== }
{ Registres : lecture directe ou par la carte ("readless")              }
{ ==================================================================== }

Function RegRd(R : LongInt) : LongInt;
Var K, Id : LongInt;
Begin
  If Not Readless Then
  Begin
    RegRd := Reg(R);
    Exit;
  End;
  ReadSeq := (ReadSeq + 1) And $FFFF;
  Id := ReadSeq;
  WrW(Resp, (Id + $DEAD) And $FFFF);
  SetReg(R_MMIO_REG_READ, (R Shl 16) Or Id);
  K := 0;
  While (RdW(Resp) <> Id) And (K < 200000) Do
  Begin
    Pause;
    Inc(K);
  End;
  If (RdW(Resp) <> Id) Or (RdW(Resp + 2) <> R) Then RegRd := -1
  Else RegRd := RdL(Resp + 4);
End;

{ attendre DEV_STS : (valeur And Mask) = Want ; Tmo en unites de 100 ms }
Function WaitSts(Mask, Want, Tmo : LongInt) : Boolean;
Var K, N, V : LongInt;
Begin
  WaitSts := False;
  If Tmo < 1 Then Tmo := 1;
  N := Tmo * 2000;
  For K := 0 To N Do
  Begin
    V := RegRd(R_DEV_STS);
    If (V <> -1) And ((V And Mask) = Want) Then
    Begin
      WaitSts := True;
      Exit;
    End;
    Pause; Pause; Pause; Pause; Pause;
  End;
End;

{ ==================================================================== }
{ File d'administration                                                 }
{ ==================================================================== }

Procedure CmdClear;
Var K : LongInt;
Begin
  For K := 0 To 15 Do Cmd[K] := 0;
End;

Procedure CmdB(O, V : LongInt);
Begin
  WrB(CmdA + O, V);
End;

Procedure CmdW(O, V : LongInt);
Begin
  WrW(CmdA + O, V);
End;

Procedure CmdL(O, V : LongInt);
Begin
  WrL(CmdA + O, V);
End;

Function RspB(O : LongInt) : LongInt;
Begin
  RspB := RdB(RspA + O);
End;

Function RspW(O : LongInt) : LongInt;
Begin
  RspW := RdW(RspA + O);
End;

Function RspL(O : LongInt) : LongInt;
Begin
  RspL := RdL(RspA + O);
End;

{ envoie Cmd (opcode Op), attend la reponse dans Rsp ; rend l'etat de la
  carte (0 : bon), -1 si la carte ne repond pas }
Function AdminCmd(Op : LongInt) : LongInt;
Var Slot, E, K, F : LongInt;
Begin
  AdminCmd := -1;
  Slot := AqTail And (AQD - 1);
  CmdW(0, Slot);
  CmdB(2, Op);
  CmdB(3, AqPhase);
  E := Aq + Slot * 64;
  MoveMem(CmdA, E, 64);
  Inc(AqTail);
  If (AqTail And (AQD - 1)) = 0 Then AqPhase := AqPhase Xor 1;
  SetReg(R_AQ_DB, AqTail And $FFFF);
  { reponse : bit de phase de l'ACQ }
  E := Acq + (AcqHead And (AQD - 1)) * 64;
  K := 0;
  While ((RdB(E + 3) And 1) <> AcqPhase) And (K < 3000000) Do
  Begin
    Pause;
    Inc(K);
  End;
  If (RdB(E + 3) And 1) <> AcqPhase Then
  Begin
    Fail('pas de reponse de la carte ENA (commande ' + IStr(Op) + ')');
    Exit;
  End;
  MoveMem(E, RspA, 64);
  Inc(AcqHead);
  If (AcqHead And (AQD - 1)) = 0 Then AcqPhase := AcqPhase Xor 1;
  F := RspW(0) And $FFF;
  If F <> Slot Then
  Begin
    Fail('reponse ENA pour une autre commande (' + IStr(F) + ' au lieu de ' + IStr(Slot) + ')');
    Exit;
  End;
  AdminCmd := RspB(2);
  If RspB(2) <> 0 Then Fail('commande ENA ' + IStr(Op) + ' refusee : etat ' + IStr(RspB(2)));
End;

Function GetFeature(Id : LongInt) : LongInt;
Begin
  CmdClear;
  CmdB(17, Id);
  GetFeature := AdminCmd(OP_GET_FEATURE);
End;

{ evenements asynchrones : changement de lien ; tete rendue a la carte }
Procedure PollAenq;
Var E, N : LongInt;
Begin
  N := 0;
  E := Aenq + (AenqHead And (AENQD - 1)) * 64;
  While ((RdB(E + 4) And 1) = AenqPhase) And (N < AENQD) Do
  Begin
    If RdW(E) = 0 Then Link := RdL(E + 16) And 1;
    Inc(AenqHead);
    If (AenqHead And (AENQD - 1)) = 0 Then AenqPhase := AenqPhase Xor 1;
    E := Aenq + (AenqHead And (AENQD - 1)) * 64;
    Inc(N);
  End;
  If N > 0 Then SetReg(R_AENQ_HEAD_DB, AenqHead And $FFFF);
End;

{ file de completion (Words : taille d'une entree en mots de 32 bits) }
Function CreateCq(Words, Depth, Ba : LongInt; Var Idx, Db : LongInt) : Boolean;
Var R : LongInt;
Begin
  CreateCq := False;
  CmdClear;
  CmdB(4, 0);                                { sans interruption (interrogation) }
  CmdB(5, Words);
  CmdW(6, Depth);
  CmdL(8, 0);
  CmdL(12, Ba); CmdW(16, 0);
  R := AdminCmd(OP_CREATE_CQ);
  If R > 0 Then
  Begin
    { carte qui exige le mode interruption : il reste masque }
    CmdClear;
    CmdB(4, $20); CmdB(5, Words); CmdW(6, Depth); CmdL(8, 0); CmdL(12, Ba);
    R := AdminCmd(OP_CREATE_CQ);
  End;
  If R <> 0 Then Exit;
  Idx := RspW(8);
  Db := RspL(16);
  CreateCq := True;
End;

{ file de soumission : Dir 1 emission, 2 reception }
Function CreateSq(Dir, CqIdx, Depth, Ba : LongInt; Var Idx, Db : LongInt) : Boolean;
Begin
  CreateSq := False;
  CmdClear;
  CmdB(4, Dir Shl 5);
  CmdB(6, 1);                                { descripteurs en memoire de l'ordinateur ; completion par descripteur }
  CmdB(7, 1);                                { memoire contigue }
  CmdW(8, CqIdx);
  CmdW(10, Depth);
  CmdL(12, Ba); CmdW(16, 0);
  If AdminCmd(OP_CREATE_SQ) <> 0 Then Exit;
  Idx := RspW(8);
  Db := RspL(12);
  If Db = 0 Then
  Begin
    Fail('file ENA sans sonnette');
    Exit;
  End;
  CreateSq := True;
End;

{ ==================================================================== }
{ Carte                                                                 }
{ ==================================================================== }

Function CardName : String;
Begin
  CardName := 'Amazon Elastic Network Adapter (ENA)';
End;

{ un tampon de reception rendu a la carte (indice Id) }
Procedure RxPost(Id : LongInt);
Var D : LongInt;
Begin
  D := RxSq + (RxTail And (RXD - 1)) * 16;
  WrW(D, BUFSZ);
  WrB(D + 2, 0);
  { phase, premier, dernier, completion demandee, bit 5 a un }
  WrB(D + 3, RxPhase Or $04 Or $08 Or $10 Or $20);
  WrW(D + 4, Id); WrW(D + 6, 0);
  WrL(D + 8, RxBuf + Id * BUFSZ);
  WrW(D + 12, 0); WrW(D + 14, 0);
  Inc(RxTail);
  If (RxTail And (RXD - 1)) = 0 Then RxPhase := RxPhase Xor 1;
End;

Function CardInit : Boolean;
Var K, Caps, Tmo, V : LongInt;
Begin
  CardInit := False;
  If Not FindCard Then
  Begin
    If RdB(ErrA) = 0 Then Fail('carte ENA absente');
    Exit;
  End;
  { memoire : une page par file, puis les tampons (adresses physiques) }
  If MemBlk = 0 Then MemBlk := HeapAlloc(2, 8, 4096 * 10 + (TXD + RXD) * BUFSZ);
  If MemBlk = 0 Then
  Begin
    Fail('memoire insuffisante');
    Exit;
  End;
  Base := (MemBlk + 4095) And Not 4095;
  Aq := Base; Acq := Base + 4096; Aenq := Base + 8192; Resp := Base + 12288;
  TxSq := Base + 16384; TxCq := Base + 20480; RxSq := Base + 24576; RxCq := Base + 28672;
  TxBuf := Base + 36864; RxBuf := TxBuf + TXD * BUFSZ;
  FillMem(Base, 36864, 0);
  { lecture des registres par la carte si la revision PCI l'exige }
  Readless := (PciRev And 1) <> 0;
  ReadSeq := 0;
  SetReg(R_MMIO_RESP_LO, Resp); SetReg(R_MMIO_RESP_HI, 0);
  If Not WaitSts(1, 1, 20) Then
  Begin
    Fail('carte ENA pas prete (DEV_STS ' + HexN(RegRd(R_DEV_STS), 8) + 'h)');
    Exit;
  End;
  Caps := RegRd(R_CAPS);
  Tmo := (Caps And $3E) Shr 1;
  If Tmo = 0 Then Tmo := 20;
  { remise a zero (raison 0 : normale) }
  SetReg(R_DEV_CTL, 1);
  SetReg(R_MMIO_RESP_LO, Resp); SetReg(R_MMIO_RESP_HI, 0);
  If Not WaitSts($08, $08, Tmo) Then
  Begin
    Fail('remise a zero ENA refusee');
    Exit;
  End;
  SetReg(R_DEV_CTL, 0);
  If Not WaitSts($08, 0, Tmo) Then
  Begin
    Fail('remise a zero ENA sans fin');
    Exit;
  End;
  If Not WaitSts(1, 1, 20) Then
  Begin
    Fail('carte ENA pas prete apres la remise a zero');
    Exit;
  End;
  DevVer := RegRd(R_VERSION); CtlVer := RegRd(R_CTRL_VERSION);
  { files d'administration }
  AqTail := 0; AqPhase := 1; AcqHead := 0; AcqPhase := 1; AenqHead := AENQD; AenqPhase := 1;
  SetReg(R_AQ_BASE_LO, Aq); SetReg(R_AQ_BASE_HI, 0);
  SetReg(R_ACQ_BASE_LO, Acq); SetReg(R_ACQ_BASE_HI, 0);
  SetReg(R_AQ_CAPS, AQD Or (64 Shl 16));
  SetReg(R_ACQ_CAPS, AQD Or (64 Shl 16));
  SetReg(R_AENQ_BASE_LO, Aenq); SetReg(R_AENQ_BASE_HI, 0);
  SetReg(R_AENQ_CAPS, AENQD Or (64 Shl 16));
  SetReg(R_INTR_MASK, 1);                    { interruption d'administration masquee }
  { attributs : adresse MAC, MTU maximal }
  If GetFeature(F_DEVICE_ATTR) <> 0 Then Exit;
  Features := RspL(16);
  For K := 0 To 5 Do WrB(MacA + K, RspB(32 + K));
  MaxMtu := RspL(40);
  { evenements : lien, notification, maintien en vie }
  If (Features And (1 Shl F_AENQ)) <> 0 Then
    If GetFeature(F_AENQ) = 0 Then
    Begin
      V := RspL(8) And ((1 Shl 0) Or (1 Shl 3) Or (1 Shl 4));
      CmdClear;
      CmdB(17, F_AENQ);
      CmdL(24, V);
      If AdminCmd(OP_SET_FEATURE) <> 0 Then Exit;
    End;
  SetReg(R_AENQ_HEAD_DB, AENQD);
  { MTU de 1500 : trames Ethernet de 1514 octets au plus }
  If (Features And (1 Shl F_MTU)) <> 0 Then
  Begin
    CmdClear;
    CmdB(17, F_MTU);
    CmdL(20, 1500);
    If AdminCmd(OP_SET_FEATURE) <> 0 Then Exit;
  End;
  { emission : CQ de 8 octets par entree, puis SQ }
  If Not CreateCq(2, TXD, TxCq, TxCqIdx, TxCqDb) Then Exit;
  If Not CreateSq(1, TxCqIdx, TXD, TxSq, TxSqIdx, TxDb) Then Exit;
  { reception : CQ de 16 octets par entree, puis SQ }
  If Not CreateCq(4, RXD, RxCq, RxCqIdx, RxCqDb) Then Exit;
  If Not CreateSq(2, RxCqIdx, RXD, RxSq, RxSqIdx, RxDb) Then Exit;
  TxTail := 0; TxPhase := 1; TxCqHead := 0; TxCqPhase := 1; TxBusy := 0;
  RxTail := 0; RxPhase := 1; RxCqHead := 0; RxCqPhase := 1; RxSkip := False;
  For K := 0 To RXD - 2 Do RxPost(K);
  SetReg(RxDb, RxTail And $FFFF);
  Link := 1;
  PollAenq;
  PutStr(NameA, CardName, 64);
  Found := 1;
  WrB(ErrA, 0);
  CardInit := True;
End;

Function LinkUp : LongInt;
Begin
  PollAenq;
  LinkUp := Link;
End;

{ completions d'emission : descripteurs liberes }
Procedure TxReap;
Var E, N : LongInt;
Begin
  N := 0;
  E := TxCq + (TxCqHead And (TXD - 1)) * 8;
  While ((RdB(E + 3) And 1) = TxCqPhase) And (N < TXD) Do
  Begin
    If TxBusy > 0 Then Dec(TxBusy);
    Inc(TxCqHead);
    If (TxCqHead And (TXD - 1)) = 0 Then TxCqPhase := TxCqPhase Xor 1;
    E := TxCq + (TxCqHead And (TXD - 1)) * 8;
    Inc(N);
  End;
  If (N > 0) And (TxCqDb <> 0) Then SetReg(TxCqDb, TxCqHead And $FFFF);
End;

Function SendFrame(A, N : LongInt) : LongInt;
Var D, K, Id : LongInt;
Begin
  SendFrame := 1;
  If (N <= 0) Or (N > 1514) Then Exit;
  TxReap;
  K := 0;
  While (TxBusy >= TXD - 1) And (K < 200000) Do
  Begin
    Pause;
    TxReap;
    Inc(K);
  End;
  If TxBusy >= TXD - 1 Then Exit;
  Id := TxTail And (TXD - 1);
  MoveMem(A, TxBuf + Id * BUFSZ, N);
  If N < 60 Then
  Begin
    FillMem(TxBuf + Id * BUFSZ + N, 60 - N, 0);
    N := 60;
  End;
  D := TxSq + Id * 16;
  { longueur, Id[15:10], phase, premier, dernier, completion demandee }
  WrL(D, N Or (((Id Shr 10) And $3F) Shl 16) Or (TxPhase Shl 24) Or (1 Shl 26) Or (1 Shl 27) Or (1 Shl 28));
  WrL(D + 4, (Id And $3FF) Shl 22);
  WrL(D + 8, TxBuf + Id * BUFSZ);
  WrL(D + 12, 0);
  Inc(TxTail);
  If (TxTail And (TXD - 1)) = 0 Then TxPhase := TxPhase Xor 1;
  Inc(TxBusy);
  SetReg(TxDb, TxTail And $FFFF);
  Inc(TxCount);
  SendFrame := 0;
End;

Function RecvFrame(A, Max : LongInt) : LongInt;
Var E, St, N, Id, Got : LongInt;
Begin
  RecvFrame := 0;
  PollAenq;
  Got := 0;
  E := RxCq + (RxCqHead And (RXD - 1)) * 16;
  While (Got = 0) And (((RdL(E) Shr 24) And 1) = RxCqPhase) Do
  Begin
    St := RdL(E);
    N := RdW(E + 4);
    Id := RdW(E + 6) And (RXD - 1);
    If RxSkip Then
    Begin
      { suite d'une trame de plusieurs tampons : jetee }
      If (St And (1 Shl 27)) <> 0 Then RxSkip := False;
    End
    Else If ((St And (1 Shl 26)) <> 0) And ((St And (1 Shl 27)) <> 0) And (N > 0) And (N <= BUFSZ) Then
    Begin
      If N > Max Then N := Max;
      MoveMem(RxBuf + Id * BUFSZ, A, N);
      RecvFrame := N;
      Got := 1;
      Inc(RxCount);
    End
    Else
    Begin
      Inc(RxDrop);
      If (St And (1 Shl 27)) = 0 Then RxSkip := True;
    End;
    Inc(RxCqHead);
    If (RxCqHead And (RXD - 1)) = 0 Then RxCqPhase := RxCqPhase Xor 1;
    RxPost(Id);
    SetReg(RxDb, RxTail And $FFFF);
    If RxCqDb <> 0 Then SetReg(RxCqDb, RxCqHead And $FFFF);
    E := RxCq + (RxCqHead And (RXD - 1)) * 16;
  End;
End;

Function GetZ(A : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (RdB(A + Length(S)) <> 0) And (Length(S) < 200) Do S := S + Chr(RdB(A + Length(S)));
  GetZ := S;
End;

Function NetRequest(P : LongInt) : LongInt;
Var C : LongInt; Ok : Boolean;
Begin
  C := RdL(P);
  WrL(P + 4, 0);
  If (C <> 1) And (C <> 5) And (Found = 0) Then
  Begin
    WrL(P + 4, 19);
    NetRequest := 19;
    Exit;
  End;
  Case C Of
    1 :
      Begin
        Ok := (Found <> 0) Or CardInit;
        If Ok Then
        Begin
          WrL(P + 8, MacA); WrL(P + 12, NameA); WrL(P + 16, LinkUp);
        End
        Else WrL(P + 4, 20);
      End;
    2 : WrL(P + 4, SendFrame(RdL(P + 8), RdL(P + 12)));
    3 : WrL(P + 16, RecvFrame(RdL(P + 8), RdL(P + 12)));
    4 : WrL(P + 8, LinkUp);
    5 :
      If Found <> 0 Then
        PutStr(RdL(P + 8), CardName + ' (PCI 1D0F:' + HexN(DevId, 4) + ', revision ' + IStr(PciRev) + '), memoire ' +
               HexN(Mmio, 8) + 'h, version ' + HexN(DevVer, 8) + 'h, MAC ' + HexN(RdB(MacA), 2) + ':' + HexN(RdB(MacA + 1), 2) +
               ':' + HexN(RdB(MacA + 2), 2) + ':' + HexN(RdB(MacA + 3), 2) + ':' + HexN(RdB(MacA + 4), 2) + ':' +
               HexN(RdB(MacA + 5), 2) +
               ', MTU max ' + IStr(MaxMtu) + ', trames recues ' + IStr(RxCount) + ', envoyees ' + IStr(TxCount) +
               ', jetees ' + IStr(RxDrop), RdL(P + 12))
      Else If RdB(ErrA) <> 0 Then PutStr(RdL(P + 8), 'Carte ENA : ' + GetZ(ErrA), RdL(P + 12))
      Else PutStr(RdL(P + 8), 'Carte ENA (Amazon EC2 Nitro) absente', RdL(P + 12));
    6 :
      Begin
        SetReg(R_DEV_CTL, 1);
        Found := 0;
      End;
  Else
    WrL(P + 4, 3);
  End;
  NetRequest := RdL(P + 4);
End;

{$IFDEF OS2PC}
Exports
  NetRequest Index 1 Name 'NETREQUEST';

BEGIN
  CmdA := LongInt(@Cmd); RspA := LongInt(@Rsp); MacA := LongInt(@Mac); NameA := LongInt(@NameBuf);
  ErrA := LongInt(@ErrBuf);
  Found := 0; MemBlk := 0; RxCount := 0; TxCount := 0; RxDrop := 0; WrB(ErrA, 0);
  PutStr(NameA, 'Amazon ENA', 64);
END.
{$ELSE}

{ ==================================================================== }
{ Simulateur de la carte ENA (essais sous Linux)                        }
{ ==================================================================== }
{ Il suit l'interface publique : registres, AQ/ACQ/AENQ de 64 octets et
  bits de phase, GET/SET_FEATURE, CREATE_CQ/SQ, descripteurs d'emission
  et de reception, completions ; il verifie ce que le pilote ecrit
  (phases, bit 5 des descripteurs de reception, alignement des files,
  profondeurs, tailles d'entree, lecture "readless" exigee) et note les
  fautes. }

Const
  SMAXQ = 4;
Var
  Faults : LongInt;
  SRegs : Array[0..63] Of LongInt;
  SReset, SResetTicks, SAqHead, SAqPhase, SAcqTail, SAcqPhase, SAenqTail, SAenqPhase, SAenqHeadDb : LongInt;
  SAenqOn, SNeedIntr : Boolean;
  SAenqGroups, SMtu : LongInt;
  { files d'entree-sortie }
  SqUsed, SqDir, SqCq, SqDepth, SqBase, SqHead, SqPhase, SqTail : Array[0..SMAXQ - 1] Of LongInt;
  CqUsed, CqWords, CqDepth, CqBase, CqTail, CqPhase : Array[0..SMAXQ - 1] Of LongInt;
  NSq, NCq : LongInt;
  { trames emises par le pilote }
  OutN : LongInt;
  OutLen : Array[0..255] Of LongInt;
  OutSum : Array[0..255] Of LongInt;

Procedure SimFault(S : String);
Begin
  Inc(Faults);
  If Faults < 20 Then WriteLn('  FAUTE : ', S);
End;

Procedure SimTick;
Begin
  If SResetTicks > 0 Then Dec(SResetTicks);
End;

Function SimRegValue(R : LongInt) : LongInt;
Var V : LongInt;
Begin
  Case R Of
    R_VERSION : SimRegValue := $00000002;
    R_CTRL_VERSION : SimRegValue := $00010001;
    R_CAPS : SimRegValue := 1 Or (2 Shl 1) Or (48 Shl 8) Or (3 Shl 16);
    R_DEV_STS :
      Begin
        V := 0;
        If SResetTicks = 0 Then V := 1;
        If SReset <> 0 Then V := V Or $08 Else If SResetTicks = 0 Then V := V Or $10;
        SimRegValue := V;
      End;
  Else
    If (R >= 0) And (R < 256) Then SimRegValue := SRegs[R Div 4] Else SimRegValue := 0;
  End;
End;

Function SimRead(R : LongInt) : LongInt;
Begin
  { lecture directe interdite par la revision : la carte rend des uns }
  If (SimRev And 1) <> 0 Then
  Begin
    SimFault('lecture directe du registre ' + HexStr(R, 2) + ' (lecture par la carte exigee)');
    SimRead := -1;
  End
  Else SimRead := SimRegValue(R);
End;

Function Pow2(N : LongInt) : Boolean;
Begin
  Pow2 := (N > 0) And ((N And (N - 1)) = 0);
End;

{ reponse dans l'ACQ }
Procedure AcqPut(CmdId, Status : LongInt; Var Data : Array Of LongInt; N : LongInt);
Var E, K : LongInt;
Begin
  E := SRegs[R_ACQ_BASE_LO Div 4] + (SAcqTail And ((SRegs[R_ACQ_CAPS Div 4] And $FFFF) - 1)) * 64;
  For K := 2 To 15 Do WrL(E + K * 4, 0);
  For K := 0 To N - 1 Do WrL(E + 8 + K * 4, Data[K]);
  WrW(E, CmdId);
  WrB(E + 2, Status);
  WrW(E + 4, 0);
  WrW(E + 6, SAqHead And $FFFF);
  WrB(E + 3, SAcqPhase);                     { la phase en dernier }
  Inc(SAcqTail);
  If (SAcqTail And ((SRegs[R_ACQ_CAPS Div 4] And $FFFF) - 1)) = 0 Then SAcqPhase := SAcqPhase Xor 1;
End;

Procedure AenqPost(Group, Data : LongInt);
Var E, D : LongInt;
Begin
  D := SRegs[R_AENQ_CAPS Div 4] And $FFFF;
  { place libre : tete rendue par le pilote }
  If SAenqTail - SAenqHeadDb >= 0 Then Exit;
  E := SRegs[R_AENQ_BASE_LO Div 4] + (SAenqTail And (D - 1)) * 64;
  WrW(E, Group); WrW(E + 2, 0); WrL(E + 16, Data);
  WrB(E + 4, SAenqPhase);
  Inc(SAenqTail);
  If (SAenqTail And (D - 1)) = 0 Then SAenqPhase := SAenqPhase Xor 1;
End;

Procedure SimAdmin(E : LongInt);
Var Op, Id, Fid, St, K, Q : LongInt; D : Array[0..13] Of LongInt;
Begin
  For K := 0 To 13 Do D[K] := 0;
  Id := RdW(E) And $FFF; Op := RdB(E + 2);
  St := 0;
  Case Op Of
    OP_GET_FEATURE :
      Begin
        Fid := RdB(E + 17);
        If Fid = F_DEVICE_ATTR Then
        Begin
          D[0] := $ABCD; D[1] := 2;
          D[2] := (1 Shl F_DEVICE_ATTR) Or (1 Shl 2) Or (1 Shl 7) Or (1 Shl F_MTU) Or (1 Shl F_AENQ) Or (1 Shl 27);
          D[4] := 48; D[5] := 48;
          D[6] := $2C1B0A02; D[7] := $00005F4E;          { 02:0A:1B:2C:4E:5F }
          D[8] := 9216;
        End
        Else If Fid = F_AENQ Then
        Begin
          D[0] := $1F; D[1] := SAenqGroups;
        End
        Else St := 3;
      End;
    OP_SET_FEATURE :
      Begin
        Fid := RdB(E + 17);
        If Fid = F_AENQ Then
        Begin
          If (RdL(E + 24) And Not $1F) <> 0 Then St := 5 Else SAenqGroups := RdL(E + 24);
        End
        Else If Fid = F_MTU Then
        Begin
          If (RdL(E + 20) < 128) Or (RdL(E + 20) > 9216) Then St := 5 Else SMtu := RdL(E + 20);
        End
        Else St := 3;
      End;
    OP_CREATE_CQ :
      Begin
        If SNeedIntr And ((RdB(E + 4) And $20) = 0) Then St := 4
        Else If Not Pow2(RdW(E + 6)) Or Not ((RdB(E + 5) = 2) Or (RdB(E + 5) = 4) Or (RdB(E + 5) = 8)) Then St := 5
        Else If (RdL(E + 12) And 4095) <> 0 Then
        Begin
          SimFault('CQ non alignee');
          St := 5;
        End
        Else If NCq >= SMAXQ Then St := 1
        Else
        Begin
          Q := NCq; Inc(NCq);
          CqUsed[Q] := 1; CqWords[Q] := RdB(E + 5); CqDepth[Q] := RdW(E + 6); CqBase[Q] := RdL(E + 12);
          CqTail[Q] := 0; CqPhase[Q] := 1;
          D[0] := Q Or (CqDepth[Q] Shl 16); D[1] := 0; D[2] := $3000 + Q * 8; D[3] := 0;
        End;
      End;
    OP_CREATE_SQ :
      Begin
        Q := RdW(E + 8);
        If (Q >= NCq) Or (CqUsed[Q] = 0) Then St := 5
        Else If Not Pow2(RdW(E + 10)) Or ((RdB(E + 6) And 15) <> 1) Then St := 5
        Else If (RdL(E + 12) And 4095) <> 0 Then
        Begin
          SimFault('SQ non alignee');
          St := 5;
        End
        Else If NSq >= SMAXQ Then St := 1
        Else
        Begin
          K := NSq; Inc(NSq);
          SqUsed[K] := 1; SqDir[K] := (RdB(E + 4) Shr 5) And 7; SqCq[K] := Q; SqDepth[K] := RdW(E + 10);
          SqBase[K] := RdL(E + 12); SqHead[K] := 0; SqPhase[K] := 1; SqTail[K] := 0;
          If (SqDir[K] <> 1) And (SqDir[K] <> 2) Then St := 5;
          D[0] := K; D[1] := $2000 + K * 8;
        End;
      End;
  Else
    St := 2;
  End;
  AcqPut(Id, St, D, 14);
End;

{ completion dans la CQ Q }
Procedure CqPut(Q : LongInt; Var W : Array Of LongInt);
Var E, K : LongInt;
Begin
  E := CqBase[Q] + (CqTail[Q] And (CqDepth[Q] - 1)) * CqWords[Q] * 4;
  For K := CqWords[Q] - 1 DownTo 0 Do WrL(E + K * 4, W[K]);
  Inc(CqTail[Q]);
  If (CqTail[Q] And (CqDepth[Q] - 1)) = 0 Then CqPhase[Q] := CqPhase[Q] Xor 1;
End;

Function Sum(A, N : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To N - 1 Do S := (S * 31 + RdB(A + K)) And $FFFFFF;
  Sum := S;
End;

{ sonnette d'une file d'emission : trames emises, completions }
Procedure SimTx(Q, NewTail : LongInt);
Var D, L, M, Id : LongInt; W : Array[0..3] Of LongInt;
Begin
  While (SqHead[Q] And $FFFF) <> (NewTail And $FFFF) Do
  Begin
    D := SqBase[Q] + (SqHead[Q] And (SqDepth[Q] - 1)) * 16;
    L := RdL(D); M := RdL(D + 4);
    If ((L Shr 24) And 1) <> SqPhase[Q] Then
    Begin
      SimFault('descripteur d''emission : mauvaise phase');
      Exit;
    End;
    If (L And ((1 Shl 26) Or (1 Shl 27) Or (1 Shl 28))) <> ((1 Shl 26) Or (1 Shl 27) Or (1 Shl 28)) Then
      SimFault('descripteur d''emission : premier/dernier/completion attendus');
    If (L And $800000) <> 0 Then SimFault('descripteur de metadonnees inattendu');
    Id := ((M Shr 22) And $3FF) Or (((L Shr 16) And $3F) Shl 10);
    If OutN < 256 Then
    Begin
      OutLen[OutN] := L And $FFFF;
      OutSum[OutN] := Sum(RdL(D + 8), L And $FFFF);
      Inc(OutN);
    End;
    W[0] := Id Or (CqPhase[SqCq[Q]] Shl 24); W[1] := (SqHead[Q] + 1) And $FFFF;
    CqPut(SqCq[Q], W);
    Inc(SqHead[Q]);
    If (SqHead[Q] And (SqDepth[Q] - 1)) = 0 Then SqPhase[Q] := SqPhase[Q] Xor 1;
  End;
End;

{ une trame recue du reseau : un ou plusieurs tampons }
Function SimDeliver(Src, N : LongInt) : Boolean;
Var Q, K, D, C, Got, First : LongInt; W : Array[0..3] Of LongInt;
Begin
  SimDeliver := False;
  Q := -1;
  For K := 0 To NSq - 1 Do If SqDir[K] = 2 Then Q := K;
  If Q < 0 Then Exit;
  Got := 0; First := 1;
  While Got < N Do
  Begin
    If (SqHead[Q] And $FFFF) = (SqTail[Q] And $FFFF) Then
    Begin
      SimFault('plus de tampon de reception');
      Exit;
    End;
    D := SqBase[Q] + (SqHead[Q] And (SqDepth[Q] - 1)) * 16;
    C := RdB(D + 3);
    If (C And 1) <> SqPhase[Q] Then SimFault('descripteur de reception : mauvaise phase');
    If (C And $3C) <> $3C Then SimFault('descripteur de reception : bits premier/dernier/completion/5 attendus');
    K := RdW(D);
    If K = 0 Then K := 65536;
    If K > N - Got Then K := N - Got;
    MoveMem(Src + Got, RdL(D + 8), K);
    Got := Got + K;
    W[0] := (CqPhase[SqCq[Q]] Shl 24) Or (First Shl 26) Or (1 Shl 30);
    If Got >= N Then W[0] := W[0] Or (1 Shl 27);
    W[1] := K Or (RdW(D + 4) Shl 16);
    W[2] := 0; W[3] := Q;
    CqPut(SqCq[Q], W);
    First := 0;
    Inc(SqHead[Q]);
    If (SqHead[Q] And (SqDepth[Q] - 1)) = 0 Then SqPhase[Q] := SqPhase[Q] Xor 1;
  End;
  SimDeliver := True;
End;

Procedure SimWrite(R, V : LongInt);
Var Off, E, K : LongInt;
Begin
  If R = R_MMIO_REG_READ Then
  Begin
    Off := (V Shr 16) And $FFFF;
    E := SRegs[R_MMIO_RESP_LO Div 4];
    WrL(E + 4, SimRegValue(Off));
    WrW(E + 2, Off);
    WrW(E, V And $FFFF);
  End
  Else If R = R_DEV_CTL Then
  Begin
    If (V And 1) <> 0 Then
    Begin
      SReset := 1; SResetTicks := 3;
    End
    Else If SReset <> 0 Then
    Begin
      SReset := 0; SResetTicks := 5;
      NSq := 0; NCq := 0; SAqHead := 0; SAqPhase := 1; SAcqTail := 0; SAcqPhase := 1;
      SAenqTail := 0; SAenqPhase := 1; SAenqOn := False; SAenqGroups := 0;
    End;
  End
  Else If R = R_AQ_DB Then
  Begin
    If (SRegs[R_AQ_CAPS Div 4] Shr 16) <> 64 Then SimFault('taille d''entree AQ');
    While (SAqHead And $FFFF) <> (V And $FFFF) Do
    Begin
      E := SRegs[R_AQ_BASE_LO Div 4] + (SAqHead And ((SRegs[R_AQ_CAPS Div 4] And $FFFF) - 1)) * 64;
      If (RdB(E + 3) And 1) <> SAqPhase Then
      Begin
        SimFault('commande d''administration : mauvaise phase');
        Exit;
      End;
      Inc(SAqHead);
      If (SAqHead And ((SRegs[R_AQ_CAPS Div 4] And $FFFF) - 1)) = 0 Then SAqPhase := SAqPhase Xor 1;
      SimAdmin(E);
    End;
  End
  Else If R = R_AENQ_HEAD_DB Then
  Begin
    SAenqHeadDb := V And $FFFF;
    If Not SAenqOn Then
    Begin
      SAenqOn := True;
      SAenqHeadDb := V;
      If (SAenqGroups And 1) <> 0 Then AenqPost(0, 1);          { lien actif }
    End
    Else SAenqHeadDb := SAenqTail - (SAenqTail And $FFFF) + (V And $FFFF);
  End
  Else If (R >= $2000) And (R < $2000 + SMAXQ * 8) Then
  Begin
    K := (R - $2000) Div 8;
    If SqDir[K] = 1 Then SimTx(K, V) Else SqTail[K] := SqTail[K] - (SqTail[K] And $FFFF) + (V And $FFFF);
    If (SqDir[K] = 2) And ((V And $FFFF) < (SqTail[K] And $FFFF)) Then ;
  End
  Else If (R >= $3000) And (R < $3000 + SMAXQ * 8) Then
  Else If (R >= 0) And (R < 256) Then SRegs[R Div 4] := V
  Else SimFault('ecriture d''un registre inconnu ' + HexStr(R, 4));
End;

{ ==================================================================== }
{ Essais                                                                }
{ ==================================================================== }

Var
  Ok, Ko : LongInt;
  Pk : Array[0..7] Of LongInt;
  FrA, BufA : LongInt;

Procedure Chk(Nm : String; Cond : Boolean);
Begin
  If Cond Then Inc(Ok) Else
  Begin
    Inc(Ko);
    WriteLn('  ECHEC : ', Nm);
  End;
End;

Function Req(C, A, B : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := HeapAlloc(0, 0, 32);
  WrL(P, C); WrL(P + 4, 0); WrL(P + 8, A); WrL(P + 12, B); WrL(P + 16, 0);
  Dummy0 := NetRequest(P);
  Pk[0] := RdL(P + 4); Pk[1] := RdL(P + 8); Pk[2] := RdL(P + 12); Pk[3] := RdL(P + 16);
  Req := Pk[0];
End;

Procedure MakeFrame(A, N, Seed : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, (K * 7 + Seed * 13 + 1) And 255);
End;

Procedure Session(Rev : LongInt; NeedIntr : Boolean);
Var K, N, R, S, Lost : LongInt; M : String;
Begin
  WriteLn('Carte simulee : revision ', Rev, ', CQ en mode interruption exige : ', NeedIntr);
  FillChar(Arena, SizeOf(Arena), 0);
  ArenaTop := ArenaBase;
  FillChar(SRegs, SizeOf(SRegs), 0);
  SimRev := Rev; SNeedIntr := NeedIntr; SReset := 0; SResetTicks := 2; NSq := 0; NCq := 0;
  SAqHead := 0; SAqPhase := 1; SAcqTail := 0; SAcqPhase := 1; SAenqTail := 0; SAenqPhase := 1; SAenqOn := False;
  OutN := 0; Faults := 0;
  CmdA := HeapAlloc(0, 0, 64); RspA := HeapAlloc(0, 0, 64); MacA := HeapAlloc(0, 0, 8); NameA := HeapAlloc(0, 0, 64);
  ErrA := HeapAlloc(0, 0, 128);
  Found := 0; MemBlk := 0; RxCount := 0; TxCount := 0; RxDrop := 0; WrB(ErrA, 0);
  FrA := HeapAlloc(0, 0, 4096); BufA := HeapAlloc(0, 0, 4096);
  R := Req(1, 0, 0);
  Chk('detection (' + GetZ(ErrA) + ')', R = 0);
  If R <> 0 Then Exit;
  M := '';
  For K := 0 To 5 Do M := M + HexN(RdB(Pk[1] + K), 2);
  Chk('adresse MAC 020A1B2C4E5F : ' + M, M = '020A1B2C4E5F');
  Chk('nom : ' + GetZ(Pk[2]), GetZ(Pk[2]) = CardName);
  Chk('lien actif (AENQ)', (Pk[3] = 1) And (Req(4, 0, 0) = 0) And (Pk[1] = 1));
  Chk('MTU 1500 regle', SMtu = 1500);
  Chk('evenements : lien, notification, maintien en vie', SAenqGroups = $19);
  { emission : 100 trames (trois tours de l'anneau et de sa phase) }
  For K := 0 To 99 Do
  Begin
    N := 42 + (K * 37) Mod 1470;
    MakeFrame(FrA, N, K);
    R := Req(2, FrA, N);
    If R <> 0 Then Chk('envoi ' + IStr(K), False);
  End;
  S := 0;
  For K := 0 To 99 Do
  Begin
    N := 42 + (K * 37) Mod 1470;
    FillMem(FrA, 64, 0);
    MakeFrame(FrA, N, K);
    If N < 60 Then N := 60;                   { trame courte : completee de zeros }
    If (K < OutN) And (OutLen[K] = N) And (OutSum[K] = Sum(FrA, N)) Then Inc(S);
  End;
  Chk('100 trames emises identiques (' + IStr(S) + ')', (S = 100) And (OutN = 100));
  { reception : une a une, puis par rafales de 20 }
  S := 0;
  For K := 0 To 69 Do
  Begin
    N := 60 + (K * 53) Mod 1454;
    MakeFrame(FrA, N, K + 500);
    Dummy0 := Ord(SimDeliver(FrA, N));
    R := Req(3, BufA, 2048);
    If (Pk[3] = N) And (Sum(BufA, N) = Sum(FrA, N)) Then Inc(S);
  End;
  Chk('70 trames recues une a une (' + IStr(S) + ')', S = 70);
  S := 0; Lost := 0;
  For R := 0 To 3 Do
  Begin
    For K := 0 To 19 Do
    Begin
      MakeFrame(FrA, 100 + K, K + R * 20);
      Dummy0 := Ord(SimDeliver(FrA, 100 + K));
    End;
    For K := 0 To 19 Do
    Begin
      Dummy0 := Req(3, BufA, 2048);
      MakeFrame(FrA, 100 + K, K + R * 20);
      If (Pk[3] = 100 + K) And (Sum(BufA, 100 + K) = Sum(FrA, 100 + K)) Then Inc(S) Else Inc(Lost);
    End;
  End;
  Chk('4 rafales de 20 trames (' + IStr(S) + ')', S = 80);
  Dummy0 := Req(3, BufA, 2048);
  Chk('rien de plus', Pk[3] = 0);
  { trame de 3000 octets sur deux tampons : jetee, la suivante passe }
  MakeFrame(FrA, 3000, 7);
  Dummy0 := Ord(SimDeliver(FrA, 3000));
  MakeFrame(FrA, 200, 8);
  Dummy0 := Ord(SimDeliver(FrA, 200));
  Dummy0 := Req(3, BufA, 2048);
  Chk('trame de plusieurs tampons jetee, suivante recue', (Pk[3] = 200) And (Sum(BufA, 200) = Sum(FrA, 200)) And
      (RxDrop = 1));
  { lien perdu puis retrouve }
  AenqPost(0, 0);
  Chk('lien perdu (AENQ)', (Req(4, 0, 0) = 0) And (Pk[1] = 0));
  AenqPost(4, 0); AenqPost(0, 1);
  Chk('lien retrouve', (Req(4, 0, 0) = 0) And (Pk[1] = 1));
  R := Req(5, BufA, 400);
  WriteLn('  ', GetZ(BufA));
  Chk('description', Pos('Amazon Elastic Network Adapter', GetZ(BufA)) = 1);
  Chk('aucune faute du pilote (' + IStr(Faults) + ')', Faults = 0);
End;

BEGIN
  Ok := 0; Ko := 0;
  Session(1, False);
  Session(0, False);
  Session(1, True);
  WriteLn('ENA SIMULE : ', Ok, ' reussi(s), ', Ko, ' echec(s).');
  If Ko > 0 Then Halt(1);
END.
{$ENDIF}

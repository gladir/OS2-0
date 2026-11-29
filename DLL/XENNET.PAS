{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote reseau XENNET.DLL de OS/2-0 : carte paravirtuelle
                Xen (netfront) des invites HVM de Xen (AWS EC2 t2, m4...).
}

{$IFDEF OS2PC}
Library XENNET;

{$IMAGEBASE $00800000}
{$ELSE}
Program XenSim;
{$ENDIF}
{$R-,S-,I-}

{ Compilation : OS2PC XENNET.PAS   (produit XENNET.DLL)
  Essais sous Linux : fpc -Mtp XENNET.PAS (programme XenSim : le meme
  pilote devant un Xen simule - hypercalls, xenstore, netback).

  Frontal reseau de Xen ("netfront", interface publique de Xen : io/netif.h,
  io/ring.h, io/xs_wire.h, grant_table.h) pour la pile TCP/IP
  (TCPIP32.DLL) : point d'entree NETREQUEST (ordinal 1), comme E1000.DLL :
    1 DETECTER, 2 ENVOYER, 3 RECEVOIR, 4 LIEN, 5 DESCRIPTION, 6 ARRETER.

  Deroulement :
    - Xen detecte par le noyau (KrnVirt 20 : CPUID "XenVMMXenVMM", page
      d'hypercalls) ; les hypercalls passent par KrnVirt 21 (anneau 0) ;
    - parametres HVM (HVMOP_get_param) : page et canal du xenstore ;
    - table d'autorisations (grant table v1) : sa premiere page placee dans
      l'espace de la carte PCI de la plate-forme Xen (5853:0001, BAR1) par
      XENMEM_add_to_physmap (sinon dans une page a nous) ;
    - xenstore (anneaux de 1 Ko de la page partagee, messages READ,
      WRITE, DIRECTORY) : device/vif, backend, backend-id, mac ;
    - anneaux d'emission et de reception (une page chacun, 256 entrees),
      canal d'evenements libre vers le dorsal (EVTCHNOP_alloc_unbound),
      cles tx-ring-ref, rx-ring-ref, event-channel, request-rx-copy=1,
      feature-rx-notify=1, feature-no-csum-offload=1, feature-sg=0, puis
      state=4 (Connected) une fois le dorsal en InitWait ; on attend que
      le dorsal passe a Connected ;
    - reception par copie : 32 pages autorisees en ecriture au dorsal,
      reponses lues dans l'anneau, page rendue aussitot ; emission : 16
      pages autorisees en lecture, une requete par trame ; notification
      du dorsal par EVTCHNOP_send.
  Sans interruption : la pile interroge l'anneau de reception. }

Const
  NRX = 32; NTX = 16; RINGSZ = 256;
  DOMID_SELF = $7FF0;
  HC_MEMORY_OP = 12; HC_GRANT_TABLE_OP = 20; HC_EVENT_CHANNEL_OP = 32; HC_HVM_OP = 34;
  XS_DIRECTORY = 1; XS_READ = 2; XS_WRITE = 11; XS_ERROR = 16;
  GTF_PERMIT = 1; GTF_READONLY = 4;
  GTX = 8; GRX = 9;             { anneaux (les entrees 0 a 7 sont reservees) }
  GREF0 = 10;                   { tampons de reception, puis d'emission }

Var
  Found, XenVer, StorePg, StorePort, NetPort, BackId, GntTab, GntPfn, PlatBar : LongInt;
  MemBlk, Base, TxRing, RxRing, TxPages, RxPages, Hc : LongInt;
  TxProd, TxCons, RxProd, RxCons, TxBusy : LongInt;
  TxFree : Array[0..NTX - 1] Of Boolean;
  RxSkip : Boolean;
  XsReqId : LongInt;
  Link : LongInt;
  BackPath, VifPath, MacStr : String;
  Mac : Array[0..7] Of Byte;
  NameBuf : Array[0..63] Of Byte;
  ErrBuf : Array[0..127] Of Byte;
  MacA, NameA, ErrA : LongInt;
  RxCount, TxCount, RxDrop : LongInt;
  Dummy0 : LongInt;

{$IFDEF OS2PC}
Function HeapAlloc(Heap, Flags, Size : LongInt) : LongInt; External 'DOSCALLS';
Function KrnVirt(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnVirt';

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

Procedure Pause;
Begin
  Dummy0 := InL($80);
End;

{$ELSE}
Const
  ArenaBase = $00100000; ArenaSize = 2097152;
Var
  Arena : Array[0..ArenaSize - 1] Of Byte;
  ArenaTop : LongInt;

Procedure SimFault(S : String); Forward;
Function KrnVirt(Op, P1, P2 : LongInt) : LongInt; Forward;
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
  If ArenaTop + Size + 64 > ArenaBase + ArenaSize Then HeapAlloc := 0
  Else
  Begin
    HeapAlloc := ArenaTop + 16;
    ArenaTop := ArenaTop + Size + 64;
  End;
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

Function GetZ(A : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (RdB(A + Length(S)) <> 0) And (Length(S) < 200) Do S := S + Chr(RdB(A + Length(S)));
  GetZ := S;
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

Function SVal(S : String) : LongInt;
Var V, K : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48;
  SVal := V;
End;

Procedure Fail(S : String);
Begin
  PutStr(ErrA, S, 128);
End;

{ ==================================================================== }
{ Hypercalls (KrnVirt 21)                                               }
{ ==================================================================== }

Function Hyper(Nr, A1, A2, A3 : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := Hc + 64;
  WrL(B, Nr); WrL(B + 4, A1); WrL(B + 8, A2); WrL(B + 12, A3); WrL(B + 16, 0); WrL(B + 20, 0);
  Hyper := KrnVirt(21, B, 0);
End;

{ parametre HVM (page et canal du xenstore) ; -1 si refuse }
Function HvmParam(Index : LongInt) : LongInt;
Begin
  FillMem(Hc, 16, 0);
  WrW(Hc, DOMID_SELF); WrL(Hc + 4, Index);
  If Hyper(HC_HVM_OP, 1, Hc, 0) <> 0 Then HvmParam := -1
  Else If RdL(Hc + 12) <> 0 Then HvmParam := -1           { au-dela de 4 Go }
  Else HvmParam := RdL(Hc + 8);
End;

Procedure Notify(Port : LongInt);
Begin
  WrL(Hc + 32, Port);
  Dummy0 := Hyper(HC_EVENT_CHANNEL_OP, 4, Hc + 32, 0);       { EVTCHNOP_send }
End;

{ canal libre vers le domaine Remote ; -1 si refuse }
Function AllocUnbound(Remote : LongInt) : LongInt;
Begin
  FillMem(Hc, 16, 0);
  WrW(Hc, DOMID_SELF); WrW(Hc + 2, Remote);
  If Hyper(HC_EVENT_CHANNEL_OP, 6, Hc, 0) <> 0 Then AllocUnbound := -1
  Else AllocUnbound := RdL(Hc + 4);
End;

{ page Gpfn : premiere page de la table d'autorisations }
Function MapGrantTable(Gpfn : LongInt) : Boolean;
Begin
  FillMem(Hc, 16, 0);
  WrW(Hc, DOMID_SELF); WrW(Hc + 2, 1);
  WrL(Hc + 4, 1);                            { XENMAPSPACE_grant_table }
  WrL(Hc + 8, 0);                            { page 0 de la table }
  WrL(Hc + 12, Gpfn);
  MapGrantTable := Hyper(HC_MEMORY_OP, 7, Hc, 0) = 0;        { XENMEM_add_to_physmap }
End;

{ entree Ref : page Frame autorisee au dorsal (lecture seule ou non) }
Procedure Grant(Ref, Frame : LongInt; ReadOnly : Boolean);
Var E : LongInt;
Begin
  E := GntTab + Ref * 8;
  WrW(E + 2, BackId);
  WrL(E + 4, Frame);
  If ReadOnly Then WrW(E, GTF_PERMIT Or GTF_READONLY) Else WrW(E, GTF_PERMIT);
End;

{ ==================================================================== }
{ Carte PCI de la plate-forme Xen (espace pour la table)                }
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

Function FindPlatform : LongInt;
Var Bus, Dev, A, Id, B : LongInt;
Begin
  FindPlatform := 0;
  For Bus := 0 To 7 Do
    For Dev := 0 To 31 Do
    Begin
      A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11);
      Id := PciRead(A, 0);
      If ((Id = $00015853) Or (Id = $00025853)) And (FindPlatform = 0) Then
      Begin
        B := PciRead(A, $14);
        If ((B And 1) = 0) And ((B And $FFFFF000) <> 0) Then
        Begin
          PciWrite(A, 4, PciRead(A, 4) Or 6);
          FindPlatform := B And $FFFFF000;
        End;
      End;
    End;
End;
{$ELSE}
Var
  SimPlat : LongInt;

Function FindPlatform : LongInt;
Begin
  FindPlatform := SimPlat;
End;
{$ENDIF}

{ ==================================================================== }
{ Xenstore                                                              }
{ ==================================================================== }

{ octets dans l'anneau des requetes (1 Ko, indices libres) }
Procedure XsPut(Var S : String; Var Ok : Boolean);
Var K, Prod, Cons, N : LongInt;
Begin
  K := 1;
  N := 0;
  While Ok And (K <= Length(S)) Do
  Begin
    Prod := RdL(StorePg + 2052); Cons := RdL(StorePg + 2048);
    If Prod - Cons >= 1024 Then
    Begin
      Notify(StorePort);
      Pause;
      Inc(N);
      If N > 2000000 Then Ok := False;
    End
    Else
    Begin
      WrB(StorePg + (Prod And 1023), Ord(S[K]));
      WrL(StorePg + 2052, Prod + 1);
      Inc(K);
    End;
  End;
End;

Function XsGetB(Var Ok : Boolean) : LongInt;
Var Prod, Cons, N : LongInt;
Begin
  XsGetB := 0;
  N := 0;
  Repeat
    Prod := RdL(StorePg + 2060); Cons := RdL(StorePg + 2056);
    If Prod = Cons Then
    Begin
      Pause;
      Inc(N);
    End;
  Until (Prod <> Cons) Or (N > 3000000);
  If Prod = Cons Then
  Begin
    Ok := False;
    Exit;
  End;
  XsGetB := RdB(StorePg + 1024 + (Cons And 1023));
  WrL(StorePg + 2056, Cons + 1);
End;

Function Le32(V : LongInt) : String;
Begin
  Le32 := Chr(V And 255) + Chr((V Shr 8) And 255) + Chr((V Shr 16) And 255) + Chr((V Shr 24) And 255);
End;

{ requete Typ (charge Body) ; rend la reponse (255 octets au plus), Ok faux
  si erreur ou pas de reponse }
Function XsReq(Typ : LongInt; Body : String; Var Ok : Boolean) : String;
Var S, R : String; T, L, K, B : LongInt;
Begin
  XsReq := '';
  Ok := True;
  Inc(XsReqId);
  S := Le32(Typ) + Le32(XsReqId) + Le32(0) + Le32(Length(Body));
  XsPut(S, Ok);
  If Ok Then XsPut(Body, Ok);
  If Not Ok Then Exit;
  Notify(StorePort);
  R := '';
  T := 0; L := 0;
  For K := 0 To 15 Do
  Begin
    B := XsGetB(Ok);
    If K < 4 Then T := T Or (B Shl (K * 8));
    If K >= 12 Then L := L Or (B Shl ((K - 12) * 8));
  End;
  If Not Ok Then Exit;
  For K := 1 To L Do
  Begin
    B := XsGetB(Ok);
    If Length(R) < 255 Then R := R + Chr(B);
  End;
  Notify(StorePort);
  If T = XS_ERROR Then Ok := False;
  { chaine terminee par un zero (READ n'en a pas) }
  While (Length(R) > 0) And (R[Length(R)] = #0) And (Typ <> XS_DIRECTORY) Do Delete(R, Length(R), 1);
  XsReq := R;
End;

Function XsRead(Path : String; Var Ok : Boolean) : String;
Begin
  XsRead := XsReq(XS_READ, Path + #0, Ok);
End;

Function XsWrite(Path, V : String) : Boolean;
Var Ok : Boolean;
Begin
  Dummy0 := Length(XsReq(XS_WRITE, Path + #0 + V, Ok));
  XsWrite := Ok;
End;

{ attendre l'etat Want du dorsal (environ Sec secondes) }
Function WaitBack(Want, Sec : LongInt) : Boolean;
Var K, N : LongInt; S : String; Ok : Boolean;
Begin
  WaitBack := False;
  For K := 0 To Sec * 20 Do
  Begin
    S := XsRead(BackPath + '/state', Ok);
    If Ok And (SVal(S) = Want) Then
    Begin
      WaitBack := True;
      Exit;
    End;
    If Ok And (SVal(S) >= 5) Then Exit;                { Closing, Closed }
    For N := 0 To 50000 Do Pause;
  End;
End;

Function HexDig(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexDig := Ord(C) - 48
  Else If (UpCase(C) >= 'A') And (UpCase(C) <= 'F') Then HexDig := Ord(UpCase(C)) - 55
  Else HexDig := -1;
End;

{ ==================================================================== }
{ Carte                                                                 }
{ ==================================================================== }

Procedure RxPost(Id : LongInt);
Var E : LongInt;
Begin
  E := RxRing + 64 + (RxProd And (RINGSZ - 1)) * 8;
  WrW(E, Id); WrW(E + 2, 0); WrL(E + 4, GREF0 + Id);
  Inc(RxProd);
End;

Function CardInit : Boolean;
Var K, V, D : LongInt; S, Vif : String; Ok : Boolean;
Begin
  CardInit := False;
  XenVer := KrnVirt(20, 0, 0);
  If XenVer = 0 Then
  Begin
    Fail('pas d''hyperviseur Xen');
    Exit;
  End;
  If MemBlk = 0 Then MemBlk := HeapAlloc(2, 8, 4096 * (NRX + NTX + 5));
  If MemBlk = 0 Then
  Begin
    Fail('memoire insuffisante');
    Exit;
  End;
  Base := (MemBlk + 4095) And Not 4095;
  TxRing := Base; RxRing := Base + 4096; Hc := Base + 8192;
  TxPages := Base + 16384; RxPages := TxPages + NTX * 4096;
  FillMem(Base, 16384, 0);
  { xenstore }
  StorePg := HvmParam(1); StorePort := HvmParam(2);
  If (StorePg <= 0) Or (StorePort <= 0) Or (StorePg >= $100000) Then
  Begin
    Fail('xenstore introuvable (HVM_PARAM_STORE_PFN)');
    Exit;
  End;
  StorePg := StorePg Shl 12;
  { premiere carte reseau : device/vif/N }
  S := XsReq(XS_DIRECTORY, 'device/vif' + #0, Ok);
  If (Not Ok) Or (S = '') Then
  Begin
    Fail('aucune carte reseau Xen (device/vif)');
    Exit;
  End;
  Vif := '';
  K := 1;
  While (K <= Length(S)) And (S[K] <> #0) Do
  Begin
    Vif := Vif + S[K];
    Inc(K);
  End;
  VifPath := 'device/vif/' + Vif;
  BackPath := XsRead(VifPath + '/backend', Ok);
  If Not Ok Then
  Begin
    Fail('dorsal introuvable (' + VifPath + '/backend)');
    Exit;
  End;
  BackId := SVal(XsRead(VifPath + '/backend-id', Ok));
  MacStr := XsRead(VifPath + '/mac', Ok);
  If (Not Ok) Or (Length(MacStr) < 17) Then
  Begin
    Fail('adresse MAC introuvable');
    Exit;
  End;
  For K := 0 To 5 Do
  Begin
    V := HexDig(MacStr[K * 3 + 1]) * 16 + HexDig(MacStr[K * 3 + 2]);
    WrB(MacA + K, V);
  End;
  { table d'autorisations : dans l'espace de la carte de la plate-forme
    Xen, sinon une page a nous (remplacee par la table) }
  PlatBar := FindPlatform;
  If PlatBar <> 0 Then GntTab := PlatBar Else GntTab := Base + 12288;
  If Not MapGrantTable(GntTab Shr 12) Then
  Begin
    Fail('table d''autorisations refusee (XENMEM_add_to_physmap)');
    Exit;
  End;
  { anneaux : en-tete (indices, evenements a 1) ; pages des tampons }
  For K := 0 To 1 Do
  Begin
    D := Base + K * 4096;
    WrL(D, 0); WrL(D + 4, 1); WrL(D + 8, 0); WrL(D + 12, 1);
  End;
  Grant(GTX, TxRing Shr 12, False);
  Grant(GRX, RxRing Shr 12, False);
  For K := 0 To NRX - 1 Do Grant(GREF0 + K, (RxPages + K * 4096) Shr 12, False);
  For K := 0 To NTX - 1 Do
  Begin
    Grant(GREF0 + NRX + K, (TxPages + K * 4096) Shr 12, True);
    TxFree[K] := True;
  End;
  NetPort := AllocUnbound(BackId);
  If NetPort < 0 Then
  Begin
    Fail('canal d''evenements refuse');
    Exit;
  End;
  { le dorsal attend le frontal (InitWait) }
  If Not WaitBack(2, 10) Then
    If Not WaitBack(4, 1) Then
    Begin
      Fail('dorsal ' + BackPath + ' pas pret');
      Exit;
    End;
  Ok := XsWrite(VifPath + '/tx-ring-ref', IStr(GTX)) And XsWrite(VifPath + '/rx-ring-ref', IStr(GRX)) And
        XsWrite(VifPath + '/event-channel', IStr(NetPort)) And XsWrite(VifPath + '/request-rx-copy', '1') And
        XsWrite(VifPath + '/feature-rx-notify', '1') And XsWrite(VifPath + '/feature-no-csum-offload', '1') And
        XsWrite(VifPath + '/feature-sg', '0') And XsWrite(VifPath + '/feature-gso-tcpv4', '0') And
        XsWrite(VifPath + '/state', '4');
  If Not Ok Then
  Begin
    Fail('ecriture dans le xenstore refusee');
    Exit;
  End;
  If Not WaitBack(4, 10) Then
  Begin
    Fail('le dorsal ne passe pas a Connected');
    Exit;
  End;
  TxProd := 0; TxCons := 0; RxProd := 0; RxCons := 0; TxBusy := 0; RxSkip := False;
  For K := 0 To NRX - 1 Do RxPost(K);
  WrL(RxRing, RxProd);
  Notify(NetPort);
  Link := 1;
  PutStr(NameA, 'Carte reseau Xen (netfront)', 64);
  Found := 1;
  WrB(ErrA, 0);
  CardInit := True;
End;

{ reponses d'emission : pages liberees }
Procedure TxReap;
Var E, Id : LongInt;
Begin
  While TxCons <> RdL(TxRing + 8) Do
  Begin
    E := TxRing + 64 + (TxCons And (RINGSZ - 1)) * 12;
    Id := RdW(E);
    If (Id >= 0) And (Id < NTX) Then
      If Not TxFree[Id] Then
      Begin
        TxFree[Id] := True;
        Dec(TxBusy);
      End;
    Inc(TxCons);
  End;
  WrL(TxRing + 12, TxCons + 1);              { rsp_event }
End;

Function SendFrame(A, N : LongInt) : LongInt;
Var E, K, Id : LongInt;
Begin
  SendFrame := 1;
  If (N <= 0) Or (N > 1514) Then Exit;
  TxReap;
  K := 0;
  While (TxBusy >= NTX) And (K < 200000) Do
  Begin
    Pause;
    TxReap;
    Inc(K);
  End;
  Id := -1;
  For K := NTX - 1 DownTo 0 Do If TxFree[K] Then Id := K;
  If Id < 0 Then Exit;
  TxFree[Id] := False;
  Inc(TxBusy);
  MoveMem(A, TxPages + Id * 4096, N);
  If N < 60 Then
  Begin
    FillMem(TxPages + Id * 4096 + N, 60 - N, 0);
    N := 60;
  End;
  E := TxRing + 64 + (TxProd And (RINGSZ - 1)) * 12;
  WrL(E, GREF0 + NRX + Id); WrW(E + 4, 0); WrW(E + 6, 0); WrW(E + 8, Id); WrW(E + 10, N);
  Inc(TxProd);
  WrL(TxRing, TxProd);                       { req_prod apres la requete }
  Notify(NetPort);
  Inc(TxCount);
  SendFrame := 0;
End;

Function RecvFrame(A, Max : LongInt) : LongInt;
Var E, Id, Off, Fl, St, Got : LongInt;
Begin
  RecvFrame := 0;
  Got := 0;
  While (Got = 0) And (RxCons <> RdL(RxRing + 8)) Do
  Begin
    E := RxRing + 64 + (RxCons And (RINGSZ - 1)) * 8;
    Id := RdW(E) And (NRX - 1); Off := RdW(E + 2); Fl := RdW(E + 4); St := RdW(E + 6);
    If St >= 32768 Then St := St - 65536;
    Inc(RxCons);
    If RxSkip Then
    Begin
      If (Fl And 4) = 0 Then RxSkip := False;
      Inc(RxDrop);
    End
    Else If (St > 0) And ((Fl And 4) = 0) And (Off + St <= 4096) Then
    Begin
      If St > Max Then St := Max;
      MoveMem(RxPages + Id * 4096 + Off, A, St);
      RecvFrame := St;
      Got := 1;
      Inc(RxCount);
    End
    Else
    Begin
      Inc(RxDrop);
      If (Fl And 4) <> 0 Then RxSkip := True;
    End;
    { information supplementaire : une reponse de plus, sans tampon }
    If (Fl And 8) <> 0 Then Inc(RxCons);
    RxPost(Id);
    WrL(RxRing, RxProd);
    Notify(NetPort);
  End;
  WrL(RxRing + 12, RxCons + 1);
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
          WrL(P + 8, MacA); WrL(P + 12, NameA); WrL(P + 16, Link);
        End
        Else WrL(P + 4, 20);
      End;
    2 : WrL(P + 4, SendFrame(RdL(P + 8), RdL(P + 12)));
    3 : WrL(P + 16, RecvFrame(RdL(P + 8), RdL(P + 12)));
    4 : WrL(P + 8, Link);
    5 :
      If Found <> 0 Then
        PutStr(RdL(P + 8), 'Carte reseau Xen (netfront, ' + VifPath + '), Xen ' + IStr(XenVer Shr 16) + '.' +
               IStr(XenVer And $FFFF) + ', dorsal ' + BackPath + ', canal ' + IStr(NetPort) + ', MAC ' + MacStr +
               ', trames recues ' + IStr(RxCount) + ', envoyees ' + IStr(TxCount) + ', jetees ' + IStr(RxDrop),
               RdL(P + 12))
      Else If RdB(ErrA) <> 0 Then PutStr(RdL(P + 8), 'Carte reseau Xen : ' + GetZ(ErrA), RdL(P + 12))
      Else PutStr(RdL(P + 8), 'Carte reseau Xen absente', RdL(P + 12));
    6 :
      Begin
        Ok := XsWrite(VifPath + '/state', '5');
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
  MacA := LongInt(@Mac); NameA := LongInt(@NameBuf); ErrA := LongInt(@ErrBuf);
  Found := 0; MemBlk := 0; RxCount := 0; TxCount := 0; RxDrop := 0; XsReqId := 0; WrB(ErrA, 0);
  PutStr(NameA, 'Xen netfront', 64);
END.
{$ELSE}

{ ==================================================================== }
{ Xen simule : hypercalls, xenstore, netback (essais sous Linux)        }
{ ==================================================================== }

Const
  SMAXK = 64;
Var
  Faults, SimXen, SStorePg, SGnt, SPortNext, SNetPort : LongInt;
  KName, KVal : Array[0..SMAXK - 1] Of String;
  NKeys : LongInt;
  SConn : Boolean;
  STxRing, SRxRing, STxCons, SRxCons : LongInt;
  OutN : LongInt;
  OutLen, OutSum : Array[0..511] Of LongInt;

Procedure SimFault(S : String);
Begin
  Inc(Faults);
  If Faults < 20 Then WriteLn('  FAUTE : ', S);
End;

Procedure SimTick;
Begin
End;

Function KGet(N : String; Var V : String) : Boolean;
Var K : LongInt;
Begin
  KGet := False;
  For K := 0 To NKeys - 1 Do
    If KName[K] = N Then
    Begin
      V := KVal[K];
      KGet := True;
    End;
End;

Procedure KSet(N, V : String);
Var K : LongInt;
Begin
  For K := 0 To NKeys - 1 Do
    If KName[K] = N Then
    Begin
      KVal[K] := V;
      Exit;
    End;
  If NKeys < SMAXK Then
  Begin
    KName[NKeys] := N; KVal[NKeys] := V;
    Inc(NKeys);
  End;
End;

{ page autorisee par la reference Ref (Write : le dorsal y ecrit) }
Function GntPage(Ref : LongInt; Write : Boolean) : LongInt;
Var E, F : LongInt;
Begin
  GntPage := 0;
  If SGnt = 0 Then
  Begin
    SimFault('table d''autorisations non placee');
    Exit;
  End;
  E := SGnt + Ref * 8;
  F := RdW(E);
  If (F And GTF_PERMIT) = 0 Then SimFault('reference ' + IStr(Ref) + ' non autorisee')
  Else If Write And ((F And GTF_READONLY) <> 0) Then SimFault('reference ' + IStr(Ref) + ' en lecture seule')
  Else If RdW(E + 2) <> 0 Then SimFault('reference ' + IStr(Ref) + ' pour un autre domaine')
  Else GntPage := RdL(E + 4) Shl 12;
End;

Function Sum(A, N : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := 0 To N - 1 Do S := (S * 31 + RdB(A + K)) And $FFFFFF;
  Sum := S;
End;

{ connexion du dorsal quand le frontal passe a 4 }
Procedure SimConnect;
Var V : String;
Begin
  If Not (KGet('device/vif/0/tx-ring-ref', V) And KGet('device/vif/0/rx-ring-ref', V) And
          KGet('device/vif/0/event-channel', V)) Then
  Begin
    SimFault('etat 4 sans les cles des anneaux');
    Exit;
  End;
  If Not KGet('device/vif/0/request-rx-copy', V) Or (V <> '1') Then SimFault('request-rx-copy manquant');
  Dummy0 := Ord(KGet('device/vif/0/event-channel', V));
  If SVal(V) <> SNetPort Then SimFault('canal d''evenements inattendu');
  Dummy0 := Ord(KGet('device/vif/0/tx-ring-ref', V)); STxRing := GntPage(SVal(V), True);
  Dummy0 := Ord(KGet('device/vif/0/rx-ring-ref', V)); SRxRing := GntPage(SVal(V), True);
  If (STxRing = 0) Or (SRxRing = 0) Then Exit;
  If (RdL(STxRing + 4) <> 1) Or (RdL(SRxRing + 4) <> 1) Then SimFault('anneau mal initialise');
  STxCons := 0; SRxCons := 0;
  SConn := True;
  KSet('/local/domain/0/backend/vif/7/0/state', '4');
End;

Procedure SimStore;
Var Cons, Prod, Typ, Id, L, K, Rp : LongInt; Body, R, P, V : String;
  Function B(I : LongInt) : LongInt;
  Begin
    B := RdB(SStorePg + ((Cons + I) And 1023));
  End;
  Procedure Out(S : String);
  Var J : LongInt;
  Begin
    For J := 1 To Length(S) Do
    Begin
      WrB(SStorePg + 1024 + (Rp And 1023), Ord(S[J]));
      Inc(Rp);
    End;
  End;
Begin
  Cons := RdL(SStorePg + 2048); Prod := RdL(SStorePg + 2052);
  Rp := RdL(SStorePg + 2060);
  While Prod - Cons >= 16 Do
  Begin
    Typ := B(0) Or (B(1) Shl 8); Id := B(4) Or (B(5) Shl 8) Or (B(6) Shl 16);
    L := B(12) Or (B(13) Shl 8);
    If Prod - Cons < 16 + L Then Break;
    Body := '';
    For K := 0 To L - 1 Do Body := Body + Chr(B(16 + K));
    Cons := Cons + 16 + L;
    P := Copy(Body, 1, Pos(#0, Body + #0) - 1);
    R := ''; K := Typ;
    Case Typ Of
      XS_READ :
        If Not KGet(P, R) Then
        Begin
          K := XS_ERROR; R := 'ENOENT' + #0;
        End;
      XS_WRITE :
        Begin
          V := Copy(Body, Length(P) + 2, 255);
          If Copy(P, 1, 11) <> 'device/vif/' Then
          Begin
            K := XS_ERROR; R := 'EACCES' + #0;
          End
          Else
          Begin
            KSet(P, V);
            R := 'OK' + #0;
            If (P = 'device/vif/0/state') And (V = '4') Then SimConnect;
          End;
        End;
      XS_DIRECTORY :
        If P = 'device/vif' Then R := '0' + #0 Else
        Begin
          K := XS_ERROR; R := 'ENOENT' + #0;
        End;
    Else
      K := XS_ERROR; R := 'ENOSYS' + #0;
    End;
    Out(Le32(K) + Le32(Id) + Le32(0) + Le32(Length(R)) + R);
  End;
  WrL(SStorePg + 2048, Cons);
  WrL(SStorePg + 2060, Rp);
End;

{ netback : requetes d'emission }
Procedure SimNetback;
Var Prod, E, Pg, N, Id, Rp : LongInt;
Begin
  If Not SConn Then Exit;
  Prod := RdL(STxRing);
  Rp := RdL(STxRing + 8);
  While STxCons <> Prod Do
  Begin
    E := STxRing + 64 + (STxCons And (RINGSZ - 1)) * 12;
    Pg := GntPage(RdL(E), False);
    N := RdW(E + 10); Id := RdW(E + 8);
    If RdW(E + 6) <> 0 Then SimFault('drapeaux d''emission inattendus');
    If (Pg <> 0) And (OutN < 512) Then
    Begin
      OutLen[OutN] := N; OutSum[OutN] := Sum(Pg + RdW(E + 4), N);
      Inc(OutN);
    End;
    Inc(STxCons);
    E := STxRing + 64 + (Rp And (RINGSZ - 1)) * 12;
    WrW(E, Id); WrW(E + 2, 0);
    Inc(Rp);
    WrL(STxRing + 8, Rp);
  End;
End;

Function SimDeliver(Src, N, Off, Fl : LongInt) : Boolean;
Var E, Pg, Id, Rp : LongInt;
Begin
  SimDeliver := False;
  If Not SConn Then Exit;
  If SRxCons = RdL(SRxRing) Then
  Begin
    SimFault('plus de tampon de reception');
    Exit;
  End;
  E := SRxRing + 64 + (SRxCons And (RINGSZ - 1)) * 8;
  Id := RdW(E);
  Pg := GntPage(RdL(E + 4), True);
  Inc(SRxCons);
  If Pg = 0 Then Exit;
  MoveMem(Src, Pg + Off, N);
  Rp := RdL(SRxRing + 8);
  E := SRxRing + 64 + (Rp And (RINGSZ - 1)) * 8;
  WrW(E, Id); WrW(E + 2, Off); WrW(E + 4, Fl); WrW(E + 6, N);
  WrL(SRxRing + 8, Rp + 1);
  SimDeliver := True;
End;

Function KrnVirt(Op, P1, P2 : LongInt) : LongInt;
Var Nr, A1, A2 : LongInt;
Begin
  KrnVirt := 0;
  If Op = 20 Then
  Begin
    KrnVirt := SimXen;
    Exit;
  End;
  If (Op <> 21) Or (SimXen = 0) Then
  Begin
    KrnVirt := -38;
    Exit;
  End;
  Nr := RdL(P1); A1 := RdL(P1 + 4); A2 := RdL(P1 + 8);
  KrnVirt := -38;
  Case Nr Of
    HC_HVM_OP :
      If A1 = 1 Then
      Begin
        If RdW(A2) <> DOMID_SELF Then SimFault('HVMOP_get_param : domaine');
        WrL(A2 + 12, 0);
        Case RdL(A2 + 4) Of
          1 : WrL(A2 + 8, SStorePg Shr 12);
          2 : WrL(A2 + 8, 1);
        Else
          WrL(A2 + 8, 0);
        End;
        KrnVirt := 0;
      End;
    HC_MEMORY_OP :
      If A1 = 7 Then
      Begin
        If (RdL(A2 + 4) = 1) And (RdL(A2 + 8) = 0) Then
        Begin
          SGnt := RdL(A2 + 12) Shl 12;
          FillMem(SGnt, 4096, 0);
          KrnVirt := 0;
        End
        Else KrnVirt := -22;
      End;
    HC_EVENT_CHANNEL_OP :
      If A1 = 6 Then
      Begin
        If (RdW(A2) <> DOMID_SELF) Or (RdW(A2 + 2) <> 0) Then SimFault('EVTCHNOP_alloc_unbound : domaines');
        SNetPort := SPortNext; Inc(SPortNext);
        WrL(A2 + 4, SNetPort);
        KrnVirt := 0;
      End
      Else If A1 = 4 Then
      Begin
        If RdL(A2) = 1 Then SimStore
        Else If RdL(A2) = SNetPort Then SimNetback
        Else SimFault('EVTCHNOP_send : canal ' + IStr(RdL(A2)));
        KrnVirt := 0;
      End;
  End;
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

Procedure Session(Xen : Boolean; Plat : Boolean);
Var K, N, R, S : LongInt; M : String;
Begin
  WriteLn('Xen simule : ', Xen, ', carte de la plate-forme : ', Plat);
  FillChar(Arena, SizeOf(Arena), 0);
  ArenaTop := ArenaBase;
  If Xen Then SimXen := $0004000B Else SimXen := 0;
  SStorePg := (HeapAlloc(0, 0, 8192) + 4095) And Not 4095;
  If Plat Then SimPlat := (HeapAlloc(0, 0, 8192) + 4095) And Not 4095 Else SimPlat := 0;
  SGnt := 0; SPortNext := 5; SNetPort := -1; SConn := False; OutN := 0; Faults := 0;
  NKeys := 0;
  KSet('device/vif/0/backend', '/local/domain/0/backend/vif/7/0');
  KSet('device/vif/0/backend-id', '0');
  KSet('device/vif/0/mac', '06:1c:a0:b2:c3:d4');
  KSet('device/vif/0/state', '1');
  KSet('/local/domain/0/backend/vif/7/0/state', '2');
  MacA := HeapAlloc(0, 0, 8); NameA := HeapAlloc(0, 0, 64); ErrA := HeapAlloc(0, 0, 128);
  Found := 0; MemBlk := 0; RxCount := 0; TxCount := 0; RxDrop := 0; XsReqId := 0; WrB(ErrA, 0);
  FrA := HeapAlloc(0, 0, 4096); BufA := HeapAlloc(0, 0, 4096);
  R := Req(1, 0, 0);
  If Not Xen Then
  Begin
    Chk('hors de Xen : pas de carte', R <> 0);
    Dummy0 := Req(5, BufA, 300);
    WriteLn('  ', GetZ(BufA));
    Chk('hors de Xen : message', Pos('pas d''hyperviseur Xen', GetZ(BufA)) > 0);
    Exit;
  End;
  Chk('detection (' + GetZ(ErrA) + ')', R = 0);
  If R <> 0 Then Exit;
  M := '';
  For K := 0 To 5 Do M := M + HexN(RdB(Pk[1] + K), 2);
  Chk('adresse MAC 061CA0B2C3D4 : ' + M, M = '061CA0B2C3D4');
  Chk('dorsal connecte', SConn);
  Chk('table dans la carte de la plate-forme', (Not Plat) Or (SGnt = SimPlat));
  { 300 trames emises (plus d'un tour de l'anneau de 256) }
  For K := 0 To 299 Do
  Begin
    N := 42 + (K * 37) Mod 1470;
    MakeFrame(FrA, N, K);
    If Req(2, FrA, N) <> 0 Then Chk('envoi ' + IStr(K), False);
  End;
  S := 0;
  For K := 0 To 299 Do
  Begin
    N := 42 + (K * 37) Mod 1470;
    FillMem(FrA, 64, 0);
    MakeFrame(FrA, N, K);
    If N < 60 Then N := 60;
    If (K < OutN) And (OutLen[K] = N) And (OutSum[K] = Sum(FrA, N)) Then Inc(S);
  End;
  Chk('300 trames emises identiques (' + IStr(S) + ')', (S = 300) And (OutN = 300));
  { reception : une a une (decalage 0 ou 2), puis rafales }
  S := 0;
  For K := 0 To 299 Do
  Begin
    N := 60 + (K * 53) Mod 1454;
    MakeFrame(FrA, N, K + 500);
    Dummy0 := Ord(SimDeliver(FrA, N, (K Mod 2) * 2, 0));
    Dummy0 := Req(3, BufA, 2048);
    If (Pk[3] = N) And (Sum(BufA, N) = Sum(FrA, N)) Then Inc(S);
  End;
  Chk('300 trames recues une a une (' + IStr(S) + ')', S = 300);
  S := 0;
  For R := 0 To 3 Do
  Begin
    For K := 0 To 29 Do
    Begin
      MakeFrame(FrA, 100 + K, K + R * 30);
      Dummy0 := Ord(SimDeliver(FrA, 100 + K, 0, 0));
    End;
    For K := 0 To 29 Do
    Begin
      Dummy0 := Req(3, BufA, 2048);
      MakeFrame(FrA, 100 + K, K + R * 30);
      If (Pk[3] = 100 + K) And (Sum(BufA, 100 + K) = Sum(FrA, 100 + K)) Then Inc(S);
    End;
  End;
  Chk('4 rafales de 30 trames (' + IStr(S) + ')', S = 120);
  Dummy0 := Req(3, BufA, 2048);
  Chk('rien de plus', Pk[3] = 0);
  { trame en deux morceaux (more_data) : jetee ; la suivante passe }
  MakeFrame(FrA, 300, 1);
  Dummy0 := Ord(SimDeliver(FrA, 300, 0, 4));
  Dummy0 := Ord(SimDeliver(FrA, 300, 0, 0));
  MakeFrame(FrA, 400, 2);
  Dummy0 := Ord(SimDeliver(FrA, 400, 0, 0));
  Dummy0 := Req(3, BufA, 2048);
  Chk('trame en plusieurs morceaux jetee, suivante recue', (Pk[3] = 400) And (Sum(BufA, 400) = Sum(FrA, 400)) And
      (RxDrop = 2));
  Dummy0 := Req(5, BufA, 400);
  WriteLn('  ', GetZ(BufA));
  Chk('description', Pos('Carte reseau Xen (netfront', GetZ(BufA)) = 1);
  Chk('aucune faute du pilote (' + IStr(Faults) + ')', Faults = 0);
End;

BEGIN
  Ok := 0; Ko := 0;
  Session(True, True);
  Session(True, False);
  Session(False, False);
  WriteLn('XEN SIMULE : ', Ok, ' reussi(s), ', Ko, ' echec(s).');
  If Ko > 0 Then Halt(1);
END.
{$ENDIF}

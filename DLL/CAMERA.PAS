{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote CAMERA.DLL de OS2-Zero : cameras USB de la classe
                video (UVC 1.0, 1.1 et 1.5 : Anker PowerConf C200 et autres
                webcams), par la couche USB generique de GAMEPAD.DLL.
}

Library CAMERA;

{$IMAGEBASE $00800000}
{$R-,S-,I-}
{ Optimiseur d OS2PC : variables locales et parametres de 32 bits dans
  ESI, EDI ou EBX, optimisations a lucarne (voir OS2PC.PAS, RvFlush) }
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC CAMERA.PAS   (produit CAMERA.DLL)

  Pilote de classe des cameras USB (USB Video Class). Il ne touche pas au
  materiel : la pile USB d'OS2-Zero est dans GAMEPAD.DLL (controleurs UHCI,
  OHCI, EHCI et xHCI, enumeration), qui exporte une couche generique :
  fiches des peripheriques (UsbDevInfo), transferts de controle (UsbCtl) et
  flux isochrones ou en bloc (UsbStrOpen, UsbStrRead, UsbStrClose).
  GAMEPAD.DLL classe un peripherique qui a une interface video (classe 0Eh)
  dans le genre "Camera USB (UVC)" (10) ; CAMERA.DLL ne prend que ceux-la.

  Interface (exportee par nom, parametres et resultats LongInt) :
    CamOpen, CamClose, CamScan, CamCount,
    CamInfo(Index, PInfo)            fiche de 512 octets (CI_*)
    CamModeCount(Index), CamMode(Index, Mode, PInfo)   modes (64 octets, CM_*)
    CamAltCount(Index), CamAlt(Index, Alt, PInfo)      reglages de bande
    CamStart(Index, Mode, Intervalle), CamStop(Index)
    CamPoll(Index)                   recueille le flux ; > 0 : image prete
    CamGetFrame(Index, PBuf, Taille, PInfo)   copie la derniere image
    CamStats(Index, PInfo)           compteurs (128 octets, CS_*)
    CamCtlCount, CamCtlInfo(Index, Id, PInfo), CamCtlSet(Index, Id, Valeur)
    CamDesc(Index, PBuf, Taille)     descripteur de configuration brut

  Fonctionnement
  --------------
  1. Descripteurs : le descripteur de configuration complet (16 Ko au plus)
     est lu par UsbCtl. On y trouve l'interface de controle video (VC,
     classe 0Eh, sous-classe 01h : en-tete avec la version UVC, terminal
     d'entree "camera" 0201h et ses commandes, unite de traitement et ses
     commandes) et la premiere interface de flux video (VS, sous-classe
     02h : formats MJPEG (06h), non compresses (04h : YUY2, NV12...) ou a
     trames (10h : H.264, liste seulement), chacun suivi de ses tailles
     d'image (07h, 05h, 11h) et de leurs intervalles en unites de 100 ns).
     Les reglages de remplacement (alternate settings) de l'interface VS
     donnent les points d'acces isochrones et leur bande passante
     (wMaxPacketSize, avec les transactions de plus a haute vitesse et,
     en SuperSpeed, le compagnon bMaxBurst / Mult). Une camera "en bloc"
     a son point d'acces dans le reglage 0.
  2. Demarrage (CamStart) : negociation PROBE / COMMIT (VS_PROBE_CONTROL,
     26 octets en UVC 1.0, 34 en 1.1, 48 en 1.5 ; nouvel essai sur 26
     octets si la camera refuse) : SET_CUR, GET_CUR (la camera fixe
     dwMaxVideoFrameSize et dwMaxPayloadTransferSize), puis SET_CUR de
     COMMIT. Le plus petit reglage dont la bande passante couvre
     dwMaxPayloadTransferSize est choisi (sinon le plus grand),
     SET_INTERFACE, puis UsbStrOpen ouvre le flux.
  3. Images : chaque paquet isochrone est une charge utile qui commence par
     un en-tete UVC (bHeaderLength, bmHeaderInfo : FID qui bascule a
     chaque image, EOF, ERR...). Les donnees sont ajoutees a l'image en
     cours ; EOF ou un changement de FID la termine. Une image ou il
     manque des paquets (perte, erreur de transmission, ERR) est jetee ;
     une image MJPEG doit commencer par FFD8h, une image YUY2 doit faire
     largeur x hauteur x 2 octets. En bloc, une charge utile s'etend sur
     plusieurs paquets : elle finit par un paquet court ou quand elle
     atteint dwMaxPayloadTransferSize (comme uvcvideo de Linux).
     Deux tampons (assemblage, derniere image complete) pris hors du tas
     (KrnTaskCtl 19, bloc permanent) ; CamGetFrame copie la derniere image
     dans le tampon du programme, qui la decode (le code d'une DLL n'est
     jamais preempte : le decodage JPEG se fait dans le programme, dans
     un fil qui cede le processeur).
  4. Commandes de l'image (GET_INFO / GET_MIN / GET_MAX / GET_RES /
     GET_DEF / GET_CUR / SET_CUR) : unite de traitement (luminosite,
     contraste, teinte, saturation, nettete, gamma, balance des blancs,
     contre-jour, gain, frequence du secteur) et terminal camera
     (exposition, mise au point, zoom), selon les bits bmControls.
  5. Debranchement : GAMEPAD.DLL arrete le flux ; UsbStrRead rend E_GONE,
     CamPoll aussi : le programme appelle CamStop, puis CamScan. }

Const
  MaxCam = 4;
  MaxMode = 64;
  MaxAlt = 16;
  NCtl = 16;
  CfgMax = 16384;
  RecSz = $1A0000;       { tampon de UsbStrRead }

  K_VIDEO = 10;

  { genres de format }
  FT_MJPEG = 1; FT_YUY2 = 2; FT_NV12 = 3; FT_RAW = 4; FT_FRAME = 5;

  E_GONE = -6; E_NOMEM = -7; E_BADARG = -8; E_BUSY = -9;
  E_NOCAM = -20; E_PROBE = -21; E_ALT = -22; E_STREAM = -23; E_NOTRUN = -24;

  { requetes de classe }
  RC_SET_CUR = $01; RC_GET_CUR = $81; RC_GET_MIN = $82; RC_GET_MAX = $83;
  RC_GET_RES = $84; RC_GET_INFO = $86; RC_GET_DEF = $87;

Type
  TMode = Record
    Fmt, FIdx, FrIdx, W, H, DefIv, NIv, MinIv, MaxIv, MaxBuf, Bpp, FourCC : LongInt;
    Iv : Array[0..7] Of LongInt;
  End;

  TAltI = Record
    Alt, Ep, WMax, Bytes, BInt, Burst, SMult : LongInt;
  End;

  TCam = Record
    Used, Hdl, Gone : LongInt;
    Vid, Pid, Speed, HostTyp, Host, Port, Addr, BcdDev : LongInt;
    Manu, Prod, Ser : String[63];
    Uvc, Clock, VcIf, VsIf, CtId, PuId, CtCtl, PuCtl, NXu : LongInt;
    BulkEp, BulkWMax, VsEp : LongInt;
    NMode : LongInt;
    Modes : Array[0..MaxMode - 1] Of TMode;
    NAlt : LongInt;
    Alts : Array[0..MaxAlt - 1] Of TAltI;
    CfgBuf, CfgLen : LongInt;           { copie du descripteur (bloc permanent) }
    { flux }
    Running, CurMode, CurIv, CurAlt, StrH, PayMax, FrameMax, ProbeLen : LongInt;
    RecBuf, AsmBuf, DoneBuf, BufCap : LongInt;
    AsmLen, AsmBad, LastFid, Synced : LongInt;
    BulkPos, BulkHi : LongInt;
    DoneLen, DoneNum, GotNum, DoneTick : LongInt;
    { compteurs }
    Frames, Dropped, Payloads, KBytes, ByteRest, Gaps, XErr, BadHdr, LastSize : LongInt;
    T0, FpsT, FpsN, Fps10, KbpsT, KbpsB, Kbps : LongInt;
    Probe : Array[0..47] Of Byte;
  End;

Var
  Cams : Array[0..MaxCam - 1] Of TCam;
  NCam, OpenCnt, Busy : LongInt;
  DInfo : Array[0..319] Of Byte;
  Tmp : Array[0..63] Of Byte;
  Dummy0 : LongInt;

Function GpOpen : LongInt; External 'GAMEPAD' Name 'GPOPEN';
Function GpClose : LongInt; External 'GAMEPAD' Name 'GPCLOSE';
Function UsbDevCount : LongInt; External 'GAMEPAD' Name 'USBDEVCOUNT';
Function UsbDevInfo(Index, PInfo : LongInt) : LongInt; External 'GAMEPAD' Name 'USBDEVINFO';
Function UsbCtl(Hdl, RT, Rq, Val, Idx, Len, PBuf : LongInt) : LongInt; External 'GAMEPAD' Name 'USBCTL';
Function UsbStrOpen(Hdl, EpAddr, Typ, WMax, BInt, XferSize : LongInt) : LongInt; External 'GAMEPAD' Name 'USBSTROPEN';
Function UsbStrRead(Sh, PBuf, Size : LongInt) : LongInt; External 'GAMEPAD' Name 'USBSTRREAD';
Function UsbStrInfo(Sh, PInfo : LongInt) : LongInt; External 'GAMEPAD' Name 'USBSTRINFO';
Function UsbStrClose(Sh : LongInt) : LongInt; External 'GAMEPAD' Name 'USBSTRCLOSE';
Function UsbPoll : LongInt; External 'GAMEPAD' Name 'USBPOLL';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ --- acces a la memoire par adresse --- }

Function RdB(A : LongInt) : LongInt; Register;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt); Register;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function RdW(A : LongInt) : LongInt; Register;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdL(A : LongInt) : LongInt; Register;
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt); Register;
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure FillB(A, N, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, V);
End;

Procedure MoveB(S, D, N : LongInt);
Type PB = ^Byte;
Var PS, PD : PB;
Begin
  If (N <= 0) Or (S = 0) Or (D = 0) Then Exit;
  PS := Pointer(S);
  PD := Pointer(D);
  Move(PS^, PD^, N);
End;

Procedure PutStr(A : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max - 1 Then S := Copy(S, 1, Max - 1);
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetStr(A, Max : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  For K := 0 To Max - 1 Do
  Begin
    C := RdB(A + K);
    If C = 0 Then Break;
    If Length(S) < 63 Then S := S + Chr(C);
  End;
  GetStr := S;
End;

Function Ticks : LongInt;
Begin
  Ticks := KGetTickCount;
End;

{ bloc permanent (jamais libere : garde par la camera et reutilise) }
Function PermAlloc(Size : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := KTaskCtl(19, Size + 4096, 0, 0);
  If A <> 0 Then A := (A + 4095) And Not 4095;
  PermAlloc := A;
End;

{ ==================================================================== }
{ Analyse des descripteurs                                              }
{ ==================================================================== }

Procedure AddMode(C, Fmt, FIdx, FourCC, Bpp, A, L, Sub : LongInt);
Var M, K, N, Ofs : LongInt;
Begin
  If Cams[C].NMode >= MaxMode Then Exit;
  M := Cams[C].NMode;
  FillB(LongInt(@Cams[C].Modes[M]), SizeOf(TMode), 0);
  Cams[C].Modes[M].Fmt := Fmt;
  Cams[C].Modes[M].FIdx := FIdx;
  Cams[C].Modes[M].FourCC := FourCC;
  Cams[C].Modes[M].Bpp := Bpp;
  Cams[C].Modes[M].FrIdx := RdB(A + 3);
  Cams[C].Modes[M].W := RdW(A + 5);
  Cams[C].Modes[M].H := RdW(A + 7);
  If Sub = $11 Then
  Begin
    { FRAME_FRAME_BASED : pas de dwMaxVideoFrameBufferSize }
    Cams[C].Modes[M].DefIv := RdL(A + 17);
    N := RdB(A + 21);
    Ofs := 26;
  End
  Else
  Begin
    Cams[C].Modes[M].MaxBuf := RdL(A + 17);
    Cams[C].Modes[M].DefIv := RdL(A + 21);
    N := RdB(A + 25);
    Ofs := 26;
  End;
  Cams[C].Modes[M].NIv := N;
  If N = 0 Then
  Begin
    { intervalle continu : min, max, pas }
    If L >= Ofs + 8 Then
    Begin
      Cams[C].Modes[M].MinIv := RdL(A + Ofs);
      Cams[C].Modes[M].MaxIv := RdL(A + Ofs + 4);
    End;
  End
  Else
  Begin
    Cams[C].Modes[M].MinIv := $7FFFFFFF;
    For K := 0 To N - 1 Do
      If Ofs + K * 4 + 4 <= L Then
      Begin
        If K <= 7 Then Cams[C].Modes[M].Iv[K] := RdL(A + Ofs + K * 4);
        If RdL(A + Ofs + K * 4) < Cams[C].Modes[M].MinIv Then Cams[C].Modes[M].MinIv := RdL(A + Ofs + K * 4);
        If RdL(A + Ofs + K * 4) > Cams[C].Modes[M].MaxIv Then Cams[C].Modes[M].MaxIv := RdL(A + Ofs + K * 4);
      End;
    If N > 8 Then Cams[C].Modes[M].NIv := 8;
  End;
  If Cams[C].Modes[M].DefIv = 0 Then Cams[C].Modes[M].DefIv := Cams[C].Modes[M].MinIv;
  Inc(Cams[C].NMode);
End;

Procedure ParseCfg(C : LongInt);
Var
  B, Tot, P, L, T, CurIf, CurAlt, CurCls, CurSub, Sub, K, V : LongInt;
  FmtT, FmtIdx, FourCC, Bpp, Ep, Attr : LongInt;
Begin
  B := Cams[C].CfgBuf; Tot := Cams[C].CfgLen;
  Cams[C].VcIf := -1; Cams[C].VsIf := -1; Cams[C].CtId := 0; Cams[C].PuId := 0;
  Cams[C].CtCtl := 0; Cams[C].PuCtl := 0; Cams[C].NXu := 0; Cams[C].Uvc := 0; Cams[C].Clock := 0;
  Cams[C].BulkEp := 0; Cams[C].BulkWMax := 0; Cams[C].VsEp := 0;
  Cams[C].NMode := 0; Cams[C].NAlt := 0;
  CurIf := -1; CurAlt := 0; CurCls := 0; CurSub := 0;
  FmtT := 0; FmtIdx := 0; FourCC := 0; Bpp := 0;
  P := 0;
  While P + 2 <= Tot Do
  Begin
    L := RdB(B + P); T := RdB(B + P + 1);
    If (L < 2) Or (P + L > Tot) Then Break;
    If (T = 4) And (L >= 9) Then
    Begin
      CurIf := RdB(B + P + 2); CurAlt := RdB(B + P + 3);
      CurCls := RdB(B + P + 5); CurSub := RdB(B + P + 6);
      If (CurCls = $0E) And (CurSub = 1) And (Cams[C].VcIf < 0) Then Cams[C].VcIf := CurIf;
      If (CurCls = $0E) And (CurSub = 2) And (Cams[C].VsIf < 0) Then Cams[C].VsIf := CurIf;
    End
    Else If (T = $24) And (CurCls = $0E) And (L >= 3) Then
    Begin
      Sub := RdB(B + P + 2);
      If (CurSub = 1) And (CurIf = Cams[C].VcIf) Then
      Begin
        If (Sub = 1) And (L >= 11) Then
        Begin
          Cams[C].Uvc := RdW(B + P + 3);
          Cams[C].Clock := RdL(B + P + 7);
        End
        Else If (Sub = 2) And (L >= 15) And (RdW(B + P + 4) = $0201) And (Cams[C].CtId = 0) Then
        Begin
          Cams[C].CtId := RdB(B + P + 3);
          V := 0;
          For K := 0 To RdB(B + P + 14) - 1 Do
            If (K < 3) And (15 + K < L) Then V := V Or (RdB(B + P + 15 + K) Shl (K * 8));
          Cams[C].CtCtl := V;
        End
        Else If (Sub = 5) And (L >= 8) And (Cams[C].PuId = 0) Then
        Begin
          Cams[C].PuId := RdB(B + P + 3);
          V := 0;
          For K := 0 To RdB(B + P + 7) - 1 Do
            If (K < 3) And (8 + K < L) Then V := V Or (RdB(B + P + 8 + K) Shl (K * 8));
          Cams[C].PuCtl := V;
        End
        Else If Sub = 6 Then Inc(Cams[C].NXu);
      End
      Else If (CurSub = 2) And (CurIf = Cams[C].VsIf) Then
      Begin
        If (Sub = 1) And (L >= 7) Then Cams[C].VsEp := RdB(B + P + 6)
        Else If (Sub = 6) And (L >= 11) Then
        Begin
          FmtT := FT_MJPEG; FmtIdx := RdB(B + P + 3); FourCC := $47504A4D; Bpp := 0;
        End
        Else If (Sub = 4) And (L >= 27) Then
        Begin
          FmtIdx := RdB(B + P + 3);
          FourCC := RdL(B + P + 5);
          Bpp := RdB(B + P + 21);
          If FourCC = $32595559 Then FmtT := FT_YUY2         { 'YUY2' }
          Else If FourCC = $3231564E Then FmtT := FT_NV12    { 'NV12' }
          Else FmtT := FT_RAW;
        End
        Else If (Sub = $10) And (L >= 28) Then
        Begin
          FmtT := FT_FRAME; FmtIdx := RdB(B + P + 3); FourCC := RdL(B + P + 5); Bpp := RdB(B + P + 21);
        End
        Else If ((Sub = 7) Or (Sub = 5)) And (L >= 26) And (FmtT <> 0) Then
          AddMode(C, FmtT, FmtIdx, FourCC, Bpp, B + P, L, Sub)
        Else If (Sub = $11) And (L >= 26) And (FmtT = FT_FRAME) Then
          AddMode(C, FmtT, FmtIdx, FourCC, Bpp, B + P, L, Sub);
      End;
    End
    Else If (T = 5) And (L >= 7) And (CurIf = Cams[C].VsIf) And (CurCls = $0E) Then
    Begin
      Ep := RdB(B + P + 2); Attr := RdB(B + P + 3) And 3;
      If (Ep And $80) <> 0 Then
      Begin
        If (Attr = 1) And (CurAlt > 0) And (Cams[C].NAlt < MaxAlt) Then
        Begin
          K := Cams[C].NAlt;
          Cams[C].Alts[K].Alt := CurAlt;
          Cams[C].Alts[K].Ep := Ep;
          Cams[C].Alts[K].WMax := RdW(B + P + 4);
          Cams[C].Alts[K].BInt := RdB(B + P + 6);
          Cams[C].Alts[K].Burst := 0; Cams[C].Alts[K].SMult := 0;
          V := Cams[C].Alts[K].WMax;
          Cams[C].Alts[K].Bytes := (V And $7FF) * (((V Shr 11) And 3) + 1);
          Inc(Cams[C].NAlt);
        End
        Else If (Attr = 2) And (CurAlt = 0) Then
        Begin
          Cams[C].BulkEp := Ep;
          Cams[C].BulkWMax := RdW(B + P + 4);
        End;
      End;
    End
    Else If (T = $30) And (L >= 4) And (CurIf = Cams[C].VsIf) And (Cams[C].NAlt > 0) Then
    Begin
      { compagnon SuperSpeed du dernier point d'acces }
      K := Cams[C].NAlt - 1;
      If Cams[C].Alts[K].Alt = CurAlt Then
      Begin
        Cams[C].Alts[K].Burst := RdB(B + P + 2);
        Cams[C].Alts[K].SMult := RdB(B + P + 3) And 3;
        Cams[C].Alts[K].Bytes := (Cams[C].Alts[K].WMax And $7FF) * (Cams[C].Alts[K].Burst + 1) * (Cams[C].Alts[K].SMult + 1);
      End;
    End;
    P := P + L;
  End;
End;

{ lire la configuration d'une camera (fiche deja remplie) }
Function LoadCam(C : LongInt) : Boolean;
Var R, Tot : LongInt;
Begin
  LoadCam := False;
  If Cams[C].CfgBuf = 0 Then Cams[C].CfgBuf := PermAlloc(CfgMax);
  If Cams[C].CfgBuf = 0 Then Exit;
  R := UsbCtl(Cams[C].Hdl, $80, 6, $0200, 0, 9, Cams[C].CfgBuf);
  If R < 4 Then Exit;
  Tot := RdW(Cams[C].CfgBuf + 2);
  If Tot > CfgMax Then Tot := CfgMax;
  R := UsbCtl(Cams[C].Hdl, $80, 6, $0200, 0, Tot, Cams[C].CfgBuf);
  If R < 9 Then Exit;
  Cams[C].CfgLen := R;
  ParseCfg(C);
  LoadCam := (Cams[C].VcIf >= 0) And (Cams[C].VsIf >= 0);
End;

{ ==================================================================== }
{ Recherche des cameras                                                 }
{ ==================================================================== }

Procedure StopCam(C : LongInt); Forward;

Function CamScan : LongInt;
Var D, H, C, K, N, J, A1, A2, Cap : LongInt; Found : Boolean;
Begin
  If OpenCnt = 0 Then
  Begin
    CamScan := 0;
    Exit;
  End;
  If UsbPoll < 0 Then;
  { cameras disparues (arretees) : retirer et tasser la liste }
  C := 0;
  While C < NCam Do
  Begin
    Found := False;
    For D := 0 To UsbDevCount - 1 Do
      If UsbDevInfo(D, LongInt(@DInfo)) = Cams[C].Hdl Then Found := True;
    If Not Found Then Cams[C].Gone := 1;
    If (Cams[C].Gone <> 0) And (Cams[C].Running = 0) Then
    Begin
      { garder les blocs permanents de la camera retiree pour la suivante }
      K := Cams[C].CfgBuf; N := Cams[C].RecBuf;
      A1 := Cams[C].AsmBuf; A2 := Cams[C].DoneBuf; Cap := Cams[C].BufCap;
      For J := C To NCam - 2 Do Cams[J] := Cams[J + 1];
      Dec(NCam);
      Cams[NCam].Used := 0;
      Cams[NCam].CfgBuf := K; Cams[NCam].RecBuf := N;
      Cams[NCam].AsmBuf := A1; Cams[NCam].DoneBuf := A2; Cams[NCam].BufCap := Cap;
    End
    Else Inc(C);
  End;
  { nouvelles cameras }
  For D := 0 To UsbDevCount - 1 Do
  Begin
    H := UsbDevInfo(D, LongInt(@DInfo));
    If (H <> 0) And (RdL(LongInt(@DInfo) + 40) = K_VIDEO) And (NCam < MaxCam) Then
    Begin
      Found := False;
      For C := 0 To NCam - 1 Do
        If Cams[C].Hdl = H Then Found := True;
      If Not Found Then
      Begin
        C := NCam;
        K := Cams[C].CfgBuf; N := Cams[C].RecBuf;
        A1 := Cams[C].AsmBuf; A2 := Cams[C].DoneBuf; Cap := Cams[C].BufCap;
        FillB(LongInt(@Cams[C]), SizeOf(TCam), 0);
        Cams[C].CfgBuf := K; Cams[C].RecBuf := N;
        Cams[C].AsmBuf := A1; Cams[C].DoneBuf := A2; Cams[C].BufCap := Cap;
        Cams[C].Hdl := H;
        Cams[C].Host := RdL(LongInt(@DInfo) + 4);
        Cams[C].Port := RdL(LongInt(@DInfo) + 8);
        Cams[C].Addr := RdL(LongInt(@DInfo) + 12);
        Cams[C].Speed := RdL(LongInt(@DInfo) + 16);
        Cams[C].Vid := RdL(LongInt(@DInfo) + 20);
        Cams[C].Pid := RdL(LongInt(@DInfo) + 24);
        Cams[C].BcdDev := RdL(LongInt(@DInfo) + 32);
        Cams[C].HostTyp := RdL(LongInt(@DInfo) + 56);
        Cams[C].Manu := GetStr(LongInt(@DInfo) + 64, 64);
        Cams[C].Prod := GetStr(LongInt(@DInfo) + 128, 64);
        Cams[C].Ser := GetStr(LongInt(@DInfo) + 192, 64);
        Cams[C].CurMode := -1;
        If LoadCam(C) Then
        Begin
          Cams[C].Used := 1;
          Inc(NCam);
        End;
      End;
    End;
  End;
  CamScan := NCam;
End;

Function CamOpen : LongInt;
Begin
  If OpenCnt = 0 Then
  Begin
    If GpOpen < 0 Then
    Begin
      CamOpen := E_BUSY;
      Exit;
    End;
  End;
  Inc(OpenCnt);
  CamOpen := CamScan;
End;

Function CamClose : LongInt;
Var C : LongInt;
Begin
  CamClose := 0;
  If OpenCnt <= 0 Then Exit;
  Dec(OpenCnt);
  If OpenCnt = 0 Then
  Begin
    For C := 0 To NCam - 1 Do
      If Cams[C].Running <> 0 Then StopCam(C);
    If GpClose < 0 Then;
  End;
End;

Function CamCount : LongInt;
Begin
  CamCount := NCam;
End;

Function ValidCam(Index : LongInt) : Boolean;
Begin
  ValidCam := (Index >= 0) And (Index < NCam) And (Cams[Index].Used <> 0);
End;

{ fiche d'une camera (512 octets) }
Function CamInfo(Index, PInfo : LongInt) : LongInt;
Var C : LongInt;
Begin
  CamInfo := E_NOCAM;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 512, 0);
  If Not ValidCam(Index) Then Exit;
  C := Index;
  WrL(PInfo, Cams[C].Hdl);
  WrL(PInfo + 4, Cams[C].Vid);
  WrL(PInfo + 8, Cams[C].Pid);
  WrL(PInfo + 12, Cams[C].Speed);
  WrL(PInfo + 16, Cams[C].HostTyp);
  WrL(PInfo + 20, Cams[C].Uvc);
  WrL(PInfo + 24, Cams[C].Clock);
  WrL(PInfo + 28, Cams[C].VcIf);
  WrL(PInfo + 32, Cams[C].VsIf);
  WrL(PInfo + 36, Cams[C].NMode);
  WrL(PInfo + 40, Cams[C].NAlt);
  If Cams[C].BulkEp <> 0 Then WrL(PInfo + 44, 1);
  If Cams[C].BulkEp <> 0 Then WrL(PInfo + 48, Cams[C].BulkEp) Else WrL(PInfo + 48, Cams[C].VsEp);
  WrL(PInfo + 52, Cams[C].CtId);
  WrL(PInfo + 56, Cams[C].PuId);
  WrL(PInfo + 60, Cams[C].CtCtl);
  WrL(PInfo + 64, Cams[C].PuCtl);
  WrL(PInfo + 68, Cams[C].Running);
  WrL(PInfo + 72, Cams[C].CurMode);
  WrL(PInfo + 76, Cams[C].CurIv);
  WrL(PInfo + 80, Cams[C].CurAlt);
  WrL(PInfo + 84, Cams[C].PayMax);
  WrL(PInfo + 88, Cams[C].FrameMax);
  WrL(PInfo + 92, Cams[C].CfgLen);
  WrL(PInfo + 96, Cams[C].Host);
  WrL(PInfo + 100, Cams[C].Port);
  WrL(PInfo + 104, Cams[C].Addr);
  WrL(PInfo + 108, Cams[C].BcdDev);
  WrL(PInfo + 112, Cams[C].NXu);
  WrL(PInfo + 116, Cams[C].ProbeLen);
  WrL(PInfo + 120, Cams[C].Gone);
  PutStr(PInfo + 128, Cams[C].Manu, 64);
  PutStr(PInfo + 192, Cams[C].Prod, 64);
  PutStr(PInfo + 256, Cams[C].Ser, 64);
  MoveB(LongInt(@Cams[C].Probe), PInfo + 320, 48);
  CamInfo := 0;
End;

Function CamModeCount(Index : LongInt) : LongInt;
Begin
  If ValidCam(Index) Then CamModeCount := Cams[Index].NMode Else CamModeCount := 0;
End;

{ mode (64 octets) : +0 genre, +4 format, +8 image, +12 largeur, +16
  hauteur, +20 intervalle par defaut, +24 nombre d'intervalles (0 :
  continu), +28 min, +32 max, +36 taille maximale, +40 bits par point,
  +44 FourCC, +48 intervalles 0 a 3 }
Function CamMode(Index, M, PInfo : LongInt) : LongInt;
Var K : LongInt;
Begin
  CamMode := E_BADARG;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 64, 0);
  If Not ValidCam(Index) Then Exit;
  If (M < 0) Or (M >= Cams[Index].NMode) Then Exit;
  WrL(PInfo, Cams[Index].Modes[M].Fmt);
  WrL(PInfo + 4, Cams[Index].Modes[M].FIdx);
  WrL(PInfo + 8, Cams[Index].Modes[M].FrIdx);
  WrL(PInfo + 12, Cams[Index].Modes[M].W);
  WrL(PInfo + 16, Cams[Index].Modes[M].H);
  WrL(PInfo + 20, Cams[Index].Modes[M].DefIv);
  WrL(PInfo + 24, Cams[Index].Modes[M].NIv);
  WrL(PInfo + 28, Cams[Index].Modes[M].MinIv);
  WrL(PInfo + 32, Cams[Index].Modes[M].MaxIv);
  WrL(PInfo + 36, Cams[Index].Modes[M].MaxBuf);
  WrL(PInfo + 40, Cams[Index].Modes[M].Bpp);
  WrL(PInfo + 44, Cams[Index].Modes[M].FourCC);
  For K := 0 To 3 Do WrL(PInfo + 48 + K * 4, Cams[Index].Modes[M].Iv[K]);
  CamMode := 0;
End;

Function CamAltCount(Index : LongInt) : LongInt;
Begin
  If ValidCam(Index) Then CamAltCount := Cams[Index].NAlt Else CamAltCount := 0;
End;

{ reglage de bande (32 octets) : +0 reglage, +4 point d'acces, +8
  wMaxPacketSize, +12 octets par intervalle, +16 bInterval, +20 bMaxBurst,
  +24 Mult SuperSpeed }
Function CamAlt(Index, A, PInfo : LongInt) : LongInt;
Begin
  CamAlt := E_BADARG;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 32, 0);
  If Not ValidCam(Index) Then Exit;
  If (A < 0) Or (A >= Cams[Index].NAlt) Then Exit;
  WrL(PInfo, Cams[Index].Alts[A].Alt);
  WrL(PInfo + 4, Cams[Index].Alts[A].Ep);
  WrL(PInfo + 8, Cams[Index].Alts[A].WMax);
  WrL(PInfo + 12, Cams[Index].Alts[A].Bytes);
  WrL(PInfo + 16, Cams[Index].Alts[A].BInt);
  WrL(PInfo + 20, Cams[Index].Alts[A].Burst);
  WrL(PInfo + 24, Cams[Index].Alts[A].SMult);
  CamAlt := 0;
End;

Function CamDesc(Index, PBuf, Size : LongInt) : LongInt;
Var N : LongInt;
Begin
  CamDesc := E_NOCAM;
  If Not ValidCam(Index) Then Exit;
  N := Cams[Index].CfgLen;
  If N > Size Then N := Size;
  If (PBuf <> 0) And (N > 0) Then MoveB(Cams[Index].CfgBuf, PBuf, N);
  CamDesc := N;
End;

{ ==================================================================== }
{ Flux video                                                            }
{ ==================================================================== }

Function VsCtl(C, Rq, Sel, Len, PBuf : LongInt) : LongInt;
Var RT : LongInt;
Begin
  If (Rq And $80) <> 0 Then RT := $A1 Else RT := $21;
  VsCtl := UsbCtl(Cams[C].Hdl, RT, Rq, Sel Shl 8, Cams[C].VsIf, Len, PBuf);
End;

{ PROBE (SET_CUR, GET_CUR) puis COMMIT }
Function Negotiate(C, M, Iv, Len : LongInt) : LongInt;
Var P, R : LongInt;
Begin
  P := LongInt(@Cams[C].Probe);
  FillB(P, 48, 0);
  WrB(P, 1);                                  { bmHint : dwFrameInterval }
  WrB(P + 2, Cams[C].Modes[M].FIdx);
  WrB(P + 3, Cams[C].Modes[M].FrIdx);
  WrL(P + 4, Iv);
  R := VsCtl(C, RC_SET_CUR, 1, Len, P);
  If R < 0 Then
  Begin
    Negotiate := R;
    Exit;
  End;
  R := VsCtl(C, RC_GET_CUR, 1, Len, P);
  If R < 26 Then
  Begin
    If R >= 0 Then R := E_PROBE;
    Negotiate := R;
    Exit;
  End;
  R := VsCtl(C, RC_SET_CUR, 2, Len, P);
  If R < 0 Then
  Begin
    Negotiate := R;
    Exit;
  End;
  Negotiate := 0;
End;

Procedure ResetAsm(C : LongInt);
Begin
  Cams[C].AsmLen := 0; Cams[C].AsmBad := 0; Cams[C].LastFid := -1; Cams[C].Synced := 0;
  Cams[C].BulkPos := 0; Cams[C].BulkHi := 0;
End;

Procedure StopCam(C : LongInt);
Var R : LongInt;
Begin
  If Cams[C].StrH > 0 Then R := UsbStrClose(Cams[C].StrH);
  Cams[C].StrH := 0;
  If (Cams[C].Gone = 0) And (Cams[C].CurAlt > 0) Then
    R := UsbCtl(Cams[C].Hdl, $01, 11, 0, Cams[C].VsIf, 0, 0);
  Cams[C].Running := 0;
  Cams[C].CurAlt := 0;
End;

Function CamStop(Index : LongInt) : LongInt;
Begin
  CamStop := E_NOCAM;
  If Not ValidCam(Index) Then Exit;
  If Busy <> 0 Then
  Begin
    CamStop := E_BUSY;
    Exit;
  End;
  Busy := 1;
  If Cams[Index].Running <> 0 Then StopCam(Index);
  Busy := 0;
  CamStop := 0;
End;

{ Mode : indice dans la liste des modes ; Iv : intervalle (100 ns), 0 :
  intervalle par defaut du mode }
Function CamStart(Index, Mode, Iv : LongInt) : LongInt;
Var C, R, Len, Need, A, Best, K, W, Sz : LongInt;
Begin
  CamStart := E_NOCAM;
  If Not ValidCam(Index) Then Exit;
  C := Index;
  If Cams[C].Gone <> 0 Then
  Begin
    CamStart := E_GONE;
    Exit;
  End;
  If (Mode < 0) Or (Mode >= Cams[C].NMode) Then
  Begin
    CamStart := E_BADARG;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    CamStart := E_BUSY;
    Exit;
  End;
  Busy := 1;
  If Cams[C].Running <> 0 Then StopCam(C);
  If Iv <= 0 Then Iv := Cams[C].Modes[Mode].DefIv;
  { longueur de la structure de negociation selon la version UVC }
  If Cams[C].Uvc >= $0150 Then Len := 48
  Else If Cams[C].Uvc >= $0110 Then Len := 34
  Else Len := 26;
  R := Negotiate(C, Mode, Iv, Len);
  If (R < 0) And (Len > 26) Then
  Begin
    Len := 26;
    R := Negotiate(C, Mode, Iv, Len);
  End;
  If R < 0 Then
  Begin
    Busy := 0;
    CamStart := E_PROBE;
    Exit;
  End;
  Cams[C].ProbeLen := Len;
  Cams[C].FrameMax := RdL(LongInt(@Cams[C].Probe) + 18);
  Cams[C].PayMax := RdL(LongInt(@Cams[C].Probe) + 22);
  Cams[C].CurMode := Mode;
  Cams[C].CurIv := RdL(LongInt(@Cams[C].Probe) + 4);
  If Cams[C].CurIv = 0 Then Cams[C].CurIv := Iv;
  { tampons : enregistrements du flux, image en cours, derniere image }
  If Cams[C].RecBuf = 0 Then Cams[C].RecBuf := PermAlloc(RecSz);
  W := Cams[C].Modes[Mode].W * Cams[C].Modes[Mode].H * 2;
  Need := Cams[C].FrameMax;
  If Cams[C].Modes[Mode].MaxBuf > Need Then Need := Cams[C].Modes[Mode].MaxBuf;
  If W > Need Then Need := W;
  If Need < 65536 Then Need := 65536;
  If Need > 8388608 Then Need := 8388608;
  Need := (Need + 65535) And Not 65535;
  If Need > Cams[C].BufCap Then
  Begin
    Cams[C].AsmBuf := PermAlloc(Need);
    Cams[C].DoneBuf := PermAlloc(Need);
    If (Cams[C].AsmBuf <> 0) And (Cams[C].DoneBuf <> 0) Then Cams[C].BufCap := Need
    Else Cams[C].BufCap := 0;
  End;
  If (Cams[C].RecBuf = 0) Or (Cams[C].BufCap = 0) Then
  Begin
    Busy := 0;
    CamStart := E_NOMEM;
    Exit;
  End;
  ResetAsm(C);
  Cams[C].DoneLen := 0; Cams[C].DoneNum := 0; Cams[C].GotNum := 0;
  Cams[C].Frames := 0; Cams[C].Dropped := 0; Cams[C].Payloads := 0; Cams[C].KBytes := 0;
  Cams[C].ByteRest := 0; Cams[C].Gaps := 0; Cams[C].XErr := 0; Cams[C].BadHdr := 0;
  Cams[C].LastSize := 0; Cams[C].Fps10 := 0; Cams[C].Kbps := 0;
  Cams[C].T0 := Ticks; Cams[C].FpsT := Cams[C].T0; Cams[C].FpsN := 0;
  Cams[C].KbpsT := Cams[C].T0; Cams[C].KbpsB := 0;
  If Cams[C].BulkEp <> 0 Then
  Begin
    { camera en bloc : pas de reglage de remplacement }
    Cams[C].CurAlt := 0;
    R := UsbStrOpen(Cams[C].Hdl, Cams[C].BulkEp, 2, Cams[C].BulkWMax, 0, Cams[C].PayMax);
  End
  Else
  Begin
    { plus petit reglage qui suffit a dwMaxPayloadTransferSize }
    Best := -1;
    For K := 0 To Cams[C].NAlt - 1 Do
    Begin
      Sz := Cams[C].Alts[K].Bytes;
      If (Cams[C].HostTyp = 3) And (Sz > 3072) Then Continue;
      If (Sz >= Cams[C].PayMax) And (Cams[C].PayMax > 0) Then
      Begin
        If (Best < 0) Or (Sz < Cams[C].Alts[Best].Bytes) Then Best := K;
      End;
    End;
    If Best < 0 Then
      For K := 0 To Cams[C].NAlt - 1 Do
      Begin
        Sz := Cams[C].Alts[K].Bytes;
        If (Cams[C].HostTyp = 3) And (Sz > 3072) Then Continue;
        If (Best < 0) Or (Sz > Cams[C].Alts[Best].Bytes) Then Best := K;
      End;
    If Best < 0 Then
    Begin
      Busy := 0;
      CamStart := E_ALT;
      Exit;
    End;
    A := Best;
    R := UsbCtl(Cams[C].Hdl, $01, 11, Cams[C].Alts[A].Alt, Cams[C].VsIf, 0, 0);
    If R < 0 Then
    Begin
      Busy := 0;
      CamStart := E_ALT;
      Exit;
    End;
    Cams[C].CurAlt := Cams[C].Alts[A].Alt;
    R := UsbStrOpen(Cams[C].Hdl, Cams[C].Alts[A].Ep, 1,
                    Cams[C].Alts[A].WMax Or (Cams[C].Alts[A].Burst Shl 16) Or (Cams[C].Alts[A].SMult Shl 24),
                    Cams[C].Alts[A].BInt, 0);
  End;
  If R <= 0 Then
  Begin
    If Cams[C].CurAlt > 0 Then K := UsbCtl(Cams[C].Hdl, $01, 11, 0, Cams[C].VsIf, 0, 0);
    Cams[C].CurAlt := 0;
    Busy := 0;
    If R = 0 Then R := E_STREAM;
    CamStart := R;
    Exit;
  End;
  Cams[C].StrH := R;
  Cams[C].Running := 1;
  Busy := 0;
  CamStart := 0;
End;

{ fin d'une image : la garder si elle est entiere }
Procedure FrameEnd(C : LongInt);
Var M, Ok, T, X : LongInt;
Begin
  If Cams[C].AsmLen = 0 Then
  Begin
    Cams[C].AsmBad := 0;
    Exit;
  End;
  If Cams[C].Synced = 0 Then
  Begin
    { premiere image prise en cours de route : jetee }
    Cams[C].Synced := 1;
    Cams[C].AsmLen := 0; Cams[C].AsmBad := 0;
    Exit;
  End;
  M := Cams[C].CurMode;
  Ok := 1;
  If Cams[C].AsmBad <> 0 Then Ok := 0
  Else If Cams[C].Modes[M].Fmt = FT_MJPEG Then
  Begin
    If (RdB(Cams[C].AsmBuf) <> $FF) Or (RdB(Cams[C].AsmBuf + 1) <> $D8) Then Ok := 0;
  End
  Else If Cams[C].Modes[M].Fmt = FT_YUY2 Then
  Begin
    If Cams[C].AsmLen < Cams[C].Modes[M].W * Cams[C].Modes[M].H * 2 Then Ok := 0;
  End
  Else If Cams[C].Modes[M].Fmt = FT_NV12 Then
  Begin
    If Cams[C].AsmLen < (Cams[C].Modes[M].W * Cams[C].Modes[M].H * 3) Div 2 Then Ok := 0;
  End;
  If Ok <> 0 Then
  Begin
    X := Cams[C].DoneBuf; Cams[C].DoneBuf := Cams[C].AsmBuf; Cams[C].AsmBuf := X;
    Cams[C].DoneLen := Cams[C].AsmLen;
    Cams[C].LastSize := Cams[C].AsmLen;
    Inc(Cams[C].DoneNum);
    Inc(Cams[C].Frames);
    Inc(Cams[C].FpsN);
    T := Ticks;
    Cams[C].DoneTick := T;
  End
  Else Inc(Cams[C].Dropped);
  Cams[C].AsmLen := 0; Cams[C].AsmBad := 0;
End;

Procedure AddData(C, A, N : LongInt);
Begin
  If N <= 0 Then Exit;
  If Cams[C].AsmLen + N <= Cams[C].BufCap Then
  Begin
    MoveB(A, Cams[C].AsmBuf + Cams[C].AsmLen, N);
    Cams[C].AsmLen := Cams[C].AsmLen + N;
  End
  Else Cams[C].AsmBad := 1;
End;

{ en-tete UVC d'une charge utile ; rend sa longueur, ou -1 }
Function PayHead(C, A, L : LongInt) : LongInt;
Var HL, HI, Fid : LongInt;
Begin
  PayHead := -1;
  If L < 2 Then Exit;
  HL := RdB(A); HI := RdB(A + 1);
  If (HL < 2) Or (HL > L) Or ((HI And $80) = 0) Then
  Begin
    Inc(Cams[C].BadHdr);
    Exit;
  End;
  Inc(Cams[C].Payloads);
  Fid := HI And 1;
  If (Cams[C].LastFid >= 0) And (Fid <> Cams[C].LastFid) And (Cams[C].AsmLen > 0) Then FrameEnd(C);
  If (Cams[C].LastFid >= 0) And (Fid <> Cams[C].LastFid) And (Cams[C].Synced = 0) Then Cams[C].Synced := 1;
  Cams[C].LastFid := Fid;
  If (HI And $40) <> 0 Then
  Begin
    Cams[C].AsmBad := 1;
    Inc(Cams[C].XErr);
  End;
  PayHead := HL;
End;

{ un paquet (enregistrement de UsbStrRead) }
Procedure Packet(C, A, L, St, Short : LongInt);
Var HL, HI : LongInt;
Begin
  If St = 2 Then
  Begin
    Cams[C].AsmBad := 1;
    Inc(Cams[C].Gaps);
    Exit;
  End;
  If St <> 0 Then
  Begin
    Cams[C].AsmBad := 1;
    Inc(Cams[C].XErr);
    Cams[C].BulkPos := 0;
    Exit;
  End;
  Cams[C].ByteRest := Cams[C].ByteRest + L;
  If Cams[C].ByteRest >= 1024 Then
  Begin
    Cams[C].KBytes := Cams[C].KBytes + Cams[C].ByteRest Div 1024;
    Cams[C].KbpsB := Cams[C].KbpsB + Cams[C].ByteRest Div 1024;
    Cams[C].ByteRest := Cams[C].ByteRest Mod 1024;
  End;
  If Cams[C].BulkEp = 0 Then
  Begin
    { isochrone : un paquet = une charge utile }
    HL := PayHead(C, A, L);
    If HL < 0 Then Exit;
    HI := RdB(A + 1);
    AddData(C, A + HL, L - HL);
    If (HI And 2) <> 0 Then FrameEnd(C);
  End
  Else
  Begin
    { en bloc : la charge utile s'etend sur plusieurs paquets }
    If Cams[C].BulkPos = 0 Then
    Begin
      HL := PayHead(C, A, L);
      If HL < 0 Then
      Begin
        If Short = 0 Then Cams[C].BulkPos := L;
        Exit;
      End;
      Cams[C].BulkHi := RdB(A + 1);
      AddData(C, A + HL, L - HL);
    End
    Else AddData(C, A, L);
    Cams[C].BulkPos := Cams[C].BulkPos + L;
    If (Short <> 0) Or ((Cams[C].PayMax > 0) And (Cams[C].BulkPos >= Cams[C].PayMax)) Then
    Begin
      If (Cams[C].BulkHi And 2) <> 0 Then FrameEnd(C);
      Cams[C].BulkPos := 0;
    End;
  End;
End;

{ recueillir le flux ; rend le nombre d'images pretes (non lues) }
Function CamPoll(Index : LongInt) : LongInt;
Var C, N, P, E, H, L, T, Loops : LongInt;
Begin
  CamPoll := E_NOCAM;
  If Not ValidCam(Index) Then Exit;
  C := Index;
  If Cams[C].Running = 0 Then
  Begin
    CamPoll := E_NOTRUN;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    CamPoll := 0;
    Exit;
  End;
  Busy := 1;
  Loops := 0;
  Repeat
    N := UsbStrRead(Cams[C].StrH, Cams[C].RecBuf, RecSz);
    If N < 0 Then
    Begin
      If N = E_GONE Then Cams[C].Gone := 1;
      Busy := 0;
      CamPoll := N;
      Exit;
    End;
    P := Cams[C].RecBuf; E := P + N;
    While P + 4 <= E Do
    Begin
      H := RdL(P);
      L := H And $FFFF;
      Packet(C, P + 4, L, (H Shr 16) And 255, (H Shr 24) And 1);
      P := P + 4 + ((L + 3) And Not 3);
    End;
    Inc(Loops);
  Until (N < RecSz Div 2) Or (Loops >= 4);
  T := Ticks;
  If T - Cams[C].FpsT >= 1000 Then
  Begin
    Cams[C].Fps10 := (Cams[C].FpsN * 10000) Div (T - Cams[C].FpsT);
    Cams[C].FpsN := 0;
    Cams[C].FpsT := T;
    Cams[C].Kbps := (Cams[C].KbpsB * 1000) Div (T - Cams[C].KbpsT);
    Cams[C].KbpsB := 0;
    Cams[C].KbpsT := T;
  End;
  Busy := 0;
  CamPoll := Cams[C].DoneNum - Cams[C].GotNum;
End;

{ copier la derniere image complete ; PInfo (32 octets) : +0 longueur,
  +4 genre, +8 largeur, +12 hauteur, +16 numero, +20 instant (ms) ;
  rend la longueur, 0 sans nouvelle image, < 0 : tampon trop petit (- la
  taille necessaire) }
Function CamGetFrame(Index, PBuf, Size, PInfo : LongInt) : LongInt;
Var C, M : LongInt;
Begin
  CamGetFrame := E_NOCAM;
  If Not ValidCam(Index) Then Exit;
  C := Index;
  CamGetFrame := 0;
  If (Cams[C].DoneNum = Cams[C].GotNum) Or (Cams[C].DoneLen = 0) Then Exit;
  If Cams[C].DoneLen > Size Then
  Begin
    CamGetFrame := -Cams[C].DoneLen;
    Exit;
  End;
  M := Cams[C].CurMode;
  MoveB(Cams[C].DoneBuf, PBuf, Cams[C].DoneLen);
  Cams[C].GotNum := Cams[C].DoneNum;
  If PInfo <> 0 Then
  Begin
    WrL(PInfo, Cams[C].DoneLen);
    WrL(PInfo + 4, Cams[C].Modes[M].Fmt);
    WrL(PInfo + 8, Cams[C].Modes[M].W);
    WrL(PInfo + 12, Cams[C].Modes[M].H);
    WrL(PInfo + 16, Cams[C].DoneNum);
    WrL(PInfo + 20, Cams[C].DoneTick);
    WrL(PInfo + 24, Cams[C].Modes[M].FourCC);
    WrL(PInfo + 28, 0);
  End;
  CamGetFrame := Cams[C].DoneLen;
End;

{ compteurs (128 octets) : +0 images, +4 jetees, +8 charges utiles, +12 Ko
  recus, +16 trous (paquets perdus), +20 erreurs, +24 en-tetes invalides,
  +28 taille de la derniere image, +32 images/s x 10, +36 Ko/s, +40 duree
  (ms) ; +64 compteurs du flux de GAMEPAD.DLL (UsbStrInfo, 64 octets) }
Function CamStats(Index, PInfo : LongInt) : LongInt;
Var C, R : LongInt;
Begin
  CamStats := E_NOCAM;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 128, 0);
  If Not ValidCam(Index) Then Exit;
  C := Index;
  WrL(PInfo, Cams[C].Frames);
  WrL(PInfo + 4, Cams[C].Dropped);
  WrL(PInfo + 8, Cams[C].Payloads);
  WrL(PInfo + 12, Cams[C].KBytes);
  WrL(PInfo + 16, Cams[C].Gaps);
  WrL(PInfo + 20, Cams[C].XErr);
  WrL(PInfo + 24, Cams[C].BadHdr);
  WrL(PInfo + 28, Cams[C].LastSize);
  WrL(PInfo + 32, Cams[C].Fps10);
  WrL(PInfo + 36, Cams[C].Kbps);
  If Cams[C].Running <> 0 Then WrL(PInfo + 40, Ticks - Cams[C].T0);
  If Cams[C].StrH > 0 Then R := UsbStrInfo(Cams[C].StrH, PInfo + 64);
  CamStats := 0;
End;

{ ==================================================================== }
{ Commandes de l'image                                                  }
{ ==================================================================== }
{ Id : unite (1 traitement, 2 camera), selecteur, bit de bmControls,
  taille (octets), signe }

Const
  CtUnit : Array[0..NCtl - 1] Of Byte = (1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2);
  CtSel : Array[0..NCtl - 1] Of Byte = (2, 3, 6, 7, 8, 9, 11, 10, 1, 4, 5, 2, 4, 8, 6, 11);
  CtBit : Array[0..NCtl - 1] Of Byte = (0, 1, 2, 3, 4, 5, 12, 6, 8, 9, 10, 1, 3, 17, 5, 9);
  CtSize : Array[0..NCtl - 1] Of Byte = (2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 1, 1, 4, 1, 2, 2);
  CtSign : Array[0..NCtl - 1] Of Byte = (1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

Function CtlName(Id : LongInt) : String;
Begin
  Case Id Of
    0 : CtlName := 'Luminosit'#130;
    1 : CtlName := 'Contraste';
    2 : CtlName := 'Teinte';
    3 : CtlName := 'Saturation';
    4 : CtlName := 'Nettet'#130;
    5 : CtlName := 'Gamma';
    6 : CtlName := 'Balance des blancs automatique';
    7 : CtlName := 'Temp'#130'rature des blancs (K)';
    8 : CtlName := 'Compensation du contre-jour';
    9 : CtlName := 'Gain';
    10 : CtlName := 'Fr'#130'quence du secteur';
    11 : CtlName := 'Mode d''exposition';
    12 : CtlName := 'Temps d''exposition (x 100 '#230's)';
    13 : CtlName := 'Mise au point automatique';
    14 : CtlName := 'Mise au point';
    15 : CtlName := 'Zoom';
  Else
    CtlName := '';
  End;
End;

Function CtlAvail(C, Id : LongInt) : Boolean;
Begin
  CtlAvail := False;
  If (Id < 0) Or (Id >= NCtl) Then Exit;
  If CtUnit[Id] = 1 Then
    CtlAvail := (Cams[C].PuId <> 0) And (((Cams[C].PuCtl Shr CtBit[Id]) And 1) <> 0)
  Else
    CtlAvail := (Cams[C].CtId <> 0) And (((Cams[C].CtCtl Shr CtBit[Id]) And 1) <> 0);
End;

{ lire une valeur (GET_xxx) ; Ok : la camera a repondu }
Function CtlGet(C, Id, Rq : LongInt; Var Ok : Boolean) : LongInt;
Var U, R, V, Sz : LongInt;
Begin
  CtlGet := 0; Ok := False;
  If CtUnit[Id] = 1 Then U := Cams[C].PuId Else U := Cams[C].CtId;
  Sz := CtSize[Id];
  If Rq = RC_GET_INFO Then Sz := 1;
  FillB(LongInt(@Tmp), 8, 0);
  R := UsbCtl(Cams[C].Hdl, $A1, Rq, CtSel[Id] Shl 8, (U Shl 8) Or Cams[C].VcIf, Sz, LongInt(@Tmp));
  If R < Sz Then Exit;
  Case Sz Of
    1 : V := Tmp[0];
    2 : Begin
          V := Tmp[0] Or (Tmp[1] Shl 8);
          If (CtSign[Id] <> 0) And (Rq <> RC_GET_RES) And (V >= 32768) Then V := V - 65536;
        End;
  Else
    V := Tmp[0] Or (Tmp[1] Shl 8) Or (Tmp[2] Shl 16) Or (Tmp[3] Shl 24);
  End;
  Ok := True;
  CtlGet := V;
End;

Function CamCtlCount : LongInt;
Begin
  CamCtlCount := NCtl;
End;

{ commande (64 octets) : +0 disponible, +4 min, +8 max, +12 pas, +16 defaut,
  +20 valeur, +24 GET_INFO, +28 taille, +32 nom (32 octets) }
Function CamCtlInfo(Index, Id, PInfo : LongInt) : LongInt;
Var C, V : LongInt; Ok : Boolean;
Begin
  CamCtlInfo := E_BADARG;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 64, 0);
  If (Id < 0) Or (Id >= NCtl) Then Exit;
  PutStr(PInfo + 32, CtlName(Id), 32);
  WrL(PInfo + 28, CtSize[Id]);
  If Not ValidCam(Index) Then
  Begin
    CamCtlInfo := E_NOCAM;
    Exit;
  End;
  C := Index;
  CamCtlInfo := 0;
  If Not CtlAvail(C, Id) Then Exit;
  If Busy <> 0 Then
  Begin
    CamCtlInfo := E_BUSY;
    Exit;
  End;
  Busy := 1;
  V := CtlGet(C, Id, RC_GET_CUR, Ok);
  If Ok Then
  Begin
    WrL(PInfo, 1);
    WrL(PInfo + 20, V);
    If Id = 11 Then
    Begin
      { mode d'exposition : bits (1 manuel, 2 auto, 4 priorite obturateur,
        8 priorite ouverture) ; GET_RES donne les modes permis }
      WrL(PInfo + 4, 1); WrL(PInfo + 8, 8);
      V := CtlGet(C, Id, RC_GET_RES, Ok);
      If Ok Then WrL(PInfo + 12, V) Else WrL(PInfo + 12, 3);
      V := CtlGet(C, Id, RC_GET_DEF, Ok);
      If Ok Then WrL(PInfo + 16, V);
    End
    Else
    Begin
      V := CtlGet(C, Id, RC_GET_MIN, Ok);
      If Ok Then WrL(PInfo + 4, V);
      V := CtlGet(C, Id, RC_GET_MAX, Ok);
      If Ok Then WrL(PInfo + 8, V)
      Else If CtSize[Id] = 1 Then WrL(PInfo + 8, 1);
      V := CtlGet(C, Id, RC_GET_RES, Ok);
      If Ok Then WrL(PInfo + 12, V) Else WrL(PInfo + 12, 1);
      V := CtlGet(C, Id, RC_GET_DEF, Ok);
      If Ok Then WrL(PInfo + 16, V);
    End;
    V := CtlGet(C, Id, RC_GET_INFO, Ok);
    If Ok Then WrL(PInfo + 24, V);
  End;
  Busy := 0;
End;

Function CamCtlSet(Index, Id, Value : LongInt) : LongInt;
Var C, U, Sz, R : LongInt;
Begin
  CamCtlSet := E_BADARG;
  If (Id < 0) Or (Id >= NCtl) Then Exit;
  If Not ValidCam(Index) Then
  Begin
    CamCtlSet := E_NOCAM;
    Exit;
  End;
  C := Index;
  If Not CtlAvail(C, Id) Then Exit;
  If Busy <> 0 Then
  Begin
    CamCtlSet := E_BUSY;
    Exit;
  End;
  Busy := 1;
  If CtUnit[Id] = 1 Then U := Cams[C].PuId Else U := Cams[C].CtId;
  Sz := CtSize[Id];
  Tmp[0] := Value And 255; Tmp[1] := (Value Shr 8) And 255;
  Tmp[2] := (Value Shr 16) And 255; Tmp[3] := (Value Shr 24) And 255;
  R := UsbCtl(Cams[C].Hdl, $21, RC_SET_CUR, CtSel[Id] Shl 8, (U Shl 8) Or Cams[C].VcIf, Sz, LongInt(@Tmp));
  Busy := 0;
  If R < 0 Then CamCtlSet := R Else CamCtlSet := 0;
End;

Exports
  CamOpen Index 1 Name 'CAMOPEN',
  CamClose Index 2 Name 'CAMCLOSE',
  CamScan Index 3 Name 'CAMSCAN',
  CamCount Index 4 Name 'CAMCOUNT',
  CamInfo Index 5 Name 'CAMINFO',
  CamModeCount Index 6 Name 'CAMMODECOUNT',
  CamMode Index 7 Name 'CAMMODE',
  CamAltCount Index 8 Name 'CAMALTCOUNT',
  CamAlt Index 9 Name 'CAMALT',
  CamStart Index 10 Name 'CAMSTART',
  CamStop Index 11 Name 'CAMSTOP',
  CamPoll Index 12 Name 'CAMPOLL',
  CamGetFrame Index 13 Name 'CAMGETFRAME',
  CamStats Index 14 Name 'CAMSTATS',
  CamCtlCount Index 15 Name 'CAMCTLCOUNT',
  CamCtlInfo Index 16 Name 'CAMCTLINFO',
  CamCtlSet Index 17 Name 'CAMCTLSET',
  CamDesc Index 18 Name 'CAMDESC';

BEGIN
  NCam := 0; OpenCnt := 0; Busy := 0;
  For Dummy0 := 0 To MaxCam - 1 Do
  Begin
    Cams[Dummy0].Used := 0;
    Cams[Dummy0].CfgBuf := 0;
    Cams[Dummy0].RecBuf := 0;
    Cams[Dummy0].AsmBuf := 0;
    Cams[Dummy0].DoneBuf := 0;
    Cams[Dummy0].BufCap := 0;
    Cams[Dummy0].Running := 0;
  End;
END.

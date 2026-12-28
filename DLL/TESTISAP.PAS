{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TESTISAP - extension ISAPI d'essai du Serveur Web (demande
                326) : GetExtensionVersion, HttpExtensionProc,
                TerminateExtension et les rappels de l'EXTENSION_CONTROL_BLOCK.
}

Library TESTISAP;

{$R-,S-,I-}
{$IMAGEBASE $00800000}

{ Compilation : OS2PC TESTISAP.PAS TESTISAP.DLL

  Extension ISAPI (comme celles d'IIS) pour essayer les gestionnaires
  externes du Serveur Web d'OS2-Zero (APPS/WEBSRV.PAS, demande 326). On la
  mappe a une extension, dans WEBSRV.CFG :

    [Gestionnaires]
    Mappage=.tisa,ISAPI,C:\TESTISAP.DLL,*,Non

  ou par la console (Mappages de gestionnaires -> Ajouter..., Extension
  ISAPI), ou en ligne de commande :

    WEBSRV /EXPRESS:C:\WWW\ROOT /PORT:8080 /MAP:.tisa=C:\TESTISAP.DLL,ISAPI

  puis on demande http://127.0.0.1:8080/essai.tisa (le fichier n'a pas
  besoin d'exister avec Non). Le serveur charge la DLL a la premiere
  requete (DosLoadModule, GetExtensionVersion), appelle HttpExtensionProc
  pour chaque requete et la decharge (TerminateExtension, DosFreeModule)
  apres DechargementIsapi secondes sans requete : WEBSRV.LOG et WEBSRV
  /STATUS le montrent, et le compteur d'appels de la page repart de 1
  apres un rechargement (la DLL est vraiment relue).

  Parametres de la requete :
    texte=1     page en texte (essais par la console serie) ;
    redirige=1  HSE_REQ_SEND_URL_REDIRECT_RESP vers /merci.html ;
    entete=ex   en-tetes par HSE_REQ_SEND_RESPONSE_HEADER_EX (sinon
                HSE_REQ_SEND_RESPONSE_HEADER) ;
    erreur=1    rend HSE_STATUS_ERROR sans rien ecrire (500).
  La page montre les champs de l'EXTENSION_CONTROL_BLOCK, des variables
  du serveur (GetServerVariable, dont ALL_HTTP), le corps de la requete
  (lpbData, cbAvailable, puis ReadClient pour la suite) ; elle pose les
  cookies TESTISAP (compteur d'appels) et ISAPI2.

  EXTENSION_CONTROL_BLOCK (144 octets) : cbSize 0, dwVersion 4, ConnID 8,
  dwHttpStatusCode 12, lpszLogData 16 (80 octets), lpszMethod 96,
  lpszQueryString 100, lpszPathInfo 104, lpszPathTranslated 108,
  cbTotalBytes 112, cbAvailable 116, lpbData 120, lpszContentType 124,
  GetServerVariable 128, WriteClient 132, ReadClient 136,
  ServerSupportFunction 140. Les fonctions exportees et les rappels
  suivent la convention stdcall (WINAPI), comme sous IIS. }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;

Const
  OutCap = 65536;

Var
  Calls, LoadTick : LongInt;
  OutB : Array[0..OutCap - 1] Of Byte;
  OutN : LongInt;
  Hdrs : Array[0..511] Of Byte;
  ZB : Array[0..299] Of Byte;
  VarB : Array[0..4095] Of Byte;
  RdB : Array[0..4095] Of Byte;
  Txt : Boolean;

Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ appel d'un rappel du serveur (stdcall : arguments de droite a gauche ;
  la pile est remise en place apres) }
Function CallP(F, A1, A2, A3, A4, A5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    push ebx
    push esi
    push edi
    mov ebx,esp
    mov eax,A5
    push eax
    mov eax,A4
    push eax
    mov eax,A3
    push eax
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    mov esp,ebx
    pop edi
    pop esi
    pop ebx
    mov R,eax
  end;
  CallP := R;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function ZStr(A : LongInt) : String;
Var Q : PBytes; S : String; K : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    Q := Pointer(A);
    K := 0;
    While (K < 255) And (Q^[K] <> 0) Do
    Begin
      S := S + Chr(Q^[K]);
      Inc(K);
    End;
  End;
  ZStr := S;
End;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZB[K - 1] := Ord(S[K]);
  ZB[Length(S)] := 0;
  Z := LongInt(@ZB);
End;

Procedure Put(Const S : String);
Var K : LongInt;
Begin
  If OutN + Length(S) > OutCap Then Exit;
  For K := 1 To Length(S) Do OutB[OutN + K - 1] := Ord(S[K]);
  OutN := OutN + Length(S);
End;

Procedure PutLn(Const S : String);
Begin
  Put(S);
  Put(#13#10);
End;

{ caracteres speciaux du HTML }
Function Html(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = '<' Then R := R + '&lt;'
    Else If S[K] = '>' Then R := R + '&gt;'
    Else If S[K] = '&' Then R := R + '&amp;'
    Else If Length(R) < 240 Then R := R + S[K];
  Html := R;
End;

Procedure Row(Nm, V : String);
Begin
  If Txt Then PutLn(Nm + '=' + V)
  Else PutLn('<tr><td><b>' + Nm + '</b></td><td>' + Html(V) + '</td></tr>');
End;

{ valeur d'un parametre de la requete (nom=valeur&...) }
Function Param(Q, Nm : String) : String;
Var P, E : LongInt;
Begin
  Param := '';
  Q := '&' + Q + '&';
  P := Pos('&' + Nm + '=', Q);
  If P = 0 Then Exit;
  P := P + Length(Nm) + 2;
  E := P;
  While (E <= Length(Q)) And (Q[E] <> '&') Do Inc(E);
  Param := Copy(Q, P, E - P);
End;

{ variable du serveur par GetServerVariable ; '(absente)' si refusee }
Function SrvVar(E : PLongs; Nm : String) : String;
Var Sz, R : LongInt;
Begin
  Sz := SizeOf(VarB);
  R := CallP(E^[32], E^[2], Z(Nm), LongInt(@VarB), LongInt(@Sz), 0);
  If R = 0 Then SrvVar := '(absente)' Else SrvVar := ZStr(LongInt(@VarB));
End;

Function GetExtensionVersion(PVer : LongInt) : LongInt; stdcall;
Var V : PLongs; Q : PBytes; S : String; K : LongInt;
Begin
  V := Pointer(PVer);
  V^[0] := $00050000;                { HSE_VERSION 5.0 }
  S := 'TESTISAP - extension ISAPI d''essai d''OS2-Zero';
  Q := Pointer(PVer + 4);
  For K := 1 To Length(S) Do Q^[K - 1] := Ord(S[K]);
  Q^[Length(S)] := 0;
  LoadTick := KTicks;
  GetExtensionVersion := 1;
End;

Function HttpExtensionProc(PEcb : LongInt) : LongInt; stdcall;
Var E : PLongs; Q, S, Ck : String; Bd : PBytes; K, N, Sz, R, Tot : LongInt; Ex : Array[0..4] Of LongInt;
Begin
  Inc(Calls);
  E := Pointer(PEcb);
  Q := ZStr(E^[25]);
  Txt := Param(Q, 'texte') = '1';
  OutN := 0;
  If Param(Q, 'erreur') = '1' Then
  Begin
    HttpExtensionProc := 4;            { HSE_STATUS_ERROR }
    Exit;
  End;
  If Param(Q, 'redirige') = '1' Then
  Begin
    Sz := 12;
    R := CallP(E^[35], E^[2], 1, Z('/merci.html'), LongInt(@Sz), 0);   { HSE_REQ_SEND_URL_REDIRECT_RESP }
    HttpExtensionProc := 1;
    Exit;
  End;
  { en-tetes }
  If Txt Then S := 'Content-Type: text/plain; charset=iso-8859-1' Else S := 'Content-Type: text/html; charset=iso-8859-1';
  Ck := S + #13#10 + 'Set-Cookie: TESTISAP=' + IStr(Calls) + '; path=/' + #13#10 + 'Set-Cookie: ISAPI2=deux; path=/' +
        #13#10 + 'X-Testisap: 1' + #13#10#13#10;
  For K := 1 To Length(Ck) Do Hdrs[K - 1] := Ord(Ck[K]);
  Hdrs[Length(Ck)] := 0;
  If Param(Q, 'entete') = 'ex' Then
  Begin
    { HSE_REQ_SEND_RESPONSE_HEADER_EX : HSE_SEND_HEADER_EX_INFO }
    S := '200 OK';
    Ex[0] := Z(S); Ex[1] := LongInt(@Hdrs); Ex[2] := Length(S); Ex[3] := Length(Ck); Ex[4] := 1;
    R := CallP(E^[35], E^[2], 1016, LongInt(@Ex), 0, 0);
  End
  Else R := CallP(E^[35], E^[2], 3, Z('200 OK'), 0, LongInt(@Hdrs));     { HSE_REQ_SEND_RESPONSE_HEADER }
  { page }
  If Txt Then PutLn('TESTISAP - extension ISAPI d''essai d''OS2-Zero')
  Else
  Begin
    PutLn('<html><head><title>TESTISAP</title></head><body>');
    PutLn('<h1>TESTISAP - extension ISAPI d''essai d''OS2-Zero</h1><table border="1">');
  End;
  Row('APPELS', IStr(Calls));
  Row('CHARGEE_DEPUIS_MS', IStr(KTicks - LoadTick));
  Row('cbSize', IStr(E^[0]));
  Row('dwVersion', IStr(E^[1] Shr 16) + '.' + IStr(E^[1] And $FFFF));
  Row('lpszMethod', ZStr(E^[24]));
  Row('lpszQueryString', Q);
  Row('lpszPathInfo', ZStr(E^[26]));
  Row('lpszPathTranslated', ZStr(E^[27]));
  Row('cbTotalBytes', IStr(E^[28]));
  Row('cbAvailable', IStr(E^[29]));
  Row('lpszContentType', ZStr(E^[31]));
  Row('SERVER_NAME', SrvVar(E, 'SERVER_NAME'));
  Row('SERVER_PORT', SrvVar(E, 'SERVER_PORT'));
  Row('SERVER_SOFTWARE', SrvVar(E, 'SERVER_SOFTWARE'));
  Row('REMOTE_ADDR', SrvVar(E, 'REMOTE_ADDR'));
  Row('SCRIPT_NAME', SrvVar(E, 'SCRIPT_NAME'));
  Row('PATH_INFO', SrvVar(E, 'PATH_INFO'));
  Row('APPL_PHYSICAL_PATH', SrvVar(E, 'APPL_PHYSICAL_PATH'));
  Row('INSTANCE_ID', SrvVar(E, 'INSTANCE_ID'));
  Row('HTTPS', SrvVar(E, 'HTTPS'));
  Row('HTTP_HOST', SrvVar(E, 'HTTP_HOST'));
  Row('HTTP_USER_AGENT', SrvVar(E, 'HTTP_USER_AGENT'));
  Row('HTTP_COOKIE', SrvVar(E, 'HTTP_COOKIE'));
  Row('HTTP_INCONNU', SrvVar(E, 'HTTP_INCONNU'));
  { corps : lpbData (cbAvailable octets), puis ReadClient }
  S := '';
  Tot := 0;
  If (E^[29] > 0) And (E^[30] <> 0) Then
  Begin
    Bd := Pointer(E^[30]);
    For K := 0 To E^[29] - 1 Do If Length(S) < 200 Then S := S + Chr(Bd^[K]);
    Tot := E^[29];
  End;
  While Tot < E^[28] Do
  Begin
    Sz := SizeOf(RdB);
    R := CallP(E^[34], E^[2], LongInt(@RdB), LongInt(@Sz), 0, 0);
    If (R = 0) Or (Sz <= 0) Then Break;
    Tot := Tot + Sz;
  End;
  Row('CORPS_LU', IStr(Tot) + ' octets');
  Row('CORPS', S);
  If Not Txt Then
  Begin
    PutLn('</table><form method="post" action="' + Html(SrvVar(E, 'SCRIPT_NAME')) + '">');
    PutLn('Nom : <input name="nom" value="Zero"> <input type="submit" value="Envoyer (POST)"></form>');
    PutLn('</body></html>');
  End;
  N := OutN;
  R := CallP(E^[33], E^[2], LongInt(@OutB), LongInt(@N), 0, 0);     { WriteClient }
  HttpExtensionProc := 1;              { HSE_STATUS_SUCCESS }
End;

Function TerminateExtension(Flags : LongInt) : LongInt; stdcall;
Begin
  TerminateExtension := 1;
End;

exports
  GetExtensionVersion, HttpExtensionProc, TerminateExtension;

BEGIN
  Calls := 0;
  LoadTick := 0;
END.

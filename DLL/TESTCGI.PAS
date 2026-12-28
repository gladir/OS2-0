{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: TESTCGI - programme CGI d'essai du Serveur Web (WEBSRV) :
                variables CGI/1.1, corps POST, cookies, redirection, delai.
}

Program TESTCGI;

{$R-,S-,I-}

{ Compilation : OS2PC TESTCGI.PAS   (produit TESTCGI.EXE)
                fpc -Mtp TESTCGI.PAS (Linux : essais de WEBSRV sous Free Pascal)

  Demande 326 : le Serveur Web d'OS2-Zero sait confier une extension de
  fichier a un gestionnaire externe, comme IIS : un programme CGI (EXE)
  lance pour chaque requete, ou une extension ISAPI (DLL, voir
  TESTISAP.PAS). TESTCGI est le programme CGI d'essai. On le mappe sur une
  extension dans WEBSRV.CFG, par exemple

      [Gestionnaires]
      Mappage=.tcgi,CGI,C:\TESTCGI.EXE,*,Non

  puis on demande http://127.0.0.1/n-importe-quoi.tcgi?nom=Zero au
  navigateur (BROWSER.EXE) ou par la commande WEBSRV /GET.

  Contrat CGI/1.1 (RFC 3875), tel que WEBSRV l'applique :
    - les variables arrivent dans l'environnement du processus (bloc
      d'environnement de DosExecPgm : REQUEST_METHOD, QUERY_STRING,
      CONTENT_TYPE, CONTENT_LENGTH, SCRIPT_NAME, PATH_INFO,
      PATH_TRANSLATED, SCRIPT_FILENAME, DOCUMENT_ROOT, APPL_PHYSICAL_PATH,
      SERVER_*, GATEWAY_INTERFACE, REMOTE_ADDR, REMOTE_PORT, HTTPS et un
      HTTP_* par en-tete de la requete) ;
    - le corps de la requete (POST) est sur l'entree standard :
      exactement CONTENT_LENGTH octets ;
    - la reponse va sur la sortie standard : des en-tetes CGI (Status,
      Location, Content-Type, plusieurs Set-Cookie...), une ligne vide,
      puis le corps.

  Ce que fait TESTCGI, selon la requete (QUERY_STRING) :
    (rien)          page HTML : tableau des variables CGI recues, autres
                    variables HTTP_*, corps POST lu sur l'entree standard,
                    formulaire POST pour essayer, cookies poses
                    (TESTCGI=compteur et CGI2=deux) ;
    attente=N       attend N secondes avant de repondre (essai d'une
                    requete lente : les autres connexions du serveur
                    continuent d'etre servies) ;
    redirige=1      repond Status: 302 et Location: /merci.html ;
    taille=N        ajoute N Ko de texte au corps (grosse reponse) ;
    erreur=1        n'ecrit rien et rend le code 3 (WEBSRV repond 502) ;
    texte=1         Content-Type: text/plain, variables en texte.
  Le code de sortie est 0. }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix;
{$ENDIF}
{$ENDIF}

{$IFDEF OS2PC}
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function KEnvStrings : LongInt; External 'DOSCALLS' Name 'GetEnvironmentStringsA';
{$ENDIF}

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;

Var
  OutB : PBytes;
  OutN, OutCap : LongInt;
  Body : PBytes;
  BodyN : LongInt;
  Query : String;
  Dummy : LongInt;

{ --- sortie : tout est rassemble puis ecrit d'un coup --- }

Procedure Put(Const S : String);
Var K : LongInt;
Begin
  If OutN + Length(S) > OutCap Then Exit;
  For K := 1 To Length(S) Do OutB^[OutN + K - 1] := Ord(S[K]);
  OutN := OutN + Length(S);
End;

Procedure PutLn(Const S : String);
Begin
  Put(S);
  Put(#13#10);
End;

Procedure Flush;
Var P, A : LongInt;
Begin
  P := 0;
  While P < OutN Do
  Begin
    {$IFDEF OS2PC}
    A := 0;
    If DosWrite(1, LongInt(@OutB^[P]), OutN - P, LongInt(@A)) <> 0 Then Exit;
    {$ELSE}
    A := fpWrite(1, OutB^[P], OutN - P);
    {$ENDIF}
    If A <= 0 Then Exit;
    P := P + A;
  End;
End;

{ --- environnement --- }

Function Env(Name : String) : String;
{$IFDEF OS2PC}
Var Nm : Array[0..63] Of Byte; P, K : LongInt; Q : PBytes; S : String;
Begin
  For K := 1 To Length(Name) Do Nm[K - 1] := Ord(Name[K]);
  Nm[Length(Name)] := 0;
  P := 0; S := '';
  If DosScanEnv(LongInt(@Nm), LongInt(@P)) = 0 Then
  Begin
    Q := Pointer(P);
    K := 0;
    While (Q^[K] <> 0) And (K < 255) Do
    Begin
      S := S + Chr(Q^[K]);
      Inc(K);
    End;
  End;
  Env := S;
End;
{$ELSE}
Begin
  Env := GetEnv(Name);
End;
{$ENDIF}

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
    If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48 Else Break;
  SVal := V;
End;

Function Html(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    Case S[K] Of
      '<' : R := R + '&lt;';
      '>' : R := R + '&gt;';
      '&' : R := R + '&amp;';
      '"' : R := R + '&quot;';
    Else
      If Length(R) < 250 Then R := R + S[K];
    End;
  Html := R;
End;

{ valeur d'un parametre nom=valeur de la requete ('' : absent) }
Function Param(Name : String) : String;
Var S, K, V : String; P : LongInt;
Begin
  Param := '';
  S := Query + '&';
  While S <> '' Do
  Begin
    P := Pos('&', S);
    K := Copy(S, 1, P - 1);
    S := Copy(S, P + 1, 255);
    P := Pos('=', K);
    If P > 0 Then
    Begin
      V := Copy(K, P + 1, 255);
      K := Copy(K, 1, P - 1);
    End
    Else V := '1';
    If K = Name Then
    Begin
      Param := V;
      Exit;
    End;
  End;
End;

{ --- corps de la requete : CONTENT_LENGTH octets de l'entree standard --- }

Procedure ReadBody;
Var Want, A, R : LongInt;
Begin
  BodyN := 0;
  Want := SVal(Env('CONTENT_LENGTH'));
  If Want <= 0 Then Exit;
  If Want > 1048576 Then Want := 1048576;
  GetMem(Body, Want + 1);
  While BodyN < Want Do
  Begin
    {$IFDEF OS2PC}
    A := 0;
    R := DosRead(0, LongInt(@Body^[BodyN]), Want - BodyN, LongInt(@A));
    If R <> 0 Then A := 0;
    {$ELSE}
    A := fpRead(0, Body^[BodyN], Want - BodyN);
    {$ENDIF}
    If A <= 0 Then Break;
    BodyN := BodyN + A;
  End;
End;

Procedure Row(Name : String; Txt : Boolean);
Begin
  If Txt Then PutLn(Name + '=' + Env(Name))
  Else PutLn('<tr><td><b>' + Name + '</b></td><td>' + Html(Env(Name)) + '</td></tr>');
End;

Const
  NVars = 24;
  Vars : Array[1..NVars] Of String[20] = ('GATEWAY_INTERFACE', 'SERVER_SOFTWARE', 'SERVER_NAME', 'SERVER_PORT',
    'SERVER_PROTOCOL', 'REQUEST_METHOD', 'QUERY_STRING', 'CONTENT_TYPE', 'CONTENT_LENGTH', 'SCRIPT_NAME',
    'PATH_INFO', 'PATH_TRANSLATED', 'SCRIPT_FILENAME', 'DOCUMENT_ROOT', 'APPL_PHYSICAL_PATH', 'REMOTE_ADDR',
    'REMOTE_PORT', 'HTTPS', 'HTTP_HOST', 'HTTP_USER_AGENT', 'HTTP_COOKIE', 'HTTP_REFERER',
    'HTTP_ACCEPT_LANGUAGE', 'REQUEST_URI');

{ autres variables HTTP_* de l'environnement }
Procedure OtherHttp(Txt : Boolean);
Var S, Nm : String; K, J : LongInt; Known : Boolean;
{$IFDEF OS2PC}
    P : LongInt; Q : PBytes;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  P := KEnvStrings;
  Q := Pointer(P);
  K := 0;
  While Q^[K] <> 0 Do
  Begin
    S := '';
    While Q^[K] <> 0 Do
    Begin
      If Length(S) < 250 Then S := S + Chr(Q^[K]);
      Inc(K);
    End;
    Inc(K);
  {$ELSE}
  For K := 1 To EnvCount Do
  Begin
    S := EnvStr(K);
  {$ENDIF}
    If Copy(S, 1, 5) = 'HTTP_' Then
    Begin
      Nm := Copy(S, 1, Pos('=', S) - 1);
      Known := False;
      For J := 1 To NVars Do If Vars[J] = Nm Then Known := True;
      If Not Known Then
      Begin
        If Txt Then PutLn(S)
        Else PutLn('<tr><td><b>' + Html(Nm) + '</b></td><td>' + Html(Copy(S, Pos('=', S) + 1, 255)) + '</td></tr>');
      End;
    End;
  End;
End;

Var
  K, N, Wait, Count : LongInt;
  Txt : Boolean;
  Ck, S : String;

BEGIN
  OutCap := 4194304;
  GetMem(OutB, OutCap);
  OutN := 0;
  Query := Env('QUERY_STRING');
  ReadBody;
  { attente=N : requete lente (une seconde a la fois) }
  Wait := SVal(Param('attente'));
  If Wait > 120 Then Wait := 120;
  For K := 1 To Wait Do
  Begin
    {$IFDEF OS2PC}
    Dummy := DosSleep(1000);
    {$ELSE}
    fpSleep(1);
    {$ENDIF}
  End;
  If Param('erreur') <> '' Then Halt(3);
  { compteur dans le cookie TESTCGI }
  Ck := Env('HTTP_COOKIE');
  Count := 0;
  K := Pos('TESTCGI=', Ck);
  If K > 0 Then Count := SVal(Copy(Ck, K + 8, 10));
  Inc(Count);
  If Param('redirige') <> '' Then
  Begin
    PutLn('Status: 302 Found');
    PutLn('Location: /merci.html');
    PutLn('Set-Cookie: TESTCGI=' + IStr(Count) + '; path=/');
    PutLn('');
    Flush;
    Halt(0);
  End;
  Txt := Param('texte') <> '';
  If Txt Then PutLn('Content-Type: text/plain; charset=utf-8')
  Else PutLn('Content-Type: text/html; charset=utf-8');
  PutLn('Set-Cookie: TESTCGI=' + IStr(Count) + '; path=/');
  PutLn('Set-Cookie: CGI2=deux; path=/');
  PutLn('X-Testcgi: 1');
  PutLn('');
  If Txt Then
  Begin
    PutLn('TESTCGI - programme CGI d''essai d''OS2-Zero');
    For K := 1 To NVars Do Row(Vars[K], True);
    OtherHttp(True);
    PutLn('CORPS=' + IStr(BodyN) + ' octets');
    For K := 0 To BodyN - 1 Do OutB^[OutN + K] := Body^[K];
    If OutN + BodyN < OutCap Then OutN := OutN + BodyN;
    PutLn('');
    PutLn('COMPTEUR=' + IStr(Count));
  End
  Else
  Begin
    PutLn('<!DOCTYPE html><html><head><meta charset="utf-8"><title>TESTCGI</title></head>');
    PutLn('<body style="font-family:Helv,Helvetica,Arial,sans-serif">');
    PutLn('<h2 style="background:#0000aa;color:#fff;padding:4px 8px">TESTCGI : programme CGI d''OS2-Zero</h2>');
    PutLn('<p>R&eacute;ponse num&eacute;ro <b>' + IStr(Count) + '</b> pour ce navigateur (cookie TESTCGI).</p>');
    PutLn('<table border="1" cellpadding="2">');
    For K := 1 To NVars Do Row(Vars[K], False);
    OtherHttp(False);
    PutLn('</table>');
    PutLn('<p>Corps de la requ&ecirc;te (entr&eacute;e standard) : ' + IStr(BodyN) + ' octets</p><pre>');
    S := '';
    For K := 0 To BodyN - 1 Do
    Begin
      If Length(S) >= 200 Then
      Begin
        Put(Html(S));
        S := '';
      End;
      S := S + Chr(Body^[K]);
    End;
    Put(Html(S));
    PutLn('</pre>');
    PutLn('<form method="post" action="' + Html(Env('SCRIPT_NAME')) + '?formulaire=1">');
    PutLn('Nom : <input name="nom" value="Zero"> Ville : <input name="ville" value="Montreal">');
    PutLn('<input type="submit" value="Envoyer (POST)"></form>');
  End;
  N := SVal(Param('taille'));
  If N > 2048 Then N := 2048;
  { N fois 1 Ko : 8 lignes de 127 caracteres et une fin de ligne }
  S := '';
  While Length(S) < 127 Do S := S + 'OS2-Zero CGI ';
  S := Copy(S, 1, 127) + #10;
  For K := 1 To N * 8 Do Put(S);
  If Not Txt Then PutLn('</body></html>');
  Flush;
END.

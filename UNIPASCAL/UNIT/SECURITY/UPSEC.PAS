{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - authentification et autorisations : mots de
                passe sales (SHA-256 repete), verrouillage apres 5 echecs,
                session, roles et privileges par module, jeton contre la
                falsification de requete (CSRF).
}

Unit UpSec;

Interface

Uses UpCore, UpDb;

Var
  UserId : Integer;          { 0 : personne n'est connecte }
  UserLogin, UserName, UserRole, UserPrivs : String;

Function HashPassword(Salt, Pass : String) : String;
Function NewSalt : String;
{ vrai si le mot de passe convient ; Msg : raison du refus }
Function TryLogin(Login, Pass : String; Var Msg : String) : Boolean;
Procedure Logout;
Function LoggedIn : Boolean;
{ vers la page de connexion si personne n'est connecte }
Procedure RequireLogin;
{ privilege du role : Module CRM, SALES, FINANCE, INVENTORY, ADMIN, STUDIO ;
  Op 'R' (lire) ou 'W' (ecrire) }
Function Can(Module, Op : String) : Boolean;
{ page "acces refuse" (et fin de la page) si le privilege manque }
Procedure Require(Module, Op : String);
{ jeton du formulaire (champ cache) et verification a l'envoi }
Function CsrfToken : String;
Function CsrfOk : Boolean;
{ regle des mots de passe : 8 caracteres, une lettre et un chiffre }
Function PasswordRule(Pass : String; Var Err : String) : Boolean;
Function SetPassword(Id : Integer; Pass : String; Var Err : String) : Boolean;

Implementation

Function HashPassword(Salt, Pass : String) : String;
Var K : Integer; X : String;
Begin
  { etirement : 500 tours de SHA-256 }
  X := SHA256(Salt + ':' + Pass);
  For K := 1 To 499 Do X := SHA256(X + Salt);
  HashPassword := X;
End;

Function NewSalt : String;
Begin
  NewSalt := NEWTOKEN;
End;

Function LoggedIn : Boolean;
Begin
  LoggedIn := UserId > 0;
End;

Procedure LoadUser(Id : Integer);
Var Rs : RecordSet;
Begin
  UserId := 0; UserLogin := ''; UserName := ''; UserRole := ''; UserPrivs := '';
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT Login, FullName, RoleId, Active FROM SecUser WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
    If Rs['Active'] = 1 Then
    Begin
      UserId := Id;
      UserLogin := Rs['Login'];
      UserName := Rs['FullName'];
      If UserName = '' Then UserName := UserLogin;
      Rs := Db.Query('SELECT Name, Privs FROM SecRole WHERE Id = ' + IntToStr(Rs['RoleId']));
      If Not Rs.Eof Then
      Begin
        UserRole := Rs['Name'];
        UserPrivs := Rs['Privs'];
      End;
    End;
  Rs.Close;
  DbUserId := UserId;
End;

Function TryLogin(Login, Pass : String; Var Msg : String) : Boolean;
Var Rs : RecordSet; Id, Fails : Integer; Locked : String;
Begin
  TryLogin := False;
  Msg := 'Nom d''utilisateur ou mot de passe incorrect.';
  If (Login = '') Or (Pass = '') Then Exit;
  Rs := Db.Query('SELECT Id, Salt, PassHash, Active, FailCount, LockedUntil FROM SecUser WHERE Login = ' + SqlS(Login));
  If Rs.Eof Then
  Begin
    Audit('SecUser', 0, 'Connexion refusee', 'utilisateur inconnu : ' + Login);
    Exit;
  End;
  Id := Rs['Id'];
  Fails := Rs['FailCount'];
  Locked := Rs['LockedUntil'];
  If Rs['Active'] <> 1 Then
  Begin
    Msg := 'Ce compte est desactive.';
    Exit;
  End;
  If (Locked <> '') And (Locked > NowIso) Then
  Begin
    Msg := 'Compte verrouille apres trop d''essais : reessayez apres ' + Copy(Locked, 12, 5) + '.';
    Exit;
  End;
  If HashPassword(Rs['Salt'], Pass) <> Rs['PassHash'] Then
  Begin
    Fails := Fails + 1;
    If Fails >= 5 Then
    Begin
      Db.Execute('UPDATE SecUser SET FailCount = 0, LockedUntil = ' +
                 SqlS(FormatDateTime(DateAdd('n', 15, Now), 9)) + ' WHERE Id = ' + IntToStr(Id));
      Msg := 'Trop d''essais : le compte est verrouille 15 minutes.';
    End
    Else Db.Execute('UPDATE SecUser SET FailCount = ' + IntToStr(Fails) + ' WHERE Id = ' + IntToStr(Id));
    Audit('SecUser', Id, 'Connexion refusee', 'mot de passe incorrect (' + IntToStr(Fails) + ')');
    Exit;
  End;
  Db.Execute('UPDATE SecUser SET FailCount = 0, LockedUntil = '''', LastLogin = ' + SqlS(NowIso) +
             ' WHERE Id = ' + IntToStr(Id));
  Session('uid') := IntToStr(Id);
  Session('csrf') := NEWTOKEN;
  LoadUser(Id);
  Audit('SecUser', Id, 'Connexion', Login);
  Msg := '';
  TryLogin := True;
End;

Procedure Logout;
Begin
  If UserId > 0 Then Audit('SecUser', UserId, 'Deconnexion', UserLogin);
  Session('uid') := '';
  Session('csrf') := '';
  UserId := 0;
End;

Procedure RequireLogin;
Var Url : String;
Begin
  If UserId > 0 Then Exit;
  Url := Request.ServerVariables('URL');
  If Request.ServerVariables('QUERY_STRING') <> '' Then Url := Url + '?' + Request.ServerVariables('QUERY_STRING');
  Response.Redirect('/LOGIN.PSP?next=' + UrlE(Url));
End;

Function Level(Module : String) : String;
Var S, Item : String; P, Q : Integer;
Begin
  Level := '-';
  S := UserPrivs + ';';
  While S <> '' Do
  Begin
    P := Pos(';', S);
    Item := Trim(Copy(S, 1, P - 1));
    S := Copy(S, P + 1, 1000);
    Q := Pos('=', Item);
    If Q > 0 Then
      If (UpperCase(Copy(Item, 1, Q - 1)) = UpperCase(Module)) Or (Copy(Item, 1, Q - 1) = '*') Then
      Begin
        Level := UpperCase(Copy(Item, Q + 1, 1));
        If Copy(Item, 1, Q - 1) <> '*' Then Exit;
      End;
  End;
End;

Function Can(Module, Op : String) : Boolean;
Var L : String;
Begin
  If UserId = 0 Then
  Begin
    Can := False;
    Exit;
  End;
  L := Level(Module);
  If UpperCase(Op) = 'W' Then Can := L = 'W' Else Can := (L = 'R') Or (L = 'W');
End;

Procedure Require(Module, Op : String);
Begin
  RequireLogin;
  If Can(Module, Op) Then Exit;
  Response.Status := '403 Forbidden';
  WriteLn('<!DOCTYPE html><html><head><meta charset="utf-8"><title>Acc&egrave;s refus&eacute;</title>' +
          '<link rel="stylesheet" href="/SHARED/STYLE.CSS"></head><body><div class="denied"><h1>Acc&egrave;s refus&eacute;</h1>' +
          '<p>Votre r&ocirc;le (' + H(UserRole) + ') ne donne pas acc&egrave;s &agrave; cette fonction (' + H(Module) +
          ').</p><p><a href="/INDEX.PSP">Retour au tableau de bord</a></p></div></body></html>');
  Response.End;
End;

Function CsrfToken : String;
Var T : String;
Begin
  T := Session('csrf');
  If T = '' Then
  Begin
    T := NEWTOKEN;
    Session('csrf') := T;
  End;
  CsrfToken := T;
End;

Function CsrfOk : Boolean;
Begin
  CsrfOk := (Request.Form('csrf') <> '') And (Request.Form('csrf') = Session('csrf'));
End;

Function PasswordRule(Pass : String; Var Err : String) : Boolean;
Var K : Integer; L, D : Boolean; C : String;
Begin
  L := False; D := False;
  For K := 1 To Length(Pass) Do
  Begin
    C := Copy(Pass, K, 1);
    If (C >= '0') And (C <= '9') Then D := True
    Else If ((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Then L := True;
  End;
  Err := '';
  If Length(Pass) < 8 Then Err := 'Le mot de passe doit avoir au moins 8 caracteres.'
  Else If Not (L And D) Then Err := 'Le mot de passe doit contenir au moins une lettre et un chiffre.';
  PasswordRule := Err = '';
End;

Function SetPassword(Id : Integer; Pass : String; Var Err : String) : Boolean;
Var Salt : String;
Begin
  SetPassword := False;
  If Not PasswordRule(Pass, Err) Then Exit;
  Salt := NewSalt;
  Db.Execute('UPDATE SecUser SET Salt = ' + SqlS(Salt) + ', PassHash = ' + SqlS(HashPassword(Salt, Pass)) +
             ', FailCount = 0, LockedUntil = '''' WHERE Id = ' + IntToStr(Id));
  Audit('SecUser', Id, 'Mot de passe', 'change');
  SetPassword := True;
End;

Initialization
  UserId := 0;
  If DbInstalled Then LoadUser(StrToIntDef(Session('uid'), 0));
End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - connexion, mots de passe sales, roles et
                capacites (Administrateur, Chef de projet, Membre,
                Lecteur), jeton contre la falsification de requete (CSRF).
}

Unit JrSec;

{ Mots de passe : jamais en clair ni dans un journal. Le sel est un jeton
  aleatoire de 128 bits (NewToken du Serveur Web) ; l'empreinte est 1000
  tours de SHA-256 de sel:mot de passe. Cinq echecs verrouillent le compte
  15 minutes.

  Roles globaux et capacites :
    admin    Administrateur : tout ; voit tous les projets, gere les
             utilisateurs, les reglages et les sauvegardes ;
    chef     Chef de projet : cree des projets ; dans les projets dont il
             est membre, gere les sprints (creer, demarrer, terminer) ;
             dans ceux qu'il dirige, gere les membres et les reglages ;
    membre   Membre : dans ses projets, cree, modifie, assigne, commente
             et fait avancer les tickets, ordonne le backlog ;
    lecteur  Lecteur : consulte ses projets, sans rien modifier.
  Un projet n'est visible que de ses membres (et des administrateurs) :
  voir JrProj (CanBrowse, CanWork, CanSprint, CanManage).
  Can('create_issue') dit si le role de l'utilisateur connecte a la
  capacite ; Require('manage_users') arrete la page (403) sinon.

  CSRF : chaque formulaire porte le champ cache csrf (CsrfField) dont la
  valeur est gardee dans la session ; CsrfOk le verifie avant toute
  modification. Les liens d'action (GET) portent le jeton dans l'adresse
  (JrLay.ActLink, CsrfGetOk). }

Interface

Uses JrCore, JrDb;

Var
  UserId : Integer;
  UserLogin, UserName, UserRole, UserEmail : String;

Function HashPassword(Salt, Pass : String) : String;
Function NewSalt : String;
Function TryLogin(Login, Pass : String; Var Msg : String) : Boolean;
Procedure Logout;
Function LoggedIn : Boolean;
Procedure RequireLogin;
Function RoleCaps(Role : String) : String;
Function RoleLabel(Role : String) : String;
Function RoleOptions : String;
Function ValidRole(Role : String) : Boolean;
Function RoleCan(Role, Cap : String) : Boolean;
Function Can(Cap : String) : Boolean;
Function IsAdmin : Boolean;
Procedure Deny(Why : String);
Procedure Require(Cap : String);
Function CsrfToken : String;
Function CsrfField : String;
Function CsrfOk : Boolean;
Function CsrfGetOk : Boolean;
Function PasswordRule(Pass : String; Var Err : String) : Boolean;
Function SetPassword(Id : Integer; Pass : String; Var Err : String) : Boolean;
Function ValidLogin(S : String) : Boolean;

Implementation

Function HashPassword(Salt, Pass : String) : String;
Var K : Integer; X : String;
Begin
  X := SHA256(Salt + ':' + Pass);
  For K := 1 To 999 Do X := SHA256(X + Salt);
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
  UserId := 0; UserLogin := ''; UserName := ''; UserRole := ''; UserEmail := '';
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT Login, DisplayName, Email, Role, Active FROM JrUser WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
    If Rs['Active'] = 1 Then
    Begin
      UserId := Id;
      UserLogin := Rs['Login'];
      UserName := Rs['DisplayName'];
      UserEmail := Rs['Email'];
      UserRole := Rs['Role'];
      If UserName = '' Then UserName := UserLogin;
    End;
  Rs.Close;
  DbUserId := UserId;
End;

Function TryLogin(Login, Pass : String; Var Msg : String) : Boolean;
Var Rs : RecordSet; Id, Fails, Act : Integer; Locked, Salt, Hash : String;
Begin
  TryLogin := False;
  Msg := 'Identifiant ou mot de passe incorrect.';
  If (Login = '') Or (Pass = '') Then Exit;
  Rs := Db.Query('SELECT Id, Salt, PassHash, Active, FailCount, LockedUntil FROM JrUser WHERE Login = ' + SqlS(Login));
  If Rs.Eof Then
  Begin
    Rs.Close;
    LogAct(0, 'Connexion refusée', 'identifiant inconnu : ' + Clip(Login, 30));
    Exit;
  End;
  Id := Rs['Id'];
  Fails := Rs['FailCount'];
  Locked := Rs['LockedUntil'];
  Act := Rs['Active'];
  Salt := Rs['Salt'];
  Hash := Rs['PassHash'];
  Rs.Close;
  If Act <> 1 Then
  Begin
    Msg := 'Ce compte est désactivé.';
    Exit;
  End;
  If (Locked <> '') And (Locked > NowIso) Then
  Begin
    Msg := 'Compte verrouillé après trop d''essais : réessayez après ' + Copy(Locked, 12, 5) + '.';
    Exit;
  End;
  If HashPassword(Salt, Pass) <> Hash Then
  Begin
    Fails := Fails + 1;
    If Fails >= 5 Then
    Begin
      Db.Execute('UPDATE JrUser SET FailCount = 0, LockedUntil = ' + SqlS(FormatDateTime(DateAdd('n', 15, Now), 9)) +
                 ' WHERE Id = ' + IntToStr(Id));
      Msg := 'Trop d''essais : le compte est verrouillé 15 minutes.';
    End
    Else Db.Execute('UPDATE JrUser SET FailCount = ' + IntToStr(Fails) + ' WHERE Id = ' + IntToStr(Id));
    LogAct(0, 'Connexion refusée', Login + ' : mot de passe incorrect (' + IntToStr(Fails) + ')');
    Exit;
  End;
  Db.Execute('UPDATE JrUser SET FailCount = 0, LockedUntil = '''', LastLogin = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  Session('jruid') := IntToStr(Id);
  Session('jrcsrf') := NEWTOKEN;
  LoadUser(Id);
  LogAct(0, 'Connexion', Login);
  Msg := '';
  TryLogin := True;
End;

Procedure Logout;
Begin
  If UserId > 0 Then LogAct(0, 'Déconnexion', UserLogin);
  Session('jruid') := '';
  Session('jrcsrf') := '';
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

Function RoleCaps(Role : String) : String;
Begin
  If Role = 'admin' Then RoleCaps := '*'
  Else If Role = 'chef' Then
    RoleCaps := 'browse,create_issue,edit_issue,delete_issue,transition,comment,assign,rank,manage_sprints,create_project'
  Else If Role = 'membre' Then RoleCaps := 'browse,create_issue,edit_issue,transition,comment,assign,rank'
  Else If Role = 'lecteur' Then RoleCaps := 'browse'
  Else RoleCaps := '';
End;

Function RoleLabel(Role : String) : String;
Begin
  If Role = 'admin' Then RoleLabel := 'Administrateur'
  Else If Role = 'chef' Then RoleLabel := 'Chef de projet'
  Else If Role = 'membre' Then RoleLabel := 'Membre'
  Else If Role = 'lecteur' Then RoleLabel := 'Lecteur'
  Else RoleLabel := Role;
End;

Function RoleOptions : String;
Begin
  RoleOptions := 'lecteur=Lecteur|membre=Membre|chef=Chef de projet|admin=Administrateur';
End;

Function ValidRole(Role : String) : Boolean;
Begin
  ValidRole := RoleCaps(Role) <> '';
End;

Function RoleCan(Role, Cap : String) : Boolean;
Var C : String;
Begin
  C := RoleCaps(Role);
  RoleCan := (C = '*') Or InList(Cap, C);
End;

Function Can(Cap : String) : Boolean;
Begin
  If UserId = 0 Then Can := False Else Can := RoleCan(UserRole, Cap);
End;

Function IsAdmin : Boolean;
Begin
  IsAdmin := (UserId > 0) And (UserRole = 'admin');
End;

Procedure Deny(Why : String);
Begin
  Response.Status := '403 Forbidden';
  WriteLn('<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Accès refusé - JURON</title>' +
          '<link rel="stylesheet" href="/SHARED/JURON.CSS"></head><body class="login"><div class="dialog">' +
          '<div class="titlebar">Accès refusé</div><div class="panel"><p>' + H(Why) + '</p>' +
          '<p>Votre rôle : ' + H(RoleLabel(UserRole)) + '.</p>' +
          '<p><a class="button" href="/DASHBOARD.PSP">Tableau de bord</a></p></div></div></body></html>');
  LogAct(0, 'Accès refusé', UserLogin + ' : ' + Clip(Why, 80) + ' (' + Request.ServerVariables('URL') + ')');
  Response.End;
End;

Procedure Require(Cap : String);
Begin
  RequireLogin;
  If Can(Cap) Then Exit;
  Deny('Votre rôle ne permet pas d''ouvrir cette page.');
End;

Function CsrfToken : String;
Var T : String;
Begin
  T := Session('jrcsrf');
  If T = '' Then
  Begin
    T := NEWTOKEN;
    Session('jrcsrf') := T;
  End;
  CsrfToken := T;
End;

Function CsrfField : String;
Begin
  CsrfField := '<input type="hidden" name="csrf" value="' + CsrfToken + '">';
End;

Function CsrfOk : Boolean;
Begin
  CsrfOk := (Request.Form('csrf') <> '') And (Request.Form('csrf') = Session('jrcsrf'));
End;

Function CsrfGetOk : Boolean;
Begin
  CsrfGetOk := (Request.QueryString('csrf') <> '') And (Request.QueryString('csrf') = Session('jrcsrf'));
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
  If Length(Pass) < 8 Then Err := 'Le mot de passe doit avoir au moins 8 caractères.'
  Else If Not (L And D) Then Err := 'Le mot de passe doit contenir au moins une lettre et un chiffre.';
  PasswordRule := Err = '';
End;

Function SetPassword(Id : Integer; Pass : String; Var Err : String) : Boolean;
Var Salt : String;
Begin
  SetPassword := False;
  If Not PasswordRule(Pass, Err) Then Exit;
  Salt := NewSalt;
  Db.Execute('UPDATE JrUser SET Salt = ' + SqlS(Salt) + ', PassHash = ' + SqlS(HashPassword(Salt, Pass)) +
             ', FailCount = 0, LockedUntil = '''' WHERE Id = ' + IntToStr(Id));
  LogAct(0, 'Mot de passe', 'changé (utilisateur ' + IntToStr(Id) + ')');
  SetPassword := True;
End;

Function ValidLogin(S : String) : Boolean;
Var K : Integer; C : String; Ok : Boolean;
Begin
  Ok := (Length(S) >= 2) And (Length(S) <= 30);
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If Not (((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (C = '.') Or
       (C = '_') Or (C = '-')) Then Ok := False;
  End;
  ValidLogin := Ok;
End;

Initialization
  UserId := 0;
  If DbInstalled Then LoadUser(StrToIntDef(Session('jruid'), 0));
End.

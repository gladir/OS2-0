{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - connexion, mots de passe sales, roles et
                capacites (Administrateur, Editeur, Auteur, Contributeur,
                Abonne), jeton contre la falsification de requete (CSRF).
}

Unit CmsSec;

{ Mots de passe : jamais en clair ni dans un journal. Le sel est un jeton
  aleatoire de 128 bits (NewToken du Serveur Web) ; l'empreinte est 1000
  tours de SHA-256 de sel:mot de passe. Cinq echecs verrouillent le compte
  15 minutes.

  Roles (comme les roles habituels d'un CMS) et capacites :
    admin    Administrateur : tout (reglages, apparence, extensions,
             utilisateurs, sauvegardes) ;
    editeur  Editeur : tous les articles et toutes les pages, categories,
             moderation des commentaires, medias ;
    auteur   Auteur : publie ses propres articles, envoie des medias ;
    contrib  Contributeur : ecrit ses articles, qui attendent la relecture
             d'un editeur (etat "En attente") ; pas de medias ;
    abonne   Abonne : son profil seulement.
  Can('publish_posts') dit si l'utilisateur connecte a la capacite ;
  Require('manage_options') arrete la page (403) sinon.

  CSRF : chaque formulaire de l'administration porte le champ cache csrf
  (CsrfField) dont la valeur est gardee dans la session ; CsrfOk le
  verifie avant toute modification. }

Interface

Uses CmsCore, CmsDb;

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
{ 'admin=Administrateur|editeur=Editeur|...' pour les listes de choix }
Function RoleOptions : String;
Function ValidRole(Role : String) : Boolean;
Function RoleCan(Role, Cap : String) : Boolean;
Function Can(Cap : String) : Boolean;
Procedure Require(Cap : String);
Function CsrfToken : String;
Function CsrfField : String;
Function CsrfOk : Boolean;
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
  Rs := Db.Query('SELECT Login, DisplayName, Email, Role, Active FROM CmsUser WHERE Id = ' + IntToStr(Id));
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
  Rs := Db.Query('SELECT Id, Salt, PassHash, Active, FailCount, LockedUntil FROM CmsUser WHERE Login = ' + SqlS(Login));
  If Rs.Eof Then
  Begin
    Rs.Close;
    LogAct('Connexion refusée', 'identifiant inconnu : ' + Clip(Login, 30));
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
      Db.Execute('UPDATE CmsUser SET FailCount = 0, LockedUntil = ' + SqlS(FormatDateTime(DateAdd('n', 15, Now), 9)) +
                 ' WHERE Id = ' + IntToStr(Id));
      Msg := 'Trop d''essais : le compte est verrouillé 15 minutes.';
    End
    Else Db.Execute('UPDATE CmsUser SET FailCount = ' + IntToStr(Fails) + ' WHERE Id = ' + IntToStr(Id));
    LogAct('Connexion refusée', Login + ' : mot de passe incorrect (' + IntToStr(Fails) + ')');
    Exit;
  End;
  Db.Execute('UPDATE CmsUser SET FailCount = 0, LockedUntil = '''', LastLogin = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  Session('cmsuid') := IntToStr(Id);
  Session('cmscsrf') := NEWTOKEN;
  LoadUser(Id);
  LogAct('Connexion', Login);
  Msg := '';
  TryLogin := True;
End;

Procedure Logout;
Begin
  If UserId > 0 Then LogAct('Déconnexion', UserLogin);
  Session('cmsuid') := '';
  Session('cmscsrf') := '';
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
  Else If Role = 'editeur' Then
    RoleCaps := 'read,edit_posts,edit_others_posts,publish_posts,delete_posts,delete_others_posts,edit_pages,' +
                'publish_pages,manage_categories,moderate_comments,upload_files,edit_others_media,unfiltered_html'
  Else If Role = 'auteur' Then RoleCaps := 'read,edit_posts,publish_posts,delete_posts,upload_files'
  Else If Role = 'contrib' Then RoleCaps := 'read,edit_posts,delete_posts'
  Else If Role = 'abonne' Then RoleCaps := 'read'
  Else RoleCaps := '';
End;

Function RoleLabel(Role : String) : String;
Begin
  If Role = 'admin' Then RoleLabel := 'Administrateur'
  Else If Role = 'editeur' Then RoleLabel := 'Éditeur'
  Else If Role = 'auteur' Then RoleLabel := 'Auteur'
  Else If Role = 'contrib' Then RoleLabel := 'Contributeur'
  Else If Role = 'abonne' Then RoleLabel := 'Abonné'
  Else RoleLabel := Role;
End;

Function RoleOptions : String;
Begin
  RoleOptions := 'abonne=Abonné|contrib=Contributeur|auteur=Auteur|editeur=Éditeur|admin=Administrateur';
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

Procedure Require(Cap : String);
Begin
  RequireLogin;
  If Can(Cap) Then Exit;
  Response.Status := '403 Forbidden';
  WriteLn('<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Accès refusé</title>' +
          '<link rel="stylesheet" href="/SHARED/ADMIN.CSS"></head><body class="denied"><div class="box">' +
          '<h1>Accès refusé</h1><p>Votre rôle (' + H(RoleLabel(UserRole)) + ') ne permet pas d''ouvrir cette page.</p>' +
          '<p><a href="/ADMIN/INDEX.PSP">Retour au tableau de bord</a></p></div></body></html>');
  LogAct('Accès refusé', UserLogin + ' : ' + Cap + ' (' + Request.ServerVariables('URL') + ')');
  Response.End;
End;

Function CsrfToken : String;
Var T : String;
Begin
  T := Session('cmscsrf');
  If T = '' Then
  Begin
    T := NEWTOKEN;
    Session('cmscsrf') := T;
  End;
  CsrfToken := T;
End;

Function CsrfField : String;
Begin
  CsrfField := '<input type="hidden" name="csrf" value="' + CsrfToken + '">';
End;

Function CsrfOk : Boolean;
Begin
  CsrfOk := (Request.Form('csrf') <> '') And (Request.Form('csrf') = Session('cmscsrf'));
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
  Db.Execute('UPDATE CmsUser SET Salt = ' + SqlS(Salt) + ', PassHash = ' + SqlS(HashPassword(Salt, Pass)) +
             ', FailCount = 0, LockedUntil = '''' WHERE Id = ' + IntToStr(Id));
  LogAct('Mot de passe', 'changé (utilisateur ' + IntToStr(Id) + ')');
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
  If DbInstalled Then LoadUser(StrToIntDef(Session('cmsuid'), 0));
End.

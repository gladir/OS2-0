{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - utilisateurs : creation, modification,
                role, suppression (contenu attribue a un autre), profil.
}

Unit CmsUser;

{ CmsUser (USERS.DAT) : Login (unique, 2 a 30 lettres, chiffres, . _ -),
  DisplayName, Email (unique), Role (admin, editeur, auteur, contrib,
  abonne), Salt et PassHash (CmsSec.HashPassword), Active, FailCount,
  LockedUntil, LastLogin, Created, Bio, Url.
  Regles : seul un administrateur gere les utilisateurs ; on ne se
  supprime pas soi-meme ; le dernier administrateur actif ne peut pas
  perdre son role ni etre desactive ou supprime ; les articles d'un
  utilisateur supprime sont attribues a un autre. }

Interface

Uses CmsCore, CmsDb, CmsSec;

Function UserCreate(Login, Display, Email, Role, Pass : String; Var Id : Integer; Var Err : String) : Boolean;
Function UserUpdate(Id : Integer; Display, Email, Role, Bio, Url : String; Active : Boolean; Var Err : String) : Boolean;
Function UserDelete(Id, ReassignTo : Integer; Var Err : String) : Boolean;
Function AdminCount : Integer;

Implementation

Function AdminCount : Integer;
Begin
  AdminCount := DbCount('CmsUser', 'Role = ''admin'' AND Active = 1');
End;

Function UserCreate(Login, Display, Email, Role, Pass : String; Var Id : Integer; Var Err : String) : Boolean;
Var Salt : String;
Begin
  UserCreate := False;
  Err := ''; Id := 0;
  Login := Trim(Login); Email := Trim(Email);
  If Not ValidLogin(Login) Then Err := 'Identifiant invalide : 2 à 30 lettres, chiffres, point, tiret ou soulignement.'
  Else If DbCount('CmsUser', 'Login = ' + SqlS(Login)) > 0 Then Err := 'Cet identifiant existe déjà.'
  Else If Not ValidEmail(Email) Then Err := 'Adresse électronique invalide.'
  Else If DbCount('CmsUser', 'Email = ' + SqlS(Email)) > 0 Then Err := 'Cette adresse électronique est déjà utilisée.'
  Else If Not ValidRole(Role) Then Err := 'Rôle inconnu.'
  Else If Length(Display) > 60 Then Err := 'Nom affiché trop long (60 caractères au plus).'
  Else If Not PasswordRule(Pass, Err) Then ;
  If Err <> '' Then Exit;
  If Display = '' Then Display := Login;
  Salt := NewSalt;
  Db.Execute('INSERT INTO CmsUser (Login, DisplayName, Email, Role, Salt, PassHash, Active, FailCount, LockedUntil, ' +
             'LastLogin, Created, Bio, Url) VALUES (' + SqlS(Login) + ', ' + SqlS(Display) + ', ' + SqlS(Email) + ', ' +
             SqlS(Role) + ', ' + SqlS(Salt) + ', ' + SqlS(HashPassword(Salt, Pass)) + ', 1, 0, '''', '''', ' +
             SqlS(NowIso) + ', '''', '''')');
  Id := DbLastId;
  LogAct('Utilisateur créé', Login + ' (' + RoleLabel(Role) + ')');
  UserCreate := True;
End;

Function UserUpdate(Id : Integer; Display, Email, Role, Bio, Url : String; Active : Boolean; Var Err : String) : Boolean;
Var Rs : RecordSet; OldRole : String; OldActive : Integer;
Begin
  UserUpdate := False;
  Err := '';
  Rs := Db.Query('SELECT Role, Active FROM CmsUser WHERE Id = ' + IntToStr(Id));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Err := 'Utilisateur introuvable.';
    Exit;
  End;
  OldRole := Rs['Role']; OldActive := Rs['Active'];
  Rs.Close;
  Email := Trim(Email);
  If Role = '' Then Role := OldRole;
  If Not ValidEmail(Email) Then Err := 'Adresse électronique invalide.'
  Else If DbCount('CmsUser', 'Email = ' + SqlS(Email) + ' AND Id <> ' + IntToStr(Id)) > 0 Then
    Err := 'Cette adresse électronique est déjà utilisée.'
  Else If Not ValidRole(Role) Then Err := 'Rôle inconnu.'
  Else If (Url <> '') And Not ValidUrl(Url) Then Err := 'Adresse du site invalide (http://...).'
  Else If Length(Display) > 60 Then Err := 'Nom affiché trop long (60 caractères au plus).'
  Else If (OldRole = 'admin') And (OldActive = 1) And ((Role <> 'admin') Or Not Active) And (AdminCount <= 1) Then
    Err := 'C''est le dernier administrateur : il garde son rôle et reste actif.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE CmsUser SET DisplayName = ' + SqlS(Display) + ', Email = ' + SqlS(Email) + ', Role = ' + SqlS(Role) +
             ', Bio = ' + SqlS(Clip(Bio, 250)) + ', Url = ' + SqlS(Url) + ', Active = ' + IfS(Active, '1', '0') +
             ' WHERE Id = ' + IntToStr(Id));
  If OldRole <> Role Then LogAct('Rôle changé', 'utilisateur ' + IntToStr(Id) + ' : ' + RoleLabel(OldRole) + ' -> ' + RoleLabel(Role))
  Else LogAct('Utilisateur modifié', 'utilisateur ' + IntToStr(Id));
  UserUpdate := True;
End;

Function UserDelete(Id, ReassignTo : Integer; Var Err : String) : Boolean;
Var L : String;
Begin
  UserDelete := False;
  Err := '';
  L := DbScalar('SELECT Login FROM CmsUser WHERE Id = ' + IntToStr(Id));
  If L = '' Then Err := 'Utilisateur introuvable.'
  Else If Id = UserId Then Err := 'Vous ne pouvez pas supprimer votre propre compte.'
  Else If (DbScalar('SELECT Role FROM CmsUser WHERE Id = ' + IntToStr(Id)) = 'admin') And (AdminCount <= 1) Then
    Err := 'C''est le dernier administrateur.'
  Else If (ReassignTo = Id) Or (DbCount('CmsUser', 'Id = ' + IntToStr(ReassignTo)) = 0) Then
    Err := 'Choisissez à qui attribuer son contenu.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE CmsPost SET AuthorId = ' + IntToStr(ReassignTo) + ' WHERE AuthorId = ' + IntToStr(Id));
  Db.Execute('UPDATE CmsMedia SET AuthorId = ' + IntToStr(ReassignTo) + ' WHERE AuthorId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CmsUser WHERE Id = ' + IntToStr(Id));
  LogAct('Utilisateur supprimé', L + ' (contenu attribué à ' + IntToStr(ReassignTo) + ')');
  UserDelete := True;
End;

End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - administration des utilisateurs et des roles :
                identifiant unique, role obligatoire, le dernier
                administrateur actif ne peut pas etre desactive ni perdre
                son role ; privileges des roles par module.
}

Unit UpUsers;

Interface

Uses UpCore, UpDb, UpSec;

Const
  Modules = 'CRM|SALES|FINANCE|INVENTORY|ADMIN|STUDIO';

Function ModuleLabel(M : String) : String;
Function UserSave(Var Id : Integer; Login, FullName, Email : String; RoleId, Active : Integer; Pass : String;
                  Var Err : String) : Boolean;
Function RoleSave(Var Id : Integer; Name, Descr, Privs : String; Var Err : String) : Boolean;
Function RoleDelete(Id : Integer; Var Err : String) : Boolean;
{ niveau d'un module dans une chaine de privileges ('-', 'R', 'W') }
Function PrivOf(Privs, Module : String) : String;
{ nombre d'administrateurs actifs (role avec ADMIN=W ou *=W) }
Function ActiveAdmins(ExceptId : Integer) : Integer;

Implementation

Function ModuleLabel(M : String) : String;
Begin
  If M = 'CRM' Then ModuleLabel := 'Clients (CRM)'
  Else If M = 'SALES' Then ModuleLabel := 'Ventes'
  Else If M = 'FINANCE' Then ModuleLabel := 'Finances'
  Else If M = 'INVENTORY' Then ModuleLabel := 'Inventaire'
  Else If M = 'ADMIN' Then ModuleLabel := 'Administration'
  Else If M = 'STUDIO' Then ModuleLabel := 'Studio'
  Else ModuleLabel := M;
End;

Function PrivOf(Privs, Module : String) : String;
Var S, Item, L : String; P, Q : Integer;
Begin
  L := '-';
  S := Privs + ';';
  While S <> '' Do
  Begin
    P := Pos(';', S);
    Item := Trim(Copy(S, 1, P - 1));
    S := Copy(S, P + 1, 1000);
    Q := Pos('=', Item);
    If Q > 0 Then
    Begin
      If Copy(Item, 1, Q - 1) = '*' Then L := UpperCase(Copy(Item, Q + 1, 1))
      Else If UpperCase(Copy(Item, 1, Q - 1)) = Module Then
      Begin
        PrivOf := UpperCase(Copy(Item, Q + 1, 1));
        Exit;
      End;
    End;
  End;
  PrivOf := L;
End;

Function ActiveAdmins(ExceptId : Integer) : Integer;
Var Rs : RecordSet; N : Integer;
Begin
  N := 0;
  Rs := Db.Query('SELECT Id, RoleId FROM SecUser WHERE Active = 1');
  While Not Rs.Eof Do
  Begin
    If (Rs['Id'] <> ExceptId) And
       (PrivOf(DbScalar('SELECT Privs FROM SecRole WHERE Id = ' + IntToStr(Rs['RoleId'])), 'ADMIN') = 'W') Then N := N + 1;
    Rs.Next;
  End;
  Rs.Close;
  ActiveAdmins := N;
End;

Function ValidIdentLogin(S : String) : Boolean;
Var K : Integer; C : String; Ok : Boolean;
Begin
  Ok := (Length(S) >= 3) And (Length(S) <= 30);
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If Not (((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '.') Or (C = '-') Or (C = '_')) Then Ok := False;
  End;
  ValidIdentLogin := Ok;
End;

Function UserSave(Var Id : Integer; Login, FullName, Email : String; RoleId, Active : Integer; Pass : String;
                  Var Err : String) : Boolean;
Var Salt : String; NewAdmin : Boolean;
Begin
  UserSave := False;
  Err := '';
  Login := LowerCase(Login);
  NewAdmin := PrivOf(DbScalar('SELECT Privs FROM SecRole WHERE Id = ' + IntToStr(RoleId)), 'ADMIN') = 'W';
  If Not ValidIdentLogin(Login) Then Err := 'Identifiant : 3 à 30 lettres, chiffres, point ou tiret.'
  Else If DbCount('SecRole', 'Id = ' + IntToStr(RoleId)) = 0 Then Err := 'Choisissez un rôle.'
  Else If Not ValidEmail(Email) Then Err := 'Le courriel n''est pas valide.'
  Else If DbCount('SecUser', 'Login = ' + SqlS(Login) + ' AND Id <> ' + IntToStr(Id)) > 0 Then Err := 'Cet identifiant existe déjà.'
  Else If (Id > 0) And ((Active = 0) Or Not NewAdmin) And (ActiveAdmins(Id) = 0) Then
    Err := 'Il doit rester au moins un administrateur actif.'
  Else If (Id = 0) And (Pass = '') Then Err := 'Donnez un mot de passe au nouvel utilisateur.'
  Else If Pass <> '' Then
    If Not PasswordRule(Pass, Err) Then Exit;
  If Err <> '' Then Exit;
  If Id = 0 Then
  Begin
    Salt := NewSalt;
    Db.Execute('INSERT INTO SecUser (Login, FullName, Email, RoleId, Salt, PassHash, Active, FailCount, LockedUntil, LastLogin, ' +
               'Created) VALUES (' + SqlS(Login) + ', ' + SqlS(FullName) + ', ' + SqlS(Email) + ', ' + IntToStr(RoleId) + ', ' +
               SqlS(Salt) + ', ' + SqlS(HashPassword(Salt, Pass)) + ', ' + IntToStr(Active) + ', 0, '''', '''', ' +
               SqlS(NowIso) + ')');
    Id := Db.LastInsertId;
    Audit('SecUser', Id, 'Création', Login);
  End
  Else
  Begin
    Db.Execute('UPDATE SecUser SET Login = ' + SqlS(Login) + ', FullName = ' + SqlS(FullName) + ', Email = ' + SqlS(Email) +
               ', RoleId = ' + IntToStr(RoleId) + ', Active = ' + IntToStr(Active) + ' WHERE Id = ' + IntToStr(Id));
    If Pass <> '' Then
      If Not SetPassword(Id, Pass, Err) Then Exit;
    Audit('SecUser', Id, 'Modification', Login);
  End;
  UserSave := True;
End;

Function RoleSave(Var Id : Integer; Name, Descr, Privs : String; Var Err : String) : Boolean;
Begin
  RoleSave := False;
  Err := '';
  If Name = '' Then Err := 'Le nom du rôle est obligatoire.'
  Else If DbCount('SecRole', 'Name = ' + SqlS(Name) + ' AND Id <> ' + IntToStr(Id)) > 0 Then Err := 'Ce rôle existe déjà.'
  Else If (Id > 0) And (PrivOf(Privs, 'ADMIN') <> 'W') And
          (PrivOf(DbScalar('SELECT Privs FROM SecRole WHERE Id = ' + IntToStr(Id)), 'ADMIN') = 'W') Then
  Begin
    { retirer l'administration a ce role : il faut un autre administrateur }
    Db.Execute('UPDATE SecRole SET Privs = ' + SqlS(Privs) + ' WHERE Id = ' + IntToStr(Id));
    If ActiveAdmins(0) = 0 Then
    Begin
      Db.Execute('UPDATE SecRole SET Privs = ''*=W'' WHERE Id = ' + IntToStr(Id));
      Err := 'Il doit rester au moins un administrateur actif.';
    End;
  End;
  If Err <> '' Then Exit;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO SecRole (Name, Description, Privs) VALUES (' + SqlS(Name) + ', ' + SqlS(Descr) + ', ' + SqlS(Privs) + ')');
    Id := Db.LastInsertId;
    Audit('SecRole', Id, 'Création', Name);
  End
  Else
  Begin
    Db.Execute('UPDATE SecRole SET Name = ' + SqlS(Name) + ', Description = ' + SqlS(Descr) + ', Privs = ' + SqlS(Privs) +
               ' WHERE Id = ' + IntToStr(Id));
    Audit('SecRole', Id, 'Modification', Name + ' : ' + Privs);
  End;
  RoleSave := True;
End;

Function RoleDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  RoleDelete := False;
  Err := '';
  If DbCount('SecUser', 'RoleId = ' + IntToStr(Id)) > 0 Then
  Begin
    Err := 'Des utilisateurs ont ce rôle.';
    Exit;
  End;
  Db.Execute('DELETE FROM SecRole WHERE Id = ' + IntToStr(Id));
  Audit('SecRole', Id, 'Suppression', '');
  RoleDelete := True;
End;

End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - comptes des utilisateurs : creation, modification,
                desactivation, noms affiches (avec un petit cache), listes
                de choix et avatars (initiales).
}

Unit JrUser;

{ Un compte (table JrUser) : identifiant, nom affiche, adresse, role
  global (JrSec), empreinte et sel du mot de passe, actif, compteur
  d'echecs, verrou, derniere connexion. On ne supprime pas un compte qui
  a des tickets (il est desactive : son nom reste sur l'historique) ;
  le dernier administrateur actif garde son role.
  UName(Id) rend le nom affiche ; les pages en demandent beaucoup (une
  ligne par ticket, sans jointure SQL) : les noms deja lus sont gardes
  dans un tableau le temps de la page.
  Avatar(Id) : les initiales du nom dans une pastille de couleur (la
  couleur vient du numero de l'utilisateur). }

Interface

Uses JrCore, JrDb, JrSec;

Function UserCreate(Login, Display, Email, Role, Pass : String; Var Id : Integer; Var Err : String) : Boolean;
Function UserUpdate(Id : Integer; Display, Email, Role : String; Active : Boolean; Var Err : String) : Boolean;
Function UserDelete(Id : Integer; Var Err : String) : Boolean;
Function AdminCount : Integer;
Function UName(Id : Integer) : String;
Function ULogin(Id : Integer) : String;
Function Initials(S : String) : String;
Function Avatar(Id : Integer) : String;
Function UserLink(Id : Integer) : String;
{ 'id=nom|id=nom' : utilisateurs actifs (Ids : liste '1,4,7' ou '' pour tous) }
Function UserOptions(Ids : String) : String;

Implementation

Var
  UcId : Array[1..64] Of Integer;
  UcNm : Array[1..64] Of String;
  UcLg : Array[1..64] Of String;
  UcN : Integer;

Function AdminCount : Integer;
Begin
  AdminCount := DbCount('JrUser', 'Role = ''admin'' AND Active = 1');
End;

Function UserCreate(Login, Display, Email, Role, Pass : String; Var Id : Integer; Var Err : String) : Boolean;
Var Salt : String;
Begin
  UserCreate := False;
  Err := ''; Id := 0;
  Login := Trim(Login); Email := Trim(Email); Display := Trim(Display);
  If Not ValidLogin(Login) Then Err := 'Identifiant invalide : 2 à 30 lettres, chiffres, point, tiret ou soulignement.'
  Else If DbCount('JrUser', 'Login = ' + SqlS(Login)) > 0 Then Err := 'Cet identifiant existe déjà.'
  Else If Not ValidEmail(Email) Then Err := 'Adresse électronique invalide.'
  Else If DbCount('JrUser', 'Email = ' + SqlS(Email)) > 0 Then Err := 'Cette adresse électronique est déjà utilisée.'
  Else If Not ValidRole(Role) Then Err := 'Rôle inconnu.'
  Else If Length(Display) > 60 Then Err := 'Nom affiché trop long (60 caractères au plus).'
  Else If Not PasswordRule(Pass, Err) Then ;
  If Err <> '' Then Exit;
  If Display = '' Then Display := Login;
  Salt := NewSalt;
  Db.Execute('INSERT INTO JrUser (Login, DisplayName, Email, Role, Salt, PassHash, Active, FailCount, LockedUntil, ' +
             'LastLogin, Created) VALUES (' + SqlS(Login) + ', ' + SqlS(Display) + ', ' + SqlS(Email) + ', ' +
             SqlS(Role) + ', ' + SqlS(Salt) + ', ' + SqlS(HashPassword(Salt, Pass)) + ', 1, 0, '''', '''', ' +
             SqlS(NowIso) + ')');
  Id := DbLastId;
  LogAct(0, 'Utilisateur créé', Login + ' (' + RoleLabel(Role) + ')');
  UserCreate := True;
End;

Function UserUpdate(Id : Integer; Display, Email, Role : String; Active : Boolean; Var Err : String) : Boolean;
Var Rs : RecordSet; OldRole : String; OldActive : Integer;
Begin
  UserUpdate := False;
  Err := '';
  Rs := Db.Query('SELECT Role, Active FROM JrUser WHERE Id = ' + IntToStr(Id));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Err := 'Utilisateur introuvable.';
    Exit;
  End;
  OldRole := Rs['Role']; OldActive := Rs['Active'];
  Rs.Close;
  Email := Trim(Email); Display := Trim(Display);
  If Role = '' Then Role := OldRole;
  If Not ValidEmail(Email) Then Err := 'Adresse électronique invalide.'
  Else If DbCount('JrUser', 'Email = ' + SqlS(Email) + ' AND Id <> ' + IntToStr(Id)) > 0 Then
    Err := 'Cette adresse électronique est déjà utilisée.'
  Else If Not ValidRole(Role) Then Err := 'Rôle inconnu.'
  Else If Length(Display) > 60 Then Err := 'Nom affiché trop long (60 caractères au plus).'
  Else If (OldRole = 'admin') And (OldActive = 1) And ((Role <> 'admin') Or Not Active) And (AdminCount <= 1) Then
    Err := 'C''est le dernier administrateur : il garde son rôle et reste actif.';
  If Err <> '' Then Exit;
  If Display = '' Then Display := ULogin(Id);
  Db.Execute('UPDATE JrUser SET DisplayName = ' + SqlS(Display) + ', Email = ' + SqlS(Email) + ', Role = ' + SqlS(Role) +
             ', Active = ' + IfS(Active, '1', '0') + ' WHERE Id = ' + IntToStr(Id));
  If OldRole <> Role Then LogAct(0, 'Rôle changé', ULogin(Id) + ' : ' + RoleLabel(OldRole) + ' -> ' + RoleLabel(Role))
  Else LogAct(0, 'Utilisateur modifié', ULogin(Id));
  UcN := 0;
  UserUpdate := True;
End;

Function UserDelete(Id : Integer; Var Err : String) : Boolean;
Var L : String;
Begin
  UserDelete := False;
  Err := '';
  L := DbScalar('SELECT Login FROM JrUser WHERE Id = ' + IntToStr(Id));
  If L = '' Then Err := 'Utilisateur introuvable.'
  Else If Id = UserId Then Err := 'Vous ne pouvez pas supprimer votre propre compte.'
  Else If (DbScalar('SELECT Role FROM JrUser WHERE Id = ' + IntToStr(Id)) = 'admin') And (AdminCount <= 1) Then
    Err := 'C''est le dernier administrateur.'
  Else If DbCount('JrIssue', 'ReporterId = ' + IntToStr(Id) + ' OR AssigneeId = ' + IntToStr(Id)) +
          DbCount('JrComment', 'AuthorId = ' + IntToStr(Id)) > 0 Then
    Err := 'Ce compte a des tickets ou des commentaires : désactivez-le plutôt (son nom reste dans l''historique).';
  If Err <> '' Then Exit;
  Db.Execute('DELETE FROM JrMember WHERE UserId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrFilter WHERE OwnerId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrUser WHERE Id = ' + IntToStr(Id));
  LogAct(0, 'Utilisateur supprimé', L);
  UcN := 0;
  UserDelete := True;
End;

Procedure UcLoad(Id : Integer);
Var Rs : RecordSet; K : Integer;
Begin
  For K := 1 To UcN Do
    If UcId[K] = Id Then Exit;
  If UcN >= 64 Then UcN := 0;
  UcN := UcN + 1;
  UcId[UcN] := Id; UcNm[UcN] := ''; UcLg[UcN] := '';
  Rs := Db.Query('SELECT Login, DisplayName FROM JrUser WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    UcLg[UcN] := Rs['Login'];
    UcNm[UcN] := Rs['DisplayName'];
    If UcNm[UcN] = '' Then UcNm[UcN] := UcLg[UcN];
  End;
  Rs.Close;
End;

Function UName(Id : Integer) : String;
Var K : Integer;
Begin
  UName := '';
  If Id <= 0 Then Exit;
  UcLoad(Id);
  For K := 1 To UcN Do
    If UcId[K] = Id Then UName := UcNm[K];
End;

Function ULogin(Id : Integer) : String;
Var K : Integer;
Begin
  ULogin := '';
  If Id <= 0 Then Exit;
  UcLoad(Id);
  For K := 1 To UcN Do
    If UcId[K] = Id Then ULogin := UcLg[K];
End;

Function Initials(S : String) : String;
Var R : String; P : Integer;
Begin
  S := Trim(S);
  R := FirstChar(S);
  P := Pos(' ', S);
  If P > 0 Then R := R + FirstChar(Trim(Copy(S, P + 1, 80)))
  Else If Length(R) = 1 Then R := R + LowerCase(Copy(S, 2, 1));
  Initials := R;
End;

Function Avatar(Id : Integer) : String;
Var C : String;
Begin
  If Id <= 0 Then
  Begin
    Avatar := '<b class="av av0" title="Non assigné">--</b>';
    Exit;
  End;
  C := IntToStr(Id Mod 6 + 1);
  Avatar := '<b class="av av' + C + '" title="' + H(UName(Id)) + '">' + H(Initials(UName(Id))) + '</b>';
End;

Function UserLink(Id : Integer) : String;
Begin
  If Id <= 0 Then UserLink := '<i>Non assigné</i>'
  Else UserLink := Avatar(Id) + ' ' + H(UName(Id));
End;

Function UserOptions(Ids : String) : String;
Var Rs : RecordSet; R, W : String;
Begin
  R := '';
  W := 'Active = 1';
  If Ids <> '' Then W := W + ' AND Id IN (' + Ids + ')';
  Rs := Db.Query('SELECT Id, DisplayName, Login FROM JrUser WHERE ' + W + ' ORDER BY DisplayName');
  While Not Rs.Eof Do
  Begin
    If R <> '' Then R := R + '|';
    R := R + IntToStr(Rs['Id']) + '=' + StrReplace(StrReplace(Rs['DisplayName'], '|', '/'), '=', '-');
    Rs.Next;
  End;
  Rs.Close;
  UserOptions := R;
End;

Initialization
  UcN := 0;
End.

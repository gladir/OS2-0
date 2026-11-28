{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - contacts : regles (nom, courriel, compte
                existant), lecture, enregistrement, suppression.
}

Unit UpContac;

Interface

Uses UpCore, UpDb, UpRel;

Type
  TContact = Record
    Id, AccountId : Integer;
    FirstName, LastName, JobTitle, Email, Phone, Mobile, City : String;
    OwnerId : Integer;
    Notes, Created, Modified : String;
  End;

Procedure ContactNew(Var C : TContact);
Function ContactLoad(Id : Integer; Var C : TContact) : Boolean;
Procedure ContactFromForm(Var C : TContact);
Function ContactSave(Var C : TContact; Var Err : String) : Boolean;
Function ContactDelete(Id : Integer; Var Err : String) : Boolean;
Function ContactName(Id : Integer) : String;

Implementation

Procedure ContactNew(Var C : TContact);
Begin
  C.Id := 0; C.AccountId := 0; C.FirstName := ''; C.LastName := ''; C.JobTitle := ''; C.Email := ''; C.Phone := '';
  C.Mobile := ''; C.City := ''; C.OwnerId := DbUserId; C.Notes := ''; C.Created := ''; C.Modified := '';
End;

Function ContactLoad(Id : Integer; Var C : TContact) : Boolean;
Var Rs : RecordSet;
Begin
  ContactNew(C);
  Rs := Db.Query('SELECT * FROM CrmContact WHERE Id = ' + IntToStr(Id));
  ContactLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    C.Id := Rs['Id']; C.AccountId := Rs['AccountId']; C.FirstName := Rs['FirstName']; C.LastName := Rs['LastName'];
    C.JobTitle := Rs['JobTitle']; C.Email := Rs['Email']; C.Phone := Rs['Phone']; C.Mobile := Rs['Mobile'];
    C.City := Rs['City']; C.OwnerId := Rs['OwnerId']; C.Notes := Rs['Notes']; C.Created := Rs['Created'];
    C.Modified := Rs['Modified'];
  End;
  Rs.Close;
End;

Procedure ContactFromForm(Var C : TContact);
Begin
  C.AccountId := ParamInt('AccountId', 0); C.FirstName := Param('FirstName'); C.LastName := Param('LastName');
  C.JobTitle := Param('JobTitle'); C.Email := Param('Email'); C.Phone := Param('Phone'); C.Mobile := Param('Mobile');
  C.City := Param('City'); C.OwnerId := ParamInt('OwnerId', DbUserId); C.Notes := Param('Notes');
End;

Function ContactSave(Var C : TContact; Var Err : String) : Boolean;
Var Now_ : String;
Begin
  ContactSave := False;
  Err := '';
  If C.LastName = '' Then Err := 'Le nom de famille est obligatoire.'
  Else If Not ValidEmail(C.Email) Then Err := 'Le courriel n''est pas valide.'
  Else If (C.AccountId > 0) And (DbCount('CrmAccount', 'Id = ' + IntToStr(C.AccountId)) = 0) Then Err := 'Compte inconnu.'
  Else If (C.Email <> '') And (DbCount('CrmContact', 'Email = ' + SqlS(C.Email) + ' AND Id <> ' + IntToStr(C.Id)) > 0) Then
    Err := 'Un autre contact utilise déjà ce courriel.';
  If Err <> '' Then Exit;
  Now_ := NowIso;
  If C.Id = 0 Then
  Begin
    Db.Execute('INSERT INTO CrmContact (AccountId, FirstName, LastName, JobTitle, Email, Phone, Mobile, City, OwnerId, Notes, ' +
               'Created, Modified) VALUES (' + IntToStr(C.AccountId) + ', ' + SqlS(C.FirstName) + ', ' + SqlS(C.LastName) +
               ', ' + SqlS(C.JobTitle) + ', ' + SqlS(C.Email) + ', ' + SqlS(C.Phone) + ', ' + SqlS(C.Mobile) + ', ' +
               SqlS(C.City) + ', ' + IntToStr(C.OwnerId) + ', ' + SqlS(C.Notes) + ', ' + SqlS(Now_) + ', ' + SqlS(Now_) + ')');
    C.Id := Db.LastInsertId;
    Audit('CrmContact', C.Id, 'Création', C.FirstName + ' ' + C.LastName);
  End
  Else
  Begin
    Db.Execute('UPDATE CrmContact SET AccountId = ' + IntToStr(C.AccountId) + ', FirstName = ' + SqlS(C.FirstName) +
               ', LastName = ' + SqlS(C.LastName) + ', JobTitle = ' + SqlS(C.JobTitle) + ', Email = ' + SqlS(C.Email) +
               ', Phone = ' + SqlS(C.Phone) + ', Mobile = ' + SqlS(C.Mobile) + ', City = ' + SqlS(C.City) + ', OwnerId = ' +
               IntToStr(C.OwnerId) + ', Notes = ' + SqlS(C.Notes) + ', Modified = ' + SqlS(Now_) + ' WHERE Id = ' + IntToStr(C.Id));
    Audit('CrmContact', C.Id, 'Modification', C.FirstName + ' ' + C.LastName);
  End;
  ContactSave := True;
End;

Function ContactDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  ContactDelete := False;
  Err := '';
  If DbCount('SalOrder', 'ContactId = ' + IntToStr(Id)) > 0 Then
  Begin
    Err := 'Ce contact figure sur des commandes.';
    Exit;
  End;
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Contact', Id, Err) Then
  Begin
    ContactDelete := False;
    Exit;
  End;
  RelOnDelete('Contact', Id);
  Db.Execute('UPDATE CrmOpportunity SET ContactId = 0 WHERE ContactId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ''Contact''');
  Db.Execute('DELETE FROM CrmContact WHERE Id = ' + IntToStr(Id));
  Audit('CrmContact', Id, 'Suppression', '');
  ContactDelete := True;
End;

Function ContactName(Id : Integer) : String;
Var Rs : RecordSet;
Begin
  ContactName := '';
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT FirstName, LastName FROM CrmContact WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then ContactName := Trim(Rs['FirstName'] + ' ' + Rs['LastName']);
  Rs.Close;
End;

End.

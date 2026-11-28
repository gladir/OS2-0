{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - comptes clients : regles d'affaires (champs
                obligatoires, courriel, limite de credit, numero de compte
                automatique, suppression interdite s'il reste des
                commandes ou des factures), lecture et enregistrement.
}

Unit UpAcct;

Interface

Uses UpCore, UpDb, UpRel;

Type
  TAccount = Record
    Id : Integer;
    AccountNo, Name, Industry, Phone, Email, Website, Address, City, Province, PostalCode, Country : String;
    CreditLimit : Double;
    Status : String;
    OwnerId : Integer;
    Notes, Created, Modified : String;
  End;

Const
  AccountStatuses = 'Actif|Inactif';
  Industries = '|Alimentation|Commerce de détail|Construction|Éducation|Fabrication|Finance|Gouvernement|Informatique|Santé|Services|Transport|Autre';

Procedure AccountNew(Var A : TAccount);
Function AccountLoad(Id : Integer; Var A : TAccount) : Boolean;
{ lit les champs du formulaire }
Procedure AccountFromForm(Var A : TAccount);
Function AccountValidate(Var A : TAccount; Var Err : String) : Boolean;
{ cree ou met a jour ; Err : premiere regle non respectee }
Function AccountSave(Var A : TAccount; Var Err : String) : Boolean;
Function AccountDelete(Id : Integer; Var Err : String) : Boolean;
Function AccountName(Id : Integer) : String;
{ chiffre d'affaires (commandes confirmees et suivantes) et solde du }
Function AccountRevenue(Id : Integer) : Double;
Function AccountBalance(Id : Integer) : Double;

Implementation

Procedure AccountNew(Var A : TAccount);
Begin
  A.Id := 0; A.AccountNo := ''; A.Name := ''; A.Industry := ''; A.Phone := ''; A.Email := ''; A.Website := '';
  A.Address := ''; A.City := ''; A.Province := 'Québec'; A.PostalCode := ''; A.Country := 'Canada';
  A.CreditLimit := 0; A.Status := 'Actif'; A.OwnerId := DbUserId; A.Notes := ''; A.Created := ''; A.Modified := '';
End;

Function AccountLoad(Id : Integer; Var A : TAccount) : Boolean;
Var Rs : RecordSet;
Begin
  AccountNew(A);
  Rs := Db.Query('SELECT * FROM CrmAccount WHERE Id = ' + IntToStr(Id));
  AccountLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    A.Id := Rs['Id']; A.AccountNo := Rs['AccountNo']; A.Name := Rs['Name']; A.Industry := Rs['Industry'];
    A.Phone := Rs['Phone']; A.Email := Rs['Email']; A.Website := Rs['Website']; A.Address := Rs['Address'];
    A.City := Rs['City']; A.Province := Rs['Province']; A.PostalCode := Rs['PostalCode']; A.Country := Rs['Country'];
    A.CreditLimit := NumOf(Rs['CreditLimit']); A.Status := Rs['Status']; A.OwnerId := Rs['OwnerId'];
    A.Notes := Rs['Notes']; A.Created := Rs['Created']; A.Modified := Rs['Modified'];
  End;
  Rs.Close;
End;

Procedure AccountFromForm(Var A : TAccount);
Begin
  A.Name := Param('Name'); A.Industry := Param('Industry'); A.Phone := Param('Phone'); A.Email := Param('Email');
  A.Website := Param('Website'); A.Address := Param('Address'); A.City := Param('City'); A.Province := Param('Province');
  A.PostalCode := UpperCase(Param('PostalCode')); A.Country := Param('Country');
  A.CreditLimit := ParamNum('CreditLimit'); A.Status := Param('Status'); A.OwnerId := ParamInt('OwnerId', DbUserId);
  A.Notes := Param('Notes');
End;

Function AccountValidate(Var A : TAccount; Var Err : String) : Boolean;
Begin
  Err := '';
  If Length(A.Name) < 2 Then Err := 'Le nom du compte est obligatoire.'
  Else If Not ValidEmail(A.Email) Then Err := 'Le courriel n''est pas valide.'
  Else If A.CreditLimit < 0 Then Err := 'La limite de crédit ne peut pas être négative.'
  Else If (A.Status <> 'Actif') And (A.Status <> 'Inactif') Then Err := 'Statut inconnu.'
  Else If DbCount('CrmAccount', 'Name = ' + SqlS(A.Name) + ' AND Id <> ' + IntToStr(A.Id)) > 0 Then
    Err := 'Un autre compte porte déjà ce nom.';
  AccountValidate := Err = '';
End;

Function AccountSave(Var A : TAccount; Var Err : String) : Boolean;
Var Now_ : String;
Begin
  AccountSave := False;
  If Not AccountValidate(A, Err) Then Exit;
  Now_ := NowIso;
  If A.Id = 0 Then
  Begin
    A.AccountNo := NextNumber('ACCOUNT', 'CPT-');
    Db.Execute('INSERT INTO CrmAccount (AccountNo, Name, Industry, Phone, Email, Website, Address, City, Province, ' +
               'PostalCode, Country, CreditLimit, Status, OwnerId, Notes, Created, Modified) VALUES (' +
               SqlS(A.AccountNo) + ', ' + SqlS(A.Name) + ', ' + SqlS(A.Industry) + ', ' + SqlS(A.Phone) + ', ' +
               SqlS(A.Email) + ', ' + SqlS(A.Website) + ', ' + SqlS(A.Address) + ', ' + SqlS(A.City) + ', ' +
               SqlS(A.Province) + ', ' + SqlS(A.PostalCode) + ', ' + SqlS(A.Country) + ', ' + SqlN(A.CreditLimit) + ', ' +
               SqlS(A.Status) + ', ' + IntToStr(A.OwnerId) + ', ' + SqlS(A.Notes) + ', ' + SqlS(Now_) + ', ' +
               SqlS(Now_) + ')');
    A.Id := Db.LastInsertId;
    Audit('CrmAccount', A.Id, 'Création', A.AccountNo + ' ' + A.Name);
  End
  Else
  Begin
    Db.Execute('UPDATE CrmAccount SET Name = ' + SqlS(A.Name) + ', Industry = ' + SqlS(A.Industry) + ', Phone = ' +
               SqlS(A.Phone) + ', Email = ' + SqlS(A.Email) + ', Website = ' + SqlS(A.Website) + ', Address = ' +
               SqlS(A.Address) + ', City = ' + SqlS(A.City) + ', Province = ' + SqlS(A.Province) + ', PostalCode = ' +
               SqlS(A.PostalCode) + ', Country = ' + SqlS(A.Country) + ', CreditLimit = ' + SqlN(A.CreditLimit) +
               ', Status = ' + SqlS(A.Status) + ', OwnerId = ' + IntToStr(A.OwnerId) + ', Notes = ' + SqlS(A.Notes) +
               ', Modified = ' + SqlS(Now_) + ' WHERE Id = ' + IntToStr(A.Id));
    Audit('CrmAccount', A.Id, 'Modification', A.Name);
  End;
  AccountSave := True;
End;

Function AccountDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  AccountDelete := False;
  Err := '';
  If DbCount('SalOrder', 'AccountId = ' + IntToStr(Id)) > 0 Then
    Err := 'Ce compte a des commandes : rendez-le plutôt inactif.'
  Else If DbCount('FinInvoice', 'AccountId = ' + IntToStr(Id)) > 0 Then
    Err := 'Ce compte a des factures : rendez-le plutôt inactif.';
  If Err <> '' Then Exit;
  { les contacts et opportunites du compte le perdent ; ses activites sont supprimees }
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Account', Id, Err) Then
  Begin
    AccountDelete := False;
    Exit;
  End;
  RelOnDelete('Account', Id);
  Db.Execute('UPDATE CrmContact SET AccountId = 0 WHERE AccountId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CrmOpportunity WHERE AccountId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ''Account''');
  Db.Execute('DELETE FROM CrmAccount WHERE Id = ' + IntToStr(Id));
  Audit('CrmAccount', Id, 'Suppression', '');
  AccountDelete := True;
End;

Function AccountName(Id : Integer) : String;
Begin
  If Id <= 0 Then AccountName := '' Else AccountName := DbScalar('SELECT Name FROM CrmAccount WHERE Id = ' + IntToStr(Id));
End;

Function AccountRevenue(Id : Integer) : Double;
Begin
  AccountRevenue := NumOf(DbScalar('SELECT SUM(Total) FROM SalOrder WHERE AccountId = ' + IntToStr(Id) +
                    ' AND Status <> ''Brouillon'' AND Status <> ''Annulée'''));
End;

Function AccountBalance(Id : Integer) : Double;
Begin
  AccountBalance := NumOf(DbScalar('SELECT SUM(Total - Paid) FROM FinInvoice WHERE AccountId = ' + IntToStr(Id) +
                    ' AND Status = ''Ouverte'''));
End;

End.

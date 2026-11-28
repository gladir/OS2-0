{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - pistes (prospects) : enregistrement, et
                qualification comme dans Dynamics : la piste devient un
                compte (nouveau ou existant), un contact et une opportunite.
}

Unit UpLead;

Interface

Uses UpCore, UpDb, UpAcct, UpContac, UpOpp, UpRel;

Const
  LeadStatuses = 'Nouvelle|Contactée|Qualifiée|Disqualifiée';
  LeadSources = '|Site Web|Salon|Référence|Publicité|Appel entrant|Partenaire|Autre';

Type
  TLead = Record
    Id : Integer;
    Subject, FirstName, LastName, Company, Email, Phone, Source, Status : String;
    EstValue : Double;
    OwnerId, AccountId, OppId : Integer;
    Notes : String;
  End;

Procedure LeadNew(Var L : TLead);
Function LeadLoad(Id : Integer; Var L : TLead) : Boolean;
Procedure LeadFromForm(Var L : TLead);
Function LeadSave(Var L : TLead; Var Err : String) : Boolean;
{ qualifie : cree (ou reprend, s'il porte le meme nom) le compte, cree le
  contact et l'opportunite ; rend l'opportunite creee }
Function LeadQualify(Id : Integer; Var OppId : Integer; Var Err : String) : Boolean;
Function LeadDisqualify(Id : Integer; Var Err : String) : Boolean;
Function LeadDelete(Id : Integer; Var Err : String) : Boolean;

Implementation

Procedure LeadNew(Var L : TLead);
Begin
  L.Id := 0; L.Subject := ''; L.FirstName := ''; L.LastName := ''; L.Company := ''; L.Email := ''; L.Phone := '';
  L.Source := ''; L.Status := 'Nouvelle'; L.EstValue := 0; L.OwnerId := DbUserId; L.AccountId := 0; L.OppId := 0;
  L.Notes := '';
End;

Function LeadLoad(Id : Integer; Var L : TLead) : Boolean;
Var Rs : RecordSet;
Begin
  LeadNew(L);
  Rs := Db.Query('SELECT * FROM CrmLead WHERE Id = ' + IntToStr(Id));
  LeadLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    L.Id := Rs['Id']; L.Subject := Rs['Subject']; L.FirstName := Rs['FirstName']; L.LastName := Rs['LastName'];
    L.Company := Rs['Company']; L.Email := Rs['Email']; L.Phone := Rs['Phone']; L.Source := Rs['Source'];
    L.Status := Rs['Status']; L.EstValue := NumOf(Rs['EstValue']); L.OwnerId := Rs['OwnerId'];
    L.AccountId := Rs['AccountId']; L.OppId := Rs['OppId']; L.Notes := Rs['Notes'];
  End;
  Rs.Close;
End;

Procedure LeadFromForm(Var L : TLead);
Begin
  L.Subject := Param('Subject'); L.FirstName := Param('FirstName'); L.LastName := Param('LastName');
  L.Company := Param('Company'); L.Email := Param('Email'); L.Phone := Param('Phone'); L.Source := Param('Source');
  If (Param('Status') = 'Nouvelle') Or (Param('Status') = 'Contactée') Then L.Status := Param('Status');
  L.EstValue := ParamNum('EstValue'); L.OwnerId := ParamInt('OwnerId', DbUserId); L.Notes := Param('Notes');
End;

Function LeadSave(Var L : TLead; Var Err : String) : Boolean;
Var Now_ : String;
Begin
  LeadSave := False;
  Err := '';
  If L.Subject = '' Then Err := 'L''objet de la piste est obligatoire.'
  Else If (L.LastName = '') And (L.Company = '') Then Err := 'Indiquez au moins le nom ou l''entreprise.'
  Else If Not ValidEmail(L.Email) Then Err := 'Le courriel n''est pas valide.'
  Else If L.EstValue < 0 Then Err := 'La valeur estimée ne peut pas être négative.';
  If Err <> '' Then Exit;
  Now_ := NowIso;
  If L.Id = 0 Then
  Begin
    Db.Execute('INSERT INTO CrmLead (Subject, FirstName, LastName, Company, Email, Phone, Source, Status, EstValue, OwnerId, ' +
               'AccountId, OppId, Notes, Created, Modified) VALUES (' + SqlS(L.Subject) + ', ' + SqlS(L.FirstName) + ', ' +
               SqlS(L.LastName) + ', ' + SqlS(L.Company) + ', ' + SqlS(L.Email) + ', ' + SqlS(L.Phone) + ', ' + SqlS(L.Source) +
               ', ' + SqlS(L.Status) + ', ' + SqlN(L.EstValue) + ', ' + IntToStr(L.OwnerId) + ', 0, 0, ' + SqlS(L.Notes) + ', ' +
               SqlS(Now_) + ', ' + SqlS(Now_) + ')');
    L.Id := Db.LastInsertId;
    Audit('CrmLead', L.Id, 'Création', L.Subject);
  End
  Else
  Begin
    Db.Execute('UPDATE CrmLead SET Subject = ' + SqlS(L.Subject) + ', FirstName = ' + SqlS(L.FirstName) + ', LastName = ' +
               SqlS(L.LastName) + ', Company = ' + SqlS(L.Company) + ', Email = ' + SqlS(L.Email) + ', Phone = ' + SqlS(L.Phone) +
               ', Source = ' + SqlS(L.Source) + ', Status = ' + SqlS(L.Status) + ', EstValue = ' + SqlN(L.EstValue) +
               ', OwnerId = ' + IntToStr(L.OwnerId) + ', Notes = ' + SqlS(L.Notes) + ', Modified = ' + SqlS(Now_) +
               ' WHERE Id = ' + IntToStr(L.Id));
    Audit('CrmLead', L.Id, 'Modification', L.Subject);
  End;
  LeadSave := True;
End;

Function LeadQualify(Id : Integer; Var OppId : Integer; Var Err : String) : Boolean;
Var L : TLead; A : TAccount; C : TContact; O : TOpp; Ex : String;
Begin
  LeadQualify := False;
  OppId := 0;
  If Not LeadLoad(Id, L) Then
  Begin
    Err := 'Piste introuvable.';
    Exit;
  End;
  If (L.Status = 'Qualifiée') Or (L.Status = 'Disqualifiée') Then
  Begin
    Err := 'Cette piste est déjà fermée (' + L.Status + ').';
    Exit;
  End;
  { compte : celui qui porte deja ce nom, sinon un nouveau }
  If L.Company = '' Then L.Company := Trim(L.FirstName + ' ' + L.LastName);
  Ex := DbScalar('SELECT Id FROM CrmAccount WHERE Name = ' + SqlS(L.Company));
  If Ex <> '' Then
  Begin
    If Not AccountLoad(StrToInt(Ex), A) Then Exit;
  End
  Else
  Begin
    AccountNew(A);
    A.Name := L.Company; A.Phone := L.Phone; A.OwnerId := L.OwnerId;
    A.Notes := 'Créé par la qualification de la piste « ' + L.Subject + ' ».';
    If Not AccountSave(A, Err) Then Exit;
  End;
  ContactNew(C);
  C.AccountId := A.Id; C.FirstName := L.FirstName; C.LastName := L.LastName; C.Email := L.Email; C.Phone := L.Phone;
  C.OwnerId := L.OwnerId;
  If C.LastName = '' Then C.LastName := L.Company;
  { courriel deja connu : on garde le contact existant }
  Ex := '';
  If C.Email <> '' Then Ex := DbScalar('SELECT Id FROM CrmContact WHERE Email = ' + SqlS(C.Email));
  If Ex <> '' Then C.Id := StrToInt(Ex)
  Else If Not ContactSave(C, Err) Then Exit;
  OppNew(O);
  O.Name := L.Subject; O.AccountId := A.Id; O.ContactId := C.Id; O.Amount := L.EstValue; O.OwnerId := L.OwnerId;
  O.Notes := 'Issue de la piste n° ' + IntToStr(L.Id) + '.';
  If Not OppSave(O, Err) Then Exit;
  Db.Execute('UPDATE CrmLead SET Status = ''Qualifiée'', AccountId = ' + IntToStr(A.Id) + ', OppId = ' + IntToStr(O.Id) +
             ', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  Audit('CrmLead', Id, 'Qualification', 'compte ' + A.AccountNo + ', opportunité ' + IntToStr(O.Id));
  OppId := O.Id;
  LeadQualify := True;
End;

Function LeadDisqualify(Id : Integer; Var Err : String) : Boolean;
Begin
  Err := '';
  Db.Execute('UPDATE CrmLead SET Status = ''Disqualifiée'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
  Audit('CrmLead', Id, 'Disqualification', '');
  LeadDisqualify := True;
End;

Function LeadDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  Err := '';
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Lead', Id, Err) Then
  Begin
    LeadDelete := False;
    Exit;
  End;
  RelOnDelete('Lead', Id);
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ''Lead''');
  Db.Execute('DELETE FROM CrmLead WHERE Id = ' + IntToStr(Id));
  Audit('CrmLead', Id, 'Suppression', '');
  LeadDelete := True;
End;

End.

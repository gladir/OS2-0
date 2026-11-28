{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - opportunites : etapes du cycle de vente,
                probabilite par etape, regles de cloture (gagnee : montant
                et compte obligatoires ; perdue : probabilite 0).
}

Unit UpOpp;

Interface

Uses UpCore, UpDb, UpRel;

Const
  OppStages = 'Qualification|Proposition|Négociation|Gagnée|Perdue';

Type
  TOpp = Record
    Id, AccountId, ContactId : Integer;
    Name : String;
    Amount : Double;
    Probability : Integer;
    Stage, CloseDate : String;
    OwnerId : Integer;
    Notes : String;
  End;

Procedure OppNew(Var O : TOpp);
Function OppLoad(Id : Integer; Var O : TOpp) : Boolean;
Procedure OppFromForm(Var O : TOpp);
{ probabilite habituelle d'une etape }
Function StageProbability(Stage : String) : Integer;
Function OppSave(Var O : TOpp; Var Err : String) : Boolean;
{ change l'etape (avance d'une etape, gagne ou perd) }
Function OppSetStage(Id : Integer; Stage : String; Var Err : String) : Boolean;
Function OppDelete(Id : Integer; Var Err : String) : Boolean;
Function OppIsOpen(Stage : String) : Boolean;

Implementation

Procedure OppNew(Var O : TOpp);
Begin
  O.Id := 0; O.AccountId := 0; O.ContactId := 0; O.Name := ''; O.Amount := 0; O.Probability := 10;
  O.Stage := 'Qualification'; O.CloseDate := AddDaysIso(TodayIso, 30); O.OwnerId := DbUserId; O.Notes := '';
End;

Function OppLoad(Id : Integer; Var O : TOpp) : Boolean;
Var Rs : RecordSet;
Begin
  OppNew(O);
  Rs := Db.Query('SELECT * FROM CrmOpportunity WHERE Id = ' + IntToStr(Id));
  OppLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    O.Id := Rs['Id']; O.AccountId := Rs['AccountId']; O.ContactId := Rs['ContactId']; O.Name := Rs['Name'];
    O.Amount := NumOf(Rs['Amount']); O.Probability := Rs['Probability']; O.Stage := Rs['Stage'];
    O.CloseDate := Rs['CloseDate']; O.OwnerId := Rs['OwnerId']; O.Notes := Rs['Notes'];
  End;
  Rs.Close;
End;

Procedure OppFromForm(Var O : TOpp);
Begin
  O.Name := Param('Name'); O.AccountId := ParamInt('AccountId', 0); O.ContactId := ParamInt('ContactId', 0);
  O.Amount := ParamNum('Amount'); O.Probability := ParamInt('Probability', O.Probability); O.Stage := Param('Stage');
  O.CloseDate := Param('CloseDate'); O.OwnerId := ParamInt('OwnerId', DbUserId); O.Notes := Param('Notes');
End;

Function StageProbability(Stage : String) : Integer;
Begin
  If Stage = 'Qualification' Then StageProbability := 10
  Else If Stage = 'Proposition' Then StageProbability := 50
  Else If Stage = 'Négociation' Then StageProbability := 75
  Else If Stage = 'Gagnée' Then StageProbability := 100
  Else StageProbability := 0;
End;

Function OppIsOpen(Stage : String) : Boolean;
Begin
  OppIsOpen := (Stage <> 'Gagnée') And (Stage <> 'Perdue');
End;

Function OppSave(Var O : TOpp; Var Err : String) : Boolean;
Var Now_ : String;
Begin
  OppSave := False;
  Err := '';
  If Pos('|' + O.Stage + '|', '|' + OppStages + '|') = 0 Then O.Stage := 'Qualification';
  { gagnee ou perdue : la probabilite suit l'etape }
  If Not OppIsOpen(O.Stage) Then O.Probability := StageProbability(O.Stage);
  If O.Name = '' Then Err := 'Le nom de l''opportunité est obligatoire.'
  Else If O.AccountId <= 0 Then Err := 'Choisissez le compte.'
  Else If O.Amount < 0 Then Err := 'Le montant ne peut pas être négatif.'
  Else If (O.Probability < 0) Or (O.Probability > 100) Then Err := 'La probabilité va de 0 à 100 %.'
  Else If Not ValidDate(O.CloseDate) Then Err := 'Date de clôture invalide (AAAA-MM-JJ).'
  Else If (O.Stage = 'Gagnée') And (O.Amount <= 0) Then Err := 'Une opportunité gagnée doit avoir un montant.';
  If Err <> '' Then Exit;
  Now_ := NowIso;
  If O.Id = 0 Then
  Begin
    Db.Execute('INSERT INTO CrmOpportunity (Name, AccountId, ContactId, Amount, Probability, Stage, CloseDate, OwnerId, Notes, ' +
               'Created, Modified) VALUES (' + SqlS(O.Name) + ', ' + IntToStr(O.AccountId) + ', ' + IntToStr(O.ContactId) +
               ', ' + SqlN(O.Amount) + ', ' + IntToStr(O.Probability) + ', ' + SqlS(O.Stage) + ', ' + SqlS(O.CloseDate) +
               ', ' + IntToStr(O.OwnerId) + ', ' + SqlS(O.Notes) + ', ' + SqlS(Now_) + ', ' + SqlS(Now_) + ')');
    O.Id := Db.LastInsertId;
    Audit('CrmOpportunity', O.Id, 'Création', O.Name);
  End
  Else
  Begin
    Db.Execute('UPDATE CrmOpportunity SET Name = ' + SqlS(O.Name) + ', AccountId = ' + IntToStr(O.AccountId) + ', ContactId = ' +
               IntToStr(O.ContactId) + ', Amount = ' + SqlN(O.Amount) + ', Probability = ' + IntToStr(O.Probability) +
               ', Stage = ' + SqlS(O.Stage) + ', CloseDate = ' + SqlS(O.CloseDate) + ', OwnerId = ' + IntToStr(O.OwnerId) +
               ', Notes = ' + SqlS(O.Notes) + ', Modified = ' + SqlS(Now_) + ' WHERE Id = ' + IntToStr(O.Id));
    Audit('CrmOpportunity', O.Id, 'Modification', O.Name + ' (' + O.Stage + ')');
  End;
  OppSave := True;
End;

Function OppSetStage(Id : Integer; Stage : String; Var Err : String) : Boolean;
Var O : TOpp;
Begin
  OppSetStage := False;
  If Not OppLoad(Id, O) Then
  Begin
    Err := 'Opportunité introuvable.';
    Exit;
  End;
  O.Stage := Stage;
  O.Probability := StageProbability(Stage);
  If Not OppIsOpen(Stage) Then O.CloseDate := TodayIso;
  OppSetStage := OppSave(O, Err);
End;

Function OppDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  OppDelete := False;
  Err := '';
  If DbCount('SalOrder', 'OppId = ' + IntToStr(Id)) > 0 Then
  Begin
    Err := 'Une commande provient de cette opportunité.';
    Exit;
  End;
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Opportunity', Id, Err) Then
  Begin
    OppDelete := False;
    Exit;
  End;
  RelOnDelete('Opportunity', Id);
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ''Opportunity''');
  Db.Execute('DELETE FROM CrmOpportunity WHERE Id = ' + IntToStr(Id));
  Audit('CrmOpportunity', Id, 'Suppression', '');
  OppDelete := True;
End;

End.

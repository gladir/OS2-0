{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - activites (appels, courriels, rendez-vous,
                taches) rattachees a un compte, un contact, une piste ou une
                opportunite ; echeances et retards.
}

Unit UpActiv;

Interface

Uses UpCore, UpDb;

Const
  ActivityKinds = 'Appel|Courriel|Rendez-vous|Tâche';

Type
  TActivity = Record
    Id : Integer;
    Kind, Subject, RegEntity : String;
    RegId : Integer;
    DueDate : String;
    Done, OwnerId : Integer;
    Notes : String;
  End;

Procedure ActivityNew(Var A : TActivity);
Function ActivityLoad(Id : Integer; Var A : TActivity) : Boolean;
Procedure ActivityFromForm(Var A : TActivity);
Function ActivitySave(Var A : TActivity; Var Err : String) : Boolean;
Function ActivityComplete(Id : Integer) : Boolean;
Function ActivityDelete(Id : Integer) : Boolean;
{ lien et nom de l'enregistrement concerne }
Function RegardingUrl(Entity : String; Id : Integer) : String;
Function RegardingName(Entity : String; Id : Integer) : String;

Implementation

Procedure ActivityNew(Var A : TActivity);
Begin
  A.Id := 0; A.Kind := 'Appel'; A.Subject := ''; A.RegEntity := ''; A.RegId := 0; A.DueDate := TodayIso; A.Done := 0;
  A.OwnerId := DbUserId; A.Notes := '';
End;

Function ActivityLoad(Id : Integer; Var A : TActivity) : Boolean;
Var Rs : RecordSet;
Begin
  ActivityNew(A);
  Rs := Db.Query('SELECT * FROM CrmActivity WHERE Id = ' + IntToStr(Id));
  ActivityLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    A.Id := Rs['Id']; A.Kind := Rs['Kind']; A.Subject := Rs['Subject']; A.RegEntity := Rs['RegEntity'];
    A.RegId := Rs['RegId']; A.DueDate := Rs['DueDate']; A.Done := Rs['Done']; A.OwnerId := Rs['OwnerId'];
    A.Notes := Rs['Notes'];
  End;
  Rs.Close;
End;

Procedure ActivityFromForm(Var A : TActivity);
Begin
  A.Kind := Param('Kind'); A.Subject := Param('Subject'); A.DueDate := Param('DueDate');
  A.Done := Ord(ParamBool('Done')); A.OwnerId := ParamInt('OwnerId', DbUserId); A.Notes := Param('Notes');
  If Param('RegEntity') <> '' Then
  Begin
    A.RegEntity := Param('RegEntity'); A.RegId := ParamInt('RegId', 0);
  End;
End;

Function ActivitySave(Var A : TActivity; Var Err : String) : Boolean;
Begin
  ActivitySave := False;
  Err := '';
  If Pos('|' + A.Kind + '|', '|' + ActivityKinds + '|') = 0 Then Err := 'Type d''activité inconnu.'
  Else If A.Subject = '' Then Err := 'L''objet est obligatoire.'
  Else If Not ValidDate(A.DueDate) Then Err := 'Échéance invalide (AAAA-MM-JJ).';
  If Err <> '' Then Exit;
  If A.Id = 0 Then
  Begin
    Db.Execute('INSERT INTO CrmActivity (Kind, Subject, RegEntity, RegId, DueDate, Done, OwnerId, Notes, Created) VALUES (' +
               SqlS(A.Kind) + ', ' + SqlS(A.Subject) + ', ' + SqlS(A.RegEntity) + ', ' + IntToStr(A.RegId) + ', ' +
               SqlS(A.DueDate) + ', ' + IntToStr(A.Done) + ', ' + IntToStr(A.OwnerId) + ', ' + SqlS(A.Notes) + ', ' +
               SqlS(NowIso) + ')');
    A.Id := Db.LastInsertId;
    Audit('CrmActivity', A.Id, 'Création', A.Kind + ' : ' + A.Subject);
  End
  Else
  Begin
    Db.Execute('UPDATE CrmActivity SET Kind = ' + SqlS(A.Kind) + ', Subject = ' + SqlS(A.Subject) + ', DueDate = ' +
               SqlS(A.DueDate) + ', Done = ' + IntToStr(A.Done) + ', OwnerId = ' + IntToStr(A.OwnerId) + ', Notes = ' +
               SqlS(A.Notes) + ' WHERE Id = ' + IntToStr(A.Id));
    Audit('CrmActivity', A.Id, 'Modification', A.Subject);
  End;
  ActivitySave := True;
End;

Function ActivityComplete(Id : Integer) : Boolean;
Begin
  Db.Execute('UPDATE CrmActivity SET Done = 1 WHERE Id = ' + IntToStr(Id));
  Audit('CrmActivity', Id, 'Terminée', '');
  ActivityComplete := True;
End;

Function ActivityDelete(Id : Integer) : Boolean;
Begin
  Db.Execute('DELETE FROM CrmActivity WHERE Id = ' + IntToStr(Id));
  Audit('CrmActivity', Id, 'Suppression', '');
  ActivityDelete := True;
End;

Function RegardingUrl(Entity : String; Id : Integer) : String;
Begin
  If Entity = 'Account' Then RegardingUrl := '/CRM/ACCOUNT.PSP?id=' + IntToStr(Id)
  Else If Entity = 'Contact' Then RegardingUrl := '/CRM/CONTACT.PSP?id=' + IntToStr(Id)
  Else If Entity = 'Lead' Then RegardingUrl := '/CRM/LEAD.PSP?id=' + IntToStr(Id)
  Else If Entity = 'Opportunity' Then RegardingUrl := '/CRM/OPP.PSP?id=' + IntToStr(Id)
  Else If Entity = 'Order' Then RegardingUrl := '/SALES/ORDER.PSP?id=' + IntToStr(Id)
  Else If Entity <> '' Then RegardingUrl := '/STUDIO/ENTITIES/RECORD.PSP?e=' + Entity + '&id=' + IntToStr(Id)
  Else RegardingUrl := '';
End;

Function RegardingName(Entity : String; Id : Integer) : String;
Var S : String;
Begin
  S := '';
  If Entity = 'Account' Then S := DbScalar('SELECT Name FROM CrmAccount WHERE Id = ' + IntToStr(Id))
  Else If Entity = 'Contact' Then S := DbScalar('SELECT LastName FROM CrmContact WHERE Id = ' + IntToStr(Id))
  Else If Entity = 'Lead' Then S := DbScalar('SELECT Subject FROM CrmLead WHERE Id = ' + IntToStr(Id))
  Else If Entity = 'Opportunity' Then S := DbScalar('SELECT Name FROM CrmOpportunity WHERE Id = ' + IntToStr(Id))
  Else If Entity = 'Order' Then S := DbScalar('SELECT OrderNo FROM SalOrder WHERE Id = ' + IntToStr(Id))
  Else If Entity <> '' Then S := Entity + ' #' + IntToStr(Id);
  RegardingName := S;
End;

End.

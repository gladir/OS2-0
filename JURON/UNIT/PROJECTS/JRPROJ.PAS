{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - projets : cle (PROJ), nom, responsable, type de
                tableau (Scrum ou Kanban), limites d'encours, membres et
                droits d'acces a un projet.
}

Unit JrProj;

{ Un projet (table JrProject) a une cle de 2 a 10 lettres majuscules ou
  chiffres (commencant par une lettre) qui prefixe ses tickets : la cle
  DEMO donne DEMO-1, DEMO-2... (NextNum garde le prochain numero ; une
  cle ne change plus une fois le projet cree, comme les numeros de ses
  tickets). BoardType : 'scrum' (backlog et sprints, tableau du sprint
  actif) ou 'kanban' (tableau continu, limites d'encours WipProg et
  WipRev des colonnes En cours et En revue, 0 = sans limite).

  Membres (table JrMember) : un projet n'est visible que de ses membres
  et des administrateurs. Le createur en devient le responsable (LeadId)
  et le premier membre. Droits dans un projet P :
    CanBrowse(P)  voir (administrateur, ou membre) ;
    CanWork(P)    creer, modifier, faire avancer des tickets (voir, et
                  role Membre au moins) ;
    CanSprint(P)  gerer les sprints (voir, et role Chef de projet) ;
    CanManage(P)  reglages et membres (administrateur, ou chef de projet
                  responsable du projet).
  ProjFilter('ProjectId') donne la condition SQL des projets visibles
  (listes de tickets, recherche, tableau de bord).
  ProjLoad(Id) remplit les variables Cur* du projet courant. }

Interface

Uses JrCore, JrDb, JrSec, JrText, JrUser;

Var
  CurPId, CurPLead, CurPWipProg, CurPWipRev : Integer;
  CurPKey, CurPName, CurPBoard, CurPDesc : String;

Function ValidKey(K : String) : Boolean;
Function ProjIdByKey(Key : String) : Integer;
Function ProjLoad(Id : Integer) : Boolean;
Function ProjKeyOf(Id : Integer) : String;
Function ProjNameOf(Id : Integer) : String;
Function IsMember(P, U : Integer) : Boolean;
Function CanBrowse(P : Integer) : Boolean;
Function CanWork(P : Integer) : Boolean;
Function CanSprint(P : Integer) : Boolean;
Function CanManage(P : Integer) : Boolean;
Function VisibleProjects : String;
Function ProjFilter(Col : String) : String;
Function ProjOptions(WorkOnly : Boolean) : String;
Function MemberIds(P : Integer) : String;
Function ProjCreate(Key, Name, Desc, Board : String; LeadId : Integer; Var Id : Integer; Var Err : String) : Boolean;
Function ProjUpdate(Id : Integer; Name, Desc, Board : String; LeadId, WipProg, WipRev : Integer; Var Err : String) : Boolean;
Function ProjDelete(Id : Integer; Var Err : String) : Boolean;
Function MemberAdd(P, U : Integer; Var Err : String) : Boolean;
Function MemberDel(P, U : Integer; Var Err : String) : Boolean;
Function BoardLabel(B : String) : String;

Implementation

Var
  PcId : Array[1..32] Of Integer;
  PcKey : Array[1..32] Of String;
  PcName : Array[1..32] Of String;
  PcN : Integer;
  VisCache : String;
  VisDone : Boolean;

Function ValidKey(K : String) : Boolean;
Var C : String;
Begin
  C := Copy(K, 1, 1);
  ValidKey := (Length(K) >= 2) And (Length(K) <= 10) And OnlyAlnum(K) And (C >= 'A') And (C <= 'Z');
End;

Function ProjIdByKey(Key : String) : Integer;
Begin
  ProjIdByKey := StrToIntDef(DbScalar('SELECT Id FROM JrProject WHERE PKey = ' + SqlS(UpperCase(Key))), 0);
End;

Function ProjLoad(Id : Integer) : Boolean;
Var Rs : RecordSet;
Begin
  ProjLoad := False;
  CurPId := 0; CurPKey := ''; CurPName := ''; CurPBoard := 'scrum'; CurPLead := 0; CurPDesc := '';
  CurPWipProg := 0; CurPWipRev := 0;
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT * FROM JrProject WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    CurPId := Id;
    CurPKey := Rs['PKey'];
    CurPName := Rs['Name'];
    CurPBoard := Rs['BoardType'];
    CurPLead := Rs['LeadId'];
    CurPDesc := Rs['Description'];
    CurPWipProg := Rs['WipProg'];
    CurPWipRev := Rs['WipRev'];
    ProjLoad := True;
  End;
  Rs.Close;
End;

Procedure PcLoad(Id : Integer);
Var Rs : RecordSet; K : Integer;
Begin
  For K := 1 To PcN Do
    If PcId[K] = Id Then Exit;
  If PcN >= 32 Then PcN := 0;
  PcN := PcN + 1;
  PcId[PcN] := Id; PcKey[PcN] := ''; PcName[PcN] := '';
  Rs := Db.Query('SELECT PKey, Name FROM JrProject WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    PcKey[PcN] := Rs['PKey'];
    PcName[PcN] := Rs['Name'];
  End;
  Rs.Close;
End;

Function ProjKeyOf(Id : Integer) : String;
Var K : Integer;
Begin
  ProjKeyOf := '';
  PcLoad(Id);
  For K := 1 To PcN Do
    If PcId[K] = Id Then ProjKeyOf := PcKey[K];
End;

Function ProjNameOf(Id : Integer) : String;
Var K : Integer;
Begin
  ProjNameOf := '';
  PcLoad(Id);
  For K := 1 To PcN Do
    If PcId[K] = Id Then ProjNameOf := PcName[K];
End;

Function IsMember(P, U : Integer) : Boolean;
Begin
  IsMember := DbCount('JrMember', 'ProjectId = ' + IntToStr(P) + ' AND UserId = ' + IntToStr(U)) > 0;
End;

Function CanBrowse(P : Integer) : Boolean;
Begin
  If (UserId = 0) Or (P <= 0) Then CanBrowse := False
  Else If IsAdmin Then CanBrowse := True
  Else CanBrowse := InList(IntToStr(P), VisibleProjects);
End;

Function CanWork(P : Integer) : Boolean;
Begin
  CanWork := CanBrowse(P) And Can('edit_issue');
End;

Function CanSprint(P : Integer) : Boolean;
Begin
  CanSprint := CanBrowse(P) And Can('manage_sprints');
End;

Function CanManage(P : Integer) : Boolean;
Var Lead : Integer;
Begin
  If IsAdmin Then CanManage := True
  Else If Not Can('create_project') Or Not CanBrowse(P) Then CanManage := False
  Else
  Begin
    Lead := StrToIntDef(DbScalar('SELECT LeadId FROM JrProject WHERE Id = ' + IntToStr(P)), 0);
    CanManage := Lead = UserId;
  End;
End;

{ '1,4,7' : projets dont l'utilisateur est membre (tous pour un administrateur) }
Function VisibleProjects : String;
Var Rs : RecordSet; R : String;
Begin
  If VisDone Then
  Begin
    VisibleProjects := VisCache;
    Exit;
  End;
  R := '';
  If IsAdmin Then Rs := Db.Query('SELECT Id FROM JrProject ORDER BY Id')
  Else Rs := Db.Query('SELECT ProjectId FROM JrMember WHERE UserId = ' + IntToStr(UserId) + ' ORDER BY ProjectId');
  While Not Rs.Eof Do
  Begin
    If R <> '' Then R := R + ',';
    R := R + IntToStr(Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  VisCache := R;
  VisDone := True;
  VisibleProjects := R;
End;

Function ProjFilter(Col : String) : String;
Var V : String;
Begin
  V := VisibleProjects;
  If V = '' Then ProjFilter := Col + ' = -1' Else ProjFilter := Col + ' IN (' + V + ')';
End;

Function ProjOptions(WorkOnly : Boolean) : String;
Var Rs : RecordSet; R, V : String; Id : Integer;
Begin
  R := '';
  V := VisibleProjects;
  If V <> '' Then
  Begin
    Rs := Db.Query('SELECT Id, PKey, Name FROM JrProject WHERE Id IN (' + V + ') ORDER BY PKey');
    While Not Rs.Eof Do
    Begin
      Id := Rs['Id'];
      If (Not WorkOnly) Or CanWork(Id) Then
      Begin
        If R <> '' Then R := R + '|';
        R := R + IntToStr(Id) + '=' + Rs['PKey'] + ' - ' + StrReplace(Rs['Name'], '|', '/');
      End;
      Rs.Next;
    End;
    Rs.Close;
  End;
  ProjOptions := R;
End;

Function MemberIds(P : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT UserId FROM JrMember WHERE ProjectId = ' + IntToStr(P));
  While Not Rs.Eof Do
  Begin
    If R <> '' Then R := R + ',';
    R := R + IntToStr(Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  MemberIds := R;
End;

Function BoardLabel(B : String) : String;
Begin
  If B = 'kanban' Then BoardLabel := 'Kanban' Else BoardLabel := 'Scrum';
End;

Function ProjCreate(Key, Name, Desc, Board : String; LeadId : Integer; Var Id : Integer; Var Err : String) : Boolean;
Begin
  ProjCreate := False;
  Err := ''; Id := 0;
  Key := UpperCase(Trim(Key)); Name := Trim(Name);
  If Not ValidKey(Key) Then Err := 'Clé invalide : 2 à 10 lettres majuscules ou chiffres, commençant par une lettre (ex. : DEMO).'
  Else If DbCount('JrProject', 'PKey = ' + SqlS(Key)) > 0 Then Err := 'Cette clé est déjà prise par un autre projet.'
  Else If (Name = '') Or (Length(Name) > 80) Then Err := 'Donnez un nom au projet (80 caractères au plus).'
  Else If (Board <> 'scrum') And (Board <> 'kanban') Then Err := 'Type de tableau inconnu.'
  Else If DbCount('JrUser', 'Id = ' + IntToStr(LeadId) + ' AND Active = 1') = 0 Then Err := 'Responsable inconnu.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO JrProject (PKey, Name, Description, LeadId, BoardType, NextNum, WipProg, WipRev, Created) VALUES (' +
             SqlS(Key) + ', ' + SqlS(Name) + ', ' + SqlS(Clip(Desc, 250)) + ', ' + IntToStr(LeadId) + ', ' + SqlS(Board) +
             ', 1, 0, 0, ' + SqlS(NowIso) + ')');
  Id := DbLastId;
  Db.Execute('INSERT INTO JrMember (ProjectId, UserId, Added) VALUES (' + IntToStr(Id) + ', ' + IntToStr(LeadId) + ', ' +
             SqlS(NowIso) + ')');
  If (UserId > 0) And (UserId <> LeadId) Then
    Db.Execute('INSERT INTO JrMember (ProjectId, UserId, Added) VALUES (' + IntToStr(Id) + ', ' + IntToStr(UserId) + ', ' +
               SqlS(NowIso) + ')');
  VisDone := False;
  LogAct(Id, 'Projet créé', Key + ' - ' + Name);
  ProjCreate := True;
End;

Function ProjUpdate(Id : Integer; Name, Desc, Board : String; LeadId, WipProg, WipRev : Integer; Var Err : String) : Boolean;
Begin
  ProjUpdate := False;
  Err := '';
  Name := Trim(Name);
  If (Name = '') Or (Length(Name) > 80) Then Err := 'Donnez un nom au projet (80 caractères au plus).'
  Else If (Board <> 'scrum') And (Board <> 'kanban') Then Err := 'Type de tableau inconnu.'
  Else If DbCount('JrUser', 'Id = ' + IntToStr(LeadId) + ' AND Active = 1') = 0 Then Err := 'Responsable inconnu.'
  Else If (WipProg < 0) Or (WipProg > 99) Or (WipRev < 0) Or (WipRev > 99) Then Err := 'Limite d''encours : de 0 (aucune) à 99.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE JrProject SET Name = ' + SqlS(Name) + ', Description = ' + SqlS(Clip(Desc, 250)) + ', BoardType = ' +
             SqlS(Board) + ', LeadId = ' + IntToStr(LeadId) + ', WipProg = ' + IntToStr(WipProg) + ', WipRev = ' +
             IntToStr(WipRev) + ' WHERE Id = ' + IntToStr(Id));
  If Not IsMember(Id, LeadId) Then
    Db.Execute('INSERT INTO JrMember (ProjectId, UserId, Added) VALUES (' + IntToStr(Id) + ', ' + IntToStr(LeadId) + ', ' +
               SqlS(NowIso) + ')');
  LogAct(Id, 'Projet modifié', ProjKeyOf(Id) + ' - ' + Name);
  ProjUpdate := True;
End;

Function ProjDelete(Id : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; Key : String;
Begin
  ProjDelete := False;
  Err := '';
  Key := ProjKeyOf(Id);
  If Key = '' Then
  Begin
    Err := 'Projet introuvable.';
    Exit;
  End;
  { textes des tickets et de leurs commentaires, puis les tables }
  Rs := Db.Query('SELECT Id FROM JrIssue WHERE ProjectId = ' + IntToStr(Id));
  While Not Rs.Eof Do
  Begin
    TextDel('I', Rs[0]);
    Db.Execute('DELETE FROM JrHistory WHERE IssueId = ' + IntToStr(Rs[0]));
    Db.Execute('DELETE FROM JrLink WHERE FromId = ' + IntToStr(Rs[0]) + ' OR ToId = ' + IntToStr(Rs[0]));
    Rs.Next;
  End;
  Rs.Close;
  Rs := Db.Query('SELECT Id FROM JrComment WHERE ProjectId = ' + IntToStr(Id));
  While Not Rs.Eof Do
  Begin
    TextDel('C', Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('DELETE FROM JrComment WHERE ProjectId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrIssue WHERE ProjectId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrSprint WHERE ProjectId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrMember WHERE ProjectId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrProject WHERE Id = ' + IntToStr(Id));
  VisDone := False;
  LogAct(0, 'Projet supprimé', Key);
  ProjDelete := True;
End;

Function MemberAdd(P, U : Integer; Var Err : String) : Boolean;
Begin
  MemberAdd := False;
  Err := '';
  If DbCount('JrUser', 'Id = ' + IntToStr(U) + ' AND Active = 1') = 0 Then Err := 'Utilisateur inconnu.'
  Else If IsMember(P, U) Then Err := UName(U) + ' est déjà membre du projet.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO JrMember (ProjectId, UserId, Added) VALUES (' + IntToStr(P) + ', ' + IntToStr(U) + ', ' +
             SqlS(NowIso) + ')');
  LogAct(P, 'Membre ajouté', ProjKeyOf(P) + ' : ' + ULogin(U));
  VisDone := False;
  MemberAdd := True;
End;

Function MemberDel(P, U : Integer; Var Err : String) : Boolean;
Begin
  MemberDel := False;
  Err := '';
  If StrToIntDef(DbScalar('SELECT LeadId FROM JrProject WHERE Id = ' + IntToStr(P)), 0) = U Then
    Err := 'Le responsable du projet reste membre : choisissez d''abord un autre responsable.';
  If Err <> '' Then Exit;
  Db.Execute('DELETE FROM JrMember WHERE ProjectId = ' + IntToStr(P) + ' AND UserId = ' + IntToStr(U));
  LogAct(P, 'Membre retiré', ProjKeyOf(P) + ' : ' + ULogin(U));
  VisDone := False;
  MemberDel := True;
End;

Initialization
  PcN := 0;
  VisDone := False;
  VisCache := '';
  CurPId := 0;
End.

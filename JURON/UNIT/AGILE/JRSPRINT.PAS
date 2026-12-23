{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - sprints : creer, modifier, demarrer, terminer
                (tickets non termines reportes), supprimer ; points
                engages et livres.
}

Unit JrSprint;

{ Un sprint (table JrSprint) d'un projet Scrum passe par trois etats :
    future  prevu : on y range des tickets depuis le backlog ;
    active  en cours (un seul a la fois par projet) : dates de debut et
            de fin, objectif ; son tableau est le tableau du projet ;
    closed  termine : les tickets termines y restent (historique), les
            autres (et leurs sous-taches) sont reportes dans le backlog,
            dans un sprint prevu, ou dans un nouveau sprint cree pour
            l'occasion.
  Au demarrage, PtsStart garde les points engages (somme des estimations
  des tickets du sprint, sans les sous-taches) ; a la fin, PtsDone, NDone
  et NOpen gardent ce qui a ete livre et reporte (rapport de velocite).
  La duree par defaut vient du reglage sprint_days (14 jours). }

Interface

Uses JrCore, JrDb, JrSec, JrUser, JrProj, JrIssue;

Var
  SId, SProj, SPos, SPtsStart, SPtsDone : Integer;
  SName, SGoal, SState, SStart, SEnd, SStarted, SCompleted : String;

Function SprintLoad(Id : Integer) : Boolean;
Function SprintName(Id : Integer) : String;
Function ActiveSprintId(P : Integer) : Integer;
Function SprintPoints(S : Integer; DoneOnly : Boolean) : Integer;
Function SprintOptions(P : Integer) : String;
Function SprintStateLabel(S : String) : String;
Function SprintCreate(P : Integer; Name, Goal : String; Var Id : Integer; Var Err : String) : Boolean;
Function SprintUpdate(Id : Integer; Name, Goal, Start, Fin : String; Var Err : String) : Boolean;
Function SprintStart(Id : Integer; Start, Fin, Goal : String; Var Err : String) : Boolean;
Function SprintComplete(Id, Dest : Integer; Var Moved : Integer; Var Err : String) : Boolean;
Function SprintDelete(Id : Integer; Var Err : String) : Boolean;
Function DaysLeft(Fin : String) : Integer;

Implementation

Function SprintLoad(Id : Integer) : Boolean;
Var Rs : RecordSet;
Begin
  SprintLoad := False;
  SId := 0;
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT * FROM JrSprint WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    SId := Id;
    SProj := Rs['ProjectId']; SName := Rs['Name']; SGoal := Rs['Goal']; SState := Rs['State'];
    SStart := Rs['StartDate']; SEnd := Rs['EndDate']; SStarted := Rs['Started']; SCompleted := Rs['Completed'];
    SPos := Rs['Position']; SPtsStart := Rs['PtsStart']; SPtsDone := Rs['PtsDone'];
    SprintLoad := True;
  End;
  Rs.Close;
End;

Function SprintName(Id : Integer) : String;
Begin
  If Id <= 0 Then SprintName := 'Backlog'
  Else SprintName := DbScalar('SELECT Name FROM JrSprint WHERE Id = ' + IntToStr(Id));
End;

Function ActiveSprintId(P : Integer) : Integer;
Begin
  ActiveSprintId := StrToIntDef(DbScalar('SELECT Id FROM JrSprint WHERE ProjectId = ' + IntToStr(P) +
                                         ' AND State = ''active'''), 0);
End;

Function SprintPoints(S : Integer; DoneOnly : Boolean) : Integer;
Var W : String;
Begin
  W := 'SprintId = ' + IntToStr(S) + ' AND IType <> ''subtask''';
  If DoneOnly Then W := W + ' AND Status = ''done''';
  SprintPoints := DbSum('JrIssue', 'Points', W);
End;

Function SprintOptions(P : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '0=Backlog';
  Rs := Db.Query('SELECT Id, Name, State FROM JrSprint WHERE ProjectId = ' + IntToStr(P) + ' AND State <> ''closed'' ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    R := R + '|' + IntToStr(Rs['Id']) + '=' + StrReplace(Rs['Name'], '|', '/') + IfS(Rs['State'] = 'active', ' (actif)', '');
    Rs.Next;
  End;
  Rs.Close;
  SprintOptions := R;
End;

Function SprintStateLabel(S : String) : String;
Begin
  If S = 'future' Then SprintStateLabel := 'Prévu'
  Else If S = 'active' Then SprintStateLabel := 'Actif'
  Else If S = 'closed' Then SprintStateLabel := 'Terminé'
  Else SprintStateLabel := S;
End;

Function DaysLeft(Fin : String) : Integer;
Begin
  If Not ValidDay(Fin) Then DaysLeft := 0 Else DaysLeft := DayNum(Fin) - DayNum(TodayIso);
End;

Function SprintCreate(P : Integer; Name, Goal : String; Var Id : Integer; Var Err : String) : Boolean;
Var N, Ps : Integer;
Begin
  SprintCreate := False;
  Err := ''; Id := 0;
  If Not ProjLoad(P) Then Err := 'Projet introuvable.'
  Else If CurPBoard <> 'scrum' Then Err := 'Un projet Kanban n''a pas de sprints.';
  If Err <> '' Then Exit;
  Name := Trim(Name);
  N := DbCount('JrSprint', 'ProjectId = ' + IntToStr(P)) + 1;
  If Name = '' Then Name := CurPKey + ' Sprint ' + IntToStr(N);
  If Length(Name) > 60 Then Name := Copy(Name, 1, 60);
  Ps := StrToIntDef(DbScalar('SELECT MAX(Position) FROM JrSprint WHERE ProjectId = ' + IntToStr(P)), 0) + 1;
  Db.Execute('INSERT INTO JrSprint (ProjectId, Name, Goal, State, StartDate, EndDate, Started, Completed, Position, ' +
             'PtsStart, PtsDone, NDone, NOpen) VALUES (' + IntToStr(P) + ', ' + SqlS(Name) + ', ' + SqlS(Clip(Goal, 200)) +
             ', ''future'', '''', '''', '''', '''', ' + IntToStr(Ps) + ', 0, 0, 0, 0)');
  Id := DbLastId;
  LogAct(P, 'Sprint créé', Name);
  SprintCreate := True;
End;

Function SprintUpdate(Id : Integer; Name, Goal, Start, Fin : String; Var Err : String) : Boolean;
Begin
  SprintUpdate := False;
  Err := '';
  Name := Trim(Name);
  If Not SprintLoad(Id) Then Err := 'Sprint introuvable.'
  Else If SState = 'closed' Then Err := 'Un sprint terminé ne se modifie plus.'
  Else If (Name = '') Or (Length(Name) > 60) Then Err := 'Donnez un nom au sprint (60 caractères au plus).'
  Else If (Start <> '') And Not ValidDay(Start) Then Err := 'Date de début invalide (AAAA-MM-JJ).'
  Else If (Fin <> '') And Not ValidDay(Fin) Then Err := 'Date de fin invalide (AAAA-MM-JJ).'
  Else If (Start <> '') And (Fin <> '') And (Fin <= Start) Then Err := 'La fin doit suivre le début.'
  Else If (SState = 'active') And ((Start = '') Or (Fin = '')) Then Err := 'Un sprint actif a une date de début et de fin.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE JrSprint SET Name = ' + SqlS(Name) + ', Goal = ' + SqlS(Clip(Goal, 200)) + ', StartDate = ' + SqlS(Start) +
             ', EndDate = ' + SqlS(Fin) + ' WHERE Id = ' + IntToStr(Id));
  LogAct(SProj, 'Sprint modifié', Name);
  SprintUpdate := True;
End;

Function SprintStart(Id : Integer; Start, Fin, Goal : String; Var Err : String) : Boolean;
Var N : Integer;
Begin
  SprintStart := False;
  Err := '';
  If Not SprintLoad(Id) Then Err := 'Sprint introuvable.'
  Else If SState <> 'future' Then Err := 'Ce sprint n''est pas prévu : il ne peut pas démarrer.'
  Else If ActiveSprintId(SProj) > 0 Then Err := 'Un sprint est déjà actif dans ce projet : terminez-le d''abord.'
  Else If Not ValidDay(Start) Then Err := 'Date de début invalide (AAAA-MM-JJ).'
  Else If Not ValidDay(Fin) Then Err := 'Date de fin invalide (AAAA-MM-JJ).'
  Else If Fin <= Start Then Err := 'La fin doit suivre le début.'
  Else If DayNum(Fin) - DayNum(Start) > 60 Then Err := 'Un sprint dure au plus 60 jours.';
  If Err <> '' Then Exit;
  N := DbCount('JrIssue', 'SprintId = ' + IntToStr(Id));
  If N = 0 Then
  Begin
    Err := 'Le sprint est vide : ajoutez-y des tickets du backlog avant de le démarrer.';
    Exit;
  End;
  If Goal = '' Then Goal := SGoal;
  Db.Execute('UPDATE JrSprint SET State = ''active'', StartDate = ' + SqlS(Start) + ', EndDate = ' + SqlS(Fin) + ', Goal = ' +
             SqlS(Clip(Goal, 200)) + ', Started = ' + SqlS(NowIso) + ', PtsStart = ' + IntToStr(SprintPoints(Id, False)) +
             ' WHERE Id = ' + IntToStr(Id));
  LogAct(SProj, 'Sprint démarré', SName + ' (' + Start + ' au ' + Fin + ', ' + IntToStr(N) + ' tickets)');
  SprintStart := True;
End;

{ Dest : 0 backlog, un sprint prevu du projet, ou -1 : un nouveau sprint }
Function SprintComplete(Id, Dest : Integer; Var Moved : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; NDone, NOpen, Pts : Integer; Ids : String;
Begin
  SprintComplete := False;
  Err := ''; Moved := 0;
  If Not SprintLoad(Id) Then Err := 'Sprint introuvable.'
  Else If SState <> 'active' Then Err := 'Seul le sprint actif se termine.'
  Else If (Dest > 0) And (DbCount('JrSprint', 'Id = ' + IntToStr(Dest) + ' AND ProjectId = ' + IntToStr(SProj) +
          ' AND State = ''future''') = 0) Then Err := 'Sprint de destination inconnu.';
  If Err <> '' Then Exit;
  If Dest < 0 Then
    If Not SprintCreate(SProj, '', '', Dest, Err) Then Exit;
  NDone := DbCount('JrIssue', 'SprintId = ' + IntToStr(Id) + ' AND IType <> ''subtask'' AND Status = ''done''');
  NOpen := DbCount('JrIssue', 'SprintId = ' + IntToStr(Id) + ' AND IType <> ''subtask'' AND Status <> ''done''');
  Pts := SprintPoints(Id, True);
  { tickets non termines : reportes, avec leurs sous-taches }
  Ids := '';
  Rs := Db.Query('SELECT Id FROM JrIssue WHERE SprintId = ' + IntToStr(Id) + ' AND IType <> ''subtask'' AND Status <> ''done''');
  While Not Rs.Eof Do
  Begin
    If Ids <> '' Then Ids := Ids + ',';
    Ids := Ids + IntToStr(Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  If Ids <> '' Then
  Begin
    Db.Execute('UPDATE JrIssue SET SprintId = ' + IntToStr(Dest) + ' WHERE Id IN (' + Ids + ') OR ParentId IN (' + Ids + ')');
    Moved := NOpen;
  End;
  Db.Execute('UPDATE JrSprint SET State = ''closed'', Completed = ' + SqlS(NowIso) + ', PtsDone = ' + IntToStr(Pts) +
             ', NDone = ' + IntToStr(NDone) + ', NOpen = ' + IntToStr(NOpen) + ' WHERE Id = ' + IntToStr(Id));
  LogAct(SProj, 'Sprint terminé', SName + ' : ' + IntToStr(NDone) + ' terminés (' + IntToStr(Pts) + ' points), ' +
         IntToStr(NOpen) + ' reportés vers ' + SprintName(Dest));
  SprintComplete := True;
End;

Function SprintDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  SprintDelete := False;
  Err := '';
  If Not SprintLoad(Id) Then Err := 'Sprint introuvable.'
  Else If SState <> 'future' Then Err := 'Seul un sprint prévu se supprime.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE JrIssue SET SprintId = 0 WHERE SprintId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrSprint WHERE Id = ' + IntToStr(Id));
  LogAct(SProj, 'Sprint supprimé', SName);
  SprintDelete := True;
End;

End.

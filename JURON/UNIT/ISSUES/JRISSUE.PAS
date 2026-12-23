{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - tickets : types (epopee, recit, tache,
                sous-tache, anomalie), etats et flux de travail,
                priorites, estimation en points, rang dans le backlog,
                sous-taches, liens entre tickets, historique.
}

Unit JrIssue;

{ Un ticket (table JrIssue) appartient a un projet ; sa cle est la cle
  du projet et son numero (DEMO-12). Champs : type, resume, etat,
  priorite (1 tres haute ... 5 tres basse), rapporteur, responsable,
  parent (sous-tache), epopee, sprint (0 : backlog), rang (ordre du
  backlog et des sprints), points, etiquettes, echeance, dates de
  creation, de mise a jour et de resolution, resolution. La description
  est un texte long (JrText, genre 'I').

  Flux de travail (comme un flux simple de gestion de projet agile) :
      A faire --Commencer--> En cours --Soumettre--> En revue
      En revue --Terminer--> Termine (resolution : fait, abandonne,
                                      en double)
      En cours --Arreter--> A faire ; En revue --Renvoyer--> En cours ;
      Termine --Rouvrir--> A faire.
  Regles : un ticket ne se termine pas tant qu'une de ses sous-taches
  n'est pas terminee ; une sous-tache suit le sprint de son parent ; une
  epopee n'entre pas dans un sprint (elle regroupe des recits, des
  taches et des anomalies) ; terminer pose la date de resolution, rouvrir
  l'efface (le graphique d'avancement s'en sert).
  Chaque changement est ecrit dans l'historique du ticket (JrHistory :
  champ, ancienne et nouvelle valeur), montre sur la page du ticket.
  Liens (JrLink) : bloque / est bloque par, est lie a, duplique / est
  duplique par. }

Interface

Uses JrCore, JrDb, JrSec, JrText, JrUser, JrProj;

Var
  IId, IProj, INum, IPrio, IReporter, IAssignee, IParent, IEpic, ISprint, IRank, IPoints : Integer;
  IKey, IType, ISummary, IStatus, ILabels, IDue, ICreated, IUpdated, IResolved, IResolution : String;

Function TypeOptions(WithSub : Boolean) : String;
Function TypeLabel(T : String) : String;
Function TypeIcon(T : String) : String;
Function ValidType(T : String) : Boolean;
Function StatusLabel(S : String) : String;
Function StatusOptions : String;
Function Lozenge(S : String) : String;
Function PrioLabel(P : Integer) : String;
Function PrioOptions : String;
Function PrioIcon(P : Integer) : String;
Function ResolutionLabel(R : String) : String;
Function IssueLoad(Id : Integer) : Boolean;
Function IssueIdByKey(Key : String) : Integer;
Function IssueKeyOf(Id : Integer) : String;
Function IssueSummaryOf(Id : Integer) : String;
Function IssueLink(Id : Integer) : String;
Function CanTransition(From, To_ : String) : Boolean;
Function TransitionLabel(From, To_ : String) : String;
Function NextStatus(S : String) : String;
Function PrevStatus(S : String) : String;
Procedure HistAdd(Id : Integer; Fld, OldV, NewV : String);
Function IssueCreate(P : Integer; T, Summary, Desc : String; Prio, Assignee, Points, Parent, Epic, Sprint : Integer;
                     Labels, Due : String; Var Id : Integer; Var Err : String) : Boolean;
Function IssueUpdate(Id : Integer; T, Summary, Desc : String; Prio, Assignee, Points, Epic : Integer; Labels, Due : String;
                     Var Err : String) : Boolean;
Function IssueAssign(Id, U : Integer; Var Err : String) : Boolean;
Function IssueTransition(Id : Integer; To_, Res : String; Var Err : String) : Boolean;
Function IssueToSprint(Id, S : Integer; Var Err : String) : Boolean;
Procedure IssueRank(Id : Integer; Dir : String);
Function IssueDelete(Id : Integer; Var Err : String) : Boolean;
Function OpenSubtasks(Id : Integer) : Integer;
Function EpicOptions(P : Integer) : String;
Function CleanLabels(S : String) : String;
Function LinkLabel(T : String; Outward : Boolean) : String;
Function LinkAdd(FromId : Integer; ToKey, T : String; Var Err : String) : Boolean;
Procedure LinkDel(Id : Integer);

Implementation

Function TypeOptions(WithSub : Boolean) : String;
Begin
  If WithSub Then TypeOptions := 'story=Récit|task=Tâche|bug=Anomalie|epic=Épopée|subtask=Sous-tâche'
  Else TypeOptions := 'story=Récit|task=Tâche|bug=Anomalie|epic=Épopée';
End;

Function TypeLabel(T : String) : String;
Begin
  If T = 'epic' Then TypeLabel := 'Épopée'
  Else If T = 'story' Then TypeLabel := 'Récit'
  Else If T = 'task' Then TypeLabel := 'Tâche'
  Else If T = 'subtask' Then TypeLabel := 'Sous-tâche'
  Else If T = 'bug' Then TypeLabel := 'Anomalie'
  Else TypeLabel := T;
End;

Function ValidType(T : String) : Boolean;
Begin
  ValidType := (T = 'epic') Or (T = 'story') Or (T = 'task') Or (T = 'subtask') Or (T = 'bug');
End;

{ petite case de couleur avec une lettre (fichier SHARED\T_*.GIF) }
Function TypeIcon(T : String) : String;
Var F : String;
Begin
  If Not ValidType(T) Then T := 'task';
  If T = 'subtask' Then F := 'SUB' Else F := UpperCase(T);
  TypeIcon := '<img src="/SHARED/T_' + F + '.GIF" width="14" height="14" alt="' + TypeLabel(T) + '" title="' +
              TypeLabel(T) + '">';
End;

Function StatusLabel(S : String) : String;
Begin
  If S = 'todo' Then StatusLabel := 'À faire'
  Else If S = 'progress' Then StatusLabel := 'En cours'
  Else If S = 'review' Then StatusLabel := 'En revue'
  Else If S = 'done' Then StatusLabel := 'Terminé'
  Else StatusLabel := S;
End;

Function StatusOptions : String;
Begin
  StatusOptions := 'todo=À faire|progress=En cours|review=En revue|done=Terminé';
End;

Function Lozenge(S : String) : String;
Begin
  If S = 'done' Then Lozenge := '<span class="lz lz-done">TERMINÉ</span>'
  Else Lozenge := '<span class="lz lz-' + S + '">' + StrReplace(UpperCase(StatusLabel(S)), ' ', '&nbsp;') + '</span>';
End;

Function PrioLabel(P : Integer) : String;
Begin
  Case P Of
    1 : PrioLabel := 'Très haute';
    2 : PrioLabel := 'Haute';
    3 : PrioLabel := 'Moyenne';
    4 : PrioLabel := 'Basse';
    5 : PrioLabel := 'Très basse';
  Else
    PrioLabel := 'Moyenne';
  End;
End;

Function PrioOptions : String;
Begin
  PrioOptions := '1=Très haute|2=Haute|3=Moyenne|4=Basse|5=Très basse';
End;

Function PrioIcon(P : Integer) : String;
Begin
  If (P < 1) Or (P > 5) Then P := 3;
  PrioIcon := '<img src="/SHARED/P_' + IntToStr(P) + '.GIF" width="14" height="14" alt="' + PrioLabel(P) + '" title="' +
              PrioLabel(P) + '">';
End;

Function ResolutionLabel(R : String) : String;
Begin
  If R = 'fait' Then ResolutionLabel := 'Fait'
  Else If R = 'abandon' Then ResolutionLabel := 'Abandonné'
  Else If R = 'double' Then ResolutionLabel := 'En double'
  Else If R = '' Then ResolutionLabel := 'Non résolu'
  Else ResolutionLabel := R;
End;

Function IssueLoad(Id : Integer) : Boolean;
Var Rs : RecordSet;
Begin
  IssueLoad := False;
  IId := 0;
  If Id <= 0 Then Exit;
  Rs := Db.Query('SELECT * FROM JrIssue WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    IId := Id;
    IProj := Rs['ProjectId']; INum := Rs['Num']; IKey := Rs['IKey']; IType := Rs['IType'];
    ISummary := Rs['Summary']; IStatus := Rs['Status']; IPrio := Rs['Priority'];
    IReporter := Rs['ReporterId']; IAssignee := Rs['AssigneeId']; IParent := Rs['ParentId'];
    IEpic := Rs['EpicId']; ISprint := Rs['SprintId']; IRank := Rs['Rank']; IPoints := Rs['Points'];
    ILabels := Rs['Labels']; IDue := Rs['DueDate']; ICreated := Rs['Created']; IUpdated := Rs['Updated'];
    IResolved := Rs['Resolved']; IResolution := Rs['Resolution'];
    IssueLoad := True;
  End;
  Rs.Close;
End;

Function IssueIdByKey(Key : String) : Integer;
Begin
  IssueIdByKey := StrToIntDef(DbScalar('SELECT Id FROM JrIssue WHERE IKey = ' + SqlS(UpperCase(Trim(Key)))), 0);
End;

Function IssueKeyOf(Id : Integer) : String;
Begin
  IssueKeyOf := DbScalar('SELECT IKey FROM JrIssue WHERE Id = ' + IntToStr(Id));
End;

Function IssueSummaryOf(Id : Integer) : String;
Begin
  IssueSummaryOf := DbScalar('SELECT Summary FROM JrIssue WHERE Id = ' + IntToStr(Id));
End;

Function IssueLink(Id : Integer) : String;
Var K : String;
Begin
  K := IssueKeyOf(Id);
  If K = '' Then IssueLink := '' Else IssueLink := '<a href="/browse/' + K + '">' + K + '</a>';
End;

Function CanTransition(From, To_ : String) : Boolean;
Begin
  CanTransition := ((From = 'todo') And (To_ = 'progress')) Or ((From = 'progress') And (To_ = 'review')) Or
                   ((From = 'progress') And (To_ = 'todo')) Or ((From = 'review') And (To_ = 'done')) Or
                   ((From = 'review') And (To_ = 'progress')) Or ((From = 'done') And (To_ = 'todo'));
End;

Function TransitionLabel(From, To_ : String) : String;
Begin
  If To_ = 'progress' Then TransitionLabel := IfS(From = 'todo', 'Commencer', 'Renvoyer en cours')
  Else If To_ = 'review' Then TransitionLabel := 'Soumettre en revue'
  Else If To_ = 'done' Then TransitionLabel := 'Terminer'
  Else If To_ = 'todo' Then TransitionLabel := IfS(From = 'done', 'Rouvrir', 'Arrêter')
  Else TransitionLabel := StatusLabel(To_);
End;

{ colonnes du tableau : la suivante et la precedente que le flux permet }
Function NextStatus(S : String) : String;
Begin
  If S = 'todo' Then NextStatus := 'progress'
  Else If S = 'progress' Then NextStatus := 'review'
  Else If S = 'review' Then NextStatus := 'done'
  Else NextStatus := '';
End;

Function PrevStatus(S : String) : String;
Begin
  If S = 'progress' Then PrevStatus := 'todo'
  Else If S = 'review' Then PrevStatus := 'progress'
  Else If S = 'done' Then PrevStatus := 'todo'
  Else PrevStatus := '';
End;

Procedure HistAdd(Id : Integer; Fld, OldV, NewV : String);
Begin
  Db.Execute('INSERT INTO JrHistory (IssueId, At, UserId, FieldName, OldVal, NewVal) VALUES (' + IntToStr(Id) + ', ' +
             SqlS(NowIso) + ', ' + IntToStr(UserId) + ', ' + SqlS(Fld) + ', ' + SqlS(Clip(OldV, 100)) + ', ' +
             SqlS(Clip(NewV, 100)) + ')');
End;

Function CleanLabels(S : String) : String;
Var R, W, C : String; K : Integer;
Begin
  S := LowerCase(StrReplace(StrReplace(S, ';', ','), ' ', ','));
  R := '';
  S := S + ',';
  While S <> '' Do
  Begin
    K := Pos(',', S);
    W := Trim(Copy(S, 1, K - 1));
    S := Copy(S, K + 1, Length(S));
    C := '';
    For K := 1 To Length(W) Do
      If Pos(Copy(W, K, 1), '<>"''&=|') = 0 Then C := C + Copy(W, K, 1);
    If (C <> '') And Not InList(C, R) And (Length(R) + Length(C) < 99) Then
    Begin
      If R <> '' Then R := R + ',';
      R := R + C;
    End;
  End;
  CleanLabels := R;
End;

Function CheckFields(P : Integer; T, Summary : String; Prio, Assignee, Points, Epic : Integer; Due : String) : String;
Var E : String;
Begin
  E := '';
  If Not ValidType(T) Then E := 'Type de ticket inconnu.'
  Else If (Summary = '') Or (Length(Summary) > 200) Then E := 'Le résumé est obligatoire (200 caractères au plus).'
  Else If (Prio < 1) Or (Prio > 5) Then E := 'Priorité inconnue.'
  Else If (Points < 0) Or (Points > 100) Then E := 'Estimation : de 0 à 100 points.'
  Else If (Due <> '') And Not ValidDay(Due) Then E := 'Échéance invalide (AAAA-MM-JJ).'
  Else If (Assignee > 0) And Not IsMember(P, Assignee) Then E := 'Le responsable doit être membre du projet.'
  Else If (Epic > 0) And (DbCount('JrIssue', 'Id = ' + IntToStr(Epic) + ' AND IType = ''epic'' AND ProjectId = ' +
          IntToStr(P)) = 0) Then E := 'Épopée inconnue dans ce projet.';
  CheckFields := E;
End;

Function IssueCreate(P : Integer; T, Summary, Desc : String; Prio, Assignee, Points, Parent, Epic, Sprint : Integer;
                     Labels, Due : String; Var Id : Integer; Var Err : String) : Boolean;
Var Num, Rank : Integer; Key, Now_ : String; Rs : RecordSet;
Begin
  IssueCreate := False;
  Id := 0;
  Summary := Trim(StrReplace(Summary, #10, ' '));
  Err := CheckFields(P, T, Summary, Prio, Assignee, Points, Epic, Due);
  If (Err = '') And (T = 'subtask') Then
  Begin
    Rs := Db.Query('SELECT IType, ProjectId, SprintId FROM JrIssue WHERE Id = ' + IntToStr(Parent));
    If Rs.Eof Then Err := 'Une sous-tâche a besoin d''un ticket parent.'
    Else If Rs['ProjectId'] <> P Then Err := 'Le parent est dans un autre projet.'
    Else If (Rs['IType'] = 'subtask') Or (Rs['IType'] = 'epic') Then Err := 'Une sous-tâche se rattache à un récit, une tâche ou une anomalie.'
    Else Sprint := Rs['SprintId'];
    Rs.Close;
    Epic := 0;
  End
  Else Parent := 0;
  If (Err = '') And (T = 'epic') Then
  Begin
    Sprint := 0; Epic := 0;
  End;
  If (Err = '') And (Sprint > 0) And
     (DbCount('JrSprint', 'Id = ' + IntToStr(Sprint) + ' AND ProjectId = ' + IntToStr(P) + ' AND State <> ''closed''') = 0) Then
    Err := 'Sprint inconnu ou terminé.';
  If Err <> '' Then Exit;
  If Not ProjLoad(P) Then
  Begin
    Err := 'Projet introuvable.';
    Exit;
  End;
  Num := StrToIntDef(DbScalar('SELECT NextNum FROM JrProject WHERE Id = ' + IntToStr(P)), 1);
  Db.Execute('UPDATE JrProject SET NextNum = ' + IntToStr(Num + 1) + ' WHERE Id = ' + IntToStr(P));
  Key := CurPKey + '-' + IntToStr(Num);
  Rank := StrToIntDef(DbScalar('SELECT MAX(Rank) FROM JrIssue WHERE ProjectId = ' + IntToStr(P)), 0) + 1;
  Now_ := NowIso;
  Db.Execute('INSERT INTO JrIssue (ProjectId, Num, IKey, IType, Summary, Status, Priority, ReporterId, AssigneeId, ' +
             'ParentId, EpicId, SprintId, Rank, Points, Labels, DueDate, Created, Updated, Resolved, Resolution) VALUES (' +
             IntToStr(P) + ', ' + IntToStr(Num) + ', ' + SqlS(Key) + ', ' + SqlS(T) + ', ' + SqlS(Summary) + ', ''todo'', ' +
             IntToStr(Prio) + ', ' + IntToStr(UserId) + ', ' + IntToStr(Assignee) + ', ' + IntToStr(Parent) + ', ' +
             IntToStr(Epic) + ', ' + IntToStr(Sprint) + ', ' + IntToStr(Rank) + ', ' + IntToStr(Points) + ', ' +
             SqlS(CleanLabels(Labels)) + ', ' + SqlS(Due) + ', ' + SqlS(Now_) + ', ' + SqlS(Now_) + ', '''', '''')');
  Id := DbLastId;
  If Trim(Desc) <> '' Then TextSet('I', Id, Desc);
  HistAdd(Id, 'Création', '', TypeLabel(T) + ' ' + Key);
  LogAct(P, 'Ticket créé', Key + ' ' + Summary);
  IssueCreate := True;
End;

Function IssueUpdate(Id : Integer; T, Summary, Desc : String; Prio, Assignee, Points, Epic : Integer; Labels, Due : String;
                     Var Err : String) : Boolean;
Var OldDesc, Sets : String;
Begin
  IssueUpdate := False;
  Err := '';
  If Not IssueLoad(Id) Then
  Begin
    Err := 'Ticket introuvable.';
    Exit;
  End;
  Summary := Trim(StrReplace(Summary, #10, ' '));
  Labels := CleanLabels(Labels);
  { une sous-tache le reste, et un autre ticket ne devient pas sous-tache ici }
  If IType = 'subtask' Then T := 'subtask'
  Else If T = 'subtask' Then T := IType;
  If (T = 'epic') And (IType <> 'epic') And (DbCount('JrIssue', 'ParentId = ' + IntToStr(Id)) > 0) Then
    Err := 'Ce ticket a des sous-tâches : il ne peut pas devenir une épopée.';
  If (Err = '') And (T <> 'epic') And (IType = 'epic') And (DbCount('JrIssue', 'EpicId = ' + IntToStr(Id)) > 0) Then
    Err := 'Des tickets appartiennent à cette épopée : retirez-les d''abord.';
  If (T = 'epic') Or (T = 'subtask') Then Epic := 0;
  If Epic = Id Then Epic := 0;
  If Err = '' Then Err := CheckFields(IProj, T, Summary, Prio, Assignee, Points, Epic, Due);
  If Err <> '' Then Exit;
  Sets := '';
  If T <> IType Then
  Begin
    HistAdd(Id, 'Type', TypeLabel(IType), TypeLabel(T));
    Sets := Sets + ', IType = ' + SqlS(T);
    If T = 'epic' Then Sets := Sets + ', SprintId = 0';
  End;
  If Summary <> ISummary Then
  Begin
    HistAdd(Id, 'Résumé', ISummary, Summary);
    Sets := Sets + ', Summary = ' + SqlS(Summary);
  End;
  If Prio <> IPrio Then
  Begin
    HistAdd(Id, 'Priorité', PrioLabel(IPrio), PrioLabel(Prio));
    Sets := Sets + ', Priority = ' + IntToStr(Prio);
  End;
  If Assignee <> IAssignee Then
  Begin
    HistAdd(Id, 'Responsable', IfS(IAssignee > 0, UName(IAssignee), 'Non assigné'), IfS(Assignee > 0, UName(Assignee), 'Non assigné'));
    Sets := Sets + ', AssigneeId = ' + IntToStr(Assignee);
  End;
  If Points <> IPoints Then
  Begin
    HistAdd(Id, 'Points', IntToStr(IPoints), IntToStr(Points));
    Sets := Sets + ', Points = ' + IntToStr(Points);
  End;
  If Epic <> IEpic Then
  Begin
    HistAdd(Id, 'Épopée', IssueKeyOf(IEpic), IssueKeyOf(Epic));
    Sets := Sets + ', EpicId = ' + IntToStr(Epic);
  End;
  If Labels <> ILabels Then
  Begin
    HistAdd(Id, 'Étiquettes', ILabels, Labels);
    Sets := Sets + ', Labels = ' + SqlS(Labels);
  End;
  If Due <> IDue Then
  Begin
    HistAdd(Id, 'Échéance', IDue, Due);
    Sets := Sets + ', DueDate = ' + SqlS(Due);
  End;
  OldDesc := TextGet('I', Id);
  If OldDesc <> Desc Then
  Begin
    TextSet('I', Id, Desc);
    HistAdd(Id, 'Description', IfS(OldDesc = '', '(vide)', 'modifiée'), IfS(Desc = '', '(vide)', Clip(StrReplace(Desc, #10, ' '), 60)));
    Sets := Sets + ', Updated = ' + SqlS(NowIso);
  End;
  If Sets <> '' Then
  Begin
    Db.Execute('UPDATE JrIssue SET Updated = ' + SqlS(NowIso) + Sets + ' WHERE Id = ' + IntToStr(Id));
    LogAct(IProj, 'Ticket modifié', IKey + ' ' + Summary);
  End;
  IssueUpdate := True;
End;

Function IssueAssign(Id, U : Integer; Var Err : String) : Boolean;
Begin
  IssueAssign := False;
  Err := '';
  If Not IssueLoad(Id) Then Err := 'Ticket introuvable.'
  Else If (U > 0) And Not IsMember(IProj, U) Then Err := 'Le responsable doit être membre du projet.';
  If Err <> '' Then Exit;
  If U <> IAssignee Then
  Begin
    HistAdd(Id, 'Responsable', IfS(IAssignee > 0, UName(IAssignee), 'Non assigné'), IfS(U > 0, UName(U), 'Non assigné'));
    Db.Execute('UPDATE JrIssue SET AssigneeId = ' + IntToStr(U) + ', Updated = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id));
    LogAct(IProj, 'Ticket assigné', IKey + ' -> ' + IfS(U > 0, ULogin(U), 'personne'));
  End;
  IssueAssign := True;
End;

Function OpenSubtasks(Id : Integer) : Integer;
Begin
  OpenSubtasks := DbCount('JrIssue', 'ParentId = ' + IntToStr(Id) + ' AND Status <> ''done''');
End;

Function IssueTransition(Id : Integer; To_, Res : String; Var Err : String) : Boolean;
Var N : Integer; Sets : String;
Begin
  IssueTransition := False;
  Err := '';
  If Not IssueLoad(Id) Then
  Begin
    Err := 'Ticket introuvable.';
    Exit;
  End;
  If Not CanTransition(IStatus, To_) Then
  Begin
    Err := 'Le flux de travail ne permet pas de passer de « ' + StatusLabel(IStatus) + ' » à « ' + StatusLabel(To_) + ' ».';
    Exit;
  End;
  If To_ = 'done' Then
  Begin
    N := OpenSubtasks(Id);
    If N > 0 Then
    Begin
      Err := IKey + ' a encore ' + IntToStr(N) + ' sous-tâche(s) à terminer.';
      Exit;
    End;
    If (Res <> 'abandon') And (Res <> 'double') Then Res := 'fait';
    Sets := ', Resolved = ' + SqlS(NowIso) + ', Resolution = ' + SqlS(Res);
  End
  Else If IStatus = 'done' Then Sets := ', Resolved = '''', Resolution = '''''
  Else Sets := '';
  Db.Execute('UPDATE JrIssue SET Status = ' + SqlS(To_) + ', Updated = ' + SqlS(NowIso) + Sets + ' WHERE Id = ' + IntToStr(Id));
  HistAdd(Id, 'État', StatusLabel(IStatus), StatusLabel(To_) + IfS(To_ = 'done', ' (' + ResolutionLabel(Res) + ')', ''));
  LogAct(IProj, TransitionLabel(IStatus, To_), IKey + ' ' + ISummary);
  { prendre un ticket non assigne en le commencant }
  If (To_ = 'progress') And (IAssignee = 0) And IsMember(IProj, UserId) Then
    If IssueAssign(Id, UserId, Err) Then ;
  Err := '';
  IssueTransition := True;
End;

Function IssueToSprint(Id, S : Integer; Var Err : String) : Boolean;
Var Old : String;
Begin
  IssueToSprint := False;
  Err := '';
  If Not IssueLoad(Id) Then Err := 'Ticket introuvable.'
  Else If IType = 'epic' Then Err := 'Une épopée n''entre pas dans un sprint.'
  Else If IType = 'subtask' Then Err := 'Une sous-tâche suit le sprint de son parent.'
  Else If (S > 0) And (DbCount('JrSprint', 'Id = ' + IntToStr(S) + ' AND ProjectId = ' + IntToStr(IProj) +
          ' AND State <> ''closed''') = 0) Then Err := 'Sprint inconnu ou terminé.';
  If Err <> '' Then Exit;
  If S <> ISprint Then
  Begin
    Old := IfS(ISprint > 0, DbScalar('SELECT Name FROM JrSprint WHERE Id = ' + IntToStr(ISprint)), 'Backlog');
    HistAdd(Id, 'Sprint', Old, IfS(S > 0, DbScalar('SELECT Name FROM JrSprint WHERE Id = ' + IntToStr(S)), 'Backlog'));
    Db.Execute('UPDATE JrIssue SET SprintId = ' + IntToStr(S) + ', Updated = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(Id) +
               ' OR ParentId = ' + IntToStr(Id));
  End;
  IssueToSprint := True;
End;

{ Dir : 'up', 'down' (echange avec le voisin de la meme liste), 'top', 'bottom' }
Procedure IssueRank(Id : Integer; Dir : String);
Var Rs : RecordSet; W : String; Other, ORank : Integer;
Begin
  If Not IssueLoad(Id) Then Exit;
  W := 'ProjectId = ' + IntToStr(IProj) + ' AND SprintId = ' + IntToStr(ISprint) + ' AND IType <> ''subtask'' AND ' +
       'IType <> ''epic''';
  If ISprint = 0 Then W := W + ' AND Status <> ''done''';
  If Dir = 'top' Then
  Begin
    Db.Execute('UPDATE JrIssue SET Rank = ' + IntToStr(StrToIntDef(DbScalar('SELECT MIN(Rank) FROM JrIssue WHERE ProjectId = ' +
               IntToStr(IProj)), 0) - 1) + ' WHERE Id = ' + IntToStr(Id));
    Exit;
  End;
  If Dir = 'bottom' Then
  Begin
    Db.Execute('UPDATE JrIssue SET Rank = ' + IntToStr(StrToIntDef(DbScalar('SELECT MAX(Rank) FROM JrIssue WHERE ProjectId = ' +
               IntToStr(IProj)), 0) + 1) + ' WHERE Id = ' + IntToStr(Id));
    Exit;
  End;
  If Dir = 'up' Then Rs := Db.Query('SELECT Id, Rank FROM JrIssue WHERE ' + W + ' AND Rank < ' + IntToStr(IRank) + ' ORDER BY Rank DESC')
  Else Rs := Db.Query('SELECT Id, Rank FROM JrIssue WHERE ' + W + ' AND Rank > ' + IntToStr(IRank) + ' ORDER BY Rank');
  Other := 0; ORank := 0;
  If Not Rs.Eof Then
  Begin
    Other := Rs['Id'];
    ORank := Rs['Rank'];
  End;
  Rs.Close;
  If Other > 0 Then
  Begin
    Db.Execute('UPDATE JrIssue SET Rank = ' + IntToStr(ORank) + ' WHERE Id = ' + IntToStr(Id));
    Db.Execute('UPDATE JrIssue SET Rank = ' + IntToStr(IRank) + ' WHERE Id = ' + IntToStr(Other));
  End;
End;

Function IssueDelete(Id : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; Ids, K : String; P : Integer;
Begin
  IssueDelete := False;
  Err := '';
  If Not IssueLoad(Id) Then
  Begin
    Err := 'Ticket introuvable.';
    Exit;
  End;
  K := IKey; P := IProj;
  { le ticket et ses sous-taches }
  Ids := IntToStr(Id);
  Rs := Db.Query('SELECT Id FROM JrIssue WHERE ParentId = ' + IntToStr(Id));
  While Not Rs.Eof Do
  Begin
    Ids := Ids + ',' + IntToStr(Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  Rs := Db.Query('SELECT Id FROM JrComment WHERE IssueId IN (' + Ids + ')');
  While Not Rs.Eof Do
  Begin
    TextDel('C', Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  Rs := Db.Query('SELECT Id FROM JrIssue WHERE Id IN (' + Ids + ')');
  While Not Rs.Eof Do
  Begin
    TextDel('I', Rs[0]);
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('DELETE FROM JrComment WHERE IssueId IN (' + Ids + ')');
  Db.Execute('DELETE FROM JrHistory WHERE IssueId IN (' + Ids + ')');
  Db.Execute('DELETE FROM JrLink WHERE FromId IN (' + Ids + ') OR ToId IN (' + Ids + ')');
  Db.Execute('UPDATE JrIssue SET EpicId = 0 WHERE EpicId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM JrIssue WHERE Id IN (' + Ids + ')');
  LogAct(P, 'Ticket supprimé', K);
  IssueDelete := True;
End;

Function EpicOptions(P : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '0=(aucune)';
  Rs := Db.Query('SELECT Id, IKey, Summary FROM JrIssue WHERE ProjectId = ' + IntToStr(P) + ' AND IType = ''epic'' ORDER BY Rank');
  While Not Rs.Eof Do
  Begin
    R := R + '|' + IntToStr(Rs['Id']) + '=' + Rs['IKey'] + ' ' + StrReplace(Clip(Rs['Summary'], 40), '|', '/');
    Rs.Next;
  End;
  Rs.Close;
  EpicOptions := R;
End;

Function LinkLabel(T : String; Outward : Boolean) : String;
Begin
  If T = 'bloque' Then LinkLabel := IfS(Outward, 'bloque', 'est bloqué par')
  Else If T = 'double' Then LinkLabel := IfS(Outward, 'duplique', 'est dupliqué par')
  Else LinkLabel := 'est lié à';
End;

Function LinkAdd(FromId : Integer; ToKey, T : String; Var Err : String) : Boolean;
Var ToId, P : Integer;
Begin
  LinkAdd := False;
  Err := '';
  ToId := IssueIdByKey(ToKey);
  P := StrToIntDef(DbScalar('SELECT ProjectId FROM JrIssue WHERE Id = ' + IntToStr(ToId)), 0);
  If (T <> 'bloque') And (T <> 'relie') And (T <> 'double') Then Err := 'Type de lien inconnu.'
  Else If (ToId = 0) Or Not CanBrowse(P) Then Err := 'Ticket introuvable : ' + ToKey + '.'
  Else If ToId = FromId Then Err := 'Un ticket ne se lie pas à lui-même.'
  Else If DbCount('JrLink', '(FromId = ' + IntToStr(FromId) + ' AND ToId = ' + IntToStr(ToId) + ') OR (FromId = ' +
          IntToStr(ToId) + ' AND ToId = ' + IntToStr(FromId) + ')') > 0 Then Err := 'Ces deux tickets sont déjà liés.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO JrLink (FromId, ToId, LType, Created, UserId) VALUES (' + IntToStr(FromId) + ', ' + IntToStr(ToId) +
             ', ' + SqlS(T) + ', ' + SqlS(NowIso) + ', ' + IntToStr(UserId) + ')');
  HistAdd(FromId, 'Lien', '', LinkLabel(T, True) + ' ' + IssueKeyOf(ToId));
  HistAdd(ToId, 'Lien', '', LinkLabel(T, False) + ' ' + IssueKeyOf(FromId));
  LinkAdd := True;
End;

Procedure LinkDel(Id : Integer);
Begin
  Db.Execute('DELETE FROM JrLink WHERE Id = ' + IntToStr(Id));
End;

End.

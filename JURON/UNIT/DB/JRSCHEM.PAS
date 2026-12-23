{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - schema de la base Btrieve : tables, index,
                reglages par defaut, administrateur et projet de
                demonstration.
}

Unit JrSchem;

{ Base Btrieve 5.x du dossier DB (un fichier .DAT par table, dictionnaire
  FILE.DDF, FIELD.DDF et INDEX.DDF tenus par le Serveur Web) :
    JrOption    OPTIONS.DAT   reglages (OKey, OValue)
    JrUser      USERS.DAT     utilisateurs, roles, empreintes
    JrProject   PROJECTS.DAT  projets (cle, tableau, prochain numero)
    JrMember    MEMBERS.DAT   membres des projets
    JrIssue     ISSUES.DAT    tickets
    JrText      TEXTS.DAT     textes longs par tranches de 240 caracteres
    JrComment   COMMENTS.DAT  commentaires
    JrSprint    SPRINTS.DAT   sprints
    JrHistory   HISTORY.DAT   historique des tickets
    JrLink      LINKS.DAT     liens entre tickets
    JrFilter    FILTERS.DAT   filtres enregistres
    JrActivity  ACTIVITY.DAT  journal d'activite
  SchemaInstall est idempotent (CREATE TABLE IF NOT EXISTS, index notes
  dans JrOption sous "ix.<nom>") : il sert aussi de mise a jour.
  Aucun compte n'est livre : l'administrateur est cree a l'installation
  (SchemaAdmin) avec le mot de passe choisi. SchemaDemo ajoute, une seule
  fois et sur demande, le projet DEMO (une epopee, des recits, des
  taches, une anomalie, des sous-taches, un sprint prevu) pour essayer
  le backlog et le tableau tout de suite. }

Interface

Uses JrCore, JrDb, JrText, JrSec, JrUser, JrProj, JrIssue, JrSprint;

Const
  SchemaVersion = '1';

Procedure SchemaInstall(Var Log : String);
Function SchemaAdmin(Login, Email, Pass : String; Var Log : String) : Integer;
Procedure SchemaDemo(AdminId : Integer; Var Log : String);

Implementation

Procedure Tb(Var Log : String; Sql, What : String);
Begin
  Db.Execute(Sql);
  Log := Log + What + #10;
End;

Procedure Ix(Var Log : String; Name, Table, Col : String);
Begin
  If DbCount('JrOption', 'OKey = ' + SqlS('ix.' + Name)) = 0 Then
  Begin
    Db.Execute('CREATE INDEX ' + Name + ' ON ' + Table + ' (' + Col + ')');
    Db.Execute('INSERT INTO JrOption (OKey, OValue) VALUES (' + SqlS('ix.' + Name) + ', ' + SqlS(NowIso) + ')');
    Log := Log + 'Index ' + Name + ' (' + Table + '.' + Col + ')' + #10;
  End;
End;

Procedure Def(Key, Value : String);
Begin
  If DbCount('JrOption', 'OKey = ' + SqlS(Key)) = 0 Then
    Db.Execute('INSERT INTO JrOption (OKey, OValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Procedure SchemaInstall(Var Log : String);
Begin
  If MakeDir(DbFolder) Then ;
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrOption (Id IDENTITY PRIMARY KEY, OKey VARCHAR(40) UNIQUE, OValue VARCHAR(250)) ' +
          'USING ''OPTIONS.DAT''', 'Table JrOption (réglages)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrUser (Id IDENTITY PRIMARY KEY, Login VARCHAR(30) UNIQUE, DisplayName VARCHAR(60), ' +
          'Email VARCHAR(80), Role VARCHAR(10), Salt VARCHAR(40), PassHash VARCHAR(64), Active INTEGER, FailCount INTEGER, ' +
          'LockedUntil CHAR(19), LastLogin CHAR(19), Created CHAR(19)) USING ''USERS.DAT''', 'Table JrUser (utilisateurs)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrProject (Id IDENTITY PRIMARY KEY, PKey VARCHAR(10) UNIQUE, Name VARCHAR(80), ' +
          'Description VARCHAR(250), LeadId INTEGER, BoardType VARCHAR(8), NextNum INTEGER, WipProg INTEGER, WipRev INTEGER, ' +
          'Created CHAR(19)) USING ''PROJECTS.DAT''', 'Table JrProject (projets)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrMember (Id IDENTITY PRIMARY KEY, ProjectId INTEGER, UserId INTEGER, Added CHAR(19)) ' +
          'USING ''MEMBERS.DAT''', 'Table JrMember (membres des projets)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrIssue (Id IDENTITY PRIMARY KEY, ProjectId INTEGER, Num INTEGER, IKey VARCHAR(20) UNIQUE, ' +
          'IType VARCHAR(8), Summary VARCHAR(200), Status VARCHAR(8), Priority INTEGER, ReporterId INTEGER, AssigneeId INTEGER, ' +
          'ParentId INTEGER, EpicId INTEGER, SprintId INTEGER, Rank INTEGER, Points INTEGER, Labels VARCHAR(100), ' +
          'DueDate CHAR(10), Created CHAR(19), Updated CHAR(19), Resolved CHAR(19), Resolution VARCHAR(8)) ' +
          'USING ''ISSUES.DAT''', 'Table JrIssue (tickets)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrText (Id IDENTITY PRIMARY KEY, Kind CHAR(1), OwnerId INTEGER, Seq INTEGER, ' +
          'Chunk VARCHAR(240)) USING ''TEXTS.DAT''', 'Table JrText (textes longs)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrComment (Id IDENTITY PRIMARY KEY, IssueId INTEGER, ProjectId INTEGER, AuthorId INTEGER, ' +
          'CDate CHAR(19), Edited CHAR(19)) USING ''COMMENTS.DAT''', 'Table JrComment (commentaires)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrSprint (Id IDENTITY PRIMARY KEY, ProjectId INTEGER, Name VARCHAR(60), Goal VARCHAR(200), ' +
          'State VARCHAR(8), StartDate CHAR(10), EndDate CHAR(10), Started CHAR(19), Completed CHAR(19), Position INTEGER, ' +
          'PtsStart INTEGER, PtsDone INTEGER, NDone INTEGER, NOpen INTEGER) USING ''SPRINTS.DAT''', 'Table JrSprint (sprints)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrHistory (Id IDENTITY PRIMARY KEY, IssueId INTEGER, At CHAR(19), UserId INTEGER, ' +
          'FieldName VARCHAR(20), OldVal VARCHAR(100), NewVal VARCHAR(100)) USING ''HISTORY.DAT''', 'Table JrHistory (historique)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrLink (Id IDENTITY PRIMARY KEY, FromId INTEGER, ToId INTEGER, LType VARCHAR(8), ' +
          'Created CHAR(19), UserId INTEGER) USING ''LINKS.DAT''', 'Table JrLink (liens entre tickets)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrFilter (Id IDENTITY PRIMARY KEY, OwnerId INTEGER, Name VARCHAR(60), Query VARCHAR(250), ' +
          'Shared INTEGER, Created CHAR(19)) USING ''FILTERS.DAT''', 'Table JrFilter (filtres enregistrés)');
  Tb(Log, 'CREATE TABLE IF NOT EXISTS JrActivity (Id IDENTITY PRIMARY KEY, At CHAR(19), UserId INTEGER, ProjectId INTEGER, ' +
          'Action VARCHAR(30), Detail VARCHAR(200), Ip VARCHAR(40)) USING ''ACTIVITY.DAT''', 'Table JrActivity (journal)');
  Ix(Log, 'IxTextOwner', 'JrText', 'OwnerId');
  Ix(Log, 'IxIssueProj', 'JrIssue', 'ProjectId');
  Ix(Log, 'IxIssueSprint', 'JrIssue', 'SprintId');
  Ix(Log, 'IxIssueParent', 'JrIssue', 'ParentId');
  Ix(Log, 'IxIssueAssig', 'JrIssue', 'AssigneeId');
  Ix(Log, 'IxCmtIssue', 'JrComment', 'IssueId');
  Ix(Log, 'IxHistIssue', 'JrHistory', 'IssueId');
  Ix(Log, 'IxMemberUser', 'JrMember', 'UserId');
  Ix(Log, 'IxActProj', 'JrActivity', 'ProjectId');
  Def('title', 'JURON');
  Def('sprint_days', '14');
  Def('schema.version', SchemaVersion);
  Log := Log + 'Réglages par défaut' + #10;
End;

{ rend le numero de l'administrateur (0 : refuse) }
Function SchemaAdmin(Login, Email, Pass : String; Var Log : String) : Integer;
Var Salt, Err : String; Id : Integer;
Begin
  SchemaAdmin := 0;
  Login := Trim(Login);
  If Not ValidLogin(Login) Then Err := 'identifiant invalide'
  Else If Not PasswordRule(Pass, Err) Then
  Else Err := '';
  If Err <> '' Then
  Begin
    Log := Log + 'Administrateur non créé : ' + Err + #10;
    Exit;
  End;
  If Email = '' Then Email := Login + '@localhost';
  Salt := NewSalt;
  Id := StrToIntDef(DbScalar('SELECT Id FROM JrUser WHERE Login = ' + SqlS(Login)), 0);
  If Id > 0 Then
  Begin
    { reinstallation : nouveau mot de passe, role administrateur }
    Db.Execute('UPDATE JrUser SET Salt = ' + SqlS(Salt) + ', PassHash = ' + SqlS(HashPassword(Salt, Pass)) +
               ', Role = ''admin'', Active = 1, FailCount = 0, LockedUntil = '''' WHERE Id = ' + IntToStr(Id));
    Log := Log + 'Administrateur « ' + Login + ' » : mot de passe remplacé' + #10;
  End
  Else
  Begin
    Db.Execute('INSERT INTO JrUser (Login, DisplayName, Email, Role, Salt, PassHash, Active, FailCount, LockedUntil, ' +
               'LastLogin, Created) VALUES (' + SqlS(Login) + ', ' + SqlS(Login) + ', ' + SqlS(Email) + ', ''admin'', ' +
               SqlS(Salt) + ', ' + SqlS(HashPassword(Salt, Pass)) + ', 1, 0, '''', '''', ' + SqlS(NowIso) + ')');
    Id := DbLastId;
    Log := Log + 'Administrateur « ' + Login + ' » créé' + #10;
  End;
  SchemaAdmin := Id;
End;

Procedure DemoIssue(P : Integer; T, Summary, Desc : String; Prio, Pts, Parent, Epic, Sprint : Integer; Labels : String;
                    Var Id : Integer);
Var Err : String;
Begin
  If Not IssueCreate(P, T, Summary, Desc, Prio, 0, Pts, Parent, Epic, Sprint, Labels, '', Id, Err) Then Id := 0;
End;

Procedure SchemaDemo(AdminId : Integer; Var Log : String);
Var P, Epic, S1, A, B, C, D, X, SaveU : Integer; Err : String;
Begin
  If (Opt('demo', '') <> '') Or (AdminId <= 0) Then Exit;
  If DbCount('JrProject', 'PKey = ''DEMO''') > 0 Then Exit;
  SaveU := UserId;
  UserId := AdminId;
  DbUserId := AdminId;
  If Not ProjCreate('DEMO', 'Projet de démonstration', 'Un petit projet pour essayer le backlog, les sprints et le tableau.',
                    'scrum', AdminId, P, Err) Then
  Begin
    Log := Log + 'Projet de démonstration non créé : ' + Err + #10;
    UserId := SaveU;
    Exit;
  End;
  TextSet('P', P, 'Projet créé à l''installation de JURON. Supprimez-le quand vous n''en avez plus besoin ' +
          '(Paramètres du projet, réservé aux administrateurs).');
  If Not SprintCreate(P, 'DEMO Sprint 1', 'Mettre en ligne la première version du site', S1, Err) Then S1 := 0;
  DemoIssue(P, 'epic', 'Lancement du site Web', 'Tout ce qu''il faut pour ouvrir le site au public.', 2, 0, 0, 0, 0, 'site', Epic);
  DemoIssue(P, 'story', 'En tant que visiteur, je veux voir la page d''accueil', 'Critères d''acceptation :' + #10 +
            '- le titre et le menu s''affichent ;' + #10 + '- la page tient dans 640 x 480.', 2, 5, 0, Epic, S1, 'site,accueil', A);
  DemoIssue(P, 'subtask', 'Écrire le gabarit HTML de l''accueil', '', 3, 0, A, 0, 0, '', X);
  DemoIssue(P, 'subtask', 'Feuille de style', '', 3, 0, A, 0, 0, '', X);
  DemoIssue(P, 'story', 'En tant que visiteur, je veux m''inscrire à l''infolettre', '', 3, 3, 0, Epic, S1, 'site', B);
  DemoIssue(P, 'task', 'Configurer le Serveur Web (port, page 404)', '', 3, 2, 0, Epic, S1, 'serveur', C);
  DemoIssue(P, 'bug', 'Le menu déborde en 640 x 480', 'Étapes : ouvrir l''accueil dans une fenêtre de 640 points de large.', 1, 1,
            0, Epic, 0, 'site', D);
  DemoIssue(P, 'story', 'En tant qu''éditeur, je veux publier des nouvelles', '', 3, 8, 0, Epic, 0, '', X);
  DemoIssue(P, 'task', 'Sauvegarder la base chaque semaine', '', 4, 1, 0, 0, 0, 'exploitation', X);
  DemoIssue(P, 'story', 'En tant qu''administrateur, je veux voir les statistiques de visite', '', 4, 5, 0, 0, 0, '', X);
  If IssueAssign(C, AdminId, Err) Then ;
  SetOpt('demo', NowIso);
  Log := Log + 'Projet de démonstration DEMO : une épopée, neuf tickets dont deux sous-tâches, un sprint prévu' + #10;
  UserId := SaveU;
  DbUserId := SaveU;
End;

End.

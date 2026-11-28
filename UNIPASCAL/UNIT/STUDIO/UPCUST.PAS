{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - regles d'affaires de la personnalisation :
                formulaires (sections), vues (colonnes, filtre, tri), flux
                de travail, relations N:1, composants du tableau de bord et
                applications (plan du site).
}

Unit UpCust;

Interface

Uses UpCore, UpDb, UpMeta;

Const
  { operateurs : code de la liste deroulante = libelle }
  ViewOps = 'eq=égal à|ne=différent de|gt=plus grand que|lt=plus petit que|lk=contient (LIKE)';
  WfOps = 'tj=toujours vrai|eq=égal à|ne=différent de|gt=plus grand que|lt=plus petit que';
  WfEvents = 'Création|Modification|Toujours';
  WfActions = 'Définir champ|Créer tâche';
  CompKinds = 'Compteur|Liste|Ressource';

{ code de liste <-> operateur SQL ('eq' <-> '=') }
Function OpOf(Code : String) : String;
Function CodeOf(Op : String) : String;
{ le champ Name existe-t-il dans l'entite ? }
Function FieldExists(EntityId : Integer; Name : String) : Boolean;
{ liste de champs separes par des virgules : vrai si tous existent }
Function FieldListOk(EntityId : Integer; List : String; Var Bad : String) : Boolean;
{ formulaire : Layout = 'Section:champ,champ;Section 2:champ' }
Function FormSave(Var Id : Integer; EntityId : Integer; Name, Layout : String; IsDefault : Integer; Var Err : String) : Boolean;
Procedure FormDelete(Id : Integer);
Function ViewSave(Var Id : Integer; EntityId : Integer; Name, Columns, FField, FOp, FValue, SField : String;
                  SDesc, IsDefault : Integer; Var Err : String) : Boolean;
Procedure ViewDelete(Id : Integer);
Function WorkflowSave(Var Id : Integer; EntityId : Integer; Name, OnEvent, CField, COp, CValue, Action, AField, AValue : String;
                      Active : Integer; Var Err : String) : Boolean;
Procedure WorkflowToggle(Id : Integer);
Procedure WorkflowDelete(Id : Integer);
{ relation N:1 : ajoute un champ Recherche a l'entite From vers To }
Function RelationCreate(Name, FromEntity, ToEntity, FieldName, Lbl : String; Var Err : String) : Boolean;
Procedure RelationDelete(Id : Integer);
Function ComponentSave(Var Id : Integer; Name, Kind, EntityName : String; Position, Active : Integer; Var Err : String) : Boolean;
Procedure ComponentDelete(Id : Integer);
Function AppSave(Var Id : Integer; Name, Lbl, Entities : String; Active : Integer; Var Err : String) : Boolean;
Procedure AppDelete(Id : Integer);
{ cibles possibles d'une recherche : tables du CRM et entites publiees }
Function LookupTargets : String;

Implementation

Function OpOf(Code : String) : String;
Begin
  If Code = 'eq' Then OpOf := '='
  Else If Code = 'ne' Then OpOf := '<>'
  Else If Code = 'gt' Then OpOf := '>'
  Else If Code = 'lt' Then OpOf := '<'
  Else If Code = 'lk' Then OpOf := 'LIKE'
  Else OpOf := '*';
End;

Function CodeOf(Op : String) : String;
Begin
  If Op = '=' Then CodeOf := 'eq'
  Else If Op = '<>' Then CodeOf := 'ne'
  Else If Op = '>' Then CodeOf := 'gt'
  Else If Op = '<' Then CodeOf := 'lt'
  Else If Op = 'LIKE' Then CodeOf := 'lk'
  Else CodeOf := 'tj';
End;

Function FieldExists(EntityId : Integer; Name : String) : Boolean;
Begin
  FieldExists := (Name <> '') And (DbCount('StdField', 'EntityId = ' + IntToStr(EntityId) + ' AND Name = ' + SqlS(Name)) > 0);
End;

Function FieldListOk(EntityId : Integer; List : String; Var Bad : String) : Boolean;
Var C, Nm : String; P : Integer;
Begin
  Bad := '';
  C := List + ',';
  While C <> '' Do
  Begin
    P := Pos(',', C);
    Nm := Trim(Copy(C, 1, P - 1));
    C := Copy(C, P + 1, 500);
    If (Nm <> '') And Not FieldExists(EntityId, Nm) Then
    Begin
      If Bad <> '' Then Bad := Bad + ', ';
      Bad := Bad + Nm;
    End;
  End;
  FieldListOk := Bad = '';
End;

{ une seule ligne par defaut par entite }
Procedure ClearDefault(Table : String; EntityId, Keep : Integer);
Begin
  Db.Execute('UPDATE ' + Table + ' SET IsDefault = 0 WHERE EntityId = ' + IntToStr(EntityId) + ' AND Id <> ' + IntToStr(Keep));
End;

Function FormSave(Var Id : Integer; EntityId : Integer; Name, Layout : String; IsDefault : Integer; Var Err : String) : Boolean;
Var C, Part, Bad, Lst : String; P, Q : Integer;
Begin
  FormSave := False;
  Err := '';
  If Name = '' Then Err := 'Le nom du formulaire est obligatoire.'
  Else If Length(Layout) > 250 Then Err := 'La disposition dépasse 250 caractères.'
  Else
  Begin
    C := Layout + ';';
    While (C <> '') And (Err = '') Do
    Begin
      P := Pos(';', C);
      Part := Trim(Copy(C, 1, P - 1));
      C := Copy(C, P + 1, 500);
      If Part <> '' Then
      Begin
        Q := Pos(':', Part);
        If Q = 0 Then Lst := Part Else Lst := Copy(Part, Q + 1, 250);
        If Not FieldListOk(EntityId, Lst, Bad) Then Err := 'Champs inconnus : ' + Bad + '.';
      End;
    End;
  End;
  If Err <> '' Then Exit;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdForm (EntityId, Name, Layout, IsDefault) VALUES (' + IntToStr(EntityId) + ', ' + SqlS(Name) + ', ' +
               SqlS(Layout) + ', ' + IntToStr(IsDefault) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdForm SET Name = ' + SqlS(Name) + ', Layout = ' + SqlS(Layout) + ', IsDefault = ' + IntToStr(IsDefault) +
               ' WHERE Id = ' + IntToStr(Id));
  If IsDefault = 1 Then ClearDefault('StdForm', EntityId, Id);
  Audit('StdForm', Id, 'Enregistrement', Name);
  FormSave := True;
End;

Procedure FormDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdForm WHERE Id = ' + IntToStr(Id));
  Audit('StdForm', Id, 'Suppression', '');
End;

Function InList(V, List : String) : Boolean;
Begin
  InList := Pos('|' + V + '|', '|' + List + '|') > 0;
End;

Function ViewSave(Var Id : Integer; EntityId : Integer; Name, Columns, FField, FOp, FValue, SField : String;
                  SDesc, IsDefault : Integer; Var Err : String) : Boolean;
Var Bad : String;
Begin
  ViewSave := False;
  Err := '';
  If Name = '' Then Err := 'Le nom de la vue est obligatoire.'
  Else If Not FieldListOk(EntityId, Columns, Bad) Then Err := 'Colonnes inconnues : ' + Bad + '.'
  Else If (FField <> '') And Not FieldExists(EntityId, FField) Then Err := 'Champ de filtre inconnu.'
  Else If (FField <> '') And (OpOf(FOp) = '*') Then Err := 'Opérateur de filtre invalide.'
  Else If (SField <> '') And Not FieldExists(EntityId, SField) Then Err := 'Champ de tri inconnu.';
  If Err <> '' Then Exit;
  If FField = '' Then FOp := '' Else FOp := OpOf(FOp);
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdView (EntityId, Name, Columns, FilterField, FilterOp, FilterValue, SortField, SortDesc, IsDefault) ' +
               'VALUES (' + IntToStr(EntityId) + ', ' + SqlS(Name) + ', ' + SqlS(Columns) + ', ' + SqlS(FField) + ', ' + SqlS(FOp) +
               ', ' + SqlS(FValue) + ', ' + SqlS(SField) + ', ' + IntToStr(SDesc) + ', ' + IntToStr(IsDefault) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdView SET Name = ' + SqlS(Name) + ', Columns = ' + SqlS(Columns) + ', FilterField = ' + SqlS(FField) +
               ', FilterOp = ' + SqlS(FOp) + ', FilterValue = ' + SqlS(FValue) + ', SortField = ' + SqlS(SField) +
               ', SortDesc = ' + IntToStr(SDesc) + ', IsDefault = ' + IntToStr(IsDefault) + ' WHERE Id = ' + IntToStr(Id));
  If IsDefault = 1 Then ClearDefault('StdView', EntityId, Id);
  Audit('StdView', Id, 'Enregistrement', Name);
  ViewSave := True;
End;

Procedure ViewDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdComponent WHERE ViewId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdView WHERE Id = ' + IntToStr(Id));
  Audit('StdView', Id, 'Suppression', '');
End;

Function WorkflowSave(Var Id : Integer; EntityId : Integer; Name, OnEvent, CField, COp, CValue, Action, AField, AValue : String;
                      Active : Integer; Var Err : String) : Boolean;
Begin
  WorkflowSave := False;
  Err := '';
  If Name = '' Then Err := 'Le nom du flux est obligatoire.'
  Else If Not InList(OnEvent, WfEvents) Then Err := 'Événement invalide.'
  Else If (CField <> '') And Not FieldExists(EntityId, CField) Then Err := 'Champ de la condition inconnu.'
  Else If Not InList(Action, WfActions) Then Err := 'Action invalide.'
  Else If (Action = 'Définir champ') And Not FieldExists(EntityId, AField) Then Err := 'Choisissez le champ à définir.'
  Else If (Action = 'Créer tâche') And (AValue = '') Then Err := 'Indiquez l''objet de la tâche.';
  If Err <> '' Then Exit;
  If CField = '' Then COp := '*' Else COp := OpOf(COp);
  If Action = 'Créer tâche' Then AField := '';
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdWorkflow (EntityId, Name, OnEvent, CondField, CondOp, CondValue, Action, ActField, ActValue, Active, Runs) ' +
               'VALUES (' + IntToStr(EntityId) + ', ' + SqlS(Name) + ', ' + SqlS(OnEvent) + ', ' + SqlS(CField) + ', ' + SqlS(COp) +
               ', ' + SqlS(CValue) + ', ' + SqlS(Action) + ', ' + SqlS(AField) + ', ' + SqlS(AValue) + ', ' + IntToStr(Active) + ', 0)');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdWorkflow SET Name = ' + SqlS(Name) + ', OnEvent = ' + SqlS(OnEvent) + ', CondField = ' + SqlS(CField) +
               ', CondOp = ' + SqlS(COp) + ', CondValue = ' + SqlS(CValue) + ', Action = ' + SqlS(Action) + ', ActField = ' +
               SqlS(AField) + ', ActValue = ' + SqlS(AValue) + ', Active = ' + IntToStr(Active) + ' WHERE Id = ' + IntToStr(Id));
  Audit('StdWorkflow', Id, 'Enregistrement', Name);
  WorkflowSave := True;
End;

Procedure WorkflowToggle(Id : Integer);
Begin
  Db.Execute('UPDATE StdWorkflow SET Active = 1 - Active WHERE Id = ' + IntToStr(Id));
  Audit('StdWorkflow', Id, 'Activation', '');
End;

Procedure WorkflowDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdWorkflow WHERE Id = ' + IntToStr(Id));
  Audit('StdWorkflow', Id, 'Suppression', '');
End;

Function LookupTargets : String;
Var Rs : RecordSet; S : String;
Begin
  S := 'Account=Compte|Contact=Contact|Product=Produit|User=Utilisateur';
  Rs := Db.Query('SELECT Name, Label FROM StdEntity ORDER BY Label');
  While Not Rs.Eof Do
  Begin
    S := S + '|' + Rs['Name'] + '=' + Rs['Label'];
    Rs.Next;
  End;
  Rs.Close;
  LookupTargets := S;
End;

Function RelationCreate(Name, FromEntity, ToEntity, FieldName, Lbl : String; Var Err : String) : Boolean;
Var E : TEntity;
Begin
  RelationCreate := False;
  Err := '';
  If Name = '' Then Name := FromEntity + ' -> ' + ToEntity;
  If Not EntityByName(FromEntity, E) Then Err := 'Choisissez l''entité de départ.'
  Else If Not InList(ToEntity, 'Account|Contact|Product|User') And (DbCount('StdEntity', 'Name = ' + SqlS(ToEntity)) = 0) Then
    Err := 'Choisissez l''entité liée.'
  Else If FieldName = '' Then Err := 'Le nom du champ de liaison est obligatoire.';
  If Err <> '' Then Exit;
  If Lbl = '' Then Lbl := ToEntity;
  If Not FieldAdd(E.Id, FieldName, Lbl, 'Recherche', 0, 0, '', ToEntity, 'Relations', 1, Err) Then Exit;
  Db.Execute('INSERT INTO StdRelation (Name, FromEntity, ToEntity, FieldName, Kind) VALUES (' + SqlS(Name) + ', ' +
             SqlS(FromEntity) + ', ' + SqlS(ToEntity) + ', ' + SqlS(FieldName) + ', ''N:1'')');
  Audit('StdRelation', Db.LastInsertId, 'Création', Name);
  RelationCreate := True;
End;

Procedure RelationDelete(Id : Integer);
Var Rs : RecordSet; E : TEntity;
Begin
  Rs := Db.Query('SELECT * FROM StdRelation WHERE Id = ' + IntToStr(Id));
  If Not Rs.Eof Then
  Begin
    If EntityByName(Rs['FromEntity'], E) Then
      Db.Execute('DELETE FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(Rs['FieldName']));
    Db.Execute('DELETE FROM StdRelation WHERE Id = ' + IntToStr(Id));
    Audit('StdRelation', Id, 'Suppression', Rs['Name']);
  End;
  Rs.Close;
End;

Function ComponentSave(Var Id : Integer; Name, Kind, EntityName : String; Position, Active : Integer; Var Err : String) : Boolean;
Begin
  ComponentSave := False;
  Err := '';
  If Name = '' Then Err := 'Le titre du composant est obligatoire.'
  Else If Not InList(Kind, CompKinds) Then Err := 'Type de composant invalide.'
  Else If Kind = 'Ressource' Then
  Begin
    { ressource Web : page HTML, image, feuille de style ou script }
    If DbCount('StdResource', 'Name = ' + SqlS(EntityName)) = 0 Then Err := 'Choisissez une ressource Web (Studio > Ressources Web).';
  End
  Else If DbCount('StdEntity', 'Name = ' + SqlS(EntityName)) = 0 Then Err := 'Choisissez une entité.';
  If Err <> '' Then Exit;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdComponent (Name, Kind, EntityName, ViewId, Position, Active) VALUES (' + SqlS(Name) + ', ' +
               SqlS(Kind) + ', ' + SqlS(EntityName) + ', 0, ' + IntToStr(Position) + ', ' + IntToStr(Active) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdComponent SET Name = ' + SqlS(Name) + ', Kind = ' + SqlS(Kind) + ', EntityName = ' + SqlS(EntityName) +
               ', Position = ' + IntToStr(Position) + ', Active = ' + IntToStr(Active) + ' WHERE Id = ' + IntToStr(Id));
  Audit('StdComponent', Id, 'Enregistrement', Name);
  ComponentSave := True;
End;

Procedure ComponentDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdComponent WHERE Id = ' + IntToStr(Id));
  Audit('StdComponent', Id, 'Suppression', '');
End;

Function AppSave(Var Id : Integer; Name, Lbl, Entities : String; Active : Integer; Var Err : String) : Boolean;
Var C, Nm, Bad : String; P : Integer;
Begin
  AppSave := False;
  Err := '';
  Bad := '';
  C := Entities + ',';
  While C <> '' Do
  Begin
    P := Pos(',', C);
    Nm := Trim(Copy(C, 1, P - 1));
    C := Copy(C, P + 1, 500);
    If (Nm <> '') And (DbCount('StdEntity', 'Name = ' + SqlS(Nm)) = 0) Then
    Begin
      If Bad <> '' Then Bad := Bad + ', ';
      Bad := Bad + Nm;
    End;
  End;
  If Not ValidIdent(Name) Then Err := 'Nom invalide : lettres, chiffres et _ seulement.'
  Else If Lbl = '' Then Err := 'Le libellé est obligatoire.'
  Else If Bad <> '' Then Err := 'Entités inconnues : ' + Bad + '.'
  Else If DbCount('StdApp', 'Name = ' + SqlS(Name) + ' AND Id <> ' + IntToStr(Id)) > 0 Then Err := 'Une application porte déjà ce nom.';
  If Err <> '' Then Exit;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdApp (Name, Label, Entities, Active) VALUES (' + SqlS(Name) + ', ' + SqlS(Lbl) + ', ' +
               SqlS(Entities) + ', ' + IntToStr(Active) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdApp SET Name = ' + SqlS(Name) + ', Label = ' + SqlS(Lbl) + ', Entities = ' + SqlS(Entities) +
               ', Active = ' + IntToStr(Active) + ' WHERE Id = ' + IntToStr(Id));
  Audit('StdApp', Id, 'Enregistrement', Name);
  AppSave := True;
End;

Procedure AppDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdApp WHERE Id = ' + IntToStr(Id));
  Audit('StdApp', Id, 'Suppression', '');
End;

End.

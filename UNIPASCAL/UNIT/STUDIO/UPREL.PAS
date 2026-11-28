{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - relations entre entites (du Studio ou
                standard) : 1:N (l'enfant porte un champ Recherche vers le
                parent ; sous-liste sur la fiche du parent) et N:N (table
                d'association XR<id> : liens ajoutes et retires depuis l'une
                ou l'autre fiche). Comportement a la suppression du parent :
                Restreindre (refusee s'il a des enfants), Detacher (le champ
                de liaison des enfants est vide) ou Cascade (les enfants sont
                supprimes, avec leurs propres relations).
}

Unit UpRel;

Interface

Uses UpCore, UpDb, UpMeta;

Const
  RelKinds = '1:N|N:N';
  RelDeletes = 'Restreindre|Détacher|Cascade';

Type
  TRel = Record
    Id : Integer;
    Name, Kind, Parent, Child, FieldName, AssocTable, OnDelete, Label_ : String;
  End;

Function RelLoad(Id : Integer; Var R : TRel) : Boolean;
{ relation 1:N : Parent (entite standard ou du Studio) -> Child (entite du
  Studio) ; FieldName : champ Recherche de l'enfant (cree s'il n'existe pas) }
Function RelCreate1N(Name, Parent, Child, FieldName, Lbl, OnDelete : String; Var Err : String) : Boolean;
{ relation N:N entre A et B : table d'association XR<id> (AId, BId) }
Function RelCreateNN(Name, A, B, Lbl : String; Var Err : String) : Boolean;
Function RelSave(Id : Integer; Name, Lbl, OnDelete : String; Var Err : String) : Boolean;
{ supprime la relation (N:N : sa table d'association et ses liens ; 1:N : le
  champ de liaison reste dans l'entite enfant) }
Function RelDelete(Id : Integer; Var Err : String) : Boolean;
{ liens N:N : Mine = enregistrement de l'entite Ent, Other = l'autre cote }
Function RelLink(RelId : Integer; Ent : String; Mine, Other : Integer; Var Err : String) : Boolean;
Procedure RelUnlink(RelId : Integer; Ent : String; Mine, Other : Integer);
{ l'autre cote d'une relation pour l'entite Ent }
Function RelOther(Var R : TRel; Ent : String) : String;
{ ids lies (N:N) ou enfants (1:N) d'un enregistrement : '3,5,8' }
Function RelIds(Var R : TRel; Ent : String; RecId : Integer) : String;
{ suppression d'un enregistrement : vrai si aucune relation Restreindre ne
  l'empeche (ni chez les enfants supprimes en cascade) }
Function RelCanDelete(Ent : String; RecId : Integer; Var Err : String) : Boolean;
{ a appeler juste avant la suppression : detache ou supprime les enfants,
  retire les liens N:N et la ligne d'extension d'une entite standard }
Procedure RelOnDelete(Ent : String; RecId : Integer);
{ options des relations d'une entite : 'id=libelle|...' }
Function RelOptions(Ent : String) : String;

Implementation

Function RelFromRs(Rs : RecordSet; Var R : TRel) : Boolean;
Begin
  RelFromRs := Not Rs.Eof;
  If Rs.Eof Then Exit;
  R.Id := Rs['Id']; R.Name := Rs['Name']; R.Kind := Rs['Kind']; R.Parent := Rs['ParentEntity']; R.Child := Rs['ChildEntity'];
  R.FieldName := Rs['FieldName']; R.AssocTable := Rs['AssocTable']; R.OnDelete := Rs['OnDelete']; R.Label_ := Rs['Label'];
End;

Function RelLoad(Id : Integer; Var R : TRel) : Boolean;
Var Rs : RecordSet;
Begin
  R.Id := 0;
  Rs := Db.Query('SELECT * FROM StdRel WHERE Id = ' + IntToStr(Id));
  RelLoad := RelFromRs(Rs, R);
  Rs.Close;
End;

Function RelCreate1N(Name, Parent, Child, FieldName, Lbl, OnDelete : String; Var Err : String) : Boolean;
Var E : TEntity; Rs : RecordSet;
Begin
  RelCreate1N := False;
  Err := '';
  If Name = '' Then Name := Parent + ' -> ' + Child;
  If OnDelete = '' Then OnDelete := 'Restreindre';
  If Not EntityByName(Child, E) Then Err := 'Choisissez l''entité enfant (une entité du Studio).'
  Else If (Pos('|' + Parent + '|', '|Account|Contact|Product|User|') = 0) And (DbCount('StdEntity', 'Name = ' + SqlS(Parent)) = 0) Then
    Err := 'Choisissez l''entité parente.'
  Else If Not ValidIdent(FieldName) Then Err := 'Le nom du champ de liaison est obligatoire (lettres, chiffres, _).'
  Else If Pos('|' + OnDelete + '|', '|' + RelDeletes + '|') = 0 Then Err := 'Comportement à la suppression inconnu.'
  Else If DbCount('StdRel', 'Kind = ''1:N'' AND ChildEntity = ' + SqlS(Child) + ' AND FieldName = ' + SqlS(FieldName)) > 0 Then
    Err := 'Une relation utilise déjà ce champ.';
  If Err <> '' Then Exit;
  If Lbl = '' Then Lbl := E.PluralLabel;
  { champ de liaison : repris s'il existe (Recherche vers le parent), sinon cree }
  Rs := Db.Query('SELECT FType, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(FieldName));
  If Not Rs.Eof Then
  Begin
    If (Rs['FType'] <> 'Recherche') Or (Rs['LookupEntity'] <> Parent) Then
      Err := 'Le champ ' + FieldName + ' existe déjà et n''est pas une recherche vers ' + Parent + '.';
    Rs.Close;
    If Err <> '' Then Exit;
  End
  Else
  Begin
    Rs.Close;
    If Not FieldAdd(E.Id, FieldName, EntityLabel(Parent), 'Recherche', 0, 0, '', Parent, 'Relations', 1, Err) Then Exit;
  End;
  Db.Execute('INSERT INTO StdRel (Name, Kind, ParentEntity, ChildEntity, FieldName, AssocTable, OnDelete, Label) VALUES (' +
             SqlS(Name) + ', ''1:N'', ' + SqlS(Parent) + ', ' + SqlS(Child) + ', ' + SqlS(FieldName) + ', '''', ' +
             SqlS(OnDelete) + ', ' + SqlS(Lbl) + ')');
  Audit('StdRel', Db.LastInsertId, 'Création', Name + ' (1:N, ' + OnDelete + ')');
  RelCreate1N := True;
End;

Function RelCreateNN(Name, A, B, Lbl : String; Var Err : String) : Boolean;
Var Id : Integer; T : String;
Begin
  RelCreateNN := False;
  Err := '';
  If Name = '' Then Name := A + ' <-> ' + B;
  If Not EntityKnown(A) Then Err := 'Choisissez la première entité.'
  Else If Not EntityKnown(B) Then Err := 'Choisissez la seconde entité.'
  Else If DbCount('StdRel', 'Name = ' + SqlS(Name)) > 0 Then Err := 'Une relation porte déjà ce nom.';
  If Err <> '' Then Exit;
  If Lbl = '' Then Lbl := EntityLabel(B);
  Db.Execute('INSERT INTO StdRel (Name, Kind, ParentEntity, ChildEntity, FieldName, AssocTable, OnDelete, Label) VALUES (' +
             SqlS(Name) + ', ''N:N'', ' + SqlS(A) + ', ' + SqlS(B) + ', '''', '''', ''Détacher'', ' + SqlS(Lbl) + ')');
  Id := Db.LastInsertId;
  T := 'XR' + IntToStr(Id);
  Db.Execute('CREATE TABLE IF NOT EXISTS ' + T + ' (Id IDENTITY PRIMARY KEY, AId INTEGER, BId INTEGER) USING ' + SqlS(T + '.DAT'));
  Db.Execute('CREATE INDEX Ix' + T + 'A ON ' + T + ' (AId)');
  Db.Execute('CREATE INDEX Ix' + T + 'B ON ' + T + ' (BId)');
  Db.Execute('UPDATE StdRel SET AssocTable = ' + SqlS(T) + ' WHERE Id = ' + IntToStr(Id));
  Audit('StdRel', Id, 'Création', Name + ' (N:N, ' + T + ')');
  RelCreateNN := True;
End;

Function RelSave(Id : Integer; Name, Lbl, OnDelete : String; Var Err : String) : Boolean;
Var R : TRel;
Begin
  RelSave := False;
  Err := '';
  If Not RelLoad(Id, R) Then Err := 'Relation introuvable.'
  Else If Name = '' Then Err := 'Le nom est obligatoire.'
  Else If Pos('|' + OnDelete + '|', '|' + RelDeletes + '|') = 0 Then Err := 'Comportement à la suppression inconnu.';
  If Err <> '' Then Exit;
  If R.Kind = 'N:N' Then OnDelete := 'Détacher';
  Db.Execute('UPDATE StdRel SET Name = ' + SqlS(Name) + ', Label = ' + SqlS(Lbl) + ', OnDelete = ' + SqlS(OnDelete) +
             ' WHERE Id = ' + IntToStr(Id));
  Audit('StdRel', Id, 'Modification', Name + ' (' + OnDelete + ')');
  RelSave := True;
End;

Function RelDelete(Id : Integer; Var Err : String) : Boolean;
Var R : TRel;
Begin
  RelDelete := False;
  Err := '';
  If Not RelLoad(Id, R) Then
  Begin
    Err := 'Relation introuvable.';
    Exit;
  End;
  If (R.Kind = 'N:N') And (R.AssocTable <> '') Then Db.Execute('DROP TABLE ' + R.AssocTable);
  Db.Execute('DELETE FROM StdRel WHERE Id = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdFormItem WHERE Kind = ''Sous-liste'' AND RelId = ' + IntToStr(Id));
  Audit('StdRel', Id, 'Suppression', R.Name);
  RelDelete := True;
End;

Function RelOther(Var R : TRel; Ent : String) : String;
Begin
  If R.Parent = Ent Then RelOther := R.Child Else RelOther := R.Parent;
End;

{ colonnes de la table d'association du cote de Ent : la sienne, l'autre }
Procedure Sides(Var R : TRel; Ent : String; Var Mine, Other : String);
Begin
  If R.Parent = Ent Then
  Begin
    Mine := 'AId'; Other := 'BId';
  End
  Else
  Begin
    Mine := 'BId'; Other := 'AId';
  End;
End;

Function RelLink(RelId : Integer; Ent : String; Mine, Other : Integer; Var Err : String) : Boolean;
Var R : TRel; Cm, Co, T : String;
Begin
  RelLink := False;
  Err := '';
  If Not RelLoad(RelId, R) Or (R.Kind <> 'N:N') Or ((R.Parent <> Ent) And (R.Child <> Ent)) Then
  Begin
    Err := 'Relation introuvable.';
    Exit;
  End;
  Sides(R, Ent, Cm, Co);
  T := EntityTable(RelOther(R, Ent));
  If (Other <= 0) Or (T = '') Or (DbCount(T, 'Id = ' + IntToStr(Other)) = 0) Then Err := 'Choisissez l''enregistrement à lier.'
  Else If DbCount(R.AssocTable, Cm + ' = ' + IntToStr(Mine) + ' AND ' + Co + ' = ' + IntToStr(Other)) > 0 Then
    Err := 'Ces enregistrements sont déjà liés.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO ' + R.AssocTable + ' (' + Cm + ', ' + Co + ') VALUES (' + IntToStr(Mine) + ', ' + IntToStr(Other) + ')');
  Audit(Ent, Mine, 'Lien', R.Name + ' #' + IntToStr(Other));
  RelLink := True;
End;

Procedure RelUnlink(RelId : Integer; Ent : String; Mine, Other : Integer);
Var R : TRel; Cm, Co : String;
Begin
  If Not RelLoad(RelId, R) Or (R.Kind <> 'N:N') Then Exit;
  Sides(R, Ent, Cm, Co);
  Db.Execute('DELETE FROM ' + R.AssocTable + ' WHERE ' + Cm + ' = ' + IntToStr(Mine) + ' AND ' + Co + ' = ' + IntToStr(Other));
  Audit(Ent, Mine, 'Lien retiré', R.Name + ' #' + IntToStr(Other));
End;

Function RelIds(Var R : TRel; Ent : String; RecId : Integer) : String;
Var Rs : RecordSet; S, Cm, Co, T : String;
Begin
  S := '';
  If R.Kind = 'N:N' Then
  Begin
    Sides(R, Ent, Cm, Co);
    Rs := Db.Query('SELECT ' + Co + ' FROM ' + R.AssocTable + ' WHERE ' + Cm + ' = ' + IntToStr(RecId) + ' ORDER BY Id');
  End
  Else
  Begin
    T := EntityTable(R.Child);
    If (T = '') Or (Pos('|' + UpperCase(R.FieldName) + '|', TableColumns(T)) = 0) Then
    Begin
      RelIds := '';
      Exit;
    End;
    Rs := Db.Query('SELECT Id FROM ' + T + ' WHERE ' + R.FieldName + ' = ' + IntToStr(RecId) + ' ORDER BY Id');
  End;
  While Not Rs.Eof Do
  Begin
    S := S + IntToStr(Rs[0]) + ',';
    Rs.Next;
  End;
  Rs.Close;
  If S <> '' Then S := Copy(S, 1, Length(S) - 1);
  RelIds := S;
End;

Function CanDel(Ent : String; RecId, Depth : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; R : TRel; Ids, C : String; P, N : Integer; Ok : Boolean;
Begin
  Ok := True;
  If Depth > 5 Then
  Begin
    CanDel := True;
    Exit;
  End;
  Rs := Db.Query('SELECT * FROM StdRel WHERE Kind = ''1:N'' AND ParentEntity = ' + SqlS(Ent));
  While Ok And Not Rs.Eof Do
  Begin
    If RelFromRs(Rs, R) Then
    Begin
      Ids := RelIds(R, Ent, RecId);
      If Ids <> '' Then
      Begin
        If R.OnDelete = 'Restreindre' Then
        Begin
          N := 1;
          For P := 1 To Length(Ids) Do If Copy(Ids, P, 1) = ',' Then N := N + 1;
          Err := 'Suppression impossible : ' + IntToStr(N) + ' enregistrement(s) de « ' + EntityLabel(R.Child) + ' » y sont liés ' +
                 '(relation « ' + R.Name + ' », Restreindre).';
          Ok := False;
        End
        Else If R.OnDelete = 'Cascade' Then
        Begin
          Ids := Ids + ',';
          While Ok And (Ids <> '') Do
          Begin
            P := Pos(',', Ids);
            C := Copy(Ids, 1, P - 1);
            Ids := Copy(Ids, P + 1, Length(Ids));
            If Not CanDel(R.Child, StrToIntDef(C, 0), Depth + 1, Err) Then Ok := False;
          End;
        End;
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
  CanDel := Ok;
End;

Function RelCanDelete(Ent : String; RecId : Integer; Var Err : String) : Boolean;
Begin
  Err := '';
  RelCanDelete := CanDel(Ent, RecId, 0, Err);
End;

Procedure OnDel(Ent : String; RecId, Depth : Integer);
Var Rs : RecordSet; R : TRel; Ids, C, T, Ext, ET : String; P, Cid : Integer;
    Rels : Array[1..40] Of Integer;
    N, K : Integer;
Begin
  If Depth > 5 Then Exit;
  { les relations d'abord (une requete ouverte ne survit pas aux suppressions) }
  N := 0;
  Rs := Db.Query('SELECT * FROM StdRel WHERE ParentEntity = ' + SqlS(Ent) + ' OR ChildEntity = ' + SqlS(Ent));
  While Not Rs.Eof Do
  Begin
    If N < 40 Then
    Begin
      N := N + 1;
      Rels[N] := Rs['Id'];
    End;
    Rs.Next;
  End;
  Rs.Close;
  For K := 1 To N Do
  If RelLoad(Rels[K], R) Then
  Begin
    If R.Kind = 'N:N' Then
    Begin
      If R.Parent = Ent Then Db.Execute('DELETE FROM ' + R.AssocTable + ' WHERE AId = ' + IntToStr(RecId));
      If R.Child = Ent Then Db.Execute('DELETE FROM ' + R.AssocTable + ' WHERE BId = ' + IntToStr(RecId));
    End
    Else If R.Parent = Ent Then
    Begin
      T := EntityTable(R.Child);
      Ids := RelIds(R, Ent, RecId);
      If (Ids <> '') And (T <> '') Then
      Begin
        If R.OnDelete = 'Cascade' Then
        Begin
          Ids := Ids + ',';
          While Ids <> '' Do
          Begin
            P := Pos(',', Ids);
            Cid := StrToIntDef(Copy(Ids, 1, P - 1), 0);
            Ids := Copy(Ids, P + 1, Length(Ids));
            If Cid > 0 Then
            Begin
              OnDel(R.Child, Cid, Depth + 1);
              Db.Execute('DELETE FROM ' + T + ' WHERE Id = ' + IntToStr(Cid));
              Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Cid) + ' AND RegEntity = ' + SqlS(R.Child));
              Audit(R.Child, Cid, 'Suppression', 'cascade depuis ' + Ent + ' #' + IntToStr(RecId));
            End;
          End;
        End
        Else
          { Detacher (et Restreindre, deja verifie) : liaison videe }
          Db.Execute('UPDATE ' + T + ' SET ' + R.FieldName + ' = 0 WHERE ' + R.FieldName + ' = ' + IntToStr(RecId));
      End;
    End;
  End;
  { champs ajoutes d'une entite standard : la ligne d'extension part aussi }
  If SysTable(Ent) <> '' Then
  Begin
    Ext := ExtEntityOf(Ent);
    If Ext <> '' Then
    Begin
      ET := EntityTable(Ext);
      If (ET <> '') And (Pos('|REFID|', TableColumns(ET)) > 0) Then
      Begin
        C := DbScalar('SELECT Id FROM ' + ET + ' WHERE RefId = ' + IntToStr(RecId));
        If C <> '' Then
        Begin
          OnDel(Ext, StrToIntDef(C, 0), Depth + 1);
          Db.Execute('DELETE FROM ' + ET + ' WHERE Id = ' + C);
        End;
      End;
    End;
  End;
End;

Procedure RelOnDelete(Ent : String; RecId : Integer);
Begin
  OnDel(Ent, RecId, 0);
End;

Function RelOptions(Ent : String) : String;
Var Rs : RecordSet; S : String;
Begin
  S := '';
  Rs := Db.Query('SELECT Id, Name, Kind, ParentEntity FROM StdRel WHERE ParentEntity = ' + SqlS(Ent) +
                 ' OR (Kind = ''N:N'' AND ChildEntity = ' + SqlS(Ent) + ') ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    If S <> '' Then S := S + '|';
    S := S + IntToStr(Rs['Id']) + '=' + Rs['Name'] + ' (' + Rs['Kind'] + ')';
    Rs.Next;
  End;
  Rs.Close;
  RelOptions := S;
End;

End.

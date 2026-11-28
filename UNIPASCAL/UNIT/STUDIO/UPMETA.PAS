{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - metadonnees de personnalisation : entites
                (tables), champs, vues, formulaires, flux de travail,
                relations, composants du tableau de bord et applications.
                Les entites personnalisees sont de vraies tables Btrieve ;
                une entite publiee est (re)creee avec ses champs et ses
                enregistrements sont recopies.
}

Unit UpMeta;

Interface

Uses UpCore, UpDb;

Const
  FieldTypes = 'Texte|Nombre|Montant|Date|Oui/Non|Choix|Recherche';

Type
  TEntity = Record
    Id : Integer;
    Name, TableName, FileName, Label_, PluralLabel, AppName : String;
    Version, Published : Integer;
  End;

Function EntityLoad(Id : Integer; Var E : TEntity) : Boolean;
Function EntityByName(Name : String; Var E : TEntity) : Boolean;
{ nom logique valide : lettres, chiffres, souligne ; commence par une lettre }
Function ValidIdent(S : String) : Boolean;
Function EntityCreate(Var E : TEntity; Var Err : String) : Boolean;
Function FieldAdd(EntityId : Integer; Name, Lbl, FType : String; Size, Req : Integer; Choices, Lookup, Section : String;
                  InList : Integer; Var Err : String) : Boolean;
{ type SQL d'un champ du Studio }
Function SqlType(FType : String; Size : Integer) : String;
{ cree ou recree la table de l'entite (nouvelle version, donnees recopiees) }
Function EntityPublish(Id : Integer; Var Err : String) : Boolean;
Function EntityDelete(Id : Integer; Var Err : String) : Boolean;
{ colonnes de la liste : vue par defaut, sinon les champs "dans la liste" }
Function ListColumns(EntityId : Integer) : String;
{ flux de travail : apres creation (Ev = 'Création') ou modification }
Procedure RunWorkflows(Var E : TEntity; RecId : Integer; Ev : String);
{ valeur affichee d'un champ (montant, date, oui/non, recherche) }
Function ShowValue(FType, LookupEntity, V : String) : String;
{ composants du tableau de bord (compteurs, listes) }
Procedure RenderComponents;
{ entites d'une application (StdApp.Entities : noms separes par des virgules) }
Function AppEntities(AppName : String) : String;

Implementation

Function EntityFromRs(Rs : RecordSet; Var E : TEntity) : Boolean;
Begin
  EntityFromRs := Not Rs.Eof;
  If Rs.Eof Then Exit;
  E.Id := Rs['Id']; E.Name := Rs['Name']; E.TableName := Rs['TableName']; E.FileName := Rs['FileName'];
  E.Label_ := Rs['Label']; E.PluralLabel := Rs['PluralLabel']; E.AppName := Rs['AppName'];
  E.Version := Rs['Version']; E.Published := Rs['Published'];
End;

Function EntityLoad(Id : Integer; Var E : TEntity) : Boolean;
Begin
  E.Id := 0;
  EntityLoad := EntityFromRs(Db.Query('SELECT * FROM StdEntity WHERE Id = ' + IntToStr(Id)), E);
End;

Function EntityByName(Name : String; Var E : TEntity) : Boolean;
Begin
  E.Id := 0;
  EntityByName := EntityFromRs(Db.Query('SELECT * FROM StdEntity WHERE Name = ' + SqlS(Name)), E);
End;

Function ValidIdent(S : String) : Boolean;
Var K : Integer; C : String; Ok : Boolean;
Begin
  Ok := (Length(S) >= 2) And (Length(S) <= 30);
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If Not (((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_') Or ((C >= '0') And (C <= '9') And (K > 1))) Then
      Ok := False;
  End;
  ValidIdent := Ok;
End;

Function EntityCreate(Var E : TEntity; Var Err : String) : Boolean;
Begin
  EntityCreate := False;
  Err := '';
  If Not ValidIdent(E.Name) Then Err := 'Nom invalide : lettres, chiffres et _ seulement (2 à 30 caractères).'
  Else If E.Label_ = '' Then Err := 'Le libellé est obligatoire.'
  Else If DbCount('StdEntity', 'Name = ' + SqlS(E.Name)) > 0 Then Err := 'Une entité porte déjà ce nom.';
  If Err <> '' Then Exit;
  If E.PluralLabel = '' Then E.PluralLabel := E.Label_;
  Db.Execute('INSERT INTO StdEntity (Name, TableName, FileName, Label, PluralLabel, AppName, Version, Published, Created) ' +
             'VALUES (' + SqlS(E.Name) + ', '''', '''', ' + SqlS(E.Label_) + ', ' + SqlS(E.PluralLabel) + ', ' +
             SqlS(E.AppName) + ', 0, 0, ' + SqlS(NowIso) + ')');
  E.Id := Db.LastInsertId;
  Audit('StdEntity', E.Id, 'Création', E.Name);
  EntityCreate := True;
End;

Function FieldAdd(EntityId : Integer; Name, Lbl, FType : String; Size, Req : Integer; Choices, Lookup, Section : String;
                  InList : Integer; Var Err : String) : Boolean;
Var Ord_ : Integer;
Begin
  FieldAdd := False;
  Err := '';
  If Not ValidIdent(Name) Then Err := 'Nom de champ invalide.'
  Else If UpperCase(Name) = 'ID' Then Err := 'Le champ Id est réservé.'
  Else If Pos('|' + FType + '|', '|' + FieldTypes + '|') = 0 Then Err := 'Type inconnu.'
  Else If DbCount('StdField', 'EntityId = ' + IntToStr(EntityId) + ' AND Name = ' + SqlS(Name)) > 0 Then
    Err := 'Ce champ existe déjà.'
  Else If (FType = 'Recherche') And (DbCount('StdEntity', 'Name = ' + SqlS(Lookup)) = 0) And
          (Pos('|' + Lookup + '|', '|Account|Contact|Product|User|') = 0) Then
    Err := 'Entité de recherche inconnue : ' + Lookup;
  If Err <> '' Then Exit;
  If (Size <= 0) Or (Size > 250) Then Size := 60;
  Ord_ := DbCount('StdField', 'EntityId = ' + IntToStr(EntityId)) + 1;
  If Lbl = '' Then Lbl := Name;
  Db.Execute('INSERT INTO StdField (EntityId, Name, Label, FType, Size, Required, Choices, LookupEntity, FormOrder, InList, ' +
             'Section) VALUES (' + IntToStr(EntityId) + ', ' + SqlS(Name) + ', ' + SqlS(Lbl) + ', ' + SqlS(FType) + ', ' +
             IntToStr(Size) + ', ' + IntToStr(Req) + ', ' + SqlS(Choices) + ', ' + SqlS(Lookup) + ', ' + IntToStr(Ord_) +
             ', ' + IntToStr(InList) + ', ' + SqlS(Section) + ')');
  Audit('StdField', EntityId, 'Champ ajouté', Name + ' (' + FType + ')');
  FieldAdd := True;
End;

Function SqlType(FType : String; Size : Integer) : String;
Begin
  If FType = 'Nombre' Then SqlType := 'INTEGER'
  Else If FType = 'Montant' Then SqlType := 'DECIMAL(12,2)'
  Else If FType = 'Date' Then SqlType := 'CHAR(10)'
  Else If (FType = 'Oui/Non') Or (FType = 'Recherche') Then SqlType := 'INTEGER'
  Else If FType = 'Choix' Then SqlType := 'VARCHAR(40)'
  Else
  Begin
    If (Size <= 0) Or (Size > 250) Then Size := 60;
    SqlType := 'VARCHAR(' + IntToStr(Size) + ')';
  End;
End;

Function EntityPublish(Id : Integer; Var Err : String) : Boolean;
Var E : TEntity; Rs, Old : RecordSet; Cols, Ins, NewTab, NewFile, Names, V, OldCols : String; N, K, Copied : Integer;
    FNames, FTypes : Array[1..60] Of String;
Begin
  EntityPublish := False;
  Err := '';
  If Not EntityLoad(Id, E) Then
  Begin
    Err := 'Entité introuvable.';
    Exit;
  End;
  Cols := ''; Names := ''; N := 0;
  Rs := Db.Query('SELECT Name, FType, Size FROM StdField WHERE EntityId = ' + IntToStr(Id) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    If N < 60 Then
    Begin
      N := N + 1;
      FNames[N] := Rs['Name']; FTypes[N] := Rs['FType'];
      Cols := Cols + ', ' + Rs['Name'] + ' ' + SqlType(Rs['FType'], Rs['Size']);
    End;
    Rs.Next;
  End;
  Rs.Close;
  If N = 0 Then
  Begin
    Err := 'Ajoutez au moins un champ avant de publier.';
    Exit;
  End;
  { nouvelle version : X<id>V<version> dans le fichier X<id>_<version>.DAT }
  NewTab := 'X' + IntToStr(Id) + 'V' + IntToStr(E.Version + 1);
  NewFile := 'X' + IntToStr(Id) + '_' + IntToStr(E.Version + 1) + '.DAT';
  Db.Execute('CREATE TABLE ' + NewTab + ' (Id IDENTITY PRIMARY KEY' + Cols + ') USING ' + SqlS(NewFile));
  Copied := 0;
  If E.TableName <> '' Then
  Begin
    { recopie des enregistrements : les champs communs gardent leur valeur }
    Old := Db.Query('SELECT * FROM ' + E.TableName + ' ORDER BY Id');
    OldCols := '|';
    For K := 0 To Old.FieldCount - 1 Do OldCols := OldCols + UpperCase(Old.FieldName(K)) + '|';
    While Not Old.Eof Do
    Begin
      Ins := 'INSERT INTO ' + NewTab + ' (Id';
      V := ') VALUES (' + IntToStr(Old['Id']);
      For K := 1 To N Do
        If Pos('|' + UpperCase(FNames[K]) + '|', OldCols) > 0 Then
        Begin
          Ins := Ins + ', ' + FNames[K];
          If (FTypes[K] = 'Nombre') Or (FTypes[K] = 'Montant') Or (FTypes[K] = 'Oui/Non') Or (FTypes[K] = 'Recherche') Then
            V := V + ', ' + SqlN(NumOf(Old[FNames[K]]))
          Else V := V + ', ' + SqlS(Old[FNames[K]]);
        End;
      Db.Execute(Ins + V + ')');
      Copied := Copied + 1;
      Old.Next;
    End;
    Old.Close;
    Db.Execute('DROP TABLE ' + E.TableName);
  End;
  Db.Execute('UPDATE StdEntity SET TableName = ' + SqlS(NewTab) + ', FileName = ' + SqlS(NewFile) + ', Version = ' +
             IntToStr(E.Version + 1) + ', Published = 1 WHERE Id = ' + IntToStr(Id));
  Audit('StdEntity', Id, 'Publication', NewTab + ' (' + IntToStr(N) + ' champs, ' + IntToStr(Copied) + ' enregistrements)');
  EntityPublish := True;
End;

Function EntityDelete(Id : Integer; Var Err : String) : Boolean;
Var E : TEntity;
Begin
  EntityDelete := False;
  Err := '';
  If Not EntityLoad(Id, E) Then
  Begin
    Err := 'Entité introuvable.';
    Exit;
  End;
  If DbCount('StdField', 'LookupEntity = ' + SqlS(E.Name)) > 0 Then
  Begin
    Err := 'Une autre entité fait référence à celle-ci (champ de recherche).';
    Exit;
  End;
  If E.TableName <> '' Then Db.Execute('DROP TABLE ' + E.TableName);
  Db.Execute('DELETE FROM StdField WHERE EntityId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdView WHERE EntityId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdForm WHERE EntityId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdWorkflow WHERE EntityId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdEntity WHERE Id = ' + IntToStr(Id));
  Audit('StdEntity', Id, 'Suppression', E.Name);
  EntityDelete := True;
End;

Function ListColumns(EntityId : Integer) : String;
Var Rs : RecordSet; S : String;
Begin
  S := DbScalar('SELECT Columns FROM StdView WHERE EntityId = ' + IntToStr(EntityId) + ' AND IsDefault = 1');
  If S = '' Then
  Begin
    Rs := Db.Query('SELECT Name FROM StdField WHERE EntityId = ' + IntToStr(EntityId) + ' AND InList = 1 ORDER BY FormOrder');
    While Not Rs.Eof Do
    Begin
      If S <> '' Then S := S + ',';
      S := S + Rs['Name'];
      Rs.Next;
    End;
    Rs.Close;
  End;
  ListColumns := S;
End;

Function CondTrue(Op, A, B : String) : Boolean;
Begin
  If Op = '=' Then CondTrue := A = B
  Else If Op = '<>' Then CondTrue := A <> B
  Else If Op = '>' Then CondTrue := NumOf(A) > NumOf(B)
  Else If Op = '<' Then CondTrue := NumOf(A) < NumOf(B)
  Else If Op = '*' Then CondTrue := True
  Else CondTrue := False;
End;

Procedure RunWorkflows(Var E : TEntity; RecId : Integer; Ev : String);
Var Rs, R : RecordSet; Cur, Ft : String; Fire : Boolean;
Begin
  If E.TableName = '' Then Exit;
  Rs := Db.Query('SELECT * FROM StdWorkflow WHERE EntityId = ' + IntToStr(E.Id) + ' AND Active = 1');
  While Not Rs.Eof Do
  Begin
    If (Rs['OnEvent'] = Ev) Or (Rs['OnEvent'] = 'Toujours') Then
    Begin
      Fire := True;
      If Rs['CondField'] <> '' Then
      Begin
        R := Db.Query('SELECT ' + Rs['CondField'] + ' FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(RecId));
        If R.Eof Then Cur := '' Else Cur := R[0];
        Fire := CondTrue(Rs['CondOp'], Cur, Rs['CondValue']);
      End;
      If Fire Then
      Begin
        If Rs['Action'] = 'Définir champ' Then
        Begin
          Ft := DbScalar('SELECT FType FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(Rs['ActField']));
          If (Ft = 'Nombre') Or (Ft = 'Montant') Or (Ft = 'Oui/Non') Or (Ft = 'Recherche') Then
            Db.Execute('UPDATE ' + E.TableName + ' SET ' + Rs['ActField'] + ' = ' + SqlN(NumOf(Rs['ActValue'])) +
                       ' WHERE Id = ' + IntToStr(RecId))
          Else If Ft <> '' Then
            Db.Execute('UPDATE ' + E.TableName + ' SET ' + Rs['ActField'] + ' = ' + SqlS(Rs['ActValue']) +
                       ' WHERE Id = ' + IntToStr(RecId));
        End
        Else If Rs['Action'] = 'Créer tâche' Then
          Db.Execute('INSERT INTO CrmActivity (Kind, Subject, RegEntity, RegId, DueDate, Done, OwnerId, Notes, Created) VALUES (' +
                     '''Tâche'', ' + SqlS(Clip(Rs['ActValue'], 100)) + ', ' + SqlS(E.Name) + ', ' + IntToStr(RecId) + ', ' +
                     SqlS(AddDaysIso(TodayIso, 1)) + ', 0, ' + IntToStr(DbUserId) + ', ' +
                     SqlS('Flux de travail : ' + Rs['Name']) + ', ' + SqlS(NowIso) + ')');
        Audit(E.Name, RecId, 'Flux de travail', Rs['Name'] + ' : ' + Rs['Action']);
        Db.Execute('UPDATE StdWorkflow SET Runs = Runs + 1 WHERE Id = ' + IntToStr(Rs['Id']));
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Function ShowValue(FType, LookupEntity, V : String) : String;
Var E : TEntity; S : String;
Begin
  If FType = 'Montant' Then ShowValue := Money(NumOf(V))
  Else If FType = 'Date' Then ShowValue := DateFr(V)
  Else If FType = 'Oui/Non' Then ShowValue := IfS(NumOf(V) <> 0, 'Oui', 'Non')
  Else If FType = 'Recherche' Then
  Begin
    S := '';
    If NumOf(V) > 0 Then
    Begin
      If LookupEntity = 'Account' Then S := DbScalar('SELECT Name FROM CrmAccount WHERE Id = ' + V)
      Else If LookupEntity = 'Contact' Then S := DbScalar('SELECT LastName FROM CrmContact WHERE Id = ' + V)
      Else If LookupEntity = 'Product' Then S := DbScalar('SELECT Name FROM SalProduct WHERE Id = ' + V)
      Else If LookupEntity = 'User' Then S := DbScalar('SELECT FullName FROM SecUser WHERE Id = ' + V)
      Else If EntityByName(LookupEntity, E) And (E.TableName <> '') Then
        S := DbScalar('SELECT * FROM ' + E.TableName + ' WHERE Id = ' + V);
      If S = '' Then S := '#' + V;
    End;
    ShowValue := H(S);
  End
  Else ShowValue := H(V);
End;

Procedure RenderComponents;
Var Rs, R : RecordSet; E : TEntity; N : Integer; Cols, C : String; P : Integer;
Begin
  Rs := Db.Query('SELECT * FROM StdComponent WHERE Active = 1 ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If EntityByName(Rs['EntityName'], E) And (E.TableName <> '') Then
    Begin
      WriteLn('<h2>' + H(Rs['Name']) + '</h2>');
      If Rs['Kind'] = 'Compteur' Then
        WriteLn('<table class="kpis" cellspacing="8"><tr><td class="kpi"><a href="/STUDIO/ENTITIES/RECORDS.PSP?e=' + E.Name +
                '"><div class="v">' + IntToStr(DbCount(E.TableName, '')) + '</div><div class="l">' + H(E.PluralLabel) +
                '</div></a></td></tr></table>')
      Else
      Begin
        Cols := ListColumns(E.Id);
        WriteLn('<table class="grid" cellspacing="0">');
        R := Db.Query('SELECT * FROM ' + E.TableName + ' ORDER BY Id DESC LIMIT 5');
        N := 0;
        While Not R.Eof Do
        Begin
          C := Cols + ',';
          Write('<tr><td><a href="/STUDIO/ENTITIES/RECORD.PSP?e=' + E.Name + '&id=' + IntToStr(R['Id']) + '">#' + IntToStr(R['Id']) + '</a></td>');
          While C <> ',' Do
          Begin
            P := Pos(',', C);
            If P > 1 Then Write('<td>' + H(R[Copy(C, 1, P - 1)]) + '</td>');
            C := Copy(C, P + 1, 500);
            If C = '' Then C := ',';
          End;
          WriteLn('</tr>');
          N := N + 1;
          R.Next;
        End;
        R.Close;
        If N = 0 Then WriteLn('<tr><td class="empty">Aucun enregistrement.</td></tr>');
        WriteLn('</table>');
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Function AppEntities(AppName : String) : String;
Begin
  AppEntities := DbScalar('SELECT Entities FROM StdApp WHERE Name = ' + SqlS(AppName));
End;

End.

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
  { types des champs ; Taille : caracteres (textes) ou decimales (Decimal) }
  FieldTypes = 'Texte|Texte long|Nombre|Décimal|Montant|Date|Date heure|Oui/Non|Choix|Recherche|Courriel|' +
               'Téléphone|Adresse Web|Numéro auto';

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
{ type numerique (colonne INTEGER ou DECIMAL) }
Function FieldTypeNum(FType : String) : Boolean;
{ taille effective d'un champ texte (caracteres de la colonne) }
Function FieldCharSize(FType : String; Size : Integer) : Integer;
{ colonnes d'une table du dictionnaire : '|NOM|NOM2|' (majuscules) }
Function TableColumns(Table : String) : String;
{ la colonne Col de la table est-elle numerique (dictionnaire) ? }
Function ColumnNumeric(Table, Col : String) : Boolean;
{ valeur V convertie vers un champ (litteral SQL) ; Ok faux si la valeur
  est perdue ou tronquee }
Function ConvValue(FType : String; Size : Integer; Choices, V : String; Var Ok : Boolean) : String;
{ effet d'une modification de champ sur les donnees deja saisies : Total
  enregistrements, Bad valeurs qui ne passent pas, Sample quelques-unes }
Procedure FieldImpact(FieldId : Integer; NewType : String; NewSize : Integer; NewChoices : String;
                      Var Total, Bad : Integer; Var Sample : String);
{ modifie un champ : libelle, obligatoire, section, liste, choix, ordre
  sans republier ; nom, type, taille ou entite de recherche : la table est
  republiee aussitot (donnees recopiees et converties, references
  renommees). Accept : les valeurs qui ne passent pas sont videes. }
Function FieldUpdate(FieldId : Integer; Name, Lbl, FType : String; Size, Req : Integer; Choices, Lookup, Section : String;
                     InList : Integer; Accept : Boolean; Var Report, Err : String) : Boolean;
{ monter (Dir = -1) ou descendre (1) un champ dans l'ordre du formulaire }
Procedure FieldMove(FieldId, Dir : Integer);
{ retire un champ (et ses references) ; la colonne part a la publication }
Function FieldDelete(FieldId : Integer; Var Err : String) : Boolean;
{ remplace (New = '' : retire) un nom de champ dans les vues, formulaires,
  flux de travail, relations et commandes de l'entite }
Procedure RenameRefs(EntityId : Integer; Old, New : String);
{ changements que la prochaine publication fera a la table : lignes
  separees par #10 ; Lost : valeurs non vides qui seront perdues }
Function PublishPreview(Id : Integer; Var Lost : Integer) : String;
{ cree ou recree la table de l'entite (nouvelle version, donnees recopiees) }
Function EntityPublish(Id : Integer; Var Err : String) : Boolean;
{ idem ; RenFrom -> RenTo : champ renomme (ses donnees suivent) ; Report :
  bilan (enregistrements recopies, valeurs non converties) }
Function EntityPublishEx(Id : Integer; RenFrom, RenTo : String; Var Report, Err : String) : Boolean;
Function EntityDelete(Id : Integer; Var Err : String) : Boolean;
{ colonnes de la liste : vue par defaut, sinon les champs "dans la liste" }
Function ListColumns(EntityId : Integer) : String;
{ flux de travail : apres creation (Ev = 'Création') ou modification }
Procedure RunWorkflows(Var E : TEntity; RecId : Integer; Ev : String);
{ un flux de travail sur un enregistrement (Ev = '' : lance a la main, par
  une commande ; la condition s'applique) ; vrai s'il a agi }
Function WorkflowApply(Var E : TEntity; RecId, WfId : Integer; Ev : String) : Boolean;
{ condition : Op '=', '<>', '>', '<', 'LIKE' (contient) ou '*' (toujours) }
Function CondCheck(Op, A, B : String) : Boolean;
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
  If FType = 'Décimal' Then
  Begin
    If (Size < 0) Or (Size > 6) Then Size := 2;
  End
  Else If (Size <= 0) Or (Size > 250) Then Size := 60;
  If (FType = 'Choix') And (Choices = '') Then
  Begin
    Err := 'Indiquez les choix (A|B|C).';
    Exit;
  End;
  Ord_ := DbCount('StdField', 'EntityId = ' + IntToStr(EntityId)) + 1;
  If Lbl = '' Then Lbl := Name;
  Db.Execute('INSERT INTO StdField (EntityId, Name, Label, FType, Size, Required, Choices, LookupEntity, FormOrder, InList, ' +
             'Section) VALUES (' + IntToStr(EntityId) + ', ' + SqlS(Name) + ', ' + SqlS(Lbl) + ', ' + SqlS(FType) + ', ' +
             IntToStr(Size) + ', ' + IntToStr(Req) + ', ' + SqlS(Choices) + ', ' + SqlS(Lookup) + ', ' + IntToStr(Ord_) +
             ', ' + IntToStr(InList) + ', ' + SqlS(Section) + ')');
  Audit('StdField', EntityId, 'Champ ajouté', Name + ' (' + FType + ')');
  FieldAdd := True;
End;

Function FieldTypeNum(FType : String) : Boolean;
Begin
  FieldTypeNum := (FType = 'Nombre') Or (FType = 'Montant') Or (FType = 'Décimal') Or (FType = 'Oui/Non') Or
                  (FType = 'Recherche');
End;

Function FieldCharSize(FType : String; Size : Integer) : Integer;
Begin
  If FType = 'Texte long' Then FieldCharSize := 250
  Else If FType = 'Choix' Then FieldCharSize := 40
  Else If FType = 'Date' Then FieldCharSize := 10
  Else If FType = 'Date heure' Then FieldCharSize := 16
  Else If (FType = 'Téléphone') Or (FType = 'Numéro auto') Then FieldCharSize := 30
  Else If (FType = 'Courriel') Or (FType = 'Adresse Web') Then
  Begin
    If (Size < 20) Or (Size > 250) Then FieldCharSize := 100 Else FieldCharSize := Size;
  End
  Else If (Size <= 0) Or (Size > 250) Then FieldCharSize := 60
  Else FieldCharSize := Size;
End;

Function SqlType(FType : String; Size : Integer) : String;
Begin
  If FType = 'Nombre' Then SqlType := 'INTEGER'
  Else If FType = 'Montant' Then SqlType := 'DECIMAL(12,2)'
  Else If FType = 'Décimal' Then
  Begin
    If (Size < 0) Or (Size > 6) Then Size := 2;
    SqlType := 'DECIMAL(15,' + IntToStr(Size) + ')';
  End
  Else If FType = 'Date' Then SqlType := 'CHAR(10)'
  Else If FType = 'Date heure' Then SqlType := 'CHAR(16)'
  Else If (FType = 'Oui/Non') Or (FType = 'Recherche') Then SqlType := 'INTEGER'
  Else SqlType := 'VARCHAR(' + IntToStr(FieldCharSize(FType, Size)) + ')';
End;

Function TableColumns(Table : String) : String;
Var Rs : RecordSet; F : Integer; S : String;
Begin
  TableColumns := '|';
  If Table = '' Then Exit;
  F := 0;
  Rs := Db.Query('SELECT Xf$Id, Xf$Name FROM X$File');
  While Not Rs.Eof Do
  Begin
    If UpperCase(Trim(Rs[1])) = UpperCase(Table) Then F := Rs[0];
    Rs.Next;
  End;
  Rs.Close;
  If F = 0 Then Exit;
  S := '|';
  Rs := Db.Query('SELECT Xe$Name FROM X$Field WHERE Xe$File = ' + IntToStr(F) + ' AND Xe$DataType < 200');
  While Not Rs.Eof Do
  Begin
    S := S + UpperCase(Trim(Rs[0])) + '|';
    Rs.Next;
  End;
  Rs.Close;
  TableColumns := S;
End;

Function ColumnNumeric(Table, Col : String) : Boolean;
Var Rs : RecordSet; F, T : Integer;
Begin
  ColumnNumeric := False;
  F := 0;
  Rs := Db.Query('SELECT Xf$Id, Xf$Name FROM X$File');
  While Not Rs.Eof Do
  Begin
    If UpperCase(Trim(Rs[1])) = UpperCase(Table) Then F := Rs[0];
    Rs.Next;
  End;
  Rs.Close;
  If F = 0 Then Exit;
  Rs := Db.Query('SELECT Xe$Name, Xe$DataType FROM X$Field WHERE Xe$File = ' + IntToStr(F));
  While Not Rs.Eof Do
  Begin
    If UpperCase(Trim(Rs[0])) = UpperCase(Col) Then
    Begin
      T := Rs[1];
      ColumnNumeric := (T = 1) Or (T = 2) Or (T = 5) Or (T = 6) Or (T = 8) Or (T = 9) Or (T = 14) Or (T = 15);
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

{ arrondi a D decimales }
Function RoundD(X : Double; D : Integer) : Double;
Var M : Double; K : Integer;
Begin
  M := 1;
  For K := 1 To D Do M := M * 10;
  If X >= 0 Then RoundD := Int(X * M + 0.5) / M Else RoundD := -Int(-X * M + 0.5) / M;
End;

Function NumText(V : String) : Boolean;
Begin
  V := StrReplace(StrReplace(StrReplace(Trim(V), ',', '.'), ' ', ''), Chr(160), '');
  NumText := (V <> '') And IsNumeric(V);
End;

Function ConvValue(FType : String; Size : Integer; Choices, V : String; Var Ok : Boolean) : String;
Var L, C : String; K : Integer; Good : Boolean;
Begin
  Ok := True;
  V := Trim(V);
  If FieldTypeNum(FType) Then
  Begin
    If FType = 'Oui/Non' Then
    Begin
      L := LowerCase(V);
      If (L = '1') Or (L = 'oui') Or (L = 'o') Or (L = 'vrai') Or (L = 'true') Or (L = 'on') Or (L = 'yes') Then ConvValue := '1'
      Else If (L = '') Or (L = '0') Or (L = 'non') Or (L = 'n') Or (L = 'faux') Or (L = 'false') Or (L = 'off') Or (L = 'no') Then
        ConvValue := '0'
      Else If NumText(V) Then ConvValue := IfS(NumOf(V) <> 0, '1', '0')
      Else
      Begin
        Ok := False;
        ConvValue := '0';
      End;
    End
    Else If V = '' Then ConvValue := '0'
    Else If Not NumText(V) Then
    Begin
      Ok := False;
      ConvValue := '0';
    End
    Else If (FType = 'Nombre') Or (FType = 'Recherche') Then
    Begin
      If Int(NumOf(V)) <> NumOf(V) Then Ok := False;
      ConvValue := IntToStr(Round(NumOf(V)));
    End
    Else If FType = 'Montant' Then
    Begin
      If RoundD(NumOf(V), 2) <> NumOf(V) Then Ok := False;
      ConvValue := SqlN(RoundD(NumOf(V), 2));
    End
    Else
    Begin
      If (Size < 0) Or (Size > 6) Then Size := 2;
      If RoundD(NumOf(V), Size) <> NumOf(V) Then Ok := False;
      ConvValue := SqlN(RoundD(NumOf(V), Size));
    End;
    Exit;
  End;
  { textes }
  If V = '' Then
  Begin
    ConvValue := SqlS('');
    Exit;
  End;
  If FType = 'Date' Then
  Begin
    If ValidDate(Copy(V, 1, 10)) Then ConvValue := SqlS(Copy(V, 1, 10))
    Else
    Begin
      Ok := False;
      ConvValue := SqlS('');
    End;
  End
  Else If FType = 'Date heure' Then
  Begin
    If Not ValidDate(Copy(V, 1, 10)) Then
    Begin
      Ok := False;
      ConvValue := SqlS('');
    End
    Else If Length(V) >= 16 Then ConvValue := SqlS(Copy(V, 1, 10) + ' ' + Copy(V, 12, 5))
    Else ConvValue := SqlS(Copy(V, 1, 10) + ' 00:00');
  End
  Else If FType = 'Choix' Then
  Begin
    If Pos('|' + V + '|', '|' + Choices + '|') > 0 Then ConvValue := SqlS(V)
    Else
    Begin
      Ok := False;
      ConvValue := SqlS('');
    End;
  End
  Else If FType = 'Courriel' Then
  Begin
    If ValidEmail(V) And (Length(V) <= FieldCharSize(FType, Size)) Then ConvValue := SqlS(V)
    Else
    Begin
      Ok := False;
      ConvValue := SqlS('');
    End;
  End
  Else If FType = 'Téléphone' Then
  Begin
    Good := True;
    For K := 1 To Length(V) Do
    Begin
      C := Copy(V, K, 1);
      If Pos(C, '0123456789 +-().poste') = 0 Then Good := False;
    End;
    If Good And (Length(V) <= 30) Then ConvValue := SqlS(V)
    Else
    Begin
      Ok := False;
      ConvValue := SqlS('');
    End;
  End
  Else
  Begin
    K := FieldCharSize(FType, Size);
    If Length(V) > K Then Ok := False;
    ConvValue := SqlS(Copy(V, 1, K));
  End;
End;

Function EntityPublishEx(Id : Integer; RenFrom, RenTo : String; Var Report, Err : String) : Boolean;
Var E : TEntity; Rs, Old : RecordSet; Cols, Ins, NewTab, NewFile, V, OldCols, Src, Lit : String;
    N, K, Copied, Bad : Integer; Ok : Boolean;
    FNames, FTypes, FChoices : Array[1..60] Of String;
    FSizes : Array[1..60] Of Integer;
Begin
  EntityPublishEx := False;
  Err := ''; Report := '';
  If Not EntityLoad(Id, E) Then
  Begin
    Err := 'Entité introuvable.';
    Exit;
  End;
  Cols := ''; N := 0;
  Rs := Db.Query('SELECT Name, FType, Size, Choices FROM StdField WHERE EntityId = ' + IntToStr(Id) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    If N < 60 Then
    Begin
      N := N + 1;
      FNames[N] := Rs['Name']; FTypes[N] := Rs['FType']; FSizes[N] := Rs['Size']; FChoices[N] := Rs['Choices'];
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
  Copied := 0; Bad := 0;
  If E.TableName <> '' Then
  Begin
    { recopie des enregistrements : chaque champ reprend sa colonne (ou
      celle de son ancien nom), convertie vers son type }
    Old := Db.Query('SELECT * FROM ' + E.TableName + ' ORDER BY Id');
    OldCols := '|';
    For K := 0 To Old.FieldCount - 1 Do OldCols := OldCols + UpperCase(Old.FieldName(K)) + '|';
    While Not Old.Eof Do
    Begin
      Ins := 'INSERT INTO ' + NewTab + ' (Id';
      V := ') VALUES (' + IntToStr(Old['Id']);
      For K := 1 To N Do
      Begin
        Src := FNames[K];
        If (RenTo <> '') And (UpperCase(FNames[K]) = UpperCase(RenTo)) Then Src := RenFrom;
        If Pos('|' + UpperCase(Src) + '|', OldCols) > 0 Then
        Begin
          Lit := ConvValue(FTypes[K], FSizes[K], FChoices[K], Old[Src], Ok);
          If Not Ok Then Bad := Bad + 1;
          If (FTypes[K] = 'Numéro auto') And (Trim(Old[Src]) = '') Then
            Lit := SqlS(NextNumber('X' + E.Name + '.' + FNames[K], FChoices[K]));
          Ins := Ins + ', ' + FNames[K];
          V := V + ', ' + Lit;
        End
        Else If FTypes[K] = 'Numéro auto' Then
        Begin
          { nouveau numero automatique : les enregistrements existants en recoivent un }
          Ins := Ins + ', ' + FNames[K];
          V := V + ', ' + SqlS(NextNumber('X' + E.Name + '.' + FNames[K], FChoices[K]));
        End;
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
  Report := IntToStr(Copied) + ' enregistrements recopiés';
  If Bad > 0 Then Report := Report + ', ' + IntToStr(Bad) + ' valeurs non converties (vidées ou tronquées)';
  Audit('StdEntity', Id, 'Publication', NewTab + ' (' + IntToStr(N) + ' champs, ' + Report + ')');
  EntityPublishEx := True;
End;

Function EntityPublish(Id : Integer; Var Err : String) : Boolean;
Var R : String;
Begin
  EntityPublish := EntityPublishEx(Id, '', '', R, Err);
End;

Procedure FieldImpact(FieldId : Integer; NewType : String; NewSize : Integer; NewChoices : String;
                      Var Total, Bad : Integer; Var Sample : String);
Var Rs, R : RecordSet; E : TEntity; Nm : String; Ok : Boolean; Lit : String;
Begin
  Total := 0; Bad := 0; Sample := '';
  Rs := Db.Query('SELECT * FROM StdField WHERE Id = ' + IntToStr(FieldId));
  If Rs.Eof Then Exit;
  Nm := Rs['Name'];
  If Not EntityLoad(Rs['EntityId'], E) Then Exit;
  Rs.Close;
  If (E.TableName = '') Or (Pos('|' + UpperCase(Nm) + '|', TableColumns(E.TableName)) = 0) Then Exit;
  R := Db.Query('SELECT Id, ' + Nm + ' FROM ' + E.TableName);
  While Not R.Eof Do
  Begin
    Total := Total + 1;
    Lit := ConvValue(NewType, NewSize, NewChoices, R[1], Ok);
    If Not Ok Then
    Begin
      Bad := Bad + 1;
      If Bad <= 5 Then
      Begin
        If Sample <> '' Then Sample := Sample + ', ';
        Sample := Sample + '#' + IntToStr(R[0]) + ' « ' + Clip(R[1], 30) + ' »';
      End;
    End;
    R.Next;
  End;
  R.Close;
End;

{ remplace le jeton Old (nom de champ entier) par New dans une liste
  'a,b;Sec:c' ; New = '' retire le jeton et nettoie les separateurs }
Function SwapToken(L, Old, New : String) : String;
Var R, T, C : String; K : Integer;
Begin
  R := ''; T := '';
  L := L + ',';
  For K := 1 To Length(L) Do
  Begin
    C := Copy(L, K, 1);
    If (C = ',') Or (C = ';') Or (C = ':') Then
    Begin
      If (C <> ':') And (UpperCase(Trim(T)) = UpperCase(Old)) Then T := New;
      If Not ((T = '') And (C = ',')) Then R := R + T + C
      Else If (C = ',') And (T = '') And (Copy(R, Length(R), 1) = ':') Then ;
      T := '';
    End
    Else T := T + C;
  End;
  { virgule finale ajoutee, et separateurs orphelins }
  If Copy(R, Length(R), 1) = ',' Then R := Copy(R, 1, Length(R) - 1);
  R := StrReplace(StrReplace(R, ',,', ','), ':,', ':');
  R := StrReplace(R, ',;', ';');
  If Copy(R, 1, 1) = ',' Then R := Copy(R, 2, 500);
  SwapToken := R;
End;

Procedure RenameRefs(EntityId : Integer; Old, New : String);
Var Rs : RecordSet; E : TEntity;
Begin
  If Not EntityLoad(EntityId, E) Then Exit;
  Rs := Db.Query('SELECT Id, Columns, FilterField, SortField FROM StdView WHERE EntityId = ' + IntToStr(EntityId));
  While Not Rs.Eof Do
  Begin
    Db.Execute('UPDATE StdView SET Columns = ' + SqlS(SwapToken(Rs['Columns'], Old, New)) +
               IfS(UpperCase(Rs['FilterField']) = UpperCase(Old), ', FilterField = ' + SqlS(New) + IfS(New = '', ', FilterOp = ''''', ''), '') +
               IfS(UpperCase(Rs['SortField']) = UpperCase(Old), ', SortField = ' + SqlS(New), '') +
               ' WHERE Id = ' + IntToStr(Rs['Id']));
    Rs.Next;
  End;
  Rs.Close;
  Rs := Db.Query('SELECT Id, Layout FROM StdForm WHERE EntityId = ' + IntToStr(EntityId));
  While Not Rs.Eof Do
  Begin
    Db.Execute('UPDATE StdForm SET Layout = ' + SqlS(SwapToken(Rs['Layout'], Old, New)) + ' WHERE Id = ' + IntToStr(Rs['Id']));
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('UPDATE StdWorkflow SET CondField = ' + SqlS(New) + IfS(New = '', ', CondOp = ''*''', '') + ' WHERE EntityId = ' +
             IntToStr(EntityId) + ' AND CondField = ' + SqlS(Old));
  If New = '' Then
    Db.Execute('UPDATE StdWorkflow SET Active = 0 WHERE EntityId = ' + IntToStr(EntityId) + ' AND ActField = ' + SqlS(Old));
  Db.Execute('UPDATE StdWorkflow SET ActField = ' + SqlS(New) + ' WHERE EntityId = ' + IntToStr(EntityId) + ' AND ActField = ' +
             SqlS(Old));
  If New = '' Then Db.Execute('DELETE FROM StdRelation WHERE FromEntity = ' + SqlS(E.Name) + ' AND FieldName = ' + SqlS(Old))
  Else Db.Execute('UPDATE StdRelation SET FieldName = ' + SqlS(New) + ' WHERE FromEntity = ' + SqlS(E.Name) +
                  ' AND FieldName = ' + SqlS(Old));
  { commandes (table creee par UpCmd sur une base plus ancienne) }
  If TableColumns('StdCommand') = '|' Then Exit;
  If New = '' Then
    Db.Execute('UPDATE StdCommand SET Active = 0 WHERE EntityName = ' + SqlS(E.Name) + ' AND Field = ' + SqlS(Old));
  Db.Execute('UPDATE StdCommand SET Field = ' + SqlS(New) + ' WHERE EntityName = ' + SqlS(E.Name) + ' AND Field = ' + SqlS(Old));
  Db.Execute('UPDATE StdCommand SET CondField = ' + SqlS(New) + ' WHERE EntityName = ' + SqlS(E.Name) + ' AND CondField = ' +
             SqlS(Old));
End;

Function FieldUpdate(FieldId : Integer; Name, Lbl, FType : String; Size, Req : Integer; Choices, Lookup, Section : String;
                     InList : Integer; Accept : Boolean; Var Report, Err : String) : Boolean;
Var Rs : RecordSet; E : TEntity; OldName, OldType, OldChoices, OldLookup : String; OldSize, Total, Bad : Integer;
    Struct, Pub : Boolean; Sample : String;
Begin
  FieldUpdate := False;
  Err := ''; Report := '';
  Rs := Db.Query('SELECT * FROM StdField WHERE Id = ' + IntToStr(FieldId));
  If Rs.Eof Then
  Begin
    Err := 'Champ introuvable.';
    Exit;
  End;
  OldName := Rs['Name']; OldType := Rs['FType']; OldSize := Rs['Size']; OldChoices := Rs['Choices'];
  OldLookup := Rs['LookupEntity'];
  If Not EntityLoad(Rs['EntityId'], E) Then Exit;
  Rs.Close;
  If FType = 'Décimal' Then
  Begin
    If (Size < 0) Or (Size > 6) Then Size := 2;
  End
  Else If (Size <= 0) Or (Size > 250) Then Size := 60;
  If Lbl = '' Then Lbl := Name;
  If FType <> 'Recherche' Then Lookup := '';
  If Not ValidIdent(Name) Then Err := 'Nom de champ invalide.'
  Else If UpperCase(Name) = 'ID' Then Err := 'Le champ Id est réservé.'
  Else If Pos('|' + FType + '|', '|' + FieldTypes + '|') = 0 Then Err := 'Type inconnu.'
  Else If (UpperCase(Name) <> UpperCase(OldName)) And
          (DbCount('StdField', 'EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(Name)) > 0) Then
    Err := 'Un autre champ porte déjà ce nom.'
  Else If (FType = 'Choix') And (Choices = '') Then Err := 'Indiquez les choix (A|B|C).'
  Else If (FType = 'Recherche') And (DbCount('StdEntity', 'Name = ' + SqlS(Lookup)) = 0) And
          (Pos('|' + Lookup + '|', '|Account|Contact|Product|User|') = 0) Then
    Err := 'Entité de recherche inconnue : ' + Lookup;
  If Err <> '' Then Exit;
  Pub := (E.TableName <> '') And (Pos('|' + UpperCase(OldName) + '|', TableColumns(E.TableName)) > 0);
  Struct := (Name <> OldName) Or (FType <> OldType) Or (SqlType(FType, Size) <> SqlType(OldType, OldSize)) Or
            (Lookup <> OldLookup);
  { valeurs deja saisies qui ne passeraient pas le nouveau type (ou les
    nouveaux choix) : il faut l'accord explicite }
  If Pub And (Struct Or ((FType = 'Choix') And (Choices <> OldChoices))) Then
  Begin
    FieldImpact(FieldId, FType, Size, Choices, Total, Bad, Sample);
    If (Bad > 0) And Not Accept Then
    Begin
      Err := IntToStr(Bad) + ' valeur(s) sur ' + IntToStr(Total) + ' ne passent pas vers « ' + FType + ' » : ' + Sample +
             '. Cochez la case pour les vider (ou tronquer) et continuer.';
      Exit;
    End;
  End;
  Db.Execute('UPDATE StdField SET Name = ' + SqlS(Name) + ', Label = ' + SqlS(Lbl) + ', FType = ' + SqlS(FType) + ', Size = ' +
             IntToStr(Size) + ', Required = ' + IntToStr(Req) + ', Choices = ' + SqlS(Choices) + ', LookupEntity = ' +
             SqlS(Lookup) + ', Section = ' + SqlS(Section) + ', InList = ' + IntToStr(InList) + ' WHERE Id = ' +
             IntToStr(FieldId));
  If Name <> OldName Then RenameRefs(E.Id, OldName, Name);
  Audit('StdField', FieldId, 'Champ modifié', OldName + IfS(Name <> OldName, ' -> ' + Name, '') + ' (' + FType + ')');
  If Pub And Struct Then
  Begin
    { la table suit tout de suite : nouvelle version, donnees converties }
    If Not EntityPublishEx(E.Id, OldName, Name, Report, Err) Then Exit;
  End
  Else If Pub And (FType = 'Choix') And (Choices <> OldChoices) And Accept Then
  Begin
    { choix retires : les valeurs qui n'existent plus sont videes }
    FieldImpact(FieldId, FType, Size, Choices, Total, Bad, Sample);
    If Bad > 0 Then
    Begin
      Rs := Db.Query('SELECT Id, ' + Name + ' FROM ' + E.TableName);
      While Not Rs.Eof Do
      Begin
        If (Rs[1] <> '') And (Pos('|' + Rs[1] + '|', '|' + Choices + '|') = 0) Then
          Db.Execute('UPDATE ' + E.TableName + ' SET ' + Name + ' = '''' WHERE Id = ' + IntToStr(Rs[0]));
        Rs.Next;
      End;
      Rs.Close;
      Report := IntToStr(Bad) + ' valeurs retirées des choix ont été vidées';
    End;
  End;
  FieldUpdate := True;
End;

Procedure FieldMove(FieldId, Dir : Integer);
Var Rs : RecordSet; Ent, Ord_, OtherId, OtherOrd, K : Integer;
Begin
  Rs := Db.Query('SELECT EntityId FROM StdField WHERE Id = ' + IntToStr(FieldId));
  If Rs.Eof Then Exit;
  Ent := Rs[0];
  Rs.Close;
  { renumerote 1..n, puis echange avec le voisin }
  K := 0;
  Rs := Db.Query('SELECT Id FROM StdField WHERE EntityId = ' + IntToStr(Ent) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    K := K + 1;
    Db.Execute('UPDATE StdField SET FormOrder = ' + IntToStr(K) + ' WHERE Id = ' + IntToStr(Rs[0]));
    Rs.Next;
  End;
  Rs.Close;
  Ord_ := StrToIntDef(DbScalar('SELECT FormOrder FROM StdField WHERE Id = ' + IntToStr(FieldId)), 0);
  OtherOrd := Ord_ + Dir;
  If (OtherOrd < 1) Or (OtherOrd > K) Then Exit;
  OtherId := StrToIntDef(DbScalar('SELECT Id FROM StdField WHERE EntityId = ' + IntToStr(Ent) + ' AND FormOrder = ' +
                                  IntToStr(OtherOrd)), 0);
  Db.Execute('UPDATE StdField SET FormOrder = ' + IntToStr(OtherOrd) + ' WHERE Id = ' + IntToStr(FieldId));
  Db.Execute('UPDATE StdField SET FormOrder = ' + IntToStr(Ord_) + ' WHERE Id = ' + IntToStr(OtherId));
End;

Function FieldDelete(FieldId : Integer; Var Err : String) : Boolean;
Var Rs : RecordSet; Ent : Integer; Nm : String;
Begin
  FieldDelete := False;
  Err := '';
  Rs := Db.Query('SELECT EntityId, Name FROM StdField WHERE Id = ' + IntToStr(FieldId));
  If Rs.Eof Then
  Begin
    Err := 'Champ introuvable.';
    Exit;
  End;
  Ent := Rs[0]; Nm := Rs[1];
  Rs.Close;
  Db.Execute('DELETE FROM StdField WHERE Id = ' + IntToStr(FieldId));
  RenameRefs(Ent, Nm, '');
  Audit('StdField', Ent, 'Champ retiré', Nm);
  FieldDelete := True;
End;

Function PublishPreview(Id : Integer; Var Lost : Integer) : String;
Var E : TEntity; Rs : RecordSet; Cols, Names, S, C : String; P, N : Integer;
Begin
  PublishPreview := '';
  Lost := 0;
  If Not EntityLoad(Id, E) Then Exit;
  Cols := TableColumns(E.TableName);
  S := ''; Names := '|ID|';
  Rs := Db.Query('SELECT Name, FType, Size FROM StdField WHERE EntityId = ' + IntToStr(Id) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    Names := Names + UpperCase(Rs['Name']) + '|';
    If Pos('|' + UpperCase(Rs['Name']) + '|', Cols) = 0 Then
      S := S + '+ nouvelle colonne ' + Rs['Name'] + ' (' + Rs['FType'] + ', ' + SqlType(Rs['FType'], Rs['Size']) + ')' + Chr(10);
    Rs.Next;
  End;
  Rs.Close;
  If E.TableName = '' Then
  Begin
    If S <> '' Then S := 'Création de la table :' + Chr(10) + S;
    PublishPreview := S;
    Exit;
  End;
  { colonnes de la table qui n'ont plus de champ : leurs donnees partent }
  C := Copy(Cols, 2, 2000);
  While C <> '' Do
  Begin
    P := Pos('|', C);
    If P = 0 Then C := ''
    Else
    Begin
      If Pos('|' + Copy(C, 1, P - 1) + '|', Names) = 0 Then
      Begin
        N := DbCount(E.TableName, Copy(C, 1, P - 1) + ' <> ''''');
        Lost := Lost + N;
        S := S + '- colonne retirée ' + Copy(C, 1, P - 1) + ' (' + IntToStr(N) + ' valeurs non vides perdues)' + Chr(10);
      End;
      C := Copy(C, P + 1, 2000);
    End;
  End;
  If S <> '' Then S := S + IntToStr(DbCount(E.TableName, '')) + ' enregistrements seront recopiés dans la version ' +
                       IntToStr(E.Version + 1) + '.' + Chr(10);
  PublishPreview := S;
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
  If TableColumns('StdCommand') <> '|' Then Db.Execute('DELETE FROM StdCommand WHERE EntityName = ' + SqlS(E.Name));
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
  Else If Op = 'LIKE' Then CondTrue := Pos(UpperCase(B), UpperCase(A)) > 0
  Else CondTrue := False;
End;

Function CondCheck(Op, A, B : String) : Boolean;
Begin
  CondCheck := CondTrue(Op, A, B);
End;

Function WorkflowApply(Var E : TEntity; RecId, WfId : Integer; Ev : String) : Boolean;
Var Rs, R : RecordSet; Cur, Ft, Sz, Ch, Lit, Vl : String; Fire, Ok : Boolean;
Begin
  WorkflowApply := False;
  If E.TableName = '' Then Exit;
  Rs := Db.Query('SELECT * FROM StdWorkflow WHERE Id = ' + IntToStr(WfId) + ' AND EntityId = ' + IntToStr(E.Id) + ' AND Active = 1');
  If Rs.Eof Then Exit;
  If (Ev <> '') And (Rs['OnEvent'] <> Ev) And (Rs['OnEvent'] <> 'Toujours') Then Exit;
  Fire := True;
  If Rs['CondField'] <> '' Then
  Begin
    R := Db.Query('SELECT ' + Rs['CondField'] + ' FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(RecId));
    If R.Eof Then Cur := '' Else Cur := R[0];
    R.Close;
    Fire := CondTrue(Rs['CondOp'], Cur, Rs['CondValue']);
  End;
  If Not Fire Then Exit;
  If Rs['Action'] = 'Définir champ' Then
  Begin
    R := Db.Query('SELECT FType, Size, Choices FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' +
                  SqlS(Rs['ActField']));
    If Not R.Eof Then
    Begin
      Vl := Rs['ActValue'];
      If Vl = '{aujourdhui}' Then Vl := TodayIso
      Else If Vl = '{maintenant}' Then Vl := Copy(NowIso, 1, 16)
      Else If Vl = '{vide}' Then Vl := '';
      Lit := ConvValue(R['FType'], R['Size'], R['Choices'], Vl, Ok);
      Db.Execute('UPDATE ' + E.TableName + ' SET ' + Rs['ActField'] + ' = ' + Lit + ' WHERE Id = ' + IntToStr(RecId));
    End;
    R.Close;
  End
  Else If Rs['Action'] = 'Créer tâche' Then
    Db.Execute('INSERT INTO CrmActivity (Kind, Subject, RegEntity, RegId, DueDate, Done, OwnerId, Notes, Created) VALUES (' +
               '''Tâche'', ' + SqlS(Clip(Rs['ActValue'], 100)) + ', ' + SqlS(E.Name) + ', ' + IntToStr(RecId) + ', ' +
               SqlS(AddDaysIso(TodayIso, 1)) + ', 0, ' + IntToStr(DbUserId) + ', ' +
               SqlS('Flux de travail : ' + Rs['Name']) + ', ' + SqlS(NowIso) + ')');
  Audit(E.Name, RecId, 'Flux de travail', Rs['Name'] + ' : ' + Rs['Action']);
  Db.Execute('UPDATE StdWorkflow SET Runs = Runs + 1 WHERE Id = ' + IntToStr(WfId));
  Rs.Close;
  WorkflowApply := True;
End;

Procedure RunWorkflows(Var E : TEntity; RecId : Integer; Ev : String);
Var Rs : RecordSet; Ids : String; P : Integer; Done : Boolean;
Begin
  If E.TableName = '' Then Exit;
  { liste d'abord : un flux peut en declencher d'autres requetes }
  Ids := '';
  Rs := Db.Query('SELECT Id FROM StdWorkflow WHERE EntityId = ' + IntToStr(E.Id) + ' AND Active = 1');
  While Not Rs.Eof Do
  Begin
    Ids := Ids + IntToStr(Rs[0]) + ',';
    Rs.Next;
  End;
  Rs.Close;
  While Ids <> '' Do
  Begin
    P := Pos(',', Ids);
    Done := WorkflowApply(E, RecId, StrToIntDef(Copy(Ids, 1, P - 1), 0), Ev);
    Ids := Copy(Ids, P + 1, 500);
  End;
End;

Function ShowValue(FType, LookupEntity, V : String) : String;
Var E : TEntity; S : String;
Begin
  If FType = 'Montant' Then ShowValue := Money(NumOf(V))
  Else If FType = 'Décimal' Then ShowValue := FormatNumber(NumOf(V), 2)
  Else If FType = 'Date' Then ShowValue := DateFr(V)
  Else If (FType = 'Courriel') And (V <> '') Then ShowValue := '<a href="mailto:' + H(V) + '">' + H(V) + '</a>'
  Else If (FType = 'Adresse Web') And (V <> '') Then
    ShowValue := '<a href="' + H(IfS(Pos('://', V) > 0, V, 'http://' + V)) + '">' + H(V) + '</a>'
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

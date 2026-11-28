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

Uses UpCore, UpDb, UpFormul;

Const
  { types des champs ; Taille : caracteres (textes) ou decimales (Decimal) }
  FieldTypes = 'Texte|Texte long|Nombre|Décimal|Montant|Date|Date heure|Oui/Non|Choix|Recherche|Courriel|' +
               'Téléphone|Adresse Web|Numéro auto|Calculé|Cumul';
  { Calculé : Choices = formule, LookupEntity = type du resultat, Size =
    decimales (ou caracteres) ; Cumul : Choices = 'SOMME|Enfant|Liaison|Valeur' }
  FormulaTypes = 'Texte|Nombre|Décimal|Montant|Date|Oui/Non';
  RollupFuncs = 'SOMME|COMPTE|MIN|MAX|MOYENNE';
  { entites standard : nom=libelle }
  SysEntities = 'Account=Comptes|Contact=Contacts|Lead=Pistes|Opportunity=Opportunités|Product=Produits|' +
                'Order=Commandes|Invoice=Factures';

Type
  TEntity = Record
    Id : Integer;
    Name, TableName, FileName, Label_, PluralLabel, AppName : String;
    Version, Published : Integer;
  End;

Function EntityLoad(Id : Integer; Var E : TEntity) : Boolean;
{ table d'une entite standard ('' si ce n'en est pas une) }
Function SysTable(Ent : String) : String;
{ module des privileges d'une entite standard (CRM, SALES, FINANCE) }
Function SysModule(Ent : String) : String;
{ adresse de la fiche d'un enregistrement (entite standard ou du Studio) }
Function RecordUrl(Ent : String; Id : Integer) : String;
{ table d'une entite (standard ou du Studio ; '' si inconnue) }
Function EntityTable(Ent : String) : String;
{ libelle d'une entite (standard ou du Studio) }
Function EntityLabel(Ent : String) : String;
{ entite standard ou du Studio : '' si inconnue }
Function EntityKnown(Ent : String) : Boolean;
{ colonne du titre d'un enregistrement ('' : #Id) }
Function EntityTitleCol(Ent : String) : String;
{ titre d'un enregistrement d'une entite standard ou du Studio }
Function EntityTitle(Ent : String; Id : Integer) : String;
{ liste de choix des enregistrements : SELECT Id, titre ... (200 au plus) }
Function EntityPickSql(Ent : String) : String;
{ champs ajoutes a une entite standard : entite du Studio liee (son champ
  RefId porte l'identifiant de l'enregistrement standard) }
Function ExtEntityOf(SysEnt : String) : String;
{ entite standard d'une entite d'extension ('' sinon) }
Function ExtSysOf(EntName : String) : String;
{ cree au besoin l'entite d'extension d'une entite standard }
Function ExtEnsure(SysEnt : String; Var E : TEntity; Var Err : String) : Boolean;
{ colonne qui identifie l'enregistrement parent d'une entite : RefId pour
  une extension, Id sinon }
Function EntityKeyCol(Var E : TEntity) : String;
Function EntityByName(Name : String; Var E : TEntity) : Boolean;
{ nom logique valide : lettres, chiffres, souligne ; commence par une lettre }
Function ValidIdent(S : String) : Boolean;
Function EntityCreate(Var E : TEntity; Var Err : String) : Boolean;
Function FieldAdd(EntityId : Integer; Name, Lbl, FType : String; Size, Req : Integer; Choices, Lookup, Section : String;
                  InList : Integer; Var Err : String) : Boolean;
{ type SQL d'un champ du Studio }
Function SqlType(FType : String; Size : Integer) : String;
{ type des valeurs d'un champ : Calculé -> type du resultat, Cumul -> Décimal }
Function FieldStoredType(FType, Lookup : String) : String;
Function SqlTypeF(FType : String; Size : Integer; Lookup : String) : String;
{ champ calcule par UniPascal (Calculé, Cumul) : jamais saisi }
Function FieldComputed(FType : String) : Boolean;
{ formule (Calculé) ou cumul verifie pour un champ de l'entite (FieldId : le
  champ lui-meme, 0 s'il est nouveau) }
Function FieldDefCheck(EntityId, FieldId : Integer; FType : String; Size : Integer; Choices, Lookup : String;
                       Var Err : String) : Boolean;
{ cumul : SOMME|Enfant|Liaison|Valeur -> parties }
Procedure RollupSplit(Spec : String; Var Func, Child, Link, Value : String);
{ recalcule les champs Calculé et Cumul d'un enregistrement (ou de tous) }
Procedure FormulaRecalc(Var E : TEntity; RecId : Integer);
Procedure FormulaRecalcAll(Var E : TEntity);
Function EntityHasComputed(EntityId : Integer) : Boolean;
{ cumuls : RollupMark note les parents de l'enregistrement enfant (avant et
  apres une modification), RollupFlush les recalcule }
Procedure RollupMark(ChildName : String; ChildId : Integer);
Procedure RollupFlush;
{ champ cite par une formule ou un cumul (libelle du champ qui l'utilise) }
Function FieldUsedBy(EntityName, Name : String) : String;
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

Var
  { cumuls a recalculer : '|entite:parent|' }
  RollPend : String;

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

Function SysTable(Ent : String) : String;
Begin
  If Ent = 'Account' Then SysTable := 'CrmAccount'
  Else If Ent = 'Contact' Then SysTable := 'CrmContact'
  Else If Ent = 'Lead' Then SysTable := 'CrmLead'
  Else If Ent = 'Opportunity' Then SysTable := 'CrmOpportunity'
  Else If Ent = 'Product' Then SysTable := 'SalProduct'
  Else If Ent = 'Order' Then SysTable := 'SalOrder'
  Else If Ent = 'Invoice' Then SysTable := 'FinInvoice'
  Else SysTable := '';
End;

Function SysModule(Ent : String) : String;
Begin
  If (Ent = 'Product') Or (Ent = 'Order') Then SysModule := 'SALES'
  Else If Ent = 'Invoice' Then SysModule := 'FINANCE'
  Else SysModule := 'CRM';
End;

Function RecordUrl(Ent : String; Id : Integer) : String;
Var U : String;
Begin
  If Ent = 'Account' Then U := '/CRM/ACCOUNT.PSP?id='
  Else If Ent = 'Contact' Then U := '/CRM/CONTACT.PSP?id='
  Else If Ent = 'Lead' Then U := '/CRM/LEAD.PSP?id='
  Else If Ent = 'Opportunity' Then U := '/CRM/OPP.PSP?id='
  Else If Ent = 'Product' Then U := '/SALES/PRODUCT.PSP?id='
  Else If Ent = 'Order' Then U := '/SALES/ORDER.PSP?id='
  Else If Ent = 'Invoice' Then U := '/FINANCE/INVOICE.PSP?id='
  Else U := '/STUDIO/ENTITIES/RECORD.PSP?e=' + Ent + '&id=';
  RecordUrl := U + IntToStr(Id);
End;

Function EntityTable(Ent : String) : String;
Var E : TEntity; T : String;
Begin
  T := SysTable(Ent);
  If T = '' Then
    If EntityByName(Ent, E) Then T := E.TableName;
  EntityTable := T;
End;

Function EntityLabel(Ent : String) : String;
Var P : Integer; E : TEntity; L : String;
Begin
  L := Ent;
  P := Pos('|' + Ent + '=', '|' + SysEntities);
  If P > 0 Then
  Begin
    L := Copy(SysEntities, P + Length(Ent) + 1, 40);
    P := Pos('|', L);
    If P > 0 Then L := Copy(L, 1, P - 1);
  End
  Else If EntityByName(Ent, E) Then L := E.PluralLabel;
  EntityLabel := L;
End;

Function EntityKnown(Ent : String) : Boolean;
Begin
  EntityKnown := (Ent <> '') And ((SysTable(Ent) <> '') Or (DbCount('StdEntity', 'Name = ' + SqlS(Ent)) > 0));
End;

Function EntityTitleCol(Ent : String) : String;
Var E : TEntity; F : String;
Begin
  If (Ent = 'Account') Or (Ent = 'Opportunity') Or (Ent = 'Product') Then F := 'Name'
  Else If Ent = 'Contact' Then F := 'LastName'
  Else If Ent = 'Lead' Then F := 'Subject'
  Else If Ent = 'Order' Then F := 'OrderNo'
  Else If Ent = 'Invoice' Then F := 'InvoiceNo'
  Else If Ent = 'User' Then F := 'FullName'
  Else
  Begin
    F := '';
    If EntityByName(Ent, E) And (E.TableName <> '') Then
    Begin
      F := DbScalar('SELECT Name FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND (FType = ''Texte'' OR FType = ''Numéro auto'') ' +
                    'ORDER BY FormOrder');
      If (F <> '') And (Pos('|' + UpperCase(F) + '|', TableColumns(E.TableName)) = 0) Then F := '';
    End;
  End;
  EntityTitleCol := F;
End;

Function EntityTitle(Ent : String; Id : Integer) : String;
Var T, F, S : String;
Begin
  If Ent = 'User' Then T := 'SecUser' Else T := EntityTable(Ent);
  F := EntityTitleCol(Ent);
  S := '';
  If (T <> '') And (F <> '') Then S := DbScalar('SELECT ' + F + ' FROM ' + T + ' WHERE Id = ' + IntToStr(Id));
  If (Ent = 'Contact') And (S <> '') Then S := Trim(DbScalar('SELECT FirstName FROM CrmContact WHERE Id = ' + IntToStr(Id)) + ' ' + S);
  If S = '' Then S := '#' + IntToStr(Id);
  EntityTitle := S;
End;

Function EntityPickSql(Ent : String) : String;
Var T, F : String;
Begin
  If Ent = 'User' Then T := 'SecUser' Else T := EntityTable(Ent);
  F := EntityTitleCol(Ent);
  If T = '' Then EntityPickSql := ''
  Else If F = '' Then EntityPickSql := 'SELECT Id, Id FROM ' + T + ' ORDER BY Id LIMIT 200'
  Else EntityPickSql := 'SELECT Id, ' + F + ' FROM ' + T + ' ORDER BY ' + F + ' LIMIT 200';
End;

Function ExtEntityOf(SysEnt : String) : String;
Begin
  ExtEntityOf := DbScalar('SELECT EntityName FROM StdExt WHERE SysEntity = ' + SqlS(SysEnt));
End;

Function ExtSysOf(EntName : String) : String;
Begin
  ExtSysOf := DbScalar('SELECT SysEntity FROM StdExt WHERE EntityName = ' + SqlS(EntName));
End;

Function EntityKeyCol(Var E : TEntity) : String;
Begin
  If ExtSysOf(E.Name) <> '' Then EntityKeyCol := 'RefId' Else EntityKeyCol := 'Id';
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
  If (FieldStoredType(FType, Lookup) = 'Décimal') Or (FieldStoredType(FType, Lookup) = 'Montant') Then
  Begin
    If (Size < 0) Or (Size > 6) Then Size := 2;
  End
  Else If (Size <= 0) Or (Size > 250) Then Size := 60;
  If Not FieldDefCheck(EntityId, 0, FType, Size, Choices, Lookup, Err) Then Exit;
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

Function ExtEnsure(SysEnt : String; Var E : TEntity; Var Err : String) : Boolean;
Var Nm : String;
Begin
  ExtEnsure := False;
  Err := '';
  If SysTable(SysEnt) = '' Then
  Begin
    Err := 'Entité standard inconnue.';
    Exit;
  End;
  Nm := ExtEntityOf(SysEnt);
  If Nm <> '' Then
  Begin
    ExtEnsure := EntityByName(Nm, E);
    Exit;
  End;
  E.Name := 'Ext' + SysEnt; E.Label_ := EntityLabel(SysEnt) + ' (champs ajoutés)'; E.PluralLabel := E.Label_; E.AppName := '';
  If DbCount('StdEntity', 'Name = ' + SqlS(E.Name)) > 0 Then E.Name := 'Ext' + SysEnt + '2';
  If Not EntityCreate(E, Err) Then Exit;
  If Not EntityByName(E.Name, E) Then Exit;
  If Not FieldAdd(E.Id, 'RefId', 'Enregistrement standard', 'Nombre', 0, 0, '', '', '', 0, Err) Then Exit;
  Db.Execute('INSERT INTO StdExt (SysEntity, EntityName) VALUES (' + SqlS(SysEnt) + ', ' + SqlS(E.Name) + ')');
  Audit('StdExt', E.Id, 'Création', SysEnt + ' -> ' + E.Name);
  ExtEnsure := True;
End;

Function FieldStoredType(FType, Lookup : String) : String;
Begin
  If FType = 'Calculé' Then
  Begin
    If Pos('|' + Lookup + '|', '|' + FormulaTypes + '|') > 0 Then FieldStoredType := Lookup Else FieldStoredType := 'Texte';
  End
  Else If FType = 'Cumul' Then FieldStoredType := 'Décimal'
  Else FieldStoredType := FType;
End;

Function FieldComputed(FType : String) : Boolean;
Begin
  FieldComputed := (FType = 'Calculé') Or (FType = 'Cumul');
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

Function SqlTypeF(FType : String; Size : Integer; Lookup : String) : String;
Begin
  SqlTypeF := SqlType(FieldStoredType(FType, Lookup), Size);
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
    FNames, FTypes, FChoices, FLooks : Array[1..60] Of String;
    FSizes : Array[1..60] Of Integer;
    Comp : Boolean;
Begin
  EntityPublishEx := False;
  Err := ''; Report := '';
  If Not EntityLoad(Id, E) Then
  Begin
    Err := 'Entité introuvable.';
    Exit;
  End;
  Cols := ''; N := 0;
  Comp := False;
  Rs := Db.Query('SELECT Name, FType, Size, Choices, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(Id) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    If N < 60 Then
    Begin
      N := N + 1;
      FNames[N] := Rs['Name']; FTypes[N] := Rs['FType']; FSizes[N] := Rs['Size']; FChoices[N] := Rs['Choices'];
      FLooks[N] := Rs['LookupEntity'];
      If FieldComputed(FTypes[N]) Then Comp := True;
      Cols := Cols + ', ' + Rs['Name'] + ' ' + SqlTypeF(Rs['FType'], Rs['Size'], Rs['LookupEntity']);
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
        If FieldComputed(FTypes[K]) Then
        Begin
          { recalcule apres la recopie }
        End
        Else If Pos('|' + UpperCase(Src) + '|', OldCols) > 0 Then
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
  If Comp Then
  Begin
    { champs Calculé et Cumul : valeurs recalculees sur la nouvelle table }
    If EntityLoad(Id, E) Then FormulaRecalcAll(E);
    Report := Report + ', champs calculés recalculés';
  End;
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
  { champ calcule : ses valeurs sont recalculees, rien n'est perdu }
  If FieldComputed(NewType) Then Exit;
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

{ elements Champ (et conditions) des formulaires concus d'une entite }
Procedure RenFormItems(Ent, Old, New : String);
Var Rs : RecordSet;
Begin
  Rs := Db.Query('SELECT Id FROM StdFormDef WHERE EntityName = ' + SqlS(Ent));
  While Not Rs.Eof Do
  Begin
    If New = '' Then
    Begin
      Db.Execute('DELETE FROM StdFormItem WHERE FormId = ' + IntToStr(Rs['Id']) + ' AND Kind = ''Champ'' AND Name = ' + SqlS(Old));
      Db.Execute('UPDATE StdFormItem SET CondField = '''', CondKind = '''' WHERE FormId = ' + IntToStr(Rs['Id']) + ' AND CondField = ' +
                 SqlS(Old));
    End
    Else
    Begin
      Db.Execute('UPDATE StdFormItem SET Name = ' + SqlS(New) + ' WHERE FormId = ' + IntToStr(Rs['Id']) + ' AND Kind = ''Champ'' AND Name = ' +
                 SqlS(Old));
      Db.Execute('UPDATE StdFormItem SET CondField = ' + SqlS(New) + ' WHERE FormId = ' + IntToStr(Rs['Id']) + ' AND CondField = ' +
                 SqlS(Old));
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

{ cumul qui cite un champ renomme de son entite enfant }
Procedure RenCumul(FId : Integer; Spec, Child, Old, New : String);
Var F, C, L, V : String;
Begin
  RollupSplit(Spec, F, C, L, V);
  If C <> Child Then Exit;
  If UpperCase(L) = UpperCase(Old) Then L := New;
  If UpperCase(V) = UpperCase(Old) Then V := New;
  Db.Execute('UPDATE StdField SET Choices = ' + SqlS(F + '|' + C + '|' + L + '|' + V) + ' WHERE Id = ' + IntToStr(FId));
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
  { formules de l'entite et cumuls d'autres entites qui citent ce champ }
  If New <> '' Then
  Begin
    Rs := Db.Query('SELECT Id, Choices FROM StdField WHERE EntityId = ' + IntToStr(EntityId) + ' AND FType = ''Calculé''');
    While Not Rs.Eof Do
    Begin
      If FormulaUses(Rs['Choices'], Old) Then
        Db.Execute('UPDATE StdField SET Choices = ' + SqlS(FormulaRename(Rs['Choices'], Old, New)) + ' WHERE Id = ' + IntToStr(Rs['Id']));
      Rs.Next;
    End;
    Rs.Close;
    Rs := Db.Query('SELECT Id, Choices FROM StdField WHERE FType = ''Cumul''');
    While Not Rs.Eof Do
    Begin
      RenCumul(Rs['Id'], Rs['Choices'], E.Name, Old, New);
      Rs.Next;
    End;
    Rs.Close;
  End;
  { relations 1:N (champ de liaison de l'enfant) et elements des formulaires }
  If New = '' Then Db.Execute('DELETE FROM StdRel WHERE ChildEntity = ' + SqlS(E.Name) + ' AND Kind = ''1:N'' AND FieldName = ' + SqlS(Old))
  Else Db.Execute('UPDATE StdRel SET FieldName = ' + SqlS(New) + ' WHERE ChildEntity = ' + SqlS(E.Name) + ' AND FieldName = ' + SqlS(Old));
  RenFormItems(E.Name, Old, New);
  If ExtSysOf(E.Name) <> '' Then RenFormItems(ExtSysOf(E.Name), Old, New);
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
  If (FieldStoredType(FType, Lookup) = 'Décimal') Or (FieldStoredType(FType, Lookup) = 'Montant') Then
  Begin
    If (Size < 0) Or (Size > 6) Then Size := 2;
  End
  Else If (Size <= 0) Or (Size > 250) Then Size := 60;
  If Lbl = '' Then Lbl := Name;
  If (FType <> 'Recherche') And (FType <> 'Calculé') Then Lookup := '';
  If Not ValidIdent(Name) Then Err := 'Nom de champ invalide.'
  Else If UpperCase(Name) = 'ID' Then Err := 'Le champ Id est réservé.'
  Else If Pos('|' + FType + '|', '|' + FieldTypes + '|') = 0 Then Err := 'Type inconnu.'
  Else If (UpperCase(Name) <> UpperCase(OldName)) And
          (DbCount('StdField', 'EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(Name)) > 0) Then
    Err := 'Un autre champ porte déjà ce nom.'
  Else If (FType = 'Choix') And (Choices = '') Then Err := 'Indiquez les choix (A|B|C).'
  Else If (FType = 'Recherche') And (DbCount('StdEntity', 'Name = ' + SqlS(Lookup)) = 0) And
          (Pos('|' + Lookup + '|', '|Account|Contact|Product|User|') = 0) Then
    Err := 'Entité de recherche inconnue : ' + Lookup
  Else If (UpperCase(OldName) = 'REFID') And (ExtSysOf(E.Name) <> '') And
          ((UpperCase(Name) <> 'REFID') Or (FType <> 'Nombre')) Then
    Err := 'Le champ RefId relie l''extension à l''entité standard : il ne peut pas changer.'
  Else If Not FieldDefCheck(E.Id, FieldId, FType, Size, Choices, Lookup, Err) Then ;
  If Err <> '' Then Exit;
  Pub := (E.TableName <> '') And (Pos('|' + UpperCase(OldName) + '|', TableColumns(E.TableName)) > 0);
  Struct := (Name <> OldName) Or (FType <> OldType) Or (SqlTypeF(FType, Size, Lookup) <> SqlTypeF(OldType, OldSize, OldLookup)) Or
            ((Lookup <> OldLookup) And (FType = 'Recherche'));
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
  Else If Pub And FieldComputed(FType) And (Choices <> OldChoices) Then
  Begin
    { nouvelle formule (ou nouveau cumul) : tous les enregistrements suivent }
    FormulaRecalcAll(E);
    Report := 'valeurs recalculées';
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
  Err := FieldUsedBy(DbScalar('SELECT Name FROM StdEntity WHERE Id = ' + IntToStr(Ent)), Nm);
  If Err <> '' Then
  Begin
    Err := 'Ce champ sert à ' + Err + ' : modifiez-le d''abord.';
    Exit;
  End;
  If (UpperCase(Nm) = 'REFID') And (ExtSysOf(DbScalar('SELECT Name FROM StdEntity WHERE Id = ' + IntToStr(Ent))) <> '') Then
  Begin
    Err := 'Le champ RefId relie l''extension à l''entité standard.';
    Exit;
  End;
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
  Rs := Db.Query('SELECT Name, FType, Size, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(Id) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    Names := Names + UpperCase(Rs['Name']) + '|';
    If Pos('|' + UpperCase(Rs['Name']) + '|', Cols) = 0 Then
      S := S + '+ nouvelle colonne ' + Rs['Name'] + ' (' + Rs['FType'] + ', ' + SqlTypeF(Rs['FType'], Rs['Size'], Rs['LookupEntity']) +
           ')' + Chr(10);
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
Var E : TEntity; Rs : RecordSet;
Begin
  EntityDelete := False;
  Err := '';
  If Not EntityLoad(Id, E) Then
  Begin
    Err := 'Entité introuvable.';
    Exit;
  End;
  If DbCount('StdField', 'LookupEntity = ' + SqlS(E.Name) + ' AND FType = ''Recherche''') > 0 Then
  Begin
    Err := 'Une autre entité fait référence à celle-ci (champ de recherche).';
    Exit;
  End;
  If DbCount('StdField', 'FType = ''Cumul'' AND Choices LIKE ' + SqlS('%|' + E.Name + '|%')) > 0 Then
  Begin
    Err := 'Un champ Cumul d''une autre entité additionne celle-ci.';
    Exit;
  End;
  If DbCount('StdRel', 'Kind = ''N:N'' AND (ParentEntity = ' + SqlS(E.Name) + ' OR ChildEntity = ' + SqlS(E.Name) + ')') > 0 Then
  Begin
    Err := 'Une relation N:N relie cette entité : supprimez-la d''abord (Studio > Relations).';
    Exit;
  End;
  If E.TableName <> '' Then Db.Execute('DROP TABLE ' + E.TableName);
  Db.Execute('DELETE FROM StdRel WHERE ParentEntity = ' + SqlS(E.Name) + ' OR ChildEntity = ' + SqlS(E.Name));
  Rs := Db.Query('SELECT Id FROM StdFormDef WHERE EntityName = ' + SqlS(E.Name));
  While Not Rs.Eof Do
  Begin
    Db.Execute('DELETE FROM StdFormItem WHERE FormId = ' + IntToStr(Rs['Id']));
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('DELETE FROM StdFormDef WHERE EntityName = ' + SqlS(E.Name));
  Db.Execute('DELETE FROM StdExt WHERE EntityName = ' + SqlS(E.Name));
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
      { lance a la main (commande) : les formules suivent ; a l'enregistrement,
        RecordSave recalcule apres les flux de travail }
      If Ev = '' Then FormulaRecalc(E, RecId);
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
  If FType = 'Calculé' Then ShowValue := ShowValue(FieldStoredType(FType, LookupEntity), '', V)
  Else If FType = 'Cumul' Then ShowValue := FormatNumber(NumOf(V), 2)
  Else If FType = 'Montant' Then ShowValue := Money(NumOf(V))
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
Var Rs, R : RecordSet; E : TEntity; N : Integer; Cols, C, K : String; P : Integer;
Begin
  Rs := Db.Query('SELECT * FROM StdComponent WHERE Active = 1 ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If Rs['Kind'] = 'Ressource' Then
    Begin
      { ressource Web : page HTML inseree, image, feuille de style ou script }
      If DbCount('StdResource', 'Name = ' + SqlS(Rs['EntityName'])) > 0 Then
      Begin
        WriteLn('<h2>' + H(Rs['Name']) + '</h2>');
        K := DbScalar('SELECT Kind FROM StdResource WHERE Name = ' + SqlS(Rs['EntityName']));
        If K = 'Page HTML' Then WriteLn('<div class="res">' + ReadTextFile(EnvResDir(CurEnv) + Rs['EntityName']) + '</div>')
        Else If K = 'Image' Then WriteLn('<p><img src="' + EnvResDir(CurEnv) + Rs['EntityName'] + '" alt="' + H(Rs['Name']) + '"></p>')
        Else If K = 'Feuille de style' Then WriteLn('<link rel="stylesheet" href="' + EnvResDir(CurEnv) + Rs['EntityName'] + '">')
        Else If K = 'Script' Then WriteLn('<script src="' + EnvResDir(CurEnv) + Rs['EntityName'] + '"></script>')
        Else WriteLn('<pre class="res">' + H(ReadTextFile(EnvResDir(CurEnv) + Rs['EntityName'])) + '</pre>');
      End;
    End
    Else If EntityByName(Rs['EntityName'], E) And (E.TableName <> '') Then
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

{ --- champs calcules (Calculé) et cumuls (Cumul) --- }

Procedure RollupSplit(Spec : String; Var Func, Child, Link, Value : String);
Var P : Integer;
Begin
  Spec := Spec + '|||';
  P := Pos('|', Spec); Func := UpperCase(Trim(Copy(Spec, 1, P - 1))); Spec := Copy(Spec, P + 1, 500);
  P := Pos('|', Spec); Child := Trim(Copy(Spec, 1, P - 1)); Spec := Copy(Spec, P + 1, 500);
  P := Pos('|', Spec); Link := Trim(Copy(Spec, 1, P - 1)); Spec := Copy(Spec, P + 1, 500);
  P := Pos('|', Spec); Value := Trim(Copy(Spec, 1, P - 1));
End;

{ le champ (ou la colonne d'une table standard) existe-t-il ? Num : numerique }
Function ChildField(Child, Name : String; Var Num : Boolean) : Boolean;
Var E : TEntity; Rs : RecordSet; Ok : Boolean;
Begin
  Ok := False; Num := False;
  If Name = '' Then
  Begin
    ChildField := False;
    Exit;
  End;
  If SysTable(Child) <> '' Then
  Begin
    Ok := Pos('|' + UpperCase(Name) + '|', TableColumns(SysTable(Child))) > 0;
    If Ok Then Num := ColumnNumeric(SysTable(Child), Name);
  End
  Else If EntityByName(Child, E) Then
  Begin
    Rs := Db.Query('SELECT FType, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' + SqlS(Name));
    If Not Rs.Eof Then
    Begin
      Ok := True;
      Num := FieldTypeNum(FieldStoredType(Rs['FType'], Rs['LookupEntity']));
    End;
    Rs.Close;
  End;
  ChildField := Ok;
End;

Function FieldDefCheck(EntityId, FieldId : Integer; FType : String; Size : Integer; Choices, Lookup : String;
                       Var Err : String) : Boolean;
Var Rs : RecordSet; E2 : String; F, C, L, V : String; Num : Boolean;
Begin
  Err := '';
  If FType = 'Calculé' Then
  Begin
    If Pos('|' + Lookup + '|', '|' + FormulaTypes + '|') = 0 Then Err := 'Choisissez le type du résultat de la formule.'
    Else If Trim(Choices) = '' Then Err := 'Écrivez la formule (exemple : Prix * Quantite).'
    Else
    Begin
      { les autres champs de l'entite, sans valeurs : noms et types seulement }
      FxClear;
      Rs := Db.Query('SELECT Id, Name, FType, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(EntityId));
      While Not Rs.Eof Do
      Begin
        If Rs['Id'] <> FieldId Then FxSet(Rs['Name'], '', FieldTypeNum(FieldStoredType(Rs['FType'], Rs['LookupEntity'])));
        Rs.Next;
      End;
      Rs.Close;
      If Not FormulaCheck(Choices, E2) Then Err := 'Formule : ' + E2 + '.';
    End;
  End
  Else If FType = 'Cumul' Then
  Begin
    RollupSplit(Choices, F, C, L, V);
    If Pos('|' + F + '|', '|' + RollupFuncs + '|') = 0 Then Err := 'Cumul : choisissez la fonction (' + RollupFuncs + ').'
    Else If Not EntityKnown(C) Then Err := 'Cumul : entité enfant inconnue : ' + C + '.'
    Else If Not ChildField(C, L, Num) Then Err := 'Cumul : champ de liaison inconnu dans ' + C + ' : ' + L + '.'
    Else If (F <> 'COMPTE') And Not ChildField(C, V, Num) Then Err := 'Cumul : champ à cumuler inconnu dans ' + C + ' : ' + V + '.'
    Else If (F <> 'COMPTE') And Not Num Then Err := 'Cumul : le champ ' + V + ' n''est pas numérique.';
  End;
  FieldDefCheck := Err = '';
End;

Function EntityHasComputed(EntityId : Integer) : Boolean;
Begin
  EntityHasComputed := DbCount('StdField', 'EntityId = ' + IntToStr(EntityId) + ' AND (FType = ''Calculé'' OR FType = ''Cumul'')') > 0;
End;

{ valeur d'un cumul pour le parent Key }
Function RollupValue(Spec, Key : String) : Double;
Var F, C, L, V, T, Fn, S : String;
Begin
  RollupValue := 0;
  RollupSplit(Spec, F, C, L, V);
  T := EntityTable(C);
  If (T = '') Or (Key = '') Or (Key = '0') Then Exit;
  If Pos('|' + UpperCase(L) + '|', TableColumns(T)) = 0 Then Exit;
  If F = 'COMPTE' Then
  Begin
    RollupValue := DbCount(T, L + ' = ' + Key);
    Exit;
  End;
  If Pos('|' + UpperCase(V) + '|', TableColumns(T)) = 0 Then Exit;
  If F = 'SOMME' Then Fn := 'SUM' Else If F = 'MOYENNE' Then Fn := 'AVG' Else Fn := F;
  S := DbScalar('SELECT ' + Fn + '(' + V + ') FROM ' + T + ' WHERE ' + L + ' = ' + Key);
  RollupValue := NumOf(S);
End;

Procedure FormulaRecalc(Var E : TEntity; RecId : Integer);
Var Rs, F : RecordSet; Cols, Sets, V, Lit, Key, Err, St : String; K, N : Integer; R : TFxVal; Ok, Chg : Boolean;
    Names, Types, Exprs, Looks, Olds : Array[1..60] Of String;
    Sizes : Array[1..60] Of Integer;
Begin
  If E.TableName = '' Then Exit;
  { rien a calculer : une seule requete }
  If Not EntityHasComputed(E.Id) Then Exit;
  Cols := TableColumns(E.TableName);
  Rs := Db.Query('SELECT * FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(RecId));
  If Rs.Eof Then
  Begin
    Rs.Close;
    Exit;
  End;
  FxClear; N := 0;
  F := Db.Query('SELECT Name, FType, Size, Choices, LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' ORDER BY FormOrder');
  While Not F.Eof Do
  Begin
    If Pos('|' + UpperCase(F['Name']) + '|', Cols) > 0 Then
    Begin
      FxSet(F['Name'], Rs[F['Name']], FieldTypeNum(FieldStoredType(F['FType'], F['LookupEntity'])));
      If FieldComputed(F['FType']) And (N < 60) Then
      Begin
        N := N + 1;
        Names[N] := F['Name']; Types[N] := F['FType']; Exprs[N] := F['Choices']; Looks[N] := F['LookupEntity'];
        Sizes[N] := F['Size']; Olds[N] := Rs[F['Name']];
      End;
    End;
    F.Next;
  End;
  F.Close;
  If EntityKeyCol(E) = 'RefId' Then Key := IntToStr(Round(NumOf(Rs['RefId']))) Else Key := IntToStr(RecId);
  Rs.Close;
  Sets := '';
  For K := 1 To N Do
  Begin
    St := FieldStoredType(Types[K], Looks[K]);
    If Types[K] = 'Calculé' Then
    Begin
      If FormulaEval(Exprs[K], R, Err) Then
      Begin
        If St = 'Oui/Non' Then V := IfS(FxTrue(R), '1', '0')
        Else If St = 'Nombre' Then V := FxText(R, 0)
        Else If St = 'Montant' Then V := FxText(R, 2)
        Else If St = 'Décimal' Then V := FxText(R, Sizes[K])
        Else V := FxText(R, -1);
      End
      Else V := '';
      Lit := ConvValue(St, Sizes[K], '', V, Ok);
      If Not Ok Then Lit := ConvValue(St, Sizes[K], '', '', Ok);
    End
    Else
    Begin
      V := SqlN(RoundD(RollupValue(Exprs[K], Key), Sizes[K]));
      Lit := V;
    End;
    { la valeur sert aux formules suivantes }
    If Copy(Lit, 1, 1) = '''' Then FxPut(Names[K], StrReplace(Copy(Lit, 2, Length(Lit) - 2), '''''', '''')) Else FxPut(Names[K], Lit);
    If FieldTypeNum(St) Then Chg := NumOf(Lit) <> NumOf(Olds[K])
    Else Chg := Lit <> SqlS(Olds[K]);
    If Chg Then
    Begin
      If Sets <> '' Then Sets := Sets + ', ';
      Sets := Sets + Names[K] + ' = ' + Lit;
    End;
  End;
  If Sets <> '' Then Db.Execute('UPDATE ' + E.TableName + ' SET ' + Sets + ' WHERE Id = ' + IntToStr(RecId));
End;

Procedure FormulaRecalcAll(Var E : TEntity);
Var Rs : RecordSet; Ids, C : String; P : Integer;
Begin
  If (E.TableName = '') Or Not EntityHasComputed(E.Id) Then Exit;
  Ids := '';
  Rs := Db.Query('SELECT Id FROM ' + E.TableName + ' ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    Ids := Ids + IntToStr(Rs['Id']) + ',';
    Rs.Next;
  End;
  Rs.Close;
  While Ids <> '' Do
  Begin
    P := Pos(',', Ids);
    C := Copy(Ids, 1, P - 1);
    Ids := Copy(Ids, P + 1, Length(Ids));
    FormulaRecalc(E, StrToIntDef(C, 0));
  End;
End;

Procedure RollupMark(ChildName : String; ChildId : Integer);
Var Rs : RecordSet; F, C, L, V, T, K, Pair : String;
Begin
  T := EntityTable(ChildName);
  If T = '' Then Exit;
  Rs := Db.Query('SELECT EntityId, Choices FROM StdField WHERE FType = ''Cumul''');
  While Not Rs.Eof Do
  Begin
    RollupSplit(Rs['Choices'], F, C, L, V);
    If (C = ChildName) And (Pos('|' + UpperCase(L) + '|', TableColumns(T)) > 0) Then
    Begin
      K := DbScalar('SELECT ' + L + ' FROM ' + T + ' WHERE Id = ' + IntToStr(ChildId));
      If NumOf(K) > 0 Then
      Begin
        Pair := IntToStr(Rs['EntityId']) + ':' + IntToStr(Round(NumOf(K)));
        If Pos('|' + Pair + '|', RollPend) = 0 Then RollPend := RollPend + Pair + '|';
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure RollupFlush;
Var L, Pair, K : String; P, Q, Pid : Integer; PE : TEntity;
Begin
  L := Copy(RollPend, 2, Length(RollPend));
  RollPend := '|';
  While L <> '' Do
  Begin
    P := Pos('|', L);
    Pair := Copy(L, 1, P - 1);
    L := Copy(L, P + 1, Length(L));
    Q := Pos(':', Pair);
    If (Q > 0) And EntityLoad(StrToIntDef(Copy(Pair, 1, Q - 1), 0), PE) And (PE.TableName <> '') Then
    Begin
      K := Copy(Pair, Q + 1, 20);
      If EntityKeyCol(PE) = 'RefId' Then Pid := StrToIntDef(DbScalar('SELECT Id FROM ' + PE.TableName + ' WHERE RefId = ' + K), 0)
      Else Pid := StrToIntDef(K, 0);
      If Pid > 0 Then FormulaRecalc(PE, Pid);
    End;
  End;
End;

Function FieldUsedBy(EntityName, Name : String) : String;
Var Rs : RecordSet; E : TEntity; F, C, L, V, U : String;
Begin
  U := '';
  If EntityByName(EntityName, E) Then
  Begin
    Rs := Db.Query('SELECT Label, Choices FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND FType = ''Calculé''');
    While Not Rs.Eof Do
    Begin
      If (U = '') And FormulaUses(Rs['Choices'], Name) Then U := 'la formule « ' + Rs['Label'] + ' »';
      Rs.Next;
    End;
    Rs.Close;
  End;
  Rs := Db.Query('SELECT Label, Choices FROM StdField WHERE FType = ''Cumul''');
  While Not Rs.Eof Do
  Begin
    RollupSplit(Rs['Choices'], F, C, L, V);
    If (U = '') And (C = EntityName) And ((UpperCase(L) = UpperCase(Name)) Or (UpperCase(V) = UpperCase(Name))) Then
      U := 'le cumul « ' + Rs['Label'] + ' »';
    Rs.Next;
  End;
  Rs.Close;
  FieldUsedBy := U;
End;

{ --- tables ajoutees au Studio (concepteur de formulaires, relations 1:N et
  N:N, extensions des entites standard, ressources Web) : creees ici sur une
  base installee par une version plus ancienne --- }
Procedure SchemaV2;
Var Rs : RecordSet;
Begin
  SetSetting('schema.studio2', NowIso);
  Db.Execute('CREATE TABLE IF NOT EXISTS StdExt (Id IDENTITY PRIMARY KEY, SysEntity VARCHAR(30) UNIQUE, EntityName VARCHAR(30)) ' +
             'USING ''STDEXT.DAT''');
  Db.Execute('CREATE TABLE IF NOT EXISTS StdRel (Id IDENTITY PRIMARY KEY, Name VARCHAR(60), Kind VARCHAR(4), ' +
             'ParentEntity VARCHAR(30), ChildEntity VARCHAR(30), FieldName VARCHAR(30), AssocTable VARCHAR(20), ' +
             'OnDelete VARCHAR(12), Label VARCHAR(60)) USING ''STDREL2.DAT''');
  Db.Execute('CREATE TABLE IF NOT EXISTS StdFormDef (Id IDENTITY PRIMARY KEY, EntityName VARCHAR(30), Name VARCHAR(60), ' +
             'RoleName VARCHAR(40), IsDefault INTEGER, ScriptRes VARCHAR(60), Position INTEGER, Active INTEGER) ' +
             'USING ''STDFDEF.DAT''');
  Db.Execute('CREATE TABLE IF NOT EXISTS StdFormItem (Id IDENTITY PRIMARY KEY, FormId INTEGER, Kind VARCHAR(10), ' +
             'Name VARCHAR(30), Label VARCHAR(60), Cols INTEGER, Position INTEGER, ReadOnly INTEGER, Hidden INTEGER, ' +
             'Required INTEGER, CondKind VARCHAR(16), CondField VARCHAR(30), CondOp VARCHAR(4), CondValue VARCHAR(60), ' +
             'RelId INTEGER) USING ''STDFITEM.DAT''');
  Db.Execute('CREATE INDEX IxFItemForm ON StdFormItem (FormId)');
  SetSetting('ix.IxFItemForm', NowIso);
  Db.Execute('CREATE TABLE IF NOT EXISTS StdResource (Id IDENTITY PRIMARY KEY, Name VARCHAR(30) UNIQUE, Kind VARCHAR(12), ' +
             'Size INTEGER, Description VARCHAR(120), Updated CHAR(19)) USING ''STDRES.DAT''');
  { relations N:1 de l'ancienne table : relations 1:N (parent = entite liee) }
  If DbCount('StdRel', '') = 0 Then
  Begin
    Rs := Db.Query('SELECT * FROM StdRelation ORDER BY Id');
    While Not Rs.Eof Do
    Begin
      Db.Execute('INSERT INTO StdRel (Name, Kind, ParentEntity, ChildEntity, FieldName, AssocTable, OnDelete, Label) VALUES (' +
                 SqlS(Rs['Name']) + ', ''1:N'', ' + SqlS(Rs['ToEntity']) + ', ' + SqlS(Rs['FromEntity']) + ', ' +
                 SqlS(Rs['FieldName']) + ', '''', ''Détacher'', ' + SqlS(Rs['FromEntity']) + ')');
      Rs.Next;
    End;
    Rs.Close;
  End;
End;

Function AppEntities(AppName : String) : String;
Begin
  AppEntities := DbScalar('SELECT Entities FROM StdApp WHERE Name = ' + SqlS(AppName));
End;

Initialization
  RollPend := '|';
  If DbInstalled Then
    If Setting('schema.studio2', '') = '' Then SchemaV2;
End.

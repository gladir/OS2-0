{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - enregistrements des entites
                personnalisees : champs de l'entite, mise en page du
                formulaire (sections), validation selon le type et les
                champs obligatoires, enregistrement et flux de travail.
}

Unit UpRec;

Interface

Uses UpCore, UpDb, UpMeta, UpRel;

Const
  MaxF = 60;

Type
  TFieldDef = Record
    Name, Label_, FType, Choices, Lookup, Section : String;
    Size, Required, Id : Integer;
    Pub : Boolean;                { colonne presente dans la table publiee }
    { valeur courante (base, ou saisie apres un envoi) }
    Value : String;
    { regles du formulaire concu (Studio > Formulaires) : absent du
      formulaire, masque, lecture seule, obligatoire, colonne de la section,
      conditions 'visible si' et 'obligatoire si' (operateur SQL) }
    Absent : Boolean;
    RO, Hid, FReq, Col : Integer;
    VisF, VisOp, VisV, ReqF, ReqOp, ReqV : String;
  End;

Var
  FCount, FPending : Integer;      { FPending : champs pas encore publies }
  Fld : Array[1..60] Of TFieldDef;
  FCols : String;
  { colonne fixee a la creation (extension d'une entite standard : RefId) }
  RecFixCol, RecFixVal : String;

{ charge les champs de l'entite dans Fld[1..FCount] (ordre du formulaire
  par defaut de l'entite, sinon FormOrder) }
Procedure LoadFields(EntityId : Integer);
Function FieldIndex(Name : String) : Integer;
{ valeurs des champs : enregistrement Id (vide s'il n'existe pas), puis les
  saisies du formulaire envoye pour les champs modifiables ; nouvel
  enregistrement : valeurs proposees par l'adresse (F_champ=...) }
Function LoadValues(Var E : TEntity; Id : Integer) : Boolean;
{ valeur courante d'un champ par son nom }
Function CurValue(Name : String) : String;
{ le champ parait-il (condition 'visible si') ? }
Function FieldVisible(K : Integer) : Boolean;
{ le champ est-il saisi par le formulaire ? }
Function FieldEditable(K : Integer) : Boolean;
{ obligatoire (champ, formulaire ou condition 'obligatoire si') }
Function FieldRequired(K : Integer) : Boolean;
{ valeur SQL d'une saisie selon le type du champ }
Function SqlValue(K : Integer; V : String) : String;
{ verifie les saisies du formulaire (champs F_nom) }
Function ValidateForm(Var Err : String) : Boolean;
{ cree (Id = 0) ou met a jour l'enregistrement a partir du formulaire }
Function RecordSave(Var E : TEntity; Var Id : Integer; Var Err : String) : Boolean;
Function RecordDelete(Var E : TEntity; Id : Integer; Var Err : String) : Boolean;
{ libelle court d'un enregistrement (premier champ texte) }
Function RecordTitle(Var E : TEntity; Id : Integer) : String;

Implementation

Procedure AddDef(Rs : RecordSet; Sec : String);
Begin
  If FCount >= MaxF Then Exit;
  FCount := FCount + 1;
  Fld[FCount].Name := Rs['Name']; Fld[FCount].Label_ := Rs['Label']; Fld[FCount].FType := Rs['FType'];
  Fld[FCount].Choices := Rs['Choices']; Fld[FCount].Lookup := Rs['LookupEntity']; Fld[FCount].Size := Rs['Size'];
  Fld[FCount].Required := Rs['Required']; Fld[FCount].Id := Rs['Id'];
  Fld[FCount].Pub := Pos('|' + UpperCase(Rs['Name']) + '|', FCols) > 0;
  Fld[FCount].Value := ''; Fld[FCount].Absent := False; Fld[FCount].RO := 0; Fld[FCount].Hid := 0; Fld[FCount].FReq := 0;
  Fld[FCount].Col := 1; Fld[FCount].VisF := ''; Fld[FCount].VisOp := ''; Fld[FCount].VisV := ''; Fld[FCount].ReqF := '';
  Fld[FCount].ReqOp := ''; Fld[FCount].ReqV := '';
  If Not Fld[FCount].Pub Then FPending := FPending + 1;
  If Sec <> '' Then Fld[FCount].Section := Sec Else Fld[FCount].Section := Rs['Section'];
End;

Procedure LoadFields(EntityId : Integer);
Var Rs : RecordSet; Layout, Part, Sec, Names, Nm : String; P, Q : Integer;
Begin
  FCount := 0; FPending := 0;
  FCols := TableColumns(DbScalar('SELECT TableName FROM StdEntity WHERE Id = ' + IntToStr(EntityId)));
  Layout := DbScalar('SELECT Layout FROM StdForm WHERE EntityId = ' + IntToStr(EntityId) + ' AND IsDefault = 1');
  If Layout <> '' Then
  Begin
    { Section:Champ1,Champ2;Section 2:Champ3 }
    Layout := Layout + ';';
    While Layout <> '' Do
    Begin
      P := Pos(';', Layout);
      Part := Copy(Layout, 1, P - 1);
      Layout := Copy(Layout, P + 1, 1000);
      Q := Pos(':', Part);
      If Q > 0 Then
      Begin
        Sec := Trim(Copy(Part, 1, Q - 1)); Names := Copy(Part, Q + 1, 1000) + ',';
      End
      Else
      Begin
        Sec := ''; Names := Part + ',';
      End;
      While Names <> '' Do
      Begin
        P := Pos(',', Names);
        Nm := Trim(Copy(Names, 1, P - 1));
        Names := Copy(Names, P + 1, 1000);
        If Nm <> '' Then
        Begin
          Rs := Db.Query('SELECT * FROM StdField WHERE EntityId = ' + IntToStr(EntityId) + ' AND Name = ' + SqlS(Nm));
          If Not Rs.Eof Then AddDef(Rs, Sec);
          Rs.Close;
        End;
      End;
    End;
  End;
  { champs absents de la mise en page : a la fin }
  Rs := Db.Query('SELECT * FROM StdField WHERE EntityId = ' + IntToStr(EntityId) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    If FieldIndex(Rs['Name']) = 0 Then AddDef(Rs, '');
    Rs.Next;
  End;
  Rs.Close;
End;

Function FieldIndex(Name : String) : Integer;
Var K : Integer;
Begin
  FieldIndex := 0;
  For K := 1 To FCount Do
    If UpperCase(Fld[K].Name) = UpperCase(Name) Then
    Begin
      FieldIndex := K;
      Exit;
    End;
End;

Function LoadValues(Var E : TEntity; Id : Integer) : Boolean;
Var Rs : RecordSet; K : Integer; Have : Boolean;
Begin
  Have := False;
  If (Id > 0) And (E.TableName <> '') Then
  Begin
    Rs := Db.Query('SELECT * FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(Id));
    Have := Not Rs.Eof;
    For K := 1 To FCount Do
      If Have And Fld[K].Pub Then Fld[K].Value := Rs[Fld[K].Name] Else Fld[K].Value := '';
    Rs.Close;
  End;
  For K := 1 To FCount Do
    If IsPost And (Param('F__') = '1') Then
    Begin
      If Fld[K].Pub And Not Fld[K].Absent And (Fld[K].Hid = 0) And (Fld[K].RO = 0) And Not FieldComputed(Fld[K].FType) And
         (Fld[K].FType <> 'Numéro auto') Then
        Fld[K].Value := Trim(Param('F_' + Fld[K].Name));
    End
    Else If Not Have And (Param('F_' + Fld[K].Name) <> '') Then Fld[K].Value := Param('F_' + Fld[K].Name);
  LoadValues := Have;
End;

Function CurValue(Name : String) : String;
Var K : Integer;
Begin
  K := FieldIndex(Name);
  If K > 0 Then CurValue := Fld[K].Value Else CurValue := '';
End;

Function FieldVisible(K : Integer) : Boolean;
Begin
  If Fld[K].VisF = '' Then FieldVisible := True
  Else FieldVisible := CondCheck(Fld[K].VisOp, CurValue(Fld[K].VisF), Fld[K].VisV);
End;

Function FieldEditable(K : Integer) : Boolean;
Begin
  FieldEditable := Fld[K].Pub And Not Fld[K].Absent And (Fld[K].Hid = 0) And (Fld[K].RO = 0) And
                   Not FieldComputed(Fld[K].FType) And (Fld[K].FType <> 'Numéro auto') And FieldVisible(K);
End;

Function FieldRequired(K : Integer) : Boolean;
Var R : Boolean;
Begin
  R := (Fld[K].Required = 1) Or (Fld[K].FReq = 1);
  If (Not R) And (Fld[K].ReqF <> '') Then R := CondCheck(Fld[K].ReqOp, CurValue(Fld[K].ReqF), Fld[K].ReqV);
  FieldRequired := R;
End;

Function SqlValue(K : Integer; V : String) : String;
Var Ok : Boolean;
Begin
  If Fld[K].FType = 'Oui/Non' Then V := IfS((V = '1') Or (UpperCase(V) = 'ON'), '1', '0');
  SqlValue := ConvValue(Fld[K].FType, Fld[K].Size, Fld[K].Choices, V, Ok);
End;

Function ValidateForm(Var Err : String) : Boolean;
Var K, J : Integer; V, T, Lb, C : String;
Begin
  Err := '';
  For K := 1 To FCount Do
    If (Err = '') And FieldEditable(K) Then
    Begin
      V := Trim(Param('F_' + Fld[K].Name)); T := Fld[K].FType; Lb := '« ' + Fld[K].Label_ + ' »';
      If FieldRequired(K) And ((V = '') Or ((T = 'Recherche') And (V = '0'))) Then
        Err := 'Le champ ' + Lb + ' est obligatoire.'
      Else If V = '' Then
      Else If ((T = 'Nombre') Or (T = 'Montant') Or (T = 'Décimal')) And
              Not IsNumeric(StrReplace(StrReplace(V, ',', '.'), ' ', '')) Then
        Err := Lb + ' doit être un nombre.'
      Else If (T = 'Nombre') And (Int(NumOf(V)) <> NumOf(V)) Then Err := Lb + ' doit être un nombre entier.'
      Else If (T = 'Date') And Not ValidDate(V) Then Err := Lb + ' : date AAAA-MM-JJ.'
      Else If (T = 'Date heure') And Not (ValidDate(Copy(V, 1, 10)) And ((Length(V) = 10) Or
              ((Length(V) = 16) And (Copy(V, 11, 1) = ' ') And (Copy(V, 14, 1) = ':')))) Then
        Err := Lb + ' : date et heure AAAA-MM-JJ HH:MM.'
      Else If (T = 'Choix') And (Pos('|' + V + '|', '|' + Fld[K].Choices + '|') = 0) Then Err := Lb + ' : choix inconnu.'
      Else If (T = 'Courriel') And Not ValidEmail(V) Then Err := Lb + ' : adresse de courriel invalide.'
      Else If (T = 'Adresse Web') And (Pos('.', V) = 0) Then Err := Lb + ' : adresse Web invalide.'
      Else If T = 'Téléphone' Then
      Begin
        For J := 1 To Length(V) Do
        Begin
          C := Copy(V, J, 1);
          If Pos(C, '0123456789 +-().poste') = 0 Then Err := Lb + ' : numéro de téléphone invalide.';
        End;
      End
      Else If (Not FieldTypeNum(T)) And (Length(V) > FieldCharSize(T, Fld[K].Size)) Then
        Err := Lb + ' : ' + IntToStr(FieldCharSize(T, Fld[K].Size)) + ' caractères au plus.';
    End;
  ValidateForm := Err = '';
End;

Function RecordSave(Var E : TEntity; Var Id : Integer; Var Err : String) : Boolean;
Var K : Integer; Cols, Vals, Sets : String;
Begin
  RecordSave := False;
  If E.TableName = '' Then
  Begin
    Err := 'Publiez l''entité avant d''y saisir des données.';
    Exit;
  End;
  { les champs (et les regles du formulaire) sont charges par l'appelant :
    LoadFields, puis FormApply (UpForms) et LoadValues }
  If FCount = 0 Then
  Begin
    LoadFields(E.Id);
    If LoadValues(E, Id) Then ;
  End;
  If Not ValidateForm(Err) Then Exit;
  Cols := ''; Vals := ''; Sets := '';
  If (Id = 0) And (RecFixCol <> '') Then
  Begin
    Cols := RecFixCol; Vals := RecFixVal;
  End;
  If Id > 0 Then RollupMark(E.Name, Id);
  For K := 1 To FCount Do
    If Fld[K].Pub And (UpperCase(Fld[K].Name) <> UpperCase(RecFixCol)) Then
    Begin
      If FieldComputed(Fld[K].FType) Or ((Fld[K].FType <> 'Numéro auto') And Not FieldEditable(K)) Then
      Begin
        { calcule, absent du formulaire, masque, en lecture seule ou cache par
          une condition : la valeur enregistree ne change pas }
      End
      Else If Fld[K].FType = 'Numéro auto' Then
      Begin
        { numero attribue a la creation, jamais modifie par le formulaire }
        If Id = 0 Then
        Begin
          If Cols <> '' Then
          Begin
            Cols := Cols + ', '; Vals := Vals + ', ';
          End;
          Cols := Cols + Fld[K].Name;
          Vals := Vals + SqlS(NextNumber('X' + E.Name + '.' + Fld[K].Name, Fld[K].Choices));
        End;
      End
      Else
      Begin
        If Cols <> '' Then
        Begin
          Cols := Cols + ', '; Vals := Vals + ', ';
        End;
        If Sets <> '' Then Sets := Sets + ', ';
        Cols := Cols + Fld[K].Name;
        Vals := Vals + SqlValue(K, Trim(Param('F_' + Fld[K].Name)));
        Sets := Sets + Fld[K].Name + ' = ' + SqlValue(K, Trim(Param('F_' + Fld[K].Name)));
      End;
    End;
  If (Cols = '') And (Id = 0) Then
  Begin
    { rien a saisir (tout est calcule ou absent) : un enregistrement vide }
    For K := FCount DownTo 1 Do
      If Fld[K].Pub Then
      Begin
        Cols := Fld[K].Name;
        If FieldTypeNum(FieldStoredType(Fld[K].FType, Fld[K].Lookup)) Then Vals := '0' Else Vals := '''''';
      End;
    If Cols = '' Then
    Begin
      Err := 'Aucun champ publié : publiez l''entité.';
      Exit;
    End;
  End;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO ' + E.TableName + ' (' + Cols + ') VALUES (' + Vals + ')');
    Id := Db.LastInsertId;
    FormulaRecalc(E, Id);
    Audit(E.Name, Id, 'Création', '');
    RunWorkflows(E, Id, 'Création');
  End
  Else
  Begin
    If Sets <> '' Then Db.Execute('UPDATE ' + E.TableName + ' SET ' + Sets + ' WHERE Id = ' + IntToStr(Id));
    FormulaRecalc(E, Id);
    Audit(E.Name, Id, 'Modification', '');
    RunWorkflows(E, Id, 'Modification');
  End;
  { les flux de travail ont pu changer des champs : formules a jour, puis
    cumuls des parents (ancien et nouveau) }
  FormulaRecalc(E, Id);
  RollupMark(E.Name, Id);
  RollupFlush;
  RecFixCol := ''; RecFixVal := '';
  RecordSave := True;
End;

Function RecordDelete(Var E : TEntity; Id : Integer; Var Err : String) : Boolean;
Begin
  RecordDelete := False;
  Err := '';
  { relations 1:N : Restreindre refuse, Cascade supprime les enfants,
    Detacher vide leur liaison ; liens N:N retires }
  If Not RelCanDelete(E.Name, Id, Err) Then Exit;
  RollupMark(E.Name, Id);
  RelOnDelete(E.Name, Id);
  Db.Execute('DELETE FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ' + SqlS(E.Name));
  Audit(E.Name, Id, 'Suppression', '');
  RollupFlush;
  RecordDelete := True;
End;

Function RecordTitle(Var E : TEntity; Id : Integer) : String;
Var F : String;
Begin
  F := DbScalar('SELECT Name FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND FType = ''Texte'' ORDER BY FormOrder');
  If (F <> '') And (Pos('|' + UpperCase(F) + '|', TableColumns(E.TableName)) = 0) Then F := '';
  If (F = '') Or (E.TableName = '') Then RecordTitle := E.Label_ + ' #' + IntToStr(Id)
  Else RecordTitle := DbScalar('SELECT ' + F + ' FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(Id));
End;

Initialization
  FCount := 0; RecFixCol := ''; RecFixVal := '';
End.

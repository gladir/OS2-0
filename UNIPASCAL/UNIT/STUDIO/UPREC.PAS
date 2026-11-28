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

Uses UpCore, UpDb, UpMeta;

Const
  MaxF = 60;

Type
  TFieldDef = Record
    Name, Label_, FType, Choices, Lookup, Section : String;
    Size, Required : Integer;
  End;

Var
  FCount : Integer;
  Fld : Array[1..60] Of TFieldDef;

{ charge les champs de l'entite dans Fld[1..FCount] (ordre du formulaire
  par defaut de l'entite, sinon FormOrder) }
Procedure LoadFields(EntityId : Integer);
Function FieldIndex(Name : String) : Integer;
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
  Fld[FCount].Required := Rs['Required'];
  If Sec <> '' Then Fld[FCount].Section := Sec Else Fld[FCount].Section := Rs['Section'];
End;

Procedure LoadFields(EntityId : Integer);
Var Rs : RecordSet; Layout, Part, Sec, Names, Nm : String; P, Q : Integer;
Begin
  FCount := 0;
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

Function SqlValue(K : Integer; V : String) : String;
Var T : String;
Begin
  T := Fld[K].FType;
  If (T = 'Nombre') Or (T = 'Recherche') Then SqlValue := IntToStr(Round(NumOf(V)))
  Else If T = 'Montant' Then SqlValue := SqlN(Round2(NumOf(V)))
  Else If T = 'Oui/Non' Then SqlValue := IfS((V = '1') Or (UpperCase(V) = 'ON'), '1', '0')
  Else SqlValue := SqlS(Copy(V, 1, Fld[K].Size));
End;

Function ValidateForm(Var Err : String) : Boolean;
Var K : Integer; V : String;
Begin
  Err := '';
  For K := 1 To FCount Do
    If Err = '' Then
    Begin
      V := Param('F_' + Fld[K].Name);
      If (Fld[K].Required = 1) And ((V = '') Or ((Fld[K].FType = 'Recherche') And (V = '0'))) Then
        Err := 'Le champ « ' + Fld[K].Label_ + ' » est obligatoire.'
      Else If (V <> '') And ((Fld[K].FType = 'Nombre') Or (Fld[K].FType = 'Montant')) And
              Not IsNumeric(StrReplace(StrReplace(V, ',', '.'), ' ', '')) Then
        Err := '« ' + Fld[K].Label_ + ' » doit être un nombre.'
      Else If (V <> '') And (Fld[K].FType = 'Date') And Not ValidDate(V) Then
        Err := '« ' + Fld[K].Label_ + ' » : date AAAA-MM-JJ.'
      Else If (V <> '') And (Fld[K].FType = 'Choix') And (Pos('|' + V + '|', '|' + Fld[K].Choices + '|') = 0) Then
        Err := '« ' + Fld[K].Label_ + ' » : choix inconnu.'
      Else If Length(V) > Fld[K].Size Then
        If (Fld[K].FType = 'Texte') Then Err := '« ' + Fld[K].Label_ + ' » : ' + IntToStr(Fld[K].Size) + ' caractères au plus.';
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
  LoadFields(E.Id);
  If Not ValidateForm(Err) Then Exit;
  Cols := ''; Vals := ''; Sets := '';
  For K := 1 To FCount Do
  Begin
    If Cols <> '' Then
    Begin
      Cols := Cols + ', '; Vals := Vals + ', '; Sets := Sets + ', ';
    End;
    Cols := Cols + Fld[K].Name;
    Vals := Vals + SqlValue(K, Param('F_' + Fld[K].Name));
    Sets := Sets + Fld[K].Name + ' = ' + SqlValue(K, Param('F_' + Fld[K].Name));
  End;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO ' + E.TableName + ' (' + Cols + ') VALUES (' + Vals + ')');
    Id := Db.LastInsertId;
    Audit(E.Name, Id, 'Création', '');
    RunWorkflows(E, Id, 'Création');
  End
  Else
  Begin
    Db.Execute('UPDATE ' + E.TableName + ' SET ' + Sets + ' WHERE Id = ' + IntToStr(Id));
    Audit(E.Name, Id, 'Modification', '');
    RunWorkflows(E, Id, 'Modification');
  End;
  RecordSave := True;
End;

Function RecordDelete(Var E : TEntity; Id : Integer; Var Err : String) : Boolean;
Begin
  Err := '';
  Db.Execute('DELETE FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(Id));
  Db.Execute('DELETE FROM CrmActivity WHERE RegId = ' + IntToStr(Id) + ' AND RegEntity = ' + SqlS(E.Name));
  Audit(E.Name, Id, 'Suppression', '');
  RecordDelete := True;
End;

Function RecordTitle(Var E : TEntity; Id : Integer) : String;
Var F : String;
Begin
  F := DbScalar('SELECT Name FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND FType = ''Texte'' ORDER BY FormOrder');
  If (F = '') Or (E.TableName = '') Then RecordTitle := E.Label_ + ' #' + IntToStr(Id)
  Else RecordTitle := DbScalar('SELECT ' + F + ' FROM ' + E.TableName + ' WHERE Id = ' + IntToStr(Id));
End;

Initialization
  FCount := 0;
End.

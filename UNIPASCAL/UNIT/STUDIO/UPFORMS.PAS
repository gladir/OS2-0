{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - concepteur de formulaires : plusieurs
                formulaires par entite (du Studio ou standard), choisis selon
                le role de l'utilisateur ; sections de 1 a 3 colonnes ;
                champs en lecture seule, masques ou obligatoires selon le
                formulaire ; regles "visible si" et "obligatoire si" ;
                sous-listes des enregistrements lies (relations 1:N et N:N) ;
                script du formulaire (ressource Web). Sur les entites
                standard (comptes, contacts...), le formulaire dispose les
                champs ajoutes (entite d'extension liee par RefId).
}

Unit UpForms;

Interface

Uses UpCore, UpDb, UpSec, UpLayout, UpMeta, UpRec, UpRel, UpRes, UpCust;

Const
  FormItemKinds = 'Section|Champ|Sous-liste';
  FormCondKinds = '=(aucune)|Visible si|Obligatoire si';

{ --- conception (Studio > Formulaires) --- }
Function FormDefSave(Var Id : Integer; Ent, Name, RoleName, Script : String; IsDefault, Position, Active : Integer;
                     Var Err : String) : Boolean;
Function FormDefDelete(Id : Integer; Var Err : String) : Boolean;
{ formulaire de depart : une section General a deux colonnes avec tous les
  champs, puis une sous-liste par relation }
Procedure FormDefFill(Id : Integer);
Function FormItemSave(Var Id : Integer; FormId : Integer; Kind, Name, Lbl : String; Cols, RO, Hid, Req : Integer;
                      CondKind, CondField, CondOp, CondValue : String; RelId : Integer; Var Err : String) : Boolean;
Procedure FormItemDelete(Id : Integer);
Procedure FormItemMove(Id, Dir : Integer);
{ entite dont les champs sont disposes : l'entite du Studio, ou l'extension
  d'une entite standard ('' si elle n'a pas encore de champ ajoute) }
Function FormFieldEntity(Ent : String) : String;
{ options des champs disposables : '=|nom=libelle|...' }
Function FormFieldOptions(Ent : String) : String;

{ --- execution (fiches) --- }
{ formulaire de l'utilisateur : ?form= s'il y a droit, sinon celui de son
  role, sinon celui par defaut ; 0 : aucun (disposition d'origine) }
Function FormPick(Ent : String) : Integer;
{ liens vers les autres formulaires permis (s'il y en a plusieurs) }
Procedure FormSwitcher(Ent : String; FormId : Integer; BaseUrl : String);
{ regles du formulaire sur Fld[] (apres LoadFields, avant LoadValues) }
Procedure FormApply(FormId : Integer);
{ script du formulaire dans l'en-tete de la page (avant PageBegin) }
Procedure FormScript(FormId : Integer);
{ champs du formulaire (dans un FormBegin .. FormEnd) ; FormId 0 : sections
  des champs, dans l'ordre du formulaire }
Procedure FormRender(FormId : Integer);
{ sous-listes : celles du formulaire, ou toutes les relations de l'entite
  (FormId 0) ; SelfUrl : adresse de la fiche (?id=...) }
Procedure FormSubgrids(Ent : String; FormId, RecId : Integer; SelfUrl : String);
Procedure SubgridRender(RelId : Integer; Ent : String; RecId : Integer; SelfUrl, Title : String);
{ envoi d'une fiche : act=link / act=unlink (relation N:N) ; vrai s'il a
  traite la demande (redirection faite) }
Function RelHandle(Ent : String; RecId : Integer; Act, BackUrl : String; Var Err : String) : Boolean;

{ --- champs ajoutes aux entites standard --- }
{ verifie les champs ajoutes envoyes avec la fiche standard }
Function ExtValidate(SysEnt : String; RecId : Integer; Var Err : String) : Boolean;
{ enregistre les champs ajoutes de l'enregistrement standard RecId }
Procedure ExtSave(SysEnt : String; RecId : Integer);
{ champs ajoutes dans le formulaire de la fiche standard }
Procedure ExtFields(SysEnt : String; RecId : Integer);
{ sous-listes de la fiche standard }
Procedure ExtSubgrids(SysEnt : String; RecId : Integer; SelfUrl : String);
{ l'entite standard a-t-elle des champs ajoutes (publies) ? }
Function ExtHasFields(SysEnt : String) : Boolean;
{ fiche sans formulaire modifiable (commande, facture) : les champs ajoutes
  dans leur propre formulaire (envoi : SelfUrl&act=ext) }
Procedure ExtBlock(SysEnt : String; RecId : Integer; SelfUrl : String; Edit : Boolean);
{ envoi de ExtBlock : vrai s'il a traite la demande (redirection faite si
  tout est bon, Err sinon) }
Function ExtPost(SysEnt : String; RecId : Integer; Act, BackUrl : String; Var Err : String) : Boolean;

Implementation

Function FormFieldEntity(Ent : String) : String;
Begin
  If SysTable(Ent) <> '' Then FormFieldEntity := ExtEntityOf(Ent) Else FormFieldEntity := Ent;
End;

Function FormFieldOptions(Ent : String) : String;
Var E : TEntity; Rs : RecordSet; S, X : String;
Begin
  S := '=';
  X := FormFieldEntity(Ent);
  If (X <> '') And EntityByName(X, E) Then
  Begin
    Rs := Db.Query('SELECT Name, Label FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' ORDER BY FormOrder');
    While Not Rs.Eof Do
    Begin
      If Not ((SysTable(Ent) <> '') And (UpperCase(Rs['Name']) = 'REFID')) Then S := S + '|' + Rs['Name'] + '=' + Rs['Label'];
      Rs.Next;
    End;
    Rs.Close;
  End;
  FormFieldOptions := S;
End;

Function FormDefSave(Var Id : Integer; Ent, Name, RoleName, Script : String; IsDefault, Position, Active : Integer;
                     Var Err : String) : Boolean;
Begin
  FormDefSave := False;
  Err := '';
  If Not EntityKnown(Ent) Then Err := 'Choisissez une entité.'
  Else If Trim(Name) = '' Then Err := 'Le nom du formulaire est obligatoire.'
  Else If (RoleName <> '') And (DbCount('SecRole', 'Name = ' + SqlS(RoleName)) = 0) Then Err := 'Rôle inconnu.'
  Else If (Script <> '') And Not (ResExists(Script) And (ResKindOf(Script) = 'Script')) Then
    Err := 'Script du formulaire : choisissez une ressource JavaScript (Studio > Ressources Web).'
  Else If DbCount('StdFormDef', 'EntityName = ' + SqlS(Ent) + ' AND Name = ' + SqlS(Name) + ' AND Id <> ' + IntToStr(Id)) > 0 Then
    Err := 'Un formulaire de cette entité porte déjà ce nom.';
  If Err <> '' Then Exit;
  { un seul formulaire par defaut par entite et par role }
  If IsDefault = 1 Then
    Db.Execute('UPDATE StdFormDef SET IsDefault = 0 WHERE EntityName = ' + SqlS(Ent) + ' AND RoleName = ' + SqlS(RoleName));
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdFormDef (EntityName, Name, RoleName, IsDefault, ScriptRes, Position, Active) VALUES (' +
               SqlS(Ent) + ', ' + SqlS(Name) + ', ' + SqlS(RoleName) + ', ' + IntToStr(IsDefault) + ', ' + SqlS(Script) + ', ' +
               IntToStr(Position) + ', ' + IntToStr(Active) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdFormDef SET Name = ' + SqlS(Name) + ', RoleName = ' + SqlS(RoleName) + ', IsDefault = ' +
               IntToStr(IsDefault) + ', ScriptRes = ' + SqlS(Script) + ', Position = ' + IntToStr(Position) + ', Active = ' +
               IntToStr(Active) + ' WHERE Id = ' + IntToStr(Id));
  Audit('StdFormDef', Id, 'Enregistrement', Ent + ' : ' + Name);
  FormDefSave := True;
End;

Function FormDefDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  Err := '';
  Db.Execute('DELETE FROM StdFormItem WHERE FormId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM StdFormDef WHERE Id = ' + IntToStr(Id));
  Audit('StdFormDef', Id, 'Suppression', '');
  FormDefDelete := True;
End;

Function NextPos(FormId : Integer) : Integer;
Begin
  NextPos := StrToIntDef(DbScalar('SELECT MAX(Position) FROM StdFormItem WHERE FormId = ' + IntToStr(FormId)), 0) + 1;
End;

Procedure AddItem(FormId : Integer; Kind, Name, Lbl : String; Cols, RelId : Integer);
Begin
  Db.Execute('INSERT INTO StdFormItem (FormId, Kind, Name, Label, Cols, Position, ReadOnly, Hidden, Required, CondKind, ' +
             'CondField, CondOp, CondValue, RelId) VALUES (' + IntToStr(FormId) + ', ' + SqlS(Kind) + ', ' + SqlS(Name) + ', ' +
             SqlS(Lbl) + ', ' + IntToStr(Cols) + ', ' + IntToStr(NextPos(FormId)) + ', 0, 0, 0, '''', '''', '''', '''', ' +
             IntToStr(RelId) + ')');
End;

Procedure FormDefFill(Id : Integer);
Var Ent, X : String; E : TEntity; Rs : RecordSet; N : Integer;
Begin
  Ent := DbScalar('SELECT EntityName FROM StdFormDef WHERE Id = ' + IntToStr(Id));
  If Ent = '' Then Exit;
  X := FormFieldEntity(Ent);
  AddItem(Id, 'Section', '', IfS(SysTable(Ent) <> '', 'Champs ajoutés', 'Général'), 2, 0);
  If (X <> '') And EntityByName(X, E) Then
  Begin
    N := 0;
    Rs := Db.Query('SELECT Name, Label FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' ORDER BY FormOrder');
    While Not Rs.Eof Do
    Begin
      If Not ((SysTable(Ent) <> '') And (UpperCase(Rs['Name']) = 'REFID')) Then
      Begin
        N := N + 1;
        { colonnes 1 et 2 en alternance }
        AddItem(Id, 'Champ', Rs['Name'], '', 2 - (N Mod 2), 0);
      End;
      Rs.Next;
    End;
    Rs.Close;
  End;
  Rs := Db.Query('SELECT Id, Label FROM StdRel WHERE ParentEntity = ' + SqlS(Ent) + ' OR (Kind = ''N:N'' AND ChildEntity = ' +
                 SqlS(Ent) + ') ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    AddItem(Id, 'Sous-liste', '', Rs['Label'], 1, Rs['Id']);
    Rs.Next;
  End;
  Rs.Close;
End;

Function FormItemSave(Var Id : Integer; FormId : Integer; Kind, Name, Lbl : String; Cols, RO, Hid, Req : Integer;
                      CondKind, CondField, CondOp, CondValue : String; RelId : Integer; Var Err : String) : Boolean;
Var Ent, X : String; E : TEntity;
Begin
  FormItemSave := False;
  Err := '';
  Ent := DbScalar('SELECT EntityName FROM StdFormDef WHERE Id = ' + IntToStr(FormId));
  X := FormFieldEntity(Ent);
  If Ent = '' Then Err := 'Formulaire introuvable.'
  Else If Pos('|' + Kind + '|', '|' + FormItemKinds + '|') = 0 Then Err := 'Élément inconnu.'
  Else If (Kind = 'Section') And (Trim(Lbl) = '') Then Err := 'Donnez un titre à la section.'
  Else If (Kind = 'Champ') And Not ((X <> '') And EntityByName(X, E) And FieldExists(E.Id, Name)) Then
    Err := 'Choisissez un champ de l''entité.'
  Else If (Kind = 'Champ') And (SysTable(Ent) <> '') And (UpperCase(Name) = 'REFID') Then Err := 'RefId n''est pas disposable.'
  Else If (Kind = 'Sous-liste') And (DbCount('StdRel', 'Id = ' + IntToStr(RelId) + ' AND (ParentEntity = ' + SqlS(Ent) +
          ' OR (Kind = ''N:N'' AND ChildEntity = ' + SqlS(Ent) + '))') = 0) Then
    Err := 'Choisissez une relation de l''entité (Studio > Relations).'
  Else If (CondKind <> '') And (Pos('|' + CondKind + '|', '|Visible si|Obligatoire si|') = 0) Then Err := 'Condition inconnue.'
  Else If (CondKind <> '') And Not ((X <> '') And EntityByName(X, E) And FieldExists(E.Id, CondField)) Then
    Err := 'Condition : choisissez le champ testé.'
  Else If (Kind = 'Champ') And (Hid = 1) And (Req = 1) Then Err := 'Un champ masqué ne peut pas être obligatoire.';
  If Err <> '' Then Exit;
  If (Cols < 1) Or (Cols > 3) Then Cols := 1;
  If Kind <> 'Champ' Then
  Begin
    RO := 0; Hid := 0; Req := 0;
  End;
  If Kind <> 'Sous-liste' Then RelId := 0;
  If Kind <> 'Champ' Then Name := '';
  If CondKind = '' Then
  Begin
    CondField := ''; CondOp := ''; CondValue := '';
  End;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO StdFormItem (FormId, Kind, Name, Label, Cols, Position, ReadOnly, Hidden, Required, CondKind, ' +
               'CondField, CondOp, CondValue, RelId) VALUES (' + IntToStr(FormId) + ', ' + SqlS(Kind) + ', ' + SqlS(Name) + ', ' +
               SqlS(Lbl) + ', ' + IntToStr(Cols) + ', ' + IntToStr(NextPos(FormId)) + ', ' + IntToStr(RO) + ', ' + IntToStr(Hid) +
               ', ' + IntToStr(Req) + ', ' + SqlS(CondKind) + ', ' + SqlS(CondField) + ', ' + SqlS(CondOp) + ', ' +
               SqlS(CondValue) + ', ' + IntToStr(RelId) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdFormItem SET Kind = ' + SqlS(Kind) + ', Name = ' + SqlS(Name) + ', Label = ' + SqlS(Lbl) + ', Cols = ' +
               IntToStr(Cols) + ', ReadOnly = ' + IntToStr(RO) + ', Hidden = ' + IntToStr(Hid) + ', Required = ' + IntToStr(Req) +
               ', CondKind = ' + SqlS(CondKind) + ', CondField = ' + SqlS(CondField) + ', CondOp = ' + SqlS(CondOp) +
               ', CondValue = ' + SqlS(CondValue) + ', RelId = ' + IntToStr(RelId) + ' WHERE Id = ' + IntToStr(Id) +
               ' AND FormId = ' + IntToStr(FormId));
  FormItemSave := True;
End;

Procedure FormItemDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdFormItem WHERE Id = ' + IntToStr(Id));
End;

Procedure FormItemMove(Id, Dir : Integer);
Var Rs : RecordSet; F, K, Me, Other, OtherPos : Integer;
Begin
  F := StrToIntDef(DbScalar('SELECT FormId FROM StdFormItem WHERE Id = ' + IntToStr(Id)), 0);
  If F = 0 Then Exit;
  { renumerote 1..n puis echange avec le voisin }
  K := 0;
  Rs := Db.Query('SELECT Id FROM StdFormItem WHERE FormId = ' + IntToStr(F) + ' ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    K := K + 1;
    Db.Execute('UPDATE StdFormItem SET Position = ' + IntToStr(K) + ' WHERE Id = ' + IntToStr(Rs['Id']));
    Rs.Next;
  End;
  Rs.Close;
  Me := StrToIntDef(DbScalar('SELECT Position FROM StdFormItem WHERE Id = ' + IntToStr(Id)), 0);
  OtherPos := Me + Dir;
  If (OtherPos < 1) Or (OtherPos > K) Then Exit;
  Other := StrToIntDef(DbScalar('SELECT Id FROM StdFormItem WHERE FormId = ' + IntToStr(F) + ' AND Position = ' + IntToStr(OtherPos)), 0);
  Db.Execute('UPDATE StdFormItem SET Position = ' + IntToStr(OtherPos) + ' WHERE Id = ' + IntToStr(Id));
  Db.Execute('UPDATE StdFormItem SET Position = ' + IntToStr(Me) + ' WHERE Id = ' + IntToStr(Other));
End;

{ --- execution --- }

Function FormAllowed(Id : Integer; Ent : String) : Boolean;
Var Rs : RecordSet; Ok : Boolean;
Begin
  Ok := False;
  Rs := Db.Query('SELECT RoleName, Active FROM StdFormDef WHERE Id = ' + IntToStr(Id) + ' AND EntityName = ' + SqlS(Ent));
  If Not Rs.Eof Then Ok := (Rs['Active'] = 1) And ((Rs['RoleName'] = '') Or (Rs['RoleName'] = UserRole) Or Can('STUDIO', 'W'));
  Rs.Close;
  FormAllowed := Ok;
End;

Function FormPick(Ent : String) : Integer;
Var F : Integer; S : String;
Begin
  F := ParamInt('form', 0);
  If (F > 0) And FormAllowed(F, Ent) Then
  Begin
    FormPick := F;
    Exit;
  End;
  S := DbScalar('SELECT Id FROM StdFormDef WHERE EntityName = ' + SqlS(Ent) + ' AND Active = 1 AND RoleName = ' + SqlS(UserRole) +
                ' ORDER BY IsDefault DESC, Position');
  If S = '' Then
    S := DbScalar('SELECT Id FROM StdFormDef WHERE EntityName = ' + SqlS(Ent) + ' AND Active = 1 AND RoleName = '''' ' +
                  'ORDER BY IsDefault DESC, Position');
  FormPick := StrToIntDef(S, 0);
End;

Procedure FormSwitcher(Ent : String; FormId : Integer; BaseUrl : String);
Var Rs : RecordSet; N : Integer; S : String;
Begin
  N := 0; S := '';
  Rs := Db.Query('SELECT Id, Name, RoleName FROM StdFormDef WHERE EntityName = ' + SqlS(Ent) + ' AND Active = 1 ORDER BY Position, Name');
  While Not Rs.Eof Do
  Begin
    If (Rs['RoleName'] = '') Or (Rs['RoleName'] = UserRole) Or Can('STUDIO', 'W') Then
    Begin
      N := N + 1;
      If Rs['Id'] = FormId Then S := S + ' <b>' + H(Rs['Name']) + '</b>'
      Else S := S + ' <a href="' + BaseUrl + '&form=' + IntToStr(Rs['Id']) + '">' + H(Rs['Name']) + '</a>';
    End;
    Rs.Next;
  End;
  Rs.Close;
  If N > 1 Then WriteLn('<p class="hint">Formulaire :' + S + '</p>');
End;

Procedure FormApply(FormId : Integer);
Var Rs : RecordSet; K : Integer;
Begin
  If FormId = 0 Then Exit;
  { champs absents du formulaire : leur valeur ne change pas }
  For K := 1 To FCount Do Fld[K].Absent := True;
  Rs := Db.Query('SELECT * FROM StdFormItem WHERE FormId = ' + IntToStr(FormId) + ' AND Kind = ''Champ'' ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    K := FieldIndex(Rs['Name']);
    If K > 0 Then
    Begin
      Fld[K].Absent := False; Fld[K].RO := Rs['ReadOnly']; Fld[K].Hid := Rs['Hidden']; Fld[K].FReq := Rs['Required'];
      Fld[K].Col := Rs['Cols'];
      If Rs['Label'] <> '' Then Fld[K].Label_ := Rs['Label'];
      If Rs['CondKind'] = 'Visible si' Then
      Begin
        Fld[K].VisF := Rs['CondField']; Fld[K].VisOp := Rs['CondOp']; Fld[K].VisV := Rs['CondValue'];
      End
      Else If Rs['CondKind'] = 'Obligatoire si' Then
      Begin
        Fld[K].ReqF := Rs['CondField']; Fld[K].ReqOp := Rs['CondOp']; Fld[K].ReqV := Rs['CondValue'];
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure FormScript(FormId : Integer);
Var S : String;
Begin
  If FormId = 0 Then Exit;
  S := DbScalar('SELECT ScriptRes FROM StdFormDef WHERE Id = ' + IntToStr(FormId));
  If (S <> '') And ResExists(S) Then HeadAdd('<script src="' + ResUrl(S) + '"></script>');
End;

{ attributs de la ligne : regles evaluees par APP.JS pendant la saisie }
Function RowAttrs(K : Integer) : String;
Var S : String;
Begin
  S := '';
  If Fld[K].VisF <> '' Then S := S + ' data-vis="' + H(Fld[K].VisF + '|' + CodeOf(Fld[K].VisOp) + '|' + Fld[K].VisV) + '"';
  If Fld[K].ReqF <> '' Then S := S + ' data-req="' + H(Fld[K].ReqF + '|' + CodeOf(Fld[K].ReqOp) + '|' + Fld[K].ReqV) + '"';
  If Not FieldVisible(K) Then S := S + ' class="hid"';
  RowAttrs := S;
End;

Procedure Rs_Options(Sql, V : String); Forward;

{ une ligne du formulaire pour le champ K }
Procedure FieldRow(K : Integer);
Var V, Lb, Nm, Sql, Opts, C : String; Req, Edit : Boolean; P : Integer;
Begin
  If (Not Fld[K].Pub) Or (Fld[K].Hid = 1) Then Exit;
  V := Fld[K].Value; Nm := 'F_' + Fld[K].Name; Lb := Fld[K].Label_;
  Req := FieldRequired(K);
  Edit := Fld[K].Pub And (Fld[K].RO = 0) And Not FieldComputed(Fld[K].FType) And (Fld[K].FType <> 'Numéro auto');
  Write('<tr' + RowAttrs(K) + '><td class="lbl">' + H(Lb));
  If Req Then Write(' <span class="req">*</span>')
  Else If Fld[K].ReqF <> '' Then Write(' <span class="req" style="display: none">*</span>');
  Write('</td><td>');
  If Not Edit Then
  Begin
    If Fld[K].FType = 'Numéro auto' Then
    Begin
      If V = '' Then Write('<span class="hint">(attribué à l''enregistrement)</span>') Else Write(H(V));
    End
    Else If FieldComputed(Fld[K].FType) And (V = '') Then Write('<span class="hint">(calculé à l''enregistrement)</span>')
    Else Write(ShowValue(Fld[K].FType, Fld[K].Lookup, V));
    { valeur lue par les regles des autres champs }
    Write('<input type="hidden" disabled name="' + Nm + '" value="' + H(V) + '">');
  End
  Else If Fld[K].FType = 'Choix' Then
  Begin
    Write('<select name="' + Nm + '"><option value=""></option>');
    Opts := Fld[K].Choices + '|';
    While Opts <> '' Do
    Begin
      P := Pos('|', Opts);
      C := Copy(Opts, 1, P - 1);
      Opts := Copy(Opts, P + 1, 1000);
      If C <> '' Then Write('<option value="' + H(C) + '"' + IfS(C = V, ' selected', '') + '>' + H(C) + '</option>');
    End;
    Write('</select>');
  End
  Else If Fld[K].FType = 'Oui/Non' Then
    Write('<input type="checkbox" name="' + Nm + '" value="1"' + IfS((V = '1') Or (UpperCase(V) = 'ON') Or (NumOf(V) <> 0), ' checked', '') + '>')
  Else If Fld[K].FType = 'Date' Then Write('<input type="date" name="' + Nm + '" value="' + H(Copy(V, 1, 10)) + '" size="12">')
  Else If Fld[K].FType = 'Recherche' Then
  Begin
    Sql := EntityPickSql(Fld[K].Lookup);
    Write('<select name="' + Nm + '"><option value="0"></option>');
    If Sql <> '' Then
    Begin
      Rs_Options(Sql, V);
    End;
    Write('</select>');
  End
  Else If (Fld[K].FType = 'Texte long') Or ((Fld[K].FType = 'Texte') And (Fld[K].Size > 100)) Then
    Write('<textarea name="' + Nm + '" rows="4" cols="50">' + H(V) + '</textarea>')
  Else
  Begin
    If (Fld[K].FType = 'Montant') And (V <> '') And Not IsPost Then V := Num2(NumOf(V))
    Else If (Fld[K].FType = 'Décimal') And (V <> '') And Not IsPost Then V := FormatNumber(NumOf(V), Fld[K].Size);
    Write('<input type="text" name="' + Nm + '" value="' + H(V) + '" size="' + IfS(Fld[K].Size > 30, '40', '24') + '">');
    If Fld[K].FType = 'Date heure' Then Write(' <span class="hint">AAAA-MM-JJ HH:MM</span>');
  End;
  WriteLn('</td></tr>');
End;

Procedure Rs_Options(Sql, V : String);
Var Rs : RecordSet;
Begin
  Rs := Db.Query(Sql);
  While Not Rs.Eof Do
  Begin
    Write('<option value="' + IntToStr(Rs[0]) + '"' + IfS(IntToStr(Rs[0]) = IntToStr(Round(NumOf(V))), ' selected', '') + '>' +
          H(Rs[1]) + '</option>');
    Rs.Next;
  End;
  Rs.Close;
End;

{ section : titre, puis NC colonnes ; Items : 'K,K,...' (indices dans Fld) }
Procedure SectionOut(Title : String; NC : Integer; Items : String);
Var C, K, P : Integer; L, X : String; Any : Boolean;
Begin
  If (Title = '') And (Items = '') Then Exit;
  If Title <> '' Then Section(Title);
  If (NC < 1) Or (NC > 3) Then NC := 1;
  If NC = 1 Then
  Begin
    L := Items;
    While L <> '' Do
    Begin
      P := Pos(',', L);
      K := StrToIntDef(Copy(L, 1, P - 1), 0);
      L := Copy(L, P + 1, 4000);
      If K > 0 Then FieldRow(K);
    End;
    Exit;
  End;
  Write('<tr><td colspan="2"><table class="fcols" cellspacing="0"><tr>');
  For C := 1 To NC Do
  Begin
    Write('<td class="fcol" width="' + IntToStr(100 Div NC) + '%"><table class="form">');
    L := Items; Any := False;
    While L <> '' Do
    Begin
      P := Pos(',', L);
      X := Copy(L, 1, P - 1);
      L := Copy(L, P + 1, 4000);
      K := StrToIntDef(X, 0);
      If K > 0 Then
        If (Fld[K].Col = C) Or ((C = NC) And (Fld[K].Col > NC)) Then
        Begin
          FieldRow(K);
          Any := True;
        End;
    End;
    If Not Any Then Write('<tr><td></td></tr>');
    Write('</table></td>');
  End;
  WriteLn('</tr></table></td></tr>');
End;

Procedure FormRender(FormId : Integer);
Var Rs : RecordSet; K : Integer; Sec, Items : String; NC : Integer;
Begin
  { marque : les valeurs envoyees viennent de ce formulaire }
  WriteLn('<input type="hidden" name="F__" value="1">');
  If FormId = 0 Then
  Begin
    { disposition d'origine : sections des champs, une colonne }
    Sec := '#';
    For K := 1 To FCount Do
      If Fld[K].Pub And Not ((UpperCase(Fld[K].Name) = 'REFID') And (RecFixCol = 'RefId')) Then
      Begin
        If Fld[K].Section <> Sec Then
        Begin
          Sec := Fld[K].Section;
          If Sec <> '' Then Section(Sec);
        End;
        FieldRow(K);
      End;
    Exit;
  End;
  Sec := ''; NC := 1; Items := '';
  Rs := Db.Query('SELECT * FROM StdFormItem WHERE FormId = ' + IntToStr(FormId) + ' ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If Rs['Kind'] = 'Section' Then
    Begin
      SectionOut(Sec, NC, Items);
      Sec := Rs['Label']; NC := Rs['Cols']; Items := '';
    End
    Else If Rs['Kind'] = 'Champ' Then
    Begin
      K := FieldIndex(Rs['Name']);
      If K > 0 Then Items := Items + IntToStr(K) + ',';
    End;
    Rs.Next;
  End;
  Rs.Close;
  SectionOut(Sec, NC, Items);
End;

Procedure SubgridRender(RelId : Integer; Ent : String; RecId : Integer; SelfUrl, Title : String);
Var R : TRel; CE : TEntity; Rs : RecordSet; Ids, C, Cols, Col, Oth, T, Lf : String; P, N, Q, Cid : Integer; W : Boolean;
Begin
  If Not RelLoad(RelId, R) Then Exit;
  If Title = '' Then Title := R.Label_;
  If Title = '' Then Title := R.Name;
  WriteLn('<h2>' + H(Title) + '</h2>');
  Oth := RelOther(R, Ent);
  W := Can(SysModule(Oth), 'W') Or (SysTable(Oth) = '');
  If R.Kind = '1:N' Then
  Begin
    { enfants : colonnes de la liste de l'entite enfant, sans le champ de liaison }
    If Not EntityByName(R.Child, CE) Or (CE.TableName = '') Then
    Begin
      WriteLn('<p class="hint">L''entité ' + H(R.Child) + ' n''est pas publiée.</p>');
      Exit;
    End;
    Cols := ListColumns(CE.Id) + ',';
    Lf := UpperCase(R.FieldName);
    Write('<div class="sub">');
    If W Then Write('<a class="btn" href="/STUDIO/ENTITIES/RECORD.PSP?e=' + CE.Name + '&id=0&F_' + R.FieldName + '=' + IntToStr(RecId) +
                    '">+ ' + H(CE.Label_) + '</a>');
    WriteLn('</div>');
    Write('<table class="grid" cellspacing="0"><tr><th>' + H(CE.Label_) + '</th>');
    C := Cols;
    While C <> '' Do
    Begin
      P := Pos(',', C);
      Col := Trim(Copy(C, 1, P - 1));
      C := Copy(C, P + 1, 1000);
      If (Col <> '') And (UpperCase(Col) <> Lf) Then
        Write('<th>' + H(DbScalar('SELECT Label FROM StdField WHERE EntityId = ' + IntToStr(CE.Id) + ' AND Name = ' + SqlS(Col))) + '</th>');
    End;
    WriteLn('</tr>');
    N := 0;
    Rs := Db.Query('SELECT * FROM ' + CE.TableName + ' WHERE ' + R.FieldName + ' = ' + IntToStr(RecId) + ' ORDER BY Id LIMIT 50');
    While Not Rs.Eof Do
    Begin
      N := N + 1;
      Write('<tr><td><a href="' + RecordUrl(CE.Name, Rs['Id']) + '">' + H(EntityTitle(CE.Name, Rs['Id'])) + '</a></td>');
      C := Cols;
      While C <> '' Do
      Begin
        P := Pos(',', C);
        Col := Trim(Copy(C, 1, P - 1));
        C := Copy(C, P + 1, 1000);
        If (Col <> '') And (UpperCase(Col) <> Lf) Then
          Write('<td>' + ShowValue(DbScalar('SELECT FType FROM StdField WHERE EntityId = ' + IntToStr(CE.Id) + ' AND Name = ' + SqlS(Col)),
                DbScalar('SELECT LookupEntity FROM StdField WHERE EntityId = ' + IntToStr(CE.Id) + ' AND Name = ' + SqlS(Col)),
                Rs[Col]) + '</td>');
      End;
      WriteLn('</tr>');
      Rs.Next;
    End;
    Rs.Close;
    If N = 0 Then WriteLn('<tr><td class="empty" colspan="9">Aucun enregistrement lié.</td></tr>');
    WriteLn('</table>');
  End
  Else
  Begin
    { N:N : enregistrements lies, retirer un lien, lier un autre enregistrement }
    Ids := RelIds(R, Ent, RecId);
    WriteLn('<table class="grid" cellspacing="0"><tr><th>' + H(EntityLabel(Oth)) + '</th><th></th></tr>');
    N := 0;
    C := Ids + ',';
    If Ids = '' Then C := '';
    While C <> '' Do
    Begin
      P := Pos(',', C);
      Cid := StrToIntDef(Copy(C, 1, P - 1), 0);
      C := Copy(C, P + 1, 4000);
      If Cid > 0 Then
      Begin
        N := N + 1;
        Write('<tr><td><a href="' + RecordUrl(Oth, Cid) + '">' + H(EntityTitle(Oth, Cid)) + '</a></td><td>');
        If W Then CmdPost('Retirer', SelfUrl + '&act=unlink&rel=' + IntToStr(R.Id) + '&other=' + IntToStr(Cid), 'Retirer ce lien ?');
        WriteLn('</td></tr>');
      End;
    End;
    If N = 0 Then WriteLn('<tr><td class="empty" colspan="2">Aucun lien.</td></tr>');
    WriteLn('</table>');
    T := EntityPickSql(Oth);
    If W And (T <> '') Then
    Begin
      Write('<form class="sub" method="post" action="' + SelfUrl + '&act=link&rel=' + IntToStr(R.Id) + '">' +
            '<input type="hidden" name="csrf" value="' + CsrfToken + '"><select name="other"><option value="0"></option>');
      Rs_Options(T, '');
      WriteLn('</select> <button class="btn" type="submit">Lier</button></form>');
    End;
  End;
End;

Procedure FormSubgrids(Ent : String; FormId, RecId : Integer; SelfUrl : String);
Var Rs : RecordSet; Ids, Lbs, C, L : String; P, Q : Integer;
Begin
  If RecId <= 0 Then Exit;
  Ids := ''; Lbs := '';
  If FormId > 0 Then
    Rs := Db.Query('SELECT RelId, Label FROM StdFormItem WHERE FormId = ' + IntToStr(FormId) + ' AND Kind = ''Sous-liste'' ORDER BY Position')
  Else
    Rs := Db.Query('SELECT Id, Label FROM StdRel WHERE ParentEntity = ' + SqlS(Ent) + ' OR (Kind = ''N:N'' AND ChildEntity = ' + SqlS(Ent) +
                   ') ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    Ids := Ids + IntToStr(Rs[0]) + ',';
    Lbs := Lbs + StrReplace(Rs[1], '|', '/') + '|';
    Rs.Next;
  End;
  Rs.Close;
  While Ids <> '' Do
  Begin
    P := Pos(',', Ids); Q := Pos('|', Lbs);
    C := Copy(Ids, 1, P - 1); L := Copy(Lbs, 1, Q - 1);
    Ids := Copy(Ids, P + 1, 4000); Lbs := Copy(Lbs, Q + 1, 4000);
    SubgridRender(StrToIntDef(C, 0), Ent, RecId, SelfUrl, L);
  End;
End;

Function RelHandle(Ent : String; RecId : Integer; Act, BackUrl : String; Var Err : String) : Boolean;
Begin
  RelHandle := False;
  If (Act <> 'link') And (Act <> 'unlink') Then Exit;
  RelHandle := True;
  If Act = 'link' Then
  Begin
    If RelLink(ParamInt('rel', 0), Ent, RecId, ParamInt('other', 0), Err) Then
    Begin
      Flash('Lien ajouté.');
      Response.Redirect(BackUrl);
    End;
  End
  Else
  Begin
    RelUnlink(ParamInt('rel', 0), Ent, RecId, ParamInt('other', 0));
    Flash('Lien retiré.');
    Response.Redirect(BackUrl);
  End;
End;

{ --- entites standard : champs ajoutes --- }

Function ExtPrepare(SysEnt : String; RecId : Integer; Var E : TEntity; Var ExtId : Integer) : Boolean;
Var X : String; F : Integer;
Begin
  ExtPrepare := False;
  ExtId := 0;
  X := ExtEntityOf(SysEnt);
  If (X = '') Or Not EntityByName(X, E) Or (E.TableName = '') Then Exit;
  If Pos('|REFID|', TableColumns(E.TableName)) = 0 Then Exit;
  If RecId > 0 Then ExtId := StrToIntDef(DbScalar('SELECT Id FROM ' + E.TableName + ' WHERE RefId = ' + IntToStr(RecId)), 0);
  LoadFields(E.Id);
  F := FormPick(SysEnt);
  FormApply(F);
  { RefId n'est jamais saisi }
  If FieldIndex('RefId') > 0 Then Fld[FieldIndex('RefId')].Absent := True;
  RecFixCol := 'RefId';
  If LoadValues(E, ExtId) Then ;
  ExtPrepare := True;
End;

Function ExtValidate(SysEnt : String; RecId : Integer; Var Err : String) : Boolean;
Var E : TEntity; X : Integer;
Begin
  Err := '';
  If Not ExtPrepare(SysEnt, RecId, E, X) Then
  Begin
    ExtValidate := True;
    Exit;
  End;
  ExtValidate := ValidateForm(Err);
  RecFixCol := '';
End;

Procedure ExtSave(SysEnt : String; RecId : Integer);
Var E : TEntity; X : Integer; Err : String;
Begin
  If RecId <= 0 Then Exit;
  If Not ExtPrepare(SysEnt, RecId, E, X) Then Exit;
  RecFixCol := 'RefId'; RecFixVal := IntToStr(RecId);
  If RecordSave(E, X, Err) Then ;
  RecFixCol := ''; RecFixVal := '';
End;

Procedure ExtFields(SysEnt : String; RecId : Integer);
Var E : TEntity; X, F : Integer;
Begin
  If Not ExtPrepare(SysEnt, RecId, E, X) Then Exit;
  { cumuls a jour a l'affichage }
  If (X > 0) And Not IsPost Then
  Begin
    FormulaRecalc(E, X);
    If LoadValues(E, X) Then ;
  End;
  F := FormPick(SysEnt);
  If F = 0 Then Section('Champs ajoutés');
  FormRender(F);
  RecFixCol := '';
End;

Procedure ExtSubgrids(SysEnt : String; RecId : Integer; SelfUrl : String);
Begin
  FormSubgrids(SysEnt, FormPick(SysEnt), RecId, SelfUrl);
End;

Function ExtHasFields(SysEnt : String) : Boolean;
Var E : TEntity; X : String; Ok : Boolean;
Begin
  Ok := False;
  X := ExtEntityOf(SysEnt);
  If (X <> '') And EntityByName(X, E) Then
    If (E.TableName <> '') And (Pos('|REFID|', TableColumns(E.TableName)) > 0) Then
      Ok := Length(TableColumns(E.TableName)) > Length('|ID|REFID|');
  ExtHasFields := Ok;
End;

Procedure ExtBlock(SysEnt : String; RecId : Integer; SelfUrl : String; Edit : Boolean);
Begin
  If (RecId <= 0) Or Not ExtHasFields(SysEnt) Then Exit;
  WriteLn('<h2>Champs ajoutés</h2>');
  FormBegin(SelfUrl + '&act=ext');
  ExtFields(SysEnt, RecId);
  If Edit Then FButtons('Enregistrer', '');
  FormEnd;
End;

Function ExtPost(SysEnt : String; RecId : Integer; Act, BackUrl : String; Var Err : String) : Boolean;
Begin
  ExtPost := Act = 'ext';
  If Act <> 'ext' Then Exit;
  If ExtValidate(SysEnt, RecId, Err) Then
  Begin
    ExtSave(SysEnt, RecId);
    Flash('Champs ajoutés enregistrés.');
    Response.Redirect(BackUrl);
  End;
End;

End.

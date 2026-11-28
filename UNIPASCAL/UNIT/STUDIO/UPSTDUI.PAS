{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - elements d'interface communs aux pages
                du Studio (onglets des sections, choix d'une entite,
                description des types de champs Btrieve).
}

Unit UpStdUi;

Interface

Uses UpCore, UpDb, UpLayout, UpMeta, UpFormul;

Procedure StudioTabs(Current : String);
{ liste des entites : SELECT Id, Label ... }
Procedure EntityPicker(Url : String; Current : Integer);
{ type Btrieve d'un champ du dictionnaire (X$Field.Xe$DataType) }
Function BtrieveType(T, Size, Dec : Integer) : String;
{ options d'une liste deroulante des champs de l'entite : '=|Nom=Libelle|...' }
Function FieldOptions(EntityId : Integer) : String;
{ options des entites : '=|Nom=Libelle|...' }
Function EntityOptions : String;
{ entite choisie par ?ent= (0 si aucune) }
Function CurrentEntity : Integer;
{ champ calcule et cumul : saisies propres (formule et type du resultat ;
  fonction, entite enfant, liaison et valeur du cumul) }
Procedure ComputedInputs(FType, Choices, Lookup : String);
{ ramene ces saisies dans Choices et Lookup selon le type }
Procedure ComputedFromForm(FType : String; Var Choices, Lookup : String);

Implementation

Procedure Tab(Lbl, Url, Key, Current : String);
Begin
  If Key = Current Then Write('<a class="btn pri" href="' + Url + '">' + Lbl + '</a>')
  Else Write('<a class="btn" href="' + Url + '">' + Lbl + '</a>');
End;

Procedure StudioTabs(Current : String);
Begin
  Write('<div class="cmd">');
  Tab('Accueil', '/STUDIO/INDEX.PSP', 'HOME', Current);
  Tab('Tables', '/STUDIO/TABLES/INDEX.PSP', 'TABLES', Current);
  Tab('Entités', '/STUDIO/ENTITIES/INDEX.PSP', 'ENTITIES', Current);
  Tab('Formulaires', '/STUDIO/FORMS/DESIGN.PSP', 'FORMS', Current);
  Tab('Vues', '/STUDIO/VIEWS/INDEX.PSP', 'VIEWS', Current);
  Tab('Flux de travail', '/STUDIO/WORKFLOWS/INDEX.PSP', 'WORKFLOWS', Current);
  Tab('Relations', '/STUDIO/RELATIONSHIPS/INDEX.PSP', 'RELATIONSHIPS', Current);
  Tab('Commandes', '/STUDIO/COMMANDS/INDEX.PSP', 'COMMANDS', Current);
  Tab('Composants', '/STUDIO/COMPONENTS/INDEX.PSP', 'COMPONENTS', Current);
  Tab('Applications', '/STUDIO/APPLICATIONS/INDEX.PSP', 'APPLICATIONS', Current);
  Tab('Thème', '/STUDIO/THEME/INDEX.PSP', 'THEME', Current);
  Tab('Ressources Web', '/STUDIO/RESOURCES/INDEX.PSP', 'RESOURCES', Current);
  Tab('Environnements', '/STUDIO/ENVIRONMENTS/INDEX.PSP', 'ENVIRONMENTS', Current);
  WriteLn('</div>');
End;

Procedure EntityPicker(Url : String; Current : Integer);
Var Rs : RecordSet;
Begin
  Write('<form class="search" method="get" action="' + Url + '">Entité : <select name="ent" onchange="this.form.submit()">');
  Write('<option value="0">(choisir)</option>');
  Rs := Db.Query('SELECT Id, Label FROM StdEntity ORDER BY Label');
  While Not Rs.Eof Do
  Begin
    Write('<option value="' + IntToStr(Rs['Id']) + '"' + IfS(Rs['Id'] = Current, ' selected', '') + '>' + H(Rs['Label']) + '</option>');
    Rs.Next;
  End;
  Rs.Close;
  WriteLn('</select> <button class="btn" type="submit">Ouvrir</button></form>');
End;

Function BtrieveType(T, Size, Dec : Integer) : String;
Var S : String;
Begin
  Case T Of
    0 : S := 'chaîne';
    1 : S := 'entier';
    2 : S := 'réel';
    3 : S := 'date';
    4 : S := 'heure';
    5 : S := 'décimal';
    6 : S := 'monnaie';
    7 : S := 'logique';
    8 : S := 'numérique';
    9 : S := 'réel BASIC';
    10 : S := 'lstring';
    11 : S := 'zstring';
    14 : S := 'entier non signé';
    15 : S := 'AUTOINC';
  Else
    S := 'type ' + IntToStr(T);
  End;
  S := S + ' (' + IntToStr(Size);
  If ((T = 5) Or (T = 8)) And (Dec > 0) Then S := S + ',' + IntToStr(Dec);
  BtrieveType := S + ')';
End;

Function FieldOptions(EntityId : Integer) : String;
Var Rs : RecordSet; S : String;
Begin
  S := '=';
  Rs := Db.Query('SELECT Name, Label FROM StdField WHERE EntityId = ' + IntToStr(EntityId) + ' ORDER BY FormOrder');
  While Not Rs.Eof Do
  Begin
    S := S + '|' + Rs['Name'] + '=' + Rs['Label'];
    Rs.Next;
  End;
  Rs.Close;
  FieldOptions := S;
End;

Function EntityOptions : String;
Var Rs : RecordSet; S : String;
Begin
  S := '=';
  Rs := Db.Query('SELECT Name, Label FROM StdEntity ORDER BY Label');
  While Not Rs.Eof Do
  Begin
    S := S + '|' + Rs['Name'] + '=' + Rs['Label'];
    Rs.Next;
  End;
  Rs.Close;
  EntityOptions := S;
End;

Function CurrentEntity : Integer;
Var Id : Integer;
Begin
  Id := ParamInt('ent', 0);
  If (Id > 0) And (DbCount('StdEntity', 'Id = ' + IntToStr(Id)) = 0) Then Id := 0;
  CurrentEntity := Id;
End;

Procedure ComputedInputs(FType, Choices, Lookup : String);
Var F, C, L, V, Fx, Rt : String;
Begin
  Fx := ''; Rt := 'Décimal'; F := 'SOMME'; C := ''; L := ''; V := '';
  If FType = 'Calculé' Then
  Begin
    Fx := Choices; Rt := Lookup;
  End
  Else If FType = 'Cumul' Then RollupSplit(Choices, F, C, L, V);
  If IsPost Then
  Begin
    Fx := Param('Formula'); Rt := Param('ResultType'); F := Param('RollFunc'); C := Param('RollChild'); L := Param('RollLink');
    V := Param('RollValue');
  End;
  Section('Champ calculé (type Calculé)');
  WriteLn('<tr><td class="lbl">Formule</td><td><textarea name="Formula" rows="3" cols="60">' + H(Fx) + '</textarea><br>' +
          '<span class="hint">Champs de l''entité par leur nom ; opérateurs + - * / &amp; (texte) = &lt;&gt; &lt; &gt; &lt;= &gt;=, ET, OU, NON ; ' +
          'textes entre guillemets ; arguments séparés par ; ou ,. Fonctions : ' + H(FormulaFuncs) + '.</span></td></tr>');
  FSelect('Type du résultat', 'ResultType', FormulaTypes, Rt);
  Section('Cumul des enregistrements liés (type Cumul)');
  FSelect('Fonction', 'RollFunc', RollupFuncs, F);
  FSelect('Entité enfant', 'RollChild', '=|' + SysEntities + '|' + Copy(EntityOptions, 3, 4000), C);
  FText('Champ de l''enfant qui pointe vers ce parent', 'RollLink', L, False);
  FText('Champ à cumuler (sauf COMPTE)', 'RollValue', V, False);
End;

Procedure ComputedFromForm(FType : String; Var Choices, Lookup : String);
Begin
  If FType = 'Calculé' Then
  Begin
    Choices := Trim(Param('Formula')); Lookup := Param('ResultType');
  End
  Else If FType = 'Cumul' Then
  Begin
    Choices := Param('RollFunc') + '|' + Param('RollChild') + '|' + Trim(Param('RollLink')) + '|' + Trim(Param('RollValue'));
    Lookup := '';
  End;
End;

End.

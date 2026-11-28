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

Uses UpCore, UpDb, UpLayout;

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
  Tab('Formulaires', '/STUDIO/FORMS/INDEX.PSP', 'FORMS', Current);
  Tab('Vues', '/STUDIO/VIEWS/INDEX.PSP', 'VIEWS', Current);
  Tab('Flux de travail', '/STUDIO/WORKFLOWS/INDEX.PSP', 'WORKFLOWS', Current);
  Tab('Relations', '/STUDIO/RELATIONSHIPS/INDEX.PSP', 'RELATIONSHIPS', Current);
  Tab('Commandes', '/STUDIO/COMMANDS/INDEX.PSP', 'COMMANDS', Current);
  Tab('Composants', '/STUDIO/COMPONENTS/INDEX.PSP', 'COMPONENTS', Current);
  Tab('Applications', '/STUDIO/APPLICATIONS/INDEX.PSP', 'APPLICATIONS', Current);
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

End.

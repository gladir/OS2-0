{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - environnements, dans l'esprit de ceux de
                Dynamics : plusieurs environnements au nom de son choix
                (PROD, DEV, QA, Pratique...), chacun avec sa propre base
                Btrieve (\SERVER\UNIPASCAL\ENVS\<NOM>), ses ressources Web et
                son theme. Creation : vide, copie complete d'un autre
                environnement, ou copie de la personnalisation seulement
                (sans les donnees) ; modification (libelle, type, couleur,
                description), suppression, passage d'un environnement a
                l'autre (nouvelle connexion) et deploiement de la
                personnalisation de l'environnement courant vers un autre
                (entites et champs fusionnes par leur nom puis republies,
                donnees conservees ; vues, formulaires, flux de travail,
                commandes, relations, composants, applications, ressources
                et theme recopies).
}

Unit UpEnv;

Interface

Uses UpCore, UpDb, UpSchema, UpMeta;

Const
  EnvKinds = 'Production|Bac à sable|Développement|Test|Formation';
  EnvModes = 'vide=Vide (base neuve, utilisateurs et rôles repris)|complet=Copie complète (personnalisation et données)|' +
             'perso=Personnalisation seulement (sans les données)';

{ nom affiche de l'environnement principal (parametre env.name, PROD) }
Function MainEnvName : String;
{ nom d'un environnement ('' : principal) pour l'affichage }
Function EnvDisplay(Name : String) : String;
{ environnements secondaires du registre : 'DEV,QA' }
Function EnvNames : String;
{ libelle, type, couleur et description d'un environnement (registre) }
Procedure EnvInfo(Name : String; Var Lbl, Kind, Color, Desc, Created : String);
{ options d'une liste deroulante : '=PROD (Production)|DEV=DEV (Developpement)' }
Function EnvOptions(WithMain : Boolean) : String;
Function EnvCreate(Name, Lbl, Kind, Color, Desc, Mode, Src : String; Sample : Boolean; Var Report, Err : String) : Boolean;
Function EnvUpdate(Name, Lbl, Kind, Color, Desc : String; Var Err : String) : Boolean;
Function EnvDelete(Name : String; Var Err : String) : Boolean;
{ passe a l'environnement Name : la session est fermee (connexion a refaire
  dans l'autre base) }
Procedure EnvSwitch(Name : String);
{ deploie la personnalisation de l'environnement courant vers Target }
Function EnvDeploy(Target : String; Var Report, Err : String) : Boolean;

Implementation

Var
  MainCn, SC, TC : DatabaseConnection;
  MainOpen : Boolean;
  NumCache, DRep : String;

{ --- registre (base de l'environnement principal) --- }

Procedure OpenMain;
Begin
  If MainOpen Then Exit;
  If CurEnv = '' Then MainCn := Db Else MainCn := Database.Connect('FOLDER=' + MainFolder);
  MainOpen := True;
  MainCn.Execute('CREATE TABLE IF NOT EXISTS SysEnv (Id IDENTITY PRIMARY KEY, Name VARCHAR(12) UNIQUE, Label VARCHAR(60), ' +
                 'Kind VARCHAR(20), Color VARCHAR(7), Description VARCHAR(200), Created CHAR(19), Origin VARCHAR(60)) ' +
                 'USING ''SYSENV.DAT''');
End;

Function MScalar(Sql : String) : String;
Var Rs : RecordSet;
Begin
  OpenMain;
  Rs := MainCn.Query(Sql);
  If Rs.Eof Then MScalar := '' Else MScalar := Rs[0];
  Rs.Close;
End;

Function MainEnvName : String;
Var S : String;
Begin
  S := MScalar('SELECT SValue FROM SysSetting WHERE SKey = ''env.name''');
  If S = '' Then S := 'PROD';
  MainEnvName := S;
End;

Function EnvDisplay(Name : String) : String;
Begin
  If Name = '' Then EnvDisplay := MainEnvName Else EnvDisplay := Name;
End;

Function EnvNames : String;
Var Rs : RecordSet; S : String;
Begin
  OpenMain;
  S := '';
  Rs := MainCn.Query('SELECT Name FROM SysEnv ORDER BY Name');
  While Not Rs.Eof Do
  Begin
    If S <> '' Then S := S + ',';
    S := S + Rs['Name'];
    Rs.Next;
  End;
  Rs.Close;
  EnvNames := S;
End;

Procedure EnvInfo(Name : String; Var Lbl, Kind, Color, Desc, Created : String);
Var Rs : RecordSet;
Begin
  OpenMain;
  Lbl := ''; Kind := ''; Color := ''; Desc := ''; Created := '';
  If Name = '' Then
  Begin
    Lbl := MScalar('SELECT SValue FROM SysSetting WHERE SKey = ''env.label''');
    Kind := MScalar('SELECT SValue FROM SysSetting WHERE SKey = ''env.kind''');
    Color := MScalar('SELECT SValue FROM SysSetting WHERE SKey = ''env.color''');
    Desc := MScalar('SELECT SValue FROM SysSetting WHERE SKey = ''env.desc''');
    If Lbl = '' Then Lbl := 'Production';
    If Kind = '' Then Kind := 'Production';
    Exit;
  End;
  Rs := MainCn.Query('SELECT * FROM SysEnv WHERE Name = ' + SqlS(Name));
  If Not Rs.Eof Then
  Begin
    Lbl := Rs['Label']; Kind := Rs['Kind']; Color := Rs['Color']; Desc := Rs['Description']; Created := Rs['Created'];
  End;
  Rs.Close;
End;

Function EnvOptions(WithMain : Boolean) : String;
Var S, L, N, Lb, K, C, D, Cr : String; P : Integer;
Begin
  S := '';
  If WithMain Then
  Begin
    EnvInfo('', Lb, K, C, D, Cr);
    S := '=' + MainEnvName + ' (' + Lb + ')';
  End;
  L := EnvNames;
  If L <> '' Then L := L + ',';
  While L <> '' Do
  Begin
    P := Pos(',', L);
    N := Copy(L, 1, P - 1);
    L := Copy(L, P + 1, 1000);
    EnvInfo(N, Lb, K, C, D, Cr);
    If S <> '' Then S := S + '|';
    S := S + N + '=' + N + ' (' + Lb + ')';
  End;
  EnvOptions := S;
End;

{ couleur par defaut du bandeau selon le type }
Function KindColor(Kind : String) : String;
Begin
  If Kind = 'Production' Then KindColor := '#107c10'
  Else If Kind = 'Développement' Then KindColor := '#0078d4'
  Else If Kind = 'Test' Then KindColor := '#8764b8'
  Else If Kind = 'Formation' Then KindColor := '#ca5010'
  Else KindColor := '#c19c00';
End;

Function ColorOk(C : String) : Boolean;
Var K : Integer; Ok : Boolean;
Begin
  Ok := (Length(C) = 7) And (Copy(C, 1, 1) = '#');
  For K := 2 To Length(C) Do
    If Pos(LowerCase(Copy(C, K, 1)), '0123456789abcdef') = 0 Then Ok := False;
  ColorOk := Ok;
End;

{ parametres env.* dans la base de l'environnement (bandeau des pages) }
Procedure PutEnvSettings(Cn : DatabaseConnection; Disp, Lbl, Kind, Color, Desc : String);
Var K, V : String; N : Integer;
Begin
  For N := 1 To 5 Do
  Begin
    If N = 1 Then
    Begin
      K := 'env.label'; V := Lbl;
    End
    Else If N = 2 Then
    Begin
      K := 'env.kind'; V := Kind;
    End
    Else If N = 3 Then
    Begin
      K := 'env.color'; V := Color;
    End
    Else If N = 4 Then
    Begin
      K := 'env.desc'; V := Clip(Desc, 200);
    End
    Else
    Begin
      { pastille du bandeau des pages (lien vers le choix de l'environnement) }
      K := 'env.top';
      V := '<a class="env" href="/ENV.PSP" style="background: ' + Color + '" title="' + H(Kind) + '">' + H(Disp) +
           IfS(Lbl <> Disp, ' &middot; ' + H(Clip(Lbl, 40)), '') + '</a>';
    End;
    Cn.Execute('DELETE FROM SysSetting WHERE SKey = ' + SqlS(K));
    Cn.Execute('INSERT INTO SysSetting (SKey, SValue) VALUES (' + SqlS(K) + ', ' + SqlS(V) + ')');
  End;
End;

Function CheckInfo(Var Lbl, Kind, Color : String; Var Err : String) : Boolean;
Begin
  Err := '';
  If Kind = '' Then Kind := 'Bac à sable';
  If Pos('|' + Kind + '|', '|' + EnvKinds + '|') = 0 Then Err := 'Type d''environnement inconnu.'
  Else If Trim(Lbl) = '' Then Err := 'Le libellé est obligatoire.';
  If Color = '' Then Color := KindColor(Kind);
  Color := LowerCase(Trim(Color));
  If (Err = '') And Not ColorOk(Color) Then Err := 'Couleur #RRGGBB attendue.';
  CheckInfo := Err = '';
End;

{ --- copie de fichiers --- }

{ copie les fichiers d'un dossier (pas les sous-dossiers) ; N : nombre }
Function CopyDir(FromDir, ToDir : String; Var N : Integer) : Boolean;
Var L, F : String; P : Integer; Ok : Boolean;
Begin
  Ok := True; N := 0;
  If MakeDir(ToDir) Then ;
  L := ListFiles(FromDir);
  L := Copy(L, 2, Length(L));
  While L <> '' Do
  Begin
    P := Pos('|', L);
    F := Copy(L, 1, P - 1);
    L := Copy(L, P + 1, Length(L));
    If (F <> '') And (Copy(F, 1, 1) <> '~') Then
    Begin
      If CopyFile(FromDir + '\' + F, ToDir + '\' + F) Then N := N + 1 Else Ok := False;
    End;
  End;
  CopyDir := Ok;
End;

Procedure ClearDir(Dir : String);
Var L, F : String; P : Integer;
Begin
  L := ListFiles(Dir);
  L := Copy(L, 2, Length(L));
  While L <> '' Do
  Begin
    P := Pos('|', L);
    F := Copy(L, 1, P - 1);
    L := Copy(L, P + 1, Length(L));
    If F <> '' Then
      If DeleteFile(Dir + '\' + F) Then ;
  End;
End;

{ dossier des ressources sur le disque (chemin du site, sans / final) }
Function ResDisk(Env : String) : String;
Var D : String;
Begin
  D := EnvResDir(Env);
  ResDisk := Copy(D, 1, Length(D) - 1);
End;

{ theme : adresses des ressources et de la feuille d'un environnement vers un autre }
Function MoveRefs(S, FromEnv, ToEnv : String) : String;
Begin
  S := StrReplace(S, EnvThemeFile(FromEnv), EnvThemeFile(ToEnv));
  S := StrReplace(S, '"' + EnvResDir(FromEnv), '"' + EnvResDir(ToEnv));
  MoveRefs := S;
End;

{ --- creation, modification, suppression, passage --- }

Function EnvCreate(Name, Lbl, Kind, Color, Desc, Mode, Src : String; Sample : Boolean; Var Report, Err : String) : Boolean;
Var Cn, Old : DatabaseConnection; Log, F, Th, T : String; N, K : Integer; Rs : RecordSet;
Begin
  EnvCreate := False;
  Err := ''; Report := '';
  Name := UpperCase(Trim(Name));
  If Not CheckInfo(Lbl, Kind, Color, Err) Then Exit;
  If (Length(Name) < 2) Or (Length(Name) > 12) Then Err := 'Nom : 2 à 12 lettres, chiffres ou _ (exemple : DEV, QA, PRATIQUE).'
  Else
    For K := 1 To Length(Name) Do
      If Pos(Copy(Name, K, 1), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_') = 0 Then
        Err := 'Nom : 2 à 12 lettres, chiffres ou _ (exemple : DEV, QA, PRATIQUE).';
  If (Err = '') And ((Name = MainEnvName) Or EnvExists(Name) Or (Pos(',' + Name + ',', ',' + EnvNames + ',') > 0)) Then
    Err := 'Un environnement porte déjà ce nom.';
  If (Err = '') And (Mode <> 'vide') And (Mode <> 'complet') And (Mode <> 'perso') Then Err := 'Choisissez le contenu du nouvel environnement.';
  If (Err = '') And (Mode <> 'vide') And Not EnvExists(Src) Then Err := 'Environnement source inconnu.';
  If Err <> '' Then Exit;
  F := EnvFolder(Name);
  { dossier ENVS (sans separateur final) puis celui de l'environnement }
  T := ParentDir(F);
  If MakeDir(Copy(T, 1, Length(T) - 1)) Then ;
  If Not MakeDir(F) Then
  Begin
    Err := 'Le dossier ' + F + ' n''a pas pu être créé.';
    Exit;
  End;
  Old := Db;
  If Mode = 'vide' Then
  Begin
    { base neuve : tables, roles et parametres ; puis les roles et les
      utilisateurs de l'environnement courant (memes connexions) }
    Cn := Database.Connect('FOLDER=' + F);
    Db := Cn;
    Log := '';
    SchemaInstall(Log);
    Db := Old;
    Cn.Execute('DELETE FROM SecRole');
    Rs := Old.Query('SELECT * FROM SecRole ORDER BY Id');
    While Not Rs.Eof Do
    Begin
      Cn.Execute('INSERT INTO SecRole (Id, Name, Description, Privs) VALUES (' + IntToStr(Rs['Id']) + ', ' + SqlS(Rs['Name']) + ', ' +
                 SqlS(Rs['Description']) + ', ' + SqlS(Rs['Privs']) + ')');
      Rs.Next;
    End;
    Rs.Close;
    N := 0;
    Rs := Old.Query('SELECT * FROM SecUser ORDER BY Id');
    While Not Rs.Eof Do
    Begin
      Cn.Execute('INSERT INTO SecUser (Id, Login, FullName, Email, RoleId, Salt, PassHash, Active, FailCount, LockedUntil, Created) ' +
                 'VALUES (' + IntToStr(Rs['Id']) + ', ' + SqlS(Rs['Login']) + ', ' + SqlS(Rs['FullName']) + ', ' +
                 SqlS(Rs['Email']) + ', ' + IntToStr(Rs['RoleId']) + ', ' + SqlS(Rs['Salt']) + ', ' + SqlS(Rs['PassHash']) + ', ' +
                 IntToStr(Rs['Active']) + ', 0, '''', ' + SqlS(NowIso) + ')');
      N := N + 1;
      Rs.Next;
    End;
    Rs.Close;
    T := DbScalar('SELECT SValue FROM SysSetting WHERE SKey = ''company.name''');
    Cn.Execute('UPDATE SysSetting SET SValue = ' + SqlS(T) + ' WHERE SKey = ''company.name''');
    If Sample Then
    Begin
      Db := Cn;
      SchemaSampleData(Log);
      Db := Old;
    End;
    Report := 'base neuve, ' + IntToStr(N) + ' utilisateur(s) repris' + IfS(Sample, ', données d''exemple', '');
  End
  Else
  Begin
    { copie des fichiers Btrieve de la source, puis des ressources Web }
    If Not CopyDir(EnvFolder(Src), F, N) Then
    Begin
      Err := 'La copie de la base de ' + EnvDisplay(Src) + ' a échoué.';
      ClearDir(F);
      Exit;
    End;
    Report := IntToStr(N) + ' fichiers Btrieve copiés de ' + EnvDisplay(Src);
    If MakeDir('/RES') Then ;
    If CopyDir(ResDisk(Src), ResDisk(Name), K) Then ;
    If K > 0 Then Report := Report + ', ' + IntToStr(K) + ' ressource(s) Web';
    Cn := Database.Connect('FOLDER=' + F);
    { theme : sa feuille et ses adresses suivent le nouvel environnement }
    Th := ReadTextFile(EnvThemeFile(Src));
    If Th <> '' Then
      If WriteTextFile(EnvThemeFile(Name), Th) Then ;
    Rs := Cn.Query('SELECT SKey, SValue FROM SysSetting WHERE SKey = ''theme.head'' OR SKey = ''theme.top''');
    While Not Rs.Eof Do
    Begin
      Cn.Execute('UPDATE SysSetting SET SValue = ' + SqlS(MoveRefs(Rs['SValue'], Src, Name)) + ' WHERE SKey = ' + SqlS(Rs['SKey']));
      Rs.Next;
    End;
    Rs.Close;
    If Mode = 'perso' Then
    Begin
      { personnalisation seulement : les donnees d'affaires sont videes }
      T := 'CrmAccount|CrmContact|CrmLead|CrmOpportunity|CrmActivity|SalProduct|SalOrder|SalOrderLine|FinInvoice|FinPayment|' +
           'InvStock|InvMove|SysAudit|';
      Rs := Cn.Query('SELECT TableName FROM StdEntity WHERE TableName <> ''''');
      While Not Rs.Eof Do
      Begin
        T := T + Rs['TableName'] + '|';
        Rs.Next;
      End;
      Rs.Close;
      Rs := Cn.Query('SELECT AssocTable FROM StdRel WHERE Kind = ''N:N'' AND AssocTable <> ''''');
      While Not Rs.Eof Do
      Begin
        T := T + Rs['AssocTable'] + '|';
        Rs.Next;
      End;
      Rs.Close;
      N := 0;
      While T <> '' Do
      Begin
        K := Pos('|', T);
        Cn.Execute('DELETE FROM ' + Copy(T, 1, K - 1));
        T := Copy(T, K + 1, Length(T));
        N := N + 1;
      End;
      Cn.Execute('DELETE FROM SysSetting WHERE SKey LIKE ''cnt.%''');
      Report := Report + ', données de ' + IntToStr(N) + ' tables vidées (personnalisation seulement)';
    End;
  End;
  PutEnvSettings(Cn, Name, Lbl, Kind, Color, Desc);
  Cn.Execute('UPDATE SysSetting SET SValue = ' + SqlS(Name) + ' WHERE SKey = ''env.name''');
  OpenMain;
  MainCn.Execute('INSERT INTO SysEnv (Name, Label, Kind, Color, Description, Created, Origin) VALUES (' + SqlS(Name) + ', ' +
                 SqlS(Lbl) + ', ' + SqlS(Kind) + ', ' + SqlS(Color) + ', ' + SqlS(Clip(Desc, 200)) + ', ' + SqlS(NowIso) + ', ' +
                 SqlS(IfS(Mode = 'vide', 'vide', Mode + ' de ' + EnvDisplay(Src))) + ')');
  Audit('SysEnv', 0, 'Création', Name + ' (' + Kind + ') : ' + Report);
  EnvCreate := True;
End;

Function EnvUpdate(Name, Lbl, Kind, Color, Desc : String; Var Err : String) : Boolean;
Var Cn : DatabaseConnection;
Begin
  EnvUpdate := False;
  If Not CheckInfo(Lbl, Kind, Color, Err) Then Exit;
  If Not EnvExists(Name) Then
  Begin
    Err := 'Environnement inconnu.';
    Exit;
  End;
  OpenMain;
  If Name = '' Then
  Begin
    PutEnvSettings(MainCn, MainEnvName, Lbl, Kind, Color, Desc);
  End
  Else
  Begin
    MainCn.Execute('UPDATE SysEnv SET Label = ' + SqlS(Lbl) + ', Kind = ' + SqlS(Kind) + ', Color = ' + SqlS(Color) +
                   ', Description = ' + SqlS(Clip(Desc, 200)) + ' WHERE Name = ' + SqlS(Name));
    If Name = CurEnv Then Cn := Db Else Cn := Database.Connect('FOLDER=' + EnvFolder(Name));
    PutEnvSettings(Cn, Name, Lbl, Kind, Color, Desc);
  End;
  Audit('SysEnv', 0, 'Modification', EnvDisplay(Name) + ' : ' + Lbl + ' (' + Kind + ')');
  EnvUpdate := True;
End;

Function EnvDelete(Name : String; Var Err : String) : Boolean;
Begin
  EnvDelete := False;
  Err := '';
  If Name = '' Then Err := 'L''environnement principal ne peut pas être supprimé.'
  Else If Name = CurEnv Then Err := 'Passez d''abord à un autre environnement : celui-ci est ouvert.'
  Else If Pos(',' + Name + ',', ',' + EnvNames + ',') = 0 Then Err := 'Environnement inconnu.';
  If Err <> '' Then Exit;
  ClearDir(EnvFolder(Name));
  ClearDir(ResDisk(Name));
  If DeleteFile(EnvThemeFile(Name)) Then ;
  OpenMain;
  MainCn.Execute('DELETE FROM SysEnv WHERE Name = ' + SqlS(Name));
  Audit('SysEnv', 0, 'Suppression', Name);
  EnvDelete := True;
End;

Procedure EnvSwitch(Name : String);
Begin
  If Not EnvExists(Name) Then Name := '';
  Audit('SysEnv', 0, 'Environnement', EnvDisplay(CurEnv) + ' -> ' + EnvDisplay(Name));
  Session('uid') := '';
  Session('csrf') := '';
  Session('env') := Name;
End;

{ --- deploiement de la personnalisation --- }

{ la colonne est-elle numerique (dictionnaire de la base source) ? }
Function IsNum(Table, Col : String) : Boolean;
Var K : String;
Begin
  K := '|' + UpperCase(Table + '.' + Col) + '=';
  If Pos(K, NumCache) = 0 Then NumCache := NumCache + Copy(K, 2, 200) + IfS(ColumnNumeric(Table, Col), '1', '0') + '|';
  IsNum := Pos(K + '1|', NumCache) > 0;
End;

{ valeur Repl d'une colonne ('|COL=valeur|' ; '' : absente) }
Function ReplOf(Repl, Col : String; Var V : String) : Boolean;
Var P : Integer; R : String;
Begin
  ReplOf := False;
  P := Pos('|' + UpperCase(Col) + '=', UpperCase(Repl));
  If P = 0 Then Exit;
  R := Copy(Repl, P + Length(Col) + 2, 1000);
  V := Copy(R, 1, Pos('|', R) - 1);
  ReplOf := True;
End;

{ recopie la ligne courante de Rs dans Table de la cible (sans Id) ;
  Repl : colonnes remplacees '|EntityId=12|' (valeurs SQL) ; rend l'Id }
Function CopyRow(Rs : RecordSet; Table, Repl : String) : Integer;
Var K : Integer; Nm, V, Cols, Vals : String;
Begin
  Cols := ''; Vals := '';
  For K := 0 To Rs.FieldCount - 1 Do
  Begin
    Nm := Rs.FieldName(K);
    If UpperCase(Nm) <> 'ID' Then
    Begin
      If Not ReplOf(Repl, Nm, V) Then
      Begin
        If IsNum(Table, Nm) Then V := SqlN(NumOf(Rs[K])) Else V := SqlS(Rs[K]);
      End;
      If Cols <> '' Then
      Begin
        Cols := Cols + ', '; Vals := Vals + ', ';
      End;
      Cols := Cols + Nm; Vals := Vals + V;
    End;
  End;
  TC.Execute('INSERT INTO ' + Table + ' (' + Cols + ') VALUES (' + Vals + ')');
  CopyRow := TC.LastInsertId;
End;

{ correspondance d'identifiants '|source:cible|' }
Function MapGet(M : String; Id : Integer) : Integer;
Var P : Integer; R : String;
Begin
  MapGet := 0;
  P := Pos('|' + IntToStr(Id) + ':', M);
  If P = 0 Then Exit;
  R := Copy(M, P + Length(IntToStr(Id)) + 2, 20);
  MapGet := StrToIntDef(Copy(R, 1, Pos('|', R) - 1), 0);
End;

Function TScalar(Sql : String) : String;
Var Rs : RecordSet;
Begin
  Rs := TC.Query(Sql);
  If Rs.Eof Then TScalar := '' Else TScalar := Rs[0];
  Rs.Close;
End;

Function EnvDeploy(Target : String; Var Report, Err : String) : Boolean;
Var Rs, R2, Ft : RecordSet; TE : TEntity; EMap, WMap, RMap, FMap, Ents, C, Nm, Rep2, E2, Th : String;
    Sid, Tid, P, NEnt, NNew, NFld, NPub, NKeep, K, Fid : Integer; Struct : Boolean;
Begin
  EnvDeploy := False;
  Err := ''; Report := '';
  If Target = CurEnv Then Err := 'Choisissez un autre environnement que celui-ci.'
  Else If Not EnvExists(Target) Then Err := 'Environnement cible inconnu.';
  If Err <> '' Then Exit;
  SC := Db;
  TC := Database.Connect('FOLDER=' + EnvFolder(Target));
  NumCache := '|'; DRep := '';
  { la cible a-t-elle les tables du Studio ? (base plus ancienne) }
  Db := TC;
  If Setting('schema.studio2', '') = '' Then
  Begin
    Db := SC;
    Err := 'Ouvrez d''abord une page de ' + EnvDisplay(Target) + ' pour mettre sa base à jour.';
    Exit;
  End;
  Db := SC;
  EMap := '|'; WMap := '|'; RMap := '|'; FMap := '|';
  NEnt := 0; NNew := 0; NFld := 0; NPub := 0;
  { 1. entites : creees au besoin, champs ajoutes ou mis a jour par leur nom }
  Ents := '';
  Rs := SC.Query('SELECT Id FROM StdEntity ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    Ents := Ents + IntToStr(Rs['Id']) + ',';
    Rs.Next;
  End;
  Rs.Close;
  While Ents <> '' Do
  Begin
    P := Pos(',', Ents);
    Sid := StrToIntDef(Copy(Ents, 1, P - 1), 0);
    Ents := Copy(Ents, P + 1, Length(Ents));
    Rs := SC.Query('SELECT * FROM StdEntity WHERE Id = ' + IntToStr(Sid));
    Nm := Rs['Name'];
    Db := TC;
    If Not EntityByName(Nm, TE) Then
    Begin
      TE.Name := Nm; TE.Label_ := Rs['Label']; TE.PluralLabel := Rs['PluralLabel']; TE.AppName := Rs['AppName'];
      If EntityCreate(TE, E2) Then ;
      If EntityByName(Nm, TE) Then ;
      NNew := NNew + 1;
    End
    Else
      TC.Execute('UPDATE StdEntity SET Label = ' + SqlS(Rs['Label']) + ', PluralLabel = ' + SqlS(Rs['PluralLabel']) + ', AppName = ' +
                 SqlS(Rs['AppName']) + ' WHERE Id = ' + IntToStr(TE.Id));
    Db := SC;
    Rs.Close;
    If TE.Id > 0 Then
    Begin
      NEnt := NEnt + 1;
      EMap := EMap + IntToStr(Sid) + ':' + IntToStr(TE.Id) + '|';
      Struct := TE.TableName = '';
      Rs := SC.Query('SELECT * FROM StdField WHERE EntityId = ' + IntToStr(Sid) + ' ORDER BY FormOrder');
      While Not Rs.Eof Do
      Begin
        Ft := TC.Query('SELECT * FROM StdField WHERE EntityId = ' + IntToStr(TE.Id) + ' AND Name = ' + SqlS(Rs['Name']));
        If Ft.Eof Then
        Begin
          Ft.Close;
          K := CopyRow(Rs, 'StdField', '|EntityId=' + IntToStr(TE.Id) + '|');
          Struct := True;
          NFld := NFld + 1;
        End
        Else
        Begin
          If (Ft['FType'] <> Rs['FType']) Or (Ft['Size'] <> Rs['Size']) Or (Ft['LookupEntity'] <> Rs['LookupEntity']) Then Struct := True;
          If (Ft['Choices'] <> Rs['Choices']) And FieldComputed(Rs['FType']) Then Struct := True;
          TC.Execute('UPDATE StdField SET Label = ' + SqlS(Rs['Label']) + ', FType = ' + SqlS(Rs['FType']) + ', Size = ' +
                     IntToStr(Rs['Size']) + ', Required = ' + IntToStr(Rs['Required']) + ', Choices = ' + SqlS(Rs['Choices']) +
                     ', LookupEntity = ' + SqlS(Rs['LookupEntity']) + ', FormOrder = ' + IntToStr(Rs['FormOrder']) + ', InList = ' +
                     IntToStr(Rs['InList']) + ', Section = ' + SqlS(Rs['Section']) + ' WHERE Id = ' + IntToStr(Ft['Id']));
          Ft.Close;
        End;
        Rs.Next;
      End;
      Rs.Close;
      { publiee dans la source : la cible est republiee si sa structure change
        (donnees recopiees et converties) }
      If Struct And (DbCount('StdEntity', 'Id = ' + IntToStr(Sid) + ' AND Published = 1') > 0) Then
      Begin
        Db := TC;
        If EntityPublishEx(TE.Id, '', '', Rep2, E2) Then NPub := NPub + 1
        Else DRep := DRep + ' ' + Nm + ' : ' + E2;
        Db := SC;
      End;
    End;
  End;
  { 2. extensions des entites standard }
  Rs := SC.Query('SELECT * FROM StdExt');
  While Not Rs.Eof Do
  Begin
    If TScalar('SELECT Id FROM StdExt WHERE SysEntity = ' + SqlS(Rs['SysEntity'])) = '' Then K := CopyRow(Rs, 'StdExt', '|');
    Rs.Next;
  End;
  Rs.Close;
  { 3. relations : fusionnees par leur nom (tables d'association et liens de la cible conserves) }
  Rs := SC.Query('SELECT * FROM StdRel ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    Tid := StrToIntDef(TScalar('SELECT Id FROM StdRel WHERE Name = ' + SqlS(Rs['Name'])), 0);
    If Tid > 0 Then
      TC.Execute('UPDATE StdRel SET Kind = ' + SqlS(Rs['Kind']) + ', ParentEntity = ' + SqlS(Rs['ParentEntity']) + ', ChildEntity = ' +
                 SqlS(Rs['ChildEntity']) + ', FieldName = ' + SqlS(Rs['FieldName']) + ', OnDelete = ' + SqlS(Rs['OnDelete']) +
                 ', Label = ' + SqlS(Rs['Label']) + ' WHERE Id = ' + IntToStr(Tid))
    Else
    Begin
      Tid := CopyRow(Rs, 'StdRel', '|AssocTable=''''|');
      If Rs['Kind'] = 'N:N' Then
      Begin
        C := 'XR' + IntToStr(Tid);
        TC.Execute('CREATE TABLE IF NOT EXISTS ' + C + ' (Id IDENTITY PRIMARY KEY, AId INTEGER, BId INTEGER) USING ' + SqlS(C + '.DAT'));
        TC.Execute('UPDATE StdRel SET AssocTable = ' + SqlS(C) + ' WHERE Id = ' + IntToStr(Tid));
      End;
    End;
    RMap := RMap + IntToStr(Rs['Id']) + ':' + IntToStr(Tid) + '|';
    Rs.Next;
  End;
  Rs.Close;
  { 4. par entite : vues, dispositions simples, flux de travail (remplaces) }
  C := Copy(EMap, 2, Length(EMap));
  While C <> '' Do
  Begin
    P := Pos('|', C);
    Nm := Copy(C, 1, P - 1);
    C := Copy(C, P + 1, Length(C));
    Sid := StrToIntDef(Copy(Nm, 1, Pos(':', Nm) - 1), 0);
    Tid := StrToIntDef(Copy(Nm, Pos(':', Nm) + 1, 20), 0);
    TC.Execute('DELETE FROM StdView WHERE EntityId = ' + IntToStr(Tid));
    TC.Execute('DELETE FROM StdForm WHERE EntityId = ' + IntToStr(Tid));
    TC.Execute('DELETE FROM StdWorkflow WHERE EntityId = ' + IntToStr(Tid));
    Rs := SC.Query('SELECT * FROM StdView WHERE EntityId = ' + IntToStr(Sid));
    While Not Rs.Eof Do
    Begin
      K := CopyRow(Rs, 'StdView', '|EntityId=' + IntToStr(Tid) + '|');
      Rs.Next;
    End;
    Rs.Close;
    Rs := SC.Query('SELECT * FROM StdForm WHERE EntityId = ' + IntToStr(Sid));
    While Not Rs.Eof Do
    Begin
      K := CopyRow(Rs, 'StdForm', '|EntityId=' + IntToStr(Tid) + '|');
      Rs.Next;
    End;
    Rs.Close;
    Rs := SC.Query('SELECT * FROM StdWorkflow WHERE EntityId = ' + IntToStr(Sid));
    While Not Rs.Eof Do
    Begin
      K := CopyRow(Rs, 'StdWorkflow', '|EntityId=' + IntToStr(Tid) + '|Runs=0|');
      WMap := WMap + IntToStr(Rs['Id']) + ':' + IntToStr(K) + '|';
      Rs.Next;
    End;
    Rs.Close;
  End;
  { 5. commandes, composants, applications, formulaires concus : remplaces }
  TC.Execute('DELETE FROM StdCommand');
  Rs := SC.Query('SELECT * FROM StdCommand ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    K := CopyRow(Rs, 'StdCommand', '|WorkflowId=' + IntToStr(MapGet(WMap, Rs['WorkflowId'])) + '|');
    Rs.Next;
  End;
  Rs.Close;
  TC.Execute('DELETE FROM StdComponent');
  Rs := SC.Query('SELECT * FROM StdComponent ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    K := CopyRow(Rs, 'StdComponent', '|ViewId=0|');
    Rs.Next;
  End;
  Rs.Close;
  TC.Execute('DELETE FROM StdApp');
  Rs := SC.Query('SELECT * FROM StdApp ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    K := CopyRow(Rs, 'StdApp', '|');
    Rs.Next;
  End;
  Rs.Close;
  TC.Execute('DELETE FROM StdFormItem');
  TC.Execute('DELETE FROM StdFormDef');
  Rs := SC.Query('SELECT * FROM StdFormDef ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    Fid := CopyRow(Rs, 'StdFormDef', '|');
    R2 := SC.Query('SELECT * FROM StdFormItem WHERE FormId = ' + IntToStr(Rs['Id']) + ' ORDER BY Position');
    While Not R2.Eof Do
    Begin
      K := CopyRow(R2, 'StdFormItem', '|FormId=' + IntToStr(Fid) + '|RelId=' + IntToStr(MapGet(RMap, R2['RelId'])) + '|');
      R2.Next;
    End;
    R2.Close;
    Rs.Next;
  End;
  Rs.Close;
  { 6. ressources Web (fichiers et liste) et theme }
  TC.Execute('DELETE FROM StdResource');
  Rs := SC.Query('SELECT * FROM StdResource ORDER BY Id');
  While Not Rs.Eof Do
  Begin
    K := CopyRow(Rs, 'StdResource', '|');
    Rs.Next;
  End;
  Rs.Close;
  If MakeDir('/RES') Then ;
  ClearDir(ResDisk(Target));
  If CopyDir(ResDisk(CurEnv), ResDisk(Target), K) Then ;
  TC.Execute('DELETE FROM SysSetting WHERE SKey LIKE ''theme.%''');
  Rs := SC.Query('SELECT SKey, SValue FROM SysSetting WHERE SKey LIKE ''theme.%''');
  While Not Rs.Eof Do
  Begin
    TC.Execute('INSERT INTO SysSetting (SKey, SValue) VALUES (' + SqlS(Rs['SKey']) + ', ' +
               SqlS(MoveRefs(Rs['SValue'], CurEnv, Target)) + ')');
    Rs.Next;
  End;
  Rs.Close;
  Th := ReadTextFile(EnvThemeFile(CurEnv));
  If Th <> '' Then
  Begin
    If WriteTextFile(EnvThemeFile(Target), Th) Then ;
  End
  Else If DeleteFile(EnvThemeFile(Target)) Then ;
  { 7. formules : valeurs recalculees dans la cible }
  Db := TC;
  C := Copy(EMap, 2, Length(EMap));
  While C <> '' Do
  Begin
    P := Pos('|', C);
    Nm := Copy(C, 1, P - 1);
    C := Copy(C, P + 1, Length(C));
    If EntityLoad(StrToIntDef(Copy(Nm, Pos(':', Nm) + 1, 20), 0), TE) Then FormulaRecalcAll(TE);
  End;
  NKeep := DbCount('StdEntity', '') - NEnt;
  Audit('SysEnv', 0, 'Déploiement reçu', 'personnalisation de ' + EnvDisplay(CurEnv));
  Db := SC;
  Report := IntToStr(NEnt) + ' entité(s) (' + IntToStr(NNew) + ' nouvelle(s), ' + IntToStr(NFld) + ' champ(s) ajouté(s), ' +
            IntToStr(NPub) + ' republiée(s), données conservées)' +
            IfS(NKeep > 0, ', ' + IntToStr(NKeep) + ' entité(s) propres à ' + EnvDisplay(Target) + ' conservées', '') +
            ' ; vues, formulaires, flux de travail, commandes, relations, composants, applications, ressources Web et thème recopiés';
  If DRep <> '' Then Report := Report + ' ; à revoir :' + DRep;
  Audit('SysEnv', 0, 'Déploiement', EnvDisplay(CurEnv) + ' -> ' + EnvDisplay(Target) + ' : ' + Clip(Report, 150));
  EnvDeploy := True;
End;

Initialization
  MainOpen := False; NumCache := '|'; DRep := '';
End.

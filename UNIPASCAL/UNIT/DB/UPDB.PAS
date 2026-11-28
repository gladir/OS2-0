{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - acces aux donnees : base Btrieve locale du
                dossier \SERVER\UNIPASCAL\DB, journal d'audit, parametres,
                numeros de documents.
}

Unit UpDb;

Interface

Uses UpCore;

Var
  Db : DatabaseConnection;

{ dossier de la base : \SERVER\UNIPASCAL\DB (deux niveaux au-dessus de
  cette unite, qui est dans UNIT\DB) pour l'environnement principal,
  \SERVER\UNIPASCAL\ENVS\<NOM> pour un autre environnement (DEV, QA...) }
Function DbFolder : String;
{ environnements : dossier de la base d'un environnement ('' : principal) }
Function EnvFolder(Name : String) : String;
{ base de l'environnement principal (registre des environnements) }
Function MainFolder : String;
{ l'environnement existe-t-il (base installee) ? }
Function EnvExists(Name : String) : Boolean;
{ ressources Web et theme de l'environnement Name : /RES/ ou /RES/<NOM>/,
  /SHARED/THEME.CSS ou /SHARED/THEME_<NOM>.CSS }
Function EnvResDir(Name : String) : String;
Function EnvThemeFile(Name : String) : String;
Function DbInstalled : Boolean;
Function DbExec(Sql : String) : Integer;
Function DbQuery(Sql : String) : RecordSet;
{ premiere colonne de la premiere ligne ('' : aucune) }
Function DbScalar(Sql : String) : String;
Function DbCount(Table, Where : String) : Integer;
Function DbLastId : Integer;
{ journal d'audit : qui, quand, quoi }
Procedure Audit(Entity : String; Id : Integer; Action, Detail : String);
Function Setting(Key, Def : String) : String;
Procedure SetSetting(Key, Value : String);
{ numero de document suivant : NextNumber('ORDER', 'CMD-') -> CMD-000012 }
Function NextNumber(Key, Prefix : String) : String;
{ utilisateur courant (rempli par UpSec) pour l'audit }
Var
  DbUserId : Integer;
  { environnement de la session ('' : principal) }
  CurEnv : String;

Implementation

Function MainFolder : String;
Begin
  MainFolder := ParentDir(ParentDir(SourceDir)) + 'DB';
End;

Function EnvFolder(Name : String) : String;
Begin
  If Name = '' Then EnvFolder := MainFolder
  Else EnvFolder := ParentDir(ParentDir(SourceDir)) + 'ENVS\' + Name;
End;

Function DbFolder : String;
Begin
  DbFolder := EnvFolder(CurEnv);
End;

Function EnvNameOk(Name : String) : Boolean;
Var K : Integer; C : String; Ok : Boolean;
Begin
  Ok := (Length(Name) >= 2) And (Length(Name) <= 12);
  For K := 1 To Length(Name) Do
  Begin
    C := Copy(Name, K, 1);
    If Not (((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (C = '_')) Then Ok := False;
  End;
  EnvNameOk := Ok;
End;

Function EnvExists(Name : String) : Boolean;
Begin
  If Name = '' Then EnvExists := True
  Else EnvExists := EnvNameOk(Name) And FileExists(EnvFolder(Name) + '\SYSSET.DAT');
End;

Function EnvResDir(Name : String) : String;
Begin
  If Name = '' Then EnvResDir := '/RES/' Else EnvResDir := '/RES/' + Name + '/';
End;

Function EnvThemeFile(Name : String) : String;
Begin
  If Name = '' Then EnvThemeFile := '/SHARED/THEME.CSS' Else EnvThemeFile := '/SHARED/THEME_' + Name + '.CSS';
End;

Function DbInstalled : Boolean;
Begin
  DbInstalled := FileExists(DbFolder + '\SYSSET.DAT');
End;

Function DbExec(Sql : String) : Integer;
Begin
  DbExec := Db.Execute(Sql);
End;

Function DbQuery(Sql : String) : RecordSet;
Begin
  DbQuery := Db.Query(Sql);
End;

Function DbScalar(Sql : String) : String;
Var Rs : RecordSet;
Begin
  Rs := Db.Query(Sql);
  If Rs.Eof Then DbScalar := '' Else DbScalar := Rs[0];
  Rs.Close;
End;

Function DbCount(Table, Where : String) : Integer;
Var S : String;
Begin
  S := 'SELECT COUNT(*) FROM ' + Table;
  If Where <> '' Then S := S + ' WHERE ' + Where;
  DbCount := StrToIntDef(DbScalar(S), 0);
End;

Function DbLastId : Integer;
Begin
  DbLastId := Db.LastInsertId;
End;

Procedure Audit(Entity : String; Id : Integer; Action, Detail : String);
Begin
  Db.Execute('INSERT INTO SysAudit (At, UserId, Entity, RecId, Action, Detail) VALUES (' + SqlS(NowIso) + ', ' +
             IntToStr(DbUserId) + ', ' + SqlS(Entity) + ', ' + IntToStr(Id) + ', ' + SqlS(Action) + ', ' +
             SqlS(Clip(Detail, 200)) + ')');
End;

Function Setting(Key, Def : String) : String;
Var Rs : RecordSet;
Begin
  Rs := Db.Query('SELECT SValue FROM SysSetting WHERE SKey = ' + SqlS(Key));
  If Rs.Eof Then Setting := Def Else Setting := Rs['SValue'];
  Rs.Close;
End;

Procedure SetSetting(Key, Value : String);
Begin
  If DbCount('SysSetting', 'SKey = ' + SqlS(Key)) > 0 Then
    Db.Execute('UPDATE SysSetting SET SValue = ' + SqlS(Value) + ' WHERE SKey = ' + SqlS(Key))
  Else
    Db.Execute('INSERT INTO SysSetting (SKey, SValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Function NextNumber(Key, Prefix : String) : String;
Var N : Integer; S : String;
Begin
  N := StrToIntDef(Setting('cnt.' + Key, '0'), 0) + 1;
  SetSetting('cnt.' + Key, IntToStr(N));
  S := IntToStr(N);
  While Length(S) < 6 Do S := '0' + S;
  NextNumber := Prefix + S;
End;

Initialization
  DbUserId := 0;
  { environnement choisi a la connexion (DEV, QA...) ; sinon le principal }
  CurEnv := UpperCase(Session('env'));
  If Not EnvExists(CurEnv) Then CurEnv := '';
  Db := Database.Connect('FOLDER=' + DbFolder);
End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - acces aux donnees : base Btrieve locale du
                dossier \SERVER\CMS\DB, reglages (options), journal
                d'activite.
}

Unit CmsDb;

{ La base est un dossier de fichiers au format original de Btrieve 5.x
  (un .DAT par table) decrit par le dictionnaire d'Xtrieve (FILE.DDF,
  FIELD.DDF, INDEX.DDF) ; le Serveur Web y donne l'acces SQL
  (Database.Connect('FOLDER=...'), sans BTRIEVE.EXE).

  Le dossier est trouve a partir de cette unite : UNIT\DB\CMSDB.PAS ->
  deux niveaux plus haut, DB. Les reglages du site (titre, slogan, theme,
  nombre d'articles par page, permaliens...) sont des lignes de la table
  CmsOption (cle, valeur) : Opt('blogname', '') et SetOpt.
  Le journal d'activite (CmsActivity) garde qui a fait quoi : connexions,
  publications, changements de reglages ; CMS Administration le montre. }

Interface

Uses CmsCore;

Var
  Db : DatabaseConnection;
  { utilisateur courant (rempli par CmsSec) pour le journal }
  DbUserId : Integer;

Function DbFolder : String;
Function CmsRoot : String;
Function DbInstalled : Boolean;
Function DbExec(Sql : String) : Integer;
Function DbQuery(Sql : String) : RecordSet;
{ premiere colonne de la premiere ligne ('' : aucune) }
Function DbScalar(Sql : String) : String;
Function DbCount(Table, Where : String) : Integer;
Function DbLastId : Integer;
Function Opt(Key, Def : String) : String;
Function OptInt(Key : String; Def : Integer) : Integer;
Procedure SetOpt(Key, Value : String);
Procedure LogAct(Action, Detail : String);

Implementation

Function CmsRoot : String;
Begin
  CmsRoot := ParentDir(ParentDir(SourceDir));
End;

Function DbFolder : String;
Begin
  DbFolder := CmsRoot + 'DB';
End;

Function DbInstalled : Boolean;
Begin
  DbInstalled := FileExists(DbFolder + '\OPTIONS.DAT');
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

Function Opt(Key, Def : String) : String;
Var Rs : RecordSet;
Begin
  Rs := Db.Query('SELECT OValue FROM CmsOption WHERE OKey = ' + SqlS(Key));
  If Rs.Eof Then Opt := Def Else Opt := Rs['OValue'];
  Rs.Close;
End;

Function OptInt(Key : String; Def : Integer) : Integer;
Begin
  OptInt := StrToIntDef(Opt(Key, IntToStr(Def)), Def);
End;

Procedure SetOpt(Key, Value : String);
Begin
  If Length(Value) > 250 Then Value := Copy(Value, 1, 250);
  If DbCount('CmsOption', 'OKey = ' + SqlS(Key)) > 0 Then
    Db.Execute('UPDATE CmsOption SET OValue = ' + SqlS(Value) + ' WHERE OKey = ' + SqlS(Key))
  Else
    Db.Execute('INSERT INTO CmsOption (OKey, OValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Procedure LogAct(Action, Detail : String);
Begin
  Db.Execute('INSERT INTO CmsActivity (At, UserId, Action, Detail, Ip) VALUES (' + SqlS(NowIso) + ', ' +
             IntToStr(DbUserId) + ', ' + SqlS(Clip(Action, 30)) + ', ' + SqlS(Clip(Detail, 200)) + ', ' +
             SqlS(Clip(Request.ServerVariables('REMOTE_ADDR'), 40)) + ')');
End;

Initialization
  DbUserId := 0;
  Db := Database.Connect('FOLDER=' + DbFolder);
End.

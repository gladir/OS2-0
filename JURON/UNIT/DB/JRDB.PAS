{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - acces aux donnees : base Btrieve locale du dossier
                \SERVER\JURON\DB, reglages (options), journal d'activite.
}

Unit JrDb;

{ La base est un dossier de fichiers au format original de Btrieve 5.x
  (un .DAT par table) decrit par le dictionnaire d'Xtrieve (FILE.DDF,
  FIELD.DDF, INDEX.DDF) ; le Serveur Web y donne l'acces SQL
  (Database.Connect('FOLDER=...'), sans BTRIEVE.EXE). La couche SQL n'a
  pas de jointures : les pages lisent une table a la fois et retrouvent
  les noms (utilisateurs, projets, sprints) par leur numero.

  Le dossier est trouve a partir de cette unite : UNIT\DB\JRDB.PAS ->
  deux niveaux plus haut, DB. Les reglages (nom de l'instance, jours d'un
  sprint par defaut...) sont des lignes de la table JrOption (cle,
  valeur) : Opt('title', '') et SetOpt. Le journal d'activite (JrActivity)
  garde qui a fait quoi : connexions, projets, sprints, tickets ;
  JURON Administration et l'administration du site le montrent. }

Interface

Uses JrCore;

Var
  Db : DatabaseConnection;
  { utilisateur courant (rempli par JrSec) pour le journal }
  DbUserId : Integer;

Function DbFolder : String;
Function JrRoot : String;
Function DbInstalled : Boolean;
Function DbScalar(Sql : String) : String;
Function DbCount(Table, Where : String) : Integer;
Function DbSum(Table, Col, Where : String) : Integer;
Function DbLastId : Integer;
Function Opt(Key, Def : String) : String;
Function OptInt(Key : String; Def : Integer) : Integer;
Procedure SetOpt(Key, Value : String);
{ ProjId : projet concerne (0 : aucun) ; le flux d'activite d'un projet }
Procedure LogAct(ProjId : Integer; Action, Detail : String);

Implementation

Function JrRoot : String;
Begin
  JrRoot := ParentDir(ParentDir(SourceDir));
End;

Function DbFolder : String;
Begin
  DbFolder := JrRoot + 'DB';
End;

Function DbInstalled : Boolean;
Begin
  DbInstalled := FileExists(DbFolder + '\OPTIONS.DAT');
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

Function DbSum(Table, Col, Where : String) : Integer;
Var S : String;
Begin
  S := 'SELECT SUM(' + Col + ') FROM ' + Table;
  If Where <> '' Then S := S + ' WHERE ' + Where;
  DbSum := StrToIntDef(DbScalar(S), 0);
End;

Function DbLastId : Integer;
Begin
  DbLastId := Db.LastInsertId;
End;

Function Opt(Key, Def : String) : String;
Var Rs : RecordSet;
Begin
  Rs := Db.Query('SELECT OValue FROM JrOption WHERE OKey = ' + SqlS(Key));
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
  If DbCount('JrOption', 'OKey = ' + SqlS(Key)) > 0 Then
    Db.Execute('UPDATE JrOption SET OValue = ' + SqlS(Value) + ' WHERE OKey = ' + SqlS(Key))
  Else
    Db.Execute('INSERT INTO JrOption (OKey, OValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Procedure LogAct(ProjId : Integer; Action, Detail : String);
Begin
  Db.Execute('INSERT INTO JrActivity (At, UserId, ProjectId, Action, Detail, Ip) VALUES (' + SqlS(NowIso) + ', ' +
             IntToStr(DbUserId) + ', ' + IntToStr(ProjId) + ', ' + SqlS(Clip(Action, 30)) + ', ' + SqlS(Clip(Detail, 200)) +
             ', ' + SqlS(Clip(Request.ServerVariables('REMOTE_ADDR'), 40)) + ')');
End;

Initialization
  DbUserId := 0;
  Db := Database.Connect('FOLDER=' + DbFolder);
End.

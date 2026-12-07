{ BDRESEAU.P4 - meme programme pour toutes les bases : le pilote et la
  chaine de connexion sont des parametres.
    BDRESEAU PDRV=PostgreSQL "PINFO=host=10.0.2.2 user=moi password=... database=essai"
    BDRESEAU PDRV=MariaDB "PINFO=host=10.0.2.2;port=3306;user=moi;password=...;database=essai"
    BDRESEAU PDRV=SQLServer "PINFO=server=10.0.2.2,1433;uid=sa;pwd=...;database=essai"
    BDRESEAU PDRV=Oracle "PINFO=host=10.0.2.2;port=8080;user=hr;password=..."  (ORDS)
    BDRESEAU PDRV=ODBC PINFO=DSN=Ventes   (C:\ODBC.INI)
    BDRESEAU PDRV=SQLite PINFO=ESSAI.DB
}
Program BDReseau;
Parameters
  PDrv : String[20] Default 'SQLite' Label 'Pilote';
  PInfo : String[120] Default 'ESSAI.DB' Label 'Connexion';
Type
  TArt = Record
    Code : String[10];
    Nom : String[40];
    Prix : Decimal[10, 2];
    Qte : Integer;
  End;
Var
  Arts : Table Of TArt;
  A : TArt;
  N, I : Integer;
  Tot : Decimal[12, 2];
  C : Cursor;
Begin
  Connect To PDrv PInfo As base;
  WriteLn('connect ', Sys.SubRC);
  Exec Sql DROP TABLE IF EXISTS art EndExec;
  Exec Sql CREATE TABLE art (code VARCHAR(10), nom VARCHAR(40), prix DECIMAL(10,2), qte INTEGER) EndExec;
  WriteLn('create ', Sys.SubRC, ' ', Sys.Message);
  For I := 1 To 5 Do
  Begin
    A.Code := 'A' + IntStr(I);
    A.Nom := 'Article '#130't'#130' ' + IntStr(I);
    A.Prix := I * 2.5;
    A.Qte := I * 10;
    Insert Into art (code, nom, prix, qte) Values (:A.Code, :A.Nom, :A.Prix, :A.Qte);
  End;
  WriteLn('insert ', Sys.SubRC, ' ', Sys.DBCount);
  Update art Set qte = qte + 1 Where prix > 5;
  WriteLn('update ', Sys.SubRC, ' lignes ', Sys.DBCount);
  Commit Work;  { SQLite : valider avant la transaction annulee plus bas }
  Select * From art Into Table Arts Order By code;
  WriteLn('select ', Sys.SubRC, ' lignes ', Lines(Arts));
  Loop At Arts Into A;
    WriteLn(A.Code:4, ' ', A.Nom:20, ' ', A.Prix:8, ' ', A.Qte:4);
  EndLoop;
  Select Sum(prix * qte) From art Into Tot;
  WriteLn('total ', Tot);
  Transaction
    Delete From art Where code = 'A1';
    Message 'annuler' Type 'E';
  Except
    WriteLn('annule : ', Sys.Message);
  End;
  Select Count(*) From art Into N;
  WriteLn('apres annulation ', N);
  Select nom From art Into A.Nom Where code = 'ZZ';
  WriteLn('absent rc=', Sys.SubRC);
  Exec Sql SELECT * FROM table_inexistante EndExec;
  WriteLn('erreur rc=', Sys.SubRC);
  Disconnect base;
End.

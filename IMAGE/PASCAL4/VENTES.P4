{ VENTES.P4 - domaines, table persistante (SQLite VENTES.DB), parametres
  et ecran de selection, SQL integre, transaction, table hachee (COLLECT),
  FIELD-SYMBOLS, module fonction et rapport (HEADER/DETAIL/SUBTOTAL/FOOTER).
  Compiler : PASCAL4 VENTES.P4    Lancer : VENTES  (ou VENTES /BATCH PMAX=50)
}
Program Ventes;
Title 'Ventes par region';

Domain Montant = Decimal[12, 2] Minimum 0 Description 'Montant';
Domain CodeRegion = String[4] Values ('EST', 'OUES', 'NORD') Required;

Table Vente Name 'ventes';
  No : Integer Key;
  Region : CodeRegion;
  Produit : String[20] Label 'Produit';
  Qte : Quantity[10, 0, 'UN'];
  Prix : Montant;
  Jour : Date;
End;

Database SQLite 'ventes.db';

Parameters
  PDate : Date Default '2026-01-01' Label 'A partir du';
  PMax : Integer Default 100 Range 1 To 1000;

SelectOptions
  SRegion : String[4] Label 'Region';

Type
  TCumul = Record
    Region : String[4];
    Total : Decimal[14, 2];
  End;

Var
  V : Vente;
  Tab : Standard Table Of Vente;
  Cum : Hashed Table Of TCumul With Key Region;
  K : TCumul;
  N : Integer;
  Ok : Boolean;

Field-Symbols
  <L> : Vente;

Function Module Taxe;
  Importing Montant : Double;
  Exporting Taxe : Double;
Begin
  Taxe := Round(Montant * 0.15, 2);
End;

Report RVentes;
  Title 'Rapport des ventes';
  PageWidth 70;
  Data Tab Into V;
  Sort By Region, No;
  Header
  Begin
    WriteLn('No   Region Produit              Qte      Prix');
  End;
  Detail
  Begin
    WriteLn(No:4, ' ', Region:6, ' ', Produit:20, ' ', Qte, ' ', Prix);
  End;
  Subtotal By Region
  Begin
    WriteLn('  Sous-total ', Region, ' : ', Sum(Prix):10:2, ' (', Count(*), ' ventes)');
  End;
  Footer
  Begin
    ULine;
    WriteLn('Total general : ', Sum(Prix):10:2, '  moyenne ', Avg(Prix):8:2);
  End;
End;

On Initialization
Begin
  WriteLn('Initialisation');
End;

On Start
Begin
  WriteLn('Debut, parametre PMax = ', PMax);
End;

Begin
  Exec Sql
    DROP TABLE IF EXISTS ventes
  EndExec;
  Exec Sql
    CREATE TABLE ventes (no INTEGER PRIMARY KEY, region TEXT, produit TEXT, qte REAL, prix REAL, jour TEXT)
  EndExec;
  Transaction
    For N := 1 To 9 Do
    Begin
      V.No := N;
      Case N Mod 3 Of
        0 : V.Region := 'EST';
        1 : V.Region := 'OUES';
      Else
        V.Region := 'NORD';
      End;
      V.Produit := 'Article ' + IntStr(N);
      V.Qte := N;
      V.Prix := N * 12.5;
      V.Jour := MakeDate(2026, 3, N);
      Insert Vente From V;
    End;
    Commit Work;
  Except
    WriteLn('Erreur, annulation');
  End;
  Select * From ventes Into Table Tab Where Prix <= :PMax And Jour >= :PDate;
  WriteLn('Lignes lues : ', Sys.DBCount, ' rc=', Sys.SubRC);
  Loop At Tab Assigning <L>;
    <L>.Prix := <L>.Prix + 1;
    K.Region := <L>.Region;
    K.Total := <L>.Prix;
    Collect K Into Cum;
  EndLoop;
  Loop At Cum Into K;
    WriteLn('Cumul ', K.Region, ' = ', K.Total);
  EndLoop;
  Call Function 'TAXE' Exporting Montant = 100.0 Importing Taxe = V.Prix;
  WriteLn('Taxe sur 100 : ', V.Prix, ' rc=', Sys.SubRC);
  Select Single * From ventes Into V Where No = 5;
  WriteLn('Vente 5 : ', V.Produit, ' ', V.Jour);
  Select Count(*) From ventes Into N;
  WriteLn('Nombre : ', N);
  Select No, Produit From ventes Into (V.No, V.Produit) Where Region = 'EST' Order By No;
    WriteLn('  EST : ', V.No, ' ', V.Produit);
  EndSelect;
  Update ventes Set prix = prix * 2 Where region = 'NORD';
  WriteLn('Mis a jour : ', Sys.DBCount);
  Delete From ventes Where no > 8;
  Commit Work;
  Print RVentes;
  Message 'Termine' Type 'S';
End.

{ BONJOUR.P4 - premier programme Pascal/4 : table interne triee,
  LOOP AT, READ TABLE, SORT, FOR ... IN, DELETE ... WHERE.
  Compiler : PASCAL4 BONJOUR.P4    Lancer : BONJOUR
}
Program Bonjour;
Type
  TClient = Record
    Id : Integer Key;
    Nom : String[30] Required Label 'Nom du client';
    Solde : Currency[12, 2, 'CAD'];
    Ville : String[20] Default 'Montreal';
  End;
Var
  Clients : Sorted Table Of TClient With Key Id;
  C : TClient;
  Total : Decimal[12, 2];
  I : Integer;
Begin
  WriteLn('Bonjour de Pascal/4');
  For I := 1 To 5 Do
  Begin
    Clear C;
    C.Id := 6 - I;
    C.Nom := 'Client ' + IntStr(6 - I);
    C.Solde := I * 10.555;
    Append C To Clients;
  End;
  WriteLn('Lignes : ', Lines(Clients));
  Total := 0;
  Loop At Clients Into C;
    WriteLn(C.Id, ' ', C.Nom, ' ', C.Solde, ' ', C.Ville);
    Total := Total + C.Solde;
  EndLoop;
  WriteLn('Total : ', Total);
  Read Table Clients With Key Id = 3 Into C;
  If Sys.SubRC = 0 Then WriteLn('Trouve : ', C.Nom, ' a l''indice ', Sys.TabIndex);
  Sort Clients By Solde Descending;
  For C In Clients Do WriteLn(C.Nom);
  Delete Clients Where Solde > 30;
  WriteLn('Reste : ', Lines(Clients));
End.

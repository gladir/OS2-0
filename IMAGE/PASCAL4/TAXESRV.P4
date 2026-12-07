{ TAXESRV.P4 - serveur RFC : les modules fonction REMOTE sont servis en TCP.
  Lancer : TAXESRV /RFC:3300   (cle facultative : SET P4RFCKEY=...)
  Client : TAXECLI.P4
}
Program TaxeSrv;
Function Module Taxe;
  Importing Montant : Double; Province : String[2] Default 'QC';
  Exporting Taxe : Double; Texte : String[60];
  Remote;
Begin
  If Province = 'QC' Then Taxe := Round(Montant * 0.14975, 2) Else Taxe := Round(Montant * 0.13, 2);
  Texte := 'Taxe ' + Province + ' calcul'#130'e';
  If Montant < 0 Then Message 'Montant n'#130'gatif' Type 'E';
End;
Function Module Secret;
  Exporting X : Integer;
Begin
  X := 42;
End;
Begin
  WriteLn('Lancer avec /RFC:3300 pour servir TAXE');
End.

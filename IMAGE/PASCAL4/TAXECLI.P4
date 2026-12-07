{ TAXECLI.P4 - client RFC : CALL FUNCTION ... DESTINATION 'hote:port'.
  Lancer d'abord TAXESRV /RFC:3300 (autre session), puis TAXECLI.
  SECRET n'est pas REMOTE : le serveur le refuse (rc=2).
}
Program TaxeCli;
Var T : Double; Tx : String[60]; X : Integer;
Begin
  Call Function 'TAXE' Destination '127.0.0.1:3300' Exporting Montant = 200.0 Province = 'ON' Importing Taxe = T Texte = Tx;
  WriteLn('rc=', Sys.SubRC, ' taxe=', T:0:2, ' ', Tx);
  Call Function 'SECRET' Destination '127.0.0.1:3300' Importing X = X;
  WriteLn('secret rc=', Sys.SubRC);
  Call Function 'INCONNU' Destination '127.0.0.1:3300';
  WriteLn('inconnu rc=', Sys.SubRC);
  Try
    Call Function 'TAXE' Destination '127.0.0.1:3300' Exporting Montant = -1.0;
  Except
    WriteLn('erreur distante : ', Sys.Message);
  End;
End.

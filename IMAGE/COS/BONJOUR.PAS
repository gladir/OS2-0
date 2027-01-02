{ BONJOUR - exemple de COS (OS2-Zero) : programme Pascal compile pour
  le Cray-1 par OS2PC -CCRAY1 (os2pc -Q -CCRAY1 BONJOUR.PAS BONJOUR.ABS).
  Le fichier produit est au format "COS Absolute Binary" de CRAYRUN
  (DEV-COOLS) ; dans COS : FETCH,DN=BONJOUR,TEXT='BONJOUR.ABS'. puis
  BONJOUR. (ou LDR,DN=BONJOUR.). Le generateur -CCRAY1 d'OS2PC ne
  traduit pas encore bien la boucle For (elle ne se termine pas) ni la
  multiplication : l'exemple utilise While, l'addition et la
  soustraction. }
Program Bonjour;
Var I, S : Integer;
Begin
  WriteLn('Bonjour du Cray-1 !');
  WriteLn('Programme Pascal compile par OS2PC -CCRAY1.');
  S := 0;
  I := 1;
  While I <= 10 Do
  Begin
    S := S + I;
    I := I + 1;
  End;
  Write('Somme de 1 a 10 = ');
  WriteLn(S);
  I := 5;
  While I > 0 Do
  Begin
    Write(I);
    Write(' ');
    I := I - 1;
  End;
  WriteLn('partez !');
  If S = 55 Then WriteLn('Resultat correct.') Else WriteLn('Resultat faux.');
End.

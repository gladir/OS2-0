{ BONJOUR - exemple de COS (OS2-Zero) : programme Pascal compile pour
  le Cray-1 par OS2PC -CCRAY1 (os2pc -Q -CCRAY1 BONJOUR.PAS BONJOUR.ABS).
  Le fichier produit est au format "COS Absolute Binary" de CRAYRUN
  (DEV-COOLS) ; dans COS : FETCH,DN=BONJOUR,TEXT='BONJOUR.ABS'. puis
  BONJOUR. (ou LDR,DN=BONJOUR.). Le generateur -CCRAY1 d'OS2PC
  traduit maintenant la boucle For (To et DownTo), la multiplication
  et le moins unaire (ils etaient mal compiles : l'exemple n'utilisait
  d'abord que While, l'addition et la soustraction). }
Program Bonjour;
Var I, S, F : Integer;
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
  F := 1;
  For I := 1 To 7 Do F := F * I;
  Write('7! = ');
  WriteLn(F);
  Write('Carres :');
  For I := 5 DownTo 1 Do
  Begin
    Write(' ');
    Write(I * I);
  End;
  WriteLn('');
  If F <> 5040 Then S := 0;
  If S = 55 Then WriteLn('Resultat correct.') Else WriteLn('Resultat faux.');
End.

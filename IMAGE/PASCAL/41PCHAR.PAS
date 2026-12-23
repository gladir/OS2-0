{ Unite Strings : chaines terminees par un zero (PChar, StrCopy, StrLen)

  Exemple 41 de Pascal Developer (C:\PASCAL).

  L'API d'OS/2 et les DLL attendent des chaines terminees par le
  caractere #0 (PChar), et non des String de Pascal (longueur dans
  l'octet 0). Uses Strings donne StrPCopy (String -> PChar), StrPas
  (PChar -> String), StrLen, StrCopy, StrComp, StrIComp, StrUpper,
  StrLower, StrEnd. StrCopy(StrEnd(A), B) ajoute B a la fin de A.
  Un Array[0..N] Of Char sert de tampon, qu'on parcourt caractere par
  caractere (A[I]) jusqu'au #0 ; @A[I] donne un PChar sur la suite. }

Program ChainesZero;

Uses Strings;

Var
  A, B, C : Array[0..79] Of Char;
  P : PChar;
  S : String;
  I : Integer;

Begin
  StrPCopy(A, 'OS2-Zero');
  WriteLn('StrPCopy  : ', A, ' (', StrLen(A), ' caract'#138'res)');
  StrPCopy(B, ' parle Pascal');
  StrCopy(StrEnd(A), B);
  WriteLn('StrEnd    : ', A, ' (StrCopy '#133' la fin de A)');
  StrCopy(C, A);
  StrUpper(C);
  WriteLn('StrUpper  : ', C);
  StrLower(C);
  WriteLn('StrLower  : ', C);
  WriteLn('StrComp   : ', StrComp(A, C), ' (A et C diff'#138'rent par la casse)');
  WriteLn('StrIComp  : ', StrIComp(A, C), ' (sans tenir compte de la casse)');
  I := 0;
  While (A[I] <> #0) And (A[I] <> 'P') Do Inc(I);
  P := @A[I];
  WriteLn('A[I]      : le premier P est '#133' la position ', I, ', P := @A[I] : ', P);
  S := StrPas(A);
  WriteLn('StrPas    : ', S, ' (String de ', Length(S), ' caract'#138'res)');
  WriteLn('Octet 0 de la String : ', Ord(S[0]), ', octet ', StrLen(A), ' du PChar : ', Ord(A[StrLen(A)]));
End.

{ Caracteres : Ord, Chr, UpCase et la table des codes (page 850)

  Exemple 17 de Pascal Developer (C:\PASCAL).

  Un Char est un caractere ; Ord(C) donne son code (0 a 255) et Chr(N)
  le caractere de code N. #65 est une autre facon d'ecrire Chr(65).
  Les codes 32 a 126 sont ceux de l'ASCII ; au-dela, OS2-Zero suit la
  page de code 850 (lettres accentuees, cadres). Le programme affiche la
  table, chiffre un message par le code de Cesar et compte les types
  de caracteres. }

Program Caracteres;

Function Cesar(S : String; Decalage : Integer) : String;
Var I : Integer; C : Char;
Begin
  For I := 1 To Length(S) Do
  Begin
    C := UpCase(S[I]);
    If C In ['A'..'Z'] Then
      S[I] := Chr((Ord(C) - Ord('A') + Decalage + 26) Mod 26 + Ord('A'));
  End;
  Cesar := S;
End;

Var
  I, J, Lettres, Chiffres, Autres : Integer;
  S, Code : String;

Begin
  WriteLn('Table des caract'#138'res 32 '#133' 255 :');
  For I := 2 To 15 Do
  Begin
    Write(I * 16:3, ' ');
    For J := 0 To 15 Do
      If (I * 16 + J) = 127 Then Write('  ')
      Else Write(Chr(I * 16 + J), ' ');
    WriteLn;
  End;
  WriteLn;
  WriteLn('Ord(''A'') = ', Ord('A'), '   Chr(97) = ', Chr(97), '   #36 = ', #36,
          '   UpCase(''q'') = ', UpCase('q'));
  S := 'Rendez-vous a midi';
  Code := Cesar(S, 3);
  WriteLn('C'#130'sar +3 : ', Code);
  WriteLn('C'#130'sar -3 : ', Cesar(Code, -3));
  Lettres := 0; Chiffres := 0; Autres := 0;
  S := 'OS2-Zero 2026, version 1.0 !';
  For I := 1 To Length(S) Do
    Case S[I] Of
      'A'..'Z', 'a'..'z' : Inc(Lettres);
      '0'..'9' : Inc(Chiffres);
    Else
      Inc(Autres);
    End;
  WriteLn('"', S, '" : ', Lettres, ' lettres, ', Chiffres, ' chiffres, ', Autres, ' autres');
End.

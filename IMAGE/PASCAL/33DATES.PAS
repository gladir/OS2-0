{ Date et heure avec l'unite Dos : GetDate, GetTime, jour de la semaine

  Exemple 33 de Pascal Developer (C:\PASCAL).

  Uses Dos donne GetDate (annee, mois, jour, jour de la semaine : 0 =
  dimanche) et GetTime (heure, minute, seconde, centieme). Le programme
  affiche la date en francais, calcule le jour de l'annee, les annees
  bissextiles, le nombre de jours jusqu'au 1er janvier et le jour de la
  semaine d'une date quelconque (formule de Zeller). }

Program Dates;

Uses Dos;

Const
  Jours : Array[0..6] Of String[8] =
    ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');
  Mois : Array[1..12] Of String[9] =
    ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin', 'juillet',
     'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  JoursMois : Array[1..12] Of Integer = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);

Function Bissextile(A : Word) : Boolean;
Begin
  Bissextile := ((A Mod 4 = 0) And (A Mod 100 <> 0)) Or (A Mod 400 = 0);
End;

Function JourAnnee(A, M, J : Word) : Integer;
Var I, N : Integer;
Begin
  N := J;
  For I := 1 To M - 1 Do N := N + JoursMois[I];
  If (M > 2) And Bissextile(A) Then Inc(N);
  JourAnnee := N;
End;

{ formule de Zeller : 0 = dimanche }
Function JourSemaine(A, M, J : Integer) : Integer;
Var K, S, H : Integer;
Begin
  If M < 3 Then
  Begin
    M := M + 12;
    Dec(A);
  End;
  K := A Mod 100; S := A Div 100;
  H := (J + (13 * (M + 1)) Div 5 + K + K Div 4 + S Div 4 + 5 * S) Mod 7;
  JourSemaine := (H + 6) Mod 7;
End;

Function Deux(N : Word) : String;
Var S : String;
Begin
  Str(N, S);
  If Length(S) < 2 Then S := '0' + S;
  Deux := S;
End;

Var
  A, M, J, JS, H, Mi, S, C : Word;
  Reste : Integer;

Begin
  GetDate(A, M, J, JS);
  GetTime(H, Mi, S, C);
  WriteLn('Nous sommes le ', Jours[JS], ' ', J, ' ', Mois[M], ' ', A, '.');
  WriteLn('Il est ', Deux(H), ':', Deux(Mi), ':', Deux(S), '.', Deux(C), '.');
  WriteLn('C''est le jour ', JourAnnee(A, M, J), ' de l''ann'#130'e.');
  If Bissextile(A) Then Reste := 366 Else Reste := 365;
  Reste := Reste - JourAnnee(A, M, J) + 1;
  WriteLn('Il reste ', Reste, ' jours avant le 1er janvier ', A + 1, '.');
  WriteLn;
  Write('Ann'#130'es bissextiles de 1996 '#133' 2030 : ');
  For A := 1996 To 2030 Do
    If Bissextile(A) Then Write(A, ' ');
  WriteLn;
  WriteLn('Le 14 juillet 1789 '#130'tait un ', Jours[JourSemaine(1789, 7, 14)], '.');
  WriteLn('Le 1er janvier 2000 '#130'tait un ', Jours[JourSemaine(2000, 1, 1)], '.');
  WriteLn('Le 25 d'#130'cembre 2026 sera un ', Jours[JourSemaine(2026, 12, 25)], '.');
End.

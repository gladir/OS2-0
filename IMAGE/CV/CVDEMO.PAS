{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 -GD)
  @description: CVDEMO - programme d'exemple de Zero CodeView (CV.EXE).
}

{ Petit programme a deboguer avec Zero CodeView : CV C:\CV\CVDEMO.EXE.
  Il est compile par OS2PC avec l'option -GD, qui ecrit la carte
  CVDEMO.MAP (adresses des procedures CARRE, REMPLIR, SOMME et Main) :
  Zero CodeView y lit les symboles et relie chaque procedure a son
  en-tete dans CVDEMO.PAS. On peut y essayer : BP CARRE puis G (le
  parametre est en [ESP+4]), T et P (pas a pas), la fenetre Locale, la
  pile des appels (K, menu Appels), un point d'arret conditionnel
  (BP CARRE ?DW(ESP+4)==7), la fenetre 8087 sur l'instruction FSQRT de
  Sqrt, et l'echange d'ecran quand WriteLn ecrit le resultat.
  Le mode /TEST de CV.EXE l'utilise pour ses essais automatiques. }

Program CvDemo;

{$R-,S-,I-}

Var
  Total : LongInt;
  Tab : Array[0..9] Of LongInt;
  R : Real;

Function Carre(N : LongInt) : LongInt;
Begin
  Carre := N * N;
End;

Procedure Remplir;
Var I : LongInt;
Begin
  For I := 0 To 9 Do Tab[I] := Carre(I);
End;

Function Somme : LongInt;
Var I, S : LongInt;
Begin
  S := 0;
  For I := 0 To 9 Do S := S + Tab[I];
  Somme := S;
End;

Begin
  Remplir;
  Total := Somme;
  R := Sqrt(Total);
  WriteLn('Somme des carres de 0 a 9 = ', Total);
  WriteLn('Racine = ', R:0:4);
End.

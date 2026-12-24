{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 -GD)
  @description: CVEXC - exemple d'exception pour Zero CodeView (CV.EXE).
}

{ Petit programme qui divise par zero, pour essayer dans Zero CodeView
  l'arret sur une exception du programme debogue (demande 148) :
  CV C:\CV\CVEXC.EXE puis G : Zero CodeView s'arrete sur l'instruction
  IDIV fautive (message CV1020 "Division par zero") ; le noyau ne termine
  plus le programme tant que le debogueur le trace. On corrige alors la
  cause (R EBX 4 : EBX est le diviseur de IDIV EBX), puis G reprend
  l'instruction et le programme affiche "100 div 0 -> 25" (le resultat
  de la division corrigee). Sans correction, G passe
  l'exception au programme : le systeme le termine (SYS3175), comme sans
  debogueur. Le mode /TEST de CV.EXE l'utilise pour ses essais. }

Program CvExc;

{$R-,S-,I-}

Var
  A, B, C : LongInt;

Function Diviser(X, Y : LongInt) : LongInt;
Begin
  Diviser := X Div Y;
End;

Begin
  A := 100;
  B := 0;
  C := Diviser(A, B);
  WriteLn('100 div ', B, ' -> ', C);
End.

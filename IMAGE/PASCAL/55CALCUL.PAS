{ Calculatrice : analyser et evaluer une expression (descente recursive)

  Exemple 55 de Pascal Developer (C:\PASCAL).

  Une expression comme 2 * (3 + 4) ^ 2 - sqrt(16) se lit avec une
  grammaire ; chaque regle devient une fonction, et les fonctions
  s'appellent les unes les autres (recursivite croisee, d'ou Forward) :
    Expression = Terme, suivi de + ou - et d'un Terme, autant de fois
    Terme      = Facteur, suivi de * ou / et d'un Facteur, autant de fois
    Facteur    = Base, suivi au besoin de ^ Facteur
    Base       = nombre, ( Expression ), - Base, pi ou fonction ( Expression )
  Le programme evalue une liste d'exemples puis lit les expressions de
  l'utilisateur (ligne vide : fin). }

Program Calculatrice;

Var
  Expr : String;
  P : Integer;          { position de lecture dans Expr }
  Erreur : String;

Function Expression : Real; Forward;

Procedure SauterBlancs;
Begin
  While (P <= Length(Expr)) And (Expr[P] = ' ') Do Inc(P);
End;

Function Courant : Char;
Begin
  SauterBlancs;
  If P <= Length(Expr) Then Courant := Expr[P] Else Courant := #0;
End;

Function Nombre : Real;
Var D : Integer; S : String; V : Real;
Begin
  S := '';
  While (P <= Length(Expr)) And (Expr[P] In ['0'..'9', '.']) Do
  Begin
    S := S + Expr[P];
    Inc(P);
  End;
  Val(S, V, D);
  If D <> 0 Then Erreur := 'nombre invalide : ' + S;
  Nombre := V;
End;

Function Base : Real;
Var Nom : String; V : Real;
Begin
  Base := 0;
  Case Courant Of
    '0'..'9', '.' : Base := Nombre;
    '(' :
      Begin
        Inc(P);
        V := Expression;
        If Courant = ')' Then Inc(P) Else Erreur := ') attendue';
        Base := V;
      End;
    '-' :
      Begin
        Inc(P);
        Base := -Base;
      End;
    'a'..'z', 'A'..'Z' :
      Begin
        Nom := '';
        While (P <= Length(Expr)) And (UpCase(Expr[P]) In ['A'..'Z']) Do
        Begin
          Nom := Nom + UpCase(Expr[P]);
          Inc(P);
        End;
        If Nom = 'PI' Then
        Begin
          Base := Pi;
          Exit;
        End;
        V := Base;
        If Nom = 'SQRT' Then Base := Sqrt(Abs(V))
        Else If Nom = 'SIN' Then Base := Sin(V)
        Else If Nom = 'COS' Then Base := Cos(V)
        Else If Nom = 'LN' Then Base := Ln(Abs(V) + 1E-300)
        Else If Nom = 'ABS' Then Base := Abs(V)
        Else Erreur := 'fonction inconnue : ' + Nom;
      End;
  Else
    Erreur := 'caract'#138're inattendu : ' + Courant;
    P := Length(Expr) + 1;
  End;
End;

Function Facteur : Real;
Var B, E : Real;
Begin
  B := Base;
  If Courant = '^' Then
  Begin
    Inc(P);
    E := Facteur;               { a droite : 2^3^2 = 2^9 }
    If B > 0 Then B := Exp(E * Ln(B))
    Else If B = 0 Then B := 0
    Else If Frac(E) = 0 Then
    Begin
      B := Exp(E * Ln(-B));
      If Odd(Round(E)) Then B := -B;
    End
    Else Erreur := 'puissance d''un n'#130'gatif';
  End;
  Facteur := B;
End;

Function Terme : Real;
Var V, D : Real; Op : Char;
Begin
  V := Facteur;
  While Courant In ['*', '/'] Do
  Begin
    Op := Courant;
    Inc(P);
    D := Facteur;
    If Op = '*' Then V := V * D
    Else If D = 0 Then Erreur := 'division par z'#130'ro'
    Else V := V / D;
  End;
  Terme := V;
End;

Function Expression : Real;
Var V : Real; Op : Char;
Begin
  V := Terme;
  While Courant In ['+', '-'] Do
  Begin
    Op := Courant;
    Inc(P);
    If Op = '+' Then V := V + Terme Else V := V - Terme;
  End;
  Expression := V;
End;

Procedure Evaluer(S : String);
Var V : Real;
Begin
  Expr := S; P := 1; Erreur := '';
  V := Expression;
  If (Erreur = '') And (Courant <> #0) Then Erreur := 'reste "' + Copy(Expr, P, 255) + '"';
  Write(S, ' = ');
  If Erreur = '' Then WriteLn(V:0:6) Else WriteLn('erreur : ', Erreur);
End;

Var
  Ligne : String;

Begin
  Evaluer('1 + 2 * 3');
  Evaluer('(1 + 2) * 3');
  Evaluer('2 ^ 10 - 24');
  Evaluer('2 ^ 3 ^ 2');
  Evaluer('-(4 - 6) * 2.5');
  Evaluer('sqrt(16) + sin(pi / 2)');
  Evaluer('10 / (5 - 5)');
  Evaluer('3 + * 4');
  WriteLn;
  WriteLn('Vos expressions (ligne vide : fin) :');
  Repeat
    Write('> ');
    ReadLn(Ligne);
    If Ligne <> '' Then Evaluer(Ligne);
  Until Ligne = '';
End.

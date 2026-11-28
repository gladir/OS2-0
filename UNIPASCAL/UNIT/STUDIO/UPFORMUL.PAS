{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - formules des champs calcules :
                analyse et evaluation d'une expression sur les champs de
                l'enregistrement (operateurs + - * / & = <> < > <= >=,
                ET, OU, NON, fonctions SI, ARRONDI, CONCAT, dates...).
                L'appelant decrit l'enregistrement dans FxName/FxVal ;
                FormulaCheck verifie une formule sans donnees (noms des
                champs, fonctions, nombre d'arguments, syntaxe).
}

Unit UpFormul;

Interface

Uses UpCore;

Const
  FxMax = 60;
  { fonctions offertes (aide du Studio) }
  FormulaFuncs = 'SI(condition; si vrai; si faux), ET(a; b...), OU(a; b...), NON(a), VIDE(x), ARRONDI(x; décimales), ' +
                 'ENTIER(x), ABS(x), MIN(a; b...), MAX(a; b...), CONCAT(a; b...), MAJ(texte), MINUS(texte), ' +
                 'LONGUEUR(texte), GAUCHE(texte; n), DROITE(texte; n), STXT(texte; début; n), CONTIENT(texte; cherché), ' +
                 'TEXTE(nombre; décimales), AUJOURDHUI(), DATE(année; mois; jour), JOURS(date fin; date début), ' +
                 'AJOUTERJOURS(date; n), AJOUTERMOIS(date; n), ANNEE(date), MOIS(date), JOUR(date)';

Type
  TFxVal = Record
    K : Integer;          { 0 nombre, 1 texte }
    N : Double;
    S : String;
  End;

Var
  { l'enregistrement : noms des champs, valeurs, champs numeriques }
  FxN : Integer;
  FxName, FxVal : Array[1..60] Of String;
  FxNum : Array[1..60] Of Boolean;
  { champs cites par la derniere formule analysee : '|NOM|NOM2|' }
  FxRefs : String;

Procedure FxClear;
Procedure FxSet(Name, Value : String; Numeric : Boolean);
{ change la valeur d'un champ deja decrit }
Procedure FxPut(Name, Value : String);
{ evalue Expr ; faux (Err) si la formule est fausse ou le calcul impossible }
Function FormulaEval(Expr : String; Var R : TFxVal; Var Err : String) : Boolean;
{ verifie Expr sur les champs decrits (valeurs ignorees) }
Function FormulaCheck(Expr : String; Var Err : String) : Boolean;
{ resultat en texte : nombres avec Dec decimales (-1 : tel quel) }
Function FxText(Var R : TFxVal; Dec : Integer) : String;
Function FxTrue(Var R : TFxVal) : Boolean;
{ jours depuis le 1970-01-01 d'une date AAAA-MM-JJ, et l'inverse }
Function DayNum(Iso : String) : Integer;
Function DayIso(N : Integer) : String;
{ renomme un champ dans une formule (identifiants hors des textes) ; New =
  '' : laisse la formule telle quelle }
Function FormulaRename(Expr, Old, New : String) : String;
{ la formule cite-t-elle ce champ ? }
Function FormulaUses(Expr, Name : String) : Boolean;

Implementation

Var
  Src, FErr : String;
  P, Skip : Integer;
  Check : Boolean;

Procedure FxClear;
Begin
  FxN := 0;
End;

Procedure FxSet(Name, Value : String; Numeric : Boolean);
Begin
  If FxN >= FxMax Then Exit;
  FxN := FxN + 1;
  FxName[FxN] := UpperCase(Name); FxVal[FxN] := Value; FxNum[FxN] := Numeric;
End;

Procedure FxPut(Name, Value : String);
Var K : Integer;
Begin
  For K := 1 To FxN Do
    If FxName[K] = UpperCase(Name) Then FxVal[K] := Value;
End;

Function DayNum(Iso : String) : Integer;
Var Y, M, D, Era, Yoe, Doy, Doe, Mp : Integer;
Begin
  Y := StrToIntDef(Copy(Iso, 1, 4), 1970); M := StrToIntDef(Copy(Iso, 6, 2), 1); D := StrToIntDef(Copy(Iso, 9, 2), 1);
  If M <= 2 Then Y := Y - 1;
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mp := M - 3 Else Mp := M + 9;
  Doy := (153 * Mp + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DayNum := Era * 146097 + Doe - 719468;
End;

Function Pad2(N : Integer) : String;
Begin
  If N < 10 Then Pad2 := '0' + IntToStr(N) Else Pad2 := IntToStr(N);
End;

Function DayIso(N : Integer) : String;
Var Z, Era, Doe, Yoe, Y, Doy, Mp, D, M : Integer;
Begin
  Z := N + 719468;
  Era := Z Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Y := Y + 1;
  DayIso := IntToStr(Y) + '-' + Pad2(M) + '-' + Pad2(D);
End;

Function FxTrue(Var R : TFxVal) : Boolean;
Var L : String;
Begin
  If R.K = 0 Then FxTrue := R.N <> 0
  Else
  Begin
    L := LowerCase(Trim(R.S));
    FxTrue := (L <> '') And (L <> '0') And (L <> 'faux') And (L <> 'non') And (L <> 'false');
  End;
End;

Function NumStr(X : Double; Dec : Integer) : String;
Var S, T, C : String; K : Integer;
Begin
  If Dec < 0 Then
  Begin
    { au plus 6 decimales, zeros de fin retires }
    S := SqlN(X);
    If Pos('.', S) > 0 Then
    Begin
      While Copy(S, Length(S), 1) = '0' Do S := Copy(S, 1, Length(S) - 1);
      If Copy(S, Length(S), 1) = '.' Then S := Copy(S, 1, Length(S) - 1);
    End;
    NumStr := S;
  End
  Else
  Begin
    S := FormatNumber(X, Dec);
    T := '';
    For K := 1 To Length(S) Do
    Begin
      C := Copy(S, K, 1);
      If C = ',' Then T := T + '.'
      Else If (C = '-') Or ((C >= '0') And (C <= '9')) Then T := T + C;
    End;
    NumStr := T;
  End;
End;

Function FxText(Var R : TFxVal; Dec : Integer) : String;
Begin
  If R.K = 0 Then FxText := NumStr(R.N, Dec) Else FxText := R.S;
End;

Procedure SetN(Var R : TFxVal; X : Double);
Begin
  R.K := 0; R.N := X; R.S := '';
End;

Procedure SetS(Var R : TFxVal; S : String);
Begin
  R.K := 1; R.N := 0; R.S := S;
End;

Procedure SetB(Var R : TFxVal; B : Boolean);
Begin
  R.K := 0; R.S := '';
  If B Then R.N := 1 Else R.N := 0;
End;

{ valeur numerique d'un operande ('' -> 0) }
Function NumVal(Var R : TFxVal) : Double;
Var S : String;
Begin
  If R.K = 0 Then NumVal := R.N
  Else
  Begin
    S := StrReplace(StrReplace(Trim(R.S), ' ', ''), ',', '.');
    If S = '' Then NumVal := 0
    Else If IsNumeric(S) Then NumVal := StrToFloat(S)
    Else
    Begin
      If (Skip = 0) And (FErr = '') And Not Check Then FErr := 'nombre attendu : « ' + R.S + ' »';
      NumVal := 0;
    End;
  End;
End;

Function StrVal(Var R : TFxVal) : String;
Begin
  StrVal := FxText(R, -1);
End;

Function DateVal(Var R : TFxVal) : String;
Var S : String;
Begin
  S := Copy(Trim(StrVal(R)), 1, 10);
  If (S <> '') And Not ValidDate(S) And (Skip = 0) And (FErr = '') And Not Check Then FErr := 'date attendue : « ' + S + ' »';
  DateVal := S;
End;

Procedure Fail(Msg : String);
Begin
  If FErr = '' Then FErr := Msg + ' (position ' + IntToStr(P) + ')';
End;

{ --- analyse lexicale --- }

Function Ch : String;
Begin
  Ch := Copy(Src, P, 1);
End;

Procedure Blanks;
Begin
  While (P <= Length(Src)) And ((Ch = ' ') Or (Ch = Chr(9)) Or (Ch = Chr(10)) Or (Ch = Chr(13))) Do P := P + 1;
End;

Function IsLetter(C : String) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_') Or ((C <> '') And (C >= Chr(128)));
End;

Function IsDigit(C : String) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9') And (C <> '');
End;

{ symbole suivant (sans l'avancer) : 2 caracteres pour <= >= <> }
Function Peek2 : String;
Begin
  Blanks;
  Peek2 := Copy(Src, P, 2);
End;

Function Accept(S : String) : Boolean;
Begin
  Blanks;
  If Copy(Src, P, Length(S)) = S Then
  Begin
    P := P + Length(S);
    Accept := True;
  End
  Else Accept := False;
End;

{ mot (identifiant) suivant sans l'avancer, en majuscules, accents retires }
Function PeekWord : String;
Var Q : Integer; W : String;
Begin
  Blanks;
  Q := P; W := '';
  While (Q <= Length(Src)) And (IsLetter(Copy(Src, Q, 1)) Or IsDigit(Copy(Src, Q, 1))) Do
  Begin
    W := W + Copy(Src, Q, 1);
    Q := Q + 1;
  End;
  If (W <> '') And IsDigit(Copy(W, 1, 1)) Then W := '';
  PeekWord := W;
End;

Function Normal(W : String) : String;
Begin
  W := UpperCase(W);
  W := StrReplace(StrReplace(StrReplace(StrReplace(W, 'É', 'E'), 'é', 'E'), 'È', 'E'), 'è', 'E');
  Normal := W;
End;

Function AcceptWord(W : String) : Boolean;
Var X : String;
Begin
  X := PeekWord;
  If (X <> '') And (Normal(X) = W) Then
  Begin
    P := P + Length(X);
    AcceptWord := True;
  End
  Else AcceptWord := False;
End;

{ --- analyse syntaxique et calcul --- }

Procedure ParseExpr(Var R : TFxVal); Forward;

Function ArgSep : Boolean;
Begin
  ArgSep := Accept(';') Or Accept(',');
End;

Procedure CallFunc(Nm : String; Var R : TFxVal);
Var A : Array[1..16] Of TFxVal; N, K, Y, M, D : Integer; C : Boolean; X : Double; S : String;
Begin
  SetN(R, 0);
  N := 0;
  { SI : seule la branche choisie est calculee }
  If Nm = 'SI' Then
  Begin
    ParseExpr(A[1]);
    C := FxTrue(A[1]);
    If Not ArgSep Then
    Begin
      Fail('SI demande trois arguments');
      Exit;
    End;
    If Not C Then Skip := Skip + 1;
    ParseExpr(A[2]);
    If Not C Then Skip := Skip - 1;
    If Not ArgSep Then
    Begin
      Fail('SI demande trois arguments');
      Exit;
    End;
    If C Then Skip := Skip + 1;
    ParseExpr(A[3]);
    If C Then Skip := Skip - 1;
    If Not Accept(')') Then Fail('« ) » attendue');
    If C Then R := A[2] Else R := A[3];
    Exit;
  End;
  If Not Accept(')') Then
  Begin
    Repeat
      If N >= 16 Then
      Begin
        Fail('trop d''arguments');
        Exit;
      End;
      N := N + 1;
      ParseExpr(A[N]);
    Until (FErr <> '') Or Not ArgSep;
    If Not Accept(')') Then
    Begin
      Fail('« ) » attendue');
      Exit;
    End;
  End;
  If FErr <> '' Then Exit;
  If (Nm = 'ET') Or (Nm = 'OU') Then
  Begin
    If N < 1 Then Fail(Nm + ' demande au moins un argument');
    C := Nm = 'ET';
    For K := 1 To N Do
      If Nm = 'ET' Then C := C And FxTrue(A[K]) Else C := C Or FxTrue(A[K]);
    SetB(R, C);
  End
  Else If (Nm = 'NON') Or (Nm = 'VIDE') Or (Nm = 'ABS') Or (Nm = 'ENTIER') Or (Nm = 'MAJ') Or (Nm = 'MINUS') Or
          (Nm = 'LONGUEUR') Or (Nm = 'ANNEE') Or (Nm = 'MOIS') Or (Nm = 'JOUR') Then
  Begin
    If N <> 1 Then
    Begin
      Fail(Nm + ' demande un argument');
      Exit;
    End;
    If Nm = 'NON' Then SetB(R, Not FxTrue(A[1]))
    Else If Nm = 'VIDE' Then SetB(R, Trim(StrVal(A[1])) = '')
    Else If Nm = 'ABS' Then SetN(R, Abs(NumVal(A[1])))
    Else If Nm = 'ENTIER' Then SetN(R, Int(NumVal(A[1])))
    Else If Nm = 'MAJ' Then SetS(R, UpperCase(StrVal(A[1])))
    Else If Nm = 'MINUS' Then SetS(R, LowerCase(StrVal(A[1])))
    Else If Nm = 'LONGUEUR' Then SetN(R, Length(StrVal(A[1])))
    Else
    Begin
      S := DateVal(A[1]);
      If S = '' Then SetN(R, 0)
      Else If Nm = 'ANNEE' Then SetN(R, StrToIntDef(Copy(S, 1, 4), 0))
      Else If Nm = 'MOIS' Then SetN(R, StrToIntDef(Copy(S, 6, 2), 0))
      Else SetN(R, StrToIntDef(Copy(S, 9, 2), 0));
    End;
  End
  Else If Nm = 'ARRONDI' Then
  Begin
    If (N < 1) Or (N > 2) Then
    Begin
      Fail('ARRONDI demande un ou deux arguments');
      Exit;
    End;
    K := 0;
    If N = 2 Then K := Round(NumVal(A[2]));
    If (K < 0) Or (K > 6) Then K := 2;
    X := 1;
    For Y := 1 To K Do X := X * 10;
    SetN(R, Round(NumVal(A[1]) * X) / X);
  End
  Else If (Nm = 'MIN') Or (Nm = 'MAX') Then
  Begin
    If N < 1 Then
    Begin
      Fail(Nm + ' demande au moins un argument');
      Exit;
    End;
    X := NumVal(A[1]);
    For K := 2 To N Do
      If (Nm = 'MIN') And (NumVal(A[K]) < X) Then X := NumVal(A[K])
      Else If (Nm = 'MAX') And (NumVal(A[K]) > X) Then X := NumVal(A[K]);
    SetN(R, X);
  End
  Else If Nm = 'CONCAT' Then
  Begin
    S := '';
    For K := 1 To N Do S := S + StrVal(A[K]);
    SetS(R, S);
  End
  Else If (Nm = 'GAUCHE') Or (Nm = 'DROITE') Then
  Begin
    If N <> 2 Then
    Begin
      Fail(Nm + ' demande deux arguments');
      Exit;
    End;
    S := StrVal(A[1]); K := Round(NumVal(A[2]));
    If K < 0 Then K := 0;
    If Nm = 'GAUCHE' Then SetS(R, Copy(S, 1, K))
    Else If K >= Length(S) Then SetS(R, S)
    Else SetS(R, Copy(S, Length(S) - K + 1, K));
  End
  Else If Nm = 'STXT' Then
  Begin
    If N <> 3 Then
    Begin
      Fail('STXT demande trois arguments');
      Exit;
    End;
    K := Round(NumVal(A[2]));
    If K < 1 Then K := 1;
    SetS(R, Copy(StrVal(A[1]), K, Round(NumVal(A[3]))));
  End
  Else If Nm = 'CONTIENT' Then
  Begin
    If N <> 2 Then
    Begin
      Fail('CONTIENT demande deux arguments');
      Exit;
    End;
    SetB(R, Pos(LowerCase(StrVal(A[2])), LowerCase(StrVal(A[1]))) > 0);
  End
  Else If Nm = 'TEXTE' Then
  Begin
    If (N < 1) Or (N > 2) Then
    Begin
      Fail('TEXTE demande un ou deux arguments');
      Exit;
    End;
    If N = 2 Then SetS(R, FormatNumber(NumVal(A[1]), Round(NumVal(A[2])))) Else SetS(R, StrVal(A[1]));
  End
  Else If Nm = 'AUJOURDHUI' Then
  Begin
    If N <> 0 Then Fail('AUJOURDHUI ne prend pas d''argument');
    SetS(R, TodayIso);
  End
  Else If Nm = 'DATE' Then
  Begin
    If N <> 3 Then
    Begin
      Fail('DATE demande trois arguments');
      Exit;
    End;
    Y := Round(NumVal(A[1])); M := Round(NumVal(A[2])); D := Round(NumVal(A[3]));
    { mois hors de 1..12 : reporte sur l'annee }
    While M > 12 Do
    Begin
      M := M - 12; Y := Y + 1;
    End;
    While M < 1 Do
    Begin
      M := M + 12; Y := Y - 1;
    End;
    SetS(R, DayIso(DayNum(IntToStr(Y) + '-' + Pad2(M) + '-01') + D - 1));
  End
  Else If Nm = 'JOURS' Then
  Begin
    If N <> 2 Then
    Begin
      Fail('JOURS demande deux dates');
      Exit;
    End;
    If (DateVal(A[1]) = '') Or (DateVal(A[2]) = '') Then SetN(R, 0)
    Else SetN(R, DayNum(DateVal(A[1])) - DayNum(DateVal(A[2])));
  End
  Else If (Nm = 'AJOUTERJOURS') Or (Nm = 'AJOUTERMOIS') Then
  Begin
    If N <> 2 Then
    Begin
      Fail(Nm + ' demande une date et un nombre');
      Exit;
    End;
    S := DateVal(A[1]); K := Round(NumVal(A[2]));
    If S = '' Then SetS(R, '')
    Else If Nm = 'AJOUTERJOURS' Then SetS(R, DayIso(DayNum(S) + K))
    Else
    Begin
      Y := StrToIntDef(Copy(S, 1, 4), 1970); M := StrToIntDef(Copy(S, 6, 2), 1) + K; D := StrToIntDef(Copy(S, 9, 2), 1);
      While M > 12 Do
      Begin
        M := M - 12; Y := Y + 1;
      End;
      While M < 1 Do
      Begin
        M := M + 12; Y := Y - 1;
      End;
      { 31 janvier + 1 mois : dernier jour de fevrier }
      While (D > 28) And (Copy(DayIso(DayNum(IntToStr(Y) + '-' + Pad2(M) + '-01') + D - 1), 6, 2) <> Pad2(M)) Do D := D - 1;
      SetS(R, IntToStr(Y) + '-' + Pad2(M) + '-' + Pad2(D));
    End;
  End
  Else Fail('fonction inconnue : ' + Nm);
End;

Procedure ParsePrim(Var R : TFxVal);
Var S, W, Q : String; K, Start : Integer; Done : Boolean;
Begin
  SetN(R, 0);
  If FErr <> '' Then Exit;
  Blanks;
  If P > Length(Src) Then
  Begin
    Fail('expression incomplète');
    Exit;
  End;
  If Accept('(') Then
  Begin
    ParseExpr(R);
    If Not Accept(')') Then Fail('« ) » attendue');
    Exit;
  End;
  If (Ch = '"') Or (Ch = '''') Then
  Begin
    Q := Ch;
    P := P + 1;
    S := ''; Done := False;
    While (P <= Length(Src)) And Not Done Do
    Begin
      If Ch = Q Then
      Begin
        If Copy(Src, P + 1, 1) = Q Then
        Begin
          S := S + Q;
          P := P + 2;
        End
        Else
        Begin
          P := P + 1;
          Done := True;
        End;
      End
      Else
      Begin
        S := S + Ch;
        P := P + 1;
      End;
    End;
    If Not Done Then Fail('texte non terminé');
    SetS(R, S);
    Exit;
  End;
  If IsDigit(Ch) Or ((Ch = '.') And IsDigit(Copy(Src, P + 1, 1))) Then
  Begin
    Start := P;
    While (P <= Length(Src)) And (IsDigit(Ch) Or (Ch = '.')) Do P := P + 1;
    S := Copy(Src, Start, P - Start);
    If IsNumeric(S) Then SetN(R, StrToFloat(S)) Else Fail('nombre invalide : ' + S);
    Exit;
  End;
  W := PeekWord;
  If W = '' Then
  Begin
    Fail('symbole inattendu : « ' + Ch + ' »');
    Exit;
  End;
  P := P + Length(W);
  If Accept('(') Then
  Begin
    CallFunc(Normal(W), R);
    Exit;
  End;
  If Normal(W) = 'VRAI' Then
  Begin
    SetB(R, True);
    Exit;
  End;
  If Normal(W) = 'FAUX' Then
  Begin
    SetB(R, False);
    Exit;
  End;
  { champ de l'enregistrement }
  For K := 1 To FxN Do
    If FxName[K] = UpperCase(W) Then
    Begin
      If Pos('|' + FxName[K] + '|', FxRefs) = 0 Then FxRefs := FxRefs + FxName[K] + '|';
      If FxNum[K] Then SetN(R, NumOf(FxVal[K])) Else SetS(R, FxVal[K]);
      Exit;
    End;
  Fail('champ inconnu : ' + W);
End;

Procedure ParseUnary(Var R : TFxVal);
Begin
  If Accept('-') Then
  Begin
    ParseUnary(R);
    SetN(R, -NumVal(R));
  End
  Else If Accept('+') Then ParseUnary(R)
  Else If AcceptWord('NON') Then
  Begin
    { NON( est la fonction ; NON x l'operateur }
    ParseUnary(R);
    SetB(R, Not FxTrue(R));
  End
  Else ParsePrim(R);
End;

Procedure ParseMul(Var R : TFxVal);
Var B : TFxVal; Op : String; D : Double;
Begin
  ParseUnary(R);
  While FErr = '' Do
  Begin
    Blanks;
    Op := Ch;
    If (Op <> '*') And (Op <> '/') Then Exit;
    P := P + 1;
    ParseUnary(B);
    If Op = '*' Then SetN(R, NumVal(R) * NumVal(B))
    Else
    Begin
      D := NumVal(B);
      If D = 0 Then
      Begin
        If (Skip = 0) And Not Check Then Fail('division par zéro');
        SetN(R, 0);
      End
      Else SetN(R, NumVal(R) / D);
    End;
  End;
End;

Procedure ParseAdd(Var R : TFxVal);
Var B : TFxVal; Op : String;
Begin
  ParseMul(R);
  While FErr = '' Do
  Begin
    Blanks;
    Op := Ch;
    If (Op <> '+') And (Op <> '-') Then Exit;
    P := P + 1;
    ParseMul(B);
    If Op = '+' Then SetN(R, NumVal(R) + NumVal(B)) Else SetN(R, NumVal(R) - NumVal(B));
  End;
End;

Procedure ParseCat(Var R : TFxVal);
Var B : TFxVal;
Begin
  ParseAdd(R);
  While (FErr = '') And Accept('&') Do
  Begin
    ParseAdd(B);
    SetS(R, StrVal(R) + StrVal(B));
  End;
End;

Procedure ParseCmp(Var R : TFxVal);
Var B : TFxVal; Op : String; C : Integer; X, Y : Double;
Begin
  ParseCat(R);
  If FErr <> '' Then Exit;
  Op := Peek2;
  If (Op = '<=') Or (Op = '>=') Or (Op = '<>') Then P := P + 2
  Else
  Begin
    Op := Copy(Op, 1, 1);
    If (Op = '=') Or (Op = '<') Or (Op = '>') Then P := P + 1 Else Exit;
  End;
  ParseCat(B);
  { deux nombres (ou textes numeriques) : comparaison numerique ; sinon texte }
  If ((R.K = 0) Or IsNumeric(StrReplace(Trim(R.S), ',', '.'))) And ((B.K = 0) Or IsNumeric(StrReplace(Trim(B.S), ',', '.'))) And
     Not ((R.K = 1) And (Trim(R.S) = '')) And Not ((B.K = 1) And (Trim(B.S) = '')) Then
  Begin
    X := NumVal(R); Y := NumVal(B);
    If X < Y Then C := -1 Else If X > Y Then C := 1 Else C := 0;
  End
  Else
  Begin
    If LowerCase(StrVal(R)) < LowerCase(StrVal(B)) Then C := -1
    Else If LowerCase(StrVal(R)) > LowerCase(StrVal(B)) Then C := 1
    Else C := 0;
  End;
  If Op = '=' Then SetB(R, C = 0)
  Else If Op = '<>' Then SetB(R, C <> 0)
  Else If Op = '<' Then SetB(R, C < 0)
  Else If Op = '>' Then SetB(R, C > 0)
  Else If Op = '<=' Then SetB(R, C <= 0)
  Else SetB(R, C >= 0);
End;

Procedure ParseAnd(Var R : TFxVal);
Var B : TFxVal; C : Boolean;
Begin
  ParseCmp(R);
  While (FErr = '') And AcceptWord('ET') Do
  Begin
    ParseCmp(B);
    C := FxTrue(R) And FxTrue(B);
    SetB(R, C);
  End;
End;

Procedure ParseExpr(Var R : TFxVal);
Var B : TFxVal; C : Boolean;
Begin
  ParseAnd(R);
  While (FErr = '') And AcceptWord('OU') Do
  Begin
    ParseAnd(B);
    C := FxTrue(R) Or FxTrue(B);
    SetB(R, C);
  End;
End;

Function Run(Expr : String; Var R : TFxVal; Var Err : String) : Boolean;
Begin
  Src := Expr; P := 1; FErr := ''; Skip := 0; FxRefs := '|';
  { une formule peut commencer par = comme dans un tableur }
  Blanks;
  If Ch = '=' Then P := P + 1;
  If Trim(Copy(Src, P, 1000)) = '' Then FErr := 'formule vide'
  Else
  Begin
    ParseExpr(R);
    Blanks;
    If (FErr = '') And (P <= Length(Src)) Then Fail('symbole inattendu : « ' + Copy(Src, P, 10) + ' »');
  End;
  Err := FErr;
  Run := FErr = '';
End;

Function FormulaEval(Expr : String; Var R : TFxVal; Var Err : String) : Boolean;
Begin
  Check := False;
  SetN(R, 0);
  FormulaEval := Run(Expr, R, Err);
End;

Function FormulaCheck(Expr : String; Var Err : String) : Boolean;
Var R : TFxVal;
Begin
  Check := True;
  FormulaCheck := Run(Expr, R, Err);
  Check := False;
End;

Function FormulaRename(Expr, Old, New : String) : String;
Var R, W, C, Q : String; K : Integer;
Begin
  R := ''; K := 1; Q := '';
  While K <= Length(Expr) Do
  Begin
    C := Copy(Expr, K, 1);
    If Q <> '' Then
    Begin
      { dans un texte : recopie jusqu'au guillemet fermant }
      R := R + C;
      If C = Q Then Q := '';
      K := K + 1;
    End
    Else If (C = '"') Or (C = '''') Then
    Begin
      Q := C;
      R := R + C;
      K := K + 1;
    End
    Else If IsLetter(C) Then
    Begin
      W := '';
      While (K <= Length(Expr)) And (IsLetter(Copy(Expr, K, 1)) Or IsDigit(Copy(Expr, K, 1))) Do
      Begin
        W := W + Copy(Expr, K, 1);
        K := K + 1;
      End;
      If (New <> '') And (UpperCase(W) = UpperCase(Old)) Then R := R + New Else R := R + W;
    End
    Else If IsDigit(C) Then
    Begin
      While (K <= Length(Expr)) And (IsDigit(Copy(Expr, K, 1)) Or IsLetter(Copy(Expr, K, 1)) Or (Copy(Expr, K, 1) = '.')) Do
      Begin
        R := R + Copy(Expr, K, 1);
        K := K + 1;
      End;
    End
    Else
    Begin
      R := R + C;
      K := K + 1;
    End;
  End;
  FormulaRename := R;
End;

Function FormulaUses(Expr, Name : String) : Boolean;
Begin
  FormulaUses := FormulaRename(Expr, Name, '#') <> FormulaRename(Expr, Name, Name + '#');
End;

Initialization
  FxN := 0; FxRefs := '|'; Check := False;
End.

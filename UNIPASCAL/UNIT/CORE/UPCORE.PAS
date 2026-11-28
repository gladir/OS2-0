{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - fonctions communes (texte, HTML, SQL, dates,
                montants, parametres de la requete).
}

Unit UpCore;

Interface

Const
  UpAppName = 'UniPascal';
  UpVersion = '1.0';

{ texte pour le HTML (< > & ") }
Function H(S : String) : String;
{ litteral SQL entre apostrophes (les apostrophes sont doublees) }
Function SqlS(S : String) : String;
{ nombre pour le SQL (point decimal) }
Function SqlN(X : Double) : String;
{ parametre de la requete : formulaire (POST) puis adresse (GET) }
Function Param(Name : String) : String;
Function ParamInt(Name : String; Def : Integer) : Integer;
{ nombre saisi : 1 234,56 ou 1234.56 }
Function ParamNum(Name : String) : Double;
Function ParamBool(Name : String) : Boolean;
Function IsPost : Boolean;
{ dates ISO (AAAA-MM-JJ HH:MM:SS) : se trient comme du texte }
Function NowIso : String;
Function TodayIso : String;
Function AddDaysIso(Iso : String; N : Integer) : String;
Function DateFr(Iso : String) : String;
Function ValidDate(Iso : String) : Boolean;
Function Money(X : Double) : String;
Function Num2(X : Double) : String;
Function IfS(C : Boolean; A, B : String) : String;
Function UrlE(S : String) : String;
Function Clip(S : String; N : Integer) : String;
Function ValidEmail(S : String) : Boolean;
Function NumOf(S : String) : Double;
Function Round2(X : Double) : Double;
Function ParentDir(S : String) : String;

Implementation

Function H(S : String) : String;
Begin
  H := HtmlEncode(S);
End;

Function SqlS(S : String) : String;
Begin
  SqlS := '''' + StrReplace(S, '''', '''''') + '''';
End;

Function SqlN(X : Double) : String;
Var S, T, C : String; K : Integer;
Begin
  { FloatToStr ecrit 42000 en 4.2E+04 : on passe par FormatNumber (6
    decimales) et on ne garde que les chiffres, le signe et la virgule }
  S := FormatNumber(X, 6);
  T := '';
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If C = ',' Then T := T + '.'
    Else If (C = '-') Or ((C >= '0') And (C <= '9')) Then T := T + C;
  End;
  If T = '' Then T := '0';
  SqlN := T;
End;

Function Param(Name : String) : String;
Var S : String;
Begin
  S := Request.Form(Name);
  If S = '' Then S := Request.QueryString(Name);
  Param := Trim(S);
End;

Function ParamInt(Name : String; Def : Integer) : Integer;
Begin
  ParamInt := StrToIntDef(Param(Name), Def);
End;

Function NumOf(S : String) : Double;
Var K : Integer; T : String; C : String;
Begin
  T := '';
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If C = ',' Then T := T + '.'
    Else If (C = '-') Or (C = '.') Or ((C >= '0') And (C <= '9')) Then T := T + C;
  End;
  If (T = '') Or (T = '-') Or (T = '.') Then NumOf := 0 Else NumOf := StrToFloat(T);
End;

Function ParamNum(Name : String) : Double;
Begin
  ParamNum := NumOf(Param(Name));
End;

Function ParamBool(Name : String) : Boolean;
Var S : String;
Begin
  S := UpperCase(Param(Name));
  ParamBool := (S = '1') Or (S = 'ON') Or (S = 'OUI') Or (S = 'TRUE');
End;

Function IsPost : Boolean;
Begin
  IsPost := UpperCase(Request.ServerVariables('REQUEST_METHOD')) = 'POST';
End;

Function NowIso : String;
Begin
  NowIso := FormatDateTime(Now, 9);
End;

Function TodayIso : String;
Begin
  TodayIso := FormatDateTime(Now, 10);
End;

Function AddDaysIso(Iso : String; N : Integer) : String;
Begin
  If Not ValidDate(Iso) Then Iso := TodayIso;
  AddDaysIso := FormatDateTime(DateAdd('d', N, EncodeDate(StrToInt(Copy(Iso, 1, 4)), StrToInt(Copy(Iso, 6, 2)),
                StrToInt(Copy(Iso, 9, 2)))), 10);
End;

Function DateFr(Iso : String) : String;
Begin
  If Length(Iso) < 10 Then DateFr := Iso
  Else DateFr := Copy(Iso, 9, 2) + '/' + Copy(Iso, 6, 2) + '/' + Copy(Iso, 1, 4);
End;

Function ValidDate(Iso : String) : Boolean;
Var Y, M, D : Integer;
Begin
  ValidDate := False;
  If Length(Iso) < 10 Then Exit;
  If (Copy(Iso, 5, 1) <> '-') Or (Copy(Iso, 8, 1) <> '-') Then Exit;
  Y := StrToIntDef(Copy(Iso, 1, 4), 0); M := StrToIntDef(Copy(Iso, 6, 2), 0); D := StrToIntDef(Copy(Iso, 9, 2), 0);
  ValidDate := (Y >= 1900) And (Y <= 2999) And (M >= 1) And (M <= 12) And (D >= 1) And (D <= 31);
End;

Function Num2(X : Double) : String;
Begin
  Num2 := FormatNumber(X, 2);
End;

Function Money(X : Double) : String;
Begin
  Money := FormatNumber(X, 2) + ' $';
End;

Function IfS(C : Boolean; A, B : String) : String;
Begin
  If C Then IfS := A Else IfS := B;
End;

Function UrlE(S : String) : String;
Begin
  UrlE := UrlEncode(S);
End;

Function Clip(S : String; N : Integer) : String;
Begin
  If Length(S) > N Then Clip := Copy(S, 1, N - 1) + '...' Else Clip := S;
End;

Function ValidEmail(S : String) : Boolean;
Var A : Integer;
Begin
  A := Pos('@', S);
  ValidEmail := (S = '') Or ((A > 1) And (Pos('.', Copy(S, A + 1, 200)) > 1) And (Pos(' ', S) = 0));
End;

Function Round2(X : Double) : Double;
Begin
  Round2 := Round(X * 100) / 100;
End;

{ dossier parent : C:\A\B\ -> C:\A\ }
Function ParentDir(S : String) : String;
Var K : Integer;
Begin
  K := Length(S);
  If (K > 0) And ((Copy(S, K, 1) = '\') Or (Copy(S, K, 1) = '/')) Then K := K - 1;
  While (K > 0) And (Copy(S, K, 1) <> '\') And (Copy(S, K, 1) <> '/') Do K := K - 1;
  ParentDir := Copy(S, 1, K);
End;

End.

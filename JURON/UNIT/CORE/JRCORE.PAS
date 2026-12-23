{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - fonctions communes : texte pour le HTML, litteraux
                SQL, parametres de la requete, dates (ISO, calcul des
                jours), listes.
}

Unit JrCore;

{ Toutes les pages et toutes les unites de JURON commencent par cette
  unite. Elle ne touche pas a la base : seulement du texte.
  - H : texte sur, a placer dans le HTML (< > & " echappes) ; toute valeur
    venant de la base ou de la requete passe par H avant d'etre ecrite ;
    HBr fait de meme et change les fins de ligne en <br> (descriptions,
    commentaires) ;
  - SqlS : litteral SQL entre apostrophes (les apostrophes doublees) ;
  - Param : formulaire (POST) puis adresse (GET), espaces retires ;
  - dates : ISO (AAAA-MM-JJ HH:MM:SS), qui se trient comme du texte ;
    DayNum et DayIso passent d'une date AAAA-MM-JJ a un numero de jour
    (jours depuis le 1er janvier 1970) et retour : durees des sprints,
    jours du graphique d'avancement (burndown), echeances ;
  - Field : N-ieme champ d'une liste 'a|b|c' (listes de choix des
    formulaires : 'valeur=libelle|valeur=libelle'). }

Interface

Const
  JrName = 'JURON';
  JrVersion = '1.0';

Function H(S : String) : String;
Function HBr(S : String) : String;
Function SqlS(S : String) : String;
Function Param(Name : String) : String;
Function ParamRaw(Name : String) : String;
Function ParamInt(Name : String; Def : Integer) : Integer;
Function ParamOn(Name : String) : Boolean;
Function IsPost : Boolean;
Function NowIso : String;
Function TodayIso : String;
Function ValidDay(Iso : String) : Boolean;
{ jours depuis le 1970-01-01 ; -1 si la date est invalide }
Function DayNum(Iso : String) : Integer;
Function DayIso(N : Integer) : String;
{ 0 dimanche ... 6 samedi }
Function WeekDay(Iso : String) : Integer;
Function DayAdd(Iso : String; N : Integer) : String;
Function MonthName(M : Integer) : String;
Function DateFmt(Iso : String) : String;
Function DateShort(Iso : String) : String;
Function TimeFmt(Iso : String) : String;
Function Ago(Iso : String) : String;
Function IfS(C : Boolean; A, B : String) : String;
Function UrlE(S : String) : String;
Function Clip(S : String; N : Integer) : String;
Function ValidEmail(S : String) : Boolean;
Function ParentDir(S : String) : String;
Function Field(S, Sep : String; N : Integer) : String;
Function Pad(N, W : Integer) : String;
Function IdList(S : String) : String;
Function InList(Item, List : String) : Boolean;
Function OnlyAlnum(S : String) : Boolean;
Function FirstChar(S : String) : String;

Implementation

Function H(S : String) : String;
Begin
  H := HtmlEncode(S);
End;

Function HBr(S : String) : String;
Begin
  HBr := StrReplace(HtmlEncode(S), #10, '<br>');
End;

Function SqlS(S : String) : String;
Begin
  SqlS := '''' + StrReplace(S, '''', '''''') + '''';
End;

Function ParamRaw(Name : String) : String;
Var S : String;
Begin
  S := Request.Form(Name);
  If S = '' Then S := Request.QueryString(Name);
  ParamRaw := StrReplace(S, #13#10, #10);
End;

Function Param(Name : String) : String;
Begin
  Param := Trim(ParamRaw(Name));
End;

Function ParamInt(Name : String; Def : Integer) : Integer;
Begin
  ParamInt := StrToIntDef(Param(Name), Def);
End;

Function ParamOn(Name : String) : Boolean;
Var S : String;
Begin
  S := UpperCase(Param(Name));
  ParamOn := (S = '1') Or (S = 'ON') Or (S = 'OUI') Or (S = 'TRUE');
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

Function DayNum(Iso : String) : Integer;
Var Y, M, D, Era, Yoe, Doy, Doe, Mm : Integer;
Begin
  DayNum := -1;
  If Length(Iso) < 10 Then Exit;
  If (Copy(Iso, 5, 1) <> '-') Or (Copy(Iso, 8, 1) <> '-') Then Exit;
  Y := StrToIntDef(Copy(Iso, 1, 4), 0); M := StrToIntDef(Copy(Iso, 6, 2), 0); D := StrToIntDef(Copy(Iso, 9, 2), 0);
  If (Y < 1970) Or (Y > 2999) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Exit;
  If M <= 2 Then Y := Y - 1;
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mm := M - 3 Else Mm := M + 9;
  Doy := (153 * Mm + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DayNum := Era * 146097 + Doe - 719468;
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
  DayIso := Pad(Y, 4) + '-' + Pad(M, 2) + '-' + Pad(D, 2);
End;

Function ValidDay(Iso : String) : Boolean;
Var N : Integer;
Begin
  N := DayNum(Iso);
  { 2026-02-31 donne un numero, mais pas la meme date au retour }
  ValidDay := (N >= 0) And (DayIso(N) = Copy(Iso, 1, 10));
End;

Function WeekDay(Iso : String) : Integer;
Begin
  WeekDay := (DayNum(Iso) + 4) Mod 7;
End;

Function DayAdd(Iso : String; N : Integer) : String;
Begin
  DayAdd := DayIso(DayNum(Iso) + N);
End;

Function MonthName(M : Integer) : String;
Begin
  Case M Of
    1 : MonthName := 'janv.';
    2 : MonthName := 'févr.';
    3 : MonthName := 'mars';
    4 : MonthName := 'avr.';
    5 : MonthName := 'mai';
    6 : MonthName := 'juin';
    7 : MonthName := 'juil.';
    8 : MonthName := 'août';
    9 : MonthName := 'sept.';
    10 : MonthName := 'oct.';
    11 : MonthName := 'nov.';
    12 : MonthName := 'déc.';
  Else
    MonthName := '';
  End;
End;

{ 23 dec. 2026 }
Function DateFmt(Iso : String) : String;
Begin
  If Not ValidDay(Iso) Then DateFmt := Iso
  Else DateFmt := IntToStr(StrToIntDef(Copy(Iso, 9, 2), 1)) + ' ' + MonthName(StrToIntDef(Copy(Iso, 6, 2), 1)) + ' ' +
                  Copy(Iso, 1, 4);
End;

{ 23/12 }
Function DateShort(Iso : String) : String;
Begin
  If Length(Iso) < 10 Then DateShort := Iso Else DateShort := Copy(Iso, 9, 2) + '/' + Copy(Iso, 6, 2);
End;

Function TimeFmt(Iso : String) : String;
Begin
  If Length(Iso) >= 16 Then TimeFmt := Copy(Iso, 12, 2) + ' h ' + Copy(Iso, 15, 2) Else TimeFmt := '';
End;

{ "aujourd'hui a 14 h 05", "hier", "il y a 3 jours", sinon la date }
Function Ago(Iso : String) : String;
Var D : Integer;
Begin
  If Not ValidDay(Iso) Then
  Begin
    Ago := Iso;
    Exit;
  End;
  D := DayNum(TodayIso) - DayNum(Iso);
  If D <= 0 Then Ago := 'aujourd''hui à ' + TimeFmt(Iso)
  Else If D = 1 Then Ago := 'hier à ' + TimeFmt(Iso)
  Else If D < 7 Then Ago := 'il y a ' + IntToStr(D) + ' jours'
  Else Ago := DateFmt(Iso);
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
Var K : Integer;
Begin
  If Length(S) <= N Then Clip := S
  Else
  Begin
    { ne pas couper un caractere UTF-8 en deux (octets de suite 80h-BFh) }
    K := N - 3;
    While (K > 1) And (Ord(S[K + 1]) >= 128) And (Ord(S[K + 1]) < 192) Do K := K - 1;
    Clip := Copy(S, 1, K) + '...';
  End;
End;

Function FirstChar(S : String) : String;
Begin
  { premier caractere (1 a 3 octets en UTF-8) }
  If S = '' Then FirstChar := ''
  Else If Ord(S[1]) >= 224 Then FirstChar := Copy(S, 1, 3)
  Else If Ord(S[1]) >= 192 Then FirstChar := Copy(S, 1, 2)
  Else FirstChar := UpperCase(Copy(S, 1, 1));
End;

Function ValidEmail(S : String) : Boolean;
Var A : Integer;
Begin
  A := Pos('@', S);
  ValidEmail := (A > 1) And (Pos('.', Copy(S, A + 1, 200)) > 1) And (Pos(' ', S) = 0) And (Pos('<', S) = 0) And
                (Pos('"', S) = 0) And (Length(S) <= 80);
End;

Function ParentDir(S : String) : String;
Var K : Integer;
Begin
  K := Length(S);
  If (K > 0) And ((Copy(S, K, 1) = '\') Or (Copy(S, K, 1) = '/')) Then K := K - 1;
  While (K > 0) And (Copy(S, K, 1) <> '\') And (Copy(S, K, 1) <> '/') Do K := K - 1;
  ParentDir := Copy(S, 1, K);
End;

Function Field(S, Sep : String; N : Integer) : String;
Var K, P : Integer;
Begin
  Field := '';
  For K := 1 To N - 1 Do
  Begin
    P := Pos(Sep, S);
    If P = 0 Then Exit;
    S := Copy(S, P + Length(Sep), Length(S));
  End;
  P := Pos(Sep, S);
  If P > 0 Then Field := Copy(S, 1, P - 1) Else Field := S;
End;

Function Pad(N, W : Integer) : String;
Var S : String;
Begin
  S := IntToStr(N);
  While Length(S) < W Do S := '0' + S;
  Pad := S;
End;

Function IdList(S : String) : String;
Var R, F : String; P : Integer;
Begin
  R := '';
  S := S + ',';
  While S <> '' Do
  Begin
    P := Pos(',', S);
    F := Trim(Copy(S, 1, P - 1));
    S := Copy(S, P + 1, Length(S));
    If StrToIntDef(F, 0) > 0 Then
    Begin
      If R <> '' Then R := R + ',';
      R := R + IntToStr(StrToIntDef(F, 0));
    End;
  End;
  IdList := R;
End;

Function InList(Item, List : String) : Boolean;
Begin
  InList := Pos(',' + Item + ',', ',' + List + ',') > 0;
End;

Function OnlyAlnum(S : String) : Boolean;
Var K : Integer; C : String; Ok : Boolean;
Begin
  Ok := S <> '';
  For K := 1 To Length(S) Do
  Begin
    C := Copy(S, K, 1);
    If Not (((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9'))) Then Ok := False;
  End;
  OnlyAlnum := Ok;
End;

End.

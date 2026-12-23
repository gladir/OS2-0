{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - fonctions communes : texte pour le HTML,
                litteraux SQL, parametres de la requete, dates, noms
                d'adresse (slugs), extraits.
}

Unit CmsCore;

{ Toutes les pages et toutes les unites du CMS commencent par cette unite.
  Elle ne touche pas a la base : seulement du texte.
  - H : texte sur, a placer dans le HTML (< > & " echappes) ; toute valeur
    venant de la base ou de la requete passe par H avant d'etre ecrite ;
  - SqlS : litteral SQL entre apostrophes (les apostrophes doublees) ;
  - Param : formulaire (POST) puis adresse (GET), espaces retires ;
  - dates : ISO (AAAA-MM-JJ HH:MM:SS), qui se trient comme du texte ;
    DateFmt les montre selon le reglage "Format de date" ;
  - Slugify : "Ete a Montreal !" -> "ete-a-montreal" (accents de
    l'UTF-8 retires, minuscules, tirets) : nom d'un article dans son
    adresse lisible ;
  - StripTags et Words : extrait automatique (les 55 premiers mots). }

Interface

Const
  CmsName = 'CMS OS2-Zero';
  CmsVersion = '1.0';

Function H(S : String) : String;
Function SqlS(S : String) : String;
Function Param(Name : String) : String;
{ meme chose, sans retirer les espaces (contenu d'un article) }
Function ParamRaw(Name : String) : String;
Function ParamInt(Name : String; Def : Integer) : Integer;
Function ParamOn(Name : String) : Boolean;
Function IsPost : Boolean;
Function NowIso : String;
Function TodayIso : String;
Function ValidIso(Iso : String) : Boolean;
{ AAAA-MM-JJ HH:MM saisi -> AAAA-MM-JJ HH:MM:SS ('' si invalide) }
Function NormIso(S : String) : String;
Function MonthName(M : Integer) : String;
{ Fmt : long (23 decembre 2026), court (23/12/2026), iso (2026-12-23) }
Function DateFmt(Iso, Fmt : String) : String;
Function TimeFmt(Iso : String) : String;
Function IfS(C : Boolean; A, B : String) : String;
Function UrlE(S : String) : String;
Function Clip(S : String; N : Integer) : String;
Function ValidEmail(S : String) : Boolean;
Function ValidUrl(S : String) : Boolean;
Function ParentDir(S : String) : String;
Function Slugify(S : String) : String;
Function StripTags(S : String) : String;
{ les N premiers mots d'un texte (sans balises), suivis de ... s'il y en a plus }
Function Words(S : String; N : Integer) : String;
Function WordCount(S : String) : Integer;
{ N-ieme champ (1...) d'une liste separee par Sep }
Function Field(S, Sep : String; N : Integer) : String;
Function Pad(N, W : Integer) : String;
{ liste de nombres '1,5,9' valide (pour IN (...)) ; '' si vide }
Function IdList(S : String) : String;
Function InList(Item, List : String) : Boolean;

Implementation

Function H(S : String) : String;
Begin
  H := HtmlEncode(S);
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
  { fins de ligne du navigateur : CR LF -> LF }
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

Function ValidIso(Iso : String) : Boolean;
Var Y, M, D : Integer;
Begin
  ValidIso := False;
  If Length(Iso) < 10 Then Exit;
  If (Copy(Iso, 5, 1) <> '-') Or (Copy(Iso, 8, 1) <> '-') Then Exit;
  Y := StrToIntDef(Copy(Iso, 1, 4), 0); M := StrToIntDef(Copy(Iso, 6, 2), 0); D := StrToIntDef(Copy(Iso, 9, 2), 0);
  ValidIso := (Y >= 1900) And (Y <= 2999) And (M >= 1) And (M <= 12) And (D >= 1) And (D <= 31);
End;

Function NormIso(S : String) : String;
Var Hh, Mm : Integer;
Begin
  NormIso := '';
  S := Trim(StrReplace(S, 'T', ' '));
  If Not ValidIso(S) Then Exit;
  Hh := 0; Mm := 0;
  If Length(S) >= 16 Then
  Begin
    Hh := StrToIntDef(Copy(S, 12, 2), -1);
    Mm := StrToIntDef(Copy(S, 15, 2), -1);
    If (Hh < 0) Or (Hh > 23) Or (Mm < 0) Or (Mm > 59) Then Exit;
  End;
  NormIso := Copy(S, 1, 10) + ' ' + Pad(Hh, 2) + ':' + Pad(Mm, 2) + ':00';
End;

Function MonthName(M : Integer) : String;
Begin
  Case M Of
    1 : MonthName := 'janvier';
    2 : MonthName := 'février';
    3 : MonthName := 'mars';
    4 : MonthName := 'avril';
    5 : MonthName := 'mai';
    6 : MonthName := 'juin';
    7 : MonthName := 'juillet';
    8 : MonthName := 'août';
    9 : MonthName := 'septembre';
    10 : MonthName := 'octobre';
    11 : MonthName := 'novembre';
    12 : MonthName := 'décembre';
  Else
    MonthName := '';
  End;
End;

Function DateFmt(Iso, Fmt : String) : String;
Var D : Integer;
Begin
  If Not ValidIso(Iso) Then
  Begin
    DateFmt := Iso;
    Exit;
  End;
  If Fmt = 'court' Then DateFmt := Copy(Iso, 9, 2) + '/' + Copy(Iso, 6, 2) + '/' + Copy(Iso, 1, 4)
  Else If Fmt = 'iso' Then DateFmt := Copy(Iso, 1, 10)
  Else
  Begin
    D := StrToIntDef(Copy(Iso, 9, 2), 1);
    If D = 1 Then DateFmt := '1er ' + MonthName(StrToIntDef(Copy(Iso, 6, 2), 1)) + ' ' + Copy(Iso, 1, 4)
    Else DateFmt := IntToStr(D) + ' ' + MonthName(StrToIntDef(Copy(Iso, 6, 2), 1)) + ' ' + Copy(Iso, 1, 4);
  End;
End;

Function TimeFmt(Iso : String) : String;
Begin
  If Length(Iso) >= 16 Then TimeFmt := Copy(Iso, 12, 2) + ' h ' + Copy(Iso, 15, 2) Else TimeFmt := '';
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
  ValidEmail := (A > 1) And (Pos('.', Copy(S, A + 1, 200)) > 1) And (Pos(' ', S) = 0) And (Pos('<', S) = 0) And
                (Pos('"', S) = 0) And (Length(S) <= 80);
End;

Function ValidUrl(S : String) : Boolean;
Var L : String;
Begin
  L := LowerCase(S);
  ValidUrl := ((Copy(L, 1, 7) = 'http://') Or (Copy(L, 1, 8) = 'https://')) And (Pos(' ', S) = 0) And (Pos('"', S) = 0) And
              (Pos('<', S) = 0) And (Length(S) <= 120);
End;

Function ParentDir(S : String) : String;
Var K : Integer;
Begin
  K := Length(S);
  If (K > 0) And ((Copy(S, K, 1) = '\') Or (Copy(S, K, 1) = '/')) Then K := K - 1;
  While (K > 0) And (Copy(S, K, 1) <> '\') And (Copy(S, K, 1) <> '/') Do K := K - 1;
  ParentDir := Copy(S, 1, K);
End;

Function Slugify(S : String) : String;
Const
  { lettres de base des caracteres UTF-8 C3 80 a C3 BF (A grave ... y trema) }
  Base = 'aaaaaaaceeeeiiiidnooooo-ouuuuytsaaaaaaaceeeeiiiidnooooo-ouuuuyty';
Var R, C : String; K, B, N : Integer; Dash : Boolean;
Begin
  R := ''; Dash := False;
  K := 1;
  N := Length(S);
  While K <= N Do
  Begin
    B := Ord(S[K]);
    C := '';
    If (B >= 65) And (B <= 90) Then C := Chr(B + 32)
    Else If ((B >= 97) And (B <= 122)) Or ((B >= 48) And (B <= 57)) Then C := Chr(B)
    Else If (B = $C3) And (K < N) Then
    Begin
      B := Ord(S[K + 1]);
      If (B >= $80) And (B <= $BF) Then C := Copy(Base, B - $80 + 1, 1);
      K := K + 1;
    End
    Else If (B = $C5) And (K < N) Then
    Begin
      { oe lie }
      If (Ord(S[K + 1]) = $92) Or (Ord(S[K + 1]) = $93) Then C := 'oe';
      K := K + 1;
    End
    Else If B >= $80 Then C := '';
    If (C = '') Or (C = '-') Then
    Begin
      If (R <> '') And Not Dash And (B < $80) Then
      Begin
        R := R + '-';
        Dash := True;
      End;
    End
    Else
    Begin
      R := R + C;
      Dash := False;
    End;
    K := K + 1;
  End;
  While (R <> '') And (Copy(R, Length(R), 1) = '-') Do R := Copy(R, 1, Length(R) - 1);
  If Length(R) > 70 Then R := Copy(R, 1, 70);
  While (R <> '') And (Copy(R, Length(R), 1) = '-') Do R := Copy(R, 1, Length(R) - 1);
  Slugify := R;
End;

Function StripTags(S : String) : String;
Var R : String; K, N, P : Integer; InTag : Boolean;
Begin
  R := ''; InTag := False; P := 1;
  N := Length(S);
  For K := 1 To N Do
  Begin
    If S[K] = '<' Then
    Begin
      If Not InTag Then R := R + Copy(S, P, K - P);
      InTag := True;
    End
    Else If S[K] = '>' Then
    Begin
      If InTag Then
      Begin
        InTag := False;
        P := K + 1;
        R := R + ' ';
      End;
    End;
  End;
  If Not InTag Then R := R + Copy(S, P, N - P + 1);
  R := StrReplace(R, #10, ' ');
  R := StrReplace(R, '&nbsp;', ' ');
  StripTags := R;
End;

Function Words(S : String; N : Integer) : String;
Var K, W, L : Integer; InW : Boolean;
Begin
  S := Trim(StripTags(S));
  W := 0; InW := False;
  L := Length(S);
  For K := 1 To L Do
  Begin
    If S[K] <= ' ' Then
    Begin
      If InW Then
      Begin
        W := W + 1;
        If W >= N Then
        Begin
          Words := Trim(Copy(S, 1, K - 1)) + '...';
          Exit;
        End;
      End;
      InW := False;
    End
    Else InW := True;
  End;
  Words := S;
End;

Function WordCount(S : String) : Integer;
Var K, W, L : Integer; InW : Boolean;
Begin
  S := StripTags(S);
  W := 0; InW := False;
  L := Length(S);
  For K := 1 To L Do
    If S[K] <= ' ' Then InW := False
    Else If Not InW Then
    Begin
      InW := True;
      W := W + 1;
    End;
  WordCount := W;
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

End.

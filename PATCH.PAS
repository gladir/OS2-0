{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PATCH - appliquer des correctifs (octets) a un fichier
  executable ou de donnees, en mode interactif ou automatique (/A).
}

{ PATCH [unite:][chemin]nomfich.suf [/A]

  Mode interactif (sans /A) : le fichier donne est celui a corriger.
  PATCH demande la position (deplacement hexadecimal depuis le debut du
  fichier), affiche les 16 octets qui s'y trouvent (hexadecimal et
  caracteres), puis les nouvelles valeurs : des octets hexadecimaux
  separes par des espaces, un point (.) garde l'octet en place, une ligne
  vide n'en change aucun. On recommence pour une autre position ; a la
  fin, PATCH montre la liste des changements et demande s'il faut les
  ecrire : rien n'est ecrit avant cette confirmation.

  Mode automatique (/A) : le fichier donne est un fichier de correctifs
  (comme ceux qu'IBM fournissait pour OS/2), fait de lignes :

    FILE [unite:][chemin]nomfich.suf     fichier a corriger
    VER deplacement octets...            verifier les octets en place
    CHA deplacement octets...            changer les octets
    ; commentaire

  deplacement et octets en hexadecimal (ex. VER 1A0 55 8B EC). Toutes les
  verifications (VER) d'un fichier sont faites avant le premier
  changement : si une seule ne correspond pas (fichier d'une autre
  version, ou correctif deja applique), le fichier n'est pas touche et
  PATCH le signale. Un fichier de correctifs peut contenir plusieurs
  FILE.

  Codes de sortie : 0 correctifs appliques (ou abandon demande), 1
  erreur de syntaxe ou fichier introuvable, 2 verification echouee.

  Un programme en cours d'execution ne peut pas etre corrige (fichier
  ouvert) ; faire une copie de sauvegarde avant de corriger un
  executable du systeme. }

Program Patch;

{$R-,S-,I-}

Const
  MaxChg = 4096;

Var
  ChOfs : Array[0..MaxChg - 1] Of LongInt;
  ChVal : Array[0..MaxChg - 1] Of Byte;
  NChg : LongInt;
  VerOfs : Array[0..MaxChg - 1] Of LongInt;
  VerVal : Array[0..MaxChg - 1] Of Byte;
  NVer : LongInt;
  Target : String;
  Auto : Boolean;
  FName : String;
  I : LongInt;
  A, U : String;
  ExitRc : LongInt;

Function StrToUpper(S : String) : String;
Var J : Integer;
Begin
  For J := 1 To Length(S) Do S[J] := UpCase(S[J]);
  StrToUpper := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] In [' ', #9]) Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] In [' ', #9, #13]) Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Hex(V : LongInt; D : Integer) : String;
Const H : Array[0..15] Of Char = '0123456789ABCDEF';
Var S : String; J : Integer;
Begin
  S := '';
  For J := 1 To D Do
  Begin
    S := H[V And 15] + S;
    V := V Shr 4;
  End;
  Hex := S;
End;

{ nombre hexadecimal (suffixe H permis) ; False s'il n'est pas valable }
Function HexVal(S : String; Var V : LongInt) : Boolean;
Var J, D : Integer;
Begin
  HexVal := False;
  V := 0;
  S := StrToUpper(Trim(S));
  If (Length(S) > 1) And (S[Length(S)] = 'H') Then Delete(S, Length(S), 1);
  If (Length(S) > 2) And (Copy(S, 1, 2) = '0X') Then Delete(S, 1, 2);
  If (S = '') Or (Length(S) > 8) Then Exit;
  For J := 1 To Length(S) Do
  Begin
    If S[J] In ['0'..'9'] Then D := Ord(S[J]) - 48
    Else If S[J] In ['A'..'F'] Then D := Ord(S[J]) - 55
    Else Exit;
    V := (V Shl 4) Or D;
  End;
  HexVal := True;
End;

{ mot suivant de S (separe par des espaces) }
Function NextWord(Var S : String) : String;
Var P : Integer;
Begin
  S := Trim(S);
  P := 1;
  While (P <= Length(S)) And Not (S[P] In [' ', #9, ',']) Do Inc(P);
  NextWord := Copy(S, 1, P - 1);
  Delete(S, 1, P);
End;

Function IntStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IntStr := S;
End;

Function FileLen(N : String) : LongInt;
Var F : File;
Begin
  FileLen := -1;
  Assign(F, N);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  FileLen := FileSize(F);
  Close(F);
End;

{ lire N octets (au plus 16) a la position P }
Function ReadAt(N : String; P : LongInt; Var B : Array Of Byte; Cnt : LongInt) : LongInt;
Var F : File; Got : LongInt;
Begin
  ReadAt := 0;
  Assign(F, N);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  Seek(F, P);
  Got := 0;
  If IOResult = 0 Then BlockRead(F, B, Cnt, Got);
  Close(F);
  If IOResult <> 0 Then Got := 0;
  ReadAt := Got;
End;

{ valeur actuelle de l'octet a la position P (en tenant compte des
  changements deja demandes) }
Function CurByte(P : LongInt; Var B : Byte) : Boolean;
Var J : LongInt; X : Array[0..0] Of Byte;
Begin
  For J := NChg - 1 DownTo 0 Do
    If ChOfs[J] = P Then
    Begin
      B := ChVal[J];
      CurByte := True;
      Exit;
    End;
  CurByte := ReadAt(Target, P, X, 1) = 1;
  B := X[0];
End;

Procedure AddChange(P : LongInt; V : Byte);
Var J : LongInt;
Begin
  For J := 0 To NChg - 1 Do
    If ChOfs[J] = P Then
    Begin
      ChVal[J] := V;
      Exit;
    End;
  If NChg >= MaxChg Then
  Begin
    WriteLn('PATCH : trop de changements (', MaxChg, ' octets au plus).');
    Halt(1);
  End;
  ChOfs[NChg] := P; ChVal[NChg] := V;
  Inc(NChg);
End;

{ verifier (VER) puis ecrire les changements dans Target }
Function Apply : Boolean;
Var F : File; J, W : LongInt; X : Array[0..0] Of Byte; Bad : Boolean;
Begin
  Apply := False;
  Bad := False;
  For J := 0 To NVer - 1 Do
    If (ReadAt(Target, VerOfs[J], X, 1) <> 1) Or (X[0] <> VerVal[J]) Then
    Begin
      If Not Bad Then
        WriteLn('PATCH : ', Target, ' : la v'#130'rification a '#130'chou'#130' '#133' la position ',
                Hex(VerOfs[J], 8), 'h (', Hex(X[0], 2), ' au lieu de ', Hex(VerVal[J], 2), ').');
      Bad := True;
    End;
  If Bad Then
  Begin
    WriteLn('        Le fichier n''est pas modifi'#130' (autre version, ou correctif d'#130'j'#133' appliqu'#130').');
    ExitRc := 2;
    Exit;
  End;
  If NChg = 0 Then
  Begin
    Apply := True;
    Exit;
  End;
  Assign(F, Target);
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    WriteLn('PATCH : impossible d''ouvrir ', Target, ' en '#130'criture (fichier en usage ?).');
    ExitRc := 1;
    Exit;
  End;
  For J := 0 To NChg - 1 Do
  Begin
    Seek(F, ChOfs[J]);
    X[0] := ChVal[J];
    W := 0;
    BlockWrite(F, X, 1, W);
    If (IOResult <> 0) Or (W <> 1) Then
    Begin
      Close(F);
      WriteLn('PATCH : erreur d'''#130'criture dans ', Target, ' '#133' la position ', Hex(ChOfs[J], 8), 'h.');
      ExitRc := 1;
      Exit;
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
  Apply := True;
End;

Function AskYes(Q : String) : Boolean;
Var S : String;
Begin
  Write(Q, ' (O/N) ? ');
  ReadLn(S);
  S := StrToUpper(Trim(S));
  AskYes := (S = 'O') Or (S = 'OUI') Or (S = 'Y') Or (S = 'YES');
End;

{ ------------------------------------------------------------------ }
{ Mode interactif                                                    }
{ ------------------------------------------------------------------ }

Procedure ShowBytes(P : LongInt);
Var J, N : LongInt; B : Byte; S, C : String;
Begin
  S := ''; C := ''; N := 0;
  For J := 0 To 15 Do
    If CurByte(P + J, B) Then
    Begin
      S := S + Hex(B, 2) + ' ';
      If (B >= 32) And (B < 127) Then C := C + Chr(B) Else C := C + '.';
      Inc(N);
    End;
  WriteLn(Hex(P, 8), 'h  ', S, ' ', C);
End;

Procedure Interactive;
Var Len, P, V, Q, J : LongInt; S, W : String; Xb : Array[0..0] Of Byte;
Begin
  Len := FileLen(Target);
  If Len < 0 Then
  Begin
    WriteLn('SYS0002: Le fichier ', Target, ' est introuvable.');
    Halt(1);
  End;
  WriteLn('Fichier ', Target, ' : ', Len, ' octets (', Hex(Len, 8), 'h).');
  If Not AskYes('Voulez-vous corriger ce fichier') Then Halt(0);
  Repeat
    Write('Position (d'#130'placement hexad'#130'cimal, Entr'#130'e = fin) : ');
    ReadLn(S);
    S := Trim(S);
    If S = '' Then Break;
    If Not HexVal(S, P) Or (P < 0) Or (P >= Len) Then
    Begin
      WriteLn('Position non valable (0 '#133' ', Hex(Len - 1, 8), 'h).');
      Continue;
    End;
    ShowBytes(P);
    Write('Nouveaux octets (hex, . = inchang'#130') : ');
    ReadLn(S);
    Q := P;
    While Trim(S) <> '' Do
    Begin
      W := NextWord(S);
      If W = '' Then Break;
      If Q >= Len Then
      Begin
        WriteLn('(fin du fichier : le reste est ignor'#130')');
        Break;
      End;
      If W = '.' Then Inc(Q)
      Else If HexVal(W, V) And (V >= 0) And (V <= 255) Then
      Begin
        AddChange(Q, V);
        Inc(Q);
      End
      Else
      Begin
        WriteLn('Octet non valable : ', W, ' (le reste de la ligne est ignor'#130').');
        Break;
      End;
    End;
    If Q > P Then ShowBytes(P);
  Until False;
  If NChg = 0 Then
  Begin
    WriteLn('Aucun changement.');
    Halt(0);
  End;
  WriteLn;
  WriteLn('Changements demand'#130's :');
  For J := 0 To NChg - 1 Do
  Begin
    Xb[0] := 0;
    If ReadAt(Target, ChOfs[J], Xb, 1) = 1 Then ;
    WriteLn('  ', Hex(ChOfs[J], 8), 'h : ', Hex(Xb[0], 2), ' -> ', Hex(ChVal[J], 2));
  End;
  If AskYes('Appliquer ces ' + IntStr(NChg) + ' changement(s)') Then
  Begin
    If Apply Then WriteLn(Target, ' corrig'#130' : ', NChg, ' octet(s) chang'#130'(s).');
  End
  Else WriteLn('Aucun changement '#130'crit.');
End;

{ ------------------------------------------------------------------ }
{ Mode automatique (/A)                                              }
{ ------------------------------------------------------------------ }

{ fin d'un FILE : verifier et appliquer }
Procedure FlushFile;
Begin
  If Target = '' Then Exit;
  If (NChg = 0) And (NVer = 0) Then Exit;
  If FileLen(Target) < 0 Then
  Begin
    WriteLn('SYS0002: Le fichier ', Target, ' est introuvable.');
    ExitRc := 1;
  End
  Else If Apply Then
    WriteLn(Target, ' : ', NVer, ' octet(s) v'#130'rifi'#130'(s), ', NChg, ' octet(s) chang'#130'(s).');
  NChg := 0; NVer := 0;
End;

Procedure Automatic(PName : String);
Var T : Text; S, W, K : String; P, V, Line : LongInt;
Begin
  Assign(T, PName);
  Reset(T);
  If IOResult <> 0 Then
  Begin
    WriteLn('SYS0002: Le fichier de correctifs ', PName, ' est introuvable.');
    Halt(1);
  End;
  Target := ''; Line := 0;
  While Not Eof(T) Do
  Begin
    ReadLn(T, S);
    Inc(Line);
    S := Trim(S);
    If (S = '') Or (S[1] = ';') Or (S[1] = '*') Then Continue;
    K := StrToUpper(NextWord(S));
    If K = 'FILE' Then
    Begin
      FlushFile;
      Target := Trim(S);
      If Target = '' Then
      Begin
        WriteLn('PATCH : ligne ', Line, ' : nom de fichier attendu apr'#138's FILE.');
        Close(T);
        Halt(1);
      End;
      WriteLn('Correction de ', Target, '...');
    End
    Else If (K = 'VER') Or (K = 'CHA') Then
    Begin
      If Target = '' Then
      Begin
        WriteLn('PATCH : ligne ', Line, ' : ', K, ' avant FILE.');
        Close(T);
        Halt(1);
      End;
      W := NextWord(S);
      If Not HexVal(W, P) Then
      Begin
        WriteLn('PATCH : ligne ', Line, ' : d'#130'placement non valable : ', W);
        Close(T);
        Halt(1);
      End;
      While Trim(S) <> '' Do
      Begin
        W := NextWord(S);
        If W = '' Then Break;
        If Not HexVal(W, V) Or (V > 255) Then
        Begin
          WriteLn('PATCH : ligne ', Line, ' : octet non valable : ', W);
          Close(T);
          Halt(1);
        End;
        If K = 'VER' Then
        Begin
          If NVer >= MaxChg Then
          Begin
            WriteLn('PATCH : trop de v'#130'rifications pour ', Target, '.');
            Close(T);
            Halt(1);
          End;
          VerOfs[NVer] := P; VerVal[NVer] := V;
          Inc(NVer);
        End
        Else AddChange(P, V);
        Inc(P);
      End;
    End
    Else
    Begin
      WriteLn('PATCH : ligne ', Line, ' : commande inconnue : ', K, ' (FILE, VER ou CHA).');
      Close(T);
      Halt(1);
    End;
  End;
  Close(T);
  FlushFile;
End;

Procedure Help;
Begin
  WriteLn('PATCH : Cette commande permet d''appliquer des correctifs '#133' un fichier.');
  WriteLn;
  WriteLn('Syntaxe : PATCH [unit'#130':][chemin]nomfich.suf [/A]');
  WriteLn;
  WriteLn('  sans /A   correction interactive du fichier (position et octets en hexad'#130'cimal)');
  WriteLn('  /A        le fichier donn'#130' est un fichier de correctifs :');
  WriteLn('              FILE nomfich.suf');
  WriteLn('              VER d'#130'placement octets...   (v'#130'rifier)');
  WriteLn('              CHA d'#130'placement octets...   (changer)');
End;

Begin
  Auto := False; FName := ''; ExitRc := 0; NChg := 0; NVer := 0;
  For I := 1 To ParamCount Do
  Begin
    A := ParamStr(I);
    U := StrToUpper(A);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/A' Then Auto := True
    Else If Copy(U, 1, 1) = '/' Then
    Begin
      WriteLn('SYS1003: La syntaxe de la commande est incorrecte : ', A);
      Halt(1);
    End
    Else If FName = '' Then FName := A
    Else
    Begin
      WriteLn('SYS1003: La syntaxe de la commande est incorrecte : ', A);
      Halt(1);
    End;
  End;
  If FName = '' Then
  Begin
    Help;
    Halt(1);
  End;
  If Auto Then Automatic(FName)
  Else
  Begin
    Target := FName;
    Interactive;
  End;
  Halt(ExitRc);
End.

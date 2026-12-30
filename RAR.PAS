{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (essais sous Linux))
  @description: RAR - clone de la commande RAR 6.02 en mode console :
  archives RAR 5.0 (compression LZ + Huffman, archives solides,
  chiffrement AES-256, BLAKE2sp) et lecture des archives RAR 4.x
  stockees (demande 389).
}

{ RAR <commande> [-<options>] <archive> [<@listes...>] [<fichiers...>]
      [<chemin_extraction\>]

  Realisation propre, en un seul fichier Pascal, de la commande RAR
  (console) d'apres son manuel (rar.txt de RAR 6.02) et la note
  technique publique du format d'archive RAR 5.0 de RARLAB. Aucun code
  source d'unRAR n'est repris : le compresseur et le decompresseur ont
  ete ecrits a partir de la description du format.

  Format RAR 5.0 (ecriture et lecture) :
    - signature 52 61 72 21 1A 07 01 00 ; chaque en-tete commence par
      son CRC32, sa taille et son type en entiers variables (vint : 7
      bits par octet, le bit 7 annonce un octet de plus) ;
    - en-tete principal (type 1 : archive solide, verrouillee, volume),
      en-tetes de fichier (type 2) et de service (type 3 : le
      commentaire de l'archive est le service CMT), chiffrement de
      l'archive (type 4, option -hp), fin d'archive (type 5) ;
    - zone extra des fichiers : chiffrement (AES-256, PBKDF2-HMAC-SHA256
      a 2^N tours, sel de 16 octets, controle du mot de passe),
      empreinte BLAKE2sp (option -htb), heures (FILETIME ou Unix),
      redirections (liens, copies) reconnues a la lecture.
  Compression (methodes -m1 a -m5, -m0 = stocke) : LZ77 a fenetre
  glissante (dictionnaire de 128 Ko a 4 Mo, option -md ; 4 Mo par
  defaut), recherche par chaines de hachage plus ou moins longues selon
  le niveau, evaluation paresseuse a partir de -m3, 4 distances
  precedentes (codes 258 a 261) ; codage de Huffman canonique par blocs
  (tables de 306 longueurs et symboles litteraux, 64 tranches de
  distance, 16 bas de distance, 44 longueurs repetees ; les longueurs
  des codes sont elles-memes codees par une table de 20 symboles avec
  repetitions 16 a 19). Les blocs commencent par un en-tete de 3 a 5
  octets (drapeaux, controle, taille). Un fichier qui ne se compresse
  pas est stocke (sauf dans une archive solide). Les fichiers de code
  x86 (.EXE, .DLL, .SYS, .COM...) passent par le filtre E8E9 (adresses
  des CALL/JMP rendues absolues, blocs de 64 Ko) ; -mc- le supprime.
  Archive solide (-s, -s<N>, -se) : un seul dictionnaire pour le groupe ;
  les fichiers sont tries par extension, les fichiers stockes (-ms) et
  les repertoires viennent en fin de groupe (comme le vrai RAR, et pour
  que 7-Zip lise l'archive). Supprimer ou remplacer un fichier d'un
  groupe solide recompresse les fichiers qui le suivent.
  Decompression : tout le format RAR 5.0, y compris les tables reprises
  d'un bloc a l'autre, le code 257 (repetition de la derniere
  longueur), les archives solides, les filtres DELTA, E8, E8E9 et ARM
  du vrai RAR, et les archives RAR 7 a grand dictionnaire (80 tranches
  de distance), dans la limite de la memoire (64 Mo de fenetre).
  RAR 4.x (signature 52 61 72 21 1A 07 00) : liste, test et extraction
  des fichiers stockes ; -ma4 ecrit une archive RAR 4.x stockee (sans
  compression). Les fichiers compresses au format RAR 2.9/4.x (LZ,
  PPMd, machine virtuelle) ne sont pas decompresses (message clair).

  Non pris en charge (message clair, pas de fausse reussite) :
  enregistrement de reparation Reed-Solomon (rr, -rr), volumes de
  reconstruction (rv, rc), volumes (-v) ; le chiffrement des archives
  RAR 4.x ; les liens symboliques a l'extraction.

  Archive auto-extractible (s, -sfx) : le module est DEFAULT.SFX place
  a cote de RAR.EXE, ou a defaut une copie de RAR.EXE ; un programme qui
  ne s'appelle pas RAR.EXE et porte une archive l'extrait (commande x).
  s- retire le module. r reconstruit une archive endommagee a partir des
  en-tetes valides (rebuilt.<nom>).
  Sous OS2PC, FindFirst ne garde qu'une recherche a la fois : le
  parcours des repertoires (-r) lit chaque repertoire en entier avant de
  descendre dans les sous-repertoires.

  Options par defaut : variable d'environnement RAR, puis fichier
  RAR.INI place a cote de RAR.EXE (switches= et switches_<commande>=),
  -cfg- pour les ignorer. Codes de sortie de RAR (0 a 12, 255). }

{$IFDEF FPC}{$MODE TP}{$ENDIF}
Program Rar;

{$R-,S-,I-}
{$IFDEF FPC}{$Q-}{$ENDIF}

{$IFDEF OS2PC}
Uses Dos;
{$ELSE}
Uses Dos, BaseUnix;
{$ENDIF}

Const
  RarVer = '6.02';
  {$IFDEF OS2PC}
  PSep = '\';
  {$ELSE}
  PSep = '/';
  {$ENDIF}
  { codes de sortie de RAR }
  RC_OK = 0; RC_WARN = 1; RC_FATAL = 2; RC_CRC = 3; RC_LOCK = 4; RC_WRITE = 5;
  RC_OPEN = 6; RC_USER = 7; RC_MEM = 8; RC_CREATE = 9; RC_NOFILES = 10;
  RC_PASS = 11; RC_READ = 12; RC_BREAK = 255;
  MaxEnt = 16384;               { entrees d'une archive }
  MaxArgs = 1024;               { noms de la ligne de commande et des listes }
  HBufSize = 262144;            { plus grand en-tete lu }
  IoSize = 65536;               { tampons de lecture et d'ecriture }
  MaxDecWin = 67108864;         { fenetre de decompression maximale (64 Mo) }
  MaxEncWin = 4194304;          { dictionnaire maximal du compresseur (4 Mo) }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TWords = Array[0..$1FFFFFFF] Of Word;
  PWords = ^TWords;
  TB16 = Array[0..15] Of Byte;
  TB32 = Array[0..31] Of Byte;
  PString = ^String;

{$IFDEF OS2PC}
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
{$ENDIF}

{ ==================================================================== }
{ Options et etat general                                               }
{ ==================================================================== }

Var
  Cmd : String;                 { commande (a, x, lt...) en minuscules }
  CmdArg : String;              { parametre de la commande (i=..., s...) }
  ArcName : String;             { nom de l'archive }
  NArgs : LongInt;
  Args : Array[1..MaxArgs] Of PString;   { masques de fichiers }
  DestPath : String;            { chemin d'extraction }
  ErrCode : LongInt;            { code de sortie }
  NErrors : LongInt;
  OptInul, OptIdc, OptIdd, OptIdn, OptIdp, OptIdq, OptIerr : Boolean;
  OptR, OptR0, OptRMinus : Boolean;
  OptY, OptOver, OptOverSet : Boolean;   { -o+ / -o- }
  OptOr, OptKb, OptAi, OptAc, OptAo, OptAs, OptCl, OptCu, OptCMinus : Boolean;
  OptDf, OptDw, OptEd, OptF, OptU, OptT, OptK, OptTk, OptTl, OptDs : Boolean;
  OptEp : LongInt;              { 0 : chemins relatifs ; 1 -ep ; 2 -ep1 ; 3 -ep2 ; 4 -ep3 }
  OptEp4 : String;
  OptAp : String;               { -ap }
  OptAd : LongInt;              { -ad, -ad1, -ad2 }
  OptOp : String;               { -op }
  OptMethod : LongInt;          { -m0..-m5 }
  OptDict : LongInt;            { -md en octets }
  OptMa : LongInt;              { -ma4 / -ma5 }
  OptSolid : Boolean; OptSolidN : LongInt; OptSolidE : Boolean;
  OptPswSet, OptPswNo, OptHp, OptNoFilt : Boolean;
  OptHash : LongInt;            { 0 CRC32, 1 BLAKE2sp }
  OptMs : String;               { -ms : extensions stockees }
  OptExclAttr, OptInclAttr : LongInt;
  OptSl, OptSm : LongInt;       { -sl / -sm (0 = sans) }
  OptTa, OptTb : LongInt;       { -ta / -tb / -tn / -to : heures Unix (0 = sans) }
  OptW : String;
  OptZ : String; OptZSet : Boolean;
  OptAg : String; OptAgSet : Boolean;
  OptSi : String; OptSiSet : Boolean;
  OptLog : String; OptLogSet, OptLogF : Boolean;
  OptILog : String; OptILogSet : Boolean;
  OptCfg : Boolean;
  OptListOn : Boolean;          { -@ / -@+ }
  OptRr, OptRv, OptVol, OptQo, OptOi, OptSfx : Boolean;
  OptSfxName : String;
  NExcl, NIncl : LongInt;
  Excl, Incl : Array[1..256] Of PString;   { -x et -n }
  Done : Boolean;

{ ==================================================================== }
{ Sorties                                                               }
{ ==================================================================== }

Procedure ErrWrite(Const S : String);
{$IFDEF OS2PC}
Var N, Dummy : LongInt; B : String;
Begin

  B := S;
  If Length(B) > 0 Then Dummy := DosWrite(2, LongInt(@B[1]), Length(B), LongInt(@N));
End;
{$ELSE}
Begin
  Write(ErrOutput, S);
End;
{$ENDIF}

Var
  LinePend : Boolean;

Procedure Say(Const S : String);
Begin
  If OptInul Then Exit;
  LinePend := True;
  If OptIerr Then ErrWrite(S) Else Write(S);
End;

Procedure SayLn(Const S : String);
Begin
  If OptInul Then Exit;
  LinePend := False;
  If OptIerr Then ErrWrite(S + #13#10) Else WriteLn(S);
End;

{ messages ordinaires (desactives par -idq) }
Procedure Info(Const S : String);
Begin
  If Not OptIdq Then SayLn(S);
End;

Procedure LogErr(Const S : String);
Var F : Text;
Begin
  If Not OptILogSet Then Exit;
  Assign(F, OptILog);
  Append(F);
  If IoResult <> 0 Then
  Begin
    Rewrite(F);
    If IoResult <> 0 Then Exit;
  End;
  WriteLn(F, ArcName, ' : ', S);
  Close(F);
  If IoResult <> 0 Then ;
End;

Procedure SetErr(Code : LongInt);
Begin
  If (ErrCode = RC_OK) Or ((ErrCode = RC_WARN) And (Code <> RC_OK)) Then ErrCode := Code;
End;

{ message d'erreur : toujours affiche (sauf -inul) }
Procedure Err(Code : LongInt; Const S : String);
Begin
  SetErr(Code);
  Inc(NErrors);
  If Not OptInul Then
  Begin
    If LinePend Then
    Begin
      If OptIerr Then ErrWrite(#13#10) Else WriteLn;
      LinePend := False;
    End;
    If OptIerr Then ErrWrite(S + #13#10) Else WriteLn(S);
  End;
  LogErr(S);
End;

Procedure CleanUp; Forward;

Procedure Fatal(Code : LongInt; Const S : String);
Begin
  Err(Code, S);
  CleanUp;
  Halt(ErrCode);
End;

{ ==================================================================== }
{ Chaines                                                               }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function PadL(Const S : String; N : LongInt) : String;
Var T : String;
Begin
  T := S;
  While Length(T) < N Do T := ' ' + T;
  PadL := T;
End;

Function PadR(Const S : String; N : LongInt) : String;
Var T : String;
Begin
  T := S;
  While Length(T) < N Do T := T + ' ';
  PadR := T;
End;

Function Zero2(V : LongInt) : String;
Begin
  If V < 10 Then Zero2 := '0' + IStr(V) Else Zero2 := IStr(V);
End;

Function UpStr(Const S : String) : String;
Var I : LongInt; T : String;
Begin
  T := S;
  For I := 1 To Length(T) Do
    If (T[I] >= 'a') And (T[I] <= 'z') Then T[I] := Chr(Ord(T[I]) - 32);
  UpStr := T;
End;

Function LoStr(Const S : String) : String;
Var I : LongInt; T : String;
Begin
  T := S;
  For I := 1 To Length(T) Do
    If (T[I] >= 'A') And (T[I] <= 'Z') Then T[I] := Chr(Ord(T[I]) + 32);
  LoStr := T;
End;

Function Trim(Const S : String) : String;
Var A, B : LongInt;
Begin
  A := 1; B := Length(S);
  While (A <= B) And (S[A] <= ' ') Do Inc(A);
  While (B >= A) And (S[B] <= ' ') Do Dec(B);
  Trim := Copy(S, A, B - A + 1);
End;

Function HexB(V : LongInt) : String;
Const Hx : Array[0..15] Of Char = '0123456789ABCDEF';
Begin
  HexB := Hx[(V Shr 4) And 15] + Hx[V And 15];
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexB(V Shr 24) + HexB(V Shr 16) + HexB(V Shr 8) + HexB(V);
End;

Function StrToL(Const S : String; Var V : LongInt) : Boolean;
Var C : Integer; T : LongInt;
Begin
  Val(S, T, C);
  StrToL := (C = 0) And (S <> '');
  If C = 0 Then V := T;
End;

Function NewStr(Const S : String) : PString;
Var P : PString;
Begin
  GetMem(P, Length(S) + 1);
  Move(S, P^, Length(S) + 1);
  NewStr := P;
End;

Procedure FreeStr(Var P : PString);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 1);
  P := Nil;
End;

{ taille en octets : 1234567 }
Function SizeStr(V : LongInt) : String;
Begin
  SizeStr := IStr(V);
End;

Function Ratio(P, U : LongInt) : LongInt;
Var R : Double;
Begin
  If U <= 0 Then Begin Ratio := 0; Exit; End;
  R := P;
  R := R * 100.0 / U;
  If R > 9999.0 Then R := 9999.0;
  Ratio := Round(R);
End;

{ ==================================================================== }
{ Pages de code : noms UTF-8 de RAR 5 <-> page 850 d'OS2-Zero           }
{ ==================================================================== }

Const
  Cp850Tab : Array[128..255] Of Word = (
  $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7,
  $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
  $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
  $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
  $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA,
  $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
  $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
  $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
  $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
  $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
  $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE,
  $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
  $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE,
  $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
  $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
  $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

{ texte local -> UTF-8 ; Seps : separateurs changes en '/' }
Function Utf8Of(Const S : String; Seps : Boolean) : String;
Var I, U : LongInt; T : String;
Begin
  T := '';
  For I := 1 To Length(S) Do
  Begin
    U := Ord(S[I]);
    If Seps And ((S[I] = '\') Or (S[I] = PSep)) Then T := T + '/'
    Else
    {$IFDEF OS2PC}
    If U >= 128 Then
    Begin
      U := Cp850Tab[U];
      If U < $800 Then
        T := T + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else
        T := T + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End
    Else
    {$ENDIF}
      T := T + S[I];
    If Length(T) >= 250 Then Break;
  End;
  Utf8Of := T;
End;

{ nom local -> UTF-8 (separateurs '/') }
Function ToUtf8(Const S : String) : String;
Begin
  ToUtf8 := Utf8Of(S, True);
End;

{ UTF-8 -> nom local ; '/' -> separateur local }
Function FromUtf8(P : PBytes; N : LongInt) : String;
Var I, U, K : LongInt; T : String;
Begin
  T := '';
  I := 0;
  While (I < N) And (Length(T) < 255) Do
  Begin
    U := P^[I]; Inc(I);
    If (U >= $C0) And (U < $E0) And (I < N) Then
    Begin
      U := ((U And $1F) Shl 6) Or (P^[I] And $3F); Inc(I);
    End
    Else If (U >= $E0) And (U < $F0) And (I + 1 < N) Then
    Begin
      U := ((U And $0F) Shl 12) Or ((P^[I] And $3F) Shl 6) Or (P^[I + 1] And $3F); Inc(I, 2);
    End
    Else If (U >= $F0) And (I + 2 < N) Then
    Begin
      U := $FFFF; Inc(I, 3);
    End;
    {$IFDEF OS2PC}
    If U >= 128 Then
    Begin
      K := 128;
      While (K <= 255) And (Cp850Tab[K] <> U) Do Inc(K);
      If K <= 255 Then U := K Else U := Ord('_');
    End;
    T := T + Chr(U);
    {$ELSE}
    K := 0;
    If U < 128 Then T := T + Chr(U)
    Else If U < $800 Then T := T + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
    Else T := T + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    {$ENDIF}
    If T[Length(T)] = '/' Then T[Length(T)] := PSep;
  End;
  FromUtf8 := T;
End;

{ texte UTF-8 (commentaire) -> page locale, pour l'affichage }
Function Utf8Line(Const S : String) : String;
Var B : Array[0..255] Of Byte; I : LongInt;
Begin
  For I := 1 To Length(S) Do B[I - 1] := Ord(S[I]);
  {$IFDEF OS2PC}
  Utf8Line := FromUtf8(@B, Length(S));
  {$ELSE}
  Utf8Line := S;
  {$ENDIF}
End;

{ ==================================================================== }
{ CRC32                                                                 }
{ ==================================================================== }

Var
  CrcTab : Array[0..255] Of LongInt;

Procedure InitCrc;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 0 To 7 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
    CrcTab[I] := C;
  End;
End;

Function CrcUpd(C : LongInt; P : PBytes; N : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
    C := CrcTab[(C Xor P^[I]) And $FF] Xor (C Shr 8);
  CrcUpd := C;
End;

Function Crc32(P : PBytes; N : LongInt) : LongInt;
Begin
  Crc32 := Not CrcUpd(LongInt($FFFFFFFF), P, N);
End;

{ ==================================================================== }
{ Dates : heure Unix, heure DOS, FILETIME                               }
{ ==================================================================== }

Function DaysFromCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe, MM : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then MM := M - 3 Else MM := M + 9;
  Doy := (153 * MM + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFromCivil := Era * 146097 + Doe - 719468;
End;

Procedure CivilFromDays(Z : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z := Z + 719468;
  Era := Z Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

Function MakeUnix(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Begin
  MakeUnix := DaysFromCivil(Y, Mo, D) * 86400 + H * 3600 + Mi * 60 + S;
End;

Procedure SplitUnix(U : LongInt; Var Y, Mo, D, H, Mi, S : LongInt);
Var Days, R : LongInt;
Begin
  If U < 0 Then U := 0;
  Days := U Div 86400;
  R := U Mod 86400;
  CivilFromDays(Days, Y, Mo, D);
  H := R Div 3600;
  Mi := (R Mod 3600) Div 60;
  S := R Mod 60;
End;

Function DosToUnix(DT : LongInt) : LongInt;
Var T : DateTime;
Begin
  UnpackTime(DT, T);
  If (T.Month < 1) Or (T.Month > 12) Or (T.Day < 1) Then
  Begin
    DosToUnix := 0;
    Exit;
  End;
  DosToUnix := MakeUnix(T.Year, T.Month, T.Day, T.Hour, T.Min, T.Sec);
End;

Function UnixToDos(U : LongInt) : LongInt;
Var T : DateTime; Y, Mo, D, H, Mi, S, R : LongInt;
Begin
  SplitUnix(U, Y, Mo, D, H, Mi, S);
  If Y < 1980 Then
  Begin
    Y := 1980; Mo := 1; D := 1; H := 0; Mi := 0; S := 0;
  End;
  T.Year := Y; T.Month := Mo; T.Day := D; T.Hour := H; T.Min := Mi; T.Sec := S;
  PackTime(T, R);
  UnixToDos := R;
End;

{ FILETIME (centaines de ns depuis 1601) -> heure Unix }
Function FileTimeToUnix(Lo, Hi : LongInt) : LongInt;
Var R : Double;
Begin
  R := Hi;
  If R < 0 Then R := R + 4294967296.0;
  R := R * 4294967296.0;
  If Lo < 0 Then R := R + 4294967296.0 + Lo Else R := R + Lo;
  R := R / 10000000.0 - 11644473600.0;
  If (R < 0.0) Or (R > 2147483647.0) Then FileTimeToUnix := 0
  Else FileTimeToUnix := Trunc(R);
End;

Function NowUnix : LongInt;
Var Y, Mo, D, Dw, H, Mi, S, S100 : Word;
Begin
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, S, S100);
  NowUnix := MakeUnix(Y, Mo, D, H, Mi, S);
End;

Function DateStr(U : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  SplitUnix(U, Y, Mo, D, H, Mi, S);
  DateStr := IStr(Y) + '-' + Zero2(Mo) + '-' + Zero2(D) + ' ' + Zero2(H) + ':' + Zero2(Mi);
End;

Function DateStrS(U : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  SplitUnix(U, Y, Mo, D, H, Mi, S);
  DateStrS := IStr(Y) + '-' + Zero2(Mo) + '-' + Zero2(D) + ' ' + Zero2(H) + ':' + Zero2(Mi) + ':' + Zero2(S);
End;

{ ==================================================================== }
{ Noms et masques                                                       }
{ ==================================================================== }

Function IsSep(C : Char) : Boolean;
Begin
  IsSep := (C = '\') Or (C = '/');
End;

Function SameCh(A, B : Char) : Boolean;
Begin
  {$IFDEF OS2PC}
  SameCh := UpCase(A) = UpCase(B);
  {$ELSE}
  SameCh := A = B;
  {$ENDIF}
End;

Function SameName(Const A, B : String) : Boolean;
Var I : LongInt;
Begin
  SameName := False;
  If Length(A) <> Length(B) Then Exit;
  For I := 1 To Length(A) Do
    If Not (SameCh(A[I], B[I]) Or (IsSep(A[I]) And IsSep(B[I]))) Then Exit;
  SameName := True;
End;

{ jokers * et ? ; '*' passe aussi les separateurs }
Function WildMatch(Const P, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(P)) And (P[I] = '*') Then
    Begin
      SI := I; SJ := J; Inc(I);
    End
    Else If (I <= Length(P)) And ((P[I] = '?') Or SameCh(P[I], S[J]) Or (IsSep(P[I]) And IsSep(S[J]))) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If SI > 0 Then
    Begin
      I := SI + 1; Inc(SJ); J := SJ;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (I <= Length(P)) And (P[I] = '*') Do Inc(I);
  WildMatch := I > Length(P);
End;

Function HasWild(Const S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

Function HasSep(Const S : String) : Boolean;
Begin
  HasSep := (Pos('\', S) > 0) Or (Pos('/', S) > 0);
End;

{ dernier element d'un chemin }
Function BaseName(Const S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And Not IsSep(S[I]) And (S[I] <> ':') Do Dec(I);
  BaseName := Copy(S, I + 1, 255);
End;

{ repertoire d'un chemin, avec son separateur final ('' s'il n'y en a pas) }
Function DirName(Const S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And Not IsSep(S[I]) And (S[I] <> ':') Do Dec(I);
  DirName := Copy(S, 1, I);
End;

Function FileExt(Const S : String) : String;
Var B : String; I : LongInt;
Begin
  B := BaseName(S);
  I := Length(B);
  While (I > 0) And (B[I] <> '.') Do Dec(I);
  If I = 0 Then FileExt := '' Else FileExt := Copy(B, I + 1, 255);
End;

Function LocalSep(Const S : String) : String;
Var I : LongInt; T : String;
Begin
  T := S;
  For I := 1 To Length(T) Do
    If IsSep(T[I]) Then T[I] := PSep;
  LocalSep := T;
End;

Function AddSep(Const S : String) : String;
Begin
  If (S = '') Or IsSep(S[Length(S)]) Or (S[Length(S)] = ':') Then AddSep := S
  Else AddSep := S + PSep;
End;

{ masque d'entree d'archive : RAR compare "*.txt" au nom seul, un nom
  sans joker au chemin entier (ou a un repertoire parent) }
Function MaskMatch(Const Mask, Name : String) : Boolean;
Var M : String; L : LongInt;
Begin
  M := Mask;
  { *.* = tout }
  L := Length(M);
  If (L >= 3) And (Copy(M, L - 2, 3) = '*.*') Then M := Copy(M, 1, L - 2);
  While (M <> '') And IsSep(M[1]) Do Delete(M, 1, 1);
  If (M = '') Or (M = '*') Then
  Begin
    MaskMatch := True;
    Exit;
  End;
  If HasWild(M) Then
  Begin
    If Not HasSep(M) Then MaskMatch := WildMatch(M, BaseName(Name)) Or WildMatch(M, Name)
    Else MaskMatch := WildMatch(M, Name);
  End
  Else
  Begin
    If IsSep(M[Length(M)]) Then M := Copy(M, 1, Length(M) - 1);
    MaskMatch := SameName(M, Name) Or
      ((Length(Name) > Length(M)) And SameName(M, Copy(Name, 1, Length(M))) And IsSep(Name[Length(M) + 1]));
  End;
End;

{ -x et -n appliques a un nom (d'archive ou de disque) }
Function Excluded(Const Name : String) : Boolean;
Var I : LongInt; B : Boolean;
Begin
  Excluded := False;
  For I := 1 To NExcl Do
    If MaskMatch(Excl[I]^, Name) Or WildMatch(Excl[I]^, BaseName(Name)) Then
    Begin
      Excluded := True;
      Exit;
    End;
  If NIncl > 0 Then
  Begin
    B := False;
    For I := 1 To NIncl Do
      If MaskMatch(Incl[I]^, Name) Or WildMatch(Incl[I]^, BaseName(Name)) Then B := True;
    If Not B Then Excluded := True;
  End;
End;

{ ==================================================================== }
{ Aleatoire (sel et vecteurs d'initialisation du chiffrement)           }
{ ==================================================================== }

Var
  RndPool : Array[0..15] Of LongInt;
  RndCtr : LongInt;

{$IFDEF OS2PC}
Function Rdtsc : LongInt;
Var V : LongInt;
Begin
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  Rdtsc := V;
End;
{$ENDIF}

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32); Forward;

Procedure RandFill(P : PBytes; N : LongInt);
Var K, I : LongInt; T : TB32; H, Mi, S, S100 : Word;
{$IFNDEF OS2PC}
    F : File; Got : LongInt;
{$ENDIF}
Begin
  {$IFNDEF OS2PC}
  Assign(F, '/dev/urandom');
  FileMode := 0;
  Reset(F, 1);
  If IoResult = 0 Then
  Begin
    BlockRead(F, P^, N, Got);
    Close(F);
    FileMode := 2;
    If Got = N Then Exit;
  End;
  FileMode := 2;
  {$ENDIF}
  K := 0;
  While K < N Do
  Begin
    Inc(RndCtr);
    GetTime(H, Mi, S, S100);
    RndPool[RndCtr And 15] := RndPool[RndCtr And 15] Xor (S100 + S * 100 + Mi * 6000) Xor (RndCtr Shl 16);
    {$IFDEF OS2PC}
    RndPool[(RndCtr + 3) And 15] := RndPool[(RndCtr + 3) And 15] Xor Rdtsc;
    RndPool[(RndCtr + 7) And 15] := RndPool[(RndCtr + 7) And 15] Xor KTicks;
    {$ENDIF}
    RndPool[(RndCtr + 11) And 15] := RndPool[(RndCtr + 11) And 15] Xor NowUnix;
    Sha256(@RndPool, SizeOf(RndPool), T);
    For I := 0 To 7 Do
      RndPool[I] := RndPool[I] Xor (T[I * 4] Or (T[I * 4 + 1] Shl 8) Or (T[I * 4 + 2] Shl 16) Or (T[I * 4 + 3] Shl 24));
    T[0] := T[0] Xor $A5;
    Sha256(@T, 32, T);
    For I := 0 To 31 Do
      If K + I < N Then P^[K + I] := T[I];
    K := K + 32;
  End;
End;

{ ==================================================================== }
{ SHA-256, HMAC-SHA256 et PBKDF2 (cles du chiffrement de RAR 5.0)       }
{ ==================================================================== }

Const
  ShK : Array[0..63] Of LongInt = (
    $428A2F98, $71374491, LongInt($B5C0FBCF), LongInt($E9B5DBA5), $3956C25B, $59F111F1, LongInt($923F82A4), LongInt($AB1C5ED5),
    LongInt($D807AA98), $12835B01, $243185BE, $550C7DC3, $72BE5D74, LongInt($80DEB1FE), LongInt($9BDC06A7), LongInt($C19BF174),
    LongInt($E49B69C1), LongInt($EFBE4786), $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,
    LongInt($983E5152), LongInt($A831C66D), LongInt($B00327C8), LongInt($BF597FC7), LongInt($C6E00BF3), LongInt($D5A79147), $06CA6351, $14292967,
    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, LongInt($81C2C92E), LongInt($92722C85),
    LongInt($A2BFE8A1), LongInt($A81A664B), LongInt($C24B8B70), LongInt($C76C51A3), LongInt($D192E819), LongInt($D6990624), LongInt($F40E3585), $106AA070,
    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,
    $748F82EE, $78A5636F, LongInt($84C87814), LongInt($8CC70208), LongInt($90BEFFFA), LongInt($A4506CEB), LongInt($BEF9A3F7), LongInt($C67178F2));
  ShIv : Array[0..7] Of LongInt = ($6A09E667, LongInt($BB67AE85), $3C6EF372, LongInt($A54FF53A),
    $510E527F, LongInt($9B05688C), $1F83D9AB, $5BE0CD19);

Type
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;

Function Ror32(X, N : LongInt) : LongInt;
Begin
  Ror32 := (X Shr N) Or (X Shl (32 - N));
End;

Procedure ShaInit(Var C : TSha);
Var I : LongInt;
Begin
  For I := 0 To 7 Do C.H[I] := ShIv[I];
  C.N := 0; C.T := 0;
End;

Procedure ShaBlock(Var C : TSha);
Var W : Array[0..63] Of LongInt;
    A, B, Cc, D, E, F, G, H, T1, T2, I, X : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (C.B[I * 4] Shl 24) Or (C.B[I * 4 + 1] Shl 16) Or (C.B[I * 4 + 2] Shl 8) Or C.B[I * 4 + 3];
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    T1 := Ror32(X, 7) Xor Ror32(X, 18) Xor (X Shr 3);
    X := W[I - 2];
    T2 := Ror32(X, 17) Xor Ror32(X, 19) Xor (X Shr 10);
    W[I] := W[I - 16] + T1 + W[I - 7] + T2;
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];
  For I := 0 To 63 Do
  Begin
    T1 := H + (Ror32(E, 6) Xor Ror32(E, 11) Xor Ror32(E, 25)) + ((E And F) Xor ((Not E) And G)) + ShK[I] + W[I];
    T2 := (Ror32(A, 2) Xor Ror32(A, 13) Xor Ror32(A, 22)) + ((A And B) Xor (A And Cc) Xor (B And Cc));
    H := G; G := F; F := E; E := D + T1;
    D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;
End;

Procedure ShaUpd(Var C : TSha; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K];
    Inc(C.N);
    If C.N = 64 Then
    Begin
      ShaBlock(C);
      C.N := 0;
    End;
  End;
  C.T := C.T + N;
End;

Procedure ShaFinal(Var C0 : TSha; Var Out_ : TB32);
Var C : TSha; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
Begin
  C := C0;
  L := C.T;
  Pd[0] := $80;
  I := 1;
  While ((C.N + I) Mod 64) <> 56 Do
  Begin
    Pd[I] := 0;
    Inc(I);
  End;
  Pd[I] := 0; Pd[I + 1] := 0; Pd[I + 2] := 0; Pd[I + 3] := (L Shr 29) And 7;
  V := L Shl 3;
  Pd[I + 4] := (V Shr 24) And 255; Pd[I + 5] := (V Shr 16) And 255; Pd[I + 6] := (V Shr 8) And 255; Pd[I + 7] := V And 255;
  ShaUpd(C, @Pd, I + 8);
  For I := 0 To 7 Do
  Begin
    V := C.H[I];
    Out_[I * 4] := (V Shr 24) And 255; Out_[I * 4 + 1] := (V Shr 16) And 255;
    Out_[I * 4 + 2] := (V Shr 8) And 255; Out_[I * 4 + 3] := V And 255;
  End;
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
End;

{ HMAC avec etats interne et externe precalcules (PBKDF2 rapide) }
Type
  THmac = Record
    Inner, Outer : TSha;
  End;

Procedure HmacKey(Var Hm : THmac; K : PBytes; KN : LongInt);
Var Kb : Array[0..63] Of Byte; I : LongInt; T : TB32;
Begin
  For I := 0 To 63 Do Kb[I] := 0;
  If KN > 64 Then
  Begin
    Sha256(K, KN, T);
    For I := 0 To 31 Do Kb[I] := T[I];
  End
  Else
    For I := 0 To KN - 1 Do Kb[I] := K^[I];
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;
  ShaInit(Hm.Inner);
  ShaUpd(Hm.Inner, @Kb, 64);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  ShaInit(Hm.Outer);
  ShaUpd(Hm.Outer, @Kb, 64);
End;

Procedure HmacRun(Var Hm : THmac; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var C : TSha; T : TB32;
Begin
  C := Hm.Inner;
  ShaUpd(C, M, MN);
  ShaFinal(C, T);
  C := Hm.Outer;
  ShaUpd(C, @T, 32);
  ShaFinal(C, Out_);
End;

{ PBKDF2-HMAC-SHA256 de RAR 5.0 : cle (2^N tours), puis 16 et 16 tours
  de plus pour la cle des sommes de controle et le controle du mot de passe }
Procedure RarPbkdf2(Const Psw : String; Salt : PBytes; Count : LongInt;
                    Var Key, HashKey, PswVal : TB32);
Var Hm : THmac; SD : Array[0..19] Of Byte; U, Fn : TB32; I, J, K, Cnt : LongInt;
    Pw : Array[0..255] Of Byte;
Begin
  For I := 1 To Length(Psw) Do Pw[I - 1] := Ord(Psw[I]);
  HmacKey(Hm, @Pw, Length(Psw));
  For I := 0 To 15 Do SD[I] := Salt^[I];
  SD[16] := 0; SD[17] := 0; SD[18] := 0; SD[19] := 1;
  HmacRun(Hm, @SD, 20, U);
  Fn := U;
  For I := 0 To 2 Do
  Begin
    If I = 0 Then Cnt := Count - 1 Else Cnt := 16;
    For J := 1 To Cnt Do
    Begin
      HmacRun(Hm, @U, 32, U);
      For K := 0 To 31 Do Fn[K] := Fn[K] Xor U[K];
    End;
    If I = 0 Then Key := Fn Else If I = 1 Then HashKey := Fn Else PswVal := Fn;
  End;
End;

{ ==================================================================== }
{ AES-256 (chiffrement et dechiffrement, mode CBC)                      }
{ ==================================================================== }

Const
  SBox : Array[0..255] Of Byte = (
    $63, $7C, $77, $7B, $F2, $6B, $6F, $C5, $30, $01, $67, $2B, $FE, $D7, $AB, $76,
    $CA, $82, $C9, $7D, $FA, $59, $47, $F0, $AD, $D4, $A2, $AF, $9C, $A4, $72, $C0,
    $B7, $FD, $93, $26, $36, $3F, $F7, $CC, $34, $A5, $E5, $F1, $71, $D8, $31, $15,
    $04, $C7, $23, $C3, $18, $96, $05, $9A, $07, $12, $80, $E2, $EB, $27, $B2, $75,
    $09, $83, $2C, $1A, $1B, $6E, $5A, $A0, $52, $3B, $D6, $B3, $29, $E3, $2F, $84,
    $53, $D1, $00, $ED, $20, $FC, $B1, $5B, $6A, $CB, $BE, $39, $4A, $4C, $58, $CF,
    $D0, $EF, $AA, $FB, $43, $4D, $33, $85, $45, $F9, $02, $7F, $50, $3C, $9F, $A8,
    $51, $A3, $40, $8F, $92, $9D, $38, $F5, $BC, $B6, $DA, $21, $10, $FF, $F3, $D2,
    $CD, $0C, $13, $EC, $5F, $97, $44, $17, $C4, $A7, $7E, $3D, $64, $5D, $19, $73,
    $60, $81, $4F, $DC, $22, $2A, $90, $88, $46, $EE, $B8, $14, $DE, $5E, $0B, $DB,
    $E0, $32, $3A, $0A, $49, $06, $24, $5C, $C2, $D3, $AC, $62, $91, $95, $E4, $79,
    $E7, $C8, $37, $6D, $8D, $D5, $4E, $A9, $6C, $56, $F4, $EA, $65, $7A, $AE, $08,
    $BA, $78, $25, $2E, $1C, $A6, $B4, $C6, $E8, $DD, $74, $1F, $4B, $BD, $8B, $8A,
    $70, $3E, $B5, $66, $48, $03, $F6, $0E, $61, $35, $57, $B9, $86, $C1, $1D, $9E,
    $E1, $F8, $98, $11, $69, $D9, $8E, $94, $9B, $1E, $87, $E9, $CE, $55, $28, $DF,
    $8C, $A1, $89, $0D, $BF, $E6, $42, $68, $41, $99, $2D, $0F, $B0, $54, $BB, $16);

Type
  TAes = Record
    Rk : Array[0..239] Of Byte;
    Iv : TB16;
  End;

Var
  InvSBox, Mul2, Mul3, Mul9, Mul11, Mul13, Mul14 : Array[0..255] Of Byte;

Function GMul(A, B : LongInt) : LongInt;
Var R, I : LongInt;
Begin
  R := 0;
  For I := 0 To 7 Do
  Begin
    If (B And 1) <> 0 Then R := R Xor A;
    A := A Shl 1;
    If (A And $100) <> 0 Then A := A Xor $11B;
    B := B Shr 1;
  End;
  GMul := R And 255;
End;

Procedure AesInitTables;
Var I : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    InvSBox[SBox[I]] := I;
    Mul2[I] := GMul(I, 2); Mul3[I] := GMul(I, 3);
    Mul9[I] := GMul(I, 9); Mul11[I] := GMul(I, 11);
    Mul13[I] := GMul(I, 13); Mul14[I] := GMul(I, 14);
  End;
End;

Procedure AesSetKey(Var A : TAes; Key : PBytes);
Var I, J, Rc : LongInt; T : Array[0..3] Of Byte; X : Byte;
Begin
  For I := 0 To 31 Do A.Rk[I] := Key^[I];
  Rc := 1;
  I := 32;
  While I < 240 Do
  Begin
    For J := 0 To 3 Do T[J] := A.Rk[I - 4 + J];
    If (I Mod 32) = 0 Then
    Begin
      X := T[0]; T[0] := T[1]; T[1] := T[2]; T[2] := T[3]; T[3] := X;
      For J := 0 To 3 Do T[J] := SBox[T[J]];
      T[0] := T[0] Xor Rc;
      Rc := Mul2[Rc];
    End
    Else If (I Mod 32) = 16 Then
      For J := 0 To 3 Do T[J] := SBox[T[J]];
    For J := 0 To 3 Do A.Rk[I + J] := A.Rk[I - 32 + J] Xor T[J];
    I := I + 4;
  End;
End;

Procedure AesEncBlk(Var A : TAes; Var S : TB16);
Var T : TB16; R, C, A0, A1, A2, A3, I : LongInt;
Begin
  For I := 0 To 15 Do S[I] := S[I] Xor A.Rk[I];
  For R := 1 To 14 Do
  Begin
    For C := 0 To 3 Do
    Begin
      T[C * 4] := SBox[S[C * 4]];
      T[C * 4 + 1] := SBox[S[((C + 1) And 3) * 4 + 1]];
      T[C * 4 + 2] := SBox[S[((C + 2) And 3) * 4 + 2]];
      T[C * 4 + 3] := SBox[S[((C + 3) And 3) * 4 + 3]];
    End;
    If R < 14 Then
    Begin
      For C := 0 To 3 Do
      Begin
        A0 := T[C * 4]; A1 := T[C * 4 + 1]; A2 := T[C * 4 + 2]; A3 := T[C * 4 + 3];
        S[C * 4] := Mul2[A0] Xor Mul3[A1] Xor A2 Xor A3;
        S[C * 4 + 1] := A0 Xor Mul2[A1] Xor Mul3[A2] Xor A3;
        S[C * 4 + 2] := A0 Xor A1 Xor Mul2[A2] Xor Mul3[A3];
        S[C * 4 + 3] := Mul3[A0] Xor A1 Xor A2 Xor Mul2[A3];
      End;
    End
    Else
      For I := 0 To 15 Do S[I] := T[I];
    For I := 0 To 15 Do S[I] := S[I] Xor A.Rk[R * 16 + I];
  End;
End;

Procedure AesDecBlk(Var A : TAes; Var S : TB16);
Var T : TB16; R, C, A0, A1, A2, A3, I : LongInt;
Begin
  For I := 0 To 15 Do S[I] := S[I] Xor A.Rk[224 + I];
  For R := 13 DownTo 0 Do
  Begin
    { InvShiftRows + InvSubBytes }
    For C := 0 To 3 Do
    Begin
      T[C * 4] := InvSBox[S[C * 4]];
      T[((C + 1) And 3) * 4 + 1] := InvSBox[S[C * 4 + 1]];
      T[((C + 2) And 3) * 4 + 2] := InvSBox[S[C * 4 + 2]];
      T[((C + 3) And 3) * 4 + 3] := InvSBox[S[C * 4 + 3]];
    End;
    For I := 0 To 15 Do T[I] := T[I] Xor A.Rk[R * 16 + I];
    If R > 0 Then
    Begin
      For C := 0 To 3 Do
      Begin
        A0 := T[C * 4]; A1 := T[C * 4 + 1]; A2 := T[C * 4 + 2]; A3 := T[C * 4 + 3];
        S[C * 4] := Mul14[A0] Xor Mul11[A1] Xor Mul13[A2] Xor Mul9[A3];
        S[C * 4 + 1] := Mul9[A0] Xor Mul14[A1] Xor Mul11[A2] Xor Mul13[A3];
        S[C * 4 + 2] := Mul13[A0] Xor Mul9[A1] Xor Mul14[A2] Xor Mul11[A3];
        S[C * 4 + 3] := Mul11[A0] Xor Mul13[A1] Xor Mul9[A2] Xor Mul14[A3];
      End;
    End
    Else
      For I := 0 To 15 Do S[I] := T[I];
  End;
End;

{ CBC : N multiple de 16 }
Procedure AesCbcEnc(Var A : TAes; P : PBytes; N : LongInt);
Var I, J : LongInt; B : TB16;
Begin
  I := 0;
  While I + 16 <= N Do
  Begin
    For J := 0 To 15 Do B[J] := P^[I + J] Xor A.Iv[J];
    AesEncBlk(A, B);
    For J := 0 To 15 Do
    Begin
      P^[I + J] := B[J];
      A.Iv[J] := B[J];
    End;
    I := I + 16;
  End;
End;

Procedure AesCbcDec(Var A : TAes; P : PBytes; N : LongInt);
Var I, J : LongInt; B, C : TB16;
Begin
  I := 0;
  While I + 16 <= N Do
  Begin
    For J := 0 To 15 Do
    Begin
      B[J] := P^[I + J];
      C[J] := B[J];
    End;
    AesDecBlk(A, B);
    For J := 0 To 15 Do
    Begin
      P^[I + J] := B[J] Xor A.Iv[J];
      A.Iv[J] := C[J];
    End;
    I := I + 16;
  End;
End;

{ ==================================================================== }
{ Cles derivees du mot de passe (memorisees par sel)                    }
{ ==================================================================== }

Type
  TKeyRec = Record
    Used : Boolean;
    Salt : TB16;
    Kdf : LongInt;
    Key, HashKey : TB32;
    Check : Array[0..7] Of Byte;
  End;

Var
  KeyCache : Array[0..7] Of TKeyRec;
  KeyNext : LongInt;
  Password : String;
  PasswordSet : Boolean;

Function GetPassword : Boolean; Forward;

{ cle de la paire (sel, nombre de tours) ; rend l'indice dans le cache }
Function DeriveKey(Salt : PBytes; Kdf : LongInt) : LongInt;
Var I, J : LongInt; Same : Boolean; Key, HK, PV : TB32; Pw : String;
Begin
  For I := 0 To 7 Do
    If KeyCache[I].Used And (KeyCache[I].Kdf = Kdf) Then
    Begin
      Same := True;
      For J := 0 To 15 Do If KeyCache[I].Salt[J] <> Salt^[J] Then Same := False;
      If Same Then
      Begin
        DeriveKey := I;
        Exit;
      End;
    End;
  If Not GetPassword Then Fatal(RC_PASS, 'Mot de passe requis');
  Pw := Utf8Of(Password, False);
  RarPbkdf2(Pw, Salt, LongInt(1) Shl Kdf, Key, HK, PV);
  I := KeyNext;
  KeyNext := (KeyNext + 1) And 7;
  KeyCache[I].Used := True;
  KeyCache[I].Kdf := Kdf;
  For J := 0 To 15 Do KeyCache[I].Salt[J] := Salt^[J];
  KeyCache[I].Key := Key;
  KeyCache[I].HashKey := HK;
  For J := 0 To 7 Do KeyCache[I].Check[J] := 0;
  For J := 0 To 31 Do KeyCache[I].Check[J And 7] := KeyCache[I].Check[J And 7] Xor PV[J];
  DeriveKey := I;
End;

{ somme de controle "ajustee" (drapeau 2 du chiffrement) : HMAC du CRC }
Function CrcToMac(Crc : LongInt; Var HK : TB32) : LongInt;
Var Hm : THmac; B : Array[0..3] Of Byte; D : TB32; I, R : LongInt;
Begin
  B[0] := Crc And 255; B[1] := (Crc Shr 8) And 255; B[2] := (Crc Shr 16) And 255; B[3] := (Crc Shr 24) And 255;
  HmacKey(Hm, @HK, 32);
  HmacRun(Hm, @B, 4, D);
  R := 0;
  For I := 0 To 31 Do R := R Xor (LongInt(D[I]) Shl ((I And 3) * 8));
  CrcToMac := R;
End;

Procedure HashToMac(Var H : TB32; Var HK : TB32);
Var Hm : THmac; D : TB32;
Begin
  HmacKey(Hm, @HK, 32);
  HmacRun(Hm, @H, 32, D);
  H := D;
End;

{ ==================================================================== }
{ BLAKE2sp (option -htb)                                                }
{ ==================================================================== }

Const
  B2Sigma : Array[0..9, 0..15] Of Byte = (
    (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15),
    (14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3),
    (11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4),
    (7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8),
    (9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13),
    (2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9),
    (12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11),
    (13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10),
    (6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5),
    (10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0));

Type
  TB2s = Record
    H : Array[0..7] Of LongInt;
    T : LongInt;
    Buf : Array[0..63] Of Byte;
    BufLen : LongInt;
    LastNode : Boolean;
  End;
  TB2sp = Record
    Leaf : Array[0..7] Of TB2s;
    Root : TB2s;
    Total : LongInt;
  End;

Procedure B2Compress(Var S : TB2s; Last : Boolean);
Var V, M : Array[0..15] Of LongInt; I, R : LongInt;
  Procedure G(A, B, C, D, X, Y : LongInt);
  Begin
    V[A] := V[A] + V[B] + X; V[D] := Ror32(V[D] Xor V[A], 16);
    V[C] := V[C] + V[D]; V[B] := Ror32(V[B] Xor V[C], 12);
    V[A] := V[A] + V[B] + Y; V[D] := Ror32(V[D] Xor V[A], 8);
    V[C] := V[C] + V[D]; V[B] := Ror32(V[B] Xor V[C], 7);
  End;
Begin
  For I := 0 To 15 Do
    M[I] := S.Buf[I * 4] Or (S.Buf[I * 4 + 1] Shl 8) Or (S.Buf[I * 4 + 2] Shl 16) Or (S.Buf[I * 4 + 3] Shl 24);
  For I := 0 To 7 Do
  Begin
    V[I] := S.H[I];
    V[I + 8] := ShIv[I];
  End;
  V[12] := V[12] Xor S.T;
  If Last Then
  Begin
    V[14] := Not V[14];
    If S.LastNode Then V[15] := Not V[15];
  End;
  For R := 0 To 9 Do
  Begin
    G(0, 4, 8, 12, M[B2Sigma[R, 0]], M[B2Sigma[R, 1]]);
    G(1, 5, 9, 13, M[B2Sigma[R, 2]], M[B2Sigma[R, 3]]);
    G(2, 6, 10, 14, M[B2Sigma[R, 4]], M[B2Sigma[R, 5]]);
    G(3, 7, 11, 15, M[B2Sigma[R, 6]], M[B2Sigma[R, 7]]);
    G(0, 5, 10, 15, M[B2Sigma[R, 8]], M[B2Sigma[R, 9]]);
    G(1, 6, 11, 12, M[B2Sigma[R, 10]], M[B2Sigma[R, 11]]);
    G(2, 7, 8, 13, M[B2Sigma[R, 12]], M[B2Sigma[R, 13]]);
    G(3, 4, 9, 14, M[B2Sigma[R, 14]], M[B2Sigma[R, 15]]);
  End;
  For I := 0 To 7 Do S.H[I] := S.H[I] Xor V[I] Xor V[I + 8];
End;

{ Offset : numero du noeud ; Depth : profondeur (0 feuille, 1 racine) }
Procedure B2Init(Var S : TB2s; Offset, Depth : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 7 Do S.H[I] := ShIv[I];
  { octets 0..3 : 32 (sortie), 0 (cle), 8 (eventail), 2 (profondeur) }
  S.H[0] := S.H[0] Xor $02080020;
  S.H[2] := S.H[2] Xor Offset;
  { octets 14 et 15 : profondeur du noeud et taille interne (32) }
  S.H[3] := S.H[3] Xor ((Depth Shl 16) Or ($20 Shl 24));
  S.T := 0;
  S.BufLen := 0;
  S.LastNode := False;
  For I := 0 To 63 Do S.Buf[I] := 0;
End;

Procedure B2Update(Var S : TB2s; P : PBytes; N : LongInt);
Var I, K : LongInt;
Begin
  I := 0;
  While I < N Do
  Begin
    If S.BufLen = 64 Then
    Begin
      S.T := S.T + 64;
      B2Compress(S, False);
      S.BufLen := 0;
    End;
    K := 64 - S.BufLen;
    If K > N - I Then K := N - I;
    Move(P^[I], S.Buf[S.BufLen], K);
    S.BufLen := S.BufLen + K;
    I := I + K;
  End;
End;

Procedure B2Final(Var S : TB2s; Var Out_ : TB32);
Var I : LongInt;
Begin
  S.T := S.T + S.BufLen;
  For I := S.BufLen To 63 Do S.Buf[I] := 0;
  B2Compress(S, True);
  For I := 0 To 7 Do
  Begin
    Out_[I * 4] := S.H[I] And 255; Out_[I * 4 + 1] := (S.H[I] Shr 8) And 255;
    Out_[I * 4 + 2] := (S.H[I] Shr 16) And 255; Out_[I * 4 + 3] := (S.H[I] Shr 24) And 255;
  End;
End;

Procedure B2spInit(Var S : TB2sp);
Var I : LongInt;
Begin
  For I := 0 To 7 Do B2Init(S.Leaf[I], I, 0);
  S.Leaf[7].LastNode := True;
  B2Init(S.Root, 0, 1);
  S.Root.LastNode := True;
  S.Total := 0;
End;

{ les blocs de 64 octets vont aux feuilles a tour de role }
Procedure B2spUpdate(Var S : TB2sp; P : PBytes; N : LongInt);
Var I, K, L : LongInt;
Begin
  I := 0;
  While I < N Do
  Begin
    L := (S.Total Shr 6) And 7;
    K := 64 - (S.Total And 63);
    If K > N - I Then K := N - I;
    B2Update(S.Leaf[L], @P^[I], K);
    S.Total := S.Total + K;
    I := I + K;
  End;
End;

Procedure B2spFinal(Var S : TB2sp; Var Out_ : TB32);
Var I : LongInt; H : TB32;
Begin
  For I := 0 To 7 Do
  Begin
    B2Final(S.Leaf[I], H);
    B2Update(S.Root, @H, 32);
  End;
  B2Final(S.Root, Out_);
End;

{ ==================================================================== }
{ Codes de Huffman (communs au compresseur et au decompresseur)        }
{ ==================================================================== }

Const
  NC = 306;          { litteraux 0..255, filtre 256, repetition 257, distances 258..261, longueurs 262.. }
  DC5 = 64;          { tranches de distance (RAR 5) }
  DCX = 80;          { tranches de distance (RAR 7, grand dictionnaire) }
  LDC = 16;          { 4 bits bas des grandes distances }
  RC = 44;           { longueurs des codes 258..261 }
  BC = 20;           { table des longueurs }
  MaxSym = 446;      { NC + DCX + LDC + RC }

Type
  TFreq = Array[0..MaxSym - 1] Of LongInt;
  TLens = Array[0..MaxSym - 1] Of Byte;

{ longueurs de codes de Huffman limitees a MaxBits (au moins deux symboles) }
Procedure BuildLens(Var F : TFreq; N : LongInt; Var Lens : TLens; MaxBits : LongInt);
Var W, Ch1, Ch2, Dep : Array[0..2 * MaxSym] Of LongInt;
    Leaf : Array[0..MaxSym - 1] Of LongInt;
    Fr : TFreq;
    NL, I, J, K, T, Q1, Q2, NInt, A, B, MaxD : LongInt;
  Function PickMin : LongInt;
  Begin
    If (Q1 < NL) And ((Q2 >= NInt) Or (W[Leaf[Q1]] <= W[NL + Q2])) Then
    Begin
      PickMin := Leaf[Q1]; Inc(Q1);
    End
    Else
    Begin
      PickMin := NL + Q2; Inc(Q2);
    End;
  End;
Begin
  For I := 0 To N - 1 Do Fr[I] := F[I];
  NL := 0;
  For I := 0 To N - 1 Do If Fr[I] > 0 Then Inc(NL);
  If NL < 2 Then
  Begin
    I := 0;
    While (NL < 2) And (I < N) Do
    Begin
      If Fr[I] = 0 Then
      Begin
        Fr[I] := 1; Inc(NL);
      End;
      Inc(I);
    End;
  End;
  Repeat
    { feuilles triees par poids (tri par insertion) }
    NL := 0;
    For I := 0 To N - 1 Do Lens[I] := 0;
    For I := 0 To N - 1 Do
      If Fr[I] > 0 Then
      Begin
        Leaf[NL] := I;
        Inc(NL);
      End;
    { les feuilles sont numerotees 0..NL-1 dans W, le symbole dans Leaf }
    For I := 0 To NL - 1 Do W[I] := Fr[Leaf[I]];
    For I := 1 To NL - 1 Do
    Begin
      T := Leaf[I]; K := W[I];
      J := I - 1;
      While (J >= 0) And (W[J] > K) Do
      Begin
        W[J + 1] := W[J]; Leaf[J + 1] := Leaf[J];
        Dec(J);
      End;
      W[J + 1] := K; Leaf[J + 1] := T;
    End;
    { Leaf[i] devient le numero du noeud feuille i (W deja trie) }
    For I := 0 To NL - 1 Do
    Begin
      Ch1[I] := Leaf[I];     { symbole }
      Leaf[I] := I;
    End;
    Q1 := 0; Q2 := 0; NInt := 0;
    For I := 1 To NL - 1 Do
    Begin
      A := PickMin;
      B := PickMin;
      W[NL + NInt] := W[A] + W[B];
      Ch1[NL + NInt] := A; Ch2[NL + NInt] := B;
      Inc(NInt);
    End;
    { profondeurs, de la racine vers les feuilles }
    Dep[NL + NInt - 1] := 0;
    For I := NL + NInt - 1 DownTo NL Do
    Begin
      Dep[Ch1[I]] := Dep[I] + 1;
      Dep[Ch2[I]] := Dep[I] + 1;
    End;
    MaxD := 0;
    For I := 0 To NL - 1 Do
    Begin
      Lens[Ch1[I]] := Dep[I];
      If Dep[I] > MaxD Then MaxD := Dep[I];
    End;
    If MaxD > MaxBits Then
      For I := 0 To N - 1 Do
        If Fr[I] > 0 Then Fr[I] := (Fr[I] + 1) Shr 1;
  Until MaxD <= MaxBits;
End;

{ codes canoniques : les plus courts d'abord, puis par numero de symbole }
Procedure MakeCodes(Var Lens : TLens; N : LongInt; Var Codes : TFreq);
Var Cnt, Nxt : Array[0..16] Of LongInt; I, C : LongInt;
Begin
  For I := 0 To 16 Do Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(Cnt[Lens[I]]);
  Cnt[0] := 0;
  C := 0;
  For I := 1 To 16 Do
  Begin
    C := (C + Cnt[I - 1]) Shl 1;
    Nxt[I] := C;
  End;
  For I := 0 To N - 1 Do
    If Lens[I] > 0 Then
    Begin
      Codes[I] := Nxt[Lens[I]];
      Inc(Nxt[Lens[I]]);
    End
    Else Codes[I] := 0;
End;

{ ==================================================================== }
{ Compresseur RAR 5.0 : LZ77 (chaines de hachage) + Huffman par blocs   }
{ ==================================================================== }

Const
  EMaxLen = 4096;            { plus longue correspondance }
  EHashBits = 16;
  EHashSize = 65536;
  ETokMax = 32768;           { jetons par bloc }
  EBlkSize = 1048576;        { tampon d'un bloc code }

Var
  EWin, EMask, EMaxDist, EBufCap : LongInt;
  EBuf : PBytes;
  EBase, ELen, EPos : LongInt;
  EHead, EPrev : PLongs;
  EChain, ENice : LongInt;
  ELazy : Boolean;
  ERep : Array[0..3] Of LongInt;
  ERepN : LongInt;
  ETokK : PBytes;
  ETokA : PWords;
  ETokB : PLongs;
  ENTok : LongInt;
  EBlk : PBytes;
  EBlkPos, EAcc, ECnt : LongInt;
  ESrcEof : Boolean;
  EAllocWin : LongInt;
  ELim : LongInt;            { fin des donnees utilisables (apres filtre) }
  EFlt : Boolean;            { filtre E8E9 (code x86) pour ce fichier }
  EFileStart, ETrEnd : LongInt;
  EFQStart, EFQLen : Array[0..63] Of LongInt;
  EFQHead, EFQN : LongInt;

Function SrcRead(P : PBytes; N : LongInt) : LongInt; Forward;
Procedure PackOut(P : PBytes; N : LongInt); Forward;

Procedure PutBits(V, N : LongInt);
Begin
  EAcc := (EAcc Shl N) Or (V And ((LongInt(1) Shl N) - 1));
  ECnt := ECnt + N;
  While ECnt >= 8 Do
  Begin
    ECnt := ECnt - 8;
    EBlk^[EBlkPos] := (EAcc Shr ECnt) And $FF;
    Inc(EBlkPos);
  End;
End;

Function Log2(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While V > 1 Do
  Begin
    V := V Shr 1;
    Inc(R);
  End;
  Log2 := R;
End;

{ longueur codee V (>= 0) -> tranche, nombre et valeur des bits en plus }
Procedure LenSlot(V : LongInt; Var Slot, NB, Ex : LongInt);
Begin
  If V < 8 Then
  Begin
    Slot := V; NB := 0; Ex := 0;
  End
  Else
  Begin
    NB := Log2(V) - 2;
    Slot := (NB + 1) * 4 + ((V Shr NB) And 3);
    Ex := V And ((LongInt(1) Shl NB) - 1);
  End;
End;

{ distance - 1 -> tranche, nombre et valeur des bits en plus }
Procedure DistSlot(V : LongInt; Var Slot, NB, Ex : LongInt);
Begin
  If V < 4 Then
  Begin
    Slot := V; NB := 0; Ex := 0;
  End
  Else
  Begin
    NB := Log2(V) - 1;
    Slot := 2 * (NB + 1) + ((V Shr NB) And 1);
    Ex := V And ((LongInt(1) Shl NB) - 1);
  End;
End;

Function DistAdj(D : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If D > $100 Then Inc(A);
  If D > $2000 Then Inc(A);
  If D > $40000 Then Inc(A);
  DistAdj := A;
End;

{ nombre du filtre : 2 bits (octets - 1) puis les octets, poids faible d'abord }
Procedure PutFData(V : LongInt);
Var N, I : LongInt;
Begin
  If (V And $FFFFFF00) = 0 Then N := 1
  Else If (V And $FFFF0000) = 0 Then N := 2
  Else If (V And $FF000000) = 0 Then N := 3
  Else N := 4;
  PutBits(N - 1, 2);
  For I := 0 To N - 1 Do PutBits((V Shr (I * 8)) And $FF, 8);
End;

Procedure EncFree;
Begin
  If EBuf <> Nil Then FreeMem(EBuf, EBufCap + EMaxLen + 64);
  If EPrev <> Nil Then FreeMem(EPrev, EAllocWin * 4);
  EBuf := Nil; EPrev := Nil; EAllocWin := 0;
End;

{ fenetre de Win octets (puissance de 2), nouveau dictionnaire }
Procedure EncInit(Win, Level : LongInt);
Var I : LongInt;
Begin
  If Win <> EAllocWin Then
  Begin
    EncFree;
    EBufCap := 2 * Win;
    GetMem(EBuf, EBufCap + EMaxLen + 64);
    GetMem(EPrev, Win * 4);
    EAllocWin := Win;
    If (EBuf = Nil) Or (EPrev = Nil) Then Fatal(RC_MEM, 'M'#130'moire insuffisante (compression)');
  End;
  If EHead = Nil Then GetMem(EHead, EHashSize * 4);
  If ETokK = Nil Then
  Begin
    GetMem(ETokK, ETokMax);
    GetMem(ETokA, ETokMax * 2);
    GetMem(ETokB, ETokMax * 4);
    GetMem(EBlk, EBlkSize + 4096);
  End;
  EWin := Win;
  EMask := Win - 1;
  EMaxDist := Win - EMaxLen - 64;
  For I := 0 To EHashSize - 1 Do EHead^[I] := -1;
  EBase := 0; ELen := 0; EPos := 0; ELim := 0;
  ENTok := 0;
  ERepN := 0;
  Case Level Of
    1 : Begin EChain := 4; ENice := 32; ELazy := False; End;
    2 : Begin EChain := 16; ENice := 64; ELazy := False; End;
    3 : Begin EChain := 48; ENice := 128; ELazy := True; End;
    4 : Begin EChain := 160; ENice := 512; ELazy := True; End;
  Else
    Begin EChain := 600; ENice := EMaxLen; ELazy := True; End;
  End;
End;

{ filtre E8E9 a l'ecriture : adresses relatives des CALL/JMP x86
  rendues absolues (inverse exact du filtre du decompresseur) }
Procedure EE8Block(Q0, N, FO : LongInt);
Var CurPos, Ofs, R, A, Q : LongInt; B : Byte;
Begin
  CurPos := 0;
  While CurPos + 4 < N Do
  Begin
    B := EBuf^[Q0 + CurPos];
    Inc(CurPos);
    If (B = $E8) Or (B = $E9) Then
    Begin
      Ofs := (CurPos + FO) And $FFFFFF;
      Q := Q0 + CurPos;
      R := LongInt(EBuf^[Q]) Or (LongInt(EBuf^[Q + 1]) Shl 8) Or (LongInt(EBuf^[Q + 2]) Shl 16) Or (LongInt(EBuf^[Q + 3]) Shl 24);
      If (R >= -Ofs) And (R < $1000000 - Ofs) Then A := R + Ofs
      Else If (R >= $1000000 - Ofs) And (R < $1000000) Then A := R - $1000000
      Else A := R;
      EBuf^[Q] := A And $FF;
      EBuf^[Q + 1] := (A Shr 8) And $FF;
      EBuf^[Q + 2] := (A Shr 16) And $FF;
      EBuf^[Q + 3] := (A Shr 24) And $FF;
      CurPos := CurPos + 4;
    End;
  End;
End;

Procedure ETransform(UpTo : LongInt; Final : Boolean);
Var L, I : LongInt;
Begin
  While (ETrEnd + 65536 <= UpTo) Or (Final And (ETrEnd < UpTo)) Do
  Begin
    L := UpTo - ETrEnd;
    If L > 65536 Then L := 65536;
    If L > 4 Then
    Begin
      EE8Block(ETrEnd - EBase, L, ETrEnd - EFileStart);
      If EFQN < 64 Then
      Begin
        I := (EFQHead + EFQN) And 63;
        EFQStart[I] := ETrEnd;
        EFQLen[I] := L;
        Inc(EFQN);
      End;
    End;
    ETrEnd := ETrEnd + L;
  End;
End;

Procedure EFill;
Var N, K : LongInt;
Begin
  If ELen >= EBufCap Then
  Begin
    Move(EBuf^[EWin], EBuf^[0], EBufCap - EWin);
    EBase := EBase + EWin;
    ELen := ELen - EWin;
  End;
  K := EBufCap - ELen;
  If K > 262144 Then K := 262144;
  N := SrcRead(@EBuf^[ELen], K);
  If N <= 0 Then ESrcEof := True Else ELen := ELen + N;
  If EFlt Then
  Begin
    ETransform(EBase + ELen, ESrcEof);
    ELim := ETrEnd - EBase;
  End
  Else ELim := ELen;
End;

Function EHash(Q : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := EBuf^[Q] Or (EBuf^[Q + 1] Shl 8) Or (EBuf^[Q + 2] Shl 16);
  EHash := ((V * LongInt($9E3779B1)) Shr (32 - EHashBits)) And (EHashSize - 1);
End;

Procedure EInsert(P : LongInt);
Var Q, H : LongInt;
Begin
  Q := P - EBase;
  If Q + 2 >= ELim Then Exit;
  H := EHash(Q);
  EPrev^[P And EMask] := EHead^[H];
  EHead^[H] := P;
End;

{ estimation du gain (en bits) d'une correspondance }
Function MatchScore(L, D : LongInt) : LongInt;
Begin
  MatchScore := L * 8 - 11 - Log2(D) - Log2(L);
End;

Function RepScore(K, L : LongInt) : LongInt;
Begin
  RepScore := L * 8 - 6 - Log2(L);
End;

{ meilleure correspondance en P : Kind 0 litteral, 1 distance, 2+k ancienne distance k }
Procedure EBest(P : LongInt; Var Kind, Len, Dist, Score : LongInt);
Var Q, R, C, D, L, MaxL, Chain, Nxt, MinL, K, S, Lim : LongInt;
Begin
  Kind := 0; Len := 1; Dist := 0; Score := 0;
  Q := P - EBase;
  MaxL := ELim - Q;
  If MaxL > EMaxLen Then MaxL := EMaxLen;
  If MaxL < 2 Then Exit;
  { anciennes distances }
  For K := 0 To ERepN - 1 Do
  Begin
    D := ERep[K];
    If (D <= Q) And (D <= EMaxDist) Then
    Begin
      R := Q - D;
      If (EBuf^[R] = EBuf^[Q]) And (EBuf^[R + 1] = EBuf^[Q + 1]) Then
      Begin
        L := 2;
        While (L < MaxL) And (EBuf^[R + L] = EBuf^[Q + L]) Do Inc(L);
        S := RepScore(K, L);
        If S > Score Then
        Begin
          Kind := 2 + K; Len := L; Dist := D; Score := S;
        End;
      End;
    End;
  End;
  If (Kind > 0) And (Len >= ENice) Then Exit;
  If MaxL < 3 Then Exit;
  C := EHead^[EHash(Q)];
  Chain := EChain;
  Lim := 0;
  While (C >= 0) And (Chain > 0) Do
  Begin
    D := P - C;
    If (D <= 0) Or (D > EMaxDist) Then Break;
    R := C - EBase;
    If R < 0 Then Break;
    If (EBuf^[R + Lim] = EBuf^[Q + Lim]) And (EBuf^[R] = EBuf^[Q]) And (EBuf^[R + 1] = EBuf^[Q + 1]) Then
    Begin
      L := 2;
      While (L < MaxL) And (EBuf^[R + L] = EBuf^[Q + L]) Do Inc(L);
      MinL := 3;
      If D > $2000 Then MinL := 4;
      If D > $40000 Then MinL := 5;
      If L >= MinL Then
      Begin
        S := MatchScore(L, D);
        If S > Score Then
        Begin
          Kind := 1; Len := L; Dist := D; Score := S;
          If L > Lim Then Lim := L;
          If Lim >= MaxL Then Lim := MaxL - 1;
          If L >= ENice Then Break;
        End;
      End;
    End;
    Nxt := EPrev^[C And EMask];
    If Nxt >= C Then Break;
    C := Nxt;
    Dec(Chain);
  End;
End;

{ ecriture d'un bloc : tables puis jetons }
Procedure EFlushBlock(Last : Boolean);
Var FLD, FDD, FLDD, FRD, FBC, CLD, CDD, CLDD, CRD, CBC : TFreq;
    LLD, LDD, LLDD, LRD, LBC : TLens;
    Tbl : Array[0..MaxSym - 1] Of Byte;
    RSym, RExt : Array[0..MaxSym - 1] Of Byte;
    RN, I, J, K, V, R, Slot, NB, Ex, DS, DNB, DEx, L, D, Bits, Size, Cnt, Flags, Chk : LongInt;
    Hdr : Array[0..7] Of Byte;
Begin
  For I := 0 To MaxSym - 1 Do
  Begin
    FLD[I] := 0; FDD[I] := 0; FLDD[I] := 0; FRD[I] := 0; FBC[I] := 0;
  End;
  For I := 0 To ENTok - 1 Do
  Begin
    K := ETokK^[I];
    If K = 0 Then Inc(FLD[ETokA^[I]])
    Else If K = 6 Then Inc(FLD[256])
    Else If K = 1 Then
    Begin
      L := ETokA^[I]; D := ETokB^[I];
      LenSlot(L - DistAdj(D) - 2, Slot, NB, Ex);
      Inc(FLD[262 + Slot]);
      DistSlot(D - 1, DS, DNB, DEx);
      Inc(FDD[DS]);
      If DNB >= 4 Then Inc(FLDD[DEx And 15]);
    End
    Else
    Begin
      Inc(FLD[258 + K - 2]);
      LenSlot(ETokA^[I] - 2, Slot, NB, Ex);
      Inc(FRD[Slot]);
    End;
  End;
  BuildLens(FLD, NC, LLD, 15);
  BuildLens(FDD, DC5, LDD, 15);
  BuildLens(FLDD, LDC, LLDD, 15);
  BuildLens(FRD, RC, LRD, 15);
  MakeCodes(LLD, NC, CLD);
  MakeCodes(LDD, DC5, CDD);
  MakeCodes(LLDD, LDC, CLDD);
  MakeCodes(LRD, RC, CRD);
  For I := 0 To NC - 1 Do Tbl[I] := LLD[I];
  For I := 0 To DC5 - 1 Do Tbl[NC + I] := LDD[I];
  For I := 0 To LDC - 1 Do Tbl[NC + DC5 + I] := LLDD[I];
  For I := 0 To RC - 1 Do Tbl[NC + DC5 + LDC + I] := LRD[I];
  Cnt := NC + DC5 + LDC + RC;
  { repetitions 16..19 }
  RN := 0; I := 0;
  While I < Cnt Do
  Begin
    V := Tbl[I];
    R := 0;
    If V = 0 Then
    Begin
      While (I + R < Cnt) And (Tbl[I + R] = 0) And (R < 138) Do Inc(R);
      If R >= 11 Then Begin RSym[RN] := 19; RExt[RN] := R - 11; I := I + R; End
      Else If R >= 3 Then Begin RSym[RN] := 18; RExt[RN] := R - 3; I := I + R; End
      Else Begin RSym[RN] := 0; RExt[RN] := 0; Inc(I); End;
    End
    Else
    Begin
      If (I > 0) And (Tbl[I - 1] = V) Then
        While (I + R < Cnt) And (Tbl[I + R] = V) And (R < 138) Do Inc(R);
      If R >= 11 Then Begin RSym[RN] := 17; RExt[RN] := R - 11; I := I + R; End
      Else If R >= 3 Then Begin RSym[RN] := 16; RExt[RN] := R - 3; I := I + R; End
      Else Begin RSym[RN] := V; RExt[RN] := 0; Inc(I); End;
    End;
    Inc(FBC[RSym[RN]]);
    Inc(RN);
  End;
  BuildLens(FBC, BC, LBC, 15);
  MakeCodes(LBC, BC, CBC);
  EBlkPos := 0; ECnt := 0; EAcc := 0;
  { longueurs de la table des longueurs (15 = 15 suivi de 0) }
  I := 0;
  While I < BC Do
  Begin
    L := LBC[I];
    If L = 0 Then
    Begin
      R := 0;
      While (I + R < BC) And (LBC[I + R] = 0) And (R < 17) Do Inc(R);
      If R >= 3 Then
      Begin
        PutBits(15, 4); PutBits(R - 2, 4); I := I + R;
      End
      Else
      Begin
        PutBits(0, 4); Inc(I);
      End;
    End
    Else If L = 15 Then
    Begin
      PutBits(15, 4); PutBits(0, 4); Inc(I);
    End
    Else
    Begin
      PutBits(L, 4); Inc(I);
    End;
  End;
  For I := 0 To RN - 1 Do
  Begin
    J := RSym[I];
    PutBits(CBC[J], LBC[J]);
    If (J = 16) Or (J = 18) Then PutBits(RExt[I], 3)
    Else If (J = 17) Or (J = 19) Then PutBits(RExt[I], 7);
  End;
  { jetons }
  For I := 0 To ENTok - 1 Do
  Begin
    K := ETokK^[I];
    If K = 0 Then
    Begin
      J := ETokA^[I];
      PutBits(CLD[J], LLD[J]);
    End
    Else If K = 6 Then
    Begin
      PutBits(CLD[256], LLD[256]);
      PutFData(ETokB^[I]);
      PutFData(LongInt(ETokA^[I]) + 1);
      PutBits(2, 3);
    End
    Else If K = 1 Then
    Begin
      L := ETokA^[I]; D := ETokB^[I];
      LenSlot(L - DistAdj(D) - 2, Slot, NB, Ex);
      PutBits(CLD[262 + Slot], LLD[262 + Slot]);
      If NB > 0 Then PutBits(Ex, NB);
      DistSlot(D - 1, DS, DNB, DEx);
      PutBits(CDD[DS], LDD[DS]);
      If DNB >= 4 Then
      Begin
        If DNB > 4 Then
        Begin
          V := DEx Shr 4;
          If DNB - 4 > 16 Then
          Begin
            PutBits(V Shr 16, DNB - 20);
            PutBits(V And $FFFF, 16);
          End
          Else PutBits(V, DNB - 4);
        End;
        PutBits(CLDD[DEx And 15], LLDD[DEx And 15]);
      End
      Else If DNB > 0 Then PutBits(DEx, DNB);
    End
    Else
    Begin
      PutBits(CLD[258 + K - 2], LLD[258 + K - 2]);
      LenSlot(ETokA^[I] - 2, Slot, NB, Ex);
      PutBits(CRD[Slot], LRD[Slot]);
      If NB > 0 Then PutBits(Ex, NB);
    End;
  End;
  Bits := EBlkPos * 8 + ECnt;
  If ECnt > 0 Then
  Begin
    EBlk^[EBlkPos] := (EAcc Shl (8 - ECnt)) And $FF;
    Inc(EBlkPos);
  End;
  Size := EBlkPos;
  NB := Bits - (Size - 1) * 8;
  If Size < 256 Then K := 1 Else If Size < 65536 Then K := 2 Else K := 3;
  Flags := (NB - 1) Or ((K - 1) Shl 3) Or $80;
  If Last Then Flags := Flags Or $40;
  Chk := ($5A Xor Flags Xor Size Xor (Size Shr 8) Xor (Size Shr 16)) And $FF;
  Hdr[0] := Flags; Hdr[1] := Chk;
  For I := 0 To K - 1 Do Hdr[2 + I] := (Size Shr (I * 8)) And $FF;
  PackOut(@Hdr, 2 + K);
  PackOut(EBlk, Size);
  ENTok := 0;
End;

Procedure EAddTok(K, A, B : LongInt);
Begin
  If ENTok >= ETokMax Then EFlushBlock(False);
  ETokK^[ENTok] := K;
  ETokA^[ENTok] := A;
  ETokB^[ENTok] := B;
  Inc(ENTok);
End;

{ compresse le fichier source courant jusqu'a sa fin (dictionnaire garde
  dans une archive solide : EncInit n'est appele qu'au debut du groupe) }
Procedure EncFile;
Var P, Kind, Len, Dist, Score, NK, NL, ND, NS, I, K : LongInt; HaveNext : Boolean;
Begin
  ESrcEof := False;
  ERepN := 0;
  ENTok := 0;
  P := EPos;
  EFileStart := P;
  ETrEnd := P;
  EFQHead := 0; EFQN := 0;
  ELim := ELen;
  HaveNext := False;
  NK := 0; NL := 0; ND := 0; NS := 0;
  While True Do
  Begin
    If (Not ESrcEof) And (EBase + ELim - P < EMaxLen + 8) Then
    Begin
      EFill;
      While (Not ESrcEof) And (EBase + ELim - P < EMaxLen + 8) Do EFill;
    End;
    If EBase + ELim - P <= 0 Then Break;
    { filtres dont le bloc commence avant la fin du prochain jeton }
    While (EFQN > 0) And (EFQStart[EFQHead] <= P + EMaxLen) Do
    Begin
      If EFQStart[EFQHead] >= P Then
        EAddTok(6, EFQLen[EFQHead] - 1, EFQStart[EFQHead] - P);
      EFQHead := (EFQHead + 1) And 63;
      Dec(EFQN);
    End;
    If HaveNext Then
    Begin
      Kind := NK; Len := NL; Dist := ND; Score := NS;
      HaveNext := False;
    End
    Else EBest(P, Kind, Len, Dist, Score);
    EInsert(P);
    If Kind = 0 Then
    Begin
      EAddTok(0, EBuf^[P - EBase], 0);
      Inc(P);
      Continue;
    End;
    If ELazy And (Len < ENice) And (P + 1 < EBase + ELim) Then
    Begin
      EBest(P + 1, NK, NL, ND, NS);
      If NS > Score + 1 Then
      Begin
        EAddTok(0, EBuf^[P - EBase], 0);
        Inc(P);
        HaveNext := True;
        Continue;
      End;
    End;
    If Kind = 1 Then
    Begin
      EAddTok(1, Len, Dist);
      ERep[3] := ERep[2]; ERep[2] := ERep[1]; ERep[1] := ERep[0]; ERep[0] := Dist;
      If ERepN < 4 Then Inc(ERepN);
    End
    Else
    Begin
      K := Kind - 2;
      EAddTok(Kind, Len, 0);
      Dist := ERep[K];
      For I := K DownTo 1 Do ERep[I] := ERep[I - 1];
      ERep[0] := Dist;
    End;
    For I := 1 To Len - 1 Do EInsert(P + I);
    P := P + Len;
  End;
  EPos := P;
  EFlushBlock(True);
  EFlt := False;
End;
{ ==================================================================== }
{ Decompresseur RAR 5.0                                                 }
{ ==================================================================== }

Const
  QBits = 10;
  DInSize = 131072;
  MaxFilt = 1024;

Type
  TDecTab = Record
    MaxNum : LongInt;
    DecLen : Array[0..16] Of LongInt;
    DecPos : Array[0..16] Of LongInt;
    QSym : Array[0..1023] Of Word;
    QLen : Array[0..1023] Of Byte;
    Num : Array[0..MaxSym - 1] Of Word;
  End;
  TFilt = Record
    Start, Len, Typ, Chan : LongInt;
  End;

Var
  DWin : PBytes;
  DWinSize, DMask, DWinAlloc : LongInt;
  DPos, DWr, DFileStart : LongInt;
  DOld : Array[0..3] Of LongInt;
  DLastLen : LongInt;
  DBC, DLD, DDD, DLDD, DRD : TDecTab;
  DTablesRead : Boolean;
  DDistCodes : LongInt;
  DFlt : Array[0..MaxFilt - 1] Of TFilt;
  DNFlt : LongInt;
  DFBuf : PBytes;
  DFBufSize : LongInt;
  DIn : PBytes;
  DInAddr, DInBit, DInLen, DInBase : LongInt;
  DInEof : Boolean;
  DBlkStart, DBlkSize, DBlkBits : LongInt;
  DBlkLast, DBlkTables : Boolean;
  DErr : Boolean;
  DErrMsg : String;

Function PackRead(P : PBytes; N : LongInt) : LongInt; Forward;
Procedure UnpOut(P : PBytes; N : LongInt); Forward;

Procedure MakeDecTab(Var T : TDecTab; Var Lens : TLens; Base, N : LongInt);
Var Cnt, Fill : Array[0..16] Of LongInt; I, L, Upper, B, Idx : LongInt;
Begin
  T.MaxNum := N;
  For I := 0 To 16 Do Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(Cnt[Lens[Base + I] And 15]);
  Cnt[0] := 0;
  T.DecLen[0] := 0;
  T.DecPos[0] := 0;
  Upper := 0;
  For L := 1 To 15 Do
  Begin
    Upper := Upper + Cnt[L];
    B := Upper Shl (16 - L);
    If B > 65536 Then B := 65536;
    T.DecLen[L] := B;
    Upper := Upper * 2;
    T.DecPos[L] := T.DecPos[L - 1] + Cnt[L - 1];
  End;
  T.DecLen[16] := 65536;
  For L := 0 To 15 Do Fill[L] := T.DecPos[L];
  For I := 0 To MaxSym - 1 Do T.Num[I] := 0;
  For I := 0 To N - 1 Do
  Begin
    L := Lens[Base + I] And 15;
    If L > 0 Then
    Begin
      T.Num[Fill[L]] := I;
      Inc(Fill[L]);
    End;
  End;
  For Idx := 0 To 1023 Do
  Begin
    B := Idx Shl (16 - QBits);
    L := 1;
    While (L <= QBits) And (B >= T.DecLen[L]) Do Inc(L);
    If L <= QBits Then
    Begin
      I := T.DecPos[L] + ((B - T.DecLen[L - 1]) Shr (16 - L));
      If I >= N Then I := 0;
      T.QSym[Idx] := T.Num[I];
      T.QLen[Idx] := L;
    End
    Else
    Begin
      T.QSym[Idx] := 0;
      T.QLen[Idx] := 0;
    End;
  End;
End;

Function DGetBits : LongInt;
Begin
  DGetBits := (((LongInt(DIn^[DInAddr]) Shl 16) Or (LongInt(DIn^[DInAddr + 1]) Shl 8) Or DIn^[DInAddr + 2])
    Shr (8 - DInBit)) And $FFFF;
End;

Function DGetBits32 : LongInt;
Var V : LongInt;
Begin
  V := (LongInt(DIn^[DInAddr]) Shl 24) Or (LongInt(DIn^[DInAddr + 1]) Shl 16) Or
       (LongInt(DIn^[DInAddr + 2]) Shl 8) Or DIn^[DInAddr + 3];
  If DInBit > 0 Then V := (V Shl DInBit) Or (DIn^[DInAddr + 4] Shr (8 - DInBit));
  DGetBits32 := V;
End;

Procedure DAddBits(N : LongInt);
Begin
  N := N + DInBit;
  DInAddr := DInAddr + (N Shr 3);
  DInBit := N And 7;
End;

Procedure DFill;
Var N, K : LongInt;
Begin
  If DInEof Then Exit;
  If DInAddr > 0 Then
  Begin
    K := DInLen - DInAddr;
    If K > 0 Then Move(DIn^[DInAddr], DIn^[0], K) Else K := 0;
    DInBase := DInBase + DInAddr;
    DInLen := K;
    DInAddr := 0;
  End;
  N := PackRead(@DIn^[DInLen], DInSize - DInLen);
  If N <= 0 Then DInEof := True Else DInLen := DInLen + N;
  FillChar(DIn^[DInLen], 32, 0);
End;

Function DDecode(Var T : TDecTab) : LongInt;
Var B, L, I : LongInt;
Begin
  B := DGetBits;
  If B < T.DecLen[QBits] Then
  Begin
    I := B Shr (16 - QBits);
    DAddBits(T.QLen[I]);
    DDecode := T.QSym[I];
    Exit;
  End;
  L := QBits + 1;
  While (L < 15) And (B >= T.DecLen[L]) Do Inc(L);
  DAddBits(L);
  I := T.DecPos[L] + ((B - T.DecLen[L - 1]) Shr (16 - L));
  If (I < 0) Or (I >= T.MaxNum) Then I := 0;
  DDecode := T.Num[I];
End;

Function DReadBlockHeader : Boolean;
Var Flags, Cnt, Chk, Size, I : LongInt;
Begin
  DReadBlockHeader := False;
  If DInBit > 0 Then DAddBits(8 - DInBit);
  If DInAddr > DInLen - 64 Then DFill;
  Flags := DGetBits Shr 8; DAddBits(8);
  Cnt := ((Flags Shr 3) And 3) + 1;
  If Cnt = 4 Then Exit;
  Chk := DGetBits Shr 8; DAddBits(8);
  Size := 0;
  For I := 0 To Cnt - 1 Do
  Begin
    Size := Size + ((DGetBits Shr 8) Shl (I * 8));
    DAddBits(8);
  End;
  If (($5A Xor Flags Xor Size Xor (Size Shr 8) Xor (Size Shr 16)) And $FF) <> Chk Then Exit;
  DBlkStart := DInBase + DInAddr;
  DBlkSize := Size;
  DBlkBits := (Flags And 7) + 1;
  DBlkLast := (Flags And $40) <> 0;
  DBlkTables := (Flags And $80) <> 0;
  DReadBlockHeader := True;
End;

Function DBlockEnded : Boolean;
Var A, E : LongInt;
Begin
  A := DInBase + DInAddr;
  E := DBlkStart + DBlkSize - 1;
  DBlockEnded := (A > E) Or ((A = E) And (DInBit >= DBlkBits));
End;

Function DReadTables : Boolean;
Var BL, Tbl : TLens; I, L, Z, N, Sym, Total : LongInt;
Begin
  DReadTables := False;
  If DInAddr > DInLen - 1024 Then DFill;
  I := 0;
  While I < BC Do
  Begin
    L := DGetBits Shr 12; DAddBits(4);
    If L = 15 Then
    Begin
      Z := DGetBits Shr 12; DAddBits(4);
      If Z = 0 Then
      Begin
        BL[I] := 15; Inc(I);
      End
      Else
      Begin
        Z := Z + 2;
        While (Z > 0) And (I < BC) Do
        Begin
          BL[I] := 0; Inc(I); Dec(Z);
        End;
      End;
    End
    Else
    Begin
      BL[I] := L; Inc(I);
    End;
  End;
  MakeDecTab(DBC, BL, 0, BC);
  Total := NC + DDistCodes + LDC + RC;
  I := 0;
  While I < Total Do
  Begin
    If DInAddr > DInLen - 64 Then DFill;
    If DInAddr > DInLen + 8 Then Exit;
    Sym := DDecode(DBC);
    If Sym < 16 Then
    Begin
      Tbl[I] := Sym; Inc(I);
    End
    Else If Sym < 18 Then
    Begin
      If Sym = 16 Then
      Begin
        N := (DGetBits Shr 13) + 3; DAddBits(3);
      End
      Else
      Begin
        N := (DGetBits Shr 9) + 11; DAddBits(7);
      End;
      If I = 0 Then Exit;
      While (N > 0) And (I < Total) Do
      Begin
        Tbl[I] := Tbl[I - 1]; Inc(I); Dec(N);
      End;
    End
    Else
    Begin
      If Sym = 18 Then
      Begin
        N := (DGetBits Shr 13) + 3; DAddBits(3);
      End
      Else
      Begin
        N := (DGetBits Shr 9) + 11; DAddBits(7);
      End;
      While (N > 0) And (I < Total) Do
      Begin
        Tbl[I] := 0; Inc(I); Dec(N);
      End;
    End;
  End;
  MakeDecTab(DLD, Tbl, 0, NC);
  MakeDecTab(DDD, Tbl, NC, DDistCodes);
  MakeDecTab(DLDD, Tbl, NC + DDistCodes, LDC);
  MakeDecTab(DRD, Tbl, NC + DDistCodes + LDC, RC);
  DTablesRead := True;
  DReadTables := True;
End;

Function DSlotToLen(Slot : LongInt) : LongInt;
Var LB, L : LongInt;
Begin
  If Slot < 8 Then
  Begin
    DSlotToLen := 2 + Slot;
    Exit;
  End;
  LB := Slot Div 4 - 1;
  L := 2 + ((4 Or (Slot And 3)) Shl LB);
  L := L + (DGetBits Shr (16 - LB));
  DAddBits(LB);
  DSlotToLen := L;
End;

Function DReadFData : LongInt;
Var Cnt, I, V : LongInt;
Begin
  Cnt := (DGetBits Shr 14) + 1; DAddBits(2);
  V := 0;
  For I := 0 To Cnt - 1 Do
  Begin
    V := V + ((DGetBits Shr 8) Shl (I * 8));
    DAddBits(8);
  End;
  DReadFData := V;
End;

Procedure DFlush(Final : Boolean); Forward;

Function DReadFilter : Boolean;
Var S, L, T, C : LongInt;
Begin
  DReadFilter := False;
  S := DReadFData;
  L := DReadFData;
  T := DGetBits Shr 13; DAddBits(3);
  C := 0;
  If T = 0 Then
  Begin
    C := (DGetBits Shr 11) + 1; DAddBits(5);
  End;
  If (T > 3) Or (L <= 0) Or (L > $400000) Or (S < 0) Then Exit;
  If DNFlt >= MaxFilt Then DFlush(False);
  If DNFlt >= MaxFilt Then Exit;
  DFlt[DNFlt].Start := DPos + S;
  DFlt[DNFlt].Len := L;
  DFlt[DNFlt].Typ := T;
  DFlt[DNFlt].Chan := C;
  Inc(DNFlt);
  DReadFilter := True;
End;

Procedure DWriteWin(From, N : LongInt);
Var Idx, K : LongInt;
Begin
  While N > 0 Do
  Begin
    Idx := From And DMask;
    K := DWinSize - Idx;
    If K > N Then K := N;
    UnpOut(@DWin^[Idx], K);
    From := From + K;
    N := N - K;
  End;
End;

Function Get4(P : PBytes; I : LongInt) : LongInt;
Begin
  Get4 := P^[I] Or (LongInt(P^[I + 1]) Shl 8) Or (LongInt(P^[I + 2]) Shl 16) Or (LongInt(P^[I + 3]) Shl 24);
End;

Procedure Put4(P : PBytes; I, V : LongInt);
Begin
  P^[I] := V And 255; P^[I + 1] := (V Shr 8) And 255;
  P^[I + 2] := (V Shr 16) And 255; P^[I + 3] := (V Shr 24) And 255;
End;

Procedure DApplyFilter(Var F : TFilt);
Var L, I, C, D, Src, FileOfs, Cur, Ofs, Addr, Cmp2 : LongInt; Prev : Byte;
Begin
  L := F.Len;
  If DFBufSize < L Then
  Begin
    If DFBuf <> Nil Then FreeMem(DFBuf, DFBufSize + 16);
    DFBufSize := $400000;
    GetMem(DFBuf, DFBufSize + 16);
  End;
  FileOfs := F.Start - DFileStart;
  If F.Typ = 0 Then
  Begin
    Src := 0;
    For C := 0 To F.Chan - 1 Do
    Begin
      Prev := 0;
      D := C;
      While D < L Do
      Begin
        Prev := (Prev - DWin^[(F.Start + Src) And DMask]) And 255;
        DFBuf^[D] := Prev;
        Inc(Src);
        D := D + F.Chan;
      End;
    End;
  End
  Else
  Begin
    For I := 0 To L - 1 Do DFBuf^[I] := DWin^[(F.Start + I) And DMask];
    If (F.Typ = 1) Or (F.Typ = 2) Then
    Begin
      If F.Typ = 2 Then Cmp2 := $E9 Else Cmp2 := $E8;
      Cur := 0;
      While Cur + 4 < L Do
      Begin
        I := DFBuf^[Cur];
        Inc(Cur);
        If (I = $E8) Or (I = Cmp2) Then
        Begin
          Ofs := (Cur + FileOfs) And $FFFFFF;
          Addr := Get4(DFBuf, Cur);
          If (Addr And LongInt($80000000)) <> 0 Then
          Begin
            If ((Addr + Ofs) And LongInt($80000000)) = 0 Then Put4(DFBuf, Cur, Addr + $1000000);
          End
          Else If ((Addr - $1000000) And LongInt($80000000)) <> 0 Then Put4(DFBuf, Cur, Addr - Ofs);
          Cur := Cur + 4;
        End;
      End;
    End
    Else If F.Typ = 3 Then
    Begin
      Cur := 0;
      While Cur + 3 < L Do
      Begin
        If DFBuf^[Cur + 3] = $EB Then
        Begin
          Ofs := DFBuf^[Cur] Or (LongInt(DFBuf^[Cur + 1]) Shl 8) Or (LongInt(DFBuf^[Cur + 2]) Shl 16);
          Ofs := Ofs - ((FileOfs + Cur) Shr 2);
          DFBuf^[Cur] := Ofs And 255;
          DFBuf^[Cur + 1] := (Ofs Shr 8) And 255;
          DFBuf^[Cur + 2] := (Ofs Shr 16) And 255;
        End;
        Cur := Cur + 4;
      End;
    End;
  End;
  UnpOut(DFBuf, L);
End;

{ ecrit ce qui est decode ; un bloc filtre attend d'etre complet }
Procedure DFlush(Final : Boolean);
Var N, I : LongInt;
Begin
  While True Do
  Begin
    If DNFlt > 0 Then
    Begin
      If DFlt[0].Start < DWr Then
      Begin
        For I := 1 To DNFlt - 1 Do DFlt[I - 1] := DFlt[I];
        Dec(DNFlt);
        Continue;
      End;
      If DWr < DFlt[0].Start Then
      Begin
        N := DFlt[0].Start - DWr;
        If N > DPos - DWr Then N := DPos - DWr;
        DWriteWin(DWr, N);
        DWr := DWr + N;
        If DWr < DFlt[0].Start Then Exit;
      End;
      If DPos - DFlt[0].Start >= DFlt[0].Len Then
      Begin
        DApplyFilter(DFlt[0]);
        DWr := DWr + DFlt[0].Len;
        For I := 1 To DNFlt - 1 Do DFlt[I - 1] := DFlt[I];
        Dec(DNFlt);
        Continue;
      End;
      If Not Final Then Exit;
      DNFlt := 0;
    End
    Else
    Begin
      N := DPos - DWr;
      If N > 0 Then DWriteWin(DWr, N);
      DWr := DPos;
      Exit;
    End;
  End;
End;

Procedure DCopy(Len, Dist : LongInt);
Var S, D, I : LongInt;
Begin
  S := (DPos - Dist) And DMask;
  D := DPos And DMask;
  If (S + Len < DWinSize) And (D + Len < DWinSize) Then
  Begin
    For I := 0 To Len - 1 Do DWin^[D + I] := DWin^[S + I];
  End
  Else
    For I := 0 To Len - 1 Do
      DWin^[(D + I) And DMask] := DWin^[(S + I) And DMask];
  DPos := DPos + Len;
End;

{ fenetre d'au moins Size octets }
Function DSetWindow(Size : LongInt) : Boolean;
Var W : LongInt;
Begin
  DSetWindow := False;
  W := $40000;
  While (W < Size) And (W < MaxDecWin) Do W := W * 2;
  If W < Size Then Exit;
  If W <> DWinAlloc Then
  Begin
    If DWin <> Nil Then FreeMem(DWin, DWinAlloc);
    DWin := Nil;
    GetMem(DWin, W);
    If DWin = Nil Then Exit;
    DWinAlloc := W;
  End;
  FillChar(DWin^, W, 0);
  DWinSize := W;
  DMask := W - 1;
  DSetWindow := True;
End;

{ decompresse un fichier (Solid : suite du flux precedent) }
Function Unpack5(Solid : Boolean; Ver : LongInt) : Boolean;
Var Sym, Len, Dist, DS, DB, K, I : LongInt;
Begin
  Unpack5 := False;
  DErr := False;
  If Ver = 1 Then DDistCodes := DCX Else DDistCodes := DC5;
  If Not Solid Then
  Begin
    DPos := 0; DWr := 0;
    For I := 0 To 3 Do DOld[I] := 0;
    DLastLen := 0;
    DNFlt := 0;
    DTablesRead := False;
  End;
  DFileStart := DPos;
  DInAddr := 0; DInBit := 0; DInLen := 0; DInBase := 0; DInEof := False;
  If DIn = Nil Then GetMem(DIn, DInSize + 64);
  DFill;
  If Not DReadBlockHeader Then
  Begin
    DErrMsg := 'en-t'#136'te de bloc incorrect';
    Exit;
  End;
  If DBlkTables Then
  Begin
    If Not DReadTables Then
    Begin
      DErrMsg := 'tables de Huffman incorrectes';
      Exit;
    End;
  End
  Else If Not DTablesRead Then
  Begin
    DErrMsg := 'tables absentes';
    Exit;
  End;
  While True Do
  Begin
    If DInAddr > DInLen - 64 Then DFill;
    If DInEof And (DInAddr > DInLen + 4) Then
    Begin
      DErrMsg := 'donn'#130'es compress'#130'es tronqu'#130'es';
      Exit;
    End;
    If DPos - DWr >= DWinSize - $2000 Then
    Begin
      DFlush(False);
      If DPos - DWr >= DWinSize - $2000 Then
      Begin
        DErrMsg := 'bloc filtr'#130' trop grand pour la fen'#136'tre';
        Exit;
      End;
    End;
    If DBlockEnded Then
    Begin
      If DBlkLast Then Break;
      If Not DReadBlockHeader Then
      Begin
        DErrMsg := 'en-t'#136'te de bloc incorrect';
        Exit;
      End;
      If DBlkTables Then
      Begin
        If Not DReadTables Then
        Begin
          DErrMsg := 'tables de Huffman incorrectes';
          Exit;
        End;
      End
      Else If Not DTablesRead Then Exit;
      Continue;
    End;
    Sym := DDecode(DLD);
    If Sym < 256 Then
    Begin
      DWin^[DPos And DMask] := Sym;
      Inc(DPos);
      Continue;
    End;
    If Sym >= 262 Then
    Begin
      Len := DSlotToLen(Sym - 262);
      DS := DDecode(DDD);
      If DS < 4 Then
      Begin
        DB := 0; Dist := 1 + DS;
      End
      Else
      Begin
        DB := DS Div 2 - 1;
        If DB > 30 Then
        Begin
          DErrMsg := 'distance trop grande';
          Exit;
        End;
        Dist := 1 + ((2 Or (DS And 1)) Shl DB);
      End;
      If DB > 0 Then
      Begin
        If DB >= 4 Then
        Begin
          If DB > 4 Then
          Begin
            Dist := Dist + ((DGetBits32 Shr (36 - DB)) Shl 4);
            DAddBits(DB - 4);
          End;
          Dist := Dist + DDecode(DLDD);
        End
        Else
        Begin
          Dist := Dist + (DGetBits32 Shr (32 - DB));
          DAddBits(DB);
        End;
      End;
      If Dist > $100 Then
      Begin
        Inc(Len);
        If Dist > $2000 Then
        Begin
          Inc(Len);
          If Dist > $40000 Then Inc(Len);
        End;
      End;
      DOld[3] := DOld[2]; DOld[2] := DOld[1]; DOld[1] := DOld[0]; DOld[0] := Dist;
      DLastLen := Len;
      DCopy(Len, Dist);
      Continue;
    End;
    If Sym = 256 Then
    Begin
      If Not DReadFilter Then
      Begin
        DErrMsg := 'filtre incorrect';
        Exit;
      End;
      Continue;
    End;
    If Sym = 257 Then
    Begin
      If DLastLen <> 0 Then DCopy(DLastLen, DOld[0]);
      Continue;
    End;
    K := Sym - 258;
    Dist := DOld[K];
    For I := K DownTo 1 Do DOld[I] := DOld[I - 1];
    DOld[0] := Dist;
    Len := DSlotToLen(DDecode(DRD));
    DLastLen := Len;
    DCopy(Len, Dist);
  End;
  DFlush(True);
  Unpack5 := True;
End;

{ ==================================================================== }
{ Entrees d'une archive                                                 }
{ ==================================================================== }

Type
  PEntry = ^TEntry;
  TEntry = Record
    Typ, Fmt : Byte;           { 2 fichier, 3 service ; format 4 ou 5 }
    Name : String;             { nom local (separateur local) }
    UName : String;            { nom enregistre (UTF-8, '/') }
    HPos, HLen : LongInt;      { en-tete brut dans l'archive }
    DPos, PSize, USize : LongInt;
    HFlags, FFlags : LongInt;
    Attr, MTime, Crc : LongInt;
    HasTime, HasCrc, IsDir, Big, SplitB, SplitA : Boolean;
    CompInfo, HostOS : LongInt;
    Enc : Boolean;
    EncFlags, Kdf : LongInt;
    Salt, Iv : TB16;
    Chk : Array[0..11] Of Byte;
    HashType : LongInt;        { -1 aucune, 0 BLAKE2sp }
    Hash : TB32;
    Redir : LongInt;           { type de redirection (lien, copie...) }
    RedirName : PString;
    Extra : PBytes;
    ExtraLen : LongInt;
    Sel, Drop, Ren, Dec : Boolean;
    Method4 : LongInt;
  End;

Var
  ArcF : File;
  ArcIsOpen : Boolean;
  ArcFSize, ArcFmt, ArcSfx : LongInt;
  ArcSolidF, ArcLocked, ArcVolume, ArcHasRR, ArcHdrEnc, ArcHasQO : Boolean;
  ArcVolNum, ArcMainFlags : LongInt;
  ArcKey : LongInt;
  ArcEncPos, ArcEncLen : LongInt;
  ArcCmt : PBytes;
  ArcCmtLen : LongInt;
  ArcCorrupt : Boolean;
  NEnt : LongInt;
  Ent : Array[1..MaxEnt] Of PEntry;
  HB : PBytes;
  HL, HP : LongInt;
  HBig : Boolean;
  ArcTime : LongInt;            { heure DOS du fichier de l'archive }

Procedure FreeEntry(Var E : PEntry);
Begin
  If E = Nil Then Exit;
  If E^.Extra <> Nil Then FreeMem(E^.Extra, E^.ExtraLen);
  If E^.RedirName <> Nil Then FreeStr(E^.RedirName);
  FreeMem(E, SizeOf(TEntry));
  E := Nil;
End;

Function NewEntry : PEntry;
Var E : PEntry;
Begin
  GetMem(E, SizeOf(TEntry));
  FillChar(E^, SizeOf(TEntry), 0);
  E^.HashType := -1;
  E^.Fmt := 5;
  E^.Typ := 2;
  NewEntry := E;
End;

Procedure CloseArc;
Var I : LongInt;
Begin
  If ArcIsOpen Then Close(ArcF);
  If IoResult <> 0 Then ;
  ArcIsOpen := False;
  For I := 1 To NEnt Do FreeEntry(Ent[I]);
  NEnt := 0;
  If ArcCmt <> Nil Then FreeMem(ArcCmt, ArcCmtLen + 1);
  ArcCmt := Nil;
  ArcCmtLen := 0;
End;

Function ARead(Pos : LongInt; P : PBytes; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  ARead := 0;
  If (Pos < 0) Or (Pos >= ArcFSize) Then Exit;
  Seek(ArcF, Pos);
  If IoResult <> 0 Then Exit;
  If Pos + N > ArcFSize Then N := ArcFSize - Pos;
  Got := 0;
  BlockRead(ArcF, P^, N, Got);
  If IoResult <> 0 Then Got := 0;
  ARead := Got;
End;

{ ==================================================================== }
{ Lecture des champs d'un en-tete (tampon HB)                           }
{ ==================================================================== }

Function HV : LongInt;
Var V, S, B : LongInt;
Begin
  V := 0; S := 0;
  While HP < HL Do
  Begin
    B := HB^[HP]; Inc(HP);
    If S < 32 Then V := V Or ((B And $7F) Shl S);
    If (S = 28) And ((B And $70) <> 0) Then HBig := True;
    If S > 31 Then If (B And $7F) <> 0 Then HBig := True;
    S := S + 7;
    If (B And $80) = 0 Then Break;
  End;
  HV := V;
End;

Function H1 : LongInt;
Begin
  If HP < HL Then
  Begin
    H1 := HB^[HP]; Inc(HP);
  End
  Else H1 := 0;
End;

Function H4 : LongInt;
Begin
  If HP + 4 <= HL Then H4 := Get4(HB, HP) Else H4 := 0;
  HP := HP + 4;
End;

Procedure HGet(P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
    If HP + I < HL Then P^[I] := HB^[HP + I] Else P^[I] := 0;
  HP := HP + N;
End;

{ en-tete RAR 5 en Pos : HB/HL = en-tete en clair, Len = place occupee }
Function ReadHdr5(Pos : LongInt; Var Len : LongInt) : Boolean;
Var Iv : TB16; T : TB16; A : TAes; V, S, I, B, Size, Pad : LongInt;
Begin
  ReadHdr5 := False;
  If ArcHdrEnc Then
  Begin
    If ARead(Pos, @Iv, 16) <> 16 Then Exit;
    If ARead(Pos + 16, @T, 16) <> 16 Then Exit;
    AesSetKey(A, @KeyCache[ArcKey].Key);
    A.Iv := Iv;
    AesCbcDec(A, @T, 16);
    V := 0; S := 0; I := 4;
    Repeat
      B := T[I]; Inc(I);
      V := V Or ((B And $7F) Shl S);
      S := S + 7;
    Until ((B And $80) = 0) Or (I >= 8);
    Size := I + V;
    If (V <= 0) Or (Size > HBufSize - 16) Then Exit;
    Pad := (Size + 15) And Not 15;
    If ARead(Pos + 16, HB, Pad) <> Pad Then Exit;
    A.Iv := Iv;
    AesCbcDec(A, HB, Pad);
    HL := Size;
    Len := 16 + Pad;
  End
  Else
  Begin
    If ARead(Pos, HB, 7) < 6 Then Exit;
    V := 0; S := 0; I := 4;
    Repeat
      B := HB^[I]; Inc(I);
      V := V Or ((B And $7F) Shl S);
      S := S + 7;
    Until ((B And $80) = 0) Or (I >= 7);
    Size := I + V;
    If (V <= 0) Or (Size > HBufSize) Then Exit;
    If ARead(Pos, HB, Size) <> Size Then Exit;
    HL := Size;
    Len := Size;
  End;
  If Crc32(@HB^[4], HL - 4) <> Get4(HB, 0) Then Exit;
  ReadHdr5 := True;
End;

Function GetPassword : Boolean;
Var S : String;
Begin
  If Not PasswordSet Then
  Begin
    If OptPswNo Or OptInul Then
    Begin
      GetPassword := False;
      Exit;
    End;
    Write('Entrez le mot de passe : ');
    ReadLn(S);
    Password := S;
    PasswordSet := True;
  End;
  GetPassword := Password <> '';
End;

{ controle du mot de passe : 8 octets plus 4 octets de SHA-256 }
Function PswCheckOk(Idx : LongInt; Var Chk : Array Of Byte) : Boolean;
Var I : LongInt; T : TB32; Ok : Boolean;
Begin
  Sha256(@Chk[0], 8, T);
  Ok := True;
  For I := 0 To 3 Do If T[I] <> Chk[8 + I] Then Ok := False;
  If Not Ok Then
  Begin
    PswCheckOk := True;    { controle illisible : on ne peut rien conclure }
    Exit;
  End;
  For I := 0 To 7 Do If KeyCache[Idx].Check[I] <> Chk[I] Then Ok := False;
  PswCheckOk := Ok;
End;

Procedure ParseExtra5(E : PEntry; Start : LongInt);
Var P, RSize, RStart, RType, Fl, Lo, Hi, T, NL, Save : LongInt; S : String; B : Array[0..255] Of Byte;
Begin
  P := Start;
  While P < HL Do
  Begin
    HP := P;
    RSize := HV;
    RStart := HP;
    If (RSize <= 0) Or (RStart + RSize > HL) Then Break;
    Save := HL;
    HL := RStart + RSize;
    RType := HV;
    Case RType Of
      1 :
        Begin
          E^.Enc := True;
          T := HV;
          E^.EncFlags := HV;
          E^.Kdf := H1;
          HGet(@E^.Salt, 16);
          HGet(@E^.Iv, 16);
          If (E^.EncFlags And 1) <> 0 Then HGet(@E^.Chk, 12);
        End;
      2 :
        Begin
          T := HV;
          If T = 0 Then
          Begin
            E^.HashType := 0;
            HGet(@E^.Hash, 32);
          End;
        End;
      3 :
        Begin
          Fl := HV;
          If (Fl And 2) <> 0 Then
          Begin
            If (Fl And 1) <> 0 Then E^.MTime := H4
            Else
            Begin
              Lo := H4; Hi := H4;
              E^.MTime := FileTimeToUnix(Lo, Hi);
            End;
            E^.HasTime := True;
          End;
        End;
      5 :
        Begin
          E^.Redir := HV;
          Fl := HV;
          NL := HV;
          If NL > 255 Then NL := 255;
          HGet(@B, NL);
          S := FromUtf8(@B, NL);
          E^.RedirName := NewStr(S);
        End;
    End;
    HL := Save;
    P := RStart + RSize;
  End;
End;

{ lecture d'une archive RAR 5 a partir de la signature }
Procedure ReadArc5;
Var Pos, Len, HSize, HType, HFl, ExSize, DSize, AFl, I, NL, Ver, EFl : LongInt;
    E : PEntry; Salt : TB16; Chk : Array[0..11] Of Byte; Kdf : LongInt; NameB : Array[0..255] Of Byte;
Begin
  Pos := ArcSfx + 8;
  While Pos < ArcFSize Do
  Begin
    If Not ReadHdr5(Pos, Len) Then
    Begin
      If ArcHdrEnc And (NEnt = 0) Then Fatal(RC_PASS, 'Mot de passe incorrect pour ' + ArcName);
      ArcCorrupt := True;
      Err(RC_FATAL, 'En-t'#136'te endommag'#130' dans ' + ArcName + ' (position ' + IStr(Pos) + ')');
      Exit;
    End;
    HP := 4; HBig := False;
    HSize := HV;
    HType := HV;
    HFl := HV;
    ExSize := 0; DSize := 0;
    If (HFl And 1) <> 0 Then ExSize := HV;
    If (HFl And 2) <> 0 Then DSize := HV;
    Case HType Of
      1 :
        Begin
          AFl := HV;
          ArcMainFlags := AFl;
          ArcVolume := (AFl And 1) <> 0;
          ArcSolidF := (AFl And 4) <> 0;
          ArcHasRR := (AFl And 8) <> 0;
          ArcLocked := (AFl And $10) <> 0;
          If (AFl And 2) <> 0 Then ArcVolNum := HV;
        End;
      4 :
        Begin
          Ver := HV;
          EFl := HV;
          Kdf := H1;
          HGet(@Salt, 16);
          For I := 0 To 11 Do Chk[I] := 0;
          If (EFl And 1) <> 0 Then HGet(@Chk, 12);
          If Ver <> 0 Then Fatal(RC_FATAL, 'Chiffrement inconnu dans ' + ArcName);
          ArcEncPos := Pos; ArcEncLen := Len;
          If Not GetPassword Then Fatal(RC_PASS, 'Mot de passe requis pour ' + ArcName);
          ArcKey := DeriveKey(@Salt, Kdf);
          If ((EFl And 1) <> 0) And Not PswCheckOk(ArcKey, Chk) Then
            Fatal(RC_PASS, 'Mot de passe incorrect pour ' + ArcName);
          ArcHdrEnc := True;
        End;
      2, 3 :
        Begin
          E := NewEntry;
          E^.Typ := HType;
          E^.HPos := Pos; E^.HLen := Len;
          E^.HFlags := HFl;
          E^.SplitB := (HFl And 8) <> 0;
          E^.SplitA := (HFl And $10) <> 0;
          E^.PSize := DSize;
          E^.DPos := Pos + Len;
          E^.FFlags := HV;
          E^.USize := HV;
          E^.Attr := HV;
          If (E^.FFlags And 2) <> 0 Then
          Begin
            E^.MTime := H4; E^.HasTime := True;
          End;
          If (E^.FFlags And 4) <> 0 Then
          Begin
            E^.Crc := H4; E^.HasCrc := True;
          End;
          E^.CompInfo := HV;
          E^.HostOS := HV;
          NL := HV;
          E^.IsDir := (E^.FFlags And 1) <> 0;
          E^.Big := HBig;
          If NL > 255 Then I := 255 Else I := NL;
          HGet(@NameB, I);
          HP := HP + NL - I;
          E^.UName[0] := Chr(I);
          Move(NameB, E^.UName[1], I);
          E^.Name := FromUtf8(@NameB, I);
          If ExSize > 0 Then
          Begin
            E^.ExtraLen := ExSize;
            GetMem(E^.Extra, ExSize);
            Move(HB^[HL - ExSize], E^.Extra^, ExSize);
            ParseExtra5(E, HL - ExSize);
          End;
          If (HType = 3) And (E^.UName = 'CMT') And (ArcCmt = Nil) Then
          Begin
            { commentaire : stocke ou compresse, lu plus loin }
            E^.Sel := True;
          End;
          If HType = 3 Then
          Begin
            If E^.UName = 'QO' Then ArcHasQO := True;
            If E^.UName = 'RR' Then ArcHasRR := True;
          End;
          If NEnt < MaxEnt Then
          Begin
            Inc(NEnt);
            Ent[NEnt] := E;
          End
          Else
          Begin
            FreeEntry(E);
            Err(RC_FATAL, 'Trop de fichiers dans l''archive');
            Exit;
          End;
        End;
      5 :
        Exit;
    End;
    Pos := Pos + Len + DSize;
  End;
End;

{ lecture d'une archive RAR 1.5 a 4.x }
Procedure ReadArc4;
Var Pos, HCrc, HType, HFl, HSize, Add, NS, Off, I, Z : LongInt; E : PEntry;
Begin
  Pos := ArcSfx + 7;
  While Pos + 7 <= ArcFSize Do
  Begin
    If ARead(Pos, HB, 7) <> 7 Then Break;
    HCrc := HB^[0] Or (HB^[1] Shl 8);
    HType := HB^[2];
    HFl := HB^[3] Or (HB^[4] Shl 8);
    HSize := HB^[5] Or (HB^[6] Shl 8);
    If HSize < 7 Then
    Begin
      ArcCorrupt := True;
      Err(RC_FATAL, 'En-t'#136'te endommag'#130' dans ' + ArcName);
      Exit;
    End;
    If ARead(Pos, HB, HSize) <> HSize Then Break;
    HL := HSize;
    Add := 0;
    If ((HFl And $8000) <> 0) Or (HType = $74) Then
      If HSize >= 11 Then Add := Get4(HB, 7);
    If (Crc32(@HB^[2], HSize - 2) And $FFFF) <> HCrc Then
      If (HType = $73) Or (HType = $74) Then
      Begin
        ArcCorrupt := True;
        Err(RC_CRC, 'En-t'#136'te endommag'#130' dans ' + ArcName);
      End;
    Case HType Of
      $73 :
        Begin
          ArcMainFlags := HFl;
          ArcVolume := (HFl And 1) <> 0;
          ArcLocked := (HFl And 4) <> 0;
          ArcSolidF := (HFl And 8) <> 0;
          ArcHasRR := (HFl And $40) <> 0;
          If (HFl And $80) <> 0 Then
            Fatal(RC_FATAL, 'En-t'#136'tes chiffr'#130's RAR 4.x non pris en charge : ' + ArcName);
        End;
      $74, $7A :
        If HSize >= 32 Then
        Begin
          E := NewEntry;
          E^.Fmt := 4;
          If HType = $74 Then E^.Typ := 2 Else E^.Typ := 3;
          E^.HPos := Pos; E^.HLen := HSize;
          E^.HFlags := HFl;
          E^.PSize := Add;
          E^.DPos := Pos + HSize;
          E^.USize := Get4(HB, 11);
          E^.HostOS := HB^[15];
          E^.Crc := Get4(HB, 16); E^.HasCrc := True;
          E^.MTime := DosToUnix(Get4(HB, 20)); E^.HasTime := True;
          E^.CompInfo := HB^[24];         { version pour extraire }
          E^.Method4 := HB^[25];
          NS := HB^[26] Or (HB^[27] Shl 8);
          E^.Attr := Get4(HB, 28);
          Off := 32;
          If (HFl And $100) <> 0 Then
          Begin
            If (Get4(HB, 32) <> 0) Or (Get4(HB, 36) <> 0) Then E^.Big := True;
            Off := 40;
          End;
          If Off + NS > HSize Then NS := HSize - Off;
          If NS > 255 Then NS := 255;
          Z := NS;
          If (HFl And $200) <> 0 Then
          Begin
            For I := NS - 1 DownTo 0 Do If HB^[Off + I] = 0 Then Z := I;
          End;
          E^.UName[0] := Chr(Z);
          Move(HB^[Off], E^.UName[1], Z);
          If ((HFl And $200) <> 0) And (Z = NS) Then E^.Name := FromUtf8(@HB^[Off], Z)
          Else E^.Name := LocalSep(E^.UName);
          E^.Name := LocalSep(E^.Name);
          E^.IsDir := (HType = $74) And ((HFl And $E0) = $E0);
          E^.Enc := (HFl And 4) <> 0;
          If (HType = $74) And ((HFl And $10) <> 0) Then E^.CompInfo := E^.CompInfo Or $1000;
          E^.SplitB := (HFl And 1) <> 0;
          E^.SplitA := (HFl And 2) <> 0;
          If NEnt < MaxEnt Then
          Begin
            Inc(NEnt);
            Ent[NEnt] := E;
          End
          Else FreeEntry(E);
        End;
      $7B :
        Exit;
    End;
    Pos := Pos + HSize + Add;
  End;
End;

Function Method5(E : PEntry) : LongInt;
Begin
  Method5 := (E^.CompInfo Shr 7) And 7;
End;

Function SolidBit(E : PEntry) : Boolean;
Begin
  If E^.Fmt = 5 Then SolidBit := (E^.CompInfo And $40) <> 0
  Else SolidBit := (E^.CompInfo And $1000) <> 0;
End;

Function DictSize5(E : PEntry) : LongInt;
Var N : LongInt;
Begin
  If (E^.CompInfo And $3F) = 0 Then N := (E^.CompInfo Shr 10) And 15
  Else N := (E^.CompInfo Shr 10) And 31;
  If N > 12 Then DictSize5 := MaxLongInt Else DictSize5 := LongInt($20000) Shl N;
End;

Function IsCompressed(E : PEntry) : Boolean;
Begin
  If E^.Fmt = 5 Then IsCompressed := Method5(E) <> 0
  Else IsCompressed := E^.Method4 <> $30;
End;

{ ouverture d'une archive : rend False si le fichier n'existe pas }
Function OpenArc(Const Name : String) : Boolean;
Var Sig : Array[0..7] Of Byte; Buf : PBytes; N, I, Pos, CL : LongInt; Found : Boolean;
Begin
  OpenArc := False;
  CloseArc;
  ArcFmt := 0; ArcSfx := 0; ArcSolidF := False; ArcLocked := False; ArcVolume := False;
  ArcHasRR := False; ArcHdrEnc := False; ArcHasQO := False; ArcVolNum := 0; ArcMainFlags := 0;
  ArcEncPos := 0; ArcEncLen := 0; ArcCorrupt := False;
  Assign(ArcF, Name);
  FileMode := 0;
  Reset(ArcF, 1);
  FileMode := 2;
  If IoResult <> 0 Then Exit;
  ArcIsOpen := True;
  ArcFSize := FileSize(ArcF);
  GetFTime(ArcF, ArcTime);
  If IoResult <> 0 Then ArcTime := 0;
  OpenArc := True;
  { signature au debut, ou apres un module auto-extractible }
  GetMem(Buf, IoSize + 16);
  Pos := 0;
  Found := False;
  While (Not Found) And (Pos < ArcFSize) And (Pos < 8388608) Do
  Begin
    N := ARead(Pos, Buf, IoSize + 8);
    If N < 7 Then Break;
    I := 0;
    While (I + 7 <= N) And Not Found Do
    Begin
      If (Buf^[I] = $52) And (Buf^[I + 1] = $61) And (Buf^[I + 2] = $72) And (Buf^[I + 3] = $21) And
         (Buf^[I + 4] = $1A) And (Buf^[I + 5] = $07) Then
      Begin
        If (I + 7 < N) And (Buf^[I + 6] = 1) And (Buf^[I + 7] = 0) Then
        Begin
          ArcFmt := 5; ArcSfx := Pos + I; Found := True;
        End
        Else If Buf^[I + 6] = 0 Then
        Begin
          ArcFmt := 4; ArcSfx := Pos + I; Found := True;
        End;
      End;
      Inc(I);
    End;
    Pos := Pos + IoSize;
  End;
  FreeMem(Buf, IoSize + 16);
  If Not Found Then Exit;
  If ArcFmt = 5 Then ReadArc5 Else ReadArc4;
End;

{ ==================================================================== }
{ Sources et destinations des donnees                                   }
{ ==================================================================== }

Var
  { donnees compressees lues dans l'archive }
  PrPos, PrLeft : LongInt;
  PrEnc : Boolean;
  PrAes : TAes;
  { donnees decompressees : 0 rien (test), 1 fichier, 2 sortie standard,
    3 memoire, 4 recherche }
  UoMode : LongInt;
  UoFile : File;
  UoLeft, UoCount, UoCrc : LongInt;
  UoB2 : TB2sp;
  UoUseB2, UoErr, UoOver : Boolean;
  UoMem : PBytes;
  UoMemCap : LongInt;
  { recherche (commande i) }
  SrchStr : String;
  SrchCase, SrchFound : Boolean;
  SrchTail : String;
  SrchName : String;
  SrchCount : LongInt;
  { source du compresseur }
  SrMode : LongInt;               { 1 fichier, 2 entree standard }
  SrFile : File;
  SrCrc, SrCount : LongInt;
  SrB2 : TB2sp;
  SrUseB2, SrErr : Boolean;
  { donnees compressees ecrites dans l'archive }
  OutF : File;
  OBuf : PBytes;
  ON_, OBase : LongInt;
  OErr, OIsOpen : Boolean;
  OName : String;
  PkEnc : Boolean;
  PkAes : TAes;
  PkPend : TB16;
  PkPendN, PkCount : LongInt;
  PkTmp : PBytes;

Function PackRead(P : PBytes; N : LongInt) : LongInt;
Var Got : LongInt;
Begin
  If N > PrLeft Then N := PrLeft;
  If PrEnc Then N := N And Not 15;
  If N <= 0 Then
  Begin
    PackRead := 0;
    Exit;
  End;
  Got := ARead(PrPos, P, N);
  If PrEnc Then
  Begin
    Got := Got And Not 15;
    AesCbcDec(PrAes, P, Got);
  End;
  PrPos := PrPos + Got;
  PrLeft := PrLeft - Got;
  If Got < N Then PrLeft := 0;
  PackRead := Got;
End;

Procedure StdOutBytes(P : PBytes; N : LongInt);
{$IFDEF OS2PC}
Var W : LongInt;
Begin

  If N > 0 Then W := DosWrite(1, LongInt(P), N, LongInt(@W));
End;
{$ELSE}
Begin
  Flush(Output);
  If N > 0 Then fpWrite(1, P^, N);
End;
{$ENDIF}

Procedure SearchBytes(P : PBytes; N : LongInt);
Var I, J, L : LongInt; S : String; C : Char; Ok : Boolean;
Begin
  L := Length(SrchStr);
  If L = 0 Then Exit;
  S := SrchTail;
  For I := 0 To N - 1 Do
  Begin
    C := Chr(P^[I]);
    If Not SrchCase Then C := UpCase(C);
    If Length(S) >= L Then Delete(S, 1, 1);
    S := S + C;
    If Length(S) = L Then
    Begin
      Ok := True;
      For J := 1 To L Do If S[J] <> SrchStr[J] Then Begin Ok := False; Break; End;
      If Ok Then
      Begin
        Inc(SrchCount);
        If SrchCount <= 32 Then
          SayLn(PadR(SrchName, 40) + ' trouv'#130' '#133' la position ' + IStr(UoCount + I + 1 - L));
        SrchFound := True;
      End;
    End;
  End;
  SrchTail := S;
End;

Procedure UnpOut(P : PBytes; N : LongInt);
Var W : LongInt;
Begin
  If N <= 0 Then Exit;
  If (UoLeft >= 0) And (N > UoLeft) Then
  Begin
    N := UoLeft;
    UoOver := True;
    If N <= 0 Then Exit;
  End;
  UoCrc := CrcUpd(UoCrc, P, N);
  If UoUseB2 Then B2spUpdate(UoB2, P, N);
  Case UoMode Of
    1 :
      If Not UoErr Then
      Begin
        BlockWrite(UoFile, P^, N, W);
        If (IoResult <> 0) Or (W <> N) Then UoErr := True;
      End;
    2 : StdOutBytes(P, N);
    3 :
      If UoCount + N <= UoMemCap Then Move(P^, UoMem^[UoCount], N);
    4 : SearchBytes(P, N);
  End;
  UoCount := UoCount + N;
  If UoLeft >= 0 Then UoLeft := UoLeft - N;
End;

Function SrcRead(P : PBytes; N : LongInt) : LongInt;
Var Got : LongInt;
{$IFDEF OS2PC}
    R : LongInt;
{$ENDIF}
Begin
  Got := 0;
  If SrMode = 1 Then
  Begin
    BlockRead(SrFile, P^, N, Got);
    If IoResult <> 0 Then
    Begin
      SrErr := True;
      Got := 0;
    End;
  End
  Else If SrMode = 2 Then
  Begin
    {$IFDEF OS2PC}
    If DosRead(0, LongInt(P), N, LongInt(@Got)) <> 0 Then Got := 0;
    {$ELSE}
    Got := fpRead(0, P^, N);
    If Got < 0 Then Got := 0;
    {$ENDIF}
  End;
  If Got > 0 Then
  Begin
    SrCrc := CrcUpd(SrCrc, P, Got);
    If SrUseB2 Then B2spUpdate(SrB2, P, Got);
    SrCount := SrCount + Got;
  End;
  SrcRead := Got;
End;

{ --- ecriture de l'archive --- }

Procedure OFlush;
Var W : LongInt;
Begin
  If ON_ > 0 Then
  Begin
    BlockWrite(OutF, OBuf^, ON_, W);
    If (IoResult <> 0) Or (W <> ON_) Then OErr := True;
    OBase := OBase + ON_;
    ON_ := 0;
  End;
End;

Procedure OWrite(P : PBytes; N : LongInt);
Var K, W : LongInt;
Begin
  While N > 0 Do
  Begin
    If (ON_ = 0) And (N >= IoSize) Then
    Begin
      BlockWrite(OutF, P^, N, W);
      If (IoResult <> 0) Or (W <> N) Then OErr := True;
      OBase := OBase + N;
      Exit;
    End;
    K := IoSize - ON_;
    If K > N Then K := N;
    Move(P^, OBuf^[ON_], K);
    ON_ := ON_ + K;
    If ON_ = IoSize Then OFlush;
    P := @P^[K];
    N := N - K;
  End;
End;

Function OTell : LongInt;
Begin
  OTell := OBase + ON_;
End;

Procedure OPatch(Pos : LongInt; P : PBytes; N : LongInt);
Var W : LongInt;
Begin
  OFlush;
  Seek(OutF, Pos);
  BlockWrite(OutF, P^, N, W);
  If (IoResult <> 0) Or (W <> N) Then OErr := True;
  Seek(OutF, OBase);
  If IoResult <> 0 Then OErr := True;
End;

Procedure OTrunc(Pos : LongInt);
Begin
  OFlush;
  Seek(OutF, Pos);
  Truncate(OutF);
  If IoResult <> 0 Then OErr := True;
  OBase := Pos;
End;

Function OCreate(Const Name : String) : Boolean;
Begin
  OCreate := False;
  Assign(OutF, Name);
  Rewrite(OutF, 1);
  If IoResult <> 0 Then Exit;
  OName := Name;
  OIsOpen := True;
  OErr := False;
  ON_ := 0; OBase := 0;
  If OBuf = Nil Then GetMem(OBuf, IoSize);
  OCreate := True;
End;

Procedure OClose;
Begin
  If Not OIsOpen Then Exit;
  OFlush;
  Close(OutF);
  If IoResult <> 0 Then OErr := True;
  OIsOpen := False;
End;

Procedure PackOut(P : PBytes; N : LongInt);
Var K, I : LongInt;
Begin
  If Not PkEnc Then
  Begin
    OWrite(P, N);
    PkCount := PkCount + N;
    Exit;
  End;
  If PkTmp = Nil Then GetMem(PkTmp, IoSize + 16);
  While N > 0 Do
  Begin
    { completer le bloc en attente }
    While (PkPendN > 0) And (PkPendN < 16) And (N > 0) Do
    Begin
      PkPend[PkPendN] := P^[0];
      Inc(PkPendN);
      P := @P^[1];
      Dec(N);
    End;
    If PkPendN = 16 Then
    Begin
      AesCbcEnc(PkAes, @PkPend, 16);
      OWrite(@PkPend, 16);
      PkCount := PkCount + 16;
      PkPendN := 0;
    End;
    If N = 0 Then Exit;
    K := N And Not 15;
    If K > IoSize Then K := IoSize;
    If K > 0 Then
    Begin
      Move(P^, PkTmp^, K);
      AesCbcEnc(PkAes, PkTmp, K);
      OWrite(PkTmp, K);
      PkCount := PkCount + K;
      P := @P^[K];
      N := N - K;
    End
    Else
    Begin
      For I := 0 To N - 1 Do PkPend[I] := P^[I];
      PkPendN := N;
      N := 0;
    End;
  End;
End;

Procedure PackEnd;
Var I : LongInt;
Begin
  If PkEnc And (PkPendN > 0) Then
  Begin
    For I := PkPendN To 15 Do PkPend[I] := 0;
    AesCbcEnc(PkAes, @PkPend, 16);
    OWrite(@PkPend, 16);
    PkCount := PkCount + 16;
    PkPendN := 0;
  End;
End;

{ ==================================================================== }
{ Construction des en-tetes RAR 5                                       }
{ ==================================================================== }

Var
  WB : PBytes;           { corps de l'en-tete }
  WN : LongInt;
  HOut : PBytes;         { en-tete complet }
  HOutLen : LongInt;
  WHdrEnc : Boolean;     { en-tetes chiffres a l'ecriture (-hp) }
  WKey : LongInt;
  WSalt : TB16;
  WKdf : LongInt;

Procedure WV(V : LongInt);
Begin
  Repeat
    If (V Shr 7) <> 0 Then WB^[WN] := (V And $7F) Or $80 Else WB^[WN] := V And $7F;
    Inc(WN);
    V := V Shr 7;
  Until V = 0;
End;

{ entier variable de N octets (place fixe, pour reecrire l'en-tete) }
Procedure WVFix(V, N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do
  Begin
    If I < N Then WB^[WN] := (V And $7F) Or $80 Else WB^[WN] := V And $7F;
    Inc(WN);
    V := V Shr 7;
  End;
End;

Procedure W1(V : LongInt);
Begin
  WB^[WN] := V And 255;
  Inc(WN);
End;

Procedure W4(V : LongInt);
Begin
  Put4(WB, WN, V);
  WN := WN + 4;
End;

Procedure WMem(P : PBytes; N : LongInt);
Begin
  If N > 0 Then Move(P^, WB^[WN], N);
  WN := WN + N;
End;

Procedure WStr(Const S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do W1(Ord(S[I]));
End;

{ corps WB[0..WN) -> en-tete HOut (CRC32, taille, corps ; chiffre si -hp) }
Procedure MakeHdr(Var Iv : TB16; NewIv : Boolean);
Var I, K, L : LongInt; A : TAes;
Begin
  { taille en vint devant le corps }
  L := WN;
  K := 4;
  Repeat
    If (L Shr 7) <> 0 Then HOut^[K] := (L And $7F) Or $80 Else HOut^[K] := L And $7F;
    Inc(K);
    L := L Shr 7;
  Until L = 0;
  Move(WB^, HOut^[K], WN);
  K := K + WN;
  Put4(HOut, 0, Crc32(@HOut^[4], K - 4));
  HOutLen := K;
  If WHdrEnc Then
  Begin
    L := (K + 15) And Not 15;
    For I := K To L - 1 Do HOut^[I] := 0;
    If NewIv Then RandFill(@Iv, 16);
    AesSetKey(A, @KeyCache[WKey].Key);
    A.Iv := Iv;
    AesCbcEnc(A, HOut, L);
    Move(HOut^, HOut^[16], L);
    For I := 0 To 15 Do HOut^[I] := Iv[I];
    HOutLen := L + 16;
  End;
End;

Procedure WriteHdr;
Var Iv : TB16;
Begin
  MakeHdr(Iv, True);
  OWrite(HOut, HOutLen);
End;

{ corps d'un en-tete de fichier ou de service }
Procedure BodyFile(E : PEntry; Fixed : Boolean);
Var HF, FF : LongInt;
Begin
  WN := 0;
  WV(E^.Typ);
  HF := 0;
  If E^.ExtraLen > 0 Then HF := HF Or 1;
  If Not E^.IsDir Then HF := HF Or 2;
  WV(HF);
  If (HF And 1) <> 0 Then WV(E^.ExtraLen);
  If (HF And 2) <> 0 Then
    If Fixed Then WVFix(E^.PSize, 5) Else WV(E^.PSize);
  FF := E^.FFlags And 8;
  If E^.IsDir Then FF := FF Or 1;
  If E^.HasTime Then FF := FF Or 2;
  If E^.HasCrc Then FF := FF Or 4;
  WV(FF);
  If Fixed Then WVFix(E^.USize, 5) Else WV(E^.USize);
  WV(E^.Attr);
  If E^.HasTime Then W4(E^.MTime);
  If E^.HasCrc Then W4(E^.Crc);
  WV(E^.CompInfo);
  WV(E^.HostOS);
  WV(Length(E^.UName));
  WStr(E^.UName);
  If E^.ExtraLen > 0 Then WMem(E^.Extra, E^.ExtraLen);
End;

{ zone extra d'un nouveau fichier : chiffrement, empreinte BLAKE2sp }
Procedure BuildExtra(E : PEntry);
Var X : Array[0..127] Of Byte; N, I : LongInt; T : TB32;
Begin
  N := 0;
  If E^.Enc Then
  Begin
    X[N] := 48; X[N + 1] := 1; X[N + 2] := 0; X[N + 3] := 1; X[N + 4] := E^.Kdf;
    N := N + 5;
    For I := 0 To 15 Do X[N + I] := E^.Salt[I];
    N := N + 16;
    For I := 0 To 15 Do X[N + I] := E^.Iv[I];
    N := N + 16;
    For I := 0 To 7 Do X[N + I] := KeyCache[WKey].Check[I];
    Sha256(@X[N], 8, T);
    For I := 0 To 3 Do X[N + 8 + I] := T[I];
    N := N + 12;
  End;
  If E^.HashType = 0 Then
  Begin
    X[N] := 34; X[N + 1] := 2; X[N + 2] := 0;
    N := N + 3;
    For I := 0 To 31 Do X[N + I] := E^.Hash[I];
    N := N + 32;
  End;
  If E^.Extra <> Nil Then FreeMem(E^.Extra, E^.ExtraLen);
  E^.Extra := Nil;
  E^.ExtraLen := N;
  If N > 0 Then
  Begin
    GetMem(E^.Extra, N);
    Move(X, E^.Extra^, N);
  End;
End;

Procedure WriteSignature;
Var S : Array[0..7] Of Byte;
Begin
  S[0] := $52; S[1] := $61; S[2] := $72; S[3] := $21; S[4] := $1A; S[5] := $07; S[6] := 1; S[7] := 0;
  OWrite(@S, 8);
End;

{ en-tete de chiffrement de l'archive (-hp), en clair }
Procedure WriteEncHeader;
Var I : LongInt; T : TB32; Save : Boolean; Iv : TB16;
Begin
  WN := 0;
  WV(4); WV(0); WV(0); WV(1); W1(WKdf);
  For I := 0 To 15 Do W1(WSalt[I]);
  For I := 0 To 7 Do W1(KeyCache[WKey].Check[I]);
  Sha256(@KeyCache[WKey].Check, 8, T);
  For I := 0 To 3 Do W1(T[I]);
  Save := WHdrEnc;
  WHdrEnc := False;
  MakeHdr(Iv, False);
  OWrite(HOut, HOutLen);
  WHdrEnc := Save;
End;

Procedure WriteMainHeader(Solid, Locked : Boolean);
Var F : LongInt;
Begin
  WN := 0;
  WV(1); WV(0);
  F := 0;
  If Solid Then F := F Or 4;
  If Locked Then F := F Or $10;
  WV(F);
  WriteHdr;
End;

Procedure WriteEndHeader;
Begin
  WN := 0;
  WV(5); WV(0); WV(0);
  WriteHdr;
End;

{ commentaire de l'archive : service CMT, stocke }
Procedure WriteComment(P : PBytes; N : LongInt);
Var E : PEntry;
Begin
  If N <= 0 Then Exit;
  E := NewEntry;
  E^.Typ := 3;
  E^.UName := 'CMT';
  E^.USize := N; E^.PSize := N;
  E^.HasCrc := True;
  E^.Crc := Crc32(P, N);
  BodyFile(E, False);
  WriteHdr;
  OWrite(P, N);
  FreeEntry(E);
End;

{ ==================================================================== }
{ Affichage                                                             }
{ ==================================================================== }

Procedure Banner;
Begin
  If OptIdc Or OptIdq Or OptInul Then Exit;
  SayLn('');
  SayLn('RAR ' + RarVer + ' pour OS2-Zero   Clone libre (format RAR 5.0)   2026');
  SayLn('');
End;

{ nom affiche suivi de OK a droite }
Procedure SayItem(Const Verb, Name : String);
Begin
  If OptIdq Or OptIdn Or OptInul Then Exit;
  Say(PadR(Verb, 12) + Name);
End;

Procedure SayOk(Const Verb, Name, Res : String);
Var L : LongInt;
Begin
  If OptIdq Or OptIdn Or OptInul Then Exit;
  L := 12 + Length(Name);
  If Not LinePend Then L := 0;
  If L < 66 Then Say(PadR('', 66 - L)) Else Say(' ');
  SayLn(Res);
End;

{ attributs comme RAR : Unix -rwxr-xr-x, Windows ..A.... }
Function AttrStr(E : PEntry) : String;
Var A : LongInt; S : String;
Begin
  A := E^.Attr;
  If (E^.Fmt = 5) And (E^.HostOS = 1) Or (E^.Fmt = 4) And (E^.HostOS = 3) Then
  Begin
    S := '----------';
    Case (A Shr 12) And 15 Of
      4 : S[1] := 'd';
      10 : S[1] := 'l';
      2 : S[1] := 'c';
      6 : S[1] := 'b';
      1 : S[1] := 'p';
      12 : S[1] := 's';
    End;
    If (A And $100) <> 0 Then S[2] := 'r';
    If (A And $80) <> 0 Then S[3] := 'w';
    If (A And $40) <> 0 Then S[4] := 'x';
    If (A And $20) <> 0 Then S[5] := 'r';
    If (A And $10) <> 0 Then S[6] := 'w';
    If (A And $8) <> 0 Then S[7] := 'x';
    If (A And $4) <> 0 Then S[8] := 'r';
    If (A And $2) <> 0 Then S[9] := 'w';
    If (A And $1) <> 0 Then S[10] := 'x';
  End
  Else
  Begin
    S := '  .......';
    If ((A And $10) <> 0) Or E^.IsDir Then S[3] := 'D';
    If (A And 1) <> 0 Then S[4] := 'R';
    If (A And 2) <> 0 Then S[5] := 'H';
    If (A And 4) <> 0 Then S[6] := 'S';
    If (A And $20) <> 0 Then S[7] := 'A';
    If (A And $800) <> 0 Then S[8] := 'C';
    If (A And $2000) <> 0 Then S[9] := 'I';
  End;
  AttrStr := S;
End;

Function HostStr(E : PEntry) : String;
Begin
  If E^.Fmt = 5 Then
  Begin
    If E^.HostOS = 0 Then HostStr := 'Windows' Else HostStr := 'Unix';
  End
  Else
    Case E^.HostOS Of
      0 : HostStr := 'MS-DOS';
      1 : HostStr := 'OS/2';
      2 : HostStr := 'Windows';
      3 : HostStr := 'Unix';
      4 : HostStr := 'Mac OS';
      5 : HostStr := 'BeOS';
    Else HostStr := IStr(E^.HostOS);
    End;
End;

Function DictStr(D : LongInt) : String;
Begin
  If D >= 1048576 Then DictStr := IStr(D Div 1048576) + 'm' Else DictStr := IStr(D Div 1024) + 'k';
End;

Procedure ShowComment;
Var I, Start : LongInt; S : String;
Begin
  If (ArcCmt = Nil) Or OptCMinus Or OptInul Or OptIdq Then Exit;
  SayLn('Commentaire de l''archive :');
  Start := 0;
  For I := 0 To ArcCmtLen Do
    If (I = ArcCmtLen) Or (ArcCmt^[I] = 10) Then
    Begin
      S := '';
      While (Start < I) And (Length(S) < 250) Do
      Begin
        If ArcCmt^[Start] <> 13 Then S := S + Chr(ArcCmt^[Start]);
        Inc(Start);
      End;
      Start := I + 1;
      If (I < ArcCmtLen) Or (S <> '') Then SayLn(Utf8Line(S));
    End;
  SayLn('');
End;

Function DetailStr : String;
Var S : String;
Begin
  If ArcFmt = 5 Then S := 'RAR 5' Else S := 'RAR 4';
  If ArcSfx > 0 Then S := S + ', SFX';
  If ArcVolume Then S := S + ', volume';
  If ArcSolidF Then S := S + ', solide';
  If ArcHasRR Then S := S + ', enregistrement de r'#130'paration';
  If ArcLocked Then S := S + ', verrouill'#130'e';
  If ArcHdrEnc Then S := S + ', en-t'#136'tes chiffr'#130's';
  DetailStr := S;
End;

{ ==================================================================== }
{ Selection des entrees                                                 }
{ ==================================================================== }

{ nom dans l'archive apres -ap (False si hors du chemin) }
Function ApName(Const N : String; Var R : String) : Boolean;
Var P : String;
Begin
  ApName := True;
  R := N;
  If OptAp = '' Then Exit;
  P := LocalSep(OptAp);
  While (P <> '') And IsSep(P[Length(P)]) Do Delete(P, Length(P), 1);
  While (P <> '') And IsSep(P[1]) Do Delete(P, 1, 1);
  If P = '' Then Exit;
  If (Length(N) > Length(P)) And SameName(Copy(N, 1, Length(P)), P) And IsSep(N[Length(P) + 1]) Then
    R := Copy(N, Length(P) + 2, 255)
  Else ApName := False;
End;

Function EntSelected(E : PEntry) : Boolean;
Var I : LongInt; R : String; Ok : Boolean;
Begin
  EntSelected := False;
  If E^.Typ <> 2 Then Exit;
  If Not ApName(E^.Name, R) Then Exit;
  If NArgs = 0 Then Ok := True
  Else
  Begin
    Ok := False;
    For I := 1 To NArgs Do
      If MaskMatch(Args[I]^, R) Or MaskMatch(Args[I]^, E^.Name) Then Ok := True;
  End;
  If Ok And Excluded(E^.Name) Then Ok := False;
  If Ok And (OptExclAttr <> 0) And ((E^.Attr And OptExclAttr) <> 0) And (E^.HostOS = 0) Then Ok := False;
  If Ok And (OptInclAttr <> 0) And ((E^.Attr And OptInclAttr) = 0) And (E^.HostOS = 0) Then Ok := False;
  If Ok And (OptSl > 0) And (E^.USize >= OptSl) Then Ok := False;
  If Ok And (OptSm > 0) And (E^.USize <= OptSm) Then Ok := False;
  If Ok And (OptTa <> 0) And (E^.MTime < OptTa) Then Ok := False;
  If Ok And (OptTb <> 0) And (E^.MTime >= OptTb) Then Ok := False;
  EntSelected := Ok;
End;

{ ==================================================================== }
{ Commentaire (service CMT)                                            }
{ ==================================================================== }

Procedure UnpackEntry(E : PEntry; Solid : Boolean; Var Ok : Boolean); Forward;

Procedure LoadComment;
Var I : LongInt; E : PEntry; Ok : Boolean;
Begin
  For I := 1 To NEnt Do
  Begin
    E := Ent[I];
    If (E^.Typ = 3) And (E^.UName = 'CMT') And (E^.Fmt = 5) And (ArcCmt = Nil) And (E^.USize < 262144) Then
    Begin
      ArcCmtLen := E^.USize;
      GetMem(ArcCmt, ArcCmtLen + 1);
      UoMode := 3;
      UoMem := ArcCmt;
      UoMemCap := ArcCmtLen;
      UnpackEntry(E, False, Ok);
      If Not Ok Then
      Begin
        FreeMem(ArcCmt, ArcCmtLen + 1);
        ArcCmt := Nil;
        ArcCmtLen := 0;
      End;
    End
    Else If (E^.Typ = 3) And (E^.Fmt = 4) And (E^.UName = 'CMT') And (E^.Method4 = $30) And (ArcCmt = Nil) Then
    Begin
      ArcCmtLen := E^.PSize;
      If ArcCmtLen > 65535 Then ArcCmtLen := 65535;
      GetMem(ArcCmt, ArcCmtLen + 1);
      If ARead(E^.DPos, ArcCmt, ArcCmtLen) <> ArcCmtLen Then ArcCmtLen := 0;
    End;
  End;
End;

{ ouvre l'archive ou s'arrete }
Procedure MustOpen(Const Name : String);
Begin
  If Not OpenArc(Name) Then Fatal(RC_OPEN, 'Impossible d''ouvrir ' + Name);
  If ArcFmt = 0 Then Fatal(RC_FATAL, Name + ' n''est pas une archive RAR');
  LoadComment;
End;

{ ==================================================================== }
{ Liste (l, lt, lta, lb, v, vt, vta, vb)                                }
{ ==================================================================== }

Procedure ListTech(E : PEntry; All : Boolean);
Var S : String; I : LongInt;
  Procedure F(Const L, V : String);
  Begin
    SayLn(PadL(L, 20) + ' : ' + V);
  End;
Begin
  F('Nom', E^.Name);
  If E^.Typ = 3 Then S := 'Service' Else If E^.IsDir Then S := 'R'#130'pertoire'
  Else If E^.Redir > 0 Then S := 'Lien' Else S := 'Fichier';
  F('Type', S);
  If E^.Redir > 0 Then
  Begin
    Case E^.Redir Of
      1 : S := 'lien symbolique Unix';
      2 : S := 'lien symbolique Windows';
      3 : S := 'jonction Windows';
      4 : S := 'lien physique';
      5 : S := 'copie de fichier';
    Else S := IStr(E^.Redir);
    End;
    If E^.RedirName <> Nil Then S := S + ' -> ' + E^.RedirName^;
    F('Cible', S);
  End;
  If Not E^.IsDir Then
  Begin
    F('Taille', IStr(E^.USize));
    F('Taille compress'#130'e', IStr(E^.PSize));
    F('Taux', IStr(Ratio(E^.PSize, E^.USize)) + '%');
  End;
  If E^.HasTime Then F('Modifi'#130, DateStrS(E^.MTime));
  F('Attributs', Trim(AttrStr(E)));
  If E^.HasCrc And Not E^.IsDir Then F('CRC32', Hex8(E^.Crc));
  If E^.HashType = 0 Then
  Begin
    S := '';
    For I := 0 To 31 Do S := S + LoStr(HexB(E^.Hash[I]));
    F('BLAKE2', S);
  End;
  F('Syst'#138'me h'#147'te', HostStr(E));
  If E^.Fmt = 5 Then
  Begin
    S := 'RAR 5.0';
    If (E^.CompInfo And $3F) = 1 Then S := 'RAR 7.0';
    S := S + ' -m' + IStr(Method5(E)) + ' -md=' + DictStr(DictSize5(E));
    If SolidBit(E) Then S := S + ' solide';
  End
  Else
  Begin
    S := 'RAR ' + IStr(E^.CompInfo Div 10) + '.' + IStr(E^.CompInfo Mod 10) + ' -m' + IStr(E^.Method4 - $30);
    If SolidBit(E) Then S := S + ' solide';
  End;
  F('Compression', S);
  If E^.Enc Then F('Chiffrement', 'AES-256, ' + IStr(LongInt(1) Shl (E^.Kdf And 31)) + ' tours');
  If E^.SplitB Or E^.SplitA Then F('Volumes', 'fichier r'#130'parti sur plusieurs volumes');
  SayLn('');
End;

Procedure CmdList(Verbose : Boolean; Mode : Char; All : Boolean);
Var I, N, TU, TP : LongInt; E : PEntry; S, Nm : String;
Begin
  MustOpen(ArcName);
  If Mode <> 'b' Then
  Begin
    ShowComment;
    SayLn('Archive : ' + ArcName);
    SayLn('D'#130'tails : ' + DetailStr);
    SayLn('');
    If Mode = ' ' Then
    Begin
      If Verbose Then
      Begin
        SayLn(' Attributs     Taille    Compr. Taux    Date    Heure  Contr'#147'le  Nom');
        SayLn('----------- ---------  -------- ----- ---------- -----  --------  ----');
      End
      Else
      Begin
        SayLn(' Attributs     Taille     Date    Heure   Nom');
        SayLn('----------- ---------  ---------- -----  ----');
      End;
    End;
  End;
  N := 0; TU := 0; TP := 0;
  For I := 1 To NEnt Do
  Begin
    E := Ent[I];
    If E^.Typ = 3 Then
    Begin
      If All And (Mode = 't') Then ListTech(E, All);
      Continue;
    End;
    If Not EntSelected(E) Then Continue;
    Inc(N);
    If Not E^.IsDir Then
    Begin
      TU := TU + E^.USize;
      TP := TP + E^.PSize;
    End;
    Nm := E^.Name;
    If Mode = 'b' Then
    Begin
      SayLn(Nm);
      Continue;
    End;
    If Mode = 't' Then
    Begin
      ListTech(E, All);
      Continue;
    End;
    S := ' ' + PadR(AttrStr(E), 10);
    If E^.IsDir Then S := S + PadL('0', 10) Else S := S + PadL(IStr(E^.USize), 10);
    If Verbose Then
    Begin
      If E^.IsDir Then S := S + PadL('0', 10) + '   0%'
      Else S := S + PadL(IStr(E^.PSize), 10) + PadL(IStr(Ratio(E^.PSize, E^.USize)) + '%', 5);
      S := S + '  ' + DateStr(E^.MTime) + '  ';
      If E^.HasCrc And Not E^.IsDir Then S := S + Hex8(E^.Crc) Else S := S + '        ';
      S := S + '  ' + Nm;
    End
    Else S := S + '  ' + DateStr(E^.MTime) + '  ' + Nm;
    If E^.Enc Then S := S + ' *';
    SayLn(S);
  End;
  If Mode = ' ' Then
  Begin
    If Verbose Then
    Begin
      SayLn('----------- ---------  -------- ----- ---------- -----  --------  ----');
      SayLn(PadL(IStr(TU), 21) + PadL(IStr(TP), 10) + PadL(IStr(Ratio(TP, TU)) + '%', 5) + PadL(IStr(N), 31));
    End
    Else
    Begin
      SayLn('----------- ---------  ---------- -----  ----');
      SayLn(PadL(IStr(TU), 21) + PadL(IStr(N), 21));
    End;
    SayLn('');
  End;
  If N = 0 Then
  Begin
    If NArgs > 0 Then SetErr(RC_NOFILES);
  End;
  CloseArc;
End;

{ ==================================================================== }
{ Decompression d'une entree vers la destination choisie (UoMode)       }
{ ==================================================================== }

Var
  ChainNeed : LongInt;           { taille totale du groupe solide courant }

Procedure SetupDecrypt(E : PEntry; Var Ok : Boolean);
Var K : LongInt;
Begin
  Ok := True;
  PrEnc := E^.Enc;
  If Not E^.Enc Then Exit;
  If Not GetPassword Then
  Begin
    Err(RC_PASS, 'Mot de passe requis pour ' + E^.Name);
    Ok := False;
    Exit;
  End;
  K := DeriveKey(@E^.Salt, E^.Kdf);
  If ((E^.EncFlags And 1) <> 0) And Not PswCheckOk(K, E^.Chk) Then
  Begin
    Err(RC_PASS, 'Mot de passe incorrect pour ' + E^.Name);
    Ok := False;
    Exit;
  End;
  AesSetKey(PrAes, @KeyCache[K].Key);
  PrAes.Iv := E^.Iv;
End;

{ decompresse E vers UoMode ; Ok : donnees et somme de controle justes }
Procedure UnpackEntry(E : PEntry; Solid : Boolean; Var Ok : Boolean);
Var Buf : PBytes; N, C, K, W, Need : LongInt; H : TB32; Good : Boolean;
Begin
  Ok := False;
  UoLeft := E^.USize;
  UoCount := 0;
  UoCrc := LongInt($FFFFFFFF);
  UoErr := False;
  UoOver := False;
  UoUseB2 := E^.HashType = 0;
  If UoUseB2 Then B2spInit(UoB2);
  PrPos := E^.DPos;
  PrLeft := E^.PSize;
  SetupDecrypt(E, Good);
  If Not Good Then Exit;
  If Not IsCompressed(E) Then
  Begin
    GetMem(Buf, IoSize);
    While (PrLeft > 0) And (UoLeft > 0) Do
    Begin
      N := PackRead(Buf, IoSize);
      If N <= 0 Then Break;
      UnpOut(Buf, N);
    End;
    FreeMem(Buf, IoSize);
  End
  Else
  Begin
    If E^.Fmt <> 5 Then
    Begin
      Err(RC_FATAL, 'M'#130'thode de compression RAR ' + IStr(E^.CompInfo Div 10) + '.' + IStr(E^.CompInfo Mod 10) +
        ' non prise en charge : ' + E^.Name);
      Exit;
    End;
    If (E^.CompInfo And $3F) > 1 Then
    Begin
      Err(RC_FATAL, 'Version de compression inconnue : ' + E^.Name);
      Exit;
    End;
    If Not Solid Then
    Begin
      Need := DictSize5(E);
      If Need > ChainNeed + $10000 Then Need := ChainNeed + $10000;
      If (Need < ChainNeed) And (Need < $800000) Then Need := $800000;
      If Not DSetWindow(Need) Then
      Begin
        Err(RC_MEM, 'Dictionnaire trop grand (' + DictStr(DictSize5(E)) + ') pour ' + E^.Name);
        Exit;
      End;
    End
    Else If DWin = Nil Then
    Begin
      Err(RC_FATAL, 'Archive solide : d'#130'but du groupe absent pour ' + E^.Name);
      Exit;
    End;
    If Not Unpack5(Solid, E^.CompInfo And $3F) Then
    Begin
      Err(RC_CRC, 'Donn'#130'es endommag'#130'es (' + DErrMsg + ') : ' + E^.Name);
      Exit;
    End;
  End;
  If UoErr Then
  Begin
    Err(RC_WRITE, 'Erreur d'''#130'criture : ' + E^.Name);
    Exit;
  End;
  Good := UoCount = E^.USize;
  If E^.HasCrc Then
  Begin
    C := Not UoCrc;
    If E^.Enc And ((E^.EncFlags And 2) <> 0) Then
      C := CrcToMac(C, KeyCache[DeriveKey(@E^.Salt, E^.Kdf)].HashKey);
    If C <> E^.Crc Then Good := False;
  End;
  If UoUseB2 Then
  Begin
    B2spFinal(UoB2, H);
    If E^.Enc And ((E^.EncFlags And 2) <> 0) Then
      HashToMac(H, KeyCache[DeriveKey(@E^.Salt, E^.Kdf)].HashKey);
    For K := 0 To 31 Do If H[K] <> E^.Hash[K] Then Good := False;
  End;
  Ok := Good;
End;

{ ==================================================================== }
{ Extraction, test, affichage, recherche (x, e, t, p, i)                }
{ ==================================================================== }

Var
  OverAll, OverNever, UserQuit : Boolean;

Function AskLine(Const Q : String) : String;
Var S : String;
Begin
  Write(Q);
  ReadLn(S);
  AskLine := Trim(S);
End;

Function FileExists(Const N : String) : Boolean;
Var F : File; A : Word;
Begin
  Assign(F, N);
  GetFAttr(F, A);
  FileExists := DosError = 0;
End;

Function IsDirPath(Const N : String) : Boolean;
Var F : File; A : Word; S : String;
Begin
  S := N;
  While (Length(S) > 1) And IsSep(S[Length(S)]) And (S[Length(S) - 1] <> ':') Do Delete(S, Length(S), 1);
  Assign(F, S);
  GetFAttr(F, A);
  IsDirPath := (DosError = 0) And ((A And Directory) <> 0);
End;

Procedure MkDirs(Const Path : String);
Var I : LongInt; D : String;
Begin
  For I := 1 To Length(Path) Do
    If IsSep(Path[I]) Or (I = Length(Path)) Then
    Begin
      If IsSep(Path[I]) Then D := Copy(Path, 1, I - 1) Else D := Path;
      If (D <> '') And (D[Length(D)] <> ':') And Not IsDirPath(D) Then
      Begin
        MkDir(D);
        If IoResult <> 0 Then ;
      End;
    End;
End;

{ nom de sortie sur, sans unite, sans '..' ni separateur au debut }
Function SafeName(Const N : String) : String;
Var S, C, R : String; I : LongInt;
Begin
  S := LocalSep(N);
  If (Length(S) >= 2) And (S[2] = ':') Then Delete(S, 1, 2);
  R := '';
  C := '';
  For I := 1 To Length(S) + 1 Do
    If (I > Length(S)) Or IsSep(S[I]) Then
    Begin
      If (C <> '') And (C <> '.') And (C <> '..') Then
      Begin
        If R <> '' Then R := R + PSep;
        R := R + C;
      End;
      C := '';
    End
    Else C := C + S[I];
  SafeName := R;
End;

Function ArcBaseNoExt : String;
Var B : String; I : LongInt;
Begin
  B := BaseName(ArcName);
  I := Length(B);
  While (I > 0) And (B[I] <> '.') Do Dec(I);
  If I > 1 Then B := Copy(B, 1, I - 1);
  ArcBaseNoExt := B;
End;

Function OutDir : String;
Var D : String;
Begin
  D := DestPath;
  If OptOp <> '' Then D := OptOp;
  If (D <> '') Then D := AddSep(LocalSep(D));
  If OptAd = 2 Then D := DirName(ArcName) + D;
  If OptAd > 0 Then D := AddSep(D + ArcBaseNoExt);
  OutDir := D;
End;

{ nom libre "nom(1).ext" pour -or }
Function FreeName(Const N : String) : String;
Var B, X, R : String; I, K : LongInt;
Begin
  B := N; X := '';
  I := Length(B);
  While (I > 0) And Not IsSep(B[I]) And (B[I] <> '.') Do Dec(I);
  If (I > 0) And (B[I] = '.') Then
  Begin
    X := Copy(B, I, 255);
    B := Copy(B, 1, I - 1);
  End;
  K := 1;
  Repeat
    R := B + '(' + IStr(K) + ')' + X;
    Inc(K);
  Until Not FileExists(R) Or (K > 9999);
  FreeName := R;
End;

{ que faire d'un fichier existant : 0 ecrire, 1 sauter, 2 renommer (Nm change) }
Function AskOverwrite(Var Nm : String; E : PEntry) : LongInt;
Var S : String; F : File; T : LongInt; Exists : Boolean;
Begin
  AskOverwrite := 0;
  Exists := FileExists(Nm);
  If OptF And Not Exists Then
  Begin
    AskOverwrite := 1;
    Exit;
  End;
  If Not Exists Then Exit;
  If OptF Or OptU Then
  Begin
    Assign(F, Nm);
    FileMode := 0;
    Reset(F, 1);
    FileMode := 2;
    If IoResult = 0 Then
    Begin
      GetFTime(F, T);
      Close(F);
      If DosToUnix(T) + 1 >= E^.MTime Then
      Begin
        AskOverwrite := 1;
        Exit;
      End;
      Exit;
    End;
  End;
  If OptOverSet Then
  Begin
    If OptOver Then Exit;
    AskOverwrite := 1;
    Exit;
  End;
  If OptOr Then
  Begin
    Nm := FreeName(Nm);
    AskOverwrite := 2;
    Exit;
  End;
  If OptY Or OverAll Then Exit;
  If OverNever Or OptInul Then
  Begin
    AskOverwrite := 1;
    Exit;
  End;
  SayLn('');
  SayLn(Nm + ' existe d'#130'j'#133'.');
  While True Do
  Begin
    S := LoStr(AskLine('Remplacer ? [O]ui, [N]on, [T]ous, [J]amais, [R]enommer, [Q]uitter : '));
    If S = '' Then Continue;
    Case S[1] Of
      'o', 'y' : Exit;
      'n' : Begin AskOverwrite := 1; Exit; End;
      't', 'a' : Begin OverAll := True; Exit; End;
      'j' : Begin OverNever := True; AskOverwrite := 1; Exit; End;
      'r' :
        Begin
          S := AskLine('Nouveau nom : ');
          If S <> '' Then
          Begin
            Nm := DirName(Nm) + S;
            AskOverwrite := 2;
            Exit;
          End;
        End;
      'q' : Begin UserQuit := True; AskOverwrite := 1; Exit; End;
    End;
  End;
End;

{ fichiers decoupes en volumes ou trop grands : non pris en charge }
Function EntUsable(E : PEntry) : Boolean;
Begin
  EntUsable := False;
  If E^.SplitA Or E^.SplitB Then
  Begin
    Err(RC_FATAL, 'Fichier r'#130'parti sur plusieurs volumes (non pris en charge) : ' + E^.Name);
    Exit;
  End;
  If E^.Big Then
  Begin
    Err(RC_FATAL, 'Fichier de plus de 2 Go (non pris en charge) : ' + E^.Name);
    Exit;
  End;
  EntUsable := True;
End;

Procedure CmdExtract(Mode : Char);
Var I, J, NSel, NDone, Act, T, NErrBefore : LongInt; E : PEntry; Need, Solid, Ok, InChain : Boolean;
    Nm, R, Verb, Shown : String;
Begin
  MustOpen(ArcName);
  NSel := 0;
  For I := 1 To NEnt Do
  Begin
    E := Ent[I];
    E^.Sel := EntSelected(E);
    If E^.Sel And (Mode = 'e') And E^.IsDir Then E^.Sel := False;
    If E^.Sel And (Mode In ['p', 'i']) And E^.IsDir Then E^.Sel := False;
    If E^.Sel Then Inc(NSel);
  End;
  { groupes solides : decompresser ce qui precede un fichier choisi }
  Need := False;
  For I := NEnt DownTo 1 Do
  Begin
    E := Ent[I];
    E^.Dec := False;
    If (E^.Typ <> 2) Or E^.IsDir Or (E^.Redir > 0) Or Not IsCompressed(E) Then Continue;
    If E^.Sel Then Need := True;
    E^.Dec := E^.Sel Or Need;
    If Not SolidBit(E) Then Need := False;
  End;
  If Mode <> 'p' Then
  Begin
    ShowComment;
    If (Mode <> 'i') And Not OptIdq Then
    Begin
      If Mode = 't' Then SayLn('Test de l''archive ' + ArcName)
      Else SayLn('Extraction de ' + ArcName);
      SayLn('');
    End;
  End;
  If Mode = 't' Then Verb := 'Test' Else Verb := 'Extraction';
  NDone := 0;
  InChain := False;
  For I := 1 To NEnt Do
  Begin
    If UserQuit Then Break;
    E := Ent[I];
    If E^.Typ <> 2 Then Continue;
    If Not (E^.Sel Or E^.Dec) Then Continue;
    { taille du groupe solide (fenetre de decompression) }
    If IsCompressed(E) And Not SolidBit(E) Then
    Begin
      ChainNeed := E^.USize;
      J := I + 1;
      While (J <= NEnt) And Not ((Ent[J]^.Typ = 2) And IsCompressed(Ent[J]) And Not SolidBit(Ent[J])) Do
      Begin
        If (Ent[J]^.Typ = 2) And IsCompressed(Ent[J]) Then ChainNeed := ChainNeed + Ent[J]^.USize;
        Inc(J);
      End;
      InChain := True;
    End;
    Solid := IsCompressed(E) And SolidBit(E);
    If Not ApName(E^.Name, R) Then R := E^.Name;
    If Mode = 'e' Then R := BaseName(R);
    Nm := OutDir + SafeName(R);
    If E^.IsDir Then
    Begin
      If Mode = 'x' Then
      Begin
        SayItem('Cr'#130'ation', Nm);
        MkDirs(Nm);
        SayOk('Cr'#130'ation', Nm, 'OK');
      End
      Else If Mode = 't' Then
      Begin
        SayItem('Test', E^.Name);
        SayOk('Test', E^.Name, 'OK');
      End;
      Inc(NDone);
      Continue;
    End;
    If Not EntUsable(E) Then Continue;
    If Not E^.Sel Then
    Begin
      { necessaire au dictionnaire d'un fichier suivant }
      UoMode := 0;
      UnpackEntry(E, Solid, Ok);
      Continue;
    End;
    If E^.Redir > 0 Then
    Begin
      If (Mode = 'x') Or (Mode = 'e') Then
        Err(RC_WARN, 'Lien non extrait (non pris en charge) : ' + E^.Name);
      Inc(NDone);
      Continue;
    End;
    Act := 0;
    Case Mode Of
      't' : UoMode := 0;
      'p' : UoMode := 2;
      'i' :
        Begin
          UoMode := 4;
          SrchTail := '';
          SrchName := ArcName + ' / ' + E^.Name;
          SrchFound := False;
          SrchCount := 0;
        End;
    Else
      Begin
        Act := AskOverwrite(Nm, E);
        If Act = 1 Then
        Begin
          If E^.Dec Then
          Begin
            UoMode := 0;
            UnpackEntry(E, Solid, Ok);
          End;
          If Not OptInul And Not OptIdq Then
            If Not UserQuit Then SayLn('Fichier saut'#130' : ' + Nm);
          Continue;
        End;
        MkDirs(DirName(Nm));
        Assign(UoFile, Nm);
        Rewrite(UoFile, 1);
        If IoResult <> 0 Then
        Begin
          Err(RC_CREATE, 'Impossible de cr'#130'er ' + Nm);
          If E^.Dec Then
          Begin
            UoMode := 0;
            UnpackEntry(E, Solid, Ok);
          End;
          Continue;
        End;
        UoMode := 1;
      End;
    End;
    If Mode = 't' Then Shown := E^.Name Else Shown := Nm;
    If (Mode = 'x') Or (Mode = 'e') Or (Mode = 't') Then SayItem(Verb, Shown);
    NErrBefore := NErrors;
    UnpackEntry(E, Solid, Ok);
    If UoMode = 1 Then
    Begin
      If E^.HasTime Then SetFTime(UoFile, UnixToDos(E^.MTime));
      Close(UoFile);
      If IoResult <> 0 Then Ok := False;
      If (Not Ok) And Not OptKb Then
      Begin
        Erase(UoFile);
        If IoResult <> 0 Then ;
      End
      Else If Not OptAi And (E^.HostOS = 0) And (E^.Fmt = 5) Or (E^.Fmt = 4) And (E^.HostOS <= 2) Then
      Begin
        T := E^.Attr And $27;
        If OptAc Then T := T And Not $20;
        If T <> $20 Then SetFAttr(UoFile, T);
        If IoResult <> 0 Then ;
      End;
    End;
    If (Mode = 'x') Or (Mode = 'e') Or (Mode = 't') Then
    Begin
      If Ok Then SayOk(Verb, Shown, 'OK')
      Else
      Begin
        SayOk(Verb, Shown, 'ERREUR');
        If NErrors = NErrBefore Then
        Begin
          If E^.Enc Then Err(RC_CRC, 'Erreur de CRC dans le fichier chiffr'#130' ' + E^.Name + ' (mot de passe incorrect ?)')
          Else Err(RC_CRC, 'Erreur de CRC dans ' + E^.Name + ' : le fichier est endommag'#130);
        End;
      End;
    End
    Else If (Mode = 'p') And Not Ok And (NErrors = NErrBefore) Then
      Err(RC_CRC, 'Erreur de CRC dans ' + E^.Name)
    Else If (Mode = 'i') And SrchFound Then
      SayLn('');
    Inc(NDone);
  End;
  CloseArc;
  If Mode = 'p' Then Exit;
  If NSel = 0 Then
  Begin
    If Mode <> 'i' Then SayLn('Aucun fichier '#133' traiter');
    SetErr(RC_NOFILES);
    Exit;
  End;
  If UserQuit Then SetErr(RC_BREAK);
  If Mode = 'i' Then
  Begin
    If Not OptIdd Then SayLn('Termin'#130);
    Exit;
  End;
  If NErrors = 0 Then
  Begin
    If Not OptIdd And Not OptIdq Then SayLn('Tout est correct');
  End
  Else SayLn('Total des erreurs : ' + IStr(NErrors));
End;

{ ==================================================================== }
{ Fichiers a archiver                                                   }
{ ==================================================================== }

Type
  PItem = ^TItem;
  TItem = Record
    Src : String;          { chemin sur le disque }
    AName : String;        { nom dans l'archive (separateur local) }
    Size, Time, Attr : LongInt;
    IsDir, IsTemp, Added, FromStdin : Boolean;
    Cls : LongInt;         { tri solide : 0 compresse, 1 stocke, 2 repertoire }
    Old : PEntry;          { entree reprise d'un groupe solide recompresse }
  End;

Var
  NItems : LongInt;
  Items : Array[1..MaxEnt] Of PItem;
  ArcFull : String;        { chemin complet de l'archive (ne pas s'archiver) }
  NewCmt : PBytes;
  NewCmtLen : LongInt;
  NewCmtSet, SetLock : Boolean;
  SfxModule : String;
  TmpCounter : LongInt;
  WSolidMode : Boolean;    { groupe solide : pas de repli vers le stockage }

Function AddItem(Const Src, AName : String; Size, DT, Attr : LongInt; IsDir : Boolean) : PItem;
Var I : LongInt; P : PItem;
Begin
  AddItem := Nil;
  For I := 1 To NItems Do
    If SameName(Items[I]^.AName, AName) Then Exit;
  If NItems >= MaxEnt Then
  Begin
    Err(RC_FATAL, 'Trop de fichiers');
    Exit;
  End;
  GetMem(P, SizeOf(TItem));
  FillChar(P^, SizeOf(TItem), 0);
  P^.Src := Src;
  P^.AName := AName;
  P^.Size := Size;
  P^.Time := DT;
  P^.Attr := Attr;
  P^.IsDir := IsDir;
  Inc(NItems);
  Items[NItems] := P;
  AddItem := P;
End;

Procedure FreeItems;
Var I : LongInt;
Begin
  For I := 1 To NItems Do
  Begin
    If Items[I]^.IsTemp Then
    Begin
      Assign(SrFile, Items[I]^.Src);
      Erase(SrFile);
      If IoResult <> 0 Then ;
    End;
    FreeMem(Items[I], SizeOf(TItem));
  End;
  NItems := 0;
End;

{ chemin sans unite, sans separateur au debut ni . et .. }
Function StripPath(Const S : String) : String;
Begin
  StripPath := SafeName(S);
End;

{ nom dans l'archive d'un fichier trouve : Rel = chemin relatif au
  repertoire du masque, Dir = repertoire du masque tel que tape }
Function StoredName(Const Dir, Rel : String) : String;
Var S, P : String;
Begin
  Case OptEp Of
    1 : S := BaseName(Rel);
    2 : S := Rel;
    3 : S := StripPath(FExpand(Dir)) + PSep + Rel;
    4 :
      Begin
        S := FExpand(Dir);
        If (Length(S) >= 2) And (S[2] = ':') Then S := S[1] + '_' + PSep + StripPath(S) + PSep + Rel
        Else S := StripPath(S) + PSep + Rel;
      End;
  Else
    S := StripPath(Dir) + PSep + Rel;
  End;
  S := StripPath(S);
  If OptEp4 <> '' Then
  Begin
    P := StripPath(OptEp4);
    If (Length(S) > Length(P)) And SameName(Copy(S, 1, Length(P)), P) And IsSep(S[Length(P) + 1]) Then
      S := Copy(S, Length(P) + 2, 255);
  End;
  If OptAp <> '' Then
  Begin
    P := StripPath(OptAp);
    If P <> '' Then S := P + PSep + S;
  End;
  If OptCl Then S := LoStr(S);
  If OptCu Then S := UpStr(S);
  StoredName := S;
End;

Function AttrOk(A : LongInt) : Boolean;
Begin
  AttrOk := True;
  If (OptExclAttr <> 0) And ((A And OptExclAttr) <> 0) Then AttrOk := False;
  If (OptInclAttr <> 0) And ((A And OptInclAttr) = 0) Then AttrOk := False;
End;

Procedure ConsiderFile(Const Path, Dir, Rel : String; Var SR : SearchRec);
Var U : LongInt;
Begin
  If Excluded(Path) Or Excluded(Rel) Then Exit;
  If SameName(FExpand(Path), ArcFull) Then Exit;
  If Not AttrOk(SR.Attr) Then Exit;
  If OptAo And ((SR.Attr And Archive) = 0) Then Exit;
  If (OptSl > 0) And (SR.Size >= OptSl) Then Exit;
  If (OptSm > 0) And (SR.Size <= OptSm) Then Exit;
  U := DosToUnix(SR.Time);
  If (OptTa <> 0) And (U < OptTa) Then Exit;
  If (OptTb <> 0) And (U >= OptTb) Then Exit;
  AddItem(Path, StoredName(Dir, Rel), SR.Size, U, SR.Attr, False);
End;

Function AllMask : String;
Begin
  {$IFDEF OS2PC}
  AllMask := '*.*';
  {$ELSE}
  AllMask := '*';
  {$ENDIF}
End;

{ parcours d'un repertoire : DiskDir (avec separateur), Rel (relatif au
  repertoire du masque, avec separateur), Pat motif, All : tout prendre }
Type
  PDirEnt = ^TDirEnt;
  TDirEnt = Record
    Nxt : PDirEnt;
    SR : SearchRec;
  End;

{ parcours d'un repertoire : DiskDir (avec separateur), Rel (relatif au
  repertoire du masque, avec separateur), Pat motif, All : tout prendre.
  Les entrees sont lues d'abord en entier : sous OS2PC, FindFirst ne
  garde qu'une recherche a la fois (pas de recherches imbriquees). }
Procedure Walk(Const DiskDir, Dir, Rel, Pat : String; All : Boolean);
Var SR : SearchRec; N, P, R : String; Take, Deep : Boolean; First, Last, Q : PDirEnt;
Begin
  First := Nil; Last := Nil;
  FindFirst(DiskDir + AllMask, AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) Then
    Begin
      New(Q);
      Q^.Nxt := Nil;
      Q^.SR := SR;
      If Last = Nil Then First := Q Else Last^.Nxt := Q;
      Last := Q;
    End;
    FindNext(SR);
  End;
  FindClose(SR);
  Deep := OptR Or All Or Not HasWild(Pat) Or (Pat = '*') Or (Pat = '*.*');
  While First <> Nil Do
  Begin
    Q := First;
    N := Q^.SR.Name;
    P := DiskDir + N;
    R := Rel + N;
    If (Q^.SR.Attr And Directory) <> 0 Then
    Begin
      Take := All Or WildMatch(Pat, N);
      If Not (Excluded(P + PSep) Or Excluded(R + PSep) Or Excluded(P)) Then
      Begin
        If Take And Deep And (All Or OptR) And AttrOk(Q^.SR.Attr) Then
        Begin
          If Not OptEd Then
            AddItem(P, StoredName(Dir, R), 0, DosToUnix(Q^.SR.Time), Q^.SR.Attr, True);
          Walk(P + PSep, Dir, R + PSep, '*', True);
        End
        Else If OptR Then
          Walk(P + PSep, Dir, R + PSep, Pat, False);
      End;
    End
    Else If All Or WildMatch(Pat, N) Then
      ConsiderFile(P, Dir, R, Q^.SR);
    First := Q^.Nxt;
    Dispose(Q);
  End;
End;

Procedure CollectMask(Const M0 : String);
Var M, D, B : String; SR : SearchRec; IsD : Boolean;
Begin
  M := LocalSep(M0);
  If (M <> '') And IsSep(M[Length(M)]) And (Length(M) > 1) Then Delete(M, Length(M), 1);
  If Not HasWild(M) Then
  Begin
    IsD := IsDirPath(M);
    If IsD Then
    Begin
      D := DirName(M);
      B := BaseName(M);
      If OptEp = 1 Then
      Begin
        { -ep : contenu sans chemin }
        Walk(AddSep(M), D, B + PSep, '*', True);
        Exit;
      End;
      FindFirst(M, AnyFile, SR);
      If DosError = 0 Then
      Begin
        If Not OptEd And Not Excluded(M) Then
          AddItem(M, StoredName(D, B), 0, DosToUnix(SR.Time), SR.Attr, True);
      End
      Else If Not OptEd Then AddItem(M, StoredName(D, B), 0, NowUnix, Directory, True);
      FindClose(SR);
      If Not Excluded(M + PSep) Then Walk(AddSep(M), D, B + PSep, '*', True);
      Exit;
    End;
    D := DirName(M);
    B := BaseName(M);
    If OptR And Not OptR0 Then
    Begin
      Walk(D, D, '', B, False);
      Exit;
    End;
    FindFirst(M, AnyFile And Not Directory And Not VolumeID, SR);
    { nom tel qu'il est sur le disque (majuscules et minuscules) }
    If DosError = 0 Then ConsiderFile(D + SR.Name, D, SR.Name, SR);
    FindClose(SR);
    Exit;
  End;
  D := DirName(M);
  B := BaseName(M);
  If (Length(B) >= 3) And (Copy(B, Length(B) - 2, 3) = '*.*') Then B := Copy(B, 1, Length(B) - 2);
  Walk(D, D, '', B, False);
End;

Procedure SortItems;
Var I, J : LongInt; P : PItem; K1, K2 : String;
  Function Key(It : PItem) : String;
  Begin
    { repertoires a la fin (comme RAR) : un en-tete de repertoire au
      milieu d'un groupe solide gene certains lecteurs }
    If It^.IsDir Then Key := #255 + UpStr(It^.AName)
    Else Key := Chr(It^.Cls) + UpStr(FileExt(It^.AName)) + #0 + UpStr(It^.AName);
  End;
Begin
  For I := 2 To NItems Do
  Begin
    P := Items[I];
    K1 := Key(P);
    J := I - 1;
    While J >= 1 Do
    Begin
      K2 := Key(Items[J]);
      If K2 <= K1 Then Break;
      Items[J + 1] := Items[J];
      Dec(J);
    End;
    Items[J + 1] := P;
  End;
End;

Function TempName(Const Dir : String) : String;
Var S, D : String;
Begin
  D := Dir;
  If OptW <> '' Then D := AddSep(LocalSep(OptW));
  Repeat
    Inc(TmpCounter);
    S := D + 'RAR' + IStr((NowUnix Mod 9000) + TmpCounter) + '.TMP';
  Until Not FileExists(S);
  TempName := S;
End;

{ ==================================================================== }
{ Ecriture d'un fichier dans l'archive                                  }
{ ==================================================================== }

Function WinFor(Size : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := $20000;
  While (W < OptDict) And (W < Size + EMaxLen + 64) Do W := W * 2;
  WinFor := W;
End;

Function MsMatch(Const Name : String) : Boolean;
Var L, X, T : String; I : LongInt;
Begin
  MsMatch := False;
  If OptMs = '' Then Exit;
  X := UpStr(FileExt(Name));
  L := UpStr(OptMs) + ';';
  T := '';
  For I := 1 To Length(L) Do
    If L[I] = ';' Then
    Begin
      If (Length(T) > 2) And (Copy(T, 1, 2) = '*.') Then Delete(T, 1, 2);
      If (T <> '') And (T = X) Then
      Begin
        MsMatch := True;
        Exit;
      End;
      If (T <> '') And HasWild(T) And WildMatch(T, UpStr(BaseName(Name))) Then
      Begin
        MsMatch := True;
        Exit;
      End;
      T := '';
    End
    Else T := T + L[I];
End;

{ code x86 : le filtre E8E9 ameliore la compression }
Function IsX86Name(Const N : String) : Boolean;
Var X : String;
Begin
  X := UpStr(FileExt(N));
  IsX86Name := (X = 'EXE') Or (X = 'DLL') Or (X = 'SYS') Or (X = 'COM') Or (X = 'OCX') Or
    (X = 'DRV') Or (X = 'IFS') Or (X = 'SCR') Or (X = 'CPL') Or (X = 'ADD') Or (X = 'FLT') Or
    (X = 'SO') Or (X = 'O') Or (X = 'OBJ') Or (X = 'LIB') Or (X = 'EFI');
End;

{ ecrit It dans l'archive ; Method 0..5 ; Solid : suite du groupe ; W fenetre }
Function WriteItem(It : PItem; Method : LongInt; Solid : Boolean; W : LongInt) : Boolean;
Var E : PEntry; HdrPos, HdrLen, N, DN : LongInt; HdrIv : TB16; Buf : PBytes; Retry : Boolean;
Begin
  WriteItem := False;
  E := NewEntry;
  E^.Typ := 2;
  If It^.Old <> Nil Then
  Begin
    E^.Name := It^.Old^.Name;
    E^.UName := It^.Old^.UName;
    E^.HostOS := It^.Old^.HostOS;
    E^.Attr := It^.Old^.Attr;
    E^.MTime := It^.Old^.MTime;
    E^.HasTime := It^.Old^.HasTime;
  End
  Else
  Begin
    E^.Name := It^.AName;
    E^.UName := ToUtf8(It^.AName);
    E^.HostOS := 0;
    E^.Attr := It^.Attr And $FFFF;
    If OptAi Then E^.Attr := $20;
    E^.MTime := It^.Time;
    E^.HasTime := True;
  End;
  E^.IsDir := It^.IsDir;
  If E^.IsDir Then
  Begin
    E^.Attr := E^.Attr Or $10;
    E^.CompInfo := 0;
    If Solid Then E^.CompInfo := $40;
    BuildExtra(E);
    BodyFile(E, False);
    WriteHdr;
    FreeEntry(E);
    WriteItem := True;
    Exit;
  End;
  { ouverture de la source }
  If It^.FromStdin Then SrMode := 2
  Else
  Begin
    SrMode := 1;
    Assign(SrFile, It^.Src);
    FileMode := 0;
    Reset(SrFile, 1);
    FileMode := 2;
    If IoResult <> 0 Then
    Begin
      Err(RC_OPEN, 'Impossible d''ouvrir ' + It^.Src);
      FreeEntry(E);
      Exit;
    End;
  End;
  Repeat
    Retry := False;
    If OptHash = 1 Then E^.HashType := 0 Else E^.HasCrc := True;
    If OptPswSet Then
    Begin
      E^.Enc := True;
      E^.Kdf := WKdf;
      E^.Salt := WSalt;
      RandFill(@E^.Iv, 16);
    End;
    DN := 0;
    While (LongInt($20000) Shl DN) < W Do Inc(DN);
    E^.CompInfo := (Method Shl 7) Or (DN Shl 10);
    If Solid Then E^.CompInfo := E^.CompInfo Or $40;
    E^.USize := It^.Size;
    E^.PSize := 0;
    BuildExtra(E);
    HdrPos := OTell;
    BodyFile(E, True);
    MakeHdr(HdrIv, True);
    HdrLen := HOutLen;
    OWrite(HOut, HOutLen);
    PkCount := 0;
    PkPendN := 0;
    PkEnc := E^.Enc;
    If PkEnc Then
    Begin
      AesSetKey(PkAes, @KeyCache[WKey].Key);
      PkAes.Iv := E^.Iv;
    End;
    SrCrc := LongInt($FFFFFFFF);
    SrCount := 0;
    SrErr := False;
    SrUseB2 := E^.HashType = 0;
    If SrUseB2 Then B2spInit(SrB2);
    If Method = 0 Then
    Begin
      GetMem(Buf, IoSize);
      Repeat
        N := SrcRead(Buf, IoSize);
        If N > 0 Then PackOut(Buf, N);
      Until N <= 0;
      FreeMem(Buf, IoSize);
    End
    Else
    Begin
      EFlt := IsX86Name(E^.Name) And Not OptNoFilt;
      EncFile;
    End;
    PackEnd;
    E^.USize := SrCount;
    E^.PSize := PkCount;
    E^.Crc := Not SrCrc;
    If SrUseB2 Then B2spFinal(SrB2, E^.Hash);
    If (Method > 0) And Not Solid And Not WSolidMode And (SrMode = 1) And (PkCount >= SrCount) Then
    Begin
      { incompressible : stocke }
      OTrunc(HdrPos);
      Seek(SrFile, 0);
      If IoResult <> 0 Then ;
      Method := 0;
      Retry := True;
      E^.HasCrc := False;
      E^.HashType := -1;
    End;
  Until Not Retry;
  BuildExtra(E);
  BodyFile(E, True);
  MakeHdr(HdrIv, False);
  If HOutLen <> HdrLen Then Fatal(RC_FATAL, 'Erreur interne (en-t'#136'te)');
  OPatch(HdrPos, HOut, HOutLen);
  If SrMode = 1 Then
  Begin
    Close(SrFile);
    If IoResult <> 0 Then ;
  End;
  If SrErr Then Err(RC_READ, 'Erreur de lecture : ' + It^.Src)
  Else WriteItem := True;
  FreeEntry(E);
End;

{ ==================================================================== }
{ Ecriture au format RAR 4.x (-ma4, fichiers stockes)                   }
{ ==================================================================== }

Procedure Hdr4Out(Typ, Flags : LongInt; Body : PBytes; BN : LongInt; Var Pos : LongInt);
Var H : Array[0..1023] Of Byte; I, Size, C : LongInt;
Begin
  Size := 7 + BN;
  H[2] := Typ;
  H[3] := Flags And 255; H[4] := (Flags Shr 8) And 255;
  H[5] := Size And 255; H[6] := (Size Shr 8) And 255;
  For I := 0 To BN - 1 Do H[7 + I] := Body^[I];
  C := Crc32(@H[2], Size - 2);
  H[0] := C And 255; H[1] := (C Shr 8) And 255;
  Pos := OTell;
  OWrite(@H, Size);
End;

Procedure WriteSig4;
Var S : Array[0..6] Of Byte; B : Array[0..5] Of Byte; P, I : LongInt;
Begin
  S[0] := $52; S[1] := $61; S[2] := $72; S[3] := $21; S[4] := $1A; S[5] := $07; S[6] := 0;
  OWrite(@S, 7);
  For I := 0 To 5 Do B[I] := 0;
  I := 0;
  If SetLock Then I := I Or 4;
  Hdr4Out($73, I, @B, 6, P);
End;

Procedure WriteEnd4;
Var P : LongInt; B : Array[0..0] Of Byte;
Begin
  Hdr4Out($7B, $4000, @B, 0, P);
End;

Procedure Body4(E : PEntry; Var B : Array Of Byte; Var BN : LongInt; Var Flags : LongInt);
Var I, L, DT : LongInt; S : String;
Begin
  S := E^.UName;
  For I := 1 To Length(S) Do If S[I] = '/' Then S[I] := '\';
  L := Length(S);
  Put4(@B, 0, E^.PSize);
  Put4(@B, 4, E^.USize);
  B[8] := 2;
  Put4(@B, 9, E^.Crc);
  DT := UnixToDos(E^.MTime);
  Put4(@B, 13, DT);
  B[17] := 20;
  B[18] := $30;
  B[19] := L And 255; B[20] := (L Shr 8) And 255;
  Put4(@B, 21, E^.Attr);
  For I := 1 To L Do B[24 + I] := Ord(S[I]);
  BN := 25 + L;
  Flags := $8000;
  If E^.IsDir Then Flags := Flags Or $E0;
End;

Function WriteItem4(It : PItem) : Boolean;
Var E : PEntry; B : Array[0..511] Of Byte; BN, Fl, HP, N : LongInt; Buf : PBytes; H : Array[0..1023] Of Byte;
    I, C : LongInt;
Begin
  WriteItem4 := False;
  E := NewEntry;
  E^.Name := It^.AName;
  {$IFDEF OS2PC}
  E^.UName := It^.AName;
  {$ELSE}
  E^.UName := ToUtf8(It^.AName);
  {$ENDIF}
  E^.Attr := It^.Attr And $FF;
  E^.MTime := It^.Time;
  E^.IsDir := It^.IsDir;
  E^.USize := It^.Size;
  E^.PSize := It^.Size;
  If It^.IsDir Then
  Begin
    E^.USize := 0; E^.PSize := 0;
    Body4(E, B, BN, Fl);
    Hdr4Out($74, Fl, @B, BN, HP);
    FreeEntry(E);
    WriteItem4 := True;
    Exit;
  End;
  SrMode := 1;
  Assign(SrFile, It^.Src);
  FileMode := 0;
  Reset(SrFile, 1);
  FileMode := 2;
  If IoResult <> 0 Then
  Begin
    Err(RC_OPEN, 'Impossible d''ouvrir ' + It^.Src);
    FreeEntry(E);
    Exit;
  End;
  Body4(E, B, BN, Fl);
  Hdr4Out($74, Fl, @B, BN, HP);
  SrCrc := LongInt($FFFFFFFF); SrCount := 0; SrErr := False; SrUseB2 := False;
  GetMem(Buf, IoSize);
  Repeat
    N := SrcRead(Buf, IoSize);
    If N > 0 Then OWrite(Buf, N);
  Until N <= 0;
  FreeMem(Buf, IoSize);
  Close(SrFile);
  If IoResult <> 0 Then ;
  E^.USize := SrCount; E^.PSize := SrCount; E^.Crc := Not SrCrc;
  Body4(E, B, BN, Fl);
  { en-tete reecrit avec tailles et CRC }
  H[2] := $74; H[3] := Fl And 255; H[4] := (Fl Shr 8) And 255;
  H[5] := (7 + BN) And 255; H[6] := ((7 + BN) Shr 8) And 255;
  For I := 0 To BN - 1 Do H[7 + I] := B[I];
  C := Crc32(@H[2], 5 + BN);
  H[0] := C And 255; H[1] := (C Shr 8) And 255;
  OPatch(HP, @H, 7 + BN);
  FreeEntry(E);
  WriteItem4 := Not SrErr;
End;

{ ==================================================================== }
{ Reconstruction de l'archive (a, u, f, m, d, rn, c, k, ch, s)          }
{ ==================================================================== }

Function CopyRaw(Pos, N : LongInt) : Boolean;
Var Buf : PBytes; K, G : LongInt;
Begin
  CopyRaw := True;
  If N <= 0 Then Exit;
  GetMem(Buf, IoSize);
  While N > 0 Do
  Begin
    K := N;
    If K > IoSize Then K := IoSize;
    G := ARead(Pos, Buf, K);
    If G <> K Then
    Begin
      CopyRaw := False;
      Break;
    End;
    OWrite(Buf, K);
    Pos := Pos + K;
    N := N - K;
  End;
  FreeMem(Buf, IoSize);
End;

Function CopyModuleFile(Const Name : String) : Boolean;
Var F : File; Buf : PBytes; N, W, Lim : LongInt;
Begin
  CopyModuleFile := False;
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IoResult <> 0 Then Exit;
  GetMem(Buf, IoSize);
  Lim := FileSize(F);
  Repeat
    BlockRead(F, Buf^, IoSize, N);
    If IoResult <> 0 Then N := 0;
    If N > 0 Then OWrite(Buf, N);
  Until N <= 0;
  FreeMem(Buf, IoSize);
  Close(F);
  CopyModuleFile := True;
End;

Function TestArchiveQuiet(Const Name : String) : Boolean; Forward;

{ decompresse les fichiers gardes d'un groupe solide a refaire dans des
  fichiers temporaires (ils deviennent de nouveaux elements) }
Procedure RepackGroups(Var Repack : Array Of Boolean);
Var I, J, K : LongInt; E : PEntry; Drop, Ok : Boolean; T : String; It : PItem;
Begin
  I := 1;
  While I <= NEnt Do
  Begin
    E := Ent[I];
    If (E^.Typ = 2) And (E^.Fmt = 5) And Not E^.IsDir And IsCompressed(E) And Not SolidBit(E) Then
    Begin
      { groupe I..J-1 }
      J := I + 1;
      Drop := E^.Drop;
      While (J <= NEnt) And Not ((Ent[J]^.Typ = 2) And Not Ent[J]^.IsDir And IsCompressed(Ent[J]) And Not SolidBit(Ent[J])) Do
      Begin
        If (Ent[J]^.Typ = 2) And IsCompressed(Ent[J]) And SolidBit(Ent[J]) And Ent[J]^.Drop Then Drop := True;
        Inc(J);
      End;
      { un fichier supprime suivi d'un fichier garde du groupe }
      If Drop Then
      Begin
        ChainNeed := 0;
        For K := I To J - 1 Do
          If (Ent[K]^.Typ = 2) And IsCompressed(Ent[K]) Then ChainNeed := ChainNeed + Ent[K]^.USize;
        For K := I To J - 1 Do
        Begin
          E := Ent[K];
          If (E^.Typ <> 2) Or E^.IsDir Or Not IsCompressed(E) Then Continue;
          If E^.Drop Then
          Begin
            UoMode := 0;
            UnpackEntry(E, K > I, Ok);
          End
          Else
          Begin
            T := TempName(DirName(ArcName));
            Assign(UoFile, T);
            Rewrite(UoFile, 1);
            If IoResult <> 0 Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + T);
            UoMode := 1;
            UnpackEntry(E, K > I, Ok);
            Close(UoFile);
            If IoResult <> 0 Then Ok := False;
            If Not Ok Then
            Begin
              Erase(UoFile);
              If IoResult <> 0 Then ;
              Fatal(RC_CRC, 'Impossible de recompresser ' + E^.Name);
            End;
            It := AddItem(T, E^.Name, E^.USize, E^.MTime, E^.Attr, False);
            If It <> Nil Then
            Begin
              It^.IsTemp := True;
              It^.Old := E;
            End;
            Repack[K] := True;
          End;
        End;
      End;
      I := J;
    End
    Else Inc(I);
  End;
End;

{ ecrit la nouvelle archive : entrees gardees, puis les nouveaux elements }
Function Rebuild(Exists : Boolean; Const Verb : String) : Boolean;
Var Target, S : String; I, Method, W, Lvl, Cnt, Grp, P, K : LongInt; E : PEntry;
    Repack : Array[0..MaxEnt] Of Boolean; Solid, InGroup, Ok, DropSvc, Fmt4, ReSer : Boolean;
    LastExt : String; It : PItem; F : File; LatestT : LongInt;
Begin
  Rebuild := False;
  For I := 0 To MaxEnt Do Repack[I] := False;
  Fmt4 := (OptMa = 4) And Not Exists Or Exists And (ArcFmt = 4);
  If Fmt4 And OptPswSet Then Fatal(RC_USER, 'Chiffrement des archives RAR 4.x non pris en charge');
  If Fmt4 And (OptMethod > 0) And (NItems > 0) Then
    Info('Attention : format RAR 4.x : les fichiers sont stock'#130's (sans compression)');
  If Exists And (ArcFmt = 5) Then RepackGroups(Repack);
  If Exists Then Target := TempName(DirName(ArcName)) Else Target := ArcName;
  If Not OCreate(Target) Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + Target);
  If SfxModule <> '' Then
  Begin
    If Not CopyModuleFile(SfxModule) Then
    Begin
      OClose;
      Erase(OutF);
      Fatal(RC_OPEN, 'Module auto-extractible introuvable : ' + SfxModule);
    End;
  End
  Else If Exists And (ArcSfx > 0) And (Cmd <> 's-') Then
    CopyRaw(0, ArcSfx);
  Solid := OptSolid Or (Exists And ArcSolidF And Not OptRMinus);
  If OptSolidN < 0 Then Solid := False;
  WSolidMode := Solid;
  If Fmt4 Then WriteSig4
  Else
  Begin
    WriteSignature;
    If WHdrEnc Then WriteEncHeader;
    WriteMainHeader(Solid Or (Exists And ArcSolidF), SetLock);
    If NewCmtSet Then WriteComment(NewCmt, NewCmtLen)
    Else If Exists And (ArcCmt <> Nil) Then WriteComment(ArcCmt, ArcCmtLen);
  End;
  LatestT := 0;
  { entrees gardees }
  DropSvc := False;
  If Exists Then
    For I := 1 To NEnt Do
    Begin
      E := Ent[I];
      If E^.Typ = 2 Then DropSvc := E^.Drop Or Repack[I];
      If E^.Typ = 3 Then
      Begin
        If (E^.UName = 'CMT') Or (E^.UName = 'QO') Or (E^.UName = 'RR') Or DropSvc Then Continue;
      End;
      If E^.Drop Or Repack[I] Then Continue;
      If E^.Fmt = 4 Then
      Begin
        If E^.Ren Then
        Begin
          { en-tete RAR 4 refait (nom change) }
          S := E^.UName;
          WN := 0;
          Move(HB^, HB^, 0);
          If ARead(E^.HPos, HB, E^.HLen) <> E^.HLen Then Continue;
          K := 32;
          If (E^.HFlags And $100) <> 0 Then K := 40;
          For P := 0 To K - 1 Do WB^[P] := HB^[P];
          WB^[26] := Length(S) And 255; WB^[27] := (Length(S) Shr 8) And 255;
          For P := 1 To Length(S) Do
            If S[P] = '/' Then WB^[K + P - 1] := Ord('\') Else WB^[K + P - 1] := Ord(S[P]);
          P := K + Length(S);
          WB^[3] := (E^.HFlags And Not $200) And 255; WB^[4] := ((E^.HFlags And Not $200) Shr 8) And 255;
          WB^[5] := P And 255; WB^[6] := (P Shr 8) And 255;
          Put4(WB, 0, 0);
          K := Crc32(@WB^[2], P - 2);
          WB^[0] := K And 255; WB^[1] := (K Shr 8) And 255;
          OWrite(WB, P);
        End
        Else CopyRaw(E^.HPos, E^.HLen);
        CopyRaw(E^.DPos, E^.PSize);
        Continue;
      End;
      ReSer := E^.Ren Or (WHdrEnc <> ArcHdrEnc);
      If ReSer Then
      Begin
        BodyFile(E, False);
        WriteHdr;
      End
      Else CopyRaw(E^.HPos, E^.HLen);
      If Not CopyRaw(E^.DPos, E^.PSize) Then Err(RC_READ, 'Erreur de lecture dans ' + ArcName);
      If (E^.Typ = 2) And (E^.MTime > LatestT) Then LatestT := E^.MTime;
    End;
  { nouveaux elements }
  For I := 1 To NItems Do
  Begin
    It := Items[I];
    If It^.IsDir Then It^.Cls := 2
    Else If (OptMethod = 0) Or MsMatch(It^.AName) Then It^.Cls := 1
    Else It^.Cls := 0;
  End;
  If Solid And Not OptDs Then SortItems;
  InGroup := False;
  Cnt := 0;
  LastExt := #1;
  Lvl := OptMethod;
  For I := 1 To NItems Do
  Begin
    It := Items[I];
    If It^.Old <> Nil Then S := It^.Old^.Name Else S := It^.AName;
    SayItem(Verb, S);
    If Fmt4 Then Ok := WriteItem4(It)
    Else
    Begin
      Method := Lvl;
      If (It^.Size = 0) And Not Solid Then Method := 0;
      If (Method > 0) And MsMatch(It^.AName) Then Method := 0;
      If It^.IsDir Then
      Begin
        If InGroup Then Ok := WriteItem(It, 0, True, EWin)
        Else Ok := WriteItem(It, 0, False, $20000);
      End
      Else If Solid And (Method = 0) And InGroup Then
        Ok := WriteItem(It, 0, True, EWin)
      Else If Solid And (Method > 0) Then
      Begin
        If InGroup And (OptSolidN > 0) And (Cnt >= OptSolidN) Then InGroup := False;
        If InGroup And OptSolidE And (UpStr(FileExt(It^.AName)) <> LastExt) Then InGroup := False;
        If Not InGroup Then
        Begin
          { fenetre du groupe : taille des fichiers qui restent }
          W := 0;
          For K := I To NItems Do
            If Not Items[K]^.IsDir Then W := W + Items[K]^.Size;
          If W < 0 Then W := MaxLongInt Div 2;
          W := WinFor(W);
          EncInit(W, Method);
          Cnt := 0;
        End;
        Ok := WriteItem(It, Method, InGroup, EWin);
        InGroup := True;
        Inc(Cnt);
        LastExt := UpStr(FileExt(It^.AName));
      End
      Else
      Begin
        If Method > 0 Then
        Begin
          W := WinFor(It^.Size);
          EncInit(W, Method);
        End
        Else W := WinFor(It^.Size);
        Ok := WriteItem(It, Method, False, W);
      End;
    End;
    It^.Added := Ok;
    If It^.Time > LatestT Then LatestT := It^.Time;
    If Ok Then SayOk(Verb, S, 'OK') Else SayOk(Verb, S, 'ERREUR');
    If OErr Then Break;
  End;
  If Fmt4 Then WriteEnd4 Else WriteEndHeader;
  OClose;
  If OErr Then
  Begin
    Erase(OutF);
    If IoResult <> 0 Then ;
    Fatal(RC_WRITE, 'Erreur d'''#130'criture : ' + Target);
  End;
  CloseArc;
  { -t : test de la nouvelle archive }
  If OptT Then
  Begin
    If Not TestArchiveQuiet(Target) Then
    Begin
      If Exists Then
      Begin
        Assign(F, Target);
        Erase(F);
        If IoResult <> 0 Then ;
      End;
      Fatal(RC_CRC, 'Le test de l''archive a '#130'chou'#130' : ' + ArcName + ' n''est pas modifi'#130'e');
    End;
    Info('Test de l''archive : OK');
  End;
  If Exists Then
  Begin
    Assign(F, ArcName);
    Erase(F);
    If IoResult <> 0 Then
    Begin
      Assign(F, Target);
      Erase(F);
      If IoResult <> 0 Then ;
      Fatal(RC_CREATE, 'Impossible de remplacer ' + ArcName);
    End;
    Assign(F, Target);
    Rename(F, ArcName);
    If IoResult <> 0 Then Fatal(RC_CREATE, 'Impossible de renommer ' + Target + ' en ' + ArcName);
  End;
  { heure de l'archive }
  If (OptTl And (LatestT > 0)) Or (OptTk And (ArcTime <> 0)) Then
  Begin
    Assign(F, ArcName);
    Reset(F, 1);
    If IoResult = 0 Then
    Begin
      If OptTl Then SetFTime(F, UnixToDos(LatestT)) Else SetFTime(F, ArcTime);
      Close(F);
    End;
    If IoResult <> 0 Then ;
  End;
  Rebuild := True;
End;

{ test silencieux de toutes les entrees (option -t) }
Function TestArchiveQuiet(Const Name : String) : Boolean;
Var I, J : LongInt; E : PEntry; Ok, All : Boolean; Save : String;
Begin
  TestArchiveQuiet := False;
  Save := ArcName;
  ArcName := Name;
  If Not OpenArc(Name) Then
  Begin
    ArcName := Save;
    Exit;
  End;
  All := ArcFmt <> 0;
  For I := 1 To NEnt Do
  Begin
    E := Ent[I];
    If (E^.Typ <> 2) Or E^.IsDir Or (E^.Redir > 0) Then Continue;
    If IsCompressed(E) And Not SolidBit(E) Then
    Begin
      ChainNeed := E^.USize;
      J := I + 1;
      While (J <= NEnt) And Not ((Ent[J]^.Typ = 2) And IsCompressed(Ent[J]) And Not SolidBit(Ent[J])) Do
      Begin
        If (Ent[J]^.Typ = 2) And IsCompressed(Ent[J]) Then ChainNeed := ChainNeed + Ent[J]^.USize;
        Inc(J);
      End;
    End;
    UoMode := 0;
    UnpackEntry(E, IsCompressed(E) And SolidBit(E), Ok);
    If Not Ok Then All := False;
  End;
  CloseArc;
  ArcName := Save;
  TestArchiveQuiet := All;
End;

{ supprime les fichiers archives (m, mf, -df) }
Procedure DeleteSources(Dirs : Boolean);
Var I, J, N, W : LongInt; F : File; Buf : PBytes;
Begin
  For I := NItems DownTo 1 Do
    If Items[I]^.Added And Not Items[I]^.IsTemp And Not Items[I]^.FromStdin Then
    Begin
      If Items[I]^.IsDir Then
      Begin
        If Dirs Then
        Begin
          RmDir(Items[I]^.Src);
          If IoResult <> 0 Then ;
        End;
      End
      Else
      Begin
        Assign(F, Items[I]^.Src);
        SetFAttr(F, 0);
        If IoResult <> 0 Then ;
        If OptDw Then
        Begin
          Reset(F, 1);
          If IoResult = 0 Then
          Begin
            GetMem(Buf, IoSize);
            FillChar(Buf^, IoSize, 0);
            N := FileSize(F);
            While N > 0 Do
            Begin
              If N > IoSize Then J := IoSize Else J := N;
              BlockWrite(F, Buf^, J, W);
              If IoResult <> 0 Then Break;
              N := N - J;
            End;
            FreeMem(Buf, IoSize);
            Close(F);
            If IoResult <> 0 Then ;
          End;
        End;
        Erase(F);
        If IoResult <> 0 Then Err(RC_WARN, 'Impossible de supprimer ' + Items[I]^.Src);
      End;
    End;
End;

Procedure ClearArchiveAttr;
Var I : LongInt; F : File; A : Word;
Begin
  For I := 1 To NItems Do
    If Items[I]^.Added And Not Items[I]^.IsTemp And Not Items[I]^.IsDir And Not Items[I]^.FromStdin Then
    Begin
      Assign(F, Items[I]^.Src);
      GetFAttr(F, A);
      If DosError = 0 Then SetFAttr(F, A And Not Archive);
      If IoResult <> 0 Then ;
    End;
End;

Procedure WriteLog(Const S : String);
Var T : Text;
Begin
  If Not OptLogSet Then Exit;
  Assign(T, OptLog);
  Append(T);
  If IoResult <> 0 Then
  Begin
    Rewrite(T);
    If IoResult <> 0 Then Exit;
  End;
  WriteLn(T, S);
  Close(T);
  If IoResult <> 0 Then ;
End;

{ ==================================================================== }
{ Mot de passe et chiffrement a l'ecriture                              }
{ ==================================================================== }

Procedure PrepareWriteKey(Exists : Boolean);
Var S : String;
Begin
  WHdrEnc := False;
  If Exists And ArcHdrEnc Then
  Begin
    { archive deja chiffree (-hp) : meme cle pour les nouveaux en-tetes }
    WHdrEnc := True;
    WKey := ArcKey;
    WSalt := KeyCache[ArcKey].Salt;
    WKdf := KeyCache[ArcKey].Kdf;
    OptPswSet := True;
    Exit;
  End;
  If Not OptPswSet Then Exit;
  If Not PasswordSet Then
  Begin
    If OptInul Then Fatal(RC_PASS, 'Mot de passe requis');
    Write('Entrez le mot de passe : ');
    ReadLn(S);
    Write('Entrez-le de nouveau : ');
    ReadLn(Password);
    If S <> Password Then Fatal(RC_PASS, 'Les deux mots de passe sont diff'#130'rents');
    PasswordSet := True;
  End;
  If Password = '' Then Fatal(RC_PASS, 'Mot de passe vide');
  RandFill(@WSalt, 16);
  WKdf := 15;
  WKey := DeriveKey(@WSalt, WKdf);
  WHdrEnc := OptHp;
End;

{ ==================================================================== }
{ Commandes a, u, f, m, mf                                              }
{ ==================================================================== }

Procedure ReadCommentFile(Const FN : String);
Var F : File; N, I : LongInt; S : String; B : PBytes;
Begin
  NewCmtSet := True;
  GetMem(NewCmt, 262144);
  NewCmtLen := 0;
  If FN <> '' Then
  Begin
    Assign(F, FN);
    FileMode := 0;
    Reset(F, 1);
    FileMode := 2;
    If IoResult <> 0 Then Fatal(RC_OPEN, 'Impossible d''ouvrir ' + FN);
    BlockRead(F, NewCmt^, 262144, N);
    If IoResult <> 0 Then N := 0;
    Close(F);
    NewCmtLen := N;
  End
  Else
  Begin
    SayLn('Tapez le commentaire (une ligne contenant seulement un point, ou la fin du fichier, termine) :');
    While Not Eof(Input) Do
    Begin
      ReadLn(S);
      If S = '.' Then Break;
      S := Utf8Of(S, False);
      If NewCmtLen + Length(S) + 2 < 262144 Then
      Begin
        Move(S[1], NewCmt^[NewCmtLen], Length(S));
        NewCmtLen := NewCmtLen + Length(S);
        NewCmt^[NewCmtLen] := 13; NewCmt^[NewCmtLen + 1] := 10;
        NewCmtLen := NewCmtLen + 2;
      End;
    End;
  End;
  {$IFDEF OS2PC}
  { fichier en page 850 -> UTF-8 }
  If FN <> '' Then
  Begin
    GetMem(B, 262144);
    Move(NewCmt^, B^, NewCmtLen);
    N := NewCmtLen;
    NewCmtLen := 0;
    S := '';
    For I := 0 To N - 1 Do
    Begin
      S := S + Chr(B^[I]);
      If (Length(S) >= 80) Or (I = N - 1) Then
      Begin
        S := Utf8Of(S, False);
        If NewCmtLen + Length(S) < 262144 Then
        Begin
          Move(S[1], NewCmt^[NewCmtLen], Length(S));
          NewCmtLen := NewCmtLen + Length(S);
        End;
        S := '';
      End;
    End;
    FreeMem(B, 262144);
  End;
  {$ENDIF}
End;

Procedure CmdAdd(Mode : Char);
Var Exists : Boolean; I, J, NNew, NRep : LongInt; E : PEntry; It : PItem; Verb : String; Found : Boolean;
Begin
  ArcFull := FExpand(ArcName);
  Exists := OpenArc(ArcName);
  If Exists Then
  Begin
    If ArcFmt = 0 Then Fatal(RC_FATAL, ArcName + ' n''est pas une archive RAR');
    If ArcCorrupt Then Fatal(RC_FATAL, ArcName + ' est endommag'#130'e : utilisez la commande r');
    If ArcLocked Then Fatal(RC_LOCK, 'L''archive ' + ArcName + ' est verrouill'#130'e');
    If ArcVolume Then Fatal(RC_FATAL, 'Les volumes ne peuvent pas '#136'tre modifi'#130's');
    LoadComment;
  End
  Else CloseArc;
  If OptK Then SetLock := True;
  { fichiers du disque }
  If OptSiSet Then
  Begin
    If OptSi = '' Then OptSi := 'stdin';
    It := AddItem('', StoredName('', OptSi), 0, NowUnix, $20, False);
    If It <> Nil Then It^.FromStdin := True;
  End
  Else
  Begin
    If NArgs = 0 Then CollectMask(AllMask)
    Else For I := 1 To NArgs Do CollectMask(Args[I]^);
  End;
  { remplacement, mise a jour, rafraichissement }
  NNew := 0; NRep := 0;
  If Exists Then For J := 1 To NEnt Do Ent[J]^.Sel := False;
  For I := 1 To NItems Do
  Begin
    It := Items[I];
    Found := False;
    If Exists Then
      For J := 1 To NEnt Do
      Begin
        E := Ent[J];
        If (E^.Typ = 2) And Not E^.Drop And SameName(E^.Name, It^.AName) Then
        Begin
          Found := True;
          E^.Sel := True;
          If It^.IsDir And E^.IsDir Then
          Begin
            It^.Added := False;
            It^.IsTemp := False;
            It^.Size := -1;
          End
          Else If (Mode In ['u', 'f']) Or OptU Or OptF Then
          Begin
            If It^.Time > E^.MTime + 1 Then
            Begin
              E^.Drop := True;
              Inc(NRep);
            End
            Else It^.Size := -1;
          End
          Else
          Begin
            E^.Drop := True;
            Inc(NRep);
          End;
          Break;
        End;
      End;
    If Not Found Then
    Begin
      If (Mode = 'f') Or OptF Then It^.Size := -1 Else Inc(NNew);
    End;
  End;
  { elements a ne pas ecrire (Size = -1) }
  J := 0;
  For I := 1 To NItems Do
    If Items[I]^.Size = -1 Then FreeMem(Items[I], SizeOf(TItem))
    Else
    Begin
      Inc(J);
      Items[J] := Items[I];
    End;
  NItems := J;
  { -as : retirer ce qui n'est plus sur le disque }
  If OptAs And Exists Then
    For J := 1 To NEnt Do
    Begin
      E := Ent[J];
      If (E^.Typ <> 2) Or E^.Drop Or E^.Sel Then Continue;
      If EntSelected(E) Then
      Begin
        E^.Drop := True;
        Inc(NRep);
      End;
    End;
  If (NItems = 0) And (NRep = 0) And Not (OptZSet And Exists) Then
  Begin
    CloseArc;
    If Mode In ['u', 'f'] Then
    Begin
      Info('Aucun fichier '#133' mettre '#133' jour');
      Exit;
    End;
    Err(RC_NOFILES, 'Attention : aucun fichier');
    Exit;
  End;
  If OptZSet Then ReadCommentFile(OptZ);
  PrepareWriteKey(Exists);
  If Exists Then
  Begin
    Info('Mise '#133' jour de l''archive ' + ArcName);
    Verb := 'Mise '#133' jour';
  End
  Else
  Begin
    Info('Cr'#130'ation de l''archive ' + ArcName);
    Verb := 'Ajout';
  End;
  Info('');
  If OptRr Then Err(RC_WARN, 'Attention : enregistrement de r'#130'paration (-rr) non pris en charge, non ajout'#130);
  Rebuild(Exists, Verb);
  If (Mode = 'm') Or OptDf Then DeleteSources(Mode = 'm');
  If OptAc Then ClearArchiveAttr;
  WriteLog(ArcName);
  If OptLogF Then For I := 1 To NItems Do If Items[I]^.Added Then WriteLog(Items[I]^.AName);
  FreeItems;
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

{ ==================================================================== }
{ d, rn, c, cw, k, ch, s, r                                             }
{ ==================================================================== }

Procedure OpenForChange;
Begin
  MustOpen(ArcName);
  If ArcCorrupt Then Fatal(RC_FATAL, ArcName + ' est endommag'#130'e : utilisez la commande r');
  If ArcLocked Then Fatal(RC_LOCK, 'L''archive ' + ArcName + ' est verrouill'#130'e');
  If ArcVolume Then Fatal(RC_FATAL, 'Les volumes ne peuvent pas '#136'tre modifi'#130's');
  PrepareWriteKey(True);
  If OptK Then SetLock := True;
End;

Procedure CmdDelete;
Var I, N : LongInt; E : PEntry;
Begin
  If NArgs = 0 Then Fatal(RC_USER, 'Indiquez les fichiers '#133' supprimer');
  OpenForChange;
  N := 0;
  Info('Suppression dans ' + ArcName);
  Info('');
  For I := 1 To NEnt Do
  Begin
    E := Ent[I];
    If EntSelected(E) Then
    Begin
      E^.Drop := True;
      Inc(N);
      If Not OptIdq And Not OptIdn Then SayLn('Suppression ' + E^.Name);
    End;
  End;
  If N = 0 Then
  Begin
    CloseArc;
    Err(RC_NOFILES, 'Aucun fichier '#133' supprimer');
    Exit;
  End;
  Rebuild(True, 'Recompression');
  FreeItems;
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

{ remplace les jokers de Src par la partie correspondante de Name }
Function MapWild(Const Src, Dst, Name : String) : String;
Var P, Pre, Suf, Mid, R : String; I : LongInt;
Begin
  I := Pos('*', Src);
  If I = 0 Then
  Begin
    MapWild := Dst;
    Exit;
  End;
  Pre := Copy(Src, 1, I - 1);
  Suf := Copy(Src, I + 1, 255);
  Mid := Copy(Name, Length(Pre) + 1, Length(Name) - Length(Pre) - Length(Suf));
  I := Pos('*', Dst);
  If I = 0 Then R := Dst Else R := Copy(Dst, 1, I - 1) + Mid + Copy(Dst, I + 1, 255);
  MapWild := R;
End;

Procedure CmdRename;
Var I, J, N : LongInt; E : PEntry; S, D, NN : String;
Begin
  If (NArgs < 2) Or Odd(NArgs) Then Fatal(RC_USER, 'Indiquez des paires : ancien nom, nouveau nom');
  OpenForChange;
  N := 0;
  For J := 1 To NArgs Div 2 Do
  Begin
    S := LocalSep(Args[J * 2 - 1]^);
    D := LocalSep(Args[J * 2]^);
    For I := 1 To NEnt Do
    Begin
      E := Ent[I];
      If E^.Typ <> 2 Then Continue;
      NN := '';
      If HasWild(S) Then
      Begin
        If WildMatch(S, E^.Name) Then NN := MapWild(S, D, E^.Name);
      End
      Else If SameName(S, E^.Name) Then NN := D
      Else If (Length(E^.Name) > Length(S)) And SameName(Copy(E^.Name, 1, Length(S)), S) And IsSep(E^.Name[Length(S) + 1]) Then
        NN := D + Copy(E^.Name, Length(S) + 1, 255);
      If NN <> '' Then
      Begin
        If Not OptIdq And Not OptIdn Then SayLn('Renommage   ' + E^.Name + ' -> ' + NN);
        E^.Name := NN;
        E^.UName := ToUtf8(NN);
        E^.Ren := True;
        Inc(N);
      End;
    End;
  End;
  If N = 0 Then
  Begin
    CloseArc;
    Err(RC_NOFILES, 'Aucun fichier '#133' renommer');
    Exit;
  End;
  Rebuild(True, 'Recompression');
  FreeItems;
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

Procedure CmdComment;
Begin
  OpenForChange;
  If OptZSet Then ReadCommentFile(OptZ) Else ReadCommentFile('');
  Rebuild(True, 'Recompression');
  FreeItems;
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

Procedure CmdWriteComment;
Var F : File; N, I, W : LongInt; S : String;
Begin
  MustOpen(ArcName);
  If ArcCmt = Nil Then
  Begin
    CloseArc;
    Err(RC_WARN, 'L''archive ' + ArcName + ' n''a pas de commentaire');
    Exit;
  End;
  If NArgs = 0 Then
  Begin
    OptCMinus := False;
    I := 0;
    S := '';
    For N := 0 To ArcCmtLen - 1 Do
    Begin
      If ArcCmt^[N] = 10 Then
      Begin
        WriteLn(Utf8Line(S));
        S := '';
      End
      Else If ArcCmt^[N] <> 13 Then S := S + Chr(ArcCmt^[N]);
    End;
    If S <> '' Then WriteLn(Utf8Line(S));
  End
  Else
  Begin
    Assign(F, Args[1]^);
    Rewrite(F, 1);
    If IoResult <> 0 Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + Args[1]^);
    {$IFDEF OS2PC}
    S := '';
    For N := 0 To ArcCmtLen - 1 Do
    Begin
      S := S + Chr(ArcCmt^[N]);
      If (Length(S) >= 200) Or (N = ArcCmtLen - 1) Or (ArcCmt^[N] = 10) Then
      Begin
        S := Utf8Line(S);
        BlockWrite(F, S[1], Length(S), W);
        S := '';
      End;
    End;
    {$ELSE}
    BlockWrite(F, ArcCmt^, ArcCmtLen, W);
    {$ENDIF}
    Close(F);
    If IoResult <> 0 Then Err(RC_WRITE, 'Erreur d'''#130'criture : ' + Args[1]^)
    Else Info('Commentaire '#130'crit dans ' + Args[1]^);
  End;
  CloseArc;
End;

Procedure CmdLock;
Begin
  OpenForChange;
  SetLock := True;
  Rebuild(True, '');
  FreeItems;
  Info('Archive ' + ArcName + ' verrouill'#130'e');
End;

Procedure CmdChange;
Var I : LongInt; E : PEntry;
Begin
  OpenForChange;
  If OptCl Or OptCu Then
    For I := 1 To NEnt Do
    Begin
      E := Ent[I];
      If E^.Typ <> 2 Then Continue;
      If OptCl Then E^.Name := LoStr(E^.Name) Else E^.Name := UpStr(E^.Name);
      E^.UName := ToUtf8(E^.Name);
      E^.Ren := True;
    End;
  If OptZSet Then ReadCommentFile(OptZ);
  Rebuild(True, '');
  FreeItems;
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

{ s[nom] : vers SFX ; s- : retirer le module }
Procedure CmdSfx;
Var Exe, D : String; F : File;
Begin
  OpenForChange;
  If Cmd = 's-' Then
  Begin
    If ArcSfx = 0 Then
    Begin
      CloseArc;
      Info(ArcName + ' n''est pas une archive auto-extractible');
      Exit;
    End;
    D := DirName(ArcName) + ArcBaseNoExt + '.rar';
    If SameName(D, ArcName) Then D := DirName(ArcName) + ArcBaseNoExt + '_.rar';
    If Not OCreate(D) Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + D);
    CopyRaw(ArcSfx, ArcFSize - ArcSfx);
    OClose;
    CloseArc;
    Info('Archive ' + D + ' cr'#130#130'e (module retir'#130')');
    Exit;
  End;
  If ArcSfx > 0 Then
  Begin
    CloseArc;
    Info(ArcName + ' est d'#130'j'#133' auto-extractible');
    Exit;
  End;
  If CmdArg <> '' Then SfxModule := CmdArg;
  Exe := DirName(ArcName) + ArcBaseNoExt + '.exe';
  If Not OCreate(Exe) Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + Exe);
  If Not CopyModuleFile(SfxModule) Then
  Begin
    OClose;
    Erase(OutF);
    Fatal(RC_OPEN, 'Module auto-extractible introuvable : ' + SfxModule);
  End;
  CopyRaw(0, ArcFSize);
  OClose;
  CloseArc;
  If OErr Then Fatal(RC_WRITE, 'Erreur d'''#130'criture : ' + Exe);
  Info('Archive auto-extractible ' + Exe + ' cr'#130#130'e');
End;

{ r : reconstruit une archive en ne gardant que les en-tetes valides }
Procedure CmdRepair;
Var D : String; Pos, Len, N, T, HType, HFl, DS, Size : LongInt; Sig : Array[0..7] Of Byte;
    Ok : Boolean;
Begin
  If Not OpenArc(ArcName) Then Fatal(RC_OPEN, 'Impossible d''ouvrir ' + ArcName);
  If ArcFmt = 0 Then Fatal(RC_FATAL, ArcName + ' : signature RAR introuvable');
  If ArcHdrEnc Then Fatal(RC_FATAL, 'R'#130'paration des archives '#133' en-t'#136'tes chiffr'#130's non prise en charge');
  If ArcHasRR Then Info('Enregistrement de r'#130'paration ignor'#130' (non pris en charge) : reconstruction par les en-t'#136'tes');
  D := DirName(ArcName) + 'rebuilt.' + BaseName(ArcName);
  Info('Reconstruction de ' + ArcName + ' dans ' + D);
  Info('');
  If Not OCreate(D) Then Fatal(RC_CREATE, 'Impossible de cr'#130'er ' + D);
  N := 0;
  If ArcFmt = 5 Then
  Begin
    WriteSignature;
    WriteMainHeader(ArcSolidF, False);
    Pos := ArcSfx + 8;
    While Pos + 7 < ArcFSize Do
    Begin
      Ok := ReadHdr5(Pos, Len);
      If Ok Then
      Begin
        HP := 4; HBig := False;
        Size := HV; HType := HV; HFl := HV;
        DS := 0;
        If (HFl And 1) <> 0 Then T := HV;
        If (HFl And 2) <> 0 Then DS := HV;
        If ((HType = 2) Or (HType = 3)) And (Pos + Len + DS <= ArcFSize) Then
        Begin
          CopyRaw(Pos, Len + DS);
          If HType = 2 Then Inc(N);
          Pos := Pos + Len + DS;
          Continue;
        End;
        If (HType = 1) Or (HType = 5) Then
        Begin
          Pos := Pos + Len;
          Continue;
        End;
      End;
      Inc(Pos);
    End;
    WriteEndHeader;
  End
  Else
  Begin
    WriteSig4;
    Pos := ArcSfx + 7;
    While Pos + 7 < ArcFSize Do
    Begin
      If ARead(Pos, HB, 7) = 7 Then
      Begin
        HType := HB^[2];
        HFl := HB^[3] Or (HB^[4] Shl 8);
        Size := HB^[5] Or (HB^[6] Shl 8);
        If (HType = $74) And (Size >= 32) And (ARead(Pos, HB, Size) = Size) And
           ((Crc32(@HB^[2], Size - 2) And $FFFF) = (HB^[0] Or (HB^[1] Shl 8))) Then
        Begin
          DS := Get4(HB, 7);
          If Pos + Size + DS <= ArcFSize Then
          Begin
            CopyRaw(Pos, Size + DS);
            Inc(N);
            Pos := Pos + Size + DS;
            Continue;
          End;
        End;
      End;
      Inc(Pos);
    End;
    WriteEnd4;
  End;
  OClose;
  CloseArc;
  If OErr Then Fatal(RC_WRITE, 'Erreur d'''#130'criture : ' + D);
  Info(IStr(N) + ' fichier(s) retrouv'#130'(s)');
  If Not OptIdd And Not OptIdq Then SayLn('Termin'#130);
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure Help;
Begin
  WriteLn('RAR ' + RarVer + ' pour OS2-Zero   Clone libre (format RAR 5.0)   2026');
  WriteLn('');
  WriteLn('Syntaxe :  RAR <commande> -<option 1> -<option N> <archive> <fichiers...>');
  WriteLn('               <@listes...> <chemin_d''extraction\>');
  WriteLn('');
  WriteLn('<Commandes>');
  WriteLn('  a             Ajouter des fichiers '#133' l''archive');
  WriteLn('  c             Ajouter un commentaire '#133' l''archive');
  WriteLn('  ch            Changer les param'#138'tres de l''archive');
  WriteLn('  cw            Copier le commentaire de l''archive dans un fichier');
  WriteLn('  d             Supprimer des fichiers de l''archive');
  WriteLn('  e             Extraire les fichiers sans les chemins');
  WriteLn('  f             Rafra'#140'chir les fichiers de l''archive');
  WriteLn('  i[c|h]=<txt>  Chercher un texte dans les archives (c casse, h hexa)');
  WriteLn('  k             Verrouiller l''archive');
  WriteLn('  l[t[a],b]     Lister le contenu [technique[tout], nu]');
  WriteLn('  m[f]          D'#130'placer dans l''archive [fichiers seulement]');
  WriteLn('  p             Afficher un fichier sur la sortie standard');
  WriteLn('  r             R'#130'parer l''archive');
  WriteLn('  rc            Reconstruire les volumes manquants (non pris en charge)');
  WriteLn('  rn            Renommer des fichiers de l''archive');
  WriteLn('  rr[N]         Ajouter un enregistrement de r'#130'paration (non pris en charge)');
  WriteLn('  rv[N]         Cr'#130'er des volumes de r'#130'paration (non pris en charge)');
  WriteLn('  s[nom|-]      Convertir l''archive en archive auto-extractible ou l''inverse');
  WriteLn('  t             Tester les fichiers de l''archive');
  WriteLn('  u             Mettre '#133' jour les fichiers de l''archive');
  WriteLn('  v[t[a],b]     Lister en d'#130'tail [technique[tout], nu]');
  WriteLn('  x             Extraire les fichiers avec les chemins complets');
  WriteLn('');
  WriteLn('<Options>');
  WriteLn('  -             Fin des options');
  WriteLn('  @[+]          D'#130'sactiver [activer] les listes de fichiers');
  WriteLn('  ac            Effacer l''attribut Archive apr'#138's compression ou extraction');
  WriteLn('  ad[1,2]       Chemin de destination de rechange');
  WriteLn('  ag[format]    Nom d''archive form'#130' de la date courante');
  WriteLn('  ai            Ignorer les attributs des fichiers');
  WriteLn('  ao            Ajouter les fichiers ayant l''attribut Archive');
  WriteLn('  ap<chemin>    Chemin dans l''archive');
  WriteLn('  as            Synchroniser le contenu de l''archive');
  WriteLn('  c-            Ne pas afficher les commentaires');
  WriteLn('  cfg-          Ne pas lire la configuration (RAR.INI, variable RAR)');
  WriteLn('  cl            Noms en minuscules');
  WriteLn('  cu            Noms en majuscules');
  WriteLn('  df            Supprimer les fichiers apr'#138's archivage');
  WriteLn('  dh            Ouvrir les fichiers partag'#130's');
  WriteLn('  ds            Ne pas trier les noms d''une archive solide');
  WriteLn('  dw            Effacer les fichiers (z'#130'ros) apr'#138's archivage');
  WriteLn('  e[+]<attr>    Attributs des fichiers exclus [inclus]');
  WriteLn('  ed            Ne pas ajouter les r'#130'pertoires');
  WriteLn('  ep            Exclure les chemins des noms');
  WriteLn('  ep1           Exclure le r'#130'pertoire de base des noms');
  WriteLn('  ep2           Chemins complets');
  WriteLn('  ep3           Chemins complets avec l''unit'#130);
  WriteLn('  ep4<chemin>   Exclure ce d'#130'but de chemin des noms');
  WriteLn('  f             Rafra'#140'chir les fichiers');
  WriteLn('  hp[mdp]       Chiffrer les donn'#130'es et les en-t'#136'tes');
  WriteLn('  ht[b|c]       Somme de contr'#147'le [BLAKE2,CRC32]');
  WriteLn('  id[c,d,n,p,q] Afficher ou taire des messages');
  WriteLn('  ierr          Messages sur la sortie d''erreur');
  WriteLn('  ilog[nom]     Erreurs dans un journal');
  WriteLn('  inul          Aucun message');
  WriteLn('  iver          Afficher le num'#130'ro de version');
  WriteLn('  k             Verrouiller l''archive');
  WriteLn('  kb            Garder les fichiers extraits endommag'#130's');
  WriteLn('  log[f][=nom]  Noms dans un journal');
  WriteLn('  m<0..5>       Niveau de compression (0-stock'#130'...3-normal...5-maximal)');
  WriteLn('  ma[4|5]       Version du format d''archive');
  WriteLn('  md<n>[k,m]    Taille du dictionnaire en Ko ou Mo (4 Mo au plus)');
  WriteLn('  ms[ext;ext]   Types de fichiers stock'#130's sans compression');
  WriteLn('  n<fichier>    Filtre suppl'#130'mentaire des fichiers inclus');
  WriteLn('  n@<liste>     Filtres lus dans une liste');
  WriteLn('  o[+|-]        Remplacer [ne pas remplacer] les fichiers existants');
  WriteLn('  op<chemin>    Chemin de sortie des fichiers extraits');
  WriteLn('  or            Renommer automatiquement les fichiers');
  WriteLn('  p[mdp]        Mot de passe');
  WriteLn('  p-            Ne pas demander de mot de passe');
  WriteLn('  r             Parcourir les sous-r'#130'pertoires');
  WriteLn('  r-            Ne pas parcourir les sous-r'#130'pertoires');
  WriteLn('  r0            Parcourir les sous-r'#130'pertoires pour les jokers seulement');
  WriteLn('  s[<N>,e]      Archive solide [groupes de N fichiers, par extension]');
  WriteLn('  s-            Pas d''archive solide');
  WriteLn('  sfx[nom]      Cr'#130'er une archive auto-extractible');
  WriteLn('  si[nom]       Lire les donn'#130'es sur l''entr'#130'e standard');
  WriteLn('  sl<taille>    Fichiers plus petits que la taille');
  WriteLn('  sm<taille>    Fichiers plus grands que la taille');
  WriteLn('  t             Tester les fichiers apr'#138's archivage');
  WriteLn('  ta<d>         Fichiers modifi'#130's apr'#138's la date <d> AAAAMMJJHHMMSS');
  WriteLn('  tb<d>         Fichiers modifi'#130's avant la date <d> AAAAMMJJHHMMSS');
  WriteLn('  tk            Garder l''heure d''origine de l''archive');
  WriteLn('  tl            Heure de l''archive = celle du fichier le plus r'#130'cent');
  WriteLn('  tn<t>         Fichiers plus r'#130'cents que <t> (ex. 2d12h)');
  WriteLn('  to<t>         Fichiers plus anciens que <t>');
  WriteLn('  u             Mettre '#133' jour les fichiers');
  WriteLn('  v<taille>     Volumes (non pris en charge)');
  WriteLn('  w<chemin>     R'#130'pertoire de travail');
  WriteLn('  x<fichier>    Exclure ce fichier');
  WriteLn('  x@<liste>     Exclure les fichiers de la liste');
  WriteLn('  y             R'#130'pondre Oui '#133' toutes les questions');
  WriteLn('  z[fichier]    Lire le commentaire de l''archive dans un fichier');
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Function ParseSize(Const S : String; Var V : LongInt) : Boolean;
Var N : String; M : LongInt; C : Char; R : Double; K : Integer;
Begin
  ParseSize := False;
  If S = '' Then Exit;
  N := S;
  M := 1;
  C := N[Length(N)];
  If Not (C In ['0'..'9']) Then
  Begin
    Case C Of
      'b', 'B' : M := 1;
      'k' : M := 1024;
      'K' : M := 1000;
      'm' : M := 1048576;
      'M' : M := 1000000;
      'g' : M := 1073741824;
      'G' : M := 1000000000;
    Else Exit;
    End;
    Delete(N, Length(N), 1);
  End;
  Val(N, R, K);
  If K <> 0 Then Exit;
  R := R * M;
  If R > 2147483647.0 Then R := 2147483647.0;
  V := Trunc(R);
  ParseSize := True;
End;

{ AAAAMMJJHHMMSS (les separateurs sont ignores) }
Function ParseDate(Const S : String; Var U : LongInt) : Boolean;
Var D : String; I : LongInt; Y, Mo, Dd, H, Mi, Se : LongInt;
  Function Part(A, L, Def : LongInt) : LongInt;
  Var V : LongInt;
  Begin
    If Length(D) >= A + L - 1 Then
    Begin
      If Not StrToL(Copy(D, A, L), V) Then V := Def;
      Part := V;
    End
    Else Part := Def;
  End;
Begin
  D := '';
  For I := 1 To Length(S) Do If S[I] In ['0'..'9'] Then D := D + S[I];
  ParseDate := Length(D) >= 4;
  Y := Part(1, 4, 1970); Mo := Part(5, 2, 1); Dd := Part(7, 2, 1);
  H := Part(9, 2, 0); Mi := Part(11, 2, 0); Se := Part(13, 2, 0);
  U := MakeUnix(Y, Mo, Dd, H, Mi, Se);
End;

{ [<n>d][<n>h][<n>m][<n>s] }
Function ParsePeriod(Const S : String; Var Secs : LongInt) : Boolean;
Var I, V : LongInt; C : Char;
Begin
  Secs := 0; V := 0;
  For I := 1 To Length(S) Do
  Begin
    C := LoStr(S[I])[1];
    If C In ['0'..'9'] Then V := V * 10 + Ord(C) - 48
    Else
    Begin
      Case C Of
        'd' : Secs := Secs + V * 86400;
        'h' : Secs := Secs + V * 3600;
        'm' : Secs := Secs + V * 60;
        's' : Secs := Secs + V;
      End;
      V := 0;
    End;
  End;
  Secs := Secs + V * 86400;
  ParsePeriod := Secs > 0;
End;

Function ParseAttr(Const S : String) : LongInt;
Var I, V : LongInt; C : Char;
Begin
  If (Length(S) > 0) And (S[1] In ['0'..'9']) Then
  Begin
    If (Length(S) > 2) And (LoStr(Copy(S, 1, 2)) = '0x') Then
    Begin
      V := 0;
      For I := 3 To Length(S) Do
      Begin
        C := UpCase(S[I]);
        If C In ['0'..'9'] Then V := V * 16 + Ord(C) - 48
        Else If C In ['A'..'F'] Then V := V * 16 + Ord(C) - 55;
      End;
    End
    Else If Not StrToL(S, V) Then V := 0;
    ParseAttr := V;
    Exit;
  End;
  V := 0;
  For I := 1 To Length(S) Do
    Case LoStr(S[I])[1] Of
      'r' : V := V Or 1;
      'h' : V := V Or 2;
      's' : V := V Or 4;
      'd' : V := V Or $10;
      'a' : V := V Or $20;
    End;
  ParseAttr := V;
End;

Procedure AddMaskTo(Var L : Array Of PString; Var N : LongInt; Const S : String);
Begin
  If N < 256 Then
  Begin
    Inc(N);
    L[N - 1] := NewStr(LocalSep(S));
  End;
End;

{ lit une liste de noms (un par ligne, // commentaire) ; '' = stdin }
Procedure ReadList(Const FN : String; Kind : LongInt);
Var T : Text; S : String; I : LongInt;
Begin
  If FN = '' Then
  Begin
    While Not Eof(Input) Do
    Begin
      ReadLn(S);
      I := Pos('//', S);
      If I > 0 Then S := Copy(S, 1, I - 1);
      S := Trim(S);
      If S = '' Then Continue;
      Case Kind Of
        0 : If NArgs < MaxArgs Then Begin Inc(NArgs); Args[NArgs] := NewStr(S); End;
        1 : AddMaskTo(Excl, NExcl, S);
        2 : AddMaskTo(Incl, NIncl, S);
      End;
    End;
    Exit;
  End;
  Assign(T, FN);
  Reset(T);
  If IoResult <> 0 Then Fatal(RC_OPEN, 'Impossible d''ouvrir la liste ' + FN);
  While Not Eof(T) Do
  Begin
    ReadLn(T, S);
    I := Pos('//', S);
    If I > 0 Then S := Copy(S, 1, I - 1);
    S := Trim(S);
    If S = '' Then Continue;
    Case Kind Of
      0 : If NArgs < MaxArgs Then Begin Inc(NArgs); Args[NArgs] := NewStr(S); End;
      1 : AddMaskTo(Excl, NExcl, S);
      2 : AddMaskTo(Incl, NIncl, S);
    End;
  End;
  Close(T);
End;

Procedure BadSwitch(Const S : String);
Begin
  Fatal(RC_USER, 'Option inconnue : -' + S);
End;

Function HasPre(Const L, P : String) : Boolean;
Begin
  HasPre := Copy(L, 1, Length(P)) = P;
End;

Var
  ShowVer, ShowHelp : Boolean;

Procedure ParseSwitch(Const S : String);
Var L, V : String; N, Secs : LongInt;
Begin
  L := LoStr(S);
  If (L = '?') Or (L = 'h') Or (L = '-help') Then ShowHelp := True
  Else If L = '@' Then OptListOn := False
  Else If L = '@+' Then OptListOn := True
  Else If L = 'ac' Then OptAc := True
  Else If L = 'ad' Then OptAd := 1
  Else If L = 'ad1' Then OptAd := 1
  Else If L = 'ad2' Then OptAd := 2
  Else If HasPre(L, 'ag') Then
  Begin
    OptAgSet := True;
    OptAg := Copy(S, 3, 255);
    If OptAg = '' Then OptAg := 'YYYYMMDDHHMMSS';
  End
  Else If L = 'ai' Then OptAi := True
  Else If HasPre(L, 'am') Then
  Else If L = 'ao' Then OptAo := True
  Else If HasPre(L, 'ap') Then OptAp := LocalSep(Copy(S, 3, 255))
  Else If L = 'as' Then OptAs := True
  Else If L = 'c-' Then OptCMinus := True
  Else If L = 'cfg-' Then OptCfg := False
  Else If L = 'cl' Then OptCl := True
  Else If L = 'cu' Then OptCu := True
  Else If L = 'df' Then OptDf := True
  Else If L = 'dh' Then
  Else If L = 'ds' Then OptDs := True
  Else If L = 'dw' Then Begin OptDw := True; OptDf := True; End
  Else If L = 'ed' Then OptEd := True
  Else If L = 'en' Then
  Else If L = 'ep' Then OptEp := 1
  Else If L = 'ep1' Then OptEp := 2
  Else If L = 'ep2' Then OptEp := 3
  Else If L = 'ep3' Then OptEp := 4
  Else If HasPre(L, 'ep4') Then OptEp4 := LocalSep(Copy(S, 4, 255))
  Else If HasPre(L, 'e+') Then OptInclAttr := ParseAttr(Copy(S, 3, 255))
  Else If HasPre(L, 'e') And (Length(L) > 1) Then OptExclAttr := ParseAttr(Copy(S, 2, 255))
  Else If L = 'f' Then OptF := True
  Else If HasPre(L, 'hp') Then
  Begin
    OptHp := True;
    OptPswSet := True;
    If Length(S) > 2 Then
    Begin
      Password := Copy(S, 3, 255);
      PasswordSet := True;
    End;
  End
  Else If L = 'ht' Then OptHash := 0
  Else If L = 'htb' Then OptHash := 1
  Else If L = 'htc' Then OptHash := 0
  Else If L = 'ierr' Then OptIerr := True
  Else If L = 'inul' Then OptInul := True
  Else If L = 'iver' Then ShowVer := True
  Else If HasPre(L, 'isnd') Then
  Else If HasPre(L, 'ilog') Then
  Begin
    OptILogSet := True;
    OptILog := Copy(S, 5, 255);
    If OptILog = '' Then OptILog := 'rar.log';
  End
  Else If HasPre(L, 'id') Then
  Begin
    If Length(L) = 2 Then Begin OptIdc := True; OptIdd := True; OptIdp := True; End;
    For N := 3 To Length(L) Do
      Case L[N] Of
        'c' : OptIdc := True;
        'd' : OptIdd := True;
        'n' : OptIdn := True;
        'p' : OptIdp := True;
        'q' : OptIdq := True;
      End;
  End
  Else If L = 'k' Then OptK := True
  Else If L = 'kb' Then OptKb := True
  Else If HasPre(L, 'log') Then
  Begin
    OptLogSet := True;
    V := Copy(S, 4, 255);
    If (V <> '') And (LoStr(V[1]) = 'f') Then
    Begin
      OptLogF := True;
      Delete(V, 1, 1);
    End;
    If (V <> '') And (V[1] = '=') Then Delete(V, 1, 1);
    If V = '' Then V := 'rar.log';
    OptLog := V;
  End
  Else If HasPre(L, 'ma') Then
  Begin
    If L = 'ma4' Then OptMa := 4 Else OptMa := 5;
  End
  Else If HasPre(L, 'mc') Then
  Begin
    If Pos('-', L) > 0 Then OptNoFilt := True;
  End
  Else If HasPre(L, 'me') Or HasPre(L, 'mt') Then
  Else If HasPre(L, 'md') Then
  Begin
    V := Copy(L, 3, 255);
    If (V <> '') And (V[1] = 'x') Then Delete(V, 1, 1);
    N := 1048576;
    If (V <> '') And (V[Length(V)] In ['k', 'm', 'g']) Then
    Begin
      If V[Length(V)] = 'k' Then N := 1024 Else If V[Length(V)] = 'g' Then N := 1073741824;
      Delete(V, Length(V), 1);
    End;
    If Not StrToL(V, Secs) Then BadSwitch(S);
    If (N = 1073741824) Or (Secs > 4096) And (N = 1048576) Then Secs := 4096;
    OptDict := Secs * N;
    If OptDict > MaxEncWin Then
    Begin
      Info('Attention : dictionnaire limit'#130' '#133' 4 Mo');
      OptDict := MaxEncWin;
    End;
    If OptDict < $20000 Then OptDict := $20000;
    N := $20000;
    While N * 2 <= OptDict Do N := N * 2;
    OptDict := N;
  End
  Else If HasPre(L, 'ms') Then
  Begin
    OptMs := Copy(S, 3, 255);
    If OptMs = '' Then OptMs := '7z;ace;arj;bz2;cab;gz;jpeg;jpg;lha;lz;lzh;mp3;rar;taz;tgz;xz;z;zip;zipx';
  End
  Else If (Length(L) = 2) And (L[1] = 'm') And (L[2] In ['0'..'5']) Then OptMethod := Ord(L[2]) - 48
  Else If HasPre(L, 'n@') Then ReadList(Copy(S, 3, 255), 2)
  Else If HasPre(L, 'n') And (Length(L) > 1) Then AddMaskTo(Incl, NIncl, Copy(S, 2, 255))
  Else If L = 'o+' Then Begin OptOver := True; OptOverSet := True; End
  Else If L = 'o-' Then Begin OptOver := False; OptOverSet := True; End
  Else If L = 'or' Then OptOr := True
  Else If HasPre(L, 'op') Then OptOp := Copy(S, 3, 255)
  Else If HasPre(L, 'oi') Then Info('Attention : -oi (fichiers identiques en r'#130'f'#130'rences) non pris en charge, ignor'#130)
  Else If (L = 'ow') Or HasPre(L, 'oh') Or HasPre(L, 'ol') Or (L = 'o') Then
  Else If L = 'p-' Then OptPswNo := True
  Else If HasPre(L, 'p') Then
  Begin
    OptPswSet := True;
    If Length(S) > 1 Then
    Begin
      Password := Copy(S, 2, 255);
      PasswordSet := True;
    End;
  End
  Else If HasPre(L, 'qo') Then
  Else If L = 'r' Then OptR := True
  Else If L = 'r-' Then Begin OptR := False; OptRMinus := True; End
  Else If L = 'r0' Then Begin OptR := True; OptR0 := True; End
  Else If HasPre(L, 'ri') Then
  Else If HasPre(L, 'rr') Then OptRr := True
  Else If HasPre(L, 'rv') Then OptRv := True
  Else If HasPre(L, 'sfx') Then
  Begin
    OptSfx := True;
    OptSfxName := Copy(S, 4, 255);
  End
  Else If HasPre(L, 'si') Then
  Begin
    OptSiSet := True;
    OptSi := Copy(S, 3, 255);
  End
  Else If HasPre(L, 'sl') Then Begin If Not ParseSize(Copy(S, 3, 255), OptSl) Then BadSwitch(S); End
  Else If HasPre(L, 'sm') Then Begin If Not ParseSize(Copy(S, 3, 255), OptSm) Then BadSwitch(S); End
  Else If HasPre(L, 'sc') Then
  Else If L = 's-' Then Begin OptSolid := False; OptSolidN := -1; End
  Else If L = 'se' Then Begin OptSolid := True; OptSolidE := True; End
  Else If HasPre(L, 'sv') Then OptSolid := True
  Else If HasPre(L, 's') Then
  Begin
    OptSolid := True;
    V := Copy(L, 2, 255);
    If V <> '' Then
    Begin
      If V[Length(V)] = 'e' Then
      Begin
        OptSolidE := True;
        Delete(V, Length(V), 1);
      End;
      While (V <> '') And (V[Length(V)] = ',') Do Delete(V, Length(V), 1);
      If V <> '' Then If Not StrToL(V, OptSolidN) Then BadSwitch(S);
    End;
  End
  Else If L = 't' Then OptT := True
  Else If HasPre(L, 'ta') Or HasPre(L, 'tb') Then
  Begin
    V := Copy(S, 3, 255);
    While (V <> '') And (LoStr(V[1])[1] In ['m', 'c', 'a', 'o']) Do Delete(V, 1, 1);
    If HasPre(L, 'ta') Then
    Begin
      If Not ParseDate(V, OptTa) Then BadSwitch(S);
    End
    Else If Not ParseDate(V, OptTb) Then BadSwitch(S);
  End
  Else If L = 'tk' Then OptTk := True
  Else If L = 'tl' Then OptTl := True
  Else If HasPre(L, 'tn') Or HasPre(L, 'to') Then
  Begin
    V := Copy(S, 3, 255);
    While (V <> '') And (LoStr(V[1])[1] In ['m', 'c', 'a', 'o']) Do Delete(V, 1, 1);
    If Not ParsePeriod(V, Secs) Then BadSwitch(S);
    If HasPre(L, 'tn') Then OptTa := NowUnix - Secs Else OptTb := NowUnix - Secs;
  End
  Else If HasPre(L, 'ts') Then
  Else If L = 'u' Then OptU := True
  Else If (L = 'vd') Or (L = 'vn') Or (L = 'vp') Or HasPre(L, 'ver') Then
  Else If HasPre(L, 'v') Then OptVol := True
  Else If HasPre(L, 'w') Then OptW := Copy(S, 2, 255)
  Else If HasPre(L, 'x@') Then ReadList(Copy(S, 3, 255), 1)
  Else If HasPre(L, 'x') And (Length(L) > 1) Then AddMaskTo(Excl, NExcl, Copy(S, 2, 255))
  Else If L = 'y' Then OptY := True
  Else If HasPre(L, 'z') Then
  Begin
    OptZSet := True;
    OptZ := Copy(S, 2, 255);
  End
  Else BadSwitch(S);
End;

{ options d'une chaine (variable RAR, RAR.INI) }
Procedure ParseSwitchLine(Const Line : String);
Var I : LongInt; T : String; Q : Boolean;
Begin
  T := ''; Q := False;
  For I := 1 To Length(Line) + 1 Do
  Begin
    If (I > Length(Line)) Or ((Line[I] = ' ') And Not Q) Or (Line[I] = #9) Then
    Begin
      If (Length(T) > 1) And (T[1] = '-') Then ParseSwitch(Copy(T, 2, 255));
      T := '';
    End
    Else If Line[I] = '"' Then Q := Not Q
    Else T := T + Line[I];
  End;
End;

Var
  SelfName : String;

{ chemin complet du programme (dans SelfName) : ParamStr(0) peut n'etre
  que le nom tape }
Procedure FindSelf;
Var S, P, D : String; I : LongInt;
  Function Try(Const N : String) : Boolean;
  Begin
    Try := False;
    If (N <> '') And FileExists(N) And Not IsDirPath(N) Then
    Begin
      SelfName := FExpand(N);
      Try := True;
    End;
  End;
Begin
  S := ParamStr(0);
  SelfName := S;
  If Try(S) Then Exit;
  {$IFDEF OS2PC}
  If Try(S + '.EXE') Then Exit;
  If HasSep(S) Then Exit;
  P := GetEnv('PATH') + ';';
  D := '';
  For I := 1 To Length(P) Do
    If P[I] = ';' Then
    Begin
      If D <> '' Then
      Begin
        D := AddSep(D);
        If Try(D + S) Then Exit;
        If Try(D + S + '.EXE') Then Exit;
      End;
      D := '';
    End
    Else D := D + P[I];
  If Try('C:\' + S + '.EXE') Then Exit;
  {$ENDIF}
End;

Procedure ReadConfig;
Var T : Text; S, K, Fn : String; I : LongInt;
Begin
  {$IFDEF OS2PC}
  Fn := DirName(SelfName) + 'RAR.INI';
  {$ELSE}
  Fn := GetEnv('HOME') + '/.rarrc';
  {$ENDIF}
  Assign(T, Fn);
  Reset(T);
  If IoResult <> 0 Then Exit;
  While Not Eof(T) Do
  Begin
    ReadLn(T, S);
    I := Pos('=', S);
    If I = 0 Then Continue;
    K := LoStr(Trim(Copy(S, 1, I - 1)));
    If (K = 'switches') Or (K = 'switches_' + Cmd) Then ParseSwitchLine(Copy(S, I + 1, 255));
  End;
  Close(T);
End;

Function AgName(Const N, Fmt : String) : String;
Var Y, Mo, D, Dw, H, Mi, S, S100 : Word; I : LongInt; R, B, X : String; C : Char; Pre, AfterH : Boolean;
Const Mon : Array[1..12] Of String[3] = ('jan', 'fev', 'mar', 'avr', 'mai', 'jun', 'jul', 'aou', 'sep', 'oct', 'nov', 'dec');
Begin
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, S, S100);
  R := '';
  Pre := False;
  AfterH := False;
  I := 1;
  While I <= Length(Fmt) Do
  Begin
    C := UpCase(Fmt[I]);
    If (C = '+') And (I = 1) Then Pre := True
    Else If C = 'Y' Then
    Begin
      If Copy(UpStr(Fmt), I, 4) = 'YYYY' Then Begin R := R + IStr(Y); I := I + 3; End
      Else If Copy(UpStr(Fmt), I, 2) = 'YY' Then Begin R := R + Zero2(Y Mod 100); Inc(I); End
      Else R := R + IStr(Y Mod 10);
    End
    Else If C = 'M' Then
    Begin
      If Copy(UpStr(Fmt), I, 3) = 'MMM' Then Begin R := R + Mon[Mo]; I := I + 2; End
      Else
      Begin
        If AfterH Then R := R + Zero2(Mi) Else R := R + Zero2(Mo);
        If Copy(UpStr(Fmt), I, 2) = 'MM' Then Inc(I);
      End;
    End
    Else If C = 'D' Then Begin R := R + Zero2(D); If Copy(UpStr(Fmt), I, 2) = 'DD' Then Inc(I); End
    Else If C = 'H' Then Begin R := R + Zero2(H); AfterH := True; If Copy(UpStr(Fmt), I, 2) = 'HH' Then Inc(I); End
    Else If C = 'I' Then Begin R := R + Zero2(Mi); If Copy(UpStr(Fmt), I, 2) = 'II' Then Inc(I); End
    Else If C = 'S' Then Begin R := R + Zero2(S); If Copy(UpStr(Fmt), I, 2) = 'SS' Then Inc(I); End
    Else If C = 'A' Then R := R + IStr(Dw)
    Else R := R + Fmt[I];
    Inc(I);
  End;
  X := FileExt(N);
  B := N;
  If X <> '' Then B := Copy(N, 1, Length(N) - Length(X) - 1) Else X := 'rar';
  If Pre Then AgName := DirName(B) + R + BaseName(B) + '.' + X
  Else AgName := B + R + '.' + X;
End;

{ archive auto-extractible : le programme porte une archive }
Function SelfArchive : Boolean;
Var B : String;
Begin
  SelfArchive := False;
  B := UpStr(BaseName(SelfName));
  If (B = 'RAR.EXE') Or (B = 'RAR') Or (B = '') Then Exit;
  If Not OpenArc(SelfName) Then Exit;
  SelfArchive := (ArcFmt <> 0) And (ArcSfx > 0);
  CloseArc;
End;

Procedure CleanUp;
Begin
  If OIsOpen Then
  Begin
    Close(OutF);
    If IoResult <> 0 Then ;
    OIsOpen := False;
    If (OName <> '') And (OName <> ArcName) Then
    Begin
      Erase(OutF);
      If IoResult <> 0 Then ;
    End;
  End;
  If NItems > 0 Then FreeItems;
  If ArcIsOpen Then CloseArc;
End;

Procedure InitAll;
Begin
  InitCrc;
  AesInitTables;
  GetMem(HB, HBufSize + 64);
  GetMem(WB, HBufSize + 64);
  GetMem(HOut, HBufSize + 128);
  OptMethod := 3;
  OptDict := MaxEncWin;
  OptMa := 5;
  OptCfg := True;
  OptListOn := True;
  OptHash := 0;
  ErrCode := 0;
  NErrors := 0;
  EBuf := Nil; EPrev := Nil; EHead := Nil; ETokK := Nil; EAllocWin := 0;
  DWin := Nil; DIn := Nil; DFBuf := Nil; DWinAlloc := 0; DFBufSize := 0;
  OBuf := Nil; PkTmp := Nil;
  ArcCmt := Nil;
  NEnt := 0; NItems := 0; NArgs := 0; NExcl := 0; NIncl := 0;
End;

Var
  MI, Pass : LongInt;
  A, LA, Env : String;
  NoMoreSw, SfxMode : Boolean;
  Pos1 : LongInt;
  SR0 : SearchRec;
  Multi : Array[1..64] Of PString;
  NMulti : LongInt;

Begin
  InitAll;
  FindSelf;
  SfxMode := SelfArchive;
  { 1er passage : commande et -cfg- (pour lire la configuration d'abord) }
  Cmd := '';
  NoMoreSw := False;
  For MI := 1 To ParamCount Do
  Begin
    A := ParamStr(MI);
    If A = '--' Then NoMoreSw := True
    Else If (Not NoMoreSw) And (Length(A) > 1) And (A[1] = '-') Then
    Begin
      If LoStr(A) = '-cfg-' Then OptCfg := False;
    End
    Else If Cmd = '' Then Cmd := LoStr(A);
  End;
  If SfxMode Then Cmd := 'x';
  If OptCfg Then
  Begin
    ReadConfig;
    Env := GetEnv('RAR');
    If Env <> '' Then ParseSwitchLine(Env);
  End;
  { 2e passage }
  Cmd := '';
  ArcName := '';
  DestPath := '';
  NoMoreSw := False;
  If SfxMode Then
  Begin
    Cmd := 'x';
    ArcName := SelfName;
  End;
  For MI := 1 To ParamCount Do
  Begin
    A := ParamStr(MI);
    If (A = '--') And Not NoMoreSw Then
    Begin
      NoMoreSw := True;
      Continue;
    End;
    If (Not NoMoreSw) And (Length(A) > 1) And (A[1] = '-') Then
    Begin
      ParseSwitch(Copy(A, 2, 255));
      Continue;
    End;
    {$IFDEF OS2PC}
    If (Not NoMoreSw) And (A = '/?') Then
    Begin
      ShowHelp := True;
      Continue;
    End;
    {$ENDIF}
    If A = '-' Then Continue;
    If Cmd = '' Then
    Begin
      Cmd := LoStr(A);
      Continue;
    End;
    If ArcName = '' Then
    Begin
      ArcName := A;
      Continue;
    End;
    If OptListOn And (Length(A) > 1) And (A[1] = '@') And FileExists(Copy(A, 2, 255)) Then
    Begin
      ReadList(Copy(A, 2, 255), 0);
      Continue;
    End;
    If NArgs < MaxArgs Then
    Begin
      Inc(NArgs);
      Args[NArgs] := NewStr(A);
    End;
  End;
  If ShowVer Then
  Begin
    WriteLn('RAR ' + RarVer + ' (OS2-Zero)');
    Halt(0);
  End;
  If ShowHelp Or (Cmd = '') Then
  Begin
    Help;
    Halt(0);
  End;
  If SfxMode Then
  Begin
    SayLn('');
    SayLn('Archive auto-extractible RAR (OS2-Zero) : ' + ArcName);
  End;
  { commande avec parametre : i=..., s<nom>, rr<N> ... }
  CmdArg := '';
  If (Cmd <> '') And (Cmd[1] = 'i') Then
  Begin
    Pos1 := Pos('=', Cmd);
    If Pos1 = 0 Then Fatal(RC_USER, 'Syntaxe : RAR i[i|c|h|t]=<cha'#140'ne> <archive>');
    CmdArg := Copy(ParamStr(1), 0, 0);
    For MI := 1 To ParamCount Do
      If LoStr(ParamStr(MI)) = Cmd Then CmdArg := Copy(ParamStr(MI), Pos1 + 1, 255);
    LA := Copy(Cmd, 2, Pos1 - 2);
    SrchCase := Pos('c', LA) > 0;
    If Pos('h', LA) > 0 Then
    Begin
      { recherche hexadecimale }
      A := '';
      LA := UpStr(CmdArg);
      MI := 1;
      While MI < Length(LA) Do
      Begin
        If LA[MI] = ' ' Then
        Begin
          Inc(MI);
          Continue;
        End;
        Pos1 := 0;
        If LA[MI] In ['0'..'9'] Then Pos1 := (Ord(LA[MI]) - 48) * 16 Else Pos1 := (Ord(LA[MI]) - 55) * 16;
        If LA[MI + 1] In ['0'..'9'] Then Pos1 := Pos1 + Ord(LA[MI + 1]) - 48 Else Pos1 := Pos1 + Ord(LA[MI + 1]) - 55;
        A := A + Chr(Pos1 And 255);
        MI := MI + 2;
      End;
      CmdArg := A;
      SrchCase := True;
    End;
    If SrchCase Then SrchStr := CmdArg Else SrchStr := UpStr(CmdArg);
    Cmd := 'i';
  End
  Else If (Cmd <> '') And (Cmd[1] = 's') And (Cmd <> 's-') Then
  Begin
    CmdArg := '';
    For MI := 1 To ParamCount Do
      If LoStr(ParamStr(MI)) = Cmd Then CmdArg := Copy(ParamStr(MI), 2, 255);
    Cmd := 's';
  End
  Else If HasPre(Cmd, 'rr') And (Cmd <> 'rn') Then Cmd := 'rr'
  Else If HasPre(Cmd, 'rv') Then Cmd := 'rv';
  If ArcName = '' Then Fatal(RC_USER, 'Nom d''archive manquant (RAR -? : aide)');
  { chemin d'extraction : dernier nom termine par un separateur }
  If ((Cmd = 'x') Or (Cmd = 'e')) And (NArgs > 0) Then
  Begin
    A := Args[NArgs]^;
    If IsSep(A[Length(A)]) Or ((Length(A) = 2) And (A[2] = ':')) Then
    Begin
      DestPath := A;
      FreeStr(Args[NArgs]);
      Dec(NArgs);
    End;
  End;
  If (Not SfxMode) And (FileExt(ArcName) = '') And Not HasWild(ArcName) Then
    If Not FileExists(ArcName) Then ArcName := ArcName + '.rar';
  If OptAgSet Then ArcName := AgName(ArcName, OptAg);
  If OptSfx Then
  Begin
    If OptSfxName <> '' Then SfxModule := OptSfxName
    Else
    Begin
      SfxModule := DirName(SelfName) + 'DEFAULT.SFX';
      If Not FileExists(SfxModule) Then SfxModule := SelfName;
    End;
    If (FileExt(ArcName) = 'rar') Or (FileExt(ArcName) = 'RAR') Then
      ArcName := Copy(ArcName, 1, Length(ArcName) - 3) + 'exe';
  End;
  If Cmd = 's' Then
  Begin
    SfxModule := DirName(SelfName) + 'DEFAULT.SFX';
    If Not FileExists(SfxModule) Then SfxModule := SelfName;
  End;
  If OptVol Then Fatal(RC_USER, 'Volumes (-v) non pris en charge par ce clone de RAR');
  If (Cmd <> 'p') And (Cmd <> 'lb') And (Cmd <> 'vb') And (Cmd <> 'cw') Then Banner;
  { plusieurs archives (jokers) pour les commandes de lecture }
  NMulti := 0;
  If HasWild(ArcName) Then
  Begin
    If Not ((Cmd = 'l') Or (Cmd = 'lt') Or (Cmd = 'lta') Or (Cmd = 'lb') Or (Cmd = 'v') Or (Cmd = 'vt') Or
       (Cmd = 'vta') Or (Cmd = 'vb') Or (Cmd = 'x') Or (Cmd = 'e') Or (Cmd = 't') Or (Cmd = 'p') Or (Cmd = 'i')) Then
      Fatal(RC_USER, 'Jokers interdits dans le nom de l''archive pour cette commande');
    FindFirst(ArcName, AnyFile And Not Directory, SR0);
    While (DosError = 0) And (NMulti < 64) Do
    Begin
      Inc(NMulti);
      Multi[NMulti] := NewStr(DirName(ArcName) + SR0.Name);
      FindNext(SR0);
    End;
    FindClose(SR0);
    If NMulti = 0 Then Fatal(RC_NOFILES, 'Aucune archive ne correspond '#133' ' + ArcName);
  End
  Else
  Begin
    NMulti := 1;
    Multi[1] := NewStr(ArcName);
  End;
  For Pass := 1 To NMulti Do
  Begin
    ArcName := Multi[Pass]^;
    If Pass > 1 Then SayLn('');
    If (Cmd = 'l') Then CmdList(False, ' ', False)
    Else If (Cmd = 'v') Then CmdList(True, ' ', False)
    Else If (Cmd = 'lt') Or (Cmd = 'vt') Then CmdList(Cmd = 'vt', 't', False)
    Else If (Cmd = 'lta') Or (Cmd = 'vta') Then CmdList(Cmd = 'vta', 't', True)
    Else If (Cmd = 'lb') Or (Cmd = 'vb') Then CmdList(Cmd = 'vb', 'b', False)
    Else If Cmd = 'x' Then CmdExtract('x')
    Else If Cmd = 'e' Then CmdExtract('e')
    Else If Cmd = 't' Then CmdExtract('t')
    Else If Cmd = 'p' Then CmdExtract('p')
    Else If Cmd = 'i' Then CmdExtract('i')
    Else If Cmd = 'a' Then CmdAdd('a')
    Else If Cmd = 'u' Then CmdAdd('u')
    Else If Cmd = 'f' Then CmdAdd('f')
    Else If Cmd = 'm' Then CmdAdd('m')
    Else If Cmd = 'mf' Then CmdAdd('n')
    Else If Cmd = 'd' Then CmdDelete
    Else If Cmd = 'rn' Then CmdRename
    Else If Cmd = 'c' Then CmdComment
    Else If Cmd = 'cw' Then CmdWriteComment
    Else If Cmd = 'k' Then CmdLock
    Else If Cmd = 'ch' Then CmdChange
    Else If (Cmd = 's') Or (Cmd = 's-') Then CmdSfx
    Else If Cmd = 'r' Then CmdRepair
    Else If (Cmd = 'rr') Or (Cmd = 'rv') Or (Cmd = 'rc') Then
      Fatal(RC_USER, 'Commande ' + Cmd + ' non prise en charge (enregistrement de r'#130'paration Reed-Solomon et volumes de reconstruction)')
    Else Fatal(RC_USER, 'Commande inconnue : ' + Cmd);
  End;
  CleanUp;
  Halt(ErrCode);
End.

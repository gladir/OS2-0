{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: COS - COS (Cray Operating System) du Cray-1 pour OS2-Zero :
                station interactive et traitement par lots des jobs COS
                (instructions de controle JOB, ACCOUNT, ACCESS, SAVE...),
                jeux de donnees locaux et permanents, journal du job,
                emulateur du processeur Cray-1, assembleur CAL et
                compilateur CFT (sous-ensemble de Fortran).
}

{ Compilation : OS2PC -Q APPS\COS.PAS COS.EXE
  Banc d'essai sous Linux : fpc -Mtp -O1 -ocos APPS/COS.PAS
    (ou os2pc -Q -CLINUX32 APPS/COS.PAS cos ; sans Presentation
     Manager : cos /TEST "ligne|ligne|..." tape les lignes a la station
     et ecrit l'ecran sur la sortie standard ; repertoire ./cosdir)

  Origine
  -------
  L'assembleur CAL reprend CAL.PAS du depot DEV-COOLS de l'auteur
  (assembleur Cray-1 en deux passes : Expr, Emit, Ins, Machine,
  ParseLine ; parcels de 16 bits gros-boutiens, image absolue, encodages
  du CRAY-1 Hardware Reference Manual 2240004 rev. C, chapitre 4) ; il est
  complete ici (instructions memoire, decalages, masques, registres B, T
  et V, vecteurs, virgule flottante, attribut mot des etiquettes de
  donnees, DATA, listage en octal...). L'emulateur du processeur part de
  CRAYRUN.PAS du meme depot (chargement des fichiers "COS Absolute
  Binary" .ABS produits par TPCW32 et OS2PC -CCRAY1, services EX 0, 1, 2,
  3 et 7) : son jeu d'instructions reste disponible tel quel pour ces
  fichiers (voir "Deux jeux d'instructions" plus bas) et le processeur
  Cray-1 reel est ajoute (registres A, S, V, B, T, VL, VM, RT, toutes les
  instructions du Cray-1 sauf les canaux d'E/S). Le reste (COS, station,
  CFT) est ecrit pour OS2-Zero, en un seul programme.

  Utilisation
  -----------
    COS                  station COS dans une fenetre de PM
    COS /PLEIN           station plein ecran (session texte 80 x 25 ;
                         Alt+F4 ou BYE quitte, Ctrl+Echap revient au
                         bureau)
    COS fichier.JOB      soumet le job au demarrage
    COS /TEST "l1|l2"    essai sans fenetre : les lignes sont tapees a la
                         station, l'ecran est ecrit sur COM1
    COS /?               aide

  Ce que fait le programme
  ------------------------
  COS (Cray Operating System) est le systeme d'exploitation par lots du
  Cray-1 de Cray Research (versions 1.x, 1976-1990). Un job est un paquet
  de cartes : la premiere est JOB, la deuxieme ACCOUNT, puis viennent les
  instructions de controle (control statements) de la forme

      VERBE,MOTCLE=valeur,MOTCLE=v1:v2,OPTION.

  (separateur ',' ou '(' apres le verbe, terminateur '.' ou ')', texte
  apres le terminateur = commentaire, chaines entre apostrophes) ; une
  ligne /EOF termine le fichier des instructions et les fichiers de
  donnees suivants du jeu $IN (source Fortran lu par CFT, donnees lues par
  le programme...). Le programme reproduit :

  - la station (frontal) : invite COS>, les instructions tapees une par
    une (job interactif : JOB puis ACCOUNT puis les instructions, EXIT
    termine le job) ; une instruction qui lit $IN fait passer la station
    en saisie des donnees (invite $IN>, /EOF termine) ; commandes de la
    station propres a OS2-Zero (pas des instructions de COS) : HELP,
    STATUS, SUBMIT fichier (traitement par lots d'un fichier job),
    LOGFILE, EXEMPLES, CLS, BYE ;
  - le processeur des instructions de controle (CSP) et le journal du
    job ($LOG : heure, temps UC, origine, message), affiche a la fin du
    job avec le bilan comptable, comme COS ; la sortie du job ($OUT puis
    le journal) est aussi ecrite dans C:\COS\OUT\<nom du job>.LST ;
  - les jeux de donnees locaux (DN=) en memoire, faits d'enregistrements
    et de fins de fichier (REWIND, SKIPR/SKIPF/SKIPD, COPYR/COPYF/COPYD/
    COPYU, WRITEDS, ASSIGN, RELEASE, COMPARE) ;
  - les jeux de donnees permanents (PDN=, ID=, ED= edition, RT= retention,
    OWN= proprietaire, mots de passe R=, W=, M=, PAM= acces public) dans
    C:\COS\PDS (catalogue CATALOG.TXT et un fichier Pnnnnn.DAT par
    edition), conserves d'une session a l'autre : ACCESS, SAVE, DELETE,
    ADJUST, MODIFY, PERMIT, AUDIT, ACQUIRE ; echange avec le frontal
    (les fichiers d'OS2-Zero) : FETCH,TEXT='fichier', DISPOSE (DC=PR
    impression dans la sortie, DC=ST fichier, DC=IN soumission, DC=SC) ;
    SUBMIT,DN= ; comptes des utilisateurs (ACCOUNT,US=,UPW=,NUPW=) dans
    C:\COS\PDS\USERS.TXT ;
  - les structures de controle de COS : IF/ELSEIF/ELSE/ENDIF,
    LOOP/EXITLOOP/ENDLOOP, SET et les registres du job J0 a J7 (symboles
    ABTCODE et FL en lecture), procedures en ligne PROC/ENDPROC (ligne
    prototype, substitution &PARAM), CALL,DN= et RETURN (procedures dans
    un jeu de donnees), EXIT (apres une erreur, COS saute a l'EXIT suivant
    et reprend apres lui ; atteint normalement, EXIT termine le job) ;
  - MEMORY, OPTION, SWITCH, ECHO, ROLLJOB, NORERUN/RERUN, DUMPJOB, DUMP,
    DEBUG (valeurs des variables d'apres la table des symboles), UPDATE
    (bibliotheque de programmes $PL/$NPL/$CPL : *DECK, *IDENT, *INSERT,
    *DELETE, *COMPILE) ;
  - LDR (chargeur : charge l'image absolue de DN=, par defaut $BLD, et
    l'execute, AB= en garde une copie, NX ne l'execute pas) ; un jeu de
    donnees local qui contient une image absolue s'execute en l'utilisant
    comme verbe (PROG.) ;
  - CAL, l'assembleur du Cray-1 (I=$IN, L=$OUT, B=$BLD par defaut) ;
  - CFT, un compilateur Fortran minimal (I=$IN, L=$OUT, B=$BLD, C= code
    CAL produit) : PROGRAM, INTEGER, REAL, DIMENSION, PARAMETER, DATA,
    affectations, expressions entieres et reelles, fonctions ABS, SQRT,
    SIN, COS, EXP, ALOG/LOG, ATAN, MOD, FLOAT/REAL, INT/IFIX, NINT, MAX,
    MIN, SECOND ; IF logique, IF arithmetique, IF ... THEN / ELSE IF /
    ELSE / END IF, DO ... CONTINUE, GO TO, PRINT *, WRITE(6,*), READ *,
    STOP, END ; CFT traduit en CAL puis assemble ; comme le vrai CFT, il
    VECTORISE les boucles DO simples (A(I) = B(I) + S * C(I)...) : la
    boucle est decoupee en tranches de 64 elements (VL) et calculee dans
    les registres V.

  Deux jeux d'instructions
  ------------------------
  Les fichiers .ABS (COS Absolute Binary de CRAYRUN : signature 'CRAY-1',
  longueur du code et des donnees en mots, adresse d'entree en parcels,
  puis les parcels) sont de deux sortes :
  - 'CRAY-1'#0#0 : produit par OS2PC -CCRAY1 (et TPCW32) ; leurs codes
    d'operation sont ceux de CRAYRUN ($01 ERR, $04 EX, $05 J, $09 a $0C
    JSZ/JSN/JSP/JSM sur Si, $20 Si Sj, $30/$31 addition et soustraction,
    $34 a $36 ET, OU exclusif, OU, $40/$48 chargement et rangement d'une
    parcel, $60 Si imm22) et NON ceux du vrai Cray-1 : ils sont executes
    par ce decodeur a part, comme CRAYRUN (debut a la parcel 0, ERR final
    = fin normale) ;
  - 'CRAY-1CA' : produit par CAL et CFT de ce programme, jeu
    d'instructions reel du Cray-1, execute par l'emulateur complet.
  Services EX du jeu reel (convention propre a OS2-Zero, les vraies
  requetes de COS et la bibliotheque $FTLIB ne sont pas reproduites) :
  S0 = code + 256 * i + 4096 * j, i et j designant des registres S :
    1 fin normale, 2 fin anormale, 3 message au journal (A1 adresse du
    texte, A2 nombre de caracteres), 10 debut de ligne de sortie, 11 ecrit
    l'entier Si, 12 ecrit le reel Si, 13 ecrit le texte (A1, A2), 14 fin de
    ligne (ecrite dans $OUT), 15 ecrit le caractere Si, 20 lit un
    enregistrement de $IN (Si = 0, ou -1 en fin de fichier), 21 lit un
    entier dans Si, 22 lit un reel dans Si, 30 Si := Si * Sj (entiers),
    31 Si := Si / Sj, 32 Si := MOD(Si, Sj), 33 Si := FLOAT(Si), 34 Si :=
    INT(Si), 35 SQRT, 36 SIN, 37 COS, 38 EXP, 39 ALOG, 40 ATAN, 41 Si :=
    Si ** Sj (reels), 42 (entiers), 43 (reel ** entier), 44 ABS reel,
    45 ABS entier, 46 NINT, 50 Si := SECOND() (temps UC en secondes).

  Ce qui est simule ou absent
  ---------------------------
  - Le temps UC est compte en periodes d'horloge de 12,5 ns (80 MHz)
    d'apres une table approchee, pas le cadencement exact du Cray-1 ;
    l'arithmetique flottante suit le format du Cray-1 (signe, exposant de
    15 bits biaise de 40000 octal, coefficient de 48 bits) mais les
    operations sont calculees par l'hote (arrondi de l'hote ; /HS donne
    l'inverse presque exact).
  - Pas de canaux d'E/S, d'echange (exchange package) ni de plusieurs
    jobs a la fois : les jobs soumis passent l'un apres l'autre.
  - BUILD (bibliotheques de modules relogeables : ignore, note au
    journal), SEGLDR (refuse), les formats de blocs de COS (mots de
    controle BCW/RCW), les unites de bande, les classes de jobs et la
    validation reelle des comptes ne sont pas reproduits ; les mots-cles
    non geres d'une instruction sont acceptes sans effet.
  - Les messages suivent la forme du journal de COS (heure, temps UC,
    origine CSP, USER ou PDM, code PD000 du gestionnaire des jeux
    permanents) mais leur texte est en francais et ne reprend pas les
    numeros de messages de COS.
  - Ecrit de memoire, sans les manuels de COS sous les yeux (les copies
    en ligne n'etaient pas accessibles) : syntaxe et mots-cles suivent
    COS 1.x dans les grandes lignes, pas dans chaque detail.
  - CFT : pas de SUBROUTINE, FUNCTION ni CALL (un seul programme
    principal), FORMAT accepte mais ignore (format libre), pas de COMPLEX,
    DOUBLE PRECISION, CHARACTER ni COMMON.
  - Defauts trouves dans les sources d'origine et corriges ici : CAL.PAS
    (voir la partie 3), CRAYRUN.PAS (adresse des chaines masquee sur 16
    bits, 4096 parcels au plus, entree lue en $200 alors que le code
    commence a la parcel 0, ERR final compte comme une erreur, faute dans
    l'aide) ; OS2PC (voir FpInit et DoDumpJob : constante Int64 typee et
    Copy(...)[K] mal compiles ; ces deux defauts, la boucle For et la
    multiplication de -CCRAY1 sont depuis corriges dans OS2PC, les
    contournements restent et donnent le meme resultat).

  Frontal d'OS2-Zero (fin du fichier) : fenetre de PM (menus Fichier,
  Edition avec copier-coller du presse-papiers, Job, Affichage, Aide ;
  ecran de 80 x 25 dessine avec la police 8 x 16 du VGA (cellules de 7
  points de large : la fenetre tient dans 640 x 480) et recopie par
  GpiDrawBits, minuterie qui fait tourner la station et le processeur par
  tranches) ou, avec /PLEIN, une session plein ecran en mode texte
  (VIOCALLS et KBDCALLS). }

Program CrayCOS;

{$R-,S-,I-}
{$IFNDEF OS2PC}
{$MODE TP}
{$Q-}
{$ENDIF}

{ OS2PM : frontal de Presentation Manager (pas pour le banc d'essai de
  Linux, ni OS2PC -CLINUX32) }
{$IFDEF OS2PC}
{$IFNDEF LINUX}
{$DEFINE OS2PM}
{$ENDIF}
{$ENDIF}

{$IFNDEF OS2PC}
Uses Dos;
{$ENDIF}

{ ==================================================================== }
{ Types, appels au systeme et utilitaires                               }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TWords = Array[0..$3FFFFF] Of Int64;
  PWords = ^TWords;

{$IFDEF OS2PM}
Function DosAllocMem(PP, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(F, D : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Var
  Dummy : LongInt;
  NameZ, NameZ2 : Array[0..511] Of Byte;
  CosRoot : String;        { C:\COS\ (Linux : cosdir/) }
  PathSep : Char;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function I64Str(N : Int64) : String;
Var S : String; Neg : Boolean; D : LongInt;
Begin
  If N = 0 Then
  Begin
    I64Str := '0';
    Exit;
  End;
  Neg := N < 0;
  S := '';
  While N <> 0 Do
  Begin
    D := N Mod 10;
    If D < 0 Then D := -D;
    S := Chr(48 + D) + S;
    N := N Div 10;
  End;
  If Neg Then S := '-' + S;
  I64Str := S;
End;

Function RStr(N, W : LongInt) : String;
Var S : String;
Begin
  S := IStr(N);
  While Length(S) < W Do S := ' ' + S;
  RStr := S;
End;

Function Z2Str(N : LongInt) : String;
Begin
  N := N Mod 100;
  If N < 0 Then N := N + 100;
  Z2Str := Chr(48 + N Div 10) + Chr(48 + N Mod 10);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function TrimR(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function PadR(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; W : LongInt) : String;
Begin
  While Length(S) < W Do S := ' ' + S;
  PadL := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

{ nombre decimal (ou octal suffixe B, comme dans les manuels de Cray) ;
  Ok := False si S n'est pas un nombre }
Function NumVal(S : String; Var Ok : Boolean) : LongInt;
Var K, V, B, D : LongInt; Neg : Boolean;
Begin
  NumVal := 0; Ok := False;
  S := TrimS(S);
  If S = '' Then Exit;
  Neg := False;
  If S[1] = '-' Then Begin Neg := True; Delete(S, 1, 1); End
  Else If S[1] = '+' Then Delete(S, 1, 1);
  If S = '' Then Exit;
  B := 10;
  If (Length(S) > 1) And ((S[Length(S)] = 'B') Or (S[Length(S)] = 'b')) Then
  Begin
    B := 8;
    Delete(S, Length(S), 1);
  End;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    D := Ord(S[K]) - 48;
    If (D < 0) Or (D >= B) Then Exit;
    If V > 200000000 Then Exit;
    V := V * B + D;
  End;
  If Neg Then V := -V;
  NumVal := V;
  Ok := True;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var Ok : Boolean; V : LongInt;
Begin
  V := NumVal(S, Ok);
  If Ok Then SVal := V Else SVal := Def;
End;

{ mot de 64 bits en octal (22 chiffres) ; N chiffres de poids faible }
Function OctN(X : Int64; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do
  Begin
    S := Chr(48 + (X And 7)) + S;
    X := (X Shr 3) And $1FFFFFFFFFFFFFFF;
  End;
  OctN := S;
End;

Function OctW(X : Int64) : String;
Begin
  OctW := OctN(X, 22);
End;

Function OctL(V, N : LongInt) : String;
Begin
  OctL := OctN(Int64(V) And $FFFFFFFF, N);
End;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameZ[K - 1] := Ord(S[K]);
  NameZ[Length(S)] := 0;
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameZ2[K - 1] := Ord(S[K]);
  NameZ2[Length(S)] := 0;
  Z2 := LongInt(@NameZ2);
End;

Function BigMem(N : LongInt) : Pointer;
Var P : Pointer;
{$IFDEF OS2PM}
    A : LongInt;
{$ENDIF}
Begin
  {$IFDEF OS2PM}
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  P := Pointer(A);
  {$ELSE}
  GetMem(P, N);
  {$ENDIF}
  If P <> Nil Then FillChar(P^, N, 0);
  BigMem := P;
End;

Procedure BigFree(P : Pointer; N : LongInt);
Begin
  If P = Nil Then Exit;
  {$IFDEF OS2PM}
  Dummy := DosFreeMem(LongInt(P));
  {$ELSE}
  FreeMem(P, N);
  {$ENDIF}
End;

{ milliseconde de l'horloge du systeme }
Function NowMs : LongInt;
{$IFDEF OS2PM}
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
End;
{$ELSE}
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  NowMs := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + LongInt(C) * 10;
End;
{$ENDIF}

Procedure HostTime(Var Y, Mo, D, H, Mi, S, Cs : LongInt);
{$IFDEF OS2PM}
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  H := B[0]; Mi := B[1]; S := B[2]; Cs := B[3];
  D := B[4]; Mo := B[5]; Y := B[6] Or (B[7] Shl 8);
End;
{$ELSE}
Var A1, A2, A3, A4 : Word;
Begin
  GetDate(A1, A2, A3, A4);
  Y := A1; Mo := A2; D := A3;
  GetTime(A1, A2, A3, A4);
  H := A1; Mi := A2; S := A3; Cs := A4;
End;
{$ENDIF}

Function DateStr : String;
Var Y, Mo, D, H, Mi, S, Cs : LongInt;
Begin
  HostTime(Y, Mo, D, H, Mi, S, Cs);
  DateStr := Z2Str(Mo) + '/' + Z2Str(D) + '/' + Z2Str(Y);
End;

Function TimeStr : String;
Var Y, Mo, D, H, Mi, S, Cs : LongInt;
Begin
  HostTime(Y, Mo, D, H, Mi, S, Cs);
  TimeStr := Z2Str(H) + ':' + Z2Str(Mi) + ':' + Z2Str(S);
End;

{ jour julien simple (jours depuis 2000) pour les dates de retention }
Function DayNum : LongInt;
Var Y, Mo, D, H, Mi, S, Cs : LongInt;
Begin
  HostTime(Y, Mo, D, H, Mi, S, Cs);
  DayNum := (Y - 2000) * 372 + (Mo - 1) * 31 + D;
End;

Procedure HMkDir(N : String);
Begin
  {$IFDEF OS2PM}
  Dummy := DosCreateDir(Z(N), 0);
  {$ELSE}
  MkDir(N);
  If IOResult <> 0 Then ;
  {$ENDIF}
End;

Function FileExistsH(N : String) : Boolean;
Var F : File;
Begin
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then ;
    FileExistsH := True;
  End
  Else FileExistsH := False;
End;

Procedure EraseH(N : String);
Var F : File;
Begin
  Assign(F, N);
  Erase(F);
  If IOResult <> 0 Then ;
End;

{ nom de fichier de l'utilisateur : relatif a C:\COS s'il n'a pas de
  lecteur ni de chemin }
Function UserPath(N : String) : String;
Begin
  {$IFDEF OS2PM}
  If (Pos(':', N) = 0) And (Copy(N, 1, 1) <> '\') Then N := CosRoot + N;
  {$ELSE}
  If (Copy(N, 1, 1) <> '/') And (Copy(N, 1, 2) <> './') Then N := CosRoot + N;
  {$ENDIF}
  UserPath := N;
End;

{ ---------------------------------------------------- journal (COM1) }

Procedure ComOut(S : String);
{$IFDEF OS2PM}
Var I, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    asm
      mov dx,3FDh
      mov ecx,100000
    @w:
      in al,dx
      test al,20h
      jnz @ok
      dec ecx
      jnz @w
    @ok:
      mov dx,3F8h
      mov eax,C
      out dx,al
    end;
  End;
End;
{$ELSE}
Begin
  WriteLn(S);
End;
{$ENDIF}

{ ==================================================================== }
{ Terminal : ecran de 80 x 25 et clavier                                }
{ ==================================================================== }

Const
  TCols = 80; TRows = 25;

Var
  Scr : Array[0..TCols * TRows - 1] Of Byte;
  CurX, CurY : LongInt;
  RowDirty : Array[0..TRows - 1] Of Boolean;
  ScrDirty, BellReq, QuitReq : Boolean;
  TrOn : Boolean;                  { transcription (mode /TEST) }
  TrLine : String;
  KQ : Array[0..1023] Of Byte;     { file du clavier }
  KQH, KQT : LongInt;

Procedure TermDirtyAll;
Var I : LongInt;
Begin
  For I := 0 To TRows - 1 Do RowDirty[I] := True;
  ScrDirty := True;
End;

Procedure TermClear;
Begin
  FillChar(Scr, SizeOf(Scr), 32);
  CurX := 0; CurY := 0;
  TermDirtyAll;
End;

Procedure TrFlush;
Begin
  If TrOn Then
  Begin
    ComOut(TrLine);
    TrLine := '';
  End;
End;

Procedure TermLF;
Begin
  If TrOn Then TrFlush;
  Inc(CurY);
  If CurY >= TRows Then
  Begin
    CurY := TRows - 1;
    Move(Scr[TCols], Scr[0], TCols * (TRows - 1));
    FillChar(Scr[TCols * (TRows - 1)], TCols, 32);
    TermDirtyAll;
  End;
End;

Procedure TermPut(C : LongInt);
Begin
  C := C And $FF;
  RowDirty[CurY] := True;
  ScrDirty := True;
  Case C Of
    7 : BellReq := True;
    8 : If CurX > 0 Then
        Begin
          Dec(CurX);
          If TrOn And (Length(TrLine) > 0) Then Delete(TrLine, Length(TrLine), 1);
        End;
    10 : TermLF;
    12 : TermClear;
    13 : CurX := 0;
  Else
    If C >= 32 Then
    Begin
      If TrOn Then TrLine := TrLine + Chr(C);
      Scr[CurY * TCols + CurX] := C;
      Inc(CurX);
      If CurX >= TCols Then
      Begin
        CurX := 0;
        TermLF;
      End;
    End;
  End;
  RowDirty[CurY] := True;
End;

Procedure TermStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TermPut(Ord(S[K]));
End;

Procedure TermLn(S : String);
Begin
  TermStr(S);
  TermPut(13);
  TermPut(10);
End;

Procedure KeyPut(C : LongInt);
Var N : LongInt;
Begin
  N := (KQT + 1) And 1023;
  If N = KQH Then Exit;
  KQ[KQT] := C And $FF;
  KQT := N;
End;

Function KeyCount : LongInt;
Begin
  KeyCount := (KQT - KQH) And 1023;
End;

Function KeyGet : LongInt;
Begin
  If KQH = KQT Then
  Begin
    KeyGet := -1;
    Exit;
  End;
  KeyGet := KQ[KQH];
  KQH := (KQH + 1) And 1023;
End;

{ ==================================================================== }
{ Journal du job ($LOG) et comptabilite                                 }
{ ==================================================================== }

Const
  MaxLog = 1500;

Var
  LogL : Array[0..MaxLog - 1] Of String[120];
  LogN : LongInt;
  LogEcho : Boolean;               { station : messages affiches aussi }
  LogStmt : Boolean;               { ECHO : instructions au journal }
  LogQuiet : Boolean;              { ligne suivante : pas a la station }
  CpuClk : Int64;                  { periodes d'horloge du job }
  CspSteps : LongInt;
  Interactive : Boolean;           { job tape a la station }

{ temps UC du job (secondes, 4 decimales) }
Function CpuStr : String;
Var Us : Int64; S : String; W, F : LongInt;
Begin
  { 1 periode = 12,5 ns ; plus 0,1 ms par instruction de controle }
  Us := (CpuClk Div 80) + Int64(CspSteps) * 100;
  W := Us Div 1000000;
  F := (Us Mod 1000000) Div 100;
  S := IStr(F);
  While Length(S) < 4 Do S := '0' + S;
  CpuStr := IStr(W) + '.' + S;
End;

Procedure LogClear;
Begin
  LogN := 0;
End;

{ une ligne du journal : heure, temps UC, origine, message }
Procedure LogMsg(Org, S : String);
Var L : String;
Begin
  L := ' ' + TimeStr + ' ' + PadL(CpuStr, 8) + ' ' + PadR(Org, 6) + ' ' + S;
  If Length(L) > 120 Then L := Copy(L, 1, 120);
  If LogN < MaxLog Then
  Begin
    LogL[LogN] := L;
    Inc(LogN);
  End;
  If LogEcho And Interactive And Not LogQuiet Then TermLn(' ' + PadR(Org, 6) + S);
  LogQuiet := False;
End;

{ ==================================================================== }
{ Jeux de donnees locaux (datasets)                                     }
{ ==================================================================== }
{ Un jeu de donnees est une suite d'elements dans un tampon : 1 =
  enregistrement (longueur sur 3 octets puis les octets), 2 = fin de
  fichier ; la fin du tampon est la fin du jeu (EOD). Pos est la position
  courante (octet). Texte : un enregistrement par ligne. Image absolue :
  un enregistrement binaire. }

Const
  MaxDS = 48;
  DS_OK = 0; DS_EOF = 1; DS_EOD = 2;

Type
  TDs = Record
    Used : Boolean;
    Name : String[15];
    Buf : PBytes;
    Cap, Len, Pos : LongInt;
    Perm : LongInt;                { index du catalogue (ACCESS/SAVE), -1 }
    PermW, PermM : Boolean;        { droits d'ecriture, de maintenance }
  End;

Var
  DS : Array[0..MaxDS - 1] Of TDs;
  RecBuf : Array[0..65535] Of Byte;  { dernier enregistrement lu (texte) }
  RecLen : LongInt;
  SectMoved : LongInt;               { secteurs de 512 mots deplaces }
  OutEcho : Boolean;                 { $OUT affiche aussi a la station }

Function DsFind(N : String) : LongInt;
Var I : LongInt;
Begin
  DsFind := -1;
  N := UpStr(N);
  For I := 0 To MaxDS - 1 Do
    If DS[I].Used And (DS[I].Name = N) Then
    Begin
      DsFind := I;
      Exit;
    End;
End;

Procedure DsFreeBuf(I : LongInt);
Begin
  If DS[I].Buf <> Nil Then BigFree(DS[I].Buf, DS[I].Cap);
  DS[I].Buf := Nil;
  DS[I].Cap := 0; DS[I].Len := 0; DS[I].Pos := 0;
End;

Procedure DsRelease(I : LongInt);
Begin
  If (I < 0) Or (I >= MaxDS) Then Exit;
  If Not DS[I].Used Then Exit;
  DsFreeBuf(I);
  DS[I].Used := False;
End;

{ cree (ou vide) le jeu de donnees local N }
Function DsCreate(N : String) : LongInt;
Var I : LongInt;
Begin
  N := UpStr(N);
  I := DsFind(N);
  If I >= 0 Then
  Begin
    DsFreeBuf(I);
    DS[I].Perm := -1;
    DsCreate := I;
    Exit;
  End;
  DsCreate := -1;
  For I := 0 To MaxDS - 1 Do
    If Not DS[I].Used Then
    Begin
      DS[I].Used := True;
      DS[I].Name := N;
      DS[I].Buf := Nil; DS[I].Cap := 0; DS[I].Len := 0; DS[I].Pos := 0;
      DS[I].Perm := -1; DS[I].PermW := True; DS[I].PermM := True;
      DsCreate := I;
      Exit;
    End;
End;

{ trouve N ou le cree (un programme qui ecrit dans un jeu inconnu le cree,
  comme COS) }
Function DsGet(N : String) : LongInt;
Var I : LongInt;
Begin
  I := DsFind(N);
  If I < 0 Then I := DsCreate(N);
  DsGet := I;
End;

Function DsNeed(I, N : LongInt) : Boolean;
Var NC : LongInt; NB : PBytes;
Begin
  DsNeed := True;
  If DS[I].Len + N <= DS[I].Cap Then Exit;
  NC := DS[I].Cap * 2;
  If NC < 4096 Then NC := 4096;
  While NC < DS[I].Len + N Do NC := NC * 2;
  NB := BigMem(NC);
  If NB = Nil Then
  Begin
    DsNeed := False;
    Exit;
  End;
  If DS[I].Len > 0 Then Move(DS[I].Buf^[0], NB^[0], DS[I].Len);
  If DS[I].Buf <> Nil Then BigFree(DS[I].Buf, DS[I].Cap);
  DS[I].Buf := NB;
  DS[I].Cap := NC;
End;

Procedure DsRewind(I : LongInt);
Begin
  If I >= 0 Then DS[I].Pos := 0;
End;

{ ecrit un enregistrement a la position courante (ce qui suit est perdu,
  comme sur une bande) }
Procedure DsWriteRaw(I : LongInt; Var B; N : LongInt);
Var P : LongInt; Q : PBytes;
Begin
  If I < 0 Then Exit;
  DS[I].Len := DS[I].Pos;
  If Not DsNeed(I, N + 4) Then Exit;
  P := DS[I].Len;
  DS[I].Buf^[P] := 1;
  DS[I].Buf^[P + 1] := N And 255;
  DS[I].Buf^[P + 2] := (N Shr 8) And 255;
  DS[I].Buf^[P + 3] := (N Shr 16) And 255;
  Q := @B;
  If N > 0 Then Move(Q^[0], DS[I].Buf^[P + 4], N);
  DS[I].Len := P + 4 + N;
  DS[I].Pos := DS[I].Len;
End;

Procedure DsWriteLn(I : LongInt; S : String);
Begin
  If I < 0 Then Exit;
  DsWriteRaw(I, S[1], Length(S));
  If OutEcho And (DS[I].Name = '$OUT') Then TermLn(S);
End;

Procedure DsWriteEOF(I : LongInt);
Begin
  If I < 0 Then Exit;
  DS[I].Len := DS[I].Pos;
  If Not DsNeed(I, 1) Then Exit;
  DS[I].Buf^[DS[I].Len] := 2;
  Inc(DS[I].Len);
  DS[I].Pos := DS[I].Len;
End;

{ longueur de l'element a la position P (enregistrement), -1 : EOF }
Function DsItemLen(I, P : LongInt) : LongInt;
Begin
  If DS[I].Buf^[P] = 2 Then DsItemLen := -1
  Else DsItemLen := DS[I].Buf^[P + 1] Or (DS[I].Buf^[P + 2] Shl 8) Or (DS[I].Buf^[P + 3] Shl 16);
End;

Function DsItemSize(I, P : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := DsItemLen(I, P);
  If L < 0 Then DsItemSize := 1 Else DsItemSize := L + 4;
End;

{ lit l'enregistrement suivant dans RecBuf ; DS_EOF (fin de fichier,
  passee) ou DS_EOD (rien) }
Function DsReadRec(I : LongInt) : LongInt;
Var P, L : LongInt;
Begin
  RecLen := 0;
  DsReadRec := DS_EOD;
  If I < 0 Then Exit;
  P := DS[I].Pos;
  If P >= DS[I].Len Then Exit;
  L := DsItemLen(I, P);
  If L < 0 Then
  Begin
    DS[I].Pos := P + 1;
    DsReadRec := DS_EOF;
    Exit;
  End;
  RecLen := MinL(L, SizeOf(RecBuf));
  If RecLen > 0 Then Move(DS[I].Buf^[P + 4], RecBuf[0], RecLen);
  DS[I].Pos := P + 4 + L;
  DsReadRec := DS_OK;
End;

Function RecStr : String;
Var S : String; N : LongInt;
Begin
  N := MinL(RecLen, 255);
  S[0] := Chr(N);
  If N > 0 Then Move(RecBuf[0], S[1], N);
  RecStr := S;
End;

{ nombre d'enregistrements et de fichiers (AUDIT, STATUS) }
Procedure DsCount(I : LongInt; Var NR, NF : LongInt);
Var P : LongInt;
Begin
  NR := 0; NF := 0;
  P := 0;
  While P < DS[I].Len Do
  Begin
    If DS[I].Buf^[P] = 2 Then Inc(NF) Else Inc(NR);
    P := P + DsItemSize(I, P);
  End;
End;

{ secteurs de 512 mots (4096 octets) occupes }
Function DsSectors(I : LongInt) : LongInt;
Begin
  DsSectors := (DS[I].Len + 4095) Div 4096;
  If DS[I].Len = 0 Then DsSectors := 0;
End;

{ SKIPR : N enregistrements (negatif : en arriere), sans franchir une fin
  de fichier ; rend le nombre saute }
Function DsSkipR(I, N : LongInt) : LongInt;
Var K, P, Q, R : LongInt;
Begin
  K := 0;
  If N >= 0 Then
  Begin
    While (K < N) And (DS[I].Pos < DS[I].Len) And (DS[I].Buf^[DS[I].Pos] = 1) Do
    Begin
      DS[I].Pos := DS[I].Pos + DsItemSize(I, DS[I].Pos);
      Inc(K);
    End;
  End
  Else
  Begin
    { en arriere : recompter depuis le debut }
    While K < -N Do
    Begin
      P := 0; Q := -1; R := -1;
      While P < DS[I].Pos Do
      Begin
        R := Q; Q := P;
        P := P + DsItemSize(I, P);
      End;
      If (Q < 0) Or (DS[I].Buf^[Q] = 2) Then Break;
      DS[I].Pos := Q;
      Inc(K);
    End;
  End;
  DsSkipR := K;
End;

{ SKIPF : N fichiers (apres leur fin de fichier) }
Function DsSkipF(I, N : LongInt) : LongInt;
Var K, P, Last : LongInt;
Begin
  K := 0;
  If N >= 0 Then
  Begin
    While (K < N) And (DS[I].Pos < DS[I].Len) Do
    Begin
      If DS[I].Buf^[DS[I].Pos] = 2 Then Inc(K);
      DS[I].Pos := DS[I].Pos + DsItemSize(I, DS[I].Pos);
    End;
  End
  Else
  Begin
    { en arriere : au debut du fichier courant, puis des precedents }
    While K <= -N Do
    Begin
      P := 0; Last := 0;
      While P < DS[I].Pos Do
      Begin
        If DS[I].Buf^[P] = 2 Then
          If P + 1 < DS[I].Pos Then Last := P + 1;
        P := P + DsItemSize(I, P);
      End;
      DS[I].Pos := Last;
      If Last = 0 Then Break;
      Inc(K);
      If K <= -N Then DS[I].Pos := Last - 1;
    End;
    K := -N;
  End;
  DsSkipF := K;
End;

{ copie le jeu I dans J (tout le contenu, positions au debut) }
Procedure DsCopyAll(I, J : LongInt);
Begin
  DsFreeBuf(J);
  If DS[I].Len = 0 Then Exit;
  If Not DsNeed(J, DS[I].Len) Then Exit;
  Move(DS[I].Buf^[0], DS[J].Buf^[0], DS[I].Len);
  DS[J].Len := DS[I].Len;
  DS[J].Pos := 0;
End;

{ copie les elements de I (depuis sa position) vers J jusqu'a N
  enregistrements (Mode 0), N fichiers (Mode 1) ou la fin (Mode 2) ;
  rend le nombre d'enregistrements copies }
Function DsCopy(I, J, N, Mode : LongInt) : LongInt;
Var K, F, L, P : LongInt;
Begin
  K := 0; F := 0;
  While DS[I].Pos < DS[I].Len Do
  Begin
    P := DS[I].Pos;
    L := DsItemLen(I, P);
    If L < 0 Then
    Begin
      If Mode = 0 Then Break;
      DS[I].Pos := P + 1;
      DsWriteEOF(J);
      Inc(F);
      If (Mode = 1) And (F >= N) Then Break;
    End
    Else
    Begin
      If (Mode = 0) And (K >= N) Then Break;
      If DsNeed(J, L + 4) Then
      Begin
        DS[J].Len := DS[J].Pos;
        Move(DS[I].Buf^[P], DS[J].Buf^[DS[J].Len], L + 4);
        DS[J].Len := DS[J].Len + L + 4;
        DS[J].Pos := DS[J].Len;
      End;
      DS[I].Pos := P + 4 + L;
      Inc(K);
      If OutEcho And (DS[J].Name = '$OUT') Then
      Begin
        RecLen := MinL(L, 255);
        Move(DS[I].Buf^[P + 4], RecBuf[0], RecLen);
        TermLn(RecStr);
      End;
    End;
  End;
  SectMoved := SectMoved + (K Div 8) + 1;
  DsCopy := K;
End;

{ lit un fichier d'OS2-Zero dans le jeu I : texte (une ligne par
  enregistrement) ou, s'il commence par 'CRAY-1' ou si Bin, un seul
  enregistrement binaire }
Function DsLoadFile(I : LongInt; N : String; Bin : Boolean) : Boolean;
Var F : File; Sz, Got, K, St : LongInt; B : PBytes; S : String;
Begin
  DsLoadFile := False;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  If Sz > 16000000 Then
  Begin
    Close(F);
    Exit;
  End;
  B := BigMem(Sz + 8);
  If B = Nil Then
  Begin
    Close(F);
    Exit;
  End;
  Got := 0;
  If Sz > 0 Then BlockRead(F, B^[0], Sz, Got);
  Close(F);
  If IOResult <> 0 Then ;
  DsFreeBuf(I);
  If (Got >= 6) And (B^[0] = Ord('C')) And (B^[1] = Ord('R')) And (B^[2] = Ord('A')) And
     (B^[3] = Ord('Y')) And (B^[4] = Ord('-')) And (B^[5] = Ord('1')) Then Bin := True;
  If Bin Then DsWriteRaw(I, B^[0], Got)
  Else
  Begin
    St := 0;
    K := 0;
    While K < Got Do
    Begin
      If B^[K] = 10 Then
      Begin
        S := '';
        While (St < K) And (Length(S) < 250) Do
        Begin
          If (B^[St] <> 13) And (B^[St] <> 26) Then
          Begin
            If B^[St] = 9 Then S := S + ' ' Else S := S + Chr(B^[St]);
          End;
          Inc(St);
        End;
        If UpStr(TrimS(S)) = '/EOF' Then DsWriteEOF(I) Else DsWriteLn(I, S);
        St := K + 1;
      End;
      Inc(K);
    End;
    If St < Got Then
    Begin
      S := '';
      While (St < Got) And (Length(S) < 250) Do
      Begin
        If (B^[St] <> 13) And (B^[St] <> 26) Then S := S + Chr(B^[St]);
        Inc(St);
      End;
      If UpStr(TrimS(S)) = '/EOF' Then DsWriteEOF(I) Else If S <> '' Then DsWriteLn(I, S);
    End;
  End;
  BigFree(B, Sz + 8);
  DS[I].Pos := 0;
  DsLoadFile := True;
End;

{ ecrit le jeu I dans un fichier d'OS2-Zero : texte (fins de fichier en
  /EOF) ou le premier enregistrement binaire s'il s'agit d'une image }
Function DsSaveText(I : LongInt; N : String) : Boolean;
Var F : File; P, L, W : LongInt; CrLf : Array[0..1] Of Byte; T : String;
Begin
  DsSaveText := False;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  CrLf[0] := 13; CrLf[1] := 10;
  P := 0;
  If (DS[I].Len > 10) And (DS[I].Buf^[0] = 1) And (DS[I].Buf^[4] = Ord('C')) And (DS[I].Buf^[5] = Ord('R')) And
     (DS[I].Buf^[8] = Ord('-')) Then
  Begin
    L := DsItemLen(I, 0);
    BlockWrite(F, DS[I].Buf^[4], L, W);
  End
  Else
    While P < DS[I].Len Do
    Begin
      L := DsItemLen(I, P);
      If L < 0 Then
      Begin
        If P + 1 < DS[I].Len Then
        Begin
          T := '/EOF';
          BlockWrite(F, T[1], 4, W);
          BlockWrite(F, CrLf, 2, W);
        End;
      End
      Else
      Begin
        If L > 0 Then BlockWrite(F, DS[I].Buf^[P + 4], L, W);
        BlockWrite(F, CrLf, 2, W);
      End;
      P := P + DsItemSize(I, P);
    End;
  Close(F);
  DsSaveText := IOResult = 0;
End;

{ tampon brut (catalogue des jeux permanents) }
Function DsSaveRaw(I : LongInt; N : String) : Boolean;
Var F : File; W : LongInt;
Begin
  DsSaveRaw := False;
  Assign(F, N);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  W := 0;
  If DS[I].Len > 0 Then BlockWrite(F, DS[I].Buf^[0], DS[I].Len, W);
  Close(F);
  DsSaveRaw := (IOResult = 0) And (W = DS[I].Len);
End;

Function DsLoadRaw(I : LongInt; N : String) : Boolean;
Var F : File; Sz, Got : LongInt;
Begin
  DsLoadRaw := False;
  Assign(F, N);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  DsFreeBuf(I);
  If Sz > 0 Then
  Begin
    If Not DsNeed(I, Sz) Then
    Begin
      Close(F);
      Exit;
    End;
    Got := 0;
    BlockRead(F, DS[I].Buf^[0], Sz, Got);
    DS[I].Len := Got;
  End;
  Close(F);
  If IOResult <> 0 Then ;
  DS[I].Pos := 0;
  DsLoadRaw := True;
End;

{ ==================================================================== }
{ Catalogue des jeux de donnees permanents (C:\COS\PDS)                 }
{ ==================================================================== }

Const
  MaxPds = 400;

Type
  TPds = Record
    Pdn : String[15];
    Id : String[8];
    Own : String[15];
    Ed, Rt, Created, Accessed, NAcc, Size, FileNo : LongInt;
    RPw, WPw, MPw : String[8];
    Pam : String[2];               { N, R, W, M : acces public }
    Text : String[40];
    Perm : String[80];             { PERMIT : USER:MODE;... }
  End;

Var
  Pds : Array[0..MaxPds - 1] Of TPds;
  PdsN, PdsNextFile : LongInt;

Function PdsDir : String;
Begin
  PdsDir := CosRoot + 'PDS' + PathSep;
End;

Function PdsFile(No : LongInt) : String;
Var S : String;
Begin
  S := IStr(No);
  While Length(S) < 5 Do S := '0' + S;
  PdsFile := PdsDir + 'P' + S + '.DAT';
End;

Function Field(Var S : String) : String;
Var P : LongInt;
Begin
  P := Pos('|', S);
  If P = 0 Then
  Begin
    Field := S;
    S := '';
  End
  Else
  Begin
    Field := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  End;
End;

Procedure PdsLoad;
Var F : Text; S : String;
Begin
  PdsN := 0; PdsNextFile := 1;
  Assign(F, PdsDir + 'CATALOG.TXT');
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) And (PdsN < MaxPds) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    If (S = '') Or (S[1] = '#') Then Continue;
    With Pds[PdsN] Do
    Begin
      Pdn := Field(S); Id := Field(S); Own := Field(S);
      Ed := SVal(Field(S), 1); Rt := SVal(Field(S), 45);
      Created := SVal(Field(S), 0); Accessed := SVal(Field(S), 0);
      NAcc := SVal(Field(S), 0); Size := SVal(Field(S), 0); FileNo := SVal(Field(S), 0);
      RPw := Field(S); WPw := Field(S); MPw := Field(S); Pam := Field(S);
      Text := Field(S); Perm := Field(S);
      If FileNo >= PdsNextFile Then PdsNextFile := FileNo + 1;
    End;
    Inc(PdsN);
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure PdsStore;
Var F : Text; K : LongInt;
Begin
  Assign(F, PdsDir + 'CATALOG.TXT');
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '# Catalogue des jeux de donnees permanents de COS (OS2-Zero)');
  WriteLn(F, '# PDN|ID|OWN|ED|RT|CREATION|ACCES|NACCES|OCTETS|FICHIER|R|W|M|PAM|TEXT|PERMIT');
  For K := 0 To PdsN - 1 Do
    With Pds[K] Do
      WriteLn(F, Pdn, '|', Id, '|', Own, '|', Ed, '|', Rt, '|', Created, '|', Accessed, '|', NAcc, '|', Size, '|',
              FileNo, '|', RPw, '|', WPw, '|', MPw, '|', Pam, '|', Text, '|', Perm);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ edition ED (0 = la plus haute) de PDN/ID/OWN ; -1 si absente }
Function PdsFind(Pdn, Id, Own : String; Ed : LongInt) : LongInt;
Var K, Best : LongInt;
Begin
  Best := -1;
  For K := 0 To PdsN - 1 Do
    If (Pds[K].Pdn = Pdn) And (Pds[K].Id = Id) And (Pds[K].Own = Own) Then
    Begin
      If Ed > 0 Then
      Begin
        If Pds[K].Ed = Ed Then
        Begin
          PdsFind := K;
          Exit;
        End;
      End
      Else If (Best < 0) Or (Pds[K].Ed > Pds[Best].Ed) Then Best := K;
    End;
  PdsFind := Best;
End;

Function PdsMaxEd(Pdn, Id, Own : String) : LongInt;
Var K : LongInt;
Begin
  K := PdsFind(Pdn, Id, Own, 0);
  If K < 0 Then PdsMaxEd := 0 Else PdsMaxEd := Pds[K].Ed;
End;

Procedure PdsRemove(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= PdsN) Then Exit;
  EraseH(PdsFile(Pds[K].FileNo));
  For J := K To PdsN - 2 Do Pds[J] := Pds[J + 1];
  Dec(PdsN);
End;

{ retention : les editions expirees (RT jours sans acces) sont retirees
  au demarrage, comme le ferait l'operateur avec la purge de COS }
Procedure PdsExpire;
Var K, D : LongInt; Ch : Boolean;
Begin
  D := DayNum;
  Ch := False;
  K := 0;
  While K < PdsN Do
  Begin
    If (Pds[K].Rt > 0) And (D - Pds[K].Accessed > Pds[K].Rt) Then
    Begin
      PdsRemove(K);
      Ch := True;
    End
    Else Inc(K);
  End;
  If Ch Then PdsStore;
End;

{ comptes des utilisateurs : USERS.TXT (US|UPW|AC) }
Const
  MaxUsers = 64;

Var
  UsrN : LongInt;
  UsrName : Array[0..MaxUsers - 1] Of String[15];
  UsrPw : Array[0..MaxUsers - 1] Of String[15];
  UsrAc : Array[0..MaxUsers - 1] Of String[15];

Procedure UsersLoad;
Var F : Text; S : String;
Begin
  UsrN := 0;
  Assign(F, PdsDir + 'USERS.TXT');
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) And (UsrN < MaxUsers) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    If (S = '') Or (S[1] = '#') Then Continue;
    UsrName[UsrN] := Field(S); UsrPw[UsrN] := Field(S); UsrAc[UsrN] := Field(S);
    Inc(UsrN);
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure UsersStore;
Var F : Text; K : LongInt;
Begin
  Assign(F, PdsDir + 'USERS.TXT');
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '# Utilisateurs de COS (OS2-Zero) : US|UPW|AC');
  For K := 0 To UsrN - 1 Do WriteLn(F, UsrName[K], '|', UsrPw[K], '|', UsrAc[K]);
  Close(F);
  If IOResult <> 0 Then ;
End;

Function UsrFind(U : String) : LongInt;
Var K : LongInt;
Begin
  UsrFind := -1;
  For K := 0 To UsrN - 1 Do
    If UsrName[K] = U Then
    Begin
      UsrFind := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Virgule flottante du Cray-1                                           }
{ ==================================================================== }
{ Mot flottant : bit 63 signe, bits 62-48 exposant biaise de 40000 octal
  (16384), bits 47-0 coefficient (fraction, virgule a gauche du bit 47,
  normalise : bit 47 a 1). Valeur = coefficient / 2^48 * 2^(exp-16384).
  Les operations passent par une mantisse de l'hote (Double dans
  [0,5 ; 1[) et un exposant entier separe : jamais de debordement de
  l'hote (les exceptions du x87 ne sont pas masquees dans OS2PC). }

Const
  Coef48 = $FFFFFFFFFFFF;
  Two24 = 16777216.0;
  Two48 = 281474976710656.0;

Var
  { bit de signe : variable posee par FpInit (le typed const Int64
    -9223372036854775807 - 1 est mal initialise par OS2PC) }
  SignBit : Int64;
  P2Tab : Array[0..64] Of Double;   { 2^-n }
  FpErr : Boolean;                  { debordement ou division par zero }

Procedure FpInit;
Var K : LongInt;
Begin
  SignBit := 1;
  SignBit := SignBit Shl 63;
  P2Tab[0] := 1.0;
  For K := 1 To 64 Do P2Tab[K] := P2Tab[K - 1] * 0.5;
End;

{ 2^N pour N entier (borne a +-1000) }
Function P2(N : LongInt) : Double;
Var R : Double;
Begin
  If N > 1000 Then N := 1000;
  If N < -1000 Then
  Begin
    P2 := 0.0;
    Exit;
  End;
  R := 1.0;
  While N >= 32 Do Begin R := R * 4294967296.0; N := N - 32; End;
  While N <= -32 Do Begin R := R * 2.3283064365386963E-10; N := N + 32; End;
  While N > 0 Do Begin R := R * 2.0; Dec(N); End;
  While N < 0 Do Begin R := R * 0.5; Inc(N); End;
  P2 := R;
End;

Procedure FUnp(X : Int64; Var M : Double; Var E : LongInt);
Var C : Int64;
Begin
  C := X And Coef48;
  If C = 0 Then
  Begin
    M := 0.0; E := 0;
    Exit;
  End;
  E := LongInt((X Shr 48) And $7FFF) - 16384;
  M := (C Shr 24) * 5.9604644775390625E-8 + (C And $FFFFFF) * 3.5527136788005009E-15;
  If X < 0 Then M := -M;
End;

Function FPack(M : Double; E : LongInt) : Int64;
Var A, R : Double; Neg : Boolean; Hi, Lo, Ex : LongInt; C : Int64;
Begin
  If M = 0.0 Then
  Begin
    FPack := 0;
    Exit;
  End;
  Neg := M < 0.0;
  If Neg Then A := -M Else A := M;
  While A >= 4294967296.0 Do Begin A := A * 2.3283064365386963E-10; E := E + 32; End;
  While A < 2.3283064365386963E-10 Do Begin A := A * 4294967296.0; E := E - 32; End;
  While A >= 1.0 Do Begin A := A * 0.5; Inc(E); End;
  While A < 0.5 Do Begin A := A * 2.0; Dec(E); End;
  R := A * Two24;
  Hi := Trunc(R);
  R := (R - Hi) * Two24;
  Lo := Trunc(R);
  If Lo > $FFFFFF Then Lo := $FFFFFF;
  If Hi > $FFFFFF Then Hi := $FFFFFF;
  Ex := E + 16384;
  If Ex < 0 Then
  Begin
    FPack := 0;
    Exit;
  End;
  If Ex > 32767 Then
  Begin
    FpErr := True;
    Ex := 32767;
  End;
  C := (Int64(Ex) Shl 48) Or (Int64(Hi) Shl 24) Or Int64(Lo);
  If Neg Then C := C Or SignBit;
  FPack := C;
End;

Function FAdd(X, Y : Int64) : Int64;
Var Ma, Mb : Double; Ea, Eb, D : LongInt;
Begin
  FUnp(X, Ma, Ea); FUnp(Y, Mb, Eb);
  If Ma = 0.0 Then Begin FAdd := FPack(Mb, Eb); Exit; End;
  If Mb = 0.0 Then Begin FAdd := FPack(Ma, Ea); Exit; End;
  If Ea >= Eb Then
  Begin
    D := Ea - Eb;
    If D > 64 Then FAdd := FPack(Ma, Ea) Else FAdd := FPack(Ma + Mb * P2Tab[D], Ea);
  End
  Else
  Begin
    D := Eb - Ea;
    If D > 64 Then FAdd := FPack(Mb, Eb) Else FAdd := FPack(Mb + Ma * P2Tab[D], Eb);
  End;
End;

Function FNeg(X : Int64) : Int64;
Begin
  If (X And Coef48) = 0 Then FNeg := 0 Else FNeg := X Xor SignBit;
End;

Function FMul(X, Y : Int64) : Int64;
Var Ma, Mb : Double; Ea, Eb : LongInt;
Begin
  FUnp(X, Ma, Ea); FUnp(Y, Mb, Eb);
  If (Ma = 0.0) Or (Mb = 0.0) Then FMul := 0 Else FMul := FPack(Ma * Mb, Ea + Eb);
End;

{ approximation de l'inverse (070 et 174) }
Function FRecip(X : Int64) : Int64;
Var M : Double; E : LongInt;
Begin
  FUnp(X, M, E);
  If M = 0.0 Then
  Begin
    FpErr := True;
    FRecip := (Int64(32767) Shl 48) Or $800000000000;
    Exit;
  End;
  FRecip := FPack(1.0 / M, -E);
End;

{ iteration de l'inverse (067 et 166/167) : 2 - X * Y }
Function FRecIt(X, Y : Int64) : Int64;
Var Ma, Mb, V : Double; Ea, Eb, E : LongInt;
Begin
  FUnp(X, Ma, Ea); FUnp(Y, Mb, Eb);
  If (Ma = 0.0) Or (Mb = 0.0) Then
  Begin
    FRecIt := FPack(2.0, 0);
    Exit;
  End;
  V := Ma * Mb; E := Ea + Eb;
  If E > 60 Then FRecIt := FPack(-V, E)
  Else If E < -60 Then FRecIt := FPack(2.0, 0)
  Else FRecIt := FPack(2.0 - V * P2(E), 0);
End;

{ flottant du Cray -> Double de l'hote (borne) }
Function CrayToD(X : Int64) : Double;
Var M : Double; E : LongInt;
Begin
  FUnp(X, M, E);
  If M = 0.0 Then CrayToD := 0.0
  Else If E > 1000 Then
  Begin
    If M < 0 Then CrayToD := -1.0E300 Else CrayToD := 1.0E300;
  End
  Else If E < -1000 Then CrayToD := 0.0
  Else CrayToD := M * P2(E);
End;

Function DToCray(D : Double) : Int64;
Begin
  DToCray := FPack(D, 0);
End;

{ entier -> flottant et flottant -> entier (tronque) }
Function I2F(N : Int64) : Int64;
Var D : Double;
Begin
  D := N;
  I2F := FPack(D, 0);
End;

Function F2I(X : Int64) : Int64;
Var C, V : Int64; E : LongInt;
Begin
  C := X And Coef48;
  E := LongInt((X Shr 48) And $7FFF) - 16384;
  If (C = 0) Or (E <= 0) Then
  Begin
    F2I := 0;
    Exit;
  End;
  If E > 62 Then
  Begin
    FpErr := True;
    V := $7FFFFFFFFFFFFFFF;
  End
  Else If E >= 48 Then V := C Shl (E - 48)
  Else V := C Shr (48 - E);
  If X < 0 Then V := -V;
  F2I := V;
End;

{ Double -> Int64 sans Trunc 64 bits (Trunc rend un LongInt en mode TP
  d'OS2PC) }
Function D2I64(D : Double) : Int64;
Var A, R : Double; P2_, P1, P0 : LongInt; V : Int64; Neg : Boolean;
Begin
  Neg := D < 0.0;
  If Neg Then A := -D Else A := D;
  If A >= 9.2E18 Then
  Begin
    FpErr := True;
    V := $7FFFFFFFFFFFFFFF;
  End
  Else
  Begin
    P2_ := Trunc(A / Two48);
    R := A - P2_ * Two48;
    P1 := Trunc(R / Two24);
    R := R - P1 * Two24;
    If R < 0 Then R := 0;
    P0 := Trunc(R);
    V := (Int64(P2_) Shl 48) + (Int64(P1) Shl 24) + P0;
  End;
  If Neg Then V := -V;
  D2I64 := V;
End;

{ reel pour l'affichage (format libre de CFT) }
Function FmtReal(D : Double) : String;
Var S : String; A : Double; E, K : LongInt;
Begin
  If D = 0.0 Then
  Begin
    FmtReal := '0.';
    Exit;
  End;
  If D < 0 Then A := -D Else A := D;
  If (A >= 0.01) And (A < 1.0E7) Then
  Begin
    K := 7;
    If A >= 10.0 Then K := 6;
    If A >= 100.0 Then K := 5;
    If A >= 1000.0 Then K := 4;
    If A >= 10000.0 Then K := 3;
    If A >= 100000.0 Then K := 2;
    If A >= 1000000.0 Then K := 1;
    If A < 0.1 Then K := 8;
    Str(D:0:K, S);
    While (Length(S) > 1) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
  End
  Else
  Begin
    E := 0;
    While A >= 10.0 Do Begin A := A / 10.0; Inc(E); End;
    While A < 1.0 Do Begin A := A * 10.0; Dec(E); End;
    If D < 0 Then A := -A;
    Str(A:0:6, S);
    If E < 0 Then S := S + 'E-' + Z2Str(-E) Else S := S + 'E+' + Z2Str(E);
    If Abs(E) >= 100 Then S := S + '!';
  End;
  FmtReal := S;
End;

{ ==================================================================== }
{ Le processeur Cray-1                                                  }
{ ==================================================================== }
{ Memoire de mots de 64 bits, adressee par mots (22 bits) ; le programme
  est adresse en parcels de 16 bits (P : mot * 4 + parcel, parcel 0 = bits
  63-48). Registres : A0-A7 (24 bits), S0-S7 (64 bits), V0-V7 (64
  elements), VL (1 a 64), VM (64 bits, bit 63 = element 0), B00-B77 (24
  bits), T00-T77 (64 bits), RT (horloge). Format d'une instruction :
  g h i j k (4, 3, 3, 3, 3 bits : gh = code de 7 bits en octal 000 a 177),
  les instructions de deux parcels ajoutent m (16 bits) : jkm = 22 bits,
  ijkm = 24 bits pour les branchements. }

Const
  MemMax = 262144;                 { 2 Mo : 256 K mots }

Var
  Mem : PWords;
  FL : LongInt;                    { longueur du champ du job (mots) }
  RA : Array[0..7] Of LongInt;
  RS : Array[0..7] Of Int64;
  RV : Array[0..7, 0..63] Of Int64;
  RB : Array[0..63] Of LongInt;
  RTr : Array[0..63] Of Int64;
  RVL : LongInt;
  RVM : Int64;
  PC : LongInt;
  CpuOn : Boolean;                 { programme en cours }
  CpuDial : LongInt;               { 0 : CRAYRUN/OS2PC ; 1 : Cray-1 }
  CpuEnd : LongInt;                { 1 fin normale, 2 fin anormale }
  CpuErr : String;
  CpuLimit, CpuStart : Int64;      { limite de temps (periodes) }
  CpuWaitIn : Boolean;             { attend une ligne de $IN (station) }
  CpuProg : String[15];            { nom du programme (journal) }
  CpuInstr : Int64;
  ImgWords, ImgEntry : LongInt;    { derniere image chargee }
  OutLine : String;                { ligne de sortie en cours (EX) }
  InRec : String;                 { enregistrement de $IN lu (EX 20) }
  InPos : LongInt;
  InEof : Boolean;
  { symboles du programme (DEBUG) : nom, adresse mot, type (I, R) }
  SymN : LongInt;
  SymName : Array[0..255] Of String[8];
  SymAddr : Array[0..255] Of LongInt;
  SymType : Array[0..255] Of Char;
  SymDim : Array[0..255] Of LongInt;
  DumpOk : Boolean;                { un programme a tourne (DUMPJOB) }
  SwitchOn : Array[1..6] Of Boolean;

Procedure CpuFault(S : String);
Begin
  If CpuEnd = 0 Then
  Begin
    CpuErr := S;
    CpuEnd := 2;
  End;
  CpuOn := False;
End;

Function MRd(A : LongInt) : Int64;
Begin
  A := A And $3FFFFF;
  If A >= FL Then
  Begin
    CpuFault('ERREUR D''ADRESSE (OPERAND RANGE) : ' + OctL(A, 8));
    MRd := 0;
    Exit;
  End;
  MRd := Mem^[A];
End;

Procedure MWr(A : LongInt; V : Int64);
Begin
  A := A And $3FFFFF;
  If A >= FL Then
  Begin
    CpuFault('ERREUR D''ADRESSE (OPERAND RANGE) : ' + OctL(A, 8));
    Exit;
  End;
  Mem^[A] := V;
End;

Function Parcel(P : LongInt) : LongInt;
Var W : Int64;
Begin
  If (P Shr 2) >= FL Then
  Begin
    CpuFault('ERREUR DE PROGRAMME (PROGRAM RANGE) : P=' + OctL(P, 8));
    Parcel := 0;
    Exit;
  End;
  W := Mem^[P Shr 2];
  Parcel := LongInt((W Shr ((3 - (P And 3)) * 16)) And $FFFF);
End;

Procedure SetParcel(P, V : LongInt);
Var Sh : LongInt; M : Int64;
Begin
  If (P Shr 2) >= FL Then
  Begin
    CpuFault('ERREUR D''ADRESSE (OPERAND RANGE) : P=' + OctL(P, 8));
    Exit;
  End;
  Sh := (3 - (P And 3)) * 16;
  M := Int64($FFFF) Shl Sh;
  Mem^[P Shr 2] := (Mem^[P Shr 2] And Not M) Or (Int64(V And $FFFF) Shl Sh);
End;

Function A24(V : Int64) : LongInt;
Begin
  A24 := LongInt(V And $FFFFFF);
End;

{ valeur signee d'un registre A (24 bits) }
Function ASig(V : LongInt) : LongInt;
Begin
  If (V And $800000) <> 0 Then ASig := V - $1000000 Else ASig := V;
End;

Function PopCnt(X : Int64) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While X <> 0 Do
  Begin
    X := X And (X - 1);
    Inc(N);
  End;
  PopCnt := N;
End;

Function LZCnt(X : Int64) : LongInt;
Var N : LongInt;
Begin
  If X = 0 Then
  Begin
    LZCnt := 64;
    Exit;
  End;
  N := 0;
  While X > 0 Do
  Begin
    X := X Shl 1;
    Inc(N);
  End;
  LZCnt := N;
End;

Function ShlQ(X : Int64; N : LongInt) : Int64;
Begin
  If (N >= 64) Or (N < 0) Then ShlQ := 0 Else ShlQ := X Shl N;
End;

Function ShrQ(X : Int64; N : LongInt) : Int64;
Begin
  If (N >= 64) Or (N < 0) Then ShrQ := 0
  Else If N = 0 Then ShrQ := X
  Else ShrQ := (X Shr N) And (ShlQ(1, 64 - N) - 1);
End;

{ masque de N uns a gauche (bits 63 ...) }
Function MaskL(N : LongInt) : Int64;
Begin
  If N <= 0 Then MaskL := 0
  Else If N >= 64 Then MaskL := -1
  Else MaskL := Not (ShlQ(1, 64 - N) - 1);
End;

{ masque de N uns a droite }
Function MaskR(N : LongInt) : Int64;
Begin
  If N <= 0 Then MaskR := 0
  Else If N >= 64 Then MaskR := -1
  Else MaskR := ShlQ(1, N) - 1;
End;

Function SJv(J : LongInt) : Int64;
Begin
  If J = 0 Then SJv := 0 Else SJv := RS[J];
End;

Function SKv(K : LongInt) : Int64;
Begin
  If K = 0 Then SKv := SignBit Else SKv := RS[K];
End;

Function AJv(J : LongInt) : LongInt;
Begin
  If J = 0 Then AJv := 0 Else AJv := RA[J];
End;

Function AKv(K : LongInt) : LongInt;
Begin
  If K = 0 Then AKv := 1 Else AKv := RA[K];
End;

Procedure CpuReset;
Var K, J : LongInt;
Begin
  For K := 0 To 7 Do
  Begin
    RA[K] := 0; RS[K] := 0;
    For J := 0 To 63 Do RV[K, J] := 0;
  End;
  For K := 0 To 63 Do
  Begin
    RB[K] := 0; RTr[K] := 0;
  End;
  RVL := 64; RVM := 0; PC := 0;
  FpErr := False;
  OutLine := ''; InRec := ''; InPos := 1; InEof := False;
End;

{ ---------------------------------------- sortie et entree du programme }

Var
  JobOut : LongInt;                { index de $OUT }
  JobIn : LongInt;                 { index de $IN }

Procedure OutFlush;
Begin
  DsWriteLn(JobOut, OutLine);
  OutLine := '';
End;

Procedure OutAdd(S : String);
Begin
  If Length(OutLine) + Length(S) > 132 Then OutFlush;
  OutLine := OutLine + S;
End;

{ texte de A2 caracteres a l'adresse mot A1 (8 caracteres par mot,
  cadres a gauche) }
Function MemText(A, N : LongInt) : String;
Var S : String; K : LongInt; W : Int64;
Begin
  S := '';
  K := 0;
  While (K < N) And (Length(S) < 250) And (CpuEnd = 0) Do
  Begin
    W := MRd(A + K Div 8);
    S := S + Chr(LongInt(ShrQ(W, (7 - K Mod 8) * 8) And 255));
    Inc(K);
  End;
  MemText := S;
End;

{ lecture de $IN ; Rend False s'il faut attendre la station }
Function InRead : Boolean;
Var R : LongInt;
Begin
  InRead := True;
  R := DsReadRec(JobIn);
  If (R = DS_EOD) And Interactive Then
  Begin
    InRead := False;
    Exit;
  End;
  If R = DS_OK Then
  Begin
    InRec := RecStr;
    InEof := False;
  End
  Else
  Begin
    InRec := '';
    InEof := True;
  End;
  InPos := 1;
End;

Function InToken : String;
Var S : String;
Begin
  While (InPos <= Length(InRec)) And ((InRec[InPos] = ' ') Or (InRec[InPos] = ',')) Do Inc(InPos);
  S := '';
  While (InPos <= Length(InRec)) And (InRec[InPos] <> ' ') And (InRec[InPos] <> ',') Do
  Begin
    S := S + InRec[InPos];
    Inc(InPos);
  End;
  InToken := S;
End;

{ chaine -> Double (sans Val pour les reels : format simple) }
Function StrToD(S : String; Var Ok : Boolean) : Double;
Var K, E, Ed : LongInt; D, F : Double; Neg, NegE, Dig : Boolean;
Begin
  Ok := False; StrToD := 0.0;
  S := UpStr(TrimS(S));
  If S = '' Then Exit;
  K := 1; Neg := False;
  If S[1] = '-' Then Begin Neg := True; Inc(K); End Else If S[1] = '+' Then Inc(K);
  D := 0.0; Dig := False; E := 0;
  While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
  Begin
    If D < 1.0E30 Then D := D * 10.0 + (Ord(S[K]) - 48) Else Inc(E);
    Dig := True; Inc(K);
  End;
  If (K <= Length(S)) And (S[K] = '.') Then
  Begin
    Inc(K);
    F := 0.1;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      D := D + (Ord(S[K]) - 48) * F;
      F := F / 10.0;
      Dig := True; Inc(K);
    End;
  End;
  If Not Dig Then Exit;
  If (K <= Length(S)) And ((S[K] = 'E') Or (S[K] = 'D')) Then
  Begin
    Inc(K);
    NegE := False;
    If (K <= Length(S)) And (S[K] = '-') Then Begin NegE := True; Inc(K); End
    Else If (K <= Length(S)) And (S[K] = '+') Then Inc(K);
    Ed := 0;
    If (K > Length(S)) Or (S[K] < '0') Or (S[K] > '9') Then Exit;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      If Ed < 1000 Then Ed := Ed * 10 + Ord(S[K]) - 48;
      Inc(K);
    End;
    If NegE Then E := E - Ed Else E := E + Ed;
  End;
  If K <= Length(S) Then Exit;
  If E > 300 Then E := 300;
  If E < -300 Then E := -300;
  While E > 0 Do Begin D := D * 10.0; Dec(E); End;
  While E < 0 Do Begin D := D / 10.0; Inc(E); End;
  If Neg Then D := -D;
  StrToD := D;
  Ok := True;
End;

Function StrToI64(S : String; Var Ok : Boolean) : Int64;
Var K : LongInt; V : Int64; Neg : Boolean;
Begin
  Ok := False; StrToI64 := 0;
  S := TrimS(S);
  If S = '' Then Exit;
  K := 1; Neg := False;
  If S[1] = '-' Then Begin Neg := True; Inc(K); End Else If S[1] = '+' Then Inc(K);
  If K > Length(S) Then Exit;
  V := 0;
  While K <= Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    V := V * 10 + (Ord(S[K]) - 48);
    Inc(K);
  End;
  If Neg Then V := -V;
  StrToI64 := V;
  Ok := True;
End;

{ fonctions de la bibliotheque (EX 35 a 46) }
Function LibMath(C : LongInt; X, Y : Int64) : Int64;
Var D, E, R : Double; N, P, B : Int64; K : LongInt;
Begin
  D := CrayToD(X);
  R := 0.0;
  Case C Of
    35 : If D < 0 Then FpErr := True Else R := Sqrt(D);
    36 : If Abs(D) < 1.0E15 Then R := Sin(D) Else FpErr := True;
    37 : If Abs(D) < 1.0E15 Then R := Cos(D) Else FpErr := True;
    38 : If D > 700.0 Then FpErr := True Else If D < -700.0 Then R := 0.0 Else R := Exp(D);
    39 : If D <= 0.0 Then FpErr := True Else R := Ln(D);
    40 : R := ArcTan(D);
    41 :
      Begin
        E := CrayToD(Y);
        If D = 0.0 Then R := 0.0
        Else If D < 0.0 Then FpErr := True
        Else If Abs(E * Ln(D)) > 700.0 Then FpErr := True
        Else R := Exp(E * Ln(D));
      End;
    42, 43 :
      Begin
        { puissance entiere par carres successifs }
        N := Y;
        If C = 42 Then
        Begin
          P := 1; B := X;
          If N < 0 Then
          Begin
            If (X = 1) Then P := 1 Else If X = -1 Then Begin If Odd(N) Then P := -1; End Else P := 0;
          End
          Else
            While N > 0 Do
            Begin
              If Odd(N) Then P := P * B;
              B := B * B;
              N := N Div 2;
            End;
          LibMath := P;
          Exit;
        End;
        R := 1.0; E := D;
        If N < 0 Then
        Begin
          If D = 0.0 Then FpErr := True Else E := 1.0 / D;
          N := -N;
        End;
        K := 0;
        While (N > 0) And (K < 64) Do
        Begin
          If Odd(N) Then
          Begin
            If Abs(R) * Abs(E) > 1.0E300 Then FpErr := True Else R := R * E;
          End;
          If Abs(E) < 1.0E150 Then E := E * E;
          N := N Div 2;
          Inc(K);
        End;
      End;
    44 : R := Abs(D);
    46 :
      Begin
        If D >= 0 Then LibMath := F2I(DToCray(D + 0.5)) Else LibMath := F2I(DToCray(D - 0.5));
        Exit;
      End;
  End;
  LibMath := DToCray(R);
End;

{ requete EX du jeu reel ; Rend False si le programme attend la station }
Function DoEx1 : Boolean;
Var C, I, J : LongInt; Ok : Boolean; T : String; V : Int64;
Begin
  DoEx1 := True;
  C := LongInt(RS[0] And 255);
  I := LongInt((RS[0] Shr 8) And 7);
  J := LongInt((RS[0] Shr 12) And 7);
  Case C Of
    0, 1 :
      Begin
        If OutLine <> '' Then OutFlush;
        CpuEnd := 1;
        CpuOn := False;
      End;
    2 :
      Begin
        If OutLine <> '' Then OutFlush;
        CpuFault('FIN ANORMALE DEMANDEE PAR LE PROGRAMME (EX 2)');
      End;
    3 : LogMsg('USER', MemText(RA[1], RA[2]));
    10 : OutLine := '';
    11 : OutAdd(PadL(I64Str(RS[I]), 11));
    12 : OutAdd(PadL(FmtReal(CrayToD(RS[I])), 15));
    13 : OutAdd(MemText(RA[1], RA[2]));
    14 : OutFlush;
    15 : OutAdd(Chr(LongInt(RS[I] And 255)));
    20 :
      Begin
        If Not InRead Then
        Begin
          DoEx1 := False;
          Exit;
        End;
        If InEof Then RS[I] := -1 Else RS[I] := 0;
      End;
    21, 22 :
      Begin
        T := InToken;
        While (T = '') And Not InEof Do
        Begin
          If Not InRead Then
          Begin
            DoEx1 := False;
            Exit;
          End;
          If InEof Then Break;
          T := InToken;
        End;
        If T = '' Then
        Begin
          CpuFault('FIN DE FICHIER SUR $IN (READ)');
          Exit;
        End;
        If C = 21 Then
        Begin
          V := StrToI64(T, Ok);
          If Not Ok Then V := F2I(DToCray(StrToD(T, Ok)));
        End
        Else
        Begin
          V := DToCray(StrToD(T, Ok));
          If Not Ok Then V := 0;
        End;
        If Not Ok Then
        Begin
          CpuFault('DONNEE ILLISIBLE SUR $IN : ' + T);
          Exit;
        End;
        RS[I] := V;
      End;
    30 : RS[I] := RS[I] * RS[J];
    31 : If RS[J] = 0 Then CpuFault('DIVISION ENTIERE PAR ZERO') Else RS[I] := RS[I] Div RS[J];
    32 : If RS[J] = 0 Then CpuFault('DIVISION ENTIERE PAR ZERO') Else RS[I] := RS[I] Mod RS[J];
    33 : RS[I] := I2F(RS[I]);
    34 : RS[I] := F2I(RS[I]);
    35..44, 46 : RS[I] := LibMath(C, RS[I], RS[J]);
    45 : If RS[I] < 0 Then RS[I] := -RS[I];
    50 :
      Begin
        V := CpuClk;
        RS[I] := FPack((V * 1.25E-8), 0);
      End;
  Else
    CpuFault('REQUETE EX INCONNUE : S0=' + OctW(RS[0]));
  End;
  If FpErr Then CpuFault('ERREUR DE VIRGULE FLOTTANTE');
  CpuClk := CpuClk + 40;
End;

{ ---------------------------------- jeu de CRAYRUN (OS2PC -CCRAY1) }
{ Codes de CRAYRUN.PAS (DEV-COOLS) : le programme est a la parcel 0,
  les chaines sont des octets (un par parcel), les variables des parcels
  a partir de $1000. Corrige par rapport a CRAYRUN : l'adresse d'une
  chaine n'est plus tronquee a 16 bits (le code d'OS2PC met ses donnees
  au-dela de 65536 parcels : rien ne s'affichait) et ERR, par lequel
  OS2PC termine tout programme, est une fin normale. }

Procedure Step0;
Var P0, P1, Op, I, J, K, Imm, A : LongInt; C : LongInt;
Begin
  P0 := Parcel(PC);
  If CpuEnd <> 0 Then Exit;
  Op := (P0 Shr 9) And $7F;
  I := (P0 Shr 6) And 7; J := (P0 Shr 3) And 7; K := P0 And 7;
  CpuClk := CpuClk + 1;
  Inc(CpuInstr);
  Case Op Of
    $01 :
      Begin
        { ERR : fin du programme d'OS2PC }
        If OutLine <> '' Then OutFlush;
        CpuEnd := 1;
        CpuOn := False;
      End;
    $04 :
      Begin
        C := (J Shl 3) Or K;
        Case C Of
          0 : OutAdd(Chr(LongInt(RS[1] And 255)));
          1 : OutAdd(I64Str(RS[1]));
          2 : OutFlush;
          3 :
            Begin
              A := LongInt(RS[1] And $3FFFFF);
              While CpuEnd = 0 Do
              Begin
                K := Parcel(A) And 255;
                If K = 0 Then Break;
                OutAdd(Chr(K));
                Inc(A);
                If Length(OutLine) > 250 Then OutFlush;
              End;
            End;
          7 :
            Begin
              If OutLine <> '' Then OutFlush;
              CpuEnd := 1;
              CpuOn := False;
            End;
        Else
          CpuFault('SERVICE EX INCONNU (CRAYRUN) : ' + IStr(C));
        End;
        Inc(PC);
      End;
    $05, $09, $0A, $0B, $0C, $40, $48, $60 :
      Begin
        P1 := Parcel(PC + 1);
        Imm := ((J Shl 19) Or (K Shl 16) Or P1) And $3FFFFF;
        CpuClk := CpuClk + 1;
        Case Op Of
          $05 : PC := Imm;
          $09 : If RS[I] = 0 Then PC := Imm Else PC := PC + 2;
          $0A : If RS[I] <> 0 Then PC := Imm Else PC := PC + 2;
          $0B : If RS[I] >= 0 Then PC := Imm Else PC := PC + 2;
          $0C : If RS[I] < 0 Then PC := Imm Else PC := PC + 2;
          $40 :
            Begin
              A := Parcel(Imm);
              If A >= $8000 Then A := A - $10000;
              RS[I] := A;
              PC := PC + 2;
            End;
          $48 :
            Begin
              SetParcel(Imm, LongInt(RS[I] And $FFFF));
              PC := PC + 2;
            End;
          $60 :
            Begin
              If (Imm And $200000) <> 0 Then RS[I] := Imm - $400000 Else RS[I] := Imm;
              PC := PC + 2;
            End;
        End;
        If Op In [$40, $60] Then If I = 0 Then RS[0] := 0;
      End;
    $20 : Begin RS[I] := RS[J]; Inc(PC); End;
    $30 : Begin RS[I] := RS[J] + RS[K]; Inc(PC); End;
    $31 : Begin RS[I] := RS[J] - RS[K]; Inc(PC); End;
    $34 : Begin RS[I] := RS[J] And RS[K]; Inc(PC); End;
    $35 : Begin RS[I] := RS[J] Xor RS[K]; Inc(PC); End;
    $36 : Begin RS[I] := RS[J] Or RS[K]; Inc(PC); End;
  Else
    CpuFault('CODE NON IMPLEMENTE (CRAYRUN) : $' + OctL(Op, 3) + ' a P=' + OctL(PC, 8));
  End;
  If Op In [$20, $30, $31, $34, $35, $36] Then If I = 0 Then RS[0] := 0;
End;

{ ------------------------------------------------- jeu du Cray-1 }

Procedure Step1;
Var P0, P1, Gh, I, J, K, H, Jk, Jkm, Ijkm, N, A, E, St : LongInt; X, Y : Int64; Two : Boolean;
Begin
  P0 := Parcel(PC);
  If CpuEnd <> 0 Then Exit;
  Gh := (P0 Shr 9) And $7F;
  I := (P0 Shr 6) And 7; J := (P0 Shr 3) And 7; K := P0 And 7;
  Jk := (J Shl 3) Or K;
  Two := (Gh >= 6) And (Gh <= 17) Or (Gh = 32) Or (Gh = 33) Or ((Gh >= 64) And (Gh <= 95));
  If Two Then
  Begin
    P1 := Parcel(PC + 1);
    Jkm := (Jk Shl 16) Or P1;
    Ijkm := ((I Shl 22) Or Jkm) And $FFFFFF;
    PC := PC + 2;
  End
  Else
  Begin
    Jkm := 0; Ijkm := 0;
    Inc(PC);
  End;
  CpuClk := CpuClk + 1;
  Inc(CpuInstr);
  Case Gh Of
    0 :
      Begin
        Dec(PC);
        CpuFault('SORTIE D''ERREUR (ERR, 000) a P=' + OctL(PC, 8));
      End;
    1 : ;                                              { PASS, canaux }
    2 : If (I = 0) And (J = 0) Then
        Begin
          N := AKv(K) And 127;
          If (N = 0) Or (N > 64) Then N := 64;
          RVL := N;
        End;
    3 : If J = 0 Then RVM := 0 Else RVM := RS[J];     { VM Sj }
    4 :
      Begin
        If Not DoEx1 Then
        Begin
          Dec(PC);
          CpuWaitIn := True;
        End;
      End;
    5 : Begin PC := RB[Jk] And $FFFFFF; CpuClk := CpuClk + 4; End;
    6 : Begin PC := Ijkm; CpuClk := CpuClk + 4; End;
    7 : Begin RB[0] := PC; PC := Ijkm; CpuClk := CpuClk + 6; End;
    8 : If RA[0] = 0 Then PC := Ijkm;
    9 : If RA[0] <> 0 Then PC := Ijkm;
    10 : If (RA[0] And $800000) = 0 Then PC := Ijkm;
    11 : If (RA[0] And $800000) <> 0 Then PC := Ijkm;
    12 : If RS[0] = 0 Then PC := Ijkm;
    13 : If RS[0] <> 0 Then PC := Ijkm;
    14 : If RS[0] >= 0 Then PC := Ijkm;
    15 : If RS[0] < 0 Then PC := Ijkm;
    16 : RA[I] := Jkm;
    17 : RA[I] := (Not Jkm) And $FFFFFF;
    18 : RA[I] := Jk;
    19 : If K = 1 Then RA[I] := RVL Else RA[I] := A24(RS[J]);
    20 : RA[I] := RB[Jk];
    21 : RB[Jk] := RA[I];
    22 : If K = 1 Then RA[I] := PopCnt(RS[J]) And 1 Else RA[I] := PopCnt(RS[J]);
    23 : RA[I] := LZCnt(RS[J]);
    24 : RA[I] := (AJv(J) + AKv(K)) And $FFFFFF;
    25 : RA[I] := (AJv(J) - AKv(K)) And $FFFFFF;
    26 : Begin RA[I] := A24(Int64(AJv(J)) * AKv(K)); CpuClk := CpuClk + 5; End;
    27 : ;
    28, 29, 30, 31 :
      Begin
        { transferts en bloc : (Ai) registres B ou T a partir de jk,
          memoire a partir de (A0) }
        If I = 0 Then N := 0 Else N := RA[I] And 127;
        A := RA[0];
        E := 0;
        While (E < N) And (CpuEnd = 0) Do
        Begin
          St := (Jk + E) And 63;
          Case Gh Of
            28 : RB[St] := A24(MRd(A + E));
            29 : MWr(A + E, RB[St]);
            30 : RTr[St] := MRd(A + E);
            31 : MWr(A + E, RTr[St]);
          End;
          Inc(E);
        End;
        CpuClk := CpuClk + 14 + N;
      End;
    32 : RS[I] := Jkm;
    33 : RS[I] := Not Int64(Jkm);
    34 : RS[I] := MaskR(64 - Jk);
    35 : RS[I] := MaskL(Jk);
    36 : RS[I] := SJv(J) And SKv(K);
    37 : RS[I] := SJv(J) And Not SKv(K);
    38 : RS[I] := SJv(J) Xor SKv(K);
    39 : RS[I] := Not (SJv(J) Xor SKv(K));
    40 : RS[I] := (SJv(J) And SKv(K)) Or (RS[I] And Not SKv(K));
    41 : RS[I] := SJv(J) Or SKv(K);
    42 : RS[0] := ShlQ(RS[I], Jk);
    43 : RS[0] := ShrQ(RS[I], 64 - Jk);
    44 : RS[I] := ShlQ(RS[I], Jk);
    45 : RS[I] := ShrQ(RS[I], 64 - Jk);
    46 :
      Begin
        N := AKv(K) And 127;
        X := RS[I]; Y := SJv(J);
        If N >= 128 Then RS[I] := 0
        Else If N >= 64 Then RS[I] := ShlQ(Y, N - 64)
        Else RS[I] := ShlQ(X, N) Or ShrQ(Y, 64 - N);
        CpuClk := CpuClk + 3;
      End;
    47 :
      Begin
        N := AKv(K) And 127;
        X := SJv(J); Y := RS[I];
        If N >= 128 Then RS[I] := 0
        Else If N >= 64 Then RS[I] := ShrQ(X, N - 64)
        Else RS[I] := ShrQ(Y, N) Or ShlQ(X, 64 - N);
        CpuClk := CpuClk + 3;
      End;
    48 : RS[I] := SJv(J) + SKv(K);
    49 : RS[I] := SJv(J) - SKv(K);
    50 : Begin RS[I] := FAdd(SJv(J), SKv(K)); CpuClk := CpuClk + 5; End;
    51 : Begin RS[I] := FAdd(SJv(J), FNeg(SKv(K))); CpuClk := CpuClk + 5; End;
    52, 54 : Begin RS[I] := FMul(SJv(J), SKv(K)); CpuClk := CpuClk + 6; End;
    53 : Begin RS[I] := FMul(SJv(J), SKv(K)) And Not Int64($3FFFF); CpuClk := CpuClk + 6; End;
    55 : Begin RS[I] := FRecIt(SJv(J), SKv(K)); CpuClk := CpuClk + 6; End;
    56 : Begin RS[I] := FRecip(SJv(J)); CpuClk := CpuClk + 13; End;
    57 :
      Case J Of
        0 : RS[I] := AKv(K) And $FFFFFF;
        1 : RS[I] := ASig(AKv(K));
        2 : RS[I] := I2F(ASig(AKv(K)));
        3 : RS[I] := FPack(0.75, 0) Xor 0;
        4 : RS[I] := FPack(0.5, 0);
        5 : RS[I] := FPack(1.0, 0);
        6 : RS[I] := FPack(2.0, 0);
        7 : RS[I] := FPack(4.0, 0);
      End;
    58 : RS[I] := CpuClk;
    59 : RS[I] := RVM;
    60 : RS[I] := RTr[Jk];
    61 : RTr[Jk] := RS[I];
    62 : RS[I] := RV[J, AKv(K) And 63];
    63 : If J = 0 Then RV[I, AKv(K) And 63] := 0 Else RV[I, AKv(K) And 63] := RS[J];
    64..71 :
      Begin
        H := Gh - 64;
        If H = 0 Then A := Jkm Else A := Jkm + RA[H];
        RA[I] := A24(MRd(A));
        CpuClk := CpuClk + 10;
      End;
    72..79 :
      Begin
        H := Gh - 72;
        If H = 0 Then A := Jkm Else A := Jkm + RA[H];
        MWr(A, RA[I]);
        CpuClk := CpuClk + 10;
      End;
    80..87 :
      Begin
        H := Gh - 80;
        If H = 0 Then A := Jkm Else A := Jkm + RA[H];
        RS[I] := MRd(A);
        CpuClk := CpuClk + 10;
      End;
    88..95 :
      Begin
        H := Gh - 88;
        If H = 0 Then A := Jkm Else A := Jkm + RA[H];
        MWr(A, RS[I]);
        CpuClk := CpuClk + 10;
      End;
    96..127 :
      Begin
        { instructions vectorielles : elements 0 a VL-1 }
        CpuClk := CpuClk + 8 + RVL;
        If J = 0 Then X := 0 Else X := RS[J];
        Case Gh Of
          96 : For N := 0 To RVL - 1 Do RV[I, N] := X And RV[K, N];
          97 : For N := 0 To RVL - 1 Do RV[I, N] := RV[J, N] And RV[K, N];
          98 : For N := 0 To RVL - 1 Do RV[I, N] := X Or RV[K, N];
          99 : For N := 0 To RVL - 1 Do RV[I, N] := RV[J, N] Or RV[K, N];
          100 : For N := 0 To RVL - 1 Do RV[I, N] := X Xor RV[K, N];
          101 : For N := 0 To RVL - 1 Do RV[I, N] := RV[J, N] Xor RV[K, N];
          102, 103 :
            For N := 0 To RVL - 1 Do
              If (ShrQ(RVM, 63 - N) And 1) <> 0 Then
              Begin
                If Gh = 102 Then RV[I, N] := X Else RV[I, N] := RV[J, N];
              End
              Else RV[I, N] := RV[K, N];
          104 : For N := 0 To RVL - 1 Do RV[I, N] := ShlQ(RV[J, N], AKv(K));
          105 : For N := 0 To RVL - 1 Do RV[I, N] := ShrQ(RV[J, N], AKv(K));
          106, 107 :
            Begin
              { double decalage : Vj element n et n+1 }
              E := AKv(K) And 127;
              For N := 0 To RVL - 1 Do
              Begin
                If N + 1 < RVL Then Y := RV[J, N + 1] Else Y := 0;
                If Gh = 106 Then
                Begin
                  If E >= 64 Then RV[I, N] := ShlQ(Y, E - 64)
                  Else RV[I, N] := ShlQ(RV[J, N], E) Or ShrQ(Y, 64 - E);
                End
                Else
                Begin
                  If N > 0 Then Y := RV[J, N - 1] Else Y := 0;
                  If E >= 64 Then RV[I, N] := ShrQ(Y, E - 64)
                  Else RV[I, N] := ShrQ(RV[J, N], E) Or ShlQ(Y, 64 - E);
                End;
              End;
            End;
          108 : For N := 0 To RVL - 1 Do RV[I, N] := X + RV[K, N];
          109 : For N := 0 To RVL - 1 Do RV[I, N] := RV[J, N] + RV[K, N];
          110 : For N := 0 To RVL - 1 Do RV[I, N] := X - RV[K, N];
          111 : For N := 0 To RVL - 1 Do RV[I, N] := RV[J, N] - RV[K, N];
          112, 116 : For N := 0 To RVL - 1 Do RV[I, N] := FMul(X, RV[K, N]);
          113, 117 : For N := 0 To RVL - 1 Do RV[I, N] := FMul(RV[J, N], RV[K, N]);
          114 : For N := 0 To RVL - 1 Do RV[I, N] := FMul(X, RV[K, N]) And Not Int64($3FFFF);
          115 : For N := 0 To RVL - 1 Do RV[I, N] := FMul(RV[J, N], RV[K, N]) And Not Int64($3FFFF);
          118 : For N := 0 To RVL - 1 Do RV[I, N] := FRecIt(X, RV[K, N]);
          119 : For N := 0 To RVL - 1 Do RV[I, N] := FRecIt(RV[J, N], RV[K, N]);
          120 : For N := 0 To RVL - 1 Do RV[I, N] := FAdd(X, RV[K, N]);
          121 : For N := 0 To RVL - 1 Do RV[I, N] := FAdd(RV[J, N], RV[K, N]);
          122 : For N := 0 To RVL - 1 Do RV[I, N] := FAdd(X, FNeg(RV[K, N]));
          123 : For N := 0 To RVL - 1 Do RV[I, N] := FAdd(RV[J, N], FNeg(RV[K, N]));
          124 :
            Case K Of
              0 : For N := 0 To RVL - 1 Do RV[I, N] := FRecip(RV[J, N]);
              1 : For N := 0 To RVL - 1 Do RV[I, N] := PopCnt(RV[J, N]);
              2 : For N := 0 To RVL - 1 Do RV[I, N] := PopCnt(RV[J, N]) And 1;
            End;
          125 :
            Begin
              { VM Vj,Z / N / P / M }
              RVM := 0;
              For N := 0 To RVL - 1 Do
              Begin
                Y := RV[J, N];
                Case K Of
                  0 : Two := Y = 0;
                  1 : Two := Y <> 0;
                  2 : Two := Y >= 0;
                Else
                  Two := Y < 0;
                End;
                If Two Then RVM := RVM Or ShlQ(1, 63 - N);
              End;
            End;
          126 :
            Begin
              { Vi ,A0,Ak : chargement, pas (Ak), k = 0 : pas de 1 }
              A := RA[0];
              If K = 0 Then St := 1 Else St := ASig(RA[K]);
              For N := 0 To RVL - 1 Do
                If CpuEnd = 0 Then RV[I, N] := MRd(A + N * St);
              CpuClk := CpuClk + 9;
            End;
          127 :
            Begin
              A := RA[0];
              If K = 0 Then St := 1 Else St := ASig(RA[K]);
              For N := 0 To RVL - 1 Do
                If CpuEnd = 0 Then MWr(A + N * St, RV[J, N]);
              CpuClk := CpuClk + 9;
            End;
        End;
      End;
  End;
  If FpErr And (CpuEnd = 0) Then CpuFault('ERREUR DE VIRGULE FLOTTANTE a P=' + OctL(PC, 8));
End;

{ fait tourner le programme N instructions au plus }
Procedure CpuRun(N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While CpuOn And (K < N) And Not CpuWaitIn Do
  Begin
    If CpuDial = 0 Then Step0 Else Step1;
    Inc(K);
    If (CpuClk - CpuStart > CpuLimit) And CpuOn Then
      CpuFault('LIMITE DE TEMPS DU JOB ATTEINTE (PARAMETRE T DE JOB)');
  End;
End;

{ charge l'image absolue (premier enregistrement du jeu I) ; rend '' ou
  un message d'erreur }
Function LoadImage(I : LongInt) : String;
Var R, P, CW, DW, Ent, Np, K, V, L : LongInt; Sig7 : LongInt; B : PBytes;
  Function Rd64(Q : LongInt) : LongInt;
  Begin
    Rd64 := (B^[Q + 4] Shl 24) Or (B^[Q + 5] Shl 16) Or (B^[Q + 6] Shl 8) Or B^[Q + 7];
  End;
Begin
  LoadImage := 'PAS UNE IMAGE ABSOLUE (COS ABSOLUTE BINARY)';
  If I < 0 Then Exit;
  { l'image est le premier enregistrement, lu directement dans le tampon
    (elle depasse souvent les 64 Ko de RecBuf) }
  If (DS[I].Len < 36) Or (DS[I].Buf^[0] <> 1) Then Exit;
  L := DsItemLen(I, 0);
  If L < 32 Then Exit;
  B := @DS[I].Buf^[4];
  If (B^[0] <> Ord('C')) Or (B^[1] <> Ord('R')) Or (B^[2] <> Ord('A')) Or (B^[3] <> Ord('Y')) Or
     (B^[4] <> Ord('-')) Or (B^[5] <> Ord('1')) Then Exit;
  Sig7 := B^[6];
  CW := Rd64(8); DW := Rd64(16); Ent := Rd64(24);
  Np := (L - 32) Div 2;
  If Np > (CW + DW) * 4 Then Np := (CW + DW) * 4;
  If (CW + DW) > FL Then
  Begin
    LoadImage := 'IMAGE TROP GRANDE POUR LE CHAMP DU JOB (' + IStr(CW + DW) + ' MOTS, FL=' + IStr(FL) + ')';
    Exit;
  End;
  For K := 0 To MemMax - 1 Do Mem^[K] := 0;
  For K := 0 To Np - 1 Do
  Begin
    P := 32 + K * 2;
    V := (B^[P] Shl 8) Or B^[P + 1];
    Mem^[K Shr 2] := Mem^[K Shr 2] Or (Int64(V) Shl ((3 - (K And 3)) * 16));
  End;
  CpuReset;
  If Sig7 = Ord('C') Then
  Begin
    CpuDial := 1;
    PC := Ent;
  End
  Else
  Begin
    { OS2PC et TPCW32 ecrivent l'entree $200 mais le code commence a la
      parcel 0 (comme CRAYRUN) }
    CpuDial := 0;
    PC := 0;
  End;
  ImgWords := CW + DW; ImgEntry := PC;
  DS[I].Pos := L + 4;
  { table des symboles (DEBUG) : deuxieme enregistrement SYMTAB }
  SymN := 0;
  R := DsReadRec(I);
  If (R = DS_OK) And (RecLen > 8) And (RecBuf[0] = Ord('S')) And (RecBuf[1] = Ord('Y')) Then
  Begin
    P := 8;
    While (P + 17 <= RecLen) And (SymN < 256) Do
    Begin
      SymName[SymN] := '';
      For K := 0 To 7 Do If RecBuf[P + K] > 32 Then SymName[SymN] := SymName[SymN] + Chr(RecBuf[P + K]);
      SymAddr[SymN] := RecBuf[P + 8] Or (RecBuf[P + 9] Shl 8) Or (RecBuf[P + 10] Shl 16);
      SymType[SymN] := Chr(RecBuf[P + 12]);
      SymDim[SymN] := RecBuf[P + 13] Or (RecBuf[P + 14] Shl 8) Or (RecBuf[P + 15] Shl 16);
      Inc(SymN);
      P := P + 17;
    End;
  End;
  DsRewind(I);
  LoadImage := '';
End;

{ ==================================================================== }
{ Lignes de texte (sources CAL et Fortran, instructions du job)         }
{ ==================================================================== }

Type
  TLine = String[96];
  TLines = Array[0..199999] Of TLine;
  PLines = ^TLines;

{ reserve un tableau de N lignes }
Function NewLines(N : LongInt) : PLines;
Begin
  NewLines := BigMem(N * SizeOf(TLine));
End;

{ ==================================================================== }
{ CAL : assembleur du Cray-1 (d'apres CAL.PAS du depot DEV-COOLS)       }
{ ==================================================================== }
{ Deux passes ; une etiquette commence en colonne 1 ; champs etiquette,
  resultat, operande, puis commentaire ; '*' en colonne 1 ou ';' :
  commentaire. Reprend de CAL.PAS : Expr (nombres, symboles, *, + et -,
  prefixes 0D/0O/0X, BASE), Emit/Ins (parcels gros-boutiens), LongIns
  (constantes de deux parcels, negatives par l'instruction complement),
  les formes de Machine (ERR, EX, PASS, J, R, JAZ..JSM, VL, VM, Ai/Si
  constantes, Ai Ak, Si Sk, Ai Sj, Si Ak, Si RT, Si VM, operations A, S
  et V sur registres) et les directives IDENT, TITLE, BASE, EQU, ORG, CON,
  PARCEL, BSS, END. Ajouts pour COS : instructions memoire (Ai exp,Ah ;
  exp,Ah Si...), registres B et T, transferts en bloc, masques < et >,
  decalages simples et doubles, toutes les operations S et V du Cray-1
  (flottantes F, H, R, I, inverse /H, comptes P, Q, Z), chargement et
  rangement des vecteurs (,A0,Ak), VM Vj,Z/N/P/M, expressions avec * et /
  et constantes O'777, D'12, X'FF de CAL, reels dans CON et DATA, chaines
  'texte' dans DATA, = comme EQU, BSSZ, ALIGN, START (point d'entree),
  attribut mot des etiquettes de donnees (CON, DATA, BSS : adresse mot,
  alignees sur un mot ; un branchement vers elles multiplie par 4, une
  reference memoire a une etiquette d'instruction divise par 4), listage
  en octal (adresse mot et parcel a a d).
  Corrige par rapport a CAL.PAS : une constante Ai/Si ecrite comme une
  expression commencant par un symbole (Ai TABLE+1) etait refusee ; sous
  BASE H, 0D12 etait lu comme le decimal 12 au lieu de l'hexadecimal
  0D12. }

Const
  CalMaxSym = 2048;
  CalMaxPar = 262144;

Type
  TRg4 = Array[0..3] Of LongInt;
  TCalSym = Record
    Name : String[32];
    Value : LongInt;
    IsWord : Boolean;
  End;

Var
  CalSym : Array[1..CalMaxSym] Of TCalSym;
  CalCode : PBytes;
  CalCount, CalPass, CalLineNo, CalErrors, CalRadix : LongInt;
  CalPC, CalSize, CalEntry : LongInt;
  CalFinished, CalKnown, CalWordRef, CalParcRef : Boolean;
  CalRaw, CalIdent, CalStartName : String;
  CalListDs : LongInt;             { jeu du listage (-1 : aucun) }
  CalErrMsg : String;              { premier message d'erreur }
  CalLineErr : String;

Procedure CalError(S : String);
Begin
  If CalLineErr = '' Then CalLineErr := S;
  If CalErrMsg = '' Then CalErrMsg := 'ligne ' + IStr(CalLineNo) + ' : ' + S;
  Inc(CalErrors);
End;

Function CalToken(Var S : String) : String;
Var I : LongInt; Q : Boolean;
Begin
  S := TrimS(S);
  I := 1; Q := False;
  While (I <= Length(S)) And ((S[I] > ' ') Or Q) Do
  Begin
    If S[I] = '''' Then Q := Not Q;
    Inc(I);
  End;
  CalToken := Copy(S, 1, I - 1);
  Delete(S, 1, I);
  S := TrimS(S);
End;

Function CalFind(S : String) : LongInt;
Var I : LongInt;
Begin
  CalFind := 0;
  For I := 1 To CalCount Do
    If CalSym[I].Name = S Then
    Begin
      CalFind := I;
      Exit;
    End;
End;

Function CalValidName(S : String) : Boolean;
Var I : LongInt;
Begin
  CalValidName := False;
  If (Length(S) = 0) Or (Length(S) > 32) Then Exit;
  If Not (S[1] In ['A'..'Z', '_', '$', '%', '@']) Then Exit;
  For I := 2 To Length(S) Do
    If Not (S[I] In ['A'..'Z', '0'..'9', '_', '$', '%', '@']) Then Exit;
  CalValidName := True;
End;

Procedure CalDefine(S : String; V : LongInt; W : Boolean);
Var I : LongInt;
Begin
  If Not CalValidName(S) Then
  Begin
    CalError('etiquette invalide : ' + S);
    Exit;
  End;
  I := CalFind(S);
  If CalPass = 1 Then
  Begin
    If I <> 0 Then CalError('symbole duplique : ' + S)
    Else If CalCount = CalMaxSym Then CalError('table des symboles pleine')
    Else
    Begin
      Inc(CalCount);
      CalSym[CalCount].Name := S;
      CalSym[CalCount].Value := V;
      CalSym[CalCount].IsWord := W;
    End;
  End
  Else If I <> 0 Then
    If CalSym[I].Value <> V Then CalError('valeur instable : ' + S);
End;

{ terme : nombre, symbole, * (adresse courante), O'777, D'12, X'FF }
Function CalTerm(T : String; Var Ok : Boolean) : Double;
Var B, D, I : LongInt; N : Double;
Begin
  CalTerm := 0; Ok := False;
  If T = '' Then
  Begin
    CalError('expression invalide');
    Exit;
  End;
  N := 0;
  If T = '*' Then N := CalPC
  Else If (Length(T) >= 3) And (T[2] = '''') And (T[1] In ['O', 'D', 'X']) Then
  Begin
    If T[1] = 'O' Then B := 8 Else If T[1] = 'D' Then B := 10 Else B := 16;
    For I := 3 To Length(T) Do
    Begin
      D := Ord(T[I]) - 48;
      If T[I] In ['A'..'F'] Then D := Ord(T[I]) - 55;
      If (D < 0) Or (D >= B) Then
      Begin
        CalError('chiffre invalide : ' + T);
        Exit;
      End;
      N := N * B + D;
      If N > 4294967296.0 Then
      Begin
        CalError('nombre hors limites');
        Exit;
      End;
    End;
  End
  Else If T[1] In ['0'..'9'] Then
  Begin
    B := CalRadix; I := 1;
    If Copy(T, 1, 2) = '0X' Then Begin B := 16; I := 3; End
    Else If Copy(T, 1, 2) = '0O' Then Begin B := 8; I := 3; End
    Else If (Copy(T, 1, 2) = '0D') And (CalRadix <> 16) Then Begin B := 10; I := 3; End;
    If I > Length(T) Then
    Begin
      CalError('nombre vide');
      Exit;
    End;
    While I <= Length(T) Do
    Begin
      D := Ord(T[I]) - Ord('0');
      If T[I] In ['A'..'F'] Then D := Ord(T[I]) - Ord('A') + 10;
      If (D < 0) Or (D >= B) Then
      Begin
        CalError('chiffre invalide : ' + T);
        Exit;
      End;
      N := N * B + D;
      If N > 2147483648.0 Then
      Begin
        CalError('nombre hors limites');
        Exit;
      End;
      Inc(I);
    End;
  End
  Else
  Begin
    I := CalFind(T);
    If I = 0 Then
    Begin
      CalKnown := False;
      If CalPass = 2 Then CalError('symbole inconnu : ' + T);
    End
    Else
    Begin
      N := CalSym[I].Value;
      If CalSym[I].IsWord Then CalWordRef := True Else CalParcRef := True;
    End;
  End;
  CalTerm := N;
  Ok := True;
End;

{ expression : termes lies par * et / (priorite), puis + et - }
Function CalExpr(S : String) : LongInt;
Var P, Q, Sign : LongInt; T : String; N, Prod, Total, V : Double; Ok : Boolean; Opc : Char;
Begin
  CalExpr := 0; S := TrimS(S); P := 1; Total := 0; CalKnown := True;
  CalWordRef := False; CalParcRef := False;
  If S = '' Then
  Begin
    CalError('expression manquante');
    Exit;
  End;
  While P <= Length(S) Do
  Begin
    Sign := 1;
    If S[P] = '-' Then Begin Sign := -1; Inc(P); End
    Else If S[P] = '+' Then Inc(P);
    Prod := 0; Opc := ' ';
    Repeat
      Q := P;
      { * seul (adresse courante) : un terme }
      If (P <= Length(S)) And (S[P] = '*') Then Inc(P)
      Else
        While (P <= Length(S)) And Not (S[P] In ['+', '-', '*', '/']) Do Inc(P);
      T := TrimS(Copy(S, Q, P - Q));
      V := CalTerm(T, Ok);
      If Not Ok Then Exit;
      If Opc = ' ' Then Prod := V
      Else If Opc = '*' Then Prod := Prod * V
      Else If V = 0 Then
      Begin
        CalError('division par zero');
        Exit;
      End
      Else Prod := Int(Prod / V);
      If (P <= Length(S)) And (S[P] In ['*', '/']) Then
      Begin
        Opc := S[P];
        Inc(P);
      End
      Else Opc := '.';
    Until Opc = '.';
    Total := Total + Sign * Prod;
    If (Total > 2147483647.0) Or (Total < -2147483648.0) Then
    Begin
      CalError('expression hors limites');
      Exit;
    End;
  End;
  CalExpr := Trunc(Total);
End;

{ valeur pour une reference memoire (adresse mot) ou un branchement
  (adresse parcel), d'apres l'attribut des etiquettes }
Function CalAddrW(S : String) : LongInt;
Var V : LongInt;
Begin
  V := CalExpr(S);
  If CalParcRef And Not CalWordRef Then V := V Div 4;
  CalAddrW := V;
End;

Function CalAddrP(S : String) : LongInt;
Var V : LongInt;
Begin
  V := CalExpr(S);
  If CalWordRef And Not CalParcRef Then V := V * 4;
  CalAddrP := V;
End;

Procedure CalEmit(V : LongInt);
Begin
  If (CalPC < 0) Or (CalPC >= CalMaxPar) Then
  Begin
    CalError('image trop grande');
    Exit;
  End;
  If CalPass = 2 Then
  Begin
    CalCode^[CalPC * 2] := (V Shr 8) And 255;
    CalCode^[CalPC * 2 + 1] := V And 255;
  End;
  Inc(CalPC);
  If CalPC > CalSize Then CalSize := CalPC;
End;

Procedure CalIns(Op, I, J, K : LongInt);
Begin
  CalEmit(Op * 512 + (I And 7) * 64 + (J And 7) * 8 + (K And 7));
End;

{ instruction de deux parcels : Op i jkm (22 bits) }
Procedure CalIns2(Op, I, V : LongInt);
Begin
  CalEmit(Op * 512 + (I And 7) * 64 + ((V Shr 16) And 63));
  CalEmit(V And $FFFF);
End;

{ constante de deux parcels (LongIns de CAL.PAS) ; Md : 0 valeur,
  1 adresse mot, 2 adresse parcel (branchements, 24 bits) }
Procedure CalLongIns(Op, I : LongInt; S : String; Limit, Md : LongInt);
Var V : LongInt;
Begin
  Case Md Of
    1 : V := CalAddrW(S);
    2 : V := CalAddrP(S);
  Else
    V := CalExpr(S);
  End;
  If (V < 0) And ((Op = 16) Or (Op = 32)) Then
  Begin
    Inc(Op);
    V := -(V + 1);
  End;
  If ((V < 0) Or (V > Limit)) And ((CalPass = 2) Or CalKnown) Then CalError('operande hors limites');
  If Md = 2 Then
  Begin
    CalEmit(Op * 512 + ((V Shr 16) And 511));
    CalEmit(V And $FFFF);
  End
  Else CalIns2(Op, I, V);
End;

{ motif d'un champ : chaque registre (A0-A7, S0-S7, V0-V7, B00-B77,
  T00-T77) devient sa lettre suivie de @, son numero va dans Rg }
Function CalPat(S : String; Var Rg : TRg4; Var NR : LongInt) : String;
Var P, L : LongInt; R : String; C : Char; Prev : Char;
Begin
  R := ''; NR := 0; P := 1; L := Length(S); Prev := ' ';
  While P <= L Do
  Begin
    C := S[P];
    If (C In ['A', 'S', 'V']) And (P < L) And (S[P + 1] In ['0'..'7']) And
       ((P + 1 = L) Or Not (S[P + 2] In ['0'..'9', 'A'..'Z'])) And Not (Prev In ['A'..'Z', '0'..'9']) Or
       ((C In ['A', 'S', 'V']) And (P < L) And (S[P + 1] In ['0'..'7']) And ((P + 1 = L) Or Not (S[P + 2] In ['0'..'9', 'A'..'Z'])) And
        (Prev In ['F', 'H', 'R', 'I', 'P', 'Q', 'Z']) And ((P = 2) Or Not (S[P - 2] In ['A'..'Z', '0'..'9']))) Then
    Begin
      R := R + C + '@';
      If NR <= 3 Then Rg[NR] := Ord(S[P + 1]) - 48;
      Inc(NR);
      Prev := '@';
      P := P + 2;
    End
    Else If (C In ['B', 'T']) And (P + 1 < L) And (S[P + 1] In ['0'..'7']) And (S[P + 2] In ['0'..'7']) And
            ((P + 2 = L) Or Not (S[P + 3] In ['0'..'9', 'A'..'Z'])) And Not (Prev In ['A'..'Z', '0'..'9']) Then
    Begin
      R := R + C + '@';
      If NR <= 3 Then Rg[NR] := (Ord(S[P + 1]) - 48) * 8 + Ord(S[P + 2]) - 48;
      Inc(NR);
      Prev := '@';
      P := P + 3;
    End
    Else
    Begin
      R := R + C;
      Prev := C;
      Inc(P);
    End;
  End;
  CalPat := R;
End;

{ virgule de plus haut niveau (hors apostrophes), la derniere }
Function CalComma(S : String) : LongInt;
Var K, P : LongInt; Q : Boolean;
Begin
  P := 0; Q := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '''' Then Q := Not Q;
    If (S[K] = ',') And Not Q Then P := K;
  End;
  CalComma := P;
End;

{ forme memoire "exp,Ah" / "exp," / ",Ah" : rend True, l'adresse (mot)
  et h }
Function CalMemRef(S : String; Var Adr, H : LongInt) : Boolean;
Var P : LongInt; E, R : String;
Begin
  CalMemRef := False;
  P := CalComma(S);
  If P = 0 Then Exit;
  E := Copy(S, 1, P - 1); R := Copy(S, P + 1, 255);
  If Pos(',', E) > 0 Then Exit;
  H := 0;
  If R <> '' Then
  Begin
    If (Length(R) <> 2) Or (R[1] <> 'A') Or Not (R[2] In ['0'..'7']) Then Exit;
    H := Ord(R[2]) - 48;
  End;
  If E = '' Then Adr := 0 Else Adr := CalAddrW(E);
  If ((Adr < 0) Or (Adr > $3FFFFF)) And ((CalPass = 2) Or CalKnown) Then CalError('adresse hors limites');
  Adr := Adr And $3FFFFF;
  CalMemRef := True;
End;

Procedure CalMachine(R, O : String);
Var I, J, K, Op, N, Adr, H : LongInt; C : Char; Rg, Rr : TRg4; Pr, Po : String; Nr, No : LongInt;
    Dummy2 : Boolean;

  Function IsConst(S : String) : Boolean;
  Begin
    IsConst := (S <> '') And (Pos(',', S) = 0) And (Pos('@', CalPat(S, Rr, Nr)) = 0);
  End;

Begin
  If (R = 'ERR') Or (R = 'EX') Or (R = 'PASS') Then
  Begin
    If O <> '' Then CalError('operande superflu');
    If R = 'ERR' Then CalEmit(0) Else If R = 'EX' Then CalIns(4, 0, 0, 0) Else CalIns(1, 0, 0, 0);
    Exit;
  End;
  Op := -1;
  If R = 'J' Then Op := 6 Else If R = 'R' Then Op := 7
  Else If R = 'JAZ' Then Op := 8 Else If R = 'JAN' Then Op := 9
  Else If R = 'JAP' Then Op := 10 Else If R = 'JAM' Then Op := 11
  Else If R = 'JSZ' Then Op := 12 Else If R = 'JSN' Then Op := 13
  Else If R = 'JSP' Then Op := 14 Else If R = 'JSM' Then Op := 15;
  If Op >= 0 Then
  Begin
    If (R = 'J') And (Length(O) = 3) And (O[1] = 'B') And (O[2] In ['0'..'7']) And (O[3] In ['0'..'7']) Then
      CalIns(5, 0, Ord(O[2]) - 48, Ord(O[3]) - 48)
    Else CalLongIns(Op, 0, O, 16777215, 2);
    Exit;
  End;
  If R = '' Then
  Begin
    CalError('instruction manquante');
    Exit;
  End;
  Pr := CalPat(R, Rg, Nr);
  Po := CalPat(O, Rr, No);
  { ---- resultat VL, VM, Bjk, Tjk, transferts en bloc, vecteurs ---- }
  If R = 'VL' Then
  Begin
    If Po = 'A@' Then CalIns(2, 0, 0, Rr[0]) Else CalError('registre A attendu');
    Exit;
  End;
  If R = 'VM' Then
  Begin
    If Po = 'S@' Then CalIns(3, 0, Rr[0], 0)
    Else If Po = '0' Then CalIns(3, 0, 0, 0)
    Else If (Copy(Po, 1, 3) = 'V@,') And (Length(Po) = 4) And (Po[4] In ['Z', 'N', 'P', 'M']) Then
      CalIns(125, 0, Rr[0], Pos(Po[4], 'ZNPM') - 1)
    Else CalError('forme non prise en charge : VM ' + O);
    Exit;
  End;
  If (Pr = 'B@') And (Po = 'A@') Then Begin CalIns(21, Rr[0], Rg[0] Shr 3, Rg[0]); Exit; End;
  If (Pr = 'T@') And (Po = 'S@') Then Begin CalIns(61, Rr[0], Rg[0] Shr 3, Rg[0]); Exit; End;
  If (Pr = 'B@,A@') And (Po = ',A@') And (Rr[0] = 0) Then Begin CalIns(28, Rg[1], Rg[0] Shr 3, Rg[0]); Exit; End;
  If (Pr = ',A@') And (Rg[0] = 0) And (Po = 'B@,A@') Then Begin CalIns(29, Rr[1], Rr[0] Shr 3, Rr[0]); Exit; End;
  If (Pr = 'T@,A@') And (Po = ',A@') And (Rr[0] = 0) Then Begin CalIns(30, Rg[1], Rg[0] Shr 3, Rg[0]); Exit; End;
  If (Pr = ',A@') And (Rg[0] = 0) And (Po = 'T@,A@') Then Begin CalIns(31, Rr[1], Rr[0] Shr 3, Rr[0]); Exit; End;
  If (Pr = 'V@,A@') Then
  Begin
    If Po = 'S@' Then CalIns(63, Rg[0], Rr[0], Rg[1])
    Else If Po = '0' Then CalIns(63, Rg[0], 0, Rg[1])
    Else CalError('forme non prise en charge : ' + R + ' ' + O);
    Exit;
  End;
  If ((Pr = ',A@,A@') Or (Pr = ',A@,1')) And (Rg[0] = 0) Then
  Begin
    If Po <> 'V@' Then CalError('registre V attendu')
    Else If Pr = ',A@,1' Then CalIns(127, 0, Rr[0], 0)
    Else CalIns(127, 0, Rr[0], Rg[1]);
    Exit;
  End;
  { ---- rangement en memoire : exp,Ah Ai / exp,Ah Si ---- }
  If (Pos(',', R) > 0) And ((Po = 'A@') Or (Po = 'S@')) Then
  Begin
    If CalMemRef(R, Adr, H) Then
    Begin
      If Po = 'A@' Then CalIns2(72 + H, Rr[0], Adr) Else CalIns2(88 + H, Rr[0], Adr);
    End
    Else CalError('reference memoire invalide : ' + R);
    Exit;
  End;
  C := R[1];
  If (Length(Pr) <> 2) Or (Pr[2] <> '@') Or Not (C In ['A', 'S', 'V']) Then
  Begin
    CalError('instruction non prise en charge : ' + R);
    Exit;
  End;
  I := Rg[0];
  J := Rr[0]; K := Rr[1];
  { ---- chargement memoire : Ai exp,Ah ; Si exp,Ah ---- }
  If (C In ['A', 'S']) And (Pos(',', O) > 0) And (Po <> 'V@,A@') And (Copy(O, 1, 1) <> '''') Then
  Begin
    If CalMemRef(O, Adr, H) Then
    Begin
      If C = 'A' Then CalIns2(64 + H, I, Adr) Else CalIns2(80 + H, I, Adr);
    End
    Else CalError('reference memoire invalide : ' + O);
    Exit;
  End;
  If C = 'A' Then
  Begin
    If Po = 'S@' Then CalIns(19, I, J, 0)
    Else If Po = 'VL' Then CalIns(19, I, 0, 1)
    Else If Po = 'B@' Then CalIns(20, I, J Shr 3, J)
    Else If Po = 'PS@' Then CalIns(22, I, J, 0)
    Else If Po = 'QS@' Then CalIns(22, I, J, 1)
    Else If Po = 'ZS@' Then CalIns(23, I, J, 0)
    Else If Po = 'A@' Then CalIns(24, I, 0, J)
    Else If Po = '-A@' Then CalIns(25, I, 0, J)
    Else If Po = 'A@+A@' Then CalIns(24, I, J, K)
    Else If Po = 'A@-A@' Then CalIns(25, I, J, K)
    Else If Po = 'A@*A@' Then CalIns(26, I, J, K)
    Else If (Copy(O, 1, 1) = '#') And IsConst(Copy(O, 2, 255)) Then CalLongIns(17, I, Copy(O, 2, 255), 4194303, 0)
    Else If IsConst(O) Then CalLongIns(16, I, O, 4194303, 0)
    Else CalError('forme non prise en charge : ' + R + ' ' + O);
    Exit;
  End;
  If C = 'S' Then
  Begin
    If Po = 'T@' Then CalIns(60, I, J Shr 3, J)
    Else If Po = 'V@,A@' Then CalIns(62, I, J, K)
    Else If (O = 'RT') Or (O = 'RTC') Then CalIns(58, I, 0, 0)
    Else If O = 'VM' Then CalIns(59, I, 0, 0)
    Else If Po = 'A@' Then CalIns(57, I, 0, J)
    Else If Po = '+A@' Then CalIns(57, I, 1, J)
    Else If Po = '+FA@' Then CalIns(57, I, 2, J)
    Else If Po = '/HS@' Then CalIns(56, I, J, 0)
    Else If Po = 'S@' Then CalIns(41, I, 0, J)
    Else If Po = '-S@' Then CalIns(49, I, 0, J)
    Else If Po = '-FS@' Then CalIns(51, I, 0, J)
    Else If Po = '#S@' Then CalIns(39, I, 0, J)
    Else If Po = 'S@&S@' Then CalIns(36, I, J, K)
    Else If Po = '#S@&S@' Then CalIns(37, I, K, J)
    Else If Po = 'S@\S@' Then CalIns(38, I, J, K)
    Else If Po = '#S@\S@' Then CalIns(39, I, J, K)
    Else If (Po = 'S@!S@&S@') And (Rr[1] = I) Then CalIns(40, I, J, Rr[2])
    Else If Po = 'S@!S@' Then CalIns(41, I, J, K)
    Else If Po = 'S@+S@' Then CalIns(48, I, J, K)
    Else If Po = 'S@-S@' Then CalIns(49, I, J, K)
    Else If Po = 'S@+FS@' Then CalIns(50, I, J, K)
    Else If Po = 'S@-FS@' Then CalIns(51, I, J, K)
    Else If Po = 'S@*FS@' Then CalIns(52, I, J, K)
    Else If Po = 'S@*HS@' Then CalIns(53, I, J, K)
    Else If Po = 'S@*RS@' Then CalIns(54, I, J, K)
    Else If Po = 'S@*IS@' Then CalIns(55, I, J, K)
    Else If (Po = 'S@,S@<A@') And (J = I) Then CalIns(46, I, K, Rr[2])
    Else If (Po = 'S@,S@>A@') And (K = I) Then CalIns(47, I, J, Rr[2])
    Else If (Copy(Po, 1, 3) = 'S@<') Or (Copy(Po, 1, 3) = 'S@>') Then
    Begin
      N := CalExpr(Copy(O, 4, 255));
      If (N < 0) Or (N > 64) Then CalError('decalage hors limites (0 a 64)');
      If (I = 0) And (J <> 0) Then
      Begin
        If Po[3] = '<' Then CalIns(42, J, (N Shr 3) And 7, N) Else CalIns(43, J, ((64 - N) Shr 3) And 7, 64 - N);
      End
      Else If J <> I Then CalError('le decalage se fait dans le meme registre (Si Si<n)')
      Else If Po[3] = '<' Then CalIns(44, I, (N Shr 3) And 7, N)
      Else CalIns(45, I, ((64 - N) Shr 3) And 7, 64 - N);
    End
    Else If (Copy(O, 1, 1) = '<') Or (Copy(O, 1, 1) = '>') Then
    Begin
      N := CalExpr(Copy(O, 2, 255));
      If (N < 0) Or (N > 64) Then CalError('masque hors limites (0 a 64)');
      If O[1] = '<' Then CalIns(34, I, ((64 - N) Shr 3) And 7, 64 - N)
      Else CalIns(35, I, (N Shr 3) And 7, N);
    End
    Else If (Copy(O, 1, 1) = '#') And IsConst(Copy(O, 2, 255)) Then CalLongIns(33, I, Copy(O, 2, 255), 4194303, 0)
    Else If IsConst(O) Then CalLongIns(32, I, O, 4194303, 0)
    Else CalError('forme non prise en charge : ' + R + ' ' + O);
    Exit;
  End;
  { C = 'V' }
  Op := -1;
  If (Po = ',A@,A@') And (J = 0) Then CalIns(126, I, 0, K)
  Else If (Po = ',A@,1') And (J = 0) Then CalIns(126, I, 0, 0)
  Else If Po = '/HV@' Then CalIns(124, I, J, 0)
  Else If Po = 'PV@' Then CalIns(124, I, J, 1)
  Else If Po = 'QV@' Then CalIns(124, I, J, 2)
  Else If Po = 'S@!V@&VM' Then CalIns(102, I, J, K)
  Else If Po = 'V@!V@&VM' Then CalIns(103, I, J, K)
  Else If Po = 'V@<A@' Then CalIns(104, I, J, K)
  Else If Po = 'V@>A@' Then CalIns(105, I, J, K)
  Else If (Po = 'V@,V@<A@') And (J = K) Then CalIns(106, I, J, Rr[2])
  Else If (Po = 'V@,V@>A@') And (J = K) Then CalIns(107, I, J, Rr[2])
  Else
  Begin
    If Po = 'S@&V@' Then Op := 96 Else If Po = 'V@&V@' Then Op := 97
    Else If Po = 'S@!V@' Then Op := 98 Else If Po = 'V@!V@' Then Op := 99
    Else If Po = 'S@\V@' Then Op := 100 Else If Po = 'V@\V@' Then Op := 101
    Else If Po = 'S@+V@' Then Op := 108 Else If Po = 'V@+V@' Then Op := 109
    Else If Po = 'S@-V@' Then Op := 110 Else If Po = 'V@-V@' Then Op := 111
    Else If Po = 'S@*FV@' Then Op := 112 Else If Po = 'V@*FV@' Then Op := 113
    Else If Po = 'S@*HV@' Then Op := 114 Else If Po = 'V@*HV@' Then Op := 115
    Else If Po = 'S@*RV@' Then Op := 116 Else If Po = 'V@*RV@' Then Op := 117
    Else If Po = 'S@*IV@' Then Op := 118 Else If Po = 'V@*IV@' Then Op := 119
    Else If Po = 'S@+FV@' Then Op := 120 Else If Po = 'V@+FV@' Then Op := 121
    Else If Po = 'S@-FV@' Then Op := 122 Else If Po = 'V@-FV@' Then Op := 123;
    If Op >= 0 Then CalIns(Op, I, J, K)
    Else CalError('forme non prise en charge : ' + R + ' ' + O);
  End;
  Dummy2 := False;
End;

{ mot de 64 bits d'une constante de CON ou DATA : reel (avec un point),
  'texte' (8 caracteres cadres a gauche), sinon expression }
Function CalConWord(T : String) : Int64;
Var Ok : Boolean; D : Double; K : LongInt; W : Int64; V : LongInt;
Begin
  If (Length(T) >= 2) And (T[1] = '''') Then
  Begin
    W := 0;
    Delete(T, 1, 1);
    If (T <> '') And (T[Length(T)] = '''') Then Delete(T, Length(T), 1);
    For K := 1 To 8 Do
      If K <= Length(T) Then W := (W Shl 8) Or Ord(T[K]) Else W := (W Shl 8) Or 32;
    CalConWord := W;
    Exit;
  End;
  If (Length(T) > 12) And (Copy(T, 1, 2) = 'O''') Then
  Begin
    { mot complet en octal (22 chiffres) }
    W := 0;
    For K := 3 To Length(T) Do
      If T[K] In ['0'..'7'] Then W := (W Shl 3) Or (Ord(T[K]) - 48)
      Else CalError('chiffre octal invalide : ' + T);
    CalConWord := W;
    Exit;
  End;
  If (Pos('.', T) > 0) And (T[1] In ['0'..'9', '-', '+', '.']) Then
  Begin
    D := StrToD(T, Ok);
    If Not Ok Then CalError('reel invalide : ' + T);
    CalConWord := DToCray(D);
    Exit;
  End;
  V := CalExpr(T);
  CalConWord := V;
End;

Procedure CalEmitWord(W : Int64);
Begin
  CalEmit(LongInt(ShrQ(W, 48) And $FFFF));
  CalEmit(LongInt(ShrQ(W, 32) And $FFFF));
  CalEmit(LongInt(ShrQ(W, 16) And $FFFF));
  CalEmit(LongInt(W And $FFFF));
End;

Procedure CalAlign;
Begin
  While (CalPC And 3) <> 0 Do CalEmit(0);
End;

{ liste d'elements separes par des virgules (hors apostrophes) }
Function CalItem(Var O : String) : String;
Var K : LongInt; Q : Boolean;
Begin
  Q := False; K := 1;
  While (K <= Length(O)) And ((O[K] <> ',') Or Q) Do
  Begin
    If O[K] = '''' Then Q := Not Q;
    Inc(K);
  End;
  CalItem := Copy(O, 1, K - 1);
  Delete(O, 1, K);
End;

{ listage de CAL sur 80 colonnes : la ligne source est recomposee en
  colonnes fixes (etiquette, resultat, operande, commentaire) et ce qui
  depasse la colonne 79 continue sur les lignes suivantes, sous la
  colonne Ind }
Function CalCompact(S : String) : String;
Var F : Array[0..2] Of String; N, I : LongInt; Q : Boolean; R : String;
Begin
  F[0] := ''; F[1] := ''; F[2] := '';
  I := 1;
  If (S <> '') And (S[1] <> ' ') Then
  Begin
    While (I <= Length(S)) And (S[I] <> ' ') Do
    Begin
      F[0] := F[0] + S[I];
      Inc(I);
    End;
  End;
  For N := 1 To 2 Do
  Begin
    While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
    Q := False;
    While (I <= Length(S)) And (Q Or (S[I] <> ' ')) Do
    Begin
      If S[I] = '''' Then Q := Not Q;
      F[N] := F[N] + S[I];
      Inc(I);
    End;
  End;
  While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
  R := PadR(F[0], 8) + ' ' + PadR(F[1], 9) + ' ' + F[2];
  If I <= Length(S) Then R := PadR(R, 28) + ' ' + Copy(S, I, 255);
  CalCompact := TrimR(R);
End;

Procedure CalListOut(L : String; Ind : LongInt);
Var P : LongInt;
Begin
  While Length(L) > 78 Do
  Begin
    P := 78;
    While (P > Ind + 8) And (L[P] <> ' ') Do Dec(P);
    If P <= Ind + 8 Then P := 78;
    DsWriteLn(CalListDs, TrimR(Copy(L, 1, P)));
    L := PadR('', Ind) + TrimS(Copy(L, P + 1, 255));
  End;
  DsWriteLn(CalListDs, L);
End;

Procedure CalParseLine;
Var S, LabelName, R, O, T, L : String; P, I, N : LongInt; V, Start : LongInt; W : Boolean;
Begin
  S := CalRaw;
  { majuscules hors des chaines }
  W := False;
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '''' Then W := Not W;
    If Not W And (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
    If S[I] = Chr(9) Then S[I] := ' ';
  End;
  Start := CalPC;
  CalLineErr := '';
  If (S = '') Or (S[1] = '*') Then
  Begin
    If (CalPass = 2) And (CalListDs >= 0) Then
    Begin
      If Copy(CalRaw, 1, 1) = '*' Then CalListOut(PadL(IStr(CalLineNo), 4) + PadR('', 24) + '* ' + TrimS(Copy(CalRaw, 2, 255)), 30)
      Else CalListOut(PadL(IStr(CalLineNo), 4), 30);
    End;
    Exit;
  End;
  W := False;
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '''' Then W := Not W;
    If (S[I] = ';') And Not W Then
    Begin
      Delete(S, I, 255);
      Break;
    End;
  End;
  If TrimS(S) = '' Then Exit;
  LabelName := '';
  If S[1] > ' ' Then
  Begin
    LabelName := CalToken(S);
    If LabelName[Length(LabelName)] = ':' Then Delete(LabelName, Length(LabelName), 1);
  End;
  R := CalToken(S);
  O := CalToken(S);
  If (R = 'EQU') Or (R = '=') Then
  Begin
    V := CalExpr(O);
    If (CalPass = 1) And Not CalKnown Then CalError('EQU exige des symboles deja definis');
    CalDefine(LabelName, V, CalWordRef And Not CalParcRef);
  End
  Else
  Begin
    If (R = 'CON') Or (R = 'DATA') Or (R = 'BSS') Or (R = 'BSSZ') Or (R = 'ALIGN') Then
    Begin
      CalAlign;
      Start := CalPC;
      If LabelName <> '' Then CalDefine(LabelName, CalPC Div 4, True);
    End
    Else If LabelName <> '' Then CalDefine(LabelName, CalPC, False);
    If R = '' Then
    Else If R = 'END' Then CalFinished := True
    Else If (R = 'IDENT') Or (R = 'TITLE') Or (R = 'SUBTITLE') Or (R = 'COMMENT') Or (R = 'SPACE') Or
            (R = 'EJECT') Or (R = 'LIST') Or (R = 'ENTRY') Or (R = 'ALIGN') Then
    Begin
      If R = 'IDENT' Then CalIdent := O;
    End
    Else If R = 'START' Then CalStartName := O
    Else If R = 'EXT' Then CalError('EXT : pas d''editeur de liens (image absolue)')
    Else If R = 'BASE' Then
    Begin
      If O = 'D' Then CalRadix := 10 Else If O = 'O' Then CalRadix := 8
      Else If O = 'H' Then CalRadix := 16 Else If O = 'M' Then CalRadix := 10
      Else CalError('BASE attend D, O ou H');
    End
    Else If R = 'ORG' Then
    Begin
      V := CalAddrP(O);
      If Not CalKnown Then CalError('ORG exige une valeur connue');
      If (V < CalPC) Or (V >= CalMaxPar) Then CalError('ORG hors limites ou en arriere')
      Else
      Begin
        CalPC := V;
        If CalPC > CalSize Then CalSize := CalPC;
      End;
    End
    Else If (R = 'BSS') Or (R = 'BSSZ') Then
    Begin
      V := CalExpr(O);
      If Not CalKnown Then CalError('BSS exige une valeur connue');
      If (V < 0) Or (V > (CalMaxPar - CalPC) Div 4) Then CalError('BSS hors limites')
      Else
      Begin
        CalPC := CalPC + V * 4;
        If CalPC > CalSize Then CalSize := CalPC;
      End;
    End
    Else If (R = 'CON') Or (R = 'DATA') Then
    Begin
      Repeat
        T := TrimS(CalItem(O));
        If (R = 'DATA') And (Length(T) >= 2) And (T[1] = '''') Then
        Begin
          { chaine : 8 caracteres par mot, completee de blancs }
          Delete(T, 1, 1);
          If (T <> '') And (T[Length(T)] = '''') Then Delete(T, Length(T), 1);
          I := 1;
          While I < Length(T) Do
          Begin
            If (T[I] = '''') And (T[I + 1] = '''') Then Delete(T, I, 1);
            Inc(I);
          End;
          N := (Length(T) + 7) Div 8;
          If N = 0 Then N := 1;
          For I := 0 To N - 1 Do CalEmitWord(CalConWord('''' + Copy(T, I * 8 + 1, 8) + ''''));
        End
        Else If T <> '' Then CalEmitWord(CalConWord(T));
      Until O = '';
    End
    Else If R = 'PARCEL' Then
    Begin
      Repeat
        T := CalItem(O);
        V := CalExpr(T);
        If (V < 0) Or (V > 65535) Then CalError('PARCEL hors limites');
        CalEmit(V);
      Until O = '';
    End
    Else CalMachine(R, O);
  End;
  If (CalPass = 2) And (CalListDs >= 0) Then
  Begin
    L := PadL(IStr(CalLineNo), 4) + ' ';
    If CalPC > Start Then
      L := L + OctL(Start Div 4, 6) + Chr(Ord('a') + (Start And 3)) + ' '
    Else L := L + PadR('', 8);
    T := '';
    For I := 0 To MinL(CalPC - Start, 2) - 1 Do
      T := T + OctL((CalCode^[(Start + I) * 2] Shl 8) Or CalCode^[(Start + I) * 2 + 1], 6) + ' ';
    If CalPC - Start > 2 Then T := Copy(T, 1, 13) + '+';
    L := L + PadR(T, 14) + ' ' + CalCompact(CalRaw);
    CalListOut(L, 57);
    If CalLineErr <> '' Then DsWriteLn(CalListDs, ' *** ERREUR : ' + CalLineErr);
  End;
End;

{ assemble les lignes Src[0..N-1] ; le listage va dans ListDs (-1 : pas
  de listage) ; rend le nombre d'erreurs }
Function CalAssemble(Src : PLines; N : LongInt; ListDs : LongInt) : LongInt;
Var K, P1E : LongInt; P1Msg : String;
Begin
  If CalCode = Nil Then CalCode := BigMem(CalMaxPar * 2);
  CalCount := 0; CalErrors := 0; CalErrMsg := ''; CalIdent := ''; CalStartName := '';
  CalListDs := ListDs;
  For CalPass := 1 To 2 Do
  Begin
    CalPC := 0; CalSize := 0; CalRadix := 10; CalFinished := False;
    P1E := 0;
    If CalPass = 2 Then
    Begin
      FillChar(CalCode^, CalMaxPar * 2, 0);
      { le listage montre les erreurs : la deuxieme passe se fait toujours }
      P1E := CalErrors;
      P1Msg := CalErrMsg;
      CalErrors := 0;
      CalErrMsg := '';
    End;
    K := 0;
    While (K < N) And Not CalFinished Do
    Begin
      CalRaw := Src^[K];
      CalLineNo := K + 1;
      CalParseLine;
      Inc(K);
    End;
  End;
  If P1E > CalErrors Then
  Begin
    CalErrors := P1E;
    If CalErrMsg = '' Then CalErrMsg := P1Msg;
  End;
  CalEntry := 0;
  If CalStartName <> '' Then
  Begin
    K := CalFind(CalStartName);
    If K = 0 Then
    Begin
      Inc(CalErrors);
      If CalErrMsg = '' Then CalErrMsg := 'START : symbole inconnu ' + CalStartName;
    End
    Else If CalSym[K].IsWord Then CalEntry := CalSym[K].Value * 4
    Else CalEntry := CalSym[K].Value;
  End;
  CalAssemble := CalErrors;
End;

{ ecrit l'image absolue dans le jeu I ('CRAY-1CA', jeu reel du Cray-1) :
  en-tete de CRAYRUN (signature, mots de code, mots de donnees, entree en
  parcels) puis les parcels ; Sym : ajoute la table des symboles des
  etiquettes de donnees (DEBUG) }
Procedure CalWriteImage(I : LongInt; Sym : Boolean);
Var B : PBytes; N, CW, K, P : LongInt;
  Procedure Put64(Q, V : LongInt);
  Var J : LongInt;
  Begin
    For J := 0 To 7 Do B^[Q + J] := 0;
    B^[Q + 4] := (V Shr 24) And 255; B^[Q + 5] := (V Shr 16) And 255;
    B^[Q + 6] := (V Shr 8) And 255; B^[Q + 7] := V And 255;
  End;
Begin
  CW := (CalSize + 3) Div 4;
  N := 32 + CW * 8;
  B := BigMem(N + 8);
  If B = Nil Then Exit;
  B^[0] := Ord('C'); B^[1] := Ord('R'); B^[2] := Ord('A'); B^[3] := Ord('Y');
  B^[4] := Ord('-'); B^[5] := Ord('1'); B^[6] := Ord('C'); B^[7] := Ord('A');
  Put64(8, CW); Put64(16, 0); Put64(24, CalEntry);
  If CalSize > 0 Then Move(CalCode^[0], B^[32], CalSize * 2);
  DsFreeBuf(I);
  DsWriteRaw(I, B^[0], N);
  BigFree(B, N + 8);
  If Sym Then
  Begin
    { symboles : 8 octets 'SYMTAB  ' puis 17 octets par symbole }
    P := 8;
    RecBuf[0] := Ord('S'); RecBuf[1] := Ord('Y'); RecBuf[2] := Ord('M'); RecBuf[3] := Ord('T');
    RecBuf[4] := Ord('A'); RecBuf[5] := Ord('B'); RecBuf[6] := 32; RecBuf[7] := 32;
    For K := 1 To CalCount Do
      If CalSym[K].IsWord And (P + 17 < SizeOf(RecBuf)) And (K < 256) Then
      Begin
        FillChar(RecBuf[P], 17, 32);
        Move(CalSym[K].Name[1], RecBuf[P], MinL(8, Length(CalSym[K].Name)));
        RecBuf[P + 8] := CalSym[K].Value And 255; RecBuf[P + 9] := (CalSym[K].Value Shr 8) And 255;
        RecBuf[P + 10] := (CalSym[K].Value Shr 16) And 255; RecBuf[P + 11] := 0;
        RecBuf[P + 12] := Ord('O');
        RecBuf[P + 13] := 1; RecBuf[P + 14] := 0; RecBuf[P + 15] := 0; RecBuf[P + 16] := 0;
        P := P + 17;
      End;
    DsWriteRaw(I, RecBuf[0], P);
  End;
  DS[I].Pos := 0;
End;

{ ==================================================================== }
{ CFT : compilateur Fortran minimal (traduit en CAL)                    }
{ ==================================================================== }
{ Source en format fixe (colonne 1 C ou * : commentaire, 1-5 etiquette,
  6 suite, 7-72 instruction ; une tabulation apres l'etiquette est
  admise). Les blancs hors des chaines sont retires, comme en Fortran.
  Code produit : expressions dans une pile de registres S1 a S5 (S6, S7
  et S0 de travail), entiers sur 64 bits (multiplication et division par
  les requetes EX 30 et 31, le Cray-1 n'ayant pas de multiplication
  entiere sur S), reels au format du Cray-1 (+F, *R, division par /H et
  l'iteration *I), comparaisons par S0 et JSZ/JSN/JSP/JSM. Les
  variables sont en memoire statique (etiquettes V<nom>, attribut mot).
  Boucles vectorisees : DO sur un tableau a une dimension, pas de 1,
  corps fait d'affectations A(I) = expression de A(I), de scalaires et de
  constantes (reels : + - * / ; entiers : + -) : decoupage en tranches de
  VL = 64 (A1 indice, A2 reste), operandes charges par V ,A0,1, calcul
  dans V1 a V5 (V6, V7 de travail), rangement par ,A0,1 V. }

Const
  FMaxSym = 300;
  FMaxSt = 3000;
  FMaxOut = 30000;
  FMaxK = 600;

Type
  TStr = String;
  TStrs = Array[0..2999] Of String;
  PStrs = ^TStrs;

Var
  FSt : PStrs;                     { instructions (sans blancs) }
  FStLab, FStLine : Array[0..FMaxSt - 1] Of LongInt;
  FStN : LongInt;
  FOut : PLines;                   { code CAL produit }
  FOutN : LongInt;
  FSymN : LongInt;
  FName : Array[0..FMaxSym - 1] Of String[8];
  FType : Array[0..FMaxSym - 1] Of Char;      { I, R }
  FD1, FD2 : Array[0..FMaxSym - 1] Of LongInt;
  FIsPar : Array[0..FMaxSym - 1] Of Boolean;
  FPVal : Array[0..FMaxSym - 1] Of Int64;
  FKN : LongInt;
  FKVal : Array[0..FMaxK - 1] Of Int64;
  FXN : LongInt;                   { chaines X1... }
  FXText : Array[0..199] Of String[80];
  FDN : LongInt;                   { temporaires D1... }
  FZN : LongInt;                   { etiquettes internes Z1... }
  FErrN, FLineNo, FVecN : LongInt;
  FErrMsg, FProgName : String;
  FS : String;                     { instruction en cours }
  FP : LongInt;                    { position dans FS }
  FFail : Boolean;                 { erreur dans l'instruction }
  FListDs : LongInt;
  FNotes : Array[0..FMaxSt - 1] Of Byte;  { 1 : boucle vectorisee }
  { DO en cours }
  FDoN : LongInt;
  FDoLab : Array[0..19] Of LongInt;
  FDoVar : Array[0..19] Of LongInt;
  FDoTop, FDoExit, FDoLim : Array[0..19] Of LongInt;
  FDoStep : Array[0..19] Of LongInt;
  { IF ... THEN en cours }
  FIfN : LongInt;
  FIfEnd, FIfNext : Array[0..19] Of LongInt;
  { DATA : valeurs initiales }
  FInitN : LongInt;
  FInitSym, FInitIdx : Array[0..999] Of LongInt;
  FInitVal : Array[0..999] Of Int64;
  FVecMode : Boolean;
  FImplNone : Boolean;
  FErrK : LongInt;                 { erreurs gardees pour le listage }
  FErrLine : Array[0..49] Of LongInt;
  FErrText : Array[0..49] Of String[70];

Procedure FErr(S : String);
Begin
  If FFail Then Exit;
  FFail := True;
  Inc(FErrN);
  If FErrMsg = '' Then FErrMsg := 'ligne ' + IStr(FLineNo) + ' : ' + S;
  If FErrK < 50 Then
  Begin
    FErrLine[FErrK] := FLineNo;
    FErrText[FErrK] := Copy(S, 1, 70);
    Inc(FErrK);
  End;
End;

Procedure FEmitL(S : String);
Begin
  If FOutN >= FMaxOut Then
  Begin
    FErr('programme trop grand');
    Exit;
  End;
  FOut^[FOutN] := S;
  Inc(FOutN);
End;

{ une instruction CAL : champ resultat et champ operande }
Procedure FE(R, O : String);
Begin
  FEmitL('         ' + PadR(R, 9) + ' ' + O);
End;

Procedure FLab(L : String);
Begin
  FEmitL(L);
End;

Function FNewZ : String;
Begin
  Inc(FZN);
  FNewZ := 'Z' + IStr(FZN);
End;

Function SR(N : LongInt) : String;
Begin
  SR := 'S' + IStr(N);
End;

Function VR(N : LongInt) : String;
Begin
  VR := 'V' + IStr(N);
End;

{ requete EX : code, registres i et j }
Procedure FExReq(C, I, J : LongInt);
Begin
  FE('S0', IStr(C + 256 * I + 4096 * J));
  FE('EX', '');
End;

Function FSymFind(N : String) : LongInt;
Var K : LongInt;
Begin
  FSymFind := -1;
  For K := 0 To FSymN - 1 Do
    If FName[K] = N Then
    Begin
      FSymFind := K;
      Exit;
    End;
End;

Function FImplType(N : String) : Char;
Begin
  If (N <> '') And (N[1] In ['I'..'N']) Then FImplType := 'I' Else FImplType := 'R';
End;

Function FSymAdd(N : String) : LongInt;
Var K : LongInt;
Begin
  K := FSymFind(N);
  If K < 0 Then
  Begin
    If FSymN >= FMaxSym Then
    Begin
      FErr('trop de variables');
      FSymAdd := 0;
      Exit;
    End;
    K := FSymN;
    Inc(FSymN);
    FName[K] := N;
    FType[K] := FImplType(N);
    FD1[K] := 0; FD2[K] := 0;
    FIsPar[K] := False; FPVal[K] := 0;
  End;
  FSymAdd := K;
End;

{ constante de 64 bits : etiquette Kn }
Function FConst(V : Int64) : String;
Var K : LongInt;
Begin
  For K := 0 To FKN - 1 Do
    If FKVal[K] = V Then
    Begin
      FConst := 'K' + IStr(K + 1);
      Exit;
    End;
  If FKN >= FMaxK Then
  Begin
    FErr('trop de constantes');
    FConst := 'K1';
    Exit;
  End;
  FKVal[FKN] := V;
  Inc(FKN);
  FConst := 'K' + IStr(FKN);
End;

Procedure FLoadConst(R : LongInt; V : Int64; T : Char);
Begin
  If (T = 'I') And (V >= -4194304) And (V <= 4194303) Then FE(SR(R), I64Str(V))
  Else FE(SR(R), FConst(V) + ',');
End;

{ ------------------------------------------------- analyse lexicale }

Function FCh : Char;
Begin
  If FP <= Length(FS) Then FCh := FS[FP] Else FCh := #0;
End;

Function FAt(T : String) : Boolean;
Begin
  FAt := Copy(FS, FP, Length(T)) = T;
End;

Function FEat(T : String) : Boolean;
Begin
  If FAt(T) Then
  Begin
    FP := FP + Length(T);
    FEat := True;
  End
  Else FEat := False;
End;

Procedure FNeed(T : String);
Begin
  If Not FEat(T) Then FErr('"' + T + '" attendu pres de "' + Copy(FS, FP, 12) + '"');
End;

Function FIdent : String;
Var S : String;
Begin
  S := '';
  If FCh In ['A'..'Z'] Then
    While FCh In ['A'..'Z', '0'..'9', '_', '$'] Do
    Begin
      S := S + FCh;
      Inc(FP);
    End;
  If Length(S) > 8 Then S := Copy(S, 1, 8);
  FIdent := S;
End;

Function FIsRelOp : Boolean;
Begin
  FIsRelOp := FAt('.EQ.') Or FAt('.NE.') Or FAt('.LT.') Or FAt('.LE.') Or FAt('.GT.') Or FAt('.GE.') Or
              FAt('.AND.') Or FAt('.OR.') Or FAt('.NOT.') Or FAt('.TRUE.') Or FAt('.FALSE.');
End;

{ nombre : entier ou reel ; T rend I ou R, V le mot }
Function FNumber(Var V : Int64; Var T : Char) : Boolean;
Var S : String; Ok : Boolean; D : Double; Save : LongInt;
Begin
  FNumber := False;
  Save := FP;
  S := '';
  While FCh In ['0'..'9'] Do Begin S := S + FCh; Inc(FP); End;
  T := 'I';
  If (FCh = '.') And Not FIsRelOp Then
  Begin
    T := 'R';
    S := S + '.';
    Inc(FP);
    While FCh In ['0'..'9'] Do Begin S := S + FCh; Inc(FP); End;
  End;
  If (S = '') Or (S = '.') Then
  Begin
    FP := Save;
    Exit;
  End;
  If (FCh In ['E', 'D']) And ((Copy(FS, FP + 1, 1) >= '0') And (Copy(FS, FP + 1, 1) <= '9') Or
     (Copy(FS, FP + 1, 1) = '-') Or (Copy(FS, FP + 1, 1) = '+')) Then
  Begin
    T := 'R';
    S := S + 'E';
    Inc(FP);
    If FCh In ['+', '-'] Then Begin S := S + FCh; Inc(FP); End;
    While FCh In ['0'..'9'] Do Begin S := S + FCh; Inc(FP); End;
  End;
  If T = 'I' Then
  Begin
    V := StrToI64(S, Ok);
  End
  Else
  Begin
    D := StrToD(S, Ok);
    V := DToCray(D);
  End;
  If Not Ok Then FErr('nombre invalide : ' + S);
  FNumber := True;
End;

{ ------------------------------------------------- expressions }

Function FExpr(D : LongInt) : Char; Forward;

Procedure FConv(R : LongInt; From, Dest : Char);
Begin
  If From = Dest Then Exit;
  If Dest = 'R' Then FExReq(33, R, 0) Else FExReq(34, R, 0);
End;

{ indice de tableau dans A7 (le registre S de profondeur D sert de
  travail) ; rend l'expression d'adresse de base }
Function FIndex(K, D : LongInt) : String;
Var T : Char;
Begin
  FIndex := 'V' + FName[K] + '-1';
  If D + 2 > 5 Then
  Begin
    FErr('expression trop complexe');
    Exit;
  End;
  T := FExpr(D);
  FConv(D + 1, T, 'I');
  If FD2[K] > 0 Then
  Begin
    FNeed(',');
    T := FExpr(D + 1);
    FConv(D + 2, T, 'I');
    FE('A7', SR(D + 2));
    FE('A6', IStr(FD1[K]));
    FE('A7', 'A7*A6');
    FE('A6', SR(D + 1));
    FE('A7', 'A7+A6');
    FIndex := 'V' + FName[K] + '-1-' + IStr(FD1[K]);
  End
  Else FE('A7', SR(D + 1));
  FNeed(')');
End;

Function FIntrinsic(N : String) : LongInt;
Const L : Array[1..18] Of String[6] = ('ABS', 'IABS', 'SQRT', 'SIN', 'COS', 'EXP', 'ALOG', 'LOG', 'ATAN', 'MOD',
  'FLOAT', 'REAL', 'INT', 'IFIX', 'NINT', 'MAX', 'MIN', 'SECOND');
Var K : LongInt;
Begin
  FIntrinsic := 0;
  For K := 1 To 18 Do
    If L[K] = N Then
    Begin
      FIntrinsic := K;
      Exit;
    End;
End;

{ appel d'une fonction intrinseque, resultat dans S(D+1) }
Function FCallIntr(F, D : LongInt) : Char;
Var T, T2 : Char; Z1 : String;
Begin
  FCallIntr := 'R';
  If F = 18 Then
  Begin
    FNeed(')');
    FExReq(50, D + 1, 0);
    Exit;
  End;
  T := FExpr(D);
  Case F Of
    1, 2 :
      Begin
        If T = 'I' Then FExReq(45, D + 1, 0) Else FExReq(44, D + 1, 0);
        FCallIntr := T;
      End;
    3..9 :
      Begin
        FConv(D + 1, T, 'R');
        Case F Of
          3 : FExReq(35, D + 1, 0);
          4 : FExReq(36, D + 1, 0);
          5 : FExReq(37, D + 1, 0);
          6 : FExReq(38, D + 1, 0);
          7, 8 : FExReq(39, D + 1, 0);
          9 : FExReq(40, D + 1, 0);
        End;
      End;
    10 :
      Begin
        FNeed(',');
        If D + 2 > 5 Then Begin FErr('expression trop complexe'); Exit; End;
        T2 := FExpr(D + 1);
        FConv(D + 1, T, 'I'); FConv(D + 2, T2, 'I');
        FExReq(32, D + 1, D + 2);
        FCallIntr := 'I';
      End;
    11, 12 : FConv(D + 1, T, 'R');
    13, 14 : Begin FConv(D + 1, T, 'I'); FCallIntr := 'I'; End;
    15 :
      Begin
        If T = 'R' Then FExReq(46, D + 1, 0);
        FCallIntr := 'I';
      End;
    16, 17 :
      Begin
        If D + 2 > 5 Then Begin FErr('expression trop complexe'); Exit; End;
        While FEat(',') Do
        Begin
          T2 := FExpr(D + 1);
          If T <> T2 Then
          Begin
            FConv(D + 1, T, 'R'); FConv(D + 2, T2, 'R');
            T := 'R';
          End;
          If T = 'I' Then FE('S0', SR(D + 1) + '-' + SR(D + 2)) Else FE('S0', SR(D + 1) + '-F' + SR(D + 2));
          Z1 := FNewZ;
          { MAX : S0 = a - b < 0 -> prendre b ; MIN : S0 >= 0 -> b }
          If F = 16 Then FE('JSP', Z1) Else FE('JSM', Z1);
          FE(SR(D + 1), SR(D + 2));
          FLab(Z1);
        End;
        FCallIntr := T;
      End;
  End;
  FNeed(')');
End;

Function FPrimary(D : LongInt) : Char;
Var V : Int64; T : Char; N, B : String; K, F : LongInt;
Begin
  FPrimary := 'I';
  If D + 1 > 5 Then
  Begin
    FErr('expression trop complexe');
    Exit;
  End;
  If FEat('(') Then
  Begin
    FPrimary := FExpr(D);
    FNeed(')');
    Exit;
  End;
  If (FCh In ['0'..'9']) Or ((FCh = '.') And Not FIsRelOp) Then
  Begin
    If FNumber(V, T) Then
    Begin
      FLoadConst(D + 1, V, T);
      FPrimary := T;
    End
    Else FErr('nombre attendu');
    Exit;
  End;
  N := FIdent;
  If N = '' Then
  Begin
    FErr('expression invalide pres de "' + Copy(FS, FP, 12) + '"');
    Exit;
  End;
  K := FSymFind(N);
  If FEat('(') Then
  Begin
    If (K >= 0) And (FD1[K] > 0) Then
    Begin
      B := FIndex(K, D);
      FE(SR(D + 1), B + ',A7');
      FPrimary := FType[K];
      Exit;
    End;
    F := FIntrinsic(N);
    If F = 0 Then
    Begin
      FErr('fonction ou tableau inconnu : ' + N);
      Exit;
    End;
    FPrimary := FCallIntr(F, D);
    Exit;
  End;
  If K < 0 Then
  Begin
    If FImplNone Then FErr('variable non declaree : ' + N);
    K := FSymAdd(N);
  End;
  If FIsPar[K] Then FLoadConst(D + 1, FPVal[K], FType[K])
  Else
  Begin
    If FD1[K] > 0 Then FErr('tableau sans indice : ' + N);
    FE(SR(D + 1), 'V' + N + ',');
  End;
  FPrimary := FType[K];
End;

Function FFactor(D : LongInt) : Char;
Var T, T2 : Char;
Begin
  T := FPrimary(D);
  If FAt('**') Then
  Begin
    FP := FP + 2;
    If D + 2 > 5 Then Begin FErr('expression trop complexe'); FFactor := T; Exit; End;
    T2 := FFactor(D + 1);
    If (T = 'I') And (T2 = 'I') Then FExReq(42, D + 1, D + 2)
    Else If (T = 'R') And (T2 = 'I') Then FExReq(43, D + 1, D + 2)
    Else
    Begin
      FConv(D + 1, T, 'R'); FConv(D + 2, T2, 'R');
      FExReq(41, D + 1, D + 2);
      T := 'R';
    End;
  End;
  FFactor := T;
End;

{ operation binaire Sa := Sa op Sb }
Procedure FBinOp(Op : Char; T : Char; A, B : LongInt);
Begin
  If T = 'I' Then
    Case Op Of
      '+' : FE(SR(A), SR(A) + '+' + SR(B));
      '-' : FE(SR(A), SR(A) + '-' + SR(B));
      '*' : FExReq(30, A, B);
      '/' : FExReq(31, A, B);
    End
  Else
    Case Op Of
      '+' : FE(SR(A), SR(A) + '+F' + SR(B));
      '-' : FE(SR(A), SR(A) + '-F' + SR(B));
      '*' : FE(SR(A), SR(A) + '*R' + SR(B));
      '/' :
        Begin
          FE('S7', '/H' + SR(B));
          FE('S6', 'S7*I' + SR(B));
          FE('S7', 'S7*FS6');
          FE(SR(A), SR(A) + '*RS7');
        End;
    End;
End;

Function FTerm(D : LongInt) : Char;
Var T, T2 : Char; Op : Char;
Begin
  T := FFactor(D);
  While ((FCh = '*') And Not FAt('**')) Or (FCh = '/') Do
  Begin
    Op := FCh;
    Inc(FP);
    If D + 2 > 5 Then Begin FErr('expression trop complexe'); FTerm := T; Exit; End;
    T2 := FFactor(D + 1);
    If T <> T2 Then
    Begin
      FConv(D + 1, T, 'R'); FConv(D + 2, T2, 'R');
      T := 'R';
    End;
    FBinOp(Op, T, D + 1, D + 2);
  End;
  FTerm := T;
End;

Function FExpr(D : LongInt) : Char;
Var T, T2 : Char; Op : Char; Neg : Boolean;
Begin
  Neg := False;
  If FCh = '-' Then Begin Neg := True; Inc(FP); End
  Else If FCh = '+' Then Inc(FP);
  T := FTerm(D);
  If Neg Then
  Begin
    If T = 'I' Then FE(SR(D + 1), '-' + SR(D + 1)) Else FE(SR(D + 1), '-F' + SR(D + 1));
  End;
  While (FCh = '+') Or (FCh = '-') Do
  Begin
    Op := FCh;
    Inc(FP);
    If D + 2 > 5 Then Begin FErr('expression trop complexe'); FExpr := T; Exit; End;
    T2 := FTerm(D + 1);
    If T <> T2 Then
    Begin
      FConv(D + 1, T, 'R'); FConv(D + 2, T2, 'R');
      T := 'R';
    End;
    FBinOp(Op, T, D + 1, D + 2);
  End;
  FExpr := T;
End;

{ ------------------------------------------------- conditions }
{ code de saut : vers Tl si la condition est vraie, sinon vers Fl }

Procedure FOrCond(Tl, Fl : String); Forward;

{ le contenu de la parenthese courante est-il une condition ? }
Function FParenIsCond : Boolean;
Var K, N : LongInt; Q : Boolean;
Begin
  FParenIsCond := False;
  K := FP; N := 0; Q := False;
  While K <= Length(FS) Do
  Begin
    If FS[K] = '''' Then Q := Not Q;
    If Not Q Then
    Begin
      If FS[K] = '(' Then Inc(N)
      Else If FS[K] = ')' Then
      Begin
        Dec(N);
        If N = 0 Then Exit;
      End
      Else If (FS[K] = '.') And (N = 1) Then
        If (Copy(FS, K, 4) = '.EQ.') Or (Copy(FS, K, 4) = '.NE.') Or (Copy(FS, K, 4) = '.LT.') Or
           (Copy(FS, K, 4) = '.LE.') Or (Copy(FS, K, 4) = '.GT.') Or (Copy(FS, K, 4) = '.GE.') Or
           (Copy(FS, K, 5) = '.AND.') Or (Copy(FS, K, 4) = '.OR.') Or (Copy(FS, K, 5) = '.NOT.') Then
        Begin
          FParenIsCond := True;
          Exit;
        End;
    End;
    Inc(K);
  End;
End;

Procedure FRel(Tl, Fl : String);
Var T, T2 : Char; Op : String;
Begin
  If FEat('.TRUE.') Then Begin FE('J', Tl); Exit; End;
  If FEat('.FALSE.') Then Begin FE('J', Fl); Exit; End;
  If (FCh = '(') And FParenIsCond Then
  Begin
    Inc(FP);
    FOrCond(Tl, Fl);
    FNeed(')');
    Exit;
  End;
  T := FExpr(0);
  Op := '';
  If FEat('.EQ.') Then Op := 'EQ' Else If FEat('.NE.') Then Op := 'NE'
  Else If FEat('.LT.') Then Op := 'LT' Else If FEat('.LE.') Then Op := 'LE'
  Else If FEat('.GT.') Then Op := 'GT' Else If FEat('.GE.') Then Op := 'GE';
  If Op = '' Then
  Begin
    FErr('operateur de relation attendu (.EQ., .LT. ...)');
    Exit;
  End;
  T2 := FExpr(1);
  If T <> T2 Then
  Begin
    FConv(1, T, 'R'); FConv(2, T2, 'R');
    T := 'R';
  End;
  { S0 = a - b (EQ NE LT GE) ou b - a (GT LE) }
  If (Op = 'GT') Or (Op = 'LE') Then
  Begin
    If T = 'I' Then FE('S0', 'S2-S1') Else FE('S0', 'S2-FS1');
  End
  Else If T = 'I' Then FE('S0', 'S1-S2') Else FE('S0', 'S1-FS2');
  If Op = 'EQ' Then FE('JSN', Fl)
  Else If Op = 'NE' Then FE('JSZ', Fl)
  Else If (Op = 'LT') Or (Op = 'GT') Then FE('JSP', Fl)
  Else FE('JSM', Fl);
  FE('J', Tl);
End;

Procedure FNotCond(Tl, Fl : String);
Begin
  If FEat('.NOT.') Then FNotCond(Fl, Tl) Else FRel(Tl, Fl);
End;

Procedure FAndCond(Tl, Fl : String);
Var N : String;
Begin
  Repeat
    N := FNewZ;
    FNotCond(N, Fl);
    If Not FAt('.AND.') Then
    Begin
      FLab(N);
      FE('J', Tl);
      Exit;
    End;
    FLab(N);
    FP := FP + 5;
  Until FFail;
End;

Procedure FOrCond(Tl, Fl : String);
Var N : String;
Begin
  Repeat
    N := FNewZ;
    FAndCond(Tl, N);
    FLab(N);
    If Not FAt('.OR.') Then
    Begin
      FE('J', Fl);
      Exit;
    End;
    FP := FP + 4;
  Until FFail;
End;

{ ------------------------------------------------- affectation }

{ reference de variable a gauche : K, et l'adresse (texte CAL) apres le
  calcul de l'indice dans A7 (le calcul utilise S2 et plus) }
Procedure FStore(K : LongInt; Adr : String; T : Char);
Begin
  FConv(1, T, FType[K]);
  FE(Adr, 'S1');
End;

Procedure FAssign;
Var N, Adr : String; K, Save, ISt : LongInt; T : Char;
Begin
  N := FIdent;
  K := FSymFind(N);
  If K < 0 Then
  Begin
    If FImplNone Then FErr('variable non declaree : ' + N);
    K := FSymAdd(N);
  End;
  If FIsPar[K] Then
  Begin
    FErr('affectation d''une constante PARAMETER : ' + N);
    Exit;
  End;
  If FCh = '(' Then
  Begin
    If FD1[K] = 0 Then
    Begin
      FErr('pas un tableau : ' + N);
      Exit;
    End;
    { la valeur d'abord (S1), l'indice ensuite (S2.., A7) }
    Inc(FP);
    ISt := FP;
    While (FP <= Length(FS)) And Not ((FCh = '=') And Not FAt('==')) Do Inc(FP);
    Save := FP;
    FNeed('=');
    T := FExpr(0);
    FConv(1, T, FType[K]);
    If FP <= Length(FS) Then FErr('fin d''instruction attendue');
    FP := ISt;
    Adr := FIndex(K, 1);
    FE(Adr + ',A7', 'S1');
    FP := Length(FS) + 1;
    Dummy := Save;
    Exit;
  End;
  If FD1[K] > 0 Then FErr('tableau sans indice : ' + N);
  FNeed('=');
  T := FExpr(0);
  FStore(K, 'V' + N + ',', T);
  If FP <= Length(FS) Then FErr('fin d''instruction attendue');
End;

{ ------------------------------------------------- entrees et sorties }

Procedure FOutItem;
Var T : Char; S : String; N, Z1, Z2 : String; K, V, Save, Dep : LongInt;
Begin
  If FCh = '''' Then
  Begin
    Inc(FP);
    S := '';
    While FP <= Length(FS) Do
    Begin
      If FCh = '''' Then
      Begin
        If Copy(FS, FP + 1, 1) = '''' Then
        Begin
          S := S + '''';
          FP := FP + 2;
          Continue;
        End;
        Break;
      End;
      S := S + FCh;
      Inc(FP);
    End;
    FNeed('''');
    If FXN < 200 Then
    Begin
      FXText[FXN] := Copy(S, 1, 80);
      Inc(FXN);
    End;
    FE('A1', 'X' + IStr(FXN));
    FE('A2', IStr(MinL(Length(S), 80)));
    FExReq(13, 0, 0);
    Exit;
  End;
  { boucle implicite (expr, v = e1, e2) }
  If (FCh = '(') Then
  Begin
    Save := FP;
    Dep := 0; K := FP;
    V := 0;
    While K <= Length(FS) Do
    Begin
      If FS[K] = '(' Then Inc(Dep) Else If FS[K] = ')' Then
      Begin
        Dec(Dep);
        If Dep = 0 Then Break;
      End
      Else If (FS[K] = '=') And (Dep = 1) Then V := K;
      Inc(K);
    End;
    If V > 0 Then
    Begin
      { cherche la derniere virgule de niveau 1 avant = }
      K := V;
      While (K > Save) And (FS[K] <> ',') Do Dec(K);
      FP := K + 1;
      N := FIdent;
      FNeed('=');
      Dep := FSymAdd(N);
      T := FExpr(0); FConv(1, T, 'I'); FE('V' + N + ',', 'S1');
      FNeed(',');
      Inc(FDN);
      Z1 := FNewZ; Z2 := FNewZ;
      T := FExpr(0); FConv(1, T, 'I'); FE('D' + IStr(FDN) + ',', 'S1');
      S := 'D' + IStr(FDN);
      FNeed(')');
      V := FP;
      FLab(Z1);
      FE('S1', 'V' + N + ',');
      FE('S2', S + ',');
      FE('S0', 'S2-S1');
      FE('JSM', Z2);
      FP := Save + 1;
      Repeat
        FOutItem;
      Until Not FEat(',') Or (FP >= K) Or FFail;
      FE('S1', 'V' + N + ',');
      FE('S2', '1');
      FE('S1', 'S1+S2');
      FE('V' + N + ',', 'S1');
      FE('J', Z1);
      FLab(Z2);
      FP := V;
      Exit;
    End;
    FP := Save;
  End;
  T := FExpr(0);
  If T = 'I' Then FExReq(11, 1, 0) Else FExReq(12, 1, 0);
End;

Procedure FInItem;
Var N, Adr : String; K : LongInt;
Begin
  N := FIdent;
  If N = '' Then
  Begin
    FErr('variable attendue dans READ');
    Exit;
  End;
  K := FSymFind(N);
  If K < 0 Then K := FSymAdd(N);
  If FType[K] = 'I' Then FExReq(21, 1, 0) Else FExReq(22, 1, 0);
  If FEat('(') Then
  Begin
    Adr := FIndex(K, 1);
    FE(Adr + ',A7', 'S1');
  End
  Else FE('V' + N + ',', 'S1');
End;

{ PRINT f, liste ; WRITE (u, f) liste ; READ f, liste ; READ (u, f) }
Procedure FIo(Rd : Boolean; Paren : Boolean);
Var Dep : LongInt;
Begin
  If Paren Then
  Begin
    FNeed('(');
    Dep := 1;
    While (FP <= Length(FS)) And (Dep > 0) Do
    Begin
      If FCh = '(' Then Inc(Dep) Else If FCh = ')' Then Dec(Dep);
      Inc(FP);
    End;
  End
  Else
  Begin
    { format : * ou etiquette (le FORMAT est ignore : format libre) }
    While (FP <= Length(FS)) And (FCh <> ',') Do Inc(FP);
    If Not FEat(',') Then
    Begin
      If Not Rd Then
      Begin
        FExReq(10, 0, 0);
        FExReq(14, 0, 0);
      End
      Else FExReq(20, 1, 0);
      Exit;
    End;
  End;
  If Rd Then
  Begin
    FExReq(20, 1, 0);
    If FP > Length(FS) Then Exit;
    Repeat
      FInItem;
    Until Not FEat(',') Or FFail;
    Exit;
  End;
  FExReq(10, 0, 0);
  If FP <= Length(FS) Then
    Repeat
      FOutItem;
    Until Not FEat(',') Or FFail;
  FExReq(14, 0, 0);
End;

{ ------------------------------------------------- declarations }

Function FConstExpr(Var T : Char) : Int64;
Var V : Int64; Neg : Boolean; N : String; K : LongInt;
Begin
  Neg := False; V := 0; T := 'I';
  If FEat('-') Then Neg := True Else Dummy := Ord(FEat('+'));
  If FCh In ['0'..'9', '.'] Then
  Begin
    If Not FNumber(V, T) Then FErr('constante attendue');
  End
  Else
  Begin
    N := FIdent;
    K := FSymFind(N);
    If (K < 0) Or Not FIsPar[K] Then FErr('constante attendue : ' + N)
    Else
    Begin
      V := FPVal[K]; T := FType[K];
    End;
  End;
  If Neg Then
  Begin
    If T = 'I' Then V := -V Else V := FNeg(V);
  End;
  FConstExpr := V;
End;

Function FDimVal : LongInt;
Var V : Int64; T : Char;
Begin
  V := FConstExpr(T);
  If (T <> 'I') Or (V < 1) Or (V > 100000) Then
  Begin
    FErr('dimension invalide');
    V := 1;
  End;
  FDimVal := LongInt(V);
End;

{ liste de declarations : nom, nom(d1), nom(d1,d2) ; Ty : I, R ou ' ' }
Procedure FDecl(Ty : Char);
Var N : String; K : LongInt;
Begin
  Repeat
    N := FIdent;
    If N = '' Then
    Begin
      FErr('nom attendu');
      Exit;
    End;
    K := FSymAdd(N);
    If Ty <> ' ' Then FType[K] := Ty;
    If FEat('(') Then
    Begin
      FD1[K] := FDimVal;
      If FEat(',') Then FD2[K] := FDimVal;
      FNeed(')');
    End;
  Until Not FEat(',') Or FFail;
End;

Procedure FParameter;
Var N : String; K : LongInt; T : Char; V : Int64;
Begin
  FNeed('(');
  Repeat
    N := FIdent;
    K := FSymAdd(N);
    FNeed('=');
    V := FConstExpr(T);
    If T <> FType[K] Then
    Begin
      If FType[K] = 'R' Then V := I2F(V) Else V := F2I(V);
    End;
    FIsPar[K] := True;
    FPVal[K] := V;
  Until Not FEat(',') Or FFail;
  FNeed(')');
End;

Procedure FData;
Var Nm : Array[0..31] Of LongInt; Ix : Array[0..31] Of LongInt; NN, K, J, Cnt, Rep, Tot : LongInt;
    N : String; V : Int64; T : Char; Ok : Boolean;
Begin
  Repeat
    NN := 0;
    Repeat
      N := FIdent;
      K := FSymAdd(N);
      Ix[NN] := -1;
      If FEat('(') Then
      Begin
        Ix[NN] := FDimVal - 1;
        FNeed(')');
      End;
      If NN < 32 Then
      Begin
        Nm[NN] := K;
        Inc(NN);
      End;
    Until Not FEat(',') Or FFail;
    FNeed('/');
    J := 0; Cnt := 0;
    Repeat
      Rep := 1;
      V := FConstExpr(T);
      If FEat('*') Then
      Begin
        Rep := LongInt(V);
        V := FConstExpr(T);
      End;
      While (Rep > 0) And (J < NN) Do
      Begin
        K := Nm[J];
        If T <> FType[K] Then
        Begin
          If FType[K] = 'R' Then V := I2F(V) Else V := F2I(V);
          T := FType[K];
        End;
        If FInitN < 1000 Then
        Begin
          FInitSym[FInitN] := K;
          If Ix[J] >= 0 Then FInitIdx[FInitN] := Ix[J] Else FInitIdx[FInitN] := Cnt;
          FInitVal[FInitN] := V;
          Inc(FInitN);
        End;
        Dec(Rep);
        Tot := FD1[K];
        If FD2[K] > 0 Then Tot := Tot * FD2[K];
        If (Ix[J] < 0) And (Tot > 0) And (Cnt + 1 < Tot) Then Inc(Cnt)
        Else
        Begin
          Cnt := 0;
          Inc(J);
        End;
      End;
    Until Not FEat(',') Or FFail;
    FNeed('/');
    Ok := FEat(',');
  Until (FP > Length(FS)) Or FFail;
End;

{ ------------------------------------------------- vectorisation }

Var
  FVD, FVS : LongInt;              { profondeur V et S }
  FVVar : LongInt;                 { variable de la boucle }
  FVType : Char;

{ operande vectoriel : rend 'V' (registre V(FVD)) ou 'S' (registre
  S(FVS)) ; Ty : type }
Function FVExpr : Char; Forward;

Function FVPrimary : Char;
Var N : String; K : LongInt; V : Int64; T : Char;
Begin
  FVPrimary := 'S';
  If FEat('(') Then
  Begin
    FVPrimary := FVExpr;
    FNeed(')');
    Exit;
  End;
  If (FCh In ['0'..'9']) Or ((FCh = '.') And Not FIsRelOp) Then
  Begin
    If Not FNumber(V, T) Then Begin FFail := True; Exit; End;
    If T <> FVType Then Begin FFail := True; Exit; End;
    Inc(FVS);
    If FVS > 5 Then Begin FFail := True; Exit; End;
    FLoadConst(FVS, V, T);
    Exit;
  End;
  N := FIdent;
  K := FSymFind(N);
  If (N = '') Or (K < 0) Then Begin FFail := True; Exit; End;
  If FType[K] <> FVType Then Begin FFail := True; Exit; End;
  If FEat('(') Then
  Begin
    { seulement A(I), I variable de la boucle }
    If (FD1[K] = 0) Or (FD2[K] > 0) Then Begin FFail := True; Exit; End;
    If FIdent <> FName[FVVar] Then Begin FFail := True; Exit; End;
    If Not FEat(')') Then Begin FFail := True; Exit; End;
    Inc(FVD);
    If FVD > 5 Then Begin FFail := True; Exit; End;
    FE('A4', 'V' + N + '-1');
    FE('A0', 'A4+A1');
    FE(VR(FVD), ',A0,1');
    FVPrimary := 'V';
    Exit;
  End;
  If (K = FVVar) Or (FD1[K] > 0) Then Begin FFail := True; Exit; End;
  Inc(FVS);
  If FVS > 5 Then Begin FFail := True; Exit; End;
  If FIsPar[K] Then FLoadConst(FVS, FPVal[K], FType[K]) Else FE(SR(FVS), 'V' + N + ',');
End;

{ Ka, Kb : sortes des operandes (gauche, droite) ; registres au sommet }
Function FVBin(Op : Char; Ka, Kb : Char) : Char;
Var Va, Vb, Sa, Sb : LongInt; R : Boolean;
Begin
  FVBin := 'V';
  R := FVType = 'R';
  If Not R And ((Op = '*') Or (Op = '/')) Then Begin FFail := True; Exit; End;
  If (Ka = 'S') And (Kb = 'S') Then
  Begin
    FBinOp(Op, FVType, FVS - 1, FVS);
    Dec(FVS);
    FVBin := 'S';
    Exit;
  End;
  If (Ka = 'V') And (Kb = 'V') Then
  Begin
    Va := FVD - 1; Vb := FVD;
    Case Op Of
      '+' : If R Then FE(VR(Va), VR(Va) + '+F' + VR(Vb)) Else FE(VR(Va), VR(Va) + '+' + VR(Vb));
      '-' : If R Then FE(VR(Va), VR(Va) + '-F' + VR(Vb)) Else FE(VR(Va), VR(Va) + '-' + VR(Vb));
      '*' : FE(VR(Va), VR(Va) + '*R' + VR(Vb));
      '/' :
        Begin
          FE('V7', '/H' + VR(Vb));
          FE('V6', 'V7*I' + VR(Vb));
          FE('V7', 'V7*FV6');
          FE(VR(Va), VR(Va) + '*RV7');
        End;
    End;
    Dec(FVD);
    Exit;
  End;
  If (Ka = 'S') And (Kb = 'V') Then
  Begin
    Sa := FVS; Vb := FVD;
    Case Op Of
      '+' : If R Then FE(VR(Vb), SR(Sa) + '+F' + VR(Vb)) Else FE(VR(Vb), SR(Sa) + '+' + VR(Vb));
      '-' : If R Then FE(VR(Vb), SR(Sa) + '-F' + VR(Vb)) Else FE(VR(Vb), SR(Sa) + '-' + VR(Vb));
      '*' : FE(VR(Vb), SR(Sa) + '*R' + VR(Vb));
      '/' :
        Begin
          FE('V7', '/H' + VR(Vb));
          FE('V6', 'V7*I' + VR(Vb));
          FE('V7', 'V7*FV6');
          FE(VR(Vb), SR(Sa) + '*RV7');
        End;
    End;
    Dec(FVS);
    Exit;
  End;
  { V op S }
  Va := FVD; Sb := FVS;
  Case Op Of
    '+' : If R Then FE(VR(Va), SR(Sb) + '+F' + VR(Va)) Else FE(VR(Va), SR(Sb) + '+' + VR(Va));
    '-' :
      Begin
        If R Then
        Begin
          FE(SR(Sb), '-F' + SR(Sb));
          FE(VR(Va), SR(Sb) + '+F' + VR(Va));
        End
        Else
        Begin
          FE(SR(Sb), '-' + SR(Sb));
          FE(VR(Va), SR(Sb) + '+' + VR(Va));
        End;
      End;
    '*' : FE(VR(Va), SR(Sb) + '*R' + VR(Va));
    '/' :
      Begin
        FE('S7', '/H' + SR(Sb));
        FE('S6', 'S7*I' + SR(Sb));
        FE('S7', 'S7*FS6');
        FE(VR(Va), 'S7*R' + VR(Va));
      End;
  End;
  Dec(FVS);
End;

Function FVTerm : Char;
Var K, K2 : Char; Op : Char;
Begin
  K := FVPrimary;
  While Not FFail And (((FCh = '*') And Not FAt('**')) Or (FCh = '/')) Do
  Begin
    Op := FCh;
    Inc(FP);
    K2 := FVPrimary;
    If FFail Then Break;
    K := FVBin(Op, K, K2);
  End;
  If FAt('**') Then FFail := True;
  FVTerm := K;
End;

Function FVExpr : Char;
Var K, K2 : Char; Op : Char; Neg : Boolean;
Begin
  Neg := False;
  If FCh = '-' Then Begin Neg := True; Inc(FP); End Else If FCh = '+' Then Inc(FP);
  K := FVTerm;
  If Neg And Not FFail Then
  Begin
    If K = 'S' Then
    Begin
      If FVType = 'R' Then FE(SR(FVS), '-F' + SR(FVS)) Else FE(SR(FVS), '-' + SR(FVS));
    End
    Else If FVType = 'R' Then FE(VR(FVD), 'S0-F' + VR(FVD))
    Else FE(VR(FVD), 'S0-' + VR(FVD));
  End;
  While Not FFail And ((FCh = '+') Or (FCh = '-')) Do
  Begin
    Op := FCh;
    Inc(FP);
    K2 := FVTerm;
    If FFail Then Break;
    K := FVBin(Op, K, K2);
  End;
  FVExpr := K;
End;

{ tente de vectoriser la boucle DO de l'instruction Si (variable K,
  debut et fin deja ranges : VAR et Dlim) jusqu'a l'instruction de fin
  Se ; rend True si le code vectoriel a ete produit }
Function FVectorize(K, Si, Se : LongInt; Lim : String) : Boolean;
Var Save, I, Last, KL : LongInt; N : String; Kind : Char; ZL, ZF, ZG, ZX : String; Ok : Boolean;
Begin
  FVectorize := False;
  If FType[K] <> 'I' Then Exit;
  Last := Se;
  If Copy(FSt^[Se], 1, 8) = 'CONTINUE' Then Dec(Last);
  If Last < Si + 1 Then Exit;
  FVType := ' ';
  { verification : affectations A(I) = ... seulement }
  For I := Si + 1 To Last Do
  Begin
    FS := FSt^[I]; FP := 1;
    N := FIdent;
    KL := FSymFind(N);
    If (KL < 0) Or (FD1[KL] = 0) Or (FD2[KL] > 0) Then Exit;
    If Not FEat('(') Then Exit;
    If FIdent <> FName[K] Then Exit;
    If Not FEat(')') Or Not FEat('=') Then Exit;
    If (FVType <> ' ') And (FType[KL] <> FVType) Then Exit;
    FVType := FType[KL];
    If (I <> Se) And (FStLab[I] <> 0) Then Exit;
  End;
  Save := FOutN;
  FFail := False;
  FVVar := K;
  ZL := FNewZ; ZF := FNewZ; ZG := FNewZ; ZX := FNewZ;
  { A1 : indice courant ; A2 : nombre d'elements restant }
  FE('S1', 'V' + FName[K] + ',');
  FE('S2', Lim + ',');
  FE('S2', 'S2-S1');
  FE('S3', '1');
  FE('S2', 'S2+S3');
  FE('A1', 'S1');
  FE('A2', 'S2');
  FE('S0', 'S2');
  FE('JSM', ZX);
  FE('JSZ', ZX);
  FLab(ZL);
  FE('A3', '64');
  FE('A0', 'A2-A3');
  FE('JAP', ZF);
  FE('VL', 'A2');
  FE('J', ZG);
  FLab(ZF);
  FE('VL', 'A3');
  FLab(ZG);
  For I := Si + 1 To Last Do
  Begin
    FS := FSt^[I]; FP := 1;
    N := FIdent;
    KL := FSymFind(N);
    FP := Pos('=', FS) + 1;
    FVD := 0; FVS := 0;
    Kind := FVExpr;
    If FFail Or (FP <= Length(FS)) Then
    Begin
      FFail := True;
      Break;
    End;
    If Kind = 'S' Then
    Begin
      { expression scalaire : diffusee dans un vecteur }
      FE('V1', SR(FVS) + '+' + 'V0');
      FFail := True;
      Break;
    End;
    FE('A4', 'V' + N + '-1');
    FE('A0', 'A4+A1');
    FE(',A0,1', VR(FVD));
  End;
  If FFail Then
  Begin
    FOutN := Save;
    FFail := False;
    Exit;
  End;
  FE('A3', 'VL');
  FE('A1', 'A1+A3');
  FE('A2', 'A2-A3');
  FE('A0', 'A2');
  FE('JAN', ZL);
  FLab(ZX);
  FE('S1', 'A1');
  FE('V' + FName[K] + ',', 'S1');
  Ok := True;
  FVectorize := Ok;
End;

{ ------------------------------------------------- instructions }

Function FLabelName(N : LongInt) : String;
Begin
  FLabelName := 'L' + IStr(N);
End;

{ fin des boucles DO terminees par l'etiquette L (ou ENDDO : L = -1) }
Procedure FCloseDo(L : LongInt);
Var N : String;
Begin
  While (FDoN > 0) And (FDoLab[FDoN - 1] = L) Do
  Begin
    Dec(FDoN);
    If L < 0 Then L := -2;
    N := 'V' + FName[FDoVar[FDoN]];
    FE('S1', N + ',');
    FLoadConst(2, FDoStep[FDoN], 'I');
    FE('S1', 'S1+S2');
    FE(N + ',', 'S1');
    FE('J', 'Z' + IStr(FDoTop[FDoN]));
    FLab('Z' + IStr(FDoExit[FDoN]));
  End;
End;

Procedure FDoStmt(Si : LongInt; Var Skip : LongInt);
Var L, K, Se, Dep, Stp : LongInt; N : String; T : Char; V : Int64; Lim : String; Vec : Boolean;
Begin
  L := 0;
  While FCh In ['0'..'9'] Do
  Begin
    L := L * 10 + Ord(FCh) - 48;
    Inc(FP);
  End;
  If L = 0 Then L := -1;
  Dummy := Ord(FEat(','));
  N := FIdent;
  If N = '' Then
  Begin
    FErr('variable de boucle attendue');
    Exit;
  End;
  K := FSymFind(N);
  If K < 0 Then K := FSymAdd(N);
  If FType[K] <> 'I' Then
  Begin
    FErr('la variable de DO doit etre entiere (' + N + ')');
    Exit;
  End;
  FNeed('=');
  T := FExpr(0);
  FConv(1, T, 'I');
  FE('V' + N + ',', 'S1');
  FNeed(',');
  T := FExpr(0);
  FConv(1, T, 'I');
  Inc(FDN);
  Lim := 'D' + IStr(FDN);
  FE(Lim + ',', 'S1');
  Stp := 1;
  If FEat(',') Then
  Begin
    V := FConstExpr(T);
    If (T <> 'I') Or (V = 0) Then FErr('pas de DO : constante entiere non nulle')
    Else Stp := LongInt(V);
  End;
  If FP <= Length(FS) Then FErr('fin d''instruction attendue');
  If FFail Then Exit;
  { fin de la boucle : instruction d'etiquette L (ou ENDDO) }
  Se := -1; Dep := 0;
  For K := Si + 1 To FStN - 1 Do
  Begin
    If L > 0 Then
    Begin
      If FStLab[K] = L Then Begin Se := K; Break; End;
    End
    Else
    Begin
      If (Copy(FSt^[K], 1, 2) = 'DO') And (Pos('=', FSt^[K]) > 0) And (Pos(',', FSt^[K]) > 0) Then
      Begin
        If Not (FSt^[K][3] In ['0'..'9']) Then Inc(Dep);
      End
      Else If FSt^[K] = 'ENDDO' Then
      Begin
        If Dep = 0 Then Begin Se := K; Break; End;
        Dec(Dep);
      End;
    End;
  End;
  If Se < 0 Then
  Begin
    FErr('fin de la boucle DO introuvable');
    Exit;
  End;
  K := FSymFind(N);
  { boucle interne simple : vectorisation }
  Vec := False;
  If (Stp = 1) And (L > 0) Then
  Begin
    Vec := FVectorize(K, Si, Se, Lim);
    FFail := False;
  End;
  If Vec Then
  Begin
    Inc(FVecN);
    FNotes[Si] := 1;
    Skip := Se;
    Exit;
  End;
  If FDoN >= 20 Then
  Begin
    FErr('trop de boucles DO imbriquees');
    Exit;
  End;
  FDoLab[FDoN] := L;
  FDoVar[FDoN] := K;
  Inc(FZN); FDoTop[FDoN] := FZN;
  Inc(FZN); FDoExit[FDoN] := FZN;
  FDoStep[FDoN] := Stp;
  FLab('Z' + IStr(FDoTop[FDoN]));
  FE('S1', 'V' + N + ',');
  FE('S2', Lim + ',');
  If Stp > 0 Then FE('S0', 'S2-S1') Else FE('S0', 'S1-S2');
  FE('JSM', 'Z' + IStr(FDoExit[FDoN]));
  Inc(FDoN);
End;

Procedure FStmt(I : LongInt; Var Skip : LongInt);
Var Kw, N, Tl, Fl : String; K, L, Dep, Save : LongInt; T : Char; Lbl : Array[0..31] Of LongInt; NL : LongInt;
    IsAsg : Boolean; Q : Boolean;
Begin
  FS := FSt^[I]; FP := 1;
  FFail := False;
  FLineNo := FStLine[I];
  { etiquette de l'instruction }
  If FStLab[I] <> 0 Then FLab(FLabelName(FStLab[I]));
  If FS = '' Then Exit;
  { affectation ? (= de premier niveau, pas de , de premier niveau apres) }
  IsAsg := False;
  Dep := 0; Q := False; Save := 0;
  For K := 1 To Length(FS) Do
  Begin
    If FS[K] = '''' Then Q := Not Q;
    If Q Then Continue;
    If FS[K] = '(' Then Inc(Dep)
    Else If FS[K] = ')' Then Dec(Dep)
    Else If (FS[K] = '=') And (Dep = 0) And (Save = 0) Then Save := K
    Else If (FS[K] = ',') And (Dep = 0) And (Save > 0) Then Save := -1;
  End;
  If Save > 0 Then
  Begin
    IsAsg := True;
    { IF(...)X=1 est un IF }
    If (Copy(FS, 1, 3) = 'IF(') Then
    Begin
      Dep := 0;
      For K := 3 To Length(FS) Do
      Begin
        If FS[K] = '(' Then Inc(Dep) Else If FS[K] = ')' Then
        Begin
          Dec(Dep);
          If Dep = 0 Then
          Begin
            If (K < Length(FS)) And (FS[K + 1] <> '=') Then IsAsg := False;
            Break;
          End;
        End;
      End;
    End;
    If Copy(FS, 1, 9) = 'PARAMETER' Then IsAsg := False;
  End;
  If Save < 0 Then
    If (Copy(FS, 1, 2) = 'DO') Then
    Begin
      FP := 3;
      FDoStmt(I, Skip);
      Exit;
    End;
  If IsAsg And Not ((Copy(FS, 1, 6) = 'ELSEIF') Or (Copy(FS, 1, 7) = 'DOWHILE')) Then
  Begin
    FAssign;
    Exit;
  End;
  If FEat('IF(') Then
  Begin
    Dec(FP);
    Save := FP;
    { IF arithmetique : IF (e) l1, l2, l3 }
    Dep := 0; K := FP;
    While K <= Length(FS) Do
    Begin
      If FS[K] = '(' Then Inc(Dep) Else If FS[K] = ')' Then
      Begin
        Dec(Dep);
        If Dep = 0 Then Break;
      End;
      Inc(K);
    End;
    If (K < Length(FS)) And (FS[K + 1] In ['0'..'9']) Then
    Begin
      Inc(FP);
      T := FExpr(0);
      FNeed(')');
      NL := 0;
      Repeat
        L := 0;
        While FCh In ['0'..'9'] Do Begin L := L * 10 + Ord(FCh) - 48; Inc(FP); End;
        If NL < 3 Then Lbl[NL] := L;
        Inc(NL);
      Until Not FEat(',');
      If NL <> 3 Then
      Begin
        FErr('IF arithmetique : trois etiquettes');
        Exit;
      End;
      FE('S0', 'S1');
      FE('JSM', FLabelName(Lbl[0]));
      FE('JSZ', FLabelName(Lbl[1]));
      FE('J', FLabelName(Lbl[2]));
      Exit;
    End;
    Inc(FP);
    Tl := FNewZ; Fl := FNewZ;
    FOrCond(Tl, Fl);
    FNeed(')');
    If FFail Then Exit;
    FLab(Tl);
    If FS = Copy(FS, 1, FP - 1) + 'THEN' Then
    Begin
      If FIfN >= 20 Then Begin FErr('trop de IF imbriques'); Exit; End;
      Inc(FZN);
      FIfEnd[FIfN] := FZN;
      FIfNext[FIfN] := LongInt(StrToI64(Copy(Fl, 2, 9), Q));
      Inc(FIfN);
      Exit;
    End;
    { IF logique : une instruction }
    FS := Copy(FS, FP, 255);
    FSt^[I] := FS;
    Save := FStLab[I];
    FStLab[I] := 0;
    FStmt(I, Skip);
    FStLab[I] := Save;
    FLab(Fl);
    Exit;
  End;
  If FEat('ELSEIF(') Or FEat('ELSE IF(') Then
  Begin
    If FIfN = 0 Then Begin FErr('ELSE IF sans IF ... THEN'); Exit; End;
    FE('J', 'Z' + IStr(FIfEnd[FIfN - 1]));
    FLab('Z' + IStr(FIfNext[FIfN - 1]));
    Tl := FNewZ; Fl := FNewZ;
    FOrCond(Tl, Fl);
    FNeed(')');
    FNeed('THEN');
    FLab(Tl);
    FIfNext[FIfN - 1] := LongInt(StrToI64(Copy(Fl, 2, 9), Q));
    Exit;
  End;
  If FS = 'ELSE' Then
  Begin
    If FIfN = 0 Then Begin FErr('ELSE sans IF ... THEN'); Exit; End;
    FE('J', 'Z' + IStr(FIfEnd[FIfN - 1]));
    FLab('Z' + IStr(FIfNext[FIfN - 1]));
    Inc(FZN);
    FIfNext[FIfN - 1] := FZN;
    Exit;
  End;
  If (FS = 'ENDIF') Then
  Begin
    If FIfN = 0 Then Begin FErr('END IF sans IF ... THEN'); Exit; End;
    Dec(FIfN);
    FLab('Z' + IStr(FIfNext[FIfN]));
    FLab('Z' + IStr(FIfEnd[FIfN]));
    Exit;
  End;
  If FS = 'ENDDO' Then
  Begin
    FCloseDo(-1);
    Exit;
  End;
  If FS = 'END' Then
  Begin
    FExReq(1, 0, 0);
    Exit;
  End;
  If FS = 'CONTINUE' Then Exit;
  If FEat('GOTO(') Or FEat('GO TO(') Then
  Begin
    NL := 0;
    Repeat
      L := 0;
      While FCh In ['0'..'9'] Do Begin L := L * 10 + Ord(FCh) - 48; Inc(FP); End;
      If NL < 32 Then Lbl[NL] := L;
      Inc(NL);
    Until Not FEat(',');
    FNeed(')');
    Dummy := Ord(FEat(','));
    T := FExpr(0);
    FConv(1, T, 'I');
    For K := 0 To MinL(NL, 32) - 1 Do
    Begin
      FE('S2', IStr(K + 1));
      FE('S0', 'S1-S2');
      FE('JSZ', FLabelName(Lbl[K]));
    End;
    Exit;
  End;
  If FEat('GOTO') Then
  Begin
    L := 0;
    While FCh In ['0'..'9'] Do Begin L := L * 10 + Ord(FCh) - 48; Inc(FP); End;
    If (L = 0) Or (FP <= Length(FS)) Then FErr('GO TO : etiquette attendue');
    FE('J', FLabelName(L));
    Exit;
  End;
  If FEat('STOP') Then
  Begin
    If FCh = '''' Then
    Begin
      FExReq(10, 0, 0);
      FOutItem;
      FExReq(14, 0, 0);
    End;
    FExReq(1, 0, 0);
    Exit;
  End;
  If FEat('PAUSE') Then Exit;
  If FEat('PRINT') Then Begin FIo(False, False); Exit; End;
  If FEat('WRITE') Then Begin FIo(False, True); Exit; End;
  If FEat('READ') Then Begin FIo(True, FCh = '('); Exit; End;
  If FEat('FORMAT') Then Exit;
  If FEat('PROGRAM') Then Begin FProgName := FIdent; Exit; End;
  If FEat('IMPLICITNONE') Then Begin FImplNone := True; Exit; End;
  If FEat('IMPLICIT') Then Exit;
  If FEat('INTEGER') Then Begin FDecl('I'); Exit; End;
  If FEat('REAL') Then Begin FDecl('R'); Exit; End;
  If FEat('DIMENSION') Then Begin FDecl(' '); Exit; End;
  If FEat('COMMON') Then
  Begin
    { un seul programme : les noms de COMMON sont des variables }
    If FEat('/') Then Begin Dummy := Length(FIdent); FNeed('/'); End;
    FDecl(' ');
    Exit;
  End;
  If FEat('PARAMETER') Then Begin FParameter; Exit; End;
  If FEat('DATA') Then Begin FData; Exit; End;
  If FEat('CALLEXIT') Then Begin FExReq(1, 0, 0); Exit; End;
  If FEat('CALLABORT') Then Begin FExReq(2, 0, 0); Exit; End;
  If FEat('SUBROUTINE') Or FEat('FUNCTION') Or FEat('CALL') Then
  Begin
    FErr('sous-programmes non pris en charge par ce CFT (un seul programme principal)');
    Exit;
  End;
  FErr('instruction non reconnue : ' + Copy(FS, 1, 30));
End;

{ lecture du source (lignes Src[0..N-1]) en instructions }
Procedure FReadSource(Src : PLines; N : LongInt);
Var K, J, L, C : LongInt; S, T, U : String; Q : Boolean;
Begin
  FStN := 0;
  For K := 0 To N - 1 Do
  Begin
    S := Src^[K];
    If S = '' Then Continue;
    If S[1] In ['C', 'c', '*', '!'] Then Continue;
    { tabulation apres l'etiquette }
    J := Pos(Chr(9), S);
    If (J > 0) And (J <= 6) Then S := PadR(Copy(S, 1, J - 1), 6) + Copy(S, J + 1, 255);
    For J := 1 To Length(S) Do If S[J] = Chr(9) Then S[J] := ' ';
    If TrimS(S) = '' Then Continue;
    T := Copy(S, 1, 5);
    U := Copy(S, 7, 66);
    C := 0;
    If (Length(S) >= 6) And (S[6] <> ' ') And (S[6] <> '0') Then C := 1;
    { sans blancs, majuscules hors des chaines }
    S := ''; Q := False;
    For J := 1 To Length(U) Do
    Begin
      If U[J] = '''' Then Q := Not Q;
      If Q Or (U[J] = '''') Then S := S + U[J]
      Else If U[J] <> ' ' Then S := S + UpCase(U[J]);
    End;
    If (C = 1) And (FStN > 0) Then
    Begin
      FSt^[FStN - 1] := FSt^[FStN - 1] + S;
      Continue;
    End;
    If FStN >= FMaxSt Then Break;
    L := SVal(TrimS(T), 0);
    FSt^[FStN] := S;
    FStLab[FStN] := L;
    FStLine[FStN] := K + 1;
    FNotes[FStN] := 0;
    Inc(FStN);
  End;
End;

{ compile ; le listage des lignes va dans ListDs ; rend le nombre
  d'erreurs ; le code CAL est dans FOut[0..FOutN-1] }
Function CftCompile(Src : PLines; N, ListDs : LongInt) : LongInt;
Var K, Skip, J, Cnt, Tot : LongInt; L : String; Found : Boolean;
Begin
  If FSt = Nil Then FSt := BigMem(SizeOf(String) * FMaxSt);
  If FOut = Nil Then FOut := NewLines(FMaxOut);
  FSymN := 0; FKN := 0; FXN := 0; FDN := 0; FZN := 0; FErrN := 0; FVecN := 0; FErrMsg := ''; FErrK := 0;
  FProgName := 'MAIN'; FDoN := 0; FIfN := 0; FInitN := 0; FOutN := 0; FImplNone := False;
  FListDs := ListDs;
  FReadSource(Src, N);
  FE('IDENT', 'CFTPROG');
  FLab('MAIN');
  K := 0;
  While K < FStN Do
  Begin
    Skip := -1;
    FStmt(K, Skip);
    If Skip >= 0 Then
    Begin
      { boucle vectorisee : l'etiquette de fin reste une cible, et les
        boucles externes qui finissent sur la meme etiquette se ferment }
      If FStLab[Skip] <> 0 Then
      Begin
        FLab(FLabelName(FStLab[Skip]));
        FCloseDo(FStLab[Skip]);
      End;
      K := Skip;
    End
    Else If FStLab[K] <> 0 Then FCloseDo(FStLab[K]);
    Inc(K);
  End;
  FFail := False;
  If FDoN > 0 Then FErr('boucle DO non terminee');
  If FIfN > 0 Then FErr('IF ... THEN sans END IF');
  FExReq(1, 0, 0);
  { donnees : constantes, chaines, temporaires, variables }
  For K := 0 To FKN - 1 Do FEmitL(PadR('K' + IStr(K + 1), 9) + PadR('CON', 9) + ' O''' + OctW(FKVal[K]));
  For K := 0 To FXN - 1 Do
  Begin
    L := FXText[K];
    If L = '' Then L := ' ';
    J := 1;
    While J <= Length(L) Do
    Begin
      If L[J] = '''' Then Begin Insert('''', L, J); Inc(J); End;
      Inc(J);
    End;
    FEmitL(PadR('X' + IStr(K + 1), 9) + PadR('DATA', 9) + ' ''' + L + '''');
  End;
  For K := 1 To FDN Do FEmitL(PadR('D' + IStr(K), 9) + PadR('BSS', 9) + ' 1');
  For K := 0 To FSymN - 1 Do
    If Not FIsPar[K] Then
    Begin
      Tot := 1;
      If FD1[K] > 0 Then Tot := FD1[K];
      If FD2[K] > 0 Then Tot := Tot * FD2[K];
      Found := False;
      For J := 0 To FInitN - 1 Do If FInitSym[J] = K Then Found := True;
      If Not Found Then FEmitL(PadR('V' + FName[K], 9) + PadR('BSS', 9) + ' ' + IStr(Tot))
      Else
      Begin
        { valeurs de DATA : mot par mot }
        For Cnt := 0 To Tot - 1 Do
        Begin
          L := 'O''' + OctW(0);
          For J := 0 To FInitN - 1 Do
            If (FInitSym[J] = K) And (FInitIdx[J] = Cnt) Then L := 'O''' + OctW(FInitVal[J]);
          If Cnt = 0 Then FEmitL(PadR('V' + FName[K], 9) + PadR('CON', 9) + ' ' + L)
          Else FEmitL(PadR('', 9) + PadR('CON', 9) + ' ' + L);
        End;
      End;
    End;
  FE('START', 'MAIN');
  FE('END', '');
  CftCompile := FErrN;
End;

{ image du programme Fortran : l'image de CAL puis la table des
  symboles des variables (nom Fortran, adresse mot, type, dimension) }
Procedure CftWriteImage(I : LongInt);
Var K, P, J, Tot : LongInt; N : String;
Begin
  CalWriteImage(I, False);
  DS[I].Pos := DS[I].Len;
  P := 8;
  RecBuf[0] := Ord('S'); RecBuf[1] := Ord('Y'); RecBuf[2] := Ord('M'); RecBuf[3] := Ord('T');
  RecBuf[4] := Ord('A'); RecBuf[5] := Ord('B'); RecBuf[6] := 32; RecBuf[7] := 32;
  For K := 0 To FSymN - 1 Do
    If Not FIsPar[K] Then
    Begin
      J := CalFind('V' + FName[K]);
      If (J = 0) Or (P + 17 > SizeOf(RecBuf)) Then Continue;
      N := FName[K];
      FillChar(RecBuf[P], 17, 32);
      Move(N[1], RecBuf[P], MinL(8, Length(N)));
      RecBuf[P + 8] := CalSym[J].Value And 255; RecBuf[P + 9] := (CalSym[J].Value Shr 8) And 255;
      RecBuf[P + 10] := (CalSym[J].Value Shr 16) And 255; RecBuf[P + 11] := 0;
      RecBuf[P + 12] := Ord(FType[K]);
      Tot := 1;
      If FD1[K] > 0 Then Tot := FD1[K];
      If FD2[K] > 0 Then Tot := Tot * FD2[K];
      RecBuf[P + 13] := Tot And 255; RecBuf[P + 14] := (Tot Shr 8) And 255; RecBuf[P + 15] := (Tot Shr 16) And 255;
      RecBuf[P + 16] := 0;
      P := P + 17;
    End;
  DsWriteRaw(I, RecBuf[0], P);
  DS[I].Pos := 0;
End;

{ ==================================================================== }
{ CSP : processeur des instructions de controle et station              }
{ ==================================================================== }

Const
  CslMax = 6000;                   { lignes d'instructions }
  CslJobMax = 3000;                { 0..2999 : le job ; ensuite : CALL }
  MaxFrames = 16;
  MaxBlk = 48;
  MaxProcs = 64;
  MaxPar = 40;
  MaxQueue = 16;
  { etat du processeur }
  RS_IDLE = 0;                     { pas de job : invite COS> }
  RS_PROMPT = 1;                   { job interactif : attend une instruction }
  RS_EXEC = 2;                     { execute les instructions }
  RS_CPU = 3;                      { un programme tourne }
  RS_DATA = 4;                     { saisie d'un fichier de $IN (instruction) }
  RS_WAITIN = 5;                   { le programme attend un enregistrement }
  RS_PAGER = 6;                    { affichage d'une sortie, page pleine }

Type
  TCsLine = String[200];
  TCsLines = Array[0..CslMax - 1] Of TCsLine;
  PCsLines = ^TCsLines;

Var
  Csl : PCsLines;
  CslN : LongInt;                  { lignes du job }
  CslTop : LongInt;                { premiere ligne libre apres le job }
  FrN : LongInt;
  FrStart, FrEnd, FrPC, FrKind, FrBlk : Array[0..MaxFrames - 1] Of LongInt;
  FrParN : Array[0..MaxFrames - 1] Of LongInt;
  FrParK : Array[0..MaxFrames - 1, 0..15] Of String[15];
  FrParV : Array[0..MaxFrames - 1, 0..15] Of String[60];
  BlkN : LongInt;
  BlkKind : Array[0..MaxBlk - 1] Of LongInt;    { 1 IF, 2 LOOP }
  BlkAct, BlkDone, BlkOut : Array[0..MaxBlk - 1] Of Boolean;
  BlkStart, BlkCount : Array[0..MaxBlk - 1] Of LongInt;
  PrN : LongInt;
  PrName : Array[0..MaxProcs - 1] Of String[8];
  PrLine, PrEndL : Array[0..MaxProcs - 1] Of LongInt;
  ProcDef : LongInt;               { definition en cours (-1 : aucune) }
  { instruction analysee }
  StVerb : String[15];
  StN : LongInt;
  StKey : Array[1..MaxPar] Of String[15];
  StVal : Array[1..MaxPar] Of String;
  StEq : Array[1..MaxPar] Of Boolean;
  StExpr : String;
  StText : String;
  StErr : String;
  { job }
  RunState : LongInt;
  JobOn, JobAcct, JobAborted, JobEndReq : Boolean;
  JobName : String[8];
  JobUser : String[15];
  JobAc : String[15];
  JobT : Int64;                    { limite de temps (periodes) }
  JobTSec : LongInt;
  JobMfl, JobMaxFl : LongInt;
  JobJ : Array[0..7] Of Int64;
  JobAbt : LongInt;                { ABTCODE }
  JobStmts, JobSteps : LongInt;
  JobNoEcho : Boolean;
  JobLpp : LongInt;
  JobRerun : Boolean;
  JobAccN, JobSavN : LongInt;
  JobStartT : String[8];
  JobDate : String[10];
  JobOutDs, JobInDs, JobPrtDs : LongInt;
  JobDefN : LongInt;
  JobDef : Array[0..15] Of TCsLine;  { DISPOSE,DEFER }
  JobFile : String;
  { file des jobs soumis (fichiers) }
  QN : LongInt;
  QFile : Array[0..MaxQueue - 1] Of String[80];
  QSeq : LongInt;
  { station }
  LineBuf : String;
  Hist : Array[0..15] Of String[120];
  HistN, HistP : LongInt;
  PromptShown : Boolean;
  PagerOn : Boolean;
  PgDs, PgRows : LongInt;
  PgAfter : LongInt;               { etat apres la pagination }
  StepProg : String[15];
  StepClk : Int64;
  StepInstr : Int64;
  TestMode : Boolean;
  Banner0 : Boolean;

{ ------------------------------------------------------- utilitaires }

Function ValidDn(N : String) : Boolean;
Var K : LongInt;
Begin
  ValidDn := False;
  If (N = '') Or (Length(N) > 7) Then Exit;
  If Not (N[1] In ['A'..'Z', '$', '%', '@']) Then Exit;
  For K := 2 To Length(N) Do
    If Not (N[K] In ['A'..'Z', '0'..'9', '$', '%', '@']) Then Exit;
  ValidDn := True;
End;

Function DayStr(N : LongInt) : String;
Var Y, R, Mo, D : LongInt;
Begin
  Y := 2000 + N Div 372;
  R := N Mod 372;
  If R < 1 Then R := 1;
  Mo := (R - 1) Div 31 + 1;
  D := (R - 1) Mod 31 + 1;
  DayStr := Z2Str(Mo) + '/' + Z2Str(D) + '/' + Z2Str(Y Mod 100);
End;

{ ajoute une ligne a la fin de $IN sans deplacer la lecture }
Procedure DsAppendLn(I : LongInt; S : String);
Var P : LongInt;
Begin
  If I < 0 Then Exit;
  P := DS[I].Pos;
  DS[I].Pos := DS[I].Len;
  DsWriteRaw(I, S[1], Length(S));
  DS[I].Pos := P;
End;

Procedure DsAppendEOF(I : LongInt);
Var P : LongInt;
Begin
  If I < 0 Then Exit;
  P := DS[I].Pos;
  DS[I].Pos := DS[I].Len;
  DsWriteEOF(I);
  DS[I].Pos := P;
End;

{ un fichier complet (jusqu'a une fin de fichier) suit-il la position ? }
Function DsFileReady(I : LongInt) : Boolean;
Var P : LongInt;
Begin
  DsFileReady := False;
  If I < 0 Then Exit;
  P := DS[I].Pos;
  While P < DS[I].Len Do
  Begin
    If DS[I].Buf^[P] = 2 Then
    Begin
      DsFileReady := True;
      Exit;
    End;
    P := P + DsItemSize(I, P);
  End;
End;

{ lit un fichier de texte (jusqu'a la fin de fichier) dans L ; rend le
  nombre de lignes }
Function DsReadFile(I : LongInt; L : PLines; Max : LongInt) : LongInt;
Var N, R : LongInt;
Begin
  N := 0;
  Repeat
    R := DsReadRec(I);
    If R <> DS_OK Then Break;
    If N < Max Then
    Begin
      L^[N] := Copy(RecStr, 1, 96);
      Inc(N);
    End;
  Until False;
  SectMoved := SectMoved + N Div 40 + 1;
  DsReadFile := N;
End;

{ ------------------------------------------------- analyse d'instruction }

Function PHas(K : String) : Boolean;
Var J : LongInt;
Begin
  PHas := False;
  For J := 1 To StN Do
    If StKey[J] = K Then
    Begin
      PHas := True;
      Exit;
    End;
End;

Function PGet(K, Def : String) : String;
Var J : LongInt;
Begin
  PGet := Def;
  For J := 1 To StN Do
    If StKey[J] = K Then
    Begin
      If StVal[J] <> '' Then PGet := StVal[J];
      Exit;
    End;
End;

Function PNum(K : String; Def : LongInt) : LongInt;
Var S : String; Ok : Boolean; V : LongInt;
Begin
  S := PGet(K, '');
  If S = '' Then
  Begin
    PNum := Def;
    Exit;
  End;
  V := NumVal(S, Ok);
  If Not Ok Then
  Begin
    StErr := 'VALEUR NUMERIQUE INVALIDE : ' + K + '=' + S;
    V := Def;
  End;
  PNum := V;
End;

{ element N (1..) d'une liste a1:a2:a3 }
Function ListItem(S : String; N : LongInt) : String;
Var K : LongInt;
Begin
  ListItem := '';
  For K := 1 To N - 1 Do
  Begin
    If Pos(':', S) = 0 Then Exit;
    Delete(S, 1, Pos(':', S));
  End;
  If Pos(':', S) > 0 Then S := Copy(S, 1, Pos(':', S) - 1);
  ListItem := S;
End;

{ decoupe l'instruction : verbe, separateur, parametres, terminateur }
Function ParseStmt(S : String) : Boolean;
Var P, L, Dep, Q0 : LongInt; Q : Boolean; T, K, V : String; C : Char; Term : Boolean;
Begin
  ParseStmt := False;
  StVerb := ''; StN := 0; StExpr := ''; StErr := '';
  S := TrimS(S);
  StText := S;
  L := Length(S);
  P := 1;
  While (P <= L) And (UpCase(S[P]) In ['A'..'Z', '0'..'9', '$', '%', '@']) Do
  Begin
    If Length(StVerb) < 15 Then StVerb := StVerb + UpCase(S[P]);
    Inc(P);
  End;
  If StVerb = '' Then
  Begin
    StErr := 'VERBE ATTENDU';
    Exit;
  End;
  While (P <= L) And (S[P] = ' ') Do Inc(P);
  If (StVerb = 'IF') Or (StVerb = 'ELSEIF') Or (StVerb = 'EXITLOOP') Or (StVerb = 'SET') Then
  Begin
    If (P <= L) And (S[P] = '(') Then
    Begin
      Dep := 0; Q := False; Q0 := P;
      While P <= L Do
      Begin
        If S[P] = '''' Then Q := Not Q;
        If Not Q Then
        Begin
          If S[P] = '(' Then Inc(Dep)
          Else If S[P] = ')' Then
          Begin
            Dec(Dep);
            If Dep = 0 Then Break;
          End;
        End;
        Inc(P);
      End;
      If P > L Then
      Begin
        StErr := 'PARENTHESE FERMANTE MANQUANTE';
        Exit;
      End;
      StExpr := Copy(S, Q0 + 1, P - Q0 - 1);
    End
    Else If StVerb <> 'EXITLOOP' Then
    Begin
      StErr := StVerb + ' : EXPRESSION ENTRE PARENTHESES ATTENDUE';
      Exit;
    End;
    ParseStmt := True;
    Exit;
  End;
  If (P > L) Or (S[P] = '.') Or (S[P] = ')') Then
  Begin
    ParseStmt := True;
    Exit;
  End;
  If (S[P] <> ',') And (S[P] <> '(') Then
  Begin
    StErr := 'SEPARATEUR ATTENDU APRES LE VERBE (, OU ()';
    Exit;
  End;
  Inc(P);
  Term := False;
  Repeat
    { un parametre : jusqu'a , . ) hors des apostrophes }
    K := ''; V := ''; T := '';
    Q := False;
    While P <= L Do
    Begin
      C := S[P];
      If C = '''' Then
      Begin
        If Q And (P < L) And (S[P + 1] = '''') Then
        Begin
          T := T + '''';
          P := P + 2;
          Continue;
        End;
        Q := Not Q;
        T := T + #1;                { marque : le texte qui suit est cite }
        Inc(P);
        Continue;
      End;
      If Not Q And ((C = ',') Or (C = '.') Or (C = ')')) Then Break;
      If Q Then T := T + C Else If C <> ' ' Then T := T + UpCase(C);
      Inc(P);
    End;
    If Q Then
    Begin
      StErr := 'APOSTROPHE FERMANTE MANQUANTE';
      Exit;
    End;
    If (Pos('=', T) > 0) And ((Pos(#1, T) = 0) Or (Pos('=', T) < Pos(#1, T))) Then
    Begin
      K := Copy(T, 1, Pos('=', T) - 1);
      V := Copy(T, Pos('=', T) + 1, 255);
    End
    Else
    Begin
      K := T;
      V := '';
    End;
    While Pos(#1, K) > 0 Do Delete(K, Pos(#1, K), 1);
    While Pos(#1, V) > 0 Do Delete(V, Pos(#1, V), 1);
    If K <> '' Then
    Begin
      If StN >= MaxPar Then
      Begin
        StErr := 'TROP DE PARAMETRES';
        Exit;
      End;
      Inc(StN);
      StKey[StN] := Copy(K, 1, 15);
      StVal[StN] := V;
      StEq[StN] := Pos('=', T) > 0;
    End;
    If P > L Then Break;
    If S[P] = ',' Then Inc(P)
    Else
    Begin
      Term := True;
      Inc(P);
    End;
  Until Term;
  ParseStmt := True;
End;

{ ------------------------------------------------- expressions de COS }
{ J0 a J7, ABTCODE, FL, nombres (suffixe B : octal), + - * /, .EQ.
  .NE. .LT. .LE. .GT. .GE., .AND. .OR. .NOT., EQ NE LT LE GT GE AND OR
  NOT sans points, parentheses, chaines 'texte' (comparees entre elles) }

Var
  EvS : String;
  EvP : LongInt;
  EvErr : String;

Function EvOr : Int64; Forward;

Function EvAt(T : String) : Boolean;
Begin
  EvAt := UpStr(Copy(EvS, EvP, Length(T))) = T;
End;

Procedure EvSp;
Begin
  While (EvP <= Length(EvS)) And (EvS[EvP] = ' ') Do Inc(EvP);
End;

Function EvOp(T : String) : Boolean;
Begin
  EvSp;
  EvOp := False;
  If EvAt('.' + T + '.') Then
  Begin
    EvP := EvP + Length(T) + 2;
    EvOp := True;
  End;
End;

Function EvPrim : Int64;
Var S : String; V : Int64; Ok : Boolean; K : LongInt;
Begin
  EvPrim := 0;
  EvSp;
  If EvP > Length(EvS) Then
  Begin
    EvErr := 'EXPRESSION INCOMPLETE';
    Exit;
  End;
  If EvS[EvP] = '(' Then
  Begin
    Inc(EvP);
    EvPrim := EvOr;
    EvSp;
    If (EvP <= Length(EvS)) And (EvS[EvP] = ')') Then Inc(EvP) Else EvErr := 'PARENTHESE MANQUANTE';
    Exit;
  End;
  If EvS[EvP] = '''' Then
  Begin
    { chaine : valeur = ses 8 premiers caracteres (mot de 64 bits) }
    Inc(EvP);
    V := 0; K := 0;
    While (EvP <= Length(EvS)) And (EvS[EvP] <> '''') Do
    Begin
      If K < 8 Then V := (V Shl 8) Or Ord(UpCase(EvS[EvP]));
      Inc(K);
      Inc(EvP);
    End;
    Inc(EvP);
    While K < 8 Do
    Begin
      V := (V Shl 8) Or 32;
      Inc(K);
    End;
    EvPrim := V;
    Exit;
  End;
  S := '';
  While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['A'..'Z', '0'..'9', '$']) Do
  Begin
    S := S + UpCase(EvS[EvP]);
    Inc(EvP);
  End;
  If S = '' Then
  Begin
    EvErr := 'TERME INVALIDE PRES DE "' + Copy(EvS, EvP, 10) + '"';
    Exit;
  End;
  If S[1] In ['0'..'9'] Then
  Begin
    If S[Length(S)] = 'B' Then
    Begin
      V := 0;
      For K := 1 To Length(S) - 1 Do
        If S[K] In ['0'..'7'] Then V := V * 8 + Ord(S[K]) - 48 Else EvErr := 'NOMBRE OCTAL INVALIDE : ' + S;
    End
    Else
    Begin
      V := StrToI64(S, Ok);
      If Not Ok Then EvErr := 'NOMBRE INVALIDE : ' + S;
    End;
    EvPrim := V;
    Exit;
  End;
  If (Length(S) = 2) And (S[1] = 'J') And (S[2] In ['0'..'7']) Then EvPrim := JobJ[Ord(S[2]) - 48]
  Else If S = 'ABTCODE' Then EvPrim := JobAbt
  Else If S = 'FL' Then EvPrim := FL
  Else If S = 'TRUE' Then EvPrim := 1
  Else If S = 'FALSE' Then EvPrim := 0
  Else EvErr := 'SYMBOLE INCONNU : ' + S;
End;

Function EvUn : Int64;
Begin
  EvSp;
  If (EvP <= Length(EvS)) And (EvS[EvP] = '-') Then
  Begin
    Inc(EvP);
    EvUn := -EvUn;
  End
  Else If (EvP <= Length(EvS)) And (EvS[EvP] = '+') Then
  Begin
    Inc(EvP);
    EvUn := EvUn;
  End
  Else EvUn := EvPrim;
End;

Function EvMul : Int64;
Var V, W : Int64; C : Char;
Begin
  V := EvUn;
  Repeat
    EvSp;
    If (EvP > Length(EvS)) Or Not (EvS[EvP] In ['*', '/']) Then Break;
    C := EvS[EvP];
    Inc(EvP);
    W := EvUn;
    If C = '*' Then V := V * W
    Else If W = 0 Then EvErr := 'DIVISION PAR ZERO'
    Else V := V Div W;
  Until EvErr <> '';
  EvMul := V;
End;

Function EvAdd : Int64;
Var V, W : Int64; C : Char;
Begin
  V := EvMul;
  Repeat
    EvSp;
    If (EvP > Length(EvS)) Or Not (EvS[EvP] In ['+', '-']) Then Break;
    C := EvS[EvP];
    Inc(EvP);
    W := EvMul;
    If C = '+' Then V := V + W Else V := V - W;
  Until EvErr <> '';
  EvAdd := V;
End;

Function EvRel : Int64;
Var V, W : Int64; Op : LongInt;
Begin
  V := EvAdd;
  EvSp;
  Op := 0;
  If EvOp('EQ') Then Op := 1 Else If EvOp('NE') Then Op := 2 Else If EvOp('LT') Then Op := 3
  Else If EvOp('LE') Then Op := 4 Else If EvOp('GT') Then Op := 5 Else If EvOp('GE') Then Op := 6;
  If Op = 0 Then
  Begin
    EvRel := V;
    Exit;
  End;
  W := EvAdd;
  Case Op Of
    1 : EvRel := Ord(V = W);
    2 : EvRel := Ord(V <> W);
    3 : EvRel := Ord(V < W);
    4 : EvRel := Ord(V <= W);
    5 : EvRel := Ord(V > W);
    6 : EvRel := Ord(V >= W);
  End;
End;

Function EvNot : Int64;
Begin
  If EvOp('NOT') Then EvNot := Ord(EvNot = 0) Else EvNot := EvRel;
End;

Function EvAnd : Int64;
Var V, W : Int64;
Begin
  V := EvNot;
  While EvOp('AND') And (EvErr = '') Do
  Begin
    W := EvNot;
    V := Ord((V <> 0) And (W <> 0));
  End;
  EvAnd := V;
End;

Function EvOr : Int64;
Var V, W : Int64;
Begin
  V := EvAnd;
  While (EvOp('OR') Or EvOp('XOR')) And (EvErr = '') Do
  Begin
    W := EvAnd;
    V := Ord((V <> 0) Or (W <> 0));
  End;
  EvOr := V;
End;

{ evalue S ; Ok faux en cas d'erreur (EvErr) ; les operateurs sans
  points (J1 EQ 0) sont admis }
Function Evaluate(S : String; Var Ok : Boolean) : Int64;
Var V : Int64; K : LongInt; T : String;
Begin
  T := ' ' + UpStr(S) + ' ';
  For K := 1 To 9 Do
  Begin
    Case K Of
      1 : S := 'EQ'; 2 : S := 'NE'; 3 : S := 'LT'; 4 : S := 'LE'; 5 : S := 'GT';
      6 : S := 'GE'; 7 : S := 'AND'; 8 : S := 'OR'; 9 : S := 'NOT';
    End;
    While Pos(' ' + S + ' ', T) > 0 Do
      T := Copy(T, 1, Pos(' ' + S + ' ', T) - 1) + '.' + S + '.' + Copy(T, Pos(' ' + S + ' ', T) + Length(S) + 2, 255);
  End;
  EvS := T; EvP := 1; EvErr := '';
  V := EvOr;
  EvSp;
  If (EvErr = '') And (EvP <= Length(EvS)) Then EvErr := 'TEXTE EN TROP : ' + Copy(EvS, EvP, 20);
  Ok := EvErr = '';
  Evaluate := V;
End;

{ ------------------------------------------------- journal et sortie }

Procedure LogCsp(S : String);
Begin
  LogMsg('CSP', S);
End;

Procedure LogUser(S : String);
Begin
  LogMsg('USER', S);
End;

{ l'instruction elle-meme : au journal, pas en echo a la station }
Procedure LogEchoStmt(S : String);
Begin
  LogQuiet := True;
  LogMsg('CSP', S);
End;

{ erreur d'une etape (instruction) : journal, ABTCODE ; en traitement
  par lots COS saute ensuite a l'EXIT suivant }
Procedure StepAbort(S : String);
Begin
  LogMsg('CSP', '*** ' + S);
  JobAbt := 1;
  JobAborted := True;
End;

{ ------------------------------------------------- jeux de donnees }

Function NeedDs(N : String) : LongInt;
Var I : LongInt;
Begin
  NeedDs := -1;
  If N = '' Then
  Begin
    StepAbort('PARAMETRE DN= MANQUANT');
    Exit;
  End;
  I := DsFind(N);
  If I < 0 Then StepAbort('JEU DE DONNEES ' + N + ' INCONNU (PAS LOCAL AU JOB)');
  NeedDs := I;
End;

Function NewDs(N : String) : LongInt;
Var I : LongInt;
Begin
  NewDs := -1;
  If Not ValidDn(N) Then
  Begin
    StepAbort('NOM DE JEU DE DONNEES INVALIDE : ' + N);
    Exit;
  End;
  I := DsGet(N);
  If I < 0 Then StepAbort('TROP DE JEUX DE DONNEES LOCAUX (' + IStr(MaxDS) + ' AU PLUS)');
  NewDs := I;
End;

{ nom du jeu de sortie d'un parametre (0 : aucun) }
Function OutDs(K, Def : String) : LongInt;
Var N : String;
Begin
  N := PGet(K, Def);
  If PHas(K) And (PGet(K, '') = '') Then N := Def;
  If N = '0' Then OutDs := -1 Else OutDs := NewDs(N);
End;

Function PdsByFile(No : LongInt) : LongInt;
Var K : LongInt;
Begin
  PdsByFile := -1;
  For K := 0 To PdsN - 1 Do
    If Pds[K].FileNo = No Then
    Begin
      PdsByFile := K;
      Exit;
    End;
End;

{ mode d'acces accorde a JobUser sur l'entree K : 0 aucun, 1 lecture,
  2 ecriture, 3 maintenance }
Function PdsMode(K : LongInt) : LongInt;
Var M, P : LongInt; S, U : String; C : Char;
Begin
  If Pds[K].Own = JobUser Then
  Begin
    PdsMode := 3;
    Exit;
  End;
  M := 0;
  If Pds[K].Pam <> '' Then
    Case Pds[K].Pam[1] Of
      'R', 'E' : M := 1;
      'W', 'A', 'U' : M := 2;
      'M' : M := 3;
    End;
  S := Pds[K].Perm;
  While S <> '' Do
  Begin
    P := Pos(';', S);
    If P = 0 Then P := Length(S) + 1;
    U := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    If (Pos(':', U) > 0) And (Copy(U, 1, Pos(':', U) - 1) = JobUser) Then
    Begin
      C := U[Length(U)];
      If (C = 'R') And (M < 1) Then M := 1;
      If (C = 'W') And (M < 2) Then M := 2;
      If (C = 'M') Then M := 3;
      If C = 'N' Then M := 0;
    End;
  End;
  PdsMode := M;
End;

Function PdsLine(K : LongInt) : String;
Begin
  PdsLine := 'PDN=' + Pds[K].Pdn + ' ID=' + Pds[K].Id + ' ED=' + IStr(Pds[K].Ed) + ' OWN=' + Pds[K].Own;
End;

Procedure DoAccess(Quiet : Boolean);
Var Dn, Pdn, Id, Own : String; Ed, K, I, M : LongInt;
Begin
  Dn := PGet('DN', ''); Pdn := PGet('PDN', Dn);
  If Dn = '' Then Dn := Pdn;
  If Pdn = '' Then
  Begin
    StepAbort('ACCESS : DN= OU PDN= ATTENDU');
    Exit;
  End;
  Id := PGet('ID', ''); Own := PGet('OWN', JobUser); Ed := PNum('ED', 0);
  K := PdsFind(Pdn, Id, Own, Ed);
  If K < 0 Then
  Begin
    If PHas('NA') Then
    Begin
      LogMsg('PDM', 'JEU PERMANENT ABSENT (NA) : PDN=' + Pdn + ' ID=' + Id + ' OWN=' + Own);
      Exit;
    End;
    StepAbort('JEU PERMANENT INTROUVABLE : PDN=' + Pdn + ' ID=' + Id + ' OWN=' + Own);
    Exit;
  End;
  M := PdsMode(K);
  If M < 1 Then
  Begin
    StepAbort('ACCES REFUSE A ' + PdsLine(K) + ' (PERMIT OU PAM=)');
    Exit;
  End;
  If (Pds[K].RPw <> '') And (PGet('R', '') <> Pds[K].RPw) Then
  Begin
    StepAbort('MOT DE PASSE DE LECTURE (R=) INVALIDE : PDN=' + Pdn);
    Exit;
  End;
  If Not ValidDn(Dn) Then
  Begin
    StepAbort('NOM DE JEU LOCAL INVALIDE : ' + Dn);
    Exit;
  End;
  I := DsCreate(Dn);
  If I < 0 Then
  Begin
    StepAbort('TROP DE JEUX DE DONNEES LOCAUX');
    Exit;
  End;
  If Not DsLoadRaw(I, PdsFile(Pds[K].FileNo)) Then
  Begin
    DsRelease(I);
    StepAbort('FICHIER DU JEU PERMANENT ILLISIBLE : ' + PdsFile(Pds[K].FileNo));
    Exit;
  End;
  DS[I].Perm := Pds[K].FileNo;
  DS[I].PermW := (M >= 2) And ((Pds[K].WPw = '') Or (PGet('W', '') = Pds[K].WPw));
  DS[I].PermM := (M >= 3) And ((Pds[K].MPw = '') Or (PGet('M', '') = Pds[K].MPw));
  Pds[K].Accessed := DayNum;
  Inc(Pds[K].NAcc);
  PdsStore;
  Inc(JobAccN);
  SectMoved := SectMoved + DsSectors(I);
  If Not Quiet Then LogMsg('PDM', 'PD000 - ' + PdsLine(K) + ' ACCES (DN=' + Dn + ')');
End;

Procedure PdsSetAttr(K : LongInt);
Var S : String;
Begin
  If PHas('RT') Then Pds[K].Rt := PNum('RT', 45);
  If PHas('R') Then Pds[K].RPw := Copy(PGet('R', ''), 1, 8);
  If PHas('W') Then Pds[K].WPw := Copy(PGet('W', ''), 1, 8);
  If PHas('M') Then Pds[K].MPw := Copy(PGet('M', ''), 1, 8);
  If PHas('PAM') Then
  Begin
    S := PGet('PAM', 'N');
    Pds[K].Pam := Copy(S, 1, 1);
  End;
  If PHas('TEXT') Then Pds[K].Text := Copy(PGet('TEXT', ''), 1, 40);
End;

Procedure DoSave;
Var Dn, Pdn, Id : String; Ed, K, I, Mx : LongInt;
Begin
  Dn := PGet('DN', '');
  I := NeedDs(Dn);
  If I < 0 Then Exit;
  Pdn := PGet('PDN', Dn); Id := PGet('ID', '');
  If Length(Pdn) > 15 Then
  Begin
    StepAbort('PDN= TROP LONG (15 CARACTERES AU PLUS)');
    Exit;
  End;
  Mx := PdsMaxEd(Pdn, Id, JobUser);
  Ed := PNum('ED', Mx + 1);
  If PdsFind(Pdn, Id, JobUser, Ed) >= 0 Then
  Begin
    StepAbort('L''EDITION EXISTE DEJA : PDN=' + Pdn + ' ED=' + IStr(Ed));
    Exit;
  End;
  If (Ed < 1) Or (Ed > 4095) Then
  Begin
    StepAbort('ED= HORS LIMITES (1 A 4095)');
    Exit;
  End;
  If PdsN >= MaxPds Then
  Begin
    StepAbort('CATALOGUE DES JEUX PERMANENTS PLEIN');
    Exit;
  End;
  K := PdsN;
  FillChar(Pds[K], SizeOf(TPds), 0);
  Pds[K].Pdn := Pdn; Pds[K].Id := Id; Pds[K].Own := JobUser; Pds[K].Ed := Ed;
  Pds[K].Rt := 45; Pds[K].Created := DayNum; Pds[K].Accessed := DayNum; Pds[K].NAcc := 0;
  Pds[K].Size := DS[I].Len; Pds[K].FileNo := PdsNextFile;
  Pds[K].Pam := 'N'; Pds[K].Text := ''; Pds[K].Perm := '';
  Pds[K].RPw := ''; Pds[K].WPw := ''; Pds[K].MPw := '';
  PdsSetAttr(K);
  If Not DsSaveRaw(I, PdsFile(PdsNextFile)) Then
  Begin
    StepAbort('ECRITURE IMPOSSIBLE : ' + PdsFile(PdsNextFile));
    Exit;
  End;
  Inc(PdsNextFile);
  Inc(PdsN);
  PdsStore;
  DS[I].Perm := Pds[K].FileNo; DS[I].PermW := True; DS[I].PermM := True;
  Inc(JobSavN);
  SectMoved := SectMoved + DsSectors(I);
  LogMsg('PDM', 'PD000 - ' + PdsLine(K) + ' SAUVE (' + IStr(DsSectors(I)) + ' SECTEURS)');
End;

Function PermOf(I : LongInt; Maint : Boolean) : LongInt;
Var K : LongInt;
Begin
  PermOf := -1;
  If DS[I].Perm < 0 Then
  Begin
    StepAbort(DS[I].Name + ' N''EST PAS UN JEU PERMANENT ACCEDE (ACCESS)');
    Exit;
  End;
  K := PdsByFile(DS[I].Perm);
  If K < 0 Then
  Begin
    StepAbort('JEU PERMANENT DE ' + DS[I].Name + ' SUPPRIME');
    Exit;
  End;
  If Maint And Not DS[I].PermM Then
  Begin
    StepAbort('PERMISSION DE MAINTENANCE (M=) REQUISE POUR ' + DS[I].Name);
    Exit;
  End;
  If Not Maint And Not DS[I].PermW Then
  Begin
    StepAbort('PERMISSION D''ECRITURE (W=) REQUISE POUR ' + DS[I].Name);
    Exit;
  End;
  PermOf := K;
End;

Procedure DoDelete;
Var I, K : LongInt; L : String;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  K := PermOf(I, True);
  If K < 0 Then Exit;
  L := PdsLine(K);
  PdsRemove(K);
  PdsStore;
  DS[I].Perm := -1;
  LogMsg('PDM', 'PD000 - ' + L + ' SUPPRIME');
End;

Procedure DoAdjust;
Var I, K : LongInt;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  K := PermOf(I, False);
  If K < 0 Then Exit;
  If Not DsSaveRaw(I, PdsFile(Pds[K].FileNo)) Then
  Begin
    StepAbort('ECRITURE IMPOSSIBLE : ' + PdsFile(Pds[K].FileNo));
    Exit;
  End;
  Pds[K].Size := DS[I].Len;
  PdsStore;
  SectMoved := SectMoved + DsSectors(I);
  LogMsg('PDM', 'PD000 - ' + PdsLine(K) + ' AJUSTE (' + IStr(DsSectors(I)) + ' SECTEURS)');
End;

Procedure DoModify;
Var I, K : LongInt; N, Id : String; Ed : LongInt;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  K := PermOf(I, True);
  If K < 0 Then Exit;
  N := PGet('NPDN', PGet('PDN', Pds[K].Pdn));
  Id := PGet('NID', PGet('ID', Pds[K].Id));
  Ed := PNum('NED', PNum('ED', Pds[K].Ed));
  If ((N <> Pds[K].Pdn) Or (Id <> Pds[K].Id) Or (Ed <> Pds[K].Ed)) And (PdsFind(N, Id, Pds[K].Own, Ed) >= 0) Then
  Begin
    StepAbort('UN JEU PERMANENT PORTE DEJA CE NOM : PDN=' + N + ' ED=' + IStr(Ed));
    Exit;
  End;
  Pds[K].Pdn := N; Pds[K].Id := Id; Pds[K].Ed := Ed;
  PdsSetAttr(K);
  PdsStore;
  LogMsg('PDM', 'PD000 - ' + PdsLine(K) + ' MODIFIE');
End;

Procedure DoPermit;
Var Pdn, Id, U, Am, S, T, R : String; K, P : LongInt;
Begin
  Pdn := PGet('PDN', ''); Id := PGet('ID', '');
  K := PdsFind(Pdn, Id, JobUser, PNum('ED', 0));
  If K < 0 Then
  Begin
    StepAbort('PERMIT : JEU PERMANENT INTROUVABLE (PDN=' + Pdn + ', PROPRIETAIRE ' + JobUser + ')');
    Exit;
  End;
  If PHas('PAM') Then Pds[K].Pam := Copy(PGet('PAM', 'N'), 1, 1);
  U := PGet('USER', '');
  If U <> '' Then
  Begin
    Am := Copy(PGet('AM', 'R'), 1, 1);
    If Not (Am[1] In ['R', 'W', 'M', 'N', 'E', 'A', 'U']) Then
    Begin
      StepAbort('AM= : R, W, M OU N');
      Exit;
    End;
    { retire l'ancienne permission de U }
    S := Pds[K].Perm; T := '';
    While S <> '' Do
    Begin
      P := Pos(';', S);
      If P = 0 Then P := Length(S) + 1;
      R := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      If (R <> '') And (Copy(R, 1, Pos(':', R) - 1) <> U) Then T := T + R + ';';
    End;
    If Am <> 'N' Then T := T + U + ':' + Am + ';';
    If Length(T) > 80 Then
    Begin
      StepAbort('PERMIT : TROP DE PERMISSIONS');
      Exit;
    End;
    Pds[K].Perm := T;
  End;
  PdsStore;
  LogMsg('PDM', 'PD000 - ' + PdsLine(K) + ' PERMIT ' + U + ' AM=' + PGet('AM', 'R') + ' PAM=' + Pds[K].Pam);
End;

Procedure DoAudit;
Var O, K, N : LongInt; Own, Pdn, Id, L : String; Lo : Boolean;
Begin
  O := OutDs('L', '$OUT');
  Own := PGet('OWN', JobUser); Pdn := PGet('PDN', ''); Id := PGet('ID', '');
  Lo := PGet('LO', 'S') = 'L';
  DsWriteLn(O, ' AUDIT DES JEUX DE DONNEES PERMANENTS - PROPRIETAIRE ' + Own + '   ' + DateStr + ' ' + TimeStr);
  DsWriteLn(O, '');
  DsWriteLn(O, ' PDN             ID        ED  CREATION  ACCES     NACC  SECT  RT PAM TEXTE');
  N := 0;
  For K := 0 To PdsN - 1 Do
    If (Pds[K].Own = Own) And ((Pdn = '') Or (Pds[K].Pdn = Pdn)) And ((Id = '') Or (Pds[K].Id = Id)) Then
    Begin
      If (Own <> JobUser) And (PdsMode(K) = 0) Then Continue;
      L := ' ' + PadR(Pds[K].Pdn, 15) + ' ' + PadR(Pds[K].Id, 8) + PadL(IStr(Pds[K].Ed), 4) + '  ' +
           DayStr(Pds[K].Created) + '  ' + DayStr(Pds[K].Accessed) + PadL(IStr(Pds[K].NAcc), 6) +
           PadL(IStr((Pds[K].Size + 4095) Div 4096), 6) + PadL(IStr(Pds[K].Rt), 4) + '  ' + PadR(Pds[K].Pam, 2) + ' ' +
           Pds[K].Text;
      { ecran de 80 colonnes : TEXT= entier avec LO=L }
      If Length(L) > 78 Then L := Copy(L, 1, 78);
      DsWriteLn(O, L);
      If Lo Then
      Begin
        If Pds[K].Text <> '' Then DsWriteLn(O, '       TEXTE : ' + Pds[K].Text);
        L := '       MOTS DE PASSE : ';
        If Pds[K].RPw <> '' Then L := L + 'R ' Else L := L + '- ';
        If Pds[K].WPw <> '' Then L := L + 'W ' Else L := L + '- ';
        If Pds[K].MPw <> '' Then L := L + 'M ' Else L := L + '- ';
        L := L + '  OCTETS : ' + IStr(Pds[K].Size) + '   PERMIT : ' + Pds[K].Perm;
        DsWriteLn(O, L);
      End;
      Inc(N);
    End;
  DsWriteLn(O, '');
  DsWriteLn(O, ' ' + IStr(N) + ' JEU(X) DE DONNEES PERMANENT(S)');
  LogCsp('AUDIT : ' + IStr(N) + ' JEU(X) PERMANENT(S) DE ' + Own);
End;

{ nom de fichier du frontal (OS2-Zero) }
Function FrontName(Def : String) : String;
Var T : String;
Begin
  T := PGet('TEXT', '');
  If T = '' Then T := PGet('SDN', '');
  If T = '' Then T := Def;
  FrontName := UserPath(T);
End;

Procedure DoFetch(Quiet : Boolean);
Var Dn, F : String; I : LongInt;
Begin
  Dn := PGet('DN', '');
  If Dn = '' Then
  Begin
    StepAbort('FETCH : DN= ATTENDU');
    Exit;
  End;
  F := FrontName(Dn);
  If Not FileExistsH(F) Then
  Begin
    StepAbort('FETCH : FICHIER INTROUVABLE SUR LE FRONTAL : ' + F);
    Exit;
  End;
  I := NewDs(Dn);
  If I < 0 Then Exit;
  If Not DsLoadFile(I, F, (PGet('DF', 'CB') = 'BB') Or (PGet('DF', 'CB') = 'TR')) Then
  Begin
    StepAbort('FETCH : LECTURE IMPOSSIBLE : ' + F);
    Exit;
  End;
  SectMoved := SectMoved + DsSectors(I);
  If Not Quiet Then LogCsp('FETCH : ' + F + ' -> ' + Dn + ' (' + IStr(DS[I].Len) + ' OCTETS)');
End;

Procedure DoAcquire;
Var Pdn, Id, Own : String; K : LongInt;
Begin
  Pdn := PGet('PDN', PGet('DN', '')); Id := PGet('ID', ''); Own := PGet('OWN', JobUser);
  K := PdsFind(Pdn, Id, Own, PNum('ED', 0));
  If K >= 0 Then
  Begin
    DoAccess(False);
    Exit;
  End;
  DoFetch(False);
  If JobAborted Then Exit;
  DoSave;
End;

{ file des jobs : fichier a soumettre apres le job en cours }
Procedure QueueFile(F : String);
Begin
  If QN >= MaxQueue Then
  Begin
    StepAbort('FILE DES JOBS PLEINE');
    Exit;
  End;
  QFile[QN] := F;
  Inc(QN);
End;

Procedure SubmitDs(I : LongInt);
Var F : String;
Begin
  Inc(QSeq);
  F := CosRoot + 'OUT' + PathSep + 'Q' + IStr(QSeq) + '.JOB';
  DsRewind(I);
  If Not DsSaveText(I, F) Then
  Begin
    StepAbort('SUBMIT : ECRITURE IMPOSSIBLE : ' + F);
    Exit;
  End;
  QueueFile(F);
  If Not JobAborted Then LogCsp('JOB SOUMIS DEPUIS ' + DS[I].Name + ' (IL PASSERA APRES CE JOB)');
End;

Procedure DoDispose(Defer : Boolean);
Var I, J, N : LongInt; Dc, F : String;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  If PHas('DEFER') And Not Defer Then
  Begin
    If JobDefN < 16 Then
    Begin
      JobDef[JobDefN] := StText;
      Inc(JobDefN);
    End;
    LogCsp('DISPOSE DIFFERE DE ' + DS[I].Name + ' (A LA FIN DU JOB)');
    Exit;
  End;
  Dc := PGet('DC', 'PR');
  DsRewind(I);
  If Dc = 'PR' Then
  Begin
    J := JobPrtDs;
    DsWriteLn(J, '1');
    DsWriteLn(J, ' ---- JEU DE DONNEES ' + DS[I].Name + ' (DISPOSE,DC=PR) ----');
    N := DsCopy(I, J, 0, 2);
    LogCsp('DISPOSE : ' + DS[I].Name + ' IMPRIME (' + IStr(N) + ' ENREGISTREMENTS)');
  End
  Else If Dc = 'IN' Then SubmitDs(I)
  Else If Dc = 'SC' Then
  Begin
    LogCsp('DISPOSE : ' + DS[I].Name + ' DETRUIT (DC=SC)');
    If DS[I].Name[1] <> '$' Then DsRelease(I);
    Exit;
  End
  Else
  Begin
    If Dc <> 'ST' Then LogCsp('DC=' + Dc + ' : PERIPHERIQUE ABSENT, TRAITE COMME DC=ST');
    If PHas('TEXT') Or PHas('SDN') Then F := FrontName(DS[I].Name)
    Else F := CosRoot + 'OUT' + PathSep + DS[I].Name + '.TXT';
    If Not DsSaveText(I, F) Then
    Begin
      StepAbort('DISPOSE : ECRITURE IMPOSSIBLE : ' + F);
      Exit;
    End;
    LogCsp('DISPOSE : ' + DS[I].Name + ' -> ' + F);
  End;
  DsRewind(I);
End;

Procedure DoRelease;
Var L, N : String; K, I, J : LongInt; Save : String;
Begin
  L := PGet('DN', '');
  K := 1;
  Repeat
    N := ListItem(L, K);
    If N = '' Then Break;
    I := DsFind(N);
    If I < 0 Then LogCsp('RELEASE : ' + N + ' N''EST PAS LOCAL')
    Else If (N = '$IN') Or (N = '$OUT') Then LogCsp('RELEASE : ' + N + ' EST UN JEU DU JOB, GARDE')
    Else
    Begin
      { disposition differee de ce jeu }
      For J := 0 To JobDefN - 1 Do
        If JobDef[J] <> '' Then
        Begin
          Save := StText;
          If ParseStmt(JobDef[J]) And (PGet('DN', '') = N) Then
          Begin
            DoDispose(True);
            JobDef[J] := '';
          End;
          Dummy := Ord(ParseStmt(Save));
        End;
      DsRelease(I);
      LogCsp('RELEASE : ' + N);
    End;
    Inc(K);
  Until False;
End;

Procedure DoCopy(Mode : LongInt);
Var I, O, N, K : LongInt; Nm : String;
Begin
  I := NeedDs(PGet('I', '$IN'));
  If I < 0 Then Exit;
  O := NewDs(PGet('O', '$OUT'));
  If O < 0 Then Exit;
  If I = O Then
  Begin
    StepAbort('I= ET O= DESIGNENT LE MEME JEU');
    Exit;
  End;
  Case Mode Of
    0 : Begin N := PNum('NR', 1); Nm := 'COPYR'; End;
    1 : Begin N := PNum('NF', 1); Nm := 'COPYF'; End;
  Else
    Begin N := 0; Nm := 'COPYD'; End;
  End;
  K := DsCopy(I, O, N, Mode);
  LogCsp(Nm + ' : ' + IStr(K) + ' ENREGISTREMENT(S) DE ' + DS[I].Name + ' VERS ' + DS[O].Name);
End;

Procedure DoSkip(Mode : LongInt);
Var I, N, K : LongInt;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  Case Mode Of
    0 :
      Begin
        N := PNum('NR', 1);
        K := DsSkipR(I, N);
        LogCsp('SKIPR : ' + IStr(K) + ' ENREGISTREMENT(S) SAUTE(S) SUR ' + DS[I].Name);
      End;
    1 :
      Begin
        N := PNum('NF', 1);
        K := DsSkipF(I, N);
        LogCsp('SKIPF : ' + IStr(K) + ' FICHIER(S) SAUTE(S) SUR ' + DS[I].Name);
      End;
  Else
    Begin
      DS[I].Pos := DS[I].Len;
      LogCsp('SKIPD : ' + DS[I].Name + ' EN FIN DE DONNEES');
    End;
  End;
End;

Procedure DoWriteDs;
Var I, N, Rl, K, W : LongInt; S, T : String;
Begin
  I := NewDs(PGet('DN', ''));
  If I < 0 Then Exit;
  N := PNum('NR', 10); Rl := PNum('RL', 8);
  If Rl > 31 Then Rl := 31;
  If Rl < 1 Then Rl := 1;
  If (N < 0) Or (N > 100000) Then N := 10;
  DsRewind(I);
  For K := 1 To N Do
  Begin
    S := '';
    For W := 1 To Rl Do
    Begin
      T := IStr(K);
      While Length(T) < 5 Do T := '0' + T;
      S := S + T + Z2Str(W Mod 100) + ' ';
    End;
    DsWriteLn(I, S);
  End;
  DsWriteEOF(I);
  DsRewind(I);
  LogCsp('WRITEDS : ' + IStr(N) + ' ENREGISTREMENT(S) DE ' + IStr(Rl) + ' MOT(S) DANS ' + DS[I].Name);
End;

Procedure DoCompare;
Var A, B, O, Ra, Rb, N, D, Me : LongInt; Sa : String;
Begin
  A := NeedDs(PGet('A', ''));
  If A < 0 Then Exit;
  B := NeedDs(PGet('B', ''));
  If B < 0 Then Exit;
  O := OutDs('L', '$OUT');
  Me := PNum('ME', 100);
  DsRewind(A); DsRewind(B);
  N := 0; D := 0;
  DsWriteLn(O, ' COMPARE ' + DS[A].Name + ' ET ' + DS[B].Name);
  Repeat
    Ra := DsReadRec(A);
    Sa := RecStr;
    Rb := DsReadRec(B);
    If (Ra = DS_EOD) And (Rb = DS_EOD) Then Break;
    Inc(N);
    If (Ra <> Rb) Or (Sa <> RecStr) Then
    Begin
      Inc(D);
      If D <= Me Then
      Begin
        DsWriteLn(O, ' DIFFERENCE A L''ELEMENT ' + IStr(N) + ' :');
        If Ra = DS_OK Then DsWriteLn(O, '   A: ' + Sa) Else DsWriteLn(O, '   A: (FIN DE FICHIER)');
        If Rb = DS_OK Then DsWriteLn(O, '   B: ' + RecStr) Else DsWriteLn(O, '   B: (FIN DE FICHIER)');
      End;
    End;
  Until (Ra = DS_EOD) Or (Rb = DS_EOD) Or (N > 1000000);
  DsRewind(A); DsRewind(B);
  DsWriteLn(O, ' ' + IStr(D) + ' DIFFERENCE(S)');
  LogCsp('COMPARE : ' + IStr(D) + ' DIFFERENCE(S) ENTRE ' + DS[A].Name + ' ET ' + DS[B].Name);
  If D > 0 Then JobAbt := 0;
End;

{ ------------------------------------------------- DUMPJOB, DUMP, DEBUG }

Procedure DoDumpJob;
Var I, N, K, P : LongInt; B : PBytes; Sz : LongInt; Hd : String[8];
  Procedure PutW(V : Int64);
  Var J : LongInt;
  Begin
    For J := 7 DownTo 0 Do
    Begin
      B^[P] := LongInt(ShrQ(V, J * 8) And 255);
      Inc(P);
    End;
  End;
Begin
  I := NewDs('$DUMP');
  If I < 0 Then Exit;
  N := ImgWords + 64;
  If N > FL Then N := FL;
  If Not DumpOk Then N := 0;
  Sz := 8 + 8 * (8 + 8 + 64 + 64 + 8) + 8 + N * 8 + 8 + SymN * 24;
  B := BigMem(Sz + 16);
  If B = Nil Then
  Begin
    StepAbort('DUMPJOB : MEMOIRE INSUFFISANTE');
    Exit;
  End;
  P := 0;
  Hd := 'DUMPJOB ';
  For K := 1 To 8 Do
  Begin
    B^[P] := Ord(Hd[K]);
    Inc(P);
  End;
  For K := 0 To 7 Do PutW(RA[K]);
  For K := 0 To 7 Do PutW(RS[K]);
  For K := 0 To 63 Do PutW(RB[K]);
  For K := 0 To 63 Do PutW(RTr[K]);
  PutW(PC); PutW(RVL); PutW(RVM); PutW(CpuDial); PutW(CpuEnd); PutW(ImgEntry); PutW(FL); PutW(CpuInstr);
  PutW(N);
  For K := 0 To N - 1 Do PutW(Mem^[K]);
  PutW(SymN);
  For K := 0 To SymN - 1 Do
  Begin
    FillChar(B^[P], 8, 32);
    Move(SymName[K][1], B^[P], Length(SymName[K]));
    P := P + 8;
    PutW(SymAddr[K]);
    B^[P] := Ord(SymType[K]); P := P + 8;
    B^[P - 4] := SymDim[K] And 255; B^[P - 3] := (SymDim[K] Shr 8) And 255; B^[P - 2] := (SymDim[K] Shr 16) And 255;
  End;
  DsFreeBuf(I);
  DsWriteRaw(I, B^[0], P);
  DsRewind(I);
  BigFree(B, Sz + 16);
  LogCsp('DUMPJOB : IMAGE DU JOB DANS $DUMP (' + IStr(N) + ' MOTS)');
End;

Var
  DmB : PBytes;
  DmP : LongInt;

Function DmW : Int64;
Var V : Int64; J : LongInt;
Begin
  V := 0;
  For J := 0 To 7 Do
  Begin
    V := (V Shl 8) Or DmB^[DmP];
    Inc(DmP);
  End;
  DmW := V;
End;

{ ouvre le jeu de DUMPJOB (premier enregistrement) ; rend False si ce
  n'en est pas un }
Function DmOpen(I : LongInt) : Boolean;
Begin
  DmOpen := False;
  If (I < 0) Or (DS[I].Len < 12) Or (DS[I].Buf^[0] <> 1) Then Exit;
  DmB := @DS[I].Buf^[4];
  If (DmB^[0] <> Ord('D')) Or (DmB^[4] <> Ord('J')) Then Exit;
  DmP := 8;
  DmOpen := True;
End;

Procedure DoDump;
Var I, O, K, N, Fw, Lw, A, Same : LongInt; V : Int64; L, Prev : String;
Begin
  I := NeedDs(PGet('I', '$DUMP'));
  If I < 0 Then Exit;
  If Not DmOpen(I) Then
  Begin
    StepAbort(DS[I].Name + ' N''EST PAS UN JEU DE DUMPJOB');
    Exit;
  End;
  O := OutDs('O', '$OUT');
  DsWriteLn(O, ' DUMP DU JOB ' + JobName + '   (REGISTRES ET MEMOIRE EN OCTAL)');
  L := ' A :';
  For K := 0 To 7 Do L := L + ' ' + OctL(LongInt(DmW And $FFFFFF), 8);
  DsWriteLn(O, L);
  For K := 0 To 7 Do
  Begin
    V := DmW;
    DsWriteLn(O, ' S' + IStr(K) + ' : ' + OctW(V) + '   ' + PadL(I64Str(V), 20));
  End;
  L := '';
  For K := 0 To 63 Do
  Begin
    V := DmW;
    If V <> 0 Then L := L + ' B' + OctL(K, 2) + '=' + OctL(LongInt(V And $FFFFFF), 8);
    If Length(L) > 60 Then
    Begin
      DsWriteLn(O, L);
      L := '';
    End;
  End;
  If L <> '' Then DsWriteLn(O, L);
  L := '';
  For K := 0 To 63 Do
  Begin
    V := DmW;
    If V <> 0 Then DsWriteLn(O, ' T' + OctL(K, 2) + ' : ' + OctW(V));
  End;
  V := DmW;
  L := ' P=' + OctL(LongInt(V), 8);
  V := DmW; L := L + '  VL=' + IStr(LongInt(V));
  V := DmW; L := L + '  VM=' + OctW(V);
  V := DmW;
  V := DmW; L := L + '  FIN=' + IStr(LongInt(V));
  V := DmW;
  V := DmW; L := L + '  FL=' + IStr(LongInt(V));
  V := DmW; L := L + '  INSTR=' + I64Str(V);
  DsWriteLn(O, L);
  N := LongInt(DmW);
  Fw := PNum('FW', 0); Lw := PNum('LW', N - 1);
  If Lw > N - 1 Then Lw := N - 1;
  If Fw < 0 Then Fw := 0;
  DsWriteLn(O, ' MEMOIRE ' + OctL(Fw, 8) + ' A ' + OctL(Lw, 8));
  A := Fw;
  Prev := ''; Same := 0;
  While A <= Lw Do
  Begin
    L := '';
    For K := 0 To 2 Do
      If (A + K >= Fw) And (A + K <= Lw) And (A + K < N) Then
      Begin
        DmP := 8 + 8 * (8 + 8 + 64 + 64 + 8) + 8 + (A + K) * 8;
        L := L + ' ' + OctW(DmW);
      End
      Else L := L + PadR('', 23);
    If L = Prev Then Inc(Same)
    Else
    Begin
      If Same > 0 Then DsWriteLn(O, '          ... ' + IStr(Same) + ' LIGNE(S) IDENTIQUE(S)');
      Same := 0;
      DsWriteLn(O, ' ' + OctL(A, 7) + L);
      Prev := L;
    End;
    A := A + 3;
  End;
  If Same > 0 Then DsWriteLn(O, '          ... ' + IStr(Same) + ' LIGNE(S) IDENTIQUE(S)');
  LogCsp('DUMP : ' + IStr(Lw - Fw + 1) + ' MOTS DE ' + DS[I].Name);
End;

Procedure DoDebug;
Var I, O, K, N, SN, A, D, J, Md : LongInt; V : Int64; Nm, Sy, L : String; Ty : Char;
    Base : LongInt;
Begin
  I := NeedDs(PGet('I', '$DUMP'));
  If I < 0 Then Exit;
  If Not DmOpen(I) Then
  Begin
    StepAbort(DS[I].Name + ' N''EST PAS UN JEU DE DUMPJOB');
    Exit;
  End;
  O := OutDs('O', '$OUT');
  Sy := PGet('SYMS', '');
  Md := PNum('MAXDIM', 10);
  DmP := 8 + 8 * (8 + 8 + 64 + 64 + 8);
  N := LongInt(DmW);
  Base := DmP;
  DmP := Base + N * 8;
  SN := LongInt(DmW);
  DsWriteLn(O, ' DEBUG - VALEURS DES SYMBOLES DU PROGRAMME (JOB ' + JobName + ')');
  If SN = 0 Then DsWriteLn(O, ' PAS DE TABLE DES SYMBOLES (PROGRAMME SANS SYMBOLES OU PAS DE PROGRAMME)');
  For K := 0 To SN - 1 Do
  Begin
    Nm := '';
    For J := 0 To 7 Do If DmB^[DmP + J] > 32 Then Nm := Nm + Chr(DmB^[DmP + J]);
    DmP := DmP + 8;
    A := LongInt(DmW);
    Ty := Chr(DmB^[DmP]);
    D := DmB^[DmP + 4] Or (DmB^[DmP + 5] Shl 8) Or (DmB^[DmP + 6] Shl 16);
    DmP := DmP + 8;
    If (Sy <> '') And (Pos(':' + Nm + ':', ':' + Sy + ':') = 0) Then Continue;
    If D < 1 Then D := 1;
    L := ' ' + PadR(Nm, 8);
    If D > 1 Then L := L + '(' + IStr(D) + ')';
    L := PadR(L, 16) + '=';
    For J := 0 To MinL(D, Md) - 1 Do
    Begin
      If A + J >= N Then Break;
      { mot A+J du vidage }
      V := (Int64(DmB^[Base + (A + J) * 8]) Shl 56) Or (Int64(DmB^[Base + (A + J) * 8 + 1]) Shl 48) Or
           (Int64(DmB^[Base + (A + J) * 8 + 2]) Shl 40) Or (Int64(DmB^[Base + (A + J) * 8 + 3]) Shl 32) Or
           (Int64(DmB^[Base + (A + J) * 8 + 4]) Shl 24) Or (Int64(DmB^[Base + (A + J) * 8 + 5]) Shl 16) Or
           (Int64(DmB^[Base + (A + J) * 8 + 6]) Shl 8) Or Int64(DmB^[Base + (A + J) * 8 + 7]);
      If Ty = 'I' Then L := L + ' ' + I64Str(V)
      Else If Ty = 'R' Then L := L + ' ' + FmtReal(CrayToD(V))
      Else L := L + ' ' + OctW(V);
      If Length(L) > 100 Then
      Begin
        DsWriteLn(O, L);
        L := PadR('', 17);
      End;
    End;
    If D > Md Then L := L + ' ...';
    DsWriteLn(O, L);
  End;
  LogCsp('DEBUG : ' + IStr(SN) + ' SYMBOLE(S)');
End;

{ ------------------------------------------------- UPDATE }
{ Bibliotheque de programmes (PL) : un jeu de donnees de texte fait de
  "*DECK nom", puis des lignes "ident.seq|texte" ; en tete, une ligne
  "*MODSET nom" par modification deja appliquee. Directives lues dans I= :
  *DECK nom (nouveau deck : les lignes suivantes), *IDENT nom (debut d'une
  modification), *INSERT id.n / *I (insere apres la ligne id.n),
  *BEFORE id.n / *B (avant), *DELETE id.n[,id.m] / *D (supprime, les
  lignes suivantes remplacent), *COMPILE deck,deck / *C, */ commentaire.
  N= nouvelle PL ($NPL), C= fichier de compilation ($CPL : le texte des
  decks choisis, sans les identificateurs de sequence), F : tous les
  decks, L= listage ($OUT). }

Const
  UMax = 6000;

Var
  UId : Array[0..UMax - 1] Of String[8];
  USeq : Array[0..UMax - 1] Of LongInt;
  UDk : Array[0..UMax - 1] Of LongInt;
  UTx : PLines;
  UN : LongInt;
  UDkN : LongInt;
  UDkName : Array[0..199] Of String[8];
  UDkComp : Array[0..199] Of Boolean;
  UModN : LongInt;
  UModName : Array[0..99] Of String[8];

Procedure UInsert(P : LongInt; Id : String; Seq, Dk : LongInt; T : String);
Var K : LongInt;
Begin
  If UN >= UMax Then Exit;
  For K := UN DownTo P + 1 Do
  Begin
    UId[K] := UId[K - 1]; USeq[K] := USeq[K - 1]; UDk[K] := UDk[K - 1]; UTx^[K] := UTx^[K - 1];
  End;
  UId[P] := Id; USeq[P] := Seq; UDk[P] := Dk; UTx^[P] := T;
  Inc(UN);
End;

Procedure URemove(P : LongInt);
Var K : LongInt;
Begin
  For K := P To UN - 2 Do
  Begin
    UId[K] := UId[K + 1]; USeq[K] := USeq[K + 1]; UDk[K] := UDk[K + 1]; UTx^[K] := UTx^[K + 1];
  End;
  Dec(UN);
End;

Function ULine(S : String) : LongInt;
Var Id : String; Seq, K : LongInt;
Begin
  ULine := -1;
  S := TrimS(S);
  If Pos('.', S) = 0 Then Exit;
  Id := Copy(S, 1, Pos('.', S) - 1);
  Seq := SVal(Copy(S, Pos('.', S) + 1, 10), -1);
  For K := 0 To UN - 1 Do
    If (UId[K] = Id) And (USeq[K] = Seq) Then
    Begin
      ULine := K;
      Exit;
    End;
End;

Function UDeck(N : String) : LongInt;
Var K : LongInt;
Begin
  UDeck := -1;
  For K := 0 To UDkN - 1 Do
    If UDkName[K] = N Then
    Begin
      UDeck := K;
      Exit;
    End;
End;

Procedure DoUpdate;
Var P, I, Nw, C, L, R, K, J, Ins, Dk, Seq, Cnt, NIns, NDel : LongInt; S, T, Id, Cmd, Arg : String;
    Pn : String; Ok, Full : Boolean;
Begin
  If UTx = Nil Then UTx := NewLines(UMax);
  If UTx = Nil Then
  Begin
    StepAbort('UPDATE : MEMOIRE INSUFFISANTE');
    Exit;
  End;
  UN := 0; UDkN := 0; UModN := 0; NIns := 0; NDel := 0;
  Pn := PGet('P', '$PL');
  I := NeedDs(PGet('I', '$IN'));
  If I < 0 Then Exit;
  L := OutDs('L', '$OUT');
  Full := PHas('F');
  If Pn <> '0' Then
  Begin
    P := NeedDs(Pn);
    If P < 0 Then Exit;
    DsRewind(P);
    Dk := -1;
    Repeat
      R := DsReadRec(P);
      If R <> DS_OK Then Break;
      S := RecStr;
      If Copy(S, 1, 8) = '*MODSET ' Then
      Begin
        If UModN < 100 Then
        Begin
          UModName[UModN] := Copy(S, 9, 8);
          Inc(UModN);
        End;
      End
      Else If Copy(S, 1, 6) = '*DECK ' Then
      Begin
        If UDkN < 200 Then
        Begin
          UDkName[UDkN] := Copy(S, 7, 8);
          UDkComp[UDkN] := False;
          Dk := UDkN;
          Inc(UDkN);
        End;
      End
      Else If (Pos('|', S) > 0) And (Dk >= 0) Then
      Begin
        T := Copy(S, 1, Pos('|', S) - 1);
        If UN < UMax Then
        Begin
          UId[UN] := Copy(T, 1, Pos('.', T) - 1);
          USeq[UN] := SVal(Copy(T, Pos('.', T) + 1, 10), 0);
          UDk[UN] := Dk;
          UTx^[UN] := Copy(S, Pos('|', S) + 1, 96);
          Inc(UN);
        End;
      End;
    Until False;
    DsRewind(P);
  End;
  { directives }
  Ins := -1; Dk := -1; Id := ''; Seq := 0;
  If L >= 0 Then DsWriteLn(L, ' UPDATE - ' + IStr(UDkN) + ' DECK(S), ' + IStr(UN) + ' LIGNE(S) DANS LA PL');
  Repeat
    R := DsReadRec(I);
    If R <> DS_OK Then Break;
    S := RecStr;
    If Copy(S, 1, 2) = '*/' Then Continue;
    If (S <> '') And (S[1] = '*') And (Length(S) > 1) And (S[2] In ['A'..'Z', 'a'..'z']) Then
    Begin
      T := UpStr(TrimS(Copy(S, 2, 255)));
      Cmd := T; Arg := '';
      If Pos(' ', T) > 0 Then
      Begin
        Cmd := Copy(T, 1, Pos(' ', T) - 1);
        Arg := TrimS(Copy(T, Pos(' ', T) + 1, 255));
      End;
      If L >= 0 Then DsWriteLn(L, '   ' + S);
      If Cmd = 'DECK' Then
      Begin
        If (Arg = '') Or (UDeck(Arg) >= 0) Or (UDkN >= 200) Then
        Begin
          StepAbort('UPDATE : *DECK ' + Arg + ' INVALIDE OU DEJA PRESENT');
          Exit;
        End;
        UDkName[UDkN] := Copy(Arg, 1, 8);
        UDkComp[UDkN] := True;
        Dk := UDkN;
        Inc(UDkN);
        Id := UDkName[Dk]; Seq := 0;
        Ins := UN;
      End
      Else If Cmd = 'IDENT' Then
      Begin
        Ok := True;
        For K := 0 To UModN - 1 Do If UModName[K] = Arg Then Ok := False;
        If Not Ok Or (Arg = '') Then
        Begin
          StepAbort('UPDATE : *IDENT ' + Arg + ' DEJA APPLIQUE');
          Exit;
        End;
        If UModN < 100 Then
        Begin
          UModName[UModN] := Copy(Arg, 1, 8);
          Inc(UModN);
        End;
        Id := Copy(Arg, 1, 8); Seq := 0; Ins := -1;
      End
      Else If (Cmd = 'INSERT') Or (Cmd = 'I') Or (Cmd = 'BEFORE') Or (Cmd = 'B') Then
      Begin
        K := ULine(Arg);
        If K < 0 Then
        Begin
          StepAbort('UPDATE : LIGNE ' + Arg + ' INTROUVABLE');
          Exit;
        End;
        If Id = '' Then
        Begin
          StepAbort('UPDATE : *IDENT MANQUANT AVANT *' + Cmd);
          Exit;
        End;
        If (Cmd = 'INSERT') Or (Cmd = 'I') Then Ins := K + 1 Else Ins := K;
        Dk := UDk[K];
        UDkComp[Dk] := True;
      End
      Else If (Cmd = 'DELETE') Or (Cmd = 'D') Then
      Begin
        T := Arg; Arg := T;
        If Pos(',', T) > 0 Then
        Begin
          K := ULine(Copy(T, 1, Pos(',', T) - 1));
          J := ULine(Copy(T, Pos(',', T) + 1, 255));
        End
        Else
        Begin
          K := ULine(T);
          J := K;
        End;
        If (K < 0) Or (J < K) Then
        Begin
          StepAbort('UPDATE : *DELETE ' + Arg + ' : LIGNE(S) INTROUVABLE(S)');
          Exit;
        End;
        If Id = '' Then
        Begin
          StepAbort('UPDATE : *IDENT MANQUANT AVANT *DELETE');
          Exit;
        End;
        Dk := UDk[K];
        UDkComp[Dk] := True;
        For Cnt := K To J Do
        Begin
          URemove(K);
          Inc(NDel);
        End;
        Ins := K;
      End
      Else If (Cmd = 'COMPILE') Or (Cmd = 'C') Then
      Begin
        T := Arg;
        While T <> '' Do
        Begin
          If Pos(',', T) > 0 Then
          Begin
            Arg := Copy(T, 1, Pos(',', T) - 1);
            Delete(T, 1, Pos(',', T));
          End
          Else
          Begin
            Arg := T;
            T := '';
          End;
          K := UDeck(TrimS(Arg));
          If K < 0 Then
          Begin
            StepAbort('UPDATE : *COMPILE : DECK ' + Arg + ' INCONNU');
            Exit;
          End;
          UDkComp[K] := True;
        End;
      End
      Else
      Begin
        StepAbort('UPDATE : DIRECTIVE INCONNUE *' + Cmd);
        Exit;
      End;
    End
    Else
    Begin
      If (Ins < 0) Or (Dk < 0) Then
      Begin
        StepAbort('UPDATE : LIGNE DE TEXTE SANS *DECK, *INSERT OU *DELETE : ' + Copy(S, 1, 30));
        Exit;
      End;
      Inc(Seq);
      UInsert(Ins, Id, Seq, Dk, Copy(S, 1, 96));
      Inc(Ins);
      Inc(NIns);
    End;
  Until False;
  { nouvelle PL }
  T := PGet('N', '$NPL');
  If T <> '0' Then
  Begin
    Nw := NewDs(T);
    If Nw < 0 Then Exit;
    DsFreeBuf(Nw);
    For K := 0 To UModN - 1 Do DsWriteLn(Nw, '*MODSET ' + UModName[K]);
    For Dk := 0 To UDkN - 1 Do
    Begin
      DsWriteLn(Nw, '*DECK ' + UDkName[Dk]);
      For K := 0 To UN - 1 Do
        If UDk[K] = Dk Then DsWriteLn(Nw, UId[K] + '.' + IStr(USeq[K]) + '|' + UTx^[K]);
    End;
    DsWriteEOF(Nw);
    DsRewind(Nw);
  End;
  { fichier de compilation }
  C := OutDs('C', '$CPL');
  Cnt := 0;
  If C >= 0 Then
  Begin
    DsFreeBuf(C);
    For Dk := 0 To UDkN - 1 Do
      If Full Or UDkComp[Dk] Then
      Begin
        For K := 0 To UN - 1 Do
          If UDk[K] = Dk Then
          Begin
            DsWriteLn(C, UTx^[K]);
            Inc(Cnt);
          End;
        If L >= 0 Then DsWriteLn(L, '   DECK ' + UDkName[Dk] + ' ECRIT DANS ' + DS[C].Name);
      End;
    DsWriteEOF(C);
    DsRewind(C);
  End;
  If L >= 0 Then
    DsWriteLn(L, ' UPDATE - ' + IStr(NIns) + ' LIGNE(S) INSEREE(S), ' + IStr(NDel) + ' SUPPRIMEE(S), ' + IStr(Cnt) +
              ' LIGNE(S) A COMPILER');
  LogUser('UPDATE : ' + IStr(UDkN) + ' DECK(S), ' + IStr(NIns) + ' INSERTION(S), ' + IStr(NDel) + ' SUPPRESSION(S)');
End;

{ ------------------------------------------------- CAL et CFT }

Var
  SrcL : PLines;
  SrcN : LongInt;
  NeedData : Boolean;              { l'instruction attend $IN (station) }

Const
  SrcMax = 20000;

{ source d'une instruction CAL / CFT / UPDATE : en mode interactif, si I=
  est $IN et qu'il n'y a pas de fichier complet, la station le demande }
Function SrcReady(N : String) : Boolean;
Var I : LongInt;
Begin
  SrcReady := True;
  I := DsFind(N);
  If Interactive And (N = '$IN') And ((I < 0) Or Not DsFileReady(I)) Then
  Begin
    NeedData := True;
    SrcReady := False;
  End;
End;

Function LoadSrc(N : String) : Boolean;
Var I : LongInt;
Begin
  LoadSrc := False;
  If SrcL = Nil Then SrcL := NewLines(SrcMax);
  I := NeedDs(N);
  If I < 0 Then Exit;
  SrcN := DsReadFile(I, SrcL, SrcMax);
  LoadSrc := True;
End;

Procedure DoCal;
Var Ln, Bn, In_ : String; L, B, E, K : LongInt; T0 : LongInt;
Begin
  In_ := PGet('I', '$IN');
  If Not SrcReady(In_) Then Exit;
  If Not LoadSrc(In_) Then Exit;
  L := OutDs('L', '$OUT');
  If JobAborted Then Exit;
  Bn := PGet('B', '$BLD');
  T0 := NowMs;
  If L >= 0 Then
  Begin
    DsWriteLn(L, ' CAL - ASSEMBLEUR DU CRAY-1 (OS2-ZERO)          ' + DateStr + ' ' + TimeStr);
    DsWriteLn(L, 'LIGN MOT     PARCELS (OCTAL)  SOURCE');
  End;
  E := CalAssemble(SrcL, SrcN, L);
  If L >= 0 Then
  Begin
    DsWriteLn(L, '');
    DsWriteLn(L, ' ' + IStr(SrcN) + ' LIGNES, ' + IStr(CalSize) + ' PARCELS (' + IStr((CalSize + 3) Div 4) + ' MOTS), ' +
                 IStr(CalCount) + ' SYMBOLES, ' + IStr(E) + ' ERREUR(S)');
  End;
  CspSteps := CspSteps + SrcN * 2;
  If E > 0 Then
  Begin
    StepAbort('CAL : ' + IStr(E) + ' ERREUR(S) - ' + CalErrMsg);
    Exit;
  End;
  If Bn <> '0' Then
  Begin
    B := NewDs(Bn);
    If B < 0 Then Exit;
    CalWriteImage(B, True);
  End;
  K := NowMs - T0;
  LogUser('CAL : ' + CalIdent + ' ' + IStr(SrcN) + ' LIGNES, ' + IStr(CalSize) + ' PARCELS, BINAIRE DANS ' + Bn);
  If K < 0 Then ;
End;

Procedure DoCft;
Var Ln, Bn, In_, Cn : String; L, B, C, E, K, J, St : LongInt; Pl : PLines;
Begin
  In_ := PGet('I', '$IN');
  If Not SrcReady(In_) Then Exit;
  If Not LoadSrc(In_) Then Exit;
  L := OutDs('L', '$OUT');
  If JobAborted Then Exit;
  Bn := PGet('B', '$BLD');
  E := CftCompile(SrcL, SrcN, L);
  { listage : source numerote, erreurs et boucles vectorisees }
  If L >= 0 Then
  Begin
    DsWriteLn(L, ' CFT - FORTRAN DU CRAY-1 (SOUS-ENSEMBLE, OS2-ZERO)       ' + DateStr + ' ' + TimeStr);
    DsWriteLn(L, '');
    St := 0;
    For K := 0 To SrcN - 1 Do
    Begin
      DsWriteLn(L, PadL(IStr(K + 1), 6) + '  ' + SrcL^[K]);
      While (St < FStN) And (FStLine[St] <= K + 1) Do
      Begin
        If (FStLine[St] = K + 1) And (FNotes[St] = 1) Then
          DsWriteLn(L, '        *** BOUCLE DO VECTORISEE (VL = 64, REGISTRES V)');
        Inc(St);
      End;
      For J := 0 To FErrK - 1 Do
        If FErrLine[J] = K + 1 Then DsWriteLn(L, '        *** ERREUR : ' + FErrText[J]);
    End;
    DsWriteLn(L, '');
    DsWriteLn(L, ' PROGRAMME ' + FProgName + ' : ' + IStr(FStN) + ' INSTRUCTION(S), ' + IStr(FSymN) + ' SYMBOLE(S),');
    DsWriteLn(L, '   ' + IStr(FVecN) + ' BOUCLE(S) VECTORISEE(S), ' + IStr(E) + ' ERREUR(S)');
  End;
  CspSteps := CspSteps + SrcN * 4;
  If E > 0 Then
  Begin
    StepAbort('CFT : ' + IStr(E) + ' ERREUR(S) - ' + FErrMsg);
    Exit;
  End;
  { code CAL produit (C=) }
  Cn := PGet('C', '0');
  If PHas('C') And (PGet('C', '') = '') Then Cn := '$CAL';
  If Cn <> '0' Then
  Begin
    C := NewDs(Cn);
    If C < 0 Then Exit;
    DsFreeBuf(C);
    For K := 0 To FOutN - 1 Do DsWriteLn(C, FOut^[K]);
    DsWriteEOF(C);
    DsRewind(C);
  End;
  E := CalAssemble(FOut, FOutN, -1);
  If E > 0 Then
  Begin
    StepAbort('CFT : ERREUR INTERNE A L''ASSEMBLAGE - ' + CalErrMsg);
    Exit;
  End;
  If Bn <> '0' Then
  Begin
    B := NewDs(Bn);
    If B < 0 Then Exit;
    CftWriteImage(B);
  End;
  LogUser('CFT : ' + FProgName + ' ' + IStr(SrcN) + ' LIGNES, ' + IStr(FVecN) + ' BOUCLE(S) VECTORISEE(S), ' +
          IStr((CalSize + 3) Div 4) + ' MOTS, BINAIRE DANS ' + Bn);
End;

{ ------------------------------------------------- programmes }

Procedure StartProgram(I : LongInt; Name : String);
Var M : String;
Begin
  M := LoadImage(I);
  If M <> '' Then
  Begin
    StepAbort(Name + ' : ' + M);
    Exit;
  End;
  CpuProg := Name;
  CpuEnd := 0; CpuErr := ''; CpuWaitIn := False;
  CpuOn := True;
  CpuStart := CpuClk;
  CpuLimit := JobT - CpuClk;
  If CpuLimit < 1 Then CpuLimit := 1;
  StepClk := CpuClk;
  StepInstr := CpuInstr;
  DumpOk := True;
  JobIn := JobInDs; JobOut := JobOutDs;
  If CpuDial = 0 Then
    LogUser('DEBUT DE ' + Name + ' (' + IStr(ImgWords) + ' MOTS, JEU DE CRAYRUN/OS2PC -CCRAY1)')
  Else LogUser('DEBUT DE ' + Name + ' (' + IStr(ImgWords) + ' MOTS, ENTREE P=' + OctL(ImgEntry, 8) + ')');
  RunState := RS_CPU;
End;

Procedure ProgramDone;
Var Us : Int64;
Begin
  Us := (CpuClk - StepClk) Div 80;
  If OutLine <> '' Then OutFlush;
  If CpuEnd = 1 Then
    LogUser('FIN NORMALE DE ' + CpuProg + ' - ' + I64Str(CpuInstr - StepInstr) + ' INSTRUCTIONS, ' + I64Str(Us) + ' MICROSECONDES')
  Else
  Begin
    LogUser('*** ' + CpuErr);
    StepAbort('FIN ANORMALE DE ' + CpuProg + ' A P=' + OctL(PC, 8));
    JobAbt := 2;
  End;
  RunState := RS_EXEC;
End;

Procedure DoLdr;
Var Dn : String; I, A : LongInt;
Begin
  Dn := PGet('DN', '$BLD');
  I := NeedDs(Dn);
  If I < 0 Then Exit;
  If PHas('AB') Then
  Begin
    A := NewDs(PGet('AB', 'ABS'));
    If A < 0 Then Exit;
    If A <> I Then DsCopyAll(I, A);
    LogUser('LDR : IMAGE ABSOLUE ECRITE DANS ' + DS[A].Name);
  End;
  If PHas('NX') Then
  Begin
    LogUser('LDR : ' + Dn + ' CHARGE, PAS D''EXECUTION (NX)');
    Exit;
  End;
  StartProgram(I, Dn);
End;

{ ------------------------------------------------- aide }

Procedure HelpOut(S : String);
Begin
  TermLn(S);
End;

Procedure HelpGeneral;
Begin
  HelpOut(' COS - instructions de controle (VERBE,MOTCLE=valeur,... termine par . ou ))');
  HelpOut(' Job     : JOB,JN=nom,T=s,MFL=mots.  ACCOUNT,US=util,UPW=mot,NUPW=nouveau.');
  HelpOut('           EXIT.  MEMORY,FL=mots.  OPTION,LPP=n.  ECHO,ON=ALL/OFF=ALL.');
  HelpOut('           SWITCH,N=n,ON.  ROLLJOB.  NORERUN.  RERUN.  * commentaire');
  HelpOut(' Locaux  : ASSIGN,DN=.  RELEASE,DN=a:b.  REWIND,DN=.  SKIPR,DN=,NR=n.');
  HelpOut('           SKIPF,DN=,NF=n.  SKIPD,DN=.  COPYR,I=,O=,NR=n.  COPYF,I=,O=,NF=n.');
  HelpOut('           COPYD,I=,O=.  COPYU,I=,O=.  WRITEDS,DN=,NR=,RL=.  COMPARE,A=,B=.');
  HelpOut(' Permanents : ACCESS,DN=,PDN=,ID=,ED=,OWN=,R=,W=,M=,NA.  SAVE,DN=,PDN=,ID=,');
  HelpOut('           ED=,RT=,R=,W=,M=,PAM=,TEXT=.  DELETE,DN=.  ADJUST,DN=.  MODIFY,DN=.');
  HelpOut('           PERMIT,PDN=,ID=,USER=,AM=R/W/M/N,PAM=.  AUDIT,OWN=,LO=L.');
  HelpOut(' Frontal : FETCH,DN=,TEXT=''fichier''.  DISPOSE,DN=,DC=PR/ST/IN/SC,TEXT=.');
  HelpOut('           ACQUIRE,DN=,PDN=,TEXT=.  SUBMIT,DN=.');
  HelpOut(' Controle: IF(expr). ELSEIF(expr). ELSE. ENDIF. LOOP. EXITLOOP(expr).');
  HelpOut('           ENDLOOP. SET(J1=expr). CALL,DN=. RETURN. PROC. ... ENDPROC.');
  HelpOut('           (J0-J7, ABTCODE, FL ; .EQ. .NE. .LT. .LE. .GT. .GE. .AND. .OR.)');
  HelpOut(' Programmes : CAL,I=$IN,L=$OUT,B=$BLD.  CFT,I=$IN,L=$OUT,B=$BLD,C=.');
  HelpOut('           LDR,DN=$BLD,AB=,NX.  nom (jeu local = image absolue).  UPDATE,P=,');
  HelpOut('           I=,N=,C=,F.  DUMPJOB.  DUMP,FW=,LW=.  DEBUG,SYMS=a:b.');
  HelpOut(' Station : HELP [verbe]  STATUS  SUBMIT fichier  LOGFILE  EXEMPLES  CLS  BYE');
  HelpOut(' Un job : JOB puis ACCOUNT, puis les instructions ; /EOF termine les donnees.');
End;

Procedure HelpVerb(V : String);
Var S : String;
Begin
  S := '';
  If V = 'JOB' Then S := 'JOB,JN=nom(1-7),T=secondes,MFL=mots,P=priorite,US=util. : premiere carte du job'
  Else If V = 'ACCOUNT' Then S := 'ACCOUNT,AC=compte,US=util,UPW=mot,NUPW=nouveau. : suit JOB (valide l''utilisateur)'
  Else If V = 'ACCESS' Then S := 'ACCESS,DN=local,PDN=permanent,ID=,ED=,OWN=,R=,W=,M=,UQ,NA. : rend local un jeu permanent'
  Else If V = 'SAVE' Then S := 'SAVE,DN=local,PDN=,ID=,ED=,RT=jours,R=,W=,M=,PAM=N/R/W/M,TEXT=''texte''. : nouveau jeu permanent'
  Else If V = 'DELETE' Then S := 'DELETE,DN=local. : supprime le jeu permanent accede (permission M)'
  Else If V = 'ADJUST' Then S := 'ADJUST,DN=local. : recopie le jeu local dans son jeu permanent (permission W)'
  Else If V = 'MODIFY' Then S := 'MODIFY,DN=local,NPDN=,NID=,NED=,RT=,R=,W=,M=,PAM=,TEXT=. : attributs'
  Else If V = 'PERMIT' Then S := 'PERMIT,PDN=,ID=,ED=,USER=util,AM=R/W/M/N,PAM=. : acces des autres utilisateurs'
  Else If V = 'AUDIT' Then S := 'AUDIT,L=$OUT,OWN=,PDN=,ID=,LO=L. : catalogue des jeux permanents'
  Else If V = 'FETCH' Then S := 'FETCH,DN=local,TEXT=''fichier'',DF=CB/BB. : lit un fichier d''OS2-Zero (relatif a C:\COS)'
  Else If V = 'DISPOSE' Then S := 'DISPOSE,DN=,DC=PR(impression)/ST(fichier)/IN(job)/SC,TEXT=''fichier'',DEFER.'
  Else If V = 'ACQUIRE' Then S := 'ACQUIRE,DN=,PDN=,ID=,TEXT=''fichier''. : ACCESS, ou FETCH puis SAVE'
  Else If V = 'SUBMIT' Then S := 'SUBMIT,DN=local. : soumet le jeu comme un job (apres celui-ci)'
  Else If V = 'ASSIGN' Then S := 'ASSIGN,DN=local. : cree un jeu de donnees local'
  Else If V = 'RELEASE' Then S := 'RELEASE,DN=a:b:c. : libere des jeux locaux'
  Else If V = 'REWIND' Then S := 'REWIND,DN=a:b. : revient au debut'
  Else If (V = 'SKIPR') Or (V = 'SKIPF') Or (V = 'SKIPD') Then
    S := 'SKIPR,DN=,NR=n.  SKIPF,DN=,NF=n.  SKIPD,DN=. : saute des enregistrements, fichiers, tout'
  Else If (V = 'COPYR') Or (V = 'COPYF') Or (V = 'COPYD') Or (V = 'COPYU') Then
    S := 'COPYR,I=,O=,NR=n.  COPYF,I=,O=,NF=n.  COPYD,I=,O=.  COPYU,I=,O=. : copies'
  Else If V = 'WRITEDS' Then S := 'WRITEDS,DN=,NR=enregistrements,RL=mots. : jeu de donnees d''essai'
  Else If V = 'COMPARE' Then S := 'COMPARE,A=,B=,L=$OUT,ME=100. : compare deux jeux'
  Else If V = 'CAL' Then S := 'CAL,I=$IN,L=$OUT,B=$BLD. : assembleur (L=0 : sans listage)'
  Else If V = 'CFT' Then S := 'CFT,I=$IN,L=$OUT,B=$BLD,C=$CAL. : Fortran (boucles DO vectorisees)'
  Else If V = 'LDR' Then S := 'LDR,DN=$BLD,AB=jeu,NX. : charge et execute l''image absolue'
  Else If V = 'UPDATE' Then S := 'UPDATE,P=$PL(0:creation),I=$IN,N=$NPL,C=$CPL,L=$OUT,F. : bibliotheque de programmes'
  Else If (V = 'DUMPJOB') Or (V = 'DUMP') Or (V = 'DEBUG') Then
    S := 'DUMPJOB.  DUMP,I=$DUMP,O=$OUT,FW=,LW=.  DEBUG,I=$DUMP,SYMS=a:b,MAXDIM=n.'
  Else If (V = 'IF') Or (V = 'ELSEIF') Or (V = 'ELSE') Or (V = 'ENDIF') Then
    S := 'IF(J1.EQ.0)  ELSEIF(ABTCODE.NE.0)  ELSE  ENDIF'
  Else If (V = 'LOOP') Or (V = 'EXITLOOP') Or (V = 'ENDLOOP') Then S := 'LOOP  EXITLOOP(J1.GE.10)  ENDLOOP'
  Else If V = 'SET' Then S := 'SET(J1=J1+1) : registres du job J0 a J7'
  Else If (V = 'PROC') Or (V = 'ENDPROC') Then S := 'PROC. / NOM,POS1,CLE=defaut. / ...&POS1...&CLE... / ENDPROC.'
  Else If (V = 'CALL') Or (V = 'RETURN') Then S := 'CALL,DN=jeu. : execute les instructions du jeu ; RETURN y revient'
  Else If V = 'MEMORY' Then S := 'MEMORY,FL=mots. ou MEMORY,MAX. : champ du job (memoire du programme)'
  Else If V = 'EXIT' Then S := 'EXIT. : fin du job ; apres une erreur, COS reprend apres l''EXIT suivant';
  If S = '' Then HelpOut(' Pas d''aide pour ' + V + ' (HELP seul : la liste)') Else HelpOut(' ' + S);
End;

{ ------------------------------------------------- structure d'execution }

Function FrameEnd(F : LongInt) : LongInt;
Begin
  If FrKind[F] = 0 Then FrameEnd := CslN Else FrameEnd := FrEnd[F];
End;

Procedure PushFrame(St, En, Kind : LongInt);
Begin
  If FrN >= MaxFrames Then
  Begin
    StepAbort('TROP DE NIVEAUX DE CALL / PROCEDURES');
    Exit;
  End;
  FrStart[FrN] := St; FrEnd[FrN] := En; FrPC[FrN] := St; FrKind[FrN] := Kind;
  FrBlk[FrN] := BlkN; FrParN[FrN] := 0;
  Inc(FrN);
End;

Procedure PopFrame;
Begin
  If FrN <= 1 Then Exit;
  Dec(FrN);
  BlkN := FrBlk[FrN];
End;

{ substitution des parametres &NOM d'une procedure }
Function Subst(S : String) : String;
Var F, P, K, Q : LongInt; N, R : String; Found : Boolean;
Begin
  F := FrN - 1;
  If (F < 0) Or (FrParN[F] = 0) Or (Pos('&', S) = 0) Then
  Begin
    Subst := S;
    Exit;
  End;
  R := ''; P := 1;
  While P <= Length(S) Do
  Begin
    If S[P] = '&' Then
    Begin
      Q := P + 1; N := '';
      While (Q <= Length(S)) And (UpCase(S[Q]) In ['A'..'Z', '0'..'9', '$']) Do
      Begin
        N := N + UpCase(S[Q]);
        Inc(Q);
      End;
      Found := False;
      For K := 0 To FrParN[F] - 1 Do
        If (Not Found) And (FrParK[F, K] = N) Then
        Begin
          R := R + FrParV[F, K];
          Found := True;
        End;
      If Found Then
      Begin
        P := Q;
        Continue;
      End;
    End;
    R := R + S[P];
    Inc(P);
  End;
  Subst := R;
End;

Function BlkActive : Boolean;
Begin
  If BlkN <= FrBlk[FrN - 1] Then BlkActive := True Else BlkActive := BlkAct[BlkN - 1];
End;

Procedure PushBlk(Kind : LongInt; Outer, Act : Boolean);
Begin
  If BlkN >= MaxBlk Then
  Begin
    StepAbort('TROP DE BLOCS IF / LOOP IMBRIQUES');
    Exit;
  End;
  BlkKind[BlkN] := Kind; BlkOut[BlkN] := Outer; BlkAct[BlkN] := Act; BlkDone[BlkN] := Act;
  BlkStart[BlkN] := FrPC[FrN - 1]; BlkCount[BlkN] := 0;
  Inc(BlkN);
End;

{ instructions de structure : rend True si S en etait une }
Function DoBlock(Var Cur : LongInt) : Boolean;
Var Act, Ok : Boolean; V : Int64; K, L : LongInt;
Begin
  DoBlock := True;
  Act := BlkActive;
  If StVerb = 'IF' Then
  Begin
    If Act Then
    Begin
      V := Evaluate(StExpr, Ok);
      If Not Ok Then
      Begin
        StepAbort('IF : ' + EvErr);
        PushBlk(1, True, False);
        BlkDone[BlkN - 1] := True;
        Exit;
      End;
      PushBlk(1, True, V <> 0);
    End
    Else
    Begin
      PushBlk(1, False, False);
      BlkDone[BlkN - 1] := True;
    End;
  End
  Else If (StVerb = 'ELSEIF') Or (StVerb = 'ELSE') Then
  Begin
    If (BlkN <= FrBlk[FrN - 1]) Or (BlkKind[BlkN - 1] <> 1) Then
    Begin
      StepAbort(StVerb + ' SANS IF');
      Exit;
    End;
    K := BlkN - 1;
    If BlkOut[K] And Not BlkDone[K] Then
    Begin
      If StVerb = 'ELSE' Then V := 1
      Else
      Begin
        V := Evaluate(StExpr, Ok);
        If Not Ok Then
        Begin
          StepAbort('ELSEIF : ' + EvErr);
          V := 0;
        End;
      End;
      BlkAct[K] := V <> 0;
      BlkDone[K] := V <> 0;
    End
    Else BlkAct[K] := False;
  End
  Else If StVerb = 'ENDIF' Then
  Begin
    If (BlkN <= FrBlk[FrN - 1]) Or (BlkKind[BlkN - 1] <> 1) Then
    Begin
      StepAbort('ENDIF SANS IF');
      Exit;
    End;
    Dec(BlkN);
  End
  Else If StVerb = 'LOOP' Then PushBlk(2, Act, Act)
  Else If StVerb = 'EXITLOOP' Then
  Begin
    If Not Act Then Exit;
    L := -1;
    For K := BlkN - 1 DownTo FrBlk[FrN - 1] Do
      If (L < 0) And (BlkKind[K] = 2) Then L := K;
    If L < 0 Then
    Begin
      StepAbort('EXITLOOP HORS D''UNE BOUCLE LOOP');
      Exit;
    End;
    V := 1;
    If StExpr <> '' Then
    Begin
      V := Evaluate(StExpr, Ok);
      If Not Ok Then
      Begin
        StepAbort('EXITLOOP : ' + EvErr);
        V := 1;
      End;
    End;
    If V <> 0 Then
      For K := L To BlkN - 1 Do
      Begin
        BlkAct[K] := False;
        If K > L Then BlkOut[K] := False;
      End;
  End
  Else If StVerb = 'ENDLOOP' Then
  Begin
    If (BlkN <= FrBlk[FrN - 1]) Or (BlkKind[BlkN - 1] <> 2) Then
    Begin
      StepAbort('ENDLOOP SANS LOOP');
      Exit;
    End;
    K := BlkN - 1;
    If BlkAct[K] Then
    Begin
      Inc(BlkCount[K]);
      If BlkCount[K] > 10000 Then
      Begin
        Dec(BlkN);
        StepAbort('BOUCLE LOOP INTERROMPUE APRES 10000 TOURS');
        Exit;
      End;
      FrPC[FrN - 1] := BlkStart[K];
    End
    Else Dec(BlkN);
  End
  Else DoBlock := False;
  If Cur = 0 Then ;
End;

{ appel d'une procedure definie par PROC : parametres du prototype }
Procedure CallProc(P : LongInt);
Var AK : Array[1..MaxPar] Of String[15];
    AV : Array[1..MaxPar] Of String[60];
    AE : Array[1..MaxPar] Of Boolean;
    AN, K, J, Pos_, NPos : LongInt; F : LongInt; V : String; Found : Boolean;
Begin
  AN := StN;
  For K := 1 To AN Do
  Begin
    AK[K] := StKey[K]; AV[K] := Copy(StVal[K], 1, 60); AE[K] := StEq[K];
  End;
  If Not ParseStmt(Csl^[PrLine[P]]) Then
  Begin
    StepAbort('PROTOTYPE DE LA PROCEDURE ' + PrName[P] + ' INVALIDE');
    Exit;
  End;
  PushFrame(PrLine[P] + 1, PrEndL[P], 2);
  If JobAborted Then Exit;
  F := FrN - 1;
  Pos_ := 0;
  For K := 1 To StN Do
  Begin
    If K > 16 Then Break;
    V := '';
    If Not StEq[K] Then
    Begin
      { parametre de position : K-ieme argument sans = }
      Inc(Pos_);
      NPos := 0;
      For J := 1 To AN Do
        If Not AE[J] Then
        Begin
          Inc(NPos);
          If NPos = Pos_ Then V := AK[J];
        End;
    End
    Else
    Begin
      V := StVal[K];
      Found := False;
      For J := 1 To AN Do
        If AE[J] And (AK[J] = StKey[K]) And Not Found Then
        Begin
          V := AV[J];
          Found := True;
        End;
    End;
    FrParK[F, FrParN[F]] := StKey[K];
    FrParV[F, FrParN[F]] := V;
    Inc(FrParN[F]);
  End;
  LogCsp('PROCEDURE ' + PrName[P]);
End;

Procedure DoCall;
Var I, N, R : LongInt; S : String;
Begin
  I := NeedDs(PGet('DN', ''));
  If I < 0 Then Exit;
  DsRewind(I);
  N := CslTop;
  Repeat
    R := DsReadRec(I);
    If R <> DS_OK Then Break;
    If CslTop >= CslMax Then
    Begin
      StepAbort('CALL : TROP D''INSTRUCTIONS');
      Exit;
    End;
    S := RecStr;
    Csl^[CslTop] := Copy(S, 1, 200);
    Inc(CslTop);
  Until False;
  DsRewind(I);
  PushFrame(N, CslTop, 1);
  If Not JobAborted Then LogCsp('CALL : ' + IStr(CslTop - N) + ' INSTRUCTION(S) DE ' + DS[I].Name);
End;

{ apres une erreur (traitement par lots) : reprise apres l'EXIT suivant,
  dans le niveau courant ou les niveaux appelants }
Procedure SkipToExit;
Var F, K : LongInt; S : String;
Begin
  Repeat
    F := FrN - 1;
    For K := FrPC[F] To FrameEnd(F) - 1 Do
    Begin
      S := UpStr(TrimS(Csl^[K]));
      If (Copy(S, 1, 4) = 'EXIT') And ((Length(S) = 4) Or (S[5] In ['.', ',', '(', ' ', ')'])) Then
      Begin
        FrPC[F] := K + 1;
        BlkN := FrBlk[F];
        JobAborted := False;
        LogCsp('REPRISE APRES L''EXIT DE LA LIGNE ' + IStr(K - FrStart[F] + 1));
        Exit;
      End;
    End;
    If FrN <= 1 Then Break;
    PopFrame;
  Until False;
  JobAborted := False;
  JobEndReq := True;
  JobAbt := MaxL(JobAbt, 1);
  LogCsp('PAS D''EXIT : FIN ANORMALE DU JOB');
End;

{ ------------------------------------------------- JOB et ACCOUNT }

Procedure DoJob;
Var N : String; T : LongInt;
Begin
  N := PGet('JN', '');
  If (N = '') Or Not ValidDn(N) Then
  Begin
    StepAbort('JOB : JN= (NOM DU JOB, 1 A 7 CARACTERES) ATTENDU');
    JobEndReq := True;
    Exit;
  End;
  JobName := N;
  T := PNum('T', 8);
  If (T < 1) Or (T > 86400) Then T := 8;
  JobTSec := T;
  JobT := Int64(T) * 80000000;
  JobMaxFl := PNum('MFL', MemMax);
  If (JobMaxFl < 4096) Or (JobMaxFl > MemMax) Then JobMaxFl := MemMax;
  If FL > JobMaxFl Then FL := JobMaxFl;
  If PHas('US') Then JobUser := Copy(PGet('US', ''), 1, 15);
  LogCsp('JOB ' + JobName + ' : T=' + IStr(T) + ' S, MFL=' + IStr(JobMaxFl) + ' MOTS, P=' + IStr(PNum('P', 4)));
End;

Procedure DoAccount;
Var U, Pw, Np : String; K : LongInt;
Begin
  U := PGet('US', JobUser);
  If U = '' Then U := PGet('AC', '');
  If U = '' Then
  Begin
    StepAbort('ACCOUNT : US= (UTILISATEUR) ATTENDU');
    JobEndReq := True;
    Exit;
  End;
  Pw := PGet('UPW', ''); Np := PGet('NUPW', '');
  K := UsrFind(U);
  If K < 0 Then
  Begin
    If UsrN >= MaxUsers Then
    Begin
      StepAbort('ACCOUNT : TROP D''UTILISATEURS');
      JobEndReq := True;
      Exit;
    End;
    K := UsrN;
    Inc(UsrN);
    UsrName[K] := Copy(U, 1, 15); UsrPw[K] := Copy(Pw, 1, 15); UsrAc[K] := Copy(PGet('AC', U), 1, 15);
    UsersStore;
    LogCsp('ACCOUNT : NOUVEL UTILISATEUR ' + U + ' ENREGISTRE (C:\COS\PDS\USERS.TXT)');
  End
  Else If UsrPw[K] <> Pw Then
  Begin
    StepAbort('ACCOUNT : MOT DE PASSE (UPW=) INVALIDE POUR ' + U);
    JobEndReq := True;
    Exit;
  End;
  If Np <> '' Then
  Begin
    UsrPw[K] := Copy(Np, 1, 15);
    UsersStore;
    LogCsp('ACCOUNT : MOT DE PASSE DE ' + U + ' CHANGE');
  End;
  JobUser := U;
  JobAc := PGet('AC', UsrAc[K]);
  JobAcct := True;
  LogCsp('ACCOUNT : UTILISATEUR ' + U + ', COMPTE ' + JobAc);
End;

{ ------------------------------------------------- une instruction }

Var
  CurLine : LongInt;
  ReLine : LongInt;                { instruction reprise (donnees saisies) }
  ReSkip : Boolean;

Procedure ExecStmt(S : String);
Var V, U : String; I, K : LongInt; Ok, PrevAct : Boolean; X : Int64;
Begin
  S := TrimS(S);
  If S = '' Then Exit;
  { definition de procedure en cours : les lignes sont gardees telles
    quelles jusqu'a ENDPROC }
  If ProcDef >= 0 Then
  Begin
    U := UpStr(S);
    If (Copy(U, 1, 7) = 'ENDPROC') And ((Length(U) = 7) Or (U[8] In ['.', ',', ' ', ')'])) Then
    Begin
      If PrLine[ProcDef] < 0 Then
      Begin
        ProcDef := -1;
        StepAbort('PROC SANS LIGNE PROTOTYPE');
        Exit;
      End;
      PrEndL[ProcDef] := CurLine;
      LogCsp('PROCEDURE ' + PrName[ProcDef] + ' DEFINIE (' + IStr(CurLine - PrLine[ProcDef] - 1) + ' LIGNES)');
      Inc(PrN);
      ProcDef := -1;
    End
    Else If PrLine[ProcDef] < 0 Then
    Begin
      If Not ParseStmt(S) Then
      Begin
        ProcDef := -1;
        StepAbort('PROTOTYPE DE PROCEDURE INVALIDE : ' + StErr);
        Exit;
      End;
      PrLine[ProcDef] := CurLine;
      PrName[ProcDef] := Copy(StVerb, 1, 8);
    End;
    Exit;
  End;
  If S[1] = '*' Then
  Begin
    If BlkActive And Not JobNoEcho Then LogEchoStmt(S);
    Exit;
  End;
  If CurLine = ReLine Then
  Begin
    { instruction reprise apres la saisie de ses donnees : deja comptee }
    ReLine := -1;
    Dec(JobStmts);
    ReSkip := True;
  End;
  Inc(CspSteps);
  If Not ParseStmt(S) Then
  Begin
    If BlkActive Then
    Begin
      If Not JobNoEcho Then LogEchoStmt(S);
      StepAbort('ERREUR DE SYNTAXE : ' + StErr);
    End;
    Exit;
  End;
  V := StVerb;
  PrevAct := BlkActive;
  If DoBlock(CurLine) Then
  Begin
    If Not JobNoEcho And (PrevAct Or BlkActive) Then LogEchoStmt(S);
    Exit;
  End;
  If Not BlkActive Then Exit;
  Inc(JobStmts);
  If ReSkip Then ReSkip := False
  Else If Not JobNoEcho Then LogEchoStmt(S);
  If (JobStmts = 1) And (V <> 'JOB') Then
  Begin
    StepAbort('LA PREMIERE INSTRUCTION DOIT ETRE JOB');
    JobEndReq := True;
    Exit;
  End;
  If (JobStmts = 2) And (V <> 'ACCOUNT') Then
  Begin
    StepAbort('ACCOUNT DOIT SUIVRE JOB');
    JobEndReq := True;
    Exit;
  End;
  If V = 'JOB' Then
  Begin
    If JobStmts <> 1 Then StepAbort('JOB N''EST PERMIS QU''AU DEBUT') Else DoJob;
  End
  Else If V = 'ACCOUNT' Then
  Begin
    If JobAcct Then StepAbort('ACCOUNT DEJA DONNE') Else DoAccount;
  End
  Else If V = 'EXIT' Then JobEndReq := True
  Else If V = 'ACCESS' Then DoAccess(False)
  Else If V = 'SAVE' Then DoSave
  Else If V = 'DELETE' Then DoDelete
  Else If V = 'ADJUST' Then DoAdjust
  Else If V = 'MODIFY' Then DoModify
  Else If V = 'PERMIT' Then DoPermit
  Else If V = 'AUDIT' Then DoAudit
  Else If V = 'FETCH' Then DoFetch(False)
  Else If V = 'ACQUIRE' Then DoAcquire
  Else If V = 'DISPOSE' Then DoDispose(False)
  Else If V = 'SUBMIT' Then
  Begin
    I := NeedDs(PGet('DN', ''));
    If I >= 0 Then SubmitDs(I);
  End
  Else If V = 'ASSIGN' Then
  Begin
    U := PGet('DN', '');
    If DsFind(U) >= 0 Then StepAbort('ASSIGN : ' + U + ' EST DEJA LOCAL')
    Else
    Begin
      I := NewDs(U);
      If I >= 0 Then LogCsp('ASSIGN : ' + U + ' CREE');
    End;
  End
  Else If V = 'RELEASE' Then DoRelease
  Else If V = 'REWIND' Then
  Begin
    U := PGet('DN', '');
    K := 1;
    Repeat
      V := ListItem(U, K);
      If V = '' Then Break;
      I := NeedDs(V);
      If I >= 0 Then DsRewind(I);
      Inc(K);
    Until JobAborted;
  End
  Else If V = 'SKIPR' Then DoSkip(0)
  Else If V = 'SKIPF' Then DoSkip(1)
  Else If V = 'SKIPD' Then DoSkip(2)
  Else If V = 'COPYR' Then DoCopy(0)
  Else If V = 'COPYF' Then DoCopy(1)
  Else If (V = 'COPYD') Or (V = 'COPYU') Then DoCopy(2)
  Else If V = 'WRITEDS' Then DoWriteDs
  Else If V = 'COMPARE' Then DoCompare
  Else If V = 'DUMPJOB' Then DoDumpJob
  Else If V = 'DUMP' Then DoDump
  Else If V = 'DEBUG' Then DoDebug
  Else If V = 'UPDATE' Then
  Begin
    If SrcReady(PGet('I', '$IN')) Then DoUpdate;
  End
  Else If V = 'CAL' Then DoCal
  Else If V = 'CFT' Then DoCft
  Else If V = 'LDR' Then DoLdr
  Else If V = 'BUILD' Then LogCsp('BUILD : BIBLIOTHEQUES DE MODULES RELOGEABLES NON REPRODUITES (IGNORE)')
  Else If V = 'SEGLDR' Then StepAbort('SEGLDR : NON REPRODUIT (UTILISER LDR)')
  Else If V = 'SET' Then
  Begin
    K := Pos('=', StExpr);
    U := UpStr(TrimS(Copy(StExpr, 1, K - 1)));
    If (K = 0) Or (Length(U) <> 2) Or (U[1] <> 'J') Or Not (U[2] In ['0'..'7']) Then
      StepAbort('SET : SET(Jn=expression) ATTENDU')
    Else
    Begin
      X := Evaluate(Copy(StExpr, K + 1, 255), Ok);
      If Not Ok Then StepAbort('SET : ' + EvErr) Else JobJ[Ord(U[2]) - 48] := X;
    End;
  End
  Else If V = 'PROC' Then
  Begin
    If PrN >= MaxProcs Then StepAbort('TROP DE PROCEDURES')
    Else
    Begin
      ProcDef := PrN;
      PrName[PrN] := ''; PrLine[PrN] := -1; PrEndL[PrN] := -1;
    End;
  End
  Else If V = 'ENDPROC' Then
  Begin
    If FrKind[FrN - 1] = 2 Then PopFrame Else StepAbort('ENDPROC SANS PROC');
  End
  Else If V = 'CALL' Then DoCall
  Else If V = 'RETURN' Then
  Begin
    If FrN > 1 Then PopFrame Else StepAbort('RETURN HORS D''UN CALL OU D''UNE PROCEDURE');
  End
  Else If V = 'MEMORY' Then
  Begin
    If PHas('MAX') Then K := JobMaxFl Else K := PNum('FL', FL);
    If PHas('FL') Or PHas('MAX') Then
    Begin
      K := ((K + 511) Div 512) * 512;
      If (K < 512) Or (K > JobMaxFl) Then StepAbort('MEMORY : FL HORS LIMITES (512 A ' + IStr(JobMaxFl) + ' MOTS)')
      Else
      Begin
        FL := K;
        LogCsp('MEMORY : FL=' + IStr(FL) + ' MOTS (' + OctL(FL, 8) + ' OCTAL)');
      End;
    End
    Else LogCsp('MEMORY : FL=' + IStr(FL) + ' MOTS, MAXIMUM ' + IStr(JobMaxFl));
  End
  Else If V = 'OPTION' Then
  Begin
    If PHas('LPP') Then JobLpp := PNum('LPP', 60);
    LogCsp('OPTION : LPP=' + IStr(JobLpp));
  End
  Else If V = 'ECHO' Then
  Begin
    If PHas('OFF') Then JobNoEcho := True;
    If PHas('ON') Then JobNoEcho := False;
  End
  Else If V = 'SWITCH' Then
  Begin
    K := PNum('N', 1);
    If (K < 1) Or (K > 6) Then StepAbort('SWITCH : N= DE 1 A 6')
    Else
    Begin
      SwitchOn[K] := Not PHas('OFF');
      If SwitchOn[K] Then LogCsp('SWITCH ' + IStr(K) + ' ON') Else LogCsp('SWITCH ' + IStr(K) + ' OFF');
    End;
  End
  Else If V = 'ROLLJOB' Then LogCsp('ROLLJOB : IMAGE DU JOB ECRITE (SIMULE : UN SEUL JOB EN MEMOIRE)')
  Else If V = 'NORERUN' Then Begin JobRerun := False; LogCsp('NORERUN : LE JOB NE SERA PAS RELANCE'); End
  Else If V = 'RERUN' Then Begin JobRerun := True; LogCsp('RERUN : LE JOB POURRA ETRE RELANCE'); End
  Else
  Begin
    { procedure definie, puis jeu de donnees local executable }
    For K := PrN - 1 DownTo 0 Do
      If PrName[K] = V Then
      Begin
        CallProc(K);
        Exit;
      End;
    I := DsFind(V);
    If I >= 0 Then
    Begin
      StartProgram(I, V);
      Exit;
    End;
    StepAbort('VERBE INCONNU : ' + V + ' (NI INSTRUCTION, NI PROCEDURE, NI JEU LOCAL)');
  End;
End;

{ ------------------------------------------------- debut et fin du job }

Procedure ReleaseAll;
Var K : LongInt;
Begin
  For K := 0 To MaxDS - 1 Do
    If DS[K].Used And (DS[K].Name <> '#LIST') Then DsRelease(K);
End;

Procedure JobInit(Batch : Boolean);
Var K : LongInt;
Begin
  ReleaseAll;
  LogClear;
  CpuClk := 0; CspSteps := 0; CpuInstr := 0; SectMoved := 0;
  JobOn := True; JobAcct := False; JobAborted := False; JobEndReq := False;
  JobName := 'INTER'; JobUser := ''; JobAc := '';
  JobTSec := 8; JobT := Int64(8) * 80000000;
  FL := 65536; JobMaxFl := MemMax;
  For K := 0 To 7 Do JobJ[K] := 0;
  For K := 1 To 6 Do SwitchOn[K] := False;
  JobAbt := 0; JobStmts := 0; JobSteps := 0; JobNoEcho := False; JobLpp := 60; JobRerun := True;
  JobAccN := 0; JobSavN := 0; JobDefN := 0;
  JobStartT := TimeStr; JobDate := DateStr;
  JobInDs := DsCreate('$IN');
  JobOutDs := DsCreate('$OUT');
  JobPrtDs := DsCreate('#PRT');
  JobIn := JobInDs; JobOut := JobOutDs;
  CslN := 0; CslTop := CslJobMax;
  FrN := 1; FrStart[0] := 0; FrEnd[0] := 0; FrPC[0] := 0; FrKind[0] := 0; FrBlk[0] := 0; FrParN[0] := 0;
  BlkN := 0; PrN := 0; ProcDef := -1;
  ReLine := -1; ReSkip := False;
  DumpOk := False; ImgWords := 0; SymN := 0; CpuOn := False; CpuWaitIn := False;
  Interactive := Not Batch;
  OutEcho := Interactive;
  LogEcho := True;
End;

{ ajoute une ligne (ou la suite ^ d'une ligne) aux instructions du job }
Var
  CslCont : Boolean;

Procedure CslAdd(S : String);
Var T : String;
Begin
  T := TrimS(S);
  If CslCont And (CslN > 0) Then
  Begin
    Csl^[CslN - 1] := Copy(Csl^[CslN - 1] + T, 1, 200);
  End
  Else If CslN < CslJobMax Then
  Begin
    Csl^[CslN] := Copy(S, 1, 200);
    Inc(CslN);
  End;
  CslCont := False;
  T := TrimS(Csl^[CslN - 1]);
  If (T <> '') And (T[Length(T)] = '^') Then
  Begin
    Csl^[CslN - 1] := Copy(T, 1, Length(T) - 1);
    CslCont := True;
  End;
End;

{ job par lots : le fichier F ; le premier fichier de $IN est la suite
  des instructions, les suivants sont les donnees }
Function JobLoad(F : String) : Boolean;
Var R : LongInt; S : String;
Begin
  JobLoad := False;
  JobInit(True);
  JobFile := F;
  If Not DsLoadFile(JobInDs, F, False) Then
  Begin
    TermLn(' *** FICHIER INTROUVABLE : ' + F);
    JobOn := False;
    Exit;
  End;
  DsRewind(JobInDs);
  CslCont := False;
  Repeat
    R := DsReadRec(JobInDs);
    If R <> DS_OK Then Break;
    CslAdd(RecStr);
  Until False;
  S := '';
  If CslN > 0 Then S := UpStr(TrimS(Csl^[0]));
  While (CslN > 0) And (S <> '') And (S[1] = '*') Do
  Begin
    { commentaires avant JOB }
    Break;
  End;
  JobLoad := True;
End;

Procedure ListLn(S : String);
Var I : LongInt;
Begin
  I := DsFind('#LIST');
  If I >= 0 Then DsWriteRaw(I, S[1], Length(S));
End;

{ une ligne du journal dans le listage : au-dela de 79 colonnes, la suite
  va sur des lignes de continuation alignees sous le message (ecran de 80
  colonnes de la station) }
Procedure ListLog(S : String);
Var P : LongInt;
Begin
  If Length(S) <= 79 Then
  Begin
    ListLn(S);
    Exit;
  End;
  P := 79;
  While (P > 50) And (S[P] <> ' ') Do Dec(P);
  If P <= 50 Then P := 79;
  ListLn(Copy(S, 1, P));
  Delete(S, 1, P);
  While S <> '' Do
  Begin
    ListLn(PadR('', 26) + Copy(S, 1, 53));
    Delete(S, 1, 53);
  End;
End;

{ bilan comptable au journal (fin du job) }
Procedure JobAccounting;
Var Us : Int64;
Begin
  LogMsg('CSP', '------------------------------------------------');
  LogMsg('CSP', 'TEMPS UC (CPU)              ' + CpuStr + ' S');
  LogMsg('CSP', 'INSTRUCTIONS DU CRAY-1      ' + I64Str(CpuInstr));
  LogMsg('CSP', 'PERIODES D''HORLOGE (12,5 NS) ' + I64Str(CpuClk));
  LogMsg('CSP', 'INSTRUCTIONS DE CONTROLE    ' + IStr(JobStmts));
  LogMsg('CSP', 'CHAMP DU JOB (FL)           ' + IStr(FL) + ' MOTS');
  LogMsg('CSP', 'SECTEURS DEPLACES (E/S)     ' + IStr(SectMoved));
  LogMsg('CSP', 'JEUX PERMANENTS ACCEDES     ' + IStr(JobAccN) + ', SAUVES ' + IStr(JobSavN));
  Us := 0;
  If Us = 0 Then ;
End;

Procedure JobEnd;
Var K, L, I, N : LongInt; Save, F : String; Abn : Boolean;
Begin
  If CpuOn Then
  Begin
    CpuOn := False;
    If OutLine <> '' Then OutFlush;
  End;
  { dispositions differees }
  Save := '';
  For K := 0 To JobDefN - 1 Do
    If (JobDef[K] <> '') And ParseStmt(JobDef[K]) Then
    Begin
      If DsFind(PGet('DN', '')) >= 0 Then DoDispose(True);
    End;
  JobDefN := 0;
  Abn := JobAbt <> 0;
  If Not JobAcct Then Abn := True;
  If Abn Then LogCsp('FIN DU JOB ' + JobName + ' (ABTCODE=' + IStr(JobAbt) + ')')
  Else LogCsp('FIN NORMALE DU JOB ' + JobName);
  JobAccounting;
  { sortie du job : en-tete, $OUT, jeux imprimes, journal }
  L := DsCreate('#LIST');
  DsFreeBuf(L);
  ListLn('1 ****************************************************************************');
  ListLn('  COS 1.17 - CRAY-1 (OS2-ZERO)   JOB ' + PadR(JobName, 8) + ' US=' + PadR(JobUser, 9) +
         JobDate + ' ' + JobStartT);
  ListLn('  ****************************************************************************');
  N := 0;
  If JobOutDs >= 0 Then
  Begin
    DsRewind(JobOutDs);
    Repeat
      K := DsReadRec(JobOutDs);
      If K = DS_EOD Then Break;
      If K = DS_OK Then
      Begin
        ListLn(' ' + RecStr);
        Inc(N);
      End;
    Until False;
  End;
  If (JobPrtDs >= 0) And (DS[JobPrtDs].Len > 0) Then
  Begin
    DsRewind(JobPrtDs);
    Repeat
      K := DsReadRec(JobPrtDs);
      If K = DS_EOD Then Break;
      If K = DS_OK Then ListLn(' ' + RecStr);
    Until False;
  End;
  ListLn('');
  ListLn('  ------------------------- JOURNAL DU JOB (LOGFILE) -------------------------');
  For K := 0 To LogN - 1 Do ListLog(LogL[K]);
  ListLn('  ----------------------------------------------------------------------------');
  DsWriteEOF(L);
  DsRewind(L);
  { copie dans C:\COS\OUT }
  F := CosRoot + 'OUT' + PathSep + JobName + '.LST';
  If Not DsSaveText(L, F) Then F := '';
  DsRewind(L);
  If Interactive Then
  Begin
    TermLn(' ' + JobName + ' TERMINE' + Copy(' (FIN ANORMALE)', 1, 15 * Ord(Abn)) + ' - TEMPS UC ' + CpuStr + ' S, ' +
           IStr(JobStmts) + ' INSTRUCTIONS DE CONTROLE');
    If F <> '' Then TermLn(' SORTIE DU JOB : ' + F + '   (LOGFILE : JOURNAL DU JOB)');
    RunState := RS_IDLE;
  End
  Else
  Begin
    TermLn(' JOB ' + JobName + ' TERMINE' + Copy(' (FIN ANORMALE)', 1, 15 * Ord(Abn)) + ' - SORTIE : ' + F);
    PgDs := L; PgRows := 0; PgAfter := RS_IDLE;
    RunState := RS_PAGER;
  End;
  ReleaseAll;
  JobInDs := -1; JobOutDs := -1; JobPrtDs := -1;
  JobOn := False;
  Interactive := False;
  OutEcho := False;
  CpuWaitIn := False;
  PromptShown := False;
  I := 0;
  If I = 0 Then ;
End;

{ ------------------------------------------------- station }

Procedure ShowPrompt;
Var P : String;
Begin
  If PromptShown Then Exit;
  Case RunState Of
    RS_IDLE, RS_PROMPT :
      Begin
        If ProcDef >= 0 Then P := 'PROC> '
        Else If CslCont Then P := '   ^ '
        Else If JobOn And Not BlkActive Then P := 'COS (saut)> '
        Else P := 'COS> ';
      End;
    RS_DATA, RS_WAITIN : P := '$IN> ';
  Else
    Exit;
  End;
  If CurX <> 0 Then TermLn('');
  TermStr(P + LineBuf);
  PromptShown := True;
End;

Procedure ShowStatus;
Var K, NR, NF : LongInt; S : String;
Begin
  If Not JobOn Then
  Begin
    TermLn(' AUCUN JOB EN COURS.  JOBS EN FILE : ' + IStr(QN) + '.  JEUX PERMANENTS : ' + IStr(PdsN));
    Exit;
  End;
  TermLn(' JOB ' + JobName + '  US=' + JobUser + '  FL=' + IStr(FL) + ' MOTS  TEMPS UC ' + CpuStr + ' S  INSTRUCTIONS ' +
         IStr(JobStmts));
  S := '';
  For K := 0 To 7 Do S := S + ' J' + IStr(K) + '=' + I64Str(JobJ[K]);
  TermLn(S + '  ABTCODE=' + IStr(JobAbt));
  TermLn(' JEU      ENREG. FICH.   OCTETS    POS  PERMANENT');
  For K := 0 To MaxDS - 1 Do
    If DS[K].Used And (DS[K].Name[1] <> '#') Then
    Begin
      DsCount(K, NR, NF);
      S := ' ' + PadR(DS[K].Name, 8) + PadL(IStr(NR), 6) + PadL(IStr(NF), 6) + PadL(IStr(DS[K].Len), 9) +
           PadL(IStr(DS[K].Pos), 7);
      If DS[K].Perm >= 0 Then
      Begin
        NR := PdsByFile(DS[K].Perm);
        If NR >= 0 Then S := S + '  ' + Pds[NR].Pdn + ' ED=' + IStr(Pds[NR].Ed);
      End;
      TermLn(S);
    End;
  If PrN > 0 Then
  Begin
    S := ' PROCEDURES :';
    For K := 0 To PrN - 1 Do S := S + ' ' + PrName[K];
    TermLn(S);
  End;
End;

Procedure ShowExamples;
Begin
  TermLn(' Exemples dans ' + CosRoot + ' (SUBMIT nom.JOB) :');
  TermLn('   BONJOUR.JOB  programme Pascal compil'#130' par OS2PC -CCRAY1 (FETCH, ex'#130'cution)');
  TermLn('   CALDEMO.JOB  assembleur CAL : boucle, vecteurs, sortie par EX');
  TermLn('   VECTEUR.JOB  CFT : boucles DO vectoris'#130'es (VL = 64), temps UC');
  TermLn('   PDS.JOB      jeux permanents : SAVE, ACCESS, AUDIT, PERMIT, DELETE');
  TermLn('   PROC.JOB     PROC/ENDPROC, IF/ELSE/ENDIF, LOOP/EXITLOOP, SET J1');
  TermLn('   UPDATE.JOB   biblioth'#138'que de programmes : UPDATE, *IDENT, *INSERT, CFT');
  TermLn('   ERREUR.JOB   fin anormale, EXIT, DUMPJOB, DEBUG, DUMP');
  TermLn('   DONNEES.JOB  CFT : READ des donn'#130'es de $IN, moyenne et '#130'cart type');
  TermLn(' Job interactif : JOB,JN=ESSAI.  puis  ACCOUNT,US=CRAY.  puis les instructions.');
End;

Procedure ShowLog;
Var K : LongInt;
Begin
  If LogN = 0 Then
  Begin
    TermLn(' JOURNAL VIDE');
    Exit;
  End;
  { le journal passe par le paginateur : dans #LIST }
  K := DsCreate('#LIST');
  DsFreeBuf(K);
  For K := 0 To LogN - 1 Do ListLog(LogL[K]);
  K := DsFind('#LIST');
  DsRewind(K);
  PgDs := K; PgRows := 0; PgAfter := RunState;
  RunState := RS_PAGER;
End;

Function SubmitFile(F : String) : Boolean;
Begin
  SubmitFile := False;
  F := TrimS(F);
  If F = '' Then
  Begin
    TermLn(' SUBMIT fichier   (ex. SUBMIT BONJOUR.JOB)');
    Exit;
  End;
  If Pos('.', F) = 0 Then F := F + '.JOB';
  F := UserPath(F);
  If Not FileExistsH(F) Then
  Begin
    TermLn(' *** FICHIER INTROUVABLE : ' + F);
    Exit;
  End;
  If QN >= MaxQueue Then
  Begin
    TermLn(' *** FILE DES JOBS PLEINE');
    Exit;
  End;
  QFile[QN] := F;
  Inc(QN);
  If JobOn Then TermLn(' JOB EN FILE : ' + F + ' (IL PASSERA A LA FIN DU JOB EN COURS)')
  Else TermLn(' JOB SOUMIS : ' + F);
  SubmitFile := True;
End;

{ commande de la station ; rend True si la ligne en etait une }
Function StationCmd(S : String) : Boolean;
Var W, R : String; P : LongInt;
Begin
  StationCmd := True;
  S := TrimS(S);
  P := Pos(' ', S);
  If P > 0 Then
  Begin
    W := UpStr(Copy(S, 1, P - 1));
    R := TrimS(Copy(S, P + 1, 255));
  End
  Else
  Begin
    W := UpStr(S);
    R := '';
  End;
  If (W = 'HELP') Or (W = 'AIDE') Or (W = '?') Then
  Begin
    If R = '' Then HelpGeneral Else HelpVerb(UpStr(R));
  End
  Else If (W = 'STATUS') Or (W = 'ETAT') Then ShowStatus
  Else If (W = 'SUBMIT') And (R <> '') Then Dummy := Ord(SubmitFile(R))
  Else If W = 'LOGFILE' Then ShowLog
  Else If W = 'EXEMPLES' Then ShowExamples
  Else If W = 'CLS' Then TermClear
  Else If (W = 'BYE') Or (W = 'LOGOFF') Or (W = 'QUIT') Then
  Begin
    If JobOn Then
    Begin
      LogCsp('FIN DE SESSION A LA STATION (BYE)');
      JobEnd;
    End;
    TermLn(' FIN DE SESSION.');
    QuitReq := True;
  End
  Else StationCmd := False;
End;

Procedure InterruptJob;
Begin
  If RunState = RS_CPU Then CpuFault('INTERROMPU A LA STATION (CTRL+C)')
  Else If RunState = RS_WAITIN Then
  Begin
    CpuFault('INTERROMPU A LA STATION (CTRL+C)');
    CpuWaitIn := False;
    RunState := RS_CPU;
  End
  Else If RunState = RS_DATA Then
  Begin
    TermLn('');
    TermLn(' *** SAISIE ANNULEE');
    Inc(FrPC[FrN - 1]);
    ReLine := -1;
    RunState := RS_PROMPT;
    If Not Interactive Then RunState := RS_EXEC;
  End
  Else If (RunState = RS_EXEC) And JobOn Then
  Begin
    StepAbort('JOB INTERROMPU A LA STATION (CTRL+C)');
    JobEndReq := True;
  End;
  PromptShown := False;
End;

Procedure StationLine(S : String);
Var T : String;
Begin
  T := UpStr(TrimS(S));
  If (S <> '') And (HistN < 16) Then
  Begin
    Hist[HistN] := Copy(S, 1, 120);
    Inc(HistN);
  End
  Else If S <> '' Then
  Begin
    Move(Hist[1], Hist[0], SizeOf(Hist[0]) * 15);
    Hist[15] := Copy(S, 1, 120);
  End;
  HistP := HistN;
  Case RunState Of
    RS_IDLE :
      Begin
        If T = '' Then Exit;
        If StationCmd(S) Then Exit;
        If (Copy(T, 1, 3) = 'JOB') And ((Length(T) = 3) Or (T[4] In [',', '(', '.', ' '])) Then
        Begin
          JobInit(False);
          CslCont := False;
          CslAdd(S);
          RunState := RS_EXEC;
        End
        Else If T[1] = '*' Then
        Else TermLn(' PAS DE JOB EN COURS : TAPEZ JOB,JN=nom.  (HELP : AIDE, EXEMPLES)');
      End;
    RS_PROMPT :
      Begin
        If T = '' Then Exit;
        If Not CslCont And (ProcDef < 0) And StationCmd(S) Then Exit;
        CslAdd(S);
        If Not CslCont Then RunState := RS_EXEC;
      End;
    RS_DATA :
      Begin
        If T = '/EOF' Then
        Begin
          DsAppendEOF(JobInDs);
          RunState := RS_EXEC;
        End
        Else DsAppendLn(JobInDs, S);
      End;
    RS_WAITIN :
      Begin
        If T = '/EOF' Then DsAppendEOF(JobInDs) Else DsAppendLn(JobInDs, S);
        CpuWaitIn := False;
        RunState := RS_CPU;
      End;
  End;
End;

Const
  KUP = 16;                        { fleche haut (code interne) }
  KDOWN = 14;                      { fleche bas }
  KCTRLC = 3;

Procedure StationKey(C : LongInt);
Var K : LongInt;
Begin
  If RunState = RS_PAGER Then
  Begin
    If (C = Ord('q')) Or (C = Ord('Q')) Or (C = 27) Or (C = KCTRLC) Then
    Begin
      PgDs := -1;
      TermLn('');
    End
    Else
    Begin
      { efface l'invite de la pagination }
      TermPut(13);
      TermStr(PadR('', 60));
      TermPut(13);
    End;
    PgRows := 0;
    Exit;
  End;
  If C = KCTRLC Then
  Begin
    InterruptJob;
    Exit;
  End;
  If Not (RunState In [RS_IDLE, RS_PROMPT, RS_DATA, RS_WAITIN]) Then Exit;
  ShowPrompt;
  Case C Of
    13 :
      Begin
        TermLn('');
        PromptShown := False;
        StationLine(LineBuf);
        LineBuf := '';
      End;
    8 :
      If LineBuf <> '' Then
      Begin
        Delete(LineBuf, Length(LineBuf), 1);
        TermPut(8); TermPut(32); TermPut(8);
      End;
    27 :
      Begin
        For K := 1 To Length(LineBuf) Do
        Begin
          TermPut(8); TermPut(32); TermPut(8);
        End;
        LineBuf := '';
      End;
    KUP, KDOWN :
      Begin
        If C = KUP Then
        Begin
          If HistP > 0 Then Dec(HistP);
        End
        Else If HistP < HistN Then Inc(HistP);
        For K := 1 To Length(LineBuf) Do
        Begin
          TermPut(8); TermPut(32); TermPut(8);
        End;
        If HistP < HistN Then LineBuf := Hist[HistP] Else LineBuf := '';
        TermStr(LineBuf);
      End;
    9 :
      If Length(LineBuf) < 120 Then
      Begin
        LineBuf := LineBuf + ' ';
        TermPut(32);
      End;
  Else
    If (C >= 32) And (Length(LineBuf) < 120) Then
    Begin
      LineBuf := LineBuf + Chr(C);
      TermPut(C);
    End;
  End;
End;

{ le paginateur : une page de la sortie }
Procedure PagerStep;
Var R, N : LongInt; S : String;
Begin
  If PgDs < 0 Then
  Begin
    RunState := PgAfter;
    PromptShown := False;
    Exit;
  End;
  If PagerOn And (PgRows >= TRows - 2) Then Exit;
  N := 0;
  While (N < 200) And (Not PagerOn Or (PgRows < TRows - 2)) Do
  Begin
    R := DsReadRec(PgDs);
    If R = DS_EOD Then
    Begin
      PgDs := -1;
      RunState := PgAfter;
      PromptShown := False;
      Exit;
    End;
    If R = DS_OK Then
    Begin
      S := RecStr;
      If (S <> '') And (S[1] = '1') Then S[1] := ' ';
      TermLn(S);
      PgRows := PgRows + 1 + (Length(S) - 1) Div TCols;
    End;
    Inc(N);
  End;
  If PagerOn And (PgRows >= TRows - 2) Then
    TermStr('-- Suite : Entree ou espace, Q : fin de l''affichage --');
End;

{ fait avancer la station pendant Budget millisecondes au plus }
{ touches tapees (file KQ) : donnees a la station quand elle les attend ;
  pendant le travail d'un job, elles attendent (frappe anticipee) }
Procedure DrainKeys;
Var C : LongInt;
Begin
  While KeyCount > 0 Do
  Begin
    If RunState = RS_PAGER Then
    Begin
      If (PgDs >= 0) And (PgRows < TRows - 2) Then Exit;
    End
    Else If Not (RunState In [RS_IDLE, RS_PROMPT, RS_DATA, RS_WAITIN]) Then Exit
    Else If (RunState = RS_IDLE) And (QN > 0) Then Exit;
    C := KeyGet;
    StationKey(C);
  End;
End;

Procedure CosTick(Budget : LongInt);
Var T0, F, E, Guard : LongInt; S : String;
Begin
  T0 := NowMs;
  Guard := 0;
  DrainKeys;
  Repeat
    DrainKeys;
    Inc(Guard);
    Case RunState Of
      RS_IDLE :
        Begin
          If QN > 0 Then
          Begin
            S := QFile[0];
            Move(QFile[1], QFile[0], SizeOf(QFile[0]) * (MaxQueue - 1));
            Dec(QN);
            TermLn('');
            TermLn(' JOB ' + S + ' : TRAITEMENT PAR LOTS...');
            If JobLoad(S) Then RunState := RS_EXEC;
            PromptShown := False;
          End
          Else
          Begin
            ShowPrompt;
            Exit;
          End;
        End;
      RS_PROMPT, RS_DATA, RS_WAITIN :
        Begin
          ShowPrompt;
          Exit;
        End;
      RS_PAGER :
        Begin
          PagerStep;
          If RunState = RS_PAGER Then Exit;
        End;
      RS_CPU :
        Begin
          CpuRun(5000);
          If CpuWaitIn Then
          Begin
            If OutLine <> '' Then OutFlush;
            RunState := RS_WAITIN;
            PromptShown := False;
            Exit;
          End;
          If Not CpuOn Then
          Begin
            ProgramDone;
            If JobAborted Then
            Begin
              If Interactive Then JobAborted := False Else SkipToExit;
            End;
          End;
        End;
      RS_EXEC :
        Begin
          If JobEndReq Then
          Begin
            JobEnd;
            Continue;
          End;
          F := FrN - 1;
          E := FrameEnd(F);
          If FrPC[F] >= E Then
          Begin
            If F = 0 Then
            Begin
              If Interactive Then
              Begin
                RunState := RS_PROMPT;
                PromptShown := False;
              End
              Else JobEndReq := True;
            End
            Else PopFrame;
            Continue;
          End;
          CurLine := FrPC[F];
          Inc(FrPC[F]);
          S := Subst(Csl^[CurLine]);
          NeedData := False;
          ExecStmt(S);
          If NeedData Then
          Begin
            FrPC[F] := CurLine;
            ReLine := CurLine;
            RunState := RS_DATA;
            PromptShown := False;
            TermLn(' (donnees de $IN : tapez les lignes, /EOF pour terminer)');
            Exit;
          End;
          If JobAborted Then
          Begin
            If Interactive Then JobAborted := False Else SkipToExit;
          End;
          If (CpuClk + Int64(CspSteps) * 8000 > JobT) And JobOn And Not JobEndReq Then
          Begin
            StepAbort('LIMITE DE TEMPS DU JOB (T=' + IStr(JobTSec) + ' S) ATTEINTE');
            JobEndReq := True;
          End;
        End;
    Else
      Exit;
    End;
    E := NowMs - T0;
    If E < 0 Then E := Budget;
  Until (E >= Budget) Or (Guard > 100000);
End;

Procedure CosBanner;
Begin
  TermLn('');
  TermLn('     CCCCCC    OOOOOO    SSSSSS');
  TermLn('    CC        OO    OO  SS          COS 1.17 - Cray Operating System');
  TermLn('    CC        OO    OO   SSSSS      CRAY-1 : 80 MHz, 64 bits, vectoriel');
  TermLn('    CC        OO    OO       SS     M'#130'moire : ' + IStr(MemMax) + ' mots de 64 bits');
  TermLn('     CCCCCC    OOOOOO   SSSSSS      Simulation en Pascal pour OS2-Zero');
  TermLn('');
  TermLn(' Station COS pr'#136'te le ' + DateStr + ' ' + #133 + ' ' + TimeStr + '.');
  TermLn(' HELP : instructions    EXEMPLES : jobs d''exemple    SUBMIT fichier : par lots');
  TermLn(' JOB,JN=nom.  puis  ACCOUNT,US=nom.  : job interactif          BYE : fin');
End;

{ repertoires et donnees de COS }
Procedure CosInit;
Begin
  {$IFDEF OS2PM}
  CosRoot := 'C:\COS\'; PathSep := '\';
  {$ELSE}
  CosRoot := 'cosdir/'; PathSep := '/';
  {$ENDIF}
  HMkDir(Copy(CosRoot, 1, Length(CosRoot) - 1));
  HMkDir(CosRoot + 'PDS');
  HMkDir(CosRoot + 'OUT');
  FpInit;
  Mem := BigMem(MemMax * 8);
  FL := 65536;
  Csl := BigMem(SizeOf(TCsLine) * CslMax);
  PdsLoad;
  UsersLoad;
  PdsExpire;
  KQH := 0; KQT := 0;
  TermClear;
  RunState := RS_IDLE;
  PagerOn := True;
  QN := 0; QSeq := 0;
  LineBuf := ''; HistN := 0; HistP := 0;
  PromptShown := False;
  PgDs := -1;
  ProcDef := -1;
  FrN := 1; FrKind[0] := 0; FrBlk[0] := 0; BlkN := 0;
  JobInDs := -1; JobOutDs := -1; JobPrtDs := -1;
End;

{ ------------------------------------------------- essai sans fenetre }
{ /TEST "l1|l2|..." : les lignes sont tapees a la station quand elle
  attend ; l'ecran est ecrit sur COM1 (sous Linux : la sortie standard,
  et sans /TEST les lignes viennent de l'entree standard) }

Procedure TypeLine(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do StationKey(Ord(S[K]));
  StationKey(13);
End;

Function Waiting : Boolean;
Begin
  Waiting := (RunState In [RS_PROMPT, RS_DATA, RS_WAITIN]) Or ((RunState = RS_IDLE) And (QN = 0));
End;

Procedure TestRun(Lines : String; FromInput : Boolean);
Var S : String; P, N : LongInt; T0 : LongInt; Done : Boolean;
Begin
  TrOn := True;
  TestMode := True;
  CosInit;
  PagerOn := False;
  CosBanner;
  N := 0; Done := False;
  T0 := NowMs;
  Repeat
    CosTick(200);
    If QuitReq Then Break;
    If Waiting Then
    Begin
      If FromInput Then
      Begin
        {$IFNDEF OS2PM}
        If Eof(Input) Then Done := True
        Else
        Begin
          ReadLn(S);
          TypeLine(S);
        End;
        {$ELSE}
        Done := True;
        {$ENDIF}
      End
      Else If Lines = '' Then Done := True
      Else
      Begin
        P := Pos('|', Lines);
        If P = 0 Then P := Length(Lines) + 1;
        S := Copy(Lines, 1, P - 1);
        Delete(Lines, 1, P);
        TypeLine(S);
      End;
    End;
    Inc(N);
  Until Done Or (N > 2000000);
  If JobOn Then
  Begin
    LogCsp('FIN DE L''ESSAI (/TEST)');
    JobEnd;
    While RunState = RS_PAGER Do CosTick(200);
  End;
  TrFlush;
  If T0 = 0 Then ;
End;

{$IFDEF OS2PM}
{ ==================================================================== }
{ Frontal d'OS2-Zero : fenetre de Presentation Manager                  }
{ ==================================================================== }
{ La station COS dans une fenetre de PM (d'apres le terminal d'OS9.PAS) :
  l'ecran de 80 x 25 est dessine avec la police 8 x 16 du VGA dans une
  image de 640 x 400 recopiee par GpiDrawBits (seules les rangees
  changees). Menus a l'OS/2 : Fichier, Edition (presse-papiers), Job,
  Affichage, Aide. Une minuterie de 20 ms fait avancer COS (CosTick). }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DBLCLK = $0073; WM_BUTTON1UP = $0072;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_ICONWARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BREAK = $04; VK_BACKSPACE = $05; VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F4 = $23;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_INSERT = $1A; VK_SPACE = $14;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  CM_SUBMIT = 101; CM_QUIT = 104; CM_EX0 = 110;
  CM_EXIT = 121; CM_INTR = 122; CM_STATUS = 123; CM_LOG = 124; CM_EXLIST = 125; CM_HELPST = 126;
  CM_GREEN = 201; CM_WHITE = 202; CM_AMBER = 203; CM_CLS = 204;
  CM_HELP = 301; CM_ABOUT = 302;
  CM_COPY = 401; CM_PASTE = 402; CM_SELALL = 403;
  { cellules de 7 x 16 (les 7 colonnes de gauche de la police 8 x 16 du
    VGA) : 560 x 400 points, la fenetre tient dans l'ecran de 640 x 480 }
  CellW = 7; CellH = 16;
  FbW = TCols * CellW; FbH = TRows * CellH;
  ExN = 8;
  ExName : Array[0..ExN - 1] Of String[8] = ('BONJOUR', 'CALDEMO', 'VECTEUR', 'PDS', 'PROC', 'UPDATE', 'ERREUR',
                                             'DONNEES');
  ExText : Array[0..ExN - 1] Of String[48] = ('Pascal compil'#130' par OS2PC -CCRAY1',
                                              'Assembleur CAL', 'CFT : boucles vectoris'#130'es',
                                              'Jeux permanents', 'Proc'#130'dures et blocs',
                                              'Biblioth'#138'que UPDATE', 'Fin anormale et DUMP',
                                              'CFT : lecture de $IN');

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function VioSetCurType(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, InDlg, HMenu : LongInt;
  Fb : Array[0..FbW * FbH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..1023] Of Byte;
  Scheme : LongInt;                   { 0 vert, 1 blanc, 2 ambre (sur noir) }
  BlinkOn : Boolean;
  BlinkT, DrawnCx, DrawnCy : LongInt;
  CfgPath, LastDir : String;
  SelOn, SelDrag : Boolean;
  SelA, SelB : LongInt;
  PasteBuf : Array[0..32767] Of Byte;
  PasteN, PasteP : LongInt;
  ClipBuf : Array[0..4095] Of Byte;

Procedure PokeB(A, V : LongInt);
Var Q : ^Byte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function PeekB(A : LongInt) : LongInt;
Var Q : ^Byte;
Begin
  Q := Pointer(A);
  PeekB := Q^;
End;

Procedure PokeW(A, V : LongInt);
Begin
  PokeB(A, V And 255);
  PokeB(A + 1, (V Shr 8) And 255);
End;

Procedure PokeL(A, V : LongInt);
Begin
  PokeW(A, V And $FFFF);
  PokeW(A + 2, (V Shr 16) And $FFFF);
End;

Function PeekL(A : LongInt) : LongInt;
Begin
  PeekL := PeekB(A) Or (PeekB(A + 1) Shl 8) Or (PeekB(A + 2) Shl 16) Or (PeekB(A + 3) Shl 24);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  C := PeekB(A);
  While (C <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(C);
    Inc(A);
    C := PeekB(A);
  End;
  GetZ := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  PokeW(LongInt(@Inf), 14); PokeW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := PeekL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := PeekB(P + K);
End;

{ reglages : C:\COS\COS.CFG (une ligne : le jeu de couleurs) }
Procedure LoadCfg;
Var F : Text; S : String;
Begin
  If Not FileExistsH(CfgPath) Then Exit;
  Assign(F, CfgPath);
  Reset(F);
  If IOResult <> 0 Then Exit;
  S := '';
  If Not Eof(F) Then ReadLn(F, S);
  Close(F);
  If (S <> '') And (S[1] >= '0') And (S[1] <= '2') Then Scheme := Ord(S[1]) - 48;
End;

Procedure SaveCfg;
Var F : Text;
Begin
  Assign(F, CfgPath);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, Scheme);
  Close(F);
End;

{ couleurs de la station : texte (index 1) sur fond noir (index 0) }
Function FgRgb : LongInt;
Begin
  Case Scheme Of
    1 : FgRgb := $E0E0E0;
    2 : FgRgb := $FFB000;
  Else
    FgRgb := $30FF30;
  End;
End;

Procedure SetPal;
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16;
  PokeL(A, 0);
  PokeL(A + 4, FgRgb);
End;

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  PokeL(LongInt(@Bmi), 16);
  PokeL(LongInt(@Bmi) + 4, FbW);
  PokeL(LongInt(@Bmi) + 8, FbH);
  PokeW(LongInt(@Bmi) + 12, 1);
  PokeW(LongInt(@Bmi) + 14, 8);
  SetPal;
End;

Function InSel(X, Y : LongInt) : Boolean;
Var I, A, B : LongInt;
Begin
  InSel := False;
  If Not SelOn Then Exit;
  I := Y * TCols + X;
  If SelA <= SelB Then Begin A := SelA; B := SelB; End Else Begin A := SelB; B := SelA; End;
  InSel := (I >= A) And (I <= B);
End;

{ la cellule (X, Y) ; le curseur est un trait sous le caractere }
Procedure DrawCell(X, Y : LongInt; Inv, Cur : Boolean);
Var Ch, Py, Px, Bits, Base, C, R : LongInt;
Begin
  Ch := Scr[Y * TCols + X];
  For Py := 0 To CellH - 1 Do
  Begin
    If FontH > 0 Then Bits := Font[Ch * FontH + (Py * FontH) Div CellH] Else Bits := 0;
    If Cur And (Py >= CellH - 3) Then Bits := $FF;
    R := Y * CellH + Py;
    Base := (FbH - 1 - R) * FbW + X * CellW;
    For Px := 0 To CellW - 1 Do
    Begin
      C := Ord((Bits And ($80 Shr Px)) <> 0);
      If Inv Then C := C Xor 1;
      Fb[Base + Px] := C;
    End;
  End;
End;

Function RenderRows(Var R1, R2 : LongInt) : Boolean;
Var Y, X : LongInt; Cv : Boolean;
Begin
  R1 := TRows; R2 := -1;
  Cv := BlinkOn And (RunState In [RS_IDLE, RS_PROMPT, RS_DATA, RS_WAITIN, RS_PAGER]);
  If (DrawnCy >= 0) And (DrawnCy < TRows) Then RowDirty[DrawnCy] := True;
  If (CurY >= 0) And (CurY < TRows) Then RowDirty[CurY] := True;
  For Y := 0 To TRows - 1 Do
    If RowDirty[Y] Then
    Begin
      For X := 0 To TCols - 1 Do
        DrawCell(X, Y, InSel(X, Y), Cv And (X = CurX) And (Y = CurY));
      RowDirty[Y] := False;
      If Y < R1 Then R1 := Y;
      If Y > R2 Then R2 := Y;
    End;
  DrawnCx := CurX; DrawnCy := CurY;
  ScrDirty := False;
  RenderRows := R2 >= R1;
End;

Procedure BlitRows(Hps, R1, R2 : LongInt);
Var P : Array[0..7] Of LongInt; Y1, Y2 : LongInt;
Begin
  Y1 := R1 * CellH; Y2 := (R2 + 1) * CellH - 1;
  P[0] := 0; P[1] := FbH - 1 - Y2; P[2] := FbW; P[3] := FbH - Y1;
  P[4] := 0; P[5] := FbH - 1 - Y2; P[6] := FbW; P[7] := FbH - Y1;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Procedure ShowChanges;
Var R1, R2, Hps : LongInt;
Begin
  If Client = 0 Then Exit;
  If Not RenderRows(R1, R2) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitRows(Hps, R1, R2);
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var Hps, R1, R2 : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  TermDirtyAll;
  Dummy := Ord(RenderRows(R1, R2));
  BlitRows(Hps, 0, TRows - 1);
  Dummy := WinEndPaint(Hps);
End;

Procedure MarkMenus;
Begin
  If HMenu = 0 Then Exit;
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_GREEN, 1), Mk2(MIA_CHECKED, Ord(Scheme = 0) * MIA_CHECKED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_WHITE, 1), Mk2(MIA_CHECKED, Ord(Scheme = 1) * MIA_CHECKED));
  Dummy := WinSendMsg(HMenu, MM_SETITEMATTR, Mk2(CM_AMBER, 1), Mk2(MIA_CHECKED, Ord(Scheme = 2) * MIA_CHECKED));
End;

Procedure PlaceWindow;
Var Rc : Array[0..3] Of LongInt; Fw, Fh, Sw, Sh : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxL(0, (Sw - Fw) Div 2), MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW);
End;

{ --- choix d'un fichier (boite d'OS9.PAS : WinFileDlg ne rend que
  DID_CANCEL dans OS2-Zero) --- }

Const
  FbBoxW = 460; FbBoxH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH, FbDirL : LongInt;
  FbDone, FbOk, FbFilt : Boolean;
  FbDir, FbMask, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  FillChar(B, SizeOf(B), 0);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.JOB')
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbDirL <> 0 Then Dummy := WinSetWindowText(FbDirL, Z('Dossier : ' + Copy(FbDir, 1, 44)));
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := TrimS(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If Sz < 0 Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2('COS (Cray-1)'), 0,
                               MB_OK Or MB_ICONWARNING Or MB_MOVEABLE)
      Else
      Begin
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := FbBoxW; Rc[3] := FbBoxH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(P, LongInt(@Rc), CLR_PALEGRAY);
          Dummy := WinEndPaint(P);
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then Dummy := WinSetWindowText(FbName, Z(FbItem[I]));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If TrimS(CtlText(FbName)) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; FbDone := True;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
          End;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then FbDone := True
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function FileBox(Title : String; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  Path := TrimS(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := CosRoot;
  If PathSize(Copy(FbDir, 1, MaxL(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  FbMask := '*.*';
  FbFilt := True;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CosFDlg'), Z2(Title), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  Gray(WinCreateWindow(FbClient, WC_STATIC, Z('Nom du fichier :'), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                       10, FbBoxH - 26, FbBoxW - 20, 20, FbClient, HWND_TOP, 0, 0, 0));
  FbDirL := WinCreateWindow(FbClient, WC_STATIC, Z(''), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                            10, FbBoxH - 80, FbBoxW - 20, 20, FbClient, HWND_TOP, 0, 0, 0);
  Gray(FbDirL);
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbBoxH - 52, FbBoxW - 20, 22, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 76, FbBoxW - 20, FbBoxH - 162,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les jobs *.JOB'),
                            WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 46, FbBoxW - 20, 20, FbClient, HWND_TOP,
                            103, 0, 0);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Soumettre'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           10, 10, 110, 28, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           128, 10, 90, 28, FbClient, HWND_TOP, 2, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbBoxW; Rc[3] := FbBoxH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxL(0, (Sw - Fw) Div 2), MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  Dummy := WinEnableWindow(Frame, 0);
  Inc(InDlg);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(InDlg);
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0; FbDirL := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ------------------------------------------------- presse-papiers }

Procedure DirtyCells(I1, I2 : LongInt);
Var Y, T : LongInt;
Begin
  If I1 > I2 Then Begin T := I1; I1 := I2; I2 := T; End;
  If I1 < 0 Then I1 := 0;
  For Y := I1 Div TCols To I2 Div TCols Do
    If (Y >= 0) And (Y < TRows) Then RowDirty[Y] := True;
  ScrDirty := True;
End;

Procedure ClearSel;
Begin
  SelDrag := False;
  If Not SelOn Then Exit;
  SelOn := False;
  DirtyCells(SelA, SelB);
End;

{ cellule sous la souris (coordonnees de PM, origine en bas a gauche) }
Function MouseCell(Mp1 : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  X := Lo16(Mp1); Y := Hi16(Mp1);
  If X >= $8000 Then X := X - $10000;
  If Y >= $8000 Then Y := Y - $10000;
  Y := FbH - 1 - Y;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  X := X Div CellW; Y := Y Div CellH;
  If X >= TCols Then X := TCols - 1;
  If Y >= TRows Then Y := TRows - 1;
  MouseCell := Y * TCols + X;
End;

{ double clic : le mot sous la souris }
Procedure SelWord(I : LongInt);
Var A, B, Y0 : LongInt;
Begin
  ClearSel;
  If Scr[I] = 32 Then Exit;
  Y0 := I Div TCols;
  A := I; B := I;
  While ((A - 1) Div TCols = Y0) And (A > 0) And (Scr[A - 1] <> 32) Do Dec(A);
  While ((B + 1) Div TCols = Y0) And (B + 1 < TCols * TRows) And (Scr[B + 1] <> 32) Do Inc(B);
  SelA := A; SelB := B; SelOn := True;
  DirtyCells(A, B);
End;

Procedure SelectAll;
Begin
  SelA := 0; SelB := TCols * TRows - 1; SelOn := True;
  TermDirtyAll;
  ShowChanges;
End;

{ Copier : la selection, sinon tout l'ecran ; lignes sans leurs blancs de
  fin, separees par CR LF (texte CF_TEXT de PM) }
Procedure CopyScreen;
Var A, B, Y, X, X1, X2, Last, N, K : LongInt;
Begin
  If SelOn Then
  Begin
    If SelA <= SelB Then Begin A := SelA; B := SelB; End Else Begin A := SelB; B := SelA; End;
  End
  Else
  Begin
    A := 0; B := TCols * TRows - 1;
  End;
  N := 0;
  For Y := A Div TCols To B Div TCols Do
  Begin
    If Y = A Div TCols Then X1 := A Mod TCols Else X1 := 0;
    If Y = B Div TCols Then X2 := B Mod TCols Else X2 := TCols - 1;
    Last := X1 - 1;
    For X := X1 To X2 Do
      If Scr[Y * TCols + X] <> 32 Then Last := X;
    For X := X1 To Last Do
    Begin
      K := Scr[Y * TCols + X];
      If (K < 32) Or (K = 127) Then K := 32;
      ClipBuf[N] := K;
      Inc(N);
    End;
    If Y < B Div TCols Then
    Begin
      ClipBuf[N] := 13; ClipBuf[N + 1] := 10;
      Inc(N, 2);
    End;
  End;
  While (N >= 2) And (ClipBuf[N - 2] = 13) And (ClipBuf[N - 1] = 10) Do Dec(N, 2);
  ClipBuf[N] := 0;
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  Dummy := WinEmptyClipbrd(Hab);
  Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
  Dummy := WinCloseClipbrd(Hab);
End;

{ tape la suite du texte colle : une ligne a la fois, quand la file du
  clavier est vide et que la station attend une ligne (un job colle est
  donc lu comme s'il etait tape, instruction par instruction) }
Procedure PasteStep;
Var C, N : LongInt;
Begin
  If PasteP >= PasteN Then Exit;
  If (KeyCount > 0) Or Not Waiting Then Exit;
  N := 0;
  While (PasteP < PasteN) And (N < 250) Do
  Begin
    C := PasteBuf[PasteP];
    Inc(PasteP); Inc(N);
    KeyPut(C);
    If C = 13 Then Break;
  End;
  If PasteP >= PasteN Then
  Begin
    PasteN := 0; PasteP := 0;
  End;
End;

Procedure PasteClip;
Var A, C, Prev, K : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    If PasteP >= PasteN Then
    Begin
      PasteN := 0; PasteP := 0;
    End;
    Prev := 0; K := 0;
    While PasteN < 32767 Do
    Begin
      C := PeekB(A + K);
      Inc(K);
      If C = 0 Then Break;
      If C = 10 Then
      Begin
        If Prev <> 13 Then
        Begin
          PasteBuf[PasteN] := 13; Inc(PasteN);
        End;
      End
      Else If C = 13 Then
      Begin
        PasteBuf[PasteN] := 13; Inc(PasteN);
      End
      Else If C = 9 Then
      Begin
        PasteBuf[PasteN] := 32; Inc(PasteN);
      End
      Else If (C >= 32) And (C <> 127) Then
      Begin
        PasteBuf[PasteN] := C; Inc(PasteN);
      End;
      Prev := C;
    End;
  End;
  Dummy := WinCloseClipbrd(Hab);
  ClearSel;
  PasteStep;
  ShowChanges;
End;

{ ------------------------------------------------- commandes des menus }

{ un message de la station pendant que l'invite est affichee }
Procedure NoteBegin;
Begin
  If PromptShown Then
  Begin
    TermLn('');
    PromptShown := False;
  End
  Else If CurX <> 0 Then TermLn('');
End;

Function StationFree : Boolean;
Begin
  StationFree := RunState In [RS_IDLE, RS_PROMPT, RS_DATA, RS_WAITIN];
End;

Procedure TypeCmd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do KeyPut(Ord(S[K]));
  KeyPut(13);
End;

Procedure DoSubmit;
Var P : String;
Begin
  P := '';
  If Not FileBox('Soumettre un job COS', P) Then Exit;
  NoteBegin;
  Dummy := Ord(SubmitFile(P));
End;

Procedure DoHelp;
Var N : LongInt;
  Procedure Add(S : String);
  Var K : LongInt;
  Begin
    For K := 1 To Length(S) Do
      If N < 1020 Then
      Begin
        TxtBuf[N] := Ord(S[K]);
        Inc(N);
      End;
    TxtBuf[N] := 0;
  End;
Begin
  N := 0;
  Add('Un job COS commence par JOB,JN=nom. puis ACCOUNT,US=nom. ; chaque instruction de contr'#147'le ');
  Add('est VERBE,MOTCLE=valeur,... termin'#130'e par un point. EXIT. termine le job.' + Chr(10));
  Add('Station : HELP [verbe], STATUS, SUBMIT fichier, LOGFILE, EXEMPLES, CLS, BYE.' + Chr(10));
  Add('Programmes : CAL (assembleur), CFT (Fortran), LDR, UPDATE ; jeux permanents : SAVE, ');
  Add('ACCESS, AUDIT, PERMIT, DELETE ; frontal : FETCH, DISPOSE, SUBMIT.' + Chr(10));
  Add('Donn'#130'es de $IN : tapez les lignes, /EOF pour terminer.' + Chr(10));
  Add('Jeux permanents et sorties : C:\COS\PDS et C:\COS\OUT.' + Chr(10));
  Add('Ctrl+C interrompt le programme du job.');
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@TxtBuf), Z2('COS (Cray-1)'), 0,
                         MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure Command(C : LongInt);
Begin
  If (C >= CM_EX0) And (C < CM_EX0 + ExN) Then
  Begin
    NoteBegin;
    Dummy := Ord(SubmitFile(ExName[C - CM_EX0] + '.JOB'));
    Exit;
  End;
  Case C Of
    CM_SUBMIT : DoSubmit;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_EXIT :
      If JobOn And (RunState = RS_PROMPT) And (LineBuf = '') Then TypeCmd('EXIT.')
      Else If Not JobOn Then Dummy := Ask('Aucun job interactif en cours.', 'COS (Cray-1)', MB_OK Or MB_INFORMATION)
      Else Dummy := Ask('Le job travaille : attendez l''invite COS> (ou Ctrl+C).', 'COS (Cray-1)',
                        MB_OK Or MB_INFORMATION);
    CM_INTR : StationKey(KCTRLC);
    CM_STATUS :
      If StationFree Then
      Begin
        NoteBegin;
        ShowStatus;
      End;
    CM_LOG :
      If StationFree Then
      Begin
        NoteBegin;
        ShowLog;
      End;
    CM_EXLIST :
      If StationFree Then
      Begin
        NoteBegin;
        ShowExamples;
      End;
    CM_HELPST :
      If StationFree Then
      Begin
        NoteBegin;
        HelpGeneral;
      End;
    CM_GREEN, CM_WHITE, CM_AMBER :
      Begin
        Scheme := C - CM_GREEN;
        SetPal;
        MarkMenus;
        SaveCfg;
        Dummy := WinInvalidateRect(Client, 0, 0);
      End;
    CM_CLS :
      Begin
        TermClear;
        PromptShown := False;
      End;
    CM_COPY : CopyScreen;
    CM_PASTE : PasteClip;
    CM_SELALL : SelectAll;
    CM_HELP : DoHelp;
    CM_ABOUT :
      Dummy := Ask('COS (Cray-1) pour OS2-Zero' + Chr(10) +
                   'Station du Cray Operating System 1.x : instructions de contr'#147'le, jeux de donn'#130'es ' +
                   'locaux et permanents, CAL, CFT, LDR et UPDATE, sur un '#130'mulateur du CPU du Cray-1.' + Chr(10) +
                   'D''apr'#138's CAL.PAS et CRAYRUN.PAS (DEV-COOLS).' + Chr(10) +
                   'Programme '#130'crit en Pascal et compil'#130' par OS2PC.', 'A propos de COS (Cray-1)',
                   MB_OK Or MB_INFORMATION);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F4) Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0)
    Else KeyChar := False;
    Exit;
  End;
  { Ctrl+Inser : Copier ; Maj+Inser : Coller (Ctrl+C reste l'interruption) }
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_INSERT) And ((Fl And (KC_CTRL Or KC_SHIFT)) <> 0) Then
  Begin
    If (Fl And KC_CTRL) <> 0 Then CopyScreen Else PasteClip;
    Exit;
  End;
  If (PasteP < PasteN) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
  Begin
    PasteN := 0; PasteP := 0;
    Exit;
  End;
  If SelOn Then
  Begin
    ClearSel;
    ShowChanges;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_BREAK : Begin StationKey(KCTRLC); Exit; End;
      VK_BACKSPACE : Begin KeyPut(8); Exit; End;
      VK_TAB : Begin KeyPut(9); Exit; End;
      VK_ENTER, VK_NEWLINE : Begin KeyPut(13); Exit; End;
      VK_ESC : Begin KeyPut(27); Exit; End;
      VK_UP : Begin KeyPut(KUP); Exit; End;
      VK_DOWN : Begin KeyPut(KDOWN); Exit; End;
      VK_LEFT, VK_DELETE : Begin KeyPut(8); Exit; End;
      VK_PAGEDOWN : Begin KeyPut(32); Exit; End;
    End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = Ord('c')) Or (Ch = Ord('C')) Or (Ch = 3) Then StationKey(KCTRLC)
    Else KeyChar := False;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And (Ch > 0) Then
  Begin
    KeyPut(Ch);
    Exit;
  End;
  KeyChar := False;
End;

Procedure TimerTick;
Begin
  If InDlg > 0 Then Exit;
  CosTick(15);
  PasteStep;
  If NowMs - BlinkT >= 400 Then
  Begin
    BlinkT := NowMs;
    BlinkOn := Not BlinkOn;
    RowDirty[CurY] := True;
    ScrDirty := True;
  End;
  If BellReq Then
  Begin
    BellReq := False;
    Dummy := DosBeep(880, 40);
  End;
  If ScrDirty Then ShowChanges;
  If QuitReq Then
  Begin
    QuitReq := False;
    Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
  End;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 1;
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If InDlg = 0 Then
        Begin
          If Msg0 = WM_BUTTON1DBLCLK Then SelWord(MouseCell(Mp1))
          Else
          Begin
            ClearSel;
            SelA := MouseCell(Mp1); SelB := SelA;
            SelDrag := True;
            Dummy := WinSetCapture(HWND_DESKTOP, H);
          End;
          ShowChanges;
        End;
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If SelDrag Then
        Begin
          SelDrag := False;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
        End;
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If SelDrag Then
          If MouseCell(Mp1) <> SelB Then
          Begin
            If Not SelOn Then DirtyCells(SelA, SelA);
            DirtyCells(SelB, MouseCell(Mp1));
            SelB := MouseCell(Mp1);
            SelOn := True;
            ShowChanges;
          End;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  PokeW(LongInt(@MenuT) + H, MenuLen - H);
  PokeW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure PmMain(Arg : String);
Var Flg, H0, H1, H2, H3, H4, H5, H6, K : LongInt;
Begin
  InDlg := 0; Client := 0; Frame := 0; HMenu := 0; BlinkOn := True; BlinkT := 0; LastDir := '';
  SelOn := False; SelDrag := False; PasteN := 0; PasteP := 0; DrawnCx := -1; DrawnCy := -1;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('COSTERM'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CosFDlg'), LongInt(@FbProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('COSTERM'), Z2('COS (Cray-1)'), 0, 0, 0,
                              LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SUBMIT, '~Soumettre un job...');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 105, 'Soumettre un ~exemple');
  H6 := MenuOpen;
  For K := 0 To ExN - 1 Do
    MItem(MIS_TEXT, 0, CM_EX0 + K, ExName[K] + '.JOB - ' + ExText[K]);
  MenuClose(H6, ExN);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter' + Chr(9) + 'Alt+F4');
  MenuClose(H1, 4);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 150, #144'~dition');
  H4 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COPY, '~Copier' + Chr(9) + 'Ctrl+Inser');
  MItem(MIS_TEXT, 0, CM_PASTE, 'C~oller' + Chr(9) + 'Maj+Inser');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SELALL, '~Tout s'#130'lectionner');
  MenuClose(H4, 4);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 170, '~Job');
  H5 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_STATUS, #144'~tat du job (STATUS)');
  MItem(MIS_TEXT, 0, CM_LOG, '~Journal du job (LOGFILE)');
  MItem(MIS_TEXT, 0, CM_EXLIST, '~Liste des exemples');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EXIT, '~Fin du job (EXIT.)');
  MItem(MIS_TEXT, 0, CM_INTR, '~Interrompre le programme' + Chr(9) + 'Ctrl+C');
  MenuClose(H5, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Affichage');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_GREEN, 'Texte ~vert');
  MItem(MIS_TEXT, 0, CM_WHITE, 'Texte ~blanc');
  MItem(MIS_TEXT, 0, CM_AMBER, 'Texte ~ambre');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_CLS, '~Effacer l'''#130'cran');
  MenuClose(H2, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELPST, '~Instructions de contr'#147'le (HELP)');
  MItem(MIS_TEXT, 0, CM_HELP, '~Utilisation de la station');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de COS (Cray-1)');
  MenuClose(H3, 4);
  MenuClose(H0, 5);
  HMenu := WinCreateMenu(Frame, LongInt(@MenuT));
  MarkMenus;
  InitBmi;
  PlaceWindow;
  CosInit;
  CosBanner;
  If Arg <> '' Then Dummy := Ord(SubmitFile(Arg));
  Dummy := WinStartTimer(Hab, Client, 1, 20);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If JobOn Then
  Begin
    LogCsp('FIN DE SESSION (FENETRE FERMEE)');
    JobEnd;
  End;
  Dummy := WinDestroyWindow(Frame);
End;

{ ==================================================================== }
{ Plein ecran : session texte de 80 x 25 (VIOCALLS et KBDCALLS)         }
{ ==================================================================== }

Procedure FsMain(Arg : String);
Var Ki : Array[0..15] Of Byte; Cells : Array[0..159] Of Byte; Y, X, Attr, Ch, Sc, OldX, OldY : LongInt;
    Got : Boolean; VSt : Array[0..3] Of Word;
Begin
  CosInit;
  CosBanner;
  If Arg <> '' Then Dummy := Ord(SubmitFile(Arg));
  Case Scheme Of
    1 : Attr := $07;
    2 : Attr := $06;
  Else
    Attr := $0A;
  End;
  VSt[0] := 14; VSt[1] := 15; VSt[2] := 1; VSt[3] := 0;
  Dummy := VioSetCurType(LongInt(@VSt), 0);
  OldX := -1; OldY := -1;
  TermDirtyAll;
  While Not QuitReq Do
  Begin
    Got := False;
    Repeat
      FillChar(Ki, SizeOf(Ki), 0);
      Dummy := KbdCharIn(LongInt(@Ki), 1, 0);
      If (Ki[2] And $40) <> 0 Then
      Begin
        Got := True;
        Ch := Ki[0]; Sc := Ki[1];
        If (Ch = 0) Or (Ch = $E0) Then
        Begin
          Case Sc Of
            $6B : QuitReq := True;            { Alt+F4 }
            $48 : KeyPut(KUP);
            $50 : KeyPut(KDOWN);
            $4B, $53 : KeyPut(8);
            $51 : KeyPut(32);                 { Pg suiv : page suivante }
          End;
        End
        Else If Ch = 3 Then StationKey(KCTRLC)
        Else If Ch = $7F Then KeyPut(8)
        Else KeyPut(Ch);
      End;
    Until (Ki[2] And $40) = 0;
    CosTick(20);
    If BellReq Then
    Begin
      BellReq := False;
      Dummy := DosBeep(880, 40);
    End;
    If ScrDirty Then
    Begin
      For Y := 0 To TRows - 1 Do
        If RowDirty[Y] Then
        Begin
          For X := 0 To TCols - 1 Do
          Begin
            Cells[X * 2] := Scr[Y * TCols + X];
            Cells[X * 2 + 1] := Attr;
          End;
          Dummy := VioWrtCellStr(LongInt(@Cells), TCols * 2, Y, 0, 0);
          RowDirty[Y] := False;
        End;
      ScrDirty := False;
    End;
    If (CurX <> OldX) Or (CurY <> OldY) Then
    Begin
      Dummy := VioSetCurPos(CurY, CurX, 0);
      OldX := CurX; OldY := CurY;
    End;
    If Not Got And Waiting Then Dummy := DosSleep(15);
  End;
  If JobOn Then
  Begin
    LogCsp('FIN DE SESSION (ALT+F4)');
    JobEnd;
  End;
End;

Procedure HelpDos(S : String);
Var N : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  N := 0;
  Dummy := DosWrite(1, Z(S), Length(S), LongInt(@N));
End;
{$ENDIF}

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  K : LongInt;
  S, U, StartArg, TstLines : String;
  FsMode, TstMode, Help1 : Boolean;

Procedure UsageLine(S : String);
Begin
  {$IFDEF OS2PM}
  HelpDos(S);
  {$ELSE}
  WriteLn(S);
  {$ENDIF}
End;

BEGIN
  FsMode := False; TstMode := False; Help1 := False; StartArg := ''; TstLines := '';
  {$IFDEF OS2PM}
  Scheme := 0;
  CfgPath := 'C:\COS\COS.CFG';
  LoadCfg;
  {$ENDIF}
  K := 1;
  While K <= ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If TstMode Then
    Begin
      If TstLines <> '' Then TstLines := TstLines + '|';
      TstLines := TstLines + S;
    End
    Else If (U = '/PLEIN') Or (U = '/FS') Then FsMode := True
    Else If U = '/TEST' Then TstMode := True
    {$IFDEF OS2PM}
    Else If U = '/VERT' Then Scheme := 0
    Else If U = '/BLANC' Then Scheme := 1
    Else If U = '/AMBRE' Then Scheme := 2
    {$ENDIF}
    Else If (U = '/?') Or (U = '-?') Or (U = '/H') Then Help1 := True
    Else If (U <> '') And (U[1] <> '/') Then StartArg := S;
    Inc(K);
  End;
  If Help1 Then
  Begin
    UsageLine('COS - station du COS (Cray Operating System) du Cray-1, '#130'crite en Pascal');
    UsageLine('');
    UsageLine('COS [fichier.JOB] [/PLEIN] [/VERT | /BLANC | /AMBRE]');
    UsageLine('COS /TEST "ligne|ligne|..." ["ligne"...]');
    UsageLine('');
    UsageLine('  fichier.JOB  job soumis au d'#130'marrage (traitement par lots)');
    UsageLine('  /PLEIN       plein '#130'cran (texte 80 x 25) ; sinon fen'#136'tre de PM');
    UsageLine('  /VERT /BLANC /AMBRE  couleur du texte');
    UsageLine('  /TEST        tape les lignes '#133' la station, sortie sur COM1');
    UsageLine('');
    UsageLine('Un job : JOB,JN=nom.  ACCOUNT,US=nom.  instructions...  EXIT.');
    UsageLine('Station : HELP, STATUS, SUBMIT fichier, LOGFILE, EXEMPLES, CLS, BYE.');
    UsageLine('Exemples, jeux permanents et sorties : C:\COS, C:\COS\PDS, C:\COS\OUT.');
    Halt(0);
  End;
  If TstMode Then
  Begin
    If StartArg <> '' Then
    Begin
      If TstLines <> '' Then TstLines := 'SUBMIT ' + StartArg + '|' + TstLines
      Else TstLines := 'SUBMIT ' + StartArg;
    End;
    TestRun(TstLines, False);
    ComOut('COS /TEST : fin');
    Halt(0);
  End;
  {$IFDEF OS2PM}
  If FsMode Then FsMain(StartArg) Else PmMain(StartArg);
  {$ELSE}
  If StartArg <> '' Then TestRun('SUBMIT ' + StartArg, False)
  Else TestRun('', True);
  {$ENDIF}
END.

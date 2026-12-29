{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PASCAL4 - compilateur Pascal/4 : Pascal avec les extensions de
  gestion d'ABAP/4 (tables internes, SQL integre, rapports, ecrans).
}
{
  Pascal/4 est au Pascal ce qu'ABAP/4 est au langage de quatrieme generation
  de SAP : un Pascal ordinaire (celui d'OS2PC : Turbo Pascal 7, Try/Except)
  auquel s'ajoutent les instructions d'un langage de gestion. PASCAL4 traduit
  un programme Pascal/4 (.P4) en un programme Pascal complet, puis appelle
  OS2PC pour produire l'executable OS/2 (.EXE, PE ou LX avec /LX).

  Utilisation :
    PASCAL4 [options] source[.P4] [sortie.EXE]
    /P traduire seulement, /K garder le .PAS traduit, /S syntaxe seulement,
    /C:chemin compilateur OS2PC, /LX executable LX, /D:sym symbole,
    /RT:fichier runtime externe, /RTOUT:fichier ecrire le runtime integre,
    /U identificateurs inconnus en avertissement, /Q silencieux, /V details,
    /PRG progression d'OS2PC (-PRG) pour l'EDI Pascal/4 Developer,
    /BENCH[:dossier] banc d'essai (traduit en boucle les exemples de
    C:\PASCAL4, temps et empreintes sur la console et sur COM1), /BENCHC
    de meme, puis compile les programmes traduits par OS2PC.
  Les messages d'erreur ont la forme  SOURCE.P4(ligne) Erreur : texte  (lus
  par l'EDI Pascal/4 Developer). Code de sortie : 0 succes, 1 erreurs du
  programme, 2 probleme de fichier ou d'option.

  Le langage (mots-cles contextuels : un identificateur declare par le
  programme garde son sens Pascal ; APPEND(F) reste l'Append de Turbo Pascal) :

  Types de gestion
    DECIMAL[p, s], NUMERIC[p, s], CURRENCY[p, s, 'CAD'], QUANTITY[p, s, 'KG'],
    DATE, TIME, DATETIME, TIMESTAMP. Les valeurs DECIMAL sont arrondies a s
    decimales a chaque affectation ; WriteLn les met en forme (2 decimales,
    devise, unite, date AAAA-MM-JJ, heure HH:MM:SS).
  Domaines et clauses de validation
    DOMAIN Montant = DECIMAL[12, 2] MINIMUM 0 DESCRIPTION 'Montant';
    Clauses d'un champ, d'une variable ou d'un parametre : REQUIRED, RANGE a TO
    b, MINIMUM, MAXIMUM, PATTERN 'motif', VALUES ('A', 'B'), DEFAULT v, UNIQUE,
    READONLY, REFERENCES Table(Champ), KEY, LABEL 'texte', VALIDATE Fonction.
    VALIDATE x; verifie une variable ou un enregistrement ; un bloc
    VALIDATE Type.Champ; Begin ... End; ajoute un controle (MESSAGE E refuse).
  Tables persistantes et base de donnees
    TABLE Client NAME 'clients'; Id : Integer KEY; Nom : String[40]; End;
    DATABASE SQLite 'VENTES.DB';  (SQLite, PostgreSQL, MariaDB, Oracle,
    SQLServer, ODBC) ; CONNECT TO pilote info AS nom ; DISCONNECT ;
    SET CONNECTION nom. Le programme lance avec /DDL[:pilote] ecrit les
    CREATE TABLE de ses tables persistantes.
  SQL integre (variables de l'hote :x ou directement par leur nom)
    SELECT ... FROM ... INTO x | INTO TABLE t | APPENDING TABLE t [WHERE]
    [ORDER BY] [UP TO n ROWS] ; SELECT ... ENDSELECT (boucle) ;
    INSERT, UPDATE, DELETE, MODIFY (enregistrement ou requete), COMMIT WORK,
    ROLLBACK WORK, OPEN CURSOR c FOR SELECT ..., FETCH NEXT CURSOR c INTO x,
    CLOSE CURSOR c, EXEC SQL ... ENDEXEC. Sys.SubRC = 0 si succes,
    Sys.DBCount = lignes traitees.
  Tables internes
    T : [STANDARD | SORTED | HASHED] TABLE OF Ligne [WITH [UNIQUE] KEY a, b];
    APPEND x TO t ; APPEND LINES OF t2 TO t ; APPEND INITIAL LINE TO t ;
    INSERT x INTO t [INDEX i] ; COLLECT x INTO t ; SORT t [BY a DESCENDING] ;
    READ TABLE t [INDEX i | WITH KEY a = v] [INTO x] [BINARY SEARCH] ;
    LOOP AT t [INTO x] [WHERE cond] ... ENDLOOP ; FOR x IN t DO ... ;
    AT FIRST / AT LAST / AT NEW f / AT END OF f ... ENDAT ;
    MODIFY t FROM x [INDEX i] [TRANSPORTING a] ; DELETE t [INDEX i | WHERE
    cond] ; DELETE ADJACENT DUPLICATES FROM t ; CLEAR t ; FREE t ;
    DESCRIBE TABLE t LINES n ; FILTER t WHERE cond ; Lines(t) ; t[i].Champ.
    MOVE-CORRESPONDING a TO b copie les champs de meme nom.
  Symboles de champ
    FIELD-SYMBOLS <fs> : Ligne ; ASSIGN x TO <fs> ; LOOP AT t ASSIGNING <fs> ;
    UNASSIGN <fs> ; Assigned(<fs>).
  Programmes de liste et rapports
    REPORT Nom; TITLE e; PAGEWIDTH n; PAGELENGTH n; DATA t INTO x; SORT BY f;
    NEWPAGE BY f; HEADER Begin ... End; DETAIL Begin ... End; SUBTOTAL BY f
    Begin ... Sum(x) ... End; FOOTER Begin ... Count(*) ... End; PAGEFOOTER
    Begin ... End; END; puis PRINT Nom. NEW-PAGE, SKIP n, ULINE, NEWLINE (termine
    la ligne commencee, sans ligne vide si elle est deja terminee).
  Ecran de selection
    PARAMETERS p : DATE DEFAULT 'TODAY' LABEL 'Date' ; SELECT-OPTIONS s :
    String[10] ; (x In s dans une condition ou WHERE col In s). L'ecran
    s'affiche avant l'execution (F8 execute) ; NOM=valeur sur la ligne de
    commande ; /BATCH sans ecran.
  Evenements
    ON INITIALIZATION, ON VALIDATE (AT SELECTION-SCREEN), ON START, ON FINISH,
    ON PAGEHEADER, ON PAGEFOOTER, ON LINESELECT (double clic / Entree sur une
    ligne de la liste, Sys.ListLine), ON COMMAND (Sys.UCommand), ON
    BEFOREOUTPUT, ON AFTERINPUT.
  Ecrans et formulaires
    SCREEN Nom; TITLE e; TEXT e AT r, c; FIELD x AT r, c [WIDTH n] [LABEL e]
    [READONLY]; BUTTON cmd CAPTION e AT r, c; BOX e AT r, c SIZE h, w; END;
    FORM Nom; TITLE e; FIELD f : type clauses; BUTTON cmd CAPTION e; END;
    (disposition automatique, regles verifiees a la saisie) ; CALL SCREEN Nom.
  Transactions, droits, verrous, messages
    TRANSACTION ... EXCEPT ... END (annulation automatique) ;
    AUTHORITY CHECK OBJECT 'Z_VENTES' ID 'ACTVT' FIELD '03' (Sys.SubRC) ;
    ENQUEUE objet KEY cle [WAIT] ; DEQUEUE objet KEY cle ;
    MESSAGE 'texte' TYPE 'I' | 'S' | 'W' | 'E' (E : erreur, arrete ou leve).
  Modules fonction, RFC, travaux d'arriere-plan
    FUNCTION MODULE Nom; IMPORTING a : T; EXPORTING b : T; [REMOTE;] Begin
    ... End; CALL FUNCTION 'NOM' [DESTINATION 'hote:port'] EXPORTING a = x
    IMPORTING b = y ; le programme lance avec /RFC:port sert ses modules
    REMOTE. SUBMIT prog WITH p = v [JOB 'nom'] [IN BACKGROUND] [AND RETURN].
  Champs systeme Sys.*
    Sys.SubRC, Sys.TabIndex, Sys.DBCount, Sys.Date, Sys.Time, Sys.UserName,
    Sys.Language, Sys.ClientID, Sys.PageNumber, Sys.LineNumber, Sys.UCommand,
    Sys.ListLine, Sys.BatchMode, Sys.ProgName, Sys.Message, Sys.MsgType.

  Le programme traduit contient le runtime Pascal/4 (procedures RtN de ce
  fichier : registre des types et des regles, tables internes triees et
  hachees, moteur SQL integre au format de fichier SQLite pour le pilote
  SQLite, pilotes reseau, ecrans en mode texte, liste interactive), puis le
  programme de l'utilisateur, P4RegAll (types, regles, parametres, modules,
  evenements) et le programme principal (ecran de selection, evenements).
  Les pilotes PostgreSQL, MariaDB, Oracle, SQL Server et ODBC passent par
  TCPIP32 ; SQLite est lu et ecrit directement.

  Pilotes de bases de donnees (chaine d'information : cles separees par des
  espaces ou des ';' : HOST/SERVER (ou "hote,port"), PORT, USER/UID,
  PASSWORD/PWD, DATABASE/DB, SCHEMA, PATH, DSN) :
    SQLite      fichier local, moteur integre (pages B-tree du format SQLite 3),
                transactions par journal d'annulation en memoire.
    PostgreSQL  protocole v3 (port 5432), authentification SCRAM-SHA-256, md5
                ou en clair, client_encoding UTF8 ; sans TLS.
    MariaDB     protocole MySQL (port 3306), mysql_native_password et le
                chemin rapide de caching_sha2_password (MySQL 8) ; sans TLS.
                La session passe en NO_BACKSLASH_ESCAPES,PIPES_AS_CONCAT.
    SQLServer   TDS 7.4 (port 1433), connexion SQL Server (pas Windows), sans
                chiffrement : le serveur ne doit pas imposer ForceEncryption.
    Oracle      par ORDS (Oracle REST Data Services, REST-Enabled SQL, port
                8080) : POST de la requete sur PATH/SCHEMA/_/sql avec
                l'authentification Basic ; chaque requete est validee par
                ORDS (pas de TRANSACTION ni de ROLLBACK reels).
    ODBC        DSN=nom : la section [nom] du fichier ODBC.INI (variable
                ODBCINI, repertoire du programme, C:\ODBC.INI) donne Driver=
                (PostgreSQL, MariaDB/MySQL, SQL Server, Oracle, SQLite) et les
                autres cles ; les cles de la chaine les remplacent.
  Hors TRANSACTION, les pilotes reseau valident chaque ordre (autocommit) ;
  dans TRANSACTION ... END, un BEGIN est envoye et EXCEPT annule. Les textes
  sont convertis entre la page de code 850 et UTF-8 (UCS-2 pour TDS).
  Les executables produits avec /LX (OS/2 d'origine) n'ont que SQLite.

  Optimisations (demande 363) : la directive OPTIMIZATION REGVAR,PEEPHOLE
  d'OS2PC est active (sauf dans le banc /BENCH) ; les petites routines
  appelees sans arret sont Register (parametres dans EAX, EDX, ECX : TK,
  IsSC, PoolNew, PoolUp, TokPut, TokSub, GenPut, GenLnP, ZLen, L). Les
  lignes du runtime sont passees par l'adresse de leur litteral (PChar) au
  lieu d'etre recopiees trois fois ; les lexemes sont pris dans une reserve
  et gardent leur texte en majuscules ; IsS(I, 'c') d'un caractere est
  devenu IsSC ; les mots predefinis (IsBuiltin) sont dans une table de
  hachage ; Spaces, Quote et Emit forment leur chaine sur place. Le
  programme Pascal produit est le meme, octet pour octet.

  RFC : un programme lance avec /RFC:port (3300 par defaut) sert ses modules
  REMOTE en TCP par un protocole texte (P4RFC 1, KEY, CALL, P nom=valeur,
  END ; reponse RC, MSG, P, END). La variable P4RFCKEY, si elle existe,
  donne la cle exigee du client (et envoyee par lui). RC : 0 correct,
  1 module inconnu, 2 refuse, 3 erreur de transport, 8 MESSAGE E distant.
}
Program Pascal4;
{$R-,S-,I-}
{$IFDEF OS2PC}
{ optimiseur d'OS2PC (demande 363) : variables locales dans EBX, ESI et
  EDI, optimisations a lucarne ; Free Pascal ne lit pas cette directive }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}
Uses Dos;

{$IFDEF OS2PC}
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Const
  Version = '1.0';
  MaxTok = 120000;          { lexemes du source }
  MaxOut = 60000;           { lignes du programme traduit (hors runtime) }
  MaxSym = 6000;            { symboles }
  MaxTI = 6000;             { descriptions de types }
  MaxRec = 200;             { types enregistrement Pascal/4 }
  MaxFld = 3000;            { champs }
  MaxKnown = 8000;          { noms connus (controle des identificateurs) }
  MaxErr = 200;

  { genres de lexemes }
  tkEOF = 0; tkId = 1; tkNum = 2; tkStr = 3; tkSym = 4; tkDir = 5;

  { genres de valeurs (memes que P4K_* du runtime) }
  bkInt = 1; bkUInt = 2; bkReal = 3; bkDec = 4; bkCur = 5; bkQty = 6; bkStr = 7;
  bkChar = 8; bkBool = 9; bkDate = 10; bkTime = 11; bkDTime = 12; bkTStamp = 13;
  bkRec = 14; bkOther = 15;

  { categories de types }
  ctScalar = 0; ctRec = 1; ctTab = 2; ctArr = 3; ctPtr = 4; ctSel = 5; ctCursor = 6;
  ctFile = 7; ctOther = 8;

  { genres de symboles }
  skVar = 1; skType = 2; skConst = 3; skProc = 4; skFunc = 5; skFS = 6; skDomain = 7;
  skReport = 8; skScreen = 9; skParam = 10; skFM = 11; skDb = 12;

Type
  PStr = ^String;
  PBytes = ^TBytes;
  TBytes = Array[0..300] Of Byte;
  { adresse en entier (ZLen) : 32 bits pour OS2PC, taille d'un pointeur
    pour Free Pascal (64 bits sous Linux) ; OS2PC definit aussi FPC }
{$IFDEF OS2PC}
  TAddr = LongInt;
{$ELSE}
  TAddr = PtrUInt;
{$ENDIF}
  PLong = ^LongInt;
  PByte1 = ^Byte;
  TTok = Record
    K : Byte;
    Sp : Boolean;          { precede d'un blanc }
    Ln, Col : LongInt;
    S : PStr;
    U : PStr;              { identificateur : texte en majuscules (demande 363) }
  End;
  PToks = ^TToks;
  TToks = Array[0..MaxTok] Of TTok;
  PLines = ^TLines;
  TLines = Array[1..MaxOut] Of PStr;

  TTI = Record
    Bk, Cat : Byte;
    Dec, Prec, Size : LongInt;
    Unit_ : String[12];
    Pas : PStr;            { texte Pascal du type }
    Rec : LongInt;         { type enregistrement (ctRec) }
    Elem : LongInt;        { element (ctArr, ctTab, ctPtr, ctSel) }
    TKind : Byte;          { table : 0 STANDARD, 1 SORTED, 2 HASHED }
    TKey : String[80];     { table : champs de la cle separes par des virgules }
    PtrN : String[40];     { type pointeur vers l'element (tables, symboles de champ) }
    Dom : LongInt;         { symbole du domaine (clauses) ou 0 }
    Nm : String[40];       { nom du type (types nommes) }
  End;
  PTIs = ^TTIs;
  TTIs = Array[1..MaxTI] Of TTI;

  TSym = Record
    Name : String[40];     { en majuscules }
    Orig : String[40];
    K : Byte;
    TI : LongInt;
    Level : LongInt;
    Extra : LongInt;       { domaine : premier lexeme des clauses ; FS : ... }
    Extra2 : LongInt;      { domaine : dernier lexeme des clauses }
  End;
  PSyms = ^TSyms;
  TSyms = Array[1..MaxSym] Of TSym;

  TRecT = Record
    Name : String[40];     { nom Pascal }
    Sql : String[40];      { nom de la table SQL }
    Persist : Boolean;
    First, Count : LongInt;
    Id : LongInt;          { numero d'enregistrement a l'execution (P4RegType) }
    Lbl : String[60];
    Abs_ : Boolean;        { champs = variables globales (adresses absolues) }
  End;

  TFld = Record
    Name : String[40];
    TI : LongInt;
    Lbl : String[60];
    Key : Boolean;
    ClA, ClB : LongInt;    { lexemes des clauses du champ }
    DomA, DomB : LongInt;  { lexemes des clauses du domaine }
    Addr : String[40];     { variable (enregistrement P4VARS / P4PARAMS) }
  End;
  PFlds = ^TFlds;
  TFlds = Array[1..MaxFld] Of TFld;

  PKnown = ^TKnown;
  TKnown = Array[0..MaxKnown] Of String[40];

Var
  Toks : PToks;
  NTok, P : LongInt;
  OutL : PLines;
  NOut : LongInt;
  TIs : PTIs;
  NTI : LongInt;
  Syms : PSyms;
  NSym : LongInt;
  Recs : Array[1..MaxRec] Of TRecT;
  NRec : LongInt;
  Flds : PFlds;
  NFld : LongInt;
  Known : PKnown;
  NKnown : LongInt;

  SrcName, OutName, GenName, ProgName, ProgTitle, CompPath, RtName : String;
  OptPasOnly, OptKeep, OptQuiet, OptVerbose, OptSyntax, OptLX, OptUnkWarn, OptFpc, OptPrg : Boolean;
  OptDefs : String;
  NErr, NWarn : LongInt;
  Level : LongInt;          { 0 = global }
  Indent : LongInt;
  CurLine : LongInt;
  GenF : Text;
  { programme traduit : ecrit par blocs de 32 Ko (GenLn, GenFlush) et non
    par un WriteLn par ligne ; voir GenLn }
  GenB : File;
  GenBuf : Array[0..32767] Of Char;
  GenLen : LongInt;

{ ======================= chaines ======================= }
Function Up(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  Up := S;
End;

Function Lo(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'A') And (S[I] <= 'Z') Then S[I] := Chr(Ord(S[I]) + 32);
  Lo := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S); IStr := S;
End;

Function NewStr(S : String) : PStr;
Var Q : PStr;
Begin
  GetMem(Q, Length(S) + 2);
  Move(S, Q^, Length(S) + 1);
  PBytes(Q)^[Length(S) + 1] := 0;
  NewStr := Q;
End;

Procedure FreeStr(Var Q : PStr);
Begin
  If Q <> Nil Then FreeMem(Q, Length(Q^) + 2);
  Q := Nil;
End;

{ chaine Pascal entre apostrophes ; caracteres hors ASCII en #nnn }
Function Quote(S : String) : String;
Var I, N, V : LongInt; R : String; Open : Boolean; C : Char;
Begin
  { demande 363 : R est rempli sur place (N caracteres) au lieu d'une
    concatenation par caractere ; au plus 251 caracteres }
  N := 0; Open := False;
  For I := 1 To Length(S) Do
  Begin
    If N > 245 Then Break;
    C := S[I];
    If (C < ' ') Or (C > '~') Then
    Begin
      If Open Then Begin Inc(N); R[N] := ''''; Open := False; End;
      Inc(N); R[N] := '#';
      V := Ord(C);
      If V >= 100 Then Begin Inc(N); R[N] := Chr(48 + V Div 100); End;
      If V >= 10 Then Begin Inc(N); R[N] := Chr(48 + (V Div 10) Mod 10); End;
      Inc(N); R[N] := Chr(48 + V Mod 10);
    End
    Else
    Begin
      If Not Open Then Begin Inc(N); R[N] := ''''; Open := True; End;
      If C = '''' Then Begin Inc(N); R[N] := ''''; End;
      Inc(N); R[N] := C;
    End;
  End;
  If Open Then Begin Inc(N); R[N] := ''''; End;
  If N = 0 Then Begin R[1] := ''''; R[2] := ''''; N := 2; End;
  R[0] := Chr(N); R[N + 1] := #0;
  Quote := R;
End;

{ valeur d'un litteral Pascal ('abc', 'l''a', #65'b') -> texte }
Function StrVal(T : String) : String;
Var I, N : LongInt; R : String;
Begin
  R := ''; I := 1;
  While I <= Length(T) Do
  Begin
    If T[I] = '''' Then
    Begin
      Inc(I);
      While I <= Length(T) Do
      Begin
        If T[I] = '''' Then
        Begin
          If (I < Length(T)) And (T[I + 1] = '''') Then Begin R := R + ''''; I := I + 2; End
          Else Begin Inc(I); Break; End;
        End
        Else Begin R := R + T[I]; Inc(I); End;
      End;
    End
    Else If T[I] = '#' Then
    Begin
      Inc(I); N := 0;
      While (I <= Length(T)) And (T[I] >= '0') And (T[I] <= '9') Do
      Begin
        N := N * 10 + Ord(T[I]) - 48; Inc(I);
      End;
      If (N > 0) And (N < 256) Then R := R + Chr(N);
    End
    Else Inc(I);
  End;
  StrVal := R;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

{ ======================= messages ======================= }
Procedure Msg(Kind : String; Ln : LongInt; S : String);
Begin
  WriteLn(SrcName, '(', Ln, ') ', Kind, ' : ', S);
End;

Procedure ErrAt(I : LongInt; S : String);
Var L : LongInt;
Begin
  If (I < 0) Or (I > NTok) Then I := NTok;
  L := Toks^[I].Ln;
  Inc(NErr);
  If NErr <= MaxErr Then Msg('Erreur', L, S);
  If NErr = MaxErr Then WriteLn('PASCAL4 : trop d''erreurs, arr'#136't.');
  If NErr >= MaxErr Then Halt(1);
End;

Procedure Err(S : String);
Begin
  ErrAt(P, S);
End;

Procedure WarnAt(I : LongInt; S : String);
Begin
  If (I < 0) Or (I > NTok) Then I := NTok;
  Inc(NWarn);
  If Not OptQuiet Then Msg('Avertissement', Toks^[I].Ln, S);
End;

{ ======================= lexemes ======================= }
Function TT(I : LongInt) : String;
Begin
  If (I < 0) Or (I >= NTok) Or (Toks^[I].S = Nil) Then TT := '' Else TT := Toks^[I].S^;
End;

{ texte en majuscules d'un identificateur (Up du texte, garde par le
  lexeur : demande 363) }
Function TU(I : LongInt) : String;
Begin
  If (I < 0) Or (I >= NTok) Or (Toks^[I].K <> tkId) Then TU := '' Else TU := Toks^[I].U^;
End;

Function TK(I : LongInt) : Byte; Register;
Begin
  If (I < 0) Or (I >= NTok) Then TK := tkEOF Else TK := Toks^[I].K;
End;

{ mot (identificateur) W en position I, sans tenir compte de la casse ;
  W est en majuscules. Demande 363 : comparaison directe avec le texte en
  majuscules du lexeme, sans les copies de TK, TU et Up. }
Function IsW(I : LongInt; W : String) : Boolean;
Begin
  IsW := False;
  If (I < 0) Or (I >= NTok) Then Exit;
  If Toks^[I].K <> tkId Then Exit;
  If Toks^[I].U^[0] <> W[0] Then Exit;
  IsW := Toks^[I].U^ = W;
End;

Function IsS(I : LongInt; S : String) : Boolean;
Begin
  IsS := False;
  If (I < 0) Or (I >= NTok) Then Exit;
  If Toks^[I].K <> tkSym Then Exit;
  If Toks^[I].S^[0] <> S[0] Then Exit;
  IsS := Toks^[I].S^ = S;
End;

{ symbole d'un caractere C en position I (IsS(I, 'C') sans chaine
  temporaire ni recopie de parametre : demande 363) }
Function IsSC(I : LongInt; C : Char) : Boolean; Register;
Var Q : PStr;
Begin
  IsSC := False;
  If (I < 0) Or (I >= NTok) Then Exit;
  If Toks^[I].K <> tkSym Then Exit;
  Q := Toks^[I].S;
  IsSC := (Q^[0] = #1) And (Q^[1] = C);
End;

Function AtEnd : Boolean;
Begin
  AtEnd := TK(P) = tkEOF;
End;

Procedure Expect(S : String);
Begin
  If IsS(P, S) Then Inc(P)
  Else Err('"' + S + '" attendu au lieu de "' + TT(P) + '"');
End;

Procedure ExpectW(W : String);
Begin
  If IsW(P, W) Then Inc(P)
  Else Err(W + ' attendu au lieu de "' + TT(P) + '"');
End;

Function Accept(S : String) : Boolean;
Begin
  If IsS(P, S) Then Begin Inc(P); Accept := True; End Else Accept := False;
End;

Function AcceptW(W : String) : Boolean;
Begin
  If IsW(P, W) Then Begin Inc(P); AcceptW := True; End Else AcceptW := False;
End;

Function ExpectId : String;
Begin
  If TK(P) = tkId Then Begin ExpectId := TT(P); Inc(P); End
  Else Begin Err('identificateur attendu au lieu de "' + TT(P) + '"'); ExpectId := 'P4ERREUR'; End;
End;

{ ======================= lecture et decoupage du source ======================= }

{ Demande 363 : les textes des lexemes sont pris dans une reserve (blocs de
  64 Ko, liberee d'un coup par FreeRun) au lieu d'un GetMem par lexeme, et
  chaque identificateur garde aussi son texte en majuscules (U), lu par TU
  et IsW sans recopie ni conversion a chaque appel. }
Const
  PoolChunk = 65000;
  MaxPool = 512;

Type
  TPoolBlk = Array[0..PoolChunk - 1] Of Byte;
  PPoolBlk = ^TPoolBlk;

Var
  PoolBlk : Array[1..MaxPool] Of PPoolBlk;
  NPoolBlk, PoolCur, PoolPos : LongInt;
  { ligne en cours de decoupage, son numero, blanc avant le lexeme }
  LxL : String;
  LxLn : LongInt;
  LxSp : Boolean;
  { caracteres des identificateurs (IsIdCh) }
  IdCh : Array[Char] Of Boolean;

Procedure InitLex;
Var C : Char;
Begin
  For C := #0 To #255 Do IdCh[C] := IsIdCh(C);
End;

{ place pour une chaine de N caracteres (N + 2 octets, comme NewStr) }
Function PoolNew(N : LongInt) : PStr; Register;
Var Q : PStr;
Begin
  If (PoolCur = 0) Or (PoolPos + N + 2 > PoolChunk) Then
  Begin
    If PoolCur >= MaxPool Then
    Begin
      GetMem(Q, N + 2);
      PoolNew := Q;
      Exit;
    End;
    Inc(PoolCur);
    If PoolCur > NPoolBlk Then
    Begin
      New(PoolBlk[PoolCur]);
      NPoolBlk := PoolCur;
    End;
    PoolPos := 0;
  End;
  PoolNew := PStr(@PoolBlk[PoolCur]^[PoolPos]);
  PoolPos := PoolPos + N + 2;
End;

{ texte en majuscules d'un identificateur : le meme texte s'il n'a pas de
  minuscule }
Function PoolUp(Q : PStr) : PStr; Register;
Var I, N : LongInt; R : PStr; Low : Boolean;
Begin
  N := Ord(Q^[0]);
  Low := False;
  For I := 1 To N Do
    If UpCase(Q^[I]) <> Q^[I] Then Low := True;
  If Not Low Then Begin PoolUp := Q; Exit; End;
  R := PoolNew(N);
  Move(Q^, R^, N + 2);
  For I := 1 To N Do R^[I] := UpCase(R^[I]);
  PoolUp := R;
End;

{ lexeme de genre K, de texte Q, en colonne Col de la ligne LxLn }
Procedure TokPut(K : LongInt; Q : PStr; Col : LongInt); Register;
Var T : LongInt;
Begin
  If NTok >= MaxTok - 1 Then
  Begin
    WriteLn('PASCAL4 : source trop long (', MaxTok, ' lexemes au plus)');
    Halt(1);
  End;
  T := NTok;
  Toks^[T].K := K; Toks^[T].S := Q;
  If K = tkId Then Toks^[T].U := PoolUp(Q) Else Toks^[T].U := Nil;
  Toks^[T].Ln := LxLn; Toks^[T].Col := Col; Toks^[T].Sp := LxSp;
  NTok := T + 1;
End;

{ lexeme fait des N caracteres de LxL en I (comme Copy(LxL, I, N)) }
Procedure TokSub(K, I, N : LongInt); Register;
Var Q : PStr;
Begin
  If I + N - 1 > Length(LxL) Then N := Length(LxL) - I + 1;
  If N < 0 Then N := 0;
  Q := PoolNew(N);
  Q^[0] := Chr(N);
  If N > 0 Then Move(LxL[I], Q^[1], N);
  PBytes(Q)^[N + 1] := 0;
  TokPut(K, Q, I);
End;

{ lexeme de texte S (identificateurs formes de plusieurs mots) }
Procedure TokStr(K : LongInt; Const S : String; Col : LongInt);
Var Q : PStr;
Begin
  Q := PoolNew(Length(S));
  Move(S, Q^, Length(S) + 1);
  PBytes(Q)^[Length(S) + 1] := 0;
  TokPut(K, Q, Col);
End;

Function LoadSource(Name : String) : Boolean;
Var F : Text; S, W : String; I, J, CmtKind : LongInt; C, C2 : Char;
Begin
  LoadSource := False;
  Assign(F, Name);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  NTok := 0; LxLn := 0; CmtKind := 0;
  While Not Eof(F) Do
  Begin
    ReadLn(F, LxL);
    Inc(LxLn);
    I := 1; LxSp := True;
    While I <= Length(LxL) Do
    Begin
      C := LxL[I];
      { suite d'un commentaire sur plusieurs lignes }
      If CmtKind = 1 Then
      Begin
        If C = '}' Then CmtKind := 0;
        Inc(I); LxSp := True; Continue;
      End;
      If CmtKind = 2 Then
      Begin
        If (C = '*') And (I < Length(LxL)) And (LxL[I + 1] = ')') Then Begin CmtKind := 0; I := I + 2; End
        Else Inc(I);
        LxSp := True; Continue;
      End;
      If (C = ' ') Or (C = #9) Then Begin Inc(I); LxSp := True; Continue; End;
      { directive de compilation : gardee telle quelle }
      If (C = '{') And (I < Length(LxL)) And (LxL[I + 1] = '$') Then
      Begin
        J := I;
        While (J <= Length(LxL)) And (LxL[J] <> '}') Do Inc(J);
        TokSub(tkDir, I, J - I + 1);
        I := J + 1; LxSp := True; Continue;
      End;
      If C = '{' Then
      Begin
        J := I + 1;
        While (J <= Length(LxL)) And (LxL[J] <> '}') Do Inc(J);
        If J > Length(LxL) Then CmtKind := 1;
        I := J + 1; LxSp := True; Continue;
      End;
      If (C = '(') And (I < Length(LxL)) And (LxL[I + 1] = '*') And Not ((I + 2 <= Length(LxL)) And (LxL[I + 2] = ')')) Then
      Begin
        J := I + 2;
        While (J < Length(LxL)) And Not ((LxL[J] = '*') And (LxL[J + 1] = ')')) Do Inc(J);
        If J >= Length(LxL) Then CmtKind := 2 Else J := J + 1;
        I := J + 1; LxSp := True; Continue;
      End;
      If (C = '/') And (I < Length(LxL)) And (LxL[I + 1] = '/') Then Break;
      If IdCh[C] And Not ((C >= '0') And (C <= '9')) Then
      Begin
        J := I;
        While (J <= Length(LxL)) And IdCh[LxL[J]] Do Inc(J);
        If (J < Length(LxL)) And (LxL[J] = '-') And IdCh[LxL[J + 1]] Then
        Begin
          W := Copy(LxL, I, J - I);
          { Move-Corresponding, Field-Symbols, Select-Options, New-Page, End-Of... :
            un seul mot }
          While (J < Length(LxL)) And (LxL[J] = '-') And IdCh[LxL[J + 1]] And
                ((Up(W) = 'MOVE') Or (Up(W) = 'FIELD') Or (Up(W) = 'SELECT') Or (Up(W) = 'NEW') Or
                 (Up(W) = 'END') Or (Up(W) = 'CALL') Or (Up(W) = 'READ')) Do
          Begin
            I := J + 1; J := I;
            While (J <= Length(LxL)) And IdCh[LxL[J]] Do Inc(J);
            S := Up(Copy(LxL, I, J - I));
            If (S = 'CORRESPONDING') Or (S = 'SYMBOLS') Or (S = 'OPTIONS') Or (S = 'PAGE') Then
              W := W + Copy(LxL, I, J - I)
            Else
            Begin
              J := I - 1; Break;
            End;
          End;
          TokStr(tkId, W, I);
        End
        Else TokSub(tkId, I, J - I);
        I := J; LxSp := False; Continue;
      End;
      If ((C >= '0') And (C <= '9')) Or ((C = '$') And (I < Length(LxL)) And IdCh[LxL[I + 1]]) Then
      Begin
        J := I + 1;
        While (J <= Length(LxL)) And (IdCh[LxL[J]] Or
              ((LxL[J] = '.') And (J < Length(LxL)) And (LxL[J + 1] >= '0') And (LxL[J + 1] <= '9')) Or
              (((LxL[J] = '+') Or (LxL[J] = '-')) And ((LxL[J - 1] = 'E') Or (LxL[J - 1] = 'e')) And (C <> '$'))) Do Inc(J);
        TokSub(tkNum, I, J - I);
        I := J; LxSp := False; Continue;
      End;
      If (C = '''') Or (C = '#') Then
      Begin
        J := I;
        While (J <= Length(LxL)) And ((LxL[J] = '''') Or (LxL[J] = '#')) Do
        Begin
          If LxL[J] = '''' Then
          Begin
            Inc(J);
            While J <= Length(LxL) Do
            Begin
              If LxL[J] = '''' Then
              Begin
                If (J < Length(LxL)) And (LxL[J + 1] = '''') Then J := J + 2
                Else Begin Inc(J); Break; End;
              End
              Else Inc(J);
            End;
          End
          Else
          Begin
            Inc(J);
            While (J <= Length(LxL)) And (((LxL[J] >= '0') And (LxL[J] <= '9')) Or (LxL[J] = '$')) Do Inc(J);
          End;
        End;
        TokSub(tkStr, I, J - I);
        I := J; LxSp := False; Continue;
      End;
      { symboles de deux caracteres : := <= >= <> .. += -= }
      If I < Length(LxL) Then
      Begin
        C2 := LxL[I + 1];
        If ((C = ':') And (C2 = '=')) Or ((C = '<') And ((C2 = '=') Or (C2 = '>'))) Or
           ((C = '>') And (C2 = '=')) Or ((C = '.') And (C2 = '.')) Or
           ((C = '+') And (C2 = '=')) Or ((C = '-') And (C2 = '=')) Then
        Begin
          TokSub(tkSym, I, 2);
          I := I + 2; LxSp := False; Continue;
        End;
      End;
      TokSub(tkSym, I, 1);
      Inc(I); LxSp := False;
    End;
  End;
  Close(F);
  Toks^[NTok].K := tkEOF; Toks^[NTok].S := NewStr(''); Toks^[NTok].U := Nil; Toks^[NTok].Ln := LxLn;
  Toks^[NTok].Col := 1; Toks^[NTok].Sp := True;
  LoadSource := True;
End;

{ ======================= sortie (programme traduit) ======================= }
Procedure OutRaw(S : String);
Begin
  If NOut >= MaxOut Then
  Begin
    WriteLn('PASCAL4 : programme traduit trop long');
    Halt(1);
  End;
  Inc(NOut);
  OutL^[NOut] := NewStr(S);
End;

{ N blancs (120 au plus) ; demande 363 : un FillChar au lieu d'une
  concatenation par blanc }
Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  If N > 120 Then N := 120;
  If N < 0 Then N := 0;
  S[0] := Chr(N);
  If N > 0 Then FillChar(S[1], N, ' ');
  S[N + 1] := #0;
  Spaces := S;
End;

{ ligne traduite : Indent * 2 blancs (120 au plus), puis S. Demande 363 :
  la ligne est formee directement dans le tas ; OutRaw(Spaces(...) + S)
  passait par une chaine de blancs, une concatenation et deux recopies.
  Meme longueur maximale qu'une concatenation (254 caracteres pour OS2PC,
  255 pour Free Pascal). }
Const
{$IFDEF OS2PC}
  MaxCat = 254;
{$ELSE}
  MaxCat = 255;
{$ENDIF}

Procedure Emit(S : String);
Var K, N : LongInt; Q : PStr;
Begin
  If NOut >= MaxOut Then
  Begin
    WriteLn('PASCAL4 : programme traduit trop long');
    Halt(1);
  End;
  K := Indent * 2;
  If K > 120 Then K := 120;
  If K < 0 Then K := 0;
  N := K + Length(S);
  If N > MaxCat Then N := MaxCat;
  GetMem(Q, N + 2);
  Q^[0] := Chr(N);
  If K > 0 Then FillChar(Q^[1], K, ' ');
  If N > K Then Move(S[1], Q^[K + 1], N - K);
  PBytes(Q)^[N + 1] := 0;
  Inc(NOut);
  OutL^[NOut] := Q;
End;

{ insere des lignes en position At (avant la ligne At) }
Procedure InsertLines(At : LongInt; Var Buf : Array Of PStr; N : LongInt);
Var I : LongInt;
Begin
  If N = 0 Then Exit;
  If NOut + N > MaxOut Then
  Begin
    WriteLn('PASCAL4 : programme traduit trop long');
    Halt(1);
  End;
  For I := NOut DownTo At Do OutL^[I + N] := OutL^[I];
  For I := 0 To N - 1 Do OutL^[At + I] := Buf[I];
  NOut := NOut + N;
End;

{ Programme traduit (GenName) : les lignes sont rassemblees dans GenBuf et
  ecrites par blocs de 32 Ko. Un WriteLn par ligne faisait plus de 20 000
  petites ecritures pour un programme (le runtime fait ~9 000 lignes) et,
  sur HPFS, trois ecritures sur le disque par secteur (donnees, bitmap et
  fnode a chaque agrandissement du fichier) : une dizaine de secondes sur
  un disque lent (VirtualBox), pendant lesquelles le bureau etait fige. }
Procedure GenFlush;
Begin
  If GenLen > 0 Then BlockWrite(GenB, GenBuf, GenLen);
  GenLen := 0;
End;

{ N caracteres en S, puis CR LF, dans GenBuf }
Procedure GenPut(S : PChar; N : LongInt); Register;
Var Q : LongInt;
Begin
  If GenLen + N + 2 > SizeOf(GenBuf) Then GenFlush;
  Q := GenLen;
  If N > 0 Then Move(S^, GenBuf[Q], N);
  Q := Q + N;
  GenBuf[Q] := #13;
  GenBuf[Q + 1] := #10;
  GenLen := Q + 2;
End;

Procedure GenLn(Const S : String);
Begin
  GenPut(@S[1], Length(S));
End;

{ ligne deja rangee dans le tas (lignes traduites) : lue par adresse, sans
  la recopie qu'OS2PC fait d'un parametre Const S : String }
Procedure GenLnP(Q : PStr); Register;
Begin
  GenPut(@Q^[1], Ord(Q^[0]));
End;

{ creer le fichier GenName ; faux si impossible }
Function GenOpen : Boolean;
Begin
  GenLen := 0;
  Assign(GenB, GenName);
  {$I-} Rewrite(GenB, 1); {$I+}
  GenOpen := IOResult = 0;
End;

Procedure GenClose;
Begin
  GenFlush;
  Close(GenB);
End;

{ longueur d'une chaine terminee par #0. OS2PC range les litteraux des
  chaines ainsi : L('...') recoit l'adresse du litteral, sans copie. On lit
  quatre octets a la fois ((V - $01010101) And Not V And $80808080 n'est
  nul que si aucun des quatre octets n'est nul), puis octet par octet ; la
  lecture du dernier mot peut depasser le #0 de trois octets au plus, dans
  les donnees du programme. }
Const
  ZLo = 16843009;           { $01010101 }
  ZHi = -2139062144;        { $80808080 }

Function ZLen(S : PChar) : LongInt; Register;
Var A : TAddr; W, V : LongInt;
Begin
  A := TAddr(S);
  Repeat
    V := PLong(A)^;
    W := (V - ZLo) And Not V;
    A := A + 4;
  Until (W And ZHi) <> 0;
  A := A - 4;
  While PByte1(A)^ <> 0 Do A := A + 1;
  ZLen := A - TAddr(S);
End;

{ ecriture d'une ligne du runtime (procedures RtN). Demande 363 : le
  litteral est passe par son adresse (PChar) ; avec L(S : String), OS2PC
  le recopiait trois fois (chaine temporaire, parametre par valeur, Const
  de GenLn) avant de le ranger dans GenBuf. Les 9 041 lignes du runtime
  font plus de la moitie du temps d'une traduction. }
Procedure L(S : PChar); Register;
Begin
  GenPut(S, ZLen(S));
End;


{ ======================= types ======================= }
Const
  MaxTmp = 2000;
  MaxWith = 32;
  MaxLoop = 32;
  MaxPend = 64;
  MaxInit = 2000;
  MaxAgg = 64;

Type
  TLoopCtx = Record
    Tab : String[80];       { expression Pascal de la table (vide : boucle SELECT) }
    TI : LongInt;           { type de la table }
    Idx, Last, First : String[12];
    IsSel : Boolean;
  End;

Var
  tiInt, tiReal, tiStr, tiChar, tiBool, tiDate, tiTime, tiDTime, tiOther, tiPtr : LongInt;
  { variables temporaires de la routine en cours }
  TmpName, TmpType : Array[1..MaxTmp] Of PStr;
  TmpLvl : Array[1..MaxTmp] Of LongInt;
  NTmp, TmpCount : LongInt;
  { WITH (champs accessibles sans prefixe) }
  WithTI : Array[1..MaxWith] Of LongInt;
  NWith : LongInt;
  { boucles en cours (LOOP AT, SELECT ... ENDSELECT) }
  Loops : Array[1..MaxLoop] Of TLoopCtx;
  NLoop : LongInt;
  { types pointeurs a declarer avant la prochaine declaration }
  Pend : Array[1..MaxPend] Of String[120];
  NPend : LongInt;
  NPtrType : LongInt;
  { code d'initialisation (P4RegAll) : tables globales, valeurs DEFAULT }
  InitL : Array[1..MaxInit] Of PStr;
  NInit : LongInt;
  { agregats d'un rapport (SUM, COUNT, AVG, MIN, MAX) }
  AggA, AggB, AggLvl, AggKind : Array[1..MaxAgg] Of LongInt;
  AggVar : Array[1..MaxAgg] Of String[20];
  NAgg : LongInt;
  AggOn : Boolean;
  InTx : LongInt;           { TRANSACTION en cours (COMMIT -> P4TxCommit) }
  NTypeId : LongInt;        { types enregistres (P4RegType) }

Function NewTI(Bk, Cat : Byte; Pas : String) : LongInt;
Begin
  If NTI >= MaxTI Then
  Begin
    WriteLn('PASCAL4 : trop de types');
    Halt(1);
  End;
  Inc(NTI);
  FillChar(TIs^[NTI], SizeOf(TTI), 0);
  TIs^[NTI].Bk := Bk; TIs^[NTI].Cat := Cat; TIs^[NTI].Pas := NewStr(Pas);
  NewTI := NTI;
End;

Function CopyTI(T : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := NewTI(0, 0, '');
  FreeStr(TIs^[N].Pas);
  TIs^[N] := TIs^[T];
  TIs^[N].Pas := NewStr(TIs^[T].Pas^);
  CopyTI := N;
End;

Function TIPas(T : LongInt) : String;
Begin
  If (T < 1) Or (T > NTI) Then TIPas := 'LongInt'
  Else If TIs^[T].Nm <> '' Then TIPas := TIs^[T].Nm
  Else TIPas := TIs^[T].Pas^;
End;

Function TIBk(T : LongInt) : LongInt;
Begin
  If (T < 1) Or (T > NTI) Then TIBk := 0 Else TIBk := TIs^[T].Bk;
End;

Function TICat(T : LongInt) : LongInt;
Begin
  If (T < 1) Or (T > NTI) Then TICat := ctOther Else TICat := TIs^[T].Cat;
End;

Function IsNumBk(B : LongInt) : Boolean;
Begin
  IsNumBk := (B = bkInt) Or (B = bkUInt) Or (B = bkReal) Or (B = bkDec) Or (B = bkCur) Or (B = bkQty);
End;

Function IsDecBk(B : LongInt) : Boolean;
Begin
  IsDecBk := (B = bkDec) Or (B = bkCur) Or (B = bkQty);
End;

{ taille d'une valeur du type (texte Pascal) }
Function SizeText(T : LongInt) : String;
Begin
  If (T >= 1) And (T <= NTI) Then
  Begin
    If TIs^[T].Nm <> '' Then Begin SizeText := 'SizeOf(' + TIs^[T].Nm + ')'; Exit; End;
    If TIs^[T].Bk = bkStr Then Begin SizeText := IStr(TIs^[T].Size); Exit; End;
    If (TIs^[T].Bk = bkChar) Or (TIs^[T].Bk = bkBool) Then Begin SizeText := '1'; Exit; End;
    If (TIs^[T].Bk = bkReal) And (Up(TIs^[T].Pas^) = 'SINGLE') Then Begin SizeText := '4'; Exit; End;
    If (TIs^[T].Bk = bkReal) Or IsDecBk(TIs^[T].Bk) Or (TIs^[T].Bk = bkDTime) Or (TIs^[T].Bk = bkTStamp) Then
    Begin SizeText := '8'; Exit; End;
  End;
  SizeText := 'SizeOf(' + TIPas(T) + ')';
End;

{ ======================= symboles ======================= }
{ demande 363 : la longueur est comparee d'abord (OS2PC recopie le nom du
  symbole dans une chaine temporaire pour chaque comparaison de chaines) }
Function FindSym(U : String) : LongInt;
Var I : LongInt; N : Char;
Begin
  FindSym := 0;
  N := U[0];
  For I := NSym DownTo 1 Do
    If Syms^[I].Name[0] = N Then
      If Syms^[I].Name = U Then Begin FindSym := I; Exit; End;
End;

Function AddSym(Name : String; K : Byte; TI : LongInt) : LongInt;
Var I, U : LongInt; N : String;
Begin
  N := Up(Name);
  For I := NSym DownTo 1 Do
  Begin
    If Syms^[I].Level < Level Then Break;
    If (Syms^[I].Name[0] = N[0]) And (Syms^[I].Name = N) Then
    Begin
      Err('identificateur d'#130'j'#133' d'#130'clar'#130' : ' + Name);
      Break;
    End;
  End;
  If NSym >= MaxSym Then
  Begin
    WriteLn('PASCAL4 : trop de symboles');
    Halt(1);
  End;
  Inc(NSym);
  U := NSym;
  Syms^[U].Name := N; Syms^[U].Orig := Name; Syms^[U].K := K; Syms^[U].TI := TI;
  Syms^[U].Level := Level; Syms^[U].Extra := 0; Syms^[U].Extra2 := 0;
  AddSym := U;
End;

Procedure PopLevel(Lv : LongInt);
Begin
  While (NSym > 0) And (Syms^[NSym].Level >= Lv) Do Dec(NSym);
End;

{ l'identificateur est-il declare par le programme (et non un mot du langage) ? }
Function IsUserSym(U : String) : Boolean;
Begin
  IsUserSym := FindSym(U) > 0;
End;

Function FindFld(R : LongInt; U : String) : LongInt;
Var I : LongInt;
Begin
  FindFld := 0;
  If (R < 1) Or (R > NRec) Then Exit;
  For I := Recs[R].First To Recs[R].First + Recs[R].Count - 1 Do
    If Up(Flds^[I].Name) = U Then Begin FindFld := I; Exit; End;
End;

Function FindRec(U : String) : LongInt;
Var I : LongInt;
Begin
  FindRec := 0;
  For I := NRec DownTo 1 Do
    If (Up(Recs[I].Name) = U) Or (Up(Recs[I].Sql) = U) Then Begin FindRec := I; Exit; End;
End;

{ champ accessible sans prefixe (WITH) : type du champ, 0 sinon }
Function WithField(U : String) : LongInt;
Var I, F, T : LongInt;
Begin
  WithField := 0;
  For I := NWith DownTo 1 Do
  Begin
    T := WithTI[I];
    If TICat(T) = ctRec Then
    Begin
      F := FindFld(TIs^[T].Rec, U);
      If F > 0 Then Begin WithField := Flds^[F].TI; Exit; End;
    End;
  End;
End;

Procedure PushWith(T : LongInt);
Begin
  If NWith < MaxWith Then Begin Inc(NWith); WithTI[NWith] := T; End;
End;

{ nom de l'identifiant d'execution d'un type enregistrement }
Function TidOf(T : LongInt) : String;
Var R : LongInt;
Begin
  TidOf := '0';
  If TICat(T) <> ctRec Then Exit;
  R := TIs^[T].Rec;
  If (R >= 1) And (R <= NRec) And (Recs[R].Id > 0) Then TidOf := 'P4TY_' + Recs[R].Name;
End;

{ ======================= variables temporaires ======================= }
Function NewTemp(Typ : String) : String;
Var N : String;
Begin
  Inc(TmpCount);
  N := 'P4T' + IStr(TmpCount);
  If NTmp < MaxTmp Then
  Begin
    Inc(NTmp);
    TmpName[NTmp] := NewStr(N); TmpType[NTmp] := NewStr(Typ); TmpLvl[NTmp] := Level;
  End
  Else Err('trop de variables temporaires dans la routine');
  NewTemp := N;
End;

{ lignes Var des temporaires du niveau Lv, inserees avant la ligne At }
Procedure FlushTemps(Lv, At, Ind : LongInt);
Var Buf : Array[0..MaxTmp] Of PStr; N, I : LongInt;
Begin
  N := 0;
  For I := 1 To NTmp Do
    If TmpLvl[I] = Lv Then
    Begin
      If N = 0 Then Begin Buf[0] := NewStr(Spaces(Ind * 2) + 'Var'); N := 1; End;
      Buf[N] := NewStr(Spaces(Ind * 2 + 2) + TmpName[I]^ + ' : ' + TmpType[I]^ + ';');
      Inc(N);
    End;
  InsertLines(At, Buf, N);
  I := 1;
  While I <= NTmp Do
    If TmpLvl[I] = Lv Then
    Begin
      FreeStr(TmpName[I]); FreeStr(TmpType[I]);
      TmpName[I] := TmpName[NTmp]; TmpType[I] := TmpType[NTmp]; TmpLvl[I] := TmpLvl[NTmp];
      Dec(NTmp);
    End
    Else Inc(I);
End;

{ ======================= types pointeurs et declarations en attente ======================= }
Procedure AddPend(S : String);
Begin
  If NPend < MaxPend Then Begin Inc(NPend); Pend[NPend] := S; End;
End;

{ Sect : section en cours ('Type', 'Var', 'Const' ou '') }
Procedure FlushPend(Sect : String);
Var I : LongInt;
Begin
  If NPend = 0 Then Exit;
  If Sect <> 'Type' Then Emit('Type');
  For I := 1 To NPend Do Emit('  ' + Pend[I]);
  NPend := 0;
  If (Sect <> 'Type') And (Sect <> '') Then Emit(Sect);
End;

{ en-tete de section (Var, Const) ouvert seulement avant la premiere
  declaration, apres les types pointeurs en attente : sinon un 'Var' vide
  precederait le 'Type' de ces types (erreur de syntaxe) }
Procedure OpenSect(Sect : String; Var Open : Boolean);
Begin
  If (NPend > 0) Or Not Open Then
  Begin
    Dec(Indent);
    FlushPend('');
    Emit(Sect);
    Inc(Indent);
    Open := True;
  End;
End;

{ type pointeur vers une valeur du type T (lignes de table, symboles de champ) }
Function PtrTypeOf(T : LongInt) : String;
Var N : String;
Begin
  If (T >= 1) And (T <= NTI) Then
  Begin
    If TIs^[T].PtrN <> '' Then Begin PtrTypeOf := TIs^[T].PtrN; Exit; End;
    If (TIs^[T].Cat = ctRec) And (TIs^[T].Rec > 0) And (Recs[TIs^[T].Rec].Name <> '') And
       (TIs^[T].Nm <> '') Then
    Begin
      PtrTypeOf := 'P4P_' + TIs^[T].Nm; Exit;
    End;
  End;
  Inc(NPtrType);
  N := 'P4PE_' + IStr(NPtrType);
  AddPend(N + ' = ^' + TIPas(T) + ';');
  If (T >= 1) And (T <= NTI) Then TIs^[T].PtrN := N;
  PtrTypeOf := N;
End;

Procedure AddInit(S : String);
Begin
  If NInit < MaxInit Then Begin Inc(NInit); InitL[NInit] := NewStr(S); End
  Else Err('trop de variables a initialiser');
End;

{ ======================= mots connus ======================= }
Const
  Builtin1 = '|ABS|ADDR|APPEND|ARCTAN|ASSIGN|ASSIGNED|BLOCKREAD|BLOCKWRITE|BOOLEAN|BREAK|BYTE|CHAR|CHR|CLOSE|CLREOL|CLRSCR|CONCAT|CONTINUE|COPY|COS|DEC|DELAY|DELETE|DISPOSE|DOUBLE|EOF|EOLN|ERASE|EXIT|EXP|FALSE|FILEPOS|FILESIZE|FILLCHAR|FRAC|FREEMEM|';
  Builtin2 = '|GETDATE|GETENV|GETMEM|GETTIME|GOTOXY|HALT|HI|HIGH|INC|INSERT|INT|INTEGER|IORESULT|KEYPRESSED|LENGTH|LN|LO|LONGINT|LOW|MAXINT|MAXLONGINT|MOVE|NEW|NIL|ODD|ORD|OUTPUT|INPUT|PARAMCOUNT|PARAMSTR|PI|POINTER|POS|PRED|PTR|';
  Builtin3 = '|RANDOM|RANDOMIZE|READ|READKEY|READLN|REAL|RENAME|RESET|REWRITE|ROUND|SEEK|SIN|SINGLE|SIZEOF|SQR|SQRT|STR|STRING|SUCC|SWAP|TEXT|TEXTBACKGROUND|TEXTCOLOR|TRUE|TRUNC|UPCASE|VAL|WORD|WRITE|WRITELN|WHEREX|WHEREY|';
  Builtin4 = '|SYS|LINES|SHORTINT|SMALLINT|CARDINAL|LONGWORD|EXTENDED|COMP|SOUND|NOSOUND|EXCLUDE|INCLUDE|SEEKEOF|SEEKEOLN|FLUSH|TRUNCATE|DOSERROR|EXEC|FINDFIRST|FINDNEXT|SEARCHREC|DATETIME|PACKTIME|UNPACKTIME|ANYFILE|ARCHIVE|DIRECTORY|EXCEPTION|SHORTSTRING|';
  { fonctions de Pascal/4 traduites vers le runtime }
  P4Fn = '|TODAY|NOW|UPPER|LOWER|TRIM|ADDMONTHS|YEAR|MONTH|DAY|DAYOFWEEK|MAKEDATE|DATESTR|TIMESTR|STRTODATE|STRTOTIME|DECSTR|MATCH|PADR|PADL|CURRENTTIME|ISLEAP|DAYSINMONTH|INTSTR|REPEATSTR|DATETIMESTR|';

Function InList(L, U : String) : Boolean;
Begin
  InList := Pos('|' + U + '|', L) > 0;
End;

{ meme chose, la liste lue par adresse (listes Stops des instructions) }
Function InListV(Var L : String; U : String) : Boolean;
Begin
  InListV := Pos('|' + U + '|', L) > 0;
End;

{ Demande 363 : les mots de Builtin1 a Builtin4 et de P4Fn sont ranges une
  fois pour toutes dans une table de hachage. IsBuiltin recopiait les cinq
  listes (plus de 1 000 caracteres) et les parcourait par Pos a chaque
  identificateur d'une expression. }
Const
  MaxBI = 512;              { puissance de 2, plus du double des 157 mots }

Var
  BIKey : Array[0..MaxBI - 1] Of String[15];
  BIUsed : Array[0..MaxBI - 1] Of Boolean;
  BIReady : Boolean;

Function BIHash(Var U : String) : LongInt;
Var I, H : LongInt;
Begin
  H := 0;
  For I := 1 To Length(U) Do H := (H * 31 + Ord(U[I])) And (MaxBI - 1);
  BIHash := H;
End;

Procedure BIAddList(L : String);
Var I, J, H : LongInt; W : String;
Begin
  I := 1;
  While I <= Length(L) Do
  Begin
    If L[I] = '|' Then Begin Inc(I); Continue; End;
    J := I;
    While (J <= Length(L)) And (L[J] <> '|') Do Inc(J);
    W := Copy(L, I, J - I);
    H := BIHash(W);
    While BIUsed[H] And (BIKey[H] <> W) Do H := (H + 1) And (MaxBI - 1);
    BIUsed[H] := True; BIKey[H] := W;
    I := J;
  End;
End;

Function IsBuiltin(U : String) : Boolean;
Var H : LongInt;
Begin
  If Not BIReady Then
  Begin
    FillChar(BIUsed, SizeOf(BIUsed), 0);
    BIAddList(Builtin1); BIAddList(Builtin2); BIAddList(Builtin3); BIAddList(Builtin4);
    BIAddList(P4Fn);
    BIReady := True;
  End;
  IsBuiltin := True;
  If (Length(U) > 0) And (Length(U) <= 15) Then
  Begin
    H := BIHash(U);
    While BIUsed[H] Do
    Begin
      If BIKey[H] = U Then Exit;
      H := (H + 1) And (MaxBI - 1);
    End;
  End;
  IsBuiltin := Copy(U, 1, 2) = 'P4';
End;

Function IsOpWord(U : String) : Boolean;
Begin
  IsOpWord := (U = 'AND') Or (U = 'OR') Or (U = 'NOT') Or (U = 'DIV') Or (U = 'MOD') Or
              (U = 'IN') Or (U = 'XOR') Or (U = 'SHL') Or (U = 'SHR') Or (U = 'IS') Or (U = 'AS');
End;

{ ======================= designateurs ======================= }
{ <FS> en position I ? }
Function IsFS(I : LongInt) : Boolean;
Var S : LongInt;
Begin
  IsFS := False;
  If Not IsSC(I, '<') Then Exit;
  If TK(I + 1) <> tkId Then Exit;
  If Not IsSC(I + 2, '>') Then Exit;
  If Toks^[I + 1].Sp Or Toks^[I + 2].Sp Then Exit;
  S := FindSym(TU(I + 1));
  IsFS := (S > 0) And (Syms^[S].K = skFS);
End;

{ position apres la parenthese ou le crochet fermant de I }
Function MatchClose(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  While TK(I) <> tkEOF Do
  Begin
    If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D)
    Else If IsSC(I, ')') Or IsSC(I, ']') Then
    Begin
      Dec(D);
      If D = 0 Then Begin MatchClose := I + 1; Exit; End;
    End;
    Inc(I);
  End;
  MatchClose := I;
End;

{ fin d'un designateur commencant en I (variable, champ, indice, ^, appel) }
Function DesigEnd(I : LongInt) : LongInt;
Begin
  If IsFS(I) Then I := I + 3
  Else If TK(I) = tkId Then Inc(I)
  Else Begin DesigEnd := I; Exit; End;
  While True Do
  Begin
    If IsSC(I, '.') And (TK(I + 1) = tkId) Then I := I + 2
    Else If IsSC(I, '[') Then I := MatchClose(I)
    Else If IsSC(I, '^') Then Inc(I)
    Else If IsSC(I, '(') And Not Toks^[I].Sp Then I := MatchClose(I)
    Else Break;
  End;
  DesigEnd := I;
End;

Function SysFieldTI(U : String) : LongInt;
Begin
  If U = 'DATE' Then SysFieldTI := tiDate
  Else If U = 'TIME' Then SysFieldTI := tiTime
  Else If (U = 'USERNAME') Or (U = 'LANGUAGE') Or (U = 'CLIENTID') Or (U = 'UCOMMAND') Or
          (U = 'LISTLINE') Or (U = 'PROGNAME') Or (U = 'MESSAGE') Or (U = 'FIELD') Then SysFieldTI := tiStr
  Else If U = 'MSGTYPE' Then SysFieldTI := tiChar
  Else If U = 'BATCHMODE' Then SysFieldTI := tiBool
  Else SysFieldTI := tiInt;
End;

{ type du designateur [A, B) ; 0 si inconnu }
Function DesigTI(A, B : LongInt) : LongInt;
Var I, T, S, F : LongInt; U : String;
Begin
  DesigTI := 0;
  I := A; T := 0;
  If IsFS(I) Then
  Begin
    S := FindSym(TU(I + 1)); T := Syms^[S].TI; I := I + 3;
  End
  Else If TK(I) = tkId Then
  Begin
    U := TU(I);
    If (U = 'SYS') And (FindSym(U) = 0) Then
    Begin
      If IsSC(I + 1, '.') And (I + 3 = B) Then DesigTI := SysFieldTI(TU(I + 2));
      Exit;
    End;
    T := WithField(U);
    If T = 0 Then
    Begin
      S := FindSym(U);
      If S = 0 Then
      Begin
        If (U = 'TODAY') Then T := tiDate
        Else If (U = 'NOW') Then T := tiDTime;
        If (T > 0) And (I + 1 = B) Then DesigTI := T;
        Exit;
      End;
      T := Syms^[S].TI;
      If (Syms^[S].K = skProc) Or (Syms^[S].K = skType) Then Exit;
    End;
    Inc(I);
  End
  Else Exit;
  While (I < B) And (T > 0) Do
  Begin
    If IsSC(I, '.') And (TK(I + 1) = tkId) Then
    Begin
      If TICat(T) = ctRec Then
      Begin
        F := FindFld(TIs^[T].Rec, TU(I + 1));
        If F = 0 Then Exit;
        T := Flds^[F].TI;
      End
      Else If (TICat(T) = ctTab) And ((TU(I + 1) = 'COUNT') Or (TU(I + 1) = 'KIND')) Then T := tiInt
      Else If (TICat(T) = ctSel) And (TU(I + 1) = 'COUNT') Then T := tiInt
      Else Exit;
      I := I + 2;
    End
    Else If IsSC(I, '[') Then
    Begin
      If (TICat(T) = ctArr) Or (TICat(T) = ctTab) Then T := TIs^[T].Elem
      Else If TIBk(T) = bkStr Then T := tiChar
      Else Exit;
      I := MatchClose(I);
    End
    Else If IsSC(I, '^') Then
    Begin
      If TICat(T) = ctPtr Then T := TIs^[T].Elem Else Exit;
      Inc(I);
    End
    Else If IsSC(I, '(') Then
    Begin
      I := MatchClose(I);   { appel de fonction : type du resultat }
    End
    Else Exit;
  End;
  If I = B Then DesigTI := T;
End;

Function IsDesig(A, B : LongInt) : Boolean;
Begin
  IsDesig := (B > A) And (DesigEnd(A) = B) And (TK(A) = tkId) Or IsFS(A) And (DesigEnd(A) = B);
End;

{ type d'une expression : designateur, litteral ; 0 si inconnu }
Function ExprTI(A, B : LongInt) : LongInt;
Var I, D, T : LongInt; U : String;
Begin
  ExprTI := 0;
  If B <= A Then Exit;
  If B = A + 1 Then
  Begin
    If TK(A) = tkStr Then
    Begin
      If Length(StrVal(TT(A))) = 1 Then ExprTI := tiChar Else ExprTI := tiStr;
      Exit;
    End;
    If TK(A) = tkNum Then
    Begin
      If (Pos('.', TT(A)) > 0) Or (Pos('E', Up(TT(A))) > 0) And (TT(A)[1] <> '$') Then ExprTI := tiReal
      Else ExprTI := tiInt;
      Exit;
    End;
    If IsW(A, 'TRUE') Or IsW(A, 'FALSE') Then Begin ExprTI := tiBool; Exit; End;
  End;
  If (IsSC(A, '-') Or IsSC(A, '+')) And (B = A + 2) And (TK(A + 1) = tkNum) Then
  Begin
    ExprTI := ExprTI(A + 1, B); Exit;
  End;
  If IsDesig(A, B) Then Begin ExprTI := DesigTI(A, B); Exit; End;
  { expression : relation -> booleen ; sinon type du premier designateur }
  D := 0; T := 0;
  I := A;
  While I < B Do
  Begin
    If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D)
    Else If IsSC(I, ')') Or IsSC(I, ']') Then Dec(D)
    Else If D = 0 Then
    Begin
      If IsSC(I, '=') Or IsS(I, '<>') Or IsS(I, '<=') Or IsS(I, '>=') Or
         (IsSC(I, '<') And Not IsFS(I)) Or (IsSC(I, '>') And Not IsFS(I - 2)) Then Begin ExprTI := tiBool; Exit; End;
      U := TU(I);
      If (U = 'AND') Or (U = 'OR') Or (U = 'NOT') Or (U = 'IN') Then Begin ExprTI := tiBool; Exit; End;
      If (U = 'DIV') Or (U = 'MOD') Then T := tiInt;
      If IsSC(I, '/') And (T = 0) Then T := tiReal;
      If (TK(I) = tkStr) And (T = 0) Then T := tiStr;
    End;
    Inc(I);
  End;
  If T <> 0 Then Begin ExprTI := T; Exit; End;
  I := A;
  While I < B Do
  Begin
    If (TK(I) = tkId) Or IsFS(I) Then
    Begin
      D := DesigEnd(I);
      T := DesigTI(I, D);
      If (T > 0) And (TIBk(T) <> bkDate) Then Begin ExprTI := T; Exit; End;
      If T > 0 Then Begin ExprTI := tiInt; Exit; End;
      I := D;
    End
    Else Inc(I);
  End;
End;

{ ======================= fin d'une expression ======================= }
{ arret a profondeur 0 : ; THEN DO OF TO DOWNTO ELSE END UNTIL EXCEPT FINALLY := , : ..
  ) ], les mots de Stops ('|MOT|...|'), et deux operandes juxtaposes }
Function ExprEnd(I : LongInt; Stops : String) : LongInt;
Var D : LongInt; Prev : Boolean; U, S : String;
Begin
  D := 0; Prev := False;
  While TK(I) <> tkEOF Do
  Begin
    If D = 0 Then
    Begin
      S := TT(I);
      If TK(I) = tkSym Then
      Begin
        If (S = ';') Or (S = ':=') Or (S = ',') Or (S = ':') Or (S = '..') Or (S = ')') Or (S = ']') Or
           (S = '+=') Or (S = '-=') Then Break;
        If (S = '=') And (Pos('|=|', Stops) > 0) Then Break;
      End;
      If TK(I) = tkId Then
      Begin
        U := TU(I);
        If (U = 'THEN') Or (U = 'DO') Or (U = 'OF') Or (U = 'TO') Or (U = 'DOWNTO') Or (U = 'ELSE') Or
           (U = 'END') Or (U = 'UNTIL') Or (U = 'EXCEPT') Or (U = 'FINALLY') Then Break;
        If InListV(Stops, U) Then Break;
        If Prev And Not IsOpWord(U) Then Break;
      End;
      If Prev And ((TK(I) = tkNum) Or (TK(I) = tkStr)) Then Break;
      If Prev And IsFS(I) Then Break;
    End;
    If IsFS(I) Then Begin I := I + 3; Prev := True; Continue; End;
    If IsSC(I, '(') Or IsSC(I, '[') Then
    Begin
      If D = 0 Then
      Begin
        I := MatchClose(I); Prev := True; Continue;
      End;
      Inc(D);
    End
    Else If IsSC(I, ')') Or IsSC(I, ']') Then
    Begin
      If D = 0 Then Break;
      Dec(D);
    End;
    If D = 0 Then
      Prev := (TK(I) = tkNum) Or (TK(I) = tkStr) Or IsSC(I, '^') Or
              ((TK(I) = tkId) And Not IsOpWord(TU(I)))
    Else Prev := False;
    Inc(I);
  End;
  ExprEnd := I;
End;

{ ======================= traduction d'une expression ======================= }
Function TrExpr(A, B : LongInt) : String; Forward;

{ conversion d'une valeur en texte (parametres, cles, SELECT-OPTIONS) }
Function TxtOf(E : String; T : LongInt) : String;
Begin
  Case TIBk(T) Of
    bkStr : TxtOf := E;
    bkChar : TxtOf := '(' + E + ')';
    bkInt, bkUInt : TxtOf := 'P4IntStr(' + E + ')';
    bkReal : TxtOf := 'P4NumTxt(' + E + ', 6)';
    bkDec, bkCur, bkQty : TxtOf := 'P4NumTxt(' + E + ', ' + IStr(TIs^[T].Dec) + ')';
    bkDate : TxtOf := 'P4DateStr(' + E + ')';
    bkTime : TxtOf := 'P4TimeStr(' + E + ')';
    bkDTime, bkTStamp : TxtOf := 'P4DTStr(' + E + ')';
    bkBool : TxtOf := 'P4BoolTxt(' + E + ')';
  Else
    TxtOf := E;
  End;
End;

{ conversion d'un texte vers une valeur du type T }
Function FromTxt(E : String; T : LongInt) : String;
Begin
  Case TIBk(T) Of
    bkStr : FromTxt := E;
    bkChar : FromTxt := 'P4FirstCh(' + E + ')';
    bkInt, bkUInt : FromTxt := 'Round(P4StrToReal(' + E + ', P4OkDummy))';
    bkReal, bkDec, bkCur, bkQty : FromTxt := 'P4StrToReal(' + E + ', P4OkDummy)';
    bkDate : FromTxt := 'P4StrToDate(' + E + ')';
    bkTime : FromTxt := 'P4StrToTime(' + E + ')';
    bkDTime, bkTStamp : FromTxt := 'P4StrToDT(' + E + ')';
    bkBool : FromTxt := 'P4TxtBool(' + E + ')';
  Else
    FromTxt := E;
  End;
End;

{ nom Pascal d'une fonction de Pascal/4 (0 si ce n'en est pas une) }
Function MapFn(U : String) : String;
Begin
  MapFn := '';
  If U = 'TODAY' Then MapFn := 'Sys.Date'
  Else If U = 'NOW' Then MapFn := 'P4Now'
  Else If U = 'CURRENTTIME' Then MapFn := 'P4CurTime'
  Else If U = 'UPPER' Then MapFn := 'P4Up'
  Else If U = 'LOWER' Then MapFn := 'P4Lower'
  Else If U = 'TRIM' Then MapFn := 'P4Trim'
  Else If U = 'ADDMONTHS' Then MapFn := 'P4AddMonths'
  Else If U = 'YEAR' Then MapFn := 'P4Year'
  Else If U = 'MONTH' Then MapFn := 'P4Month'
  Else If U = 'DAY' Then MapFn := 'P4Day'
  Else If U = 'DAYOFWEEK' Then MapFn := 'P4DayOfWeek'
  Else If U = 'MAKEDATE' Then MapFn := 'P4MakeDate'
  Else If U = 'DATESTR' Then MapFn := 'P4DateStr'
  Else If U = 'TIMESTR' Then MapFn := 'P4TimeStr'
  Else If U = 'DATETIMESTR' Then MapFn := 'P4DTStr'
  Else If U = 'STRTODATE' Then MapFn := 'P4StrToDate'
  Else If U = 'STRTOTIME' Then MapFn := 'P4StrToTime'
  Else If U = 'DECSTR' Then MapFn := 'P4DecStr'
  Else If U = 'MATCH' Then MapFn := 'P4Match'
  Else If U = 'PADR' Then MapFn := 'P4PadR'
  Else If U = 'PADL' Then MapFn := 'P4PadL'
  Else If U = 'ISLEAP' Then MapFn := 'P4IsLeap'
  Else If U = 'DAYSINMONTH' Then MapFn := 'P4DaysInMonth'
  Else If U = 'INTSTR' Then MapFn := 'P4IntStr'
  Else If U = 'REPEATSTR' Then MapFn := 'P4Repeat';
End;

{ separateur entre deux morceaux traduits }
Function Glue(R, S : String; Sp : Boolean) : String;
Begin
  If (R <> '') And (S <> '') And (Sp Or (IsIdCh(R[Length(R)]) And IsIdCh(S[1]))) Then Glue := R + ' ' + S
  Else Glue := R + S;
End;

{ debut de l'operande gauche d'un "X In S" (S = SELECT-OPTIONS) se terminant avant K }
Function LeftStart(A, K : LongInt) : LongInt;
Var I, D : LongInt; U : String;
Begin
  I := K - 1; D := 0;
  While I >= A Do
  Begin
    If IsSC(I, ')') Or IsSC(I, ']') Then Inc(D)
    Else If IsSC(I, '(') Or IsSC(I, '[') Then
    Begin
      If D = 0 Then Break;
      Dec(D);
    End
    Else If D = 0 Then
    Begin
      U := TU(I);
      If IsSC(I, ',') Or IsSC(I, '=') Or IsS(I, '<>') Or IsS(I, '<=') Or IsS(I, '>=') Or
         (U = 'AND') Or (U = 'OR') Or (U = 'NOT') Or (U = 'XOR') Then Break;
      If (IsSC(I, '<') Or IsSC(I, '>')) And Not IsFS(I) And Not IsFS(I - 2) Then Break;
    End;
    Dec(I);
  End;
  LeftStart := I + 1;
End;

Function IsSelVar(I : LongInt) : Boolean;
Var S : LongInt;
Begin
  IsSelVar := False;
  If TK(I) <> tkId Then Exit;
  S := FindSym(TU(I));
  If S = 0 Then Exit;
  IsSelVar := TICat(Syms^[S].TI) = ctSel;
End;

Function IsTabVar(I : LongInt) : Boolean;
Var S, E : LongInt;
Begin
  IsTabVar := False;
  If (TK(I) <> tkId) And Not IsFS(I) Then Exit;
  E := DesigEnd(I);
  S := DesigTI(I, E);
  IsTabVar := TICat(S) = ctTab;
End;

Function TrExpr(A, B : LongInt) : String;
Var R, S, U, M : String; I, J, K, Sy, T, D, L : LongInt; Sp, Dot : Boolean;
Begin
  { X In SelOpt -> P4SelHas(SelOpt, texte de X) }
  D := 0; I := A;
  While I < B Do
  Begin
    If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D)
    Else If IsSC(I, ')') Or IsSC(I, ']') Then Dec(D)
    Else If (D = 0) And IsW(I, 'IN') And IsSelVar(I + 1) And
            ((I + 2 = B) Or Not (IsSC(I + 2, '.') Or IsSC(I + 2, '['))) Then
    Begin
      L := LeftStart(A, I);
      R := '';
      If L > A Then R := TrExpr(A, L) + ' ';
      S := TrExpr(L, I);
      T := ExprTI(L, I);
      R := R + 'P4SelHas(' + TT(I + 1) + ', ' + TxtOf(S, T) + ')';
      If I + 2 < B Then R := R + ' ' + TrExpr(I + 2, B);
      TrExpr := R;
      Exit;
    End;
    Inc(I);
  End;
  R := ''; I := A; Dot := False;
  While I < B Do
  Begin
    Sp := Toks^[I].Sp And (I > A);
    { agregats de rapport }
    If AggOn Then
    Begin
      K := 0;
      For J := 1 To NAgg Do If AggA[J] = I Then K := J;
      If K > 0 Then
      Begin
        If AggKind[K] = 3 Then S := 'P4Avg(' + AggVar[K] + 'S, ' + AggVar[K] + 'N)'
        Else S := AggVar[K];
        R := Glue(R, S, Sp); I := AggB[K]; Dot := False; Continue;
      End;
    End;
    If IsFS(I) Then
    Begin
      R := Glue(R, 'P4FS_' + TT(I + 1) + '^', Sp);
      I := I + 3; Dot := False; Continue;
    End;
    Case TK(I) Of
      tkStr, tkNum, tkDir :
        Begin
          R := Glue(R, TT(I), Sp); Inc(I); Dot := False;
        End;
      tkSym :
        Begin
          S := TT(I);
          If (S = '(') Or (S = '[') Then
          Begin
            J := MatchClose(I);
            If J > B Then J := B;
            If S = '(' Then M := ')' Else M := ']';
            If IsS(J - 1, M) Then R := Glue(R, S + TrExpr(I + 1, J - 1) + M, Sp)
            Else R := Glue(R, S + TrExpr(I + 1, J), Sp);
            I := J; Dot := False;
          End
          Else
          Begin
            If (S = '=') Or (S = '<>') Or (S = '<=') Or (S = '>=') Or (S = '<') Or (S = '>') Or
               (S = '+') Or (S = '*') Or (S = '/') Then R := R + ' ' + S + ' '
            Else If S = ',' Then R := R + ', '
            Else If (S = '-') And (R <> '') And (R[Length(R)] <> '(') And (R[Length(R)] <> ' ') Then R := R + ' - '
            Else R := R + S;
            Dot := S = '.';
            Inc(I);
          End;
        End;
      tkId :
        Begin
          U := TU(I);
          If Dot Then
          Begin
            R := R + TT(I); Inc(I); Dot := False; Continue;
          End;
          Sy := FindSym(U);
          If (Sy = 0) And (WithField(U) = 0) Then
          Begin
            M := MapFn(U);
            If M <> '' Then
            Begin
              R := Glue(R, M, Sp); Inc(I); Continue;
            End;
            If (U = 'ROUND') And IsSC(I + 1, '(') Then
            Begin
              { Round(x, n) : arrondi decimal }
              J := MatchClose(I + 1); K := I + 2; D := 0;
              While K < J - 1 Do
              Begin
                If IsSC(K, '(') Or IsSC(K, '[') Then Inc(D)
                Else If IsSC(K, ')') Or IsSC(K, ']') Then Dec(D)
                Else If (D = 0) And IsSC(K, ',') Then Break;
                Inc(K);
              End;
              If K < J - 1 Then
              Begin
                R := Glue(R, 'P4Round(' + TrExpr(I + 2, K) + ', ' + TrExpr(K + 1, J - 1) + ')', Sp);
                I := J; Continue;
              End;
            End;
            If (U = 'ASSIGNED') And IsSC(I + 1, '(') And IsFS(I + 2) And IsSC(I + 5, ')') Then
            Begin
              R := Glue(R, '(P4FS_' + TT(I + 3) + ' <> Nil)', Sp);
              I := I + 6; Continue;
            End;
            If (U = 'OUTPUT') Then Begin R := Glue(R, 'P4Out', Sp); Inc(I); Continue; End;
            If Not IsBuiltin(U) And Not IsOpWord(U) Then
            Begin
              If OptUnkWarn Then WarnAt(I, 'identificateur inconnu : ' + TT(I))
              Else ErrAt(I, 'identificateur inconnu : ' + TT(I));
            End;
            R := Glue(R, TT(I), Sp); Inc(I); Continue;
          End;
          { table [i] -> ligne }
          If (Sy > 0) And (TICat(Syms^[Sy].TI) = ctTab) And IsSC(I + 1, '[') Then
          Begin
            T := Syms^[Sy].TI;
            J := MatchClose(I + 1);
            R := Glue(R, PtrTypeOf(TIs^[T].Elem) + '(P4Row(' + TT(I) + ', ' + TrExpr(I + 2, J - 1) + '))^', Sp);
            I := J; Continue;
          End;
          { ecran ou rapport appele dans une expression : non }
          If (Sy > 0) And (Syms^[Sy].K = skReport) Then ErrAt(I, 'un rapport n''est pas une valeur : ' + TT(I));
          R := Glue(R, TT(I), Sp); Inc(I);
        End;
    Else
      Inc(I);
    End;
  End;
  If Length(R) > 250 Then ErrAt(A, 'expression trop longue apr'#138's traduction (la d'#130'couper)');
  TrExpr := R;
End;

{ expression qui commence en P, jusqu'a l'arret ; P avance }
Function ParseExpr(Stops : String) : String;
Var A : LongInt;
Begin
  A := P;
  P := ExprEnd(P, Stops);
  If P = A Then
  Begin
    Err('expression attendue au lieu de "' + TT(P) + '"');
    ParseExpr := '0';
    Exit;
  End;
  ParseExpr := TrExpr(A, P);
End;

{ texte d'une valeur litterale (DEFAULT, RANGE, VALUES...) de [A, B) }
Function LitText(A, B : LongInt) : String;
Var S : String; Sy : LongInt;
Begin
  S := '';
  If B <= A Then Begin LitText := ''; Exit; End;
  If (B = A + 1) And (TK(A) = tkStr) Then S := StrVal(TT(A))
  Else If (B = A + 1) And (TK(A) = tkNum) Then S := TT(A)
  Else If (B = A + 2) And IsSC(A, '-') And (TK(A + 1) = tkNum) Then S := '-' + TT(A + 1)
  Else If (B = A + 1) And (TK(A) = tkId) Then
  Begin
    Sy := FindSym(TU(A));
    If (Sy > 0) And (Syms^[Sy].K = skConst) And (Syms^[Sy].Extra2 > Syms^[Sy].Extra) Then
      S := LitText(Syms^[Sy].Extra, Syms^[Sy].Extra2)
    Else S := Up(TT(A));
  End
  Else
  Begin
    S := '';
    While A < B Do Begin S := S + TT(A); Inc(A); End;
  End;
  LitText := S;
End;


{ ======================= instructions ======================= }
Procedure TrStmt; Forward;
Procedure TrStmtList(Stops : String); Forward;

Procedure AppendSemi;
Var S : String;
Begin
  If NOut < 1 Then Exit;
  S := OutL^[NOut]^;
  FreeStr(OutL^[NOut]);
  OutL^[NOut] := NewStr(S + ';');
End;

Procedure EBegin;
Begin
  Emit('Begin'); Inc(Indent);
End;

Procedure EEnd;
Begin
  Dec(Indent); Emit('End');
End;

{ instruction emise ; terminee par ';' (dans un bloc Begin...End) }
Procedure ES(S : String);
Begin
  Emit(S + ';');
End;

Procedure SkipToSemi;
Var D : LongInt;
Begin
  D := 0;
  While Not AtEnd Do
  Begin
    If (D = 0) And IsSC(P, ';') Then Exit;
    If IsW(P, 'BEGIN') Or IsW(P, 'CASE') Or IsW(P, 'TRY') Or IsW(P, 'RECORD') Then Inc(D);
    If IsW(P, 'END') Then
    Begin
      If D = 0 Then Exit;
      Dec(D);
    End;
    Inc(P);
  End;
End;

Function StopHere(Stops : String) : Boolean;
Begin
  StopHere := (TK(P) = tkId) And (InListV(Stops, TU(P)) Or (TU(P) = 'END')) And Not IsUserSym(TU(P));
End;

{ instruction subordonnee (apres THEN, ELSE, DO) }
Procedure TrSub;
Begin
  If IsSC(P, ';') Or IsW(P, 'ELSE') Or IsW(P, 'END') Then Exit;
  TrStmt;
End;

{ ---- designateurs ---- }
Var DA, DB : LongInt;   { dernier designateur lu }

Function ParseDesig : String;
Begin
  DA := P;
  P := DesigEnd(P);
  If P = DA Then
  Begin
    Err('variable attendue au lieu de "' + TT(P) + '"');
    Inc(P);
    ParseDesig := 'P4Erreur';
    Exit;
  End;
  DB := P;
  ParseDesig := TrExpr(DA, DB);
End;

{ table interne : designateur + controle }
Var TabTI : LongInt;

Function ParseTab : String;
Var S : String;
Begin
  S := ParseDesig;
  TabTI := DesigTI(DA, DB);
  If TICat(TabTI) <> ctTab Then
  Begin
    ErrAt(DA, 'table interne attendue : ' + TT(DA));
    TabTI := 0;
  End;
  ParseTab := S;
End;

Function RowTI(T : LongInt) : LongInt;
Begin
  If TICat(T) = ctTab Then RowTI := TIs^[T].Elem Else RowTI := 0;
End;

Function RowPas(T : LongInt) : String;
Begin
  RowPas := TIPas(RowTI(T));
End;

{ adresse d'une zone de travail : designateur ou valeur copiee dans un temporaire }
Function WorkAddr(Stops : String; RT : LongInt) : String;
Var A, B : LongInt; S, Tm : String;
Begin
  A := P;
  B := ExprEnd(P, Stops);
  If B = A Then Begin Err('zone de travail attendue'); WorkAddr := 'Nil'; Exit; End;
  P := B;
  If IsDesig(A, B) And (DesigTI(A, B) <> 0) Then
  Begin
    WorkAddr := '@' + TrExpr(A, B);
    Exit;
  End;
  S := TrExpr(A, B);
  Tm := NewTemp(TIPas(RT));
  ES(Tm + ' := ' + S);
  WorkAddr := '@' + Tm;
End;

{ indice d'un champ dans un enregistrement (1 = premier), 0 si absent }
Function FieldIndex(T : LongInt; U : String) : LongInt;
Var R, F : LongInt;
Begin
  FieldIndex := 0;
  If TICat(T) <> ctRec Then Exit;
  R := TIs^[T].Rec;
  F := FindFld(R, U);
  If F > 0 Then FieldIndex := F - Recs[R].First + 1;
End;

{ code d'un champ dans une cle : '#n' (+128 = decroissant) }
Function SpecChr(N : LongInt) : String;
Begin
  SpecChr := '#' + IStr(N);
End;

{ liste de champs (cle) : noms separes par des virgules -> '#1#3' }
Function KeySpecText(T : LongInt; L : String) : String;
Var S, N : String; K : LongInt;
Begin
  S := '';
  If TICat(T) <> ctRec Then
  Begin
    KeySpecText := '#0'; Exit;
  End;
  L := L + ',';
  While L <> '' Do
  Begin
    N := Up(Copy(L, 1, Pos(',', L) - 1));
    Delete(L, 1, Pos(',', L));
    If N = '' Then Continue;
    K := FieldIndex(T, N);
    If K = 0 Then Err('champ inconnu dans la cl'#130' : ' + N)
    Else S := S + SpecChr(K);
  End;
  If S = '' Then S := '''''';
  KeySpecText := S;
End;

{ ---- contexte des boucles ---- }
Function InLoop : Boolean;
Begin
  InLoop := NLoop > 0;
End;

{ boucle LOOP AT sur la table E (texte) en cours, la plus interieure }
Function LoopOf(E : String) : LongInt;
Var I : LongInt;
Begin
  LoopOf := 0;
  For I := NLoop DownTo 1 Do
    If Not Loops[I].IsSel And (Up(Loops[I].Tab) = Up(E)) Then Begin LoopOf := I; Exit; End;
End;

{ ---- WriteLn / Write ---- }
Function FmtArg(A, B : LongInt) : String;
Var C1, C2, D, I, T : LongInt; E, W, Dd : String;
Begin
  C1 := 0; C2 := 0; D := 0;
  For I := A To B - 1 Do
  Begin
    If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D)
    Else If IsSC(I, ')') Or IsSC(I, ']') Then Dec(D)
    Else If (D = 0) And IsSC(I, ':') Then
    Begin
      If C1 = 0 Then C1 := I Else If C2 = 0 Then C2 := I;
    End;
  End;
  W := ''; Dd := '';
  If C1 > 0 Then
  Begin
    If C2 > 0 Then Begin W := TrExpr(C1 + 1, C2); Dd := TrExpr(C2 + 1, B); End
    Else W := TrExpr(C1 + 1, B);
    B := C1;
  End;
  E := TrExpr(A, B);
  T := ExprTI(A, B);
  If Not IsDesig(A, B) And Not ((B = A + 1) And (TK(A) = tkId)) Then T := 0;
  If Dd = '' Then
    Case TIBk(T) Of
      bkDec : E := 'P4DecStr(' + E + ', ' + IStr(TIs^[T].Dec) + ')';
      bkCur : E := 'P4CurStr(' + E + ', ' + Quote(TIs^[T].Unit_) + ')';
      bkQty : E := 'P4QtyStr(' + E + ', ' + IStr(TIs^[T].Dec) + ', ' + Quote(TIs^[T].Unit_) + ')';
      bkDate : E := 'P4DateStr(' + E + ')';
      bkTime : E := 'P4TimeStr(' + E + ')';
      bkDTime, bkTStamp : E := 'P4DTStr(' + E + ')';
      bkBool : E := 'P4BoolTxt(' + E + ')';
    End;
  If TICat(T) In [ctRec, ctTab, ctSel] Then ErrAt(A, 'valeur non affichable (enregistrement ou table)');
  If W <> '' Then E := E + ':' + W;
  If Dd <> '' Then E := E + ':' + Dd;
  FmtArg := E;
End;

Procedure StWrite;
Var Ln, IsFile : Boolean; A, I, D, St, T : LongInt; S : String;
Begin
  Ln := TU(P) = 'WRITELN';
  S := TT(P);
  Inc(P);
  If Not IsSC(P, '(') Then
  Begin
    If Ln Then Emit('Begin P4BL; WriteLn(P4Out); P4AL End');
    Exit;
  End;
  A := P + 1;
  P := MatchClose(P);
  { premier argument : fichier ? }
  I := A; D := 0;
  While (I < P - 1) And Not ((D = 0) And IsSC(I, ',')) Do
  Begin
    If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D) Else If IsSC(I, ')') Or IsSC(I, ']') Then Dec(D);
    Inc(I);
  End;
  IsFile := False;
  If IsDesig(A, I) Then
  Begin
    T := DesigTI(A, I);
    IsFile := TICat(T) = ctFile;
  End;
  If IsW(A, 'OUTPUT') And (I = A + 1) Then Begin IsFile := False; A := I + 1; End;
  If IsFile Then
  Begin
    Emit(S + '(' + TrExpr(A, P - 1) + ')');
    Exit;
  End;
  EBegin;
  ES('P4BL');
  St := A; D := 0; I := A;
  While I <= P - 1 Do
  Begin
    If (I = P - 1) Or ((D = 0) And IsSC(I, ',')) Then
    Begin
      If I > St Then ES('Write(P4Out, ' + FmtArg(St, I) + ')');
      St := I + 1;
    End
    Else If IsSC(I, '(') Or IsSC(I, '[') Then Inc(D)
    Else If IsSC(I, ')') Or IsSC(I, ']') Then Dec(D);
    Inc(I);
  End;
  If Ln Then Begin ES('WriteLn(P4Out)'); ES('P4AL'); End;
  EEnd;
End;

{ ---- affectation, appel ---- }
Procedure StAssign;
Var A, B, C, T, VT, Sy : LongInt; L, R, Op : String;
Begin
  A := P;
  B := DesigEnd(P);
  If B = A Then
  Begin
    Err('instruction inconnue : "' + TT(P) + '"');
    SkipToSemi; Exit;
  End;
  P := B;
  If Not (IsS(P, ':=') Or IsS(P, '+=') Or IsS(P, '-=')) Then
  Begin
    { appel de procedure }
    Sy := 0;
    If TK(A) = tkId Then Sy := FindSym(TU(A));
    If (Sy > 0) And (B = A + 1) And (Syms^[Sy].K = skReport) Then Begin Emit(Syms^[Sy].Orig); Exit; End;
    If (Sy > 0) And (B = A + 1) And (Syms^[Sy].K = skScreen) Then Begin Emit('P4Scr_' + Syms^[Sy].Orig); Exit; End;
    If (Sy > 0) And (Syms^[Sy].K In [skVar, skConst, skType]) And (B = DesigEnd(A)) And
       Not ((Sy > 0) And (TICat(Syms^[Sy].TI) = ctPtr)) And (TK(B - 1) <> tkSym) Then
      ErrAt(A, 'instruction attendue : ' + TT(A) + ' n''est pas une proc'#130'dure');
    Emit(TrExpr(A, B));
    Exit;
  End;
  Op := TT(P);
  Inc(P);
  C := P;
  P := ExprEnd(P, '');
  If P = C Then Begin Err('expression attendue apr'#138's ' + Op); Exit; End;
  L := TrExpr(A, B);
  R := TrExpr(C, P);
  T := DesigTI(A, B);
  VT := ExprTI(C, P);
  If Op = '+=' Then R := L + ' + (' + R + ')'
  Else If Op = '-=' Then R := L + ' - (' + R + ')';
  If TICat(T) = ctTab Then
  Begin
    If (TICat(VT) = ctTab) And IsDesig(C, P) Then Emit('P4TabCopy(' + L + ', ' + R + ')')
    Else ErrAt(A, 'affectation d''une table : table interne attendue');
    Exit;
  End;
  If TICat(T) = ctSel Then
  Begin
    If (TICat(VT) = ctSel) Then Emit(L + ' := ' + R) Else ErrAt(A, 'affectation d''un SELECTOPTIONS');
    Exit;
  End;
  Case TIBk(T) Of
    bkDec, bkCur, bkQty : R := 'P4Round(' + R + ', ' + IStr(TIs^[T].Dec) + ')';
    bkDate : If (P = C + 1) And (TK(C) = tkStr) Then R := 'P4StrToDate(' + R + ')';
    bkTime : If (P = C + 1) And (TK(C) = tkStr) Then R := 'P4StrToTime(' + R + ')';
    bkDTime, bkTStamp : If (P = C + 1) And (TK(C) = tkStr) Then R := 'P4StrToDT(' + R + ')';
  End;
  If (TIBk(T) = bkStr) And (TICat(VT) = ctRec) Then ErrAt(C, 'types incompatibles');
  Emit(L + ' := ' + R);
End;

{ ======================= SQL ======================= }
Var
  SkA, SkB : Array[1..6] Of LongInt;
  NSk : LongInt;
  SqlRecs : Array[1..8] Of LongInt;
  NSqlRec : LongInt;
  SqlBuf : String;

Function SqlQ(S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '''';
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '''' Then R := R + '''';
    R := R + S[I];
  End;
  SqlQ := R + '''';
End;

Function Skipped(I : LongInt) : LongInt;
Var K : LongInt;
Begin
  Skipped := 0;
  For K := 1 To NSk Do If (I >= SkA[K]) And (I < SkB[K]) Then Skipped := SkB[K];
End;

Procedure AddSkip(A, B : LongInt);
Begin
  If NSk < 6 Then Begin Inc(NSk); SkA[NSk] := A; SkB[NSk] := B; End;
End;

Procedure SqlFlush;
Begin
  If SqlBuf <> '' Then ES('P4SqlTxt(' + Quote(SqlBuf) + ')');
  SqlBuf := '';
End;

Procedure SqlAdd(S : String; Sp : Boolean);
Begin
  If Sp And (SqlBuf <> '') And (SqlBuf[Length(SqlBuf)] <> ' ') Then SqlBuf := SqlBuf + ' ';
  If Length(SqlBuf) + Length(S) > 180 Then SqlFlush;
  If Sp And (SqlBuf = '') Then SqlBuf := ' ';
  SqlBuf := SqlBuf + S;
End;

Function IsSqlCol(U : String) : Boolean;
Var I : LongInt;
Begin
  IsSqlCol := False;
  For I := 1 To NSqlRec Do If FindFld(SqlRecs[I], U) > 0 Then Begin IsSqlCol := True; Exit; End;
End;

Procedure SqlScanTables(A, B : LongInt);
Var I, R : LongInt; U : String;
Begin
  NSqlRec := 0;
  For I := A To B - 2 Do
  Begin
    U := TU(I);
    If (U = 'FROM') Or (U = 'JOIN') Or (U = 'UPDATE') Or (U = 'INTO') Or (U = 'MODIFY') Or (U = 'INSERT') Then
      If TK(I + 1) = tkId Then
      Begin
        R := FindRec(TU(I + 1));
        If (R > 0) And (NSqlRec < 8) Then Begin Inc(NSqlRec); SqlRecs[NSqlRec] := R; End;
      End;
  End;
End;

{ appel du runtime qui ajoute une variable hote au texte SQL }
Function HostCall(E : String; T : LongInt; At : LongInt) : String;
Begin
  Case TIBk(T) Of
    bkStr : HostCall := 'P4SqlStr(' + E + ')';
    bkChar : HostCall := 'P4SqlChar(' + E + ')';
    bkInt, bkUInt : HostCall := 'P4SqlInt(' + E + ')';
    bkReal : HostCall := 'P4SqlNum(' + E + ')';
    bkDec, bkCur, bkQty : HostCall := 'P4SqlDec(' + E + ', ' + IStr(TIs^[T].Dec) + ')';
    bkDate : HostCall := 'P4SqlDate(' + E + ')';
    bkTime : HostCall := 'P4SqlTime(' + E + ')';
    bkDTime, bkTStamp : HostCall := 'P4SqlDT(' + E + ')';
    bkBool : HostCall := 'P4SqlBool(' + E + ')';
  Else
    ErrAt(At, 'variable h'#147'te de type non permis en SQL : ' + TT(At));
    HostCall := 'P4SqlStr('''')';
  End;
End;

{ texte SQL des lexemes [A, B) (sauf les zones sautees) -> P4SqlNew, P4SqlTxt... }
Procedure SqlEmit(A, B : LongInt);
Var I, J, E, Sy, T, CL, D : LongInt; U, Col : String; Host : Boolean;
Begin
  SqlScanTables(A, B);
  CL := 0; D := 0;
  ES('P4SqlNew');
  SqlBuf := '';
  I := A;
  While I < B Do
  Begin
    J := Skipped(I);
    If J > 0 Then Begin I := J; Continue; End;
    { colonne In SELECT-OPTIONS }
    If (TK(I) = tkId) And IsW(I + 1, 'IN') And IsSelVar(I + 2) Then
    Begin
      Col := TT(I);
      If IsSC(I - 1, '.') And (TK(I - 2) = tkId) Then
      Begin
        U := TT(I - 2) + '.';
        If Copy(SqlBuf, Length(SqlBuf) - Length(U) + 1, Length(U)) = U Then
          SqlBuf := Copy(SqlBuf, 1, Length(SqlBuf) - Length(U));
        Col := U + Col;
      End;
      SqlAdd('', Toks^[I].Sp);
      SqlFlush;
      ES('P4SqlSel(' + Quote(Col) + ', ' + TT(I + 2) + ')');
      I := I + 3; Continue;
    End;
    { liste de colonnes : SELECT ... FROM, INSERT INTO t ( ... ) : noms nus = colonnes }
    If IsW(I, 'SELECT') Then CL := 1
    Else If (CL = 1) And (IsW(I, 'FROM') Or IsW(I, 'INTO')) Then CL := 0
    Else If (CL = 0) And IsW(I, 'INTO') And (TK(I + 1) = tkId) And IsSC(I + 2, '(') Then Begin CL := 2; D := 0; End
    Else If CL = 2 Then
    Begin
      If IsSC(I, '(') Then Inc(D)
      Else If IsSC(I, ')') Then Begin Dec(D); If D <= 0 Then CL := 0; End;
    End;
    { variable hote :x, @x, ou variable du programme }
    Host := False;
    If (IsSC(I, ':') Or IsSC(I, '@')) And ((TK(I + 1) = tkId) Or IsFS(I + 1)) And Not Toks^[I + 1].Sp Then
    Begin
      Host := True; Inc(I);
    End
    Else If (CL = 0) And (TK(I) = tkId) And Not IsSC(I - 1, '.') And Not IsSC(I + 1, '(') Then
    Begin
      U := TU(I);
      Sy := FindSym(U);
      If (U = 'SYS') And (Sy = 0) And IsSC(I + 1, '.') Then Host := True
      Else If (Sy > 0) And (Syms^[Sy].K In [skVar, skConst, skParam, skFS]) And Not IsSqlCol(U) And
              ((TICat(Syms^[Sy].TI) = ctScalar) Or ((TICat(Syms^[Sy].TI) = ctRec) And IsSC(I + 1, '.'))) Then Host := True
      Else If (WithField(U) > 0) And Not IsSqlCol(U) Then Host := True;
    End
    Else If IsFS(I) Then Host := True;
    If Host Then
    Begin
      E := DesigEnd(I);
      T := DesigTI(I, E);
      If TICat(T) = ctRec Then
      Begin
        ErrAt(I, 'variable h'#147'te : champ attendu (' + TT(I) + '.champ)');
        I := E; Continue;
      End;
      SqlAdd('', Toks^[I - 1].Sp Or Toks^[I].Sp);
      SqlFlush;
      ES(HostCall(TrExpr(I, E), T, I));
      I := E; Continue;
    End;
    Case TK(I) Of
      tkStr : SqlAdd(SqlQ(StrVal(TT(I))), Toks^[I].Sp);
      tkId :
        Begin
          J := FindRec(TU(I));
          If (J > 0) And Not IsSC(I - 1, '.') Then SqlAdd(Recs[J].Sql, Toks^[I].Sp)
          Else SqlAdd(TT(I), Toks^[I].Sp);
        End;
      tkDir : ;
    Else
      SqlAdd(TT(I), Toks^[I].Sp);
    End;
    Inc(I);
  End;
  SqlFlush;
End;

{ fin d'une instruction SQL : ';' (ou DO) a profondeur 0 }
Function SqlEnd(I : LongInt; StopDo : Boolean) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  While TK(I) <> tkEOF Do
  Begin
    If IsSC(I, '(') Then Inc(D)
    Else If IsSC(I, ')') Then Dec(D)
    Else If D = 0 Then
    Begin
      If IsSC(I, ';') Then Break;
      If StopDo And IsW(I, 'DO') Then Break;
      If IsW(I, 'ENDEXEC') Or IsW(I, 'END') Then Break;
    End;
    Inc(I);
  End;
  SqlEnd := I;
End;

Function IsClauseWord(I : LongInt) : Boolean;
Var U : String;
Begin
  U := TU(I);
  IsClauseWord := (U = 'FROM') Or (U = 'WHERE') Or (U = 'GROUP') Or (U = 'ORDER') Or (U = 'HAVING') Or
                  (U = 'UP') Or (U = 'LIMIT') Or (U = 'UNION') Or (U = 'INTO') Or (U = 'APPENDING') Or
                  (U = 'FOR') Or (U = 'BYPASSING') Or (U = 'CLIENT');
End;

{ y a-t-il un ENDSELECT plus loin, au meme niveau ? }
Function HasEndSelect(I : LongInt) : Boolean;
Var D : LongInt;
Begin
  HasEndSelect := False; D := 0;
  While TK(I) <> tkEOF Do
  Begin
    If IsW(I, 'BEGIN') Or IsW(I, 'CASE') Or IsW(I, 'TRY') Then Inc(D)
    Else If IsW(I, 'END') Then Begin If D = 0 Then Exit; Dec(D); End
    Else If IsW(I, 'SELECT') And (D = 0) Then Exit
    Else If IsW(I, 'ENDSELECT') And (D = 0) Then Begin HasEndSelect := True; Exit; End;
    Inc(I);
  End;
End;

{ affectation des colonnes d'une ligne de resultat (H) a des variables }
Procedure QAssign(H : String; A, B, Col : LongInt);
Var T : LongInt; E, S : String;
Begin
  T := DesigTI(A, B);
  E := TrExpr(A, B);
  S := IStr(Col);
  Case TIBk(T) Of
    bkStr : ES(E + ' := P4QStr(' + H + ', ' + S + ')');
    bkChar : ES(E + ' := P4FirstCh(P4QStr(' + H + ', ' + S + '))');
    bkInt, bkUInt : ES(E + ' := P4QInt(' + H + ', ' + S + ')');
    bkReal : ES(E + ' := P4QNum(' + H + ', ' + S + ')');
    bkDec, bkCur, bkQty : ES(E + ' := P4Round(P4QNum(' + H + ', ' + S + '), ' + IStr(TIs^[T].Dec) + ')');
    bkDate : ES(E + ' := P4QDate(' + H + ', ' + S + ')');
    bkTime : ES(E + ' := P4QTime(' + H + ', ' + S + ')');
    bkDTime, bkTStamp : ES(E + ' := P4QDT(' + H + ', ' + S + ')');
    bkBool : ES(E + ' := P4QBool(' + H + ', ' + S + ')');
  Else
    If TICat(T) = ctRec Then ES('P4QRec(' + H + ', @' + E + ', ' + TidOf(T) + ')')
    Else ErrAt(A, 'cible INTO de type non permis : ' + TT(A));
  End;
End;

{ cible INTO : genre 1 = table, 2 = liste (a, b), 3 = enregistrement, 4 = scalaire }
Var
  IntoKind, IntoA, IntoB : LongInt;
  IntoApp : Boolean;

Procedure ParseInto(I : LongInt);
Begin
  IntoApp := IsW(I, 'APPENDING');
  Inc(I);
  If IsW(I, 'CORRESPONDING') Then
  Begin
    Inc(I);
    If IsW(I, 'FIELDS') Then Inc(I);
    If IsW(I, 'OF') Then Inc(I);
  End;
  IntoKind := 0;
  If IsW(I, 'TABLE') Then Begin IntoKind := 1; Inc(I); End;
  If IsSC(I, '(') Then
  Begin
    IntoKind := 2; IntoA := I + 1; IntoB := MatchClose(I) - 1;
    Exit;
  End;
  IntoA := I; IntoB := DesigEnd(I);
  If IntoB = IntoA Then Begin ErrAt(I, 'cible INTO attendue'); IntoB := IntoA + 1; End;
  If IntoKind = 1 Then Exit;
  Case TICat(DesigTI(IntoA, IntoB)) Of
    ctTab : IntoKind := 1;
    ctRec : IntoKind := 3;
  Else
    IntoKind := 4;
  End;
End;

{ fin de la clause INTO }
Function IntoEnd(I : LongInt) : LongInt;
Begin
  Inc(I);
  While (TK(I) <> tkEOF) And Not IsSC(I, ';') And Not IsW(I, 'DO') And Not (IsClauseWord(I) And Not IsW(I, 'INTO')) Do
  Begin
    If IsSC(I, '(') Then I := MatchClose(I) Else Inc(I);
  End;
  IntoEnd := I;
End;

Procedure StSelect;
Var A, E, I, J, D, Col, Lim : LongInt; Single, Loop_ : Boolean; H, Tg, LimS : String;
Begin
  A := P;
  E := SqlEnd(P, True);
  NSk := 0; Single := False; IntoKind := 0; Lim := 0; LimS := '';
  If IsW(A + 1, 'SINGLE') Then Begin Single := True; AddSkip(A + 1, A + 2); End;
  D := 0; I := A + 1;
  While I < E Do
  Begin
    If IsSC(I, '(') Then Inc(D) Else If IsSC(I, ')') Then Dec(D)
    Else If (D = 0) And (IsW(I, 'INTO') Or IsW(I, 'APPENDING')) And (IntoKind = 0) Then
    Begin
      ParseInto(I);
      J := IntoEnd(I);
      AddSkip(I, J);
      I := J; Continue;
    End
    Else If (D = 0) And IsW(I, 'UP') And IsW(I + 1, 'TO') Then
    Begin
      J := ExprEnd(I + 2, '|ROWS|');
      LimS := TrExpr(I + 2, J);
      If IsW(J, 'ROWS') Then Inc(J);
      AddSkip(I, J);
      I := J; Continue;
    End;
    Inc(I);
  End;
  If IntoKind = 0 Then
  Begin
    Err('SELECT sans INTO (cible du r'#130'sultat)');
    P := E; Exit;
  End;
  EBegin;
  SqlEmit(A, E);
  If LimS <> '' Then ES('P4SqlLimit(' + LimS + ')');
  Tg := TrExpr(IntoA, IntoB);
  P := E;
  If IntoKind = 1 Then
  Begin
    If IntoApp Then ES('P4SelectTab(' + Tg + ', True)') Else ES('P4SelectTab(' + Tg + ', False)');
    EEnd;
    Exit;
  End;
  Loop_ := (IntoKind >= 2) And Not Single And (IsW(P, 'DO') Or HasEndSelect(P));
  If (IntoKind = 3) And Not Loop_ Then
  Begin
    ES('P4Ign(P4SelectRec(@' + Tg + ', ' + TidOf(DesigTI(IntoA, IntoB)) + '))');
    EEnd;
    Exit;
  End;
  H := NewTemp('LongInt');
  ES(H + ' := P4QOpen');
  If Not Loop_ Then Emit('If P4QNext(' + H + ') Then')
  Else Emit('While P4QNext(' + H + ') Do');
  EBegin;
  If IntoKind = 2 Then
  Begin
    I := IntoA; Col := 1;
    While I < IntoB Do
    Begin
      J := DesigEnd(I);
      If J = I Then Begin ErrAt(I, 'variable attendue dans INTO ( ... )'); Break; End;
      QAssign(H, I, J, Col);
      Inc(Col);
      I := J;
      If IsSC(I, ',') Then Inc(I);
    End;
  End
  Else QAssign(H, IntoA, IntoB, 1);
  If Not Loop_ Then
  Begin
    ES('Sys.DBCount := 1');
    EEnd;
    AppendSemi;
    ES('P4QFree(' + H + ')');
    EEnd;
    Exit;
  End;
  { SELECT ... ENDSELECT : boucle }
  Inc(NLoop);
  Loops[NLoop].IsSel := True; Loops[NLoop].Tab := ''; Loops[NLoop].Idx := H;
  If AcceptW('DO') Then
  Begin
    TrSub;
    AppendSemi;
  End
  Else
  Begin
    If Accept(';') Then ;
    TrStmtList('|ENDSELECT|');
    ExpectW('ENDSELECT');
  End;
  Dec(NLoop);
  EEnd;
  AppendSemi;
  ES('If P4QRows(' + H + ') > 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4');
  ES('P4QFree(' + H + ')');
  EEnd;
End;

{ INSERT / UPDATE / DELETE / MODIFY sur la base : SQL ou zone de travail }
Procedure StDbRec(Op : LongInt);
Var A, B, T : LongInt; Fn : String;
Begin
  { P sur la cible (table de la base) ; FROM [TABLE] x }
  If TK(P) = tkId Then Inc(P);
  If Not AcceptW('FROM') Then
    If Not AcceptW('VALUES') Then Err('FROM attendu');
  Case Op Of
    1 : Fn := 'P4DbInsRec';
    2 : Fn := 'P4DbUpdRec';
    3 : Fn := 'P4DbDelRec';
  Else
    Fn := 'P4DbModRec';
  End;
  If AcceptW('TABLE') Then
  Begin
    A := P;
    Emit('P4Ign(P4DbTabOp(' + IStr(Op) + ', ' + ParseTab + '))');
    While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do Inc(P);
    Exit;
  End;
  A := P; B := DesigEnd(P);
  T := DesigTI(A, B);
  If TICat(T) <> ctRec Then ErrAt(A, 'enregistrement attendu apr'#138's FROM');
  P := B;
  Emit('P4Ign(' + Fn + '(' + TidOf(T) + ', @' + TrExpr(A, B) + '))');
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do Inc(P);
End;

Procedure StSqlExec;
Var A, E : LongInt;
Begin
  A := P;
  E := SqlEnd(P, False);
  NSk := 0;
  EBegin;
  SqlEmit(A, E);
  ES('P4Ign(P4SqlExec)');
  EEnd;
  P := E;
End;

Procedure StExecSql;
Var A, E : LongInt;
Begin
  Inc(P);
  ExpectW('SQL');
  If AcceptW('PERFORMING') Then Inc(P);
  Accept('.');
  A := P;
  E := A;
  While Not AtEnd And Not IsW(E, 'ENDEXEC') Do Inc(E);
  If IsSC(E - 1, ';') Then Dec(E);
  NSk := 0;
  EBegin;
  SqlEmit(A, E);
  ES('If P4SqlRun Then Sys.SubRC := 0 Else Sys.SubRC := 8');
  EEnd;
  P := E;
  If IsSC(P, ';') Then Inc(P);
  ExpectW('ENDEXEC');
End;

Procedure StConnect;
Var Drv, Info, Nm : String; A : LongInt;
Begin
  Inc(P);
  AcceptW('TO');
  If TK(P) = tkStr Then Drv := TT(P)
  Else If TK(P) = tkId Then
  Begin
    If FindSym(TU(P)) > 0 Then Drv := TT(P) Else Drv := Quote(Up(TT(P)));
  End
  Else Begin Err('pilote attendu (SQLite, PostgreSQL, MariaDB, Oracle, SQLServer, ODBC)'); Drv := ''''''; End;
  Inc(P);
  If AcceptW('USING') Or AcceptW('INFO') Or AcceptW('FILE') Or AcceptW('WITH') Or Accept(':') Or True Then ;
  Info := '''''';
  If Not IsSC(P, ';') And Not IsW(P, 'AS') Then Info := ParseExpr('|AS|');
  Nm := '''''';
  If AcceptW('AS') Then
  Begin
    If TK(P) = tkStr Then Begin Nm := TT(P); Inc(P); End
    Else Begin Nm := Quote(Up(TT(P))); Inc(P); End;
  End;
  If A = 0 Then ;
  Emit('P4Ign(P4Connect(' + Drv + ', ' + Info + ', ' + Nm + '))');
End;

Function ConnName : String;
Begin
  ConnName := '''''';
  If TK(P) = tkStr Then Begin ConnName := TT(P); Inc(P); End
  Else If TK(P) = tkId Then Begin ConnName := Quote(Up(TT(P))); Inc(P); End;
End;

{ curseurs }
Procedure StOpenCursor;
Var C : String; A, E : LongInt;
Begin
  Inc(P);
  ExpectW('CURSOR');
  If AcceptW('WITH') Then ExpectW('HOLD');
  C := ParseDesig;
  ExpectW('FOR');
  A := P;
  E := SqlEnd(P, False);
  NSk := 0;
  EBegin;
  SqlEmit(A, E);
  ES(C + ' := P4QOpen');
  EEnd;
  P := E;
End;

Procedure StFetch;
Var C, Tg, W : String; T, I, J, Col : LongInt;
Begin
  Inc(P);
  AcceptW('NEXT');
  AcceptW('CURSOR');
  C := ParseDesig;
  ExpectW('INTO');
  IntoKind := 0;
  ParseInto(P - 1);
  P := IntoEnd(P - 1);
  If AcceptW('PACKAGE') Then Begin ExpectW('SIZE'); ParseExpr(''); End;
  Tg := TrExpr(IntoA, IntoB);
  EBegin;
  Case IntoKind Of
    1 :
      Begin
        T := DesigTI(IntoA, IntoB);
        W := NewTemp(RowPas(T));
        If Not IntoApp Then ES('P4TabClear(' + Tg + ')');
        Emit('While P4QNext(' + C + ') Do');
        EBegin;
        ES('FillChar(' + W + ', SizeOf(' + W + '), 0)');
        ES('P4QRec(' + C + ', @' + W + ', ' + TidOf(RowTI(T)) + ')');
        ES('P4Append(' + Tg + ', @' + W + ')');
        EEnd; AppendSemi;
        ES('If ' + Tg + '.Count > 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4');
      End;
    2, 3, 4 :
      Begin
        Emit('If P4QNext(' + C + ') Then');
        EBegin;
        If IntoKind = 2 Then
        Begin
          I := IntoA; Col := 1;
          While I < IntoB Do
          Begin
            J := DesigEnd(I);
            If J = I Then Break;
            QAssign(C, I, J, Col);
            Inc(Col); I := J;
            If IsSC(I, ',') Then Inc(I);
          End;
        End
        Else QAssign(C, IntoA, IntoB, 1);
        EEnd; AppendSemi;
      End;
  End;
  EEnd;
End;

{ ======================= tables internes ======================= }
Procedure StAppend;
Var T, W, Fs : String; Rt, I : LongInt;
Begin
  Inc(P);
  If AcceptW('INITIAL') Then
  Begin
    ExpectW('LINE');
    ExpectW('TO');
    T := ParseTab;
    If AcceptW('ASSIGNING') Then
    Begin
      If Not IsFS(P) Then Err('<symbole> attendu');
      Fs := 'P4FS_' + TT(P + 1); P := P + 3;
      Emit('Begin P4AppendInit(' + T + '); ' + Fs + ' := P4Row(' + T + ', ' + T + '.Count) End');
    End
    Else Emit('P4AppendInit(' + T + ')');
    Exit;
  End;
  If AcceptW('LINES') Then
  Begin
    ExpectW('OF');
    W := ParseTab;
    If AcceptW('FROM') Or AcceptW('TO') Then Err('APPEND LINES OF ... FROM/TO : utiliser une boucle');
    ExpectW('TO');
    T := ParseTab;
    Emit('P4AppendLines(' + T + ', ' + W + ')');
    Exit;
  End;
  { APPEND wa TO itab }
  I := P;
  P := ExprEnd(P, '');
  If Not IsW(P, 'TO') Then Begin Err('TO attendu'); Exit; End;
  Inc(P);
  T := ParseTab;
  Rt := RowTI(TabTI);
  P := I;
  EBegin;
  W := WorkAddr('', Rt);
  ES('P4Append(' + T + ', ' + W + ')');
  ExpectW('TO');
  P := DesigEnd(P);
  If AcceptW('SORTED') Then Begin ExpectW('BY'); Inc(P); End;
  EEnd;
End;

Procedure StInsertTab;
Var T, W : String; I, Rt : LongInt; Idx : String;
Begin
  { P apres INSERT }
  If AcceptW('LINES') Then
  Begin
    ExpectW('OF');
    W := ParseTab;
    ExpectW('INTO');
    AcceptW('TABLE');
    T := ParseTab;
    Emit('P4AppendLines(' + T + ', ' + W + ')');
    Exit;
  End;
  If AcceptW('INITIAL') Then
  Begin
    ExpectW('LINE'); ExpectW('INTO'); AcceptW('TABLE');
    T := ParseTab;
    Emit('P4AppendInit(' + T + ')');
    Exit;
  End;
  I := P;
  P := ExprEnd(P, '|INTO|');
  ExpectW('INTO');
  Idx := '0';
  AcceptW('TABLE');
  T := ParseTab;
  Rt := RowTI(TabTI);
  If AcceptW('INDEX') Then Idx := ParseExpr('');
  P := I;
  EBegin;
  W := WorkAddr('|INTO|', Rt);
  ES('P4Insert(' + T + ', ' + W + ', ' + Idx + ')');
  EEnd;
  ExpectW('INTO'); AcceptW('TABLE'); P := DesigEnd(P);
  If AcceptW('INDEX') Then ParseExpr('');
End;

Procedure StCollect;
Var T, W : String; I, Rt : LongInt;
Begin
  Inc(P);
  I := P;
  P := ExprEnd(P, '|INTO|');
  ExpectW('INTO');
  T := ParseTab;
  Rt := RowTI(TabTI);
  P := I;
  EBegin;
  W := WorkAddr('|INTO|', Rt);
  ES('P4Collect(' + T + ', ' + W + ')');
  EEnd;
  ExpectW('INTO'); P := DesigEnd(P);
End;

{ SORT itab [ASCENDING|DESCENDING] [AS TEXT] [STABLE] [BY f [ASCENDING|DESCENDING] ...] }
Procedure StSort;
Var T, S, Key : String; Desc, D2 : Boolean; Rt, K : LongInt;
Begin
  Inc(P);
  T := ParseTab;
  Rt := RowTI(TabTI);
  Desc := False; S := '';
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
  Begin
    If AcceptW('ASCENDING') Then Desc := False
    Else If AcceptW('DESCENDING') Then Desc := True
    Else If AcceptW('STABLE') Then
    Else If AcceptW('AS') Then AcceptW('TEXT')
    Else If AcceptW('BY') Then
    Begin
      While (TK(P) = tkId) Do
      Begin
        If TICat(Rt) <> ctRec Then
        Begin
          If IsW(P, 'TABLE_LINE') Then Begin Inc(P); S := S + '#0'; End
          Else Err('SORT BY : la table n''a pas de champs');
          Break;
        End;
        K := FieldIndex(Rt, TU(P));
        If K = 0 Then Begin Err('champ inconnu : ' + TT(P)); Inc(P); Continue; End;
        Inc(P);
        D2 := Desc;
        If AcceptW('DESCENDING') Then D2 := True Else If AcceptW('ASCENDING') Then D2 := False;
        If D2 Then K := K + 128;
        S := S + SpecChr(K);
        Accept(',');
        If IsW(P, 'AS') Then Begin Inc(P); AcceptW('TEXT'); End;
      End;
    End
    Else Begin Err('SORT : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  If (S = '') And Desc Then
  Begin
    { toute la cle, en ordre decroissant }
    Key := TIs^[TabTI].TKey;
    If (Key <> '') And (TICat(Rt) = ctRec) Then
    Begin
      Key := Key + ',';
      While Key <> '' Do
      Begin
        K := FieldIndex(Rt, Up(Copy(Key, 1, Pos(',', Key) - 1)));
        Delete(Key, 1, Pos(',', Key));
        If K > 0 Then S := S + SpecChr(K + 128);
      End;
    End
    Else If TICat(Rt) = ctRec Then
    Begin
      For K := 1 To Recs[TIs^[Rt].Rec].Count Do S := S + SpecChr(K + 128);
    End
    Else S := '#128';
  End;
  If S = '' Then S := '''''';
  Emit('P4Sort(' + T + ', ' + S + ')');
End;

{ READ TABLE itab [INTO wa | ASSIGNING <fs> | TRANSPORTING NO FIELDS]
  (INDEX n | WITH [TABLE] KEY f = v ... | WITH KEY v | FROM wa) [BINARY SEARCH] }
Procedure StReadTable;
Var T, Dst, Fs, Idx, W, Spec, Bin, V : String; Rt, K, A, B, FT : LongInt; Lines : Array[1..16] Of String[250];
    NL, I : LongInt; HasKey, HasFrom : Boolean;
Begin
  Inc(P);
  ExpectW('TABLE');
  T := ParseTab;
  Rt := RowTI(TabTI);
  Dst := ''; Fs := ''; Idx := ''; Spec := ''; Bin := 'False'; NL := 0; HasKey := False; HasFrom := False;
  W := '';
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') And Not IsW(P, 'ELSE') Do
  Begin
    If AcceptW('INTO') Then Dst := '@' + ParseDesig
    Else If AcceptW('ASSIGNING') Then
    Begin
      If IsFS(P) Then Begin Fs := 'P4FS_' + TT(P + 1); P := P + 3; End
      Else Err('<symbole> attendu apr'#138's ASSIGNING');
    End
    Else If AcceptW('REFERENCE') Then Begin ExpectW('INTO'); Fs := ParseDesig; End
    Else If AcceptW('TRANSPORTING') Then Begin AcceptW('NO'); AcceptW('FIELDS'); End
    Else If AcceptW('INDEX') Then Idx := ParseExpr('|INTO|ASSIGNING|TRANSPORTING|BINARY|')
    Else If AcceptW('BINARY') Then Begin ExpectW('SEARCH'); Bin := 'True'; End
    Else If AcceptW('FROM') Then
    Begin
      HasFrom := True;
      W := ParseDesig;
    End
    Else If AcceptW('WITH') Then
    Begin
      AcceptW('TABLE');
      ExpectW('KEY');
      HasKey := True;
      If TICat(Rt) <> ctRec Then
      Begin
        AcceptW('TABLE_LINE'); Accept('=');
        V := ParseExpr('|INTO|ASSIGNING|TRANSPORTING|BINARY|');
        Inc(NL); Lines[NL] := '#' + V;
        Spec := '#0';
      End
      Else
        While (TK(P) = tkId) And IsSC(P + 1, '=') And Not IsW(P, 'INTO') And Not IsW(P, 'ASSIGNING') Do
        Begin
          K := FieldIndex(Rt, TU(P));
          If K = 0 Then Err('champ inconnu dans la cl'#130' : ' + TT(P));
          A := P; P := P + 2;
          V := ParseExpr('|=|INTO|ASSIGNING|TRANSPORTING|BINARY|');
          FT := Flds^[Recs[TIs^[Rt].Rec].First + K - 1].TI;
          If (TIBk(FT) = bkDate) And (TK(P - 1) = tkStr) Then V := 'P4StrToDate(' + V + ')';
          If NL < 16 Then Begin Inc(NL); Lines[NL] := TT(A) + ' := ' + V; End;
          If K > 0 Then Spec := Spec + SpecChr(K);
          Accept(',');
        End;
    End
    Else Begin Err('READ TABLE : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  EBegin;
  If Idx <> '' Then
  Begin
    If Dst = '' Then
    Begin
      If Fs <> '' Then Emit('If (' + Idx + ' >= 1) And (' + Idx + ' <= ' + T + '.Count) Then Begin Sys.SubRC := 0; Sys.TabIndex := ' + Idx + ' End Else Sys.SubRC := 4;')
      Else Begin Dst := '@' + NewTemp(RowPas(TabTI)); ES('P4ReadIndex(' + T + ', ' + Idx + ', ' + Dst + ')'); End;
    End
    Else ES('P4ReadIndex(' + T + ', ' + Idx + ', ' + Dst + ')');
  End
  Else If HasKey Then
  Begin
    W := NewTemp(RowPas(TabTI));
    ES('FillChar(' + W + ', SizeOf(' + W + '), 0)');
    For I := 1 To NL Do
      If Lines[I][1] = '#' Then ES(W + ' := ' + Copy(Lines[I], 2, 250))
      Else ES(W + '.' + Lines[I]);
    If Dst = '' Then Dst := 'Nil';
    ES('P4ReadKey(' + T + ', @' + W + ', ' + Spec + ', ' + Dst + ', ' + Bin + ')');
  End
  Else If HasFrom Then
  Begin
    If Dst = '' Then Dst := 'Nil';
    ES('P4ReadKey(' + T + ', @' + W + ', P4KeyOf(' + T + '), ' + Dst + ', ' + Bin + ')');
  End
  Else Err('READ TABLE : INDEX, WITH KEY ou FROM attendu');
  If Fs <> '' Then ES('If Sys.SubRC = 0 Then ' + Fs + ' := P4Row(' + T + ', Sys.TabIndex)');
  EEnd;
End;

{ LOOP AT itab [INTO wa | ASSIGNING <fs> | TRANSPORTING NO FIELDS] [FROM n] [TO m] [WHERE cond]
    ... ENDLOOP   (ou DO instruction) }
Procedure StLoop(ForIn : Boolean; WaA, WaB : LongInt);
Var T, Wa, Fs, Fr, ToE, Idx, Last, Rp, First : String; Rt, A, B, CondA, CondB : LongInt; Impl : Boolean;
Begin
  Wa := ''; Fs := ''; Fr := ''; ToE := ''; CondA := 0; CondB := 0;
  If ForIn Then
  Begin
    { FOR wa IN itab DO }
    T := ParseTab;
    Wa := TrExpr(WaA, WaB);
    If AcceptW('WHERE') Then
    Begin
      CondA := P; P := ExprEnd(P, ''); CondB := P;
    End;
  End
  Else
  Begin
    Inc(P);
    ExpectW('AT');
    T := ParseTab;
    While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'DO') Do
    Begin
      If AcceptW('INTO') Then Wa := ParseDesig
      Else If AcceptW('ASSIGNING') Then
      Begin
        If IsFS(P) Then Begin Fs := 'P4FS_' + TT(P + 1); P := P + 3; End
        Else Err('<symbole> attendu apr'#138's ASSIGNING');
      End
      Else If AcceptW('REFERENCE') Then Begin ExpectW('INTO'); Fs := ParseDesig; End
      Else If AcceptW('TRANSPORTING') Then Begin AcceptW('NO'); AcceptW('FIELDS'); End
      Else If AcceptW('FROM') Then Fr := ParseExpr('|TO|WHERE|INTO|ASSIGNING|')
      Else If AcceptW('TO') Then ToE := ParseExpr('|WHERE|INTO|ASSIGNING|')
      Else If AcceptW('WHERE') Then
      Begin
        CondA := P; P := ExprEnd(P, '|INTO|ASSIGNING|'); CondB := P;
      End
      Else Begin Err('LOOP AT : "' + TT(P) + '" inattendu'); Inc(P); End;
    End;
  End;
  Rt := RowTI(TabTI);
  Rp := PtrTypeOf(Rt);
  Idx := NewTemp('LongInt');
  Last := '0';
  If ToE <> '' Then Last := ToE;
  Impl := (Wa = '') And (Fs = '') And (TICat(Rt) = ctRec);
  EBegin;
  If Fr <> '' Then ES(Idx + ' := (' + Fr + ') - 1') Else ES(Idx + ' := 0');
  First := NewTemp('Boolean');
  ES(First + ' := True');
  If Wa <> '' Then Emit('While P4TabFetch(' + T + ', ' + Idx + ', ' + Last + ', @' + Wa + ') Do')
  Else Emit('While P4TabFetch(' + T + ', ' + Idx + ', ' + Last + ', Nil) Do');
  EBegin;
  If Fs <> '' Then ES(Fs + ' := P4Row(' + T + ', ' + Idx + ')');
  If CondA > 0 Then
  Begin
    If TICat(Rt) = ctRec Then
    Begin
      PushWith(Rt);
      ES('With ' + Rp + '(P4Row(' + T + ', ' + Idx + '))^ Do If Not (' + TrExpr(CondA, CondB) + ') Then Continue');
      Dec(NWith);
    End
    Else ES('If Not (' + TrExpr(CondA, CondB) + ') Then Continue');
  End;
  Inc(NLoop);
  Loops[NLoop].IsSel := False; Loops[NLoop].Tab := T; Loops[NLoop].TI := TabTI;
  Loops[NLoop].Idx := Idx; Loops[NLoop].Last := Last; Loops[NLoop].First := First;
  If Impl Then
  Begin
    Emit('With ' + Rp + '(P4Row(' + T + ', ' + Idx + '))^ Do');
    PushWith(Rt);
  End;
  EBegin;
  If AcceptW('DO') Then
  Begin
    TrSub;
    AppendSemi;
  End
  Else
  Begin
    Accept(';');
    TrStmtList('|ENDLOOP|');
    ExpectW('ENDLOOP');
  End;
  EEnd;
  AppendSemi;
  If Impl Then Dec(NWith);
  Dec(NLoop);
  ES(First + ' := False');
  EEnd;
  EEnd;
  If Rt = 0 Then ;
End;

{ AT FIRST / AT LAST / AT NEW f / AT END OF f ... ENDAT (dans LOOP AT) }
Procedure StAt;
Var L : LongInt; C, F, Rp, T, I : String;
Begin
  Inc(P);
  F := '';
  L := NLoop;
  While (L > 0) And Loops[L].IsSel Do Dec(L);
  If L = 0 Then Begin Err('AT hors d''une boucle LOOP AT'); SkipToSemi; Exit; End;
  T := Loops[L].Tab; I := Loops[L].Idx;
  Rp := PtrTypeOf(RowTI(Loops[L].TI));
  If AcceptW('FIRST') Then C := Loops[L].First
  Else If AcceptW('LAST') Then C := '(' + I + ' = ' + T + '.Count)'
  Else If AcceptW('NEW') Then
  Begin
    F := ExpectId;
    C := '(' + I + ' = 1) Or (' + Rp + '(P4Row(' + T + ', ' + I + ' - 1))^.' + F + ' <> ' + Rp + '(P4Row(' + T + ', ' + I + '))^.' + F + ')';
  End
  Else If AcceptW('END') Then
  Begin
    ExpectW('OF');
    F := ExpectId;
    C := '(' + I + ' = ' + T + '.Count) Or (' + Rp + '(P4Row(' + T + ', ' + I + ' + 1))^.' + F + ' <> ' + Rp + '(P4Row(' + T + ', ' + I + '))^.' + F + ')';
  End
  Else Begin Err('AT : FIRST, LAST, NEW ou END OF attendu'); C := 'False'; End;
  If FieldIndex(RowTI(Loops[L].TI), Up(F)) = 0 Then If F <> '' Then Err('champ inconnu : ' + F);
  Emit('If ' + C + ' Then');
  EBegin;
  If AcceptW('DO') Then Begin TrSub; AppendSemi; End
  Else
  Begin
    Accept(';');
    TrStmtList('|ENDAT|');
    ExpectW('ENDAT');
  End;
  EEnd;
End;

{ MODIFY itab FROM wa [INDEX n] [TRANSPORTING f ...] [WHERE cond] }
Procedure StModifyTab;
Var T, W, Idx, Tr, Rp : String; Rt, K, L, CondA, CondB, Tb : LongInt; ByKey : Boolean; I : String;
Begin
  ByKey := AcceptW('TABLE');
  T := ParseTab;
  Tb := TabTI;
  Rt := RowTI(Tb);
  W := ''; Idx := ''; Tr := ''; CondA := 0;
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') And Not IsW(P, 'ELSE') Do
  Begin
    If AcceptW('FROM') Then W := ParseDesig
    Else If AcceptW('INDEX') Then Idx := ParseExpr('|FROM|TRANSPORTING|WHERE|')
    Else If AcceptW('TRANSPORTING') Then
    Begin
      While (TK(P) = tkId) And Not IsW(P, 'WHERE') And Not IsW(P, 'FROM') And Not IsW(P, 'INDEX') Do
      Begin
        K := FieldIndex(Rt, TU(P));
        If K = 0 Then Err('champ inconnu : ' + TT(P)) Else Tr := Tr + SpecChr(K);
        Inc(P); Accept(',');
      End;
    End
    Else If AcceptW('WHERE') Then Begin CondA := P; P := ExprEnd(P, '|FROM|TRANSPORTING|'); CondB := P; End
    Else Begin Err('MODIFY : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  If W = '' Then Begin Err('MODIFY : FROM wa attendu'); Exit; End;
  If Tr = '' Then Tr := '''''';
  If CondA > 0 Then
  Begin
    I := NewTemp('LongInt');
    Rp := PtrTypeOf(Rt);
    Emit('For ' + I + ' := 1 To ' + T + '.Count Do');
    PushWith(Rt);
    Emit('  With ' + Rp + '(P4Row(' + T + ', ' + I + '))^ Do If ' + TrExpr(CondA, CondB) + ' Then P4Modify(' + T + ', @' + W + ', ' + I + ', ' + Tr + ')');
    Dec(NWith);
    Exit;
  End;
  If Idx = '' Then
  Begin
    L := LoopOf(T);
    If ByKey Then
    Begin
      Emit('Begin P4ReadKey(' + T + ', @' + W + ', P4KeyOf(' + T + '), Nil, False); If Sys.SubRC = 0 Then P4Modify(' + T + ', @' + W + ', Sys.TabIndex, ' + Tr + ') End');
      Exit;
    End;
    If L > 0 Then Idx := Loops[L].Idx Else Idx := '0';
  End;
  Emit('P4Modify(' + T + ', @' + W + ', ' + Idx + ', ' + Tr + ')');
End;

{ DELETE sur une table interne }
Procedure StDeleteTab;
Var T, W, Idx, Spec, Rp, I, V : String; Rt, K, CondA, CondB, L, FT : LongInt; ByKey, Adj : Boolean;
    KL : Array[1..16] Of String[250]; NK, J : LongInt;
Begin
  Adj := False;
  If AcceptW('ADJACENT') Then
  Begin
    ExpectW('DUPLICATES');
    AcceptW('FROM');
    Adj := True;
  End;
  ByKey := AcceptW('TABLE');
  If IsW(P, 'FROM') And Not Adj Then Inc(P);
  T := ParseTab;
  Rt := RowTI(TabTI);
  If Adj Then
  Begin
    Spec := '';
    If AcceptW('COMPARING') Then
    Begin
      If AcceptW('ALL') Then
      Begin
        ExpectW('FIELDS');
        If TICat(Rt) = ctRec Then For K := 1 To Recs[TIs^[Rt].Rec].Count Do Spec := Spec + SpecChr(K);
      End
      Else
        While TK(P) = tkId Do
        Begin
          K := FieldIndex(Rt, TU(P));
          If K = 0 Then Err('champ inconnu : ' + TT(P)) Else Spec := Spec + SpecChr(K);
          Inc(P); Accept(',');
        End;
    End;
    If Spec = '' Then Spec := '''''';
    Emit('P4DelDup(' + T + ', ' + Spec + ')');
    Exit;
  End;
  W := ''; Idx := ''; CondA := 0; NK := 0; Spec := '';
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') And Not IsW(P, 'ELSE') Do
  Begin
    If AcceptW('FROM') Then W := ParseDesig
    Else If AcceptW('INDEX') Then Idx := ParseExpr('|WHERE|')
    Else If AcceptW('WHERE') Then Begin CondA := P; P := ExprEnd(P, ''); CondB := P; End
    Else If AcceptW('WITH') Then
    Begin
      AcceptW('TABLE'); ExpectW('KEY');
      While (TK(P) = tkId) And IsSC(P + 1, '=') Do
      Begin
        K := FieldIndex(Rt, TU(P));
        If K = 0 Then Err('champ inconnu : ' + TT(P));
        L := P; P := P + 2;
        V := ParseExpr('|=|');
        If K > 0 Then
        Begin
          FT := Flds^[Recs[TIs^[Rt].Rec].First + K - 1].TI;
          If (TIBk(FT) = bkDate) And (TK(P - 1) = tkStr) Then V := 'P4StrToDate(' + V + ')';
          Spec := Spec + SpecChr(K);
        End;
        If NK < 16 Then Begin Inc(NK); KL[NK] := TT(L) + ' := ' + V; End;
        Accept(',');
      End;
    End
    Else Begin Err('DELETE : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  If CondA > 0 Then
  Begin
    I := NewTemp('LongInt');
    Rp := PtrTypeOf(Rt);
    Emit('For ' + I + ' := ' + T + '.Count DownTo 1 Do');
    If TICat(Rt) = ctRec Then
    Begin
      PushWith(Rt);
      Emit('  With ' + Rp + '(P4Row(' + T + ', ' + I + '))^ Do If ' + TrExpr(CondA, CondB) + ' Then P4TabDel(' + T + ', ' + I + ')');
      Dec(NWith);
    End
    Else Emit('  If ' + TrExpr(CondA, CondB) + ' Then P4TabDel(' + T + ', ' + I + ')');
    Exit;
  End;
  If Idx <> '' Then Begin Emit('P4TabDel(' + T + ', ' + Idx + ')'); Exit; End;
  If W <> '' Then Begin Emit('P4DeleteKey(' + T + ', @' + W + ')'); Exit; End;
  If NK > 0 Then
  Begin
    W := NewTemp(RowPas(TabTI));
    EBegin;
    ES('FillChar(' + W + ', SizeOf(' + W + '), 0)');
    For J := 1 To NK Do ES(W + '.' + KL[J]);
    ES('P4ReadKey(' + T + ', @' + W + ', ' + Spec + ', Nil, False)');
    ES('If Sys.SubRC = 0 Then P4TabDel(' + T + ', Sys.TabIndex)');
    EEnd;
    Exit;
  End;
  L := LoopOf(T);
  If L > 0 Then Emit('P4DelCur(' + T + ', ' + Loops[L].Idx + ')')
  Else Emit('P4TabDel(' + T + ', Sys.TabIndex)');
End;

Procedure StClear(Free_ : Boolean);
Var A, B, T : LongInt; E : String;
Begin
  Inc(P);
  EBegin;
  Repeat
    A := P; B := DesigEnd(P);
    If B = A Then Begin Err('variable attendue'); Break; End;
    P := B;
    E := TrExpr(A, B);
    T := DesigTI(A, B);
    Case TICat(T) Of
      ctTab : If Free_ Then ES('P4TabFree(' + E + ')') Else ES('P4TabClear(' + E + ')');
      ctRec : ES('P4ClearRec(' + TidOf(T) + ', @' + E + ', SizeOf(' + E + '))');
      ctSel : ES(E + '.Count := 0');
      ctPtr : ES(E + ' := Nil');
      ctArr, ctOther : ES('FillChar(' + E + ', SizeOf(' + E + '), 0)');
    Else
      Case TIBk(T) Of
        bkStr : ES(E + ' := ''''');
        bkChar : ES(E + ' := '' ''');
        bkBool : ES(E + ' := False');
        0 : ES('FillChar(' + E + ', SizeOf(' + E + '), 0)');
      Else
        ES(E + ' := 0');
      End;
    End;
    AcceptW('WITH');
  Until Not Accept(',');
  EEnd;
End;

Procedure StDescribe;
Var T : String;
Begin
  Inc(P);
  ExpectW('TABLE');
  T := ParseTab;
  EBegin;
  While Not AtEnd And Not IsSC(P, ';') Do
  Begin
    If AcceptW('LINES') Then ES(ParseDesig + ' := ' + T + '.Count')
    Else If AcceptW('KIND') Then ES(ParseDesig + ' := ' + T + '.Kind')
    Else If AcceptW('OCCURS') Then ES(ParseDesig + ' := ' + T + '.Cap')
    Else Begin Err('DESCRIBE TABLE : LINES, KIND ou OCCURS attendu'); Inc(P); End;
  End;
  EEnd;
End;

{ FILTER itab [INTO itab2] WHERE cond }
Procedure StFilter;
Var T, D, I, Rp : String; Rt, CondA, CondB : LongInt;
Begin
  Inc(P);
  T := ParseTab;
  Rt := RowTI(TabTI);
  D := '';
  If AcceptW('INTO') Then D := ParseTab;
  ExpectW('WHERE');
  CondA := P; P := ExprEnd(P, ''); CondB := P;
  I := NewTemp('LongInt');
  Rp := PtrTypeOf(Rt);
  If TICat(Rt) = ctRec Then PushWith(Rt);
  EBegin;
  If D <> '' Then
  Begin
    ES('P4TabClear(' + D + ')');
    Emit('For ' + I + ' := 1 To ' + T + '.Count Do');
    If TICat(Rt) = ctRec Then
      ES('  With ' + Rp + '(P4Row(' + T + ', ' + I + '))^ Do If ' + TrExpr(CondA, CondB) + ' Then P4Append(' + D + ', P4Row(' + T + ', ' + I + '))')
    Else ES('  If ' + TrExpr(CondA, CondB) + ' Then P4Append(' + D + ', P4Row(' + T + ', ' + I + '))');
  End
  Else
  Begin
    Emit('For ' + I + ' := ' + T + '.Count DownTo 1 Do');
    If TICat(Rt) = ctRec Then
      ES('  With ' + Rp + '(P4Row(' + T + ', ' + I + '))^ Do If Not (' + TrExpr(CondA, CondB) + ') Then P4TabDel(' + T + ', ' + I + ')')
    Else ES('  If Not (' + TrExpr(CondA, CondB) + ') Then P4TabDel(' + T + ', ' + I + ')');
  End;
  ES('Sys.SubRC := 0');
  EEnd;
  If TICat(Rt) = ctRec Then Dec(NWith);
End;

Procedure StMoveCorr;
Var A, B, Ta, Tb : LongInt; S, D : String;
Begin
  Inc(P);
  A := P; S := ParseDesig; Ta := DesigTI(DA, DB);
  ExpectW('TO');
  D := ParseDesig; Tb := DesigTI(DA, DB);
  If (TICat(Ta) = ctTab) And (TICat(Tb) = ctTab) Then Emit('P4MoveCorrTab(' + S + ', ' + D + ')')
  Else If (TICat(Ta) = ctRec) And (TICat(Tb) = ctRec) Then
  Begin
    If (TidOf(Ta) = '0') Or (TidOf(Tb) = '0') Then ErrAt(A, 'MOVE-CORRESPONDING : types enregistrement globaux attendus');
    Emit('P4MoveCorr(' + TidOf(Ta) + ', @' + S + ', ' + TidOf(Tb) + ', @' + D + ')');
  End
  Else ErrAt(A, 'MOVE-CORRESPONDING : deux enregistrements ou deux tables attendus');
  If B = 0 Then ;
End;

{ ======================= autres instructions ======================= }
Procedure StMessage;
Var T, S : String;
Begin
  Inc(P);
  T := 'I';
  If AcceptW('ERROR') Or AcceptW('E') Then T := 'E'
  Else If AcceptW('WARNING') Or AcceptW('W') Then T := 'W'
  Else If AcceptW('INFORMATION') Or AcceptW('INFO') Or AcceptW('I') Then T := 'I'
  Else If AcceptW('SUCCESS') Or AcceptW('S') Then T := 'S'
  Else If AcceptW('ABORT') Or AcceptW('A') Then T := 'E';
  S := ParseExpr('|TYPE|');
  If AcceptW('TYPE') Then
  Begin
    If TK(P) = tkStr Then T := Up(StrVal(TT(P)));
    Inc(P);
  End;
  Emit('P4Message(''' + T + ''', ' + S + ')');
End;

Procedure StTransaction;
Var D : String; HasExc : Boolean;
Begin
  Inc(P);
  Accept(';');
  AcceptW('BEGIN');
  D := NewTemp('LongInt');
  EBegin;
  ES(D + ' := P4TxDepth');
  ES('P4TxBegin');
  Emit('Try');
  Inc(Indent);
  Inc(InTx);
  TrStmtList('|EXCEPT|');
  Dec(InTx);
  AppendSemi;
  ES('If P4TxDepth > ' + D + ' Then P4TxCommit');
  Dec(Indent);
  Emit('Except');
  Inc(Indent);
  ES('If P4TxDepth > ' + D + ' Then P4TxRollback');
  HasExc := AcceptW('EXCEPT');
  If HasExc Then TrStmtList('|END|');
  Dec(Indent);
  ExpectW('END');
  ES('End');
  EEnd;
End;

{ AUTHORITY CHECK 'OBJET' [FOR USER u] ID 'CHAMP' FIELD v ... | CHAMP v ... }
Procedure StAuthority;
Var Obj, Ids, N, V : String; First : Boolean;
Begin
  Inc(P);
  AcceptW('CHECK');
  AcceptW('OBJECT');
  Obj := ParseExpr('|ID|FOR|');
  If AcceptW('FOR') Then Begin ExpectW('USER'); ParseExpr('|ID|'); End;
  Ids := ''; First := True;
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
  Begin
    If AcceptW('ID') Then
    Begin
      N := ParseExpr('|FIELD|DUMMY|');
      If AcceptW('DUMMY') Then Continue;
      ExpectW('FIELD');
    End
    Else If TK(P) = tkId Then Begin N := Quote(Up(TT(P))); Inc(P); End
    Else Begin Err('AUTHORITY CHECK : champ attendu'); Inc(P); Continue; End;
    V := ParseExpr('|ID|');
    If Not First Then Ids := Ids + ' + '';'' + ';
    Ids := Ids + N + ' + ''='' + ' + V;
    First := False;
  End;
  If Ids = '' Then Ids := '''''';
  Emit('Sys.SubRC := P4Authority(' + Obj + ', ' + Ids + ')');
End;

{ ENQUEUE obj KEY f = v ... [WAIT n] / DEQUEUE obj KEY ... / DEQUEUE ALL }
Procedure StEnqueue(Enq : Boolean);
Var Obj, Key, W, V : String; A : LongInt;
Begin
  Inc(P);
  If Not Enq And AcceptW('ALL') Then Begin Emit('P4DequeueAll'); Exit; End;
  If TK(P) = tkStr Then Begin Obj := TT(P); Inc(P); End
  Else Begin Obj := Quote(Up(TT(P))); Inc(P); End;
  Key := ''''''; W := '0';
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
  Begin
    If AcceptW('KEY') Then
    Begin
      Key := '';
      While (TK(P) = tkId) And IsSC(P + 1, '=') Do
      Begin
        A := P; P := P + 2;
        V := ParseExpr('|=|WAIT|');
        If Key <> '' Then Key := Key + ' + ''_'' + ';
        Key := Key + Quote(Up(TT(A)) + '=') + ' + ' + TxtOf(V, ExprTI(A + 2, P));
        Accept(',');
      End;
      If (Key = '') And Not IsSC(P, ';') And Not IsW(P, 'WAIT') And Not IsW(P, 'END') Then
      Begin
        A := P;
        V := ParseExpr('|WAIT|');
        Key := TxtOf(V, ExprTI(A, P));
      End;
      If Key = '' Then Key := '''''';
    End
    Else If AcceptW('WAIT') Then
    Begin
      If AcceptW('UP') Then ExpectW('TO');
      W := ParseExpr('|SECONDS|');
      AcceptW('SECONDS');
    End
    Else Begin Err('ENQUEUE : KEY ou WAIT attendu'); Inc(P); End;
  End;
  If Enq Then Emit('Sys.SubRC := P4Enqueue(' + Obj + ', ' + Key + ', ' + W + ')')
  Else Emit('P4Dequeue(' + Obj + ', ' + Key + ')');
End;

{ CALL FUNCTION 'NOM' [DESTINATION d] EXPORTING p = v ... IMPORTING p = v ... CHANGING ...
  CALL SCREEN x / CALL FORM x }
Procedure StCall;
Var Nm, Dest, V : String; Mode, A, B, T : LongInt; Imp : Array[1..32] Of String[200]; NI, I : LongInt;
Begin
  Inc(P);
  If AcceptW('SCREEN') Or AcceptW('FORM') Then
  Begin
    A := FindSym(TU(P));
    If (A = 0) Or (Syms^[A].K <> skScreen) Then Err('SCREEN ou FORM inconnu : ' + TT(P))
    Else Emit('P4Scr_' + Syms^[A].Orig);
    Inc(P);
    Exit;
  End;
  If Not AcceptW('FUNCTION') Then Begin Err('FUNCTION, SCREEN ou FORM attendu apr'#138's CALL'); SkipToSemi; Exit; End;
  Nm := ParseExpr('|DESTINATION|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|');
  Dest := '''''';
  Mode := 0; NI := 0;
  EBegin;
  ES('P4ParClear');
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
  Begin
    If AcceptW('DESTINATION') Then Dest := ParseExpr('|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|')
    Else If AcceptW('EXPORTING') Then Mode := 1
    Else If AcceptW('IMPORTING') Then Mode := 2
    Else If AcceptW('CHANGING') Then Mode := 3
    Else If AcceptW('TABLES') Then Mode := 4
    Else If AcceptW('EXCEPTIONS') Then Mode := 5
    Else If (TK(P) = tkId) And IsSC(P + 1, '=') Then
    Begin
      A := P; P := P + 2;
      B := P;
      V := ParseExpr('|=|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|');
      T := ExprTI(B, P);
      If (Mode = 1) Or (Mode = 3) Then ES('P4ParSet(' + Quote(Up(TT(A))) + ', ' + TxtOf(V, T) + ')');
      If ((Mode = 2) Or (Mode = 3)) And (NI < 32) Then
      Begin
        Inc(NI);
        Imp[NI] := V + ' := ' + FromTxt('P4ParGet(' + Quote(Up(TT(A))) + ')', T);
      End;
      If Mode = 4 Then ErrAt(A, 'CALL FUNCTION : TABLES non pris en charge (utiliser IMPORTING)');
    End
    Else Begin Err('CALL FUNCTION : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  ES('Sys.SubRC := P4CallFunction(' + Nm + ', ' + Dest + ')');
  If NI > 0 Then
  Begin
    Emit('If Sys.SubRC = 0 Then');
    EBegin;
    For I := 1 To NI Do ES(Imp[I]);
    EEnd;
  End;
  EEnd;
End;

{ SUBMIT prog [WITH p = v ...] [AND RETURN] [JOB 'nom'] [IN BACKGROUND] }
Procedure StSubmit;
Var Prog, Args, Job, V : String; Mode, A : LongInt;
Begin
  Inc(P);
  If TK(P) = tkStr Then Prog := TT(P) Else Prog := Quote(TT(P));
  Inc(P);
  Args := ''''''; Job := ''''''; Mode := 0;
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
  Begin
    If AcceptW('WITH') Then
    Begin
      If (TK(P) = tkId) Then
      Begin
        A := P; Inc(P);
        If Not Accept('=') Then If AcceptW('EQ') Or AcceptW('IN') Then ;
        V := ParseExpr('|WITH|AND|JOB|IN|VIA|');
        Args := Args + ' + ' + Quote(Up(TT(A)) + '=') + ' + ' + TxtOf(V, ExprTI(A + 2, P)) + ' + '' ''';
      End;
    End
    Else If AcceptW('AND') Then Begin If AcceptW('RETURN') Or AcceptW('WAIT') Then Mode := 0; End
    Else If AcceptW('JOB') Then Begin Job := ParseExpr('|WITH|AND|IN|'); Mode := 1; End
    Else If AcceptW('IN') Then Begin ExpectW('BACKGROUND'); Mode := 1; AcceptW('TASK'); End
    Else If AcceptW('VIA') Then Begin AcceptW('SELECTIONSCREEN'); AcceptW('SELECTION'); End
    Else Begin Err('SUBMIT : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  Emit('P4IgnL(P4Submit(' + Prog + ', ' + Args + ', ' + Job + ', ' + IStr(Mode) + '))');
End;

{ PERFORM routine [USING a b] [CHANGING c] [TABLES t] }
Procedure StPerform;
Var Nm, Args, V : String;
Begin
  Inc(P);
  Nm := ExpectId;
  If FindSym(Up(Nm)) = 0 Then Err('routine inconnue : ' + Nm);
  Args := '';
  While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') And Not IsW(P, 'ELSE') Do
  Begin
    If AcceptW('USING') Or AcceptW('CHANGING') Or AcceptW('TABLES') Then Continue;
    V := ParseExpr('|USING|CHANGING|TABLES|');
    If Args <> '' Then Args := Args + ', ';
    Args := Args + V;
    Accept(',');
  End;
  If Args <> '' Then Emit(Nm + '(' + Args + ')') Else Emit(Nm);
End;

Procedure StCheck;
Var C : String;
Begin
  Inc(P);
  C := ParseExpr('');
  If InLoop Then Emit('If Not (' + C + ') Then Continue')
  Else Emit('If Not (' + C + ') Then Exit');
End;

Procedure StValidate;
Var A, B, T, Sy : LongInt; E : String;
Begin
  Inc(P);
  A := P; B := DesigEnd(P); P := B;
  T := DesigTI(A, B);
  E := TrExpr(A, B);
  If TICat(T) = ctRec Then
    Emit('If Not P4ValidateRec(' + TidOf(T) + ', @' + E + ', True) Then P4Message(''E'', Sys.Message)')
  Else
  Begin
    Sy := FindSym(TU(A));
    If (Sy > 0) And (B = A + 1) And (Syms^[Sy].Extra > 0) And (Syms^[Sy].Level = 0) Then
      Emit('P4ValidateVar(' + Quote(Up(TT(A))) + ')')
    Else ErrAt(A, 'VALIDATE : enregistrement ou variable globale avec r'#138'gles attendu');
  End;
End;

Procedure StWait;
Var S : String;
Begin
  Inc(P);
  If AcceptW('UP') Then ExpectW('TO');
  S := ParseExpr('|SECONDS|');
  AcceptW('SECONDS');
  Emit('P4Sleep(Round((' + S + ') * 1000))');
End;

Procedure StAssignFS;
Var S, F : String;
Begin
  Inc(P);
  S := ParseDesig;
  ExpectW('TO');
  If Not IsFS(P) Then Begin Err('<symbole> attendu apr'#138's TO'); Exit; End;
  F := 'P4FS_' + TT(P + 1); P := P + 3;
  Emit(F + ' := @' + S);
End;

Procedure StCommit(Commit : Boolean);
Begin
  Inc(P);
  AcceptW('WORK');
  If Commit Then
  Begin
    If InTx > 0 Then Emit('P4TxCommit') Else Emit('P4Commit');
  End
  Else
  Begin
    If InTx > 0 Then Emit('P4TxRollback') Else Emit('P4Rollback');
  End;
End;

{ ======================= aiguillage ======================= }
Procedure TrCase;
Var A, D : LongInt;
Begin
  Inc(P);
  Emit('Case ' + ParseExpr('') + ' Of');
  ExpectW('OF');
  Inc(Indent);
  While Not AtEnd And Not IsW(P, 'END') And Not IsW(P, 'ELSE') And Not IsW(P, 'OTHERWISE') Do
  Begin
    If Accept(';') Then Continue;
    A := P; D := 0;
    While Not AtEnd And Not ((D = 0) And IsSC(P, ':')) Do
    Begin
      If IsSC(P, '(') Or IsSC(P, '[') Then Inc(D) Else If IsSC(P, ')') Or IsSC(P, ']') Then Dec(D);
      Inc(P);
    End;
    Emit(TrExpr(A, P) + ' :');
    Expect(':');
    Inc(Indent);
    TrSub;
    Dec(Indent);
    AppendSemi;
    If Not Accept(';') Then
      If Not IsW(P, 'END') And Not IsW(P, 'ELSE') Then Err('";" attendu dans CASE');
  End;
  Dec(Indent);
  If AcceptW('ELSE') Or AcceptW('OTHERWISE') Then
  Begin
    Emit('Else');
    Inc(Indent);
    TrStmtList('|END|');
    Dec(Indent);
  End;
  ExpectW('END');
  Emit('End');
End;

Procedure TrWith;
Var A, B, N, I : LongInt; S : String;
Begin
  Inc(P);
  S := ''; N := 0;
  Repeat
    A := P; B := DesigEnd(P); P := B;
    If B = A Then Begin Err('variable attendue apr'#138's WITH'); Break; End;
    If S <> '' Then S := S + ', ';
    S := S + TrExpr(A, B);
    PushWith(DesigTI(A, B)); Inc(N);
  Until Not Accept(',');
  ExpectW('DO');
  Emit('With ' + S + ' Do');
  Inc(Indent);
  TrSub;
  Dec(Indent);
  For I := 1 To N Do Dec(NWith);
End;

Procedure TrFor;
Var A, B, C : LongInt; V, E1, E2, Dir : String;
Begin
  Inc(P);
  A := P;
  If (TK(P) = tkId) And IsW(P + 1, 'IN') Then
  Begin
    B := P + 1;
    If IsTabVar(P + 2) Then
    Begin
      P := P + 2;
      StLoop(True, A, B);
      Exit;
    End;
  End;
  If (TK(P) = tkId) And IsS(P + 1, ':=') Then
  Begin
    V := TrExpr(P, P + 1);
    If (FindSym(TU(P)) = 0) And (WithField(TU(P)) = 0) Then Err('variable inconnue : ' + TT(P));
    P := P + 2;
    E1 := ParseExpr('');
    If AcceptW('TO') Then Dir := 'To' Else Begin ExpectW('DOWNTO'); Dir := 'DownTo'; End;
    E2 := ParseExpr('');
    ExpectW('DO');
    Emit('For ' + V + ' := ' + E1 + ' ' + Dir + ' ' + E2 + ' Do');
  End
  Else
  Begin
    C := P;
    While Not AtEnd And Not IsW(P, 'DO') Do Inc(P);
    Emit('For ' + TrExpr(C, P) + ' Do');
    ExpectW('DO');
  End;
  Inc(NLoop); Loops[NLoop].IsSel := True; Loops[NLoop].Tab := '';
  Inc(Indent);
  TrSub;
  Dec(Indent);
  Dec(NLoop);
End;

Procedure TrStmt;
Var U, C : String; Sy, A : LongInt; User : Boolean;
Begin
  If IsSC(P, ';') Then Exit;
  If TK(P) = tkDir Then Begin Emit(TT(P)); Inc(P); Exit; End;
  { etiquette }
  If ((TK(P) = tkId) Or (TK(P) = tkNum)) And IsSC(P + 1, ':') And Not IsS(P + 1, ':=') Then
  Begin
    Sy := FindSym(TU(P));
    If (TK(P) = tkNum) Or ((Sy > 0) And (Syms^[Sy].K = skConst) And (Syms^[Sy].TI = -1)) Then
    Begin
      Emit(TT(P) + ':');
      P := P + 2;
      TrSub;
      Exit;
    End;
  End;
  U := TU(P);
  User := (TK(P) = tkId) And IsUserSym(U);
  If TK(P) = tkId Then
  Begin
    If U = 'BEGIN' Then
    Begin
      Inc(P);
      EBegin;
      TrStmtList('|END|');
      ExpectW('END');
      EEnd;
      Exit;
    End;
    If U = 'IF' Then
    Begin
      Inc(P);
      C := ParseExpr('');
      ExpectW('THEN');
      Emit('If ' + C + ' Then');
      Inc(Indent); TrSub; Dec(Indent);
      If AcceptW('ELSE') Then
      Begin
        Emit('Else');
        Inc(Indent); TrSub; Dec(Indent);
      End;
      Exit;
    End;
    If U = 'WHILE' Then
    Begin
      Inc(P);
      C := ParseExpr('');
      ExpectW('DO');
      Emit('While ' + C + ' Do');
      Inc(NLoop); Loops[NLoop].IsSel := True; Loops[NLoop].Tab := '';
      Inc(Indent); TrSub; Dec(Indent);
      Dec(NLoop);
      Exit;
    End;
    If U = 'REPEAT' Then
    Begin
      Inc(P);
      Emit('Repeat');
      Inc(NLoop); Loops[NLoop].IsSel := True; Loops[NLoop].Tab := '';
      Inc(Indent);
      TrStmtList('|UNTIL|');
      Dec(Indent);
      Dec(NLoop);
      ExpectW('UNTIL');
      Emit('Until ' + ParseExpr(''));
      Exit;
    End;
    If U = 'FOR' Then Begin TrFor; Exit; End;
    If U = 'CASE' Then Begin TrCase; Exit; End;
    If U = 'WITH' Then Begin TrWith; Exit; End;
    If U = 'TRY' Then
    Begin
      { P4TryDepth > 0 : MESSAGE E leve une exception au lieu d'arreter }
      Inc(P);
      C := NewTemp('LongInt');
      EBegin;
      ES(C + ' := P4TryDepth');
      ES('Inc(P4TryDepth)');
      Emit('Try');
      Inc(Indent);
      TrStmtList('|EXCEPT|FINALLY|');
      AppendSemi;
      If IsW(P, 'EXCEPT') Then ES('P4TryDepth := ' + C);
      Dec(Indent);
      If AcceptW('EXCEPT') Then Begin Emit('Except'); Inc(Indent); ES('P4TryDepth := ' + C); Dec(Indent); End
      Else Begin ExpectW('FINALLY'); Emit('Finally'); Inc(Indent); ES('P4TryDepth := ' + C); Dec(Indent); End;
      Inc(Indent);
      TrStmtList('|END|');
      Dec(Indent);
      ExpectW('END');
      Emit('End');
      EEnd;
      Exit;
    End;
    If U = 'RAISE' Then
    Begin
      Inc(P);
      If IsSC(P, ';') Or IsW(P, 'END') Then Emit('Raise')
      Else Begin ParseExpr(''); Emit('P4Throw'); End;
      Exit;
    End;
    If (U = 'GOTO') Then Begin Inc(P); Emit('Goto ' + TT(P)); Inc(P); Exit; End;
    If (U = 'EXIT') Or (U = 'BREAK') Or (U = 'CONTINUE') Then
    Begin
      A := P; Inc(P);
      If IsSC(P, '(') Then P := MatchClose(P);
      Emit(TrExpr(A, P));
      Exit;
    End;
    If U = 'HALT' Then
    Begin
      Inc(P);
      If IsSC(P, '(') Then Begin A := P; P := MatchClose(P); Emit('P4Halt' + TrExpr(A, P)); End
      Else Emit('P4Halt(0)');
      Exit;
    End;
    If (U = 'WRITE') Or (U = 'WRITELN') Then
      If Not User Then Begin StWrite; Exit; End;
  End;
  If (TK(P) = tkId) And Not User Then
  Begin
    { instructions de Pascal/4 (mots-cles contextuels) }
    If IsSC(P + 1, '(') And Not Toks^[P + 1].Sp And
       ((U = 'APPEND') Or (U = 'DELETE') Or (U = 'INSERT') Or (U = 'CLOSE') Or (U = 'ASSIGN') Or (U = 'READ')) Then
    Begin
      StAssign; Exit;
    End;
    If U = 'APPEND' Then Begin StAppend; Exit; End;
    If U = 'COLLECT' Then Begin StCollect; Exit; End;
    If U = 'SORT' Then Begin StSort; Exit; End;
    If (U = 'READ') And IsW(P + 1, 'TABLE') Then Begin StReadTable; Exit; End;
    If (U = 'LOOP') And IsW(P + 1, 'AT') Then Begin StLoop(False, 0, 0); Exit; End;
    If (U = 'AT') And InLoop Then Begin StAt; Exit; End;
    If U = 'MODIFY' Then
    Begin
      Inc(P);
      If IsW(P, 'TABLE') Or IsTabVar(P) Then StModifyTab Else StDbRec(4);
      Exit;
    End;
    If U = 'DELETE' Then
    Begin
      Inc(P);
      If IsW(P, 'ADJACENT') Or IsW(P, 'TABLE') And IsTabVar(P + 1) Or IsTabVar(P) Or
         IsW(P, 'FROM') And IsTabVar(P + 1) Then StDeleteTab
      Else If IsW(P, 'FROM') Then Begin Dec(P); StSqlExec; End
      Else StDbRec(3);
      Exit;
    End;
    If U = 'INSERT' Then
    Begin
      Inc(P);
      If IsW(P, 'INTO') Then
      Begin
        A := DesigEnd(P + 1);
        If IsW(A, 'VALUES') And Not IsSC(A + 1, '(') Then Begin Inc(P); StDbRec(1); Exit; End;
        Dec(P); StSqlExec; Exit;
      End;
      If IsW(P, 'LINES') Or IsW(P, 'INITIAL') Then Begin StInsertTab; Exit; End;
      A := ExprEnd(P, '|INTO|FROM|');
      If IsW(A, 'INTO') Then StInsertTab Else StDbRec(1);
      Exit;
    End;
    If U = 'UPDATE' Then
    Begin
      If IsW(P + 2, 'FROM') Then Begin Inc(P); StDbRec(2); End Else StSqlExec;
      Exit;
    End;
    If U = 'SELECT' Then Begin StSelect; Exit; End;
    If (U = 'CLEAR') Or (U = 'REFRESH') Then Begin StClear(False); Exit; End;
    If U = 'FREE' Then Begin StClear(True); Exit; End;
    If U = 'DESCRIBE' Then Begin StDescribe; Exit; End;
    If U = 'FILTER' Then Begin StFilter; Exit; End;
    If U = 'MOVECORRESPONDING' Then Begin StMoveCorr; Exit; End;
    If (U = 'MOVE') And Not IsSC(P + 1, '(') Then
    Begin
      Inc(P);
      If AcceptW('CORRESPONDING') Then Begin Dec(P); StMoveCorr; Exit; End;
      A := P; P := ExprEnd(P, '');
      C := TrExpr(A, P);
      ExpectW('TO');
      Emit(ParseDesig + ' := ' + C);
      Exit;
    End;
    If (U = 'COMMIT') Then Begin StCommit(True); Exit; End;
    If (U = 'ROLLBACK') Then Begin StCommit(False); Exit; End;
    If U = 'CONNECT' Then Begin StConnect; Exit; End;
    If U = 'DISCONNECT' Then Begin Inc(P); Emit('P4Disconnect(' + ConnName + ')'); Exit; End;
    If (U = 'SET') And IsW(P + 1, 'CONNECTION') Then Begin P := P + 2; Emit('P4UseConn(' + ConnName + ')'); Exit; End;
    If (U = 'OPEN') And IsW(P + 1, 'CURSOR') Then Begin StOpenCursor; Exit; End;
    If (U = 'CLOSE') And IsW(P + 1, 'CURSOR') Then Begin P := P + 2; Emit('P4QFree(' + ParseDesig + ')'); Exit; End;
    If U = 'FETCH' Then Begin StFetch; Exit; End;
    If (U = 'EXEC') And IsW(P + 1, 'SQL') Then Begin StExecSql; Exit; End;
    If U = 'MESSAGE' Then Begin StMessage; Exit; End;
    If U = 'TRANSACTION' Then Begin StTransaction; Exit; End;
    If (U = 'AUTHORITY') Or (U = 'AUTHORITYCHECK') Then Begin StAuthority; Exit; End;
    If U = 'ENQUEUE' Then Begin StEnqueue(True); Exit; End;
    If U = 'DEQUEUE' Then Begin StEnqueue(False); Exit; End;
    If U = 'CALL' Then Begin StCall; Exit; End;
    If U = 'SUBMIT' Then Begin StSubmit; Exit; End;
    If U = 'PERFORM' Then Begin StPerform; Exit; End;
    If (U = 'NEWPAGE') Then Begin Inc(P); Emit('P4NewPage'); Exit; End;
    If U = 'SKIP' Then
    Begin
      Inc(P);
      If IsSC(P, ';') Or IsW(P, 'END') Then Emit('P4Skip(1)') Else Emit('P4Skip(' + ParseExpr('') + ')');
      Exit;
    End;
    If U = 'ULINE' Then Begin Inc(P); Emit('P4ULine'); Exit; End;
    If (U = 'NEWLINE') And Not IsS(P + 1, ':=') And Not IsSC(P + 1, '(') Then Begin Inc(P); Emit('P4NewLine'); Exit; End;
    If U = 'CHECK' Then Begin StCheck; Exit; End;
    If U = 'VALIDATE' Then Begin StValidate; Exit; End;
    If U = 'WAIT' Then Begin StWait; Exit; End;
    If (U = 'LEAVE') Then
    Begin
      Inc(P);
      If AcceptW('PROGRAM') Then Emit('Begin P4Stop; Halt(0) End')
      Else Begin AcceptW('SCREEN'); Emit('Exit'); End;
      Exit;
    End;
    If (U = 'PRINT') Or (U = 'SHOW') Then
    Begin
      Inc(P);
      Sy := FindSym(TU(P));
      If (Sy > 0) And (Syms^[Sy].K = skReport) Then Emit(Syms^[Sy].Orig)
      Else If (Sy > 0) And (Syms^[Sy].K = skScreen) Then Emit('P4Scr_' + Syms^[Sy].Orig)
      Else Err('rapport, SCREEN ou FORM attendu : ' + TT(P));
      Inc(P);
      Exit;
    End;
    If (U = 'ASSIGN') Then Begin StAssignFS; Exit; End;
    If U = 'UNASSIGN' Then
    Begin
      Inc(P);
      If IsFS(P) Then Begin Emit('P4FS_' + TT(P + 1) + ' := Nil'); P := P + 3; End
      Else Err('<symbole> attendu');
      Exit;
    End;
  End;
  StAssign;
End;

Procedure TrStmtList(Stops : String);
Var N0 : LongInt;
Begin
  While Not AtEnd Do
  Begin
    If StopHere(Stops) Then Exit;
    If IsSC(P, ';') Then Begin Inc(P); Continue; End;
    N0 := NOut;
    TrStmt;
    If NOut > N0 Then AppendSemi;
    If Accept(';') Then Continue;
    If StopHere(Stops) Then Exit;
    If AtEnd Then Exit;
    Err('";" attendu au lieu de "' + TT(P) + '"');
    SkipToSemi;
    Accept(';');
  End;
End;


{ ======================= declarations ======================= }
Const
  MaxVL = 400;
  MaxReg = 400;

Var
  { variables globales avec regles (P4VARS), parametres (P4PARAMS) }
  VLSym, VLA, VLB : Array[1..MaxVL] Of LongInt;
  NVL : LongInt;
  PLSym, PLA, PLB : Array[1..MaxVL] Of LongInt;
  PLSel : Array[1..MaxVL] Of Boolean;
  NPL : LongInt;
  { autres enregistrements dans P4RegAll : modules fonction, controles VALIDATE, bases }
  RegL : Array[1..MaxReg] Of PStr;
  NRegL : LongInt;
  DbL : Array[1..16] Of String[200];
  NDb : LongInt;
  { evenements definis }
  EvInit, EvValidate, EvStart, EvFinish, EvPageHeader, EvPageFooter, EvLineSel, EvCommand,
  EvBeforeOut, EvAfterInput : Boolean;
  HasMain : Boolean;
  NValid : LongInt;
  PendConst : Array[1..64] Of String[80];
  NPendConst : LongInt;

Var
  LocInit : Array[1..MaxReg] Of PStr;
  LocLvl : Array[1..MaxReg] Of LongInt;
  NLocInit : LongInt;

Procedure AddLocInit(S : String);
Begin
  If NLocInit < MaxReg Then Begin Inc(NLocInit); LocInit[NLocInit] := NewStr(S); LocLvl[NLocInit] := Level; End;
End;

{ initialisations locales (tables, DEFAULT) au debut du corps de la routine }
Procedure EmitLocInit(Lv : LongInt);
Var I : LongInt;
Begin
  For I := 1 To NLocInit Do
    If LocLvl[I] = Lv Then Emit(LocInit[I]^);
End;

{ liberation des tables locales a la fin de la routine }
Procedure EmitLocFree(Lv : LongInt);
Var I : LongInt; S : String;
Begin
  For I := 1 To NLocInit Do
    If (LocLvl[I] = Lv) And (Copy(LocInit[I]^, 1, 10) = 'P4TabInit(') Then
    Begin
      S := Copy(LocInit[I]^, 11, 80);
      S := Copy(S, 1, Pos(',', S) - 1);
      Emit('P4TabFree(' + S + ');');
    End;
  I := 1;
  While I <= NLocInit Do
    If LocLvl[I] >= Lv Then
    Begin
      FreeStr(LocInit[I]);
      LocInit[I] := LocInit[NLocInit]; LocLvl[I] := LocLvl[NLocInit];
      Dec(NLocInit);
    End
    Else Inc(I);
End;

Procedure AddReg(S : String);
Begin
  If NRegL < MaxReg Then Begin Inc(NRegL); RegL[NRegL] := NewStr(S); End;
End;

Function IsClauseW(I : LongInt) : Boolean;
Var U : String;
Begin
  IsClauseW := False;
  If TK(I) <> tkId Then Exit;
  If IsSC(I + 1, ':') Or IsSC(I + 1, ',') Or IsSC(I + 1, '=') Then Exit;
  U := TU(I);
  IsClauseW := (U = 'REQUIRED') Or (U = 'OBLIGATORY') Or (U = 'RANGE') Or (U = 'MINIMUM') Or (U = 'MAXIMUM') Or
               (U = 'MIN') Or (U = 'MAX') Or (U = 'PATTERN') Or (U = 'VALUES') Or (U = 'DEFAULT') Or
               (U = 'UNIQUE') Or (U = 'READONLY') Or (U = 'VALIDATE') Or (U = 'REFERENCE') Or
               (U = 'REFERENCES') Or (U = 'PRIMARY') Or (U = 'KEY') Or (U = 'LABEL') Or
               (U = 'DESCRIPTION') Or (U = 'CAPTION') Or (U = 'LOWER') Or (U = 'AS') Or (U = 'FOR') Or
               (U = 'WIDTH') Or (U = 'NOT');
  { VALIDATE Type.Champ; est un bloc de validation, pas la clause VALIDATE Fonction }
  If (U = 'VALIDATE') And IsSC(I + 2, '.') Then IsClauseW := False;
End;

{ saute les clauses ; renvoie le debut et la fin (lexemes) }
Procedure ParseClauses(Var A, B : LongInt);
Begin
  A := P;
  While True Do
  Begin
    If IsClauseW(P) Then
    Begin
      Case TU(P)[1] Of
        'R' :
          If (TU(P) = 'RANGE') Then
          Begin
            Inc(P); P := ExprEnd(P, '');
            ExpectW('TO'); P := ExprEnd(P, '');
          End
          Else If (TU(P) = 'REFERENCE') Or (TU(P) = 'REFERENCES') Then
          Begin
            Inc(P); Inc(P);
            If Accept('.') Or Accept('(') Then Begin Inc(P); Accept(')'); End;
          End
          Else Inc(P);
        'V' :
          If TU(P) = 'VALUES' Then
          Begin
            Inc(P);
            If IsSC(P, '(') Then P := MatchClose(P) Else Err('( attendu apr'#138's VALUES');
          End
          Else Begin Inc(P); Inc(P); End;   { VALIDATE fonction }
        'P' :
          If TU(P) = 'PATTERN' Then Begin Inc(P); Inc(P); End
          Else Begin Inc(P); AcceptW('KEY'); End;
        'M', 'D', 'L', 'C', 'W' :
          If TU(P) = 'LOWER' Then Begin Inc(P); AcceptW('CASE'); End
          Else Begin Inc(P); P := ExprEnd(P, ''); End;
        'A' : Begin Inc(P); AcceptW('CHECKBOX'); End;
        'F' : Begin Inc(P); Inc(P); End;     { FOR colonne (SELECTOPTIONS) }
        'N' : Begin Inc(P); AcceptW('NULL'); End;
      Else
        Inc(P);
      End;
      Continue;
    End;
    If IsSC(P, ';') And IsClauseW(P + 1) Then Begin Inc(P); Continue; End;
    Break;
  End;
  B := P;
End;

{ valeur d'une clause (LABEL, DESCRIPTION...) dans [A, B) ; '' si absente }
Function ClauseText(A, B : LongInt; W : String) : String;
Var I, E : LongInt;
Begin
  ClauseText := '';
  I := A;
  While I < B Do
  Begin
    If IsW(I, W) Then
    Begin
      E := ExprEnd(I + 1, '');
      If E > B Then E := B;
      ClauseText := LitText(I + 1, E);
      Exit;
    End;
    Inc(I);
  End;
End;

Function HasClause(A, B : LongInt; W : String) : Boolean;
Var I : LongInt;
Begin
  HasClause := False;
  For I := A To B - 1 Do If IsW(I, W) And Not IsSC(I - 1, '.') Then Begin HasClause := True; Exit; End;
End;

{ appels P4RegRule / P4RegCheck des clauses [A, B) du champ courant (F = P4NFields) }
Procedure RegClauses(T : String; A, B : LongInt);
Var I, E, J : LongInt; U, S, V : String;
Begin
  I := A;
  While I < B Do
  Begin
    U := TU(I);
    If (U = 'REQUIRED') Or (U = 'OBLIGATORY') Then Emit('P4RegRule(' + T + ', P4RF, P4R_REQUIRED, '''', '''');')
    Else If U = 'UNIQUE' Then Emit('P4RegRule(' + T + ', P4RF, P4R_UNIQUE, '''', '''');')
    Else If U = 'READONLY' Then Emit('P4RegRule(' + T + ', P4RF, P4R_READONLY, '''', '''');')
    Else If U = 'RANGE' Then
    Begin
      E := ExprEnd(I + 1, '');
      J := ExprEnd(E + 1, '');
      Emit('P4RegRule(' + T + ', P4RF, P4R_RANGE, ' + Quote(LitText(I + 1, E)) + ', ' + Quote(LitText(E + 1, J)) + ');');
      I := J; Continue;
    End
    Else If (U = 'MINIMUM') Or (U = 'MIN') Or (U = 'MAXIMUM') Or (U = 'MAX') Then
    Begin
      E := ExprEnd(I + 1, '');
      If U[3] = 'N' Then S := 'P4R_MIN' Else S := 'P4R_MAX';
      Emit('P4RegRule(' + T + ', P4RF, ' + S + ', ' + Quote(LitText(I + 1, E)) + ', '''');');
      I := E; Continue;
    End
    Else If U = 'PATTERN' Then
    Begin
      Emit('P4RegRule(' + T + ', P4RF, P4R_PATTERN, ' + Quote(LitText(I + 1, I + 2)) + ', '''');');
      I := I + 2; Continue;
    End
    Else If U = 'VALUES' Then
    Begin
      E := MatchClose(I + 1);
      J := I + 2; S := '';
      While J < E - 1 Do
      Begin
        V := LitText(J, ExprEnd(J, ''));
        If S <> '' Then S := S + ',';
        S := S + V;
        J := ExprEnd(J, '');
        If IsSC(J, ',') Then Inc(J) Else Break;
      End;
      Emit('P4RegRule(' + T + ', P4RF, P4R_VALUES, ' + Quote(S) + ', '''');');
      I := E; Continue;
    End
    Else If U = 'DEFAULT' Then
    Begin
      E := ExprEnd(I + 1, '');
      Emit('P4RegRule(' + T + ', P4RF, P4R_DEFAULT, ' + Quote(LitText(I + 1, E)) + ', '''');');
      I := E; Continue;
    End
    Else If U = 'VALIDATE' Then
    Begin
      If FindSym(TU(I + 1)) = 0 Then ErrAt(I + 1, 'fonction de validation inconnue : ' + TT(I + 1));
      Emit('P4RegCheck(' + T + ', P4RF, ' + TT(I + 1) + ');');
      I := I + 2; Continue;
    End
    Else If (U = 'REFERENCE') Or (U = 'REFERENCES') Then
    Begin
      S := TT(I + 1); J := I + 2;
      If (FindRec(Up(S)) > 0) Then S := Recs[FindRec(Up(S))].Sql;
      If IsSC(J, '.') Or IsSC(J, '(') Then Begin S := S + '.' + TT(J + 1); J := J + 2; If IsSC(J, ')') Then Inc(J); End;
      Emit('P4RegRule(' + T + ', P4RF, P4R_REFERENCE, ' + Quote(S) + ', '''');');
      I := J; Continue;
    End;
    Inc(I);
  End;
End;

{ ---- types ---- }
Function ParseType : LongInt; Forward;
Procedure ParseRecFields(R : LongInt); Forward;

Function NewRec(Name : String) : LongInt;
Begin
  If NRec >= MaxRec Then
  Begin
    WriteLn('PASCAL4 : trop de types enregistrement');
    Halt(1);
  End;
  Inc(NRec);
  Recs[NRec].Name := Name; Recs[NRec].Sql := Name; Recs[NRec].Persist := False;
  Recs[NRec].First := NFld + 1; Recs[NRec].Count := 0; Recs[NRec].Id := 0; Recs[NRec].Lbl := '';
  Recs[NRec].Abs_ := False;
  NewRec := NRec;
End;

Function ScalarTI(U : String) : LongInt;
Var T : LongInt;
Begin
  T := 0;
  If (U = 'INTEGER') Or (U = 'LONGINT') Then T := NewTI(bkInt, ctScalar, 'LongInt')
  Else If (U = 'SHORTINT') Or (U = 'SMALLINT') Then T := NewTI(bkInt, ctScalar, U)
  Else If (U = 'WORD') Or (U = 'BYTE') Or (U = 'CARDINAL') Or (U = 'LONGWORD') Then T := NewTI(bkUInt, ctScalar, U)
  Else If (U = 'REAL') Or (U = 'DOUBLE') Or (U = 'EXTENDED') Then T := NewTI(bkReal, ctScalar, 'Double')
  Else If U = 'SINGLE' Then T := NewTI(bkReal, ctScalar, 'Single')
  Else If U = 'CHAR' Then T := NewTI(bkChar, ctScalar, 'Char')
  Else If U = 'BOOLEAN' Then T := NewTI(bkBool, ctScalar, 'Boolean')
  Else If (U = 'STRING') Or (U = 'SHORTSTRING') Then
  Begin
    T := NewTI(bkStr, ctScalar, 'String'); TIs^[T].Size := 256;
  End
  Else If U = 'DATE' Then T := NewTI(bkDate, ctScalar, 'LongInt')
  Else If U = 'TIME' Then T := NewTI(bkTime, ctScalar, 'LongInt')
  Else If U = 'DATETIME' Then T := NewTI(bkDTime, ctScalar, 'Double')
  Else If U = 'TIMESTAMP' Then T := NewTI(bkTStamp, ctScalar, 'Double')
  Else If U = 'CURSOR' Then T := NewTI(bkInt, ctCursor, 'LongInt')
  Else If U = 'TEXT' Then T := NewTI(bkOther, ctFile, 'Text')
  Else If U = 'POINTER' Then T := NewTI(bkOther, ctPtr, 'Pointer');
  ScalarTI := T;
End;

Function NumLit(S : String; Def : LongInt) : LongInt;
Var V, C : LongInt;
Begin
  Val(S, V, C);
  If C <> 0 Then V := Def;
  NumLit := V;
End;

{ liste de champs de cle : KEY a, b / KEY a b / DEFAULT KEY }
Function ParseKeyList(R : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (TK(P) = tkId) And Not IsW(P, 'INITIAL') And Not IsW(P, 'WITH') Do
  Begin
    If (R > 0) And (FindFld(R, TU(P)) = 0) And (TU(P) <> 'TABLE_LINE') Then Err('champ de cl'#130' inconnu : ' + TT(P));
    If S <> '' Then S := S + ',';
    S := S + TT(P);
    Inc(P);
    Accept(',');
  End;
  ParseKeyList := S;
End;

Function ParseType : LongInt;
Var T, E, A, R, I, K : LongInt; U, S, Key : String; Kind : Byte;
Begin
  ParseType := 0;
  AcceptW('PACKED');
  U := TU(P);
  { ^T }
  If IsSC(P, '^') Then
  Begin
    Inc(P);
    S := ExpectId;
    T := NewTI(bkOther, ctPtr, '^' + S);
    I := FindSym(Up(S));
    If (I > 0) And ((Syms^[I].K = skType) Or (Syms^[I].K = skDomain)) Then TIs^[T].Elem := Syms^[I].TI;
    ParseType := T; Exit;
  End;
  { enumeration }
  If IsSC(P, '(') Then
  Begin
    A := P;
    E := MatchClose(P);
    S := '(';
    Inc(P);
    K := 0;
    While P < E - 1 Do
    Begin
      If TK(P) = tkId Then
      Begin
        I := AddSym(TT(P), skConst, 0);
        Syms^[I].TI := tiInt;
        If K > 0 Then S := S + ', ';
        S := S + TT(P); Inc(K);
      End;
      Inc(P);
    End;
    P := E;
    ParseType := NewTI(bkOther, ctOther, S + ')');
    Exit;
  End;
  { intervalle }
  If (TK(P) = tkNum) Or IsSC(P, '-') Or (TK(P) = tkStr) Or
     ((TK(P) = tkId) And IsS(P + 1, '..')) Then
  Begin
    A := P;
    P := ExprEnd(P, '');
    Expect('..');
    P := ExprEnd(P, '');
    If TK(A) = tkStr Then T := NewTI(bkChar, ctScalar, TrExpr(A, P))
    Else T := NewTI(bkInt, ctScalar, TrExpr(A, P));
    ParseType := T; Exit;
  End;
  If TK(P) <> tkId Then Begin Err('type attendu au lieu de "' + TT(P) + '"'); Inc(P); ParseType := tiInt; Exit; End;
  I := FindSym(U);
  If (I > 0) And ((Syms^[I].K = skType) Or (Syms^[I].K = skDomain)) Then
  Begin
    Inc(P);
    ParseType := Syms^[I].TI;
    Exit;
  End;
  If (U = 'ARRAY') Then
  Begin
    Inc(P);
    S := '';
    K := 1;
    If IsSC(P, '[') Then
    Begin
      E := MatchClose(P);
      S := '[' + TrExpr(P + 1, E - 1) + ']';
      For I := P + 1 To E - 2 Do If IsSC(I, ',') Then Inc(K);
      P := E;
    End;
    ExpectW('OF');
    If IsW(P, 'CONST') Then Begin Inc(P); T := NewTI(bkOther, ctOther, 'Array Of Const'); ParseType := T; Exit; End;
    E := ParseType;
    If TICat(E) = ctTab Then Err('tableau de tables internes non permis');
    T := NewTI(bkOther, ctArr, 'Array' + S + ' Of ' + TIPas(E));
    TIs^[T].Elem := E; TIs^[T].Prec := K;
    ParseType := T; Exit;
  End;
  If U = 'SET' Then
  Begin
    Inc(P); ExpectW('OF');
    E := ParseType;
    ParseType := NewTI(bkOther, ctOther, 'Set Of ' + TIPas(E));
    Exit;
  End;
  If U = 'FILE' Then
  Begin
    Inc(P);
    If AcceptW('OF') Then
    Begin
      E := ParseType;
      ParseType := NewTI(bkOther, ctFile, 'File Of ' + TIPas(E));
    End
    Else ParseType := NewTI(bkOther, ctFile, 'File');
    Exit;
  End;
  If (U = 'PROCEDURE') Or (U = 'FUNCTION') Then
  Begin
    A := P;
    While Not AtEnd And Not IsSC(P, ';') Do
    Begin
      If IsSC(P, '(') Then P := MatchClose(P) Else Inc(P);
    End;
    S := '';
    For I := A To P - 1 Do S := Glue(S, TT(I), Toks^[I].Sp);
    ParseType := NewTI(bkOther, ctOther, S);
    Exit;
  End;
  If (U = 'STRING') And IsSC(P + 1, '[') Then
  Begin
    P := P + 2;
    A := P;
    P := ExprEnd(P, '');
    E := P;
    S := TrExpr(A, P);
    Expect(']');
    T := NewTI(bkStr, ctScalar, 'String[' + S + ']');
    { la longueur lue avant le ']' (sinon 255 : String[20] etait vu comme String) }
    TIs^[T].Size := NumLit(LitText(A, E), 255) + 1;
    ParseType := T; Exit;
  End;
  If (U = 'DECIMAL') Or (U = 'NUMERIC') Or (U = 'DEC') Or (U = 'CURRENCY') Or (U = 'QUANTITY') Or
     (U = 'CURR') Or (U = 'QUAN') Then
  Begin
    Inc(P);
    If (U = 'CURRENCY') Or (U = 'CURR') Then T := NewTI(bkCur, ctScalar, 'Double')
    Else If (U = 'QUANTITY') Or (U = 'QUAN') Then T := NewTI(bkQty, ctScalar, 'Double')
    Else T := NewTI(bkDec, ctScalar, 'Double');
    TIs^[T].Prec := 15; TIs^[T].Dec := 2;
    If TIs^[T].Bk = bkQty Then TIs^[T].Dec := 3;
    If Accept('[') Or Accept('(') Then
    Begin
      K := 0;
      While Not AtEnd And Not IsSC(P, ']') And Not IsSC(P, ')') Do
      Begin
        If TK(P) = tkStr Then TIs^[T].Unit_ := StrVal(TT(P))
        Else If TK(P) = tkNum Then
        Begin
          If K = 0 Then TIs^[T].Prec := NumLit(TT(P), 15) Else TIs^[T].Dec := NumLit(TT(P), 2);
          Inc(K);
        End
        Else If TK(P) = tkId Then TIs^[T].Unit_ := Up(TT(P))
        Else If Not IsSC(P, ',') Then Err('DECIMAL[p, s] : "' + TT(P) + '" inattendu');
        Inc(P);
      End;
      If Not Accept(']') Then Expect(')');
    End;
    If (TIs^[T].Dec < 0) Or (TIs^[T].Dec > 9) Then Err('nombre de d'#130'cimales de 0 '#133' 9');
    ParseType := T; Exit;
  End;
  { tables internes }
  Kind := 0;
  If (U = 'STANDARD') Or (U = 'SORTED') Or (U = 'HASHED') Then
  Begin
    If U = 'SORTED' Then Kind := 1 Else If U = 'HASHED' Then Kind := 2;
    Inc(P);
    U := TU(P);
    If U <> 'TABLE' Then Err('TABLE attendu');
  End;
  If (U = 'TABLE') And IsW(P + 1, 'OF') Then
  Begin
    P := P + 2;
    E := ParseType;
    If TICat(E) = ctTab Then Err('table de tables non permise');
    T := NewTI(bkOther, ctTab, 'P4TTable');
    TIs^[T].Elem := E; TIs^[T].TKind := Kind;
    R := 0;
    If TICat(E) = ctRec Then R := TIs^[E].Rec;
    Key := '';
    While True Do
    Begin
      If AcceptW('WITH') Then Continue;
      If AcceptW('UNIQUE') Then Continue;
      If AcceptW('NONUNIQUE') Then Continue;
      If IsW(P, 'NON') And IsSC(P + 1, '-') Then Begin P := P + 3; Continue; End;
      If AcceptW('DEFAULT') Then Begin ExpectW('KEY'); Key := ''; Continue; End;
      If AcceptW('EMPTY') Then Begin ExpectW('KEY'); Continue; End;
      If AcceptW('KEY') Then Begin AcceptW('COMPONENTS'); Key := ParseKeyList(R); Continue; End;
      If AcceptW('INITIAL') Then Begin ExpectW('SIZE'); ParseExpr(''); Continue; End;
      Break;
    End;
    { cle par defaut : champs non numeriques (SORTED, HASHED) }
    If (Key = '') And (Kind > 0) And (R > 0) Then
    Begin
      For I := Recs[R].First To Recs[R].First + Recs[R].Count - 1 Do
        If Not IsNumBk(TIBk(Flds^[I].TI)) And (TICat(Flds^[I].TI) = ctScalar) Then
        Begin
          If Key <> '' Then Key := Key + ',';
          Key := Key + Flds^[I].Name;
        End;
      If (Key = '') And (Recs[R].Count > 0) Then Key := Flds^[Recs[R].First].Name;
    End;
    TIs^[T].TKey := Key;
    PtrTypeOf(E);
    ParseType := T; Exit;
  End;
  If (U = 'RANGE') And IsW(P + 1, 'OF') Then
  Begin
    P := P + 2;
    E := ParseType;
    T := NewTI(bkOther, ctSel, 'P4TSelOpt');
    TIs^[T].Elem := E;
    ParseType := T; Exit;
  End;
  T := ScalarTI(U);
  If T > 0 Then
  Begin
    Inc(P);
    ParseType := T; Exit;
  End;
  If U = 'RECORD' Then
  Begin
    Err('type enregistrement anonyme : le d'#130'clarer dans une section TYPE');
    ParseType := tiInt; Exit;
  End;
  Err('type inconnu : ' + TT(P));
  Inc(P);
  ParseType := tiInt;
End;

{ genre de table (P4T_*) et genre d'element }
Function TabInitText(V : String; T : LongInt) : String;
Var E, R : LongInt; Spec : String;
Begin
  E := TIs^[T].Elem;
  If TICat(E) = ctRec Then
  Begin
    R := TIs^[E].Rec;
    If TIs^[T].TKey <> '' Then Spec := KeySpecText(E, TIs^[T].TKey) Else Spec := '''''';
  End
  Else Spec := '#0';
  If R = 0 Then ;
  TabInitText := 'P4TabInit(' + V + ', SizeOf(' + TIPas(E) + '), ' + TidOf(E) + ', ' + IStr(TIs^[T].TKind) + ', ' +
                 IStr(TIBk(E)) + ', ' + Spec + ');';
End;

{ champs d'un enregistrement jusqu'a END (ajoutes ensemble a la fin : les
  champs d'un enregistrement imbrique sont ajoutes avant) }
Procedure ParseRecFields(R : LongInt);
Const MaxRF = 64;
Var Names : Array[1..32] Of String[40]; N, I, T, CA, CB, F, Sy, NF : LongInt; S, L : String;
    FN : Array[1..MaxRF] Of String[40];
    FT, FA, FB : Array[1..MaxRF] Of LongInt;
Begin
  Inc(Indent);
  NF := 0;
  While Not AtEnd And Not IsW(P, 'END') Do
  Begin
    If Accept(';') Then Continue;
    If IsW(P, 'CASE') Then Begin Err('partie variante (CASE) non prise en charge'); SkipToSemi; Continue; End;
    N := 0;
    Repeat
      If N < 32 Then Begin Inc(N); Names[N] := ExpectId; End;
    Until Not Accept(',');
    Expect(':');
    S := '';
    For I := 1 To N Do Begin If I > 1 Then S := S + ', '; S := S + Names[I]; End;
    If IsW(P, 'RECORD') Then
    Begin
      Inc(P);
      Emit(S + ' : Record');
      I := NewRec('');
      T := NewTI(bkRec, ctRec, '');
      TIs^[T].Rec := I;
      ParseRecFields(I);
      ExpectW('END');
      Emit('End;');
      CA := P; CB := P;
    End
    Else
    Begin
      T := ParseType;
      If TICat(T) = ctTab Then Err('table interne dans un enregistrement : non prise en charge');
      ParseClauses(CA, CB);
      FlushPend('');
      Emit(S + ' : ' + TIPas(T) + ';');
    End;
    For I := 1 To N Do
      If NF < MaxRF Then
      Begin
        Inc(NF); FN[NF] := Names[I]; FT[NF] := T; FA[NF] := CA; FB[NF] := CB;
      End
      Else Err('trop de champs dans l''enregistrement (64 au plus)');
    If Not Accept(';') Then If Not IsW(P, 'END') Then Err('";" attendu au lieu de "' + TT(P) + '"');
  End;
  Recs[R].First := NFld + 1;
  Recs[R].Count := NF;
  For I := 1 To NF Do
  Begin
    If NFld >= MaxFld Then Begin WriteLn('PASCAL4 : trop de champs'); Halt(1); End;
    Inc(NFld); F := NFld;
    T := FT[I]; CA := FA[I]; CB := FB[I];
    Flds^[F].Name := FN[I]; Flds^[F].TI := T;
    L := ClauseText(CA, CB, 'LABEL');
    If L = '' Then L := ClauseText(CA, CB, 'DESCRIPTION');
    Flds^[F].DomA := 0; Flds^[F].DomB := 0;
    Sy := TIs^[T].Dom;
    If Sy > 0 Then
    Begin
      Flds^[F].DomA := Syms^[Sy].Extra; Flds^[F].DomB := Syms^[Sy].Extra2;
      If L = '' Then L := ClauseText(Syms^[Sy].Extra, Syms^[Sy].Extra2, 'DESCRIPTION');
      If L = '' Then L := ClauseText(Syms^[Sy].Extra, Syms^[Sy].Extra2, 'LABEL');
    End;
    Flds^[F].Lbl := L;
    Flds^[F].Key := HasClause(CA, CB, 'KEY');
    Flds^[F].ClA := CA; Flds^[F].ClB := CB;
    Flds^[F].Addr := '';
  End;
  Dec(Indent);
End;

{ declaration d'un type enregistrement nomme (global : enregistre a l'execution) }
Function DeclRecord(Name : String; Persist : Boolean) : LongInt;
Var R, T, Sy : LongInt;
Begin
  R := NewRec(Name);
  T := NewTI(bkRec, ctRec, Name);
  TIs^[T].Rec := R; TIs^[T].Nm := Name;
  Sy := AddSym(Name, skType, T);
  Emit(Name + ' = Record');
  ParseRecFields(R);
  ExpectW('END');
  Recs[R].Persist := Persist;
  While True Do
  Begin
    If AcceptW('NAME') Or AcceptW('SQLNAME') Then
    Begin
      If TK(P) = tkStr Then Recs[R].Sql := StrVal(TT(P)) Else Recs[R].Sql := TT(P);
      Inc(P);
    End
    Else If AcceptW('PERSISTENT') Then Recs[R].Persist := True
    Else If AcceptW('LABEL') Or AcceptW('DESCRIPTION') Then Begin Recs[R].Lbl := StrVal(TT(P)); Inc(P); End
    Else Break;
  End;
  Emit('End;');
  Emit('P4P_' + Name + ' = ^' + Name + ';');
  TIs^[T].PtrN := 'P4P_' + Name;
  If Level = 0 Then
  Begin
    Inc(NTypeId);
    Recs[R].Id := NTypeId;
    If NPendConst < 64 Then Begin Inc(NPendConst); PendConst[NPendConst] := 'P4TY_' + Name + ' = ' + IStr(NTypeId) + ';'; End;
  End;
  If Sy = 0 Then ;
  DeclRecord := T;
End;

Procedure FlushConsts;
Var I : LongInt;
Begin
  If NPendConst = 0 Then Exit;
  Emit('Const');
  For I := 1 To NPendConst Do Emit('  ' + PendConst[I]);
  NPendConst := 0;
End;

Procedure ParseTypeSection;
Var Name : String; T, T2, Sy : LongInt;
Begin
  Inc(P);
  Emit('Type');
  Inc(Indent);
  While (TK(P) = tkId) And IsSC(P + 1, '=') Do
  Begin
    Name := TT(P);
    P := P + 2;
    If IsW(P, 'RECORD') Or (IsW(P, 'PACKED') And IsW(P + 1, 'RECORD')) Then
    Begin
      AcceptW('PACKED'); Inc(P);
      T := DeclRecord(Name, False);
    End
    Else
    Begin
      T := ParseType;
      T2 := CopyTI(T);
      TIs^[T2].Nm := Name;
      If TICat(T) = ctRec Then TIs^[T2].PtrN := PtrTypeOf(T);
      Sy := AddSym(Name, skType, T2);
      FlushPend('Type');
      If TICat(T) = ctTab Then Emit(Name + ' = P4TTable;')
      Else If TICat(T) = ctSel Then Emit(Name + ' = P4TSelOpt;')
      Else Emit(Name + ' = ' + TIs^[T].Pas^ + ';');
      If Sy = 0 Then ;
    End;
    Expect(';');
  End;
  Dec(Indent);
  FlushPend('Type');
  FlushConsts;
End;

Procedure ParseConstSection;
Var Name, S : String; A, T, Sy : LongInt; Op : Boolean;
Begin
  Inc(P);
  Op := False;
  Inc(Indent);
  While (TK(P) = tkId) And (IsSC(P + 1, '=') Or IsSC(P + 1, ':')) Do
  Begin
    Name := TT(P);
    Inc(P);
    T := 0;
    If Accept(':') Then
    Begin
      T := ParseType;
      OpenSect('Const', Op);
      Expect('=');
      A := P;
      If IsSC(P, '(') Then P := MatchClose(P) Else P := ExprEnd(P, '');
      Sy := AddSym(Name, skVar, T);
      Emit(Name + ' : ' + TIPas(T) + ' = ' + TrExpr(A, P) + ';');
    End
    Else
    Begin
      Expect('=');
      A := P;
      P := ExprEnd(P, '');
      S := TrExpr(A, P);
      T := ExprTI(A, P);
      If T = 0 Then T := tiInt;
      Sy := AddSym(Name, skConst, T);
      Syms^[Sy].Extra := A; Syms^[Sy].Extra2 := P;
      OpenSect('Const', Op);
      Emit(Name + ' = ' + S + ';');
    End;
    Expect(';');
  End;
  Dec(Indent);
End;

{ section VAR (et SECTION PARAMETERS / SELECTOPTIONS) }
Procedure ParseVarSection(Kind : LongInt);
Var Names : Array[1..32] Of String[40]; N, I, T, CA, CB, Sy, St, E : LongInt; S, Df : String; Op : Boolean;
Begin
  Inc(P);
  Op := False;
  Inc(Indent);
  While (TK(P) = tkId) And (IsSC(P + 1, ':') Or IsSC(P + 1, ',')) Do
  Begin
    N := 0;
    Repeat
      If N < 32 Then Begin Inc(N); Names[N] := ExpectId; End;
    Until Not Accept(',');
    Expect(':');
    St := P;
    T := ParseType;
    If Kind = 2 Then
    Begin
      { SELECTOPTIONS : intervalle de valeurs du type }
      E := T;
      T := NewTI(bkOther, ctSel, 'P4TSelOpt');
      TIs^[T].Elem := E;
    End;
    ParseClauses(CA, CB);
    Df := '';
    If Accept('=') Then
    Begin
      St := P; P := ExprEnd(P, ''); Df := TrExpr(St, P);
    End;
    OpenSect('Var', Op);
    S := '';
    For I := 1 To N Do Begin If I > 1 Then S := S + ', '; S := S + Names[I]; End;
    If TICat(T) = ctTab Then Emit(S + ' : P4TTable;')
    Else If TICat(T) = ctSel Then Emit(S + ' : P4TSelOpt;')
    Else Emit(S + ' : ' + TIPas(T) + ';');
    For I := 1 To N Do
    Begin
      If Kind = 0 Then Sy := AddSym(Names[I], skVar, T) Else Sy := AddSym(Names[I], skParam, T);
      If (CB > CA) Or (TIs^[T].Dom > 0) Then Begin Syms^[Sy].Extra := CA; Syms^[Sy].Extra2 := CB; End;
      If TICat(T) = ctTab Then
      Begin
        If Level = 0 Then AddInit(TabInitText(Names[I], T))
        Else AddLocInit(TabInitText(Names[I], T));
      End;
      If Df <> '' Then
      Begin
        If Level = 0 Then AddInit(Names[I] + ' := ' + Df + ';') Else AddLocInit(Names[I] + ' := ' + Df + ';');
      End;
      If (Kind = 0) And (Level = 0) And ((CB > CA) Or (TIs^[T].Dom > 0)) And (TICat(T) = ctScalar) And (NVL < MaxVL) Then
      Begin
        Inc(NVL); VLSym[NVL] := Sy; VLA[NVL] := CA; VLB[NVL] := CB;
        If HasClause(CA, CB, 'DEFAULT') Then
          AddInit(Names[I] + ' := ' + FromTxt(Quote(ClauseText(CA, CB, 'DEFAULT')), T) + ';');
      End;
      If (Kind > 0) And (NPL < MaxVL) Then
      Begin
        Inc(NPL); PLSym[NPL] := Sy; PLA[NPL] := CA; PLB[NPL] := CB; PLSel[NPL] := Kind = 2;
        Syms^[Sy].Extra := CA; Syms^[Sy].Extra2 := CB;
      End;
      If (Level > 0) And (TICat(T) = ctScalar) And HasClause(CA, CB, 'DEFAULT') Then
        AddLocInit(Names[I] + ' := ' + FromTxt(Quote(ClauseText(CA, CB, 'DEFAULT')), T) + ';');
    End;
    If Not Accept(';') Then Begin Err('";" attendu au lieu de "' + TT(P) + '"'); SkipToSemi; Accept(';'); End;
  End;
  Dec(Indent);
End;

{ FIELD-SYMBOLS <fs> : type }
Procedure ParseFieldSymbols;
Var Name : String; T, Sy : LongInt; Pt : String; Op : Boolean;
Begin
  Inc(P);
  Op := False;
  Inc(Indent);
  While IsSC(P, '<') Do
  Begin
    Inc(P);
    Name := ExpectId;
    Expect('>');
    If Not Accept(':') Then ExpectW('TYPE');
    If AcceptW('ANY') Then T := 0 Else T := ParseType;
    If T = 0 Then Pt := 'Pointer' Else Pt := PtrTypeOf(T);
    OpenSect('Var', Op);
    Emit('P4FS_' + Name + ' : ' + Pt + ';');
    Sy := AddSym(Name, skFS, T);
    If Level = 0 Then AddInit('P4FS_' + Name + ' := Nil;');
    Accept(';');
  End;
  Dec(Indent);
End;

{ DOMAIN Nom = type ; clauses ; END ; }
Procedure ParseDomain;
Var Name : String; T, T2, Sy, CA, CB : LongInt;
Begin
  Inc(P);
  Name := ExpectId;
  Expect('=');
  T := ParseType;
  T2 := CopyTI(T);
  TIs^[T2].Nm := Name;
  ParseClauses(CA, CB);
  Accept(';');
  If IsW(P, 'END') Then Begin Inc(P); Accept(';'); End;
  Sy := AddSym(Name, skDomain, T2);
  Syms^[Sy].Extra := CA; Syms^[Sy].Extra2 := CB;
  TIs^[T2].Dom := Sy;
  If TICat(T) = ctRec Then TIs^[T2].PtrN := PtrTypeOf(T);
  FlushPend('');
  Emit('Type');
  Emit('  ' + Name + ' = ' + TIs^[T].Pas^ + ';');
End;

{ TABLE Nom [NAME 'sql'] ; champs ; END ; (table persistante de la base) }
Procedure ParsePersistTable;
Var Name, SqlN : String; T : LongInt;
Begin
  Inc(P);
  Name := ExpectId;
  SqlN := '';
  If AcceptW('NAME') Or AcceptW('SQLNAME') Then
  Begin
    If TK(P) = tkStr Then SqlN := StrVal(TT(P)) Else SqlN := TT(P);
    Inc(P);
  End;
  Accept(';');
  Emit('Type');
  Inc(Indent);
  T := DeclRecord(Name, True);
  Dec(Indent);
  Accept(';');
  If SqlN <> '' Then Recs[TIs^[T].Rec].Sql := SqlN;
  FlushConsts;
End;


{ ======================= routines, blocs de Pascal/4, programme ======================= }
Procedure ParseDecls; Forward;

Var
  BodyPre, BodyPost : Array[1..64] Of String[250];
  NBodyPre, NBodyPost : LongInt;
  ProgTitleE : String;      { titre (expression Pascal) }

{ corps d'une routine : declarations locales, BEGIN ... END ; Level deja augmente }
Procedure RoutineBody;
Var Mark, I : LongInt;
Begin
  ParseDecls;
  If Not IsW(P, 'BEGIN') Then Err('BEGIN attendu au lieu de "' + TT(P) + '"');
  Inc(P);
  Mark := NOut + 1;
  Emit('Begin');
  Inc(Indent);
  EmitLocInit(Level);
  For I := 1 To NBodyPre Do Emit(BodyPre[I]);
  NBodyPre := 0;
  TrStmtList('|END|');
  For I := 1 To NBodyPost Do Emit(BodyPost[I]);
  NBodyPost := 0;
  EmitLocFree(Level);
  Dec(Indent);
  ExpectW('END');
  Emit('End;');
  FlushTemps(Level, Mark, Indent);
End;

{ liste des parametres d'une routine (symboles au niveau courant) }
Function ParseParams : String;
Var S, G, Md, Names : String; NN, I, T, Sy : LongInt; Nm : Array[1..32] Of String[40];
Begin
  S := '';
  Expect('(');
  While Not AtEnd And Not IsSC(P, ')') Do
  Begin
    Md := '';
    If AcceptW('VAR') Then Md := 'Var '
    Else If AcceptW('CONST') Then Md := 'Const '
    Else If AcceptW('OUT') Then Md := 'Var ';
    NN := 0;
    Repeat
      If NN < 32 Then Begin Inc(NN); Nm[NN] := ExpectId; End;
    Until Not Accept(',');
    Names := '';
    For I := 1 To NN Do Begin If I > 1 Then Names := Names + ', '; Names := Names + Nm[I]; End;
    T := 0;
    If Accept(':') Then
    Begin
      If IsW(P, 'ARRAY') And IsW(P + 1, 'OF') Then
      Begin
        P := P + 2;
        If AcceptW('CONST') Then G := 'Array Of Const'
        Else Begin T := ParseType; G := 'Array Of ' + TIPas(T); End;
        T := 0;
      End
      Else
      Begin
        T := ParseType;
        If TICat(T) = ctTab Then Begin G := 'P4TTable'; Md := 'Var '; End
        Else If TICat(T) = ctSel Then Begin G := 'P4TSelOpt'; Md := 'Var '; End
        Else If (TIBk(T) = bkStr) And (TIs^[T].Nm = '') Then G := 'String'
        Else G := TIPas(T);
      End;
      G := Names + ' : ' + G;
    End
    Else G := Names;
    If Accept('=') Then G := G + ' = ' + ParseExpr('');
    For I := 1 To NN Do
    Begin
      Sy := AddSym(Nm[I], skVar, T);
    End;
    If S <> '' Then S := S + '; ';
    S := S + Md + G;
    If Not Accept(';') Then Break;
  End;
  Expect(')');
  ParseParams := '(' + S + ')';
End;

Procedure ParseRoutine;
Var IsFn, Fwd : Boolean; Name, Hdr, Pr, D : String; Sy, RT, I : LongInt;
Begin
  IsFn := IsW(P, 'FUNCTION');
  Inc(P);
  Name := ExpectId;
  Sy := FindSym(Up(Name));
  If (Sy > 0) And (Syms^[Sy].Level = Level) And (Syms^[Sy].K In [skProc, skFunc]) And (Syms^[Sy].Extra2 = 1) Then
    Syms^[Sy].Extra2 := 0
  Else
  Begin
    If IsFn Then Sy := AddSym(Name, skFunc, 0) Else Sy := AddSym(Name, skProc, 0);
  End;
  Inc(Level);
  Pr := '';
  If IsSC(P, '(') Then Pr := ParseParams;
  RT := 0;
  If IsFn And Accept(':') Then
  Begin
    RT := ParseType;
    Syms^[Sy].TI := RT;
  End;
  Accept(';');
  If IsFn Then Hdr := 'Function ' + Name + Pr + ' : ' + TIPas(RT) + ';'
  Else Hdr := 'Procedure ' + Name + Pr + ';';
  If IsFn And (TICat(RT) In [ctTab, ctSel]) Then Err('une fonction ne peut pas renvoyer une table');
  FlushPend('');
  Emit(Hdr);
  Fwd := False;
  While True Do
  Begin
    If AcceptW('FORWARD') Then Begin Emit('Forward;'); Fwd := True; Accept(';'); End
    Else If IsW(P, 'EXTERNAL') Then
    Begin
      D := '';
      While Not AtEnd And Not IsSC(P, ';') Do Begin D := Glue(D, TT(P), True); Inc(P); End;
      Emit(D + ';'); Accept(';');
      Fwd := True;
    End
    Else If AcceptW('FAR') Or AcceptW('NEAR') Or AcceptW('INLINE') Then Accept(';')
    Else If AcceptW('CDECL') Or AcceptW('STDCALL') Or AcceptW('PASCAL') Then Accept(';')
    Else Break;
  End;
  If Fwd Then
  Begin
    If Not IsW(P - 2, 'EXTERNAL') Then Syms^[Sy].Extra2 := 1;
    PopLevel(Level); Dec(Level);
    Exit;
  End;
  RoutineBody;
  Accept(';');
  PopLevel(Level); Dec(Level);
  If I = 0 Then ;
End;

{ ON evenement [;] [declarations] BEGIN ... END ; }
Procedure ParseEvent;
Var U, N : String;
Begin
  Inc(P);
  U := TU(P);
  N := '';
  If U = 'INITIALIZATION' Then Begin N := 'Initialization'; EvInit := True; End
  Else If (U = 'VALIDATE') Or (U = 'ATSELECTIONSCREEN') Or (U = 'SELECTIONSCREEN') Then Begin N := 'Validate'; EvValidate := True; End
  Else If (U = 'START') Or (U = 'STARTOFSELECTION') Then Begin N := 'Start'; EvStart := True; End
  Else If (U = 'FINISH') Or (U = 'ENDOFSELECTION') Then Begin N := 'Finish'; EvFinish := True; End
  Else If (U = 'PAGEHEADER') Or (U = 'TOPOFPAGE') Then Begin N := 'PageHeader'; EvPageHeader := True; End
  Else If (U = 'PAGEFOOTER') Or (U = 'ENDOFPAGE') Then Begin N := 'PageFooter'; EvPageFooter := True; End
  Else If (U = 'LINESELECT') Or (U = 'ATLINESELECTION') Then Begin N := 'LineSelect'; EvLineSel := True; End
  Else If (U = 'COMMAND') Or (U = 'ATUSERCOMMAND') Then Begin N := 'Command'; EvCommand := True; End
  Else If (U = 'BEFOREOUTPUT') Or (U = 'PBO') Then Begin N := 'BeforeOutput'; EvBeforeOut := True; End
  Else If (U = 'AFTERINPUT') Or (U = 'PAI') Then Begin N := 'AfterInput'; EvAfterInput := True; End
  Else Begin Err(''#130'v'#130'nement inconnu : ' + TT(P)); N := 'Inconnu' + IStr(P); End;
  If FindSym(Up('P4On_' + N)) > 0 Then Err(''#130'v'#130'nement d'#130'fini deux fois : ' + TT(P));
  AddSym('P4On_' + N, skProc, 0);
  Inc(P);
  Accept(';');
  AcceptW('DO');
  Emit('Procedure P4On_' + N + ';');
  Inc(Level);
  RoutineBody;
  Accept(';');
  PopLevel(Level); Dec(Level);
End;

{ FUNCTION MODULE nom ; IMPORTING ... EXPORTING ... CHANGING ... [REMOTE] ; corps }
Procedure ParseFuncModule;
Var Name, U : String; Mode, I, T, Sy, NN, DA, DB2 : LongInt; Remote : Boolean; Nm : Array[1..32] Of String[40];
    S, Df : String;
Begin
  P := P + 2;
  Name := ExpectId;
  Accept(';');
  Remote := False;
  NBodyPre := 0; NBodyPost := 0;
  AddSym('P4FM_' + Name, skProc, 0);
  Emit('Procedure P4FM_' + Name + ';');
  Inc(Level);
  Mode := 0;
  While True Do
  Begin
    If AcceptW('IMPORTING') Then Mode := 1
    Else If AcceptW('EXPORTING') Then Mode := 2
    Else If AcceptW('CHANGING') Then Mode := 3
    Else If AcceptW('TABLES') Then Mode := 4
    Else If AcceptW('EXCEPTIONS') Or AcceptW('RAISING') Then
    Begin
      While (TK(P) = tkId) And Not IsW(P, 'VAR') And Not IsW(P, 'BEGIN') And Not IsW(P, 'REMOTE') And
            Not IsW(P, 'CONST') And Not IsW(P, 'TYPE') Do Begin Inc(P); Accept(','); End;
      Accept(';');
      Mode := 0;
    End
    Else If AcceptW('REMOTE') Then Begin Remote := True; AcceptW('ENABLED'); Accept(';'); End
    Else If (Mode > 0) And (TK(P) = tkId) And (IsSC(P + 1, ':') Or IsSC(P + 1, ',')) Then
    Begin
      NN := 0;
      Repeat
        If NN < 32 Then Begin Inc(NN); Nm[NN] := ExpectId; End;
      Until Not Accept(',');
      Expect(':');
      T := ParseType;
      If TICat(T) In [ctTab, ctSel, ctRec] Then Err('param'#138'tre de module : type simple attendu');
      Df := '';
      DA := 0;
      While True Do
      Begin
        If AcceptW('DEFAULT') Then Begin DA := P; P := ExprEnd(P, ''); DB2 := P; Df := TrExpr(DA, DB2); End
        Else If AcceptW('OPTIONAL') Then
        Else If AcceptW('VALUE') Then
        Else Break;
      End;
      FlushPend('');
      S := '';
      For I := 1 To NN Do Begin If I > 1 Then S := S + ', '; S := S + Nm[I]; End;
      Emit('Var ' + S + ' : ' + TIPas(T) + ';');
      For I := 1 To NN Do
      Begin
        Sy := AddSym(Nm[I], skVar, T);
        U := Quote(Up(Nm[I]));
        If (Mode = 1) Or (Mode = 3) Then
        Begin
          If NBodyPre < 64 Then
          Begin
            Inc(NBodyPre);
            If Df <> '' Then
              BodyPre[NBodyPre] := 'If P4ParHas(' + U + ') Then ' + Nm[I] + ' := ' + FromTxt('P4ParGet(' + U + ')', T) + ' Else ' + Nm[I] + ' := ' + Df + ';'
            Else
              BodyPre[NBodyPre] := Nm[I] + ' := ' + FromTxt('P4ParGet(' + U + ')', T) + ';';
          End;
        End
        Else If NBodyPre < 64 Then
        Begin
          Inc(NBodyPre);
          Case TIBk(T) Of
            bkStr : BodyPre[NBodyPre] := Nm[I] + ' := '''';';
            bkChar : BodyPre[NBodyPre] := Nm[I] + ' := '' '';';
            bkBool : BodyPre[NBodyPre] := Nm[I] + ' := False;';
          Else
            BodyPre[NBodyPre] := Nm[I] + ' := 0;';
          End;
        End;
        If ((Mode = 2) Or (Mode = 3)) And (NBodyPost < 64) Then
        Begin
          Inc(NBodyPost);
          BodyPost[NBodyPost] := 'P4ParSet(' + U + ', ' + TxtOf(Nm[I], T) + ');';
        End;
      End;
      Accept(';');
    End
    Else Break;
  End;
  RoutineBody;
  Accept(';');
  PopLevel(Level); Dec(Level);
  If Remote Then AddReg('P4RegFM(' + Quote(Up(Name)) + ', P4FM_' + Name + ', True);')
  Else AddReg('P4RegFM(' + Quote(Up(Name)) + ', P4FM_' + Name + ', False);');
End;

{ ---- blocs : saut d'un BEGIN ... END ---- }
Function SkipBlock(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  While TK(I) <> tkEOF Do
  Begin
    If IsW(I, 'BEGIN') Or IsW(I, 'CASE') Or IsW(I, 'TRY') Or IsW(I, 'RECORD') Then Inc(D)
    Else If IsW(I, 'END') Then
    Begin
      Dec(D);
      If D <= 0 Then Begin SkipBlock := I + 1; Exit; End;
    End;
    Inc(I);
  End;
  SkipBlock := I;
End;

{ ======================= REPORT ======================= }
Procedure ParseReport;
Const MaxLv = 8;
Var Name, Tab, Wa, Rw, Rp, Title, PW, PL, Sp, Np, Idx, Fst, Lv, NewR, S : String;
    TabT, RowT, SecH, SecD, SecF, SecPF, NLv, I, J, K, A, B : LongInt;
    SecS : Array[1..MaxLv] Of LongInt;
    GrpF : Array[1..MaxLv] Of String[40];
    Impl : Boolean; Mark, AfterP : LongInt; U : String;
Begin
  Inc(P);
  Name := ExpectId;
  Accept(';');
  AddSym(Name, skReport, 0);
  Tab := ''; Wa := ''; Title := Quote(Name); PW := '0'; PL := '-1'; Sp := ''; Np := '';
  SecH := 0; SecD := 0; SecF := 0; SecPF := 0; NLv := 0; TabT := 0; RowT := 0;
  While Not AtEnd And Not IsW(P, 'END') Do
  Begin
    If Accept(';') Then Continue;
    U := TU(P);
    If U = 'TITLE' Then Begin Inc(P); Title := ParseExpr(''); End
    Else If U = 'PAGEWIDTH' Then Begin Inc(P); PW := ParseExpr(''); End
    Else If U = 'PAGELENGTH' Then Begin Inc(P); PL := ParseExpr(''); End
    Else If (U = 'DATA') Or (U = 'SOURCE') Or ((U = 'LOOP') And IsW(P + 1, 'AT')) Then
    Begin
      Inc(P); AcceptW('AT');
      Tab := ParseTab; TabT := TabTI;
      If AcceptW('INTO') Then Wa := ParseDesig;
    End
    Else If (U = 'FOR') Then
    Begin
      Inc(P);
      A := P; P := DesigEnd(P); B := P;
      ExpectW('IN');
      Tab := ParseTab; TabT := TabTI;
      Wa := TrExpr(A, B);
    End
    Else If U = 'SORT' Then
    Begin
      Inc(P); ExpectW('BY');
      RowT := RowTI(TabT);
      While TK(P) = tkId Do
      Begin
        K := FieldIndex(RowT, TU(P));
        If K = 0 Then Err('champ inconnu : ' + TT(P));
        Inc(P);
        If AcceptW('DESCENDING') Then K := K + 128 Else AcceptW('ASCENDING');
        Sp := Sp + SpecChr(K);
        Accept(',');
      End;
    End
    Else If U = 'NEWPAGE' Then
    Begin
      Inc(P); AcceptW('BY');
      Np := ExpectId;
    End
    Else If (U = 'HEADER') Or (U = 'DETAIL') Or (U = 'FOOTER') Or (U = 'PAGEFOOTER') Or (U = 'SUBTOTAL') Then
    Begin
      Inc(P);
      If U = 'SUBTOTAL' Then
      Begin
        AcceptW('BY'); AcceptW('ON');
        If NLv < MaxLv Then Inc(NLv);
        GrpF[NLv] := ExpectId;
      End;
      Accept(';');
      If Not IsW(P, 'BEGIN') Then Begin Err('BEGIN attendu apr'#138's ' + U); SkipToSemi; Continue; End;
      If U = 'HEADER' Then SecH := P
      Else If U = 'DETAIL' Then SecD := P
      Else If U = 'FOOTER' Then SecF := P
      Else If U = 'PAGEFOOTER' Then SecPF := P
      Else SecS[NLv] := P;
      P := SkipBlock(P);
    End
    Else Begin Err('REPORT : "' + TT(P) + '" inattendu'); Inc(P); End;
  End;
  ExpectW('END');
  Accept(';');
  AfterP := P;
  RowT := RowTI(TabT);
  If (Tab = '') And ((SecD > 0) Or (NLv > 0)) Then Err('REPORT : source des donn'#130'es attendue (DATA table INTO zone)');
  For I := 1 To NLv Do
    If FieldIndex(RowT, Up(GrpF[I])) = 0 Then Err('SUBTOTAL : champ inconnu : ' + GrpF[I]);
  Impl := False;
  Rw := 'P4RW_' + Name;
  Rp := TIPas(RowT);
  { agregats des sous-totaux (niveau k) et du pied (niveau 0) }
  NAgg := 0;
  For K := 0 To NLv Do
  Begin
    If K = 0 Then A := SecF Else A := SecS[K];
    If A = 0 Then Continue;
    B := SkipBlock(A);
    For I := A To B - 1 Do
    Begin
      U := TU(I);
      If ((U = 'SUM') Or (U = 'COUNT') Or (U = 'AVG') Or (U = 'MIN') Or (U = 'MAX')) And IsSC(I + 1, '(') And
         (FindSym(U) = 0) And (NAgg < MaxAgg) Then
      Begin
        Inc(NAgg);
        AggA[NAgg] := I; AggB[NAgg] := MatchClose(I + 1); AggLvl[NAgg] := K;
        If U = 'SUM' Then AggKind[NAgg] := 1 Else If U = 'COUNT' Then AggKind[NAgg] := 2
        Else If U = 'AVG' Then AggKind[NAgg] := 3 Else If U = 'MIN' Then AggKind[NAgg] := 4 Else AggKind[NAgg] := 5;
        AggVar[NAgg] := 'P4RA_' + IStr(NAgg) + '_' + Copy(Name, 1, 10);
      End;
    End;
  End;
  { variables globales du rapport }
  Emit('Var');
  Inc(Indent);
  If Tab <> '' Then
  Begin
    Emit('P4RPrev_' + Name + ', P4RNew_' + Name + ' : ' + Rp + ';');
    If Wa = '' Then Begin Emit(Rw + ' : ' + Rp + ';'); Wa := Rw; Impl := True; End;
  End;
  For I := 1 To NAgg Do
    Case AggKind[I] Of
      2 : Emit(AggVar[I] + ' : LongInt;');
      3 : Emit(AggVar[I] + 'S : Double; ' + AggVar[I] + 'N : LongInt;');
      4, 5 : Emit(AggVar[I] + ' : Double; ' + AggVar[I] + 'N : LongInt;');
    Else
      Emit(AggVar[I] + ' : Double;');
    End;
  Dec(Indent);
  { en-tete de page }
  Emit('Procedure P4RptH_' + Name + ';');
  Inc(Level);
  Mark := NOut + 1;
  Emit('Begin');
  Inc(Indent);
  Emit('P4RptTitle(' + Title + ');');
  If SecH > 0 Then
  Begin
    P := SecH;
    If (TICat(RowT) = ctRec) Then Begin Emit('With ' + Wa + ' Do'); PushWith(RowT); End;
    TrStmt; AppendSemi;
    If (TICat(RowT) = ctRec) Then Dec(NWith);
  End;
  Dec(Indent);
  Emit('End;');
  FlushTemps(Level, Mark, Indent);
  Dec(Level);
  If SecPF > 0 Then
  Begin
    Emit('Procedure P4RptPF_' + Name + ';');
    Inc(Level);
    Mark := NOut + 1;
    Emit('Begin');
    Inc(Indent);
    P := SecPF;
    If (TICat(RowT) = ctRec) Then Begin Emit('With ' + Wa + ' Do'); PushWith(RowT); End;
    TrStmt; AppendSemi;
    If (TICat(RowT) = ctRec) Then Dec(NWith);
    Dec(Indent);
    Emit('End;');
    FlushTemps(Level, Mark, Indent);
    Dec(Level);
  End;
  { pilote du rapport }
  Emit('Procedure ' + Name + ';');
  Inc(Level);
  Mark := NOut + 1;
  Emit('Begin');
  Inc(Indent);
  Emit('P4RptBegin(' + PW + ', ' + PL + ', P4RptH_' + Name + ');');
  If SecPF > 0 Then Emit('P4EvPageFooter := P4RptPF_' + Name + '; P4HasPageFooter := True;');
  { remise a zero des agregats }
  For I := 1 To NAgg Do
    Case AggKind[I] Of
      3 : Emit(AggVar[I] + 'S := 0; ' + AggVar[I] + 'N := 0;');
      4, 5 : Emit(AggVar[I] + ' := 0; ' + AggVar[I] + 'N := 0;');
    Else
      Emit(AggVar[I] + ' := 0;');
    End;
  Idx := ''; Fst := ''; Lv := '';
  If Tab <> '' Then
  Begin
    If (Sp = '') And (NLv > 0) Then
      For I := 1 To NLv Do Sp := Sp + SpecChr(FieldIndex(RowT, Up(GrpF[I])));
    If Sp <> '' Then Emit('P4Sort(' + Tab + ', ' + Sp + ');');
    Idx := NewTemp('LongInt'); Fst := NewTemp('Boolean'); Lv := NewTemp('LongInt');
    Emit(Idx + ' := 0; ' + Fst + ' := True;');
    Emit('While P4TabFetch(' + Tab + ', ' + Idx + ', 0, @' + Wa + ') Do');
    EBegin;
    If (TICat(RowT) = ctRec) Then PushWith(RowT);
    If (NLv > 0) Or (Np <> '') Then
    Begin
      Emit('If Not ' + Fst + ' Then');
      EBegin;
      If NLv > 0 Then
      Begin
        Emit(Lv + ' := 0;');
        For I := NLv DownTo 1 Do
          Emit('If P4RPrev_' + Name + '.' + GrpF[I] + ' <> ' + Wa + '.' + GrpF[I] + ' Then ' + Lv + ' := ' + IStr(I) + ';');
        Emit('If ' + Lv + ' > 0 Then');
        EBegin;
        NewR := 'P4RNew_' + Name;
        Emit(NewR + ' := ' + Wa + '; ' + Wa + ' := P4RPrev_' + Name + ';');
        For I := NLv DownTo 1 Do
        Begin
          Emit('If ' + Lv + ' <= ' + IStr(I) + ' Then');
          EBegin;
          If SecS[I] > 0 Then
          Begin
            P := SecS[I];
            AggOn := True;
            If (TICat(RowT) = ctRec) Then Emit('With ' + Wa + ' Do');
            TrStmt; AppendSemi;
            AggOn := False;
          End;
          For J := 1 To NAgg Do
            If AggLvl[J] = I Then
              Case AggKind[J] Of
                3 : Emit(AggVar[J] + 'S := 0; ' + AggVar[J] + 'N := 0;');
                4, 5 : Emit(AggVar[J] + ' := 0; ' + AggVar[J] + 'N := 0;');
              Else
                Emit(AggVar[J] + ' := 0;');
              End;
          EEnd; AppendSemi;
        End;
        Emit(Wa + ' := ' + NewR + ';');
        EEnd; AppendSemi;
      End;
      If Np <> '' Then
        Emit('If P4RPrev_' + Name + '.' + Np + ' <> ' + Wa + '.' + Np + ' Then P4NewPage;');
      EEnd; AppendSemi;
    End;
    If SecD > 0 Then
    Begin
      P := SecD;
      If (TICat(RowT) = ctRec) Then Emit('With ' + Wa + ' Do');
      TrStmt; AppendSemi;
    End;
    { cumul des agregats }
    For I := 1 To NAgg Do
    Begin
      If (AggKind[I] = 2) And ((AggB[I] = AggA[I] + 3) And (IsSC(AggA[I] + 2, '*')) Or (AggB[I] = AggA[I] + 2)) Then S := ''
      Else S := TrExpr(AggA[I] + 2, AggB[I] - 1);
      If (TICat(RowT) = ctRec) Then U := 'With ' + Wa + ' Do ' Else U := '';
      Case AggKind[I] Of
        1 : Emit(U + AggVar[I] + ' := ' + AggVar[I] + ' + (' + S + ');');
        2 : Emit('Inc(' + AggVar[I] + ');');
        3 : Emit(U + 'Begin ' + AggVar[I] + 'S := ' + AggVar[I] + 'S + (' + S + '); Inc(' + AggVar[I] + 'N) End;');
        4 : Emit(U + 'Begin If (' + AggVar[I] + 'N = 0) Or ((' + S + ') < ' + AggVar[I] + ') Then ' + AggVar[I] + ' := ' + S + '; Inc(' + AggVar[I] + 'N) End;');
        5 : Emit(U + 'Begin If (' + AggVar[I] + 'N = 0) Or ((' + S + ') > ' + AggVar[I] + ') Then ' + AggVar[I] + ' := ' + S + '; Inc(' + AggVar[I] + 'N) End;');
      End;
    End;
    Emit('P4RPrev_' + Name + ' := ' + Wa + '; ' + Fst + ' := False;');
    If (TICat(RowT) = ctRec) Then Dec(NWith);
    EEnd; AppendSemi;
    { derniers sous-totaux }
    If NLv > 0 Then
    Begin
      Emit('If Not ' + Fst + ' Then');
      EBegin;
      If (TICat(RowT) = ctRec) Then PushWith(RowT);
      Emit(Wa + ' := P4RPrev_' + Name + ';');
      For I := NLv DownTo 1 Do
        If SecS[I] > 0 Then
        Begin
          P := SecS[I];
          AggOn := True;
          If (TICat(RowT) = ctRec) Then Emit('With ' + Wa + ' Do');
          TrStmt; AppendSemi;
          AggOn := False;
        End;
      If (TICat(RowT) = ctRec) Then Dec(NWith);
      EEnd; AppendSemi;
    End;
  End
  Else If SecD > 0 Then
  Begin
    P := SecD; TrStmt; AppendSemi;
  End;
  If SecF > 0 Then
  Begin
    P := SecF;
    AggOn := True;
    If (TICat(RowT) = ctRec) Then Begin Emit('With ' + Wa + ' Do'); PushWith(RowT); End;
    TrStmt; AppendSemi;
    If (TICat(RowT) = ctRec) Then Dec(NWith);
    AggOn := False;
  End;
  Emit('P4RptEnd;');
  If SecPF > 0 Then Emit('P4HasPageFooter := False;');
  Dec(Indent);
  Emit('End;');
  FlushTemps(Level, Mark, Indent);
  Dec(Level);
  { reprise apres le bloc REPORT }
  P := AfterP;
End;

{ ======================= runtime Pascal/4 (copie dans chaque programme traduit) ======================= }
Procedure Rt1;
Begin
  L('Const');
  L('  P4K_INT = 1; P4K_UINT = 2; P4K_REAL = 3; P4K_DEC = 4; P4K_CUR = 5;');
  L('  P4K_QTY = 6; P4K_STR = 7; P4K_CHAR = 8; P4K_BOOL = 9; P4K_DATE = 10;');
  L('  P4K_TIME = 11; P4K_DTIME = 12; P4K_TSTAMP = 13; P4K_REC = 14; P4K_OTHER = 15;');
  L('  P4R_REQUIRED = 1; P4R_RANGE = 2; P4R_MIN = 3; P4R_MAX = 4; P4R_PATTERN = 5;');
  L('  P4R_VALUES = 6; P4R_DEFAULT = 7; P4R_UNIQUE = 8; P4R_READONLY = 9;');
  L('  P4R_VALIDATE = 10; P4R_REFERENCE = 11; P4R_KEY = 12;');
  L('  P4T_STANDARD = 0; P4T_SORTED = 1; P4T_HASHED = 2;');
  L('  P4MaxTypes = 128; P4MaxFields = 1024; P4MaxRules = 512;');
  L('Type');
  L('  P4PBytes = ^P4TBytes;');
  L('  P4TBytes = Array[0..$3FFFFFF] Of Byte;');
  L('  P4PLongs = ^P4TLongs;');
  L('  P4TLongs = Array[0..$FFFFFF] Of LongInt;');
  L('  P4PStr = ^String;');
  L('  P4PDbl = ^Double;');
  L('  P4PSgl = ^Single;');
  L('  P4PBool = ^Boolean;');
  L('  P4PChr = ^Char;');
  L('  P4PWrd = ^Word;');
  L('  P4PSml = ^SmallInt;');
  L('  P4TProc = Procedure;');
  L('  P4TBoolFunc = Function(V : String) : Boolean;');
  L('  P4TSys = Record');
  L('    SubRC, TabIndex, DBCount : LongInt;');
  L('    Date, Time : LongInt;');
  L('    UserName : String[32];');
  L('    Language : String[2];');
  L('    PageNumber, LineNumber : LongInt;');
  L('    ClientID : String[3];');
  L('    UCommand : String[40];');
  L('    ListLine : String;');
  L('    BatchMode : Boolean;');
  L('    ProgName : String[40];');
  L('    Message : String;');
  L('    MsgType : Char;');
  L('    Field : String[32];');
  L('    PageWidth, PageLength : LongInt;');
  L('  End;');
  L('  P4TField = Record');
  L('    Name : String[32];');
  L('    Ofs, Size : LongInt;');
  L('    Kind, Dec, Prec : Byte;');
  L('    Unit_ : String[5];');
  L('    Lbl : String[40];');
  L('    Key : Boolean;');
  L('  End;');
  L('  P4TType = Record');
  L('    Name : String[32];');
  L('    Size, First, Count : LongInt;');
  L('    Persistent : Boolean;');
  L('    Ddl : P4PStr;');
  L('  End;');
  L('  P4TRule = Record');
  L('    TypeId, Fld, Kind : LongInt;');
  L('    A, B : String;');
  L('    Fn : P4TBoolFunc;');
  L('    HasFn : Boolean;');
  L('  End;');
  L('  P4TTable = Record');
  L('    Data : P4PBytes;');
  L('    Count, Cap, RecSize, TypeId, Kind, ElemKind : LongInt;');
  L('    KeySpec : String[16];');
  L('    Hash : P4PLongs;');
  L('    HashCap : LongInt;');
  L('  End;');
  L('  P4TSelOpt = Record');
  L('    Kind, Size, Dec : LongInt;');
  L('    Count : LongInt;');
  L('    Sign : Array[1..16] Of Char;');
  L('    Opt : Array[1..16] Of String[2];');
  L('    Low, High : Array[1..16] Of String[40];');
  L('  End;');
  L('Var');
  L('  Sys : P4TSys;');
  L('  P4Types : Array[1..P4MaxTypes] Of P4TType;');
  L('  P4NTypes : LongInt;');
  L('  P4Fields : Array[1..P4MaxFields] Of P4TField;');
  L('  P4NFields : LongInt;');
  L('  P4Rules : Array[1..P4MaxRules] Of P4TRule;');
  L('  P4NRules : LongInt;');
  L('  P4AtLineStart, P4InHeader : Boolean;');
  L('  P4LineOnPage : LongInt;');
  L('  P4EvPageHeader, P4EvPageFooter, P4EvLineSel, P4EvCommand : P4TProc;');
  L('  P4HasPageHeader, P4HasPageFooter, P4HasLineSel, P4HasCommand : Boolean;');
  L('  P4Spool : Boolean;');
  L('  P4SpoolName : String;');
  L('  P4Cmp1, P4Cmp2 : String;');
  L('  P4FirstOut, P4HasBeforeOut : Boolean;');
  L('  P4Out : Text;          { la liste : ecran, ou fichier (journal d''un travail, liste interactive) }');
  L('  P4EvBeforeOut : P4TProc;');
  L('Function P4IntStr(N : LongInt) : String;');
  L('Var S : String;');
  L('Begin');
  L('  Str(N, S); P4IntStr := S;');
  L('End;');
  L('Function P4Up(S : String) : String;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do');
  L('    If (S[I] >= ''a'') And (S[I] <= ''z'') Then S[I] := Chr(Ord(S[I]) - 32)');
  L('    Else If S[I] = #130 Then S[I] := ''E''');
  L('    Else If (S[I] = #138) Or (S[I] = #136) Or (S[I] = #137) Then S[I] := ''E''');
  L('    Else If (S[I] = #133) Or (S[I] = #131) Then S[I] := ''A''');
  L('    Else If S[I] = #135 Then S[I] := ''C''');
  L('    Else If (S[I] = #147) Then S[I] := ''O'';');
  L('  P4Up := S;');
  L('End;');
  L('Function P4Trim(S : String) : String;');
  L('Begin');
  L('  While (Length(S) > 0) And (S[1] <= '' '') Do Delete(S, 1, 1);');
  L('  While (Length(S) > 0) And (S[Length(S)] <= '' '') Do Delete(S, Length(S), 1);');
  L('  P4Trim := S;');
  L('End;');
  L('Function P4PadR(S : String; N : LongInt) : String;');
  L('Begin');
  L('  While Length(S) < N Do S := S + '' '';');
  L('  If (N > 0) And (Length(S) > N) Then S := Copy(S, 1, N);');
  L('  P4PadR := S;');
  L('End;');
  L('Function P4PadL(S : String; N : LongInt) : String;');
  L('Begin');
  L('  While Length(S) < N Do S := '' '' + S;');
  L('  P4PadL := S;');
  L('End;');
  L('Function P4Z2(N : LongInt) : String;');
  L('Begin');
  L('  If N < 10 Then P4Z2 := ''0'' + P4IntStr(N) Else P4Z2 := P4IntStr(N);');
  L('End;');
  L('Function P4StrToReal(S : String; Var Ok : Boolean) : Double;');
  L('Var V : Double; C : Integer; I : LongInt;');
  L('Begin');
  L('  S := P4Trim(S);');
  L('  For I := 1 To Length(S) Do If S[I] = '','' Then S[I] := ''.'';');
  L('  I := 1;');
  L('  While I <= Length(S) Do');
  L('    If S[I] = '' '' Then Delete(S, I, 1) Else Inc(I);');
  L('  If S = '''' Then Begin P4StrToReal := 0; Ok := True; Exit; End;');
  L('  If S[1] = ''.'' Then S := ''0'' + S;');
  L('  If (Length(S) > 1) And (S[1] = ''-'') And (S[2] = ''.'') Then Insert(''0'', S, 2);');
  L('  Val(S, V, C);');
  L('  Ok := C = 0;');
  L('  If C <> 0 Then V := 0;');
  L('  P4StrToReal := V;');
  L('End;');
  L('Function P4StrToInt(S : String; Var Ok : Boolean) : LongInt;');
  L('Var V : LongInt; C : Integer;');
  L('Begin');
  L('  S := P4Trim(S);');
  L('  If S = '''' Then Begin P4StrToInt := 0; Ok := True; Exit; End;');
  L('  If S[1] = ''+'' Then Delete(S, 1, 1);');
  L('  Val(S, V, C);');
  L('  Ok := C = 0;');
  L('  If C <> 0 Then V := 0;');
  L('  P4StrToInt := V;');
  L('End;');
  L('Function P4Pow10(N : LongInt) : Double;');
  L('Var R : Double;');
  L('Begin');
  L('  R := 1;');
  L('  While N > 0 Do Begin R := R * 10; Dec(N); End;');
  L('  P4Pow10 := R;');
  L('End;');
  L('Function P4Round(X : Double; Dec_ : LongInt) : Double;');
  L('Var F, Y : Double;');
  L('Begin');
  L('  If (X > 1.0E15) Or (X < -1.0E15) Then Begin P4Round := X; Exit; End;');
  L('  F := P4Pow10(Dec_);');
  L('  Y := X * F;');
  L('  If Y >= 0 Then Y := Int(Y + 0.5 + 1.0E-9) Else Y := -Int(-Y + 0.5 + 1.0E-9);');
  L('  P4Round := Y / F;');
  L('End;');
  L('Function P4DecStr(X : Double; Dec_ : LongInt) : String;');
  L('Var S : String;');
  L('Begin');
  L('  If (X > 1.0E15) Or (X < -1.0E15) Then Begin Str(X, S); P4DecStr := S; Exit; End;');
  L('  X := P4Round(X, Dec_);');
  L('  Str(X:0:Dec_, S);');
  L('  If (Length(S) > 1) And (S[1] = ''-'') And (P4Round(X, Dec_) = 0) Then Delete(S, 1, 1);');
  L('  P4DecStr := S;');
  L('End;');
  L('Function P4CurStr(X : Double; Cur : String) : String;');
  L('Begin');
  L('  P4CurStr := P4DecStr(X, 2) + '' '' + Cur;');
  L('End;');
  L('Function P4QtyStr(X : Double; Dec_ : LongInt; U : String) : String;');
  L('Begin');
  L('  P4QtyStr := P4DecStr(X, Dec_) + '' '' + U;');
  L('End;');
  L('Function P4IsLeap(Y : LongInt) : Boolean;');
  L('Begin');
  L('  P4IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);');
  L('End;');
  L('Function P4DaysInMonth(Y, M : LongInt) : LongInt;');
  L('Begin');
  L('  Case M Of');
  L('    1, 3, 5, 7, 8, 10, 12 : P4DaysInMonth := 31;');
  L('    4, 6, 9, 11 : P4DaysInMonth := 30;');
  L('    2 : If P4IsLeap(Y) Then P4DaysInMonth := 29 Else P4DaysInMonth := 28;');
  L('  Else');
  L('    P4DaysInMonth := 0;');
  L('  End;');
  L('End;');
  L('Function P4EncodeDate(Y, M, D : LongInt) : LongInt;');
  L('Var N, I, Y1 : LongInt;');
  L('Begin');
  L('  If (Y < 1) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > P4DaysInMonth(Y, M)) Then');
  L('  Begin');
  L('    P4EncodeDate := 0; Exit;');
  L('  End;');
  L('  Y1 := Y - 1;');
  L('  N := Y1 * 365 + Y1 Div 4 - Y1 Div 100 + Y1 Div 400;');
  L('  For I := 1 To M - 1 Do N := N + P4DaysInMonth(Y, I);');
  L('  P4EncodeDate := N + D;');
  L('End;');
  L('Procedure P4DecodeDate(N : LongInt; Var Y, M, D : LongInt);');
  L('Var Lo, Hi, Mid : LongInt;');
  L('Begin');
  L('  If N <= 0 Then Begin Y := 0; M := 0; D := 0; Exit; End;');
  L('  Lo := 1; Hi := 9999;');
  L('  While Lo < Hi Do');
  L('  Begin');
  L('    Mid := (Lo + Hi + 1) Div 2;');
  L('    If P4EncodeDate(Mid, 1, 1) <= N Then Lo := Mid Else Hi := Mid - 1;');
  L('  End;');
  L('  Y := Lo;');
  L('  N := N - P4EncodeDate(Y, 1, 1) + 1;');
  L('  M := 1;');
  L('  While N > P4DaysInMonth(Y, M) Do');
  L('  Begin');
  L('    N := N - P4DaysInMonth(Y, M); Inc(M);');
  L('  End;');
  L('  D := N;');
  L('End;');
  L('Function P4DateStr(N : LongInt) : String;');
  L('Var Y, M, D : LongInt; S : String;');
  L('Begin');
  L('  If N <= 0 Then Begin P4DateStr := ''0000-00-00''; Exit; End;');
  L('  P4DecodeDate(N, Y, M, D);');
  L('  S := P4IntStr(Y);');
  L('  While Length(S) < 4 Do S := ''0'' + S;');
  L('  P4DateStr := S + ''-'' + P4Z2(M) + ''-'' + P4Z2(D);');
  L('End;');
  L('Function P4StrToDate(S : String) : LongInt;');
  L('Var Y, M, D : LongInt; Ok1, Ok2, Ok3 : Boolean;');
  L('Begin');
  L('  S := P4Trim(S);');
  L('  P4StrToDate := 0;');
  L('  If S = '''' Then Exit;');
  L('  If (Length(S) >= 10) And (S[5] = ''-'') And (S[8] = ''-'') Then');
End;

Procedure Rt2;
Begin
  L('  Begin');
  L('    Y := P4StrToInt(Copy(S, 1, 4), Ok1); M := P4StrToInt(Copy(S, 6, 2), Ok2); D := P4StrToInt(Copy(S, 9, 2), Ok3);');
  L('  End');
  L('  Else If (Length(S) = 8) And (Pos(''.'', S) = 0) And (Pos(''/'', S) = 0) Then');
  L('  Begin');
  L('    Y := P4StrToInt(Copy(S, 1, 4), Ok1); M := P4StrToInt(Copy(S, 5, 2), Ok2); D := P4StrToInt(Copy(S, 7, 2), Ok3);');
  L('  End');
  L('  Else If (Length(S) = 10) And ((S[3] = ''.'') Or (S[3] = ''/'')) Then');
  L('  Begin');
  L('    D := P4StrToInt(Copy(S, 1, 2), Ok1); M := P4StrToInt(Copy(S, 4, 2), Ok2); Y := P4StrToInt(Copy(S, 7, 4), Ok3);');
  L('  End');
  L('  Else Exit;');
  L('  If Ok1 And Ok2 And Ok3 Then P4StrToDate := P4EncodeDate(Y, M, D);');
  L('End;');
  L('Function P4TimeStr(T : LongInt) : String;');
  L('Begin');
  L('  If T < 0 Then T := 0;');
  L('  P4TimeStr := P4Z2((T Div 3600) Mod 100) + '':'' + P4Z2((T Div 60) Mod 60) + '':'' + P4Z2(T Mod 60);');
  L('End;');
  L('Function P4StrToTime(S : String) : LongInt;');
  L('Var H, M, Sec : LongInt; Ok : Boolean;');
  L('Begin');
  L('  S := P4Trim(S);');
  L('  H := 0; M := 0; Sec := 0;');
  L('  If Length(S) >= 5 Then');
  L('  Begin');
  L('    H := P4StrToInt(Copy(S, 1, 2), Ok); M := P4StrToInt(Copy(S, 4, 2), Ok);');
  L('    If Length(S) >= 8 Then Sec := P4StrToInt(Copy(S, 7, 2), Ok);');
  L('  End;');
  L('  P4StrToTime := H * 3600 + M * 60 + Sec;');
  L('End;');
  L('Function P4DTStr(X : Double) : String;');
  L('Var D, T : LongInt;');
  L('Begin');
  L('  D := Trunc(X);');
  L('  T := Trunc((X - D) * 86400 + 0.5);');
  L('  If T >= 86400 Then Begin Inc(D); T := T - 86400; End;');
  L('  P4DTStr := P4DateStr(D) + '' '' + P4TimeStr(T);');
  L('End;');
  L('Function P4StrToDT(S : String) : Double;');
  L('Var D : LongInt;');
  L('Begin');
  L('  S := P4Trim(S);');
  L('  D := P4StrToDate(Copy(S, 1, 10));');
  L('  If Length(S) > 11 Then');
  L('    P4StrToDT := D + P4StrToTime(Copy(S, 12, 8)) / 86400.0');
  L('  Else');
  L('    P4StrToDT := D;');
  L('End;');
  L('Function P4AddMonths(D, N : LongInt) : LongInt;');
  L('Var Y, M, Dd : LongInt;');
  L('Begin');
  L('  P4DecodeDate(D, Y, M, Dd);');
  L('  M := M - 1 + N;');
  L('  Y := Y + M Div 12; M := M Mod 12;');
  L('  If M < 0 Then Begin M := M + 12; Dec(Y); End;');
  L('  Inc(M);');
  L('  If Dd > P4DaysInMonth(Y, M) Then Dd := P4DaysInMonth(Y, M);');
  L('  P4AddMonths := P4EncodeDate(Y, M, Dd);');
  L('End;');
  L('Function P4DayOfWeek(D : LongInt) : LongInt;   { 1 = lundi ... 7 = dimanche }');
  L('Begin');
  L('  P4DayOfWeek := ((D - 1) Mod 7) + 1;');
  L('End;');
  L('Function P4RegType(Name : String; Size : LongInt; Persistent : Boolean) : LongInt;');
  L('Begin');
  L('  If P4NTypes >= P4MaxTypes Then Begin P4RegType := 0; Exit; End;');
  L('  Inc(P4NTypes);');
  L('  P4Types[P4NTypes].Name := P4Up(Name);');
  L('  P4Types[P4NTypes].Size := Size;');
  L('  P4Types[P4NTypes].First := P4NFields + 1;');
  L('  P4Types[P4NTypes].Count := 0;');
  L('  P4Types[P4NTypes].Persistent := Persistent;');
  L('  P4Types[P4NTypes].Ddl := Nil;');
  L('  P4RegType := P4NTypes;');
  L('End;');
  L('Procedure P4RegField(T : LongInt; Name : String; Ofs, Size, Kind, Dec_ : LongInt; U, Lbl : String; Key : Boolean);');
  L('Begin');
  L('  If (T < 1) Or (P4NFields >= P4MaxFields) Then Exit;');
  L('  Inc(P4NFields);');
  L('  P4Fields[P4NFields].Name := P4Up(Name);');
  L('  P4Fields[P4NFields].Ofs := Ofs;');
  L('  P4Fields[P4NFields].Size := Size;');
  L('  P4Fields[P4NFields].Kind := Kind;');
  L('  P4Fields[P4NFields].Dec := Dec_;');
  L('  P4Fields[P4NFields].Unit_ := U;');
  L('  If Lbl = '''' Then Lbl := Name;');
  L('  P4Fields[P4NFields].Lbl := Lbl;');
  L('  P4Fields[P4NFields].Key := Key;');
  L('  P4Fields[P4NFields].Prec := 0;');
  L('  Inc(P4Types[T].Count);');
  L('End;');
  L('Procedure P4SetPrec(P : LongInt);');
  L('Begin');
  L('  If P4NFields > 0 Then P4Fields[P4NFields].Prec := P;');
  L('End;');
  L('Procedure P4RegRule(T, F, Kind : LongInt; A, B : String);');
  L('Begin');
  L('  If P4NRules >= P4MaxRules Then Exit;');
  L('  Inc(P4NRules);');
  L('  P4Rules[P4NRules].TypeId := T;');
  L('  P4Rules[P4NRules].Fld := F;');
  L('  P4Rules[P4NRules].Kind := Kind;');
  L('  P4Rules[P4NRules].A := A;');
  L('  P4Rules[P4NRules].B := B;');
  L('  P4Rules[P4NRules].HasFn := False;');
  L('End;');
  L('Procedure P4RegCheck(T, F : LongInt; Fn : P4TBoolFunc);');
  L('Begin');
  L('  P4RegRule(T, F, P4R_VALIDATE, '''', '''');');
  L('  P4Rules[P4NRules].Fn := Fn;');
  L('  P4Rules[P4NRules].HasFn := True;');
  L('End;');
  L('Procedure P4SetDdl(T : LongInt; S : String);');
  L('Begin');
  L('  If (T < 1) Or (T > P4NTypes) Then Exit;');
  L('  If P4Types[T].Ddl = Nil Then');
  L('  Begin');
  L('    New(P4Types[T].Ddl);');
  L('    P4Types[T].Ddl^ := '''';');
  L('  End;');
  L('  P4Types[T].Ddl^ := S;');
  L('End;');
  L('Function P4FindType(Name : String) : LongInt;');
  L('Var I : LongInt;');
  L('Begin');
  L('  Name := P4Up(Name);');
  L('  P4FindType := 0;');
  L('  For I := 1 To P4NTypes Do');
  L('    If P4Types[I].Name = Name Then Begin P4FindType := I; Exit; End;');
  L('End;');
  L('Function P4FindField(T : LongInt; Name : String) : LongInt;');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4FindField := 0;');
  L('  If (T < 1) Or (T > P4NTypes) Then Exit;');
  L('  Name := P4Up(Name);');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('    If P4Fields[I].Name = Name Then Begin P4FindField := I; Exit; End;');
  L('End;');
  L('Function P4ValToStr(P : Pointer; Kind, Size, Dec_ : LongInt) : String;');
  L('Var S : String; B : P4PBytes; R : Double;');
  L('Begin');
  L('  B := P;');
  L('  S := '''';');
  L('  Case Kind Of');
  L('    P4K_INT :');
  L('      Case Size Of');
  L('        1 : S := P4IntStr(ShortInt(B^[0]));');
  L('        2 : S := P4IntStr(SmallInt(B^[0] + B^[1] * 256));');
  L('        4 : S := P4IntStr(P4PLongs(P)^[0]);');
  L('      Else');
  L('        Begin R := P4PLongs(P)^[1]; R := R * 4294967296.0;');
  L('          If P4PLongs(P)^[0] < 0 Then R := R + 4294967296.0 + P4PLongs(P)^[0] Else R := R + P4PLongs(P)^[0];');
  L('          Str(R:0:0, S); End;');
  L('      End;');
  L('    P4K_UINT :');
  L('      Case Size Of');
  L('        1 : S := P4IntStr(B^[0]);');
  L('        2 : S := P4IntStr(B^[0] + B^[1] * 256);');
  L('      Else');
  L('        Begin R := P4PLongs(P)^[0]; If R < 0 Then R := R + 4294967296.0; Str(R:0:0, S); End;');
  L('      End;');
  L('    P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY, P4K_DTIME, P4K_TSTAMP :');
  L('      Begin');
  L('        Case Size Of');
  L('          4 : R := P4PSgl(P)^;');
  L('        Else');
  L('          R := P4PDbl(P)^;');
  L('        End;');
  L('        If Kind = P4K_DTIME Then S := P4DTStr(R)');
  L('        Else If Kind = P4K_TSTAMP Then S := P4DTStr(R)');
  L('        Else If Kind = P4K_REAL Then');
  L('        Begin');
  L('          If (R = Int(R)) And (R < 1.0E15) And (R > -1.0E15) Then Str(R:0:0, S)');
  L('          Else Begin Str(R:0:6, S);');
  L('            While (Length(S) > 1) And (S[Length(S)] = ''0'') Do Delete(S, Length(S), 1);');
  L('            If S[Length(S)] = ''.'' Then Delete(S, Length(S), 1); End;');
  L('        End');
  L('        Else S := P4DecStr(R, Dec_);');
  L('      End;');
  L('    P4K_STR : S := P4PStr(P)^;');
  L('    P4K_CHAR : S := Char(B^[0]);');
  L('    P4K_BOOL : If B^[0] <> 0 Then S := ''TRUE'' Else S := ''FALSE'';');
  L('    P4K_DATE : S := P4DateStr(P4PLongs(P)^[0]);');
  L('    P4K_TIME : S := P4TimeStr(P4PLongs(P)^[0]);');
  L('  End;');
  L('  P4ValToStr := S;');
  L('End;');
  L('Function P4StrToVal(S : String; P : Pointer; Kind, Size, Dec_ : LongInt) : Boolean;');
  L('Var Ok : Boolean; L : LongInt; R, X : Double; B : P4PBytes; U : String;');
  L('Begin');
  L('  B := P;');
  L('  Ok := True;');
  L('  Case Kind Of');
  L('    P4K_INT, P4K_UINT :');
  L('      Begin');
  L('        If Size >= 8 Then');
  L('        Begin');
  L('          R := P4StrToReal(S, Ok);');
  L('          P4PLongs(P)^[1] := Trunc(R / 4294967296.0);');
  L('          If R < 0 Then P4PLongs(P)^[1] := P4PLongs(P)^[1] - 1;');
  L('          X := P4PLongs(P)^[1]; R := R - X * 4294967296.0;');
  L('          If R >= 2147483648.0 Then P4PLongs(P)^[0] := Trunc(R - 4294967296.0) Else P4PLongs(P)^[0] := Trunc(R);');
  L('        End');
  L('        Else');
  L('        Begin');
  L('          L := P4StrToInt(S, Ok);');
  L('          If Not Ok Then');
  L('          Begin');
  L('            R := P4StrToReal(S, Ok);');
  L('            If Ok And (R < 2147483647.0) And (R > -2147483647.0) Then L := Round(R) Else Ok := False;');
  L('          End;');
  L('          Case Size Of');
  L('            1 : B^[0] := L And 255;');
  L('            2 : Begin B^[0] := L And 255; B^[1] := (L Shr 8) And 255; End;');
  L('          Else');
  L('            P4PLongs(P)^[0] := L;');
  L('          End;');
  L('        End;');
  L('      End;');
  L('    P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY :');
  L('      Begin');
  L('        R := P4StrToReal(S, Ok);');
  L('        If Kind <> P4K_REAL Then R := P4Round(R, Dec_);');
  L('        Case Size Of');
  L('          4 : P4PSgl(P)^ := R;');
  L('        Else');
  L('          P4PDbl(P)^ := R;');
  L('        End;');
  L('      End;');
  L('    P4K_DTIME, P4K_TSTAMP :');
  L('      Begin');
  L('        If P4Trim(S) = '''' Then R := 0 Else R := P4StrToDT(S);');
  L('        Ok := (P4Trim(S) = '''') Or (R > 0);');
  L('        P4PDbl(P)^ := R;');
  L('      End;');
  L('    P4K_STR :');
  L('      Begin');
  L('        If Length(S) > Size - 1 Then S := Copy(S, 1, Size - 1);');
  L('        Move(S, P^, Length(S) + 1);');
  L('        If Length(S) + 1 < Size Then B^[Length(S) + 1] := 0;');
  L('      End;');
  L('    P4K_CHAR : If S = '''' Then B^[0] := 32 Else B^[0] := Ord(S[1]);');
  L('    P4K_BOOL :');
  L('      Begin');
  L('        U := P4Up(P4Trim(S));');
  L('        If (U = ''TRUE'') Or (U = ''VRAI'') Or (U = ''1'') Or (U = ''X'') Or (U = ''O'') Or (U = ''OUI'') Or (U = ''T'') Or (U = ''Y'') Or (U = ''YES'') Then B^[0] := 1');
  L('        Else If (U = ''FALSE'') Or (U = ''FAUX'') Or (U = ''0'') Or (U = '''') Or (U = ''N'') Or (U = ''NON'') Or (U = ''F'') Or (U = ''NO'') Then B^[0] := 0');
  L('        Else Ok := False;');
End;

Procedure Rt3;
Begin
  L('      End;');
  L('    P4K_DATE :');
  L('      Begin');
  L('        If P4Trim(S) = '''' Then L := 0 Else L := P4StrToDate(S);');
  L('        Ok := (P4Trim(S) = '''') Or (L > 0);');
  L('        P4PLongs(P)^[0] := L;');
  L('      End;');
  L('    P4K_TIME : P4PLongs(P)^[0] := P4StrToTime(S);');
  L('  End;');
  L('  P4StrToVal := Ok;');
  L('End;');
  L('Function P4At(Base : Pointer; Ofs : LongInt) : Pointer;');
  L('Begin');
  L('  P4At := @P4PBytes(Base)^[Ofs];');
  L('End;');
  L('Function P4FieldStr(Base : Pointer; F : LongInt) : String;');
  L('Begin');
  L('  P4FieldStr := P4ValToStr(P4At(Base, P4Fields[F].Ofs), P4Fields[F].Kind, P4Fields[F].Size, P4Fields[F].Dec);');
  L('End;');
  L('Function P4SetFieldStr(Base : Pointer; F : LongInt; S : String) : Boolean;');
  L('Begin');
  L('  P4SetFieldStr := P4StrToVal(S, P4At(Base, P4Fields[F].Ofs), P4Fields[F].Kind, P4Fields[F].Size, P4Fields[F].Dec);');
  L('End;');
  L('Function P4IsNumKind(K : LongInt) : Boolean;');
  L('Begin');
  L('  P4IsNumKind := (K = P4K_INT) Or (K = P4K_UINT) Or (K = P4K_REAL) Or (K = P4K_DEC) Or (K = P4K_CUR) Or (K = P4K_QTY);');
  L('End;');
  L('Function P4FieldNum(Base : Pointer; F : LongInt) : Double;');
  L('Var Ok : Boolean; P : Pointer;');
  L('Begin');
  L('  P := P4At(Base, P4Fields[F].Ofs);');
  L('  Case P4Fields[F].Kind Of');
  L('    P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY, P4K_DTIME, P4K_TSTAMP :');
  L('      Case P4Fields[F].Size Of');
  L('        4 : P4FieldNum := P4PSgl(P)^;');
  L('      Else');
  L('        P4FieldNum := P4PDbl(P)^;');
  L('      End;');
  L('    P4K_DATE, P4K_TIME : P4FieldNum := P4PLongs(P)^[0];');
  L('  Else');
  L('    P4FieldNum := P4StrToReal(P4FieldStr(Base, F), Ok);');
  L('  End;');
  L('End;');
  L('Procedure P4SetFieldNum(Base : Pointer; F : LongInt; X : Double);');
  L('Var P : Pointer; S : String;');
  L('Begin');
  L('  P := P4At(Base, P4Fields[F].Ofs);');
  L('  Case P4Fields[F].Kind Of');
  L('    P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY :');
  L('      Begin');
  L('        If P4Fields[F].Kind <> P4K_REAL Then X := P4Round(X, P4Fields[F].Dec);');
  L('        Case P4Fields[F].Size Of');
  L('          4 : P4PSgl(P)^ := X;');
  L('        Else');
  L('          P4PDbl(P)^ := X;');
  L('        End;');
  L('      End;');
  L('  Else');
  L('    Begin Str(X:0:0, S); P4SetFieldStr(Base, F, S); End;');
  L('  End;');
  L('End;');
  L('Function P4CmpField(A, B : Pointer; F : LongInt) : LongInt;');
  L('Var X, Y : Double;');
  L('Begin');
  L('  Case P4Fields[F].Kind Of');
  L('    P4K_STR :');
  L('      Begin');
  L('        P4Cmp1 := P4PStr(P4At(A, P4Fields[F].Ofs))^;');
  L('        P4Cmp2 := P4PStr(P4At(B, P4Fields[F].Ofs))^;');
  L('        If P4Cmp1 < P4Cmp2 Then P4CmpField := -1');
  L('        Else If P4Cmp1 > P4Cmp2 Then P4CmpField := 1');
  L('        Else P4CmpField := 0;');
  L('      End;');
  L('    P4K_CHAR, P4K_BOOL :');
  L('      Begin');
  L('        X := P4PBytes(A)^[P4Fields[F].Ofs]; Y := P4PBytes(B)^[P4Fields[F].Ofs];');
  L('        If X < Y Then P4CmpField := -1 Else If X > Y Then P4CmpField := 1 Else P4CmpField := 0;');
  L('      End;');
  L('  Else');
  L('    Begin');
  L('      X := P4FieldNum(A, F); Y := P4FieldNum(B, F);');
  L('      If X < Y Then P4CmpField := -1 Else If X > Y Then P4CmpField := 1 Else P4CmpField := 0;');
  L('    End;');
  L('  End;');
  L('End;');
  L('Procedure P4Halt(C : LongInt);');
  L('Begin');
  L('  {$I-} Close(P4Out); {$I+}');
  L('  If IOResult <> 0 Then ;');
  L('  Halt(C);');
  L('End;');
  L('Procedure P4PageCheck;');
  L('Begin');
  L('  If P4InHeader Then Exit;');
  L('  If (Sys.PageLength > 0) And (P4LineOnPage >= Sys.PageLength) Then');
  L('  Begin');
  L('    If P4HasPageFooter Then');
  L('    Begin');
  L('      P4InHeader := True; P4EvPageFooter; P4InHeader := False;');
  L('    End;');
  L('    WriteLn(P4Out);');
  L('    P4LineOnPage := 0;');
  L('  End;');
  L('  If P4LineOnPage = 0 Then');
  L('  Begin');
  L('    Inc(Sys.PageNumber);');
  L('    If P4HasPageHeader Then');
  L('    Begin');
  L('      P4InHeader := True; P4EvPageHeader; P4InHeader := False;');
  L('    End;');
  L('  End;');
  L('End;');
  L('Procedure P4BL;');
  L('Begin');
  L('  If Not P4FirstOut Then');
  L('  Begin');
  L('    P4FirstOut := True;');
  L('    If P4HasBeforeOut Then P4EvBeforeOut;');
  L('  End;');
  L('  If P4AtLineStart Then');
  L('  Begin');
  L('    P4AtLineStart := False;');
  L('    If Not P4InHeader Then P4PageCheck;');
  L('  End;');
  L('End;');
  L('Procedure P4AL;');
  L('Begin');
  L('  {$IFDEF FPC} Flush(P4Out); {$ENDIF}');
  L('  P4AtLineStart := True;');
  L('  Inc(P4LineOnPage);');
  L('  Inc(Sys.LineNumber);');
  L('End;');
  L('{ NEWLINE : termine la ligne commencee (comme NEW-LINE et / d''ABAP) }');
  L('Procedure P4NewLine;');
  L('Begin');
  L('  If Not P4AtLineStart Then Begin WriteLn(P4Out); P4AL; End;');
  L('End;');
  L('Procedure P4NewPage;');
  L('Begin');
  L('  If P4LineOnPage > 0 Then');
  L('  Begin');
  L('    If P4HasPageFooter And Not P4InHeader Then');
  L('    Begin');
  L('      P4InHeader := True; P4EvPageFooter; P4InHeader := False;');
  L('    End;');
  L('    WriteLn(P4Out);');
  L('    P4LineOnPage := 0;');
  L('  End;');
  L('End;');
  L('Procedure P4Skip(N : LongInt);');
  L('Begin');
  L('  While N > 0 Do');
  L('  Begin');
  L('    P4BL; WriteLn(P4Out); P4AL; Dec(N);');
  L('  End;');
  L('End;');
  L('Procedure P4ULine;');
  L('Var W : LongInt; S : String;');
  L('Begin');
  L('  W := Sys.PageWidth;');
  L('  If (W <= 0) Or (W > 255) Then W := 79;');
  L('  S := '''';');
  L('  While Length(S) < W Do S := S + ''-'';');
  L('  { comme ULINE d''ABAP : la ligne commencee est d''abord terminee }');
  L('  If Not P4AtLineStart Then Begin WriteLn(P4Out); P4AL; End;');
  L('  P4BL; WriteLn(P4Out, S); P4AL;');
  L('End;');
  L('{ . [abc] [a-z] [^...] \d \w \s \. * + ? (n) (n,m) entre accolades, ^ $ ; le motif entier doit');
  L('  correspondre a toute la valeur }');
  L('Function P4ReClassEnd(Var P : String; I : LongInt) : LongInt;');
  L('Begin');
  L('  If P[I] = ''\'' Then Begin P4ReClassEnd := I + 2; Exit; End;');
  L('  If P[I] = ''['' Then');
  L('  Begin');
  L('    Inc(I);');
  L('    If (I <= Length(P)) And (P[I] = ''^'') Then Inc(I);');
  L('    If (I <= Length(P)) And (P[I] = '']'') Then Inc(I);');
  L('    While (I <= Length(P)) And (P[I] <> '']'') Do Inc(I);');
  L('    P4ReClassEnd := I + 1; Exit;');
  L('  End;');
  L('  P4ReClassEnd := I + 1;');
  L('End;');
  L('Function P4ReOne(Var P : String; I : LongInt; C : Char) : Boolean;');
  L('Var J : LongInt; Neg, M : Boolean;');
  L('Begin');
  L('  If P[I] = ''.'' Then Begin P4ReOne := True; Exit; End;');
  L('  If P[I] = ''\'' Then');
  L('  Begin');
  L('    Case P[I + 1] Of');
  L('      ''d'' : P4ReOne := (C >= ''0'') And (C <= ''9'');');
  L('      ''w'' : P4ReOne := ((C >= ''0'') And (C <= ''9'')) Or ((C >= ''A'') And (C <= ''Z'')) Or ((C >= ''a'') And (C <= ''z'')) Or (C = ''_'') Or (C >= #128);');
  L('      ''s'' : P4ReOne := C <= '' '';');
  L('      ''D'' : P4ReOne := Not ((C >= ''0'') And (C <= ''9''));');
  L('    Else');
  L('      P4ReOne := C = P[I + 1];');
  L('    End;');
  L('    Exit;');
  L('  End;');
  L('  If P[I] = ''['' Then');
  L('  Begin');
  L('    J := I + 1; Neg := False; M := False;');
  L('    If (J <= Length(P)) And (P[J] = ''^'') Then Begin Neg := True; Inc(J); End;');
  L('    While (J <= Length(P)) And ((P[J] <> '']'') Or (J = I + 1) Or ((J = I + 2) And Neg)) Do');
  L('    Begin');
  L('      If (J + 2 <= Length(P)) And (P[J + 1] = ''-'') And (P[J + 2] <> '']'') Then');
  L('      Begin');
  L('        If (C >= P[J]) And (C <= P[J + 2]) Then M := True;');
  L('        J := J + 3;');
  L('      End');
  L('      Else');
  L('      Begin');
  L('        If C = P[J] Then M := True;');
  L('        Inc(J);');
  L('      End;');
  L('    End;');
  L('    P4ReOne := M <> Neg;');
  L('    Exit;');
  L('  End;');
  L('  P4ReOne := C = P[I];');
  L('End;');
  L('Function P4ReAt(Var P, S : String; I, K : LongInt) : Boolean;');
  L('Var E, Mn, Mx, N, J, Q : LongInt; Ok : Boolean;');
  L('Begin');
  L('  If I > Length(P) Then Begin P4ReAt := K > Length(S); Exit; End;');
  L('  If (P[I] = ''$'') And (I = Length(P)) Then Begin P4ReAt := K > Length(S); Exit; End;');
  L('  E := P4ReClassEnd(P, I);');
  L('  Mn := 1; Mx := 1; Q := E;');
  L('  If E <= Length(P) Then');
  L('  Begin');
  L('    If P[E] = ''*'' Then Begin Mn := 0; Mx := 9999; Q := E + 1; End');
  L('    Else If P[E] = ''+'' Then Begin Mn := 1; Mx := 9999; Q := E + 1; End');
  L('    Else If P[E] = ''?'' Then Begin Mn := 0; Mx := 1; Q := E + 1; End');
  L('    Else If P[E] = ''{'' Then');
  L('    Begin');
  L('      J := E + 1; Mn := 0;');
  L('      While (J <= Length(P)) And (P[J] >= ''0'') And (P[J] <= ''9'') Do Begin Mn := Mn * 10 + Ord(P[J]) - 48; Inc(J); End;');
  L('      Mx := Mn;');
  L('      If (J <= Length(P)) And (P[J] = '','') Then');
  L('      Begin');
  L('        Inc(J); Mx := 0;');
  L('        If (J <= Length(P)) And (P[J] = ''}'') Then Mx := 9999;');
  L('        While (J <= Length(P)) And (P[J] >= ''0'') And (P[J] <= ''9'') Do Begin Mx := Mx * 10 + Ord(P[J]) - 48; Inc(J); End;');
  L('      End;');
  L('      Q := J + 1;');
  L('    End;');
  L('  End;');
  L('  N := 0;');
  L('  While (N < Mx) And (K + N <= Length(S)) And P4ReOne(P, I, S[K + N]) Do Inc(N);');
  L('  Ok := False;');
  L('  While (N >= Mn) And Not Ok Do');
  L('  Begin');
  L('    Ok := P4ReAt(P, S, Q, K + N);');
  L('    Dec(N);');
  L('  End;');
  L('  P4ReAt := Ok;');
  L('End;');
  L('Function P4Match(S, Pat : String) : Boolean;');
End;

Procedure Rt4;
Begin
  L('Begin');
  L('  If (Length(Pat) > 0) And (Pat[1] = ''^'') Then Delete(Pat, 1, 1);');
  L('  P4Match := P4ReAt(Pat, S, 1, 1);');
  L('End;');
  L('Procedure P4Throw; Forward;');
  L('Procedure P4ShowMessage(T : Char; S : String); Forward;');
  L('Procedure P4Message(T : Char; S : String);');
  L('Begin');
  L('  Sys.Message := S;');
  L('  Sys.MsgType := T;');
  L('  P4ShowMessage(T, S);');
  L('  If T = ''E'' Then P4Throw;');
  L('End;');
  L('Function P4InList(V, L : String) : Boolean;');
  L('Var P : LongInt; E : String;');
  L('Begin');
  L('  P4InList := False;');
  L('  V := P4Up(P4Trim(V));');
  L('  L := L + '','';');
  L('  While L <> '''' Do');
  L('  Begin');
  L('    P := Pos('','', L);');
  L('    E := P4Up(P4Trim(Copy(L, 1, P - 1)));');
  L('    Delete(L, 1, P);');
  L('    If E = V Then Begin P4InList := True; Exit; End;');
  L('  End;');
  L('End;');
  L('Function P4RefCheck(Ref, V : String) : Boolean; Forward;');
  L('Function P4CheckValue(T, F : LongInt; V : String; Var Msg : String) : Boolean;');
  L('Var I : LongInt; X, Lo, Hi : Double; Ok, Ok2 : Boolean; Nm : String; K : LongInt; Fn : P4TBoolFunc;');
  L('Begin');
  L('  P4CheckValue := True;');
  L('  Msg := '''';');
  L('  K := P4Fields[F].Kind;');
  L('  Nm := P4Fields[F].Lbl;');
  L('  For I := 1 To P4NRules Do');
  L('    If (P4Rules[I].TypeId = T) And (P4Rules[I].Fld = F) Then');
  L('    Begin');
  L('      Ok := True;');
  L('      Case P4Rules[I].Kind Of');
  L('        P4R_REQUIRED, P4R_KEY :');
  L('          If P4Rules[I].Kind = P4R_REQUIRED Then');
  L('          Begin');
  L('            If P4IsNumKind(K) Then Ok := P4StrToReal(V, Ok2) <> 0');
  L('            Else If K = P4K_DATE Then Ok := (P4Trim(V) <> '''') And (V <> ''0000-00-00'')');
  L('            Else Ok := P4Trim(V) <> '''';');
  L('            If Not Ok Then Msg := ''Le champ '' + Nm + '' est obligatoire'';');
  L('          End;');
  L('        P4R_RANGE, P4R_MIN, P4R_MAX :');
  L('          Begin');
  L('            If P4IsNumKind(K) Then');
  L('            Begin');
  L('              X := P4StrToReal(V, Ok2);');
  L('              Lo := P4StrToReal(P4Rules[I].A, Ok2); Hi := P4StrToReal(P4Rules[I].B, Ok2);');
  L('              If P4Rules[I].Kind = P4R_RANGE Then Ok := (X >= Lo) And (X <= Hi)');
  L('              Else If P4Rules[I].Kind = P4R_MIN Then Ok := X >= Lo');
  L('              Else Ok := X <= Lo;');
  L('            End');
  L('            Else If K = P4K_DATE Then');
  L('            Begin');
  L('              X := P4StrToDate(V); Lo := P4StrToDate(P4Rules[I].A); Hi := P4StrToDate(P4Rules[I].B);');
  L('              If P4Rules[I].Kind = P4R_RANGE Then Ok := (X >= Lo) And (X <= Hi)');
  L('              Else If P4Rules[I].Kind = P4R_MIN Then Ok := X >= Lo');
  L('              Else Ok := X <= Lo;');
  L('            End');
  L('            Else If P4Rules[I].Kind = P4R_RANGE Then Ok := (V >= P4Rules[I].A) And (V <= P4Rules[I].B)');
  L('            Else If P4Rules[I].Kind = P4R_MIN Then Ok := Length(P4Trim(V)) >= P4StrToInt(P4Rules[I].A, Ok2)');
  L('            Else Ok := Length(P4Trim(V)) <= P4StrToInt(P4Rules[I].A, Ok2);');
  L('            If Not Ok Then');
  L('            Begin');
  L('              If P4Rules[I].Kind = P4R_RANGE Then Msg := Nm + '' doit ''#136''tre entre '' + P4Rules[I].A + '' et '' + P4Rules[I].B');
  L('              Else If P4Rules[I].Kind = P4R_MIN Then Msg := Nm + '' : minimum '' + P4Rules[I].A');
  L('              Else Msg := Nm + '' : maximum '' + P4Rules[I].A;');
  L('            End;');
  L('          End;');
  L('        P4R_PATTERN :');
  L('          If (P4Trim(V) <> '''') And Not P4Match(V, P4Rules[I].A) Then');
  L('          Begin');
  L('            Ok := False; Msg := Nm + '' : format invalide ('' + P4Rules[I].A + '')'';');
  L('          End;');
  L('        P4R_VALUES :');
  L('          If (P4Trim(V) <> '''') And Not P4InList(V, P4Rules[I].A) Then');
  L('          Begin');
  L('            Ok := False; Msg := Nm + '' : valeurs permises '' + P4Rules[I].A;');
  L('          End;');
  L('        P4R_VALIDATE :');
  L('          If P4Rules[I].HasFn Then');
  L('          Begin');
  L('            Fn := P4Rules[I].Fn;');
  L('            Sys.Message := '''';');
  L('            If Not Fn(V) Then');
  L('            Begin');
  L('              Ok := False;');
  L('              If Sys.Message <> '''' Then Msg := Sys.Message Else Msg := Nm + '' : valeur refus''#130''e'';');
  L('            End;');
  L('          End;');
  L('        P4R_REFERENCE :');
  L('          If (P4Trim(V) <> '''') And Not P4RefCheck(P4Rules[I].A, V) Then');
  L('          Begin');
  L('            Ok := False; Msg := Nm + '' : '' + V + '' absent de '' + P4Rules[I].A;');
  L('          End;');
  L('      End;');
  L('      If Not Ok Then');
  L('      Begin');
  L('        P4CheckValue := False;');
  L('        Sys.Field := P4Fields[F].Name;');
  L('        Exit;');
  L('      End;');
  L('    End;');
  L('End;');
  L('Function P4ValidateRec(T : LongInt; Base : Pointer; Quiet : Boolean) : Boolean;');
  L('Var F : LongInt; Msg : String;');
  L('Begin');
  L('  P4ValidateRec := True;');
  L('  If (T < 1) Or (T > P4NTypes) Then Exit;');
  L('  For F := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('    If Not P4CheckValue(T, F, P4FieldStr(Base, F), Msg) Then');
  L('    Begin');
  L('      P4ValidateRec := False;');
  L('      Sys.SubRC := 8;');
  L('      Sys.Message := Msg;');
  L('      If Not Quiet Then P4ShowMessage(''E'', Msg);');
  L('      Exit;');
  L('    End;');
  L('  Sys.SubRC := 0;');
  L('End;');
  L('Procedure P4ApplyDefaults(T : LongInt; Base : Pointer);');
  L('Var I : LongInt; V : String;');
  L('Begin');
  L('  For I := 1 To P4NRules Do');
  L('    If (P4Rules[I].TypeId = T) And (P4Rules[I].Kind = P4R_DEFAULT) Then');
  L('    Begin');
  L('      V := P4Rules[I].A;');
  L('      If P4Up(V) = ''TODAY'' Then V := P4DateStr(Sys.Date)');
  L('      Else If P4Up(V) = ''NOW'' Then V := P4DateStr(Sys.Date) + '' '' + P4TimeStr(Sys.Time);');
  L('      P4SetFieldStr(Base, P4Rules[I].Fld, V);');
  L('    End;');
  L('End;');
  L('Function P4HasRule(T, F, Kind : LongInt) : Boolean;');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4HasRule := False;');
  L('  For I := 1 To P4NRules Do');
  L('    If (P4Rules[I].TypeId = T) And (P4Rules[I].Fld = F) And (P4Rules[I].Kind = Kind) Then');
  L('    Begin');
  L('      P4HasRule := True; Exit;');
  L('    End;');
  L('End;');
  L('Function P4RuleArg(T, F, Kind : LongInt) : String;');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4RuleArg := '''';');
  L('  For I := 1 To P4NRules Do');
  L('    If (P4Rules[I].TypeId = T) And (P4Rules[I].Fld = F) And (P4Rules[I].Kind = Kind) Then');
  L('    Begin');
  L('      P4RuleArg := P4Rules[I].A; Exit;');
  L('    End;');
  L('End;');
  L('Procedure P4Validate(T : LongInt; Base : Pointer);');
  L('Begin');
  L('  P4ValidateRec(T, Base, True);');
  L('End;');
  L('Const');
  L('  P4V_NULL = 0; P4V_INT = 1; P4V_REAL = 2; P4V_TEXT = 3; P4V_BLOB = 4;');
  L('  P4MaxCols = 64;');
  L('  P4D_SQLITE = 1; P4D_PG = 2; P4D_MYSQL = 3; P4D_MSSQL = 4; P4D_ORACLE = 5; P4D_ODBC = 6;');
  L('Type');
  L('  P4PLong = ^P4TLong;');
  L('  P4TLong = Record');
  L('    L : LongInt;');
  L('    C : Array[0..$FFFFFF] Of Char;');
  L('  End;');
  L('  P4TVal = Record');
  L('    T : Byte;');
  L('    N : Double;');
  L('    S : P4PStr;');
  L('    L : P4PLong;     { texte ou BLOB de plus de 255 octets (S en garde le debut) }');
  L('  End;');
  L('  P4PVals = ^P4TVals;');
  L('  P4TVals = Array[0..P4MaxCols * 4] Of P4TVal;');
  L('  P4PPtrs = ^P4TPtrs;');
  L('  P4TPtrs = Array[0..$FFFFFF] Of Pointer;');
  L('  P4TResult = Record');
  L('    NCol : LongInt;');
  L('    Col : Array[1..P4MaxCols] Of String[64];');
  L('    Rows : P4PPtrs;');
  L('    NRows, Cap : LongInt;');
  L('    Affected : LongInt;');
  L('  End;');
  L('  P4PResult = ^P4TResult;');
  L('Var');
  L('  P4ValTmp : String;');
  L('{ ---- textes alloues a la taille exacte (+ NUL final : sous OS2PC, la');
  L('  concatenation et la comparaison lisent les chaines en ASCIIZ) ---- }');
  L('Function P4NewStr(S : String) : P4PStr;');
  L('Var P : P4PStr;');
  L('Begin');
  L('  GetMem(P, Length(S) + 2);');
  L('  Move(S, P^, Length(S) + 1);');
  L('  P4PBytes(P)^[Length(S) + 1] := 0;');
  L('  P4NewStr := P;');
  L('End;');
  L('Procedure P4DisposeStr(Var P : P4PStr);');
  L('Begin');
  L('  If P <> Nil Then FreeMem(P, Length(P^) + 2);');
  L('  P := Nil;');
  L('End;');
  L('Procedure P4ValClear(Var V : P4TVal);');
  L('Begin');
  L('  If V.S <> Nil Then P4DisposeStr(V.S);');
  L('  If V.L <> Nil Then FreeMem(V.L, V.L^.L + 5);');
  L('  V.T := P4V_NULL; V.N := 0; V.S := Nil; V.L := Nil;');
  L('End;');
  L('Procedure P4ValSetLong(Var V : P4TVal; P : P4PLong; Blob : Boolean);');
  L('Var S : String; K : LongInt;');
  L('Begin');
  L('  P4ValClear(V);');
  L('  K := P^.L; If K > 255 Then K := 255;');
  L('  S[0] := Chr(K);');
  L('  If K > 0 Then Move(P^.C[0], S[1], K);');
  L('  If K < 255 Then S[K + 1] := #0;');
  L('  V.T := P4V_TEXT; If Blob Then V.T := P4V_BLOB;');
  L('  V.S := P4NewStr(S);');
  L('  If P^.L > 255 Then V.L := P Else FreeMem(P, P^.L + 5);');
  L('End;');
  L('Procedure P4ValSetText(Var V : P4TVal; S : String);');
  L('Begin');
  L('  P4ValClear(V);');
  L('  V.T := P4V_TEXT; V.S := P4NewStr(S);');
  L('End;');
  L('Procedure P4ValSetNum(Var V : P4TVal; X : Double; IsInt : Boolean);');
  L('Begin');
  L('  P4ValClear(V);');
  L('  If IsInt Then V.T := P4V_INT Else V.T := P4V_REAL;');
  L('  V.N := X;');
  L('End;');
  L('Procedure P4ValCopy(Var D : P4TVal; Var S : P4TVal);');
  L('Begin');
  L('  P4ValClear(D);');
  L('  D.T := S.T; D.N := S.N;');
  L('  If S.S <> Nil Then D.S := P4NewStr(S.S^);');
  L('  If S.L <> Nil Then');
  L('  Begin');
  L('    GetMem(D.L, S.L^.L + 5);');
  L('    Move(S.L^, D.L^, S.L^.L + 4);');
  L('  End;');
  L('End;');
  L('Function P4NumStr(X : Double; IsInt : Boolean) : String;');
  L('Var S : String;');
  L('Begin');
End;

Procedure Rt5;
Begin
  L('  If IsInt Or ((X = Int(X)) And (X < 1.0E15) And (X > -1.0E15)) Then');
  L('  Begin');
  L('    Str(X:0:0, S);');
  L('    If Not IsInt Then S := S + ''.0'';');
  L('  End');
  L('  Else If (X >= 1.0E15) Or (X <= -1.0E15) Then');
  L('  Begin');
  L('    Str(X, S);');
  L('    S := P4Trim(S);');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    Str(X:0:10, S);');
  L('    While (Length(S) > 1) And (S[Length(S)] = ''0'') Do Delete(S, Length(S), 1);');
  L('    If S[Length(S)] = ''.'' Then S := S + ''0'';');
  L('  End;');
  L('  P4NumStr := S;');
  L('End;');
  L('Function P4ValStr(Var V : P4TVal) : String;');
  L('Begin');
  L('  Case V.T Of');
  L('    P4V_NULL : P4ValStr := '''';');
  L('    P4V_INT : P4ValStr := P4NumStr(V.N, True);');
  L('    P4V_REAL : P4ValStr := P4NumStr(V.N, False);');
  L('  Else');
  L('    If V.S <> Nil Then P4ValStr := V.S^ Else P4ValStr := '''';');
  L('  End;');
  L('End;');
  L('Function P4LooksNum(S : String; Var X : Double; Var IsInt : Boolean) : Boolean;');
  L('Var C : Integer; I : LongInt; Dig : Boolean;');
  L('Begin');
  L('  P4LooksNum := False;');
  L('  S := P4Trim(S);');
  L('  If S = '''' Then Exit;');
  L('  Dig := False; IsInt := True;');
  L('  For I := 1 To Length(S) Do');
  L('    Case S[I] Of');
  L('      ''0''..''9'' : Dig := True;');
  L('      ''.'', ''e'', ''E'' : IsInt := False;');
  L('      ''+'', ''-'' : If (I > 1) And (UpCase(S[I - 1]) <> ''E'') Then Exit;');
  L('    Else');
  L('      Exit;');
  L('    End;');
  L('  If Not Dig Then Exit;');
  L('  If S[1] = ''.'' Then S := ''0'' + S;');
  L('  Val(S, X, C);');
  L('  If C <> 0 Then Exit;');
  L('  If IsInt And ((X > 9.0E15) Or (X < -9.0E15)) Then IsInt := False;');
  L('  P4LooksNum := True;');
  L('End;');
  L('Procedure P4ResInit(Var R : P4TResult);');
  L('Begin');
  L('  R.NCol := 0; R.Rows := Nil; R.NRows := 0; R.Cap := 0; R.Affected := 0;');
  L('End;');
  L('Procedure P4ResFree(Var R : P4TResult);');
  L('Var I, J : LongInt; Row : P4PVals;');
  L('Begin');
  L('  For I := 0 To R.NRows - 1 Do');
  L('  Begin');
  L('    Row := R.Rows^[I];');
  L('    For J := 0 To R.NCol - 1 Do P4ValClear(Row^[J]);');
  L('    FreeMem(Row, R.NCol * SizeOf(P4TVal));');
  L('  End;');
  L('  If R.Rows <> Nil Then FreeMem(R.Rows, R.Cap * SizeOf(Pointer));');
  L('  R.Rows := Nil; R.NRows := 0; R.Cap := 0;');
  L('End;');
  L('Function P4ResAddRow(Var R : P4TResult) : P4PVals;');
  L('Var NP : P4PPtrs; NC, I : LongInt; Row : P4PVals;');
  L('Begin');
  L('  If R.NRows >= R.Cap Then');
  L('  Begin');
  L('    NC := R.Cap * 2;');
  L('    If NC < 32 Then NC := 32;');
  L('    GetMem(NP, NC * SizeOf(Pointer));');
  L('    If R.Rows <> Nil Then');
  L('    Begin');
  L('      Move(R.Rows^, NP^, R.NRows * SizeOf(Pointer));');
  L('      FreeMem(R.Rows, R.Cap * SizeOf(Pointer));');
  L('    End;');
  L('    R.Rows := NP; R.Cap := NC;');
  L('  End;');
  L('  GetMem(Row, R.NCol * SizeOf(P4TVal));');
  L('  For I := 0 To R.NCol - 1 Do');
  L('  Begin');
  L('    Row^[I].T := P4V_NULL; Row^[I].N := 0; Row^[I].S := Nil; Row^[I].L := Nil;');
  L('  End;');
  L('  R.Rows^[R.NRows] := Row;');
  L('  Inc(R.NRows);');
  L('  P4ResAddRow := Row;');
  L('End;');
  L('Const');
  L('  P4Cp850 : Array[128..255] Of Word = (');
  L('    $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,');
  L('    $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,');
  L('    $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,');
  L('    $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,$00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,');
  L('    $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,$255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,');
  L('    $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,$00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,');
  L('    $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,$00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,');
  L('    $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,$00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0);');
  L('Function P4ToUtf8(S : String) : String;');
  L('Var R : String; I : LongInt; U : LongInt;');
  L('Begin');
  L('  R := '''';');
  L('  For I := 1 To Length(S) Do');
  L('  Begin');
  L('    If Ord(S[I]) < 128 Then U := Ord(S[I]) Else U := P4Cp850[Ord(S[I])];');
  L('    If U < $80 Then R := R + Chr(U)');
  L('    Else If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))');
  L('    Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));');
  L('    If Length(R) >= 250 Then Break;');
  L('  End;');
  L('  P4ToUtf8 := R;');
  L('End;');
  L('Function P4FromUtf8(S : String) : String;');
  L('Var R : String; I, U, J : LongInt; C : Char;');
  L('Begin');
  L('  R := ''''; I := 1;');
  L('  While I <= Length(S) Do');
  L('  Begin');
  L('    If Ord(S[I]) < $80 Then Begin U := Ord(S[I]); Inc(I); End');
  L('    Else If (Ord(S[I]) And $E0) = $C0 Then');
  L('    Begin');
  L('      U := (Ord(S[I]) And $1F) Shl 6;');
  L('      If I + 1 <= Length(S) Then U := U Or (Ord(S[I + 1]) And $3F);');
  L('      I := I + 2;');
  L('    End');
  L('    Else If (Ord(S[I]) And $F0) = $E0 Then');
  L('    Begin');
  L('      U := (Ord(S[I]) And $0F) Shl 12;');
  L('      If I + 2 <= Length(S) Then U := U Or ((Ord(S[I + 1]) And $3F) Shl 6) Or (Ord(S[I + 2]) And $3F);');
  L('      I := I + 3;');
  L('    End');
  L('    Else Begin U := $3F; I := I + 4; End;');
  L('    If U < 128 Then C := Chr(U)');
  L('    Else');
  L('    Begin');
  L('      C := ''?'';');
  L('      For J := 128 To 255 Do If P4Cp850[J] = U Then Begin C := Chr(J); Break; End;');
  L('    End;');
  L('    R := R + C;');
  L('  End;');
  L('  P4FromUtf8 := R;');
  L('End;');
  L('Const');
  L('  P4SqlMax = 65000;');
  L('  P4MaxTok = 4096;');
  L('  P4TK_ID = 1; P4TK_NUM = 2; P4TK_STR = 3; P4TK_SYM = 4; P4TK_END = 5; P4TK_BLOB = 6;');
  L('Var');
  L('  P4Sql : Array[0..P4SqlMax] Of Char;');
  L('  P4SqlLen : LongInt;');
  L('  P4TokK : Array[0..P4MaxTok] Of Byte;');
  L('  P4TokS : Array[0..P4MaxTok] Of P4PStr;');
  L('  P4TokP : Array[0..P4MaxTok] Of LongInt;');
  L('  P4NTok, P4TP : LongInt;');
  L('  P4LexBuf : P4PLong;');
  L('Function P4NewLong(Var Buf; Len : LongInt) : P4PLong;');
  L('Var P : P4PLong;');
  L('Begin');
  L('  GetMem(P, Len + 5);');
  L('  P^.L := Len;');
  L('  If Len > 0 Then Move(Buf, P^.C[0], Len);');
  L('  P4NewLong := P;');
  L('End;');
  L('Procedure P4FreeLong(Var P : P4PLong);');
  L('Begin');
  L('  If P <> Nil Then FreeMem(P, P^.L + 5);');
  L('  P := Nil;');
  L('End;');
  L('Function P4LongPart(P : P4PLong; A, N : LongInt) : String;');
  L('Var S : String;');
  L('Begin');
  L('  If N > 255 Then N := 255;');
  L('  If A + N > P^.L Then N := P^.L - A;');
  L('  If N < 0 Then N := 0;');
  L('  S[0] := Chr(N);');
  L('  If N > 0 Then Move(P^.C[A], S[1], N);');
  L('  If N < 255 Then S[N + 1] := #0;     { OS2PC : chaines Pascal suivies d''un NUL }');
  L('  P4LongPart := S;');
  L('End;');
  L('Procedure P4SqlNew;');
  L('Begin');
  L('  P4SqlLen := 0;');
  L('End;');
  L('Procedure P4SqlTxt(S : String);');
  L('Begin');
  L('  If P4SqlLen + Length(S) > P4SqlMax Then Exit;');
  L('  If Length(S) > 0 Then Move(S[1], P4Sql[P4SqlLen], Length(S));');
  L('  P4SqlLen := P4SqlLen + Length(S);');
  L('End;');
  L('Function P4SqlPart(A, N : LongInt) : String;');
  L('Var S : String;');
  L('Begin');
  L('  If N > 255 Then N := 255;');
  L('  If A + N > P4SqlLen Then N := P4SqlLen - A;');
  L('  If N < 0 Then N := 0;');
  L('  S[0] := Chr(N);');
  L('  If N > 0 Then Move(P4Sql[A], S[1], N);');
  L('  If N < 255 Then S[N + 1] := #0;');
  L('  P4SqlPart := S;');
  L('End;');
  L('Procedure P4LexFree;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 0 To P4NTok - 1 Do P4DisposeStr(P4TokS[I]);');
  L('  P4NTok := 0;');
  L('End;');
  L('Procedure P4LexAdd(K : LongInt; S : String; Pos_ : LongInt);');
  L('Begin');
  L('  If P4NTok >= P4MaxTok Then Exit;');
  L('  P4TokK[P4NTok] := K;');
  L('  P4TokS[P4NTok] := P4NewStr(S);');
  L('  P4TokP[P4NTok] := Pos_;');
  L('  Inc(P4NTok);');
  L('End;');
  L('Function P4Lex(P : P4PLong) : Boolean;');
  L('Var I, J, N : LongInt; C : Char; S : String;');
  L('Begin');
  L('  P4LexFree;');
  L('  P4LexBuf := P;');
  L('  P4Lex := False;');
  L('  I := 0; N := P^.L;');
  L('  While I < N Do');
  L('  Begin');
  L('    C := P^.C[I];');
  L('    If C <= '' '' Then Inc(I)');
  L('    Else If (C = ''-'') And (I + 1 < N) And (P^.C[I + 1] = ''-'') Then');
  L('    Begin');
  L('      While (I < N) And (P^.C[I] <> #10) Do Inc(I);');
  L('    End');
  L('    Else If (C = ''/'') And (I + 1 < N) And (P^.C[I + 1] = ''*'') Then');
  L('    Begin');
  L('      I := I + 2;');
  L('      While (I + 1 < N) And Not ((P^.C[I] = ''*'') And (P^.C[I + 1] = ''/'')) Do Inc(I);');
  L('      I := I + 2;');
  L('    End');
  L('    Else If ((C = ''x'') Or (C = ''X'')) And (I + 1 < N) And (P^.C[I + 1] = '''''''') Then');
  L('    Begin');
  L('      J := I + 2; S := '''';');
  L('      While (J < N) And (P^.C[J] <> '''''''') Do Begin If Length(S) < 255 Then S := S + P^.C[J]; Inc(J); End;');
  L('      P4LexAdd(P4TK_BLOB, S, I);');
  L('      I := J + 1;');
  L('    End');
  L('    Else If (C In [''A''..''Z'', ''a''..''z'', ''_'']) Or (C >= #128) Then');
  L('    Begin');
  L('      J := I; S := '''';');
  L('      While (J < N) And ((P^.C[J] In [''A''..''Z'', ''a''..''z'', ''0''..''9'', ''_'', ''$'']) Or (P^.C[J] >= #128)) Do');
  L('      Begin');
  L('        If Length(S) < 255 Then S := S + P^.C[J];');
  L('        Inc(J);');
End;

Procedure Rt6;
Begin
  L('      End;');
  L('      P4LexAdd(P4TK_ID, S, I);');
  L('      I := J;');
  L('    End');
  L('    Else If (C = ''"'') Or (C = ''['') Or (C = ''`'') Then');
  L('    Begin');
  L('      If C = ''['' Then C := '']'';');
  L('      J := I + 1; S := '''';');
  L('      While (J < N) And (P^.C[J] <> C) Do Begin If Length(S) < 255 Then S := S + P^.C[J]; Inc(J); End;');
  L('      If J >= N Then Exit;');
  L('      P4LexAdd(P4TK_ID, S, I);');
  L('      I := J + 1;');
  L('    End');
  L('    Else If (C In [''0''..''9'']) Or ((C = ''.'') And (I + 1 < N) And (P^.C[I + 1] In [''0''..''9''])) Then');
  L('    Begin');
  L('      J := I; S := '''';');
  L('      While (J < N) And (P^.C[J] In [''0''..''9'', ''.'']) Do Begin S := S + P^.C[J]; Inc(J); End;');
  L('      If (J < N) And (P^.C[J] In [''e'', ''E'']) Then');
  L('      Begin');
  L('        S := S + ''E''; Inc(J);');
  L('        If (J < N) And (P^.C[J] In [''+'', ''-'']) Then Begin S := S + P^.C[J]; Inc(J); End;');
  L('        While (J < N) And (P^.C[J] In [''0''..''9'']) Do Begin S := S + P^.C[J]; Inc(J); End;');
  L('      End;');
  L('      P4LexAdd(P4TK_NUM, S, I);');
  L('      I := J;');
  L('    End');
  L('    Else If C = '''''''' Then');
  L('    Begin');
  L('      J := I + 1; S := '''';');
  L('      While True Do');
  L('      Begin');
  L('        If J >= N Then Exit;');
  L('        If P^.C[J] = '''''''' Then');
  L('        Begin');
  L('          If (J + 1 < N) And (P^.C[J + 1] = '''''''') Then Begin If Length(S) < 255 Then S := S + ''''''''; J := J + 2; End');
  L('          Else Break;');
  L('        End');
  L('        Else Begin If Length(S) < 255 Then S := S + P^.C[J]; Inc(J); End;');
  L('      End;');
  L('      P4LexAdd(P4TK_STR, S, I);');
  L('      I := J + 1;');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      S := C;');
  L('      If I + 1 < N Then');
  L('      Begin');
  L('        If ((C = ''<'') And (P^.C[I + 1] In [''='', ''>''])) Or ((C = ''>'') And (P^.C[I + 1] = ''='')) Or');
  L('           ((C = ''!'') And (P^.C[I + 1] = ''='')) Or ((C = ''|'') And (P^.C[I + 1] = ''|'')) Or');
  L('           ((C = ''='') And (P^.C[I + 1] = ''='')) Then S := S + P^.C[I + 1];');
  L('      End;');
  L('      If S = ''=='' Then P4LexAdd(P4TK_SYM, ''='', I) Else P4LexAdd(P4TK_SYM, S, I);');
  L('      I := I + Length(S);');
  L('    End;');
  L('  End;');
  L('  P4LexAdd(P4TK_END, '''', N);');
  L('  P4TP := 0;');
  L('  P4Lex := True;');
  L('End;');
  L('Function P4TokU : String;');
  L('Begin');
  L('  If P4TokK[P4TP] = P4TK_ID Then P4TokU := P4Up(P4TokS[P4TP]^)');
  L('  Else If P4TokK[P4TP] = P4TK_SYM Then P4TokU := P4TokS[P4TP]^');
  L('  Else P4TokU := #0;');
  L('End;');
  L('Function P4TokIs(S : String) : Boolean;');
  L('Begin');
  L('  P4TokIs := ((P4TokK[P4TP] = P4TK_ID) Or (P4TokK[P4TP] = P4TK_SYM)) And (P4TokU = S);');
  L('End;');
  L('Function P4TokAccept(S : String) : Boolean;');
  L('Begin');
  L('  If P4TokIs(S) Then Begin Inc(P4TP); P4TokAccept := True; End Else P4TokAccept := False;');
  L('End;');
  L('Function P4TokText : String;');
  L('Begin');
  L('  P4TokText := P4TokS[P4TP]^;');
  L('End;');
  L('Function P4TokSpan(A, B : LongInt) : String;');
  L('Begin');
  L('  P4TokSpan := P4LongPart(P4LexBuf, P4TokP[A], P4TokP[B] - P4TokP[A]);');
  L('End;');
  L('{ KeySpec : un caractere par champ de la cle (indice du champ dans le type,');
  L('  1 = premier) ; pour une table d''elements simples (sans type), la cle est');
  L('  l''element entier (KeySpec = #0) }');
  L('Var');
  L('  P4TmpRow : P4PBytes;');
  L('  P4TmpRowSize : LongInt;');
  L('  P4SortSpec : String;');
  L('  P4SortT : LongInt;');
  L('Procedure P4TabInit(Var T : P4TTable; RecSize, TypeId, Kind, ElemKind : LongInt; KeySpec : String);');
  L('Begin');
  L('  T.Data := Nil; T.Count := 0; T.Cap := 0;');
  L('  T.RecSize := RecSize; T.TypeId := TypeId; T.Kind := Kind; T.ElemKind := ElemKind;');
  L('  T.KeySpec := KeySpec;');
  L('  T.Hash := Nil; T.HashCap := 0;');
  L('End;');
  L('Procedure P4TabFree(Var T : P4TTable);');
  L('Begin');
  L('  If T.Data <> Nil Then FreeMem(T.Data, T.Cap * T.RecSize);');
  L('  If T.Hash <> Nil Then FreeMem(T.Hash, T.HashCap * 4);');
  L('  T.Data := Nil; T.Count := 0; T.Cap := 0; T.Hash := Nil; T.HashCap := 0;');
  L('End;');
  L('Procedure P4TabClear(Var T : P4TTable);');
  L('Begin');
  L('  P4TabFree(T);');
  L('End;');
  L('Function Lines(Var T : P4TTable) : LongInt;');
  L('Begin');
  L('  Lines := T.Count;');
  L('End;');
  L('Function P4Row(Var T : P4TTable; I : LongInt) : Pointer;');
  L('Begin');
  L('  If (I < 1) Or (I > T.Count) Then');
  L('  Begin');
  L('    WriteLn(P4Out, ''Pascal/4 : indice '', I, '' hors de la table ('', T.Count, '' lignes)'');');
  L('    P4Halt(204);');
  L('  End;');
  L('  P4Row := @T.Data^[(I - 1) * T.RecSize];');
  L('End;');
  L('Procedure P4TabGrow(Var T : P4TTable; N : LongInt);');
  L('Var NC : LongInt; ND : P4PBytes;');
  L('Begin');
  L('  If N <= T.Cap Then Exit;');
  L('  NC := T.Cap * 2;');
  L('  If NC < 16 Then NC := 16;');
  L('  While NC < N Do NC := NC * 2;');
  L('  GetMem(ND, NC * T.RecSize);');
  L('  FillChar(ND^, NC * T.RecSize, 0);');
  L('  If T.Data <> Nil Then');
  L('  Begin');
  L('    Move(T.Data^, ND^, T.Count * T.RecSize);');
  L('    FreeMem(T.Data, T.Cap * T.RecSize);');
  L('  End;');
  L('  T.Data := ND; T.Cap := NC;');
  L('End;');
  L('{ comparaison de deux lignes selon une liste de champs (Spec : indice du');
  L('  champ dans le type, bit 7 = ordre decroissant) }');
  L('Function P4CmpRows(Var T : P4TTable; A, B : Pointer; Spec : String) : LongInt;');
  L('Var I, F, R : LongInt; Desc : Boolean;');
  L('Begin');
  L('  P4CmpRows := 0;');
  L('  If (T.TypeId = 0) Or (Spec = '''') Or (Spec = #0) Then');
  L('  Begin');
  L('    Case T.ElemKind Of');
  L('      P4K_STR :');
  L('        Begin');
  L('          P4Cmp1 := P4PStr(A)^; P4Cmp2 := P4PStr(B)^;');
  L('          If P4Cmp1 < P4Cmp2 Then R := -1 Else If P4Cmp1 > P4Cmp2 Then R := 1 Else R := 0;');
  L('        End;');
  L('      P4K_INT, P4K_UINT, P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY, P4K_DATE, P4K_TIME, P4K_DTIME, P4K_TSTAMP, P4K_CHAR, P4K_BOOL :');
  L('        Begin');
  L('          P4Fields[P4MaxFields].Ofs := 0; P4Fields[P4MaxFields].Size := T.RecSize;');
  L('          P4Fields[P4MaxFields].Kind := T.ElemKind; P4Fields[P4MaxFields].Dec := 6;');
  L('          R := P4CmpField(A, B, P4MaxFields);');
  L('        End;');
  L('    Else');
  L('      Begin');
  L('        R := 0; I := 0;');
  L('        While (I < T.RecSize) And (R = 0) Do');
  L('        Begin');
  L('          If P4PBytes(A)^[I] < P4PBytes(B)^[I] Then R := -1');
  L('          Else If P4PBytes(A)^[I] > P4PBytes(B)^[I] Then R := 1;');
  L('          Inc(I);');
  L('        End;');
  L('      End;');
  L('    End;');
  L('    If (Spec <> '''') And (Ord(Spec[1]) >= 128) Then R := -R;');
  L('    P4CmpRows := R;');
  L('    Exit;');
  L('  End;');
  L('  For I := 1 To Length(Spec) Do');
  L('  Begin');
  L('    F := Ord(Spec[I]) And 127; Desc := Ord(Spec[I]) >= 128;');
  L('    If F < 1 Then F := 1;');
  L('    R := P4CmpField(A, B, P4Types[T.TypeId].First + F - 1);');
  L('    If Desc Then R := -R;');
  L('    If R <> 0 Then Begin P4CmpRows := R; Exit; End;');
  L('  End;');
  L('End;');
  L('Function P4KeyOf(Var T : P4TTable) : String;');
  L('Var I : LongInt; S : String;');
  L('Begin');
  L('  If T.KeySpec <> '''' Then Begin P4KeyOf := T.KeySpec; Exit; End;');
  L('  S := '''';');
  L('  If T.TypeId > 0 Then');
  L('  Begin');
  L('    For I := 1 To P4Types[T.TypeId].Count Do');
  L('      If P4Fields[P4Types[T.TypeId].First + I - 1].Key Then S := S + Chr(I);');
  L('    If S = '''' Then');
  L('      For I := 1 To P4Types[T.TypeId].Count Do');
  L('        If Not P4IsNumKind(P4Fields[P4Types[T.TypeId].First + I - 1].Kind) Then S := S + Chr(I);');
  L('  End;');
  L('  P4KeyOf := S;');
  L('End;');
  L('Function P4HashKey(Var T : P4TTable; P : Pointer) : LongInt;');
  L('Var H, I, F : LongInt; S, K : String;');
  L('Begin');
  L('  K := P4KeyOf(T);');
  L('  S := '''';');
  L('  If (T.TypeId = 0) Or (K = '''') Or (K = #0) Then');
  L('  Begin');
  L('    If T.ElemKind = P4K_STR Then S := P4PStr(P)^');
  L('    Else');
  L('      For I := 0 To T.RecSize - 1 Do S := S + Chr(P4PBytes(P)^[I]);');
  L('  End');
  L('  Else');
  L('    For I := 1 To Length(K) Do');
  L('    Begin');
  L('      F := P4Types[T.TypeId].First + (Ord(K[I]) And 127) - 1;');
  L('      S := S + P4FieldStr(P, F) + #1;');
  L('    End;');
  L('  H := LongInt($811C9DC5);');
  L('  For I := 1 To Length(S) Do');
  L('    H := (H Xor Ord(S[I])) * 16777619;');
  L('  P4HashKey := H And $7FFFFFFF;');
  L('End;');
  L('Procedure P4HashBuild(Var T : P4TTable);');
  L('Var I, H, NC : LongInt;');
  L('Begin');
  L('  NC := 64;');
  L('  While NC < T.Count * 2 + 2 Do NC := NC * 2;');
  L('  If T.Hash <> Nil Then FreeMem(T.Hash, T.HashCap * 4);');
  L('  GetMem(T.Hash, NC * 4);');
  L('  T.HashCap := NC;');
  L('  For I := 0 To NC - 1 Do T.Hash^[I] := 0;');
  L('  For I := 1 To T.Count Do');
  L('  Begin');
  L('    H := P4HashKey(T, @T.Data^[(I - 1) * T.RecSize]) Mod NC;');
  L('    While T.Hash^[H] <> 0 Do H := (H + 1) Mod NC;');
  L('    T.Hash^[H] := I;');
  L('  End;');
  L('End;');
  L('Function P4HashFind(Var T : P4TTable; P : Pointer) : LongInt;');
  L('Var H, I : LongInt; K : String;');
  L('Begin');
  L('  P4HashFind := 0;');
  L('  If T.Count = 0 Then Exit;');
  L('  If (T.Hash = Nil) Or (T.HashCap < T.Count * 2) Then P4HashBuild(T);');
  L('  K := P4KeyOf(T);');
  L('  H := P4HashKey(T, P) Mod T.HashCap;');
  L('  While T.Hash^[H] <> 0 Do');
  L('  Begin');
  L('    I := T.Hash^[H];');
  L('    If P4CmpRows(T, @T.Data^[(I - 1) * T.RecSize], P, K) = 0 Then');
  L('    Begin');
  L('      P4HashFind := I; Exit;');
  L('    End;');
  L('    H := (H + 1) Mod T.HashCap;');
  L('  End;');
  L('End;');
End;

Procedure Rt7;
Begin
  L('Function P4BSearch(Var T : P4TTable; P : Pointer; Spec : String; Var Found : Boolean) : LongInt;');
  L('Var Lo, Hi, Mid, C : LongInt;');
  L('Begin');
  L('  Lo := 1; Hi := T.Count + 1; Found := False;');
  L('  While Lo < Hi Do');
  L('  Begin');
  L('    Mid := (Lo + Hi) Div 2;');
  L('    C := P4CmpRows(T, @T.Data^[(Mid - 1) * T.RecSize], P, Spec);');
  L('    If C < 0 Then Lo := Mid + 1 Else Hi := Mid;');
  L('  End;');
  L('  If (Lo <= T.Count) And (P4CmpRows(T, @T.Data^[(Lo - 1) * T.RecSize], P, Spec) = 0) Then Found := True;');
  L('  P4BSearch := Lo;');
  L('End;');
  L('Procedure P4TabInsertAt(Var T : P4TTable; P : Pointer; I : LongInt);');
  L('Begin');
  L('  If I < 1 Then I := 1;');
  L('  If I > T.Count + 1 Then I := T.Count + 1;');
  L('  P4TabGrow(T, T.Count + 1);');
  L('  If I <= T.Count Then');
  L('    Move(T.Data^[(I - 1) * T.RecSize], T.Data^[I * T.RecSize], (T.Count - I + 1) * T.RecSize);');
  L('  Move(P^, T.Data^[(I - 1) * T.RecSize], T.RecSize);');
  L('  Inc(T.Count);');
  L('  If T.Hash <> Nil Then Begin FreeMem(T.Hash, T.HashCap * 4); T.Hash := Nil; T.HashCap := 0; End;');
  L('  Sys.TabIndex := I;');
  L('End;');
  L('Procedure P4Append(Var T : P4TTable; P : Pointer);');
  L('Var I : LongInt; F : Boolean;');
  L('Begin');
  L('  Sys.SubRC := 0;');
  L('  Case T.Kind Of');
  L('    P4T_SORTED :');
  L('      Begin');
  L('        I := P4BSearch(T, P, P4KeyOf(T), F);');
  L('        While (I <= T.Count) And (P4CmpRows(T, @T.Data^[(I - 1) * T.RecSize], P, P4KeyOf(T)) = 0) Do Inc(I);');
  L('        P4TabInsertAt(T, P, I);');
  L('      End;');
  L('    P4T_HASHED :');
  L('      Begin');
  L('        If P4HashFind(T, P) > 0 Then Begin Sys.SubRC := 4; Exit; End;');
  L('        P4TabInsertAt(T, P, T.Count + 1);');
  L('      End;');
  L('  Else');
  L('    P4TabInsertAt(T, P, T.Count + 1);');
  L('  End;');
  L('End;');
  L('Procedure P4Insert(Var T : P4TTable; P : Pointer; I : LongInt);');
  L('Begin');
  L('  Sys.SubRC := 0;');
  L('  If (T.Kind <> P4T_STANDARD) Or (I <= 0) Then P4Append(T, P)');
  L('  Else If I > T.Count + 1 Then Sys.SubRC := 4');
  L('  Else P4TabInsertAt(T, P, I);');
  L('End;');
  L('Procedure P4TabDel(Var T : P4TTable; I : LongInt);');
  L('Begin');
  L('  If (I < 1) Or (I > T.Count) Then Begin Sys.SubRC := 4; Exit; End;');
  L('  If I < T.Count Then');
  L('    Move(T.Data^[I * T.RecSize], T.Data^[(I - 1) * T.RecSize], (T.Count - I) * T.RecSize);');
  L('  Dec(T.Count);');
  L('  If T.Hash <> Nil Then Begin FreeMem(T.Hash, T.HashCap * 4); T.Hash := Nil; T.HashCap := 0; End;');
  L('  Sys.SubRC := 0;');
  L('End;');
  L('Function P4TabFetch(Var T : P4TTable; Var I : LongInt; Last : LongInt; P : Pointer) : Boolean;');
  L('Begin');
  L('  Inc(I);');
  L('  If (I > T.Count) Or ((Last > 0) And (I > Last)) Then');
  L('  Begin');
  L('    P4TabFetch := False; Exit;');
  L('  End;');
  L('  If P <> Nil Then Move(T.Data^[(I - 1) * T.RecSize], P^, T.RecSize);');
  L('  Sys.TabIndex := I;');
  L('  P4TabFetch := True;');
  L('End;');
  L('Procedure P4TabGet(Var T : P4TTable; I : LongInt; P : Pointer);');
  L('Begin');
  L('  If (I < 1) Or (I > T.Count) Then Begin Sys.SubRC := 4; Exit; End;');
  L('  Move(T.Data^[(I - 1) * T.RecSize], P^, T.RecSize);');
  L('  Sys.TabIndex := I; Sys.SubRC := 0;');
  L('End;');
  L('Procedure P4ReadIndex(Var T : P4TTable; I : LongInt; P : Pointer);');
  L('Begin');
  L('  P4TabGet(T, I, P);');
  L('End;');
  L('{ READ TABLE ... WITH KEY : K = ligne modele (champs de la cle remplis),');
  L('  Spec = champs compares ; copie la ligne trouvee dans P (si P <> Nil) }');
  L('Procedure P4ReadKey(Var T : P4TTable; K : Pointer; Spec : String; P : Pointer; Binary : Boolean);');
  L('Var I : LongInt; F : Boolean;');
  L('Begin');
  L('  Sys.SubRC := 4; Sys.TabIndex := 0;');
  L('  If T.Count = 0 Then Exit;');
  L('  If (T.Kind = P4T_HASHED) And (Spec = P4KeyOf(T)) Then');
  L('  Begin');
  L('    I := P4HashFind(T, K);');
  L('    If I > 0 Then');
  L('    Begin');
  L('      Sys.SubRC := 0; Sys.TabIndex := I;');
  L('      If P <> Nil Then Move(T.Data^[(I - 1) * T.RecSize], P^, T.RecSize);');
  L('    End;');
  L('    Exit;');
  L('  End;');
  L('  If Binary Or ((T.Kind = P4T_SORTED) And (Copy(P4KeyOf(T), 1, Length(Spec)) = Spec)) Then');
  L('  Begin');
  L('    I := P4BSearch(T, K, Spec, F);');
  L('    If F Then');
  L('    Begin');
  L('      Sys.SubRC := 0; Sys.TabIndex := I;');
  L('      If P <> Nil Then Move(T.Data^[(I - 1) * T.RecSize], P^, T.RecSize);');
  L('    End');
  L('    Else Sys.TabIndex := I;');
  L('    Exit;');
  L('  End;');
  L('  For I := 1 To T.Count Do');
  L('    If P4CmpRows(T, @T.Data^[(I - 1) * T.RecSize], K, Spec) = 0 Then');
  L('    Begin');
  L('      Sys.SubRC := 0; Sys.TabIndex := I;');
  L('      If P <> Nil Then Move(T.Data^[(I - 1) * T.RecSize], P^, T.RecSize);');
  L('      Exit;');
  L('    End;');
  L('End;');
  L('{ MODIFY itab FROM wa [INDEX n] [TRANSPORTING f...] ; I <= 0 : par la cle');
  L('  (SORTED, HASHED) ou la ligne courante de la boucle (STANDARD) }');
  L('Procedure P4Modify(Var T : P4TTable; P : Pointer; I : LongInt; Transp : String);');
  L('Var F : Boolean; J, Fi : LongInt;');
  L('Begin');
  L('  Sys.SubRC := 4;');
  L('  If I <= 0 Then');
  L('  Begin');
  L('    If T.Kind = P4T_HASHED Then I := P4HashFind(T, P)');
  L('    Else If T.Kind = P4T_SORTED Then');
  L('    Begin');
  L('      I := P4BSearch(T, P, P4KeyOf(T), F);');
  L('      If Not F Then I := 0;');
  L('    End');
  L('    Else I := Sys.TabIndex;');
  L('  End;');
  L('  If (I < 1) Or (I > T.Count) Then Exit;');
  L('  If (Transp = '''') Or (T.TypeId = 0) Then');
  L('    Move(P^, T.Data^[(I - 1) * T.RecSize], T.RecSize)');
  L('  Else');
  L('    For J := 1 To Length(Transp) Do');
  L('    Begin');
  L('      Fi := P4Types[T.TypeId].First + Ord(Transp[J]) - 1;');
  L('      Move(P4PBytes(P)^[P4Fields[Fi].Ofs], T.Data^[(I - 1) * T.RecSize + P4Fields[Fi].Ofs], P4Fields[Fi].Size);');
  L('    End;');
  L('  If T.Hash <> Nil Then Begin FreeMem(T.Hash, T.HashCap * 4); T.Hash := Nil; T.HashCap := 0; End;');
  L('  Sys.SubRC := 0; Sys.TabIndex := I;');
  L('End;');
  L('Procedure P4DeleteKey(Var T : P4TTable; P : Pointer);');
  L('Begin');
  L('  P4ReadKey(T, P, P4KeyOf(T), Nil, False);');
  L('  If Sys.SubRC = 0 Then P4TabDel(T, Sys.TabIndex);');
  L('End;');
  L('Procedure P4DelDup(Var T : P4TTable; Spec : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  If Spec = '''' Then Spec := P4KeyOf(T);');
  L('  I := 2;');
  L('  While I <= T.Count Do');
  L('    If P4CmpRows(T, @T.Data^[(I - 2) * T.RecSize], @T.Data^[(I - 1) * T.RecSize], Spec) = 0 Then P4TabDel(T, I)');
  L('    Else Inc(I);');
  L('  Sys.SubRC := 0;');
  L('End;');
  L('Procedure P4MergeSort(Var T : P4TTable; Tmp : P4PBytes; Lo, Hi : LongInt);');
  L('Var Mid, I, J, K, R : LongInt;');
  L('Begin');
  L('  If Hi - Lo < 1 Then Exit;');
  L('  Mid := (Lo + Hi) Div 2;');
  L('  P4MergeSort(T, Tmp, Lo, Mid);');
  L('  P4MergeSort(T, Tmp, Mid + 1, Hi);');
  L('  I := Lo; J := Mid + 1; K := 0;');
  L('  R := T.RecSize;');
  L('  While (I <= Mid) And (J <= Hi) Do');
  L('  Begin');
  L('    If P4CmpRows(T, @T.Data^[(J - 1) * R], @T.Data^[(I - 1) * R], P4SortSpec) < 0 Then');
  L('    Begin');
  L('      Move(T.Data^[(J - 1) * R], Tmp^[K * R], R); Inc(J);');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      Move(T.Data^[(I - 1) * R], Tmp^[K * R], R); Inc(I);');
  L('    End;');
  L('    Inc(K);');
  L('  End;');
  L('  While I <= Mid Do Begin Move(T.Data^[(I - 1) * R], Tmp^[K * R], R); Inc(I); Inc(K); End;');
  L('  While J <= Hi Do Begin Move(T.Data^[(J - 1) * R], Tmp^[K * R], R); Inc(J); Inc(K); End;');
  L('  Move(Tmp^[0], T.Data^[(Lo - 1) * R], K * R);');
  L('End;');
  L('Procedure P4Sort(Var T : P4TTable; Spec : String);');
  L('Var Tmp : P4PBytes; Old : String; K : LongInt;');
  L('Begin');
  L('  If T.Count < 2 Then Exit;');
  L('  Old := P4SortSpec;');
  L('  If Spec = '''' Then Spec := P4KeyOf(T);');
  L('  If (Spec = '''') And (T.TypeId > 0) Then');
  L('    For K := 1 To P4Types[T.TypeId].Count Do Spec := Spec + Chr(K);');
  L('  P4SortSpec := Spec;');
  L('  GetMem(Tmp, T.Count * T.RecSize);');
  L('  P4MergeSort(T, Tmp, 1, T.Count);');
  L('  FreeMem(Tmp, T.Count * T.RecSize);');
  L('  P4SortSpec := Old;');
  L('  If T.Hash <> Nil Then Begin FreeMem(T.Hash, T.HashCap * 4); T.Hash := Nil; T.HashCap := 0; End;');
  L('End;');
  L('{ COLLECT wa INTO itab : additionne les champs numeriques de la ligne qui a');
  L('  les memes champs non numeriques, sinon ajoute la ligne }');
  L('Procedure P4Collect(Var T : P4TTable; P : Pointer);');
  L('Var I, F, N : LongInt; K : String; Row : Pointer;');
  L('Begin');
  L('  If T.TypeId = 0 Then Begin P4Append(T, P); Exit; End;');
  L('  K := '''';');
  L('  N := P4Types[T.TypeId].Count;');
  L('  For I := 1 To N Do');
  L('    If Not P4IsNumKind(P4Fields[P4Types[T.TypeId].First + I - 1].Kind) Then K := K + Chr(I);');
  L('  For I := 1 To T.Count Do');
  L('  Begin');
  L('    Row := @T.Data^[(I - 1) * T.RecSize];');
  L('    If P4CmpRows(T, Row, P, K) = 0 Then');
  L('    Begin');
  L('      For F := P4Types[T.TypeId].First To P4Types[T.TypeId].First + N - 1 Do');
  L('        If P4IsNumKind(P4Fields[F].Kind) Then');
  L('          P4SetFieldNum(Row, F, P4FieldNum(Row, F) + P4FieldNum(P, F));');
  L('      Sys.TabIndex := I; Sys.SubRC := 0;');
  L('      Exit;');
  L('    End;');
  L('  End;');
  L('  P4Append(T, P);');
  L('End;');
  L('Procedure P4TabCopy(Var D, S : P4TTable);');
  L('Begin');
  L('  P4TabFree(D);');
  L('  If S.Count > 0 Then');
  L('  Begin');
  L('    P4TabGrow(D, S.Count);');
  L('    Move(S.Data^, D.Data^, S.Count * S.RecSize);');
  L('  End;');
  L('  D.Count := S.Count;');
  L('End;');
  L('Procedure P4MoveCorr(TS : LongInt; S : Pointer; TD : LongInt; D : Pointer);');
  L('Var I, J : LongInt;');
  L('Begin');
  L('  For I := P4Types[TS].First To P4Types[TS].First + P4Types[TS].Count - 1 Do');
  L('  Begin');
  L('    J := P4FindField(TD, P4Fields[I].Name);');
  L('    If J > 0 Then P4SetFieldStr(D, J, P4FieldStr(S, I));');
  L('  End;');
  L('End;');
  L('Const');
  L('  P4AFF_NONE = 0; P4AFF_INT = 1; P4AFF_REAL = 2; P4AFF_NUM = 3; P4AFF_TEXT = 4;');
  L('  P4MaxDbTab = 64; P4MaxDbIdx = 64; P4MaxNodes = 1024; P4MaxNList = 512;');
  L('  NK_LIT = 1; NK_COL = 2; NK_STAR = 3; NK_UN = 4; NK_BIN = 5; NK_FUNC = 6;');
  L('  NK_IN = 7; NK_BETWEEN = 8; NK_ISNULL = 9; NK_CASE = 10;');
  L('  OP_ADD = 1; OP_SUB = 2; OP_MUL = 3; OP_DIV = 4; OP_MOD = 5; OP_CAT = 6;');
End;

Procedure Rt8;
Begin
  L('  OP_EQ = 7; OP_NE = 8; OP_LT = 9; OP_LE = 10; OP_GT = 11; OP_GE = 12;');
  L('  OP_AND = 13; OP_OR = 14; OP_LIKE = 15; OP_NEG = 16; OP_NOT = 17; OP_NLIKE = 18;');
  L('Type');
  L('  P4TCol = Record');
  L('    Name : String[64];');
  L('    Typ : String[40];');
  L('    Aff : Byte;');
  L('    NotNull, PK : Boolean;');
  L('    HasDef : Boolean;');
  L('    Def : String;');
  L('  End;');
  L('  P4PTabDb = ^P4TTabDb;');
  L('  P4TTabDb = Record');
  L('    Name : String[64];');
  L('    Sql : P4PLong;');
  L('    NCol : LongInt;');
  L('    Cols : Array[0..P4MaxCols - 1] Of P4TCol;');
  L('    RowIdCol : LongInt;');
  L('    Rows : P4PPtrs;');
  L('    NRows, Cap : LongInt;');
  L('    NextRowId : Double;');
  L('    NUniq : LongInt;');
  L('    Uniq : Array[1..8] Of String[16];');
  L('    UniqPK : Array[1..8] Of Boolean;');
  L('  End;');
  L('  P4TIdxDb = Record');
  L('    Name, Tab : String[64];');
  L('    Sql : P4PLong;');
  L('    Cols : String[16];');
  L('    Unique, Auto : Boolean;');
  L('    Kind : String[8];');
  L('  End;');
  L('  P4TNode = Record');
  L('    K, Op : Byte;');
  L('    A, B, C : LongInt;');
  L('    L0, LN : LongInt;');
  L('    V : P4TVal;');
  L('    Src, Col : LongInt;');
  L('    Nm, Qual : String[64];');
  L('    Agg, Dist, HasAgg : Boolean;');
  L('  End;');
  L('  P4TSrc = Record');
  L('    T : P4PTabDb;');
  L('    Alias : String[64];');
  L('    Left : Boolean;');
  L('    On_ : LongInt;');
  L('  End;');
  L('Var');
  L('  P4DbTab : Array[1..P4MaxDbTab] Of P4PTabDb;');
  L('  P4DbNTab : LongInt;');
  L('  P4DbIdx : Array[1..P4MaxDbIdx] Of P4TIdxDb;');
  L('  P4DbNIdx : LongInt;');
  L('  P4DbFile : String;');
  L('  P4DbOpen, P4DbDirty : Boolean;');
  L('  P4DbErr : String;');
  L('  P4DbCookie : LongInt;');
  L('  P4Nd : Array[1..P4MaxNodes] Of P4TNode;');
  L('  P4NNd : LongInt;');
  L('  P4NList : Array[1..P4MaxNList] Of LongInt;');
  L('  P4NNList : LongInt;');
  L('  P4Srcs : Array[1..4] Of P4TSrc;');
  L('  P4NSrc : LongInt;');
  L('  P4Cur : Array[1..4] Of P4PVals;');
  L('  P4CurRid : Array[1..4] Of Double;');
  L('  P4GrpRows : P4PLongs;');
  L('  P4GrpN : LongInt;');
  L('  P4TupBuf : P4PLongs;');
  L('  P4TupN, P4TupCap : LongInt;');
  L('  P4InGroup : Boolean;');
  L('  P4SqlFail : Boolean;');
  L('  P4RidNew : Boolean;');
  L('Procedure P4SqlError(S : String);');
  L('Begin');
  L('  If Not P4SqlFail Then P4DbErr := S;');
  L('  P4SqlFail := True;');
  L('End;');
  L('Function P4Affinity(T : String) : Byte;');
  L('Begin');
  L('  T := P4Up(T);');
  L('  If Pos(''INT'', T) > 0 Then P4Affinity := P4AFF_INT');
  L('  Else If (Pos(''CHAR'', T) > 0) Or (Pos(''CLOB'', T) > 0) Or (Pos(''TEXT'', T) > 0) Then P4Affinity := P4AFF_TEXT');
  L('  Else If (Pos(''BLOB'', T) > 0) Or (T = '''') Then P4Affinity := P4AFF_NONE');
  L('  Else If (Pos(''REAL'', T) > 0) Or (Pos(''FLOA'', T) > 0) Or (Pos(''DOUB'', T) > 0) Then P4Affinity := P4AFF_REAL');
  L('  Else P4Affinity := P4AFF_NUM;');
  L('End;');
  L('Procedure P4ApplyAff(Var V : P4TVal; Aff : Byte);');
  L('Var X : Double; IsI : Boolean; S : String;');
  L('Begin');
  L('  Case Aff Of');
  L('    P4AFF_INT, P4AFF_NUM, P4AFF_REAL :');
  L('      If V.T = P4V_TEXT Then');
  L('      Begin');
  L('        If P4LooksNum(V.S^, X, IsI) Then');
  L('        Begin');
  L('          If Aff = P4AFF_REAL Then IsI := False');
  L('          Else If (Not IsI) And (X = Int(X)) And (X < 9.0E15) And (X > -9.0E15) Then IsI := True;');
  L('          P4ValSetNum(V, X, IsI);');
  L('        End;');
  L('      End');
  L('      Else If (V.T = P4V_REAL) And (Aff <> P4AFF_REAL) And (V.N = Int(V.N)) And (V.N < 9.0E15) And (V.N > -9.0E15) Then V.T := P4V_INT');
  L('      Else If (V.T = P4V_INT) And (Aff = P4AFF_REAL) Then V.T := P4V_REAL;');
  L('    P4AFF_TEXT :');
  L('      If (V.T = P4V_INT) Or (V.T = P4V_REAL) Then');
  L('      Begin');
  L('        S := P4ValStr(V);');
  L('        P4ValSetText(V, S);');
  L('      End;');
  L('  End;');
  L('End;');
  L('Function P4DbFind(Name : String) : P4PTabDb;');
  L('Var I : LongInt;');
  L('Begin');
  L('  Name := P4Up(Name);');
  L('  P4DbFind := Nil;');
  L('  For I := 1 To P4DbNTab Do');
  L('    If P4Up(P4DbTab[I]^.Name) = Name Then Begin P4DbFind := P4DbTab[I]; Exit; End;');
  L('End;');
  L('Function P4ColIndex(T : P4PTabDb; Name : String) : LongInt;');
  L('Var I : LongInt;');
  L('Begin');
  L('  Name := P4Up(Name);');
  L('  P4ColIndex := -1;');
  L('  If (Name = ''ROWID'') Or (Name = ''_ROWID_'') Or (Name = ''OID'') Then');
  L('  Begin');
  L('    If T^.RowIdCol >= 0 Then P4ColIndex := T^.RowIdCol Else P4ColIndex := T^.NCol;');
  L('    Exit;');
  L('  End;');
  L('  For I := 0 To T^.NCol - 1 Do');
  L('    If P4Up(T^.Cols[I].Name) = Name Then Begin P4ColIndex := I; Exit; End;');
  L('End;');
  L('Function P4TabNewRow(T : P4PTabDb) : P4PVals;');
  L('Var NP : P4PPtrs; NC, I : LongInt; Row : P4PVals;');
  L('Begin');
  L('  If T^.NRows >= T^.Cap Then');
  L('  Begin');
  L('    NC := T^.Cap * 2;');
  L('    If NC < 32 Then NC := 32;');
  L('    GetMem(NP, NC * SizeOf(Pointer));');
  L('    If T^.Rows <> Nil Then');
  L('    Begin');
  L('      Move(T^.Rows^, NP^, T^.NRows * SizeOf(Pointer));');
  L('      FreeMem(T^.Rows, T^.Cap * SizeOf(Pointer));');
  L('    End;');
  L('    T^.Rows := NP; T^.Cap := NC;');
  L('  End;');
  L('  GetMem(Row, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('  For I := 0 To T^.NCol Do');
  L('  Begin');
  L('    Row^[I].T := P4V_NULL; Row^[I].N := 0; Row^[I].S := Nil; Row^[I].L := Nil;');
  L('  End;');
  L('  T^.Rows^[T^.NRows] := Row;');
  L('  Inc(T^.NRows);');
  L('  P4TabNewRow := Row;');
  L('End;');
  L('Procedure P4TabFreeRow(T : P4PTabDb; Row : P4PVals);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 0 To T^.NCol Do P4ValClear(Row^[I]);');
  L('  FreeMem(Row, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('End;');
  L('Procedure P4TabDelRow(T : P4PTabDb; I : LongInt);');
  L('Begin');
  L('  P4TabFreeRow(T, T^.Rows^[I]);');
  L('  If I < T^.NRows - 1 Then Move(T^.Rows^[I + 1], T^.Rows^[I], (T^.NRows - 1 - I) * SizeOf(Pointer));');
  L('  Dec(T^.NRows);');
  L('End;');
  L('Procedure P4DbFreeTab(T : P4PTabDb);');
  L('Begin');
  L('  While T^.NRows > 0 Do P4TabDelRow(T, T^.NRows - 1);');
  L('  If T^.Rows <> Nil Then FreeMem(T^.Rows, T^.Cap * SizeOf(Pointer));');
  L('  P4FreeLong(T^.Sql);');
  L('  Dispose(T);');
  L('End;');
  L('Procedure P4DbClose;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To P4DbNTab Do P4DbFreeTab(P4DbTab[I]);');
  L('  For I := 1 To P4DbNIdx Do P4FreeLong(P4DbIdx[I].Sql);');
  L('  P4DbNTab := 0; P4DbNIdx := 0;');
  L('  P4DbOpen := False; P4DbDirty := False;');
  L('End;');
  L('Function P4NewNode(K : Byte) : LongInt;');
  L('Begin');
  L('  If P4NNd >= P4MaxNodes Then Begin P4SqlError(''expression trop longue''); P4NewNode := 1; Exit; End;');
  L('  Inc(P4NNd);');
  L('  FillChar(P4Nd[P4NNd], SizeOf(P4TNode), 0);');
  L('  P4Nd[P4NNd].K := K;');
  L('  P4NewNode := P4NNd;');
  L('End;');
  L('Procedure P4ResetNodes;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To P4NNd Do P4ValClear(P4Nd[I].V);');
  L('  P4NNd := 0; P4NNList := 0;');
  L('End;');
  L('Function P4ParseExpr : LongInt; Forward;');
  L('Function P4IsAggName(S : String) : Boolean;');
  L('Begin');
  L('  P4IsAggName := (S = ''COUNT'') Or (S = ''SUM'') Or (S = ''AVG'') Or (S = ''MIN'') Or (S = ''MAX'') Or (S = ''TOTAL'') Or (S = ''GROUP_CONCAT'');');
  L('End;');
  L('Function P4ParsePrimary : LongInt;');
  L('Var N, A, Sv, I : LongInt; S, U : String; X : Double; IsI : Boolean;');
  L('Begin');
  L('  N := 0;');
  L('  Case P4TokK[P4TP] Of');
  L('    P4TK_NUM :');
  L('      Begin');
  L('        N := P4NewNode(NK_LIT);');
  L('        S := P4TokText;');
  L('        If P4LooksNum(S, X, IsI) Then P4ValSetNum(P4Nd[N].V, X, IsI);');
  L('        Inc(P4TP);');
  L('      End;');
  L('    P4TK_STR :');
  L('      Begin');
  L('        N := P4NewNode(NK_LIT);');
  L('        P4ValSetText(P4Nd[N].V, P4TokText);');
  L('        Inc(P4TP);');
  L('      End;');
  L('    P4TK_BLOB :');
  L('      Begin');
  L('        N := P4NewNode(NK_LIT);');
  L('        P4ValSetText(P4Nd[N].V, P4TokText);');
  L('        Inc(P4TP);');
  L('      End;');
  L('    P4TK_SYM :');
  L('      Begin');
  L('        If P4TokAccept(''('') Then');
  L('        Begin');
  L('          N := P4ParseExpr;');
  L('          If Not P4TokAccept('')'') Then P4SqlError(''parenth''#138''se fermante attendue'');');
  L('        End');
  L('        Else If P4TokIs(''*'') Then');
  L('        Begin');
  L('          Inc(P4TP);');
  L('          N := P4NewNode(NK_STAR);');
  L('        End');
  L('        Else If P4TokIs(''-'') Or P4TokIs(''+'') Then');
  L('        Begin');
  L('          U := P4TokU; Inc(P4TP);');
  L('          A := P4ParsePrimary;');
  L('          If U = ''-'' Then');
  L('          Begin');
  L('            N := P4NewNode(NK_UN); P4Nd[N].Op := OP_NEG; P4Nd[N].A := A;');
  L('          End');
  L('          Else N := A;');
  L('        End');
  L('        Else');
  L('        Begin');
  L('          P4SqlError(''syntaxe SQL pr''#138''s de '' + P4TokText);');
  L('          N := P4NewNode(NK_LIT);');
End;

Procedure Rt9;
Begin
  L('        End;');
  L('      End;');
  L('    P4TK_ID :');
  L('      Begin');
  L('        U := P4TokU;');
  L('        If U = ''NULL'' Then Begin Inc(P4TP); N := P4NewNode(NK_LIT); End');
  L('        Else If (U = ''TRUE'') Or (U = ''FALSE'') Then');
  L('        Begin');
  L('          Inc(P4TP); N := P4NewNode(NK_LIT); P4ValSetNum(P4Nd[N].V, Ord(U = ''TRUE''), True);');
  L('        End');
  L('        Else If U = ''NOT'' Then');
  L('        Begin');
  L('          Inc(P4TP);');
  L('          A := P4ParsePrimary;');
  L('          N := P4NewNode(NK_UN); P4Nd[N].Op := OP_NOT; P4Nd[N].A := A;');
  L('        End');
  L('        Else If (U = ''CURRENT_DATE'') Or (U = ''CURRENT_TIME'') Or (U = ''CURRENT_TIMESTAMP'') Then');
  L('        Begin');
  L('          Inc(P4TP); N := P4NewNode(NK_FUNC); P4Nd[N].Nm := U;');
  L('        End');
  L('        Else If U = ''CASE'' Then');
  L('        Begin');
  L('          Inc(P4TP);');
  L('          N := P4NewNode(NK_CASE);');
  L('          If Not P4TokIs(''WHEN'') Then P4Nd[N].A := P4ParseExpr;');
  L('          P4Nd[N].L0 := P4NNList + 1;');
  L('          While P4TokAccept(''WHEN'') Do');
  L('          Begin');
  L('            A := P4ParseExpr;');
  L('            If Not P4TokAccept(''THEN'') Then P4SqlError(''THEN attendu'');');
  L('            Sv := P4ParseExpr;');
  L('            If P4NNList + 2 <= P4MaxNList Then');
  L('            Begin');
  L('              Inc(P4NNList); P4NList[P4NNList] := A;');
  L('              Inc(P4NNList); P4NList[P4NNList] := Sv;');
  L('            End;');
  L('          End;');
  L('          P4Nd[N].LN := P4NNList - P4Nd[N].L0 + 1;');
  L('          If P4TokAccept(''ELSE'') Then P4Nd[N].B := P4ParseExpr;');
  L('          If Not P4TokAccept(''END'') Then P4SqlError(''END attendu'');');
  L('        End');
  L('        Else');
  L('        Begin');
  L('          S := P4TokText; Inc(P4TP);');
  L('          If P4TokIs(''('') Then');
  L('          Begin');
  L('            Inc(P4TP);');
  L('            N := P4NewNode(NK_FUNC);');
  L('            P4Nd[N].Nm := U;');
  L('            P4Nd[N].Agg := P4IsAggName(U);');
  L('            If P4TokAccept(''DISTINCT'') Then P4Nd[N].Dist := True;');
  L('            P4Nd[N].L0 := 0; P4Nd[N].LN := 0;');
  L('            If Not P4TokIs('')'') Then');
  L('            Begin');
  L('              Sv := 0;');
  L('              Repeat');
  L('                A := P4ParseExpr;');
  L('                Inc(Sv);');
  L('                If Sv = 1 Then P4Nd[N].A := A');
  L('                Else If Sv = 2 Then P4Nd[N].B := A');
  L('                Else If Sv = 3 Then P4Nd[N].C := A;');
  L('                If Sv > 3 Then');
  L('                Begin');
  L('                  I := P4NewNode(NK_FUNC); P4Nd[I].Nm := ''COALESCE'';');
  L('                  P4Nd[I].A := P4Nd[N].C; P4Nd[I].B := A; P4Nd[N].C := I;');
  L('                End;');
  L('              Until Not P4TokAccept('','');');
  L('              P4Nd[N].LN := Sv;');
  L('            End;');
  L('            If Not P4TokAccept('')'') Then P4SqlError(''parenth''#138''se fermante attendue apr''#138''s '' + S);');
  L('          End');
  L('          Else');
  L('          Begin');
  L('            N := P4NewNode(NK_COL);');
  L('            P4Nd[N].Nm := S;');
  L('            If P4TokIs(''.'') Then');
  L('            Begin');
  L('              Inc(P4TP);');
  L('              P4Nd[N].Qual := S;');
  L('              If P4TokIs(''*'') Then');
  L('              Begin');
  L('                Inc(P4TP); P4Nd[N].K := NK_STAR;');
  L('              End');
  L('              Else');
  L('              Begin');
  L('                P4Nd[N].Nm := P4TokText; Inc(P4TP);');
  L('              End;');
  L('            End;');
  L('          End;');
  L('        End;');
  L('      End;');
  L('  Else');
  L('    Begin');
  L('      P4SqlError(''fin inattendue de l''''expression SQL'');');
  L('      N := P4NewNode(NK_LIT);');
  L('    End;');
  L('  End;');
  L('  P4ParsePrimary := N;');
  L('End;');
  L('Function P4ParseBin(Prec : LongInt) : LongInt;');
  L('Var L, R, N, Op, P, A, B : LongInt; U : String; Neg : Boolean;');
  L('Begin');
  L('  L := P4ParsePrimary;');
  L('  While Not P4SqlFail Do');
  L('  Begin');
  L('    U := P4TokU;');
  L('    If P4TokK[P4TP] = P4TK_END Then Break;');
  L('    Neg := False;');
  L('    If (U = ''NOT'') And (P4TokK[P4TP + 1] = P4TK_ID) And');
  L('       ((P4Up(P4TokS[P4TP + 1]^) = ''LIKE'') Or (P4Up(P4TokS[P4TP + 1]^) = ''IN'') Or (P4Up(P4TokS[P4TP + 1]^) = ''BETWEEN'')) Then');
  L('    Begin');
  L('      If Prec > 3 Then Break;');
  L('      Neg := True; Inc(P4TP); U := P4TokU;');
  L('    End;');
  L('    Op := 0; P := 0;');
  L('    If U = ''OR'' Then Begin Op := OP_OR; P := 1; End');
  L('    Else If U = ''AND'' Then Begin Op := OP_AND; P := 2; End');
  L('    Else If (U = ''='') Then Begin Op := OP_EQ; P := 3; End');
  L('    Else If (U = ''<>'') Or (U = ''!='') Then Begin Op := OP_NE; P := 3; End');
  L('    Else If U = ''<'' Then Begin Op := OP_LT; P := 3; End');
  L('    Else If U = ''<='' Then Begin Op := OP_LE; P := 3; End');
  L('    Else If U = ''>'' Then Begin Op := OP_GT; P := 3; End');
  L('    Else If U = ''>='' Then Begin Op := OP_GE; P := 3; End');
  L('    Else If U = ''LIKE'' Then Begin Op := OP_LIKE; P := 3; End');
  L('    Else If (U = ''IN'') Or (U = ''BETWEEN'') Or (U = ''IS'') Then P := 3');
  L('    Else If U = ''||'' Then Begin Op := OP_CAT; P := 5; End');
  L('    Else If U = ''+'' Then Begin Op := OP_ADD; P := 4; End');
  L('    Else If U = ''-'' Then Begin Op := OP_SUB; P := 4; End');
  L('    Else If U = ''*'' Then Begin Op := OP_MUL; P := 6; End');
  L('    Else If U = ''/'' Then Begin Op := OP_DIV; P := 6; End');
  L('    Else If U = ''%'' Then Begin Op := OP_MOD; P := 6; End;');
  L('    If (P = 0) Or (P < Prec) Then');
  L('    Begin');
  L('      If Neg Then Dec(P4TP);');
  L('      Break;');
  L('    End;');
  L('    Inc(P4TP);');
  L('    If U = ''IS'' Then');
  L('    Begin');
  L('      N := P4NewNode(NK_ISNULL); P4Nd[N].A := L;');
  L('      If P4TokAccept(''NOT'') Then P4Nd[N].Op := 1;');
  L('      If Not P4TokAccept(''NULL'') Then P4SqlError(''NULL attendu apr''#138''s IS'');');
  L('      L := N;');
  L('    End');
  L('    Else If U = ''IN'' Then');
  L('    Begin');
  L('      N := P4NewNode(NK_IN); P4Nd[N].A := L; P4Nd[N].Op := Ord(Neg);');
  L('      If Not P4TokAccept(''('') Then P4SqlError(''( attendue apr''#138''s IN'');');
  L('      A := P4NNList + 1; B := 0;');
  L('      If Not P4TokIs('')'') Then');
  L('        Repeat');
  L('          R := P4ParseExpr;');
  L('          If P4NNList < P4MaxNList Then Begin Inc(P4NNList); P4NList[P4NNList] := R; Inc(B); End;');
  L('        Until Not P4TokAccept('','');');
  L('      If Not P4TokAccept('')'') Then P4SqlError('') attendue'');');
  L('      P4Nd[N].L0 := A; P4Nd[N].LN := B;');
  L('      L := N;');
  L('    End');
  L('    Else If U = ''BETWEEN'' Then');
  L('    Begin');
  L('      N := P4NewNode(NK_BETWEEN); P4Nd[N].A := L; P4Nd[N].Op := Ord(Neg);');
  L('      P4Nd[N].B := P4ParseBin(4);');
  L('      If Not P4TokAccept(''AND'') Then P4SqlError(''AND attendu (BETWEEN)'');');
  L('      P4Nd[N].C := P4ParseBin(4);');
  L('      L := N;');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      R := P4ParseBin(P + 1);');
  L('      N := P4NewNode(NK_BIN);');
  L('      If Neg And (Op = OP_LIKE) Then Op := OP_NLIKE;');
  L('      P4Nd[N].Op := Op; P4Nd[N].A := L; P4Nd[N].B := R;');
  L('      L := N;');
  L('    End;');
  L('  End;');
  L('  P4ParseBin := L;');
  L('End;');
  L('Function P4ParseExpr : LongInt;');
  L('Begin');
  L('  P4ParseExpr := P4ParseBin(1);');
  L('End;');
  L('Procedure P4Resolve(N : LongInt);');
  L('Var I, C : LongInt;');
  L('Begin');
  L('  If (N <= 0) Or P4SqlFail Then Exit;');
  L('  If P4Nd[N].K = NK_COL Then');
  L('  Begin');
  L('    P4Nd[N].Src := 0;');
  L('    For I := 1 To P4NSrc Do');
  L('      If (P4Nd[N].Qual = '''') Or (P4Up(P4Nd[N].Qual) = P4Up(P4Srcs[I].Alias)) Or (P4Up(P4Nd[N].Qual) = P4Up(P4Srcs[I].T^.Name)) Then');
  L('      Begin');
  L('        C := P4ColIndex(P4Srcs[I].T, P4Nd[N].Nm);');
  L('        If C >= 0 Then');
  L('        Begin');
  L('          P4Nd[N].Src := I; P4Nd[N].Col := C;');
  L('          Break;');
  L('        End;');
  L('      End;');
  L('    If P4Nd[N].Src = 0 Then P4SqlError(''colonne inconnue : '' + P4Nd[N].Nm);');
  L('    Exit;');
  L('  End;');
  L('  P4Resolve(P4Nd[N].A); P4Resolve(P4Nd[N].B); P4Resolve(P4Nd[N].C);');
  L('  If (P4Nd[N].K = NK_IN) Or (P4Nd[N].K = NK_CASE) Then');
  L('    For I := P4Nd[N].L0 To P4Nd[N].L0 + P4Nd[N].LN - 1 Do P4Resolve(P4NList[I]);');
  L('  P4Nd[N].HasAgg := P4Nd[N].Agg;');
  L('  If P4Nd[N].A > 0 Then If P4Nd[P4Nd[N].A].HasAgg Then P4Nd[N].HasAgg := True;');
  L('  If P4Nd[N].B > 0 Then If P4Nd[P4Nd[N].B].HasAgg Then P4Nd[N].HasAgg := True;');
  L('  If P4Nd[N].C > 0 Then If P4Nd[P4Nd[N].C].HasAgg Then P4Nd[N].HasAgg := True;');
  L('  If (P4Nd[N].K = NK_IN) Or (P4Nd[N].K = NK_CASE) Then');
  L('    For I := P4Nd[N].L0 To P4Nd[N].L0 + P4Nd[N].LN - 1 Do');
  L('      If P4Nd[P4NList[I]].HasAgg Then P4Nd[N].HasAgg := True;');
  L('End;');
  L('Function P4ValCmp(Var A, B : P4TVal) : LongInt;');
  L('Var X, Y : Double; IsI : Boolean; SA, SB : String;');
  L('Begin');
  L('  If (A.T = P4V_NULL) Or (B.T = P4V_NULL) Then');
  L('  Begin');
  L('    If A.T = B.T Then P4ValCmp := 0 Else If A.T = P4V_NULL Then P4ValCmp := -1 Else P4ValCmp := 1;');
  L('    Exit;');
  L('  End;');
  L('  If ((A.T = P4V_INT) Or (A.T = P4V_REAL)) And ((B.T = P4V_INT) Or (B.T = P4V_REAL)) Then');
  L('  Begin');
  L('    If A.N < B.N Then P4ValCmp := -1 Else If A.N > B.N Then P4ValCmp := 1 Else P4ValCmp := 0;');
  L('    Exit;');
  L('  End;');
  L('  If (A.T In [P4V_INT, P4V_REAL]) And (B.T = P4V_TEXT) Then');
  L('  Begin');
  L('    If P4LooksNum(B.S^, Y, IsI) Then');
  L('    Begin');
  L('      If A.N < Y Then P4ValCmp := -1 Else If A.N > Y Then P4ValCmp := 1 Else P4ValCmp := 0;');
  L('    End');
  L('    Else P4ValCmp := -1;');
  L('    Exit;');
  L('  End;');
  L('  If (B.T In [P4V_INT, P4V_REAL]) And (A.T = P4V_TEXT) Then');
  L('  Begin');
  L('    If P4LooksNum(A.S^, X, IsI) Then');
  L('    Begin');
  L('      If X < B.N Then P4ValCmp := -1 Else If X > B.N Then P4ValCmp := 1 Else P4ValCmp := 0;');
  L('    End');
  L('    Else P4ValCmp := 1;');
  L('    Exit;');
  L('  End;');
  L('  SA := P4ValStr(A); SB := P4ValStr(B);');
  L('  If SA < SB Then P4ValCmp := -1 Else If SA > SB Then P4ValCmp := 1 Else P4ValCmp := 0;');
  L('End;');
  L('Function P4LikeAt(Var P, S : String; I, J : LongInt) : Boolean;');
  L('Begin');
  L('  While I <= Length(P) Do');
  L('  Begin');
End;

Procedure Rt10;
Begin
  L('    If P[I] = ''%'' Then');
  L('    Begin');
  L('      While (I <= Length(P)) And (P[I] = ''%'') Do Inc(I);');
  L('      If I > Length(P) Then Begin P4LikeAt := True; Exit; End;');
  L('      While J <= Length(S) Do');
  L('      Begin');
  L('        If P4LikeAt(P, S, I, J) Then Begin P4LikeAt := True; Exit; End;');
  L('        Inc(J);');
  L('      End;');
  L('      P4LikeAt := False; Exit;');
  L('    End;');
  L('    If J > Length(S) Then Begin P4LikeAt := False; Exit; End;');
  L('    If (P[I] <> ''_'') And (UpCase(P[I]) <> UpCase(S[J])) Then Begin P4LikeAt := False; Exit; End;');
  L('    Inc(I); Inc(J);');
  L('  End;');
  L('  P4LikeAt := J > Length(S);');
  L('End;');
  L('Function P4Truth(Var V : P4TVal) : Boolean;');
  L('Var X : Double; IsI : Boolean;');
  L('Begin');
  L('  Case V.T Of');
  L('    P4V_INT, P4V_REAL : P4Truth := V.N <> 0;');
  L('    P4V_TEXT : If P4LooksNum(V.S^, X, IsI) Then P4Truth := X <> 0 Else P4Truth := False;');
  L('  Else');
  L('    P4Truth := False;');
  L('  End;');
  L('End;');
  L('Function P4ValNum(Var V : P4TVal) : Double;');
  L('Var X : Double; IsI : Boolean;');
  L('Begin');
  L('  Case V.T Of');
  L('    P4V_INT, P4V_REAL : P4ValNum := V.N;');
  L('    P4V_TEXT : If P4LooksNum(V.S^, X, IsI) Then P4ValNum := X Else P4ValNum := 0;');
  L('  Else');
  L('    P4ValNum := 0;');
  L('  End;');
  L('End;');
  L('Procedure P4Eval(N : LongInt; Var R : P4TVal); Forward;');
  L('Procedure P4EvalAgg(N : LongInt; Var R : P4TVal);');
  L('Var I, J, Cnt : LongInt; V, Best : P4TVal; Sum : Double; AllInt, Have : Boolean; S, Nm : String;');
  L('Begin');
  L('  Nm := P4Nd[N].Nm;');
  L('  V.T := P4V_NULL; V.S := Nil; V.L := Nil; Best.T := P4V_NULL; Best.S := Nil; Best.L := Nil;');
  L('  Cnt := 0; Sum := 0; AllInt := True; Have := False; S := '''';');
  L('  For I := 0 To P4GrpN - 1 Do');
  L('  Begin');
  L('    For J := 1 To P4NSrc Do');
  L('    Begin');
  L('      If P4GrpRows^[I * P4NSrc + J - 1] < 0 Then P4Cur[J] := Nil');
  L('      Else P4Cur[J] := P4Srcs[J].T^.Rows^[P4GrpRows^[I * P4NSrc + J - 1]];');
  L('    End;');
  L('    If (P4Nd[N].A = 0) Or (P4Nd[P4Nd[N].A].K = NK_STAR) Then');
  L('    Begin');
  L('      Inc(Cnt); Continue;');
  L('    End;');
  L('    P4InGroup := False;');
  L('    P4Eval(P4Nd[N].A, V);');
  L('    P4InGroup := True;');
  L('    If V.T = P4V_NULL Then Continue;');
  L('    Inc(Cnt);');
  L('    If V.T <> P4V_INT Then AllInt := False;');
  L('    If (Nm = ''SUM'') Or (Nm = ''AVG'') Or (Nm = ''TOTAL'') Then Sum := Sum + P4ValNum(V)');
  L('    Else If (Nm = ''MIN'') Or (Nm = ''MAX'') Then');
  L('    Begin');
  L('      If Not Have Then Begin P4ValCopy(Best, V); Have := True; End');
  L('      Else If ((Nm = ''MIN'') And (P4ValCmp(V, Best) < 0)) Or ((Nm = ''MAX'') And (P4ValCmp(V, Best) > 0)) Then P4ValCopy(Best, V);');
  L('    End');
  L('    Else If Nm = ''GROUP_CONCAT'' Then');
  L('    Begin');
  L('      If S <> '''' Then S := S + '','';');
  L('      S := S + P4ValStr(V);');
  L('    End;');
  L('  End;');
  L('  P4ValClear(V);');
  L('  P4ValClear(R);');
  L('  If Nm = ''COUNT'' Then P4ValSetNum(R, Cnt, True)');
  L('  Else If Nm = ''SUM'' Then Begin If Cnt > 0 Then P4ValSetNum(R, Sum, AllInt); End');
  L('  Else If Nm = ''TOTAL'' Then P4ValSetNum(R, Sum, False)');
  L('  Else If Nm = ''AVG'' Then Begin If Cnt > 0 Then P4ValSetNum(R, Sum / Cnt, False); End');
  L('  Else If (Nm = ''MIN'') Or (Nm = ''MAX'') Then Begin If Have Then P4ValCopy(R, Best); End');
  L('  Else If Nm = ''GROUP_CONCAT'' Then Begin If Cnt > 0 Then P4ValSetText(R, S); End;');
  L('  P4ValClear(Best);');
  L('End;');
  L('Procedure P4Eval(N : LongInt; Var R : P4TVal);');
  L('Var A, B : P4TVal; C, I : LongInt; X, Y : Double; S, Nm : String; Ok : Boolean;');
  L('    Yy, Mm, Dd : LongInt;');
  L('Begin');
  L('  P4ValClear(R);');
  L('  If N <= 0 Then Exit;');
  L('  A.T := P4V_NULL; A.S := Nil; A.L := Nil; B.T := P4V_NULL; B.S := Nil; B.L := Nil;');
  L('  Case P4Nd[N].K Of');
  L('    NK_LIT : P4ValCopy(R, P4Nd[N].V);');
  L('    NK_COL :');
  L('      If P4Cur[P4Nd[N].Src] <> Nil Then');
  L('        P4ValCopy(R, P4Cur[P4Nd[N].Src]^[P4Nd[N].Col]);');
  L('    NK_STAR : P4ValSetNum(R, 1, True);');
  L('    NK_UN :');
  L('      Begin');
  L('        P4Eval(P4Nd[N].A, A);');
  L('        If P4Nd[N].Op = OP_NOT Then');
  L('        Begin');
  L('          If A.T <> P4V_NULL Then P4ValSetNum(R, Ord(Not P4Truth(A)), True);');
  L('        End');
  L('        Else If A.T = P4V_INT Then P4ValSetNum(R, -A.N, True)');
  L('        Else If A.T <> P4V_NULL Then P4ValSetNum(R, -P4ValNum(A), False);');
  L('      End;');
  L('    NK_BIN :');
  L('      Begin');
  L('        P4Eval(P4Nd[N].A, A);');
  L('        If P4Nd[N].Op = OP_AND Then');
  L('        Begin');
  L('          If (A.T <> P4V_NULL) And Not P4Truth(A) Then Begin P4ValSetNum(R, 0, True); P4ValClear(A); Exit; End;');
  L('          P4Eval(P4Nd[N].B, B);');
  L('          If (B.T <> P4V_NULL) And Not P4Truth(B) Then P4ValSetNum(R, 0, True)');
  L('          Else If (A.T <> P4V_NULL) And (B.T <> P4V_NULL) Then P4ValSetNum(R, 1, True);');
  L('        End');
  L('        Else If P4Nd[N].Op = OP_OR Then');
  L('        Begin');
  L('          If (A.T <> P4V_NULL) And P4Truth(A) Then Begin P4ValSetNum(R, 1, True); P4ValClear(A); Exit; End;');
  L('          P4Eval(P4Nd[N].B, B);');
  L('          If (B.T <> P4V_NULL) And P4Truth(B) Then P4ValSetNum(R, 1, True)');
  L('          Else If (A.T <> P4V_NULL) And (B.T <> P4V_NULL) Then P4ValSetNum(R, 0, True);');
  L('        End');
  L('        Else');
  L('        Begin');
  L('          P4Eval(P4Nd[N].B, B);');
  L('          If P4Nd[N].Op = OP_CAT Then');
  L('          Begin');
  L('            If (A.T <> P4V_NULL) And (B.T <> P4V_NULL) Then P4ValSetText(R, P4ValStr(A) + P4ValStr(B));');
  L('          End');
  L('          Else If (A.T = P4V_NULL) Or (B.T = P4V_NULL) Then');
  L('          Begin');
  L('          End');
  L('          Else');
  L('            Case P4Nd[N].Op Of');
  L('              OP_ADD, OP_SUB, OP_MUL, OP_DIV, OP_MOD :');
  L('                Begin');
  L('                  X := P4ValNum(A); Y := P4ValNum(B);');
  L('                  Ok := ((A.T = P4V_INT) Or ((A.T = P4V_TEXT) And (Int(X) = X))) And');
  L('                        ((B.T = P4V_INT) Or ((B.T = P4V_TEXT) And (Int(Y) = Y)));');
  L('                  Case P4Nd[N].Op Of');
  L('                    OP_ADD : P4ValSetNum(R, X + Y, Ok);');
  L('                    OP_SUB : P4ValSetNum(R, X - Y, Ok);');
  L('                    OP_MUL : P4ValSetNum(R, X * Y, Ok);');
  L('                    OP_DIV :');
  L('                      If Y <> 0 Then');
  L('                      Begin');
  L('                        If Ok Then P4ValSetNum(R, Int(X / Y), True) Else P4ValSetNum(R, X / Y, False);');
  L('                      End;');
  L('                    OP_MOD :');
  L('                      If Trunc(Y) <> 0 Then P4ValSetNum(R, Trunc(X) Mod Trunc(Y), True);');
  L('                  End;');
  L('                End;');
  L('              OP_LIKE, OP_NLIKE :');
  L('                Begin');
  L('                  S := P4ValStr(B); Nm := P4ValStr(A);');
  L('                  Ok := P4LikeAt(S, Nm, 1, 1);');
  L('                  If P4Nd[N].Op = OP_NLIKE Then Ok := Not Ok;');
  L('                  P4ValSetNum(R, Ord(Ok), True);');
  L('                End;');
  L('            Else');
  L('              Begin');
  L('                C := P4ValCmp(A, B);');
  L('                Case P4Nd[N].Op Of');
  L('                  OP_EQ : Ok := C = 0;');
  L('                  OP_NE : Ok := C <> 0;');
  L('                  OP_LT : Ok := C < 0;');
  L('                  OP_LE : Ok := C <= 0;');
  L('                  OP_GT : Ok := C > 0;');
  L('                Else');
  L('                  Ok := C >= 0;');
  L('                End;');
  L('                P4ValSetNum(R, Ord(Ok), True);');
  L('              End;');
  L('            End;');
  L('        End;');
  L('      End;');
  L('    NK_ISNULL :');
  L('      Begin');
  L('        P4Eval(P4Nd[N].A, A);');
  L('        If P4Nd[N].Op = 0 Then P4ValSetNum(R, Ord(A.T = P4V_NULL), True)');
  L('        Else P4ValSetNum(R, Ord(A.T <> P4V_NULL), True);');
  L('      End;');
  L('    NK_IN :');
  L('      Begin');
  L('        P4Eval(P4Nd[N].A, A);');
  L('        If A.T <> P4V_NULL Then');
  L('        Begin');
  L('          Ok := False;');
  L('          For I := P4Nd[N].L0 To P4Nd[N].L0 + P4Nd[N].LN - 1 Do');
  L('          Begin');
  L('            P4Eval(P4NList[I], B);');
  L('            If (B.T <> P4V_NULL) And (P4ValCmp(A, B) = 0) Then Begin Ok := True; Break; End;');
  L('          End;');
  L('          If P4Nd[N].Op = 1 Then Ok := Not Ok;');
  L('          P4ValSetNum(R, Ord(Ok), True);');
  L('        End;');
  L('      End;');
  L('    NK_BETWEEN :');
  L('      Begin');
  L('        P4Eval(P4Nd[N].A, A);');
  L('        P4Eval(P4Nd[N].B, B);');
  L('        If (A.T <> P4V_NULL) And (B.T <> P4V_NULL) Then');
  L('        Begin');
  L('          Ok := P4ValCmp(A, B) >= 0;');
  L('          P4Eval(P4Nd[N].C, B);');
  L('          If B.T <> P4V_NULL Then');
  L('          Begin');
  L('            Ok := Ok And (P4ValCmp(A, B) <= 0);');
  L('            If P4Nd[N].Op = 1 Then Ok := Not Ok;');
  L('            P4ValSetNum(R, Ord(Ok), True);');
  L('          End;');
  L('        End;');
  L('      End;');
  L('    NK_CASE :');
  L('      Begin');
  L('        If P4Nd[N].A > 0 Then P4Eval(P4Nd[N].A, A);');
  L('        I := P4Nd[N].L0;');
  L('        Ok := False;');
  L('        While (I < P4Nd[N].L0 + P4Nd[N].LN) And Not Ok Do');
  L('        Begin');
  L('          P4Eval(P4NList[I], B);');
  L('          If P4Nd[N].A > 0 Then Ok := (A.T <> P4V_NULL) And (B.T <> P4V_NULL) And (P4ValCmp(A, B) = 0)');
  L('          Else Ok := P4Truth(B);');
  L('          If Ok Then P4Eval(P4NList[I + 1], R);');
  L('          I := I + 2;');
  L('        End;');
  L('        If Not Ok And (P4Nd[N].B > 0) Then P4Eval(P4Nd[N].B, R);');
  L('      End;');
  L('    NK_FUNC :');
  L('      Begin');
  L('        Nm := P4Nd[N].Nm;');
  L('        If P4Nd[N].Agg Then');
  L('        Begin');
  L('          If P4InGroup Then P4EvalAgg(N, R)');
  L('          Else If P4Nd[N].A > 0 Then P4Eval(P4Nd[N].A, R);');
  L('        End');
  L('        Else If (Nm = ''UPPER'') Or (Nm = ''UCASE'') Or (Nm = ''LOWER'') Or (Nm = ''LCASE'') Or (Nm = ''TRIM'') Or');
  L('                (Nm = ''LTRIM'') Or (Nm = ''RTRIM'') Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then');
  L('          Begin');
  L('            S := P4ValStr(A);');
  L('            If (Nm = ''UPPER'') Or (Nm = ''UCASE'') Then');
  L('            Begin');
  L('              For I := 1 To Length(S) Do S[I] := UpCase(S[I]);');
  L('            End');
  L('            Else If (Nm = ''LOWER'') Or (Nm = ''LCASE'') Then');
  L('            Begin');
End;

Procedure Rt11;
Begin
  L('              For I := 1 To Length(S) Do If S[I] In [''A''..''Z''] Then S[I] := Chr(Ord(S[I]) + 32);');
  L('            End');
  L('            Else If Nm = ''TRIM'' Then S := P4Trim(S)');
  L('            Else If Nm = ''LTRIM'' Then Begin While (S <> '''') And (S[1] = '' '') Do Delete(S, 1, 1); End');
  L('            Else While (S <> '''') And (S[Length(S)] = '' '') Do Delete(S, Length(S), 1);');
  L('            P4ValSetText(R, S);');
  L('          End;');
  L('        End');
  L('        Else If (Nm = ''LENGTH'') Or (Nm = ''LEN'') Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then P4ValSetNum(R, Length(P4ValStr(A)), True);');
  L('        End');
  L('        Else If (Nm = ''SUBSTR'') Or (Nm = ''SUBSTRING'') Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then');
  L('          Begin');
  L('            S := P4ValStr(A);');
  L('            P4Eval(P4Nd[N].B, B); X := P4ValNum(B);');
  L('            If P4Nd[N].C > 0 Then Begin P4Eval(P4Nd[N].C, B); Y := P4ValNum(B); End Else Y := 255;');
  L('            If X < 1 Then X := 1;');
  L('            P4ValSetText(R, Copy(S, Trunc(X), Trunc(Y)));');
  L('          End;');
  L('        End');
  L('        Else If Nm = ''ABS'' Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then P4ValSetNum(R, Abs(P4ValNum(A)), A.T = P4V_INT);');
  L('        End');
  L('        Else If Nm = ''ROUND'' Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then');
  L('          Begin');
  L('            I := 0;');
  L('            If P4Nd[N].B > 0 Then Begin P4Eval(P4Nd[N].B, B); I := Trunc(P4ValNum(B)); End;');
  L('            P4ValSetNum(R, P4Round(P4ValNum(A), I), False);');
  L('          End;');
  L('        End');
  L('        Else If (Nm = ''COALESCE'') Or (Nm = ''IFNULL'') Or (Nm = ''NVL'') Or (Nm = ''ISNULL'') Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, R);');
  L('          If (R.T = P4V_NULL) And (P4Nd[N].B > 0) Then P4Eval(P4Nd[N].B, R);');
  L('          If (R.T = P4V_NULL) And (P4Nd[N].C > 0) Then P4Eval(P4Nd[N].C, R);');
  L('        End');
  L('        Else If (Nm = ''CURRENT_DATE'') Or ((Nm = ''DATE'') And (P4Nd[N].A > 0)) Then');
  L('        Begin');
  L('          If Nm = ''DATE'' Then');
  L('          Begin');
  L('            P4Eval(P4Nd[N].A, A);');
  L('            S := P4Up(P4ValStr(A));');
  L('            If S = ''NOW'' Then P4ValSetText(R, P4DateStr(Sys.Date))');
  L('            Else If A.T <> P4V_NULL Then P4ValSetText(R, Copy(P4ValStr(A), 1, 10));');
  L('          End');
  L('          Else P4ValSetText(R, P4DateStr(Sys.Date));');
  L('        End');
  L('        Else If Nm = ''CURRENT_TIME'' Then P4ValSetText(R, P4TimeStr(Sys.Time))');
  L('        Else If Nm = ''CURRENT_TIMESTAMP'' Then P4ValSetText(R, P4DateStr(Sys.Date) + '' '' + P4TimeStr(Sys.Time))');
  L('        Else If (Nm = ''YEAR'') Or (Nm = ''MONTH'') Or (Nm = ''DAY'') Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          If A.T <> P4V_NULL Then');
  L('          Begin');
  L('            P4DecodeDate(P4StrToDate(Copy(P4ValStr(A), 1, 10)), Yy, Mm, Dd);');
  L('            If Nm = ''YEAR'' Then P4ValSetNum(R, Yy, True)');
  L('            Else If Nm = ''MONTH'' Then P4ValSetNum(R, Mm, True)');
  L('            Else P4ValSetNum(R, Dd, True);');
  L('          End;');
  L('        End');
  L('        Else If Nm = ''TYPEOF'' Then');
  L('        Begin');
  L('          P4Eval(P4Nd[N].A, A);');
  L('          Case A.T Of');
  L('            P4V_NULL : P4ValSetText(R, ''null'');');
  L('            P4V_INT : P4ValSetText(R, ''integer'');');
  L('            P4V_REAL : P4ValSetText(R, ''real'');');
  L('          Else');
  L('            P4ValSetText(R, ''text'');');
  L('          End;');
  L('        End');
  L('        Else P4SqlError(''fonction SQL inconnue : '' + Nm);');
  L('      End;');
  L('  End;');
  L('  P4ValClear(A); P4ValClear(B);');
  L('End;');
  L('Var');
  L('  P4SortMode : LongInt;           { 1 = groupes de tuples, 2 = lignes de resultat }');
  L('  P4SortKeys : P4PPtrs;           { mode 1 : valeurs des cles de groupe par tuple }');
  L('  P4SortNK : LongInt;');
  L('  P4SortDesc : Array[1..16] Of Boolean;');
  L('  P4SortOfs : LongInt;            { mode 2 : premiere colonne cachee }');
  L('  P4SortRes : P4PPtrs;');
  L('  P4SortTab : P4PTabDb;           { modes 3 (index) et 4 (rowid) }');
  L('  P4SortCols : String[16];');
  L('Function P4IdxValCmp(Var A, B : P4TVal) : LongInt; Forward;');
  L('Function P4SortCmp(A, B : LongInt) : LongInt;');
  L('Var I, C : LongInt; RA, RB : P4PVals;');
  L('Begin');
  L('  C := 0;');
  L('  If P4SortMode >= 3 Then');
  L('  Begin');
  L('    RA := P4SortTab^.Rows^[A]; RB := P4SortTab^.Rows^[B];');
  L('    If P4SortMode = 3 Then');
  L('      For I := 1 To Length(P4SortCols) Do');
  L('      Begin');
  L('        C := P4IdxValCmp(RA^[Ord(P4SortCols[I]) - 1], RB^[Ord(P4SortCols[I]) - 1]);');
  L('        If C <> 0 Then Break;');
  L('      End;');
  L('    If C = 0 Then');
  L('    Begin');
  L('      If RA^[P4SortTab^.NCol].N < RB^[P4SortTab^.NCol].N Then C := -1');
  L('      Else If RA^[P4SortTab^.NCol].N > RB^[P4SortTab^.NCol].N Then C := 1;');
  L('    End;');
  L('  End');
  L('  Else If P4SortMode = 1 Then');
  L('  Begin');
  L('    RA := P4SortKeys^[A]; RB := P4SortKeys^[B];');
  L('    For I := 0 To P4SortNK - 1 Do');
  L('    Begin');
  L('      C := P4ValCmp(RA^[I], RB^[I]);');
  L('      If C <> 0 Then Break;');
  L('    End;');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    RA := P4SortRes^[A]; RB := P4SortRes^[B];');
  L('    For I := 0 To P4SortNK - 1 Do');
  L('    Begin');
  L('      C := P4ValCmp(RA^[P4SortOfs + I], RB^[P4SortOfs + I]);');
  L('      If P4SortDesc[I + 1] Then C := -C;');
  L('      If C <> 0 Then Break;');
  L('    End;');
  L('  End;');
  L('  P4SortCmp := C;');
  L('End;');
  L('Procedure P4SortIdx(Idx : P4PLongs; N : LongInt);');
  L('Var Tmp : P4PLongs; W, Lo, Mi, Hi, I, J, K : LongInt;');
  L('Begin');
  L('  If N < 2 Then Exit;');
  L('  GetMem(Tmp, N * 4);');
  L('  W := 1;');
  L('  While W < N Do');
  L('  Begin');
  L('    Lo := 0;');
  L('    While Lo < N Do');
  L('    Begin');
  L('      Mi := Lo + W; If Mi > N Then Mi := N;');
  L('      Hi := Lo + 2 * W; If Hi > N Then Hi := N;');
  L('      I := Lo; J := Mi; K := Lo;');
  L('      While (I < Mi) And (J < Hi) Do');
  L('      Begin');
  L('        If P4SortCmp(Idx^[J], Idx^[I]) < 0 Then Begin Tmp^[K] := Idx^[J]; Inc(J); End');
  L('        Else Begin Tmp^[K] := Idx^[I]; Inc(I); End;');
  L('        Inc(K);');
  L('      End;');
  L('      While I < Mi Do Begin Tmp^[K] := Idx^[I]; Inc(I); Inc(K); End;');
  L('      While J < Hi Do Begin Tmp^[K] := Idx^[J]; Inc(J); Inc(K); End;');
  L('      Lo := Hi;');
  L('    End;');
  L('    Move(Tmp^, Idx^, N * 4);');
  L('    W := W * 2;');
  L('  End;');
  L('  FreeMem(Tmp, N * 4);');
  L('End;');
  L('Const P4MaxItems = 128;');
  L('Type');
  L('  P4TItem = Record');
  L('    N, Src : LongInt;');
  L('    Star : Boolean;');
  L('    Name : String[64];');
  L('  End;');
  L('Var');
  L('  P4Items : Array[1..P4MaxItems] Of P4TItem;');
  L('  P4NItems : LongInt;');
  L('  P4SelWhere, P4SelHaving, P4SelLimit, P4SelOffset : LongInt;');
  L('  P4SelGrp, P4SelOrd : Array[1..16] Of LongInt;');
  L('  P4SelNGrp, P4SelNOrd : LongInt;');
  L('  P4SelDesc : Array[1..16] Of Boolean;');
  L('  P4SelDistinct, P4SelAgg : Boolean;');
  L('  P4CurIdx : Array[1..4] Of LongInt;');
  L('Procedure P4TupAdd;');
  L('Var NC, I : LongInt; NP : P4PLongs;');
  L('Begin');
  L('  If P4TupN + P4NSrc + 1 > P4TupCap Then');
  L('  Begin');
  L('    NC := P4TupCap * 2; If NC < 256 Then NC := 256;');
  L('    While NC < P4TupN + P4NSrc + 1 Do NC := NC * 2;');
  L('    GetMem(NP, NC * 4);');
  L('    If P4TupBuf <> Nil Then');
  L('    Begin');
  L('      Move(P4TupBuf^, NP^, P4TupN * 4);');
  L('      FreeMem(P4TupBuf, P4TupCap * 4);');
  L('    End;');
  L('    P4TupBuf := NP; P4TupCap := NC;');
  L('  End;');
  L('  For I := 1 To P4NSrc Do');
  L('  Begin');
  L('    P4TupBuf^[P4TupN] := P4CurIdx[I];');
  L('    Inc(P4TupN);');
  L('  End;');
  L('End;');
  L('Procedure P4TupFree;');
  L('Begin');
  L('  If P4TupBuf <> Nil Then FreeMem(P4TupBuf, P4TupCap * 4);');
  L('  P4TupBuf := Nil; P4TupN := 0; P4TupCap := 0;');
  L('End;');
  L('Procedure P4SetTuple(Buf : P4PLongs; T : LongInt);');
  L('Var J, K : LongInt;');
  L('Begin');
  L('  For J := 1 To P4NSrc Do');
  L('  Begin');
  L('    K := Buf^[T * P4NSrc + J - 1];');
  L('    P4CurIdx[J] := K;');
  L('    If K < 0 Then P4Cur[J] := Nil Else P4Cur[J] := P4Srcs[J].T^.Rows^[K];');
  L('  End;');
  L('End;');
  L('Function P4CondTrue(N : LongInt) : Boolean;');
  L('Var V : P4TVal;');
  L('Begin');
  L('  If N <= 0 Then Begin P4CondTrue := True; Exit; End;');
  L('  V.T := P4V_NULL; V.S := Nil; V.L := Nil;');
  L('  P4Eval(N, V);');
  L('  P4CondTrue := (V.T <> P4V_NULL) And P4Truth(V);');
  L('  P4ValClear(V);');
  L('End;');
  L('Procedure P4JoinLevel(L : LongInt);');
  L('Var I : LongInt; Any : Boolean; T : P4PTabDb;');
  L('Begin');
  L('  If L > P4NSrc Then');
  L('  Begin');
  L('    If P4CondTrue(P4SelWhere) Then P4TupAdd;');
  L('    Exit;');
  L('  End;');
  L('  T := P4Srcs[L].T;');
  L('  Any := False;');
  L('  For I := 0 To T^.NRows - 1 Do');
  L('  Begin');
  L('    P4CurIdx[L] := I; P4Cur[L] := T^.Rows^[I];');
  L('    If P4CondTrue(P4Srcs[L].On_) Then');
  L('    Begin');
  L('      Any := True;');
  L('      P4JoinLevel(L + 1);');
  L('    End;');
  L('  End;');
  L('  If P4Srcs[L].Left And Not Any Then');
  L('  Begin');
  L('    P4CurIdx[L] := -1; P4Cur[L] := Nil;');
  L('    P4JoinLevel(L + 1);');
  L('  End;');
End;

Procedure Rt12;
Begin
  L('End;');
  L('Function P4ExprName(N : LongInt; A, B : LongInt) : String;');
  L('Begin');
  L('  If (P4Nd[N].K = NK_COL) Then P4ExprName := P4Nd[N].Nm');
  L('  Else P4ExprName := P4Trim(P4TokSpan(A, B));');
  L('End;');
  L('Procedure P4ExecSelect(Var R : P4TResult);');
  L('Var I, J, K, A, N, NVis, NHid, G0, G1, Lim, Ofs : LongInt;');
  L('    Name, U : String; T : P4PTabDb;');
  L('    Keys : P4PPtrs; Idx : P4PLongs; Sorted : P4PLongs;');
  L('    R2 : P4TResult; Row, Row2 : P4PVals; V : P4TVal; Dup : Boolean;');
  L('Begin');
  L('  P4ResInit(R);');
  L('  P4NItems := 0; P4NSrc := 0; P4SelWhere := 0; P4SelHaving := 0; P4SelLimit := 0; P4SelOffset := 0;');
  L('  P4SelNGrp := 0; P4SelNOrd := 0; P4SelDistinct := False; P4SelAgg := False;');
  L('  If P4TokAccept(''DISTINCT'') Then P4SelDistinct := True Else If P4TokAccept(''ALL'') Then ;');
  L('  Repeat');
  L('    If P4NItems >= P4MaxItems Then Begin P4SqlError(''trop de colonnes''); Exit; End;');
  L('    Inc(P4NItems);');
  L('    A := P4TP;');
  L('    N := P4ParseExpr;');
  L('    P4Items[P4NItems].N := N; P4Items[P4NItems].Star := P4Nd[N].K = NK_STAR;');
  L('    P4Items[P4NItems].Src := 0;');
  L('    If P4TokAccept(''AS'') Then');
  L('    Begin');
  L('      P4Items[P4NItems].Name := P4TokText; Inc(P4TP);');
  L('    End');
  L('    Else If (P4TokK[P4TP] = P4TK_ID) And Not (P4TokIs(''FROM'') Or P4TokIs(''WHERE'') Or P4TokIs(''GROUP'') Or');
  L('            P4TokIs(''ORDER'') Or P4TokIs(''LIMIT'') Or P4TokIs(''HAVING'') Or P4TokIs(''UNION'')) Then');
  L('    Begin');
  L('      P4Items[P4NItems].Name := P4TokText; Inc(P4TP);');
  L('    End');
  L('    Else P4Items[P4NItems].Name := P4ExprName(N, A, P4TP);');
  L('  Until Not P4TokAccept('','') Or P4SqlFail;');
  L('  If P4TokAccept(''FROM'') Then');
  L('  Begin');
  L('    Repeat');
  L('      If P4NSrc >= 4 Then Begin P4SqlError(''au plus 4 tables par SELECT''); Exit; End;');
  L('      Inc(P4NSrc);');
  L('      P4Srcs[P4NSrc].Left := False; P4Srcs[P4NSrc].On_ := 0;');
  L('      If P4NSrc > 1 Then');
  L('      Begin');
  L('        If P4TokAccept(''LEFT'') Then Begin P4TokAccept(''OUTER''); P4Srcs[P4NSrc].Left := True; End');
  L('        Else P4TokAccept(''INNER'');');
  L('        P4TokAccept(''JOIN'');');
  L('      End;');
  L('      Name := P4TokText; Inc(P4TP);');
  L('      T := P4DbFind(Name);');
  L('      If T = Nil Then Begin P4SqlError(''table inconnue : '' + Name); Exit; End;');
  L('      P4Srcs[P4NSrc].T := T; P4Srcs[P4NSrc].Alias := T^.Name;');
  L('      If P4TokAccept(''AS'') Then Begin P4Srcs[P4NSrc].Alias := P4TokText; Inc(P4TP); End');
  L('      Else If (P4TokK[P4TP] = P4TK_ID) And Not (P4TokIs(''WHERE'') Or P4TokIs(''GROUP'') Or P4TokIs(''ORDER'') Or');
  L('              P4TokIs(''LIMIT'') Or P4TokIs(''JOIN'') Or P4TokIs(''LEFT'') Or P4TokIs(''INNER'') Or P4TokIs(''ON'') Or');
  L('              P4TokIs(''HAVING'') Or P4TokIs(''CROSS'')) Then');
  L('      Begin');
  L('        P4Srcs[P4NSrc].Alias := P4TokText; Inc(P4TP);');
  L('      End;');
  L('      If P4TokAccept(''ON'') Then P4Srcs[P4NSrc].On_ := P4ParseExpr;');
  L('      If P4TokAccept(''CROSS'') Then ;');
  L('    Until P4SqlFail Or Not (P4TokAccept('','') Or P4TokIs(''JOIN'') Or P4TokIs(''LEFT'') Or P4TokIs(''INNER''));');
  L('  End;');
  L('  If P4TokAccept(''WHERE'') Then P4SelWhere := P4ParseExpr;');
  L('  If P4TokAccept(''GROUP'') Then');
  L('  Begin');
  L('    P4TokAccept(''BY'');');
  L('    Repeat');
  L('      If P4SelNGrp < 16 Then Begin Inc(P4SelNGrp); P4SelGrp[P4SelNGrp] := P4ParseExpr; End;');
  L('    Until Not P4TokAccept('','');');
  L('  End;');
  L('  If P4TokAccept(''HAVING'') Then P4SelHaving := P4ParseExpr;');
  L('  If P4TokAccept(''ORDER'') Then');
  L('  Begin');
  L('    P4TokAccept(''BY'');');
  L('    Repeat');
  L('      If P4SelNOrd < 16 Then');
  L('      Begin');
  L('        Inc(P4SelNOrd);');
  L('        P4SelOrd[P4SelNOrd] := P4ParseExpr;');
  L('        P4SelDesc[P4SelNOrd] := False;');
  L('        If P4TokAccept(''DESC'') Then P4SelDesc[P4SelNOrd] := True Else P4TokAccept(''ASC'');');
  L('        If P4TokAccept(''COLLATE'') Then Inc(P4TP);');
  L('      End;');
  L('    Until Not P4TokAccept('','');');
  L('  End;');
  L('  If P4TokAccept(''LIMIT'') Then');
  L('  Begin');
  L('    P4SelLimit := P4ParseExpr;');
  L('    If P4TokAccept(''OFFSET'') Then P4SelOffset := P4ParseExpr');
  L('    Else If P4TokAccept('','') Then');
  L('    Begin');
  L('      P4SelOffset := P4SelLimit; P4SelLimit := P4ParseExpr;');
  L('    End;');
  L('  End;');
  L('  If P4SqlFail Then Exit;');
  L('  I := 1;');
  L('  While I <= P4NItems Do');
  L('  Begin');
  L('    If P4Items[I].Star Then');
  L('    Begin');
  L('      N := P4Items[I].N;');
  L('      Name := P4Nd[N].Qual;');
  L('      K := 0;');
  L('      For J := 1 To P4NSrc Do');
  L('        If (Name = '''') Or (P4Up(Name) = P4Up(P4Srcs[J].Alias)) Then K := K + P4Srcs[J].T^.NCol;');
  L('      If K = 0 Then Begin P4SqlError(''* sans table''); Exit; End;');
  L('      If P4NItems + K - 1 > P4MaxItems Then Begin P4SqlError(''trop de colonnes''); Exit; End;');
  L('      For J := P4NItems DownTo I + 1 Do P4Items[J + K - 1] := P4Items[J];');
  L('      P4NItems := P4NItems + K - 1;');
  L('      K := I;');
  L('      For J := 1 To P4NSrc Do');
  L('        If (Name = '''') Or (P4Up(Name) = P4Up(P4Srcs[J].Alias)) Then');
  L('          For A := 0 To P4Srcs[J].T^.NCol - 1 Do');
  L('          Begin');
  L('            N := P4NewNode(NK_COL);');
  L('            P4Nd[N].Nm := P4Srcs[J].T^.Cols[A].Name; P4Nd[N].Src := J; P4Nd[N].Col := A;');
  L('            P4Items[K].N := N; P4Items[K].Star := False; P4Items[K].Name := P4Nd[N].Nm;');
  L('            Inc(K);');
  L('          End;');
  L('      I := K;');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      P4Resolve(P4Items[I].N);');
  L('      If P4Nd[P4Items[I].N].HasAgg Then P4SelAgg := True;');
  L('      Inc(I);');
  L('    End;');
  L('  End;');
  L('  For J := 1 To P4NSrc Do P4Resolve(P4Srcs[J].On_);');
  L('  P4Resolve(P4SelWhere); P4Resolve(P4SelHaving);');
  L('  For J := 1 To P4SelNGrp Do P4Resolve(P4SelGrp[J]);');
  L('  For J := 1 To P4SelNOrd Do');
  L('  Begin');
  L('    N := P4SelOrd[J];');
  L('    If (P4Nd[N].K = NK_LIT) And (P4Nd[N].V.T = P4V_INT) And (P4Nd[N].V.N >= 1) And (P4Nd[N].V.N <= P4NItems) Then');
  L('      P4SelOrd[J] := P4Items[Trunc(P4Nd[N].V.N)].N');
  L('    Else If (P4Nd[N].K = NK_COL) And (P4Nd[N].Qual = '''') Then');
  L('    Begin');
  L('      K := 0;');
  L('      For I := 1 To P4NItems Do');
  L('        If (P4Up(P4Items[I].Name) = P4Up(P4Nd[N].Nm)) And (P4Nd[P4Items[I].N].K <> NK_COL) Then K := I;');
  L('      If K > 0 Then P4SelOrd[J] := P4Items[K].N Else P4Resolve(N);');
  L('    End');
  L('    Else P4Resolve(N);');
  L('    If P4Nd[P4SelOrd[J]].HasAgg Then P4SelAgg := True;');
  L('  End;');
  L('  If P4SelHaving > 0 Then P4SelAgg := True;');
  L('  If P4SelNGrp > 0 Then P4SelAgg := True;');
  L('  If P4SqlFail Then Exit;');
  L('  P4TupFree;');
  L('  If P4NSrc = 0 Then');
  L('  Begin');
  L('    P4TupN := 0;');
  L('  End');
  L('  Else P4JoinLevel(1);');
  L('  NVis := P4NItems; NHid := P4SelNOrd;');
  L('  P4ResInit(R2); R2.NCol := NVis + NHid;');
  L('  V.T := P4V_NULL; V.S := Nil; V.L := Nil;');
  L('  If P4SelAgg Then');
  L('  Begin');
  L('    If P4NSrc > 0 Then N := P4TupN Div P4NSrc Else N := 0;');
  L('    GetMem(Idx, (N + 1) * 4);');
  L('    For I := 0 To N - 1 Do Idx^[I] := I;');
  L('    Keys := Nil;');
  L('    If (P4SelNGrp > 0) And (N > 0) Then');
  L('    Begin');
  L('      GetMem(Keys, N * SizeOf(Pointer));');
  L('      For I := 0 To N - 1 Do');
  L('      Begin');
  L('        GetMem(Row, P4SelNGrp * SizeOf(P4TVal));');
  L('        P4SetTuple(P4TupBuf, I);');
  L('        P4InGroup := False;');
  L('        For J := 0 To P4SelNGrp - 1 Do');
  L('        Begin');
  L('          Row^[J].T := P4V_NULL; Row^[J].S := Nil; Row^[J].L := Nil;');
  L('          P4Eval(P4SelGrp[J + 1], Row^[J]);');
  L('        End;');
  L('        Keys^[I] := Row;');
  L('      End;');
  L('      P4SortMode := 1; P4SortKeys := Keys; P4SortNK := P4SelNGrp;');
  L('      P4SortIdx(Idx, N);');
  L('    End;');
  L('    GetMem(Sorted, (N * P4NSrc + 1) * 4);');
  L('    For I := 0 To N - 1 Do');
  L('      For J := 0 To P4NSrc - 1 Do Sorted^[I * P4NSrc + J] := P4TupBuf^[Idx^[I] * P4NSrc + J];');
  L('    G0 := 0;');
  L('    Repeat');
  L('      G1 := G0 + 1;');
  L('      If P4SelNGrp > 0 Then');
  L('      Begin');
  L('        If N = 0 Then Break;');
  L('        P4SortMode := 1;');
  L('        While (G1 < N) And (P4SortCmp(Idx^[G0], Idx^[G1]) = 0) Do Inc(G1);');
  L('      End');
  L('      Else G1 := N;');
  L('      P4GrpRows := P4PLongs(@Sorted^[G0 * P4NSrc]); P4GrpN := G1 - G0;');
  L('      If G1 > G0 Then P4SetTuple(Sorted, G0)');
  L('      Else For J := 1 To P4NSrc Do P4Cur[J] := Nil;');
  L('      P4InGroup := True;');
  L('      If P4CondTrue(P4SelHaving) Then');
  L('      Begin');
  L('        Row := P4ResAddRow(R2);');
  L('        For J := 1 To NVis Do Begin P4InGroup := True; P4SetTuple(Sorted, G0); P4Eval(P4Items[J].N, Row^[J - 1]); End;');
  L('        For J := 1 To NHid Do Begin P4InGroup := True; P4Eval(P4SelOrd[J], Row^[NVis + J - 1]); End;');
  L('      End;');
  L('      P4InGroup := False;');
  L('      G0 := G1;');
  L('    Until (G0 >= N) Or P4SqlFail;');
  L('    If Keys <> Nil Then');
  L('    Begin');
  L('      For I := 0 To N - 1 Do');
  L('      Begin');
  L('        Row := Keys^[I];');
  L('        For J := 0 To P4SelNGrp - 1 Do P4ValClear(Row^[J]);');
  L('        FreeMem(Row, P4SelNGrp * SizeOf(P4TVal));');
  L('      End;');
  L('      FreeMem(Keys, N * SizeOf(Pointer));');
  L('    End;');
  L('    FreeMem(Sorted, (N * P4NSrc + 1) * 4);');
  L('    FreeMem(Idx, (N + 1) * 4);');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    If P4NSrc > 0 Then N := P4TupN Div P4NSrc Else N := 1;');
  L('    P4InGroup := False;');
  L('    For I := 0 To N - 1 Do');
  L('    Begin');
  L('      If P4NSrc > 0 Then P4SetTuple(P4TupBuf, I);');
  L('      If (P4NSrc = 0) And Not P4CondTrue(P4SelWhere) Then Break;');
  L('      Row := P4ResAddRow(R2);');
  L('      For J := 1 To NVis Do P4Eval(P4Items[J].N, Row^[J - 1]);');
  L('      For J := 1 To NHid Do P4Eval(P4SelOrd[J], Row^[NVis + J - 1]);');
  L('      If P4SqlFail Then Break;');
  L('    End;');
  L('  End;');
  L('  P4TupFree;');
  L('  GetMem(Idx, (R2.NRows + 1) * 4);');
  L('  For I := 0 To R2.NRows - 1 Do Idx^[I] := I;');
  L('  If NHid > 0 Then');
  L('  Begin');
  L('    P4SortMode := 2; P4SortRes := R2.Rows; P4SortOfs := NVis; P4SortNK := NHid;');
  L('    For J := 1 To NHid Do P4SortDesc[J] := P4SelDesc[J];');
  L('    P4SortIdx(Idx, R2.NRows);');
  L('  End;');
  L('  Lim := -1; Ofs := 0;');
  L('  P4NSrc := 0;');
  L('  If P4SelLimit > 0 Then Begin P4Eval(P4SelLimit, V); Lim := Trunc(P4ValNum(V)); End;');
  L('  If P4SelOffset > 0 Then Begin P4Eval(P4SelOffset, V); Ofs := Trunc(P4ValNum(V)); End;');
  L('  P4ValClear(V);');
  L('  R.NCol := NVis;');
  L('  For J := 1 To NVis Do R.Col[J] := P4Items[J].Name;');
End;

Procedure Rt13;
Begin
  L('  For I := 0 To R2.NRows - 1 Do');
  L('  Begin');
  L('    Row2 := R2.Rows^[Idx^[I]];');
  L('    If P4SelDistinct Then');
  L('    Begin');
  L('      Dup := False;');
  L('      For K := 0 To R.NRows - 1 Do');
  L('      Begin');
  L('        Row := R.Rows^[K];');
  L('        Dup := True;');
  L('        For J := 0 To NVis - 1 Do');
  L('          If (Row^[J].T <> Row2^[J].T) Or (P4ValCmp(Row^[J], Row2^[J]) <> 0) Then Begin Dup := False; Break; End;');
  L('        If Dup Then Break;');
  L('      End;');
  L('      If Dup Then Continue;');
  L('    End;');
  L('    If Ofs > 0 Then Begin Dec(Ofs); Continue; End;');
  L('    If (Lim >= 0) And (R.NRows >= Lim) Then Break;');
  L('    Row := P4ResAddRow(R);');
  L('    For J := 0 To NVis - 1 Do');
  L('    Begin');
  L('      Row^[J] := Row2^[J];');
  L('      Row2^[J].S := Nil; Row2^[J].L := Nil; Row2^[J].T := P4V_NULL;');
  L('    End;');
  L('  End;');
  L('  FreeMem(Idx, (R2.NRows + 1) * 4);');
  L('  P4ResFree(R2);');
  L('  U := '''';');
  L('  If U = '''' Then ;');
  L('End;');
  L('Function P4StmtEnd : LongInt;');
  L('Var I, D : LongInt;');
  L('Begin');
  L('  I := P4TP; D := 0;');
  L('  While P4TokK[I] <> P4TK_END Do');
  L('  Begin');
  L('    If P4TokK[I] = P4TK_SYM Then');
  L('    Begin');
  L('      If P4TokS[I]^ = ''('' Then Inc(D)');
  L('      Else If P4TokS[I]^ = '')'' Then Dec(D)');
  L('      Else If (P4TokS[I]^ = '';'') And (D <= 0) Then Break;');
  L('    End;');
  L('    Inc(I);');
  L('  End;');
  L('  P4StmtEnd := I;');
  L('End;');
  L('Function P4SpanLong(Pre : String; A, B : LongInt) : P4PLong;');
  L('Var P : P4PLong; N, Ofs : LongInt;');
  L('Begin');
  L('  Ofs := P4TokP[A];');
  L('  N := P4TokP[B] - Ofs;');
  L('  While (N > 0) And (P4LexBuf^.C[Ofs + N - 1] <= '' '') Do Dec(N);');
  L('  GetMem(P, Length(Pre) + N + 5);');
  L('  P^.L := Length(Pre) + N;');
  L('  If Length(Pre) > 0 Then Move(Pre[1], P^.C[0], Length(Pre));');
  L('  If N > 0 Then Move(P4LexBuf^.C[Ofs], P^.C[Length(Pre)], N);');
  L('  P4SpanLong := P;');
  L('End;');
  L('Function P4IsColKw(U : String) : Boolean;');
  L('Begin');
  L('  P4IsColKw := (U = ''CONSTRAINT'') Or (U = ''PRIMARY'') Or (U = ''NOT'') Or (U = ''NULL'') Or (U = ''UNIQUE'') Or');
  L('    (U = ''CHECK'') Or (U = ''DEFAULT'') Or (U = ''COLLATE'') Or (U = ''REFERENCES'') Or (U = ''GENERATED'') Or');
  L('    (U = ''AS'') Or (U = ''AUTOINCREMENT'');');
  L('End;');
  L('Procedure P4SkipParens;');
  L('Var D : LongInt;');
  L('Begin');
  L('  If Not P4TokIs(''('') Then Exit;');
  L('  D := 0;');
  L('  Repeat');
  L('    If P4TokIs(''('') Then Inc(D) Else If P4TokIs('')'') Then Dec(D);');
  L('    Inc(P4TP);');
  L('  Until (D = 0) Or (P4TokK[P4TP] = P4TK_END);');
  L('End;');
  L('Function P4ColList(T : P4PTabDb) : String;');
  L('Var S : String; C : LongInt;');
  L('Begin');
  L('  S := '''';');
  L('  If P4TokAccept(''('') Then');
  L('  Begin');
  L('    Repeat');
  L('      C := P4ColIndex(T, P4TokText);');
  L('      If C < 0 Then P4SqlError(''colonne inconnue : '' + P4TokText) Else S := S + Chr(C + 1);');
  L('      Inc(P4TP);');
  L('      If P4TokAccept(''COLLATE'') Then Inc(P4TP);');
  L('      If P4TokAccept(''ASC'') Or P4TokAccept(''DESC'') Then ;');
  L('    Until Not P4TokAccept('','');');
  L('    If Not P4TokAccept('')'') Then P4SqlError('') attendue'');');
  L('  End;');
  L('  P4ColList := S;');
  L('End;');
  L('Procedure P4AddUniq(T : P4PTabDb; S : String; PK : Boolean);');
  L('Begin');
  L('  If (S = '''') Or (T^.NUniq >= 8) Then Exit;');
  L('  Inc(T^.NUniq);');
  L('  T^.Uniq[T^.NUniq] := S;');
  L('  T^.UniqPK[T^.NUniq] := PK;');
  L('End;');
  L('Function P4CreateTable(Load : Boolean) : P4PTabDb;');
  L('Var T : P4PTabDb; A, E, I, C : LongInt; U, Ty : String; PKCols : String; IsPKInt : Boolean;');
  L('    Sv : LongInt;');
  L('Begin');
  L('  P4CreateTable := Nil;');
  L('  If P4TokAccept(''IF'') Then');
  L('  Begin');
  L('    P4TokAccept(''NOT''); P4TokAccept(''EXISTS'');');
  L('    If P4DbFind(P4TokText) <> Nil Then');
  L('    Begin');
  L('      P4TP := P4StmtEnd; Exit;');
  L('    End;');
  L('  End;');
  L('  If P4DbFind(P4TokText) <> Nil Then Begin P4SqlError(''la table existe d''#130''j''#133'' : '' + P4TokText); Exit; End;');
  L('  If P4DbNTab >= P4MaxDbTab Then Begin P4SqlError(''trop de tables''); Exit; End;');
  L('  A := P4TP; E := P4StmtEnd;');
  L('  New(T);');
  L('  FillChar(T^, SizeOf(P4TTabDb), 0);');
  L('  T^.Name := P4TokText; Inc(P4TP);');
  L('  If P4TokIs(''.'') Then Begin Inc(P4TP); T^.Name := P4TokText; Inc(P4TP); End;');
  L('  T^.RowIdCol := -1; T^.NextRowId := 1;');
  L('  PKCols := ''''; IsPKInt := False;');
  L('  If P4TokAccept(''AS'') Then');
  L('  Begin');
  L('    P4SqlError(''CREATE TABLE ... AS SELECT non pris en charge'');');
  L('    Dispose(T); Exit;');
  L('  End;');
  L('  If Not P4TokAccept(''('') Then Begin P4SqlError(''( attendue apr''#138''s le nom de table''); Dispose(T); Exit; End;');
  L('  Repeat');
  L('    U := P4TokU;');
  L('    If (U = ''CONSTRAINT'') Or (U = ''PRIMARY'') Or (U = ''UNIQUE'') Or (U = ''CHECK'') Or (U = ''FOREIGN'') Then');
  L('    Begin');
  L('      If P4TokAccept(''CONSTRAINT'') Then Inc(P4TP);');
  L('      If P4TokAccept(''PRIMARY'') Then');
  L('      Begin');
  L('        P4TokAccept(''KEY'');');
  L('        PKCols := P4ColList(T);');
  L('        P4AddUniq(T, PKCols, True);');
  L('      End');
  L('      Else If P4TokAccept(''UNIQUE'') Then P4AddUniq(T, P4ColList(T), False)');
  L('      Else If P4TokAccept(''CHECK'') Then P4SkipParens');
  L('      Else If P4TokAccept(''FOREIGN'') Then');
  L('      Begin');
  L('        P4TokAccept(''KEY''); P4SkipParens;');
  L('        If P4TokAccept(''REFERENCES'') Then Begin Inc(P4TP); P4SkipParens; End;');
  L('        While (P4TokK[P4TP] = P4TK_ID) And Not P4TokIs(''CONSTRAINT'') Do Inc(P4TP);');
  L('      End;');
  L('      While (P4TokK[P4TP] = P4TK_ID) Do Inc(P4TP);');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      If T^.NCol >= P4MaxCols Then Begin P4SqlError(''trop de colonnes''); Break; End;');
  L('      C := T^.NCol; Inc(T^.NCol);');
  L('      T^.Cols[C].Name := P4TokText; Inc(P4TP);');
  L('      Ty := '''';');
  L('      While (P4TokK[P4TP] = P4TK_ID) And Not P4IsColKw(P4TokU) Do');
  L('      Begin');
  L('        If Ty <> '''' Then Ty := Ty + '' '';');
  L('        Ty := Ty + P4TokText; Inc(P4TP);');
  L('      End;');
  L('      If P4TokIs(''('') Then');
  L('      Begin');
  L('        Sv := P4TP; P4SkipParens;');
  L('        Ty := Ty + P4TokSpan(Sv, P4TP);');
  L('      End;');
  L('      T^.Cols[C].Typ := Ty;');
  L('      T^.Cols[C].Aff := P4Affinity(Ty);');
  L('      While (P4TokK[P4TP] = P4TK_ID) Do');
  L('      Begin');
  L('        If P4TokAccept(''CONSTRAINT'') Then Inc(P4TP)');
  L('        Else If P4TokAccept(''PRIMARY'') Then');
  L('        Begin');
  L('          P4TokAccept(''KEY'');');
  L('          T^.Cols[C].PK := True;');
  L('          If P4TokAccept(''ASC'') Then Else If P4TokAccept(''DESC'') Then ;');
  L('          If P4TokAccept(''ON'') Then Begin P4TokAccept(''CONFLICT''); Inc(P4TP); End;');
  L('          P4TokAccept(''AUTOINCREMENT'');');
  L('          PKCols := Chr(C + 1);');
  L('          If P4Up(Ty) = ''INTEGER'' Then IsPKInt := True');
  L('          Else P4AddUniq(T, Chr(C + 1), True);');
  L('        End');
  L('        Else If P4TokAccept(''NOT'') Then');
  L('        Begin');
  L('          P4TokAccept(''NULL''); T^.Cols[C].NotNull := True;');
  L('          If P4TokAccept(''ON'') Then Begin P4TokAccept(''CONFLICT''); Inc(P4TP); End;');
  L('        End');
  L('        Else If P4TokAccept(''NULL'') Then');
  L('        Else If P4TokAccept(''UNIQUE'') Then');
  L('        Begin');
  L('          P4AddUniq(T, Chr(C + 1), False);');
  L('          If P4TokAccept(''ON'') Then Begin P4TokAccept(''CONFLICT''); Inc(P4TP); End;');
  L('        End');
  L('        Else If P4TokAccept(''CHECK'') Then P4SkipParens');
  L('        Else If P4TokAccept(''DEFAULT'') Then');
  L('        Begin');
  L('          T^.Cols[C].HasDef := True;');
  L('          If P4TokIs(''('') Then');
  L('          Begin');
  L('            Sv := P4TP; P4SkipParens;');
  L('            T^.Cols[C].Def := P4TokSpan(Sv, P4TP);');
  L('          End');
  L('          Else If P4TokIs(''-'') Or P4TokIs(''+'') Then');
  L('          Begin');
  L('            T^.Cols[C].Def := P4TokText; Inc(P4TP);');
  L('            T^.Cols[C].Def := T^.Cols[C].Def + P4TokText; Inc(P4TP);');
  L('          End');
  L('          Else If P4TokK[P4TP] = P4TK_STR Then');
  L('          Begin');
  L('            T^.Cols[C].Def := '''''''' + P4TokText + ''''''''; Inc(P4TP);');
  L('          End');
  L('          Else Begin T^.Cols[C].Def := P4TokText; Inc(P4TP); End;');
  L('        End');
  L('        Else If P4TokAccept(''COLLATE'') Then Inc(P4TP)');
  L('        Else If P4TokAccept(''REFERENCES'') Then');
  L('        Begin');
  L('          Inc(P4TP); P4SkipParens;');
  L('          While P4TokIs(''ON'') Or P4TokIs(''MATCH'') Or P4TokIs(''DEFERRABLE'') Do');
  L('          Begin');
  L('            Inc(P4TP);');
  L('            While (P4TokK[P4TP] = P4TK_ID) And Not P4TokIs(''ON'') And Not P4IsColKw(P4TokU) Do Inc(P4TP);');
  L('          End;');
  L('        End');
  L('        Else If P4TokAccept(''GENERATED'') Or P4TokAccept(''AS'') Then');
  L('        Begin');
  L('          P4TokAccept(''ALWAYS''); P4TokAccept(''AS''); P4SkipParens;');
  L('          P4TokAccept(''STORED''); P4TokAccept(''VIRTUAL'');');
  L('        End');
  L('        Else Inc(P4TP);');
  L('      End;');
  L('    End;');
  L('  Until Not P4TokAccept('','') Or P4SqlFail;');
  L('  If Not P4TokAccept('')'') Then P4SqlError('') attendue (CREATE TABLE)'');');
  L('  If P4TokIs(''WITHOUT'') Then P4SqlError(''tables WITHOUT ROWID non prises en charge'');');
  L('  If P4SqlFail Then Begin Dispose(T); Exit; End;');
  L('  If IsPKInt And (Length(PKCols) = 1) Then T^.RowIdCol := (Ord(PKCols[1]) - 1)');
  L('  Else If (Length(PKCols) = 1) And (P4Up(T^.Cols[(Ord(PKCols[1]) - 1)].Typ) = ''INTEGER'') Then');
  L('  Begin');
  L('    T^.RowIdCol := (Ord(PKCols[1]) - 1);');
  L('    For I := 1 To T^.NUniq Do');
  L('      If T^.UniqPK[I] Then');
  L('      Begin');
  L('        T^.Uniq[I] := T^.Uniq[T^.NUniq]; T^.UniqPK[I] := T^.UniqPK[T^.NUniq];');
  L('        Dec(T^.NUniq); Break;');
  L('      End;');
  L('  End;');
  L('  T^.Sql := P4SpanLong(''CREATE TABLE '', A, E);');
  L('  P4TP := E;');
  L('  Inc(P4DbNTab); P4DbTab[P4DbNTab] := T;');
  L('  If Not Load Then P4DbDirty := True;');
  L('  P4CreateTable := T;');
  L('End;');
  L('Function P4FindIdx(Name : String) : LongInt;');
End;

Procedure Rt14;
Begin
  L('Var I : LongInt;');
  L('Begin');
  L('  P4FindIdx := 0;');
  L('  For I := 1 To P4DbNIdx Do');
  L('    If P4Up(P4DbIdx[I].Name) = P4Up(Name) Then Begin P4FindIdx := I; Exit; End;');
  L('End;');
  L('Procedure P4CreateOther(Kind : String; Uniq, Load : Boolean; A : LongInt);');
  L('Var E : LongInt; Name, Tab : String; T : P4PTabDb;');
  L('Begin');
  L('  If P4TokAccept(''IF'') Then');
  L('  Begin');
  L('    P4TokAccept(''NOT''); P4TokAccept(''EXISTS'');');
  L('    If P4FindIdx(P4TokText) > 0 Then Begin P4TP := P4StmtEnd; Exit; End;');
  L('  End;');
  L('  Name := P4TokText;');
  L('  If P4FindIdx(Name) > 0 Then Begin P4SqlError(''objet existant : '' + Name); Exit; End;');
  L('  If P4DbNIdx >= P4MaxDbIdx Then Begin P4SqlError(''trop d''''index''); Exit; End;');
  L('  E := P4StmtEnd;');
  L('  Inc(P4TP);');
  L('  Tab := '''';');
  L('  If Kind = ''index'' Then');
  L('  Begin');
  L('    If Not P4TokAccept(''ON'') Then Begin P4SqlError(''ON attendu''); Exit; End;');
  L('    Tab := P4TokText; Inc(P4TP);');
  L('    T := P4DbFind(Tab);');
  L('    If T = Nil Then Begin P4SqlError(''table inconnue : '' + Tab); Exit; End;');
  L('    Tab := T^.Name;');
  L('    P4DbIdx[P4DbNIdx + 1].Cols := P4ColList(T);');
  L('    If P4SqlFail Then Exit;');
  L('    If P4TokIs(''WHERE'') Then Begin P4SqlError(''index partiels non pris en charge''); Exit; End;');
  L('  End');
  L('  Else If Kind = ''trigger'' Then');
  L('  Begin');
  L('    While (P4TokK[P4TP] <> P4TK_END) And Not P4TokIs(''ON'') Do Inc(P4TP);');
  L('    If P4TokAccept(''ON'') Then Tab := P4TokText;');
  L('    While (P4TokK[P4TP] <> P4TK_END) And Not P4TokIs(''END'') Do Inc(P4TP);');
  L('    If P4TokIs(''END'') Then Inc(P4TP);');
  L('    E := P4TP;');
  L('  End');
  L('  Else Tab := Name;');
  L('  Inc(P4DbNIdx);');
  L('  P4DbIdx[P4DbNIdx].Name := Name;');
  L('  P4DbIdx[P4DbNIdx].Tab := Tab;');
  L('  P4DbIdx[P4DbNIdx].Kind := Kind;');
  L('  P4DbIdx[P4DbNIdx].Unique := Uniq;');
  L('  P4DbIdx[P4DbNIdx].Auto := False;');
  L('  If Kind <> ''index'' Then P4DbIdx[P4DbNIdx].Cols := '''';');
  L('  P4DbIdx[P4DbNIdx].Sql := P4SpanLong('''', A, E);');
  L('  P4TP := E;');
  L('  If Not Load Then P4DbDirty := True;');
  L('End;');
  L('Procedure P4DropIdx(I : LongInt);');
  L('Begin');
  L('  P4FreeLong(P4DbIdx[I].Sql);');
  L('  If I < P4DbNIdx Then P4DbIdx[I] := P4DbIdx[P4DbNIdx];');
  L('  Dec(P4DbNIdx);');
  L('End;');
  L('Procedure P4Drop;');
  L('Var Kind, Name : String; I, J : LongInt; IfEx : Boolean;');
  L('Begin');
  L('  Kind := P4TokU; Inc(P4TP);');
  L('  IfEx := False;');
  L('  If P4TokAccept(''IF'') Then Begin P4TokAccept(''EXISTS''); IfEx := True; End;');
  L('  Name := P4TokText; Inc(P4TP);');
  L('  If Kind = ''TABLE'' Then');
  L('  Begin');
  L('    J := 0;');
  L('    For I := 1 To P4DbNTab Do If P4Up(P4DbTab[I]^.Name) = P4Up(Name) Then J := I;');
  L('    If J = 0 Then Begin If Not IfEx Then P4SqlError(''table inconnue : '' + Name); Exit; End;');
  L('    I := P4DbNIdx;');
  L('    While I >= 1 Do');
  L('    Begin');
  L('      If P4Up(P4DbIdx[I].Tab) = P4Up(Name) Then P4DropIdx(I);');
  L('      Dec(I);');
  L('    End;');
  L('    P4DbFreeTab(P4DbTab[J]);');
  L('    For I := J To P4DbNTab - 1 Do P4DbTab[I] := P4DbTab[I + 1];');
  L('    Dec(P4DbNTab);');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    J := P4FindIdx(Name);');
  L('    If J = 0 Then Begin If Not IfEx Then P4SqlError(''objet inconnu : '' + Name); Exit; End;');
  L('    P4DropIdx(J);');
  L('  End;');
  L('  P4DbDirty := True;');
  L('End;');
  L('Function P4RowConflict(T : P4PTabDb; Row : P4PVals; Self_ : LongInt; Var Msg : String) : LongInt;');
  L('Var U, I, K, C : LongInt; S : String; Other : P4PVals; Same : Boolean;');
  L('Begin');
  L('  P4RowConflict := -1;');
  L('  If Not P4RidNew Then');
  L('  For I := 0 To T^.NRows - 1 Do');
  L('    If (I <> Self_) And (P4PVals(T^.Rows^[I])^[T^.NCol].N = Row^[T^.NCol].N) Then');
  L('    Begin');
  L('      If T^.RowIdCol >= 0 Then Msg := T^.Name + ''.'' + T^.Cols[T^.RowIdCol].Name Else Msg := T^.Name + ''.rowid'';');
  L('      P4RowConflict := I; Exit;');
  L('    End;');
  L('  For U := 1 To T^.NUniq Do');
  L('  Begin');
  L('    S := T^.Uniq[U];');
  L('    For I := 0 To T^.NRows - 1 Do');
  L('    Begin');
  L('      If I = Self_ Then Continue;');
  L('      Other := T^.Rows^[I];');
  L('      Same := True;');
  L('      For K := 1 To Length(S) Do');
  L('      Begin');
  L('        C := Ord(S[K]) - 1;');
  L('        If (Row^[C].T = P4V_NULL) Or (Other^[C].T = P4V_NULL) Or (P4ValCmp(Row^[C], Other^[C]) <> 0) Then');
  L('        Begin');
  L('          Same := False; Break;');
  L('        End;');
  L('      End;');
  L('      If Same Then');
  L('      Begin');
  L('        Msg := '''';');
  L('        For K := 1 To Length(S) Do');
  L('        Begin');
  L('          If Msg <> '''' Then Msg := Msg + '', '';');
  L('          Msg := Msg + T^.Name + ''.'' + T^.Cols[Ord(S[K])].Name;');
  L('        End;');
  L('        P4RowConflict := I; Exit;');
  L('      End;');
  L('    End;');
  L('  End;');
  L('End;');
  L('Procedure P4FixRow(T : P4PTabDb; Row : P4PVals);');
  L('Var C : LongInt;');
  L('Begin');
  L('  For C := 0 To T^.NCol - 1 Do P4ApplyAff(Row^[C], T^.Cols[C].Aff);');
  L('  If T^.RowIdCol >= 0 Then');
  L('  Begin');
  L('    If Row^[T^.RowIdCol].T = P4V_NULL Then P4ValSetNum(Row^[T^.RowIdCol], T^.NextRowId, True)');
  L('    Else If Row^[T^.RowIdCol].T <> P4V_INT Then');
  L('    Begin');
  L('      P4SqlError(''type invalide pour '' + T^.Cols[T^.RowIdCol].Name + '' (INTEGER PRIMARY KEY)'');');
  L('      Exit;');
  L('    End;');
  L('    P4ValSetNum(Row^[T^.NCol], Row^[T^.RowIdCol].N, True);');
  L('  End');
  L('  Else If Row^[T^.NCol].T = P4V_NULL Then P4ValSetNum(Row^[T^.NCol], T^.NextRowId, True);');
  L('  P4RidNew := Row^[T^.NCol].N >= T^.NextRowId;');
  L('  If Row^[T^.NCol].N >= T^.NextRowId Then T^.NextRowId := Row^[T^.NCol].N + 1;');
  L('  For C := 0 To T^.NCol - 1 Do');
  L('    If (T^.Cols[C].NotNull Or (T^.Cols[C].PK And (C <> T^.RowIdCol))) And (Row^[C].T = P4V_NULL) Then');
  L('    Begin');
  L('      P4SqlError(''NOT NULL constraint failed: '' + T^.Name + ''.'' + T^.Cols[C].Name);');
  L('      Exit;');
  L('    End;');
  L('End;');
  L('Procedure P4ColDefault(T : P4PTabDb; C : LongInt; Var V : P4TVal);');
  L('Var S : String; X : Double; IsI : Boolean;');
  L('Begin');
  L('  P4ValClear(V);');
  L('  If Not T^.Cols[C].HasDef Then Exit;');
  L('  S := T^.Cols[C].Def;');
  L('  If (S <> '''') And (S[1] = ''('') Then S := P4Trim(Copy(S, 2, Length(S) - 2));');
  L('  If (Length(S) >= 2) And (S[1] = '''''''') Then P4ValSetText(V, Copy(S, 2, Length(S) - 2))');
  L('  Else If P4Up(S) = ''NULL'' Then');
  L('  Else If P4Up(S) = ''CURRENT_DATE'' Then P4ValSetText(V, P4DateStr(Sys.Date))');
  L('  Else If P4Up(S) = ''CURRENT_TIME'' Then P4ValSetText(V, P4TimeStr(Sys.Time))');
  L('  Else If P4Up(S) = ''CURRENT_TIMESTAMP'' Then P4ValSetText(V, P4DateStr(Sys.Date) + '' '' + P4TimeStr(Sys.Time))');
  L('  Else If (P4Up(S) = ''TRUE'') Or (P4Up(S) = ''FALSE'') Then P4ValSetNum(V, Ord(P4Up(S) = ''TRUE''), True)');
  L('  Else If P4LooksNum(S, X, IsI) Then P4ValSetNum(V, X, IsI)');
  L('  Else P4ValSetText(V, S);');
  L('End;');
  L('Function P4InsertRow(T : P4PTabDb; Row : P4PVals; Mode : LongInt) : Boolean;');
  L('Var K : LongInt; Msg : String; NR : P4PVals; C : LongInt;');
  L('Begin');
  L('  P4InsertRow := False;');
  L('  P4FixRow(T, Row);');
  L('  If P4SqlFail Then Exit;');
  L('  Repeat');
  L('    K := P4RowConflict(T, Row, -1, Msg);');
  L('    If K >= 0 Then');
  L('    Begin');
  L('      If Mode = 1 Then P4TabDelRow(T, K)');
  L('      Else If Mode = 2 Then Exit');
  L('      Else Begin P4SqlError(''UNIQUE constraint failed: '' + Msg); Exit; End;');
  L('    End;');
  L('  Until K < 0;');
  L('  NR := P4TabNewRow(T);');
  L('  For C := 0 To T^.NCol Do');
  L('  Begin');
  L('    NR^[C] := Row^[C];');
  L('    Row^[C].S := Nil; Row^[C].L := Nil; Row^[C].T := P4V_NULL;');
  L('  End;');
  L('  P4InsertRow := True;');
  L('  P4DbDirty := True;');
  L('End;');
  L('Procedure P4ExecInsert(Mode : LongInt; Var R : P4TResult);');
  L('Var T : P4PTabDb; Map : Array[0..P4MaxCols - 1] Of LongInt; NMap, I, J, C, SvNd : LongInt;');
  L('    Row : P4PVals; R2 : P4TResult; Src : P4PVals; Have : Array[0..P4MaxCols] Of Boolean;');
  L('Begin');
  L('  If P4TokAccept(''OR'') Then');
  L('  Begin');
  L('    If P4TokAccept(''REPLACE'') Then Mode := 1');
  L('    Else If P4TokAccept(''IGNORE'') Then Mode := 2');
  L('    Else Inc(P4TP);');
  L('  End;');
  L('  If Not P4TokAccept(''INTO'') Then Begin P4SqlError(''INTO attendu''); Exit; End;');
  L('  T := P4DbFind(P4TokText);');
  L('  If T = Nil Then Begin P4SqlError(''table inconnue : '' + P4TokText); Exit; End;');
  L('  Inc(P4TP);');
  L('  NMap := 0;');
  L('  If P4TokAccept(''('') Then');
  L('  Begin');
  L('    Repeat');
  L('      C := P4ColIndex(T, P4TokText);');
  L('      If C < 0 Then Begin P4SqlError(''colonne inconnue : '' + P4TokText); Exit; End;');
  L('      If NMap < P4MaxCols Then Begin Map[NMap] := C; Inc(NMap); End;');
  L('      Inc(P4TP);');
  L('    Until Not P4TokAccept('','');');
  L('    If Not P4TokAccept('')'') Then Begin P4SqlError('') attendue''); Exit; End;');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    For C := 0 To T^.NCol - 1 Do Map[C] := C;');
  L('    NMap := T^.NCol;');
  L('  End;');
  L('  GetMem(Row, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('  For C := 0 To T^.NCol Do Begin Row^[C].T := P4V_NULL; Row^[C].S := Nil; Row^[C].L := Nil; Row^[C].N := 0; End;');
  L('  If P4TokAccept(''DEFAULT'') Then');
  L('  Begin');
  L('    P4TokAccept(''VALUES'');');
  L('    For C := 0 To T^.NCol - 1 Do P4ColDefault(T, C, Row^[C]);');
  L('    If P4InsertRow(T, Row, Mode) Then Inc(R.Affected);');
  L('  End');
  L('  Else If P4TokAccept(''VALUES'') Then');
  L('  Begin');
  L('    P4NSrc := 0;');
  L('    Repeat');
  L('      If Not P4TokAccept(''('') Then Begin P4SqlError(''( attendue (VALUES)''); Break; End;');
  L('      SvNd := P4NNd;');
  L('      For C := 0 To T^.NCol Do Have[C] := False;');
  L('      I := 0;');
  L('      Repeat');
  L('        J := P4ParseExpr;');
  L('        If P4SqlFail Then Break;');
  L('        If I >= NMap Then Begin P4SqlError(''trop de valeurs pour '' + T^.Name); Break; End;');
  L('        If Map[I] = T^.NCol Then');
  L('        Begin');
  L('          P4Eval(J, Row^[T^.NCol]);');
  L('        End');
  L('        Else P4Eval(J, Row^[Map[I]]);');
  L('        Have[Map[I]] := True;');
  L('        Inc(I);');
  L('      Until Not P4TokAccept('','');');
  L('      If P4SqlFail Then Break;');
End;

Procedure Rt15;
Begin
  L('      If I < NMap Then Begin P4SqlError(''pas assez de valeurs pour '' + T^.Name); Break; End;');
  L('      If Not P4TokAccept('')'') Then Begin P4SqlError('') attendue''); Break; End;');
  L('      For C := 0 To T^.NCol - 1 Do If Not Have[C] Then P4ColDefault(T, C, Row^[C]);');
  L('      If P4InsertRow(T, Row, Mode) Then Inc(R.Affected);');
  L('      For C := 0 To T^.NCol Do P4ValClear(Row^[C]);');
  L('      While P4NNd > SvNd Do Begin P4ValClear(P4Nd[P4NNd].V); Dec(P4NNd); End;');
  L('      P4NNList := 0;');
  L('    Until Not P4TokAccept('','') Or P4SqlFail;');
  L('  End');
  L('  Else If P4TokAccept(''SELECT'') Then');
  L('  Begin');
  L('    P4ExecSelect(R2);');
  L('    If Not P4SqlFail Then');
  L('    Begin');
  L('      If R2.NCol <> NMap Then P4SqlError(''nombre de colonnes diff''#130''rent (INSERT ... SELECT)'')');
  L('      Else');
  L('        For I := 0 To R2.NRows - 1 Do');
  L('        Begin');
  L('          Src := R2.Rows^[I];');
  L('          For C := 0 To T^.NCol Do Have[C] := False;');
  L('          For J := 0 To NMap - 1 Do Begin P4ValCopy(Row^[Map[J]], Src^[J]); Have[Map[J]] := True; End;');
  L('          For C := 0 To T^.NCol - 1 Do If Not Have[C] Then P4ColDefault(T, C, Row^[C]);');
  L('          If P4InsertRow(T, Row, Mode) Then Inc(R.Affected);');
  L('          For C := 0 To T^.NCol Do P4ValClear(Row^[C]);');
  L('          If P4SqlFail Then Break;');
  L('        End;');
  L('    End;');
  L('    P4ResFree(R2);');
  L('  End');
  L('  Else P4SqlError(''VALUES ou SELECT attendu'');');
  L('  For C := 0 To T^.NCol Do P4ValClear(Row^[C]);');
  L('  FreeMem(Row, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('End;');
  L('Procedure P4ExecUpdate(Var R : P4TResult);');
  L('Var T : P4PTabDb; SetC : Array[1..P4MaxCols] Of LongInt; SetE : Array[1..P4MaxCols] Of LongInt;');
  L('    NSet, I, J, K, C : LongInt; Row, NR : P4PVals; Msg : String; Mode : LongInt;');
  L('Begin');
  L('  Mode := 0;');
  L('  If P4TokAccept(''OR'') Then Begin If P4TokAccept(''IGNORE'') Then Mode := 2 Else Inc(P4TP); End;');
  L('  T := P4DbFind(P4TokText);');
  L('  If T = Nil Then Begin P4SqlError(''table inconnue : '' + P4TokText); Exit; End;');
  L('  Inc(P4TP);');
  L('  P4NSrc := 1; P4Srcs[1].T := T; P4Srcs[1].Alias := T^.Name; P4Srcs[1].Left := False; P4Srcs[1].On_ := 0;');
  L('  If Not P4TokAccept(''SET'') Then Begin P4SqlError(''SET attendu''); Exit; End;');
  L('  NSet := 0;');
  L('  Repeat');
  L('    C := P4ColIndex(T, P4TokText);');
  L('    If C < 0 Then Begin P4SqlError(''colonne inconnue : '' + P4TokText); Exit; End;');
  L('    Inc(P4TP);');
  L('    If Not P4TokAccept(''='') Then Begin P4SqlError(''= attendu''); Exit; End;');
  L('    If NSet < P4MaxCols Then Begin Inc(NSet); SetC[NSet] := C; SetE[NSet] := P4ParseExpr; P4Resolve(SetE[NSet]); End;');
  L('  Until Not P4TokAccept('','') Or P4SqlFail;');
  L('  P4SelWhere := 0;');
  L('  If P4TokAccept(''WHERE'') Then Begin P4SelWhere := P4ParseExpr; P4Resolve(P4SelWhere); End;');
  L('  If P4SqlFail Then Exit;');
  L('  GetMem(NR, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('  For C := 0 To T^.NCol Do Begin NR^[C].T := P4V_NULL; NR^[C].S := Nil; NR^[C].L := Nil; End;');
  L('  P4InGroup := False;');
  L('  I := 0;');
  L('  While (I < T^.NRows) And Not P4SqlFail Do');
  L('  Begin');
  L('    Row := T^.Rows^[I];');
  L('    P4Cur[1] := Row;');
  L('    If P4CondTrue(P4SelWhere) Then');
  L('    Begin');
  L('      For C := 0 To T^.NCol Do P4ValCopy(NR^[C], Row^[C]);');
  L('      For J := 1 To NSet Do P4Eval(SetE[J], NR^[SetC[J]]);');
  L('      If T^.RowIdCol >= 0 Then P4ValClear(NR^[T^.NCol]);');
  L('      P4FixRow(T, NR);');
  L('      If P4SqlFail Then Break;');
  L('      If NR^[T^.NCol].N = Row^[T^.NCol].N Then P4RidNew := True;');
  L('      K := P4RowConflict(T, NR, I, Msg);');
  L('      If K >= 0 Then');
  L('      Begin');
  L('        If Mode = 2 Then Begin Inc(I); Continue; End;');
  L('        P4SqlError(''UNIQUE constraint failed: '' + Msg); Break;');
  L('      End;');
  L('      For C := 0 To T^.NCol Do');
  L('      Begin');
  L('        P4ValClear(Row^[C]);');
  L('        Row^[C] := NR^[C];');
  L('        NR^[C].S := Nil; NR^[C].L := Nil; NR^[C].T := P4V_NULL;');
  L('      End;');
  L('      Inc(R.Affected);');
  L('      P4DbDirty := True;');
  L('    End;');
  L('    Inc(I);');
  L('  End;');
  L('  For C := 0 To T^.NCol Do P4ValClear(NR^[C]);');
  L('  FreeMem(NR, (T^.NCol + 1) * SizeOf(P4TVal));');
  L('  P4NSrc := 0;');
  L('End;');
  L('Procedure P4ExecDelete(Var R : P4TResult);');
  L('Var T : P4PTabDb; I : LongInt;');
  L('Begin');
  L('  P4TokAccept(''FROM'');');
  L('  T := P4DbFind(P4TokText);');
  L('  If T = Nil Then Begin P4SqlError(''table inconnue : '' + P4TokText); Exit; End;');
  L('  Inc(P4TP);');
  L('  P4NSrc := 1; P4Srcs[1].T := T; P4Srcs[1].Alias := T^.Name; P4Srcs[1].Left := False; P4Srcs[1].On_ := 0;');
  L('  P4SelWhere := 0;');
  L('  If P4TokAccept(''WHERE'') Then Begin P4SelWhere := P4ParseExpr; P4Resolve(P4SelWhere); End;');
  L('  If P4SqlFail Then Exit;');
  L('  P4InGroup := False;');
  L('  I := T^.NRows - 1;');
  L('  While I >= 0 Do');
  L('  Begin');
  L('    P4Cur[1] := T^.Rows^[I];');
  L('    If P4CondTrue(P4SelWhere) Then');
  L('    Begin');
  L('      P4TabDelRow(T, I);');
  L('      Inc(R.Affected);');
  L('      P4DbDirty := True;');
  L('    End;');
  L('    Dec(I);');
  L('  End;');
  L('  P4NSrc := 0;');
  L('End;');
  L('Procedure P4ExecAlter;');
  L('Var T : P4PTabDb; I, C, A, E : LongInt; Row, NR : P4PVals; Ty, Nm : String; NS : P4PLong;');
  L('    P : LongInt;');
  L('Begin');
  L('  P4TokAccept(''TABLE'');');
  L('  T := P4DbFind(P4TokText);');
  L('  If T = Nil Then Begin P4SqlError(''table inconnue : '' + P4TokText); Exit; End;');
  L('  Inc(P4TP);');
  L('  If P4TokAccept(''RENAME'') Then');
  L('  Begin');
  L('    If P4TokAccept(''TO'') Then');
  L('    Begin');
  L('      Nm := P4TokText; Inc(P4TP);');
  L('      For I := 1 To P4DbNIdx Do If P4Up(P4DbIdx[I].Tab) = P4Up(T^.Name) Then P4DbIdx[I].Tab := Nm;');
  L('      P := 13;');
  L('      While (P < T^.Sql^.L) And (T^.Sql^.C[P] <> ''('') Do Inc(P);');
  L('      Ty := ''CREATE TABLE '' + Nm;');
  L('      GetMem(NS, Length(Ty) + T^.Sql^.L - P + 5);');
  L('      NS^.L := Length(Ty) + T^.Sql^.L - P;');
  L('      Move(Ty[1], NS^.C[0], Length(Ty));');
  L('      Move(T^.Sql^.C[P], NS^.C[Length(Ty)], T^.Sql^.L - P);');
  L('      P4FreeLong(T^.Sql); T^.Sql := NS;');
  L('      T^.Name := Nm;');
  L('      P4DbDirty := True;');
  L('    End');
  L('    Else P4SqlError(''ALTER TABLE RENAME COLUMN non pris en charge'');');
  L('    Exit;');
  L('  End;');
  L('  If Not P4TokAccept(''ADD'') Then Begin P4SqlError(''ALTER TABLE : ADD ou RENAME attendu''); Exit; End;');
  L('  P4TokAccept(''COLUMN'');');
  L('  If T^.NCol >= P4MaxCols Then Begin P4SqlError(''trop de colonnes''); Exit; End;');
  L('  A := P4TP; E := P4StmtEnd;');
  L('  C := T^.NCol;');
  L('  T^.Cols[C].Name := P4TokText; Inc(P4TP);');
  L('  Ty := '''';');
  L('  While (P4TokK[P4TP] = P4TK_ID) And Not P4IsColKw(P4TokU) Do');
  L('  Begin');
  L('    If Ty <> '''' Then Ty := Ty + '' '';');
  L('    Ty := Ty + P4TokText; Inc(P4TP);');
  L('  End;');
  L('  If P4TokIs(''('') Then Begin I := P4TP; P4SkipParens; Ty := Ty + P4TokSpan(I, P4TP); End;');
  L('  T^.Cols[C].Typ := Ty; T^.Cols[C].Aff := P4Affinity(Ty);');
  L('  T^.Cols[C].NotNull := False; T^.Cols[C].PK := False; T^.Cols[C].HasDef := False;');
  L('  While P4TP < E Do');
  L('  Begin');
  L('    If P4TokAccept(''DEFAULT'') Then');
  L('    Begin');
  L('      T^.Cols[C].HasDef := True;');
  L('      If P4TokK[P4TP] = P4TK_STR Then T^.Cols[C].Def := '''''''' + P4TokText + '''''''' Else T^.Cols[C].Def := P4TokText;');
  L('      Inc(P4TP);');
  L('    End');
  L('    Else If P4TokAccept(''NOT'') Then Begin P4TokAccept(''NULL''); T^.Cols[C].NotNull := True; End');
  L('    Else Inc(P4TP);');
  L('  End;');
  L('  For I := 0 To T^.NRows - 1 Do');
  L('  Begin');
  L('    Row := T^.Rows^[I];');
  L('    GetMem(NR, (C + 2) * SizeOf(P4TVal));');
  L('    Move(Row^[0], NR^[0], C * SizeOf(P4TVal));');
  L('    NR^[C + 1] := Row^[C];');
  L('    NR^[C].T := P4V_NULL; NR^[C].S := Nil; NR^[C].L := Nil; NR^[C].N := 0;');
  L('    FreeMem(Row, (C + 1) * SizeOf(P4TVal));');
  L('    T^.Rows^[I] := NR;');
  L('  End;');
  L('  T^.NCol := C + 1;');
  L('  For I := 0 To T^.NRows - 1 Do P4ColDefault(T, C, P4PVals(T^.Rows^[I])^[C]);');
  L('  P := T^.Sql^.L - 1;');
  L('  While (P > 0) And (T^.Sql^.C[P] <> '')'') Do Dec(P);');
  L('  Ty := '', '' + P4TokSpan(A, E);');
  L('  GetMem(NS, T^.Sql^.L + Length(Ty) + 5);');
  L('  NS^.L := T^.Sql^.L + Length(Ty);');
  L('  Move(T^.Sql^.C[0], NS^.C[0], P);');
  L('  Move(Ty[1], NS^.C[P], Length(Ty));');
  L('  Move(T^.Sql^.C[P], NS^.C[P + Length(Ty)], T^.Sql^.L - P);');
  L('  P4FreeLong(T^.Sql); T^.Sql := NS;');
  L('  P4TP := E;');
  L('  P4DbDirty := True;');
  L('End;');
  L('Const');
  L('  P4PgSz = 4096;');
  L('  P4RecMax = 200000;');
  L('Var');
  L('  P4FBuf : P4PBytes;');
  L('  P4FPages, P4FCap : LongInt;');
  L('  P4Rec : P4PBytes;');
  L('  P4RecLen : LongInt;');
  L('  P4PgBuf : Array[0..P4PgSz - 1] Of Byte;');
  L('  P4FU : LongInt;          { taille utile d''une page lue }');
  L('  P4FPgSize : LongInt;');
  L('  P4FSize : LongInt;');
  L('Procedure P4RecInit;');
  L('Begin');
  L('  If P4Rec = Nil Then GetMem(P4Rec, P4RecMax + 16);');
  L('End;');
  L('Procedure P4Put16(B : P4PBytes; O, V : LongInt);');
  L('Begin');
  L('  B^[O] := (V Shr 8) And $FF; B^[O + 1] := V And $FF;');
  L('End;');
  L('Procedure P4Put32(B : P4PBytes; O, V : LongInt);');
  L('Begin');
  L('  B^[O] := (V Shr 24) And $FF; B^[O + 1] := (V Shr 16) And $FF;');
  L('  B^[O + 2] := (V Shr 8) And $FF; B^[O + 3] := V And $FF;');
  L('End;');
  L('Function P4Get16(B : P4PBytes; O : LongInt) : LongInt;');
  L('Begin');
  L('  P4Get16 := (LongInt(B^[O]) Shl 8) Or B^[O + 1];');
  L('End;');
  L('Function P4Get32(B : P4PBytes; O : LongInt) : LongInt;');
  L('Begin');
  L('  P4Get32 := (LongInt(B^[O]) Shl 24) Or (LongInt(B^[O + 1]) Shl 16) Or (LongInt(B^[O + 2]) Shl 8) Or B^[O + 3];');
  L('End;');
  L('Function P4PutVar(B : P4PBytes; O, V : LongInt) : LongInt;');
  L('Var T : Array[0..5] Of Byte; N, I : LongInt;');
  L('Begin');
  L('  If V < 0 Then V := 0;');
  L('  N := 0;');
  L('  Repeat');
  L('    T[N] := V And $7F; Inc(N);');
  L('    V := V Shr 7;');
  L('  Until V = 0;');
  L('  For I := 0 To N - 1 Do');
  L('  Begin');
  L('    B^[O + I] := T[N - 1 - I];');
  L('    If I < N - 1 Then B^[O + I] := B^[O + I] Or $80;');
  L('  End;');
  L('  P4PutVar := N;');
  L('End;');
  L('Function P4VarLen(V : LongInt) : LongInt;');
  L('Var N : LongInt;');
  L('Begin');
  L('  If V < 0 Then V := 0;');
  L('  N := 0;');
End;

Procedure Rt16;
Begin
  L('  Repeat Inc(N); V := V Shr 7; Until V = 0;');
  L('  P4VarLen := N;');
  L('End;');
  L('Function P4GetVar(B : P4PBytes; Var O : LongInt) : Double;');
  L('Var X : Double; I : LongInt; C : Byte;');
  L('Begin');
  L('  X := 0;');
  L('  For I := 1 To 9 Do');
  L('  Begin');
  L('    C := B^[O]; Inc(O);');
  L('    If I = 9 Then Begin X := X * 256 + C; Break; End;');
  L('    X := X * 128 + (C And $7F);');
  L('    If C < $80 Then Break;');
  L('  End;');
  L('  If X >= 9.2233720368547758E18 Then X := X - 1.8446744073709552E19;');
  L('  P4GetVar := X;');
  L('End;');
  L('Function P4Utf8Put(B : P4PBytes; O : LongInt; Var Src; Len : LongInt) : LongInt;');
  L('Var P : P4PBytes; I, U, N : LongInt;');
  L('Begin');
  L('  P := P4PBytes(@Src);');
  L('  N := 0;');
  L('  For I := 0 To Len - 1 Do');
  L('  Begin');
  L('    If P^[I] < 128 Then U := P^[I] Else U := P4Cp850[P^[I]];');
  L('    If U < $80 Then Begin If B <> Nil Then B^[O + N] := U; Inc(N); End');
  L('    Else If U < $800 Then');
  L('    Begin');
  L('      If B <> Nil Then Begin B^[O + N] := $C0 Or (U Shr 6); B^[O + N + 1] := $80 Or (U And $3F); End;');
  L('      N := N + 2;');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      If B <> Nil Then');
  L('      Begin');
  L('        B^[O + N] := $E0 Or (U Shr 12); B^[O + N + 1] := $80 Or ((U Shr 6) And $3F);');
  L('        B^[O + N + 2] := $80 Or (U And $3F);');
  L('      End;');
  L('      N := N + 3;');
  L('    End;');
  L('  End;');
  L('  P4Utf8Put := N;');
  L('End;');
  L('Function P4Utf8Long(B : P4PBytes; O, Len : LongInt) : P4PLong;');
  L('Var P : P4PLong; I, U, N, J : LongInt; C : Char;');
  L('Begin');
  L('  GetMem(P, Len + 5);');
  L('  N := 0; I := 0;');
  L('  While I < Len Do');
  L('  Begin');
  L('    If B^[O + I] < $80 Then Begin U := B^[O + I]; Inc(I); End');
  L('    Else If (B^[O + I] And $E0) = $C0 Then');
  L('    Begin');
  L('      U := (B^[O + I] And $1F) Shl 6;');
  L('      If I + 1 < Len Then U := U Or (B^[O + I + 1] And $3F);');
  L('      I := I + 2;');
  L('    End');
  L('    Else If (B^[O + I] And $F0) = $E0 Then');
  L('    Begin');
  L('      U := (B^[O + I] And $0F) Shl 12;');
  L('      If I + 2 < Len Then U := U Or ((B^[O + I + 1] And $3F) Shl 6) Or (B^[O + I + 2] And $3F);');
  L('      I := I + 3;');
  L('    End');
  L('    Else Begin U := $3F; I := I + 4; End;');
  L('    If U < 128 Then C := Chr(U)');
  L('    Else');
  L('    Begin');
  L('      C := ''?'';');
  L('      For J := 128 To 255 Do If P4Cp850[J] = U Then Begin C := Chr(J); Break; End;');
  L('    End;');
  L('    P^.C[N] := C; Inc(N);');
  L('  End;');
  L('  P^.L := N;');
  L('  P4Utf8Long := P;');
  L('End;');
  L('Function P4SerType(Var V : P4TVal; Var Len : LongInt) : LongInt;');
  L('Var X : Double;');
  L('Begin');
  L('  Case V.T Of');
  L('    P4V_NULL : Begin P4SerType := 0; Len := 0; End;');
  L('    P4V_INT :');
  L('      Begin');
  L('        X := V.N;');
  L('        If X = 0 Then Begin P4SerType := 8; Len := 0; End');
  L('        Else If X = 1 Then Begin P4SerType := 9; Len := 0; End');
  L('        Else If (X >= -128) And (X <= 127) Then Begin P4SerType := 1; Len := 1; End');
  L('        Else If (X >= -32768) And (X <= 32767) Then Begin P4SerType := 2; Len := 2; End');
  L('        Else If (X >= -8388608) And (X <= 8388607) Then Begin P4SerType := 3; Len := 3; End');
  L('        Else If (X >= -2147483648.0) And (X <= 2147483647.0) Then Begin P4SerType := 4; Len := 4; End');
  L('        Else Begin P4SerType := 6; Len := 8; End;');
  L('      End;');
  L('    P4V_REAL : Begin P4SerType := 7; Len := 8; End;');
  L('    P4V_BLOB :');
  L('      Begin');
  L('        If V.L <> Nil Then Len := V.L^.L Else Len := Length(V.S^);');
  L('        P4SerType := 12 + 2 * Len;');
  L('      End;');
  L('  Else');
  L('    Begin');
  L('      If V.L <> Nil Then Len := P4Utf8Put(Nil, 0, V.L^.C[0], V.L^.L)');
  L('      Else Len := P4Utf8Put(Nil, 0, V.S^[1], Length(V.S^));');
  L('      P4SerType := 13 + 2 * Len;');
  L('    End;');
  L('  End;');
  L('End;');
  L('Procedure P4PutVal(B : P4PBytes; O : LongInt; Var V : P4TVal; ST, Len : LongInt);');
  L('Var L, I : LongInt; X, Hi, Lo : Double; D : Array[0..7] Of Byte;');
  L('Begin');
  L('  If Len = 0 Then Exit;');
  L('  Case ST Of');
  L('    1..4 :');
  L('      Begin');
  L('        L := Trunc(V.N);');
  L('        For I := Len - 1 DownTo 0 Do Begin B^[O + I] := L And $FF; L := L Shr 8; End;');
  L('      End;');
  L('    6 :');
  L('      Begin');
  L('        X := V.N;');
  L('        Hi := Int(X / 4294967296.0);');
  L('        If Hi * 4294967296.0 > X Then Hi := Hi - 1;');
  L('        Lo := X - Hi * 4294967296.0;');
  L('        L := Trunc(Hi); P4Put32(B, O, L);');
  L('        If Lo >= 2147483648.0 Then L := Trunc(Lo - 4294967296.0) Else L := Trunc(Lo);');
  L('        P4Put32(B, O + 4, L);');
  L('      End;');
  L('    7 :');
  L('      Begin');
  L('        X := V.N;');
  L('        Move(X, D, 8);');
  L('        For I := 0 To 7 Do B^[O + I] := D[7 - I];');
  L('      End;');
  L('  Else');
  L('    If V.L <> Nil Then');
  L('    Begin');
  L('      If Odd(ST) Then P4Utf8Put(B, O, V.L^.C[0], V.L^.L) Else Move(V.L^.C[0], B^[O], Len);');
  L('    End');
  L('    Else If Odd(ST) Then P4Utf8Put(B, O, V.S^[1], Length(V.S^))');
  L('    Else Move(V.S^[1], B^[O], Len);');
  L('  End;');
  L('End;');
  L('{ enregistrement de N valeurs dans P4Rec ; Skip = colonne codee NULL (alias du rowid) ;');
  L('  LongCol/LongTxt : colonne texte longue (sql de sqlite_master) }');
  L('Procedure P4EncRec(Vals : P4PVals; N, Skip : LongInt; LongCol : LongInt; LongTxt : P4PLong);');
  L('Var ST, LN : Array[0..P4MaxCols + 1] Of LongInt; H, I, O : LongInt; NullV : P4TVal;');
  L('Begin');
  L('  P4RecInit;');
  L('  NullV.T := P4V_NULL; NullV.S := Nil; NullV.L := Nil; NullV.N := 0;');
  L('  H := 0;');
  L('  For I := 0 To N - 1 Do');
  L('  Begin');
  L('    If I = Skip Then Begin ST[I] := 0; LN[I] := 0; End');
  L('    Else If (I = LongCol) And (LongTxt <> Nil) Then');
  L('    Begin');
  L('      LN[I] := P4Utf8Put(Nil, 0, LongTxt^.C[0], LongTxt^.L);');
  L('      ST[I] := 13 + 2 * LN[I];');
  L('    End');
  L('    Else ST[I] := P4SerType(Vals^[I], LN[I]);');
  L('    H := H + P4VarLen(ST[I]);');
  L('  End;');
  L('  If H + 1 < 128 Then H := H + 1 Else H := H + 2;');
  L('  O := P4PutVar(P4Rec, 0, H);');
  L('  For I := 0 To N - 1 Do O := O + P4PutVar(P4Rec, O, ST[I]);');
  L('  For I := 0 To N - 1 Do');
  L('  Begin');
  L('    If (I = LongCol) And (LongTxt <> Nil) Then P4Utf8Put(P4Rec, O, LongTxt^.C[0], LongTxt^.L)');
  L('    Else If I <> Skip Then P4PutVal(P4Rec, O, Vals^[I], ST[I], LN[I]);');
  L('    O := O + LN[I];');
  L('  End;');
  L('  P4RecLen := O;');
  L('  If NullV.T = 0 Then ;');
  L('End;');
  L('Function P4AllocPage : LongInt;');
  L('Var NB : P4PBytes; NC : LongInt;');
  L('Begin');
  L('  If P4FPages >= P4FCap Then');
  L('  Begin');
  L('    NC := P4FCap * 2; If NC < 16 Then NC := 16;');
  L('    GetMem(NB, NC * P4PgSz);');
  L('    If P4FBuf <> Nil Then');
  L('    Begin');
  L('      Move(P4FBuf^, NB^, P4FPages * P4PgSz);');
  L('      FreeMem(P4FBuf, P4FCap * P4PgSz);');
  L('    End;');
  L('    P4FBuf := NB; P4FCap := NC;');
  L('  End;');
  L('  FillChar(P4FBuf^[P4FPages * P4PgSz], P4PgSz, 0);');
  L('  Inc(P4FPages);');
  L('  P4AllocPage := P4FPages;');
  L('End;');
  L('Function P4LocalSize(P : LongInt; Idx : Boolean) : LongInt;');
  L('Var X, M, K, U : LongInt;');
  L('Begin');
  L('  U := P4PgSz;');
  L('  If Idx Then X := ((U - 12) * 64 Div 255) - 23 Else X := U - 35;');
  L('  If P <= X Then Begin P4LocalSize := P; Exit; End;');
  L('  M := ((U - 12) * 32 Div 255) - 23;');
  L('  K := M + ((P - M) Mod (U - 4));');
  L('  If K <= X Then P4LocalSize := K Else P4LocalSize := M;');
  L('End;');
  L('Function P4PutPayload(B : P4PBytes; O : LongInt; Src : P4PBytes; P : LongInt; Idx : Boolean) : LongInt;');
  L('Var L, Rest, Pos_, Pg, Prev, N : LongInt;');
  L('Begin');
  L('  L := P4LocalSize(P, Idx);');
  L('  Move(Src^[0], B^[O], L);');
  L('  If L = P Then Begin P4PutPayload := L; Exit; End;');
  L('  Rest := P - L; Pos_ := L; Prev := 0;');
  L('  While Rest > 0 Do');
  L('  Begin');
  L('    Pg := P4AllocPage;');
  L('    If Prev = 0 Then P4Put32(B, O + L, Pg)');
  L('    Else P4Put32(P4FBuf, (Prev - 1) * P4PgSz, Pg);');
  L('    N := Rest; If N > P4PgSz - 4 Then N := P4PgSz - 4;');
  L('    Move(Src^[Pos_], P4FBuf^[(Pg - 1) * P4PgSz + 4], N);');
  L('    Pos_ := Pos_ + N; Rest := Rest - N; Prev := Pg;');
  L('  End;');
  L('  P4PutPayload := L + 4;');
  L('End;');
  L('Function P4CellSize(P : LongInt; Idx : Boolean) : LongInt;');
  L('Var L : LongInt;');
  L('Begin');
  L('  L := P4LocalSize(P, Idx);');
  L('  If L < P Then L := L + 4;');
  L('  P4CellSize := L;');
  L('End;');
  L('Var');
  L('  P4PgType, P4PgN, P4PgTop, P4PgHdr, P4PgRes : LongInt;');
  L('Procedure P4PgStart(Typ, Hdr : LongInt);');
  L('Begin');
  L('  FillChar(P4PgBuf, P4PgSz, 0);');
  L('  P4PgType := Typ; P4PgN := 0; P4PgTop := P4PgSz; P4PgHdr := Hdr;');
  L('End;');
  L('Function P4PgFits(Sz : LongInt) : Boolean;');
  L('Var HL : LongInt;');
  L('Begin');
  L('  If (P4PgType = 5) Or (P4PgType = 2) Then HL := 12 Else HL := 8;');
  L('  P4PgFits := P4PgHdr + P4PgRes + HL + 2 * (P4PgN + 1) + Sz <= P4PgTop;');
  L('End;');
  L('Function P4PgCell(Sz : LongInt) : LongInt;');
  L('Var HL : LongInt;');
  L('Begin');
  L('  If (P4PgType = 5) Or (P4PgType = 2) Then HL := 12 Else HL := 8;');
  L('  P4PgTop := P4PgTop - Sz;');
  L('  P4Put16(P4PBytes(@P4PgBuf), P4PgHdr + HL + 2 * P4PgN, P4PgTop);');
  L('  Inc(P4PgN);');
  L('  P4PgCell := P4PgTop;');
  L('End;');
  L('Function P4PgFlush(Right, Pg : LongInt) : LongInt;');
  L('Var B : P4PBytes;');
  L('Begin');
  L('  B := P4PBytes(@P4PgBuf);');
End;

Procedure Rt17;
Begin
  L('  B^[P4PgHdr] := P4PgType;');
  L('  P4Put16(B, P4PgHdr + 1, 0);');
  L('  P4Put16(B, P4PgHdr + 3, P4PgN);');
  L('  If P4PgTop >= 65536 Then P4Put16(B, P4PgHdr + 5, 0) Else P4Put16(B, P4PgHdr + 5, P4PgTop);');
  L('  B^[P4PgHdr + 7] := 0;');
  L('  If (P4PgType = 5) Or (P4PgType = 2) Then P4Put32(B, P4PgHdr + 8, Right);');
  L('  If Pg = 0 Then Pg := P4AllocPage;');
  L('  If P4PgHdr > 0 Then Move(P4PgBuf[P4PgHdr], P4FBuf^[(Pg - 1) * P4PgSz + P4PgHdr], P4PgSz - P4PgHdr)');
  L('  Else Move(P4PgBuf, P4FBuf^[(Pg - 1) * P4PgSz], P4PgSz);');
  L('  P4PgFlush := Pg;');
  L('End;');
  L('Type');
  L('  P4TDblArr = Array[0..$FFFFF] Of Double;');
  L('Var');
  L('  P4TLvChild : P4PLongs;   { enfants du niveau courant }');
  L('  P4TCKeys : ^P4TDblArr;   { plus grande cle de chaque enfant }');
  L('  P4TChildN, P4TChildCap : LongInt;');
  L('  P4TLastKey : Double;');
  L('Procedure P4TChildAdd(Pg : LongInt; Key : Double);');
  L('Var NC : LongInt; NP : P4PLongs; NK : ^P4TDblArr;');
  L('Begin');
  L('  If P4TChildN >= P4TChildCap Then');
  L('  Begin');
  L('    NC := P4TChildCap * 2; If NC < 64 Then NC := 64;');
  L('    GetMem(NP, NC * 4); GetMem(NK, NC * 8);');
  L('    If P4TLvChild <> Nil Then');
  L('    Begin');
  L('      Move(P4TLvChild^, NP^, P4TChildN * 4); Move(P4TCKeys^, NK^, P4TChildN * 8);');
  L('      FreeMem(P4TLvChild, P4TChildCap * 4); FreeMem(P4TCKeys, P4TChildCap * 8);');
  L('    End;');
  L('    P4TLvChild := NP; P4TCKeys := NK; P4TChildCap := NC;');
  L('  End;');
  L('  P4TLvChild^[P4TChildN] := Pg; P4TCKeys^[P4TChildN] := Key;');
  L('  Inc(P4TChildN);');
  L('End;');
  L('Procedure P4TChildFree;');
  L('Begin');
  L('  If P4TLvChild <> Nil Then');
  L('  Begin');
  L('    FreeMem(P4TLvChild, P4TChildCap * 4); FreeMem(P4TCKeys, P4TChildCap * 8);');
  L('  End;');
  L('  P4TLvChild := Nil; P4TCKeys := Nil; P4TChildN := 0; P4TChildCap := 0;');
  L('End;');
  L('Procedure P4TLeafBegin(Res : LongInt);');
  L('Begin');
  L('  P4TChildFree;');
  L('  P4PgRes := Res;');
  L('  P4PgStart($0D, 0);');
  L('End;');
  L('Procedure P4TLeafAdd(RowId : Double);');
  L('Var Sz, O, Pg, R : LongInt;');
  L('Begin');
  L('  R := Trunc(RowId);');
  L('  Sz := P4VarLen(P4RecLen) + P4VarLen(R) + P4CellSize(P4RecLen, False);');
  L('  If (P4PgN > 0) And Not P4PgFits(Sz) Then');
  L('  Begin');
  L('    Pg := P4PgFlush(0, 0);');
  L('    P4TChildAdd(Pg, P4TLastKey);');
  L('    P4PgStart($0D, 0);');
  L('  End;');
  L('  O := P4PgCell(Sz);');
  L('  O := O + P4PutVar(P4PBytes(@P4PgBuf), O, P4RecLen);');
  L('  O := O + P4PutVar(P4PBytes(@P4PgBuf), O, R);');
  L('  P4PutPayload(P4PBytes(@P4PgBuf), O, P4Rec, P4RecLen, False);');
  L('  P4TLastKey := RowId;');
  L('End;');
  L('Function P4TLeafEnd(Root1 : Boolean) : LongInt;');
  L('Var Pg, I, J, K, N, Sz, Lim, Hdr : LongInt; Ch : P4PLongs; Ks : ^P4TDblArr;');
  L('Begin');
  L('  If Root1 Then Hdr := 100 Else Hdr := 0;');
  L('  P4PgRes := 0;');
  L('  If P4TChildN = 0 Then');
  L('  Begin');
  L('    If Root1 Then');
  L('    Begin');
  L('      Move(P4PgBuf[0], P4PgBuf[100], 8 + 2 * P4PgN);');
  L('      FillChar(P4PgBuf[0], 100, 0);');
  L('      P4PgHdr := 100;');
  L('      Pg := P4PgFlush(0, 1);');
  L('    End');
  L('    Else Pg := P4PgFlush(0, 0);');
  L('    P4TLeafEnd := Pg; Exit;');
  L('  End;');
  L('  Pg := P4PgFlush(0, 0);');
  L('  P4TChildAdd(Pg, P4TLastKey);');
  L('  While True Do');
  L('  Begin');
  L('    N := P4TChildN;');
  L('    GetMem(Ch, N * 4); GetMem(Ks, N * 8);');
  L('    Move(P4TLvChild^, Ch^, N * 4); Move(P4TCKeys^, Ks^, N * 8);');
  L('    P4TChildN := 0;');
  L('    Sz := 0;');
  L('    For I := 0 To N - 2 Do Sz := Sz + 4 + P4VarLen(Trunc(Ks^[I])) + 2;');
  L('    If Hdr + 12 + Sz <= P4PgSz Then');
  L('    Begin');
  L('      P4PgStart($05, Hdr);');
  L('      For I := 0 To N - 2 Do');
  L('      Begin');
  L('        J := P4PgCell(4 + P4VarLen(Trunc(Ks^[I])));');
  L('        P4Put32(P4PBytes(@P4PgBuf), J, Ch^[I]);');
  L('        P4PutVar(P4PBytes(@P4PgBuf), J + 4, Trunc(Ks^[I]));');
  L('      End;');
  L('      If Root1 Then Pg := P4PgFlush(Ch^[N - 1], 1) Else Pg := P4PgFlush(Ch^[N - 1], 0);');
  L('      FreeMem(Ch, N * 4); FreeMem(Ks, N * 8);');
  L('      P4TChildFree;');
  L('      P4TLeafEnd := Pg; Exit;');
  L('    End;');
  L('    I := 0;');
  L('    While I < N Do');
  L('    Begin');
  L('      J := I; Sz := 12 + 0;');
  L('      While (J < N - 1) And (Sz + 2 + 4 + P4VarLen(Trunc(Ks^[J])) <= P4PgSz) Do');
  L('      Begin');
  L('        Sz := Sz + 2 + 4 + P4VarLen(Trunc(Ks^[J]));');
  L('        Inc(J);');
  L('      End;');
  L('      If (N - (J + 1) = 1) And (J > I + 1) Then Dec(J);');
  L('      P4PgStart($05, 0);');
  L('      For K := I To J - 1 Do');
  L('      Begin');
  L('        Lim := P4PgCell(4 + P4VarLen(Trunc(Ks^[K])));');
  L('        P4Put32(P4PBytes(@P4PgBuf), Lim, Ch^[K]);');
  L('        P4PutVar(P4PBytes(@P4PgBuf), Lim + 4, Trunc(Ks^[K]));');
  L('      End;');
  L('      Pg := P4PgFlush(Ch^[J], 0);');
  L('      P4TChildAdd(Pg, Ks^[J]);');
  L('      I := J + 1;');
  L('    End;');
  L('    FreeMem(Ch, N * 4); FreeMem(Ks, N * 8);');
  L('  End;');
  L('End;');
  L('Var');
  L('  P4IxSt : P4PBytes;');
  L('  P4IxStLen, P4IxStCap : LongInt;');
  L('  P4IxOfs, P4IxLen : P4PLongs;');
  L('  P4IxN, P4IxCap : LongInt;');
  L('Procedure P4IxReset;');
  L('Begin');
  L('  If P4IxSt <> Nil Then FreeMem(P4IxSt, P4IxStCap);');
  L('  If P4IxOfs <> Nil Then Begin FreeMem(P4IxOfs, P4IxCap * 4); FreeMem(P4IxLen, P4IxCap * 4); End;');
  L('  P4IxSt := Nil; P4IxStLen := 0; P4IxStCap := 0;');
  L('  P4IxOfs := Nil; P4IxLen := Nil; P4IxN := 0; P4IxCap := 0;');
  L('End;');
  L('Procedure P4IxAdd;');
  L('Var NB : P4PBytes; NO, NL : P4PLongs; NC : LongInt;');
  L('Begin');
  L('  If P4IxStLen + P4RecLen > P4IxStCap Then');
  L('  Begin');
  L('    NC := P4IxStCap * 2; If NC < 65536 Then NC := 65536;');
  L('    While NC < P4IxStLen + P4RecLen Do NC := NC * 2;');
  L('    GetMem(NB, NC);');
  L('    If P4IxSt <> Nil Then Begin Move(P4IxSt^, NB^, P4IxStLen); FreeMem(P4IxSt, P4IxStCap); End;');
  L('    P4IxSt := NB; P4IxStCap := NC;');
  L('  End;');
  L('  If P4IxN >= P4IxCap Then');
  L('  Begin');
  L('    NC := P4IxCap * 2; If NC < 256 Then NC := 256;');
  L('    GetMem(NO, NC * 4); GetMem(NL, NC * 4);');
  L('    If P4IxOfs <> Nil Then');
  L('    Begin');
  L('      Move(P4IxOfs^, NO^, P4IxN * 4); Move(P4IxLen^, NL^, P4IxN * 4);');
  L('      FreeMem(P4IxOfs, P4IxCap * 4); FreeMem(P4IxLen, P4IxCap * 4);');
  L('    End;');
  L('    P4IxOfs := NO; P4IxLen := NL; P4IxCap := NC;');
  L('  End;');
  L('  Move(P4Rec^, P4IxSt^[P4IxStLen], P4RecLen);');
  L('  P4IxOfs^[P4IxN] := P4IxStLen; P4IxLen^[P4IxN] := P4RecLen;');
  L('  P4IxStLen := P4IxStLen + P4RecLen;');
  L('  Inc(P4IxN);');
  L('End;');
  L('Function P4IxCell(E : LongInt; Interior : Boolean) : LongInt;');
  L('Var Sz : LongInt;');
  L('Begin');
  L('  Sz := P4VarLen(P4IxLen^[E]) + P4CellSize(P4IxLen^[E], True);');
  L('  If Interior Then Sz := Sz + 4;');
  L('  P4IxCell := Sz;');
  L('End;');
  L('Procedure P4IxPutCell(E, Child : LongInt);');
  L('Var O, Sz : LongInt;');
  L('Begin');
  L('  Sz := P4IxCell(E, Child <> 0);');
  L('  O := P4PgCell(Sz);');
  L('  If Child <> 0 Then Begin P4Put32(P4PBytes(@P4PgBuf), O, Child); O := O + 4; End;');
  L('  O := O + P4PutVar(P4PBytes(@P4PgBuf), O, P4IxLen^[E]);');
  L('  P4PutPayload(P4PBytes(@P4PgBuf), O, P4PBytes(@P4IxSt^[P4IxOfs^[E]]), P4IxLen^[E], True);');
  L('End;');
  L('Function P4IxBuild : LongInt;');
  L('Var Ch, Dv, Ch2, Dv2 : P4PLongs; NCh, NDv, NCh2, NDv2, I, J, K, Used, Pg : LongInt;');
  L('Begin');
  L('  P4PgRes := 0;');
  L('  If P4IxN = 0 Then');
  L('  Begin');
  L('    P4PgStart($0A, 0);');
  L('    P4IxBuild := P4PgFlush(0, 0); Exit;');
  L('  End;');
  L('  GetMem(Ch, (P4IxN + 1) * 4); GetMem(Dv, (P4IxN + 1) * 4);');
  L('  NCh := 0; NDv := 0;');
  L('  I := 0;');
  L('  While I < P4IxN Do');
  L('  Begin');
  L('    J := I; Used := 8;');
  L('    While (J < P4IxN) And (Used + 2 + P4IxCell(J, False) <= P4PgSz) Do');
  L('    Begin');
  L('      Used := Used + 2 + P4IxCell(J, False);');
  L('      Inc(J);');
  L('    End;');
  L('    If J = I Then J := I + 1;');
  L('    If (J = P4IxN - 1) And (J - 1 > I) Then Dec(J);');
  L('    P4PgStart($0A, 0);');
  L('    For K := I To J - 1 Do P4IxPutCell(K, 0);');
  L('    Ch^[NCh] := P4PgFlush(0, 0); Inc(NCh);');
  L('    If J < P4IxN Then Begin Dv^[NDv] := J; Inc(NDv); I := J + 1; End Else I := P4IxN;');
  L('  End;');
  L('  GetMem(Ch2, (NCh + 1) * 4); GetMem(Dv2, (NCh + 1) * 4);');
  L('  While NCh > 1 Do');
  L('  Begin');
  L('    NCh2 := 0; NDv2 := 0;');
  L('    I := 0;');
  L('    While I < NCh Do');
  L('    Begin');
  L('      J := I; Used := 12;');
  L('      While (J < NCh - 1) And (Used + 2 + P4IxCell(Dv^[J], True) <= P4PgSz) Do');
  L('      Begin');
  L('        Used := Used + 2 + P4IxCell(Dv^[J], True);');
  L('        Inc(J);');
  L('      End;');
  L('      If (J = I) And (J < NCh - 1) Then J := I + 1;');
  L('      If (NCh - (J + 1) = 1) And (J - 1 > I) Then Dec(J);');
  L('      P4PgStart($02, 0);');
  L('      For K := I To J - 1 Do P4IxPutCell(Dv^[K], Ch^[K]);');
  L('      Pg := P4PgFlush(Ch^[J], 0);');
  L('      Ch2^[NCh2] := Pg; Inc(NCh2);');
  L('      If J < NCh - 1 Then Begin Dv2^[NDv2] := Dv^[J]; Inc(NDv2); End;');
  L('      I := J + 1;');
  L('    End;');
  L('    Move(Ch2^, Ch^, NCh2 * 4); Move(Dv2^, Dv^, NDv2 * 4);');
  L('    NCh := NCh2; NDv := NDv2;');
  L('  End;');
  L('  P4IxBuild := Ch^[0];');
  L('  FreeMem(Ch, (P4IxN + 1) * 4); FreeMem(Dv, (P4IxN + 1) * 4);');
  L('  FreeMem(Ch2, (P4IxN + 1) * 4); FreeMem(Dv2, (P4IxN + 1) * 4);');
  L('End;');
  L('Function P4IdxCls(Var V : P4TVal) : LongInt;');
  L('Begin');
  L('  Case V.T Of');
  L('    P4V_NULL : P4IdxCls := 0;');
  L('    P4V_INT, P4V_REAL : P4IdxCls := 1;');
  L('    P4V_TEXT : P4IdxCls := 2;');
  L('  Else');
  L('    P4IdxCls := 3;');
End;

Procedure Rt18;
Begin
  L('  End;');
  L('End;');
  L('Function P4IdxValCmp(Var A, B : P4TVal) : LongInt;');
  L('Var CA, CB : LongInt; SA, SB : String;');
  L('Begin');
  L('  CA := P4IdxCls(A); CB := P4IdxCls(B);');
  L('  If CA <> CB Then Begin If CA < CB Then P4IdxValCmp := -1 Else P4IdxValCmp := 1; Exit; End;');
  L('  Case CA Of');
  L('    0 : P4IdxValCmp := 0;');
  L('    1 : If A.N < B.N Then P4IdxValCmp := -1 Else If A.N > B.N Then P4IdxValCmp := 1 Else P4IdxValCmp := 0;');
  L('    2 :');
  L('      Begin');
  L('        SA := P4ToUtf8(A.S^); SB := P4ToUtf8(B.S^);');
  L('        If SA < SB Then P4IdxValCmp := -1 Else If SA > SB Then P4IdxValCmp := 1 Else P4IdxValCmp := 0;');
  L('      End;');
  L('  Else');
  L('    If A.S^ < B.S^ Then P4IdxValCmp := -1 Else If A.S^ > B.S^ Then P4IdxValCmp := 1 Else P4IdxValCmp := 0;');
  L('  End;');
  L('End;');
  L('Const P4MaxMaster = 256;');
  L('Var');
  L('  P4MType : Array[1..P4MaxMaster] Of String[8];');
  L('  P4MName, P4MTbl : Array[1..P4MaxMaster] Of String[80];');
  L('  P4MRoot : Array[1..P4MaxMaster] Of LongInt;');
  L('  P4MSql : Array[1..P4MaxMaster] Of P4PLong;');
  L('  P4MN : LongInt;');
  L('Procedure P4MAdd(Ty, Nm, Tb : String; Root : LongInt; Sql : P4PLong);');
  L('Begin');
  L('  If P4MN >= P4MaxMaster Then Exit;');
  L('  Inc(P4MN);');
  L('  P4MType[P4MN] := Ty; P4MName[P4MN] := Nm; P4MTbl[P4MN] := Tb; P4MRoot[P4MN] := Root; P4MSql[P4MN] := Sql;');
  L('End;');
  L('Function P4BuildIndex(T : P4PTabDb; Cols : String) : LongInt;');
  L('Var Idx : P4PLongs; I, K : LongInt; Row : P4PVals; Key : Array[0..16] Of P4TVal;');
  L('Begin');
  L('  P4IxReset;');
  L('  GetMem(Idx, (T^.NRows + 1) * 4);');
  L('  For I := 0 To T^.NRows - 1 Do Idx^[I] := I;');
  L('  P4SortMode := 3; P4SortTab := T; P4SortCols := Cols;');
  L('  P4SortIdx(Idx, T^.NRows);');
  L('  For I := 0 To T^.NRows - 1 Do');
  L('  Begin');
  L('    Row := T^.Rows^[Idx^[I]];');
  L('    For K := 1 To Length(Cols) Do Key[K - 1] := Row^[Ord(Cols[K]) - 1];');
  L('    Key[Length(Cols)] := Row^[T^.NCol];');
  L('    P4EncRec(P4PVals(@Key), Length(Cols) + 1, -1, -1, Nil);');
  L('    P4IxAdd;');
  L('  End;');
  L('  FreeMem(Idx, (T^.NRows + 1) * 4);');
  L('  P4BuildIndex := P4IxBuild;');
  L('  P4IxReset;');
  L('End;');
  L('Function P4DbWrite : Boolean;');
  L('Var I, J, K, N, Root : LongInt; T : P4PTabDb; Idx : P4PLongs; F : File; Vals : Array[0..4] Of P4TVal;');
  L('    NmS : String;');
  L('Begin');
  L('  P4DbWrite := False;');
  L('  P4RecInit;');
  L('  If P4FBuf <> Nil Then FreeMem(P4FBuf, P4FCap * P4PgSz);');
  L('  P4FBuf := Nil; P4FPages := 0; P4FCap := 0;');
  L('  P4AllocPage;      { page 1 : sqlite_master }');
  L('  P4MN := 0;');
  L('  For I := 1 To P4DbNTab Do');
  L('  Begin');
  L('    T := P4DbTab[I];');
  L('    GetMem(Idx, (T^.NRows + 1) * 4);');
  L('    For J := 0 To T^.NRows - 1 Do Idx^[J] := J;');
  L('    P4SortMode := 4; P4SortTab := T;');
  L('    P4SortIdx(Idx, T^.NRows);');
  L('    P4TLeafBegin(0);');
  L('    For J := 0 To T^.NRows - 1 Do');
  L('    Begin');
  L('      P4EncRec(T^.Rows^[Idx^[J]], T^.NCol, T^.RowIdCol, -1, Nil);');
  L('      P4TLeafAdd(P4PVals(T^.Rows^[Idx^[J]])^[T^.NCol].N);');
  L('    End;');
  L('    Root := P4TLeafEnd(False);');
  L('    FreeMem(Idx, (T^.NRows + 1) * 4);');
  L('    P4MAdd(''table'', T^.Name, T^.Name, Root, T^.Sql);');
  L('    For K := 1 To T^.NUniq Do');
  L('    Begin');
  L('      Root := P4BuildIndex(T, T^.Uniq[K]);');
  L('      P4MAdd(''index'', ''sqlite_autoindex_'' + T^.Name + ''_'' + P4IntStr(K), T^.Name, Root, Nil);');
  L('    End;');
  L('  End;');
  L('  For I := 1 To P4DbNIdx Do');
  L('    If P4DbIdx[I].Kind = ''index'' Then');
  L('    Begin');
  L('      T := P4DbFind(P4DbIdx[I].Tab);');
  L('      If T = Nil Then Continue;');
  L('      Root := P4BuildIndex(T, P4DbIdx[I].Cols);');
  L('      P4MAdd(''index'', P4DbIdx[I].Name, T^.Name, Root, P4DbIdx[I].Sql);');
  L('    End;');
  L('  For I := 1 To P4DbNIdx Do');
  L('    If P4DbIdx[I].Kind <> ''index'' Then P4MAdd(P4DbIdx[I].Kind, P4DbIdx[I].Name, P4DbIdx[I].Tab, 0, P4DbIdx[I].Sql);');
  L('  P4TLeafBegin(100);');
  L('  For I := 1 To P4MN Do');
  L('  Begin');
  L('    For J := 0 To 4 Do Begin Vals[J].T := P4V_NULL; Vals[J].S := Nil; Vals[J].L := Nil; Vals[J].N := 0; End;');
  L('    P4ValSetText(Vals[0], P4MType[I]);');
  L('    P4ValSetText(Vals[1], P4MName[I]);');
  L('    P4ValSetText(Vals[2], P4MTbl[I]);');
  L('    P4ValSetNum(Vals[3], P4MRoot[I], True);');
  L('    P4EncRec(P4PVals(@Vals), 5, -1, 4, P4MSql[I]);');
  L('    For J := 0 To 4 Do P4ValClear(Vals[J]);');
  L('    P4TLeafAdd(I);');
  L('  End;');
  L('  P4TLeafEnd(True);');
  L('  Inc(P4DbCookie);');
  L('  NmS := ''SQLite format 3'';');
  L('  Move(NmS[1], P4FBuf^[0], 15); P4FBuf^[15] := 0;');
  L('  P4Put16(P4FBuf, 16, P4PgSz);');
  L('  P4FBuf^[18] := 1; P4FBuf^[19] := 1; P4FBuf^[20] := 0;');
  L('  P4FBuf^[21] := 64; P4FBuf^[22] := 32; P4FBuf^[23] := 32;');
  L('  P4Put32(P4FBuf, 24, P4DbCookie);');
  L('  P4Put32(P4FBuf, 28, P4FPages);');
  L('  P4Put32(P4FBuf, 32, 0); P4Put32(P4FBuf, 36, 0);');
  L('  P4Put32(P4FBuf, 40, P4DbCookie);');
  L('  P4Put32(P4FBuf, 44, 4);');
  L('  P4Put32(P4FBuf, 48, 0); P4Put32(P4FBuf, 52, 0);');
  L('  P4Put32(P4FBuf, 56, 1);');
  L('  P4Put32(P4FBuf, 60, 0); P4Put32(P4FBuf, 64, 0); P4Put32(P4FBuf, 68, 0);');
  L('  For I := 72 To 91 Do P4FBuf^[I] := 0;');
  L('  P4Put32(P4FBuf, 92, P4DbCookie);');
  L('  P4Put32(P4FBuf, 96, 3045000);');
  L('  Assign(F, P4DbFile);');
  L('  {$I-} Rewrite(F, 1); {$I+}');
  L('  If IOResult <> 0 Then Begin P4DbErr := ''impossible d''''''''ecrire '' + P4DbFile; Exit; End;');
  L('  N := P4FPages * P4PgSz; K := 0;');
  L('  While K < N Do');
  L('  Begin');
  L('    J := N - K; If J > 32768 Then J := 32768;');
  L('    BlockWrite(F, P4FBuf^[K], J);');
  L('    K := K + J;');
  L('  End;');
  L('  Close(F);');
  L('  FreeMem(P4FBuf, P4FCap * P4PgSz);');
  L('  P4FBuf := Nil; P4FPages := 0; P4FCap := 0;');
  L('  P4DbDirty := False;');
  L('  P4DbWrite := True;');
  L('End;');
  L('Var');
  L('  P4RBuf : P4PBytes;');
  L('  P4RSize : LongInt;');
  L('  P4RMode : LongInt;        { 0 = sqlite_master, 1 = table }');
  L('  P4RTab : P4PTabDb;');
  L('  P4RBad : Boolean;');
  L('Function P4ReadPayload(O, P : LongInt; Idx : Boolean) : Boolean;');
  L('Var X, M, K, L, Pg, N, Pos_, Guard : LongInt;');
  L('Begin');
  L('  P4ReadPayload := False;');
  L('  If (P < 0) Or (P > P4RecMax) Then Exit;');
  L('  If Idx Then X := ((P4FU - 12) * 64 Div 255) - 23 Else X := P4FU - 35;');
  L('  If P <= X Then L := P');
  L('  Else');
  L('  Begin');
  L('    M := ((P4FU - 12) * 32 Div 255) - 23;');
  L('    K := M + ((P - M) Mod (P4FU - 4));');
  L('    If K <= X Then L := K Else L := M;');
  L('  End;');
  L('  If O + L > P4RSize Then Exit;');
  L('  Move(P4RBuf^[O], P4Rec^[0], L);');
  L('  Pos_ := L;');
  L('  If L < P Then');
  L('  Begin');
  L('    Pg := P4Get32(P4RBuf, O + L);');
  L('    Guard := 0;');
  L('    While (Pos_ < P) And (Pg > 0) Do');
  L('    Begin');
  L('      If (Pg - 1) * P4FPgSize + 4 >= P4RSize Then Exit;');
  L('      Inc(Guard); If Guard > 100000 Then Exit;');
  L('      N := P - Pos_; If N > P4FU - 4 Then N := P4FU - 4;');
  L('      Move(P4RBuf^[(Pg - 1) * P4FPgSize + 4], P4Rec^[Pos_], N);');
  L('      Pos_ := Pos_ + N;');
  L('      Pg := P4Get32(P4RBuf, (Pg - 1) * P4FPgSize);');
  L('    End;');
  L('  End;');
  L('  P4RecLen := P;');
  L('  P4ReadPayload := Pos_ >= P;');
  L('End;');
  L('Function P4DecRec(Vals : P4PVals; MaxN, LongCol : LongInt; Var LongOut : P4PLong) : LongInt;');
  L('Var HS, O, D, I, ST, Len, K : LongInt; X : Double; B : Array[0..7] Of Byte; L : LongInt;');
  L('    S : String; P : P4PLong;');
  L('Begin');
  L('  O := 0;');
  L('  HS := Trunc(P4GetVar(P4Rec, O));');
  L('  D := HS; I := 0;');
  L('  While (O < HS) And (I < MaxN) Do');
  L('  Begin');
  L('    ST := Trunc(P4GetVar(P4Rec, O));');
  L('    Vals^[I].T := P4V_NULL; Vals^[I].S := Nil; Vals^[I].L := Nil; Vals^[I].N := 0;');
  L('    Case ST Of');
  L('      0 : Len := 0;');
  L('      1..4, 6 :');
  L('        Begin');
  L('          If ST = 6 Then Len := 8 Else Len := ST;');
  L('          If ST = 6 Then');
  L('          Begin');
  L('            X := P4Get32(P4Rec, D) * 4294967296.0;');
  L('            L := P4Get32(P4Rec, D + 4);');
  L('            If L < 0 Then X := X + L + 4294967296.0 Else X := X + L;');
  L('          End');
  L('          Else');
  L('          Begin');
  L('            L := 0;');
  L('            For K := 0 To Len - 1 Do L := (L Shl 8) Or P4Rec^[D + K];');
  L('            If (Len < 4) And ((P4Rec^[D] And $80) <> 0) Then L := L - (LongInt(1) Shl (8 * Len));');
  L('            X := L;');
  L('          End;');
  L('          P4ValSetNum(Vals^[I], X, True);');
  L('        End;');
  L('      5 :');
  L('        Begin');
  L('          Len := 6;');
  L('          X := 0;');
  L('          For K := 0 To 5 Do X := X * 256 + P4Rec^[D + K];');
  L('          If (P4Rec^[D] And $80) <> 0 Then X := X - 281474976710656.0;');
  L('          P4ValSetNum(Vals^[I], X, True);');
  L('        End;');
  L('      7 :');
  L('        Begin');
  L('          Len := 8;');
  L('          For K := 0 To 7 Do B[7 - K] := P4Rec^[D + K];');
  L('          Move(B, X, 8);');
  L('          P4ValSetNum(Vals^[I], X, False);');
  L('        End;');
  L('      8, 9 : Begin Len := 0; P4ValSetNum(Vals^[I], ST - 8, True); End;');
  L('    Else');
  L('      Begin');
  L('        If Odd(ST) Then Len := (ST - 13) Div 2 Else Len := (ST - 12) Div 2;');
  L('        If Odd(ST) And (I = LongCol) Then LongOut := P4Utf8Long(P4Rec, D, Len)');
  L('        Else If Odd(ST) Then P4ValSetLong(Vals^[I], P4Utf8Long(P4Rec, D, Len), False)');
  L('        Else P4ValSetLong(Vals^[I], P4NewLong(P4Rec^[D], Len), True);');
  L('      End;');
  L('    End;');
  L('    D := D + Len;');
  L('    Inc(I);');
  L('  End;');
  L('  P4DecRec := I;');
  L('End;');
  L('Procedure P4LoadCell(RowId : Double);');
  L('Var Vals : Array[0..4] Of P4TVal; N, I : LongInt; Sql : P4PLong; Row : P4PVals;');
  L('Begin');
  L('  If P4RMode = 0 Then');
  L('  Begin');
  L('    Sql := Nil;');
  L('    N := P4DecRec(P4PVals(@Vals), 5, 4, Sql);');
  L('    If (N >= 4) And (P4MN < P4MaxMaster) Then');
  L('    Begin');
  L('      Inc(P4MN);');
  L('      P4MType[P4MN] := P4ValStr(Vals[0]);');
End;

Procedure Rt19;
Begin
  L('      P4MName[P4MN] := P4ValStr(Vals[1]);');
  L('      P4MTbl[P4MN] := P4ValStr(Vals[2]);');
  L('      P4MRoot[P4MN] := Trunc(P4ValNum(Vals[3]));');
  L('      P4MSql[P4MN] := Sql;');
  L('    End');
  L('    Else P4FreeLong(Sql);');
  L('    For I := 0 To 4 Do If I < N Then P4ValClear(Vals[I]);');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    Row := P4TabNewRow(P4RTab);');
  L('    Sql := Nil;');
  L('    N := P4DecRec(Row, P4RTab^.NCol, -1, Sql);');
  L('    For I := N To P4RTab^.NCol - 1 Do P4ColDefault(P4RTab, I, Row^[I]);');
  L('    P4ValSetNum(Row^[P4RTab^.NCol], RowId, True);');
  L('    If P4RTab^.RowIdCol >= 0 Then P4ValSetNum(Row^[P4RTab^.RowIdCol], RowId, True);');
  L('    If RowId >= P4RTab^.NextRowId Then P4RTab^.NextRowId := RowId + 1;');
  L('  End;');
  L('End;');
  L('Procedure P4WalkTable(Pg, Depth : LongInt);');
  L('Var Base, H, Typ, NC, I, O, P : LongInt; RowId : Double;');
  L('Begin');
  L('  If P4RBad Then Exit;');
  L('  If (Pg < 1) Or (Depth > 40) Or ((Pg - 1) * P4FPgSize >= P4RSize) Then Begin P4RBad := True; Exit; End;');
  L('  Base := (Pg - 1) * P4FPgSize;');
  L('  If Pg = 1 Then H := 100 Else H := 0;');
  L('  Typ := P4RBuf^[Base + H];');
  L('  NC := P4Get16(P4RBuf, Base + H + 3);');
  L('  If Typ = $0D Then');
  L('  Begin');
  L('    For I := 0 To NC - 1 Do');
  L('    Begin');
  L('      O := Base + P4Get16(P4RBuf, Base + H + 8 + 2 * I);');
  L('      P := Trunc(P4GetVar(P4RBuf, O));');
  L('      RowId := P4GetVar(P4RBuf, O);');
  L('      If Not P4ReadPayload(O, P, False) Then Begin P4RBad := True; Exit; End;');
  L('      P4LoadCell(RowId);');
  L('    End;');
  L('  End');
  L('  Else If Typ = $05 Then');
  L('  Begin');
  L('    For I := 0 To NC - 1 Do');
  L('    Begin');
  L('      O := Base + P4Get16(P4RBuf, Base + H + 12 + 2 * I);');
  L('      P4WalkTable(P4Get32(P4RBuf, O), Depth + 1);');
  L('    End;');
  L('    P4WalkTable(P4Get32(P4RBuf, Base + H + 8), Depth + 1);');
  L('  End');
  L('  Else P4RBad := True;');
  L('End;');
  L('Procedure P4LexLong(P : P4PLong);');
  L('Begin');
  L('  If Not P4Lex(P) Then P4SqlError(''texte SQL non termin''#130);');
  L('End;');
  L('Function P4DbLoad : Boolean;');
  L('Var F : File; I, J, N : LongInt; Hd : String; T : P4PTabDb; Sv : P4PLong; Uq : Boolean;');
  L('Begin');
  L('  P4DbLoad := False;');
  L('  P4DbClose;');
  L('  P4RecInit;');
  L('  P4DbCookie := 0;');
  L('  Assign(F, P4DbFile);');
  L('  {$I-} Reset(F, 1); {$I+}');
  L('  If IOResult <> 0 Then');
  L('  Begin');
  L('    P4DbOpen := True; P4DbLoad := True; Exit;');
  L('  End;');
  L('  P4RSize := FileSize(F);');
  L('  If P4RSize = 0 Then Begin Close(F); P4DbOpen := True; P4DbLoad := True; Exit; End;');
  L('  If P4RSize < 512 Then Begin Close(F); P4DbErr := ''fichier SQLite invalide''; Exit; End;');
  L('  GetMem(P4RBuf, P4RSize + 16);');
  L('  I := 0;');
  L('  While I < P4RSize Do');
  L('  Begin');
  L('    J := P4RSize - I; If J > 32768 Then J := 32768;');
  L('    BlockRead(F, P4RBuf^[I], J);');
  L('    I := I + J;');
  L('  End;');
  L('  Close(F);');
  L('  Hd[0] := #15; Move(P4RBuf^[0], Hd[1], 15);');
  L('  If Hd <> ''SQLite format 3'' Then');
  L('  Begin');
  L('    FreeMem(P4RBuf, P4RSize + 16);');
  L('    P4DbErr := P4DbFile + '' n''''est pas une base SQLite''; Exit;');
  L('  End;');
  L('  P4FPgSize := P4Get16(P4RBuf, 16);');
  L('  If P4FPgSize = 1 Then P4FPgSize := 65536;');
  L('  P4FU := P4FPgSize - P4RBuf^[20];');
  L('  P4DbCookie := P4Get32(P4RBuf, 40);');
  L('  If (P4Get32(P4RBuf, 56) > 1) Then');
  L('  Begin');
  L('    FreeMem(P4RBuf, P4RSize + 16);');
  L('    P4DbErr := ''base SQLite en UTF-16 non prise en charge''; Exit;');
  L('  End;');
  L('  P4RBad := False;');
  L('  P4MN := 0; P4RMode := 0;');
  L('  P4WalkTable(1, 0);');
  L('  P4SqlFail := False;');
  L('  For J := 1 To 2 Do');
  L('    For I := 1 To P4MN Do');
  L('    Begin');
  L('      If P4RBad Or P4SqlFail Then Break;');
  L('      If P4MSql[I] = Nil Then Continue;');
  L('      If (J = 1) <> (P4MType[I] = ''table'') Then Continue;');
  L('      P4LexLong(P4MSql[I]);');
  L('      If P4SqlFail Then Break;');
  L('      P4TP := 0;');
  L('      P4TokAccept(''CREATE'');');
  L('      If P4TokAccept(''TEMP'') Or P4TokAccept(''TEMPORARY'') Then ;');
  L('      If P4TokAccept(''TABLE'') Then');
  L('      Begin');
  L('        T := P4CreateTable(True);');
  L('        If T <> Nil Then');
  L('        Begin');
  L('          P4RTab := T; P4RMode := 1;');
  L('          P4WalkTable(P4MRoot[I], 0);');
  L('        End;');
  L('      End');
  L('      Else');
  L('      Begin');
  L('        Uq := P4TokAccept(''UNIQUE'');');
  L('        Sv := P4MSql[I];');
  L('        If P4TokAccept(''INDEX'') Then P4CreateOther(''index'', Uq, True, 0)');
  L('        Else If P4TokAccept(''VIEW'') Then P4CreateOther(''view'', False, True, 0)');
  L('        Else If P4TokAccept(''TRIGGER'') Then P4CreateOther(''trigger'', False, True, 0)');
  L('        Else If P4TokAccept(''VIRTUAL'') Then P4SqlError(''tables virtuelles non prises en charge'');');
  L('        If Sv = Nil Then ;');
  L('      End;');
  L('    End;');
  L('  For I := 1 To P4MN Do P4FreeLong(P4MSql[I]);');
  L('  N := P4MN; P4MN := 0;');
  L('  FreeMem(P4RBuf, P4RSize + 16); P4RBuf := Nil;');
  L('  P4LexFree;');
  L('  If P4RBad Then Begin P4DbErr := ''fichier SQLite endommag''#130; P4DbClose; Exit; End;');
  L('  If P4SqlFail Then Begin P4DbClose; Exit; End;');
  L('  P4DbOpen := True; P4DbDirty := False;');
  L('  P4DbLoad := True;');
  L('  If N = 0 Then ;');
  L('End;');
  L('Function P4DbExec(P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Var U : String; A, Mode : LongInt; Uq : Boolean; R2 : P4TResult;');
  L('Begin');
  L('  P4SqlFail := False; P4DbErr := ''''; Mode := 0;');
  L('  P4ResInit(R);');
  L('  P4LexLong(P);');
  L('  While Not P4SqlFail And (P4TokK[P4TP] <> P4TK_END) Do');
  L('  Begin');
  L('    If P4TokAccept('';'') Then Continue;');
  L('    P4ResetNodes;');
  L('    A := P4TP;');
  L('    U := P4TokU; Inc(P4TP);');
  L('    If U = ''SELECT'' Then');
  L('    Begin');
  L('      P4ResFree(R); P4ExecSelect(R2);');
  L('      R.NCol := R2.NCol; R.Col := R2.Col; R.Rows := R2.Rows; R.NRows := R2.NRows; R.Cap := R2.Cap;');
  L('      If P4TokIs(''UNION'') Or P4TokIs(''EXCEPT'') Or P4TokIs(''INTERSECT'') Then P4SqlError(''UNION/EXCEPT/INTERSECT non pris en charge'');');
  L('    End');
  L('    Else If U = ''INSERT'' Then P4ExecInsert(0, R)');
  L('    Else If U = ''REPLACE'' Then Begin Dec(P4TP); P4ExecInsert(1, R); End');
  L('    Else If U = ''UPDATE'' Then P4ExecUpdate(R)');
  L('    Else If U = ''DELETE'' Then P4ExecDelete(R)');
  L('    Else If U = ''CREATE'' Then');
  L('    Begin');
  L('      If P4TokAccept(''TEMP'') Or P4TokAccept(''TEMPORARY'') Then ;');
  L('      Uq := P4TokAccept(''UNIQUE'');');
  L('      If P4TokAccept(''TABLE'') Then P4CreateTable(False)');
  L('      Else If P4TokAccept(''INDEX'') Then P4CreateOther(''index'', Uq, False, A)');
  L('      Else If P4TokAccept(''VIEW'') Then P4CreateOther(''view'', False, False, A)');
  L('      Else If P4TokAccept(''TRIGGER'') Then P4CreateOther(''trigger'', False, False, A)');
  L('      Else P4SqlError(''CREATE : TABLE, INDEX, VIEW ou TRIGGER attendu'');');
  L('    End');
  L('    Else If U = ''DROP'' Then P4Drop');
  L('    Else If U = ''ALTER'' Then P4ExecAlter');
  L('    Else If (U = ''BEGIN'') Or (U = ''SAVEPOINT'') Or (U = ''RELEASE'') Or (U = ''PRAGMA'') Or (U = ''VACUUM'') Or');
  L('            (U = ''ANALYZE'') Or (U = ''REINDEX'') Then P4TP := P4StmtEnd');
  L('    Else If (U = ''COMMIT'') Or (U = ''END'') Then');
  L('    Begin');
  L('      P4TP := P4StmtEnd;');
  L('      If P4DbDirty Then If Not P4DbWrite Then P4SqlFail := True;');
  L('    End');
  L('    Else If U = ''ROLLBACK'' Then');
  L('    Begin');
  L('      P4TP := P4StmtEnd;');
  L('      Mode := P4TP;');
  L('      If Not P4DbLoad Then P4SqlFail := True;');
  L('      Break;');
  L('    End');
  L('    Else P4SqlError(''instruction SQL inconnue : '' + U);');
  L('    If Not P4SqlFail And Not (P4TokIs('';'') Or (P4TokK[P4TP] = P4TK_END)) Then');
  L('      P4SqlError(''fin d''''instruction attendue pr''#138''s de '' + P4TokText);');
  L('  End;');
  L('  P4ResetNodes;');
  L('  P4LexFree;');
  L('  P4DbExec := Not P4SqlFail;');
  L('  If Mode = 0 Then ;');
  L('End;');
  L('Function P4DbConnect(Name : String) : Boolean;');
  L('Begin');
  L('  If P4DbOpen Then P4DbClose;');
  L('  P4DbFile := Name;');
  L('  P4DbConnect := P4DbLoad;');
  L('End;');
  L('Function P4DbCommit : Boolean;');
  L('Begin');
  L('  P4DbCommit := True;');
  L('  If P4DbOpen And P4DbDirty Then P4DbCommit := P4DbWrite;');
  L('End;');
  L('Const');
  L('  P4MaxPar = 64; P4MaxConn = 8; P4MaxQ = 32; P4MaxFM = 64; P4MaxLocks = 64; P4MaxArgs = 64;');
  L('Type');
  L('  P4TPar = Record');
  L('    Name : String[32];');
  L('    Lbl : String[40];');
  L('    Kind, Size, Dec : LongInt;');
  L('    P : Pointer;');
  L('    IsSel, Req, IsChk : Boolean;');
  L('    Def : String[80];');
  L('    Edit, Edit2 : String;');
  L('  End;');
  L('  P4PSelOpt = ^P4TSelOpt;');
  L('  P4TConn = Record');
  L('    Driver : LongInt;');
  L('    Name : String[32];');
  L('    Info : String;');
  L('    Open : Boolean;');
  L('    Sock : LongInt;');
  L('    Host : String[80];');
  L('    Port : LongInt;');
  L('    User, Pass, Db : String[64];');
  L('  End;');
  L('  P4TFMProc = Procedure;');
  L('  P4TFM = Record');
  L('    Name : String[40];');
  L('    Proc : P4TFMProc;');
  L('    Remote : Boolean;');
  L('  End;');
  L('Var');
  L('  P4Pars : Array[1..P4MaxPar] Of P4TPar;');
  L('  P4NPars : LongInt;');
  L('  P4Conns : Array[1..P4MaxConn] Of P4TConn;');
  L('  P4NConns, P4CurConn : LongInt;');
  L('  P4Q : Array[1..P4MaxQ] Of P4TResult;');
  L('  P4QUsed : Array[1..P4MaxQ] Of Boolean;');
  L('  P4QPos : Array[1..P4MaxQ] Of LongInt;');
  L('  P4LastRes : P4TResult;');
  L('  P4TxDepth, P4TryDepth : LongInt;');
  L('  P4Batch, P4HasSelScreen, P4Quit, P4ShowDdl : Boolean;');
  L('  P4DdlDialect : LongInt;');
  L('  P4SqlLimitN : LongInt;');
  L('  P4ArgN : LongInt;');
End;

Procedure Rt20;
Begin
  L('  P4ArgK, P4ArgV : Array[1..P4MaxArgs] Of String[80];');
  L('  P4FMs : Array[1..P4MaxFM] Of P4TFM;');
  L('  P4NFMs : LongInt;');
  L('  P4ParN : LongInt;');
  L('  P4ParK : Array[1..P4MaxArgs] Of String[32];');
  L('  P4ParV : Array[1..P4MaxArgs] Of String;');
  L('  P4Locks : Array[1..P4MaxLocks] Of String[80];');
  L('  P4NLocks : LongInt;');
  L('  P4LockDir : String;');
  L('  P4JobName : String[40];');
  L('  P4RfcPort : LongInt;');
  L('  P4SqlErrMsg : String;');
  L('  P4AuthFile : String;');
  L('  P4SelErr : String;      { message d''erreur reaffiche sur l''ecran de selection }');
  L('  P4CatchErr : Boolean;   { MESSAGE ERROR intercepte (ecran de selection : ON VALIDATE) }');
  L('{$IFDEF OS2PC}');
  L('Function DosSleep(Ms : LongInt) : LongInt; External ''DOSCALLS'';');
  L('{$ENDIF}');
  L('Procedure P4Sleep(Ms : LongInt);');
  L('Begin');
  L('  {$IFDEF OS2PC}');
  L('  DosSleep(Ms);');
  L('  {$ELSE}');
  L('  Delay(Ms);');
  L('  {$ENDIF}');
  L('End;');
  L('Function P4Lo(S : String) : String;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do');
  L('    If (S[I] >= ''A'') And (S[I] <= ''Z'') Then S[I] := Chr(Ord(S[I]) + 32);');
  L('  P4Lo := S;');
  L('End;');
  L('Function P4Arg(Name : String; Var V : String) : Boolean;');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4Arg := False;');
  L('  Name := P4Up(Name);');
  L('  For I := 1 To P4ArgN Do');
  L('    If P4ArgK[I] = Name Then Begin V := P4ArgV[I]; P4Arg := True; Exit; End;');
  L('End;');
  L('Function P4Env(Name : String) : String;');
  L('Begin');
  L('  P4Env := GetEnv(Name);');
  L('End;');
  L('Function P4TempDir : String;');
  L('Var S : String;');
  L('Begin');
  L('  S := P4Env(''TMP'');');
  L('  If S = '''' Then S := P4Env(''TEMP'');');
  L('  If S = '''' Then S := ''.'';');
  L('  If (S[Length(S)] = ''\'') Or (S[Length(S)] = ''/'') Then Delete(S, Length(S), 1);');
  L('  P4TempDir := S;');
  L('End;');
  L('Procedure P4ShowMessage(T : Char; S : String);');
  L('Begin');
  L('  If (T = ''E'') And (P4CatchErr Or (P4TryDepth > 0)) Then Exit;');
  L('  Case T Of');
  L('    ''E'' : WriteLn(P4Out, ''Erreur : '', S);');
  L('    ''W'' : WriteLn(P4Out, ''Avertissement : '', S);');
  L('    ''S'' : WriteLn(P4Out, S);');
  L('  Else');
  L('    WriteLn(P4Out, ''Information : '', S);');
  L('  End;');
  L('End;');
  L('Procedure P4Rollback; Forward;');
  L('Procedure P4DequeueAll; Forward;');
  L('{ erreur grave (MESSAGE ERROR, erreur SQL dans une transaction...) : dans une');
  L('  TRANSACTION, l''exception remonte au bloc EXCEPT ; sinon le programme s''arrete');
  L('  apres l''annulation des modifications de la base }');
  L('Procedure P4Throw;');
  L('Begin');
  L('  If (P4TxDepth > 0) Or (P4TryDepth > 0) Or P4CatchErr Then');
  L('  Begin');
  L('    {$IFDEF OS2PC}');
  L('    Raise 1;');
  L('    {$ELSE}');
  L('    Raise TObject.Create;');
  L('    {$ENDIF}');
  L('  End;');
  L('  { exception de classe (CX_...) que rien n''intercepte : la nommer avant l''arret }');
  L('  If Copy(P4Up(Sys.Message), 1, 3) = ''CX_'' Then');
  L('  Begin');
  L('    {$I-} WriteLn(P4Out); WriteLn(P4Out, ''Exception non interceptee : '', Sys.Message); {$I+}');
  L('    If IOResult <> 0 Then ;');
  L('  End;');
  L('  P4Rollback;');
  L('  P4DequeueAll;');
  L('  P4Halt(1);');
  L('End;');
  L('Procedure P4SelInit(Var S : P4TSelOpt; Kind, Size, Dec_ : LongInt);');
  L('Begin');
  L('  S.Kind := Kind; S.Size := Size; S.Dec := Dec_; S.Count := 0;');
  L('End;');
  L('Procedure P4SelAdd(Var S : P4TSelOpt; Sign : Char; Opt, Lo, Hi : String);');
  L('Begin');
  L('  If S.Count >= 16 Then Exit;');
  L('  Inc(S.Count);');
  L('  S.Sign[S.Count] := Sign; S.Opt[S.Count] := Opt;');
  L('  S.Low[S.Count] := Lo; S.High[S.Count] := Hi;');
  L('End;');
  L('{ texte saisi -> criteres : "A*" (motif), "A..M" (intervalle), ">=5", "!X"');
  L('  (exclure), plusieurs criteres separes par des virgules }');
  L('Procedure P4SelParse(Var S : P4TSelOpt; T : String);');
  L('Var P : LongInt; E, Op : String; Sg : Char;');
  L('Begin');
  L('  S.Count := 0;');
  L('  T := T + '','';');
  L('  While T <> '''' Do');
  L('  Begin');
  L('    P := Pos('','', T);');
  L('    E := P4Trim(Copy(T, 1, P - 1));');
  L('    Delete(T, 1, P);');
  L('    If E = '''' Then Continue;');
  L('    Sg := ''I'';');
  L('    If E[1] = ''!'' Then Begin Sg := ''E''; Delete(E, 1, 1); E := P4Trim(E); End;');
  L('    Op := ''EQ'';');
  L('    If Copy(E, 1, 2) = ''>='' Then Begin Op := ''GE''; Delete(E, 1, 2); End');
  L('    Else If Copy(E, 1, 2) = ''<='' Then Begin Op := ''LE''; Delete(E, 1, 2); End');
  L('    Else If Copy(E, 1, 2) = ''<>'' Then Begin Op := ''NE''; Delete(E, 1, 2); End');
  L('    Else If Copy(E, 1, 1) = ''>'' Then Begin Op := ''GT''; Delete(E, 1, 1); End');
  L('    Else If Copy(E, 1, 1) = ''<'' Then Begin Op := ''LT''; Delete(E, 1, 1); End');
  L('    Else If Copy(E, 1, 1) = ''='' Then Begin Op := ''EQ''; Delete(E, 1, 1); End;');
  L('    E := P4Trim(E);');
  L('    P := Pos(''..'', E);');
  L('    If (Op = ''EQ'') And (P > 0) Then');
  L('      P4SelAdd(S, Sg, ''BT'', P4Trim(Copy(E, 1, P - 1)), P4Trim(Copy(E, P + 2, 80)))');
  L('    Else If (Op = ''EQ'') And ((Pos(''*'', E) > 0) Or (Pos(''+'', E) > 0)) Then');
  L('      P4SelAdd(S, Sg, ''CP'', E, '''')');
  L('    Else');
  L('      P4SelAdd(S, Sg, Op, E, '''');');
  L('  End;');
  L('End;');
  L('Function P4SelText(Var S : P4TSelOpt) : String;');
  L('Var I : LongInt; R, E : String;');
  L('Begin');
  L('  R := '''';');
  L('  For I := 1 To S.Count Do');
  L('  Begin');
  L('    E := '''';');
  L('    If S.Sign[I] = ''E'' Then E := ''!'';');
  L('    If S.Opt[I] = ''BT'' Then E := E + S.Low[I] + ''..'' + S.High[I]');
  L('    Else If S.Opt[I] = ''GE'' Then E := E + ''>='' + S.Low[I]');
  L('    Else If S.Opt[I] = ''LE'' Then E := E + ''<='' + S.Low[I]');
  L('    Else If S.Opt[I] = ''GT'' Then E := E + ''>'' + S.Low[I]');
  L('    Else If S.Opt[I] = ''LT'' Then E := E + ''<'' + S.Low[I]');
  L('    Else If S.Opt[I] = ''NE'' Then E := E + ''<>'' + S.Low[I]');
  L('    Else E := E + S.Low[I];');
  L('    If R <> '''' Then R := R + '', '';');
  L('    R := R + E;');
  L('  End;');
  L('  P4SelText := R;');
  L('End;');
  L('Function P4CpMatch(V, P : String) : Boolean;');
  L('Var I, J, SI, SJ : LongInt;');
  L('Begin');
  L('  I := 1; J := 1; SI := 0; SJ := 0;');
  L('  V := P4Up(V); P := P4Up(P);');
  L('  While I <= Length(V) Do');
  L('  Begin');
  L('    If (J <= Length(P)) And ((P[J] = ''+'') Or (P[J] = V[I])) Then Begin Inc(I); Inc(J); End');
  L('    Else If (J <= Length(P)) And (P[J] = ''*'') Then Begin SJ := J; SI := I; Inc(J); End');
  L('    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End');
  L('    Else Begin P4CpMatch := False; Exit; End;');
  L('  End;');
  L('  While (J <= Length(P)) And (P[J] = ''*'') Do Inc(J);');
  L('  P4CpMatch := J > Length(P);');
  L('End;');
  L('Function P4SelCmp(Var S : P4TSelOpt; A, B : String) : LongInt;');
  L('Var X, Y : Double; Ok : Boolean; DA, DB : LongInt;');
  L('Begin');
  L('  If P4IsNumKind(S.Kind) Then');
  L('  Begin');
  L('    X := P4StrToReal(A, Ok); Y := P4StrToReal(B, Ok);');
  L('    If X < Y Then P4SelCmp := -1 Else If X > Y Then P4SelCmp := 1 Else P4SelCmp := 0;');
  L('  End');
  L('  Else If S.Kind = P4K_DATE Then');
  L('  Begin');
  L('    DA := P4StrToDate(A); DB := P4StrToDate(B);');
  L('    If DA < DB Then P4SelCmp := -1 Else If DA > DB Then P4SelCmp := 1 Else P4SelCmp := 0;');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    A := P4Up(P4Trim(A)); B := P4Up(P4Trim(B));');
  L('    If A < B Then P4SelCmp := -1 Else If A > B Then P4SelCmp := 1 Else P4SelCmp := 0;');
  L('  End;');
  L('End;');
  L('Function P4SelOne(Var S : P4TSelOpt; I : LongInt; V : String) : Boolean;');
  L('Var C : LongInt; O : String;');
  L('Begin');
  L('  O := S.Opt[I];');
  L('  If O = ''CP'' Then Begin P4SelOne := P4CpMatch(P4Trim(V), S.Low[I]); Exit; End;');
  L('  C := P4SelCmp(S, V, S.Low[I]);');
  L('  If O = ''BT'' Then P4SelOne := (C >= 0) And (P4SelCmp(S, V, S.High[I]) <= 0)');
  L('  Else If O = ''GE'' Then P4SelOne := C >= 0');
  L('  Else If O = ''LE'' Then P4SelOne := C <= 0');
  L('  Else If O = ''GT'' Then P4SelOne := C > 0');
  L('  Else If O = ''LT'' Then P4SelOne := C < 0');
  L('  Else If O = ''NE'' Then P4SelOne := C <> 0');
  L('  Else P4SelOne := C = 0;');
  L('End;');
  L('Function P4SelHas(Var S : P4TSelOpt; V : String) : Boolean;');
  L('Var I : LongInt; AnyI, InI : Boolean;');
  L('Begin');
  L('  AnyI := False; InI := False;');
  L('  For I := 1 To S.Count Do');
  L('    If S.Sign[I] = ''I'' Then');
  L('    Begin');
  L('      AnyI := True;');
  L('      If Not InI Then If P4SelOne(S, I, V) Then InI := True;');
  L('    End;');
  L('  If AnyI And Not InI Then Begin P4SelHas := False; Exit; End;');
  L('  For I := 1 To S.Count Do');
  L('    If (S.Sign[I] = ''E'') And P4SelOne(S, I, V) Then Begin P4SelHas := False; Exit; End;');
  L('  P4SelHas := True;');
  L('End;');
  L('Function P4SqlQuote(S : String) : String;');
  L('Var I : LongInt; R : String;');
  L('Begin');
  L('  R := '''''''';');
  L('  For I := 1 To Length(S) Do');
  L('  Begin');
  L('    If S[I] = '''''''' Then R := R + '''''''';');
  L('    R := R + S[I];');
  L('  End;');
  L('  P4SqlQuote := R + '''''''';');
  L('End;');
  L('Function P4DialectOf : LongInt;');
  L('Begin');
  L('  If (P4CurConn > 0) And (P4CurConn <= P4NConns) Then P4DialectOf := P4Conns[P4CurConn].Driver');
  L('  Else P4DialectOf := P4D_SQLITE;');
  L('End;');
  L('Procedure P4SqlStr(S : String);');
  L('Begin');
  L('  P4SqlTxt(P4SqlQuote(S));');
  L('End;');
  L('Procedure P4SqlNum(X : Double);');
  L('Begin');
  L('  P4SqlTxt(P4NumStr(X, (X = Int(X)) And (X < 1.0E15) And (X > -1.0E15)));');
  L('End;');
  L('Procedure P4SqlInt(N : LongInt);');
  L('Begin');
  L('  P4SqlTxt(P4IntStr(N));');
  L('End;');
  L('Procedure P4SqlDec(X : Double; Dec_ : LongInt);');
  L('Begin');
  L('  P4SqlTxt(P4DecStr(X, Dec_));');
  L('End;');
  L('Procedure P4SqlDate(D : LongInt);');
  L('Begin');
  L('  If D <= 0 Then P4SqlTxt(''NULL'')');
  L('  Else If P4DialectOf = P4D_ORACLE Then P4SqlTxt(''DATE '' + P4SqlQuote(P4DateStr(D)))');
  L('  Else P4SqlStr(P4DateStr(D));');
  L('End;');
  L('Procedure P4SqlTime(T : LongInt);');
  L('Begin');
End;

Procedure Rt21;
Begin
  L('  P4SqlStr(P4TimeStr(T));');
  L('End;');
  L('Procedure P4SqlDT(X : Double);');
  L('Begin');
  L('  If X <= 0 Then P4SqlTxt(''NULL'')');
  L('  Else If P4DialectOf = P4D_ORACLE Then P4SqlTxt(''TIMESTAMP '' + P4SqlQuote(P4DTStr(X)))');
  L('  Else P4SqlStr(P4DTStr(X));');
  L('End;');
  L('Procedure P4SqlBool(B : Boolean);');
  L('Begin');
  L('  If B Then P4SqlTxt(''1'') Else P4SqlTxt(''0'');');
  L('End;');
  L('Procedure P4SqlChar(C : Char);');
  L('Begin');
  L('  P4SqlStr(C);');
  L('End;');
  L('Procedure P4SqlField(Base : Pointer; F : LongInt);');
  L('Begin');
  L('  Case P4Fields[F].Kind Of');
  L('    P4K_INT, P4K_UINT, P4K_REAL : P4SqlNum(P4FieldNum(Base, F));');
  L('    P4K_DEC, P4K_CUR, P4K_QTY : P4SqlDec(P4FieldNum(Base, F), P4Fields[F].Dec);');
  L('    P4K_BOOL : P4SqlBool(P4PBytes(Base)^[P4Fields[F].Ofs] <> 0);');
  L('    P4K_DATE : P4SqlDate(P4PLongs(P4At(Base, P4Fields[F].Ofs))^[0]);');
  L('    P4K_TIME : P4SqlTime(P4PLongs(P4At(Base, P4Fields[F].Ofs))^[0]);');
  L('    P4K_DTIME, P4K_TSTAMP : P4SqlDT(P4PDbl(P4At(Base, P4Fields[F].Ofs))^);');
  L('  Else');
  L('    P4SqlStr(P4FieldStr(Base, F));');
  L('  End;');
  L('End;');
  L('Procedure P4SqlLit(Kind : LongInt; V : String);');
  L('Var Ok : Boolean;');
  L('Begin');
  L('  If P4IsNumKind(Kind) Then P4SqlNum(P4StrToReal(V, Ok))');
  L('  Else If Kind = P4K_DATE Then P4SqlDate(P4StrToDate(V))');
  L('  Else P4SqlStr(V);');
  L('End;');
  L('Procedure P4SqlSel(Col : String; Var S : P4TSelOpt);');
  L('Var I, NI, NE : LongInt; O, L : String; J : LongInt;');
  L('Begin');
  L('  NI := 0; NE := 0;');
  L('  For I := 1 To S.Count Do If S.Sign[I] = ''I'' Then Inc(NI) Else Inc(NE);');
  L('  If S.Count = 0 Then Begin P4SqlTxt(''(1 = 1)''); Exit; End;');
  L('  P4SqlTxt(''('');');
  L('  If NI > 0 Then');
  L('  Begin');
  L('    P4SqlTxt(''('');');
  L('    J := 0;');
  L('    For I := 1 To S.Count Do');
  L('      If S.Sign[I] = ''I'' Then');
  L('      Begin');
  L('        If J > 0 Then P4SqlTxt('' OR '');');
  L('        Inc(J);');
  L('        O := S.Opt[I];');
  L('        If O = ''BT'' Then');
  L('        Begin');
  L('          P4SqlTxt(Col + '' BETWEEN ''); P4SqlLit(S.Kind, S.Low[I]);');
  L('          P4SqlTxt('' AND ''); P4SqlLit(S.Kind, S.High[I]);');
  L('        End');
  L('        Else If O = ''CP'' Then');
  L('        Begin');
  L('          L := S.Low[I];');
  L('          For J := 1 To Length(L) Do');
  L('            If L[J] = ''*'' Then L[J] := ''%'' Else If L[J] = ''+'' Then L[J] := ''_'';');
  L('          J := 1;');
  L('          P4SqlTxt(Col + '' LIKE ''); P4SqlStr(L);');
  L('        End');
  L('        Else');
  L('        Begin');
  L('          If O = ''GE'' Then P4SqlTxt(Col + '' >= '')');
  L('          Else If O = ''LE'' Then P4SqlTxt(Col + '' <= '')');
  L('          Else If O = ''GT'' Then P4SqlTxt(Col + '' > '')');
  L('          Else If O = ''LT'' Then P4SqlTxt(Col + '' < '')');
  L('          Else If O = ''NE'' Then P4SqlTxt(Col + '' <> '')');
  L('          Else P4SqlTxt(Col + '' = '');');
  L('          P4SqlLit(S.Kind, S.Low[I]);');
  L('        End;');
  L('      End;');
  L('    P4SqlTxt('')'');');
  L('  End;');
  L('  For I := 1 To S.Count Do');
  L('    If S.Sign[I] = ''E'' Then');
  L('    Begin');
  L('      If (NI > 0) Or (I > 1) Then P4SqlTxt('' AND '');');
  L('      P4SqlTxt(''NOT ('');');
  L('      O := S.Opt[I];');
  L('      If O = ''BT'' Then');
  L('      Begin');
  L('        P4SqlTxt(Col + '' BETWEEN ''); P4SqlLit(S.Kind, S.Low[I]);');
  L('        P4SqlTxt('' AND ''); P4SqlLit(S.Kind, S.High[I]);');
  L('      End');
  L('      Else If O = ''CP'' Then');
  L('      Begin');
  L('        L := S.Low[I];');
  L('        For J := 1 To Length(L) Do');
  L('          If L[J] = ''*'' Then L[J] := ''%'' Else If L[J] = ''+'' Then L[J] := ''_'';');
  L('        P4SqlTxt(Col + '' LIKE ''); P4SqlStr(L);');
  L('      End');
  L('      Else');
  L('      Begin');
  L('        P4SqlTxt(Col + '' = ''); P4SqlLit(S.Kind, S.Low[I]);');
  L('      End;');
  L('      P4SqlTxt('')'');');
  L('    End;');
  L('  P4SqlTxt('')'');');
  L('  If NE = 0 Then ;');
  L('End;');
  L('Procedure P4SqlLimit(N : LongInt);');
  L('Begin');
  L('  P4SqlLimitN := N;');
  L('End;');
  L('Function P4NetExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean; Forward;');
  L('Function P4NetConnect(C : LongInt) : Boolean; Forward;');
  L('Procedure P4NetClose(C : LongInt); Forward;');
  L('Function P4DriverOf(S : String) : LongInt;');
  L('Begin');
  L('  S := P4Up(S);');
  L('  If (S = ''SQLITE'') Or (S = ''LOCAL'') Then P4DriverOf := P4D_SQLITE');
  L('  Else If (S = ''POSTGRES'') Or (S = ''POSTGRESQL'') Or (S = ''PG'') Then P4DriverOf := P4D_PG');
  L('  Else If (S = ''MARIADB'') Or (S = ''MYSQL'') Then P4DriverOf := P4D_MYSQL');
  L('  Else If (S = ''SQLSERVER'') Or (S = ''MSSQL'') Then P4DriverOf := P4D_MSSQL');
  L('  Else If S = ''ORACLE'' Then P4DriverOf := P4D_ORACLE');
  L('  Else If S = ''ODBC'' Then P4DriverOf := P4D_ODBC');
  L('  Else P4DriverOf := 0;');
  L('End;');
  L('Function P4DriverName(D : LongInt) : String;');
  L('Begin');
  L('  Case D Of');
  L('    P4D_SQLITE : P4DriverName := ''SQLite'';');
  L('    P4D_PG : P4DriverName := ''PostgreSQL'';');
  L('    P4D_MYSQL : P4DriverName := ''MariaDB'';');
  L('    P4D_MSSQL : P4DriverName := ''SQL Server'';');
  L('    P4D_ORACLE : P4DriverName := ''Oracle'';');
  L('    P4D_ODBC : P4DriverName := ''ODBC'';');
  L('  Else');
  L('    P4DriverName := ''?'';');
  L('  End;');
  L('End;');
  L('Function P4ConnKey(Info, K : String) : String;');
  L('Var P, Q : LongInt; U : String;');
  L('Begin');
  L('  P4ConnKey := '''';');
  L('  U := P4Up(Info);');
  L('  K := P4Up(K) + ''='';');
  L('  P := Pos(K, U);');
  L('  While (P > 1) And Not (U[P - 1] In ['' '', '';'']) Do');
  L('  Begin');
  L('    Q := Pos(K, Copy(U, P + 1, 255));');
  L('    If Q = 0 Then Begin P := 0; Break; End;');
  L('    P := P + Q;');
  L('  End;');
  L('  If P = 0 Then Exit;');
  L('  P := P + Length(K);');
  L('  Q := P;');
  L('  While (Q <= Length(Info)) And Not (Info[Q] In ['' '', '';'']) Do Inc(Q);');
  L('  P4ConnKey := Copy(Info, P, Q - P);');
  L('End;');
  L('Procedure P4EnsureTables; Forward;');
  L('Function P4Connect(Driver : String; Info, Name : String) : Boolean;');
  L('Var D, I, C : LongInt; Ok : Boolean;');
  L('Begin');
  L('  P4Connect := False;');
  L('  Sys.SubRC := 8;');
  L('  D := P4DriverOf(Driver);');
  L('  If D = 0 Then');
  L('  Begin');
  L('    P4SqlErrMsg := ''pilote de base de donn''#130''es inconnu : '' + Driver;');
  L('    P4ShowMessage(''E'', P4SqlErrMsg);');
  L('    Exit;');
  L('  End;');
  L('  If Name = '''' Then Name := ''DEFAULT'';');
  L('  Name := P4Up(Name);');
  L('  C := 0;');
  L('  For I := 1 To P4NConns Do If P4Conns[I].Name = Name Then C := I;');
  L('  If C = 0 Then');
  L('  Begin');
  L('    If P4NConns >= P4MaxConn Then Exit;');
  L('    Inc(P4NConns); C := P4NConns;');
  L('  End;');
  L('  P4Conns[C].Driver := D; P4Conns[C].Name := Name; P4Conns[C].Info := Info;');
  L('  P4Conns[C].Open := False; P4Conns[C].Sock := -1;');
  L('  If D = P4D_SQLITE Then');
  L('  Begin');
  L('    Ok := P4DbConnect(Info);');
  L('    If Not Ok Then P4SqlErrMsg := P4DbErr;');
  L('  End');
  L('  Else Ok := P4NetConnect(C);');
  L('  If Not Ok Then');
  L('  Begin');
  L('    P4ShowMessage(''E'', ''connexion '' + P4DriverName(D) + '' impossible : '' + P4SqlErrMsg);');
  L('    Exit;');
  L('  End;');
  L('  P4Conns[C].Open := True;');
  L('  P4CurConn := C;');
  L('  Sys.SubRC := 0;');
  L('  P4Connect := True;');
  L('  P4EnsureTables;');
  L('End;');
  L('Procedure P4Disconnect(Name : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  If Name = '''' Then');
  L('  Begin');
  L('    If P4CurConn > 0 Then Name := P4Conns[P4CurConn].Name Else Exit;');
  L('  End;');
  L('  Name := P4Up(Name);');
  L('  For I := 1 To P4NConns Do');
  L('    If (P4Conns[I].Name = Name) And P4Conns[I].Open Then');
  L('    Begin');
  L('      If P4Conns[I].Driver = P4D_SQLITE Then');
  L('      Begin');
  L('        P4DbCommit;');
  L('        P4DbClose;');
  L('      End');
  L('      Else P4NetClose(I);');
  L('      P4Conns[I].Open := False;');
  L('      If P4CurConn = I Then P4CurConn := 0;');
  L('    End;');
  L('  Sys.SubRC := 0;');
  L('End;');
  L('Procedure P4UseConn(Name : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  Name := P4Up(Name);');
  L('  Sys.SubRC := 4;');
  L('  For I := 1 To P4NConns Do');
  L('    If (P4Conns[I].Name = Name) And P4Conns[I].Open Then Begin P4CurConn := I; Sys.SubRC := 0; End;');
  L('End;');
  L('Function P4ExecText(Var R : P4TResult) : Boolean;');
  L('Var P : P4PLong; Ok : Boolean; D : LongInt; S : String;');
  L('Begin');
  L('  P4ExecText := False;');
  L('  P4ResInit(R);');
  L('  If (P4CurConn < 1) Or Not P4Conns[P4CurConn].Open Then');
  L('  Begin');
  L('    P4SqlErrMsg := ''aucune base de donn''#130''es connect''#130''e (instruction Connect)'';');
  L('    Exit;');
  L('  End;');
  L('  D := P4Conns[P4CurConn].Driver;');
  L('  If P4SqlLimitN > 0 Then');
  L('  Begin');
  L('    If D = P4D_MSSQL Then');
  L('    Begin');
  L('      S := P4Up(P4SqlPart(0, 16));');
  L('      If Copy(S, 1, 6) = ''SELECT'' Then');
  L('      Begin');
  L('        Move(P4Sql[6], P4Sql[6 + Length('' TOP '' + P4IntStr(P4SqlLimitN))], P4SqlLen - 6);');
  L('        S := '' TOP '' + P4IntStr(P4SqlLimitN);');
  L('        Move(S[1], P4Sql[6], Length(S));');
  L('        P4SqlLen := P4SqlLen + Length(S);');
  L('      End;');
End;

Procedure Rt22;
Begin
  L('    End');
  L('    Else If D = P4D_ORACLE Then P4SqlTxt('' FETCH FIRST '' + P4IntStr(P4SqlLimitN) + '' ROWS ONLY'')');
  L('    Else P4SqlTxt('' LIMIT '' + P4IntStr(P4SqlLimitN));');
  L('    P4SqlLimitN := 0;');
  L('  End;');
  L('  P := P4NewLong(P4Sql, P4SqlLen);');
  L('  If D = P4D_SQLITE Then');
  L('  Begin');
  L('    Ok := P4DbExec(P, R);');
  L('    If Not Ok Then P4SqlErrMsg := P4DbErr;');
  L('  End');
  L('  Else Ok := P4NetExec(P4CurConn, P, R);');
  L('  P4FreeLong(P);');
  L('  P4ExecText := Ok;');
  L('End;');
  L('Procedure P4SqlFailed;');
  L('Begin');
  L('  Sys.SubRC := 8;');
  L('  Sys.DBCount := 0;');
  L('  Sys.Message := P4SqlErrMsg;');
  L('  P4ShowMessage(''E'', ''SQL : '' + P4SqlErrMsg);');
  L('  If P4TxDepth > 0 Then P4Throw;');
  L('End;');
  L('Function P4SqlExec : Boolean;');
  L('Begin');
  L('  P4SqlExec := False;');
  L('  If Not P4ExecText(P4LastRes) Then Begin P4ResFree(P4LastRes); P4SqlFailed; Exit; End;');
  L('  Sys.DBCount := P4LastRes.Affected;');
  L('  If (P4LastRes.Affected > 0) Or (P4LastRes.NCol > 0) Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
  L('  P4ResFree(P4LastRes);');
  L('  P4SqlExec := True;');
  L('End;');
  L('Function P4SqlRun : Boolean;');
  L('Begin');
  L('  P4SqlRun := P4ExecText(P4LastRes);');
  L('  P4ResFree(P4LastRes);');
  L('End;');
  L('Function P4QOpen : LongInt;');
  L('Var I, H : LongInt;');
  L('Begin');
  L('  P4QOpen := 0;');
  L('  H := 0;');
  L('  For I := 1 To P4MaxQ Do If (H = 0) And Not P4QUsed[I] Then H := I;');
  L('  If H = 0 Then Begin P4SqlErrMsg := ''trop de requ''#136''tes ouvertes''; P4SqlFailed; Exit; End;');
  L('  If Not P4ExecText(P4Q[H]) Then Begin P4ResFree(P4Q[H]); P4SqlFailed; Exit; End;');
  L('  P4QUsed[H] := True; P4QPos[H] := 0;');
  L('  Sys.DBCount := 0;');
  L('  If P4Q[H].NRows > 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
  L('  P4QOpen := H;');
  L('End;');
  L('Procedure P4QFree(Var H : LongInt);');
  L('Begin');
  L('  If (H >= 1) And (H <= P4MaxQ) And P4QUsed[H] Then');
  L('  Begin');
  L('    P4ResFree(P4Q[H]); P4QUsed[H] := False;');
  L('  End;');
  L('  H := 0;');
  L('End;');
  L('Function P4QRows(H : LongInt) : LongInt;');
  L('Begin');
  L('  If (H < 1) Or Not P4QUsed[H] Then P4QRows := 0 Else P4QRows := P4Q[H].NRows;');
  L('End;');
  L('Function P4QNext(H : LongInt) : Boolean;');
  L('Begin');
  L('  P4QNext := False;');
  L('  If (H < 1) Or (H > P4MaxQ) Then Begin Sys.SubRC := 4; Exit; End;');
  L('  If Not P4QUsed[H] Then Begin Sys.SubRC := 4; Exit; End;');
  L('  If P4QPos[H] >= P4Q[H].NRows Then Begin Sys.SubRC := 4; Exit; End;');
  L('  Inc(P4QPos[H]);');
  L('  Sys.DBCount := P4QPos[H];');
  L('  Sys.SubRC := 0;');
  L('  P4QNext := True;');
  L('End;');
  L('Function P4QVal(H, Col : LongInt) : P4PVals;');
  L('Begin');
  L('  P4QVal := Nil;');
  L('  If (H < 1) Or Not P4QUsed[H] Then Exit;');
  L('  If (P4QPos[H] < 1) Or (P4QPos[H] > P4Q[H].NRows) Then Exit;');
  L('  If (Col < 1) Or (Col > P4Q[H].NCol) Then Exit;');
  L('  P4QVal := P4Q[H].Rows^[P4QPos[H] - 1];');
  L('End;');
  L('Function P4QStr(H, Col : LongInt) : String;');
  L('Var R : P4PVals;');
  L('Begin');
  L('  R := P4QVal(H, Col);');
  L('  If R = Nil Then P4QStr := '''' Else P4QStr := P4ValStr(R^[Col - 1]);');
  L('End;');
  L('Function P4QNum(H, Col : LongInt) : Double;');
  L('Var R : P4PVals; Ok : Boolean;');
  L('Begin');
  L('  R := P4QVal(H, Col);');
  L('  P4QNum := 0;');
  L('  If R = Nil Then Exit;');
  L('  Case R^[Col - 1].T Of');
  L('    P4V_INT, P4V_REAL : P4QNum := R^[Col - 1].N;');
  L('    P4V_TEXT : P4QNum := P4StrToReal(P4ValStr(R^[Col - 1]), Ok);');
  L('  End;');
  L('End;');
  L('Function P4QInt(H, Col : LongInt) : LongInt;');
  L('Begin');
  L('  P4QInt := Round(P4QNum(H, Col));');
  L('End;');
  L('Function P4QDate(H, Col : LongInt) : LongInt;');
  L('Begin');
  L('  P4QDate := P4StrToDate(P4QStr(H, Col));');
  L('End;');
  L('Function P4QTime(H, Col : LongInt) : LongInt;');
  L('Begin');
  L('  P4QTime := P4StrToTime(P4QStr(H, Col));');
  L('End;');
  L('Function P4QDT(H, Col : LongInt) : Double;');
  L('Begin');
  L('  P4QDT := P4StrToDT(P4QStr(H, Col));');
  L('End;');
  L('Function P4QBool(H, Col : LongInt) : Boolean;');
  L('Var S : String;');
  L('Begin');
  L('  S := P4Up(P4Trim(P4QStr(H, Col)));');
  L('  P4QBool := (S = ''1'') Or (S = ''T'') Or (S = ''TRUE'') Or (S = ''Y'') Or (S = ''X'');');
  L('End;');
  L('Function P4QIsNull(H, Col : LongInt) : Boolean;');
  L('Var R : P4PVals;');
  L('Begin');
  L('  R := P4QVal(H, Col);');
  L('  If R = Nil Then P4QIsNull := True Else P4QIsNull := R^[Col - 1].T = P4V_NULL;');
  L('End;');
  L('Function P4ColBase(S : String) : String;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := Length(S) DownTo 1 Do');
  L('    If S[I] = ''.'' Then Begin S := Copy(S, I + 1, 255); Break; End;');
  L('  P4ColBase := S;');
  L('End;');
  L('Procedure P4QRec(H : LongInt; P : Pointer; T : LongInt);');
  L('Var C, F : LongInt; R : P4PVals;');
  L('Begin');
  L('  If (H < 1) Or Not P4QUsed[H] Then Exit;');
  L('  If (P4QPos[H] < 1) Or (P4QPos[H] > P4Q[H].NRows) Then Exit;');
  L('  R := P4Q[H].Rows^[P4QPos[H] - 1];');
  L('  If T < 1 Then');
  L('  Begin');
  L('    Exit;');
  L('  End;');
  L('  For C := 1 To P4Q[H].NCol Do');
  L('  Begin');
  L('    F := P4FindField(T, P4ColBase(P4Q[H].Col[C]));');
  L('    If F = 0 Then Continue;');
  L('    Case P4Fields[F].Kind Of');
  L('      P4K_INT, P4K_UINT, P4K_REAL, P4K_DEC, P4K_CUR, P4K_QTY :');
  L('        If R^[C - 1].T = P4V_TEXT Then P4SetFieldStr(P, F, P4ValStr(R^[C - 1]))');
  L('        Else P4SetFieldNum(P, F, R^[C - 1].N);');
  L('    Else');
  L('      If R^[C - 1].T = P4V_NULL Then P4SetFieldStr(P, F, '''')');
  L('      Else P4SetFieldStr(P, F, P4ValStr(R^[C - 1]));');
  L('    End;');
  L('  End;');
  L('End;');
  L('Function P4SelectRec(P : Pointer; T : LongInt) : Boolean;');
  L('Var H : LongInt;');
  L('Begin');
  L('  P4SelectRec := False;');
  L('  H := P4QOpen;');
  L('  If H = 0 Then Exit;');
  L('  If P4QNext(H) Then');
  L('  Begin');
  L('    P4QRec(H, P, T);');
  L('    P4SelectRec := True;');
  L('    Sys.SubRC := 0; Sys.DBCount := 1;');
  L('  End');
  L('  Else Begin Sys.SubRC := 4; Sys.DBCount := 0; End;');
  L('  P4QFree(H);');
  L('End;');
  L('Procedure P4SelectTab(Var Tb : P4TTable; Appending : Boolean);');
  L('Var H, N : LongInt; S : String; X : Double; Ok : Boolean;');
  L('Begin');
  L('  If Not Appending Then P4TabClear(Tb);');
  L('  H := P4QOpen;');
  L('  If H = 0 Then Exit;');
  L('  If P4TmpRowSize < Tb.RecSize Then');
  L('  Begin');
  L('    If P4TmpRow <> Nil Then FreeMem(P4TmpRow, P4TmpRowSize);');
  L('    GetMem(P4TmpRow, Tb.RecSize); P4TmpRowSize := Tb.RecSize;');
  L('  End;');
  L('  N := 0;');
  L('  While P4QNext(H) Do');
  L('  Begin');
  L('    FillChar(P4TmpRow^, Tb.RecSize, 0);');
  L('    If Tb.TypeId > 0 Then P4QRec(H, P4TmpRow, Tb.TypeId)');
  L('    Else');
  L('    Begin');
  L('      S := P4QStr(H, 1);');
  L('      P4Fields[P4MaxFields].Ofs := 0; P4Fields[P4MaxFields].Size := Tb.RecSize;');
  L('      P4Fields[P4MaxFields].Kind := Tb.ElemKind; P4Fields[P4MaxFields].Dec := 6;');
  L('      If P4IsNumKind(Tb.ElemKind) Then');
  L('      Begin');
  L('        X := P4QNum(H, 1); P4SetFieldNum(P4TmpRow, P4MaxFields, X);');
  L('      End');
  L('      Else P4SetFieldStr(P4TmpRow, P4MaxFields, S);');
  L('      If Ok Then ;');
  L('    End;');
  L('    P4Append(Tb, P4TmpRow);');
  L('    Inc(N);');
  L('  End;');
  L('  P4QFree(H);');
  L('  Sys.DBCount := N;');
  L('  If N > 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
  L('End;');
  L('Function P4KeyCount(T : LongInt) : LongInt;');
  L('Var I, N : LongInt;');
  L('Begin');
  L('  N := 0;');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('    If P4Fields[I].Key Then Inc(N);');
  L('  P4KeyCount := N;');
  L('End;');
  L('Procedure P4SqlWhereKey(T : LongInt; P : Pointer);');
  L('Var I, N : LongInt;');
  L('Begin');
  L('  P4SqlTxt('' WHERE '');');
  L('  N := 0;');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('    If P4Fields[I].Key Then');
  L('    Begin');
  L('      If N > 0 Then P4SqlTxt('' AND '');');
  L('      P4SqlTxt(P4Lo(P4Fields[I].Name) + '' = '');');
  L('      P4SqlField(P, I);');
  L('      Inc(N);');
  L('    End;');
  L('  If N = 0 Then P4SqlTxt(''1 = 0'');');
  L('End;');
  L('Function P4DbInsRec(T : LongInt; P : Pointer) : Boolean;');
  L('Var I, N : LongInt;');
  L('Begin');
  L('  P4DbInsRec := False;');
  L('  If Not P4ValidateRec(T, P, True) Then');
  L('  Begin');
  L('    P4SqlErrMsg := Sys.Message;');
  L('    P4SqlFailed;');
  L('    Exit;');
  L('  End;');
  L('  P4SqlNew;');
  L('  P4SqlTxt(''INSERT INTO '' + P4Lo(P4Types[T].Name) + '' ('');');
  L('  N := 0;');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('  Begin');
  L('    If N > 0 Then P4SqlTxt('', '');');
  L('    P4SqlTxt(P4Lo(P4Fields[I].Name));');
  L('    Inc(N);');
  L('  End;');
  L('  P4SqlTxt('') VALUES ('');');
End;

Procedure Rt23;
Begin
  L('  N := 0;');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('  Begin');
  L('    If N > 0 Then P4SqlTxt('', '');');
  L('    P4SqlField(P, I);');
  L('    Inc(N);');
  L('  End;');
  L('  P4SqlTxt('')'');');
  L('  P4DbInsRec := P4SqlExec;');
  L('End;');
  L('Function P4DbUpdRec(T : LongInt; P : Pointer) : Boolean;');
  L('Var I, N : LongInt;');
  L('Begin');
  L('  P4DbUpdRec := False;');
  L('  If Not P4ValidateRec(T, P, True) Then');
  L('  Begin');
  L('    P4SqlErrMsg := Sys.Message; P4SqlFailed; Exit;');
  L('  End;');
  L('  P4SqlNew;');
  L('  P4SqlTxt(''UPDATE '' + P4Lo(P4Types[T].Name) + '' SET '');');
  L('  N := 0;');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('    If Not P4Fields[I].Key Then');
  L('    Begin');
  L('      If N > 0 Then P4SqlTxt('', '');');
  L('      P4SqlTxt(P4Lo(P4Fields[I].Name) + '' = '');');
  L('      P4SqlField(P, I);');
  L('      Inc(N);');
  L('    End;');
  L('  P4SqlWhereKey(T, P);');
  L('  P4DbUpdRec := P4SqlExec;');
  L('End;');
  L('Function P4DbDelRec(T : LongInt; P : Pointer) : Boolean;');
  L('Begin');
  L('  P4SqlNew;');
  L('  P4SqlTxt(''DELETE FROM '' + P4Lo(P4Types[T].Name));');
  L('  P4SqlWhereKey(T, P);');
  L('  P4DbDelRec := P4SqlExec;');
  L('End;');
  L('Function P4DbModRec(T : LongInt; P : Pointer) : Boolean;');
  L('Begin');
  L('  P4DbModRec := False;');
  L('  If Not P4DbUpdRec(T, P) Then Exit;');
  L('  If Sys.SubRC = 0 Then Begin P4DbModRec := True; Exit; End;');
  L('  P4DbModRec := P4DbInsRec(T, P);');
  L('End;');
  L('Function P4DbTabOp(Op : LongInt; Var Tb : P4TTable) : Boolean;');
  L('Var I, N : LongInt; Ok : Boolean;');
  L('Begin');
  L('  N := 0; Ok := True;');
  L('  For I := 1 To Tb.Count Do');
  L('  Begin');
  L('    Case Op Of');
  L('      1 : Ok := P4DbInsRec(Tb.TypeId, P4Row(Tb, I));');
  L('      2 : Ok := P4DbUpdRec(Tb.TypeId, P4Row(Tb, I));');
  L('      3 : Ok := P4DbDelRec(Tb.TypeId, P4Row(Tb, I));');
  L('      4 : Ok := P4DbModRec(Tb.TypeId, P4Row(Tb, I));');
  L('    End;');
  L('    If Not Ok Then Break;');
  L('    N := N + Sys.DBCount;');
  L('  End;');
  L('  Sys.DBCount := N;');
  L('  If Ok And (N > 0) Then Sys.SubRC := 0 Else If Ok Then Sys.SubRC := 4;');
  L('  P4DbTabOp := Ok;');
  L('End;');
  L('Function P4SqlType(F, D : LongInt) : String;');
  L('Var P, Sc : LongInt;');
  L('Begin');
  L('  P := P4Fields[F].Prec; Sc := P4Fields[F].Dec;');
  L('  If P = 0 Then P := 15;');
  L('  Case P4Fields[F].Kind Of');
  L('    P4K_INT, P4K_UINT :');
  L('      If D = P4D_ORACLE Then P4SqlType := ''NUMBER(10)'' Else P4SqlType := ''INTEGER'';');
  L('    P4K_REAL :');
  L('      If D = P4D_SQLITE Then P4SqlType := ''REAL''');
  L('      Else If D = P4D_MYSQL Then P4SqlType := ''DOUBLE''');
  L('      Else If D = P4D_ORACLE Then P4SqlType := ''BINARY_DOUBLE''');
  L('      Else If D = P4D_MSSQL Then P4SqlType := ''FLOAT''');
  L('      Else P4SqlType := ''DOUBLE PRECISION'';');
  L('    P4K_DEC, P4K_CUR, P4K_QTY :');
  L('      If D = P4D_ORACLE Then P4SqlType := ''NUMBER('' + P4IntStr(P) + '','' + P4IntStr(Sc) + '')''');
  L('      Else P4SqlType := ''DECIMAL('' + P4IntStr(P) + '','' + P4IntStr(Sc) + '')'';');
  L('    P4K_STR :');
  L('      If D = P4D_ORACLE Then P4SqlType := ''VARCHAR2('' + P4IntStr(P4Fields[F].Size - 1) + '')''');
  L('      Else If D = P4D_MSSQL Then P4SqlType := ''NVARCHAR('' + P4IntStr(P4Fields[F].Size - 1) + '')''');
  L('      Else P4SqlType := ''VARCHAR('' + P4IntStr(P4Fields[F].Size - 1) + '')'';');
  L('    P4K_CHAR : P4SqlType := ''CHAR(1)'';');
  L('    P4K_BOOL : If D = P4D_ORACLE Then P4SqlType := ''NUMBER(1)'' Else P4SqlType := ''SMALLINT'';');
  L('    P4K_DATE : P4SqlType := ''DATE'';');
  L('    P4K_TIME : If D = P4D_ORACLE Then P4SqlType := ''VARCHAR2(8)'' Else P4SqlType := ''TIME'';');
  L('    P4K_DTIME, P4K_TSTAMP :');
  L('      If D = P4D_MSSQL Then P4SqlType := ''DATETIME2''');
  L('      Else If D = P4D_MYSQL Then P4SqlType := ''DATETIME''');
  L('      Else P4SqlType := ''TIMESTAMP'';');
  L('  Else');
  L('    P4SqlType := ''VARCHAR(255)'';');
  L('  End;');
  L('End;');
  L('Procedure P4DdlCreate(T, D : LongInt; IfNot : Boolean);');
  L('Var I, N, R : LongInt; Nm, A, B : String;');
  L('Begin');
  L('  P4SqlNew;');
  L('  If IfNot And (D <> P4D_ORACLE) And (D <> P4D_MSSQL) Then P4SqlTxt(''CREATE TABLE IF NOT EXISTS '')');
  L('  Else P4SqlTxt(''CREATE TABLE '');');
  L('  P4SqlTxt(P4Lo(P4Types[T].Name) + '' ('');');
  L('  For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('  Begin');
  L('    If I > P4Types[T].First Then P4SqlTxt('', '');');
  L('    Nm := P4Lo(P4Fields[I].Name);');
  L('    P4SqlTxt(Nm + '' '' + P4SqlType(I, D));');
  L('    If P4Fields[I].Key Or P4HasRule(T, I, P4R_REQUIRED) Then P4SqlTxt('' NOT NULL'');');
  L('    If P4HasRule(T, I, P4R_DEFAULT) Then');
  L('    Begin');
  L('      A := P4RuleArg(T, I, P4R_DEFAULT);');
  L('      If (P4Up(A) <> ''TODAY'') And (P4Up(A) <> ''NOW'') Then');
  L('      Begin');
  L('        P4SqlTxt('' DEFAULT '');');
  L('        P4SqlLit(P4Fields[I].Kind, A);');
  L('      End;');
  L('    End;');
  L('    If P4HasRule(T, I, P4R_UNIQUE) And Not P4Fields[I].Key Then P4SqlTxt('' UNIQUE'');');
  L('    For R := 1 To P4NRules Do');
  L('      If (P4Rules[R].TypeId = T) And (P4Rules[R].Fld = I) Then');
  L('      Begin');
  L('        A := P4Rules[R].A; B := P4Rules[R].B;');
  L('        If (P4Rules[R].Kind = P4R_RANGE) And P4IsNumKind(P4Fields[I].Kind) Then');
  L('          P4SqlTxt('' CHECK ('' + Nm + '' BETWEEN '' + A + '' AND '' + B + '')'')');
  L('        Else If (P4Rules[R].Kind = P4R_VALUES) And Not P4IsNumKind(P4Fields[I].Kind) Then');
  L('        Begin');
  L('          P4SqlTxt('' CHECK ('' + Nm + '' IN ('');');
  L('          A := A + '','';');
  L('          N := 0;');
  L('          While A <> '''' Do');
  L('          Begin');
  L('            B := P4Trim(Copy(A, 1, Pos('','', A) - 1));');
  L('            Delete(A, 1, Pos('','', A));');
  L('            If N > 0 Then P4SqlTxt('', '');');
  L('            P4SqlStr(B); Inc(N);');
  L('          End;');
  L('          P4SqlTxt(''))'');');
  L('        End');
  L('        Else If (P4Rules[R].Kind = P4R_REFERENCE) And (Pos(''.'', A) > 0) Then');
  L('          P4SqlTxt('' REFERENCES '' + P4Lo(Copy(A, 1, Pos(''.'', A) - 1)) + ''('' + P4Lo(Copy(A, Pos(''.'', A) + 1, 64)) + '')'');');
  L('      End;');
  L('  End;');
  L('  N := P4KeyCount(T);');
  L('  If N > 0 Then');
  L('  Begin');
  L('    P4SqlTxt('', PRIMARY KEY ('');');
  L('    N := 0;');
  L('    For I := P4Types[T].First To P4Types[T].First + P4Types[T].Count - 1 Do');
  L('      If P4Fields[I].Key Then');
  L('      Begin');
  L('        If N > 0 Then P4SqlTxt('', '');');
  L('        P4SqlTxt(P4Lo(P4Fields[I].Name)); Inc(N);');
  L('      End;');
  L('    P4SqlTxt('')'');');
  L('  End;');
  L('  P4SqlTxt('')'');');
  L('End;');
  L('Procedure P4WriteSql;');
  L('Var I : LongInt; S : String;');
  L('Begin');
  L('  I := 0;');
  L('  While I < P4SqlLen Do');
  L('  Begin');
  L('    S := P4SqlPart(I, 200);');
  L('    Write(P4Out, S);');
  L('    I := I + Length(S);');
  L('    If Length(S) = 0 Then Break;');
  L('  End;');
  L('  WriteLn(P4Out, '';'');');
  L('End;');
  L('Procedure P4EnsureTables;');
  L('Var T, D : LongInt; Ok : Boolean;');
  L('Begin');
  L('  D := P4DialectOf;');
  L('  For T := 1 To P4NTypes Do');
  L('    If P4Types[T].Persistent Then');
  L('    Begin');
  L('      If (D = P4D_ORACLE) Or (D = P4D_MSSQL) Then');
  L('      Begin');
  L('        P4SqlNew; P4SqlTxt(''SELECT COUNT(*) FROM '' + P4Lo(P4Types[T].Name));');
  L('        Ok := P4SqlRun;');
  L('        If Ok Then Continue;');
  L('      End;');
  L('      P4DdlCreate(T, D, True);');
  L('      If Not P4SqlRun Then');
  L('        P4ShowMessage(''W'', ''table '' + P4Lo(P4Types[T].Name) + '' : '' + P4SqlErrMsg);');
  L('    End;');
  L('End;');
  L('Procedure P4PrintDdl(D : LongInt);');
  L('Var T : LongInt;');
  L('Begin');
  L('  WriteLn(P4Out, ''-- Pascal/4 : tables de '', Sys.ProgName, '' ('', P4DriverName(D), '')'');');
  L('  For T := 1 To P4NTypes Do');
  L('    If P4Types[T].Persistent Then');
  L('    Begin');
  L('      P4CurConn := 0;');
  L('      P4DdlCreate(T, D, False);');
  L('      P4WriteSql;');
  L('    End;');
  L('End;');
  L('Procedure P4Commit;');
  L('Var Ok : Boolean;');
  L('Begin');
  L('  Sys.SubRC := 0;');
  L('  If (P4CurConn < 1) Or Not P4Conns[P4CurConn].Open Then Exit;');
  L('  If P4Conns[P4CurConn].Driver = P4D_SQLITE Then');
  L('  Begin');
  L('    If Not P4DbCommit Then Begin P4SqlErrMsg := P4DbErr; P4SqlFailed; End;');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    P4SqlNew;');
  L('    If P4Conns[P4CurConn].Driver = P4D_MSSQL Then P4SqlTxt(''IF @@TRANCOUNT > 0 COMMIT'')');
  L('    Else If P4Conns[P4CurConn].Driver = P4D_ORACLE Then Exit');
  L('    Else P4SqlTxt(''COMMIT'');');
  L('    Ok := P4SqlRun;');
  L('    If Not Ok Then Sys.SubRC := 4;');
  L('  End;');
  L('End;');
  L('Procedure P4Rollback;');
  L('Var Ok : Boolean;');
  L('Begin');
  L('  If (P4CurConn < 1) Or Not P4Conns[P4CurConn].Open Then Exit;');
  L('  If P4Conns[P4CurConn].Driver = P4D_SQLITE Then');
  L('  Begin');
  L('    P4SqlNew; P4SqlTxt(''ROLLBACK'');');
  L('    Ok := P4SqlRun;');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    P4SqlNew;');
  L('    If P4Conns[P4CurConn].Driver = P4D_MSSQL Then P4SqlTxt(''IF @@TRANCOUNT > 0 ROLLBACK'')');
  L('    Else If P4Conns[P4CurConn].Driver = P4D_ORACLE Then Exit');
  L('    Else P4SqlTxt(''ROLLBACK'');');
  L('    Ok := P4SqlRun;');
  L('  End;');
  L('  If Ok Then ;');
  L('End;');
  L('Procedure P4TxBegin;');
  L('Var Ok : Boolean;');
  L('Begin');
  L('  Ok := True;');
  L('  Inc(P4TxDepth);');
  L('  If (P4CurConn > 0) And P4Conns[P4CurConn].Open And (P4Conns[P4CurConn].Driver <> P4D_SQLITE) Then');
  L('  Begin');
  L('    P4SqlNew;');
  L('    If P4Conns[P4CurConn].Driver = P4D_MSSQL Then P4SqlTxt(''BEGIN TRANSACTION'')');
End;

Procedure Rt24;
Begin
  L('    Else If P4Conns[P4CurConn].Driver <> P4D_ORACLE Then P4SqlTxt(''BEGIN'');');
  L('    If P4SqlLen > 0 Then Ok := P4SqlRun;');
  L('  End;');
  L('  If Ok Then ;');
  L('End;');
  L('Procedure P4TxCommit;');
  L('Begin');
  L('  If P4TxDepth > 0 Then Dec(P4TxDepth);');
  L('  P4Commit;');
  L('End;');
  L('Procedure P4TxRollback;');
  L('Begin');
  L('  If P4TxDepth > 0 Then Dec(P4TxDepth);');
  L('  P4Rollback;');
  L('  Sys.SubRC := 8;');
  L('End;');
  L('Function P4RefCheck(Ref, V : String) : Boolean;');
  L('Var H : LongInt; X : Double; IsI : Boolean; Tb, Col : String;');
  L('Begin');
  L('  P4RefCheck := True;');
  L('  If (P4CurConn < 1) Or Not P4Conns[P4CurConn].Open Then Exit;');
  L('  If Pos(''.'', Ref) = 0 Then Exit;');
  L('  Tb := P4Lo(Copy(Ref, 1, Pos(''.'', Ref) - 1)); Col := P4Lo(Copy(Ref, Pos(''.'', Ref) + 1, 64));');
  L('  P4SqlNew;');
  L('  P4SqlTxt(''SELECT COUNT(*) FROM '' + Tb + '' WHERE '' + Col + '' = '');');
  L('  If P4LooksNum(V, X, IsI) Then P4SqlNum(X) Else P4SqlStr(V);');
  L('  H := P4QOpen;');
  L('  If H = 0 Then Exit;');
  L('  If P4QNext(H) Then P4RefCheck := P4QNum(H, 1) > 0;');
  L('  P4QFree(H);');
  L('End;');
  L('Function P4LockFile(Obj, Key : String) : String;');
  L('Var I : LongInt; S : String;');
  L('Begin');
  L('  S := P4Up(Obj) + ''_'' + P4Up(Key);');
  L('  For I := 1 To Length(S) Do');
  L('    If Not (S[I] In [''A''..''Z'', ''0''..''9'', ''_'']) Then S[I] := ''_'';');
  L('  If Length(S) > 60 Then S := Copy(S, 1, 60);');
  L('  P4LockFile := P4LockDir + ''\'' + S + ''.LCK'';');
  L('End;');
  L('Function P4FileExists(N : String) : Boolean;');
  L('Var F : File;');
  L('Begin');
  L('  Assign(F, N);');
  L('  {$I-} Reset(F, 1); {$I+}');
  L('  If IOResult = 0 Then Begin Close(F); P4FileExists := True; End Else P4FileExists := False;');
  L('End;');
  L('Function P4Enqueue(Obj, Key : String; Wait : LongInt) : LongInt;');
  L('Var N : String; F : Text; I : LongInt;');
  L('Begin');
  L('  N := P4LockFile(Obj, Key);');
  L('  For I := 1 To P4NLocks Do');
  L('    If P4Locks[I] = N Then Begin P4Enqueue := 0; Sys.SubRC := 0; Exit; End;');
  L('  While P4FileExists(N) And (Wait > 0) Do');
  L('  Begin');
  L('    P4Sleep(1000);');
  L('    Dec(Wait);');
  L('  End;');
  L('  If P4FileExists(N) Then Begin P4Enqueue := 4; Sys.SubRC := 4; Exit; End;');
  L('  Assign(F, N);');
  L('  {$I-} Rewrite(F); {$I+}');
  L('  If IOResult <> 0 Then Begin P4Enqueue := 8; Sys.SubRC := 8; Exit; End;');
  L('  WriteLn(F, Sys.UserName, '' '', Sys.ProgName, '' '', P4DateStr(Sys.Date), '' '', P4TimeStr(Sys.Time));');
  L('  Close(F);');
  L('  If P4NLocks < P4MaxLocks Then Begin Inc(P4NLocks); P4Locks[P4NLocks] := N; End;');
  L('  P4Enqueue := 0; Sys.SubRC := 0;');
  L('End;');
  L('Procedure P4Dequeue(Obj, Key : String);');
  L('Var N : String; F : File; I, J : LongInt;');
  L('Begin');
  L('  N := P4LockFile(Obj, Key);');
  L('  For I := 1 To P4NLocks Do');
  L('    If P4Locks[I] = N Then');
  L('    Begin');
  L('      Assign(F, N);');
  L('      {$I-} Erase(F); {$I+}');
  L('      If IOResult <> 0 Then ;');
  L('      For J := I To P4NLocks - 1 Do P4Locks[J] := P4Locks[J + 1];');
  L('      Dec(P4NLocks);');
  L('      Sys.SubRC := 0;');
  L('      Exit;');
  L('    End;');
  L('  Sys.SubRC := 4;');
  L('End;');
  L('Procedure P4DequeueAll;');
  L('Var F : File;');
  L('Begin');
  L('  While P4NLocks > 0 Do');
  L('  Begin');
  L('    Assign(F, P4Locks[P4NLocks]);');
  L('    {$I-} Erase(F); {$I+}');
  L('    If IOResult <> 0 Then ;');
  L('    Dec(P4NLocks);');
  L('  End;');
  L('End;');
  L('{ fichier P4AUTH.CFG : une ligne par droit');
  L('    utilisateur objet champ=valeur[,valeur...] [champ=valeur...]');
  L('  avec * pour tout utilisateur ou toute valeur ; sans fichier, tout est permis }');
  L('Function P4AuthValOk(L, Fld, V : String) : Boolean;');
  L('Var P, Q : LongInt; S, Item : String;');
  L('Begin');
  L('  P4AuthValOk := True;');
  L('  P := Pos('' '' + P4Up(Fld) + ''='', '' '' + P4Up(L));');
  L('  If P = 0 Then Exit;');
  L('  S := Copy(L, P + Length(Fld) + 1, 255);');
  L('  Q := Pos('' '', S);');
  L('  If Q > 0 Then S := Copy(S, 1, Q - 1);');
  L('  S := S + '','';');
  L('  P4AuthValOk := False;');
  L('  While S <> '''' Do');
  L('  Begin');
  L('    Item := P4Trim(Copy(S, 1, Pos('','', S) - 1));');
  L('    Delete(S, 1, Pos('','', S));');
  L('    If (Item = ''*'') Or P4CpMatch(V, Item) Then Begin P4AuthValOk := True; Exit; End;');
  L('  End;');
  L('End;');
  L('Function P4Authority(Obj, Ids : String) : LongInt;');
  L('Var F : Text; L, U, O, Rest, Pair, Fld, V : String; P, R : LongInt; Ok, Seen : Boolean;');
  L('Begin');
  L('  P4Authority := 0; Sys.SubRC := 0;');
  L('  Assign(F, P4AuthFile);');
  L('  {$I-} Reset(F); {$I+}');
  L('  If IOResult <> 0 Then Exit;');
  L('  R := 12; Seen := False;');
  L('  While Not Eof(F) Do');
  L('  Begin');
  L('    ReadLn(F, L);');
  L('    L := P4Trim(L);');
  L('    If (L = '''') Or (L[1] = '';'') Or (L[1] = ''#'') Then Continue;');
  L('    P := Pos('' '', L); If P = 0 Then Continue;');
  L('    U := Copy(L, 1, P - 1); Rest := P4Trim(Copy(L, P + 1, 255));');
  L('    P := Pos('' '', Rest + '' '');');
  L('    O := Copy(Rest, 1, P - 1); Rest := P4Trim(Copy(Rest, P + 1, 255));');
  L('    If P4Up(O) <> P4Up(Obj) Then Continue;');
  L('    Seen := True;');
  L('    If (U <> ''*'') And (P4Up(U) <> P4Up(Sys.UserName)) Then Continue;');
  L('    Ok := True;');
  L('    Pair := Ids + '';'';');
  L('    While (Pair <> '''') And Ok Do');
  L('    Begin');
  L('      P := Pos('';'', Pair);');
  L('      Fld := Copy(Pair, 1, P - 1); Delete(Pair, 1, P);');
  L('      If Pos(''='', Fld) = 0 Then Continue;');
  L('      V := Copy(Fld, Pos(''='', Fld) + 1, 80); Fld := Copy(Fld, 1, Pos(''='', Fld) - 1);');
  L('      If Not P4AuthValOk(Rest, Fld, V) Then Ok := False;');
  L('    End;');
  L('    If Ok Then Begin R := 0; Break; End;');
  L('  End;');
  L('  Close(F);');
  L('  If (R = 12) And Seen Then R := 4;');
  L('  P4Authority := R; Sys.SubRC := R;');
  L('End;');
  L('Procedure P4RegFM(Name : String; Pr : P4TFMProc; Remote : Boolean);');
  L('Begin');
  L('  If P4NFMs >= P4MaxFM Then Exit;');
  L('  Inc(P4NFMs);');
  L('  P4FMs[P4NFMs].Name := P4Up(Name);');
  L('  P4FMs[P4NFMs].Proc := Pr;');
  L('  P4FMs[P4NFMs].Remote := Remote;');
  L('End;');
  L('Procedure P4ParClear;');
  L('Begin');
  L('  P4ParN := 0;');
  L('End;');
  L('Procedure P4ParSet(K, V : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  K := P4Up(K);');
  L('  For I := 1 To P4ParN Do If P4ParK[I] = K Then Begin P4ParV[I] := V; Exit; End;');
  L('  If P4ParN >= P4MaxArgs Then Exit;');
  L('  Inc(P4ParN); P4ParK[P4ParN] := K; P4ParV[P4ParN] := V;');
  L('End;');
  L('Function P4ParHas(K : String) : Boolean;');
  L('Var I : LongInt;');
  L('Begin');
  L('  K := P4Up(K);');
  L('  P4ParHas := False;');
  L('  For I := 1 To P4ParN Do If P4ParK[I] = K Then P4ParHas := True;');
  L('End;');
  L('Function P4ParGet(K : String) : String;');
  L('Var I : LongInt;');
  L('Begin');
  L('  K := P4Up(K);');
  L('  P4ParGet := '''';');
  L('  For I := 1 To P4ParN Do If P4ParK[I] = K Then P4ParGet := P4ParV[I];');
  L('End;');
  L('Function P4ParNum(K : String; Def : Double) : Double;');
  L('Var Ok : Boolean; X : Double;');
  L('Begin');
  L('  If Not P4ParHas(K) Then Begin P4ParNum := Def; Exit; End;');
  L('  X := P4StrToReal(P4ParGet(K), Ok);');
  L('  P4ParNum := X;');
  L('End;');
  L('Function P4ParStr(K, Def : String) : String;');
  L('Begin');
  L('  If P4ParHas(K) Then P4ParStr := P4ParGet(K) Else P4ParStr := Def;');
  L('End;');
  L('Function P4RfcCall(Dest, Name : String) : LongInt; Forward;');
  L('Function P4CallFunction(Name, Dest : String) : LongInt;');
  L('Var I : LongInt; Pr : P4TFMProc;');
  L('Begin');
  L('  Name := P4Up(Name);');
  L('  If Dest <> '''' Then');
  L('  Begin');
  L('    P4CallFunction := P4RfcCall(Dest, Name);');
  L('    Exit;');
  L('  End;');
  L('  For I := 1 To P4NFMs Do');
  L('    If P4FMs[I].Name = Name Then');
  L('    Begin');
  L('      Pr := P4FMs[I].Proc;');
  L('      Sys.SubRC := 0;');
  L('      Pr;');
  L('      P4CallFunction := Sys.SubRC;');
  L('      Exit;');
  L('    End;');
  L('  P4CallFunction := 1;');
  L('  Sys.SubRC := 1;');
  L('  P4ShowMessage(''E'', ''module fonction inconnu : '' + Name);');
  L('End;');
  L('Procedure P4RegPar(Name, Lbl : String; Kind, Size, Dec_ : LongInt; P : Pointer; Req : Boolean; Def : String);');
  L('Begin');
  L('  If P4NPars >= P4MaxPar Then Exit;');
  L('  Inc(P4NPars);');
  L('  P4Pars[P4NPars].Name := P4Up(Name);');
  L('  If Lbl = '''' Then Lbl := Name;');
  L('  P4Pars[P4NPars].Lbl := Lbl;');
  L('  P4Pars[P4NPars].Kind := Kind; P4Pars[P4NPars].Size := Size; P4Pars[P4NPars].Dec := Dec_;');
  L('  P4Pars[P4NPars].P := P;');
  L('  P4Pars[P4NPars].IsSel := False; P4Pars[P4NPars].Req := Req; P4Pars[P4NPars].IsChk := Kind = P4K_BOOL;');
  L('  P4Pars[P4NPars].Def := Def;');
  L('  P4Pars[P4NPars].Edit := ''''; P4Pars[P4NPars].Edit2 := '''';');
  L('  P4HasSelScreen := True;');
  L('End;');
  L('Procedure P4RegSel(Name, Lbl : String; Kind, Size, Dec_ : LongInt; Var S : P4TSelOpt; Def : String);');
  L('Begin');
  L('  P4RegPar(Name, Lbl, Kind, Size, Dec_, @S, False, Def);');
  L('  P4Pars[P4NPars].IsSel := True; P4Pars[P4NPars].IsChk := False;');
  L('  P4SelInit(S, Kind, Size, Dec_);');
  L('End;');
  L('Function P4ParAssign(I : LongInt; V : String) : Boolean;');
  L('Begin');
  L('  If P4Pars[I].IsSel Then');
  L('  Begin');
  L('    P4SelParse(P4PSelOpt(P4Pars[I].P)^, V);');
  L('    P4ParAssign := True;');
  L('    Exit;');
  L('  End;');
  L('  If P4Up(V) = ''TODAY'' Then V := P4DateStr(Sys.Date);');
  L('  P4ParAssign := P4StrToVal(V, P4Pars[I].P, P4Pars[I].Kind, P4Pars[I].Size, P4Pars[I].Dec);');
End;

Procedure Rt25;
Begin
  L('End;');
  L('Function P4ParText(I : LongInt) : String;');
  L('Begin');
  L('  If P4Pars[I].IsSel Then P4ParText := P4SelText(P4PSelOpt(P4Pars[I].P)^)');
  L('  Else P4ParText := P4ValToStr(P4Pars[I].P, P4Pars[I].Kind, P4Pars[I].Size, P4Pars[I].Dec);');
  L('End;');
  L('Procedure P4ParDefaults;');
  L('Var I : LongInt; V : String;');
  L('Begin');
  L('  For I := 1 To P4NPars Do');
  L('  Begin');
  L('    If P4Pars[I].Def <> '''' Then P4ParAssign(I, P4Pars[I].Def);');
  L('    If P4Arg(P4Pars[I].Name, V) Then');
  L('      If Not P4ParAssign(I, V) Then');
  L('        P4ShowMessage(''W'', ''valeur invalide pour '' + P4Pars[I].Name + '' : '' + V);');
  L('  End;');
  L('End;');
  L('Function P4ParCheck(Var Msg : String) : Boolean;');
  L('Var I : LongInt; V : String;');
  L('Begin');
  L('  P4ParCheck := True;');
  L('  For I := 1 To P4NPars Do');
  L('    If P4Pars[I].Req And Not P4Pars[I].IsSel Then');
  L('    Begin');
  L('      V := P4Trim(P4ParText(I));');
  L('      If (V = '''') Or (V = ''0'') Or (V = ''0000-00-00'') Then');
  L('      Begin');
  L('        Msg := ''Le champ '' + P4Pars[I].Lbl + '' est obligatoire'';');
  L('        P4ParCheck := False;');
  L('        Exit;');
  L('      End;');
  L('    End;');
  L('End;');
  L('{ Aucun pilote externe : chaque protocole est parle directement sur TCP/IP');
  L('  (TCPIP32.DLL sous OS2-Zero) :');
  L('    PostgreSQL : protocole 3, authentification SCRAM-SHA-256, md5 ou en clair ;');
  L('    MariaDB / MySQL : protocole 4.1, mysql_native_password et le chemin');
  L('      rapide de caching_sha2_password ;');
  L('    SQL Server : TDS 7.4 sans chiffrement (ENCRYPT_NOT_SUP), ouverture de');
  L('      session SQL (utilisateur et mot de passe) ;');
  L('    Oracle : ORDS (REST-Enabled SQL, POST /ords/schema/_/sql, reponse JSON) ;');
  L('    ODBC : source de donnees decrite dans ODBC.INI (section [nom], cle Driver)');
  L('      et servie par l''un des pilotes ci-dessus ou par SQLite.');
  L('  RFC : appel d''un module fonction REMOTE d''un autre programme Pascal/4 lance');
  L('  avec /RFC:port (protocole texte, parametres nom=valeur). }');
  L('{$IFDEF OS2LX}');
  L('{$DEFINE P4NONET}');
  L('{$ENDIF}');
  L('{$IFDEF OS2PC}');
  L('{$IFNDEF P4NONET}');
  L('Function P4SkInit : LongInt; External ''TCPIP32'' Name ''sock_init'';');
  L('Function P4SkSocket(D, T, P : LongInt) : LongInt; External ''TCPIP32'' Name ''socket'';');
  L('Function P4SkConnect(S, A, L : LongInt) : LongInt; External ''TCPIP32'' Name ''connect'';');
  L('Function P4SkBind(S, A, L : LongInt) : LongInt; External ''TCPIP32'' Name ''bind'';');
  L('Function P4SkListen(S, B : LongInt) : LongInt; External ''TCPIP32'' Name ''listen'';');
  L('Function P4SkAccept(S, A, L : LongInt) : LongInt; External ''TCPIP32'' Name ''accept'';');
  L('Function P4SkSend(S, B, L, F : LongInt) : LongInt; External ''TCPIP32'' Name ''send'';');
  L('Function P4SkRecv(S, B, L, F : LongInt) : LongInt; External ''TCPIP32'' Name ''recv'';');
  L('Function P4SkClose(S : LongInt) : LongInt; External ''TCPIP32'' Name ''soclose'';');
  L('Function P4SkHost(P : LongInt) : LongInt; External ''TCPIP32'' Name ''gethostbyname'';');
  L('{$ENDIF}');
  L('{$ENDIF}');
  L('Type');
  L('  P4TBuf = Record');
  L('    P : P4PBytes;');
  L('    Len, Cap : LongInt;');
  L('  End;');
  L('  P4TH32 = Array[0..31] Of Byte;');
  L('  P4TH20 = Array[0..19] Of Byte;');
  L('  P4TH16 = Array[0..15] Of Byte;');
  L('  P4TSha = Record');
  L('    H : Array[0..7] Of LongInt;');
  L('    B : Array[0..63] Of Byte;');
  L('    N, T : LongInt;');
  L('  End;');
  L('  P4TRx = Record');
  L('    Sock, Pos, Len : LongInt;');
  L('    B : Array[0..4095] Of Byte;');
  L('  End;');
  L('Const');
  L('  P4ShK : Array[0..63] Of LongInt = (');
  L('    $428A2F98, $71374491, $B5C0FBCF, $E9B5DBA5, $3956C25B, $59F111F1, $923F82A4, $AB1C5ED5,');
  L('    $D807AA98, $12835B01, $243185BE, $550C7DC3, $72BE5D74, $80DEB1FE, $9BDC06A7, $C19BF174,');
  L('    $E49B69C1, $EFBE4786, $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,');
  L('    $983E5152, $A831C66D, $B00327C8, $BF597FC7, $C6E00BF3, $D5A79147, $06CA6351, $14292967,');
  L('    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, $81C2C92E, $92722C85,');
  L('    $A2BFE8A1, $A81A664B, $C24B8B70, $C76C51A3, $D192E819, $D6990624, $F40E3585, $106AA070,');
  L('    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,');
  L('    $748F82EE, $78A5636F, $84C87814, $8CC70208, $90BEFFFA, $A4506CEB, $BEF9A3F7, $C67178F2);');
  L('  P4ShIv : Array[0..7] Of LongInt = ($6A09E667, $BB67AE85, $3C6EF372, $A54FF53A, $510E527F, $9B05688C,');
  L('    $1F83D9AB, $5BE0CD19);');
  L('  P4Md5S : Array[0..63] Of Byte = (7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,');
  L('    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,');
  L('    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,');
  L('    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21);');
  L('  P4Md5T : Array[0..63] Of LongInt = (');
  L('    -680876936, -389564586, 606105819, -1044525330, -176418897, 1200080426, -1473231341, -45705983,');
  L('    1770035416, -1958414417, -42063, -1990404162, 1804603682, -40341101, -1502002290, 1236535329,');
  L('    -165796510, -1069501632, 643717713, -373897302, -701558691, 38016083, -660478335, -405537848,');
  L('    568446438, -1019803690, -187363961, 1163531501, -1444681467, -51403784, 1735328473, -1926607734,');
  L('    -378558, -2022574463, 1839030562, -35309556, -1530992060, 1272893353, -155497632, -1094730640,');
  L('    681279174, -358537222, -722521979, 76029189, -640364487, -421815835, 530742520, -995338651,');
  L('    -198630844, 1126891415, -1416354905, -57434055, 1700485571, -1894986606, -1051523, -2054922799,');
  L('    1873313359, -30611744, -1560198380, 1309151649, -145523070, -1120210379, 718787259, -343485551);');
  L('  P4B64 : String[64] = ''ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'';');
  L('  P4Hex : String[16] = ''0123456789abcdef'';');
  L('Var');
  L('  P4Rx : Array[0..P4MaxConn] Of P4TRx;');
  L('  P4MySeq : Array[1..P4MaxConn] Of LongInt;');
  L('  P4TdsTx : Array[1..P4MaxConn] Of Array[0..7] Of Byte;');
  L('  P4NetReady : Boolean;');
  L('  P4Kinds : Array[0..P4MaxCols] Of LongInt;');
  L('  P4Scale : Array[0..P4MaxCols] Of LongInt;');
  L('  P4TdsTyp : Array[0..P4MaxCols] Of LongInt;');
  L('  P4TdsMax : Array[0..P4MaxCols] Of LongInt;');
  L('Procedure P4BInit(Var B : P4TBuf);');
  L('Begin');
  L('  B.P := Nil; B.Len := 0; B.Cap := 0;');
  L('End;');
  L('Procedure P4BFree(Var B : P4TBuf);');
  L('Begin');
  L('  If B.P <> Nil Then FreeMem(B.P, B.Cap);');
  L('  P4BInit(B);');
  L('End;');
  L('Procedure P4BNeed(Var B : P4TBuf; N : LongInt);');
  L('Var NC : LongInt; NP : P4PBytes;');
  L('Begin');
  L('  If B.Len + N <= B.Cap Then Exit;');
  L('  NC := B.Cap * 2;');
  L('  If NC < B.Len + N + 256 Then NC := B.Len + N + 256;');
  L('  GetMem(NP, NC);');
  L('  If B.P <> Nil Then');
  L('  Begin');
  L('    If B.Len > 0 Then Move(B.P^, NP^, B.Len);');
  L('    FreeMem(B.P, B.Cap);');
  L('  End;');
  L('  B.P := NP; B.Cap := NC;');
  L('End;');
  L('Procedure P4BByte(Var B : P4TBuf; V : LongInt);');
  L('Begin');
  L('  P4BNeed(B, 1);');
  L('  B.P^[B.Len] := V And 255;');
  L('  Inc(B.Len);');
  L('End;');
  L('Procedure P4BMem(Var B : P4TBuf; P : P4PBytes; N : LongInt);');
  L('Begin');
  L('  If N <= 0 Then Exit;');
  L('  P4BNeed(B, N);');
  L('  Move(P^, B.P^[B.Len], N);');
  L('  B.Len := B.Len + N;');
  L('End;');
  L('Procedure P4BStr(Var B : P4TBuf; S : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do P4BByte(B, Ord(S[I]));');
  L('End;');
  L('Procedure P4BZ(Var B : P4TBuf; S : String);');
  L('Begin');
  L('  P4BStr(B, S);');
  L('  P4BByte(B, 0);');
  L('End;');
  L('Procedure P4B16LE(Var B : P4TBuf; V : LongInt);');
  L('Begin');
  L('  P4BByte(B, V); P4BByte(B, V Shr 8);');
  L('End;');
  L('Procedure P4B32LE(Var B : P4TBuf; V : LongInt);');
  L('Begin');
  L('  P4BByte(B, V); P4BByte(B, V Shr 8); P4BByte(B, V Shr 16); P4BByte(B, V Shr 24);');
  L('End;');
  L('Procedure P4B16BE(Var B : P4TBuf; V : LongInt);');
  L('Begin');
  L('  P4BByte(B, V Shr 8); P4BByte(B, V);');
  L('End;');
  L('Procedure P4B32BE(Var B : P4TBuf; V : LongInt);');
  L('Begin');
  L('  P4BByte(B, V Shr 24); P4BByte(B, V Shr 16); P4BByte(B, V Shr 8); P4BByte(B, V);');
  L('End;');
  L('Function P4G16LE(P : P4PBytes; I : LongInt) : LongInt;');
  L('Begin');
  L('  P4G16LE := P^[I] Or (P^[I + 1] Shl 8);');
  L('End;');
  L('Function P4G32LE(P : P4PBytes; I : LongInt) : LongInt;');
  L('Begin');
  L('  P4G32LE := P^[I] Or (P^[I + 1] Shl 8) Or (P^[I + 2] Shl 16) Or (P^[I + 3] Shl 24);');
  L('End;');
  L('Function P4G16BE(P : P4PBytes; I : LongInt) : LongInt;');
  L('Begin');
  L('  P4G16BE := (P^[I] Shl 8) Or P^[I + 1];');
  L('End;');
  L('Function P4G32BE(P : P4PBytes; I : LongInt) : LongInt;');
  L('Begin');
  L('  P4G32BE := (P^[I] Shl 24) Or (P^[I + 1] Shl 16) Or (P^[I + 2] Shl 8) Or P^[I + 3];');
  L('End;');
  L('Procedure P4BFromU(Var B : P4TBuf; U : LongInt);');
  L('Var J, C : LongInt;');
  L('Begin');
  L('  If U < 128 Then C := U');
  L('  Else');
  L('  Begin');
  L('    C := Ord(''?'');');
  L('    For J := 128 To 255 Do If P4Cp850[J] = U Then Begin C := J; Break; End;');
  L('  End;');
  L('  P4BByte(B, C);');
  L('End;');
  L('Procedure P4BUtf8(Var B : P4TBuf; C : LongInt);');
  L('Var U : LongInt;');
  L('Begin');
  L('  If C < 128 Then U := C Else U := P4Cp850[C];');
  L('  If U < $80 Then P4BByte(B, U)');
  L('  Else If U < $800 Then');
  L('  Begin');
  L('    P4BByte(B, $C0 Or (U Shr 6)); P4BByte(B, $80 Or (U And $3F));');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    P4BByte(B, $E0 Or (U Shr 12)); P4BByte(B, $80 Or ((U Shr 6) And $3F)); P4BByte(B, $80 Or (U And $3F));');
  L('  End;');
  L('End;');
  L('Procedure P4BUtf8Str(Var B : P4TBuf; S : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do P4BUtf8(B, Ord(S[I]));');
  L('End;');
  L('Procedure P4BUcs2(Var B : P4TBuf; C : LongInt);');
  L('Var U : LongInt;');
  L('Begin');
  L('  If C < 128 Then U := C Else U := P4Cp850[C];');
  L('  P4B16LE(B, U);');
  L('End;');
  L('Procedure P4BUcs2Str(Var B : P4TBuf; S : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do P4BUcs2(B, Ord(S[I]));');
  L('End;');
  L('Procedure P4DecUtf8(Var B : P4TBuf; P : P4PBytes; N : LongInt);');
  L('Var I, U : LongInt;');
  L('Begin');
  L('  I := 0;');
  L('  While I < N Do');
  L('  Begin');
  L('    If P^[I] < $80 Then Begin U := P^[I]; Inc(I); End');
  L('    Else If ((P^[I] And $E0) = $C0) And (I + 1 < N) Then');
  L('    Begin');
  L('      U := ((P^[I] And $1F) Shl 6) Or (P^[I + 1] And $3F); I := I + 2;');
  L('    End');
  L('    Else If ((P^[I] And $F0) = $E0) And (I + 2 < N) Then');
  L('    Begin');
  L('      U := ((P^[I] And $0F) Shl 12) Or ((P^[I + 1] And $3F) Shl 6) Or (P^[I + 2] And $3F); I := I + 3;');
  L('    End');
  L('    Else Begin U := $3F; I := I + 1; While (I < N) And ((P^[I] And $C0) = $80) Do Inc(I); End;');
End;

Procedure Rt26;
Begin
  L('    P4BFromU(B, U);');
  L('  End;');
  L('End;');
  L('Procedure P4DecUcs2(Var B : P4TBuf; P : P4PBytes; N : LongInt);');
  L('Var I : LongInt;');
  L('Begin');
  L('  I := 0;');
  L('  While I + 1 < N Do');
  L('  Begin');
  L('    P4BFromU(B, P4G16LE(P, I));');
  L('    I := I + 2;');
  L('  End;');
  L('End;');
  L('Procedure P4DecLatin(Var B : P4TBuf; P : P4PBytes; N : LongInt);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 0 To N - 1 Do P4BFromU(B, P^[I]);');
  L('End;');
  L('Function P4BufToStr(Var B : P4TBuf) : String;');
  L('Var S : String; N : LongInt;');
  L('Begin');
  L('  N := B.Len; If N > 255 Then N := 255;');
  L('  S[0] := Chr(N);');
  L('  If N > 0 Then Move(B.P^, S[1], N);');
  L('  P4BufToStr := S;');
  L('End;');
  L('Procedure P4SetNetVal(Var V : P4TVal; Var B : P4TBuf; Kind : LongInt);');
  L('Var S : String; X : Double; C : Integer; L : P4PLong;');
  L('Begin');
  L('  If ((Kind = 1) Or (Kind = 2)) And (B.Len < 80) Then');
  L('  Begin');
  L('    S := P4Trim(P4BufToStr(B));');
  L('    Val(S, X, C);');
  L('    If (C = 0) And (S <> '''') Then Begin P4ValSetNum(V, X, Kind = 1); Exit; End;');
  L('  End;');
  L('  If B.Len = 0 Then Begin P4ValSetText(V, ''''); Exit; End;');
  L('  L := P4NewLong(B.P^, B.Len);');
  L('  P4ValSetLong(V, L, False);');
  L('End;');
  L('Function P4Hex2(V : LongInt) : String;');
  L('Begin');
  L('  P4Hex2 := P4Hex[((V Shr 4) And 15) + 1] + P4Hex[(V And 15) + 1];');
  L('End;');
  L('Function P4Sr(X, N : LongInt) : LongInt;');
  L('Begin');
  L('  If N <= 0 Then P4Sr := X Else P4Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));');
  L('End;');
  L('Function P4Rol(X, N : LongInt) : LongInt;');
  L('Begin');
  L('  P4Rol := (X Shl N) Or P4Sr(X, 32 - N);');
  L('End;');
  L('Function P4Ror(X, N : LongInt) : LongInt;');
  L('Begin');
  L('  P4Ror := P4Sr(X, N) Or (X Shl (32 - N));');
  L('End;');
  L('Procedure P4ShaInit(Var C : P4TSha);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 0 To 7 Do C.H[I] := P4ShIv[I];');
  L('  C.N := 0; C.T := 0;');
  L('End;');
  L('Procedure P4ShaBlock(Var C : P4TSha);');
  L('Var W : Array[0..63] Of LongInt; A, B, Cc, D, E, F, G, H, T1, T2, I, X : LongInt;');
  L('Begin');
  L('  For I := 0 To 15 Do');
  L('    W[I] := (C.B[I * 4] Shl 24) Or (C.B[I * 4 + 1] Shl 16) Or (C.B[I * 4 + 2] Shl 8) Or C.B[I * 4 + 3];');
  L('  For I := 16 To 63 Do');
  L('  Begin');
  L('    X := W[I - 15];');
  L('    T1 := P4Ror(X, 7) Xor P4Ror(X, 18) Xor P4Sr(X, 3);');
  L('    X := W[I - 2];');
  L('    T2 := P4Ror(X, 17) Xor P4Ror(X, 19) Xor P4Sr(X, 10);');
  L('    W[I] := W[I - 16] + T1 + W[I - 7] + T2;');
  L('  End;');
  L('  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];');
  L('  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];');
  L('  For I := 0 To 63 Do');
  L('  Begin');
  L('    T1 := H + (P4Ror(E, 6) Xor P4Ror(E, 11) Xor P4Ror(E, 25)) + ((E And F) Xor ((Not E) And G)) + P4ShK[I] + W[I];');
  L('    T2 := (P4Ror(A, 2) Xor P4Ror(A, 13) Xor P4Ror(A, 22)) + ((A And B) Xor (A And Cc) Xor (B And Cc));');
  L('    H := G; G := F; F := E; E := D + T1;');
  L('    D := Cc; Cc := B; B := A; A := T1 + T2;');
  L('  End;');
  L('  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;');
  L('  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;');
  L('End;');
  L('Procedure P4ShaUpd(Var C : P4TSha; P : P4PBytes; N : LongInt);');
  L('Var K : LongInt;');
  L('Begin');
  L('  For K := 0 To N - 1 Do');
  L('  Begin');
  L('    C.B[C.N] := P^[K];');
  L('    Inc(C.N);');
  L('    If C.N = 64 Then Begin P4ShaBlock(C); C.N := 0; End;');
  L('  End;');
  L('  C.T := C.T + N;');
  L('End;');
  L('Procedure P4ShaFinal(Var C0 : P4TSha; Var Out_ : P4TH32);');
  L('Var C : P4TSha; L, I, V : LongInt; Pd : Array[0..71] Of Byte;');
  L('Begin');
  L('  C := C0;');
  L('  L := C.T;');
  L('  Pd[0] := $80;');
  L('  I := 1;');
  L('  While ((C.N + I) Mod 64) <> 56 Do Begin Pd[I] := 0; Inc(I); End;');
  L('  Pd[I] := 0; Pd[I + 1] := 0; Pd[I + 2] := 0; Pd[I + 3] := P4Sr(L, 29);');
  L('  V := L Shl 3;');
  L('  Pd[I + 4] := P4Sr(V, 24); Pd[I + 5] := P4Sr(V, 16) And 255; Pd[I + 6] := P4Sr(V, 8) And 255; Pd[I + 7] := V And 255;');
  L('  P4ShaUpd(C, @Pd, I + 8);');
  L('  For I := 0 To 7 Do');
  L('  Begin');
  L('    V := C.H[I];');
  L('    Out_[I * 4] := P4Sr(V, 24); Out_[I * 4 + 1] := P4Sr(V, 16) And 255;');
  L('    Out_[I * 4 + 2] := P4Sr(V, 8) And 255; Out_[I * 4 + 3] := V And 255;');
  L('  End;');
  L('End;');
  L('Procedure P4Sha256(P : P4PBytes; N : LongInt; Var Out_ : P4TH32);');
  L('Var C : P4TSha;');
  L('Begin');
  L('  P4ShaInit(C);');
  L('  P4ShaUpd(C, P, N);');
  L('  P4ShaFinal(C, Out_);');
  L('End;');
  L('Procedure P4Hmac(K : P4PBytes; KN : LongInt; M : P4PBytes; MN : LongInt; Var Out_ : P4TH32);');
  L('Var Kb : Array[0..63] Of Byte; I : LongInt; C : P4TSha; Inner : P4TH32;');
  L('Begin');
  L('  For I := 0 To 63 Do Kb[I] := 0;');
  L('  If KN > 64 Then');
  L('  Begin');
  L('    P4Sha256(K, KN, Inner);');
  L('    For I := 0 To 31 Do Kb[I] := Inner[I];');
  L('  End');
  L('  Else');
  L('    For I := 0 To KN - 1 Do Kb[I] := K^[I];');
  L('  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;');
  L('  P4ShaInit(C);');
  L('  P4ShaUpd(C, @Kb, 64);');
  L('  P4ShaUpd(C, M, MN);');
  L('  P4ShaFinal(C, Inner);');
  L('  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;');
  L('  P4ShaInit(C);');
  L('  P4ShaUpd(C, @Kb, 64);');
  L('  P4ShaUpd(C, @Inner, 32);');
  L('  P4ShaFinal(C, Out_);');
  L('End;');
  L('Procedure P4Pbkdf2(Pw : P4PBytes; PwN : LongInt; Salt : P4PBytes; SaltN, Iter : LongInt; Var Out_ : P4TH32);');
  L('Var U, T : P4TH32; M : P4TBuf; I, K : LongInt;');
  L('Begin');
  L('  P4BInit(M);');
  L('  P4BMem(M, Salt, SaltN);');
  L('  P4B32BE(M, 1);');
  L('  P4Hmac(Pw, PwN, M.P, M.Len, U);');
  L('  T := U;');
  L('  For I := 2 To Iter Do');
  L('  Begin');
  L('    P4Hmac(Pw, PwN, @U, 32, U);');
  L('    For K := 0 To 31 Do T[K] := T[K] Xor U[K];');
  L('  End;');
  L('  Out_ := T;');
  L('  P4BFree(M);');
  L('End;');
  L('Procedure P4Md5(P : P4PBytes; N : LongInt; Var Out_ : P4TH16);');
  L('Var M : Array[0..15] Of LongInt; Blk : Array[0..63] Of Byte;');
  L('    A0, B0, C0, D0, A, B, C, D, F, G, K, I, Tot, Tmp : LongInt;');
  L('Begin');
  L('  A0 := $67452301; B0 := LongInt($EFCDAB89); C0 := LongInt($98BADCFE); D0 := $10325476;');
  L('  Tot := ((N + 8) Div 64 + 1) * 64;');
  L('  K := 0;');
  L('  While K < Tot Do');
  L('  Begin');
  L('    For I := 0 To 63 Do');
  L('      If K + I < N Then Blk[I] := P^[K + I] Else If K + I = N Then Blk[I] := $80 Else Blk[I] := 0;');
  L('    If K + 64 = Tot Then');
  L('    Begin');
  L('      Blk[56] := (N Shl 3) And 255; Blk[57] := (N Shr 5) And 255; Blk[58] := (N Shr 13) And 255;');
  L('      Blk[59] := (N Shr 21) And 255; Blk[60] := P4Sr(N, 29);');
  L('    End;');
  L('    For I := 0 To 15 Do');
  L('      M[I] := Blk[I * 4] Or (Blk[I * 4 + 1] Shl 8) Or (Blk[I * 4 + 2] Shl 16) Or (Blk[I * 4 + 3] Shl 24);');
  L('    A := A0; B := B0; C := C0; D := D0;');
  L('    For I := 0 To 63 Do');
  L('    Begin');
  L('      If I < 16 Then Begin F := (B And C) Or ((Not B) And D); G := I; End');
  L('      Else If I < 32 Then Begin F := (D And B) Or ((Not D) And C); G := (5 * I + 1) And 15; End');
  L('      Else If I < 48 Then Begin F := B Xor C Xor D; G := (3 * I + 5) And 15; End');
  L('      Else Begin F := C Xor (B Or (Not D)); G := (7 * I) And 15; End;');
  L('      Tmp := D; D := C; C := B;');
  L('      B := B + P4Rol(A + F + P4Md5T[I] + M[G], P4Md5S[I]);');
  L('      A := Tmp;');
  L('    End;');
  L('    A0 := A0 + A; B0 := B0 + B; C0 := C0 + C; D0 := D0 + D;');
  L('    K := K + 64;');
  L('  End;');
  L('  For I := 0 To 3 Do');
  L('  Begin');
  L('    Out_[I] := P4Sr(A0, I * 8) And 255; Out_[4 + I] := P4Sr(B0, I * 8) And 255;');
  L('    Out_[8 + I] := P4Sr(C0, I * 8) And 255; Out_[12 + I] := P4Sr(D0, I * 8) And 255;');
  L('  End;');
  L('End;');
  L('Procedure P4Sha1(P : P4PBytes; N : LongInt; Var Out_ : P4TH20);');
  L('Var H : Array[0..4] Of LongInt; W : Array[0..79] Of LongInt; Blk : Array[0..63] Of Byte;');
  L('    A, B, C, D, E, F, K, I, Tot, Tmp, Kc : LongInt;');
  L('Begin');
  L('  H[0] := $67452301; H[1] := LongInt($EFCDAB89); H[2] := LongInt($98BADCFE); H[3] := $10325476;');
  L('  H[4] := LongInt($C3D2E1F0);');
  L('  Tot := ((N + 8) Div 64 + 1) * 64;');
  L('  K := 0;');
  L('  While K < Tot Do');
  L('  Begin');
  L('    For I := 0 To 63 Do');
  L('      If K + I < N Then Blk[I] := P^[K + I] Else If K + I = N Then Blk[I] := $80 Else Blk[I] := 0;');
  L('    If K + 64 = Tot Then');
  L('    Begin');
  L('      Blk[59] := P4Sr(N, 29); Blk[60] := (N Shr 21) And 255; Blk[61] := (N Shr 13) And 255;');
  L('      Blk[62] := (N Shr 5) And 255; Blk[63] := (N Shl 3) And 255;');
  L('    End;');
  L('    For I := 0 To 15 Do');
  L('      W[I] := (Blk[I * 4] Shl 24) Or (Blk[I * 4 + 1] Shl 16) Or (Blk[I * 4 + 2] Shl 8) Or Blk[I * 4 + 3];');
  L('    For I := 16 To 79 Do W[I] := P4Rol(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);');
  L('    A := H[0]; B := H[1]; C := H[2]; D := H[3]; E := H[4];');
  L('    For I := 0 To 79 Do');
  L('    Begin');
  L('      If I < 20 Then Begin F := (B And C) Or ((Not B) And D); Kc := $5A827999; End');
  L('      Else If I < 40 Then Begin F := B Xor C Xor D; Kc := $6ED9EBA1; End');
  L('      Else If I < 60 Then Begin F := (B And C) Or (B And D) Or (C And D); Kc := LongInt($8F1BBCDC); End');
  L('      Else Begin F := B Xor C Xor D; Kc := LongInt($CA62C1D6); End;');
  L('      Tmp := P4Rol(A, 5) + F + E + Kc + W[I];');
  L('      E := D; D := C; C := P4Rol(B, 30); B := A; A := Tmp;');
  L('    End;');
  L('    H[0] := H[0] + A; H[1] := H[1] + B; H[2] := H[2] + C; H[3] := H[3] + D; H[4] := H[4] + E;');
  L('    K := K + 64;');
  L('  End;');
  L('  For I := 0 To 4 Do');
  L('  Begin');
  L('    Out_[I * 4] := P4Sr(H[I], 24); Out_[I * 4 + 1] := P4Sr(H[I], 16) And 255;');
  L('    Out_[I * 4 + 2] := P4Sr(H[I], 8) And 255; Out_[I * 4 + 3] := H[I] And 255;');
  L('  End;');
  L('End;');
  L('Function P4B64Enc(P : P4PBytes; N : LongInt) : String;');
  L('Var S : String; I, V : LongInt;');
  L('Begin');
  L('  S := '''';');
  L('  I := 0;');
  L('  While I < N Do');
  L('  Begin');
  L('    V := P^[I] Shl 16;');
  L('    If I + 1 < N Then V := V Or (P^[I + 1] Shl 8);');
  L('    If I + 2 < N Then V := V Or P^[I + 2];');
  L('    S := S + P4B64[((V Shr 18) And 63) + 1] + P4B64[((V Shr 12) And 63) + 1];');
  L('    If I + 1 < N Then S := S + P4B64[((V Shr 6) And 63) + 1] Else S := S + ''='';');
End;

Procedure Rt27;
Begin
  L('    If I + 2 < N Then S := S + P4B64[(V And 63) + 1] Else S := S + ''='';');
  L('    I := I + 3;');
  L('    If Length(S) > 250 Then Break;');
  L('  End;');
  L('  P4B64Enc := S;');
  L('End;');
  L('Procedure P4B64Dec(S : String; Var B : P4TBuf);');
  L('Var I, V, N, C : LongInt;');
  L('Begin');
  L('  V := 0; N := 0;');
  L('  For I := 1 To Length(S) Do');
  L('  Begin');
  L('    C := Pos(S[I], P4B64) - 1;');
  L('    If C < 0 Then Continue;');
  L('    V := (V Shl 6) Or C;');
  L('    Inc(N);');
  L('    If N = 4 Then');
  L('    Begin');
  L('      P4BByte(B, V Shr 16); P4BByte(B, V Shr 8); P4BByte(B, V);');
  L('      V := 0; N := 0;');
  L('    End;');
  L('  End;');
  L('  If N = 2 Then P4BByte(B, V Shr 4)');
  L('  Else If N = 3 Then Begin P4BByte(B, V Shr 10); P4BByte(B, V Shr 2); End;');
  L('End;');
  L('Function P4IpParse(H : String) : LongInt;');
  L('Var I, N, V, Part : LongInt;');
  L('Begin');
  L('  P4IpParse := 0;');
  L('  V := 0; N := 0; Part := -1;');
  L('  For I := 1 To Length(H) + 1 Do');
  L('  Begin');
  L('    If (I <= Length(H)) And (H[I] >= ''0'') And (H[I] <= ''9'') Then');
  L('    Begin');
  L('      If Part < 0 Then Part := 0;');
  L('      Part := Part * 10 + Ord(H[I]) - 48;');
  L('      If Part > 255 Then Exit;');
  L('    End');
  L('    Else If (I > Length(H)) Or (H[I] = ''.'') Then');
  L('    Begin');
  L('      If Part < 0 Then Exit;');
  L('      V := (V Shl 8) Or Part; Inc(N); Part := -1;');
  L('    End');
  L('    Else Exit;');
  L('  End;');
  L('  If N = 4 Then P4IpParse := V;');
  L('End;');
  L('Function P4HostIp(H : String) : LongInt;');
  L('{$IFDEF OS2PC}{$IFNDEF P4NONET}');
  L('Var A, L, I : LongInt; P : P4PBytes; Z : Array[0..255] Of Char;');
  L('{$ENDIF}{$ENDIF}');
  L('Begin');
  L('  If (P4Lo(H) = ''localhost'') Or (H = '''') Then Begin P4HostIp := $7F000001; Exit; End;');
  L('  P4HostIp := P4IpParse(H);');
  L('  {$IFDEF OS2PC}{$IFNDEF P4NONET}');
  L('  If P4IpParse(H) <> 0 Then Exit;');
  L('  For I := 1 To Length(H) Do Z[I - 1] := H[I];');
  L('  Z[Length(H)] := Chr(0);');
  L('  A := P4SkHost(LongInt(@Z));');
  L('  If A = 0 Then Exit;');
  L('  P := Pointer(A);');
  L('  L := P^[16] Or (P^[17] Shl 8) Or (P^[18] Shl 16) Or (P^[19] Shl 24);');
  L('  If L = 0 Then Exit;');
  L('  P := Pointer(L);');
  L('  A := P^[0] Or (P^[1] Shl 8) Or (P^[2] Shl 16) Or (P^[3] Shl 24);');
  L('  If A = 0 Then Exit;');
  L('  P := Pointer(A);');
  L('  P4HostIp := (P^[0] Shl 24) Or (P^[1] Shl 16) Or (P^[2] Shl 8) Or P^[3];');
  L('  {$ENDIF}{$ENDIF}');
  L('End;');
  L('Function P4NetOpen(K : LongInt; Host : String; Port : LongInt) : Boolean;');
  L('Var Ip, S : LongInt;');
  L('{$IFDEF OS2PC}');
  L('    A : Array[0..15] Of Byte; I : LongInt;');
  L('{$ELSE}');
  L('    A : TInetSockAddr;');
  L('{$ENDIF}');
  L('Begin');
  L('  P4NetOpen := False;');
  L('  P4Rx[K].Sock := -1; P4Rx[K].Pos := 0; P4Rx[K].Len := 0;');
  L('  {$IFDEF P4NONET}');
  L('  P4SqlErrMsg := ''pas de r''#130''seau dans un ex''#130''cutable LX'';');
  L('  Exit;');
  L('  {$ELSE}');
  L('  Ip := P4HostIp(Host);');
  L('  If Ip = 0 Then Begin P4SqlErrMsg := ''h''#147''te inconnu : '' + Host; Exit; End;');
  L('  {$IFDEF OS2PC}');
  L('  If Not P4NetReady Then Begin P4SkInit; P4NetReady := True; End;');
  L('  S := P4SkSocket(2, 1, 0);');
  L('  If S < 0 Then Begin P4SqlErrMsg := ''socket impossible (TCP/IP absent ?)''; Exit; End;');
  L('  For I := 0 To 15 Do A[I] := 0;');
  L('  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;');
  L('  A[4] := P4Sr(Ip, 24); A[5] := P4Sr(Ip, 16) And 255; A[6] := P4Sr(Ip, 8) And 255; A[7] := Ip And 255;');
  L('  If P4SkConnect(S, LongInt(@A), 16) <> 0 Then');
  L('  Begin');
  L('    P4SkClose(S);');
  L('    P4SqlErrMsg := ''connexion refus''#130''e par '' + Host + '':'' + P4IntStr(Port);');
  L('    Exit;');
  L('  End;');
  L('  {$ELSE}');
  L('  S := fpSocket(AF_INET, SOCK_STREAM, 0);');
  L('  If S < 0 Then Begin P4SqlErrMsg := ''socket impossible''; Exit; End;');
  L('  FillChar(A, SizeOf(A), 0);');
  L('  A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := htonl(LongWord(Ip));');
  L('  If fpConnect(S, @A, SizeOf(A)) <> 0 Then');
  L('  Begin');
  L('    CloseSocket(S);');
  L('    P4SqlErrMsg := ''connexion refus''#130''e par '' + Host + '':'' + P4IntStr(Port);');
  L('    Exit;');
  L('  End;');
  L('  {$ENDIF}');
  L('  P4Rx[K].Sock := S;');
  L('  P4NetOpen := True;');
  L('  {$ENDIF}');
  L('End;');
  L('Procedure P4NetShut(K : LongInt);');
  L('Begin');
  L('  {$IFNDEF P4NONET}');
  L('  If P4Rx[K].Sock >= 0 Then');
  L('  Begin');
  L('    {$IFDEF OS2PC}');
  L('    P4SkClose(P4Rx[K].Sock);');
  L('    {$ELSE}');
  L('    CloseSocket(P4Rx[K].Sock);');
  L('    {$ENDIF}');
  L('  End;');
  L('  {$ENDIF}');
  L('  P4Rx[K].Sock := -1;');
  L('End;');
  L('Function P4NetSend(K : LongInt; Var B : P4TBuf) : Boolean;');
  L('Var Done, R : LongInt;');
  L('Begin');
  L('  P4NetSend := False;');
  L('  Done := 0;');
  L('  While Done < B.Len Do');
  L('  Begin');
  L('    R := -1;');
  L('    {$IFNDEF P4NONET}');
  L('    {$IFDEF OS2PC}');
  L('    R := P4SkSend(P4Rx[K].Sock, LongInt(@B.P^[Done]), B.Len - Done, 0);');
  L('    {$ELSE}');
  L('    R := fpSend(P4Rx[K].Sock, @B.P^[Done], B.Len - Done, MSG_NOSIGNAL);');
  L('    {$ENDIF}');
  L('    {$ENDIF}');
  L('    If R <= 0 Then Begin P4SqlErrMsg := ''connexion interrompue (envoi)''; Exit; End;');
  L('    Done := Done + R;');
  L('  End;');
  L('  P4NetSend := True;');
  L('End;');
  L('Function P4NetRead(K : LongInt; P : P4PBytes; N : LongInt) : Boolean;');
  L('Var Got, C, R : LongInt;');
  L('Begin');
  L('  P4NetRead := False;');
  L('  Got := 0;');
  L('  While Got < N Do');
  L('  Begin');
  L('    If P4Rx[K].Pos >= P4Rx[K].Len Then');
  L('    Begin');
  L('      R := -1;');
  L('      {$IFNDEF P4NONET}');
  L('      {$IFDEF OS2PC}');
  L('      R := P4SkRecv(P4Rx[K].Sock, LongInt(@P4Rx[K].B), SizeOf(P4Rx[K].B), 0);');
  L('      {$ELSE}');
  L('      R := fpRecv(P4Rx[K].Sock, @P4Rx[K].B, SizeOf(P4Rx[K].B), 0);');
  L('      {$ENDIF}');
  L('      {$ENDIF}');
  L('      If R <= 0 Then Begin P4SqlErrMsg := ''connexion interrompue par le serveur''; Exit; End;');
  L('      P4Rx[K].Pos := 0; P4Rx[K].Len := R;');
  L('    End;');
  L('    C := P4Rx[K].Len - P4Rx[K].Pos;');
  L('    If C > N - Got Then C := N - Got;');
  L('    Move(P4Rx[K].B[P4Rx[K].Pos], P^[Got], C);');
  L('    P4Rx[K].Pos := P4Rx[K].Pos + C;');
  L('    Got := Got + C;');
  L('  End;');
  L('  P4NetRead := True;');
  L('End;');
  L('Function P4NetLine(K : LongInt; Var B : P4TBuf) : Boolean;');
  L('Var C : Array[0..0] Of Byte;');
  L('Begin');
  L('  P4NetLine := False;');
  L('  B.Len := 0;');
  L('  While True Do');
  L('  Begin');
  L('    If Not P4NetRead(K, @C, 1) Then Begin If B.Len > 0 Then P4NetLine := True; Exit; End;');
  L('    If C[0] = 10 Then Break;');
  L('    If C[0] <> 13 Then P4BByte(B, C[0]);');
  L('  End;');
  L('  P4NetLine := True;');
  L('End;');
  L('Function P4CK(C : LongInt; Keys : String) : String;');
  L('Var K, V : String; P : LongInt;');
  L('Begin');
  L('  P4CK := '''';');
  L('  Keys := Keys + ''|'';');
  L('  While Keys <> '''' Do');
  L('  Begin');
  L('    P := Pos(''|'', Keys);');
  L('    K := Copy(Keys, 1, P - 1); Delete(Keys, 1, P);');
  L('    V := P4ConnKey(P4Conns[C].Info, K);');
  L('    If V <> '''' Then Begin P4CK := V; Exit; End;');
  L('  End;');
  L('End;');
  L('Function P4CStr(P : P4PBytes; Var I : LongInt; N : LongInt) : String;');
  L('Var A : LongInt; B : P4TBuf;');
  L('Begin');
  L('  A := I;');
  L('  While (I < N) And (P^[I] <> 0) Do Inc(I);');
  L('  P4BInit(B);');
  L('  P4DecUtf8(B, @P^[A], I - A);');
  L('  P4CStr := P4BufToStr(B);');
  L('  P4BFree(B);');
  L('  If I < N Then Inc(I);');
  L('End;');
  L('Function P4LastNum(S : String) : LongInt;');
  L('Var I, V, M : LongInt;');
  L('Begin');
  L('  V := 0; M := 1; I := Length(S);');
  L('  While (I > 0) And (S[I] >= ''0'') And (S[I] <= ''9'') Do');
  L('  Begin');
  L('    V := V + (Ord(S[I]) - 48) * M; M := M * 10; Dec(I);');
  L('  End;');
  L('  P4LastNum := V;');
  L('End;');
  L('Function P4PgSend(K, Typ : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var B : P4TBuf;');
  L('Begin');
  L('  P4BInit(B);');
  L('  If Typ <> 0 Then P4BByte(B, Typ);');
  L('  P4B32BE(B, Body.Len + 4);');
  L('  P4BMem(B, Body.P, Body.Len);');
  L('  P4PgSend := P4NetSend(K, B);');
  L('  P4BFree(B);');
  L('End;');
  L('Function P4PgRead(K : LongInt; Var Typ : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var H : Array[0..4] Of Byte; N : LongInt;');
  L('Begin');
  L('  P4PgRead := False;');
  L('  If Not P4NetRead(K, @H, 5) Then Exit;');
  L('  Typ := H[0];');
  L('  N := P4G32BE(@H, 1) - 4;');
  L('  If (N < 0) Or (N > 67108864) Then Begin P4SqlErrMsg := ''PostgreSQL : message incorrect''; Exit; End;');
  L('  Body.Len := 0;');
  L('  P4BNeed(Body, N + 1);');
  L('  If N > 0 Then If Not P4NetRead(K, Body.P, N) Then Exit;');
  L('  Body.Len := N;');
  L('  Body.P^[N] := 0;');
  L('  P4PgRead := True;');
  L('End;');
  L('Function P4PgErr(Var B : P4TBuf) : String;');
End;

Procedure Rt28;
Begin
  L('Var I, F : LongInt; S, M, C : String;');
  L('Begin');
  L('  I := 0; M := ''''; C := '''';');
  L('  While (I < B.Len) And (B.P^[I] <> 0) Do');
  L('  Begin');
  L('    F := B.P^[I]; Inc(I);');
  L('    S := P4CStr(B.P, I, B.Len);');
  L('    If F = Ord(''M'') Then M := S Else If F = Ord(''C'') Then C := S;');
  L('  End;');
  L('  If C <> '''' Then M := M + '' ('' + C + '')'';');
  L('  P4PgErr := ''PostgreSQL : '' + M;');
  L('End;');
  L('Function P4ScramAttr(S : String; A : Char) : String;');
  L('Var P : LongInt;');
  L('Begin');
  L('  P4ScramAttr := '''';');
  L('  S := '','' + S + '','';');
  L('  P := Pos('','' + A + ''='', S);');
  L('  If P = 0 Then Exit;');
  L('  S := Copy(S, P + 3, 255);');
  L('  P4ScramAttr := Copy(S, 1, Pos('','', S) - 1);');
  L('End;');
  L('Function P4PgConnect(C : LongInt) : Boolean;');
  L('Var B, M, Salt, Auth : P4TBuf; Typ, Code, I, Iter : LongInt; S, U, Pw, Nonce, CBare, SFirst, Fin : String;');
  L('    Salted, CKey, SKey, StKey, Sig, H : P4TH32; H16 : P4TH16; Done : Boolean;');
  L('Begin');
  L('  P4PgConnect := False;');
  L('  U := P4Conns[C].User; Pw := P4Conns[C].Pass;');
  L('  P4BInit(B); P4BInit(M); P4BInit(Salt); P4BInit(Auth);');
  L('  P4B32BE(B, $30000);');
  L('  P4BZ(B, ''user''); P4BZ(B, U);');
  L('  If P4Conns[C].Db <> '''' Then Begin P4BZ(B, ''database''); P4BZ(B, P4Conns[C].Db); End;');
  L('  P4BZ(B, ''client_encoding''); P4BZ(B, ''UTF8'');');
  L('  P4BZ(B, ''application_name''); P4BZ(B, ''Pascal4'');');
  L('  P4BByte(B, 0);');
  L('  Done := False;');
  L('  CBare := ''''; SFirst := ''''; Fin := '''';');
  L('  If P4PgSend(C, 0, B) Then');
  L('  While True Do');
  L('  Begin');
  L('    If Not P4PgRead(C, Typ, B) Then Break;');
  L('    If Typ = Ord(''E'') Then Begin P4SqlErrMsg := P4PgErr(B); Break; End;');
  L('    If Typ = Ord(''Z'') Then Begin Done := True; Break; End;');
  L('    If Typ <> Ord(''R'') Then Continue;');
  L('    Code := P4G32BE(B.P, 0);');
  L('    M.Len := 0;');
  L('    Case Code Of');
  L('      0 : ;');
  L('      3 : Begin P4BZ(M, Pw); If Not P4PgSend(C, Ord(''p''), M) Then Break; End;');
  L('      5 :');
  L('        Begin');
  L('          Auth.Len := 0; P4BStr(Auth, Pw); P4BStr(Auth, U);');
  L('          P4Md5(Auth.P, Auth.Len, H16);');
  L('          Auth.Len := 0;');
  L('          For I := 0 To 15 Do P4BStr(Auth, P4Hex2(H16[I]));');
  L('          P4BMem(Auth, @B.P^[4], 4);');
  L('          P4Md5(Auth.P, Auth.Len, H16);');
  L('          P4BStr(M, ''md5'');');
  L('          For I := 0 To 15 Do P4BStr(M, P4Hex2(H16[I]));');
  L('          P4BByte(M, 0);');
  L('          If Not P4PgSend(C, Ord(''p''), M) Then Break;');
  L('        End;');
  L('      10 :');
  L('        Begin');
  L('          I := 4; S := '''';');
  L('          While I < B.Len Do');
  L('          Begin');
  L('            Fin := P4CStr(B.P, I, B.Len);');
  L('            If Fin = '''' Then Break;');
  L('            S := S + Fin + '','';');
  L('          End;');
  L('          If Pos(''SCRAM-SHA-256,'', S) = 0 Then');
  L('          Begin');
  L('            P4SqlErrMsg := ''PostgreSQL : authentification non prise en charge ('' + S + '')'';');
  L('            Break;');
  L('          End;');
  L('          Nonce := '''';');
  L('          For I := 1 To 24 Do Nonce := Nonce + P4B64[Random(62) + 1];');
  L('          CBare := ''n=,r='' + Nonce;');
  L('          P4BZ(M, ''SCRAM-SHA-256'');');
  L('          P4B32BE(M, Length(CBare) + 3);');
  L('          P4BStr(M, ''n,,''); P4BStr(M, CBare);');
  L('          If Not P4PgSend(C, Ord(''p''), M) Then Break;');
  L('        End;');
  L('      11 :');
  L('        Begin');
  L('          SFirst := P4BufToStr(B);');
  L('          Delete(SFirst, 1, 4);');
  L('          S := P4ScramAttr(SFirst, ''r'');');
  L('          Iter := P4LastNum(P4ScramAttr(SFirst, ''i''));');
  L('          If (Copy(S, 1, Length(Nonce)) <> Nonce) Or (Iter < 1) Then');
  L('          Begin');
  L('            P4SqlErrMsg := ''PostgreSQL : r''#130''ponse SCRAM incorrecte''; Break;');
  L('          End;');
  L('          Salt.Len := 0;');
  L('          P4B64Dec(P4ScramAttr(SFirst, ''s''), Salt);');
  L('          If Pw = '''' Then P4Pbkdf2(@Salted, 0, Salt.P, Salt.Len, Iter, Salted)');
  L('          Else P4Pbkdf2(@Pw[1], Length(Pw), Salt.P, Salt.Len, Iter, Salted);');
  L('          Fin := ''c=biws,r='' + S;');
  L('          Auth.Len := 0;');
  L('          P4BStr(Auth, CBare); P4BByte(Auth, Ord('','')); P4BStr(Auth, SFirst); P4BByte(Auth, Ord('',''));');
  L('          P4BStr(Auth, Fin);');
  L('          S := ''Client Key'';');
  L('          P4Hmac(@Salted, 32, @S[1], Length(S), CKey);');
  L('          P4Sha256(@CKey, 32, StKey);');
  L('          P4Hmac(@StKey, 32, Auth.P, Auth.Len, Sig);');
  L('          For I := 0 To 31 Do H[I] := CKey[I] Xor Sig[I];');
  L('          P4BStr(M, Fin); P4BStr(M, '',p=''); P4BStr(M, P4B64Enc(@H, 32));');
  L('          If Not P4PgSend(C, Ord(''p''), M) Then Break;');
  L('        End;');
  L('      12 :');
  L('        Begin');
  L('          S := P4BufToStr(B); Delete(S, 1, 4);');
  L('          Fin := ''Server Key'';');
  L('          P4Hmac(@Salted, 32, @Fin[1], Length(Fin), SKey);');
  L('          P4Hmac(@SKey, 32, Auth.P, Auth.Len, Sig);');
  L('          If P4ScramAttr(S, ''v'') <> P4B64Enc(@Sig, 32) Then');
  L('          Begin');
  L('            P4SqlErrMsg := ''PostgreSQL : signature SCRAM du serveur incorrecte''; Break;');
  L('          End;');
  L('        End;');
  L('    Else');
  L('      P4SqlErrMsg := ''PostgreSQL : authentification '' + P4IntStr(Code) + '' non prise en charge'';');
  L('      Break;');
  L('    End;');
  L('  End;');
  L('  P4BFree(B); P4BFree(M); P4BFree(Salt); P4BFree(Auth);');
  L('  P4PgConnect := Done;');
  L('End;');
  L('Function P4PgKind(Oid : LongInt) : LongInt;');
  L('Begin');
  L('  Case Oid Of');
  L('    16 : P4PgKind := 3;');
  L('    20, 21, 23, 26 : P4PgKind := 1;');
  L('    700, 701, 790, 1700 : P4PgKind := 2;');
  L('  Else');
  L('    P4PgKind := 0;');
  L('  End;');
  L('End;');
  L('Function P4PgExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Var B, V : P4TBuf; Typ, I, J, N, L, Pos_ : LongInt; Err : String; Row : P4PVals; Tag, Nm : String;');
  L('Begin');
  L('  P4PgExec := False;');
  L('  P4BInit(B); P4BInit(V);');
  L('  For I := 0 To P^.L - 1 Do P4BUtf8(B, Ord(P^.C[I]));');
  L('  P4BByte(B, 0);');
  L('  If Not P4PgSend(C, Ord(''Q''), B) Then Begin P4BFree(B); Exit; End;');
  L('  Err := '''';');
  L('  While True Do');
  L('  Begin');
  L('    If Not P4PgRead(C, Typ, B) Then Begin P4BFree(B); P4BFree(V); Exit; End;');
  L('    If Typ = Ord(''Z'') Then Break;');
  L('    If Typ = Ord(''E'') Then Err := P4PgErr(B)');
  L('    Else If (Typ = Ord(''T'')) And (R.NCol = 0) And (R.NRows = 0) Then');
  L('    Begin');
  L('      N := P4G16BE(B.P, 0);');
  L('      If N > P4MaxCols Then N := P4MaxCols;');
  L('      Pos_ := 2;');
  L('      For I := 0 To N - 1 Do');
  L('      Begin');
  L('        Nm := P4CStr(B.P, Pos_, B.Len);');
  L('        R.Col[I + 1] := Copy(Nm, 1, 64);');
  L('        P4Kinds[I] := P4PgKind(P4G32BE(B.P, Pos_ + 6));');
  L('        Pos_ := Pos_ + 18;');
  L('      End;');
  L('      R.NCol := N;');
  L('    End');
  L('    Else If (Typ = Ord(''D'')) And (R.NCol > 0) Then');
  L('    Begin');
  L('      N := P4G16BE(B.P, 0);');
  L('      Row := P4ResAddRow(R);');
  L('      Pos_ := 2;');
  L('      For I := 0 To N - 1 Do');
  L('      Begin');
  L('        L := P4G32BE(B.P, Pos_); Pos_ := Pos_ + 4;');
  L('        If L < 0 Then Continue;');
  L('        If I < R.NCol Then');
  L('        Begin');
  L('          V.Len := 0;');
  L('          P4DecUtf8(V, @B.P^[Pos_], L);');
  L('          If P4Kinds[I] = 3 Then');
  L('          Begin');
  L('            If (L > 0) And (B.P^[Pos_] = Ord(''t'')) Then P4ValSetNum(Row^[I], 1, True) Else P4ValSetNum(Row^[I], 0, True);');
  L('          End');
  L('          Else P4SetNetVal(Row^[I], V, P4Kinds[I]);');
  L('        End;');
  L('        Pos_ := Pos_ + L;');
  L('      End;');
  L('    End');
  L('    Else If Typ = Ord(''C'') Then');
  L('    Begin');
  L('      J := 0;');
  L('      Tag := P4CStr(B.P, J, B.Len);');
  L('      If (Copy(Tag, 1, 6) = ''INSERT'') Or (Copy(Tag, 1, 6) = ''UPDATE'') Or (Copy(Tag, 1, 6) = ''DELETE'') Or');
  L('         (Copy(Tag, 1, 5) = ''MERGE'') Or (Copy(Tag, 1, 4) = ''COPY'') Then R.Affected := P4LastNum(Tag)');
  L('      Else If Copy(Tag, 1, 6) = ''SELECT'' Then R.Affected := R.NRows;');
  L('    End;');
  L('  End;');
  L('  P4BFree(B); P4BFree(V);');
  L('  If Err <> '''' Then Begin P4SqlErrMsg := Err; Exit; End;');
  L('  P4PgExec := True;');
  L('End;');
  L('Function P4MySend(K : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var B : P4TBuf;');
  L('Begin');
  L('  P4BInit(B);');
  L('  P4BByte(B, Body.Len); P4BByte(B, Body.Len Shr 8); P4BByte(B, Body.Len Shr 16);');
  L('  P4BByte(B, P4MySeq[K]);');
  L('  P4MySeq[K] := (P4MySeq[K] + 1) And 255;');
  L('  P4BMem(B, Body.P, Body.Len);');
  L('  P4MySend := P4NetSend(K, B);');
  L('  P4BFree(B);');
  L('End;');
  L('Function P4MyRead(K : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var H : Array[0..3] Of Byte; N : LongInt;');
  L('Begin');
  L('  P4MyRead := False;');
  L('  Body.Len := 0;');
  L('  Repeat');
  L('    If Not P4NetRead(K, @H, 4) Then Exit;');
  L('    N := H[0] Or (H[1] Shl 8) Or (H[2] Shl 16);');
  L('    P4MySeq[K] := (H[3] + 1) And 255;');
  L('    P4BNeed(Body, N + 1);');
  L('    If N > 0 Then If Not P4NetRead(K, @Body.P^[Body.Len], N) Then Exit;');
  L('    Body.Len := Body.Len + N;');
  L('  Until N < $FFFFFF;');
  L('  P4BNeed(Body, 1);');
  L('  Body.P^[Body.Len] := 0;');
  L('  P4MyRead := True;');
  L('End;');
  L('Function P4MyLen(P : P4PBytes; Var I : LongInt) : Double;');
  L('Var V : Double; K : LongInt;');
  L('Begin');
  L('  V := P^[I]; Inc(I);');
  L('  If V = $FC Then Begin V := P4G16LE(P, I); I := I + 2; End');
  L('  Else If V = $FD Then Begin V := P4G16LE(P, I) + P^[I + 2] * 65536.0; I := I + 3; End');
  L('  Else If V = $FE Then');
  L('  Begin');
  L('    V := 0;');
  L('    For K := 7 DownTo 0 Do V := V * 256 + P^[I + K];');
  L('    I := I + 8;');
  L('  End');
  L('  Else If V = $FB Then V := -1;');
  L('  P4MyLen := V;');
  L('End;');
  L('Function P4MyErr(Var B : P4TBuf) : String;');
  L('Var I : LongInt; V : P4TBuf;');
  L('Begin');
  L('  I := 3;');
  L('  If (B.Len > 3) And (B.P^[3] = Ord(''#'')) Then I := 9;');
End;

Procedure Rt29;
Begin
  L('  P4BInit(V);');
  L('  If I < B.Len Then P4DecUtf8(V, @B.P^[I], B.Len - I);');
  L('  P4MyErr := ''MariaDB : '' + P4BufToStr(V) + '' ('' + P4IntStr(P4G16LE(B.P, 1)) + '')'';');
  L('  P4BFree(V);');
  L('End;');
  L('Procedure P4MyAuth(Plugin, Pw : String; Var Scr : P4TH20; Var Out_ : P4TBuf);');
  L('Var H1, H2, H3 : P4TH20; S1, S2, S3 : P4TH32; T : P4TBuf; I : LongInt;');
  L('Begin');
  L('  Out_.Len := 0;');
  L('  If Pw = '''' Then Exit;');
  L('  P4BInit(T);');
  L('  If Plugin = ''caching_sha2_password'' Then');
  L('  Begin');
  L('    P4Sha256(@Pw[1], Length(Pw), S1);');
  L('    P4Sha256(@S1, 32, S2);');
  L('    P4BMem(T, @S2, 32); P4BMem(T, @Scr, 20);');
  L('    P4Sha256(T.P, T.Len, S3);');
  L('    For I := 0 To 31 Do P4BByte(Out_, S1[I] Xor S3[I]);');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    P4Sha1(@Pw[1], Length(Pw), H1);');
  L('    P4Sha1(@H1, 20, H2);');
  L('    P4BMem(T, @Scr, 20); P4BMem(T, @H2, 20);');
  L('    P4Sha1(T.P, T.Len, H3);');
  L('    For I := 0 To 19 Do P4BByte(Out_, H1[I] Xor H3[I]);');
  L('  End;');
  L('  P4BFree(T);');
  L('End;');
  L('Function P4MyConnect(C : LongInt) : Boolean;');
  L('Var B, M, A : P4TBuf; I, Caps : LongInt; Scr : P4TH20; Plugin : String; Done : Boolean;');
  L('Begin');
  L('  P4MyConnect := False;');
  L('  P4BInit(B); P4BInit(M); P4BInit(A);');
  L('  P4MySeq[C] := 0;');
  L('  Done := False;');
  L('  If Not P4MyRead(C, B) Then Begin P4BFree(B); Exit; End;');
  L('  If B.P^[0] = $FF Then Begin P4SqlErrMsg := P4MyErr(B); P4BFree(B); Exit; End;');
  L('  I := 1;');
  L('  While (I < B.Len) And (B.P^[I] <> 0) Do Inc(I);');
  L('  I := I + 1 + 4;');
  L('  For Caps := 0 To 7 Do Scr[Caps] := B.P^[I + Caps];');
  L('  I := I + 8 + 1 + 2 + 1 + 2 + 2 + 1 + 10;');
  L('  For Caps := 0 To 11 Do Scr[8 + Caps] := B.P^[I + Caps];');
  L('  I := I + 13;');
  L('  Plugin := P4CStr(B.P, I, B.Len);');
  L('  If Plugin = '''' Then Plugin := ''mysql_native_password'';');
  L('  Caps := 1 Or 4 Or $200 Or $2000 Or $8000 Or $20000 Or $80000;');
  L('  If P4Conns[C].Db <> '''' Then Caps := Caps Or 8;');
  L('  P4B32LE(M, Caps); P4B32LE(M, $1000000); P4BByte(M, 45);');
  L('  For I := 1 To 23 Do P4BByte(M, 0);');
  L('  P4BZ(M, P4Conns[C].User);');
  L('  P4MyAuth(Plugin, P4Conns[C].Pass, Scr, A);');
  L('  P4BByte(M, A.Len); P4BMem(M, A.P, A.Len);');
  L('  If P4Conns[C].Db <> '''' Then P4BZ(M, P4Conns[C].Db);');
  L('  P4BZ(M, Plugin);');
  L('  If P4MySend(C, M) Then');
  L('  While True Do');
  L('  Begin');
  L('    If Not P4MyRead(C, B) Then Break;');
  L('    If B.P^[0] = 0 Then Begin Done := True; Break; End;');
  L('    If B.P^[0] = $FF Then Begin P4SqlErrMsg := P4MyErr(B); Break; End;');
  L('    If B.P^[0] = $FE Then');
  L('    Begin');
  L('      I := 1;');
  L('      Plugin := P4CStr(B.P, I, B.Len);');
  L('      For Caps := 0 To 19 Do If I + Caps < B.Len Then Scr[Caps] := B.P^[I + Caps];');
  L('      P4MyAuth(Plugin, P4Conns[C].Pass, Scr, A);');
  L('      If Not P4MySend(C, A) Then Break;');
  L('    End');
  L('    Else If B.P^[0] = 1 Then');
  L('    Begin');
  L('      If (B.Len > 1) And (B.P^[1] = 3) Then Continue;');
  L('      P4SqlErrMsg := ''MariaDB : caching_sha2_password demande une authentification compl''#138''te (TLS) ; '' +');
  L('                     ''cr''#130''ez l''''utilisateur avec mysql_native_password'';');
  L('      Break;');
  L('    End');
  L('    Else Begin P4SqlErrMsg := ''MariaDB : r''#130''ponse inattendue''; Break; End;');
  L('  End;');
  L('  P4BFree(B); P4BFree(M); P4BFree(A);');
  L('  P4MyConnect := Done;');
  L('End;');
  L('Function P4MyKind(T : LongInt) : LongInt;');
  L('Begin');
  L('  Case T Of');
  L('    1, 2, 3, 8, 9, 13 : P4MyKind := 1;');
  L('    0, 4, 5, 246 : P4MyKind := 2;');
  L('  Else');
  L('    P4MyKind := 0;');
  L('  End;');
  L('End;');
  L('Function P4MyExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Var B, V : P4TBuf; I, J, N, Status, First : LongInt; L : Double; Row : P4PVals; Err : String; More : Boolean;');
  L('Begin');
  L('  P4MyExec := False;');
  L('  P4BInit(B); P4BInit(V);');
  L('  P4BByte(B, 3);');
  L('  For I := 0 To P^.L - 1 Do P4BUtf8(B, Ord(P^.C[I]));');
  L('  P4MySeq[C] := 0;');
  L('  If Not P4MySend(C, B) Then Begin P4BFree(B); Exit; End;');
  L('  Err := ''''; First := 1;');
  L('  Repeat');
  L('    More := False;');
  L('    If Not P4MyRead(C, B) Then Begin P4BFree(B); P4BFree(V); Exit; End;');
  L('    If B.P^[0] = $FF Then Err := P4MyErr(B)');
  L('    Else If B.P^[0] = 0 Then');
  L('    Begin');
  L('      I := 1;');
  L('      L := P4MyLen(B.P, I);');
  L('      R.Affected := R.Affected + Round(L);');
  L('      P4MyLen(B.P, I);');
  L('      Status := P4G16LE(B.P, I);');
  L('      More := (Status And 8) <> 0;');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      I := 0;');
  L('      N := Round(P4MyLen(B.P, I));');
  L('      For J := 0 To N - 1 Do');
  L('      Begin');
  L('        If Not P4MyRead(C, B) Then Begin P4BFree(B); P4BFree(V); Exit; End;');
  L('        I := 0;');
  L('        L := P4MyLen(B.P, I); I := I + Round(L);');
  L('        L := P4MyLen(B.P, I); I := I + Round(L);');
  L('        L := P4MyLen(B.P, I); I := I + Round(L);');
  L('        L := P4MyLen(B.P, I); I := I + Round(L);');
  L('        L := P4MyLen(B.P, I);');
  L('        V.Len := 0;');
  L('        P4DecUtf8(V, @B.P^[I], Round(L));');
  L('        I := I + Round(L);');
  L('        L := P4MyLen(B.P, I); I := I + Round(L);');
  L('        L := P4MyLen(B.P, I);');
  L('        If (First = 1) And (J < P4MaxCols) Then');
  L('        Begin');
  L('          R.Col[J + 1] := Copy(P4BufToStr(V), 1, 64);');
  L('          P4Kinds[J] := P4MyKind(B.P^[I + 6]);');
  L('        End;');
  L('      End;');
  L('      If First = 1 Then Begin If N > P4MaxCols Then R.NCol := P4MaxCols Else R.NCol := N; End;');
  L('      If Not P4MyRead(C, B) Then Begin P4BFree(B); P4BFree(V); Exit; End;');
  L('      While True Do');
  L('      Begin');
  L('        If Not P4MyRead(C, B) Then Begin P4BFree(B); P4BFree(V); Exit; End;');
  L('        If (B.P^[0] = $FE) And (B.Len < 9) Then');
  L('        Begin');
  L('          Status := P4G16LE(B.P, 3);');
  L('          More := (Status And 8) <> 0;');
  L('          Break;');
  L('        End;');
  L('        If B.P^[0] = $FF Then Begin Err := P4MyErr(B); Break; End;');
  L('        If First = 1 Then Row := P4ResAddRow(R) Else Row := Nil;');
  L('        I := 0;');
  L('        For J := 0 To N - 1 Do');
  L('        Begin');
  L('          L := P4MyLen(B.P, I);');
  L('          If L < 0 Then Continue;');
  L('          If (Row <> Nil) And (J < R.NCol) Then');
  L('          Begin');
  L('            V.Len := 0;');
  L('            P4DecUtf8(V, @B.P^[I], Round(L));');
  L('            P4SetNetVal(Row^[J], V, P4Kinds[J]);');
  L('          End;');
  L('          I := I + Round(L);');
  L('        End;');
  L('      End;');
  L('      If First = 1 Then R.Affected := R.NRows;');
  L('      First := 0;');
  L('    End;');
  L('  Until Not More;');
  L('  P4BFree(B); P4BFree(V);');
  L('  If Err <> '''' Then Begin P4SqlErrMsg := Err; Exit; End;');
  L('  P4MyExec := True;');
  L('End;');
  L('Procedure P4CivilDays(Z : LongInt; Var Y, M, D : LongInt);');
  L('Var Era, Doe, Yoe, Doy, Mp : LongInt;');
  L('Begin');
  L('  Z := Z + 719468;');
  L('  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;');
  L('  Doe := Z - Era * 146097;');
  L('  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;');
  L('  Y := Yoe + Era * 400;');
  L('  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);');
  L('  Mp := (5 * Doy + 2) Div 153;');
  L('  D := Doy - (153 * Mp + 2) Div 5 + 1;');
  L('  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;');
  L('  If M <= 2 Then Inc(Y);');
  L('End;');
  L('Function P4Pad2(V : LongInt) : String;');
  L('Begin');
  L('  P4Pad2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);');
  L('End;');
  L('Function P4DayTxt(Z : LongInt) : String;');
  L('Var Y, M, D : LongInt; S : String;');
  L('Begin');
  L('  P4CivilDays(Z, Y, M, D);');
  L('  S := P4IntStr(Y);');
  L('  While Length(S) < 4 Do S := ''0'' + S;');
  L('  P4DayTxt := S + ''-'' + P4Pad2(M) + ''-'' + P4Pad2(D);');
  L('End;');
  L('Function P4SecTxt(T : LongInt) : String;');
  L('Begin');
  L('  P4SecTxt := P4Pad2(T Div 3600) + '':'' + P4Pad2((T Div 60) Mod 60) + '':'' + P4Pad2(T Mod 60);');
  L('End;');
  L('Function P4TdsSend(K, Typ : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var B : P4TBuf; Done, N, Id : LongInt;');
  L('Begin');
  L('  P4TdsSend := False;');
  L('  P4BInit(B);');
  L('  Done := 0; Id := 1;');
  L('  Repeat');
  L('    N := Body.Len - Done;');
  L('    If N > 4096 - 8 Then N := 4096 - 8;');
  L('    B.Len := 0;');
  L('    P4BByte(B, Typ);');
  L('    If Done + N >= Body.Len Then P4BByte(B, 1) Else P4BByte(B, 0);');
  L('    P4B16BE(B, N + 8); P4B16BE(B, 0); P4BByte(B, Id); P4BByte(B, 0);');
  L('    If N > 0 Then P4BMem(B, @Body.P^[Done], N);');
  L('    If Not P4NetSend(K, B) Then Begin P4BFree(B); Exit; End;');
  L('    Done := Done + N; Inc(Id);');
  L('  Until Done >= Body.Len;');
  L('  P4BFree(B);');
  L('  P4TdsSend := True;');
  L('End;');
  L('Function P4TdsRead(K : LongInt; Var Body : P4TBuf) : Boolean;');
  L('Var H : Array[0..7] Of Byte; N : LongInt;');
  L('Begin');
  L('  P4TdsRead := False;');
  L('  Body.Len := 0;');
  L('  Repeat');
  L('    If Not P4NetRead(K, @H, 8) Then Exit;');
  L('    N := P4G16BE(@H, 2) - 8;');
  L('    If N < 0 Then Begin P4SqlErrMsg := ''SQL Server : paquet incorrect''; Exit; End;');
  L('    P4BNeed(Body, N + 1);');
  L('    If N > 0 Then If Not P4NetRead(K, @Body.P^[Body.Len], N) Then Exit;');
  L('    Body.Len := Body.Len + N;');
  L('  Until (H[1] And 1) <> 0;');
  L('  P4TdsRead := True;');
  L('End;');
  L('Function P4TdsUStr(Var B : P4TBuf; I, NChars : LongInt) : String;');
  L('Var V : P4TBuf;');
  L('Begin');
  L('  P4BInit(V);');
  L('  If NChars > 0 Then P4DecUcs2(V, @B.P^[I], NChars * 2);');
  L('  P4TdsUStr := P4BufToStr(V);');
  L('  P4BFree(V);');
  L('End;');
  L('Procedure P4TdsVar(Var Hd, D : P4TBuf; At : LongInt; S : String; Pwd : Boolean);');
  L('Var I, A, X : LongInt;');
  L('Begin');
  L('  A := D.Len;');
End;

Procedure Rt30;
Begin
  L('  P4BUcs2Str(D, S);');
  L('  If Pwd Then');
  L('    For I := A To D.Len - 1 Do');
  L('    Begin');
  L('      X := D.P^[I];');
  L('      X := ((X Shl 4) And $F0) Or ((X Shr 4) And $0F);');
  L('      D.P^[I] := X Xor $A5;');
  L('    End;');
  L('  Hd.P^[At] := (94 + A) And 255; Hd.P^[At + 1] := ((94 + A) Shr 8) And 255;');
  L('  Hd.P^[At + 2] := Length(S) And 255; Hd.P^[At + 3] := 0;');
  L('End;');
  L('Procedure P4TdsValue(Var B : P4TBuf; Var I : LongInt; J : LongInt; Row : P4PVals; Var Tmp : P4TBuf);');
  L('Var T, L, Mx, K, CL, Sc : LongInt; X, Lo, Hi : Double; Nul : Boolean; F4 : Single; F8 : Double; S : String;');
  L('    Dp : P4PBytes; V : P4TBuf;');
  L('Begin');
  L('  T := P4TdsTyp[J]; Mx := P4TdsMax[J]; Sc := P4Scale[J];');
  L('  Nul := False; Tmp.Len := 0; L := 0;');
  L('  Case T Of');
  L('    $1F : Nul := True;');
  L('    $30, $32, $34, $38, $3A, $3B, $3C, $3D, $3E, $7A, $7F : L := Mx;');
  L('    $24, $26, $68, $6D, $6E, $6F, $6A, $6C, $28, $29, $2A, $2B, $25, $27, $2D, $2F :');
  L('      Begin L := B.P^[I]; Inc(I); If L = 0 Then Nul := True; End;');
  L('    $A5, $A7, $AD, $AF, $E7, $EF, $F1 :');
  L('      If (Mx = $FFFF) Or (T = $F1) Then');
  L('      Begin');
  L('        Nul := (B.P^[I] = $FF) And (B.P^[I + 7] = $FF);');
  L('        I := I + 8;');
  L('        If Not Nul Then');
  L('        Begin');
  L('          CL := P4G32LE(B.P, I); I := I + 4;');
  L('          While CL > 0 Do');
  L('          Begin');
  L('            P4BMem(Tmp, @B.P^[I], CL); I := I + CL;');
  L('            CL := P4G32LE(B.P, I); I := I + 4;');
  L('          End;');
  L('        End;');
  L('        L := -1;');
  L('      End');
  L('      Else');
  L('      Begin');
  L('        L := P4G16LE(B.P, I); I := I + 2;');
  L('        If L = $FFFF Then Begin Nul := True; L := 0; End;');
  L('      End;');
  L('    $22, $23, $63 :');
  L('      Begin');
  L('        K := B.P^[I]; Inc(I);');
  L('        If K = 0 Then Nul := True');
  L('        Else Begin I := I + K + 8; L := P4G32LE(B.P, I); I := I + 4; End;');
  L('      End;');
  L('    $62 : Begin L := P4G32LE(B.P, I); I := I + 4; If L = 0 Then Nul := True; End;');
  L('  End;');
  L('  If L > 0 Then Begin P4BMem(Tmp, @B.P^[I], L); I := I + L; End;');
  L('  If Nul Or (Row = Nil) Then Exit;');
  L('  L := Tmp.Len;');
  L('  Dp := Tmp.P;');
  L('  Case T Of');
  L('    $30, $32, $34, $38, $7F, $26, $68 :');
  L('      Begin');
  L('        If L = 1 Then X := Dp^[0]');
  L('        Else If L = 2 Then Begin X := P4G16LE(Dp, 0); If X >= 32768 Then X := X - 65536; End');
  L('        Else If L = 4 Then X := P4G32LE(Dp, 0)');
  L('        Else');
  L('        Begin');
  L('          Lo := P4G32LE(Dp, 0); If Lo < 0 Then Lo := Lo + 4294967296.0;');
  L('          Hi := P4G32LE(Dp, 4);');
  L('          X := Hi * 4294967296.0 + Lo;');
  L('        End;');
  L('        P4ValSetNum(Row^[J], X, True);');
  L('      End;');
  L('    $3B, $3E, $6D :');
  L('      Begin');
  L('        If L = 4 Then Begin Move(Dp^, F4, 4); X := F4; End Else Begin Move(Dp^, F8, 8); X := F8; End;');
  L('        P4ValSetNum(Row^[J], X, False);');
  L('      End;');
  L('    $3C, $7A, $6E :');
  L('      Begin');
  L('        If L = 4 Then X := P4G32LE(Dp, 0)');
  L('        Else');
  L('        Begin');
  L('          Hi := P4G32LE(Dp, 0);');
  L('          Lo := P4G32LE(Dp, 4); If Lo < 0 Then Lo := Lo + 4294967296.0;');
  L('          X := Hi * 4294967296.0 + Lo;');
  L('        End;');
  L('        P4ValSetNum(Row^[J], X / 10000, False);');
  L('      End;');
  L('    $6A, $6C :');
  L('      Begin');
  L('        X := 0;');
  L('        For K := L - 1 DownTo 1 Do X := X * 256 + Dp^[K];');
  L('        If Dp^[0] = 0 Then X := -X;');
  L('        For K := 1 To Sc Do X := X / 10;');
  L('        P4ValSetNum(Row^[J], X, Sc = 0);');
  L('      End;');
  L('    $3D, $3A, $6F :');
  L('      Begin');
  L('        If L = 4 Then');
  L('          S := P4DayTxt(P4G16LE(Dp, 0) - 25567) + '' '' + P4SecTxt(P4G16LE(Dp, 2) * 60)');
  L('        Else');
  L('          S := P4DayTxt(P4G32LE(Dp, 0) - 25567) + '' '' + P4SecTxt(P4G32LE(Dp, 4) Div 300);');
  L('        P4ValSetText(Row^[J], S);');
  L('      End;');
  L('    $28 :');
  L('      P4ValSetText(Row^[J], P4DayTxt((Dp^[0] Or (Dp^[1] Shl 8) Or (Dp^[2] Shl 16)) - 719162));');
  L('    $29, $2A, $2B :');
  L('      Begin');
  L('        If T = $29 Then CL := L Else If T = $2A Then CL := L - 3 Else CL := L - 5;');
  L('        X := 0;');
  L('        For K := CL - 1 DownTo 0 Do X := X * 256 + Dp^[K];');
  L('        For K := 1 To Sc Do X := X / 10;');
  L('        S := P4SecTxt(Trunc(X));');
  L('        If T <> $29 Then');
  L('          S := P4DayTxt((Dp^[CL] Or (Dp^[CL + 1] Shl 8) Or (Dp^[CL + 2] Shl 16)) - 719162) + '' '' + S;');
  L('        P4ValSetText(Row^[J], S);');
  L('      End;');
  L('    $24 :');
  L('      Begin');
  L('        S := '''';');
  L('        For K := 3 DownTo 0 Do S := S + P4Hex2(Dp^[K]);');
  L('        S := S + ''-'' + P4Hex2(Dp^[5]) + P4Hex2(Dp^[4]) + ''-'' + P4Hex2(Dp^[7]) + P4Hex2(Dp^[6]) + ''-'';');
  L('        For K := 8 To 9 Do S := S + P4Hex2(Dp^[K]);');
  L('        S := S + ''-'';');
  L('        For K := 10 To 15 Do S := S + P4Hex2(Dp^[K]);');
  L('        P4ValSetText(Row^[J], P4Up(S));');
  L('      End;');
  L('    $A7, $AF, $27, $2F, $23, $E7, $EF, $63, $F1 :');
  L('      Begin');
  L('        P4BInit(V);');
  L('        If (T = $E7) Or (T = $EF) Or (T = $63) Or (T = $F1) Then P4DecUcs2(V, Dp, L) Else P4DecLatin(V, Dp, L);');
  L('        P4SetNetVal(Row^[J], V, 0);');
  L('        P4BFree(V);');
  L('      End;');
  L('  Else');
  L('    S := ''0x'';');
  L('    For K := 0 To L - 1 Do If Length(S) < 250 Then S := S + P4Hex2(Dp^[K]);');
  L('    P4ValSetText(Row^[J], P4Up(S));');
  L('  End;');
  L('End;');
  L('Procedure P4TdsParse(C : LongInt; Var B : P4TBuf; Var R : P4TResult; Var Err : String);');
  L('Var I, T, L, N, J, K, St, CurN, Mx : LongInt; Use, Nul : Boolean; Row : P4PVals; Tmp : P4TBuf; Nm : String;');
  L('    Cnt : Double; Bm : LongInt;');
  L('Begin');
  L('  P4BInit(Tmp);');
  L('  I := 0; CurN := 0; Use := False;');
  L('  While I < B.Len Do');
  L('  Begin');
  L('    T := B.P^[I]; Inc(I);');
  L('    Case T Of');
  L('      $81 :');
  L('        Begin');
  L('          N := P4G16LE(B.P, I); I := I + 2;');
  L('          If N = $FFFF Then N := 0;');
  L('          Use := (R.NCol = 0) And (R.NRows = 0) And (N > 0);');
  L('          If N > P4MaxCols Then Begin Err := ''SQL Server : trop de colonnes''; Break; End;');
  L('          CurN := N;');
  L('          For J := 0 To N - 1 Do');
  L('          Begin');
  L('            I := I + 6;');
  L('            K := B.P^[I]; Inc(I);');
  L('            P4TdsTyp[J] := K; P4Scale[J] := 0; Mx := 0;');
  L('            Case K Of');
  L('              $1F : Mx := 0;');
  L('              $30, $32 : Mx := 1;');
  L('              $34 : Mx := 2;');
  L('              $38, $3A, $3B, $7A : Mx := 4;');
  L('              $3C, $3D, $3E, $7F : Mx := 8;');
  L('              $24, $26, $68, $6D, $6E, $6F, $25, $27, $2D, $2F : Begin Mx := B.P^[I]; Inc(I); End;');
  L('              $6A, $6C : Begin Mx := B.P^[I]; P4Scale[J] := B.P^[I + 2]; I := I + 3; End;');
  L('              $28 : Mx := 3;');
  L('              $29, $2A, $2B : Begin P4Scale[J] := B.P^[I]; Inc(I); End;');
  L('              $A5, $AD : Begin Mx := P4G16LE(B.P, I); I := I + 2; End;');
  L('              $A7, $AF, $E7, $EF : Begin Mx := P4G16LE(B.P, I); I := I + 7; End;');
  L('              $22, $23, $63 :');
  L('                Begin');
  L('                  Mx := P4G32LE(B.P, I); I := I + 4;');
  L('                  If K <> $22 Then I := I + 5;');
  L('                  L := B.P^[I]; Inc(I);');
  L('                  While L > 0 Do Begin I := I + 2 + 2 * P4G16LE(B.P, I); Dec(L); End;');
  L('                End;');
  L('              $F1 :');
  L('                Begin');
  L('                  Mx := $FFFF;');
  L('                  If B.P^[I] = 1 Then');
  L('                  Begin');
  L('                    Inc(I);');
  L('                    I := I + 1 + 2 * B.P^[I];');
  L('                    I := I + 1 + 2 * B.P^[I];');
  L('                    I := I + 2 + 2 * P4G16LE(B.P, I);');
  L('                  End');
  L('                  Else Inc(I);');
  L('                End;');
  L('              $62 : Begin Mx := P4G32LE(B.P, I); I := I + 4; End;');
  L('            Else');
  L('              Err := ''SQL Server : type de colonne non pris en charge ($'' + P4Hex2(K) + '')'';');
  L('              P4BFree(Tmp);');
  L('              Exit;');
  L('            End;');
  L('            P4TdsMax[J] := Mx;');
  L('            L := B.P^[I]; Inc(I);');
  L('            Nm := P4TdsUStr(B, I, L);');
  L('            I := I + 2 * L;');
  L('            If Use Then R.Col[J + 1] := Copy(Nm, 1, 64);');
  L('          End;');
  L('          If Use Then R.NCol := N;');
  L('        End;');
  L('      $D1, $D2 :');
  L('        Begin');
  L('          If Use Then Row := P4ResAddRow(R) Else Row := Nil;');
  L('          Bm := I;');
  L('          If T = $D2 Then I := I + (CurN + 7) Div 8;');
  L('          For J := 0 To CurN - 1 Do');
  L('          Begin');
  L('            Nul := False;');
  L('            If T = $D2 Then Nul := ((B.P^[Bm + J Div 8] Shr (J Mod 8)) And 1) <> 0;');
  L('            If Not Nul Then P4TdsValue(B, I, J, Row, Tmp);');
  L('          End;');
  L('        End;');
  L('      $FD, $FE, $FF :');
  L('        Begin');
  L('          St := P4G16LE(B.P, I);');
  L('          Cnt := P4G32LE(B.P, I + 4);');
  L('          If Cnt < 0 Then Cnt := Cnt + 4294967296.0;');
  L('          I := I + 12;');
  L('          If ((St And $10) <> 0) And (T = $FD) Then');
  L('          Begin');
  L('            If Use Or (CurN > 0) Then R.Affected := R.NRows Else R.Affected := R.Affected + Round(Cnt);');
  L('          End;');
  L('          If T = $FD Then CurN := 0;');
  L('          Use := False;');
  L('        End;');
  L('      $AA, $AB :');
  L('        Begin');
  L('          L := P4G16LE(B.P, I);');
  L('          If (T = $AA) And (Err = '''') Then');
  L('          Begin');
  L('            K := P4G16LE(B.P, I + 8);');
  L('            Err := ''SQL Server : '' + P4TdsUStr(B, I + 10, K) + '' ('' + P4IntStr(P4G32LE(B.P, I + 2)) + '')'';');
  L('          End;');
  L('          I := I + 2 + L;');
  L('        End;');
  L('      $E3 :');
  L('        Begin');
  L('          L := P4G16LE(B.P, I);');
  L('          K := B.P^[I + 2];');
  L('          If (K = 8) And (B.P^[I + 3] = 8) Then');
  L('            For J := 0 To 7 Do P4TdsTx[C][J] := B.P^[I + 4 + J]');
  L('          Else If (K = 9) Or (K = 10) Then');
  L('            For J := 0 To 7 Do P4TdsTx[C][J] := 0;');
  L('          I := I + 2 + L;');
  L('        End;');
  L('      $AD, $A9, $A4, $A5, $ED : I := I + 2 + P4G16LE(B.P, I);');
End;

Procedure Rt31;
Begin
  L('      $79 : I := I + 4;');
  L('      $E4 : I := I + 4 + P4G32LE(B.P, I);');
  L('      $AE :');
  L('        While I < B.Len Do');
  L('        Begin');
  L('          K := B.P^[I]; Inc(I);');
  L('          If K = $FF Then Break;');
  L('          I := I + 4 + P4G32LE(B.P, I);');
  L('        End;');
  L('    Else');
  L('      If Err = '''' Then Err := ''SQL Server : jeton TDS inattendu ($'' + P4Hex2(T) + '')'';');
  L('      Break;');
  L('    End;');
  L('  End;');
  L('  P4BFree(Tmp);');
  L('End;');
  L('Function P4TdsConnect(C : LongInt) : Boolean;');
  L('Var B, Hd, D : P4TBuf; I, N, T, Off, Enc : LongInt; Err : String; R : P4TResult;');
  L('Begin');
  L('  P4TdsConnect := False;');
  L('  For I := 0 To 7 Do P4TdsTx[C][I] := 0;');
  L('  P4BInit(B); P4BInit(Hd); P4BInit(D);');
  L('  P4BByte(B, 0); P4B16BE(B, 26); P4B16BE(B, 6);');
  L('  P4BByte(B, 1); P4B16BE(B, 32); P4B16BE(B, 1);');
  L('  P4BByte(B, 2); P4B16BE(B, 33); P4B16BE(B, 1);');
  L('  P4BByte(B, 3); P4B16BE(B, 34); P4B16BE(B, 4);');
  L('  P4BByte(B, 4); P4B16BE(B, 38); P4B16BE(B, 1);');
  L('  P4BByte(B, $FF);');
  L('  P4BByte(B, $0F); P4BByte(B, 0); P4BByte(B, 7); P4BByte(B, $D0); P4B16BE(B, 0);');
  L('  P4BByte(B, 2); P4BByte(B, 0); P4B32BE(B, 0); P4BByte(B, 0);');
  L('  If Not P4TdsSend(C, $12, B) Then Begin P4BFree(B); Exit; End;');
  L('  If Not P4TdsRead(C, B) Then Begin P4BFree(B); Exit; End;');
  L('  I := 0; Enc := 2;');
  L('  While (I + 4 < B.Len) And (B.P^[I] <> $FF) Do');
  L('  Begin');
  L('    T := B.P^[I]; Off := P4G16BE(B.P, I + 1);');
  L('    If (T = 1) And (Off < B.Len) Then Enc := B.P^[Off];');
  L('    I := I + 5;');
  L('  End;');
  L('  If (Enc = 1) Or (Enc = 3) Then');
  L('  Begin');
  L('    P4SqlErrMsg := ''SQL Server exige le chiffrement (TLS), non pris en charge : '' +');
  L('                   ''mettre ForceEncryption = Non sur le serveur'';');
  L('    P4BFree(B); Exit;');
  L('  End;');
  L('  P4BNeed(Hd, 94);');
  L('  For I := 0 To 93 Do Hd.P^[I] := 0;');
  L('  Hd.Len := 94;');
  L('  Hd.P^[4] := $04; Hd.P^[7] := $74;');
  L('  Hd.P^[9] := $10;');
  L('  Hd.P^[12] := 7;');
  L('  Hd.P^[16] := 1;');
  L('  Hd.P^[24] := $E0; Hd.P^[25] := $03;');
  L('  Hd.P^[32] := $09; Hd.P^[33] := $04;');
  L('  P4TdsVar(Hd, D, 36, ''OS2-ZERO'', False);');
  L('  P4TdsVar(Hd, D, 40, P4Conns[C].User, False);');
  L('  P4TdsVar(Hd, D, 44, P4Conns[C].Pass, True);');
  L('  P4TdsVar(Hd, D, 48, ''Pascal4'', False);');
  L('  P4TdsVar(Hd, D, 52, P4Conns[C].Host, False);');
  L('  P4TdsVar(Hd, D, 56, '''', False);');
  L('  P4TdsVar(Hd, D, 60, ''Pascal4'', False);');
  L('  P4TdsVar(Hd, D, 64, '''', False);');
  L('  P4TdsVar(Hd, D, 68, P4Conns[C].Db, False);');
  L('  P4TdsVar(Hd, D, 78, '''', False);');
  L('  P4TdsVar(Hd, D, 82, '''', False);');
  L('  P4TdsVar(Hd, D, 86, '''', False);');
  L('  P4BMem(Hd, D.P, D.Len);');
  L('  N := Hd.Len;');
  L('  Hd.P^[0] := N And 255; Hd.P^[1] := (N Shr 8) And 255;');
  L('  If Not P4TdsSend(C, $10, Hd) Then Begin P4BFree(B); P4BFree(Hd); P4BFree(D); Exit; End;');
  L('  If Not P4TdsRead(C, B) Then Begin P4BFree(B); P4BFree(Hd); P4BFree(D); Exit; End;');
  L('  P4ResInit(R);');
  L('  Err := '''';');
  L('  P4TdsParse(C, B, R, Err);');
  L('  P4ResFree(R);');
  L('  P4BFree(B); P4BFree(Hd); P4BFree(D);');
  L('  If Err <> '''' Then Begin P4SqlErrMsg := Err; Exit; End;');
  L('  P4TdsConnect := True;');
  L('End;');
  L('Function P4TdsExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Var B : P4TBuf; I : LongInt; Err : String;');
  L('Begin');
  L('  P4TdsExec := False;');
  L('  P4BInit(B);');
  L('  P4B32LE(B, 22); P4B32LE(B, 18); P4B16LE(B, 2);');
  L('  For I := 0 To 7 Do P4BByte(B, P4TdsTx[C][I]);');
  L('  P4B32LE(B, 1);');
  L('  For I := 0 To P^.L - 1 Do P4BUcs2(B, Ord(P^.C[I]));');
  L('  If Not P4TdsSend(C, 1, B) Then Begin P4BFree(B); Exit; End;');
  L('  If Not P4TdsRead(C, B) Then Begin P4BFree(B); Exit; End;');
  L('  Err := '''';');
  L('  P4TdsParse(C, B, R, Err);');
  L('  P4BFree(B);');
  L('  If Err <> '''' Then Begin P4SqlErrMsg := Err; Exit; End;');
  L('  P4TdsExec := True;');
  L('End;');
  L('Var');
  L('  P4Js : P4TBuf;');
  L('  P4JNames : Array[0..P4MaxCols] Of String[64];');
  L('Function P4JCh(I : LongInt) : Char;');
  L('Begin');
  L('  If (I >= 0) And (I < P4Js.Len) Then P4JCh := Chr(P4Js.P^[I]) Else P4JCh := Chr(0);');
  L('End;');
  L('Function P4JWs(I : LongInt) : LongInt;');
  L('Begin');
  L('  While (I < P4Js.Len) And (P4Js.P^[I] In [9, 10, 13, 32]) Do Inc(I);');
  L('  P4JWs := I;');
  L('End;');
  L('Function P4JEnd(I : LongInt) : LongInt;');
  L('Var D : LongInt; C : Char; InS : Boolean;');
  L('Begin');
  L('  C := P4JCh(I);');
  L('  If C = ''"'' Then');
  L('  Begin');
  L('    Inc(I);');
  L('    While (I < P4Js.Len) And (P4JCh(I) <> ''"'') Do');
  L('    Begin');
  L('      If P4JCh(I) = ''\'' Then Inc(I);');
  L('      Inc(I);');
  L('    End;');
  L('    P4JEnd := I + 1;');
  L('    Exit;');
  L('  End;');
  L('  If (C = ''{'') Or (C = ''['') Then');
  L('  Begin');
  L('    D := 0; InS := False;');
  L('    While I < P4Js.Len Do');
  L('    Begin');
  L('      C := P4JCh(I);');
  L('      If InS Then');
  L('      Begin');
  L('        If C = ''\'' Then Inc(I) Else If C = ''"'' Then InS := False;');
  L('      End');
  L('      Else If C = ''"'' Then InS := True');
  L('      Else If (C = ''{'') Or (C = ''['') Then Inc(D)');
  L('      Else If (C = ''}'') Or (C = '']'') Then');
  L('      Begin');
  L('        Dec(D);');
  L('        If D = 0 Then Begin P4JEnd := I + 1; Exit; End;');
  L('      End;');
  L('      Inc(I);');
  L('    End;');
  L('    P4JEnd := I;');
  L('    Exit;');
  L('  End;');
  L('  While (I < P4Js.Len) And Not (P4JCh(I) In ['','', ''}'', '']'', '' '', Chr(9), Chr(10), Chr(13)]) Do Inc(I);');
  L('  P4JEnd := I;');
  L('End;');
  L('Procedure P4BUtf8U(Var B : P4TBuf; U : LongInt);');
  L('Begin');
  L('  If U < $80 Then P4BByte(B, U)');
  L('  Else If U < $800 Then Begin P4BByte(B, $C0 Or (U Shr 6)); P4BByte(B, $80 Or (U And $3F)); End');
  L('  Else Begin P4BByte(B, $E0 Or (U Shr 12)); P4BByte(B, $80 Or ((U Shr 6) And $3F)); P4BByte(B, $80 Or (U And $3F)); End;');
  L('End;');
  L('Procedure P4JDecode(I : LongInt; Var Out_ : P4TBuf);');
  L('Var T : P4TBuf; C : Char; U, K, D : LongInt;');
  L('Begin');
  L('  P4BInit(T);');
  L('  Inc(I);');
  L('  While (I < P4Js.Len) And (P4JCh(I) <> ''"'') Do');
  L('  Begin');
  L('    C := P4JCh(I);');
  L('    If C = ''\'' Then');
  L('    Begin');
  L('      Inc(I); C := P4JCh(I);');
  L('      Case C Of');
  L('        ''n'' : P4BByte(T, 10);');
  L('        ''r'' : P4BByte(T, 13);');
  L('        ''t'' : P4BByte(T, 9);');
  L('        ''b'' : P4BByte(T, 8);');
  L('        ''f'' : P4BByte(T, 12);');
  L('        ''u'' :');
  L('          Begin');
  L('            U := 0;');
  L('            For K := 1 To 4 Do');
  L('            Begin');
  L('              D := Pos(UpCase(P4JCh(I + K)), ''0123456789ABCDEF'') - 1;');
  L('              If D < 0 Then D := 0;');
  L('              U := U * 16 + D;');
  L('            End;');
  L('            I := I + 4;');
  L('            P4BUtf8U(T, U);');
  L('          End;');
  L('      Else');
  L('        P4BByte(T, Ord(C));');
  L('      End;');
  L('    End');
  L('    Else P4BByte(T, Ord(C));');
  L('    Inc(I);');
  L('  End;');
  L('  P4DecUtf8(Out_, T.P, T.Len);');
  L('  P4BFree(T);');
  L('End;');
  L('Function P4JText(I : LongInt) : String;');
  L('Var B : P4TBuf; S : String;');
  L('Begin');
  L('  If P4JCh(I) <> ''"'' Then');
  L('  Begin');
  L('    S := '''';');
  L('    While (I < P4Js.Len) And Not (P4JCh(I) In ['','', ''}'', '']'']) And (Length(S) < 250) Do');
  L('    Begin S := S + P4JCh(I); Inc(I); End;');
  L('    P4JText := P4Trim(S);');
  L('    Exit;');
  L('  End;');
  L('  P4BInit(B);');
  L('  P4JDecode(I, B);');
  L('  P4JText := P4BufToStr(B);');
  L('  P4BFree(B);');
  L('End;');
  L('Function P4JKey(Obj : LongInt; Key : String) : LongInt;');
  L('Var I : LongInt; K : String;');
  L('Begin');
  L('  P4JKey := -1;');
  L('  I := P4JWs(Obj);');
  L('  If P4JCh(I) <> ''{'' Then Exit;');
  L('  I := P4JWs(I + 1);');
  L('  While P4JCh(I) = ''"'' Do');
  L('  Begin');
  L('    K := P4JText(I);');
  L('    I := P4JWs(P4JEnd(I));');
  L('    If P4JCh(I) <> '':'' Then Exit;');
  L('    I := P4JWs(I + 1);');
  L('    If K = Key Then Begin P4JKey := I; Exit; End;');
  L('    I := P4JWs(P4JEnd(I));');
  L('    If P4JCh(I) <> '','' Then Exit;');
  L('    I := P4JWs(I + 1);');
  L('  End;');
  L('End;');
  L('Function P4JFirst(Arr : LongInt) : LongInt;');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4JFirst := -1;');
  L('  If (Arr < 0) Or (P4JCh(Arr) <> ''['') Then Exit;');
  L('  I := P4JWs(Arr + 1);');
  L('  If P4JCh(I) <> '']'' Then P4JFirst := I;');
  L('End;');
  L('Function P4JNext(I : LongInt) : LongInt;');
  L('Begin');
  L('  P4JNext := -1;');
  L('  I := P4JWs(P4JEnd(I));');
  L('  If P4JCh(I) = '','' Then P4JNext := P4JWs(I + 1);');
  L('End;');
  L('Procedure P4JSetVal(I : LongInt; Var V : P4TVal; Kind : LongInt);');
  L('Var B : P4TBuf; S : String; X : Double; C : Integer;');
  L('Begin');
  L('  If P4JCh(I) = ''"'' Then');
  L('  Begin');
  L('    P4BInit(B);');
  L('    P4JDecode(I, B);');
  L('    P4SetNetVal(V, B, Kind);');
End;

Procedure Rt32;
Begin
  L('    P4BFree(B);');
  L('  End');
  L('  Else If P4JCh(I) = ''n'' Then');
  L('  Else If P4JCh(I) = ''t'' Then P4ValSetNum(V, 1, True)');
  L('  Else If P4JCh(I) = ''f'' Then P4ValSetNum(V, 0, True)');
  L('  Else');
  L('  Begin');
  L('    S := P4JText(I);');
  L('    Val(S, X, C);');
  L('    If C = 0 Then P4ValSetNum(V, X, (Pos(''.'', S) = 0) And (Pos(''e'', S) = 0) And (Pos(''E'', S) = 0))');
  L('    Else P4ValSetText(V, S);');
  L('  End;');
  L('End;');
  L('Function P4OraExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Var B, Bd : P4TBuf; I, K, Code, Root, Items, It, Rs, Meta, M, Rows, Rw, V : LongInt; S, Up_, Err : String;');
  L('    Buf : Array[0..4095] Of Byte; N : LongInt;');
  L('Begin');
  L('  P4OraExec := False;');
  L('  If Not P4NetOpen(C, P4Conns[C].Host, P4Conns[C].Port) Then Exit;');
  L('  P4BInit(B); P4BInit(Bd);');
  L('  For I := 0 To P^.L - 1 Do P4BUtf8(Bd, Ord(P^.C[I]));');
  L('  S := P4CK(C, ''PATH'');');
  L('  If S = '''' Then S := ''/ords'';');
  L('  Up_ := P4CK(C, ''SCHEMA'');');
  L('  If Up_ = '''' Then Up_ := P4Lo(P4Conns[C].User);');
  L('  P4BStr(B, ''POST '' + S + ''/'' + Up_ + ''/_/sql HTTP/1.0''#13#10);');
  L('  P4BStr(B, ''Host: '' + P4Conns[C].Host + '':'' + P4IntStr(P4Conns[C].Port) + #13#10);');
  L('  S := P4Conns[C].User + '':'' + P4Conns[C].Pass;');
  L('  P4BStr(B, ''Authorization: Basic '' + P4B64Enc(@S[1], Length(S)) + #13#10);');
  L('  P4BStr(B, ''Content-Type: application/sql''#13#10''Accept: application/json''#13#10);');
  L('  P4BStr(B, ''Content-Length: '' + P4IntStr(Bd.Len) + #13#10#13#10);');
  L('  P4BMem(B, Bd.P, Bd.Len);');
  L('  If Not P4NetSend(C, B) Then Begin P4NetShut(C); P4BFree(B); P4BFree(Bd); Exit; End;');
  L('  P4BFree(P4Js);');
  L('  If P4Rx[C].Len > P4Rx[C].Pos Then P4BMem(P4Js, @P4Rx[C].B[P4Rx[C].Pos], P4Rx[C].Len - P4Rx[C].Pos);');
  L('  Repeat');
  L('    N := -1;');
  L('    {$IFNDEF P4NONET}');
  L('    {$IFDEF OS2PC}');
  L('    N := P4SkRecv(P4Rx[C].Sock, LongInt(@Buf), SizeOf(Buf), 0);');
  L('    {$ELSE}');
  L('    N := fpRecv(P4Rx[C].Sock, @Buf, SizeOf(Buf), 0);');
  L('    {$ENDIF}');
  L('    {$ENDIF}');
  L('    If N > 0 Then P4BMem(P4Js, @Buf, N);');
  L('  Until N <= 0;');
  L('  P4NetShut(C);');
  L('  P4BFree(B); P4BFree(Bd);');
  L('  Code := 0;');
  L('  I := 0;');
  L('  While (I < P4Js.Len) And (P4Js.P^[I] <> 32) Do Inc(I);');
  L('  For K := 1 To 3 Do Code := Code * 10 + (P4Js.P^[I + K] - 48);');
  L('  Root := -1;');
  L('  For I := 0 To P4Js.Len - 4 Do');
  L('    If (P4Js.P^[I] = 13) And (P4Js.P^[I + 1] = 10) And (P4Js.P^[I + 2] = 13) And (P4Js.P^[I + 3] = 10) Then');
  L('    Begin Root := P4JWs(I + 4); Break; End;');
  L('  If Root < 0 Then Begin P4SqlErrMsg := ''Oracle (ORDS) : r''#130''ponse HTTP incompl''#138''te''; Exit; End;');
  L('  Err := '''';');
  L('  If Code <> 200 Then');
  L('  Begin');
  L('    V := P4JKey(Root, ''message'');');
  L('    If V >= 0 Then Err := P4JText(V);');
  L('    P4SqlErrMsg := ''Oracle (ORDS) : HTTP '' + P4IntStr(Code) + '' '' + Err;');
  L('    Exit;');
  L('  End;');
  L('  Items := P4JKey(Root, ''items'');');
  L('  It := P4JFirst(Items);');
  L('  While It >= 0 Do');
  L('  Begin');
  L('    V := P4JKey(It, ''errorMessage'');');
  L('    If (V >= 0) And (Err = '''') Then');
  L('    Begin');
  L('      Err := P4JText(V);');
  L('      V := P4JKey(It, ''errorCode'');');
  L('      If V >= 0 Then Err := Err + '' (ORA-'' + P4JText(V) + '')'';');
  L('    End;');
  L('    Rs := P4JKey(It, ''resultSet'');');
  L('    If (Rs >= 0) And (R.NCol = 0) Then');
  L('    Begin');
  L('      Meta := P4JKey(Rs, ''metadata'');');
  L('      M := P4JFirst(Meta); K := 0;');
  L('      While (M >= 0) And (K < P4MaxCols) Do');
  L('      Begin');
  L('        V := P4JKey(M, ''columnName'');');
  L('        If V >= 0 Then R.Col[K + 1] := Copy(P4JText(V), 1, 64) Else R.Col[K + 1] := '''';');
  L('        V := P4JKey(M, ''jsonColumnName'');');
  L('        If V >= 0 Then P4JNames[K] := P4JText(V) Else P4JNames[K] := P4Lo(R.Col[K + 1]);');
  L('        V := P4JKey(M, ''columnTypeName'');');
  L('        S := '''';');
  L('        If V >= 0 Then S := P4Up(P4JText(V));');
  L('        If (S = ''NUMBER'') Or (S = ''FLOAT'') Or (S = ''BINARY_DOUBLE'') Or (S = ''BINARY_FLOAT'') Then P4Kinds[K] := 2');
  L('        Else P4Kinds[K] := 0;');
  L('        Inc(K);');
  L('        M := P4JNext(M);');
  L('      End;');
  L('      R.NCol := K;');
  L('      Rows := P4JFirst(P4JKey(Rs, ''items''));');
  L('      While Rows >= 0 Do');
  L('      Begin');
  L('        Rw := Rows;');
  L('        Rows := P4JNext(Rows);');
  L('        I := R.NRows;');
  L('        P4ResAddRow(R);');
  L('        For K := 0 To R.NCol - 1 Do');
  L('        Begin');
  L('          V := P4JKey(Rw, P4JNames[K]);');
  L('          If V >= 0 Then P4JSetVal(V, P4PVals(R.Rows^[I])^[K], P4Kinds[K]);');
  L('        End;');
  L('      End;');
  L('      R.Affected := R.NRows;');
  L('    End;');
  L('    V := P4JKey(It, ''statementType'');');
  L('    If (V >= 0) And (P4JText(V) = ''dml'') Then');
  L('    Begin');
  L('      V := P4JKey(It, ''result'');');
  L('      If V >= 0 Then R.Affected := R.Affected + P4LastNum(P4JText(V));');
  L('    End;');
  L('    It := P4JNext(It);');
  L('  End;');
  L('  P4BFree(P4Js);');
  L('  If Err <> '''' Then Begin P4SqlErrMsg := ''Oracle : '' + Err; Exit; End;');
  L('  P4OraExec := True;');
  L('End;');
  L('Function P4OdbcDriver(S : String) : LongInt;');
  L('Begin');
  L('  S := P4Up(S);');
  L('  If Pos(''POSTGRES'', S) > 0 Then P4OdbcDriver := P4D_PG');
  L('  Else If (Pos(''MARIA'', S) > 0) Or (Pos(''MYSQL'', S) > 0) Then P4OdbcDriver := P4D_MYSQL');
  L('  Else If (Pos(''SQL SERVER'', S) > 0) Or (Pos(''SQLSERVER'', S) > 0) Or (Pos(''MSSQL'', S) > 0) Or');
  L('          (Pos(''SQLNCLI'', S) > 0) Or (Pos(''FREETDS'', S) > 0) Then P4OdbcDriver := P4D_MSSQL');
  L('  Else If (Pos(''ORACLE'', S) > 0) Or (Pos(''ORDS'', S) > 0) Then P4OdbcDriver := P4D_ORACLE');
  L('  Else If Pos(''SQLITE'', S) > 0 Then P4OdbcDriver := P4D_SQLITE');
  L('  Else P4OdbcDriver := 0;');
  L('End;');
  L('Function P4OdbcIni(Dsn : String; Var Extra : String; Var D : LongInt) : Boolean;');
  L('Var F : Text; Names : Array[1..4] Of String; I, P : LongInt; L, K, V : String; InSec, Found : Boolean;');
  L('Begin');
  L('  P4OdbcIni := False;');
  L('  Extra := ''''; D := 0; Found := False;');
  L('  Names[1] := GetEnv(''ODBCINI'');');
  L('  Names[2] := ParamStr(0);');
  L('  While (Names[2] <> '''') And Not (Names[2][Length(Names[2])] In [''\'', ''/'', '':'']) Do Delete(Names[2], Length(Names[2]), 1);');
  L('  Names[2] := Names[2] + ''ODBC.INI'';');
  L('  {$IFDEF OS2PC}');
  L('  Names[3] := ''C:\ODBC.INI'';');
  L('  {$ELSE}');
  L('  Names[3] := ''ODBC.INI'';');
  L('  {$ENDIF}');
  L('  Names[4] := ''ODBC.INI'';');
  L('  For I := 1 To 4 Do');
  L('  Begin');
  L('    If (Names[I] = '''') Or Found Then Continue;');
  L('    Assign(F, Names[I]);');
  L('    {$I-} Reset(F); {$I+}');
  L('    If IOResult <> 0 Then Continue;');
  L('    InSec := False;');
  L('    While Not Eof(F) Do');
  L('    Begin');
  L('      ReadLn(F, L);');
  L('      L := P4Trim(L);');
  L('      If (L = '''') Or (L[1] = '';'') Or (L[1] = ''#'') Then Continue;');
  L('      If L[1] = ''['' Then');
  L('      Begin');
  L('        InSec := P4Up(Copy(L, 2, Pos('']'', L) - 2)) = P4Up(Dsn);');
  L('        If InSec Then Found := True;');
  L('        Continue;');
  L('      End;');
  L('      If Not InSec Then Continue;');
  L('      P := Pos(''='', L);');
  L('      If P = 0 Then Continue;');
  L('      K := P4Trim(Copy(L, 1, P - 1)); V := P4Trim(Copy(L, P + 1, 255));');
  L('      If P4Up(K) = ''DRIVER'' Then D := P4OdbcDriver(V)');
  L('      Else If (Pos('' '', K) = 0) And (Pos('' '', V) = 0) Then Extra := Extra + '' '' + K + ''='' + V;');
  L('    End;');
  L('    Close(F);');
  L('  End;');
  L('  If Not Found Then Begin P4SqlErrMsg := ''ODBC : source de donn''#130''es inconnue (ODBC.INI) : '' + Dsn; Exit; End;');
  L('  If D = 0 Then Begin P4SqlErrMsg := ''ODBC : pilote (Driver=) absent ou non pris en charge pour '' + Dsn; Exit; End;');
  L('  P4OdbcIni := True;');
  L('End;');
  L('Function P4NetConnect(C : LongInt) : Boolean;');
  L('Var D, P, Cd : LongInt; Extra, H, Dsn : String; Ok : Boolean; Lp : P4PLong;');
  L('Begin');
  L('  P4NetConnect := False;');
  L('  D := P4Conns[C].Driver;');
  L('  If D = P4D_ODBC Then');
  L('  Begin');
  L('    Dsn := P4ConnKey(P4Conns[C].Info, ''DSN'');');
  L('    If Dsn = '''' Then Dsn := P4Trim(P4Conns[C].Info);');
  L('    If Not P4OdbcIni(Dsn, Extra, D) Then Exit;');
  L('    P4Conns[C].Info := P4Conns[C].Info + Extra;');
  L('    P4Conns[C].Driver := D;');
  L('    If D = P4D_SQLITE Then');
  L('    Begin');
  L('      Ok := P4DbConnect(P4CK(C, ''DATABASE|DB|FILE''));');
  L('      If Not Ok Then P4SqlErrMsg := P4DbErr;');
  L('      P4NetConnect := Ok;');
  L('      Exit;');
  L('    End;');
  L('  End;');
  L('  H := P4CK(C, ''HOST|SERVER|HOSTNAME|ADDRESS'');');
  L('  If H = '''' Then H := ''localhost'';');
  L('  P := 0;');
  L('  If Pos('','', H) > 0 Then Begin Val(Copy(H, Pos('','', H) + 1, 10), P, Cd); H := Copy(H, 1, Pos('','', H) - 1); End');
  L('  Else If Pos('':'', H) > 0 Then Begin Val(Copy(H, Pos('':'', H) + 1, 10), P, Cd); H := Copy(H, 1, Pos('':'', H) - 1); End;');
  L('  If P4CK(C, ''PORT'') <> '''' Then Val(P4CK(C, ''PORT''), P, Cd);');
  L('  If P <= 0 Then');
  L('    Case D Of');
  L('      P4D_PG : P := 5432;');
  L('      P4D_MYSQL : P := 3306;');
  L('      P4D_MSSQL : P := 1433;');
  L('      P4D_ORACLE : P := 8080;');
  L('    End;');
  L('  P4Conns[C].Host := H; P4Conns[C].Port := P;');
  L('  P4Conns[C].User := P4CK(C, ''USER|UID|USERNAME|LOGIN'');');
  L('  P4Conns[C].Pass := P4CK(C, ''PASSWORD|PWD|PASS'');');
  L('  P4Conns[C].Db := P4CK(C, ''DATABASE|DBNAME|DB|CATALOG'');');
  L('  If P4Conns[C].User = '''' Then P4Conns[C].User := P4Lo(Sys.UserName);');
  L('  If D = P4D_ORACLE Then');
  L('  Begin');
  L('    P4SqlNew; P4SqlTxt(''SELECT 1 FROM DUAL'');');
  L('    P4ResInit(P4LastRes);');
  L('    Lp := P4NewLong(P4Sql, P4SqlLen);');
  L('    Ok := P4OraExec(C, Lp, P4LastRes);');
  L('    P4FreeLong(Lp);');
  L('    P4ResFree(P4LastRes);');
  L('    P4NetConnect := Ok;');
  L('    Exit;');
  L('  End;');
  L('  If Not P4NetOpen(C, H, P) Then Exit;');
  L('  Case D Of');
  L('    P4D_PG : Ok := P4PgConnect(C);');
  L('    P4D_MYSQL : Ok := P4MyConnect(C);');
  L('    P4D_MSSQL : Ok := P4TdsConnect(C);');
  L('  Else');
  L('    Ok := False;');
  L('    P4SqlErrMsg := ''pilote inconnu'';');
  L('  End;');
  L('  If Not Ok Then Begin P4NetShut(C); Exit; End;');
  L('  If D = P4D_MYSQL Then');
  L('  Begin');
  L('    P4SqlNew; P4SqlTxt(''SET SESSION sql_mode = CONCAT(@@SESSION.sql_mode, '''',NO_BACKSLASH_ESCAPES,PIPES_AS_CONCAT'''')'');');
  L('    P4ResInit(P4LastRes);');
  L('    Lp := P4NewLong(P4Sql, P4SqlLen);');
  L('    Ok := P4MyExec(C, Lp, P4LastRes);');
  L('    P4FreeLong(Lp);');
  L('    P4ResFree(P4LastRes);');
  L('  End;');
  L('  P4NetConnect := Ok;');
  L('End;');
End;

Procedure Rt33;
Begin
  L('Function P4NetExec(C : LongInt; P : P4PLong; Var R : P4TResult) : Boolean;');
  L('Begin');
  L('  P4NetExec := False;');
  L('  If (P4Conns[C].Driver <> P4D_ORACLE) And (P4Rx[C].Sock < 0) Then');
  L('  Begin');
  L('    P4SqlErrMsg := ''connexion '' + P4DriverName(P4Conns[C].Driver) + '' ferm''#130''e'';');
  L('    Exit;');
  L('  End;');
  L('  Case P4Conns[C].Driver Of');
  L('    P4D_PG : P4NetExec := P4PgExec(C, P, R);');
  L('    P4D_MYSQL : P4NetExec := P4MyExec(C, P, R);');
  L('    P4D_MSSQL : P4NetExec := P4TdsExec(C, P, R);');
  L('    P4D_ORACLE : P4NetExec := P4OraExec(C, P, R);');
  L('  Else');
  L('    P4SqlErrMsg := ''pilote non disponible'';');
  L('  End;');
  L('End;');
  L('Procedure P4NetClose(C : LongInt);');
  L('Var B : P4TBuf;');
  L('Begin');
  L('  P4BInit(B);');
  L('  If P4Rx[C].Sock >= 0 Then');
  L('    Case P4Conns[C].Driver Of');
  L('      P4D_PG : P4PgSend(C, Ord(''X''), B);');
  L('      P4D_MYSQL : Begin P4BByte(B, 1); P4MySeq[C] := 0; P4MySend(C, B); End;');
  L('    End;');
  L('  P4BFree(B);');
  L('  P4NetShut(C);');
  L('End;');
  L('Procedure P4RfcPut(Var B : P4TBuf; S : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do');
  L('    If (Ord(S[I]) < 32) Or (S[I] = ''%'') Then P4BStr(B, ''%'' + P4Up(P4Hex2(Ord(S[I]))))');
  L('    Else P4BByte(B, Ord(S[I]));');
  L('End;');
  L('Function P4RfcGet(Var B : P4TBuf; From : LongInt) : String;');
  L('Var S : String; I, V, K, D : LongInt;');
  L('Begin');
  L('  S := ''''; I := From;');
  L('  While (I < B.Len) And (Length(S) < 255) Do');
  L('  Begin');
  L('    If (B.P^[I] = Ord(''%'')) And (I + 2 < B.Len) Then');
  L('    Begin');
  L('      V := 0;');
  L('      For K := 1 To 2 Do');
  L('      Begin');
  L('        D := Pos(UpCase(Chr(B.P^[I + K])), ''0123456789ABCDEF'') - 1;');
  L('        If D < 0 Then D := 0;');
  L('        V := V * 16 + D;');
  L('      End;');
  L('      S := S + Chr(V); I := I + 3;');
  L('    End');
  L('    Else Begin S := S + Chr(B.P^[I]); Inc(I); End;');
  L('  End;');
  L('  P4RfcGet := S;');
  L('End;');
  L('Procedure P4RfcPars(Var B : P4TBuf);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To P4ParN Do');
  L('  Begin');
  L('    P4BStr(B, ''P '' + P4ParK[I] + ''='');');
  L('    P4RfcPut(B, P4ParV[I]);');
  L('    P4BStr(B, #13#10);');
  L('  End;');
  L('  P4BStr(B, ''END''#13#10);');
  L('End;');
  L('Procedure P4RfcParLine(Var L : P4TBuf);');
  L('Var I : LongInt; K : String;');
  L('Begin');
  L('  I := 2; K := '''';');
  L('  While (I < L.Len) And (L.P^[I] <> Ord(''='')) Do Begin K := K + Chr(L.P^[I]); Inc(I); End;');
  L('  P4ParSet(K, P4RfcGet(L, I + 1));');
  L('End;');
  L('Function P4RfcCall(Dest, Name : String) : LongInt;');
  L('Var B, L : P4TBuf; H, Msg, W : String; Port, Rc, Cd : LongInt; Done, First : Boolean;');
  L('Begin');
  L('  H := Dest; Port := 3300;');
  L('  If Pos('':'', H) > 0 Then Begin Val(Copy(H, Pos('':'', H) + 1, 10), Port, Cd); H := Copy(H, 1, Pos('':'', H) - 1); End;');
  L('  Rc := 3; Msg := ''''; Done := False;');
  L('  P4BInit(B); P4BInit(L);');
  L('  If P4NetOpen(0, H, Port) Then');
  L('  Begin');
  L('    P4BStr(B, ''P4RFC 1''#13#10);');
  L('    If GetEnv(''P4RFCKEY'') <> '''' Then P4BStr(B, ''KEY '' + GetEnv(''P4RFCKEY'') + #13#10);');
  L('    P4BStr(B, ''CALL '' + Name + #13#10);');
  L('    P4RfcPars(B);');
  L('    If P4NetSend(0, B) Then');
  L('    Begin');
  L('      First := True;');
  L('      While P4NetLine(0, L) Do');
  L('      Begin');
  L('        W := P4BufToStr(L);');
  L('        If Copy(W, 1, 3) = ''RC '' Then Val(Copy(W, 4, 10), Rc, Cd)');
  L('        Else If Copy(W, 1, 4) = ''MSG '' Then Msg := P4RfcGet(L, 4)');
  L('        Else If Copy(W, 1, 2) = ''P '' Then');
  L('        Begin');
  L('          If First Then Begin P4ParClear; First := False; End;');
  L('          P4RfcParLine(L);');
  L('        End');
  L('        Else If W = ''END'' Then Begin Done := True; Break; End;');
  L('      End;');
  L('      If Not Done Then Begin Rc := 3; Msg := ''r''#130''ponse RFC incompl''#138''te''; End;');
  L('    End');
  L('    Else Msg := P4SqlErrMsg;');
  L('    P4NetShut(0);');
  L('  End');
  L('  Else Msg := P4SqlErrMsg;');
  L('  P4BFree(B); P4BFree(L);');
  L('  Sys.SubRC := Rc;');
  L('  P4RfcCall := Rc;');
  L('  If Rc = 8 Then P4Message(''E'', Msg)');
  L('  Else If Rc <> 0 Then P4ShowMessage(''W'', ''RFC '' + Name + '' ('' + Dest + '') : '' + Msg);');
  L('End;');
  L('Procedure P4RfcServe(Port : LongInt);');
  L('Var Ls, S, I, Rc, Fm : LongInt; B, L : P4TBuf; W, Key, Name, Msg : String; Pr : P4TFMProc; Old : Boolean;');
  L('{$IFDEF OS2PC}');
  L('    A : Array[0..15] Of Byte;');
  L('{$ELSE}');
  L('    A : TInetSockAddr; One : LongInt;');
  L('{$ENDIF}');
  L('Begin');
  L('  {$IFDEF P4NONET}');
  L('  WriteLn(''RFC : pas de r''#130''seau dans un ex''#130''cutable LX'');');
  L('  Exit;');
  L('  {$ELSE}');
  L('  {$IFDEF OS2PC}');
  L('  If Not P4NetReady Then Begin P4SkInit; P4NetReady := True; End;');
  L('  Ls := P4SkSocket(2, 1, 0);');
  L('  For I := 0 To 15 Do A[I] := 0;');
  L('  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;');
  L('  If (Ls < 0) Or (P4SkBind(Ls, LongInt(@A), 16) <> 0) Or (P4SkListen(Ls, 5) <> 0) Then');
  L('  {$ELSE}');
  L('  Ls := fpSocket(AF_INET, SOCK_STREAM, 0);');
  L('  One := 1;');
  L('  fpSetSockOpt(Ls, SOL_SOCKET, SO_REUSEADDR, @One, SizeOf(One));');
  L('  FillChar(A, SizeOf(A), 0);');
  L('  A.sin_family := AF_INET; A.sin_port := htons(Port);');
  L('  If (Ls < 0) Or (fpBind(Ls, @A, SizeOf(A)) <> 0) Or (fpListen(Ls, 5) <> 0) Then');
  L('  {$ENDIF}');
  L('  Begin');
  L('    WriteLn(''RFC : port '', Port, '' indisponible'');');
  L('    Exit;');
  L('  End;');
  L('  Write(''Serveur RFC Pascal/4 ('', Sys.ProgName, '') : port '', Port, '' ; modules :'');');
  L('  For I := 1 To P4NFMs Do If P4FMs[I].Remote Then Write('' '', P4FMs[I].Name);');
  L('  WriteLn;');
  L('  P4BInit(B); P4BInit(L);');
  L('  While True Do');
  L('  Begin');
  L('    {$IFDEF OS2PC}');
  L('    S := P4SkAccept(Ls, 0, 0);');
  L('    {$ELSE}');
  L('    S := fpAccept(Ls, Nil, Nil);');
  L('    {$ENDIF}');
  L('    If S < 0 Then Continue;');
  L('    P4Rx[0].Sock := S; P4Rx[0].Pos := 0; P4Rx[0].Len := 0;');
  L('    Key := ''''; Name := ''''; P4ParClear;');
  L('    While P4NetLine(0, L) Do');
  L('    Begin');
  L('      W := P4BufToStr(L);');
  L('      If Copy(W, 1, 4) = ''KEY '' Then Key := Copy(W, 5, 255)');
  L('      Else If Copy(W, 1, 5) = ''CALL '' Then Name := P4Up(Copy(W, 6, 255))');
  L('      Else If Copy(W, 1, 2) = ''P '' Then P4RfcParLine(L)');
  L('      Else If W = ''END'' Then Break;');
  L('    End;');
  L('    Rc := 1; Msg := ''module fonction inconnu : '' + Name;');
  L('    Fm := 0;');
  L('    For I := 1 To P4NFMs Do If P4FMs[I].Name = Name Then Fm := I;');
  L('    If (GetEnv(''P4RFCKEY'') <> '''') And (Key <> GetEnv(''P4RFCKEY'')) Then');
  L('    Begin Rc := 2; Msg := ''cl''#130'' RFC refus''#130''e''; End');
  L('    Else If (Fm > 0) And Not P4FMs[Fm].Remote Then');
  L('    Begin Rc := 2; Msg := ''module non permis en RFC (REMOTE absent) : '' + Name; End');
  L('    Else If Fm > 0 Then');
  L('    Begin');
  L('      Pr := P4FMs[Fm].Proc;');
  L('      Old := P4CatchErr; P4CatchErr := True;');
  L('      Sys.SubRC := 0; Sys.Message := '''';');
  L('      Try');
  L('        Pr;');
  L('        Rc := Sys.SubRC;');
  L('      Except');
  L('        Rc := 8;');
  L('      End;');
  L('      P4CatchErr := Old;');
  L('      Msg := Sys.Message;');
  L('    End;');
  L('    B.Len := 0;');
  L('    P4BStr(B, ''RC '' + P4IntStr(Rc) + #13#10''MSG '');');
  L('    P4RfcPut(B, Msg);');
  L('    P4BStr(B, #13#10);');
  L('    P4RfcPars(B);');
  L('    P4NetSend(0, B);');
  L('    P4NetShut(0);');
  L('    WriteLn(''RFC '', Name, '' : code '', Rc);');
  L('  End;');
  L('  {$ENDIF}');
  L('End;');
  L('Var');
  L('  P4OutRedir : Boolean;');
  L('  P4OutName : String;');
  L('  P4ListMode : Boolean;');
  L('{ sortie (liste) vers un fichier : journal d''un travail (/JOB:nom) ou liste');
  L('  interactive (ON LINESELECT) }');
  L('Procedure P4OutTo(Name : String);');
  L('Begin');
  L('  P4OutName := Name;');
  L('  Close(P4Out);');
  L('  Assign(P4Out, Name);');
  L('  {$I-} Rewrite(P4Out); {$I+}');
  L('  If IOResult <> 0 Then');
  L('  Begin');
  L('    Assign(P4Out, ''''); Rewrite(P4Out);');
  L('    P4OutRedir := False;');
  L('    Exit;');
  L('  End;');
  L('  P4OutRedir := True;');
  L('End;');
  L('Procedure P4OutRestore;');
  L('Begin');
  L('  If Not P4OutRedir Then Exit;');
  L('  Close(P4Out);');
  L('  Assign(P4Out, ''''); Rewrite(P4Out);');
  L('  P4OutRedir := False;');
  L('End;');
  L('Procedure P4Start(Name : String);');
  L('Var I : LongInt; A, K, V : String; Y, M, D, W, H, Mi, Sc, S100 : Word;');
  L('Begin');
  L('  Assign(P4Out, ''''); Rewrite(P4Out);');
  L('  Sys.ProgName := Name;');
  L('  Sys.SubRC := 0; Sys.TabIndex := 0; Sys.DBCount := 0;');
  L('  GetDate(Y, M, D, W);');
  L('  Sys.Date := P4EncodeDate(Y, M, D);');
  L('  GetTime(H, Mi, Sc, S100);');
  L('  Sys.Time := H * 3600 + Mi * 60 + Sc;');
  L('  Sys.UserName := P4Up(P4Env(''USER''));');
  L('  If Sys.UserName = '''' Then Sys.UserName := P4Up(P4Env(''USERNAME''));');
  L('  If Sys.UserName = '''' Then Sys.UserName := ''OS2USER'';');
  L('  Sys.Language := P4Up(Copy(P4Env(''LANG''), 1, 2));');
  L('  If Sys.Language = '''' Then Sys.Language := ''FR'';');
  L('  Sys.ClientID := P4Env(''P4CLIENT'');');
  L('  If Sys.ClientID = '''' Then Sys.ClientID := ''100'';');
  L('  Sys.PageNumber := 0; Sys.LineNumber := 0;');
  L('  Sys.PageWidth := 80; Sys.PageLength := 0;');
  L('  Sys.UCommand := ''''; Sys.ListLine := ''''; Sys.Message := ''''; Sys.MsgType := '' '';');
  L('  Sys.BatchMode := False;');
  L('  P4AtLineStart := True; P4InHeader := False; P4LineOnPage := 0;');
  L('  P4LockDir := P4TempDir;');
  L('  P4AuthFile := ''P4AUTH.CFG'';');
End;

Procedure Rt34;
Begin
  L('  P4CurConn := 0; P4NConns := 0; P4TxDepth := 0; P4TryDepth := 0;');
  L('  P4ArgN := 0; P4JobName := ''''; P4RfcPort := 0;');
  L('  For I := 1 To ParamCount Do');
  L('  Begin');
  L('    A := ParamStr(I);');
  L('    If (A <> '''') And ((A[1] = ''/'') Or (A[1] = ''-'')) And (Pos(''='', A) = 0) Then');
  L('    Begin');
  L('      K := P4Up(Copy(A, 2, 80)); V := '''';');
  L('      If Pos('':'', K) > 0 Then');
  L('      Begin');
  L('        V := Copy(A, Pos('':'', A) + 1, 80);');
  L('        K := Copy(K, 1, Pos('':'', K) - 1);');
  L('      End;');
  L('      If K = ''BATCH'' Then P4Batch := True');
  L('      Else If K = ''JOB'' Then Begin P4JobName := V; P4Batch := True; End');
  L('      Else If K = ''RFC'' Then Begin P4RfcPort := P4StrToInt(V, Sys.BatchMode); P4Batch := True; End');
  L('      Else If K = ''DDL'' Then Begin P4ShowDdl := True; P4DdlDialect := P4DriverOf(V); End');
  L('      Else If K = ''USER'' Then Sys.UserName := P4Up(V)');
  L('      Else If K = ''LANG'' Then Sys.Language := P4Up(V)');
  L('      Else If K = ''AUTH'' Then P4AuthFile := V');
  L('      Else If K = ''LOCKS'' Then P4LockDir := V;');
  L('    End');
  L('    Else If Pos(''='', A) > 0 Then');
  L('    Begin');
  L('      If P4ArgN < P4MaxArgs Then');
  L('      Begin');
  L('        Inc(P4ArgN);');
  L('        P4ArgK[P4ArgN] := P4Up(Copy(A, 1, Pos(''='', A) - 1));');
  L('        P4ArgV[P4ArgN] := Copy(A, Pos(''='', A) + 1, 80);');
  L('      End;');
  L('    End;');
  L('  End;');
  L('  Sys.BatchMode := P4Batch;');
  L('  If P4DdlDialect = 0 Then P4DdlDialect := P4D_SQLITE;');
  L('  If P4JobName <> '''' Then');
  L('  Begin');
  L('    P4OutTo(P4JobName + ''.LOG'');');
  L('    WriteLn(P4Out, ''Pascal/4 - travail '', P4JobName, '' ('', Name, '') '', P4DateStr(Sys.Date), '' '', P4TimeStr(Sys.Time));');
  L('  End;');
  L('End;');
  L('Procedure P4Stop;');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To P4NConns Do');
  L('    If P4Conns[I].Open Then');
  L('    Begin');
  L('      P4CurConn := I;');
  L('      P4Commit;');
  L('      P4Disconnect(P4Conns[I].Name);');
  L('    End;');
  L('  P4DequeueAll;');
  L('  If P4JobName <> '''' Then');
  L('  Begin');
  L('    WriteLn(P4Out, ''Fin du travail '', P4JobName, '' : code '', Sys.SubRC);');
  L('    P4OutRestore;');
  L('  End;');
  L('  {$I-} Close(P4Out); {$I+}');
  L('  If IOResult <> 0 Then ;');
  L('End;');
  L('{$IFDEF OS2PC}');
  L('Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External ''DOSCALLS'';');
  L('{$ENDIF}');
  L('Var');
  L('  P4ExecBuf : Array[0..1023] Of Char;');
  L('  P4ExecFail : Array[0..63] Of Char;');
  L('  P4Prog : String;');
  L('Procedure P4PutZ(Var Ofs : LongInt; S : String);');
  L('Var I : LongInt;');
  L('Begin');
  L('  For I := 1 To Length(S) Do');
  L('    If Ofs < 1022 Then Begin P4ExecBuf[Ofs] := S[I]; Inc(Ofs); End;');
  L('  P4ExecBuf[Ofs] := Chr(0); Inc(Ofs);');
  L('End;');
  L('{ Mode : 0 = attendre la fin (AND WAIT), 1 = arriere-plan (AND RETURN) ;');
  L('  retour : code de sortie (attente) ou 0 si lance, code d''erreur OS/2 sinon }');
  L('Function P4Submit(Prog, Args, Job : String; Mode : LongInt) : LongInt;');
  L('Var Ofs, R : LongInt; Res : Array[0..1] Of LongInt; Pid : LongInt;');
  L('Begin');
  L('  If Pos(''.'', Prog) = 0 Then Prog := Prog + ''.EXE'';');
  L('  Args := ''/BATCH '' + Args;');
  L('  If Job <> '''' Then Args := ''/JOB:'' + Job + '' '' + Args;');
  L('  {$IFDEF OS2PC}');
  L('  Ofs := 0;');
  L('  P4PutZ(Ofs, Prog);');
  L('  P4PutZ(Ofs, Args);');
  L('  P4ExecBuf[Ofs] := Chr(0);');
  L('  Res[0] := 0; Res[1] := 0;');
  L('  P4ExecFail[0] := Chr(0);');
  L('  P4Prog := Prog + Chr(0);');
  L('  If Mode = 0 Then');
  L('  Begin');
  L('    R := DosExecPgm(LongInt(@P4ExecFail), 64, 0, LongInt(@P4ExecBuf), 0, LongInt(@Res), LongInt(@P4Prog[1]));');
  L('    If R = 0 Then R := Res[1];');
  L('  End');
  L('  Else');
  L('  Begin');
  L('    R := DosExecPgm(LongInt(@P4ExecFail), 64, 2, LongInt(@P4ExecBuf), 0, LongInt(@Res), LongInt(@P4Prog[1]));');
  L('  End;');
  L('  If Pid = 0 Then ;');
  L('  {$ELSE}');
  L('  Exec(Prog, Args);');
  L('  R := DosError;');
  L('  If R = 0 Then R := DosExitCode;');
  L('  If Ofs = 0 Then ; If Pid = 0 Then ; If Res[0] = 0 Then ;');
  L('  {$ENDIF}');
  L('  Sys.SubRC := R;');
  L('  P4Submit := R;');
  L('End;');
  L('{ Apparence d''une fenetre OS/2 en mode texte : barre de titre bleue, fond gris,');
  L('  zones de saisie turquoise, ligne des touches de fonction en bas. }');
  L('Const');
  L('  P4MaxScr = 96;');
  L('  P4SK_TEXT = 1; P4SK_FIELD = 2; P4SK_BUTTON = 3; P4SK_BOX = 4;');
  L('Type');
  L('  P4TScrItem = Record');
  L('    Kind, Row, Col, Width : LongInt;');
  L('    Txt : String[80];');
  L('    Cmd : String[20];');
  L('    P : Pointer;');
  L('    FKind, FSize, FDec, TypeId, Fld : LongInt;');
  L('    ReadOnly, Chk : Boolean;');
  L('    Edit : String;');
  L('  End;');
  L('Var');
  L('  P4Scr : Array[1..P4MaxScr] Of P4TScrItem;');
  L('  P4NScr : LongInt;');
  L('  P4ScrTitle : String[78];');
  L('  P4ScrMsg : String[78];');
  L('  P4ScrMsgErr : Boolean;');
  L('Procedure P4UiColor(Fg, Bg : LongInt);');
  L('Begin');
  L('  TextColor(Fg); TextBackground(Bg);');
  L('End;');
  L('Procedure P4UiAt(R, C : LongInt; S : String);');
  L('Begin');
  L('  If (R < 1) Or (R > 25) Or (C < 1) Or (C > 80) Then Exit;');
  L('  If C + Length(S) - 1 > 80 Then S := Copy(S, 1, 81 - C);');
  L('  If (R = 25) And (C + Length(S) - 1 >= 80) Then S := Copy(S, 1, 79 - C);');
  L('  GotoXY(C, R); Write(S);');
  L('End;');
  L('Procedure P4UiFrame(Title : String; Keys : String);');
  L('Var R : LongInt; L : String;');
  L('Begin');
  L('  P4UiColor(0, 7); ClrScr;');
  L('  L := '' '' + Title;');
  L('  While Length(L) < 80 Do L := L + '' '';');
  L('  P4UiColor(15, 1); P4UiAt(1, 1, L);');
  L('  L := '' '' + Keys;');
  L('  While Length(L) < 79 Do L := L + '' '';');
  L('  P4UiColor(15, 1); P4UiAt(25, 1, L);');
  L('  P4UiColor(0, 7);');
  L('  If R = 0 Then ;');
  L('End;');
  L('Procedure P4UiMsg(S : String; Err : Boolean);');
  L('Var L : String;');
  L('Begin');
  L('  L := '' '' + S;');
  L('  While Length(L) < 80 Do L := L + '' '';');
  L('  If Err Then P4UiColor(15, 4) Else P4UiColor(0, 7);');
  L('  P4UiAt(24, 1, L);');
  L('  P4UiColor(0, 7);');
  L('End;');
  L('Function P4UiKey : LongInt;');
  L('Var C : Char;');
  L('Begin');
  L('  C := ReadKey;');
  L('  If C = #0 Then P4UiKey := 256 + Ord(ReadKey) Else P4UiKey := Ord(C);');
  L('End;');
  L('Const');
  L('  P4KY_F1 = 315; P4KY_F3 = 317; P4KY_F5 = 319; P4KY_F8 = 322; P4KY_UP = 328; P4KY_DOWN = 336;');
  L('  P4KY_LEFT = 331; P4KY_RIGHT = 333; P4KY_HOME = 327; P4KY_END = 335; P4KY_DEL = 339;');
  L('  P4KY_PGUP = 329; P4KY_PGDN = 337; P4KY_STAB = 271;');
  L('Function P4UiEdit(R, C, W : LongInt; Var S : String; Chk : Boolean) : LongInt;');
  L('Var K, Pos_ : LongInt; Done : Boolean; Sh : String;');
  L('Begin');
  L('  Pos_ := Length(S) + 1;');
  L('  Done := False;');
  L('  K := 0;');
  L('  Repeat');
  L('    P4UiColor(0, 3);');
  L('    If Chk Then');
  L('    Begin');
  L('      If S = ''X'' Then Sh := ''[X]'' Else Sh := ''[ ]'';');
  L('      P4UiAt(R, C, Sh); GotoXY(C + 1, R);');
  L('    End');
  L('    Else');
  L('    Begin');
  L('      Sh := Copy(S, 1, W);');
  L('      While Length(Sh) < W Do Sh := Sh + '' '';');
  L('      P4UiAt(R, C, Sh);');
  L('      If Pos_ > W Then Pos_ := W;');
  L('      GotoXY(C + Pos_ - 1, R);');
  L('    End;');
  L('    K := P4UiKey;');
  L('    If Chk Then');
  L('    Begin');
  L('      If K = 32 Then Begin If S = ''X'' Then S := '''' Else S := ''X''; End');
  L('      Else Done := True;');
  L('    End');
  L('    Else');
  L('      Case K Of');
  L('        8 : If Pos_ > 1 Then Begin Delete(S, Pos_ - 1, 1); Dec(Pos_); End;');
  L('        P4KY_DEL : If Pos_ <= Length(S) Then Delete(S, Pos_, 1);');
  L('        P4KY_LEFT : If Pos_ > 1 Then Dec(Pos_);');
  L('        P4KY_RIGHT : If Pos_ <= Length(S) Then Inc(Pos_);');
  L('        P4KY_HOME : Pos_ := 1;');
  L('        P4KY_END : Pos_ := Length(S) + 1;');
  L('        32..126, 128..254 :');
  L('          If Length(S) < W Then Begin Insert(Chr(K), S, Pos_); Inc(Pos_); End;');
  L('      Else');
  L('        Done := True;');
  L('      End;');
  L('  Until Done;');
  L('  P4UiColor(0, 3);');
  L('  If Not Chk Then');
  L('  Begin');
  L('    Sh := Copy(S, 1, W);');
  L('    While Length(Sh) < W Do Sh := Sh + '' '';');
  L('    P4UiAt(R, C, Sh);');
  L('  End;');
  L('  P4UiColor(0, 7);');
  L('  P4UiEdit := K;');
  L('End;');
  L('Function P4SelScreen(Title : String) : Boolean;');
  L('Var I, K, Cur, R, W : LongInt; Msg : String; Ok : Boolean;');
  L('Begin');
  L('  For I := 1 To P4NPars Do');
  L('  Begin');
  L('    P4Pars[I].Edit := P4ParText(I);');
  L('    If P4Pars[I].IsChk Then');
  L('      If P4Up(P4Pars[I].Edit) = ''TRUE'' Then P4Pars[I].Edit := ''X'' Else P4Pars[I].Edit := '''';');
  L('  End;');
  L('  Msg := P4SelErr; P4SelErr := ''''; Cur := 1;');
  L('  P4SelScreen := False;');
  L('  While True Do');
  L('  Begin');
  L('    P4UiFrame(Title + '' - Ecran de s''#130''lection'', ''F8=Ex''#130''cuter  F3=Retour  Tab=Zone suivante  F1=Aide'');');
  L('    P4UiColor(1, 7); P4UiAt(3, 3, ''Crit''#138''res de s''#130''lection''); P4UiColor(0, 7);');
  L('    For I := 1 To P4NPars Do');
  L('    Begin');
  L('      R := 4 + I;');
  L('      P4UiAt(R, 3, P4PadR(P4Pars[I].Lbl, 26));');
  L('      W := P4Pars[I].Size - 1;');
  L('      If P4Pars[I].IsSel Or (W > 40) Or (W < 1) Then W := 40;');
  L('      If Not P4IsNumKind(P4Pars[I].Kind) And (P4Pars[I].Kind = P4K_DATE) Then W := 10;');
  L('      If P4IsNumKind(P4Pars[I].Kind) Then W := 15;');
  L('      P4UiColor(0, 3);');
  L('      If P4Pars[I].IsChk Then');
  L('      Begin');
  L('        If P4Pars[I].Edit = ''X'' Then P4UiAt(R, 30, ''[X]'') Else P4UiAt(R, 30, ''[ ]'');');
End;

Procedure Rt35;
Begin
  L('      End');
  L('      Else P4UiAt(R, 30, P4PadR(P4Pars[I].Edit, W));');
  L('      P4UiColor(8, 7);');
  L('      If P4Pars[I].IsSel Then P4UiAt(R, 71, ''(A*,1..9)'')');
  L('      Else If P4Pars[I].Req Then P4UiAt(R, 71, ''(requis)'');');
  L('      P4UiColor(0, 7);');
  L('    End;');
  L('    P4UiMsg(Msg, Msg <> '''');');
  L('    If P4NPars = 0 Then Begin P4SelScreen := True; Exit; End;');
  L('    R := 4 + Cur;');
  L('    W := P4Pars[Cur].Size - 1;');
  L('    If P4Pars[Cur].IsSel Or (W > 40) Or (W < 1) Then W := 40;');
  L('    If P4Pars[Cur].Kind = P4K_DATE Then W := 10;');
  L('    If P4IsNumKind(P4Pars[Cur].Kind) Then W := 15;');
  L('    K := P4UiEdit(R, 30, W, P4Pars[Cur].Edit, P4Pars[Cur].IsChk);');
  L('    Msg := '''';');
  L('    Case K Of');
  L('      9, P4KY_DOWN : If Cur < P4NPars Then Inc(Cur) Else Cur := 1;');
  L('      P4KY_STAB, P4KY_UP : If Cur > 1 Then Dec(Cur) Else Cur := P4NPars;');
  L('      P4KY_F1 : Msg := ''Saisir les crit''#138''res puis F8. Motifs : A* ; intervalles : 10..20 ; exclure : !X'';');
  L('      27, P4KY_F3 :');
  L('        Begin');
  L('          P4UiColor(7, 0); ClrScr;');
  L('          Exit;');
  L('        End;');
  L('      13, P4KY_F8 :');
  L('        Begin');
  L('          Ok := True;');
  L('          For I := 1 To P4NPars Do');
  L('          Begin');
  L('            If P4Pars[I].IsChk Then');
  L('            Begin');
  L('              If P4Pars[I].Edit = ''X'' Then P4ParAssign(I, ''TRUE'') Else P4ParAssign(I, ''FALSE'');');
  L('            End');
  L('            Else If Not P4ParAssign(I, P4Pars[I].Edit) Then');
  L('            Begin');
  L('              Msg := ''Valeur invalide : '' + P4Pars[I].Lbl; Cur := I; Ok := False; Break;');
  L('            End;');
  L('          End;');
  L('          If Ok Then');
  L('            If Not P4ParCheck(Msg) Then Ok := False;');
  L('          If Ok Then');
  L('          Begin');
  L('            P4UiColor(7, 0); ClrScr;');
  L('            P4SelScreen := True;');
  L('            Exit;');
  L('          End;');
  L('        End;');
  L('    End;');
  L('  End;');
  L('End;');
  L('Procedure P4ScrBegin(Title : String);');
  L('Begin');
  L('  P4NScr := 0; P4ScrTitle := Title; P4ScrMsg := ''''; P4ScrMsgErr := False;');
  L('End;');
  L('Procedure P4ScrAdd(Kind, R, C, W : LongInt; Txt, Cmd : String);');
  L('Begin');
  L('  If P4NScr >= P4MaxScr Then Exit;');
  L('  Inc(P4NScr);');
  L('  P4Scr[P4NScr].Kind := Kind; P4Scr[P4NScr].Row := R; P4Scr[P4NScr].Col := C;');
  L('  P4Scr[P4NScr].Width := W; P4Scr[P4NScr].Txt := Txt; P4Scr[P4NScr].Cmd := Cmd;');
  L('  P4Scr[P4NScr].P := Nil; P4Scr[P4NScr].TypeId := 0; P4Scr[P4NScr].Fld := 0;');
  L('  P4Scr[P4NScr].ReadOnly := False; P4Scr[P4NScr].Chk := False; P4Scr[P4NScr].Edit := '''';');
  L('End;');
  L('Procedure P4ScrText(R, C : LongInt; S : String);');
  L('Begin');
  L('  P4ScrAdd(P4SK_TEXT, R, C, Length(S), S, '''');');
  L('End;');
  L('Procedure P4ScrBox(R, C, H, W : LongInt; S : String);');
  L('Begin');
  L('  P4ScrAdd(P4SK_BOX, R, C, W, S, '''');');
  L('  P4Scr[P4NScr].FSize := H;');
  L('End;');
  L('Procedure P4ScrButton(R, C : LongInt; S, Cmd : String);');
  L('Begin');
  L('  P4ScrAdd(P4SK_BUTTON, R, C, Length(S) + 4, S, P4Up(Cmd));');
  L('End;');
  L('Procedure P4ScrField(R, C, W : LongInt; Lbl : String; P : Pointer; Kind, Size, Dec_, T, F : LongInt; RO : Boolean);');
  L('Begin');
  L('  P4ScrAdd(P4SK_FIELD, R, C, W, Lbl, '''');');
  L('  P4Scr[P4NScr].P := P; P4Scr[P4NScr].FKind := Kind; P4Scr[P4NScr].FSize := Size;');
  L('  P4Scr[P4NScr].FDec := Dec_; P4Scr[P4NScr].TypeId := T; P4Scr[P4NScr].Fld := F;');
  L('  P4Scr[P4NScr].ReadOnly := RO; P4Scr[P4NScr].Chk := Kind = P4K_BOOL;');
  L('  If W <= 0 Then');
  L('  Begin');
  L('    W := Size - 1;');
  L('    If P4IsNumKind(Kind) Then W := 15;');
  L('    If Kind = P4K_DATE Then W := 10;');
  L('    If Kind = P4K_TIME Then W := 8;');
  L('    If (Kind = P4K_DTIME) Or (Kind = P4K_TSTAMP) Then W := 19;');
  L('    If W > 50 Then W := 50;');
  L('    If W < 1 Then W := 10;');
  L('    P4Scr[P4NScr].Width := W;');
  L('  End;');
  L('End;');
  L('Procedure P4ScrMessage(S : String; Err : Boolean);');
  L('Begin');
  L('  P4ScrMsg := S; P4ScrMsgErr := Err;');
  L('End;');
  L('Function P4ScrFieldCol(I : LongInt) : LongInt;');
  L('Begin');
  L('  If P4Scr[I].Txt = '''' Then P4ScrFieldCol := P4Scr[I].Col');
  L('  Else P4ScrFieldCol := P4Scr[I].Col + 22;');
  L('End;');
  L('Procedure P4ScrDraw(Cur : LongInt);');
  L('Var I, J : LongInt; S : String;');
  L('Begin');
  L('  P4UiFrame(P4ScrTitle, ''Entr''#130''e=Valider  F3=Retour  Tab=Zone suivante  F1=Aide'');');
  L('  For I := 1 To P4NScr Do');
  L('  Begin');
  L('    Case P4Scr[I].Kind Of');
  L('      P4SK_TEXT : Begin P4UiColor(0, 7); P4UiAt(P4Scr[I].Row + 2, P4Scr[I].Col, P4Scr[I].Txt); End;');
  L('      P4SK_BOX :');
  L('        Begin');
  L('          P4UiColor(1, 7);');
  L('          S := #218 + '' '' + P4Scr[I].Txt + '' '';');
  L('          While Length(S) < P4Scr[I].Width - 1 Do S := S + #196;');
  L('          P4UiAt(P4Scr[I].Row + 2, P4Scr[I].Col, S + #191);');
  L('          For J := 1 To P4Scr[I].FSize - 2 Do');
  L('          Begin');
  L('            P4UiAt(P4Scr[I].Row + 2 + J, P4Scr[I].Col, #179);');
  L('            P4UiAt(P4Scr[I].Row + 2 + J, P4Scr[I].Col + P4Scr[I].Width - 1, #179);');
  L('          End;');
  L('          S := #192;');
  L('          While Length(S) < P4Scr[I].Width - 1 Do S := S + #196;');
  L('          P4UiAt(P4Scr[I].Row + 1 + P4Scr[I].FSize, P4Scr[I].Col, S + #217);');
  L('          P4UiColor(0, 7);');
  L('        End;');
  L('      P4SK_FIELD :');
  L('        Begin');
  L('          P4UiColor(0, 7);');
  L('          If P4Scr[I].Txt <> '''' Then P4UiAt(P4Scr[I].Row + 2, P4Scr[I].Col, P4PadR(P4Scr[I].Txt, 21));');
  L('          If P4Scr[I].ReadOnly Then P4UiColor(0, 7) Else P4UiColor(0, 3);');
  L('          If P4Scr[I].Chk Then');
  L('          Begin');
  L('            If P4Scr[I].Edit = ''X'' Then S := ''[X]'' Else S := ''[ ]'';');
  L('          End');
  L('          Else S := P4PadR(P4Scr[I].Edit, P4Scr[I].Width);');
  L('          P4UiAt(P4Scr[I].Row + 2, P4ScrFieldCol(I), S);');
  L('          P4UiColor(0, 7);');
  L('        End;');
  L('      P4SK_BUTTON :');
  L('        Begin');
  L('          If I = Cur Then P4UiColor(15, 1) Else P4UiColor(0, 7);');
  L('          P4UiAt(P4Scr[I].Row + 2, P4Scr[I].Col, ''< '' + P4Scr[I].Txt + '' >'');');
  L('          P4UiColor(0, 7);');
  L('        End;');
  L('    End;');
  L('  End;');
  L('  P4UiMsg(P4ScrMsg, P4ScrMsgErr);');
  L('End;');
  L('Function P4ScrFocusable(I : LongInt) : Boolean;');
  L('Begin');
  L('  P4ScrFocusable := ((P4Scr[I].Kind = P4SK_FIELD) And Not P4Scr[I].ReadOnly) Or (P4Scr[I].Kind = P4SK_BUTTON);');
  L('End;');
  L('Function P4ScrApply(Var Bad : LongInt) : Boolean;');
  L('Var I : LongInt; Msg, V : String;');
  L('Begin');
  L('  P4ScrApply := False;');
  L('  For I := 1 To P4NScr Do');
  L('    If (P4Scr[I].Kind = P4SK_FIELD) And Not P4Scr[I].ReadOnly Then');
  L('    Begin');
  L('      V := P4Scr[I].Edit;');
  L('      If P4Scr[I].Chk Then If V = ''X'' Then V := ''TRUE'' Else V := ''FALSE'';');
  L('      If (P4Scr[I].TypeId > 0) And (P4Scr[I].Fld > 0) Then');
  L('        If Not P4CheckValue(P4Scr[I].TypeId, P4Scr[I].Fld, V, Msg) Then');
  L('        Begin');
  L('          P4ScrMessage(Msg, True); Bad := I; Exit;');
  L('        End;');
  L('      If Not P4StrToVal(V, P4Scr[I].P, P4Scr[I].FKind, P4Scr[I].FSize, P4Scr[I].FDec) Then');
  L('      Begin');
  L('        P4ScrMessage(''Valeur invalide : '' + P4Scr[I].Txt, True); Bad := I; Exit;');
  L('      End;');
  L('    End;');
  L('  P4ScrApply := True;');
  L('End;');
  L('Procedure P4ScrRun;');
  L('Var I, K, Cur, Bad : LongInt; V : String;');
  L('Begin');
  L('  For I := 1 To P4NScr Do');
  L('    If P4Scr[I].Kind = P4SK_FIELD Then');
  L('    Begin');
  L('      V := P4ValToStr(P4Scr[I].P, P4Scr[I].FKind, P4Scr[I].FSize, P4Scr[I].FDec);');
  L('      If P4Scr[I].Chk Then If P4Up(V) = ''TRUE'' Then V := ''X'' Else V := '''';');
  L('      If (P4Scr[I].FKind = P4K_DATE) And (V = ''0000-00-00'') Then V := '''';');
  L('      P4Scr[I].Edit := V;');
  L('    End;');
  L('  Sys.UCommand := '''';');
  L('  If Sys.BatchMode Then Begin Sys.UCommand := ''BATCH''; Exit; End;');
  L('  Cur := 0;');
  L('  For I := P4NScr DownTo 1 Do If P4ScrFocusable(I) Then Cur := I;');
  L('  While True Do');
  L('  Begin');
  L('    P4ScrDraw(Cur);');
  L('    If Cur = 0 Then');
  L('    Begin');
  L('      K := P4UiKey;');
  L('      If (K = 27) Or (K = P4KY_F3) Or (K = 13) Then Begin Sys.UCommand := ''BACK''; Break; End;');
  L('      Continue;');
  L('    End;');
  L('    If P4Scr[Cur].Kind = P4SK_FIELD Then');
  L('      K := P4UiEdit(P4Scr[Cur].Row + 2, P4ScrFieldCol(Cur), P4Scr[Cur].Width, P4Scr[Cur].Edit, P4Scr[Cur].Chk)');
  L('    Else');
  L('    Begin');
  L('      GotoXY(P4Scr[Cur].Col + 2, P4Scr[Cur].Row + 2);');
  L('      K := P4UiKey;');
  L('    End;');
  L('    P4ScrMsg := '''';');
  L('    If (K = 27) Or (K = P4KY_F3) Then Begin Sys.UCommand := ''BACK''; Break; End;');
  L('    If K = P4KY_F1 Then');
  L('    Begin');
  L('      P4ScrMessage(''Tab : zone suivante ; Entr''#130''e : bouton ou validation ; F3 : retour'', False);');
  L('      Continue;');
  L('    End;');
  L('    If (K = 9) Or (K = P4KY_DOWN) Or (K = P4KY_RIGHT) And (P4Scr[Cur].Kind = P4SK_BUTTON) Then');
  L('    Begin');
  L('      I := Cur;');
  L('      Repeat Inc(I); If I > P4NScr Then I := 1; Until P4ScrFocusable(I);');
  L('      Cur := I; Continue;');
  L('    End;');
  L('    If (K = P4KY_STAB) Or (K = P4KY_UP) Or (K = P4KY_LEFT) And (P4Scr[Cur].Kind = P4SK_BUTTON) Then');
  L('    Begin');
  L('      I := Cur;');
  L('      Repeat Dec(I); If I < 1 Then I := P4NScr; Until P4ScrFocusable(I);');
  L('      Cur := I; Continue;');
  L('    End;');
  L('    If (K = 13) Or (K = 32) And (P4Scr[Cur].Kind = P4SK_BUTTON) Then');
  L('    Begin');
  L('      If P4Scr[Cur].Kind = P4SK_BUTTON Then Sys.UCommand := P4Scr[Cur].Cmd');
  L('      Else');
  L('      Begin');
  L('        Sys.UCommand := ''ENTER'';');
  L('        For I := 1 To P4NScr Do');
  L('          If (Sys.UCommand = ''ENTER'') And (P4Scr[I].Kind = P4SK_BUTTON) Then Sys.UCommand := P4Scr[I].Cmd;');
  L('      End;');
  L('      If (Sys.UCommand = ''CANCEL'') Or (Sys.UCommand = ''BACK'') Or (Sys.UCommand = ''EXIT'') Then Break;');
  L('      Bad := 0;');
  L('      If P4ScrApply(Bad) Then Break;');
  L('      If Bad > 0 Then Cur := Bad;');
  L('    End;');
  L('  End;');
  L('  P4UiColor(7, 0); ClrScr;');
  L('End;');
  L('Var');
  L('  P4ListLines : P4PPtrs;');
  L('  P4ListN, P4ListCap : LongInt;');
  L('Procedure P4ListLoad(Name : String);');
  L('Var F : Text; S : String; NP : P4PPtrs;');
  L('Begin');
  L('  P4ListN := 0;');
End;

Procedure Rt36;
Begin
  L('  Assign(F, Name);');
  L('  {$I-} Reset(F); {$I+}');
  L('  If IOResult <> 0 Then Exit;');
  L('  While Not Eof(F) Do');
  L('  Begin');
  L('    ReadLn(F, S);');
  L('    If P4ListN >= P4ListCap Then');
  L('    Begin');
  L('      If P4ListCap = 0 Then P4ListCap := 256 Else P4ListCap := P4ListCap * 2;');
  L('      GetMem(NP, P4ListCap * SizeOf(Pointer));');
  L('      If P4ListN > 0 Then');
  L('      Begin');
  L('        Move(P4ListLines^, NP^, P4ListN * SizeOf(Pointer));');
  L('        FreeMem(P4ListLines, (P4ListCap Div 2) * SizeOf(Pointer));');
  L('      End;');
  L('      P4ListLines := NP;');
  L('    End;');
  L('    P4ListLines^[P4ListN] := P4NewStr(S);');
  L('    Inc(P4ListN);');
  L('  End;');
  L('  Close(F);');
  L('End;');
  L('Procedure P4ListFree;');
  L('Var I : LongInt; P : P4PStr;');
  L('Begin');
  L('  For I := 0 To P4ListN - 1 Do');
  L('  Begin');
  L('    P := P4ListLines^[I]; P4DisposeStr(P);');
  L('  End;');
  L('  P4ListN := 0;');
  L('End;');
  L('Function P4ListLine(I : LongInt) : String;');
  L('Begin');
  L('  If (I < 1) Or (I > P4ListN) Then P4ListLine := ''''');
  L('  Else P4ListLine := P4PStr(P4ListLines^[I - 1])^;');
  L('End;');
  L('Procedure P4ListView(Title : String);');
  L('Var Top, Cur, K, I, H : LongInt; S, Cmd : String;');
  L('Begin');
  L('  Top := 1; Cur := 1; H := 21;');
  L('  P4ScrMsg := '''';');
  L('  While True Do');
  L('  Begin');
  L('    P4UiFrame(Title, ''Entr''#130''e/F2=Choisir  F3=Retour  F5=Commande  PgPr''#130''c/PgSuiv'');');
  L('    For I := 0 To H - 1 Do');
  L('    Begin');
  L('      S := P4ListLine(Top + I);');
  L('      If Length(S) > 80 Then S := Copy(S, 1, 80);');
  L('      While Length(S) < 80 Do S := S + '' '';');
  L('      If Top + I = Cur Then P4UiColor(15, 1) Else P4UiColor(0, 7);');
  L('      P4UiAt(2 + I, 1, S);');
  L('    End;');
  L('    P4UiColor(0, 7);');
  L('    P4UiMsg(P4ScrMsg, False);');
  L('    P4ScrMsg := '''';');
  L('    K := P4UiKey;');
  L('    Case K Of');
  L('      P4KY_UP : If Cur > 1 Then Dec(Cur);');
  L('      P4KY_DOWN : If Cur < P4ListN Then Inc(Cur);');
  L('      P4KY_PGUP : Begin Cur := Cur - H; If Cur < 1 Then Cur := 1; End;');
  L('      P4KY_PGDN : Begin Cur := Cur + H; If Cur > P4ListN Then Cur := P4ListN; End;');
  L('      P4KY_HOME : Cur := 1;');
  L('      P4KY_END : Cur := P4ListN;');
  L('      27, P4KY_F3 : Break;');
  L('      13, 316 :');
  L('        If P4HasLineSel Then');
  L('        Begin');
  L('          Sys.ListLine := P4ListLine(Cur);');
  L('          Sys.LineNumber := Cur;');
  L('          P4UiColor(7, 0); ClrScr;');
  L('          P4AtLineStart := True;');
  L('          P4EvLineSel;');
  L('          WriteLn;');
  L('          Write(''Appuyez sur une touche...'');');
  L('          K := P4UiKey;');
  L('        End;');
  L('      P4KY_F5 :');
  L('        If P4HasCommand Then');
  L('        Begin');
  L('          P4UiMsg(''Commande : '', False);');
  L('          GotoXY(12, 24);');
  L('          Cmd := '''';');
  L('          P4UiEdit(24, 12, 30, Cmd, False);');
  L('          Sys.UCommand := P4Up(P4Trim(Cmd));');
  L('          Sys.ListLine := P4ListLine(Cur);');
  L('          Sys.LineNumber := Cur;');
  L('          P4UiColor(7, 0); ClrScr;');
  L('          P4EvCommand;');
  L('          If Sys.UCommand = ''EXIT'' Then Break;');
  L('          WriteLn;');
  L('          Write(''Appuyez sur une touche...'');');
  L('          K := P4UiKey;');
  L('        End;');
  L('    End;');
  L('    If Cur < Top Then Top := Cur;');
  L('    If Cur >= Top + H Then Top := Cur - H + 1;');
  L('  End;');
  L('  P4UiColor(7, 0); ClrScr;');
  L('End;');
  L('Var');
  L('  P4RptOldW, P4RptOldL : LongInt;');
  L('  P4RptOldH : P4TProc;');
  L('  P4RptOldHas : Boolean;');
  L('Procedure P4AppendLines(Var D, S : P4TTable);');
  L('Var I, N : LongInt;');
  L('Begin');
  L('  N := S.Count;');
  L('  For I := 1 To N Do P4Append(D, P4Row(S, I));');
  L('End;');
  L('Procedure P4AppendInit(Var T : P4TTable);');
  L('Begin');
  L('  If P4TmpRowSize < T.RecSize Then');
  L('  Begin');
  L('    If P4TmpRow <> Nil Then FreeMem(P4TmpRow, P4TmpRowSize);');
  L('    GetMem(P4TmpRow, T.RecSize); P4TmpRowSize := T.RecSize;');
  L('  End;');
  L('  FillChar(P4TmpRow^, T.RecSize, 0);');
  L('  If T.TypeId > 0 Then P4ApplyDefaults(T.TypeId, P4TmpRow);');
  L('  P4TabInsertAt(T, P4TmpRow, T.Count + 1);');
  L('  Sys.TabIndex := T.Count;');
  L('End;');
  L('Procedure P4MoveCorrTab(Var S, D : P4TTable);');
  L('Var I : LongInt;');
  L('Begin');
  L('  P4TabClear(D);');
  L('  If (S.TypeId < 1) Or (D.TypeId < 1) Then Exit;');
  L('  For I := 1 To S.Count Do');
  L('  Begin');
  L('    P4AppendInit(D);');
  L('    P4MoveCorr(S.TypeId, P4Row(S, I), D.TypeId, P4Row(D, D.Count));');
  L('  End;');
  L('End;');
  L('Procedure P4ClearRec(T : LongInt; P : Pointer; Size : LongInt);');
  L('Begin');
  L('  FillChar(P^, Size, 0);');
  L('  If T > 0 Then P4ApplyDefaults(T, P);');
  L('End;');
  L('Procedure P4DelCur(Var T : P4TTable; Var I : LongInt);');
  L('Begin');
  L('  If (I >= 1) And (I <= T.Count) Then');
  L('  Begin');
  L('    P4TabDel(T, I);');
  L('    Dec(I);');
  L('    Sys.SubRC := 0;');
  L('  End');
  L('  Else Sys.SubRC := 4;');
  L('End;');
  L('Function P4BoolTxt(B : Boolean) : String;');
  L('Begin');
  L('  If B Then P4BoolTxt := ''TRUE'' Else P4BoolTxt := ''FALSE'';');
  L('End;');
  L('Function P4TxtBool(S : String) : Boolean;');
  L('Begin');
  L('  S := P4Up(P4Trim(S));');
  L('  P4TxtBool := (S = ''TRUE'') Or (S = ''X'') Or (S = ''1'') Or (S = ''O'') Or (S = ''OUI'') Or (S = ''Y'');');
  L('End;');
  L('Function P4FirstCh(S : String) : Char;');
  L('Begin');
  L('  If S = '''' Then P4FirstCh := '' '' Else P4FirstCh := S[1];');
  L('End;');
  L('Function P4NumTxt(X : Double; Dec_ : LongInt) : String;');
  L('Begin');
  L('  P4NumTxt := P4DecStr(X, Dec_);');
  L('End;');
  L('Function P4Year(D : LongInt) : LongInt;');
  L('Var Y, M, Dd : LongInt;');
  L('Begin');
  L('  P4DecodeDate(D, Y, M, Dd); P4Year := Y;');
  L('End;');
  L('Function P4Month(D : LongInt) : LongInt;');
  L('Var Y, M, Dd : LongInt;');
  L('Begin');
  L('  P4DecodeDate(D, Y, M, Dd); P4Month := M;');
  L('End;');
  L('Function P4Day(D : LongInt) : LongInt;');
  L('Var Y, M, Dd : LongInt;');
  L('Begin');
  L('  P4DecodeDate(D, Y, M, Dd); P4Day := Dd;');
  L('End;');
  L('Function P4MakeDate(Y, M, D : LongInt) : LongInt;');
  L('Begin');
  L('  P4MakeDate := P4EncodeDate(Y, M, D);');
  L('End;');
  L('Function P4Now : Double;');
  L('Var H, Mi, Sc, S100 : Word;');
  L('Begin');
  L('  GetTime(H, Mi, Sc, S100);');
  L('  P4Now := Sys.Date + (H * 3600.0 + Mi * 60.0 + Sc) / 86400.0;');
  L('End;');
  L('Function P4CurTime : LongInt;');
  L('Var H, Mi, Sc, S100 : Word;');
  L('Begin');
  L('  GetTime(H, Mi, Sc, S100);');
  L('  P4CurTime := H * 3600 + Mi * 60 + Sc;');
  L('End;');
  L('Function P4Lower(S : String) : String;');
  L('Begin');
  L('  P4Lower := P4Lo(S);');
  L('End;');
  L('Function P4Repeat(C : Char; N : LongInt) : String;');
  L('Var S : String;');
  L('Begin');
  L('  S := '''';');
  L('  If N > 255 Then N := 255;');
  L('  While Length(S) < N Do S := S + C;');
  L('  P4Repeat := S;');
  L('End;');
  L('Procedure P4RptTitle(T : String);');
  L('Var W : LongInt; R, S : String;');
  L('Begin');
  L('  W := Sys.PageWidth;');
  L('  If (W <= 0) Or (W > 255) Then W := 79;');
  L('  R := P4DateStr(Sys.Date) + ''  Page '' + P4IntStr(Sys.PageNumber);');
  L('  S := T;');
  L('  While Length(S) + Length(R) < W Do S := S + '' '';');
  L('  P4BL; WriteLn(P4Out, S, R); P4AL;');
  L('  P4ULine;');
  L('End;');
  L('Procedure P4RptBegin(W, L : LongInt; H : P4TProc);');
  L('Begin');
  L('  P4RptOldW := Sys.PageWidth; P4RptOldL := Sys.PageLength;');
  L('  P4RptOldH := P4EvPageHeader; P4RptOldHas := P4HasPageHeader;');
  L('  If W > 0 Then Sys.PageWidth := W;');
  L('  If L >= 0 Then Sys.PageLength := L;');
  L('  If P4LineOnPage > 0 Then P4NewPage;');
  L('  Sys.PageNumber := 0;');
  L('  P4EvPageHeader := H; P4HasPageHeader := True;');
  L('End;');
  L('Procedure P4RptEnd;');
  L('Begin');
  L('  Sys.PageWidth := P4RptOldW; Sys.PageLength := P4RptOldL;');
  L('  P4EvPageHeader := P4RptOldH; P4HasPageHeader := P4RptOldHas;');
  L('End;');
  L('Function P4Avg(S : Double; N : LongInt) : Double;');
  L('Begin');
  L('  If N = 0 Then P4Avg := 0 Else P4Avg := S / N;');
  L('End;');
  L('Function P4ListFile : String;');
  L('Begin');
  L('  P4ListFile := P4TempDir + ''\P4LIST'' + P4IntStr(P4CurTime Mod 1000) + ''.TMP'';');
  L('End;');
  L('Var');
  L('  P4OkDummy : Boolean;');
  L('  P4AbsAnchor : LongInt;');
  L('Procedure P4Ign(B : Boolean);');
  L('Begin');
  L('End;');
  L('Procedure P4IgnL(L : LongInt);');
  L('Begin');
  L('End;');
End;

Procedure Rt37;
Begin
  L('Function P4AbsBase : Pointer;');
  L('Begin');
  L('  P4AbsBase := @P4AbsAnchor;');
  L('End;');
  L('Function P4Ofs(P : Pointer) : LongInt;');
  L('Begin');
  L('  {$IFDEF FPC}');
  L('  P4Ofs := LongInt(PtrInt(P) - PtrInt(@P4AbsAnchor));');
  L('  {$ELSE}');
  L('  P4Ofs := LongInt(P) - LongInt(@P4AbsAnchor);');
  L('  {$ENDIF}');
  L('End;');
  L('Procedure P4ValidateVar(Name : String);');
  L('Var T, F : LongInt; M : String;');
  L('Begin');
  L('  T := P4FindType(''P4VARS'');');
  L('  If T = 0 Then Exit;');
  L('  F := P4FindField(T, Name);');
  L('  If F = 0 Then Exit;');
  L('  If Not P4CheckValue(T, F, P4FieldStr(P4AbsBase, F), M) Then P4Message(''E'', M);');
  L('End;');
  L('Procedure P4DelFile(Name : String);');
  L('Var F : File;');
  L('Begin');
  L('  Assign(F, Name);');
  L('  {$I-} Erase(F); {$I+}');
  L('  If IOResult <> 0 Then ;');
  L('End;');
End;

Procedure WriteRuntime;
Begin
  Rt1; Rt2; Rt3; Rt4; Rt5; Rt6; Rt7; Rt8; Rt9; Rt10; Rt11; Rt12; Rt13; Rt14; Rt15; Rt16; Rt17; Rt18; Rt19; Rt20; Rt21; Rt22; Rt23; Rt24; Rt25; Rt26; Rt27; Rt28; Rt29; Rt30; Rt31; Rt32; Rt33; Rt34; Rt35; Rt36; Rt37;
End;

{ ======================= SCREEN, FORM, VALIDATE, declarations, programme ======================= }

{ references T, F du registre (regles d'un champ) pour le designateur [A, B) }
Function FieldRef(A, B : LongInt) : String;
Var Sy, I, T, K : LongInt; Tid : String;
Begin
  FieldRef := '0, 0';
  If (B = A + 1) And (TK(A) = tkId) Then
  Begin
    Sy := FindSym(TU(A));
    If (Sy = 0) Or (Syms^[Sy].Level <> 0) Then Exit;
    If Syms^[Sy].K = skParam Then
    Begin
      If TICat(Syms^[Sy].TI) <> ctSel Then
        FieldRef := 'P4FindType(''P4PARAMS''), P4FindField(P4FindType(''P4PARAMS''), ' + Quote(Up(TT(A))) + ')';
      Exit;
    End;
    For I := 1 To NVL Do
      If VLSym[I] = Sy Then
      Begin
        FieldRef := 'P4FindType(''P4VARS''), P4FindField(P4FindType(''P4VARS''), ' + Quote(Up(TT(A))) + ')';
        Exit;
      End;
    Exit;
  End;
  If (B >= A + 3) And IsSC(B - 2, '.') And (TK(B - 1) = tkId) Then
  Begin
    T := DesigTI(A, B - 2);
    If TICat(T) <> ctRec Then Exit;
    Tid := TidOf(T);
    If Tid = '0' Then Exit;
    K := FieldIndex(T, TU(B - 1));
    If K = 0 Then Exit;
    FieldRef := Tid + ', P4Types[' + Tid + '].First + ' + IStr(K - 1);
  End;
End;

{ libelle d'un champ designe (LABEL du champ, sinon son nom) }
Function FieldLabel(A, B : LongInt) : String;
Var T, F : LongInt;
Begin
  FieldLabel := TT(B - 1);
  If (B >= A + 3) And IsSC(B - 2, '.') Then
  Begin
    T := DesigTI(A, B - 2);
    If TICat(T) = ctRec Then
    Begin
      F := FindFld(TIs^[T].Rec, TU(B - 1));
      If (F > 0) And (Flds^[F].Lbl <> '') Then FieldLabel := Flds^[F].Lbl;
    End;
  End;
End;

{ SCREEN Nom ; TITLE e ; TEXT e AT r, c ; FIELD x AT r, c [WIDTH n] [LABEL e] [READONLY] ;
  BUTTON cmd [CAPTION e] AT r, c ; BOX [e] AT r, c SIZE h, w ; END ; }
Procedure ParseScreen;
Var Name, Title, S, R, C, W, Lb, Cmd, RO, H : String; A, B, T, Mark : LongInt; U : String;
Begin
  Inc(P);
  Name := ExpectId;
  Accept(';');
  AddSym(Name, skScreen, 0);
  Title := Quote(Name);
  Emit('Procedure P4Scr_' + Name + ';');
  Inc(Level);
  Mark := NOut + 1;
  Emit('Begin');
  Inc(Indent);
  Emit('P4ScrBegin(P4ScrTitleOf_);');
  While Not AtEnd And Not IsW(P, 'END') Do
  Begin
    If Accept(';') Then Continue;
    U := TU(P);
    If U = 'TITLE' Then Begin Inc(P); Title := ParseExpr(''); End
    Else If U = 'TEXT' Then
    Begin
      Inc(P);
      S := ParseExpr('|AT|');
      ExpectW('AT');
      R := ParseExpr(''); Expect(','); C := ParseExpr('');
      Emit('P4ScrText(' + R + ', ' + C + ', ' + S + ');');
    End
    Else If U = 'FIELD' Then
    Begin
      Inc(P);
      A := P; P := DesigEnd(P); B := P;
      If B = A Then Begin Err('FIELD : variable attendue'); SkipToSemi; Continue; End;
      T := DesigTI(A, B);
      If (T = 0) Or (TICat(T) <> ctScalar) Then ErrAt(A, 'FIELD : variable simple attendue : ' + TT(A));
      R := '1'; C := '2'; W := '0'; Lb := Quote(FieldLabel(A, B)); RO := 'False';
      While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
      Begin
        If AcceptW('AT') Then Begin R := ParseExpr('|WIDTH|LABEL|READONLY|'); Expect(','); C := ParseExpr('|WIDTH|LABEL|READONLY|'); End
        Else If AcceptW('WIDTH') Then W := ParseExpr('|AT|LABEL|READONLY|')
        Else If AcceptW('LABEL') Or AcceptW('CAPTION') Then Lb := ParseExpr('|AT|WIDTH|READONLY|')
        Else If AcceptW('READONLY') Then RO := 'True'
        Else Begin Err('FIELD : "' + TT(P) + '" inattendu'); Inc(P); End;
      End;
      Emit('P4ScrField(' + R + ', ' + C + ', ' + W + ', ' + Lb + ', @' + TrExpr(A, B) + ', ' + IStr(TIBk(T)) + ', ' +
           SizeText(T) + ', ' + IStr(TIs^[T].Dec) + ', ' + FieldRef(A, B) + ', ' + RO + ');');
    End
    Else If U = 'BUTTON' Then
    Begin
      Inc(P);
      If TK(P) = tkStr Then Cmd := StrVal(TT(P)) Else Cmd := TT(P);
      Inc(P);
      S := Quote(Cmd); R := '20'; C := '2';
      While Not AtEnd And Not IsSC(P, ';') And Not IsW(P, 'END') Do
      Begin
        If AcceptW('AT') Then Begin R := ParseExpr('|CAPTION|'); Expect(','); C := ParseExpr('|CAPTION|'); End
        Else If AcceptW('CAPTION') Or AcceptW('LABEL') Then S := ParseExpr('|AT|')
        Else Begin Err('BUTTON : "' + TT(P) + '" inattendu'); Inc(P); End;
      End;
      Emit('P4ScrButton(' + R + ', ' + C + ', ' + S + ', ' + Quote(Up(Cmd)) + ');');
    End
    Else If U = 'BOX' Then
    Begin
      Inc(P);
      S := '''''';
      If Not IsW(P, 'AT') Then S := ParseExpr('|AT|');
      ExpectW('AT');
      R := ParseExpr(''); Expect(','); C := ParseExpr('|SIZE|');
      H := '3'; W := '40';
      If AcceptW('SIZE') Then Begin H := ParseExpr(''); Expect(','); W := ParseExpr(''); End;
      Emit('P4ScrBox(' + R + ', ' + C + ', ' + H + ', ' + W + ', ' + S + ');');
    End
    Else Begin Err('SCREEN : "' + TT(P) + '" inattendu'); SkipToSemi; End;
  End;
  ExpectW('END');
  Accept(';');
  Emit('P4ScrRun;');
  Dec(Indent);
  Emit('End;');
  { titre : expression evaluee a l'appel }
  FreeStr(OutL^[Mark + 1]);
  OutL^[Mark + 1] := NewStr(Spaces(Indent * 2 + 2) + 'P4ScrBegin(' + Title + ');');
  FlushTemps(Level, Mark, Indent);
  Dec(Level);
End;

{ FORM Nom ; TITLE e ; FIELD n : type clauses ; BUTTON cmd [CAPTION e] ; END ;
  -> enregistrement P4FT_Nom (regles du registre), variable Nom, ecran P4Scr_Nom }
Procedure ParseForm;
Const MaxFF = 48;
Var Name, Title, RecN, S, Lb : String; R, T, I, F, NF, NB, Col, Sy, CA, CB, Row, Mark : LongInt;
    FN : Array[1..MaxFF] Of String[40];
    FT, FA, FB : Array[1..MaxFF] Of LongInt;
    BC : Array[1..16] Of String[40];
    BL : Array[1..16] Of String[200];
    U : String;
Begin
  Inc(P);
  Name := ExpectId;
  Accept(';');
  RecN := 'P4FT_' + Name;
  Title := Quote(Name);
  NF := 0; NB := 0;
  While Not AtEnd And Not IsW(P, 'END') Do
  Begin
    If Accept(';') Then Continue;
    U := TU(P);
    If U = 'TITLE' Then Begin Inc(P); Title := ParseExpr(''); End
    Else If (U = 'WIDTH') Or (U = 'HEIGHT') Then Begin Inc(P); ParseExpr(''); End
    Else If U = 'FIELD' Then
    Begin
      Inc(P);
      If NF >= MaxFF Then Begin Err('FORM : 48 champs au plus'); SkipToSemi; Continue; End;
      Inc(NF);
      FN[NF] := ExpectId;
      Expect(':');
      FT[NF] := ParseType;
      If TICat(FT[NF]) <> ctScalar Then Err('FORM : type simple attendu pour ' + FN[NF]);
      ParseClauses(CA, CB);
      FA[NF] := CA; FB[NF] := CB;
    End
    Else If U = 'BUTTON' Then
    Begin
      Inc(P);
      If NB < 16 Then Inc(NB);
      If TK(P) = tkStr Then BC[NB] := StrVal(TT(P)) Else BC[NB] := TT(P);
      Inc(P);
      BL[NB] := Quote(BC[NB]);
      If AcceptW('CAPTION') Or AcceptW('LABEL') Then BL[NB] := ParseExpr('');
    End
    Else Begin Err('FORM : "' + TT(P) + '" inattendu'); SkipToSemi; End;
  End;
  ExpectW('END');
  Accept(';');
  If NB = 0 Then Begin NB := 2; BC[1] := 'OK'; BL[1] := '''OK'''; BC[2] := 'CANCEL'; BL[2] := '''Annuler'''; End;
  { enregistrement }
  R := NewRec(RecN);
  T := NewTI(bkRec, ctRec, RecN);
  TIs^[T].Rec := R; TIs^[T].Nm := RecN;
  FlushPend('');
  Emit('Type');
  Inc(Indent);
  Emit(RecN + ' = Record');
  For I := 1 To NF Do Emit('  ' + FN[I] + ' : ' + TIPas(FT[I]) + ';');
  Emit('End;');
  Emit('P4P_' + RecN + ' = ^' + RecN + ';');
  Dec(Indent);
  TIs^[T].PtrN := 'P4P_' + RecN;
  Recs[R].First := NFld + 1;
  Recs[R].Count := NF;
  For I := 1 To NF Do
  Begin
    If NFld >= MaxFld Then Begin WriteLn('PASCAL4 : trop de champs'); Halt(1); End;
    Inc(NFld); F := NFld;
    Flds^[F].Name := FN[I]; Flds^[F].TI := FT[I];
    Lb := ClauseText(FA[I], FB[I], 'LABEL');
    If Lb = '' Then Lb := ClauseText(FA[I], FB[I], 'DESCRIPTION');
    If Lb = '' Then Lb := ClauseText(FA[I], FB[I], 'CAPTION');
    Flds^[F].DomA := 0; Flds^[F].DomB := 0;
    Sy := TIs^[FT[I]].Dom;
    If Sy > 0 Then
    Begin
      Flds^[F].DomA := Syms^[Sy].Extra; Flds^[F].DomB := Syms^[Sy].Extra2;
      If Lb = '' Then Lb := ClauseText(Syms^[Sy].Extra, Syms^[Sy].Extra2, 'DESCRIPTION');
      If Lb = '' Then Lb := ClauseText(Syms^[Sy].Extra, Syms^[Sy].Extra2, 'LABEL');
    End;
    Flds^[F].Lbl := Lb;
    Flds^[F].Key := False;
    Flds^[F].ClA := FA[I]; Flds^[F].ClB := FB[I];
    Flds^[F].Addr := '';
  End;
  If Level = 0 Then
  Begin
    Inc(NTypeId);
    Recs[R].Id := NTypeId;
    Emit('Const');
    Emit('  P4TY_' + RecN + ' = ' + IStr(NTypeId) + ';');
  End;
  Emit('Var');
  Emit('  ' + Name + ' : ' + RecN + ';');
  AddSym(Name, skScreen, T);
  { ecran : disposition automatique }
  Emit('Procedure P4Scr_' + Name + ';');
  Inc(Level);
  Mark := NOut + 1;
  Emit('Begin');
  Inc(Indent);
  Emit('P4ScrBegin(' + Title + ');');
  Row := 1;
  For I := 1 To NF Do
  Begin
    F := Recs[R].First + I - 1;
    Lb := Flds^[F].Lbl;
    If Lb = '' Then Lb := FN[I];
    If HasClause(FA[I], FB[I], 'REQUIRED') Or HasClause(FA[I], FB[I], 'OBLIGATORY') Or
       (Flds^[F].DomB > Flds^[F].DomA) And (HasClause(Flds^[F].DomA, Flds^[F].DomB, 'REQUIRED') Or
       HasClause(Flds^[F].DomA, Flds^[F].DomB, 'OBLIGATORY')) Then Lb := Lb + ' *';
    If HasClause(FA[I], FB[I], 'READONLY') Then S := 'True' Else S := 'False';
    If Recs[R].Id > 0 Then
      Emit('P4ScrField(' + IStr(Row) + ', 2, 0, ' + Quote(Lb) + ', @' + Name + '.' + FN[I] + ', ' + IStr(TIBk(FT[I])) + ', ' +
           SizeText(FT[I]) + ', ' + IStr(TIs^[FT[I]].Dec) + ', P4TY_' + RecN + ', P4Types[P4TY_' + RecN + '].First + ' +
           IStr(I - 1) + ', ' + S + ');')
    Else
      Emit('P4ScrField(' + IStr(Row) + ', 2, 0, ' + Quote(Lb) + ', @' + Name + '.' + FN[I] + ', ' + IStr(TIBk(FT[I])) + ', ' +
           SizeText(FT[I]) + ', ' + IStr(TIs^[FT[I]].Dec) + ', 0, 0, ' + S + ');');
    Inc(Row);
    If Row > 18 Then Row := 18;
  End;
  Col := 2;
  For I := 1 To NB Do
  Begin
    Emit('P4ScrButton(' + IStr(Row + 1) + ', ' + IStr(Col) + ', ' + BL[I] + ', ' + Quote(Up(BC[I])) + ');');
    Col := Col + Length(BL[I]) + 4;
  End;
  Emit('P4ScrRun;');
  Dec(Indent);
  Emit('End;');
  FlushTemps(Level, Mark, Indent);
  Dec(Level);
End;

{ VALIDATE X.Champ | Variable ; [declarations] BEGIN ... END ;
  fonction de controle (regle VALIDATE) : MESSAGE E refuse la valeur }
Procedure ParseValidateBlock;
Var A, B, T, BT, Sy, K, I : LongInt; Fn, Inst, Tid, Reg, V : String; Found : Boolean;
Begin
  Inc(P);
  A := P; P := DesigEnd(P); B := P;
  Accept(';');
  Inc(NValid);
  Fn := 'P4VF_' + IStr(NValid);
  Inst := ''; Reg := ''; BT := 0; V := '';
  If (B >= A + 3) And IsSC(B - 2, '.') And (TK(B - 1) = tkId) And (TK(A) = tkId) Then
  Begin
    Sy := FindSym(TU(A));
    If (B = A + 3) And (Sy > 0) And (Syms^[Sy].K = skType) And (TICat(Syms^[Sy].TI) = ctRec) Then
    Begin
      BT := Syms^[Sy].TI;
      Inst := 'P4VR_' + IStr(NValid);
      Emit('Var');
      Emit('  ' + Inst + ' : ' + TIPas(BT) + ';');
    End
    Else
    Begin
      BT := DesigTI(A, B - 2);
      Inst := TrExpr(A, B - 2);
    End;
    If TICat(BT) <> ctRec Then Begin ErrAt(A, 'VALIDATE : enregistrement attendu'); BT := 0; End;
    K := 0;
    If BT > 0 Then K := FieldIndex(BT, TU(B - 1));
    If (BT > 0) And (K = 0) Then ErrAt(B - 1, 'VALIDATE : champ inconnu : ' + TT(B - 1));
    Tid := TidOf(BT);
    If (BT > 0) And (Tid = '0') Then ErrAt(A, 'VALIDATE : type enregistrement global attendu');
    Reg := 'P4RegCheck(' + Tid + ', P4Types[' + Tid + '].First + ' + IStr(K - 1) + ', ' + Fn + ');';
  End
  Else If (B = A + 1) And (TK(A) = tkId) Then
  Begin
    Sy := FindSym(TU(A));
    If (Sy = 0) Or (Syms^[Sy].Level <> 0) Or Not (Syms^[Sy].K In [skVar, skParam]) Or
       (TICat(Syms^[Sy].TI) <> ctScalar) Then
      ErrAt(A, 'VALIDATE : variable globale simple ou champ d''enregistrement attendu : ' + TT(A))
    Else If Syms^[Sy].K = skParam Then
      Reg := 'P4RegCheck(P4FindType(''P4PARAMS''), P4FindField(P4FindType(''P4PARAMS''), ' + Quote(Up(TT(A))) + '), ' + Fn + ');'
    Else
    Begin
      Found := False;
      For I := 1 To NVL Do If VLSym[I] = Sy Then Found := True;
      If Not Found And (NVL < MaxVL) Then
      Begin
        Inc(NVL); VLSym[NVL] := Sy; VLA[NVL] := 0; VLB[NVL] := 0;
      End;
      Reg := 'P4RegCheck(P4FindType(''P4VARS''), P4FindField(P4FindType(''P4VARS''), ' + Quote(Up(TT(A))) + '), ' + Fn + ');';
    End;
    If Sy > 0 Then V := TT(A) + ' := ' + FromTxt('V', Syms^[Sy].TI) + ';';
  End
  Else ErrAt(A, 'VALIDATE : champ attendu');
  AddSym(Fn, skFunc, tiBool);
  Emit('Function ' + Fn + '(V : String) : Boolean;');
  Emit('Var P4VOld : Boolean;');
  Inc(Level);
  NBodyPre := 0; NBodyPost := 0;
  NBodyPre := 4;
  BodyPre[1] := Fn + ' := True;';
  BodyPre[2] := 'P4VOld := P4CatchErr; P4CatchErr := True;';
  BodyPre[3] := 'Try';
  If Inst <> '' Then
    BodyPre[4] := '  P4Ign(P4SetFieldStr(@' + Inst + ', P4Types[' + Tid + '].First + ' + IStr(K - 1) + ', V));'
  Else If V <> '' Then BodyPre[4] := '  ' + V
  Else BodyPre[4] := '  ;';
  If Inst <> '' Then Begin Inc(NBodyPre); BodyPre[NBodyPre] := '  With ' + Inst + ' Do Begin'; End
  Else Begin Inc(NBodyPre); BodyPre[NBodyPre] := '  Begin'; End;
  NBodyPost := 5;
  BodyPost[1] := '  End;';
  BodyPost[2] := 'Except';
  BodyPost[3] := '  ' + Fn + ' := False;';
  BodyPost[4] := 'End;';
  BodyPost[5] := 'P4CatchErr := P4VOld;';
  If (Inst <> '') And (BT > 0) Then PushWith(BT);
  RoutineBody;
  If (Inst <> '') And (BT > 0) Then Dec(NWith);
  Accept(';');
  PopLevel(Level); Dec(Level);
  If Reg <> '' Then AddReg(Reg);
End;

{ DATABASE pilote info [AS nom] ; (connexion au demarrage du programme) }
Procedure ParseDatabase;
Var N0 : LongInt;
Begin
  N0 := NOut;
  StConnect;
  Accept(';');
  If NOut > N0 Then
  Begin
    If NDb < 16 Then Begin Inc(NDb); DbL[NDb] := Copy(OutL^[NOut]^, 1 + Indent * 2, 200) + ';'; End
    Else Err('DATABASE : 16 connexions au plus');
    FreeStr(OutL^[NOut]);
    Dec(NOut);
  End;
End;

{ LABEL a, b ; }
Procedure ParseLabelSection;
Var S : String; Sy : LongInt;
Begin
  Inc(P);
  S := '';
  Repeat
    If S <> '' Then S := S + ', ';
    If TK(P) = tkNum Then Begin S := S + TT(P); Inc(P); End
    Else
    Begin
      Sy := AddSym(TT(P), skConst, -1);
      S := S + ExpectId;
      If Sy = 0 Then ;
    End;
  Until Not Accept(',');
  Accept(';');
  Emit('Label ' + S + ';');
End;

Procedure ParseDecls;
Var U : String;
Begin
  While Not AtEnd Do
  Begin
    If TK(P) = tkDir Then Begin Emit(TT(P)); Inc(P); Continue; End;
    If Accept(';') Then Continue;
    U := TU(P);
    If U = 'LABEL' Then ParseLabelSection
    Else If U = 'CONST' Then ParseConstSection
    Else If U = 'TYPE' Then ParseTypeSection
    Else If U = 'VAR' Then ParseVarSection(0)
    Else If (U = 'PARAMETERS') Or (U = 'PARAMETER') Then
    Begin
      If Level > 0 Then Err('PARAMETERS : d'#130'claration globale seulement');
      ParseVarSection(1);
    End
    Else If (U = 'SELECTOPTIONS') Then
    Begin
      If Level > 0 Then Err('SELECT-OPTIONS : d'#130'claration globale seulement');
      ParseVarSection(2);
    End
    Else If U = 'FIELDSYMBOLS' Then ParseFieldSymbols
    Else If (U = 'FUNCTION') And IsW(P + 1, 'MODULE') Then
    Begin
      If Level > 0 Then Err('FUNCTION MODULE : d'#130'claration globale seulement');
      ParseFuncModule;
    End
    Else If (U = 'PROCEDURE') Or (U = 'FUNCTION') Then ParseRoutine
    Else If U = 'DOMAIN' Then ParseDomain
    Else If (U = 'TABLE') And (TK(P + 1) = tkId) Then
    Begin
      If Level > 0 Then Err('TABLE : d'#130'claration globale seulement');
      ParsePersistTable;
    End
    Else If U = 'DATABASE' Then
    Begin
      If Level > 0 Then Err('DATABASE : d'#130'claration globale seulement');
      ParseDatabase;
    End
    Else If U = 'REPORT' Then ParseReport
    Else If U = 'SCREEN' Then ParseScreen
    Else If U = 'FORM' Then
    Begin
      If Level > 0 Then Err('FORM : d'#130'claration globale seulement');
      ParseForm;
    End
    Else If U = 'ON' Then
    Begin
      If Level > 0 Then Err('ON : '#130'v'#130'nement global seulement');
      ParseEvent;
    End
    Else If U = 'VALIDATE' Then
    Begin
      If Level > 0 Then Err('VALIDATE : bloc global seulement');
      ParseValidateBlock;
    End
    Else If U = 'TITLE' Then
    Begin
      Inc(P);
      ProgTitleE := ParseExpr('');
      Accept(';');
    End
    Else If U = 'USES' Then
    Begin
      Inc(P);
      While Not AtEnd And Not IsSC(P, ';') Do
      Begin
        If (TK(P) = tkId) And (TU(P) <> 'DOS') And (TU(P) <> 'CRT') And Not OptQuiet Then
          WarnAt(P, 'unit'#130' ignor'#130'e (tout le programme est dans un seul fichier) : ' + TT(P));
        Inc(P);
      End;
      Accept(';');
    End
    Else Break;
  End;
End;

{ ======================= P4RegAll et programme principal ======================= }
Function BoolS(B : Boolean) : String;
Begin
  If B Then BoolS := 'True' Else BoolS := 'False';
End;

Procedure RegFieldLine(Nm, Ofs, Sz : String; T : LongInt; Lb : String; Key : Boolean; CA, CB, DA, DB2 : LongInt);
Var K : LongInt;
Begin
  K := TIBk(T);
  If K = 0 Then K := bkOther;
  Emit('P4RegField(P4RT, ' + Quote(Nm) + ', ' + Ofs + ', ' + Sz + ', ' + IStr(K) + ', ' + IStr(TIs^[T].Dec) + ', ' +
       Quote(TIs^[T].Unit_) + ', ' + Quote(Lb) + ', ' + BoolS(Key) + ');');
  Emit('P4RF := P4NFields;');
  If TIs^[T].Prec > 0 Then Emit('P4SetPrec(' + IStr(TIs^[T].Prec) + ');');
  If DB2 > DA Then RegClauses('P4RT', DA, DB2);
  If CB > CA Then RegClauses('P4RT', CA, CB);
End;

Procedure GenRegAll;
Var R, F, I, Sy, T, E, DA, DB2 : LongInt; V, Lb, Df, Ti : String;
Begin
  Emit('Var');
  Emit('  P4MOk : Boolean;');
  Emit('  P4MList : String;');
  Emit('Procedure P4RegAll;');
  Emit('Var');
  Emit('  P4RT, P4RF : LongInt;');
  For R := 1 To NRec Do
    If Recs[R].Id > 0 Then Emit('  P4RV_' + IStr(R) + ' : ' + Recs[R].Name + ';');
  Emit('Begin');
  Inc(Indent);
  Emit('P4RT := 0; P4RF := 0;');
  { types enregistrement (ordre des identifiants P4TY_) }
  For R := 1 To NRec Do
    If Recs[R].Id > 0 Then
    Begin
      V := 'P4RV_' + IStr(R);
      Emit('P4RT := P4RegType(' + Quote(Recs[R].Sql) + ', SizeOf(' + Recs[R].Name + '), ' + BoolS(Recs[R].Persist) + ');');
      For F := Recs[R].First To Recs[R].First + Recs[R].Count - 1 Do
        RegFieldLine(Flds^[F].Name, 'P4Ofs(@' + V + '.' + Flds^[F].Name + ') - P4Ofs(@' + V + ')',
                     'SizeOf(' + V + '.' + Flds^[F].Name + ')', Flds^[F].TI, Flds^[F].Lbl, Flds^[F].Key,
                     Flds^[F].ClA, Flds^[F].ClB, Flds^[F].DomA, Flds^[F].DomB);
    End;
  { variables globales avec regles }
  If NVL > 0 Then
  Begin
    Emit('P4RT := P4RegType(''P4VARS'', 0, False);');
    For I := 1 To NVL Do
    Begin
      Sy := VLSym[I];
      T := Syms^[Sy].TI;
      DA := 0; DB2 := 0;
      If TIs^[T].Dom > 0 Then Begin DA := Syms^[TIs^[T].Dom].Extra; DB2 := Syms^[TIs^[T].Dom].Extra2; End;
      Lb := ClauseText(VLA[I], VLB[I], 'LABEL');
      If Lb = '' Then Lb := ClauseText(VLA[I], VLB[I], 'DESCRIPTION');
      If (Lb = '') And (DB2 > DA) Then Lb := ClauseText(DA, DB2, 'DESCRIPTION');
      RegFieldLine(Syms^[Sy].Orig, 'P4Ofs(@' + Syms^[Sy].Orig + ')', 'SizeOf(' + Syms^[Sy].Orig + ')', T, Lb, False,
                   VLA[I], VLB[I], DA, DB2);
    End;
  End;
  { parametres (ecran de selection) }
  If NPL > 0 Then
  Begin
    Emit('P4RT := P4RegType(''P4PARAMS'', 0, False);');
    For I := 1 To NPL Do
    Begin
      Sy := PLSym[I];
      If PLSel[I] Then Continue;
      T := Syms^[Sy].TI;
      DA := 0; DB2 := 0;
      If TIs^[T].Dom > 0 Then Begin DA := Syms^[TIs^[T].Dom].Extra; DB2 := Syms^[TIs^[T].Dom].Extra2; End;
      Lb := ClauseText(PLA[I], PLB[I], 'LABEL');
      If Lb = '' Then Lb := ClauseText(PLA[I], PLB[I], 'DESCRIPTION');
      If (Lb = '') And (DB2 > DA) Then Lb := ClauseText(DA, DB2, 'DESCRIPTION');
      RegFieldLine(Syms^[Sy].Orig, 'P4Ofs(@' + Syms^[Sy].Orig + ')', 'SizeOf(' + Syms^[Sy].Orig + ')', T, Lb, False,
                   PLA[I], PLB[I], DA, DB2);
    End;
    For I := 1 To NPL Do
    Begin
      Sy := PLSym[I];
      T := Syms^[Sy].TI;
      Lb := ClauseText(PLA[I], PLB[I], 'LABEL');
      If Lb = '' Then Lb := ClauseText(PLA[I], PLB[I], 'DESCRIPTION');
      If Lb = '' Then Lb := Syms^[Sy].Orig;
      Df := ClauseText(PLA[I], PLB[I], 'DEFAULT');
      If PLSel[I] Then
      Begin
        E := TIs^[T].Elem;
        Emit('P4RegSel(' + Quote(Syms^[Sy].Orig) + ', ' + Quote(Lb) + ', ' + IStr(TIBk(E)) + ', ' + SizeText(E) + ', ' +
             IStr(TIs^[E].Dec) + ', ' + Syms^[Sy].Orig + ', ' + Quote(Df) + ');');
      End
      Else
      Begin
        If HasClause(PLA[I], PLB[I], 'REQUIRED') Or HasClause(PLA[I], PLB[I], 'OBLIGATORY') Then Ti := 'True'
        Else Ti := 'False';
        Emit('P4RegPar(' + Quote(Syms^[Sy].Orig) + ', ' + Quote(Lb) + ', ' + IStr(TIBk(T)) + ', SizeOf(' +
             Syms^[Sy].Orig + '), ' + IStr(TIs^[T].Dec) + ', @' + Syms^[Sy].Orig + ', ' + Ti + ', ' + Quote(Df) + ');');
      End;
    End;
  End;
  { modules fonction, controles VALIDATE }
  For I := 1 To NRegL Do Emit(RegL[I]^);
  { evenements de la liste }
  If EvPageHeader Then Emit('P4EvPageHeader := P4On_PageHeader; P4HasPageHeader := True;');
  If EvPageFooter Then Emit('P4EvPageFooter := P4On_PageFooter; P4HasPageFooter := True;');
  If EvLineSel Then Emit('P4EvLineSel := P4On_LineSelect; P4HasLineSel := True;');
  If EvCommand Then Emit('P4EvCommand := P4On_Command; P4HasCommand := True;');
  If EvBeforeOut Then Emit('P4EvBeforeOut := P4On_BeforeOutput; P4HasBeforeOut := True;');
  { tables globales, valeurs par defaut }
  For I := 1 To NInit Do Emit(InitL[I]^);
  Dec(Indent);
  Emit('End;');
End;

Procedure GenMain;
Var I : LongInt; Ti : String;
Begin
  If ProgTitleE <> '' Then Ti := ProgTitleE Else Ti := Quote(ProgName);
  Emit('Begin');
  Inc(Indent);
  Emit('P4Start(' + Quote(Up(ProgName)) + ');');
  Emit('P4RegAll;');
  For I := 1 To NDb Do Emit(DbL[I]);
  Emit('If P4RfcPort > 0 Then Begin P4RfcServe(P4RfcPort); P4Stop; Halt(0); End;');
  Emit('If P4ShowDdl Then Begin P4PrintDdl(P4DdlDialect); P4Stop; Halt(0); End;');
  Emit('P4ParDefaults;');
  If EvInit Then Emit('P4On_Initialization;');
  If (NPL > 0) Or EvValidate Or EvAfterInput Then
  Begin
    Emit('Repeat');
    Inc(Indent);
    Emit('P4MOk := True;');
    If NPL > 0 Then
      Emit('If Not P4Batch Then If Not P4SelScreen(' + Ti + ') Then Begin P4Stop; Halt(0); End;');
    Emit('P4CatchErr := True;');
    Emit('Try');
    Inc(Indent);
    If NPL > 0 Then Emit('If Not P4ValidateRec(P4FindType(''P4PARAMS''), P4AbsBase, True) Then P4Message(''E'', Sys.Message);');
    If EvAfterInput Then Emit('P4On_AfterInput;');
    If EvValidate Then Emit('P4On_Validate;');
    Dec(Indent);
    Emit('Except');
    Emit('  P4MOk := False; P4SelErr := Sys.Message;');
    Emit('End;');
    Emit('P4CatchErr := False;');
    Emit('If Not P4MOk And (P4Batch Or (P4NPars = 0)) Then Begin P4ShowMessage(''E'', P4SelErr); P4Stop; Halt(1); End;');
    Dec(Indent);
    Emit('Until P4MOk;');
  End;
  If EvLineSel Or EvCommand Then
    Emit('If Not P4Batch Then Begin P4MList := P4ListFile; P4OutTo(P4MList); P4ListMode := True; End;');
  If EvStart Then Emit('P4On_Start;');
  If HasMain Then Emit('P4UserMain;');
  If EvFinish Then Emit('P4On_Finish;');
  If EvLineSel Or EvCommand Then
    Emit('If P4ListMode Then Begin P4OutRestore; P4ListLoad(P4MList); P4ListView(' + Ti + '); P4ListFree; P4DelFile(P4MList); End;');
  Emit('P4Stop;');
  Dec(Indent);
  Emit('End.');
End;

{ ======================= traduction du programme ======================= }
Procedure TrProgram;
Var Mark : LongInt; Done : Boolean;
Begin
  P := 0;
  Level := 0; Indent := 0;
  If IsW(P, 'PROGRAM') Or (IsW(P, 'REPORT') And (TK(P + 1) = tkId) And IsSC(P + 2, ';') And
     Not InList('|DATA|SOURCE|LOOP|HEADER|DETAIL|FOOTER|PAGEFOOTER|SUBTOTAL|PAGEWIDTH|PAGELENGTH|SORT|NEWPAGE|FOR|', TU(P + 3))) Then
  Begin
    Inc(P);
    ProgName := ExpectId;
    If IsSC(P, '(') Then P := MatchClose(P);
    Expect(';');
  End;
  Done := False;
  While Not AtEnd And Not Done Do
  Begin
    ParseDecls;
    If AtEnd Then Break;
    If IsW(P, 'BEGIN') Then
    Begin
      HasMain := True;
      Emit('Procedure P4UserMain;');
      Inc(Level);
      Inc(P);
      Mark := NOut + 1;
      Emit('Begin');
      Inc(Indent);
      TrStmtList('|END|');
      Dec(Indent);
      ExpectW('END');
      Emit('End;');
      FlushTemps(Level, Mark, Indent);
      PopLevel(Level); Dec(Level);
      If Not Accept('.') Then Err('"." attendu '#133' la fin du programme');
      Done := True;
    End
    Else If IsW(P, 'END') And IsSC(P + 1, '.') Then
    Begin
      P := P + 2; Done := True;
    End
    Else
    Begin
      Err('d'#130'claration ou BEGIN attendu au lieu de "' + TT(P) + '"');
      Inc(P);
      SkipToSemi;
      Accept(';');
    End;
  End;
  If Not AtEnd Then WarnAt(P, 'texte ignor'#130' apr'#138's la fin du programme');
  If NLoop <> 0 Then NLoop := 0;
  FlushPend('');
  GenRegAll;
  GenMain;
End;

{ ======================= pilote ======================= }
Procedure Usage;
Begin
  WriteLn('Pascal/4 ', Version, ' - compilateur Pascal/4 pour OS2-Zero (extensions de gestion d''apr'#138's ABAP/4)');
  WriteLn('Usage : PASCAL4 [options] source[.P4] [sortie.EXE]');
  WriteLn('Options :');
  WriteLn('  /P          traduire seulement (programme Pascal source.PAS, sans compiler)');
  WriteLn('  /K          garder le programme Pascal traduit (source.PAS)');
  WriteLn('  /S          v'#130'rifier la syntaxe seulement (rien n''est '#130'crit)');
  WriteLn('  /C:chemin   compilateur OS2PC '#133' utiliser (d'#130'faut : r'#130'pertoire de PASCAL4, puis C:\OS2PC.EXE)');
  WriteLn('  /LX         ex'#130'cutable LX (OS/2 2.x/Warp d''origine) au lieu de PE');
  WriteLn('  /D:sym      d'#130'finir un symbole de compilation (plusieurs /D permis)');
  WriteLn('  /RT:fichier runtime Pascal/4 externe (au lieu de celui qui est int'#130'gr'#130')');
  WriteLn('  /RTOUT:f    '#130'crire le runtime int'#130'gr'#130' dans le fichier f et quitter');
  WriteLn('  /U          identificateurs inconnus : avertissement au lieu d''erreur');
  WriteLn('  /Q          silencieux (erreurs seulement)');
  WriteLn('  /V          d'#130'tails (etapes, nombre de lignes)');
  WriteLn('  /PRG        progression d''OS2PC dans la m'#130'moire partag'#130'e (EDI Pascal/4 Developer)');
  WriteLn('  /BENCH[:d]  banc d''essai : traduit en boucle les exemples de C:\PASCAL4 (ou du dossier d)');
  WriteLn('  /BENCHC[:d] banc d''essai, puis compilation des programmes traduits par OS2PC');
  WriteLn('  /? ou /H    cette aide');
  WriteLn('Le programme produit accepte : /BATCH /JOB:nom /DDL[:pilote] /RFC:port /USER:nom /LANG:xx');
  WriteLn('/AUTH:fichier /LOCKS:dossier et NOM=valeur pour les PARAMETERS.');
End;

Function BaseName(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
  S := Copy(S, I + 1, 255);
  I := Pos('.', S);
  If I > 0 Then S := Copy(S, 1, I - 1);
  BaseName := S;
End;

Function DirOf(S : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '\') And (S[I] <> '/') And (S[I] <> ':') Do Dec(I);
  DirOf := Copy(S, 1, I);
End;

Function ChangeExt(S, E : String) : String;
Var I : LongInt;
Begin
  I := Length(S);
  While (I > 0) And (S[I] <> '.') And (S[I] <> '\') And (S[I] <> '/') Do Dec(I);
  If (I > 0) And (S[I] = '.') Then S := Copy(S, 1, I - 1);
  ChangeExt := S + E;
End;

Function FileOk(S : String) : Boolean;
Var F : File;
Begin
  Assign(F, S);
  {$I-} Reset(F, 1); {$I+}
  If IOResult = 0 Then Begin Close(F); FileOk := True; End Else FileOk := False;
End;

{ identificateur Pascal valide (nom du programme) }
Function PasIdent(S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 1 To Length(S) Do
    If IsIdCh(S[I]) Then R := R + S[I] Else R := R + '_';
  If (R = '') Or ((R[1] >= '0') And (R[1] <= '9')) Then R := 'P' + R;
  PasIdent := R;
End;

Procedure WriteExternalRt;
Var F : Text; S : String;
Begin
  Assign(F, RtName);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('PASCAL4 : runtime introuvable : ', RtName);
    Halt(2);
  End;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    GenLn(S);
  End;
  Close(F);
End;

Procedure WriteGen;
Var I : LongInt;
Begin
  If Not GenOpen Then
  Begin
    WriteLn('PASCAL4 : impossible de cr'#130'er ', GenName);
    Halt(2);
  End;
  GenLn('{ Programme traduit par Pascal/4 ' + Version + ' depuis ' + SrcName + ' : ne pas modifier }');
  GenLn('Program ' + PasIdent(ProgName) + ';');
  GenLn('{$R-,S-,I-}');
  GenLn('{$MODESWITCH EXCEPTIONS}{$IFDEF FPC}{$MODESWITCH CLASSES}{$ENDIF}');
  GenLn('{$IFDEF FPC}');
  GenLn('Uses Dos, Crt, Sockets;');
  GenLn('{$ELSE}');
  GenLn('Uses Dos, Crt;');
  GenLn('{$ENDIF}');
  If RtName <> '' Then WriteExternalRt Else WriteRuntime;
  GenLn('{ ==== programme ' + ProgName + ' ==== }');
  For I := 1 To NOut Do GenLnP(OutL^[I]);
  GenClose;
End;

{$IFDEF OS2PC}
Var
  ArgBuf : Array[0..1023] Of Char;
  FailBuf : Array[0..63] Of Char;
  ExeZ : Array[0..259] Of Char;

Procedure PutZ(Var A : Array Of Char; Ofs : LongInt; S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do A[Ofs + I - 1] := S[I];
  A[Ofs + Length(S)] := #0;
End;

Function RunCompiler(Prog, Args : String) : LongInt;
Var Res : Array[0..1] Of LongInt; R : LongInt;
Begin
  PutZ(ArgBuf, 0, Prog);
  PutZ(ArgBuf, Length(Prog) + 1, Args);
  ArgBuf[Length(Prog) + Length(Args) + 2] := #0;
  PutZ(ExeZ, 0, Prog);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), LongInt(@ExeZ));
  If R <> 0 Then
  Begin
    WriteLn('PASCAL4 : impossible de lancer ', Prog, ' (erreur ', R, ')');
    RunCompiler := -1;
    Exit;
  End;
  RunCompiler := Res[1];
End;
{$ELSE}
Function RunCompiler(Prog, Args : String) : LongInt;
Begin
  SwapVectors;
  Exec(Prog, Args);
  SwapVectors;
  If DosError <> 0 Then
  Begin
    WriteLn('PASCAL4 : impossible de lancer ', Prog, ' (erreur ', DosError, ')');
    RunCompiler := -1;
    Exit;
  End;
  RunCompiler := DosExitCode;
End;
{$ENDIF}

Procedure InitTypes;
Begin
  NTI := 0;
  tiInt := NewTI(bkInt, ctScalar, 'LongInt');
  tiReal := NewTI(bkReal, ctScalar, 'Double');
  tiStr := NewTI(bkStr, ctScalar, 'String'); TIs^[tiStr].Size := 256;
  tiChar := NewTI(bkChar, ctScalar, 'Char');
  tiBool := NewTI(bkBool, ctScalar, 'Boolean');
  tiDate := NewTI(bkDate, ctScalar, 'LongInt');
  tiTime := NewTI(bkTime, ctScalar, 'LongInt');
  tiDTime := NewTI(bkDTime, ctScalar, 'Double');
  tiOther := NewTI(bkOther, ctOther, 'LongInt');
  tiPtr := NewTI(bkOther, ctPtr, 'Pointer');
End;

{ etat d'une traduction remis a zero (programme principal et /BENCH) }
Procedure ResetState;
Begin
  NOut := 0; NSym := 0; NRec := 0; NFld := 0; NKnown := 0; NErr := 0; NWarn := 0;
  NTmp := 0; TmpCount := 0; NWith := 0; NLoop := 0; NPend := 0; NPtrType := 0; NInit := 0; NAgg := 0;
  AggOn := False; InTx := 0; NTypeId := 0; NVL := 0; NPL := 0; NRegL := 0; NDb := 0; NValid := 0;
  NPendConst := 0; NLocInit := 0; NBodyPre := 0; NBodyPost := 0; HasMain := False;
  EvInit := False; EvValidate := False; EvStart := False; EvFinish := False; EvPageHeader := False;
  EvPageFooter := False; EvLineSel := False; EvCommand := False; EvBeforeOut := False; EvAfterInput := False;
  ProgTitleE := ''; ProgTitle := '';
  Level := 0; Indent := 0; CurLine := 0; P := 0; NSk := 0; NSqlRec := 0; SqlBuf := '';
  IntoKind := 0; IntoA := 0; IntoB := 0; IntoApp := False;
End;

{ ======================= banc d'essai (/BENCH) ======================= }

{$IFDEF OS2PC}
{ demande 363 : le banc est compile sans l'optimiseur : il coute le meme
  temps avec et sans les optimisations qu'il mesure }
{$OPTIMIZATION OFF}
{$ENDIF}

{ PASCAL4 /BENCH[:dossier] traduit en boucle les exemples de C:\PASCAL4
  (ou du dossier donne, sinon du repertoire courant), sans appeler OS2PC,
  en quatre etapes chronometrees :
    1. lecture et lexeur (LoadSource) ;
    2. lecture, analyse et traduction (TrProgram), sans ecriture ;
    3. traduction complete : lecture, traduction et ecriture du programme
       Pascal (runtime compris) ;
    4. ecriture du runtime seul (comme /RTOUT).
  Chaque etape fait BN_ROUNDS tours des six exemples. Les programmes
  traduits sont ecrits dans P4BENCH (repertoire courant, sinon D:\, sinon
  C:\) ; une empreinte (FNV-1a sur 32 bits : nom, longueur et contenu des
  fichiers) est relevee apres une premiere traduction non chronometree,
  puis apres les tours de l'etape 3 : elles doivent etre egales, et ne pas
  changer d'une version de PASCAL4 a l'autre (optimisations a resultat
  identique). PASCAL4 /BENCHC[:dossier] compile en plus chaque programme
  traduit par OS2PC (une fois, temps et empreinte des executables).
  Sortie sur la console et sur COM1. Les fichiers sont effaces a la fin. }

Const
{$IFDEF OS2PC}
  BnSep = '\';
{$ELSE}
  BnSep = '/';
{$ENDIF}
  BN_ROUNDS = 20;
  BN_PROGS = 6;
  BN_NAMES : Array[1..BN_PROGS] Of String[8] = (
    'BONJOUR', 'ARTICLES', 'VENTES', 'BDRESEAU', 'TAXECLI', 'TAXESRV');

Var
  BenchMode, BenchComp : Boolean;
  BenchDir, BnSrc, BnOut : String;
  BnH : LongInt;
  BnBuf : Array[0..32767] Of Byte;

{$IFDEF OS2PC}
Function BnTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
{$ELSE}
Function BnTicks : LongInt;
Var H, M, S, C : Word;
Begin
  GetTime(H, M, S, C);
  BnTicks := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + LongInt(C) * 10;
End;
{$ENDIF}

Procedure SerialOut(S : String);
{$IFDEF OS2PC}
Var I, C : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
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
{$ENDIF}
End;

Procedure BOut(S : String);
Begin
  WriteLn(S);
  SerialOut(S + #13#10);
End;

Function BnHex(V : LongInt) : String;
Var I, D : LongInt; R : String;
Begin
  R := '';
  For I := 7 DownTo 0 Do
  Begin
    D := (V Shr (I * 4)) And 15;
    If D < 10 Then R := R + Chr(48 + D) Else R := R + Chr(55 + D);
  End;
  BnHex := R;
End;

Procedure BnMixB(V : LongInt);
Begin
  BnH := (BnH Xor (V And $FF)) * 16777619;
End;

{ empreinte d'un fichier produit : nom, longueur, contenu }
Procedure BnMixFile(Nm : String);
Var F : File; N, I, Len : LongInt;
Begin
  For I := 1 To Length(Nm) Do BnMixB(Ord(UpCase(Nm[I])));
  BnMixB(0);
  Assign(F, BnOut + Nm);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Begin BnMixB(255); Exit; End;
  Len := FileSize(F);
  BnMixB(Len); BnMixB(Len Shr 8); BnMixB(Len Shr 16);
  Repeat
    BlockRead(F, BnBuf, SizeOf(BnBuf), N);
    For I := 0 To N - 1 Do BnH := (BnH Xor BnBuf[I]) * 16777619;
  Until N <= 0;
  Close(F);
End;

Procedure BnErase(Nm : String);
Var F : File;
Begin
  Assign(F, BnOut + Nm);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ liberation de ce que la traduction a pris dans le tas }
Procedure FreeRun;
Var I : LongInt;
Begin
  { textes des lexemes : dans la reserve, sauf celui de la fin du source }
  FreeStr(Toks^[NTok].S);
  NTok := 0;
  PoolCur := 0; PoolPos := 0;
  For I := 1 To NOut Do FreeStr(OutL^[I]);
  NOut := 0;
  For I := 1 To NTI Do FreeStr(TIs^[I].Pas);
  NTI := 0;
  For I := 1 To NTmp Do Begin FreeStr(TmpName[I]); FreeStr(TmpType[I]); End;
  NTmp := 0;
  For I := 1 To NInit Do FreeStr(InitL[I]);
  NInit := 0;
  For I := 1 To NRegL Do FreeStr(RegL[I]);
  NRegL := 0;
  For I := 1 To NLocInit Do FreeStr(LocInit[I]);
  NLocInit := 0;
End;

{ une traduction : Etape 1 lecture seule, 2 sans ecriture, 3 complete }
Function BnOne(K, Etape : LongInt) : LongInt;
Begin
  ResetState;
  InitTypes;
  SrcName := BnSrc + BN_NAMES[K] + '.P4';
  ProgName := BaseName(SrcName);
  If Not LoadSource(SrcName) Then Begin BnOne := 100; FreeRun; Exit; End;
  If Etape >= 2 Then TrProgram;
  BnOne := NErr;
  If (Etape >= 3) And (NErr = 0) Then
  Begin
    GenName := BnOut + BN_NAMES[K] + '.PAS';
    WriteGen;
  End;
  FreeRun;
End;

Procedure BnStep(Titre : String; Etape : LongInt);
Var T0, R, K, Rc : LongInt;
Begin
  Rc := 0;
  T0 := BnTicks;
  For R := 1 To BN_ROUNDS Do
    For K := 1 To BN_PROGS Do Rc := Rc + BnOne(K, Etape);
  T0 := BnTicks - T0;
  BOut(Titre + ' (' + IStr(BN_PROGS) + ' exemples x ' + IStr(BN_ROUNDS) + ') : ' + IStr(T0) +
    ' ms, erreurs ' + IStr(Rc));
End;

Function BnFilesHash : LongInt;
Var K : LongInt;
Begin
  BnH := LongInt($811C9DC5);
  For K := 1 To BN_PROGS Do BnMixFile(BN_NAMES[K] + '.PAS');
  BnFilesHash := BnH;
End;

Procedure RunBench;
Var T0, T1, K, R, H1, H2, Rc : LongInt; F : File; Cp, A : String;
Begin
  BOut('PASCAL4 /BENCH - Pascal/4 ' + Version + ' pour OS2-Zero');
  { sources : /BENCH:dossier, sinon C:\PASCAL4, sinon le repertoire courant }
  BnSrc := BenchDir;
  If (BnSrc = '') And FileOk('C:\PASCAL4\BONJOUR.P4') Then BnSrc := 'C:\PASCAL4\';
  If (BnSrc <> '') And (BnSrc[Length(BnSrc)] <> '\') And (BnSrc[Length(BnSrc)] <> '/') Then
    BnSrc := BnSrc + BnSep;
  If Not FileOk(BnSrc + 'BONJOUR.P4') Then
  Begin
    BOut('PASCAL4 /BENCH : exemples introuvables (' + BnSrc + 'BONJOUR.P4)');
    Exit;
  End;
  { sortie : P4BENCH dans le repertoire courant, sinon D:\, sinon C:\ }
  K := 0;
  While K < 3 Do
  Begin
    If K = 0 Then BnOut := 'P4BENCH' Else If K = 1 Then BnOut := 'D:\P4BENCH' Else BnOut := 'C:\P4BENCH';
    {$I-} MkDir(BnOut); {$I+}
    If IOResult <> 0 Then ;
    BnOut := BnOut + BnSep;
    Assign(F, BnOut + 'P4BENCH.TMP');
    {$I-} Rewrite(F, 1); {$I+}
    If IOResult = 0 Then Begin Close(F); Erase(F); K := 9; End Else Inc(K);
  End;
  If K <> 9 Then Begin BOut('PASCAL4 /BENCH : aucun dossier inscriptible pour P4BENCH'); Exit; End;
  BOut('sources : ' + BnSrc + ' ; fichiers produits : ' + BnOut);
  OptQuiet := True;
  { premiere traduction (non chronometree) : empreinte de reference }
  Rc := 0;
  For K := 1 To BN_PROGS Do Rc := Rc + BnOne(K, 3);
  H1 := BnFilesHash;
  BOut('Premi'#138're traduction : erreurs ' + IStr(Rc) + ', empreinte ' + BnHex(H1));
  T0 := BnTicks;
  BnStep('Lecture et lexeur', 1);
  BnStep('Lecture et traduction (sans '#130'criture)', 2);
  BnStep('Traduction compl'#138'te avec '#130'criture', 3);
  H2 := BnFilesHash;
  If H2 = H1 Then BOut('Empreinte apr'#138's les tours : ' + BnHex(H2) + ' (identique)')
  Else BOut('Empreinte apr'#138's les tours : ' + BnHex(H2) + ' (DIFF'#130'RENTE !)');
  { runtime seul }
  T1 := BnTicks;
  For R := 1 To BN_ROUNDS Do
  Begin
    GenName := BnOut + 'P4RT.PAS';
    If GenOpen Then Begin WriteRuntime; GenClose; End;
  End;
  T1 := BnTicks - T1;
  BnH := LongInt($811C9DC5);
  BnMixFile('P4RT.PAS');
  BOut('Runtime seul (x' + IStr(BN_ROUNDS) + ') : ' + IStr(T1) + ' ms, empreinte ' + BnHex(BnH));
  BnErase('P4RT.PAS');
  BOut('PASCAL4 /BENCH : total ' + IStr(BnTicks - T0) + ' ms');
  If BenchComp Then
  Begin
    Cp := CompPath;
    If Cp = '' Then
    Begin
      Cp := DirOf(ParamStr(0)) + 'OS2PC.EXE';
      If Not FileOk(Cp) Then Cp := 'C:\OS2PC.EXE';
    End;
    If Not FileOk(Cp) Then BOut('PASCAL4 /BENCHC : OS2PC introuvable (' + Cp + ')')
    Else
    Begin
      BnH := LongInt($811C9DC5);
      Rc := 0;
      T0 := BnTicks;
      For K := 1 To BN_PROGS Do
      Begin
        A := '-Q -COS2 ' + BnOut + BN_NAMES[K] + '.PAS ' + BnOut + BN_NAMES[K] + '.EXE';
        T1 := BnTicks;
        R := RunCompiler(Cp, A);
        T1 := BnTicks - T1;
        If R <> 0 Then Inc(Rc);
        BOut('OS2PC ' + BN_NAMES[K] + ' : ' + IStr(T1) + ' ms, code ' + IStr(R));
        BnMixFile(BN_NAMES[K] + '.EXE');
        BnErase(BN_NAMES[K] + '.EXE');
      End;
      T0 := BnTicks - T0;
      BOut('OS2PC (' + IStr(BN_PROGS) + ' programmes traduits) : ' + IStr(T0) + ' ms, '#130'checs ' + IStr(Rc) +
        ', empreinte des ex'#130'cutables ' + BnHex(BnH));
    End;
  End;
  For K := 1 To BN_PROGS Do BnErase(BN_NAMES[K] + '.PAS');
  {$I-} RmDir(Copy(BnOut, 1, Length(BnOut) - 1)); {$I+}
  If IOResult <> 0 Then ;
End;


{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Var
  MI, MRc : LongInt;
  MA, MU, MArgs, RtOut : String;

Begin
  InitLex;
  OptPasOnly := False; OptKeep := False; OptQuiet := False; OptVerbose := False; OptSyntax := False;
  OptLX := False; OptUnkWarn := False; OptFpc := False; OptPrg := False;
  OptDefs := ''; SrcName := ''; OutName := ''; CompPath := ''; RtName := ''; RtOut := '';
  BenchMode := False; BenchComp := False; BenchDir := '';
  For MI := 1 To ParamCount Do
  Begin
    MA := ParamStr(MI);
    If (Length(MA) > 1) And ((MA[1] = '/') Or (MA[1] = '-')) Then
    Begin
      MU := Up(Copy(MA, 2, 255));
      If (MU = '?') Or (MU = 'H') Or (MU = 'HELP') Then Begin Usage; Halt(0); End
      Else If MU = 'P' Then OptPasOnly := True
      Else If MU = 'K' Then OptKeep := True
      Else If MU = 'S' Then OptSyntax := True
      Else If MU = 'Q' Then OptQuiet := True
      Else If MU = 'V' Then OptVerbose := True
      Else If MU = 'LX' Then OptLX := True
      Else If MU = 'PRG' Then OptPrg := True
      Else If MU = 'U' Then OptUnkWarn := True
      Else If (MU = 'BENCH') Or (MU = 'BENCHC') Then
      Begin
        BenchMode := True; BenchComp := MU = 'BENCHC';
      End
      Else If (Copy(MU, 1, 6) = 'BENCH:') Or (Copy(MU, 1, 7) = 'BENCHC:') Then
      Begin
        BenchMode := True; BenchComp := Copy(MU, 1, 7) = 'BENCHC:';
        If BenchComp Then BenchDir := Copy(MA, 9, 255) Else BenchDir := Copy(MA, 8, 255);
      End
      Else If Copy(MU, 1, 2) = 'C:' Then CompPath := Copy(MA, 4, 255)
      Else If Copy(MU, 1, 2) = 'D:' Then OptDefs := OptDefs + ' -D' + Copy(MA, 4, 255)
      Else If Copy(MU, 1, 6) = 'RTOUT:' Then RtOut := Copy(MA, 8, 255)
      Else If Copy(MU, 1, 3) = 'RT:' Then RtName := Copy(MA, 5, 255)
      Else
      Begin
        WriteLn('PASCAL4 : option inconnue : ', MA);
        Halt(2);
      End;
    End
    Else If SrcName = '' Then SrcName := MA
    Else If OutName = '' Then OutName := MA
    Else
    Begin
      WriteLn('PASCAL4 : param'#138'tre en trop : ', MA);
      Halt(2);
    End;
  End;
  If RtOut <> '' Then
  Begin
    GenName := RtOut;
    If Not GenOpen Then Begin WriteLn('PASCAL4 : impossible de cr'#130'er ', GenName); Halt(2); End;
    WriteRuntime;
    GenClose;
    If Not OptQuiet Then WriteLn('Runtime Pascal/4 '#130'crit dans ', GenName);
    Halt(0);
  End;
  If BenchMode Then
  Begin
    New(Toks); New(OutL); New(TIs); New(Syms); New(Flds); New(Known);
    RunBench;
    Halt(0);
  End;
  If SrcName = '' Then Begin Usage; Halt(2); End;
  If Not OptQuiet Then WriteLn('Pascal/4 ', Version, ' pour OS2-Zero');
  If Not FileOk(SrcName) And FileOk(SrcName + '.P4') Then SrcName := SrcName + '.P4';
  New(Toks); New(OutL); New(TIs); New(Syms); New(Flds); New(Known);
  ResetState;
  InitTypes;
  If Not LoadSource(SrcName) Then
  Begin
    WriteLn('PASCAL4 : fichier introuvable : ', SrcName);
    Halt(2);
  End;
  ProgName := BaseName(SrcName);
  If OptVerbose Then WriteLn('Lecture de ', SrcName, ' : ', NTok, ' lexemes');
  TrProgram;
  If NErr > 0 Then
  Begin
    WriteLn(NErr, ' erreur(s), ', NWarn, ' avertissement(s).');
    Halt(1);
  End;
  If OptSyntax Then
  Begin
    If Not OptQuiet Then WriteLn('Syntaxe correcte (', NWarn, ' avertissement(s)).');
    Halt(0);
  End;
  GenName := ChangeExt(SrcName, '.PAS');
  If Up(GenName) = Up(SrcName) Then GenName := ChangeExt(SrcName, '.P4P');
  If OutName = '' Then OutName := ChangeExt(SrcName, '.EXE');
  WriteGen;
  If OptVerbose Then WriteLn('Programme Pascal '#130'crit : ', GenName, ' (', NOut, ' lignes traduites)');
  If OptPasOnly Then
  Begin
    If Not OptQuiet Then WriteLn('Traduction termin'#130'e : ', GenName);
    Halt(0);
  End;
  If CompPath = '' Then
  Begin
    CompPath := DirOf(ParamStr(0)) + 'OS2PC.EXE';
    If Not FileOk(CompPath) Then CompPath := 'C:\OS2PC.EXE';
  End;
  If Not FileOk(CompPath) Then
  Begin
    WriteLn('PASCAL4 : compilateur OS2PC introuvable (', CompPath, ') ; utiliser /C:chemin ou /P');
    Halt(2);
  End;
  MArgs := '-Q';
  If OptPrg Then MArgs := MArgs + ' -PRG';
  If OptLX Then MArgs := MArgs + ' -COS2LX' Else MArgs := MArgs + ' -COS2';
  MArgs := MArgs + OptDefs + ' ' + GenName + ' ' + OutName;
  If OptVerbose Then WriteLn(CompPath, ' ', MArgs);
  MRc := RunCompiler(CompPath, MArgs);
  If MRc <> 0 Then
  Begin
    WriteLn('PASCAL4 : la compilation du programme traduit a '#130'chou'#130' (code ', MRc, ')');
    WriteLn('Le programme traduit est gard'#130' : ', GenName);
    Halt(1);
  End;
  If Not OptKeep Then
  Begin
    Assign(GenF, GenName);
    {$I-} Erase(GenF); {$I+}
    If IOResult <> 0 Then ;
  End;
  If Not OptQuiet Then WriteLn('Compilation r'#130'ussie : ', OutName);
  Halt(0);
End.

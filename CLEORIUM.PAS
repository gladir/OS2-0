{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CLEORIUM - Cleorium, gestionnaire de mots de passe pour le
                Presentation Manager d'OS2-Zero (dossier Systeme OS2-Zero),
                qui lit et ecrit les bases au format KeePass (KDBX 3.1 et
                KDBX 4.x) et lit les anciennes bases KeePass 1.x (.kdb).
}

Program Cleorium;

{$R-,S-,I-}
{$IFDEF OS2PC}
{ optimiseur d'OS2PC (demande 352) : variables dans EBX, ESI, EDI et
  optimisations a lucarne ; Free Pascal (essais sous Linux) n'est pas
  concerne }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{ Compilation : OS2PC -Q CLEORIUM.PAS CLEORIUM.EXE
                (essais sous Linux : fpc -Mtp -O1 CLEORIUM.PAS ; la partie
                Presentation Manager n'existe que sous OS2PC, la version
                Linux ne garde que les commandes /TEST, /DUMP, /NEW...)

  Cleorium garde dans une seule base chiffree les mots de passe, noms
  d'utilisateur, adresses, notes, champs personnalises et pieces jointes,
  ranges dans une arborescence de groupes. Seul le format des fichiers est
  celui de KeePass, pour qu'une base passe de l'un a l'autre sans perte ;
  l'interface est celle d'OS/2 Warp 3 : menus deroulants (Fichier, Groupe,
  Entree, Rechercher, Affichage, Outils, Aide), barre d'outils, arbre des
  groupes a gauche, liste des entrees triable a droite, volet des details en
  bas, barre d'etat, boites de dialogue grises et carnets a onglets.

  Tout est dans ce fichier, sans unite ni bibliotheque :

  - Cryptographie : SHA-256, SHA-512, HMAC-SHA-256, AES-256 (CBC et
    derivation AES-KDF), Twofish-256 (CBC), ChaCha20, Salsa20, Argon2d,
    Argon2id (et Argon2i pour les essais), BLAKE2b, generateur aleatoire
    (ChaCha20 dont la cle est brassee par SHA-256 avec le compteur de
    cycles du processeur, les tics du noyau et la date).
  - Compression : inflate (RFC 1951) et deflate avec codes de Huffman
    fixes, enveloppe gzip (RFC 1952) et CRC-32.
  - XML : analyseur et ecrivain ; chaque element inconnu (et ses
    attributs) est garde tel quel et reecrit a l'enregistrement, pour
    qu'un aller-retour ne perde rien de ce qu'une autre application a mis
    dans la base (CustomData, AutoType, champs ajoutes par des greffons...).
  - KDBX 4.x : en-tete type-longueur-valeur, VariantDictionary des
    parametres de derivation (AES-KDF, Argon2d, Argon2id), en-tete
    interne (cle du flux interne, pieces jointes binaires), blocs HMAC
    avec cle par bloc, hachage et HMAC de l'en-tete.
  - KDBX 3.1 : en-tete, StreamStartBytes, blocs haches SHA-256, pieces
    jointes en Base64 dans Meta/Binaries, dates en texte.
  - Flux interne des valeurs protegees : ChaCha20 (KDBX 4) ou Salsa20
    (KDBX 3.1).
  - KeePass 1.x (.kdb) : lecture (AES ou Twofish, groupes, entrees, pieces
    jointes, dates d'expiration) ; la base est ensuite enregistree en KDBX.
  - Cle composee : mot de passe et/ou fichier cle (XML 1.0, XML 2.0 avec
    somme de controle, 32 octets bruts, 64 chiffres hexadecimaux, sinon
    SHA-256 du fichier) ; Outils -> Generateur cree des fichiers cles XML
    2.0 (.keyx).

  Le calcul d'Argon2 (souvent 64 Mo) se fait dans un fil separe cree par
  DosCreateThread, avec une memoire prise par DosAllocMem, pendant qu'une
  boite de progression (avec bouton Annuler) se rafraichit a la minuterie :
  le bureau reste vivant. Si la memoire manque, un message le dit au lieu
  d'arreter le programme. Le fil de calcul n'utilise aucune chaine
  (les temporaires de chaines du runtime sont communes a tout le
  programme).

  Fonctions de l'interface :

  - Fichier : Nouveau (choix de la cle maitre), Ouvrir, Fermer,
    Enregistrer, Enregistrer sous, Parametres de la base (nom,
    description, chiffrement, derivation de cle, memoire, iterations,
    format KDBX 3.1 ou 4, compression, corbeille, historique), Changer
    la cle maitre, Importer et Exporter en CSV, Verrouiller, Quitter.
  - Groupe : ajouter, modifier (nom, icone, notes), supprimer (vers la
    corbeille), developper ou replier.
  - Entree : ajouter, modifier, dupliquer, supprimer, deplacer vers un
    autre groupe, copier le nom d'utilisateur ou le mot de passe dans le
    presse-papiers (vide apres un delai, 12 secondes par defaut), copier
    l'adresse (URL).
  - Le carnet d'une entree : Entree (titre, nom d'utilisateur, mot de
    passe et sa repetition, bouton pour l'afficher, qualite en bits, URL,
    notes, expiration, icone, etiquettes), Avance (champs personnalises,
    proteges ou non, pieces jointes a ajouter, enregistrer ou supprimer),
    Historique (anciennes versions, restaurer, supprimer).
  - Rechercher : dans tous les champs (boite de recherche de la barre
    d'outils, Ctrl+F), entrees expirees, toutes les entrees.
  - Affichage : afficher les mots de passe, developper ou replier les
    groupes, trier selon une colonne (aussi en cliquant sur un en-tete).
  - Outils : generateur de mots de passe (longueur, majuscules,
    minuscules, chiffres, signes, espace, caracteres ambigus exclus) et
    de phrases de passe (liste de 256 mots francais), options
    (verrouillage apres inactivite, delai du presse-papiers, derniere base
    ouverte au demarrage).
  - Glisser une entree de la liste sur un groupe de l'arbre la deplace.
  - Les 69 icones standard des bases KeePass sont redessinees en 16 x 16
    (tableau IconPix), avec quelques icones de la barre d'outils.

  Ligne de commande :

    CLEORIUM [base.kdbx]            ouvre la base dans la fenetre
    CLEORIUM /TEST [/CON]           essais (vecteurs officiels SHA-256,
                                    HMAC, AES, Twofish, ChaCha20, Salsa20,
                                    Argon2 RFC 9106, inflate/deflate,
                                    Base64, base d'exemple) sur COM1
    CLEORIUM /DUMP base /PW:mot [/KEY:fichier] [/SHOWPW] [/COM]
    CLEORIUM /NEW base /PW:mot [/KEY:fichier] [/DEMO] [options]
    CLEORIUM /CONVERT base nouvelle /PW:mot [/KEY:fichier] [options]
    CLEORIUM /KEYFILE fichier.keyx
    CLEORIUM /BENCH [/CON]          banc d'essai sur COM1 : temps (ms) et
                                    empreinte de SHA-256, SHA-512, HMAC,
                                    AES et Twofish (CBC), ChaCha20,
                                    Salsa20, AES-KDF, Argon2d, Argon2id,
                                    deflate/inflate, Base64, XML et d'une
                                    base de 400 entrees fictives
    options : /FMT:3|4 /CIPHER:AES|CHACHA20|TWOFISH /KDF:AES|ARGON2D|
              ARGON2ID /ROUNDS:n /MEM:Mo /ITER:n /PAR:n /NOGZIP

  /PW: ne sert qu'aux essais : un mot de passe ecrit sur la ligne de
  commande peut rester dans l'historique ou dans un journal.

  Base d'exemple : C:\CLEORIUM\EXEMPLE.KDB (mot de passe : demo), faite
  de donnees fictives seulement (Banque exemple, alice@exemple.test...).

  Les options sont gardees dans CLEORIUM.INI (C:\ ou D:\).

  Optimisations (demande 352) : OPTIMIZATION REGVAR,PEEPHOLE sous OS2PC
  (sauf le banc) et Register sur les petites routines (Sr, Rol, Ror, G32,
  S32, BufAddB, TfG, IxBits, DfPut...). SHA-256, AES, Twofish, ChaCha20,
  Salsa20 et CRC-32 font leurs rotations et decalages en ligne ; ChaCha20
  et Salsa20 gardent l'etat dans des variables locales et StreamXor
  travaille par blocs de 64 octets ; Argon2 fait la fonction G et BlaMka
  en ligne dans ArgFill (une seule routine, positions des mots dans
  ArgIx) ; Base64 ecrit directement dans la place reservee. Memes
  resultats (vecteurs officiels, empreintes du banc, et la version Free
  Pascal donne les memes empreintes).
}
{$IFDEF FPC}
{$IFNDEF OS2PC}
{$Q-}
Uses Dos;
{$ENDIF}
{$ENDIF}

Const
  AppName = 'Cl'#130'orium';
  AppVer = '1.0';
  MaxBin = 512;            { pieces jointes d'une base }
  MaxNames = 1024;         { noms d'elements XML distincts }
  BlkSize = 1048576;       { blocs HMAC (KDBX 4) et blocs haches (KDBX 3.1) }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TB16 = Array[0..15] Of Byte;
  TB32 = Array[0..31] Of Byte;
  TB64 = Array[0..63] Of Byte;
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;

Var
  Dummy : LongInt;
  MemFail : Boolean;           { une allocation a echoue }
  DbErr : String;              { message de la derniere erreur (fichiers, cles) }
  { progression d'un long calcul (derivation de la cle) : 0..1000, et
    demande d'arret ; lus par la boite de progression de l'interface }
  KdfProg, KdfStop : LongInt;

{$IFDEF OS2PC}
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
{$ENDIF}

{ ==================================================================== }
{ Partie 1 - Utilitaires : octets, tampons, chaines                     }
{ ==================================================================== }

{ decalage logique a droite (1 <= N <= 31) : le Shr d'un LongInt n'est
  pas logique partout ; le masque rend le resultat sur sous les deux
  compilateurs }
Function Sr(X, N : LongInt) : LongInt; Register;
Begin
  If N <= 0 Then Sr := X
  Else Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

Function Rol(X, N : LongInt) : LongInt; Register;
Var A : LongInt;
Begin
  A := X Shl N;
  Rol := A Or Sr(X, 32 - N);
End;

Function Ror(X, N : LongInt) : LongInt; Register;
Var A : LongInt;
Begin
  A := X Shl (32 - N);
  Ror := Sr(X, N) Or A;
End;

{ comparaison non signee : A < B }
Function ULess(A, B : LongInt) : Boolean; Register;
Begin
  If (A < 0) = (B < 0) Then ULess := A < B
  Else ULess := B < 0;
End;

Function MinI(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function G16(P : PBytes; O : LongInt) : LongInt; Register;
Begin
  G16 := P^[O] Or (P^[O + 1] Shl 8);
End;

Function G32(P : PBytes; O : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  V := P^[O + 3];
  V := (V Shl 24) Or (P^[O + 2] Shl 16) Or (P^[O + 1] Shl 8) Or P^[O];
  G32 := V;
End;

Function G32B(P : PBytes; O : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  V := P^[O];
  V := (V Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
  G32B := V;
End;

Procedure S16(P : PBytes; O, V : LongInt); Register;
Begin
  P^[O] := V And 255; P^[O + 1] := Sr(V, 8) And 255;
End;

Procedure S32(P : PBytes; O, V : LongInt); Register;
Begin
  P^[O] := V And 255; P^[O + 1] := Sr(V, 8) And 255;
  P^[O + 2] := Sr(V, 16) And 255; P^[O + 3] := Sr(V, 24) And 255;
End;

Procedure S32B(P : PBytes; O, V : LongInt); Register;
Begin
  P^[O] := Sr(V, 24) And 255; P^[O + 1] := Sr(V, 16) And 255;
  P^[O + 2] := Sr(V, 8) And 255; P^[O + 3] := V And 255;
End;

Function SameBytes(A, B : PBytes; N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or (A^[K] Xor B^[K]);
  SameBytes := D = 0;
End;

Procedure Wipe(P : PBytes; N : LongInt);
Begin
  If (P <> Nil) And (N > 0) Then FillChar(P^[0], N, 0);
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function IStr2(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  If Length(S) < 2 Then S := '0' + S;
  IStr2 := S;
End;

{ valeur non signee de 32 bits en decimal }
Function UStr(N : LongInt) : String;
Var
    S : String;
    Q, R : LongInt;
Begin
  If N >= 0 Then
  Begin
    UStr := IStr(N);
    Exit;
  End;
  { non signe sans virgule flottante : Q = N div 10 (N vu de 0 a 2^32-1) }
  Q := Sr(N, 1) Div 5;
  R := N - Q * 10;
  S := IStr(Q) + IStr(R);
  UStr := S;
End;

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789abcdef';
Begin
  HexB := Hx[Sr(V, 4) And 15 + 1] + Hx[(V And 15) + 1];
End;

Function HexStr(P : PBytes; N : LongInt) : String;
Var S : String;
    K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do
    If Length(S) < 254 Then S := S + HexB(P^[K]);
  HexStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function StrToIntDef(S : String; D : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  S := Trim(S);
  Val(S, V, E);
  If (E <> 0) Or (S = '') Then V := D;
  StrToIntDef := V;
End;

{ --- tampons extensibles --- }

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then
  Begin
    Wipe(B.P, B.Cap);
    FreeMem(B.P, B.Cap);
  End;
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Function BufNeed(Var B : TBuf; Extra : LongInt) : Boolean;
Var NC : LongInt;
    Q : PBytes;
Begin
  BufNeed := True;
  If B.N + Extra <= B.Cap Then Exit;
  NC := B.Cap * 2;
  If NC < 256 Then NC := 256;
  While NC < B.N + Extra Do NC := NC * 2;
  Q := Nil;
  GetMem(Q, NC);
  If Q = Nil Then
  Begin
    MemFail := True;
    BufNeed := False;
    Exit;
  End;
  If B.N > 0 Then Move(B.P^[0], Q^[0], B.N);
  If B.P <> Nil Then
  Begin
    Wipe(B.P, B.Cap);
    FreeMem(B.P, B.Cap);
  End;
  B.P := Q; B.Cap := NC;
End;

Procedure BufAdd(Var B : TBuf; Src : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  If Not BufNeed(B, N) Then Exit;
  Move(Src^[0], B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure BufAddB(Var B : TBuf; V : LongInt); Register;
Begin
  If Not BufNeed(B, 1) Then Exit;
  B.P^[B.N] := V And 255;
  Inc(B.N);
End;

Procedure BufAdd16(Var B : TBuf; V : LongInt); Register;
Begin
  BufAddB(B, V); BufAddB(B, Sr(V, 8));
End;

Procedure BufAdd32(Var B : TBuf; V : LongInt); Register;
Begin
  BufAddB(B, V); BufAddB(B, Sr(V, 8)); BufAddB(B, Sr(V, 16)); BufAddB(B, Sr(V, 24));
End;

Procedure BufAddS(Var B : TBuf; S : String);
Var K : LongInt;
Begin
  If Not BufNeed(B, Length(S)) Then Exit;
  For K := 1 To Length(S) Do B.P^[B.N + K - 1] := Ord(S[K]);
  B.N := B.N + Length(S);
End;

Procedure BufCopy(Var D : TBuf; Var S : TBuf);
Begin
  D.N := 0;
  BufAdd(D, S.P, S.N);
End;

{ chaine (troncature a 255) d'une partie d'un tampon }
Function BytesStr(P : PBytes; N : LongInt) : String;
Var S : String;
    K : LongInt;
Begin
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  S := '';
  For K := 0 To N - 1 Do S := S + Chr(P^[K]);
  BytesStr := S;
End;

{ --- fichiers entiers --- }

Function ReadFileBuf(Name : String; Var B : TBuf) : Boolean;
Var F : File;
    N, Got : LongInt;
Begin
  ReadFileBuf := False;
  B.N := 0;
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  If IOResult <> 0 Then
  Begin
    DbErr := 'Impossible d''ouvrir ' + Name;
    Exit;
  End;
  N := FileSize(F);
  If (N < 0) Or Not BufNeed(B, N + 1) Then
  Begin
    Close(F);
    DbErr := 'M'#130'moire insuffisante pour lire ' + Name;
    Exit;
  End;
  Got := 0;
  If N > 0 Then BlockRead(F, B.P^[0], N, Got);
  Close(F);
  FileMode := 2;
  If (IOResult <> 0) Or (Got <> N) Then
  Begin
    DbErr := 'Erreur de lecture de ' + Name;
    Exit;
  End;
  B.N := N;
  ReadFileBuf := True;
End;

Function WriteFileBuf(Name : String; P : PBytes; N : LongInt) : Boolean;
Var F : File;
    Got : LongInt;
Begin
  WriteFileBuf := False;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then
  Begin
    DbErr := 'Impossible de cr'#130'er ' + Name;
    Exit;
  End;
  Got := 0;
  If N > 0 Then BlockWrite(F, P^[0], N, Got);
  Close(F);
  If (IOResult <> 0) Or (Got <> N) Then
  Begin
    DbErr := 'Erreur d'''#130'criture de ' + Name + ' (disque plein ?)';
    Exit;
  End;
  WriteFileBuf := True;
End;

Function FileExists(Name : String) : Boolean;
Var F : File;
Begin
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End
  Else FileExists := False;
  Dummy := IOResult;
End;

{ --- grands blocs de memoire (Argon2) --- }

Function BigAlloc(N : LongInt) : PBytes;
Var A : LongInt;
    P : PBytes;
Begin
{$IFDEF OS2PC}
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  BigAlloc := PBytes(A);
{$ELSE}
  P := Nil;
  GetMem(P, N);
  BigAlloc := P;
  A := 0;
{$ENDIF}
End;

Procedure BigFree(P : PBytes; N : LongInt);
Begin
  If P = Nil Then Exit;
{$IFDEF OS2PC}
  Dummy := DosFreeMem(LongInt(P));
{$ELSE}
  FreeMem(P, N);
{$ENDIF}
End;

{ millisecondes (approximatives) }
Function MsNow : LongInt;
{$IFNDEF OS2PC}
Var H, M, S, C : Word;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  MsNow := KTicks;
{$ELSE}
  GetTime(H, M, S, C);
  MsNow := ((LongInt(H) * 60 + M) * 60 + S) * 1000 + C * 10;
{$ENDIF}
End;

{ ==================================================================== }
{ Partie 2 - Cryptographie : SHA-256, SHA-512, HMAC, AES-256, ChaCha20, }
{            Salsa20, aleas                                             }
{ ==================================================================== }

Const
  ShK : Array[0..63] Of LongInt = (
    $428A2F98, $71374491, $B5C0FBCF, $E9B5DBA5, $3956C25B, $59F111F1, $923F82A4, $AB1C5ED5,
    $D807AA98, $12835B01, $243185BE, $550C7DC3, $72BE5D74, $80DEB1FE, $9BDC06A7, $C19BF174,
    $E49B69C1, $EFBE4786, $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,
    $983E5152, $A831C66D, $B00327C8, $BF597FC7, $C6E00BF3, $D5A79147, $06CA6351, $14292967,
    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, $81C2C92E, $92722C85,
    $A2BFE8A1, $A81A664B, $C24B8B70, $C76C51A3, $D192E819, $D6990624, $F40E3585, $106AA070,
    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,
    $748F82EE, $78A5636F, $84C87814, $8CC70208, $90BEFFFA, $A4506CEB, $BEF9A3F7, $C67178F2);
  ShIv : Array[0..7] Of LongInt = ($6A09E667, $BB67AE85, $3C6EF372, $A54FF53A, $510E527F, $9B05688C,
    $1F83D9AB, $5BE0CD19);
  { SHA-512 : constantes de 64 bits en paires (fort, faible) }
  Sha5K : Array[0..159] Of LongInt = (
    $428A2F98, $D728AE22, $71374491, $23EF65CD, $B5C0FBCF, $EC4D3B2F, $E9B5DBA5, $8189DBBC, $3956C25B, $F348B538,
    $59F111F1, $B605D019, $923F82A4, $AF194F9B, $AB1C5ED5, $DA6D8118, $D807AA98, $A3030242, $12835B01, $45706FBE,
    $243185BE, $4EE4B28C, $550C7DC3, $D5FFB4E2, $72BE5D74, $F27B896F, $80DEB1FE, $3B1696B1, $9BDC06A7, $25C71235,
    $C19BF174, $CF692694, $E49B69C1, $9EF14AD2, $EFBE4786, $384F25E3, $0FC19DC6, $8B8CD5B5, $240CA1CC, $77AC9C65,
    $2DE92C6F, $592B0275, $4A7484AA, $6EA6E483, $5CB0A9DC, $BD41FBD4, $76F988DA, $831153B5, $983E5152, $EE66DFAB,
    $A831C66D, $2DB43210, $B00327C8, $98FB213F, $BF597FC7, $BEEF0EE4, $C6E00BF3, $3DA88FC2, $D5A79147, $930AA725,
    $06CA6351, $E003826F, $14292967, $0A0E6E70, $27B70A85, $46D22FFC, $2E1B2138, $5C26C926, $4D2C6DFC, $5AC42AED,
    $53380D13, $9D95B3DF, $650A7354, $8BAF63DE, $766A0ABB, $3C77B2A8, $81C2C92E, $47EDAEE6, $92722C85, $1482353B,
    $A2BFE8A1, $4CF10364, $A81A664B, $BC423001, $C24B8B70, $D0F89791, $C76C51A3, $0654BE30, $D192E819, $D6EF5218,
    $D6990624, $5565A910, $F40E3585, $5771202A, $106AA070, $32BBD1B8, $19A4C116, $B8D2D0C8, $1E376C08, $5141AB53,
    $2748774C, $DF8EEB99, $34B0BCB5, $E19B48A8, $391C0CB3, $C5C95A63, $4ED8AA4A, $E3418ACB, $5B9CCA4F, $7763E373,
    $682E6FF3, $D6B2B8A3, $748F82EE, $5DEFB2FC, $78A5636F, $43172F60, $84C87814, $A1F0AB72, $8CC70208, $1A6439EC,
    $90BEFFFA, $23631E28, $A4506CEB, $DE82BDE9, $BEF9A3F7, $B2C67915, $C67178F2, $E372532B, $CA273ECE, $EA26619C,
    $D186B8C7, $21C0C207, $EADA7DD6, $CDE0EB1E, $F57D4F7F, $EE6ED178, $06F067AA, $72176FBA, $0A637DC5, $A2C898A6,
    $113F9804, $BEF90DAE, $1B710B35, $131C471B, $28DB77F5, $23047D84, $32CAAB7B, $40C72493, $3C9EBE0A, $15C9BEBC,
    $431D67C4, $9C100D4C, $4CC5D4BE, $CB3E42B6, $597F299C, $FC657E2A, $5FCB6FAB, $3AD6FAEC, $6C44198C, $4A475817);
  Sha512Iv : Array[0..15] Of LongInt = ($6A09E667, $F3BCC908, $BB67AE85, $84CAA73B, $3C6EF372, $FE94F82B,
    $A54FF53A, $5F1D36F1, $510E527F, $ADE682D1, $9B05688C, $2B3E6C1F, $1F83D9AB, $FB41BD6B, $5BE0CD19, $137E2179);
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
  T16L = Array[0..15] Of LongInt;
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TSha5 = Record
    H : Array[0..15] Of LongInt;
    B : Array[0..127] Of Byte;
    N, T : LongInt;
  End;
  TAes = Record
    Ek : Array[0..59] Of LongInt;     { cles des tours (chiffrement) }
    Dk : Array[0..59] Of LongInt;     { cles des tours (dechiffrement) }
  End;
  { flux de chiffrement : ChaCha20 (RFC 8439) ou Salsa20 }
  TStream = Record
    Kind : LongInt;                   { 0 aucun, 2 Salsa20, 3 ChaCha20 }
    St : Array[0..15] Of LongInt;
    Ks : Array[0..63] Of Byte;
    Pos : LongInt;
  End;

Var
  InvSBox : Array[0..255] Of Byte;
  Te0, Te1, Te2, Te3, Td0, Td1, Td2, Td3 : Array[0..255] Of LongInt;
  AesReady : Boolean;

{ --- SHA-256 --- }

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
  Begin
    X := C.B[I * 4];
    W[I] := (X Shl 24) Or (C.B[I * 4 + 1] Shl 16) Or (C.B[I * 4 + 2] Shl 8) Or C.B[I * 4 + 3];
  End;
  { rotations ecrites en ligne (meme resultat que Ror et Sr) }
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    T1 := (((X Shr 7) And $1FFFFFF) Or (X Shl 25)) Xor (((X Shr 18) And $3FFF) Or (X Shl 14)) Xor ((X Shr 3) And $1FFFFFFF);
    X := W[I - 2];
    T2 := (((X Shr 17) And $7FFF) Or (X Shl 15)) Xor (((X Shr 19) And $1FFF) Or (X Shl 13)) Xor ((X Shr 10) And $3FFFFF);
    X := W[I - 16] + T1;
    X := X + W[I - 7];
    W[I] := X + T2;
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];
  For I := 0 To 63 Do
  Begin
    T1 := (((E Shr 6) And $3FFFFFF) Or (E Shl 26)) Xor (((E Shr 11) And $1FFFFF) Or (E Shl 21)) Xor (((E Shr 25) And $7F) Or (E Shl 7));
    X := (E And F) Xor ((Not E) And G);
    T1 := T1 + H;
    T1 := T1 + X;
    T1 := T1 + ShK[I];
    T1 := T1 + W[I];
    T2 := (((A Shr 2) And $3FFFFFFF) Or (A Shl 30)) Xor (((A Shr 13) And $7FFFF) Or (A Shl 19)) Xor (((A Shr 22) And $3FF) Or (A Shl 10));
    X := (A And B) Xor (A And Cc) Xor (B And Cc);
    T2 := T2 + X;
    H := G; G := F; F := E; E := D + T1;
    D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;
End;

Procedure ShaUpd(Var C : TSha; P : PBytes; N : LongInt);
Var K, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    M := MinI(64 - C.N, N - K);
    Move(P^[K], C.B[C.N], M);
    C.N := C.N + M; K := K + M;
    If C.N = 64 Then
    Begin
      ShaBlock(C);
      C.N := 0;
    End;
  End;
  C.T := C.T + N;
End;

Procedure ShaFinal(Var C : TSha; Var Out_ : TB32);
Var L, I : LongInt;
Begin
  L := C.T;
  C.B[C.N] := $80;
  Inc(C.N);
  If C.N > 56 Then
  Begin
    While C.N < 64 Do
    Begin
      C.B[C.N] := 0; Inc(C.N);
    End;
    ShaBlock(C);
    C.N := 0;
  End;
  While C.N < 56 Do
  Begin
    C.B[C.N] := 0; Inc(C.N);
  End;
  S32B(@C.B, 56, Sr(L, 29));
  S32B(@C.B, 60, L Shl 3);
  ShaBlock(C);
  For I := 0 To 7 Do S32B(@Out_, I * 4, C.H[I]);
  FillChar(C, SizeOf(C), 0);
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
End;

{ HMAC-SHA-256 en flux : HmacBegin, ShaUpd(Ci, ...), HmacEnd }
Procedure HmacBegin(Var Ci, Co : TSha; K : PBytes; KN : LongInt);
Var Kb : Array[0..63] Of Byte;
    I : LongInt;
    T : TB32;
Begin
  FillChar(Kb, 64, 0);
  If KN > 64 Then
  Begin
    Sha256(K, KN, T);
    Move(T, Kb, 32);
  End
  Else If KN > 0 Then Move(K^[0], Kb, KN);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;
  ShaInit(Ci);
  ShaUpd(Ci, @Kb, 64);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  ShaInit(Co);
  ShaUpd(Co, @Kb, 64);
  FillChar(Kb, 64, 0);
End;

Procedure HmacEnd(Var Ci, Co : TSha; Var Out_ : TB32);
Var T : TB32;
Begin
  ShaFinal(Ci, T);
  ShaUpd(Co, @T, 32);
  ShaFinal(Co, Out_);
End;

Procedure HmacSha256(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var Ci, Co : TSha;
Begin
  HmacBegin(Ci, Co, K, KN);
  ShaUpd(Ci, M, MN);
  HmacEnd(Ci, Co, Out_);
End;

{ --- SHA-512 (mots de 64 bits en paires de LongInt : fort, faible) --- }

{ (Ah, Al) += (Bh, Bl) }
Procedure Add64(Var Ah, Al : LongInt; Bh, Bl : LongInt);
Var L, C : LongInt;
Begin
  L := Al + Bl;
  C := (Al And Bl) Or ((Al Or Bl) And (Not L));
  Ah := Ah + Bh + Sr(C, 31);
  Al := L;
End;

Procedure Ror64(H, L, N : LongInt; Var Rh, Rl : LongInt);
Var T : LongInt;
Begin
  If N >= 32 Then
  Begin
    T := H; H := L; L := T; N := N - 32;
  End;
  If N = 0 Then
  Begin
    Rh := H; Rl := L;
  End
  Else
  Begin
    T := L Shl (32 - N);
    Rh := Sr(H, N) Or T;
    T := H Shl (32 - N);
    Rl := Sr(L, N) Or T;
  End;
End;

Procedure Sha5Block(Var C : TSha5);
Var W : Array[0..159] Of LongInt;
    I, Ah, Al, Bh, Bl, Th, Tl, T2h, T2l, Xh, Xl, Yh, Yl : LongInt;
    V : Array[0..15] Of LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    W[I * 2] := G32B(@C.B, I * 8); W[I * 2 + 1] := G32B(@C.B, I * 8 + 4);
  End;
  For I := 16 To 79 Do
  Begin
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 1, Ah, Al);
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 8, Bh, Bl);
    Xh := Ah Xor Bh Xor Sr(W[(I - 15) * 2], 7);
    Th := W[(I - 15) * 2] Shl 25;
    Xl := Al Xor Bl Xor (Sr(W[(I - 15) * 2 + 1], 7) Or Th);
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 19, Ah, Al);
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 61, Bh, Bl);
    Yh := Ah Xor Bh Xor Sr(W[(I - 2) * 2], 6);
    Th := W[(I - 2) * 2] Shl 26;
    Yl := Al Xor Bl Xor (Sr(W[(I - 2) * 2 + 1], 6) Or Th);
    Th := W[(I - 16) * 2]; Tl := W[(I - 16) * 2 + 1];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, W[(I - 7) * 2], W[(I - 7) * 2 + 1]);
    Add64(Th, Tl, Yh, Yl);
    W[I * 2] := Th; W[I * 2 + 1] := Tl;
  End;
  For I := 0 To 15 Do V[I] := C.H[I];
  For I := 0 To 79 Do
  Begin
    Ror64(V[8], V[9], 14, Ah, Al);
    Ror64(V[8], V[9], 18, Bh, Bl);
    Xh := Ah Xor Bh; Xl := Al Xor Bl;
    Ror64(V[8], V[9], 41, Ah, Al);
    Xh := Xh Xor Ah; Xl := Xl Xor Al;
    Th := V[14]; Tl := V[15];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, (V[8] And V[10]) Xor ((Not V[8]) And V[12]), (V[9] And V[11]) Xor ((Not V[9]) And V[13]));
    Add64(Th, Tl, Sha5K[I * 2], Sha5K[I * 2 + 1]);
    Add64(Th, Tl, W[I * 2], W[I * 2 + 1]);
    Ror64(V[0], V[1], 28, Ah, Al);
    Ror64(V[0], V[1], 34, Bh, Bl);
    T2h := Ah Xor Bh; T2l := Al Xor Bl;
    Ror64(V[0], V[1], 39, Ah, Al);
    T2h := T2h Xor Ah; T2l := T2l Xor Al;
    Add64(T2h, T2l, (V[0] And V[2]) Xor (V[0] And V[4]) Xor (V[2] And V[4]),
                    (V[1] And V[3]) Xor (V[1] And V[5]) Xor (V[3] And V[5]));
    V[14] := V[12]; V[15] := V[13];
    V[12] := V[10]; V[13] := V[11];
    V[10] := V[8]; V[11] := V[9];
    V[8] := V[6]; V[9] := V[7];
    Add64(V[8], V[9], Th, Tl);
    V[6] := V[4]; V[7] := V[5];
    V[4] := V[2]; V[5] := V[3];
    V[2] := V[0]; V[3] := V[1];
    V[0] := Th; V[1] := Tl;
    Add64(V[0], V[1], T2h, T2l);
  End;
  For I := 0 To 7 Do Add64(C.H[I * 2], C.H[I * 2 + 1], V[I * 2], V[I * 2 + 1]);
End;

Procedure Sha5Init(Var C : TSha5);
Var K : LongInt;
Begin
  For K := 0 To 15 Do C.H[K] := Sha512Iv[K];
  C.N := 0; C.T := 0;
End;

Procedure Sha5Upd(Var C : TSha5; P : PBytes; N : LongInt);
Var K, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    M := MinI(128 - C.N, N - K);
    Move(P^[K], C.B[C.N], M);
    C.N := C.N + M; K := K + M;
    If C.N = 128 Then
    Begin
      Sha5Block(C);
      C.N := 0;
    End;
  End;
  C.T := C.T + N;
End;

Procedure Sha5Final(Var C : TSha5; Var Out_ : TB64);
Var K, L : LongInt;
Begin
  L := C.T;
  C.B[C.N] := $80; Inc(C.N);
  If C.N > 112 Then
  Begin
    While C.N < 128 Do
    Begin
      C.B[C.N] := 0; Inc(C.N);
    End;
    Sha5Block(C);
    C.N := 0;
  End;
  While C.N < 128 Do
  Begin
    C.B[C.N] := 0; Inc(C.N);
  End;
  S32B(@C.B, 120, Sr(L, 29)); S32B(@C.B, 124, L Shl 3);
  Sha5Block(C);
  For K := 0 To 15 Do S32B(@Out_, K * 4, C.H[K]);
  FillChar(C, SizeOf(C), 0);
End;

Procedure Sha512(P : PBytes; N : LongInt; Var Out_ : TB64);
Var C : TSha5;
Begin
  Sha5Init(C);
  Sha5Upd(C, P, N);
  Sha5Final(C, Out_);
End;

{ --- AES-256 (tables de 32 bits ; chiffrement et dechiffrement) --- }

Function GMul(A, B : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := 0;
  While B <> 0 Do
  Begin
    If (B And 1) <> 0 Then R := R Xor A;
    A := A Shl 1;
    If (A And $100) <> 0 Then A := A Xor $11B;
    B := B Shr 1;
  End;
  GMul := R And 255;
End;

Procedure AesInitTables;
Var I, S, V : LongInt;
Begin
  If AesReady Then Exit;
  For I := 0 To 255 Do InvSBox[SBox[I]] := I;
  For I := 0 To 255 Do
  Begin
    S := SBox[I];
    V := (GMul(S, 2) Shl 24) Or (S Shl 16) Or (S Shl 8) Or GMul(S, 3);
    Te0[I] := V; Te1[I] := Ror(V, 8); Te2[I] := Ror(V, 16); Te3[I] := Ror(V, 24);
    S := InvSBox[I];
    V := (GMul(S, 14) Shl 24) Or (GMul(S, 9) Shl 16) Or (GMul(S, 13) Shl 8) Or GMul(S, 11);
    Td0[I] := V; Td1[I] := Ror(V, 8); Td2[I] := Ror(V, 16); Td3[I] := Ror(V, 24);
  End;
  AesReady := True;
End;

Function SubW(W : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  V := SBox[(W Shr 24) And 255];
  V := (V Shl 24) Or (SBox[(W Shr 16) And 255] Shl 16) Or (SBox[(W Shr 8) And 255] Shl 8) Or SBox[W And 255];
  SubW := V;
End;

{ cle de 32 octets : 14 tours }
Procedure AesKey(Var A : TAes; K : PBytes);
Var I, T, Rc, R, J : LongInt;
Begin
  AesInitTables;
  For I := 0 To 7 Do A.Ek[I] := G32B(K, I * 4);
  Rc := 1;
  For I := 8 To 59 Do
  Begin
    T := A.Ek[I - 1];
    If (I Mod 8) = 0 Then
    Begin
      T := SubW(Rol(T, 8)) Xor (Rc Shl 24);
      Rc := GMul(Rc, 2);
    End
    Else If (I Mod 8) = 4 Then T := SubW(T);
    A.Ek[I] := A.Ek[I - 8] Xor T;
  End;
  { cles du dechiffrement : ordre inverse, InvMixColumns aux tours 1..13 }
  For R := 0 To 14 Do
    For J := 0 To 3 Do A.Dk[R * 4 + J] := A.Ek[(14 - R) * 4 + J];
  For R := 1 To 13 Do
    For J := 0 To 3 Do
    Begin
      T := A.Dk[R * 4 + J];
      A.Dk[R * 4 + J] := Td0[SBox[Sr(T, 24) And 255]] Xor Td1[SBox[Sr(T, 16) And 255]] Xor
                         Td2[SBox[Sr(T, 8) And 255]] Xor Td3[SBox[T And 255]];
    End;
End;

Procedure AesEnc(Var A : TAes; P : PBytes);
Var S0, S1, S2, S3, T0, T1, T2, T3, R, K : LongInt;
Begin
  S0 := G32B(P, 0) Xor A.Ek[0]; S1 := G32B(P, 4) Xor A.Ek[1];
  S2 := G32B(P, 8) Xor A.Ek[2]; S3 := G32B(P, 12) Xor A.Ek[3];
  K := 4;
  For R := 1 To 13 Do
  Begin
    T0 := Te0[(S0 Shr 24) And 255] Xor Te1[(S1 Shr 16) And 255] Xor Te2[(S2 Shr 8) And 255] Xor Te3[S3 And 255] Xor A.Ek[K];
    T1 := Te0[(S1 Shr 24) And 255] Xor Te1[(S2 Shr 16) And 255] Xor Te2[(S3 Shr 8) And 255] Xor Te3[S0 And 255] Xor A.Ek[K + 1];
    T2 := Te0[(S2 Shr 24) And 255] Xor Te1[(S3 Shr 16) And 255] Xor Te2[(S0 Shr 8) And 255] Xor Te3[S1 And 255] Xor A.Ek[K + 2];
    T3 := Te0[(S3 Shr 24) And 255] Xor Te1[(S0 Shr 16) And 255] Xor Te2[(S1 Shr 8) And 255] Xor Te3[S2 And 255] Xor A.Ek[K + 3];
    S0 := T0; S1 := T1; S2 := T2; S3 := T3;
    K := K + 4;
  End;
  T0 := (SBox[(S0 Shr 24) And 255] Shl 24) Or (SBox[(S1 Shr 16) And 255] Shl 16) Or (SBox[(S2 Shr 8) And 255] Shl 8) Or SBox[S3 And 255];
  T1 := (SBox[(S1 Shr 24) And 255] Shl 24) Or (SBox[(S2 Shr 16) And 255] Shl 16) Or (SBox[(S3 Shr 8) And 255] Shl 8) Or SBox[S0 And 255];
  T2 := (SBox[(S2 Shr 24) And 255] Shl 24) Or (SBox[(S3 Shr 16) And 255] Shl 16) Or (SBox[(S0 Shr 8) And 255] Shl 8) Or SBox[S1 And 255];
  T3 := (SBox[(S3 Shr 24) And 255] Shl 24) Or (SBox[(S0 Shr 16) And 255] Shl 16) Or (SBox[(S1 Shr 8) And 255] Shl 8) Or SBox[S2 And 255];
  S32B(P, 0, T0 Xor A.Ek[56]); S32B(P, 4, T1 Xor A.Ek[57]);
  S32B(P, 8, T2 Xor A.Ek[58]); S32B(P, 12, T3 Xor A.Ek[59]);
End;

Procedure AesDec(Var A : TAes; P : PBytes);
Var S0, S1, S2, S3, T0, T1, T2, T3, R, K : LongInt;
Begin
  S0 := G32B(P, 0) Xor A.Dk[0]; S1 := G32B(P, 4) Xor A.Dk[1];
  S2 := G32B(P, 8) Xor A.Dk[2]; S3 := G32B(P, 12) Xor A.Dk[3];
  K := 4;
  For R := 1 To 13 Do
  Begin
    T0 := Td0[(S0 Shr 24) And 255] Xor Td1[(S3 Shr 16) And 255] Xor Td2[(S2 Shr 8) And 255] Xor Td3[S1 And 255] Xor A.Dk[K];
    T1 := Td0[(S1 Shr 24) And 255] Xor Td1[(S0 Shr 16) And 255] Xor Td2[(S3 Shr 8) And 255] Xor Td3[S2 And 255] Xor A.Dk[K + 1];
    T2 := Td0[(S2 Shr 24) And 255] Xor Td1[(S1 Shr 16) And 255] Xor Td2[(S0 Shr 8) And 255] Xor Td3[S3 And 255] Xor A.Dk[K + 2];
    T3 := Td0[(S3 Shr 24) And 255] Xor Td1[(S2 Shr 16) And 255] Xor Td2[(S1 Shr 8) And 255] Xor Td3[S0 And 255] Xor A.Dk[K + 3];
    S0 := T0; S1 := T1; S2 := T2; S3 := T3;
    K := K + 4;
  End;
  T0 := (InvSBox[(S0 Shr 24) And 255] Shl 24) Or (InvSBox[(S3 Shr 16) And 255] Shl 16) Or (InvSBox[(S2 Shr 8) And 255] Shl 8) Or InvSBox[S1 And 255];
  T1 := (InvSBox[(S1 Shr 24) And 255] Shl 24) Or (InvSBox[(S0 Shr 16) And 255] Shl 16) Or (InvSBox[(S3 Shr 8) And 255] Shl 8) Or InvSBox[S2 And 255];
  T2 := (InvSBox[(S2 Shr 24) And 255] Shl 24) Or (InvSBox[(S1 Shr 16) And 255] Shl 16) Or (InvSBox[(S0 Shr 8) And 255] Shl 8) Or InvSBox[S3 And 255];
  T3 := (InvSBox[(S3 Shr 24) And 255] Shl 24) Or (InvSBox[(S2 Shr 16) And 255] Shl 16) Or (InvSBox[(S1 Shr 8) And 255] Shl 8) Or InvSBox[S0 And 255];
  S32B(P, 0, T0 Xor A.Dk[56]); S32B(P, 4, T1 Xor A.Dk[57]);
  S32B(P, 8, T2 Xor A.Dk[58]); S32B(P, 12, T3 Xor A.Dk[59]);
End;

{ --- ChaCha20 (RFC 8439) et Salsa20 --- }

Procedure ChaQr(Var X : T16L; A, B, C, D : LongInt);
Begin
  X[A] := X[A] + X[B]; X[D] := Rol(X[D] Xor X[A], 16);
  X[C] := X[C] + X[D]; X[B] := Rol(X[B] Xor X[C], 12);
  X[A] := X[A] + X[B]; X[D] := Rol(X[D] Xor X[A], 8);
  X[C] := X[C] + X[D]; X[B] := Rol(X[B] Xor X[C], 7);
End;

Procedure ChaBlock(Var S : TStream);
Var X0, X1, X2, X3, X4, X5, X6, X7, X8, X9, X10, X11, X12, X13, X14, X15, I : LongInt;
    X : T16L;
Begin
  { les 16 mots dans des variables locales (au lieu d'un tableau passe a
    ChaQr) ; les rotations sont ecrites en ligne : meme resultat }
  X0 := S.St[0]; X1 := S.St[1]; X2 := S.St[2]; X3 := S.St[3];
  X4 := S.St[4]; X5 := S.St[5]; X6 := S.St[6]; X7 := S.St[7];
  X8 := S.St[8]; X9 := S.St[9]; X10 := S.St[10]; X11 := S.St[11];
  X12 := S.St[12]; X13 := S.St[13]; X14 := S.St[14]; X15 := S.St[15];
  For I := 1 To 10 Do
  Begin
    X0 := X0 + X4; X12 := X12 Xor X0; X12 := ((X12 Shl 16) Or ((X12 Shr 16) And $FFFF));
    X8 := X8 + X12; X4 := X4 Xor X8; X4 := ((X4 Shl 12) Or ((X4 Shr 20) And $FFF));
    X0 := X0 + X4; X12 := X12 Xor X0; X12 := ((X12 Shl 8) Or ((X12 Shr 24) And $FF));
    X8 := X8 + X12; X4 := X4 Xor X8; X4 := ((X4 Shl 7) Or ((X4 Shr 25) And $7F));
    X1 := X1 + X5; X13 := X13 Xor X1; X13 := ((X13 Shl 16) Or ((X13 Shr 16) And $FFFF));
    X9 := X9 + X13; X5 := X5 Xor X9; X5 := ((X5 Shl 12) Or ((X5 Shr 20) And $FFF));
    X1 := X1 + X5; X13 := X13 Xor X1; X13 := ((X13 Shl 8) Or ((X13 Shr 24) And $FF));
    X9 := X9 + X13; X5 := X5 Xor X9; X5 := ((X5 Shl 7) Or ((X5 Shr 25) And $7F));
    X2 := X2 + X6; X14 := X14 Xor X2; X14 := ((X14 Shl 16) Or ((X14 Shr 16) And $FFFF));
    X10 := X10 + X14; X6 := X6 Xor X10; X6 := ((X6 Shl 12) Or ((X6 Shr 20) And $FFF));
    X2 := X2 + X6; X14 := X14 Xor X2; X14 := ((X14 Shl 8) Or ((X14 Shr 24) And $FF));
    X10 := X10 + X14; X6 := X6 Xor X10; X6 := ((X6 Shl 7) Or ((X6 Shr 25) And $7F));
    X3 := X3 + X7; X15 := X15 Xor X3; X15 := ((X15 Shl 16) Or ((X15 Shr 16) And $FFFF));
    X11 := X11 + X15; X7 := X7 Xor X11; X7 := ((X7 Shl 12) Or ((X7 Shr 20) And $FFF));
    X3 := X3 + X7; X15 := X15 Xor X3; X15 := ((X15 Shl 8) Or ((X15 Shr 24) And $FF));
    X11 := X11 + X15; X7 := X7 Xor X11; X7 := ((X7 Shl 7) Or ((X7 Shr 25) And $7F));
    X0 := X0 + X5; X15 := X15 Xor X0; X15 := ((X15 Shl 16) Or ((X15 Shr 16) And $FFFF));
    X10 := X10 + X15; X5 := X5 Xor X10; X5 := ((X5 Shl 12) Or ((X5 Shr 20) And $FFF));
    X0 := X0 + X5; X15 := X15 Xor X0; X15 := ((X15 Shl 8) Or ((X15 Shr 24) And $FF));
    X10 := X10 + X15; X5 := X5 Xor X10; X5 := ((X5 Shl 7) Or ((X5 Shr 25) And $7F));
    X1 := X1 + X6; X12 := X12 Xor X1; X12 := ((X12 Shl 16) Or ((X12 Shr 16) And $FFFF));
    X11 := X11 + X12; X6 := X6 Xor X11; X6 := ((X6 Shl 12) Or ((X6 Shr 20) And $FFF));
    X1 := X1 + X6; X12 := X12 Xor X1; X12 := ((X12 Shl 8) Or ((X12 Shr 24) And $FF));
    X11 := X11 + X12; X6 := X6 Xor X11; X6 := ((X6 Shl 7) Or ((X6 Shr 25) And $7F));
    X2 := X2 + X7; X13 := X13 Xor X2; X13 := ((X13 Shl 16) Or ((X13 Shr 16) And $FFFF));
    X8 := X8 + X13; X7 := X7 Xor X8; X7 := ((X7 Shl 12) Or ((X7 Shr 20) And $FFF));
    X2 := X2 + X7; X13 := X13 Xor X2; X13 := ((X13 Shl 8) Or ((X13 Shr 24) And $FF));
    X8 := X8 + X13; X7 := X7 Xor X8; X7 := ((X7 Shl 7) Or ((X7 Shr 25) And $7F));
    X3 := X3 + X4; X14 := X14 Xor X3; X14 := ((X14 Shl 16) Or ((X14 Shr 16) And $FFFF));
    X9 := X9 + X14; X4 := X4 Xor X9; X4 := ((X4 Shl 12) Or ((X4 Shr 20) And $FFF));
    X3 := X3 + X4; X14 := X14 Xor X3; X14 := ((X14 Shl 8) Or ((X14 Shr 24) And $FF));
    X9 := X9 + X14; X4 := X4 Xor X9; X4 := ((X4 Shl 7) Or ((X4 Shr 25) And $7F));
  End;
  X[0] := X0; X[1] := X1; X[2] := X2; X[3] := X3; X[4] := X4; X[5] := X5; X[6] := X6; X[7] := X7;
  X[8] := X8; X[9] := X9; X[10] := X10; X[11] := X11; X[12] := X12; X[13] := X13; X[14] := X14; X[15] := X15;
  For I := 0 To 15 Do S32(@S.Ks, I * 4, X[I] + S.St[I]);
  S.St[12] := S.St[12] + 1;
  If S.St[12] = 0 Then S.St[13] := S.St[13] + 1;
  S.Pos := 0;
End;

Procedure SalsaBlock(Var S : TStream);
Var X0, X1, X2, X3, X4, X5, X6, X7, X8, X9, X10, X11, X12, X13, X14, X15, I, T : LongInt;
    X : Array[0..15] Of LongInt;
Begin
  { comme ChaBlock : variables locales et rotations en ligne }
  X0 := S.St[0]; X1 := S.St[1]; X2 := S.St[2]; X3 := S.St[3];
  X4 := S.St[4]; X5 := S.St[5]; X6 := S.St[6]; X7 := S.St[7];
  X8 := S.St[8]; X9 := S.St[9]; X10 := S.St[10]; X11 := S.St[11];
  X12 := S.St[12]; X13 := S.St[13]; X14 := S.St[14]; X15 := S.St[15];
  For I := 1 To 10 Do
  Begin
    T := X0 + X12; X4 := X4 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X4 + X0; X8 := X8 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X8 + X4; X12 := X12 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X12 + X8; X0 := X0 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X5 + X1; X9 := X9 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X9 + X5; X13 := X13 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X13 + X9; X1 := X1 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X1 + X13; X5 := X5 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X10 + X6; X14 := X14 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X14 + X10; X2 := X2 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X2 + X14; X6 := X6 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X6 + X2; X10 := X10 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X15 + X11; X3 := X3 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X3 + X15; X7 := X7 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X7 + X3; X11 := X11 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X11 + X7; X15 := X15 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X0 + X3; X1 := X1 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X1 + X0; X2 := X2 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X2 + X1; X3 := X3 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X3 + X2; X0 := X0 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X5 + X4; X6 := X6 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X6 + X5; X7 := X7 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X7 + X6; X4 := X4 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X4 + X7; X5 := X5 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X10 + X9; X11 := X11 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X11 + X10; X8 := X8 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X8 + X11; X9 := X9 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X9 + X8; X10 := X10 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
    T := X15 + X14; X12 := X12 Xor ((T Shl 7) Or ((T Shr 25) And $7F));
    T := X12 + X15; X13 := X13 Xor ((T Shl 9) Or ((T Shr 23) And $1FF));
    T := X13 + X12; X14 := X14 Xor ((T Shl 13) Or ((T Shr 19) And $1FFF));
    T := X14 + X13; X15 := X15 Xor ((T Shl 18) Or ((T Shr 14) And $3FFFF));
  End;
  X[0] := X0; X[1] := X1; X[2] := X2; X[3] := X3; X[4] := X4; X[5] := X5; X[6] := X6; X[7] := X7;
  X[8] := X8; X[9] := X9; X[10] := X10; X[11] := X11; X[12] := X12; X[13] := X13; X[14] := X14; X[15] := X15;
  For I := 0 To 15 Do S32(@S.Ks, I * 4, X[I] + S.St[I]);
  S.St[8] := S.St[8] + 1;
  If S.St[8] = 0 Then S.St[9] := S.St[9] + 1;
  S.Pos := 0;
End;

{ ChaCha20 : cle de 32 octets, nonce de 12 octets, compteur initial }
Procedure ChaInit(Var S : TStream; Key, Nonce : PBytes; Ctr : LongInt);
Var I : LongInt;
Begin
  S.Kind := 3;
  S.St[0] := $61707865; S.St[1] := $3320646E; S.St[2] := $79622D32; S.St[3] := $6B206574;
  For I := 0 To 7 Do S.St[4 + I] := G32(Key, I * 4);
  S.St[12] := Ctr;
  For I := 0 To 2 Do S.St[13 + I] := G32(Nonce, I * 4);
  S.Pos := 64;
End;

{ Salsa20 : cle de 32 octets, nonce de 8 octets }
Procedure SalsaInit(Var S : TStream; Key, Nonce : PBytes);
Var I : LongInt;
Begin
  S.Kind := 2;
  S.St[0] := $61707865; S.St[5] := $3320646E; S.St[10] := $79622D32; S.St[15] := $6B206574;
  For I := 0 To 3 Do S.St[1 + I] := G32(Key, I * 4);
  For I := 0 To 3 Do S.St[11 + I] := G32(Key, 16 + I * 4);
  S.St[6] := G32(Nonce, 0); S.St[7] := G32(Nonce, 4);
  S.St[8] := 0; S.St[9] := 0;
  S.Pos := 64;
End;

Procedure StreamXor(Var S : TStream; P : PBytes; N : LongInt);
Var K, M, J, Q : LongInt;
    Pl, Kl : PLongs;
Begin
  If S.Kind = 0 Then Exit;
  { par morceaux : le reste du bloc courant d'un coup, un bloc entier de
    64 octets par mots de 32 bits (le Xor ne depend pas du decoupage) }
  K := 0;
  While K < N Do
  Begin
    If S.Pos >= 64 Then
    Begin
      If S.Kind = 3 Then ChaBlock(S) Else SalsaBlock(S);
    End;
    Q := S.Pos;
    M := 64 - Q;
    If M > N - K Then M := N - K;
    If M = 64 Then
    Begin
      Pl := PLongs(@P^[K]); Kl := PLongs(@S.Ks);
      For J := 0 To 15 Do Pl^[J] := Pl^[J] Xor Kl^[J];
    End
    Else
      For J := 0 To M - 1 Do P^[K + J] := P^[K + J] Xor S.Ks[Q + J];
    S.Pos := Q + M;
    K := K + M;
  End;
End;

{ --- aleas : generateur ChaCha20 nourri d'entropie (TSC, horloge,
  /dev/urandom sous Linux) ; la cle est renouvelee a chaque appel --- }

Var
  RndPool : TB32;
  RndCnt : LongInt;
  RndExtra : LongInt;       { entropie ajoutee par l'interface (souris, touches) }

{$IFDEF OS2PC}
Function Rdtsc : LongInt;
Var V : LongInt;
Begin
  V := 0;
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  Rdtsc := V;
End;
{$ENDIF}

Procedure RandStir;
Var C : TSha;
    V, I : LongInt;
    Tmp : Array[0..63] Of Byte;
{$IFNDEF OS2PC}
    F : File;
    Got : LongInt;
{$ENDIF}
Begin
  ShaInit(C);
  ShaUpd(C, @RndPool, 32);
  FillChar(Tmp, 64, 0);
{$IFDEF OS2PC}
  For I := 0 To 7 Do
  Begin
    V := Rdtsc;
    S32(@Tmp, I * 4, V);
  End;
  S32(@Tmp, 32, KTicks);
  Dummy := DosGetDateTime(LongInt(@Tmp) + 36);
{$ELSE}
  Assign(F, '/dev/urandom');
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult = 0 Then
  Begin
    BlockRead(F, Tmp, 48, Got);
    Close(F);
  End;
  V := MsNow;
  S32(@Tmp, 48, V);
  I := 0;
{$ENDIF}
  Inc(RndCnt);
  S32(@Tmp, 52, RndCnt);
  S32(@Tmp, 56, RndExtra);
  ShaUpd(C, @Tmp, 64);
  ShaFinal(C, RndPool);
  FillChar(Tmp, 64, 0);
End;

Procedure RandBytes(P : PBytes; N : LongInt);
Var S : TStream;
    Nn : Array[0..11] Of Byte;
    K : TB32;
Begin
  RandStir;
  FillChar(Nn, 12, 0);
  S32(@Nn, 0, RndCnt);
  ChaInit(S, @RndPool, @Nn, 0);
  FillChar(P^[0], N, 0);
  StreamXor(S, P, N);
  { nouvelle cle du reservoir }
  FillChar(K, 32, 0);
  StreamXor(S, @K, 32);
  RndPool := K;
  FillChar(S, SizeOf(S), 0);
  FillChar(K, 32, 0);
End;

Function RandInt(N : LongInt) : LongInt;
Var B : Array[0..3] Of Byte;
    V, Lim : LongInt;
Begin
  { sans biais : rejet au-dela du plus grand multiple de N (sur 31 bits) }
  If N <= 1 Then
  Begin
    RandInt := 0;
    Exit;
  End;
  Lim := $7FFFFFFF - ($7FFFFFFF Mod N);
  Repeat
    RandBytes(@B, 4);
    V := G32(@B, 0) And $7FFFFFFF;
  Until V < Lim;
  RandInt := V Mod N;
End;

{ --- Twofish (cle de 256 bits) : les permutations q0 et q1 sont
  construites a partir de leurs tables de 4 bits ; les S-boites
  dependantes de la cle sont pre-calculees avec la matrice MDS --- }

Const
  TfT : Array[0..127] Of Byte = (
    { q0 : t0, t1, t2, t3 }
    $8, $1, $7, $D, $6, $F, $3, $2, $0, $B, $5, $9, $E, $C, $A, $4,
    $E, $C, $B, $8, $1, $2, $3, $5, $F, $4, $A, $6, $7, $0, $9, $D,
    $B, $A, $5, $E, $6, $D, $9, $0, $C, $8, $F, $3, $2, $4, $7, $1,
    $D, $7, $F, $4, $1, $2, $6, $E, $9, $B, $3, $0, $8, $5, $C, $A,
    { q1 : t0, t1, t2, t3 }
    $2, $8, $B, $D, $F, $7, $6, $E, $3, $1, $9, $4, $0, $A, $C, $5,
    $1, $E, $2, $B, $4, $C, $3, $7, $6, $D, $A, $5, $F, $9, $0, $8,
    $4, $C, $7, $5, $1, $6, $9, $A, $0, $E, $D, $8, $2, $B, $3, $F,
    $B, $9, $5, $1, $C, $3, $D, $E, $6, $4, $7, $F, $2, $0, $8, $A);
  TfMds : Array[0..15] Of Byte = ($01, $EF, $5B, $5B, $5B, $EF, $EF, $01, $EF, $5B, $01, $EF, $EF, $01, $EF, $5B);
  TfRs : Array[0..31] Of Byte = ($01, $A4, $55, $87, $5A, $58, $DB, $9E, $A4, $56, $82, $F3, $1E, $C6, $68, $E5,
    $02, $A1, $FC, $C1, $47, $AE, $3D, $19, $A4, $55, $87, $5A, $58, $DB, $9E, $03);

Type
  T4L = Array[0..3] Of LongInt;
  TTwofish = Record
    K : Array[0..39] Of LongInt;
    SB : Array[0..1023] Of LongInt;   { 4 tables de 256 mots (g = MDS . s-boites) }
  End;

Var
  TfQ : Array[0..511] Of Byte;        { q0 (0..255) et q1 (256..511) }
  TfReady : Boolean;

Function TfGf(A, B, Poly : LongInt) : LongInt; Register;
Var R : LongInt;
Begin
  R := 0;
  While B <> 0 Do
  Begin
    If (B And 1) <> 0 Then R := R Xor A;
    A := A Shl 1;
    If (A And $100) <> 0 Then A := A Xor Poly;
    B := B Shr 1;
  End;
  TfGf := R And 255;
End;

Function TfQCalc(Q, X : LongInt) : LongInt; Register;
Var A, B, T : LongInt;
Begin
  T := Q * 64;
  A := X Shr 4; B := X And 15;
  A := A Xor B; B := ((Sr(X, 4) Xor ((B Shr 1) Or ((B And 1) Shl 3))) Xor ((8 * Sr(X, 4)) And 15)) And 15;
  A := TfT[T + A]; B := TfT[T + 16 + B];
  X := (A Shl 4) Or B;
  A := X Shr 4; B := X And 15;
  A := A Xor B; B := ((Sr(X, 4) Xor ((B Shr 1) Or ((B And 1) Shl 3))) Xor ((8 * Sr(X, 4)) And 15)) And 15;
  A := TfT[T + 32 + A]; B := TfT[T + 48 + B];
  TfQCalc := (B Shl 4) Or A;
End;

Procedure TfInit;
Var I : LongInt;
Begin
  If TfReady Then Exit;
  For I := 0 To 255 Do
  Begin
    TfQ[I] := TfQCalc(0, I);
    TfQ[256 + I] := TfQCalc(1, I);
  End;
  TfReady := True;
End;

{ mot de la colonne J de la matrice MDS multipliee par l'octet Y }
Function TfMdsCol(J, Y : LongInt) : LongInt; Register;
Var V : LongInt;
Begin
  V := TfGf(TfMds[J], Y, $169) Or (TfGf(TfMds[4 + J], Y, $169) Shl 8) Or
       (TfGf(TfMds[8 + J], Y, $169) Shl 16);
  V := V Or (TfGf(TfMds[12 + J], Y, $169) Shl 24);
  TfMdsCol := V;
End;

{ fonction h pour k = 4 : L = 4 mots (L0..L3) }
Function TfH(X : LongInt; Var L : T4L) : LongInt;
Var Y0, Y1, Y2, Y3 : LongInt;
Begin
  Y0 := X And 255; Y1 := Sr(X, 8) And 255; Y2 := Sr(X, 16) And 255; Y3 := Sr(X, 24) And 255;
  Y0 := TfQ[256 + Y0] Xor (L[3] And 255); Y1 := TfQ[Y1] Xor (Sr(L[3], 8) And 255);
  Y2 := TfQ[Y2] Xor (Sr(L[3], 16) And 255); Y3 := TfQ[256 + Y3] Xor (Sr(L[3], 24) And 255);
  Y0 := TfQ[256 + Y0] Xor (L[2] And 255); Y1 := TfQ[256 + Y1] Xor (Sr(L[2], 8) And 255);
  Y2 := TfQ[Y2] Xor (Sr(L[2], 16) And 255); Y3 := TfQ[Y3] Xor (Sr(L[2], 24) And 255);
  Y0 := TfQ[256 + TfQ[TfQ[Y0] Xor (L[1] And 255)] Xor (L[0] And 255)];
  Y1 := TfQ[TfQ[TfQ[256 + Y1] Xor (Sr(L[1], 8) And 255)] Xor (Sr(L[0], 8) And 255)];
  Y2 := TfQ[256 + TfQ[256 + TfQ[Y2] Xor (Sr(L[1], 16) And 255)] Xor (Sr(L[0], 16) And 255)];
  Y3 := TfQ[TfQ[256 + TfQ[256 + Y3] Xor (Sr(L[1], 24) And 255)] Xor (Sr(L[0], 24) And 255)];
  TfH := TfMdsCol(0, Y0) Xor TfMdsCol(1, Y1) Xor TfMdsCol(2, Y2) Xor TfMdsCol(3, Y3);
End;

Procedure TfKey(Var T : TTwofish; Key : PBytes);
Var Me, Mo, S : T4L;
    I, J, A, B, V : LongInt;
    L : T4L;
Begin
  TfInit;
  For I := 0 To 3 Do
  Begin
    Me[I] := G32(Key, I * 8); Mo[I] := G32(Key, I * 8 + 4);
  End;
  { S = RS . m, dans l'ordre inverse (S3, S2, S1, S0) pour g }
  For I := 0 To 3 Do
  Begin
    V := 0;
    For J := 0 To 3 Do
    Begin
      A := 0;
      For B := 0 To 7 Do A := A Xor TfGf(TfRs[J * 8 + B], Key^[I * 8 + B], $14D);
      V := V Or (A Shl (8 * J));
    End;
    S[3 - I] := V;
  End;
  For I := 0 To 19 Do
  Begin
    A := TfH(I * 2 * $01010101, Me);
    B := Rol(TfH((I * 2 + 1) * $01010101, Mo), 8);
    T.K[I * 2] := A + B;
    V := A + B + B;
    T.K[I * 2 + 1] := Rol(V, 9);
  End;
  { tables de g : SB[j][x] = colonne j de MDS . s-boite j (x) }
  For I := 0 To 3 Do L[I] := S[I];
  For I := 0 To 255 Do
  Begin
    A := TfQ[256 + TfQ[TfQ[TfQ[256 + TfQ[256 + I] Xor (L[3] And 255)] Xor (L[2] And 255)] Xor (L[1] And 255)] Xor (L[0] And 255)];
    T.SB[I] := TfMdsCol(0, A);
    A := TfQ[TfQ[TfQ[256 + TfQ[256 + TfQ[I] Xor (Sr(L[3], 8) And 255)] Xor (Sr(L[2], 8) And 255)] Xor (Sr(L[1], 8) And 255)] Xor (Sr(L[0], 8) And 255)];
    T.SB[256 + I] := TfMdsCol(1, A);
    A := TfQ[256 + TfQ[256 + TfQ[TfQ[TfQ[I] Xor (Sr(L[3], 16) And 255)] Xor (Sr(L[2], 16) And 255)] Xor (Sr(L[1], 16) And 255)] Xor (Sr(L[0], 16) And 255)];
    T.SB[512 + I] := TfMdsCol(2, A);
    A := TfQ[TfQ[256 + TfQ[256 + TfQ[TfQ[256 + I] Xor (Sr(L[3], 24) And 255)] Xor (Sr(L[2], 24) And 255)] Xor (Sr(L[1], 24) And 255)] Xor (Sr(L[0], 24) And 255)];
    T.SB[768 + I] := TfMdsCol(3, A);
  End;
End;

Function TfG(Var T : TTwofish; X : LongInt) : LongInt; Register;
Begin
  TfG := T.SB[X And 255] Xor T.SB[256 + ((X Shr 8) And 255)] Xor T.SB[512 + ((X Shr 16) And 255)] Xor
         T.SB[768 + ((X Shr 24) And 255)];
End;

Procedure TfEnc(Var T : TTwofish; P : PBytes);
Var R0, R1, R2, R3, T0, T1, R, F : LongInt;
Begin
  R0 := G32(P, 0) Xor T.K[0]; R1 := G32(P, 4) Xor T.K[1];
  R2 := G32(P, 8) Xor T.K[2]; R3 := G32(P, 12) Xor T.K[3];
  R := 0;
  While R < 16 Do
  Begin
    T0 := TfG(T, R0); T1 := TfG(T, ((R1 Shl 8) Or ((R1 Shr 24) And $FF)));
    F := T0 + T1 + T.K[2 * R + 8];
    R2 := (((R2 Xor F) Shr 1) And $7FFFFFFF) Or ((R2 Xor F) Shl 31);
    F := T0 + T1 + T1 + T.K[2 * R + 9];
    R3 := ((R3 Shl 1) Or ((R3 Shr 31) And $1)) Xor F;
    T0 := TfG(T, R2); T1 := TfG(T, ((R3 Shl 8) Or ((R3 Shr 24) And $FF)));
    F := T0 + T1 + T.K[2 * R + 10];
    R0 := (((R0 Xor F) Shr 1) And $7FFFFFFF) Or ((R0 Xor F) Shl 31);
    F := T0 + T1 + T1 + T.K[2 * R + 11];
    R1 := ((R1 Shl 1) Or ((R1 Shr 31) And $1)) Xor F;
    R := R + 2;
  End;
  S32(P, 0, R2 Xor T.K[4]); S32(P, 4, R3 Xor T.K[5]);
  S32(P, 8, R0 Xor T.K[6]); S32(P, 12, R1 Xor T.K[7]);
End;

Procedure TfDec(Var T : TTwofish; P : PBytes);
Var R0, R1, R2, R3, T0, T1, R, F : LongInt;
Begin
  R2 := G32(P, 0) Xor T.K[4]; R3 := G32(P, 4) Xor T.K[5];
  R0 := G32(P, 8) Xor T.K[6]; R1 := G32(P, 12) Xor T.K[7];
  R := 14;
  While R >= 0 Do
  Begin
    T0 := TfG(T, R2); T1 := TfG(T, ((R3 Shl 8) Or ((R3 Shr 24) And $FF)));
    F := T0 + T1 + T1 + T.K[2 * R + 11];
    R1 := (((R1 Xor F) Shr 1) And $7FFFFFFF) Or ((R1 Xor F) Shl 31);
    F := T0 + T1 + T.K[2 * R + 10];
    R0 := ((R0 Shl 1) Or ((R0 Shr 31) And $1)) Xor F;
    T0 := TfG(T, R0); T1 := TfG(T, ((R1 Shl 8) Or ((R1 Shr 24) And $FF)));
    F := T0 + T1 + T1 + T.K[2 * R + 9];
    R3 := (((R3 Xor F) Shr 1) And $7FFFFFFF) Or ((R3 Xor F) Shl 31);
    F := T0 + T1 + T.K[2 * R + 8];
    R2 := ((R2 Shl 1) Or ((R2 Shr 31) And $1)) Xor F;
    R := R - 2;
  End;
  S32(P, 0, R0 Xor T.K[0]); S32(P, 4, R1 Xor T.K[1]);
  S32(P, 8, R2 Xor T.K[2]); S32(P, 12, R3 Xor T.K[3]);
End;

{ --- chiffrement par blocs en mode CBC (AES-256 ou Twofish), bourrage
  PKCS#7 --- }

Const
  ciAes = 1; ciChaCha = 2; ciTwofish = 3;

Var
  CbAes : TAes;
  CbTf : TTwofish;

Procedure CbKey(Ci : LongInt; Key : PBytes);
Begin
  If Ci = ciTwofish Then TfKey(CbTf, Key) Else AesKey(CbAes, Key);
End;

Procedure CbEncBlk(Ci : LongInt; P : PBytes);
Begin
  If Ci = ciTwofish Then TfEnc(CbTf, P) Else AesEnc(CbAes, P);
End;

Procedure CbDecBlk(Ci : LongInt; P : PBytes);
Begin
  If Ci = ciTwofish Then TfDec(CbTf, P) Else AesDec(CbAes, P);
End;

{ dechiffre B (en place) ; rend False si le bourrage est faux }
Function CbcDecrypt(Ci : LongInt; Key, Iv : PBytes; Var B : TBuf) : Boolean;
Var Prev, Cur : TB16;
    K, J, Pad : LongInt;
Begin
  CbcDecrypt := False;
  If (B.N = 0) Or ((B.N Mod 16) <> 0) Then Exit;
  CbKey(Ci, Key);
  Move(Iv^[0], Prev, 16);
  K := 0;
  While K < B.N Do
  Begin
    Move(B.P^[K], Cur, 16);
    CbDecBlk(Ci, @B.P^[K]);
    For J := 0 To 15 Do B.P^[K + J] := B.P^[K + J] Xor Prev[J];
    Prev := Cur;
    K := K + 16;
  End;
  Pad := B.P^[B.N - 1];
  If (Pad < 1) Or (Pad > 16) Then Exit;
  For J := 1 To Pad Do
    If B.P^[B.N - J] <> Pad Then Exit;
  B.N := B.N - Pad;
  CbcDecrypt := True;
End;

Procedure CbcEncrypt(Ci : LongInt; Key, Iv : PBytes; Var B : TBuf);
Var Prev : TB16;
    K, J, Pad : LongInt;
Begin
  CbKey(Ci, Key);
  Pad := 16 - (B.N Mod 16);
  For J := 1 To Pad Do BufAddB(B, Pad);
  Move(Iv^[0], Prev, 16);
  K := 0;
  While K < B.N Do
  Begin
    For J := 0 To 15 Do B.P^[K + J] := B.P^[K + J] Xor Prev[J];
    CbEncBlk(Ci, @B.P^[K]);
    Move(B.P^[K], Prev, 16);
    K := K + 16;
  End;
End;

{ --- BLAKE2b (RFC 7693) : mots de 64 bits en paires (faible, fort),
  rangees comme en memoire (petit-boutiste) --- }

Const
  B2Sigma : Array[0..191] Of Byte = (
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3,
    11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4,
    7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8,
    9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13,
    2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9,
    12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11,
    13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10,
    6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5,
    10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3);

Type
  T32L = Array[0..31] Of LongInt;
  TB2 = Record
    H : Array[0..15] Of LongInt;
    B : Array[0..127] Of Byte;
    N, T, OutN : LongInt;
  End;
  { bloc d'Argon2 : 128 mots de 64 bits }
  TArgBlk = Array[0..255] Of LongInt;
  PArgBlk = ^TArgBlk;

{ (Xl, Xh) += (Yl, Yh) }
Procedure Ad64(Var Xl, Xh : LongInt; Yl, Yh : LongInt);
Var L, C : LongInt;
Begin
  L := Xl + Yl;
  C := (Xl And Yl) Or ((Xl Or Yl) And (Not L));
  Xh := Xh + Yh + Sr(C, 31);
  Xl := L;
End;

{ produit non signe de 32 x 32 bits sur 64 bits }
Procedure Mul32(A, B : LongInt; Var Lo, Hi : LongInt);
Var A0, A1, B0, B1, P00, P01, P10, P11, M, T : LongInt;
Begin
  A0 := A And $FFFF; A1 := Sr(A, 16); B0 := B And $FFFF; B1 := Sr(B, 16);
  P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0; P11 := A1 * B1;
  M := Sr(P00, 16) + (P01 And $FFFF);
  M := M + (P10 And $FFFF);
  T := M Shl 16;
  Lo := (P00 And $FFFF) Or T;
  T := P11 + Sr(P01, 16);
  T := T + Sr(P10, 16);
  Hi := T + Sr(M, 16);
End;

Procedure B2G(Var V : T32L; A, B, C, D : LongInt; Var M : T32L; X, Y : LongInt);
Var Al, Ah, Bl, Bh, Cl, Ch, Dl, Dh, T : LongInt;
Begin
  Al := V[A * 2]; Ah := V[A * 2 + 1]; Bl := V[B * 2]; Bh := V[B * 2 + 1];
  Cl := V[C * 2]; Ch := V[C * 2 + 1]; Dl := V[D * 2]; Dh := V[D * 2 + 1];
  Ad64(Al, Ah, Bl, Bh); Ad64(Al, Ah, M[X * 2], M[X * 2 + 1]);
  T := Dl Xor Al; Dl := Dh Xor Ah; Dh := T;                         { ror 32 }
  Ad64(Cl, Ch, Dl, Dh);
  Bl := Bl Xor Cl; Bh := Bh Xor Ch;
  T := Sr(Bl, 24) Or (Bh Shl 8); Bh := Sr(Bh, 24) Or (Bl Shl 8); Bl := T;   { ror 24 }
  Ad64(Al, Ah, Bl, Bh); Ad64(Al, Ah, M[Y * 2], M[Y * 2 + 1]);
  Dl := Dl Xor Al; Dh := Dh Xor Ah;
  T := Sr(Dl, 16) Or (Dh Shl 16); Dh := Sr(Dh, 16) Or (Dl Shl 16); Dl := T; { ror 16 }
  Ad64(Cl, Ch, Dl, Dh);
  Bl := Bl Xor Cl; Bh := Bh Xor Ch;
  T := (Bl Shl 1) Or Sr(Bh, 31); Bh := (Bh Shl 1) Or Sr(Bl, 31); Bl := T;   { ror 63 }
  V[A * 2] := Al; V[A * 2 + 1] := Ah; V[B * 2] := Bl; V[B * 2 + 1] := Bh;
  V[C * 2] := Cl; V[C * 2 + 1] := Ch; V[D * 2] := Dl; V[D * 2 + 1] := Dh;
End;

Procedure B2Compress(Var C : TB2; Last : Boolean);
Var V, M : T32L;
    I, R, S : LongInt;
Begin
  For I := 0 To 15 Do V[I] := C.H[I];
  For I := 0 To 15 Do V[16 + I] := Sha512Iv[(I Xor 1)];
  { Sha512Iv est (fort, faible) : on a pris les paires croisees -> (faible, fort) }
  V[24] := V[24] Xor C.T;                  { t0 (32 bits suffisent) }
  If Last Then
  Begin
    V[28] := Not V[28]; V[29] := Not V[29];
  End;
  For I := 0 To 31 Do M[I] := G32(@C.B, I * 4);
  For R := 0 To 11 Do
  Begin
    S := R * 16;
    B2G(V, 0, 4, 8, 12, M, B2Sigma[S], B2Sigma[S + 1]);
    B2G(V, 1, 5, 9, 13, M, B2Sigma[S + 2], B2Sigma[S + 3]);
    B2G(V, 2, 6, 10, 14, M, B2Sigma[S + 4], B2Sigma[S + 5]);
    B2G(V, 3, 7, 11, 15, M, B2Sigma[S + 6], B2Sigma[S + 7]);
    B2G(V, 0, 5, 10, 15, M, B2Sigma[S + 8], B2Sigma[S + 9]);
    B2G(V, 1, 6, 11, 12, M, B2Sigma[S + 10], B2Sigma[S + 11]);
    B2G(V, 2, 7, 8, 13, M, B2Sigma[S + 12], B2Sigma[S + 13]);
    B2G(V, 3, 4, 9, 14, M, B2Sigma[S + 14], B2Sigma[S + 15]);
  End;
  For I := 0 To 15 Do C.H[I] := C.H[I] Xor V[I] Xor V[16 + I];
End;

Procedure B2Init(Var C : TB2; OutN : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 15 Do C.H[I] := Sha512Iv[I Xor 1];
  C.H[0] := C.H[0] Xor $01010000 Xor OutN;
  C.N := 0; C.T := 0; C.OutN := OutN;
End;

Procedure B2Upd(Var C : TB2; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    If C.N = 128 Then
    Begin
      C.T := C.T + 128;
      B2Compress(C, False);
      C.N := 0;
    End;
    C.B[C.N] := P^[K];
    Inc(C.N);
  End;
End;

Procedure B2Final(Var C : TB2; Out_ : PBytes);
Var I : LongInt;
    O : Array[0..63] Of Byte;
Begin
  C.T := C.T + C.N;
  For I := C.N To 127 Do C.B[I] := 0;
  B2Compress(C, True);
  For I := 0 To 15 Do S32(@O, I * 4, C.H[I]);
  Move(O, Out_^[0], C.OutN);
End;

Procedure B2Upd32(Var C : TB2; V : LongInt);
Var B : Array[0..3] Of Byte;
Begin
  S32(@B, 0, V);
  B2Upd(C, @B, 4);
End;

{ H' (Argon2) : empreinte de longueur variable de In (N octets), avec le
  prefixe de 4 octets (longueur de sortie) }
Procedure ArgHPrime(OutN : LongInt; P : PBytes; N : LongInt; Out_ : PBytes);
Var C : TB2;
    V : Array[0..63] Of Byte;
    R, K, Pos : LongInt;
Begin
  If OutN <= 64 Then
  Begin
    B2Init(C, OutN);
    B2Upd32(C, OutN);
    B2Upd(C, P, N);
    B2Final(C, Out_);
    Exit;
  End;
  R := (OutN + 31) Div 32 - 2;
  B2Init(C, 64);
  B2Upd32(C, OutN);
  B2Upd(C, P, N);
  B2Final(C, @V);
  Move(V, Out_^[0], 32);
  Pos := 32;
  For K := 2 To R Do
  Begin
    B2Init(C, 64);
    B2Upd(C, @V, 64);
    B2Final(C, @V);
    Move(V, Out_^[Pos], 32);
    Pos := Pos + 32;
  End;
  B2Init(C, OutN - 32 * R);
  B2Upd(C, @V, 64);
  B2Final(C, @Out_^[Pos]);
End;

{ --- Argon2 (RFC 9106) : Argon2d (type 0), Argon2i (1), Argon2id (2) ;
  versions $10 et $13. Le calcul n'utilise aucune chaine : il peut
  tourner dans un fil separe (les temporaires de chaines d'OS2PC sont
  communs au programme). --- }

Var
  ArgR, ArgTmp, ArgZ, ArgAddr, ArgIn : TArgBlk;
  ArgMem : PLongs;          { memoire (blocs de 1 Ko) }

{ Dst := G(X, Y) (Xor Dst si WithXor) ; Dst peut etre X ou Y.
  Les huit permutations P des lignes puis des colonnes sont faites ici,
  la fonction G et BlaMka (x + y + 2 * lo(x) * lo(y)) ecrites en ligne,
  sans appel ni parametre Var dans la boucle (resultat inchange) }
Const
  ArgGI : Array[0..31] Of Byte = (0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15,
                                  0, 5, 10, 15, 1, 6, 11, 12, 2, 7, 8, 13, 3, 4, 9, 14);

Var
  ArgIx : Array[0..511] Of LongInt;   { mots (x 2) des 128 appels de G }
  ArgIxOk : Boolean;

Procedure ArgFill(Var X, Y, Dst : TArgBlk; WithXor : Boolean);
Var K, G, W0, Sp, Ia, Pa, Pb, Pc, Pd, Al, Ah, Bl, Bh, Cl, Ch, Dl, Dh, T : LongInt;
    A0, A1, B0, B1, P00, P01, P10, M, Pl, Ph, L, C : LongInt;
Begin
  For K := 0 To 255 Do ArgR[K] := X[K] Xor Y[K];
  { (une boucle plutot que ArgTmp := ArgR : la copie d'un bloc par
    REP MOVSD prend ESI et EDI, et l'optimiseur n'aurait plus de registre) }
  If WithXor Then
    For K := 0 To 255 Do ArgTmp[K] := ArgR[K] Xor Dst[K]
  Else
    For K := 0 To 255 Do ArgTmp[K] := ArgR[K];
  { lignes : 8 x 16 mots consecutifs ; colonnes : 8 x (2 mots tous les 16) ;
    les 128 appels de G (16 permutations de 8) dans l'ordre, avec la
    position des quatre mots tiree de ArgIx }
  If Not ArgIxOk Then
  Begin
    For K := 0 To 15 Do
    Begin
      If K < 8 Then
      Begin
        W0 := K * 16; Sp := 2;
      End
      Else
      Begin
        W0 := (K - 8) * 2; Sp := 16;
      End;
      { mot I de la permutation : W0 + (I Div 2) * Sp + (I Mod 2) }
      For G := 0 To 31 Do
      Begin
        Ia := ArgGI[G];
        ArgIx[K * 32 + G] := (W0 + (Ia Shr 1) * Sp + (Ia And 1)) * 2;
      End;
    End;
    ArgIxOk := True;
  End;
  For K := 0 To 127 Do
  Begin
    G := K * 4;
    Pa := ArgIx[G]; Pb := ArgIx[G + 1]; Pc := ArgIx[G + 2]; Pd := ArgIx[G + 3];
    Al := ArgR[Pa]; Ah := ArgR[Pa + 1]; Bl := ArgR[Pb]; Bh := ArgR[Pb + 1];
    Cl := ArgR[Pc]; Ch := ArgR[Pc + 1]; Dl := ArgR[Pd]; Dh := ArgR[Pd + 1];
    { A := A + B + 2 * lo(A) * lo(B) }
    A0 := Al And $FFFF; A1 := (Al Shr 16) And $FFFF; B0 := Bl And $FFFF; B1 := (Bl Shr 16) And $FFFF;
    P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0;
    M := ((P00 Shr 16) And $FFFF) + (P01 And $FFFF) + (P10 And $FFFF);
    Pl := (P00 And $FFFF) Or (M Shl 16);
    Ph := A1 * B1 + ((P01 Shr 16) And $FFFF) + ((P10 Shr 16) And $FFFF) + ((M Shr 16) And $FFFF);
    Ph := (Ph Shl 1) Or ((Pl Shr 31) And 1); Pl := Pl Shl 1;
    L := Al + Bl; C := (Al And Bl) Or ((Al Or Bl) And (Not L)); Ah := Ah + Bh + ((C Shr 31) And 1); Al := L;
    L := Al + Pl; C := (Al And Pl) Or ((Al Or Pl) And (Not L)); Ah := Ah + Ph + ((C Shr 31) And 1); Al := L;
    T := Dl Xor Al; Dl := Dh Xor Ah; Dh := T;
    { C := C + D + 2 * lo(C) * lo(D) }
    A0 := Cl And $FFFF; A1 := (Cl Shr 16) And $FFFF; B0 := Dl And $FFFF; B1 := (Dl Shr 16) And $FFFF;
    P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0;
    M := ((P00 Shr 16) And $FFFF) + (P01 And $FFFF) + (P10 And $FFFF);
    Pl := (P00 And $FFFF) Or (M Shl 16);
    Ph := A1 * B1 + ((P01 Shr 16) And $FFFF) + ((P10 Shr 16) And $FFFF) + ((M Shr 16) And $FFFF);
    Ph := (Ph Shl 1) Or ((Pl Shr 31) And 1); Pl := Pl Shl 1;
    L := Cl + Dl; C := (Cl And Dl) Or ((Cl Or Dl) And (Not L)); Ch := Ch + Dh + ((C Shr 31) And 1); Cl := L;
    L := Cl + Pl; C := (Cl And Pl) Or ((Cl Or Pl) And (Not L)); Ch := Ch + Ph + ((C Shr 31) And 1); Cl := L;
    Bl := Bl Xor Cl; Bh := Bh Xor Ch;
    T := ((Bl Shr 24) And $FF) Or (Bh Shl 8); Bh := ((Bh Shr 24) And $FF) Or (Bl Shl 8); Bl := T;
    { A := A + B + 2 * lo(A) * lo(B) }
    A0 := Al And $FFFF; A1 := (Al Shr 16) And $FFFF; B0 := Bl And $FFFF; B1 := (Bl Shr 16) And $FFFF;
    P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0;
    M := ((P00 Shr 16) And $FFFF) + (P01 And $FFFF) + (P10 And $FFFF);
    Pl := (P00 And $FFFF) Or (M Shl 16);
    Ph := A1 * B1 + ((P01 Shr 16) And $FFFF) + ((P10 Shr 16) And $FFFF) + ((M Shr 16) And $FFFF);
    Ph := (Ph Shl 1) Or ((Pl Shr 31) And 1); Pl := Pl Shl 1;
    L := Al + Bl; C := (Al And Bl) Or ((Al Or Bl) And (Not L)); Ah := Ah + Bh + ((C Shr 31) And 1); Al := L;
    L := Al + Pl; C := (Al And Pl) Or ((Al Or Pl) And (Not L)); Ah := Ah + Ph + ((C Shr 31) And 1); Al := L;
    Dl := Dl Xor Al; Dh := Dh Xor Ah;
    T := ((Dl Shr 16) And $FFFF) Or (Dh Shl 16); Dh := ((Dh Shr 16) And $FFFF) Or (Dl Shl 16); Dl := T;
    { C := C + D + 2 * lo(C) * lo(D) }
    A0 := Cl And $FFFF; A1 := (Cl Shr 16) And $FFFF; B0 := Dl And $FFFF; B1 := (Dl Shr 16) And $FFFF;
    P00 := A0 * B0; P01 := A0 * B1; P10 := A1 * B0;
    M := ((P00 Shr 16) And $FFFF) + (P01 And $FFFF) + (P10 And $FFFF);
    Pl := (P00 And $FFFF) Or (M Shl 16);
    Ph := A1 * B1 + ((P01 Shr 16) And $FFFF) + ((P10 Shr 16) And $FFFF) + ((M Shr 16) And $FFFF);
    Ph := (Ph Shl 1) Or ((Pl Shr 31) And 1); Pl := Pl Shl 1;
    L := Cl + Dl; C := (Cl And Dl) Or ((Cl Or Dl) And (Not L)); Ch := Ch + Dh + ((C Shr 31) And 1); Cl := L;
    L := Cl + Pl; C := (Cl And Pl) Or ((Cl Or Pl) And (Not L)); Ch := Ch + Ph + ((C Shr 31) And 1); Cl := L;
    Bl := Bl Xor Cl; Bh := Bh Xor Ch;
    T := (Bl Shl 1) Or ((Bh Shr 31) And 1); Bh := (Bh Shl 1) Or ((Bl Shr 31) And 1); Bl := T;
    ArgR[Pa] := Al; ArgR[Pa + 1] := Ah; ArgR[Pb] := Bl; ArgR[Pb + 1] := Bh;
    ArgR[Pc] := Cl; ArgR[Pc + 1] := Ch; ArgR[Pd] := Dl; ArgR[Pd + 1] := Dh;
  End;
  For K := 0 To 255 Do Dst[K] := ArgTmp[K] Xor ArgR[K];
End;

Function ArgBlk(I : LongInt) : PArgBlk; Register;
Begin
  ArgBlk := PArgBlk(@ArgMem^[I * 256]);
End;

Procedure ArgNextAddr;
Begin
  ArgIn[12] := ArgIn[12] + 1;
  ArgFill(ArgZ, ArgIn, ArgAddr, False);
  ArgFill(ArgZ, ArgAddr, ArgAddr, False);
End;

{ parametres d'Argon2 (remplis avant Argon2Run) }
Var
  ArgType, ArgVer, ArgMemK, ArgIter, ArgPar, ArgOutN : LongInt;
  ArgPwd : Array[0..63] Of Byte;    ArgPwdN : LongInt;
  ArgSalt : Array[0..63] Of Byte;   ArgSaltN : LongInt;
  ArgSec : Array[0..63] Of Byte;    ArgSecN : LongInt;
  ArgAd : Array[0..63] Of Byte;     ArgAdN : LongInt;
  ArgOut : Array[0..63] Of Byte;
  ArgBlocks : LongInt;              { m' : nombre de blocs alloues }
  ArgRc : LongInt;                  { 0 bon, 1 arrete, 2 parametres }

{ nombre de blocs (m') pour les parametres courants }
Function ArgBlockCount : LongInt;
Var M : LongInt;
Begin
  M := ArgMemK;
  If M < 8 * ArgPar Then M := 8 * ArgPar;
  ArgBlockCount := 4 * ArgPar * (M Div (4 * ArgPar));
End;

{ calcul complet ; ArgMem doit deja pointer sur ArgBlockCount Ko.
  Rend ArgRc. }
Function Argon2Run : LongInt;
Var C : TB2;
    H0 : Array[0..71] Of Byte;
    Q, Seg, R, S, L, I, Start, Cur, Prev, Rl, Rnd, J1, J2, Area, X, Y, Rel, St, Abs_, Done, Total : LongInt;
    Indep : Boolean;
    Lo : LongInt;
    Bk, Bp, Br : PArgBlk;
Begin
  Argon2Run := 2; ArgRc := 2;
  If (ArgPar < 1) Or (ArgIter < 1) Or (ArgOutN < 4) Or (ArgOutN > 64) Or (ArgMem = Nil) Then Exit;
  ArgBlocks := ArgBlockCount;
  Q := ArgBlocks Div ArgPar;
  Seg := Q Div 4;
  { H0 }
  B2Init(C, 64);
  B2Upd32(C, ArgPar); B2Upd32(C, ArgOutN); B2Upd32(C, ArgMemK); B2Upd32(C, ArgIter);
  B2Upd32(C, ArgVer); B2Upd32(C, ArgType);
  B2Upd32(C, ArgPwdN); B2Upd(C, @ArgPwd, ArgPwdN);
  B2Upd32(C, ArgSaltN); B2Upd(C, @ArgSalt, ArgSaltN);
  B2Upd32(C, ArgSecN); B2Upd(C, @ArgSec, ArgSecN);
  B2Upd32(C, ArgAdN); B2Upd(C, @ArgAd, ArgAdN);
  B2Final(C, @H0);
  { deux premiers blocs de chaque voie }
  For L := 0 To ArgPar - 1 Do
  Begin
    S32(@H0, 64, 0); S32(@H0, 68, L);
    Bk := ArgBlk(L * Q);
    ArgHPrime(1024, @H0, 72, PBytes(Bk));
    S32(@H0, 64, 1);
    Bk := ArgBlk(L * Q + 1);
    ArgHPrime(1024, @H0, 72, PBytes(Bk));
  End;
  FillChar(H0, SizeOf(H0), 0);
  FillChar(ArgZ, SizeOf(ArgZ), 0);
  Done := 0;
  Total := ArgIter * 4 * ArgPar;
  For R := 0 To ArgIter - 1 Do
    For S := 0 To 3 Do
    Begin
      For L := 0 To ArgPar - 1 Do
      Begin
        If KdfStop <> 0 Then
        Begin
          Argon2Run := 1; ArgRc := 1;
          Exit;
        End;
        Indep := (ArgType = 1) Or ((ArgType = 2) And (R = 0) And (S < 2));
        If Indep Then
        Begin
          FillChar(ArgIn, SizeOf(ArgIn), 0);
          ArgIn[0] := R; ArgIn[2] := L; ArgIn[4] := S; ArgIn[6] := ArgBlocks;
          ArgIn[8] := ArgIter; ArgIn[10] := ArgType;
        End;
        Start := 0;
        If (R = 0) And (S = 0) Then
        Begin
          Start := 2;
          If Indep Then ArgNextAddr;
        End;
        Cur := L * Q + S * Seg + Start;
        If (Cur Mod Q) = 0 Then Prev := Cur + Q - 1 Else Prev := Cur - 1;
        For I := Start To Seg - 1 Do
        Begin
          If (Cur Mod Q) = 1 Then Prev := Cur - 1;
          If Indep Then
          Begin
            If (I Mod 128) = 0 Then ArgNextAddr;
            J1 := ArgAddr[(I Mod 128) * 2]; J2 := ArgAddr[(I Mod 128) * 2 + 1];
          End
          Else
          Begin
            J1 := ArgMem^[Prev * 256]; J2 := ArgMem^[Prev * 256 + 1];
          End;
          { voie de reference : J2 mod p (J2 non signe) }
          If (R = 0) And (S = 0) Then Rl := L
          Else If J2 >= 0 Then Rl := J2 Mod ArgPar
          Else Rl := ((Sr(J2, 1) Mod ArgPar) * 2 + (J2 And 1)) Mod ArgPar;
          { taille de la zone de reference }
          If R = 0 Then
          Begin
            If S = 0 Then Area := I - 1
            Else If Rl = L Then Area := S * Seg + I - 1
            Else If I = 0 Then Area := S * Seg - 1
            Else Area := S * Seg;
          End
          Else
          Begin
            If Rl = L Then Area := Q - Seg + I - 1
            Else If I = 0 Then Area := Q - Seg - 1
            Else Area := Q - Seg;
          End;
          Mul32(J1, J1, Lo, X);
          Mul32(Area, X, Lo, Y);
          Rel := Area - 1 - Y;
          If (R <> 0) And (S <> 3) Then St := (S + 1) * Seg Else St := 0;
          Abs_ := (St + Rel) Mod Q;
          Bk := ArgBlk(Cur);
          Bp := ArgBlk(Prev);
          Br := ArgBlk(Rl * Q + Abs_);
          ArgFill(Bp^, Br^, Bk^, (R <> 0) And (ArgVer = $13));
          Inc(Cur); Inc(Prev);
        End;
        Inc(Done);
        KdfProg := (Done * 1000) Div Total;
      End;
    End;
  { bloc final : Xor des derniers blocs des voies }
  Bk := ArgBlk(Q - 1);
  ArgTmp := Bk^;
  For L := 1 To ArgPar - 1 Do
  Begin
    Bk := ArgBlk(L * Q + Q - 1);
    For I := 0 To 255 Do ArgTmp[I] := ArgTmp[I] Xor Bk^[I];
  End;
  ArgHPrime(ArgOutN, @ArgTmp, 1024, @ArgOut);
  FillChar(ArgTmp, SizeOf(ArgTmp), 0); FillChar(ArgR, SizeOf(ArgR), 0);
  Argon2Run := 0; ArgRc := 0;
End;

{ ==================================================================== }
{ Partie 3 - Compression : CRC-32, inflate, deflate, gzip ; Base64 ;   }
{            UTF-8 et page de code 850                                  }
{ ==================================================================== }

Var
  CrcTab : Array[0..255] Of LongInt;
  CrcReady : Boolean;

Procedure CrcInit;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := Sr(C, 1) Xor LongInt($EDB88320) Else C := Sr(C, 1);
    CrcTab[I] := C;
  End;
  CrcReady := True;
End;

Function Crc32(P : PBytes; N : LongInt) : LongInt;
Var C, K : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  C := -1;
  For K := 0 To N - 1 Do C := CrcTab[(C Xor P^[K]) And 255] Xor ((C Shr 8) And $FFFFFF);
  Crc32 := Not C;
End;

{ --- inflate (RFC 1951) : le meme algorithme que ZxInflate du noyau
  (partie 13f) et IxInflate de NPM.PAS, avec une sortie extensible --- }

Const
  IxLBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
    35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  IxLExt : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4,
    4, 4, 5, 5, 5, 5, 0);
  IxDBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
    257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577);
  IxDExt : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9,
    10, 10, 11, 11, 12, 12, 13, 13);
  IxClOrd : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15);

Var
  IxSrc : PBytes;
  IxIn, IxInEnd, IxBuf, IxCnt : LongInt;
  IxTCnt : Array[0..31] Of LongInt;
  IxTSym : Array[0..639] Of LongInt;
  IxFast : Array[0..2047] Of LongInt;
  IxLens, IxTmp : Array[0..319] Of LongInt;

Procedure IxFill;
Begin
  While IxCnt <= 23 Do
  Begin
    If IxIn < IxInEnd Then
    Begin
      IxBuf := IxBuf Or (LongInt(IxSrc^[IxIn]) Shl IxCnt);
      Inc(IxIn);
    End
    Else Inc(IxIn);
    IxCnt := IxCnt + 8;
  End;
End;

Function IxBits(N : LongInt) : LongInt; Register;
Begin
  If N = 0 Then
  Begin
    IxBits := 0;
    Exit;
  End;
  If IxCnt <= 23 Then IxFill;
  IxBits := IxBuf And ((1 Shl N) - 1);
  IxBuf := Sr(IxBuf, N);
  IxCnt := IxCnt - N;
End;

Function IxBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt;
    Offs, Next : Array[0..16] Of LongInt;
Begin
  IxBuild := False;
  For L := 0 To 15 Do IxTCnt[T * 16 + L] := 0;
  For S := 0 To N - 1 Do Inc(IxTCnt[T * 16 + IxLens[S]]);
  IxTCnt[T * 16] := 0;
  Left := 1;
  For L := 1 To 15 Do
  Begin
    Left := Left * 2 - IxTCnt[T * 16 + L];
    If Left < 0 Then Exit;
  End;
  Offs[1] := 0;
  For L := 1 To 14 Do Offs[L + 1] := Offs[L] + IxTCnt[T * 16 + L];
  C := 0; Next[0] := 0;
  For L := 1 To 15 Do
  Begin
    C := (C + IxTCnt[T * 16 + L - 1]) Shl 1;
    Next[L] := C;
  End;
  For J := 0 To 1023 Do IxFast[T * 1024 + J] := 0;
  For S := 0 To N - 1 Do
  Begin
    L := IxLens[S];
    If L > 0 Then
    Begin
      IxTSym[T * 320 + Offs[L]] := S; Inc(Offs[L]);
      C := Next[L]; Inc(Next[L]);
      If L <= 10 Then
      Begin
        R := 0;
        For J := 1 To L Do
        Begin
          R := (R Shl 1) Or (C And 1); C := C Shr 1;
        End;
        J := R;
        While J < 1024 Do
        Begin
          IxFast[T * 1024 + J] := S * 16 + L; J := J + (1 Shl L);
        End;
      End;
    End;
  End;
  IxBuild := True;
End;

Function IxDecode(T : LongInt) : LongInt; Register;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
  If IxCnt <= 23 Then IxFill;
  E := IxFast[T * 1024 + (IxBuf And 1023)];
  If E <> 0 Then
  Begin
    L := E And 15;
    IxBuf := Sr(IxBuf, L); IxCnt := IxCnt - L;
    IxDecode := E Shr 4;
    Exit;
  End;
  Code := 0; First := 0; Index := 0; B := IxBuf;
  For L := 1 To 15 Do
  Begin
    Code := Code Or (B And 1); B := Sr(B, 1);
    Count := IxTCnt[T * 16 + L];
    If (Code >= First) And (Code - First < Count) Then
    Begin
      IxBuf := Sr(IxBuf, L); IxCnt := IxCnt - L;
      IxDecode := IxTSym[T * 320 + Index + Code - First];
      Exit;
    End;
    Index := Index + Count; First := (First + Count) Shl 1; Code := Code Shl 1;
  End;
  IxDecode := -1;
End;

{ flux deflate brut Src[0..SLen-1] ajoute a D ; False si invalide }
Function Inflate(Src : PBytes; SLen : LongInt; Var D : TBuf) : Boolean;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V : LongInt;
Begin
  Inflate := False;
  IxSrc := Src;
  IxIn := 0; IxInEnd := SLen; IxBuf := 0; IxCnt := 0;
  Repeat
    Last := IxBits(1); Typ := IxBits(2);
    If Typ = 0 Then
    Begin
      I := IxCnt And 7; IxBuf := Sr(IxBuf, I); IxCnt := IxCnt - I;
      N := IxBits(16);
      If (N Xor IxBits(16)) <> $FFFF Then Exit;
      If Not BufNeed(D, N) Then Exit;
      For I := 1 To N Do
      Begin
        D.P^[D.N] := IxBits(8); Inc(D.N);
      End;
    End
    Else If Typ = 1 Then
    Begin
      For I := 0 To 143 Do IxLens[I] := 8;
      For I := 144 To 255 Do IxLens[I] := 9;
      For I := 256 To 279 Do IxLens[I] := 7;
      For I := 280 To 287 Do IxLens[I] := 8;
      If Not IxBuild(0, 288) Then Exit;
      For I := 0 To 29 Do IxLens[I] := 5;
      If Not IxBuild(1, 30) Then Exit;
    End
    Else If Typ = 2 Then
    Begin
      HLit := IxBits(5) + 257; HDist := IxBits(5) + 1; HCLen := IxBits(4) + 4;
      If (HLit > 286) Or (HDist > 30) Then Exit;
      For I := 0 To 18 Do IxLens[I] := 0;
      For I := 0 To HCLen - 1 Do IxLens[IxClOrd[I]] := IxBits(3);
      If Not IxBuild(0, 19) Then Exit;
      P := 0;
      While P < HLit + HDist Do
      Begin
        Sym := IxDecode(0);
        If Sym < 0 Then Exit;
        If Sym < 16 Then
        Begin
          IxTmp[P] := Sym; Inc(P);
        End
        Else
        Begin
          If Sym = 16 Then
          Begin
            If P = 0 Then Exit;
            V := IxTmp[P - 1]; Rep := 3 + IxBits(2);
          End
          Else If Sym = 17 Then
          Begin
            V := 0; Rep := 3 + IxBits(3);
          End
          Else
          Begin
            V := 0; Rep := 11 + IxBits(7);
          End;
          If P + Rep > HLit + HDist Then Exit;
          While Rep > 0 Do
          Begin
            IxTmp[P] := V; Inc(P); Dec(Rep);
          End;
        End;
      End;
      For I := 0 To HLit - 1 Do IxLens[I] := IxTmp[I];
      If Not IxBuild(0, HLit) Then Exit;
      For I := 0 To HDist - 1 Do IxLens[I] := IxTmp[HLit + I];
      If Not IxBuild(1, HDist) Then Exit;
    End
    Else Exit;
    If Typ <> 0 Then
      Repeat
        Sym := IxDecode(0);
        If Sym < 256 Then
        Begin
          If Sym < 0 Then Exit;
          If D.N >= D.Cap Then
            If Not BufNeed(D, 65536) Then Exit;
          D.P^[D.N] := Sym; Inc(D.N);
        End
        Else If Sym > 256 Then
        Begin
          Sym := Sym - 257;
          If Sym > 28 Then Exit;
          Len := IxLBase[Sym] + IxBits(IxLExt[Sym]);
          Sym := IxDecode(1);
          If (Sym < 0) Or (Sym > 29) Then Exit;
          Dist := IxDBase[Sym] + IxBits(IxDExt[Sym]);
          If Dist > D.N Then Exit;
          If D.N + Len > D.Cap Then
            If Not BufNeed(D, Len + 65536) Then Exit;
          For I := 0 To Len - 1 Do D.P^[D.N + I] := D.P^[D.N + I - Dist];
          D.N := D.N + Len;
        End;
      Until Sym = 256;
    If IxIn > IxInEnd + 4 Then Exit;
  Until Last = 1;
  Inflate := True;
End;

{ --- deflate : LZ77 (chaines de hachage, fenetre de 32 Ko) et codes de
  Huffman fixes ; un seul bloc --- }

Var
  DfBit, DfCnt : LongInt;
  DfHead : Array[0..32767] Of LongInt;
  DfPrev : Array[0..32767] Of LongInt;

Procedure DfPut(Var O : TBuf; V, N : LongInt); Register;
Begin
  DfBit := DfBit Or (V Shl DfCnt);
  DfCnt := DfCnt + N;
  While DfCnt >= 8 Do
  Begin
    BufAddB(O, DfBit And 255);
    DfBit := Sr(DfBit, 8);
    DfCnt := DfCnt - 8;
  End;
End;

{ code de Huffman (poids fort en premier) }
Procedure DfPutRev(Var O : TBuf; Code, Len : LongInt); Register;
Var R, K : LongInt;
Begin
  R := 0;
  For K := 1 To Len Do
  Begin
    R := (R Shl 1) Or (Code And 1);
    Code := Code Shr 1;
  End;
  DfPut(O, R, Len);
End;

Procedure DfLit(Var O : TBuf; L : LongInt); Register;
Begin
  If L <= 143 Then DfPutRev(O, $30 + L, 8)
  Else If L <= 255 Then DfPutRev(O, $190 + L - 144, 9)
  Else If L <= 279 Then DfPutRev(O, L - 256, 7)
  Else DfPutRev(O, $C0 + L - 280, 8);
End;

Procedure DfMatch(Var O : TBuf; Len, Dist : LongInt);
Var S : LongInt;
Begin
  S := 28;
  While IxLBase[S] > Len Do Dec(S);
  DfLit(O, 257 + S);
  If IxLExt[S] > 0 Then DfPut(O, Len - IxLBase[S], IxLExt[S]);
  S := 29;
  While IxDBase[S] > Dist Do Dec(S);
  DfPutRev(O, S, 5);
  If IxDExt[S] > 0 Then DfPut(O, Dist - IxDBase[S], IxDExt[S]);
End;

Procedure Deflate(Src : PBytes; N : LongInt; Var O : TBuf);
Var I, H, Best, BestD, Cand, Chain, L, J : LongInt;
Begin
  DfBit := 0; DfCnt := 0;
  For I := 0 To 32767 Do DfHead[I] := -1;
  DfPut(O, 1, 1);            { dernier bloc }
  DfPut(O, 1, 2);            { codes fixes }
  I := 0;
  While I < N Do
  Begin
    Best := 0; BestD := 0;
    If I + 2 < N Then
    Begin
      H := ((Src^[I] Shl 10) Xor (Src^[I + 1] Shl 5) Xor Src^[I + 2]) And $7FFF;
      Cand := DfHead[H];
      Chain := 48;
      While (Cand >= 0) And (I - Cand <= 32768) And (Chain > 0) Do
      Begin
        If Src^[Cand + Best] = Src^[I + Best] Then
        Begin
          L := 0;
          J := MinI(258, N - I);
          While (L < J) And (Src^[Cand + L] = Src^[I + L]) Do Inc(L);
          If L > Best Then
          Begin
            Best := L; BestD := I - Cand;
            If L >= J Then Chain := 1;
          End;
        End;
        J := DfPrev[Cand And $7FFF];
        If J >= Cand Then Cand := -1 Else Cand := J;
        Dec(Chain);
      End;
      DfPrev[I And $7FFF] := DfHead[H];
      DfHead[H] := I;
    End;
    If Best >= 3 Then
    Begin
      DfMatch(O, Best, BestD);
      { inserer les positions couvertes dans les chaines }
      For J := I + 1 To I + Best - 1 Do
        If J + 2 < N Then
        Begin
          H := ((Src^[J] Shl 10) Xor (Src^[J + 1] Shl 5) Xor Src^[J + 2]) And $7FFF;
          DfPrev[J And $7FFF] := DfHead[H];
          DfHead[H] := J;
        End;
      I := I + Best;
    End
    Else
    Begin
      DfLit(O, Src^[I]);
      Inc(I);
    End;
  End;
  DfLit(O, 256);
  If DfCnt > 0 Then DfPut(O, 0, 8 - DfCnt);
End;

{ gzip (RFC 1952) }
Procedure GzipBuf(Src : PBytes; N : LongInt; Var O : TBuf);
Begin
  BufAddB(O, $1F); BufAddB(O, $8B); BufAddB(O, 8); BufAddB(O, 0);
  BufAdd32(O, 0); BufAddB(O, 0); BufAddB(O, 255);
  Deflate(Src, N, O);
  BufAdd32(O, Crc32(Src, N));
  BufAdd32(O, N);
End;

Function GunzipBuf(Src : PBytes; N : LongInt; Var O : TBuf) : Boolean;
Var Fl, P, L, Start : LongInt;
Begin
  GunzipBuf := False;
  If (N < 18) Or (Src^[0] <> $1F) Or (Src^[1] <> $8B) Or (Src^[2] <> 8) Then Exit;
  Fl := Src^[3];
  P := 10;
  If (Fl And 4) <> 0 Then P := P + 2 + G16(Src, P);
  If (Fl And 8) <> 0 Then
  Begin
    While (P < N) And (Src^[P] <> 0) Do Inc(P);
    Inc(P);
  End;
  If (Fl And 16) <> 0 Then
  Begin
    While (P < N) And (Src^[P] <> 0) Do Inc(P);
    Inc(P);
  End;
  If (Fl And 2) <> 0 Then P := P + 2;
  If P >= N - 8 Then Exit;
  L := G32(Src, N - 4);
  Start := O.N;
  If (L > 0) And (L < $10000000) Then
    If Not BufNeed(O, L + 16) Then Exit;
  If Not Inflate(@Src^[P], N - 8 - P, O) Then Exit;
  If Crc32(@O.P^[Start], O.N - Start) <> G32(Src, N - 8) Then Exit;
  GunzipBuf := True;
End;

{ --- Base64 --- }

Const
  B64C : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Procedure B64Enc(P : PBytes; N : LongInt; Var O : TBuf);
Var K, V, J : LongInt;
Begin
  K := 0;
  If Not BufNeed(O, ((N + 2) Div 3) * 4) Then Exit;
  J := O.N;
  While K + 2 < N Do
  Begin
    V := (P^[K] Shl 16) Or (P^[K + 1] Shl 8) Or P^[K + 2];
    O.P^[J] := Ord(B64C[(V Shr 18) + 1]); O.P^[J + 1] := Ord(B64C[((V Shr 12) And 63) + 1]);
    O.P^[J + 2] := Ord(B64C[((V Shr 6) And 63) + 1]); O.P^[J + 3] := Ord(B64C[(V And 63) + 1]);
    J := J + 4;
    K := K + 3;
  End;
  O.N := J;
  If N - K = 1 Then
  Begin
    V := P^[K] Shl 16;
    BufAddB(O, Ord(B64C[Sr(V, 18) + 1])); BufAddB(O, Ord(B64C[(Sr(V, 12) And 63) + 1]));
    BufAddB(O, Ord('=')); BufAddB(O, Ord('='));
  End
  Else If N - K = 2 Then
  Begin
    V := (P^[K] Shl 16) Or (P^[K + 1] Shl 8);
    BufAddB(O, Ord(B64C[Sr(V, 18) + 1])); BufAddB(O, Ord(B64C[(Sr(V, 12) And 63) + 1]));
    BufAddB(O, Ord(B64C[(Sr(V, 6) And 63) + 1])); BufAddB(O, Ord('='));
  End;
End;

Function B64Val(C : LongInt) : LongInt; Register;
Begin
  If (C >= 65) And (C <= 90) Then B64Val := C - 65
  Else If (C >= 97) And (C <= 122) Then B64Val := C - 71
  Else If (C >= 48) And (C <= 57) Then B64Val := C + 4
  Else If (C = 43) Or (C = 45) Then B64Val := 62
  Else If (C = 47) Or (C = 95) Then B64Val := 63
  Else B64Val := -1;
End;

Procedure B64Dec(P : PBytes; N : LongInt; Var O : TBuf);
Var K, V, Acc, Bits : LongInt;
Begin
  Acc := 0; Bits := 0;
  If Not BufNeed(O, (N * 3) Div 4 + 3) Then Exit;
  For K := 0 To N - 1 Do
  Begin
    V := B64Val(P^[K]);
    If V >= 0 Then
    Begin
      Acc := ((Acc Shl 6) Or V) And $FFFFFF;
      Bits := Bits + 6;
      If Bits >= 8 Then
      Begin
        Bits := Bits - 8;
        { place reservee par BufNeed ci-dessus }
        O.P^[O.N] := (Acc Shr Bits) And 255;
        Inc(O.N);
      End;
    End;
  End;
End;

{ --- UTF-8 et page de code 850 --- }

Const
  Cp850U : Array[0..127] Of LongInt = (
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

Function UniToCp(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniToCp := U;
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850U[K] = U Then
    Begin
      UniToCp := 128 + K;
      Exit;
    End;
  { quelques equivalences : guillemets et tirets typographiques }
  If (U = $2018) Or (U = $2019) Then UniToCp := 39
  Else If (U = $201C) Or (U = $201D) Then UniToCp := 34
  Else If (U = $2013) Or (U = $2014) Then UniToCp := 45
  Else If U = $2026 Then UniToCp := 250
  Else If U = $20AC Then UniToCp := Ord('E')
  Else UniToCp := Ord('?');
End;

{ texte UTF-8 -> chaine CP850 (255 caracteres au plus) }
Function Utf8ToCp(P : PBytes; N : LongInt) : String;
Var S : String;
    K, C, U, More : LongInt;
Begin
  S := '';
  K := 0;
  While (K < N) And (Length(S) < 255) Do
  Begin
    C := P^[K]; Inc(K);
    If C < $80 Then U := C
    Else
    Begin
      If (C And $E0) = $C0 Then
      Begin
        U := C And $1F; More := 1;
      End
      Else If (C And $F0) = $E0 Then
      Begin
        U := C And $0F; More := 2;
      End
      Else If (C And $F8) = $F0 Then
      Begin
        U := C And $07; More := 3;
      End
      Else
      Begin
        U := $FFFD; More := 0;
      End;
      While (More > 0) And (K < N) And ((P^[K] And $C0) = $80) Do
      Begin
        U := (U Shl 6) Or (P^[K] And $3F);
        Inc(K); Dec(More);
      End;
    End;
    S := S + Chr(UniToCp(U));
  End;
  Utf8ToCp := S;
End;

Procedure CpToUtf8(S : String; Var O : TBuf);
Var K, C, U : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then BufAddB(O, C)
    Else
    Begin
      U := Cp850U[C - 128];
      If U < $800 Then
      Begin
        BufAddB(O, $C0 Or Sr(U, 6)); BufAddB(O, $80 Or (U And $3F));
      End
      Else
      Begin
        BufAddB(O, $E0 Or Sr(U, 12)); BufAddB(O, $80 Or (Sr(U, 6) And $3F)); BufAddB(O, $80 Or (U And $3F));
      End;
    End;
  End;
End;

{ texte UTF-8 en Latin-1 (KeePass 1.x hache parfois le mot de passe ainsi) }
Procedure Utf8ToLatin1(P : PBytes; N : LongInt; Var O : TBuf);
Var K, C, U : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    C := P^[K]; Inc(K);
    If (C >= $C0) And (C < $E0) And (K < N) Then
    Begin
      U := ((C And $1F) Shl 6) Or (P^[K] And $3F); Inc(K);
      If U < 256 Then BufAddB(O, U) Else BufAddB(O, Ord('?'));
    End
    Else BufAddB(O, C);
  End;
End;

{ majuscule sans accent (recherche insensible a la casse) }
Function FoldCh(C : Char) : Char;
Var B : LongInt;
Begin
  B := Ord(C);
  If (B >= 97) And (B <= 122) Then FoldCh := Chr(B - 32)
  Else If B >= 128 Then
    Case B Of
      130, 136, 137, 138, 144, 210, 211, 212 : FoldCh := 'E';
      131, 132, 133, 134, 142, 143, 160, 181, 182, 183, 198, 199 : FoldCh := 'A';
      135, 128 : FoldCh := 'C';
      139, 140, 141, 161, 214, 215, 216, 222 : FoldCh := 'I';
      147, 148, 149, 153, 162, 224, 226, 227, 228, 229 : FoldCh := 'O';
      129, 150, 151, 154, 163, 233, 234, 235 : FoldCh := 'U';
      152, 236, 237 : FoldCh := 'Y';
      164, 165 : FoldCh := 'N';
    Else
      FoldCh := C;
    End
  Else FoldCh := C;
End;

Function FoldStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := FoldCh(S[K]);
  FoldStr := S;
End;

{ ==================================================================== }
{ Partie 4 - XML : arbre en memoire (DOM), lecture et ecriture          }
{ ==================================================================== }

{ Le XML de la base est garde tel quel dans un arbre : les elements que
  Cleorium ne connait pas (donnees de greffons, champs d'une version
  plus recente du format) sont recopies a l'enregistrement. Les noms
  d'elements sont ranges une fois dans NmTab (Nm rend leur numero). Le
  texte d'un element feuille est garde en UTF-8, deja decode (entites) ;
  une valeur protegee (Protected="True") est dechiffree a la lecture
  (flux interne Salsa20 ou ChaCha20, dans l'ordre du document) et
  rechiffree a l'ecriture avec un nouveau flux. }

Type
  PNode = ^TNode;
  TNode = Record
    Nm : LongInt;
    Attr : PBytes;
    AttrN : LongInt;
    Txt : PBytes;
    TxtN : LongInt;
    Prot : Boolean;
    Parent, First, Last, Next, Prev : PNode;
  End;

Var
  NmTab : Array[0..MaxNames - 1] Of String[63];
  NmCount : LongInt;
  NodeCount : LongInt;
  XStream : TStream;            { flux interne (valeurs protegees) }
  XTxt : TBuf;                  { texte en cours de lecture }
  XTmp : TBuf;
  { noms connus }
  nDoc, nKeePassFile, nMeta, nRoot, nGroup, nEntry, nString, nKey, nValue, nBinary, nUUID, nName, nNotes,
  nIconID, nTimes, nHistory, nBinaries, nHeaderHash, nCreationTime, nLastModificationTime, nLastAccessTime,
  nExpiryTime, nExpires, nUsageCount, nLocationChanged, nDeletedObjects, nDeletedObject, nDeletionTime,
  nRecycleBinEnabled, nRecycleBinUUID, nRecycleBinChanged, nIsExpanded, nTags, nCustomIconUUID,
  nMemoryProtection, nProtectTitle, nProtectUserName, nProtectPassword, nProtectURL, nProtectNotes,
  nDatabaseName, nDatabaseNameChanged, nDatabaseDescription, nDatabaseDescriptionChanged, nDefaultUserName,
  nDefaultUserNameChanged, nGenerator, nAutoType, nForegroundColor, nBackgroundColor, nOverrideURL,
  nHistoryMaxItems, nHistoryMaxSize, nSettingsChanged, nMasterKeyChanged, nEnableAutoType, nEnableSearching,
  nLastTopVisibleEntry, nDefaultAutoTypeSequence, nLastSelectedGroup, nLastTopVisibleGroup,
  nMaintenanceHistoryDays, nColor, nCustomIcons : LongInt;
  { OS2PC : au plus 64 identificateurs par liste ; la suite est a part }
  nCustomData, nEntryTemplatesGroup,
  nEntryTemplatesGroupChanged, nMasterKeyChangeRec, nMasterKeyChangeForce, nObfuscation,
  nDataTransferObfuscation, nAssociation, nWindow, nKeystrokeSequence, nPreviousParentGroup,
  nQualityCheck, nItem, nIcon, nData, nEnabled : LongInt;

Function Nm(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 0 To NmCount - 1 Do
    If (Length(NmTab[K]) = Length(S)) And (NmTab[K] = S) Then
    Begin
      Nm := K;
      Exit;
    End;
  If NmCount >= MaxNames Then
  Begin
    Nm := MaxNames - 1;
    Exit;
  End;
  NmTab[NmCount] := Copy(S, 1, 63);
  Nm := NmCount;
  Inc(NmCount);
End;

Procedure NmInit;
Begin
  NmCount := 0;
  nDoc := Nm('#doc'); nKeePassFile := Nm('KeePassFile'); nMeta := Nm('Meta'); nRoot := Nm('Root');
  nGroup := Nm('Group'); nEntry := Nm('Entry'); nString := Nm('String'); nKey := Nm('Key');
  nValue := Nm('Value'); nBinary := Nm('Binary'); nUUID := Nm('UUID'); nName := Nm('Name');
  nNotes := Nm('Notes'); nIconID := Nm('IconID'); nTimes := Nm('Times'); nHistory := Nm('History');
  nBinaries := Nm('Binaries'); nHeaderHash := Nm('HeaderHash'); nCreationTime := Nm('CreationTime');
  nLastModificationTime := Nm('LastModificationTime'); nLastAccessTime := Nm('LastAccessTime');
  nExpiryTime := Nm('ExpiryTime'); nExpires := Nm('Expires'); nUsageCount := Nm('UsageCount');
  nLocationChanged := Nm('LocationChanged'); nDeletedObjects := Nm('DeletedObjects');
  nDeletedObject := Nm('DeletedObject'); nDeletionTime := Nm('DeletionTime');
  nRecycleBinEnabled := Nm('RecycleBinEnabled'); nRecycleBinUUID := Nm('RecycleBinUUID');
  nRecycleBinChanged := Nm('RecycleBinChanged'); nIsExpanded := Nm('IsExpanded'); nTags := Nm('Tags');
  nCustomIconUUID := Nm('CustomIconUUID'); nMemoryProtection := Nm('MemoryProtection');
  nProtectTitle := Nm('ProtectTitle'); nProtectUserName := Nm('ProtectUserName');
  nProtectPassword := Nm('ProtectPassword'); nProtectURL := Nm('ProtectURL'); nProtectNotes := Nm('ProtectNotes');
  nDatabaseName := Nm('DatabaseName'); nDatabaseNameChanged := Nm('DatabaseNameChanged');
  nDatabaseDescription := Nm('DatabaseDescription');
  nDatabaseDescriptionChanged := Nm('DatabaseDescriptionChanged');
  nDefaultUserName := Nm('DefaultUserName'); nDefaultUserNameChanged := Nm('DefaultUserNameChanged');
  nGenerator := Nm('Generator'); nAutoType := Nm('AutoType'); nForegroundColor := Nm('ForegroundColor');
  nBackgroundColor := Nm('BackgroundColor'); nOverrideURL := Nm('OverrideURL');
  nHistoryMaxItems := Nm('HistoryMaxItems'); nHistoryMaxSize := Nm('HistoryMaxSize');
  nSettingsChanged := Nm('SettingsChanged'); nMasterKeyChanged := Nm('MasterKeyChanged');
  nEnableAutoType := Nm('EnableAutoType'); nEnableSearching := Nm('EnableSearching');
  nLastTopVisibleEntry := Nm('LastTopVisibleEntry'); nDefaultAutoTypeSequence := Nm('DefaultAutoTypeSequence');
  nLastSelectedGroup := Nm('LastSelectedGroup'); nLastTopVisibleGroup := Nm('LastTopVisibleGroup');
  nMaintenanceHistoryDays := Nm('MaintenanceHistoryDays'); nColor := Nm('Color');
  nCustomIcons := Nm('CustomIcons'); nCustomData := Nm('CustomData');
  nEntryTemplatesGroup := Nm('EntryTemplatesGroup'); nEntryTemplatesGroupChanged := Nm('EntryTemplatesGroupChanged');
  nMasterKeyChangeRec := Nm('MasterKeyChangeRec'); nMasterKeyChangeForce := Nm('MasterKeyChangeForce');
  nObfuscation := Nm('DataTransferObfuscation'); nDataTransferObfuscation := nObfuscation;
  nAssociation := Nm('Association'); nWindow := Nm('Window'); nKeystrokeSequence := Nm('KeystrokeSequence');
  nPreviousParentGroup := Nm('PreviousParentGroup'); nQualityCheck := Nm('QualityCheck');
  nItem := Nm('Item'); nIcon := Nm('Icon'); nData := Nm('Data'); nEnabled := Nm('Enabled');
End;

{ --- noeuds --- }

Function NNew(N : LongInt) : PNode;
Var P : PNode;
Begin
  P := Nil;
  GetMem(P, SizeOf(TNode));
  If P = Nil Then
  Begin
    MemFail := True;
    NNew := Nil;
    Exit;
  End;
  FillChar(P^, SizeOf(TNode), 0);
  P^.Nm := N;
  Inc(NodeCount);
  NNew := P;
End;

Procedure NAdd(Par, C : PNode);
Begin
  If (Par = Nil) Or (C = Nil) Then Exit;
  C^.Parent := Par; C^.Next := Nil; C^.Prev := Par^.Last;
  If Par^.Last <> Nil Then Par^.Last^.Next := C Else Par^.First := C;
  Par^.Last := C;
End;

{ C avant B (B enfant de Par ; B = Nil : a la fin) }
Procedure NInsBefore(Par, C, B : PNode);
Begin
  If B = Nil Then
  Begin
    NAdd(Par, C);
    Exit;
  End;
  C^.Parent := Par; C^.Next := B; C^.Prev := B^.Prev;
  If B^.Prev <> Nil Then B^.Prev^.Next := C Else Par^.First := C;
  B^.Prev := C;
End;

Procedure NUnlink(C : PNode);
Var Par : PNode;
Begin
  Par := C^.Parent;
  If Par = Nil Then Exit;
  If C^.Prev <> Nil Then C^.Prev^.Next := C^.Next Else Par^.First := C^.Next;
  If C^.Next <> Nil Then C^.Next^.Prev := C^.Prev Else Par^.Last := C^.Prev;
  C^.Parent := Nil; C^.Next := Nil; C^.Prev := Nil;
End;

Procedure NSetBuf(N : PNode; P : PBytes; L : LongInt);
Begin
  If N^.Txt <> Nil Then
  Begin
    Wipe(N^.Txt, N^.TxtN);
    FreeMem(N^.Txt, N^.TxtN + 1);
  End;
  N^.Txt := Nil; N^.TxtN := 0;
  If L <= 0 Then Exit;
  GetMem(N^.Txt, L + 1);
  If N^.Txt = Nil Then
  Begin
    MemFail := True;
    Exit;
  End;
  Move(P^[0], N^.Txt^[0], L);
  N^.Txt^[L] := 0;
  N^.TxtN := L;
End;

Procedure NSetAttrS(N : PNode; S : String);
Begin
  If N^.Attr <> Nil Then FreeMem(N^.Attr, N^.AttrN + 1);
  N^.Attr := Nil; N^.AttrN := 0;
  If Length(S) = 0 Then Exit;
  GetMem(N^.Attr, Length(S) + 1);
  If N^.Attr = Nil Then Exit;
  Move(S[1], N^.Attr^[0], Length(S));
  N^.AttrN := Length(S);
End;

Procedure NFree(N : PNode);
Var C, D : PNode;
Begin
  If N = Nil Then Exit;
  C := N^.First;
  While C <> Nil Do
  Begin
    D := C^.Next;
    NFree(C);
    C := D;
  End;
  NSetBuf(N, Nil, 0);
  If N^.Attr <> Nil Then FreeMem(N^.Attr, N^.AttrN + 1);
  FillChar(N^, SizeOf(TNode), 0);
  FreeMem(N, SizeOf(TNode));
  Dec(NodeCount);
End;

Function NClone(N : PNode) : PNode;
Var R, C : PNode;
Begin
  R := NNew(N^.Nm);
  If R = Nil Then
  Begin
    NClone := Nil;
    Exit;
  End;
  NSetBuf(R, N^.Txt, N^.TxtN);
  If N^.AttrN > 0 Then NSetAttrS(R, BytesStr(N^.Attr, N^.AttrN));
  R^.Prot := N^.Prot;
  C := N^.First;
  While C <> Nil Do
  Begin
    NAdd(R, NClone(C));
    C := C^.Next;
  End;
  NClone := R;
End;

Function NFind(Par : PNode; N : LongInt) : PNode;
Var C : PNode;
Begin
  NFind := Nil;
  If Par = Nil Then Exit;
  C := Par^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = N Then
    Begin
      NFind := C;
      Exit;
    End;
    C := C^.Next;
  End;
End;

Function NNextSame(C : PNode) : PNode;
Var N : LongInt;
Begin
  N := C^.Nm;
  C := C^.Next;
  While (C <> Nil) And (C^.Nm <> N) Do C := C^.Next;
  NNextSame := C;
End;

{ enfant N de Par (cree a la fin s'il manque) }
Function NChild(Par : PNode; N : LongInt) : PNode;
Var C : PNode;
Begin
  C := NFind(Par, N);
  If C = Nil Then
  Begin
    C := NNew(N);
    NAdd(Par, C);
  End;
  NChild := C;
End;

Function NRaw(N : PNode) : String;
Begin
  If (N = Nil) Or (N^.Txt = Nil) Then NRaw := '' Else NRaw := BytesStr(N^.Txt, N^.TxtN);
End;

Function NText(N : PNode) : String;
Begin
  If (N = Nil) Or (N^.Txt = Nil) Then NText := '' Else NText := Utf8ToCp(N^.Txt, N^.TxtN);
End;

Procedure NSetRaw(N : PNode; S : String);
Begin
  If N = Nil Then Exit;
  If Length(S) = 0 Then NSetBuf(N, Nil, 0) Else NSetBuf(N, @S[1], Length(S));
End;

Procedure NSetCp(N : PNode; S : String);
Begin
  If N = Nil Then Exit;
  XTmp.N := 0;
  CpToUtf8(S, XTmp);
  NSetBuf(N, XTmp.P, XTmp.N);
End;

Function ChildRaw(Par : PNode; N : LongInt) : String;
Begin
  ChildRaw := NRaw(NFind(Par, N));
End;

Function ChildText(Par : PNode; N : LongInt) : String;
Begin
  ChildText := NText(NFind(Par, N));
End;

Procedure SetChildRaw(Par : PNode; N : LongInt; S : String);
Begin
  If Par <> Nil Then NSetRaw(NChild(Par, N), S);
End;

Procedure SetChildCp(Par : PNode; N : LongInt; S : String);
Begin
  If Par <> Nil Then NSetCp(NChild(Par, N), S);
End;

Function ChildBool(Par : PNode; N : LongInt; Def : Boolean) : Boolean;
Var S : String;
Begin
  S := UpStr(ChildRaw(Par, N));
  If S = 'TRUE' Then ChildBool := True
  Else If S = 'FALSE' Then ChildBool := False
  Else ChildBool := Def;
End;

Procedure SetChildBool(Par : PNode; N : LongInt; V : Boolean);
Begin
  If V Then SetChildRaw(Par, N, 'True') Else SetChildRaw(Par, N, 'False');
End;

{ --- attributs (texte brut : ' Nom="valeur" ...') --- }

Function AttrGet(N : PNode; A : String) : String;
Var S, V : String;
    K, J : LongInt;
    Q : Char;
Begin
  AttrGet := '';
  If (N = Nil) Or (N^.AttrN = 0) Then Exit;
  S := BytesStr(N^.Attr, N^.AttrN);
  K := 1;
  While K <= Length(S) Do
  Begin
    While (K <= Length(S)) And (S[K] <= ' ') Do Inc(K);
    J := K;
    While (K <= Length(S)) And (S[K] <> '=') And (S[K] > ' ') Do Inc(K);
    V := Copy(S, J, K - J);
    While (K <= Length(S)) And ((S[K] = '=') Or (S[K] <= ' ')) Do Inc(K);
    If K > Length(S) Then Exit;
    Q := S[K]; Inc(K);
    J := K;
    While (K <= Length(S)) And (S[K] <> Q) Do Inc(K);
    If V = A Then
    Begin
      AttrGet := Copy(S, J, K - J);
      Exit;
    End;
    Inc(K);
  End;
End;

Procedure AttrSet(N : PNode; A, Val_ : String);
Var S, R, V : String;
    K, J, St : LongInt;
    Q : Char;
Begin
  S := BytesStr(N^.Attr, N^.AttrN);
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    St := K;
    While (K <= Length(S)) And (S[K] <= ' ') Do Inc(K);
    J := K;
    While (K <= Length(S)) And (S[K] <> '=') And (S[K] > ' ') Do Inc(K);
    V := Copy(S, J, K - J);
    While (K <= Length(S)) And ((S[K] = '=') Or (S[K] <= ' ')) Do Inc(K);
    If K > Length(S) Then K := Length(S) + 1
    Else
    Begin
      Q := S[K]; Inc(K);
      While (K <= Length(S)) And (S[K] <> Q) Do Inc(K);
      Inc(K);
    End;
    If (V <> A) And (V <> '') Then R := R + Copy(S, St, K - St);
  End;
  If Val_ <> '' Then R := R + ' ' + A + '="' + Val_ + '"';
  NSetAttrS(N, R);
End;

{ valeur protegee : attribut et indicateur }
Procedure NSetProt(N : PNode; P : Boolean);
Begin
  N^.Prot := P;
  If P Then AttrSet(N, 'Protected', 'True') Else AttrSet(N, 'Protected', '');
End;

{ --- lecture --- }

Procedure XAddUtf8(Var B : TBuf; U : LongInt);
Begin
  If U < $80 Then BufAddB(B, U)
  Else If U < $800 Then
  Begin
    BufAddB(B, $C0 Or Sr(U, 6)); BufAddB(B, $80 Or (U And $3F));
  End
  Else If U < $10000 Then
  Begin
    BufAddB(B, $E0 Or Sr(U, 12)); BufAddB(B, $80 Or (Sr(U, 6) And $3F)); BufAddB(B, $80 Or (U And $3F));
  End
  Else
  Begin
    BufAddB(B, $F0 Or Sr(U, 18)); BufAddB(B, $80 Or (Sr(U, 12) And $3F));
    BufAddB(B, $80 Or (Sr(U, 6) And $3F)); BufAddB(B, $80 Or (U And $3F));
  End;
End;

{ texte P[A..B-1] (entites decodees) ajoute a XTxt }
Procedure XText(P : PBytes; A, B : LongInt);
Var K, J, U, D : LongInt;
    E : String;
Begin
  K := A;
  While K < B Do
  Begin
    If P^[K] <> Ord('&') Then
    Begin
      J := K;
      While (K < B) And (P^[K] <> Ord('&')) Do Inc(K);
      BufAdd(XTxt, @P^[J], K - J);
    End
    Else
    Begin
      J := K + 1;
      While (J < B) And (J - K < 12) And (P^[J] <> Ord(';')) Do Inc(J);
      E := BytesStr(@P^[K + 1], J - K - 1);
      If (J < B) And (P^[J] = Ord(';')) Then
      Begin
        If E = 'lt' Then BufAddB(XTxt, Ord('<'))
        Else If E = 'gt' Then BufAddB(XTxt, Ord('>'))
        Else If E = 'amp' Then BufAddB(XTxt, Ord('&'))
        Else If E = 'quot' Then BufAddB(XTxt, Ord('"'))
        Else If E = 'apos' Then BufAddB(XTxt, Ord(''''))
        Else If (Length(E) > 1) And (E[1] = '#') Then
        Begin
          U := 0;
          If (E[2] = 'x') Or (E[2] = 'X') Then
          Begin
            For D := 3 To Length(E) Do
              If E[D] In ['0'..'9'] Then U := U * 16 + Ord(E[D]) - 48
              Else If UpCase(E[D]) In ['A'..'F'] Then U := U * 16 + Ord(UpCase(E[D])) - 55;
          End
          Else
            For D := 2 To Length(E) Do
              If E[D] In ['0'..'9'] Then U := U * 10 + Ord(E[D]) - 48;
          XAddUtf8(XTxt, U);
        End
        Else BufAdd(XTxt, @P^[K], J - K + 1);
        K := J + 1;
      End
      Else
      Begin
        BufAddB(XTxt, Ord('&'));
        Inc(K);
      End;
    End;
  End;
End;

{ fin d'un element : son texte (valeur protegee : Base64, flux interne) }
Procedure XFinish(N : PNode);
Begin
  If N^.First <> Nil Then
  Begin
    XTxt.N := 0;
    Exit;
  End;
  If AttrGet(N, 'Protected') = 'True' Then
  Begin
    XTmp.N := 0;
    B64Dec(XTxt.P, XTxt.N, XTmp);
    StreamXor(XStream, XTmp.P, XTmp.N);
    NSetBuf(N, XTmp.P, XTmp.N);
    Wipe(XTmp.P, XTmp.N);
    N^.Prot := True;
  End
  Else NSetBuf(N, XTxt.P, XTxt.N);
  XTxt.N := 0;
End;

Function XIsSp(C : LongInt) : Boolean;
Begin
  XIsSp := (C = 32) Or (C = 9) Or (C = 10) Or (C = 13);
End;

Function XFindStr(P : PBytes; K, N : LongInt; S : String) : LongInt;
Var J : LongInt;
    Ok : Boolean;
Begin
  While K + Length(S) <= N Do
  Begin
    Ok := True;
    J := 1;
    While Ok And (J <= Length(S)) Do
    Begin
      If P^[K + J - 1] <> Ord(S[J]) Then Ok := False;
      Inc(J);
    End;
    If Ok Then
    Begin
      XFindStr := K;
      Exit;
    End;
    Inc(K);
  End;
  XFindStr := -1;
End;

{ document complet -> arbre (racine #doc) ; Nil si le XML est invalide }
Function XmlParse(P : PBytes; N : LongInt) : PNode;
Var Root, Cur, C : PNode;
    K, J, Q, A : LongInt;
    Self_ : Boolean;
    Nam : String;
Begin
  XmlParse := Nil;
  Root := NNew(nDoc);
  Cur := Root;
  XTxt.N := 0;
  K := 0;
  If (N >= 3) And (P^[0] = $EF) And (P^[1] = $BB) And (P^[2] = $BF) Then K := 3;
  While K < N Do
  Begin
    If P^[K] = Ord('<') Then
    Begin
      If (K + 1 < N) And (P^[K + 1] = Ord('?')) Then
      Begin
        J := XFindStr(P, K, N, '?>');
        If J < 0 Then Break;
        K := J + 2;
      End
      Else If XFindStr(P, K, MinI(N, K + 4), '<!--') = K Then
      Begin
        J := XFindStr(P, K, N, '-->');
        If J < 0 Then Break;
        K := J + 3;
      End
      Else If XFindStr(P, K, MinI(N, K + 9), '<![CDATA[') = K Then
      Begin
        J := XFindStr(P, K, N, ']]>');
        If J < 0 Then Break;
        BufAdd(XTxt, @P^[K + 9], J - K - 9);
        K := J + 3;
      End
      Else If (K + 1 < N) And (P^[K + 1] = Ord('!')) Then
      Begin
        While (K < N) And (P^[K] <> Ord('>')) Do Inc(K);
        Inc(K);
      End
      Else If (K + 1 < N) And (P^[K + 1] = Ord('/')) Then
      Begin
        J := K + 2;
        While (J < N) And (P^[J] <> Ord('>')) Do Inc(J);
        If Cur = Root Then
        Begin
          NFree(Root);
          Exit;
        End;
        XFinish(Cur);
        Cur := Cur^.Parent;
        K := J + 1;
      End
      Else
      Begin
        J := K + 1;
        While (J < N) And Not XIsSp(P^[J]) And (P^[J] <> Ord('>')) And (P^[J] <> Ord('/')) Do Inc(J);
        Nam := BytesStr(@P^[K + 1], J - K - 1);
        A := J;
        Q := 0;
        While (J < N) And ((P^[J] <> Ord('>')) Or (Q <> 0)) Do
        Begin
          If Q = 0 Then
          Begin
            If (P^[J] = Ord('"')) Or (P^[J] = Ord('''')) Then Q := P^[J];
          End
          Else If P^[J] = Q Then Q := 0;
          Inc(J);
        End;
        If J >= N Then
        Begin
          NFree(Root);
          Exit;
        End;
        Self_ := P^[J - 1] = Ord('/');
        C := NNew(Nm(Nam));
        If C = Nil Then
        Begin
          NFree(Root);
          Exit;
        End;
        If Self_ Then NSetAttrS(C, BytesStr(@P^[A], J - 1 - A))
        Else NSetAttrS(C, BytesStr(@P^[A], J - A));
        { attributs sans espaces de fin }
        While (C^.AttrN > 0) And XIsSp(C^.Attr^[C^.AttrN - 1]) Do Dec(C^.AttrN);
        NAdd(Cur, C);
        XTxt.N := 0;
        If Self_ Then XFinish(C) Else Cur := C;
        K := J + 1;
      End;
    End
    Else
    Begin
      J := K;
      While (J < N) And (P^[J] <> Ord('<')) Do Inc(J);
      If Cur <> Root Then XText(P, K, J);
      K := J;
    End;
  End;
  If (Cur <> Root) Or MemFail Then
  Begin
    NFree(Root);
    Exit;
  End;
  XmlParse := Root;
End;

{ --- ecriture --- }

Procedure XEsc(Var O : TBuf; P : PBytes; N : LongInt);
Var K, C : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C := P^[K];
    If C = Ord('&') Then BufAddS(O, '&amp;')
    Else If C = Ord('<') Then BufAddS(O, '&lt;')
    Else If C = Ord('>') Then BufAddS(O, '&gt;')
    Else If C = Ord('"') Then BufAddS(O, '&quot;')
    Else If (C >= 32) Or (C = 9) Or (C = 10) Or (C = 13) Then BufAddB(O, C);
  End;
End;

Procedure XmlWriteNode(Var O : TBuf; N : PNode; Depth : LongInt);
Var K : LongInt;
    C : PNode;
Begin
  For K := 1 To Depth Do BufAddB(O, 9);
  BufAddB(O, Ord('<'));
  BufAddS(O, NmTab[N^.Nm]);
  If N^.AttrN > 0 Then
  Begin
    If N^.Attr^[0] > 32 Then BufAddB(O, 32);
    BufAdd(O, N^.Attr, N^.AttrN);
  End;
  If N^.First <> Nil Then
  Begin
    BufAddB(O, Ord('>')); BufAddB(O, 10);
    C := N^.First;
    While C <> Nil Do
    Begin
      XmlWriteNode(O, C, Depth + 1);
      C := C^.Next;
    End;
    For K := 1 To Depth Do BufAddB(O, 9);
    BufAddS(O, '</' + NmTab[N^.Nm] + '>');
  End
  Else If N^.Prot Then
  Begin
    BufAddB(O, Ord('>'));
    XTmp.N := 0;
    BufAdd(XTmp, N^.Txt, N^.TxtN);
    StreamXor(XStream, XTmp.P, XTmp.N);
    B64Enc(XTmp.P, XTmp.N, O);
    Wipe(XTmp.P, XTmp.N);
    BufAddS(O, '</' + NmTab[N^.Nm] + '>');
  End
  Else If N^.TxtN > 0 Then
  Begin
    BufAddB(O, Ord('>'));
    XEsc(O, N^.Txt, N^.TxtN);
    BufAddS(O, '</' + NmTab[N^.Nm] + '>');
  End
  Else BufAddS(O, ' />');
  BufAddB(O, 10);
End;

Procedure XmlWrite(Var O : TBuf; Doc : PNode);
Var C : PNode;
Begin
  BufAddS(O, '<?xml version="1.0" encoding="utf-8" standalone="yes"?>'#10);
  C := Doc^.First;
  While C <> Nil Do
  Begin
    XmlWriteNode(O, C, 0);
    C := C^.Next;
  End;
End;
{ ==================================================================== }
{ Partie 5 - Format KeePass : cle composite, derivation (AES-KDF,       }
{            Argon2), KDBX 3.1 et 4.x (lecture et ecriture), KDB 1.x    }
{            (lecture)                                                  }
{ ==================================================================== }

Const
  kdAes = 1; kdArgon2d = 2; kdArgon2id = 3;
  UuAes : Array[0..15] Of Byte = ($31, $C1, $F2, $E6, $BF, $71, $43, $50, $BE, $58, $05, $21, $6A, $FC, $5A, $FF);
  UuChaCha : Array[0..15] Of Byte = ($D6, $03, $8A, $2B, $8B, $6F, $4C, $B5, $A5, $24, $33, $9A, $31, $DB, $B5, $9A);
  UuTwofish : Array[0..15] Of Byte = ($AD, $68, $F2, $9F, $57, $6F, $4B, $B9, $A3, $6A, $D4, $7A, $F9, $65, $34, $6C);
  UuAesKdf : Array[0..15] Of Byte = ($C9, $D9, $F3, $9A, $62, $8A, $44, $60, $BF, $74, $0D, $08, $C1, $8A, $4F, $EA);
  UuArgon2d : Array[0..15] Of Byte = ($EF, $63, $6D, $DF, $8C, $29, $44, $4B, $91, $F7, $A9, $A4, $03, $E3, $0A, $0C);
  UuArgon2id : Array[0..15] Of Byte = ($9E, $29, $8B, $19, $56, $DB, $47, $73, $B2, $3D, $FC, $3E, $C6, $F0, $A1, $E6);
  Salsa20Iv : Array[0..7] Of Byte = ($E8, $30, $09, $4B, $97, $20, $5D, $2A);
  { memoire d'Argon2 que Cleorium accepte d'allouer (Ko) }
  ArgMaxK = 1048576;         { 1 Go : au-dela, refuse sans essayer d'allouer }

Var
  { base ouverte }
  DbDoc : PNode;
  DbOpen, DbDirty : Boolean;
  DbFile : String;
  DbFmt : LongInt;                 { 4 : KDBX 4.x ; 3 : KDBX 3.1 ; 1 : KDB 1.x (lu, enregistre en KDBX 4) }
  DbMajor, DbMinor : LongInt;
  DbCipher : LongInt;
  DbGzip : Boolean;
  DbKdf : LongInt;
  DbRounds : LongInt;               { AES-KDF : nombre de tours }
  DbSalt : Array[0..63] Of Byte;    { graine d'AES-KDF ou sel d'Argon2 }
  DbSaltN : LongInt;
  DbArgM, DbArgT, DbArgP, DbArgV : LongInt;   { Argon2 : Ko, iterations, voies, version }
  DbArgK, DbArgA : TBuf;            { Argon2 : secret et donnees associees (rares) }
  DbPubData : TBuf;                 { donnees publiques personnalisees (KDBX 4), gardees telles quelles }
  DbComp : TB32;                    { cle composite }
  DbTrans : TB32;                   { cle derivee (pour les parametres courants) }
  DbTransOk : Boolean;
  { pieces jointes }
  BinN : LongInt;
  BinD : Array[0..MaxBin - 1] Of TBuf;
  BinP : Array[0..MaxBin - 1] Of Boolean;
  { cle saisie }
  KeyPw : TBuf;                     { mot de passe (UTF-8) }
  KeyHasPw, KeyHasFile : Boolean;
  KeyFileH : TB32;                  { les 32 octets du fichier cle }
  KdfPrepOk : Boolean;
  KdfIn, KdfOut : TB32;
  KdfRc : LongInt;                  { 0 bon, 1 arrete, 2 erreur }
  KdfActive : Boolean;              { un calcul est en cours (fil) }
  { interface : la derivation passe par une boite de progression }
  UiActive : Boolean;

{ --- cle composite --- }

Function HexVal(C : LongInt) : LongInt;
Begin
  If (C >= 48) And (C <= 57) Then HexVal := C - 48
  Else If (C >= 65) And (C <= 70) Then HexVal := C - 55
  Else If (C >= 97) And (C <= 102) Then HexVal := C - 87
  Else HexVal := -1;
End;

{ fichier cle : XML 1.0 (Base64) ou 2.0 (hexadecimal + empreinte),
  32 octets bruts, 64 caracteres hexadecimaux, sinon SHA-256 du fichier }
Function KeyFileLoad(Name : String; Var K : TB32) : Boolean;
Var F, T : TBuf;
    A, B, I, J, V, W : LongInt;
    Ok : Boolean;
    H : TB32;
    Hs : String;
Begin
  KeyFileLoad := False;
  BufInit(F); BufInit(T);
  If Not ReadFileBuf(Name, F) Then
  Begin
    DbErr := 'Fichier cl'#130' introuvable : ' + Name;
    Exit;
  End;
  If F.N = 0 Then
  Begin
    DbErr := 'Le fichier cl'#130' est vide.';
    BufFree(F);
    Exit;
  End;
  If F.N = 32 Then
  Begin
    Move(F.P^[0], K, 32);
    KeyFileLoad := True;
    BufFree(F);
    Exit;
  End;
  If F.N = 64 Then
  Begin
    Ok := True;
    For I := 0 To 63 Do
      If HexVal(F.P^[I]) < 0 Then Ok := False;
    If Ok Then
    Begin
      For I := 0 To 31 Do K[I] := HexVal(F.P^[I * 2]) * 16 + HexVal(F.P^[I * 2 + 1]);
      KeyFileLoad := True;
      BufFree(F);
      Exit;
    End;
  End;
  { XML de KeePass : <KeyFile> ... <Data ...>...</Data> }
  A := XFindStr(F.P, 0, F.N, '<KeyFile>');
  If A >= 0 Then
  Begin
    B := XFindStr(F.P, A, F.N, '<Data');
    I := XFindStr(F.P, A, F.N, '<Version>2.0');
    If B >= 0 Then
    Begin
      J := B;
      While (J < F.N) And (F.P^[J] <> Ord('>')) Do Inc(J);
      Hs := '';
      W := XFindStr(F.P, B, J, 'Hash="');
      If W >= 0 Then Hs := BytesStr(@F.P^[W + 6], 8);
      Inc(J);
      B := XFindStr(F.P, J, F.N, '</Data>');
      If B > J Then
      Begin
        If I >= 0 Then
        Begin
          { version 2.0 : hexadecimal (espaces permis) }
          V := 0;
          For W := J To B - 1 Do
            If HexVal(F.P^[W]) >= 0 Then
            Begin
              If (V And 1) = 0 Then BufAddB(T, HexVal(F.P^[W]) * 16)
              Else T.P^[T.N - 1] := T.P^[T.N - 1] + HexVal(F.P^[W]);
              Inc(V);
            End;
          If T.N = 32 Then
          Begin
            Sha256(T.P, 32, H);
            If (Hs <> '') And (UpStr(HexStr(@H, 4)) <> UpStr(Hs)) Then
            Begin
              DbErr := 'Fichier cl'#130' 2.0 alt'#130'r'#130' (empreinte fausse).';
              BufFree(F); BufFree(T);
              Exit;
            End;
            Move(T.P^[0], K, 32);
            KeyFileLoad := True;
            BufFree(F); BufFree(T);
            Exit;
          End;
        End
        Else
        Begin
          B64Dec(@F.P^[J], B - J, T);
          If T.N = 32 Then
          Begin
            Move(T.P^[0], K, 32);
            KeyFileLoad := True;
            BufFree(F); BufFree(T);
            Exit;
          End;
        End;
      End;
    End;
  End;
  Sha256(F.P, F.N, K);
  KeyFileLoad := True;
  BufFree(F); BufFree(T);
End;

{ fichier cle XML 2.0 (32 octets aleatoires) }
Function KeyFileCreate(Name : String) : Boolean;
Var O : TBuf;
    K, H : TB32;
    I : LongInt;
    S : String;
Begin
  BufInit(O);
  RandBytes(@K, 32);
  Sha256(@K, 32, H);
  BufAddS(O, '<?xml version="1.0" encoding="utf-8"?>'#13#10'<KeyFile>'#13#10#9'<Meta>'#13#10);
  BufAddS(O, #9#9'<Version>2.0</Version>'#13#10#9'</Meta>'#13#10#9'<Key>'#13#10);
  BufAddS(O, #9#9'<Data Hash="' + UpStr(HexStr(@H, 4)) + '">'#13#10);
  For I := 0 To 1 Do
  Begin
    S := UpStr(HexStr(@K[I * 16], 4)) + ' ' + UpStr(HexStr(@K[I * 16 + 4], 4)) + ' ' +
         UpStr(HexStr(@K[I * 16 + 8], 4)) + ' ' + UpStr(HexStr(@K[I * 16 + 12], 4));
    BufAddS(O, #9#9#9 + S + #13#10);
  End;
  BufAddS(O, #9#9'</Data>'#13#10#9'</Key>'#13#10'</KeyFile>'#13#10);
  KeyFileCreate := WriteFileBuf(Name, O.P, O.N);
  FillChar(K, 32, 0);
  BufFree(O);
End;

Procedure KeySetPassword(S : String);
Begin
  KeyPw.N := 0;
  CpToUtf8(S, KeyPw);
  KeyHasPw := True;
End;

Procedure KeyClear;
Begin
  BufFree(KeyPw);
  KeyHasPw := False; KeyHasFile := False;
  FillChar(KeyFileH, 32, 0);
End;

Procedure KeyComposite(Var C : TB32);
Var S : TSha;
    H : TB32;
Begin
  ShaInit(S);
  If KeyHasPw Then
  Begin
    Sha256(KeyPw.P, KeyPw.N, H);
    ShaUpd(S, @H, 32);
  End;
  If KeyHasFile Then ShaUpd(S, @KeyFileH, 32);
  ShaFinal(S, C);
  FillChar(H, 32, 0);
End;

{ --- derivation de la cle --- }

{ allocations et controles (fil principal) avant KdfCompute }
Function KdfPrepare : Boolean;
Var Blocks : LongInt;
Begin
  KdfPrepare := False;
  KdfPrepOk := False;
  KdfProg := 0; KdfStop := 0;
  If DbKdf = kdAes Then
  Begin
    If DbSaltN <> 32 Then
    Begin
      DbErr := 'Graine d''AES-KDF invalide.';
      Exit;
    End;
  End
  Else
  Begin
    If (DbArgP < 1) Or (DbArgP > 64) Or (DbArgT < 1) Or (DbSaltN < 8) Or (DbArgK.N > 64) Or (DbArgA.N > 64) Then
    Begin
      DbErr := 'Param'#138'tres d''Argon2 invalides.';
      Exit;
    End;
    If DbArgM > ArgMaxK Then
    Begin
      DbErr := 'Argon2 demande ' + IStr(DbArgM Div 1024) + ' Mo de m'#130'moire ; ' + AppName +
               ' en accepte au plus ' + IStr(ArgMaxK Div 1024) + ' Mo.';
      Exit;
    End;
    ArgType := 0;
    If DbKdf = kdArgon2id Then ArgType := 2;
    ArgVer := DbArgV; ArgMemK := DbArgM; ArgIter := DbArgT; ArgPar := DbArgP; ArgOutN := 32;
    ArgSaltN := DbSaltN; Move(DbSalt, ArgSalt, DbSaltN);
    ArgSecN := DbArgK.N; If ArgSecN > 0 Then Move(DbArgK.P^[0], ArgSec, ArgSecN);
    ArgAdN := DbArgA.N; If ArgAdN > 0 Then Move(DbArgA.P^[0], ArgAd, ArgAdN);
    Blocks := ArgBlockCount;
    ArgMem := PLongs(BigAlloc(Blocks * 1024));
    If ArgMem = Nil Then
    Begin
      DbErr := 'M'#130'moire insuffisante pour Argon2 : ' + IStr(Blocks Div 1024) + ' Mo n'#130'cessaires.';
      Exit;
    End;
  End;
  KdfPrepOk := True;
  KdfPrepare := True;
End;

{ calcul seul (sans chaine : peut tourner dans un fil) ; KdfIn -> KdfOut }
Procedure KdfCompute;
Var A : TAes;
    B : Array[0..31] Of Byte;
    R : LongInt;
Begin
  KdfRc := 2;
  If Not KdfPrepOk Then Exit;
  If DbKdf = kdAes Then
  Begin
    AesKey(A, @DbSalt);
    Move(KdfIn, B, 32);
    R := 0;
    While R < DbRounds Do
    Begin
      AesEnc(A, @B[0]); AesEnc(A, @B[16]);
      Inc(R);
      If (R And 4095) = 0 Then
      Begin
        KdfProg := MinI(999, R Div (DbRounds Div 1000 + 1));
        If KdfStop <> 0 Then
        Begin
          KdfRc := 1;
          FillChar(A, SizeOf(A), 0);
          Exit;
        End;
      End;
    End;
    Sha256(@B, 32, KdfOut);
    FillChar(A, SizeOf(A), 0); FillChar(B, 32, 0);
    KdfRc := 0;
  End
  Else
  Begin
    Move(KdfIn, ArgPwd, 32); ArgPwdN := 32;
    KdfRc := Argon2Run;
    If KdfRc = 0 Then Move(ArgOut, KdfOut, 32);
    FillChar(ArgPwd, 32, 0); FillChar(ArgOut, 64, 0);
  End;
  KdfProg := 1000;
End;

Procedure KdfCleanup;
Begin
  If ArgMem <> Nil Then
  Begin
    BigFree(PBytes(ArgMem), ArgBlockCount * 1024);
    ArgMem := Nil;
  End;
  KdfPrepOk := False;
End;

{ boite de progression de l'interface (partie PM) }
Function UiRunKdf : Boolean; Forward;

{ cle derivee de DbComp pour les parametres courants (DbTrans) }
Function KdfRun : Boolean;
Begin
  KdfRun := False;
  If DbTransOk Then
  Begin
    KdfRun := True;
    Exit;
  End;
  If Not KdfPrepare Then Exit;
  KdfIn := DbComp;
  If UiActive Then
  Begin
    If Not UiRunKdf Then
    Begin
      KdfCleanup;
      If KdfRc = 1 Then DbErr := 'Calcul de la cl'#130' interrompu.'
      Else If DbErr = '' Then DbErr := 'Erreur pendant le calcul de la cl'#130'.';
      Exit;
    End;
  End
  Else KdfCompute;
  KdfCleanup;
  If KdfRc <> 0 Then
  Begin
    DbErr := 'Erreur pendant le calcul de la cl'#130'.';
    Exit;
  End;
  DbTrans := KdfOut;
  FillChar(KdfOut, 32, 0); FillChar(KdfIn, 32, 0);
  DbTransOk := True;
  KdfRun := True;
End;

{ --- dictionnaire de variantes (KDBX 4) --- }

Function VdParse(P : PBytes; N : LongInt) : Boolean;
Var K, T, KL, VL : LongInt;
    Key : String;
Begin
  VdParse := False;
  If (N < 2) Or (P^[1] <> 1) Then Exit;
  K := 2;
  DbKdf := 0;
  While K < N Do
  Begin
    T := P^[K]; Inc(K);
    If T = 0 Then Break;
    If K + 4 > N Then Exit;
    KL := G32(P, K); K := K + 4;
    If (KL < 0) Or (K + KL + 4 > N) Then Exit;
    Key := BytesStr(@P^[K], KL); K := K + KL;
    VL := G32(P, K); K := K + 4;
    If (VL < 0) Or (K + VL > N) Then Exit;
    If (Key = '$UUID') And (VL = 16) Then
    Begin
      If SameBytes(@P^[K], @UuAesKdf, 16) Then DbKdf := kdAes
      Else If SameBytes(@P^[K], @UuArgon2d, 16) Then DbKdf := kdArgon2d
      Else If SameBytes(@P^[K], @UuArgon2id, 16) Then DbKdf := kdArgon2id;
    End
    Else If (Key = 'R') And (VL = 8) Then
    Begin
      DbRounds := G32(P, K);
      If (G32(P, K + 4) <> 0) Or (DbRounds < 0) Then DbRounds := $7FFFFFFF;
    End
    Else If (Key = 'S') And (VL <= 64) Then
    Begin
      Move(P^[K], DbSalt, VL); DbSaltN := VL;
    End
    Else If (Key = 'P') And (VL = 4) Then DbArgP := G32(P, K)
    Else If (Key = 'M') And (VL = 8) Then
    Begin
      If G32(P, K + 4) <> 0 Then DbArgM := $7FFFFFFF Else DbArgM := Sr(G32(P, K), 10);
    End
    Else If (Key = 'I') And (VL = 8) Then
    Begin
      DbArgT := G32(P, K);
      If (G32(P, K + 4) <> 0) Or (DbArgT < 0) Then DbArgT := $7FFFFFFF;
    End
    Else If (Key = 'V') And (VL = 4) Then DbArgV := G32(P, K)
    Else If Key = 'K' Then
    Begin
      DbArgK.N := 0; BufAdd(DbArgK, @P^[K], VL);
    End
    Else If Key = 'A' Then
    Begin
      DbArgA.N := 0; BufAdd(DbArgA, @P^[K], VL);
    End;
    K := K + VL;
  End;
  VdParse := DbKdf <> 0;
End;

Procedure VdItem(Var O : TBuf; T : LongInt; Key : String; P : PBytes; N : LongInt);
Begin
  BufAddB(O, T);
  BufAdd32(O, Length(Key)); BufAddS(O, Key);
  BufAdd32(O, N); BufAdd(O, P, N);
End;

Procedure VdItem32(Var O : TBuf; T : LongInt; Key : String; V : LongInt);
Var B : Array[0..3] Of Byte;
Begin
  S32(@B, 0, V);
  VdItem(O, T, Key, @B, 4);
End;

Procedure VdItem64(Var O : TBuf; Key : String; Lo, Hi : LongInt);
Var B : Array[0..7] Of Byte;
Begin
  S32(@B, 0, Lo); S32(@B, 4, Hi);
  VdItem(O, 5, Key, @B, 8);
End;

Procedure VdBuild(Var O : TBuf);
Begin
  BufAdd16(O, $0100);
  If DbKdf = kdAes Then
  Begin
    VdItem(O, $42, '$UUID', @UuAesKdf, 16);
    VdItem64(O, 'R', DbRounds, 0);
    VdItem(O, $42, 'S', @DbSalt, DbSaltN);
  End
  Else
  Begin
    If DbKdf = kdArgon2id Then VdItem(O, $42, '$UUID', @UuArgon2id, 16)
    Else VdItem(O, $42, '$UUID', @UuArgon2d, 16);
    VdItem(O, $42, 'S', @DbSalt, DbSaltN);
    VdItem32(O, 4, 'P', DbArgP);
    VdItem64(O, 'M', DbArgM Shl 10, Sr(DbArgM, 22));
    VdItem64(O, 'I', DbArgT, 0);
    VdItem32(O, 4, 'V', DbArgV);
    If DbArgK.N > 0 Then VdItem(O, $42, 'K', DbArgK.P, DbArgK.N);
    If DbArgA.N > 0 Then VdItem(O, $42, 'A', DbArgA.P, DbArgA.N);
  End;
  BufAddB(O, 0);
End;

{ --- cles de bloc (KDBX 4) --- }

Procedure BlockKey(Var HKey : TB64; IdxLo, IdxHi : LongInt; Var K : TB64);
Var C : TSha5;
    B : Array[0..7] Of Byte;
Begin
  S32(@B, 0, IdxLo); S32(@B, 4, IdxHi);
  Sha5Init(C);
  Sha5Upd(C, @B, 8);
  Sha5Upd(C, @HKey, 64);
  Sha5Final(C, K);
End;

{ cle de chiffrement (SHA-256(graine . cle derivee)) et cle HMAC }
Procedure DbKeys(Seed : PBytes; Var EncKey : TB32; Var HKey : TB64);
Var C : TSha;
    C5 : TSha5;
    One : Array[0..0] Of Byte;
Begin
  ShaInit(C);
  ShaUpd(C, Seed, 32);
  ShaUpd(C, @DbTrans, 32);
  ShaFinal(C, EncKey);
  One[0] := 1;
  Sha5Init(C5);
  Sha5Upd(C5, Seed, 32);
  Sha5Upd(C5, @DbTrans, 32);
  Sha5Upd(C5, @One, 1);
  Sha5Final(C5, HKey);
End;

{ --- pieces jointes --- }

Procedure BinClear;
Var K : LongInt;
Begin
  For K := 0 To BinN - 1 Do BufFree(BinD[K]);
  BinN := 0;
End;

Function BinAdd(P : PBytes; N : LongInt; Pr : Boolean) : LongInt;
Begin
  BinAdd := -1;
  If BinN >= MaxBin Then Exit;
  BufInit(BinD[BinN]);
  BufAdd(BinD[BinN], P, N);
  If N = 0 Then BufNeed(BinD[BinN], 1);
  BinP[BinN] := Pr;
  BinAdd := BinN;
  Inc(BinN);
End;

{ --- dates : secondes depuis 0001-01-01 en (jours, secondes du jour) --- }

Function DaysFromCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe, Mp : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mp := M - 3 Else Mp := M + 9;
  Doy := (153 * Mp + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFromCivil := Era * 146097 + Doe - 306;
End;

Procedure CivilFromDays(Z : LongInt; Var Y, M, D : LongInt);
Var Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z := Z + 306;
  If Z < 0 Then Z := 0;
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

Var
  { decalage de l'heure locale (secondes) : locale = UTC + TzOff. Les dates
    des bases sont en UTC ; l'affichage et la saisie sont en heure locale }
  TzOff : LongInt;

Procedure DayNorm(Var Days, Secs : LongInt);
Begin
  While Secs < 0 Do
  Begin
    Secs := Secs + 86400; Dec(Days);
  End;
  While Secs >= 86400 Do
  Begin
    Secs := Secs - 86400; Inc(Days);
  End;
End;

{ date du systeme en UTC (jours, secondes) }
Procedure NowDays(Var Days, Secs : LongInt);
{$IFDEF OS2PC}
Var T : Array[0..11] Of Byte;
    Tz : LongInt;
{$ELSE}
Var Y, Mo, D, Dw, H, Mi, S, C : Word;
{$ENDIF}
Begin
{$IFDEF OS2PC}
  FillChar(T, 12, 0);
  Dummy := DosGetDateTime(LongInt(@T));
  Days := DaysFromCivil(G16(@T, 6), T[5], T[4]);
  Secs := T[0] * 3600 + T[1] * 60 + T[2];
  { fuseau d'OS2-Zero : minutes a ajouter a UTC pour avoir l'heure
    locale (-300 : heure normale de l'Est) ; -1 : inconnu }
  Tz := G16(@T, 8);
  If Tz >= 32768 Then Tz := Tz - 65536;
  If (Tz <> -1) And (Tz > -1000) And (Tz < 1000) Then TzOff := Tz * 60 Else TzOff := 0;
  Secs := Secs - TzOff;
  DayNorm(Days, Secs);
{$ELSE}
  GetDate(Y, Mo, D, Dw);
  GetTime(H, Mi, S, C);
  Days := DaysFromCivil(Y, Mo, D);
  Secs := LongInt(H) * 3600 + Mi * 60 + S;
{$ENDIF}
End;

{ texte d'une date du XML (ISO ou Base64 de KDBX 4) -> jours, secondes }
Function DateParse(S : String; Var Days, Secs : LongInt) : Boolean;
Var B : TBuf;
    Lo, Hi, Y, M, D, E, H, Mi, Sc, Q, R, K : LongInt;
Begin
  DateParse := False;
  Days := 0; Secs := 0;
  S := Trim(S);
  If S = '' Then Exit;
  If (Length(S) >= 19) And (S[5] = '-') And (S[11] = 'T') Then
  Begin
    Val(Copy(S, 1, 4), Y, E); Val(Copy(S, 6, 2), M, E); Val(Copy(S, 9, 2), D, E);
    Val(Copy(S, 12, 2), H, E); Val(Copy(S, 15, 2), Mi, E); Val(Copy(S, 18, 2), Sc, E);
    If (Y < 1) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Exit;
    Days := DaysFromCivil(Y, M, D);
    Secs := H * 3600 + Mi * 60 + Sc;
    DateParse := True;
    Exit;
  End;
  BufInit(B);
  B64Dec(@S[1], Length(S), B);
  If B.N = 8 Then
  Begin
    Lo := G32(B.P, 0); Hi := G32(B.P, 4);
    If (Hi >= 0) And (Hi < 4194304) Then
    Begin
      { division longue de (Hi:Lo) par 86400, octet par octet, sans flottant }
      Q := 0; R := 0;
      For K := 7 DownTo 0 Do
      Begin
        R := R * 256 + B.P^[K];
        Q := Q * 256 + R Div 86400;
        R := R Mod 86400;
      End;
      Days := Q; Secs := R;
      DateParse := True;
    End;
  End;
  BufFree(B);
End;

Function DateIso(Days, Secs : LongInt) : String;
Var Y, M, D : LongInt;
    S : String;
Begin
  CivilFromDays(Days, Y, M, D);
  S := IStr(Y);
  While Length(S) < 4 Do S := '0' + S;
  DateIso := S + '-' + IStr2(M) + '-' + IStr2(D) + 'T' + IStr2(Secs Div 3600) + ':' + IStr2((Secs Div 60) Mod 60) +
             ':' + IStr2(Secs Mod 60) + 'Z';
End;

Function DateB64(Days, Secs : LongInt) : String;
Var X, Hi, Lo : LongInt;
    B : Array[0..7] Of Byte;
    O : TBuf;
Begin
  { secondes depuis 0001-01-01 = Days * 675 * 128 + Secs, en 64 bits }
  If Days < 0 Then Days := 0;
  X := Days * 675;
  Hi := Sr(X, 25);
  Lo := X Shl 7;
  X := Lo + Secs;
  If ULess(X, Lo) Then Inc(Hi);
  Lo := X;
  S32(@B, 0, Lo); S32(@B, 4, Hi);
  BufInit(O);
  B64Enc(@B, 8, O);
  DateB64 := BytesStr(O.P, O.N);
  BufFree(O);
End;

{ date dans l'encodage du format courant }
Function DateStr(Days, Secs : LongInt) : String;
Begin
  If DbFmt = 3 Then DateStr := DateIso(Days, Secs) Else DateStr := DateB64(Days, Secs);
End;

Function NowStr : String;
Var D, S : LongInt;
Begin
  NowDays(D, S);
  NowStr := DateStr(D, S);
End;

{ affichage : AAAA-MM-JJ HH:MM }
Function DateShow(S : String) : String;
Var D, Sc, Y, M, Dd : LongInt;
Begin
  If Not DateParse(S, D, Sc) Then
  Begin
    DateShow := '';
    Exit;
  End;
  { en heure locale }
  Sc := Sc + TzOff;
  DayNorm(D, Sc);
  CivilFromDays(D, Y, M, Dd);
  DateShow := IStr(Y) + '-' + IStr2(M) + '-' + IStr2(Dd) + ' ' + IStr2(Sc Div 3600) + ':' + IStr2((Sc Div 60) Mod 60);
End;

{ toutes les dates de l'arbre dans l'encodage du format courant }
Function IsDateName(N : LongInt) : Boolean;
Begin
  IsDateName := (N = nCreationTime) Or (N = nLastModificationTime) Or (N = nLastAccessTime) Or
    (N = nExpiryTime) Or (N = nLocationChanged) Or (N = nDeletionTime) Or (N = nDatabaseNameChanged) Or
    (N = nDatabaseDescriptionChanged) Or (N = nDefaultUserNameChanged) Or (N = nMasterKeyChanged) Or
    (N = nRecycleBinChanged) Or (N = nEntryTemplatesGroupChanged) Or (N = nSettingsChanged);
End;

Procedure DatesConvert(N : PNode);
Var C : PNode;
    D, S : LongInt;
Begin
  C := N^.First;
  While C <> Nil Do
  Begin
    If (C^.First = Nil) And IsDateName(C^.Nm) And (C^.TxtN > 0) And Not C^.Prot Then
      If DateParse(NRaw(C), D, S) Then NSetRaw(C, DateStr(D, S));
    If C^.First <> Nil Then DatesConvert(C);
    C := C^.Next;
  End;
End;

{ --- en-tete --- }

Var
  HdCipher, HdGzip, HdStreamId : LongInt;
  HdSeed : Array[0..31] Of Byte;
  HdIv : Array[0..15] Of Byte;
  HdIvN : LongInt;
  HdProtKey : TBuf;           { cle du flux interne (KDBX 3.1) }
  HdStart : TB32;             { octets de depart (KDBX 3.1) }
  HdEnd : LongInt;            { fin de l'en-tete dans le fichier }

Function CipherOf(P : PBytes) : LongInt;
Begin
  If SameBytes(P, @UuAes, 16) Then CipherOf := ciAes
  Else If SameBytes(P, @UuChaCha, 16) Then CipherOf := ciChaCha
  Else If SameBytes(P, @UuTwofish, 16) Then CipherOf := ciTwofish
  Else CipherOf := 0;
End;

Function HeaderParse(Var F : TBuf) : Boolean;
Var K, Id, Sz, Ver : LongInt;
Begin
  HeaderParse := False;
  Ver := G32(F.P, 8);
  DbMinor := Ver And $FFFF; DbMajor := Sr(Ver, 16);
  If (DbMajor < 3) Or (DbMajor > 4) Then
  Begin
    DbErr := 'Version du format KDBX non prise en charge : ' + IStr(DbMajor) + '.' + IStr(DbMinor);
    Exit;
  End;
  HdCipher := 0; HdGzip := 0; HdStreamId := 0; HdIvN := 0;
  DbSaltN := 0; DbKdf := 0; DbArgV := $13;
  HdProtKey.N := 0; DbPubData.N := 0; DbArgK.N := 0; DbArgA.N := 0;
  K := 12;
  Repeat
    If K + 3 > F.N Then
    Begin
      DbErr := 'En-t'#136'te du fichier tronqu'#130'.';
      Exit;
    End;
    Id := F.P^[K];
    If DbMajor >= 4 Then
    Begin
      Sz := G32(F.P, K + 1); K := K + 5;
    End
    Else
    Begin
      Sz := G16(F.P, K + 1); K := K + 3;
    End;
    If (Sz < 0) Or (K + Sz > F.N) Then
    Begin
      DbErr := 'En-t'#136'te du fichier invalide.';
      Exit;
    End;
    Case Id Of
      2 : If Sz = 16 Then HdCipher := CipherOf(@F.P^[K]);
      3 : If Sz >= 4 Then HdGzip := G32(F.P, K);
      4 : If Sz = 32 Then Move(F.P^[K], HdSeed, 32);
      5 : If Sz = 32 Then
          Begin
            Move(F.P^[K], DbSalt, 32); DbSaltN := 32; DbKdf := kdAes;
          End;
      6 : If Sz = 8 Then
          Begin
            DbRounds := G32(F.P, K);
            If (G32(F.P, K + 4) <> 0) Or (DbRounds < 0) Then DbRounds := $7FFFFFFF;
          End;
      7 : If Sz <= 16 Then
          Begin
            Move(F.P^[K], HdIv, Sz); HdIvN := Sz;
          End;
      8 : BufAdd(HdProtKey, @F.P^[K], Sz);
      9 : If Sz = 32 Then Move(F.P^[K], HdStart, 32);
      10 : If Sz >= 4 Then HdStreamId := G32(F.P, K);
      11 : If Not VdParse(@F.P^[K], Sz) Then
           Begin
             DbErr := 'Fonction de d'#130'rivation de cl'#130' inconnue.';
             Exit;
           End;
      12 : BufAdd(DbPubData, @F.P^[K], Sz);
    End;
    K := K + Sz;
  Until Id = 0;
  HdEnd := K;
  If HdCipher = 0 Then
  Begin
    DbErr := 'Algorithme de chiffrement inconnu.';
    Exit;
  End;
  If DbKdf = 0 Then
  Begin
    DbErr := 'Param'#138'tres de d'#130'rivation absents.';
    Exit;
  End;
  If ((HdCipher = ciChaCha) And (HdIvN <> 12)) Or ((HdCipher <> ciChaCha) And (HdIvN <> 16)) Then
  Begin
    DbErr := 'Vecteur d''initialisation invalide.';
    Exit;
  End;
  HeaderParse := True;
End;

{ --- dechiffrement du contenu --- }

Function DecryptPayload(Var B : TBuf; Var EncKey : TB32) : Boolean;
Var S : TStream;
Begin
  DecryptPayload := False;
  If HdCipher = ciChaCha Then
  Begin
    ChaInit(S, @EncKey, @HdIv, 0);
    StreamXor(S, B.P, B.N);
    FillChar(S, SizeOf(S), 0);
    DecryptPayload := True;
  End
  Else DecryptPayload := CbcDecrypt(HdCipher, @EncKey, @HdIv, B);
End;

Procedure InnerStreamInit(Id : LongInt; P : PBytes; N : LongInt);
Var H : TB32;
    H5 : TB64;
Begin
  FillChar(XStream, SizeOf(XStream), 0);
  If Id = 2 Then
  Begin
    Sha256(P, N, H);
    SalsaInit(XStream, @H, @Salsa20Iv);
  End
  Else If Id = 3 Then
  Begin
    Sha512(P, N, H5);
    ChaInit(XStream, @H5, @H5[32], 0);
  End;
  FillChar(H, 32, 0); FillChar(H5, 64, 0);
End;

Procedure DbReset;
Begin
  If DbDoc <> Nil Then NFree(DbDoc);
  DbDoc := Nil;
  BinClear;
  DbOpen := False; DbDirty := False;
  FillChar(DbComp, 32, 0); FillChar(DbTrans, 32, 0); DbTransOk := False;
  DbPubData.N := 0; DbArgK.N := 0; DbArgA.N := 0;
End;

{ pieces jointes de Meta/Binaries (KDBX 3.1) -> table, noeud retire }
Procedure Kdbx3Binaries;
Var M, Bs, C : PNode;
    Id : LongInt;
    T, U : TBuf;
Begin
  M := NFind(NFind(DbDoc, nKeePassFile), nMeta);
  Bs := NFind(M, nBinaries);
  If Bs = Nil Then Exit;
  BufInit(T); BufInit(U);
  C := Bs^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nBinary Then
    Begin
      Id := StrToIntDef(AttrGet(C, 'ID'), -1);
      T.N := 0;
      If C^.Prot Then BufAdd(T, C^.Txt, C^.TxtN) Else B64Dec(C^.Txt, C^.TxtN, T);
      If AttrGet(C, 'Compressed') = 'True' Then
      Begin
        U.N := 0;
        If GunzipBuf(T.P, T.N, U) Then BufCopy(T, U);
      End;
      If (Id >= 0) And (Id < MaxBin) Then
      Begin
        While BinN <= Id Do BinAdd(Nil, 0, False);
        BinD[Id].N := 0;
        BufAdd(BinD[Id], T.P, T.N);
        BinP[Id] := C^.Prot;
      End;
    End;
    C := C^.Next;
  End;
  NUnlink(Bs);
  NFree(Bs);
  BufFree(T); BufFree(U);
End;

Function DbFromXml(P : PBytes; N : LongInt) : Boolean;
Begin
  DbFromXml := False;
  DbDoc := XmlParse(P, N);
  If (DbDoc = Nil) Or (NFind(DbDoc, nKeePassFile) = Nil) Then
  Begin
    DbErr := 'Contenu XML invalide (cl'#130' juste, mais donn'#130'es illisibles).';
    Exit;
  End;
  DbFromXml := True;
End;

Function KdbxLoad(Var F : TBuf) : Boolean;
Var EncKey : TB32;
    HKey, BK : TB64;
    H : TB32;
    Ci, Co : TSha;
    C, Z : TBuf;
    K, Idx, Sz, Id, Ok : LongInt;
    B4 : Array[0..11] Of Byte;
Begin
  KdbxLoad := False;
  If Not HeaderParse(F) Then Exit;
  KeyComposite(DbComp);
  DbTransOk := False;
  BufInit(C); BufInit(Z);
  If DbMajor >= 4 Then
  Begin
    If HdEnd + 64 > F.N Then
    Begin
      DbErr := 'Fichier tronqu'#130'.';
      Exit;
    End;
    Sha256(F.P, HdEnd, H);
    If Not SameBytes(@H, @F.P^[HdEnd], 32) Then
    Begin
      DbErr := 'En-t'#136'te alt'#130'r'#130' (empreinte SHA-256 fausse).';
      Exit;
    End;
    If Not KdfRun Then Exit;
    DbKeys(@HdSeed, EncKey, HKey);
    BlockKey(HKey, -1, -1, BK);
    HmacSha256(@BK, 64, F.P, HdEnd, H);
    If Not SameBytes(@H, @F.P^[HdEnd + 32], 32) Then
    Begin
      DbErr := 'Cl'#130' ma'#140'tre invalide (mot de passe ou fichier cl'#130').';
      Exit;
    End;
    { blocs HMAC }
    K := HdEnd + 64; Idx := 0;
    Repeat
      If K + 36 > F.N Then
      Begin
        DbErr := 'Fichier tronqu'#130' (bloc ' + IStr(Idx) + ').';
        BufFree(C);
        Exit;
      End;
      Sz := G32(F.P, K + 32);
      If (Sz < 0) Or (K + 36 + Sz > F.N) Then
      Begin
        DbErr := 'Bloc ' + IStr(Idx) + ' invalide.';
        BufFree(C);
        Exit;
      End;
      BlockKey(HKey, Idx, 0, BK);
      HmacBegin(Ci, Co, @BK, 64);
      S32(@B4, 0, Idx); S32(@B4, 4, 0); S32(@B4, 8, Sz);
      ShaUpd(Ci, @B4, 12);
      ShaUpd(Ci, @F.P^[K + 36], Sz);
      HmacEnd(Ci, Co, H);
      If Not SameBytes(@H, @F.P^[K], 32) Then
      Begin
        DbErr := 'Bloc ' + IStr(Idx) + ' alt'#130'r'#130' (HMAC faux).';
        BufFree(C);
        Exit;
      End;
      BufAdd(C, @F.P^[K + 36], Sz);
      K := K + 36 + Sz;
      Inc(Idx);
    Until Sz = 0;
    If Not DecryptPayload(C, EncKey) Then
    Begin
      DbErr := 'D'#130'chiffrement impossible.';
      BufFree(C);
      Exit;
    End;
    FillChar(EncKey, 32, 0); FillChar(HKey, 64, 0); FillChar(BK, 64, 0);
    If HdGzip <> 0 Then
    Begin
      If Not GunzipBuf(C.P, C.N, Z) Then
      Begin
        DbErr := 'Donn'#130'es compress'#130'es invalides.';
        BufFree(C); BufFree(Z);
        Exit;
      End;
      BufFree(C);
      C := Z;
      BufInit(Z);
    End;
    { en-tete interne }
    K := 0;
    HdStreamId := 0; HdProtKey.N := 0;
    BinClear;
    Repeat
      If K + 5 > C.N Then
      Begin
        DbErr := 'En-t'#136'te interne tronqu'#130'.';
        BufFree(C);
        Exit;
      End;
      Id := C.P^[K]; Sz := G32(C.P, K + 1); K := K + 5;
      If (Sz < 0) Or (K + Sz > C.N) Then
      Begin
        DbErr := 'En-t'#136'te interne invalide.';
        BufFree(C);
        Exit;
      End;
      If (Id = 1) And (Sz >= 4) Then HdStreamId := G32(C.P, K)
      Else If Id = 2 Then BufAdd(HdProtKey, @C.P^[K], Sz)
      Else If (Id = 3) And (Sz >= 1) Then Ok := BinAdd(@C.P^[K + 1], Sz - 1, (C.P^[K] And 1) <> 0);
      K := K + Sz;
    Until Id = 0;
    InnerStreamInit(HdStreamId, HdProtKey.P, HdProtKey.N);
    If Not DbFromXml(@C.P^[K], C.N - K) Then
    Begin
      BufFree(C);
      Exit;
    End;
    DbFmt := 4;
  End
  Else
  Begin
    If Not KdfRun Then Exit;
    DbKeys(@HdSeed, EncKey, HKey);
    BufAdd(C, @F.P^[HdEnd], F.N - HdEnd);
    If Not DecryptPayload(C, EncKey) Or (C.N < 32) Or Not SameBytes(C.P, @HdStart, 32) Then
    Begin
      DbErr := 'Cl'#130' ma'#140'tre invalide (mot de passe ou fichier cl'#130').';
      BufFree(C);
      Exit;
    End;
    FillChar(EncKey, 32, 0); FillChar(HKey, 64, 0);
    { blocs haches }
    K := 32;
    Repeat
      If K + 40 > C.N Then
      Begin
        DbErr := 'Bloc tronqu'#130'.';
        BufFree(C); BufFree(Z);
        Exit;
      End;
      Sz := G32(C.P, K + 36);
      If (Sz < 0) Or (K + 40 + Sz > C.N) Then
      Begin
        DbErr := 'Bloc invalide.';
        BufFree(C); BufFree(Z);
        Exit;
      End;
      If Sz > 0 Then
      Begin
        Sha256(@C.P^[K + 40], Sz, H);
        If Not SameBytes(@H, @C.P^[K + 4], 32) Then
        Begin
          DbErr := 'Bloc alt'#130'r'#130' (SHA-256 faux).';
          BufFree(C); BufFree(Z);
          Exit;
        End;
        BufAdd(Z, @C.P^[K + 40], Sz);
      End;
      K := K + 40 + Sz;
    Until Sz = 0;
    BufFree(C);
    If HdGzip <> 0 Then
    Begin
      BufInit(C);
      If Not GunzipBuf(Z.P, Z.N, C) Then
      Begin
        DbErr := 'Donn'#130'es compress'#130'es invalides.';
        BufFree(C); BufFree(Z);
        Exit;
      End;
      BufFree(Z);
      Z := C;
    End;
    BinClear;
    InnerStreamInit(HdStreamId, HdProtKey.P, HdProtKey.N);
    If Not DbFromXml(Z.P, Z.N) Then
    Begin
      BufFree(Z);
      Exit;
    End;
    C := Z;
    DbFmt := 3;
    Kdbx3Binaries;
  End;
  BufFree(C);
  DbCipher := HdCipher;
  DbGzip := HdGzip <> 0;
  { Meta/HeaderHash n'a de sens qu'en 3.1 : recalcule a l'enregistrement }
  KdbxLoad := True;
End;


{ ==================================================================== }
{ Partie 6 - Modele : groupes, entrees, historique, corbeille,          }
{            recherche, CSV                                             }
{ ==================================================================== }

Const
  MaxGrp = 2000;
  MaxEnt = 4000;

Var
  { arbre des groupes (aplati) }
  GrpN : LongInt;
  GrpNode : Array[0..MaxGrp - 1] Of PNode;
  GrpDepth : Array[0..MaxGrp - 1] Of LongInt;
  GrpHasSub : Array[0..MaxGrp - 1] Of Boolean;
  { entrees montrees }
  EntN : LongInt;
  EntNode : Array[0..MaxEnt - 1] Of PNode;
  CsvErrLine : LongInt;

Function DbRoot : PNode;
Begin
  DbRoot := NFind(DbDoc, nKeePassFile);
End;

Function DbMeta : PNode;
Begin
  DbMeta := NFind(DbRoot, nMeta);
End;

Function RootGroup : PNode;
Begin
  RootGroup := NFind(NFind(DbRoot, nRoot), nGroup);
End;

Function NewUuid : String;
Var B : TB16;
    O : TBuf;
Begin
  RandBytes(@B, 16);
  BufInit(O);
  B64Enc(@B, 16, O);
  NewUuid := BytesStr(O.P, O.N);
  BufFree(O);
End;

Function IsZeroUuid(S : String) : Boolean;
Begin
  IsZeroUuid := (S = '') Or (S = 'AAAAAAAAAAAAAAAAAAAAAA==');
End;

Procedure TimesNew(Par : PNode);
Var T : PNode;
    S : String;
Begin
  T := NChild(Par, nTimes);
  S := NowStr;
  SetChildRaw(T, nCreationTime, S);
  SetChildRaw(T, nLastModificationTime, S);
  SetChildRaw(T, nLastAccessTime, S);
  SetChildRaw(T, nExpiryTime, S);
  SetChildBool(T, nExpires, False);
  SetChildRaw(T, nUsageCount, '0');
  SetChildRaw(T, nLocationChanged, S);
End;

Procedure Touch(N : PNode);
Var T : PNode;
    S : String;
Begin
  T := NChild(N, nTimes);
  S := NowStr;
  SetChildRaw(T, nLastModificationTime, S);
  SetChildRaw(T, nLastAccessTime, S);
  DbDirty := True;
End;

Function IsGroup(N : PNode) : Boolean;
Begin
  IsGroup := (N <> Nil) And (N^.Nm = nGroup);
End;

Function NodeIcon(N : PNode) : LongInt;
Var V : LongInt;
Begin
  V := StrToIntDef(ChildRaw(N, nIconID), 0);
  If (V < 0) Or (V > 68) Then V := 0;
  NodeIcon := V;
End;

{ --- champs d'une entree --- }

Function EntryField(E : PNode; Key : String) : PNode;
Var C, K : PNode;
Begin
  EntryField := Nil;
  If E = Nil Then Exit;
  C := E^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nString Then
    Begin
      K := NFind(C, nKey);
      If (K <> Nil) And (NRaw(K) = Key) Then
      Begin
        EntryField := NFind(C, nValue);
        Exit;
      End;
    End;
    C := C^.Next;
  End;
End;

Function EntryStr(E : PNode; Key : String) : String;
Begin
  EntryStr := NText(EntryField(E, Key));
End;

{ protection par defaut d'un champ standard (Meta/MemoryProtection) }
Function DefaultProt(Key : String) : Boolean;
Var Mp : PNode;
Begin
  Mp := NFind(DbMeta, nMemoryProtection);
  If Key = 'Password' Then DefaultProt := ChildBool(Mp, nProtectPassword, True)
  Else If Key = 'Title' Then DefaultProt := ChildBool(Mp, nProtectTitle, False)
  Else If Key = 'UserName' Then DefaultProt := ChildBool(Mp, nProtectUserName, False)
  Else If Key = 'URL' Then DefaultProt := ChildBool(Mp, nProtectURL, False)
  Else If Key = 'Notes' Then DefaultProt := ChildBool(Mp, nProtectNotes, False)
  Else DefaultProt := False;
End;

Function IsStdKey(Key : String) : Boolean;
Begin
  IsStdKey := (Key = 'Title') Or (Key = 'UserName') Or (Key = 'Password') Or (Key = 'URL') Or (Key = 'Notes');
End;

{ champ (cree avant les pieces jointes et l'historique s'il manque) }
Function EntryFieldNew(E : PNode; Key : String; Prot : Boolean) : PNode;
Var V, S, K, B : PNode;
Begin
  V := EntryField(E, Key);
  If V = Nil Then
  Begin
    S := NNew(nString);
    K := NNew(nKey);
    NSetCp(K, Key);
    NAdd(S, K);
    V := NNew(nValue);
    NAdd(S, V);
    B := NFind(E, nBinary);
    If B = Nil Then B := NFind(E, nAutoType);
    If B = Nil Then B := NFind(E, nHistory);
    NInsBefore(E, S, B);
    If Prot Then NSetProt(V, True);
  End;
  EntryFieldNew := V;
End;

Procedure EntrySetBuf(E : PNode; Key : String; P : PBytes; N : LongInt; Prot : Boolean);
Var V : PNode;
Begin
  V := EntryFieldNew(E, Key, Prot);
  NSetBuf(V, P, N);
  If V^.Prot <> Prot Then NSetProt(V, Prot);
End;

Procedure EntrySet(E : PNode; Key, S : String; Prot : Boolean);
Var B : TBuf;
Begin
  BufInit(B);
  CpToUtf8(S, B);
  EntrySetBuf(E, Key, B.P, B.N, Prot);
  BufFree(B);
End;

{ change un champ seulement si le texte affiche differe (sinon l'UTF-8
  d'origine, peut-etre hors de la page 850, est garde) }
Function EntryUpdate(E : PNode; Key, S : String; Prot : Boolean) : Boolean;
Var V : PNode;
Begin
  EntryUpdate := False;
  V := EntryField(E, Key);
  If (V <> Nil) And (NText(V) = S) And (V^.Prot = Prot) Then Exit;
  If (V = Nil) And (S = '') And IsStdKey(Key) And (Key <> 'Title') Then
  Begin
    { champ standard vide : on le cree quand meme (KeePass l'attend) }
    EntrySet(E, Key, '', Prot);
    Exit;
  End;
  EntrySet(E, Key, S, Prot);
  EntryUpdate := True;
End;

Procedure EntryDelField(E : PNode; Key : String);
Var V : PNode;
Begin
  V := EntryField(E, Key);
  If V = Nil Then Exit;
  V := V^.Parent;
  NUnlink(V);
  NFree(V);
End;

Function EntryTitle(E : PNode) : String;
Begin
  EntryTitle := EntryStr(E, 'Title');
End;

Function NodeUuid(N : PNode) : String;
Begin
  NodeUuid := ChildRaw(N, nUUID);
End;

Function EntryExpires(E : PNode) : Boolean;
Begin
  EntryExpires := ChildBool(NFind(E, nTimes), nExpires, False);
End;

Function EntryExpired(E : PNode) : Boolean;
Var D, S, Dn, Sn : LongInt;
Begin
  EntryExpired := False;
  If Not EntryExpires(E) Then Exit;
  If Not DateParse(ChildRaw(NFind(E, nTimes), nExpiryTime), D, S) Then Exit;
  NowDays(Dn, Sn);
  EntryExpired := (D < Dn) Or ((D = Dn) And (S <= Sn));
End;

{ --- pieces jointes d'une entree : <Binary><Key>nom</Key><Value Ref="n"/> --- }

Function EntryBinCount(E : PNode) : LongInt;
Var C : PNode;
    N : LongInt;
Begin
  N := 0;
  If E <> Nil Then
  Begin
    C := E^.First;
    While C <> Nil Do
    Begin
      If C^.Nm = nBinary Then Inc(N);
      C := C^.Next;
    End;
  End;
  EntryBinCount := N;
End;

Function EntryBinNode(E : PNode; I : LongInt) : PNode;
Var C : PNode;
Begin
  EntryBinNode := Nil;
  If E = Nil Then Exit;
  C := E^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nBinary Then
    Begin
      If I = 0 Then
      Begin
        EntryBinNode := C;
        Exit;
      End;
      Dec(I);
    End;
    C := C^.Next;
  End;
End;

Function BinRef(B : PNode) : LongInt;
Begin
  BinRef := StrToIntDef(AttrGet(NFind(B, nValue), 'Ref'), -1);
End;

Function BinSize(B : PNode) : LongInt;
Var R : LongInt;
Begin
  R := BinRef(B);
  If (R >= 0) And (R < BinN) Then BinSize := BinD[R].N Else BinSize := 0;
End;

Procedure EntryAddBin(E : PNode; Name : String; P : PBytes; N : LongInt);
Var B, K, V, H : PNode;
    R : LongInt;
Begin
  R := BinAdd(P, N, False);
  If R < 0 Then Exit;
  B := NNew(nBinary);
  K := NNew(nKey); NSetCp(K, Name); NAdd(B, K);
  V := NNew(nValue); AttrSet(V, 'Ref', IStr(R)); NAdd(B, V);
  H := NFind(E, nAutoType);
  If H = Nil Then H := NFind(E, nHistory);
  NInsBefore(E, B, H);
End;

{ --- groupes et entrees --- }

Function GroupNew(Par : PNode; Name : String; Icon : LongInt) : PNode;
Var G : PNode;
Begin
  G := NNew(nGroup);
  SetChildRaw(G, nUUID, NewUuid);
  SetChildCp(G, nName, Name);
  SetChildRaw(G, nNotes, '');
  SetChildRaw(G, nIconID, IStr(Icon));
  TimesNew(G);
  SetChildBool(G, nIsExpanded, True);
  SetChildRaw(G, nDefaultAutoTypeSequence, '');
  SetChildRaw(G, nEnableAutoType, 'null');
  SetChildRaw(G, nEnableSearching, 'null');
  SetChildRaw(G, nLastTopVisibleEntry, 'AAAAAAAAAAAAAAAAAAAAAA==');
  If Par <> Nil Then NAdd(Par, G);
  DbDirty := True;
  GroupNew := G;
End;

{ entree inseree avant les sous-groupes }
Procedure EntryInsert(G, E : PNode);
Begin
  NInsBefore(G, E, NFind(G, nGroup));
End;

Function EntryNew(G : PNode) : PNode;
Var E, A : PNode;
Begin
  E := NNew(nEntry);
  SetChildRaw(E, nUUID, NewUuid);
  SetChildRaw(E, nIconID, '0');
  SetChildRaw(E, nForegroundColor, '');
  SetChildRaw(E, nBackgroundColor, '');
  SetChildRaw(E, nOverrideURL, '');
  SetChildRaw(E, nTags, '');
  TimesNew(E);
  EntrySet(E, 'Notes', '', DefaultProt('Notes'));
  EntrySet(E, 'Password', '', DefaultProt('Password'));
  EntrySet(E, 'Title', '', DefaultProt('Title'));
  EntrySet(E, 'URL', '', DefaultProt('URL'));
  EntrySet(E, 'UserName', '', DefaultProt('UserName'));
  A := NNew(nAutoType);
  SetChildBool(A, nEnabled, True);
  SetChildRaw(A, nDataTransferObfuscation, '0');
  NAdd(E, A);
  If G <> Nil Then EntryInsert(G, E);
  DbDirty := True;
  EntryNew := E;
End;

{ copie de l'entree (sans son historique) ajoutee a son historique }
Procedure HistoryPush(E : PNode);
Var C, H, Hc : PNode;
    Max, N : LongInt;
Begin
  If (E = Nil) Or (E^.Parent = Nil) Or (E^.Parent^.Nm = nHistory) Then Exit;
  H := NFind(E, nHistory);
  If H <> Nil Then NUnlink(H);
  C := NClone(E);
  If H = Nil Then H := NNew(nHistory);
  NAdd(E, H);
  If C <> Nil Then NAdd(H, C);
  { limite : Meta/HistoryMaxItems }
  Max := StrToIntDef(ChildRaw(DbMeta, nHistoryMaxItems), 10);
  If Max >= 0 Then
  Begin
    N := 0;
    Hc := H^.First;
    While Hc <> Nil Do
    Begin
      Inc(N); Hc := Hc^.Next;
    End;
    While N > Max Do
    Begin
      Hc := H^.First;
      NUnlink(Hc); NFree(Hc);
      Dec(N);
    End;
  End;
End;

Function HistoryCount(E : PNode) : LongInt;
Var H, C : PNode;
    N : LongInt;
Begin
  N := 0;
  H := NFind(E, nHistory);
  If H <> Nil Then
  Begin
    C := H^.First;
    While C <> Nil Do
    Begin
      If C^.Nm = nEntry Then Inc(N);
      C := C^.Next;
    End;
  End;
  HistoryCount := N;
End;

Function HistoryItem(E : PNode; I : LongInt) : PNode;
Var H, C : PNode;
Begin
  HistoryItem := Nil;
  H := NFind(E, nHistory);
  If H = Nil Then Exit;
  C := H^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nEntry Then
    Begin
      If I = 0 Then
      Begin
        HistoryItem := C;
        Exit;
      End;
      Dec(I);
    End;
    C := C^.Next;
  End;
End;

{ restaure la version V de l'historique : l'entree actuelle va dans
  l'historique, ses champs sont remplaces par ceux de V }
Procedure HistoryRestore(E, V : PNode);
Var H, C, D, Nx : PNode;
Begin
  If (E = Nil) Or (V = Nil) Then Exit;
  HistoryPush(E);
  H := NFind(E, nHistory);
  NUnlink(H);
  { retirer le contenu actuel (sauf l'UUID) }
  C := E^.First;
  While C <> Nil Do
  Begin
    Nx := C^.Next;
    If C^.Nm <> nUUID Then
    Begin
      NUnlink(C); NFree(C);
    End;
    C := Nx;
  End;
  C := V^.First;
  While C <> Nil Do
  Begin
    If C^.Nm <> nUUID Then
    Begin
      D := NClone(C);
      NAdd(E, D);
    End;
    C := C^.Next;
  End;
  NAdd(E, H);
  Touch(E);
End;

{ groupe parent d'une entree ou d'un groupe }
Function ParentGroup(N : PNode) : PNode;
Begin
  If N = Nil Then ParentGroup := Nil Else ParentGroup := N^.Parent;
End;

Function IsAncestor(A, N : PNode) : Boolean;
Begin
  IsAncestor := False;
  While N <> Nil Do
  Begin
    If N = A Then
    Begin
      IsAncestor := True;
      Exit;
    End;
    N := N^.Parent;
  End;
End;

{ --- corbeille --- }

Function FindGroupByUuid(G : PNode; U : String) : PNode;
Var C, R : PNode;
Begin
  FindGroupByUuid := Nil;
  If G = Nil Then Exit;
  If NodeUuid(G) = U Then
  Begin
    FindGroupByUuid := G;
    Exit;
  End;
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nGroup Then
    Begin
      R := FindGroupByUuid(C, U);
      If R <> Nil Then
      Begin
        FindGroupByUuid := R;
        Exit;
      End;
    End;
    C := C^.Next;
  End;
End;

Function RecycleBin(Create : Boolean) : PNode;
Var M, G : PNode;
    U : String;
Begin
  RecycleBin := Nil;
  M := DbMeta;
  If Not ChildBool(M, nRecycleBinEnabled, True) Then Exit;
  U := ChildRaw(M, nRecycleBinUUID);
  G := Nil;
  If Not IsZeroUuid(U) Then G := FindGroupByUuid(RootGroup, U);
  If (G = Nil) And Create Then
  Begin
    G := GroupNew(RootGroup, 'Corbeille', 43);
    SetChildBool(G, nIsExpanded, False);
    SetChildRaw(G, nEnableAutoType, 'false');
    SetChildRaw(G, nEnableSearching, 'false');
    SetChildRaw(M, nRecycleBinUUID, NodeUuid(G));
    SetChildRaw(M, nRecycleBinChanged, NowStr);
  End;
  RecycleBin := G;
End;

Procedure AddDeleted(N : PNode);
Var D, O : PNode;
Begin
  D := NChild(NFind(DbRoot, nRoot), nDeletedObjects);
  O := NNew(nDeletedObject);
  SetChildRaw(O, nUUID, NodeUuid(N));
  SetChildRaw(O, nDeletionTime, NowStr);
  NAdd(D, O);
End;

Procedure MarkDeletedTree(N : PNode);
Var C : PNode;
Begin
  If (N^.Nm = nEntry) Or (N^.Nm = nGroup) Then AddDeleted(N);
  If N^.Nm = nGroup Then
  Begin
    C := N^.First;
    While C <> Nil Do
    Begin
      If (C^.Nm = nEntry) Or (C^.Nm = nGroup) Then MarkDeletedTree(C);
      C := C^.Next;
    End;
  End;
End;

Procedure MoveToGroup(N, G : PNode);
Var T : PNode;
Begin
  If (N = Nil) Or (G = Nil) Or (N^.Parent = G) Then Exit;
  If (N^.Nm = nGroup) And IsAncestor(N, G) Then Exit;
  T := N^.Parent;
  NUnlink(N);
  If N^.Nm = nEntry Then EntryInsert(G, N) Else NAdd(G, N);
  SetChildRaw(NChild(N, nTimes), nLocationChanged, NowStr);
  If (T <> Nil) And (DbFmt <> 3) Then SetChildRaw(N, nPreviousParentGroup, NodeUuid(T));
  DbDirty := True;
End;

{ supprime : vers la corbeille, ou pour de bon si deja dedans }
Procedure DeleteNode(N : PNode);
Var B : PNode;
Begin
  If (N = Nil) Or (N = RootGroup) Then Exit;
  B := RecycleBin(True);
  If (B <> Nil) And (N <> B) And Not IsAncestor(B, N) Then MoveToGroup(N, B)
  Else
  Begin
    If N = B Then SetChildRaw(DbMeta, nRecycleBinUUID, 'AAAAAAAAAAAAAAAAAAAAAA==');
    MarkDeletedTree(N);
    NUnlink(N);
    NFree(N);
  End;
  DbDirty := True;
End;

Procedure EmptyRecycleBin;
Var B, C, Nx : PNode;
Begin
  B := RecycleBin(False);
  If B = Nil Then Exit;
  C := B^.First;
  While C <> Nil Do
  Begin
    Nx := C^.Next;
    If (C^.Nm = nEntry) Or (C^.Nm = nGroup) Then
    Begin
      MarkDeletedTree(C);
      NUnlink(C); NFree(C);
    End;
    C := Nx;
  End;
  DbDirty := True;
End;

{ --- arbre aplati des groupes --- }

Procedure GrpWalk(G : PNode; D : LongInt);
Var C : PNode;
    I : LongInt;
Begin
  If (G = Nil) Or (GrpN >= MaxGrp) Then Exit;
  I := GrpN;
  GrpNode[I] := G; GrpDepth[I] := D; GrpHasSub[I] := NFind(G, nGroup) <> Nil;
  Inc(GrpN);
  If Not ChildBool(G, nIsExpanded, True) And (D > 0) Then Exit;
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nGroup Then GrpWalk(C, D + 1);
    C := C^.Next;
  End;
End;

Procedure GrpBuild;
Begin
  GrpN := 0;
  GrpWalk(RootGroup, 0);
End;

Function GrpIndex(G : PNode) : LongInt;
Var K : LongInt;
Begin
  GrpIndex := -1;
  For K := 0 To GrpN - 1 Do
    If GrpNode[K] = G Then
    Begin
      GrpIndex := K;
      Exit;
    End;
End;

Procedure EntListGroup(G : PNode);
Var C : PNode;
Begin
  EntN := 0;
  If G = Nil Then Exit;
  C := G^.First;
  While (C <> Nil) And (EntN < MaxEnt) Do
  Begin
    If C^.Nm = nEntry Then
    Begin
      EntNode[EntN] := C; Inc(EntN);
    End;
    C := C^.Next;
  End;
End;

{ recherche : texte (sans casse ni accents) dans les champs, les etiquettes ;
  les groupes ou EnableSearching = false et la corbeille sont exclus }
Function EntryMatch(E : PNode; Q : String) : Boolean;
Var C, K, V : PNode;
Begin
  EntryMatch := True;
  C := E^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nString Then
    Begin
      K := NFind(C, nKey); V := NFind(C, nValue);
      If (NRaw(K) <> 'Password') And (Pos(Q, FoldStr(NText(V))) > 0) Then Exit;
    End;
    C := C^.Next;
  End;
  If Pos(Q, FoldStr(ChildText(E, nTags))) > 0 Then Exit;
  EntryMatch := False;
End;

Procedure SearchWalk(G : PNode; Q : String);
Var C : PNode;
Begin
  If G = Nil Then Exit;
  If (UpStr(ChildRaw(G, nEnableSearching)) = 'FALSE') Then Exit;
  If G = RecycleBin(False) Then Exit;
  C := G^.First;
  While (C <> Nil) And (EntN < MaxEnt) Do
  Begin
    If C^.Nm = nEntry Then
    Begin
      If EntryMatch(C, Q) Then
      Begin
        EntNode[EntN] := C; Inc(EntN);
      End;
    End
    Else If C^.Nm = nGroup Then SearchWalk(C, Q);
    C := C^.Next;
  End;
End;

Procedure EntSearch(Q : String);
Begin
  EntN := 0;
  Q := FoldStr(Trim(Q));
  If Q = '' Then Exit;
  SearchWalk(RootGroup, Q);
End;

{ entrees expirees (menu Rechercher) }
Procedure ExpiredWalk(G : PNode);
Var C : PNode;
Begin
  If G = Nil Then Exit;
  If G = RecycleBin(False) Then Exit;
  C := G^.First;
  While (C <> Nil) And (EntN < MaxEnt) Do
  Begin
    If (C^.Nm = nEntry) And EntryExpired(C) Then
    Begin
      EntNode[EntN] := C; Inc(EntN);
    End
    Else If C^.Nm = nGroup Then ExpiredWalk(C);
    C := C^.Next;
  End;
End;

Function CountEntries(G : PNode) : LongInt;
Var C : PNode;
    N : LongInt;
Begin
  N := 0;
  If G <> Nil Then
  Begin
    C := G^.First;
    While C <> Nil Do
    Begin
      If C^.Nm = nEntry Then Inc(N)
      Else If C^.Nm = nGroup Then N := N + CountEntries(C);
      C := C^.Next;
    End;
  End;
  CountEntries := N;
End;

{ --- nouvelle base --- }

Procedure DbNewDoc(Name : String);
Var K, M, Mp, R, G, G2 : PNode;
    S : String;
Begin
  DbReset;
  DbFmt := 4; DbMajor := 4; DbMinor := 0;
  DbCipher := ciAes; DbGzip := True;
  DbKdf := kdArgon2d; DbArgM := 16384; DbArgT := 2; DbArgP := 2; DbArgV := $13;
  DbRounds := 100000;
  DbSaltN := 32; RandBytes(@DbSalt, 32);
  DbDoc := NNew(nDoc);
  K := NNew(nKeePassFile); NAdd(DbDoc, K);
  M := NNew(nMeta); NAdd(K, M);
  S := NowStr;
  SetChildCp(M, nGenerator, AppName);
  SetChildCp(M, nDatabaseName, Name);
  SetChildRaw(M, nDatabaseNameChanged, S);
  SetChildRaw(M, nDatabaseDescription, '');
  SetChildRaw(M, nDatabaseDescriptionChanged, S);
  SetChildRaw(M, nDefaultUserName, '');
  SetChildRaw(M, nDefaultUserNameChanged, S);
  SetChildRaw(M, nMaintenanceHistoryDays, '365');
  SetChildRaw(M, nColor, '');
  SetChildRaw(M, nMasterKeyChanged, S);
  SetChildRaw(M, nMasterKeyChangeRec, '-1');
  SetChildRaw(M, nMasterKeyChangeForce, '-1');
  Mp := NNew(nMemoryProtection); NAdd(M, Mp);
  SetChildBool(Mp, nProtectTitle, False); SetChildBool(Mp, nProtectUserName, False);
  SetChildBool(Mp, nProtectPassword, True); SetChildBool(Mp, nProtectURL, False);
  SetChildBool(Mp, nProtectNotes, False);
  SetChildBool(M, nRecycleBinEnabled, True);
  SetChildRaw(M, nRecycleBinUUID, 'AAAAAAAAAAAAAAAAAAAAAA==');
  SetChildRaw(M, nRecycleBinChanged, S);
  SetChildRaw(M, nEntryTemplatesGroup, 'AAAAAAAAAAAAAAAAAAAAAA==');
  SetChildRaw(M, nEntryTemplatesGroupChanged, S);
  SetChildRaw(M, nHistoryMaxItems, '10');
  SetChildRaw(M, nHistoryMaxSize, '6291456');
  SetChildRaw(M, nLastSelectedGroup, 'AAAAAAAAAAAAAAAAAAAAAA==');
  SetChildRaw(M, nLastTopVisibleGroup, 'AAAAAAAAAAAAAAAAAAAAAA==');
  R := NNew(nRoot); NAdd(K, R);
  G := GroupNew(R, Name, 49);
  G2 := GroupNew(G, 'G'#130'n'#130'ral', 48);
  G2 := GroupNew(G, 'Internet', 1);
  G2 := GroupNew(G, 'Courriel', 19);
  G2 := GroupNew(G, 'Banque', 37);
  G2 := GroupNew(G, 'R'#130'seau', 3);
  G2 := GroupNew(G, 'Syst'#138'me', 38);
  NAdd(R, NNew(nDeletedObjects));
  DbTransOk := False;
  DbOpen := True;
  DbDirty := True;
End;

{ --- CSV (format de KeePassXC) --- }

Procedure CsvField(Var O : TBuf; P : PBytes; N : LongInt; Last : Boolean);
Var K : LongInt;
Begin
  BufAddB(O, Ord('"'));
  For K := 0 To N - 1 Do
  Begin
    If P^[K] = Ord('"') Then BufAddB(O, Ord('"'));
    BufAddB(O, P^[K]);
  End;
  BufAddB(O, Ord('"'));
  If Last Then
  Begin
    BufAddB(O, 13); BufAddB(O, 10);
  End
  Else BufAddB(O, Ord(','));
End;

Procedure CsvValue(Var O : TBuf; V : PNode; Last : Boolean);
Begin
  If V = Nil Then CsvField(O, Nil, 0, Last) Else CsvField(O, V^.Txt, V^.TxtN, Last);
End;

Function GroupPath(G : PNode) : String;
Var S : String;
Begin
  S := '';
  While (G <> Nil) And (G^.Nm = nGroup) Do
  Begin
    If S = '' Then S := ChildText(G, nName) Else S := ChildText(G, nName) + '/' + S;
    G := G^.Parent;
  End;
  GroupPath := S;
End;

Procedure CsvWalk(Var O : TBuf; G : PNode);
Var C : PNode;
    T : TBuf;
Begin
  If G = Nil Then Exit;
  If G = RecycleBin(False) Then Exit;
  BufInit(T);
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nEntry Then
    Begin
      T.N := 0; CpToUtf8(GroupPath(G), T);
      CsvField(O, T.P, T.N, False);
      CsvValue(O, EntryField(C, 'Title'), False);
      CsvValue(O, EntryField(C, 'UserName'), False);
      CsvValue(O, EntryField(C, 'Password'), False);
      CsvValue(O, EntryField(C, 'URL'), False);
      CsvValue(O, EntryField(C, 'Notes'), False);
      T.N := 0; BufAddS(T, IStr(NodeIcon(C)));
      CsvField(O, T.P, T.N, False);
      T.N := 0; BufAddS(T, DateShow(ChildRaw(NFind(C, nTimes), nLastModificationTime)));
      CsvField(O, T.P, T.N, False);
      T.N := 0; BufAddS(T, DateShow(ChildRaw(NFind(C, nTimes), nCreationTime)));
      CsvField(O, T.P, T.N, True);
    End
    Else If C^.Nm = nGroup Then CsvWalk(O, C);
    C := C^.Next;
  End;
  BufFree(T);
End;

Function CsvExport(Name : String) : Boolean;
Var O : TBuf;
Begin
  BufInit(O);
  BufAddS(O, '"Group","Title","Username","Password","URL","Notes","Icon","Last Modified","Created"'#13#10);
  CsvWalk(O, RootGroup);
  CsvExport := WriteFileBuf(Name, O.P, O.N);
  BufFree(O);
End;

{ lecture d'une ligne CSV : champs dans Fl (debut, longueur) }
Var
  CsvF : TBuf;
  CsvPos : LongInt;
  CsvCnt : LongInt;
  CsvVal : Array[0..31] Of TBuf;

Function CsvNextRow : Boolean;
Var Q : Boolean;
    C : LongInt;
Begin
  CsvNextRow := False;
  If CsvPos >= CsvF.N Then Exit;
  CsvCnt := 0;
  CsvVal[0].N := 0;
  Q := False;
  While CsvPos < CsvF.N Do
  Begin
    C := CsvF.P^[CsvPos];
    Inc(CsvPos);
    If Q Then
    Begin
      If C = Ord('"') Then
      Begin
        If (CsvPos < CsvF.N) And (CsvF.P^[CsvPos] = Ord('"')) Then
        Begin
          BufAddB(CsvVal[CsvCnt], C); Inc(CsvPos);
        End
        Else Q := False;
      End
      Else BufAddB(CsvVal[CsvCnt], C);
    End
    Else If C = Ord('"') Then Q := True
    Else If (C = Ord(',')) Or (C = Ord(';')) Then
    Begin
      If CsvCnt < 31 Then Inc(CsvCnt);
      CsvVal[CsvCnt].N := 0;
    End
    Else If C = 10 Then Break
    Else If C <> 13 Then BufAddB(CsvVal[CsvCnt], C);
  End;
  Inc(CsvCnt);
  CsvNextRow := True;
End;

Function CsvStr(I : LongInt) : String;
Begin
  If (I < 0) Or (I >= CsvCnt) Then CsvStr := '' Else CsvStr := BytesStr(CsvVal[I].P, CsvVal[I].N);
End;

{ groupe par chemin (A/B/C), cree au besoin sous Base }
Function GroupByPath(Base : PNode; Path : String) : PNode;
Var G, C, F : PNode;
    Part : String;
    K : LongInt;
Begin
  G := Base;
  While Path <> '' Do
  Begin
    K := Pos('/', Path);
    If K = 0 Then
    Begin
      Part := Path; Path := '';
    End
    Else
    Begin
      Part := Copy(Path, 1, K - 1); Path := Copy(Path, K + 1, 255);
    End;
    If Part <> '' Then
    Begin
      F := Nil;
      C := G^.First;
      While (C <> Nil) And (F = Nil) Do
      Begin
        If (C^.Nm = nGroup) And (ChildText(C, nName) = Part) Then F := C;
        C := C^.Next;
      End;
      If F = Nil Then F := GroupNew(G, Part, 48);
      G := F;
    End;
  End;
  GroupByPath := G;
End;

Function CsvImport(Name : String; Var Count : LongInt) : Boolean;
Var Col : Array[0..5] Of LongInt;
    K, J : LongInt;
    H, Path, RootName : String;
    G, E : PNode;
    T : TBuf;
Begin
  CsvImport := False;
  Count := 0;
  BufInit(CsvF);
  For K := 0 To 31 Do BufInit(CsvVal[K]);
  If Not ReadFileBuf(Name, CsvF) Then Exit;
  CsvPos := 0;
  If (CsvF.N >= 3) And (CsvF.P^[0] = $EF) And (CsvF.P^[1] = $BB) And (CsvF.P^[2] = $BF) Then CsvPos := 3;
  { en-tete : Group, Title, Username, Password, URL, Notes (KeePassXC,
    KeePass, navigateurs : name, url, username, password, note) }
  For K := 0 To 5 Do Col[K] := -1;
  If Not CsvNextRow Then
  Begin
    DbErr := 'Fichier CSV vide.';
    BufFree(CsvF);
    Exit;
  End;
  For K := 0 To CsvCnt - 1 Do
  Begin
    H := UpStr(Trim(CsvStr(K)));
    If (H = 'GROUP') Or (H = 'GROUPE') Then Col[0] := K
    Else If (H = 'TITLE') Or (H = 'TITRE') Or (H = 'NAME') Or (H = 'ACCOUNT') Then Col[1] := K
    Else If (H = 'USERNAME') Or (H = 'USER NAME') Or (H = 'LOGIN NAME') Or (H = 'LOGIN') Then Col[2] := K
    Else If (H = 'PASSWORD') Or (H = 'MOT DE PASSE') Then Col[3] := K
    Else If (H = 'URL') Or (H = 'WEB SITE') Or (H = 'WEBSITE') Then Col[4] := K
    Else If (H = 'NOTES') Or (H = 'NOTE') Or (H = 'COMMENTS') Then Col[5] := K;
  End;
  If (Col[1] < 0) And (Col[3] < 0) Then
  Begin
    DbErr := 'En-t'#136'te CSV non reconnu (colonnes Title, Username, Password, URL, Notes attendues).';
    BufFree(CsvF);
    Exit;
  End;
  RootName := ChildText(RootGroup, nName);
  BufInit(T);
  While CsvNextRow Do
  Begin
    If (CsvCnt = 1) And (CsvVal[0].N = 0) Then Continue;
    Path := '';
    If Col[0] >= 0 Then Path := Utf8ToCp(CsvVal[Col[0]].P, CsvVal[Col[0]].N);
    { le premier element du chemin est souvent la racine elle-meme }
    If Copy(Path, 1, Length(RootName) + 1) = RootName + '/' Then Delete(Path, 1, Length(RootName) + 1)
    Else If Path = RootName Then Path := '';
    G := GroupByPath(RootGroup, Path);
    E := EntryNew(G);
    For J := 1 To 5 Do
      If (Col[J] >= 0) And (Col[J] < CsvCnt) Then
      Begin
        Case J Of
          1 : H := 'Title';
          2 : H := 'UserName';
          3 : H := 'Password';
          4 : H := 'URL';
        Else
          H := 'Notes';
        End;
        EntrySetBuf(E, H, CsvVal[Col[J]].P, CsvVal[Col[J]].N, DefaultProt(H));
      End;
    Inc(Count);
  End;
  BufFree(T);
  BufFree(CsvF);
  For K := 0 To 31 Do BufFree(CsvVal[K]);
  DbDirty := True;
  CsvImport := True;
End;

{ ==================================================================== }
{ Partie 7 - Enregistrement (KDBX 4 et 3.1), lecture de KDB 1.x,        }
{            ouverture                                                  }
{ ==================================================================== }

{ pieces jointes : on ne garde que celles qui sont referencees, dans
  l'ordre, et les Ref des entrees (et de leur historique) sont renumerotes }
Var
  BinUsed : Array[0..MaxBin - 1] Of LongInt;

Procedure BinMark(N : PNode; Pass : LongInt);
Var C, V : PNode;
    R : LongInt;
Begin
  C := N^.First;
  While C <> Nil Do
  Begin
    If (C^.Nm = nBinary) And (N^.Nm = nEntry) Then
    Begin
      V := NFind(C, nValue);
      R := StrToIntDef(AttrGet(V, 'Ref'), -1);
      If (R >= 0) And (R < BinN) Then
      Begin
        If Pass = 0 Then BinUsed[R] := 1
        Else AttrSet(V, 'Ref', IStr(BinUsed[R]));
      End;
    End
    Else If C^.First <> Nil Then BinMark(C, Pass);
    C := C^.Next;
  End;
End;

Procedure BinCompact;
Var K, J : LongInt;
    D : Array[0..MaxBin - 1] Of TBuf;
    P : Array[0..MaxBin - 1] Of Boolean;
Begin
  For K := 0 To BinN - 1 Do BinUsed[K] := 0;
  BinMark(RootGroup, 0);
  J := 0;
  For K := 0 To BinN - 1 Do
  Begin
    D[K] := BinD[K]; P[K] := BinP[K];
    If BinUsed[K] <> 0 Then
    Begin
      BinUsed[K] := J; Inc(J);
    End
    Else BinUsed[K] := -1;
  End;
  BinMark(RootGroup, 1);
  J := 0;
  For K := 0 To BinN - 1 Do
    If BinUsed[K] >= 0 Then
    Begin
      BinD[J] := D[K]; BinP[J] := P[K]; Inc(J);
    End
    Else BufFree(D[K]);
  BinN := J;
End;

Procedure HdrField(Var O : TBuf; Id : LongInt; P : PBytes; N : LongInt);
Begin
  BufAddB(O, Id);
  If DbFmt = 4 Then BufAdd32(O, N) Else BufAdd16(O, N);
  BufAdd(O, P, N);
End;

Procedure HdrField32(Var O : TBuf; Id, V : LongInt);
Var B : Array[0..3] Of Byte;
Begin
  S32(@B, 0, V);
  HdrField(O, Id, @B, 4);
End;

Function CipherUuid(Ci : LongInt) : PBytes;
Begin
  If Ci = ciChaCha Then CipherUuid := @UuChaCha
  Else If Ci = ciTwofish Then CipherUuid := @UuTwofish
  Else CipherUuid := @UuAes;
End;

{ Meta/Generator, Meta/HeaderHash (3.1) ; <Binaries> (3.1) }
Procedure MetaPrepare(Var HdrHash : TB32);
Var M, G, H, Bs, B : PNode;
    K : LongInt;
    T, Z : TBuf;
Begin
  M := DbMeta;
  If M = Nil Then Exit;
  SetChildCp(M, nGenerator, AppName);
  H := NFind(M, nHeaderHash);
  If H <> Nil Then
  Begin
    NUnlink(H); NFree(H);
  End;
  Bs := NFind(M, nBinaries);
  If Bs <> Nil Then
  Begin
    NUnlink(Bs); NFree(Bs);
  End;
  If DbFmt <> 3 Then Exit;
  H := NNew(nHeaderHash);
  BufInit(T);
  B64Enc(@HdrHash, 32, T);
  NSetBuf(H, T.P, T.N);
  G := NFind(M, nGenerator);
  If G <> Nil Then NInsBefore(M, H, G^.Next) Else NAdd(M, H);
  Bs := NNew(nBinaries);
  BufInit(Z);
  For K := 0 To BinN - 1 Do
  Begin
    B := NNew(nBinary);
    T.N := 0; Z.N := 0;
    GzipBuf(BinD[K].P, BinD[K].N, Z);
    B64Enc(Z.P, Z.N, T);
    NSetBuf(B, T.P, T.N);
    AttrSet(B, 'ID', IStr(K));
    AttrSet(B, 'Compressed', 'True');
    NAdd(Bs, B);
  End;
  { avant CustomData (ordre de KeePass), sinon a la fin }
  NInsBefore(M, Bs, NFind(M, nCustomData));
  BufFree(T); BufFree(Z);
End;

Procedure MetaCleanup;
Var Bs : PNode;
Begin
  Bs := NFind(DbMeta, nBinaries);
  If Bs <> Nil Then
  Begin
    NUnlink(Bs); NFree(Bs);
  End;
End;

Function DbSave(Name : String) : Boolean;
Var Hd, Pl, Z, O : TBuf;
    Seed, EncKey, H, Start, PKey : TB32;
    HKey, BK, IKey : TB64;
    Iv : TB16;
    Ci, Co : TSha;
    S : TStream;
    K, N, Idx, BI : LongInt;
    B4 : Array[0..11] Of Byte;
    Tmp, Dir : String;
    F : File;
Begin
  DbSave := False;
  If Not DbOpen Then Exit;
  If DbFmt = 1 Then DbFmt := 4;
  If DbFmt = 3 Then
  Begin
    { KDBX 3.1 : AES-KDF seulement, pas de ChaCha20 }
    If DbKdf <> kdAes Then
    Begin
      DbKdf := kdAes; DbSaltN := 32; RandBytes(@DbSalt, 32);
      If DbRounds < 1000 Then DbRounds := 100000;
      DbTransOk := False;
    End;
    If DbCipher = ciChaCha Then DbCipher := ciAes;
    DbMajor := 3; DbMinor := 1;
  End
  Else
  Begin
    If DbMajor <> 4 Then
    Begin
      DbMajor := 4; DbMinor := 0;
    End;
  End;
  DatesConvert(DbDoc);
  If Not KdfRun Then Exit;
  BinCompact;
  RandBytes(@Seed, 32);
  RandBytes(@Iv, 16);
  BufInit(Hd); BufInit(Pl); BufInit(Z); BufInit(O);
  { en-tete }
  BufAdd32(Hd, LongInt($9AA2D903)); BufAdd32(Hd, LongInt($B54BFB67));
  BufAdd16(Hd, DbMinor); BufAdd16(Hd, DbMajor);
  HdrField(Hd, 2, CipherUuid(DbCipher), 16);
  If DbGzip Then HdrField32(Hd, 3, 1) Else HdrField32(Hd, 3, 0);
  HdrField(Hd, 4, @Seed, 32);
  If DbFmt = 3 Then
  Begin
    HdrField(Hd, 5, @DbSalt, 32);
    FillChar(B4, 8, 0); S32(@B4, 0, DbRounds);
    HdrField(Hd, 6, @B4, 8);
    HdrField(Hd, 7, @Iv, 16);
    RandBytes(@PKey, 32);
    HdrField(Hd, 8, @PKey, 32);
    RandBytes(@Start, 32);
    HdrField(Hd, 9, @Start, 32);
    HdrField32(Hd, 10, 2);
  End
  Else
  Begin
    If DbCipher = ciChaCha Then HdrField(Hd, 7, @Iv, 12) Else HdrField(Hd, 7, @Iv, 16);
    Z.N := 0; VdBuild(Z);
    HdrField(Hd, 11, Z.P, Z.N);
    If DbPubData.N > 0 Then HdrField(Hd, 12, DbPubData.P, DbPubData.N);
  End;
  B4[0] := 13; B4[1] := 10; B4[2] := 13; B4[3] := 10;
  HdrField(Hd, 0, @B4, 4);
  Sha256(Hd.P, Hd.N, H);
  DbKeys(@Seed, EncKey, HKey);
  { contenu }
  If DbFmt = 4 Then
  Begin
    RandBytes(@IKey, 64);
    BufAddB(Pl, 1); BufAdd32(Pl, 4); BufAdd32(Pl, 3);
    BufAddB(Pl, 2); BufAdd32(Pl, 64); BufAdd(Pl, @IKey, 64);
    For K := 0 To BinN - 1 Do
    Begin
      BufAddB(Pl, 3); BufAdd32(Pl, BinD[K].N + 1);
      If BinP[K] Then BufAddB(Pl, 1) Else BufAddB(Pl, 0);
      BufAdd(Pl, BinD[K].P, BinD[K].N);
    End;
    BufAddB(Pl, 0); BufAdd32(Pl, 0);
    InnerStreamInit(3, @IKey, 64);
    MetaPrepare(H);
  End
  Else
  Begin
    InnerStreamInit(2, @PKey, 32);
    MetaPrepare(H);
  End;
  XmlWrite(Pl, DbDoc);
  MetaCleanup;
  If MemFail Then
  Begin
    DbErr := 'M'#130'moire insuffisante pour enregistrer.';
    BufFree(Hd); BufFree(Pl); BufFree(Z); BufFree(O);
    Exit;
  End;
  If DbFmt = 4 Then
  Begin
    If DbGzip Then
    Begin
      Z.N := 0;
      GzipBuf(Pl.P, Pl.N, Z);
      BufCopy(Pl, Z);
    End;
    If DbCipher = ciChaCha Then
    Begin
      ChaInit(S, @EncKey, @Iv, 0);
      StreamXor(S, Pl.P, Pl.N);
    End
    Else CbcEncrypt(DbCipher, @EncKey, @Iv, Pl);
    BufAdd(O, Hd.P, Hd.N);
    BufAdd(O, @H, 32);
    BlockKey(HKey, -1, -1, BK);
    HmacSha256(@BK, 64, Hd.P, Hd.N, H);
    BufAdd(O, @H, 32);
    K := 0; Idx := 0;
    Repeat
      N := MinI(BlkSize, Pl.N - K);
      BlockKey(HKey, Idx, 0, BK);
      HmacBegin(Ci, Co, @BK, 64);
      S32(@B4, 0, Idx); S32(@B4, 4, 0); S32(@B4, 8, N);
      ShaUpd(Ci, @B4, 12);
      If N > 0 Then ShaUpd(Ci, @Pl.P^[K], N);
      HmacEnd(Ci, Co, H);
      BufAdd(O, @H, 32);
      BufAdd32(O, N);
      If N > 0 Then BufAdd(O, @Pl.P^[K], N);
      K := K + N;
      Inc(Idx);
    Until N = 0;
  End
  Else
  Begin
    If DbGzip Then
    Begin
      Z.N := 0;
      GzipBuf(Pl.P, Pl.N, Z);
      BufCopy(Pl, Z);
    End;
    { blocs haches, precedes des octets de depart }
    Z.N := 0;
    BufAdd(Z, @Start, 32);
    K := 0; BI := 0;
    Repeat
      N := MinI(BlkSize, Pl.N - K);
      BufAdd32(Z, BI);
      If N > 0 Then
      Begin
        Sha256(@Pl.P^[K], N, H);
        BufAdd(Z, @H, 32);
      End
      Else
      Begin
        FillChar(H, 32, 0);
        BufAdd(Z, @H, 32);
      End;
      BufAdd32(Z, N);
      If N > 0 Then BufAdd(Z, @Pl.P^[K], N);
      K := K + N;
      Inc(BI);
    Until N = 0;
    CbcEncrypt(DbCipher, @EncKey, @Iv, Z);
    BufAdd(O, Hd.P, Hd.N);
    BufAdd(O, Z.P, Z.N);
  End;
  FillChar(EncKey, 32, 0); FillChar(HKey, 64, 0); FillChar(BK, 64, 0); FillChar(IKey, 64, 0);
  FillChar(S, SizeOf(S), 0);
  If MemFail Then
  Begin
    DbErr := 'M'#130'moire insuffisante pour enregistrer.';
    BufFree(Hd); BufFree(Pl); BufFree(Z); BufFree(O);
    Exit;
  End;
  { fichier temporaire dans le meme dossier, puis remplacement }
  K := Length(Name);
  While (K > 0) And (Name[K] <> '\') And (Name[K] <> '/') And (Name[K] <> ':') Do Dec(K);
  Dir := Copy(Name, 1, K);
  Tmp := Dir + 'CLEOTMP.$$$';
  If WriteFileBuf(Tmp, O.P, O.N) Then
  Begin
    If FileExists(Name) Then
    Begin
      Assign(F, Name);
      Erase(F);
      Dummy := IOResult;
    End;
    Assign(F, Tmp);
    Rename(F, Name);
    If IOResult <> 0 Then
    Begin
      { renommage impossible : ecriture directe }
      DbSave := WriteFileBuf(Name, O.P, O.N);
      Assign(F, Tmp); Erase(F); Dummy := IOResult;
    End
    Else DbSave := True;
  End
  Else DbSave := WriteFileBuf(Name, O.P, O.N);
  BufFree(Hd); BufFree(Pl); BufFree(Z); BufFree(O);
  DbFile := Name;
  DbDirty := False;
End;

{ --- KeePass 1.x (.kdb) : lecture, conversion en arbre KDBX --- }

Function KdbDate(P : PBytes) : String;
Var Y, M, D, H, Mi, S : LongInt;
Begin
  Y := (P^[0] Shl 6) Or Sr(P^[1], 2);
  M := ((P^[1] And 3) Shl 2) Or Sr(P^[2], 6);
  D := Sr(P^[2], 1) And 31;
  H := ((P^[2] And 1) Shl 4) Or Sr(P^[3], 4);
  Mi := ((P^[3] And 15) Shl 2) Or Sr(P^[4], 6);
  S := P^[4] And 63;
  If (M < 1) Or (M > 12) Or (D < 1) Or (Y < 1) Then
  Begin
    KdbDate := NowStr;
    Exit;
  End;
  KdbDate := DateStr(DaysFromCivil(Y, M, D), H * 3600 + Mi * 60 + S);
End;

Function KdbNever(P : PBytes) : Boolean;
Begin
  KdbNever := ((P^[0] Shl 6) Or Sr(P^[1], 2)) >= 2999;
End;

Function KdbStr(P : PBytes; N : LongInt) : String;
Begin
  While (N > 0) And (P^[N - 1] = 0) Do Dec(N);
  KdbStr := Utf8ToCp(P, N);
End;

Procedure KdbSetText(E : PNode; Key : String; P : PBytes; N : LongInt);
Begin
  While (N > 0) And (P^[N - 1] = 0) Do Dec(N);
  EntrySetBuf(E, Key, P, N, DefaultProt(Key));
End;

Function KdbLoad(Var F : TBuf) : Boolean;
Var Flags, NG, NE, Rounds, K, I, T, Sz, Gid, Lvl, Ci, Try_ : LongInt;
    Seed, Iv : TB16;
    Hash, Seed2, Comp, Key, H : TB32;
    C, W : TBuf;
    A : TAes;
    Sh : TSha;
    Gids : Array[0..MaxGrp - 1] Of LongInt;
    Gnode : Array[0..MaxGrp - 1] Of PNode;
    Stack : Array[0..63] Of PNode;
    G, E, Tm : PNode;
    Ok : Boolean;
    BinName : String;
    BinPtr : LongInt;
    BinLen : LongInt;
Begin
  KdbLoad := False;
  If F.N < 124 Then
  Begin
    DbErr := 'Fichier KeePass 1.x tronqu'#130'.';
    Exit;
  End;
  Flags := G32(F.P, 8);
  Move(F.P^[16], Seed, 16); Move(F.P^[32], Iv, 16);
  NG := G32(F.P, 48); NE := G32(F.P, 52);
  Move(F.P^[56], Hash, 32); Move(F.P^[88], Seed2, 32);
  Rounds := G32(F.P, 120);
  If (Flags And 2) <> 0 Then Ci := ciAes
  Else If (Flags And 8) <> 0 Then Ci := ciTwofish
  Else
  Begin
    DbErr := 'Chiffrement KeePass 1.x non pris en charge (ARC4).';
    Exit;
  End;
  If (NG < 0) Or (NG > MaxGrp) Or (NE < 0) Then
  Begin
    DbErr := 'En-t'#136'te KeePass 1.x invalide.';
    Exit;
  End;
  BufInit(C); BufInit(W);
  Ok := False;
  { mot de passe en UTF-8, puis en Latin-1 (anciennes versions) }
  For Try_ := 0 To 1 Do
    If Not Ok And ((Try_ = 0) Or KeyHasPw) Then
    Begin
      W.N := 0;
      If Try_ = 0 Then BufAdd(W, KeyPw.P, KeyPw.N) Else Utf8ToLatin1(KeyPw.P, KeyPw.N, W);
      { mot de passe ASCII : le second essai serait identique }
      If (Try_ = 1) And (W.N = KeyPw.N) Then
        If SameBytes(W.P, KeyPw.P, W.N) Then Continue;
      If KeyHasPw And KeyHasFile Then
      Begin
        Sha256(W.P, W.N, H);
        ShaInit(Sh); ShaUpd(Sh, @H, 32); ShaUpd(Sh, @KeyFileH, 32); ShaFinal(Sh, Comp);
      End
      Else If KeyHasFile Then Comp := KeyFileH
      Else Sha256(W.P, W.N, Comp);
      { derivation : AES-ECB (Rounds fois) puis SHA-256 }
      DbKdf := kdAes; DbRounds := Rounds; DbSaltN := 32; Move(Seed2, DbSalt, 32);
      DbComp := Comp; DbTransOk := False;
      If Not KdfRun Then
      Begin
        BufFree(W);
        Exit;
      End;
      ShaInit(Sh); ShaUpd(Sh, @Seed, 16); ShaUpd(Sh, @DbTrans, 32); ShaFinal(Sh, Key);
      C.N := 0;
      BufAdd(C, @F.P^[124], F.N - 124);
      If CbcDecrypt(Ci, @Key, @Iv, C) Then
      Begin
        Sha256(C.P, C.N, H);
        Ok := SameBytes(@H, @Hash, 32);
      End;
    End;
  BufFree(W);
  FillChar(Key, 32, 0); FillChar(A, SizeOf(A), 0);
  If Not Ok Then
  Begin
    DbErr := 'Cl'#130' ma'#140'tre invalide (mot de passe ou fichier cl'#130').';
    BufFree(C);
    Exit;
  End;
  { arbre KDBX neuf ; la cle composite KDBX est recalculee (le hachage
    du mot de passe differe de KeePass 1.x) }
  DbNewDoc('Base KeePass 1.x');
  G := RootGroup;
  { retirer les groupes par defaut }
  While NFind(G, nGroup) <> Nil Do
  Begin
    E := NFind(G, nGroup);
    NUnlink(E); NFree(E);
  End;
  KeyComposite(DbComp);
  DbTransOk := False;
  DbKdf := kdAes; DbRounds := MaxI(Rounds, 60000); RandBytes(@DbSalt, 32);
  DbCipher := Ci;
  K := 0;
  Stack[0] := RootGroup;
  For I := 0 To NG - 1 Do
  Begin
    G := GroupNew(Nil, '', 48);
    Gid := -1; Lvl := 0;
    Repeat
      If K + 6 > C.N Then
      Begin
        DbErr := 'Groupes KeePass 1.x tronqu'#130's.';
        BufFree(C);
        Exit;
      End;
      T := G16(C.P, K); Sz := G32(C.P, K + 2); K := K + 6;
      If (Sz < 0) Or (K + Sz > C.N) Then
      Begin
        DbErr := 'Groupe KeePass 1.x invalide.';
        BufFree(C);
        Exit;
      End;
      Case T Of
        1 : Gid := G32(C.P, K);
        2 : SetChildCp(G, nName, KdbStr(@C.P^[K], Sz));
        3 : SetChildRaw(NFind(G, nTimes), nCreationTime, KdbDate(@C.P^[K]));
        4 : SetChildRaw(NFind(G, nTimes), nLastModificationTime, KdbDate(@C.P^[K]));
        5 : SetChildRaw(NFind(G, nTimes), nLastAccessTime, KdbDate(@C.P^[K]));
        7 : SetChildRaw(G, nIconID, IStr(G32(C.P, K)));
        8 : Lvl := G16(C.P, K);
      End;
      K := K + Sz;
    Until T = $FFFF;
    If Lvl > 62 Then Lvl := 62;
    If Lvl < 0 Then Lvl := 0;
    NAdd(Stack[Lvl], G);
    Stack[Lvl + 1] := G;
    Gids[I] := Gid; Gnode[I] := G;
  End;
  For I := 0 To NE - 1 Do
  Begin
    E := EntryNew(Nil);
    Gid := -1; BinName := ''; BinPtr := -1; BinLen := 0;
    Tm := NFind(E, nTimes);
    Repeat
      If K + 6 > C.N Then
      Begin
        DbErr := 'Entr'#130'es KeePass 1.x tronqu'#130'es.';
        BufFree(C);
        Exit;
      End;
      T := G16(C.P, K); Sz := G32(C.P, K + 2); K := K + 6;
      If (Sz < 0) Or (K + Sz > C.N) Then
      Begin
        DbErr := 'Entr'#130'e KeePass 1.x invalide.';
        BufFree(C);
        Exit;
      End;
      Case T Of
        2 : Gid := G32(C.P, K);
        3 : SetChildRaw(E, nIconID, IStr(G32(C.P, K)));
        4 : KdbSetText(E, 'Title', @C.P^[K], Sz);
        5 : KdbSetText(E, 'URL', @C.P^[K], Sz);
        6 : KdbSetText(E, 'UserName', @C.P^[K], Sz);
        7 : KdbSetText(E, 'Password', @C.P^[K], Sz);
        8 : KdbSetText(E, 'Notes', @C.P^[K], Sz);
        9 : SetChildRaw(Tm, nCreationTime, KdbDate(@C.P^[K]));
        10 : SetChildRaw(Tm, nLastModificationTime, KdbDate(@C.P^[K]));
        11 : SetChildRaw(Tm, nLastAccessTime, KdbDate(@C.P^[K]));
        12 : If Not KdbNever(@C.P^[K]) Then
             Begin
               SetChildRaw(Tm, nExpiryTime, KdbDate(@C.P^[K]));
               SetChildBool(Tm, nExpires, True);
             End;
        13 : BinName := KdbStr(@C.P^[K], Sz);
        14 : Begin
               BinPtr := K; BinLen := Sz;
             End;
      End;
      K := K + Sz;
    Until T = $FFFF;
    { entrees de meta-donnees de KeePass 1.x : ignorees }
    If (EntryTitle(E) = 'Meta-Info') And (EntryStr(E, 'UserName') = 'SYSTEM') And (EntryStr(E, 'URL') = '$') Then
      NFree(E)
    Else
    Begin
      If (BinName <> '') And (BinPtr >= 0) Then EntryAddBin(E, BinName, @C.P^[BinPtr], BinLen);
      G := RootGroup;
      For T := 0 To NG - 1 Do
        If Gids[T] = Gid Then G := Gnode[T];
      EntryInsert(G, E);
    End;
  End;
  BufFree(C);
  DbFmt := 1; DbMajor := 4; DbMinor := 0;
  DbGzip := True;
  KdbLoad := True;
End;

{ --- ouverture --- }

Function DbLoad(Name : String) : Boolean;
Var F : TBuf;
    S1, S2 : LongInt;
    Ok : Boolean;
Begin
  DbLoad := False;
  DbErr := '';
  DbReset;
  BufInit(F);
  If Not ReadFileBuf(Name, F) Then Exit;
  If F.N < 12 Then
  Begin
    DbErr := 'Ce fichier n''est pas une base KeePass.';
    BufFree(F);
    Exit;
  End;
  S1 := G32(F.P, 0); S2 := G32(F.P, 4);
  If S1 <> LongInt($9AA2D903) Then
  Begin
    DbErr := 'Ce fichier n''est pas une base KeePass.';
    BufFree(F);
    Exit;
  End;
  If S2 = LongInt($B54BFB67) Then Ok := KdbxLoad(F)
  Else If S2 = LongInt($B54BFB65) Then Ok := KdbLoad(F)
  Else If S2 = LongInt($B54BFB66) Then
  Begin
    DbErr := 'Format KeePass 2.x pr'#130'liminaire non pris en charge.';
    Ok := False;
  End
  Else
  Begin
    DbErr := 'Signature KeePass inconnue.';
    Ok := False;
  End;
  BufFree(F);
  If Not Ok Then
  Begin
    DbReset;
    Exit;
  End;
  If RootGroup = Nil Then
  Begin
    DbErr := 'La base ne contient pas de groupe racine.';
    DbReset;
    Exit;
  End;
  DbFile := Name;
  DbOpen := True;
  DbDirty := DbFmt = 1;
  DbLoad := True;
End;

{ ==================================================================== }
{ Partie 8 - Ligne de commande : /TEST, /DUMP, /NEW, /CONVERT           }
{ ==================================================================== }

Var
  ToCom : Boolean;              { sortie sur COM1 (mode /TEST) }
  TestFail, TestOk : LongInt;
  CliShowPw : Boolean;

{$IFDEF OS2PC}
Procedure ComOut(S : String);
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
{$ENDIF}

Procedure Out(S : String);
Begin
{$IFDEF OS2PC}
  If ToCom Then ComOut(S) Else WriteLn(S);
{$ELSE}
  WriteLn(S);
{$ENDIF}
End;

Procedure Check(Name : String; Ok : Boolean; Detail : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Out('  OK     ' + Name);
  End
  Else
  Begin
    Inc(TestFail);
    Out('  ECHEC  ' + Name + ' ' + Detail);
  End;
End;

Function HexToBuf(S : String; P : PBytes) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While K * 2 + 1 < Length(S) Do
  Begin
    P^[K] := HexVal(Ord(S[K * 2 + 1])) * 16 + HexVal(Ord(S[K * 2 + 2]));
    Inc(K);
  End;
  HexToBuf := K;
End;

Procedure TestVectors;
Var B : Array[0..1023] Of Byte;
    O : TB64;
    O32, Key : TB32;
    A : TAes;
    T : TTwofish;
    St : TStream;
    Nn : TB16;
    S, Hx : String;
    K, Ms : LongInt;
    X, Y, Z : TBuf;
Begin
  Out('Vecteurs de test officiels :');
  S := 'abc';
  Sha256(@S[1], 3, O32);
  Check('SHA-256 (FIPS 180-4, "abc")', HexStr(@O32, 32) = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad', '');
  Sha512(@S[1], 3, O);
  Check('SHA-512 (FIPS 180-4, "abc")', HexStr(@O, 32) = 'ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a', '');
  S := 'Jefe'; Move(S[1], Key, 4);
  S := 'what do ya want for nothing?';
  HmacSha256(@Key, 4, @S[1], Length(S), O32);
  Check('HMAC-SHA-256 (RFC 4231, cas 2)', HexStr(@O32, 32) = '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843', '');
  For K := 0 To 31 Do Key[K] := K;
  AesKey(A, @Key);
  K := HexToBuf('00112233445566778899aabbccddeeff', @B);
  AesEnc(A, @B);
  Hx := HexStr(@B, 16);
  AesDec(A, @B);
  Check('AES-256 (FIPS 197, annexe C.3)', (Hx = '8ea2b7ca516745bfeafc49904b496089') And
        (HexStr(@B, 16) = '00112233445566778899aabbccddeeff'), Hx);
  FillChar(Key, 32, 0);
  TfKey(T, @Key);
  FillChar(B, 16, 0);
  TfEnc(T, @B);
  Hx := HexStr(@B, 16);
  TfDec(T, @B);
  Check('Twofish-256 (cle nulle)', (Hx = '57ff739d4dc92c1bd7fc01700cc8216f') And (HexStr(@B, 16) = '00000000000000000000000000000000'), Hx);
  For K := 0 To 31 Do Key[K] := K;
  FillChar(Nn, 16, 0); Nn[7] := $4A;
  ChaInit(St, @Key, @Nn, 1);
  S := 'Ladies and Gentlemen of the class of ''99: If I could offer you only one tip for the future, sunscreen would be it.';
  Move(S[1], B, Length(S));
  StreamXor(St, @B, Length(S));
  Check('ChaCha20 (RFC 8439, 2.4.2)', HexStr(@B, 32) = '6e2e359a2568f98041ba0728dd0d6981e97e7aec1d4360c20a27afccfd9fae0b', '');
  For K := 0 To 7 Do Nn[K] := K + 1;
  SalsaInit(St, @Key, @Nn);
  FillChar(B, 200, 0);
  StreamXor(St, @B, 200);
  Check('Salsa20 (cle 00..1f, nonce 01..08)', (HexStr(@B, 16) = '2d8626a68e241c92749dc7efa74b6ee4') And
        (HexStr(@B[128], 16) = '60f1e152867a25534320f73c0ef3af0c'), '');
  { Argon2 : RFC 9106, 5.1 a 5.3 }
  ArgVer := $13; ArgMemK := 32; ArgIter := 3; ArgPar := 4; ArgOutN := 32;
  ArgPwdN := 32; FillChar(ArgPwd, 32, 1); ArgSaltN := 16; FillChar(ArgSalt, 16, 2);
  ArgSecN := 8; FillChar(ArgSec, 8, 3); ArgAdN := 12; FillChar(ArgAd, 12, 4);
  ArgMem := PLongs(BigAlloc(32 * 1024));
  KdfStop := 0;
  ArgType := 0; Argon2Run;
  Check('Argon2d (RFC 9106, 5.1)', HexStr(@ArgOut, 32) = '512b391b6f1162975371d30919734294f868e3be3984f3c1a13a4db9fabe4acb', '');
  ArgType := 1; Argon2Run;
  Check('Argon2i (RFC 9106, 5.2)', HexStr(@ArgOut, 32) = 'c814d9d1dc7f37aa13f0d77f2494bda1c8de6b016dd388d29952a4c4672b6ce8', '');
  ArgType := 2; Argon2Run;
  Check('Argon2id (RFC 9106, 5.3)', HexStr(@ArgOut, 32) = '0d640df58d78766c08c037a34a8b53c9d01ef0452d75b65eb52520e96b01e659', '');
  BigFree(PBytes(ArgMem), 32 * 1024);
  ArgMem := Nil;
  { inflate : flux de zlib (python : gzip de "Cleorium" x 20) }
  BufInit(X); BufInit(Y); BufInit(Z);
  Hx := '1f8b08000000000002ff73ce49cd2fca2ccd55701e3a0c00deb2ccb6b4000000';
  S := '';
  For K := 1 To Length(Hx) Do
    If Hx[K] <> ' ' Then S := S + Hx[K];
  K := HexToBuf(S, @B);
  Check('inflate (gzip de Python/zlib)', GunzipBuf(@B, K, X) And (X.N = 180) And (BytesStr(X.P, 9) = 'Cleorium '), IStr(X.N));
  { deflate puis inflate : texte et octets aleatoires }
  For K := 0 To 1023 Do B[K] := Ord(S[1 + (K Mod 20)]);
  RandBytes(@B[512], 256);
  Y.N := 0;
  GzipBuf(@B, 1024, Y);
  Z.N := 0;
  Check('deflate + inflate (1 Ko, ' + IStr(Y.N) + ' octets compresses)', GunzipBuf(Y.P, Y.N, Z) And (Z.N = 1024) And
        SameBytes(Z.P, @B, 1024), '');
  X.N := 0;
  S := 'Q2zDqW9yaXVt';
  B64Dec(@S[1], Length(S), X);
  Y.N := 0;
  B64Enc(X.P, X.N, Y);
  Check('Base64', (X.N = 9) And (BytesStr(Y.P, Y.N) = S), '');
  BufFree(X); BufFree(Y); BufFree(Z);
  { vitesse d'Argon2 : 8 Mo, 1 passe }
  ArgVer := $13; ArgMemK := 8192; ArgIter := 1; ArgPar := 2; ArgSecN := 0; ArgAdN := 0;
  ArgMem := PLongs(BigAlloc(8192 * 1024));
  If ArgMem <> Nil Then
  Begin
    Ms := MsNow;
    ArgType := 0; Argon2Run;
    Ms := MsNow - Ms;
    Out('  Argon2d 8 Mo, 1 passe : ' + IStr(Ms) + ' ms');
    BigFree(PBytes(ArgMem), 8192 * 1024);
    ArgMem := Nil;
  End
  Else Out('  Argon2d : 8 Mo non allou'#130's');
End;

{ --- base d'exemple (donnees fictives) --- }

Procedure DemoEntry(G : PNode; Title, User, Pw, Url, Notes : String; Icon : LongInt);
Var E : PNode;
Begin
  E := EntryNew(G);
  EntrySet(E, 'Title', Title, DefaultProt('Title'));
  EntrySet(E, 'UserName', User, DefaultProt('UserName'));
  EntrySet(E, 'Password', Pw, True);
  EntrySet(E, 'URL', Url, DefaultProt('URL'));
  EntrySet(E, 'Notes', Notes, DefaultProt('Notes'));
  SetChildRaw(E, nIconID, IStr(Icon));
End;

Function SubGroup(Name : String) : PNode;
Var C : PNode;
Begin
  SubGroup := RootGroup;
  C := RootGroup^.First;
  While C <> Nil Do
  Begin
    If (C^.Nm = nGroup) And (ChildText(C, nName) = Name) Then
    Begin
      SubGroup := C;
      Exit;
    End;
    C := C^.Next;
  End;
End;

Procedure DemoFill;
Var E, G : PNode;
    S : String;
    D, Sc : LongInt;
Begin
  SetChildCp(DbMeta, nDatabaseDescription, 'Base d''exemple de ' + AppName + ' (donn'#130'es fictives)');
  SetChildCp(DbMeta, nDefaultUserName, 'alice');
  DemoEntry(SubGroup('Internet'), 'Forum exemple', 'alice', 'Forum-Exemple-2026!', 'https://forum.exemple.test',
            'Compte fictif du forum de d'#130'monstration.', 1);
  DemoEntry(SubGroup('Internet'), 'Boutique en ligne', 'alice@exemple.test', 'b7#Kq9!zR2', 'https://boutique.exemple.test',
            'Livraison : 12, rue Fictive, Ville-Exemple.', 66);
  DemoEntry(SubGroup('Courriel'), 'Courriel exemple', 'alice@exemple.test', 'Courriel-Demo-42', 'https://courriel.exemple.test',
            'Serveur IMAP : imap.exemple.test (port 993)'#10'Serveur SMTP : smtp.exemple.test (port 465)', 19);
  DemoEntry(SubGroup('Banque'), 'Banque exemple', '000123456', 'Ban-Que-Fictive-7', 'https://banque.exemple.test',
            'Num'#130'ro de client fictif. NIP dans les champs personnalis'#130's.', 37);
  E := SubGroup('Banque')^.First;
  While (E <> Nil) And (E^.Nm <> nEntry) Do E := E^.Next;
  If E <> Nil Then
  Begin
    EntrySet(E, 'NIP', '4321', True);
    EntrySet(E, 'Question secr'#138'te', 'Nom du premier animal : Biscotte', False);
    { expiration passee : l'entree apparait barree / dans Entrees expirees }
    NowDays(D, Sc);
    SetChildRaw(NFind(E, nTimes), nExpiryTime, DateStr(D - 30, 0));
    SetChildBool(NFind(E, nTimes), nExpires, True);
  End;
  DemoEntry(SubGroup('R'#130'seau'), 'Routeur du salon', 'admin', 'Routeur-Exemple-1', 'http://192.0.2.1',
            'Adresse de documentation (RFC 5737) : aucun vrai routeur.', 3);
  DemoEntry(SubGroup('Syst'#138'me'), 'Poste OS2-Zero', 'utilisateur', 'Os2-Zero-Demo', '',
            'Session locale fictive.', 38);
  G := SubGroup('G'#130'n'#130'ral');
  DemoEntry(G, 'Note s'#130'curis'#130'e', '', '', '',
            'Ceci est une note s'#130'curis'#130'e d''exemple.'#10'Elle ne contient aucune donn'#130'e r'#130'elle.', 44);
  E := G^.First;
  While (E <> Nil) And (E^.Nm <> nEntry) Do E := E^.Next;
  If E <> Nil Then
  Begin
    S := 'Piece jointe d''exemple de Cleorium.'#13#10'Donnees fictives seulement.'#13#10;
    EntryAddBin(E, 'LISEZMOI.TXT', @S[1], Length(S));
    { deux versions dans l'historique }
    HistoryPush(E);
    EntrySet(E, 'Title', 'Note s'#130'curis'#130'e (v2)', False);
    HistoryPush(E);
    EntrySet(E, 'Title', 'Note s'#130'curis'#130'e', False);
    SetChildRaw(E, nTags, 'exemple;note');
  End;
End;

{ --- affichage d'une base --- }

Procedure DumpEntry(E : PNode; Ind : String);
Var C, K, V : PNode;
    S : String;
    I : LongInt;
Begin
  Out(Ind + '* ' + EntryTitle(E) + '   [ic'#147'ne ' + IStr(NodeIcon(E)) + ']');
  C := E^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nString Then
    Begin
      K := NFind(C, nKey); V := NFind(C, nValue);
      If NRaw(K) <> 'Title' Then
      Begin
        S := NText(V);
        If (V <> Nil) And V^.Prot And Not CliShowPw Then S := '********';
        For I := 1 To Length(S) Do
          If S[I] < ' ' Then S[I] := '|';
        If V^.Prot Then Out(Ind + '    ' + NText(K) + ' (prot'#130'g'#130') = ' + S)
        Else Out(Ind + '    ' + NText(K) + ' = ' + S);
      End;
    End
    Else If C^.Nm = nBinary Then
      Out(Ind + '    pi'#138'ce jointe : ' + ChildText(C, nKey) + ' (' + IStr(BinSize(C)) + ' octets)')
    Else If (C^.Nm = nTags) And (C^.TxtN > 0) Then Out(Ind + '    '#130'tiquettes : ' + NText(C));
    C := C^.Next;
  End;
  If EntryExpires(E) Then Out(Ind + '    expire : ' + DateShow(ChildRaw(NFind(E, nTimes), nExpiryTime)));
  If HistoryCount(E) > 0 Then
    For I := 0 To HistoryCount(E) - 1 Do
      Out(Ind + '    historique ' + IStr(I + 1) + ' : ' + EntryTitle(HistoryItem(E, I)) + ' (' +
          DateShow(ChildRaw(NFind(HistoryItem(E, I), nTimes), nLastModificationTime)) + ')');
End;

Procedure DumpGroup(G : PNode; Ind : String);
Var C : PNode;
Begin
  Out(Ind + '[' + ChildText(G, nName) + ']');
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nEntry Then DumpEntry(C, Ind + '  ');
    C := C^.Next;
  End;
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nGroup Then DumpGroup(C, Ind + '  ');
    C := C^.Next;
  End;
End;

Function KdfName : String;
Begin
  If DbKdf = kdAes Then KdfName := 'AES-KDF (' + IStr(DbRounds) + ' tours)'
  Else If DbKdf = kdArgon2id Then KdfName := 'Argon2id (' + IStr(DbArgM Div 1024) + ' Mo, ' + IStr(DbArgT) + ' it., ' + IStr(DbArgP) + ' voies)'
  Else KdfName := 'Argon2d (' + IStr(DbArgM Div 1024) + ' Mo, ' + IStr(DbArgT) + ' it., ' + IStr(DbArgP) + ' voies)';
End;

Function CipherName : String;
Begin
  If DbCipher = ciChaCha Then CipherName := 'ChaCha20'
  Else If DbCipher = ciTwofish Then CipherName := 'Twofish-256'
  Else CipherName := 'AES-256';
End;

Function FmtName : String;
Begin
  If DbFmt = 3 Then FmtName := 'KDBX 3.1'
  Else If DbFmt = 1 Then FmtName := 'KeePass 1.x (KDB)'
  Else FmtName := 'KDBX ' + IStr(DbMajor) + '.' + IStr(DbMinor);
End;

Procedure DumpDb;
Begin
  Out('Base : ' + DbFile);
  Out('Format : ' + FmtName + ', ' + CipherName + ', ' + KdfName + ', compression ' + IStr(Ord(DbGzip)));
  Out('Nom : ' + ChildText(DbMeta, nDatabaseName) + '   (g'#130'n'#130'rateur : ' + ChildText(DbMeta, nGenerator) + ')');
  Out(IStr(CountEntries(RootGroup)) + ' entr'#130'e(s), ' + IStr(BinN) + ' pi'#138'ce(s) jointe(s), ' + IStr(NodeCount) + ' noeuds XML');
  DumpGroup(RootGroup, '');
End;

{ options /KDF: /CIPHER: /FMT: /ROUNDS: /MEM: /ITER: /PAR: }
Procedure CliParams(Opt : String);
Var U : String;
    V : LongInt;
Begin
  U := UpStr(Opt);
  If U = '/KDF:AES' Then
  Begin
    If DbKdf <> kdAes Then DbTransOk := False;
    DbKdf := kdAes; DbSaltN := 32; RandBytes(@DbSalt, 32);
  End
  Else If (U = '/KDF:ARGON2D') Or (U = '/KDF:ARGON2ID') Then
  Begin
    If U = '/KDF:ARGON2D' Then DbKdf := kdArgon2d Else DbKdf := kdArgon2id;
    DbSaltN := 32; RandBytes(@DbSalt, 32); DbTransOk := False;
    If DbArgM < 1024 Then DbArgM := 16384;
    If DbArgT < 1 Then DbArgT := 2;
    If DbArgP < 1 Then DbArgP := 2;
    DbArgV := $13;
    If DbFmt = 3 Then DbFmt := 4;    { Argon2 n'existe qu'en KDBX 4 }
  End
  Else If U = '/CIPHER:AES' Then DbCipher := ciAes
  Else If U = '/CIPHER:CHACHA20' Then
  Begin
    DbCipher := ciChaCha;
    If DbFmt = 3 Then DbFmt := 4;
  End
  Else If U = '/CIPHER:TWOFISH' Then DbCipher := ciTwofish
  Else If U = '/FMT:3' Then DbFmt := 3
  Else If U = '/FMT:4' Then DbFmt := 4
  Else If U = '/NOGZIP' Then DbGzip := False
  Else If Copy(U, 1, 8) = '/ROUNDS:' Then
  Begin
    DbRounds := StrToIntDef(Copy(U, 9, 20), DbRounds); DbTransOk := False;
    RandBytes(@DbSalt, 32);
  End
  Else If Copy(U, 1, 5) = '/MEM:' Then
  Begin
    V := StrToIntDef(Copy(U, 6, 20), 0);
    If V > 0 Then DbArgM := V * 1024;
    DbTransOk := False; RandBytes(@DbSalt, 32);
  End
  Else If Copy(U, 1, 6) = '/ITER:' Then
  Begin
    DbArgT := StrToIntDef(Copy(U, 7, 20), DbArgT); DbTransOk := False; RandBytes(@DbSalt, 32);
  End
  Else If Copy(U, 1, 5) = '/PAR:' Then
  Begin
    DbArgP := StrToIntDef(Copy(U, 6, 20), DbArgP); DbTransOk := False; RandBytes(@DbSalt, 32);
  End;
End;

Procedure CliHelp;
Begin
  Out(AppName + ' ' + AppVer + ' - gestionnaire de mots de passe (format KeePass KDBX 3.1 et 4, KDB 1.x en lecture)');
  Out('');
  Out('Syntaxe : CLEORIUM [base.kdbx]');
  Out('          CLEORIUM /TEST [/CON] [base /PW:mot]   essais (vecteurs officiels, base d''exemple) sur COM1');
  Out('          CLEORIUM /DUMP base /PW:mot [/KEY:fichier] [/SHOWPW]');
  Out('          CLEORIUM /NEW base /PW:mot [/KEY:fichier] [/DEMO] [options]');
  Out('          CLEORIUM /CONVERT base nouvelle /PW:mot [/KEY:fichier] [options]');
  Out('          CLEORIUM /KEYFILE fichier.keyx       cr'#130'e un fichier cl'#130' (XML 2.0)');
  Out('          CLEORIUM /BENCH [/CON]               banc d''essai (temps et empreintes) sur COM1');
  Out('');
  Out('Options : /FMT:3 ou /FMT:4, /CIPHER:AES|CHACHA20|TWOFISH, /KDF:AES|ARGON2D|ARGON2ID,');
  Out('          /ROUNDS:n, /MEM:Mo, /ITER:n, /PAR:n, /NOGZIP');
  Out('');
  Out('Attention : /PW: met le mot de passe sur la ligne de commande ; cette option ne sert');
  Out('qu''aux essais. Base d''exemple : C:\CLEORIUM\EXEMPLE.KDBX, mot de passe : demo');
End;

Function CliOpenKey(Var Pw, Kf : String; Have : Boolean) : Boolean;
Begin
  CliOpenKey := False;
  KeyClear;
  If Have Or (Pw <> '') Then KeySetPassword(Pw);
  If Kf <> '' Then
  Begin
    If Not KeyFileLoad(Kf, KeyFileH) Then
    Begin
      Out('Erreur : ' + DbErr);
      Exit;
    End;
    KeyHasFile := True;
  End;
  If Not KeyHasPw And Not KeyHasFile Then KeySetPassword('');
  CliOpenKey := True;
End;

{ essai d'ouverture et d'enregistrement d'une base }
Procedure TestBase(Name, Pw : String);
Var N1, N2, B1 : LongInt;
    Kf, Tmp, Dir : String;
    K : LongInt;
Begin
  Out('Base d''exemple : ' + Name);
  Kf := '';
  If Not CliOpenKey(Pw, Kf, True) Then Exit;
  K := MsNow;
  If Not DbLoad(Name) Then
  Begin
    Check('ouverture', False, DbErr);
    Exit;
  End;
  Check('ouverture (' + FmtName + ', ' + CipherName + ', ' + KdfName + ', ' + IStr(MsNow - K) + ' ms)', True, '');
  N1 := CountEntries(RootGroup); B1 := BinN;
  Out('  ' + IStr(N1) + ' entr'#130'es, ' + IStr(BinN) + ' pi'#138'ce(s) jointe(s)');
  { enregistrement ailleurs (D: est inscriptible sur le CD) puis relecture }
  If DbFile[1] In ['C', 'c'] Then Dir := 'D:\' Else Dir := '';
  Tmp := Dir + 'CLTEST4.KDB';
  K := MsNow;
  Check('enregistrement KDBX 4 (' + Tmp + ', ' + IStr(MsNow - K) + ' ms)', DbSave(Tmp), DbErr);
  If Not DbLoad(Tmp) Then Check('relecture KDBX 4', False, DbErr)
  Else
  Begin
    N2 := CountEntries(RootGroup);
    Check('relecture KDBX 4 (' + IStr(N2) + ' entr'#130'es)', (N2 = N1) And (BinN = B1), '');
    DbFmt := 3;
    Tmp := Dir + 'CLTEST3.KDB';
    K := MsNow;
    Check('enregistrement KDBX 3.1 (AES-KDF, ' + IStr(MsNow - K) + ' ms)', DbSave(Tmp), DbErr);
    If Not DbLoad(Tmp) Then Check('relecture KDBX 3.1', False, DbErr)
    Else Check('relecture KDBX 3.1 (' + IStr(CountEntries(RootGroup)) + ' entr'#130'es)',
               (CountEntries(RootGroup) = N1) And (BinN = B1), '');
  End;
  DbReset;
End;

Procedure RunTest;
Var K : LongInt;
    S, Base, Pw : String;
Begin
  TestFail := 0; TestOk := 0;
  Out(AppName + ' ' + AppVer + ' /TEST');
  TestVectors;
  Base := ''; Pw := 'demo';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If UpStr(Copy(S, 1, 4)) = '/PW:' Then Pw := Copy(S, 5, 255)
    Else If S[1] <> '/' Then Base := S;
  End;
  If Base = '' Then
  Begin
    If FileExists('C:\CLEORIUM\EXEMPLE.KDBX') Then Base := 'C:\CLEORIUM\EXEMPLE.KDBX'
    Else If FileExists('C:\CLEORIUM\EXEMPLE.KDB') Then Base := 'C:\CLEORIUM\EXEMPLE.KDB'
    Else If FileExists('EXEMPLE.KDBX') Then Base := 'EXEMPLE.KDBX';
  End;
  If Base <> '' Then TestBase(Base, Pw) Else Out('  (pas de base d''exemple)');
  Out(AppName + ' /TEST : ' + IStr(TestOk) + ' r'#130'ussi(s), ' + IStr(TestFail) + ' '#130'chec(s)');
  If TestFail = 0 Then Out('RESULTAT : OK') Else Out('RESULTAT : ECHEC');
End;

{$IFDEF OS2PC}
{$OPTIMIZATION OFF}
{$ENDIF}
{ --- banc d'essai (/BENCH) : temps de chaque etape et empreinte de son
  resultat (SHA-256, 8 premiers octets) ; donnees fabriquees par un
  generateur fixe, cles et mots de passe fictifs. Les empreintes ne
  doivent pas changer d'une version du programme a l'autre. --- }

Var
  BnSeed : LongInt;

Procedure BnFill(P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    BnSeed := BnSeed * 1103515245 + 12345;
    P^[K] := Sr(BnSeed, 16) And 255;
  End;
End;

Function BnPrint(P : PBytes; N : LongInt) : String;
Var O : TB32;
Begin
  Sha256(P, N, O);
  BnPrint := HexStr(@O, 8);
End;

Procedure BnLine(Name : String; Ms : LongInt; Res : String);
Begin
  Out(Name + ' : ' + IStr(Ms) + ' ms, empreinte ' + Res);
End;

Procedure RunBench;
Const Mo = 1048576;
Var Buf, Buf2 : PBytes;
    X, Y : TBuf;
    O32, Key : TB32;
    O64 : TB64;
    Iv, Nn : TB16;
    St : TStream;
    T, T0, K, N1, N2 : LongInt;
    S, Fn : String;
    G : PNode;
    Ok : Boolean;
Begin
  Out(AppName + ' ' + AppVer + ' /BENCH');
  T0 := MsNow;
  Buf := BigAlloc(4 * Mo); Buf2 := BigAlloc(4 * Mo);
  If (Buf = Nil) Or (Buf2 = Nil) Then
  Begin
    Out('  m'#130'moire insuffisante');
    Exit;
  End;
  BnSeed := 1; BnFill(Buf, 4 * Mo);
  For K := 0 To 31 Do Key[K] := K * 7 + 1;
  For K := 0 To 15 Do Iv[K] := K * 3 + 5;
  { empreintes }
  T := MsNow; Sha256(Buf, 4 * Mo, O32);
  BnLine('SHA-256 4 Mo', MsNow - T, HexStr(@O32, 8));
  T := MsNow; Sha512(Buf, Mo, O64);
  BnLine('SHA-512 1 Mo', MsNow - T, HexStr(@O64, 8));
  T := MsNow;
  For K := 0 To 15 Do HmacSha256(@Key, 32, @Buf^[K * 65536], 65536, O32);
  BnLine('HMAC-SHA-256 16 x 64 Ko', MsNow - T, HexStr(@O32, 8));
  { chiffrement par blocs (CBC) }
  BufInit(X);
  For K := 1 To 2 Do
  Begin
    X.N := 0; BufAdd(X, Buf, Mo);
    T := MsNow;
    If K = 1 Then CbcEncrypt(ciAes, @Key, @Iv, X) Else CbcEncrypt(ciTwofish, @Key, @Iv, X);
    T := MsNow - T;
    S := BnPrint(X.P, X.N);
    If K = 1 Then BnLine('AES-256 CBC chiffrement 1 Mo', T, S) Else BnLine('Twofish CBC chiffrement 1 Mo', T, S);
    T := MsNow;
    If K = 1 Then Ok := CbcDecrypt(ciAes, @Key, @Iv, X) Else Ok := CbcDecrypt(ciTwofish, @Key, @Iv, X);
    T := MsNow - T;
    Ok := Ok And (X.N = Mo) And SameBytes(X.P, Buf, Mo);
    If Ok Then S := 'retour identique' Else S := 'ECHEC';
    If K = 1 Then BnLine('AES-256 CBC d'#130'chiffrement 1 Mo', T, S) Else BnLine('Twofish CBC d'#130'chiffrement 1 Mo', T, S);
  End;
  BufFree(X);
  { chiffrement par flot }
  Move(Buf^[0], Buf2^[0], 4 * Mo);
  FillChar(Nn, 16, 0); Nn[3] := 9;
  T := MsNow; ChaInit(St, @Key, @Nn, 1); StreamXor(St, Buf2, 4 * Mo); T := MsNow - T;
  BnLine('ChaCha20 4 Mo', T, BnPrint(Buf2, 4 * Mo));
  T := MsNow; SalsaInit(St, @Key, @Iv); StreamXor(St, Buf2, 4 * Mo); T := MsNow - T;
  BnLine('Salsa20 4 Mo', T, BnPrint(Buf2, 4 * Mo));
  { derivation de la cle }
  DbSaltN := 32;
  For K := 0 To 31 Do DbSalt[K] := 255 - K;
  KdfIn := Key;
  DbKdf := kdAes; DbRounds := 60000;
  T := MsNow;
  If KdfPrepare Then KdfCompute;
  KdfCleanup;
  BnLine('AES-KDF 60 000 tours', MsNow - T, HexStr(@KdfOut, 8));
  DbArgV := $13; DbArgK.N := 0; DbArgA.N := 0;
  For K := 1 To 2 Do
  Begin
    If K = 1 Then
    Begin
      DbKdf := kdArgon2d; DbArgM := 16384; DbArgT := 2; DbArgP := 2;
    End
    Else
    Begin
      DbKdf := kdArgon2id; DbArgM := 8192; DbArgT := 3; DbArgP := 1;
    End;
    KdfIn := Key;
    FillChar(KdfOut, 32, 0);
    T := MsNow;
    If KdfPrepare Then KdfCompute;
    KdfCleanup;
    If K = 1 Then BnLine('Argon2d 16 Mo, 2 passes, 2 voies', MsNow - T, HexStr(@KdfOut, 8))
    Else BnLine('Argon2id 8 Mo, 3 passes, 1 voie', MsNow - T, HexStr(@KdfOut, 8));
  End;
  { compression : texte d'apparence XML (1 Mo) }
  N1 := 0; K := 0;
  While N1 < Mo - 200 Do
  Begin
    S := '<Entry><String><Key>Title</Key><Value>Entr'#130'e ' + IStr(K) + '</Value></String><Value>' +
         IStr((K * 7919) Mod 100003) + '</Value></Entry>'#10;
    Move(S[1], Buf^[N1], Length(S));
    N1 := N1 + Length(S); Inc(K);
  End;
  BufInit(X); BufInit(Y);
  T := MsNow; GzipBuf(Buf, N1, X); T := MsNow - T;
  BnLine('deflate (gzip) ' + IStr(N1) + ' -> ' + IStr(X.N) + ' octets', T, BnPrint(X.P, X.N));
  T := MsNow; Ok := GunzipBuf(X.P, X.N, Y); T := MsNow - T;
  Ok := Ok And (Y.N = N1) And SameBytes(Y.P, Buf, N1);
  If Ok Then S := 'retour identique' Else S := 'ECHEC';
  BnLine('inflate', T, S);
  X.N := 0; Y.N := 0;
  T := MsNow; B64Enc(Buf2, Mo, X); T := MsNow - T;
  BnLine('Base64 codage 1 Mo', T, BnPrint(X.P, X.N));
  T := MsNow; B64Dec(X.P, X.N, Y); T := MsNow - T;
  Ok := (Y.N = Mo) And SameBytes(Y.P, Buf2, Mo);
  If Ok Then S := 'retour identique' Else S := 'ECHEC';
  BnLine('Base64 d'#130'codage', T, S);
  BufFree(X); BufFree(Y);
  BigFree(Buf, 4 * Mo); BigFree(Buf2, 4 * Mo);
  { base de 400 entrees fictives : XML, enregistrement et relecture }
  KeyClear; KeySetPassword('banc-fictif');
  DbNewDoc('Banc');
  T := MsNow;
  G := RootGroup;
  For K := 1 To 400 Do
    DemoEntry(G, 'Entr'#130'e fictive ' + IStr(K), 'utilisateur' + IStr(K), 'mot-fictif-' + IStr(K * 37),
              'https://site' + IStr(K) + '.exemple.test', 'Note fictive num'#130'ro ' + IStr(K) + '.', K Mod 69);
  N1 := CountEntries(RootGroup);
  BnLine('base : 400 entr'#130'es cr'#130#130'es', MsNow - T, IStr(N1));
  BufInit(X);
  T := MsNow; XmlWrite(X, DbDoc);
  BnLine('XML : '#130'criture', MsNow - T, IStr(X.N) + ' octets');
  T := MsNow; G := XmlParse(X.P, X.N); T := MsNow - T;
  Ok := G <> Nil;
  If Ok Then NFree(G);
  If Ok Then S := 'analyse OK' Else S := 'ECHEC';
  BnLine('XML : analyse', T, S);
  BufFree(X);
  DbFmt := 4; DbCipher := ciChaCha; DbGzip := True; DbKdf := kdAes; DbRounds := 6000;
  DbSaltN := 32; DbTransOk := False;
  KeyComposite(DbComp);
{$IFDEF OS2PC}
  Fn := 'D:\CLBENCH.KDB';
{$ELSE}
  Fn := 'CLBENCH.KDB';
{$ENDIF}
  T := MsNow; Ok := DbSave(Fn);
  If Ok Then S := 'OK' Else S := 'ECHEC ' + DbErr;
  BnLine('base : enregistrement KDBX 4 (ChaCha20, AES-KDF 6 000 tours)', MsNow - T, S);
  T := MsNow; Ok := DbLoad(Fn);
  N2 := -1;
  If Ok Then N2 := CountEntries(RootGroup);
  If Ok And (N2 = N1) Then S := IStr(N2) + ' entr'#130'es' Else S := 'ECHEC ' + DbErr;
  BnLine('base : relecture', MsNow - T, S);
  DbReset;
  Out(AppName + ' /BENCH : total ' + IStr(MsNow - T0) + ' ms');
End;
{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

{ rend True si la ligne de commande a ete traitee (sans fenetre) }
Function RunCli : Boolean;
Var K, Mode : LongInt;
    S, U, F1, F2, Pw, Kf : String;
    HavePw : Boolean;
Begin
  RunCli := False;
  Mode := 0; F1 := ''; F2 := ''; Pw := ''; Kf := ''; HavePw := False; ToCom := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K); U := UpStr(S);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Then Mode := 9
    Else If U = '/TEST' Then Mode := 1
    Else If U = '/BENCH' Then Mode := 6
    Else If U = '/DUMP' Then Mode := 2
    Else If U = '/NEW' Then Mode := 3
    Else If U = '/CONVERT' Then Mode := 4
    Else If U = '/KEYFILE' Then Mode := 5
    Else If Copy(U, 1, 4) = '/PW:' Then
    Begin
      Pw := Copy(S, 5, 255); HavePw := True;
    End
    Else If Copy(U, 1, 5) = '/KEY:' Then Kf := Copy(S, 6, 255)
    Else If U = '/SHOWPW' Then CliShowPw := True
    Else If U = '/COM' Then ToCom := True
    Else If (Length(S) > 0) And (S[1] <> '/') Then
    Begin
      If F1 = '' Then F1 := S Else F2 := S;
    End;
  End;
  If Mode = 0 Then Exit;
  RunCli := True;
  Case Mode Of
    9 : CliHelp;
    1 : Begin
          ToCom := True;
          For K := 1 To ParamCount Do
            If UpStr(ParamStr(K)) = '/CON' Then ToCom := False;
          RunTest;
        End;
    2 : Begin
          If Not CliOpenKey(Pw, Kf, HavePw) Then Exit;
          If Not DbLoad(F1) Then Out('Erreur : ' + DbErr) Else DumpDb;
        End;
    3 : Begin
          If (F1 = '') Or Not CliOpenKey(Pw, Kf, HavePw) Then
          Begin
            CliHelp;
            Exit;
          End;
          DbNewDoc('Base ' + AppName);
          For K := 1 To ParamCount Do CliParams(ParamStr(K));
          KeyComposite(DbComp);
          For K := 1 To ParamCount Do
            If UpStr(ParamStr(K)) = '/DEMO' Then DemoFill;
          If DbSave(F1) Then Out('Base cr'#130#130'e : ' + F1 + ' (' + FmtName + ', ' + CipherName + ', ' + KdfName + ')')
          Else Out('Erreur : ' + DbErr);
        End;
    4 : Begin
          If (F2 = '') Or Not CliOpenKey(Pw, Kf, HavePw) Then
          Begin
            CliHelp;
            Exit;
          End;
          If Not DbLoad(F1) Then
          Begin
            Out('Erreur : ' + DbErr);
            Exit;
          End;
          For K := 1 To ParamCount Do CliParams(ParamStr(K));
          If DbSave(F2) Then Out('Base enregistr'#130'e : ' + F2 + ' (' + FmtName + ', ' + CipherName + ', ' + KdfName + ')')
          Else Out('Erreur : ' + DbErr);
        End;
    6 : Begin
          ToCom := True;
          For K := 1 To ParamCount Do
            If UpStr(ParamStr(K)) = '/CON' Then ToCom := False;
          RunBench;
        End;
    5 : If KeyFileCreate(F1) Then Out('Fichier cl'#130' cr'#130#130' : ' + F1) Else Out('Erreur : ' + DbErr);
  End;
  DbReset;
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Partie 9 - Presentation Manager : declarations, image en memoire,    }
{            police du VGA, icones, boites de message                   }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_ACTIVATE = $000D; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000; QWL_STYLE = -2;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WC_MLE = $FFFF000A;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $20; ES_UNREADABLE = $80;
  CBS_DROPDOWNLIST = 4;
  EM_SETTEXTLIMIT = $0143; EM_SETREADONLY = $014B;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_SELECTITEM = $0164;
  LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; EN_CHANGE = 4; BN_CLICKED = 1;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_YESNOCANCEL = 5;
  MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { couleurs de PM (WinFillRect, WinDrawText) }
  pcBlue = 1; pcRed = 2; pcGreen = 4; pcGray = 8; pcNavy = 9; pcSilver = 15; pcWhite = -2; pcBlack = -1;

  { image de la fenetre principale }
  ScrW = 632; ScrH = 420;
  { index de la palette de l'image }
  cGris = 0; cBlanc = 1; cNoir = 2; cMarine = 3; cBleu = 4; cVertF = 5; cVert = 6; cBordeaux = 7;
  cRouge = 8; cOlive = 9; cJaune = 10; cSarcelle = 11; cCyan = 12; cViolet = 13; cGrisF = 14;
  cOmbre = 15; cOrange = 16; cGrisC = 17;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetCp(Hmq, Cp : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowBits(H, Index, Data, Mask : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Hab, Hmq, MainFr, MainCl, MenuH : LongInt;
  ZBuf, ZBuf2 : Array[0..511] Of Byte;
  Fb : Array[0..ScrW * ScrH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  BmiI : Array[0..16 + 256 * 4 - 1] Of Byte;     { 16 x 16 (icones des boites) }
  IcoBits : Array[0..255] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  PalRgb : Array[0..31] Of LongInt;

{ chaine terminee par un nul pour PM }
Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
  ZBuf[Length(S)] := 0;
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := Sr(V, 16) And $FFFF;
End;

{ entier signe de 16 bits (coordonnees de la souris) }
Function SX16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
  SX16 := V;
End;

Function WinText(H : LongInt) : String;
Var B : Array[0..299] Of Byte;
    N, K : LongInt;
    S : String;
Begin
  S := '';
  N := WinQueryWindowText(H, 256, LongInt(@B));
  If N > 255 Then N := 255;
  For K := 0 To N - 1 Do
  Begin
    If B[K] = 0 Then Break;
    S := S + Chr(B[K]);
  End;
  WinText := S;
  FillChar(B, SizeOf(B), 0);
End;

Procedure Msg(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, Z(S), Z2(AppName), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure MsgErr(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, Z(S), Z2(AppName), 0, MB_OK Or MB_ERROR Or MB_MOVEABLE);
End;

Function Ask(S : String) : Boolean;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, MainFr, Z(S), Z2(AppName), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES;
End;

Function Ask3(S : String) : LongInt;
Begin
  Ask3 := WinMessageBox(HWND_DESKTOP, MainFr, Z(S), Z2(AppName), 0, MB_YESNOCANCEL Or MB_QUERY Or MB_MOVEABLE);
End;

{ --- image en memoire (8 bits, palette), Y vers le bas --- }

Procedure SetPal(I, C : LongInt);
Begin
  PalRgb[I] := C;
  Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := Sr(C, 8) And 255; Bmi[18 + I * 4] := Sr(C, 16) And 255;
  BmiI[16 + I * 4] := C And 255; BmiI[17 + I * 4] := Sr(C, 8) And 255; BmiI[18 + I * 4] := Sr(C, 16) And 255;
End;

Procedure InitImage;
Var K : LongInt;
    Inf : Array[0..15] Of Byte;
    P : PBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0); FillChar(BmiI, SizeOf(BmiI), 0);
  S32(@Bmi, 0, 16); S32(@Bmi, 4, ScrW); S32(@Bmi, 8, ScrH); S16(@Bmi, 12, 1); S16(@Bmi, 14, 8);
  S32(@BmiI, 0, 16); S32(@BmiI, 4, 16); S32(@BmiI, 8, 16); S16(@BmiI, 12, 1); S16(@BmiI, 14, 8);
  SetPal(cGris, $CCCCCC); SetPal(cBlanc, $FFFFFF); SetPal(cNoir, $000000); SetPal(cMarine, $000080);
  SetPal(cBleu, $0050E0); SetPal(cVertF, $008000); SetPal(cVert, $00C000); SetPal(cBordeaux, $800000);
  SetPal(cRouge, $E00000); SetPal(cOlive, $808000); SetPal(cJaune, $FFE000); SetPal(cSarcelle, $008080);
  SetPal(cCyan, $00E0E0); SetPal(cViolet, $800080); SetPal(cGrisF, $808080); SetPal(cOmbre, $404040);
  SetPal(cOrange, $E07000); SetPal(cGrisC, $E8E8E8);
  FontH := 0;
  FillChar(Inf, SizeOf(Inf), 0);
  S16(@Inf, 0, 14); S16(@Inf, 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := PBytes(G32(@Inf, 8));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], Font, 256 * K);
  FontH := K;
End;

Procedure FFill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ScrW Then X2 := ScrW;
  If Y2 > ScrH Then Y2 := ScrH;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(Fb[(ScrH - 1 - Y) * ScrW + X1], X2 - X1, C);
End;

Procedure FPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (Y >= 0) And (X < ScrW) And (Y < ScrH) Then Fb[(ScrH - 1 - Y) * ScrW + X] := C;
End;

Procedure FHLine(X1, X2, Y, C : LongInt);
Begin
  FFill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure FVLine(X, Y1, Y2, C : LongInt);
Begin
  FFill(X, Y1, X + 1, Y2 + 1, C);
End;

{ relief a la OS/2 : clair en haut a gauche, sombre en bas a droite }
Procedure F3D(X1, Y1, X2, Y2 : LongInt; Raised : Boolean);
Var A, B : LongInt;
Begin
  If Raised Then
  Begin
    A := cBlanc; B := cGrisF;
  End
  Else
  Begin
    A := cGrisF; B := cBlanc;
  End;
  FHLine(X1, X2, Y1, A); FVLine(X1, Y1, Y2, A);
  FHLine(X1, X2, Y2, B); FVLine(X2, Y1, Y2, B);
End;

{ texte (page 850) avec la police 8 x 16 ; MaxW : largeur en points (0 : sans limite) }
Procedure FText(X, Y : LongInt; S : String; C, MaxW : LongInt);
Var K, R, B, I, Row, Ch : LongInt;
Begin
  If FontH = 0 Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (MaxW > 0) And (K * 8 > MaxW) Then Exit;
    Ch := Ord(S[K]);
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ch * FontH + R];
      If B <> 0 Then
      Begin
        Row := Y + R + (16 - FontH) Div 2;
        For I := 0 To 7 Do
          If (B And ($80 Shr I)) <> 0 Then FPix(X + (K - 1) * 8 + I, Row, C);
      End;
    End;
  End;
End;

{ texte coupe avec "..." s'il depasse W points }
Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 1 Then N := 1;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 3) + '...' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;
{ ==================================================================== }
{ Partie 10 - Icones 16 x 16 : les 69 icones standard du format        }
{             (numeros 0 a 68 de KeePass, redessinees pour Cleorium)    }
{             et 7 icones de la barre d'outils (69 a 75)                }
{ ==================================================================== }

{ une lettre par point : . transparent, k noir, w blanc, g gris, G gris
  fonce, D ombre, B marine, b bleu, E vert fonce, e vert, R bordeaux,
  r rouge, Y olive, y jaune, C sarcelle, c cyan, m violet, o orange }

Const
  NIcons = 69;
  icLock = 69; icFind = 70; icDice = 71; icCopyUser = 72; icCopyPw = 73; icAddEnt = 74; icAddGrp = 75;
  IconPix : Array[0..76 * 16 - 1] Of String[16] = (
    '................', '................', '................', '................',   { 0 }
    '................', '..kkkkk.........', '.kkyyykk........', '.kyyyyykkkkkkkk.',
    '.kyykyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kkyyykkkkkkkkk.', '..kkkkk....k.k..',
    '...........k....', '................', '................', '................',
    '................', '.....BBBBBB.....', '....BBbBbbBB....', '...BbbbBbbbbB...',   { 1 }
    '..BbeebBbbbebB..', '.BBbbeeBbbbbeBB.', '.BbbebbBbbbbbbB.', '.BBBBBBBBBBBBBB.',
    '.BbbbbbBbbbebbB.', '.BbbbbbBbeebbbB.', '.BBbbbbBbeebbBB.', '..BbbbbBebbbbB..',
    '...BbbbBbbbbB...', '....BBbBbbBB....', '.....BBBBBB.....', '................',
    '................', '.......kk.......', '.......kk.......', '......kyyk......',   { 2 }
    '......kyyk......', '.....kykkyk.....', '.....kykkyk.....', '....kyykkyyk....',
    '....kyykkyyk....', '...kyyykkyyyk...', '...kyyykkyyyk...', '..kyyyyyyyyyyk..',
    '..kyyyykkyyyyk..', '.kyyyyyyyyyyyyk.', 'kkkkkkkkkkkkkkkk', '................',
    '....kkkkkkkk....', '....kggggggk....', '....kGGGGGek....', '....kggggggk....',   { 3 }
    '....kggggggk....', '....kGGGGGek....', '....kggggggk....', '....kggggggk....',
    '....kGGGGGek....', '....kggggggk....', '....kggggggk....', '....kkkkkkkk....',
    '.......k........', '......kkkk......', '.kkkkkkbbkkkkkk.', '......kkkk......',
    '................', '................', '................', '.kkkkkk.........',   { 4 }
    '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyRRRRyk.', '.kyyyyyyyRrrRyk.',
    '.kyyyyyyyRrrRyk.', '.kyyyyyyyRRRRyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.', '.kkkkkkkkkkkkkk.', '................', '................',
    '................', 'kkkkkkkkkk......', 'kwwwwwwwwk......', 'kwwwwwwwwk......',   { 5 }
    'kwwwwwwwwk......', 'kwwwwwwwwk......', 'kwwwwwkkkkkkkkkk', 'kkkkkkkcccccccck',
    '..k...kcccccccck', '......kcccccccck', '......kcccccccck', '......kcccccccck',
    '......kkkkkkkkkk', '............kk..', '................', '................',
    '................', '.kkkkkkkkkkkkkk.', '.krrrrrkkbbbbbk.', '.krrrrrkkbbbbbk.',   { 6 }
    '.krrrrrkkbbbbbk.', '.krrrrrkkbbbbbk.', '.krrrrrkkbbbbbk.', '.kkkkkkkkkkkkkk.',
    '.kkkkkkkkkkkkkk.', '.keeeeekkyyyyyk.', '.keeeeekkyyyyyk.', '.keeeeekkyyyyyk.',
    '.keeeeekkyyyyyk.', '.keeeeekkyyyyyk.', '.kkkkkkkkkkkkkk.', '................',
    '....k..k..k.....', '....k..k..k.....', '..kkkkkkkkkkkk..', '..kykyykyykyyk..',   { 7 }
    '..kyyyyyyyyyyk..', '..kyyyyyyyyyyk..', '..kyyYYYYYYyyk..', '..kyyyyyyyyyyk..',
    '..kyyYYYYYYyyk..', '..kyyyyyyyyyyk..', '..kyyYYYYYYyyk..', '..kyyyyyyyyyyk..',
    '..kyyYYYYYYyyk..', '..kyyyyyyyyyyk..', '..kyyyyyyyyyyk..', '..kkkkkkkkkkkk..',
    '................', '.....BBBBBB.....', '....BBbBbbBB....', '...BbbbBbbbbB...',   { 8 }
    '..BbeebBbbbebB..', '.BBbbeeBbbbbeBB.', '.BbbebbBbbbbbbB.', '.BBBBBBBBBBBBBB.',
    '.BbbbbbBbbbebbB.', '.BbbbbbBbeebbbB.', '.BBbbbbBbekkkkkk', '..BbbbbBebkggggk',
    '...BbbbBbbkgkkgk', '....BBbBbbkgkkgk', '.....BBBBBkggggk', '..........kkkkkk',
    '................', '................', '................', 'kkkkkkkkkkkkkkkk',   { 9 }
    'kwwwwwwwwwwwwwwk', 'kwwwkkwwwwwwwwwk', 'kwwkookwwGGGGGwk', 'kwwkookwwwwwwwwk',
    'kwwkookwwGGGGGwk', 'kwwwkkwwwwwwwwwk', 'kwbbbbbbwGGGGwwk', 'kwbbbbbbwwwwwwwk',
    'kwwwwwwwwwwwwwwk', 'kkkkkkkkkkkkkkkk', '................', '................',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwwwwwwwwk...',   { 10 }
    '...kwwwwwwwwk...', '...kwGGGGGGwk...', '...kwwwwwwwwk...', '...kwGGGGGGwk...',
    '...kwwwwwwwwk...', '...kwGGGGGGwk...', '...kwwwwwwEwk...', '...kwGGGGEGwk...',
    '...kEwwwEwwwk...', '...kwEwEwwwwk...', '...kkkEkkkkkk...', '................',
    '................', '................', '....DDDDD.......', '....DDDDD.......',   { 11 }
    'kkkkkkkkkkkkkkkk', 'kDDDDDDkkkDDDDDk', 'kDDDDDkkBkkDyyDk', 'kDDDDkBwBBBkDDDk',
    'kDDDDkBBBBBkDDDk', 'kDDDDkBBBBBkDDDk', 'kDDDDkBBBBBkDDDk', 'kDDDDDkkBkkDDDDk',
    'kDDDDDDkkkDDDDDk', 'kkkkkkkkkkkkkkkk', '................', '................',
    '..rrrrr.........', 'rr.....rr.......', '..rrrrr..r......', '.rr...rr..r.....',   { 12 }
    'r..rrr..r.r.....', 'r.r...r.rr.r....', '.kkkkkkr.r.r....', '.kDDDDkr.r.r....',
    '.kDrDDkr.r.r....', 'rkDDDDk.rr.r....', 'rkDDDDk.r.r.....', '.kDDDDkr..r.....',
    '.kDDDDk..r......', 'rkDDDDkrr.......', '.kkkkkk.........', '................',
    '................', '...kkk..........', '..k...k.........', '.k.....k........',   { 13 }
    '.k.....k........', '.k.....k........', '..k...k.........', '...kkk..........',
    '..kkkkk.........', '.kkyyykk........', '.kyGyyykkkkkkkk.', '.kGykyyyyyyyyyk.',
    '.kGyyyyyyyyyyyk.', '.kGyyykkkkkkkkk.', '.Gkkkkk....k.k..', '...........k....',
    '................', '.........kkkk...', '........kyyk....', '.......kyyk.....',   { 14 }
    '......kyyk......', '.....kyyykkkk...', '....kyyyyyyyk...', '...kkkkyyyyk....',
    '......kyyyk.....', '.....kyyyk......', '....kyyk........', '...kyyk.........',
    '..kyk...........', '..kk............', '................', '................',
    '................', '................', '................', '................',   { 15 }
    '.kkkkkkkkkkkkkk.', '.cccccccccccccc.', 'kkkkkkkkkkkkkkkk', 'kggggggggggggggk',
    'kggggggggggggggk', 'kgeeeeeeeeeeeegk', 'kggggggggggggggk', 'kggggggggggggrgk',
    'kkkkkkkkkkkkkkkk', '................', '................', '................',
    '............y...', '.....BBBBBByyy..', '....BBcBccBBy...', '...BcccBccccB...',   { 16 }
    '..BcEEcBcccEcB..', '.BBccEEBccccEBB.', '.BccEccBccccccB.', '.BBBBBBBBBBBBBB.',
    '.BcccccBcccEccB.', '.BcccccBcEEcccB.', '.BBccccBcEEccBB.', '..BccccBEccccB..',
    '...BcccBccccB...', '....BBcBccBB....', '.....BBBBBB.....', '................',
    '................', '.....kkkkkk.....', '...kkggggggkk...', '..kkgwGGGGggkk..',   { 17 }
    '..kgwGGggGGggk..', '.kgcGggggggGggk.', '.kgGGgkkkkgGGgk.', '.kgGggkwwkggGgk.',
    '.kgGggkwwkggGgk.', '.kgGGgkkkkgGGgk.', '.kggGggggggGggk.', '..kggGGggGGggk..',
    '..kkggGGGGggkk..', '...kkggggggkk...', '.....kkkkkk.....', '................',
    '................', '................', '.kkkkkkkkkkkkkk.', '.kggggggggggggk.',   { 18 }
    '.kgbbbbbbbbbbgk.', '.kgbbbbbbbbbbgk.', '.kgbbbbbbbbbbgk.', '.kgbbbbbbbbbbgk.',
    '.kgbbbbbbbbbbgk.', '.kgbbbbbbbbbbgk.', '.kggggggggggggk.', '.kkkkkkkkkkkkkk.',
    '......GGGG......', '....kkkkkkkk....', '................', '................',
    '................', '................', '................', '................',   { 19 }
    '.kkkkkkkkkkkkkk.', '.kkwwwwwwwwwwkk.', '.kwkkwwwwwwkkwk.', '.kwwwkwwwwkwwwk.',
    '.kwwwwkwwkwwwwk.', '.kwwwwwkkwwwwwk.', '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    '................', '.......kk.......', '.......kk.......', '...k.kkkkkk.k...',   { 20 }
    '....kGGGGGGk....', '...kGGGGGGGGk...', '...kGGkkkkGGk...', '.kkkGGkggkGGkkk.',
    '.kkkGGkggkGGkkk.', '...kGGkkkkGGk...', '...kGGGGGGGGk...', '....kGGGGGGk....',
    '...k.kkkkkk.k...', '.......kk.......', '.......kk.......', '................',
    '................', '.....kkkkkk.....', '..kkkkGGGGkkkk..', '..kYYkkkkkkYYk..',   { 21 }
    '..kYwwwwwwwwYk..', '..kYwwwwwwwwYk..', '..kYwwwwwwwwYk..', '..kYwwwwwwEwYk..',
    '..kYwwwwwEwwYk..', '..kYwEwwEwwwYk..', '..kYwwEwEwwwYk..', '..kYwwwEwwwwYk..',
    '..kYwwwwwwwwYk..', '..kYwwwwwwwwYk..', '..kYwwwwwwwwYk..', '..kkkkkkkkkkkk..',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwwwwwwwwk...',   { 22 }
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwyk...', '...kwwwwwwwyk...',
    '...kwwwwwyyyyy..', '...kwwwwwwwyk...', '...kkkkkkkkyk...', '................',
    '................', '................', '.kkkkkkkkkkkkkk.', '.kggggggggggggk.',   { 23 }
    '.kgccccccccccgk.', '.kgcwwwwwccccgk.', '.kgccccccccccgk.', '.kgcwwwwwwwccgk.',
    '.kgccccccccccgk.', '.kgccccccccccgk.', '.kggggggggggggk.', '.kkkkkkkkkkkkkk.',
    '......GGGG......', '....kkkkkkkk....', '................', '................',
    '................', '.........kkkk...', '........kyyk....', '.......kyyk.....',   { 24 }
    '......kyyk......', '.....kyyykkkk...', '....kyyyyyyyk...', '...kkkkyyyyk....',
    '......kyyyk.....', '.....kyyyk......', '....kyyk..rrrrrr', '...kyyk...rrwwrr',
    '..kyk.....rrwwrr', '..kk......rrwwrr', '..........rrwwrr', '..........rrrrrr',
    '................', '............krrr', '............krrr', '..kkkkkkkkkkk...',   { 25 }
    '..kBBBBbbbbbk...', '..kBBBBbbbbbk...', '..kBBBBbbbbbk...', '..kBBBBbbbbbk...',
    '..kBBBBbbbbbk...', '..kkkkkkkkkkk...', '.......kG.......', '.......kG.......',
    '.......kG.......', '.......kG.......', '.......kG.......', '.......kG.......',
    '................', '................', '..kkkGGGGGGkkk..', '..kBBGGGBBGBBk..',   { 26 }
    '..kBBGGGBBGBBk..', '..kBBGGGBBGBBk..', '..kBBGGGGGGBBk..', '..kBBBBBBBBBBk..',
    '..kBBBBBBBBBBk..', '..kBwwwwwwwwBk..', '..kBwwwwwwwwBk..', '..kBwwwwwwwwBk..',
    '..kBwwwwwwwwBk..', '..kkwwwwwwwwkk..', '................', '................',
    '................', '................', '................', '................',   { 27 }
    '................', 'kkkkkkkkkkkkkkkk', 'kggggggggggggggk', 'kggggggggggggggk',
    'kgDDDDDDDDgggggk', 'kggggggggggggegk', 'kggggggggggggggk', 'kkkkkkkkkkkkkkkk',
    '.GGGGGGGGGGGGGG.', '................', '................', '................',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwwwwwwwwk...',   { 28 }
    '...kwwbbbwwwk...', '...kwbwwwbwwk...', '...kwwwwbwwwk...', '...kwwwbwwwwk...',
    '...kwwwwwwwwk...', '...kwwwbwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kkkkkkkkkk...', '................',
    '................', 'kkkkkkkkkkkkkkkk', 'kkkkkkkkkkkkkkkk', 'kkekkkkkkkkkkkkk',   { 29 }
    'kkeekkkkkkkkkkkk', 'kkekkkeeeekkkkkk', 'kkkkkkkkkGGGGGkk', 'kkkkkkkkkGkkkGkk',
    'kkkkkkkkkGkkkGkk', 'kkkkkkkkkyyyyykk', 'kkkkkkkkkyyyyykk', 'kkkkkkkkkyyyyykk',
    '........kyyyyyk.', '........kyyyyyk.', '........kkkkkkk.', '................',
    '................', 'kkkkkkkkkkkkkkkk', 'kBBBBBBBBBBBBBBk', 'kBBBBBBBBBBBBBBk',   { 30 }
    'kkkkkkkkkkkkkkkk', 'kkwkkkkkkkkkkkkk', 'kkwwkkkkkkkkkkkk', 'kkkwwkkkkkkkkkkk',
    'kkwwkkkkkkkkkkkk', 'kkwkkkkkkkkkkkkk', 'kkkkkkwwwwwkkkkk', 'kkkkkkkkkkkkkkkk',
    'kkkkkkkkkkkkkkkk', 'kkkkkkkkkkkkkkkk', '................', '................',
    '................', '...kkkkkkkkkk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',   { 31 }
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', 'kkkkkkkkkkkkkkkk', 'kggggggggggggggk',
    'kggggggggggggegk', 'kggggggggggggggk', 'kggkkkkkkkkkkggk', 'kggkwwwwwwwwkggk',
    'kkkkwGGGGGGwkkkk', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kkkkkkkkkk...',
    '................', '.kkkkkk..kkkkkk.', '.krrrrk..keeeek.', '.krrrrk..keeeek.',   { 32 }
    '.krrrrk..keeeek.', '.krrrrk..keeeek.', '.kkkkkk..kkkkkk.', '................',
    '................', '.kkkkkk..kkkkkk.', '.kbbbbk..kyyyyk.', '.kbbbbk..kyyyyk.',
    '.kbbbbk..kyyyyk.', '.kbbbbk..kyyyyk.', '.kkkkkk..kkkkkk.', '................',
    '................', '................', '....k...........', '....kk..........',   { 33 }
    '....kek.........', '....keek........', '....keeek.......', '....keeeek......',
    '....keeeeek.....', '....keeeek......', '....keekk.......', '....kek.........',
    '....kk..........', '....k...........', '................', '................',
    '................', '.......kk.......', '.......kk.......', '...k.kkkkkk.k...',   { 34 }
    '....kbbbbbbk....', '...kbbbbbbbbk...', '...kbbkkkkbbk...', '.kkkbbkggkbbkkk.',
    '.kkkbbkggkbbkkk.', '...kbbkkkkbbk...', '...kbbbbbbkYk...', '....kbbbbbbkY...',
    '...k.kkkkkk.kY..', '.......kk....kY.', '.......kk.....kY', '...............k',
    '................', '................', '.kkkkkkkkkkkkkk.', '.kggggggggggggk.',   { 35 }
    '.kgbbbccccbbbgk.', '.kgbbcceeccbbgk.', '.kgbbceeeecbbgk.', '.kgbbceeeecbbgk.',
    '.kgbbcceeccbbgk.', '.kgbbbccccbbbgk.', '.kggggggggggggk.', '.kkkkkkkkkkkkkk.',
    '......GGGG......', '....kkkkkkkk....', '................', '................',
    '................', '................', 'kkkkkkkkkkkkkkkk', 'kooooooooooooook',   { 36 }
    'kooooooooooooook', 'kkkkkkkkkkkkkkkk', '.kYYYYYYYYYYYYk.', '.kYYYYkkkkYYYYk.',
    '.kYYYYkggkYYYYk.', '.kYYYYkkkkYYYYk.', '.kYYYYYYYYYYYYk.', '.kYYYYYYYYYYYYk.',
    '.kYYYYYYYYYYYYk.', '.kYYYYYYYYYYYYk.', '.kkkkkkkkkkkkkk.', '................',
    '................', '.......kk.......', '.....kkyykk.....', '...kk..yy..kk...',   { 37 }
    '.kggggggggggggk.', 'kkkkkkkkkkkkkkkk', '..Gw..Gw.Gw..Gw.', '..Gw..Gw.Gw..Gw.',
    '..Gw..Gw.Gw..Gw.', '..Gw..Gw.Gw..Gw.', '..Gw..Gw.Gw..Gw.', '..Gw..Gw.Gw..Gw.',
    '..Gw..Gw.Gw..Gw.', 'GGGGGGGGGGGGGGGG', 'kkkkkkkkkkkkkkkk', '................',
    '................', '..........rrreee', '..........rrreee', '..........bbbyyy',   { 38 }
    '..........bbbyyy', 'kkkkkkkkkkrrrrrr', 'kggggggggggggggk', 'kggggggggggggggk',
    'kgDDDDDDDDgggggk', 'kggggggggggggegk', 'kggggggggggggggk', 'kkkkkkkkkkkkkkkk',
    '.GGGGGGGGGGGGGG.', '................', '................', '................',
    '................', '.....kkkkkk.....', '...kkwwwwwwkk...', '..kkwwwkwwwwkk..',   { 39 }
    '..kwwwwkwwwwwk..', '.kwwwwwkwwwwwwk.', '.kwwwwwkwwwwwwk.', '.kwwwwwkwwwwwwk.',
    '.kwwwwwwkkkkwwk.', '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.', '..kwwwwwwwwwwk..',
    '..kkwwwwwwwwkk..', '...kkwwwwwwkk...', '.....kkkkkk.....', '................',
    '................', '................', '................', '................',   { 40 }
    '.kkkkkkkkkkkkkk.', '.kkwwwwwwwwwwkk.', '.kwkkwwwwwwkkwk.', '.kwwwkwwwwkwwwk.',
    '.kwwwwkwwkwkwwk.', '.kwwwwwkkkkckkk.', '.kwwwwwwwkccckk.', '.kwwwwwwkccccck.',
    '.kkkkkkkkkccckk.', '.........kkckk..', '...........k..k.', '...............k',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwwwwwwwwk...',   { 41 }
    '...kwGGGGGGwk...', '...kwwwwwwwwk...', '...kwGGGGGGwk...', '...kwwwwwwwwk...',
    '...kwGGGGGGwk...', '...kwwwwwwwwk...', '...kwwkrrrrwk...', '...kwwkrrrrwk...',
    '...kwwkrrrrwk...', '...kwwkwwwwwk...', '...kkkkkkkkkk...', '................',
    '................', '................', '................', '................',   { 42 }
    'kkkkkkkkkkkkkkkk', 'kEkkkEkkkEkkkEEk', 'kEkkkEkkkEkkkEEk', 'kEkkkEkkkEkkkEEk',
    'kEkkkEkkkEkkkEEk', 'kEEEEEEEEEEEEEEk', 'kkkkkkkkkkkkkkkk', '.y.y.y.y.y.y.y..',
    '................', '................', '................', '................',
    '......kkkk......', '......k..k......', '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.',   { 43 }
    '...kkkkkkkkkk...', '...kGGGGGGGGk...', '...kGGDGDGDGk...', '...kGGDGDGDGk...',
    '...kGGDGDGDGk...', '...kGGDGDGDGk...', '...kGGDGDGDGk...', '...kGGDGDGDGk...',
    '...kGGDGDGDGk...', '...kGGDGDGDGk...', '...kGGGGGGGGk...', '...kkkkkkkkkk...',
    '................', '.kkkkkkkkkkkkkk.', '.kooooooooooook.', '.kooooooooooook.',   { 44 }
    '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyYYYYYYYYyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyYYYYYYyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyYYYYYYyyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyYYYYYYyyyk.', '.kyyyyyyyyyyyyk.', '.kkkkkkkkkkkkkk.', '................',
    '................', '.....kkkkkk.....', '...kkwwwwwwkk...', '..krrwwkwwwrrk..',   { 45 }
    '..kwrrwkwwrrwk..', '.kwwwrrkwrrwwwk.', '.kwwwwrrrrwwwwk.', '.kwwwwwrrwwwwwk.',
    '.kwwwwrrrrkkwwk.', '.kwwwrrwwrrwwwk.', '.kwwrrwwwwrrwwk.', '..krrwwwwwwrrk..',
    '..krwwwwwwwwrk..', '...kkwwwwwwkk...', '.....kkkkkk.....', '................',
    '................', '.....BBBBBB.....', '...BBbbbbbbBB...', '..BBbbbwwbbbBB..',   { 46 }
    '..BbbbbwwbbbbB..', '.BbbbbbbbbbbbbB.', '.BbbbbbwwbbbbbB.', '.BbbbbbwwbbbbbB.',
    '.BbbbbbwwbbbbbB.', '.BbbbbbwwbbbbbB.', '.BbbbbbwwbbbbbB.', '..BbbbbwwbbbbB..',
    '..BBbbwwwwbbBB..', '...BBbbbbbbBB...', '.....BBBBBB.....', '................',
    '................', '....kkkkkkkk....', '...yyyyyyyyyy...', '..kyyyyyyyyyyk..',   { 47 }
    '.kkkkkkYYkkkkkk.', '.koooooYYoooook.', '.koooooYYoooook.', '.koooooYYoooook.',
    '.YYYYYYYYYYYYYY.', '.koooooYYoooook.', '.koooooYYoooook.', '.koooooYYoooook.',
    '.koooooYYoooook.', '.koooooYYoooook.', '.kkkkkkYYkkkkkk.', '................',
    '................', '................', '................', '.kkkkkk.........',   { 48 }
    '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.', '.kkkkkkkkkkkkkk.', '................', '................',
    '................', '................', '................', '.kkkkkk.........',   { 49 }
    '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kykkkkkkkkkkkkk',
    '.kykoooooooooook', '.kkooooooooooook', '.kkoooooooooooko', '.kkoooooooooooko',
    '.kyoooooooooooko', '.kkoooooooooooko', '................', '................',
    '................', '................', '................', '.kkkkkk.........',   { 50 }
    '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyykkkYkkk.',
    '.kyyyyyykooYook.', '.kyyyyyykooYook.', '.kyyyyyykooYook.', '.kyyyyyykooYook.',
    '.kyyyyyykooYook.', '.kkkkkkkkkkYkkk.', '................', '................',
    '................', '..........kkkk..', '.........k....k.', '.........k....k.',   { 51 }
    '.........k....k.', '.........k......', '.........k......', '...kkkkkkkkkk...',
    '...kyyyyyyyyk...', '...kyyyyyyyyk...', '...kyyykkyyyk...', '...kyyykkyyyk...',
    '...kyyyyyyyyk...', '...kyyyyyyyyk...', '...kkkkkkkkkk...', '................',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwwwwwwwwk...',   { 52 }
    '...kwGGGGGGwk...', '...kwwwwwwwwk...', '...kwGGGkkGwk...', '...kwwwkwwkwk...',
    '...kwwwkwwkwk...', '...kwwkkkkkkk...', '...kwwkyyyykk...', '...kwwkyyyykk...',
    '...kwwkyyyykk...', '...kwwkyyyykk...', '...kkkkkkkkkk...', '................',
    '................', '................', '.............E..', '............Ee..',   { 53 }
    '...........Eee..', '...........Eee..', '..........Eee...', '..E......Eee....',
    '..eE....Eee.....', '..eeE...Eee.....', '...eeE.Eee......', '....eeEee.......',
    '.....eee........', '......e.........', '................', '................',
    '................', '................', '...........ky...', '..........kyk...',   { 54 }
    '.........kyyyk..', '........kyyy..k.', '.......kyyy..k..', '......kyyy..k...',
    '.....kyyy..k....', '....kyyy..k.....', '...kyyy..k......', '..kyyy..k.......',
    '..kyy..k........', '.kkk..k.........', '.kk..k..........', '................',
    '................', '................', 'kkkkkkkkkkkkkkkk', 'kccccccccccyccck',   { 55 }
    'kcccccccccyyycck', 'kccccccccyyyyyck', 'kcccccccccyyycck', 'kccccccccccyccck',
    'kcccceccccccccck', 'kccceeecceccccck', 'kcceeeeeeeecccck', 'kceeeeeeeeecccck',
    'kEEEEEEEEEEEEEEk', 'kkkkkkkkkkkkkkkk', '................', '................',
    '................', '..kkDkkkkkkkkk..', '..kRDRRRRRRRRk..', '..kRDRRRRRRRRk..',   { 56 }
    '..kRDRyyyyyyRk..', '..kRDRyyyyyyRk..', '..kRDRyyyyyyRk..', '..kRDRRRRRRRRk..',
    '..kRDRRRRRRRRk..', '..kRDRRRRRRRRk..', '..kRDRRRRRRRRk..', '..kRDRRRRRRRRk..',
    '..kRDRRRRRRRRk..', '..kwwwwwwwwwww..', '..kkkkkkkkkkkk..', '................',
    '................', '.kkkkkkkkkkkkkk.', '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.',   { 57 }
    '.kwbbwGGGGGGGwk.', '.kwbbwGGGGGGwwk.', '.kwwwwwwwwwwwwk.', '.kwbbwGGGGGGGwk.',
    '.kwbbwGGGGGGwwk.', '.kwwwwwwwwwwwwk.', '.kwbbwGGGGGGGwk.', '.kwbbwGGGGGGwwk.',
    '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.', '.kkkkkkkkkkkkkk.', '................',
    '................', '................', '......kkkk......', '.....kkookk.....',   { 58 }
    '.....kooook.....', '.....kooook.....', '.....kkookk.....', '......kkkk......',
    '................', '....kkkkkkk.....', '...kbkkyyykk....', '...kbkyyyyykkkkk',
    '...kbkyykyyyyyyy', '...kbkyyyyyyyyyy', '...kkkkyyykkkkkk', '......kkkkk....k',
    '................', '...........kkkk.', '..........kk...k', '..........kk...k',   { 59 }
    '..........kGGG.k', '.........kkkGkkk', '........kGGkkkk.', '.......kGGGk....',
    '......kGGGk.....', '.....kGGGk......', '....kGGGk.......', '..kkGGGk........',
    '.kkkkGk.........', '.kGGkk..........', '.kkkk...........', '..kk............',
    '................', '.......kk.......', '......krrk......', '.....krrrrk.....',   { 60 }
    '....krrrrrrk....', '...krrrrrrrrk...', '..krrrrrrrrrrk..', '.krrrrrrrrrrrrk.',
    'k.kkkkkkkkkkkk.k', '..kwwwwwwwkkkk..', '..kwwwkkkkkckk..', '..kwwwkYYkkkkk..',
    '..kwwwkYYkwwwk..', '..kwwwkYYkwwwk..', '..kwwwkYYkwwwk..', '..kkkkkkkkkkkk..',
    '................', '.......kk.......', '.......kk.......', '......kyyk......',   { 61 }
    '......kyyk......', 'kkkkkkyyyykkkkkk', '.kyyyyyyyyyyyyk.', '..kyyyyyyyyyyk..',
    '...kyyyyyyyyk...', '....kyyyyyyk....', '...kyyyyyyyyk...', '...kyyykkyyyk...',
    '..kyyk..kyyk....', '..kyk....kyk....', '.kk.......kk....', '................',
    '................', '......kkkk......', '.....kkkkkk.....', '....kkwkkwkk....',   { 62 }
    '....kkkkkkkk....', '...kkkkookkkk...', '...kkkkkkkkkk...', '..kkkkwwwwkkkk..',
    '..kkkwwwwwwkkk..', '..kkkwwwwwwkkk..', '..kkkwwwwwwkkk..', '..kkkwwwwwwkkk..',
    '...kkwwwwwwkk...', '...kkwwwwwwkk...', '...ooookkoooo...', '...ooookkoooo...',
    '............GGG.', '.........GGG.kGw', '............kwG.', '...........kwG..',   { 63 }
    '..........wkwG..', '.........wkw.G..', '......GGGGG.....', '.......wkw......',
    '......wk........', '.....wk.........', '....wk..........', '.....k..........',
    '....k...........', '...k............', '..k.............', '................',
    '................', '........Yeee....', '........Yeee....', '.......RY.......',   { 64 }
    '.....RRRYRR.....', '...RRrrrrrrRR...', '...RrrrrrrrrR...', '..RrrwrrrrrrrR..',
    '..RrrwrrrrrrrR..', '..RrrrrrrrrrrR..', '..RrrrrrrrrrrR..', '..RrrrrrrrrrrR..',
    '...RrrrrrrrrR...', '...RRrrrrrrRR...', '.....RRRRRR.....', '.......RR.......',
    '................', '.....kkkkkk.....', '...kkwwwwwwkk...', '..kkwwwwwwwwkk..',   { 65 }
    '..kwwwwwwwwwwk..', '.kwwkwwwwwkwwwk.', '.kwwkwwwwwkwwwk.', '.kwwkwwkwwkwwwk.',
    '.kwwkwkwkwkwwwk.', '.kwwkkwwwkkwwwk.', '.kwwkwwwwwkwwwk.', '..kwwwwwwwwwwk..',
    '..kkwwwwwwwwkk..', '...kkwwwwwwkk...', '.....kkkkkk.....', '................',
    '................', '................', '................', 'kkkkkkkkkkkkkkkk',   { 66 }
    'keeeeeeeeeeeeeek', 'keEeeeEEEEeeeeek', 'keeeeEEwwEEeeeek', 'keeeeEwEEwEeeeek',
    'keeeeEwwwEEeeeek', 'keeeeEEEEEEeeeek', 'keeeeeEEEEeeeEek', 'keeeeeeeeeeeeeek',
    'kkkkkkkkkkkkkkkk', '................', '................', '................',
    '................', '...kkkkkkkk.....', '...kwwwwwwwk....', '...kwGGGGGGwk...',   { 67 }
    '...kwwwwwwwwk...', '...kwGGGGGGwk...', '...kwwwwwwwwk...', '...kwGGGGGGwk...',
    '...kwwwwRwwwk...', '...kwwRRrRRwk...', '...kwwRrrrRwk...', '...kwRrrrrrRk...',
    '...kwwRrrrRwk...', '...kwwRRrRRwk...', '...kkkRkRkRkk...', '......R...R.....',
    '...kkkkkkkkkk...', '...kkkkkkkkkk...', '...kkcccccckk...', '...kkcccccckk...',   { 68 }
    '...kkcccccckk...', '...kkcccccckk...', '...kkkkkkkkkk...', '...kDDDDDDDDk...',
    '...kDggggggDk...', '...kDDDDDDDDk...', '...kDggggggDk...', '...kDDDDDDDDk...',
    '...kDggggggDk...', '...kDDDDDDDDk...', '...kDDDDDDDDk...', '...kkkkkkkkkk...',
    '................', '......kkkk......', '.....k....k.....', '.....k....k.....',   { 69 }
    '.....k....k.....', '.....k....k.....', '.....k....k.....', '...kkkkkkkkkk...',
    '...kyyyyyyyyk...', '...kyyyyyyyyk...', '...kyyykkyyyk...', '...kyyykkyyyk...',
    '...kyyyyyyyyk...', '...kyyyyyyyyk...', '...kkkkkkkkkk...', '................',
    '................', '................', '....kkkkk.......', '...kcwccck......',   { 70 }
    '..kcwccccck.....', '..kccccccck.....', '..kccccccck.....', '..kccccccck.....',
    '..kccccccck.....', '...kccccckk.....', '....kkkkkkkk....', '..........kkk...',
    '...........kkk..', '............kkk.', '.............kk.', '................',
    '................', '.kkkkkkkkkkkkkk.', '.kwwwwwwwwwwwwk.', '.kwRRwwwwwwRRwk.',   { 71 }
    '.kwRRwwwwwwRRwk.', '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.', '.kwwwwwRRwwwwwk.',
    '.kwwwwwRRwwwwwk.', '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.', '.kwRRwwwwwwRRwk.',
    '.kwRRwwwwwwRRwk.', '.kwwwwwwwwwwwwk.', '.kkkkkkkkkkkkkk.', '................',
    '................', '...kkk..........', '..koook.........', '..koook.........',   { 72 }
    '..koook.........', '...kkk.kkkkkkkkk', '.kkkkkkkwwwwwwwk', '.kbbbbbkwwwwwwwk',
    '.kbbbbbkwwwwwwwk', '.kbbbbbkwGGGGGwk', '.kbbbbbkwwwwwwwk', '.kkkkkkkwGGGGGwk',
    '.......kwwwwwwwk', '.......kwGGGGwwk', '.......kwwwwwwwk', '.......kkkkkkkkk',
    '................', 'kkkk............', 'yyykk...........', 'yyyykkkkkkkk....',   { 73 }
    'ykyyyyyyyyyk....', 'yyyyyyyyyyykkkkk', 'yyykkkkkkkkkwwwk', 'kkkk...kkwkwwwwk',
    '.......kkwwwwwwk', '.......kwkkkkkwk', '.......kwwwwwwwk', '.......kwwwwwwwk',
    '.......kwkkkkkwk', '.......kwwwwwwwk', '.......kwwwwwwwk', '.......kkkkkkkkk',
    '................', '................', '................', '..kkkkk.........',   { 74 }
    '.kkyyykk........', '.kyyyyykkkkkkkk.', '.kyykyyyyyyyyyk.', '.kyyyyyyyyyyyyk.',
    '.kkyyykkkkkEEEk.', '..kkkkk....EeE..', '.........EEEeEEE', '.........EeeeeeE',
    '.........EEEeEEE', '...........EeE..', '...........EEE..', '................',
    '................', '................', '................', '.kkkkkk.........',   { 75 }
    '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyyyyk.', '.kyyyyyyyyyEEEk.',
    '.kyyyyyyyyyEeEk.', '.kyyyyyyyEEEeEEE', '.kyyyyyyyEeeeeeE', '.kyyyyyyyEEEeEEE',
    '.kyyyyyyyyyEeEk.', '.kkkkkkkkkkEEEk.', '................', '................');

Function IconColor(Ch : Char) : LongInt;
Begin
  Case Ch Of
    'g' : IconColor := cGris;
    'w' : IconColor := cBlanc;
    'k' : IconColor := cNoir;
    'B' : IconColor := cMarine;
    'b' : IconColor := cBleu;
    'E' : IconColor := cVertF;
    'e' : IconColor := cVert;
    'R' : IconColor := cBordeaux;
    'r' : IconColor := cRouge;
    'Y' : IconColor := cOlive;
    'y' : IconColor := cJaune;
    'C' : IconColor := cSarcelle;
    'c' : IconColor := cCyan;
    'm' : IconColor := cViolet;
    'G' : IconColor := cGrisF;
    'D' : IconColor := cOmbre;
    'o' : IconColor := cOrange;
  Else
    IconColor := -1;
  End;
End;

{ icone N dans l'image principale, coin haut gauche (X, Y) }
Procedure FIcon(X, Y, N : LongInt);
Var R, I, C : LongInt;
    S : String[16];
Begin
  If (N < 0) Or (N > 75) Then N := 0;
  For R := 0 To 15 Do
  Begin
    S := IconPix[N * 16 + R];
    For I := 1 To Length(S) Do
    Begin
      C := IconColor(S[I]);
      If C >= 0 Then FPix(X + I - 1, Y + R, C);
    End;
  End;
End;

{ icone N dans un tableau de 16 x 16 points (boites de dialogue, GpiDrawBits) }
Procedure IconBits(N, Bg : LongInt);
Var R, I, C : LongInt;
    S : String[16];
Begin
  FillChar(IcoBits, SizeOf(IcoBits), Bg);
  If (N < 0) Or (N > 75) Then N := 0;
  For R := 0 To 15 Do
  Begin
    S := IconPix[N * 16 + R];
    For I := 1 To Length(S) Do
    Begin
      C := IconColor(S[I]);
      If C >= 0 Then IcoBits[(15 - R) * 16 + I - 1] := C;
    End;
  End;
End;

{ icone dans une presentation (X, Y : coin bas gauche, coordonnees de PM) }
Procedure DrawIconPs(Hps, X, Y, N, Bg : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  IconBits(N, Bg);
  P[0] := X; P[1] := Y; P[2] := X + 16; P[3] := Y + 16;
  P[4] := 0; P[5] := 0; P[6] := 16; P[7] := 16;
  Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@BmiI), 4, LongInt(@P), $CC, 0);
End;

Function IconName(N : LongInt) : String;
Begin
  Case N Of
    0 : IconName := 'Cl'#130; 1 : IconName := 'Monde'; 2 : IconName := 'Avertissement';
    3 : IconName := 'Serveur r'#130'seau'; 4 : IconName := 'Dossier marqu'#130; 5 : IconName := 'Communication';
    6 : IconName := 'Pi'#138'ces'; 7 : IconName := 'Bloc-notes'; 8 : IconName := 'Prise r'#130'seau';
    9 : IconName := 'Identit'#130; 10 : IconName := 'Document pr'#136't'; 11 : IconName := 'Appareil photo';
    12 : IconName := 'Infrarouge'; 13 : IconName := 'Trousseau'; 14 : IconName := 'Energie';
    15 : IconName := 'Num'#130'riseur'; 16 : IconName := 'Monde (favori)'; 17 : IconName := 'C'#130'd'#130'rom';
    18 : IconName := 'Moniteur'; 19 : IconName := 'Courriel'; 20 : IconName := 'Configuration';
    21 : IconName := 'Presse-papiers'; 22 : IconName := 'Nouveau document'; 23 : IconName := 'Ecran';
    24 : IconName := 'Energie (attention)'; 25 : IconName := 'Bo'#140'te aux lettres'; 26 : IconName := 'Disquette';
    27 : IconName := 'Lecteur'; 28 : IconName := 'Document (question)'; 29 : IconName := 'Terminal chiffr'#130;
    30 : IconName := 'Console'; 31 : IconName := 'Imprimante'; 32 : IconName := 'Programmes';
    33 : IconName := 'Ex'#130'cuter'; 34 : IconName := 'Param'#138'tres'; 35 : IconName := 'Ordinateur en r'#130'seau';
    36 : IconName := 'Archive'; 37 : IconName := 'Banque'; 38 : IconName := 'Lecteur syst'#138'me';
    39 : IconName := 'Horloge'; 40 : IconName := 'Recherche de courriel'; 41 : IconName := 'Document marqu'#130;
    42 : IconName := 'M'#130'moire'; 43 : IconName := 'Corbeille'; 44 : IconName := 'Note';
    45 : IconName := 'Expir'#130; 46 : IconName := 'Information'; 47 : IconName := 'Paquet';
    48 : IconName := 'Dossier'; 49 : IconName := 'Dossier ouvert'; 50 : IconName := 'Dossier et paquet';
    51 : IconName := 'Cadenas ouvert'; 52 : IconName := 'Document verrouill'#130; 53 : IconName := 'Coche';
    54 : IconName := 'Crayon'; 55 : IconName := 'Image'; 56 : IconName := 'Livre';
    57 : IconName := 'Liste'; 58 : IconName := 'Utilisateur et cl'#130; 59 : IconName := 'Outil';
    60 : IconName := 'Maison'; 61 : IconName := 'Etoile'; 62 : IconName := 'Manchot';
    63 : IconName := 'Plume'; 64 : IconName := 'Pomme'; 65 : IconName := 'Encyclop'#130'die';
    66 : IconName := 'Argent'; 67 : IconName := 'Certificat'; 68 : IconName := 'T'#130'l'#130'phone';
  Else
    IconName := 'Ic'#147'ne ' + IStr(N);
  End;
End;
{ ==================================================================== }
{ Partie 11 - Boites de dialogue : moteur commun (controles de PM sur  }
{             un fond gris, onglets du carnet, ordre de la touche Tab)  }
{ ==================================================================== }

{ Une boite est une fenetre-cadre (titre, menu systeme, bordure de
  dialogue) dont la zone cliente porte des controles de PM. Les boites
  s'empilent (niveau 0 a 2 : la boite d'une entree ouvre le generateur,
  qui ouvre une boite de fichier...) ; chaque niveau a ses controles.
  Les etiquettes et les cadres sont dessines dans WM_PAINT ; un carnet
  (onglets en haut, a la Warp) montre les controles de la page choisie
  et cache les autres. Les actions propres a chaque boite passent par
  DlgCmdX, DlgCtlX, DlgPaintX, DlgClickX et DlgTimerX (partie 12). }

Const
  MaxLv = 3; MaxCtl = 64; TabH = 26;
  ckLabel = 1; ckEdit = 2; ckPass = 3; ckButton = 4; ckDefBtn = 5; ckCheck = 6; ckList = 7; ckMle = 8;
  ckCombo = 9; ckBox = 10; ckRead = 11; ckRadio = 12;

Var
  DLv : LongInt;
  DFr, DCl, DW, DH, DTyp, DPg, DNPg, DRes : Array[0..MaxLv - 1] Of LongInt;
  DN, DDef, DAddPg, DFirstTab : Array[0..MaxLv - 1] Of LongInt;
  DDone : Array[0..MaxLv - 1] Of Boolean;
  DTab : Array[0..MaxLv * 6 - 1] Of String[24];
  CHw, CId, CKd, CPg, CX, CY, CW, CH : Array[0..MaxLv * MaxCtl - 1] Of LongInt;
  CTx : Array[0..MaxLv * MaxCtl - 1] Of String[90];
  DlgRegistered, QuitReq : Boolean;
  DTxtBuf : Array[0..299] Of Byte;

Function DlgCmdX(L, Id : LongInt) : Boolean; Forward;
Procedure DlgCtlX(L, Id, Code : LongInt); Forward;
Procedure DlgPaintX(L, Hps : LongInt); Forward;
Procedure DlgClickX(L, X, Y : LongInt; Dbl : Boolean); Forward;
Procedure DlgTimerX(L : LongInt); Forward;

{ texte dans une presentation : X, Y = coin haut gauche (Y vers le bas) }
Procedure PsText(L, Hps, X, Y, W : LongInt; S : String; Fg, Bg : LongInt);
Var R : Array[0..3] Of LongInt;
    K : LongInt;
Begin
  For K := 1 To Length(S) Do DTxtBuf[K - 1] := Ord(S[K]);
  DTxtBuf[Length(S)] := 0;
  R[0] := X; R[2] := X + W; R[3] := DH[L] - Y; R[1] := R[3] - 18;
  Dummy := WinDrawText(Hps, -1, LongInt(@DTxtBuf), LongInt(@R), Fg, Bg, 0);
End;

{ rectangle plein, coordonnees de la boite (Y vers le bas, X2 et Y2 exclus) }
Procedure PsFill(L, Hps, X1, Y1, X2, Y2, C : LongInt);
Var R : Array[0..3] Of LongInt;
Begin
  R[0] := X1; R[2] := X2; R[1] := DH[L] - Y2; R[3] := DH[L] - Y1;
  Dummy := WinFillRect(Hps, LongInt(@R), C);
End;

Procedure PsFrame(L, Hps, X1, Y1, X2, Y2, CTop, CBot : LongInt);
Begin
  PsFill(L, Hps, X1, Y1, X2, Y1 + 1, CTop); PsFill(L, Hps, X1, Y1, X1 + 1, Y2, CTop);
  PsFill(L, Hps, X1, Y2 - 1, X2, Y2, CBot); PsFill(L, Hps, X2 - 1, Y1, X2, Y2, CBot);
End;

Function DIdx(L, Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  DIdx := -1;
  For K := 0 To DN[L] - 1 Do
    If CId[L * MaxCtl + K] = Id Then
    Begin
      DIdx := L * MaxCtl + K;
      Exit;
    End;
End;

Function DHw(L, Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := DIdx(L, Id);
  If I < 0 Then DHw := 0 Else DHw := CHw[I];
End;

Function DText(L, Id : LongInt) : String;
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H = 0 Then DText := '' Else DText := WinText(H);
End;

Procedure DSet(L, Id : LongInt; S : String);
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H <> 0 Then Dummy := WinSetWindowText(H, Z(S));
End;

Function DChk(L, Id : LongInt) : Boolean;
Var H : LongInt;
Begin
  H := DHw(L, Id);
  DChk := (H <> 0) And (WinSendMsg(H, BM_QUERYCHECK, 0, 0) = 1);
End;

Procedure DSetChk(L, Id : LongInt; B : Boolean);
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H <> 0 Then Dummy := WinSendMsg(H, BM_SETCHECK, Ord(B), 0);
End;

Procedure DListClear(L, Id : LongInt);
Begin
  Dummy := WinSendMsg(DHw(L, Id), LM_DELETEALL, 0, 0);
End;

Procedure DListAdd(L, Id : LongInt; S : String);
Begin
  Dummy := WinSendMsg(DHw(L, Id), LM_INSERTITEM, -1, Z(S));
End;

Function DListSel(L, Id : LongInt) : LongInt;
Begin
  DListSel := WinSendMsg(DHw(L, Id), LM_QUERYSELECTION, -1, 0);
End;

Procedure DListSet(L, Id, I : LongInt);
Begin
  If I >= 0 Then Dummy := WinSendMsg(DHw(L, Id), LM_SELECTITEM, I, 1);
End;

Procedure DEnable(L, Id : LongInt; B : Boolean);
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H <> 0 Then Dummy := WinEnableWindow(H, Ord(B));
End;

{ champ masque ou en clair }
Procedure DShowPw(L, Id : LongInt; Show : Boolean);
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H = 0 Then Exit;
  If Show Then Dummy := WinSetWindowBits(H, QWL_STYLE, 0, ES_UNREADABLE)
  Else Dummy := WinSetWindowBits(H, QWL_STYLE, ES_UNREADABLE, ES_UNREADABLE);
  Dummy := WinInvalidateRect(H, 0, 0);
End;

Procedure DReadOnly(L, Id : LongInt; B : Boolean);
Begin
  Dummy := WinSendMsg(DHw(L, Id), EM_SETREADONLY, Ord(B), 0);
End;

Procedure DFocus(L, Id : LongInt);
Var H : LongInt;
Begin
  H := DHw(L, Id);
  If H <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, H);
End;

Procedure DRepaint(L : LongInt);
Begin
  If (L >= 0) And (L < DLv) Then Dummy := WinInvalidateRect(DCl[L], 0, 0);
End;

Function Focusable(I : LongInt) : Boolean;
Begin
  Focusable := Not (CKd[I] In [ckLabel, ckBox]);
End;

{ page visible du carnet }
Procedure DlgPage(L, P : LongInt);
Var K, I : LongInt;
Begin
  DPg[L] := P;
  For K := 0 To DN[L] - 1 Do
  Begin
    I := L * MaxCtl + K;
    If CHw[I] <> 0 Then Dummy := WinShowWindow(CHw[I], Ord((CPg[I] < 0) Or (CPg[I] = P)));
  End;
  { premier controle de la page }
  For K := 0 To DN[L] - 1 Do
  Begin
    I := L * MaxCtl + K;
    If (CHw[I] <> 0) And (CPg[I] = P) And Focusable(I) Then
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, CHw[I]);
      Break;
    End;
  End;
  DRepaint(L);
End;

{ niveau de la boite dont H est la zone cliente }
Function DlgLevel(H : LongInt) : LongInt;
Var K : LongInt;
Begin
  DlgLevel := -1;
  For K := 0 To DLv - 1 Do
    If DCl[K] = H Then DlgLevel := K;
End;

Procedure DlgTab(L : LongInt; Back : Boolean);
Var F, K, I, Cur, N : LongInt;
    Lst : Array[0..MaxCtl - 1] Of LongInt;
Begin
  F := WinQueryFocus(HWND_DESKTOP);
  N := 0; Cur := -1;
  For K := 0 To DN[L] - 1 Do
  Begin
    I := L * MaxCtl + K;
    If (CHw[I] <> 0) And Focusable(I) And ((CPg[I] < 0) Or (CPg[I] = DPg[L])) Then
    Begin
      If CHw[I] = F Then Cur := N;
      Lst[N] := CHw[I];
      Inc(N);
    End;
  End;
  If N = 0 Then Exit;
  If Back Then Dec(Cur) Else Inc(Cur);
  If Cur < 0 Then Cur := N - 1;
  If Cur >= N Then Cur := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Lst[Cur]);
End;

Function DlgProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var L, P, K, I, Fl, Vk, X, Y, Tw, F : LongInt;
    Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  L := DlgLevel(H);
  If L < 0 Then
  Begin
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
    Exit;
  End;
  Case Msg_ Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(P, LongInt(@Rc), pcSilver);
        If DNPg[L] > 0 Then
        Begin
          { carnet : onglets en haut, page en relief }
          Tw := (DW[L] - 16) Div DNPg[L];
          If Tw > 130 Then Tw := 130;
          PsFrame(L, P, 6, TabH + 4, DW[L] - 6, DH[L] - 44, pcWhite, pcGray);
          For K := 0 To DNPg[L] - 1 Do
          Begin
            X := 8 + K * Tw;
            If K = DPg[L] Then
            Begin
              PsFill(L, P, X, 4, X + Tw - 2, TabH + 5, pcSilver);
              PsFill(L, P, X, 4, X + Tw - 2, 5, pcWhite); PsFill(L, P, X, 4, X + 1, TabH + 5, pcWhite);
              PsFill(L, P, X + Tw - 3, 4, X + Tw - 2, TabH + 4, pcGray);
              PsText(L, P, X + 8, 8, Tw - 12, DTab[L * 6 + K], pcBlack, pcSilver);
            End
            Else
            Begin
              PsFrame(L, P, X, 8, X + Tw - 2, TabH + 4, pcWhite, pcGray);
              PsText(L, P, X + 8, 11, Tw - 12, DTab[L * 6 + K], pcNavy, pcSilver);
            End;
          End;
        End;
        For K := 0 To DN[L] - 1 Do
        Begin
          I := L * MaxCtl + K;
          If (CPg[I] >= 0) And (CPg[I] <> DPg[L]) Then Continue;
          If CKd[I] = ckLabel Then PsText(L, P, CX[I], CY[I] + 1, CW[I], CTx[I], pcBlack, pcSilver)
          Else If CKd[I] = ckBox Then
          Begin
            { cadre de groupe : trait creux et titre }
            PsFrame(L, P, CX[I], CY[I] + 8, CX[I] + CW[I], CY[I] + CH[I], pcGray, pcWhite);
            PsFrame(L, P, CX[I] + 1, CY[I] + 9, CX[I] + CW[I] - 1, CY[I] + CH[I] - 1, pcWhite, pcGray);
            If CTx[I] <> '' Then
              PsText(L, P, CX[I] + 8, CY[I], Length(CTx[I]) * 8 + 8, ' ' + CTx[I] + ' ', pcBlack, pcSilver);
          End;
        End;
        DlgPaintX(L, P);
        Dummy := WinEndPaint(P);
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If Not DlgCmdX(L, K) Then
          If (K >= 1) And (K <= 9) Then
          Begin
            DRes[L] := K; DDone[L] := True;
          End;
      End;
    WM_CONTROL : DlgCtlX(L, Lo16(Mp1), Hi16(Mp1));
    WM_TIMER : DlgTimerX(L);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := SX16(Mp1); Y := DH[L] - SX16(Sr(Mp1, 16));
        If (DNPg[L] > 0) And (Y >= 4) And (Y < TabH + 4) Then
        Begin
          Tw := (DW[L] - 16) Div DNPg[L];
          If Tw > 130 Then Tw := 130;
          K := (X - 8) Div Tw;
          If (X >= 8) And (K >= 0) And (K < DNPg[L]) And (K <> DPg[L]) Then DlgPage(L, K);
        End
        Else DlgClickX(L, X, Y, Msg_ = WM_BUTTON1DBLCLK);
        DlgProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) Then
        Begin
          If (Vk = VK_TAB) Or (Vk = VK_BACKTAB) Then DlgTab(L, (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0))
          Else If ((Vk = VK_PAGEDOWN) Or (Vk = VK_PAGEUP)) And ((Fl And KC_CTRL) <> 0) And (DNPg[L] > 0) Then
          Begin
            If Vk = VK_PAGEDOWN Then K := (DPg[L] + 1) Mod DNPg[L] Else K := (DPg[L] + DNPg[L] - 1) Mod DNPg[L];
            DlgPage(L, K);
          End
          Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then
          Begin
            F := WinQueryFocus(HWND_DESKTOP);
            I := -1;
            For K := 0 To DN[L] - 1 Do
              If CHw[L * MaxCtl + K] = F Then I := L * MaxCtl + K;
            If (I >= 0) And (CKd[I] = ckMle) Then DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2)
            Else If (I >= 0) And (CKd[I] In [ckButton, ckDefBtn]) Then
              Dummy := WinPostMsg(H, WM_COMMAND, CId[I], 0)
            Else If DDef[L] > 0 Then Dummy := WinPostMsg(H, WM_COMMAND, DDef[L], 0);
          End
          Else If Vk = VK_ESC Then
          Begin
            If Not DlgCmdX(L, 2) Then
            Begin
              DRes[L] := 2; DDone[L] := True;
            End;
          End
          Else DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
        End
        Else DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE :
      If Not DlgCmdX(L, 2) Then
      Begin
        DRes[L] := 2; DDone[L] := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ nouvelle boite (cachee) : rend son niveau, -1 en cas d'erreur }
Function DlgBegin(Typ, W, H : LongInt; Title : String) : LongInt;
Var L, Fl : LongInt;
Begin
  DlgBegin := -1;
  If DLv >= MaxLv Then Exit;
  If Not DlgRegistered Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('CleoriumDlg'), LongInt(@DlgProc), 0, 0);
    DlgRegistered := True;
  End;
  L := DLv;
  DTyp[L] := Typ; DW[L] := W; DH[L] := H; DN[L] := 0; DPg[L] := 0; DNPg[L] := 0; DAddPg[L] := -1;
  DRes[L] := 0; DDone[L] := False; DDef[L] := 1; DFirstTab[L] := -1;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DCl[L] := 0;
  Inc(DLv);
  DFr[L] := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CleoriumDlg'), Z2(Title), 0, 0, 0, LongInt(@DCl[L]));
  If DFr[L] = 0 Then
  Begin
    Dec(DLv);
    Exit;
  End;
  DlgBegin := L;
End;

Procedure DTabs(L : LongInt; A, B, C, D : String);
Begin
  DTab[L * 6] := A; DTab[L * 6 + 1] := B; DTab[L * 6 + 2] := C; DTab[L * 6 + 3] := D;
  DNPg[L] := 0;
  If A <> '' Then DNPg[L] := 1;
  If B <> '' Then DNPg[L] := 2;
  If C <> '' Then DNPg[L] := 3;
  If D <> '' Then DNPg[L] := 4;
End;

{ ajoute un controle ; X, Y : coin haut gauche, Y vers le bas }
Function DAdd(L, Kind, Id, X, Y, W, H : LongInt; S : String) : LongInt;
Var I, St, Cls, C, Hw, Yp : LongInt;
Begin
  DAdd := 0;
  If DN[L] >= MaxCtl Then Exit;
  I := L * MaxCtl + DN[L];
  Inc(DN[L]);
  CId[I] := Id; CKd[I] := Kind; CPg[I] := DAddPg[L]; CX[I] := X; CY[I] := Y; CW[I] := W; CH[I] := H;
  CTx[I] := Copy(S, 1, 90); CHw[I] := 0;
  If Kind In [ckLabel, ckBox] Then Exit;
  St := WS_TABSTOP;
  If (CPg[I] < 0) Or (CPg[I] = DPg[L]) Then St := St Or WS_VISIBLE;
  Cls := WC_ENTRYFIELD;
  Case Kind Of
    ckEdit : St := St Or ES_AUTOSCROLL Or ES_MARGIN;
    ckPass : St := St Or ES_AUTOSCROLL Or ES_MARGIN Or ES_UNREADABLE;
    ckRead : St := St Or ES_AUTOSCROLL Or ES_MARGIN Or ES_READONLY;
    ckButton : Begin Cls := WC_BUTTON; St := St Or BS_PUSHBUTTON; End;
    ckDefBtn : Begin Cls := WC_BUTTON; St := St Or BS_PUSHBUTTON Or BS_DEFAULT; End;
    ckCheck : Begin Cls := WC_BUTTON; St := St Or BS_AUTOCHECKBOX; End;
    ckRadio : Begin Cls := WC_BUTTON; St := St Or BS_AUTORADIOBUTTON; End;
    ckList : Cls := WC_LISTBOX;
    ckMle : Cls := WC_MLE;
    ckCombo : Begin Cls := WC_COMBOBOX; St := St Or CBS_DROPDOWNLIST; End;
  End;
  Yp := DH[L] - Y - H;
  Hw := WinCreateWindow(DCl[L], Cls, Z(S), St, X, Yp, W, H, DCl[L], HWND_TOP, Id, 0, 0);
  CHw[I] := Hw;
  If Hw = 0 Then Exit;
  If Kind In [ckEdit, ckPass, ckRead] Then Dummy := WinSendMsg(Hw, EM_SETTEXTLIMIT, 250, 0);
  If Kind In [ckCheck, ckRadio] Then
  Begin
    C := pcSilver;
    Dummy := WinSetPresParam(Hw, 4, 4, LongInt(@C));
  End;
  If Kind = ckDefBtn Then DDef[L] := Id;
  DAdd := Hw;
End;

{ etiquette et champ sur une rangee }
Function DField(L, Kind, Id, X, Y, Lw, W : LongInt; Lab, V : String) : LongInt;
Begin
  Dummy := DAdd(L, ckLabel, 0, X, Y + 2, Lw, 18, Lab);
  DField := DAdd(L, Kind, Id, X + Lw, Y, W, 22, V);
End;

{ boutons du bas : OK et Annuler (ou un seul bouton si B2 = '') }
Procedure DButtons(L : LongInt; B1, B2 : String);
Var Y : LongInt;
Begin
  Y := DH[L] - 36;
  If B2 <> '' Then
  Begin
    Dummy := DAdd(L, ckDefBtn, 1, DW[L] - 204, Y, 94, 28, B1);
    Dummy := DAdd(L, ckButton, 2, DW[L] - 104, Y, 94, 28, B2);
  End
  Else Dummy := DAdd(L, ckDefBtn, 1, DW[L] - 104, Y, 94, 28, B1);
End;

{ montre la boite et attend sa fermeture : rend DRes (1 : OK, 2 : Annuler) }
Function DlgRun(L : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
    Q : Array[0..7] Of LongInt;
    Fw, Fh, Sw, Sh, Owner, K, I : LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := DW[L]; Rc[3] := DH[L];
  Dummy := WinCalcFrameRect(DFr[L], LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(DFr[L], HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DFr[L]);
  If L > 0 Then Owner := DFr[L - 1] Else Owner := MainFr;
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 0);
  { premier controle de la page }
  If DFirstTab[L] > 0 Then DFocus(L, DFirstTab[L])
  Else
    For K := 0 To DN[L] - 1 Do
    Begin
      I := L * MaxCtl + K;
      If (CHw[I] <> 0) And Focusable(I) And ((CPg[I] < 0) Or (CPg[I] = DPg[L])) Then
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, CHw[I]);
        Break;
      End;
    End;
  While Not DDone[L] Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      DDone[L] := True; DRes[L] := 2; QuitReq := True;
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 1);
  DlgRun := DRes[L];
End;

Procedure DlgEnd(L : LongInt);
Var Owner, K : LongInt;
Begin
  If (L < 0) Or (L >= DLv) Then Exit;
  { les champs masques sont vides avant destruction }
  For K := 0 To DN[L] - 1 Do
    If (CKd[L * MaxCtl + K] = ckPass) And (CHw[L * MaxCtl + K] <> 0) Then
      Dummy := WinSetWindowText(CHw[L * MaxCtl + K], Z(''));
  Dummy := WinDestroyWindow(DFr[L]);
  DFr[L] := 0; DCl[L] := 0;
  DLv := L;
  If L > 0 Then Owner := DFr[L - 1] Else Owner := MainFr;
  If Owner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
End;
{ ==================================================================== }
{ Partie 12 - Boites de Cleorium : fichier, cle maitre, calcul de la   }
{             cle, generateur, entree, groupe, icones, champ, base,     }
{             options, A propos                                         }
{ ==================================================================== }

Const
  dtFile = 1; dtKey = 2; dtKdf = 3; dtGen = 4; dtEntry = 5; dtGroup = 6; dtIcons = 7; dtField = 8;
  dtDbSet = 9; dtOptions = 10; dtAbout = 11; dtInput = 12; dtMove = 13;
  { mots des phrases de passe (francais, sans accents ; 256 mots = 8 bits par mot) }
  NWords = 256;
  WordList : Array[0..NWords - 1] Of String[10] = (
    'abeille', 'abricot', 'acier', 'agneau', 'aigle', 'aiguille', 'album', 'allumette',
    'amande', 'ananas', 'ancre', 'anneau', 'antenne', 'arbre', 'arche', 'argent',
    'armoire', 'arrosoir', 'atelier', 'avion', 'avocat', 'badge', 'bague', 'baleine',
    'balcon', 'ballon', 'bambou', 'banane', 'banc', 'barque', 'bassin', 'bateau',
    'baton', 'berger', 'beurre', 'biche', 'bijou', 'biscuit', 'blason', 'bobine',
    'bocal', 'bougie', 'bouleau', 'boussole', 'bouton', 'branche', 'brique', 'brosse',
    'buisson', 'cabane', 'cactus', 'cadran', 'caillou', 'calcul', 'camion', 'canard',
    'canot', 'carafe', 'carotte', 'carte', 'castor', 'cerise', 'chalet', 'chameau',
    'chapeau', 'chaton', 'chemin', 'chene', 'cheval', 'chou', 'citron', 'clairon',
    'clocher', 'cloche', 'colline', 'comete', 'compas', 'concert', 'corbeau', 'corde',
    'coton', 'coussin', 'crayon', 'crabe', 'cristal', 'cygne', 'dauphin', 'desert',
    'diamant', 'domino', 'dragon', 'drapeau', 'ecureuil', 'echelle', 'eclair', 'ecorce',
    'ecran', 'enclume', 'epice', 'erable', 'escalier', 'etoile', 'facteur', 'falaise',
    'farine', 'faucon', 'fenetre', 'fermier', 'feuille', 'ficelle', 'figue', 'flamme',
    'fleuve', 'flocon', 'fontaine', 'foret', 'fourmi', 'fraise', 'frigo', 'fromage',
    'fusee', 'galet', 'gant', 'gateau', 'gazon', 'girafe', 'glacier', 'gomme',
    'gorille', 'goutte', 'grain', 'grenier', 'grenouille', 'griffon', 'guitare', 'hamac',
    'hamster', 'harpe', 'hibou', 'hirondelle', 'horloge', 'hublot', 'igloo', 'image',
    'jardin', 'jasmin', 'jeton', 'jongleur', 'journal', 'jumelle', 'kayak', 'koala',
    'lacet', 'lagon', 'lampe', 'lanterne', 'lapin', 'laurier', 'lavande', 'legume',
    'levier', 'lezard', 'licorne', 'lierre', 'limace', 'livre', 'loquet', 'loutre',
    'lumiere', 'lutin', 'manteau', 'marmotte', 'marteau', 'melon', 'meteore', 'miroir',
    'moineau', 'montagne', 'moulin', 'mouton', 'muguet', 'navire', 'neige', 'nuage',
    'oasis', 'ocean', 'oignon', 'olive', 'orange', 'orchidee', 'oreiller', 'otarie',
    'ours', 'outil', 'pagaie', 'palmier', 'panier', 'papillon', 'parapluie', 'pastel',
    'pelican', 'pendule', 'perle', 'phare', 'piano', 'pigeon', 'pinceau', 'pirate',
    'planete', 'plume', 'poivre', 'pomme', 'pont', 'potiron', 'poulpe', 'prairie',
    'puzzle', 'radeau', 'raisin', 'rameau', 'renard', 'requin', 'rivage', 'riviere',
    'robot', 'rocher', 'roseau', 'rubis', 'ruche', 'sablier', 'sapin', 'saphir',
    'satellite', 'sauterelle', 'serpent', 'sifflet', 'singe', 'soleil', 'sommet', 'source',
    'spatule', 'tambour', 'tapis', 'theiere', 'tigre', 'tilleul', 'tomate', 'tortue',
    'toucan', 'tracteur', 'trefle', 'tresor', 'tulipe', 'tunnel', 'vallee', 'violon');

{ ---------------------------------------------------------------------- }
{ Boite de choix d'un fichier (comme celle de SQL Developer : controles  }
{ de PM, car WinFileDlg ne rend que DID_CANCEL dans OS2-Zero)             }
{ ---------------------------------------------------------------------- }

Var
  FbDir, FbMask, FbRes : String;
  FbSave : Boolean;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;
  FbFilt : Array[0..3] Of String[40];
  FbFiltN : LongInt;

Function FbMatch1(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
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
      FbMatch1 := False;
      Exit;
    End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FbMatch1 := J > Length(M);
End;

{ masques separes par des points-virgules }
Function FbMatch(N, M : String) : Boolean;
Var K : LongInt;
Begin
  FbMatch := True;
  M := M + ';';
  While M <> '' Do
  Begin
    K := Pos(';', M);
    If FbMatch1(N, Trim(Copy(M, 1, K - 1))) Then Exit;
    M := Copy(M, K + 1, 255);
  End;
  FbMatch := False;
End;

Procedure FbAdd(L : LongInt; S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  DListAdd(L, 31, S);
End;

Procedure FbFill(L : LongInt);
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt;
    S : String;
Begin
  DListClear(L, 31);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd(L, '[..]');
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
            If (A And $10) <> 0 Then FbAdd(L, '[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbMatch(S, FbMask) Then FbAdd(L, S);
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
    For K := 2 To 25 Do
      If (Sr(Map, K) And 1) <> 0 Then FbAdd(L, '[-' + Chr(65 + K) + '-]');
  DRepaint(L);
End;

{ choix du nom S : True si la boite est finie }
Function FbChoose(L : LongInt; S : String) : Boolean;
Var H, N, A, K : LongInt;
Begin
  FbChoose := False;
  S := Trim(S);
  If S = '' Then Exit;
  If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill(L);
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    S := Copy(S, 2, Length(S) - 2);
    If S = '..' Then
    Begin
      K := Length(FbDir) - 1;
      While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
      If K > 0 Then FbDir := Copy(FbDir, 1, K);
    End
    Else FbDir := FbDir + S + '\';
    FbFill(L);
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFill(L);
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
  Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FbDir := S; FbFill(L);
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := FbBuf[24];
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FbDir := S + '\'; FbFill(L);
      Exit;
    End;
  End;
  FbRes := S;
  FbChoose := True;
End;

{ Kind : 0 bases, 1 fichiers cles, 2 CSV, 3 tous ; Path : nom propose et choisi }
Function FileBox(Title : String; Save : Boolean; Kind : LongInt; Var Path : String) : Boolean;
Var L, I, K : LongInt;
    S : String;
Begin
  FileBox := False;
  Path := Trim(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  S := Copy(Path, I + 1, 255);
  FbSave := Save;
  FbFilt[0] := '*.KDBX;*.KDB'; FbFilt[1] := '*.KEY;*.KEYX;*.*'; FbFilt[2] := '*.CSV'; FbFilt[3] := '*.*';
  If (Kind < 0) Or (Kind > 3) Then Kind := 3;
  FbMask := FbFilt[Kind];
  L := DlgBegin(dtFile, 460, 352, Title);
  If L < 0 Then Exit;
  Dummy := DAdd(L, ckLabel, 0, 10, 10, 200, 18, 'Nom du fichier :');
  Dummy := DAdd(L, ckEdit, 30, 10, 30, 440, 22, S);
  Dummy := DAdd(L, ckList, 31, 10, 80, 440, 176, '');
  Dummy := DAdd(L, ckLabel, 0, 10, 266, 60, 18, 'Type :');
  Dummy := DAdd(L, ckCombo, 32, 70, 264, 380, 22, '');
  DListAdd(L, 32, 'Bases de mots de passe (*.kdbx, *.kdb)');
  DListAdd(L, 32, 'Fichiers cl'#130's (*.key, *.keyx, tous)');
  DListAdd(L, 32, 'Fichiers CSV (*.csv)');
  DListAdd(L, 32, 'Tous les fichiers (*.*)');
  DListSet(L, 32, Kind);
  If Save Then DButtons(L, 'Enregistrer', 'Annuler') Else DButtons(L, 'Ouvrir', 'Annuler');
  FbFill(L);
  DFirstTab[L] := 30;
  FbRes := '';
  K := DlgRun(L);
  DlgEnd(L);
  If (K = 1) And (FbRes <> '') Then
  Begin
    Path := FbRes;
    FileBox := True;
  End;
End;

{ ---------------------------------------------------------------------- }
{ Cle maitre                                                              }
{ ---------------------------------------------------------------------- }

Var
  KdMode : LongInt;          { 0 ouvrir, 1 nouvelle cle (avec repetition), 2 deverrouiller }
  KdPw, KdFile : String;
  KdShow : Boolean;

{ log2(N) x 100 (approche lineaire entre deux puissances de 2) }
Function Log2x100(N : LongInt) : LongInt;
Var K, P : LongInt;
Begin
  If N < 2 Then
  Begin
    Log2x100 := 0;
    Exit;
  End;
  K := 0; P := 1;
  While P * 2 <= N Do
  Begin
    P := P * 2; Inc(K);
  End;
  Log2x100 := K * 100 + ((N - P) * 100) Div P;
End;

{ estimation de l'entropie (bits) d'un mot de passe }
Function PwBits(S : String) : LongInt;
Var K, Pool, Rep, C : LongInt;
    Lo, Up, Di, Sp, Ot : Boolean;
Begin
  Lo := False; Up := False; Di := False; Sp := False; Ot := False;
  Rep := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 97) And (C <= 122) Then Lo := True
    Else If (C >= 65) And (C <= 90) Then Up := True
    Else If (C >= 48) And (C <= 57) Then Di := True
    Else If C < 128 Then Sp := True
    Else Ot := True;
    If (K > 1) And (S[K] = S[K - 1]) Then Inc(Rep);
  End;
  Pool := 0;
  If Lo Then Pool := Pool + 26;
  If Up Then Pool := Pool + 26;
  If Di Then Pool := Pool + 10;
  If Sp Then Pool := Pool + 33;
  If Ot Then Pool := Pool + 64;
  PwBits := ((Length(S) - Rep Div 2) * Log2x100(Pool)) Div 100;
End;

{ barre de qualite dans une boite : X, Y (haut), largeur W }
Procedure QualityBar(L, Hps, X, Y, W : LongInt; S : String);
Var B, F, C : LongInt;
    T : String;
Begin
  B := PwBits(S);
  PsFrame(L, Hps, X, Y, X + W, Y + 12, pcGray, pcWhite);
  PsFill(L, Hps, X + 1, Y + 1, X + W - 1, Y + 11, pcWhite);
  F := (B * (W - 2)) Div 128;
  If F > W - 2 Then F := W - 2;
  If B < 40 Then C := pcRed Else If B < 64 Then C := 6 Else If B < 100 Then C := pcGreen Else C := 12;
  If F > 0 Then PsFill(L, Hps, X + 1, Y + 1, X + 1 + F, Y + 11, C);
  If S = '' Then T := ''
  Else If B < 40 Then T := 'faible'
  Else If B < 64 Then T := 'moyenne'
  Else If B < 100 Then T := 'bonne'
  Else T := 'excellente';
  If T <> '' Then T := IStr(B) + ' bits (' + T + ')';
  PsFill(L, Hps, X + W + 8, Y - 3, X + W + 200, Y + 15, pcSilver);
  PsText(L, Hps, X + W + 8, Y - 3, 190, T, pcBlack, pcSilver);
End;

{ Mode 0 : ouvrir (Name : base) ; 1 : nouvelle cle ; 2 : deverrouiller.
  Remplit KeyPw / KeyFileH (KeyHasPw, KeyHasFile) ; False si Annuler }
Function KeyDialog(Mode : LongInt; Name : String) : Boolean;
Var L, Y, R : LongInt;
    T : String;
Begin
  KeyDialog := False;
  KdMode := Mode; KdShow := False;
  If Mode = 1 Then T := 'Cl'#130' ma'#140'tre' Else If Mode = 2 Then T := 'D'#130'verrouiller la base'
  Else T := 'Ouvrir une base';
  If Mode = 1 Then L := DlgBegin(dtKey, 520, 262, T) Else L := DlgBegin(dtKey, 520, 196, T);
  If L < 0 Then Exit;
  Dummy := DAdd(L, ckLabel, 0, 64, 10, 440, 18, Fit(Name, 440));
  If Mode = 1 Then Dummy := DAdd(L, ckLabel, 0, 64, 30, 440, 18, 'Choisissez le mot de passe et/ou le fichier cl'#130' :')
  Else Dummy := DAdd(L, ckLabel, 0, 64, 30, 440, 18, 'Entrez la cl'#130' ma'#140'tre de la base :');
  Y := 60;
  Dummy := DField(L, ckPass, 10, 14, Y, 136, 260, 'Mot de passe :', '');
  Dummy := DAdd(L, ckCheck, 11, 418, Y + 2, 90, 20, 'Afficher');
  If Mode = 1 Then
  Begin
    Y := Y + 30;
    Dummy := DField(L, ckPass, 12, 14, Y, 136, 260, 'R'#130'p'#130'tition :', '');
    Y := Y + 30;
    Dummy := DAdd(L, ckLabel, 0, 14, Y, 136, 18, 'Qualit'#130' :');
  End;
  Y := Y + 34;
  Dummy := DField(L, ckEdit, 13, 14, Y, 136, 260, 'Fichier cl'#130' :', '');
  Dummy := DAdd(L, ckButton, 14, 418, Y - 2, 40, 26, '...');
  If Mode = 1 Then Dummy := DAdd(L, ckButton, 15, 14, Y + 34, 200, 26, 'Cr'#130'er un fichier cl'#130'...');
  DButtons(L, 'OK', 'Annuler');
  DFirstTab[L] := 10;
  R := DlgRun(L);
  If R = 1 Then
  Begin
    KdPw := DText(L, 10);
    KdFile := Trim(DText(L, 13));
    KeyClear;
    If (KdPw <> '') Or (KdFile = '') Then KeySetPassword(KdPw);
    If KdFile <> '' Then
    Begin
      If KeyFileLoad(KdFile, KeyFileH) Then KeyHasFile := True
      Else
      Begin
        DlgEnd(L);
        MsgErr('Fichier cl'#130' illisible : ' + KdFile + #10 + DbErr);
        KdPw := '';
        Exit;
      End;
    End;
    KeyDialog := True;
  End;
  KdPw := '';
  DlgEnd(L);
End;

Function KeyCmd(L, Id : LongInt) : Boolean;
Var S : String;
Begin
  KeyCmd := False;
  Case Id Of
    1 : If KdMode = 1 Then
        Begin
          If DText(L, 10) <> DText(L, 12) Then
          Begin
            MsgErr('Les deux mots de passe sont diff'#130'rents.');
            DFocus(L, 12);
            KeyCmd := True;
          End
          Else If (DText(L, 10) = '') And (Trim(DText(L, 13)) = '') Then
          Begin
            If Not Ask('Aucun mot de passe ni fichier cl'#130' : la base ne sera prot'#130'g'#130'e par rien.' + #10 +
                       'Continuer quand m'#136'me ?') Then KeyCmd := True;
          End;
        End;
    11 : Begin
           KdShow := DChk(L, 11);
           DShowPw(L, 10, KdShow); DShowPw(L, 12, KdShow);
           KeyCmd := True;
         End;
    14 : Begin
           S := Trim(DText(L, 13));
           If S = '' Then S := 'C:\';
           If FileBox('Fichier cl'#130, False, 1, S) Then DSet(L, 13, S);
           DFocus(L, 13);
           KeyCmd := True;
         End;
    15 : Begin
           S := 'D:\CLEORIUM.KEYX';
           If FileBox('Cr'#130'er un fichier cl'#130, True, 1, S) Then
           Begin
             If FileExists(S) Then
             Begin
               If Not Ask('Le fichier ' + S + ' existe. Le remplacer ?' + #10 +
                          'Les bases qui l''utilisent ne pourront plus '#136'tre ouvertes.') Then
               Begin
                 KeyCmd := True;
                 Exit;
               End;
             End;
             If KeyFileCreate(S) Then
             Begin
               DSet(L, 13, S);
               Msg('Fichier cl'#130' cr'#130#130' : ' + S + #10 +
                   'Gardez-en une copie : sans lui, la base ne peut plus '#136'tre ouverte.');
             End
             Else MsgErr('Impossible de cr'#130'er ' + S + '.');
           End;
           KeyCmd := True;
         End;
  End;
End;

Procedure KeyCtl(L, Id, Code : LongInt);
Begin
  If (Id = 10) And (Code = EN_CHANGE) And (KdMode = 1) Then DRepaint(L);
End;

Procedure KeyPaint(L, Hps : LongInt);
Begin
  DrawIconPs(Hps, 18, DH[L] - 36, icLock, cGris);
  If KdMode = 1 Then QualityBar(L, Hps, 150, 124, 160, DText(L, 10));
End;

{ ---------------------------------------------------------------------- }
{ Calcul de la cle (AES-KDF ou Argon2) dans un fil, avec une barre         }
{ ---------------------------------------------------------------------- }

Var
  KdfDoneF : LongInt;
  KdfTitle : String;

Function KdfThread(Arg : LongInt) : LongInt;
Begin
  KdfCompute;
  KdfDoneF := 1;
  KdfThread := 0;
End;

Function UiRunKdf : Boolean;
Var L, Tid : LongInt;
Begin
  KdfDoneF := 0; KdfStop := 0;
  If DbKdf = kdAes Then KdfTitle := 'AES-KDF, ' + IStr(DbRounds) + ' tours'
  Else
  Begin
    If DbKdf = kdArgon2id Then KdfTitle := 'Argon2id' Else KdfTitle := 'Argon2d';
    KdfTitle := KdfTitle + ', ' + IStr(DbArgM Div 1024) + ' Mo, ' + IStr(DbArgT) + ' it., ' + IStr(DbArgP) + ' voie(s)';
  End;
  L := DlgBegin(dtKdf, 400, 120, AppName);
  If L < 0 Then
  Begin
    KdfCompute;
    UiRunKdf := KdfRc = 0;
    Exit;
  End;
  Dummy := DAdd(L, ckButton, 2, 153, 84, 94, 28, 'Annuler');
  Dummy := WinStartTimer(Hab, DCl[L], 1, 150);
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@KdfThread), 0, 0, 65536) <> 0 Then
  Begin
    KdfCompute;
    KdfDoneF := 1;
  End;
  Dummy := DlgRun(L);
  While KdfDoneF = 0 Do Dummy := DosSleep(10);
  Dummy := WinStopTimer(Hab, DCl[L], 1);
  DlgEnd(L);
  UiRunKdf := KdfRc = 0;
End;

Procedure KdfPaint(L, Hps : LongInt);
Var W : LongInt;
Begin
  DrawIconPs(Hps, 14, DH[L] - 30, icLock, cGris);
  PsText(L, Hps, 40, 10, 350, 'Calcul de la cl'#130' ma'#140'tre...', pcBlack, pcSilver);
  PsText(L, Hps, 40, 28, 350, KdfTitle, pcGray, pcSilver);
  PsFrame(L, Hps, 14, 54, 386, 72, pcGray, pcWhite);
  PsFill(L, Hps, 15, 55, 385, 71, pcWhite);
  W := (KdfProg * 370) Div 1000;
  If W > 370 Then W := 370;
  If W > 0 Then PsFill(L, Hps, 15, 55, 15 + W, 71, pcNavy);
End;

Procedure KdfTimer(L : LongInt);
Begin
  If KdfDoneF <> 0 Then
  Begin
    DRes[L] := 1; DDone[L] := True;
  End
  Else DRepaint(L);
End;

{ ---------------------------------------------------------------------- }
{ Generateur de mots de passe et de phrases de passe                      }
{ ---------------------------------------------------------------------- }

Var
  GnLen, GnWords : LongInt;
  GnUp, GnLow, GnDig, GnSpec, GnSpace, GnSimilar, GnPhrase, GnCap, GnNum : Boolean;
  GnExtra, GnSep, GnResult : String;
  GnFromEntry : Boolean;

Procedure GenDefaults;
Begin
  GnLen := 20; GnWords := 6;
  GnUp := True; GnLow := True; GnDig := True; GnSpec := True; GnSpace := False; GnSimilar := True;
  GnPhrase := False; GnCap := True; GnNum := True;
  GnExtra := ''; GnSep := '-';
End;

Function GenCharset(Cls : LongInt) : String;
Var S : String;
    K : LongInt;
Begin
  S := '';
  Case Cls Of
    0 : For K := 65 To 90 Do S := S + Chr(K);
    1 : For K := 97 To 122 Do S := S + Chr(K);
    2 : S := '0123456789';
    3 : S := '!"#$%&''()*+,-./:;<=>?@[\]^_`{|}~';
    4 : S := ' ';
    5 : S := GnExtra;
  End;
  If GnSimilar Then
  Begin
    For K := Length(S) DownTo 1 Do
      If Pos(S[K], 'Il1O0|`''') > 0 Then Delete(S, K, 1);
  End;
  GenCharset := S;
End;

{ mot de passe : au moins un caractere de chaque classe choisie }
Function GenPassword : String;
Var All, S : String;
    Cs : Array[0..5] Of String;
    Use : Array[0..5] Of Boolean;
    K, T, C : LongInt;
    Ok : Boolean;
Begin
  Use[0] := GnUp; Use[1] := GnLow; Use[2] := GnDig; Use[3] := GnSpec; Use[4] := GnSpace; Use[5] := GnExtra <> '';
  All := '';
  For K := 0 To 5 Do
  Begin
    If Use[K] Then Cs[K] := GenCharset(K) Else Cs[K] := '';
    If Length(All) + Length(Cs[K]) <= 255 Then All := All + Cs[K];
  End;
  If All = '' Then
  Begin
    GenPassword := '';
    Exit;
  End;
  If GnLen < 1 Then GnLen := 1;
  If GnLen > 128 Then GnLen := 128;
  S := '';
  For T := 1 To 64 Do
  Begin
    S := '';
    For K := 1 To GnLen Do S := S + All[RandInt(Length(All)) + 1];
    Ok := True;
    If GnLen >= 4 Then
      For K := 0 To 4 Do
        If Use[K] And (Cs[K] <> '') Then
        Begin
          C := 0;
          While (C < Length(S)) And (Pos(S[C + 1], Cs[K]) = 0) Do Inc(C);
          If C >= Length(S) Then Ok := False;
        End;
    If Ok Then Break;
  End;
  GenPassword := S;
End;

Function GenPhrase : String;
Var S, W : String;
    K, N : LongInt;
Begin
  S := '';
  N := GnWords;
  If N < 1 Then N := 1;
  If N > 20 Then N := 20;
  For K := 1 To N Do
  Begin
    W := WordList[RandInt(NWords)];
    If GnCap Then W[1] := UpCase(W[1]);
    If K > 1 Then S := S + GnSep;
    If Length(S) + Length(W) < 240 Then S := S + W;
  End;
  If GnNum Then S := S + GnSep + IStr(RandInt(100));
  GenPhrase := S;
End;

{ entropie reelle du generateur (bits) }
Function GenBits : LongInt;
Var All : String;
    K : LongInt;
Begin
  If GnPhrase Then
  Begin
    K := GnWords * 8;
    If GnNum Then K := K + 6;
    GenBits := K;
  End
  Else
  Begin
    All := '';
    If GnUp Then All := All + GenCharset(0);
    If GnLow Then All := All + GenCharset(1);
    If GnDig Then All := All + GenCharset(2);
    If GnSpec Then All := All + GenCharset(3);
    If GnSpace Then All := All + ' ';
    GenBits := (GnLen * Log2x100(Length(All) + Length(GnExtra))) Div 100;
  End;
End;

Procedure GenRead(L : LongInt);
Begin
  GnPhrase := DChk(L, 71);
  GnLen := StrToIntDef(DText(L, 72), 20);
  GnUp := DChk(L, 73); GnLow := DChk(L, 74); GnDig := DChk(L, 75); GnSpec := DChk(L, 76);
  GnSpace := DChk(L, 77); GnSimilar := DChk(L, 78); GnExtra := DText(L, 79);
  GnWords := StrToIntDef(DText(L, 80), 6); GnSep := DText(L, 81); GnCap := DChk(L, 82); GnNum := DChk(L, 83);
End;

Procedure GenNew(L : LongInt);
Var I : LongInt;
Begin
  GenRead(L);
  If GnPhrase Then GnResult := GenPhrase Else GnResult := GenPassword;
  DSet(L, 85, GnResult);
  For I := 73 To 79 Do DEnable(L, I, Not GnPhrase);
  DEnable(L, 72, Not GnPhrase);
  For I := 80 To 83 Do DEnable(L, I, GnPhrase);
  DRepaint(L);
End;

Procedure CopyClip(S : String; What : String); Forward;

{ FromEntry : le bouton Accepter rend le mot de passe a la boite de
  l'entree ; sinon il le copie dans le presse-papiers }
Function GenDialog(FromEntry : Boolean; Var Res : String) : Boolean;
Var L : LongInt;
Begin
  GenDialog := False;
  GnFromEntry := FromEntry;
  L := DlgBegin(dtGen, 520, 400, 'G'#130'n'#130'rateur de mots de passe');
  If L < 0 Then Exit;
  Dummy := DAdd(L, ckRadio, 70, 16, 12, 200, 20, 'Mot de passe');
  Dummy := DAdd(L, ckRadio, 71, 230, 12, 200, 20, 'Phrase de passe');
  Dummy := DAdd(L, ckBox, 0, 10, 38, 500, 160, 'Mot de passe');
  Dummy := DField(L, ckEdit, 72, 24, 58, 150, 60, 'Longueur :', IStr(GnLen));
  Dummy := DAdd(L, ckCheck, 73, 24, 88, 230, 20, 'Majuscules (A-Z)');
  Dummy := DAdd(L, ckCheck, 74, 260, 88, 230, 20, 'Minuscules (a-z)');
  Dummy := DAdd(L, ckCheck, 75, 24, 112, 230, 20, 'Chiffres (0-9)');
  Dummy := DAdd(L, ckCheck, 76, 260, 112, 240, 20, 'Sp'#130'ciaux (!#%&*+-/...)');
  Dummy := DAdd(L, ckCheck, 77, 24, 136, 230, 20, 'Espace');
  Dummy := DAdd(L, ckCheck, 78, 260, 136, 240, 20, 'Sans I l 1 O 0 | ` ''');
  Dummy := DField(L, ckEdit, 79, 24, 162, 150, 200, 'Caract'#138'res en plus :', GnExtra);
  Dummy := DAdd(L, ckBox, 0, 10, 202, 500, 84, 'Phrase de passe');
  Dummy := DField(L, ckEdit, 80, 24, 222, 150, 60, 'Nombre de mots :', IStr(GnWords));
  Dummy := DField(L, ckEdit, 81, 260, 222, 100, 40, 'S'#130'parateur :', GnSep);
  Dummy := DAdd(L, ckCheck, 82, 24, 252, 230, 20, 'Majuscule initiale');
  Dummy := DAdd(L, ckCheck, 83, 260, 252, 230, 20, 'Ajouter un nombre');
  Dummy := DField(L, ckEdit, 85, 16, 296, 100, 394, 'R'#130'sultat :', '');
  Dummy := DAdd(L, ckLabel, 0, 16, 324, 100, 18, 'Qualit'#130' :');
  Dummy := DAdd(L, ckButton, 86, 16, DH[L] - 36, 100, 28, '~G'#130'n'#130'rer');
  Dummy := DAdd(L, ckButton, 87, 122, DH[L] - 36, 100, 28, '~Copier');
  If FromEntry Then DButtons(L, 'Accepter', 'Annuler') Else DButtons(L, 'Fermer', '');
  DSetChk(L, 70, Not GnPhrase); DSetChk(L, 71, GnPhrase);
  DSetChk(L, 73, GnUp); DSetChk(L, 74, GnLow); DSetChk(L, 75, GnDig); DSetChk(L, 76, GnSpec);
  DSetChk(L, 77, GnSpace); DSetChk(L, 78, GnSimilar); DSetChk(L, 82, GnCap); DSetChk(L, 83, GnNum);
  GenNew(L);
  DFirstTab[L] := 86;
  If DlgRun(L) = 1 Then
  Begin
    GenRead(L);
    Res := DText(L, 85);
    GenDialog := True;
  End;
  DSet(L, 85, '');
  DlgEnd(L);
  GnResult := '';
End;

Function GenCmd(L, Id : LongInt) : Boolean;
Begin
  GenCmd := False;
  If Id = 86 Then
  Begin
    GenNew(L);
    GenCmd := True;
  End
  Else If Id = 87 Then
  Begin
    CopyClip(DText(L, 85), 'Mot de passe g'#130'n'#130'r'#130);
    GenCmd := True;
  End;
End;

Procedure GenCtl(L, Id, Code : LongInt);
Begin
  If ((Id >= 70) And (Id <= 78)) Or (Id = 82) Or (Id = 83) Then
  Begin
    If (Code = BN_CLICKED) Or (Id = 72) Then GenNew(L);
  End
  Else If (Id = 85) And (Code = EN_CHANGE) Then DRepaint(L);
End;

Procedure GenPaint(L, Hps : LongInt);
Begin
  QualityBar(L, Hps, 116, 328, 160, DText(L, 85));
  PsText(L, Hps, 290, 344, 220, 'Entropie : ' + IStr(GenBits) + ' bits', pcGray, pcSilver);
End;

{ ---------------------------------------------------------------------- }
{ Choix d'une icone                                                       }
{ ---------------------------------------------------------------------- }

Var
  IcSel : LongInt;

Function IconDialog(Var Icon : LongInt) : Boolean;
Var L : LongInt;
Begin
  IconDialog := False;
  IcSel := Icon;
  L := DlgBegin(dtIcons, 368, 254, 'Ic'#147'ne');
  If L < 0 Then Exit;
  DButtons(L, 'OK', 'Annuler');
  If DlgRun(L) = 1 Then
  Begin
    Icon := IcSel;
    IconDialog := True;
  End;
  DlgEnd(L);
End;

Procedure IconPaint(L, Hps : LongInt);
Var K, X, Y : LongInt;
Begin
  PsFill(L, Hps, 10, 10, 358, 168, pcWhite);
  PsFrame(L, Hps, 9, 9, 359, 169, pcGray, pcWhite);
  For K := 0 To NIcons - 1 Do
  Begin
    X := 12 + (K Mod 13) * 26; Y := 12 + (K Div 13) * 26;
    If K = IcSel Then PsFill(L, Hps, X, Y, X + 24, Y + 24, pcNavy);
    If K = IcSel Then DrawIconPs(Hps, X + 4, DH[L] - Y - 20, K, cMarine)
    Else DrawIconPs(Hps, X + 4, DH[L] - Y - 20, K, cBlanc);
  End;
  PsText(L, Hps, 12, 176, 340, IStr(IcSel) + ' : ' + IconName(IcSel), pcBlack, pcSilver);
End;

Procedure IconClick(L, X, Y : LongInt; Dbl : Boolean);
Var K : LongInt;
Begin
  If (X < 12) Or (Y < 12) Or (X >= 12 + 13 * 26) Then Exit;
  K := ((Y - 12) Div 26) * 13 + (X - 12) Div 26;
  If (K < 0) Or (K >= NIcons) Then Exit;
  IcSel := K;
  DRepaint(L);
  If Dbl Then
  Begin
    DRes[L] := 1; DDone[L] := True;
  End;
End;

{ ---------------------------------------------------------------------- }
{ Champ personnalise                                                      }
{ ---------------------------------------------------------------------- }

Function FieldDialog(Var Name, Value : String; Var Prot : Boolean) : Boolean;
Var L : LongInt;
Begin
  FieldDialog := False;
  L := DlgBegin(dtField, 460, 160, 'Champ personnalis'#130);
  If L < 0 Then Exit;
  Dummy := DField(L, ckEdit, 10, 14, 14, 90, 350, 'Nom :', Name);
  Dummy := DField(L, ckEdit, 11, 14, 44, 90, 350, 'Valeur :', Value);
  Dummy := DAdd(L, ckCheck, 12, 104, 76, 340, 20, 'Prot'#130'ger (valeur masqu'#130'e et chiffr'#130'e)');
  DSetChk(L, 12, Prot);
  DButtons(L, 'OK', 'Annuler');
  If DlgRun(L) = 1 Then
  Begin
    Name := Trim(DText(L, 10)); Value := DText(L, 11); Prot := DChk(L, 12);
    FieldDialog := Name <> '';
  End;
  DSet(L, 11, '');
  DlgEnd(L);
End;

Function FieldCmd(L, Id : LongInt) : Boolean;
Var S : String;
Begin
  FieldCmd := False;
  If Id = 1 Then
  Begin
    S := Trim(DText(L, 10));
    If S = '' Then
    Begin
      MsgErr('Le nom du champ est vide.');
      FieldCmd := True;
    End
    Else If IsStdKey(S) Then
    Begin
      MsgErr('"' + S + '" est le nom d''un champ standard.');
      FieldCmd := True;
    End;
  End;
End;

{ ---------------------------------------------------------------------- }
{ Saisie d'un texte                                                       }
{ ---------------------------------------------------------------------- }

Function InputDialog(Title, Lab : String; Var S : String) : Boolean;
Var L : LongInt;
Begin
  InputDialog := False;
  L := DlgBegin(dtInput, 460, 120, Title);
  If L < 0 Then Exit;
  Dummy := DAdd(L, ckLabel, 0, 14, 12, 430, 18, Lab);
  Dummy := DAdd(L, ckEdit, 10, 14, 34, 430, 22, S);
  DButtons(L, 'OK', 'Annuler');
  If DlgRun(L) = 1 Then
  Begin
    S := DText(L, 10);
    InputDialog := True;
  End;
  DlgEnd(L);
End;

{ date saisie "AAAA-MM-JJ HH:MM" (heure facultative) -> jours, secondes }
Function ParseUserDate(S : String; Var Days, Secs : LongInt) : Boolean;
Var Y, M, D, H, Mi, E : LongInt;
Begin
  ParseUserDate := False;
  S := Trim(S);
  If (Length(S) < 10) Or (S[5] <> '-') Or (S[8] <> '-') Then Exit;
  Val(Copy(S, 1, 4), Y, E); If E <> 0 Then Exit;
  Val(Copy(S, 6, 2), M, E); If E <> 0 Then Exit;
  Val(Copy(S, 9, 2), D, E); If E <> 0 Then Exit;
  H := 0; Mi := 0;
  If Length(S) >= 16 Then
  Begin
    Val(Copy(S, 12, 2), H, E); If E <> 0 Then Exit;
    Val(Copy(S, 15, 2), Mi, E); If E <> 0 Then Exit;
  End;
  If (Y < 1) Or (Y > 9999) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Or (H > 23) Or (Mi > 59) Then Exit;
  Days := DaysFromCivil(Y, M, D);
  { heure locale saisie -> UTC de la base }
  Secs := H * 3600 + Mi * 60 - TzOff;
  DayNorm(Days, Secs);
  ParseUserDate := True;
End;

{ ---------------------------------------------------------------------- }
{ Groupe                                                                  }
{ ---------------------------------------------------------------------- }

Var
  GdIcon : LongInt;

Function GroupDialog(G : PNode; IsNew : Boolean) : Boolean;
Var L, D, S : LongInt;
    T : String;
    Tm : PNode;
Begin
  GroupDialog := False;
  GdIcon := NodeIcon(G);
  If IsNew Then T := 'Nouveau groupe' Else T := 'Modifier le groupe';
  L := DlgBegin(dtGroup, 520, 300, T);
  If L < 0 Then Exit;
  Dummy := DField(L, ckEdit, 10, 14, 14, 110, 280, 'Nom :', ChildText(G, nName));
  Dummy := DAdd(L, ckButton, 12, 410, 12, 80, 26, 'Ic'#147'ne...');
  Dummy := DAdd(L, ckLabel, 0, 14, 46, 110, 18, 'Notes :');
  Dummy := DAdd(L, ckMle, 11, 124, 44, 380, 120, Copy(ChildText(G, nNotes), 1, 250));
  Tm := NFind(G, nTimes);
  Dummy := DAdd(L, ckCheck, 13, 14, 176, 108, 20, 'Expire le');
  Dummy := DAdd(L, ckEdit, 14, 124, 174, 150, 22, DateShow(ChildRaw(Tm, nExpiryTime)));
  Dummy := DAdd(L, ckLabel, 0, 282, 176, 220, 18, '(AAAA-MM-JJ HH:MM)');
  Dummy := DAdd(L, ckCheck, 15, 14, 206, 400, 20, 'Inclure ce groupe dans les recherches');
  DSetChk(L, 13, ChildBool(Tm, nExpires, False));
  DSetChk(L, 15, UpStr(ChildRaw(G, nEnableSearching)) <> 'FALSE');
  If Length(ChildText(G, nNotes)) > 250 Then DReadOnly(L, 11, True);
  DButtons(L, 'OK', 'Annuler');
  If DlgRun(L) = 1 Then
  Begin
    If DText(L, 10) <> ChildText(G, nName) Then SetChildCp(G, nName, DText(L, 10));
    If (Length(ChildText(G, nNotes)) <= 250) And (DText(L, 11) <> ChildText(G, nNotes)) Then
      SetChildCp(G, nNotes, DText(L, 11));
    SetChildRaw(G, nIconID, IStr(GdIcon));
    If DChk(L, 13) And ParseUserDate(DText(L, 14), D, S) Then
    Begin
      SetChildRaw(Tm, nExpiryTime, DateStr(D, S));
      SetChildBool(Tm, nExpires, True);
    End
    Else SetChildBool(Tm, nExpires, False);
    If DChk(L, 15) Then
    Begin
      If UpStr(ChildRaw(G, nEnableSearching)) = 'FALSE' Then SetChildRaw(G, nEnableSearching, 'null');
    End
    Else SetChildRaw(G, nEnableSearching, 'false');
    Touch(G);
    GroupDialog := True;
  End;
  DlgEnd(L);
End;

Function GroupCmd(L, Id : LongInt) : Boolean;
Var D, S : LongInt;
Begin
  GroupCmd := False;
  If Id = 12 Then
  Begin
    If IconDialog(GdIcon) Then DRepaint(L);
    GroupCmd := True;
  End
  Else If Id = 1 Then
  Begin
    If Trim(DText(L, 10)) = '' Then
    Begin
      MsgErr('Le nom du groupe est vide.');
      GroupCmd := True;
    End
    Else If DChk(L, 13) And Not ParseUserDate(DText(L, 14), D, S) Then
    Begin
      MsgErr('Date d''expiration invalide (AAAA-MM-JJ HH:MM).');
      GroupCmd := True;
    End;
  End;
End;

Procedure GroupPaint(L, Hps : LongInt);
Begin
  DrawIconPs(Hps, 492, DH[L] - 33, GdIcon, cGris);
End;

{ ---------------------------------------------------------------------- }
{ Entree : carnet a quatre pages (Entree, Avance, Proprietes, Historique) }
{ Les changements se font sur une copie (EdW) ; OK la reporte dans       }
{ l'entree, dont l'ancienne version va dans l'historique.                }
{ ---------------------------------------------------------------------- }

Var
  EdW : PNode;
  EdIcon : LongInt;
  EdFlag, EdShow : Boolean;
  EdLong : Array[0..4] Of Boolean;      { champ trop long pour l'editer (lecture seule) }
  EdCfN : LongInt;
  EdCf : Array[0..63] Of String[80];    { noms des champs personnalises de la liste }

Function StdKeyOf(K : LongInt) : String;
Begin
  Case K Of
    0 : StdKeyOf := 'Title';
    1 : StdKeyOf := 'UserName';
    2 : StdKeyOf := 'Password';
    3 : StdKeyOf := 'URL';
  Else
    StdKeyOf := 'Notes';
  End;
End;

{ controle de la boite pour le champ standard K }
Function EdId(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : EdId := 10;
    1 : EdId := 11;
    2 : EdId := 12;
    3 : EdId := 16;
  Else
    EdId := 20;
  End;
End;

Function FieldLen(E : PNode; Key : String) : LongInt;
Var V : PNode;
Begin
  V := EntryField(E, Key);
  If V = Nil Then FieldLen := 0 Else FieldLen := V^.TxtN;
End;

Procedure EdFillLists(L : LongInt);
Var C, K, V, B : PNode;
    N, I : LongInt;
    S : String;
Begin
  { champs personnalises }
  DListClear(L, 40);
  EdCfN := 0;
  C := EdW^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nString Then
    Begin
      K := NFind(C, nKey); V := NFind(C, nValue);
      If (K <> Nil) And Not IsStdKey(NRaw(K)) And (EdCfN < 64) Then
      Begin
        EdCf[EdCfN] := Copy(NRaw(K), 1, 80);
        Inc(EdCfN);
        If (V <> Nil) And V^.Prot Then S := NText(K) + ' = ******** (prot'#130'g'#130')'
        Else S := NText(K) + ' = ' + NText(V);
        DListAdd(L, 40, Copy(S, 1, 120));
      End;
    End;
    C := C^.Next;
  End;
  { pieces jointes }
  DListClear(L, 44);
  N := EntryBinCount(EdW);
  For I := 0 To N - 1 Do
  Begin
    B := EntryBinNode(EdW, I);
    DListAdd(L, 44, ChildText(B, nKey) + '  (' + IStr(BinSize(B)) + ' octets)');
  End;
  { historique }
  DListClear(L, 60);
  N := HistoryCount(EdW);
  For I := N - 1 DownTo 0 Do
  Begin
    C := HistoryItem(EdW, I);
    S := DateShow(ChildRaw(NFind(C, nTimes), nLastModificationTime)) + '   ' + EntryTitle(C);
    If EntryStr(C, 'UserName') <> '' Then S := S + '  (' + EntryStr(C, 'UserName') + ')';
    DListAdd(L, 60, Copy(S, 1, 120));
  End;
End;

Procedure EdLoad(L : LongInt);
Var K : LongInt;
    Tm, A : PNode;
Begin
  For K := 0 To 4 Do EdLong[K] := FieldLen(EdW, StdKeyOf(K)) > 250;
  DSet(L, 10, EntryStr(EdW, 'Title'));
  DSet(L, 11, EntryStr(EdW, 'UserName'));
  DSet(L, 12, EntryStr(EdW, 'Password'));
  DSet(L, 15, EntryStr(EdW, 'Password'));
  DSet(L, 16, EntryStr(EdW, 'URL'));
  DSet(L, 17, ChildText(EdW, nTags));
  DSet(L, 20, EntryStr(EdW, 'Notes'));
  DReadOnly(L, 10, EdLong[0]); DReadOnly(L, 11, EdLong[1]); DReadOnly(L, 12, EdLong[2]);
  DReadOnly(L, 15, EdLong[2]); DReadOnly(L, 16, EdLong[3]); DReadOnly(L, 20, EdLong[4]);
  Tm := NFind(EdW, nTimes);
  DSetChk(L, 18, ChildBool(Tm, nExpires, False));
  DSet(L, 19, DateShow(ChildRaw(Tm, nExpiryTime)));
  A := NFind(EdW, nAutoType);
  DSetChk(L, 50, ChildBool(A, nEnabled, True));
  DSet(L, 51, ChildText(A, nDefaultAutoTypeSequence));
  DSet(L, 52, ChildText(EdW, nOverrideURL));
  EdIcon := NodeIcon(EdW);
  EdFillLists(L);
  DRepaint(L);
End;

{ reporte les champs de la boite dans la copie ; True si quelque chose change }
Function EdStore(L : LongInt) : Boolean;
Var Ch : Boolean;
    K, D, S : LongInt;
    Tm, A : PNode;
    V : PNode;
Begin
  Ch := EdFlag;
  For K := 0 To 4 Do
    If Not EdLong[K] Then
    Begin
      V := EntryField(EdW, StdKeyOf(K));
      If V <> Nil Then
      Begin
        If EntryUpdate(EdW, StdKeyOf(K), DText(L, EdId(K)),
                       V^.Prot) Then Ch := True;
      End
      Else If EntryUpdate(EdW, StdKeyOf(K), DText(L, EdId(K)),
                          DefaultProt(StdKeyOf(K))) Then Ch := True;
    End;
  If DText(L, 17) <> ChildText(EdW, nTags) Then
  Begin
    If (DText(L, 17) = '') And (NFind(EdW, nTags) = Nil) Then
    Else
    Begin
      SetChildCp(EdW, nTags, DText(L, 17)); Ch := True;
    End;
  End;
  Tm := NChild(EdW, nTimes);
  If DChk(L, 18) Then
  Begin
    If ParseUserDate(DText(L, 19), D, S) And
       ((DateShow(ChildRaw(Tm, nExpiryTime)) <> Trim(DText(L, 19))) Or Not ChildBool(Tm, nExpires, False)) Then
    Begin
      SetChildRaw(Tm, nExpiryTime, DateStr(D, S));
      SetChildBool(Tm, nExpires, True);
      Ch := True;
    End;
  End
  Else If ChildBool(Tm, nExpires, False) Then
  Begin
    SetChildBool(Tm, nExpires, False); Ch := True;
  End;
  A := NChild(EdW, nAutoType);
  If DChk(L, 50) <> ChildBool(A, nEnabled, True) Then
  Begin
    SetChildBool(A, nEnabled, DChk(L, 50)); Ch := True;
  End;
  If DText(L, 51) <> ChildText(A, nDefaultAutoTypeSequence) Then
  Begin
    SetChildCp(A, nDefaultAutoTypeSequence, DText(L, 51)); Ch := True;
  End;
  If DText(L, 52) <> ChildText(EdW, nOverrideURL) Then
  Begin
    SetChildCp(EdW, nOverrideURL, DText(L, 52)); Ch := True;
  End;
  If EdIcon <> NodeIcon(EdW) Then
  Begin
    SetChildRaw(EdW, nIconID, IStr(EdIcon));
    V := NFind(EdW, nCustomIconUUID);
    If V <> Nil Then
    Begin
      NUnlink(V); NFree(V);
    End;
    Ch := True;
  End;
  EdStore := Ch;
End;

{ reporte la copie W dans l'entree E (ancienne version dans l'historique) }
Procedure EntryApply(E, W : PNode; PushOld : Boolean);
Var Hw, He, Snap, C, Nx, Hc : PNode;
    Max, N : LongInt;
Begin
  Hw := NFind(W, nHistory);
  If Hw <> Nil Then NUnlink(Hw);
  He := NFind(E, nHistory);
  If He <> Nil Then
  Begin
    NUnlink(He); NFree(He);
  End;
  If PushOld Then
  Begin
    Snap := NClone(E);
    If Hw = Nil Then Hw := NNew(nHistory);
    NAdd(Hw, Snap);
    Max := StrToIntDef(ChildRaw(DbMeta, nHistoryMaxItems), 10);
    If Max >= 0 Then
    Begin
      N := 0;
      Hc := Hw^.First;
      While Hc <> Nil Do
      Begin
        Inc(N); Hc := Hc^.Next;
      End;
      While N > Max Do
      Begin
        Hc := Hw^.First;
        NUnlink(Hc); NFree(Hc);
        Dec(N);
      End;
    End;
  End;
  C := E^.First;
  While C <> Nil Do
  Begin
    Nx := C^.Next;
    If C^.Nm <> nUUID Then
    Begin
      NUnlink(C); NFree(C);
    End;
    C := Nx;
  End;
  C := W^.First;
  While C <> Nil Do
  Begin
    Nx := C^.Next;
    If C^.Nm <> nUUID Then
    Begin
      NUnlink(C); NAdd(E, C);
    End;
    C := Nx;
  End;
  If Hw <> Nil Then NAdd(E, Hw);
  NFree(W);
  Touch(E);
End;

{ E : entree de la base, ou Nil pour une nouvelle entree dans G }
Function EntryDialog(E, G : PNode) : Boolean;
Var L, R : LongInt;
    T : String;
    WasDirty, IsNew : Boolean;
Begin
  EntryDialog := False;
  WasDirty := DbDirty;
  IsNew := E = Nil;
  If IsNew Then
  Begin
    E := EntryNew(Nil);
    EntrySet(E, 'UserName', ChildText(DbMeta, nDefaultUserName), DefaultProt('UserName'));
  End;
  EdW := NClone(E);
  EdFlag := IsNew; EdShow := False;
  If IsNew Then T := 'Nouvelle entr'#130'e' Else T := 'Modifier l''entr'#130'e - ' + Fit(EntryTitle(E), 240);
  L := DlgBegin(dtEntry, 600, 430, T);
  If L < 0 Then Exit;
  DTabs(L, 'Entr'#130'e', 'Avanc'#130, 'Propri'#130't'#130's', 'Historique');
  DAddPg[L] := 0;
  Dummy := DField(L, ckEdit, 10, 16, 42, 156, 296, 'Titre :', '');
  Dummy := DAdd(L, ckButton, 21, 474, 40, 88, 26, 'Ic'#147'ne...');
  Dummy := DField(L, ckEdit, 11, 16, 72, 156, 296, 'Nom d''utilisateur :', '');
  Dummy := DField(L, ckPass, 12, 16, 102, 156, 230, 'Mot de passe :', '');
  Dummy := DAdd(L, ckCheck, 13, 408, 104, 88, 20, 'Afficher');
  Dummy := DAdd(L, ckButton, 14, 498, 100, 90, 26, '~G'#130'n'#130'rer...');
  Dummy := DField(L, ckPass, 15, 16, 132, 156, 230, 'R'#130'p'#130'tition :', '');
  Dummy := DAdd(L, ckLabel, 0, 16, 160, 156, 18, 'Qualit'#130' :');
  Dummy := DField(L, ckEdit, 16, 16, 184, 156, 414, 'URL :', '');
  Dummy := DField(L, ckEdit, 17, 16, 214, 156, 414, 'Etiquettes :', '');
  Dummy := DAdd(L, ckCheck, 18, 16, 246, 150, 20, 'Expire le');
  Dummy := DAdd(L, ckEdit, 19, 172, 244, 150, 22, '');
  Dummy := DAdd(L, ckLabel, 0, 330, 246, 200, 18, '(AAAA-MM-JJ HH:MM)');
  Dummy := DAdd(L, ckLabel, 0, 16, 276, 156, 18, 'Notes :');
  Dummy := DAdd(L, ckMle, 20, 172, 274, 414, 104, '');
  DAddPg[L] := 1;
  Dummy := DAdd(L, ckBox, 0, 12, 36, 576, 170, 'Champs personnalis'#130's');
  Dummy := DAdd(L, ckList, 40, 22, 56, 444, 140, '');
  Dummy := DAdd(L, ckButton, 41, 474, 56, 108, 26, '~Ajouter...');
  Dummy := DAdd(L, ckButton, 42, 474, 88, 108, 26, '~Modifier...');
  Dummy := DAdd(L, ckButton, 43, 474, 120, 108, 26, '~Supprimer');
  Dummy := DAdd(L, ckBox, 0, 12, 210, 576, 172, 'Pi'#138'ces jointes');
  Dummy := DAdd(L, ckList, 44, 22, 230, 444, 140, '');
  Dummy := DAdd(L, ckButton, 45, 474, 230, 108, 26, '~Joindre...');
  Dummy := DAdd(L, ckButton, 46, 474, 262, 108, 26, '~Enregistrer...');
  Dummy := DAdd(L, ckButton, 47, 474, 294, 108, 26, 'Su~pprimer');
  DAddPg[L] := 2;
  Dummy := DAdd(L, ckCheck, 50, 16, 216, 400, 20, 'Saisie automatique activ'#130'e');
  Dummy := DField(L, ckEdit, 51, 16, 244, 200, 370, 'S'#130'quence de saisie :', '');
  Dummy := DField(L, ckEdit, 52, 16, 274, 200, 370, 'URL de remplacement :', '');
  DAddPg[L] := 3;
  Dummy := DAdd(L, ckList, 60, 16, 44, 456, 330, '');
  Dummy := DAdd(L, ckButton, 61, 484, 44, 100, 26, '~Afficher');
  Dummy := DAdd(L, ckButton, 62, 484, 76, 100, 26, '~Restaurer');
  Dummy := DAdd(L, ckButton, 63, 484, 108, 100, 26, '~Supprimer');
  DAddPg[L] := -1;
  DButtons(L, 'OK', 'Annuler');
  EdLoad(L);
  DFirstTab[L] := 10;
  R := DlgRun(L);
  If (R = 1) And (EdStore(L) Or IsNew) Then
  Begin
    If IsNew Then
    Begin
      EntryApply(E, EdW, False);
      EntryInsert(G, E);
    End
    Else EntryApply(E, EdW, True);
    DbDirty := True;
    EntryDialog := True;
  End
  Else
  Begin
    NFree(EdW);
    If IsNew Then
    Begin
      NFree(E);
      DbDirty := WasDirty;
    End;
  End;
  EdW := Nil;
  DSet(L, 12, ''); DSet(L, 15, '');
  DlgEnd(L);
End;

Function HistShow(V : PNode) : String;
Var S : String;
Begin
  S := 'Version du ' + DateShow(ChildRaw(NFind(V, nTimes), nLastModificationTime)) + #10#10 +
       'Titre : ' + Fit(EntryTitle(V), 200) + #10 + 'Nom d''utilisateur : ' + Fit(EntryStr(V, 'UserName'), 200) + #10;
  If Length(S) < 200 Then S := S + 'URL : ' + Fit(EntryStr(V, 'URL'), 220 - Length(S));
  HistShow := S;
End;

Function EntryCmd(L, Id : LongInt) : Boolean;
Var I, N, Ix : LongInt;
    S, Nm, Va : String;
    Pr : Boolean;
    V, B, C, Nx : PNode;
    Buf : TBuf;
Begin
  EntryCmd := True;
  Case Id Of
    1 : Begin
          If DText(L, 12) <> DText(L, 15) Then
          Begin
            DlgPage(L, 0);
            MsgErr('Le mot de passe et sa r'#130'p'#130'tition sont diff'#130'rents.');
            DFocus(L, 15);
            Exit;
          End;
          If DChk(L, 18) And Not ParseUserDate(DText(L, 19), I, N) Then
          Begin
            DlgPage(L, 0);
            MsgErr('Date d''expiration invalide (AAAA-MM-JJ HH:MM).');
            DFocus(L, 19);
            Exit;
          End;
          EntryCmd := False;
        End;
    13 : Begin
           EdShow := DChk(L, 13);
           DShowPw(L, 12, EdShow); DShowPw(L, 15, EdShow);
         End;
    14 : If GenDialog(True, S) Then
         Begin
           DSet(L, 12, S); DSet(L, 15, S);
           DRepaint(L);
         End;
    21 : If IconDialog(EdIcon) Then DRepaint(L);
    41, 42 :
      Begin
        Nm := ''; Va := ''; Pr := False;
        If Id = 42 Then
        Begin
          I := DListSel(L, 40);
          If (I < 0) Or (I >= EdCfN) Then Exit;
          V := EntryField(EdW, EdCf[I]);
          Nm := NText(NFind(V^.Parent, nKey)); Va := NText(V); Pr := V^.Prot;
          If V^.TxtN > 250 Then
          Begin
            MsgErr('Valeur trop longue pour cette bo'#140'te : elle est conserv'#130'e telle quelle.');
            Exit;
          End;
        End;
        S := Nm;
        If FieldDialog(Nm, Va, Pr) Then
        Begin
          If (Id = 42) And (Nm <> S) Then EntryDelField(EdW, EdCf[DListSel(L, 40)]);
          EntrySet(EdW, Nm, Va, Pr);
          EdFlag := True;
          EdFillLists(L);
        End;
        Va := '';
      End;
    43 : Begin
           I := DListSel(L, 40);
           If (I >= 0) And (I < EdCfN) Then
             If Ask('Supprimer le champ "' + EdCf[I] + '" ?') Then
             Begin
               EntryDelField(EdW, EdCf[I]);
               EdFlag := True;
               EdFillLists(L);
             End;
         End;
    45 : Begin
           S := 'C:\';
           If FileBox('Joindre un fichier', False, 3, S) Then
           Begin
             BufInit(Buf);
             If Not ReadFileBuf(S, Buf) Then MsgErr('Lecture impossible : ' + S)
             Else If BinN >= MaxBin Then MsgErr('Trop de pi'#138'ces jointes dans la base.')
             Else
             Begin
               I := Length(S);
               While (I > 0) And (S[I] <> '\') Do Dec(I);
               EntryAddBin(EdW, Copy(S, I + 1, 255), Buf.P, Buf.N);
               EdFlag := True;
               EdFillLists(L);
             End;
             BufFree(Buf);
           End;
         End;
    46 : Begin
           I := DListSel(L, 44);
           B := EntryBinNode(EdW, I);
           If B = Nil Then Exit;
           S := 'D:\' + ChildText(B, nKey);
           If FileBox('Enregistrer la pi'#138'ce jointe', True, 3, S) Then
           Begin
             Ix := BinRef(B);
             If (Ix < 0) Or (Ix >= BinN) Then MsgErr('Pi'#138'ce jointe introuvable.')
             Else If FileExists(S) And Not Ask('Remplacer ' + S + ' ?') Then
             Else If WriteFileBuf(S, BinD[Ix].P, BinD[Ix].N) Then Msg('Enregistr'#130' : ' + S)
             Else MsgErr('Ecriture impossible : ' + S);
           End;
         End;
    47 : Begin
           B := EntryBinNode(EdW, DListSel(L, 44));
           If B <> Nil Then
             If Ask('Retirer la pi'#138'ce jointe "' + ChildText(B, nKey) + '" ?') Then
             Begin
               NUnlink(B); NFree(B);
               EdFlag := True;
               EdFillLists(L);
             End;
         End;
    61, 62, 63 :
      Begin
        I := DListSel(L, 60);
        N := HistoryCount(EdW);
        If (I < 0) Or (I >= N) Then Exit;
        V := HistoryItem(EdW, N - 1 - I);
        If Id = 61 Then Msg(HistShow(V))
        Else If Id = 62 Then
        Begin
          If Ask('Remplacer les champs de l''entr'#130'e par cette version ?') Then
          Begin
            { contenu de la version, sans UUID ni historique }
            C := EdW^.First;
            While C <> Nil Do
            Begin
              Nx := C^.Next;
              If (C^.Nm <> nUUID) And (C^.Nm <> nHistory) Then
              Begin
                NUnlink(C); NFree(C);
              End;
              C := Nx;
            End;
            B := NFind(EdW, nHistory);
            C := V^.First;
            While C <> Nil Do
            Begin
              If (C^.Nm <> nUUID) And (C^.Nm <> nHistory) Then NInsBefore(EdW, NClone(C), B);
              C := C^.Next;
            End;
            EdFlag := True;
            EdLoad(L);
            DlgPage(L, 0);
          End;
        End
        Else If Ask('Supprimer cette version de l''historique ?') Then
        Begin
          NUnlink(V); NFree(V);
          EdFlag := True;
          EdFillLists(L);
        End;
      End;
  Else
    EntryCmd := False;
  End;
End;

Procedure EntryCtl(L, Id, Code : LongInt);
Begin
  If (Id = 12) And (Code = EN_CHANGE) Then DRepaint(L)
  Else If (Id = 40) And (Code = LN_ENTER) Then Dummy := EntryCmd(L, 42)
  Else If (Id = 60) And (Code = LN_ENTER) Then Dummy := EntryCmd(L, 61);
End;

Procedure EntryPaint(L, Hps : LongInt);
Var Tm : PNode;
    Y : LongInt;
Begin
  If EdW = Nil Then Exit;
  If DPg[L] = 0 Then
  Begin
    DrawIconPs(Hps, 570, DH[L] - 63, EdIcon, cGris);
    QualityBar(L, Hps, 172, 164, 160, DText(L, 12));
  End
  Else If DPg[L] = 2 Then
  Begin
    Tm := NFind(EdW, nTimes);
    Y := 44;
    PsText(L, Hps, 16, Y, 200, 'UUID :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y, 370, ChildRaw(EdW, nUUID), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 22, 200, 'Cr'#130'ation :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 22, 370, DateShow(ChildRaw(Tm, nCreationTime)), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 44, 200, 'Derni'#138're modification :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 44, 370, DateShow(ChildRaw(Tm, nLastModificationTime)), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 66, 200, 'Dernier acc'#138's :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 66, 370, DateShow(ChildRaw(Tm, nLastAccessTime)), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 88, 200, 'Emplacement modifi'#130' :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 88, 370, DateShow(ChildRaw(Tm, nLocationChanged)), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 110, 200, 'Utilisations :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 110, 370, ChildRaw(Tm, nUsageCount), pcGray, pcSilver);
    PsText(L, Hps, 16, Y + 132, 200, 'Versions :', pcBlack, pcSilver);
    PsText(L, Hps, 216, Y + 132, 370, IStr(HistoryCount(EdW)), pcGray, pcSilver);
  End;
End;

{ ---------------------------------------------------------------------- }
{ Deplacer vers un groupe                                                 }
{ ---------------------------------------------------------------------- }

Var
  MvN : LongInt;
  MvNode : Array[0..MaxGrp - 1] Of PNode;

Procedure MvWalk(L : LongInt; G : PNode; D : LongInt);
Var C : PNode;
    S : String;
    K : LongInt;
Begin
  If (G = Nil) Or (MvN >= MaxGrp) Then Exit;
  S := '';
  For K := 1 To D Do S := S + '   ';
  MvNode[MvN] := G; Inc(MvN);
  DListAdd(L, 10, S + ChildText(G, nName));
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nGroup Then MvWalk(L, C, D + 1);
    C := C^.Next;
  End;
End;

Function MoveDialog(Var G : PNode) : Boolean;
Var L, I : LongInt;
Begin
  MoveDialog := False;
  L := DlgBegin(dtMove, 400, 330, 'D'#130'placer vers le groupe');
  If L < 0 Then Exit;
  Dummy := DAdd(L, ckList, 10, 10, 10, 380, 270, '');
  DButtons(L, 'D'#130'placer', 'Annuler');
  MvN := 0;
  MvWalk(L, RootGroup, 0);
  For I := 0 To MvN - 1 Do
    If MvNode[I] = G Then DListSet(L, 10, I);
  If DlgRun(L) = 1 Then
  Begin
    I := DListSel(L, 10);
    If (I >= 0) And (I < MvN) Then
    Begin
      G := MvNode[I];
      MoveDialog := True;
    End;
  End;
  DlgEnd(L);
End;

{ ---------------------------------------------------------------------- }
{ Parametres de la base                                                   }
{ ---------------------------------------------------------------------- }

{ valeur V, ou D si V n'est pas encore fixee (derivation non employee) }
Function DefI(V, D : LongInt) : LongInt;
Begin
  If V > 0 Then DefI := V Else DefI := D;
End;

Function DbSetDialog : Boolean;
Var L, R, F, C, K, Old, V : LongInt;
    M : PNode;
    Changed, Ch : Boolean;
Begin
  DbSetDialog := False;
  M := DbMeta;
  L := DlgBegin(dtDbSet, 600, 366, 'Param'#138'tres de la base');
  If L < 0 Then Exit;
  DTabs(L, 'G'#130'n'#130'ral', 'S'#130'curit'#130, '', '');
  DAddPg[L] := 0;
  Dummy := DField(L, ckEdit, 10, 16, 42, 248, 320, 'Nom de la base :', ChildText(M, nDatabaseName));
  Dummy := DField(L, ckEdit, 11, 16, 72, 248, 320, 'Description :', ChildText(M, nDatabaseDescription));
  Dummy := DField(L, ckEdit, 12, 16, 102, 248, 320, 'Nom d''utilisateur par d'#130'faut :', ChildText(M, nDefaultUserName));
  Dummy := DAdd(L, ckCheck, 13, 16, 136, 560, 20, 'Corbeille (les entr'#130'es supprim'#130'es y vont d''abord)');
  Dummy := DField(L, ckEdit, 14, 16, 166, 384, 80, 'Versions gard'#130'es dans l''historique :',
                  ChildRaw(M, nHistoryMaxItems));
  V := StrToIntDef(ChildRaw(M, nHistoryMaxSize), -1);
  If V > 0 Then V := V Div 1048576;
  Dummy := DField(L, ckEdit, 15, 16, 196, 384, 80, 'Taille de l''historique (Mo, -1 : sans limite) :', IStr(V));
  DSetChk(L, 13, ChildBool(M, nRecycleBinEnabled, True));
  DAddPg[L] := 1;
  Dummy := DAdd(L, ckLabel, 0, 16, 44, 200, 18, 'Format :');
  Dummy := DAdd(L, ckCombo, 20, 216, 42, 200, 22, '');
  DListAdd(L, 20, 'KDBX 4.0'); DListAdd(L, 20, 'KDBX 3.1');
  Dummy := DAdd(L, ckLabel, 0, 16, 74, 200, 18, 'Chiffrement :');
  Dummy := DAdd(L, ckCombo, 21, 216, 72, 200, 22, '');
  DListAdd(L, 21, 'AES-256'); DListAdd(L, 21, 'ChaCha20'); DListAdd(L, 21, 'Twofish-256');
  Dummy := DAdd(L, ckLabel, 0, 16, 104, 200, 18, 'D'#130'rivation de la cl'#130' :');
  Dummy := DAdd(L, ckCombo, 22, 216, 102, 200, 22, '');
  DListAdd(L, 22, 'AES-KDF'); DListAdd(L, 22, 'Argon2d'); DListAdd(L, 22, 'Argon2id');
  Dummy := DField(L, ckEdit, 23, 16, 134, 200, 120, 'Tours (AES-KDF) :', IStr(DefI(DbRounds, 60000)));
  Dummy := DField(L, ckEdit, 24, 16, 164, 200, 120, 'It'#130'rations (Argon2) :', IStr(DefI(DbArgT, 2)));
  Dummy := DField(L, ckEdit, 25, 16, 194, 200, 120, 'M'#130'moire (Mo) :', IStr(DefI(DbArgM Div 1024, 16)));
  Dummy := DField(L, ckEdit, 26, 16, 224, 200, 120, 'Parall'#130'lisme :', IStr(DefI(DbArgP, 2)));
  Dummy := DAdd(L, ckCheck, 27, 16, 256, 400, 20, 'Compression (gzip)');
  If DbFmt = 3 Then DListSet(L, 20, 1) Else DListSet(L, 20, 0);
  DListSet(L, 21, DbCipher - 1);
  DListSet(L, 22, DbKdf - 1);
  DSetChk(L, 27, DbGzip);
  DAddPg[L] := -1;
  DButtons(L, 'OK', 'Annuler');
  R := DlgRun(L);
  If R = 1 Then
  Begin
    Changed := False;
    If DText(L, 10) <> ChildText(M, nDatabaseName) Then
    Begin
      SetChildCp(M, nDatabaseName, DText(L, 10)); SetChildRaw(M, nDatabaseNameChanged, NowStr); Changed := True;
    End;
    If DText(L, 11) <> ChildText(M, nDatabaseDescription) Then
    Begin
      SetChildCp(M, nDatabaseDescription, DText(L, 11)); SetChildRaw(M, nDatabaseDescriptionChanged, NowStr);
      Changed := True;
    End;
    If DText(L, 12) <> ChildText(M, nDefaultUserName) Then
    Begin
      SetChildCp(M, nDefaultUserName, DText(L, 12)); SetChildRaw(M, nDefaultUserNameChanged, NowStr); Changed := True;
    End;
    If DChk(L, 13) <> ChildBool(M, nRecycleBinEnabled, True) Then
    Begin
      SetChildBool(M, nRecycleBinEnabled, DChk(L, 13)); Changed := True;
    End;
    V := StrToIntDef(DText(L, 14), 10);
    If IStr(V) <> ChildRaw(M, nHistoryMaxItems) Then
    Begin
      SetChildRaw(M, nHistoryMaxItems, IStr(V)); Changed := True;
    End;
    V := StrToIntDef(DText(L, 15), -1);
    If V > 0 Then V := V * 1048576;
    If IStr(V) <> ChildRaw(M, nHistoryMaxSize) Then
    Begin
      SetChildRaw(M, nHistoryMaxSize, IStr(V)); Changed := True;
    End;
    { securite : un changement de derivation demande un nouveau calcul }
    F := DListSel(L, 20); C := DListSel(L, 21) + 1; K := DListSel(L, 22) + 1;
    If F = 1 Then F := 3 Else F := 4;
    If DbFmt = 1 Then Old := 4 Else Old := DbFmt;
    If (F <> Old) Or (C <> DbCipher) Or (DChk(L, 27) <> DbGzip) Then Changed := True;
    If F <> Old Then DbFmt := F;
    DbCipher := C; DbGzip := DChk(L, 27);
    { seuls comptent les parametres de la derivation choisie }
    If K = kdAes Then
      Ch := StrToIntDef(DText(L, 23), DbRounds) <> DbRounds
    Else
      Ch := (StrToIntDef(DText(L, 24), DbArgT) <> DbArgT) Or (StrToIntDef(DText(L, 25), 0) * 1024 <> DbArgM) Or
            (StrToIntDef(DText(L, 26), DbArgP) <> DbArgP);
    If Ch Or (K <> DbKdf) Then
    Begin
      DbKdf := K;
      DbRounds := MaxI(1, StrToIntDef(DText(L, 23), 60000));
      DbArgT := MaxI(1, StrToIntDef(DText(L, 24), 2));
      DbArgM := MaxI(1, StrToIntDef(DText(L, 25), 16)) * 1024;
      DbArgP := MinI(16, MaxI(1, StrToIntDef(DText(L, 26), 2)));
      If DbKdf <> kdAes Then DbArgV := $13;
      DbSaltN := 32; RandBytes(@DbSalt, 32);
      DbTransOk := False;
      Changed := True;
    End;
    If Changed Then
    Begin
      SetChildRaw(M, nSettingsChanged, NowStr);
      DbDirty := True;
      DbSetDialog := True;
    End;
  End;
  DlgEnd(L);
End;

Function DbSetCmd(L, Id : LongInt) : Boolean;
Begin
  DbSetCmd := False;
  If Id = 1 Then
  Begin
    If (DListSel(L, 20) = 1) And ((DListSel(L, 22) <> 0) Or (DListSel(L, 21) = 1)) Then
    Begin
      DlgPage(L, 1);
      MsgErr('KDBX 3.1 ne conna'#140't ni Argon2 ni ChaCha20 : choisissez AES-KDF et AES-256 ou Twofish, ' +
             'ou le format KDBX 4.0.');
      DbSetCmd := True;
    End
    Else If (DListSel(L, 22) > 0) And (StrToIntDef(DText(L, 25), 0) * 1024 > ArgMaxK) Then
    Begin
      DlgPage(L, 1);
      MsgErr('M'#130'moire d''Argon2 trop grande (1024 Mo au plus).');
      DbSetCmd := True;
    End;
  End;
End;

Procedure DbSetPaint(L, Hps : LongInt);
Begin
  If DPg[L] = 1 Then
  Begin
    PsText(L, Hps, 16, 290, 570, 'KDBX 4.0 : Argon2 et ChaCha20 ; KDBX 3.1 : AES-KDF seulement.', pcGray, pcSilver);
    PsText(L, Hps, 16, 308, 570, 'Plus de m'#130'moire et d''it'#130'rations : base plus lente '#133' ouvrir, mieux prot'#130'g'#130'e.',
           pcGray, pcSilver);
  End;
End;

{ ---------------------------------------------------------------------- }
{ Options et A propos                                                     }
{ ---------------------------------------------------------------------- }

Var
  OptLockMin, OptClipSec : LongInt;
  OptShowPw, OptLastBase : Boolean;
  OptLast : String;

Function OptionsDialog : Boolean;
Var L : LongInt;
Begin
  OptionsDialog := False;
  L := DlgBegin(dtOptions, 500, 214, 'Options de ' + AppName);
  If L < 0 Then Exit;
  Dummy := DField(L, ckEdit, 10, 16, 16, 380, 60, 'Verrouiller apr'#138's (minutes, 0 : jamais) :',
                  IStr(OptLockMin));
  Dummy := DField(L, ckEdit, 11, 16, 46, 380, 60, 'Effacer le presse-papiers apr'#138's (secondes) :', IStr(OptClipSec));
  Dummy := DAdd(L, ckCheck, 12, 16, 80, 460, 20, 'Montrer les mots de passe dans la liste');
  Dummy := DAdd(L, ckCheck, 13, 16, 106, 460, 20, 'Rouvrir la derni'#138're base au d'#130'marrage');
  DSetChk(L, 12, OptShowPw); DSetChk(L, 13, OptLastBase);
  DButtons(L, 'OK', 'Annuler');
  If DlgRun(L) = 1 Then
  Begin
    OptLockMin := MaxI(0, StrToIntDef(DText(L, 10), OptLockMin));
    OptClipSec := MaxI(0, StrToIntDef(DText(L, 11), OptClipSec));
    OptShowPw := DChk(L, 12); OptLastBase := DChk(L, 13);
    OptionsDialog := True;
  End;
  DlgEnd(L);
End;

Procedure AboutDialog;
Var L : LongInt;
Begin
  L := DlgBegin(dtAbout, 470, 256, 'A propos de ' + AppName);
  If L < 0 Then Exit;
  DButtons(L, 'OK', '');
  Dummy := DlgRun(L);
  DlgEnd(L);
End;

Procedure AboutPaint(L, Hps : LongInt);
Begin
  PsFill(L, Hps, 12, 12, 60, 60, pcWhite);
  PsFrame(L, Hps, 11, 11, 61, 61, pcGray, pcWhite);
  DrawIconPs(Hps, 20, DH[L] - 44, icLock, cBlanc);
  DrawIconPs(Hps, 36, DH[L] - 52, 0, cBlanc);
  PsText(L, Hps, 76, 12, 380, AppName + ' ' + AppVer, pcNavy, pcSilver);
  PsText(L, Hps, 76, 32, 380, 'Gestionnaire de mots de passe', pcBlack, pcSilver);
  PsText(L, Hps, 76, 52, 380, 'pour OS2-Zero', pcBlack, pcSilver);
  PsText(L, Hps, 16, 80, 440, 'Bases au format KeePass : KDBX 4.x et 3.1 (lecture,', pcBlack, pcSilver);
  PsText(L, Hps, 16, 98, 440, 'enregistrement), KeePass 1.x (.kdb, lecture).', pcBlack, pcSilver);
  PsText(L, Hps, 16, 118, 440, 'AES-256, ChaCha20, Twofish ; AES-KDF, Argon2d, Argon2id.', pcBlack, pcSilver);
  PsText(L, Hps, 16, 140, 440, 'Base d''exemple : C:\CLEORIUM\EXEMPLE.KDB', pcGray, pcSilver);
  PsText(L, Hps, 16, 158, 440, 'mot de passe : demo (donn'#130'es fictives)', pcGray, pcSilver);
  PsText(L, Hps, 16, 186, 440, 'Sylvain Maltais - www.gladir.com/os2-0', pcGray, pcSilver);
End;

{ ---------------------------------------------------------------------- }
{ Aiguillage des boites                                                   }
{ ---------------------------------------------------------------------- }

Function FileCmd(L, Id : LongInt) : Boolean;
Var I : LongInt;
Begin
  FileCmd := False;
  If Id <> 1 Then Exit;
  FileCmd := True;
  If Trim(DText(L, 30)) <> '' Then
  Begin
    If FbChoose(L, DText(L, 30)) Then
    Begin
      DRes[L] := 1; DDone[L] := True;
    End
    Else DSet(L, 30, '');
  End
  Else
  Begin
    I := DListSel(L, 31);
    If (I >= 0) And (I < FbN) Then
      If FbChoose(L, FbItem[I]) Then
      Begin
        DRes[L] := 1; DDone[L] := True;
      End;
  End;
End;

Procedure FileCtl(L, Id, Code : LongInt);
Var I : LongInt;
Begin
  If Id = 31 Then
  Begin
    I := DListSel(L, 31);
    If (I < 0) Or (I >= FbN) Then Exit;
    If Code = LN_ENTER Then
    Begin
      If FbChoose(L, FbItem[I]) Then
      Begin
        DRes[L] := 1; DDone[L] := True;
      End;
    End
    Else If (Code = LN_SELECT) And (FbItem[I][1] <> '[') Then DSet(L, 30, FbItem[I]);
  End
  Else If (Id = 32) And (Code = 3) Then
  Begin
    I := DListSel(L, 32);
    If (I >= 0) And (I <= 3) Then
    Begin
      FbMask := FbFilt[I];
      FbFill(L);
    End;
  End;
End;

Procedure FilePaint(L, Hps : LongInt);
Begin
  PsText(L, Hps, 10, 58, 440, 'Dossier : ' + Fit(FbDir, 340), pcBlack, pcSilver);
End;

Function DlgCmdX(L, Id : LongInt) : Boolean;
Begin
  DlgCmdX := False;
  Case DTyp[L] Of
    dtFile : DlgCmdX := FileCmd(L, Id);
    dtKey : DlgCmdX := KeyCmd(L, Id);
    dtKdf : If Id = 2 Then
            Begin
              KdfStop := 1;
              DlgCmdX := True;
            End;
    dtGen : DlgCmdX := GenCmd(L, Id);
    dtEntry : DlgCmdX := EntryCmd(L, Id);
    dtGroup : DlgCmdX := GroupCmd(L, Id);
    dtField : DlgCmdX := FieldCmd(L, Id);
    dtDbSet : DlgCmdX := DbSetCmd(L, Id);
  End;
End;

Procedure DlgCtlX(L, Id, Code : LongInt);
Var K : LongInt;
Begin
  { une case a cocher avertit sa boite par WM_CONTROL (BN_CLICKED) et non
    par WM_COMMAND : meme traitement qu'une commande (Afficher le mot de
    passe...) ; le generateur traite ses cases dans GenCtl }
  If (Code = BN_CLICKED) And (DTyp[L] <> dtGen) Then
  Begin
    K := DIdx(L, Id);
    If K >= 0 Then
      If CKd[K] = ckCheck Then Dummy := Ord(DlgCmdX(L, Id));
  End;
  Case DTyp[L] Of
    dtFile : FileCtl(L, Id, Code);
    dtKey : KeyCtl(L, Id, Code);
    dtGen : GenCtl(L, Id, Code);
    dtEntry : EntryCtl(L, Id, Code);
    dtMove : If (Id = 10) And (Code = LN_ENTER) Then
             Begin
               DRes[L] := 1; DDone[L] := True;
             End;
  End;
End;

Procedure DlgPaintX(L, Hps : LongInt);
Begin
  Case DTyp[L] Of
    dtFile : FilePaint(L, Hps);
    dtKey : KeyPaint(L, Hps);
    dtKdf : KdfPaint(L, Hps);
    dtGen : GenPaint(L, Hps);
    dtEntry : EntryPaint(L, Hps);
    dtGroup : GroupPaint(L, Hps);
    dtIcons : IconPaint(L, Hps);
    dtDbSet : DbSetPaint(L, Hps);
    dtAbout : AboutPaint(L, Hps);
  End;
End;

Procedure DlgClickX(L, X, Y : LongInt; Dbl : Boolean);
Begin
  If DTyp[L] = dtIcons Then IconClick(L, X, Y, Dbl);
End;

Procedure DlgTimerX(L : LongInt);
Begin
  If DTyp[L] = dtKdf Then KdfTimer(L);
End;
{ ==================================================================== }
{ Partie 13 - Fenetre principale : barre d'outils, arbre des groupes,  }
{             liste des entrees, details, ligne d'etat, menus, souris, }
{             clavier, presse-papiers, verrouillage                     }
{ ==================================================================== }

Const
  cmNew = 101; cmOpen = 102; cmClose = 103; cmSave = 104; cmSaveAs = 105; cmDbSet = 106; cmChgKey = 107;
  cmImpCsv = 108; cmExpCsv = 109; cmLock = 110; cmQuit = 111;
  cmGrpNew = 201; cmGrpEdit = 202; cmGrpDel = 203; cmEmptyBin = 204;
  cmEntNew = 301; cmEntEdit = 302; cmEntDup = 303; cmEntDel = 304; cmCopyUser = 305; cmCopyPw = 306;
  cmCopyUrl = 307; cmEntMove = 308;
  cmFind = 401; cmExpired = 402; cmAllEnt = 403; cmClearFind = 404;
  cmShowPw = 501; cmExpandAll = 502; cmCollapseAll = 503; cmSort = 510;
  cmGen = 601; cmOptions = 602;
  cmHelp = 701; cmAbout = 702;
  { disposition (image de 632 x 420, Y vers le bas) }
  TbH = 30; PaneY1 = 32; PaneY2 = 298;
  TreeX1 = 2; TreeX2 = 184; ListX1 = 188; ListX2 = 630;
  DetY1 = 302; DetY2 = 398; StY1 = 401; StY2 = 419;
  RowH = 16; TreeRows = 16; ListRows = 15; HdrY = 34; RowY0 = 52; SbW = 13;
  SrchX1 = 304; SrchX2 = 626;
  NTb = 10;
  TbCmd : Array[0..NTb - 1] Of LongInt = (cmNew, cmOpen, cmSave, cmEntNew, cmEntEdit, cmEntDel, cmCopyUser,
                                          cmCopyPw, cmLock, cmGen);
  TbIco : Array[0..NTb - 1] Of LongInt = (22, 49, 26, 74, 54, 43, 72, 73, 69, 71);
  TbX : Array[0..NTb - 1] Of LongInt = (4, 30, 56, 92, 118, 144, 180, 206, 242, 268);
  { colonnes de la liste : debut (relatif) et largeur }
  ColX : Array[0..4] Of LongInt = (2, 120, 216, 316, 384);
  ColW : Array[0..4] Of LongInt = (118, 96, 100, 68, 46);

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  CurGroup, SelEnt, DragE : PNode;
  TreeSel, TreeTop, ListSel, ListTop, ListMode, Pane, SortCol, DropRow : LongInt;
  SortDesc, SearchFocus, Locked, DragArm, DragOn : Boolean;
  SearchTxt, StatusMsg, ClipText, OptFile : String;
  IdleSec, ClipLeft, DragX, DragY : LongInt;
  ClipBuf : Array[0..299] Of Byte;
  SortKey : Array[0..MaxEnt - 1] Of String[24];
  SortTmp : Array[0..MaxEnt - 1] Of PNode;
  SortTmpK : Array[0..MaxEnt - 1] Of String[24];

{ ---------------------------------------------------------------------- }
{ Options (CLEORIUM.INI sur C:, ou D: quand C: est le CD)                 }
{ ---------------------------------------------------------------------- }

Procedure OptLoad;
Var B : TBuf;
    S, K, V : String;
    I, P : LongInt;
Begin
  OptLockMin := 5; OptClipSec := 12; OptShowPw := False; OptLastBase := True; OptLast := '';
  BufInit(B);
  OptFile := 'C:\CLEORIUM.INI';
  If Not ReadFileBuf(OptFile, B) Then
  Begin
    OptFile := 'D:\CLEORIUM.INI';
    If Not ReadFileBuf(OptFile, B) Then
    Begin
      OptFile := '';
      Exit;
    End;
  End;
  S := '';
  For I := 0 To B.N Do
  Begin
    If (I = B.N) Or (B.P^[I] = 10) Then
    Begin
      P := Pos('=', S);
      If P > 0 Then
      Begin
        K := UpStr(Trim(Copy(S, 1, P - 1))); V := Trim(Copy(S, P + 1, 255));
        If K = 'VERROU' Then OptLockMin := StrToIntDef(V, 5)
        Else If K = 'PRESSEPAPIERS' Then OptClipSec := StrToIntDef(V, 12)
        Else If K = 'MOTSDEPASSE' Then OptShowPw := V = '1'
        Else If K = 'ROUVRIR' Then OptLastBase := V <> '0'
        Else If K = 'DERNIERE' Then OptLast := V;
      End;
      S := '';
    End
    Else If (B.P^[I] <> 13) And (Length(S) < 250) Then S := S + Chr(B.P^[I]);
  End;
  BufFree(B);
End;

Procedure OptSave;
Var B : TBuf;
Begin
  BufInit(B);
  BufAddS(B, '[Cleorium]'#13#10);
  BufAddS(B, 'Verrou=' + IStr(OptLockMin) + #13#10);
  BufAddS(B, 'PressePapiers=' + IStr(OptClipSec) + #13#10);
  BufAddS(B, 'MotsDePasse=' + IStr(Ord(OptShowPw)) + #13#10);
  BufAddS(B, 'Rouvrir=' + IStr(Ord(OptLastBase)) + #13#10);
  BufAddS(B, 'Derniere=' + OptLast + #13#10);
  If (OptFile = '') Or Not WriteFileBuf(OptFile, B.P, B.N) Then
  Begin
    OptFile := 'C:\CLEORIUM.INI';
    If Not WriteFileBuf(OptFile, B.P, B.N) Then
    Begin
      OptFile := 'D:\CLEORIUM.INI';
      If Not WriteFileBuf(OptFile, B.P, B.N) Then OptFile := '';
    End;
  End;
  BufFree(B);
End;

{ ---------------------------------------------------------------------- }
{ Listes : arbre, entrees, tri                                            }
{ ---------------------------------------------------------------------- }

Function ColText(E : PNode; C : LongInt) : String;
Begin
  Case C Of
    0 : ColText := EntryTitle(E);
    1 : ColText := EntryStr(E, 'UserName');
    2 : If OptShowPw Then ColText := EntryStr(E, 'Password')
        Else If EntryStr(E, 'Password') = '' Then ColText := ''
        Else ColText := '********';
    3 : ColText := EntryStr(E, 'URL');
  Else
    ColText := EntryStr(E, 'Notes');
  End;
End;

Function SortKeyOf(E : PNode) : String;
Var S : String;
    K : LongInt;
Begin
  If SortCol = 2 Then S := EntryStr(E, 'Password')
  Else If SortCol = 5 Then S := ChildRaw(NFind(E, nTimes), nLastModificationTime)
  Else S := ColText(E, SortCol);
  S := FoldStr(Copy(S, 1, 60));
  K := Pos(#10, S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  SortKeyOf := Copy(S, 1, 24);
End;

{ tri par fusion (stable) des entrees montrees }
Procedure SortList;
Var W, I, J, K, Lo, Mid, Hi : LongInt;
    Le : Boolean;
Begin
  If (SortCol < 0) Or (EntN < 2) Then Exit;
  For I := 0 To EntN - 1 Do SortKey[I] := SortKeyOf(EntNode[I]);
  W := 1;
  While W < EntN Do
  Begin
    Lo := 0;
    While Lo < EntN Do
    Begin
      Mid := MinI(Lo + W, EntN); Hi := MinI(Lo + 2 * W, EntN);
      I := Lo; J := Mid; K := Lo;
      While K < Hi Do
      Begin
        If I >= Mid Then Le := False
        Else If J >= Hi Then Le := True
        Else If SortDesc Then Le := SortKey[I] >= SortKey[J]
        Else Le := SortKey[I] <= SortKey[J];
        If Le Then
        Begin
          SortTmp[K] := EntNode[I]; SortTmpK[K] := SortKey[I]; Inc(I);
        End
        Else
        Begin
          SortTmp[K] := EntNode[J]; SortTmpK[K] := SortKey[J]; Inc(J);
        End;
        Inc(K);
      End;
      Lo := Hi;
    End;
    For I := 0 To EntN - 1 Do
    Begin
      EntNode[I] := SortTmp[I]; SortKey[I] := SortTmpK[I];
    End;
    W := W * 2;
  End;
End;

Procedure ClampLists;
Begin
  If TreeSel >= GrpN Then TreeSel := GrpN - 1;
  If TreeSel < 0 Then TreeSel := 0;
  If TreeTop > TreeSel Then TreeTop := TreeSel;
  If TreeSel >= TreeTop + TreeRows Then TreeTop := TreeSel - TreeRows + 1;
  If TreeTop > MaxI(0, GrpN - TreeRows) Then TreeTop := MaxI(0, GrpN - TreeRows);
  If TreeTop < 0 Then TreeTop := 0;
  If ListSel >= EntN Then ListSel := EntN - 1;
  If (ListSel < 0) And (EntN > 0) And (Pane = 1) Then ListSel := 0;
  If ListSel >= 0 Then
  Begin
    If ListTop > ListSel Then ListTop := ListSel;
    If ListSel >= ListTop + ListRows Then ListTop := ListSel - ListRows + 1;
  End;
  If ListTop > MaxI(0, EntN - ListRows) Then ListTop := MaxI(0, EntN - ListRows);
  If ListTop < 0 Then ListTop := 0;
  If (ListSel >= 0) And (ListSel < EntN) Then SelEnt := EntNode[ListSel] Else SelEnt := Nil;
End;

{ toutes les entrees (sauf la corbeille) }
Procedure SearchWalkAll(G : PNode);
Var C : PNode;
Begin
  If (G = Nil) Or (G = RecycleBin(False)) Then Exit;
  C := G^.First;
  While (C <> Nil) And (EntN < MaxEnt) Do
  Begin
    If C^.Nm = nEntry Then
    Begin
      EntNode[EntN] := C; Inc(EntN);
    End
    Else If C^.Nm = nGroup Then SearchWalkAll(C);
    C := C^.Next;
  End;
End;

{ reconstruit l'arbre et la liste en gardant les choix }
Procedure RefreshLists;
Var K, I : LongInt;
    Keep : PNode;
Begin
  Keep := SelEnt;
  GrpN := 0; EntN := 0;
  If DbOpen And Not Locked Then
  Begin
    GrpBuild;
    If (CurGroup = Nil) Or (GrpIndex(CurGroup) < 0) Then
    Begin
      { groupe disparu (ou replie dans un parent) : le plus proche visible }
      While (CurGroup <> Nil) And (GrpIndex(CurGroup) < 0) Do CurGroup := CurGroup^.Parent;
      If (CurGroup = Nil) Or (CurGroup^.Nm <> nGroup) Then CurGroup := RootGroup;
    End;
    TreeSel := GrpIndex(CurGroup);
    Case ListMode Of
      0 : EntListGroup(CurGroup);
      1 : EntSearch(SearchTxt);
      2 : Begin
            EntN := 0;
            ExpiredWalk(RootGroup);
          End;
      3 : Begin
            EntN := 0;
            SearchWalkAll(RootGroup);
          End;
    End;
    SortList;
    I := -1;
    For K := 0 To EntN - 1 Do
      If EntNode[K] = Keep Then I := K;
    ListSel := I;
  End
  Else
  Begin
    { base verrouillee : le groupe courant est garde pour le deverrouillage }
    If Not DbOpen Then CurGroup := Nil;
    ListSel := -1;
  End;
  ClampLists;
End;

{ ---------------------------------------------------------------------- }
{ Dessin                                                                  }
{ ---------------------------------------------------------------------- }

{ barre de defilement verticale : X, de Y1 a Y2 (exclus) ; Top, Rows, N }
Procedure DrawSb(X, Y1, Y2, Top, Rows, N : LongInt);
Var H, T, Ts, Th : LongInt;
Begin
  FFill(X, Y1, X + SbW, Y2, cGrisC);
  FVLine(X, Y1, Y2 - 1, cGrisF);
  { fleches }
  FFill(X + 1, Y1, X + SbW, Y1 + 12, cGris); F3D(X + 1, Y1, X + SbW - 1, Y1 + 11, True);
  FFill(X + 1, Y2 - 12, X + SbW, Y2, cGris); F3D(X + 1, Y2 - 12, X + SbW - 1, Y2 - 1, True);
  For T := 0 To 2 Do
  Begin
    FHLine(X + 6 - T, X + 6 + T, Y1 + 4 + T, cNoir);
    FHLine(X + 6 - T, X + 6 + T, Y2 - 5 - T, cNoir);
  End;
  H := Y2 - Y1 - 24;
  If (N <= Rows) Or (H < 8) Then Exit;
  Th := (H * Rows) Div N;
  If Th < 8 Then Th := 8;
  Ts := Y1 + 12 + ((H - Th) * Top) Div MaxI(1, N - Rows);
  FFill(X + 1, Ts, X + SbW, Ts + Th, cGris);
  F3D(X + 1, Ts, X + SbW - 1, Ts + Th - 1, True);
End;

Procedure DrawToolbar;
Var K, X : LongInt;
Begin
  FFill(0, 0, ScrW, TbH, cGris);
  FHLine(0, ScrW - 1, TbH - 1, cGrisF);
  For K := 0 To NTb - 1 Do
  Begin
    X := TbX[K];
    F3D(X, 3, X + 23, 26, True);
    FIcon(X + 4, 7, TbIco[K]);
  End;
  { separateurs }
  FVLine(86, 4, 25, cGrisF); FVLine(87, 4, 25, cBlanc);
  FVLine(174, 4, 25, cGrisF); FVLine(175, 4, 25, cBlanc);
  FVLine(236, 4, 25, cGrisF); FVLine(237, 4, 25, cBlanc);
  FVLine(298, 4, 25, cGrisF); FVLine(299, 4, 25, cBlanc);
  { zone de recherche }
  FIcon(SrchX1 - 20 + 2, 7, icFind);
  FFill(SrchX1, 5, SrchX2, 25, cBlanc);
  F3D(SrchX1 - 1, 4, SrchX2, 25, False);
  If SearchTxt = '' Then
  Begin
    If Not SearchFocus Then FText(SrchX1 + 4, 7, 'Rechercher (Ctrl+F)', cGrisF, SrchX2 - SrchX1 - 8);
  End
  Else FText(SrchX1 + 4, 7, Copy(SearchTxt, MaxI(1, Length(SearchTxt) - 36), 37), cNoir, SrchX2 - SrchX1 - 8);
  If SearchFocus Then
  Begin
    X := SrchX1 + 4 + MinI(Length(SearchTxt), 37) * 8;
    FVLine(X, 7, 22, cNoir); FVLine(X + 1, 7, 22, cNoir);
    F3D(SrchX1 - 2, 3, SrchX2 + 1, 26, False);
  End;
End;

Procedure DrawTree;
Var K, R, Y, X, D, Bg, Fg, Ic : LongInt;
    G : PNode;
    S : String;
Begin
  FFill(TreeX1, PaneY1, TreeX2, PaneY2, cBlanc);
  F3D(TreeX1 - 1, PaneY1 - 1, TreeX2, PaneY2, False);
  For R := 0 To TreeRows - 1 Do
  Begin
    K := TreeTop + R;
    If K >= GrpN Then Break;
    G := GrpNode[K];
    Y := PaneY1 + 2 + R * RowH;
    D := GrpDepth[K];
    X := TreeX1 + 2 + D * 12;
    Bg := cBlanc; Fg := cNoir;
    If (K = TreeSel) And (ListMode = 0) Then
    Begin
      If Pane = 0 Then
      Begin
        Bg := cMarine; Fg := cBlanc;
      End
      Else Bg := cGris;
    End;
    If K = DropRow Then
    Begin
      Bg := cSarcelle; Fg := cBlanc;
    End;
    { case +/- }
    If GrpHasSub[K] And (D > 0) Then
    Begin
      FFill(X, Y + 4, X + 9, Y + 13, cBlanc);
      F3D(X, Y + 4, X + 8, Y + 12, False);
      FHLine(X + 2, X + 6, Y + 8, cNoir);
      If Not ChildBool(G, nIsExpanded, True) Then FVLine(X + 4, Y + 6, Y + 10, cNoir);
    End;
    Ic := NodeIcon(G);
    If (Ic = 48) And ChildBool(G, nIsExpanded, True) And GrpHasSub[K] Then Ic := 49;
    S := ChildText(G, nName);
    FFill(X + 28, Y, MinI(TreeX2 - SbW - 1, X + 32 + Length(S) * 8), Y + RowH, Bg);
    FIcon(X + 11, Y, Ic);
    FText(X + 30, Y, S, Fg, TreeX2 - SbW - X - 32);
  End;
  DrawSb(TreeX2 - SbW, PaneY1, PaneY2, TreeTop, TreeRows, GrpN);
End;

Procedure DrawList;
Var K, R, Y, C, X, Bg, Fg, Ic : LongInt;
    E : PNode;
    S : String;
Begin
  FFill(ListX1, PaneY1, ListX2, PaneY2, cBlanc);
  F3D(ListX1 - 1, PaneY1 - 1, ListX2, PaneY2, False);
  { en-tetes }
  For C := 0 To 4 Do
  Begin
    X := ListX1 + ColX[C] - 2;
    FFill(X, HdrY - 2, X + ColW[C], HdrY + 16, cGris);
    F3D(X, HdrY - 2, X + ColW[C] - 1, HdrY + 15, True);
    Case C Of
      0 : S := 'Titre';
      1 : S := 'Utilisateur';
      2 : S := 'Mot de passe';
      3 : S := 'URL';
    Else
      S := 'Notes';
    End;
    { la fleche du tri ne prend de la place que dans sa colonne }
    If SortCol = C Then FText(X + 4, HdrY - 1, S, cNoir, ColW[C] - 14)
    Else FText(X + 4, HdrY - 1, S, cNoir, ColW[C] - 4);
    If SortCol = C Then
      For K := 0 To 3 Do
        If SortDesc Then FHLine(X + ColW[C] - 9 - K, X + ColW[C] - 9 + K, HdrY + 10 - K, cNoir)
        Else FHLine(X + ColW[C] - 9 - K, X + ColW[C] - 9 + K, HdrY + 4 + K, cNoir);
  End;
  For R := 0 To ListRows - 1 Do
  Begin
    K := ListTop + R;
    If K >= EntN Then Break;
    E := EntNode[K];
    Y := RowY0 + R * RowH;
    Bg := cBlanc; Fg := cNoir;
    If EntryExpired(E) Then Fg := cGrisF;
    If K = ListSel Then
    Begin
      If Pane = 1 Then
      Begin
        Bg := cMarine; Fg := cBlanc;
      End
      Else Bg := cGris;
    End;
    FFill(ListX1, Y, ListX2 - SbW, Y + RowH, Bg);
    Ic := NodeIcon(E);
    If EntryExpired(E) Then Ic := 45;
    FIcon(ListX1 + 2, Y, Ic);
    For C := 0 To 4 Do
    Begin
      S := ColText(E, C);
      If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
      If Pos(#13, S) > 0 Then S := Copy(S, 1, Pos(#13, S) - 1);
      If C = 0 Then FText(ListX1 + 20, Y, Fit(S, ColW[0] - 22), Fg, ColW[0] - 22)
      Else FText(ListX1 + ColX[C] + 2, Y, Fit(S, ColW[C] - 6), Fg, ColW[C] - 6);
    End;
  End;
  If EntN = 0 Then
  Begin
    If Locked Then S := ''
    Else If Not DbOpen Then S := 'Aucune base ouverte (Fichier, Ouvrir)'
    Else If ListMode = 1 Then S := 'Aucune entr'#130'e trouv'#130'e'
    Else If ListMode = 2 Then S := 'Aucune entr'#130'e expir'#130'e'
    Else S := 'Groupe vide (Entr'#130'e, Ajouter : Ins)';
    FText(ListX1 + 12, RowY0 + 8, S, cGrisF, ListX2 - ListX1 - 30);
  End;
  DrawSb(ListX2 - SbW, HdrY + 16, PaneY2, ListTop, ListRows, EntN);
End;

{ une ligne des details : etiquette et valeur }
Procedure DetLine(X, Y : LongInt; Lab, V : String; W : LongInt);
Begin
  FText(X, Y, Lab, cGrisF, W);
  FText(X + Length(Lab) * 8 + 8, Y, Fit(V, W - Length(Lab) * 8 - 8), cNoir, W - Length(Lab) * 8 - 8);
End;

Procedure DrawDetails;
Var E, G : PNode;
    S, N : String;
    K, Y : LongInt;
Begin
  FFill(TreeX1, DetY1, ListX2, DetY2, cGris);
  F3D(TreeX1 - 1, DetY1, ListX2, DetY2, False);
  E := SelEnt;
  If (E = Nil) Or Locked Then
  Begin
    If DbOpen And Not Locked And (CurGroup <> Nil) Then
    Begin
      FIcon(TreeX1 + 6, DetY1 + 6, NodeIcon(CurGroup));
      FText(TreeX1 + 28, DetY1 + 6, 'Groupe : ' + ChildText(CurGroup, nName), cNoir, 560);
      FText(TreeX1 + 28, DetY1 + 26, IStr(CountEntries(CurGroup)) + ' entr'#130'e(s) dans le groupe et ses sous-groupes',
            cGrisF, 560);
      S := ChildText(CurGroup, nNotes);
      If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
      FText(TreeX1 + 28, DetY1 + 46, Fit(S, 590), cNoir, 590);
    End;
    Exit;
  End;
  G := ParentGroup(E);
  FIcon(TreeX1 + 6, DetY1 + 5, NodeIcon(E));
  FText(TreeX1 + 28, DetY1 + 5, Fit(EntryTitle(E), 330), cMarine, 330);
  If G <> Nil Then DetLine(370, DetY1 + 5, 'Groupe :', ChildText(G, nName), 256);
  Y := DetY1 + 24;
  DetLine(TreeX1 + 8, Y, 'Utilisateur :', EntryStr(E, 'UserName'), 340);
  If OptShowPw Then S := EntryStr(E, 'Password')
  Else If EntryStr(E, 'Password') = '' Then S := ''
  Else S := '********';
  DetLine(370, Y, 'Mot de passe :', S, 256);
  Y := Y + 18;
  DetLine(TreeX1 + 8, Y, 'URL :', EntryStr(E, 'URL'), 340);
  If EntryExpires(E) Then
  Begin
    S := DateShow(ChildRaw(NFind(E, nTimes), nExpiryTime));
    If EntryExpired(E) Then S := S + ' (expir'#130'e)';
  End
  Else S := 'jamais';
  DetLine(370, Y, 'Expire :', S, 256);
  Y := Y + 18;
  DetLine(TreeX1 + 8, Y, 'Etiquettes :', ChildText(E, nTags), 340);
  K := EntryBinCount(E);
  N := 'Modifi'#130'e le ' + DateShow(ChildRaw(NFind(E, nTimes), nLastModificationTime));
  If K > 0 Then N := N + ', ' + IStr(K) + ' pi'#138'ce(s) jointe(s)';
  FText(370, Y, Fit(N, 256), cGrisF, 256);
  Y := Y + 18;
  S := EntryStr(E, 'Notes');
  K := Pos(#13, S);
  While K > 0 Do
  Begin
    Delete(S, K, 1);
    K := Pos(#13, S);
  End;
  K := Pos(#10, S);
  While K > 0 Do
  Begin
    S[K] := ' ';
    K := Pos(#10, S);
  End;
  DetLine(TreeX1 + 8, Y, 'Notes :', S, 612);
End;

Procedure DrawStatus;
Var S : String;
Begin
  FFill(0, DetY2 + 1, ScrW, ScrH, cGris);
  FFill(TreeX1, StY1, ListX2, StY2, cGris);
  F3D(TreeX1 - 1, StY1, ListX2, StY2, False);
  If StatusMsg <> '' Then S := StatusMsg
  Else If Not DbOpen Then S := 'Pr'#136't'
  Else If Locked Then S := 'Base verrouill'#130'e'
  Else
  Begin
    If ListMode = 1 Then S := IStr(EntN) + ' entr'#130'e(s) trouv'#130'e(s)'
    Else If ListMode = 2 Then S := IStr(EntN) + ' entr'#130'e(s) expir'#130'e(s)'
    Else If ListMode = 3 Then S := 'Toutes les entr'#130'es : ' + IStr(EntN)
    Else S := IStr(EntN) + ' entr'#130'e(s)';
    S := S + ' - ' + FmtName;
    If DbDirty Then S := S + ' - modifi'#130'e';
  End;
  If ClipLeft > 0 Then S := S + '   [presse-papiers : ' + IStr(ClipLeft) + ' s]';
  FText(TreeX1 + 6, StY1 + 1, Fit(S, 620), cNoir, 620);
End;

Procedure DrawLocked;
Begin
  FFill(TreeX1, PaneY1, ListX2, DetY2, cGris);
  F3D(TreeX1 - 1, PaneY1 - 1, ListX2, DetY2, False);
  FFill(140, 130, 492, 232, cBlanc);
  F3D(140, 130, 492, 232, True);
  FIcon(156, 144, icLock);
  FText(180, 144, 'Base verrouill'#130'e', cMarine, 300);
  FText(156, 172, Fit(DbFile, 320), cGrisF, 320);
  FText(156, 202, 'Entr'#130'e ou clic : d'#130'verrouiller', cNoir, 320);
End;

Procedure Render;
Begin
  DrawToolbar;
  If Locked Then DrawLocked
  Else
  Begin
    FFill(0, TbH, ScrW, DetY2 + 1, cGris);
    DrawTree;
    DrawList;
    DrawDetails;
  End;
  DrawStatus;
End;

Procedure UpdateTitle;
Var S : String;
Begin
  If DbOpen Then
  Begin
    S := DbFile;
    If DbDirty Then S := S + ' *';
    S := AppName + ' - ' + S;
  End
  Else S := AppName + ' - Gestionnaire de mots de passe';
  Dummy := WinSetWindowText(MainFr, Z(S));
End;

Procedure CheckMenus;
Var K : LongInt;
Begin
  If MenuH = 0 Then Exit;
  If OptShowPw Then K := MIA_CHECKED Else K := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmShowPw Or $10000, MIA_CHECKED Or (K Shl 16));
  For K := 0 To 5 Do
    If K = SortCol + 1 Then
      Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, (cmSort + K) Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, (cmSort + K) Or $10000, MIA_CHECKED);
End;

Procedure Redraw;
Begin
  Render;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure Refresh;
Begin
  RefreshLists;
  Redraw;
  UpdateTitle;
End;

Procedure Paint(H : LongInt);
Var Hps, Ph : LongInt;
    Rc : Array[0..3] Of LongInt;
    P : Array[0..7] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Ph := Rc[3];
  P[0] := 0; P[1] := Ph - ScrH; P[2] := ScrW; P[3] := Ph;
  P[4] := 0; P[5] := 0; P[6] := ScrW; P[7] := ScrH;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  Dummy := WinEndPaint(Hps);
End;

{ ---------------------------------------------------------------------- }
{ Presse-papiers (efface apres OptClipSec secondes)                       }
{ ---------------------------------------------------------------------- }

Procedure CopyClip(S : String; What : String);
Var K : LongInt;
Begin
  If S = '' Then
  Begin
    StatusMsg := What + ' : vide.';
    Redraw;
    Exit;
  End;
  For K := 1 To Length(S) Do ClipBuf[K - 1] := Ord(S[K]);
  ClipBuf[Length(S)] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  FillChar(ClipBuf, SizeOf(ClipBuf), 0);
  ClipText := S;
  ClipLeft := OptClipSec;
  If OptClipSec > 0 Then StatusMsg := What + ' copi'#130' dans le presse-papiers (effac'#130' dans ' + IStr(OptClipSec) + ' s).'
  Else StatusMsg := What + ' copi'#130' dans le presse-papiers.';
  If DLv = 0 Then Redraw;
End;

{ efface le presse-papiers s'il contient encore ce que Cleorium y a mis }
Procedure ClipClear;
Var P : PBytes;
    K : LongInt;
    Same : Boolean;
Begin
  ClipLeft := 0;
  If ClipText = '' Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    P := PBytes(WinQueryClipbrdData(Hab, 1));
    Same := P <> Nil;
    If Same Then
      For K := 1 To Length(ClipText) Do
        If P^[K - 1] <> Ord(ClipText[K]) Then Same := False;
    If Same And (P^[Length(ClipText)] = 0) Then Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinCloseClipbrd(Hab);
  End;
  For K := 1 To Length(ClipText) Do ClipText[K] := ' ';
  ClipText := '';
  StatusMsg := 'Presse-papiers effac'#130'.';
End;

{ ---------------------------------------------------------------------- }
{ Commandes                                                               }
{ ---------------------------------------------------------------------- }

Function SaveBase(SaveAs : Boolean) : Boolean; Forward;

{ ferme la base (demande d'enregistrer) ; False si l'utilisateur annule }
Function CloseBase : Boolean;
Var R : LongInt;
Begin
  CloseBase := True;
  If Not DbOpen Then Exit;
  If DbDirty And Not Locked Then
  Begin
    R := Ask3('La base a '#130't'#130' modifi'#130'e. Enregistrer les changements ?');
    If R = MBID_CANCEL Then
    Begin
      CloseBase := False;
      Exit;
    End;
    If (R = MBID_YES) And Not SaveBase(False) Then
    Begin
      CloseBase := False;
      Exit;
    End;
  End;
  If ClipLeft > 0 Then ClipClear;
  DbReset;
  KeyClear;
  Locked := False; CurGroup := Nil; SelEnt := Nil; ListMode := 0; SearchTxt := ''; SearchFocus := False;
  StatusMsg := '';
  Refresh;
End;

Procedure AfterOpen(Name : String);
Begin
  CurGroup := RootGroup; SelEnt := Nil; TreeSel := 0; TreeTop := 0; ListSel := -1; ListTop := 0;
  ListMode := 0; SearchTxt := ''; SearchFocus := False; Locked := False; Pane := 1;
  OptLast := Name;
  StatusMsg := '';
  Refresh;
  If DbFmt = 1 Then
    Msg('Base KeePass 1.x (.kdb) : '#133' l''enregistrement, elle sera '#130'crite au format KDBX 4 ' +
        '(Fichier, Enregistrer sous).');
End;

Procedure OpenBase(Name : String);
Var Ok : Boolean;
Begin
  If Not FileExists(Name) Then
  Begin
    MsgErr('Fichier introuvable : ' + Name);
    Exit;
  End;
  If Not CloseBase Then Exit;
  Repeat
    If Not KeyDialog(0, Name) Then Exit;
    StatusMsg := 'Ouverture de ' + Name + '...';
    Redraw;
    Ok := DbLoad(Name);
    If Not Ok Then
    Begin
      KeyClear;
      StatusMsg := '';
      Redraw;
      If Pos('invalide', DbErr) = 0 Then
      Begin
        MsgErr('Impossible d''ouvrir ' + Name + ' :' + #10 + DbErr);
        Exit;
      End;
      MsgErr(DbErr);
    End;
  Until Ok;
  AfterOpen(Name);
End;

Function SaveBase(SaveAs : Boolean) : Boolean;
Var Name : String;
    K : LongInt;
Begin
  SaveBase := False;
  If Not DbOpen Or Locked Then Exit;
  Name := DbFile;
  If (DbFmt = 1) Or (Name = '') Then SaveAs := True;
  If SaveAs Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '.') And (Name[K] <> '\') Do Dec(K);
    If (K > 0) And (Name[K] = '.') And (UpStr(Copy(Name, K, 4)) = '.KDB') And (Length(Name) = K + 3) Then
      Name := Copy(Name, 1, K) + 'KDBX';
    If Copy(UpStr(Name), 1, 2) = 'C:' Then Name := 'D:' + Copy(Name, 3, 255);
    If Not FileBox('Enregistrer la base sous', True, 0, Name) Then Exit;
    K := Length(Name);
    While (K > 0) And (Name[K] <> '.') And (Name[K] <> '\') Do Dec(K);
    If (K = 0) Or (Name[K] <> '.') Then Name := Name + '.kdbx';
    If (UpStr(Name) <> UpStr(DbFile)) And FileExists(Name) Then
      If Not Ask('Le fichier ' + Name + ' existe. Le remplacer ?') Then Exit;
  End;
  StatusMsg := 'Enregistrement...';
  Redraw;
  If DbSave(Name) Then
  Begin
    OptLast := Name;
    StatusMsg := 'Base enregistr'#130'e : ' + Name + ' (' + FmtName + ').';
    SaveBase := True;
    Refresh;
  End
  Else
  Begin
    StatusMsg := '';
    Redraw;
    If SaveAs Then MsgErr('Enregistrement impossible : ' + DbErr)
    Else If Ask('Enregistrement impossible : ' + DbErr + #10 + 'Enregistrer ailleurs (par exemple sur D:) ?') Then
      SaveBase := SaveBase(True);
  End;
End;

Procedure NewBase;
Var Name : String;
Begin
  If Not CloseBase Then Exit;
  Name := 'D:\NOUVELLE.KDBX';
  If Not FileBox('Nouvelle base', True, 0, Name) Then Exit;
  If Pos('.', Copy(Name, Length(Name) - 5, 6)) = 0 Then Name := Name + '.kdbx';
  If FileExists(Name) And Not Ask('Le fichier ' + Name + ' existe. Le remplacer ?') Then Exit;
  If Not KeyDialog(1, Name) Then Exit;
  DbNewDoc('Base ' + AppName);
  KeyComposite(DbComp);
  DbTransOk := False;
  If Not DbSave(Name) Then
  Begin
    MsgErr('Impossible de cr'#130'er ' + Name + ' : ' + DbErr);
    DbFile := Name;
    DbDirty := True;
  End;
  AfterOpen(Name);
  StatusMsg := 'Nouvelle base : ' + Name;
  Redraw;
End;

Procedure ChangeKey;
Begin
  If Not DbOpen Or Locked Then Exit;
  If Not KeyDialog(1, DbFile) Then Exit;
  KeyComposite(DbComp);
  DbSaltN := 32; RandBytes(@DbSalt, 32);
  DbTransOk := False;
  SetChildRaw(DbMeta, nMasterKeyChanged, NowStr);
  DbDirty := True;
  StatusMsg := 'Cl'#130' ma'#140'tre chang'#130'e : enregistrez la base.';
  Refresh;
End;

Procedure DoLock;
Begin
  If Not DbOpen Or Locked Then Exit;
  If ClipLeft > 0 Then ClipClear;
  Locked := True; SearchFocus := False;
  StatusMsg := '';
  Refresh;
End;

{ deverrouillage : la cle saisie doit redonner la cle composite }
Procedure DoUnlock;
Var C : TB32;
    Ok : Boolean;
Begin
  If Not Locked Then Exit;
  Repeat
    If Not KeyDialog(2, DbFile) Then Exit;
    KeyComposite(C);
    Ok := SameBytes(@C, @DbComp, 32);
    FillChar(C, 32, 0);
    If Not Ok Then MsgErr('Cl'#130' ma'#140'tre invalide.');
  Until Ok;
  Locked := False; IdleSec := 0;
  Refresh;
End;

Procedure DoSearch;
Begin
  If Trim(SearchTxt) = '' Then ListMode := 0 Else ListMode := 1;
  ListSel := -1; ListTop := 0;
  Refresh;
End;

Procedure EditEntry;
Begin
  If (SelEnt = Nil) Or Locked Then Exit;
  If EntryDialog(SelEnt, Nil) Then Refresh;
End;

Procedure NewEntry;
Var G, C : PNode;
Begin
  If Not DbOpen Or Locked Then Exit;
  G := CurGroup;
  If G = Nil Then G := RootGroup;
  If EntryDialog(Nil, G) Then
  Begin
    If ListMode <> 0 Then ListMode := 0;
    CurGroup := G;
    RefreshLists;
    { la nouvelle entree est la derniere du groupe }
    If EntN > 0 Then
    Begin
      C := G^.First;
      While C <> Nil Do
      Begin
        If C^.Nm = nEntry Then SelEnt := C;
        C := C^.Next;
      End;
    End;
    Pane := 1;
    Refresh;
  End;
End;

Procedure DupEntry;
Var C : PNode;
    H : PNode;
Begin
  If (SelEnt = Nil) Or Locked Then Exit;
  C := NClone(SelEnt);
  H := NFind(C, nHistory);
  If H <> Nil Then
  Begin
    NUnlink(H); NFree(H);
  End;
  SetChildRaw(C, nUUID, NewUuid);
  EntrySet(C, 'Title', Copy(EntryTitle(SelEnt), 1, 230) + ' - copie', DefaultProt('Title'));
  TimesNew(C);
  NInsBefore(SelEnt^.Parent, C, SelEnt^.Next);
  DbDirty := True;
  SelEnt := C;
  Refresh;
End;

Procedure DelEntry;
Var B : PNode;
Begin
  If (SelEnt = Nil) Or Locked Then Exit;
  B := RecycleBin(False);
  If (B <> Nil) And IsAncestor(B, SelEnt) Or Not ChildBool(DbMeta, nRecycleBinEnabled, True) Then
  Begin
    If Not Ask('Supprimer d'#130'finitivement l''entr'#130'e "' + Fit(EntryTitle(SelEnt), 120) + '" ?') Then Exit;
  End
  Else If Not Ask('Mettre l''entr'#130'e "' + Fit(EntryTitle(SelEnt), 120) + '" dans la corbeille ?') Then Exit;
  DeleteNode(SelEnt);
  SelEnt := Nil;
  Refresh;
End;

Procedure MoveEntry;
Var G : PNode;
Begin
  If (SelEnt = Nil) Or Locked Then Exit;
  G := ParentGroup(SelEnt);
  If MoveDialog(G) Then
  Begin
    MoveToGroup(SelEnt, G);
    Refresh;
  End;
End;

Procedure NewGroup;
Var G, P : PNode;
Begin
  If Not DbOpen Or Locked Then Exit;
  P := CurGroup;
  If P = Nil Then P := RootGroup;
  G := GroupNew(Nil, 'Nouveau groupe', 48);
  If GroupDialog(G, True) Then
  Begin
    NAdd(P, G);
    SetChildBool(P, nIsExpanded, True);
    CurGroup := G; ListMode := 0;
    DbDirty := True;
    Refresh;
  End
  Else NFree(G);
End;

Procedure EditGroup;
Begin
  If (CurGroup = Nil) Or Locked Then Exit;
  If GroupDialog(CurGroup, False) Then Refresh;
End;

Procedure DelGroup;
Var B : PNode;
Begin
  If (CurGroup = Nil) Or Locked Then Exit;
  If CurGroup = RootGroup Then
  Begin
    MsgErr('Le groupe racine ne peut pas '#136'tre supprim'#130'.');
    Exit;
  End;
  B := RecycleBin(False);
  If (CurGroup = B) Or ((B <> Nil) And IsAncestor(B, CurGroup)) Or Not ChildBool(DbMeta, nRecycleBinEnabled, True) Then
  Begin
    If Not Ask('Supprimer d'#130'finitivement le groupe "' + Fit(ChildText(CurGroup, nName), 100) +
               '" et tout son contenu ?') Then Exit;
  End
  Else If Not Ask('Mettre le groupe "' + Fit(ChildText(CurGroup, nName), 100) + '" et son contenu dans la corbeille ?') Then
    Exit;
  B := CurGroup^.Parent;
  DeleteNode(CurGroup);
  CurGroup := B;
  Refresh;
End;

Procedure ExpandAll(G : PNode; V : Boolean);
Var C : PNode;
Begin
  If G = Nil Then Exit;
  If (G <> RootGroup) And (NFind(G, nGroup) <> Nil) Then SetChildBool(G, nIsExpanded, V);
  C := G^.First;
  While C <> Nil Do
  Begin
    If C^.Nm = nGroup Then ExpandAll(C, V);
    C := C^.Next;
  End;
End;

Procedure ToggleGroup(K : LongInt);
Var G : PNode;
Begin
  If (K < 0) Or (K >= GrpN) Or Not GrpHasSub[K] Or (GrpDepth[K] = 0) Then Exit;
  G := GrpNode[K];
  SetChildBool(G, nIsExpanded, Not ChildBool(G, nIsExpanded, True));
  Refresh;
End;

Procedure SelectGroup(K : LongInt);
Begin
  If (K < 0) Or (K >= GrpN) Then Exit;
  CurGroup := GrpNode[K]; TreeSel := K;
  If ListMode <> 0 Then
  Begin
    ListMode := 0; SearchTxt := '';
  End;
  ListSel := -1; ListTop := 0; SelEnt := Nil;
  StatusMsg := '';
  Refresh;
End;

Procedure SelectEntry(K : LongInt);
Begin
  If (K < 0) Or (K >= EntN) Then Exit;
  ListSel := K;
  StatusMsg := '';
  ClampLists;
  Redraw;
End;

Procedure ExportCsv;
Var Name : String;
Begin
  If Not DbOpen Or Locked Then Exit;
  If Not Ask('Le fichier CSV contiendra les mots de passe EN CLAIR.' + #10 + 'Continuer ?') Then Exit;
  Name := 'D:\EXPORT.CSV';
  If Not FileBox('Exporter en CSV', True, 2, Name) Then Exit;
  If FileExists(Name) And Not Ask('Le fichier ' + Name + ' existe. Le remplacer ?') Then Exit;
  If CsvExport(Name) Then Msg('Base export'#130'e : ' + Name) Else MsgErr('Exportation impossible : ' + DbErr);
End;

Procedure ImportCsv;
Var Name : String;
    N : LongInt;
Begin
  If Not DbOpen Or Locked Then Exit;
  Name := 'C:\';
  If Not FileBox('Importer un fichier CSV', False, 2, Name) Then Exit;
  If CsvImport(Name, N) Then
  Begin
    Msg(IStr(N) + ' entr'#130'e(s) import'#130'e(s) de ' + Name + '.');
    Refresh;
  End
  Else MsgErr('Importation impossible : ' + DbErr);
End;

Procedure HelpBox;
Begin
  Msg('Clavier :' + #10 +
      'Ins : nouvelle entr'#130'e   Entr'#130'e : modifier   Suppr : supprimer' + #10 +
      'Ctrl+B : copier le nom d''utilisateur   Ctrl+C : copier le mot de passe' + #10 +
      'Ctrl+U : copier l''URL   Ctrl+F : rechercher   Ctrl+L : verrouiller' + #10 +
      'Tab : arbre, liste, recherche   F3 : quitter' + #10#10 +
      'Glisser une entr'#130'e sur un groupe de l''arbre la d'#130'place.' + #10 +
      'Base d''exemple : C:\CLEORIUM\EXEMPLE.KDB (mot de passe : demo).');
End;

Procedure QuitApp;
Begin
  If CloseBase Then Dummy := WinPostMsg(MainCl, WM_QUIT, 0, 0);
End;

Procedure Command(Id : LongInt);
Var S : String;
Begin
  IdleSec := 0;
  If Locked And Not ((Id = cmLock) Or (Id = cmQuit) Or (Id = cmClose) Or (Id = cmOpen) Or (Id = cmNew) Or
                     (Id = cmAbout) Or (Id = cmHelp) Or (Id = cmGen) Or (Id = cmOptions)) Then
  Begin
    DoUnlock;
    Exit;
  End;
  Case Id Of
    cmNew : NewBase;
    cmOpen : Begin
               If DbFile <> '' Then S := DbFile Else S := 'C:\CLEORIUM\';
               If FileBox('Ouvrir une base', False, 0, S) Then OpenBase(S);
             End;
    cmClose : Dummy := Ord(CloseBase);
    cmSave : Dummy := Ord(SaveBase(False));
    cmSaveAs : Dummy := Ord(SaveBase(True));
    cmDbSet : If DbOpen Then If DbSetDialog Then Refresh;
    cmChgKey : ChangeKey;
    cmImpCsv : ImportCsv;
    cmExpCsv : ExportCsv;
    cmLock : If Locked Then DoUnlock Else DoLock;
    cmQuit : QuitApp;
    cmGrpNew : NewGroup;
    cmGrpEdit : EditGroup;
    cmGrpDel : DelGroup;
    cmEmptyBin : If DbOpen And (RecycleBin(False) <> Nil) Then
                   If Ask('Vider la corbeille ? Son contenu sera supprim'#130' d'#130'finitivement.') Then
                   Begin
                     EmptyRecycleBin;
                     Refresh;
                   End;
    cmEntNew : NewEntry;
    cmEntEdit : EditEntry;
    cmEntDup : DupEntry;
    cmEntDel : DelEntry;
    cmEntMove : MoveEntry;
    cmCopyUser : If SelEnt <> Nil Then CopyClip(EntryStr(SelEnt, 'UserName'), 'Nom d''utilisateur');
    cmCopyPw : If SelEnt <> Nil Then CopyClip(EntryStr(SelEnt, 'Password'), 'Mot de passe');
    cmCopyUrl : If SelEnt <> Nil Then CopyClip(EntryStr(SelEnt, 'URL'), 'URL');
    cmFind : If DbOpen Then
             Begin
               SearchFocus := True; Pane := 2;
               Redraw;
             End;
    cmExpired : If DbOpen Then
                Begin
                  ListMode := 2; SearchTxt := ''; ListSel := -1;
                  Refresh;
                End;
    cmAllEnt : If DbOpen Then
               Begin
                 SearchTxt := ''; ListMode := 3; ListSel := -1;
                 Refresh;
               End;
    cmClearFind : Begin
                    SearchTxt := ''; SearchFocus := False; ListMode := 0;
                    Refresh;
                  End;
    cmShowPw : Begin
                 OptShowPw := Not OptShowPw;
                 CheckMenus;
                 Redraw;
               End;
    cmExpandAll, cmCollapseAll : If DbOpen Then
                                 Begin
                                   ExpandAll(RootGroup, Id = cmExpandAll);
                                   Refresh;
                                 End;
    cmGen : If GenDialog(False, S) Then CopyClip(S, 'Mot de passe g'#130'n'#130'r'#130);
    cmOptions : If OptionsDialog Then
                Begin
                  OptSave;
                  CheckMenus;
                  Redraw;
                End;
    cmHelp : HelpBox;
    cmAbout : AboutDialog;
  Else
    If (Id >= cmSort) And (Id <= cmSort + 5) Then
    Begin
      SortCol := Id - cmSort - 1; SortDesc := False;
      CheckMenus;
      Refresh;
    End;
  End;
  If QuitReq Then Dummy := WinPostMsg(MainCl, WM_QUIT, 0, 0);
End;
{ ---------------------------------------------------------------------- }
{ Souris et clavier de la fenetre principale                              }
{ ---------------------------------------------------------------------- }

{ rangee de l'arbre sous (X, Y), -1 sinon }
Function TreeRowAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  TreeRowAt := -1;
  If (X < TreeX1) Or (X >= TreeX2 - SbW) Or (Y < PaneY1 + 2) Or (Y >= PaneY1 + 2 + TreeRows * RowH) Then Exit;
  K := TreeTop + (Y - PaneY1 - 2) Div RowH;
  If K < GrpN Then TreeRowAt := K;
End;

Function ListRowAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  ListRowAt := -1;
  If (X < ListX1) Or (X >= ListX2 - SbW) Or (Y < RowY0) Or (Y >= RowY0 + ListRows * RowH) Then Exit;
  K := ListTop + (Y - RowY0) Div RowH;
  If K < EntN Then ListRowAt := K;
End;

{ clic dans une barre de defilement : fleches et pages }
Procedure SbClick(Var Top : LongInt; Y, Y1, Y2, Rows, N : LongInt);
Begin
  If Y < Y1 + 12 Then Dec(Top)
  Else If Y >= Y2 - 12 Then Inc(Top)
  Else If Y < (Y1 + Y2) Div 2 Then Top := Top - Rows
  Else Top := Top + Rows;
  If Top > N - Rows Then Top := N - Rows;
  If Top < 0 Then Top := 0;
  Redraw;
End;

Procedure MouseDown(X, Y : LongInt; Dbl : Boolean);
Var K, C : LongInt;
Begin
  IdleSec := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  { barre d'outils }
  If Y < TbH Then
  Begin
    For K := 0 To NTb - 1 Do
      If (X >= TbX[K]) And (X < TbX[K] + 24) And (Y >= 3) And (Y < 27) Then
      Begin
        Command(TbCmd[K]);
        Exit;
      End;
    If (X >= SrchX1 - 22) And (X < SrchX2) And DbOpen And Not Locked Then
    Begin
      SearchFocus := True; Pane := 2;
      Redraw;
    End;
    Exit;
  End;
  If Locked Then
  Begin
    DoUnlock;
    Exit;
  End;
  If Not DbOpen Then Exit;
  SearchFocus := False;
  { arbre }
  If (X >= TreeX1) And (X < TreeX2) And (Y >= PaneY1) And (Y < PaneY2) Then
  Begin
    Pane := 0;
    If X >= TreeX2 - SbW Then
    Begin
      SbClick(TreeTop, Y, PaneY1, PaneY2, TreeRows, GrpN);
      Exit;
    End;
    K := TreeRowAt(X, Y);
    If K < 0 Then
    Begin
      Redraw;
      Exit;
    End;
    C := TreeX1 + 2 + GrpDepth[K] * 12;
    If (X >= C) And (X < C + 10) And GrpHasSub[K] Then ToggleGroup(K)
    Else If Dbl Then ToggleGroup(K)
    Else SelectGroup(K);
    Exit;
  End;
  { liste }
  If (X >= ListX1) And (X < ListX2) And (Y >= PaneY1) And (Y < PaneY2) Then
  Begin
    Pane := 1;
    If (X >= ListX2 - SbW) And (Y >= HdrY + 16) Then
    Begin
      SbClick(ListTop, Y, HdrY + 16, PaneY2, ListRows, EntN);
      Exit;
    End;
    If (Y >= HdrY - 2) And (Y < HdrY + 16) Then
    Begin
      { tri par la colonne }
      For C := 0 To 4 Do
        If (X >= ListX1 + ColX[C] - 2) And (X < ListX1 + ColX[C] - 2 + ColW[C]) Then
        Begin
          If SortCol = C Then SortDesc := Not SortDesc
          Else
          Begin
            SortCol := C; SortDesc := False;
          End;
          CheckMenus;
          Refresh;
        End;
      Exit;
    End;
    K := ListRowAt(X, Y);
    If K < 0 Then
    Begin
      Redraw;
      Exit;
    End;
    SelectEntry(K);
    If Dbl Then EditEntry
    Else
    Begin
      DragArm := True; DragOn := False; DragX := X; DragY := Y; DragE := EntNode[K];
    End;
    Exit;
  End;
  { details : double clic = modifier }
  If (Y >= DetY1) And (Y < DetY2) And Dbl And (SelEnt <> Nil) Then EditEntry;
End;

Procedure MouseMove(X, Y : LongInt);
Var K : LongInt;
Begin
  If Not DragArm Then Exit;
  If Not DragOn Then
  Begin
    If (Abs(X - DragX) + Abs(Y - DragY)) < 6 Then Exit;
    DragOn := True;
    Dummy := WinSetCapture(HWND_DESKTOP, MainCl);
    StatusMsg := 'D'#130'posez l''entr'#130'e sur un groupe de l''arbre.';
  End;
  K := TreeRowAt(X, Y);
  If K <> DropRow Then
  Begin
    DropRow := K;
    Redraw;
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var K : LongInt;
    G : PNode;
Begin
  If DragOn Then
  Begin
    Dummy := WinSetCapture(HWND_DESKTOP, 0);
    K := TreeRowAt(X, Y);
    DropRow := -1;
    StatusMsg := '';
    If (K >= 0) And (DragE <> Nil) Then
    Begin
      G := GrpNode[K];
      If G <> ParentGroup(DragE) Then
      Begin
        MoveToGroup(DragE, G);
        StatusMsg := 'Entr'#130'e d'#130'plac'#130'e vers ' + ChildText(G, nName) + '.';
        SelEnt := Nil;
        Refresh;
      End
      Else Redraw;
    End
    Else Redraw;
  End;
  DragArm := False; DragOn := False; DragE := Nil;
End;

Procedure KeyTree(Vk : LongInt);
Var K : LongInt;
    G : PNode;
Begin
  K := TreeSel;
  Case Vk Of
    VK_UP : Dec(K);
    VK_DOWN : Inc(K);
    VK_PAGEUP : K := K - TreeRows;
    VK_PAGEDOWN : K := K + TreeRows;
    VK_HOME : K := 0;
    VK_END : K := GrpN - 1;
    VK_LEFT : If (K >= 0) And (K < GrpN) Then
              Begin
                G := GrpNode[K];
                If GrpHasSub[K] And ChildBool(G, nIsExpanded, True) And (GrpDepth[K] > 0) Then
                Begin
                  ToggleGroup(K);
                  Exit;
                End;
                If GrpDepth[K] > 0 Then K := GrpIndex(G^.Parent);
              End;
    VK_RIGHT : If (K >= 0) And (K < GrpN) And GrpHasSub[K] And Not ChildBool(GrpNode[K], nIsExpanded, True) Then
               Begin
                 ToggleGroup(K);
                 Exit;
               End;
    VK_ENTER, VK_NEWLINE, VK_SPACE : Begin
                                        ToggleGroup(K);
                                        Exit;
                                      End;
    VK_INSERT : Begin
                  NewGroup;
                  Exit;
                End;
    VK_DELETE : Begin
                  DelGroup;
                  Exit;
                End;
  Else
    Exit;
  End;
  If K >= GrpN Then K := GrpN - 1;
  If K < 0 Then K := 0;
  If K <> TreeSel Then SelectGroup(K);
End;

Procedure KeyList(Vk : LongInt);
Var K : LongInt;
Begin
  K := ListSel;
  Case Vk Of
    VK_UP : Dec(K);
    VK_DOWN : Inc(K);
    VK_PAGEUP : K := K - ListRows;
    VK_PAGEDOWN : K := K + ListRows;
    VK_HOME : K := 0;
    VK_END : K := EntN - 1;
    VK_ENTER, VK_NEWLINE : Begin
                             EditEntry;
                             Exit;
                           End;
    VK_INSERT : Begin
                  NewEntry;
                  Exit;
                End;
    VK_DELETE : Begin
                  DelEntry;
                  Exit;
                End;
    VK_LEFT : Begin
                Pane := 0;
                Redraw;
                Exit;
              End;
  Else
    Exit;
  End;
  If K >= EntN Then K := EntN - 1;
  If K < 0 Then K := 0;
  SelectEntry(K);
End;

{ True si la touche est prise }
Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Var C : LongInt;
Begin
  KeyDown := True;
  IdleSec := 0;
  { Ctrl + lettre }
  If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_CHAR) <> 0) Or (((Fl And KC_CTRL) <> 0) And (Ch > 0) And (Ch < 27)) Then
  Begin
    C := Ch And $FF;
    If (C > 0) And (C < 27) Then C := C + 64;
    C := Ord(UpCase(Chr(C)));
    Case Chr(C) Of
      'B' : Command(cmCopyUser);
      'C' : Command(cmCopyPw);
      'U' : Command(cmCopyUrl);
      'F' : Command(cmFind);
      'L' : Command(cmLock);
      'O' : Command(cmOpen);
      'S' : Command(cmSave);
      'N' : Command(cmNew);
      'I' : Command(cmEntNew);
      'E' : Command(cmEntEdit);
      'K' : Command(cmEntDup);
      'G' : Command(cmGen);
      'H' : Command(cmShowPw);
    Else
      KeyDown := False;
    End;
    Exit;
  End;
  If Locked Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DoUnlock
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F3) Then QuitApp
    Else KeyDown := False;
    Exit;
  End;
  If SearchFocus Then
  Begin
    If (Fl And KC_VIRTUALKEY) <> 0 Then
    Begin
      Case Vk Of
        VK_BACKSPACE : Begin
                         If SearchTxt <> '' Then Delete(SearchTxt, Length(SearchTxt), 1);
                         DoSearch;
                         Exit;
                       End;
        VK_ESC : Begin
                   SearchTxt := ''; SearchFocus := False; Pane := 1;
                   DoSearch;
                   Exit;
                 End;
        VK_ENTER, VK_NEWLINE, VK_DOWN, VK_TAB : Begin
                                                  SearchFocus := False; Pane := 1;
                                                  If (ListSel < 0) And (EntN > 0) Then ListSel := 0;
                                                  ClampLists;
                                                  Redraw;
                                                  Exit;
                                                End;
        VK_SPACE : ;
        VK_F3 : Begin
                  QuitApp;
                  Exit;
                End;
      Else
        If (Fl And KC_CHAR) = 0 Then
        Begin
          KeyDown := False;
          Exit;
        End;
      End;
    End;
    If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Ch < 256) And ((Fl And KC_ALT) = 0) Then
    Begin
      If Length(SearchTxt) < 60 Then SearchTxt := SearchTxt + Chr(Ch);
      DoSearch;
    End
    Else KeyDown := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then
  Begin
    { une lettre tapee dans la liste ou l'arbre commence une recherche }
    If ((Fl And KC_CHAR) <> 0) And (Ch > 32) And (Ch < 256) And ((Fl And KC_ALT) = 0) And DbOpen Then
    Begin
      SearchFocus := True; Pane := 2;
      SearchTxt := Chr(Ch);
      DoSearch;
    End
    Else KeyDown := False;
    Exit;
  End;
  Case Vk Of
    VK_F3 : QuitApp;
    VK_TAB, VK_BACKTAB :
      Begin
        If Vk = VK_BACKTAB Then Pane := (Pane + 2) Mod 3 Else Pane := (Pane + 1) Mod 3;
        SearchFocus := Pane = 2;
        If (Pane = 1) And (ListSel < 0) And (EntN > 0) Then ListSel := 0;
        ClampLists;
        Redraw;
      End;
    VK_ESC : If ListMode <> 0 Then Command(cmClearFind) Else KeyDown := False;
  Else
    If Not DbOpen Then KeyDown := False
    Else If Pane = 0 Then KeyTree(Vk)
    Else KeyList(Vk);
  End;
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Fl : LongInt;
    Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_TIMER :
      Begin
        Inc(IdleSec);
        If ClipLeft > 0 Then
        Begin
          Dec(ClipLeft);
          If ClipLeft = 0 Then ClipClear;
          If DLv = 0 Then Redraw;
        End;
        If (OptLockMin > 0) And DbOpen And Not Locked And (DLv = 0) And (IdleSec >= OptLockMin * 60) Then
        Begin
          DoLock;
          StatusMsg := 'Base verrouill'#130'e apr'#138's ' + IStr(OptLockMin) + ' min d''inactivit'#130'.';
          Redraw;
        End;
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON1UP, WM_MOUSEMOVE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        X := SX16(Mp1); Y := Rc[3] - 1 - SX16(Sr(Mp1, 16));
        If Msg_ = WM_BUTTON1DOWN Then MouseDown(X, Y, False)
        Else If Msg_ = WM_BUTTON1DBLCLK Then MouseDown(X, Y, True)
        Else If Msg_ = WM_BUTTON1UP Then MouseUp(X, Y)
        Else
        Begin
          If DragArm Then MouseMove(X, Y);
          MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
          Exit;
        End;
        MainProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        If ((Fl And KC_KEYUP) = 0) And KeyDown(Fl, Lo16(Mp2), Hi16(Mp2)) Then MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE : QuitApp;
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ---------------------------------------------------------------------- }
{ Menus (gabarit de PM construit en memoire)                              }
{ ---------------------------------------------------------------------- }

Procedure PutZ(A : PBytes; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do A^[K - 1] := Ord(S[K]);
  A^[Length(S)] := 0;
End;

Procedure MAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(@MnTpl[MnLen], S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(@MnTpl[MnLen], S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(90, '~Fichier');
  MAdd(cmNew, '~Nouvelle base...'#9'Ctrl+N');
  MAdd(cmOpen, '~Ouvrir...'#9'Ctrl+O');
  MAdd(cmClose, '~Fermer');
  MAdd(0, '');
  MAdd(cmSave, '~Enregistrer'#9'Ctrl+S');
  MAdd(cmSaveAs, 'Enregistrer ~sous...');
  MAdd(0, '');
  MAdd(cmDbSet, '~Param'#138'tres de la base...');
  MAdd(cmChgKey, '~Changer la cl'#130' ma'#140'tre...');
  MAdd(0, '');
  MAdd(cmImpCsv, '~Importer (CSV)...');
  MAdd(cmExpCsv, 'E~xporter (CSV)...');
  MAdd(0, '');
  MAdd(cmLock, '~Verrouiller'#9'Ctrl+L');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(91, '~Groupe');
  MAdd(cmGrpNew, '~Nouveau groupe...');
  MAdd(cmGrpEdit, '~Modifier le groupe...');
  MAdd(cmGrpDel, '~Supprimer le groupe');
  MAdd(0, '');
  MAdd(cmEmptyBin, '~Vider la corbeille');
  MSubEnd;
  MSubBegin(92, '~Entr'#130'e');
  MAdd(cmEntNew, '~Ajouter une entr'#130'e...'#9'Ins');
  MAdd(cmEntEdit, '~Modifier l''entr'#130'e...'#9'Entr'#130'e');
  MAdd(cmEntDup, '~Dupliquer'#9'Ctrl+K');
  MAdd(cmEntDel, '~Supprimer'#9'Suppr');
  MAdd(cmEntMove, 'D'#130'~placer vers le groupe...');
  MAdd(0, '');
  MAdd(cmCopyUser, 'Copier le ~nom d''utilisateur'#9'Ctrl+B');
  MAdd(cmCopyPw, 'Copier le mot de ~passe'#9'Ctrl+C');
  MAdd(cmCopyUrl, 'Copier l''~URL'#9'Ctrl+U');
  MSubEnd;
  MSubBegin(93, '~Rechercher');
  MAdd(cmFind, '~Rechercher...'#9'Ctrl+F');
  MAdd(cmClearFind, '~Effacer la recherche'#9'Echap');
  MAdd(0, '');
  MAdd(cmAllEnt, '~Toutes les entr'#130'es');
  MAdd(cmExpired, 'Entr'#130'es ~expir'#130'es');
  MSubEnd;
  MSubBegin(94, '~Affichage');
  MAdd(cmShowPw, '~Montrer les mots de passe'#9'Ctrl+H');
  MAdd(0, '');
  MAdd(cmExpandAll, '~D'#130'velopper tous les groupes');
  MAdd(cmCollapseAll, '~R'#130'duire tous les groupes');
  MAdd(0, '');
  MAdd(cmSort, '~Ordre de la base');
  MAdd(cmSort + 1, 'Trier par ~titre');
  MAdd(cmSort + 2, 'Trier par nom d''~utilisateur');
  MAdd(cmSort + 4, 'Trier par ~URL');
  MAdd(cmSort + 5, 'Trier par ~notes');
  MSubEnd;
  MSubBegin(95, '~Outils');
  MAdd(cmGen, '~G'#130'n'#130'rateur de mots de passe...'#9'Ctrl+G');
  MAdd(0, '');
  MAdd(cmOptions, '~Options...');
  MSubEnd;
  MSubBegin(96, 'Ai~de');
  MAdd(cmHelp, '~Touches et base d''exemple...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de ' + AppName + '...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ---------------------------------------------------------------------- }
{ Programme PM                                                            }
{ ---------------------------------------------------------------------- }

Procedure RunPm;
Var Fl, CX, CY, K, E : LongInt;
    Rc : Array[0..3] Of LongInt;
    S, Arg : String;
Begin
  UiActive := True;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinSetCp(Hmq, 850);
  InitImage;
  GenDefaults;
  OptLoad;
  SortCol := -1; DropRow := -1; Pane := 1; ListSel := -1;
  Dummy := WinRegisterClass(Hab, Z('CleoriumMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MainCl := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CleoriumMain'), Z2(AppName), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
  BuildMenu;
  CheckMenus;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := MaxI(0, CX - (Rc[2] - Rc[0]));
  K := MaxI(0, CY - (Rc[3] - Rc[1]));
  Refresh;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  { base a ouvrir : parametre, derniere base, sinon la base d'exemple }
  Arg := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') And (Arg = '') Then Arg := S;
  End;
  If (Arg = '') And OptLastBase And (OptLast <> '') And FileExists(OptLast) Then Arg := OptLast;
  If Arg = '' Then
  Begin
    If FileExists('C:\CLEORIUM\EXEMPLE.KDBX') Then Arg := 'C:\CLEORIUM\EXEMPLE.KDBX'
    Else If FileExists('C:\CLEORIUM\EXEMPLE.KDB') Then Arg := 'C:\CLEORIUM\EXEMPLE.KDB';
  End;
  If Arg <> '' Then OpenBase(Arg);
  If Not QuitReq Then
    While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, MainCl, 1);
  If ClipLeft > 0 Then ClipClear;
  OptSave;
  DbReset;
  KeyClear;
  Dummy := WinDestroyWindow(MainFr);
End;

{$ELSE}

{ Sans Presentation Manager (essais sous Linux) : la derivation de la cle
  se fait directement, sans boite de progression. }

Function UiRunKdf : Boolean;
Begin
  KdfCompute;
  UiRunKdf := KdfRc = 0;
End;

{$ENDIF}

{ ===================================================================== }
{ Programme principal                                                    }
{ ===================================================================== }

Var
  TzD, TzS : LongInt;

Begin
  NowDays(TzD, TzS);           { fuseau horaire (TzOff) }
  NmInit;
  BufInit(XTxt); BufInit(XTmp); BufInit(KeyPw); BufInit(DbPubData);
  BufInit(DbArgK); BufInit(DbArgA); BufInit(HdProtKey);
  If Not RunCli Then
{$IFDEF OS2PC}
    RunPm;
{$ELSE}
    CliHelp;
{$ENDIF}
End.

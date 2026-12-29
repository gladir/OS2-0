{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Bibliotheque TLS32.DLL de OS/2-0 : connexions chiffrees TLS
                1.3 et TLS 1.2 (https://) sur les sockets de TCPIP32.DLL.
}

Library TLS32;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC TLS32.PAS   (produit TLS32.DLL)

  Couche TLS (Transport Layer Security) au-dessus d'une socket TCP deja
  connectee de TCPIP32.DLL ; utilisee par le Navigateur Web (BROWSER.EXE)
  et WGET pour les adresses https://.

  Protocoles et algorithmes (tous ecrits ici, en Pascal) :
    - TLS 1.3 (RFC 8446) : suite TLS_AES_128_GCM_SHA256, echange de cles
      X25519 (ou secp256r1 / secp384r1 apres un HelloRetryRequest),
      programme des cles HKDF-SHA256, messages chiffres de la
      poignee de main, NewSessionTicket ignores, KeyUpdate ;
    - TLS 1.2 (RFC 5246) si le serveur ne connait pas TLS 1.3 : suites
      ECDHE-RSA-AES128-GCM-SHA256 et ECDHE-ECDSA-AES128-GCM-SHA256 (C02Fh,
      C02Bh), courbe X25519, secp256r1 ou secp384r1, PRF de SHA-256 ;
    - SHA-256 (FIPS 180-4), HMAC (RFC 2104), HKDF (RFC 5869), AES-128
      (FIPS 197), GCM (SP 800-38D), X25519 (RFC 7748, arithmetique en
      base 2^8 d'apres l'implantation de reference de D. J. Bernstein) ;
    - extensions envoyees : server_name (SNI), supported_groups,
      ec_point_formats, signature_algorithms, supported_versions,
      key_share, psk_key_exchange_modes, renegotiation_info et, apres
      un HelloRetryRequest qui en donne un, cookie.
  La chaine de certificats du serveur est recue mais n'est PAS verifiee
  (pas de magasin d'autorites de certification) : la connexion est
  chiffree et protegee contre l'ecoute, pas contre un intermediaire
  actif qui se ferait passer pour le serveur. Les messages Finished des
  deux cotes sont verifies (integrite de la poignee de main).
  Les nombres aleatoires (cle privee X25519, nombres aleatoires du
  client) viennent d'un generateur SHA-256 alimente par le compteur de
  cycles du processeur (RDTSC) et l'horloge du systeme.
  Une connexion a la fois cote client (le navigateur charge ses
  ressources l'une apres l'autre).

  HelloRetryRequest et ECDHE P-256 / P-384 du client (2026, demande 375) :
  le premier ClientHello n'envoie qu'une cle X25519 (key_share) mais
  annonce aussi secp256r1 et secp384r1 (supported_groups). Un serveur
  qui prefere une autre courbe (github.com : secp256r1) repond par un
  HelloRetryRequest (RFC 8446, 4.1.4 : ServerHello dont le nombre
  aleatoire vaut SHA-256("HelloRetryRequest")). Le client lit alors le
  groupe demande (key_share) et le cookie (renvoye tel quel), remplace
  dans la transcription le premier ClientHello par message_hash
  (254, 00 00 20, SHA-256(ClientHello1), RFC 8446, 4.4.1), cree une cle
  ephemere sur la courbe demandee (point non compresse 04 || X || Y) et
  envoie un deuxieme ClientHello (memes nombre aleatoire et identifiant
  de session) ; un seul HelloRetryRequest est accepte. Le point du
  serveur est verifie (coordonnees < p, y^2 = x^3 - 3x + b) avant le
  calcul du secret partage (X de d * Q, 32 ou 48 octets). L'arithmetique
  est celle de l'ECDSA du serveur (chiffres de 15 bits, Montgomery),
  generalisee a 26 chiffres pour P-384 ; P-256 garde ses 18 chiffres.
  Les memes courbes servent en TLS 1.2 (ServerKeyExchange secp256r1 ou
  secp384r1). Un autre groupe (X448, secp521r1, X25519MLKEM768...) donne
  un message d'erreur clair (le groupe est nomme). L'echange sur les
  courbes NIST n'est pas a temps constant (cle ephemere, une connexion).
  Le certificat et la signature CertificateVerify du serveur (ECDSA
  P-256/P-384, RSA-PSS, RSA PKCS#1) ne sont toujours pas verifies : la
  politique ne change pas (voir plus haut).

  Cote serveur (2026, phase 4 du serveur Kestrel de Zero C#, CSC.PAS) :
  TLS 1.3 seulement, suite TLS_AES_128_GCM_SHA256, X25519, signature
  ECDSA P-256 (SHA-256) ; certificat X.509 auto-signe cree par la DLL
  (nom commun, subjectAltName DNS et IP) ou fourni (DER) ; jusqu'a
  NSRV = 16 connexions a la fois, chacune avec ses tampons et ses cles ;
  le client et le serveur peuvent servir en meme temps (un navigateur et
  un serveur Kestrel). Aucune cle privee n'est ecrite dans un journal.
  Les noms d'exportation existants ne changent pas (compatibilite du
  Navigateur Web, de WGET et de WEBSRV).

  Points d'entree (convention _System) :
    TLSOPEN(Sock, PHost)       poignee de main sur la socket connectee
                               Sock ; PHost : nom du serveur (ASCIIZ,
                               pour SNI) ; rend 1 (poignee de connexion)
                               ou -1 (TLSERROR donne la raison)
    TLSSEND(H, PBuf, Len)      envoie Len octets ; rend Len ou -1
    TLSRECV(H, PBuf, Len)      recoit au plus Len octets ; rend le nombre
                               d'octets, 0 a la fin (close_notify ou
                               fermeture TCP), -1 en cas d'erreur
    TLSCLOSE(H)                envoie close_notify (la socket reste a
                               fermer par soclose)
    TLSERROR(PBuf, Cb)         texte de la derniere erreur (ASCIIZ)
    TLSINFO(H)                 version (0304h TLS 1.3, 0303h TLS 1.2)
                               shl 16 or suite (1301h, C02Fh, C02Bh)
    TLSPENDING(H)              octets deja recus de la socket et pas encore
                               rendus par TLSRECV (texte clair en attente,
                               enregistrements dans le tampon) : un client
                               qui scrute la socket par select() doit
                               appeler TLSRECV tant que ce nombre n'est pas
                               nul, la socket n'etant plus lisible
    TLSRANDOM(PBuf, Len)       Len octets aleatoires (generateur SHA-256
                               ci-dessus) ; rend Len (RandomNumberGenerator
                               de Zero C#)
    TLSSRVMKCERT(PCn, Ip, UnixNow, POut, Cap)
                               cree une cle P-256 et un certificat
                               auto-signe (CN et DNS PCn, IP Ip, valable
                               de la veille de UnixNow a dix ans plus
                               tard) ; POut recoit le
                               certificat puis la cle (DER) ; rend
                               (longueur du certificat) shl 16 or
                               (longueur de la cle), ou -1
    TLSSRVCERT(PCert, CLen, PKey, KLen)
                               charge un certificat et sa cle (DER, cle
                               EC P-256) ; rend un emplacement 0..3 ou -1
    TLSSRVNEW(Sock, Slot)      nouvelle connexion serveur sur la socket
                               acceptee Sock avec le certificat Slot ;
                               rend une poignee 1..16 ou -1
    TLSSRVRECV(H, PBuf, Len, Flags)
                               fait avancer la poignee de main puis rend
                               le texte dechiffre (au plus Len octets) ;
                               Flags bit 0 : la socket est lisible (un
                               recv au plus) ; rend > 0, 0 (rien pour
                               l'instant) ou -1 (fin, erreur, alerte)
    TLSSRVSEND(H, PBuf, Len)   chiffre et envoie (enregistrements de
                               16384 octets) ; rend Len, -1 (erreur) ou
                               -2 (poignee de main pas finie)
    TLSSRVPENDING(H)           texte dechiffre ou enregistrements en
                               attente dans la DLL
    TLSSRVCLOSE(H)             close_notify et liberation de la poignee
                               (la socket reste a fermer)
    TLSSRVINFO(H)              etat de la connexion (octet bas) et
                               derniere alerte recue (octet 2) }

Function Send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function Recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Function RdB(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function NetSend(S, A, N : LongInt) : LongInt;
Begin
  NetSend := Send(S, A, N, 0);
End;

Function NetRecv(S, A, N : LongInt) : LongInt;
Begin
  NetRecv := Recv(S, A, N, 0);
End;

{ compteur de cycles du processeur (bits de poids faible) }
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

Function Ticks : LongInt;
Begin
  Ticks := KTicks;
End;

{ --- NOYAU TLS : debut (partage avec l'essai sur l'hote) --- }

{ ==================================================================== }
{ Constantes et variables                                               }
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
  { SHA-256("HelloRetryRequest") : nombre aleatoire d'un HelloRetryRequest }
  HrrRand : Array[0..31] Of Byte = (
    $CF, $21, $AD, $74, $E5, $9A, $61, $11, $BE, $1D, $8C, $02, $1E, $65, $B8, $91,
    $C2, $A2, $11, $16, $7A, $BB, $8C, $5E, $07, $9E, $09, $E2, $C8, $A8, $33, $9C);

  NCTX = 8;            { contextes SHA-256 }
  NSRV = 16;           { connexions du serveur (TLSSRV*) }
  NGCM = 2 + 2 * NSRV; { cles AES-GCM : 0 et 1 client, 2 + 2 * H et 3 + 2 * H serveur }
  RECMAX = 18432;      { corps d'un enregistrement TLS (16 Ko + 2 Ko) }
  NETCAP = 20480;
  HSCAP = 65536;

  { decalages dans Sec : secrets de la connexion }
  SC_HS = 0; SC_CHS = 32; SC_SHS = 64; SC_MS = 96; SC_CAP = 160; SC_SAP = 192; SC_EMPTY = 224;

Type
  TBlk = Array[0..15] Of Byte;
  TFe = Array[0..31] Of LongInt;

Var
  { SHA-256 }
  ShH : Array[0..63] Of LongInt;
  ShB : Array[0..511] Of Byte;
  ShN, ShT : Array[0..7] Of LongInt;
  { HMAC, HKDF, PRF }
  HmK : Array[0..63] Of Byte;
  HmIn : Array[0..31] Of Byte;
  HkInfo : Array[0..319] Of Byte;
  HkT : Array[0..95] Of Byte;
  HkM : Array[0..415] Of Byte;
  PrS : Array[0..255] Of Byte;
  PrA : Array[0..31] Of Byte;
  PrM : Array[0..319] Of Byte;
  PrO : Array[0..127] Of Byte;
  { AES et GCM (0 : ecriture du client, 1 : lecture) }
  Xt2 : Array[0..255] Of Byte;
  AesRk : Array[0..NGCM * 176 - 1] Of Byte;
  GH : Array[0..NGCM * 4 - 1] Of LongInt;
  GX : Array[0..3] Of LongInt;
  GIv : Array[0..NGCM * 12 - 1] Of Byte;
  GSeq : Array[0..NGCM - 1] Of LongInt;
  GNonce : Array[0..15] Of Byte;
  GAad : Array[0..15] Of Byte;
  { aleatoire }
  RPool : Array[0..31] Of Byte;
  RTmp : Array[0..63] Of Byte;
  RCnt : LongInt;
  { connexion }
  TSock, TVer, TSuite, TState : LongInt;
  TErr : String;
  WEnc, REnc, CertReq, TEof, RecV1 : Boolean;
  CRand, SRand, SessId : Array[0..31] Of Byte;
  XPriv, XPub : Array[0..31] Of Byte;
  { cle du serveur (X25519 : 32 octets ; P-256/P-384 : 04 || X || Y) et
    secret partage (32 ou 48 octets) }
  XPeer : Array[0..96] Of Byte;
  XShared : Array[0..47] Of Byte;
  XPeerLen, XShLen : LongInt;
  { groupe de l'echange de cles (001Dh X25519, 0017h secp256r1, 0018h
    secp384r1) et cle ephemere ECDHE du client (P-256/P-384) }
  TGroup, EPubLen : LongInt;
  EPriv : Array[0..47] Of Byte;
  EPub : Array[0..96] Of Byte;
  { cookie d'un HelloRetryRequest (donnees de l'extension, renvoyees) }
  HCookie : Array[0..511] Of Byte;
  HCookieN : LongInt;
  Sec : Array[0..255] Of Byte;
  THash, TVd : Array[0..31] Of Byte;
  KBuf : Array[0..63] Of Byte;
  Zero32 : Array[0..31] Of Byte;
  NetB : Array[0..NETCAP - 1] Of Byte;
  NetP, NetN : LongInt;
  RecB : Array[0..RECMAX + 63] Of Byte;
  PlB : Array[0..RECMAX + 63] Of Byte;
  PlP, PlN : LongInt;
  HsB : Array[0..HSCAP - 1] Of Byte;
  HsN : LongInt;
  TxB : Array[0..RECMAX + 63] Of Byte;
  HsOut : Array[0..2047] Of Byte;
  SniName : String;

{ ==================================================================== }
{ Operations de 32 bits                                                 }
{ ==================================================================== }

{ decalage logique a droite (1 <= N <= 31) }
Function Sr(X, N : LongInt) : LongInt;
Begin
  Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

Function Ror(X, N : LongInt) : LongInt;
Begin
  Ror := Sr(X, N) Or (X Shl (32 - N));
End;

Procedure MoveB(S, D, N : LongInt);
Var K : LongInt;
Begin
  If (D > S) And (D < S + N) Then
  Begin
    For K := N - 1 DownTo 0 Do WrB(D + K, RdB(S + K));
  End
  Else
    For K := 0 To N - 1 Do WrB(D + K, RdB(S + K));
End;

Function SameB(A, B, N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or (RdB(A + K) Xor RdB(B + K));
  SameB := D = 0;
End;

{ ==================================================================== }
{ SHA-256                                                               }
{ ==================================================================== }

Procedure ShaInit(C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 7 Do ShH[C * 8 + I] := ShIv[I];
  ShN[C] := 0; ShT[C] := 0;
End;

Procedure ShaBlock(C : LongInt);
Var W : Array[0..63] Of LongInt;
    A, B, Cc, D, E, F, G, H, T1, T2, I, P, X : LongInt;
Begin
  P := C * 64;
  For I := 0 To 15 Do
    W[I] := (ShB[P + I * 4] Shl 24) Or (ShB[P + I * 4 + 1] Shl 16) Or (ShB[P + I * 4 + 2] Shl 8) Or ShB[P + I * 4 + 3];
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    T1 := Ror(X, 7) Xor Ror(X, 18) Xor Sr(X, 3);
    X := W[I - 2];
    T2 := Ror(X, 17) Xor Ror(X, 19) Xor Sr(X, 10);
    W[I] := W[I - 16] + T1 + W[I - 7] + T2;
  End;
  P := C * 8;
  A := ShH[P]; B := ShH[P + 1]; Cc := ShH[P + 2]; D := ShH[P + 3];
  E := ShH[P + 4]; F := ShH[P + 5]; G := ShH[P + 6]; H := ShH[P + 7];
  For I := 0 To 63 Do
  Begin
    T1 := H + (Ror(E, 6) Xor Ror(E, 11) Xor Ror(E, 25)) + ((E And F) Xor ((Not E) And G)) + ShK[I] + W[I];
    T2 := (Ror(A, 2) Xor Ror(A, 13) Xor Ror(A, 22)) + ((A And B) Xor (A And Cc) Xor (B And Cc));
    H := G; G := F; F := E; E := D + T1;
    D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  ShH[P] := ShH[P] + A; ShH[P + 1] := ShH[P + 1] + B; ShH[P + 2] := ShH[P + 2] + Cc;
  ShH[P + 3] := ShH[P + 3] + D; ShH[P + 4] := ShH[P + 4] + E; ShH[P + 5] := ShH[P + 5] + F;
  ShH[P + 6] := ShH[P + 6] + G; ShH[P + 7] := ShH[P + 7] + H;
End;

Procedure ShaByte(C, V : LongInt);
Begin
  ShB[C * 64 + ShN[C]] := V And 255;
  Inc(ShN[C]);
  If ShN[C] = 64 Then
  Begin
    ShaBlock(C);
    ShN[C] := 0;
  End;
End;

Procedure ShaUpd(C, A, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do ShaByte(C, RdB(A + K));
  ShT[C] := ShT[C] + N;
End;

Procedure ShaFinal(C, OutA : LongInt);
Var L, I, V : LongInt;
Begin
  L := ShT[C];
  ShaByte(C, $80);
  While ShN[C] <> 56 Do ShaByte(C, 0);
  ShaByte(C, 0); ShaByte(C, 0); ShaByte(C, 0);
  ShaByte(C, Sr(L, 29));
  V := L Shl 3;
  ShaByte(C, Sr(V, 24)); ShaByte(C, Sr(V, 16)); ShaByte(C, Sr(V, 8)); ShaByte(C, V);
  For I := 0 To 7 Do
  Begin
    V := ShH[C * 8 + I];
    WrB(OutA + I * 4, Sr(V, 24)); WrB(OutA + I * 4 + 1, Sr(V, 16));
    WrB(OutA + I * 4 + 2, Sr(V, 8)); WrB(OutA + I * 4 + 3, V);
  End;
End;

Procedure ShaCopy(D, S : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 7 Do ShH[D * 8 + I] := ShH[S * 8 + I];
  For I := 0 To 63 Do ShB[D * 64 + I] := ShB[S * 64 + I];
  ShN[D] := ShN[S]; ShT[D] := ShT[S];
End;

{ condensat de la transcription (contexte 0) sans la clore }
Procedure TransHash(OutA : LongInt);
Begin
  ShaCopy(7, 0);
  ShaFinal(7, OutA);
End;

{ ==================================================================== }
{ HMAC-SHA256, HKDF (TLS 1.3), PRF (TLS 1.2)                            }
{ ==================================================================== }

Procedure Hmac(KA, KN, MA, MN, OutA : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 63 Do HmK[I] := 0;
  If KN > 64 Then
  Begin
    ShaInit(3); ShaUpd(3, KA, KN); ShaFinal(3, LongInt(@HmK));
  End
  Else
    For I := 0 To KN - 1 Do HmK[I] := RdB(KA + I);
  ShaInit(1);
  For I := 0 To 63 Do ShaByte(1, HmK[I] Xor $36);
  ShT[1] := 64;
  ShaUpd(1, MA, MN);
  ShaFinal(1, LongInt(@HmIn));
  ShaInit(2);
  For I := 0 To 63 Do ShaByte(2, HmK[I] Xor $5C);
  ShT[2] := 64;
  ShaUpd(2, LongInt(@HmIn), 32);
  ShaFinal(2, OutA);
End;

{ HKDF-Expand-Label(Secret, Label, Context, L) ; L <= 64 }
Procedure ExpandLabel(SecA : LongInt; Lbl : String; CtxA, CtxN, OutA, L : LongInt);
Var N, I, K, M : LongInt; S : String;
Begin
  S := 'tls13 ' + Lbl;
  HkInfo[0] := L Shr 8; HkInfo[1] := L And 255;
  HkInfo[2] := Length(S);
  For I := 1 To Length(S) Do HkInfo[2 + I] := Ord(S[I]);
  N := 3 + Length(S);
  HkInfo[N] := CtxN; Inc(N);
  For I := 0 To CtxN - 1 Do HkInfo[N + I] := RdB(CtxA + I);
  N := N + CtxN;
  { T(1) = HMAC(secret, info | 01), T(2) = HMAC(secret, T(1) | info | 02) }
  K := 0; M := 0;
  While K < L Do
  Begin
    Inc(M);
    I := 0;
    If M > 1 Then
    Begin
      For I := 0 To 31 Do HkM[I] := HkT[(M - 2) * 32 + I];
      I := 32;
    End;
    MoveB(LongInt(@HkInfo), LongInt(@HkM) + I, N);
    HkM[I + N] := M;
    Hmac(SecA, 32, LongInt(@HkM), I + N + 1, LongInt(@HkT) + (M - 1) * 32);
    K := K + 32;
  End;
  MoveB(LongInt(@HkT), OutA, L);
End;

{ P_SHA256(secret, label | seed), L <= 128 octets }
Procedure Prf(SecA, SecN : LongInt; Lbl : String; SeedA, SeedN, OutA, L : LongInt);
Var N, I, K : LongInt;
Begin
  For I := 1 To Length(Lbl) Do PrS[I - 1] := Ord(Lbl[I]);
  N := Length(Lbl);
  MoveB(SeedA, LongInt(@PrS) + N, SeedN);
  N := N + SeedN;
  { A(1) = HMAC(secret, seed) }
  Hmac(SecA, SecN, LongInt(@PrS), N, LongInt(@PrA));
  K := 0;
  While K < L Do
  Begin
    MoveB(LongInt(@PrA), LongInt(@PrM), 32);
    MoveB(LongInt(@PrS), LongInt(@PrM) + 32, N);
    Hmac(SecA, SecN, LongInt(@PrM), 32 + N, LongInt(@PrO) + K);
    Hmac(SecA, SecN, LongInt(@PrA), 32, LongInt(@PrA));
    K := K + 32;
  End;
  MoveB(LongInt(@PrO), OutA, L);
End;

{ ==================================================================== }
{ AES-128 (chiffrement seulement : mode compteur de GCM)                }
{ ==================================================================== }

Procedure AesInitTables;
Var I, V : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    V := I Shl 1;
    If V > 255 Then V := (V Xor $1B) And 255;
    Xt2[I] := V;
  End;
End;

Procedure AesKey(D, KA : LongInt);
Var I, P, J : LongInt; T : Array[0..3] Of Byte; Rc, X : LongInt;
Begin
  P := D * 176;
  For I := 0 To 15 Do AesRk[P + I] := RdB(KA + I);
  Rc := 1;
  I := 16;
  While I < 176 Do
  Begin
    For J := 0 To 3 Do T[J] := AesRk[P + I - 4 + J];
    If (I Mod 16) = 0 Then
    Begin
      X := T[0];
      T[0] := SBox[T[1]] Xor Rc; T[1] := SBox[T[2]]; T[2] := SBox[T[3]]; T[3] := SBox[X];
      Rc := Xt2[Rc];
    End;
    For J := 0 To 3 Do AesRk[P + I + J] := AesRk[P + I - 16 + J] Xor T[J];
    I := I + 4;
  End;
End;

Procedure AesEnc(D : LongInt; Var S : TBlk);
Var T : TBlk; R, C, P, A0, A1, A2, A3, I : LongInt;
Begin
  P := D * 176;
  For I := 0 To 15 Do S[I] := S[I] Xor AesRk[P + I];
  For R := 1 To 10 Do
  Begin
    { SubBytes + ShiftRows }
    For C := 0 To 3 Do
    Begin
      T[C * 4] := SBox[S[C * 4]];
      T[C * 4 + 1] := SBox[S[((C + 1) And 3) * 4 + 1]];
      T[C * 4 + 2] := SBox[S[((C + 2) And 3) * 4 + 2]];
      T[C * 4 + 3] := SBox[S[((C + 3) And 3) * 4 + 3]];
    End;
    If R < 10 Then
    Begin
      { MixColumns }
      For C := 0 To 3 Do
      Begin
        A0 := T[C * 4]; A1 := T[C * 4 + 1]; A2 := T[C * 4 + 2]; A3 := T[C * 4 + 3];
        S[C * 4] := Xt2[A0] Xor Xt2[A1] Xor A1 Xor A2 Xor A3;
        S[C * 4 + 1] := A0 Xor Xt2[A1] Xor Xt2[A2] Xor A2 Xor A3;
        S[C * 4 + 2] := A0 Xor A1 Xor Xt2[A2] Xor Xt2[A3] Xor A3;
        S[C * 4 + 3] := Xt2[A0] Xor A0 Xor A1 Xor A2 Xor Xt2[A3];
      End;
    End
    Else
      For I := 0 To 15 Do S[I] := T[I];
    For I := 0 To 15 Do S[I] := S[I] Xor AesRk[P + R * 16 + I];
  End;
End;

{ ==================================================================== }
{ GCM : GHASH dans GF(2^128) et mode compteur                           }
{ ==================================================================== }

Procedure GcmInit(D, KA : LongInt);
Var B : TBlk; I : LongInt;
Begin
  AesKey(D, KA);
  For I := 0 To 15 Do B[I] := 0;
  AesEnc(D, B);
  For I := 0 To 3 Do
    GH[D * 4 + I] := (B[I * 4] Shl 24) Or (B[I * 4 + 1] Shl 16) Or (B[I * 4 + 2] Shl 8) Or B[I * 4 + 3];
End;

{ GX := GX * H }
Procedure GfMul(D : LongInt);
Var Z0, Z1, Z2, Z3, V0, V1, V2, V3, W, I, J, L : LongInt;
Begin
  Z0 := 0; Z1 := 0; Z2 := 0; Z3 := 0;
  V0 := GH[D * 4]; V1 := GH[D * 4 + 1]; V2 := GH[D * 4 + 2]; V3 := GH[D * 4 + 3];
  For I := 0 To 3 Do
  Begin
    W := GX[I];
    For J := 31 DownTo 0 Do
    Begin
      If ((W Shr J) And 1) <> 0 Then
      Begin
        Z0 := Z0 Xor V0; Z1 := Z1 Xor V1; Z2 := Z2 Xor V2; Z3 := Z3 Xor V3;
      End;
      L := V3 And 1;
      V3 := Sr(V3, 1) Or (V2 Shl 31);
      V2 := Sr(V2, 1) Or (V1 Shl 31);
      V1 := Sr(V1, 1) Or (V0 Shl 31);
      V0 := Sr(V0, 1);
      If L <> 0 Then V0 := V0 Xor $E1000000;
    End;
  End;
  GX[0] := Z0; GX[1] := Z1; GX[2] := Z2; GX[3] := Z3;
End;

{ ajouter un bloc (N <= 16 octets, complete par des zeros) }
Procedure GhashBlk(D, A, N : LongInt);
Var B : TBlk; I : LongInt;
Begin
  For I := 0 To 15 Do
    If I < N Then B[I] := RdB(A + I) Else B[I] := 0;
  For I := 0 To 3 Do
    GX[I] := GX[I] Xor ((B[I * 4] Shl 24) Or (B[I * 4 + 1] Shl 16) Or (B[I * 4 + 2] Shl 8) Or B[I * 4 + 3]);
  GfMul(D);
End;

{ chiffrer (Dec faux) ou dechiffrer (Dec vrai) N octets de InA vers OutA
  (InA = OutA permis) avec le nombre a usage unique de GNonce (12
  octets) et les donnees associees AadA ; etiquette en TagA (ecrite au
  chiffrement, comparee au dechiffrement) }
Function GcmRun(D, AadA, AadN, InA, N, OutA, TagA : LongInt; Dec : Boolean) : Boolean;
Var Ctr, E : TBlk; K, I, M, C : LongInt;
Begin
  GX[0] := 0; GX[1] := 0; GX[2] := 0; GX[3] := 0;
  K := 0;
  While K < AadN Do
  Begin
    M := AadN - K;
    If M > 16 Then M := 16;
    GhashBlk(D, AadA + K, M);
    K := K + 16;
  End;
  C := 2;
  K := 0;
  While K < N Do
  Begin
    M := N - K;
    If M > 16 Then M := 16;
    If Dec Then GhashBlk(D, InA + K, M);
    For I := 0 To 11 Do Ctr[I] := GNonce[I];
    Ctr[12] := Sr(C, 24); Ctr[13] := Sr(C, 16) And 255; Ctr[14] := Sr(C, 8) And 255; Ctr[15] := C And 255;
    AesEnc(D, Ctr);
    For I := 0 To M - 1 Do WrB(OutA + K + I, RdB(InA + K + I) Xor Ctr[I]);
    If Not Dec Then GhashBlk(D, OutA + K, M);
    Inc(C);
    K := K + 16;
  End;
  { longueurs en bits }
  GX[0] := GX[0] Xor Sr(AadN, 29); GX[1] := GX[1] Xor (AadN Shl 3);
  GX[2] := GX[2] Xor Sr(N, 29); GX[3] := GX[3] Xor (N Shl 3);
  GfMul(D);
  For I := 0 To 11 Do E[I] := GNonce[I];
  E[12] := 0; E[13] := 0; E[14] := 0; E[15] := 1;
  AesEnc(D, E);
  For I := 0 To 3 Do
  Begin
    E[I * 4] := E[I * 4] Xor Sr(GX[I], 24);
    E[I * 4 + 1] := E[I * 4 + 1] Xor (Sr(GX[I], 16) And 255);
    E[I * 4 + 2] := E[I * 4 + 2] Xor (Sr(GX[I], 8) And 255);
    E[I * 4 + 3] := E[I * 4 + 3] Xor (GX[I] And 255);
  End;
  GcmRun := True;
  If Dec Then
  Begin
    M := 0;
    For I := 0 To 15 Do M := M Or (E[I] Xor RdB(TagA + I));
    GcmRun := M = 0;
  End
  Else
    For I := 0 To 15 Do WrB(TagA + I, E[I]);
End;

{ ==================================================================== }
{ X25519 (base 2^8, 32 chiffres)                                        }
{ ==================================================================== }

Procedure FeAdd(Var O : TFe; Var A, B : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + A[J] + B[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := U + A[31] + B[31];
End;

Procedure FeSub(Var O : TFe; Var A, B : TFe);
Var J, U : LongInt;
Begin
  U := 218;
  For J := 0 To 30 Do
  Begin
    U := U + A[J] + 65280 - B[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := U + A[31] - B[31];
End;

Procedure FeSqueeze(Var A : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + A[J];
    A[J] := U And 255;
    U := Sr(U, 8);
  End;
  U := U + A[31];
  A[31] := U And 127;
  U := 19 * Sr(U, 7);
  For J := 0 To 30 Do
  Begin
    U := U + A[J];
    A[J] := U And 255;
    U := Sr(U, 8);
  End;
  A[31] := A[31] + U;
End;

Procedure FeFreeze(Var A : TFe);
Var Orig, M : TFe; J, Neg : LongInt;
Begin
  For J := 0 To 31 Do
  Begin
    Orig[J] := A[J]; M[J] := 0;
  End;
  M[0] := 19; M[31] := 128;
  FeAdd(A, Orig, M);
  Neg := Sr(A[31], 7) And 1;
  If Neg <> 0 Then
    For J := 0 To 31 Do A[J] := Orig[J];
End;

Procedure FeMul(Var O : TFe; Var A, B : TFe);
Var T : TFe; I, J, U : LongInt;
Begin
  For I := 0 To 31 Do
  Begin
    U := 0;
    For J := 0 To I Do U := U + A[J] * B[I - J];
    For J := I + 1 To 31 Do U := U + 38 * A[J] * B[I + 32 - J];
    T[I] := U;
  End;
  FeSqueeze(T);
  For I := 0 To 31 Do O[I] := T[I];
End;

Procedure FeSq(Var O : TFe; Var A : TFe);
Begin
  FeMul(O, A, A);
End;

Procedure FeMul121665(Var O : TFe; Var A : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + 121665 * A[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  U := U + 121665 * A[31];
  O[31] := U And 127;
  U := 19 * Sr(U, 7);
  For J := 0 To 30 Do
  Begin
    U := U + O[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := O[31] + U;
End;

{ O := Z^(p-2) = 1/Z }
Procedure FeInv(Var O : TFe; Var Z : TFe);
Var Z2, Z9, Z11, Z50, Z100, Z200, Z250, T0, T1 : TFe; I : LongInt;
Begin
  FeSq(Z2, Z);                       { 2 }
  FeSq(T1, Z2);                      { 4 }
  FeSq(T0, T1);                      { 8 }
  FeMul(Z9, T0, Z);                  { 9 }
  FeMul(Z11, Z9, Z2);                { 11 }
  FeSq(T0, Z11);                     { 22 }
  FeMul(Z50, T0, Z9);                { 2^5 - 1 }
  T0 := Z50;
  For I := 1 To 5 Do FeSq(T0, T0);
  FeMul(Z100, T0, Z50);              { 2^10 - 1 }
  T0 := Z100;
  For I := 1 To 10 Do FeSq(T0, T0);
  FeMul(Z200, T0, Z100);             { 2^20 - 1 }
  T0 := Z200;
  For I := 1 To 20 Do FeSq(T0, T0);
  FeMul(T1, T0, Z200);               { 2^40 - 1 }
  For I := 1 To 10 Do FeSq(T1, T1);
  FeMul(Z250, T1, Z100);             { 2^50 - 1 }
  T0 := Z250;
  For I := 1 To 50 Do FeSq(T0, T0);
  FeMul(Z200, T0, Z250);             { 2^100 - 1 }
  T0 := Z200;
  For I := 1 To 100 Do FeSq(T0, T0);
  FeMul(T1, T0, Z200);               { 2^200 - 1 }
  For I := 1 To 50 Do FeSq(T1, T1);
  FeMul(T0, T1, Z250);               { 2^250 - 1 }
  For I := 1 To 5 Do FeSq(T0, T0);   { 2^255 - 2^5 }
  FeMul(O, T0, Z11);                 { 2^255 - 21 }
End;

{ Q := X25519(N, P) ; adresses de 32 octets }
Procedure X25519(QA, NA, PA : LongInt);
Var E : Array[0..31] Of Byte;
    U, Xm, Zm, Xm1, Zm1, Xb, Zb, Xb1, Zb1, A0x, A0z, A1x, A1z, B0x, B0z, B1x, B1z,
    C1x, C1z, R, S, T, Uu, Xn, Zn, Xn1, Zn1 : TFe;
    J, Pos, Bit : LongInt;
Begin
  For J := 0 To 31 Do E[J] := RdB(NA + J);
  E[0] := E[0] And 248;
  E[31] := (E[31] And 127) Or 64;
  For J := 0 To 31 Do
  Begin
    U[J] := RdB(PA + J);
    Xm1[J] := U[J]; Zm1[J] := 0; Xm[J] := 0; Zm[J] := 0;
  End;
  U[31] := U[31] And 127; Xm1[31] := U[31];
  Zm1[0] := 1; Xm[0] := 1;
  For Pos := 254 DownTo 0 Do
  Begin
    Bit := (E[Pos Div 8] Shr (Pos And 7)) And 1;
    If Bit = 0 Then
    Begin
      Xb := Xm; Zb := Zm; Xb1 := Xm1; Zb1 := Zm1;
    End
    Else
    Begin
      Xb := Xm1; Zb := Zm1; Xb1 := Xm; Zb1 := Zm;
    End;
    FeAdd(A0x, Xb, Zb);
    FeSub(A0z, Xb, Zb);
    FeAdd(A1x, Xb1, Zb1);
    FeSub(A1z, Xb1, Zb1);
    FeSq(B0x, A0x);
    FeSq(B0z, A0z);
    FeMul(B1x, A1x, A0z);
    FeMul(B1z, A1z, A0x);
    FeAdd(C1x, B1x, B1z);
    FeSub(C1z, B1x, B1z);
    FeSq(R, C1z);
    FeSub(S, B0x, B0z);
    FeMul121665(T, S);
    FeAdd(Uu, T, B0x);
    FeMul(Xn, B0x, B0z);
    FeMul(Zn, S, Uu);
    FeSq(Xn1, C1x);
    FeMul(Zn1, R, U);
    If Bit = 0 Then
    Begin
      Xm := Xn; Zm := Zn; Xm1 := Xn1; Zm1 := Zn1;
    End
    Else
    Begin
      Xm := Xn1; Zm := Zn1; Xm1 := Xn; Zm1 := Zn;
    End;
  End;
  FeInv(T, Zm);
  FeMul(R, Xm, T);
  FeFreeze(R);
  For J := 0 To 31 Do WrB(QA + J, R[J]);
End;

{ ==================================================================== }
{ Nombres aleatoires                                                    }
{ ==================================================================== }

Procedure RandStir;
Var V, I : LongInt;
Begin
  ShaInit(4);
  ShaUpd(4, LongInt(@RPool), 32);
  For I := 1 To 4 Do
  Begin
    V := Rdtsc;
    ShaByte(4, V); ShaByte(4, Sr(V, 8)); ShaByte(4, Sr(V, 16)); ShaByte(4, Sr(V, 24));
  End;
  V := Ticks;
  ShaByte(4, V); ShaByte(4, Sr(V, 8)); ShaByte(4, Sr(V, 16)); ShaByte(4, Sr(V, 24));
  Inc(RCnt);
  ShaByte(4, RCnt); ShaByte(4, Sr(RCnt, 8));
  ShT[4] := ShT[4] + 26;
  ShaFinal(4, LongInt(@RPool));
End;

Procedure RandFill(A, N : LongInt);
Var K, I, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    RandStir;
    ShaInit(4);
    ShaUpd(4, LongInt(@RPool), 32);
    ShaByte(4, $5A); ShT[4] := ShT[4] + 1;
    ShaFinal(4, LongInt(@RTmp));
    M := N - K;
    If M > 32 Then M := 32;
    For I := 0 To M - 1 Do WrB(A + K + I, RTmp[I]);
    K := K + 32;
  End;
End;

{ ==================================================================== }
{ Enregistrements TLS                                                   }
{ ==================================================================== }

Procedure Fail(S : String);
Begin
  If TErr = '' Then TErr := S;
  TState := 0;
End;

Function SendAll(A, N : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  SendAll := False;
  K := 0;
  While K < N Do
  Begin
    R := NetSend(TSock, A + K, N - K);
    If R <= 0 Then
    Begin
      Fail('Envoi impossible (connexion fermee).');
      Exit;
    End;
    K := K + R;
  End;
  SendAll := True;
End;

{ nombre a usage unique : IV xor numero de sequence (TLS 1.3) ou sel
  et numero explicite (TLS 1.2) }
Procedure MakeNonce(D : LongInt);
Var I, S : LongInt;
Begin
  S := GSeq[D];
  If TVer = $0304 Then
  Begin
    For I := 0 To 11 Do GNonce[I] := GIv[D * 12 + I];
    GNonce[8] := GNonce[8] Xor Sr(S, 24);
    GNonce[9] := GNonce[9] Xor (Sr(S, 16) And 255);
    GNonce[10] := GNonce[10] Xor (Sr(S, 8) And 255);
    GNonce[11] := GNonce[11] Xor (S And 255);
  End
  Else
  Begin
    For I := 0 To 3 Do GNonce[I] := GIv[D * 12 + I];
    For I := 4 To 7 Do GNonce[I] := 0;
    GNonce[8] := Sr(S, 24); GNonce[9] := Sr(S, 16) And 255; GNonce[10] := Sr(S, 8) And 255; GNonce[11] := S And 255;
  End;
End;

{ un enregistrement de type Typ (donnees : N octets en A, N <= 16384) }
Function SendRec(Typ, A, N : LongInt) : Boolean;
Var L : LongInt;
Begin
  SendRec := False;
  If Not WEnc Then
  Begin
    TxB[0] := Typ; TxB[1] := 3; TxB[2] := 3;
    If RecV1 Then TxB[2] := 1;
    TxB[3] := N Shr 8; TxB[4] := N And 255;
    MoveB(A, LongInt(@TxB) + 5, N);
    SendRec := SendAll(LongInt(@TxB), N + 5);
    Exit;
  End;
  MakeNonce(0);
  If TVer = $0304 Then
  Begin
    { TLSInnerPlaintext : donnees, type ; enregistrement application_data }
    MoveB(A, LongInt(@TxB) + 5, N);
    TxB[5 + N] := Typ;
    L := N + 1 + 16;
    TxB[0] := 23; TxB[1] := 3; TxB[2] := 3; TxB[3] := L Shr 8; TxB[4] := L And 255;
    GcmRun(0, LongInt(@TxB), 5, LongInt(@TxB) + 5, N + 1, LongInt(@TxB) + 5, LongInt(@TxB) + 5 + N + 1, False);
  End
  Else
  Begin
    { nonce explicite (8 octets) | chiffre | etiquette ; AAD : sequence,
      type, version, longueur }
    L := 8 + N + 16;
    TxB[0] := Typ; TxB[1] := 3; TxB[2] := 3; TxB[3] := L Shr 8; TxB[4] := L And 255;
    MoveB(LongInt(@GNonce) + 4, LongInt(@TxB) + 5, 8);
    MoveB(A, LongInt(@TxB) + 13, N);
    MoveB(LongInt(@GNonce) + 4, LongInt(@GAad), 8);
    GAad[8] := Typ; GAad[9] := 3; GAad[10] := 3; GAad[11] := N Shr 8; GAad[12] := N And 255;
    GcmRun(0, LongInt(@GAad), 13, LongInt(@TxB) + 13, N, LongInt(@TxB) + 13, LongInt(@TxB) + 13 + N, False);
  End;
  Inc(GSeq[0]);
  SendRec := SendAll(LongInt(@TxB), L + 5);
End;

{ avoir au moins Need octets dans NetB }
Function NetFill(Need : LongInt) : Boolean;
Var R : LongInt;
Begin
  NetFill := False;
  If NetN - NetP >= Need Then
  Begin
    NetFill := True;
    Exit;
  End;
  If NetP > 0 Then
  Begin
    MoveB(LongInt(@NetB) + NetP, LongInt(@NetB), NetN - NetP);
    NetN := NetN - NetP; NetP := 0;
  End;
  While NetN < Need Do
  Begin
    R := NetRecv(TSock, LongInt(@NetB) + NetN, NETCAP - NetN);
    If R <= 0 Then Exit;
    NetN := NetN + R;
  End;
  NetFill := True;
End;

{ lire un enregistrement : texte clair en PlB[0..Len-1], Typ (type
  interieur en TLS 1.3) ; faux a la fin de la connexion ou en cas
  d'erreur (TErr) }
Function ReadRec(Var Typ, Len : LongInt) : Boolean;
Var L, I, T : LongInt;
Begin
  ReadRec := False;
  Repeat
    If Not NetFill(5) Then
    Begin
      TEof := True;
      Exit;
    End;
    T := NetB[NetP];
    L := (NetB[NetP + 3] Shl 8) Or NetB[NetP + 4];
    If (L > RECMAX) Or (T < 20) Or (T > 24) Then
    Begin
      Fail('Enregistrement TLS non valable (type ' + Chr(48 + T Div 10) + Chr(48 + T Mod 10) + ').');
      Exit;
    End;
    If Not NetFill(5 + L) Then
    Begin
      TEof := True;
      Fail('Connexion fermee au milieu d''un enregistrement TLS.');
      Exit;
    End;
    For I := 0 To 4 Do GAad[I] := NetB[NetP + I];
    MoveB(LongInt(@NetB) + NetP + 5, LongInt(@RecB), L);
    NetP := NetP + 5 + L;
    { TLS 1.3 : ChangeCipherSpec de compatibilite ignore }
  Until Not ((T = 20) And (TVer = $0304));
  If (T = 20) Or Not REnc Then
  Begin
    MoveB(LongInt(@RecB), LongInt(@PlB), L);
    Typ := T; Len := L;
    ReadRec := True;
    Exit;
  End;
  MakeNonce(1);
  If TVer = $0304 Then
  Begin
    If (T <> 23) Or (L < 17) Then
    Begin
      Fail('Enregistrement TLS 1.3 non chiffre recu.');
      Exit;
    End;
    If Not GcmRun(1, LongInt(@GAad), 5, LongInt(@RecB), L - 16, LongInt(@PlB), LongInt(@RecB) + L - 16, True) Then
    Begin
      Fail('Enregistrement TLS altere (etiquette GCM incorrecte).');
      Exit;
    End;
    I := L - 17;
    While (I >= 0) And (PlB[I] = 0) Do Dec(I);
    If I < 0 Then
    Begin
      Fail('Enregistrement TLS 1.3 sans type.');
      Exit;
    End;
    Typ := PlB[I]; Len := I;
  End
  Else
  Begin
    If L < 24 Then
    Begin
      Fail('Enregistrement TLS 1.2 trop court.');
      Exit;
    End;
    For I := 0 To 7 Do GNonce[4 + I] := RecB[I];
    For I := 0 To 3 Do GAad[I] := 0;
    I := GSeq[1];
    GAad[4] := Sr(I, 24); GAad[5] := Sr(I, 16) And 255; GAad[6] := Sr(I, 8) And 255; GAad[7] := I And 255;
    GAad[8] := T; GAad[9] := 3; GAad[10] := 3;
    GAad[11] := (L - 24) Shr 8; GAad[12] := (L - 24) And 255;
    If Not GcmRun(1, LongInt(@GAad), 13, LongInt(@RecB) + 8, L - 24, LongInt(@PlB), LongInt(@RecB) + L - 16, True) Then
    Begin
      Fail('Enregistrement TLS altere (etiquette GCM incorrecte).');
      Exit;
    End;
    Typ := T; Len := L - 24;
  End;
  Inc(GSeq[1]);
  ReadRec := True;
End;

Function AlertText(D : LongInt) : String;
Var S : String;
Begin
  Case D Of
    0 : S := 'close_notify';
    10 : S := 'unexpected_message';
    20 : S := 'bad_record_mac';
    40 : S := 'handshake_failure';
    42 : S := 'bad_certificate';
    47 : S := 'illegal_parameter';
    50 : S := 'decode_error';
    51 : S := 'decrypt_error';
    70 : S := 'protocol_version';
    71 : S := 'insufficient_security';
    80 : S := 'internal_error';
    109 : S := 'missing_extension';
    110 : S := 'unsupported_extension';
    112 : S := 'unrecognized_name';
  Else
    S := '';
  End;
  If S = '' Then S := 'code ' + Chr(48 + (D Div 100) Mod 10) + Chr(48 + (D Div 10) Mod 10) + Chr(48 + D Mod 10);
  AlertText := S;
End;

{ message de la poignee de main suivant : type en HsB[0], longueur en
  HsB[1..3], corps en HsB[4..] }
Function HsNext(Var MT, BLen : LongInt) : Boolean;
Var Typ, Len : LongInt;
Begin
  HsNext := False;
  While (HsN < 4) Or (HsN < 4 + ((HsB[1] Shl 16) Or (HsB[2] Shl 8) Or HsB[3])) Do
  Begin
    If Not ReadRec(Typ, Len) Then
    Begin
      If TErr = '' Then Fail('Le serveur a ferme la connexion pendant la poignee de main TLS.');
      Exit;
    End;
    If Typ = 21 Then
    Begin
      If Len >= 2 Then Fail('Le serveur refuse la connexion TLS (alerte ' + AlertText(PlB[1]) + ').')
      Else Fail('Alerte TLS du serveur.');
      Exit;
    End;
    If Typ = 20 Then
    Begin
      { TLS 1.2 : ChangeCipherSpec du serveur, la suite est chiffree }
      REnc := True;
      GSeq[1] := 0;
    End
    Else If Typ = 22 Then
    Begin
      If HsN + Len > HSCAP Then
      Begin
        Fail('Message de poignee de main TLS trop grand.');
        Exit;
      End;
      MoveB(LongInt(@PlB), LongInt(@HsB) + HsN, Len);
      HsN := HsN + Len;
    End
    Else
    Begin
      Fail('Message inattendu pendant la poignee de main TLS.');
      Exit;
    End;
  End;
  MT := HsB[0];
  BLen := (HsB[1] Shl 16) Or (HsB[2] Shl 8) Or HsB[3];
  HsNext := True;
End;

{ retirer le message courant (et l'ajouter a la transcription) }
Procedure HsDone(Trans : Boolean);
Var L : LongInt;
Begin
  L := 4 + ((HsB[1] Shl 16) Or (HsB[2] Shl 8) Or HsB[3]);
  If Trans Then ShaUpd(0, LongInt(@HsB), L);
  MoveB(LongInt(@HsB) + L, LongInt(@HsB), HsN - L);
  HsN := HsN - L;
End;

{ envoyer un message de la poignee de main (HsOut, N octets avec en-tete) }
Function SendHs(N : LongInt) : Boolean;
Begin
  ShaUpd(0, LongInt(@HsOut), N);
  SendHs := SendRec(22, LongInt(@HsOut), N);
End;

{ ==================================================================== }
{ Poignee de main                                                       }
{ ==================================================================== }

Procedure Put2(Var N : LongInt; V : LongInt);
Begin
  HsOut[N] := Sr(V, 8) And 255; HsOut[N + 1] := V And 255;
  N := N + 2;
End;

Procedure Put1(Var N : LongInt; V : LongInt);
Begin
  HsOut[N] := V And 255;
  Inc(N);
End;

Function IsIpLiteral(S : String) : Boolean;
Var I : LongInt; Ok : Boolean;
Begin
  Ok := Length(S) > 0;
  For I := 1 To Length(S) Do
    If Not (((S[I] >= '0') And (S[I] <= '9')) Or (S[I] = '.') Or (S[I] = ':')) Then Ok := False;
  IsIpLiteral := Ok;
End;

{ ECDHE P-256 / P-384 du client (plus loin, apres l'arithmetique des
  courbes de la partie serveur) }
Function EcdhKeyGen(Grp : LongInt) : Boolean; Forward;
Function EcdhShared(Grp : LongInt) : Boolean; Forward;

{ ClientHello ; key_share : X25519 (premier ClientHello) ou, apres un
  HelloRetryRequest, la cle du groupe demande (TGroup) et le cookie }
Function SendClientHello : Boolean;
Var N, E, L, I, LP : LongInt;
Begin
  N := 0;
  Put1(N, 1); Put1(N, 0); Put2(N, 0);          { type, longueur (plus loin) }
  Put2(N, $0303);
  For I := 0 To 31 Do Put1(N, CRand[I]);
  Put1(N, 32);
  For I := 0 To 31 Do Put1(N, SessId[I]);
  Put2(N, 6); Put2(N, $1301); Put2(N, $C02F); Put2(N, $C02B);
  Put1(N, 1); Put1(N, 0);
  LP := N; Put2(N, 0);                         { longueur des extensions }
  E := N;
  If (SniName <> '') And Not IsIpLiteral(SniName) Then
  Begin
    L := Length(SniName);
    Put2(N, 0); Put2(N, L + 5); Put2(N, L + 3); Put1(N, 0); Put2(N, L);
    For I := 1 To L Do Put1(N, Ord(SniName[I]));
  End;
  { groupes : X25519 (cle du premier ClientHello), puis P-256 et P-384
    (2026, demande 375 : echange de cles apres un HelloRetryRequest ou en
    TLS 1.2 ; aussi les certificats ECDSA des serveurs TLS 1.2) }
  Put2(N, $000A); Put2(N, 8); Put2(N, 6); Put2(N, $001D); Put2(N, $0017); Put2(N, $0018);
  Put2(N, $000B); Put2(N, 2); Put1(N, 1); Put1(N, 0);
  Put2(N, $000D); Put2(N, 20); Put2(N, 18);
  Put2(N, $0403); Put2(N, $0804); Put2(N, $0401); Put2(N, $0503); Put2(N, $0805);
  Put2(N, $0501); Put2(N, $0806); Put2(N, $0601); Put2(N, $0201);
  Put2(N, $002B); Put2(N, 5); Put1(N, 4); Put2(N, $0304); Put2(N, $0303);
  If TGroup = $001D Then
  Begin
    Put2(N, $0033); Put2(N, 38); Put2(N, 36); Put2(N, $001D); Put2(N, 32);
    For I := 0 To 31 Do Put1(N, XPub[I]);
  End
  Else
  Begin
    Put2(N, $0033); Put2(N, EPubLen + 6); Put2(N, EPubLen + 4); Put2(N, TGroup); Put2(N, EPubLen);
    For I := 0 To EPubLen - 1 Do Put1(N, EPub[I]);
  End;
  If HCookieN > 0 Then
  Begin
    Put2(N, $002C); Put2(N, HCookieN);
    For I := 0 To HCookieN - 1 Do Put1(N, HCookie[I]);
  End;
  Put2(N, $002D); Put2(N, 2); Put1(N, 1); Put1(N, 1);
  Put2(N, $FF01); Put2(N, 1); Put1(N, 0);
  L := N - E;
  HsOut[LP] := L Shr 8; HsOut[LP + 1] := L And 255;
  L := N - 4;
  HsOut[1] := Sr(L, 16) And 255; HsOut[2] := Sr(L, 8) And 255; HsOut[3] := L And 255;
  SendClientHello := SendHs(N);
End;

{ cle et IV de trafic TLS 1.3 du secret en Sec + Off pour la direction D }
Procedure Keys13(D, Off : LongInt);
Begin
  ExpandLabel(LongInt(@Sec) + Off, 'key', 0, 0, LongInt(@KBuf), 16);
  ExpandLabel(LongInt(@Sec) + Off, 'iv', 0, 0, LongInt(@KBuf) + 16, 12);
  GcmInit(D, LongInt(@KBuf));
  MoveB(LongInt(@KBuf) + 16, LongInt(@GIv) + D * 12, 12);
  GSeq[D] := 0;
End;

{ Finished : HMAC(cle de fin du secret Off, condensat de la transcription) }
Procedure FinishedMac(Off : LongInt);
Begin
  ExpandLabel(LongInt(@Sec) + Off, 'finished', 0, 0, LongInt(@KBuf), 32);
  TransHash(LongInt(@THash));
  Hmac(LongInt(@KBuf), 32, LongInt(@THash), 32, LongInt(@TVd));
End;

Function Handshake13 : Boolean;
Var MT, BL, I : LongInt;
Begin
  Handshake13 := False;
  { secret partage et programme des cles }
  If TGroup = $001D Then
  Begin
    X25519(LongInt(@XShared), LongInt(@XPriv), LongInt(@XPeer));
    XShLen := 32;
    I := 0;
    For MT := 0 To 31 Do I := I Or XShared[MT];
    If I = 0 Then
    Begin
      Fail('Cle X25519 du serveur non valable.');
      Exit;
    End;
  End
  Else If Not EcdhShared(TGroup) Then Exit;
  { secret precoce = HKDF-Extract(0, 0) }
  Hmac(LongInt(@Zero32), 32, LongInt(@Zero32), 32, LongInt(@Sec) + SC_HS);
  ShaInit(5); ShaFinal(5, LongInt(@Sec) + SC_EMPTY);
  ExpandLabel(LongInt(@Sec) + SC_HS, 'derived', LongInt(@Sec) + SC_EMPTY, 32, LongInt(@KBuf), 32);
  Hmac(LongInt(@KBuf), 32, LongInt(@XShared), XShLen, LongInt(@Sec) + SC_HS);
  TransHash(LongInt(@THash));
  ExpandLabel(LongInt(@Sec) + SC_HS, 'c hs traffic', LongInt(@THash), 32, LongInt(@Sec) + SC_CHS, 32);
  ExpandLabel(LongInt(@Sec) + SC_HS, 's hs traffic', LongInt(@THash), 32, LongInt(@Sec) + SC_SHS, 32);
  ExpandLabel(LongInt(@Sec) + SC_HS, 'derived', LongInt(@Sec) + SC_EMPTY, 32, LongInt(@KBuf), 32);
  Hmac(LongInt(@KBuf), 32, LongInt(@Zero32), 32, LongInt(@Sec) + SC_MS);
  Keys13(0, SC_CHS);
  Keys13(1, SC_SHS);
  REnc := True;
  { EncryptedExtensions, CertificateRequest, Certificate,
    CertificateVerify, Finished }
  Repeat
    If Not HsNext(MT, BL) Then Exit;
    If MT = 20 Then
    Begin
      FinishedMac(SC_SHS);
      If (BL <> 32) Or Not SameB(LongInt(@TVd), LongInt(@HsB) + 4, 32) Then
      Begin
        Fail('Message Finished du serveur incorrect.');
        Exit;
      End;
    End
    Else If MT = 13 Then CertReq := True
    Else If Not ((MT = 8) Or (MT = 11) Or (MT = 15)) Then
    Begin
      Fail('Message de poignee de main TLS 1.3 inattendu.');
      Exit;
    End;
    HsDone(True);
  Until MT = 20;
  { secrets de trafic : transcription jusqu'au Finished du serveur }
  TransHash(LongInt(@THash));
  ExpandLabel(LongInt(@Sec) + SC_MS, 'c ap traffic', LongInt(@THash), 32, LongInt(@Sec) + SC_CAP, 32);
  ExpandLabel(LongInt(@Sec) + SC_MS, 's ap traffic', LongInt(@THash), 32, LongInt(@Sec) + SC_SAP, 32);
  { ChangeCipherSpec de compatibilite, puis Certificate vide si demande,
    puis Finished du client }
  HsOut[0] := 1;
  If Not SendRec(20, LongInt(@HsOut), 1) Then Exit;
  WEnc := True;
  If CertReq Then
  Begin
    HsOut[0] := 11; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 4;
    HsOut[4] := 0; HsOut[5] := 0; HsOut[6] := 0; HsOut[7] := 0;
    If Not SendHs(8) Then Exit;
  End;
  FinishedMac(SC_CHS);
  HsOut[0] := 20; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 32;
  MoveB(LongInt(@TVd), LongInt(@HsOut) + 4, 32);
  If Not SendHs(36) Then Exit;
  Keys13(0, SC_CAP);
  Keys13(1, SC_SAP);
  Handshake13 := True;
End;

Function Handshake12 : Boolean;
Var MT, BL, I : LongInt; Have : Boolean;
Begin
  Handshake12 := False;
  Have := False;
  Repeat
    If Not HsNext(MT, BL) Then Exit;
    If MT = 12 Then
    Begin
      { ServerKeyExchange ECDHE : courbe nommee X25519, secp256r1 ou
        secp384r1 (point non compresse) }
      I := (HsB[5] Shl 8) Or HsB[6];
      If (HsB[4] <> 3) Or Not (((I = $001D) And (HsB[7] = 32)) Or ((I = $0017) And (HsB[7] = 65))
        Or ((I = $0018) And (HsB[7] = 97))) Then
      Begin
        Fail('Le serveur TLS 1.2 n''utilise ni X25519, ni secp256r1, ni secp384r1.');
        Exit;
      End;
      TGroup := I;
      XPeerLen := HsB[7];
      MoveB(LongInt(@HsB) + 8, LongInt(@XPeer), XPeerLen);
      Have := True;
    End
    Else If MT = 13 Then CertReq := True
    Else If Not ((MT = 11) Or (MT = 14) Or (MT = 22)) Then
    Begin
      Fail('Message de poignee de main TLS 1.2 inattendu.');
      Exit;
    End;
    HsDone(True);
  Until MT = 14;
  If Not Have Then
  Begin
    Fail('Echange de cles TLS 1.2 absent (ServerKeyExchange).');
    Exit;
  End;
  If CertReq Then
  Begin
    HsOut[0] := 11; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 3;
    HsOut[4] := 0; HsOut[5] := 0; HsOut[6] := 0;
    If Not SendHs(7) Then Exit;
  End;
  If TGroup = $001D Then
  Begin
    HsOut[0] := 16; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 33; HsOut[4] := 32;
    MoveB(LongInt(@XPub), LongInt(@HsOut) + 5, 32);
    If Not SendHs(37) Then Exit;
    X25519(LongInt(@XShared), LongInt(@XPriv), LongInt(@XPeer));
    XShLen := 32;
  End
  Else
  Begin
    If Not EcdhKeyGen(TGroup) Then
    Begin
      Fail('Cle ECDHE du client impossible a creer.');
      Exit;
    End;
    HsOut[0] := 16; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := EPubLen + 1; HsOut[4] := EPubLen;
    MoveB(LongInt(@EPub), LongInt(@HsOut) + 5, EPubLen);
    If Not SendHs(EPubLen + 5) Then Exit;
    If Not EcdhShared(TGroup) Then Exit;
  End;
  { secret maitre et bloc de cles }
  MoveB(LongInt(@CRand), LongInt(@KBuf), 32);
  MoveB(LongInt(@SRand), LongInt(@KBuf) + 32, 32);
  Prf(LongInt(@XShared), XShLen, 'master secret', LongInt(@KBuf), 64, LongInt(@Sec) + SC_MS, 48);
  MoveB(LongInt(@SRand), LongInt(@KBuf), 32);
  MoveB(LongInt(@CRand), LongInt(@KBuf) + 32, 32);
  Prf(LongInt(@Sec) + SC_MS, 48, 'key expansion', LongInt(@KBuf), 64, LongInt(@Sec) + SC_CAP, 40);
  GcmInit(0, LongInt(@Sec) + SC_CAP);
  GcmInit(1, LongInt(@Sec) + SC_CAP + 16);
  MoveB(LongInt(@Sec) + SC_CAP + 32, LongInt(@GIv), 4);
  MoveB(LongInt(@Sec) + SC_CAP + 36, LongInt(@GIv) + 12, 4);
  GSeq[0] := 0; GSeq[1] := 0;
  HsOut[0] := 1;
  If Not SendRec(20, LongInt(@HsOut), 1) Then Exit;
  WEnc := True;
  TransHash(LongInt(@THash));
  HsOut[0] := 20; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 12;
  Prf(LongInt(@Sec) + SC_MS, 48, 'client finished', LongInt(@THash), 32, LongInt(@HsOut) + 4, 12);
  If Not SendHs(16) Then Exit;
  { ChangeCipherSpec (HsNext) puis Finished du serveur }
  If Not HsNext(MT, BL) Then Exit;
  If Not REnc Then
  Begin
    Fail('ChangeCipherSpec du serveur absent.');
    Exit;
  End;
  TransHash(LongInt(@THash));
  Prf(LongInt(@Sec) + SC_MS, 48, 'server finished', LongInt(@THash), 32, LongInt(@TVd), 12);
  If (MT <> 20) Or (BL <> 12) Or Not SameB(LongInt(@TVd), LongInt(@HsB) + 4, 12) Then
  Begin
    Fail('Message Finished du serveur incorrect.');
    Exit;
  End;
  HsDone(True);
  I := 0;
  Handshake12 := True;
End;

{ nom d'un groupe (messages d'erreur) }
Function GroupName(G : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  Case G Of
    $001D : GroupName := 'X25519';
    $001E : GroupName := 'X448';
    $0017 : GroupName := 'secp256r1';
    $0018 : GroupName := 'secp384r1';
    $0019 : GroupName := 'secp521r1';
    $11EC : GroupName := 'X25519MLKEM768';
  Else
    GroupName := Hx[Sr(G, 12) And 15 + 1] + Hx[Sr(G, 8) And 15 + 1] + Hx[Sr(G, 4) And 15 + 1] + Hx[G And 15 + 1] + 'h';
  End;
End;

Function TlsHandshake(Sock : LongInt; Host : String) : Boolean;
Var MT, BL, P, E, X, XL, I, SidL, Grp : LongInt; IsHrr, HrrDone : Boolean;
Begin
  TlsHandshake := False;
  TSock := Sock; TVer := 0; TSuite := 0; TState := 0; TErr := '';
  WEnc := False; REnc := False; CertReq := False; TEof := False;
  NetP := 0; NetN := 0; PlP := 0; PlN := 0; HsN := 0;
  GSeq[0] := 0; GSeq[1] := 0;
  For I := 0 To 31 Do Zero32[I] := 0;
  SniName := Host;
  TGroup := $001D; HCookieN := 0; EPubLen := 0; XPeerLen := 0; XShLen := 0;
  HrrDone := False;
  RandFill(LongInt(@CRand), 32);
  RandFill(LongInt(@SessId), 32);
  RandFill(LongInt(@XPriv), 32);
  For I := 0 To 31 Do RTmp[I] := 0;
  RTmp[0] := 9;
  X25519(LongInt(@XPub), LongInt(@XPriv), LongInt(@RTmp));
  ShaInit(0);
  RecV1 := True;
  If Not SendClientHello Then Exit;
  RecV1 := False;
  { ServerHello, ou HelloRetryRequest (RFC 8446, 4.1.4 : ServerHello dont
    le nombre aleatoire vaut SHA-256("HelloRetryRequest")) : le serveur
    veut une cle d'un autre groupe (github.com : secp256r1) ; une seule
    fois }
  Repeat
    If Not HsNext(MT, BL) Then Exit;
    If (MT <> 2) Or (BL < 38) Then
    Begin
      Fail('Reponse du serveur TLS non valable (ServerHello attendu).');
      Exit;
    End;
    MoveB(LongInt(@HsB) + 6, LongInt(@SRand), 32);
    IsHrr := SameB(LongInt(@SRand), LongInt(@HrrRand), 32);
    TVer := (HsB[4] Shl 8) Or HsB[5];
    SidL := HsB[38];
    P := 39 + SidL;
    TSuite := (HsB[P] Shl 8) Or HsB[P + 1];
    P := P + 3;
    E := 4 + BL;
    XL := 0;
    Grp := -1;
    If P + 2 <= E Then
    Begin
      P := P + 2;
      While P + 4 <= E Do
      Begin
        X := (HsB[P] Shl 8) Or HsB[P + 1];
        XL := (HsB[P + 2] Shl 8) Or HsB[P + 3];
        If P + 4 + XL > E Then
        Begin
          Fail('Extension du ServerHello tronquee.');
          Exit;
        End;
        If (X = $002B) And (XL = 2) Then TVer := (HsB[P + 4] Shl 8) Or HsB[P + 5]
        Else If (X = $0033) And IsHrr Then
        Begin
          { HelloRetryRequest : le groupe demande seulement }
          If XL = 2 Then Grp := (HsB[P + 4] Shl 8) Or HsB[P + 5];
        End
        Else If (X = $002C) And IsHrr Then
        Begin
          If XL > 512 Then
          Begin
            Fail('Cookie du HelloRetryRequest trop grand.');
            Exit;
          End;
          MoveB(LongInt(@HsB) + P + 4, LongInt(@HCookie), XL);
          HCookieN := XL;
        End
        Else If X = $0033 Then
        Begin
          Grp := (HsB[P + 4] Shl 8) Or HsB[P + 5];
          XPeerLen := (HsB[P + 6] Shl 8) Or HsB[P + 7];
          If Grp <> TGroup Then
          Begin
            Fail('Le serveur TLS a choisi le groupe ' + GroupName(Grp) + ' au lieu de ' + GroupName(TGroup) + '.');
            Exit;
          End;
          If (XL <> XPeerLen + 4) Or ((TGroup = $001D) And (XPeerLen <> 32))
            Or ((TGroup <> $001D) And (XPeerLen <> EPubLen)) Then
          Begin
            Fail('Cle ' + GroupName(Grp) + ' du serveur non valable (longueur).');
            Exit;
          End;
          MoveB(LongInt(@HsB) + P + 8, LongInt(@XPeer), XPeerLen);
        End;
        P := P + 4 + XL;
      End;
    End;
    If IsHrr Then
    Begin
      If HrrDone Then
      Begin
        Fail('Le serveur TLS envoie un deuxieme HelloRetryRequest.');
        Exit;
      End;
      If TVer <> $0304 Then
      Begin
        Fail('HelloRetryRequest sans TLS 1.3.');
        Exit;
      End;
      If TSuite <> $1301 Then
      Begin
        Fail('Suite TLS 1.3 non prise en charge (HelloRetryRequest).');
        Exit;
      End;
      { sans key_share, le serveur ne demande que le cookie : meme cle }
      If (Grp = -1) And (HCookieN = 0) Then
      Begin
        Fail('HelloRetryRequest sans groupe ni cookie.');
        Exit;
      End;
      If Grp = $001D Then
      Begin
        Fail('Le serveur TLS redemande une cle X25519 (HelloRetryRequest non valable).');
        Exit;
      End;
      If (Grp <> -1) And (Grp <> $0017) And (Grp <> $0018) Then
      Begin
        Fail('Le serveur TLS demande le groupe ' + GroupName(Grp) + ' (HelloRetryRequest) : TLS32 ne connait que X25519, secp256r1 et secp384r1.');
        Exit;
      End;
      { transcription : ClientHello1 remplace par message_hash (254,
        00 00 20, SHA-256(ClientHello1)) (RFC 8446, 4.4.1), puis le
        HelloRetryRequest et le deuxieme ClientHello }
      TransHash(LongInt(@THash));
      ShaInit(0);
      RTmp[0] := 254; RTmp[1] := 0; RTmp[2] := 0; RTmp[3] := 32;
      MoveB(LongInt(@THash), LongInt(@RTmp) + 4, 32);
      ShaUpd(0, LongInt(@RTmp), 36);
      HsDone(True);
      If Grp <> -1 Then
      Begin
        TGroup := Grp;
        If Not EcdhKeyGen(TGroup) Then
        Begin
          Fail('Cle ' + GroupName(TGroup) + ' du client impossible a creer.');
          Exit;
        End;
      End;
      HrrDone := True;
      { les ChangeCipherSpec de compatibilite du serveur sont ignores
        (ReadRec, TLS 1.3) }
      If Not SendClientHello Then Exit;
    End;
  Until Not IsHrr;
  If (TVer = $0304) And (XPeerLen = 0) Then
  Begin
    Fail('ServerHello TLS 1.3 sans cle (key_share).');
    Exit;
  End;
  HsDone(True);
  If TVer = $0304 Then
  Begin
    If TSuite <> $1301 Then
    Begin
      Fail('Suite TLS 1.3 non prise en charge.');
      Exit;
    End;
    If Not Handshake13 Then Exit;
  End
  Else If TVer = $0303 Then
  Begin
    If (TSuite <> $C02F) And (TSuite <> $C02B) Then
    Begin
      Fail('Suite TLS 1.2 non prise en charge par le serveur.');
      Exit;
    End;
    If Not Handshake12 Then Exit;
  End
  Else
  Begin
    Fail('Version de TLS non prise en charge (TLS 1.2 ou 1.3 requis).');
    Exit;
  End;
  TState := 1;
  TlsHandshake := True;
End;

{ donnees de l'application ; 0 : fin ; -1 : erreur }
Function TlsRead(A, N : LongInt) : LongInt;
Var Typ, Len, M, K : LongInt;
Begin
  TlsRead := -1;
  If TState <> 1 Then
  Begin
    If TEof Then TlsRead := 0;
    Exit;
  End;
  While PlP >= PlN Do
  Begin
    PlP := 0; PlN := 0;
    If Not ReadRec(Typ, Len) Then
    Begin
      If TEof And (TErr = '') Then
      Begin
        TState := 2;
        TlsRead := 0;
      End;
      Exit;
    End;
    If Typ = 23 Then PlN := Len
    Else If Typ = 21 Then
    Begin
      If (Len >= 2) And (PlB[1] = 0) Then
      Begin
        TEof := True;
        TState := 2;
        TlsRead := 0;
      End
      Else If Len >= 2 Then Fail('Alerte TLS du serveur (' + AlertText(PlB[1]) + ').')
      Else Fail('Alerte TLS du serveur.');
      Exit;
    End
    Else If (Typ = 22) And (TVer = $0304) And (Len >= 4) And (PlB[0] = 24) Then
    Begin
      { KeyUpdate : nouveau secret de lecture ; repondre si demande }
      ExpandLabel(LongInt(@Sec) + SC_SAP, 'traffic upd', 0, 0, LongInt(@Sec) + SC_SAP, 32);
      Keys13(1, SC_SAP);
      If (Len >= 5) And (PlB[4] = 1) Then
      Begin
        HsOut[0] := 24; HsOut[1] := 0; HsOut[2] := 0; HsOut[3] := 1; HsOut[4] := 0;
        If Not SendRec(22, LongInt(@HsOut), 5) Then Exit;
        ExpandLabel(LongInt(@Sec) + SC_CAP, 'traffic upd', 0, 0, LongInt(@Sec) + SC_CAP, 32);
        Keys13(0, SC_CAP);
      End;
    End;
    { autres messages (NewSessionTicket...) ignores }
  End;
  M := PlN - PlP;
  If M > N Then M := N;
  For K := 0 To M - 1 Do WrB(A + K, PlB[PlP + K]);
  PlP := PlP + M;
  TlsRead := M;
End;

Function TlsWrite(A, N : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  TlsWrite := -1;
  If TState <> 1 Then Exit;
  K := 0;
  While K < N Do
  Begin
    M := N - K;
    If M > 16384 Then M := 16384;
    If Not SendRec(23, A + K, M) Then Exit;
    K := K + M;
  End;
  TlsWrite := N;
End;

Procedure TlsShut;
Begin
  If TState = 1 Then
  Begin
    HsOut[0] := 1; HsOut[1] := 0;
    SendRec(21, LongInt(@HsOut), 2);
  End;
  TState := 0;
End;

Procedure TlsInitTables;
Var I : LongInt;
Begin
  AesInitTables;
  For I := 0 To 31 Do RPool[I] := I;
  RCnt := 0;
  TState := 0; TErr := '';
End;

{ --- NOYAU TLS : fin --- }

{ --- SERVEUR TLS : debut (partage avec l'essai sur l'hote) --- }

{ ==================================================================== }
{ Serveur TLS 1.3 (TLSSRV*) : reprise de la partie serveur de WEBSRV    }
{ (P-256, ECDSA, certificats X.509 auto-signes, poignee de main du      }
{ serveur), avec un etat par connexion : jusqu'a NSRV connexions a la   }
{ fois, chacune avec ses tampons, sa transcription et ses deux cles     }
{ (emplacements GCM 2 + 2 * H et 3 + 2 * H). Les primitives (SHA-256,   }
{ HMAC, HKDF, AES-GCM, X25519, aleatoire) sont celles du client ci-     }
{ dessus ; le serveur n'utilise que des tampons a lui ou des tampons de }
{ travail que le client ne garde pas d'un appel a l'autre (contexte     }
{ SHA-256 6), de sorte qu'un navigateur (client) et un serveur Kestrel  }
{ peuvent utiliser la DLL en meme temps.                                }
{ ==================================================================== }

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TB32 = Array[0..31] Of Byte;
  TBuf = Record
    P : PBytes;
    Len, Cap : LongInt;
  End;

Const
  SRXCAP = 16384 + 512;    { tampon de reception (un enregistrement entier) }
  STRCAP = 12288;          { transcription de la poignee de main }
  NCERT = 4;               { certificats charges (un par serveur Kestrel) }
  CERTCAP = 4096;
  ARCAP = 65536;           { tampons DER (creation du certificat) }
  ARBLK = 2048;

Var
  SvUsed : Array[0..NSRV - 1] Of Boolean;
  SvSock, SvSt, SvRxN, SvPlA, SvPlN, SvTrN, SvAlert, SvTick, SvSlot : Array[0..NSRV - 1] Of LongInt;
  SvWrOn, SvRdOn : Array[0..NSRV - 1] Of Boolean;
  SvRx : Array[0..NSRV * SRXCAP - 1] Of Byte;
  SvTr : Array[0..NSRV * STRCAP - 1] Of Byte;
  SvSec : Array[0..NSRV * 160 - 1] Of Byte;  { HS 0, CHS 32, SHS 64, MS 96, CAP 128 }
  CertUsed : Array[0..NCERT - 1] Of Boolean;
  CertLen, CertTick : Array[0..NCERT - 1] Of LongInt;
  CertB : Array[0..NCERT * CERTCAP - 1] Of Byte;
  CertKey : Array[0..NCERT * 32 - 1] Of Byte;
  Arena : Array[0..ARCAP - 1] Of Byte;
  ArP : LongInt;
  SvBusy : Boolean;
  SvOut : Array[0..8191] Of Byte;
  SvOutN : LongInt;
  SvBd : Array[0..CERTCAP + 64] Of Byte;
  SvBdN : LongInt;
  SvTx : Array[0..16384 + 63] Of Byte;
  SvHash, SvH2, SvFk, SvVd, SvPriv, SvPub, SvPeer, SvShared, SvZero, SvDer, SvEmpty, SvSr, SvSs, SvCvH : TB32;
  SvTbs : Array[0..159] Of Byte;
  SvSeed : Array[0..95] Of Byte;
  SigTmp : Array[0..79] Of Byte;
  SvSerial : Array[0..7] Of Byte;
  SvK : Array[0..31] Of Byte;
  SvNow : LongInt;

Function SvG16(P : PBytes; O : LongInt) : LongInt;
Begin
  SvG16 := (P^[O] Shl 8) Or P^[O + 1];
End;

Function SvG24(P : PBytes; O : LongInt) : LongInt;
Begin
  SvG24 := (P^[O] Shl 16) Or (P^[O + 1] Shl 8) Or P^[O + 2];
End;

Function RxA(H : LongInt) : LongInt;
Begin
  RxA := LongInt(@SvRx[H * SRXCAP]);
End;

Function TrA(H : LongInt) : LongInt;
Begin
  TrA := LongInt(@SvTr[H * STRCAP]);
End;

Function SecA(H, Off : LongInt) : LongInt;
Begin
  SecA := LongInt(@SvSec[H * 160 + Off]);
End;

{ condensat SHA-256 de N octets (contexte 6) }
Procedure SvSha(P : PBytes; N : LongInt; Out_ : PBytes);
Var I : LongInt;
Begin
  ShaInit(6);
  If N > 0 Then ShaUpd(6, LongInt(P), N);
  ShaFinal(6, LongInt(@SvHash));
  For I := 0 To 31 Do Out_^[I] := SvHash[I];
End;

{ --- tampons DER : pris dans Arena, remise a zero a chaque appel --- }

Procedure BufInit(Var B : TBuf);
Begin
  B.Len := 0;
  If ArP + ARBLK <= ARCAP Then
  Begin
    B.P := PBytes(@Arena[ArP]);
    B.Cap := ARBLK;
    ArP := ArP + ARBLK;
  End
  Else
  Begin
    B.P := PBytes(@Arena[0]);
    B.Cap := 0;
  End;
End;

Procedure BufFree(Var B : TBuf);
Begin
  B.Len := 0;
End;

Procedure BufAddB(Var B : TBuf; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  If (N <= 0) Or (B.Len + N > B.Cap) Then Exit;
  For I := 0 To N - 1 Do B.P^[B.Len + I] := P^[I];
  B.Len := B.Len + N;
End;

Procedure BufAddC(Var B : TBuf; V : LongInt);
Begin
  If B.Len + 1 > B.Cap Then Exit;
  B.P^[B.Len] := V And 255;
  Inc(B.Len);
End;

{ ==================================================================== }
{ P-256 et P-384 : nombres en chiffres de 15 bits (produits sur 30 bits }
{ : pas de debordement des entiers de 32 bits), multiplication de        }
{ Montgomery generale (modules p et n) - repris de WEBSRV. Un module     }
{ utilise N chiffres : 18 (270 bits) pour P-256, comme avant, et 26      }
{ (390 bits) pour P-384 (2026, demande 375 : ECDHE du client) ; les      }
{ chiffres au-dela de N restent nuls.                                   }
{ ==================================================================== }

Const
  NL = 26;
  LM = $7FFF;

Type
  TBig = Array[0..NL - 1] Of LongInt;
  TMod = Record
    M, R2, One : TBig;
    MInv, N : LongInt;   { N : chiffres utilises (18 ou 26) }
  End;
  TPt = Record
    X, Y, Z : TBig;     { jacobiennes, domaine de Montgomery ; Z = 0 : infini }
  End;

Var
  ModP, ModN : TMod;     { courbe courante (EccInit : P-256, Ecc384Init : P-384) }
  GxM, GyM : TBig;
  BM : TBig;
  EccLen : LongInt;      { octets d'une coordonnee : 32 ou 48 }
  EccReady, Ecc384Ready : Boolean;
  EccB : Array[0..47] Of Byte;
  { parametres gardes des deux courbes (recopies dans la courbe courante) }
  C2P, C2N, C3P, C3N : TMod;
  C2Gx, C2Gy, C2B, C3Gx, C3Gy, C3B : TBig;

Procedure BigZero(Var A : TBig);
Var I : LongInt;
Begin
  For I := 0 To NL - 1 Do A[I] := 0;
End;

Function BigIsZero(Var A : TBig) : Boolean;
Var I, V : LongInt;
Begin
  V := 0;
  For I := 0 To NL - 1 Do V := V Or A[I];
  BigIsZero := V = 0;
End;

Function BigCmp(Var A, B : TBig) : LongInt;
Var I : LongInt;
Begin
  BigCmp := 0;
  For I := NL - 1 DownTo 0 Do
    If A[I] <> B[I] Then
    Begin
      If A[I] > B[I] Then BigCmp := 1 Else BigCmp := -1;
      Exit;
    End;
End;

Procedure BigSubIn(Var A, B : TBig);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To NL - 1 Do
  Begin
    V := A[I] - B[I] - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    A[I] := V;
  End;
End;

{ nombre de L octets (gros-boutiste, L <= 48) }
Procedure BigFromBytesN(Var A : TBig; P : PBytes; L : LongInt);
Var I, B : LongInt;
Begin
  BigZero(A);
  For I := 0 To L * 8 - 1 Do
  Begin
    B := (P^[L - 1 - (I Div 8)] Shr (I And 7)) And 1;
    If B <> 0 Then A[I Div 15] := A[I Div 15] Or (1 Shl (I Mod 15));
  End;
End;

Procedure BigToBytesN(Var A : TBig; P : PBytes; L : LongInt);
Var I : LongInt;
Begin
  For I := 0 To L - 1 Do P^[I] := 0;
  For I := 0 To L * 8 - 1 Do
    If ((A[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then
      P^[L - 1 - (I Div 8)] := P^[L - 1 - (I Div 8)] Or (1 Shl (I And 7));
End;

Procedure BigFromBytes(Var A : TBig; P : PBytes);
Begin
  BigFromBytesN(A, P, 32);
End;

Procedure BigToBytes(Var A : TBig; P : PBytes);
Begin
  BigToBytesN(A, P, 32);
End;

Procedure ModAdd(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To Md.N - 1 Do
  Begin
    V := A[I] + B[I] + C;
    R[I] := V And LM;
    C := V Shr 15;
  End;
  For I := Md.N To NL - 1 Do R[I] := 0;
  If BigCmp(R, Md.M) >= 0 Then BigSubIn(R, Md.M);
End;

Procedure ModSub(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To Md.N - 1 Do
  Begin
    V := A[I] - B[I] - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    R[I] := V;
  End;
  For I := Md.N To NL - 1 Do R[I] := 0;
  If C <> 0 Then
  Begin
    { A - B + M : la retenue qui sort du chiffre N - 1 se perd (modulo
      2^(15 N)), le resultat est exact }
    C := 0;
    For I := 0 To Md.N - 1 Do
    Begin
      V := R[I] + Md.M[I] + C;
      R[I] := V And LM;
      C := V Shr 15;
    End;
  End;
End;

{ R := A * B / 2^(15 N) mod M }
Procedure MontMul(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var T : Array[0..NL + 1] Of LongInt; I, J, S, C, M, K : LongInt; Q : TBig;
Begin
  K := Md.N;
  For I := 0 To K + 1 Do T[I] := 0;
  For I := 0 To K - 1 Do
  Begin
    C := 0;
    For J := 0 To K - 1 Do
    Begin
      S := T[J] + A[I] * B[J] + C;
      T[J] := S And LM;
      C := S Shr 15;
    End;
    S := T[K] + C;
    T[K] := S And LM;
    T[K + 1] := S Shr 15;
    M := (T[0] * Md.MInv) And LM;
    S := T[0] + M * Md.M[0];
    C := S Shr 15;
    For J := 1 To K - 1 Do
    Begin
      S := T[J] + M * Md.M[J] + C;
      T[J - 1] := S And LM;
      C := S Shr 15;
    End;
    S := T[K] + C;
    T[K - 1] := S And LM;
    C := S Shr 15;
    T[K] := T[K + 1] + C;
  End;
  BigZero(Q);
  For I := 0 To K - 1 Do Q[I] := T[I];
  { T < 2 M : une soustraction au plus (chiffre K garde s'il y a la
    place, sinon la retenue perdue est celle de 2^(15 N)) }
  If K < NL Then Q[K] := T[K];
  If (T[K] <> 0) Or (BigCmp(Q, Md.M) >= 0) Then BigSubIn(Q, Md.M);
  R := Q;
End;

{ module de L octets (gros-boutiste) : N chiffres, -1/M mod 2^15, 2^(15 N)
  et 2^(30 N) mod M }
Procedure ModSetupN(Var Md : TMod; P : PBytes; L : LongInt);
Var I, Inv : LongInt; T : TBig;
Begin
  BigFromBytesN(Md.M, P, L);
  Md.N := (L * 8 + 14) Div 15;
  Inv := Md.M[0];
  For I := 1 To 5 Do Inv := (Inv * (2 - ((Md.M[0] * Inv) And LM))) And LM;
  Md.MInv := (32768 - Inv) And LM;
  BigZero(T);
  T[0] := 1;
  For I := 1 To 30 * Md.N Do
  Begin
    ModAdd(T, T, T, Md);
    If I = 15 * Md.N Then Md.One := T;
  End;
  Md.R2 := T;
End;

Procedure ModSetup(Var Md : TMod; P : PBytes);
Begin
  ModSetupN(Md, P, 32);
End;

Procedure ToMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Begin
  MontMul(R, A, Md.R2, Md);
End;

Procedure FromMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Var One : TBig;
Begin
  BigZero(One);
  One[0] := 1;
  MontMul(R, A, One, Md);
End;

Procedure ModInv(Var R : TBig; Var A : TBig; Var Md : TMod);
Var E, Acc : TBig; I : LongInt;
Begin
  E := Md.M;
  I := 0;
  E[0] := E[0] - 2;
  While E[I] < 0 Do
  Begin
    E[I] := E[I] + 32768;
    Inc(I);
    E[I] := E[I] - 1;
  End;
  Acc := Md.One;
  For I := 15 * Md.N - 1 DownTo 0 Do
  Begin
    MontMul(Acc, Acc, Acc, Md);
    If ((E[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then MontMul(Acc, Acc, A, Md);
  End;
  R := Acc;
End;

Const
  P256P : Array[0..31] Of Byte = ($FF, $FF, $FF, $FF, $00, $00, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF);
  P256N : Array[0..31] Of Byte = ($FF, $FF, $FF, $FF, $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $BC, $E6, $FA, $AD, $A7, $17, $9E, $84, $F3, $B9, $CA, $C2, $FC, $63, $25, $51);
  P256B : Array[0..31] Of Byte = ($5A, $C6, $35, $D8, $AA, $3A, $93, $E7, $B3, $EB, $BD, $55, $76, $98, $86, $BC,
    $65, $1D, $06, $B0, $CC, $53, $B0, $F6, $3B, $CE, $3C, $3E, $27, $D2, $60, $4B);
  P256Gx : Array[0..31] Of Byte = ($6B, $17, $D1, $F2, $E1, $2C, $42, $47, $F8, $BC, $E6, $E5, $63, $A4, $40, $F2,
    $77, $03, $7D, $81, $2D, $EB, $33, $A0, $F4, $A1, $39, $45, $D8, $98, $C2, $96);
  P256Gy : Array[0..31] Of Byte = ($4F, $E3, $42, $E2, $FE, $1A, $7F, $9B, $8E, $E7, $EB, $4A, $7C, $0F, $9E, $16,
    $2B, $CE, $33, $57, $6B, $31, $5E, $CE, $CB, $B6, $40, $68, $37, $BF, $51, $F5);

  P384P : Array[0..47] Of Byte = ($FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FE,
    $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $FF, $FF, $FF, $FF);
  P384N : Array[0..47] Of Byte = ($FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $C7, $63, $4D, $81, $F4, $37, $2D, $DF,
    $58, $1A, $0D, $B2, $48, $B0, $A7, $7A, $EC, $EC, $19, $6A, $CC, $C5, $29, $73);
  P384B : Array[0..47] Of Byte = ($B3, $31, $2F, $A7, $E2, $3E, $E7, $E4, $98, $8E, $05, $6B, $E3, $F8, $2D, $19,
    $18, $1D, $9C, $6E, $FE, $81, $41, $12, $03, $14, $08, $8F, $50, $13, $87, $5A,
    $C6, $56, $39, $8D, $8A, $2E, $D1, $9D, $2A, $85, $C8, $ED, $D3, $EC, $2A, $EF);
  P384Gx : Array[0..47] Of Byte = ($AA, $87, $CA, $22, $BE, $8B, $05, $37, $8E, $B1, $C7, $1E, $F3, $20, $AD, $74,
    $6E, $1D, $3B, $62, $8B, $A7, $9B, $98, $59, $F7, $41, $E0, $82, $54, $2A, $38,
    $55, $02, $F2, $5D, $BF, $55, $29, $6C, $3A, $54, $5E, $38, $72, $76, $0A, $B7);
  P384Gy : Array[0..47] Of Byte = ($36, $17, $DE, $4A, $96, $26, $2C, $6F, $5D, $9E, $98, $BF, $92, $92, $DC, $29,
    $F8, $F4, $1D, $BD, $28, $9A, $14, $7C, $E9, $DA, $31, $13, $B5, $F0, $B8, $C0,
    $0A, $60, $B1, $CE, $1D, $7E, $81, $9D, $7A, $43, $1D, $7C, $90, $EA, $0E, $5F);

{ courbe courante := P-256 (serveur, ECDSA ; ECDHE secp256r1 du client) ;
  les parametres sont calcules une fois puis recopies a chaque appel, le
  client pouvant avoir pris P-384 entre-temps }
Procedure EccInit;
Var T : TBig; I : LongInt;
Begin
  If Not EccReady Then
  Begin
    For I := 0 To 31 Do EccB[I] := P256P[I];
    ModSetupN(C2P, @EccB, 32);
    For I := 0 To 31 Do EccB[I] := P256N[I];
    ModSetupN(C2N, @EccB, 32);
    For I := 0 To 31 Do EccB[I] := P256Gx[I];
    BigFromBytesN(T, @EccB, 32); ToMont(C2Gx, T, C2P);
    For I := 0 To 31 Do EccB[I] := P256Gy[I];
    BigFromBytesN(T, @EccB, 32); ToMont(C2Gy, T, C2P);
    For I := 0 To 31 Do EccB[I] := P256B[I];
    BigFromBytesN(T, @EccB, 32); ToMont(C2B, T, C2P);
    EccReady := True;
  End;
  ModP := C2P; ModN := C2N; GxM := C2Gx; GyM := C2Gy; BM := C2B;
  EccLen := 32;
End;

{ courbe courante := P-384 (ECDHE secp384r1 du client) }
Procedure Ecc384Init;
Var T : TBig; I : LongInt;
Begin
  If Not Ecc384Ready Then
  Begin
    For I := 0 To 47 Do EccB[I] := P384P[I];
    ModSetupN(C3P, @EccB, 48);
    For I := 0 To 47 Do EccB[I] := P384N[I];
    ModSetupN(C3N, @EccB, 48);
    For I := 0 To 47 Do EccB[I] := P384Gx[I];
    BigFromBytesN(T, @EccB, 48); ToMont(C3Gx, T, C3P);
    For I := 0 To 47 Do EccB[I] := P384Gy[I];
    BigFromBytesN(T, @EccB, 48); ToMont(C3Gy, T, C3P);
    For I := 0 To 47 Do EccB[I] := P384B[I];
    BigFromBytesN(T, @EccB, 48); ToMont(C3B, T, C3P);
    Ecc384Ready := True;
  End;
  ModP := C3P; ModN := C3N; GxM := C3Gx; GyM := C3Gy; BM := C3B;
  EccLen := 48;
End;

{ doublement (a = -3) }
Procedure PtDbl(Var R : TPt; Var P : TPt);
Var Delta, Gamma, Beta, Alpha, T1, T2, T3 : TBig;
Begin
  If BigIsZero(P.Z) Then
  Begin
    R := P;
    Exit;
  End;
  MontMul(Delta, P.Z, P.Z, ModP);
  MontMul(Gamma, P.Y, P.Y, ModP);
  MontMul(Beta, P.X, Gamma, ModP);
  ModSub(T1, P.X, Delta, ModP);
  ModAdd(T2, P.X, Delta, ModP);
  MontMul(T3, T1, T2, ModP);
  ModAdd(Alpha, T3, T3, ModP);
  ModAdd(Alpha, Alpha, T3, ModP);
  ModAdd(T1, P.Y, P.Z, ModP);
  MontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Gamma, ModP);
  ModSub(R.Z, T2, Delta, ModP);
  ModAdd(Beta, Beta, Beta, ModP);
  ModAdd(Beta, Beta, Beta, ModP);
  MontMul(T1, Alpha, Alpha, ModP);
  ModAdd(T2, Beta, Beta, ModP);
  ModSub(R.X, T1, T2, ModP);
  ModSub(T1, Beta, R.X, ModP);
  MontMul(T2, Alpha, T1, ModP);
  MontMul(T3, Gamma, Gamma, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModSub(R.Y, T2, T3, ModP);
End;

{ R := P + Q, Q affine (Z = 1) : X2, Y2 }
Procedure PtAddAff(Var R : TPt; Var P : TPt; Var X2, Y2 : TBig);
Var Z1Z1, U2, S2, H, HH, I_, J, Rr, V, T1, T2 : TBig; Q : TPt;
Begin
  If BigIsZero(P.Z) Then
  Begin
    R.X := X2; R.Y := Y2; R.Z := ModP.One;
    Exit;
  End;
  MontMul(Z1Z1, P.Z, P.Z, ModP);
  MontMul(U2, X2, Z1Z1, ModP);
  MontMul(T1, P.Z, Z1Z1, ModP);
  MontMul(S2, Y2, T1, ModP);
  ModSub(H, U2, P.X, ModP);
  ModSub(T1, S2, P.Y, ModP);
  If BigIsZero(H) Then
  Begin
    If BigIsZero(T1) Then PtDbl(R, P)
    Else BigZero(R.Z);
    Exit;
  End;
  MontMul(HH, H, H, ModP);
  ModAdd(I_, HH, HH, ModP);
  ModAdd(I_, I_, I_, ModP);
  MontMul(J, H, I_, ModP);
  ModAdd(Rr, T1, T1, ModP);
  MontMul(V, P.X, I_, ModP);
  MontMul(T1, Rr, Rr, ModP);
  ModSub(T1, T1, J, ModP);
  ModSub(T1, T1, V, ModP);
  ModSub(Q.X, T1, V, ModP);
  ModSub(T1, V, Q.X, ModP);
  MontMul(T2, Rr, T1, ModP);
  MontMul(T1, P.Y, J, ModP);
  ModAdd(T1, T1, T1, ModP);
  ModSub(Q.Y, T2, T1, ModP);
  ModAdd(T1, P.Z, H, ModP);
  MontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Z1Z1, ModP);
  ModSub(Q.Z, T2, HH, ModP);
  R := Q;
End;

{ K * Q -> X, Y affines (EccLen octets chacun) sur la courbe courante ;
  Q affine dans le domaine de Montgomery (X2, Y2) ; faux si le resultat
  est le point a l'infini }
Function EcMulAff(K : PBytes; Var X2, Y2 : TBig; X, Y : PBytes) : Boolean;
Var P : TPt; I : LongInt; Zi, Z2, T, A : TBig;
Begin
  BigZero(P.X); BigZero(P.Y); BigZero(P.Z);
  For I := EccLen * 8 - 1 DownTo 0 Do
  Begin
    PtDbl(P, P);
    If ((K^[EccLen - 1 - (I Div 8)] Shr (I And 7)) And 1) <> 0 Then PtAddAff(P, P, X2, Y2);
  End;
  EcMulAff := Not BigIsZero(P.Z);
  ModInv(Zi, P.Z, ModP);
  MontMul(Z2, Zi, Zi, ModP);
  MontMul(T, P.X, Z2, ModP);
  FromMont(A, T, ModP);
  BigToBytesN(A, X, EccLen);
  MontMul(T, Z2, Zi, ModP);
  MontMul(T, P.Y, T, ModP);
  FromMont(A, T, ModP);
  BigToBytesN(A, Y, EccLen);
End;

{ K * G -> X, Y affines (octets) sur P-256 }
Procedure EcMulG(K : PBytes; X, Y : PBytes);
Begin
  EccInit;
  EcMulAff(K, GxM, GyM, X, Y);
End;

{ cle privee aleatoire (1 <= d < n) }
Procedure EcKeyGen(D : PBytes);
Var T : TBig; I : LongInt;
Begin
  EccInit;
  Repeat
    RandFill(LongInt(@SvK), 32);
    For I := 0 To 31 Do D^[I] := SvK[I];
    BigFromBytes(T, D);
  Until (Not BigIsZero(T)) And (BigCmp(T, ModN.M) < 0);
  For I := 0 To 31 Do SvK[I] := 0;
End;

{ signature ECDSA-SHA256 de Hash (32 octets) avec la cle D : R, S ; le
  nombre k vient de HMAC(cle, cle | condensat | aleatoire) : jamais
  repete, meme si le generateur aleatoire etait faible }
Procedure EcSign(D, Hash : PBytes; R, S : PBytes);
Var K, X, Y : TB32; Kb, Rb, Eb, Db, Km, Rm, Em, Dm, Ki, T, Sb : TBig; I : LongInt;
Begin
  EccInit;
  Repeat
    For I := 0 To 31 Do SvSeed[I] := D^[I];
    For I := 0 To 31 Do SvSeed[32 + I] := Hash^[I];
    RandFill(LongInt(@SvSeed) + 64, 32);
    For I := 0 To 31 Do SvK[I] := D^[I];
    Hmac(LongInt(@SvK), 32, LongInt(@SvSeed), 96, LongInt(@SvH2));
    For I := 0 To 31 Do K[I] := SvH2[I];
    BigFromBytes(Kb, @K);
    If BigCmp(Kb, ModN.M) >= 0 Then BigSubIn(Kb, ModN.M);
    If BigIsZero(Kb) Then Continue;
    EcMulG(@K, @X, @Y);
    BigFromBytes(Rb, @X);
    If BigCmp(Rb, ModN.M) >= 0 Then BigSubIn(Rb, ModN.M);
    If BigIsZero(Rb) Then Continue;
    BigFromBytes(Eb, Hash);
    If BigCmp(Eb, ModN.M) >= 0 Then BigSubIn(Eb, ModN.M);
    BigFromBytes(Db, D);
    { s = k^-1 (e + r d) mod n }
    ToMont(Km, Kb, ModN); ToMont(Rm, Rb, ModN); ToMont(Em, Eb, ModN); ToMont(Dm, Db, ModN);
    ModInv(Ki, Km, ModN);
    MontMul(T, Rm, Dm, ModN);
    ModAdd(T, T, Em, ModN);
    MontMul(T, Ki, T, ModN);
    FromMont(Sb, T, ModN);
    If BigIsZero(Sb) Then Continue;
    BigToBytes(Rb, R);
    BigToBytes(Sb, S);
    For I := 0 To 31 Do
    Begin
      SvK[I] := 0; SvSeed[I] := 0; K[I] := 0;
    End;
    Exit;
  Until False;
End;

{ ==================================================================== }
{ ECDHE du client sur P-256 et P-384 (2026, demande 375) : un serveur   }
{ qui ne veut pas de X25519 (github.com) demande par HelloRetryRequest  }
{ une cle secp256r1 ; le client cree alors une cle ephemere (EPriv,     }
{ EPub = 04 || X || Y), verifie que le point du serveur est sur la      }
{ courbe et prend X de d * Q comme secret partage. Les tampons sont     }
{ ceux du client (EPriv, EPub, XPeer, XShared), jamais ceux du serveur. }
{ ==================================================================== }

Function EcCurve(Grp : LongInt) : Boolean;
Begin
  EcCurve := True;
  If Grp = $0017 Then EccInit
  Else If Grp = $0018 Then Ecc384Init
  Else EcCurve := False;
End;

Function EcdhKeyGen(Grp : LongInt) : Boolean;
Var T : TBig; I : LongInt; X, Y : Array[0..47] Of Byte;
Begin
  EcdhKeyGen := False;
  EPubLen := 0;
  If Not EcCurve(Grp) Then Exit;
  Repeat
    RandFill(LongInt(@EPriv), EccLen);
    BigFromBytesN(T, @EPriv, EccLen);
  Until (Not BigIsZero(T)) And (BigCmp(T, ModN.M) < 0);
  If Not EcMulAff(@EPriv, GxM, GyM, @X, @Y) Then Exit;
  EPub[0] := 4;
  For I := 0 To EccLen - 1 Do
  Begin
    EPub[1 + I] := X[I];
    EPub[1 + EccLen + I] := Y[I];
  End;
  EPubLen := 2 * EccLen + 1;
  EcdhKeyGen := True;
End;

Function EcdhShared(Grp : LongInt) : Boolean;
Var Xb, Yb, Xm, Ym, T1, T2 : TBig; I : LongInt; Y : Array[0..47] Of Byte;
Begin
  EcdhShared := False;
  If Not EcCurve(Grp) Then
  Begin
    Fail('Groupe ECDHE non pris en charge.');
    Exit;
  End;
  If (XPeerLen <> 2 * EccLen + 1) Or (XPeer[0] <> 4) Then
  Begin
    Fail('Cle ECDHE du serveur non valable (point non compresse attendu).');
    Exit;
  End;
  BigFromBytesN(Xb, @XPeer[1], EccLen);
  BigFromBytesN(Yb, @XPeer[1 + EccLen], EccLen);
  If (BigCmp(Xb, ModP.M) >= 0) Or (BigCmp(Yb, ModP.M) >= 0) Then
  Begin
    Fail('Cle ECDHE du serveur non valable (coordonnee trop grande).');
    Exit;
  End;
  ToMont(Xm, Xb, ModP);
  ToMont(Ym, Yb, ModP);
  { y^2 = x^3 - 3 x + b (cofacteur 1 : un point de la courbe suffit) }
  MontMul(T1, Ym, Ym, ModP);
  MontMul(T2, Xm, Xm, ModP);
  MontMul(T2, T2, Xm, ModP);
  ModSub(T2, T2, Xm, ModP);
  ModSub(T2, T2, Xm, ModP);
  ModSub(T2, T2, Xm, ModP);
  ModAdd(T2, T2, BM, ModP);
  If BigCmp(T1, T2) <> 0 Then
  Begin
    Fail('Le point ECDHE du serveur n''est pas sur la courbe.');
    Exit;
  End;
  If Not EcMulAff(@EPriv, Xm, Ym, @XShared, @Y) Then
  Begin
    Fail('Secret ECDHE nul (point a l''infini).');
    Exit;
  End;
  XShLen := EccLen;
  For I := 0 To 47 Do
  Begin
    EPriv[I] := 0; Y[I] := 0;
  End;
  EcdhShared := True;
End;

{ ==================================================================== }
{ DER (ASN.1) et certificat X.509 auto-signe - repris de WEBSRV        }
{ ==================================================================== }

Procedure DerHdr(Var B : TBuf; Tag, Len : LongInt);
Begin
  BufAddC(B, Tag);
  If Len < 128 Then BufAddC(B, Len)
  Else If Len < 256 Then
  Begin
    BufAddC(B, $81); BufAddC(B, Len);
  End
  Else
  Begin
    BufAddC(B, $82); BufAddC(B, Len Shr 8); BufAddC(B, Len And 255);
  End;
End;

Procedure DerWrap(Var Dst : TBuf; Tag : LongInt; Var Src : TBuf);
Begin
  DerHdr(Dst, Tag, Src.Len);
  BufAddB(Dst, Src.P, Src.Len);
End;

Procedure DerUInt(Var B : TBuf; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While (K < N - 1) And (P^[K] = 0) Do Inc(K);
  If P^[K] >= $80 Then
  Begin
    DerHdr(B, 2, N - K + 1);
    BufAddC(B, 0);
  End
  Else DerHdr(B, 2, N - K);
  BufAddB(B, @P^[K], N - K);
End;

Procedure DerBytes(Var B : TBuf; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do BufAddC(B, Ord(S[K]));
End;

Procedure EcSigDer(R, S : PBytes; Var Out_ : TBuf);
Var B : TBuf;
Begin
  BufInit(B);
  DerUInt(B, R, 32);
  DerUInt(B, S, 32);
  DerWrap(Out_, $30, B);
  BufFree(B);
End;

Procedure DerName(Var Out_ : TBuf; Cn : String);
Var A, B, C : TBuf;
Begin
  BufInit(A); BufInit(B); BufInit(C);
  DerBytes(A, #$06#$03#$55#$04#$03);
  DerHdr(A, $0C, Length(Cn));
  DerBytes(A, Cn);
  DerWrap(B, $30, A);
  DerWrap(C, $31, B);
  DerWrap(Out_, $30, C);
End;

Function SvPad2(V : LongInt) : String;
Begin
  SvPad2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Function UtcTime(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Days, Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  If T < 0 Then T := 0;
  Days := T Div 86400;
  T := T Mod 86400;
  H := T Div 3600; Mi := (T Div 60) Mod 60; S := T Mod 60;
  Z_ := Days + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then Mo := Mp + 3 Else Mo := Mp - 9;
  If Mo <= 2 Then Inc(Y);
  UtcTime := SvPad2(Y Mod 100) + SvPad2(Mo) + SvPad2(D) + SvPad2(H) + SvPad2(Mi) + SvPad2(S) + 'Z';
End;

{ certificat auto-signe (DER) pour le nom Cn (et l'adresse Ip si non
  nulle), cle D, valable d'hier a dans 10 ans }
Procedure MakeCert(Cn : String; Ip : LongInt; D : PBytes; Var Cert : TBuf);
Var Tbs, A, B, C : TBuf; X, Y, H : TB32;
Begin
  BufInit(Tbs); BufInit(A); BufInit(B); BufInit(C);
  EcMulG(D, @X, @Y);
  DerBytes(Tbs, #$A0#$03#$02#$01#$02);
  RandFill(LongInt(@SvSerial), 8);
  SvSerial[0] := SvSerial[0] And $7F;
  DerUInt(Tbs, @SvSerial, 8);
  DerBytes(Tbs, #$30#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$04#$03#$02);
  DerName(Tbs, Cn);
  DerHdr(A, $17, 13); DerBytes(A, UtcTime(SvNow - 86400));
  DerHdr(A, $17, 13); DerBytes(A, UtcTime(SvNow + 3650 * 86400));
  DerWrap(Tbs, $30, A);
  A.Len := 0;
  DerName(Tbs, Cn);
  DerBytes(A, #$30#$13#$06#$07#$2A#$86#$48#$CE#$3D#$02#$01#$06#$08#$2A#$86#$48#$CE#$3D#$03#$01#$07);
  DerHdr(A, $03, 66);
  BufAddC(A, 0); BufAddC(A, 4);
  BufAddB(A, @X, 32); BufAddB(A, @Y, 32);
  DerWrap(Tbs, $30, A);
  A.Len := 0;
  { extension subjectAltName : DNS:Cn, IP }
  DerHdr(B, $82, Length(Cn)); DerBytes(B, Cn);
  If Ip <> 0 Then
  Begin
    DerHdr(B, $87, 4);
    BufAddC(B, Sr(Ip, 24)); BufAddC(B, Sr(Ip, 16) And 255); BufAddC(B, Sr(Ip, 8) And 255);
    BufAddC(B, Ip And 255);
  End;
  DerWrap(C, $30, B);
  DerBytes(A, #$06#$03#$55#$1D#$11);
  DerWrap(A, $04, C);
  B.Len := 0;
  DerWrap(B, $30, A);
  A.Len := 0;
  DerWrap(A, $30, B);
  DerWrap(Tbs, $A3, A);
  A.Len := 0;
  DerWrap(A, $30, Tbs);
  SvSha(A.P, A.Len, @H);
  EcSign(D, @H, @SvSr, @SvSs);
  B.Len := 0;
  EcSigDer(@SvSr, @SvSs, B);
  DerBytes(A, #$30#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$04#$03#$02);
  DerHdr(A, $03, B.Len + 1);
  BufAddC(A, 0);
  BufAddB(A, B.P, B.Len);
  DerWrap(Cert, $30, A);
End;

{ cle privee SEC1 (EC PRIVATE KEY) }
Procedure MakeKeyDer(D : PBytes; Var Out_ : TBuf);
Var A, B : TBuf; X, Y : TB32;
Begin
  BufInit(A); BufInit(B);
  EcMulG(D, @X, @Y);
  DerBytes(A, #$02#$01#$01);
  DerHdr(A, $04, 32); BufAddB(A, D, 32);
  DerBytes(A, #$A0#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$03#$01#$07);
  DerHdr(B, $03, 66); BufAddC(B, 0); BufAddC(B, 4); BufAddB(B, @X, 32); BufAddB(B, @Y, 32);
  DerWrap(A, $A1, B);
  DerWrap(Out_, $30, A);
End;

{ ==================================================================== }
{ Poignee de main et enregistrements du serveur                         }
{ ==================================================================== }

Procedure SvNonce(D : LongInt);
Var I, S : LongInt;
Begin
  S := GSeq[D];
  For I := 0 To 11 Do GNonce[I] := GIv[D * 12 + I];
  GNonce[8] := GNonce[8] Xor Sr(S, 24);
  GNonce[9] := GNonce[9] Xor (Sr(S, 16) And 255);
  GNonce[10] := GNonce[10] Xor (Sr(S, 8) And 255);
  GNonce[11] := GNonce[11] Xor (S And 255);
End;

{ cles d'un sens (emplacement GCM D) a partir d'un secret de trafic }
Procedure SvKeys(D, SA : LongInt);
Var I : LongInt;
Begin
  ExpandLabel(SA, 'key', 0, 0, LongInt(@SvK), 16);
  ExpandLabel(SA, 'iv', 0, 0, LongInt(@SvK) + 16, 12);
  GcmInit(D, LongInt(@SvK));
  MoveB(LongInt(@SvK) + 16, LongInt(@GIv) + D * 12, 12);
  GSeq[D] := 0;
  For I := 0 To 31 Do SvK[I] := 0;
End;

Function SvSendAll(H, A, N : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  SvSendAll := False;
  K := 0;
  SvBusy := True;
  While K < N Do
  Begin
    R := NetSend(SvSock[H], A + K, N - K);
    If R <= 0 Then
    Begin
      SvBusy := False;
      SvSt[H] := 3;
      Exit;
    End;
    K := K + R;
  End;
  SvBusy := False;
  SvSendAll := True;
End;

{ un enregistrement de type Typ (N <= 16384 octets en A) }
Function SvSendRec(H, Typ, A, N : LongInt) : Boolean;
Var L, D : LongInt;
Begin
  If Not SvWrOn[H] Then
  Begin
    SvTx[0] := Typ; SvTx[1] := 3; SvTx[2] := 3; SvTx[3] := N Shr 8; SvTx[4] := N And 255;
    MoveB(A, LongInt(@SvTx) + 5, N);
    SvSendRec := SvSendAll(H, LongInt(@SvTx), N + 5);
    Exit;
  End;
  D := 2 + 2 * H;
  SvNonce(D);
  MoveB(A, LongInt(@SvTx) + 5, N);
  SvTx[5 + N] := Typ;
  L := N + 1 + 16;
  SvTx[0] := 23; SvTx[1] := 3; SvTx[2] := 3; SvTx[3] := L Shr 8; SvTx[4] := L And 255;
  GcmRun(D, LongInt(@SvTx), 5, LongInt(@SvTx) + 5, N + 1, LongInt(@SvTx) + 5, LongInt(@SvTx) + 6 + N, False);
  Inc(GSeq[D]);
  SvSendRec := SvSendAll(H, LongInt(@SvTx), L + 5);
End;

Procedure SvAlertSend(H, Code : LongInt);
Begin
  If SvSt[H] = 3 Then Exit;
  If Code = 0 Then SvTbs[0] := 1 Else SvTbs[0] := 2;
  SvTbs[1] := Code;
  If Not SvSendRec(H, 21, LongInt(@SvTbs), 2) Then SvSt[H] := 3;
End;

{ entier DER positif (32 octets gros-boutistes) dans SigTmp a partir de K }
Procedure SigInt(Var V : TB32; Var K : LongInt);
Var I, J : LongInt;
Begin
  I := 0;
  While (I < 31) And (V[I] = 0) Do Inc(I);
  SigTmp[K] := 2;
  If V[I] >= $80 Then
  Begin
    SigTmp[K + 1] := 33 - I;
    SigTmp[K + 2] := 0;
    K := K + 3;
  End
  Else
  Begin
    SigTmp[K + 1] := 32 - I;
    K := K + 2;
  End;
  For J := I To 31 Do
  Begin
    SigTmp[K] := V[J];
    Inc(K);
  End;
End;

{ corps de message en construction (SvBd) }
Procedure BdC(V : LongInt);
Begin
  If SvBdN < CERTCAP + 64 Then
  Begin
    SvBd[SvBdN] := V And 255;
    Inc(SvBdN);
  End;
End;

Procedure Bd16(V : LongInt);
Begin
  BdC(Sr(V, 8)); BdC(V);
End;

Procedure BdA(A, N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do BdC(RdB(A + I));
End;

{ message de poignee de main Typ (corps SvBd) : ajoute a la transcription
  et a SvOut }
Function SvHsMsg(H, Typ : LongInt) : Boolean;
Var I, T : LongInt;
Begin
  SvHsMsg := False;
  If (SvTrN[H] + 4 + SvBdN > STRCAP) Or (SvOutN + 4 + SvBdN > 8192) Then Exit;
  T := H * STRCAP + SvTrN[H];
  SvTr[T] := Typ; SvTr[T + 1] := Sr(SvBdN, 16) And 255; SvTr[T + 2] := Sr(SvBdN, 8) And 255; SvTr[T + 3] := SvBdN And 255;
  For I := 0 To SvBdN - 1 Do SvTr[T + 4 + I] := SvBd[I];
  For I := 0 To 4 + SvBdN - 1 Do SvOut[SvOutN + I] := SvTr[T + I];
  SvTrN[H] := SvTrN[H] + 4 + SvBdN;
  SvOutN := SvOutN + 4 + SvBdN;
  SvBdN := 0;
  SvHsMsg := True;
End;

{ condensat de la transcription }
Procedure SvTrHash(H : LongInt; OutA : LongInt);
Begin
  ShaInit(6);
  ShaUpd(6, TrA(H), SvTrN[H]);
  ShaFinal(6, OutA);
End;

{ envoyer SvOut en enregistrements de type 22 (16 Ko au plus chacun) }
Function SvFlushHs(H : LongInt) : Boolean;
Var K, M : LongInt;
Begin
  SvFlushHs := False;
  K := 0;
  While K < SvOutN Do
  Begin
    M := SvOutN - K;
    If M > 16384 Then M := 16384;
    If Not SvSendRec(H, 22, LongInt(@SvOut) + K, M) Then Exit;
    K := K + M;
  End;
  SvOutN := 0;
  SvFlushHs := True;
End;

{ ClientHello entier dans la transcription (N octets) : ServerHello, puis
  EncryptedExtensions, Certificate, CertificateVerify et Finished }
Function SvClientHello(H, N : LongInt) : Boolean;
Var M : PBytes; P, E, ELen, ET, EL, SidL, Ns, K, L, J, Sl : LongInt;
    HasSuite, HasV13, HasKey : Boolean; S : String;
Begin
  SvClientHello := False;
  SvAlert[H] := 40;
  M := PBytes(@SvTr[H * STRCAP]);
  If N < 4 + 38 Then Exit;
  P := 4 + 2 + 32;
  SidL := M^[P];
  If SidL > 32 Then Exit;
  SvBdN := 0;
  P := P + 1 + SidL;
  If P + 2 > N Then Exit;
  Ns := SvG16(M, P);
  HasSuite := False;
  K := 0;
  While (K < Ns) And (P + 3 + K < N) Do
  Begin
    If SvG16(M, P + 2 + K) = $1301 Then HasSuite := True;
    K := K + 2;
  End;
  P := P + 2 + Ns;
  If P >= N Then Exit;
  P := P + 1 + M^[P];
  HasV13 := False; HasKey := False;
  If P + 2 <= N Then
  Begin
    ELen := SvG16(M, P);
    E := P + 2;
    While (E + 4 <= P + 2 + ELen) And (E + 4 <= N) Do
    Begin
      ET := SvG16(M, E); EL := SvG16(M, E + 2);
      If E + 4 + EL > N Then Break;
      If ET = 43 Then
      Begin
        For K := 0 To (M^[E + 4] Div 2) - 1 Do
          If SvG16(M, E + 5 + K * 2) = $0304 Then HasV13 := True;
      End
      Else If ET = 51 Then
      Begin
        K := E + 6;
        While K + 4 <= E + 4 + EL Do
        Begin
          L := SvG16(M, K + 2);
          If (SvG16(M, K) = $001D) And (L = 32) Then
          Begin
            For J := 0 To 31 Do SvPeer[J] := M^[K + 4 + J];
            HasKey := True;
          End;
          K := K + 4 + L;
        End;
      End;
      E := E + 4 + EL;
    End;
  End;
  If Not HasV13 Then
  Begin
    SvAlert[H] := 70;
    Exit;
  End;
  If (Not HasSuite) Or (Not HasKey) Then
  Begin
    SvAlert[H] := 40;
    Exit;
  End;
  Sl := SvSlot[H];
  If (Sl < 0) Or (Sl >= NCERT) Or Not CertUsed[Sl] Then
  Begin
    SvAlert[H] := 80;
    Exit;
  End;
  { ServerHello (la transcription contient deja le ClientHello) }
  RandFill(LongInt(@SvPriv), 32);
  For K := 0 To 31 Do SvZero[K] := 0;
  SvZero[0] := 9;
  X25519(LongInt(@SvPub), LongInt(@SvPriv), LongInt(@SvZero));
  SvOutN := 0;
  SvBdN := 0;
  Bd16($0303);
  RandFill(LongInt(@SvH2), 32);
  BdA(LongInt(@SvH2), 32);
  BdC(SidL);
  BdA(LongInt(@SvTr[H * STRCAP + 4 + 2 + 32 + 1]), SidL);
  Bd16($1301);
  BdC(0);
  Bd16(6 + 40);
  Bd16(43); Bd16(2); Bd16($0304);
  Bd16(51); Bd16(36); Bd16($001D); Bd16(32);
  BdA(LongInt(@SvPub), 32);
  If Not SvHsMsg(H, 2) Then Exit;
  If Not SvFlushHs(H) Then Exit;
  { changement de chiffrement factice (compatibilite) }
  SvTbs[0] := 1;
  If Not SvSendRec(H, 20, LongInt(@SvTbs), 1) Then Exit;
  { secrets de la poignee de main }
  X25519(LongInt(@SvShared), LongInt(@SvPriv), LongInt(@SvPeer));
  For K := 0 To 31 Do
  Begin
    SvZero[K] := 0; SvPriv[K] := 0;
  End;
  Hmac(LongInt(@SvZero), 32, LongInt(@SvZero), 32, LongInt(@SvH2));
  ExpandLabel(LongInt(@SvH2), 'derived', LongInt(@SvEmpty), 32, LongInt(@SvDer), 32);
  Hmac(LongInt(@SvDer), 32, LongInt(@SvShared), 32, SecA(H, 0));
  For K := 0 To 31 Do SvShared[K] := 0;
  SvTrHash(H, LongInt(@SvHash));
  ExpandLabel(SecA(H, 0), 'c hs traffic', LongInt(@SvHash), 32, SecA(H, 32), 32);
  ExpandLabel(SecA(H, 0), 's hs traffic', LongInt(@SvHash), 32, SecA(H, 64), 32);
  SvKeys(2 + 2 * H, SecA(H, 64));
  SvKeys(3 + 2 * H, SecA(H, 32));
  SvWrOn[H] := True; SvRdOn[H] := True;
  { EncryptedExtensions (vides), Certificate, CertificateVerify, Finished }
  SvBdN := 0;
  Bd16(0);
  If Not SvHsMsg(H, 8) Then Exit;
  BdC(0);
  L := CertLen[Sl];
  BdC(Sr(L, 16) And 255); BdC(Sr(L, 8) And 255); BdC(L And 255);
  BdA(LongInt(@CertB[Sl * CERTCAP]), L);
  If Not SvHsMsg(H, 11) Then Exit;
  SvTrHash(H, LongInt(@SvHash));
  For K := 0 To 63 Do SvTbs[K] := 32;
  S := 'TLS 1.3, server CertificateVerify';
  For K := 1 To Length(S) Do SvTbs[63 + K] := Ord(S[K]);
  SvTbs[64 + Length(S)] := 0;
  For K := 0 To 31 Do SvTbs[65 + Length(S) + K] := SvHash[K];
  SvSha(@SvTbs, 97 + Length(S), @SvCvH);
  EcSign(PBytes(@CertKey[Sl * 32]), @SvCvH, @SvSr, @SvSs);
  { signature DER : SEQUENCE (INTEGER r, INTEGER s) }
  SvBdN := 0;
  Bd16($0403);
  SvBdN := 4;
  K := 0;
  SigInt(SvSr, K);
  SigInt(SvSs, K);
  SvBd[2] := Sr(K + 2, 8); SvBd[3] := (K + 2) And 255;
  SvBd[4] := $30; SvBd[5] := K;
  For J := 0 To K - 1 Do SvBd[6 + J] := SigTmp[J];
  SvBdN := 6 + K;
  If Not SvHsMsg(H, 15) Then Exit;
  SvTrHash(H, LongInt(@SvHash));
  ExpandLabel(SecA(H, 64), 'finished', 0, 0, LongInt(@SvFk), 32);
  Hmac(LongInt(@SvFk), 32, LongInt(@SvHash), 32, LongInt(@SvVd));
  BdA(LongInt(@SvVd), 32);
  If Not SvHsMsg(H, 20) Then Exit;
  If Not SvFlushHs(H) Then Exit;
  { secrets de l'application (transcription jusqu'au Finished du serveur) }
  SvTrHash(H, LongInt(@SvHash));
  ExpandLabel(SecA(H, 0), 'derived', LongInt(@SvEmpty), 32, LongInt(@SvDer), 32);
  For K := 0 To 31 Do SvZero[K] := 0;
  Hmac(LongInt(@SvDer), 32, LongInt(@SvZero), 32, SecA(H, 96));
  ExpandLabel(SecA(H, 96), 'c ap traffic', LongInt(@SvHash), 32, SecA(H, 128), 32);
  ExpandLabel(SecA(H, 96), 's ap traffic', LongInt(@SvHash), 32, LongInt(@SvH2), 32);
  SvKeys(2 + 2 * H, LongInt(@SvH2));
  For K := 0 To 31 Do SvH2[K] := 0;
  SvAlert[H] := -1;
  SvClientHello := True;
End;

{ Finished du client (M : message en A, N octets) : verification, puis
  cle de lecture de l'application }
Function SvClientFinished(H, A, N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  SvClientFinished := False;
  SvAlert[H] := 51;
  If N <> 36 Then Exit;
  SvTrHash(H, LongInt(@SvHash));
  ExpandLabel(SecA(H, 32), 'finished', 0, 0, LongInt(@SvFk), 32);
  Hmac(LongInt(@SvFk), 32, LongInt(@SvHash), 32, LongInt(@SvVd));
  D := 0;
  For K := 0 To 31 Do D := D Or (SvVd[K] Xor RdB(A + 4 + K));
  If D <> 0 Then Exit;
  SvKeys(3 + 2 * H, SecA(H, 128));
  For K := 0 To 159 Do SvSec[H * 160 + K] := 0;
  SvAlert[H] := -1;
  SvClientFinished := True;
End;

{ retirer l'enregistrement en tete du tampon de reception }
Procedure SvDrop(H : LongInt);
Var K, L, B : LongInt;
Begin
  B := RxA(H);
  L := 5 + ((RdB(B + 3) Shl 8) Or RdB(B + 4));
  If L > SvRxN[H] Then L := SvRxN[H];
  For K := 0 To SvRxN[H] - L - 1 Do SvRx[H * SRXCAP + K] := SvRx[H * SRXCAP + L + K];
  SvRxN[H] := SvRxN[H] - L;
  SvPlA[H] := 0; SvPlN[H] := 0;
End;

{ enregistrement complet en tete : 1 texte clair pret (SvPlA, SvPlN),
  0 enregistrement traite (retire), -1 erreur (alerte envoyee) }
Function SvRecord(H : LongInt) : LongInt;
Var B, Typ, L, N, MT, ML, K : LongInt;
Begin
  SvRecord := -1;
  B := RxA(H);
  Typ := RdB(B);
  L := (RdB(B + 3) Shl 8) Or RdB(B + 4);
  If Typ = 20 Then
  Begin
    SvDrop(H);
    SvRecord := 0;
    Exit;
  End;
  If (Typ = 21) And Not SvRdOn[H] Then
  Begin
    SvSt[H] := 3;
    Exit;
  End;
  If (Typ = 22) And Not SvRdOn[H] Then
  Begin
    { ClientHello en clair : dans la transcription jusqu'a ce qu'il soit entier }
    If SvTrN[H] + L > STRCAP - 4096 Then
    Begin
      SvAlertSend(H, 40);
      SvSt[H] := 3;
      Exit;
    End;
    MoveB(B + 5, TrA(H) + SvTrN[H], L);
    SvTrN[H] := SvTrN[H] + L;
    SvDrop(H);
    If SvTrN[H] >= 4 Then
    Begin
      If SvTr[H * STRCAP] <> 1 Then
      Begin
        SvAlertSend(H, 10);
        SvSt[H] := 3;
        Exit;
      End;
      ML := 4 + ((SvTr[H * STRCAP + 1] Shl 16) Or (SvTr[H * STRCAP + 2] Shl 8) Or SvTr[H * STRCAP + 3]);
      If SvTrN[H] > ML Then
      Begin
        SvAlertSend(H, 10);
        SvSt[H] := 3;
        Exit;
      End;
      If SvTrN[H] = ML Then
      Begin
        If Not SvClientHello(H, ML) Then
        Begin
          SvAlertSend(H, SvAlert[H]);
          SvSt[H] := 3;
          Exit;
        End;
        SvSt[H] := 1;
      End;
    End;
    SvRecord := 0;
    Exit;
  End;
  If (Typ = 23) And SvRdOn[H] Then
  Begin
    K := 3 + 2 * H;
    SvNonce(K);
    If L < 17 Then
    Begin
      SvAlertSend(H, 50);
      SvSt[H] := 3;
      Exit;
    End;
    If Not GcmRun(K, B, 5, B + 5, L - 16, B + 5, B + 5 + L - 16, True) Then
    Begin
      SvAlertSend(H, 20);
      SvSt[H] := 3;
      Exit;
    End;
    Inc(GSeq[K]);
    N := L - 16;
    While (N > 0) And (RdB(B + 5 + N - 1) = 0) Do Dec(N);
    If N = 0 Then
    Begin
      SvAlertSend(H, 10);
      SvSt[H] := 3;
      Exit;
    End;
    MT := RdB(B + 5 + N - 1);
    Dec(N);
    If MT = 21 Then
    Begin
      { alerte (close_notify...) : fin de la connexion }
      SvSt[H] := 3;
      Exit;
    End;
    If MT = 22 Then
    Begin
      If (SvSt[H] = 1) And (N >= 4) And (RdB(B + 5) = 20) Then
      Begin
        If Not SvClientFinished(H, B + 5, N) Then
        Begin
          SvAlertSend(H, SvAlert[H]);
          SvSt[H] := 3;
          Exit;
        End;
        SvSt[H] := 2;
      End;
      { les autres messages (KeyUpdate, NewSessionTicket) sont ignores }
      SvDrop(H);
      SvRecord := 0;
      Exit;
    End;
    If (MT = 23) And (SvSt[H] = 2) Then
    Begin
      If N = 0 Then
      Begin
        SvDrop(H);
        SvRecord := 0;
        Exit;
      End;
      SvPlA[H] := 5; SvPlN[H] := N;
      SvRecord := 1;
      Exit;
    End;
  End;
  SvAlertSend(H, 10);
  SvSt[H] := 3;
End;

{ --- SERVEUR TLS : fin --- }

{ ==================================================================== }
{ Points d'entree                                                       }
{ ==================================================================== }

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function TlsOpen(Sock, PHost : LongInt) : LongInt;
Begin
  If TlsHandshake(Sock, GetZ(PHost)) Then TlsOpen := 1 Else TlsOpen := -1;
End;

Function TlsSend(H, PBuf, Len : LongInt) : LongInt;
Begin
  TlsSend := TlsWrite(PBuf, Len);
End;

Function TlsRecv(H, PBuf, Len : LongInt) : LongInt;
Begin
  TlsRecv := TlsRead(PBuf, Len);
End;

Function TlsClose(H : LongInt) : LongInt;
Begin
  TlsShut;
  TlsClose := 0;
End;

Function TlsError(PBuf, Cb : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < Length(TErr)) And (K < Cb - 1) Do
  Begin
    WrB(PBuf + K, Ord(TErr[K + 1]));
    Inc(K);
  End;
  If Cb > 0 Then WrB(PBuf + K, 0);
  TlsError := K;
End;

Function TlsInfo(H : LongInt) : LongInt;
Begin
  TlsInfo := (TVer Shl 16) Or TSuite;
End;

{ octets en attente dans la DLL (voir TLSPENDING en tete du fichier) }
Function TlsPending(H : LongInt) : LongInt;
Begin
  If TState <> 1 Then TlsPending := 0
  Else TlsPending := (PlN - PlP) + (NetN - NetP);
End;

{ --- serveur (voir TLSSRV* en tete du fichier) --- }

{ octets aleatoires (generateur SHA-256 de la DLL) }
Function TlsRandom(PBuf, Len : LongInt) : LongInt;
Begin
  If (PBuf = 0) Or (Len <= 0) Then
  Begin
    TlsRandom := 0;
    Exit;
  End;
  RandFill(PBuf, Len);
  TlsRandom := Len;
End;

{ cle P-256 et certificat auto-signe pour PCn (ASCIIZ) et l'adresse Ip :
  POut recoit le certificat puis la cle (DER) ; rend
  (longueur du certificat) shl 16 or (longueur de la cle), ou -1 }
Function TlsSrvMkCert(PCn, Ip, UnixNow, POut, Cap : LongInt) : LongInt;
Var Cert, Key : TBuf; Cn : String; I : LongInt;
Begin
  TlsSrvMkCert := -1;
  Cn := GetZ(PCn);
  If (Cn = '') Or (Length(Cn) > 64) Then Exit;
  ArP := 0;
  SvNow := UnixNow;
  BufInit(Cert); BufInit(Key);
  EcKeyGen(@SvPriv);
  MakeCert(Cn, Ip, @SvPriv, Cert);
  MakeKeyDer(@SvPriv, Key);
  For I := 0 To 31 Do SvPriv[I] := 0;
  If (Cert.Len > 0) And (Key.Len > 0) And (Cert.Len + Key.Len <= Cap) Then
  Begin
    MoveB(LongInt(Cert.P), POut, Cert.Len);
    MoveB(LongInt(Key.P), POut + Cert.Len, Key.Len);
    TlsSrvMkCert := (Cert.Len Shl 16) Or Key.Len;
  End;
  For I := 0 To ARCAP - 1 Do Arena[I] := 0;
  ArP := 0;
End;

{ certificat (DER) et cle privee P-256 (DER SEC1 ou PKCS#8) : rend le
  numero du certificat (0..3) ou -1 ; un meme certificat garde son numero }
Function TlsSrvCert(PCert, CLen, PKey, KLen : LongInt) : LongInt;
Var I, J, S, Best : LongInt; Have, Same : Boolean;
Begin
  TlsSrvCert := -1;
  If (CLen <= 0) Or (CLen + 5 > CERTCAP) Or (KLen < 34) Then Exit;
  Have := False;
  For J := 0 To KLen - 34 Do
    If (Not Have) And (RdB(PKey + J) = 4) And (RdB(PKey + J + 1) = 32) Then
    Begin
      MoveB(PKey + J + 2, LongInt(@SvK), 32);
      Have := True;
    End;
  If Not Have Then Exit;
  S := -1;
  For I := 0 To NCERT - 1 Do
    If CertUsed[I] And (CertLen[I] = CLen + 5) Then
    Begin
      Same := SameB(LongInt(@CertB[I * CERTCAP]) + 3, PCert, CLen) And SameB(LongInt(@CertKey[I * 32]), LongInt(@SvK), 32);
      If Same Then S := I;
    End;
  If S < 0 Then
    For I := NCERT - 1 DownTo 0 Do If Not CertUsed[I] Then S := I;
  If S < 0 Then
  Begin
    Best := 0;
    For I := 1 To NCERT - 1 Do If CertTick[I] - CertTick[Best] < 0 Then Best := I;
    S := Best;
  End;
  { entree de la liste : longueur (3 octets), certificat, extensions vides }
  CertB[S * CERTCAP] := Sr(CLen, 16) And 255;
  CertB[S * CERTCAP + 1] := Sr(CLen, 8) And 255;
  CertB[S * CERTCAP + 2] := CLen And 255;
  MoveB(PCert, LongInt(@CertB[S * CERTCAP]) + 3, CLen);
  CertB[S * CERTCAP + 3 + CLen] := 0;
  CertB[S * CERTCAP + 4 + CLen] := 0;
  CertLen[S] := CLen + 5;
  MoveB(LongInt(@SvK), LongInt(@CertKey[S * 32]), 32);
  For I := 0 To 31 Do SvK[I] := 0;
  CertUsed[S] := True;
  CertTick[S] := Ticks;
  TlsSrvCert := S;
End;

Function SvOk(H : LongInt) : Boolean;
Var B : Boolean;
Begin
  B := (H >= 1) And (H <= NSRV);
  If B Then B := SvUsed[H - 1];
  SvOk := B;
End;

{ nouvelle connexion du serveur sur la socket acceptee Sock, avec le
  certificat Slot : rend une poignee (1..NSRV) ou -1 }
Function TlsSrvNew(Sock, Slot : LongInt) : LongInt;
Var I, H, T : LongInt;
Begin
  TlsSrvNew := -1;
  If (Slot < 0) Or (Slot >= NCERT) Or Not CertUsed[Slot] Then Exit;
  H := -1;
  For I := NSRV - 1 DownTo 0 Do If Not SvUsed[I] Then H := I;
  If H < 0 Then
  Begin
    { toutes prises : reprendre une connexion inactive depuis 10 minutes
      (programme termine sans TLSSRVCLOSE) }
    T := Ticks;
    For I := 0 To NSRV - 1 Do If (H < 0) And (T - SvTick[I] > 600000) Then H := I;
    If H < 0 Then Exit;
  End;
  SvUsed[H] := True;
  SvSock[H] := Sock; SvSt[H] := 0; SvRxN[H] := 0; SvPlA[H] := 0; SvPlN[H] := 0;
  SvTrN[H] := 0; SvAlert[H] := -1; SvTick[H] := Ticks; SvSlot[H] := Slot;
  SvWrOn[H] := False; SvRdOn[H] := False;
  CertTick[Slot] := Ticks;
  TlsSrvNew := H + 1;
End;

{ texte clair recu : au plus Len octets en PBuf. Flags bit 0 : la socket
  est lisible (un recv() au plus est fait). Rend le nombre d'octets, 0
  (rien pour l'instant : poignee de main en cours, enregistrement
  incomplet, DLL occupee) ou -1 (connexion fermee ou en erreur) }
Function TlsSrvRecv(H, PBuf, Len, Flags : LongInt) : LongInt;
Var R, B, L, K : LongInt; CanRead : Boolean;
Begin
  TlsSrvRecv := -1;
  If Not SvOk(H) Then Exit;
  TlsSrvRecv := 0;
  If SvBusy Then Exit;
  Dec(H);
  SvTick[H] := Ticks;
  CanRead := (Flags And 1) <> 0;
  Repeat
    If SvPlN[H] > 0 Then
    Begin
      K := SvPlN[H];
      If K > Len Then K := Len;
      MoveB(RxA(H) + SvPlA[H], PBuf, K);
      SvPlA[H] := SvPlA[H] + K;
      SvPlN[H] := SvPlN[H] - K;
      If SvPlN[H] = 0 Then SvDrop(H);
      TlsSrvRecv := K;
      Exit;
    End;
    If SvSt[H] = 3 Then
    Begin
      TlsSrvRecv := -1;
      Exit;
    End;
    B := RxA(H);
    L := -1;
    If SvRxN[H] >= 5 Then
    Begin
      L := (RdB(B + 3) Shl 8) Or RdB(B + 4);
      If L > 16384 + 256 Then
      Begin
        SvAlertSend(H, 22);
        SvSt[H] := 3;
        TlsSrvRecv := -1;
        Exit;
      End;
    End;
    If (L >= 0) And (SvRxN[H] >= 5 + L) Then
    Begin
      If SvRecord(H) < 0 Then
      Begin
        SvSt[H] := 3;
        TlsSrvRecv := -1;
        Exit;
      End;
    End
    Else If CanRead Then
    Begin
      CanRead := False;
      R := NetRecv(SvSock[H], B + SvRxN[H], SRXCAP - SvRxN[H]);
      If R <= 0 Then
      Begin
        SvSt[H] := 3;
        TlsSrvRecv := -1;
        Exit;
      End;
      SvRxN[H] := SvRxN[H] + R;
    End
    Else Exit;
  Until False;
End;

{ envoie Len octets de texte clair ; rend Len, -1 (erreur) ou -2 (DLL
  occupee par un autre envoi : reessayer) }
Function TlsSrvSend(H, PBuf, Len : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  TlsSrvSend := -1;
  If Not SvOk(H) Then Exit;
  Dec(H);
  If SvSt[H] <> 2 Then Exit;
  If SvBusy Then
  Begin
    TlsSrvSend := -2;
    Exit;
  End;
  SvTick[H] := Ticks;
  K := 0;
  While K < Len Do
  Begin
    M := Len - K;
    If M > 16384 Then M := 16384;
    If Not SvSendRec(H, 23, PBuf + K, M) Then Exit;
    K := K + M;
  End;
  TlsSrvSend := Len;
End;

{ close_notify (si la poignee de main est faite) et liberation ; la
  socket reste a fermer par soclose }
Function TlsSrvClose(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  TlsSrvClose := -1;
  If Not SvOk(H) Then Exit;
  Dec(H);
  If (SvSt[H] = 2) And Not SvBusy Then SvAlertSend(H, 0);
  For I := 0 To 159 Do SvSec[H * 160 + I] := 0;
  SvUsed[H] := False;
  SvSt[H] := 3;
  TlsSrvClose := 0;
End;

{ texte clair ou enregistrement complet en attente dans la DLL : a
  rendre par TLSSRVRECV sans attendre que la socket soit lisible }
Function TlsSrvPending(H : LongInt) : LongInt;
Var B, L : LongInt;
Begin
  TlsSrvPending := 0;
  If Not SvOk(H) Then Exit;
  Dec(H);
  If SvPlN[H] > 0 Then
  Begin
    TlsSrvPending := SvPlN[H];
    Exit;
  End;
  If SvRxN[H] >= 5 Then
  Begin
    B := RxA(H);
    L := (RdB(B + 3) Shl 8) Or RdB(B + 4);
    If SvRxN[H] >= 5 + L Then TlsSrvPending := 1;
  End;
End;

{ etat : 0 poignee de main, 1 attente du Finished du client, 2 etablie,
  3 fermee ou en erreur ; bits 8..15 : derniere alerte envoyee }
Function TlsSrvInfo(H : LongInt) : LongInt;
Begin
  TlsSrvInfo := -1;
  If Not SvOk(H) Then Exit;
  Dec(H);
  TlsSrvInfo := SvSt[H] Or ((SvAlert[H] And 255) Shl 8);
End;

Exports
  TlsOpen Index 1 Name 'TLSOPEN',
  TlsSend Index 2 Name 'TLSSEND',
  TlsRecv Index 3 Name 'TLSRECV',
  TlsClose Index 4 Name 'TLSCLOSE',
  TlsError Index 5 Name 'TLSERROR',
  TlsInfo Index 6 Name 'TLSINFO',
  TlsPending Index 7 Name 'TLSPENDING',
  TlsRandom Index 8 Name 'TLSRANDOM',
  TlsSrvMkCert Index 9 Name 'TLSSRVMKCERT',
  TlsSrvCert Index 10 Name 'TLSSRVCERT',
  TlsSrvNew Index 11 Name 'TLSSRVNEW',
  TlsSrvRecv Index 12 Name 'TLSSRVRECV',
  TlsSrvSend Index 13 Name 'TLSSRVSEND',
  TlsSrvClose Index 14 Name 'TLSSRVCLOSE',
  TlsSrvPending Index 15 Name 'TLSSRVPENDING',
  TlsSrvInfo Index 16 Name 'TLSSRVINFO';

BEGIN
  TlsInitTables;
  ShaInit(6); ShaFinal(6, LongInt(@SvEmpty));
END.

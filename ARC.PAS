{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2)
  @description: ARC - archives .ARC de SEA : ajouter, extraire, lister,
  tester, supprimer, convertir.
  Porte du depot corail (https://www.gladir.com/corail, ARC.PAS) pour
  OS2-Zero : compile par OS2PC comme les autres commandes de CMD.EXE
  (demande 377). Le source se compile toujours avec Free Pascal (-Mtp)
  pour les essais sous Linux.
}

{ ARC.PAS - Clone de la commande ARC de SEA (System Enhancement
  Associates), le format d'archive le plus repandu sur les BBS des
  annees 1980 (ARC 5.x, repris par PKPAK/PKARC et par ARC 5.21 d'Unix).

  Format : l'archive est une suite d'entrees, chacune precedee d'un
  en-tete, et se termine par les deux octets 1Ah 00h.

    1 octet  : marqueur 1Ah
    1 octet  : methode (0 = fin de l'archive, 1 a 9)
    13 octets: nom du fichier (8.3, termine par un NUL)
    4 octets : taille compressee (LongInt, octet faible d'abord)
    2 octets : date DOS
    2 octets : heure DOS
    2 octets : CRC-16 du fichier d'origine (polynome A001h, depart 0)
    4 octets : taille d'origine (absente si methode = 1)

  Methodes :
    1 = stocke (ancien en-tete, sans la taille d'origine)
    2 = stocke
    3 = Packed : RLE (NCR) avec DLE = 90h ; 90h 00h = un 90h,
        90h n = repeter le dernier octet n - 1 fois de plus
    4 = Squeezed : RLE puis Huffman statique (arbre en tete)
    5 = Crunched (ancien) : LZW statique 12 bits, table par hachage
        (milieu du carre), sans RLE
    6 = comme 5, avec RLE
    7 = comme 6, autre fonction de hachage (multiplication par 15073)
    8 = Crunched : RLE puis LZW dynamique de 9 a 12 bits (celui de
        compress d'Unix ; un premier octet donne le nombre de bits, 12)
    9 = Squashed : LZW dynamique de 9 a 13 bits, sans RLE

  ARC lit les neuf methodes et ecrit les methodes 2, 3, 8 et 9 : pour
  chaque fichier, il garde la plus courte de Crunched (ou Squashed avec
  q), Packed et stocke, comme ARC de SEA. L'option /M:n impose une
  methode. Le chiffrement g<mot de passe> est celui d'ARC (OU exclusif
  des donnees avec le mot de passe repete).

  Corrections faites en portant (par rapport au clone de corail) : la
  methode 8 commence par l'octet du nombre de bits (12), comme dans les
  archives de SEA (sans cet octet, ni ARC ni nomarch ne relisaient les
  archives du clone) ; le code CLEAR (256) des methodes 8 et 9 saute le
  reste du groupe de huit codes, comme compress ; les methodes 5, 6 et
  7 sont lues avec la table par hachage d'ARC (le clone les lisait
  comme un LZW ordinaire) ; la methode Packed est choisie quand elle
  est plus courte (le clone ne l'ecrivait jamais) ; jokers (*, ?) pour
  les fichiers a ajouter ; liste au format d'ARC ; messages en
  francais (page de code 850) ou en anglais (LANGUAGE=EN).

  Optimisations d'OS2PC (demande 377) : directive OPTIMIZATION
  REGVAR,PEEPHOLE (sous IFDEF OS2PC : Turbo Pascal et Free Pascal ne la
  voient pas) et petites routines appelees pour chaque octet ou chaque
  code marquees Register (parametres dans EAX, EDX et ECX ; aussi sous
  IFDEF OS2PC). Au meme resultat octet pour octet :
  tampons de 32 Ko au lieu de 4 Ko ;
  CRC-16 calcule par bloc (CrcBlock) : sur le tampon lu a la
  compression, sur le tampon de sortie a la decompression (FlushOut) ;
  RLE de la compression fait par bloc dans un tampon (NcrBlock, comme
  ncr_buf d'ARC) au lieu d'un appel par octet et par sortie ;
  LZW de la compression en une boucle par bloc (LzweBlock) avec ses
  variables en registres et le hachage par OU exclusif de compress
  (le code produit ne depend pas de la table de hachage) ;
  lecture des codes LZW et sortie des chaines sans appels par octet ;
  RLE de l'extraction (methodes 3 et 8) en une boucle (RleBlock) ;
  stocke et recopie des entrees par blocs (Move). }

Program ARC;

{$IFDEF FPC}
 {$MODE TP}
{$ENDIF}
{$R-,S-,I-,V-,B-}
{$IFDEF OS2PC}
{ demande 377 : variables en registres (ESI, EDI, EBX) et optimisations
  a lucarne d'OS2PC }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Uses Dos;

Const
 Version       = '1.0';
 ARC_MARK      = $1A;
 DLE_MARK      = $90;

 M_END    = 0;
 M_OLD    = 1;
 M_STORE  = 2;
 M_PACK   = 3;
 M_SQ     = 4;
 M_CR5    = 5;
 M_CR6    = 6;
 M_CR7    = 7;
 M_CR8    = 8;
 M_SQUASH = 9;

 IOBUFSZ  = 32768;
 PAKBUFSZ = IOBUFSZ + 16;  { RLE de IOBUFSZ/2 octets : au plus le double }

 LZW_INIT_BITS    = 9;
 LZW_FIRST_CODE   = 257;
 LZW_CLEAR        = 256;
 LZW_MAX_CR       = 12;
 LZW_MAX_SQUASH   = 13;
 LZW_TBLSZ_SQUASH = 8192;

 OC_TABSIZE = 4096;          { table des methodes 5, 6 et 7 }
 OC_NOPRED  = $FFFF;

 LZWENC_HASHSIZE = 9001;     { premier, plus grand que 8192 * 1.1 }

 MAX_NAMES = 256;            { motifs de la ligne de commande }
 MAX_FILES = 1000;           { fichiers a ajouter (apres les jokers) }

Type
 {$IFNDEF FPC}
  SmallInt=Integer;
 {$ENDIF}
 Str13  = String[13];
 Str80  = String[80];
 Str255 = String[255];

 PIOBuf = ^TIOBuf;
 TIOBuf = Array[0..IOBUFSZ-1] of Byte;
 PPakBuf = ^TPakBuf;
 TPakBuf = Array[0..PAKBUFSZ-1] of Byte;

 PLZWPrefix = ^TLZWPrefix;
 TLZWPrefix = Array[0..LZW_TBLSZ_SQUASH-1] of Word;
 PLZWSuffix = ^TLZWSuffix;
 TLZWSuffix = Array[0..LZW_TBLSZ_SQUASH-1] of Byte;
 PLZWStack  = ^TLZWStack;
 TLZWStack  = Array[0..LZW_TBLSZ_SQUASH-1] of Byte;

 POCNext = ^TOCNext;
 TOCNext = Array[0..OC_TABSIZE-1] of Word;
 POCUsed = ^TOCUsed;
 TOCUsed = Array[0..OC_TABSIZE-1] of Boolean;

 PCRCTab = ^TCRCTab;
 TCRCTab = Array[0..255] of Word;

 PEncHash = ^TEncHash;
 TEncHash = Array[0..LZWENC_HASHSIZE-1] of LongInt;
 PEncCode = ^TEncCode;
 TEncCode = Array[0..LZWENC_HASHSIZE-1] of Word;

 PFileList = ^TFileList;
 TFileList = Array[1..MAX_FILES] of String[79];
 PFileFlag = ^TFileFlag;
 TFileFlag = Array[1..MAX_FILES] of Byte;
 PFileArc  = ^TFileArc;
 TFileArc  = Array[1..MAX_FILES] of Str13;

 TFileHdr = Record
  Method   : Byte;
  Name     : Str13;
  CompSize : LongInt;
  Date     : Word;
  Time     : Word;
  CRC      : Word;
  OrigSize : LongInt;
 End;

Var
 Language:(_French,_English,_Germany,_Italian,_Spain);
 TmpLanguage:String;
 { Switches }
 Sw_Backup, Sw_Store, Sw_NoWarn, Sw_NoNote, Sw_Squash : Boolean;
 Sw_Crypt : Boolean;
 Sw_Method : Byte;          { /M:n : methode imposee (0 = choix d'ARC) }
 Password : Str80;

 { CRC }
 CRCTab : PCRCTab;
 CRC    : Word;

 { Compteurs }
 N_Added, N_Updated, N_Deleted, N_Extracted, N_Tested : Word;
 N_Errors : Word;

 { Lecture de l'archive (tampon sur le tas) }
 InBuf, OutBuf : PIOBuf;
 RevBuf : PPakBuf;           { chaine LZW remise a l'endroit (RLE) }
 InPos, InCnt, OutPos : LongInt;
 InEnd : Boolean;           { fin du fichier d'archive }
 InLeft : LongInt;          { octets de donnees restant dans l'entree }
 DataEnd : Boolean;         { donnees de l'entree epuisees }

 { Chiffrement (lecture) }
 CryptIdx : Word;
 CryptOn : Boolean;         { Sw_Crypt avec un mot de passe }

 { LZW (lecture, sur le tas) }
 LZW_Prefix : PLZWPrefix;
 LZW_Suffix : PLZWSuffix;
 LZW_Stack  : PLZWStack;
 LZW_StackP : LongInt;
 LZW_Bits   : Byte;
 LZW_MaxBits: Byte;
 LZW_MaxCode: LongInt;
 LZW_NextCode: LongInt;
 LZW_BitBuf : LongInt;
 LZW_BitCnt : LongInt;
 LZW_CodeCount : LongInt;
 LZW_ClearFlg : Boolean;

 { Methodes 5, 6, 7 (ancien Crunch) }
 OC_Next : POCNext;
 OC_Used : POCUsed;
 OC_NewHash : Boolean;
 OC_Half : Boolean;
 OC_Hold : Byte;

 { RLE (lecture) }
 RLE_LastByte : Byte;
 RLE_State    : Byte;  { 0 = normal, 1 = apres DLE }

 { Squeeze (methode 4) }
 SQ_NodeL : Array[0..256] of Integer;
 SQ_NodeR : Array[0..256] of Integer;
 SQ_NumNodes : Integer;
 SQ_BitBuf : Word;
 SQ_BitCnt : Byte;

{ ===== Utilitaires generaux ============================================ }

Function StrToUpper(S:String):String;
Var
 I:Byte;
Begin
 For I:=1 to Length(S)do Begin
  If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

{ Message selon la langue : francais (page de code 850) ou anglais }
Function Msg(Const Fr, En: Str255): Str255;
Begin
 If Language = _English Then Msg := En Else Msg := Fr;
End;

Procedure Die(Const S: Str255);
Begin
 WriteLn('ARC : ', S);
 Halt(1);
End;

Procedure Warn(Const S: Str255);
Begin
 Inc(N_Errors);
 If Not Sw_NoWarn Then WriteLn('ARC : ', Msg('attention : ', 'warning: '), S);
End;

Function UpStr(Const S: Str255): Str255;
Var I: Byte; R: Str255;
Begin R := S; For I := 1 To Length(R) Do R[I] := UpCase(R[I]); UpStr := R; End;

Function StripPath(Const S: Str255): Str255;
Var I: Integer;
Begin
 For I := Length(S) DownTo 1 Do
  If (S[I]='\') Or (S[I]='/') Or (S[I]=':') Then Begin
   StripPath := Copy(S, I+1, 255); Exit;
  End;
 StripPath := S;
End;

Function LongStr(L: LongInt): Str13;
Var S: Str13;
Begin Str(L, S); LongStr := S; End;

Function PadLeft(Const S: Str80; W: Byte): Str80;
Var R: Str80;
Begin
 R := S;
 While Length(R) < W Do R := ' ' + R;
 PadLeft := R;
End;

Function PadRight(Const S: Str80; W: Byte): Str80;
Var R: Str80;
Begin
 R := S;
 While Length(R) < W Do R := R + ' ';
 PadRight := R;
End;

Function HexWord(W: Word): Str13;
Const Hx: Array[0..15] of Char = '0123456789abcdef';
Begin
 HexWord := Hx[(W Shr 12) And 15] + Hx[(W Shr 8) And 15] +
            Hx[(W Shr 4) And 15] + Hx[W And 15];
End;

{ Taux de compression comme ARC : 100 - 100 * taille / origine (partie
  entiere) }
Function Ratio(Comp, Orig: LongInt): LongInt;
Begin
 If Orig <= 0 Then Begin Ratio := 0; Exit; End;
 While (Orig > 20000000) Or (Comp > 20000000) Do Begin
  Orig := Orig Div 2; Comp := Comp Div 2;
  If Orig = 0 Then Orig := 1;
 End;
 Ratio := 100 - (Comp * 100) Div Orig;
End;

{ ===== CRC-16 (poly $A001) ============================================= }

Procedure InitCRCTab;
Var I, J: Word; C: Word;
Begin
 New(CRCTab);
 For I := 0 To 255 Do Begin
  C := I;
  For J := 0 To 7 Do
   If (C And 1) <> 0 Then C := (C Shr 1) Xor $A001
                     Else C := C Shr 1;
  CRCTab^[I] := C;
 End;
End;

Procedure UpdCRC(B: Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 CRC := (CRC Shr 8) Xor CRCTab^[(CRC Xor B) And $FF];
End;

{ CRC de N octets de P^ (meme calcul que UpdCRC, en une boucle) }
Procedure CrcBlock(P: PIOBuf; N: LongInt);{$IFDEF OS2PC}Register;{$ENDIF}
Var C, I: LongInt; T: PCRCTab;
Begin
 C := CRC; T := CRCTab;
 For I := 0 To N - 1 Do
  C := (C Shr 8) Xor T^[(C Xor P^[I]) And $FF];
 CRC := C;
End;

Procedure ResetCRC; Begin CRC := 0; End;

{ ===== Lecture de l'archive, avec le chiffrement ======================= }

Var
 ArcF : File;
 ArcOpened : Boolean;

Procedure CryptByte(Var B: Byte);
Begin
 If Sw_Crypt And (Length(Password) > 0) Then Begin
  B := B Xor Byte(Password[(CryptIdx Mod Length(Password)) + 1]);
  Inc(CryptIdx);
 End;
End;

Procedure ResetCrypt; Begin CryptIdx := 0; End;

Procedure InResetCounters;
Begin
 InPos := 0; InCnt := 0; InEnd := False;
End;

Procedure InRefill;
Var R: Word;
Begin
 BlockRead(ArcF, InBuf^, IOBUFSZ, R);
 InCnt := R;
 InPos := 0;
 If R = 0 Then InEnd := True;
End;

{ Octet de l'en-tete (sans chiffrement) }
Function InGetByteRaw: Byte;
Begin
 If InEnd Then Begin InGetByteRaw := 0; Exit; End;
 If InPos >= InCnt Then InRefill;
 If InEnd Then Begin InGetByteRaw := 0; Exit; End;
 InGetByteRaw := InBuf^[InPos]; Inc(InPos);
End;

{ Octet des donnees de l'entree courante (InLeft octets), dechiffre }
Function InGetByte: Byte;
Var B: Byte;
Begin
 { cas courant : octet dans le tampon, sans chiffrement }
 If (InLeft > 0) And (InPos < InCnt) And Not CryptOn Then Begin
  Dec(InLeft);
  InGetByte := InBuf^[InPos]; Inc(InPos);
  Exit;
 End;
 If InLeft <= 0 Then Begin DataEnd := True; InGetByte := 0; Exit; End;
 Dec(InLeft);
 B := InGetByteRaw;
 If InEnd Then Begin DataEnd := True; InGetByte := 0; Exit; End;
 CryptByte(B);
 InGetByte := B;
End;

Function InGetWord: Word;
Var L, H: Byte;
Begin L := InGetByteRaw; H := InGetByteRaw; InGetWord := L Or (Word(H) Shl 8); End;

Function InGetLong: LongInt;
Var B0, B1, B2, B3: Byte;
Begin
 B0 := InGetByteRaw; B1 := InGetByteRaw;
 B2 := InGetByteRaw; B3 := InGetByteRaw;
 InGetLong := LongInt(B0) Or (LongInt(B1) Shl 8) Or
              (LongInt(B2) Shl 16) Or (LongInt(B3) Shl 24);
End;

{ Position logique dans l'archive (tampon de lecture compris) }
Function ArcPos: LongInt;
Begin
 ArcPos := FilePos(ArcF) - LongInt(InCnt) + LongInt(InPos);
End;

Procedure ArcSeek(P: LongInt);
Begin
 Seek(ArcF, P);
 InPos := 0; InCnt := 0; InEnd := False;
End;

{ ===== Sortie ========================================================== }

Var
 OutF : File;
 OutFile_Open : Boolean;
 OutSize : LongInt;
 OutToStdout : Boolean;

Procedure FlushOut;
Var I: Word; S: Str255;
Begin
 If OutPos = 0 Then Exit;
 CrcBlock(OutBuf, OutPos);       { CRC et taille par bloc }
 Inc(OutSize, OutPos);
 If OutToStdout Then Begin
  S := '';
  For I := 0 To OutPos - 1 Do Begin
   S := S + Chr(OutBuf^[I]);
   If Length(S) = 255 Then Begin Write(S); S := ''; End;
  End;
  If S <> '' Then Write(S);
 End Else If OutFile_Open Then
  BlockWrite(OutF, OutBuf^, OutPos);
 OutPos := 0;
End;

Procedure OutPutByte(B: Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If OutPos >= IOBUFSZ Then FlushOut;
 OutBuf^[OutPos] := B; Inc(OutPos);
End;

{ ===== Decompression : methodes 1 et 2 (stocke) ======================== }

Procedure D_Stored(Size: LongInt);
Var N, I: LongInt; B: Byte;
Begin
 If CryptOn Then Begin
  For I := 1 To Size Do Begin
   B := InGetByte;
   If DataEnd Then Exit;
   OutPutByte(B);
  End;
  Exit;
 End;
 { par blocs : du tampon de lecture au tampon de sortie }
 While InLeft > 0 Do Begin
  If InPos >= InCnt Then Begin
   InRefill;
   If InEnd Then Begin DataEnd := True; Exit; End;
  End;
  N := InCnt - InPos;
  If N > InLeft Then N := InLeft;
  If N > IOBUFSZ - OutPos Then N := IOBUFSZ - OutPos;
  Move(InBuf^[InPos], OutBuf^[OutPos], N);
  Inc(InPos, N); Inc(OutPos, N); Dec(InLeft, N);
  If OutPos >= IOBUFSZ Then FlushOut;
 End;
End;

{ ===== RLE (DLE = $90) =================================================
  octet <> $90      -> sortie directe, dernier octet = octet
  $90 puis 0        -> sortie de $90 (le dernier octet ne change pas,
                       comme dans ARC de SEA)
  $90 puis n (n>=1) -> repeter le dernier octet n - 1 fois de plus     }

Procedure RLEReset;
Begin RLE_LastByte := 0; RLE_State := 0; End;

Procedure RLEPutByte(B: Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If RLE_State = 0 Then Begin
  If B = DLE_MARK Then RLE_State := 1
  Else Begin OutPutByte(B); RLE_LastByte := B; End;
 End Else Begin
  If B = 0 Then OutPutByte(DLE_MARK)
  Else
   While B > 1 Do Begin OutPutByte(RLE_LastByte); Dec(B); End;
  RLE_State := 0;
 End;
End;

{ RLE de N octets de P^ vers le tampon de sortie : RLEPutByte en une
  boucle, etat et dernier octet en variables locales }
Procedure RleBlock(P: PPakBuf; N: LongInt);
Var I, OP, K: LongInt; Ob: PIOBuf; B, L, St: Byte;
Begin
 Ob := OutBuf; OP := OutPos; L := RLE_LastByte; St := RLE_State;
 For I := 0 To N - 1 Do Begin
  B := P^[I];
  If St = 0 Then Begin
   If B = DLE_MARK Then St := 1
   Else Begin
    If OP >= IOBUFSZ Then Begin OutPos := OP; FlushOut; OP := 0; End;
    Ob^[OP] := B; Inc(OP); L := B;
   End;
  End Else Begin
   If B = 0 Then Begin
    If OP >= IOBUFSZ Then Begin OutPos := OP; FlushOut; OP := 0; End;
    Ob^[OP] := DLE_MARK; Inc(OP);
   End Else Begin
    K := B - 1;
    While K > 0 Do Begin
     If OP >= IOBUFSZ Then Begin OutPos := OP; FlushOut; OP := 0; End;
     Ob^[OP] := L; Inc(OP); Dec(K);
    End;
   End;
   St := 0;
  End;
 End;
 OutPos := OP; RLE_LastByte := L; RLE_State := St;
End;

{ Methode 3 : RLE seul (par blocs du tampon de lecture sans chiffrement) }
Procedure D_Pack;
Var B: Byte; N: LongInt;
Begin
 RLEReset;
 If Not CryptOn Then Begin
  While InLeft > 0 Do Begin
   If InPos >= InCnt Then Begin
    InRefill;
    If InEnd Then Begin DataEnd := True; Exit; End;
   End;
   N := InCnt - InPos;
   If N > InLeft Then N := InLeft;
   RleBlock(PPakBuf(@InBuf^[InPos]), N);
   Inc(InPos, N); Dec(InLeft, N);
  End;
  Exit;
 End;
 Repeat
  B := InGetByte;
  If DataEnd Then Exit;
  RLEPutByte(B);
 Until False;
End;

{ ===== Methode 4 : Squeezed (RLE + Huffman statique) =================== }

Function SQ_GetBit: Byte;
Var B: Byte;
Begin
 If SQ_BitCnt = 0 Then Begin
  SQ_BitBuf := InGetByte;
  SQ_BitCnt := 8;
 End;
 B := SQ_BitBuf And 1;
 SQ_BitBuf := SQ_BitBuf Shr 1;
 Dec(SQ_BitCnt);
 SQ_GetBit := B;
End;

{ Symbole suivant (256 = fin) ; -1 si l'arbre ou le flux est abime }
Function SQ_DecodeSym: Integer;
Var Node: Integer;
Begin
 Node := 0;
 While Node >= 0 Do Begin
  If Node >= SQ_NumNodes Then Begin SQ_DecodeSym := -1; Exit; End;
  If SQ_GetBit = 0 Then Node := SQ_NodeL[Node]
                   Else Node := SQ_NodeR[Node];
  If DataEnd Then Begin SQ_DecodeSym := -1; Exit; End;
 End;
 SQ_DecodeSym := -(Node + 1);
End;

Procedure D_Squeeze;
Var I: Integer; Sym: Integer; LowB, HighB: Byte;
Begin
 SQ_BitBuf := 0; SQ_BitCnt := 0;
 RLEReset;
 { Entete du squeeze : nombre de noeuds (Word), puis les noeuds }
 LowB := InGetByte; HighB := InGetByte;
 SQ_NumNodes := LowB Or (Integer(HighB) Shl 8);
 If DataEnd Or (SQ_NumNodes < 0) Or (SQ_NumNodes > 256) Then Begin
  Warn(Msg('arbre de Squeeze invalide', 'invalid squeeze tree'));
  Exit;
 End;
 If SQ_NumNodes = 0 Then Exit;      { fichier vide : seulement la fin }
 For I := 0 To SQ_NumNodes - 1 Do Begin
  LowB := InGetByte; HighB := InGetByte;
  SQ_NodeL[I] := SmallInt(Word(LowB) Or (Word(HighB) Shl 8));
  LowB := InGetByte; HighB := InGetByte;
  SQ_NodeR[I] := SmallInt(Word(LowB) Or (Word(HighB) Shl 8));
 End;
 Repeat
  Sym := SQ_DecodeSym;
  If (Sym < 0) Or (Sym >= 256) Then Break;
  RLEPutByte(Sym);
 Until False;
End;

{ ===== Methodes 8 et 9 : LZW dynamique (compress d'Unix) ===============
  Codes de 9 bits au depart, octet faible d'abord ; la largeur augmente
  quand la table depasse la valeur la plus grande de la largeur
  courante, et le reste du groupe de huit codes est alors saute (les
  codes de compress sont ecrits par groupes de huit). 256 = CLEAR.     }

Procedure LZW_InitState(MaxBits: Byte);
Var I: LongInt;
Begin
 LZW_MaxBits := MaxBits;
 LZW_Bits := LZW_INIT_BITS;
 LZW_MaxCode := (LongInt(1) Shl LZW_INIT_BITS) - 1;
 LZW_NextCode := LZW_FIRST_CODE;
 LZW_BitBuf := 0;
 LZW_BitCnt := 0;
 LZW_StackP := 0;
 LZW_CodeCount := 0;
 LZW_ClearFlg := False;
 For I := 0 To 255 Do Begin
  LZW_Prefix^[I] := 0;
  LZW_Suffix^[I] := I;
 End;
End;

{ Code de LZW_Bits bits ; -1 a la fin des donnees. Les octets sont pris
  directement dans le tampon de lecture quand c'est possible. }
Function LZW_RawCode: LongInt;
Var BB, BC, NB: LongInt; B: Byte;
Begin
 BB := LZW_BitBuf; BC := LZW_BitCnt; NB := LZW_Bits;
 While BC < NB Do Begin
  If (InLeft > 0) And (InPos < InCnt) And Not CryptOn Then Begin
   Dec(InLeft);
   BB := BB Or (LongInt(InBuf^[InPos]) Shl BC);
   Inc(InPos);
  End Else Begin
   B := InGetByte;
   If DataEnd Then Begin LZW_BitBuf := BB; LZW_BitCnt := BC; LZW_RawCode := -1; Exit; End;
   BB := BB Or (LongInt(B) Shl BC);
  End;
  Inc(BC, 8);
 End;
 LZW_RawCode := BB And ((LongInt(1) Shl NB) - 1);
 LZW_BitBuf := BB Shr NB;
 LZW_BitCnt := BC - NB;
 Inc(LZW_CodeCount);
End;

Function LZW_ReadCode: LongInt;
Begin
 If LZW_ClearFlg Or (LZW_NextCode > LZW_MaxCode) Then Begin
  { fin du groupe de huit codes }
  While (LZW_CodeCount And 7) <> 0 Do
   If LZW_RawCode < 0 Then Begin LZW_ReadCode := -1; Exit; End;
  LZW_BitBuf := 0; LZW_BitCnt := 0;
  If LZW_NextCode > LZW_MaxCode Then Begin
   Inc(LZW_Bits);
   If LZW_Bits = LZW_MaxBits Then LZW_MaxCode := LongInt(1) Shl LZW_MaxBits
                             Else LZW_MaxCode := (LongInt(1) Shl LZW_Bits) - 1;
  End;
  If LZW_ClearFlg Then Begin
   LZW_Bits := LZW_INIT_BITS;
   LZW_MaxCode := (LongInt(1) Shl LZW_INIT_BITS) - 1;
   LZW_ClearFlg := False;
  End;
  LZW_CodeCount := 0;
 End;
 LZW_ReadCode := LZW_RawCode;
End;

Procedure LZW_Out(B: Byte; UseRLE: Boolean);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If UseRLE Then RLEPutByte(B) Else OutPutByte(B);
End;

{ Sortie de la pile (dernier empile = premier octet de la chaine) }
Procedure LZW_EmitStack(UseRLE: Boolean);{$IFDEF OS2PC}Register;{$ENDIF}
Var SP, OP, I: LongInt; St: PLZWStack; Ob: PIOBuf; Rv: PPakBuf;
Begin
 SP := LZW_StackP; St := LZW_Stack;
 If UseRLE Then Begin
  { chaine remise a l'endroit dans RevBuf, puis RLE en une boucle }
  Rv := RevBuf; I := 0;
  While SP > 0 Do Begin Dec(SP); Rv^[I] := St^[SP]; Inc(I); End;
  RleBlock(Rv, I);
 End Else Begin
  Ob := OutBuf; OP := OutPos;
  While SP > 0 Do Begin
   Dec(SP);
   If OP >= IOBUFSZ Then Begin OutPos := OP; FlushOut; OP := 0; End;
   Ob^[OP] := St^[SP]; Inc(OP);
  End;
  OutPos := OP;
 End;
 LZW_StackP := 0;
End;

Procedure D_LZW(MaxBits: Byte; UseRLE: Boolean);
Var
 Code, InCode, OldCode, TblMax, SP: LongInt;
 FinChar: Byte;
 Pre: PLZWPrefix; Suf: PLZWSuffix; St: PLZWStack;
Begin
 Pre := LZW_Prefix; Suf := LZW_Suffix; St := LZW_Stack;
 If UseRLE Then RLEReset;
 If MaxBits = LZW_MAX_CR Then Begin
  { methode 8 : nombre de bits en tete }
  Code := InGetByte;
  If DataEnd Then Exit;
  If Code <> LZW_MAX_CR Then Begin
   Warn(Msg('fichier compress'#130' avec ' + LongStr(Code) + ' bits',
            'file packed with ' + LongStr(Code) + ' bits'));
   Exit;
  End;
 End;
 LZW_InitState(MaxBits);
 TblMax := LongInt(1) Shl MaxBits;
 Code := LZW_ReadCode;
 If Code < 0 Then Exit;
 OldCode := Code;
 FinChar := Code And $FF;
 LZW_Out(FinChar, UseRLE);
 Repeat
  Code := LZW_ReadCode;
  If Code < 0 Then Break;
  If Code = LZW_CLEAR Then Begin
   LZW_ClearFlg := True;
   LZW_NextCode := LZW_FIRST_CODE - 1;
   Code := LZW_ReadCode;
   If Code < 0 Then Break;
  End;
  InCode := Code;
  SP := 0;
  If Code >= LZW_NextCode Then Begin
   If Code > LZW_NextCode Then Begin
    Warn(Msg('flux LZW ab'#140'm'#130, 'corrupted LZW stream'));
    Exit;
   End;
   St^[0] := FinChar; SP := 1;
   Code := OldCode;
  End;
  While Code >= 256 Do Begin
   If SP >= LZW_TBLSZ_SQUASH - 1 Then Begin
    Warn(Msg('flux LZW ab'#140'm'#130, 'corrupted LZW stream')); Exit;
   End;
   St^[SP] := Suf^[Code]; Inc(SP);
   Code := Pre^[Code];
  End;
  FinChar := Suf^[Code];
  St^[SP] := FinChar; Inc(SP);     { sorti le premier }
  LZW_StackP := SP;
  LZW_EmitStack(UseRLE);
  If LZW_NextCode < TblMax Then Begin
   Pre^[LZW_NextCode] := OldCode;
   Suf^[LZW_NextCode] := FinChar;
   Inc(LZW_NextCode);
  End;
  OldCode := InCode;
 Until False;
End;

{ ===== Methodes 5, 6, 7 : ancien Crunch d'ARC ==========================
  Codes de 12 bits (deux codes dans trois octets, poids fort d'abord).
  Le code d'une chaine est sa place dans une table de 4096 entrees,
  choisie par une fonction de hachage (milieu du carre pour 5 et 6,
  multiplication par 15073 pour 7) ; une collision est mise au bout de
  la liste de l'entree, dans la premiere place libre a partir de la
  derniere de la liste + 101. LZW_Prefix et LZW_Suffix servent de
  table (predecesseur et suivant).                                     }

Function OC_Hash(Pred: LongInt; Foll: Byte): LongInt;
Var V, A, B, T: LongInt;
Begin
 V := (Pred + Foll) And $FFFF;
 If OC_NewHash Then
  OC_Hash := ((V And $FFF) * 15073) And $FFF
 Else Begin
  { bits 6 a 17 du carre de (V or 800h), sans depasser 32 bits }
  V := V Or $800;
  A := V Shr 8; B := V And $FF;
  T := (((A * A) And 3) Shl 16) + (((2 * A * B) And 1023) Shl 8) + B * B;
  OC_Hash := (T Shr 6) And $FFF;
 End;
End;

Procedure OC_Add(Pred: LongInt; Foll: Byte);
Var L, T: LongInt;
Begin
 L := OC_Hash(Pred, Foll);
 If OC_Used^[L] Then Begin
  While OC_Next^[L] <> 0 Do L := OC_Next^[L];
  T := (L + 101) And $FFF;
  While OC_Used^[T] Do Begin
   Inc(T);
   If T = OC_TABSIZE Then T := 0;
  End;
  OC_Next^[L] := T;
  L := T;
 End;
 OC_Used^[L] := True;
 OC_Next^[L] := 0;
 LZW_Prefix^[L] := Pred;
 LZW_Suffix^[L] := Foll;
End;

Function OC_GetCode: LongInt;
Var B0, B1: Byte;
Begin
 OC_GetCode := -1;
 If Not OC_Half Then Begin
  B0 := InGetByte; If DataEnd Then Exit;
  B1 := InGetByte; If DataEnd Then Exit;
  OC_Hold := B1;
  OC_Half := True;
  OC_GetCode := (LongInt(B0) Shl 4) Or (B1 Shr 4);
 End Else Begin
  B0 := InGetByte; If DataEnd Then Exit;
  OC_Half := False;
  OC_GetCode := (LongInt(OC_Hold And $0F) Shl 8) Or B0;
 End;
End;

Procedure D_OldCrunch(NewHash, UseRLE: Boolean);
Var
 I, Code, NewCode, OldCode, CodeLeft: LongInt;
 FinChar: Byte;
Begin
 If UseRLE Then RLEReset;
 OC_NewHash := NewHash;
 OC_Half := False;
 FillChar(OC_Used^, SizeOf(TOCUsed), 0);
 FillChar(OC_Next^, SizeOf(TOCNext), 0);
 For I := 0 To 255 Do OC_Add(OC_NOPRED, I);
 CodeLeft := OC_TABSIZE - 256;
 LZW_StackP := 0;
 Code := OC_GetCode;
 If Code < 0 Then Exit;
 OldCode := Code;
 FinChar := LZW_Suffix^[OldCode];
 LZW_Out(FinChar, UseRLE);
 Repeat
  Code := OC_GetCode;
  If Code < 0 Then Break;
  NewCode := Code;
  If Not OC_Used^[Code] Then Begin
   Code := OldCode;
   LZW_Stack^[LZW_StackP] := FinChar; Inc(LZW_StackP);
  End;
  While LZW_Prefix^[Code] <> OC_NOPRED Do Begin
   If LZW_StackP >= OC_TABSIZE Then Begin
    Warn(Msg('flux Crunch ab'#140'm'#130, 'corrupted crunch stream')); Exit;
   End;
   LZW_Stack^[LZW_StackP] := LZW_Suffix^[Code]; Inc(LZW_StackP);
   Code := LZW_Prefix^[Code];
  End;
  FinChar := LZW_Suffix^[Code];
  LZW_Out(FinChar, UseRLE);
  While LZW_StackP > 0 Do Begin
   Dec(LZW_StackP);
   LZW_Out(LZW_Stack^[LZW_StackP], UseRLE);
  End;
  If CodeLeft > 0 Then Begin
   OC_Add(OldCode, FinChar);
   Dec(CodeLeft);
  End;
  OldCode := NewCode;
 Until False;
End;

{ ===== Aiguillage de la decompression ================================== }

Function Decompress(Var Hdr: TFileHdr): Boolean;
Begin
 ResetCRC;
 OutPos := 0;
 OutSize := 0;
 RLEReset;
 ResetCrypt;
 CryptOn := Sw_Crypt And (Length(Password) > 0);
 InLeft := Hdr.CompSize;
 DataEnd := False;
 Decompress := True;
 Case Hdr.Method Of
  M_OLD, M_STORE : D_Stored(Hdr.CompSize);
  M_PACK         : D_Pack;
  M_SQ           : D_Squeeze;
  M_CR5          : D_OldCrunch(False, False);
  M_CR6          : D_OldCrunch(False, True);
  M_CR7          : D_OldCrunch(True,  True);
  M_CR8          : D_LZW(LZW_MAX_CR, True);
  M_SQUASH       : D_LZW(LZW_MAX_SQUASH, False);
 Else
  Warn(Msg('m'#130'thode inconnue : ', 'unknown method: ') + LongStr(Hdr.Method));
  Decompress := False;
 End;
 FlushOut;
End;

{ ===== Lecture de l'en-tete ============================================ }

Function ReadHeader(Var Hdr: TFileHdr): Boolean;
Var Mark, M, B: Byte; I: Byte; NameEnd: Boolean;
Begin
 ReadHeader := False;
 Mark := InGetByteRaw;
 If InEnd Then Exit;
 If Mark <> ARC_MARK Then Begin
  Warn(Msg('marqueur ARC absent (', 'bad archive mark (') + LongStr(Mark) + ')');
  Exit;
 End;
 M := InGetByteRaw;
 Hdr.Method := M;
 If M = M_END Then Begin ReadHeader := True; Exit; End;
 { methodes au-dela de 9 (PAK, ARC 6) : meme en-tete ; l'entree est
   listee et sautee }
 If M > $7F Then Begin
  Warn(Msg('m'#130'thode non prise en charge : ', 'unsupported method: ') + LongStr(M));
  Exit;
 End;
 Hdr.Name := '';
 NameEnd := False;
 For I := 0 To 12 Do Begin
  B := InGetByteRaw;
  If B = 0 Then NameEnd := True;     { la suite du nom n'est pas lue }
  If Not NameEnd And (Length(Hdr.Name) < 12) Then
   Hdr.Name := Hdr.Name + Char(B);
 End;
 Hdr.CompSize := InGetLong;
 Hdr.Date     := InGetWord;
 Hdr.Time     := InGetWord;
 Hdr.CRC      := InGetWord;
 If Hdr.Method = M_OLD Then Hdr.OrigSize := Hdr.CompSize
                       Else Hdr.OrigSize := InGetLong;
 If InEnd Or (Hdr.CompSize < 0) Then Begin
  Warn(Msg('en-t'#136'te tronqu'#130, 'truncated header'));
  Exit;
 End;
 ReadHeader := True;
End;

{ ===== Ecriture de l'archive =========================================== }

Var
 WrF : File;
 WrBuf : PIOBuf;
 WrPos : LongInt;
 WrCryptIdx : Word;
 WrCryptOn  : Boolean;
 WrCrypt    : Boolean;        { WrCryptOn avec un mot de passe (EncodeAs) }
 EncSize : LongInt;          { octets de donnees ecrits pour l'entree }

Procedure WrFlush;
Begin
 If WrPos > 0 Then Begin
  BlockWrite(WrF, WrBuf^, WrPos);
  WrPos := 0;
 End;
End;

Procedure WrByte(B: Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If WrPos >= IOBUFSZ Then WrFlush;
 WrBuf^[WrPos] := B; Inc(WrPos);
End;

{ Octet de donnees : chiffre, compte dans la taille compressee }
Procedure WrData(B: Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If WrCrypt Then Begin
  B := B Xor Byte(Password[(WrCryptIdx Mod Length(Password)) + 1]);
  Inc(WrCryptIdx);
 End;
 If WrPos >= IOBUFSZ Then WrFlush;
 WrBuf^[WrPos] := B; Inc(WrPos);
 Inc(EncSize);
End;

{ N octets de donnees de P^ (par blocs sans chiffrement) }
Procedure WrBlock(P: PPakBuf; N: LongInt);{$IFDEF OS2PC}Register;{$ENDIF}
Var I, K: LongInt;
Begin
 If WrCrypt Then Begin
  For I := 0 To N - 1 Do WrData(P^[I]);
  Exit;
 End;
 I := 0;
 While I < N Do Begin
  If WrPos >= IOBUFSZ Then WrFlush;
  K := N - I;
  If K > IOBUFSZ - WrPos Then K := IOBUFSZ - WrPos;
  Move(P^[I], WrBuf^[WrPos], K);
  Inc(WrPos, K); Inc(I, K);
 End;
 Inc(EncSize, N);
End;

Procedure WrWord(W: Word); Begin WrByte(W And $FF); WrByte((W Shr 8) And $FF); End;
Procedure WrLong(L: LongInt);
Begin
 WrByte(Byte(L And $FF));
 WrByte(Byte((L Shr 8) And $FF));
 WrByte(Byte((L Shr 16) And $FF));
 WrByte(Byte((L Shr 24) And $FF));
End;

Procedure WriteHeader(Const Hdr: TFileHdr);
Var I: Byte; NameOut: Str13;
Begin
 WrByte(ARC_MARK);
 WrByte(Hdr.Method);
 NameOut := Hdr.Name;
 If Length(NameOut) > 12 Then NameOut[0] := Char(12);
 For I := 1 To Length(NameOut) Do WrByte(Ord(NameOut[I]));
 For I := Length(NameOut) + 1 To 13 Do WrByte(0);
 WrLong(Hdr.CompSize);
 WrWord(Hdr.Date);
 WrWord(Hdr.Time);
 WrWord(Hdr.CRC);
 If Hdr.Method <> M_OLD Then WrLong(Hdr.OrigSize);
End;

Procedure WriteEOA;
Begin
 WrByte(ARC_MARK); WrByte(M_END);
End;

{ ===== Lecture du fichier a compresser ================================= }

Var
 Src : File;
 SrcBuf : PIOBuf;
 PakBuf : PPakBuf;             { sortie du RLE d'un morceau }

{ ===== Codeur RLE (methodes 3 et 8) ====================================
  Une suite de 3 a 255 octets egaux devient octet, DLE, nombre ; un
  DLE du fichier devient DLE, 0. Le resultat va dans l'archive
  (methode 3), dans le LZW (methode 8) ou n'est que compte (taille
  qu'aurait la methode 3 : choix de la methode). Le codage se fait par
  morceaux de NCRCHUNK octets (au plus 2 * NCRCHUNK + 3 octets
  produits) dans PakBuf, comme ncr_buf d'ARC.                          }

Const
 NCRCHUNK = IOBUFSZ Div 2;

Var
 RE_Count   : LongInt;      { octets produits par le RLE }
 RE_Last    : Byte;
 RE_Run     : LongInt;
 RE_HasLast : Boolean;

Procedure RE_Reset;
Begin RE_Count := 0; RE_HasLast := False; RE_Run := 0; RE_Last := 0; End;

{ RLE de N octets de P^ (N <= NCRCHUNK) dans PakBuf^ ; Fin : vide aussi
  la suite en cours. Rend le nombre d'octets produits. }
Function NcrBlock(P: PIOBuf; N: LongInt; Fin: Boolean): LongInt;
Var I, O, Run: LongInt; Q: PPakBuf; Last, B: Byte; Has: Boolean;
Begin
 Q := PakBuf; O := 0;
 Run := RE_Run; Last := RE_Last; Has := RE_HasLast;
 For I := 0 To N - 1 Do Begin
  B := P^[I];
  { Last n'est jamais DLE : B = Last exclut B = DLE }
  If Has And (B = Last) And (Run < 255) Then Inc(Run)
  Else Begin
   If Has Then Begin
    If Run < 3 Then Begin
     Q^[O] := Last; Inc(O);
     If Run = 2 Then Begin Q^[O] := Last; Inc(O); End;
    End Else Begin
     Q^[O] := Last; Q^[O + 1] := DLE_MARK; Q^[O + 2] := Byte(Run);
     Inc(O, 3);
    End;
   End;
   If B = DLE_MARK Then Begin
    Q^[O] := DLE_MARK; Q^[O + 1] := 0; Inc(O, 2);
    Has := False;
   End Else Begin
    Last := B; Run := 1; Has := True;
   End;
  End;
 End;
 If Fin And Has Then Begin
  If Run < 3 Then Begin
   Q^[O] := Last; Inc(O);
   If Run = 2 Then Begin Q^[O] := Last; Inc(O); End;
  End Else Begin
   Q^[O] := Last; Q^[O + 1] := DLE_MARK; Q^[O + 2] := Byte(Run);
   Inc(O, 3);
  End;
  Has := False;
 End;
 RE_Run := Run; RE_Last := Last; RE_HasLast := Has;
 Inc(RE_Count, O);
 NcrBlock := O;
End;

{ ===== Compression : methodes 8 et 9 (LZW de compress) =================
  Table par hachage ouvert (comme compress) ; un code ecrit par chaine
  absente de la table, qui l'y ajoute ; la largeur passe a n + 1 bits
  apres le code qui remplit la largeur n. Table pleine : tous les
  2048 octets lus (10000 pour Squashed), le taux de compression est
  compare au precedent ; s'il baisse, le code CLEAR (256) vide la
  table. Les octets produits sont comptes par groupes de huit codes,
  en partant de 1 (l'octet du nombre de bits) pour Crunched : les
  memes regles qu'ARC 5.21 (cl_block), donc les memes donnees.
  Hachage de compress : (octet Shl 5) Xor prefixe (< 8192 < 9001),
  puis sondage a pas fixe (taille premiere : toute la table est vue).
  La place d'une chaine dans la table ne change pas les codes ecrits. }

Var
 LZWE_Hash : PEncHash;
 LZWE_Code : PEncCode;
 LZWE_FreeEnt : LongInt;
 LZWE_Ent     : LongInt;
 LZWE_BitBuf  : LongInt;
 LZWE_BitCnt  : LongInt;
 LZWE_Bits    : LongInt;
 LZWE_MaxBits : LongInt;
 LZWE_MaxCode : LongInt;
 LZWE_First   : Boolean;
 LZWE_CodeCount : LongInt;  { codes ecrits a la largeur courante }
 LZWE_InCount : LongInt;    { octets recus }
 LZWE_BytesOut : LongInt;   { octets des groupes de huit codes ecrits }
 LZWE_Checkpoint : LongInt;
 LZWE_Gap : LongInt;
 LZWE_Ratio : LongInt;

Procedure LZWE_OutBits(Code: LongInt);{$IFDEF OS2PC}Register;{$ENDIF}
Var BB, BC: LongInt;
Begin
 BB := LZWE_BitBuf Or (Code Shl LZWE_BitCnt);
 BC := LZWE_BitCnt + LZWE_Bits;
 Inc(LZWE_CodeCount);
 If (LZWE_CodeCount And 7) = 0 Then Inc(LZWE_BytesOut, LZWE_Bits);
 If WrCrypt Then Begin
  While BC >= 8 Do Begin
   WrData(Byte(BB And $FF));
   BB := BB Shr 8; Dec(BC, 8);
  End;
 End Else
  While BC >= 8 Do Begin
   If WrPos >= IOBUFSZ Then WrFlush;
   WrBuf^[WrPos] := Byte(BB And $FF); Inc(WrPos);
   Inc(EncSize);
   BB := BB Shr 8; Dec(BC, 8);
  End;
 LZWE_BitBuf := BB; LZWE_BitCnt := BC;
End;

Procedure LZWE_BumpBits;
Begin
 While (LZWE_CodeCount And 7) <> 0 Do
  LZWE_OutBits(0);
 Inc(LZWE_Bits);
 LZWE_CodeCount := 0;
End;

Procedure LZWE_FlushBits;
Begin
 While LZWE_BitCnt > 0 Do Begin
  WrData(Byte(LZWE_BitBuf And $FF));
  LZWE_BitBuf := LZWE_BitBuf Shr 8;
  If LZWE_BitCnt < 8 Then LZWE_BitCnt := 0 Else Dec(LZWE_BitCnt, 8);
 End;
End;

Procedure LZWE_Init(MaxBits: Byte);
Var I: LongInt;
Begin
 LZWE_MaxBits := MaxBits;
 LZWE_MaxCode := (LongInt(1) Shl MaxBits) - 1;
 LZWE_Bits := LZW_INIT_BITS;
 LZWE_FreeEnt := LZW_FIRST_CODE;
 LZWE_BitBuf := 0;
 LZWE_BitCnt := 0;
 LZWE_CodeCount := 0;
 LZWE_First := True;
 LZWE_InCount := 0;
 If MaxBits = LZW_MAX_CR Then Begin
  LZWE_BytesOut := 1;           { l'octet du nombre de bits }
  LZWE_Gap := 2048;
 End Else Begin
  LZWE_BytesOut := 0;
  LZWE_Gap := 10000;
 End;
 LZWE_Checkpoint := LZWE_Gap;
 LZWE_Ratio := 0;
 For I := 0 To LZWENC_HASHSIZE - 1 Do LZWE_Hash^[I] := -1;
End;

{ Table pleine : vider la table si le taux de compression baisse }
Procedure LZWE_ClBlock;
Var Rat, I: LongInt;
Begin
 LZWE_Checkpoint := LZWE_InCount + LZWE_Gap;
 If LZWE_InCount > $007FFFFF Then Begin
  Rat := LZWE_BytesOut Shr 8;
  If Rat = 0 Then Rat := $7FFFFFFF Else Rat := LZWE_InCount Div Rat;
 End Else If LZWE_BytesOut > 0 Then
  Rat := (LZWE_InCount Shl 8) Div LZWE_BytesOut
 Else Rat := $7FFFFFFF;
 If Rat > LZWE_Ratio Then LZWE_Ratio := Rat
 Else Begin
  LZWE_Ratio := 0;
  For I := 0 To LZWENC_HASHSIZE - 1 Do LZWE_Hash^[I] := -1;
  LZWE_FreeEnt := LZW_FIRST_CODE;
  LZWE_OutBits(LZW_CLEAR);
  While (LZWE_CodeCount And 7) <> 0 Do LZWE_OutBits(0);
  LZWE_Bits := LZW_INIT_BITS;
  LZWE_CodeCount := 0;
 End;
End;

{ Chaine absente : ecrit le prefixe, ajoute la chaine (place H) ou
  vide la table au besoin. Hors de la boucle de LzweBlock. }
Procedure LZWE_Miss(H, FCode: LongInt);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 LZWE_OutBits(LZWE_Ent);
 If LZWE_FreeEnt <= LZWE_MaxCode Then Begin
  LZWE_Hash^[H] := FCode;
  LZWE_Code^[H] := LZWE_FreeEnt;
  Inc(LZWE_FreeEnt);
  { meme moment que compress : apres le code ecrit quand la table
    atteint 2^n entrees (lecture : free_ent > maxcode) }
  If (LZWE_FreeEnt > (LongInt(1) Shl LZWE_Bits)) And
     (LZWE_Bits < LZWE_MaxBits) Then
   LZWE_BumpBits;
 End Else If LZWE_InCount >= LZWE_Checkpoint Then
  LZWE_ClBlock;
End;

{ LZW de N octets de P^ : la boucle de compress, chaine courante (Ent)
  et place dans la table en variables locales (registres) }
Procedure LzweBlock(P: PPakBuf; N: LongInt);
Var I, Ent, FCode, H, Disp, C, V: LongInt; Hs: PEncHash; Sh: Byte;
Begin
 If N <= 0 Then Exit;
 I := 0;
 If LZWE_First Then Begin
  Inc(LZWE_InCount);
  LZWE_Ent := P^[0]; LZWE_First := False; I := 1;
 End;
 Hs := LZWE_Hash; Sh := LZWE_MaxBits;
 Ent := LZWE_Ent;
 While I < N Do Begin
  C := P^[I]; Inc(I);
  Inc(LZWE_InCount);
  FCode := (C Shl Sh) Or Ent;
  H := (C Shl 5) Xor Ent;
  V := Hs^[H];
  If V = FCode Then Ent := LZWE_Code^[H]
  Else Begin
   If V <> -1 Then Begin
    If H = 0 Then Disp := 1 Else Disp := LZWENC_HASHSIZE - H;
    Repeat
     H := H - Disp;
     If H < 0 Then H := H + LZWENC_HASHSIZE;
     V := Hs^[H];
    Until (V = FCode) Or (V = -1);
   End;
   If V = FCode Then Ent := LZWE_Code^[H]
   Else Begin
    LZWE_Ent := Ent;
    LZWE_Miss(H, FCode);
    Ent := C;
   End;
  End;
 End;
 LZWE_Ent := Ent;
End;

Procedure LZWE_Finish;
Begin
 If Not LZWE_First Then LZWE_OutBits(LZWE_Ent);
 LZWE_FlushBits;
End;

{ Ecrit les donnees de Hdr selon la methode M (en-tete non compris) :
  2 stocke, 3 Packed (RLE), 8 Crunched (octet 12, RLE puis LZW de 9 a
  12 bits), 9 Squashed (LZW de 9 a 13 bits, le RLE n'est que compte).
  Le fichier est lu par blocs ; CRC par bloc ; RE_Count = taille
  qu'aurait la methode 3. }
Procedure EncodeAs(Var Hdr: TFileHdr; M: Byte);
Var R: Word; I, K, N: LongInt;
Begin
 EncSize := 0;
 WrCryptIdx := 0;
 WrCrypt := WrCryptOn And (Length(Password) > 0);
 If (M <> M_STORE) And (M <> M_PACK) And (M <> M_SQUASH) Then M := M_CR8;
 Hdr.Method := M;
 Hdr.OrigSize := 0;
 ResetCRC;
 Seek(Src, 0);
 RE_Reset;
 If M = M_CR8 Then Begin
  WrData(LZW_MAX_CR);               { nombre de bits, comme ARC }
  LZWE_Init(LZW_MAX_CR);
 End Else If M = M_SQUASH Then
  LZWE_Init(LZW_MAX_SQUASH);
 Repeat
  BlockRead(Src, SrcBuf^, IOBUFSZ, R);
  If R = 0 Then Break;
  CrcBlock(SrcBuf, R);
  Inc(Hdr.OrigSize, R);
  If M = M_STORE Then
   WrBlock(PPakBuf(SrcBuf), R)
  Else Begin
   If M = M_SQUASH Then LzweBlock(PPakBuf(SrcBuf), R);
   I := 0;
   While I < R Do Begin
    K := R - I;
    If K > NCRCHUNK Then K := NCRCHUNK;
    N := NcrBlock(PIOBuf(@SrcBuf^[I]), K, False);
    If M = M_PACK Then WrBlock(PakBuf, N)
    Else If M = M_CR8 Then LzweBlock(PakBuf, N);
    Inc(I, K);
   End;
  End;
 Until False;
 If M <> M_STORE Then Begin
  N := NcrBlock(SrcBuf, 0, True);
  If M = M_PACK Then WrBlock(PakBuf, N)
  Else Begin
   If M = M_CR8 Then LzweBlock(PakBuf, N);
   LZWE_Finish;
  End;
 End;
 Hdr.CRC := CRC;
 Hdr.CompSize := EncSize;
End;

{ ===== Ajout d'un fichier ============================================== }

Function MethodName(M: Byte): Str13;
Begin
 Case M Of
  M_OLD, M_STORE : MethodName := '   --   ';
  M_PACK   : MethodName := ' Packed ';
  M_SQ     : MethodName := 'Squeezed';
  M_CR5, M_CR6, M_CR7, M_CR8 : MethodName := 'Crunched';
  M_SQUASH : MethodName := 'Squashed';
 Else MethodName := '   ??   ';
 End;
End;

{ Compresse SrcName dans l'archive en ecriture sous le nom ArcName.
  Rend False si le fichier ne s'ouvre pas. KeepDT : garder Hdr.Date et
  Hdr.Time (conversion) au lieu de la date du fichier. }
Function CompressFile(Var Hdr: TFileHdr; Const SrcName: Str255;
                      Const ArcName: Str13; KeepDT: Boolean): Boolean;
Var
 BasePos, TryPos: LongInt;
 FT: LongInt;
 OldMode: Byte;
 PackSize: LongInt;
 Best: Byte;
 Done: Boolean;
Begin
 CompressFile := False;
 Hdr.Name := UpStr(ArcName);
 Assign(Src, SrcName);
 OldMode := FileMode; FileMode := 0;
 Reset(Src, 1);
 FileMode := OldMode;
 If IOResult <> 0 Then Begin
  Warn(Msg('impossible de lire ', 'cannot read ') + SrcName);
  Exit;
 End;
 If Not KeepDT Then Begin
  GetFTime(Src, FT);
  Hdr.Date := Word(FT Shr 16);
  Hdr.Time := Word(FT And $FFFF);
 End;
 WrFlush;
 BasePos := FilePos(WrF);
 Hdr.Method := M_STORE; Hdr.CompSize := 0; Hdr.OrigSize := 0; Hdr.CRC := 0;
 WriteHeader(Hdr);               { a recrire a la fin }
 WrFlush;
 TryPos := FilePos(WrF);

 Done := False;
 If Sw_Store Then Best := M_STORE
 Else If Sw_Method <> 0 Then Best := Sw_Method
 Else Begin
  { choix d'ARC : Crunched (ou Squashed), sinon Packed, sinon stocke }
  If Sw_Squash Then EncodeAs(Hdr, M_SQUASH) Else EncodeAs(Hdr, M_CR8);
  Done := True;
  PackSize := RE_Count;
  If (Hdr.CompSize <= PackSize) And (Hdr.CompSize < Hdr.OrigSize) Then
   Best := Hdr.Method
  Else If PackSize < Hdr.OrigSize Then Best := M_PACK
  Else Best := M_STORE;
  If Best <> Hdr.Method Then Begin
   { recommencer avec la methode plus courte }
   WrFlush;
   Seek(WrF, TryPos);
   Done := False;
  End;
 End;
 If Not Done Then EncodeAs(Hdr, Best);
 WrFlush;
 Seek(WrF, TryPos + Hdr.CompSize);
 Truncate(WrF);
 Close(Src);

 { en-tete avec les bonnes valeurs }
 Seek(WrF, BasePos);
 WriteHeader(Hdr);
 WrFlush;
 Seek(WrF, TryPos + Hdr.CompSize);
 CompressFile := True;
End;

{ ===== Affichage ======================================================= }

Function Pad02(N: Word): Str13;
Var S: Str13;
Begin Str(N, S); If N < 10 Then S := '0' + S; Pad02 := S; End;

{ Date comme ARC (29 Dec 26) et heure (1:53p ; en francais 13:53) }
Procedure FormatDateTime(D, T: Word; Var DS, TS: Str13);
Const
 MonEn: Array[1..12] of String[3] = ('Jan','Feb','Mar','Apr','May','Jun',
                                     'Jul','Aug','Sep','Oct','Nov','Dec');
 MonFr: Array[1..12] of String[3] = ('jan','f'#130'v','mar','avr','mai','jun',
                                     'jul','ao'#150,'sep','oct','nov','d'#130'c');
Var Y, Mo, Da, H, Mi: Word; S: Str13;
Begin
 Y := (1980 + (D Shr 9)) Mod 100; Mo := (D Shr 5) And $0F; Da := D And $1F;
 H := T Shr 11; Mi := (T Shr 5) And $3F;
 If (Mo < 1) Or (Mo > 12) Then Mo := 1;
 Str(Da:2, S);
 If Language = _English Then DS := S + ' ' + MonEn[Mo] + ' ' + Pad02(Y)
                        Else DS := S + ' ' + MonFr[Mo] + ' ' + Pad02(Y);
 If Language = _English Then Begin
  If H >= 12 Then S := 'p' Else S := 'a';
  If H > 12 Then Dec(H, 12);
  If H = 0 Then H := 12;
  TS := PadLeft(LongStr(H) + ':' + Pad02(Mi) + S, 6);
 End Else
  TS := PadLeft(LongStr(H) + ':' + Pad02(Mi), 6);
End;

{ ===== Motifs de noms ================================================== }

Var
 ArgNames : Array[1..MAX_NAMES] of Str80;
 ArgUsed  : Array[1..MAX_NAMES] of Boolean;   { motif qui a servi }
 ArgCount : Integer;

Function MatchPattern(Const Pat, S: Str13): Boolean;
Var I, J: Integer; P, X: Str13;
Begin
 P := Pat; X := S;
 I := 1; J := 1;
 While (I <= Length(P)) And (J <= Length(X)) Do Begin
  If P[I] = '?' Then Begin Inc(I); Inc(J); Continue; End;
  If P[I] = '*' Then Begin
   If I = Length(P) Then Begin MatchPattern := True; Exit; End;
   Inc(I);
   While J <= Length(X) Do Begin
    If MatchPattern(Copy(P, I, 255), Copy(X, J, 255)) Then Begin
     MatchPattern := True; Exit;
    End;
    Inc(J);
   End;
   MatchPattern := False; Exit;
  End;
  If P[I] <> X[J] Then Begin MatchPattern := False; Exit; End;
  Inc(I); Inc(J);
 End;
 While (I <= Length(P)) And ((P[I] = '*') Or (P[I] = '?')) Do Inc(I);
 MatchPattern := (I > Length(P)) And (J > Length(X));
End;

{ Nom de l'archive correspondant a un motif (a la DOS : un nom sans
  point se lit aussi avec un point final, pour *.* ou *.) }
Function NameMatch(Const Pat, N: Str13): Boolean;
Var P, X: Str13;
Begin
 P := UpStr(Pat); X := UpStr(N);
 If MatchPattern(P, X) Then NameMatch := True
 Else If Pos('.', X) = 0 Then NameMatch := MatchPattern(P, X + '.')
 Else NameMatch := False;
End;

Function NameSelected(Const N: Str13): Boolean;
Var I: Integer; R: Boolean;
Begin
 If ArgCount = 0 Then Begin NameSelected := True; Exit; End;
 R := False;
 For I := 1 To ArgCount Do
  If NameMatch(StripPath(ArgNames[I]), N) Then Begin
   R := True; ArgUsed[I] := True;
  End;
 NameSelected := R;
End;

{ Motifs qui ne correspondent a aucune entree de l'archive }
Procedure WarnUnused;
Var I: Integer;
Begin
 For I := 1 To ArgCount Do
  If Not ArgUsed[I] Then
   Warn(Msg('aucune entr'#130'e ne correspond '#133' ', 'no match for ') + ArgNames[I]);
End;

{ ===== Liste (l, v) ==================================================== }

Procedure CmdList(Verbose: Boolean);
Var Hdr: TFileHdr;
    DS, TS: Str13;
    TotComp, TotOrig: LongInt;
    Count: LongInt;
Begin
 If Verbose Then Begin
  WriteLn(Msg('Nom           Taille    Stockage   TC   Archiv'#130'   Date       Heure   CRC',
              'Name          Length    Stowage    SF   Size now  Date       Time    CRC'));
  WriteLn('============  ========  ========  ====  ========  =========  ======  ====');
 End Else Begin
  WriteLn(Msg('Nom           Taille    Date', 'Name          Length    Date'));
  WriteLn('============  ========  =========');
 End;
 TotComp := 0; TotOrig := 0; Count := 0;
 Repeat
  If Not ReadHeader(Hdr) Then Break;
  If Hdr.Method = M_END Then Break;
  If NameSelected(Hdr.Name) Then Begin
   FormatDateTime(Hdr.Date, Hdr.Time, DS, TS);
   If Verbose Then
    WriteLn(PadRight(Hdr.Name, 12), '  ',
            PadLeft(LongStr(Hdr.OrigSize), 8), '  ',
            MethodName(Hdr.Method), '  ',
            PadLeft(LongStr(Ratio(Hdr.CompSize, Hdr.OrigSize)) + '%', 4), '  ',
            PadLeft(LongStr(Hdr.CompSize), 8), '  ',
            DS, '  ', TS, '  ', HexWord(Hdr.CRC))
   Else
    WriteLn(PadRight(Hdr.Name, 12), '  ',
            PadLeft(LongStr(Hdr.OrigSize), 8), '  ', DS);
   Inc(TotComp, Hdr.CompSize);
   Inc(TotOrig, Hdr.OrigSize);
   Inc(Count);
  End;
  ArcSeek(ArcPos + Hdr.CompSize);
 Until False;
 If Verbose Then Begin
  WriteLn('        ====  ========            ====  ========');
  WriteLn(Msg('Total', 'Total'), PadLeft(LongStr(Count), 7), '  ',
          PadLeft(LongStr(TotOrig), 8), '            ',
          PadLeft(LongStr(Ratio(TotComp, TotOrig)) + '%', 4), '  ',
          PadLeft(LongStr(TotComp), 8));
 End Else Begin
  WriteLn('        ====  ========');
  WriteLn(Msg('Total', 'Total'), PadLeft(LongStr(Count), 7), '  ',
          PadLeft(LongStr(TotOrig), 8));
 End;
End;

{ ===== Extraction (x, e, p) et test (t) =============================== }

Procedure SetOutTime(Var Hdr: TFileHdr);
Begin
 SetFTime(OutF, (LongInt(Hdr.Date) Shl 16) Or Hdr.Time);
End;

Procedure CmdExtract(ToStdout, TestOnly: Boolean);
Var Hdr: TFileHdr;
    OutName: Str13;
    DataStartPos: LongInt;
    Ok: Boolean;
Begin
 Repeat
  If Not ReadHeader(Hdr) Then Break;
  If Hdr.Method = M_END Then Break;
  DataStartPos := ArcPos;
  If NameSelected(Hdr.Name) Then Begin
   OutName := StripPath(Hdr.Name);
   OutToStdout := ToStdout And Not TestOnly;
   OutFile_Open := False;
   Ok := True;
   If Not ToStdout And Not TestOnly Then Begin
    If Not Sw_NoNote Then Write(Msg('Extraction : ', 'Extracting file: '), PadRight(OutName, 13));
    Assign(OutF, OutName);
    Rewrite(OutF, 1);
    If IOResult <> 0 Then Begin
     If Not Sw_NoNote Then WriteLn;
     Warn(Msg('impossible de cr'#130'er ', 'cannot create ') + OutName);
     Ok := False;
    End Else OutFile_Open := True;
   End Else If TestOnly And Not Sw_NoNote Then
    Write(Msg('Test : ', 'Testing file: '), PadRight(OutName, 13));
   If Ok Then Begin
    Decompress(Hdr);
    If OutFile_Open Then Begin
     SetOutTime(Hdr);
     Close(OutF);
     OutFile_Open := False;
    End;
    If (CRC = Hdr.CRC) And (OutSize = Hdr.OrigSize) Then Begin
     If TestOnly Then Begin
      If Not Sw_NoNote Then WriteLn(Msg('correct', 'okay'));
      Inc(N_Tested);
     End Else If Not ToStdout Then Begin
      If Not Sw_NoNote Then WriteLn(Hdr.OrigSize, Msg(' octets', ' bytes'));
      Inc(N_Extracted);
     End;
    End Else Begin
     If Not Sw_NoNote And Not ToStdout Then WriteLn;
     Warn(OutName + Msg(' : erreur de CRC ou de taille (CRC ',
                       ': bad CRC or length (CRC ') + HexWord(CRC) + ' / ' +
          HexWord(Hdr.CRC) + ', ' + LongStr(OutSize) + ' / ' +
          LongStr(Hdr.OrigSize) + ')');
    End;
   End;
  End;
  ArcSeek(DataStartPos + Hdr.CompSize);
 Until False;
End;

{ ===== Commandes qui recrivent l'archive =============================== }

Var
 FileList : PFileList;      { fichiers a ajouter (chemin complet) }
 FileArc  : PFileArc;       { leur nom dans l'archive }
 FileDone : PFileFlag;      { 0 = absent de l'archive, 1 = garde, 2 = ecrit }
 FileCount : Integer;
 ArchiveName : Str255;
 TmpArcName  : Str255;

Procedure CopyOneEntry(Var Hdr: TFileHdr);
Var Left, K: LongInt;
Begin
 WriteHeader(Hdr);
 { par blocs, du tampon de lecture au tampon d'ecriture }
 Left := Hdr.CompSize;
 While Left > 0 Do Begin
  If InPos >= InCnt Then Begin
   InRefill;
   If InEnd Then Begin
    { archive tronquee : des zeros, comme avant }
    While Left > 0 Do Begin WrByte(0); Dec(Left); End;
    Exit;
   End;
  End;
  K := InCnt - InPos;
  If K > Left Then K := Left;
  If WrPos >= IOBUFSZ Then WrFlush;
  If K > IOBUFSZ - WrPos Then K := IOBUFSZ - WrPos;
  Move(InBuf^[InPos], WrBuf^[WrPos], K);
  Inc(InPos, K); Inc(WrPos, K); Dec(Left, K);
 End;
End;

Procedure SkipEntryData(Var Hdr: TFileHdr);
Begin
 ArcSeek(ArcPos + Hdr.CompSize);
End;

Procedure CmdDelete;
Var Hdr: TFileHdr;
Begin
 Repeat
  If Not ReadHeader(Hdr) Then Break;
  If Hdr.Method = M_END Then Break;
  If NameSelected(Hdr.Name) Then Begin
   If Not Sw_NoNote Then WriteLn(Msg('Suppression : ', 'Deleting file: '), Hdr.Name);
   Inc(N_Deleted);
   SkipEntryData(Hdr);
  End Else
   CopyOneEntry(Hdr);
 Until False;
 WriteEOA;
End;

Function FileAge(Const N: Str255): LongInt;
Var F: File; FT: LongInt; OldMode: Byte;
Begin
 Assign(F, N);
 OldMode := FileMode; FileMode := 0;
 Reset(F, 1);
 FileMode := OldMode;
 If IOResult <> 0 Then Begin FileAge := -1; Exit; End;
 GetFTime(F, FT);
 Close(F);
 FileAge := FT;
End;

Function HasWild(Const S: Str255): Boolean;
Begin
 HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

Procedure AddToList(Const Path: Str255);
Var N: Str13; I: Integer; F1, F2: Str255;
Begin
 N := UpStr(StripPath(Path));
 If Length(N) > 12 Then N[0] := Char(12);
 { ni l'archive elle-meme, ni le fichier temporaire }
 F1 := UpStr(FExpand(Path));
 If (F1 = UpStr(FExpand(ArchiveName))) Or (F1 = UpStr(FExpand(TmpArcName))) Then Exit;
 For I := 1 To FileCount Do
  If FileArc^[I] = N Then Begin
   F2 := UpStr(FExpand(FileList^[I]));
   If F1 <> F2 Then
    Warn(Msg('deux fichiers ont le nom ', 'two files named ') + N);
   Exit;
  End;
 If FileCount >= MAX_FILES Then Begin
  Warn(Msg('trop de fichiers (', 'too many files (') + LongStr(MAX_FILES) + ')');
  Exit;
 End;
 Inc(FileCount);
 FileList^[FileCount] := Path;
 FileArc^[FileCount] := N;
 FileDone^[FileCount] := 0;
End;

{ Liste des fichiers a ajouter : les motifs de la ligne de commande
  (jokers), ou *.* s'il n'y en a pas }
Procedure BuildFileList;
Var I: Integer; P, Dir: Str255; SR: SearchRec; Found: Boolean; J: Integer;
Begin
 FileCount := 0;
 If ArgCount = 0 Then Begin ArgCount := 1; ArgNames[1] := '*.*'; End;
 For I := 1 To ArgCount Do Begin
  P := ArgNames[I];
  Dir := '';
  For J := Length(P) DownTo 1 Do
   If (P[J] = '\') Or (P[J] = '/') Or (P[J] = ':') Then Begin
    Dir := Copy(P, 1, J); Break;
   End;
  Found := False;
  FindFirst(P, Archive Or ReadOnly Or Hidden Or SysFile, SR);
  While DosError = 0 Do Begin
   If (SR.Attr And (Directory Or VolumeID)) = 0 Then Begin
    AddToList(Dir + SR.Name);
    Found := True;
   End;
   FindNext(SR);
  End;
  {$IFDEF FPC}
  FindClose(SR);
  {$ENDIF}
  If Not Found Then
   Warn(Msg('aucun fichier ne correspond '#133' ', 'no file matches ') + P);
 End;
End;

Function ArcDateTimeAsFT(D, T: Word): LongInt;
Begin
 ArcDateTimeAsFT := (LongInt(D) Shl 16) Or T;
End;

Procedure NoteAdd(Const Verb: Str80; Var Hdr: TFileHdr);
Begin
 If Not Sw_NoNote Then
  WriteLn(Verb, PadRight(Hdr.Name, 13), Msg(' : ', ': '),
          MethodName(Hdr.Method), ' ',
          PadLeft(LongStr(Ratio(Hdr.CompSize, Hdr.OrigSize)), 3), ' %');
End;

{ Mode = 'a' ajouter (remplace si present), 'u' mettre a jour (absent
  ou plus recent), 'f' rafraichir (present et plus recent seulement),
  'm' deplacer (ajouter puis supprimer les sources) }
Procedure CmdAddLike(Mode: Char);
Var Hdr, NewHdr: TFileHdr; AddIt: Boolean;
    SrcFT: LongInt;
    I, K: Integer;
Begin
 BuildFileList;
 { Premiere passe : recopier les entrees, en remplacant celles qui
   doivent l'etre }
 Repeat
  If Not ReadHeader(Hdr) Then Break;
  If Hdr.Method = M_END Then Break;
  AddIt := False; K := 0;
  For I := 1 To FileCount Do
   If FileArc^[I] = UpStr(Hdr.Name) Then Begin K := I; Break; End;
  If K > 0 Then Begin
   FileDone^[K] := 1;
   SrcFT := FileAge(FileList^[K]);
   If SrcFT <> -1 Then
    Case Mode Of
     'a','m' : AddIt := True;
     'u','f' : AddIt := SrcFT > ArcDateTimeAsFT(Hdr.Date, Hdr.Time);
    End;
  End;
  If AddIt Then Begin
   SkipEntryData(Hdr);
   FillChar(NewHdr, SizeOf(NewHdr), 0);
   If CompressFile(NewHdr, FileList^[K], FileArc^[K], False) Then Begin
    NoteAdd(Msg('Remplacement : ', 'Replacing file: '), NewHdr);
    Inc(N_Updated);
    FileDone^[K] := 2;
   End Else Begin
    ArcSeek(ArcPos - Hdr.CompSize);   { garder l'ancienne entree }
    CopyOneEntry(Hdr);
   End;
  End Else
   CopyOneEntry(Hdr);
 Until False;

 { Seconde passe : les fichiers absents de l'archive (pas pour 'f') }
 If Mode <> 'f' Then
  For I := 1 To FileCount Do
   If FileDone^[I] = 0 Then Begin
    FillChar(NewHdr, SizeOf(NewHdr), 0);
    If CompressFile(NewHdr, FileList^[I], FileArc^[I], False) Then Begin
     NoteAdd(Msg('Ajout : ', 'Adding file: '), NewHdr);
     Inc(N_Added);
     FileDone^[I] := 2;
    End;
   End;
 WriteEOA;
End;

{ Deplacer : supprimer les sources ajoutees (apres l'ecriture) }
Procedure DeleteMoved;
Var I: Integer;
Begin
 For I := 1 To FileCount Do
  If FileDone^[I] = 2 Then Begin
   Assign(Src, FileList^[I]);
   Erase(Src);
   If IOResult = 0 Then Begin
    If Not Sw_NoNote Then WriteLn(Msg('Source supprim'#130'e : ', 'Source deleted: '), FileList^[I]);
   End Else Warn(Msg('impossible de supprimer ', 'cannot delete ') + FileList^[I]);
  End;
End;

{ Convertir : recompresser les entrees choisies (methode d'ARC ou /M) }
Procedure CmdConvert;
Var Hdr, NewHdr: TFileHdr; TmpName: Str13; DataStartPos: LongInt; Conv: Boolean;
Begin
 TmpName := 'ARCCONV.$$$';
 Repeat
  If Not ReadHeader(Hdr) Then Break;
  If Hdr.Method = M_END Then Break;
  DataStartPos := ArcPos;
  { comme ARC : toute entree choisie est recompressee (sauf si elle a
    deja la methode imposee) ; les methodes inconnues sont gardees }
  If Hdr.Method > M_SQUASH Then Conv := False
  Else If Sw_Method <> 0 Then Conv := Hdr.Method <> Sw_Method
  Else If Sw_Store Then Conv := Hdr.Method <> M_STORE
  Else Conv := True;
  If NameSelected(Hdr.Name) And Conv Then Begin
   OutToStdout := False;
   Assign(OutF, TmpName); Rewrite(OutF, 1);
   If IOResult <> 0 Then Die(Msg('impossible de cr'#130'er ', 'cannot create ') + TmpName);
   OutFile_Open := True;
   Decompress(Hdr);
   Close(OutF);
   OutFile_Open := False;
   If (CRC <> Hdr.CRC) Or (OutSize <> Hdr.OrigSize) Then Begin
    Warn(Hdr.Name + Msg(' : erreur de CRC, entr'#130'e gard'#130'e', ': bad CRC, entry kept'));
    ArcSeek(DataStartPos);
    CopyOneEntry(Hdr);
   End Else Begin
    FillChar(NewHdr, SizeOf(NewHdr), 0);
    NewHdr.Date := Hdr.Date; NewHdr.Time := Hdr.Time;
    If CompressFile(NewHdr, TmpName, Hdr.Name, True) Then Begin
     NoteAdd(Msg('Conversion : ', 'Converting file: '), NewHdr);
     Inc(N_Updated);
    End;
    ArcSeek(DataStartPos + Hdr.CompSize);
   End;
   Assign(OutF, TmpName); Erase(OutF);
   If IOResult <> 0 Then ;
  End Else
   CopyOneEntry(Hdr);
 Until False;
 WriteEOA;
End;

{ ===== Ligne de commande =============================================== }

Var
 Cmd : Char;

Procedure Usage;
Begin
 If Language = _English Then Begin
  WriteLn('ARC ', Version, ' - SEA ARC archives (.ARC): create, compress, extract, manage.');
  WriteLn;
  WriteLn('Usage: ARC {amufdxeplvtc}[bswnoq][g<password>] <archive> [<filename> ...] [/M:n]');
  WriteLn(' Where:   a   = add files to archive');
  WriteLn('          m   = move files to archive');
  WriteLn('          u   = update files in archive');
  WriteLn('          f   = freshen files in archive');
  WriteLn('          d   = delete files from archive');
  WriteLn('          x,e = extract files from archive');
  WriteLn('          p   = copy files from archive to standard output');
  WriteLn('          l   = list files in archive');
  WriteLn('          v   = verbose listing of files in archive');
  WriteLn('          t   = test archive integrity');
  WriteLn('          c   = convert entry to new packing method');
  WriteLn('          b   = retain backup copy of archive (.BAK)');
  WriteLn('          s   = suppress compression (store only)');
  WriteLn('          w   = suppress warning messages');
  WriteLn('          n   = suppress notes and comments');
  WriteLn('          o   = overwrite existing files (always done)');
  WriteLn('          q   = squash (method 9) instead of crunching');
  WriteLn('          g   = encrypt/decrypt archive entry');
  WriteLn('        /M:n  = force packing method n (2, 3, 8 or 9)');
  WriteLn('Reads methods 1 to 9; writes 2 (stored), 3 (packed), 8 (crunched)');
  WriteLn('and 9 (squashed). File names may contain * and ?.');
 End Else Begin
  WriteLn('ARC ', Version, ' - archives .ARC de SEA : cr'#130'er, compresser, extraire, g'#130'rer.');
  WriteLn;
  WriteLn('Syntaxe : ARC {amufdxeplvtc}[bswnoq][g<mot_de_passe>] archive[.ARC]');
  WriteLn('              [fichiers...] [/M:n]');
  WriteLn(' O'#151' :     a   = ajouter des fichiers '#133' l''archive');
  WriteLn('          m   = d'#130'placer des fichiers vers l''archive');
  WriteLn('          u   = mettre '#133' jour les fichiers de l''archive');
  WriteLn('          f   = rafra'#140'chir les fichiers de l''archive');
  WriteLn('          d   = supprimer des fichiers de l''archive');
  WriteLn('          x,e = extraire des fichiers de l''archive');
  WriteLn('          p   = copier des fichiers de l''archive vers la sortie standard');
  WriteLn('          l   = lister les fichiers de l''archive');
  WriteLn('          v   = liste d'#130'taill'#130'e des fichiers de l''archive');
  WriteLn('          t   = tester l''int'#130'grit'#130' de l''archive');
  WriteLn('          c   = convertir des entr'#130'es vers une nouvelle m'#130'thode');
  WriteLn('          b   = conserver une copie de l''archive (.BAK)');
  WriteLn('          s   = supprimer la compression (stockage seul)');
  WriteLn('          w   = supprimer les messages d''avertissement');
  WriteLn('          n   = supprimer les notes et commentaires');
  WriteLn('          o   = remplacer les fichiers existants (toujours fait)');
  WriteLn('          q   = Squashed (m'#130'thode 9) au lieu de Crunched');
  WriteLn('          g   = chiffrer/d'#130'chiffrer les entr'#130'es (mot de passe)');
  WriteLn('        /M:n  = imposer la m'#130'thode n (2, 3, 8 ou 9)');
  WriteLn('Lit les m'#130'thodes 1 '#133' 9 ; '#130'crit 2 (stock'#130'), 3 (Packed), 8 (Crunched)');
  WriteLn('et 9 (Squashed). Les noms de fichiers acceptent * et ?.');
 End;
End;

Procedure ParseCmdLine;
Var
 I, J: Integer;
 K: Integer;
 S: Str255;
 InG: Boolean;
 HasExt: Boolean;
Begin
 ArgCount := 0;
 For I := 1 To MAX_NAMES Do ArgUsed[I] := False;
 Cmd := #0;
 Sw_Backup := False; Sw_Store := False; Sw_Squash := False;
 Sw_NoWarn := False; Sw_NoNote := False;
 Sw_Crypt := False; Password := '';
 Sw_Method := 0;
 ArchiveName := '';

 S := ParamStr(1);
 If (S = '/?') Or (S = '-?') Or (S = '-h') Or (S = '--help') Then Begin
  Usage; Halt(0);
 End;
 If ParamCount < 2 Then Begin Usage; Halt(1); End;

 { Argument 1 : suite de lettres }
 InG := False;
 For I := 1 To Length(S) Do Begin
  { ARC met toute la premiere option en majuscules, mot de passe compris }
  If InG Then Begin Password := Password + UpCase(S[I]); Continue; End;
  Case UpCase(S[I]) Of
   'A','M','U','F','D','X','E','P','L','V','T','C','R' :
    Begin
     If Cmd = #0 Then Cmd := UpCase(S[I])
     Else Die(Msg('impossible de m'#130'langer ', 'cannot mix ') + Cmd +
              Msg(' et ', ' and ') + UpCase(S[I]));
    End;
   'B' : Sw_Backup := True;
   'S' : Sw_Store := True;
   'W' : Sw_NoWarn := True;
   'N' : Sw_NoNote := True;
   'Q' : Sw_Squash := True;
   'O', 'I', '-' : ;
   'G' : Begin Sw_Crypt := True; InG := True; End;
  Else
   Die(UpCase(S[I]) + Msg(' est une commande inconnue', ' is an unknown command'));
  End;
 End;
 If Cmd = #0 Then Die(Msg('rien '#133' faire !', 'I have nothing to do!'));

 For J := 2 To ParamCount Do Begin
  S := ParamStr(J);
  If (Length(S) >= 4) And ((S[1] = '/') Or (S[1] = '-')) And
     (UpCase(S[2]) = 'M') And (S[3] = ':') Then Begin
   Case S[4] Of
    '2' : Sw_Method := M_STORE;
    '3' : Sw_Method := M_PACK;
    '8' : Sw_Method := M_CR8;
    '9' : Sw_Method := M_SQUASH;
   Else Die(Msg('m'#130'thode impossible en '#130'criture : ', 'cannot write method ') + Copy(S, 4, 255));
   End;
  End Else If ArchiveName = '' Then ArchiveName := S
  Else If ArgCount < MAX_NAMES Then Begin
   Inc(ArgCount); ArgNames[ArgCount] := S;
  End Else Begin
   Warn(Msg('trop d''arguments (', 'too many arguments (max ') + LongStr(MAX_NAMES) + ')');
   Break;
  End;
 End;
 If ArchiveName = '' Then Begin Usage; Halt(1); End;

 HasExt := False;
 For K := Length(ArchiveName) DownTo 1 Do Begin
  If (ArchiveName[K] = '\') Or (ArchiveName[K] = '/') Or (ArchiveName[K] = ':') Then Break;
  If ArchiveName[K] = '.' Then Begin HasExt := True; Break; End;
 End;
 If Not HasExt Then ArchiveName := ArchiveName + '.ARC';
End;

{ ===== Initialisation ================================================== }

Procedure InitBuffers;
Begin
 New(InBuf); New(OutBuf); New(SrcBuf); New(WrBuf); New(PakBuf); New(RevBuf);
 New(LZW_Prefix); New(LZW_Suffix); New(LZW_Stack);
 New(OC_Next); New(OC_Used);
 New(LZWE_Hash); New(LZWE_Code);
 New(FileList); New(FileArc); New(FileDone);
 InitCRCTab;
 OutPos := 0; WrPos := 0;
 WrCryptOn := False; WrCryptIdx := 0;
 N_Added := 0; N_Updated := 0; N_Deleted := 0;
 N_Extracted := 0; N_Tested := 0; N_Errors := 0;
 FileCount := 0;
End;

Procedure OpenArc;
Var OldMode: Byte;
Begin
 Assign(ArcF, ArchiveName);
 OldMode := FileMode; FileMode := 0;
 Reset(ArcF, 1);
 FileMode := OldMode;
 If IOResult <> 0 Then Begin
  ArcOpened := False;
  InResetCounters;
  InEnd := True;
  Exit;
 End;
 ArcOpened := True;
 InResetCounters;
End;

Procedure CloseArc;
Begin
 If ArcOpened Then Begin Close(ArcF); ArcOpened := False; End;
End;

Procedure OpenWriteArc(Const N: Str255);
Begin
 Assign(WrF, N);
 Rewrite(WrF, 1);
 If IOResult <> 0 Then Die(Msg('impossible de cr'#130'er ', 'cannot create ') + N);
 WrPos := 0;
 WrCryptOn := Sw_Crypt;
End;

Procedure CloseWriteArc;
Begin WrFlush; Close(WrF); End;

{ Nom de l'archive avec une autre extension (.$$$, .BAK) }
Function ChangeExt(Const N: Str255; Const E: Str13): Str255;
Var D: DirStr; Nm: NameStr; X: ExtStr;
Begin
 FSplit(N, D, Nm, X);
 ChangeExt := D + Nm + E;
End;

{ ===== Programme principal ============================================= }

Procedure RunCommand;
Var BakName: Str255; I: Integer;
Begin
 OpenArc;
 If (Not ArcOpened) And
    (Cmd <> 'A') And (Cmd <> 'M') And (Cmd <> 'U') Then
  Die(Msg('impossible d''ouvrir ', 'cannot open ') + ArchiveName);
 If (Not ArcOpened) And Not Sw_NoNote Then
  WriteLn(Msg('Cr'#130'ation de l''archive : ', 'Creating new archive: '), ArchiveName);
 Case Cmd Of
  'L' : CmdList(False);
  'V' : CmdList(True);
  'X','E' : CmdExtract(False, False);
  'P' : Begin Sw_NoNote := True; CmdExtract(True, False); End;
  'T' : CmdExtract(False, True);
  'A','M','U','F','D','C' :
   Begin
    If (Cmd = 'D') And (ArgCount = 0) Then
     Die(Msg('indiquez les fichiers '#133' supprimer', 'no file names given'));
    TmpArcName := ChangeExt(ArchiveName, '.$$$');
    OpenWriteArc(TmpArcName);
    Case Cmd Of
     'D' : CmdDelete;
     'C' : CmdConvert;
    Else CmdAddLike(Char(Ord(Cmd) + 32));  { 'a','m','u','f' }
    End;
    CloseWriteArc;
    CloseArc;
    If Sw_Backup Then Begin
     BakName := ChangeExt(ArchiveName, '.BAK');
     Assign(WrF, BakName); Erase(WrF); I := IOResult;
     Assign(ArcF, ArchiveName); Rename(ArcF, BakName); I := IOResult;
    End Else Begin
     Assign(ArcF, ArchiveName); Erase(ArcF); I := IOResult;
    End;
    Assign(WrF, TmpArcName);
    Rename(WrF, ArchiveName);
    If IOResult <> 0 Then
     Die(Msg('impossible de renommer ', 'cannot rename ') + TmpArcName);
    If Cmd = 'M' Then DeleteMoved;
   End;
  'R' : Die(Msg('la commande r (ex'#130'cuter) n''est pas prise en charge',
                'the r (run) command is not supported'));
 End;
 If (Cmd <> 'A') And (Cmd <> 'M') And (Cmd <> 'U') And (Cmd <> 'F') Then
  WarnUnused;
 CloseArc;
End;

BEGIN
 Language := _French;
 TmpLanguage := GetEnv('LANGUAGE');
 If TmpLanguage <> '' Then Begin
  If TmpLanguage[1] = '"' Then TmpLanguage := Copy(TmpLanguage, 2, 255);
  If StrToUpper(Copy(TmpLanguage,1,2)) = 'EN' Then Language := _English Else
  If StrToUpper(Copy(TmpLanguage,1,2)) = 'GR' Then Language := _Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2)) = 'IT' Then Language := _Italian Else
  If StrToUpper(Copy(TmpLanguage,1,2)) = 'SP' Then Language := _Spain;
 End;
 N_Errors := 0;
 ParseCmdLine;
 InitBuffers;
 RunCommand;
 If Not Sw_NoNote Then Begin
  If N_Added    > 0 Then WriteLn(N_Added, Msg(' fichier(s) ajout'#130'(s)', ' file(s) added'));
  If N_Updated  > 0 Then WriteLn(N_Updated, Msg(' fichier(s) remplac'#130'(s)', ' file(s) replaced'));
  If N_Deleted  > 0 Then WriteLn(N_Deleted, Msg(' fichier(s) supprim'#130'(s)', ' file(s) deleted'));
  If N_Extracted> 0 Then WriteLn(N_Extracted, Msg(' fichier(s) extrait(s)', ' file(s) extracted'));
  If Cmd = 'T' Then Begin
   If N_Errors = 0 Then WriteLn(Msg('Aucune erreur', 'No errors detected'))
   Else WriteLn(N_Errors, Msg(' erreur(s)', ' error(s) detected'));
  End;
 End;
 If N_Errors > 0 Then Halt(1);
END.

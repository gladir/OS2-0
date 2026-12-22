{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Free Pascal 3.2 (outil hote))
  @description: Fabrique une archive .PAK (UNIPASCL.PAK) a partir d'un
                dossier et de ses sous-dossiers, pour le CD-ROM d'OS/2-0
                (MAKEISO ne place des fichiers qu'a la racine du CD) ;
                avec /Z, une archive compressee (CARTOGRA.PAK, cartes de
                Cartographium du CD d'installation).
}

Program MKPAK;

{ Syntaxe :
    MKPAK [/Z] archive.pak dossier [dossier_vide ...]

  - Format (petit-boutiste) : 'UPAK', octet de version (1), puis des
    entrees : 'D' longueur nom (dossier), 'F' longueur nom taille(4) donnees
    (fichier), 'E' (fin). Les noms sont relatifs au dossier, separes par
    '\', en majuscules.
  - Les dossiers suivant le premier sont crees vides dans l'archive (par
    exemple DB, LOG, TEMP : la base est creee par l'installation).
  - Les fichiers de la base (*.DAT, *.DDF) et les fichiers caches ne sont
    pas recopies.
  - L'archive est extraite par UniPascal Administration (APPS/UPADMIN.PAS)
    vers C:\SERVER\UNIPASCAL (ou D:\SERVER\UNIPASCAL depuis le CD-ROM).

  Archive compressee (/Z, version 2 du format)
  --------------------------------------------
  Sans /Z, la sortie est exactement le format de la version 1 ci-dessus
  (UNIPASCL.PAK ne change pas d'un octet). Avec /Z :
    'UPAK', octet de version (2), puis les memes entrees 'D', 'F' et 'E'
    et une entree de plus :
      'Z' longueur nom, taille d'origine(4), taille compressee(4), puis
          le flux compresse (taille compressee octets) : un flux zlib
          (RFC 1950) complet, c'est-a-dire l'en-tete de 2 octets (78h
          DAh : methode 8, deflate, fenetre de 32 Ko, niveau 9), le flux
          deflate (RFC 1951) et la somme Adler-32 du fichier d'origine
          (4 octets, gros-boutiste comme le veut la RFC 1950).
    Un fichier que la compression n'allege pas (fichier vide, deja
    compresse) reste une entree 'F' (stockee). Les noms des fichiers d'un
    dossier sont tries (archive identique d'une construction a l'autre).
  Le compresseur est le deflate de niveau 9 porte de zlib, repris de
  TOOLS/MKZEXE.PAS (qui le tient de APPS/ANYMP4.PAS) ; chaque fichier
  est decompresse ici par l'inflate de MKZEXE (le meme algorithme que le
  noyau, partie 13f) et compare a l'original avant d'etre ecrit.
  Lecteurs de la version 2 : INSTALL.PAS (deplie CARTOGRA.PAK du CD
  d'installation dans C:\CARTOGRA), APPS/MIGTOOLS.PAS (/CONTENT:SYSTEM),
  UNPACK.PAS et Archive compresse (APPS/ARCHIVE.PAS). UniPascal
  Administration ne lit que la version 1 (UNIPASCL.PAK). }

{$IFDEF FPC}
  {$MODE OBJFPC}
  {$H-}
{$ENDIF}

Uses Dos;

Const
  {$IFDEF UNIX}
  PathSep = '/';
  {$ELSE}
  PathSep = '\';
  {$ENDIF}
  MaxNames = 1024;   { entrees d'un dossier (64 avant CARTOGRA.PAK : 255 fichiers) }

Var
  Pak : File;
  NFiles, NDirs : LongInt;
  Total, PakBytes : Int64;
  Buf : Array[0..32767] Of Byte;
  Compress : Boolean;   { /Z : archive version 2, fichiers compresses }
  NZ : LongInt;         { fichiers compresses (entrees 'Z') }

{ ===== Deflate et inflate : repris de TOOLS/MKZEXE.PAS ===== }

Type TEABuffer=Array[0..2147483000] Of Byte; PEABuffer=^TEABuffer;

{ ===== Deflate (niveau 9) : zlib porte en Pascal, repris de APPS/ANYMP4.PAS ===== }
Const
 ZLWSize = 32768;
 ZLWMask = 32767;
 ZLHashMask = 32767;
 ZLHashShift = 5;
 ZLLitBuf = 16384;
 ZLPendSize = 65536;
 ZLSymEnd = 49149;
 ZLWinSize = 65536;
 ZLMaxDist = 32506;
 ZLMinLook = 262;
 ZLHeapSize = 573;
 ZLCfg: Array[0..9,0..3] Of LongInt = (
  (0,0,0,0),(4,4,8,4),(4,5,16,8),(4,6,32,32),(4,4,16,16),(8,16,32,32),
  (8,16,128,128),(8,32,128,256),(32,128,258,1024),(32,258,258,4096));
 ZLExtraL: Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,
  4,4,4,5,5,5,5,0);
 ZLExtraD: Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,
  9,10,10,11,11,12,12,13,13);
 ZLExtraBL: Array[0..18] Of LongInt = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,3,7);
 ZLBLOrder: Array[0..18] Of Byte = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,
  15);
Type
 ZLCt = Record
  Fc,Dl: Word;
 End;
 ZLTree = Array[0..572] Of ZLCt;
 ZLWArr = Array[0..65535] Of Word;
 PZLWArr = ^ZLWArr;
Var
 ZLIn,ZLOut,ZLWin,ZLPend: PEABuffer;
 ZLInPos,ZLAvailIn,ZLOutPos,ZLAvailOut: LongInt;
 ZLTotalIn,ZLTotalOut,ZLAdler: Int64;
 ZLPrev,ZLHead: PZLWArr;
 ZLDynL,ZLDynD,ZLBlT,ZLStL,ZLStD: ZLTree;
 ZLLMax,ZLDMax,ZLBMax: LongInt;
 ZLHeap: Array[0..572] Of LongInt;
 ZLDepth: Array[0..572] Of Byte;
 ZLBlCount: Array[0..15] Of Word;
 ZLLenCode: Array[0..255] Of Byte;
 ZLDistCode: Array[0..511] Of Byte;
 ZLBaseLen: Array[0..28] Of LongInt;
 ZLBaseDist: Array[0..29] Of LongInt;
 ZLStaticDone: Boolean;
 ZLHeapLen,ZLHeapMax: LongInt;
 ZLOptLen,ZLStaticLen: Int64;
 ZLSymNext,ZLMatches,ZLPending,ZLPendOut: LongInt;
 ZLBiBuf,ZLBiValid: LongInt;
 ZLStatus,ZLLevel,ZLLastFlush,ZLWrap: LongInt;
 ZLStrStart,ZLBlockStart,ZLLookahead,ZLInsert,ZLInsH: LongInt;
 ZLMatchLen,ZLPrevLen,ZLMatchStart,ZLPrevMatch,ZLMatchAvail: LongInt;
 ZLMaxLazy,ZLGood,ZLNice,ZLMaxChain: LongInt;
 ZLHighWater: LongInt;
Procedure ZLPutByte(C: LongInt);Begin
 ZLPend^[ZLPending]:=C And 255; Inc(ZLPending);
End;
Procedure ZLPutShort(W: LongInt);Begin
 ZLPutByte(W And 255); ZLPutByte((W Shr 8) And 255);
End;
Procedure ZLSendBits(Value,Len: LongInt);Begin
 Value:=Value And $FFFF;
 If ZLBiValid>16-Len Then Begin
  ZLBiBuf:=(ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
  ZLPutShort(ZLBiBuf);
  ZLBiBuf:=Value Shr (16-ZLBiValid);
  ZLBiValid:=ZLBiValid+Len-16;
 End
  Else
 Begin
  ZLBiBuf:=(ZLBiBuf Or (Value Shl ZLBiValid)) And $FFFF;
  ZLBiValid:=ZLBiValid+Len;
 End;
End;
Procedure ZLBiFlush;Begin
 If ZLBiValid=16 Then Begin
  ZLPutShort(ZLBiBuf); ZLBiBuf:=0; ZLBiValid:=0;
 End
  Else
 If ZLBiValid>=8 Then Begin
  ZLPutByte(ZLBiBuf); ZLBiBuf:=ZLBiBuf Shr 8; ZLBiValid:=ZLBiValid-8;
 End;
End;
Procedure ZLBiWindup;Begin
 If ZLBiValid>8 Then ZLPutShort(ZLBiBuf)
  Else
 If ZLBiValid>0 Then ZLPutByte(ZLBiBuf);
 ZLBiBuf:=0; ZLBiValid:=0;
End;
Function ZLBiReverse(Code,Len: LongInt): LongInt;
Var
 Res: LongInt;
Begin
 Res:=0;
 Repeat
  Res:=Res Or (Code And 1); Code:=Code Shr 1; Res:=Res Shl 1; Dec(Len);
 Until Len<=0;
 ZLBiReverse:=Res Shr 1;
End;
Procedure ZLGenCodes(Var Tree: ZLTree; MaxCode: LongInt);
Var
 NextCode: Array[0..15] Of LongInt;
 Code,Bits,N,Len: LongInt;
Begin
 Code:=0;
 For Bits:=1 To 15 Do Begin
  Code:=((Code+ZLBlCount[Bits-1]) Shl 1) And $FFFF; NextCode[Bits]:=Code;
 End;
 For N:=0 To MaxCode Do Begin
  Len:=Tree[N].Dl;
  If Len<>0 Then Begin
   Tree[N].Fc:=ZLBiReverse(NextCode[Len],Len); NextCode[Len]:=(NextCode[Len]+1)
    And $FFFF;
  End;
 End;
End;
Procedure ZLStaticInit;
Var
 N,Bits,Length,Code,Dist: LongInt;
Begin
 If ZLStaticDone Then Exit;
 Length:=0;
 For Code:=0 To 27 Do Begin
  ZLBaseLen[Code]:=Length;
  For N:=0 To (1 Shl ZLExtraL[Code])-1 Do Begin
   ZLLenCode[Length]:=Code; Inc(Length);
  End;
 End;
 ZLLenCode[Length-1]:=28;
 Dist:=0;
 For Code:=0 To 15 Do Begin
  ZLBaseDist[Code]:=Dist;
  For N:=0 To (1 Shl ZLExtraD[Code])-1 Do Begin
   ZLDistCode[Dist]:=Code; Inc(Dist);
  End;
 End;
 Dist:=Dist Shr 7;
 For Code:=16 To 29 Do Begin
  ZLBaseDist[Code]:=Dist Shl 7;
  For N:=0 To (1 Shl (ZLExtraD[Code]-7))-1 Do Begin
   ZLDistCode[256+Dist]:=Code; Inc(Dist);
  End;
 End;
 For Bits:=0 To 15 Do ZLBlCount[Bits]:=0;
 N:=0;
 While N<=143 Do Begin ZLStL[N].Dl:=8; Inc(ZLBlCount[8]); Inc(N); End;
 While N<=255 Do Begin ZLStL[N].Dl:=9; Inc(ZLBlCount[9]); Inc(N); End;
 While N<=279 Do Begin ZLStL[N].Dl:=7; Inc(ZLBlCount[7]); Inc(N); End;
 While N<=287 Do Begin ZLStL[N].Dl:=8; Inc(ZLBlCount[8]); Inc(N); End;
 ZLGenCodes(ZLStL,287);
 For N:=0 To 29 Do Begin
  ZLStD[N].Dl:=5; ZLStD[N].Fc:=ZLBiReverse(N,5);
 End;
 ZLStaticDone:=True;
End;
Function ZLDCode(Dist: LongInt): LongInt;Begin
 If Dist<256 Then ZLDCode:=ZLDistCode[Dist] Else ZLDCode:=ZLDistCode[256+(Dist
  Shr 7)];
End;
Procedure ZLInitBlock;
Var
 N: LongInt;
Begin
 For N:=0 To 285 Do ZLDynL[N].Fc:=0;
 For N:=0 To 29 Do ZLDynD[N].Fc:=0;
 For N:=0 To 18 Do ZLBlT[N].Fc:=0;
 ZLDynL[256].Fc:=1;
 ZLOptLen:=0; ZLStaticLen:=0; ZLSymNext:=0; ZLMatches:=0;
End;
Function ZLSmaller(Var Tree: ZLTree; N,M: LongInt): Boolean;Begin
 ZLSmaller:=(Tree[N].Fc<Tree[M].Fc) Or ((Tree[N].Fc=Tree[M].Fc) And (ZLDepth[
  N]<=ZLDepth[M]));
End;
Procedure ZLPqDownHeap(Var Tree: ZLTree; K: LongInt);
Var
 V,J: LongInt;
Begin
 V:=ZLHeap[K]; J:=K Shl 1;
 While J<=ZLHeapLen Do Begin
  If (J<ZLHeapLen) And ZLSmaller(Tree,ZLHeap[J+1],ZLHeap[J]) Then Inc(J);
  If ZLSmaller(Tree,V,ZLHeap[J]) Then Break;
  ZLHeap[K]:=ZLHeap[J]; K:=J; J:=J Shl 1;
 End;
 ZLHeap[K]:=V;
End;
Procedure ZLGenBitLen(Var Tree: ZLTree; Which,MaxCode: LongInt);
Var
 Base,MaxLength,H,N,M,Bits,XBits,Overflow,F: LongInt;
Begin
 Overflow:=0;
 Case Which Of
  0: Begin Base:=257; MaxLength:=15; End;
  1: Begin Base:=0; MaxLength:=15; End;
  Else Begin Base:=0; MaxLength:=7; End;
 End;
 For Bits:=0 To 15 Do ZLBlCount[Bits]:=0;
 Tree[ZLHeap[ZLHeapMax]].Dl:=0;
 For H:=ZLHeapMax+1 To ZLHeapSize-1 Do Begin
  N:=ZLHeap[H];
  Bits:=Tree[Tree[N].Dl].Dl+1;
  If Bits>MaxLength Then Begin Bits:=MaxLength; Inc(Overflow); End;
  Tree[N].Dl:=Bits;
  If N<=MaxCode Then Begin
   Inc(ZLBlCount[Bits]);
   XBits:=0;
   If N>=Base Then Begin
    Case Which Of
     0: XBits:=ZLExtraL[N-Base];
     1: XBits:=ZLExtraD[N-Base];
     Else XBits:=ZLExtraBL[N-Base];
    End;
   End;
   F:=Tree[N].Fc;
   ZLOptLen:=ZLOptLen+Int64(F)*(Bits+XBits);
   If Which=0 Then ZLStaticLen:=ZLStaticLen+Int64(F)*(ZLStL[N].Dl+XBits)
    Else If Which=1 Then ZLStaticLen:=ZLStaticLen+Int64(F)*(ZLStD[N].Dl+XBits);
  End;
 End;
 If Overflow=0 Then Exit;
 H:=ZLHeapSize;
 Repeat
  Bits:=MaxLength-1;
  While ZLBlCount[Bits]=0 Do Dec(Bits);
  Dec(ZLBlCount[Bits]);
  ZLBlCount[Bits+1]:=ZLBlCount[Bits+1]+2;
  Dec(ZLBlCount[MaxLength]);
  Overflow:=Overflow-2;
 Until Overflow<=0;
 Bits:=MaxLength;
 While Bits<>0 Do Begin
  N:=ZLBlCount[Bits];
  While N<>0 Do Begin
   Dec(H); M:=ZLHeap[H];
   If M<=MaxCode Then Begin
    If Tree[M].Dl<>Bits Then Begin
     ZLOptLen:=ZLOptLen+(Int64(Bits)-Tree[M].Dl)*Tree[M].Fc;
     Tree[M].Dl:=Bits;
    End;
    Dec(N);
   End;
  End;
  Dec(Bits);
 End;
End;
Procedure ZLBuildTree(Var Tree: ZLTree; Which: LongInt; Var MaxCodeOut:
 LongInt);
Var
 Elems,N,M,Node,MaxCode: LongInt;
Begin
 Case Which Of
  0: Elems:=286;
  1: Elems:=30;
  Else Elems:=19;
 End;
 MaxCode:=-1; ZLHeapLen:=0; ZLHeapMax:=ZLHeapSize;
 For N:=0 To Elems-1 Do Begin
  If Tree[N].Fc<>0 Then Begin
   Inc(ZLHeapLen); ZLHeap[ZLHeapLen]:=N; MaxCode:=N; ZLDepth[N]:=0;
  End
   Else
  Tree[N].Dl:=0;
 End;
 While ZLHeapLen<2 Do Begin
  Inc(ZLHeapLen);
  If MaxCode<2 Then Begin Inc(MaxCode); Node:=MaxCode; End Else Node:=0;
  ZLHeap[ZLHeapLen]:=Node;
  Tree[Node].Fc:=1; ZLDepth[Node]:=0;
  Dec(ZLOptLen);
  If Which=0 Then ZLStaticLen:=ZLStaticLen-ZLStL[Node].Dl
   Else If Which=1 Then ZLStaticLen:=ZLStaticLen-ZLStD[Node].Dl;
 End;
 MaxCodeOut:=MaxCode;
 For N:=ZLHeapLen Div 2 DownTo 1 Do ZLPqDownHeap(Tree,N);
 Node:=Elems;
 Repeat
  N:=ZLHeap[1];
  ZLHeap[1]:=ZLHeap[ZLHeapLen]; Dec(ZLHeapLen);
  ZLPqDownHeap(Tree,1);
  M:=ZLHeap[1];
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=N;
  Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=M;
  Tree[Node].Fc:=(Tree[N].Fc+Tree[M].Fc) And $FFFF;
  If ZLDepth[N]>=ZLDepth[M] Then ZLDepth[Node]:=ZLDepth[N]+1 Else ZLDepth[
   Node]:=ZLDepth[M]+1;
  Tree[N].Dl:=Node; Tree[M].Dl:=Node;
  ZLHeap[1]:=Node; Inc(Node);
  ZLPqDownHeap(Tree,1);
 Until ZLHeapLen<2;
 Dec(ZLHeapMax); ZLHeap[ZLHeapMax]:=ZLHeap[1];
 ZLGenBitLen(Tree,Which,MaxCode);
 ZLGenCodes(Tree,MaxCode);
End;
Procedure ZLScanTree(Var Tree: ZLTree; MaxCode: LongInt);
Var
 N,PrevLen,CurLen,NextLen,Count,MaxCount,MinCount: LongInt;
Begin
 PrevLen:=-1; NextLen:=Tree[0].Dl; Count:=0; MaxCount:=7; MinCount:=4;
 If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End;
 Tree[MaxCode+1].Dl:=$FFFF;
 For N:=0 To MaxCode Do Begin
  CurLen:=NextLen; NextLen:=Tree[N+1].Dl;
  Inc(Count);
  If (Count<MaxCount) And (CurLen=NextLen) Then Continue
  Else If Count<MinCount Then ZLBlT[CurLen].Fc:=(ZLBlT[CurLen].Fc+Count) And
   $FFFF
  Else If CurLen<>0 Then Begin
   If CurLen<>PrevLen Then ZLBlT[CurLen].Fc:=(ZLBlT[CurLen].Fc+1) And $FFFF;
   ZLBlT[16].Fc:=(ZLBlT[16].Fc+1) And $FFFF;
  End
  Else If Count<=10 Then ZLBlT[17].Fc:=(ZLBlT[17].Fc+1) And $FFFF
  Else ZLBlT[18].Fc:=(ZLBlT[18].Fc+1) And $FFFF;
  Count:=0; PrevLen:=CurLen;
  If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End
  Else If CurLen=NextLen Then Begin MaxCount:=6; MinCount:=3; End
  Else Begin MaxCount:=7; MinCount:=4; End;
 End;
End;
Procedure ZLSendCode(C: LongInt; Var Tree: ZLTree);Begin
 ZLSendBits(Tree[C].Fc,Tree[C].Dl);
End;
Procedure ZLSendTree(Var Tree: ZLTree; MaxCode: LongInt);
Var
 N,PrevLen,CurLen,NextLen,Count,MaxCount,MinCount: LongInt;
Begin
 PrevLen:=-1; NextLen:=Tree[0].Dl; Count:=0; MaxCount:=7; MinCount:=4;
 If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End;
 For N:=0 To MaxCode Do Begin
  CurLen:=NextLen; NextLen:=Tree[N+1].Dl;
  Inc(Count);
  If (Count<MaxCount) And (CurLen=NextLen) Then Continue
  Else If Count<MinCount Then Begin
   Repeat
    ZLSendCode(CurLen,ZLBlT); Dec(Count);
   Until Count=0;
  End
  Else If CurLen<>0 Then Begin
   If CurLen<>PrevLen Then Begin
    ZLSendCode(CurLen,ZLBlT); Dec(Count);
   End;
   ZLSendCode(16,ZLBlT); ZLSendBits(Count-3,2);
  End
  Else If Count<=10 Then Begin
   ZLSendCode(17,ZLBlT); ZLSendBits(Count-3,3);
  End
  Else Begin
   ZLSendCode(18,ZLBlT); ZLSendBits(Count-11,7);
  End;
  Count:=0; PrevLen:=CurLen;
  If NextLen=0 Then Begin MaxCount:=138; MinCount:=3; End
  Else If CurLen=NextLen Then Begin MaxCount:=6; MinCount:=3; End
  Else Begin MaxCount:=7; MinCount:=4; End;
 End;
End;
Function ZLBuildBlTree: LongInt;
Var
 MaxBlIndex: LongInt;
Begin
 ZLScanTree(ZLDynL,ZLLMax);
 ZLScanTree(ZLDynD,ZLDMax);
 ZLBuildTree(ZLBlT,2,ZLBMax);
 MaxBlIndex:=18;
 While MaxBlIndex>=3 Do Begin
  If ZLBlT[ZLBLOrder[MaxBlIndex]].Dl<>0 Then Break;
  Dec(MaxBlIndex);
 End;
 ZLOptLen:=ZLOptLen+3*(Int64(MaxBlIndex)+1)+5+5+4;
 ZLBuildBlTree:=MaxBlIndex;
End;
Procedure ZLSendAllTrees(LCodes,DCodes,BlCodes: LongInt);
Var
 Rank: LongInt;
Begin
 ZLSendBits(LCodes-257,5);
 ZLSendBits(DCodes-1,5);
 ZLSendBits(BlCodes-4,4);
 For Rank:=0 To BlCodes-1 Do ZLSendBits(ZLBlT[ZLBLOrder[Rank]].Dl,3);
 ZLSendTree(ZLDynL,LCodes-1);
 ZLSendTree(ZLDynD,DCodes-1);
End;
Procedure ZLStoredBlock(BufAt: LongInt; StoredLen: LongInt; Last: LongInt);Begin
 ZLSendBits(Last,3);
 ZLBiWindup;
 ZLPutShort(StoredLen And $FFFF);
 ZLPutShort((Not StoredLen) And $FFFF);
 If StoredLen<>0 Then Move(ZLWin^[BufAt],ZLPend^[ZLPending],StoredLen);
 Inc(ZLPending,StoredLen);
End;
Procedure ZLCompressBlock(Var LTree,DTree: ZLTree);
Var
 Dist,Lc,Sx,Code,Extra: LongInt;
Begin
 Sx:=0;
 If ZLSymNext<>0 Then
 Repeat
  Dist:=ZLPend^[ZLLitBuf+Sx]; Inc(Sx);
  Dist:=Dist+ZLPend^[ZLLitBuf+Sx]*256; Inc(Sx);
  Lc:=ZLPend^[ZLLitBuf+Sx]; Inc(Sx);
  If Dist=0 Then ZLSendCode(Lc,LTree)
   Else
  Begin
   Code:=ZLLenCode[Lc];
   ZLSendCode(Code+257,LTree);
   Extra:=ZLExtraL[Code];
   If Extra<>0 Then Begin
    Lc:=Lc-ZLBaseLen[Code]; ZLSendBits(Lc,Extra);
   End;
   Dec(Dist);
   Code:=ZLDCode(Dist);
   ZLSendCode(Code,DTree);
   Extra:=ZLExtraD[Code];
   If Extra<>0 Then Begin
    Dist:=Dist-ZLBaseDist[Code]; ZLSendBits(Dist,Extra);
   End;
  End;
 Until Sx>=ZLSymNext;
 ZLSendCode(256,LTree);
End;
Procedure ZLFlushBlock(BufAt,StoredLen,Last: LongInt);
Var
 OptLenB,StaticLenB: Int64;
 MaxBlIndex: LongInt;
Begin
 MaxBlIndex:=0;
 If ZLLevel>0 Then Begin
  ZLBuildTree(ZLDynL,0,ZLLMax);
  ZLBuildTree(ZLDynD,1,ZLDMax);
  MaxBlIndex:=ZLBuildBlTree;
  OptLenB:=(ZLOptLen+3+7) Shr 3;
  StaticLenB:=(ZLStaticLen+3+7) Shr 3;
  If StaticLenB<=OptLenB Then OptLenB:=StaticLenB;
 End
  Else
 Begin
  OptLenB:=Int64(StoredLen)+5; StaticLenB:=OptLenB;
 End;
 If (StoredLen+4<=OptLenB) And (BufAt>=0) Then ZLStoredBlock(BufAt,StoredLen,
  Last)
  Else
 If StaticLenB=OptLenB Then Begin
  ZLSendBits(2+Last,3);
  ZLCompressBlock(ZLStL,ZLStD);
 End
  Else
 Begin
  ZLSendBits(4+Last,3);
  ZLSendAllTrees(ZLLMax+1,ZLDMax+1,MaxBlIndex+1);
  ZLCompressBlock(ZLDynL,ZLDynD);
 End;
 ZLInitBlock;
 If Last<>0 Then ZLBiWindup;
End;
Function ZLTallyLit(C: LongInt): Boolean;Begin
 ZLPend^[ZLLitBuf+ZLSymNext]:=0; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=0; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=C; Inc(ZLSymNext);
 ZLDynL[C].Fc:=(ZLDynL[C].Fc+1) And $FFFF;
 ZLTallyLit:=ZLSymNext=ZLSymEnd;
End;
Function ZLTallyDist(Dist,Len: LongInt): Boolean;
Var
 Code: LongInt;
Begin
 Dist:=Dist And $FFFF; Len:=Len And 255;
 ZLPend^[ZLLitBuf+ZLSymNext]:=Dist And 255; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=Dist Shr 8; Inc(ZLSymNext);
 ZLPend^[ZLLitBuf+ZLSymNext]:=Len; Inc(ZLSymNext);
 Dec(Dist);
 Code:=ZLLenCode[Len]+257;
 ZLDynL[Code].Fc:=(ZLDynL[Code].Fc+1) And $FFFF;
 Code:=ZLDCode(Dist);
 ZLDynD[Code].Fc:=(ZLDynD[Code].Fc+1) And $FFFF;
 ZLTallyDist:=ZLSymNext=ZLSymEnd;
End;
Procedure ZLClearHash;Begin
 FillChar(ZLHead^,ZLWSize*2,0);
End;
Procedure ZLSlideHash;
Var
 N,M: LongInt;
Begin
 For N:=0 To ZLWSize-1 Do Begin
  M:=ZLHead^[N];
  If M>=ZLWSize Then ZLHead^[N]:=M-ZLWSize Else ZLHead^[N]:=0;
  M:=ZLPrev^[N];
  If M>=ZLWSize Then ZLPrev^[N]:=M-ZLWSize Else ZLPrev^[N]:=0;
 End;
End;
Procedure ZLAdlerUpd(Buf: PEABuffer; At,Len: LongInt);
Var
 A,B: Int64;
 K,N: LongInt;
Begin
 A:=ZLAdler And $FFFF; B:=(ZLAdler Shr 16) And $FFFF;
 While Len>0 Do Begin
  N:=Len; If N>5552 Then N:=5552;
  Dec(Len,N);
  For K:=0 To N-1 Do Begin
   A:=A+Buf^[At+K]; B:=B+A;
  End;
  Inc(At,N);
  A:=A Mod 65521; B:=B Mod 65521;
 End;
 ZLAdler:=(B Shl 16) Or A;
End;
Function ZLReadBuf(Buf: PEABuffer; At,Size: LongInt): LongInt;
Var
 Len: LongInt;
Begin
 Len:=ZLAvailIn; If Len>Size Then Len:=Size;
 If Len=0 Then Begin ZLReadBuf:=0; Exit; End;
 Dec(ZLAvailIn,Len);
 Move(ZLIn^[ZLInPos],Buf^[At],Len);
 If ZLWrap=1 Then ZLAdlerUpd(Buf,At,Len);
 Inc(ZLInPos,Len); Inc(ZLTotalIn,Len);
 ZLReadBuf:=Len;
End;
Procedure ZLUpdHash(C: LongInt);Begin
 ZLInsH:=((ZLInsH Shl ZLHashShift) Xor C) And ZLHashMask;
End;
Function ZLInsertString(Str: LongInt): LongInt;
Var
 H: LongInt;
Begin
 ZLUpdHash(ZLWin^[Str+2]);
 H:=ZLHead^[ZLInsH];
 ZLPrev^[Str And ZLWMask]:=H;
 ZLHead^[ZLInsH]:=Str;
 ZLInsertString:=H;
End;
Procedure ZLFillWindow;
Var
 N,More,Str,Curr,Init: LongInt;
Begin
 Repeat
  More:=ZLWinSize-ZLLookahead-ZLStrStart;
  If ZLStrStart>=ZLWSize+ZLMaxDist Then Begin
   Move(ZLWin^[ZLWSize],ZLWin^[0],ZLWSize-More);
   Dec(ZLMatchStart,ZLWSize);
   Dec(ZLStrStart,ZLWSize);
   Dec(ZLBlockStart,ZLWSize);
   If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
   ZLSlideHash;
   Inc(More,ZLWSize);
  End;
  If ZLAvailIn=0 Then Break;
  N:=ZLReadBuf(ZLWin,ZLStrStart+ZLLookahead,More);
  Inc(ZLLookahead,N);
  If ZLLookahead+ZLInsert>=3 Then Begin
   Str:=ZLStrStart-ZLInsert;
   ZLInsH:=ZLWin^[Str];
   ZLUpdHash(ZLWin^[Str+1]);
   While ZLInsert<>0 Do Begin
    ZLUpdHash(ZLWin^[Str+2]);
    ZLPrev^[Str And ZLWMask]:=ZLHead^[ZLInsH];
    ZLHead^[ZLInsH]:=Str;
    Inc(Str); Dec(ZLInsert);
    If ZLLookahead+ZLInsert<3 Then Break;
   End;
  End;
 Until (ZLLookahead>=ZLMinLook) Or (ZLAvailIn=0);
 If ZLHighWater<ZLWinSize Then Begin
  Curr:=ZLStrStart+ZLLookahead;
  If ZLHighWater<Curr Then Begin
   Init:=ZLWinSize-Curr; If Init>258 Then Init:=258;
   FillChar(ZLWin^[Curr],Init,0);
   ZLHighWater:=Curr+Init;
  End
   Else
  If ZLHighWater<Curr+258 Then Begin
   Init:=Curr+258-ZLHighWater;
   If Init>ZLWinSize-ZLHighWater Then Init:=ZLWinSize-ZLHighWater;
   FillChar(ZLWin^[ZLHighWater],Init,0);
   Inc(ZLHighWater,Init);
  End;
 End;
End;
Function ZLLongestMatch(CurMatch: LongInt): LongInt;
Var
 Chain,Scan,Match,S,M,Len,BestLen,NiceMatch,Limit,StrEnd: LongInt;
 End1,End0: Byte;
Begin
 Chain:=ZLMaxChain; Scan:=ZLStrStart; BestLen:=ZLPrevLen; NiceMatch:=ZLNice;
 If ZLStrStart>ZLMaxDist Then Limit:=ZLStrStart-ZLMaxDist Else Limit:=0;
 StrEnd:=ZLStrStart+258;
 End1:=ZLWin^[Scan+BestLen-1]; End0:=ZLWin^[Scan+BestLen];
 If ZLPrevLen>=ZLGood Then Chain:=Chain Shr 2;
 If NiceMatch>ZLLookahead Then NiceMatch:=ZLLookahead;
 Repeat
  Match:=CurMatch;
  If (ZLWin^[Match+BestLen]=End0) And (ZLWin^[Match+BestLen-1]=End1)
  And (ZLWin^[Match]=ZLWin^[Scan]) And (ZLWin^[Match+1]=ZLWin^[Scan+1]) Then
   Begin
   S:=Scan+2; M:=Match+2;
   Repeat
    Inc(S); Inc(M);
   Until (ZLWin^[S]<>ZLWin^[M]) Or (S>=StrEnd);
   Len:=258-(StrEnd-S);
   If Len>BestLen Then Begin
    ZLMatchStart:=CurMatch; BestLen:=Len;
    If Len>=NiceMatch Then Break;
    End1:=ZLWin^[Scan+BestLen-1]; End0:=ZLWin^[Scan+BestLen];
   End;
  End;
  CurMatch:=ZLPrev^[CurMatch And ZLWMask];
  If CurMatch<=Limit Then Break;
  Dec(Chain);
 Until Chain=0;
 If BestLen<=ZLLookahead Then ZLLongestMatch:=BestLen Else ZLLongestMatch:=
  ZLLookahead;
End;
Procedure ZLFlushPending;
Var
 Len: LongInt;
Begin
 ZLBiFlush;
 Len:=ZLPending; If Len>ZLAvailOut Then Len:=ZLAvailOut;
 If Len=0 Then Exit;
 Move(ZLPend^[ZLPendOut],ZLOut^[ZLOutPos],Len);
 Inc(ZLOutPos,Len); Inc(ZLPendOut,Len); Inc(ZLTotalOut,Len);
 Dec(ZLAvailOut,Len); Dec(ZLPending,Len);
 If ZLPending=0 Then ZLPendOut:=0;
End;
Procedure ZLFlushBlockOnly(Last: LongInt);Begin
 If ZLBlockStart>=0 Then ZLFlushBlock(ZLBlockStart,ZLStrStart-ZLBlockStart,Last)
  Else ZLFlushBlock(-1,ZLStrStart-ZLBlockStart,Last);
 ZLBlockStart:=ZLStrStart;
 ZLFlushPending;
End;
Function ZLDeflateStored(Flush: LongInt): LongInt;
Var
 MinBlock,Len,Left,Have,Last,Used: LongInt;
Begin
 MinBlock:=ZLPendSize-5; If MinBlock>ZLWSize Then MinBlock:=ZLWSize;
 Last:=0; Used:=ZLAvailIn;
 Repeat
  Len:=65535;
  Have:=(ZLBiValid+42) Shr 3;
  If ZLAvailOut<Have Then Break;
  Have:=ZLAvailOut-Have;
  Left:=ZLStrStart-ZLBlockStart;
  If Len>Left+ZLAvailIn Then Len:=Left+ZLAvailIn;
  If Len>Have Then Len:=Have;
  If (Len<MinBlock) And (((Len=0) And (Flush<>4)) Or (Flush=0) Or (Len<>Left+
   ZLAvailIn)) Then Break;
  If (Flush=4) And (Len=Left+ZLAvailIn) Then Last:=1 Else Last:=0;
  ZLStoredBlock(0,0,Last);
  ZLPend^[ZLPending-4]:=Len And 255;
  ZLPend^[ZLPending-3]:=(Len Shr 8) And 255;
  ZLPend^[ZLPending-2]:=(Not Len) And 255;
  ZLPend^[ZLPending-1]:=((Not Len) Shr 8) And 255;
  ZLFlushPending;
  If Left<>0 Then Begin
   If Left>Len Then Left:=Len;
   Move(ZLWin^[ZLBlockStart],ZLOut^[ZLOutPos],Left);
   Inc(ZLOutPos,Left); Dec(ZLAvailOut,Left); Inc(ZLTotalOut,Left);
   Inc(ZLBlockStart,Left);
   Dec(Len,Left);
  End;
  If Len<>0 Then Begin
   ZLReadBuf(ZLOut,ZLOutPos,Len);
   Inc(ZLOutPos,Len); Dec(ZLAvailOut,Len); Inc(ZLTotalOut,Len);
  End;
 Until Last<>0;
 Dec(Used,ZLAvailIn);
 If Used<>0 Then Begin
  If Used>=ZLWSize Then Begin
   ZLMatches:=2;
   Move(ZLIn^[ZLInPos-ZLWSize],ZLWin^[0],ZLWSize);
   ZLStrStart:=ZLWSize;
   ZLInsert:=ZLStrStart;
  End
   Else
  Begin
   If ZLWinSize-ZLStrStart<=Used Then Begin
    Dec(ZLStrStart,ZLWSize);
    Move(ZLWin^[ZLWSize],ZLWin^[0],ZLStrStart);
    If ZLMatches<2 Then Inc(ZLMatches);
    If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
   End;
   Move(ZLIn^[ZLInPos-Used],ZLWin^[ZLStrStart],Used);
   Inc(ZLStrStart,Used);
   If Used<ZLWSize-ZLInsert Then Inc(ZLInsert,Used) Else Inc(ZLInsert,ZLWSize-
    ZLInsert);
  End;
  ZLBlockStart:=ZLStrStart;
 End;
 If ZLHighWater<ZLStrStart Then ZLHighWater:=ZLStrStart;
 If Last<>0 Then Begin ZLDeflateStored:=3; Exit; End;
 If (Flush<>0) And (Flush<>4) And (ZLAvailIn=0) And (ZLStrStart=ZLBlockStart)
  Then Begin
  ZLDeflateStored:=1; Exit;
 End;
 Have:=ZLWinSize-ZLStrStart;
 If (ZLAvailIn>Have) And (ZLBlockStart>=ZLWSize) Then Begin
  Dec(ZLBlockStart,ZLWSize);
  Dec(ZLStrStart,ZLWSize);
  Move(ZLWin^[ZLWSize],ZLWin^[0],ZLStrStart);
  If ZLMatches<2 Then Inc(ZLMatches);
  Inc(Have,ZLWSize);
  If ZLInsert>ZLStrStart Then ZLInsert:=ZLStrStart;
 End;
 If Have>ZLAvailIn Then Have:=ZLAvailIn;
 If Have<>0 Then Begin
  ZLReadBuf(ZLWin,ZLStrStart,Have);
  Inc(ZLStrStart,Have);
  If Have<ZLWSize-ZLInsert Then Inc(ZLInsert,Have) Else Inc(ZLInsert,ZLWSize-
   ZLInsert);
 End;
 If ZLHighWater<ZLStrStart Then ZLHighWater:=ZLStrStart;
 Have:=(ZLBiValid+42) Shr 3;
 Have:=ZLPendSize-Have; If Have>65535 Then Have:=65535;
 MinBlock:=Have; If MinBlock>ZLWSize Then MinBlock:=ZLWSize;
 Left:=ZLStrStart-ZLBlockStart;
 If (Left>=MinBlock) Or (((Left<>0) Or (Flush=4)) And (Flush<>0) And (
  ZLAvailIn=0) And (Left<=Have)) Then Begin
  Len:=Left; If Len>Have Then Len:=Have;
  If (Flush=4) And (ZLAvailIn=0) And (Len=Left) Then Last:=1 Else Last:=0;
  ZLStoredBlock(ZLBlockStart,Len,Last);
  Inc(ZLBlockStart,Len);
  ZLFlushPending;
 End;
 If Last<>0 Then ZLDeflateStored:=2 Else ZLDeflateStored:=0;
End;
Function ZLDeflateFast(Flush: LongInt): LongInt;
Var
 HashHead,BFlush: LongInt;
 Fl: Boolean;
Begin
 Repeat
  If ZLLookahead<ZLMinLook Then Begin
   ZLFillWindow;
   If (ZLLookahead<ZLMinLook) And (Flush=0) Then Begin ZLDeflateFast:=0; Exit;
    End;
   If ZLLookahead=0 Then Break;
  End;
  HashHead:=0;
  If ZLLookahead>=3 Then HashHead:=ZLInsertString(ZLStrStart);
  If (HashHead<>0) And (ZLStrStart-HashHead<=ZLMaxDist) Then ZLMatchLen:=
   ZLLongestMatch(HashHead);
  If ZLMatchLen>=3 Then Begin
   Fl:=ZLTallyDist(ZLStrStart-ZLMatchStart,ZLMatchLen-3);
   Dec(ZLLookahead,ZLMatchLen);
   If (ZLMatchLen<=ZLMaxLazy) And (ZLLookahead>=3) Then Begin
    Dec(ZLMatchLen);
    Repeat
     Inc(ZLStrStart);
     HashHead:=ZLInsertString(ZLStrStart);
     Dec(ZLMatchLen);
    Until ZLMatchLen=0;
    Inc(ZLStrStart);
   End
    Else
   Begin
    Inc(ZLStrStart,ZLMatchLen);
    ZLMatchLen:=0;
    ZLInsH:=ZLWin^[ZLStrStart];
    ZLUpdHash(ZLWin^[ZLStrStart+1]);
   End;
  End
   Else
  Begin
   Fl:=ZLTallyLit(ZLWin^[ZLStrStart]);
   Dec(ZLLookahead); Inc(ZLStrStart);
  End;
  If Fl Then Begin
   ZLFlushBlockOnly(0);
   If ZLAvailOut=0 Then Begin ZLDeflateFast:=0; Exit; End;
  End;
 Until False;
 If ZLStrStart<2 Then ZLInsert:=ZLStrStart Else ZLInsert:=2;
 If Flush=4 Then Begin
  ZLFlushBlockOnly(1);
  If ZLAvailOut=0 Then ZLDeflateFast:=2 Else ZLDeflateFast:=3;
  Exit;
 End;
 If ZLSymNext<>0 Then Begin
  ZLFlushBlockOnly(0);
  If ZLAvailOut=0 Then Begin ZLDeflateFast:=0; Exit; End;
 End;
 ZLDeflateFast:=1;
End;
Function ZLDeflateSlow(Flush: LongInt): LongInt;
Var
 HashHead,MaxInsert: LongInt;
 Fl: Boolean;
Begin
 Fl:=False;
 Repeat
  If ZLLookahead<ZLMinLook Then Begin
   ZLFillWindow;
   If (ZLLookahead<ZLMinLook) And (Flush=0) Then Begin ZLDeflateSlow:=0; Exit;
    End;
   If ZLLookahead=0 Then Break;
  End;
  HashHead:=0;
  If ZLLookahead>=3 Then HashHead:=ZLInsertString(ZLStrStart);
  ZLPrevLen:=ZLMatchLen; ZLPrevMatch:=ZLMatchStart;
  ZLMatchLen:=2;
  If (HashHead<>0) And (ZLPrevLen<ZLMaxLazy) And (ZLStrStart-
   HashHead<=ZLMaxDist) Then Begin
   ZLMatchLen:=ZLLongestMatch(HashHead);
   If (ZLMatchLen<=5) And (ZLMatchLen=3) And (ZLStrStart-ZLMatchStart>4096) Then
    ZLMatchLen:=2;
  End;
  If (ZLPrevLen>=3) And (ZLMatchLen<=ZLPrevLen) Then Begin
   MaxInsert:=ZLStrStart+ZLLookahead-3;
   Fl:=ZLTallyDist(ZLStrStart-1-ZLPrevMatch,ZLPrevLen-3);
   Dec(ZLLookahead,ZLPrevLen-1);
   Dec(ZLPrevLen,2);
   Repeat
    Inc(ZLStrStart);
    If ZLStrStart<=MaxInsert Then HashHead:=ZLInsertString(ZLStrStart);
    Dec(ZLPrevLen);
   Until ZLPrevLen=0;
   ZLMatchAvail:=0;
   ZLMatchLen:=2;
   Inc(ZLStrStart);
   If Fl Then Begin
    ZLFlushBlockOnly(0);
    If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
   End;
  End
   Else
  If ZLMatchAvail<>0 Then Begin
   Fl:=ZLTallyLit(ZLWin^[ZLStrStart-1]);
   If Fl Then ZLFlushBlockOnly(0);
   Inc(ZLStrStart); Dec(ZLLookahead);
   If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
  End
   Else
  Begin
   ZLMatchAvail:=1; Inc(ZLStrStart); Dec(ZLLookahead);
  End;
 Until False;
 If ZLMatchAvail<>0 Then Begin
  Fl:=ZLTallyLit(ZLWin^[ZLStrStart-1]);
  ZLMatchAvail:=0;
 End;
 If ZLStrStart<2 Then ZLInsert:=ZLStrStart Else ZLInsert:=2;
 If Flush=4 Then Begin
  ZLFlushBlockOnly(1);
  If ZLAvailOut=0 Then ZLDeflateSlow:=2 Else ZLDeflateSlow:=3;
  Exit;
 End;
 If ZLSymNext<>0 Then Begin
  ZLFlushBlockOnly(0);
  If ZLAvailOut=0 Then Begin ZLDeflateSlow:=0; Exit; End;
 End;
 ZLDeflateSlow:=1;
End;
Procedure ZLLmInit;Begin
 ZLClearHash;
 ZLMaxLazy:=ZLCfg[ZLLevel,1]; ZLGood:=ZLCfg[ZLLevel,0];
 ZLNice:=ZLCfg[ZLLevel,2]; ZLMaxChain:=ZLCfg[ZLLevel,3];
 ZLStrStart:=0; ZLBlockStart:=0; ZLLookahead:=0; ZLInsert:=0;
 ZLMatchLen:=2; ZLPrevLen:=2; ZLMatchAvail:=0; ZLInsH:=0;
End;
Procedure ZLDeflateInit(Level: LongInt);Begin
 If Level<0 Then Level:=6;
 If Level>9 Then Level:=9;
 ZLStaticInit;
 GetMem(ZLWin,ZLWinSize+512); FillChar(ZLWin^,ZLWinSize+512,0);
 GetMem(ZLPend,ZLPendSize);
 GetMem(ZLPrev,ZLWSize*2); GetMem(ZLHead,ZLWSize*2);
 FillChar(ZLPrev^,ZLWSize*2,0);
 ZLHighWater:=0; ZLLevel:=Level; ZLWrap:=1;
 ZLTotalIn:=0; ZLTotalOut:=0; ZLPending:=0; ZLPendOut:=0;
 ZLStatus:=42; ZLAdler:=1; ZLLastFlush:=-2;
 ZLBiBuf:=0; ZLBiValid:=0;
 ZLInitBlock;
 ZLLmInit;
 ZLInPos:=0; ZLAvailIn:=0; ZLOutPos:=0; ZLAvailOut:=0;
End;
Procedure ZLDeflateEnd;Begin
 FreeMem(ZLWin,ZLWinSize+512); FreeMem(ZLPend,ZLPendSize);
 FreeMem(ZLPrev,ZLWSize*2); FreeMem(ZLHead,ZLWSize*2);
End;
Function ZLDeflate(Flush: LongInt): LongInt;
Var
 OldFlush,Header,LevelFlags,BState: LongInt;
Begin
 If ZLAvailOut=0 Then Begin ZLDeflate:=-5; Exit; End;
 If (ZLStatus=666) And (Flush<>4) Then Begin ZLDeflate:=-2; Exit; End;
 OldFlush:=ZLLastFlush; ZLLastFlush:=Flush;
 If ZLPending<>0 Then Begin
  ZLFlushPending;
  If ZLAvailOut=0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
 End
  Else
 If (ZLAvailIn=0) And (Flush<>4) And
 (Flush*2-Ord(Flush>4)*9<=OldFlush*2-Ord(OldFlush>4)*9) Then Begin
  ZLDeflate:=-5; Exit;
 End;
 If (ZLStatus=666) And (ZLAvailIn<>0) Then Begin ZLDeflate:=-5; Exit; End;
 If ZLStatus=42 Then Begin
  Header:=(8+((15-8) Shl 4)) Shl 8;
  If ZLLevel<2 Then LevelFlags:=0
   Else If ZLLevel<6 Then LevelFlags:=1
   Else If ZLLevel=6 Then LevelFlags:=2
   Else LevelFlags:=3;
  Header:=Header Or (LevelFlags Shl 6);
  Header:=Header+31-(Header Mod 31);
  ZLPutByte(Header Shr 8); ZLPutByte(Header And 255);
  ZLAdler:=1;
  ZLStatus:=113;
  ZLFlushPending;
  If ZLPending<>0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
 End;
 If (ZLAvailIn<>0) Or (ZLLookahead<>0) Or ((Flush<>0) And (ZLStatus<>666)) Then
  Begin
  If ZLLevel=0 Then BState:=ZLDeflateStored(Flush)
   Else If ZLLevel<=3 Then BState:=ZLDeflateFast(Flush)
   Else BState:=ZLDeflateSlow(Flush);
  If (BState=2) Or (BState=3) Then ZLStatus:=666;
  If (BState=0) Or (BState=2) Then Begin
   If ZLAvailOut=0 Then ZLLastFlush:=-1;
   ZLDeflate:=0; Exit;
  End;
  If (BState=1) And (Flush=2) Then Begin
   ZLStoredBlock(0,0,0);
   ZLFlushPending;
   If ZLAvailOut=0 Then Begin ZLLastFlush:=-1; ZLDeflate:=0; Exit; End;
  End;
 End;
 If Flush<>4 Then Begin ZLDeflate:=0; Exit; End;
 If ZLWrap<=0 Then Begin ZLDeflate:=1; Exit; End;
 ZLPutByte((ZLAdler Shr 24) And 255); ZLPutByte((ZLAdler Shr 16) And 255);
 ZLPutByte((ZLAdler Shr 8) And 255); ZLPutByte(ZLAdler And 255);
 ZLFlushPending;
 If ZLWrap>0 Then ZLWrap:=-ZLWrap;
 If ZLPending<>0 Then ZLDeflate:=0 Else ZLDeflate:=1;
End;

{ ===== Inflate : le meme algorithme que ZxInflate du noyau (partie 13f) ===== }
Const
 IxLBase : Array[0..28] Of LongInt = (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,
  35,43,51,59,67,83,99,115,131,163,195,227,258);
 IxLExt : Array[0..28] Of LongInt = (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,
  4,4,5,5,5,5,0);
 IxDBase : Array[0..29] Of LongInt = (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,
  257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
 IxDExt : Array[0..29] Of LongInt = (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,
  10,10,11,11,12,12,13,13);
 IxClOrd : Array[0..18] Of LongInt = (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,
  1,15);
Var
 IxSrc, IxDst : PEABuffer;
 IxIn, IxInEnd, IxBuf, IxCnt, IxOut, IxOutEnd : LongInt;
 IxTCnt : Array[0..31] Of LongInt;
 IxTSym : Array[0..639] Of LongInt;
 IxFast : Array[0..2047] Of LongInt;
 IxLens, IxTmp : Array[0..319] Of LongInt;

Procedure IxFill;
Begin
 While IxCnt <= 23 Do Begin
  If IxIn < IxInEnd Then Begin
   IxBuf := IxBuf Or (LongInt(IxSrc^[IxIn]) Shl IxCnt);
   Inc(IxIn);
  End;
  IxCnt := IxCnt + 8;
 End;
End;

Function IxBits(N : LongInt) : LongInt;
Begin
 IxFill;
 IxBits := IxBuf And ((1 Shl N) - 1);
 IxBuf := IxBuf Shr N;
 IxCnt := IxCnt - N;
End;

Function IxBuild(T, N : LongInt) : Boolean;
Var L, S, C, R, J, Left : LongInt; Offs, Next : Array[0..16] Of LongInt;
Begin
 IxBuild := False;
 For L := 0 To 15 Do IxTCnt[T * 16 + L] := 0;
 For S := 0 To N - 1 Do Inc(IxTCnt[T * 16 + IxLens[S]]);
 IxTCnt[T * 16] := 0;
 Left := 1;
 For L := 1 To 15 Do Begin
  Left := Left * 2 - IxTCnt[T * 16 + L];
  If Left < 0 Then Exit;
 End;
 Offs[1] := 0;
 For L := 1 To 14 Do Offs[L + 1] := Offs[L] + IxTCnt[T * 16 + L];
 C := 0; Next[0] := 0;
 For L := 1 To 15 Do Begin
  C := (C + IxTCnt[T * 16 + L - 1]) Shl 1;
  Next[L] := C;
 End;
 For J := 0 To 1023 Do IxFast[T * 1024 + J] := 0;
 For S := 0 To N - 1 Do Begin
  L := IxLens[S];
  If L > 0 Then Begin
   IxTSym[T * 320 + Offs[L]] := S; Inc(Offs[L]);
   C := Next[L]; Inc(Next[L]);
   If L <= 10 Then Begin
    R := 0;
    For J := 1 To L Do Begin R := (R Shl 1) Or (C And 1); C := C Shr 1; End;
    J := R;
    While J < 1024 Do Begin IxFast[T * 1024 + J] := S * 16 + L; J := J + (1 Shl L); End;
   End;
  End;
 End;
 IxBuild := True;
End;

Function IxDecode(T : LongInt) : LongInt;
Var E, Code, First, Index, Count, L, B : LongInt;
Begin
 IxFill;
 E := IxFast[T * 1024 + (IxBuf And 1023)];
 If E <> 0 Then Begin
  L := E And 15;
  IxBuf := IxBuf Shr L; IxCnt := IxCnt - L;
  IxDecode := E Shr 4;
  Exit;
 End;
 Code := 0; First := 0; Index := 0; B := IxBuf;
 For L := 1 To 15 Do Begin
  Code := Code Or (B And 1); B := B Shr 1;
  Count := IxTCnt[T * 16 + L];
  If (Code >= First) And (Code - First < Count) Then Begin
   IxBuf := IxBuf Shr L; IxCnt := IxCnt - L;
   IxDecode := IxTSym[T * 320 + Index + Code - First];
   Exit;
  End;
  Index := Index + Count; First := (First + Count) Shl 1; Code := Code Shl 1;
 End;
 IxDecode := -1;
End;

{ flux deflate brut IxSrc[Src..Src+SLen-1] -> IxDst[0..DCap-1] ; rend la
  longueur produite, -1 si le flux est invalide }
Function IxInflate(Src, SLen, DCap : LongInt) : LongInt;
Var Last, Typ, N, I, Sym, Len, Dist, HLit, HDist, HCLen, P, Rep, V : LongInt;
Begin
 IxInflate := -1;
 IxIn := Src; IxInEnd := Src + SLen; IxBuf := 0; IxCnt := 0;
 IxOut := 0; IxOutEnd := DCap;
 Repeat
  Last := IxBits(1); Typ := IxBits(2);
  If Typ = 0 Then Begin
   I := IxCnt And 7; IxBuf := IxBuf Shr I; IxCnt := IxCnt - I;
   N := IxBits(16);
   If (N Xor IxBits(16)) <> $FFFF Then Exit;
   If IxOut + N > IxOutEnd Then Exit;
   For I := 1 To N Do Begin IxDst^[IxOut] := IxBits(8); Inc(IxOut); End;
  End
  Else If Typ = 1 Then Begin
   For I := 0 To 143 Do IxLens[I] := 8;
   For I := 144 To 255 Do IxLens[I] := 9;
   For I := 256 To 279 Do IxLens[I] := 7;
   For I := 280 To 287 Do IxLens[I] := 8;
   If Not IxBuild(0, 288) Then Exit;
   For I := 0 To 29 Do IxLens[I] := 5;
   If Not IxBuild(1, 30) Then Exit;
  End
  Else If Typ = 2 Then Begin
   HLit := IxBits(5) + 257; HDist := IxBits(5) + 1; HCLen := IxBits(4) + 4;
   If (HLit > 286) Or (HDist > 30) Then Exit;
   For I := 0 To 18 Do IxLens[I] := 0;
   For I := 0 To HCLen - 1 Do IxLens[IxClOrd[I]] := IxBits(3);
   If Not IxBuild(0, 19) Then Exit;
   P := 0;
   While P < HLit + HDist Do Begin
    Sym := IxDecode(0);
    If Sym < 0 Then Exit;
    If Sym < 16 Then Begin IxTmp[P] := Sym; Inc(P); End
    Else Begin
     If Sym = 16 Then Begin
      If P = 0 Then Exit;
      V := IxTmp[P - 1]; Rep := 3 + IxBits(2);
     End
     Else If Sym = 17 Then Begin V := 0; Rep := 3 + IxBits(3); End
     Else Begin V := 0; Rep := 11 + IxBits(7); End;
     If P + Rep > HLit + HDist Then Exit;
     While Rep > 0 Do Begin IxTmp[P] := V; Inc(P); Dec(Rep); End;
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
    If Sym < 256 Then Begin
     If (Sym < 0) Or (IxOut >= IxOutEnd) Then Exit;
     IxDst^[IxOut] := Sym; Inc(IxOut);
    End
    Else If Sym > 256 Then Begin
     Sym := Sym - 257;
     If Sym > 28 Then Exit;
     Len := IxLBase[Sym] + IxBits(IxLExt[Sym]);
     Sym := IxDecode(1);
     If (Sym < 0) Or (Sym > 29) Then Exit;
     Dist := IxDBase[Sym] + IxBits(IxDExt[Sym]);
     If (Dist > IxOut) Or (IxOut + Len > IxOutEnd) Then Exit;
     For I := 0 To Len - 1 Do IxDst^[IxOut + I] := IxDst^[IxOut + I - Dist];
     IxOut := IxOut + Len;
    End;
   Until Sym = 256;
  If IxIn > IxInEnd Then Exit;
 Until Last = 1;
 IxInflate := IxOut;
End;

Function Adler32(B : PEABuffer; N : LongInt) : LongWord;
Var S1, S2 : LongWord; I, K, P : LongInt;
Begin
 S1 := 1; S2 := 0; P := 0;
 While N > 0 Do Begin
  K := N; If K > 3800 Then K := 3800;
  N := N - K;
  For I := 1 To K Do Begin S1 := S1 + B^[P]; S2 := S2 + S1; Inc(P); End;
  S1 := S1 Mod 65521; S2 := S2 Mod 65521;
 End;
 Adler32 := (S2 Shl 16) Or S1;
End;

{ ===== Archive ===== }

Function Up(S : String) : String;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  Up := S;
End;

Procedure PutB(B : Byte);
Begin
  BlockWrite(Pak, B, 1);
End;

Procedure PutName(Kind : Char; Name : String);
Begin
  PutB(Ord(Kind));
  PutB(Length(Name));
  If Length(Name) > 0 Then BlockWrite(Pak, Name[1], Length(Name));
End;

Procedure PutLong(V : LongInt);
Begin
  PutB(V And 255); PutB((V Shr 8) And 255); PutB((V Shr 16) And 255); PutB((V Shr 24) And 255);
End;

Function Skip(Name : String) : Boolean;
Var E : String; P : Integer;
Begin
  Skip := (Name = '') Or (Name[1] = '.');
  P := Length(Name);
  While (P > 0) And (Name[P] <> '.') Do Dec(P);
  If P > 0 Then
  Begin
    E := Up(Copy(Name, P, 4));
    If (E = '.DAT') Or (E = '.DDF') Or (E = '.BAK') Then Skip := True;
  End;
End;

Procedure Fatal(S : String);
Begin
  WriteLn('MKPAK : ', S);
  Halt(1);
End;

{ /Z : fichier compresse (entree 'Z'), ou stocke ('F') si la compression
  ne l'allege pas ; le flux est verifie avant d'etre ecrit }
Procedure AddFileZ(Src, Rel : String);
Var F : File; B, C : PEABuffer; N, CLen, K : LongInt; Ad : LongWord; Ok : Boolean;
Begin
  Assign(F, Src);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Fatal('lecture impossible : ' + Src);
  N := FileSize(F);
  GetMem(B, N + 16);
  If N > 0 Then BlockRead(F, B^, N);
  Close(F);
  CLen := N + N Div 8 + 65536;
  GetMem(C, CLen);
  ZLDeflateInit(9);
  ZLOut := C; ZLOutPos := 0; ZLAvailOut := CLen;
  ZLIn := B; ZLInPos := 0; ZLAvailIn := N;
  K := ZLDeflate(4);
  ZLDeflateEnd;
  CLen := ZLOutPos;
  If (K <> 1) Or (CLen < 6) Then Fatal('echec du compresseur : ' + Src);
  { verification : decompresser comme le feront INSTALL et le noyau }
  Ad := Adler32(B, N);
  GetMem(IxDst, N + 16);
  IxSrc := C;
  K := IxInflate(2, CLen - 6, N);
  Ok := (K = N) And ((N = 0) Or (CompareByte(IxDst^, B^, N) = 0)) And
        (C^[CLen - 4] = (Ad Shr 24) And 255) And (C^[CLen - 3] = (Ad Shr 16) And 255) And
        (C^[CLen - 2] = (Ad Shr 8) And 255) And (C^[CLen - 1] = Ad And 255);
  FreeMem(IxDst);
  If Not Ok Then Fatal('la verification de la decompression a echoue : ' + Src);
  If CLen < N Then
  Begin
    PutName('Z', Rel);
    PutLong(N);
    PutLong(CLen);
    BlockWrite(Pak, C^, CLen);
    Inc(NZ);
    PakBytes := PakBytes + CLen;
  End
  Else
  Begin
    PutName('F', Rel);
    PutLong(N);
    If N > 0 Then BlockWrite(Pak, B^, N);
    PakBytes := PakBytes + N;
  End;
  FreeMem(C);
  FreeMem(B);
  Inc(NFiles);
  Total := Total + N;
End;

Procedure AddFile(Src, Rel : String);
Var F : File; N, Sz : LongInt; R : Word;
Begin
  If Compress Then
  Begin
    AddFileZ(Src, Rel);
    Exit;
  End;
  Assign(F, Src);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('MKPAK : lecture impossible : ', Src);
    Halt(1);
  End;
  Sz := FileSize(F);
  PutName('F', Rel);
  PutLong(Sz);
  N := Sz;
  While N > 0 Do
  Begin
    If N > SizeOf(Buf) Then R := SizeOf(Buf) Else R := N;
    BlockRead(F, Buf, R);
    BlockWrite(Pak, Buf, R);
    Dec(N, R);
  End;
  Close(F);
  Inc(NFiles);
  Inc(Total, Sz);
End;

Type
  TNames = Array[1..MaxNames] Of String[64];
  TFlags = Array[1..MaxNames] Of Boolean;

Procedure AddDir(Src, Rel : String);
Var SR : SearchRec; Names : ^TNames; IsDir : ^TFlags; N, K, J : Integer;
    Sep, Sub, T : String; Bt : Boolean;
Begin
  If Rel <> '' Then
  Begin
    PutName('D', Rel);
    Inc(NDirs);
  End;
  New(Names); New(IsDir);
  { d'abord la liste (FindFirst ne peut pas etre imbrique sous TP) }
  N := 0;
  FindFirst(Src + PathSep + '*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      If N >= MaxNames Then Fatal('trop d''entrees dans ' + Src);
      Inc(N);
      Names^[N] := SR.Name;
      IsDir^[N] := (SR.Attr And Directory) <> 0;
    End;
    FindNext(SR);
  End;
  {$IFDEF FPC}
  FindClose(SR);
  {$ENDIF}
  { /Z : noms tries (sans /Z, l'ordre du systeme, comme avant) }
  If Compress Then
    For K := 1 To N - 1 Do
      For J := K + 1 To N Do
        If Up(Names^[J]) < Up(Names^[K]) Then
        Begin
          T := Names^[K]; Names^[K] := Names^[J]; Names^[J] := T;
          Bt := IsDir^[K]; IsDir^[K] := IsDir^[J]; IsDir^[J] := Bt;
        End;
  If Rel = '' Then Sep := '' Else Sep := Rel + '\';
  For K := 1 To N Do
  Begin
    Sub := Src + PathSep + Names^[K];
    If IsDir^[K] Then AddDir(Sub, Sep + Up(Names^[K]))
    Else If Not Skip(Names^[K]) Then AddFile(Sub, Sep + Up(Names^[K]));
  End;
  Dispose(Names); Dispose(IsDir);
End;

Var
  K, A : Integer;

Begin
  Compress := False;
  A := 1;
  If (ParamCount >= 1) And ((ParamStr(1) = '/Z') Or (ParamStr(1) = '/z')) Then
  Begin
    Compress := True;
    A := 2;
  End;
  If ParamCount < A + 1 Then
  Begin
    WriteLn('Syntaxe : MKPAK [/Z] archive.pak dossier [dossier_vide ...]');
    WriteLn('  /Z : archive compressee (version 2 : entrees Z, flux zlib)');
    Halt(1);
  End;
  Assign(Pak, ParamStr(A));
  {$I-} Rewrite(Pak, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('MKPAK : ecriture impossible : ', ParamStr(A));
    Halt(1);
  End;
  BlockWrite(Pak, 'UPAK', 4);
  If Compress Then PutB(2) Else PutB(1);
  NFiles := 0; NDirs := 0; Total := 0; PakBytes := 0; NZ := 0;
  AddDir(ParamStr(A + 1), '');
  For K := A + 2 To ParamCount Do
  Begin
    PutName('D', Up(ParamStr(K)));
    Inc(NDirs);
  End;
  PutB(Ord('E'));
  Close(Pak);
  If Compress Then
    WriteLn(ParamStr(A), ' : ', NFiles, ' fichiers (', NZ, ' compresses), ', NDirs, ' dossiers, ', Total,
            ' octets -> ', PakBytes, ' octets de donnees')
  Else
    WriteLn(ParamStr(A), ' : ', NFiles, ' fichiers, ', NDirs, ' dossiers, ', Total, ' octets.');
End.

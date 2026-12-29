{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Free Pascal 3.2 (outil hote))
  @description: MKZEXE - compresse les gros programmes (EXE) du CD-ROM
                d'OS2-Zero ; le noyau les decompresse au chargement.
}

Program MKZEXE;

{ Syntaxe :
    MKZEXE [/SEUIL:n] [/SAUF:NOM.EXE[,NOM.EXE...]] [/D] [/Q] dossier|fichier ...

  - Sans /D : chaque programme .EXE de plus de n octets (102400 par
    defaut, soit 100 Ko ; 755000, puis 300000 auparavant) est remplace par sa version compressee (format OS2Z). Les
    DLL et les autres fichiers ne sont jamais touches, ni un .EXE deja
    compresse, ni un .EXE que le format ne peut pas decrire (en-tete MZ
    sans en-tete PE ou LX, zone reservee 1Ch-3Bh de l'en-tete MZ non
    nulle), ni un .EXE que la compression n'allege pas.
  - /D : remet les .EXE compresses dans leur etat d'origine.
  - /SAUF:NOM.EXE,... : programmes laisses tels quels quelle que soit
    leur taille (KERNEL/BUILD.sh : /SAUF:SQLCMD.EXE) ; l'option peut
    etre repetee.
  - /Q : n'affiche que le bilan.

  Format OS2Z (petit-boutiste, lu par la partie 13f de KERNEL/OS2KRNL.PAS) :
    - les Hdr premiers octets du programme (4096, ou SizeOfHeaders d'un
      PE s'il est plus grand) tels quels : talon MZ, en-tete PE ou LX,
      table des sections. DosQueryAppType, IsDosFile et le bureau lisent
      donc l'en-tete comme avant ;
    - dans la zone reservee de l'en-tete MZ (1Ch a 3Bh, nulle dans le
      programme d'origine), le descripteur :
        1Ch 'OS2Z'                   20h taille d'origine
        24h Hdr (octets gardes)      28h position de la table des zones
        2Ch zones (mot), version (1) 30h position du flux zlib
        34h longueur du flux         38h Adler-32 du programme d'origine
    - la table des zones claires (12 octets chacune : position dans le
      programme d'origine, longueur, position dans le fichier) puis les
      zones : copies non compressees des sections qui contiennent la
      table d'importation et la table d'exportation d'un PE (le bureau,
      EXPLORER et NC y cherchent PMWIN pour reconnaitre un programme de
      Presentation Manager, sans rien decompresser) ;
    - le flux zlib (RFC 1950 : deflate RFC 1951 et Adler-32) du
      programme d'origine entier.
  Le compresseur est le deflate (niveau 9) porte de zlib dans
  APPS/ANYMP4.PAS (ecriture des PNG) ; chaque fichier est decompresse
  ici par le meme algorithme que le noyau (inflate a tables de 10 bits)
  et compare a l'original avant d'etre remplace. }

{$MODE OBJFPC}
{$H-}

Uses SysUtils;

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

{ ===== Fichiers ===== }
Const
 Sig = $5A32534F;   { 'OS2Z' }
Var
 Seuil : LongInt;
 Sauf : String;     { ,NOM.EXE,NOM.EXE, : programmes exclus par /SAUF: }
 Decomp, Quiet : Boolean;
 NDone, NSkip, NErr : LongInt;
 TotBefore, TotAfter : Int64;

Function RdL(B : PEABuffer; P : LongInt) : LongInt;
Begin
 RdL := B^[P] Or (B^[P + 1] Shl 8) Or (B^[P + 2] Shl 16) Or (LongInt(B^[P + 3]) Shl 24);
End;

Function RdW(B : PEABuffer; P : LongInt) : LongInt;
Begin
 RdW := B^[P] Or (B^[P + 1] Shl 8);
End;

Procedure WrL(B : PEABuffer; P, V : LongInt);
Begin
 B^[P] := V And 255; B^[P + 1] := (V Shr 8) And 255;
 B^[P + 2] := (V Shr 16) And 255; B^[P + 3] := (V Shr 24) And 255;
End;

Function LoadFile(Const Nm : String; Var B : PEABuffer; Var N : LongInt) : Boolean;
Var F : File;
Begin
 LoadFile := False; B := Nil; N := 0;
 AssignFile(F, Nm); FileMode := 0;
 {$I-} Reset(F, 1); {$I+}
 If IOResult <> 0 Then Exit;
 N := FileSize(F);
 GetMem(B, N + 16);
 BlockRead(F, B^, N);
 CloseFile(F);
 LoadFile := IOResult = 0;
End;

Function SaveFile(Const Nm : String; B : PEABuffer; N : LongInt) : Boolean;
Var F : File; T : String;
Begin
 SaveFile := False;
 T := Nm + '.$$$';
 AssignFile(F, T);
 {$I-} Rewrite(F, 1); {$I+}
 If IOResult <> 0 Then Exit;
 BlockWrite(F, B^, N);
 CloseFile(F);
 If IOResult <> 0 Then Exit;
 If Not DeleteFile(Nm) Then Exit;
 SaveFile := RenameFile(T, Nm);
End;

Procedure Say(Const S : String);
Begin
 If Not Quiet Then WriteLn(S);
End;

{ section d'un PE qui contient l'adresse virtuelle relative R : position
  et longueur dans le fichier, Faux si aucune }
Function PeSection(B : PEABuffer; N, Pe, R : LongInt; Var FOfs, FLen : LongInt) : Boolean;
Var NSec, Opt, I, S, VA, VS, Raw, RS : LongInt;
Begin
 PeSection := False;
 NSec := RdW(B, Pe + 6);
 Opt := Pe + 24 + RdW(B, Pe + 20);
 For I := 0 To NSec - 1 Do Begin
  S := Opt + I * 40;
  If S + 40 > N Then Exit;
  VS := RdL(B, S + 8); VA := RdL(B, S + 12); RS := RdL(B, S + 16); Raw := RdL(B, S + 20);
  If VS < RS Then VS := RS;
  If (R >= VA) And (R < VA + VS) And (RS > 0) And (Raw + RS <= N) Then Begin
   FOfs := Raw; FLen := RS;
   PeSection := True;
   Exit;
  End;
 End;
End;

Procedure Pack(Const Nm : String);
Var B, C, O : PEABuffer; N, Lfa, Hdr, Pe, I, K, NZ, ZTab, CLen, OLen, Pos, Rva, FO, FL : LongInt;
    ZOfs, ZLen : Array[0..3] Of LongInt; Ok, Dup : Boolean; Ad : LongWord;
Begin
 If Not LoadFile(Nm, B, N) Then Begin WriteLn('MKZEXE : ', Nm, ' illisible'); Inc(NErr); Exit; End;
 Try
  If (N >= 64) And (RdW(B, 0) = $5A4D) And (RdL(B, $1C) = Sig) Then Begin
   Say(ExtractFileName(Nm) + ' : deja compresse'); Inc(NSkip); Exit;
  End;
  If N <= Seuil Then Begin Inc(NSkip); Exit; End;
  Lfa := 0;
  If (N >= 64) And (RdW(B, 0) = $5A4D) Then Lfa := RdL(B, $3C);
  Ok := (Lfa >= 64) And (Lfa + 248 < N);
  For I := $1C To $3B Do If B^[I] <> 0 Then Ok := False;
  If Ok Then Ok := ((B^[Lfa] = Ord('P')) And (B^[Lfa + 1] = Ord('E')) And (B^[Lfa + 2] = 0) And (B^[Lfa + 3] = 0)) Or
                   ((B^[Lfa] = Ord('L')) And (B^[Lfa + 1] = Ord('X')));
  If Not Ok Then Begin
   WriteLn('MKZEXE : ', ExtractFileName(Nm), ' laisse tel quel (ni PE ni LX, ou zone reservee de l''en-tete MZ occupee)');
   Inc(NSkip); Exit;
  End;
  { tete gardee telle quelle : 4096 octets, ou tous les en-tetes du PE }
  Hdr := 4096;
  NZ := 0;
  If B^[Lfa] = Ord('P') Then Begin
   Pe := Lfa;
   K := RdL(B, Pe + 24 + 60);   { SizeOfHeaders }
   If (K > Hdr) And (K < N) Then Hdr := K;
   { zones claires : sections des tables d'exportation (0) et
     d'importation (1), si elles ne depassent pas 256 Ko }
   For I := 0 To 1 Do Begin
    If RdW(B, Pe + 24) = $20B Then Rva := RdL(B, Pe + 24 + 112 + I * 8)
    Else Rva := RdL(B, Pe + 24 + 96 + I * 8);
    If (Rva <> 0) And PeSection(B, N, Pe, Rva, FO, FL) And (FL <= 262144) And (FO >= Hdr) Then Begin
     Dup := False;
     For K := 0 To NZ - 1 Do If ZOfs[K] = FO Then Dup := True;
     If Not Dup Then Begin ZOfs[NZ] := FO; ZLen[NZ] := FL; Inc(NZ); End;
    End;
   End;
  End;
  If Hdr > N Then Hdr := N;
  { compression du programme entier (zlib, niveau 9) }
  CLen := N + N Div 8 + 65536;
  GetMem(C, CLen);
  ZLDeflateInit(9);
  ZLOut := C; ZLOutPos := 0; ZLAvailOut := CLen;
  ZLIn := B; ZLInPos := 0; ZLAvailIn := N;
  K := ZLDeflate(4);
  ZLDeflateEnd;
  CLen := ZLOutPos;
  If (K <> 1) Or (CLen < 6) Then Begin
   WriteLn('MKZEXE : ', ExtractFileName(Nm), ' : echec du compresseur (', K, ')');
   FreeMem(C); Inc(NErr); Exit;
  End;
  { verification : decompresser comme le noyau et comparer }
  Ad := Adler32(B, N);
  GetMem(IxDst, N + 16);
  IxSrc := C;
  K := IxInflate(2, CLen - 6, N);
  Ok := (K = N) And (CompareMem(IxDst, B, N)) And
        (LongWord(RdL(C, CLen - 4)) = ((Ad Shr 24) Or ((Ad Shr 8) And $FF00) Or ((Ad Shl 8) And $FF0000) Or (Ad Shl 24)));
  FreeMem(IxDst);
  If Not Ok Then Begin
   WriteLn('MKZEXE : ', ExtractFileName(Nm), ' : la verification de la decompression a echoue');
   FreeMem(C); Inc(NErr); Exit;
  End;
  { fichier OS2Z : tete, table des zones, zones, flux }
  ZTab := (Hdr + 3) And Not 3;
  Pos := ZTab + NZ * 12;
  For I := 0 To NZ - 1 Do Pos := Pos + ZLen[I];
  OLen := Pos + CLen;
  If OLen >= N Then Begin
   Say(ExtractFileName(Nm) + ' : la compression ne l''allege pas, laisse tel quel');
   FreeMem(C); Inc(NSkip); Exit;
  End;
  GetMem(O, OLen);
  FillChar(O^, OLen, 0);
  Move(B^, O^, Hdr);
  Pos := ZTab + NZ * 12;
  For I := 0 To NZ - 1 Do Begin
   WrL(O, ZTab + I * 12, ZOfs[I]); WrL(O, ZTab + I * 12 + 4, ZLen[I]); WrL(O, ZTab + I * 12 + 8, Pos);
   Move(B^[ZOfs[I]], O^[Pos], ZLen[I]);
   Pos := Pos + ZLen[I];
  End;
  Move(C^, O^[Pos], CLen);
  WrL(O, $1C, Sig); WrL(O, $20, N); WrL(O, $24, Hdr); WrL(O, $28, ZTab);
  WrL(O, $2C, NZ Or (1 Shl 16)); WrL(O, $30, Pos); WrL(O, $34, CLen); WrL(O, $38, LongInt(Ad));
  FreeMem(C);
  If Not SaveFile(Nm, O, OLen) Then Begin
   WriteLn('MKZEXE : ', Nm, ' : ecriture impossible'); FreeMem(O); Inc(NErr); Exit;
  End;
  FreeMem(O);
  Say(Format('%-12s %9d -> %9d octets (%d %%, %d zone(s) claire(s))',
   [ExtractFileName(Nm), N, OLen, (OLen * 100) Div N, NZ]));
  Inc(NDone); TotBefore := TotBefore + N; TotAfter := TotAfter + OLen;
 Finally
  FreeMem(B);
 End;
End;

Procedure Unpack(Const Nm : String);
Var B : PEABuffer; N, Orig, SOfs, SLen, I, K : LongInt;
Begin
 If Not LoadFile(Nm, B, N) Then Begin WriteLn('MKZEXE : ', Nm, ' illisible'); Inc(NErr); Exit; End;
 Try
  If Not ((N >= 64) And (RdW(B, 0) = $5A4D) And (RdL(B, $1C) = Sig)) Then Begin Inc(NSkip); Exit; End;
  Orig := RdL(B, $20); SOfs := RdL(B, $30); SLen := RdL(B, $34);
  If (Orig < 64) Or (SOfs + SLen > N) Or (SLen < 6) Then Begin
   WriteLn('MKZEXE : ', ExtractFileName(Nm), ' : descripteur OS2Z invalide'); Inc(NErr); Exit;
  End;
  GetMem(IxDst, Orig + 16);
  IxSrc := B;
  K := IxInflate(SOfs + 2, SLen - 6, Orig);
  If (K <> Orig) Or (Adler32(IxDst, Orig) <> LongWord(RdL(B, $38))) Then Begin
   WriteLn('MKZEXE : ', ExtractFileName(Nm), ' : flux endommage'); FreeMem(IxDst); Inc(NErr); Exit;
  End;
  For I := $1C To $3B Do IxDst^[I] := 0;
  If Not SaveFile(Nm, IxDst, Orig) Then Begin
   WriteLn('MKZEXE : ', Nm, ' : ecriture impossible'); FreeMem(IxDst); Inc(NErr); Exit;
  End;
  FreeMem(IxDst);
  Say(Format('%-12s %9d -> %9d octets (decompresse)', [ExtractFileName(Nm), N, Orig]));
  Inc(NDone); TotBefore := TotBefore + N; TotAfter := TotAfter + Orig;
 Finally
  FreeMem(B);
 End;
End;

Procedure DoFile(Const Nm : String);
Begin
 { seulement les programmes .EXE : jamais les DLL, IFS, le noyau
   (OS2KRNL), son chargeur (OS2LDR) ni l'amorce (OS2BOOT) }
 If UpperCase(ExtractFileExt(Nm)) <> '.EXE' Then Exit;
 { programmes exclus par /SAUF: (ex. SQLCMD.EXE) : laisses tels quels }
 If Pos(',' + UpperCase(ExtractFileName(Nm)) + ',', Sauf) > 0 Then
 Begin
  If Not Quiet Then WriteLn('MKZEXE : ', ExtractFileName(Nm), ' exclu (/SAUF:)');
  Exit;
 End;
 If Decomp Then Unpack(Nm) Else Pack(Nm);
End;

Procedure DoArg(Const A : String);
Var SR : TSearchRec; D : String;
Begin
 If DirectoryExists(A) Then Begin
  D := IncludeTrailingPathDelimiter(A);
  If FindFirst(D + '*', faAnyFile, SR) = 0 Then Begin
   Repeat
    If (SR.Attr And faDirectory) = 0 Then DoFile(D + SR.Name);
   Until FindNext(SR) <> 0;
   FindClose(SR);
  End;
 End
 Else If FileExists(A) Then DoFile(A)
 Else Begin WriteLn('MKZEXE : ', A, ' introuvable'); Inc(NErr); End;
End;

{ option de la ligne de commande ? (un chemin absolu d'Unix commence
  aussi par /) }
Function IsOpt(S : String) : Boolean;
Begin
 S := UpperCase(S);
 IsOpt := (Copy(S, 1, 7) = '/SEUIL:') Or (Copy(S, 1, 6) = '/SAUF:') Or (S = '/D') Or (S = '/Q');
End;

Var
 I, NArg : LongInt;
 S : String;
Begin
 Seuil := 102400; Decomp := False; Quiet := False; Sauf := ',';
 NDone := 0; NSkip := 0; NErr := 0; TotBefore := 0; TotAfter := 0;
 NArg := 0;
 For I := 1 To ParamCount Do Begin
  S := UpperCase(ParamStr(I));
  If Copy(S, 1, 7) = '/SEUIL:' Then Seuil := StrToIntDef(Copy(S, 8, 20), 102400)
  Else If Copy(S, 1, 6) = '/SAUF:' Then Sauf := Sauf + Copy(S, 7, 200) + ','
  Else If S = '/D' Then Decomp := True
  Else If S = '/Q' Then Quiet := True
  Else Inc(NArg);
 End;
 If NArg = 0 Then Begin
  WriteLn('MKZEXE [/SEUIL:n] [/SAUF:NOM.EXE[,NOM.EXE...]] [/D] [/Q] dossier|fichier ...');
  WriteLn('  compresse les programmes .EXE de plus de n octets (102400 par defaut)');
  WriteLn('  sauf ceux de /SAUF: (laisses tels quels)');
  WriteLn('  au format OS2Z, decompresse par le noyau d''OS2-Zero au chargement ;');
  WriteLn('  /D : remet les programmes compresses dans leur etat d''origine');
  Halt(1);
 End;
 For I := 1 To ParamCount Do Begin
  S := ParamStr(I);
  If Not IsOpt(S) Then DoArg(S);
 End;
 If Decomp Then
  WriteLn('MKZEXE : ', NDone, ' programme(s) decompresse(s) : ', TotBefore, ' -> ', TotAfter, ' octets')
 Else
  WriteLn('MKZEXE : ', NDone, ' programme(s) compresse(s) : ', TotBefore, ' -> ', TotAfter,
          ' octets (gain ', TotBefore - TotAfter, ')');
 If NErr > 0 Then Halt(2);
End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: UNPACK - extraire les fichiers d'une archive .PAK.
}

{ UNPACK [unite:[chemin]]nomfich [unite:[chemin]] [/V] [/F] [/N:nomfich]
  UNPACK nomfich /SHOW

  Sous OS/2, UNPACK extrait les fichiers comprimes des disquettes et du
  CD-ROM d'installation. Les archives d'OS2-Zero sont les fichiers .PAK
  fabriques par TOOLS/MKPAK.PAS (par exemple UNIPASCL.PAK sur le CD-ROM) :

    'UPAK', octet de version (1), puis des entrees :
      'D' longueur nom                  un repertoire
      'F' longueur nom taille(4) donnees  un fichier
      'E'                               la fin
    noms relatifs, separes par '\', en majuscules ; entiers petit-boutistes.

  Version 2 (MKPAK /Z, par exemple CARTOGRA.PAK, les cartes de
  Cartographium du CD-ROM d'installation) : octet de version 2 et, de
  plus, des fichiers compresses :
      'Z' longueur nom taille(4) taille compressee(4) flux zlib
    (RFC 1950 : en-tete de 2 octets, deflate RFC 1951, somme Adler-32
    gros-boutiste). Le fichier est deplie en memoire par un inflate ecrit
    ici (le meme algorithme que le noyau, partie 13f de OS2KRNL.PAS :
    tables de 10 bits puis codes plus longs bit a bit) ; la somme
    Adler-32 est verifiee avant l'ecriture. /SHOW donne aussi la taille
    compressee ; /V relit le fichier ecrit et le compare au contenu
    deplie.

  Parametres :
    nomfich          l'archive (.PAK ajoute s'il n'y a pas d'extension)
    unite:chemin     ou extraire (le repertoire courant par defaut) ; les
                     repertoires de l'archive y sont recrees
    /N:nomfich       n'extraire que ce fichier (nom seul ou chemin relatif
                     de l'archive ; * et ? permis)
    /V               relire chaque fichier ecrit et le comparer
    /F               d'apres la reference des commandes d'OS/2 : ne pas
                     extraire un fichier a attributs etendus vers un
                     systeme de fichiers qui ne les garde pas ; les .PAK
                     n'en ont pas, /F est accepte sans effet
    /SHOW            montrer le contenu (repertoires, fichiers, tailles)
                     sans rien extraire

  Un fichier deja present est remplace (comme UNPACK d'OS/2). Les
  archives PACK d'IBM (disquettes d'OS/2 d'origine) ne sont pas lues. }

Program Unpack;

{$R-,S-,I-}

Uses Dos;

Type
 TZBytes=Array[0..$7FFFFFF]of Byte;
 PZBytes=^TZBytes;

Const
 ZLBase:Array[0..28]of LongInt=(3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,
  131,163,195,227,258);
 ZLExt:Array[0..28]of LongInt=(0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0);
 ZDBase:Array[0..29]of LongInt=(1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,
  1537,2049,3073,4097,6145,8193,12289,16385,24577);
 ZDExt:Array[0..29]of LongInt=(0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13);
 ZClOrd:Array[0..18]of LongInt=(16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15);

Var
 Pak:File;
 Buf,Chk:Array[0..16383]of Byte;
 { inflate des entrees 'Z' (version 2) }
 ZSrc,ZDst:PZBytes;
 ZIn,ZInEnd,ZBuf,ZCnt,ZOut,ZOutEnd:LongInt;
 ZTCnt:Array[0..31]of LongInt;
 ZTSym:Array[0..639]of LongInt;
 ZFast:Array[0..2047]of LongInt;
 ZLens,ZTmp:Array[0..319]of LongInt;
 Src,Dst,Only,A:String;
 OptV,OptF,OptShow:Boolean;
 K,NFiles,NDirs,NSkip,NErr:LongInt;
 Total:LongInt;

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do S[J]:=UpCase(S[J]);
 StrToUpper:=S;
End;

Procedure Help;Begin
 WriteLn('UNPACK : Cette commande permet d''extraire les fichiers d''une archive .PAK.');
 WriteLn;
 WriteLn('Syntaxe : UNPACK [unit'#130':[chemin]]nomfich [unit'#130':[chemin]] [/V] [/F] [/N:nomfich]');
 WriteLn('          UNPACK nomfich /SHOW');
 WriteLn;
 WriteLn('  nomfich       l''archive (fabriqu'#130'e par MKPAK, par exemple UNIPASCL.PAK)');
 WriteLn('  unit'#130':chemin  o'#151' extraire (r'#130'pertoire courant par d'#130'faut)');
 WriteLn('  /N:nomfich    n''extraire que ce fichier (* et ? permis)');
 WriteLn('  /V            v'#130'rifier chaque fichier '#130'crit');
 WriteLn('  /F            ne pas extraire les attributs '#130'tendus non accept'#130's');
 WriteLn('  /SHOW         montrer le contenu de l''archive sans l''extraire');
End;

Function Match(P,S:String):Boolean;
Var
 I:Integer;
Begin
 If(P='*.*')or(P='*')Then Begin
  Match:=True;
  Exit;
 End;
 If P=''Then Begin
  Match:=S='';
  Exit;
 End;
 If P[1]='*'Then Begin
  For I:=0 to Length(S)do
   If Match(Copy(P,2,255),Copy(S,I+1,255))Then Begin
    Match:=True;
    Exit;
   End;
  Match:=False;
  Exit;
 End;
 If S=''Then Begin
  Match:=False;
  Exit;
 End;
 If(P[1]='?')or(P[1]=S[1])Then Match:=Match(Copy(P,2,255),Copy(S,2,255))
                          Else Match:=False;
End;

Function NameOf(S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'\')do Dec(I);
 NameOf:=Copy(S,I+1,255);
End;

Function DirOf(S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'\')do Dec(I);
 If I=0Then DirOf:=''Else DirOf:=Copy(S,1,I-1);
End;

Function Exists(S:String):Boolean;
Var
 F:File;
 Attr:Word;
Begin
 Assign(F,S);
 GetFAttr(F,Attr);
 Exists:=DosError=0;
End;

Procedure MakeDirs(S:String);
Begin
 If(S='')or(Length(S)<=3)or Exists(S)Then Exit;
 MakeDirs(DirOf(S));
 MkDir(S);
 If IOResult<>0Then;
End;

{ --- inflate (RFC 1951), d'apres ZxInflate du noyau (partie 13f) --- }

{ au moins 24 bits dans le tampon (des zeros apres la fin du flux) }
Procedure ZFill;Begin
 While ZCnt<=23 do Begin
  If ZIn<ZInEnd Then Begin
   ZBuf:=ZBuf or(LongInt(ZSrc^[ZIn])Shl ZCnt);
   Inc(ZIn);
  End;
  ZCnt:=ZCnt+8;
 End;
End;

Function ZBits(N:LongInt):LongInt;Begin
 ZFill;
 ZBits:=ZBuf and((1 Shl N)-1);
 ZBuf:=ZBuf Shr N;
 ZCnt:=ZCnt-N;
End;

{ arbre T a partir des longueurs ZLens[0..N-1] ; faux si trop de codes }
Function ZBuild(T,N:LongInt):Boolean;
Var
 L,S,C,R,J,Left:LongInt;
 Offs,Next:Array[0..16]of LongInt;
Begin
 ZBuild:=False;
 For L:=0 to 15 do ZTCnt[T*16+L]:=0;
 For S:=0 to N-1 do Inc(ZTCnt[T*16+ZLens[S]]);
 ZTCnt[T*16]:=0;
 Left:=1;
 For L:=1 to 15 do Begin
  Left:=Left*2-ZTCnt[T*16+L];
  If Left<0 Then Exit;
 End;
 Offs[1]:=0;
 For L:=1 to 14 do Offs[L+1]:=Offs[L]+ZTCnt[T*16+L];
 C:=0;Next[0]:=0;
 For L:=1 to 15 do Begin
  C:=(C+ZTCnt[T*16+L-1])Shl 1;
  Next[L]:=C;
 End;
 For J:=0 to 1023 do ZFast[T*1024+J]:=0;
 For S:=0 to N-1 do Begin
  L:=ZLens[S];
  If L>0 Then Begin
   ZTSym[T*320+Offs[L]]:=S;Inc(Offs[L]);
   C:=Next[L];Inc(Next[L]);
   If L<=10 Then Begin
    R:=0;
    For J:=1 to L do Begin
     R:=(R Shl 1)or(C and 1);
     C:=C Shr 1;
    End;
    J:=R;
    While J<1024 do Begin
     ZFast[T*1024+J]:=S*16+L;
     J:=J+(1 Shl L);
    End;
   End;
  End;
 End;
 ZBuild:=True;
End;

{ symbole suivant de l'arbre T, -1 si le code n'existe pas }
Function ZDecode(T:LongInt):LongInt;
Var
 E,Code,First,Index,Count,L,B:LongInt;
Begin
 ZFill;
 E:=ZFast[T*1024+(ZBuf and 1023)];
 If E<>0Then Begin
  L:=E and 15;
  ZBuf:=ZBuf Shr L;ZCnt:=ZCnt-L;
  ZDecode:=E Shr 4;
  Exit;
 End;
 Code:=0;First:=0;Index:=0;B:=ZBuf;
 For L:=1 to 15 do Begin
  Code:=Code or(B and 1);B:=B Shr 1;
  Count:=ZTCnt[T*16+L];
  If(Code>=First)and(Code-First<Count)Then Begin
   ZBuf:=ZBuf Shr L;ZCnt:=ZCnt-L;
   ZDecode:=ZTSym[T*320+Index+Code-First];
   Exit;
  End;
  Index:=Index+Count;
  First:=(First+Count)Shl 1;
  Code:=Code Shl 1;
 End;
 ZDecode:=-1;
End;

{ flux deflate brut ZSrc^[Src..Src+SLen-1] -> ZDst^[0..DCap-1] ; rend la
  longueur produite, -1 si le flux est invalide }
Function ZInflate(Src,SLen,DCap:LongInt):LongInt;
Var
 Last,Typ,N,I,Sym,Len,Dist,HLit,HDist,HCLen,P,Rep,V:LongInt;
Begin
 ZInflate:=-1;
 ZIn:=Src;ZInEnd:=Src+SLen;ZBuf:=0;ZCnt:=0;
 ZOut:=0;ZOutEnd:=DCap;
 Repeat
  Last:=ZBits(1);
  Typ:=ZBits(2);
  If Typ=0Then Begin
   I:=ZCnt and 7;ZBuf:=ZBuf Shr I;ZCnt:=ZCnt-I;
   N:=ZBits(16);
   If(N xor ZBits(16))<>$FFFF Then Exit;
   If ZOut+N>ZOutEnd Then Exit;
   For I:=1 to N do Begin
    ZDst^[ZOut]:=ZBits(8);
    Inc(ZOut);
   End;
  End
   Else
  If Typ=1Then Begin
   For I:=0 to 143 do ZLens[I]:=8;
   For I:=144 to 255 do ZLens[I]:=9;
   For I:=256 to 279 do ZLens[I]:=7;
   For I:=280 to 287 do ZLens[I]:=8;
   If Not ZBuild(0,288)Then Exit;
   For I:=0 to 29 do ZLens[I]:=5;
   If Not ZBuild(1,30)Then Exit;
  End
   Else
  If Typ=2Then Begin
   HLit:=ZBits(5)+257;HDist:=ZBits(5)+1;HCLen:=ZBits(4)+4;
   If(HLit>286)or(HDist>30)Then Exit;
   For I:=0 to 18 do ZLens[I]:=0;
   For I:=0 to HCLen-1 do ZLens[ZClOrd[I]]:=ZBits(3);
   If Not ZBuild(0,19)Then Exit;
   P:=0;
   While P<HLit+HDist do Begin
    Sym:=ZDecode(0);
    If Sym<0Then Exit;
    If Sym<16Then Begin
     ZTmp[P]:=Sym;Inc(P);
    End
     Else
    Begin
     If Sym=16Then Begin
      If P=0Then Exit;
      V:=ZTmp[P-1];Rep:=3+ZBits(2);
     End
      Else
     If Sym=17Then Begin
      V:=0;Rep:=3+ZBits(3);
     End
      Else
     Begin
      V:=0;Rep:=11+ZBits(7);
     End;
     If P+Rep>HLit+HDist Then Exit;
     While Rep>0 do Begin
      ZTmp[P]:=V;Inc(P);Dec(Rep);
     End;
    End;
   End;
   For I:=0 to HLit-1 do ZLens[I]:=ZTmp[I];
   If Not ZBuild(0,HLit)Then Exit;
   For I:=0 to HDist-1 do ZLens[I]:=ZTmp[HLit+I];
   If Not ZBuild(1,HDist)Then Exit;
  End
   Else
  Exit;
  If Typ<>0Then
   Repeat
    Sym:=ZDecode(0);
    If Sym<256Then Begin
     If(Sym<0)or(ZOut>=ZOutEnd)Then Exit;
     ZDst^[ZOut]:=Sym;Inc(ZOut);
    End
     Else
    If Sym>256Then Begin
     Sym:=Sym-257;
     If Sym>28Then Exit;
     Len:=ZLBase[Sym]+ZBits(ZLExt[Sym]);
     Sym:=ZDecode(1);
     If(Sym<0)or(Sym>29)Then Exit;
     Dist:=ZDBase[Sym]+ZBits(ZDExt[Sym]);
     If(Dist>ZOut)or(ZOut+Len>ZOutEnd)Then Exit;
     For I:=0 to Len-1 do ZDst^[ZOut+I]:=ZDst^[ZOut+I-Dist];
     ZOut:=ZOut+Len;
    End;
   Until Sym=256;
  If ZIn>ZInEnd Then Exit;
 Until Last=1;
 ZInflate:=ZOut;
End;

{ somme Adler-32 (RFC 1950) de ZDst^[0..N-1] }
Function ZAdler(N:LongInt):LongInt;
Var
 S1,S2,K,P:LongInt;
Begin
 S1:=1;S2:=0;P:=0;
 While N>0 do Begin
  K:=N;
  If K>3800Then K:=3800;
  N:=N-K;
  While K>0 do Begin
   S1:=S1+ZDst^[P];S2:=S2+S1;
   Inc(P);Dec(K);
  End;
  S1:=S1 mod 65521;S2:=S2 mod 65521;
 End;
 ZAdler:=(S2 Shl 16)or S1;
End;

Function GetB:Integer;
Var
 B:Byte;
 N:Word;
Begin
 BlockRead(Pak,B,1,N);
 If N<>1Then GetB:=-1 Else GetB:=B;
End;

Function GetName(Var S:String):Boolean;
Var
 L:Integer;
 N:Word;
Begin
 GetName:=False;
 L:=GetB;
 If L<0Then Exit;
 S[0]:=Chr(L);
 If L>0Then Begin
  BlockRead(Pak,S[1],L,N);
  If N<>L Then Exit;
 End;
 GetName:=True;
End;

Function GetLong(Var V:LongInt):Boolean;
Var
 B:Array[0..3]of Byte;
 N:Word;
Begin
 BlockRead(Pak,B,4,N);
 GetLong:=N=4;
 V:=LongInt(B[0])or(LongInt(B[1])Shl 8)or(LongInt(B[2])Shl 16)or(LongInt(B[3])Shl 24);
End;

Function Wanted(Rel:String):Boolean;Begin
 If Only=''Then Wanted:=True
 Else If Pos('\',Only)>0Then Wanted:=Match(Only,Rel)
 Else Wanted:=Match(Only,NameOf(Rel));
End;

{ verifier le fichier ecrit (/V) : relire et comparer a l'archive }
Function Verify(Path:String;Start,Size:LongInt):Boolean;
Var
 F:File;
 Left,Chunk:LongInt;
 N1,N2:Word;
 I:LongInt;
 Save:LongInt;
Begin
 Verify:=False;
 Save:=FilePos(Pak);
 Assign(F,Path);
 Reset(F,1);
 If IOResult<>0Then Exit;
 If FileSize(F)<>Size Then Begin
  Close(F);
  Seek(Pak,Save);
  Exit;
 End;
 Seek(Pak,Start);
 Left:=Size;
 While Left>0 do Begin
  Chunk:=Left;
  If Chunk>SizeOf(Buf)Then Chunk:=SizeOf(Buf);
  BlockRead(Pak,Buf,Chunk,N1);
  BlockRead(F,Chk,Chunk,N2);
  If(N1<>Chunk)or(N2<>Chunk)Then Begin
   Close(F);Seek(Pak,Save);
   Exit;
  End;
  For I:=0 to Chunk-1 do If Buf[I]<>Chk[I]Then Begin
   Close(F);Seek(Pak,Save);
   Exit;
  End;
  Left:=Left-Chunk;
 End;
 Close(F);
 Seek(Pak,Save);
 Verify:=True;
End;

Procedure Extract(Rel:String;Size:LongInt);
Var
 F:File;
 Path:String;
 Left,Chunk,Start:LongInt;
 N:Word;
 Ok:Boolean;
Begin
 Start:=FilePos(Pak);
 If Not Wanted(Rel)Then Begin
  Seek(Pak,Start+Size);
  Inc(NSkip);
  Exit;
 End;
 If OptShow Then Begin
  WriteLn('  ',Size:10,'  ',Rel);
  Seek(Pak,Start+Size);
  Inc(NFiles);Total:=Total+Size;
  Exit;
 End;
 Path:=Dst+Rel;
 MakeDirs(DirOf(Path));
 Assign(F,Path);
 Rewrite(F,1);
 If IOResult<>0Then Begin
  WriteLn('  ',Path,' : impossible de cr'#130'er le fichier.');
  Seek(Pak,Start+Size);
  Inc(NErr);
  Exit;
 End;
 Left:=Size;
 Ok:=True;
 While Left>0 do Begin
  Chunk:=Left;
  If Chunk>SizeOf(Buf)Then Chunk:=SizeOf(Buf);
  BlockRead(Pak,Buf,Chunk,N);
  If N<>Chunk Then Begin
   Ok:=False;
   Break;
  End;
  BlockWrite(F,Buf,Chunk,N);
  If N<>Chunk Then Begin
   Ok:=False;
   Break;
  End;
  Left:=Left-Chunk;
 End;
 Close(F);
 If IOResult<>0Then Ok:=False;
 Seek(Pak,Start+Size);
 If Ok and OptV Then Ok:=Verify(Path,Start,Size);
 If Ok Then Begin
  WriteLn('  ',Path);
  Inc(NFiles);Total:=Total+Size;
 End
  Else
 Begin
  If OptV Then WriteLn('  ',Path,' : erreur d'''#130'criture ou de v'#130'rification.')
          Else WriteLn('  ',Path,' : erreur d'''#130'criture.');
  Inc(NErr);
 End;
End;

{ verifier le fichier ecrit d'une entree 'Z' (/V) : relire et comparer
  au contenu deplie ZDst^[0..Size-1] }
Function VerifyMem(Path:String;Size:LongInt):Boolean;
Var
 F:File;
 Left,Chunk,P,I:LongInt;
 N:Word;
Begin
 VerifyMem:=False;
 Assign(F,Path);
 Reset(F,1);
 If IOResult<>0Then Exit;
 If FileSize(F)<>Size Then Begin
  Close(F);
  Exit;
 End;
 Left:=Size;P:=0;
 While Left>0 do Begin
  Chunk:=Left;
  If Chunk>SizeOf(Chk)Then Chunk:=SizeOf(Chk);
  BlockRead(F,Chk,Chunk,N);
  If N<>Chunk Then Begin
   Close(F);
   Exit;
  End;
  For I:=0 to Chunk-1 do If ZDst^[P+I]<>Chk[I]Then Begin
   Close(F);
   Exit;
  End;
  P:=P+Chunk;Left:=Left-Chunk;
 End;
 Close(F);
 VerifyMem:=True;
End;

{ entree 'Z' (version 2) : flux zlib de CSize octets, fichier de Size
  octets une fois deplie }
Procedure ExtractZ(Rel:String;Size,CSize:LongInt);
Var
 F:File;
 Path:String;
 Start,Ad,N,Left,P,Chunk:LongInt;
 W:Word;
 Ok:Boolean;
Begin
 Start:=FilePos(Pak);
 If Not Wanted(Rel)Then Begin
  Seek(Pak,Start+CSize);
  Inc(NSkip);
  Exit;
 End;
 If OptShow Then Begin
  WriteLn('  ',Size:10,'  ',Rel,'  (',CSize,' compress'#130's)');
  Seek(Pak,Start+CSize);
  Inc(NFiles);Total:=Total+Size;
  Exit;
 End;
 Path:=Dst+Rel;
 GetMem(ZSrc,CSize+16);
 GetMem(ZDst,Size+16);
 Ok:=(ZSrc<>Nil)and(ZDst<>Nil);
 If Ok Then Begin
  { lire le flux par morceaux (BlockRead compte en Word) }
  Left:=CSize;P:=0;
  While(Left>0)and Ok do Begin
   Chunk:=Left;
   If Chunk>16384Then Chunk:=16384;
   BlockRead(Pak,ZSrc^[P],Chunk,W);
   If W<>Chunk Then Ok:=False;
   P:=P+Chunk;Left:=Left-Chunk;
  End;
 End;
 N:=-1;
 If Ok and(CSize>=6)Then
  If((ZSrc^[0]and 15)=8)and(((LongInt(ZSrc^[0])Shl 8)+ZSrc^[1])mod 31=0)Then
   N:=ZInflate(2,CSize-6,Size);
 If Ok and(N=Size)Then Begin
  Ad:=(LongInt(ZSrc^[CSize-4])Shl 24)or(LongInt(ZSrc^[CSize-3])Shl 16)or
      (LongInt(ZSrc^[CSize-2])Shl 8)or LongInt(ZSrc^[CSize-1]);
  Ok:=ZAdler(Size)=Ad;
 End
  Else
 Ok:=False;
 Seek(Pak,Start+CSize);
 If Not Ok Then Begin
  WriteLn('  ',Path,' : donn'#130'es compress'#130'es endommag'#130'es (deflate ou Adler-32).');
  Inc(NErr);
 End
  Else
 Begin
  MakeDirs(DirOf(Path));
  Assign(F,Path);
  Rewrite(F,1);
  If IOResult<>0Then Begin
   WriteLn('  ',Path,' : impossible de cr'#130'er le fichier.');
   Inc(NErr);
  End
   Else
  Begin
   Left:=Size;P:=0;
   While(Left>0)and Ok do Begin
    Chunk:=Left;
    If Chunk>16384Then Chunk:=16384;
    BlockWrite(F,ZDst^[P],Chunk,W);
    If W<>Chunk Then Ok:=False;
    P:=P+Chunk;Left:=Left-Chunk;
   End;
   Close(F);
   If IOResult<>0Then Ok:=False;
   If Ok and OptV Then Ok:=VerifyMem(Path,Size);
   If Ok Then Begin
    WriteLn('  ',Path);
    Inc(NFiles);Total:=Total+Size;
   End
    Else
   Begin
    If OptV Then WriteLn('  ',Path,' : erreur d'''#130'criture ou de v'#130'rification.')
            Else WriteLn('  ',Path,' : erreur d'''#130'criture.');
    Inc(NErr);
   End;
  End;
 End;
 If ZSrc<>Nil Then FreeMem(ZSrc,CSize+16);
 If ZDst<>Nil Then FreeMem(ZDst,Size+16);
 ZSrc:=Nil;ZDst:=Nil;
End;

Procedure Run;
Var
 S:String;
 C:Integer;
 Size,CSize:LongInt;
 Hd:Array[0..4]of Char;
 N:Word;
Begin
 BlockRead(Pak,Hd,5,N);
 If(N<>5)or(Hd[0]<>'U')or(Hd[1]<>'P')or(Hd[2]<>'A')or(Hd[3]<>'K')Then Begin
  WriteLn('SYS1003: ',Src,' n''est pas une archive .PAK (MKPAK).');
  NErr:=1;
  Exit;
 End;
 Repeat
  C:=GetB;
  Case C of
   Ord('D'):Begin
    If Not GetName(S)Then Break;
    Inc(NDirs);
    If OptShow Then WriteLn('  <REP>       ',S)
    Else If Only=''Then MakeDirs(Dst+S);
   End;
   Ord('F'):Begin
    If Not GetName(S)Then Break;
    If Not GetLong(Size)Then Break;
    Extract(S,Size);
   End;
   Ord('Z'):Begin
    { version 2 (MKPAK /Z) : fichier compresse }
    If Not GetName(S)Then Break;
    If Not GetLong(Size)Then Break;
    If Not GetLong(CSize)Then Break;
    If(Size<0)or(CSize<6)Then Break;
    ExtractZ(S,Size,CSize);
   End;
   Ord('E'):Exit;
   Else Break;
  End;
 Until False;
 WriteLn('SYS1003: L''archive ',Src,' est tronqu'#130'e ou endommag'#130'e.');
 Inc(NErr);
End;

BEGIN
 Src:='';Dst:='';Only:='';
 OptV:=False;OptF:=False;OptShow:=False;
 For K:=1 to ParamCount do Begin
  A:=StrToUpper(ParamStr(K));
  If(A='/?')or(A='-?')Then Begin
   Help;
   Halt(0);
  End;
  If A='/V'Then OptV:=True
  Else If A='/F'Then OptF:=True
  Else If A='/SHOW'Then OptShow:=True
  Else If Copy(A,1,3)='/N:'Then Only:=Copy(A,4,255)
  Else If(A<>'')and(A[1]='/')Then Begin
   WriteLn('SYS1003: Le param'#138'tre ',ParamStr(K),' n''est pas valable.');
   Halt(1);
  End
  Else If Src=''Then Src:=A
  Else If Dst=''Then Dst:=A
  Else Begin
   WriteLn('SYS1003: Trop de param'#138'tres.');
   Halt(1);
  End;
 End;
 If Src=''Then Begin
  WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
  WriteLn;
  Help;
  Halt(1);
 End;
 If Pos('.',NameOf(Src))=0Then Src:=Src+'.PAK';
 If Dst=''Then GetDir(0,Dst)
 Else If(Length(Dst)=2)and(Dst[2]=':')Then GetDir(Ord(Dst[1])-64,Dst)
 Else Dst:=FExpand(Dst);
 Dst:=StrToUpper(Dst);
 If Dst[Length(Dst)]<>'\'Then Dst:=Dst+'\';
 Assign(Pak,Src);
 Reset(Pak,1);
 If IOResult<>0Then Begin
  WriteLn('SYS0002: Le fichier ',Src,' est introuvable.');
  Halt(2);
 End;
 NFiles:=0;NDirs:=0;NSkip:=0;NErr:=0;Total:=0;
 If OptShow Then WriteLn('Contenu de ',Src,' :')
 Else Begin
  If Not Exists(Copy(Dst,1,Length(Dst)-1))and(Length(Dst)>3)Then MakeDirs(Copy(Dst,1,Length(Dst)-1));
  WriteLn('Extraction de ',Src,' vers ',Dst);
 End;
 Run;
 Close(Pak);
 WriteLn;
 If OptShow Then WriteLn(NDirs,' r'#130'pertoire(s), ',NFiles,' fichier(s), ',Total,' octets.')
 Else WriteLn(NFiles,' fichier(s) extrait(s), ',Total,' octets.');
 If(Only<>'')and(NFiles=0)Then WriteLn('Aucun fichier ne correspond '#133' ',Only,'.');
 If NErr>0Then Halt(1);
END.

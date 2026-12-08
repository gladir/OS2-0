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

Var
 Pak:File;
 Buf,Chk:Array[0..16383]of Byte;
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

Procedure Run;
Var
 S:String;
 C:Integer;
 Size:LongInt;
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

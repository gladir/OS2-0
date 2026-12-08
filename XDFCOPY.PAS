{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: XDFCOPY - copier une disquette (sur une autre disquette,
  depuis ou vers un fichier image).
}

{ XDFCOPY unite_source fichier_image unite_cible
                                          disquette -> image -> disquette
  XDFCOPY unite_source unite_cible        disquette -> disquette
  XDFCOPY fichier_image unite_cible       image -> disquette
  XDFCOPY unite_source fichier_image      disquette -> image

  Sous OS/2, XDFCOPY copie les disquettes au format XDF (eXtended
  Density Format, 1,8 Mo sur une disquette de 1,44 Mo) avec lesquelles
  OS/2 Warp etait livre, ainsi que les disquettes ordinaires, avec un
  seul lecteur.

  OS2-Zero passe par l'acces direct au lecteur (KrnDiskCtl 20 : lecture,
  ecriture, formatage d'une piste) comme la Copie de disque :
  - disquette -> disquette avec le seul lecteur A: : la disquette source
    est lue en memoire, XDFCOPY demande la disquette cible, puis l'ecrit ;
    une piste qui refuse l'ecriture (disquette neuve) est formatee puis
    ecrite ; chaque piste ecrite est relue et comparee ;
  - fichier image -> disquette : le format vient de la taille du fichier ;
  - disquette -> fichier image : image brute, comme VMDISK ;
  - avec trois parametres (la syntaxe d'OS/2 : unite source, fichier image,
    unite cible), la disquette source est copiee dans le fichier image,
    qui est garde, puis l'image est ecrite sur la disquette cible.
  Formats : 360 Ko, 720 Ko, 1,2 Mo, 1,44 Mo, 2,88 Mo (selon le lecteur).

  Limite : une vraie disquette XDF a, sur chaque piste, des secteurs de
  8 Ko, 2 Ko, 1 Ko et 512 octets ; le pilote de disquette d'OS2-Zero ne
  lit et n'ecrit que des secteurs de 512 octets. Une disquette XDF est
  donc vue comme illisible (au-dela du cylindre 0), et une image XDF de
  1 840 Ko (3 680 secteurs) est reconnue mais refusee avec un message. }

Program XdfCopy;

{$R-,S-,I-}

Uses Dos;

Type
 TBytes=Array[0..$3FFFFFFF]of Byte;
 PBytes=^TBytes;

Const
 FlSpt :Array[0..4]of LongInt=(9,9,15,18,36);
 FlRate:Array[0..4]of LongInt=(2,2,0,0,3);
 FlKb  :Array[0..4]of LongInt=(360,720,1200,1440,2880);
 XdfSecs=3680;   { XDF 3,5 pouces : 1 840 Ko }
 Xdf5Secs=3040;  { XDF 5,25 pouces : 1 520 Ko }

Var
 FPar:Array[0..5]of LongInt;
 Trk,Chk:Array[0..36*512-1]of Byte;
 SecB:Array[0..511]of Byte;
 CmosT,Kind,Spt,Rate,Tot,Sec,K,N,R,T,Bad,I,Buf:LongInt;
 Src,Dst,A,Tgt3:String;
 SrcFlp,DstFlp:Boolean;
 F:File;
 W:Word;
 Sz:LongInt;

{$IFDEF OS2PC}
Function KDisk(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function DosAllocMem(PPb,Cb,Flag:LongInt):LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb:LongInt):LongInt; External 'DOSCALLS';
{$ELSE}
Function KDisk(Op,P1,P2:LongInt):LongInt;Begin KDisk:=15;End;
Function DosAllocMem(PPb,Cb,Flag:LongInt):LongInt;Begin DosAllocMem:=8;End;
Function DosFreeMem(Pb:LongInt):LongInt;Begin DosFreeMem:=0;End;
{$ENDIF}

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do S[J]:=UpCase(S[J]);
 StrToUpper:=S;
End;

Procedure Help;Begin
 WriteLn('XDFCOPY : Cette commande permet de copier une disquette (XDF ou ordinaire).');
 WriteLn;
 WriteLn('Syntaxe : XDFCOPY unit'#130'_source fichier_image unit'#130'_cible');
 WriteLn('          XDFCOPY unit'#130'_source unit'#130'_cible');
 WriteLn('          XDFCOPY fichier_image unit'#130'_cible');
 WriteLn('          XDFCOPY unit'#130'_source fichier_image');
 WriteLn;
 WriteLn('  Avec trois param'#138'tres, la source est copi'#130'e dans le fichier image, puis');
 WriteLn('  l''image sur la disquette cible. Avec le seul lecteur A:, la source est lue');
 WriteLn('  en m'#130'moire (ou dans l''image), puis');
 WriteLn('  XDFCOPY demande la disquette cible. Formats : 360 Ko '#133' 2,88 Mo.');
 WriteLn('  Les pistes XDF (secteurs de 8, 2 et 1 Ko) ne sont pas lues par le pilote');
 WriteLn('  de disquette d''OS2-Zero (secteurs de 512 octets).');
End;

Function IsDrive(S:String):Boolean;Begin
 IsDrive:=(Length(S)=2)and(S[2]=':');
End;

Function Allowed(CT,Kd:LongInt):Boolean;Begin
 Case CT of
  1:Allowed:=Kd=0;
  2:Allowed:=(Kd=0)or(Kd=2);
  3:Allowed:=Kd=1;
  4:Allowed:=(Kd=1)or(Kd=3);
  5,6:Allowed:=(Kd=1)or(Kd=3)or(Kd=4);
  Else Allowed:=False;
 End;
End;

Procedure SetPar(Lba,Cnt,Adr:LongInt);Begin
 FPar[0]:=Lba;FPar[1]:=Cnt;FPar[2]:=Adr;
 FPar[3]:=Spt;FPar[4]:=2;FPar[5]:=Rate;
End;

Function RdIo(Lba,Cnt,Adr:LongInt):LongInt;Begin
 SetPar(Lba,Cnt,Adr);
 RdIo:=KDisk(20,1,LongInt(@FPar));
End;

Function WrIo(Lba,Cnt,Adr:LongInt):LongInt;Begin
 SetPar(Lba,Cnt,Adr);
 WrIo:=KDisk(20,2,LongInt(@FPar));
End;

Procedure XdfRefuse;Begin
 WriteLn('SYS1003: Format XDF (pistes de secteurs de 8, 2, 1 Ko et 512 octets) :');
 WriteLn('le pilote de disquette d''OS2-Zero ne lit et n'''#130'crit que des secteurs de');
 WriteLn('512 octets ; cette copie n''est pas possible.');
 KDisk(20,4,0);
 Halt(1);
End;

Function Detect:LongInt;
Var
 J,Kd,Ts:LongInt;
Begin
 Detect:=-1;
 For J:=4 downto 0 do If Allowed(CmosT,J)Then Begin
  Spt:=FlSpt[J];Rate:=FlRate[J];
  If(RdIo(Spt-1,1,LongInt(@SecB))=0)or(RdIo(Spt-1,1,LongInt(@SecB))=0)Then Begin
   Kd:=J;
   If RdIo(0,1,LongInt(@SecB))=0Then Begin
    Ts:=SecB[19]+SecB[20]*256;
    If(Ts=XdfSecs)or(Ts=Xdf5Secs)Then XdfRefuse;
    For I:=0 to 4 do
     If(FlKb[I]*2=Ts)and Allowed(CmosT,I)and(FlSpt[I]=SecB[24])Then Kd:=I;
   End;
   Spt:=FlSpt[Kd];Rate:=FlRate[Kd];
   Detect:=Kd;
   Exit;
  End;
 End;
End;

{ creer les repertoires du chemin de l'image (comme VMDISK) }
Procedure MakeDirs(S:String);
Var
 J:Integer;
 Attr:Word;
 G:File;
Begin
 For J:=4 to Length(S)do If S[J]='\'Then Begin
  Assign(G,Copy(S,1,J-1));
  GetFAttr(G,Attr);
  If DosError<>0Then Begin
   MkDir(Copy(S,1,J-1));
   If IOResult<>0Then;
  End;
 End;
End;

Procedure Wait(S:String);Begin
 WriteLn(S);
 Write('Appuyer sur Entr'#130'e pour continuer...');
 ReadLn;
End;

{ lire la piste [Sec, Sec+N[ (3 essais, puis secteur par secteur) }
Procedure ReadTrk(Sec,N,Adr:LongInt);Begin
 T:=0;
 Repeat
  R:=RdIo(Sec,N,Adr);
  Inc(T);
 Until(R=0)or(T>=3);
 If R<>0Then
  For I:=0 to N-1 do If RdIo(Sec+I,1,Adr+I*512)<>0Then Begin
   FillChar(Pointer(Adr+I*512)^,512,0);
   Inc(Bad);
  End;
End;

{ ecrire une piste (formatee si elle refuse), relire et comparer }
Function WriteTrk(Sec,N,Adr:LongInt):Boolean;
Var
 J:LongInt;
 P:PBytes;
Begin
 WriteTrk:=False;
 R:=WrIo(Sec,N,Adr);
 If(R<>0)and(R<>19)Then Begin
  FPar[0]:=Sec Div(Spt*2);FPar[1]:=(Sec Div Spt)Mod 2;FPar[2]:=$F6;
  FPar[3]:=Spt;FPar[4]:=2;FPar[5]:=Rate;
  If KDisk(20,3,LongInt(@FPar))=0Then R:=WrIo(Sec,N,Adr);
 End;
 If R=19Then Begin
  WriteLn;
  WriteLn('SYS0019: La disquette cible est prot'#130'g'#130'e en '#130'criture.');
  Exit;
 End;
 If R<>0Then Begin
  WriteLn;
  WriteLn('SYS0029: Erreur d'''#130'criture au secteur ',Sec,'.');
  Exit;
 End;
 If RdIo(Sec,N,LongInt(@Chk))<>0Then Begin
  WriteLn;
  WriteLn('SYS0030: La v'#130'rification a '#130'chou'#130' au secteur ',Sec,'.');
  Exit;
 End;
 P:=Pointer(Adr);
 For J:=0 to N*512-1 do If Chk[J]<>P^[J]Then Begin
  WriteLn;
  WriteLn('SYS0030: La copie diff'#138're de la source au secteur ',Sec+J Div 512,'.');
  Exit;
 End;
 WriteTrk:=True;
End;

Function Chunk(S:LongInt):LongInt;
Var
 M:LongInt;
Begin
 M:=Spt-S Mod Spt;
 If S+M>Tot Then M:=Tot-S;
 Chunk:=M;
End;

Procedure Progress(S:LongInt;What:String);Begin
 If S Mod(Spt*2)=0Then Write(#13,What,' : cylindre ',S Div(Spt*2),' de ',Tot Div(Spt*2),'   ');
End;

{ image -> disquette (Src : le fichier image) }
Procedure ImgToDisk;Begin
 Src:=FExpand(Src);
 Assign(F,Src);
 Reset(F,1);
 If IOResult<>0Then Begin
  WriteLn('SYS0002: Le fichier ',Src,' est introuvable.');
  Halt(2);
 End;
 Sz:=FileSize(F);
 If(Sz=XdfSecs*512)or(Sz=Xdf5Secs*512)Then Begin
  Close(F);
  XdfRefuse;
 End;
 Kind:=-1;
 For I:=0 to 4 do If(FlKb[I]*1024=Sz)and Allowed(CmosT,I)Then Kind:=I;
 If Kind<0Then Begin
  WriteLn('SYS1003: ',Src,' (',Sz,' octets) n''a pas la taille d''une disquette du lecteur A:.');
  Close(F);
  Halt(1);
 End;
 Spt:=FlSpt[Kind];Rate:=FlRate[Kind];Tot:=FlKb[Kind]*2;
 WriteLn('Image de ',FlKb[Kind],' Ko.');
 Wait('Ins'#130'rer la disquette CIBLE dans A: ; son contenu sera remplac'#130'.');
 Sec:=0;
 While Sec<Tot do Begin
  N:=Chunk(Sec);
  BlockRead(F,Trk,N*512,W);
  If W<>N*512Then FillChar(Trk[W],N*512-W,0);
  If Not WriteTrk(Sec,N,LongInt(@Trk))Then Begin
   Close(F);KDisk(20,4,0);
   Halt(29);
  End;
  Sec:=Sec+N;
  Progress(Sec,'Ecriture');
 End;
 Close(F);
 KDisk(20,4,0);
 WriteLn;
 WriteLn('Copie termin'#130'e : ',FlKb[Kind],' Ko '#130'crits et v'#130'rifi'#130's sur A:.');
End;

BEGIN
 Tgt3:='';
 { XDFCOPY unite_source fichier_image unite_cible : la disquette source
   est copiee dans le fichier image, puis l'image sur la disquette cible }
 If(ParamCount=3)and IsDrive(StrToUpper(ParamStr(1)))and IsDrive(StrToUpper(ParamStr(3)))
   and Not IsDrive(StrToUpper(ParamStr(2)))Then Begin
  Src:=StrToUpper(ParamStr(1));Dst:=StrToUpper(ParamStr(2));Tgt3:=StrToUpper(ParamStr(3));
 End
 Else If ParamCount<>2Then Begin
  A:=StrToUpper(ParamStr(1));
  Help;
  If(A='/?')or(A='-?')Then Halt(0);
  Halt(1);
 End;
 If Tgt3=''Then Begin
  Src:=StrToUpper(ParamStr(1));
  Dst:=StrToUpper(ParamStr(2));
 End;
 SrcFlp:=IsDrive(Src);DstFlp:=IsDrive(Dst);
 If(SrcFlp and(Src<>'A:'))or(DstFlp and(Dst<>'A:'))or((Tgt3<>'')and(Tgt3<>'A:'))Then Begin
  WriteLn('SYS0015: Seul le lecteur de disquettes A: peut '#136'tre copi'#130'.');
  Halt(15);
 End;
 If Not SrcFlp and Not DstFlp Then Begin
  WriteLn('SYS1003: Une image vers une image : utiliser COPY.');
  Halt(1);
 End;
 CmosT:=KDisk(20,0,0);
 If CmosT<=0Then Begin
  WriteLn('SYS0015: Aucun lecteur de disquettes.');
  Halt(15);
 End;
 Bad:=0;
 If Not SrcFlp Then Begin
  ImgToDisk;
  Halt(0);
 End;
 { la source est la disquette }
 Wait('Ins'#130'rer la disquette SOURCE dans A:.');
 Kind:=Detect;
 If Kind<0Then Begin
  WriteLn('SYS0021: La disquette de A: est illisible (absente, non format'#130'e ou XDF).');
  KDisk(20,4,0);
  Halt(21);
 End;
 Tot:=FlKb[Kind]*2;
 WriteLn('Disquette de ',FlKb[Kind],' Ko.');
 If Not DstFlp Then Begin
  { disquette -> image }
  Dst:=FExpand(Dst);
  MakeDirs(Dst);
  Assign(F,Dst);
  Rewrite(F,1);
  If IOResult<>0Then Begin
   WriteLn('SYS0005: Impossible de cr'#130'er ',Dst,'.');
   KDisk(20,4,0);
   Halt(5);
  End;
  Sec:=0;
  While Sec<Tot do Begin
   N:=Chunk(Sec);
   ReadTrk(Sec,N,LongInt(@Trk));
   BlockWrite(F,Trk,N*512,W);
   If W<>N*512Then Begin
    WriteLn;
    WriteLn('SYS0112: Le disque cible est plein.');
    Close(F);KDisk(20,4,0);
    Halt(112);
   End;
   Sec:=Sec+N;
   Progress(Sec,'Lecture');
  End;
  Close(F);
  KDisk(20,4,0);
  WriteLn;
  WriteLn(Tot*512,' octets '#130'crits dans ',Dst,'.');
  If Bad>0Then WriteLn(Bad,' secteur(s) illisible(s) remplac'#130'(s) par des z'#130'ros.');
  If Tgt3<>''Then Begin
   { seconde moitie : l'image sur la disquette cible }
   Src:=Dst;Bad:=0;
   ImgToDisk;
  End;
  Halt(0);
 End;
 { disquette -> disquette : un seul lecteur, la source en memoire }
 Buf:=0;
 If(DosAllocMem(LongInt(@Buf),Tot*512,$13)<>0)or(Buf=0)Then Begin
  WriteLn('SYS0008: M'#130'moire insuffisante.');
  KDisk(20,4,0);
  Halt(8);
 End;
 Sec:=0;
 While Sec<Tot do Begin
  N:=Chunk(Sec);
  ReadTrk(Sec,N,Buf+Sec*512);
  Sec:=Sec+N;
  Progress(Sec,'Lecture');
 End;
 WriteLn;
 If Bad>0Then WriteLn(Bad,' secteur(s) illisible(s) de la source remplac'#130'(s) par des z'#130'ros.');
 KDisk(20,4,0);
 Wait('Ins'#130'rer la disquette CIBLE dans A: ; son contenu sera remplac'#130'.');
 Sec:=0;
 While Sec<Tot do Begin
  N:=Chunk(Sec);
  If Not WriteTrk(Sec,N,Buf+Sec*512)Then Begin
   DosFreeMem(Buf);KDisk(20,4,0);
   Halt(29);
  End;
  Sec:=Sec+N;
  Progress(Sec,'Ecriture');
 End;
 DosFreeMem(Buf);
 KDisk(20,4,0);
 WriteLn;
 WriteLn('Copie termin'#130'e : ',FlKb[Kind],' Ko '#130'crits et v'#130'rifi'#130's.');
END.

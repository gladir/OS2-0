{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LABEL - afficher, changer ou supprimer le nom de volume
  d'une unite de disque.
}

{ LABEL [lecteur:][nom]

  Version pour OS/2 (la precedente appelait GetVolumeInformationA et
  SetVolumeLabelA de KERNEL32 de Windows) :

    - le nom de volume et le numero de serie sont lus par DosQueryFSInfo
      niveau 2 (FSINFO : date et heure de creation qui forment le numero
      de serie XXXX-XXXX, puis VOLUMELABEL : longueur et nom) ;
    - le nouveau nom est ecrit par DosSetFSInfo niveau 2 (VOLUMELABEL :
      un octet de longueur puis le nom, 11 caracteres au plus, termine
      par un zero) ; DOSCALLS le passe a FS_FSINFO du systeme de
      fichiers de l'unite (HPFS.IFS, FAT32.IFS, NTFS.IFS...).

  Comme LABEL d'OS/2 :

    LABEL                le nom de l'unite courante est affiche, puis
                         demande ; Entree sans nom propose de supprimer
                         le nom actuel (O/N)
    LABEL C:             la meme chose pour l'unite C:
    LABEL C:SYSTEME      nom donne directement (LABEL SYSTEME : unite
                         courante) ; le nom est mis en majuscules

  Un nom de volume a 11 caracteres au plus et ne peut contenir aucun de
  ces caracteres : * ? / \ | . , ; : + = < > [ ] " (SYS0123 sinon).
  Erreurs : SYS0015 unite non valide, SYS0019 disque protege en ecriture
  (CD-ROM), SYS0050 systeme de fichiers qui ne permet pas de changer le
  nom (disquette A:, que le noyau lit sans ecrire).

  Le programme se compile aussi avec Free Pascal (essais) : les appels
  aux DLL d'OS/2 rendent alors une erreur. }

Program _Label;

{$R-,S-,I-}

Const
 NO_ERROR=0;
 ERROR_INVALID_DRIVE=15;
 ERROR_WRITE_PROTECT=19;
 ERROR_NOT_SUPPORTED=50;
 ERROR_INVALID_NAME=123;
 ERROR_NOT_READY=21;  { unite presente mais pas prete (A: sans disquette) }

Var
 Drive:Integer;          { 1 = A: }
 NewName,Arg,Cur:String;
 Serial:String;
 I,R:LongInt;
 Ok:Boolean;
 Buf:Array[0..63]of Byte;

{$IFDEF OS2PC}
Function DosQueryFSInfo(Disk,Level,PBuf,Cb:LongInt):LongInt; External 'DOSCALLS';
Function DosSetFSInfo(Disk,Level,PBuf,Cb:LongInt):LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk,PMap:LongInt):LongInt; External 'DOSCALLS';
{$ELSE}
Function DosQueryFSInfo(Disk,Level,PBuf,Cb:LongInt):LongInt;Begin DosQueryFSInfo:=ERROR_INVALID_DRIVE;End;
Function DosSetFSInfo(Disk,Level,PBuf,Cb:LongInt):LongInt;Begin DosSetFSInfo:=ERROR_NOT_SUPPORTED;End;
Function DosQueryCurrentDisk(PDisk,PMap:LongInt):LongInt;Begin DosQueryCurrentDisk:=1;End;
{$ENDIF}

Function StrToUpper(S:String):String;
Var
 K:Integer;
Begin
 For K:=1 to Length(S)do S[K]:=UpCase(S[K]);
 StrToUpper:=S;
End;

Function Trim(S:String):String;
Begin
 While(S<>'')and(S[1]in[' ',#9])do Delete(S,1,1);
 While(S<>'')and(S[Length(S)]in[' ',#9])do Delete(S,Length(S),1);
 Trim:=S;
End;

Function Hex4(V:LongInt):String;
Const
 HexDigit:String[16]='0123456789ABCDEF';
Var
 S:String;
 K:Integer;
Begin
 S:='';
 For K:=3 downto 0 do S:=S+HexDigit[((V shr(K*4))and 15)+1];
 Hex4:=S;
End;

Procedure ShowError(Code:LongInt);
Begin
 Case Code of
  ERROR_INVALID_DRIVE:WriteLn('SYS0015: L''unit'#130' indiqu'#130'e n''est pas valide.');
  ERROR_WRITE_PROTECT:WriteLn('SYS0019: Le disque est prot'#130'g'#130' en '#130'criture.');
  ERROR_NOT_SUPPORTED:WriteLn('SYS0050: Le syst'#138'me de fichiers de cette unit'#130' ne permet pas de ',
                              'changer le nom de volume.');
  ERROR_INVALID_NAME:WriteLn('SYS0123: Le nom de volume n''est pas valide.');
  ERROR_NOT_READY:WriteLn('SYS0021: L''unit'#130' n''est pas pr'#136'te (lecteur sans disque ?).');
  Else WriteLn('SYS',Code,': Impossible de changer le nom de volume.');
 End;
End;

{ nom de volume valide : 11 caracteres au plus, sans caractere interdit }
Function ValidLabel(S:String):Boolean;
Var
 K:Integer;
Begin
 ValidLabel:=False;
 If Length(S)>11Then Exit;
 For K:=1 to Length(S)do
  If(S[K]<' ')or(S[K]in['*','?','/','\','|','.',',',';',':','+','=','<','>','[',']','"'])Then Exit;
 ValidLabel:=True;
End;

{ ecrire le nom (vide : supprimer) ; True si reussi }
Function SetLabel(S:String):Boolean;
Var
 K:Integer;
 Rc:LongInt;
Begin
 For K:=0 to 63 do Buf[K]:=0;
 Buf[0]:=Length(S);
 For K:=1 to Length(S)do Buf[K]:=Ord(S[K]);
 Rc:=DosSetFSInfo(Drive,2,LongInt(@Buf),13);
 If Rc<>NO_ERROR Then ShowError(Rc);
 SetLabel:=Rc=NO_ERROR;
End;

BEGIN
 Arg:='';
 For I:=1 to ParamCount do Begin
  If Arg<>''Then Arg:=Arg+' ';
  Arg:=Arg+ParamStr(I);
 End;
 Arg:=Trim(Arg);
 If(Arg='/?')or(Arg='-?')or(StrToUpper(Arg)='--HELP')Then Begin
  WriteLn('LABEL : Cette commande permet d''afficher, de cr'#130'er, de changer ou de');
  WriteLn('        supprimer le nom de volume d''un disque.');
  WriteLn;
  WriteLn('Syntaxe : LABEL [lecteur:][nom]');
  WriteLn;
  WriteLn('  lecteur:  l''unit'#130' (par d'#130'faut : l''unit'#130' courante)');
  WriteLn('  nom       le nouveau nom de volume (11 caract'#138'res au plus) ; sans nom,');
  WriteLn('            le nom actuel est affich'#130' et le nouveau est demand'#130'.');
  Halt(0);
 End;
 { unite }
 Drive:=0;
 If(Length(Arg)>=2)and(Arg[2]=':')and(UpCase(Arg[1])in['A'..'Z'])Then Begin
  Drive:=Ord(UpCase(Arg[1]))-64;
  Arg:=Trim(Copy(Arg,3,255));
 End;
 If Drive=0Then Begin
  R:=0;I:=0;
  If DosQueryCurrentDisk(LongInt(@R),LongInt(@I))=NO_ERROR Then Drive:=R
                                                            Else Drive:=3;
 End;
 NewName:=StrToUpper(Arg);
 { nom actuel et numero de serie }
 For I:=0 to 63 do Buf[I]:=0;
 R:=DosQueryFSInfo(Drive,2,LongInt(@Buf),64);
 If R<>NO_ERROR Then Begin
  ShowError(R);
  Halt(R);
 End;
 Cur:='';
 For I:=1 to Buf[4]do If(I<=11)and(Buf[4+I]<>0)Then Cur:=Cur+Chr(Buf[4+I]);
 Serial:=Hex4(Buf[2]+Buf[3]*256)+'-'+Hex4(Buf[0]+Buf[1]*256);
 If NewName<>''Then Begin
  { LABEL [lecteur:]nom : sans question }
  If Not ValidLabel(NewName)Then Begin
   ShowError(ERROR_INVALID_NAME);
   Halt(ERROR_INVALID_NAME);
  End;
  If Not SetLabel(NewName)Then Halt(1);
  Halt(0);
 End;
 If Cur<>''Then WriteLn('Le nom de volume de l''unit'#130' ',Chr(64+Drive),': est ',Cur)
           Else WriteLn('L''unit'#130' ',Chr(64+Drive),': n''a pas de nom de volume.');
 WriteLn('Le num'#130'ro de s'#130'rie du volume est ',Serial);
 WriteLn;
 Repeat
  Write('Nom du volume (11 caract'#138'res, Entr'#130'e pour aucun) ? ');
  ReadLn(NewName);
  NewName:=StrToUpper(Trim(NewName));
  Ok:=ValidLabel(NewName);
  If Not Ok Then ShowError(ERROR_INVALID_NAME);
 Until Ok;
 If NewName=''Then Begin
  If Cur=''Then Halt(0);
  WriteLn;
  Write('Voulez-vous supprimer le nom de volume actuel (O/N) ? ');
  ReadLn(Arg);
  Arg:=StrToUpper(Trim(Arg));
  If(Arg='O')or(Arg='OUI')or(Arg='Y')Then Begin
   If Not SetLabel('')Then Halt(1);
  End;
  Halt(0);
 End;
 If Not SetLabel(NewName)Then Halt(1);
END.

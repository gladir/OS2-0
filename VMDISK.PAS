{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: VMDISK - copier une disquette dans un fichier image.
}

{ VMDISK unite_source [unite_cible][chemin]nomfich
  (ou VMDISK unite_source unite_cible chemin nomfich)

  Sous OS/2, VMDISK copie une disquette d'amorcage DOS dans un fichier
  image, que FSFILTER.SYS utilise pour demarrer une session DOS
  "specifique" (VMB) a partir de ce fichier au lieu de la disquette.

  OS2-Zero lit la disquette secteur par secteur par l'acces direct au
  lecteur (KrnDiskCtl 20, comme la Copie de disque) et ecrit un fichier
  image brut (.IMG) : 360 Ko, 720 Ko, 1,2 Mo, 1,44 Mo ou 2,88 Mo, format
  reconnu tout seul (dernier secteur de la premiere piste, puis BPB du
  secteur d'amorce). Le fichier sert de disquette a l'application
  Virtualisation (VIRTUAL.EXE), a la Copie de disque (image -> disquette)
  et a XDFCOPY ; il s'ouvre aussi dans QEMU (-fda) ou VirtualBox.

    VMDISK A: C:\VMB\DOS622.IMG
    VMDISK A: C: \VMB DOS622.IMG     la meme chose en quatre parties

  Les repertoires du chemin sont crees au besoin ; un secteur illisible
  (trois essais) devient des zeros et il est compte. Seule l'unite A:
  existe (un lecteur de disquettes). }

Program VmDisk;

{$R-,S-,I-}

Uses Dos;

Const
 FlSpt :Array[0..4]of LongInt=(9,9,15,18,36);
 FlRate:Array[0..4]of LongInt=(2,2,0,0,3);
 FlKb  :Array[0..4]of LongInt=(360,720,1200,1440,2880);

Var
 FPar:Array[0..5]of LongInt;
 Trk:Array[0..36*512-1]of Byte;
 SecB:Array[0..511]of Byte;
 CmosT,Kind,Spt,Rate,Tot,Sec,K,N,R,T,Bad,I:LongInt;
 Src,Dst,A:String;
 F:File;
 W:Word;

{$IFDEF OS2PC}
Function KDisk(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
{$ELSE}
Function KDisk(Op,P1,P2:LongInt):LongInt;Begin KDisk:=15;End;
{$ENDIF}

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do S[J]:=UpCase(S[J]);
 StrToUpper:=S;
End;

Procedure Help;Begin
 WriteLn('VMDISK : Cette commande permet de copier une disquette dans un fichier image.');
 WriteLn;
 WriteLn('Syntaxe : VMDISK unit'#130'_source [unit'#130'_cible][chemin]nomfich');
 WriteLn('          VMDISK unit'#130'_source unit'#130'_cible chemin nomfich');
 WriteLn;
 WriteLn('  unit'#130'_source  le lecteur de disquettes (A:)');
 WriteLn('  nomfich        le fichier image '#133' cr'#130'er (image brute, secteur par secteur)');
 WriteLn;
 WriteLn('Exemple : VMDISK A: C:\VMB\DOS622.IMG');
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

Function Io(Lba,Cnt,Adr:LongInt):LongInt;Begin
 FPar[0]:=Lba;FPar[1]:=Cnt;FPar[2]:=Adr;
 FPar[3]:=Spt;FPar[4]:=2;FPar[5]:=Rate;
 Io:=KDisk(20,1,LongInt(@FPar));
End;

{ format de la disquette : -1 si illisible }
Function Detect:LongInt;
Var
 J,Kd,Ts:LongInt;
Begin
 Detect:=-1;
 For J:=4 downto 0 do If Allowed(CmosT,J)Then Begin
  Spt:=FlSpt[J];Rate:=FlRate[J];
  If(Io(Spt-1,1,LongInt(@SecB))=0)or(Io(Spt-1,1,LongInt(@SecB))=0)Then Begin
   Kd:=J;
   If Io(0,1,LongInt(@SecB))=0Then Begin
    Ts:=SecB[19]+SecB[20]*256;
    For I:=0 to 4 do
     If(FlKb[I]*2=Ts)and Allowed(CmosT,I)and(FlSpt[I]=SecB[24])Then Kd:=I;
   End;
   Spt:=FlSpt[Kd];Rate:=FlRate[Kd];
   Detect:=Kd;
   Exit;
  End;
 End;
End;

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

BEGIN
 If ParamCount=0Then Begin
  Help;
  Halt(1);
 End;
 A:=StrToUpper(ParamStr(1));
 If(A='/?')or(A='-?')Then Begin
  Help;
  Halt(0);
 End;
 Src:=A;
 { cible : les parametres suivants mis bout a bout }
 Dst:='';
 For K:=2 to ParamCount do Begin
  A:=StrToUpper(ParamStr(K));
  If Dst=''Then Dst:=A
  Else If(Dst[Length(Dst)]in[':','\'])or(A[1]='\')Then Dst:=Dst+A
  Else Dst:=Dst+'\'+A;
 End;
 If(Src<>'A:')and(Src<>'A')Then Begin
  WriteLn('SYS0015: L''unit'#130' source doit '#136'tre le lecteur de disquettes A:.');
  Halt(15);
 End;
 If Dst=''Then Begin
  WriteLn('SYS1003: Indiquer le fichier image '#133' cr'#130'er.');
  WriteLn;
  Help;
  Halt(1);
 End;
 Dst:=FExpand(Dst);
 CmosT:=KDisk(20,0,0);
 If CmosT<=0Then Begin
  WriteLn('SYS0015: Aucun lecteur de disquettes.');
  Halt(15);
 End;
 WriteLn('Ins'#130'rer la disquette '#133' copier dans le lecteur A:, puis appuyer sur Entr'#130'e...');
 ReadLn;
 Kind:=Detect;
 If Kind<0Then Begin
  WriteLn('SYS0021: La disquette de A: est illisible (absente ou non format'#130'e).');
  KDisk(20,4,0);
  Halt(21);
 End;
 Tot:=FlKb[Kind]*2;
 WriteLn('Disquette de ',FlKb[Kind],' Ko (',Spt,' secteurs par piste) -> ',Dst);
 MakeDirs(Dst);
 Assign(F,Dst);
 Rewrite(F,1);
 If IOResult<>0Then Begin
  WriteLn('SYS0005: Impossible de cr'#130'er ',Dst,'.');
  KDisk(20,4,0);
  Halt(5);
 End;
 Bad:=0;Sec:=0;
 While Sec<Tot do Begin
  N:=Spt-Sec Mod Spt;
  If Sec+N>Tot Then N:=Tot-Sec;
  T:=0;
  Repeat
   R:=Io(Sec,N,LongInt(@Trk));
   Inc(T);
  Until(R=0)or(T>=3);
  If R<>0Then
   For I:=0 to N-1 do If Io(Sec+I,1,LongInt(@Trk)+I*512)<>0Then Begin
    FillChar(Trk[I*512],512,0);
    Inc(Bad);
   End;
  BlockWrite(F,Trk,N*512,W);
  If(IOResult<>0)or(W<>N*512)Then Begin
   WriteLn;
   WriteLn('SYS0112: Le disque cible est plein.');
   Close(F);
   KDisk(20,4,0);
   Halt(112);
  End;
  Sec:=Sec+N;
  If Sec Mod(Spt*2)=0Then Write(#13,'Cylindre ',Sec Div(Spt*2),' de ',Tot Div(Spt*2),'   ');
 End;
 Close(F);
 KDisk(20,4,0);
 WriteLn;
 WriteLn(Tot*512,' octets '#130'crits dans ',Dst,'.');
 If Bad>0Then WriteLn(Bad,' secteur(s) illisible(s) remplac'#130'(s) par des z'#130'ros.');
END.

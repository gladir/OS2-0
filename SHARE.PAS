{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SHARE - partage des fichiers et verrouillage de regions.
}

{ SHARE [/F:espace] [/L:verrous]

  D'apres SHARE.PAS de MSDOS-0. SHARE active le controle du partage des
  fichiers dans le noyau (OS2KRNL, KrnTaskCtl 116) :

  - a l'ouverture (CreateFileA, donc DosOpen et INT 21h AH=3Dh des
    sessions DOS), un fichier deja ouvert n'est ouvert de nouveau que si
    chacun permet l'acces de l'autre : les modes de partage d'OS/2
    (OPEN_SHARE_DENYREADWRITE, DENYWRITE, DENYREAD, DENYNONE) et de DOS
    (bits 4 a 6 de AL) sont respectes ; sinon erreur 32 (violation de
    partage) ;
  - /F:espace est l'espace (octets) pour les noms des fichiers ouverts :
    chaque fichier compte la longueur de son nom plus 11 ; au-dela,
    l'ouverture echoue (erreur 36) ; 2048 par defaut ;
  - /L:verrous est le nombre de regions verrouillees a la fois
    (DosSetFileLocks, INT 21h AH=5Ch) ; 20 par defaut, 256 au plus. Une
    lecture ou une ecriture d'une autre poignee dans une region
    verrouillee echoue (erreur 33).

  Lance une seconde fois, SHARE change /F et /L. Sans parametre (SHARE
  deja actif), il affiche l'etat et la liste des fichiers ouverts avec
  leur acces, leur mode de partage et le processus. SHARE reste actif
  jusqu'au redemarrage ; la ligne RUN=C:\SHARE.EXE de CONFIG.SYS (ou
  CALL=) l'active au demarrage. }

Program Share;

{$R-,S-,I-}

Var
 St:Array[0..7]of LongInt;
 B:Array[0..259]of Char;
 A,S:String;
 K,N,R,FS,FL,E:LongInt;
 WasOn,Bad:Boolean;

{$IFDEF OS2PC}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ELSE}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt;Begin KTaskCtl:=0;End;
{$ENDIF}

Function StrToUpper(S:String):String;
Var
 J:Integer;
Begin
 For J:=1 to Length(S)do S[J]:=UpCase(S[J]);
 StrToUpper:=S;
End;

Function BufStr:String;
Var
 S:String;
 J:Integer;
Begin
 S:='';J:=0;
 While(J<255)and(B[J]<>#0)do Begin
  S:=S+B[J];
  Inc(J);
 End;
 BufStr:=S;
End;

Procedure Help;Begin
 WriteLn('SHARE : Cette commande permet d''activer le partage des fichiers et le');
 WriteLn('        verrouillage de r'#130'gions de fichiers.');
 WriteLn;
 WriteLn('Syntaxe : SHARE [/F:espace] [/L:verrous]');
 WriteLn;
 WriteLn('  /F:espace   espace (octets) pour les noms des fichiers ouverts (2048)');
 WriteLn('  /L:verrous  nombre de r'#130'gions verrouill'#130'es '#133' la fois (20, 256 au plus)');
 WriteLn('Sans param'#138'tre, SHARE est activ'#130', ou son '#130'tat est affich'#130' s''il l''est d'#130'j'#133'.');
End;

Function Pad(S:String;N:Integer):String;Begin
 While Length(S)<N do S:=S+' ';
 Pad:=S;
End;

Procedure ShowState;
Var
 T:String;
Begin
 KTaskCtl(116,-1,LongInt(@St),0);
 WriteLn('SHARE est actif : /F:',St[0],' /L:',St[1]);
 WriteLn('  Fichiers ouverts : ',St[3],' (',St[4],' octets sur ',St[0],')');
 WriteLn('  R'#130'gions verrouill'#130'es : ',St[2],' sur ',St[1]);
 N:=KTaskCtl(118,-1,0,0);
 If St[3]=0Then Exit;
 WriteLn;
 WriteLn('  Acc'#138's  Partage       PID  Fichier');
 For K:=0 to N-1 do Begin
  For E:=0 to 259 do B[E]:=#0;
  R:=KTaskCtl(118,K,LongInt(@B),256);
  If R=-1Then Continue;
  Case R And 3 of
   1:T:='L   ';
   2:T:='E   ';
   3:T:='L/E ';
   Else T:='-   ';
  End;
  Case(R Shr 2)And 3 of
   0:S:='aucun     ';
   1:S:='lecture   ';
   2:S:='ecriture  ';
   Else S:='tous      ';
  End;
  Str(R Shr 8,A);
  WriteLn('  ',T,'   ',S,' ',Pad(A,4),' ',BufStr);
 End;
End;

BEGIN
 FS:=0;FL:=0;Bad:=False;
 For K:=1 to ParamCount do Begin
  A:=StrToUpper(ParamStr(K));
  If(A='/?')or(A='-?')Then Begin
   Help;
   Halt(0);
  End;
  If Copy(A,1,3)='/F:'Then Begin
   Val(Copy(A,4,10),FS,E);
   If(E<>0)or(FS<64)or(FS>65535)Then Bad:=True;
  End
  Else If Copy(A,1,3)='/L:'Then Begin
   Val(Copy(A,4,10),FL,E);
   If(E<>0)or(FL<1)or(FL>256)Then Bad:=True;
  End
  Else Bad:=True;
  If Bad Then Begin
   WriteLn('SYS1003: Le param'#138'tre ',ParamStr(K),' n''est pas valable.');
   WriteLn;
   Help;
   Halt(1);
  End;
 End;
 WasOn:=KTaskCtl(116,-1,LongInt(@St),0)=1;
 If WasOn and(ParamCount=0)Then Begin
  ShowState;
  Halt(0);
 End;
 KTaskCtl(116,1,FS,FL);
 If WasOn Then WriteLn('SHARE : param'#138'tres chang'#130's.')
          Else WriteLn('SHARE est install'#130'.');
 ShowState;
END.

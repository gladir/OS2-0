{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: JOIN - creer une unite de disque virtuelle dont la racine
  est un repertoire (et la retirer).
}

{ JOIN unite: unite:\repertoire
  JOIN unite: /D
  JOIN

  D'apres JOIN.PAS de MSDOS-0 (qui associe aussi une lettre d'unite a un
  repertoire, par DefineDosDevice sous Windows ou la table CDS sous DOS).

    JOIN X: C:\JEUX     X: est une unite virtuelle : X:\ est C:\JEUX,
                        X:\PACMAN est C:\JEUX\PACMAN...
    JOIN X: /D          retirer l'unite virtuelle X:
    JOIN                les unites virtuelles et leur repertoire

  Les unites virtuelles sont gardees par le noyau (OS2KRNL, KrnTaskCtl
  94 pour lire, 95 pour creer ou retirer) : tout chemin complet est
  traduit (FullPathX -> AliasPath) avant d'aller au systeme de fichiers,
  pour tous les programmes OS/2 et les sessions DOS ; le repertoire
  courant garde la lettre X:. Elles comptent dans les unites logiques
  (GetLogicalDrives, DosQueryCurrentDisk) et durent jusqu'au redemarrage.

  L'unite a creer ne doit pas etre une unite reelle (A:, C:, CD-ROM,
  partitions...) ni deja virtuelle ; le repertoire doit exister et ne
  peut pas etre sur la meme lettre. Un repertoire d'une unite virtuelle
  est ramene a son chemin reel (pas de chaine d'unites virtuelles). }

Program Join;

{$R-,S-,I-}

Var
 A1,A2,Arg:String;
 B:Array[0..259]of Char;
 D,K,R,I:LongInt;
 Any:Boolean;

{$IFDEF OS2PC}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ELSE}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt;Begin KTaskCtl:=15;End;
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

Procedure Help;
Begin
 WriteLn('JOIN : Cette commande permet de cr'#130'er une unit'#130' de disque virtuelle dont');
 WriteLn('       la racine est un r'#130'pertoire.');
 WriteLn;
 WriteLn('Syntaxe : JOIN unit'#130'ACreer: unit'#130':\r'#130'pertoire');
 WriteLn('          JOIN unit'#130'ACreer: /D');
 WriteLn('          JOIN');
 WriteLn;
 WriteLn('  unit'#130'ACreer:  la lettre de la nouvelle unit'#130' (qui n''existe pas d'#130'j'#133')');
 WriteLn('  r'#130'pertoire     le r'#130'pertoire qui devient la racine de cette unit'#130);
 WriteLn('  /D             retirer l''unit'#130' virtuelle');
 WriteLn('Sans param'#138'tre, les unit'#130's virtuelles sont affich'#130'es.');
End;

BEGIN
 A1:=StrToUpper(ParamStr(1));
 A2:=ParamStr(2);
 If(A1='/?')or(A1='-?')or(A1='--HELP')Then Begin
  Help;
  Halt(0);
 End;
 If ParamCount=0Then Begin
  Any:=False;
  For D:=0 to 25 do Begin
   For K:=0 to 259 do B[K]:=#0;
   If KTaskCtl(94,D,LongInt(@B),256)=1Then Begin
    WriteLn(Chr(65+D),': => ',BufStr);
    Any:=True;
   End;
  End;
  If Not Any Then WriteLn('Aucune unit'#130' virtuelle.');
  Halt(0);
 End;
 If(Length(A1)<>2)or(A1[2]<>':')or Not(A1[1]in['A'..'Z'])or(ParamCount<>2)Then Begin
  WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
  WriteLn;
  Help;
  Halt(1);
 End;
 D:=Ord(A1[1])-65;
 If StrToUpper(A2)='/D'Then Begin
  R:=KTaskCtl(95,D,0,0);
  If R<>0Then Begin
   WriteLn('SYS0015: L''unit'#130' ',A1,' n''est pas une unit'#130' virtuelle.');
   Halt(15);
  End;
  Halt(0);
 End;
 For K:=0 to 259 do B[K]:=#0;
 For K:=1 to Length(A2)do B[K-1]:=A2[K];
 R:=KTaskCtl(95,D,LongInt(@B),0);
 Case R of
  0:WriteLn('L''unit'#130' ',A1,' est le r'#130'pertoire ',A2,'.');
  3:WriteLn('SYS0003: Le r'#130'pertoire ',A2,' est introuvable.');
  85:WriteLn('SYS0085: L''unit'#130' ',A1,' est d'#130'j'#133' associ'#130'e (JOIN ',A1,' /D pour la retirer).');
  Else WriteLn('SYS0015: L''unit'#130' ',A1,' existe d'#130'j'#133' ou le r'#130'pertoire n''est pas valide.');
 End;
 Halt(R);
END.

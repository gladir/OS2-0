{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SUBST - substituer une lettre d'unite a un chemin (et la
  retirer).
}

{ SUBST [lecteur1: [lecteur2:]chemin]
  SUBST lecteur1: /D

  D'apres SUBST.PAS de MSDOS-0 (DefineDosDevice sous Windows, table CDS
  sous DOS).

    SUBST X: C:\JEUX\PACMAN    X:\ designe C:\JEUX\PACMAN
    SUBST X: JEUX              chemin relatif : complete par l'unite et
                               le repertoire courants
    SUBST X: /D                retirer la substitution de X:
    SUBST                      les substitutions en cours

  OS2-Zero garde les unites substituees dans le noyau, dans la meme table
  que JOIN (OS2KRNL, KrnTaskCtl 94 lire, 95 creer ou retirer) : tout chemin
  complet est traduit avant d'aller au systeme de fichiers, pour les
  programmes OS/2 comme pour les sessions DOS, jusqu'au redemarrage.
  SUBST et JOIN montrent donc les memes unites.

  Erreurs : l'unite doit etre une lettre libre (pas une unite reelle ni
  deja substituee), le chemin doit exister ; un chemin sur une unite
  substituee est ramene a son chemin reel. }

Program Subst;

{$R-,S-,I-}

Var
 A1,A2,P:String;
 B:Array[0..259]of Char;
 D,K,R:LongInt;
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
 WriteLn('SUBST : Cette commande permet d''associer une lettre d''unit'#130' '#133' un chemin.');
 WriteLn;
 WriteLn('Syntaxe : SUBST [lecteur1: [lecteur2:]chemin]');
 WriteLn('          SUBST lecteur1: /D');
 WriteLn;
 WriteLn('  lecteur1:          l''unit'#130' virtuelle '#133' cr'#130'er');
 WriteLn('  [lecteur2:]chemin  le chemin d'#130'sign'#130' par cette unit'#130);
 WriteLn('  /D                 retirer l''unit'#130' substitu'#130'e');
 WriteLn('Sans param'#138'tre, les unit'#130's substitu'#130'es sont affich'#130'es.');
End;

{ chemin complet (unite et repertoire courants pour un chemin relatif) }
Function FullOf(S:String):String;
Var
 C:String;
Begin
 GetDir(0,C);
 If(Length(S)>=2)and(S[2]=':')Then Begin
  If(Length(S)=2)Then S:=S+'\'
  Else If S[3]<>'\'Then Begin
   GetDir(Ord(UpCase(S[1]))-64,C);
   If C[Length(C)]<>'\'Then C:=C+'\';
   S:=C+Copy(S,3,255);
  End;
 End
 Else If(S<>'')and(S[1]='\')Then S:=Copy(C,1,2)+S
 Else Begin
  If C[Length(C)]<>'\'Then C:=C+'\';
  S:=C+S;
 End;
 If(Length(S)>3)and(S[Length(S)]='\')Then S:=Copy(S,1,Length(S)-1);
 FullOf:=StrToUpper(S);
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
  If Not Any Then WriteLn('Aucune unit'#130' substitu'#130'e.');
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
   WriteLn('SYS0015: L''unit'#130' ',A1,' n''est pas une unit'#130' substitu'#130'e.');
   Halt(15);
  End;
  Halt(0);
 End;
 P:=FullOf(A2);
 For K:=0 to 259 do B[K]:=#0;
 For K:=1 to Length(P)do B[K-1]:=P[K];
 R:=KTaskCtl(95,D,LongInt(@B),0);
 Case R of
  0:;
  3:WriteLn('SYS0003: Le chemin ',P,' est introuvable.');
  85:WriteLn('SYS0085: L''unit'#130' ',A1,' est d'#130'j'#133' substitu'#130'e (SUBST ',A1,' /D pour la retirer).');
  Else WriteLn('SYS0015: L''unit'#130' ',A1,' existe d'#130'j'#133' ou le chemin ',P,' n''est pas valide.');
 End;
 Halt(R);
END.

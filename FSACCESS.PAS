{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FSACCESS - unites d'OS/2 vues par les sessions DOS (lettres
  cachees, plages, lettres DOS associees a une unite ou un repertoire).
}

{ FSACCESS [!] lettreDOS[:]
  FSACCESS [!] lettreDOS[:] - lettreDOS[:]
  FSACCESS lettreDOS[:] = uniteOS2[:][\repertoire]
  FSACCESS

  Sous OS/2, FSACCESS se tape dans une session DOS demarree depuis une
  image de disquette (VMDISK) : il choisit quelles unites d'OS/2 cette
  session voit et sous quelle lettre. Dans OS2-Zero, les sessions DOS
  sont servies par le DOS integre au noyau (machine virtuelle V86) ; la
  table de FSACCESS vaut pour toutes les sessions DOS (KrnTaskCtl 96
  pour lire, 97 pour changer). FSACCESS est aussi une commande interne de
  COMMAND.COM des sessions DOS (meme table, meme syntaxe).

    FSACCESS E:          E: est accessible (lettre E: d'OS/2)
    FSACCESS ! E:        E: n'est plus accessible aux sessions DOS
    FSACCESS D-G         D: a G: accessibles (! D-G : toutes cachees)
    FSACCESS E = C:      la lettre DOS E: montre l'unite C: d'OS/2
    FSACCESS F = C:\JEUX la lettre DOS F: a pour racine C:\JEUX : on cree
                         ainsi plusieurs unites virtuelles de la session
                         a partir de repertoires
    FSACCESS             les lettres vues par les sessions DOS

  ! (pas de) : la lettre DOS ne doit pas correspondre a l'unite d'OS/2.
  - : une plage de lettres. = : la lettre DOS correspond a l'unite (ou
  au repertoire) d'OS/2 donnee.

  Dans une session DOS, le noyau traduit le chemin complet d'un programme
  DOS (FullPathX -> AliasPath) : une lettre cachee est une unite non
  valide, une lettre associee devient l'unite ou le repertoire d'OS/2.
  La table dure jusqu'au redemarrage. }

Program FsAccess;

{$R-,S-,I-}

Var
 W,T:String;
 B:Array[0..259]of Char;
 A,Z,D,K,R,I:LongInt;
 Neg:Boolean;

{$IFDEF OS2PC}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{$ELSE}
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt;Begin KTaskCtl:=15;End;
{$ENDIF}

{ unites d'OS/2 (bit 0 = A:), KrnTaskCtl 32 }
Function GetLogicalDrives:LongInt;
Begin
 GetLogicalDrives:=KTaskCtl(32,0,0,0);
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

{ changer la lettre DOS Dr (0 = A:) : '' accessible, '!' cachee, sinon
  unite ou repertoire d'OS/2 }
Function SetDrive(Dr:LongInt;S:String):LongInt;
Var
 J:Integer;
Begin
 For J:=0 to 259 do B[J]:=#0;
 For J:=1 to Length(S)do B[J-1]:=S[J];
 SetDrive:=KTaskCtl(97,Dr,LongInt(@B),0);
End;

Procedure Help;
Begin
 WriteLn('FSACCESS : Cette commande permet de choisir les unit'#130's d''OS/2 que voient les');
 WriteLn('           sessions DOS, et de cr'#130'er des unit'#130's '#133' partir de r'#130'pertoires.');
 WriteLn;
 WriteLn('Syntaxe : FSACCESS [!] lettreDOS');
 WriteLn('          FSACCESS [!] lettreDOS - lettreDOS');
 WriteLn('          FSACCESS lettreDOS = unit'#130'OS2[:\r'#130'pertoire]');
 WriteLn('          FSACCESS');
 WriteLn;
 WriteLn('  !   la lettre DOS ne doit pas correspondre '#133' l''unit'#130' d''OS/2');
 WriteLn('  -   une plage de lettres');
 WriteLn('  =   la lettre DOS correspond '#133' l''unit'#130' (ou au r'#130'pertoire) d''OS/2');
 WriteLn('Sans param'#138'tre, les lettres vues par les sessions DOS sont affich'#130'es.');
End;

BEGIN
 W:='';
 For I:=1 to ParamCount do W:=W+ParamStr(I);
 T:='';
 For I:=1 to Length(W)do If W[I]<>' 'Then T:=T+UpCase(W[I]);
 W:=T;
 If(W='/?')or(W='-?')or(W='--HELP')Then Begin
  Help;
  Halt(0);
 End;
 If W=''Then Begin
  For D:=0 to 25 do Begin
   For K:=0 to 259 do B[K]:=#0;
   R:=KTaskCtl(96,D,LongInt(@B),256);
   T:=BufStr;
   If T='!'Then Begin
    If(GetLogicalDrives and(1 shl D))<>0Then
     WriteLn(Chr(65+D),': non accessible aux sessions DOS');
   End
    Else
   If T<>''Then WriteLn(Chr(65+D),': = ',T)
    Else
   If(GetLogicalDrives and(1 shl D))<>0Then WriteLn(Chr(65+D),': = ',Chr(65+D),':');
  End;
  Halt(0);
 End;
 Neg:=W[1]='!';
 If Neg Then Delete(W,1,1);
 R:=15;
 If(W<>'')and(W[1]in['A'..'Z'])Then Begin
  A:=Ord(W[1])-65;
  Delete(W,1,1);
  If(W<>'')and(W[1]=':')Then Delete(W,1,1);
  If W=''Then Begin
   If Neg Then R:=SetDrive(A,'!')Else R:=SetDrive(A,'');
  End
   Else
  If(W[1]='-')and(Length(W)>=2)and(W[2]in['A'..'Z'])and
    ((Length(W)=2)or(Copy(W,3,255)=':'))Then Begin
   Z:=Ord(W[2])-65;
   If Z>=A Then For D:=A to Z do
    If Neg Then R:=SetDrive(D,'!')Else R:=SetDrive(D,'');
  End
   Else
  If(W[1]='=')and Not Neg Then R:=SetDrive(A,Copy(W,2,255));
 End;
 Case R of
  0:;
  3:WriteLn('SYS0003: Le r'#130'pertoire indiqu'#130' est introuvable.');
  Else Begin
   WriteLn('SYS0087: Param'#138'tre non valide.');
   WriteLn;
   Help;
  End;
 End;
 Halt(R);
END.

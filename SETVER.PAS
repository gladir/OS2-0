{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SETVER - table des versions de DOS annoncees aux
  programmes des sessions DOS.
}

{ SETVER [lecteur:chemin]
  SETVER [lecteur:chemin] fichier n.nn
  SETVER [lecteur:chemin] fichier /DELETE [/QUIET]

  D'apres SETVER.PAS de MSDOS-0. Certains vieux programmes DOS refusent
  de demarrer si la version de DOS n'est pas celle qu'ils attendent :
  SETVER leur fait annoncer une autre version par INT 21h, fonction 30h.

    SETVER                     afficher la table
    SETVER JEU.EXE 3.30        JEU.EXE recevra la version 3.30
    SETVER JEU.EXE /DELETE     retirer JEU.EXE de la table
    /QUIET (avec /DELETE)      ne rien afficher

  La table est un fichier texte, C:\SETVER.DAT, une ligne par programme
  ("NOM.EXT n.nn", ";" pour un commentaire). Le noyau la lit au demarrage
  et chaque fois que SETVER la change (KrnTaskCtl 114) : la machine DOS
  virtuelle (OS2KRNL, INT 21h AH=30h) cherche le nom du programme courant
  (le nom de son bloc de memoire, MCB) dans la table et rend la version
  indiquee (sinon 5.00). Le changement vaut donc tout de suite pour les
  programmes lances ensuite, sans redemarrer.

  Le chemin facultatif (lecteur:chemin) est celui de SETVER.EXE sous DOS ;
  il est accepte pour la compatibilite, la table reste C:\SETVER.DAT.
  Versions acceptees : 2.11 a 9.99 ; au plus 64 programmes. }

Program SetVer;

{$R-,S-,I-}

Const
 TblName='C:\SETVER.DAT';
 MaxEnt=64;

Var
 Names:Array[1..MaxEnt]of String[12];
 Vers:Array[1..MaxEnt]of String[5];
 Count:Integer;
 Args:Array[1..8]of String;
 NArgs,K,I:Integer;
 FName,Ver:String;
 Del,Quiet,Found:Boolean;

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

Function Trim(S:String):String;Begin
 While(S<>'')and(S[1]in[' ',#9])do Delete(S,1,1);
 While(S<>'')and(S[Length(S)]in[' ',#9])do Delete(S,Length(S),1);
 Trim:=S;
End;

Procedure Help;Begin
 WriteLn('SETVER : Cette commande permet d''indiquer la version de DOS annonc'#130'e '#133' un');
 WriteLn('         programme des sessions DOS.');
 WriteLn;
 WriteLn('Syntaxe : SETVER [lecteur:chemin]');
 WriteLn('          SETVER [lecteur:chemin] fichier n.nn');
 WriteLn('          SETVER [lecteur:chemin] fichier /DELETE [/QUIET]');
 WriteLn;
 WriteLn('  [lecteur:chemin]  emplacement de SETVER (accept'#130'; la table est C:\SETVER.DAT)');
 WriteLn('  fichier           nom du programme (NOM.EXT, sans chemin)');
 WriteLn('  n.nn              version de DOS annonc'#130'e au programme (2.11 '#133' 9.99)');
 WriteLn('  /DELETE           retirer le programme de la table (/D)');
 WriteLn('  /QUIET            ne pas afficher le message de /DELETE');
 WriteLn('Sans fichier, la table est affich'#130'e.');
End;

Procedure LoadTable;
Var
 F:Text;
 S:String;
 P:Integer;
Begin
 Count:=0;
 Assign(F,TblName);
 Reset(F);
 If IOResult<>0Then Exit;
 While Not EOF(F)and(Count<MaxEnt)do Begin
  ReadLn(F,S);
  S:=StrToUpper(Trim(S));
  If(S='')or(S[1]=';')Then Continue;
  P:=Pos(' ',S);
  If P=0Then Continue;
  Inc(Count);
  Names[Count]:=Copy(S,1,P-1);
  Vers[Count]:=Trim(Copy(S,P+1,10));
 End;
 Close(F);
End;

Function SaveTable:Boolean;
Var
 F:Text;
 J:Integer;
Begin
 SaveTable:=False;
 Assign(F,TblName);
 Rewrite(F);
 If IOResult<>0Then Exit;
 WriteLn(F,'; Table des versions de DOS (SETVER) - OS2-Zero');
 For J:=1 to Count do WriteLn(F,Names[J],' ',Vers[J]);
 Close(F);
 SaveTable:=IOResult=0;
End;

Procedure ShowTable;
Var
 J:Integer;
 S:String;
Begin
 If Count=0Then Begin
  WriteLn('La table des versions est vide (',TblName,').');
  Exit;
 End;
 For J:=1 to Count do Begin
  S:=Names[J];
  While Length(S)<14 do S:=S+' ';
  WriteLn(S,Vers[J]);
 End;
End;

{ n.nn valable : 2.11 a 9.99 ; rend la forme normalisee }
Function CheckVer(S:String;Var R:String):Boolean;
Var
 P,Ma,Mi,E:Integer;
Begin
 CheckVer:=False;
 P:=Pos('.',S);
 If(P<>2)or(Length(S)<3)or(Length(S)>4)Then Exit;
 Val(Copy(S,1,1),Ma,E);
 If E<>0Then Exit;
 Val(Copy(S,3,2),Mi,E);
 If E<>0Then Exit;
 If Length(S)=3Then Mi:=Mi*10;
 If(Ma<2)or(Ma>9)or((Ma=2)and(Mi<11))Then Exit;
 R:=Chr(48+Ma)+'.'+Chr(48+Mi Div 10)+Chr(48+Mi Mod 10);
 CheckVer:=True;
End;

Function ValidName(S:String):Boolean;
Var
 P,J:Integer;
Begin
 ValidName:=False;
 If(S='')or(Pos('\',S)>0)or(Pos(':',S)>0)or(Pos('*',S)>0)or(Pos('?',S)>0)Then Exit;
 P:=Pos('.',S);
 If P=0Then Begin
  If Length(S)>8Then Exit;
 End
  Else
 Begin
  If(P=1)or(P>9)or(Length(S)-P>3)Then Exit;
  For J:=P+1 to Length(S)do If S[J]='.'Then Exit;
 End;
 ValidName:=True;
End;

BEGIN
 NArgs:=0;
 Del:=False;Quiet:=False;
 For K:=1 to ParamCount do Begin
  FName:=StrToUpper(ParamStr(K));
  If(FName='/?')or(FName='-?')Then Begin
   Help;
   Halt(0);
  End;
  If(FName='/DELETE')or(FName='/D')Then Del:=True
  Else If(FName='/QUIET')or(FName='/Q')Then Quiet:=True
  Else If(FName<>'')and(FName[1]='/')Then Begin
   WriteLn('SYS1003: Le param'#138'tre ',ParamStr(K),' n''est pas valable.');
   Halt(1);
  End
  Else If NArgs<8Then Begin
   Inc(NArgs);
   Args[NArgs]:=FName;
  End;
 End;
 { un premier argument X:... (ou un chemin) est l'emplacement de SETVER }
 If(NArgs>0)and((Pos(':',Args[1])>0)or(Pos('\',Args[1])>0))Then Begin
  For K:=1 to NArgs-1 do Args[K]:=Args[K+1];
  Dec(NArgs);
 End;
 LoadTable;
 If NArgs=0Then Begin
  If Del Then Begin
   WriteLn('SYS1003: /DELETE demande un nom de fichier.');
   Halt(1);
  End;
  ShowTable;
  Halt(0);
 End;
 FName:=Args[1];
 If Not ValidName(FName)Then Begin
  WriteLn('SYS1003: Nom de fichier non valable : ',FName);
  Halt(1);
 End;
 Found:=False;
 If Del Then Begin
  For K:=1 to Count do If Names[K]=FName Then Begin
   For I:=K to Count-1 do Begin
    Names[I]:=Names[I+1];Vers[I]:=Vers[I+1];
   End;
   Dec(Count);
   Found:=True;
   Break;
  End;
  If Not Found Then Begin
   If Not Quiet Then WriteLn('Le programme ',FName,' n''est pas dans la table des versions.');
   Halt(2);
  End;
 End
  Else
 Begin
  If NArgs<2Then Begin
   WriteLn('SYS1003: Indiquer la version (n.nn) ou /DELETE.');
   Halt(1);
  End;
  If Not CheckVer(Args[2],Ver)Then Begin
   WriteLn('SYS1003: Version non valable : ',Args[2],' (2.11 '#133' 9.99).');
   Halt(1);
  End;
  For K:=1 to Count do If Names[K]=FName Then Begin
   Vers[K]:=Ver;
   Found:=True;
  End;
  If Not Found Then Begin
   If Count>=MaxEnt Then Begin
    WriteLn('SYS0008: La table des versions est pleine (',MaxEnt,' programmes).');
    Halt(8);
   End;
   Inc(Count);
   Names[Count]:=FName;Vers[Count]:=Ver;
  End;
 End;
 If Not SaveTable Then Begin
  WriteLn('SYS0005: Impossible d'''#130'crire ',TblName,'.');
  Halt(5);
 End;
 KTaskCtl(114,0,0,0);
 If Not(Del and Quiet)Then Begin
  WriteLn('La table des versions a '#130't'#130' mise '#133' jour.');
  WriteLn('Le changement vaut pour les programmes DOS lanc'#130's dor'#130'navant.');
 End;
END.

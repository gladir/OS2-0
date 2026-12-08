{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: UNDELETE - recuperer les fichiers supprimes (DELDIR).
}

{ UNDELETE [[unite:]chemin]nomfich [/L] [/S] [/A] [/F]

  Comme dans OS/2, la recuperation repose sur la variable DELDIR de
  CONFIG.SYS :

    SET DELDIR=C:\DELETE,512;D:\DELETE,512;

  Pour chaque unite nommee, le noyau (OS2KRNL, DeleteFileA) ne supprime
  pas un fichier : il le deplace dans le repertoire indique sous le nom
  xxxxxxxx.DEL et ajoute la ligne "xxxxxxxx|chemin|taille|date heure" a
  DELDIR.LST, dans ce meme repertoire. Le nombre apres la virgule est la
  taille maximale du repertoire en Ko : au-dela, les fichiers les plus
  anciens sont supprimes pour de bon ; un fichier plus gros que cette
  limite n'est pas garde. DosForceDelete (et UNDELETE /F) supprime
  toujours pour de bon.

  Parametres (d'apres UNDELETE.PAS de MSDOS-0, adapte a DELDIR) :
    nomfich   fichiers a recuperer (* et ? permis ; *.* par defaut, dans
              le repertoire courant)
    /L        lister seulement les fichiers recuperables
    /S        inclure les sous-repertoires du chemin
    /A        tout recuperer sans demander de confirmation
    /F        supprimer pour de bon (les fichiers ne sont plus
              recuperables)

  Un fichier recupere reprend son nom et son repertoire d'origine (le
  repertoire est recree au besoin) ; si un fichier du meme nom existe
  deja, un autre nom est demande (avec /A, le fichier est saute). Sans
  DELDIR pour l'unite, UNDELETE l'indique : les fichiers supprimes ne
  peuvent pas etre recuperes. }

Program Undelete;

{$R-,S-,I-}

Uses Dos;

Const
 MaxEnt=500;

Var
 Ids:Array[1..MaxEnt]of String[8];
 Paths:Array[1..MaxEnt]of String[127];
 Sizes:Array[1..MaxEnt]of LongInt;
 Dates:Array[1..MaxEnt]of String[16];
 Keep:Array[1..MaxEnt]of Boolean;
 Count:Integer;
 DelDir,Spec,SpecDir,SpecName,A:String;
 OptL,OptS,OptA,OptF:Boolean;
 K,Nb,Done,Changed:Integer;
 Lim:LongInt;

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
 WriteLn('UNDELETE : Cette commande permet de r'#130'cup'#130'rer des fichiers supprim'#130's.');
 WriteLn;
 WriteLn('Syntaxe : UNDELETE [[unit'#130':]chemin]nomfich [/L] [/S] [/A] [/F]');
 WriteLn;
 WriteLn('  nomfich  fichiers '#133' r'#130'cup'#130'rer (* et ? permis ; *.* par d'#130'faut)');
 WriteLn('  /L       lister les fichiers r'#130'cup'#130'rables sans les r'#130'cup'#130'rer');
 WriteLn('  /S       inclure les sous-r'#130'pertoires');
 WriteLn('  /A       tout r'#130'cup'#130'rer sans demander de confirmation');
 WriteLn('  /F       supprimer d'#130'finitivement (plus de r'#130'cup'#130'ration possible)');
 WriteLn;
 WriteLn('La r'#130'cup'#130'ration demande la variable DELDIR de CONFIG.SYS, par exemple :');
 WriteLn('  SET DELDIR=C:\DELETE,512;');
End;

{ * et ? dans un nom (sans tenir compte du point comme DOS : *.* = tout) }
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
  { "NOM.*" et "NOM*" acceptent aussi un nom sans extension }
  Match:=(P='.*')or(P='.')or(P='*');
  Exit;
 End;
 If(P[1]='?')or(P[1]=S[1])Then Match:=Match(Copy(P,2,255),Copy(S,2,255))
                          Else Match:=False;
End;

{ repertoire DELDIR de l'unite D ('' si aucun) }
Function DelDirOf(D:Char;Var L:LongInt):String;
Var
 E,It:String;
 P,Er:Integer;
Begin
 DelDirOf:='';
 L:=512;
 E:=StrToUpper(GetEnv('DELDIR'));
 While E<>'' do Begin
  P:=Pos(';',E);
  If P=0Then P:=Length(E)+1;
  It:=Trim(Copy(E,1,P-1));
  Delete(E,1,P);
  If(Length(It)>2)and(It[1]=D)and(It[2]=':')Then Begin
   P:=Pos(',',It);
   If P>0Then Begin
    Val(Trim(Copy(It,P+1,10)),L,Er);
    If Er<>0Then L:=512;
    It:=Copy(It,1,P-1);
   End;
   If It[Length(It)]='\'Then It:=Copy(It,1,Length(It)-1);
   DelDirOf:=It;
   Exit;
  End;
 End;
End;

Function Field(S:String;N:Integer):String;
Var
 P:Integer;
Begin
 While N>1 do Begin
  P:=Pos('|',S);
  If P=0Then S:='' Else Delete(S,1,P);
  Dec(N);
 End;
 P:=Pos('|',S);
 If P>0Then S:=Copy(S,1,P-1);
 Field:=S;
End;

Procedure LoadList;
Var
 F:Text;
 S:String;
 E:Integer;
Begin
 Count:=0;
 Assign(F,DelDir+'\DELDIR.LST');
 Reset(F);
 If IOResult<>0Then Exit;
 While Not EOF(F)and(Count<MaxEnt)do Begin
  ReadLn(F,S);
  If Field(S,1)=''Then Continue;
  Inc(Count);
  Ids[Count]:=Field(S,1);
  Paths[Count]:=Field(S,2);
  Val(Field(S,3),Sizes[Count],E);
  If E<>0Then Sizes[Count]:=0;
  Dates[Count]:=Field(S,4);
  Keep[Count]:=True;
 End;
 Close(F);
End;

Procedure SaveList;
Var
 F:Text;
 J:Integer;
 S:String;
Begin
 Assign(F,DelDir+'\DELDIR.LST');
 Rewrite(F);
 If IOResult<>0Then Begin
  WriteLn('SYS0005: Impossible d'''#130'crire ',DelDir,'\DELDIR.LST.');
  Exit;
 End;
 For J:=1 to Count do If Keep[J]Then Begin
  Str(Sizes[J],S);
  WriteLn(F,Ids[J],'|',Paths[J],'|',S,'|',Dates[J]);
 End;
 Close(F);
End;

Function DirOf(S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'\')do Dec(I);
 If I<=3Then DirOf:=Copy(S,1,3)Else DirOf:=Copy(S,1,I-1);
End;

Function NameOf(S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'\')do Dec(I);
 NameOf:=Copy(S,I+1,255);
End;

Function Wanted(J:Integer):Boolean;
Var
 D:String;
Begin
 Wanted:=False;
 D:=DirOf(Paths[J]);
 If D=SpecDir Then Wanted:=Match(SpecName,NameOf(Paths[J]))
 Else If OptS Then Begin
  If(Length(SpecDir)=3)or(Copy(D,1,Length(SpecDir)+1)=SpecDir+'\')Then
   Wanted:=Match(SpecName,NameOf(Paths[J]));
 End;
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

{ creer les repertoires de S au besoin }
Procedure MakeDirs(S:String);
Begin
 If(Length(S)<=3)or Exists(S)Then Exit;
 MakeDirs(DirOf(S));
 MkDir(S);
 If IOResult<>0Then;
End;

Function Ask(Q:String):Char;
Var
 S:String;
Begin
 Write(Q);
 ReadLn(S);
 S:=StrToUpper(Trim(S));
 If S=''Then Ask:='N'Else Ask:=S[1];
End;

Procedure Restore(J:Integer);
Var
 F:File;
 Dst,S:String;
 C:Char;
Begin
 Dst:=Paths[J];
 If Not Exists(DelDir+'\'+Ids[J]+'.DEL')Then Begin
  WriteLn('  ',Dst,' : le fichier n''est plus dans ',DelDir,' (purg'#130').');
  Keep[J]:=False;Inc(Changed);
  Exit;
 End;
 If Not OptA Then Begin
  C:=Ask('R'#130'cup'#130'rer '+Dst+' (O/N) ? ');
  If C<>'O'Then Exit;
 End;
 While Exists(Dst)do Begin
  If OptA Then Begin
   WriteLn('  ',Dst,' existe d'#130'j'#133' : saut'#130'.');
   Exit;
  End;
  Write('  ',Dst,' existe d'#130'j'#133'. Nouveau nom (vide : sauter) : ');
  ReadLn(S);
  S:=StrToUpper(Trim(S));
  If S=''Then Exit;
  If Pos('\',S)=0Then S:=DirOf(Paths[J])+'\'+S;
  If(Length(DirOf(Paths[J]))=3)and(Pos('\\',S)>0)Then Delete(S,Pos('\\',S),1);
  Dst:=S;
 End;
 MakeDirs(DirOf(Dst));
 Assign(F,DelDir+'\'+Ids[J]+'.DEL');
 Rename(F,Dst);
 If IOResult<>0Then Begin
  WriteLn('  ',Dst,' : impossible de le r'#130'cup'#130'rer.');
  Exit;
 End;
 WriteLn('  ',Dst,' r'#130'cup'#130'r'#130'.');
 Keep[J]:=False;Inc(Changed);Inc(Done);
End;

Procedure Purge(J:Integer);
Var
 F:File;
Begin
 Assign(F,DelDir+'\'+Ids[J]+'.DEL');
 Erase(F);
 If IOResult<>0Then;
 WriteLn('  ',Paths[J],' supprim'#130' d'#130'finitivement.');
 Keep[J]:=False;Inc(Changed);Inc(Done);
End;

BEGIN
 Spec:='';
 OptL:=False;OptS:=False;OptA:=False;OptF:=False;
 For K:=1 to ParamCount do Begin
  A:=StrToUpper(ParamStr(K));
  If(A='/?')or(A='-?')Then Begin
   Help;
   Halt(0);
  End;
  If A='/L'Then OptL:=True
  Else If A='/S'Then OptS:=True
  Else If A='/A'Then OptA:=True
  Else If A='/F'Then OptF:=True
  Else If(A<>'')and(A[1]='/')Then Begin
   WriteLn('SYS1003: Le param'#138'tre ',ParamStr(K),' n''est pas valable.');
   Halt(1);
  End
  Else Spec:=A;
 End;
 { chemin complet de la specification }
 If Spec=''Then Spec:='*.*';
 If(Spec[Length(Spec)]='\')or(Spec[Length(Spec)]=':')Then Spec:=Spec+'*.*';
 Spec:=StrToUpper(FExpand(Spec));
 If(Pos('*',Spec)=0)and(Pos('?',Spec)=0)and Exists(Spec)Then Begin
  { un repertoire existant : tous ses fichiers }
  SpecDir:=Spec;
  SpecName:='*.*';
 End
  Else
 Begin
  SpecDir:=DirOf(Spec);
  SpecName:=NameOf(Spec);
 End;
 If(Length(SpecDir)>3)and(SpecDir[Length(SpecDir)]='\')Then SpecDir:=Copy(SpecDir,1,Length(SpecDir)-1);
 DelDir:=DelDirOf(SpecDir[1],Lim);
 If DelDir=''Then Begin
  WriteLn('SYS1003: Aucun r'#130'pertoire DELDIR pour l''unit'#130' ',SpecDir[1],': .');
  WriteLn('Les fichiers supprim'#130's de cette unit'#130' ne peuvent pas '#136'tre r'#130'cup'#130'r'#130's.');
  WriteLn('Ajouter par exemple SET DELDIR=',SpecDir[1],':\DELETE,512; '#133' CONFIG.SYS.');
  Halt(1);
 End;
 LoadList;
 Nb:=0;
 For K:=1 to Count do If Wanted(K)Then Inc(Nb);
 WriteLn('R'#130'pertoire DELDIR : ',DelDir,' (',Lim,' Ko au plus)');
 If SpecDir[Length(SpecDir)]='\'Then A:=SpecDir+SpecName
                                Else A:=SpecDir+'\'+SpecName;
 If OptS Then WriteLn('Fichiers : ',A,' et sous-r'#130'pertoires')
         Else WriteLn('Fichiers : ',A);
 WriteLn;
 If Nb=0Then Begin
  WriteLn('Aucun fichier r'#130'cup'#130'rable.');
  Halt(2);
 End;
 Done:=0;Changed:=0;
 If OptL Then Begin
  For K:=Count downto 1 do If Wanted(K)Then
   WriteLn('  ',Dates[K],'  ',Sizes[K]:9,'  ',Paths[K]);
  WriteLn;
  WriteLn(Nb,' fichier(s) r'#130'cup'#130'rable(s).');
  Halt(0);
 End;
 If OptF Then Begin
  If Not OptA Then
   If Ask('Supprimer d'#130'finitivement ces fichiers (O/N) ? ')<>'O'Then Halt(0);
  For K:=1 to Count do If Wanted(K)Then Purge(K);
 End
  Else
 { du plus recent au plus ancien : la derniere version d'un fichier
   supprime plusieurs fois est proposee d'abord }
 For K:=Count downto 1 do If Wanted(K)and Keep[K]Then Restore(K);
 If Changed>0Then SaveList;
 WriteLn;
 If OptF Then WriteLn(Done,' fichier(s) supprim'#130'(s) d'#130'finitivement.')
         Else WriteLn(Done,' fichier(s) r'#130'cup'#130'r'#130'(s).');
END.

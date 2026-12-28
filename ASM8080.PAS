{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: ASM8080 - assembleur Intel 8080 (et 8085 : RIM, SIM), porte de
                ASM8080.PAS du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  ASM8080.PAS - Assembleur Intel 8080 / 8085
  ================================================================

  Assembleur a deux passes pour le microprocesseur Intel 8080 (avec
  les deux instructions RIM et SIM du 8085), venu du depot DEV-COOLS
  (ASM8080.PAS) et porte pour OS2-Zero. C'est une commande en mode
  texte (fenetre OS/2 ou CMD.EXE) ; Assembler Developer (dossier
  Developer Kit) s'en sert pour assembler les sources 8080.

  Syntaxe : ASM8080 [options] source[.ASM] [options]

    -E        affiche aussi la ligne du listing de chaque erreur
    -L        produit le listing source.LIS   (-L=nom : autre nom)
    -O        produit le fichier objet source.DAT (-O=nom)
    -B=nom    nom du binaire (par defaut source.BIN, toujours produit)
    /?        aide

  Sources : une instruction par ligne, etiquette en colonne 1 (le
  deux-points est facultatif), mnemonique, operandes, commentaire
  apres ';'. Directives : ORG, EQU (ou =), SET, DB, DW, DS, END
  [debut], LIST ON/OFF, OPT LIST/NOLIST. Nombres : 123 ou 123D, 0FFH,
  0x0FF, 377O, 'A' ; '.' ou '*' = adresse courante ; operateurs
  + - * / % (modulo), & (octet haut et masque), ~ (complement).

  Fichiers produits :
    - source.BIN : image binaire brute, de la plus basse a la plus
      haute adresse produite (un programme CP/M qui commence par ORG 100H donne
      directement un .COM) ; un trou laisse par ORG ou DS au milieu
      du code est rempli de zeros (le binaire reste fidele aux
      adresses) ;
    - source.DAT (-O) : objet texte, une ligne ':AAAA' a chaque
      changement d'adresse, un octet hexadecimal par ligne, et
      '$AAAA' pour l'adresse de depart donnee a END ;
    - source.LIS (-L) : listing (adresse, octets, source), le
      nombre d'erreurs et la table des symboles triee
      (U indefini, M multiple, S SET, E EQU).

  Messages d'erreur (sur la sortie standard, au second passage) :

    FICHIER(ligne) : erreur : texte

  ex. 85HELLO.A80(12) : erreur : Opcode illegale "MOVX". Code de
  retour : 0 sans erreur, 1 s'il y a des erreurs d'assemblage, 2 si
  la ligne de commande est fausse ou si un fichier ne peut pas etre
  ouvert ou cree.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2, si bien que les fichiers produits sont
      identiques octet pour octet sous OS2-Zero et sous Linux ;
    - option -B=nom (annoncee par l'aide d'origine mais absente) ;
    - les noms de fichiers gardent leur casse (seule l'option est
      mise en majuscules) et le prefixe des sorties est le nom du
      source sans son extension (un point dans un repertoire ne
      trompe plus) ;
    - si un fichier de sortie ne peut pas etre cree (source sur le
      CD-ROM, en lecture seule), il est ecrit dans le repertoire
      courant, puis en D:\ ou C:\ ; le nom choisi est affiche ;
    - corrige : apres END, le reste du source est lu (l'original
      bouclait sans fin quand des lignes suivaient END) ; END avec
      une adresse de depart ne donne plus "Trop d'operandes" ;
    - DB et DW acceptent une liste de valeurs et de chaines separees
      par des virgules, comme ASMZ80 (DB 'Bonjour',13,10,'$') ;
    - le nombre d'erreurs est toujours affiche a la fin.
    - le binaire est monte en memoire (64 Ko) puis ecrit de la plus
      basse a la plus haute adresse produite : un ORG en arriere ne
      fait plus grossir le fichier ;
    - contournements d'OS2PC (verifies dans OS2-Zero) : ensembles et
      chaines de blancs ecrits en entier dans les tests 'in', variables
      globales en tete du programme, binaire en File sans type ecrit
      par BlockWrite.

  Optimisations d'OS2PC (demande 350) : directive OPTIMIZATION
  REGVAR,PEEPHOLE (sous IFDEF OS2PC : Free Pascal ne la voit pas) et
  petites routines marquees Register (CodeOut, CodeOrg, CodeXfer,
  SymHash, OpcdHash ; aussi sous IFDEF OS2PC). Au meme resultat octet
  pour octet (binaire, objet, listing, messages) :
    - GetWord decoupe le mot par positions (avant : Trim, puis un
      Delete, un CPos et une concatenation par caractere) ;
    - classe des caracteres d'un mot lue dans une table (IsWordCh,
      calculee au demarrage par le meme CPos(UpCase(c), alphaNumeric))
      et plus d'ensembles 'In [...]' reconstruits a chaque test ;
    - index de hachage des mnemoniques (256 listes) et des symboles
      (1024 listes) au lieu des recherches lineaires (noms uniques :
      le meme element est trouve) ;
    - table des symboles triee par fusion (SortSymTab) au lieu d'un
      tri par selection qui echangeait les enregistrements (noms
      uniques : le meme ordre).

  Convention d'execution dans Assembler Developer (CP/M) : le
  programme est charge en 0100H ; BDOS par CALL 0005H (C=2 : afficher
  le caractere E, C=9 : chaine DE terminee par '$', C=1 : lire un
  caractere dans A) ; fin par JMP 0 ou RET. Exemples : C:\ASMDEV\85*.A80.
  ================================================================ }

Program ASM8080;

{$R-,S-,I-}
{$IFDEF OS2PC}
{ demande 350 : variables en registres (ESI, EDI, EBX) et optimisations
  a lucarne d'OS2PC }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Const
 Instr8080:Array[0..26]of Record
  InstrName:String[7];
  InstrOpcode:Word;
 End=(
  (InstrName:'NOP';InstrOpcode:0),
  (InstrName:'RLC';InstrOpcode:7),
  (InstrName:'RRC';InstrOpcode:15),
  (InstrName:'RAL';InstrOpcode:23),
  (InstrName:'RAR';InstrOpcode:31),
  (InstrName:'DAA';InstrOpcode:39),
  (InstrName:'CMA';InstrOpcode:47),
  (InstrName:'RIM';InstrOpcode:32),
  (InstrName:'STC';InstrOpcode:55),
  (InstrName:'SIM';InstrOpcode:48),
  (InstrName:'CMC';InstrOpcode:63),
  (InstrName:'HLT';InstrOpcode:118),
  (InstrName:'RNZ';InstrOpcode:192),
  (InstrName:'RZ';InstrOpcode:200),
  (InstrName:'RET';InstrOpcode:201),
  (InstrName:'RNC';InstrOpcode:208),
  (InstrName:'RC';InstrOpcode:216),
  (InstrName:'RPO';InstrOpcode:224),
  (InstrName:'XTHL';InstrOpcode:227),
  (InstrName:'RPE';InstrOpcode:232),
  (InstrName:'PCHL';InstrOpcode:233),
  (InstrName:'XCHG';InstrOpcode:235),
  (InstrName:'RP';InstrOpcode:240),
  (InstrName:'DI';InstrOpcode:243),
  (InstrName:'RM';InstrOpcode:248),
  (InstrName:'SPHL';InstrOpcode:249),
  (InstrName:'EI';InstrOpcode:251)
 );

 maxSymLen=16;
 maxOpcdLen=4;

 alphaNumeric='1234567890$ABCDEFGHIJKLMNOPQRSTUVWXYZ_';
 numeric='1234567890';
 hex='0123456789ABCDEF';
 white=#9' '; { les tests utilisent l'ensemble [#9,' '] : OS2PC passe mal cette constante a un parametre chaine }

 oIllegal=0;
 oNone=1;
 oOne=2;
 oTwo=3;
 oInrDcr=4;
 oArith=5;
 oMOV=6;
 oMVI=7;
 oLXI=8;
 oInxDcx=9;
 oPushPop=10;
 oStaxLdax=11;
 oRST=12;
 oDB=13;
 oDW=14;
 oDS=15;
 oEQU=-16;
 oORG=-17;
 oEND=18;
 oLIST=-19;
 oOPT=-20;

 regs=' B C D E H L M A ';
 regVals=' 0 1 2 3 4 5 6 7 ';

 regPairs=' B D H SP BC DE HL ';
 regPairVals=' 0 1 2 3  0  1  2  ';

 pushRegs=' B D H PSW BC DE HL AF ';
 pushRegVals=' 0 1 2 3   0  1  2  3  ';

 staxRegs=' B D BC DE ';
 staxRegVals=' 0 1 0  1  ';

 SymHashSize=1024;  { listes de l'index des symboles (puissance de 2) }
 OpcdHashSize=256;  { listes de l'index des mnemoniques }

Type
 SymStr=String[maxSymLen];
 SymPtr=^SymRec;
 SymRec=Record
  name:SymStr;
  value:Integer;
  next:SymPtr;
  defined:Boolean;
  multiDef:Boolean;
  isSet:Boolean;
  equ:Boolean;
  hnext:SymPtr;      { suivant dans la liste de l'index (SymHead) }
 End;

 OpcdStr=String[maxOpcdLen];

 TBinImg=Array[0..65535]of Byte;  { image du binaire (BinOut) }

 OpcdPtr=^OpcdRec;
 OpcdRec=Record
  name:OpcdStr;
  typ:Integer;
  parm:Integer;
  next:OpcdPtr;
  hnext:OpcdPtr;     { suivant dans la liste de l'index (OpcdHead) }
 End;

Var
 symTab:SymPtr;
 opcdTab:OpcdPtr;

 locPtr:Integer;
 pass:Integer;
 errFlag:Boolean;
 errCount:Integer;

 line:String;
 listLine:String;
 listFlag:Boolean;
 listThisLine:Boolean;
 sourceEnd:Boolean;

 instr:Array[1..3] OF Integer;
 instrLen:Integer;

 bytStr:String;
 showAddr:Boolean;
 xferAddr:Integer;
 xferFound:Boolean;

 cl_SrcName,cl_ListName,cl_ObjName,cl_BinName:String;
 cl_Err:Boolean;

 source,_Object,listing:Text;
 Binary:File;  { File sans type (et non un alias de type) : BlockWrite, voir OpenBinOut }

 srcLineNo:LongInt;     { numero de la ligne lue dans le source }
 binStarted:Boolean;    { premier octet du binaire ecrit }
 binAddr:LongInt;       { adresse du prochain octet du binaire }
 BinImg:^TBinImg;       { image du binaire, ecrite par BinFlush }
 BinLo:LongInt;         { plus basse adresse produite }
 binA:LongInt;          { adresse passee a BinOut (voir CodeOut) }
 SymHead:Array[0..SymHashSize-1]of SymPtr;    { index des symboles }
 OpcdHead:Array[0..OpcdHashSize-1]of OpcdPtr; { index des mnemoniques }
 IsWordCh:Array[Char]of Boolean; { CPos(UpCase(c),alphaNumeric)>0 }
 MainCh:Char;
 MainI:Integer;

Function LTrim(s:String):String;
Var
 i:Integer;
Begin
 i:=1;
 While(i<=Length(s)) and ((s[i]=#9)or(s[i]=' ')) do Inc(i);
 Delete(s,1,i-1);
 LTrim:=s;
End;

Function RTrim(s:String):String;
Var
 i:Integer;
Begin
 i:=Length(s);
 While (i>0)and((s[i]=#9)or(s[i]=' '))do Dec(i);
 s[0]:=Chr(i);
 RTrim:=S;
End;

Function Trim(s:String):String;Begin
 Trim:=LTrim(RTrim(s));
End;

Function StrToUpper(s:String):String;
Var
 i:Integer;
Begin
 For i:=1 to Length(s) do If(s[i]>='a')and(s[i]<='z')Then s[i] := UpCase(s[i]);
 StrToUpper:=s;
End;

{ ---- Ajouts du portage OS2-Zero : fichiers ---- }

{ Vrai si le fichier existe (ouvert en lecture seule : le CD-ROM l'est) }
Function FileExists(Const P:String):Boolean;
Var
 F:File;
Begin
 Assign(F,P);
 FileMode:=0;
 Reset(F,1);
 If IOResult=0 Then Begin
  Close(F);
  FileExists:=True;
 End
  Else
 FileExists:=False;
 FileMode:=2;
End;

{ Nom de fichier pour le systeme hote : NUL devient /dev/null sous Unix }
Function HostName(Const S:String):String;
Var
 U:String;
 i:Integer;
Begin
 HostName:=S;
 U:=S;
 For i:=1 to Length(U)do U[i]:=UpCase(U[i]);
 {$IFDEF UNIX}
 If(U='NUL')or(U='NUL:')Then HostName:='/dev/null';
 {$ENDIF}
End;

{ Nom de fichier sans le repertoire }
Function NameOnly(Const S:String):String;
Var
 i:Integer;
Begin
 i:=Length(S);
 While(i>0)and Not(S[i]in['\','/',':'])do Dec(i);
 NameOnly:=Copy(S,i+1,255);
End;

{ Nom de fichier sans son extension (le point d'un repertoire est ignore) }
Function NoExt(Const S:String):String;
Var
 i:Integer;
Begin
 i:=Length(S);
 While(i>0)and Not(S[i]in['.','\','/',':'])do Dec(i);
 If(i>0)and(S[i]='.')Then NoExt:=Copy(S,1,i-1)
                     Else NoExt:=S;
End;

{ Emplacements essayes pour un fichier de sortie : le nom demande, puis
  le repertoire courant, puis D:\ et C:\ (source sur le CD-ROM) }
Function OutCandidate(Const S:String;k:Integer):String;Begin
 Case k of
  0:OutCandidate:=S;
  1:OutCandidate:=NameOnly(S);
  2:OutCandidate:='D:\'+NameOnly(S);
  Else OutCandidate:='C:\'+NameOnly(S);
 End;
End;

Function OutLast:Integer;Begin
 {$IFDEF UNIX}
 OutLast:=1;
 {$ELSE}
 OutLast:=3;
 {$ENDIF}
End;

Function OpenTextOut(Var F:Text;Var Name:String):Boolean;
Var
 k:Integer;
 C:String;
Begin
 OpenTextOut:=False;
 For k:=0 to OutLast do Begin
  C:=OutCandidate(Name,k);
  If(k=0)or(C<>Name)Then Begin
   Assign(F,HostName(C));
   Rewrite(F);
   If IOResult=0 Then Begin
    If k>0 Then WriteLn('Note : ',Name,' ne peut pas etre cree, ecrit dans ',C);
    Name:=C;
    OpenTextOut:=True;
    Exit;
   End;
  End;
 End;
 WriteLn('Impossible de creer ',Name);
End;

Function OpenBinOut(Var F:File;Var Name:String):Boolean;
Var
 k:Integer;
 C:String;
Begin
 OpenBinOut:=False;
 For k:=0 to OutLast do Begin
  C:=OutCandidate(Name,k);
  If(k=0)or(C<>Name)Then Begin
   Assign(F,HostName(C));
   Rewrite(F,1);
   If IOResult=0 Then Begin
    If k>0 Then WriteLn('Note : ',Name,' ne peut pas etre cree, ecrit dans ',C);
    Name:=C;
    OpenBinOut:=True;
    Exit;
   End;
  End;
 End;
 WriteLn('Impossible de creer ',Name);
End;

{ Position du caractere C dans S (0 s'il n'y est pas) : remplace
  Pos(caractere, chaine) dans tout le programme. }
Function CPos(C:Char;Const S:String):Integer;
Var
 I:Integer;
Begin
 CPos:=0;
 For I:=1 to Length(S)do If S[I]=C Then Begin
  CPos:=I;
  Exit;
 End;
End;

{ Le binaire est monte dans une image de 64 Ko (BinImg) puis ecrit par
  BinFlush de la plus basse a la plus haute adresse produite (trous a
  zero) : un ORG en arriere ne peut plus faire grossir le fichier.
  (Les variables sont declarees en tete du programme : avec OS2PC, une
  section Var placee entre deux procedures donnait de fausses valeurs.) }

Procedure BinOut(Var F:File;Var Started:Boolean;Var NextAddr:LongInt;
                 Addr:LongInt;B:Byte);Begin
 Addr:=Addr and 65535;
 If Not Started Then Begin
  Started:=True;
  If BinImg=NIL Then GetMem(BinImg,SizeOf(TBinImg));
  FillChar(BinImg^,SizeOf(TBinImg),0);
  BinLo:=Addr;
  NextAddr:=Addr+1;
 End;
 BinImg^[Addr]:=B;
 If Addr<BinLo Then BinLo:=Addr;
 If Addr+1>NextAddr Then NextAddr:=Addr+1;
End;

{ Ecrit l'image du binaire (adresses BinLo..NextAddr-1) }
Procedure BinFlush(Var F:File;Started:Boolean;NextAddr:LongInt);
Var
 A:LongInt;
 K:LongInt;
 Buf:Array[0..255]of Byte;
Begin
 If Not Started Then Exit;
 A:=BinLo;
 While A<NextAddr do Begin
  K:=0;
  While(K<256)and(A<NextAddr)do Begin
   Buf[K]:=BinImg^[A];
   Inc(K);
   Inc(A);
  End;
  BlockWrite(F,Buf,K);
 End;
End;

Function Hex2(i:Integer):String;Begin
 i:=i and 255;
 Hex2:=Copy(hex,(i shr 4)+1,1)+Copy(hex,(i and 15)+1,1);
End;

Function Hex4(i:Integer):String;Begin
 Hex4:=Hex2(i SHR 8)+Hex2(i AND 255);
End;

Procedure Error(message:String);Begin
 errFlag:=True;
 Inc(errCount);
 If pass<>1 Then Begin
  listThisLine := TRUE;
  WriteLn(listing,'*** Erreur:  ',Message,' ***');
  WriteLn(cl_SrcName,'(',srcLineNo,') : erreur : ',Message);
 End;
End;

{ numero de liste de l'index des mnemoniques }
Function OpcdHash(Var S:OpcdStr):Integer;{$IFDEF OS2PC}Register;{$ENDIF}
Var
 i,h:LongInt;
Begin
 h:=Length(S);
 For i:=1 to Length(S)do h:=(h*31+Ord(S[i]))and(OpcdHashSize-1);
 OpcdHash:=h;
End;

{ Chaque liste de l'index est, comme opcdTab, dans l'ordre inverse des
  ajouts : la recherche trouve le meme mnemonique que la liste. }
Procedure AddOpcode(name:OpcdStr;typ,parm:Integer);
Var
 p:OpcdPtr;
 h:Integer;
Begin
 New(p);
 p^.name:=name;
 p^.typ:=typ;
 p^.parm:=parm;
 p^.next:=opcdTab;
 opcdTab:=p;
 h:=OpcdHash(p^.name);
 p^.hnext:=OpcdHead[h];
 OpcdHead[h]:=p;
End;

Procedure FindOpcode(name:OpcdStr;Var typ,parm:Integer);
Var
 p:OpcdPtr;
 found:Boolean;
Begin
 found:=False;
 p:=OpcdHead[OpcdHash(name)];
 While(p<>NIL)and Not Found do Begin
  found := (p^.name = name);
  If Not Found Then p:=p^.hnext;
 End;
 If Not found Then Begin
  typ:=oIllegal;
  parm:=0;
 End
  Else
 Begin
  typ:=p^.typ;
  parm:=p^.parm;
 End;
End;

Procedure InitOpcodes;
Var
 I:Byte;
Begin
 opcdTab:=NIL;
 For I:=0 to OpcdHashSize-1 do OpcdHead[I]:=NIL;
 For I:=0 to High(Instr8080)do AddOpcode(Instr8080[I].InstrName,oNone,Instr8080[I].InstrOpcode);

 AddOpcode('ADI' ,oOne,198);
 AddOpcode('ACI' ,oOne,206);
 AddOpcode('OUT' ,oOne,211);
 AddOpcode('SUI' ,oOne,214);
 AddOpcode('IN'  ,oOne,219);
 AddOpcode('SBI' ,oOne,222);
 AddOpcode('ANI' ,oOne,230);
 AddOpcode('XRI' ,oOne,238);
 AddOpcode('ORI' ,oOne,246);
 AddOpcode('CPI' ,oOne,254);

 AddOpcode('SHLD',oTwo,34);
 AddOpcode('LHLD',oTwo,42);
 AddOpcode('STA' ,oTwo,50);
 AddOpcode('LDA' ,oTwo,58);
 AddOpcode('JNZ' ,oTwo,194);
 AddOpcode('JMP' ,oTwo,195);
 AddOpcode('CNZ' ,oTwo,196);
 AddOpcode('JZ'  ,oTwo,202);
 AddOpcode('CZ'  ,oTwo,204);
 AddOpcode('CALL',oTwo,205);
 AddOpcode('JNC' ,oTwo,210);
 AddOpcode('CNC' ,oTwo,212);
 AddOpcode('JC'  ,oTwo,218);
 AddOpcode('CC'  ,oTwo,220);
 AddOpcode('JPO' ,oTwo,226);
 AddOpcode('CPO' ,oTwo,228);
 AddOpcode('JPE' ,oTwo,234);
 AddOpcode('CPE' ,oTwo,236);
 AddOpcode('JP'  ,oTwo,242);
 AddOpcode('CP'  ,oTwo,244);
 AddOpcode('JM'  ,oTwo,250);
 AddOpcode('CM'  ,oTwo,252);

 AddOpcode('INR' ,oInrDcr,4);
 AddOpcode('DCR' ,oInrDcr,5);

 AddOpcode('ADD' ,oArith,128);
 AddOpcode('ADC' ,oArith,136);
 AddOpcode('SUB' ,oArith,144);
 AddOpcode('SBB' ,oArith,152);
 AddOpcode('ANA' ,oArith,160);
 AddOpcode('XRA' ,oArith,168);
 AddOpcode('ORA' ,oArith,176);
 AddOpcode('CMP' ,oArith,184);

 AddOpcode('MOV' ,oMOV,64);

 AddOpcode('MVI' ,oMVI,6);

 AddOpcode('LXI' ,oLXI,1);

 AddOpcode('INX' ,oInxDcx,3);
 AddOpcode('DAD' ,oInxDcx,9);
 AddOpcode('DCX' ,oInxDcx,11);

 AddOpcode('POP' ,oPushPop,193);
 AddOpcode('PUSH',oPushPop,197);

 AddOpcode('STAX',oStaxLdax,2);
 AddOpcode('LDAX',oStaxLdax,10);

 AddOpcode('RST' ,oRST,199);

 AddOpcode('DB'  ,oDB,0);
 AddOpcode('DW'  ,oDW,0);
 AddOpcode('DS'  ,oDS,0);

 AddOpcode('='   ,oEQU,0);
 AddOpcode('EQU' ,oEQU,0);
 AddOpcode('SET' ,oEQU,1);

 AddOpcode('ORG' ,oORG,0);
 AddOpcode('END' ,oEND,0);
 AddOpcode('LIST',oLIST,0);
 AddOpcode('OPT' ,oOPT,0);
End;

{ numero de liste de l'index des symboles ; les noms sont uniques
  (AddSym seulement si FindSym n'a rien trouve) }
Function SymHash(Var S:SymStr):Integer;{$IFDEF OS2PC}Register;{$ENDIF}
Var
 i,h:LongInt;
Begin
 h:=Length(S);
 For i:=1 to Length(S)do h:=(h*31+Ord(S[i]))and(SymHashSize-1);
 SymHash:=h;
End;

Function FindSym(symName:SymStr):SymPtr;
Var
 p:SymPtr;
 found:Boolean;
Begin
 found:=False;
 p:=SymHead[SymHash(symName)];
 While(p<>NIL)and Not(Found)do Begin
  found:=(p^.name=symName);
  If Not(Found)Then p:=p^.hnext;
 End;
 FindSym:=p;
End;

Function AddSym(symName:SymStr):SymPtr;
Var
 p:SymPtr;
 h:Integer;
Begin
 New(p);
 With p^ do Begin
  name:=SymName;
  value:=0;
  next:=SymTab;
  defined:=False;
  multiDef:=False;
  isSet:=False;
  equ:=False;
 End;
 symTab:=p;
 h:=SymHash(symName);
 p^.hnext:=SymHead[h];
 SymHead[h]:=p;
 AddSym:=p;
End;

Function RefSym(symName:SymStr):Integer;
Var
 p:SymPtr;
Begin
 p:=FindSym(symName);
 If p=NIL Then p:=AddSym(symName);
 If Not p^.defined Then Error('Symbole "' + symName + '" indefini');
 RefSym := p^.value;
End;

Procedure DefSym(symName:SymStr; val:Integer;setSym,equSym:Boolean);
Var
 p:SymPtr;
Begin
 If Length(symName)<>0 Then Begin
  p:=FindSym(symName);
  If p=NIL Then p:=AddSym(symName);
  If(Not p^.defined)or(p^.isSet and setSym)Then Begin
   p^.value:=val;
   p^.defined:=True;
   p^.isSet:=setSym;
   p^.equ:=equSym;
  End
   Else
  If p^.value<>val Then Begin
   p^.multiDef:=True;
   Error('Multiple symbole "' + symName + '" defini');
  End;
 End;
End;

{ Mot suivant de line, retire de line. Les bornes du mot sont cherchees
  dans la ligne, puis le mot et le reste sont copies une seule fois :
  meme resultat que Trim suivi d'un Delete et d'une concatenation par
  caractere (mot de caracteres IsWordCh mis en majuscules par UpCase,
  sinon un seul caractere tel quel). }
Function GetWord:String;
Var
 word:String;
 i,j,k:Integer;
Begin
 j:=Length(line);
 While(j>0)and((line[j]=#9)or(line[j]=' '))do Dec(j);
 i:=1;
 While(i<=j)and((line[i]=#9)or(line[i]=' '))do Inc(i);
 If(i>j)or(line[i]=#12)or(line[i]=';')Then Begin
  line:='';
  GetWord:='';
  Exit;
 End;
 k:=i+1;
 If Not IsWordCh[line[i]]Then word:=Copy(line,i,1)
  Else
 Begin
  While(k<=j)and IsWordCh[line[k]]do Inc(k);
  word:=Copy(line,i,k-i);
  For i:=1 to Length(word)do word[i]:=UpCase(word[i]);
 End;
 line:=Copy(line,k,j-k+1);
 GetWord:=word;
End;

Procedure Expect(expected:String);Begin
 If GetWord<>expected Then Error('"' + expected + '" attendu');
End;

Function EvalOct(octStr:String):Integer;
Var
 octVal:Integer;
 evalErr:Boolean;
 i,n:Integer;
Begin
 evalErr:=False;
 octVal:=0;
 For i:=1 to Length(octStr) do Begin
  n:=CPos(octStr[i],'01234567');
  If n=0 Then evalErr:=True
         Else octVal:=octVal*8+n-1;
 End;
 If evalErr Then Begin
  octVal := 0;
  Error('Nombre octal invalide');
 End;
 EvalOct:=octVal;
End;

Function EvalDec(decStr:String):Integer;
Var
 decVal:Integer;
 evalErr:Boolean;
 i,n:Integer;
Begin
 evalErr:=False;
 decVal:=0;
 For i:=1 to Length(decStr) do Begin
  n:=CPos(decStr[i],'0123456789');
  If n=0 Then evalErr:=True
         Else decVal:=decVal*10+n-1;
 End;
 If evalErr Then Begin
  decVal:=0;
  Error('Nombre decimal invalide');
 End;
 EvalDec:=decVal;
End;

Function EvalHex(hexStr:String):Integer;
Var
 hexVal:Integer;
 evalErr:Boolean;
 i,n:Integer;
Begin
 evalErr:=False;
 hexVal:=0;
 For i:=1 to Length(hexStr) do Begin
  n:=CPos(Upcase(hexStr[i]),'0123456789ABCDEF');
  If n=0 Then evalErr:=True
         Else hexVal:=hexVal*16+n-1;
 End;
 If evalErr Then Begin
  hexVal:=0;
  Error('Nombre hexadecimal invalide');
 End;
 EvalHex:=hexVal;
End;

Function Eval:Integer; Forward;

Function Factor:Integer;
Var
 word:String;
 val:Integer;
Begin
 word:=GetWord;
 If pos('0X',word)=1 Then Begin
  Delete(word,1,2);
  If Word=''Then Word:='0';
  Word:=Word+'H';
 End;
 val :=0;
 If Length(word)=0 Then Error('Operande attendu') Else
 If(Word='.')or(Word='*')Then val:=locPtr Else
 If word='-'Then val:=-Factor Else
 If word='+'Then val:=Factor Else
 If word='~'Then val:=-Factor-1 Else
 If word='('Then Begin
  val:=Eval;
  Expect(')');
 End
  Else
 If word=''''Then Begin
  If Length(line)=0 Then Error('Operande attendu')
   Else
  Begin
   val:=Ord(line[1]);
   Delete(line,1,1);
   Expect('''');
  End;
 End
  Else
 If(word[1]>='0')and(word[1]<='9')Then Begin
  Case word[Length(word)] Of
   'O': val:=EvalOct(Copy(word,1,Length(word)-1));
   'D': val:=EvalDec(Copy(word,1,Length(word)-1));
   'H': val:=EvalHex(Copy(word,1,Length(word)-1));
   Else val:=EvalDec(word);
  End;
 End
  Else
 val:=RefSym(word);
 Factor:=val;
End;

Function Term:Integer;
Var
 word:String;
 val:Integer;
 oldLine:String;
Begin
 val:=Factor;
 oldLine:=Line;
 word:=GetWord;
 While(word='*')or(word='/')or(word='%')or(word='&')do Begin
  Case word[1]of
   '*':val:=val*Factor;
   '/':val:=val div Factor;
   '%':val:=val mod Factor;
   '&':val:=(val shr 8) and Factor;
  End;
  oldLine:=Line;
  word:=GetWord;
 End;
 line:=oldLine;
 Term:=val;
End;

Function Eval:Integer;
Var
 word:String;
 val:Integer;
 oldLine:String;
Begin
 val:=Term;
 oldLine:=line;
 word:=GetWord;
 While(word='+')or(word='-')do Begin
  Case word[1]of
   '+':val:=val+Term;
   '-':val:=val-Term;
  End;
  oldLine:=line;
  word:=GetWord;
 End;
 line:=oldLine;
 Eval:=val;
End;

Function EvalByte:Integer;
Var
 val:Integer;
Begin
 val:=Eval;
 IF(val<-128)or(val>255)Then Error('Octet en dehors de l''intervalle');
 EvalByte:=val and 255;
End;

Function FindReg(regName,regList,valList:String):Integer;
Var
 p,reg,code:Integer;
Begin
 p:=Pos(' '+Trim(regName)+' ',regList);
 If p=0 Then Begin
  reg:=0;
  Error('Registre illegale "'+Trim(RegName)+'"');
 End
  Else
 Val(Copy(valList,p,2),reg,code);
 FindReg:=reg;
End;

Procedure CodeOut(addr,_byte:Integer);{$IFDEF OS2PC}Register;{$ENDIF}Begin
 If pass=2 Then Begin
  WriteLn(_Object,Hex2(_byte));
  binA:=addr;
  BinOut(Binary,binStarted,binAddr,binA,Byte(_byte));
 End;
End;

Procedure CodeOrg(addr:Integer);{$IFDEF OS2PC}Register;{$ENDIF}Begin
 locPtr := addr;
 If pass=2 Then WriteLn(_Object,':',Hex4(addr));
End;

Procedure CodeEnd;Begin
 If(pass=2)and xferFound Then WriteLn(_Object,'$',Hex4(xferAddr));
End;

Procedure CodeXfer(addr:Integer);{$IFDEF OS2PC}Register;{$ENDIF}Begin
 xferAddr:=addr;
 xferFound:=True;
End;

Procedure DoOpcode(typ,parm:Integer);
Var
 val:Integer;
 reg1:Integer;
 reg2:Integer;
 word:String;
 oldLine:String;
Begin
 Case typ of
  oNone:Begin
   instr[1]:=parm;
   instrLen:=1;
  End;
  oOne:Begin
   instr[1]:=parm;
   instr[2]:=EvalByte;
   instrLen:=2;
  End;
  oTwo:Begin
   val:=Eval;
   instr[1]:=parm;
   instr[2]:=val and 255;
   instr[3]:=val shr 8;
   instrLen:=3;
  End;
  oInrDcr:Begin
   reg1:=FindReg(GetWord,regs,regVals);
   instr[1]:=parm+reg1*8;
   instrLen:=1;
  End;
  oArith:Begin
   reg1:=FindReg(GetWord,regs,regVals);
   instr[1]:=parm+reg1;
   instrLen:=1;
  End;
  oMOV:Begin
   reg1:=FindReg(GetWord,regs,regVals);
   Expect(',');
   reg2:=FindReg(GetWord,regs,regVals);
   instr[1]:=parm+reg1*8+reg2;
   instrLen:=1;
  End;
  oMVI:Begin
   reg1:=FindReg(GetWord,regs,regVals);
   Expect(',');
   instr[1]:=parm+reg1*8;
   instr[2]:=EvalByte;
   instrLen:=2;
  End;
  oLXI:Begin
   reg1:=FindReg(GetWord,regPairs,regPairVals);
   Expect(',');
   val:=Eval;
   instr[1]:=parm+reg1*16;
   instr[2]:=val and 255;
   instr[3]:=val shr 8;
   instrLen:=3;
  End;
  oInxDcx:Begin
   reg1:=FindReg(GetWord,regPairs,regPairVals);
   instr[1]:=parm+reg1*16;
   instrLen:=1;
  End;
  oPushPop:Begin
   reg1:=FindReg(GetWord,pushRegs,pushRegVals);
   instr[1]:=parm+reg1*16;
   instrLen:=1;
  End;
  oStaxLdax:Begin
   reg1:=FindReg(GetWord,staxRegs,staxRegVals);
   instr[1]:=parm+reg1*16;
   instrLen:=1;
  End;
  oRST:Begin
   val:=Eval;
   Case val of
    0,1,2,3,4,5,6,7:val:=val*8;
    8,16,24,32,40,48,56:;
    Else Begin
     Error('Nombre de redemarrage illegale');
     val:=0;
    End;
   End;
   instr[1]:=parm+val;
   instrLen:=1;
  End;
  oDB:Begin
   bytStr:='';
   oldLine:=line;
   word:=GetWord;
   If(word='')or(word=';')Then Error('Operande attendu');
   While(word<>'')and(word<>';')do Begin
    If word=''''Then While word=''''do Begin
     val:=Pos('''',line);
     If val=0 Then Begin
      bytStr:=bytStr+line;
      line:='';
      word:='';
     End
      Else
     Begin
      bytStr:=bytStr+Copy(line,1,val-1);
      Delete(line,1,val);
      oldLine:=line;
      word:=GetWord;
      If word=''''Then bytStr:=bytStr+''''
                  Else line:=oldLine;
     End;
    End
     Else
    Begin
     line:=oldLine;
     bytStr:=bytStr+Chr(EvalByte);
    End;
    word:=GetWord;
    oldLine:=line;
    If word=','Then Begin
     word:=GetWord;
     If(word='')or(word=';')Then Error('Operande attendu');
    End;
   End;
   instrLen:=-Length(bytStr);
  End;
  oDW:Begin
   bytStr:='';
   oldLine:=line;
   word:=GetWord;
   If(word='')or(word=';')Then Error('Operande attendu');
   While(word<>'')and(word<>';')do Begin
    line:=oldLine;
    val:=Eval;
    bytStr:=bytStr+Chr(val and 255)+Chr((val shr 8)and 255);
    word:=GetWord;
    oldLine:=line;
    If word=','Then Begin
     word:=GetWord;
     If(word='')or(word=';')Then Error('Operande attendu');
    End;
   End;
   instrLen:=-Length(bytStr);
  End;
  oDS:Begin
   val:=Eval;
   If pass=2 Then Begin
    showAddr:=False;
    Delete(listLine,1,13);
    listLine:=Hex4(locPtr)+':  ('+Hex4(val)+')'+listLine;
   End;
   val:=val+locPtr;
   CodeOrg(val);
  End;
  oEND:Begin
   oldLine:=line;
   If Length(GetWord)<>0 Then Begin
    line:=oldLine;
    val:=Eval;
    CodeXfer(val);
    listLine:=Copy(listLine,1,7)+'('+Hex4(val)+')'+Copy(listLine,14,255);
   End;
   sourceEnd:=True;
  End;
  Else Error('Opcode inconnu');
 End;
End;

Procedure DoLabelOp(typ,parm:Integer;labl:SymStr);
Var
 val:Integer;
 word:String;
Begin
 Case typ of
  oEQU:Begin
   If Length(labl)=0 Then Error('Etiquette attendu')
    Else
   Begin
    val:=Eval;
    listLine:=Copy(listLine,1,6)+'= '+Hex4(val)+Copy(listLine,13,255);
    DefSym(labl,val,parm=1,parm=0);
   End;
  End;
  oORG:Begin
   CodeOrg(Eval);
   DefSym(labl,locPtr,False,False);
   showAddr:=True;
  End;
  oLIST:Begin
   listThisLine:=True;
   If Length(labl)<>0 Then Error('Etiquette non autorise');
   word:=GetWord;
   If word='ON'Then listFlag:=True Else
   If word='OFF'Then listFlag:=False
                Else Error('Operande illegale');
  End;
  oOPT:Begin
   listThisLine:=True;
   If Length(labl)<>0 Then Error('Etiquette non autorise');
   word:=GetWord;
   If word='LIST'Then listFlag:=True Else
   If word='NOLIST'Then listFlag:=False
                   Else Error('Option illegale');
  End;
  Else Error('Opcode inconnu');
 End;
End;

Procedure ListOut;
Var
 i:Integer;
Begin
 If Trim(listLine)=#12 Then WriteLn(listing,#12) Else
 If Trim(listLine)=''Then WriteLn(listing)
  Else
 Begin
  i:=Length(listLine);
  While(i>0)and(listLine[i]=' ')do Dec(i);
  listLine[0]:=Chr(i);
  WriteLn(listing,listLine);
  If errFlag and cl_Err Then WriteLn(listLine);
 End;
End;

Procedure DoPass;
Var
 labl:SymStr;
 opcode:OpcdStr;
 typ:Integer;
 parm:Integer;
 i:Integer;
 word:String;
Begin
 Assign(source,cl_SrcName);
 FileMode:=0;
 Reset(source);
 FileMode:=2;
 srcLineNo:=0;
 binStarted:=False;
 binAddr:=0;
 sourceEnd:=False;
 WriteLn('Passage ',pass);
 CodeOrg(0);
 errCount:=0;
 listFlag:=True;
 While(Not Eof(source))and(Not SourceEnd)do Begin
  ReadLn(source,line);
  Inc(srcLineNo);
  errFlag:=False;
  instrLen:=0;
  showAddr:=False;
  listThisLine:=ListFlag;
  listLine:='                ';
  If Pass=2 Then listLine:=Copy(listLine,1,16)+line;
  labl:='';
  If(Length(line)>0)and(Not((line[1]=#9)or(line[1]=' ')))Then Begin
   labl:=GetWord;
   showAddr:=(Length(labl)<>0);
   If(Length(line)>0)and(line[1]=':')Then Delete(line,1,1);
  End;
  opcode:=GetWord;
  If Length(opcode)=0 Then Begin
   typ:=0;
   DefSym(labl,locPtr,False,False);
  End
   Else
  Begin
   FindOpcode(opcode,typ,parm);
   If typ=oIllegal Then Error('Opcode illegale "'+Trim(opcode)+'"') Else
   If typ<0 Then Begin
    showAddr:=False;
    DoLabelOp(typ,parm,labl);
   End
    Else
   Begin
    showAddr:=True;
    DefSym(labl,locPtr,False,False);
    DoOpcode(typ,parm);
   End;
   If(typ<>oIllegal)and(Length(GetWord)>0)Then Error('Trop d''operandes');
  End;
  If Pass=2 Then Begin
   If ShowAddr Then listLine:=Hex4(locPtr)+':'+Copy(listLine,6,255);
   If instrLen>0 Then For i:=1 to instrLen do Begin
    word:=Hex2(instr[i]);
    listLine[i*3+4]:=word[1];
    listLine[i*3+5]:=word[2];
    CodeOut(locPtr+i-1,instr[I]);
   End
    Else
   For i:=1 to -instrLen do Begin
    If I<=3 Then Begin
     word:=Hex2(Ord(bytStr[i]));
     listLine[i*3+4]:=word[1];
     listLine[i*3+5]:=word[2];
    End;
    CodeOut(locPtr+i-1,Ord(bytStr[i]));
   End;
   If listThisLine Then ListOut;
  End;
  locPtr:=locPtr+Abs(instrLen);
 End;
 If Pass=2 Then CodeEnd;
 If Pass=2 Then While Not Eof(source)do Begin
  ReadLn(source,line);
  Inc(srcLineNo);
  listThisLine:=listFlag;
  listLine:='                '+line;
  If Length(line)>0 Then If (line[1]=#9)or(line[1]=' ') Then Begin
   word:=GetWord;
   If Length(word)<>0 Then Begin
    If word='LIST'Then Begin
     listThisLine:=True;
     word:=GetWord;
     If word='ON'Then listFlag:=True Else
     If word='OFF'Then listFlag:=False
                  Else listThisLine:=listFlag;
    End
     Else
    If word='OPT'Then Begin
     listThisLine:=True;
     word:=GetWord;
     If word='LIST'Then listFlag:=True Else
     If word='NOLIST'Then listFlag:=False
                     Else listThisLine:=listFlag;
    End;
   End;
  End;
  If listThisLine Then ListOut;
 End;
 Close(source);
End;

{ Tri de la liste symTab par nom croissant : tri par fusion (n log n)
  qui refait les liens next. Les noms etant uniques, l'ordre obtenu est
  celui du tri par selection d'origine. }
Function MergeSym(a,b:SymPtr):SymPtr;
Var
 head,tail:SymPtr;
Begin
 head:=NIL;
 tail:=NIL;
 While(a<>NIL)and(b<>NIL)do Begin
  If b^.name<a^.name Then Begin
   If tail=NIL Then head:=b Else tail^.next:=b;
   tail:=b;
   b:=b^.next;
  End
   Else
  Begin
   If tail=NIL Then head:=a Else tail^.next:=a;
   tail:=a;
   a:=a^.next;
  End;
 End;
 If a=NIL Then a:=b;
 If tail=NIL Then head:=a Else tail^.next:=a;
 MergeSym:=head;
End;

Function SortSymList(p:SymPtr;n:LongInt):SymPtr;
Var
 q,r:SymPtr;
 i,h:LongInt;
Begin
 If n<=1 Then Begin
  If p<>NIL Then p^.next:=NIL;
  SortSymList:=p;
  Exit;
 End;
 h:=n div 2;
 q:=p;
 For i:=2 to h do q:=q^.next;
 r:=q^.next;
 q^.next:=NIL;
 SortSymList:=MergeSym(SortSymList(p,h),SortSymList(r,n-h));
End;

Procedure SortSymTab;
Var
 p:SymPtr;
 n:LongInt;
Begin
 n:=0;
 p:=symTab;
 While p<>NIL do Begin
  Inc(n);
  p:=p^.next;
 End;
 symTab:=SortSymList(symTab,n);
End;

Procedure DumpSym(p:SymPtr);Begin
 Write(listing,p^.name:maxSymLen,' ',Hex4(p^.value));
 If Not p^.defined Then Write(listing,' U');
 If p^.multiDef Then Write(listing,' M');
 If p^.isSet Then Write(listing,' S');
 If p^.equ Then Write(listing,' E');
 WriteLn(listing);
End;

Procedure DumpSymTab;
Var
 p:SymPtr;
Begin
 SortSymTab;
 p:=symTab;
 While(p<>NIL)do Begin
  DumpSym(p);
  p:=p^.next;
 End;
End;

Function GetOption(Var optStr:String):String;
Var
 option:String[80];
 p:Integer;
Begin
 optStr:=Trim(optStr);
 p:=Pos(' ',optStr);
 If p=0 Then Begin
  option:=optStr;
  optStr:='';
 End
  Else
 Begin
  option:=Copy(optStr,1,p-1);
  optStr:=Copy(optStr,p+1,255);
 End;
 optStr:=Trim(optStr);
 GetOption:=option;
End;

Function GetOptions(Var cl_SrcName, cl_ListName,cl_ObjName,cl_BinName:String;
                    Var cl_Err:Boolean):Boolean;
Var
 s:String;
 len:Integer;
 optStr:String;
 option:String;
 optParm:String;
 prefix:String;
 p:Integer;
 err:Integer;
 optErr:Boolean;
 i:Integer;
Begin
 cl_SrcName:='';
 cl_ListName:='NUL';
 cl_ObjName:='NUL';
 cl_BinName:='';
 prefix:='';
 cl_Err:=False;
 optErr:=False;
 optStr:=ParamStr(1);
 For i:=2 to ParamCount do optStr:=optStr+' '+ParamStr(i);
 option:=GetOption(optStr);
 While Length(option)<>0 do Begin
  optParm:='';
  p:=Pos('=',option);
  If p>0 Then Begin
   optParm:=Copy(option,p+1,255);
   option:=Copy(option,1,p-1);
  End;
  If Copy(option,1,1)='-'Then option:=StrToUpper(option);
  If option='-B'Then cl_BinName:=optParm Else
  If option='-L'Then cl_ListName:=optParm Else
  If option='-O'Then cl_ObjName :=optParm Else
  If option='-E'Then cl_Err:=True Else
  If option='?'Then optErr:=True
   Else
  Begin
   If(Copy(option,1,1)='-')or(Length(cl_SrcName)<>0)or(Length(optParm)<>0)Then Begin
    optErr:=TRUE;
    WriteLn('Option de ligne de commande illegale: ',option);
   End
    Else
   Begin
    cl_SrcName:=option;
    If NoExt(cl_SrcName)=cl_SrcName Then cl_SrcName:=cl_SrcName+'.ASM';
    prefix:=NoExt(option);
   End;
  End;
  option := GetOption(optStr);
 End;
 If cl_SrcName=''Then Begin
  optErr:=True;
  WriteLn('Fichier source non specifie')
 End;
 If cl_ListName=''Then cl_ListName:=prefix+'.LIS';
 If cl_ObjName=''Then cl_ObjName:=prefix+'.DAT';
 If cl_BinName=''Then cl_BinName:=prefix+'.BIN';
 If Copy(cl_ListName,1,1)='.'Then cl_ListName:=prefix+cl_ListName;
 If Copy(cl_ObjName ,1,1)='.'Then cl_ObjName:=prefix+cl_ObjName;
 If Copy(cl_BinName,1,1)='.'Then cl_BinName:=prefix+cl_BinName;
 GetOptions := optErr;
End;

Procedure Help;Begin
  WriteLn;
  WriteLn('ASM8080 : Cette commande permet de compiler un code source assembleur 8080.');
  WriteLn;
  WriteLn('Syntaxe : ASM8080 [options] src [options]');
  WriteLn;
  WriteLn('    -E  Affiche les erreurs a l''ecran');
  WriteLn('    -L  Fabrique un fichier de liste src.LIS');
  WriteLn('    -L=name');
  WriteLn('    -O  Fabrique un fichier objet de src.OBJ');
  WriteLn('    -O=name');
  WriteLn('    -B  Fabrique un fichier binaire de src.BIN');
  WriteLn('    -B=nom');
  WriteLn;
  WriteLn('Erreurs : FICHIER(ligne) : erreur : texte ; code de retour 0 (succes),');
  WriteLn('1 (erreurs d''assemblage) ou 2 (ligne de commande, fichier).');
End;

BEGIN
 BinImg:=NIL;
 For MainCh:=#0 to #255 do IsWordCh[MainCh]:=CPos(UpCase(MainCh),alphaNumeric)>0;
 For MainI:=0 to SymHashSize-1 do SymHead[MainI]:=NIL;
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 If(ParamCount=0)or(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')Then Begin
  Help;
  Halt(0);
 End;
 If GetOptions(cl_SrcName,cl_ListName,cl_ObjName,cl_BinName,cl_Err)Then Begin
  Help;
  Halt(2);
 End;
 If Not FileExists(cl_SrcName)Then Begin
  WriteLn('Fichier source introuvable : ',cl_SrcName);
  Halt(2);
 End;
 If Not OpenTextOut(listing,cl_ListName)Then Halt(2);
 If Not OpenTextOut(_Object,cl_ObjName)Then Halt(2);
 If Not OpenBinOut(Binary,cl_BinName)Then Halt(2);
 symTab:=NIL;
 xferAddr:=0;
 xferFound:=False;
 InitOpcodes;
 pass:=1;
 DoPass;
 pass:=2;
 DoPass;
 WriteLn(listing);
 WriteLn(listing,errCount:5,' Erreur total(s)');
 WriteLn(listing);
 WriteLn;
 WriteLn(errCount:5,' Erreur total(s)');
 DumpSymTab;
 Close(listing);
 Close(_Object);
 BinFlush(Binary,binStarted,binAddr);
 Close(Binary);
 If errCount<>0 Then Halt(1);
END.

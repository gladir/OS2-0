{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: ASM430 - assembleur Texas Instruments MSP430 a deux passes,
                porte de ASM430.PAS du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  ASM430.PAS - Assembleur MSP430 (Texas Instruments)
  ================================================================

  Assembleur a deux passes pour le microcontroleur 16 bits MSP430,
  venu du depot DEV-COOLS (ASM430.PAS, licence MIT) et porte pour
  OS2-Zero. C'est une commande en mode texte (fenetre OS/2 ou
  CMD.EXE) ; Assembler Developer (dossier Developer Kit) s'en sert
  pour assembler les sources MSP430.

  Syntaxe : ASM430 source[.ASM] [-B=sortie.BIN] [-L=listing.LIS] [-E]

    -B=nom    nom du binaire (par defaut source.BIN)
    -L=nom    nom du listing (par defaut source.LIS)
    -E        accepte pour compatibilite (les erreurs sont toujours
              affichees depuis le portage)
    /?        aide

  Source : une instruction par ligne, etiquette en colonne 1 (le
  deux-points est facultatif), mnemonique (suffixe .B ou .W),
  operandes, commentaire apres ';'. Instructions : les 27 du jeu de
  base (MOV ADD ADDC SUBC SUB CMP DADD BIT BIC BIS XOR AND, RRC SWPB
  RRA SXT PUSH CALL RETI, JNE/JNZ JEQ/JZ JNC/JLO JC/JHS JN JGE JL JMP)
  et les instructions emulees (NOP RET POP BR CLR INC INCD DEC DECD
  TST ADC SBC INV RLA RLC CLRC SETC CLRZ SETZ CLRN SETN DINT EINT).
  Modes d'adressage : Rn, x(Rn), symbole (relatif au PC), &absolu,
  @Rn, @Rn+, #immediat. Directives : ORG, EQU, DB/BYTE, DW/WORD,
  DS/BSS, END. Nombres : 123, $7F, 0x7F, 'A' ; $ seul = adresse
  courante (JMP $ boucle sur place).

  Fichiers produits :
    - source.BIN : image binaire brute, du premier octet produit au
      dernier ; un trou laisse par ORG est rempli de zeros (une ORG
      vers l'arriere est une erreur). Un programme qui commence en
      $F800 et pose son vecteur de reset en $FFFE donne une image
      de 2048 octets qui couvre $F800-$FFFF ;
    - source.LIS : listing (ligne, adresse, octets, source), les
      erreurs (***** Ligne n : texte) et leur nombre.

  Messages d'erreur (sur la sortie standard, au second passage) :

    FICHIER(ligne) : erreur : texte

  ex. 430HELLO.S43(9) : erreur : instruction inconnue: MOVX. Code de
  retour : 0 sans erreur, 1 s'il y a des erreurs d'assemblage, 2 si
  la ligne de commande est fausse ou si un fichier ne peut pas etre
  ouvert ou cree.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 : les fichiers produits sont identiques
      octet pour octet sous OS2-Zero et sous Linux ;
    - les erreurs sont toujours affichees (l'original ne les ecrivait
      sur l'ecran qu'avec -E) sous la forme FICHIER(ligne), et une
      ligne de bilan termine l'assemblage ;
    - les erreurs ne sont comptees qu'au second passage (l'original
      comptait deux fois une erreur vue aux deux passages, et ne
      montrait jamais un symbole defini deux fois : il est maintenant
      signale, au second passage, sur la ligne de la redefinition) ;
    - source absent : message et code de retour 2 (l'original
      s'arretait sur une erreur d'execution) ;
    - si un fichier de sortie ne peut pas etre cree (source sur le
      CD-ROM, en lecture seule), il est ecrit dans le repertoire
      courant, puis en D:\ ou C:\ ; le nom choisi est affiche ;
    - le ';' et la ',' dans une chaine entre apostrophes ne coupent
      plus la ligne (DB 'Bonjour, monde !',13,10,0) ;
    - le prefixe des sorties est le nom du source sans son extension
      (un point dans un nom de repertoire ne trompe plus) ;
    - un mot inconnu en retrait (pas en colonne 1) et non suivi de EQU
      est signale comme instruction inconnue (l'original le prenait
      pour une etiquette sans deux-points et se plaignait des
      operandes) ; une etiquette sans deux-points commence donc en
      colonne 1.

  Optimisations d'OS2PC (demande 347) : directive OPTIMIZATION
  REGVAR,PEEPHOLE (sous IFDEF OS2PC : Free Pascal ne la voit pas) et
  petites routines marquees Register (EmitByte, EmitWord, BinPut,
  PosOut ; aussi sous IFDEF OS2PC). Au meme resultat octet pour octet :
    - le binaire passe par un tampon de 4 Ko ecrit par BlockWrite
      (avant : un Write, donc un appel au systeme, par octet) ;
    - la table des symboles a un index de hachage (1024 listes, dans
      l'ordre des numeros : le meme symbole est trouve) au lieu d'une
      recherche lineaire avec Upper a chaque essai ;
    - DoubleOpcode, JumpOpcode et SingleOpcode recoivent un mnemonique
      deja en majuscules (plus de Upper a chaque appel) ;
    - plus d'ensembles ecrits dans le code ('In [...]', reconstruits a
      chaque evaluation par OS2PC) dans les boucles des chaines.

  Convention d'execution dans Assembler Developer (simulateur MSP430) :
  le binaire est charge a l'adresse de son premier octet (65536 moins
  la taille du fichier quand le programme se termine par son vecteur
  de reset en $FFFE, comme les exemples) ; l'execution commence au
  vecteur de reset ($FFFE). Un octet ecrit a l'adresse $00FF (port de
  sortie simule : MOV.B R12,&$00FF) est affiche comme un caractere.
  Fin du programme : BIS #$0010,SR (CPUOFF, mode basse consommation)
  ou une boucle JMP $. Exemples : C:\ASMDEV\430*.S43.
  ================================================================ }

Program ASM430;

{$A-}
{$R-,S-,I-}
{$Q-}
{$IFDEF OS2PC}
{ demande 347 : variables en registres (ESI, EDI, EBX) et optimisations
  a lucarne d'OS2PC }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Const
 MaxSymbols=1000;
 MaxLineBytes=64;
 SymHashSize=1024;     { listes de l'index des symboles (puissance de 2) }
 BinBufSize=4096;      { tampon du fichier binaire }

Type
 TSymbol=Record
  Name:String[31];
  Value:LongInt;
  Defined:Boolean;
  DefLine:Integer;     { ligne de la definition (passe 1) }
 End;
 TOperand=Record
  Reg,Mode:Byte;
  HasExt,Relative:Boolean;
  ExtValue:LongInt
 End;

Var
 Symbols:Array[1..MaxSymbols]Of TSymbol;
 SymbolCount:Integer;
 Source,Listing:Text;
 Binary:File;          { sans type : ecrit par BlockWrite (BinPut, BinFlushBuf) }
 SourceName,ListName,BinName:String;
 Pass,LineNumber,ErrorCount:Integer;
 PC:LongInt;
 LineBytes:Array[0..MaxLineBytes-1]Of Byte;
 LineByteCount:Integer;
 BinStarted:Boolean;
 BinAddress,BinSize:LongInt;
 ShowErrors,StopAssembly:Boolean;
 SymHead,SymTail:Array[0..SymHashSize-1]Of Integer; { index des symboles }
 SymNext:Array[1..MaxSymbols]Of Integer;
 BinBuf:Array[0..BinBufSize-1]Of Byte;
 BinBufN:Integer;

Function Upper(Const S:String):String;
Var
 R:String;
 I:Integer;
Begin
 R:=S;
 For I:=1To Length(R)Do R[I]:=UpCase(R[I]);Upper:=R
End;

Function LTrim(Const S:String):String;
Var
 I:Integer;
Begin
 I:=1;
 While(I<=Length(S))And((S[I]=' ')Or(S[I]=#9))Do Inc(I);LTrim:=Copy(S,I,255)
End;

Function RTrim(Const S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)And((S[I]=' ')Or(S[I]=#9)Or(S[I]=#13)Or(S[I]=#10))Do Dec(I);RTrim:=Copy(S,1,I)
End;

Function Trim(Const S:String):String;Begin
 Trim:=LTrim(RTrim(S))
End;

Function Hex4(V:Word):String;
Const
 H:String[16]='0123456789ABCDEF';
Begin
 Hex4:=H[((V Shr 12)And 15)+1]+H[((V Shr 8)And 15)+1]+H[((V Shr 4)And 15)+1]+H[(V And 15)+
 1]
End;

Function Hex2(V:Byte):String;
Const
 H:String[16]='0123456789ABCDEF';
Begin
 Hex2:=H[(V Shr 4)+1]+H[(V And 15)+1]
End;

{ nom du fichier sans son extension (le point d'un repertoire est ignore) }
Function BaseName(Const S:String):String;
Var
 I,D:Integer;
Begin
 D:=0;
 For I:=1To Length(S)Do If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then D:=0
  Else If S[I]='.'Then D:=I;
 If D=0Then D:=Length(S)+1;BaseName:=Copy(S,1,D-1)
End;

{ nom du fichier sans son repertoire }
Function NameOnly(Const S:String):String;
Var
 I,P:Integer;
Begin
 P:=0;
 For I:=1To Length(S)Do If(S[I]='\')Or(S[I]='/')Or(S[I]=':')Then P:=I;
 NameOnly:=Copy(S,P+1,255)
End;

{ suffixe .B / .W d'un mnemonique }
Function HasSuffix(Const Op,Suf:String):Boolean;Begin
 HasSuffix:=(Length(Op)>=2)And(Copy(Op,Length(Op)-1,2)=Suf)
End;

{ position du premier caractere C hors d'une chaine entre apostrophes }
Function PosOut(C:Char;Var S:String):Integer;{$IFDEF OS2PC}Register;{$ENDIF}
Var
 I:Integer;
 Q:Boolean;
Begin
 Q:=False;PosOut:=0;
 For I:=1To Length(S)Do Begin
  If S[I]=''''Then Q:=Not Q
  Else If(S[I]=C)And Not Q Then Begin
   PosOut:=I;Exit
  End
 End
End;

Function IsIdentChar(C:Char):Boolean;Begin
 IsIdentChar:=C In['A'..'Z','a'..'z','0'..'9','_','.','$']
End;

Procedure Error(Const S:String);Begin
 If Pass=2Then Begin
  Inc(ErrorCount);
  WriteLn(Listing,'***** Ligne ',LineNumber,': ',S);
  WriteLn(SourceName,'(',LineNumber,') : erreur : ',S)
 End
End;

{ numero de liste de l'index des symboles (nom deja en majuscules) }
Function SymHash(Const U:String):Integer;
Var
 I,H:LongInt;
Begin
 H:=Length(U);
 For I:=1To Length(U)Do H:=(H*31+Ord(U[I]))And(SymHashSize-1);
 SymHash:=H
End;

{ Chaque liste de l'index garde ses symboles dans l'ordre des numeros :
  le premier trouve est celui de plus petit numero, comme la recherche
  lineaire d'origine. Un nom de plus de 31 caracteres n'est egal a aucun
  nom range (String[31]). }
Function FindSymbol(Const Name:String):Integer;
Var
 I:Integer;
 U:String;
Begin
 U:=Upper(Name);FindSymbol:=0;If Length(U)>31Then Exit;
 I:=SymHead[SymHash(U)];
 While I<>0Do Begin
  If Symbols[I].Name=U Then Begin
   FindSymbol:=I;Exit
  End;I:=SymNext[I]
 End
End;

{ ajoute le symbole I (nom deja range) au bout de sa liste }
Procedure SymLink(I:Integer);
Var
 H:Integer;
Begin
 H:=SymHash(Symbols[I].Name);SymNext[I]:=0;
 If SymHead[H]=0Then SymHead[H]:=I Else SymNext[SymTail[H]]:=I;SymTail[H]:=I
End;

Procedure DefineSymbol(Const Name:String;Value:LongInt);
Var
 I:Integer;
 U:String;
Begin
 U:=Upper(Name);I:=FindSymbol(U);
 If I=0Then Begin
  If SymbolCount=MaxSymbols Then Begin
   Error('table des symboles pleine');Exit
  End;Inc(SymbolCount);I:=SymbolCount;Symbols[I].Name:=U;Symbols[I].Defined:=False;
  Symbols[I].DefLine:=0;SymLink(I)
 End;
 If Symbols[I].Defined And(Symbols[I].DefLine<>LineNumber)Then Begin
  { redefinition : signalee au second passage, la premiere valeur reste }
  Error('symbole defini deux fois: '+U)
 End
  Else
 Begin
  Symbols[I].Value:=Value;Symbols[I].Defined:=True;Symbols[I].DefLine:=LineNumber
 End
End;

Function ParseNumber(Const S:String;Var V:LongInt):Boolean;
Var
 T:String;
 C:Char;
 I,D,Code:Integer;
 N:LongInt;
 Neg:Boolean;
Begin
 T:=Trim(S);V:=0;ParseNumber:=False;If T=''Then Exit;Neg:=False;
 If T[1]='-'Then Begin
  Neg:=True;Delete(T,1,1)
 End Else If T[1]='+'Then Delete(T,1,1);
 If T=''Then Exit;
 If(Length(T)>=3)And(T[1]='''')And(T[Length(T)]='''')Then Begin
  V:=Ord(T[2]);If Neg Then V:=-V;ParseNumber:=True;Exit
 End;
 If Copy(Upper(T),1,2)='0X'Then Begin
  Delete(T,1,2);T:='$'+T
 End;
 If T[1]='$'Then Begin
  If Length(T)<2Then Exit;
  N:=0;
  For I:=2To Length(T)Do Begin
   C:=UpCase(T[I]);
   If(C>='0')And(C<='9')Then D:=Ord(C)-48 Else If(C>='A')And(C<='F')Then D:=Ord(C)-55
   Else Exit;N:=N*16+D
  End;V:=N
 End Else
 Begin
  Val(T,V,Code);If Code<>0Then Exit
 End;
 If Neg Then V:=-V;ParseNumber:=True
End;

Function EvalExpr(Const Expr:String;Var Known:Boolean):LongInt;
Var
 S,Tok:String;
 I,Start,Sign,Idx:Integer;
 V,Total:LongInt;
Begin
 S:=Trim(Expr);I:=1;Total:=0;Sign:=1;Known:=True;
 While I<=Length(S)Do Begin
  While(I<=Length(S))And((S[I]=' ')Or(S[I]=#9))Do Inc(I);
  If I>Length(S)Then Break;
  If S[I]='+'Then Begin
   Sign:=1;Inc(I);Continue
  End;
  If S[I]='-'Then Begin
   Sign:=-1;Inc(I);Continue
  End;
  Start:=I;If S[I]=''''Then Begin
   Inc(I);
   While(I<=Length(S))And(S[I]<>'''')Do Inc(I);If I<=Length(S)Then Inc(I)
  End
   Else
  While(I<=Length(S))And(S[I]<>'+')And(S[I]<>'-')And(S[I]<>' ')And(S[I]<>#9)Do Inc(I);
  Tok:=Copy(S,Start,I-Start);
  If Upper(Tok)='$'Then V:=PC Else If ParseNumber(Tok,V)Then Begin
  End Else
  Begin
   Idx:=FindSymbol(Tok);If(Idx=0)Or Not Symbols[Idx].Defined Then Begin
    Known:=False;V:=0;If Pass=2Then Error('symbole inconnu: '+Tok)
   End Else V:=Symbols[Idx].Value
  End;Total:=Total+Sign*V;Sign:=1
 End;EvalExpr:=Total
End;

{ octet du binaire, par le tampon BinBuf }
Procedure BinFlushBuf;Begin
 If BinBufN>0Then BlockWrite(Binary,BinBuf,BinBufN);BinBufN:=0
End;

Procedure BinPut(B:Byte);{$IFDEF OS2PC}Register;{$ENDIF}Begin
 If BinBufN>=BinBufSize Then BinFlushBuf;BinBuf[BinBufN]:=B;Inc(BinBufN)
End;

Procedure EmitByte(B:Byte);{$IFDEF OS2PC}Register;{$ENDIF}
Begin
 If LineByteCount<MaxLineBytes Then Begin
  LineBytes[LineByteCount]:=B;Inc(LineByteCount)
 End;
 If Pass=2Then Begin
  If Not BinStarted Then Begin
   BinStarted:=True;BinAddress:=PC
  End;
  If PC<BinAddress Then Error('ORG arriere impossible dans le fichier binaire')
   Else
  Begin
   While BinAddress<PC Do Begin
    BinPut(0);Inc(BinAddress);Inc(BinSize)
   End;BinPut(B);Inc(BinAddress);Inc(BinSize)
  End
 End;Inc(PC)
End;

Procedure EmitWord(W:Word);{$IFDEF OS2PC}Register;{$ENDIF}Begin
 EmitByte(Lo(W));EmitByte(Hi(W))
End;

Function RegisterNumber(Const S:String;Var R:Byte):Boolean;
Var
 U,T:String;
 N,Code:Integer;
Begin
 U:=Upper(Trim(S));RegisterNumber:=True;
 If U='PC'Then R:=0 Else If U='SP'Then R:=1 Else If U='SR'Then R:=2 Else If(U='CG')Or(U=
 'CG1')Then R:=3 Else
 Begin
  If(U='R0')Then R:=0 Else If(U='R1')Then R:=1 Else If(U='R2')Then R:=2 Else If(U='R3')
  Then R:=3
  Else If(Length(U)>1)And(U[1]='R')Then Begin
   T:=Copy(U,2,10);Val(T,N,Code);
   If(Code<>0)Or(N<4)Or(N>15)Then RegisterNumber:=False Else R:=N
  End
  Else RegisterNumber:=False
 End
End;

Function ParseOperand(Const Text:String;IsSource:Boolean;Var O:TOperand):Boolean;
Var
 S,Inside,Before:String;
 P:Integer;
 R:Byte;
 K:Boolean;
Begin
 FillChar(O,SizeOf(O),0);S:=Trim(Text);ParseOperand:=False;If S=''Then Exit;
 If RegisterNumber(S,R)Then Begin
  O.Reg:=R;O.Mode:=0;ParseOperand:=True;Exit
 End;
 If S[1]='#'Then Begin
  If Not IsSource Then Begin
   Error('immediat interdit en destination');Exit
  End;O.Reg:=0;O.Mode:=3;O.HasExt:=True;O.ExtValue:=EvalExpr(Copy(S,2,255),K);
  ParseOperand:=True;Exit
 End;
 If S[1]='&'Then Begin
  O.Reg:=2;O.Mode:=1;O.HasExt:=True;O.ExtValue:=EvalExpr(Copy(S,2,255),K);
  ParseOperand:=True;Exit
 End;
 If S[1]='@'Then Begin
  If Not IsSource Then Begin
   Error('destination indirecte interdite');Exit
  End;Delete(S,1,1);O.Mode:=2;
  If(Length(S)>0)And(S[Length(S)]='+')Then Begin
   O.Mode:=3;Delete(S,Length(S),1)
  End;
  If Not RegisterNumber(S,R)Then Begin
   Error('registre indirect invalide');Exit
  End;O.Reg:=R;ParseOperand:=True;Exit
 End;
 P:=Pos('(',S);If(P>1)And(S[Length(S)]=')')Then Begin
  Before:=Copy(S,1,P-1);Inside:=Copy(S,P+1,Length(S)-P-1);
  If Not RegisterNumber(Inside,R)Then Begin
   Error('registre indexe invalide');Exit
  End;O.Reg:=R;O.Mode:=1;O.HasExt:=True;O.ExtValue:=EvalExpr(Before,K);ParseOperand:=True;
  Exit
 End;
 { Adresse symbolique relative au PC. }
 O.Reg:=0;O.Mode:=1;O.HasExt:=True;O.Relative:=True;O.ExtValue:=EvalExpr(S,K);
 ParseOperand:=True
End;

Procedure SplitOperands(Const S:String;Var A,B:String;Var Count:Integer);
Var
 I,Depth:Integer;
 InQuote:Boolean;
Begin
 A:='';B:='';Count:=0;Depth:=0;InQuote:=False;
 For I:=1To Length(S)Do Begin
  If S[I]=''''Then InQuote:=Not InQuote;
  If Not InQuote Then Begin
   If S[I]='('Then Inc(Depth)Else If S[I]=')'Then Dec(Depth);
   If(S[I]=',')And(Depth=0)Then Begin
    A:=Trim(Copy(S,1,I-1));B:=Trim(Copy(S,I+1,255));Count:=2;Exit
   End
  End
 End;If Trim(S)<>''Then Begin
  A:=Trim(S);Count:=1
 End
End;

Function DoubleOpcode(Const Op:String):Integer;Begin
 { Op est deja en majuscules (AssembleInstruction, IsOperation) }
 If Op='MOV'Then DoubleOpcode:=4 Else If Op='ADD'Then DoubleOpcode:=5 Else If Op=
 'ADDC'Then DoubleOpcode:=6 Else If Op='SUBC'Then DoubleOpcode:=7 Else If Op=
 'SUB'Then DoubleOpcode:=8 Else If Op='CMP'Then DoubleOpcode:=9 Else If Op=
 'DADD'Then DoubleOpcode:=10 Else If Op='BIT'Then DoubleOpcode:=11 Else If Op=
 'BIC'Then DoubleOpcode:=12 Else If Op='BIS'Then DoubleOpcode:=13 Else If Op=
 'XOR'Then DoubleOpcode:=14 Else If Op='AND'Then DoubleOpcode:=15 Else DoubleOpcode:=-1
End;

Function JumpOpcode(Const Op:String):Integer;Begin
 { Op est deja en majuscules (AssembleInstruction, IsOperation) }
 If(Op='JNE')Or(Op='JNZ')Then JumpOpcode:=$2000 Else If(Op='JEQ')Or(Op='JZ')Then JumpOpcode:=
 $2400 Else If(Op='JNC')Or(Op='JLO')Then JumpOpcode:=$2800 Else If(Op='JC')Or(Op='JHS')
 Then JumpOpcode:=$2C00 Else If Op='JN'Then JumpOpcode:=$3000 Else If Op=
 'JGE'Then JumpOpcode:=$3400 Else If Op='JL'Then JumpOpcode:=$3800 Else If Op=
 'JMP'Then JumpOpcode:=$3C00 Else JumpOpcode:=-1
End;

Function SingleOpcode(Const Op:String):Integer;Begin
 { Op est deja en majuscules (AssembleInstruction, IsOperation) }
 If Op='RRC'Then SingleOpcode:=$1000 Else If Op='SWPB'Then SingleOpcode:=$1080 Else If Op=
 'RRA'Then SingleOpcode:=$1100 Else If Op='SXT'Then SingleOpcode:=$1180 Else If Op=
 'PUSH'Then SingleOpcode:=$1200 Else If Op='CALL'Then SingleOpcode:=
 $1280 Else SingleOpcode:=-1
End;

Procedure AssembleInstruction(Op,Args:String);
Var
 A,B:String;
 N,D,J,S:Integer;
 Src,Dst:TOperand;
 W:Word;
 ByteMode:Boolean;
 ExtAddr,Target,Off:LongInt;
 Known:Boolean;
Begin
 ByteMode:=False;Op:=Upper(Op);If HasSuffix(Op,'.B')Then Begin
  ByteMode:=True;Delete(Op,Length(Op)-1,2)
 End Else If HasSuffix(Op,'.W')Then Delete(Op,Length(Op)-1,2);
 If Op='RETI'Then Begin
  If Trim(Args)<>''Then Error('RETI sans operande');EmitWord($1300);Exit
 End;
 If Op='NOP'Then Begin
  EmitWord($4303);Exit
 End;
 If Op='RET'Then Begin
  EmitWord($4130);Exit
 End;
 If Op='POP'Then Begin
  Op:='MOV';Args:='@SP+,'+Args
 End;
 If Op='BR'Then Begin
  Op:='MOV';Args:=Args+',PC'
 End;
 If Op='CLR'Then Begin
  Op:='MOV';Args:='#0,'+Args
 End;
 If Op='INC'Then Begin
  Op:='ADD';Args:='#1,'+Args
 End;
 If Op='INCD'Then Begin
  Op:='ADD';Args:='#2,'+Args
 End;
 If Op='DEC'Then Begin
  Op:='SUB';Args:='#1,'+Args
 End;
 If Op='DECD'Then Begin
  Op:='SUB';Args:='#2,'+Args
 End;
 If Op='TST'Then Begin
  Op:='CMP';Args:='#0,'+Args
 End;
 If Op='ADC'Then Begin
  Op:='ADDC';Args:='#0,'+Args
 End;
 If Op='SBC'Then Begin
  Op:='SUBC';Args:='#0,'+Args
 End;
 If Op='INV'Then Begin
  Op:='XOR';Args:='#-1,'+Args
 End;
 If(Op='RLA')Or(Op='RLC')Then Begin
  A:=Args;If Op='RLA'Then Op:='ADD'Else Op:='ADDC';Args:=A+','+A
 End;
 If Op='CLRC'Then Begin
  Op:='BIC';Args:='#1,SR'
 End;
 If Op='SETC'Then Begin
  Op:='BIS';Args:='#1,SR'
 End;
 If Op='CLRZ'Then Begin
  Op:='BIC';Args:='#2,SR'
 End;
 If Op='SETZ'Then Begin
  Op:='BIS';Args:='#2,SR'
 End;
 If Op='CLRN'Then Begin
  Op:='BIC';Args:='#4,SR'
 End;
 If Op='SETN'Then Begin
  Op:='BIS';Args:='#4,SR'
 End;
 If Op='DINT'Then Begin
  Op:='BIC';Args:='#8,SR'
 End;
 If Op='EINT'Then Begin
  Op:='BIS';Args:='#8,SR'
 End;
 D:=DoubleOpcode(Op);If D>=0Then Begin
  SplitOperands(Args,A,B,N);If N<>2Then Begin
   Error('deux operandes requis');Exit
  End;
  If Not ParseOperand(A,True,Src)Then Exit;If Not ParseOperand(B,False,Dst)Then Exit;
  W:=Word(D Shl 12)Or Word(Src.Reg Shl 8)Or Word(Dst.Mode Shl 7)Or Word(Src.Mode Shl 4)
  Or Dst.Reg;If ByteMode Then W:=W Or $40;EmitWord(W);
  If Src.HasExt Then Begin
   ExtAddr:=PC;Target:=Src.ExtValue;If Src.Relative Then Target:=Target-(ExtAddr+2);
   EmitWord(Word(Target))
  End;
  If Dst.HasExt Then Begin
   ExtAddr:=PC;Target:=Dst.ExtValue;If Dst.Relative Then Target:=Target-(ExtAddr+2);
   EmitWord(Word(Target))
  End;Exit
 End;
 S:=SingleOpcode(Op);If S>=0Then Begin
  SplitOperands(Args,A,B,N);If N<>1Then Begin
   Error('une operande requise');Exit
  End;If Not ParseOperand(A,True,Src)Then Exit;
  W:=Word(S)Or Word(Src.Mode Shl 4)Or Src.Reg;
  If ByteMode And(Op<>'SWPB')And(Op<>'SXT')And(Op<>'CALL')Then W:=W Or $40;EmitWord(W);
  If Src.HasExt Then Begin
   ExtAddr:=PC;Target:=Src.ExtValue;If Src.Relative Then Target:=Target-(ExtAddr+2);
   EmitWord(Word(Target))
  End;Exit
 End;
 J:=JumpOpcode(Op);If J>=0Then Begin
  Target:=EvalExpr(Trim(Args),Known);Off:=(Target-(PC+2))Div 2;
  If Pass=2Then Begin
   If((Target-(PC+2))And 1)<>0Then Error('cible de saut non alignee');
   If Known And((Off< -512)Or(Off>511))Then Error('saut hors limite')
  End;
  EmitWord(Word(J)Or Word(Off And $3FF));Exit
 End;
 Error('instruction inconnue: '+Op)
End;

Function FirstToken(Var S:String):String;
Var
 I:Integer;
Begin
 S:=LTrim(S);I:=1;
 While(I<=Length(S))And(S[I]<>' ')And(S[I]<>#9)And(S[I]<>':')Do Inc(I);FirstToken:=Copy(S,1,I-1);
 Delete(S,1,I-1);S:=LTrim(S)
End;

Function IsOperation(Const S:String):Boolean;
Var
 U,T:String;
Begin
 U:=Upper(S);T:=U;
 If HasSuffix(T,'.B')Or HasSuffix(T,'.W')Then Delete(T,Length(T)-1,2);
 IsOperation:=(DoubleOpcode(T)>=0)Or(SingleOpcode(T)>=0)Or(JumpOpcode(T)>=0)Or(T='RETI')
 Or(T='RET')Or(T='NOP')Or(T='POP')Or(T='BR')Or(T='CLR')Or(T='INC')Or(T='INCD')Or(T='DEC')
 Or(T='DECD')Or(T='TST')Or(T='ADC')Or(T='SBC')Or(T='INV')Or(T='RLA')Or(T='RLC')Or(T=
 'CLRC')Or(T='SETC')Or(T='CLRZ')Or(T='SETZ')Or(T='CLRN')Or(T='SETN')Or(T='DINT')Or(T=
 'EINT')Or(U='ORG')Or(U='EQU')Or(U='DB')Or(U='BYTE')Or(U='DW')Or(U='WORD')Or(U='DS')Or(U=
 'BSS')Or(U='END')
End;

Procedure EmitData(Const Args:String;WordData:Boolean);
Var
 S,T:String;
 P,I:Integer;
 V:LongInt;
 K:Boolean;
Begin
 S:=Args;Repeat P:=PosOut(',',S);If P=0Then Begin
  T:=Trim(S);S:=''
 End Else
 Begin
  T:=Trim(Copy(S,1,P-1));Delete(S,1,P)
 End;
 If(Not WordData)And(Length(T)>=2)And(T[1]='''')And(T[Length(T)]='''')Then
 For I:=2To Length(T)-1Do EmitByte(Ord(T[I]))
  Else
 Begin
  V:=EvalExpr(T,K);If WordData Then EmitWord(Word(V))Else EmitByte(Byte(V))
 End
 Until S=''
End;

{ Mnemonique inconnu plutot qu'etiquette sans deux-points : le premier
  mot est en retrait (pas en colonne 1) et n'est pas suivi de EQU
  (portage OS2-Zero : l'original prenait MOVX R4,R5 pour l'etiquette
  MOVX et signalait "instruction inconnue: R4,R5"). }
Function UnknownOp(Const Original,Rest:String):Boolean;
Var
 T:String;
Begin
 T:=Rest;
 UnknownOp:=(Original<>'')And((Original[1]=' ')Or(Original[1]=#9))And(Upper(FirstToken(T))<>'EQU')
End;

Procedure ProcessLine(Const Original:String);
Var
 Work,LabelName,Op,Args,First:String;
 P,I:Integer;
 V,StartPC:LongInt;
 Known:Boolean;
Begin
 LineByteCount:=0;StartPC:=PC;Work:=Original;P:=PosOut(';',Work);
 If P>0Then Work:=Copy(Work,1,P-1);Work:=Trim(Work);
 If Work<>''Then Begin
  First:=FirstToken(Work);LabelName:='';
  If(Length(Work)>0)And(Work[1]=':')Then Begin
   Delete(Work,1,1);Work:=LTrim(Work);LabelName:=First;First:=FirstToken(Work)
  End
  Else If Not IsOperation(First)And Not UnknownOp(Original,Work)Then Begin
   LabelName:=First;First:=FirstToken(Work)
  End;
  Op:=Upper(First);Args:=Trim(Work);If LabelName<>''Then Begin
   If Op='EQU'Then Begin
    V:=EvalExpr(Args,Known);DefineSymbol(LabelName,V)
   End Else DefineSymbol(LabelName,PC)
  End;
  If Op='ORG'Then Begin
   V:=EvalExpr(Args,Known);If(V<0)Or(V>$FFFF)Then Error('ORG hors plage')Else PC:=V
  End
  Else If Op='EQU'Then Begin
   If LabelName=''Then Error('EQU exige un symbole')
  End
  Else If(Op='DB')Or(Op='BYTE')Then EmitData(Args,False)
  Else If(Op='DW')Or(Op='WORD')Then EmitData(Args,True)
  Else If(Op='DS')Or(Op='BSS')Then Begin
   V:=EvalExpr(Args,Known);If V<0Then Error('taille negative')Else
   For I:=1To V Do EmitByte(0)
  End
  Else If Op='END'Then StopAssembly:=True
  Else If Op<>''Then AssembleInstruction(Op,Args)
 End;
 If Pass=2Then Begin
  Write(Listing,LineNumber:5,' ',Hex4(Word(StartPC)),' ');
  For I:=0To 7Do If I<LineByteCount Then Write(Listing,Hex2(LineBytes[I]),' ')Else Write(
  Listing,'   ');WriteLn(Listing,Original)
 End
End;

Procedure DoPass;
Var
 L:String;
Begin
 Assign(Source,SourceName);Reset(Source);If IOResult<>0Then Begin
  WriteLn('Impossible d''ouvrir ',SourceName);Halt(2)
 End;
 PC:=0;LineNumber:=0;StopAssembly:=False;If Pass=2Then Begin
  BinStarted:=False;BinAddress:=0;BinSize:=0
 End;
 While Not Eof(Source)And Not StopAssembly Do Begin
  ReadLn(Source,L);Inc(LineNumber);ProcessLine(L)
 End;Close(Source)
End;

Procedure Usage;Begin
 WriteLn('ASM430 - Cette commande permet de lancer le compilateur assembleur MSP430.');
 WriteLn;
 WriteLn('Syntaxe: ASM430 source[.ASM] [-B=sortie.BIN] [-L=listing.LIS] [-E]');
 WriteLn;
 WriteLn('  source        Fichier source MSP430 (.ASM par d'#130'faut, ex. .S43)');
 WriteLn('  -B=sortie.BIN Fichier binaire de sortie (d'#130'faut : source.BIN)');
 WriteLn('  -L=listing    Fichier de listing (d'#130'faut : source.LIS)');
 WriteLn('  -E            Accept'#130' (les erreurs sont toujours affich'#130'es)');
 WriteLn('  /?            Affiche cette aide');
 WriteLn;
 WriteLn('Directives: ORG, EQU, DB/BYTE, DW/WORD, DS/BSS, END');
 WriteLn('Erreurs : FICHIER(ligne) : erreur : texte ; code de retour 0 (succ'#138's),');
 WriteLn('1 (erreurs d''assemblage) ou 2 (ligne de commande, fichier).')
End;

Procedure ParseCommandLine;
Var
 I:Integer;
 A,U,Base:String;
Begin
 SourceName:='';BinName:='';ListName:='';ShowErrors:=False;
 For I:=1To ParamCount Do Begin
  A:=ParamStr(I);U:=Upper(A);
  If U='-E'Then ShowErrors:=True Else If(Copy(U,1,3)='-B=')Then BinName:=Copy(A,4,255)
  Else If Copy(U,1,3)='-L='Then ListName:=Copy(A,4,255)
  Else If(A='/?')Or(U='-H')Or(U='--HELP')Then Begin
   Usage;Halt(0)
  End Else If SourceName=''Then SourceName:=A Else
  Begin
   Usage;Halt(2)
  End
 End;
 If SourceName=''Then Begin
  Usage;Halt(2)
 End;If Pos('.',NameOnly(SourceName))=0Then SourceName:=SourceName+'.ASM';
 Base:=BaseName(SourceName);If BinName=''Then BinName:=Base+'.BIN';
 If ListName=''Then ListName:=Base+'.LIS'
End;

{ Creer un fichier de sortie ; si le repertoire est en lecture seule
  (source sur le CD-ROM), repli sur le repertoire courant, puis D:\
  et C:\. Name recoit le nom finalement utilise. }
Function OpenListing(Var Name:String):Boolean;
Var
 I:Integer;
 N:String;
Begin
 OpenListing:=True;
 For I:=0To 3Do Begin
  Case I Of
   0:N:=Name;
   1:N:=NameOnly(Name);
   2:N:='D:\'+NameOnly(Name);
   Else N:='C:\'+NameOnly(Name)
  End;
  If(I=0)Or(N<>Name)Then Begin
   Assign(Listing,N);Rewrite(Listing);
   If IOResult=0Then Begin
    If I>0Then WriteLn('R'#130'pertoire en lecture seule : listing ',N);
    Name:=N;Exit
   End
  End
 End;
 OpenListing:=False
End;

Function OpenBinary(Var Name:String):Boolean;
Var
 I:Integer;
 N:String;
Begin
 OpenBinary:=True;
 For I:=0To 3Do Begin
  Case I Of
   0:N:=Name;
   1:N:=NameOnly(Name);
   2:N:='D:\'+NameOnly(Name);
   Else N:='C:\'+NameOnly(Name)
  End;
  If(I=0)Or(N<>Name)Then Begin
   Assign(Binary,N);Rewrite(Binary,1);
   If IOResult=0Then Begin
    If I>0Then WriteLn('R'#130'pertoire en lecture seule : binaire ',N);
    Name:=N;Exit
   End
  End
 End;
 OpenBinary:=False
End;

BEGIN
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 ParseCommandLine;SymbolCount:=0;ErrorCount:=0;Pass:=1;DoPass;
 If Not OpenListing(ListName)Then Begin
  WriteLn('Impossible de creer ',ListName);Halt(2)
 End;
 If Not OpenBinary(BinName)Then Begin
  WriteLn('Impossible de creer ',BinName);Close(Listing);Halt(2)
 End;
 Pass:=2;BinBufN:=0;DoPass;WriteLn(Listing);WriteLn(Listing,ErrorCount,' erreur(s)');BinFlushBuf;
 Close(Binary);
 Close(Listing);
 WriteLn(SourceName,' : ',ErrorCount,' erreur(s), ',BinSize,' octet(s) -> ',BinName);
 If ErrorCount<>0Then Halt(1)
END.

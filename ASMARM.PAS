{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: ASMARM - assembleur ARM 32 bits (A32 ARMv4T/ARMv5TE et Thumb)
                pour OS2-Zero, dans le style des assembleurs de DEV-COOLS.
}

{ ================================================================
  ASMARM.PAS - Assembleur ARM (A32 et Thumb)
  ================================================================

  Assembleur a deux passes pour les processeurs ARM 32 bits (jeu
  d'instructions ARM des architectures ARMv4T et ARMv5TE, et jeu
  Thumb de l'ARMv4T avec BLX de l'ARMv5T), ecrit pour OS2-Zero dans le
  style des autres assembleurs du depot DEV-COOLS (ASM8080, ASMZ80,
  ASM6502...) : meme forme de ligne de commande, de listing et de
  messages. Il n'y avait pas d'assembleur ARM dans DEV-COOLS (DEVENV
  n'a qu'un emulateur ARM64 et OBJDUMP un desassembleur). C'est une
  commande en mode texte (fenetre OS/2 ou CMD.EXE) ; Assembler
  Developer (dossier Developer Kit) s'en sert pour les sources ARM.

  Syntaxe : ASMARM [options] source[.S|.ARM] [options]

    -L        produit le listing source.LST     (-L=nom : autre nom)
    -B=nom    nom du binaire (par defaut source.BIN, toujours produit)
    -ELF      produit aussi un executable ELF32 source.ELF (-ELF=nom)
    -ORG=adr  adresse de chargement (defaut 0x8000)
    -E        affiche aussi la ligne source de chaque erreur
    /TEST     execute la table d'essais d'encodage interne
    /?        aide

  Syntaxe du source : celle de GNU as (ARM) et, pour l'essentiel,
  celle d'armasm.
    - commentaires : '@', '//', ';' et /* ... */ ;
    - etiquettes : 'nom:' ; etiquettes locales numeriques '1:' que
      l'on designe par 1b (la precedente) et 1f (la suivante) ; style
      armasm : un nom en colonne 1 sans deux-points ;
    - directives GNU : .text .data .bss .section (une seule zone, dans
      l'ordre du source), .global/.globl, .arm .thumb .code 32/16,
      .word/.long/.4byte/.int, .hword/.short/.2byte, .byte, .ascii,
      .asciz/.string, .align (puissance de 2) .balign .p2align, .equ
      .set nom = expr, .org, .space/.skip/.zero, .fill, .ltorg/.pool,
      .include "fichier" (8 niveaux, inclusion circulaire refusee),
      .end ; ignorees : .type .size .syntax .cpu .arch .fpu .file
      .thumb_func .func .endfunc .ident .eabi_attribute .extern
      .weak ;
    - directives armasm : AREA, ENTRY, END, EQU, DCD/DCDU, DCW/DCWU,
      DCB, ALIGN, SPACE (ou %), LTORG, CODE32/ARM, CODE16/THUMB,
      EXPORT/GLOBAL/IMPORT/EXTERN, INCLUDE/GET, PRESERVE8 ;
    - nombres : 123, 0x7F, &7F (armasm), 0b1010, 017 (octal), 'A' ;
      '.' = adresse courante ; operateurs + - * / % << >> & | ^ ~ et
      parentheses.
    - registres : r0..r15, sp, lr, pc, ip, fp, sl, sb, a1..a4,
      v1..v8 ; coprocesseur : p0..p15, c0..c15.

  Instructions ARM (A32), avec condition (EQ NE CS/HS CC/LO MI PL VS
  VC HI LS GE LT GT LE AL) et S, en syntaxe unifiee (LDRBEQ, MOVSEQ)
  ou ancienne (LDREQB, MOVEQS) :
    - traitement de donnees AND EOR SUB RSB ADD ADC SBC RSC TST TEQ
      CMP CMN ORR MOV BIC MVN ; operande immediat a rotation (une
      constante non codable est essayee avec l'instruction complement
      : MOV/MVN, ADD/SUB, CMP/CMN, AND/BIC, ADC/SBC), registre avec
      decalage LSL/LSR/ASR/ROR #n ou par registre, RRX ; forme a deux
      operandes (ADD r0,#1) ; alias LSL LSR ASR ROR RRX NEG NOP ;
    - multiplications MUL MLA UMULL UMLAL SMULL SMLAL ;
    - LDR STR LDRB STRB LDRT STRT LDRBT STRBT (toutes les formes
      d'adressage : [Rn], [Rn,#+/-imm][!], [Rn,+/-Rm[,decalage]][!],
      [Rn],#imm, [Rn],+/-Rm[,decalage], etiquette relative a PC),
      LDRH STRH LDRSB LDRSH LDRD STRD ; LDM/STM (IA IB DA DB FD FA ED
      EA, ! et ^), PUSH POP ; SWP SWPB ;
    - B BL BX BLX (registre ou etiquette ; BL vers une etiquette Thumb
      devient BLX), SWI/SVC, MRS MSR (CPSR/SPSR_fsxc, registre ou
      immediat), CLZ, BKPT ;
    - coprocesseur : MCR MRC CDP LDC STC (LDCL STCL) ;
    - pseudo-instructions : LDR Rd,=valeur (MOV ou MVN si la valeur
      s'y prete, sinon litteral dans la reserve suivante : .ltorg ou
      fin du programme) et ADR Rd,etiquette.
  Instructions Thumb (.thumb ou CODE16) : MOV ADD SUB CMP CMN NEG
  (avec ou sans S), AND EOR ADC SBC ROR TST ORR MUL BIC MVN, LSL LSR
  ASR (immediat ou registre), registres hauts (ADD MOV CMP), BX BLX,
  LDR/STR (immediat, registre, [SP,#], [PC,#], etiquette, =valeur),
  LDRB STRB LDRH STRH LDRSB LDRSH, PUSH POP, LDMIA STMIA, B Bcc BL
  BLX, SWI/SVC, BKPT, ADR, NOP. MOV/MOVS entre deux registres bas
  s'encode LSLS Rd,Rm,#0 (comme llvm-mc).

  Fichiers produits :
    - source.BIN : image binaire brute de l'adresse de chargement
      (-ORG, 0x8000 par defaut) au dernier octet produit ; les trous
      sont remplis de zeros ; mots et demi-mots petit-boutistes ;
    - source.ELF (-ELF) : executable ELF32 ARM (EM_ARM, EABI 5) a un
      seul segment PT_LOAD, point d'entree : _start, ENTRY, ou
      l'etiquette donnee a END, sinon l'adresse de chargement (+1 si
      l'entree est en Thumb) ;
    - source.LST (-L) : listing (ligne, adresse, code, source), les
      erreurs, et la table des symboles triee.

  Messages d'erreur (sur la sortie standard, au second passage) :

    FICHIER(ligne) : erreur : texte
    FICHIER(ligne) : avertissement : texte

  (FICHIER est le fichier inclus quand l'erreur y est). Code de retour
  : 0 sans erreur, 1 s'il y a des erreurs d'assemblage, 2 si la ligne
  de commande est fausse ou si un fichier ne peut pas etre ouvert ou
  cree.

  Table d'essais (/TEST) : une centaine d'instructions ARM et Thumb
  avec le mot attendu (verifies avec llvm-mc -triple=armv5te et
  thumbv4t, et a la main d'apres l'ARM ARM) ; le programme les
  assemble une a une et affiche "N essais, N reussis".

  Convention d'execution dans Assembler Developer : le binaire est
  charge en 0x8000 et lance en mode ARM ; sortie par appel "Angel
  semihosting" : SVC 0x123456 en ARM (SVC 0xAB en Thumb) avec R0=3
  SYS_WRITEC (R1 pointe sur le caractere), R0=4 SYS_WRITE0 (R1 pointe
  sur une chaine finie par 0) et R0=0x18 SYS_EXIT (fin du programme).
  Exemples : ASMDEV\ARMHELLO.ARM, ARMFIBO.ARM (syntaxe GNU) et
  ARMTHUMB.ARM (syntaxe armasm, ARM et Thumb).

  Limites : pas de macros ni d'assemblage conditionnel ; une seule
  zone (les sections se suivent dans l'ordre du source) ; pas de VFP,
  de NEON, ni des instructions ARMv6 et suivantes (Thumb-2) ; pas de
  fichier objet relogeable (.o) ; .type et .thumb_func sont ignores :
  l'adresse d'une etiquette Thumb n'a jamais le bit 0 (pour BX ou un
  pointeur de fonction Thumb, ecrire =etiquette+1) ; .align remplit
  de zeros (et non de NOP).
  ================================================================ }

Program ASMARM;

{$R-,S-,I-}

Const
 VERSION='1.0';
 MAXIMG=262144;          { taille maximale de l'image (octets) }
 MAXINC=8;               { profondeur maximale des .include }
 MAXLOC=2048;            { etiquettes locales numeriques }
 MAXLIT=1024;            { litteraux de LDR Rd,= }
 MAXPOOL=128;            { reserves de litteraux }
 MAXDEC=4096;            { choix MOV/litteral de LDR Rd,= }
 HASHSZ=256;             { table de hachage des symboles }
 MAXARG=64;              { arguments d'une directive de donnees }

 CondNames:Array[0..15]of String[2]=(
  'EQ','NE','CS','CC','MI','PL','VS','VC','HI','LS','GE','LT','GT','LE','AL','NV');

Type
 TImage=Array[0..MAXIMG-1]of Byte;
 PImage=^TImage;
 TByteFile=File of Byte;
 PSym=^TSym;
 TSym=Record
  Name:String[63];
  Value:LongInt;
  Defined:Boolean;     { defini (passe 1 ou 2) }
  Seen2:Boolean;       { defini au second passage }
  IsThumb:Boolean;     { etiquette dans du code Thumb }
  IsGlobal:Boolean;
  Kind:Char;           { 'L' etiquette, 'E' .equ, 'S' .set }
  Next:PSym;
 End;

Var
 Image:PImage;
 Origin,LocPtr,HighAddr:LongInt;
 Pass:Integer;
 ThumbMode:Boolean;
 ErrCount,WarnCount:Integer;
 RangeErr:Boolean;
 { fichiers source (inclusions) }
 SrcF:Array[1..MAXINC]of Text;
 SrcNm:Array[1..MAXINC]of String;
 SrcLn:Array[1..MAXINC]of LongInt;
 IncDepth:Integer;
 CurFile:String;
 CurLine:LongInt;
 CurSrc:String;        { ligne source courante (-E) }
 InBlockCmt:Boolean;
 Ended:Boolean;
 { options }
 SrcName,BinName,LstName,ElfName:String;
 WantLst,WantElf,ShowErr:Boolean;
 Lst:Text;
 { symboles }
 SymHash:Array[0..HASHSZ-1]of PSym;
 { etiquettes locales }
 LocNum,LocAddr:Array[1..MAXLOC]of LongInt;
 NumLoc,LocPos:Integer;
 { litteraux }
 LitText:Array[1..MAXLIT]of String[63];
 LitVal:Array[1..MAXLIT]of LongInt;
 NumLit,CurPool:Integer;
 PoolStart:Array[0..MAXPOOL]of Integer;
 PoolAddr:Array[0..MAXPOOL]of LongInt;
 DecTab:Array[1..MAXDEC]of Byte;
 DecIdx,DecTot:Integer;
 { point d'entree }
 EntryAddr:LongInt;
 EntrySet,EntryThumb:Boolean;
 { ligne courante (listing) }
 LineBuf:Array[0..15]of Byte;
 LineCnt:Integer;
 LineFmt:Integer;      { 0 octets, 2 demi-mots Thumb, 4 mots ARM }
 LineAddr:LongInt;
 LineErr:String;
 { analyse des operandes }
 OpS:String;
 OpP:Integer;
 ExKnown:Boolean;
 { arguments d'une directive }
 Args:Array[1..MAXARG]of String;
 NArg:Integer;
 { essais }
 TestMode,TestErr:Boolean;

{ ================================================================
  Outils
  ================================================================ }

Function UpStr(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do S[I]:=UpCase(S[I]);
 UpStr:=S;
End;

Function Trim(S:String):String;Begin
 While(Length(S)>0)and(S[1]in[' ',#9,#13,#10])do Delete(S,1,1);
 While(Length(S)>0)and(S[Length(S)]in[' ',#9,#13,#10])do Delete(S,Length(S),1);
 Trim:=S;
End;

Function Hex8(V:LongInt):String;
Const
 D:String[16]='0123456789ABCDEF';
Var
 S:String;
 I:Integer;
Begin
 S:='';
 For I:=7 downto 0 do S:=S+D[((V shr (I*4))and 15)+1];
 Hex8:=S;
End;

Function Hex4(V:LongInt):String;Begin
 Hex4:=Copy(Hex8(V),5,4);
End;

Function Hex2(V:LongInt):String;Begin
 Hex2:=Copy(Hex8(V),7,2);
End;

Function NumStr(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 NumStr:=S;
End;

{ Decalage logique a droite sur 32 bits (independant du compilateur) }
Function Lsr(V:LongInt;N:Integer):LongInt;Begin
 If N<=0 Then Lsr:=V Else
 If N>=32 Then Lsr:=0 Else
 If V>=0 Then Lsr:=V shr N
         Else Lsr:=((V and $7FFFFFFF)shr N)or(LongInt(1)shl(31-N));
End;

{ Decalage arithmetique a droite }
Function Asr(V:LongInt;N:Integer):LongInt;Begin
 If N<=0 Then Asr:=V Else
 If N>31 Then Begin
  If V<0 Then Asr:=-1 Else Asr:=0;
 End
  Else
 If V>=0 Then Asr:=V shr N
         Else Asr:=not((not V)shr N);
End;

{ Decalage a gauche sur 32 bits }
Function Lsl(V:LongInt;N:Integer):LongInt;
Var
 R:LongInt;
Begin
 If N<=0 Then R:=V Else
 If N>=32 Then R:=0 Else Begin
  R:=V and(Lsr(-1,N));        { bits qui restent }
  If((R shr (31-N))and 1)<>0 Then
   R:=((R and Lsr(-1,N+1))shl N)or(LongInt(1)shl 31) { bit 31 }
  Else
   R:=(R and Lsr(-1,N+1))shl N;
 End;
 Lsl:=R;
End;

{ Rotation a gauche sur 32 bits }
Function Rol(V:LongInt;N:Integer):LongInt;Begin
 N:=N and 31;
 If N=0 Then Rol:=V
        Else Rol:=Lsl(V,N)or Lsr(V,32-N);
End;

{ Immediat ARM : valeur = ROR(imm8, 2*rot) }
Function EncImm(V:LongInt;Var Enc:LongInt):Boolean;
Var
 R:Integer;
 W:LongInt;
Begin
 EncImm:=False;
 For R:=0 to 15 do Begin
  W:=Rol(V,R*2);
  If(W>=0)and(W<256)Then Begin
   Enc:=(LongInt(R)shl 8)or W;
   EncImm:=True;
   Exit;
  End;
 End;
End;

{ ---- fichiers (ajouts communs aux portages DEV-COOLS d'OS2-Zero) ---- }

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

Function HostName(Const S:String):String;
Var
 U:String;
Begin
 HostName:=S;
 U:=UpStr(S);
 {$IFDEF UNIX}
 If(U='NUL')or(U='NUL:')Then HostName:='/dev/null';
 {$ENDIF}
End;

Function NameOnly(Const S:String):String;
Var
 i:Integer;
Begin
 i:=Length(S);
 While(i>0)and Not(S[i]in['\','/',':'])do Dec(i);
 NameOnly:=Copy(S,i+1,255);
End;

Function DirOf(Const S:String):String;
Var
 i:Integer;
Begin
 i:=Length(S);
 While(i>0)and Not(S[i]in['\','/',':'])do Dec(i);
 DirOf:=Copy(S,1,i);
End;

Function NoExt(Const S:String):String;
Var
 i:Integer;
Begin
 i:=Length(S);
 While(i>0)and Not(S[i]in['.','\','/',':'])do Dec(i);
 If(i>0)and(S[i]='.')Then NoExt:=Copy(S,1,i-1)
                     Else NoExt:=S;
End;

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

Function OpenFileOut(Var F:File;Var Name:String):Boolean;
Var
 k:Integer;
 C:String;
Begin
 OpenFileOut:=False;
 For k:=0 to OutLast do Begin
  C:=OutCandidate(Name,k);
  If(k=0)or(C<>Name)Then Begin
   Assign(F,HostName(C));
   Rewrite(F,1);
   If IOResult=0 Then Begin
    If k>0 Then WriteLn('Note : ',Name,' ne peut pas etre cree, ecrit dans ',C);
    Name:=C;
    OpenFileOut:=True;
    Exit;
   End;
  End;
 End;
 WriteLn('Impossible de creer ',Name);
End;

{ ================================================================
  Messages
  ================================================================ }

Procedure Error(Msg:String);Begin
 If TestMode Then Begin
  TestErr:=True;
  Exit;
 End;
 If Pass<>2 Then Exit;
 Inc(ErrCount);
 WriteLn(CurFile,'(',CurLine,') : erreur : ',Msg);
 If ShowErr Then WriteLn('    ',CurSrc);
 If LineErr=''Then LineErr:=Msg Else LineErr:=LineErr+' ; '+Msg;
End;

Procedure Warning(Msg:String);Begin
 If TestMode or(Pass<>2)Then Exit;
 Inc(WarnCount);
 WriteLn(CurFile,'(',CurLine,') : avertissement : ',Msg);
End;

{ ================================================================
  Symboles
  ================================================================ }

Function HashOf(Const S:String):Integer;
Var
 I:Integer;
 H:LongInt;
Begin
 H:=0;
 For I:=1 to Length(S)do H:=(H*31+Ord(S[I]))and $FFFF;
 HashOf:=H mod HASHSZ;
End;

Function FindSym(Const N:String):PSym;
Var
 P:PSym;
Begin
 P:=SymHash[HashOf(N)];
 While(P<>NIL)and(P^.Name<>N)do P:=P^.Next;
 FindSym:=P;
End;

Function AddSym(Const N:String):PSym;
Var
 P:PSym;
 H:Integer;
Begin
 P:=FindSym(N);
 If P=NIL Then Begin
  New(P);
  P^.Name:=N;
  P^.Value:=0;
  P^.Defined:=False;
  P^.Seen2:=False;
  P^.IsThumb:=False;
  P^.IsGlobal:=False;
  P^.Kind:='U';
  H:=HashOf(N);
  P^.Next:=SymHash[H];
  SymHash[H]:=P;
 End;
 AddSym:=P;
End;

{ Definition d'un symbole : K = 'L' etiquette, 'E' .equ, 'S' .set }
Procedure DefSym(N:String;V:LongInt;K:Char);
Var
 P:PSym;
Begin
 If TestMode Then Exit;
 P:=AddSym(N);
 If Pass=1 Then Begin
  If P^.Defined and(K<>'S')and(P^.Kind<>'S')Then Exit; { signale au passage 2 }
 End
  Else
 Begin
  If P^.Seen2 and(K<>'S')Then Begin
   Error('symbole defini deux fois : '+N);
   Exit;
  End;
  If(K='L')and P^.Defined and(P^.Value<>V)and Not P^.Seen2 Then
   Error('erreur de phase sur '+N+' (passage 1 : '+Hex8(P^.Value)+')');
  P^.Seen2:=True;
 End;
 P^.Value:=V;
 P^.Defined:=True;
 P^.Kind:=K;
 If K='L'Then P^.IsThumb:=ThumbMode;
End;

{ ================================================================
  Emission
  ================================================================ }

Procedure EmitByte(B:Byte);
Var
 A:LongInt;
Begin
 A:=LocPtr-Origin;
 If(Pass=2)and Not TestMode Then Begin
  If(A<0)or(A>=MAXIMG)Then Begin
   If Not RangeErr Then Error('adresse hors de l''image : '+Hex8(LocPtr));
   RangeErr:=True;
  End
   Else
  Begin
   Image^[A]:=B;
   If LocPtr>HighAddr Then HighAddr:=LocPtr;
  End;
 End;
 If LineCnt<=15 Then LineBuf[LineCnt]:=B;
 Inc(LineCnt);
 Inc(LocPtr);
End;

Procedure Emit16(V:LongInt);Begin
 EmitByte(V and 255);
 EmitByte((V shr 8)and 255);
End;

Procedure Emit32(V:LongInt);Begin
 EmitByte(V and 255);
 EmitByte((V shr 8)and 255);
 EmitByte((V shr 16)and 255);
 EmitByte((V shr 24)and 255);
End;

Procedure EmitArm(V:LongInt);Begin
 If(LocPtr and 3)<>0 Then Error('instruction ARM non alignee sur 4 octets');
 LineFmt:=4;
 Emit32(V);
End;

Procedure EmitThumb(V:LongInt);Begin
 If(LocPtr and 1)<>0 Then Error('instruction Thumb non alignee sur 2 octets');
 LineFmt:=2;
 Emit16(V);
End;

Procedure AlignTo(N:LongInt);Begin
 If N<=1 Then Exit;
 While(LocPtr mod N)<>0 do EmitByte(0);
End;

{ ================================================================
  Analyse des operandes (curseur OpS/OpP)
  ================================================================ }

Procedure SkipBl;Begin
 While(OpP<=Length(OpS))and(OpS[OpP]in[' ',#9])do Inc(OpP);
End;

Function PeekCh:Char;Begin
 SkipBl;
 If OpP<=Length(OpS)Then PeekCh:=OpS[OpP]
                    Else PeekCh:=#0;
End;

Function AtEnd:Boolean;Begin
 AtEnd:=PeekCh=#0;
End;

Function Accept(C:Char):Boolean;Begin
 If PeekCh=C Then Begin
  Inc(OpP);
  Accept:=True;
 End
  Else
 Accept:=False;
End;

Procedure Expect(C:Char);Begin
 If Not Accept(C)Then Error('"'+C+'" attendu');
End;

Function IsIdStart(C:Char):Boolean;Begin
 IsIdStart:=C in['A'..'Z','a'..'z','_','.','$'];
End;

Function IsIdChar(C:Char):Boolean;Begin
 IsIdChar:=C in['A'..'Z','a'..'z','_','.','$','0'..'9'];
End;

{ Lit un identificateur sans avancer si ce n'en est pas un }
Function PeekIdent:String;
Var
 P:Integer;
Begin
 SkipBl;
 P:=OpP;
 If(P<=Length(OpS))and IsIdStart(OpS[P])Then Begin
  While(P<=Length(OpS))and IsIdChar(OpS[P])do Inc(P);
  PeekIdent:=Copy(OpS,OpP,P-OpP);
 End
  Else
 PeekIdent:='';
End;

Function RegOf(N:String):Integer;
Var
 V,C:Integer;
Begin
 N:=UpStr(N);
 RegOf:=-1;
 If(Length(N)>=2)and(N[1]='R')and(N[2]in['0'..'9'])Then Begin
  Val(Copy(N,2,3),V,C);
  If(C=0)and(V>=0)and(V<=15)Then RegOf:=V;
  Exit;
 End;
 If N='SP'Then RegOf:=13 Else
 If N='LR'Then RegOf:=14 Else
 If N='PC'Then RegOf:=15 Else
 If N='IP'Then RegOf:=12 Else
 If N='FP'Then RegOf:=11 Else
 If N='SL'Then RegOf:=10 Else
 If N='SB'Then RegOf:=9 Else
 If(Length(N)=2)and(N[1]='A')and(N[2]in['1'..'4'])Then RegOf:=Ord(N[2])-Ord('1') Else
 If(Length(N)=2)and(N[1]='V')and(N[2]in['1'..'8'])Then RegOf:=Ord(N[2])-Ord('1')+4;
End;

Function TryReg(Var R:Integer):Boolean;
Var
 N:String;
Begin
 N:=PeekIdent;
 R:=-1;
 If N<>''Then R:=RegOf(N);
 If R>=0 Then Begin
  Inc(OpP,Length(N));
  TryReg:=True;
 End
  Else
 TryReg:=False;
End;

Function GetReg:Integer;
Var
 R:Integer;
Begin
 If Not TryReg(R)Then Begin
  Error('registre attendu');
  R:=0;
 End;
 GetReg:=R;
End;

{ Registre de coprocesseur (C0..C15) ou numero de coprocesseur (P0..P15) }
Function GetCoReg(Prefix:Char):Integer;
Var
 N:String;
 V,C:Integer;
Begin
 N:=UpStr(PeekIdent);
 GetCoReg:=0;
 If(Length(N)>=2)and(N[1]=Prefix)Then Begin
  Val(Copy(N,2,3),V,C);
  If(C=0)and(V>=0)and(V<=15)Then Begin
   Inc(OpP,Length(N));
   GetCoReg:=V;
   Exit;
  End;
 End;
 If Prefix='P'Then Error('coprocesseur attendu (p0..p15)')
              Else Error('registre de coprocesseur attendu (c0..c15)');
End;

{ ---- expressions ---- }

Function ExprOr:LongInt;Forward;

Function LocalRef(N:LongInt;Fwd:Boolean):LongInt;
Var
 K:Integer;
Begin
 LocalRef:=0;
 If Fwd Then Begin
  For K:=LocPos+1 to NumLoc do If LocNum[K]=N Then Begin
   LocalRef:=LocAddr[K];
   Exit;
  End;
 End
  Else
 For K:=LocPos downto 1 do If LocNum[K]=N Then Begin
  LocalRef:=LocAddr[K];
  Exit;
 End;
 ExKnown:=False;
 If Pass=2 Then Begin
  If Fwd Then Error('etiquette locale '+NumStr(N)+'f introuvable')
         Else Error('etiquette locale '+NumStr(N)+'b introuvable');
 End;
End;

Function EscChar(Var P:Integer;Const S:String):Integer;
Var
 C:Char;
 V,K:Integer;
Begin
 C:=S[P];
 Inc(P);
 If C<>'\'Then Begin
  EscChar:=Ord(C);
  Exit;
 End;
 If P>Length(S)Then Begin
  EscChar:=Ord('\');
  Exit;
 End;
 C:=S[P];
 Inc(P);
 Case C of
  'n':EscChar:=10;
  'r':EscChar:=13;
  't':EscChar:=9;
  'b':EscChar:=8;
  'f':EscChar:=12;
  'a':EscChar:=7;
  'e':EscChar:=27;
  'x','X':Begin
   V:=0;
   K:=0;
   While(P<=Length(S))and(K<2)and(UpCase(S[P])in['0'..'9','A'..'F'])do Begin
    If S[P]<='9'Then V:=V*16+Ord(S[P])-48
                Else V:=V*16+Ord(UpCase(S[P]))-55;
    Inc(P);
    Inc(K);
   End;
   EscChar:=V;
  End;
  '0'..'7':Begin
   V:=Ord(C)-48;
   K:=1;
   While(P<=Length(S))and(K<3)and(S[P]in['0'..'7'])do Begin
    V:=V*8+Ord(S[P])-48;
    Inc(P);
    Inc(K);
   End;
   EscChar:=V and 255;
  End;
  Else EscChar:=Ord(C);
 End;
End;

Function Primary:LongInt;
Var
 C:Char;
 V,D:LongInt;
 N:String;
 P,Base:Integer;
 S:PSym;
 Bad:Boolean;
Begin
 Primary:=0;
 C:=PeekCh;
 If C=#0 Then Begin
  Error('operande attendu');
  ExKnown:=False;
  Exit;
 End;
 If C='('Then Begin
  Inc(OpP);
  V:=ExprOr;
  Expect(')');
  Primary:=V;
  Exit;
 End;
 If C=''''Then Begin
  Inc(OpP);
  If OpP>Length(OpS)Then Begin
   Error('caractere attendu');
   Exit;
  End;
  V:=EscChar(OpP,OpS);
  If(OpP<=Length(OpS))and(OpS[OpP]='''')Then Inc(OpP);
  Primary:=V;
  Exit;
 End;
 If C='&'Then Begin { hexadecimal armasm }
  Inc(OpP);
  V:=0;
  Bad:=True;
  While(OpP<=Length(OpS))and(UpCase(OpS[OpP])in['0'..'9','A'..'F'])do Begin
   If OpS[OpP]<='9'Then D:=Ord(OpS[OpP])-48 Else D:=Ord(UpCase(OpS[OpP]))-55;
   V:=Lsl(V,4)or D;
   Inc(OpP);
   Bad:=False;
  End;
  If Bad Then Error('nombre hexadecimal attendu apres &');
  Primary:=V;
  Exit;
 End;
 If C in['0'..'9']Then Begin
  P:=OpP;
  While(P<=Length(OpS))and IsIdChar(OpS[P])do Inc(P);
  N:=UpStr(Copy(OpS,OpP,P-OpP));
  OpP:=P;
  { etiquette locale 1b / 1f }
  If(Length(N)>=2)and(N[Length(N)]in['B','F'])Then Begin
   Bad:=False;
   For P:=1 to Length(N)-1 do If Not(N[P]in['0'..'9'])Then Bad:=True;
   If Not Bad and Not((Length(N)>=3)and(N[1]='0')and(N[2]in['X','B']))Then Begin
    V:=0;
    For P:=1 to Length(N)-1 do V:=V*10+Ord(N[P])-48;
    Primary:=LocalRef(V,N[Length(N)]='F');
    Exit;
   End;
  End;
  Base:=10;
  P:=1;
  If(Length(N)>2)and(N[1]='0')and(N[2]='X')Then Begin
   Base:=16;
   P:=3;
  End
   Else
  If(Length(N)>2)and(N[1]='0')and(N[2]='B')Then Begin
   Base:=2;
   P:=3;
  End
   Else
  If(Length(N)>1)and(N[1]='0')Then Begin
   Base:=8;
   For P:=1 to Length(N)do If Not(N[P]in['0'..'7'])Then Base:=10;
   P:=1;
  End;
  V:=0;
  Bad:=False;
  While P<=Length(N)do Begin
   If N[P]in['0'..'9']Then D:=Ord(N[P])-48 Else
   If N[P]in['A'..'F']Then D:=Ord(N[P])-55
                      Else D:=99;
   If D>=Base Then Bad:=True
   Else If Base=16 Then V:=Lsl(V,4)or D
   Else If Base=2 Then V:=Lsl(V,1)or D
   Else If Base=8 Then V:=Lsl(V,3)or D
   Else V:=V*10+D;
   Inc(P);
  End;
  If Bad Then Error('nombre incorrect : '+N);
  Primary:=V;
  Exit;
 End;
 If IsIdStart(C)Then Begin
  N:=PeekIdent;
  Inc(OpP,Length(N));
  If N='.'Then Begin
   Primary:=LocPtr;
   Exit;
  End;
  If RegOf(N)>=0 Then Begin
   Error('registre inattendu dans une expression : '+N);
   ExKnown:=False;
   Exit;
  End;
  S:=FindSym(N);
  If(S=NIL)or Not S^.Defined Then Begin
   ExKnown:=False;
   If(Pass=2)or TestMode Then Error('symbole indefini : '+N);
   If(S=NIL)and Not TestMode Then S:=AddSym(N);
   Exit;
  End;
  If(Pass=2)and(S^.Kind<>'E')and(S^.Kind<>'S')and Not S^.Seen2 Then ExKnown:=False;
  Primary:=S^.Value;
  Exit;
 End;
 Error('operande incorrect : '+Copy(OpS,OpP,20));
 ExKnown:=False;
 OpP:=Length(OpS)+1;
End;

Function Unary:LongInt;Begin
 If Accept('-')Then Unary:=-Unary Else
 If Accept('+')Then Unary:=Unary Else
 If Accept('~')Then Unary:=not Unary Else
 Unary:=Primary;
End;

Function ExprMul:LongInt;
Var
 V,W:LongInt;
 C:Char;
Begin
 V:=Unary;
 While PeekCh in['*','/','%']do Begin
  C:=PeekCh;
  Inc(OpP);
  W:=Unary;
  If C='*'Then V:=V*W Else
  If W=0 Then Begin
   Error('division par zero');
   V:=0;
  End
   Else
  If C='/'Then V:=V div W
          Else V:=V mod W;
 End;
 ExprMul:=V;
End;

Function ExprAdd:LongInt;
Var
 V:LongInt;
 C:Char;
Begin
 V:=ExprMul;
 While PeekCh in['+','-']do Begin
  C:=PeekCh;
  Inc(OpP);
  If C='+'Then V:=V+ExprMul
          Else V:=V-ExprMul;
 End;
 ExprAdd:=V;
End;

Function ExprShift:LongInt;
Var
 V,W:LongInt;
 C:Char;
Begin
 V:=ExprAdd;
 While(PeekCh in['<','>'])and(OpP<Length(OpS))and(OpS[OpP+1]=OpS[OpP])do Begin
  C:=OpS[OpP];
  Inc(OpP,2);
  W:=ExprAdd;
  If C='<'Then V:=Lsl(V,W)
          Else V:=Asr(V,W);
 End;
 ExprShift:=V;
End;

Function ExprAnd:LongInt;
Var
 V:LongInt;
Begin
 V:=ExprShift;
 While(PeekCh='&')and Not((OpP<Length(OpS))and(OpS[OpP+1]='&'))do Begin
  Inc(OpP);
  V:=V and ExprShift;
 End;
 ExprAnd:=V;
End;

Function ExprXor:LongInt;
Var
 V:LongInt;
Begin
 V:=ExprAnd;
 While PeekCh='^'do Begin
  Inc(OpP);
  V:=V xor ExprAnd;
 End;
 ExprXor:=V;
End;

Function ExprOr:LongInt;
Var
 V:LongInt;
Begin
 V:=ExprXor;
 While(PeekCh='|')do Begin
  Inc(OpP);
  V:=V or ExprXor;
 End;
 ExprOr:=V;
End;

{ Expression ; ExKnown indique si toutes les valeurs sont connues }
Function Expr:LongInt;Begin
 ExKnown:=True;
 Expr:=ExprOr;
End;

{ Expression d'une chaine complete }
Function EvalStr(S:String;Var K:Boolean):LongInt;
Var
 SvS:String;
 SvP:Integer;
 V:LongInt;
Begin
 SvS:=OpS;
 SvP:=OpP;
 OpS:=S;
 OpP:=1;
 V:=Expr;
 If Not AtEnd Then Error('fin d''expression attendue : '+Copy(OpS,OpP,20));
 K:=ExKnown;
 OpS:=SvS;
 OpP:=SvP;
 EvalStr:=V;
End;

{ Immediat : '#' facultatif puis expression }
Function GetImm:LongInt;Begin
 Accept('#');
 GetImm:=Expr;
End;

{ Liste de registres (r0-r3,lr) -> masque }
Function GetRegList:LongInt;
Var
 M:LongInt;
 R1,R2,R:Integer;
Begin
 M:=0;
 Expect('{');
 If Not Accept('}')Then Begin
  Repeat
   R1:=GetReg;
   R2:=R1;
   If Accept('-')Then R2:=GetReg;
   If R2<R1 Then Begin
    Error('intervalle de registres incorrect');
    R2:=R1;
   End;
   For R:=R1 to R2 do M:=M or(LongInt(1)shl R);
  Until Not Accept(',');
  Expect('}');
 End;
 GetRegList:=M;
End;

{ Fin des operandes : rien ne doit rester }
Procedure EndOps;Begin
 If Not AtEnd Then Error('operande en trop : '+Copy(OpS,OpP,30));
End;

{ ================================================================
  Mnemoniques
  ================================================================ }

Function CondOf(S:String):Integer;
Var
 I:Integer;
Begin
 CondOf:=-1;
 If S=''Then Begin
  CondOf:=14;
  Exit;
 End;
 If S='HS'Then S:='CS';
 If S='LO'Then S:='CC';
 For I:=0 to 14 do If CondNames[I]=S Then CondOf:=I;
End;

Const
 { classes }
 MC_DP=1;      { traitement de donnees }
 MC_MUL=2;     { MUL MLA }
 MC_MULL=3;    { UMULL... }
 MC_LDST=4;    { LDR STR }
 MC_LDM=5;     { LDM STM }
 MC_B=6;       { B BL }
 MC_BX=7;      { BX BLX }
 MC_SWI=8;
 MC_MRS=9;
 MC_MSR=10;
 MC_SWP=11;
 MC_CLZ=12;
 MC_BKPT=13;
 MC_ADR=14;
 MC_PUSH=15;   { PUSH POP }
 MC_SHIFT=16;  { LSL LSR ASR ROR RRX }
 MC_NEG=17;
 MC_NOP=18;
 MC_MCR=19;    { MCR MRC }
 MC_CDP=20;
 MC_LDC=21;    { LDC STC }
 NBMNEM=48;

 MnName:Array[1..NBMNEM]of String[5]=(
  'BLX','BL','BX','BIC','BKPT','B',
  'SMULL','SMLAL','SUB','SBC','SWI','SWP','SVC','STR','STM','STC',
  'UMULL','UMLAL','TST','TEQ','RSB','RSC','RRX','ROR',
  'ORR','MOV','MVN','MUL','MLA','MRS','MSR','MCR','MRC',
  'CDP','CLZ','CMP','CMN','EOR','AND','ADD','ADC','ADR',
  'ASR','LSL','LSR','LDR','LDM','LDC');
 MnClass:Array[1..NBMNEM]of Byte=(
  MC_BX,MC_B,MC_BX,MC_DP,MC_BKPT,MC_B,
  MC_MULL,MC_MULL,MC_DP,MC_DP,MC_SWI,MC_SWP,MC_SWI,MC_LDST,MC_LDM,MC_LDC,
  MC_MULL,MC_MULL,MC_DP,MC_DP,MC_DP,MC_DP,MC_SHIFT,MC_SHIFT,
  MC_DP,MC_DP,MC_DP,MC_MUL,MC_MUL,MC_MRS,MC_MSR,MC_MCR,MC_MCR,
  MC_CDP,MC_CLZ,MC_DP,MC_DP,MC_DP,MC_DP,MC_DP,MC_DP,MC_ADR,
  MC_SHIFT,MC_SHIFT,MC_SHIFT,MC_LDST,MC_LDM,MC_LDC);

Var
 { resultat du decodage d'un mnemonique }
 MBase:String[5];
 MClass:Integer;
 MCond:Integer;
 MS:Boolean;            { suffixe S }
 MSuf:String[3];        { B T BT H SH SB D (LDR/STR), mode LDM, L (LDC), B (SWP) }

{ Suffixes permis apres la base selon la classe }
Function SufOk(Cls:Integer;Const Base,S:String):Boolean;Begin
 SufOk:=False;
 Case Cls of
  MC_LDST:SufOk:=(S='B')or(S='T')or(S='BT')or(S='H')or(S='SH')or(S='SB')or(S='D');
  MC_LDM:SufOk:=(S='IA')or(S='IB')or(S='DA')or(S='DB')or(S='FD')or(S='FA')or
                (S='ED')or(S='EA');
  MC_SWP:SufOk:=(S='B');
  MC_LDC:SufOk:=(S='L');
 End;
End;

Function SAllowed(Cls:Integer):Boolean;Begin
 SAllowed:=Cls in[MC_DP,MC_MUL,MC_MULL,MC_SHIFT,MC_NEG];
End;

{ Essaie de decoder Rest (apres la base) : [S][cond][suf] dans divers ordres }
Function ParseRest(Cls:Integer;Const Base:String;Rest:String):Boolean;
Var
 I,J:Integer;
 C,A,B2:String;
Begin
 ParseRest:=False;
 MS:=False;
 MSuf:='';
 MCond:=14;
 If Rest=''Then Begin
  ParseRest:=True;
  Exit;
 End;
 { forme sans condition }
 If SAllowed(Cls)and(Rest='S')Then Begin
  MS:=True;
  ParseRest:=True;
  Exit;
 End;
 If SufOk(Cls,Base,Rest)Then Begin
  MSuf:=Rest;
  ParseRest:=True;
  Exit;
 End;
 { condition au debut : cond[S|suf] }
 If Length(Rest)>=2 Then Begin
  C:=Copy(Rest,1,2);
  A:=Copy(Rest,3,10);
  If CondOf(C)>=0 Then Begin
   If A=''Then Begin
    MCond:=CondOf(C);
    ParseRest:=True;
    Exit;
   End;
   If SAllowed(Cls)and(A='S')Then Begin
    MCond:=CondOf(C);
    MS:=True;
    ParseRest:=True;
    Exit;
   End;
   If SufOk(Cls,Base,A)Then Begin
    MCond:=CondOf(C);
    MSuf:=A;
    ParseRest:=True;
    Exit;
   End;
  End;
 End;
 { condition a la fin : (S|suf)cond }
 If Length(Rest)>=3 Then Begin
  C:=Copy(Rest,Length(Rest)-1,2);
  A:=Copy(Rest,1,Length(Rest)-2);
  If CondOf(C)>=0 Then Begin
   If SAllowed(Cls)and(A='S')Then Begin
    MCond:=CondOf(C);
    MS:=True;
    ParseRest:=True;
    Exit;
   End;
   If SufOk(Cls,Base,A)Then Begin
    MCond:=CondOf(C);
    MSuf:=A;
    ParseRest:=True;
    Exit;
   End;
  End;
 End;
 I:=0;J:=0;B2:='';
End;

{ Decode un mnemonique ARM ; Vrai s'il est connu }
Function DecodeMnem(T:String):Boolean;
Var
 I:Integer;
Begin
 DecodeMnem:=False;
 T:=UpStr(T);
 MClass:=0;
 If(T='PUSH')or(T='POP')Then Begin
  MBase:=T;MClass:=MC_PUSH;MCond:=14;MS:=False;MSuf:='';
  DecodeMnem:=True;
  Exit;
 End;
 If(Length(T)>=4)and((Copy(T,1,4)='PUSH')or(Copy(T,1,3)='POP'))Then Begin
  If Copy(T,1,4)='PUSH'Then MBase:='PUSH' Else MBase:='POP';
  If CondOf(Copy(T,Length(MBase)+1,9))>=0 Then Begin
   MClass:=MC_PUSH;MCond:=CondOf(Copy(T,Length(MBase)+1,9));MS:=False;MSuf:='';
   DecodeMnem:=True;
   Exit;
  End;
 End;
 If Copy(T,1,3)='NOP'Then Begin
  If CondOf(Copy(T,4,9))>=0 Then Begin
   MBase:='NOP';MClass:=MC_NOP;MCond:=CondOf(Copy(T,4,9));MS:=False;MSuf:='';
   DecodeMnem:=True;
  End;
  Exit;
 End;
 If Copy(T,1,3)='NEG'Then Begin
  If ParseRest(MC_NEG,'NEG',Copy(T,4,9))Then Begin
   MBase:='NEG';MClass:=MC_NEG;
   DecodeMnem:=True;
  End;
  Exit;
 End;
 For I:=1 to NBMNEM do
  If Copy(T,1,Length(MnName[I]))=MnName[I]Then
   If ParseRest(MnClass[I],MnName[I],Copy(T,Length(MnName[I])+1,9))Then Begin
    MBase:=MnName[I];
    MClass:=MnClass[I];
    DecodeMnem:=True;
    Exit;
   End;
End;

{ ================================================================
  Litteraux (LDR Rd,=valeur)
  ================================================================ }

{ Choix MOV/MVN (1) ou litteral (2) memorise au passage 1 }
Function Decision(Proposed:Byte):Byte;Begin
 If TestMode Then Begin
  Decision:=Proposed;
  Exit;
 End;
 Inc(DecIdx);
 If DecIdx>MAXDEC Then Begin
  Error('trop de LDR =');
  Decision:=Proposed;
  Exit;
 End;
 If Pass=1 Then Begin
  DecTab[DecIdx]:=Proposed;
  DecTot:=DecIdx;
  Decision:=Proposed;
 End
  Else
 If DecIdx<=DecTot Then Decision:=DecTab[DecIdx]
                   Else Decision:=Proposed;
End;

{ Adresse du litteral Txt (valeur V) dans la reserve courante }
Function LitAddr(Const Txt:String;V:LongInt):LongInt;
Var
 K:Integer;
Begin
 LitAddr:=0;
 K:=PoolStart[CurPool];
 While(K<=NumLit)and(LitText[K]<>Txt)do Inc(K);
 If K>NumLit Then Begin
  If NumLit>=MAXLIT Then Begin
   Error('trop de litteraux');
   Exit;
  End;
  Inc(NumLit);
  K:=NumLit;
  LitText[K]:=Txt;
 End;
 LitVal[K]:=V;
 LitAddr:=PoolAddr[CurPool]+LongInt(K-PoolStart[CurPool])*4;
End;

{ Depose la reserve courante (.ltorg, fin du programme) }
Procedure DumpPool;
Var
 K:Integer;
 A:LongInt;
Begin
 If NumLit<PoolStart[CurPool]Then Exit;
 AlignTo(4);
 A:=LocPtr;
 If(Pass=2)and(A<>PoolAddr[CurPool])Then
  Error('erreur de phase dans la reserve de litteraux');
 PoolAddr[CurPool]:=A;
 For K:=PoolStart[CurPool]to NumLit do Emit32(LitVal[K]);
 If CurPool<MAXPOOL Then Inc(CurPool)
                    Else Error('trop de reserves de litteraux');
 PoolStart[CurPool]:=NumLit+1;
 If Pass=1 Then PoolAddr[CurPool]:=0;
End;

{ ================================================================
  Assemblage ARM (A32)
  ================================================================ }

Var
 InstrAddr:LongInt;  { adresse de l'instruction en cours }

Function CondBits:LongInt;Begin
 CondBits:=LongInt(MCond)shl 28;
End;

{ Decalage : LSL/ASL/LSR/ASR/ROR #n | Rs, ou RRX ; rend les bits 4..11 }
Function GetShift(AllowReg:Boolean;Var Ok:Boolean):LongInt;
Var
 N:String;
 Typ,R:Integer;
 V:LongInt;
Begin
 GetShift:=0;
 Ok:=True;
 N:=UpStr(PeekIdent);
 If N='RRX'Then Begin
  Inc(OpP,3);
  GetShift:=3 shl 5;
  Exit;
 End;
 If(N='LSL')or(N='ASL')Then Typ:=0 Else
 If N='LSR'Then Typ:=1 Else
 If N='ASR'Then Typ:=2 Else
 If N='ROR'Then Typ:=3 Else Begin
  Error('decalage attendu (LSL, LSR, ASR, ROR, RRX)');
  Ok:=False;
  Exit;
 End;
 Inc(OpP,3);
 If(PeekCh<>'#')and TryReg(R)Then Begin
  If Not AllowReg Then Error('decalage par registre interdit ici');
  GetShift:=(LongInt(R)shl 8)or(Typ shl 5)or $10;
  Exit;
 End;
 V:=GetImm;
 Case Typ of
  0:If(V<0)or(V>31)Then Error('decalage LSL hors limites (0..31)');
  1,2:Begin
   If(V<1)or(V>32)Then Error('decalage hors limites (1..32)');
   If V=32 Then V:=0;
  End;
  3:If(V<1)or(V>31)Then Error('decalage ROR hors limites (1..31)');
 End;
 If(Typ=0)and(V=0)Then GetShift:=0
                  Else GetShift:=((V and 31)shl 7)or(Typ shl 5);
End;

{ Operande 2 : #imm (IsImm, ImmV) ou Rm[,decalage] (Enc) }
Procedure GetOp2(Var Enc:LongInt;Var IsImm:Boolean;Var ImmV:LongInt);
Var
 R:Integer;
 Ok:Boolean;
Begin
 IsImm:=False;
 Enc:=0;
 ImmV:=0;
 If(PeekCh<>'#')and TryReg(R)Then Begin
  Enc:=R;
  If Accept(',')Then Enc:=Enc or GetShift(True,Ok);
 End
  Else
 Begin
  IsImm:=True;
  ImmV:=GetImm;
 End;
End;

Const
 OP_AND=0;OP_EOR=1;OP_SUB=2;OP_RSB=3;OP_ADD=4;OP_ADC=5;OP_SBC=6;OP_RSC=7;
 OP_TST=8;OP_TEQ=9;OP_CMP=10;OP_CMN=11;OP_ORR=12;OP_MOV=13;OP_BIC=14;OP_MVN=15;

Function DpOpcode(Const B:String):Integer;Begin
 If B='AND'Then DpOpcode:=OP_AND Else If B='EOR'Then DpOpcode:=OP_EOR Else
 If B='SUB'Then DpOpcode:=OP_SUB Else If B='RSB'Then DpOpcode:=OP_RSB Else
 If B='ADD'Then DpOpcode:=OP_ADD Else If B='ADC'Then DpOpcode:=OP_ADC Else
 If B='SBC'Then DpOpcode:=OP_SBC Else If B='RSC'Then DpOpcode:=OP_RSC Else
 If B='TST'Then DpOpcode:=OP_TST Else If B='TEQ'Then DpOpcode:=OP_TEQ Else
 If B='CMP'Then DpOpcode:=OP_CMP Else If B='CMN'Then DpOpcode:=OP_CMN Else
 If B='ORR'Then DpOpcode:=OP_ORR Else If B='MOV'Then DpOpcode:=OP_MOV Else
 If B='BIC'Then DpOpcode:=OP_BIC Else DpOpcode:=OP_MVN;
End;

{ Assemble une instruction de traitement de donnees }
Procedure EmitDP(Op,Rd,Rn:Integer;S:Boolean;IsImm:Boolean;ImmV,Op2:LongInt);
Var
 Enc,W:LongInt;
 Ok:Boolean;
Begin
 If Op in[OP_TST,OP_TEQ,OP_CMP,OP_CMN]Then Begin
  S:=True;
  Rd:=0;
 End;
 If Op in[OP_MOV,OP_MVN]Then Rn:=0;
 If IsImm Then Begin
  Ok:=EncImm(ImmV,Enc);
  If Not Ok Then Begin
   { instruction complement }
   Case Op of
    OP_MOV:If EncImm(not ImmV,Enc)Then Begin Op:=OP_MVN;Ok:=True;End;
    OP_MVN:If EncImm(not ImmV,Enc)Then Begin Op:=OP_MOV;Ok:=True;End;
    OP_ADD:If EncImm(-ImmV,Enc)Then Begin Op:=OP_SUB;Ok:=True;End;
    OP_SUB:If EncImm(-ImmV,Enc)Then Begin Op:=OP_ADD;Ok:=True;End;
    OP_CMP:If EncImm(-ImmV,Enc)Then Begin Op:=OP_CMN;Ok:=True;End;
    OP_CMN:If EncImm(-ImmV,Enc)Then Begin Op:=OP_CMP;Ok:=True;End;
    OP_AND:If EncImm(not ImmV,Enc)Then Begin Op:=OP_BIC;Ok:=True;End;
    OP_BIC:If EncImm(not ImmV,Enc)Then Begin Op:=OP_AND;Ok:=True;End;
    OP_ADC:If EncImm(not ImmV,Enc)Then Begin Op:=OP_SBC;Ok:=True;End;
    OP_SBC:If EncImm(not ImmV,Enc)Then Begin Op:=OP_ADC;Ok:=True;End;
   End;
   If Not Ok Then Begin
    If ExKnown or(Pass=2)Then Error('constante immediate non codable : 0x'+Hex8(ImmV));
    Enc:=0;
   End;
  End;
  W:=$02000000 or Enc;
 End
  Else
 W:=Op2;
 W:=W or CondBits or(LongInt(Op)shl 21)or(LongInt(Rn)shl 16)or(LongInt(Rd)shl 12);
 If S Then W:=W or $00100000;
 EmitArm(W);
End;

{ Vrai si N est un nom de decalage (forme Rd,Rm,LSL #n) }
Function IsShiftName(N:String):Boolean;Begin
 N:=UpStr(N);
 IsShiftName:=(N='LSL')or(N='ASL')or(N='LSR')or(N='ASR')or(N='ROR')or(N='RRX');
End;

Procedure AsmDP;
Var
 Op,Rd,Rn,R:Integer;
 Op2,ImmV:LongInt;
 IsImm:Boolean;
 SvP:Integer;
Begin
 Op:=DpOpcode(MBase);
 Rd:=0;Rn:=0;
 If Op in[OP_MOV,OP_MVN]Then Begin
  Rd:=GetReg;
  Expect(',');
  GetOp2(Op2,IsImm,ImmV);
 End
  Else
 If Op in[OP_TST,OP_TEQ,OP_CMP,OP_CMN]Then Begin
  Rn:=GetReg;
  Expect(',');
  GetOp2(Op2,IsImm,ImmV);
 End
  Else
 Begin
  Rd:=GetReg;
  Expect(',');
  { forme a deux operandes : Rd,Op2 = Rd,Rd,Op2 }
  SvP:=OpP;
  If(PeekCh<>'#')and TryReg(R)and Accept(',')and Not IsShiftName(PeekIdent)Then Begin
   Rn:=R;
   GetOp2(Op2,IsImm,ImmV);
  End
   Else
  Begin
   OpP:=SvP;
   Rn:=Rd;
   GetOp2(Op2,IsImm,ImmV);
  End;
 End;
 EndOps;
 EmitDP(Op,Rd,Rn,MS,IsImm,ImmV,Op2);
End;

{ LSL LSR ASR ROR RRX Rd,Rm[,#n|Rs] = MOV Rd,Rm,decalage }
Procedure AsmShiftAlias;
Var
 Rd,Rm,Rs,Typ:Integer;
 V,Sh:LongInt;
Begin
 Rd:=GetReg;
 Expect(',');
 If MBase='RRX'Then Begin
  Rm:=GetReg;
  EndOps;
  EmitDP(OP_MOV,Rd,0,MS,False,0,Rm or(3 shl 5));
  Exit;
 End;
 If MBase='LSL'Then Typ:=0 Else If MBase='LSR'Then Typ:=1 Else
 If MBase='ASR'Then Typ:=2 Else Typ:=3;
 Rm:=Rd;
 If(PeekCh<>'#')and TryReg(Rs)Then Begin
  If Accept(',')Then Rm:=Rs
  Else Begin
   { LSL Rd,Rs : Rd = Rd LSL Rs }
   EndOps;
   EmitDP(OP_MOV,Rd,0,MS,False,0,Rm or(LongInt(Rs)shl 8)or(Typ shl 5)or $10);
   Exit;
  End;
 End;
 If(PeekCh<>'#')and TryReg(Rs)Then Begin
  EndOps;
  EmitDP(OP_MOV,Rd,0,MS,False,0,Rm or(LongInt(Rs)shl 8)or(Typ shl 5)or $10);
  Exit;
 End;
 V:=GetImm;
 EndOps;
 Case Typ of
  0:If(V<0)or(V>31)Then Error('decalage LSL hors limites (0..31)');
  1,2:Begin
   If(V<1)or(V>32)Then Error('decalage hors limites (1..32)');
   If V=32 Then V:=0;
  End;
  3:If(V<1)or(V>31)Then Error('decalage ROR hors limites (1..31)');
 End;
 If(Typ=0)and(V=0)Then Sh:=0 Else Sh:=((V and 31)shl 7)or(Typ shl 5);
 EmitDP(OP_MOV,Rd,0,MS,False,0,Rm or Sh);
End;

Procedure AsmMul;
Var
 Rd,Rm,Rs,Rn:Integer;
 W:LongInt;
Begin
 Rd:=GetReg;
 Expect(',');
 Rm:=GetReg;
 Rs:=Rd;
 Rn:=0;
 If Accept(',')Then Rs:=GetReg;
 If MBase='MLA'Then Begin
  Expect(',');
  Rn:=GetReg;
 End;
 EndOps;
 W:=CondBits or $00000090 or(LongInt(Rd)shl 16)or(LongInt(Rn)shl 12)or(LongInt(Rs)shl 8)or Rm;
 If MBase='MLA'Then W:=W or $00200000;
 If MS Then W:=W or $00100000;
 EmitArm(W);
End;

Procedure AsmMull;
Var
 Lo,Hi,Rm,Rs:Integer;
 W:LongInt;
Begin
 Lo:=GetReg;Expect(',');
 Hi:=GetReg;Expect(',');
 Rm:=GetReg;Expect(',');
 Rs:=GetReg;
 EndOps;
 If MBase='UMULL'Then W:=$00800090 Else
 If MBase='UMLAL'Then W:=$00A00090 Else
 If MBase='SMULL'Then W:=$00C00090 Else W:=$00E00090;
 W:=W or CondBits or(LongInt(Hi)shl 16)or(LongInt(Lo)shl 12)or(LongInt(Rs)shl 8)or Rm;
 If MS Then W:=W or $00100000;
 EmitArm(W);
End;

{ ---- LDR / STR ---- }

Procedure AsmLdrLiteral(Rd:Integer;IsLoad:Boolean);
Var
 Txt:String;
 V,E,A,Off:LongInt;
 K:Boolean;
 D:Byte;
Begin
 Txt:=Trim(Copy(OpS,OpP,255));
 V:=Expr;
 K:=ExKnown;
 EndOps;
 If Not IsLoad Then Begin
  Error('STR Rd,= n''existe pas');
  Exit;
 End;
 If K and(EncImm(V,E)or EncImm(not V,E))Then D:=Decision(1)Else D:=Decision(2);
 If D=1 Then Begin
  If EncImm(V,E)Then EmitDP(OP_MOV,Rd,0,False,True,V,0)
                Else EmitDP(OP_MVN,Rd,0,False,True,not V,0);
  Exit;
 End;
 A:=LitAddr(Txt,V);
 Off:=A-(InstrAddr+8);
 If(Pass=2)and((Off>4095)or(Off<-4095))Then
  Error('reserve de litteraux trop loin (ajouter .ltorg)');
 If Off>=0 Then EmitArm(CondBits or $059F0000 or(LongInt(Rd)shl 12)or(Off and $FFF))
           Else EmitArm(CondBits or $051F0000 or(LongInt(Rd)shl 12)or((-Off)and $FFF));
End;

Procedure AsmLdSt;
Var
 Rd,Rd2,Rn,Rm:Integer;
 IsLoad,IsHalf,Pre,WB,Up,RegOff,Ok:Boolean;
 Off,Sh,W,V:LongInt;
 Suf:String;
Begin
 Suf:=MSuf;
 IsLoad:=MBase='LDR';
 IsHalf:=(Suf='H')or(Suf='SH')or(Suf='SB')or(Suf='D');
 If(Not IsLoad)and((Suf='SH')or(Suf='SB'))Then Error('STRSB/STRSH n''existent pas');
 Rd:=GetReg;
 Expect(',');
 If Suf='D'Then Begin
  If Odd(Rd)Then Error('LDRD/STRD : registre pair attendu');
  { second registre facultatif }
  If(PeekCh<>'[')and TryReg(Rd2)Then Begin
   If Rd2<>Rd+1 Then Error('LDRD/STRD : le second registre doit suivre le premier');
   Expect(',');
  End;
 End;
 If Accept('=')Then Begin
  If IsHalf or(Suf<>'')Then Error('LDR Rd,= ne prend pas de suffixe');
  AsmLdrLiteral(Rd,IsLoad);
  Exit;
 End;
 Pre:=True;WB:=False;Up:=True;RegOff:=False;Off:=0;Sh:=0;Rm:=0;Rn:=15;
 If Accept('[')Then Begin
  Rn:=GetReg;
  If Accept(']')Then Begin
   If Accept(',')Then Begin
    Pre:=False;   { post-indexe }
    WB:=False;
    If Accept('#')or Not(PeekCh in['+','-'])and(PeekIdent='')or(PeekCh in['0'..'9'])Then Begin
     Off:=Expr;
    End
     Else
    Begin
     If Accept('-')Then Up:=False Else Accept('+');
     If TryReg(Rm)Then Begin
      RegOff:=True;
      If Accept(',')Then Begin
       If IsHalf Then Error('decalage interdit pour LDRH/STRH');
       Sh:=GetShift(False,Ok);
      End;
     End
      Else
     Begin
      Off:=Expr;
      If Not Up Then Off:=-Off;
      Up:=True;
     End;
    End;
   End
    Else
   Begin
    If Accept('!')Then WB:=True;
   End;
  End
   Else
  Begin
   Expect(',');
   If Accept('#')Then Off:=Expr Else
   Begin
    If Accept('-')Then Up:=False Else Accept('+');
    If TryReg(Rm)Then Begin
     RegOff:=True;
     If Accept(',')Then Begin
      If IsHalf Then Error('decalage interdit pour LDRH/STRH');
      Sh:=GetShift(False,Ok);
     End;
    End
     Else
    Begin
     Off:=Expr;
     If Not Up Then Off:=-Off;
     Up:=True;
    End;
   End;
   Expect(']');
   If Accept('!')Then WB:=True;
  End;
 End
  Else
 Begin
  { etiquette : relatif a PC }
  V:=Expr;
  Rn:=15;
  Off:=V-(InstrAddr+8);
 End;
 EndOps;
 If Not RegOff Then Begin
  If Off<0 Then Begin
   Up:=False;
   Off:=-Off;
  End;
 End;
 If(Suf='T')or(Suf='BT')Then Begin
  If Pre and Not(Not WB and(Off=0)and Not RegOff and(Rn<>15))Then
   Error('LDRT/STRT : adressage post-indexe seulement');
  Pre:=False;
  WB:=True;   { bit W = 1 : acces utilisateur }
 End;
 If IsHalf Then Begin
  If(Not RegOff)and(Off>255)Then Error('deplacement hors limites (0..255)');
  W:=CondBits or $00000090 or(LongInt(Rn)shl 16)or(LongInt(Rd)shl 12);
  If Pre Then W:=W or $01000000;
  If Up Then W:=W or $00800000;
  If WB Then W:=W or $00200000;
  If Suf='H'Then Begin
   W:=W or $20;
   If IsLoad Then W:=W or $00100000;
  End
   Else
  If Suf='SB'Then W:=W or $00100040 Else
  If Suf='SH'Then W:=W or $00100060 Else
  Begin { D }
   If IsLoad Then W:=W or $40 Else W:=W or $60;
  End;
  If RegOff Then W:=W or Rm
  Else W:=W or $00400000 or((Off and $F0)shl 4)or(Off and $F);
 End
  Else
 Begin
  If(Not RegOff)and(Off>4095)Then Error('deplacement hors limites (0..4095)');
  W:=CondBits or $04000000 or(LongInt(Rn)shl 16)or(LongInt(Rd)shl 12);
  If Pre Then W:=W or $01000000;
  If Up Then W:=W or $00800000;
  If(Suf='B')or(Suf='BT')Then W:=W or $00400000;
  If WB Then W:=W or $00200000;
  If IsLoad Then W:=W or $00100000;
  If RegOff Then W:=W or $02000000 or Rm or Sh
            Else W:=W or(Off and $FFF);
 End;
 EmitArm(W);
End;

Procedure AsmLdm;
Var
 Rn:Integer;
 WB,Hat,IsLoad:Boolean;
 M,W:LongInt;
 Md:String;
Begin
 IsLoad:=MBase='LDM';
 Md:=MSuf;
 If Md=''Then Md:='IA';
 If IsLoad Then Begin
  If Md='FD'Then Md:='IA' Else If Md='FA'Then Md:='DA' Else
  If Md='ED'Then Md:='IB' Else If Md='EA'Then Md:='DB';
 End
  Else
 Begin
  If Md='FD'Then Md:='DB' Else If Md='FA'Then Md:='IB' Else
  If Md='ED'Then Md:='DA' Else If Md='EA'Then Md:='IA';
 End;
 Rn:=GetReg;
 WB:=Accept('!');
 Expect(',');
 M:=GetRegList;
 Hat:=Accept('^');
 EndOps;
 If M=0 Then Error('liste de registres vide');
 If Hat and WB and Not(IsLoad and((M and $8000)<>0))Then
  Error('^ avec ! : resultat imprevisible (sauf LDM avec PC)');
 W:=CondBits or $08000000 or(LongInt(Rn)shl 16)or M;
 If(Md='IB')or(Md='DB')Then W:=W or $01000000;
 If(Md='IA')or(Md='IB')Then W:=W or $00800000;
 If Hat Then W:=W or $00400000;
 If WB Then W:=W or $00200000;
 If IsLoad Then W:=W or $00100000;
 EmitArm(W);
End;

Procedure AsmPush;
Var
 M,W:LongInt;
 R,N:Integer;
Begin
 M:=GetRegList;
 EndOps;
 N:=0;
 For R:=0 to 15 do If((M shr R)and 1)<>0 Then Inc(N);
 If N=0 Then Error('liste de registres vide');
 If N=1 Then Begin
  R:=0;
  While((M shr R)and 1)=0 do Inc(R);
  If MBase='PUSH'Then EmitArm(CondBits or $052D0004 or(LongInt(R)shl 12))
                 Else EmitArm(CondBits or $049D0004 or(LongInt(R)shl 12));
  Exit;
 End;
 If MBase='PUSH'Then W:=$092D0000 Else W:=$08BD0000;
 EmitArm(CondBits or W or M);
End;

Function SymIsThumb(Const N:String):Boolean;
Var
 S:PSym;
Begin
 S:=FindSym(N);
 SymIsThumb:=(S<>NIL)and S^.Defined and S^.IsThumb and(S^.Kind='L');
End;

Procedure AsmBranch;
Var
 V,Off:LongInt;
 Nm:String;
 ToThumb:Boolean;
Begin
 Nm:=PeekIdent;
 ToThumb:=(Nm<>'')and SymIsThumb(Nm);
 V:=Expr;
 EndOps;
 Off:=V-(InstrAddr+8);
 If(MBase='BL')and ToThumb Then Begin
  { BL vers du code Thumb : BLX etiquette (ARMv5T) }
  If MCond<>14 Then Error('BLX vers Thumb : inconditionnel seulement');
  If Odd(Off)Then Off:=Off-1;
  EmitArm($FA000000 or(((Off div 2)and 1)shl 24)or((Asr(Off,2))and $FFFFFF));
  Exit;
 End;
 If(Pass=2)and((Off and 3)<>0)Then Error('destination non alignee sur 4 octets');
 If(Pass=2)and((Off<-33554432)or(Off>33554428))Then Error('branchement trop loin');
 If MBase='BL'Then EmitArm(CondBits or $0B000000 or(Asr(Off,2)and $FFFFFF))
              Else EmitArm(CondBits or $0A000000 or(Asr(Off,2)and $FFFFFF));
End;

Procedure AsmBx;
Var
 R:Integer;
 V,Off:LongInt;
Begin
 If TryReg(R)Then Begin
  EndOps;
  If MBase='BX'Then EmitArm(CondBits or $012FFF10 or R)
               Else EmitArm(CondBits or $012FFF30 or R);
  Exit;
 End;
 If MBase='BX'Then Begin
  Error('BX : registre attendu');
  Exit;
 End;
 V:=Expr;
 EndOps;
 If MCond<>14 Then Error('BLX etiquette : inconditionnel seulement');
 Off:=V-(InstrAddr+8);
 If Odd(Off)Then Off:=Off-1;
 EmitArm($FA000000 or(((Off div 2)and 1)shl 24)or(Asr(Off,2)and $FFFFFF));
End;

Procedure AsmSwi;
Var
 V:LongInt;
Begin
 V:=GetImm;
 EndOps;
 If(Pass=2)and((V<0)or(V>$FFFFFF))Then Error('numero SWI hors limites (24 bits)');
 EmitArm(CondBits or $0F000000 or(V and $FFFFFF));
End;

Function PsrOf(Var IsSpsr:Boolean;Var Mask:Integer):Boolean;
Var
 N,F:String;
 I:Integer;
Begin
 PsrOf:=False;
 N:=UpStr(PeekIdent);
 If N=''Then Exit;
 F:='';
 I:=Pos('_',N);
 If I>0 Then Begin
  F:=Copy(N,I+1,10);
  N:=Copy(N,1,I-1);
 End;
 If(N<>'CPSR')and(N<>'SPSR')and(N<>'APSR')Then Exit;
 Inc(OpP,Length(PeekIdent));
 IsSpsr:=N='SPSR';
 Mask:=0;
 If F=''Then Mask:=9 Else
 If F='ALL'Then Mask:=9 Else
 If F='FLG'Then Mask:=8 Else
 If F='CTL'Then Mask:=1 Else
 If F='NZCVQ'Then Mask:=8 Else
 If F='G'Then Mask:=4 Else
 If F='NZCVQG'Then Mask:=12 Else
 For I:=1 to Length(F)do
  Case F[I]of
   'C':Mask:=Mask or 1;
   'X':Mask:=Mask or 2;
   'S':Mask:=Mask or 4;
   'F':Mask:=Mask or 8;
   Else Error('champ de PSR incorrect : '+F);
  End;
 PsrOf:=True;
End;

Procedure AsmMrs;
Var
 Rd,Mask:Integer;
 Sp:Boolean;
Begin
 Rd:=GetReg;
 Expect(',');
 If Not PsrOf(Sp,Mask)Then Error('CPSR ou SPSR attendu');
 EndOps;
 If Sp Then EmitArm(CondBits or $014F0000 or(LongInt(Rd)shl 12))
       Else EmitArm(CondBits or $010F0000 or(LongInt(Rd)shl 12));
End;

Procedure AsmMsr;
Var
 Rm,Mask:Integer;
 Sp:Boolean;
 V,E,W:LongInt;
Begin
 If Not PsrOf(Sp,Mask)Then Error('CPSR_champs ou SPSR_champs attendu');
 Expect(',');
 W:=CondBits or $0120F000 or(LongInt(Mask)shl 16);
 If Sp Then W:=W or $00400000;
 If(PeekCh<>'#')and TryReg(Rm)Then Begin
  EndOps;
  EmitArm(W or Rm);
  Exit;
 End;
 V:=GetImm;
 EndOps;
 If Not EncImm(V,E)Then Begin
  Error('constante immediate non codable : 0x'+Hex8(V));
  E:=0;
 End;
 EmitArm(W or $02000000 or E);
End;

Procedure AsmSwp;
Var
 Rd,Rm,Rn:Integer;
 W:LongInt;
Begin
 Rd:=GetReg;Expect(',');
 Rm:=GetReg;Expect(',');
 Expect('[');Rn:=GetReg;Expect(']');
 EndOps;
 W:=CondBits or $01000090 or(LongInt(Rn)shl 16)or(LongInt(Rd)shl 12)or Rm;
 If MSuf='B'Then W:=W or $00400000;
 EmitArm(W);
End;

Procedure AsmClz;
Var
 Rd,Rm:Integer;
Begin
 Rd:=GetReg;Expect(',');
 Rm:=GetReg;
 EndOps;
 EmitArm(CondBits or $016F0F10 or(LongInt(Rd)shl 12)or Rm);
End;

Procedure AsmBkpt;
Var
 V:LongInt;
Begin
 V:=GetImm;
 EndOps;
 If MCond<>14 Then Error('BKPT : sans condition');
 If(V<0)or(V>$FFFF)Then Error('BKPT : valeur hors limites (0..65535)');
 EmitArm($E1200070 or((V and $FFF0)shl 4)or(V and $F));
End;

Procedure AsmAdr;
Var
 Rd:Integer;
 V,Off:LongInt;
Begin
 Rd:=GetReg;
 Expect(',');
 V:=Expr;
 EndOps;
 Off:=V-(InstrAddr+8);
 If Off>=0 Then EmitDP(OP_ADD,Rd,15,False,True,Off,0)
           Else EmitDP(OP_SUB,Rd,15,False,True,-Off,0);
End;

Procedure AsmNeg;
Var
 Rd,Rm:Integer;
Begin
 Rd:=GetReg;
 Rm:=Rd;
 If Accept(',')Then Rm:=GetReg;
 EndOps;
 EmitDP(OP_RSB,Rd,Rm,MS,True,0,0);
End;

Procedure AsmMcr;
Var
 Cp,Op1,Rd,CRn,CRm,Op2:Integer;
 W:LongInt;
Begin
 Cp:=GetCoReg('P');Expect(',');
 Op1:=GetImm;Expect(',');
 Rd:=GetReg;Expect(',');
 CRn:=GetCoReg('C');Expect(',');
 CRm:=GetCoReg('C');
 Op2:=0;
 If Accept(',')Then Op2:=GetImm;
 EndOps;
 W:=CondBits or $0E000010 or(LongInt(Op1 and 7)shl 21)or(LongInt(CRn)shl 16)or
    (LongInt(Rd)shl 12)or(LongInt(Cp)shl 8)or((Op2 and 7)shl 5)or CRm;
 If MBase='MRC'Then W:=W or $00100000;
 EmitArm(W);
End;

Procedure AsmCdp;
Var
 Cp,Op1,CRd,CRn,CRm,Op2:Integer;
Begin
 Cp:=GetCoReg('P');Expect(',');
 Op1:=GetImm;Expect(',');
 CRd:=GetCoReg('C');Expect(',');
 CRn:=GetCoReg('C');Expect(',');
 CRm:=GetCoReg('C');
 Op2:=0;
 If Accept(',')Then Op2:=GetImm;
 EndOps;
 EmitArm(CondBits or $0E000000 or(LongInt(Op1 and 15)shl 20)or(LongInt(CRn)shl 16)or
         (LongInt(CRd)shl 12)or(LongInt(Cp)shl 8)or((Op2 and 7)shl 5)or CRm);
End;

Procedure AsmLdc;
Var
 Cp,CRd,Rn:Integer;
 Off,W:LongInt;
 Pre,WB,Up:Boolean;
Begin
 Cp:=GetCoReg('P');Expect(',');
 CRd:=GetCoReg('C');Expect(',');
 Expect('[');
 Rn:=GetReg;
 Off:=0;Pre:=True;WB:=False;Up:=True;
 If Accept(']')Then Begin
  If Accept(',')Then Begin
   Pre:=False;
   WB:=True;
   Off:=GetImm;
  End
   Else
  If Accept('!')Then WB:=True;
 End
  Else
 Begin
  Expect(',');
  Off:=GetImm;
  Expect(']');
  If Accept('!')Then WB:=True;
 End;
 EndOps;
 If Off<0 Then Begin
  Up:=False;
  Off:=-Off;
 End;
 If((Off and 3)<>0)or(Off>1020)Then Error('deplacement LDC/STC : multiple de 4, 0..1020');
 W:=CondBits or $0C000000 or(LongInt(Rn)shl 16)or(LongInt(CRd)shl 12)or
    (LongInt(Cp)shl 8)or((Off div 4)and $FF);
 If Pre Then W:=W or $01000000;
 If Up Then W:=W or $00800000;
 If MSuf='L'Then W:=W or $00400000;
 If WB Then W:=W or $00200000;
 If MBase='LDC'Then W:=W or $00100000;
 EmitArm(W);
End;

Procedure DoArm(Mn,Opnd:String);Begin
 OpS:=Opnd;
 OpP:=1;
 If Not DecodeMnem(Mn)Then Begin
  Error('instruction ARM inconnue : '+Mn);
  Exit;
 End;
 Case MClass of
  MC_DP:AsmDP;
  MC_MUL:AsmMul;
  MC_MULL:AsmMull;
  MC_LDST:AsmLdSt;
  MC_LDM:AsmLdm;
  MC_B:AsmBranch;
  MC_BX:AsmBx;
  MC_SWI:AsmSwi;
  MC_MRS:AsmMrs;
  MC_MSR:AsmMsr;
  MC_SWP:AsmSwp;
  MC_CLZ:AsmClz;
  MC_BKPT:AsmBkpt;
  MC_ADR:AsmAdr;
  MC_PUSH:AsmPush;
  MC_SHIFT:AsmShiftAlias;
  MC_NEG:AsmNeg;
  MC_NOP:Begin
   EndOps;
   EmitArm(CondBits or $01A00000);
  End;
  MC_MCR:AsmMcr;
  MC_CDP:AsmCdp;
  MC_LDC:AsmLdc;
 End;
End;

{ ================================================================
  Assemblage Thumb (ARMv4T, BLX de l'ARMv5T)
  ================================================================ }

Procedure TLow(R:Integer);Begin
 If R>7 Then Error('registre bas (r0..r7) attendu');
End;

Procedure TImm(V,Max,Step:LongInt);Begin
 If(V<0)or(V>Max)or((V mod Step)<>0)Then Begin
  If Step>1 Then Error('valeur hors limites (0..'+NumStr(Max)+', multiple de '+NumStr(Step)+')')
            Else Error('valeur hors limites (0..'+NumStr(Max)+')');
 End;
End;

Function TAluOp(Const B:String):Integer;Begin
 If B='AND'Then TAluOp:=0 Else If B='EOR'Then TAluOp:=1 Else
 If B='LSL'Then TAluOp:=2 Else If B='LSR'Then TAluOp:=3 Else
 If B='ASR'Then TAluOp:=4 Else If B='ADC'Then TAluOp:=5 Else
 If B='SBC'Then TAluOp:=6 Else If B='ROR'Then TAluOp:=7 Else
 If B='TST'Then TAluOp:=8 Else If B='NEG'Then TAluOp:=9 Else
 If B='CMP'Then TAluOp:=10 Else If B='CMN'Then TAluOp:=11 Else
 If B='ORR'Then TAluOp:=12 Else If B='MUL'Then TAluOp:=13 Else
 If B='BIC'Then TAluOp:=14 Else If B='MVN'Then TAluOp:=15 Else TAluOp:=-1;
End;

Procedure TLiteral(Rd:Integer);
Var
 Txt:String;
 V,A,Off:LongInt;
 K:Boolean;
 D:Byte;
Begin
 Txt:=Trim(Copy(OpS,OpP,255));
 V:=Expr;
 K:=ExKnown;
 EndOps;
 TLow(Rd);
 If K and(V>=0)and(V<=255)Then D:=Decision(1)Else D:=Decision(2);
 If D=1 Then Begin
  EmitThumb($2000 or(Rd shl 8)or(V and 255));
  Exit;
 End;
 A:=LitAddr(Txt,V);
 Off:=A-((InstrAddr+4)and not LongInt(3));
 If(Pass=2)and((Off<0)or(Off>1020))Then
  Error('reserve de litteraux trop loin ou en arriere (ajouter .ltorg apres)');
 EmitThumb($4800 or(Rd shl 8)or((Off div 4)and 255));
End;

{ LDR/STR... Thumb }
Procedure TLdSt(Const B:String);
Var
 Rd,Rb,Ro:Integer;
 V,Off:LongInt;
 IsLoad:Boolean;
Begin
 IsLoad:=Copy(B,1,3)='LDR';
 Rd:=GetReg;
 TLow(Rd);
 Expect(',');
 If Accept('=')Then Begin
  If B<>'LDR'Then Error('= seulement avec LDR');
  TLiteral(Rd);
  Exit;
 End;
 If Not Accept('[')Then Begin
  { etiquette : LDR Rd,[PC,#] }
  V:=Expr;
  EndOps;
  If B<>'LDR'Then Error('adresse relative a PC : LDR seulement');
  Off:=V-((InstrAddr+4)and not LongInt(3));
  If Pass=2 Then TImm(Off,1020,4);
  EmitThumb($4800 or(Rd shl 8)or((Off div 4)and 255));
  Exit;
 End;
 Rb:=GetReg;
 Off:=0;
 Ro:=-1;
 If Accept(',')Then Begin
  If(PeekCh<>'#')and TryReg(Ro)Then
  Else Off:=GetImm;
 End;
 Expect(']');
 EndOps;
 If Ro>=0 Then Begin
  TLow(Rb);TLow(Ro);
  If B='STR'Then EmitThumb($5000 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='STRB'Then EmitThumb($5400 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='LDR'Then EmitThumb($5800 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='LDRB'Then EmitThumb($5C00 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='STRH'Then EmitThumb($5200 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='LDRSB'Then EmitThumb($5600 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='LDRH'Then EmitThumb($5A00 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  If B='LDRSH'Then EmitThumb($5E00 or(Ro shl 6)or(Rb shl 3)or Rd) Else
  Error('forme Thumb non prise en charge');
  Exit;
 End;
 If(Rb=13)and((B='LDR')or(B='STR'))Then Begin
  TImm(Off,1020,4);
  If IsLoad Then EmitThumb($9800 or(Rd shl 8)or((Off div 4)and 255))
            Else EmitThumb($9000 or(Rd shl 8)or((Off div 4)and 255));
  Exit;
 End;
 If(Rb=15)and(B='LDR')Then Begin
  TImm(Off,1020,4);
  EmitThumb($4800 or(Rd shl 8)or((Off div 4)and 255));
  Exit;
 End;
 TLow(Rb);
 If(B='LDR')or(B='STR')Then Begin
  TImm(Off,124,4);
  If IsLoad Then EmitThumb($6800 or(((Off div 4)and 31)shl 6)or(Rb shl 3)or Rd)
            Else EmitThumb($6000 or(((Off div 4)and 31)shl 6)or(Rb shl 3)or Rd);
 End
  Else
 If(B='LDRB')or(B='STRB')Then Begin
  TImm(Off,31,1);
  If IsLoad Then EmitThumb($7800 or((Off and 31)shl 6)or(Rb shl 3)or Rd)
            Else EmitThumb($7000 or((Off and 31)shl 6)or(Rb shl 3)or Rd);
 End
  Else
 If(B='LDRH')or(B='STRH')Then Begin
  TImm(Off,62,2);
  If IsLoad Then EmitThumb($8800 or(((Off div 2)and 31)shl 6)or(Rb shl 3)or Rd)
            Else EmitThumb($8000 or(((Off div 2)and 31)shl 6)or(Rb shl 3)or Rd);
 End
  Else
 Error('LDRSB/LDRSH Thumb : registre de deplacement seulement');
End;

{ Branchements Thumb }
Procedure TBranch(Const B:String;Cnd:Integer);
Var
 V,Off:LongInt;
Begin
 V:=Expr;
 EndOps;
 Off:=V-(InstrAddr+4);
 If B='BL'Then Begin
  If(Pass=2)and((Off<-4194304)or(Off>4194302)or Odd(Off))Then Error('BL : destination hors limites');
  EmitThumb($F000 or(Asr(Off,12)and $7FF));
  EmitThumb($F800 or(Asr(Off,1)and $7FF));
  Exit;
 End;
 If B='BLX'Then Begin
  Off:=V-((InstrAddr+4)and not LongInt(3));
  If(Pass=2)and((Off and 3)<>0)Then Error('BLX : destination ARM non alignee sur 4');
  EmitThumb($F000 or(Asr(Off,12)and $7FF));
  EmitThumb($E800 or(Asr(Off,1)and $7FE));
  Exit;
 End;
 If(Pass=2)and Odd(Off)Then Error('destination impaire');
 If Cnd=14 Then Begin
  If(Pass=2)and((Off<-2048)or(Off>2046))Then Error('branchement trop loin (-2048..2046)');
  EmitThumb($E000 or(Asr(Off,1)and $7FF));
 End
  Else
 Begin
  If(Pass=2)and((Off<-256)or(Off>254))Then Error('branchement conditionnel trop loin (-256..254)');
  EmitThumb($D000 or(Cnd shl 8)or(Asr(Off,1)and $FF));
 End;
End;

Procedure DoThumb(Mn,Opnd:String);
Var
 T,B:String;
 Rd,Rn,Rm,Op,Cnd:Integer;
 V,M:LongInt;
 S:Boolean;
 SvP:Integer;
Begin
 OpS:=Opnd;
 OpP:=1;
 T:=UpStr(Mn);
 { branchements conditionnels }
 If(T='B')or(T='BAL')Then Begin TBranch('B',14);Exit;End;
 If(T='BL')Then Begin TBranch('BL',14);Exit;End;
 If(Length(T)=3)and(T[1]='B')and(CondOf(Copy(T,2,2))>=0)and(Copy(T,2,2)<>'LX')Then Begin
  TBranch('B',CondOf(Copy(T,2,2)));
  Exit;
 End;
 If T='BX'Then Begin
  Rm:=GetReg;EndOps;
  EmitThumb($4700 or(Rm shl 3));
  Exit;
 End;
 If T='BLX'Then Begin
  If TryReg(Rm)Then Begin
   EndOps;
   EmitThumb($4780 or(Rm shl 3));
  End
   Else
  TBranch('BLX',14);
  Exit;
 End;
 If(T='SWI')or(T='SVC')Then Begin
  V:=GetImm;EndOps;
  TImm(V,255,1);
  EmitThumb($DF00 or(V and 255));
  Exit;
 End;
 If T='BKPT'Then Begin
  V:=GetImm;EndOps;
  TImm(V,255,1);
  EmitThumb($BE00 or(V and 255));
  Exit;
 End;
 If T='NOP'Then Begin
  EndOps;
  EmitThumb($46C0);
  Exit;
 End;
 If(T='PUSH')or(T='POP')Then Begin
  M:=GetRegList;
  EndOps;
  If T='PUSH'Then Begin
   If(M and $BF00)<>0 Then Error('PUSH Thumb : r0..r7 et lr seulement');
   If(M and $4000)<>0 Then M:=(M and 255)or $100;
   EmitThumb($B400 or M);
  End
   Else
  Begin
   If(M and $7F00)<>0 Then Error('POP Thumb : r0..r7 et pc seulement');
   If(M and $8000)<>0 Then M:=(M and 255)or $100;
   EmitThumb($BC00 or M);
  End;
  Exit;
 End;
 If(T='LDMIA')or(T='STMIA')or(T='LDM')or(T='STM')or(T='LDMFD')or(T='STMEA')Then Begin
  Rn:=GetReg;TLow(Rn);
  If Not Accept('!')Then Warning('LDMIA/STMIA Thumb : ''!'' implicite');
  Expect(',');
  M:=GetRegList;
  EndOps;
  If(M and $FF00)<>0 Then Error('registres bas seulement');
  If T[1]='L'Then EmitThumb($C800 or(Rn shl 8)or M)
             Else EmitThumb($C000 or(Rn shl 8)or M);
  Exit;
 End;
 If(T='LDR')or(T='STR')or(T='LDRB')or(T='STRB')or(T='LDRH')or(T='STRH')or
   (T='LDRSB')or(T='LDRSH')Then Begin
  TLdSt(T);
  Exit;
 End;
 If T='ADR'Then Begin
  Rd:=GetReg;TLow(Rd);Expect(',');
  V:=Expr;EndOps;
  V:=V-((InstrAddr+4)and not LongInt(3));
  If Pass=2 Then TImm(V,1020,4);
  EmitThumb($A000 or(Rd shl 8)or((V div 4)and 255));
  Exit;
 End;
 { instructions avec S facultatif }
 B:=T;
 S:=False;
 If(Length(B)=4)and(B[4]='S')and(B<>'ASRS')Then Begin
  B:=Copy(B,1,3);
  S:=True;
 End;
 If T='ASRS'Then B:='ASR';
 If(B='MOV')Then Begin
  Rd:=GetReg;Expect(',');
  If(PeekCh='#')or Not(TryReg(Rm))Then Begin
   V:=GetImm;EndOps;
   TLow(Rd);TImm(V,255,1);
   EmitThumb($2000 or(Rd shl 8)or(V and 255));
   Exit;
  End;
  EndOps;
  If(Rd<8)and(Rm<8)Then EmitThumb($0000 or(Rm shl 3)or Rd)  { LSLS Rd,Rm,#0 }
  Else EmitThumb($4600 or((Rd and 8)shl 4)or(Rm shl 3)or(Rd and 7));
  Exit;
 End;
 If(B='ADD')or(B='SUB')Then Begin
  Rd:=GetReg;Expect(',');
  If(B='ADD')and(Rd=13)Then Begin
   { ADD SP,#imm / ADD SP,SP,#imm }
   SvP:=OpP;
   If TryReg(Rn)Then Begin
    If Rn<>13 Then Error('ADD SP,SP,#imm attendu');
    Expect(',');
   End;
   V:=GetImm;EndOps;
   If V<0 Then Begin
    V:=-V;TImm(V,508,4);
    EmitThumb($B080 or((V div 4)and 127));
   End
    Else
   Begin
    TImm(V,508,4);
    EmitThumb($B000 or((V div 4)and 127));
   End;
   Exit;
  End;
  If(B='SUB')and(Rd=13)Then Begin
   If TryReg(Rn)Then Expect(',');
   V:=GetImm;EndOps;
   TImm(V,508,4);
   EmitThumb($B080 or((V div 4)and 127));
   Exit;
  End;
  If(PeekCh='#')or Not TryReg(Rn)Then Begin
   { ADD Rd,#imm8 }
   V:=GetImm;EndOps;
   TLow(Rd);TImm(V,255,1);
   If B='ADD'Then EmitThumb($3000 or(Rd shl 8)or(V and 255))
             Else EmitThumb($3800 or(Rd shl 8)or(V and 255));
   Exit;
  End;
  If Not Accept(',')Then Begin
   { ADD Rd,Rm (2 operandes) }
   EndOps;
   If(Rd<8)and(Rn<8)Then Begin
    If B='ADD'Then EmitThumb($1800 or(Rn shl 6)or(Rd shl 3)or Rd)
              Else EmitThumb($1A00 or(Rn shl 6)or(Rd shl 3)or Rd);
   End
    Else
   Begin
    If B<>'ADD'Then Error('SUB Thumb : registres bas seulement');
    EmitThumb($4400 or((Rd and 8)shl 4)or(Rn shl 3)or(Rd and 7));
   End;
   Exit;
  End;
  If(B='ADD')and(Rn=13)Then Begin
   V:=GetImm;EndOps;TLow(Rd);TImm(V,1020,4);
   EmitThumb($A800 or(Rd shl 8)or((V div 4)and 255));
   Exit;
  End;
  If(B='ADD')and(Rn=15)Then Begin
   V:=GetImm;EndOps;TLow(Rd);TImm(V,1020,4);
   EmitThumb($A000 or(Rd shl 8)or((V div 4)and 255));
   Exit;
  End;
  TLow(Rd);TLow(Rn);
  If(PeekCh<>'#')and TryReg(Rm)Then Begin
   EndOps;TLow(Rm);
   If B='ADD'Then EmitThumb($1800 or(Rm shl 6)or(Rn shl 3)or Rd)
             Else EmitThumb($1A00 or(Rm shl 6)or(Rn shl 3)or Rd);
   Exit;
  End;
  V:=GetImm;EndOps;
  If(Rd=Rn)and(V>7)Then Begin
   TImm(V,255,1);
   If B='ADD'Then EmitThumb($3000 or(Rd shl 8)or(V and 255))
             Else EmitThumb($3800 or(Rd shl 8)or(V and 255));
   Exit;
  End;
  TImm(V,7,1);
  If B='ADD'Then EmitThumb($1C00 or((V and 7)shl 6)or(Rn shl 3)or Rd)
            Else EmitThumb($1E00 or((V and 7)shl 6)or(Rn shl 3)or Rd);
  Exit;
 End;
 If B='CMP'Then Begin
  Rn:=GetReg;Expect(',');
  If(PeekCh='#')or Not TryReg(Rm)Then Begin
   V:=GetImm;EndOps;TLow(Rn);TImm(V,255,1);
   EmitThumb($2800 or(Rn shl 8)or(V and 255));
   Exit;
  End;
  EndOps;
  If(Rn<8)and(Rm<8)Then EmitThumb($4280 or(Rm shl 3)or Rn)
  Else EmitThumb($4500 or((Rn and 8)shl 4)or(Rm shl 3)or(Rn and 7));
  Exit;
 End;
 If(B='LSL')or(B='LSR')or(B='ASR')Then Begin
  Rd:=GetReg;Expect(',');TLow(Rd);
  Rm:=GetReg;TLow(Rm);
  If Accept(',')Then Begin
   If(PeekCh<>'#')and TryReg(Rn)Then Begin
    { LSL Rd,Rd,Rs }
    EndOps;
    If Rm<>Rd Then Error('Thumb : LSL Rd,Rd,Rs (meme registre)');
    EmitThumb($4000 or(TAluOp(B)shl 6)or(Rn shl 3)or Rd);
    Exit;
   End;
   V:=GetImm;EndOps;
   If B='LSL'Then Begin TImm(V,31,1);Op:=0;End
   Else Begin
    TImm(V,32,1);
    If V=32 Then V:=0;
    If B='LSR'Then Op:=1 Else Op:=2;
   End;
   EmitThumb((Op shl 11)or((V and 31)shl 6)or(Rm shl 3)or Rd);
   Exit;
  End;
  EndOps;
  EmitThumb($4000 or(TAluOp(B)shl 6)or(Rm shl 3)or Rd);
  Exit;
 End;
 If B='NEG'Then Begin
  Rd:=GetReg;Expect(',');Rm:=GetReg;EndOps;
  TLow(Rd);TLow(Rm);
  EmitThumb($4240 or(Rm shl 3)or Rd);
  Exit;
 End;
 If B='RSB'Then Begin
  { RSBS Rd,Rm,#0 = NEG }
  Rd:=GetReg;Expect(',');Rm:=GetReg;Expect(',');V:=GetImm;EndOps;
  If V<>0 Then Error('RSB Thumb : #0 seulement');
  TLow(Rd);TLow(Rm);
  EmitThumb($4240 or(Rm shl 3)or Rd);
  Exit;
 End;
 Op:=TAluOp(B);
 If Op>=0 Then Begin
  Rd:=GetReg;Expect(',');Rm:=GetReg;
  If Accept(',')Then Begin
   Rn:=GetReg;
   If(B='MUL')and(Rn=Rd)Then
   Else If(B='MUL')and(Rm=Rd)Then Rm:=Rn
   Else Error('Thumb : forme a deux registres (Rd,Rm)');
  End;
  EndOps;
  TLow(Rd);TLow(Rm);
  EmitThumb($4000 or(Op shl 6)or(Rm shl 3)or Rd);
  Exit;
 End;
 Error('instruction Thumb inconnue : '+Mn);
End;

{ ================================================================
  Directives
  ================================================================ }

{ Decoupe Ops en arguments separes par des virgules (hors chaines, [], () et accolades) }
Procedure SplitArgs(S:String);
Var
 I,St,Lvl:Integer;
 Q:Char;
Begin
 NArg:=0;
 S:=Trim(S);
 If S=''Then Exit;
 Lvl:=0;Q:=#0;St:=1;I:=1;
 While I<=Length(S)+1 do Begin
  If I<=Length(S)Then Begin
   If Q<>#0 Then Begin
    If S[I]='\'Then Inc(I)
    Else If S[I]=Q Then Q:=#0;
   End
    Else
   If S[I]in['"','''']Then Begin
    If(S[I]='''')and(I+2<=Length(S))and(S[I+2]='''')Then Inc(I,2) { 'c' }
    Else If S[I]='"'Then Q:='"'
    Else If(S[I]='''')and(I+1<=Length(S))Then Inc(I); { 'c sans fermeture }
   End
    Else
   If S[I]in['(','[','{']Then Inc(Lvl)Else
   If S[I]in[')',']','}']Then Dec(Lvl);
  End;
  If(I>Length(S))or((S[I]=',')and(Lvl=0)and(Q=#0))Then Begin
   If NArg<MAXARG Then Begin
    Inc(NArg);
    Args[NArg]:=Trim(Copy(S,St,I-St));
   End
    Else
   Begin
    Error('trop d''arguments');
    Exit;
   End;
   St:=I+1;
  End;
  Inc(I);
 End;
End;

{ Chaine entre guillemets -> octets ; Vrai si A est une chaine }
Function StrBytes(A:String;Var R:String):Boolean;
Var
 P:Integer;
Begin
 StrBytes:=False;
 R:='';
 If(Length(A)<2)or(A[1]<>'"')Then Exit;
 P:=2;
 While(P<=Length(A))and(A[P]<>'"')do R:=R+Chr(EscChar(P,A));
 If P>Length(A)Then Error('guillemet fermant attendu');
 StrBytes:=True;
End;

{ Chaine armasm 'texte' de DCB (plus d'un caractere) }
Function QStrBytes(A:String;Var R:String):Boolean;Begin
 QStrBytes:=False;
 R:='';
 If(Length(A)>=4)and(A[1]='''')and(A[Length(A)]='''')Then Begin
  R:=Copy(A,2,Length(A)-2);
  QStrBytes:=True;
 End;
End;

Procedure DataDir(Size:Integer;Zero:Boolean);
Var
 I,J:Integer;
 V:LongInt;
 K:Boolean;
 R:String;
Begin
 LineFmt:=0;
 For I:=1 to NArg do Begin
  If(Size<=1)and(StrBytes(Args[I],R)or QStrBytes(Args[I],R))Then Begin
   For J:=1 to Length(R)do EmitByte(Ord(R[J]));
   If Zero Then EmitByte(0);
  End
   Else
  If StrBytes(Args[I],R)Then Begin
   { .ascii dans .word : chaque caractere sur la taille }
   For J:=1 to Length(R)do If Size=2 Then Emit16(Ord(R[J]))Else Emit32(Ord(R[J]));
  End
   Else
  Begin
   If Args[I]=''Then Begin
    Error('valeur attendue');
    V:=0;
   End
    Else
   V:=EvalStr(Args[I],K);
   Case Size of
    1:Begin
     If(Pass=2)and((V<-128)or(V>255))Then Warning('valeur tronquee sur 8 bits : '+Args[I]);
     EmitByte(V and 255);
    End;
    2:Begin
     If(Pass=2)and((V<-32768)or(V>65535))Then Warning('valeur tronquee sur 16 bits : '+Args[I]);
     Emit16(V);
    End;
    Else Emit32(V);
   End;
  End;
 End;
End;

Procedure AsciiDir(Zero:Boolean);
Var
 I,J:Integer;
 R:String;
Begin
 LineFmt:=0;
 For I:=1 to NArg do Begin
  If StrBytes(Args[I],R)Then Begin
   For J:=1 to Length(R)do EmitByte(Ord(R[J]));
   If Zero Then EmitByte(0);
  End
   Else Error('chaine "..." attendue');
 End;
End;

Procedure OpenInclude(N:String);Forward;

{ Vrai si D (en majuscules, sans point) est une directive armasm }
Function IsArmasmDir(D:String):Boolean;Begin
 IsArmasmDir:=(D='AREA')or(D='ENTRY')or(D='END')or(D='DCD')or(D='DCDU')or
  (D='DCW')or(D='DCWU')or(D='DCB')or(D='ALIGN')or(D='SPACE')or(D='%')or
  (D='LTORG')or(D='CODE32')or(D='CODE16')or(D='ARM')or(D='THUMB')or
  (D='EXPORT')or(D='GLOBAL')or(D='IMPORT')or(D='EXTERN')or(D='INCLUDE')or
  (D='GET')or(D='PRESERVE8')or(D='REQUIRE8')or(D='PROC')or(D='ENDP')or
  (D='FUNCTION')or(D='ENDFUNC')or(D='EQU')or(D='DCQ')or(D='KEEP');
End;

Procedure SetEntry(V:LongInt;Th:Boolean);Begin
 EntryAddr:=V;
 EntryThumb:=Th;
 EntrySet:=True;
End;

Procedure Directive(D:String;Opnd:String;Lbl:String);
Var
 U:String;
 V,V2,V3,I:LongInt;
 K:Boolean;
 S:PSym;
 R:String;
Begin
 U:=UpStr(D);
 If(Length(U)>0)and(U[1]='.')Then Delete(U,1,1);
 SplitArgs(Opnd);
 If(U='TEXT')or(U='DATA')or(U='BSS')or(U='SECTION')Then Begin
  If ThumbMode Then AlignTo(2)Else AlignTo(4);
 End
  Else
 If U='AREA'Then Begin
  If ThumbMode Then AlignTo(2)Else AlignTo(4);
 End
  Else
 If(U='GLOBAL')or(U='GLOBL')or(U='EXPORT')Then Begin
  For I:=1 to NArg do Begin
   S:=AddSym(Args[I]);
   S^.IsGlobal:=True;
  End;
 End
  Else
 If(U='ARM')or(U='CODE32')Then Begin
  ThumbMode:=False;
  AlignTo(4);
 End
  Else
 If(U='THUMB')or(U='CODE16')Then ThumbMode:=True
  Else
 If U='CODE'Then Begin
  V:=EvalStr(Opnd,K);
  If V=16 Then ThumbMode:=True Else
  If V=32 Then Begin
   ThumbMode:=False;
   AlignTo(4);
  End
   Else Error('.code 16 ou .code 32 attendu');
 End
  Else
 If(U='WORD')or(U='LONG')or(U='4BYTE')or(U='INT')or(U='DCD')or(U='DCDU')Then Begin
  If(U='DCD')Then AlignTo(4);
  DataDir(4,False);
 End
  Else
 If(U='HWORD')or(U='SHORT')or(U='2BYTE')or(U='HALF')or(U='DCW')or(U='DCWU')Then Begin
  If(U='DCW')Then AlignTo(2);
  DataDir(2,False);
 End
  Else
 If(U='BYTE')or(U='DCB')Then DataDir(1,False)
  Else
 If U='ASCII'Then AsciiDir(False)
  Else
 If(U='ASCIZ')or(U='STRING')Then AsciiDir(True)
  Else
 If(U='ALIGN')or(U='BALIGN')or(U='P2ALIGN')Then Begin
  If NArg=0 Then V:=-1 Else V:=EvalStr(Args[1],K);
  If D[1]='.'Then Begin
   If U='BALIGN'Then Begin
    If V<0 Then V:=4;
   End
    Else
   Begin { .align et .p2align : puissance de 2 }
    If V<0 Then V:=2;
    If(V>16)Then Begin
     Error('alignement trop grand');
     V:=2;
    End;
    V:=LongInt(1)shl V;
   End;
  End
   Else
  If V<0 Then V:=4;      { ALIGN armasm : en octets }
  If(V<1)or(V>65536)Then Error('alignement incorrect')
  Else Begin
   LineFmt:=0;
   If(NArg>=2)and(Args[2]<>'')Then Begin
    V2:=EvalStr(Args[2],K);
    While(LocPtr mod V)<>0 do EmitByte(V2 and 255);
   End
    Else AlignTo(V);
  End;
 End
  Else
 If(U='EQU')or(U='SET')or(U='EQUIV')Then Begin
  If D[1]='.'Then Begin
   If NArg<2 Then Error('.equ nom, valeur attendu')
   Else Begin
    V:=EvalStr(Args[2],K);
    If U='SET'Then DefSym(Args[1],V,'S')Else DefSym(Args[1],V,'E');
   End;
  End
   Else
  Begin { nom EQU valeur (armasm) }
   If Lbl=''Then Error('EQU : nom attendu')
   Else Begin
    V:=EvalStr(Opnd,K);
    DefSym(Lbl,V,'E');
   End;
  End;
 End
  Else
 If U='ORG'Then Begin
  V:=EvalStr(Opnd,K);
  If V<LocPtr Then Error('.org en arriere ('+Hex8(V)+' < '+Hex8(LocPtr)+')')
  Else While LocPtr<V do EmitByte(0);
  LineFmt:=0;
 End
  Else
 If(U='SPACE')or(U='SKIP')or(U='ZERO')or(U='%')Then Begin
  If NArg=0 Then Error('taille attendue')
  Else Begin
   V:=EvalStr(Args[1],K);
   V2:=0;
   If NArg>=2 Then V2:=EvalStr(Args[2],K);
   If(V<0)or(V>MAXIMG)Then Error('taille incorrecte')
   Else For I:=1 to V do EmitByte(V2 and 255);
   LineFmt:=0;
  End;
 End
  Else
 If U='FILL'Then Begin
  { .fill nombre, taille, valeur }
  If NArg=0 Then Error('.fill nombre[, taille[, valeur]] attendu')
  Else Begin
   V:=EvalStr(Args[1],K);
   V2:=1;V3:=0;
   If NArg>=2 Then V2:=EvalStr(Args[2],K);
   If NArg>=3 Then V3:=EvalStr(Args[3],K);
   If(V<0)or(V>MAXIMG)or Not(V2 in[1,2,4])Then Error('.fill incorrect')
   Else For I:=1 to V do
    Case V2 of
     1:EmitByte(V3 and 255);
     2:Emit16(V3);
     Else Emit32(V3);
    End;
   LineFmt:=0;
  End;
 End
  Else
 If(U='LTORG')or(U='POOL')Then DumpPool
  Else
 If(U='INCLUDE')or(U='GET')Then Begin
  R:=Trim(Opnd);
  If(Length(R)>=2)and(R[1]='"')and(R[Length(R)]='"')Then R:=Copy(R,2,Length(R)-2);
  OpenInclude(R);
 End
  Else
 If U='END'Then Begin
  If(D[1]<>'.')and(Trim(Opnd)<>'')Then Begin
   V:=EvalStr(Opnd,K);
   SetEntry(V,SymIsThumb(Trim(Opnd)));
  End;
  Ended:=True;
 End
  Else
 If U='ENTRY'Then Begin
  SetEntry(LocPtr,ThumbMode);
 End
  Else
 If(U='TYPE')or(U='SIZE')or(U='SYNTAX')or(U='CPU')or(U='ARCH')or(U='FPU')or
   (U='FILE')or(U='THUMB_FUNC')or(U='FUNC')or(U='ENDFUNC')or(U='IDENT')or
   (U='EABI_ATTRIBUTE')or(U='EXTERN')or(U='WEAK')or(U='IMPORT')or
   (U='PRESERVE8')or(U='REQUIRE8')or(U='PROC')or(U='ENDP')or(U='FUNCTION')or
   (U='KEEP')or(U='OBJECT_ARCH')or(U='ARM_ARCH')or(U='LIST')or(U='NOLIST')Then Begin
  { ignorees }
 End
  Else
 Error('directive inconnue : '+D);
End;

{ ================================================================
  Lecture du source et traitement des lignes
  ================================================================ }

{ Retire les commentaires (@ // ; /* */) hors des chaines }
Function StripComment(L:String):String;
Var
 I:Integer;
 Q:Char;
 R:String;
Begin
 R:='';
 Q:=#0;
 I:=1;
 While I<=Length(L)do Begin
  If InBlockCmt Then Begin
   If(L[I]='*')and(I<Length(L))and(L[I+1]='/')Then Begin
    InBlockCmt:=False;
    Inc(I,2);
    R:=R+' ';
   End
    Else Inc(I);
  End
   Else
  If Q<>#0 Then Begin
   R:=R+L[I];
   If(L[I]='\')and(I<Length(L))Then Begin
    Inc(I);
    R:=R+L[I];
   End
    Else
   If L[I]=Q Then Q:=#0;
   Inc(I);
  End
   Else
  Begin
   If L[I]='"'Then Begin
    Q:='"';
    R:=R+L[I];
    Inc(I);
   End
    Else
   If(L[I]='''')Then Begin
    { constante caractere 'c' ou 'c }
    R:=R+L[I];
    Inc(I);
    If I<=Length(L)Then Begin
     If(L[I]='\')and(I<Length(L))Then Begin
      R:=R+L[I]+L[I+1];
      Inc(I,2);
     End
      Else
     Begin
      R:=R+L[I];
      Inc(I);
     End;
    End;
   End
    Else
   If(L[I]='@')or(L[I]=';')Then I:=Length(L)+1
   Else If(L[I]='/')and(I<Length(L))and(L[I+1]='/')Then I:=Length(L)+1
   Else If(L[I]='/')and(I<Length(L))and(L[I+1]='*')Then Begin
    InBlockCmt:=True;
    Inc(I,2);
   End
    Else
   Begin
    R:=R+L[I];
    Inc(I);
   End;
  End;
 End;
 StripComment:=R;
End;

{ Premier mot de S (jusqu'a un blanc) }
Function FirstWord(Var S:String):String;
Var
 I:Integer;
Begin
 S:=Trim(S);
 I:=1;
 While(I<=Length(S))and Not(S[I]in[' ',#9])do Inc(I);
 FirstWord:=Copy(S,1,I-1);
 S:=Trim(Copy(S,I,255));
End;

Function IsKnownOp(W:String):Boolean;
Var
 U:String;
Begin
 U:=UpStr(W);
 IsKnownOp:=False;
 If U=''Then Exit;
 If U[1]='.'Then Begin
  IsKnownOp:=True;
  Exit;
 End;
 If IsArmasmDir(U)Then Begin
  IsKnownOp:=True;
  Exit;
 End;
 If DecodeMnem(U)Then IsKnownOp:=True;
End;

Procedure DefLabel(N:String);
Var
 V:LongInt;
 C,Ok:Integer;
Begin
 If(N<>'')and(N[1]in['0'..'9'])Then Begin
  Val(N,V,C);
  If C<>0 Then Begin
   Error('etiquette locale incorrecte : '+N);
   Exit;
  End;
  Inc(LocPos);
  If Pass=1 Then Begin
   If LocPos>MAXLOC Then Begin
    Error('trop d''etiquettes locales');
    Exit;
   End;
   NumLoc:=LocPos;
   LocNum[LocPos]:=V;
   LocAddr[LocPos]:=LocPtr;
  End
   Else
  If LocPos<=NumLoc Then Begin
   If LocAddr[LocPos]<>LocPtr Then Error('erreur de phase sur l''etiquette locale '+N);
   LocAddr[LocPos]:=LocPtr;
  End;
  Ok:=0;
  Exit;
 End;
 DefSym(N,LocPtr,'L');
End;

{ Traite une ligne (sans commentaire) }
Procedure DoLine(Raw:String);
Var
 S,W,W2,Rest,Lbl:String;
 I:Integer;
 Col1:Boolean;
 V:LongInt;
 K:Boolean;
Begin
 S:=StripComment(Raw);
 Col1:=(Length(S)>0)and Not(S[1]in[' ',#9]);
 S:=Trim(S);
 Lbl:='';
 { etiquettes 'nom:' (plusieurs possibles) }
 Repeat
  I:=1;
  While(I<=Length(S))and IsIdChar(S[I])do Inc(I);
  If(I>1)and(I<=Length(S))and(S[I]=':')Then Begin
   Lbl:=Copy(S,1,I-1);
   DefLabel(Lbl);
   S:=Trim(Copy(S,I+1,255));
   Col1:=False;
  End
   Else Break;
 Until S='';
 If S=''Then Exit;
 W:=FirstWord(S);
 { nom = valeur }
 If(Length(S)>0)and(S[1]='=')and(W<>'')and IsIdStart(W[1])Then Begin
  V:=EvalStr(Copy(S,2,255),K);
  DefSym(W,V,'S');
  Exit;
 End;
 If(Length(W)>1)and(Pos('=',W)>1)Then Begin
  I:=Pos('=',W);
  V:=EvalStr(Copy(W,I+1,255)+' '+S,K);
  DefSym(Copy(W,1,I-1),V,'S');
  Exit;
 End;
 { style armasm : nom en colonne 1 sans deux-points }
 If Col1 and Not IsKnownOp(W)Then Begin
  Rest:=S;
  W2:=UpStr(FirstWord(Rest));
  If(W2='EQU')or(W2='RN')or(W2='SETA')Then Begin
   If W2='RN'Then Begin
    Error('RN n''est pas pris en charge');
    Exit;
   End;
   V:=EvalStr(Rest,K);
   DefSym(W,V,'E');
   Exit;
  End;
  If W[1]in['0'..'9']Then Begin
   Error('instruction inconnue : '+W);
   Exit;
  End;
  DefLabel(W);
  If S=''Then Exit;
  W:=FirstWord(S);
 End
  Else
 If Col1 and(UpStr(W)<>'END')Then Begin
  { nom EQU valeur meme si le nom ressemble a une instruction }
  Rest:=S;
  W2:=UpStr(FirstWord(Rest));
  If W2='EQU'Then Begin
   V:=EvalStr(Rest,K);
   DefSym(W,V,'E');
   Exit;
  End;
 End;
 If(W[1]='.')or IsArmasmDir(UpStr(W))Then Begin
  Directive(W,S,Lbl);
  Exit;
 End;
 InstrAddr:=LocPtr;
 If ThumbMode Then DoThumb(W,S)
              Else DoArm(W,S);
End;

{ ---- listing ---- }

Procedure ListLine(Const Src:String);
Var
 C:String;
 I,N:Integer;
Begin
 If Not WantLst or(Pass<>2)or TestMode Then Exit;
 C:='';
 N:=LineCnt;
 If N>16 Then N:=16;
 If N>0 Then Begin
  If(LineFmt=4)and(N>=4)Then Begin
   For I:=0 to(N div 4)-1 do
    C:=C+Hex2(LineBuf[I*4+3])+Hex2(LineBuf[I*4+2])+Hex2(LineBuf[I*4+1])+Hex2(LineBuf[I*4])+' ';
  End
   Else
  If(LineFmt=2)and(N>=2)Then Begin
   For I:=0 to(N div 2)-1 do C:=C+Hex2(LineBuf[I*2+1])+Hex2(LineBuf[I*2])+' ';
  End
   Else
  Begin
   If N>8 Then N:=8;
   For I:=0 to N-1 do C:=C+Hex2(LineBuf[I]);
   If LineCnt>8 Then C:=C+'+';
  End;
 End;
 While Length(C)<18 do C:=C+' ';
 If LineCnt>0 Then Write(Lst,CurLine:5,' ',Hex8(LineAddr),' ',C,' ')
              Else Write(Lst,CurLine:5,' ',' ':8,' ',C,' ');
 WriteLn(Lst,Src);
 If LineErr<>''Then WriteLn(Lst,'*** erreur : ',LineErr);
End;

Procedure OpenInclude(N:String);
Var
 I:Integer;
 P:String;
Begin
 If IncDepth>=MAXINC Then Begin
  Error('.include : plus de '+NumStr(MAXINC)+' niveaux d''inclusion');
  Exit;
 End;
 P:=N;
 If Not FileExists(P)Then P:=DirOf(SrcNm[1])+N;
 If Not FileExists(P)Then Begin
  Error('fichier inclus introuvable : '+N);
  Exit;
 End;
 For I:=1 to IncDepth do If UpStr(SrcNm[I])=UpStr(P)Then Begin
  Error('inclusion circulaire de '+N);
  Exit;
 End;
 Inc(IncDepth);
 Assign(SrcF[IncDepth],P);
 FileMode:=0;
 Reset(SrcF[IncDepth]);
 FileMode:=2;
 If IOResult<>0 Then Begin
  Dec(IncDepth);
  Error('impossible d''ouvrir '+N);
  Exit;
 End;
 SrcNm[IncDepth]:=P;
 SrcLn[IncDepth]:=0;
End;

Procedure DoPass;
Var
 L:String;
 Sv:Integer;
Begin
 LocPtr:=Origin;
 ThumbMode:=False;
 LocPos:=0;
 DecIdx:=0;
 NumLit:=0;
 CurPool:=0;
 PoolStart[0]:=1;
 Ended:=False;
 InBlockCmt:=False;
 RangeErr:=False;
 IncDepth:=1;
 Assign(SrcF[1],SrcName);
 FileMode:=0;
 Reset(SrcF[1]);
 FileMode:=2;
 SrcNm[1]:=SrcName;
 SrcLn[1]:=0;
 While(IncDepth>0)and Not Ended do Begin
  If Eof(SrcF[IncDepth])Then Begin
   Close(SrcF[IncDepth]);
   Dec(IncDepth);
   Continue;
  End;
  ReadLn(SrcF[IncDepth],L);
  Inc(SrcLn[IncDepth]);
  CurFile:=SrcNm[IncDepth];
  CurLine:=SrcLn[IncDepth];
  CurSrc:=L;
  LineCnt:=0;
  LineFmt:=0;
  LineAddr:=LocPtr;
  LineErr:='';
  Sv:=IncDepth;
  DoLine(L);
  If Sv=IncDepth Then ListLine(L)
  Else Begin
   { la ligne .include est listee avant le fichier inclus }
   CurFile:=SrcNm[Sv];
   CurLine:=SrcLn[Sv];
   ListLine(L);
  End;
 End;
 While IncDepth>0 do Begin
  Close(SrcF[IncDepth]);
  Dec(IncDepth);
 End;
 { reserve de litteraux finale }
 LineCnt:=0;
 LineFmt:=4;
 LineAddr:=LocPtr;
 LineErr:='';
 CurLine:=0;
 CurSrc:='(reserve de litteraux finale)';
 If NumLit>=PoolStart[CurPool]Then Begin
  DumpPool;
  If WantLst and(Pass=2)Then WriteLn(Lst,'      ',Hex8(LineAddr),' (reserve de litteraux finale, ',LocPtr-LineAddr,' octets)');
 End;
End;

{ ================================================================
  Sorties
  ================================================================ }

Procedure PutL(Var F:File;V:LongInt);
Var
 B:Array[0..3]of Byte;
Begin
 B[0]:=V and 255;
 B[1]:=(V shr 8)and 255;
 B[2]:=(V shr 16)and 255;
 B[3]:=(V shr 24)and 255;
 BlockWrite(F,B,4);
End;

Procedure PutW(Var F:File;V:LongInt);
Var
 B:Array[0..1]of Byte;
Begin
 B[0]:=V and 255;
 B[1]:=(V shr 8)and 255;
 BlockWrite(F,B,2);
End;

Function ImageSize:LongInt;Begin
 If HighAddr<Origin Then ImageSize:=0
                    Else ImageSize:=HighAddr-Origin+1;
End;

Procedure WriteBin;
Var
 F:File;
Begin
 If Not OpenFileOut(F,BinName)Then Begin
  Inc(ErrCount);
  Exit;
 End;
 If ImageSize>0 Then BlockWrite(F,Image^[0],ImageSize);
 Close(F);
 If IOResult<>0 Then Begin
  WriteLn('Erreur d''ecriture : ',BinName);
  Inc(ErrCount);
 End;
End;

Procedure WriteElf;
Var
 F:File;
 Ent,Off,I:LongInt;
 Z:Array[0..255]of Byte;
 S:PSym;
Begin
 If Not OpenFileOut(F,ElfName)Then Begin
  Inc(ErrCount);
  Exit;
 End;
 { point d'entree : _start, ENTRY, END etiquette, sinon l'origine }
 S:=FindSym('_start');
 If(S<>NIL)and S^.Defined Then Begin
  Ent:=S^.Value;
  If S^.IsThumb Then Ent:=Ent or 1;
 End
  Else
 If EntrySet Then Begin
  Ent:=EntryAddr;
  If EntryThumb Then Ent:=Ent or 1;
 End
  Else Ent:=Origin;
 Off:=$1000+(Origin and $FFF);
 FillChar(Z,SizeOf(Z),0);
 { en-tete ELF32 (52 octets) }
 Z[0]:=$7F;Z[1]:=Ord('E');Z[2]:=Ord('L');Z[3]:=Ord('F');
 Z[4]:=1;   { ELFCLASS32 }
 Z[5]:=1;   { petit-boutiste }
 Z[6]:=1;   { EV_CURRENT }
 BlockWrite(F,Z,16);
 PutW(F,2);           { ET_EXEC }
 PutW(F,40);          { EM_ARM }
 PutL(F,1);           { e_version }
 PutL(F,Ent);         { e_entry }
 PutL(F,52);          { e_phoff }
 PutL(F,0);           { e_shoff }
 PutL(F,$05000200);   { e_flags : EABI 5, flottant logiciel }
 PutW(F,52);          { e_ehsize }
 PutW(F,32);          { e_phentsize }
 PutW(F,1);           { e_phnum }
 PutW(F,40);          { e_shentsize }
 PutW(F,0);           { e_shnum }
 PutW(F,0);           { e_shstrndx }
 { en-tete de programme PT_LOAD (32 octets) }
 PutL(F,1);           { PT_LOAD }
 PutL(F,Off);         { p_offset }
 PutL(F,Origin);      { p_vaddr }
 PutL(F,Origin);      { p_paddr }
 PutL(F,ImageSize);   { p_filesz }
 PutL(F,ImageSize);   { p_memsz }
 PutL(F,7);           { PF_R+PF_W+PF_X }
 PutL(F,$1000);       { p_align }
 { remplissage jusqu'a p_offset }
 I:=84;
 While I<Off do Begin
  If Off-I>=256 Then Begin
   BlockWrite(F,Z,256);
   Inc(I,256);
  End
   Else
  Begin
   BlockWrite(F,Z,Off-I);
   I:=Off;
  End;
 End;
 If ImageSize>0 Then BlockWrite(F,Image^[0],ImageSize);
 Close(F);
 If IOResult<>0 Then Begin
  WriteLn('Erreur d''ecriture : ',ElfName);
  Inc(ErrCount);
 End;
End;

{ Table des symboles triee (listing) }
Procedure ListSymbols;
Var
 Arr:Array[1..2048]of PSym;
 N,I,J:Integer;
 P,T:PSym;
 K:String;
Begin
 N:=0;
 For I:=0 to HASHSZ-1 do Begin
  P:=SymHash[I];
  While P<>NIL do Begin
   If N<2048 Then Begin
    Inc(N);
    Arr[N]:=P;
   End;
   P:=P^.Next;
  End;
 End;
 For I:=2 to N do Begin
  T:=Arr[I];
  J:=I-1;
  While(J>=1)and(UpStr(Arr[J]^.Name)>UpStr(T^.Name))do Begin
   Arr[J+1]:=Arr[J];
   Dec(J);
  End;
  Arr[J+1]:=T;
 End;
 WriteLn(Lst);
 WriteLn(Lst,'Table des symboles (',N,')');
 WriteLn(Lst);
 For I:=1 to N do Begin
  P:=Arr[I];
  If Not P^.Defined Then K:='indefini' Else
  If P^.Kind='E'Then K:='constante' Else
  If P^.Kind='S'Then K:='variable' Else
  If P^.IsThumb Then K:='etiquette Thumb' Else K:='etiquette ARM';
  If P^.IsGlobal Then K:=K+', globale';
  WriteLn(Lst,P^.Name,' ':1+(24-Length(P^.Name))*Ord(Length(P^.Name)<24),Hex8(P^.Value),'  ',K);
 End;
End;

{ ================================================================
  Table d'essais (/TEST) : instruction -> mot attendu
  (verifiee avec llvm-mc -triple=armv5te / thumbv4t et l'ARM ARM)
  ================================================================ }

Const
 NBTEST=102;
 { mode (A = ARM, T = Thumb) | instruction (assemblee en 0x8000) | mot attendu }
 TstTab:Array[1..NBTEST]of String[48]=(
  { traitement de donnees }
  'A|mov r0, #4|E3A00004',
  'A|mov r1, r2|E1A01002',
  'A|movs r3, #0xFF000000|E3B034FF',
  'A|mvn r0, #0|E3E00000',
  'A|mov r0, #-1|E3E00000',
  'A|add r0, r1, r2|E0810002',
  'A|add r0, r1, #1024|E2810B01',
  'A|addeq r2, r2, #1|02822001',
  'A|adds r4, r5, r6, lsl #2|E0954106',
  'A|sub r0, r0, #1|E2400001',
  'A|subs r1, r1, r2, asr r3|E0511352',
  'A|rsb r0, r1, #0|E2610000',
  'A|and r0, r0, #0xFF|E20000FF',
  'A|bic r0, r0, #0x0F|E3C0000F',
  'A|orr r0, r0, r1, lsr #8|E1800421',
  'A|eor r1, r1, r1|E0211001',
  'A|cmp r0, #10|E350000A',
  'A|cmn r0, #1|E3700001',
  'A|tst r1, #1|E3110001',
  'A|teq r2, r3|E1320003',
  'A|adc r0, r0, #0|E2A00000',
  'A|sbc r1, r2, r3|E0C21003',
  'A|mov r0, r1, ror #16|E1A00861',
  'A|mov r0, r1, rrx|E1A00061',
  'A|add r0, #8|E2800008',
  'A|lsl r0, r1, #3|E1A00181',
  'A|asrs r2, r3, #1|E1B020C3',
  'A|nop|E1A00000',
  'A|cmp r0, #-5|E3700005',
  { multiplications }
  'A|mul r0, r1, r2|E0000291',
  'A|mla r0, r1, r2, r3|E0203291',
  'A|muls r4, r5, r6|E0140695',
  'A|umull r0, r1, r2, r3|E0810392',
  'A|smlal r4, r5, r6, r7|E0E54796',
  { chargements et rangements }
  'A|ldr r0, [r1]|E5910000',
  'A|ldr r0, [r1, #4]|E5910004',
  'A|ldr r0, [r1, #-4]!|E5310004',
  'A|ldr r0, [r1], #4|E4910004',
  'A|str r2, [r3, r4]|E7832004',
  'A|str r2, [r3, -r4, lsl #2]|E7032104',
  'A|ldrb r0, [r1, #1]|E5D10001',
  'A|strb r0, [r1], #1|E4C10001',
  'A|ldrh r0, [r1, #2]|E1D100B2',
  'A|strh r0, [r1]|E1C100B0',
  'A|ldrsb r0, [r1, #-1]|E15100D1',
  'A|ldrsh r2, [r3, r4]|E19320F4',
  'A|ldrd r0, [r2, #8]|E1C200D8',
  'A|ldrt r0, [r1], #4|E4B10004',
  'A|ldreqb r0, [r1]|05D10000',
  'A|ldrbeq r0, [r1]|05D10000',
  'A|ldmia r0!, {r1-r3}|E8B0000E',
  'A|stmfd sp!, {r4-r6, lr}|E92D4070',
  'A|ldmfd sp!, {r4-r6, pc}|E8BD8070',
  'A|push {r0}|E52D0004',
  'A|pop {r1}|E49D1004',
  'A|push {r4, lr}|E92D4010',
  'A|swp r0, r1, [r2]|E1020091',
  { branchements et divers }
  'A|b .|EAFFFFFE',
  'A|bl .+8|EB000000',
  'A|bne .-8|1AFFFFFC',
  'A|bx lr|E12FFF1E',
  'A|blx r3|E12FFF33',
  'A|swi 0x123456|EF123456',
  'A|svc #0|EF000000',
  'A|mrs r0, cpsr|E10F0000',
  'A|msr cpsr_fc, r0|E129F000',
  'A|msr cpsr_f, #0xF0000000|E328F20F',
  'A|clz r0, r1|E16F0F11',
  { Thumb }
  'T|movs r0, #42|202A',
  'T|mov r8, r9|46C8',
  'T|adds r0, r1, r2|1888',
  'T|adds r0, r1, #3|1CC8',
  'T|adds r0, #200|30C8',
  'T|subs r1, #1|3901',
  'T|subs r0, r1, r2|1A88',
  'T|cmp r0, #10|280A',
  'T|cmp r0, r1|4288',
  'T|cmp r8, r1|4588',
  'T|lsls r0, r1, #3|00C8',
  'T|lsrs r0, r1, #31|0FC8',
  'T|asrs r2, r3|411A',
  'T|ands r0, r1|4008',
  'T|orrs r0, r1|4308',
  'T|muls r0, r1|4348',
  'T|negs r0, r1|4248',
  'T|mvns r0, r1|43C8',
  'T|bx lr|4770',
  'T|blx r3|4798',
  'T|ldr r0, [r1, #4]|6848',
  'T|str r0, [r1, r2]|5088',
  'T|ldrb r0, [r1, #1]|7848',
  'T|ldrh r0, [r1, #2]|8848',
  'T|ldr r0, [sp, #8]|9802',
  'T|ldrsh r0, [r1, r2]|5E88',
  'T|push {r4, lr}|B510',
  'T|pop {r4, pc}|BD10',
  'T|ldmia r0!, {r1, r2}|C806',
  'T|add sp, #16|B004',
  'T|sub sp, #16|B084',
  'T|add r0, sp, #8|A802',
  'T|svc #0xAB|DFAB',
  'T|b .|E7FE');

Procedure RunTests;
Var
 I,Ok,J,P1,P2:Integer;
 Got:LongInt;
 T,Mn,Op,Src,Want,Have:String;
 Md:Char;
Begin
 TestMode:=True;
 Pass:=2;
 Ok:=0;
 WriteLn('ASMARM ',VERSION,' - table d''essais d''encodage');
 For I:=1 to NBTEST do Begin
  T:=TstTab[I];
  Md:=T[1];
  P1:=Pos('|',T);
  Src:=Copy(T,P1+1,255);
  P2:=Pos('|',Src);
  Want:=Copy(Src,P2+1,255);
  Src:=Copy(Src,1,P2-1);
  LocPtr:=$8000;
  LineCnt:=0;
  TestErr:=False;
  ThumbMode:=Md='T';
  Op:=Src;
  Mn:=FirstWord(Op);
  InstrAddr:=LocPtr;
  If ThumbMode Then DoThumb(Mn,Op)Else DoArm(Mn,Op);
  Got:=0;
  For J:=LineCnt-1 downto 0 do If J<4 Then Got:=Lsl(Got,8)or LineBuf[J];
  If Md='T'Then Have:=Hex4(Got)Else Have:=Hex8(Got);
  If TestErr Then Have:='erreur'
  Else If((Md='A')and(LineCnt<>4))or((Md='T')and(LineCnt<>2))Then Have:=Have+' ('+NumStr(LineCnt)+' octets)';
  If Have=Want Then Inc(Ok)
  Else If Md='T'Then WriteLn('ECHEC Thumb ',Src,' : attendu ',Want,', obtenu ',Have)
                Else WriteLn('ECHEC ARM ',Src,' : attendu ',Want,', obtenu ',Have);
 End;
 WriteLn(NBTEST,' essais, ',Ok,' reussis');
 If Ok=NBTEST Then Halt(0)Else Halt(1);
End;

{ ================================================================
  Programme principal
  ================================================================ }

Procedure Help;Begin
 WriteLn('ASMARM ',VERSION,' : Cette commande permet de compiler un code source assembleur ARM');
 WriteLn('(ARM 32 bits ARMv4T/ARMv5TE et Thumb).');
 WriteLn;
 WriteLn('Syntaxe : ASMARM [options] source[.S|.ARM] [options]');
 WriteLn;
 WriteLn('    -L        Fabrique un fichier de liste source.LST');
 WriteLn('    -L=nom');
 WriteLn('    -B=nom    Nom du fichier binaire (par defaut source.BIN)');
 WriteLn('    -ELF      Fabrique aussi un executable ELF32 source.ELF');
 WriteLn('    -ELF=nom');
 WriteLn('    -ORG=adr  Adresse de chargement (defaut 0x8000)');
 WriteLn('    -E        Affiche aussi la ligne source des erreurs');
 WriteLn('    /TEST     Execute la table d''essais d''encodage');
 WriteLn;
 WriteLn('Syntaxe GNU as (et armasm) ; sortie de console par SVC 0x123456 (Thumb :');
 WriteLn('SVC 0xAB), R0=3 SYS_WRITEC, R0=4 SYS_WRITE0, R0=0x18 SYS_EXIT.');
 WriteLn('Erreurs : FICHIER(ligne) : erreur : texte ; code de retour 0 (succes),');
 WriteLn('1 (erreurs d''assemblage) ou 2 (ligne de commande, fichier).');
End;

Function ParseArgs:Boolean;
Var
 I,P:Integer;
 A,U,Prm:String;
 V:LongInt;
 K:Boolean;
 Pfx:String;
Begin
 ParseArgs:=True;
 SrcName:='';BinName:='';LstName:='';ElfName:='';
 WantLst:=False;WantElf:=False;ShowErr:=False;
 Origin:=$8000;
 For I:=1 to ParamCount do Begin
  A:=ParamStr(I);
  If(A<>'')and(A[1]in['-','/'])Then Begin
   P:=Pos('=',A);
   If P>0 Then Begin
    U:=UpStr(Copy(A,2,P-2));
    Prm:=Copy(A,P+1,255);
   End
    Else
   Begin
    U:=UpStr(Copy(A,2,255));
    Prm:='';
   End;
   If U='L'Then Begin WantLst:=True;LstName:=Prm;End Else
   If U='B'Then BinName:=Prm Else
   If U='ELF'Then Begin WantElf:=True;ElfName:=Prm;End Else
   If U='E'Then ShowErr:=True Else
   If U='ORG'Then Begin
    V:=EvalStr(Prm,K);
    If Not K Then Begin
     WriteLn('Adresse -ORG incorrecte : ',Prm);
     ParseArgs:=False;
    End;
    Origin:=V;
   End
    Else
   Begin
    WriteLn('Option de ligne de commande illegale : ',A);
    ParseArgs:=False;
   End;
  End
   Else
  If SrcName=''Then SrcName:=A
   Else
  Begin
   WriteLn('Un seul fichier source : ',A);
   ParseArgs:=False;
  End;
 End;
 If SrcName=''Then Begin
  WriteLn('Fichier source non specifie');
  ParseArgs:=False;
  Exit;
 End;
 If NoExt(SrcName)=SrcName Then Begin
  If FileExists(SrcName+'.S')Then SrcName:=SrcName+'.S' Else
  If FileExists(SrcName+'.ARM')Then SrcName:=SrcName+'.ARM' Else
  SrcName:=SrcName+'.S';
 End;
 Pfx:=NoExt(SrcName);
 If BinName=''Then BinName:=Pfx+'.BIN';
 If LstName=''Then LstName:=Pfx+'.LST';
 If ElfName=''Then ElfName:=Pfx+'.ELF';
 If BinName[1]='.'Then BinName:=Pfx+BinName;
 If LstName[1]='.'Then LstName:=Pfx+LstName;
 If ElfName[1]='.'Then ElfName:=Pfx+ElfName;
End;

Var
 I:Integer;

BEGIN
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 TestMode:=False;
 ErrCount:=0;
 WarnCount:=0;
 For I:=0 to HASHSZ-1 do SymHash[I]:=NIL;
 If(ParamCount=0)or(ParamStr(1)='/?')or(ParamStr(1)='-?')or(ParamStr(1)='--help')or
   (ParamStr(1)='-h')Then Begin
  Help;
  Halt(0);
 End;
 If(UpStr(ParamStr(1))='/TEST')or(UpStr(ParamStr(1))='-TEST')Then RunTests;
 If Not ParseArgs Then Begin
  WriteLn;
  Help;
  Halt(2);
 End;
 If Not FileExists(SrcName)Then Begin
  WriteLn('Fichier source introuvable : ',SrcName);
  Halt(2);
 End;
 GetMem(Image,SizeOf(TImage));
 FillChar(Image^,SizeOf(TImage),0);
 HighAddr:=Origin-1;
 NumLoc:=0;
 DecTot:=0;
 EntrySet:=False;
 EntryThumb:=False;
 For I:=0 to MAXPOOL do PoolAddr[I]:=0;
 WriteLn('ASMARM ',VERSION,' - ',SrcName);
 Pass:=1;
 DoPass;
 If WantLst Then Begin
  If Not OpenTextOut(Lst,LstName)Then Halt(2);
  WriteLn(Lst,'ASMARM ',VERSION,' - assembleur ARM / Thumb - ',SrcName);
  WriteLn(Lst);
  WriteLn(Lst,'Ligne Adresse  Code               Source');
 End;
 Pass:=2;
 HighAddr:=Origin-1;
 DoPass;
 If WantLst Then Begin
  WriteLn(Lst);
  WriteLn(Lst,ErrCount,' erreur(s), ',WarnCount,' avertissement(s), ',ImageSize,' octets (',
          Hex8(Origin),'..',Hex8(Origin+ImageSize-1),')');
  ListSymbols;
  Close(Lst);
 End;
 If ErrCount=0 Then Begin
  WriteBin;
  If WantElf Then WriteElf;
 End;
 WriteLn;
 WriteLn(ErrCount,' erreur(s), ',WarnCount,' avertissement(s), ',ImageSize,' octets');
 If ErrCount=0 Then Begin
  Write('Produit : ',BinName);
  If WantElf Then Write(', ',ElfName);
  If WantLst Then Write(', ',LstName);
  WriteLn;
 End;
 If ErrCount<>0 Then Halt(1);
END.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2023
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: DISOBJ - analyse et desassemble un fichier objet .OBJ
                (OMF d'Intel/Microsoft, et COFF i386 de ML), porte de
                DISOBJ.PAS du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DISOBJ.PAS - Analyseur et desassembleur de fichiers objets
  ================================================================

  Commande en mode texte (Fenetre OS/2, plein ecran OS/2 ou CMD.EXE),
  venue du depot DEV-COOLS (DISOBJ.PAS) et portee pour OS2-Zero.

  Syntaxe : DISOBJ [fichier-obj] [sortie] [/LANGUAGE:TEXT|TURBOPASCAL|TP]

    fichier-obj    objet a analyser (extension .OBJ par defaut)
    sortie         fichier texte produit ; sans sortie, le resultat
                   s'affiche a l'ecran (sortie standard, redirigeable)
    /LANGUAGE:TEXT          rapport detaille (defaut)
    /LANGUAGE:TURBOPASCAL   (ou TP) chaque bloc de code LEDATA devient
                   une fonction Pascal Assembler faite de DB, a
                   recopier dans un programme Turbo Pascal ; l'extension
                   de la sortie est alors .PAS
    /?             aide

  Sans aucun argument, DISOBJ demande le nom de l'objet et celui de la
  sortie (Entree seule : l'ecran).

  Formats reconnus :

    - OMF (Object Module Format d'Intel, celui de MASM, TASM, Turbo
      Pascal, Turbo C, et de MASM.EXE d'OS2-Zero) : chaque
      enregistrement est decrit avec sa longueur : THEADR/LHEADR (nom
      du module), COMENT, LNAMES, SEGDEF et SEGDEF32 (alignement,
      combinaison, taille, classe, USE32), GRPDEF, EXTDEF, COMDEF,
      PUBDEF et PUBDEF32, LINNUM, LEDATA et LEDATA32 (vidage
      hexadecimal et ASCII), LIDATA et LIDATA32 (blocs repetes), FIXUPP
      et FIXUPP32 (fils et corrections : cadre, cible, deplacement),
      MODEND et MODEND32 (module principal et adresse de depart), et
      les enregistrements plus anciens (RHEADR, REGINT, OVLDEF, BLKDEF,
      TYPDEF...) ;
    - nouveau dans OS2-Zero : le code des segments de classe CODE
      (LEDATA) est desassemble apres son vidage, en 8086 ou en 80386
      (segment USE32), avec le decodeur de DISEXE ; les octets que
      corrige un FIXUPP y valent encore 0 ;
    - nouveau dans OS2-Zero : COFF i386 (le .OBJ de ML /c) : en-tete,
      sections, relogements, table des symboles (noms longs de la table
      des chaines), vidage des sections de donnees et desassemblage
      32 bits des sections de code, avec les symboles comme etiquettes.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 ;
    - l'objet est lu en entier en memoire (BlockRead) au lieu d'octet
      par octet dans un File of Byte, et chaque lecture reste dans
      l'enregistrement courant : un objet tronque ou mal forme ne fait
      plus planter la commande (l'original lisait hors des tables de
      noms et bouclait sur un fichier inattendu) ;
    - la sortie a l'ecran passe par la sortie standard (l'original
      creait un fichier nomme CON) ;
    - le bit P de SEGDEF signale un segment USE32 (l'original le
      prenait pour une erreur), un nom d'indice hors table s'affiche
      ????, une somme de controle nulle (permise par le format) n'est
      plus signalee ;
    - un enregistrement non pris en charge est signale et saute au lieu
      d'arreter l'analyse ; les erreurs vont aussi a l'ecran.

  Code de retour : 0 succes, 1 ligne de commande ou objet introuvable,
  2 objet mal forme (l'analyse s'arrete a l'enregistrement fautif).

  Note : les FIXUPP ecrits par MASM.EXE d'OS2-Zero jusqu'a la version
  1.0 de MASM.PAS (commentaire "Assembled by MASM.PAS 1.0") ne suivaient
  pas la norme OMF (mot LOCAT ecrit octet faible d'abord, cadre F0 sans
  indice de segment, nom de DGROUP vide dans LNAMES, octet de trop dans
  MODEND) ; DISOBJ, qui les decode selon la norme, les affichait de
  travers ou les refusait (code 2). Corrige dans MASM.PAS 1.1 (demande
  169) : les objets de MASM se lisent maintenant comme ceux de TASM, de
  NASM (-f obj) ou de Turbo Pascal. Un ancien objet 1.0 s'affichait
  encore de travers (il fallait le reassembler).

  Corrige (OS2-Zero, demande 168) : DISOBJ reconnait un objet 1.0 a son
  commentaire, comme LINK, et le lit a l'ancienne (procedure FIXUPP10) :
  mot LOCAT octet faible d'abord, cadre F0 sans donnee lu comme le
  cadre de la cible, deplacement ecrit apres la cible (signale "aussi
  dans les donnees"), bit M a 0 des corrections BASE signale,
  corrections parasites de la passe 1 en tete du premier FIXUPP
  marquees "ignoree par LINK", nom vide du groupe affiche DGROUP,
  octet de trop du MODEND saute. La mention "objet MASM 1.0 (ancien
  format)" suit le commentaire. Le desassemblage d'un objet 1.0 et
  celui du meme source assemble par MASM 1.2 donnent les memes
  instructions ; seules les notes de correction different (BASE
  SEG(_DATA) au lieu de BASE GRP(DGROUP), MASM 1.0 visant le segment).
  ================================================================ }

Program DISOBJ;

{$IFDEF FPC}
 {$MODE TP}
 {$H-}
{$ENDIF}
{$R-,S-,I-}

{ Grands objets sous Free Pascal et sous OS2PC (OS2-Zero) }
{$IFDEF FPC}{$DEFINE GRAND}{$ENDIF}
{$IFDEF OS2PC}{$DEFINE GRAND}{$ENDIF}

Const
 RecBufSize=8192;
 LangText=0;
 LangTurboPascal=1;
 MaxNames=255;
 MaxFix=512;   { corrections retenues pour un bloc de code }
 MaxLoc=1024;  { etiquettes loc_ d'un bloc de code }
 {$IFDEF GRAND}
 MaxObj=16777216;
 {$ELSE}
 MaxObj=65000;
 {$ENDIF}

Type
 TString=String;
 TObjBuf=Array[0..MaxObj-1] Of Byte;
 PObjBuf=^TObjBuf;

Var
 FileOutput:Text;
 FileNameOBJ:String;
 FileNameOutput:String;
 Arg:String;
 OutputLanguage:Byte;
 i,dum:Integer;
 rlen,rleft:LongInt;
 chk,rect,d:Byte;
 lname:Array[0..MaxNames]of String[40];
 sname,gname,ename:Array[0..MaxNames]of String[40];
 sclass:Array[0..MaxNames]of String[40];
 suse32:Array[0..MaxNames]of Boolean;
 pname:Array[0..100]of string[64];
 pseg:Array[0..100]of Integer;
 pofs:Array[0..100]of LongInt;
 ni,si,gi,ei:Integer;
 pi:Integer;
 RecBuf:Array[1..RecBufSize] of Byte;
 RecSize:LongInt;
 bufp:LongInt;
 Obj:PObjBuf;
 ObjSize,ObjPos:LongInt;
 Failed:Boolean;  { erreur dans l'enregistrement courant }
 ErrCount:Integer;
 Rec32:Boolean;   { enregistrement 32 bits (type impair) }
 CodeSeg:Integer; { segment OMF du code desassemble }
 CodeFromObj:Boolean; { code lu dans l'objet (COFF) et non dans RecBuf }
 CodeFile:LongInt;    { position du code COFF dans l'objet }
 PendCode:Boolean;    { code OMF en attente de ses FIXUPP }
 LastTgt:String[60];  { cible de la derniere correction lue }
 { Code a desassembler (LEDATA d'un segment de code, section COFF) }
 CodeBuf:Array[0..RecBufSize-1] Of Byte;
 CodeLen,CodeBase:LongInt;
 CodeSym:Integer;  { section COFF desassemblee (symboles), 0 = aucune }
 FixN:Integer;
 FixOfs:Array[0..MaxFix-1] Of LongInt;
 FixTxt:Array[0..MaxFix-1] Of String[60];
 FixLoc:Array[0..MaxFix-1] Of String[8];
 LocN:Integer;
 LocAdr:Array[0..MaxLoc-1] Of LongInt;
 { Objets de MASM.PAS 1.0 (demande 168) : reconnus a leur COMENT }
 Masm10:Boolean;      { module ecrit par MASM.PAS 1.0 (ancien format) }
 Masm10Fix:Boolean;   { aucun FIXUPP encore lu dans ce module }
 LastDataLen:LongInt; { taille des donnees du dernier LEDATA }

Function UpperStr(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 To Length(S) Do S[I]:=UpCase(S[I]);
 UpperStr:=S;
End;

Function StartsLanguageOption(S:String):Boolean;
Var
 U:String;
Begin
 U:=UpperStr(S);
 StartsLanguageOption:=(Copy(U,1,10)='/LANGUAGE:') Or (Copy(U,1,10)='-LANGUAGE:');
End;

Procedure SetOutputLanguage(S:String);
Var
 U:String;
Begin
 U:=UpperStr(Copy(S,11,Length(S)-10));
 If (U='TURBOPASCAL') Or (U='TP') Then OutputLanguage:=LangTurboPascal Else
 If (U='TEXT') Or (U='TXT') Then OutputLanguage:=LangText Else Begin
  WriteLn('Langage de sortie inconnu : ',U);
  Halt(1);
 End;
End;

Function ToPascalIdent(S:String):String;
Var
 I:Integer;
 C:Char;
 R:String;
Begin
 R:='';
 For I:=1 To Length(S) Do Begin
  C:=S[I];
  If ((C>='A')And(C<='Z'))Or((C>='a')And(C<='z'))Or((C>='0')And(C<='9'))Or(C='_') Then R:=R+C
                            Else R:=R+'_';
 End;
 If R='' Then R:='ObjCode';
 C:=R[1];
 If Not(((C>='A')And(C<='Z'))Or((C>='a')And(C<='z'))) Then R:='Obj_'+R;
 If Length(R)>63 Then R:=Copy(R,1,63);
 ToPascalIdent:=R;
End;

Function FindPublic(Seg:Integer;Ofs:LongInt):Integer;
Var
 I:Integer;
Begin
 FindPublic:=0;
 For I:=1 To pi Do If (pseg[I]=Seg)And(pofs[I]=Ofs) Then FindPublic:=I;
End;

{ Erreur de format : signalee dans la sortie et a l'ecran ; l'analyse
  s'arrete a l'enregistrement fautif }
Procedure Error(S:String);Begin
 WriteLn(FileOutput);
 Write(FileOutput,'Erreur : ',S);
 If FileNameOutput<>'' Then WriteLn('Erreur : ',S);
 Failed:=True;
 Inc(ErrCount);
 RLeft:=0;
End;

{ Noms par indice OMF, ???? hors table }
Function LN(I:Integer):String;Begin
 If(I>=0)And(I<=ni)And(I<=MaxNames)Then LN:=lname[I] Else LN:='????';
End;

Function SN(I:Integer):String;Begin
 If(I>=0)And(I<=si)And(I<=MaxNames)Then SN:=sname[I] Else SN:='????';
End;

Function GN(I:Integer):String;Begin
 If(I>=0)And(I<=gi)And(I<=MaxNames)Then GN:=gname[I] Else GN:='????';
 { MASM.PAS 1.0 laissait vide le nom de DGROUP dans LNAMES }
 If Masm10 And (I>=1) And (I<=gi) And (I<=MaxNames) And (gname[I]='') Then
  GN:='DGROUP';
End;

Function EN(I:Integer):String;Begin
 If(I>=0)And(I<=ei)And(I<=MaxNames)Then EN:=ename[I] Else EN:='????';
End;

Function ByteHex2Str(value:Byte):String;
Const
 matrix:Array[0..15]of Char = ('0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F');
Begin
 ByteHex2Str:=matrix[(value shr 4) and $0F]+matrix[value and $F];
End;

Function HexWord2Str(value:Word):String;Begin
 HexWord2Str:=ByteHex2Str(Hi(value))+ByteHex2Str(Lo(value));
End;

Function LongHex2Str(value:LongInt):String;Begin
 LongHex2Str:=ByteHex2Str((value shr 24)and $FF)+
          ByteHex2Str((value shr 16)and $FF)+
          ByteHex2Str((value shr 8)and $FF)+
          ByteHex2Str(value and $FF);
End;

Function GeneratedProcName(Seg:Integer;Ofs:LongInt):String;
Var
 P:Integer;
Begin
 P:=FindPublic(Seg,Ofs);
 If P<>0 Then GeneratedProcName:=ToPascalIdent(pname[P])
  Else If (Ofs>=0)And(Ofs<=65535) Then GeneratedProcName:='ObjCode_'+HexWord2Str(Seg)+'_'+HexWord2Str(Ofs)
                      Else GeneratedProcName:='ObjCode_'+HexWord2Str(Seg)+'_'+LongHex2Str(Ofs);
End;

{ Octet suivant de l'enregistrement courant (0 au-dela de sa fin) }
Function GetB:Byte;
Var
 d:Byte;
Begin
 If(bufp>=1)And(bufp<=RecSize)Then d:=RecBuf[bufp]
                              Else d:=0;
 bufp:=bufp+1;
 chk:=(chk+d) and 255;
 getb:=d;
 RLeft:=RLeft-1
End;

Function GetName:String;
Var
 I,N:Byte;
 S:String;
Begin
 S:='';
 N:=GetB;
 For I:=1 to N do S:=S+Char(GetB);
 GetName:=S;
End;

Function GetI:Integer;
Var
 D:Integer;
Begin
 D:=GetB;
 GetI:=D+GetB*256;
End;

Function GetL:LongInt;
Var
 B0,B1,B2,B3:Byte;
 V:LongInt;
Begin
 B0:=GetB;
 B1:=GetB;
 B2:=GetB;
 B3:=GetB;
 V:=LongInt(B0)+LongInt(B1)*256+LongInt(B2)*65536+LongInt(B3 And $7F)*16777216;
 If (B3 And $80)<>0 Then V:=V-2147483647-1;
 GetL:=V;
End;

{ Deplacement de 16 ou de 32 bits selon l'enregistrement (bit 0 du type) }
Function GetD(Is32:Boolean):LongInt;Begin
 If Is32 Then GetD:=GetL Else GetD:=GetI;
End;

Function GetX:Integer;
Var d:Integer;
Begin
 d:=getb;
 If d<=127 Then getx:=d
           Else getx:=(d and $7F)*256+getb
End;

{ Somme de controle : un octet nul veut dire "non calculee" (permis) }
Procedure ChkSum;
Var
 K:LongInt;
 C:Byte;
Begin
 If Failed Then Exit;
 If(RecSize>=1)And(RecBuf[RecSize]<>0)Then Begin
  C:=0;
  For K:=1 To RecSize Do C:=(C+RecBuf[K]) And 255;
  If C<>0 Then
   Write(FileOutput,'  (mauvaise somme de v'#130'rification : ',C,')');
 End;
End;

Function DispStr(V:LongInt):String;Begin
 If Rec32 Then DispStr:=LongHex2Str(V)
          Else DispStr:=HexWord2Str(V);
End;

Procedure SkipRecord;
Begin
 RLen:=GetI;
 RLeft:=RLen;
 While RLeft>1 Do Dum:=GetB;
End;

Procedure UnsupportedRecord(S:String);
Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then
  Write(FileOutput,rlen:6,' ',S,' (enregistrement non pris en charge, saut'#130')');
 While RLeft>1 Do Dum:=GetB;
End;

Function Bit(D,N:byte):Boolean;Begin
 Bit:=Boolean((D shr (N-1)) and 1);
End;

Function Fld(d,n,l:byte):Byte;Begin
 Fld:=d shr (n-1) and ((1 shl l)-1)
End;

{ ============================================================
  COFF (objet de ML /c) : variables
  ============================================================ }

Var
 CoffNSec:Integer;
 CoffSymPtr,CoffNSym,CoffStrPtr:LongInt;

Function U8(P:LongInt):Byte;Begin
 If (P>=0) And (P<ObjSize) Then U8:=Obj^[P] Else U8:=0;
End;

Function U16(P:LongInt):LongInt;Begin
 U16:=LongInt(U8(P))+LongInt(U8(P+1)) Shl 8;
End;

Function U32(P:LongInt):LongInt;Begin
 U32:=LongInt(U8(P))+LongInt(U8(P+1)) Shl 8+LongInt(U8(P+2)) Shl 16+
      LongInt(U8(P+3)) Shl 24;
End;

{ Chaine terminee par un octet nul a la position P }
Function CStrAt(P:LongInt;Max:Integer):String;
Var
 S:String;
Begin
 S:='';
 While (P<ObjSize) And (U8(P)<>0) And (Length(S)<Max) Do Begin
  S:=S+Chr(U8(P));
  Inc(P);
 End;
 CStrAt:=S;
End;

{ Nom d'un symbole COFF : 8 caracteres en place, ou position dans la
  table des chaines si les 4 premiers octets sont nuls }
Function CoffSymName(I:LongInt):String;
Var
 P:LongInt;
 S:String;
 K:Integer;
Begin
 P:=CoffSymPtr+I*18;
 If U32(P)=0 Then CoffSymName:=CStrAt(CoffStrPtr+U32(P+4),79)
  Else
 Begin
  S:='';
  For K:=0 To 7 Do If (Length(S)=K) And (U8(P+K)<>0) Then S:=S+Chr(U8(P+K));
  CoffSymName:=S;
 End;
End;

{ Symbole (non auxiliaire, autre que le nom de la section) defini dans
  la section Sec a la valeur V, -1 s'il n'y en a pas }
Function CoffSymAt(Sec:Integer;V:LongInt):LongInt;
Var
 I,P:LongInt;
Begin
 CoffSymAt:=-1;
 I:=0;
 While I<CoffNSym Do Begin
  P:=CoffSymPtr+I*18;
  If (U16(P+12)=Sec) And (U32(P+8)=V) And (U8(P+17)=0) Then Begin
   CoffSymAt:=I;
   Exit;
  End;
  I:=I+1+U8(P+17);
 End;
End;

{ ============================================================
  DESASSEMBLAGE DU CODE (decodeur de DISEXE)
  ============================================================ }

Function LabelAt(A:LongInt):String;
Var
 P:Integer;
 I:LongInt;
Begin
 LabelAt:='';
 For I:=0 To LocN-1 Do If LocAdr[I]=A Then Begin
  If CodeFromObj Or ((CodeSeg>=0) And (CodeSeg<=MaxNames) And suse32[CodeSeg]) Then
   LabelAt:='loc_'+LongHex2Str(A)
  Else
   LabelAt:='loc_'+HexWord2Str(A);
 End;
 If CodeFromObj Then Begin
  I:=CoffSymAt(CodeSym,A);
  If I>=0 Then LabelAt:=CoffSymName(I);
 End
  Else
 Begin
  P:=FindPublic(CodeSeg,A);
  If P<>0 Then LabelAt:=pname[P];
 End;
End;

Function XRead(A:LongInt):Byte;Begin
 A:=A-CodeBase;
 If (A<0) Or (A>=CodeLen) Then XRead:=0 Else
 If CodeFromObj Then XRead:=U8(CodeFile+A)
                Else XRead:=CodeBuf[A];
End;

Function HexA(V:LongInt;Use32:Boolean):String;
Var
 S:String;
Begin
 If Use32 Then S:=LongHex2Str(V) Else S:=HexWord2Str(V);
 If S[1]>'9' Then S:='0'+S;
 HexA:=S+'h';
End;

Function XTgtStr(T:LongInt):TString;
Var
 S:String;
Begin
 S:=LabelAt(T);
 If S='' Then S:=HexA(T,CodeFromObj Or ((CodeSeg>=0) And (CodeSeg<=MaxNames) And suse32[CodeSeg]));
 XTgtStr:=S;
End;

Function XImmStr(V:LongInt):TString;Begin
 XImmStr:=HexA(V,True);
End;

Function XAbsStr(V:LongInt):TString;Begin
 XAbsStr:='';
End;

{ ============================================================
  DECODEUR x86 : 8086/80186/80286/80386/80486/Pentium/P6 et x87,
  modes 16 et 32 bits, syntaxe Intel (MASM)
  ============================================================
  Le programme hote fournit, avant ce bloc :
    Function XRead(A : LongInt) : Byte;          octet a l'adresse A
    Function XTgtStr(T : LongInt) : TString;     cible d'un saut ou appel
    Function XImmStr(V : LongInt) : TString;     immediat de 32 bits
    Function XAbsStr(V : LongInt) : TString;     adresse memoire absolue
                                                 ('' = forme [xxxxh])
  X86Decode(A, Mode32, Mn, Ops, Len) decode l'instruction a l'adresse
  A (sans depasser XEnd) : mnemonique, operandes, longueur. XKind
  donne la nature de l'instruction pour le flux de controle (XK_*),
  XTarget la cible d'un saut ou d'un appel relatif (XHasTgt). Un
  octet qui ne commence aucune instruction connue donne Mn='DB' et
  Len=1, ce qui permet de se resynchroniser sur l'octet suivant. }

Const
 XK_NONE=0; XK_JCC=1; XK_JMP=2; XK_CALL=3; XK_RET=4; XK_RETF=5;
 XK_IRET=6; XK_JMPI=7; XK_CALLI=8; XK_JMPF=9; XK_CALLF=10; XK_HLT=11;
 XK_INT=12; XK_BAD=13;
 XHD:String[16]='0123456789ABCDEF';
 XR8:Array[0..7]Of String[2]=('AL','CL','DL','BL','AH','CH','DH','BH');
 XR16:Array[0..7]Of String[2]=('AX','CX','DX','BX','SP','BP','SI','DI');
 XR32:Array[0..7]Of String[3]=('EAX','ECX','EDX','EBX','ESP','EBP','ESI','EDI');
 XSR:Array[0..7]Of String[2]=('ES','CS','SS','DS','FS','GS','S6','S7');
 XM16:Array[0..7]Of String[5]=('BX+SI','BX+DI','BP+SI','BP+DI','SI','DI','BP','BX');
 XCC:Array[0..15]Of String[2]=('O','NO','B','AE','E','NE','BE','A',
                               'S','NS','P','NP','L','GE','LE','G');
 XG1:Array[0..7]Of String[3]=('ADD','OR','ADC','SBB','AND','SUB','XOR','CMP');
 XG2:Array[0..7]Of String[3]=('ROL','ROR','RCL','RCR','SHL','SHR','SAL','SAR');
 XG3:Array[0..7]Of String[4]=('TEST','TEST','NOT','NEG','MUL','IMUL','DIV','IDIV');
 XG6:Array[0..7]Of String[4]=('SLDT','STR','LLDT','LTR','VERR','VERW','','');
 XG7:Array[0..7]Of String[6]=('SGDT','SIDT','LGDT','LIDT','SMSW','','LMSW','INVLPG');
 XG8:Array[0..7]Of String[3]=('','','','','BT','BTS','BTR','BTC');
 { x87, formes memoire : (opcode-D8h)*8 + champ reg }
 XFM:Array[0..63]Of String[7]=(
  'FADD','FMUL','FCOM','FCOMP','FSUB','FSUBR','FDIV','FDIVR',
  'FLD','','FST','FSTP','FLDENV','FLDCW','FNSTENV','FNSTCW',
  'FIADD','FIMUL','FICOM','FICOMP','FISUB','FISUBR','FIDIV','FIDIVR',
  'FILD','FISTTP','FIST','FISTP','','FLD','','FSTP',
  'FADD','FMUL','FCOM','FCOMP','FSUB','FSUBR','FDIV','FDIVR',
  'FLD','FISTTP','FST','FSTP','FRSTOR','','FNSAVE','FNSTSW',
  'FIADD','FIMUL','FICOM','FICOMP','FISUB','FISUBR','FIDIV','FIDIVR',
  'FILD','FISTTP','FIST','FISTP','FBLD','FILD','FBSTP','FISTP');
 XFS:Array[0..63]Of Byte=(
  4,4,4,4,4,4,4,4,  4,0,4,4,0,2,0,2,  4,4,4,4,4,4,4,4,  4,4,4,4,0,10,0,10,
  8,8,8,8,8,8,8,8,  8,8,8,8,0,0,0,2,  2,2,2,2,2,2,2,2,  2,2,2,2,10,8,10,8);
 { x87, D9h registre, champ reg 4 a 7 : (reg-4)*8 + r/m }
 XF9:Array[0..31]Of String[7]=(
  'FCHS','FABS','','','FTST','FXAM','','',
  'FLD1','FLDL2T','FLDL2E','FLDPI','FLDLG2','FLDLN2','FLDZ','',
  'F2XM1','FYL2X','FPTAN','FPATAN','FXTRACT','FPREM1','FDECSTP','FINCSTP',
  'FPREM','FYL2XP1','FSQRT','FSINCOS','FRNDINT','FSCALE','FSIN','FCOS');
 XFA:Array[0..7]Of String[5]=('FADD','FMUL','FCOM','FCOMP','FSUB','FSUBR','FDIV','FDIVR');
 XFC:Array[0..7]Of String[5]=('FADD','FMUL','','','FSUBR','FSUB','FDIVR','FDIV');
 XFE:Array[0..7]Of String[6]=('FADDP','FMULP','','','FSUBRP','FSUBP','FDIVRP','FDIVP');
 XFDA:Array[0..3]Of String[7]=('FCMOVB','FCMOVE','FCMOVBE','FCMOVU');
 XFDB:Array[0..3]Of String[8]=('FCMOVNB','FCMOVNE','FCMOVNBE','FCMOVNU');

Var
 XP,XEnd,XTarget:LongInt;
 XOver,XHasTgt,XHasMRM,XNeedPtr,XBad:Boolean;
 XOpSz,XAdSz,XMod,XReg,XRM,XOpc,XKind:Byte;
 XSeg:String[2];
 XMem:TString;
 XDispV:LongInt;

Function XB:Byte;Begin
 If XP<XEnd Then XB:=XRead(XP)
            Else Begin
  XB:=0;
  XOver:=True;
 End;
 Inc(XP);
End;

Function XW:LongInt;
Var
 L,H:LongInt;
Begin
 L:=XB;
 H:=XB;
 XW:=L+H*256;
End;

Function XD:LongInt;
Var
 B0,B1,B2,B3:LongInt;
Begin
 B0:=XB;
 B1:=XB;
 B2:=XB;
 B3:=XB;
 XD:=B0 Or (B1 Shl 8) Or (B2 Shl 16) Or (B3 Shl 24);
End;

{ Nombre hexadecimal de N chiffres, suffixe h, precede de 0 s'il
  commence par une lettre (syntaxe MASM) }
Function XHx(V:LongInt;N:Byte):TString;
Var
 S:TString;
 I:Integer;
Begin
 S:='';
 For I:=N-1 DownTo 0 Do S:=S+XHD[((V Shr (I*4)) And 15)+1];
 If S[1]>'9' Then S:='0'+S;
 XHx:=S+'h';
End;

{ Nombre hexadecimal sur le plus petit nombre de chiffres (2, 4 ou 8) }
Function XHn(V:LongInt):TString;Begin
 If (V>=0)And(V<$100)Then XHn:=XHx(V,2) Else
 If (V>=0)And(V<$10000)Then XHn:=XHx(V,4)
                       Else XHn:=XHx(V,8);
End;

{ Deplacement signe : +0Ch, -10h }
Function XDsp(V:LongInt):TString;Begin
 If V=LongInt($80000000)Then XDsp:='-80000000h' Else
 If V<0 Then XDsp:='-'+XHn(-V)
        Else XDsp:='+'+XHn(V);
End;

Function XRegN(R,Sz:Byte):TString;Begin
 Case Sz of
  1:XRegN:=XR8[R And 7];
  2:XRegN:=XR16[R And 7];
  Else XRegN:=XR32[R And 7];
 End;
End;

Function XPtrN(Sz:Byte):TString;Begin
 Case Sz of
  1:XPtrN:='BYTE PTR ';
  2:XPtrN:='WORD PTR ';
  4:XPtrN:='DWORD PTR ';
  6:XPtrN:='FWORD PTR ';
  8:XPtrN:='QWORD PTR ';
  10:XPtrN:='TBYTE PTR ';
  Else XPtrN:='';
 End;
End;

{ Operande memoire a adresse absolue (moffs, [disp16], [disp32]) }
Function XAbsMem(V:LongInt):TString;
Var
 S:TString;
Begin
 S:='';
 If XAdSz=4 Then S:=XAbsStr(V);
 If S<>''Then Begin
  If XSeg<>''Then S:=XSeg+':'+S;
 End
  Else
 Begin
  If XSeg<>''Then S:=XSeg+':'
             Else S:='DS:';
  If XAdSz=4 Then S:=S+'['+XHx(V,8)+']'
             Else S:=S+'['+XHx(V And $FFFF,4)+']';
 End;
 XAbsMem:=S;
End;

{ Lit l'octet ModR/M (et SIB, deplacement) une seule fois par
  instruction ; XMem recoit l'operande memoire sans taille. }
Procedure XModRM;
Var
 M,S,Sc,Ix,Bs:Byte;
 D:LongInt;
 R:TString;
 HasDisp:Boolean;
Begin
 If XHasMRM Then Exit;
 XHasMRM:=True;
 M:=XB;
 XMod:=M Shr 6;
 XReg:=(M Shr 3)And 7;
 XRM:=M And 7;
 XMem:='';
 XDispV:=0;
 If XMod=3 Then Exit;
 D:=0;
 HasDisp:=XMod<>0;
 If XAdSz=2 Then Begin
  If(XMod=0)And(XRM=6)Then Begin
   XMem:=XAbsMem(XW);
   Exit;
  End;
  R:=XM16[XRM];
  If XMod=1 Then D:=ShortInt(XB) Else
  If XMod=2 Then D:=SmallInt(XW);
 End
  Else
 Begin
  R:='';
  If XRM=4 Then Begin
   S:=XB;
   Sc:=S Shr 6;
   Ix:=(S Shr 3)And 7;
   Bs:=S And 7;
   If(Bs=5)And(XMod=0)Then Begin
    D:=XD;
    HasDisp:=True;
   End
    Else
   R:=XR32[Bs];
   If Ix<>4 Then Begin
    If R<>''Then R:=R+'+';
    R:=R+XR32[Ix];
    If Sc>0 Then R:=R+'*'+Chr(Ord('0')+(1 Shl Sc));
   End;
   If R=''Then Begin
    XMem:=XAbsMem(D);
    Exit;
   End;
  End
   Else
  If(XRM=5)And(XMod=0)Then Begin
   XMem:=XAbsMem(XD);
   Exit;
  End
   Else
  R:=XR32[XRM];
  If XMod=1 Then D:=ShortInt(XB) Else
  If XMod=2 Then D:=XD;
 End;
 XDispV:=D;
 If HasDisp Then R:=R+XDsp(D);
 R:='['+R+']';
 If XSeg<>''Then R:=XSeg+':'+R;
 XMem:=R;
End;

{ Operande registre/memoire de Sz octets }
Function XE(Sz:Byte):TString;Begin
 XModRM;
 If XMod=3 Then XE:=XRegN(XRM,Sz) Else
 If XNeedPtr Then XE:=XPtrN(Sz)+XMem
             Else XE:=XMem;
End;

{ Evalue un operande de la table (notation du manuel d'Intel) }
Function XOpnd(Const T:TString):TString;
Var
 V,Sg:LongInt;
Begin
 XOpnd:=T;
 If T='Eb'Then XOpnd:=XE(1)Else
 If T='Ew'Then XOpnd:=XE(2)Else
 If T='Ed'Then XOpnd:=XE(4)Else
 If T='Ev'Then XOpnd:=XE(XOpSz)Else
 If T='Ep'Then Begin
  XModRM;
  If XMod=3 Then XBad:=True;
  XOpnd:=XPtrN(XOpSz+2)+XMem;
 End
  Else
 If(T='M')or(T='Mp')Then Begin
  XModRM;
  If XMod=3 Then XBad:=True;
  XOpnd:=XMem;
 End
  Else
 If T='Mq'Then Begin
  XModRM;
  If XMod=3 Then XBad:=True;
  XOpnd:='QWORD PTR '+XMem;
 End
  Else
 If T='Gb'Then Begin XModRM;XOpnd:=XR8[XReg];End Else
 If T='Gw'Then Begin XModRM;XOpnd:=XR16[XReg];End Else
 If T='Gd'Then Begin XModRM;XOpnd:=XR32[XReg];End Else
 If T='Gv'Then Begin XModRM;XOpnd:=XRegN(XReg,XOpSz);End Else
 If T='Sw'Then Begin
  XModRM;
  If XReg>5 Then XBad:=True;
  XOpnd:=XSR[XReg];
 End
  Else
 If T='Cd'Then Begin XModRM;XOpnd:='CR'+Chr(Ord('0')+XReg);End Else
 If T='Dd'Then Begin XModRM;XOpnd:='DR'+Chr(Ord('0')+XReg);End Else
 If T='Rd'Then Begin XModRM;XOpnd:=XR32[XRM];End Else
 If T='Ib'Then XOpnd:=XHx(XB,2)Else
 If T='Iw'Then XOpnd:=XHx(XW,4)Else
 If T='Iv'Then Begin
  If XOpSz=4 Then XOpnd:=XImmStr(XD)
             Else XOpnd:=XHx(XW,4);
 End
  Else
 If T='Is'Then Begin
  V:=ShortInt(XB);
  If V>=0 Then XOpnd:=XHx(V,2)Else
  If XOpSz=4 Then XOpnd:=XHx(V,8)
             Else XOpnd:=XHx(V And $FFFF,4);
 End
  Else
 If(T='Jb')or(T='Jv')Then Begin
  If T='Jb'Then V:=ShortInt(XB)Else
  If XOpSz=4 Then V:=XD
             Else V:=SmallInt(XW);
  XTarget:=XP+V;
  XHasTgt:=True;
  XOpnd:=XTgtStr(XTarget);
 End
  Else
 If T='Ap'Then Begin
  If XOpSz=4 Then V:=XD
             Else V:=XW;
  Sg:=XW;
  If XOpSz=4 Then XOpnd:=XHx(Sg,4)+':'+XHx(V,8)
             Else XOpnd:=XHx(Sg,4)+':'+XHx(V,4);
 End
  Else
 If(T='Ob')or(T='Ov')Then Begin
  If XAdSz=4 Then V:=XD
             Else V:=XW;
  XOpnd:=XAbsMem(V);
 End
  Else
 If T='Zb'Then XOpnd:=XR8[XOpc And 7]Else
 If T='Zv'Then XOpnd:=XRegN(XOpc And 7,XOpSz)Else
 If T='Zd'Then XOpnd:=XR32[XOpc And 7]Else
 If T='eAX'Then Begin
  If XOpSz=4 Then XOpnd:='EAX'
             Else XOpnd:='AX';
 End;
End;

{ Table des opcodes d'un octet : 'MNEMONIQUE op1,op2,op3' ; '*' dans
  le mnemonique = condition ; 'A/B' = forme 16 bits / 32 bits ; '@n'
  = groupe selon le champ reg de ModR/M ; '' = prefixe ou invalide }
Function XSpec1(Op:Byte):TString;
Const
 Alu:Array[0..7]Of String[3]=('ADD','OR','ADC','SBB','AND','SUB','XOR','CMP');
 AluOp:Array[0..5]Of String[6]=('Eb,Gb','Ev,Gv','Gb,Eb','Gv,Ev','AL,Ib','eAX,Iv');
Begin
 XSpec1:='';
 If(Op<$40)And((Op And 7)<6)Then Begin
  XSpec1:=Alu[Op Shr 3]+' '+AluOp[Op And 7];
  Exit;
 End;
 Case Op of
  $06:XSpec1:='PUSH ES';
  $07:XSpec1:='POP ES';
  $0E:XSpec1:='PUSH CS';
  $16:XSpec1:='PUSH SS';
  $17:XSpec1:='POP SS';
  $1E:XSpec1:='PUSH DS';
  $1F:XSpec1:='POP DS';
  $27:XSpec1:='DAA';
  $2F:XSpec1:='DAS';
  $37:XSpec1:='AAA';
  $3F:XSpec1:='AAS';
  $40..$47:XSpec1:='INC Zv';
  $48..$4F:XSpec1:='DEC Zv';
  $50..$57:XSpec1:='PUSH Zv';
  $58..$5F:XSpec1:='POP Zv';
  $60:XSpec1:='PUSHA/PUSHAD';
  $61:XSpec1:='POPA/POPAD';
  $62:XSpec1:='BOUND Gv,M';
  $63:XSpec1:='ARPL Ew,Gw';
  $68:XSpec1:='PUSH Iv';
  $69:XSpec1:='IMUL Gv,Ev,Iv';
  $6A:XSpec1:='PUSH Is';
  $6B:XSpec1:='IMUL Gv,Ev,Is';
  $6C:XSpec1:='INSB';
  $6D:XSpec1:='INSW/INSD';
  $6E:XSpec1:='OUTSB';
  $6F:XSpec1:='OUTSW/OUTSD';
  $70..$7F:XSpec1:='J* Jb';
  $80,$82:XSpec1:='@1 Eb,Ib';
  $81:XSpec1:='@1 Ev,Iv';
  $83:XSpec1:='@1 Ev,Is';
  $84:XSpec1:='TEST Eb,Gb';
  $85:XSpec1:='TEST Ev,Gv';
  $86:XSpec1:='XCHG Eb,Gb';
  $87:XSpec1:='XCHG Ev,Gv';
  $88:XSpec1:='MOV Eb,Gb';
  $89:XSpec1:='MOV Ev,Gv';
  $8A:XSpec1:='MOV Gb,Eb';
  $8B:XSpec1:='MOV Gv,Ev';
  $8C:XSpec1:='MOV Ew,Sw';
  $8D:XSpec1:='LEA Gv,M';
  $8E:XSpec1:='MOV Sw,Ew';
  $8F:XSpec1:='@P Ev';
  $90:XSpec1:='NOP';
  $91..$97:XSpec1:='XCHG Zv,eAX';
  $98:XSpec1:='CBW/CWDE';
  $99:XSpec1:='CWD/CDQ';
  $9A:XSpec1:='CALL Ap';
  $9B:XSpec1:='WAIT';
  $9C:XSpec1:='PUSHF/PUSHFD';
  $9D:XSpec1:='POPF/POPFD';
  $9E:XSpec1:='SAHF';
  $9F:XSpec1:='LAHF';
  $A0:XSpec1:='MOV AL,Ob';
  $A1:XSpec1:='MOV eAX,Ov';
  $A2:XSpec1:='MOV Ob,AL';
  $A3:XSpec1:='MOV Ov,eAX';
  $A4:XSpec1:='MOVSB';
  $A5:XSpec1:='MOVSW/MOVSD';
  $A6:XSpec1:='CMPSB';
  $A7:XSpec1:='CMPSW/CMPSD';
  $A8:XSpec1:='TEST AL,Ib';
  $A9:XSpec1:='TEST eAX,Iv';
  $AA:XSpec1:='STOSB';
  $AB:XSpec1:='STOSW/STOSD';
  $AC:XSpec1:='LODSB';
  $AD:XSpec1:='LODSW/LODSD';
  $AE:XSpec1:='SCASB';
  $AF:XSpec1:='SCASW/SCASD';
  $B0..$B7:XSpec1:='MOV Zb,Ib';
  $B8..$BF:XSpec1:='MOV Zv,Iv';
  $C0:XSpec1:='@2 Eb,Ib';
  $C1:XSpec1:='@2 Ev,Ib';
  $C2:XSpec1:='RET Iw';
  $C3:XSpec1:='RET';
  $C4:XSpec1:='LES Gv,Mp';
  $C5:XSpec1:='LDS Gv,Mp';
  $C6:XSpec1:='@M Eb,Ib';
  $C7:XSpec1:='@M Ev,Iv';
  $C8:XSpec1:='ENTER Iw,Ib';
  $C9:XSpec1:='LEAVE';
  $CA:XSpec1:='RETF Iw';
  $CB:XSpec1:='RETF';
  $CC:XSpec1:='INT 3';
  $CD:XSpec1:='INT Ib';
  $CE:XSpec1:='INTO';
  $CF:XSpec1:='IRET/IRETD';
  $D0:XSpec1:='@2 Eb,1';
  $D1:XSpec1:='@2 Ev,1';
  $D2:XSpec1:='@2 Eb,CL';
  $D3:XSpec1:='@2 Ev,CL';
  $D4:XSpec1:='AAM Ib';
  $D5:XSpec1:='AAD Ib';
  $D6:XSpec1:='SALC';
  $D7:XSpec1:='XLATB';
  $E0:XSpec1:='LOOPNE Jb';
  $E1:XSpec1:='LOOPE Jb';
  $E2:XSpec1:='LOOP Jb';
  $E3:XSpec1:='JCXZ Jb';
  $E4:XSpec1:='IN AL,Ib';
  $E5:XSpec1:='IN eAX,Ib';
  $E6:XSpec1:='OUT Ib,AL';
  $E7:XSpec1:='OUT Ib,eAX';
  $E8:XSpec1:='CALL Jv';
  $E9:XSpec1:='JMP Jv';
  $EA:XSpec1:='JMP Ap';
  $EB:XSpec1:='JMP Jb';
  $EC:XSpec1:='IN AL,DX';
  $ED:XSpec1:='IN eAX,DX';
  $EE:XSpec1:='OUT DX,AL';
  $EF:XSpec1:='OUT DX,eAX';
  $F1:XSpec1:='INT1';
  $F4:XSpec1:='HLT';
  $F5:XSpec1:='CMC';
  $F6:XSpec1:='@3 Eb';
  $F7:XSpec1:='@3 Ev';
  $F8:XSpec1:='CLC';
  $F9:XSpec1:='STC';
  $FA:XSpec1:='CLI';
  $FB:XSpec1:='STI';
  $FC:XSpec1:='CLD';
  $FD:XSpec1:='STD';
  $FE:XSpec1:='@4 Eb';
  $FF:XSpec1:='@5 Ev';
 End;
End;

{ Table des opcodes 0Fh xx (80286 a P6) }
Function XSpec2(Op:Byte):TString;Begin
 XSpec2:='';
 Case Op of
  $00:XSpec2:='@6 Ew';
  $01:XSpec2:='@7';
  $02:XSpec2:='LAR Gv,Ew';
  $03:XSpec2:='LSL Gv,Ew';
  $06:XSpec2:='CLTS';
  $08:XSpec2:='INVD';
  $09:XSpec2:='WBINVD';
  $0B:XSpec2:='UD2';
  $1F:XSpec2:='NOP Ev';
  $20:XSpec2:='MOV Rd,Cd';
  $21:XSpec2:='MOV Rd,Dd';
  $22:XSpec2:='MOV Cd,Rd';
  $23:XSpec2:='MOV Dd,Rd';
  $30:XSpec2:='WRMSR';
  $31:XSpec2:='RDTSC';
  $32:XSpec2:='RDMSR';
  $33:XSpec2:='RDPMC';
  $34:XSpec2:='SYSENTER';
  $35:XSpec2:='SYSEXIT';
  $40..$4F:XSpec2:='CMOV* Gv,Ev';
  $80..$8F:XSpec2:='J* Jv';
  $90..$9F:XSpec2:='SET* Eb';
  $A0:XSpec2:='PUSH FS';
  $A1:XSpec2:='POP FS';
  $A2:XSpec2:='CPUID';
  $A3:XSpec2:='BT Ev,Gv';
  $A4:XSpec2:='SHLD Ev,Gv,Ib';
  $A5:XSpec2:='SHLD Ev,Gv,CL';
  $A8:XSpec2:='PUSH GS';
  $A9:XSpec2:='POP GS';
  $AA:XSpec2:='RSM';
  $AB:XSpec2:='BTS Ev,Gv';
  $AC:XSpec2:='SHRD Ev,Gv,Ib';
  $AD:XSpec2:='SHRD Ev,Gv,CL';
  $AF:XSpec2:='IMUL Gv,Ev';
  $B0:XSpec2:='CMPXCHG Eb,Gb';
  $B1:XSpec2:='CMPXCHG Ev,Gv';
  $B2:XSpec2:='LSS Gv,Mp';
  $B3:XSpec2:='BTR Ev,Gv';
  $B4:XSpec2:='LFS Gv,Mp';
  $B5:XSpec2:='LGS Gv,Mp';
  $B6:XSpec2:='MOVZX Gv,Eb';
  $B7:XSpec2:='MOVZX Gv,Ew';
  $BA:XSpec2:='@8 Ev,Ib';
  $BB:XSpec2:='BTC Ev,Gv';
  $BC:XSpec2:='BSF Gv,Ev';
  $BD:XSpec2:='BSR Gv,Ev';
  $BE:XSpec2:='MOVSX Gv,Eb';
  $BF:XSpec2:='MOVSX Gv,Ew';
  $C0:XSpec2:='XADD Eb,Gb';
  $C1:XSpec2:='XADD Ev,Gv';
  $C7:XSpec2:='@9 Mq';
  $C8..$CF:XSpec2:='BSWAP Zd';
 End;
End;

{ Coprocesseur x87 (D8h a DFh) }
Procedure XFpu(Op:Byte;Var Mn,Ops:TString);
Var
 I:Integer;
 St:TString;
Begin
 XModRM;
 Mn:='';
 Ops:='';
 I:=(Op-$D8)*8+XReg;
 If XMod<>3 Then Begin
  Mn:=XFM[I];
  Ops:=XPtrN(XFS[I])+XMem;
 End
  Else
 Begin
  St:='ST('+Chr(Ord('0')+XRM)+')';
  Case Op of
   $D8:Begin
    Mn:=XFA[XReg];
    If(XReg=2)or(XReg=3)Then Ops:=St
                        Else Ops:='ST, '+St;
   End;
   $D9:Case XReg of
    0:Begin Mn:='FLD';Ops:=St;End;
    1:Begin Mn:='FXCH';Ops:=St;End;
    2:If XRM=0 Then Mn:='FNOP';
    4..7:Mn:=XF9[(XReg-4)*8+XRM];
   End;
   $DA:If XReg<4 Then Begin
    Mn:=XFDA[XReg];
    Ops:='ST, '+St;
   End
    Else
   If(XReg=5)And(XRM=1)Then Mn:='FUCOMPP';
   $DB:Case XReg of
    0..3:Begin Mn:=XFDB[XReg];Ops:='ST, '+St;End;
    4:If XRM=2 Then Mn:='FNCLEX'Else
      If XRM=3 Then Mn:='FNINIT';
    5:Begin Mn:='FUCOMI';Ops:='ST, '+St;End;
    6:Begin Mn:='FCOMI';Ops:='ST, '+St;End;
   End;
   $DC:Begin
    Mn:=XFC[XReg];
    Ops:=St+', ST';
   End;
   $DD:Case XReg of
    0:Begin Mn:='FFREE';Ops:=St;End;
    2:Begin Mn:='FST';Ops:=St;End;
    3:Begin Mn:='FSTP';Ops:=St;End;
    4:Begin Mn:='FUCOM';Ops:=St;End;
    5:Begin Mn:='FUCOMP';Ops:=St;End;
   End;
   $DE:If(XReg=3)Then Begin
    If XRM=1 Then Mn:='FCOMPP';
   End
    Else
   Begin
    Mn:=XFE[XReg];
    Ops:=St+', ST';
   End;
   $DF:Case XReg of
    4:If XRM=0 Then Begin Mn:='FNSTSW';Ops:='AX';End;
    5:Begin Mn:='FUCOMIP';Ops:='ST, '+St;End;
    6:Begin Mn:='FCOMIP';Ops:='ST, '+St;End;
   End;
  End;
 End;
 If Mn=''Then XBad:=True;
End;

{ Decode l'instruction a l'adresse A }
Procedure X86Decode(A:LongInt;Mode32:Boolean;Var Mn,Ops:TString;Var Len:Integer);
Var
 B,Op:Byte;
 Spec,Tok,Pfx:TString;
 Rep:Byte;
 Lock,Done,TwoB:Boolean;
 I,P:Integer;
Begin
 XP:=A;
 XOver:=False;
 XBad:=False;
 XHasMRM:=False;
 XHasTgt:=False;
 XTarget:=0;
 XKind:=XK_NONE;
 XSeg:='';
 If Mode32 Then XOpSz:=4 Else XOpSz:=2;
 XAdSz:=XOpSz;
 Rep:=0;
 Lock:=False;
 Mn:='';
 Ops:='';
 { Prefixes }
 Repeat
  B:=XB;
  Done:=False;
  Case B of
   $26:XSeg:='ES';
   $2E:XSeg:='CS';
   $36:XSeg:='SS';
   $3E:XSeg:='DS';
   $64:XSeg:='FS';
   $65:XSeg:='GS';
   $66:XOpSz:=6-XOpSz;
   $67:XAdSz:=6-XAdSz;
   $F0:Lock:=True;
   $F2,$F3:Rep:=B;
   Else Done:=True;
  End;
 Until Done Or(XP-A>14);
 Op:=B;
 XOpc:=B;
 TwoB:=False;
 If(Op>=$D8)And(Op<=$DF)Then Begin
  XFpu(Op,Mn,Ops);
  Spec:='';
 End
  Else
 Begin
  If Op=$0F Then Begin
   TwoB:=True;
   Op:=XB;
   XOpc:=Op;
   Spec:=XSpec2(Op);
  End
   Else
  Spec:=XSpec1(Op);
  If Spec=''Then XBad:=True;
 End;
 If Not XBad And(Spec<>'')Then Begin
  P:=Pos(' ',Spec);
  If P=0 Then Begin
   Mn:=Spec;
   Spec:='';
  End
   Else
  Begin
   Mn:=Copy(Spec,1,P-1);
   Spec:=Copy(Spec,P+1,255);
  End;
  { Groupes : le champ reg de ModR/M choisit l'instruction }
  If Mn[1]='@'Then Begin
   XModRM;
   Case Mn[2] of
    '1':Mn:=XG1[XReg];
    '2':Mn:=XG2[XReg];
    '3':Begin
     Mn:=XG3[XReg];
     If XReg<2 Then Begin
      If Op=$F6 Then Spec:=Spec+',Ib'
                Else Spec:=Spec+',Iv';
     End;
    End;
    '4':If XReg=0 Then Mn:='INC'Else
        If XReg=1 Then Mn:='DEC'
                  Else XBad:=True;
    '5':Case XReg of
     0:Mn:='INC';
     1:Mn:='DEC';
     2:Begin Mn:='CALL';XKind:=XK_CALLI;End;
     3:Begin Mn:='CALL';Spec:='Ep';XKind:=XK_CALLI;End;
     4:Begin Mn:='JMP';XKind:=XK_JMPI;End;
     5:Begin Mn:='JMP';Spec:='Ep';XKind:=XK_JMPI;End;
     6:Mn:='PUSH';
     Else XBad:=True;
    End;
    '6':Begin
     Mn:=XG6[XReg];
     If Mn=''Then XBad:=True;
    End;
    '7':Begin
     Mn:=XG7[XReg];
     If Mn=''Then XBad:=True Else
     If(XReg=4)or(XReg=6)Then Spec:='Ew'
     Else If XMod=3 Then XBad:=True
                    Else Spec:='M';
    End;
    '8':Begin
     Mn:=XG8[XReg];
     If Mn=''Then XBad:=True;
    End;
    '9':If XReg=1 Then Mn:='CMPXCHG8B'
                  Else XBad:=True;
    'P':If XReg=0 Then Mn:='POP'
                  Else XBad:=True;
    'M':If XReg=0 Then Mn:='MOV'
                  Else XBad:=True;
   End;
  End;
  { Condition et formes 16/32 bits du mnemonique }
  P:=Pos('*',Mn);
  If P>0 Then Mn:=Copy(Mn,1,P-1)+XCC[XOpc And 15]+Copy(Mn,P+1,255);
  P:=Pos('/',Mn);
  If P>0 Then Begin
   If XOpSz=4 Then Mn:=Copy(Mn,P+1,255)
              Else Mn:=Copy(Mn,1,P-1);
  End;
  If Not TwoB Then Case Op of
   $90:If Rep=$F3 Then Begin Mn:='PAUSE';Rep:=0;End;
   $E3:If XAdSz=4 Then Mn:='JECXZ';
  End;
  { Taille explicite (PTR) d'un operande memoire seulement si aucun
    registre ne la donne deja }
  XNeedPtr:=(Pos('G',Spec)=0)And(Pos('Z',Spec)=0)And(Pos('AL',Spec)=0)And
            (Pos('eAX',Spec)=0)And(Pos('Sw',Spec)=0);
  If(Mn='MOVZX')or(Mn='MOVSX')Then XNeedPtr:=True;
  { Operandes }
  While(Spec<>'')And Not XBad Do Begin
   P:=Pos(',',Spec);
   If P=0 Then Begin
    Tok:=Spec;
    Spec:='';
   End
    Else
   Begin
    Tok:=Copy(Spec,1,P-1);
    Spec:=Copy(Spec,P+1,255);
   End;
   If Ops<>''Then Ops:=Ops+', ';
   Ops:=Ops+XOpnd(Tok);
  End;
  If Not TwoB Then Case Op of
   $D4,$D5:If Ops='0Ah'Then Ops:='';
  End;
  { Nature pour le flux de controle }
  If XKind=XK_NONE Then Begin
   If TwoB Then Begin
    If(Op>=$80)And(Op<=$8F)Then XKind:=XK_JCC;
   End
    Else
   Case Op of
    $70..$7F,$E0..$E3:XKind:=XK_JCC;
    $E9,$EB:XKind:=XK_JMP;
    $E8:XKind:=XK_CALL;
    $C2,$C3:XKind:=XK_RET;
    $CA,$CB:XKind:=XK_RETF;
    $CF:XKind:=XK_IRET;
    $EA:XKind:=XK_JMPF;
    $9A:XKind:=XK_CALLF;
    $F4:XKind:=XK_HLT;
    $CC,$CD,$CE,$F1:XKind:=XK_INT;
   End;
  End;
 End;
 Len:=XP-A;
 If XBad Or XOver Or(Len>15)Then Begin
  Mn:='DB';
  Ops:=XHx(XRead(A),2);
  Len:=1;
  XKind:=XK_BAD;
  XHasTgt:=False;
  Exit;
 End;
 { Prefixes de repetition et de verrouillage }
 Pfx:='';
 If Lock Then Pfx:='LOCK ';
 If Rep=$F2 Then Pfx:=Pfx+'REPNE ' Else
 If Rep=$F3 Then Begin
  If(Copy(Mn,1,4)='CMPS')or(Copy(Mn,1,4)='SCAS')Then Pfx:=Pfx+'REPE '
                                                 Else Pfx:=Pfx+'REP ';
 End;
 { Segment force sur une instruction sans operande memoire (MOVS...) }
 If(XSeg<>'')And(Pos(':',Ops)=0)Then Pfx:=XSeg+': '+Pfx;
 Mn:=Pfx+Mn;
End;

{ Relogement COFF dans [A, A+L) de la section desassemblee }
Function CoffRelocNote(A,L:LongInt):String;Forward;

{ Segment OMF de classe CODE (ou dont le nom finit par TEXT/CODE) }
Function IsCodeSeg(Seg:Integer):Boolean;
Var
 C,N:String;
Begin
 IsCodeSeg:=False;
 If (Seg<1) Or (Seg>si) Or (Seg>MaxNames) Then Exit;
 C:=UpperStr(sclass[Seg]);
 N:=UpperStr(sname[Seg]);
 IsCodeSeg:=(Pos('CODE',C)>0) Or (Copy(N,Length(N)-3,4)='TEXT') Or
            (Copy(N,Length(N)-3,4)='CODE');
End;

{ Corrections (FIXUPP OMF ou relogements COFF) dans [A, A+L) }
Function FixNote(A,L:LongInt):String;
Var
 I,J:Integer;
 S,Loc:String;
 Dup:Boolean;
Begin
 If CodeFromObj Then Begin
  FixNote:=CoffRelocNote(A,L);
  Exit;
 End;
 S:='';
 For I:=0 To FixN-1 Do
  If (CodeBase+FixOfs[I]>=A) And (CodeBase+FixOfs[I]<A+L) Then Begin
   { Meme cible deja annoncee (OFFSET puis BASE d'un pointeur) ? }
   Dup:=False;
   For J:=0 To I-1 Do
    If (CodeBase+FixOfs[J]>=A) And (CodeBase+FixOfs[J]<A+L) And
       (FixTxt[J]=FixTxt[I]) Then Dup:=True;
   If Not Dup Then Begin
    Loc:=FixLoc[I];
    For J:=I+1 To FixN-1 Do
     If (CodeBase+FixOfs[J]>=A) And (CodeBase+FixOfs[J]<A+L) And
        (FixTxt[J]=FixTxt[I]) Then Loc:=Loc+'+'+FixLoc[J];
    If S<>'' Then S:=S+', ';
    S:=S+Loc+' '+FixTxt[I];
   End;
  End;
 FixNote:=S;
End;

Procedure DisasmCode(Use32:Boolean);
Var
 A:LongInt;
 L,J,Pass,ColM:Integer;
 Mn,Ops:TString;
 S,Lb:String;
 Found:Boolean;
Begin
 WriteLn(FileOutput);
 If Use32 Then WriteLn(FileOutput,'        ; d'#130'sassemblage (80386, 32 bits)')
          Else WriteLn(FileOutput,'        ; d'#130'sassemblage (8086, 16 bits)');
 XEnd:=CodeBase+CodeLen;
 LocN:=0;
 { Premiere passe : cibles des sauts internes au bloc (loc_) }
 For Pass:=1 To 2 Do Begin
  A:=CodeBase;
  While A<CodeBase+CodeLen Do Begin
   If Pass=2 Then Begin
    Lb:=LabelAt(A);
    If Lb<>'' Then WriteLn(FileOutput,Lb,':');
   End;
   X86Decode(A,Use32,Mn,Ops,L);
   If L<1 Then L:=1;
   If Pass=1 Then Begin
    If XHasTgt And (XTarget>=CodeBase) And (XTarget<CodeBase+CodeLen) And
       (FixNote(A,L)='') And (LabelAt(XTarget)='') And (LocN<MaxLoc) Then Begin
     LocAdr[LocN]:=XTarget;
     Inc(LocN);
    End;
   End
    Else
   Begin
    If Use32 Then S:=LongHex2Str(A) Else S:=HexWord2Str(A);
    S:='  '+S+': ';
    For J:=0 To L-1 Do If J<7 Then S:=S+ByteHex2Str(XRead(A+J))+' ';
    If L>7 Then S:=S+'+';
    { Colonnes : octets, mnemonique, operandes, correction }
    If Use32 Then ColM:=34 Else ColM:=26;
    While Length(S)<ColM Do S:=S+' ';
    S:=S+Mn;
    If Ops<>'' Then Begin
     While Length(S)<ColM+8 Do S:=S+' ';
     S:=S+Ops;
    End;
    Lb:=FixNote(A,L);
    If Lb<>'' Then Begin
     If Use32 Then J:=ColM+20 Else J:=ColM+18;
     While Length(S)<J Do S:=S+' ';
     S:=S+' ; '+Lb;
    End;
    WriteLn(FileOutput,S);
   End;
   Inc(A,L);
  End;
 End;
 LocN:=0;
End;

{ Code OMF en attente : desassemble avec ses corrections }
Procedure FlushCode;Begin
 If Not PendCode Then Exit;
 PendCode:=False;
 DisasmCode(suse32[CodeSeg]);
 WriteLn(FileOutput);
 FixN:=0;
End;

Procedure LogicalRef;
Var
 Tg:String;
Begin
 d:=getb;
 If bit(d,8)Then Write(FileOutput,'  FR:THREAD #',fld(d,5,3))
  Else
 Begin
  Write(FileOutput,'  FR: ');
  Case fld(d,5,3) of  { Seulement F0..F5 est autorise }
   0:Write(FileOutput,'SEG(',SN(getx),')');
   1:Write(FileOutput,'GRP(',GN(getx),')');
   2:Write(FileOutput,'EXT(',EN(getx),')');
   3:Write(FileOutput,'AT ',HexWord2Str(getx));
   4:Write(FileOutput,'LOCATION');
   5:Write(FileOutput,'TARGET  ');
   6:Write(FileOutput,'  NONE  ')
   Else Error('Mauvais cadre')
  End
 End;
 If bit(d,4)Then Begin
  Tg:='THREAD #'+Chr(48+fld(d,1,2));
  If not bit(d,3)Then Tg:=Tg+' ,'+DispStr(GetD(Rec32));
  Write(FileOutput,'   TG:',Tg);
 End
  Else
 Begin
  Case fld(d,1,3) of
   0:Tg:='SEG('+SN(getx)+'),'+DispStr(GetD(Rec32));
   1:Tg:='GRP('+GN(getx)+'),'+DispStr(GetD(Rec32));
   2:Tg:='EXT('+EN(getx)+'),'+DispStr(GetD(Rec32));
   3:Tg:='AT '+HexWord2Str(getx);
   4:Tg:='SEG('+SN(getx)+')';
   5:Tg:='GRP('+GN(getx)+')';
   6:Tg:='EXT('+EN(getx)+')';
   Else Begin
    Tg:='';
    Error('Mauvaise destination');
   End;
  End;
  Write(FileOutput,'   TG: ',Tg);
 End;
 LastTgt:=Tg;
End;

Procedure RHEADR;
Var
 S:String;
Begin
 RLen:=GetI;
 RLeft:=RLen;
 S:=GetName;
 If OutputLanguage<>LangTurboPascal Then Begin
  Write(FileOutput,rlen:6,' R-MODULE: ':15);
  Write(FileOutput,S);
  While RLeft>1 Do Write(FileOutput,ByteHex2Str(GetB):4);
 End
  Else
 While RLeft>1 Do Dum:=GetB;
End;

Procedure REGINT;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' REGINT: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure REDATA;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' REDATA: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure RIDATA;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' RIDATA: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure OVLDEF;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' OVLDEF: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure ENDREC;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' ENDREC');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure BLKREC;
Var
 sg,gr:Integer;
Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 WriteLn(FileOutput,rlen:6,' BLKREC: ');
 gr:=getx; sg:=getx;
 Write(FileOutput,getname);
 If(gr=0)and(sg<>0)Then Write(FileOutput,'  dans SEG( ',SN(sg),' )  ')
                   Else Error('Combinaison de groupe et de segment invalide pour le BLOC');
 Write(' '#133' ', HexWord2Str(geti),' longueur= ',HexWord2Str(geti),'    ');
 While rleft>1 do Write(FileOutput,ByteHex2Str(getb):4)
End;

Procedure BLKEND;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 Writeln(FileOutput,rlen:6,' BLKEND');
 If rlen<>1 Then Error( 'Bloc de fin n''est pas d''une longueur d''un octet');
End;

Procedure DEBSYM;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' DEBSYM: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure THEADR;
Var
 S:String;
Begin
 RLen:=GetI;
 RLeft:=RLen;
 S:=GetName;
 Masm10:=False;
 Masm10Fix:=True;
 If OutputLanguage<>LangTurboPascal Then Begin
  Write(FileOutput,rlen:6,' T-MODULE: ':15);
  Write(FileOutput,S);
 End;
End;

Procedure LHEADR;
Var
 S:String;
Begin
 RLen:=GetI;
 RLeft:=RLen;
 S:=GetName;
 Masm10:=False;
 Masm10Fix:=True;
 If OutputLanguage<>LangTurboPascal Then Begin
  Write(FileOutput,rlen:6,' L-MODULE: ':15);
  Write(FileOutput,S);
  While RLeft>1 Do Write(FileOutput,ByteHex2Str(GetB):4);
 End
  Else
 While RLeft>1 Do Dum:=GetB;
End;

Procedure PEDATA;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' PEDATA: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure PIDATA;Begin
 RLen:=GetI;
 RLeft:=RLen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' PIDATA: ');
 While RLeft>1 Do Begin
  D:=GetB;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
 End;
End;

Procedure COMENT;
Var
 Txt:String;
 Cl:Byte;
Begin
 Txt:='';
 If OutputLanguage=LangTurboPascal Then Begin
  { le commentaire est lu quand meme : il dit si l'objet vient de
    MASM.PAS 1.0 }
  rlen:=geti;
  rleft:=rlen;
  d:=getb;
  Cl:=getb;
  While rleft>1 Do Begin
   d:=getb;
   If (d>=32) And (Length(Txt)<255) Then Txt:=Txt+char(d);
  End;
  If (Cl=0) And (Pos('MASM.PAS 1.0',UpperStr(Txt))>0) Then Masm10:=True;
  Exit;
 End;
 rlen:=geti;
 Write(FileOutput,rlen:6,' COMMENTAIRE, ':15);
 d:=getb;
 If($80 and d)<>0 Then Write(FileOutput,'NoPurge, ');
 If($40 and d)<>0 Then Write(FileOutput,'NoList, ');
 Cl:=getb;
 Write(FileOutput,'Class=',Cl,': ');
 { Texte du commentaire (un octet de longueur eventuel n'est pas affiche) }
 For i:=4 to rlen do Begin
  d:=getb;
  If d>=32 Then Begin
   Write(FileOutput,char(d));
   If Length(Txt)<255 Then Txt:=Txt+char(d);
  End;
 End;
 { OS2-Zero (demande 168) : un objet de MASM.PAS 1.0 est lu a part
   (corrections, groupe et MODEND de l'ancien format) }
 If (Cl=0) And (Pos('MASM.PAS 1.0',UpperStr(Txt))>0) Then Begin
  Masm10:=True;
  WriteLn(FileOutput);
  Write(FileOutput,'        -> objet MASM 1.0 (ancien format), lu comme LINK le lit');
 End;
End;

Procedure MODEND;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 RLen:=GetI;
 RLeft:=RLen;
 Write(FileOutput,rlen:6,' MODEND:');
 d:=getb;
 If bit(d,8)Then Write(FileOutput,'PRINCIPAL, ')
            Else Write(FileOutput,'NON_PRINCIPAL');
 If fld(d,2,5)<>0 Then Error('Erreur de format de type de module');
 If bit(d,7) And Masm10 And (RLeft>1) Then Begin
  { MASM.PAS 1.0 : 00h, segment du cadre, un octet 00h de trop, segment
    de la cible, deplacement }
  d:=getb;
  Write(FileOutput,'  FR: SEG(',SN(getx),')');
  d:=getb;
  Write(FileOutput,'   TG: SEG(',SN(getx),'),',DispStr(GetI));
  Write(FileOutput,'  (MASM 1.0 : octet 00h de trop ignor'#130')');
  Exit;
 End;
 If bit(d,7) Then Begin
  If bit(d,1)Then LogicalRef
             Else Write(FileOutput,'  adresse physique ',HexWord2Str(GetI),':',DispStr(GetD(Rec32)));
 End;
End;

Procedure EXTDEF;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=GetI;
 rleft:=rlen;
 Write(FileOutput,rlen:6,' EXTERNE:');
 While rleft>2 do Begin
  If ei<MaxNames Then ei:=ei+1;
  EName[ei]:=GetName;
  WriteLn(FileOutput);
  Write(FileOutput,'"'+EName[ei]+'"':10,' , type #',GetX)
 End
End;

Procedure TYPDEF;
Var
 v:Real;
Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 RLen:=GetI;
 RLeft:=rlen;
 Write(FileOutput,rlen:6,' TYPDEF:',GetName);
 While rleft>1 do Begin
  WriteLn(FileOutput);
  Write(FileOutput,ByteHex2Str(getb),':');
  i:=1;
  Repeat
   i:=i+1;
   d:=GetB;
   v:=0;
   Case d of
    0..128: write(FileOutput,d);
    129:write(FileOutput,HexWord2Str(geti));
    132:Begin
     v:=GetB;
     v:=GetB*256+v;
     v:=GetB*65536.0+v;
     write(FileOutput,v:8:0)
    End;
    136:Begin
     v:=GetB;
     v:=GetB*256+v;
     v:=GetB*65536.0+v;
     v:=GetB*16777216.0+v;
     write(FileOutput,v:8:0)
    End;
    Else Error('Mauvaise feuille de champ de descripteur');
   End;
   Write(FileOutput,' ');
  Until (i>8)or(RLeft<=1);
 End;
End;

Procedure PUBDEF;
Var
 gr,sg:Integer;
 PublicName:String;
 PublicOfs,PublicType:Integer;
Begin
 rlen:=geti;
 rleft:=rlen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' PUBLICS  ');
 gr:=getx;
 sg:=getx;
 If(gr=0)and(sg=0)Then Begin
  PublicOfs:=GetI;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,' CADRE=',HexWord2Str(PublicOfs));
 End
  Else
 If OutputLanguage<>LangTurboPascal Then Begin
  If gr<>0 Then Write(FileOutput,'pour Gr= ',GN(gr),' Seg=',SN(sg))
           Else Write(FileOutput,'pour Seg= ',SN(sg));
 End;
 While rleft>1 do Begin
  PublicName:=GetName;
  PublicOfs:=GetI;
  PublicType:=GetX;
  If pi<100 Then Begin
   pi:=pi+1;
   pname[pi]:=PublicName;
   pseg[pi]:=sg;
   pofs[pi]:=PublicOfs;
  End;
  If OutputLanguage<>LangTurboPascal Then Begin
   WriteLn(FileOutput);
   Write(FileOutput,PublicName:30,' '#133' ',HexWord2Str(PublicOfs),' , type=',PublicType)
  End;
 End;
End;

Procedure PUBDEFL;
Var
 gr,sg:Integer;
 PublicName:String;
 PublicOfs:LongInt;
 PublicType:Integer;
Begin
 rlen:=geti;
 rleft:=rlen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' PUBLICS32 ');
 gr:=getx;
 sg:=getx;
 If(gr=0)and(sg=0)Then Begin
  PublicOfs:=GetI;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,' CADRE=',HexWord2Str(PublicOfs));
 End
  Else
 If OutputLanguage<>LangTurboPascal Then Begin
  If gr<>0 Then Write(FileOutput,'pour Gr= ',GN(gr),' Seg=',SN(sg))
           Else Write(FileOutput,'pour Seg= ',SN(sg));
 End;
 While rleft>1 do Begin
  PublicName:=GetName;
  PublicOfs:=GetL;
  PublicType:=GetX;
  If pi<100 Then Begin
   pi:=pi+1;
   pname[pi]:=PublicName;
   pseg[pi]:=sg;
   pofs[pi]:=PublicOfs;
  End;
  If OutputLanguage<>LangTurboPascal Then Begin
   WriteLn(FileOutput);
   Write(FileOutput,PublicName:30,' '#133' ',LongHex2Str(PublicOfs),' , type=',PublicType)
  End;
 End;
End;

Procedure LOCSYM;
Var
 gr,sg:Integer;
 LocalName:String;
 LocalOfs,LocalType:Integer;
Begin
 rlen:=geti;
 rleft:=rlen;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' LOCAUX   ');
 gr:=getx;
 sg:=getx;
 If(gr=0)and(sg=0)Then Begin
  LocalOfs:=GetI;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,' CADRE=',HexWord2Str(LocalOfs));
 End
  Else
 If OutputLanguage<>LangTurboPascal Then Begin
  If gr<>0 Then Write(FileOutput,'pour Gr= ',GN(gr),' Seg=',SN(sg))
           Else Write(FileOutput,'pour Seg= ',SN(sg));
 End;
 While rleft>1 do Begin
  LocalName:=GetName;
  LocalOfs:=GetI;
  LocalType:=GetX;
  If pi<100 Then Begin
   pi:=pi+1;
   pname[pi]:=LocalName;
   pseg[pi]:=sg;
   pofs[pi]:=LocalOfs;
  End;
  If OutputLanguage<>LangTurboPascal Then Begin
   WriteLn(FileOutput);
   Write(FileOutput,LocalName:30,' '#133' ',HexWord2Str(LocalOfs),' , type=',LocalType)
  End;
 End;
End;

Procedure LINNUM;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 Writeln(FileOutput,rlen:6,' Num'#130'ro de lignes:' );
 dum:=getx;
 Write(FileOutput,{' Gr:',GN(getx),}' Seg:',SN(getx));
 While rleft>1 do Begin
  WriteLn(FileOutput);
  Write(FileOutput,'LIGNE: ',geti:6,' '#133' ',HexWord2Str(geti));
 End;
End;

Procedure LNAMES;
Var
 S:String;
Begin
 rlen:=geti;
 If OutputLanguage<>LangTurboPascal Then WriteLn(FileOutput,rlen:6,'LNAMES:':15);
 rleft:=rlen;
 { Les indices LNAMES se suivent d'un enregistrement a l'autre }
 While rleft>1 Do Begin
  S:=getname;
  If ni<MaxNames Then ni:=ni+1;
  lname[ni]:=S;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ni:6,': ',S:12);
 End;
End;

Procedure SEGDEF;
Var
 fr,ofs,len,w,SegName,ClassName:Integer;
Begin
 fr:=0; ofs:=0;
 RLen:=GetI;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6);
 d:=getb;
 If fld(d,6,3)=0 then Begin
  fr:=geti;
  ofs:=getb
 End;
 Len:=GetI;
 If si<MaxNames Then si:=si+1;
 SegName:=GetX;
 sname[si]:=LN(SegName);
 suse32[si]:=(d and 1)<>0;
 If OutputLanguage<>LangTurboPascal Then Begin
  Write(FileOutput,' SEGM(',sname[si]:12,' )   ');
  Case fld(d,6,3) of
   0:Write(FileOutput,' '#133' ',HexWord2Str(fr):4,':',HexWord2Str(ofs):2);
   1:Write(FileOutput,'BYTE');
   2:Write(FileOutput,'WORD');
   3:Write(FileOutput,'PARA');
   4:Write(FileOutput,'PAGE')
  End;
  Case fld(d,3,3) of
   0:If(d shr 5)<>0 Then Write(FileOutput,' NOCOMB');
   1,3:Error('Mauvaise combination de type');
   2,4,7:Write(FileOutput,' PUBLIC');
   5:    Write(FileOutput,'  STACK');
   6:    Write(FileOutput,' COMMON')
  End;
  Write(FileOutput,' SIZE=');
  If bit(d,2)Then Write(FileOutput,'10000')
             Else Write(FileOutput,HexWord2Str(len));
 End
  Else
 Begin
  Case fld(d,3,3) of
   1,3:Error('Mauvaise combination de type');
  End;
 End;
 ClassName:=GetX;
 sclass[si]:=LN(ClassName);
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,' Class:',LN(ClassName):8);
 w:=GetX;
 If (OutputLanguage<>LangTurboPascal)And(LN(w)<>'') then Write(FileOutput,' Recouvrement:',LN(w):8);
 If (OutputLanguage<>LangTurboPascal)And suse32[si] then Write(FileOutput,' USE32');
End;

Procedure SEGDEFL;
Var
 fr,ofs,w,SegName,ClassName:Integer;
 len:LongInt;
Begin
 fr:=0; ofs:=0;
 RLen:=GetI;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6);
 d:=getb;
 If fld(d,6,3)=0 then Begin
  fr:=geti;
  ofs:=getb
 End;
 Len:=GetL;
 If si<MaxNames Then si:=si+1;
 SegName:=GetX;
 sname[si]:=LN(SegName);
 suse32[si]:=(d and 1)<>0;
 If OutputLanguage<>LangTurboPascal Then Begin
  Write(FileOutput,' SEGM32(',sname[si]:12,' ) ');
  Case fld(d,6,3) of
   0:Write(FileOutput,' '#133' ',HexWord2Str(fr):4,':',HexWord2Str(ofs):2);
   1:Write(FileOutput,'BYTE');
   2:Write(FileOutput,'WORD');
   3:Write(FileOutput,'PARA');
   4:Write(FileOutput,'PAGE')
  End;
  Case fld(d,3,3) of
   0:If(d shr 5)<>0 Then Write(FileOutput,' NOCOMB');
   1,3:Error('Mauvaise combination de type');
   2,4,7:Write(FileOutput,' PUBLIC');
   5:    Write(FileOutput,'  STACK');
   6:    Write(FileOutput,' COMMON')
  End;
  Write(FileOutput,' SIZE=');
  If bit(d,2)Then Write(FileOutput,'100000000')
             Else Write(FileOutput,LongHex2Str(len));
 End
  Else
 Begin
  Case fld(d,3,3) of
   1,3:Error('Mauvaise combination de type');
  End;
 End;
 ClassName:=GetX;
 sclass[si]:=LN(ClassName);
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,' Class:',LN(ClassName):8);
 w:=GetX;
 If (OutputLanguage<>LangTurboPascal)And(LN(w)<>'') then Write(FileOutput,' Recouvrement:',LN(w):8);
 If (OutputLanguage<>LangTurboPascal)And suse32[si] then Write(FileOutput,' USE32');
End;

Procedure GRPDEF;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 If gi<MaxNames Then gi:=gi+1;
 gname[gi]:=LN(getx);
 If Masm10 And (gname[gi]='') Then
  Write(FileOutput, rlen:6,' GROUPE: DGROUP (nom vide dans l''objet MASM 1.0) de ')
 Else
  Write(FileOutput, rlen:6,' GROUPE: ',gname[gi],' de ');
 While rleft>1 do If getb<>$FF Then Error('Mauvais descripteur de groupe')
                               Else Write(FileOutput,SN(getx),' ');
End;

{ ============================================================
  FIXUPP10 : corrections d'un objet de MASM.PAS 1.0 (demande 168)
  ------------------------------------------------------------
  MASM.PAS 1.0 (commentaire "Assembled by MASM.PAS 1.0") ecrivait
  chaque correction ainsi, hors de la norme OMF :
    - le mot LOCAT octet de POIDS FAIBLE d'abord (bits 7-0 de
      l'emplacement, puis 1 M type bits 9-8) : lu selon la norme, son
      premier octet passait pour un THREAD ;
    - FIXDAT annoncait le cadre F0 (segment) sans donnee de cadre : le
      cadre est en fait celui de la cible (LINK le lit ainsi) ;
    - bit M a 0 pour les corrections de segment (BASE) ;
    - le deplacement de la cible, s'il n'est pas nul, est ecrit apres
      l'index de la cible ET deja dans les donnees du LEDATA (LINK
      n'ajoute pas pour ces objets) ;
    - en tete du premier FIXUPP du module, des corrections a
      l'emplacement 0 laissees par la passe 1 (LINK les ignore) ;
    - un emplacement pouvait etre coupe entre deux LEDATA.
  DISOBJ decode ce format et l'affiche avec les memes mots que les
  corrections ordinaires, plus ces remarques.
  ============================================================ }
Procedure FIXUPP10;
Var
 B1,B2,Fd,Lt:Byte;
 Locat:LongInt;
 Dro,Sz:Integer;
 Ti:Integer;
 Disp:LongInt;
 HasDisp,Parasite,Lead:Boolean;
 LocS:String[12];
 Tg:String;
Begin
 Lead:=Masm10Fix;
 Masm10Fix:=False;
 RLen:=GetI;
 RLeft:=RLen;
 Write(FileOutput,rlen:6,' FIXUPP:  (ancien format MASM 1.0 : cadre = celui de la cible)');
 While rleft>1 do Begin
  WriteLn(FileOutput);
  B1:=GetB;
  B2:=GetB;
  Locat:=LongInt(B1)+256*LongInt(B2);
  Lt:=(Locat Shr 10) And 15;
  Dro:=Locat And $3FF;
  Fd:=GetB;
  Ti:=GetX;
  HasDisp:=(Fd And 4)=0;
  Disp:=0;
  If HasDisp Then Disp:=GetI;
  { corrections parasites de la passe 1 : en tete du premier FIXUPP }
  Parasite:=Lead And (Dro=0);
  If Not Parasite Then Lead:=False;
  Write(FileOutput,' FIXUP: ');
  { une base ou un pointeur est toujours relatif au cadre }
  If ((Locat And $4000)<>0) Or (Lt=2) Or (Lt=3) Then Write(FileOutput,' SEGM-REL,')
                                                 Else Write(FileOutput,' SELF-REL,');
  Sz:=2;
  Case Lt of
   0:Begin LocS:='LOBYTE'; Sz:=1; End;
   1:LocS:='OFFSET';
   2:LocS:='BASE';
   3:Begin LocS:='POINTER'; Sz:=4; End;
   4:Begin LocS:='HIBYTE'; Sz:=1; End;
   5:LocS:='OFFSET-C';
   Else LocS:='TYPE'+Chr(48+(Lt Mod 10));
  End;
  While Length(LocS)<8 Do LocS:=LocS+' ';
  Write(FileOutput,LocS,',');
  Write(FileOutput,'DRO=',HexWord2Str(Dro):4,'  ');
  Case Fd And 3 Of
   0:Tg:='SEG('+SN(Ti)+')';
   1:Tg:='GRP('+GN(Ti)+')';
   2:Tg:='EXT('+EN(Ti)+')';
   Else Tg:='AT '+HexWord2Str(Ti);
  End;
  If HasDisp Then Write(FileOutput,'  FR: TARGET     TG: ',Tg,',',DispStr(Disp))
             Else Write(FileOutput,'  FR: TARGET     TG: ',Tg);
  If (Lt=2) And ((Locat And $4000)=0) Then Write(FileOutput,'  (M=0 dans l''objet)');
  If HasDisp Then Write(FileOutput,'  (d'#130'placement aussi dans les donn'#130'es)');
  If Parasite Then
   Write(FileOutput,'  <- parasite de la passe 1 de MASM 1.0 (ignor'#130'e par LINK)')
  Else If (LastDataLen>0) And (Dro+Sz>LastDataLen) Then
   Write(FileOutput,'  (emplacement coup'#130' entre deux LEDATA)');
  { Correction retenue pour annoter le code desassemble }
  If PendCode And (FixN<MaxFix) And Not Parasite Then Begin
   FixOfs[FixN]:=Dro;
   While (LocS<>'') And (LocS[Length(LocS)]=' ') Do Delete(LocS,Length(LocS),1);
   FixLoc[FixN]:=LocS;
   FixTxt[FixN]:=Tg;
   Inc(FixN);
  End;
 End;
End;

Procedure FIXUPP;
Var
 Fr,P:Boolean;
 M:Byte;
 Dro:Integer;
 LocS:String[12];
Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 If Masm10 Then Begin
  FIXUPP10;
  Exit;
 End;
 RLen:=GetI;
 RLeft:=RLen;
 Write(FileOutput,rlen:6,' FIXUPP: ');
 While rleft>1 do Begin
  WriteLn(FileOutput);
  d:=getb;
  If Not bit(d,8) Then Begin
   m:=fld(d,3,3);
   fr:=bit(d,7);
   If bit(d,6)Then Error('Processus l'#130'ger Z_bit=1');
   Write(FileOutput,'     TRD #',fld(d,1,2),'   ');
   If fr Then Begin
    Case m of
     0:write(FileOutput,'FR:SEG(',SN(getx),')');
     1:write(FileOutput,'FR:GRP(',GN(getx),')');
     2:write(FileOutput,'FR:EXT(',EN(getx),')');
     3:write(FileOutput,'FR:AT ',HexWord2Str(getx));
     4:write(FileOutput,'LOCATION');
     5:write(FileOutput,'TARGET  ');
     6:write(FileOutput,'  NONE  ')
     Else Error('Mauvais cadre')
   End;
   End
    Else
   Begin
    Case m of
     0:write(FileOutput,'TG:SEG(',SN(getx),'), xxxx');
     1:write(FileOutput,'TG:GRP(',GN(getx),'), xxxx');
     2:write(FileOutput,'TG:EXT(',EN(getx),'), xxxx');
     3:write(FileOutput,'TG:AT ',HexWord2Str(getx));
     4:write(FileOutput,'TG:SEG(',SN(getx),')');
     5:write(FileOutput,'TG:GRP(',GN(getx),')');
     6:write(FileOutput,'TG:EXT(',EN(getx),')');
     Else Error('Mauvaise destination');
    End;
   End;
  End
   Else
  Begin
   Write(FileOutput,' FIXUP: ');
   If bit(d,7)Then Write(FileOutput,' SEGM-REL,')
              Else Write(FileOutput,' SELF-REL,');
   Case fld(d,3,4) of
    0:LocS:='LOBYTE';
    1:LocS:='OFFSET';
    2:LocS:='BASE';
    3:LocS:='POINTER';
    4:LocS:='HIBYTE';
    5:LocS:='OFFSET-C';
    9:LocS:='OFFSET32';
    11:LocS:='POINTR48';
    13:LocS:='OFFST32C';
    Else Begin
     LocS:='';
     Error('Type d''emplacement invalide');
    End;
   End;
   If Failed Then Break;
   While Length(LocS)<8 Do LocS:=LocS+' ';
   Write(FileOutput,LocS,',');
   Dro:=256*fld(d,1,2)+getb;
   Write(FileOutput,'DRO=',HexWord2Str(Dro):4,'  ');
   LastTgt:='';
   LogicalRef;
   { Correction retenue pour annoter le code desassemble }
   If PendCode And (FixN<MaxFix) Then Begin
    FixOfs[FixN]:=Dro;
    While (LocS<>'') And (LocS[Length(LocS)]=' ') Do Delete(LocS,Length(LocS),1);
    FixLoc[FixN]:=LocS;
    FixTxt[FixN]:=LastTgt;
    Inc(FixN);
   End;
  End
 End
End;

Procedure WriteTurboPascalData(Seg:Integer;Ofs:LongInt);
Var
 Cn:Byte;
Begin
 WriteLn(FileOutput,'Function ',GeneratedProcName(Seg,Ofs),':Boolean;Assembler;');
 WriteLn(FileOutput,'ASM');
 While RLeft<>1 Do Begin
  Write(FileOutput,' DB ');
  Cn:=0;
  While (Cn<12) And (RLeft<>1) Do Begin
   d:=GetB;
   If Cn<>0 Then Write(FileOutput,',');
   Write(FileOutput,'$',ByteHex2Str(d));
   Cn:=Cn+1;
  End;
  WriteLn(FileOutput);
 End;
 WriteLn(FileOutput,'END;');
End;

Procedure LEDATA;
Var
 cn:byte;
 ofs,DataStart:LongInt;
 Seg:Integer;
 St:String[16];
Begin
 rlen:=GetI;
 rleft:=rlen;
 Seg:=GetX;
 If OutputLanguage<>LangTurboPascal Then Write(FileOutput,rlen:6,' ENUMERATION DE DONNEES pour ',SN(Seg),' DEPLACEMENT=');
 ofs:=GetD(Rec32);
 If OutputLanguage=LangTurboPascal Then Begin
  WriteTurboPascalData(Seg,Ofs);
  Exit;
 End;
 If Rec32 Then writeln(FileOutput,LongHex2Str(ofs))
          Else writeln(FileOutput,HexWord2Str(ofs));
 DataStart:=bufp;
 CodeBase:=ofs;
 CodeLen:=rleft-1;
 If CodeLen<0 Then CodeLen:=0;
 LastDataLen:=CodeLen;
 While rleft>1 Do Begin
  cn:=0;st:='';
  If Rec32 Then Write(FileOutput,LongHex2Str(ofs),': ')
           Else Write(FileOutput,HexWord2Str(ofs),': ');
  ofs:=ofs+16;
  While (cn<16) and (rleft>1) do Begin
   D:=GetB;
   Write(FileOutput,ByteHex2Str(d),' ');
   If cn=7 Then Write(FileOutput,'- ');
   d:=d and $7F;
   If d<32 Then st:=st+'.'
           Else st:=st+chr(d);
   cn:=cn+1;
  End;
  For i:=cn to 16 do Write(FileOutput,'   ');
  WriteLn(FileOutput,st);
 End;
 { Segment de code : desassemblage des octets de l'enregistrement }
 { Segment de code : desassemble apres les FIXUPP qui le suivent }
 If IsCodeSeg(Seg) And (CodeLen>0) Then Begin
  For i:=0 To CodeLen-1 Do CodeBuf[i]:=RecBuf[DataStart+i];
  CodeSeg:=Seg;
  CodeSym:=0;
  CodeFromObj:=False;
  PendCode:=True;
  FixN:=0;
 End;
End;

Procedure LIDATA;

 Procedure IteratedBlock;
 Var
  blc,i,j:Integer;
 Begin
  If RLeft<=1 Then Exit;
  Write(FileOutput,GetD(Rec32),'*/');
  blc:=geti;
  If blc=0 Then For i:=1 to getb do Write(FileOutput,ByteHex2Str(getb):3)
           Else For j:=1 to blc do IteratedBlock;
  Write(FileOutput,'/')
 End;

Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 WriteLn(FileOutput,rlen:6,' DONNEES ITERATIVE pour ',SN(getx),' DEPLACEMENT=',DispStr(GetD(Rec32)));
 While rleft>1 do IteratedBlock
End;

Procedure LIDATAL;

 Procedure IteratedBlock32;
 Var
  RepeatCount,BlockCount,DataCount,I,J:LongInt;
 Begin
  If RLeft<=1 Then Exit;
  RepeatCount:=GetL;
  BlockCount:=GetI;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,LongHex2Str(RepeatCount),'*/');
  If BlockCount=0 Then Begin
   DataCount:=GetI;
   If OutputLanguage<>LangTurboPascal Then Write(FileOutput,HexWord2Str(DataCount),':');
   For I:=1 To DataCount Do Begin
    D:=GetB;
    If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):3);
   End;
  End
   Else
  For J:=1 To BlockCount Do IteratedBlock32;
  If OutputLanguage<>LangTurboPascal Then Write(FileOutput,'/');
 End;

Var
 Seg,Ofs:LongInt;
Begin
 RLen:=GetI;
 RLeft:=RLen;
 Seg:=GetX;
 Ofs:=GetL;
 If OutputLanguage=LangTurboPascal Then Begin
  While RLeft>1 Do Dum:=GetB;
  Exit;
 End;
 WriteLn(FileOutput,rlen:6,' DONNEES ITERATIVE32 pour ',SN(Seg),' DEPLACEMENT=',LongHex2Str(Ofs));
 While RLeft>1 Do IteratedBlock32;
End;

Procedure LIBHED;Begin
 UnsupportedRecord('LIBHED');
End;

Procedure LIBNAM;Begin
 UnsupportedRecord('LIBNAM');
End;

Procedure LIBLOC;Begin
 UnsupportedRecord('LIBLOC');
End;

Procedure LIBDIC;Begin
 UnsupportedRecord('LIBDIC');
End;

Procedure COMDEF;Begin
 If OutputLanguage=LangTurboPascal Then Begin
  SkipRecord;
  Exit;
 End;
 rlen:=geti;
 rleft:=rlen;
 Write(FileOutput,rlen:6,' COMDEF:');
 While rleft>2 do Begin
  If ei<MaxNames Then ei:=ei+1;
  ename[ei]:=getname;
  WriteLn(FileOutput);
  Write(FileOutput,'"'+ename[ei]+'"':10,' , type #',getx,'  ',ByteHex2Str(getb),ByteHex2Str(getb));
 End;
End;

Procedure LEXTDEF;Begin
 UnsupportedRecord('LEXTDEF');
End;

Procedure LPUBDEF;Begin
 UnsupportedRecord('LPUBDEF');
End;

Procedure LPUBDF2;Begin
 UnsupportedRecord('LPUBDF2');
End;

Procedure LCOMDEF;Begin
 UnsupportedRecord('LCOMDEF');
End;

Procedure LIBHDR;Begin
 UnsupportedRecord('LIBHDR');
End;

Procedure LIBEND;Begin
 UnsupportedRecord('LIBEND');
End;


{ ============================================================
  COFF i386 (objet de ML /c)
  ============================================================ }

Var
 CoffRelPtr,CoffNRel:LongInt;

Function CoffRelType(T:LongInt):String;Begin
 Case T Of
  0:CoffRelType:='ABSOLUTE';
  1:CoffRelType:='DIR16';
  2:CoffRelType:='REL16';
  6:CoffRelType:='DIR32';
  7:CoffRelType:='DIR32NB';
  9:CoffRelType:='SEG12';
  10:CoffRelType:='SECTION';
  11:CoffRelType:='SECREL';
  20:CoffRelType:='REL32';
  Else CoffRelType:='type '+HexWord2Str(T);
 End;
End;

Function CoffRelocNote(A,L:LongInt):String;
Var
 I,P,V:LongInt;
 S:String;
Begin
 S:='';
 For I:=0 To CoffNRel-1 Do Begin
  P:=CoffRelPtr+I*10;
  V:=U32(P);
  If (V>=A) And (V<A+L) Then Begin
   If S<>'' Then S:=S+', ';
   S:=S+CoffRelType(U16(P+8))+' '+CoffSymName(U32(P+4));
  End;
 End;
 CoffRelocNote:=S;
End;

Function CoffSecName(K:Integer):String;
Var
 P:LongInt;
 S:String;
 V,E:Integer;
 J:Integer;
Begin
 P:=20+U16(16)+LongInt(K-1)*40;
 S:='';
 For J:=0 To 7 Do If (Length(S)=J) And (U8(P+J)<>0) Then S:=S+Chr(U8(P+J));
 If (Length(S)>1) And (S[1]='/') Then Begin
  Val(Copy(S,2,7),V,E);
  If E=0 Then S:=CStrAt(CoffStrPtr+V,79);
 End;
 CoffSecName:=S;
End;

Function CoffClass(C:Byte):String;Begin
 Case C Of
  2:CoffClass:='EXTERNE';
  3:CoffClass:='STATIQUE';
  6:CoffClass:='ETIQUETTE';
  103:CoffClass:='FICHIER';
  105:CoffClass:='FAIBLE';
  Else CoffClass:='classe '+ByteHex2Str(C);
 End;
End;

Procedure DumpCoffData(P,Len:LongInt);
Var
 I,J:LongInt;
 St:String;
 B:Byte;
Begin
 I:=0;
 While I<Len Do Begin
  Write(FileOutput,'  ',LongHex2Str(I),': ');
  St:='';
  For J:=0 To 15 Do If I+J<Len Then Begin
   B:=U8(P+I+J);
   Write(FileOutput,ByteHex2Str(B),' ');
   If J=7 Then Write(FileOutput,'- ');
   B:=B And $7F;
   If B<32 Then St:=St+'.' Else St:=St+Chr(B);
  End
   Else
  Begin
   Write(FileOutput,'   ');
   If J=7 Then Write(FileOutput,'  ');
  End;
  WriteLn(FileOutput,' ',St);
  Inc(I,16);
 End;
End;

Procedure ProcessCoff;
Var
 Machine:LongInt;
 K:Integer;
 P,I,V,Sec,Ch,RawSize,RawPtr:LongInt;
 S:String;
Begin
 Machine:=U16(0);
 CoffNSec:=U16(2);
 CoffSymPtr:=U32(8);
 CoffNSym:=U32(12);
 CoffStrPtr:=CoffSymPtr+CoffNSym*18;
 If (CoffSymPtr<0) Or (CoffStrPtr>ObjSize) Then Begin
  CoffNSym:=0; CoffStrPtr:=ObjSize;
 End;
 WriteLn(FileOutput,'Fichier objet COFF : ',FileNameOBJ);
 Write(FileOutput,'Machine : ',HexWord2Str(Machine));
 Case Machine Of
  $14C:Write(FileOutput,' (Intel 80386)');
  $8664:Write(FileOutput,' (x64)');
  $1C0,$1C4:Write(FileOutput,' (ARM)');
  $AA64:Write(FileOutput,' (ARM64)');
 End;
 WriteLn(FileOutput);
 WriteLn(FileOutput,'Sections : ',CoffNSec,'   Symboles : ',CoffNSym,
         '   Date : ',LongHex2Str(U32(4)),'   Indicateurs : ',HexWord2Str(U16(18)));
 WriteLn(FileOutput);
 { Table des sections }
 For K:=1 To CoffNSec Do Begin
  P:=20+U16(16)+LongInt(K-1)*40;
  Ch:=U32(P+36);
  Write(FileOutput,'Section ',K,' : ',CoffSecName(K),'  taille ',LongHex2Str(U32(P+16)),
        '  donn'#130'es '#133' ',LongHex2Str(U32(P+20)),
        '  relogements ',U16(P+32),'  attributs ',LongHex2Str(Ch));
  If (Ch And $20)<>0 Then Write(FileOutput,' code');
  If (Ch And $40)<>0 Then Write(FileOutput,' donn'#130'es');
  If (Ch And $80)<>0 Then Write(FileOutput,' non-initialis'#130'es');
  If (Ch And $20000000)<>0 Then Write(FileOutput,' ex'#130'cution');
  If (Ch And $40000000)<>0 Then Write(FileOutput,' lecture');
  If (Ch And LongInt($80000000))<>0 Then Write(FileOutput,' '#130'criture');
  WriteLn(FileOutput);
 End;
 { Table des symboles }
 WriteLn(FileOutput);
 WriteLn(FileOutput,'Symboles :');
 I:=0;
 While I<CoffNSym Do Begin
  P:=CoffSymPtr+I*18;
  Sec:=U16(P+12);
  If Sec>32767 Then Sec:=Sec-65536;
  Write(FileOutput,I:5,'  ',LongHex2Str(U32(P+8)),'  ');
  Case Sec Of
   0:Write(FileOutput,'UNDEF   ');
   -1:Write(FileOutput,'ABS     ');
   -2:Write(FileOutput,'DEBUG   ');
   Else Begin
    S:=CoffSecName(Sec);
    While Length(S)<8 Do S:=S+' ';
    Write(FileOutput,S);
   End;
  End;
  S:=CoffClass(U8(P+16));
  While Length(S)<11 Do S:=S+' ';
  Write(FileOutput,' ',S);
  If U8(P+16)=103 Then WriteLn(FileOutput,' ',CStrAt(P+18,18*U8(P+17)))
                  Else WriteLn(FileOutput,' ',CoffSymName(I));
  I:=I+1+U8(P+17);
 End;
 { Contenu de chaque section }
 For K:=1 To CoffNSec Do Begin
  P:=20+U16(16)+LongInt(K-1)*40;
  RawSize:=U32(P+16);
  RawPtr:=U32(P+20);
  Ch:=U32(P+36);
  CoffRelPtr:=U32(P+24);
  CoffNRel:=U16(P+32);
  WriteLn(FileOutput);
  WriteLn(FileOutput,'Section ',CoffSecName(K),' (',RawSize,' octets)');
  If CoffNRel>0 Then Begin
   WriteLn(FileOutput,'  Relogements :');
   For I:=0 To CoffNRel-1 Do Begin
    V:=CoffRelPtr+I*10;
    WriteLn(FileOutput,'    ',LongHex2Str(U32(V)),'  ',CoffRelType(U16(V+8)),'  ',CoffSymName(U32(V+4)));
   End;
  End;
  If (RawSize<=0) Or (RawPtr<=0) Or (RawPtr+RawSize>ObjSize) Then Continue;
  If ((Ch And $20)<>0) And (Machine=$14C) Then Begin
   CodeFromObj:=True;
   CodeFile:=RawPtr;
   CodeBase:=0;
   CodeLen:=RawSize;
   CodeSym:=K;
   DisasmCode(True);
  End
   Else
  DumpCoffData(RawPtr,RawSize);
 End;
End;

{ ============================================================
  OMF : lecture d'un enregistrement
  ============================================================ }

Function GetRecordToBuffer:Boolean;
Var
 i,Len:LongInt;
Begin
 GetRecordToBuffer:=False;
 bufp:=1; chk:=0;
 If ObjPos+3>ObjSize Then Begin
  WriteLn(FileOutput,'Erreur : fin du fichier au milieu d''un en-t'#136'te d''enregistrement');
  Inc(ErrCount);
  ObjPos:=ObjSize;
  Exit;
 End;
 Len:=LongInt(Obj^[ObjPos+1])+256*LongInt(Obj^[ObjPos+2])+3;
 If ObjPos+Len>ObjSize Then Begin
  WriteLn(FileOutput,'Erreur : fin du fichier -- enregistrement ',
          ByteHex2Str(Obj^[ObjPos]),' incomplet');
  Inc(ErrCount);
  ObjPos:=ObjSize;
  Exit;
 End;
 If Len>RecBufSize Then Begin
  WriteLn(FileOutput,'Erreur : enregistrement ',ByteHex2Str(Obj^[ObjPos]),
          ' trop long (',Len,' octets), saut'#130);
  Inc(ErrCount);
  ObjPos:=ObjPos+Len;
  Exit;
 End;
 For i:=1 To Len Do RecBuf[i]:=Obj^[ObjPos+i-1];
 RecSize:=Len;
 ObjPos:=ObjPos+Len;
 GetRecordToBuffer:=True;
End;

Procedure ProcessRecord;Begin
 chk:=0;
 Failed:=False;
 If Not GetRecordToBuffer Then Exit;
 Rect:=GetB;
 Rec32:=Odd(Rect);
 If (Rect<>$9C) And (Rect<>$9D) Then FlushCode;
 Case rect of
  $6E:RHEADR;
  $70:REGINT;
  $72:REDATA;
  $74:RIDATA;
  $76:OVLDEF;
  $78:ENDREC;
  $7A:BLKREC;
  $7C:BLKEND;
  $7E:DEBSYM;
  $80:THEADR;
  $82:LHEADR;
  $84:PEDATA;
  $86:PIDATA;
  $88:COMENT;
  $8A,$8B:MODEND;
  $8C:EXTDEF;
  $8E:TYPDEF;
  $90:PUBDEF;
  $91:PUBDEFL;
  $92:LOCSYM;
  $94,$95:LINNUM;
  $96:LNAMES;
  $98:SEGDEF;
  $99:SEGDEFL;
  $9A:GRPDEF;
  $9C,$9D:FIXUPP;
  $A0,$A1:LEDATA;
  $A2:LIDATA;
  $A3:LIDATAL;
  $A4:LIBHED;
  $A6:LIBNAM;
  $A8:LIBLOC;
  $AA:LIBDIC;
  $B0:COMDEF;
  $B4:LEXTDEF;
  $B6:LPUBDEF;
  $B7:LPUBDF2;
  $B8:LCOMDEF;
  $F0:LIBHDR;
  $F1:LIBEND;
  Else Begin
   RLen:=GetI;
   RLeft:=RLen;
   If OutputLanguage<>LangTurboPascal Then WriteLn(FileOutput,rlen:6,' Inconnu:',ByteHex2Str(Rect));
   While rleft>1 do Begin
    D:=GetB;
    If OutputLanguage<>LangTurboPascal Then Write(FileOutput,ByteHex2Str(D):4);
   End;
  End;
 End;
 ChkSum;
 If OutputLanguage<>LangTurboPascal Then WriteLn(FileOutput)
                                  Else If (Rect=$A0) Or (Rect=$A1) Then WriteLn(FileOutput);
 { Apres MODEND : bourrage de zeros jusqu'au module suivant (.LIB) }
 If (Rect=$8A) Or (Rect=$8B) Then
  While (ObjPos<ObjSize) And (Obj^[ObjPos]=0) Do Inc(ObjPos);
End;

{ ============================================================
  PROGRAMME PRINCIPAL
  ============================================================ }

Function NameOnly(Const S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While (I>0) And Not (S[I] In ['\','/',':']) Do Dec(I);
 NameOnly:=Copy(S,I+1,255);
End;

{ Ouvre la sortie : le nom demande, puis le repertoire courant, puis
  D:\ et C:\ ; un nom vide ou CON designe l'ecran (sortie standard) }
Function OpenOutput:Boolean;
Var
 K,Last:Integer;
 Cand:String;
Begin
 If (FileNameOutput='') Or (UpperStr(FileNameOutput)='CON') Then Begin
  FileNameOutput:='';
  Assign(FileOutput,'');
  Rewrite(FileOutput);
  OpenOutput:=True;
  Exit;
 End;
 {$IFDEF UNIX}
 Last:=1;
 {$ELSE}
 Last:=3;
 {$ENDIF}
 For K:=0 To Last Do Begin
  Case K Of
   0:Cand:=FileNameOutput;
   1:Cand:=NameOnly(FileNameOutput);
   2:Cand:='D:\'+NameOnly(FileNameOutput);
   Else Cand:='C:\'+NameOnly(FileNameOutput);
  End;
  Assign(FileOutput,Cand);
  Rewrite(FileOutput);
  If IOResult=0 Then Begin
   FileNameOutput:=Cand;
   OpenOutput:=True;
   Exit;
  End;
 End;
 OpenOutput:=False;
End;

Procedure ShowHelp;Begin
 WriteLn('DISOBJ : Cette commande permet d''analyser et de d'#130'sassembler un fichier .OBJ');
 WriteLn('         (OMF d''Intel/Microsoft, ou COFF i386 de ML /c).');
 WriteLn;
 WriteLn('Syntaxe : DISOBJ [fichier-obj] [sortie] [/LANGUAGE:TEXT|TURBOPASCAL|TP]');
 WriteLn;
 WriteLn('  fichier-obj   Objet '#133' analyser (extension .OBJ par d'#130'faut).');
 WriteLn('  sortie        Fichier texte produit ; sans sortie (ou CON), le r'#130'sultat');
 WriteLn('                s''affiche '#133' l'''#130'cran.');
 WriteLn('  /LANGUAGE:TEXT          Rapport d'#130'taill'#130' des enregistrements, vidage');
 WriteLn('                          hexad'#130'cimal et d'#130'sassemblage du code (d'#130'faut).');
 WriteLn('  /LANGUAGE:TURBOPASCAL   (ou TP) Chaque bloc LEDATA devient une fonction');
 WriteLn('                          Pascal Assembler en DB (sortie en .PAS).');
 WriteLn('  /?            Affiche cette aide.');
 WriteLn;
 WriteLn('Sans argument, DISOBJ demande le nom de l''objet et celui de la sortie.');
 WriteLn('Exemple : DISOBJ D:\HELLO.OBJ D:\HELLO.TXT');
End;

Var
 FI:File;
 NR:LongInt;
 IsCoff:Boolean;

BEGIN
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 Arg:=ParamStr(1);
 If (Arg='/?')Or(Arg='-?')Or(Arg='--help')Or(Arg='-h')Or(UpperStr(Arg)='/H')Then Begin
  ShowHelp;
  Halt(0);
 End;
 FileNameOutput:='';
 FileNameOBJ:='';
 OutputLanguage:=LangText;
 If ParamCount=0 Then Begin
  Write('Entr'#130'e : ');
  ReadLn(FileNameOBJ);
  Write('Sortie (Entr'#130'e = '#130'cran) : ');
  ReadLn(FileNameOutput);
  If FileNameOBJ='' Then Halt(1);
 End
  Else
 Begin
  For i:=1 To ParamCount Do Begin
   Arg:=ParamStr(i);
   If StartsLanguageOption(Arg) Then SetOutputLanguage(Arg) Else
   If FileNameOBJ='' Then FileNameOBJ:=Arg Else
   If FileNameOutput='' Then FileNameOutput:=Arg Else Begin
    WriteLn('Param'#138'tre invalide : ',Arg);
    Halt(1);
   End;
  End;
  If FileNameOBJ='' Then Begin
   WriteLn('Param'#138'tre invalide : aucun fichier .OBJ');
   Halt(1);
  End;
 End;
 If (OutputLanguage=LangTurboPascal)And(FileNameOutput<>'')And
    (Pos('.',NameOnly(FileNameOutput))=0)And(UpperStr(FileNameOutput)<>'CON') Then
  FileNameOutput:=FileNameOutput+'.PAS';
 If Pos('.',NameOnly(FileNameOBJ))=0 Then FileNameOBJ:=FileNameOBJ+'.OBJ';
 { L'objet est lu en entier en memoire }
 FileMode:=0;
 Assign(FI,FileNameOBJ);
 Reset(FI,1);
 If IOResult<>0 Then Begin
  WriteLn('Le fichier .OBJ ',FileNameOBJ,' est introuvable');
  Halt(1);
 End;
 ObjSize:=FileSize(FI);
 If (ObjSize<=0) Or (ObjSize>MaxObj) Then Begin
  WriteLn('Le fichier .OBJ ',FileNameOBJ,' est vide ou trop grand');
  Close(FI);
  Halt(1);
 End;
 GetMem(Obj,ObjSize);
 BlockRead(FI,Obj^,ObjSize,NR);
 Close(FI);
 If NR<>ObjSize Then Begin
  WriteLn('Lecture impossible de ',FileNameOBJ);
  Halt(1);
 End;
 FileMode:=2;
 If Not OpenOutput Then Begin
  WriteLn('Impossible de cr'#130'er ',FileNameOutput);
  Halt(1);
 End;
 si:=0;gi:=0;ei:=0;pi:=0;ni:=0;
 SName[0]:='????';
 GName[0]:='';
 EName[0]:='????';
 LName[0]:='';
 For i:=0 To MaxNames Do Begin
  suse32[i]:=False;
  sclass[i]:='';
 End;
 ErrCount:=0;
 Masm10:=False;
 Masm10Fix:=True;
 LastDataLen:=0;
 CodeFromObj:=False;
 CodeSym:=0;
 LocN:=0;
 CoffNRel:=0;
 CoffNSym:=0;
 { COFF : machine connue au debut (un objet OMF commence par THEADR 80h
   ou LHEADR 82h) }
 IsCoff:=(ObjSize>=20) And ((U16(0)=$14C) Or (U16(0)=$8664) Or (U16(0)=$1C0) Or
         (U16(0)=$1C4) Or (U16(0)=$AA64));
 If IsCoff Then Begin
  If OutputLanguage=LangTurboPascal Then
   WriteLn('Objet COFF : /LANGUAGE:TURBOPASCAL ne s''applique qu''aux objets OMF.')
  Else
   ProcessCoff;
 End
  Else
 Begin
  ObjPos:=0;
  PendCode:=False;
  FixN:=0;
  While ObjPos<ObjSize Do ProcessRecord;
  FlushCode;
 End;
 Close(FileOutput);
 FreeMem(Obj,ObjSize);
 If FileNameOutput<>'' Then WriteLn('Sortie '#130'crite dans ',FileNameOutput);
 If ErrCount>0 Then Halt(2);
END.

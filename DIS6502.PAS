{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: DIS6502 - desassembleur MOS 6502, porte de DIS6502.PAS du
                depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DIS6502.PAS - Desassembleur MOS Technology 6502
  ================================================================

  Desassembleur pour le microprocesseur 6502 (Apple II, Commodore,
  Atari 8 bits, NES...), venu du depot DEV-COOLS (DIS6502.PAS) et
  porte pour OS2-Zero. C'est une commande en mode texte (fenetre OS/2
  ou CMD.EXE) : elle lit un binaire brut (par exemple le .BIN produit
  par ASM6502) et ecrit sa traduction en assembleur 6502.

  Syntaxe : DIS6502 [options] fichier [options]

    -A=adr     adresse de chargement du premier octet (defaut 0) ;
               adr en decimal, $hex, 0xhex ou hexH
    -D=adr,nb  zone de donnees : nb octets a partir de adr sont
               montres en DB au lieu d'etre desassembles (jusqu'a
               32 zones ; la forme -d adr nb de DEV-COOLS est admise)
    -S         produit un source reassemblable par ASM6502 (ORG,
               etiquettes Lxxxx, DB) au lieu du listing
    -O=nom     ecrit le resultat dans le fichier nom (sinon : ecran)
    /?         aide

  Listing (par defaut) : une ligne par instruction, adresse, octets
  en hexadecimal et instruction :

    0200  A2 00       LDX #$00
    0202  BD 15 02    LDA $0215,X

  Source (-S) : les destinations des branchements, de JMP et JSR et
  les operandes absolus qui tombent dans le binaire recoivent une
  etiquette Lxxxx ; le resultat, reassemble par ASM6502 avec la meme
  origine, redonne le meme binaire, octet pour octet. Pour cela :
    - les codes non documentes du 6502 (SLO, RLA, LAX, NOP #imm...)
      sont ecrits en DB, avec leur nom en commentaire ;
    - une instruction absolue dont l'operande est en page zero
      (ex. AD 10 00 = LDA $0010) est aussi ecrite en DB : ASM6502
      choisirait la forme page zero, plus courte ;
    - une instruction coupee par la fin du fichier ou par une zone
      de donnees est ecrite en DB.
  Les codes non documentes sont montres par leur nom usuel dans le
  listing ; un code inconnu donne DB $xx.

  Code de retour : 0 si tout va bien, 1 si le fichier ne peut pas
  etre lu ou le resultat ecrit, 2 si la ligne de commande est fausse.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 : la sortie est identique octet pour octet
      sous OS2-Zero et sous Linux ;
    - corrige : l'original lisait le fichier par blocs de 1025 octets
      et perdait les octets de la fin de chaque bloc (le bloc suivant
      reprenait apres) ; les binaires de moins de 15 octets etaient
      montres a partir de l'adresse 0 et les destinations des
      branchements etaient calculees a partir de la position dans le
      bloc. Le fichier est maintenant lu en entier (64 Ko au plus) et
      les adresses sont celles de -A ;
    - nouveau : options -A, -D, -S et -O, octets de chaque instruction
      dans le listing, ASL A / ROL A / LSR A / ROR A pour le mode
      accumulateur ;
    - le fichier est ouvert en lecture seule (CD-ROM) ; un fichier
      absent donne un message et le code de retour 1.
  ================================================================ }

Program DIS6502;

{$R-,S-,I-}

Type
 TParm=(
  p0,
  pImpl, { Pas de parametres }
  pAbso, { word }
  pZPge, { byte }
  pImm,  { #byte }
  pAbsX, { word+x }
  pAbsY, { word+y }
  pIndX, { [byte+x] = array[x]^ }
  pIndY, { [byte]+y = array^[y] }
  pZPgX, { byte+x }
  pZPgY, { byte+y }
  pRela, { shortint(byte) }
  pInd   { [word] }
 );

 TOpCode=Record
  Name:String[3];
  Parm:TParm;
 end;

Const
 MaxZones=32;

 { Les 56 mnemoniques documentes du 6502 (ceux d'ASM6502) }
 Official='ADC AND ASL BCC BCS BEQ BIT BMI BNE BPL BRK BVC BVS CLC CLD CLI '+
          'CLV CMP CPX CPY DEC DEX DEY EOR INC INX INY JMP JSR LDA LDX LDY '+
          'LSR NOP ORA PHA PHP PLA PLP ROL ROR RTI RTS SBC SEC SED SEI STA '+
          'STX STY TAX TAY TSX TXA TXS TYA ';

 OpCode:Array[0..255] of TOpCode=(
 {00-0F}
  (Name:'BRK'; Parm:pImpl),  (Name:'ORA'; Parm:pIndX),
  (Name:'JAM'; Parm:pImpl),  (Name:'SLO'; Parm:pIndX),
  (Name:'NOP'; Parm:pZpge),  (Name:'ORA'; Parm:pZPge),
  (Name:'ASL'; Parm:pZPge),  (Name:'SLO'; Parm:pZPge),
  (Name:'PHP'; Parm:pImpl),  (Name:'ORA'; Parm:pImm),
  (Name:'ASL'; Parm:pImpl),  (Name:'ANC'; Parm:pImm),
  (Name:'NOP'; Parm:pAbso),  (Name:'ORA'; Parm:pAbso),
  (Name:'ASL'; Parm:pAbso),  (Name:'';    Parm:p0   ),
 {10-1F}
  (Name:'BPL'; Parm:pRela),  (Name:'ORA'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'SLO'; Parm:pIndY),
  (Name:'NOP'; Parm:pZPgX),  (Name:'ORA'; Parm:pZPgX),
  (Name:'ASL'; Parm:pZPgX),  (Name:'';    Parm:p0   ),
  (Name:'CLC'; Parm:pImpl),  (Name:'ORA'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'';    Parm:p0   ),
  (Name:'';    Parm:p0   ),  (Name:'ORA'; Parm:pAbsX),
  (Name:'ASL'; Parm:pAbsX),  (Name:'';    Parm:p0   ),
 {20-2F}
  (Name:'JSR'; Parm:pAbso),  (Name:'AND'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'RLA'; Parm:pIndX),
  (Name:'BIT'; Parm:pZPge),  (Name:'AND'; Parm:pZPge),
  (Name:'ROL'; Parm:pZPge),  (Name:'RLA'; Parm:pZPge),
  (Name:'PLP'; Parm:pImpl),  (Name:'AND'; Parm:pImm),
  (Name:'ROL'; Parm:pImpl),  (Name:'';    Parm:p0   ),
  (Name:'BIT'; Parm:pAbso),  (Name:'AND'; Parm:pAbso),
  (Name:'ROL'; Parm:pAbso),  (Name:'RLA'; Parm:pAbso),
 {30-3F}
  (Name:'BMI'; Parm:pRela),  (Name:'AND'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'RLA'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'AND'; Parm:pZPgX),
  (Name:'ROL'; Parm:pZPgX),  (Name:'RLA'; Parm:pZPgX),
  (Name:'SEC'; Parm:pImpl),  (Name:'AND'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'RLA'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'AND'; Parm:pAbsX),
  (Name:'ROL'; Parm:pAbsX),  (Name:'RLA'; Parm:pAbsX),
 {40-4F}
  (Name:'RTI'; Parm:pImpl),  (Name:'EOR'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'SRE'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'EOR'; Parm:pZPge),
  (Name:'LSR'; Parm:pZPge),  (Name:'';    Parm:p0   ),
  (Name:'PHA'; Parm:pImpl),  (Name:'EOR'; Parm:pImm ),
  (Name:'LSR'; Parm:pImpl),  (Name:'ASR'; Parm:pImm ),
  (Name:'JMP'; Parm:pAbso),  (Name:'EOR'; Parm:pAbso),
  (Name:'LSR'; Parm:pAbso),  (Name:'SRE'; Parm:pAbso),
 {50-5F}
  (Name:'BVC'; Parm:pRela),  (Name:'EOR'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'SRE'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'EOR'; Parm:pZPgX),
  (Name:'LSR'; Parm:pZPgX),  (Name:'SRE'; Parm:pZPgX),
  (Name:'CLI'; Parm:pImpl),  (Name:'EOR'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'SRE'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'EOR'; Parm:pAbsX),
  (Name:'LSR'; Parm:pAbsX),  (Name:'SRE'; Parm:pAbsX),
 {60-6F}
  (Name:'RTS'; Parm:pImpl),  (Name:'ADC'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'RRA'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'ADC'; Parm:pZPge),
  (Name:'ROR'; Parm:pZPge),  (Name:'RRA'; Parm:pZPge),
  (Name:'PLA'; Parm:pImpl),  (Name:'ADC'; Parm:pImm),
  (Name:'ROR'; Parm:pImpl),  (Name:'';    Parm:p0   ),
  (Name:'JMP'; Parm:pInd ),  (Name:'ADC'; Parm:pAbso),
  (Name:'ROR'; Parm:pAbso),  (Name:'RRA'; Parm:pAbso),
 {70-7F}
  (Name:'BVS'; Parm:pRela),  (Name:'ADC'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'RRA'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'ADC'; Parm:pZPgX),
  (Name:'ROR'; Parm:pZPgX),  (Name:'RRA'; Parm:pZPgX),
  (Name:'SEI'; Parm:pImpl),  (Name:'ADC'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'RRA'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'ADC'; Parm:pAbsX),
  (Name:'ROR'; Parm:pAbsX),  (Name:'RRA'; Parm:pAbsX),
 {80-8F}
  (Name:'NOP'; Parm:pImm ),  (Name:'STA'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'SAX'; Parm:pIndX),
  (Name:'STY'; Parm:pZPge),  (Name:'STA'; Parm:pZPge),
  (Name:'STX'; Parm:pZPge),  (Name:'SAX'; Parm:pZPge),
  (Name:'DEY'; Parm:pImpl),  (Name:'';    Parm:p0   ),
  (Name:'TXA'; Parm:pImpl),  (Name:'ANE'; Parm:pImm ),
  (Name:'STY'; Parm:pAbso),  (Name:'STA'; Parm:pAbso),
  (Name:'STX'; Parm:pAbso),  (Name:'SAX'; Parm:pAbso),
 {90-9F}
  (Name:'BCC'; Parm:pRela),  (Name:'STA'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'SHA'; Parm:pIndY),
  (Name:'STY'; Parm:pZPgX),  (Name:'STA'; Parm:pZPgX),
  (Name:'STX'; Parm:pZPgY),  (Name:'SAX'; Parm:pZpgY),
  (Name:'TYA'; Parm:pImpl),  (Name:'STA'; Parm:pAbsY),
  (Name:'TXS'; Parm:pImpl),  (Name:'SHS'; Parm:pAbsY),
  (Name:'SHY'; Parm:pAbsX),  (Name:'STA'; Parm:pAbsX),
  (Name:'SHX'; Parm:pAbsY),  (Name:'SHA'; Parm:pAbsY),
 {A0-AF}
  (Name:'LDY'; Parm:pImm),   (Name:'LDA'; Parm:pIndX),
  (Name:'LDX'; Parm:pImm),   (Name:'LAX'; Parm:pIndX),
  (Name:'LDY'; Parm:pZPge),  (Name:'LDA'; Parm:pZPge),
  (Name:'LDX'; Parm:pZPge),  (Name:'LAX'; Parm:pZPge),
  (Name:'TAY'; Parm:pImpl),  (Name:'LDA'; Parm:pImm),
  (Name:'TAX'; Parm:pImpl),  (Name:'LXA'; Parm:pImm ),
  (Name:'LDY'; Parm:pAbso),  (Name:'LDA'; Parm:pAbso),
  (Name:'LDX'; Parm:pAbso),  (Name:'LAX'; Parm:pAbso),
 {B0-BF}
  (Name:'BCS'; Parm:pRela),  (Name:'LDA'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'LAX'; Parm:pIndY),
  (Name:'LDY'; Parm:pZPgX),  (Name:'LDA'; Parm:pZpgX),
  (Name:'LDX'; Parm:pZPgY),  (Name:'LAX'; Parm:pZpgY),
  (Name:'CLV'; Parm:pImpl),  (Name:'LDA'; Parm:pAbsY),
  (Name:'TSX'; Parm:pImpl),  (Name:'LAS'; Parm:pAbsY),
  (Name:'LDY'; Parm:pAbsX),  (Name:'LDA'; Parm:pAbsX),
  (Name:'LDX'; Parm:pAbsY),  (Name:'LAX'; Parm:pAbsY),
 {C0-CF}
  (Name:'CPY'; Parm:pImm ),  (Name:'CMP'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'DCP'; Parm:pIndX),
  (Name:'CPY'; Parm:pZPge),  (Name:'CMP'; Parm:pZPge),
  (Name:'DEC'; Parm:pZPge),  (Name:'DCP'; Parm:pZPge),
  (Name:'INY'; Parm:pImpl),  (Name:'CMP'; Parm:pImm),
  (Name:'DEX'; Parm:pImpl),  (Name:'SBX'; Parm:pImm ),
  (Name:'CPY'; Parm:pAbso),  (Name:'CMP'; Parm:pAbso),
  (Name:'DEC'; Parm:pAbso),  (Name:'DCP'; Parm:pAbso),
 {D0-DF}
  (Name:'BNE'; Parm:pRela),  (Name:'CMP'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'DCP'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'CMP'; Parm:pZPgX),
  (Name:'DEC'; Parm:pZPgX),  (Name:'DCP'; Parm:pZPgX),
  (Name:'CLD'; Parm:pImpl),  (Name:'CMP'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'DCP'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'CMP'; Parm:pAbsX),
  (Name:'DEC'; Parm:pAbsX),  (Name:'DCP'; Parm:pAbsX),
 {E0-EF}
  (Name:'CPX'; Parm:pImm ),  (Name:'SBC'; Parm:pIndX),
  (Name:'';    Parm:p0   ),  (Name:'ISB'; Parm:pIndX),
  (Name:'CPX'; Parm:pZPge),  (Name:'SBC'; Parm:pZPge),
  (Name:'INC'; Parm:pZPge),  (Name:'ISB'; Parm:pZPge),
  (Name:'INX'; Parm:pImpl),  (Name:'SBC'; Parm:pImm),
  (Name:'NOP'; Parm:pImpl),  (Name:'';    Parm:p0   ),
  (Name:'CPX'; Parm:pAbso),  (Name:'SBC'; Parm:pAbso),
  (Name:'INC'; Parm:pAbso),  (Name:'ISB'; Parm:pAbso),
 {F0-FF}
  (Name:'BEQ'; Parm:pRela),  (Name:'SBC'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'ISB'; Parm:pIndY),
  (Name:'';    Parm:p0   ),  (Name:'SBC'; Parm:pZPgX),
  (Name:'INC'; Parm:pZPgX),  (Name:'ISB'; Parm:pZPgX),
  (Name:'SED'; Parm:pImpl),  (Name:'SBC'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'ISB'; Parm:pAbsY),
  (Name:'';    Parm:p0   ),  (Name:'SBC'; Parm:pAbsX),
  (Name:'INC'; Parm:pAbsX),  (Name:'ISB'; Parm:pAbsX)
  );

 { Drapeaux de chaque adresse }
 fStart = 1;  { debut d'une instruction ou d'une ligne de donnees }
 fRef   = 2;  { destination d'une reference : etiquette voulue }
 fData  = 4;  { octet d'une zone de donnees (-D) }

Var
 Mem:Array[0..65537]of Byte;
 Flg:Array[0..65537]of Byte;
 ZoneAdr,ZoneLen:Array[1..MaxZones]of LongInt;
 ZoneCount:Integer;
 InName,OutName:String;
 Origin,FSize,EndAdr:LongInt;
 SrcMode,ToFile:Boolean;
 OutF:Text;
 { Resultat de Decode }
 dLen:Integer;          { longueur de l'instruction en octets }
 dText:String;          { instruction (listing) }
 dTarget:LongInt;       { adresse referencee, -1 sinon }
 dTargetOk:Boolean;     { la reference peut recevoir une etiquette }
 dRaw:Boolean;          { a ecrire en DB dans le source }
 dNote:String;          { commentaire du DB }

Function ByteHex2Str(value:Byte):String;
Const
 matrix:Array[0..15]of Char = ('0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F');
Begin
 ByteHex2Str:=matrix[(value shr 4) and $0F]+matrix[value and $F];
End;

Function HexWord2Str(value:Word):String;Begin
 HexWord2Str:=ByteHex2Str(Hi(value))+ByteHex2Str(Lo(value));
End;

Function PadRight(S:String;Space:Byte):String;
Var
 I:Byte;
Begin
 If Length(S)<Space Then For I:=Length(S)+1 to Space do S:=S+' ';
 PadRight:=S;
End;

Function StrUpper(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do S[I]:=UpCase(S[I]);
 StrUpper:=S;
End;

Function IntStr(L:LongInt):String;
Var
 S:String;
Begin
 Str(L,S);
 IntStr:=S;
End;

{ Nombre : decimal, $hex, 0xhex ou hexH }
Function ParseNum(S:String;Var V:LongInt):Boolean;
Var
 I,D,Base:Integer;
 C:Char;
Begin
 ParseNum:=False;
 V:=0;
 If S=''Then Exit;
 Base:=10;
 If S[1]='$'Then Begin
  Base:=16;
  Delete(S,1,1);
 End
  Else
 If(Length(S)>2)and(S[1]='0')and(UpCase(S[2])='X')Then Begin
  Base:=16;
  Delete(S,1,2);
 End
  Else
 If UpCase(S[Length(S)])='H'Then Begin
  Base:=16;
  Delete(S,Length(S),1);
 End;
 If S=''Then Exit;
 For I:=1 to Length(S)do Begin
  C:=UpCase(S[I]);
  If(C>='0')and(C<='9')Then D:=Ord(C)-48 Else
  If(C>='A')and(C<='F')Then D:=Ord(C)-55
   Else Exit;
  If D>=Base Then Exit;
  V:=V*Base+D;
  If V>$FFFFFF Then Exit;
 End;
 ParseNum:=True;
End;

Procedure Emit(Const S:String);Begin
 If ToFile Then WriteLn(OutF,S)
           Else WriteLn(S);
End;

Function LabelName(A:LongInt):String;Begin
 LabelName:='L'+HexWord2Str(A);
End;

{ Vrai si l'adresse A peut porter une etiquette dans le source }
Function CanLabel(A:LongInt):Boolean;Begin
 CanLabel:=False;
 If(A<Origin)or(A>=EndAdr)Then Exit;
 CanLabel:=((Flg[A]and fRef)<>0)and((Flg[A]and(fStart or fData))<>0);
End;

{ Operande d'adresse : etiquette en mode source si possible }
Function AdrStr(A:LongInt):String;Begin
 If SrcMode and CanLabel(A)Then AdrStr:=LabelName(A)
                           Else AdrStr:='$'+HexWord2Str(A);
End;

Function IsOfficial(B:Byte):Boolean;Begin
 If OpCode[B].Name=''Then IsOfficial:=False Else
 If OpCode[B].Name='NOP'Then IsOfficial:=(B=$EA)
  Else IsOfficial:=Pos(OpCode[B].Name+' ',Official)>0;
End;

{ Vrai si l'octet A appartient a une zone de donnees ou est hors du binaire }
Function Outside(A:LongInt):Boolean;Begin
 Outside:=(A>=EndAdr)or((Flg[A]and fData)<>0);
End;

{ Decode l'instruction a l'adresse A (resultat dans les variables d*) }
Procedure Decode(A:LongInt);
Var
 B:Byte;
 Pip1:Byte;
 Pip2:Word;
 Instr:String;
 Need:Integer;
 W:LongInt;
Begin
 B:=Mem[A];
 dTarget:=-1;
 dTargetOk:=False;
 dRaw:=False;
 dNote:='';
 Case OpCode[B].Parm of
  pImpl:Need:=1;
  pAbso,pAbsX,pAbsY,pInd:Need:=3;
  pZPge,pImm,pIndX,pIndY,pZPgX,pZPgY,pRela:Need:=2;
  Else Need:=1;
 End;
 { instruction coupee par la fin du binaire ou par des donnees }
 If(Need>1)and(Outside(A+1)or((Need=3)and Outside(A+2)))Then Begin
  dLen:=1;
  dText:='DB $'+ByteHex2Str(B);
  dRaw:=False;
  If OpCode[B].Name<>''Then dNote:=OpCode[B].Name+' incomplet';
  If dNote<>''Then dText:=PadRight(dText,16)+'; '+dNote;
  Exit;
 End;
 Pip1:=Mem[(A+1)and $FFFF];
 Pip2:=Mem[(A+1)and $FFFF]+Mem[(A+2)and $FFFF]*256;
 Instr:=OpCode[B].Name+' ';
 dLen:=Need;
 Case OpCode[B].Parm of
  pImpl:Begin
   If(B=$0A)or(B=$2A)or(B=$4A)or(B=$6A)Then Instr:=Instr+'A';
  End;
  pAbso:Begin
   If(B=$4C)or(B=$20)Then Begin { JMP / JSR : reference de code }
    dTarget:=Pip2;
    dTargetOk:=True;
   End
    Else
   If Pip2>=$100 Then Begin
    dTarget:=Pip2;
    dTargetOk:=True;
   End
    Else
   dRaw:=True; { ASM6502 prendrait la page zero }
   Instr:=Instr+AdrStr(Pip2);
  End;
  pZPge:Instr:=Instr+'$'+ByteHex2Str(Pip1);
  pImm:Instr:=Instr+'#$'+ByteHex2Str(Pip1);
  pAbsX,pAbsY:Begin
   If Pip2>=$100 Then Begin
    dTarget:=Pip2;
    dTargetOk:=True;
   End
    Else
   dRaw:=True;
   If OpCode[B].Parm=pAbsX Then Instr:=Instr+AdrStr(Pip2)+',X'
                           Else Instr:=Instr+AdrStr(Pip2)+',Y';
  End;
  pIndX:Instr:=Instr+'($'+ByteHex2Str(Pip1)+',X)';
  pIndY:Instr:=Instr+'($'+ByteHex2Str(Pip1)+'),Y';
  pZPgX:Instr:=Instr+'$'+ByteHex2Str(Pip1)+',X';
  pZPgY:Instr:=Instr+'$'+ByteHex2Str(Pip1)+',Y';
  pRela:Begin
   If Pip1>=128 Then W:=A+2+Pip1-256
                Else W:=A+2+Pip1;
   W:=W and $FFFF;
   dTarget:=W;
   dTargetOk:=True;
   Instr:=Instr+AdrStr(W);
  End;
  pInd:Instr:=Instr+'($'+HexWord2Str(Pip2)+')';
  Else Begin
   Instr:='DB $'+ByteHex2Str(B);
   dLen:=1;
  End;
 End;
 While(Length(Instr)>0)and(Instr[Length(Instr)]=' ')do Delete(Instr,Length(Instr),1);
 If(OpCode[B].Name<>'')and Not IsOfficial(B)Then dRaw:=True;
 dText:=Instr;
End;

Procedure Help;Begin
 WriteLn('DIS6502 : Cette commande permet de d',#130,'sassembler un code binaire du');
 WriteLn('          microprocesseur 6502 en langage d''assemblage 6502.');
 WriteLn;
 WriteLn('Syntaxe : DIS6502 [options] fichier');
 WriteLn;
 WriteLn(' fichier     Nom du fichier binaire (ex. le .BIN produit par ASM6502)');
 WriteLn(' -A=adr      Adresse de chargement du premier octet (d',#130,'faut 0)');
 WriteLn(' -D=adr,nb   Zone de donn',#130,'es : nb octets ',#133,' partir de adr en DB');
 WriteLn(' -S          Source r',#130,'assemblable par ASM6502 (ORG, ',#130,'tiquettes, DB)');
 WriteLn(' -O=nom      ',#144,'crit le r',#130,'sultat dans le fichier nom');
 WriteLn(' /?          Affiche cette aide');
 WriteLn;
 WriteLn('Nombres : 512, $0200, 0x0200 ou 0200H.');
End;

Function IsOption(Const S:String):Boolean;Begin
 IsOption:=False;
 If S=''Then Exit;
 If S[1]='-'Then IsOption:=True Else
 If(S[1]='/')and(Pos('/',Copy(S,2,255))=0)Then IsOption:=True;
End;

Procedure AddZone(A,N:LongInt);Begin
 If ZoneCount>=MaxZones Then Begin
  WriteLn('Trop de zones de donn',#130,'es (',MaxZones,' au plus)');
  Halt(2);
 End;
 Inc(ZoneCount);
 ZoneAdr[ZoneCount]:=A;
 ZoneLen[ZoneCount]:=N;
End;

Procedure GetOptions;
Var
 I,P:Integer;
 S,U:String;
 V,N:LongInt;
Begin
 InName:='';
 OutName:='';
 Origin:=0;
 SrcMode:=False;
 ZoneCount:=0;
 I:=1;
 While I<=ParamCount do Begin
  S:=ParamStr(I);
  U:=StrUpper(S);
  If IsOption(S)Then Begin
   U[1]:='-';
   If(U='-?')or(U='-H')or(U='--HELP')Then Begin
    Help;
    Halt(0);
   End
    Else
   If U='-S'Then SrcMode:=True Else
   If Copy(U,1,3)='-A='Then Begin
    If Not ParseNum(Copy(S,4,255),V)or(V>$FFFF)Then Begin
     WriteLn('Adresse invalide : ',S);
     Halt(2);
    End;
    Origin:=V;
   End
    Else
   If Copy(U,1,3)='-O='Then OutName:=Copy(S,4,255) Else
   If Copy(U,1,3)='-D='Then Begin
    U:=Copy(S,4,255);
    P:=Pos(',',U);
    If(P=0)or Not ParseNum(Copy(U,1,P-1),V)or Not ParseNum(Copy(U,P+1,255),N)Then Begin
     WriteLn('Zone invalide : ',S,' (attendu : -D=adr,nb)');
     Halt(2);
    End;
    AddZone(V,N);
   End
    Else
   If U='-D'Then Begin { forme de DEV-COOLS : -d ADDR COUNT }
    If(I+2>ParamCount)or Not ParseNum(ParamStr(I+1),V)or Not ParseNum(ParamStr(I+2),N)Then Begin
     WriteLn('-d ADDR COUNT : adresse et quantit',#130,' attendues');
     Halt(2);
    End;
    AddZone(V,N);
    Inc(I,2);
   End
    Else
   Begin
    WriteLn('Option inconnue : ',S);
    Halt(2);
   End;
  End
   Else
  If InName=''Then InName:=S
   Else
  Begin
   WriteLn('Param',#138,'tre en trop : ',S);
   Halt(2);
  End;
  Inc(I);
 End;
 If InName=''Then Begin
  Help;
  Halt(2);
 End;
End;

Procedure LoadFile;
Var
 F:File;
 Max:LongInt;
 Got:Word;
 Chunk:Word;
 P:LongInt;
Begin
 Assign(F,InName);
 FileMode:=0;
 Reset(F,1);
 FileMode:=2;
 If IOResult<>0 Then Begin
  WriteLn('Impossible de lire le fichier ',InName);
  Halt(1);
 End;
 FSize:=FileSize(F);
 Max:=65536-Origin;
 If FSize>Max Then Begin
  WriteLn('Avertissement : seuls les ',Max,' premiers octets sont lus (64 Ko)');
  FSize:=Max;
 End;
 P:=0;
 While P<FSize do Begin
  If FSize-P>16384 Then Chunk:=16384
                   Else Chunk:=FSize-P;
  BlockRead(F,Mem[Origin+P],Chunk,Got);
  If Got=0 Then Begin
   FSize:=P;
   Break;
  End;
  Inc(P,Got);
 End;
 Close(F);
 If IOResult<>0 Then;
 EndAdr:=Origin+FSize;
End;

Procedure MarkZones;
Var
 I:Integer;
 A:LongInt;
Begin
 For I:=1 to ZoneCount do Begin
  A:=ZoneAdr[I];
  While(A<ZoneAdr[I]+ZoneLen[I])and(A<=$FFFF)do Begin
   Flg[A]:=Flg[A]or fData;
   Inc(A);
  End;
  { la suite d'une zone de donnees recoit une etiquette, comme DEV-COOLS }
  If(A<EndAdr)and(A>=Origin)Then Flg[A]:=Flg[A]or fRef;
 End;
End;

{ Premiere passe : debuts d'instructions et references }
Procedure Pass1;
Var
 A:LongInt;
Begin
 A:=Origin;
 While A<EndAdr do Begin
  If(Flg[A]and fData)<>0 Then Inc(A)
   Else
  Begin
   Flg[A]:=Flg[A]or fStart;
   Decode(A);
   If dTargetOk and(dTarget>=Origin)and(dTarget<EndAdr)Then
    Flg[dTarget]:=Flg[dTarget]or fRef;
   Inc(A,dLen);
  End;
 End;
End;

Function Printable(B:Byte):Char;Begin
 If(B>=32)and(B<127)Then Printable:=Chr(B)
                    Else Printable:='.';
End;

Procedure Pass2;
Var
 A,J,N,MaxN:LongInt;
 Hex,Txt,Asc,Lbl:String;
Begin
 If SrcMode Then Begin
  Emit('; DIS6502 - d'+#130+'sassemblage de '+InName+' ('+IntStr(FSize)+' octets)');
  Emit('');
  Emit(PadRight('',8)+'ORG     $'+HexWord2Str(Origin));
  Emit('');
 End;
 A:=Origin;
 While A<EndAdr do Begin
  If SrcMode and CanLabel(A)Then Lbl:=LabelName(A)
                            Else Lbl:='';
  If(Flg[A]and fData)<>0 Then Begin
   { ligne de donnees : jusqu'a la prochaine etiquette ou fin de zone }
   If SrcMode Then MaxN:=8
              Else MaxN:=4;
   N:=1;
   While(N<MaxN)and(A+N<EndAdr)and((Flg[A+N]and fData)<>0)and
        Not(SrcMode and CanLabel(A+N))do Inc(N);
   Hex:='';
   Txt:='DB      ';
   Asc:='';
   For J:=0 to N-1 do Begin
    Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
    If J>0 Then Txt:=Txt+',';
    Txt:=Txt+'$'+ByteHex2Str(Mem[A+J]);
    Asc:=Asc+Printable(Mem[A+J]);
   End;
   Txt:=PadRight(Txt,40)+'; '''+Asc+'''';
   If SrcMode Then Emit(PadRight(Lbl,8)+Txt)
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,12)+Txt);
   Inc(A,N);
  End
   Else
  Begin
   Decode(A);
   Hex:='';
   For J:=0 to dLen-1 do Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
   If SrcMode Then Begin
    If dRaw Then Begin
     Txt:='DB      ';
     For J:=0 to dLen-1 do Begin
      If J>0 Then Txt:=Txt+',';
      Txt:=Txt+'$'+ByteHex2Str(Mem[A+J]);
     End;
     Txt:=PadRight(Txt,24)+'; '+dText;
    End
     Else
    Begin
     Txt:=dText;
     If Copy(Txt,1,3)<>'DB 'Then Begin
      J:=Pos(' ',Txt);
      If J>0 Then Txt:=PadRight(Copy(Txt,1,J-1),8)+Copy(Txt,J+1,255);
     End
      Else
     Txt:=PadRight('DB',8)+Copy(Txt,4,255);
    End;
    Emit(PadRight(Lbl,8)+Txt);
   End
    Else
   Emit(HexWord2Str(A)+'  '+PadRight(Hex,12)+dText);
   Inc(A,dLen);
  End;
 End;
 If SrcMode Then Begin
  Emit('');
  Emit(PadRight('',8)+'END');
 End;
End;

BEGIN
 {$IFNDEF OS2PC}{$IFDEF FPC}
 DefaultTextLineBreakStyle:=tlbsCRLF; { fichiers texte en CR LF, comme sous OS/2 }
 {$ENDIF}{$ENDIF}
 If(ParamCount=0)or(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')or
   (ParamStr(1)='/h')or(ParamStr(1)='/H')Then Begin
  Help;
  Halt(0);
 End;
 FillChar(Mem,SizeOf(Mem),0);
 FillChar(Flg,SizeOf(Flg),0);
 GetOptions;
 LoadFile;
 MarkZones;
 Pass1;
 ToFile:=OutName<>'';
 If ToFile Then Begin
  Assign(OutF,OutName);
  Rewrite(OutF);
  If IOResult<>0 Then Begin
   WriteLn('Impossible de cr',#130,'er le fichier ',OutName);
   Halt(1);
  End;
 End;
 Pass2;
 If ToFile Then Begin
  Close(OutF);
  If IOResult<>0 Then Begin
   WriteLn('Erreur d''',#130,'criture dans ',OutName);
   Halt(1);
  End;
 End;
END.

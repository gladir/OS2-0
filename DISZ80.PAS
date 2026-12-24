{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: DISZ80 - desassembleur Zilog Z80, porte de DISZ80.PAS du
                depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DISZ80.PAS - Desassembleur Zilog Z80
  ================================================================

  Desassembleur pour le microprocesseur Zilog Z80 (CP/M, ZX Spectrum,
  MSX, TRS-80...), venu du depot DEV-COOLS (DISZ80.PAS) et porte pour
  OS2-Zero. C'est une commande en mode texte (fenetre OS/2 ou
  CMD.EXE) : elle lit un binaire brut (un .COM de CP/M, le .BIN produit
  par ASMZ80...) et ecrit sa traduction en assembleur Z80, avec les
  mnemoniques de Zilog (LD, JP, DJNZ...).

  Syntaxe : DISZ80 [options] fichier [options]

    -A=adr     adresse de chargement du premier octet (defaut 0, ou
               0100H pour un fichier .COM) ; adr en decimal, $hex,
               0xhex ou hexH
    -D=adr,nb  zone de donnees : nb octets a partir de adr sont
               montres en DB au lieu d'etre desassembles (jusqu'a 32
               zones) ; la forme de DEV-COOLS -d ADDR COUNT est admise
    -S         produit un source reassemblable par ASMZ80 (ORG,
               etiquettes Lxxxx:, DB) au lieu du listing
    -O=nom     ecrit le resultat dans le fichier nom (sinon : ecran)
    /?         aide

  Tout le jeu d'instructions du Z80 est decode : codes sans prefixe,
  prefixes CB (rotations, decalages, BIT, RES, SET), ED (IN r,(C),
  OUT (C),r, ADC/SBC HL, LD (nn),rr, NEG, RETI, RETN, IM, LD I,A, RRD,
  RLD, instructions de bloc LDIR, CPIR, INIR, OTIR...), DD et FD (IX,
  IY, (IX+d), DD CB d op). Les nombres sont ecrits a la facon de
  Zilog (0FFH, 0100H), comme les lit ASMZ80 ; le deplacement de
  (IX+d) est en decimal signe.

  Listing (par defaut) : adresse, octets en hexadecimal, instruction.

    0100  11 1E 01      LD DE,011EH
    0103  0E 09         LD C,09H

  Source (-S) : les operandes de 16 bits et les destinations de JR et
  DJNZ qui tombent dans le binaire, au debut d'une instruction ou
  d'une donnee, recoivent une etiquette Lxxxx: ; reassemble par
  ASMZ80, le source redonne le meme binaire, octet pour octet. Sont
  ecrits en DB, avec l'instruction en commentaire : les instructions
  non documentees (IXH, IXL, SLL, DD CB d op vers un registre, IN F,(C),
  OUT (C),0, doubles de NEG, RETN et IM), les formes qu'ASMZ80 code
  autrement (ED 63H/6BH pour LD (nn),HL), un prefixe DD ou FD qui ne
  s'applique a rien, un saut relatif qui fait le tour des 64 Ko, une
  instruction coupee par la fin du fichier ou une zone de donnees.
  BIT, RES et SET sont aussi ecrits en DB : ASMZ80 refuse BIT n,r
  ("Trop d'operandes", il ne lit pas la virgule apres le numero du
  bit) et n'en produit aucun octet.

  Code de retour : 0 si tout va bien, 1 si le fichier ne peut pas
  etre lu ou le resultat ecrit, 2 si la ligne de commande est fausse.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 : la sortie est identique octet pour octet
      sous OS2-Zero et sous Linux ;
    - corrige : la table de l'original ne couvrait que les 256 codes
      sans prefixe, avec des erreurs (D3H appele HALT, DBH, D9H, CBH,
      DDH, EDH et FDH en DB, RST 0x08, JR et DJNZ suivis d'un octet au
      lieu de la destination, LD (**),a...), et elle n'etait pas
      terminee par TERM (la recherche lisait au-dela du tableau) ; elle
      est remplacee par un decodage par champs (x, y, z, p, q) de tous
      les codes et prefixes ;
    - corrige : la memoire de l'original ne tenait que 682 octets et un
      binaire plus long debordait le tableau ; les etiquettes etaient
      ecrites sans deux-points en hexadecimal nu, les mots sans
      suffixe H, et les adresses commencaient toujours a 0. Le fichier
      est maintenant lu en entier (64 Ko au plus), avec l'origine de
      -A ; plus d'unite Strings ;
    - nouveau : options -A, -S et -O, listing avec les octets (par
      defaut ; l'original n'ecrivait que la forme source), -D=adr,nb ;
    - le fichier est ouvert en lecture seule (CD-ROM) ; un fichier
      absent donne un message et le code de retour 1.
  ================================================================ }

Program DISZ80;

{$R-,S-,I-}

Const
 MaxZones=32;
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
 OriginSet:Boolean;
 SrcMode,ToFile:Boolean;
 OutF:Text;
 { Resultat de Decode }
 dLen:Integer;          { longueur de l'instruction en octets }
 dName:String;          { mnemonique }
 dOper:String;          { operande }
 dTarget:LongInt;       { adresse referencee, -1 sinon }
 dChar:Integer;         { caractere imprimable d'un DB, -1 sinon }
 dRaw:Boolean;          { a ecrire en DB dans le source }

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
{ Nombres a la facon d'Intel : 0FFH, 0100H }
Function IHex(S:String):String;Begin
 If(S[1]>='A')and(S[1]<='F')Then S:='0'+S;
 IHex:=S+'H';
End;

Function IByte(B:Byte):String;Begin
 IByte:=IHex(ByteHex2Str(B));
End;

Function IWord(W:LongInt):String;Begin
 IWord:=IHex(HexWord2Str(W and $FFFF));
End;

Function AdrStr(A:LongInt):String;Begin
 If SrcMode and CanLabel(A)Then AdrStr:=LabelName(A)
                           Else AdrStr:=IWord(A);
End;

{ Vrai si l'octet A appartient a une zone de donnees ou est hors du binaire }
Function Outside(A:LongInt):Boolean;Begin
 Outside:=(A>=EndAdr)or((Flg[A]and fData)<>0);
End;

{ Decode l'instruction a l'adresse A (resultat dans les variables d*) }
{ Noms des registres et des operations du Z80 (decodage par champs
  x = bits 7-6, y = bits 5-3, z = bits 2-0, p = y div 2, q = y mod 2) }
Const
 RegTab:Array[0..7]of String[4]=('B','C','D','E','H','L','(HL)','A');
 RpTab:Array[0..3]of String[2]=('BC','DE','HL','SP');
 Rp2Tab:Array[0..3]of String[2]=('BC','DE','HL','AF');
 CcTab:Array[0..7]of String[2]=('NZ','Z','NC','C','PO','PE','P','M');
 AluTab:Array[0..7]of String[6]=('ADD A,','ADC A,','SUB ','SBC A,','AND ','XOR ','OR ','CP ');
 RotTab:Array[0..7]of String[3]=('RLC','RRC','RL','RR','SLA','SRA','SLL','SRL');
 Misc7:Array[0..7]of String[4]=('RLCA','RRCA','RLA','RRA','DAA','CPL','SCF','CCF');
 BliTab:Array[0..15]of String[4]=('LDI','CPI','INI','OUTI','LDD','CPD','IND','OUTD',
                                  'LDIR','CPIR','INIR','OTIR','LDDR','CPDR','INDR','OTDR');

Var
 { etat du decodage d'une instruction }
 zP:LongInt;            { position de lecture }
 zBad:Boolean;          { lecture hors du binaire ou dans des donnees }
 zIdx:Integer;          { 0 = HL, 1 = IX (DD), 2 = IY (FD) }
 zUsed:Boolean;         { le prefixe DD/FD a servi }
 zMem:Boolean;          { l'instruction a une operande (HL) / (IX+d) }
 zDisp:String;          { (IX+d) deja lu }

Function ZGet:Byte;Begin
 If Outside(zP)Then Begin
  zBad:=True;
  ZGet:=0;
 End
  Else
 ZGet:=Mem[zP];
 Inc(zP);
End;

Function ZWord:LongInt;
Var
 L:Byte;
Begin
 L:=ZGet;
 ZWord:=L+LongInt(ZGet)*256;
End;

Function IdxName:String;Begin
 If zIdx=1 Then IdxName:='IX'
           Else IdxName:='IY';
End;

{ HL, IX ou IY }
Function HLName:String;Begin
 If zIdx=0 Then HLName:='HL'
  Else
 Begin
  zUsed:=True;
  HLName:=IdxName;
 End;
End;

{ lit le deplacement de (IX+d) : il suit toujours le code }
Procedure ReadDisp;
Var
 B:Byte;
Begin
 B:=ZGet;
 If B>=128 Then zDisp:='('+IdxName+'-'+IntStr(256-B)+')'
           Else zDisp:='('+IdxName+'+'+IntStr(B)+')';
End;

{ registre 8 bits ; avec DD/FD : (IX+d), ou IXH/IXL (non documentes) }
Function Reg(I:Integer):String;Begin
 If I=6 Then Begin
  If zIdx=0 Then Reg:='(HL)'
   Else
  Begin
   zUsed:=True;
   Reg:=zDisp;
  End;
 End
  Else
 If((I=4)or(I=5))and(zIdx<>0)and Not zMem Then Begin
  zUsed:=True;
  dRaw:=True;
  If I=4 Then Reg:=IdxName+'H'
         Else Reg:=IdxName+'L';
 End
  Else
 Reg:=RegTab[I];
End;

Function Rp(I:Integer):String;Begin
 If I=2 Then Rp:=HLName
        Else Rp:=RpTab[I];
End;

Function Rp2(I:Integer):String;Begin
 If I=2 Then Rp2:=HLName
        Else Rp2:=Rp2Tab[I];
End;

{ adresse de 16 bits lue dans le code (etiquette possible) }
Function NN:String;
Var
 W:LongInt;
Begin
 W:=ZWord;
 dTarget:=W;
 NN:=AdrStr(W);
End;

{ destination d'un saut relatif JR / DJNZ }
Function Rel:String;
Var
 B:Byte;
 W:LongInt;
Begin
 B:=ZGet;
 If B>=128 Then W:=zP+B-256
           Else W:=zP+B;
 If(W<0)or(W>$FFFF)Then dRaw:=True;
 W:=W and $FFFF;
 dTarget:=W;
 Rel:=AdrStr(W);
End;

Procedure SetIns(Const M,O:String);Begin
 dName:=M;
 dOper:=O;
End;

{ codes sans prefixe (et avec DD/FD) }
Procedure DecodeMain(Op:Byte);
Var
 X,Y,Z,P,Q:Integer;
 S:String;
Begin
 X:=Op shr 6;
 Y:=(Op shr 3)and 7;
 Z:=Op and 7;
 P:=Y shr 1;
 Q:=Y and 1;
 { (HL) -> (IX+d) : le deplacement vient tout de suite apres le code }
 zMem:=((X=0)and(Y=6)and(Z>=4)and(Z<=6))or
       ((X=1)and((Y=6)or(Z=6))and Not((Y=6)and(Z=6)))or
       ((X=2)and(Z=6));
 If zMem and(zIdx<>0)Then ReadDisp;
 Case X of
  0:Case Z of
   0:Case Y of
    0:SetIns('NOP','');
    1:SetIns('EX','AF,AF''');
    2:SetIns('DJNZ',Rel);
    3:SetIns('JR',Rel);
    Else SetIns('JR',CcTab[Y-4]+','+Rel);
   End;
   1:If Q=0 Then Begin
      S:=Rp(P);
      SetIns('LD',S+','+NN);
     End
      Else
     Begin
      S:=HLName;
      SetIns('ADD',S+','+Rp(P));
     End;
   2:Case Y of
    0:SetIns('LD','(BC),A');
    1:SetIns('LD','A,(BC)');
    2:SetIns('LD','(DE),A');
    3:SetIns('LD','A,(DE)');
    4:Begin S:=NN; SetIns('LD','('+S+'),'+HLName); End;
    5:Begin S:=HLName; SetIns('LD',S+',('+NN+')'); End;
    6:SetIns('LD','('+NN+'),A');
    7:SetIns('LD','A,('+NN+')');
   End;
   3:If Q=0 Then SetIns('INC',Rp(P))
            Else SetIns('DEC',Rp(P));
   4:SetIns('INC',Reg(Y));
   5:SetIns('DEC',Reg(Y));
   6:Begin S:=Reg(Y); SetIns('LD',S+','+IByte(ZGet)); End;
   7:SetIns(Misc7[Y],'');
  End;
  1:If(Y=6)and(Z=6)Then SetIns('HALT','')
     Else
    Begin
     S:=Reg(Y);
     SetIns('LD',S+','+Reg(Z));
    End;
  2:Begin
   S:=AluTab[Y];
   SetIns(Copy(S,1,Pos(' ',S)-1),Copy(S,Pos(' ',S)+1,255)+Reg(Z));
  End;
  3:Case Z of
   0:SetIns('RET',CcTab[Y]);
   1:If Q=0 Then SetIns('POP',Rp2(P))
      Else
     Case P of
      0:SetIns('RET','');
      1:SetIns('EXX','');
      2:SetIns('JP','('+HLName+')');
      3:Begin S:=HLName; SetIns('LD','SP,'+S); End;
     End;
   2:SetIns('JP',CcTab[Y]+','+NN);
   3:Case Y of
    0:SetIns('JP',NN);
    1:SetIns('?','');            { CB : traite avant }
    2:SetIns('OUT','('+IByte(ZGet)+'),A');
    3:SetIns('IN','A,('+IByte(ZGet)+')');
    4:SetIns('EX','(SP),'+HLName);
    5:SetIns('EX','DE,HL');
    6:SetIns('DI','');
    7:SetIns('EI','');
   End;
   4:SetIns('CALL',CcTab[Y]+','+NN);
   5:If Q=0 Then SetIns('PUSH',Rp2(P))
      Else
     SetIns('CALL',NN);          { P=0 ; DD ED FD : traites avant }
   6:Begin
    S:=AluTab[Y];
    SetIns(Copy(S,1,Pos(' ',S)-1),Copy(S,Pos(' ',S)+1,255)+IByte(ZGet));
   End;
   7:SetIns('RST',IByte(Y*8));
  End;
 End;
End;

{ codes CB (rotations, BIT, RES, SET) ; avec DD/FD : DD CB d op }
Procedure DecodeCB(Op:Byte);
Var
 X,Y,Z:Integer;
 R:String;
Begin
 X:=Op shr 6;
 Y:=(Op shr 3)and 7;
 Z:=Op and 7;
 If zIdx<>0 Then Begin
  zUsed:=True;
  R:=zDisp;
  If Z<>6 Then dRaw:=True; { copie dans un registre : non documente }
 End
  Else
 R:=RegTab[Z];
 If Y=6 Then If X=0 Then dRaw:=True; { SLL : non documente }
 { BIT, RES et SET : ASMZ80 ne lit pas la virgule apres le numero du bit
   ("Trop d'operandes") ; ecrits en DB pour garder le binaire }
 If X<>0 Then dRaw:=True;
 Case X of
  0:SetIns(RotTab[Y],R);
  1:SetIns('BIT',IntStr(Y)+','+R);
  2:SetIns('RES',IntStr(Y)+','+R);
  3:SetIns('SET',IntStr(Y)+','+R);
 End;
End;

{ codes ED }
Procedure DecodeED(Op:Byte);
Var
 X,Y,Z,P,Q:Integer;
 S:String;
Begin
 X:=Op shr 6;
 Y:=(Op shr 3)and 7;
 Z:=Op and 7;
 P:=Y shr 1;
 Q:=Y and 1;
 If X=1 Then Case Z of
  0:If Y=6 Then Begin SetIns('IN','F,(C)'); dRaw:=True; End
            Else SetIns('IN',RegTab[Y]+',(C)');
  1:If Y=6 Then Begin SetIns('OUT','(C),0'); dRaw:=True; End
            Else SetIns('OUT','(C),'+RegTab[Y]);
  2:If Q=0 Then SetIns('SBC','HL,'+RpTab[P])
           Else SetIns('ADC','HL,'+RpTab[P]);
  3:Begin
   If P=2 Then dRaw:=True; { forme longue de LD (nn),HL : l'assembleur prend 22H }
   If Q=0 Then Begin S:=NN; SetIns('LD','('+S+'),'+RpTab[P]); End
          Else SetIns('LD',RpTab[P]+',('+NN+')');
  End;
  4:Begin SetIns('NEG',''); If Y<>0 Then dRaw:=True; End;
  5:If Y=1 Then SetIns('RETI','')
     Else
    Begin
     SetIns('RETN','');
     If Y<>0 Then dRaw:=True;
    End;
  6:Case Y of
    0:SetIns('IM','0');
    2:SetIns('IM','1');
    3:SetIns('IM','2');
    Else Begin
     dRaw:=True;
     If(Y and 3)=2 Then SetIns('IM','1') Else
     If(Y and 3)=3 Then SetIns('IM','2')
                   Else SetIns('IM','0');
    End;
   End;
  7:Case Y of
    0:SetIns('LD','I,A');
    1:SetIns('LD','R,A');
    2:SetIns('LD','A,I');
    3:SetIns('LD','A,R');
    4:SetIns('RRD','');
    5:SetIns('RLD','');
    Else Begin SetIns('NOP',''); dRaw:=True; End;
   End;
 End
  Else
 If(X=2)and(Z<=3)and(Y>=4)Then SetIns(BliTab[(Y-4)*4+Z],'')
  Else
 Begin { code ED inconnu : deux octets sans effet }
  dName:='DB';
  dOper:=IByte($ED)+','+IByte(Op);
  dRaw:=True;
 End;
End;

{ Decode l'instruction a l'adresse A (resultat dans les variables d*) }
Procedure Decode(A:LongInt);
Var
 Op,Op2,D:Byte;
Begin
 zP:=A;
 zBad:=False;
 zIdx:=0;
 zUsed:=False;
 zMem:=False;
 zDisp:='';
 dTarget:=-1;
 dChar:=-1;
 dRaw:=False;
 dName:='';
 dOper:='';
 Op:=ZGet;
 If(Op=$DD)or(Op=$FD)Then Begin
  If Op=$DD Then zIdx:=1
            Else zIdx:=2;
  Op2:=ZGet;
  If zBad or(Op2=$DD)or(Op2=$FD)or(Op2=$ED)Then Begin
   zP:=A+1;
   zBad:=False;
   zUsed:=False;   { prefixe seul : DB }
  End
   Else
  If Op2=$CB Then Begin
   zUsed:=True;
   ReadDisp;
   DecodeCB(ZGet);
  End
   Else
  DecodeMain(Op2);
  If Not zUsed Then Begin
   { le prefixe ne s'applique a rien : un octet de donnees }
   zP:=A+1;
   dName:='DB';
   dOper:=IByte(Op);
   dRaw:=False;
   dTarget:=-1;
  End;
 End
  Else
 If Op=$CB Then DecodeCB(ZGet) Else
 If Op=$ED Then DecodeED(ZGet)
           Else DecodeMain(Op);
 If zBad Then Begin
  { instruction coupee par la fin du binaire ou une zone de donnees }
  zP:=A+1;
  dName:='DB';
  dOper:=IByte(Op);
  dRaw:=False;
  dTarget:=-1;
 End;
 dLen:=zP-A;
 If(dName='DB')and(dLen=1)and(Op>=32)and(Op<127)Then dChar:=Op;
End;

Procedure Help;Begin
 WriteLn('DISZ80 : Cette commande permet de d',#130,'sassembler un code binaire du');
 WriteLn('         microprocesseur Z80 en langage d''assemblage Z80.');
 WriteLn;
 WriteLn('Syntaxe : DISZ80 [options] fichier');
 WriteLn;
 WriteLn(' fichier     Nom du fichier binaire (.COM de CP/M, .BIN produit par ASMZ80...)');
 WriteLn(' -A=adr      Adresse de chargement (d',#130,'faut 0, 0100H pour un .COM)');
 WriteLn(' -D=adr,nb   Zone de donn',#130,'es : nb octets ',#133,' partir de adr en DB');
 WriteLn('             (-d ADDR COUNT est aussi admis)');
 WriteLn(' -S          Source r',#130,'assemblable par ASMZ80 (ORG, ',#130,'tiquettes, DB)');
 WriteLn(' -O=nom      ',#144,'crit le r',#130,'sultat dans le fichier nom');
 WriteLn(' /?          Affiche cette aide');
 WriteLn;
 WriteLn('Nombres : 256, $0100, 0x0100 ou 0100H.');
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
 OriginSet:=False;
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
    OriginSet:=True;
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
 End; { un programme CP/M .COM est charge en 0100H }
 U:=StrUpper(InName);
 If(Not OriginSet)and(Length(U)>4)and(Copy(U,Length(U)-3,4)='.COM')Then Origin:=$100;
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
   If(dTarget>=Origin)and(dTarget<EndAdr)Then
    Flg[dTarget]:=Flg[dTarget]or fRef;
   Inc(A,dLen);
  End;
 End;
End;

Function Printable(B:Byte):Char;Begin
 If(B>=32)and(B<127)Then Printable:=Chr(B)
                    Else Printable:='.';
End;

Function Trimmed(S:String):String;Begin
 While(Length(S)>0)and(S[Length(S)]=' ')do Delete(S,Length(S),1);
 Trimmed:=S;
End;

Procedure Pass2;
Var
 A,J,N,MaxN:LongInt;
 Hex,Txt,Asc,Lbl:String;
Begin
 If SrcMode Then Begin
  Emit('; DISZ80 - d'+#130+'sassemblage de '+InName+' ('+IntStr(FSize)+' octets)');
  Emit('');
  Emit(PadRight('',8)+'ORG     '+IWord(Origin));
  Emit('');
 End;
 A:=Origin;
 While A<EndAdr do Begin
  If SrcMode and CanLabel(A)Then Lbl:=LabelName(A)+':'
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
    Txt:=Txt+IByte(Mem[A+J]);
    Asc:=Asc+Printable(Mem[A+J]);
   End;
   Txt:=PadRight(Txt,44)+'; '''+Asc+'''';
   If SrcMode Then Emit(PadRight(Lbl,8)+Txt)
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,13)+Txt);
   Inc(A,N);
  End
   Else
  Begin
   Decode(A);
   Hex:='';
   For J:=0 to dLen-1 do Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
   If SrcMode and dRaw Then Begin
    Txt:='DB      ';
    For J:=0 to dLen-1 do Begin
     If J>0 Then Txt:=Txt+',';
     Txt:=Txt+IByte(Mem[A+J]);
    End;
    Txt:=PadRight(Txt,32)+'; '+dName+' '+dOper;
   End
    Else
   If SrcMode Then Txt:=PadRight(dName,8)+dOper
              Else Txt:=dName+' '+dOper;
   Txt:=Trimmed(Txt);
   If dChar>=0 Then Txt:=PadRight(Txt,24)+'; '''+Chr(dChar)+'''';
   If SrcMode Then Emit(PadRight(Lbl,8)+Txt)
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,13)+Txt);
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

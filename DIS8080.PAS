{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: DIS8080 - desassembleur Intel 8080 / 8085, porte de
                DIS8080.PAS du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DIS8080.PAS - Desassembleur Intel 8080 / 8085
  ================================================================

  Desassembleur pour le microprocesseur Intel 8080 (et les deux
  instructions RIM et SIM du 8085), venu du depot DEV-COOLS
  (DIS8080.PAS) et porte pour OS2-Zero. C'est une commande en mode
  texte (fenetre OS/2 ou CMD.EXE) : elle lit un binaire brut (un .COM
  de CP/M, le .BIN produit par ASM8080...) et ecrit sa traduction en
  assembleur 8080, avec les mnemoniques d'Intel (MOV, MVI, LXI...).

  Syntaxe : DIS8080 [options] fichier [options]

    -A=adr     adresse de chargement du premier octet (defaut 0, ou
               0100H pour un fichier .COM) ; adr en decimal, $hex,
               0xhex ou hexH
    -D=adr,nb  zone de donnees : nb octets a partir de adr sont
               montres en DB au lieu d'etre desassembles (jusqu'a 32
               zones) ; la forme de DEV-COOLS -d ADDR COUNT (nombres
               decimaux ou hexadecimaux) est admise
    -S         produit un source reassemblable par ASM8080 (ORG,
               etiquettes Lxxxx:, DB) au lieu du listing
    -O=nom     ecrit le resultat dans le fichier nom (sinon : ecran)
    /?         aide

  La table des instructions de l'original est gardee (244 codes du
  8080, plus RIM et SIM du 8085). Les nombres sont ecrits a la facon
  d'Intel (0FFH, 0100H), comme les lit ASM8080.

  Listing (par defaut) : adresse, octets en hexadecimal, instruction.

    0100  11 1B 01    LXI D,011BH
    0103  0E 09       MVI C,09H

  Source (-S) : les operandes de 16 bits (JMP, CALL, LXI, LDA, STA,
  LHLD, SHLD...) qui tombent dans le binaire, au debut d'une
  instruction ou d'une donnee, recoivent une etiquette Lxxxx: (comme
  l'original, qui marquait chaque mot) ; reassemble par ASM8080, le
  source redonne le meme binaire, octet pour octet. Les codes non
  documentes (08H, 10H, CBH, D9H, DDH...) et une instruction coupee
  par la fin du fichier ou par une zone de donnees sont ecrits en DB,
  avec le caractere en commentaire s'il est imprimable. RIM et SIM
  sont aussi ecrits en DB 20H et DB 30H (avec leur nom en commentaire) :
  ASM8080 les code 30H et 38H, ce qui changerait le binaire.

  Code de retour : 0 si tout va bien, 1 si le fichier ne peut pas
  etre lu ou le resultat ecrit, 2 si la ligne de commande est fausse.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 : la sortie est identique octet pour octet
      sous OS2-Zero et sous Linux ;
    - les mnemoniques en PChar (unite Strings) deviennent des chaines
      courtes ; plus d'unite Strings ;
    - corrige : la memoire de l'original ne tenait que 682 octets
      ($8000 div SizeOf(StatePerLocation)) et un binaire plus long
      debordait le tableau ; les etiquettes etaient ecrites sans
      deux-points en hexadecimal nu (0105), les mots sans suffixe H,
      et les adresses commencaient toujours a 0 ; un code non
      documente cassait le DB (le caractere remplacait la ligne).
      Le fichier est maintenant lu en entier (64 Ko au plus), avec
      l'origine de -A ;
    - nouveau : options -A, -S et -O, listing avec les octets (par
      defaut ; l'original n'ecrivait que la forme source), -D=adr,nb ;
    - le fichier est ouvert en lecture seule (CD-ROM) ; un fichier
      absent donne un message et le code de retour 1.
  ================================================================ }

Program DIS8080;

{$R-,S-,I-}

Type
 OperandType=(OPERAND_NONE,OPERAND_BYTE,OPERAND_WORD);
 InstInfoRec=Record
  Opcode:Integer;
  Mnemonic:String[8];
  Size:Integer;
  Operand:OperandType;
 End;

{ Cette table decrit toutes les instructions Intel 8080 (et RIM/SIM du 8085) }
Const InstInfo:Array[0..246]of InstInfoRec=(
  (* Groupe de transfere de donnees *)
  (Opcode:$78;Mnemonic:'MOV A,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$79;Mnemonic:'MOV A,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7A;Mnemonic:'MOV A,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7B;Mnemonic:'MOV A,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7C;Mnemonic:'MOV A,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7D;Mnemonic:'MOV A,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7E;Mnemonic:'MOV A,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$7F;Mnemonic:'MOV A,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$40;Mnemonic:'MOV B,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$41;Mnemonic:'MOV B,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$42;Mnemonic:'MOV B,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$43;Mnemonic:'MOV B,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$44;Mnemonic:'MOV B,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$45;Mnemonic:'MOV B,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$46;Mnemonic:'MOV B,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$47;Mnemonic:'MOV B,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$48;Mnemonic:'MOV C,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$49;Mnemonic:'MOV C,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4A;Mnemonic:'MOV C,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4B;Mnemonic:'MOV C,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4C;Mnemonic:'MOV C,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4D;Mnemonic:'MOV C,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4E;Mnemonic:'MOV C,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$4F;Mnemonic:'MOV C,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$50;Mnemonic:'MOV D,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$51;Mnemonic:'MOV D,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$52;Mnemonic:'MOV D,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$53;Mnemonic:'MOV D,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$54;Mnemonic:'MOV D,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$55;Mnemonic:'MOV D,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$56;Mnemonic:'MOV D,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$57;Mnemonic:'MOV D,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$58;Mnemonic:'MOV E,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$59;Mnemonic:'MOV E,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5A;Mnemonic:'MOV E,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5B;Mnemonic:'MOV E,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5C;Mnemonic:'MOV E,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5D;Mnemonic:'MOV E,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5E;Mnemonic:'MOV E,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$5F;Mnemonic:'MOV E,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$60;Mnemonic:'MOV H,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$61;Mnemonic:'MOV H,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$62;Mnemonic:'MOV H,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$63;Mnemonic:'MOV H,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$64;Mnemonic:'MOV H,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$65;Mnemonic:'MOV H,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$66;Mnemonic:'MOV H,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$67;Mnemonic:'MOV H,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$68;Mnemonic:'MOV L,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$69;Mnemonic:'MOV L,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6A;Mnemonic:'MOV L,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6B;Mnemonic:'MOV L,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6C;Mnemonic:'MOV L,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6D;Mnemonic:'MOV L,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6E;Mnemonic:'MOV L,M';Size:1;Operand:OPERAND_NONE),
  (Opcode:$6F;Mnemonic:'MOV L,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$70;Mnemonic:'MOV M,B';Size:1;Operand:OPERAND_NONE),
  (Opcode:$71;Mnemonic:'MOV M,C';Size:1;Operand:OPERAND_NONE),
  (Opcode:$72;Mnemonic:'MOV M,D';Size:1;Operand:OPERAND_NONE),
  (Opcode:$73;Mnemonic:'MOV M,E';Size:1;Operand:OPERAND_NONE),
  (Opcode:$74;Mnemonic:'MOV M,H';Size:1;Operand:OPERAND_NONE),
  (Opcode:$75;Mnemonic:'MOV M,L';Size:1;Operand:OPERAND_NONE),
  (Opcode:$77;Mnemonic:'MOV M,A';Size:1;Operand:OPERAND_NONE),
  (Opcode:$06;Mnemonic:'MVI B,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$16;Mnemonic:'MVI D,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$26;Mnemonic:'MVI H,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$36;Mnemonic:'MVI M,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$0E;Mnemonic:'MVI C,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$1E;Mnemonic:'MVI E,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$2E;Mnemonic:'MVI L,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$3E;Mnemonic:'MVI A,' ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$3A;Mnemonic:'LDA'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$32;Mnemonic:'STA'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$2A;Mnemonic:'LHLD'   ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$22;Mnemonic:'SHLD'   ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$01;Mnemonic:'LXI B,' ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$11;Mnemonic:'LXI D,' ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$21;Mnemonic:'LXI H,' ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$31;Mnemonic:'LXI SP,';Size:3;Operand:OPERAND_WORD),
  (Opcode:$0A;Mnemonic:'LDAX B' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$1A;Mnemonic:'LDAX D' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$02;Mnemonic:'STAX B' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$12;Mnemonic:'STAX D' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$EB;Mnemonic:'XCHG'   ;Size:1;Operand:OPERAND_NONE),

  { Groupe arithmetique }
  (Opcode:$80;Mnemonic:'ADD B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$81;Mnemonic:'ADD C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$82;Mnemonic:'ADD D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$83;Mnemonic:'ADD E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$84;Mnemonic:'ADD H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$85;Mnemonic:'ADD L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$86;Mnemonic:'ADD M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$87;Mnemonic:'ADD A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$C6;Mnemonic:'ADI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$88;Mnemonic:'ADC B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$89;Mnemonic:'ADC C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8A;Mnemonic:'ADC D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8B;Mnemonic:'ADC E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8C;Mnemonic:'ADC H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8D;Mnemonic:'ADC L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8E;Mnemonic:'ADC M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$8F;Mnemonic:'ADC A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$CE;Mnemonic:'ACI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$90;Mnemonic:'SUB B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$91;Mnemonic:'SUB C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$92;Mnemonic:'SUB D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$93;Mnemonic:'SUB E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$94;Mnemonic:'SUB H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$95;Mnemonic:'SUB L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$96;Mnemonic:'SUB M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$97;Mnemonic:'SUB A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$D6;Mnemonic:'SUI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$98;Mnemonic:'SBB B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$99;Mnemonic:'SBB C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9A;Mnemonic:'SBB D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9B;Mnemonic:'SBB E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9C;Mnemonic:'SBB H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9D;Mnemonic:'SBB L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9E;Mnemonic:'SBB M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$9F;Mnemonic:'SBB A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$DE;Mnemonic:'SBI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$04;Mnemonic:'INR B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$14;Mnemonic:'INR D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$24;Mnemonic:'INR H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$34;Mnemonic:'INR M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$0C;Mnemonic:'INR C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$1C;Mnemonic:'INR E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$2C;Mnemonic:'INR L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$3C;Mnemonic:'INR A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$05;Mnemonic:'DCR B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$15;Mnemonic:'DCR D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$25;Mnemonic:'DCR H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$35;Mnemonic:'DCR M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$0D;Mnemonic:'DCR C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$1D;Mnemonic:'DCR E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$2D;Mnemonic:'DCR L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$3D;Mnemonic:'DCR A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$03;Mnemonic:'INX B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$13;Mnemonic:'INX D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$23;Mnemonic:'INX H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$33;Mnemonic:'INX SP' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$0B;Mnemonic:'DCX B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$1B;Mnemonic:'DCX D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$2B;Mnemonic:'DCX H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$3B;Mnemonic:'DCX SP' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$09;Mnemonic:'DAD B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$19;Mnemonic:'DAD D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$29;Mnemonic:'DAD H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$39;Mnemonic:'DAD SP' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$27;Mnemonic:'DAA'    ;Size:1;Operand:OPERAND_NONE),

  { Groupe logique }
  (Opcode:$A0;Mnemonic:'ANA B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A1;Mnemonic:'ANA C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A2;Mnemonic:'ANA D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A3;Mnemonic:'ANA E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A4;Mnemonic:'ANA H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A5;Mnemonic:'ANA L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A6;Mnemonic:'ANA M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A7;Mnemonic:'ANA A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E6;Mnemonic:'ANI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$B0;Mnemonic:'ORA B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B1;Mnemonic:'ORA C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B2;Mnemonic:'ORA D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B3;Mnemonic:'ORA E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B4;Mnemonic:'ORA H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B5;Mnemonic:'ORA L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B6;Mnemonic:'ORA M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B7;Mnemonic:'ORA A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F6;Mnemonic:'ORI'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$A8;Mnemonic:'XRA B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$A9;Mnemonic:'XRA C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AA;Mnemonic:'XRA D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AB;Mnemonic:'XRA E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AC;Mnemonic:'XRA H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AD;Mnemonic:'XRA L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AE;Mnemonic:'XRA M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$AF;Mnemonic:'XRA A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$EE;Mnemonic:'XRI'    ;Size:2;Operand:OPERAND_BYTE),
  { Instructions de comparaison }
  (Opcode:$B8;Mnemonic:'CMP B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$B9;Mnemonic:'CMP C'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BA;Mnemonic:'CMP D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BB;Mnemonic:'CMP E'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BC;Mnemonic:'CMP H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BD;Mnemonic:'CMP L'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BE;Mnemonic:'CMP M'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$BF;Mnemonic:'CMP A'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$FE;Mnemonic:'CPI'    ;Size:2;Operand:OPERAND_BYTE),
  { Instructions de rotation }
  (Opcode:$07;Mnemonic:'RLC'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$0F;Mnemonic:'RRC'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$17;Mnemonic:'RAL'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$1F;Mnemonic:'RAR'    ;Size:1;Operand:OPERAND_NONE),
  { Instructions de drapeau de complement et de retenue }
  (Opcode:$2F;Mnemonic:'CMA'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$3F;Mnemonic:'CMC'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$37;Mnemonic:'STC'    ;Size:1;Operand:OPERAND_NONE),

  { Groupe de branchement }
  { Instruction de branchement inconditionnel }
  (Opcode:$C3;Mnemonic:'JMP'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$CD;Mnemonic:'CALL'   ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$C9;Mnemonic:'RET'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E9;Mnemonic:'PCHL'   ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$C7;Mnemonic:'RST 0'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$D7;Mnemonic:'RST 2'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E7;Mnemonic:'RST 4'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F7;Mnemonic:'RST 6'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$CF;Mnemonic:'RST 1'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$DF;Mnemonic:'RST 3'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$EF;Mnemonic:'RST 5'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$FF;Mnemonic:'RST 7'  ;Size:1;Operand:OPERAND_NONE),
  { Instructions de branchement conditionnel }
  (Opcode:$DA;Mnemonic:'JC'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$D2;Mnemonic:'JNC'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$CA;Mnemonic:'JZ'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$C2;Mnemonic:'JNZ'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$F2;Mnemonic:'JP'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$FA;Mnemonic:'JM'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$EA;Mnemonic:'JPE'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$E2;Mnemonic:'JPO'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$DC;Mnemonic:'CC'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$D4;Mnemonic:'CNC'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$CC;Mnemonic:'CZ'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$C4;Mnemonic:'CNZ'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$F4;Mnemonic:'CP'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$FC;Mnemonic:'CM'     ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$EC;Mnemonic:'CPE'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$E4;Mnemonic:'CPO'    ;Size:3;Operand:OPERAND_WORD),
  (Opcode:$D8;Mnemonic:'RC'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$D0;Mnemonic:'RNC'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$C8;Mnemonic:'RZ'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$C0;Mnemonic:'RNZ'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F0;Mnemonic:'RP'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F8;Mnemonic:'RM'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E8;Mnemonic:'RPE'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E0;Mnemonic:'RPO'    ;Size:1;Operand:OPERAND_NONE),

  { Pile, entree/sortie, et instructions de contrele machine }
  (Opcode:$C5;Mnemonic:'PUSH B' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$D5;Mnemonic:'PUSH D' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E5;Mnemonic:'PUSH H' ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F5;Mnemonic:'PUSH PSW';Size:1;Operand:OPERAND_NONE),
  (Opcode:$C1;Mnemonic:'POP B'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$D1;Mnemonic:'POP D'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$E1;Mnemonic:'POP H'  ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F1;Mnemonic:'POP PSW';Size:1;Operand:OPERAND_NONE),
  (Opcode:$E3;Mnemonic:'XTHL'   ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F9;Mnemonic:'SPHL'   ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$DB;Mnemonic:'IN'     ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$D3;Mnemonic:'OUT'    ;Size:2;Operand:OPERAND_BYTE),
  (Opcode:$FB;Mnemonic:'EI'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$F3;Mnemonic:'DI'     ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$76;Mnemonic:'HLT'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$00;Mnemonic:'NOP'    ;Size:1;Operand:OPERAND_NONE),

  { Instructions du 8085 (acceptees par ASM8080) }
  (Opcode:$20;Mnemonic:'RIM'    ;Size:1;Operand:OPERAND_NONE),
  (Opcode:$30;Mnemonic:'SIM'    ;Size:1;Operand:OPERAND_NONE),

  (Opcode:$00;Mnemonic:'TERM'   ;Size:0;Operand:OPERAND_NONE)
 );
Const
 MaxZones=32;
 { Drapeaux de chaque adresse }
 fStart = 1;  { debut d'une instruction ou d'une ligne de donnees }
 fRef   = 2;  { destination d'une reference : etiquette voulue }
 fData  = 4;  { octet d'une zone de donnees (-D) }

Var
 Mem:Array[0..65537]of Byte;
 Flg:Array[0..65537]of Byte;
 Idx:Array[0..255]of Integer;   { code -> entree de InstInfo, -1 sinon }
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
Procedure InitIndex;
Var
 I:Integer;
Begin
 For I:=0 to 255 do Idx[I]:=-1;
 I:=0;
 While InstInfo[I].Size<>0 do Begin
  If Idx[InstInfo[I].Opcode]<0 Then Idx[InstInfo[I].Opcode]:=I;
  Inc(I);
 End;
End;

{ Decode l'instruction a l'adresse A (resultat dans les variables d*) }
Procedure Decode(A:LongInt);
Var
 C,K,P:Integer;
 M:String;
 W:LongInt;
Begin
 C:=Mem[A];
 K:=Idx[C];
 dTarget:=-1;
 dChar:=-1;
 If(K>=0)and(InstInfo[K].Size>1)Then Begin
  If Outside(A+1)or((InstInfo[K].Size=3)and Outside(A+2))Then K:=-1;
 End;
 If K<0 Then Begin
  dLen:=1;
  dName:='DB';
  dOper:=IByte(C);
  If(C>=32)and(C<127)Then dChar:=C;
  Exit;
 End;
 M:=InstInfo[K].Mnemonic;
 dLen:=InstInfo[K].Size;
 P:=Pos(' ',M);
 If P>0 Then Begin
  dName:=Copy(M,1,P-1);
  dOper:=Copy(M,P+1,255);
 End
  Else
 Begin
  dName:=M;
  dOper:='';
 End;
 { RIM et SIM du 8085 : ASM8080 les code 30H et 38H (au lieu de 20H et
   30H) ; dans le source, ils sont ecrits en DB pour garder les octets }
 If SrcMode and((C=$20)or(C=$30))Then Begin
  dOper:=IByte(C)+'                ; '+dName;
  dName:='DB';
  Exit;
 End;
 Case InstInfo[K].Operand of
  OPERAND_BYTE:dOper:=dOper+IByte(Mem[A+1]);
  OPERAND_WORD:Begin
   W:=Mem[A+1]+LongInt(Mem[A+2])*256;
   dTarget:=W;
   dOper:=dOper+AdrStr(W);
  End;
 End;
End;

Procedure Help;Begin
 WriteLn('DIS8080 : Cette commande permet de d',#130,'sassembler un code binaire du');
 WriteLn('          microprocesseur 8080 en langage d''assemblage 8080.');
 WriteLn;
 WriteLn('Syntaxe : DIS8080 [options] fichier');
 WriteLn;
 WriteLn(' fichier     Nom du fichier binaire (.COM de CP/M, .BIN produit par ASM8080...)');
 WriteLn(' -A=adr      Adresse de chargement (d',#130,'faut 0, 0100H pour un .COM)');
 WriteLn(' -D=adr,nb   Zone de donn',#130,'es : nb octets ',#133,' partir de adr en DB');
 WriteLn('             (-d ADDR COUNT est aussi admis)');
 WriteLn(' -S          Source r',#130,'assemblable par ASM8080 (ORG, ',#130,'tiquettes, DB)');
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
  Emit('; DIS8080 - d'+#130+'sassemblage de '+InName+' ('+IntStr(FSize)+' octets)');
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
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,12)+Txt);
   Inc(A,N);
  End
   Else
  Begin
   Decode(A);
   Hex:='';
   For J:=0 to dLen-1 do Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
   If SrcMode Then Txt:=PadRight(dName,8)+dOper
              Else Txt:=dName+' '+dOper;
   Txt:=Trimmed(Txt);
   If dChar>=0 Then Txt:=PadRight(Txt,24)+'; '''+Chr(dChar)+'''';
   If SrcMode Then Emit(PadRight(Lbl,8)+Txt)
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,12)+Txt);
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
 InitIndex;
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

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2024
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: DIS6809 - desassembleur Motorola 6809, porte de DIS6809.PAS
                du depot DEV-COOLS pour OS2-Zero.
}

{ ================================================================
  DIS6809.PAS - Desassembleur Motorola 6809
  ================================================================

  Desassembleur pour le microprocesseur Motorola 6809 (Tandy Color
  Computer, Dragon, Vectrex, OS-9...), venu du depot DEV-COOLS
  (DIS6809.PAS) et porte pour OS2-Zero. C'est une commande en mode
  texte (fenetre OS/2 ou CMD.EXE) : elle lit un binaire brut ou un
  module OS-9 (par exemple le .obj produit par OS9ASM) et ecrit sa
  traduction en assembleur 6809.

  Syntaxe : DIS6809 [options] fichier [options]

    -A=adr     adresse de chargement du premier octet (defaut 0) ;
               adr en decimal, $hex, 0xhex ou hexH
    -D=adr,nb  zone de donnees : nb octets a partir de adr sont
               montres en FCB au lieu d'etre desassembles (jusqu'a
               32 zones ; -d adr nb est aussi admis)
    -S         produit un source reassemblable par OS9ASM (OPT M,
               ORG, etiquettes Lxxxx, FCB) au lieu du listing
    -O=nom     ecrit le resultat dans le fichier nom (sinon : ecran)
    /?         aide

  Les quatre tables de l'original sont gardees : codes de la page 1,
  de la page 2 (prefixe $10), de la page 3 (prefixe $11) et post-octets
  du mode indexe (deplacements de 5, 8 et 16 bits, auto-increment et
  auto-decrement, accumulateurs A, B et D, PCR, indirect [ ]).

  Listing (par defaut) : adresse, octets en hexadecimal, instruction.

    0000  30 8C 1E      LEAX $0021,PCR
    0003  10 8E 00 21   LDY #$0021

  Source (-S) : les destinations des branchements, de JMP et JSR, les
  adresses etendues et indirectes et les deplacements PCR qui tombent
  dans le binaire, au debut d'une instruction ou d'une donnee,
  recoivent une etiquette Lxxxx. La taille choisie par le binaire est imposee
  a l'assembleur par les prefixes d'OS9ASM : '<' pour le mode direct
  et les deplacements de 8 bits, '>' pour le mode etendu et les
  deplacements de 16 bits. Le source reassemble par OS9ASM (option O)
  redonne le meme binaire, octet pour octet ; les octets qu'OS9ASM
  coderait autrement (codes illegaux, TFR entre registres de tailles
  differentes, [adr] code $BF/$DF/$FF, LBRA de la page 2, instruction
  coupee par la fin du fichier ou par une zone de donnees...) sont
  ecrits en FCB avec l'instruction en commentaire.

  Module OS-9 : si le fichier commence par $87 $CD et que la parite
  de l'en-tete est juste, l'en-tete
  (9 octets, 13 pour un programme ou un sous-programme), le nom (FCS)
  et le CRC final sont montres en FCB, le point d'entree recoit une
  etiquette et une ligne de commentaire decrit le module (nom, type,
  taille, entree).

  Code de retour : 0 si tout va bien, 1 si le fichier ne peut pas
  etre lu ou le resultat ecrit, 2 si la ligne de commande est fausse.

  Adaptations du portage (OS2-Zero) :
    - OS2PC (-COS2) et Free Pascal (-Mtp, essais sous Linux) : la meme
      source ; sous Free Pascal les fichiers texte sont ecrits avec
      CR LF comme sous OS/2 : la sortie est identique octet pour octet
      sous OS2-Zero et sous Linux ;
    - corrige : l'original lisait le fichier par blocs de 1025 octets
      et perdait les octets de la fin de chaque bloc ; les adresses
      des branchements et des deplacements PCR etaient calculees a
      partir de la position dans le bloc ; les deplacements indexes de
      8 et 16 bits etaient ecrits sans signe ($F0,X pour -16,X) ; le
      post-octet $8F (illegal) etait pris pour une adresse etendue. Le
      fichier est maintenant lu en entier (64 Ko au plus) et les
      adresses sont celles de -A ;
    - nouveau : options -A, -D, -S et -O, octets de chaque instruction
      dans le listing, reconnaissance des modules OS-9 ;
    - le fichier est ouvert en lecture seule (CD-ROM) ; un fichier
      absent donne un message et le code de retour 1.
  ================================================================ }

Program DIS6809;

{$A-,R-,S-,I-}

Const
 maxOpLen=5; { Longueur maximale d'un mnemonique }
 MaxZones=32;

 { Drapeaux de chaque adresse }
 fStart = 1;  { debut d'une instruction ou d'une ligne de donnees }
 fRef   = 2;  { destination d'une reference : etiquette voulue }
 fData  = 4;  { octet d'une zone de donnees (-D) }

Type
 OpcdStr=String[maxOpLen];
 InstType=(iImplied,iDirect,iImmediate,iLImmediate,iRelative,iLRelative,
           iIndexed,iExtended,iTfrExg,iPshPul);
 InstrRec=Record
  AsmName:OpcdStr; {mnemonique }
  c:Boolean;       {Drapeau : fin du flux (saut, retour)}
  r:Boolean;       {Drapeau de reference}
  t:InstType;      {Type}
 End;

Const
 Pow2:Array[0..15] of Word=(1,2,4,8,16,32,64,128,256,512,1024,2048,4096,8192,16384,32768);

 opTable:Array[1..4,0..255] of InstrRec=(
  (
   {00} (AsmName:'NEG'  ; c:False; r:False; t:iDirect ),
   {01} (AsmName:''     ; c:False; r:False; t:iImplied), {NEG}
   {02} (AsmName:''     ; c:False; r:False; t:iImplied), {COM}
   {03} (AsmName:'COM'  ; c:False; r:False; t:iDirect ),
   {04} (AsmName:'LSR'  ; c:False; r:False; t:iDirect ),
   {05} (AsmName:''     ; c:False; r:False; t:iImplied), {LSR}
   {06} (AsmName:'ROR'  ; c:False; r:False; t:iDirect ),
   {07} (AsmName:'ASR'  ; c:False; r:False; t:iDirect ),
   {08} (AsmName:'ASL'  ; c:False; r:False; t:iDirect ),
   {09} (AsmName:'ROL'  ; c:False; r:False; t:iDirect ),
   {0A} (AsmName:'DEC'  ; c:False; r:False; t:iDirect ),
   {0B} (AsmName:''     ; c:False; r:False; t:iImplied), {DEC}
   {0C} (AsmName:'INC'  ; c:False; r:False; t:iDirect ),
   {0D} (AsmName:'TST'  ; c:False; r:False; t:iDirect ),
   {0E} (AsmName:'JMP'  ; c:True;  r:False; t:iDirect ),
   {0F} (AsmName:'CLR'  ; c:False; r:False; t:iDirect ),

   {10} (AsmName:''     ; c:False; r:False; t:iImplied), {PAGE2}
   {11} (AsmName:''     ; c:False; r:False; t:iImplied), {PAGE3}
   {12} (AsmName:'NOP'  ; c:False; r:False; t:iImplied),
   {13} (AsmName:'SYNC' ; c:False; r:False; t:iImplied),
   {14} (AsmName:''     ; c:False; r:False; t:iImplied), {???}
   {15} (AsmName:''     ; c:False; r:False; t:iImplied), {???}
   {16} (AsmName:'LBRA' ; c:True ; r:True ; t:iLRelative),
   {17} (AsmName:'LBSR' ; c:False; r:True ; t:iLRelative),
   {18} (AsmName:''     ; c:False; r:False; t:iImplied), {???}
   {19} (AsmName:'DAA'  ; c:False; r:False; t:iImplied),
   {1A} (AsmName:'ORCC' ; c:False; r:False; t:iImmediate),
   {1B} (AsmName:''     ; c:False; r:False; t:iImplied), {???}
   {1C} (AsmName:'ANDCC'; c:False; r:False; t:iImmediate),
   {1D} (AsmName:'SEX'  ; c:False; r:False; t:iImplied),
   {1E} (AsmName:'EXG'  ; c:False; r:False; t:iTfrExg),
   {1F} (AsmName:'TFR'  ; c:False; r:False; t:iTfrExg),

   {20} (AsmName:'BRA'  ; c:True ; r:True ; t:iRelative),
   {21} (AsmName:'BRN'  ; c:False; r:False; t:iRelative),
   {22} (AsmName:'BHI'  ; c:False; r:True ; t:iRelative),
   {23} (AsmName:'BLS'  ; c:False; r:True ; t:iRelative),
   {24} (AsmName:'BCC'  ; c:False; r:True ; t:iRelative),
   {25} (AsmName:'BCS'  ; c:False; r:True ; t:iRelative),
   {26} (AsmName:'BNE'  ; c:False; r:True ; t:iRelative),
   {27} (AsmName:'BEQ'  ; c:False; r:True ; t:iRelative),
   {28} (AsmName:'BVC'  ; c:False; r:True ; t:iRelative),
   {29} (AsmName:'BVS'  ; c:False; r:True ; t:iRelative),
   {2A} (AsmName:'BPL'  ; c:False; r:True ; t:iRelative),
   {2B} (AsmName:'BMI'  ; c:False; r:True ; t:iRelative),
   {2C} (AsmName:'BGE'  ; c:False; r:True ; t:iRelative),
   {2D} (AsmName:'BLT'  ; c:False; r:True ; t:iRelative),
   {2E} (AsmName:'BGT'  ; c:False; r:True ; t:iRelative),
   {2F} (AsmName:'BLE'  ; c:False; r:True ; t:iRelative),

   {30} (AsmName:'LEAX' ; c:False; r:False; t:iIndexed),
   {31} (AsmName:'LEAY' ; c:False; r:False; t:iIndexed),
   {32} (AsmName:'LEAS' ; c:False; r:False; t:iIndexed),
   {33} (AsmName:'LEAU' ; c:False; r:False; t:iIndexed),
   {34} (AsmName:'PSHS' ; c:False; r:False; t:iPshPul ),
   {35} (AsmName:'PULS' ; c:False; r:False; t:iPshPul ),
   {36} (AsmName:'PSHU' ; c:False; r:False; t:iPshPul ),
   {37} (AsmName:'PULU' ; c:False; r:False; t:iPshPul ),
   {38} (AsmName:''     ; c:False; r:False; t:iImplied), {RTS}
   {39} (AsmName:'RTS'  ; c:True ; r:False; t:iImplied),
   {3A} (AsmName:'ABX'  ; c:False; r:False; t:iImplied),
   {3B} (AsmName:'RTI'  ; c:False; r:False; t:iImplied),
   {3C} (AsmName:'CWAI' ; c:False; r:False; t:iImmediate),
   {3D} (AsmName:'MUL'  ; c:False; r:False; t:iImplied),
   {3E} (AsmName:''     ; c:False; r:False; t:iImplied), {SWR}
   {3F} (AsmName:'SWI'  ; c:False; r:False; t:iImplied),

   {40} (AsmName:'NEGA' ; c:False; r:False; t:iImplied),
   {41} (AsmName:''     ; c:False; r:False; t:iImplied), {NEGA}
   {42} (AsmName:''     ; c:False; r:False; t:iImplied), {COMA}
   {43} (AsmName:'COMA' ; c:False; r:False; t:iImplied),
   {44} (AsmName:'LSRA' ; c:False; r:False; t:iImplied),
   {45} (AsmName:''     ; c:False; r:False; t:iImplied), {LSRA}
   {46} (AsmName:'RORA' ; c:False; r:False; t:iImplied),
   {47} (AsmName:'ASRA' ; c:False; r:False; t:iImplied),
   {48} (AsmName:'ASLA' ; c:False; r:False; t:iImplied),
   {49} (AsmName:'ROLA' ; c:False; r:False; t:iImplied),
   {4A} (AsmName:'DECA' ; c:False; r:False; t:iImplied),
   {4B} (AsmName:''     ; c:False; r:False; t:iImplied), {DECA}
   {4C} (AsmName:'INCA' ; c:False; r:False; t:iImplied),
   {4D} (AsmName:'TSTA' ; c:False; r:False; t:iImplied),
   {4E} (AsmName:''     ; c:False; r:False; t:iImplied), {JMPA}
   {4F} (AsmName:'CLRA' ; c:False; r:False; t:iImplied),

   {50} (AsmName:'NEGB' ; c:False; r:False; t:iImplied),
   {51} (AsmName:''     ; c:False; r:False; t:iImplied), {NEGB}
   {52} (AsmName:''     ; c:False; r:False; t:iImplied), {COMB}
   {53} (AsmName:'COMB' ; c:False; r:False; t:iImplied),
   {54} (AsmName:'LSRB' ; c:False; r:False; t:iImplied),
   {55} (AsmName:''     ; c:False; r:False; t:iImplied), {LSRB}
   {56} (AsmName:'RORB' ; c:False; r:False; t:iImplied),
   {57} (AsmName:'ASRB' ; c:False; r:False; t:iImplied),
   {58} (AsmName:'ASLB' ; c:False; r:False; t:iImplied),
   {59} (AsmName:'ROLB' ; c:False; r:False; t:iImplied),
   {5A} (AsmName:'DECB' ; c:False; r:False; t:iImplied),
   {5B} (AsmName:''     ; c:False; r:False; t:iImplied), {DECB}
   {5C} (AsmName:'INCB' ; c:False; r:False; t:iImplied),
   {5D} (AsmName:'TSTB' ; c:False; r:False; t:iImplied),
   {5E} (AsmName:''     ; c:False; r:False; t:iImplied), {JMPB}
   {5F} (AsmName:'CLRB' ; c:False; r:False; t:iImplied),

   {60} (AsmName:'NEG'  ; c:False; r:False; t:iIndexed),
   {61} (AsmName:''     ; c:False; r:False; t:iImplied), {NEG}
   {62} (AsmName:''     ; c:False; r:False; t:iImplied), {COM}
   {63} (AsmName:'COM'  ; c:False; r:False; t:iIndexed),
   {64} (AsmName:'LSR'  ; c:False; r:False; t:iIndexed),
   {65} (AsmName:''     ; c:False; r:False; t:iImplied), {LSR}
   {66} (AsmName:'ROR'  ; c:False; r:False; t:iIndexed),
   {67} (AsmName:'ASR'  ; c:False; r:False; t:iIndexed),
   {68} (AsmName:'ASL'  ; c:False; r:False; t:iIndexed),
   {69} (AsmName:'ROL'  ; c:False; r:False; t:iIndexed),
   {6A} (AsmName:'DEC'  ; c:False; r:False; t:iIndexed),
   {6B} (AsmName:''     ; c:False; r:False; t:iImplied), {DEC}
   {6C} (AsmName:'INC'  ; c:False; r:False; t:iIndexed),
   {6D} (AsmName:'TST'  ; c:False; r:False; t:iIndexed),
   {6E} (AsmName:'JMP'  ; c:True ; r:False; t:iIndexed),
   {6F} (AsmName:'CLR'  ; c:False; r:False; t:iIndexed),

   {70} (AsmName:'NEG'  ; c:False; r:False; t:iExtended),
   {71} (AsmName:''     ; c:False; r:False; t:iImplied ), {NEG}
   {72} (AsmName:''     ; c:False; r:False; t:iImplied ), {COM}
   {73} (AsmName:'COM'  ; c:False; r:False; t:iExtended),
   {74} (AsmName:'LSR'  ; c:False; r:False; t:iExtended),
   {75} (AsmName:''     ; c:False; r:False; t:iImplied ), {LSR}
   {76} (AsmName:'ROR'  ; c:False; r:False; t:iExtended),
   {77} (AsmName:'ASR'  ; c:False; r:False; t:iExtended),
   {78} (AsmName:'ASL'  ; c:False; r:False; t:iExtended),
   {79} (AsmName:'ROL'  ; c:False; r:False; t:iExtended),
   {7A} (AsmName:'DEC'  ; c:False; r:False; t:iExtended),
   {7B} (AsmName:''     ; c:False; r:False; t:iImplied ), {DEC}
   {7C} (AsmName:'INC'  ; c:False; r:False; t:iExtended),
   {7D} (AsmName:'TST'  ; c:False; r:False; t:iExtended),
   {7E} (AsmName:'JMP'  ; c:True ; r:True ; t:iExtended),
   {7F} (AsmName:'CLR'  ; c:False; r:False; t:iExtended),

   {80} (AsmName:'SUBA' ; c:False; r:False; t:iImmediate),
   {81} (AsmName:'CMPA' ; c:False; r:False; t:iImmediate),
   {82} (AsmName:'SBCA' ; c:False; r:False; t:iImmediate),
   {83} (AsmName:'SUBD' ; c:False; r:False; t:iLImmediate),
   {84} (AsmName:'ANDA' ; c:False; r:False; t:iImmediate),
   {85} (AsmName:'BITA' ; c:False; r:False; t:iImmediate),
   {86} (AsmName:'LDA'  ; c:False; r:False; t:iImmediate),
   {87} (AsmName:''     ; c:False; r:False; t:iImplied  ), {STA}
   {88} (AsmName:'EORA' ; c:False; r:False; t:iImmediate),
   {89} (AsmName:'ADCA' ; c:False; r:False; t:iImmediate),
   {8A} (AsmName:'ORA'  ; c:False; r:False; t:iImmediate),
   {8B} (AsmName:'ADDA' ; c:False; r:False; t:iImmediate),
   {8C} (AsmName:'CMPX' ; c:False; r:False; t:iLImmediate),
   {8D} (AsmName:'BSR'  ; c:False; r:True ; t:iRelative ),
   {8E} (AsmName:'LDX'  ; c:False; r:False; t:iLImmediate),
   {8F} (AsmName:''     ; c:False; r:False; t:iImplied  ), {STX}

   {90} (AsmName:'SUBA' ; c:False; r:False; t:iDirect),
   {91} (AsmName:'CMPA' ; c:False; r:False; t:iDirect),
   {92} (AsmName:'SBCA' ; c:False; r:False; t:iDirect),
   {93} (AsmName:'SUBD' ; c:False; r:False; t:iDirect),
   {94} (AsmName:'ANDA' ; c:False; r:False; t:iDirect),
   {95} (AsmName:'BITA' ; c:False; r:False; t:iDirect),
   {96} (AsmName:'LDA'  ; c:False; r:False; t:iDirect),
   {97} (AsmName:'STA'  ; c:False; r:False; t:iDirect),
   {98} (AsmName:'EORA' ; c:False; r:False; t:iDirect),
   {99} (AsmName:'ADCA' ; c:False; r:False; t:iDirect),
   {9A} (AsmName:'ORA'  ; c:False; r:False; t:iDirect),
   {9B} (AsmName:'ADDA' ; c:False; r:False; t:iDirect),
   {9C} (AsmName:'CMPX' ; c:False; r:False; t:iDirect),
   {9D} (AsmName:'JSR'  ; c:False; r:False; t:iDirect),
   {9E} (AsmName:'LDX'  ; c:False; r:False; t:iDirect),
   {9F} (AsmName:'STX'  ; c:False; r:False; t:iDirect),

   {A0} (AsmName:'SUBA' ; c:False; r:False; t:iIndexed),
   {A1} (AsmName:'CMPA' ; c:False; r:False; t:iIndexed),
   {A2} (AsmName:'SBCA' ; c:False; r:False; t:iIndexed),
   {A3} (AsmName:'SUBD' ; c:False; r:False; t:iIndexed),
   {A4} (AsmName:'ANDA' ; c:False; r:False; t:iIndexed),
   {A5} (AsmName:'BITA' ; c:False; r:False; t:iIndexed),
   {A6} (AsmName:'LDA'  ; c:False; r:False; t:iIndexed),
   {A7} (AsmName:'STA'  ; c:False; r:False; t:iIndexed),
   {A8} (AsmName:'EORA' ; c:False; r:False; t:iIndexed),
   {A9} (AsmName:'ADCA' ; c:False; r:False; t:iIndexed),
   {AA} (AsmName:'ORA'  ; c:False; r:False; t:iIndexed),
   {AB} (AsmName:'ADDA' ; c:False; r:False; t:iIndexed),
   {AC} (AsmName:'CMPX' ; c:False; r:False; t:iIndexed),
   {AD} (AsmName:'JSR'  ; c:False; r:False; t:iIndexed),
   {AE} (AsmName:'LDX'  ; c:False; r:False; t:iIndexed),
   {AF} (AsmName:'STX'  ; c:False; r:False; t:iIndexed),

   {B0} (AsmName:'SUBA' ; c:False; r:False; t:iExtended),
   {B1} (AsmName:'CMPA' ; c:False; r:False; t:iExtended),
   {B2} (AsmName:'SBCA' ; c:False; r:False; t:iExtended),
   {B3} (AsmName:'SUBD' ; c:False; r:False; t:iExtended),
   {B4} (AsmName:'ANDA' ; c:False; r:False; t:iExtended),
   {B5} (AsmName:'BITA' ; c:False; r:False; t:iExtended),
   {B6} (AsmName:'LDA'  ; c:False; r:False; t:iExtended),
   {B7} (AsmName:'STA'  ; c:False; r:False; t:iExtended),
   {B8} (AsmName:'EORA' ; c:False; r:False; t:iExtended),
   {B9} (AsmName:'ADCA' ; c:False; r:False; t:iExtended),
   {BA} (AsmName:'ORA'  ; c:False; r:False; t:iExtended),
   {BB} (AsmName:'ADDA' ; c:False; r:False; t:iExtended),
   {BC} (AsmName:'CMPX' ; c:False; r:False; t:iExtended),
   {BD} (AsmName:'JSR'  ; c:False; r:True ; t:iExtended),
   {BE} (AsmName:'LDX'  ; c:False; r:False; t:iExtended),
   {BF} (AsmName:'STX'  ; c:False; r:False; t:iExtended),

   {C0} (AsmName:'SUBB' ; c:False; r:False; t:iImmediate),
   {C1} (AsmName:'CMPB' ; c:False; r:False; t:iImmediate),
   {C2} (AsmName:'SBCB' ; c:False; r:False; t:iImmediate),
   {C3} (AsmName:'ADDD' ; c:False; r:False; t:iLImmediate),
   {C4} (AsmName:'ANDB' ; c:False; r:False; t:iImmediate),
   {C5} (AsmName:'BITB' ; c:False; r:False; t:iImmediate),
   {C6} (AsmName:'LDB'  ; c:False; r:False; t:iImmediate),
   {C7} (AsmName:''     ; c:False; r:False; t:iImplied  ), {STB}
   {C8} (AsmName:'EORB' ; c:False; r:False; t:iImmediate),
   {C9} (AsmName:'ADCB' ; c:False; r:False; t:iImmediate),
   {CA} (AsmName:'ORB'  ; c:False; r:False; t:iImmediate),
   {CB} (AsmName:'ADDB' ; c:False; r:False; t:iImmediate),
   {CC} (AsmName:'LDD'  ; c:False; r:False; t:iLImmediate),
   {CD} (AsmName:''     ; c:False; r:False; t:iImplied  ), {STD}
   {CE} (AsmName:'LDU'  ; c:False; r:False; t:iLImmediate),
   {CF} (AsmName:''     ; c:False; r:False; t:iImplied  ), {STU}

   {D0} (AsmName:'SUBB' ; c:False; r:False; t:iDirect),
   {D1} (AsmName:'CMPB' ; c:False; r:False; t:iDirect),
   {D2} (AsmName:'SBCB' ; c:False; r:False; t:iDirect),
   {D3} (AsmName:'ADDD' ; c:False; r:False; t:iDirect),
   {D4} (AsmName:'ANDB' ; c:False; r:False; t:iDirect),
   {D5} (AsmName:'BITB' ; c:False; r:False; t:iDirect),
   {D6} (AsmName:'LDB'  ; c:False; r:False; t:iDirect),
   {D7} (AsmName:'STB'  ; c:False; r:False; t:iDirect),
   {D8} (AsmName:'EORB' ; c:False; r:False; t:iDirect),
   {D9} (AsmName:'ADCB' ; c:False; r:False; t:iDirect),
   {DA} (AsmName:'ORB'  ; c:False; r:False; t:iDirect),
   {DB} (AsmName:'ADDB' ; c:False; r:False; t:iDirect),
   {DC} (AsmName:'LDD'  ; c:False; r:False; t:iDirect),
   {DD} (AsmName:'STD'  ; c:False; r:False; t:iDirect),
   {DE} (AsmName:'LDU'  ; c:False; r:False; t:iDirect),
   {DF} (AsmName:'STU'  ; c:False; r:False; t:iDirect),

   {E0} (AsmName:'SUBB' ; c:False; r:False; t:iIndexed),
   {E1} (AsmName:'CMPB' ; c:False; r:False; t:iIndexed),
   {E2} (AsmName:'SBCB' ; c:False; r:False; t:iIndexed),
   {E3} (AsmName:'ADDD' ; c:False; r:False; t:iIndexed),
   {E4} (AsmName:'ANDB' ; c:False; r:False; t:iIndexed),
   {E5} (AsmName:'BITB' ; c:False; r:False; t:iIndexed),
   {E6} (AsmName:'LDB'  ; c:False; r:False; t:iIndexed),
   {E7} (AsmName:'STB'  ; c:False; r:False; t:iIndexed),
   {E8} (AsmName:'EORB' ; c:False; r:False; t:iIndexed),
   {E9} (AsmName:'ADCB' ; c:False; r:False; t:iIndexed),
   {EA} (AsmName:'ORB'  ; c:False; r:False; t:iIndexed),
   {EB} (AsmName:'ADDB' ; c:False; r:False; t:iIndexed),
   {EC} (AsmName:'LDD'  ; c:False; r:False; t:iIndexed),
   {ED} (AsmName:'STD'  ; c:False; r:False; t:iIndexed),
   {EE} (AsmName:'LDU'  ; c:False; r:False; t:iIndexed),
   {EF} (AsmName:'STU'  ; c:False; r:False; t:iIndexed),

   {F0} (AsmName:'SUBB' ; c:False; r:False; t:iExtended),
   {F1} (AsmName:'CMPB' ; c:False; r:False; t:iExtended),
   {F2} (AsmName:'SBCB' ; c:False; r:False; t:iExtended),
   {F3} (AsmName:'ADDD' ; c:False; r:False; t:iExtended),
   {F4} (AsmName:'ANDB' ; c:False; r:False; t:iExtended),
   {F5} (AsmName:'BITB' ; c:False; r:False; t:iExtended),
   {F6} (AsmName:'LDB'  ; c:False; r:False; t:iExtended),
   {F7} (AsmName:'STB'  ; c:False; r:False; t:iExtended),
   {F8} (AsmName:'EORB' ; c:False; r:False; t:iExtended),
   {F9} (AsmName:'ADCB' ; c:False; r:False; t:iExtended),
   {FA} (AsmName:'ORB'  ; c:False; r:False; t:iExtended),
   {FB} (AsmName:'ADDB' ; c:False; r:False; t:iExtended),
   {FC} (AsmName:'LDD'  ; c:False; r:False; t:iExtended),
   {FD} (AsmName:'STD'  ; c:False; r:False; t:iExtended),
   {FE} (AsmName:'LDU'  ; c:False; r:False; t:iExtended),
   {FF} (AsmName:'STU'  ; c:False; r:False; t:iExtended)
  ),
  (
   {1000} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1001} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1002} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1003} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1004} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1005} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1006} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1007} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1008} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1009} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {100F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1010} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1011} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1012} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1013} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1014} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1015} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1016} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1017} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1018} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1019} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {101F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1020} (AsmName:'LBRA' ; c:True ; r:True ; t:iLRelative),
   {1021} (AsmName:'LBRN' ; c:False; r:False; t:iLRelative),
   {1022} (AsmName:'LBHI' ; c:False; r:True ; t:iLRelative),
   {1023} (AsmName:'LBLS' ; c:False; r:True ; t:iLRelative),
   {1024} (AsmName:'LBCC' ; c:False; r:True ; t:iLRelative),
   {1025} (AsmName:'LBCS' ; c:False; r:True ; t:iLRelative),
   {1026} (AsmName:'LBNE' ; c:False; r:True ; t:iLRelative),
   {1027} (AsmName:'LBEQ' ; c:False; r:True ; t:iLRelative),
   {1028} (AsmName:'LBVC' ; c:False; r:True ; t:iLRelative),
   {1029} (AsmName:'LBVS' ; c:False; r:True ; t:iLRelative),
   {102A} (AsmName:'LBPL' ; c:False; r:True ; t:iLRelative),
   {102B} (AsmName:'LBMI' ; c:False; r:True ; t:iLRelative),
   {102C} (AsmName:'LBGE' ; c:False; r:True ; t:iLRelative),
   {102D} (AsmName:'LBLT' ; c:False; r:True ; t:iLRelative),
   {102E} (AsmName:'LBGT' ; c:False; r:True ; t:iLRelative),
   {102F} (AsmName:'LBLE' ; c:False; r:True ; t:iLRelative),

   {1030} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1031} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1032} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1033} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1034} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1035} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1036} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1037} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1038} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1039} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {103F} (AsmName:'SWI2' ; c:False; r:False; t:iImplied),

   {1040} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1041} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1042} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1043} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1044} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1045} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1046} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1047} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1048} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1049} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {104F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1050} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1051} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1052} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1053} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1054} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1055} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1056} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1057} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1058} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1059} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {105F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1060} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1061} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1062} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1063} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1064} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1065} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1066} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1067} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1068} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1069} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {106F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1070} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1071} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1072} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1073} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1074} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1075} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1076} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1077} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1078} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1079} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {107F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1080} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1081} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1082} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1083} (AsmName:'CMPD' ; c:False; r:False; t:iLImmediate),
   {1084} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1085} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1086} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1087} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1088} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1089} (AsmName:''     ; c:False; r:False; t:iImplied),
   {108A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {108B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {108C} (AsmName:'CMPY' ; c:False; r:False; t:iLImmediate),
   {108D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {108E} (AsmName:'LDY'  ; c:False; r:False; t:iLImmediate),
   {108F} (AsmName:''     ; c:False; r:False; t:iImplied), {STY}

   {1090} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1091} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1092} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1093} (AsmName:'CMPD' ; c:False; r:False; t:iDirect ),
   {1094} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1095} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1096} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1097} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1098} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1099} (AsmName:''     ; c:False; r:False; t:iImplied),
   {109A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {109B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {109C} (AsmName:'CMPY' ; c:False; r:False; t:iDirect ),
   {109D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {109E} (AsmName:'LDY'  ; c:False; r:False; t:iDirect ),
   {109F} (AsmName:'STY'  ; c:False; r:False; t:iDirect ),

   {10A0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A3} (AsmName:'CMPD' ; c:False; r:False; t:iIndexed),
   {10A4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10A9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10AA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10AB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10AC} (AsmName:'CMPY' ; c:False; r:False; t:iIndexed),
   {10AD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10AE} (AsmName:'LDY'  ; c:False; r:False; t:iIndexed),
   {10AF} (AsmName:'STY'  ; c:False; r:False; t:iIndexed),

   {10B0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B3} (AsmName:'CMPD' ; c:False; r:False; t:iExtended),
   {10B4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10B9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10BA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10BB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10BC} (AsmName:'CMPY' ; c:False; r:False; t:iExtended),
   {10BD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10BE} (AsmName:'LDY'  ; c:False; r:False; t:iExtended),
   {10BF} (AsmName:'STY'  ; c:False; r:False; t:iExtended),

   {10C0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10C9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10CA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10CB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10CC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10CD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10CE} (AsmName:'LDS'  ; c:False; r:False; t:iLImmediate),
   {10CF} (AsmName:'STS'  ; c:False; r:False; t:iLImmediate),

   {10D0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10D9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10DA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10DB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10DC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10DD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10DE} (AsmName:'LDS'  ; c:False; r:False; t:iDirect ),
   {10DF} (AsmName:'STS'  ; c:False; r:False; t:iDirect ),

   {10E0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10E9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10EA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10EB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10EC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10ED} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10EE} (AsmName:'LDS'  ; c:False; r:False; t:iIndexed),
   {10EF} (AsmName:'STS'  ; c:False; r:False; t:iIndexed),

   {10F0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10F9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10FA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10FB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10FC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10FD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {10FE} (AsmName:'LDS'  ; c:False; r:False; t:iExtended),
   {10FF} (AsmName:'STS'  ; c:False; r:False; t:iExtended)
  ),
  (
   {1100} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1101} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1102} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1103} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1104} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1105} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1106} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1107} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1108} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1109} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {110F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1110} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1111} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1112} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1113} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1114} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1115} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1116} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1117} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1118} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1119} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {111F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1120} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1121} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1122} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1123} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1124} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1125} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1126} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1127} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1128} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1129} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {112F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1130} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1131} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1132} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1133} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1134} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1135} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1136} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1137} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1138} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1139} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {113F} (AsmName:'SWI3' ; c:False; r:False; t:iImplied),

   {1140} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1141} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1142} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1143} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1144} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1145} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1146} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1147} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1148} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1149} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {114F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1150} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1151} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1152} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1153} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1154} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1155} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1156} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1157} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1158} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1159} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {115F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1160} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1161} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1162} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1163} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1164} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1165} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1166} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1167} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1168} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1169} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {116F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1170} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1171} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1172} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1173} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1174} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1175} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1176} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1177} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1178} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1179} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117C} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {117F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1180} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1181} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1182} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1183} (AsmName:'CMPU' ; c:False; r:False; t:iLImmediate),
   {1184} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1185} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1186} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1187} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1188} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1189} (AsmName:''     ; c:False; r:False; t:iImplied),
   {118A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {118B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {118C} (AsmName:'CMPS' ; c:False; r:False; t:iLImmediate),
   {118D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {118E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {118F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {1190} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1191} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1192} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1193} (AsmName:'CMPU' ; c:False; r:False; t:iDirect ),
   {1194} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1195} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1196} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1197} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1198} (AsmName:''     ; c:False; r:False; t:iImplied),
   {1199} (AsmName:''     ; c:False; r:False; t:iImplied),
   {119A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {119B} (AsmName:''     ; c:False; r:False; t:iImplied),
   {119C} (AsmName:'CMPS' ; c:False; r:False; t:iDirect ),
   {119D} (AsmName:''     ; c:False; r:False; t:iImplied),
   {119E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {119F} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11A0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A3} (AsmName:'CMPU' ; c:False; r:False; t:iIndexed),
   {11A4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11A9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11AA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11AB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11AC} (AsmName:'CMPS' ; c:False; r:False; t:iIndexed),
   {11AD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11AE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11AF} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11B0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B3} (AsmName:'CMPU' ; c:False; r:False; t:iExtended),
   {11B4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11B9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11BA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11BB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11BC} (AsmName:'CMPS' ; c:False; r:False; t:iExtended),
   {11BD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11BE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11BF} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11C0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11C9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11CF} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11D0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11D9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11DF} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11E0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11E9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11EA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11EB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11EC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11ED} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11EE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11EF} (AsmName:''     ; c:False; r:False; t:iImplied),

   {11F0} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F1} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F2} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F3} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F4} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F5} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F6} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F8} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11F9} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FB} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FC} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FD} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {11FF} (AsmName:''     ; c:False; r:False; t:iImplied)
  ),
  (
   {ix00} (AsmName:'0,X'  ; c:False; r:False; t:iImplied),
   {ix01} (AsmName:'1,X'  ; c:False; r:False; t:iImplied),
   {ix02} (AsmName:'2,X'  ; c:False; r:False; t:iImplied),
   {ix03} (AsmName:'3,X'  ; c:False; r:False; t:iImplied),
   {ix04} (AsmName:'4,X'  ; c:False; r:False; t:iImplied),
   {ix05} (AsmName:'5,X'  ; c:False; r:False; t:iImplied),
   {ix06} (AsmName:'6,X'  ; c:False; r:False; t:iImplied),
   {ix07} (AsmName:'7,X'  ; c:False; r:False; t:iImplied),
   {ix08} (AsmName:'8,X'  ; c:False; r:False; t:iImplied),
   {ix09} (AsmName:'9,X'  ; c:False; r:False; t:iImplied),
   {ix0A} (AsmName:'10,X' ; c:False; r:False; t:iImplied),
   {ix0B} (AsmName:'11,X' ; c:False; r:False; t:iImplied),
   {ix0C} (AsmName:'12,X' ; c:False; r:False; t:iImplied),
   {ix0D} (AsmName:'13,X' ; c:False; r:False; t:iImplied),
   {ix0E} (AsmName:'14,X' ; c:False; r:False; t:iImplied),
   {ix0F} (AsmName:'15,X' ; c:False; r:False; t:iImplied),

   {ix10} (AsmName:'-16,X'; c:False; r:False; t:iImplied),
   {ix11} (AsmName:'-15,X'; c:False; r:False; t:iImplied),
   {ix12} (AsmName:'-14,X'; c:False; r:False; t:iImplied),
   {ix13} (AsmName:'-13,X'; c:False; r:False; t:iImplied),
   {ix14} (AsmName:'-12,X'; c:False; r:False; t:iImplied),
   {ix15} (AsmName:'-11,X'; c:False; r:False; t:iImplied),
   {ix16} (AsmName:'-10,X'; c:False; r:False; t:iImplied),
   {ix17} (AsmName:'-9,X' ; c:False; r:False; t:iImplied),
   {ix18} (AsmName:'-8,X' ; c:False; r:False; t:iImplied),
   {ix19} (AsmName:'-7,X' ; c:False; r:False; t:iImplied),
   {ix1A} (AsmName:'-6,X' ; c:False; r:False; t:iImplied),
   {ix1B} (AsmName:'-5,X' ; c:False; r:False; t:iImplied),
   {ix1C} (AsmName:'-4,X' ; c:False; r:False; t:iImplied),
   {ix1D} (AsmName:'-3,X' ; c:False; r:False; t:iImplied),
   {ix1E} (AsmName:'-2,X' ; c:False; r:False; t:iImplied),
   {ix1F} (AsmName:'-1,X' ; c:False; r:False; t:iImplied),

   {ix20} (AsmName:'0,Y'  ; c:False; r:False; t:iImplied),
   {ix21} (AsmName:'1,Y'  ; c:False; r:False; t:iImplied),
   {ix22} (AsmName:'2,Y'  ; c:False; r:False; t:iImplied),
   {ix23} (AsmName:'3,Y'  ; c:False; r:False; t:iImplied),
   {ix24} (AsmName:'4,Y'  ; c:False; r:False; t:iImplied),
   {ix25} (AsmName:'5,Y'  ; c:False; r:False; t:iImplied),
   {ix26} (AsmName:'6,Y'  ; c:False; r:False; t:iImplied),
   {ix27} (AsmName:'7,Y'  ; c:False; r:False; t:iImplied),
   {ix28} (AsmName:'8,Y'  ; c:False; r:False; t:iImplied),
   {ix29} (AsmName:'9,Y'  ; c:False; r:False; t:iImplied),
   {ix2A} (AsmName:'10,Y' ; c:False; r:False; t:iImplied),
   {ix2B} (AsmName:'11,Y' ; c:False; r:False; t:iImplied),
   {ix2C} (AsmName:'12,Y' ; c:False; r:False; t:iImplied),
   {ix2D} (AsmName:'13,Y' ; c:False; r:False; t:iImplied),
   {ix2E} (AsmName:'14,Y' ; c:False; r:False; t:iImplied),
   {ix2F} (AsmName:'15,Y' ; c:False; r:False; t:iImplied),

   {ix30} (AsmName:'-16,Y'; c:False; r:False; t:iImplied),
   {ix31} (AsmName:'-15,Y'; c:False; r:False; t:iImplied),
   {ix32} (AsmName:'-14,Y'; c:False; r:False; t:iImplied),
   {ix33} (AsmName:'-13,Y'; c:False; r:False; t:iImplied),
   {ix34} (AsmName:'-12,Y'; c:False; r:False; t:iImplied),
   {ix35} (AsmName:'-11,Y'; c:False; r:False; t:iImplied),
   {ix36} (AsmName:'-10,Y'; c:False; r:False; t:iImplied),
   {ix37} (AsmName:'-9,Y' ; c:False; r:False; t:iImplied),
   {ix38} (AsmName:'-8,Y' ; c:False; r:False; t:iImplied),
   {ix39} (AsmName:'-7,Y' ; c:False; r:False; t:iImplied),
   {ix3A} (AsmName:'-6,Y' ; c:False; r:False; t:iImplied),
   {ix3B} (AsmName:'-5,Y' ; c:False; r:False; t:iImplied),
   {ix3C} (AsmName:'-4,Y' ; c:False; r:False; t:iImplied),
   {ix3D} (AsmName:'-3,Y' ; c:False; r:False; t:iImplied),
   {ix3E} (AsmName:'-2,Y' ; c:False; r:False; t:iImplied),
   {ix3F} (AsmName:'-1,Y' ; c:False; r:False; t:iImplied),

   {ix40} (AsmName:'0,U'  ; c:False; r:False; t:iImplied),
   {ix41} (AsmName:'1,U'  ; c:False; r:False; t:iImplied),
   {ix42} (AsmName:'2,U'  ; c:False; r:False; t:iImplied),
   {ix43} (AsmName:'3,U'  ; c:False; r:False; t:iImplied),
   {ix44} (AsmName:'4,U'  ; c:False; r:False; t:iImplied),
   {ix45} (AsmName:'5,U'  ; c:False; r:False; t:iImplied),
   {ix46} (AsmName:'6,U'  ; c:False; r:False; t:iImplied),
   {ix47} (AsmName:'7,U'  ; c:False; r:False; t:iImplied),
   {ix48} (AsmName:'8,U'  ; c:False; r:False; t:iImplied),
   {ix49} (AsmName:'9,U'  ; c:False; r:False; t:iImplied),
   {ix4A} (AsmName:'10,U' ; c:False; r:False; t:iImplied),
   {ix4B} (AsmName:'11,U' ; c:False; r:False; t:iImplied),
   {ix4C} (AsmName:'12,U' ; c:False; r:False; t:iImplied),
   {ix4D} (AsmName:'13,U' ; c:False; r:False; t:iImplied),
   {ix4E} (AsmName:'14,U' ; c:False; r:False; t:iImplied),
   {ix4F} (AsmName:'15,U' ; c:False; r:False; t:iImplied),

   {ix50} (AsmName:'-16,U'; c:False; r:False; t:iImplied),
   {ix51} (AsmName:'-15,U'; c:False; r:False; t:iImplied),
   {ix52} (AsmName:'-14,U'; c:False; r:False; t:iImplied),
   {ix53} (AsmName:'-13,U'; c:False; r:False; t:iImplied),
   {ix54} (AsmName:'-12,U'; c:False; r:False; t:iImplied),
   {ix55} (AsmName:'-11,U'; c:False; r:False; t:iImplied),
   {ix56} (AsmName:'-10,U'; c:False; r:False; t:iImplied),
   {ix57} (AsmName:'-9,U' ; c:False; r:False; t:iImplied),
   {ix58} (AsmName:'-8,U' ; c:False; r:False; t:iImplied),
   {ix59} (AsmName:'-7,U' ; c:False; r:False; t:iImplied),
   {ix5A} (AsmName:'-6,U' ; c:False; r:False; t:iImplied),
   {ix5B} (AsmName:'-5,U' ; c:False; r:False; t:iImplied),
   {ix5C} (AsmName:'-4,U' ; c:False; r:False; t:iImplied),
   {ix5D} (AsmName:'-3,U' ; c:False; r:False; t:iImplied),
   {ix5E} (AsmName:'-2,U' ; c:False; r:False; t:iImplied),
   {ix5F} (AsmName:'-1,U' ; c:False; r:False; t:iImplied),

   {ix60} (AsmName:'0,S'  ; c:False; r:False; t:iImplied),
   {ix61} (AsmName:'1,S'  ; c:False; r:False; t:iImplied),
   {ix62} (AsmName:'2,S'  ; c:False; r:False; t:iImplied),
   {ix63} (AsmName:'3,S'  ; c:False; r:False; t:iImplied),
   {ix64} (AsmName:'4,S'  ; c:False; r:False; t:iImplied),
   {ix65} (AsmName:'5,S'  ; c:False; r:False; t:iImplied),
   {ix66} (AsmName:'6,S'  ; c:False; r:False; t:iImplied),
   {ix67} (AsmName:'7,S'  ; c:False; r:False; t:iImplied),
   {ix68} (AsmName:'8,S'  ; c:False; r:False; t:iImplied),
   {ix69} (AsmName:'9,S'  ; c:False; r:False; t:iImplied),
   {ix6A} (AsmName:'10,S' ; c:False; r:False; t:iImplied),
   {ix6B} (AsmName:'11,S' ; c:False; r:False; t:iImplied),
   {ix6C} (AsmName:'12,S' ; c:False; r:False; t:iImplied),
   {ix6D} (AsmName:'13,S' ; c:False; r:False; t:iImplied),
   {ix6E} (AsmName:'14,S' ; c:False; r:False; t:iImplied),
   {ix6F} (AsmName:'15,S' ; c:False; r:False; t:iImplied),

   {ix70} (AsmName:'-16,S'; c:False; r:False; t:iImplied),
   {ix71} (AsmName:'-15,S'; c:False; r:False; t:iImplied),
   {ix72} (AsmName:'-14,S'; c:False; r:False; t:iImplied),
   {ix73} (AsmName:'-13,S'; c:False; r:False; t:iImplied),
   {ix74} (AsmName:'-12,S'; c:False; r:False; t:iImplied),
   {ix75} (AsmName:'-11,S'; c:False; r:False; t:iImplied),
   {ix76} (AsmName:'-10,S'; c:False; r:False; t:iImplied),
   {ix77} (AsmName:'-9,S' ; c:False; r:False; t:iImplied),
   {ix78} (AsmName:'-8,S' ; c:False; r:False; t:iImplied),
   {ix79} (AsmName:'-7,S' ; c:False; r:False; t:iImplied),
   {ix7A} (AsmName:'-6,S' ; c:False; r:False; t:iImplied),
   {ix7B} (AsmName:'-5,S' ; c:False; r:False; t:iImplied),
   {ix7C} (AsmName:'-4,S' ; c:False; r:False; t:iImplied),
   {ix7D} (AsmName:'-3,S' ; c:False; r:False; t:iImplied),
   {ix7E} (AsmName:'-2,S' ; c:False; r:False; t:iImplied),
   {ix7F} (AsmName:'-1,S' ; c:False; r:False; t:iImplied),

   {ix80} (AsmName:',X+'  ; c:False; r:False; t:iImplied),
   {ix81} (AsmName:',X++' ; c:False; r:False; t:iImplied),
   {ix82} (AsmName:',-X'  ; c:False; r:False; t:iImplied),
   {ix83} (AsmName:',--X' ; c:False; r:False; t:iImplied),
   {ix84} (AsmName:',X'   ; c:False; r:False; t:iImplied),
   {ix85} (AsmName:'B,X'  ; c:False; r:False; t:iImplied),
   {ix86} (AsmName:'A,X'  ; c:False; r:False; t:iImplied),
   {ix87} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix88} (AsmName:',X'   ; c:False; r:False; t:iImmediate),{ $xx,X}
   {ix89} (AsmName:',X'   ; c:False; r:False; t:iExtended), { $xxxx,X}
   {ix8A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix8B} (AsmName:'D,X'  ; c:False; r:False; t:iImplied),
   {ix8C} (AsmName:',PCR' ; c:False; r:False; t:iRelative), { $xx,PC}
   {ix8D} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{ $xxxx,PC}
   {ix8E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix8F} (AsmName:''     ; c:False; r:False; t:iExtended), { $xxxx}

   {ix90} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,X+]}
   {ix91} (AsmName:',X++' ; c:False; r:False; t:iImplied),
   {ix92} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,-X]}
   {ix93} (AsmName:',--X' ; c:False; r:False; t:iImplied),
   {ix94} (AsmName:',X'   ; c:False; r:False; t:iImplied),
   {ix95} (AsmName:'B,X'  ; c:False; r:False; t:iImplied),
   {ix96} (AsmName:'A,X'  ; c:False; r:False; t:iImplied),
   {ix97} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix98} (AsmName:',X'   ; c:False; r:False; t:iImmediate),{[$xx,X]}
   {ix99} (AsmName:',X'   ; c:False; r:False; t:iExtended), {[$xxxx,X]}
   {ix9A} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix9B} (AsmName:'D,X'  ; c:False; r:False; t:iImplied),
   {ix9C} (AsmName:',PCR' ; c:False; r:False; t:iRelative), {[$xx,PC]}
   {ix9D} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{[$xxxx,PC]}
   {ix9E} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ix9F} (AsmName:''     ; c:False; r:False; t:iExtended), {[$xxxx]}

   {ixA0} (AsmName:',Y+'  ; c:False; r:False; t:iImplied),
   {ixA1} (AsmName:',Y++' ; c:False; r:False; t:iImplied),
   {ixA2} (AsmName:',-Y'  ; c:False; r:False; t:iImplied),
   {ixA3} (AsmName:',--Y' ; c:False; r:False; t:iImplied),
   {ixA4} (AsmName:',Y'   ; c:False; r:False; t:iImplied),
   {ixA5} (AsmName:'B,Y'  ; c:False; r:False; t:iImplied),
   {ixA6} (AsmName:'A,Y'  ; c:False; r:False; t:iImplied),
   {ixA7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixA8} (AsmName:',Y'   ; c:False; r:False; t:iImmediate),{ $xx,Y}
   {ixA9} (AsmName:',Y'   ; c:False; r:False; t:iExtended), { $xxxx,Y}
   {ixAA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixAB} (AsmName:'D,Y'  ; c:False; r:False; t:iImplied),
   {ixAC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), { $xx,PC}
   {ixAD} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{ $xxxx,PC}
   {ixAE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixAF} (AsmName:''     ; c:False; r:False; t:iExtended), { $xxxx}

   {ixB0} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,Y+]}
   {ixB1} (AsmName:',Y++' ; c:False; r:False; t:iImplied),
   {ixB2} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,-Y]}
   {ixB3} (AsmName:',--Y' ; c:False; r:False; t:iImplied),
   {ixB4} (AsmName:',Y'   ; c:False; r:False; t:iImplied),
   {ixB5} (AsmName:'B,Y'  ; c:False; r:False; t:iImplied),
   {ixB6} (AsmName:'A,Y'  ; c:False; r:False; t:iImplied),
   {ixB7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixB8} (AsmName:',Y'   ; c:False; r:False; t:iImmediate),{[$xx,Y]}
   {ixB9} (AsmName:',Y'   ; c:False; r:False; t:iExtended), {[$xxxx,Y]}
   {ixBA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixBB} (AsmName:'D,Y'  ; c:False; r:False; t:iImplied),
   {ixBC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), {[$xx,PC]}
   {ixBD} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{[$xxxx,PC]}
   {ixBE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixBF} (AsmName:''     ; c:False; r:False; t:iExtended), {[$xxxx]}

   {ixC0} (AsmName:',U+'  ; c:False; r:False; t:iImplied),
   {ixC1} (AsmName:',U++' ; c:False; r:False; t:iImplied),
   {ixC2} (AsmName:',-U'  ; c:False; r:False; t:iImplied),
   {ixC3} (AsmName:',--U' ; c:False; r:False; t:iImplied),
   {ixC4} (AsmName:',U'   ; c:False; r:False; t:iImplied),
   {ixC5} (AsmName:'B,U'  ; c:False; r:False; t:iImplied),
   {ixC6} (AsmName:'A,U'  ; c:False; r:False; t:iImplied),
   {ixC7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixC8} (AsmName:',U'   ; c:False; r:False; t:iImmediate),{ $xx,U}
   {ixC9} (AsmName:',U'   ; c:False; r:False; t:iExtended), { $xxxx,U}
   {ixCA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixCB} (AsmName:'D,U'  ; c:False; r:False; t:iImplied),
   {ixCC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), { $xx,PC}
   {ixCD} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{ $xxxx,PC}
   {ixCE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixCF} (AsmName:''     ; c:False; r:False; t:iExtended), { $xxxx}

   {ixD0} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,U+]}
   {ixD1} (AsmName:',U++' ; c:False; r:False; t:iImplied),
   {ixD2} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,-U]}
   {ixD3} (AsmName:',--U' ; c:False; r:False; t:iImplied),
   {ixD4} (AsmName:',U'   ; c:False; r:False; t:iImplied),
   {ixD5} (AsmName:'B,U'  ; c:False; r:False; t:iImplied),
   {ixD6} (AsmName:'A,U'  ; c:False; r:False; t:iImplied),
   {ixD7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixD8} (AsmName:',U'   ; c:False; r:False; t:iImmediate),{[$xx,U]}
   {ixD9} (AsmName:',U'   ; c:False; r:False; t:iExtended), {[$xxxx,U]}
   {ixDA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixDB} (AsmName:'D,U'  ; c:False; r:False; t:iImplied),
   {ixDC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), {[$xx,PC]}
   {ixDD} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{[$xxxx,PC]}
   {ixDE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixDF} (AsmName:''     ; c:False; r:False; t:iExtended), {[$xxxx]}

   {ixE0} (AsmName:',S+'  ; c:False; r:False; t:iImplied),
   {ixE1} (AsmName:',S++' ; c:False; r:False; t:iImplied),
   {ixE2} (AsmName:',-S'  ; c:False; r:False; t:iImplied),
   {ixE3} (AsmName:',--S' ; c:False; r:False; t:iImplied),
   {ixE4} (AsmName:',S'   ; c:False; r:False; t:iImplied),
   {ixE5} (AsmName:'B,S'  ; c:False; r:False; t:iImplied),
   {ixE6} (AsmName:'A,S'  ; c:False; r:False; t:iImplied),
   {ixE7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixE8} (AsmName:',S'   ; c:False; r:False; t:iImmediate),{ $xx,S}
   {ixE9} (AsmName:',S'   ; c:False; r:False; t:iExtended), { $xxxx,S}
   {ixEA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixEB} (AsmName:'D,S'  ; c:False; r:False; t:iImplied),
   {ixEC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), { $xx,PC}
   {ixED} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{ $xxxx,PC}
   {ixEE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixEF} (AsmName:''     ; c:False; r:False; t:iExtended), { $xxxx}

   {ixF0} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,S+]}
   {ixF1} (AsmName:',S++' ; c:False; r:False; t:iImplied),
   {ixF2} (AsmName:''     ; c:False; r:False; t:iImplied),  {[,-S]}
   {ixF3} (AsmName:',--S' ; c:False; r:False; t:iImplied),
   {ixF4} (AsmName:',S'   ; c:False; r:False; t:iImplied),
   {ixF5} (AsmName:'B,S'  ; c:False; r:False; t:iImplied),
   {ixF6} (AsmName:'A,S'  ; c:False; r:False; t:iImplied),
   {ixF7} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixF8} (AsmName:',S'   ; c:False; r:False; t:iImmediate),{[$xx,S]}
   {ixF9} (AsmName:',S'   ; c:False; r:False; t:iExtended), {[$xxxx,S]}
   {ixFA} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixFB} (AsmName:'D,S'  ; c:False; r:False; t:iImplied),
   {ixFC} (AsmName:',PCR' ; c:False; r:False; t:iRelative), {[$xx,PC]}
   {ixFD} (AsmName:',PCR' ; c:False; r:False; t:iLRelative),{[$xxxx,PC]}
   {ixFE} (AsmName:''     ; c:False; r:False; t:iImplied),
   {ixFF} (AsmName:''     ; c:False; r:False; t:iExtended){[$xxxx]}
  )
 );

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
 dName:String;          { mnemonique }
 dOper:String;          { operande }
 dTarget:LongInt;       { adresse referencee, -1 sinon }
 dRaw:Boolean;          { a ecrire en FCB dans le source }
 ModInfo:String;        { description du module OS-9, '' sinon }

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
 A:=A and $FFFF;
 If SrcMode and CanLabel(A)Then AdrStr:=LabelName(A)
                           Else AdrStr:='$'+HexWord2Str(A);
End;

{ Vrai si l'octet A est hors du binaire ou dans une zone de donnees }
Function Outside(A:LongInt):Boolean;Begin
 Outside:=(A>=EndAdr)or((Flg[A]and fData)<>0);
End;

Function SByte(B:Byte):LongInt;Begin
 If B>=128 Then SByte:=LongInt(B)-256
           Else SByte:=B;
End;

Function SWord(W:LongInt):LongInt;Begin
 W:=W and $FFFF;
 If W>=32768 Then SWord:=W-65536
             Else SWord:=W;
End;

{ Decode l'instruction a l'adresse A (resultat dans les variables d*) }
Procedure Decode(A:LongInt);
Var
 P:LongInt;
 Bad:Boolean;
 B,J:Byte;
 W:LongInt;
 Instr,Mode:InstrRec;
 Line:String;
 Page:Integer;
 Op:Byte;

 Function GetByte:Byte;Begin
  If Outside(P)Then Begin
   Bad:=True;
   GetByte:=0;
  End
   Else
  GetByte:=Mem[P];
  Inc(P);
 End;

 Function GetWord:LongInt;
 Var
  H:Byte;
 Begin
  H:=GetByte;
  GetWord:=LongInt(H)*256+GetByte;
 End;

 Function Reg2(N:Integer):String;
 Var
  S:String;
 Begin
  S:=Copy('D X Y U S PC????A B CCDP????????',N*2+1,2);
  If S[2]=' 'Then S:=Copy(S,1,1);
  Reg2:=S;
 End;

Begin
 P:=A;
 Bad:=False;
 dRaw:=False;
 dTarget:=-1;
 dOper:='';
 Page:=1;
 Op:=GetByte;
 Instr:=OpTable[1,Op];
 If(Op=$10)or(Op=$11)Then Begin
  If Op=$10 Then Page:=2
            Else Page:=3;
  If Outside(P)Then Instr.AsmName:=''
   Else
  Begin
   Op:=GetByte;
   Instr:=OpTable[Page,Op];
  End;
 End;
 dName:=Instr.AsmName;
 If dName=''Then Begin
  { code illegal : un octet en FCB }
  dLen:=1;
  dName:='FCB';
  dOper:='$'+ByteHex2Str(Mem[A]);
  Exit;
 End;
 Line:='';
 Case Instr.t of
  iImplied:;
  iDirect:Begin
   B:=GetByte;
   If SrcMode Then Line:='<$'+ByteHex2Str(B)
              Else Line:='$'+ByteHex2Str(B);
  End;
  iImmediate:Begin
   B:=GetByte;
   Line:='#$'+ByteHex2Str(B);
  End;
  iLImmediate:Begin
   W:=GetWord;
   { LDX/LDY/LDU/LDS #adresse : etiquette possible ; pas SUBD, ADDD, LDD, CMPD... }
   Line:='#$'+HexWord2Str(W);
  End;
  iRelative:Begin
   B:=GetByte;
   W:=P+SByte(B);
   If(W<0)or(W>$FFFF)Then dRaw:=True; { bouclage sur 64 Ko : l'assembleur refuserait }
   W:=W and $FFFF;
   dTarget:=W;
   Line:=AdrStr(W);
  End;
  iLRelative:Begin
   W:=GetWord;
   W:=P+SWord(W);
   If(W<0)or(W>$FFFF)Then dRaw:=True; { bouclage sur 64 Ko : l'assembleur refuserait }
   W:=W and $FFFF;
   dTarget:=W;
   Line:=AdrStr(W);
   If(Page=2)and(Op=$20)Then dRaw:=True; { LBRA de la page 2 : OS9ASM produit $16 }
  End;
  iIndexed:Begin
   J:=GetByte;
   Mode:=OpTable[4,J];
   Line:=Mode.AsmName;
   If(Length(Line)=0)and((Mode.t<>iExtended)or((J and $10)=0))Then Begin
    dLen:=1;
    dName:='FCB';
    dOper:='$'+ByteHex2Str(Mem[A]);
    Exit;
   End;
   Case Mode.t of
    iImplied:;
    iImmediate:Begin { deplacement 8 bits signe }
     B:=GetByte;
     Line:=IntStr(SByte(B))+Line;
     If SrcMode Then Line:='<'+Line;
    End;
    iExtended:Begin
     W:=GetWord;
     If Length(Line)=0 Then Begin { [adresse] }
      Line:=AdrStr(W);
      dTarget:=W;
      If J<>$9F Then dRaw:=True;
     End
      Else
     Begin { deplacement 16 bits signe }
      Line:=IntStr(SWord(W))+Line;
      If SrcMode Then Line:='>'+Line;
     End;
    End;
    iRelative:Begin
     B:=GetByte;
     W:=P+SByte(B);
   If(W<0)or(W>$FFFF)Then dRaw:=True; { bouclage sur 64 Ko : l'assembleur refuserait }
   W:=W and $FFFF;
     dTarget:=W;
     Line:=AdrStr(W)+Line;
     If SrcMode Then Line:='<'+Line;
    End;
    iLRelative:Begin
     W:=GetWord;
     W:=P+SWord(W);
   If(W<0)or(W>$FFFF)Then dRaw:=True; { bouclage sur 64 Ko : l'assembleur refuserait }
   W:=W and $FFFF;
     dTarget:=W;
     Line:=AdrStr(W)+Line;
     If SrcMode Then Line:='>'+Line;
    End;
   End;
   { PCR : OS9ASM met toujours 0 dans les bits du registre ($8C/$8D) }
   If((Mode.t=iRelative)or(Mode.t=iLRelative))and((J and $60)<>0)Then dRaw:=True;
   If(J and $90)=$90 Then Line:='['+Line+']';
  End;
  iExtended:Begin
   W:=GetWord;
   dTarget:=W;
   If SrcMode Then Line:='>'+AdrStr(W)
              Else Line:=AdrStr(W);
  End;
  iTfrExg:Begin
   B:=GetByte;
   Line:=Reg2(B shr 4)+','+Reg2(B and 15);
   If Pos('?',Line)<>0 Then Begin
    dLen:=1;
    dName:='FCB';
    dOper:='$'+ByteHex2Str(Mem[A]);
    Exit;
   End;
   { OS9ASM refuse un transfert entre registres de 8 et de 16 bits }
   If((B shr 4)<8)<>((B and 15)<8)Then dRaw:=True;
  End;
  iPshPul:Begin
   B:=GetByte;
   For J:=0 to 7 do If(B and Pow2[J])<>0 Then Begin
    If(Op and $FE)=$34 Then Line:=Line+Copy('CCA B DPX Y U PC',J*2+1,2)
                       Else Line:=Line+Copy('CCA B DPX Y S PC',J*2+1,2);
    If Line[Length(Line)]=' 'Then Delete(Line,Length(Line),1);
    Line:=Line+',';
   End;
   If(Length(Line)>0)and(Line[Length(Line)]=',')Then Delete(Line,Length(Line),1);
   J:=Pos('A,B',Line);
   If J<>0 Then Line:=Copy(Line,1,J-1)+'D'+Copy(Line,J+3,255);
   If Line=''Then dRaw:=True;
  End;
 End;
 If Bad Then Begin
  { instruction coupee par la fin du binaire ou une zone de donnees }
  dLen:=1;
  dName:='FCB';
  dOper:='$'+ByteHex2Str(Mem[A]);
  dTarget:=-1;
  Exit;
 End;
 dOper:=Line;
 dLen:=P-A;
End;

Procedure Help;Begin
 WriteLn('DIS6809 : Cette commande permet de d',#130,'sassembler un code binaire du');
 WriteLn('          microprocesseur 6809 en langage d''assemblage 6809.');
 WriteLn;
 WriteLn('Syntaxe : DIS6809 [options] fichier');
 WriteLn;
 WriteLn(' fichier     Nom du fichier binaire ou du module OS-9 (ex. produit par OS9ASM)');
 WriteLn(' -A=adr      Adresse de chargement du premier octet (d',#130,'faut 0)');
 WriteLn(' -D=adr,nb   Zone de donn',#130,'es : nb octets ',#133,' partir de adr en FCB');
 WriteLn(' -S          Source r',#130,'assemblable par OS9ASM (OPT M, ORG, ',#130,'tiquettes)');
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
   If U='-D'Then Begin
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
  If(A<EndAdr)and(A>=Origin)Then Flg[A]:=Flg[A]or fRef;
 End;
End;

{ Module OS-9 (en-tete $87 $CD et parite juste) : en-tete, nom et CRC en
  donnees, etiquette au point d'entree }
Procedure MarkModule;
Var
 I,Par,Typ:Integer;
 MSize,NOfs,Exe,HLen,A:LongInt;
 Nm:String;

 Procedure DataRange(F,N:LongInt);
 Var
  K:LongInt;
 Begin
  For K:=F to F+N-1 do If(K>=Origin)and(K<EndAdr)Then Flg[K]:=Flg[K]or fData;
 End;

Begin
 ModInfo:='';
 If(FSize<12)or(Mem[Origin]<>$87)or(Mem[Origin+1]<>$CD)Then Exit;
 Par:=0;
 For I:=0 to 8 do Par:=Par xor Mem[Origin+I];
 If Par<>$FF Then Exit;
 MSize:=LongInt(Mem[Origin+2])*256+Mem[Origin+3];
 NOfs:=LongInt(Mem[Origin+4])*256+Mem[Origin+5];
 Typ:=Mem[Origin+6]shr 4;
 HLen:=9;
 Exe:=-1;
 If(Typ in[1,2,3,12,13,14])Then Begin
  Exe:=LongInt(Mem[Origin+9])*256+Mem[Origin+10];
  HLen:=13;
 End;
 DataRange(Origin,HLen);
 Nm:='';
 A:=Origin+NOfs;
 While(A<EndAdr)and(Length(Nm)<32)do Begin
  Nm:=Nm+Chr(Mem[A]and $7F);
  If(Mem[A]and $80)<>0 Then Break;
  Inc(A);
 End;
 DataRange(Origin+NOfs,Length(Nm));
 If(NOfs>=0)and(Origin+NOfs<EndAdr)Then Flg[Origin+NOfs]:=Flg[Origin+NOfs]or fRef;
 If(MSize>=3)and(MSize<=FSize)Then DataRange(Origin+MSize-3,3);
 If(Origin+MSize-3<EndAdr)and(MSize>=3)Then Flg[Origin+MSize-3]:=Flg[Origin+MSize-3]or fRef;
 ModInfo:='module OS-9 '+Nm+', type/langage $'+ByteHex2Str(Mem[Origin+6])+
          ', taille $'+HexWord2Str(MSize);
 If Exe>=0 Then Begin
  ModInfo:=ModInfo+', entr'+#130+'e $'+HexWord2Str(Exe);
  If Origin+Exe<EndAdr Then Flg[Origin+Exe]:=Flg[Origin+Exe]or fRef;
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

Procedure Pass2;
Var
 A,J,N,MaxN:LongInt;
 Hex,Txt,Asc,Lbl:String;
Begin
 If SrcMode Then Begin
  Emit('* DIS6809 - d'+#130+'sassemblage de '+InName+' ('+IntStr(FSize)+' octets)');
  Emit('');
  If ModInfo<>''Then Emit('* '+ModInfo+' (en-t'+#136+'te, nom et CRC en FCB)');
  Emit(PadRight('',9)+'OPT    M');
  Emit(PadRight('',9)+'ORG    $'+HexWord2Str(Origin));
  Emit('');
 End;
 If(Not SrcMode)and(ModInfo<>'')Then Emit('; '+ModInfo);
 A:=Origin;
 While A<EndAdr do Begin
  If SrcMode and CanLabel(A)Then Lbl:=LabelName(A)
                            Else Lbl:='';
  If(Flg[A]and fData)<>0 Then Begin
   If SrcMode Then MaxN:=8
              Else MaxN:=4;
   N:=1;
   While(N<MaxN)and(A+N<EndAdr)and((Flg[A+N]and fData)<>0)and
        Not(SrcMode and CanLabel(A+N))do Inc(N);
   Hex:='';
   Txt:='FCB    ';
   Asc:='';
   For J:=0 to N-1 do Begin
    Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
    If J>0 Then Txt:=Txt+',';
    Txt:=Txt+'$'+ByteHex2Str(Mem[A+J]);
    Asc:=Asc+Printable(Mem[A+J]);
   End;
   Txt:=PadRight(Txt,40)+'; '''+Asc+'''';
   If SrcMode Then Emit(PadRight(Lbl,9)+Txt)
              Else Emit(HexWord2Str(A)+'  '+PadRight(Hex,14)+Txt);
   Inc(A,N);
  End
   Else
  Begin
   Decode(A);
   Hex:='';
   For J:=0 to dLen-1 do Hex:=Hex+ByteHex2Str(Mem[A+J])+' ';
   If SrcMode Then Begin
    If dRaw Then Begin
     Txt:='FCB    ';
     For J:=0 to dLen-1 do Begin
      If J>0 Then Txt:=Txt+',';
      Txt:=Txt+'$'+ByteHex2Str(Mem[A+J]);
     End;
     Txt:=PadRight(Txt,24)+'; '+dName+' '+dOper;
    End
     Else
    Txt:=PadRight(dName,7)+dOper;
    While(Length(Txt)>0)and(Txt[Length(Txt)]=' ')do Delete(Txt,Length(Txt),1);
    Emit(PadRight(Lbl,9)+Txt);
   End
    Else
   Begin
    Txt:=PadRight(dName,6)+dOper;
    While(Length(Txt)>0)and(Txt[Length(Txt)]=' ')do Delete(Txt,Length(Txt),1);
    Emit(HexWord2Str(A)+'  '+PadRight(Hex,14)+Txt);
   End;
   Inc(A,dLen);
  End;
 End;
 If SrcMode Then Begin
  Emit('');
  Emit(PadRight('',9)+'END');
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
 MarkModule;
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
